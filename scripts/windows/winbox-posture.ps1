# winbox-posture.ps1 -- server-with-GUI-on-demand posture.
# Run elevated (same guard). Idempotent.
#
# The posture: the VM is always-on (never sleeps or hibernates --
# a sleeping VM is unreachable and snapshot-unsafe), disks never
# idle out, display may blank (nobody watches a VM console),
# High Performance plan (no core-parking latency), Windows Update
# never force-reboots a logged-on session, RDP on for GUI-on-
# demand (the PVE noVNC console stays the break-glass path).
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { Write-Host "ERROR: not elevated."; return }

# --- power: an always-on VM never sleeps ---
powercfg /change standby-timeout-ac 0
powercfg /change hibernate-timeout-ac 0
powercfg /change monitor-timeout-ac 10
powercfg /change disk-timeout-ac 0
powercfg /h off
Write-Host "OK: no sleep, no hibernate, display blanks at 10m"

# --- High Performance plan (SCHEME_MIN) ---
powercfg /setactive SCHEME_MIN
Write-Host "OK: High Performance plan active"

# --- updates never force-reboot a logged-on session ---
New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Force | Out-Null
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Name NoAutoRebootWithLoggedOnUsers -Type DWord -Value 1
Write-Host "OK: no forced update reboots while logged on"

# --- RDP for GUI-on-demand ---
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name fDenyTSConnections -Value 0
$fw = Get-NetFirewallRule -DisplayGroup "Remote Desktop" -ErrorAction SilentlyContinue
if ($fw) { Enable-NetFirewallRule $fw }
Write-Host "OK: RDP enabled (laptop: xfreerdp or any RDP client -> 192.168.1.84)"

Write-Host "POSTURE-DONE"
