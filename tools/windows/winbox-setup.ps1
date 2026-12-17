# winbox-setup.ps1 -- post-install finishing for the Windows VM.
# Run ELEVATED (refuses otherwise). Idempotent re-runs.
#
# Flow (see scripts/windows/README.md for the full runbook):
#   1. virtio drivers: blanket pnputil sweep of every w11/amd64
#      .inf on the driver CD (the all-in-one virtio-win-gt-x64.exe
#      does NOT exist on the ISO -- found live, winbox1).
#   2. qemu guest agent: the x86_64 msi ONLY (the folder ships an
#      x86 msi too; First-Object grabs the wrong one and msiexec
#      fails 1603 with "32-bit version can not be installed").
#   3. OpenSSH server + firewall (the stock rule is Private-
#      profile-only; Windows marks unidentified networks Public,
#      so also flip the network to Private and add an any-profile
#      allow rule).
#   4. The controller's public key into the admin authorized_keys.
$ErrorActionPreference = "Continue"

# --- elevation guard (correct type names; [Security.Principal]
# --- alone is a namespace, not a type -- found live, winbox1) ---
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  Write-Host "ERROR: not elevated. Win+X -> 'Terminal (Admin)' and rerun."
  return
}
Write-Host "elevated: OK"

# --- 1. virtio drivers ---
$cd = Get-Volume | Where-Object { $_.FileSystemLabel -like "*virtio*" } | Select-Object -First 1
if ($cd) {
  $drive = "$($cd.DriveLetter):"
  Write-Host "virtio CD found at $drive"
  $infs = Get-ChildItem -Recurse "$drive" -Filter *.inf -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match "w11" -and $_.FullName -match "amd64" }
  foreach ($inf in $infs) {
    pnputil /add-driver "$($inf.FullName)" /install | Out-Null
    Write-Host "driver: $($inf.Directory.Name)\$($inf.Name)"
  }
} else {
  Write-Host "WARN: virtio CD not found"
}

# --- 2. qemu guest agent (x86_64 ONLY) ---
if ($cd) {
  $ga = Get-ChildItem "$drive\guest-agent" -Filter "*x86_64*.msi" -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($ga) {
    $p = Start-Process "msiexec.exe" -ArgumentList "/i", "`"$($ga.FullName)`"", "/qn" -Wait -PassThru
    if ($p.ExitCode -eq 0) { Write-Host "OK: qemu guest agent installed" }
    else { Write-Host "WARN: guest agent msi exit code $($p.ExitCode) (see msi log if not 0)" }
  }
}

# --- 3a. network profile: home LAN is Private (the Public default
# ---     breaks the stock sshd firewall rule) ---
Get-NetConnectionProfile | Where-Object { $_.InterfaceAlias -eq "Ethernet" } |
  Set-NetConnectionProfile -NetworkCategory Private
Write-Host "OK: network profile Private"

# --- 3b. OpenSSH server ---
Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 | Out-Null
Set-Service -Name sshd -StartupType Automatic
Start-Service sshd
$fw = Get-NetFirewallRule -DisplayGroup "OpenSSH Server" -ErrorAction SilentlyContinue
if ($fw) { Enable-NetFirewallRule $fw }
if (-not (Get-NetFirewallRule -DisplayName "sshd-in-22" -ErrorAction SilentlyContinue)) {
  New-NetFirewallRule -DisplayName "sshd-in-22" -Direction Inbound -Protocol TCP -LocalPort 22 -Action Allow -Profile Any | Out-Null
}
Write-Host "OK: sshd is $((Get-Service sshd).Status), firewall open (any profile)"

# --- 4. controller's admin key (public key; replace on rotation) ---
$key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFd52mRENjyFAQC5oCVE6aBEhhbr0zEcwzMwKlKhlh+x nate@laptop"
$ak = "C:\ProgramData\ssh\administrators_authorized_keys"
Add-Content -Path $ak -Value $key
icacls.exe $ak /inheritance:r /grant "Administrators:F" /grant "SYSTEM:F" | Out-Null
Write-Host "OK: controller key installed"

Write-Host "hostname: $env:COMPUTERNAME"
Write-Host "--- IPv4 ---"
Get-NetIPAddress -AddressFamily IPv4 |
  Where-Object { $_.InterfaceAlias -notlike "*Loopback*" } |
  Select-Object InterfaceAlias, IPAddress | Format-Table -AutoSize
Write-Host "SETUP-DONE"
