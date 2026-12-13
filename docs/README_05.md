### **Criando um laboratório para Linux/s390x: Emulando o LinuxONE/s390x no x86_64**

Primeiramente, não pretendo ser muito extenso nesse texto. Todos os procedimentos estão disponíveis no Github: [https://github.com/vcputtini/rexx-on-linuxone](https://github.com/vcputtini/rexx-on-linuxone), já que estou usando este ambiente para desenvolvimento de automação em linguagem REXX e empacotamento de aplicações nativas no Linux/s390x.

Conseguir ter acesso a um mainframe LinuxONE, pode ser um processo frustrante, já que devido aos custos de processamento e outros fatores comerciais envolvidos, a liberação de uso do sistema com o objetivo de aprendizado, testes, etc, acaba por ser bastante restrito. Aí temos um pequeno paradoxo: A IBM divulga e incentiva o uso e aprendizado, mas quando o assunto é ter acesso direto ao ambiente, ai realmente eles complicam/elitizam bastante.

Porém, atualmente, para este fim, existe a IBM LinuxONE Community Cloud, mantida pela Universidade Marist (EUA) e a IBM. Mediante um registro, você poderá ter acesso a um instância de VM, por exemplo um RHEL9, rodando nativamente no LinuxONE. Porém este acesso tem certas regras e limitações, então nem tudo poderá ser feito no sistema. E é aí que entra a emulação do s390x em um host x86_64, para servir de apoio.

![](./linuxone-login.png)

**Um pouco sobre a arquitetura IBM LinuxONE**

No LinuxONE (s390x) a virtualização trabalha em camadas hieárquicas com suporte direto de hardware e firmware. As partições são rigidamente isoladas, permitindo consolidação em alta densidade de máquinas virtuais e computação isolada para contêiners.

É importante sabermos que apesar de estarmos utilizando um sistema Linux como VM, o hardware não é padrão x86_64, sendo na verdade um mainframe IBM Z, dedicado a processamento massivo com alta segurança de sistemas Linux-based.

Como se trata de uma maquina da classe dos mainframes, a arquitetura s390x (64bits, big-endian) muito diferente do hardware x86_64 (little-endin), como podemos ver na tabela a seguir:

### Principais diferenças frente a servidores x86_64

| **Dimensão** | **Servidor x86_64 convencional** | **IBM LinuxONE (s390x)** |
| - | - | - |
| **Arquitetura e *endianness*** | CISC *little-endian* (x86_64); foco em *scale-out* com muitos nós físicos | *Mainframe* *big-endian* (s390x) com núcleos IFL; foco em *scale-up* e alta consolidação |
| **Virtualização e partição** | Hypervisor de software/firmware sobre hardware padrão (KVM, VMware, Hyper-V) | **PR/SM** no firmware/hardware cria LPARs isoladas, podendo rodar KVM ou z/VM no topo |
| **Subsistema de I/O** | Barramento PCIe direto por dispositivo, com interrupções e controladores distribuídos | **Channel Subsystem** com *Channel Command Words* (CCWs) e processadores de canal dedicados |
| **Rede interna entre VMs/LPARs** | Tráfego atravessa switches físicos ou vSwitches/OVS em memória | **HiperSockets** e **SMC** (*Shared Memory Communications*) movem pacotes em memória sem sair do hardware |
| **Criptografia e resiliência** | Criptografia frequentemente configurada por camada/aplicação; redundância em nível de servidor | Aceleração criptográfica no chip e memória RAIM; componentes hot-swap e tolerância a falhas de hardware |
| **Armazenamento nativo e DASD** | Discos SATA, NVMe ou SCSI/FC (`/dev/nvmeXnY`, `/dev/sdX`), particionados com MBR ou GPT. | Volumes **DASD** (ECKD/FBA, exigindo `dasdfmt` e `fdasd` antes de XFS/ext4/LVM), LUNs **FCP** e NVMe nativos, identificados por *bus ID* (`0.0.<devno>`). |
| **Compatibilidade de software** | Binários nativos x86_64 (padrão de mercado em nuvem e *on-premise*) | Exige compilação/imagem para **s390x**; aplicações fechadas sem suporte a s390x não rodam nativamente |


Rodar cargas de trabalho **s390x** (a arquitetura de mainframes e servidores LinuxONE) em um host **x86_64** no dia a dia é uma forma prática de testar compilação, empacotamento, automação e comportamento de sistema operacional sem depender de hardware dedicado em todas as etapas. Com **QEMU/KVM** e **libvirt** no **Fedora 45** hospedando um convidado **Rocky Linux 10**, você consegue montar um laboratório local reproduzível e rápido de iterar.

### **O roteiro a seguir tanta descomplicar a vida de quem está vendo o cenário pela primeira vez**

**Algumas observações sobre desempenho**

Diferentemente de instanciarmos uma VM nativa Linux/Linux no x86_64, quando fazemos a emulação entre arquiteturas de hardware distintas, infelizmente, termos uma queda no desempenho da VM. É possível fazer otimizações na configuração da máquina convidada, o que melhora seu desempenho geral, mas dificilmente será suficiente para uso em produção.

### Por que emular s390x em x86_64 mais atenção

Quando o host é `x86_64` e o convidado é `s390x`, o QEMU não usa aceleração por hardware KVM da mesma forma que em guests `x86_64`; ele recorre à tradução binária dinâmica via **TCG (Tiny Code Generator)**. Além disso, a arquitetura `s390x` tem particularidades que mudam a abordagem em relação a uma VM comum:

- **Barramento e dispositivos CCW:** Em vez de depender apenas de barramentos PCI tradicionais para tudo, dispositivos virtio no guest `s390x` frequentemente usam endereçamento **CCW** (`address type='ccw'`), o que exige atenção em parâmetros como filas e tamanhos de anel (`tx_queue_size` e `rx_queue_size`).

- **Console SCLP:** A saída inicial do kernel e do instalador em `s390x` passa pelo console SCLP (`console=t	tysclp0`), o que é fundamental para acompanhar o boot e a instalação em modo texto via terminal.

- **Custo de tradução e I/O:** Como o TCG traduz instruções entre arquiteturas e endianness distintas, isolar threads de I/O (`iothreads`), fixar afinidade de CPU quando fizer sentido e evitar serviços pesados desnecessários no guest fazem diferença perceptível no tempo de boot e nos testes.

### Roteiro para montar o laboratório (Fedora 45 + Rocky Linux 10)

Aconselho usar o Rocky Linux devido a sua compatibilidade com o RHEL, já que no caso de ter inicido seu projeto numa instâncias real LinuxONE/RHEL, fica mais simples transportar para o ambiente emulado.

1. **Prepare o host no Fedora 45:** Instale os pacotes de virtualização do `libvirt`, `qemu-system-s390x` e `virt-install`, garanta que o serviço `libvirtd` / `virtqemud` esteja ativo e verifique o espaço em disco e a ponte de rede (`br0` ou rede gerenciada) onde a VM conectará.

2. **Defina a máquina e o armazenamento:** Crie um domínio `s390x` com máquina `s390-ccw-virtio` e disco `qcow2` usando `virtio` com `cache=none`, `io=io_uring` e `discard=unmap` para reduzir sobrecarga de I/O.

3. **Instale o Rocky Linux 10 via `--location`:** Aponte o `virt-install` para a árvore de instalação `s390x` do Rocky Linux 10 e passe `console=ttysclp0` (e `inst.text` se preferir instalação via terminal) nos argumentos extras do kernel para acompanhar o instalador diretamente no console.

4. **Ajuste o ambiente do guest após o primeiro boot:** Em emulação TCG, serviços como o `kdump` podem demorar vários minutos para armar o kernel de captura de falhas durante a inicialização. Em laboratórios onde você não precisa de crash dump, desabilitar o `kdump.service` e remover a reserva `crashkernel` nas entradas de boot acelera os reinícios e libera memória para o sistema.

5. **Valide e versiona sua configuração:** Exporte e revise o XML do domínio no `libvirt` (`virsh dumpxml`) para garantir que o dispositivo de rede (`virtio-net-ccw`) e os controladores estejam dentro dos limites suportados pela versão do QEMU instalada no host.

### O que você ganha com esse laboratório

- **Ambiente de testes local:** Ideal para validar scripts, compilações e comportamentos específicos de `s390x` antes de rodar em ambientes maiores.

- **Ciclo rápido de experimentação:** Permite tirar snapshots de disco (`qcow2`), testar alterações de configuração e restaurar o estado inicial em segundos.

- **Base para automação:** Facilita padronizar definições XML e comandos de provisionamento para recriar o laboratório sempre que necessário.

#### **Conte-me:**

Se você já montou ou está montando um lab `s390x` em host `x86_64`, qual foi o maior gargalo ou erro que você enfrentou no boot ou na rede?

**Referências**

IBM. **Integrated Facility for Linux (IFL)**. Armonk, NY, [2025/2026]. Disponível em: [https://www.ibm.com/products/integrated-facility-for-linux](https://www.ibm.com/products/integrated-facility-for-linux). Acesso em: 25 nov. 2026.

IBM. **IBM zSystems and Linux One: PR/SM Planning Guide**. Edition SB10-7178-01. Poughkeepsie, NY, 2023. Disponível em: [https://www.ibm.com/docs/en/module_1687296212988/pdf/SB10-7178-01.pdf](https://www.ibm.com/docs/en/module_1687296212988/pdf/SB10-7178-01.pdf). Acesso em: 25 nov. 2026.

RED HAT. **Red Hat Enterprise Linux 9.8 Release Notes**. [Raleigh, NC], 2026. Disponível em: [https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html/9.8_release_notes/architectures](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html/9.8_release_notes/architectures). Acesso em: 25 nov. 2026.

