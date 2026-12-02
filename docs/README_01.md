# Arquitetura IBM LinuxONE

No LinuxONE (s390x) a virtualização trabalha em camadas hieárquicas com suporte direto de hardware e firmware. As partições são rigidamente isoladas, permitindo consolidação em alta densidade de máquinas virtuais e computação isolada para contêiners.


![](linuxone-arch.png)

## Particionamento LPAR(PR/SM)

O PR/SM (Processor Resource/System Manager) é a base por trás de toda a virutalização do sistema, sendo que nada roda fora de uma LPAR(Logical Partition).

A LPAR proporciona os seguintes serviços:

1) Isolamento imposto por hardware: cada LPAR recebe alocação controlada de processodarores IFLs (Integrated Facility for Linux), que são processadores físicos dedicados exclusivamente à execução de cargas de trabalho Linux, tanto no LinuxONE quanto no IBM Z.
2) Subsistema de canais e I/O: o PR/SM se integra diretamente ao subsistema de canais e à virtualição de dispositivos de rede e armazenamento, desse modo mantém a latência baixa e a previsibilidade.
3) Uso comum: Separa ambientes de produção e testes, zonas de segurança ou diferentes hipervisores em partições separadas. Pode-se ter dezenas de LPARs dependendo do modelo e a configuração.

Hipervisores: Z/VM *versus* KVM

Nenhum dos hipervisores rodam diretamente no *bare metal* sem o PR/SM; ambos operam dentro de uma LPAR definida pelo PR/SM, sendo que, geralmente escolhemos um hipervisor por LPAR.

A tabela a seguir nos dá um visão geral disso:

| Critério | IBM z/VM | KVM para IBM LinuxONE|
| :-: | :-: | :-: |
| Natureza | Hipervisor Tipo 1 | Hipervisor Tipo 1 open source integrado ao kernel Linux (s390x) |
| Foco opecional | Alta densidade de guests (centenas de milhares de VMs) e overcommit eficiente | Automação cloud-native, APIs/ferramentas padrão Linux/KVM |
| Dispositivos de I/O | Virtualização com forte integração ao ecosistema de canais e gestão tradicional | O host abstrai dispositivos para o guest, tais como canais virtuais compartilhados e dispositivos virtio-ccw, virtio-net e virtio-blk |
| Operação | Controle de IPL/gerenciamento no z/VM | Controle de IPL no KVM |

Isolamento de contêiners e cryptografia

Além do isolamento padrão de namespaces/cgroups do Linux e de VMs, o LinuxONE oferece computação criptografica por meio da tecnologia IBM Secure Execution for Linux (em modelos compatíveis, como o LinuxONE III/4 e 5).


## Fontes consultadas

[Linux on IBM Z and LinuxONE](https://www.ibm.com/docs/en/linux-on-systems?topic=linux-z-linuxone)(Nov, 2026)
