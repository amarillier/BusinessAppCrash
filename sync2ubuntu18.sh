#!/bin/bash
# Sync BusinessAppCrash to Ubuntu 18.04, compile, and retrieve binaries
# Ubuntu 18.04 has glibc 2.27 which provides excellent compatibility

# set -e  # Exit on error

# UPDATE THESE FOR YOUR UBUNTU 18.04 SYSTEM:
UBUNTU_USER="allan"
UBUNTU_HOST="192.168.1.18"  # Your Ubuntu 18.04 IP address
UBUNTU_PATH="/home/${UBUNTU_USER}/BusinessAppCrash"

echo "=== Syncing to Ubuntu 18.04 ==="
echo "Target: ${UBUNTU_USER}@${UBUNTU_HOST}:${UBUNTU_PATH}"
echo "Syncing source files only (no binaries)..."
rsync -av --exclude='bin/' --exclude='.git/' --exclude='.DS_Store' --exclude='test/' \
  . ${UBUNTU_USER}@${UBUNTU_HOST}:${UBUNTU_PATH}/

echo ""
echo "=== Compiling on Ubuntu 18.04 ==="
ssh ${UBUNTU_USER}@${UBUNTU_HOST} "cd BusinessAppCrash && ./compile-linux.sh"

echo ""
echo "=== Compiling C crash executables on Ubuntu 18.04 ==="
ssh ${UBUNTU_USER}@${UBUNTU_HOST} "cd BusinessAppCrash && chmod +x compile-linux.sh && ./compile-linux.sh"

echo ""
echo "=== Retrieving compiled binaries ==="
echo "Retrieving C executables..."
rsync -av ${UBUNTU_USER}@${UBUNTU_HOST}:${UBUNTU_PATH}/bin/JitterBug-linux ./bin/ 2>/dev/null || echo "No C executable to sync"

echo "Retrieving C shared libraries..."
rsync -av ${UBUNTU_USER}@${UBUNTU_HOST}:${UBUNTU_PATH}/bin/JitterCore.so ./bin/ 2>/dev/null || echo "No C shared library to sync"

echo "Retrieving version checker..."
rsync -av ${UBUNTU_USER}@${UBUNTU_HOST}:${UBUNTU_PATH}/bin/lib_version ./bin/ 2>/dev/null || echo "No version checker to sync"

echo ""
echo "=== Retrieving header files (if updated) ==="
rsync -av ${UBUNTU_USER}@${UBUNTU_HOST}:${UBUNTU_PATH}/*.h . 2>/dev/null || echo "No header files to sync"

echo ""
echo "[SUCCESS] Sync complete! Binaries at:"
ls -la ./bin/JitterBug-linux* ./bin/JitterCore.so* ./bin/lib_version 2>/dev/null || echo "No binaries found"

# "Now this is not the end. It is not even the beginning of the end. But it is, perhaps, the end of the beginning." Winston Churchill, November 10, 1942
