#!/usr/bin/env python3
"""DHCP rogue-server probe: broadcast one DISCOVER, sniff every OFFER,
print who answered and what they offered. Accepts no lease, changes
nothing on any interface.

The 2026-12-10 wifi-DHCP split-brain (the TL-WA1201 shipped with its
DHCP server ON, handing wifi clients a .100+ pool alongside kea's
.150-.249 -- the AP won every broadcast race on wifi, so the whole
wifi world held AP leases invisibly) is why this tool exists. Run it
on any segment to verify exactly one DHCP server answers, and that
its offers match the plan's pool.

Usage (needs root for the raw socket):
  sudo python3 scripts/dhcp-probe.py [interface]
"""
import socket, struct, fcntl, random, sys, time, subprocess

# auto-detect the connected wifi interface (the module reload can rename
# wlan0 -> wlan1; a hard-coded default silently probes a dead interface)
if len(sys.argv) > 1:
    IFACE = sys.argv[1]
else:
    out = subprocess.run(
        ["nmcli", "-t", "-f", "DEVICE,TYPE,STATE", "dev", "status"],
        capture_output=True, text=True).stdout
    wifi = [l.split(":")[0] for l in out.splitlines()
            if l.startswith(("wlan", "wl")) and ":connected" in l]
    if not wifi:
        print("no connected wifi interface found -- connect first or pass one: "
              "sudo python3 scripts/dhcp-probe.py <iface>")
        sys.exit(1)
    IFACE = wifi[0]
TIMEOUT = 10.0

def mac_of(iface):
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    info = fcntl.ioctl(s.fileno(), 0x8927, struct.pack("256s", iface[:15].encode()))
    return info[18:24]

REAL_MAC = mac_of(IFACE)
CHADDR = bytes([0x02] + [random.randint(0, 255) for _ in range(5)])  # locally administered
XID = random.randint(0x10000000, 0x7FFFFFFF)

opts = bytes([53, 1, 1])                      # DHCP DISCOVER
opts += bytes([55, 5, 1, 3, 15, 6, 51])        # param list: mask, router, domain, dns, lease
opts += bytes([255, 0, 0, 0])                  # END + padding

bootp = struct.pack("!BBBBIHH", 1, 1, 6, 0, XID, 0, 0x8000)
bootp += socket.inet_aton("0.0.0.0") * 4   # ciaddr, yiaddr, siaddr, giaddr
bootp += CHADDR + bytes(10)                  # chaddr (16 bytes: MAC + pad)
bootp += bytes(64)                           # sname
bootp += bytes(128)                          # bootfile
bootp += struct.pack("!I", 0x63825363) + opts

udp = struct.pack("!HHHH", 68, 67, 8 + len(bootp), 0) + bootp

def checksum(data):
    if len(data) % 2: data += b"\x00"
    s = sum(struct.unpack(f"!{len(data)//2}H", data))
    while s >> 16: s = (s & 0xFFFF) + (s >> 16)
    return (~s) & 0xFFFF

ip = struct.pack("!BBHHHBBH4s4s", 0x45, 0, 20 + len(udp), 0, 0, 64, 17, 0,
                 socket.inet_aton("0.0.0.0"), socket.inet_aton("255.255.255.255"))
ip = ip[:10] + struct.pack("!H", checksum(ip)) + ip[12:]
frame = bytes.fromhex("ffffffffffff") + REAL_MAC + struct.pack("!H", 0x0800) + ip + udp

s = socket.socket(socket.AF_PACKET, socket.SOCK_RAW, socket.ntohs(0x0003))
s.bind((IFACE, 0))
s.settimeout(1.0)
s.send(frame)
print(f"probe sent on {IFACE} (xid {XID:#x}, chaddr {CHADDR.hex(':')}), sniffing {TIMEOUT}s...")

end = time.time() + TIMEOUT
offers = {}
while time.time() < end:
    try:
        pkt, _ = s.recvfrom(4096)
    except socket.timeout:
        continue
    if len(pkt) < 42 or pkt[12:14] != b"\x08\x00": continue
    ihl = (pkt[14] & 0xF) * 4
    if pkt[14+9] != 17: continue                       # UDP only
    sport, dport = struct.unpack("!HH", pkt[14+ihl:14+ihl+4])
    if not (sport == 67 and dport == 68): continue
    u = 14 + ihl + 8
    bootp = pkt[u:]
    if len(bootp) < 240 or bootp[0] != 2: continue     # BOOTREPLY
    if bootp[4:8] != struct.pack("!I", XID): continue  # our exchange
    yiaddr = socket.inet_ntoa(bootp[16:20])
    magic_i = bootp.find(struct.pack("!I", 0x63825363))
    if magic_i < 0: continue
    o = bootp[magic_i + 4:]
    server, router, mask, lease = "?", "?", "?", "?"
    i = 0
    while i < len(o) and o[i] != 255:
        code, ln = o[i], o[i+1]
        val = o[i+2:i+2+ln]
        if code == 54: server = socket.inet_ntoa(val[:4])
        elif code == 3: router = socket.inet_ntoa(val[:4])
        elif code == 1: mask = socket.inet_ntoa(val[:4])
        elif code == 51: lease = str(struct.unpack("!I", val[:4])[0])
        i += 2 + ln
    key = (server, yiaddr)
    if key not in offers:
        offers[key] = True
        print(f"OFFER: ip={yiaddr}  server-identifier={server}  router={router}  mask={mask}  lease={lease}s")

print(f"done: {len(offers)} distinct offer(s)")
sys.exit(0 if len(offers) == 1 else 2)  # 1 server = healthy; 0 or >1 = investigate
