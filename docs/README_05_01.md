1. [Considerações sobre LinuxONE/RHEL Compatível](#1-Considerações-sobre-LinuxONE/RHEL)
2. [Arquitetura e Desafios da Emulação s390x](#2-arquitetura-e-desafios-da-emulação-s390x)
3. [Pré-requisitos e Preparação do Host (Fedora)](#3-pré-requisitos-e-preparação-do-host-fedora)
4. [Instalação Rápida](#4-instalacao-rapida)
5. [Detalhamento sobre Instalação com Otimização](#5-instalacao-otimizada)


## 1. Considerações sobre LinuxONE/RHEL Compatível 

1. **Performance sob TCG:** Como cada instrução z/Architecture é traduzida em tempo real para x86_64, **2 vCPUs** e **2–4 GB de RAM** costumam ser suficientes para validar scripts, `systemd`, `zipl`/IPL ou builds pequenos, mas instalações completas via Anaconda podem levar um tempo maior que considerados normais. 
2. **Recursos de hardware IBM Z:** Recursos específicos de hardware como acesso ao direto aos discos *DASD*, *Protected Virtualization* (PV), *AP queue* (`vfio-ap`) / criptografia CPACF em hardware ou topologia polarizada dependem de suporte do host/emulação e não equivalem a um LPAR/z/VM de produção. 
3. **Barramento e dispositivos CCW:** Em vez de depender apenas de barramentos PCI tradicionais para tudo, dispositivos virtio no guest `s390x` frequentemente usam endereçamento **CCW** (`address type='ccw'`), o que exige atenção em parâmetros como filas e tamanhos (`tx_queue_size` e `rx_queue_size`).
4. **Console SCLP:** A saída inicial do kernel e do instalador em `s390x` passa pelo console SCLP (`console=t	tysclp0`), o que é fundamental para acompanhar o boot e a instalação em modo texto via terminal.

## 2. Arquitetura e Desafios da Emulação s390x

Ao executar uma VM `s390x` em um servidor ou na sua estação de trabalho `x86_64`, não é possível utilizar aceleração direta por hardware (KVM/AMD-V/Intel VT-x) para execução nativa de instruções, pois as arquiteturas possuem conjuntos de instruções e *endianness* opostos (`s390x` é **Big Endian**, `x86_64` é **Little Endian**).

O desempenho é outro fator que mecere um pouco de atenção, apesar de que não usaremos a VM 's390x' para missão crítica e afins. 

Então para conseguirmos um desempenho aceitável para compilação (RPMs, C/C++, REXX, OpenVPN, ...) e testes de sistema, podemos aplicar como regra geral os conceitos abaixo:

* **MTTCG (Multi-Threaded TCG):** Tradução binária dinâmica paralela com cache de blocos expandido (`tb-size=1024`).
* **CPU Pinning & SMT Isolation:** Isolamento de vCPUs em núcleos físicos dedicados, deixando threads secundários (SMT) para emulação e I/O.
* **HugePages & SoftMMU:** Redução drástica de *TLB misses* na tradução de endereços em software.
* **Barramento CCW (`virtio-ccw`):** Uso correto de endereçamento Channel Command Word nativo do `s390x` com `io_uring`, `iothreads` e `vhost-net`.

Porém, as questões sobre o desempenho são muito dinâmicas e devem ser estudas conforme o caso.

## 3. Pré-requisitos e Preparação do Host (Fedora)

> **Ambiente de Referência:** Host AMD Ryzen 7 5700G (8 cores / 16 threads, 32 GB RAM) rodando Fedora 44/45 e para a VM iremos usar o Rocky Linux 10,

### 3.1. Instalação dos pacotes necessários

```bash
sudo dnf install -y \
  @virtualization \
  qemu-system-s390x \
  virt-install \
  libvirt-client \
  libguestfs-tools \
  kernel-tools
```

### 3.2. Habilitação do daemon de virtualização

```bash
sudo systemctl enable --now libvirtd
```

### 3.3. Criação da Interface Bridge para a VM

Para acessar a VM via ssh user@IPADDR, deve-se configurar uma interface de ponto (bridge) e designa-la para uso da VM.  

### 3.4. Criação do diretório e imagem QCOW2 pré-alocada

Pré-alocar os metadados e definir `cluster_size=65536` evita penalidades de alocação dinâmica durante escritas intensivas:

```bash
sudo mkdir -p /mnt/vmsystems/s390x/system

sudo qemu-img create -f qcow2 \
  -o preallocation=metadata,cluster_size=65536 \
	  /mnt/vmsystems/s390x/system/vm-100-s390x-disk01.qcow2 40G
```

## 4. Instalação Rápida

### 4.1. Criando o ambiente para o Laboratório

Criando a área de trabalho no Fedora
```
sudo mkdir -p /mnt/vms390x/images /mnt/vms390x/system
```

Baixando a imagem de instalação do Rocky Linux 10.
Voce poderá optar pela ISO completa ou a mínima. Porém aconselhamos o uso da imagem mínima, e instalar quando necessários pacotes adicionais. Isso economiza tempo de instalação e garante um ambiente despoluído.
```
cd /mnt/vms390x/images

# ISO Mininal
wget https://download.rockylinux.org/pub/rocky/10/isos/x86_64/Rocky-10.3-x86_64-minimal.iso

# ISO Completa
wget https://download.rockylinux.org/pub/rocky/10/isos/x86_64/Rocky-10.3-x86_64-dvd1.iso
```

Provisionando a imagem para instalação da VM
```
cd /mnt/vms390x/system

# NOTA: A imagem deve ter ao menos 15G

sudo qemu-img create -f qcow2 \
-o preallocation=metadata,cluster_size=65536 vm-100-s390x-disk01.qcow2 40G

```

Criando o script de instalação mínimo (sem otimizações).
```
# Use root/sudo

cd /mnt/vms390x

# Execute os comandos abaixo:

cat << 'EOF' > install.sh
#!/bin/env bash

# Destine ao menos 2 vcpus
__SOCKETS="1"
__CORES="2"
__THREADS="1"
__VCPUS="2"

__VM_UUID=$(uuidgen 2>/dev/null || uuid) || true

# Nota:
# 1) O parametro --ram VALOR, deve ter VALOR >= 2048
# 2) Sera criada uma VM com IP dinânico
# 3) IMPORTANTE: 
#    DEVE ser configurado o parametro --cpu max : Habilita todos os recursos
#    suportados pelo acelerador no host atual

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
  --os-variant fedora-unknown \
  --network network=default,model=virtio \
  --graphics none \
  --console pty,target_type=sclp

EOF

# Executar o script
chmod 0755 install.sh
./install.sh

```


## 5. Detalhamento sobre Instalação com Otimização

*Em progresso*