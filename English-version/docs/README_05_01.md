### **Creating a Linux/s390x Lab: Emulating LinuxONE/s390x on x86_64**

Developing automated processes for creating, customizing, and maintaining VMs is very interesting because it goes beyond simply writing scripts and passing the right parameters to tools like `virt-*` and `qemu-*`. For the VM to run with adequate stability and speed, you need to run tests and do in-depth studies of the host operating system and its hardware. The result of these efforts is very rewarding.

#### The LinuxONE Access Problem

Getting access to a LinuxONE mainframe can be a frustrating process. Because of processing costs and other commercial factors involved, granting access to the system for learning, testing, and similar purposes ends up being quite restricted. That creates a small paradox: IBM promotes and encourages usage and learning, yet when it comes to direct access to the environment, they make things quite complicated and exclusive.

However, for this purpose, there is currently the IBM LinuxONE Community Cloud, maintained by Marist University (USA) and IBM. By registering, you can get access to a VM instance—such as RHEL 9—running natively on LinuxONE. Still, this access comes with certain rules and limitations, so you cannot do everything on the system. That is where emulating `s390x` on an `x86_64` host comes in to help out.

![](./linuxone-login.png)

**A Bit About IBM LinuxONE Architecture**

On LinuxONE (`s390x`), virtualization works in hierarchical layers with direct hardware and firmware support. Partitions are strictly isolated, enabling high-density virtual machine consolidation and isolated compute for containers.

It is important to know that even though we are using a Linux system as a VM, the hardware is not standard `x86_64`—it is actually an IBM Z mainframe dedicated to massive processing with high security for Linux-based systems.

Since this is a mainframe-class machine, the `s390x` architecture (64-bit, big-endian) is different from `x86_64` hardware (little-endian), as we can see in the following table:

### Key Differences Compared to x86_64 Servers

| **Dimension** | **Conventional x86_64 Server** | **IBM LinuxONE (s390x)** |
| - | - | - |
| **Architecture and *endianness*** | *Little-endian* CISC (`x86_64`); focused on *scale-out* with many physical nodes | *Big-endian* mainframe (`s390x`) with IFL cores; focused on *scale-up* and high consolidation |
| **Virtualization and partitioning** | Software/firmware hypervisor over standard hardware (KVM, VMware, Hyper-V) | **PR/SM** in firmware/hardware creates isolated LPARs, able to run KVM or z/VM on top |
| **I/O subsystem** | Direct PCIe bus per device, with distributed interrupts and controllers | **Channel Subsystem** with *Channel Command Words* (CCWs) and dedicated channel processors |
| **Internal networking between VMs/LPARs** | Traffic traverses physical switches or in-memory vSwitches/OVS | **HiperSockets** and **SMC** (*Shared Memory Communications*) move packets in memory without leaving the hardware |
| **Cryptography and resilience** | Encryption often configured per layer/application; server-level redundancy | On-chip cryptographic acceleration and RAIM memory; hot-swap components and hardware fault tolerance |
| **Native storage and DASD** | SATA, NVMe, or SCSI/FC disks (`/dev/nvmeXnY`, `/dev/sdX`), partitioned with MBR or GPT | **DASD** volumes (ECKD/FBA, requiring `dasdfmt` and `fdasd` before XFS/ext4/LVM), native **FCP** LUNs, and NVMe, identified by *bus ID* (`0.0.<devno>`) |
| **Software compatibility** | Native `x86_64` binaries (market standard in cloud and *on-premises*) | Requires compilation/images for **`s390x`**; closed-source apps without `s390x` support do not run natively |

Running **`s390x`** workloads (the architecture of mainframes and LinuxONE servers) on an **`x86_64`** host day-to-day is a practical way to test builds, packaging, automation, and operating system behavior without relying on dedicated hardware at every step. With **QEMU/KVM** and **libvirt** on **Fedora 45** hosting a **Rocky Linux 10** guest, you can put together a local lab that is reproducible and fast to iterate on.

### **The following guide aims to simplify things for anyone seeing this setup for the first time**

**A Few Notes on Performance**

Unlike spinning up a native Linux-on-Linux VM on `x86_64`, when we emulate across different hardware architectures, we unfortunately take a performance hit on the VM. You can optimize the guest configuration to improve overall performance, though it will rarely be enough for production use.

