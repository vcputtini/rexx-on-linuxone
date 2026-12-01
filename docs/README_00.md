**REXX no IBM LinuxONE com RHEL 9**

Neste projeto vamos utilizar o REXX como linguagem para automação em 
ambientes IBM LinuxONE (s390x) com o RHEL9 ou superior. Desse modo
poderemos combinar a clareza e a portabilidade do REXX com os recursos 
nativos do Linux e do systemd.

O REXX (Restructured Extented Executor) é uma linguagem criada pela 
IBM a qual é amplamente utilizada nos seus sistemas z/OS para automação
de dados e integração com os sistemas legados. Possui uma sintaxe 
simples e legível, o que facilita o aprendizado, sem abrir mão da 
flexibilidade necessária para rotinas operacionais complexas.([rexxinfo.org](https://rexxinfo.org/reference/articles/regina.pdf?share_frome=aipt))

**Por que usar o REXX no LinuxONE?**

Nas plataformas IBM LinuxONE que integram cargas nativas como LPARs, KVM, z/VM, armazenamendo e serviços de rede, é muito comum a convivência com rotinas administrativas herdadas do ecossistema IBM Z, e o REXX cumpre sua função proporcionando uma camada de scripting legível, portável e baixo custo de manutenção, como:

    - Diagnóstico e coleta de informações do ambiente.
    - Orquestração de comandos e integração entre processos.
    - Validação de entradas, parsing de arquivos e regras operacionais.
    - Reaproveitamento de bibliotecas e lógicas desenvolvidas 
      originalmente para o z/OS, z/VM e AIX.
    - Automações cotidianas, sem a dependência de frameworks pesados.


No RHEL 9, o REXX pode ser executado por interpretadores como o **Regina REXX**([regina-rexx.sourceforge.io](https://regina-rexx.sourceforge.io/)) e se
integra naturalmente aos recursos modernos do sistema,incluindo systemd, 
variáveis de ambiente, controle de serviços e ferramentas administrativas 
nativas: ([rexxinfo.orgdocs.redhat.com](https://rexxinfo.org/reference/articles/regina.pdf?share_frome=aipt))

**Bash e REXX: papéis complementares**

A abordagem recomendada é usar Bash como camada de integração e REXX como motor
de lógica, parsing e decisão.

| **Objetvo** | **Executar em** |
| - | - |
| Preparação do ambiente e variáveis de ambiente | Bash |
| Locks de execução com flock | Bash |
| Redirecionamento de descritores com systemd | Bash |
| Códigos de retorno e integração com systemd | Bash |
| Parsing, validações e regras de negócio | REXX |
| Manipulação estruturada de strings | REXX |
| Cáculos com precisão decimal | REXX |
| Orquestração de comandos e decisões operacionais | REXX |

Olhando de maneira prática temos que o Bash prepara o ambiente, controla ocorrências, redireciona saídas e retorna códigos de status do systemd e comandos nativos. Já o REXX foca a lógica do negócio, o processamento de dados e as decisões de automação.

Ou seja, usamos o Bash para interagir nativamente com comandos e sistema operacional e o REXX para controlar essa interação.

**Algumas das vantagens em se usar o REXX**

No Bash, geralmente usamos chamadas a comandos externos para tratar certas situações como: tarefas de manipulação de strings geralmente são passas aos comandos awk, sed ou cut, por exemplo. Se estivermos utilzando o REXX não iremos precisar dessa interação, já que temos a instrução PARSE, a qual nos permite extrair, dividir e atribuir valores por delimitadores ou posições fixas de modo direto e legível.

**Como exemplo temos:**

    - PARSE VAR: Analisa o conteúdo de uma variável.
    - PARSE VALUE: Analisa uma expressão ou valor informado.
    - PARSE PULL: Lê e analisa uma linha de fila de entrada.


**Reduzindo drasticamente a necessidade do uso de comandos externos, o que evita a criação de processos filhos.**


**Aritmética decimal**

É fato que o Bash não trata números de precisão, sendo que nativamente trabalha apenas com inteiros de 64 bits. O que nos leva novamente a necessidade do uso de comandos externos para trabalhar com números de ponto flutuante ou precisão maior.

O REXX executa aritmética decimal com precisão configurável por da instrução NUMERIC DIGITS. Sendo que essa abordagem e útil para cálculos operacionais, validações e conversões em que erros de arredondamento binário podem gerar resultados arbitrários.([rexxinfo.orgmanpages.ubuntu.com ](https://manpages.ubuntu.com/manpages/trusty/man1/regina.1.html?share_frome=aipt))


Exemplos:


```
    NUMERIC DIGITS 12

    __resultado = 1234.56 * 2

    SAY __resultado

```

**Execução de comandos Linux**

O REXX é poderoso o suficiente para também executar comandos, permitindo a chamada de utilitários de modo estruturado e seguro. A instrução ADDRESS SYSTEM é a responsável por executar comandos externos e capturar a saída em uma *stem*, facilitando o tratamento dentro script.**

Exemplo: ```ADDRESS SYSTEM “df -h” WITH OUTPUT STEM __saida```

A documentação do Regina REXX descreve o uso de ADDRESS SYSTEM com redirecionamento de entrada e saída, incluindo a captura de resultados em variáveis do tipo stem.([rexxinfo.org ](https://rexxinfo.org/reference/articles/regina.pdf?share_frome=aipt))

**Estrutura de código mais previsível**

Scripts Bash extensos podem se tornar difíceis de revisar quando combinam expansões de variáveis, redirecionamentos, subshells e regras de
quoting. O REXX oferece construções mais explícitas, como: 
Blocos ```DO ... END```
Estruturas condicionais ```SELECT, WHEN e OTHERWISE```
, sub-rotinas e procedimentos, além de
tratamento de condições com ```SIGNAL ON ERROR```, ```SIGNAL ON NOVALUE``` e ```SIGNAL ON SYNTAX```.<br>
Esses recursos tornam o fluxo de execução mais legível e facilitam revisões de código, depuração e manutenção.

**Reaproveitamento de ativos IBM Z**

Uma das principais vantagens desta abordagem é a possibilidade de reaproveitar lógicas REXX existentes no ecossistema IBM Z. Bibliotecas de validação, parsers, regras operacionais e rotinas administrativas desenvolvidas para z/OS, z/VM ou AIX podem ser adaptadas para execução no LinuxONE com RHEL 9. 
Permitindo a redução de duplicação de lógica entre plataforma, preservar o base de conhecimento já validado, facilitar a migração e a integração das rotinas legadas, além de manter uma base de automação mais consistente entre ambientes IBM Z e Linux.

**Integração com systemd **

No RHEL 9, o systemd é o gerenciador de serviços e unidades do sistema. Ele permite definir variáveis de ambiente por meio da opção
```EnvironmentFile``` na seção ```[Service]``` de um arquivo ```.service```.([docs.redhat.comdocs.redhat.comdocs.fedoraproject.org](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/pdf/using_systemd_unit_files_to_customize_and_optimize_your_system/Red_Hat_Enterprise_Linux-9-Using_systemd_unit_files_to_customize_and_optimize_your_system-en-US.pdf?share_frome=aipt))