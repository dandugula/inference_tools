#!/usr/bin/env bash
set -euo pipefail

# Install AMDGPU DKMS from AMD's Ubuntu 26.04 (resolute) repository.
# Run with: bash install-amdgpu-dkms.sh
# Reboot the VM after installation so GPU_ARCH can be determined.

sudo mkdir --parents --mode=0755 /etc/apt/keyrings

wget https://repo.radeon.com/rocm/rocm.gpg.key -O - \
  | gpg --dearmor \
  | sudo tee /etc/apt/keyrings/rocm.gpg > /dev/null

sudo tee /etc/apt/sources.list.d/amdgpu.list > /dev/null <<'EOF'
deb [arch=amd64 signed-by=/etc/apt/keyrings/rocm.gpg] https://repo.radeon.com/amdgpu/31.70/ubuntu resolute main
EOF

sudo apt update
sudo apt install amdgpu-dkms

printf '\nInstallation finished. Reboot the VM before attempting to determine GPU_ARCH.\n'
