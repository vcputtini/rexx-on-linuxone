## REXX no IBM LinuxONE com RHEL 9

Usando REXX desde os ano 80 e sistemas operacionais UNIX-like também nesse período e nos anos 90 utilizando plataforma baixa, mais especificamente o IBM OS/2 desenvolvi diversos trabalhos em REXX, chegando ao ponto de usar o Watcom VX/REXX for OS/2 para desenvolver sistemas administrativos (Contas à pagar/receber, estoque etc.) com banco de dados IBM DB2, nesse caso por vezes o banco estava no mainframe, noutros usavamos o DB2 para OS/2, entre outros. No início dos anos 2000, tomei conhecimento sobre o Regina REXX, e decidi testa-lo. Percebi imediatamente que se tratava de um interpretador robusto e confiável, então desde aquela época eu uso o Regina REXX.

O REXX é uma linguagem pouco conhecida por usuários de sistemas Linux, e vejo no  LinuxONE uma grande oportunidade para usarmos esta linguagem como facilitadora as operações administrativas e agregando mais poder aos scripts em shell Bash.<br>

Como LinuxONE faz parte da família IBM Z, faz todo o sentido integrar o REXX às rotinas operacionais desta fantástica plataforma.

## ÍNDICE

1. [Apresentação: REXX no IBM LinuxONE com RHEL 9](docs/README_00.md)
2. [Arquitetura do IBM LinuxONE](docs/README_01.md)
3. Instalando o Regina Rexx no IBM LinuxONE (RHEL9.8/s390x)<br>
3.1 [Pré-requisitos/Montagem do Ambiente](docs/README_02_01.md)<br>
3.2 [Arquivo .spec Refatorado para RHEL9/s390x](docs/README_02_02.md)<br>
4. [Configurando o Editor VIM](docs/README_03.md)
5. [Exemplos](docs/README_04.md)
6. [Emulando o LinuxONE/s390x no x86_64](docs/README_05.md)

## [The Rexx Language Association ](https://www.rexxla.org/)
<img src="docs/rexxla.png" alt="markdown language" width="100" height="100">

## LICENSE
Copyright © 2026 by Volnei Cervi Puttini [README FIRST](LICENSE.md)

## CRÉDITOS

- Regina REXX: Copyright © 2025 Mark Hessling, <mark@rexx.org>.
- REXX: IBM; ANSI e Rexx Language Association(RexxLA).
- IBM e LinuxONE: International Business Machines Corporation.
- Red Hat Enterprise Linux (RHEL): Red Hat Inc.
- Linux: Trademark of Linus Torvalds.
- Other brands belong to their owners.