### Why Emulating s390x on x86_64 Requires More Care

When the host is `x86_64` and the guest is `s390x`, QEMU does not use KVM hardware acceleration the same way it does for `x86_64` guests; it falls back to dynamic binary translation via **TCG (Tiny Code Generator)**. In addition, the `s390x` architecture has specifics that change the approach compared to a regular VM:

- **CCW bus and devices:** Instead of relying solely on traditional PCI buses for everything, virtio devices in an `s390x` guest frequently use **CCW** addressing (`address type='ccw'`), which requires attention to parameters such as queues (`tx_queue_size` and `rx_queue_size`).

- **SCLP console:** Initial kernel and installer output on `s390x` goes through the SCLP console (`console=ttysclp0`), which is essential for following boot and text-mode installation from the terminal.

- **Translation and I/O overhead:** Because TCG translates instructions between different architectures and endianness, isolating I/O threads (`iothreads`), pinning CPU affinity where it makes sense, and avoiding unnecessary heavy services inside the guest make a noticeable difference in boot times and testing.

### Guide to Building the Lab (Fedora 45 + Rocky Linux 10)

I recommend using Rocky Linux because of its compatibility with RHEL—if you started your project on a real LinuxONE/RHEL instance, it is much easier to move it over to the emulated environment.

1. **Prepare the host on Fedora 45:** Install the `libvirt`, `qemu-system-s390x`, and `virt-install` virtualization packages, make sure the `libvirtd` / `virtqemud` service is active, and check disk space and the network bridge (`br0` or managed network) where the VM will connect.

2. **Define the machine and storage:** Create an `s390x` domain with the `s390-ccw-virtio` machine type and a `qcow2` disk using `virtio` with `cache=none`, `io=io_uring`, and `discard=unmap` to reduce I/O overhead.

3. **Install Rocky Linux 10 via `--location`:** Point `virt-install` to the Rocky Linux 10 `s390x` installation tree and pass `console=ttysclp0` (and `inst.text` if you prefer a terminal-based install) in the extra kernel arguments to follow the installer directly in the console.

4. **Tune the guest after first boot:** Under TCG emulation, services like `kdump` can take several minutes to arm the crash-capture kernel during startup. In labs where you do not need crash dumps, disabling `kdump.service` and removing the `crashkernel` reservation from boot entries speeds up reboots and frees memory for the system.

5. **Validate and version-control your configuration:** Export and review the domain XML in `libvirt` (`virsh dumpxml`) to make sure the network device (`virtio-net-ccw`) and controllers stay within the limits supported by the QEMU version installed on the host.

### What You Gain With This Lab

- **Local testing environment:** Ideal for validating scripts, builds, and `s390x`-specific behavior before running on larger environments.

- **Fast experimentation cycle:** Lets you take disk snapshots (`qcow2`), test configuration changes, and roll back to the initial state in seconds.

- **Foundation for automation:** Makes it easier to standardize XML definitions and provisioning commands so you can recreate the lab whenever needed.

### [Lab: How to Do It](README_05_01.md)

### CPU Architecture Information
Output of the `lscpu` command. We can see that the emulated machine is an 8561 CPU (IBM z15).
![](lscpu.png)

### Rocky Linux/s390x Boot
![]()

#### **Tell me:**

If you have already built or are currently building an `s390x` lab on an `x86_64` host, what was the biggest bottleneck or error you ran into during boot or networking?


**References**

IBM. **Integrated Facility for Linux (IFL)**. Armonk, NY, [2025/2026]. Available at: [https://www.ibm.com/products/integrated-facility-for-linux](https://www.ibm.com/products/integrated-facility-for-linux). Accessed on: Nov 25, 2026.

IBM. **IBM zSystems and Linux One: PR/SM Planning Guide**. Edition SB10-7178-01. Poughkeepsie, NY, 2023. Available at: [https://www.ibm.com/docs/en/module_1687296212988/pdf/SB10-7178-01.pdf](https://www.ibm.com/docs/en/module_1687296212988/pdf/SB10-7178-01.pdf). Accessed on: Nov 25, 2026.

RED HAT. **Red Hat Enterprise Linux 9.8 Release Notes**. [Raleigh, NC], 2026. Available at: [https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html/9.8_release_notes/architectures](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html/9.8_release_notes/architectures). Accessed on: Nov 25, 2026.