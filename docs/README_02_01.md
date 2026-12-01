## Pré-requisitos

É necessário que alguns pré-requisitos sejam atendidos, para que a compilação e geração dos pacotes RPMs ocorram com tranquilidade.

*Nota*: Caso ainda não possua crie uma conta no IBM LinuxONE Community, a fim de criar uma instância Linux RHEL 9.8. Aqui um ponto importante: Este documento é dedicado à distribuição RHEL9+, para outras distros adapções deverão ser efetuadas.

*Nota*: Será informado com qual nível de privilégios os comandos deverão ser executados: [ROOT] (via sudo ou logado como root) ou [NPRIV] usuário comum.

1) Validação de hardware, Arquitetura e Repositórios

Confirme o nível de hardware IBM LinuxONE e habilite (se necessário) o repositório CodeReady Linux Builder (CRB), exigido para pacotes -devel do RHEL9.8.<br>
*Nota*: No meu caso, quando criei a instância, não foi preciso ativar o repositório, mas somente instalar os pacotes necessários.

```
# [NPRIV] Validar arquitetura s390x e versão exata do RHEL
uname -m && cat /etc/redhat-release

# Saida esperada
s390x
Red Hat Enterprise Linux release 9.9 (Plow)
```

```
# [NPRIV] Verificar instruções da CPU IBM LinuxONE (facilities)

lscpu | grep -E "Architecture|Model name|Machine type"

# Saida esperada
Architecture:                            s390x
Machine type:                            9175
```

Habilitar repositório CRB (necessário para dependências de desenvolvimento no RHEL 9.8)
```
sudo subscription-manager repos --enable=codeready-builder-for-rhel-9-s390x-rpms
```

2) Instação do Toolchain de Build RPM

Instale as ferramentas necessárias para empacotar o Regina REXX:

```
# [ROOT]

sudo dnf install -y \
rpm-build \
rpmdevtools \
rpmlint \
gcc \
make \
glibc-devel \
ncurses-devel \
readline-devel \
pkgconf-pkg-configsystemd-rpm-macrosbzip2 \
tar \
wget
```

3) Estruturação da Árvore rpmbuild e Aquisição do Fonte Regina REXX

É aconselhável exectar o build sempre como usuário não-privilegiado, evitando corrupção do sistema host no caso do Makefile falhar.


```
# [NPRIV]
#
# Irá criar a árvore de build
# rpmbuild/
# ├── BUILD
# ├── RPMS
# ├── SOURCES
# ├── SPECS
# └── SRPMS

cd ~ # HOME do usuário

rpmdev-setuptree

export REGINA_VER="3.9.7"

cd ~/rpmbuild/SOURCES

# Download do tarball oficial (Nota: o projeto distribui tanto .tar.gz quanto .tar.bz2;

# o .spec refatorado abaixo utiliza o .tar.gz oficial do SourceForge)

wget -O "Regina-REXX-${REGINA_VER}.tar.gz" \
"https://downloads.sourceforge.net/project/regina-rexx/regina-rexx/${REGINA_VER}/Regina-REXX-${REGINA_VER}.tar.gz"

# Gerar hash SHA-256 para auditoria e rastreabilidade em ambientes air-gapped
sha256sum "Regina-REXX-${REGINA_VER}.tar.gz" > "Regina-REXX-${REGINA_VER}.tar.gz.sha256"
```
 