#!/bin/bash
# create-winvm.sh -- Windows VM on the PVE cluster (the fleet's
# first and so far only QEMU VM; CTs come from guests/*.yaml, VMs
# from this script -- documented exception, see the README).
#
# Usage (from the repo root, with a PVE node as target):
#   bash scripts/windows/create-winvm.sh <node> <vmid> <name>
# Example:
#   bash scripts/windows/create-winvm.sh pve-framework 300 winbox2
#
# Requires on the node (staged once, see README):
#   local:iso/virtio-win.iso  and a Windows 11 ISO.
set -euo pipefail
NODE=${1:?node}
VMID=${2:?vmid}
NAME=${3:?name}
ISO="local:iso/Windows11_Client_x64_en-us_26300_9457.iso"

ssh "root@$NODE" "qm create $VMID \
  --name $NAME \
  --machine q35 \
  --bios ovmf \
  --efidisk0 local-lvm:1,efitype=4m,pre-enrolled-keys=0 \
  --tpmstate0 local-lvm:1,version=v2.0 \
  --cpu host --cores 4 --memory 8192 --balloon 4096 \
  --net0 virtio,bridge=vmbr0 \
  --scsihw virtio-scsi-single \
  --scsi0 local-lvm:100,iothread=1,ssd=1,discard=on \
  --ide2 $ISO,media=cdrom \
  --ide3 local:iso/virtio-win.iso,media=cdrom \
  --boot order='scsi0;ide2' \
  --agent enabled=1 \
  --vga std \
  --ostype win11 \
  --onboot 1 \
  && qm set $VMID --tags windows,longrun \
  && qm start $VMID \
  && qm status $VMID"
