1. [Considerations for LinuxONE/RHEL Compatibility](#1-considerations-for-linuxonerhel-compatibility)
2. [Architecture and Challenges of s390x Emulation](#2-architecture-and-challenges-of-s390x-emulation)
3. [Prerequisites and Host Preparation (Fedora)](#3-prerequisites-and-host-preparation-fedora)
4. [Quick Installation](#4-quick-installation)
5. [Details on Optimized Installation](#5-details-on-optimized-installation)


## 1. Considerations for LinuxONE/RHEL Compatibility

1. **Performance under TCG:** Because every z/Architecture instruction is translated in real time to `x86_64`, **2 vCPUs** and **2–4 GB of RAM** are usually enough to validate scripts, `systemd`, `zipl`/IPL, or small builds, though full Anaconda installations can take longer than you might consider normal.
2. **IBM Z hardware features:** Hardware-specific features such as direct access to *DASD* disks, *Protected Virtualization* (PV), *AP queue* (`vfio-ap`) / hardware CPACF cryptography, or polarized topology depend on host/emulation support and are not equivalent to a production LPAR/z/VM.
3. **CCW bus and devices:** Instead of relying solely on traditional PCI buses for everything, virtio devices in an `s390x` guest frequently use **CCW** addressing (`address type='ccw'`), which requires attention to parameters like queues and sizes (`tx_queue_size` and `rx_queue_size`).
4. **SCLP console:** Initial kernel and installer output on `s390x` goes through the SCLP console (`console=ttysclp0`), which is essential for following boot and text-mode installation from the terminal.

## 2. Architecture and Challenges of s390x Emulation

When running an `s390x` VM on a server or your `x86_64` workstation, you cannot use direct hardware acceleration (KVM/AMD-V/Intel VT-x) for native instruction execution, because the architectures have opposite instruction sets and *endianness* (`s390x` is **Big Endian**, `x86_64` is **Little Endian**).

Performance is another factor that deserves some attention, even though we will not be using the `s390x` VM for mission-critical workloads and the like.

So, to achieve acceptable performance for compiling (RPMs, C/C++, REXX, OpenVPN, etc.) and system testing, we can apply the concepts below as a general rule:

* **MTTCG (Multi-Threaded TCG):** Parallel dynamic binary translation with an expanded translation block cache (`tb-size=1024`).
* **CPU Pinning & SMT Isolation:** Isolating vCPUs onto dedicated physical cores, leaving secondary threads (SMT) for emulation and I/O.
* **HugePages & SoftMMU:** Drastically reducing *TLB misses* during software address translation.
* **CCW bus (`virtio-ccw`):** Proper use of native `s390x` Channel Command Word addressing with `io_uring`, `iothreads`, and `vhost-net`.

However, performance questions are very dynamic and should be evaluated on a case-by-case basis. Depending on the host you are using and what you plan to run, you may not need to tune anything at all—simply giving the VM more RAM and/or vCPUs might be enough.

## 3. Prerequisites and Host Preparation (Fedora)

> **Reference Environment:** AMD Ryzen 7 5700G host (8 cores / 16 threads, 32 GB RAM) running Fedora 44/45, and for the VM we will use Rocky Linux 10.

### 3.1. Installing Required Packages

```bash
sudo dnf install -y \
  @virtualization \
  qemu-system-s390x \
  virt-install \
  libvirt-client \
  libguestfs-tools \
  kernel-tools
```

### 3.2. Enabling the Virtualization Daemon

```bash
sudo systemctl enable --now libvirtd
```

### 3.3. Creating the Bridge Interface for the VM

To access the VM via `ssh user@IPADDR`, you need to configure a bridge interface and assign it for the VM to use.

### 3.4. Creating the Directory and Pre-allocated QCOW2 Image

Pre-allocating metadata and setting `cluster_size=65536` avoids dynamic allocation penalties during intensive writes:

```bash
sudo mkdir -p /mnt/vmsystems/s390x/system

sudo qemu-img create -f qcow2 \
  -o preallocation=metadata,cluster_size=65536 \
	  /mnt/vmsystems/s390x/system/vm-100-s390x-disk01.qcow2 40G
```

## 4. Quick Installation

### 4.1. Creating the Lab Environment

Creating the working directory on Fedora:
```bash
sudo mkdir -p /mnt/vms390x/images /mnt/vms390x/system
```

Downloading the Rocky Linux 10 installation image.
You can choose either the full ISO or the minimal ISO. However, we recommend using the minimal image and installing additional packages as needed. That saves installation time and keeps the environment clean.
```bash
cd /mnt/vms390x/images

# Minimal ISO
wget https://download.rockylinux.org/pub/rocky/10/isos/x86_64/Rocky-10.3-x86_64-minimal.iso

# Full ISO
wget https://download.rockylinux.org/pub/rocky/10/isos/x86_64/Rocky-10.3-x86_64-dvd1.iso

# Generic Cloud Image
wget https://dl.rockylinux.org/pub/rocky/10/images/x86_64/Rocky-10-GenericCloud-Base.latest.x86_64.qcow2
```

Provisioning the image for the VM installation:
```bash
cd /mnt/vms390x/system

# NOTE: The image should be at least 15G

sudo qemu-img create -f qcow2 \
-o preallocation=metadata,cluster_size=65536 vm-100-s390x-disk01.qcow2 40G
```

Creating the installation script for the minimal image (without optimizations):
```bash
# Use root/sudo

cd /mnt/vms390x

# Run the commands below:

cat << 'EOF' > install.sh
#!/bin/env bash

# Allocate at least 2 vcpus
__SOCKETS="1"
__CORES="2"
__THREADS="1"
__VCPUS="2"

__VM_UUID=$(uuidgen 2>/dev/null || uuid) || true

# Note:
# 1) The --ram VALUE parameter must have VALUE >= 2048
# 2) A VM with a dynamic IP will be created
# 3) IMPORTANT:
#    You MUST configure the --cpu max parameter: Enables all features
#    supported by the accelerator on the current host

virt-install --connect qemu:///system \
  --name vm-100 \
  --uuid ${__VM_UUID} \
  --arch s390x \
  --machine s390-ccw-virtio-10.2 \
  --memory 4096 \
  --vcpus sockets=${__SOCKETS},cores=${__CORES},threads=${__THREADS},maxvcpus="${__VCPUS}" \
  --cpu max \
  --clock offset=utc \
  --disk path=/mnt/s390x/system/vm-100-s390x-disk01-s390x-disk01.qcow2,format=qcow2,bus=virtio \
  --cdrom /mnt/s390x/images/Rocky-10.3-s390x-minimal.iso \
  --network network=default,model=virtio \
  --graphics none \
  --console pty,target_type=sclp

EOF

# Run the script
chmod 0755 install.sh
./install.sh
```

When you run the `install.sh` script, you will be asked to choose between a GUI installation or text mode. To avoid issues with graphical mode, choose text mode and configure the installation to your preferences.

Note: If you do not want to go through the configuration step before installing the system, you can opt to use the pre-built `cloud` image.
In that case, a few minor adjustments must be made to the `virt-install` command:

1) To keep the original image untouched and reuse it without having to download it again, make a copy first, as shown below:

Note: The cloud image is approximately 9G, since it assumes you will use external disks for storage. If you need more space on the `/` partition, you can resize it via `qemu-img resize`, `virt-filesystems`, and `virt-resize --expand`.

```bash
cp /mnt/vms390x/images/Rocky-10-GenericCloud-Base.latest.x86_64.qcow2 /mnt/s390x/system/vm-s390x-cloud.qcow2
```

The `cloud` version has certain boot quirks, so in an emulated environment we need to make a few technical adjustments before using it.

2) Creating the `firstboot.sh` script.
This script will run only during the system's very first boot. It is needed here because we must disable the VM's Kernel Dump service.

Name: `firstboot.sh`
Content:

```bash
#!/bin/bash
set -euo pipefail

systemctl disable --now kdump.service
grubby --update-kernel=ALL --remove-args="crashkernel"

shutdown -h now
```

```bash
# Injects the script into the image and prepares it to run automatically on the first boot only.

# NOTE: The image cannot currently be in use
virt-customize -a /mnt/s390x/system/vm-s390x-cloud.qcow2 \
--memsize 4096 \
--firstboot ./firstboot.sh

virt-install --connect qemu:///system \
  --name vm-s390x-cloud \
  --uuid ${__VM_UUID} \
  --arch s390x \
  --machine s390-ccw-virtio-10.2 \
  --memory 4096 \
  --vcpus sockets=${__SOCKETS},cores=${__CORES},threads=${__THREADS},maxvcpus="${__VCPUS}" \
  --cpu max \
  --clock offset=utc \
  --disk path=/mnt/s390x/system/vm-s390x-cloud.qcow2,format=qcow2,bus=virtio \
  --network network=default,model=virtio \
  --graphics none \
  --console pty,target_type=sclp
```

## 5. Details on Optimized Installation

*In progress*