# IBM LinuxONE Architecture

On LinuxONE (s390x), virtualization works in hierarchical layers with direct hardware and firmware support. Partitions are strictly isolated, enabling high-density virtual machine consolidation and isolated compute for containers.


![](linuxone-arch.png)

## LPAR Partitioning (PR/SM)

PR/SM (Processor Resource/System Manager) is the foundation behind all virtualization on the system, and nothing runs outside an LPAR (Logical Partition).

An LPAR provides the following services:

1) Hardware-enforced isolation: each LPAR receives controlled allocation of IFL processors (Integrated Facility for Linux), which are physical processors dedicated exclusively to running Linux workloads, both on LinuxONE and on IBM Z.
2) Channel and I/O subsystem: PR/SM integrates directly with the channel subsystem and network and storage device virtualization, keeping latency low and predictable.
3) Common use: Separates production and test environments, security zones, or different hypervisors into separate partitions. You can have dozens of LPARs depending on the model and configuration.

Hypervisors: z/VM *versus* KVM

Neither hypervisor runs directly on *bare metal* without PR/SM; both operate inside an LPAR defined by PR/SM, and typically we choose one hypervisor per LPAR.

The table below gives an overview of this:

| Criterion | IBM z/VM | KVM for IBM LinuxONE|
| :-: | :-: | :-: |
| Nature | Type 1 hypervisor | Open-source Type 1 hypervisor integrated into the Linux kernel (s390x) |
| Operational focus | High guest density (hundreds of thousands of VMs) and efficient overcommit | Cloud-native automation, standard Linux/KVM APIs and tools |
| I/O devices | Virtualization tightly integrated with the channel ecosystem and traditional management | The host abstracts devices for the guest, such as shared virtual channels and virtio-ccw, virtio-net, and virtio-blk devices |
| Operation | IPL/management control in z/VM | IPL control in KVM |

Container isolation and cryptography

Beyond standard Linux namespace/cgroups isolation and VMs, LinuxONE offers cryptographic computing through IBM Secure Execution for Linux technology (on supported models, such as LinuxONE III/4 and 5).


## Referenced sources

[Linux on IBM Z and LinuxONE](https://www.ibm.com/docs/en/linux-on-systems?topic=linux-z-linuxone)(Nov, 2026)