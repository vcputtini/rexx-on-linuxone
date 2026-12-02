## Prerequisites

A few prerequisites need to be met so that compiling and building the RPM packages goes smoothly.

*Note*: If you don't have one yet, create an IBM LinuxONE Community account in order to spin up a Linux RHEL 9.8 instance. One important note: This document is dedicated to the RHEL9+ distribution; for other distros, adjustments will be needed.

*Note*: We will indicate the privilege level required to run each command: [ROOT] (via sudo or logged in as root) or [NPRIV] regular user.

1) Hardware, Architecture, and Repository Validation

Confirm the IBM LinuxONE hardware level and enable (if needed) the CodeReady Linux Builder (CRB) repository, required for RHEL9.8 -devel packages.<br>
*Note*: In my case, when I created the instance, I didn't need to enable the repository, only install the required packages.

```
# [NPRIV] Validate s390x architecture and exact RHEL version
uname -m && cat /etc/redhat-release

# Expected output
s390x
Red Hat Enterprise Linux release 9.9 (Plow)
```

```
# [NPRIV] Check IBM LinuxONE CPU instructions (facilities)

lscpu | grep -E "Architecture|Model name|Machine type"

# Expected output
Architecture:                            s390x
Machine type:                            9175
```

Enable CRB repository (needed for development dependencies on RHEL 9.8)
```
sudo subscription-manager repos --enable=codeready-builder-for-rhel-9-s390x-rpms
```

2) Installing the RPM Build Toolchain

Install the tools needed to package Regina REXX:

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

3) Setting Up the rpmbuild Tree and Fetching the Regina REXX Source

It is advisable to always run the build as a non-privileged user, avoiding corruption of the host system in case the Makefile fails.


```
# [NPRIV]
#
# Will create the build tree
# rpmbuild/
# ├── BUILD
# ├── RPMS
# ├── SOURCES
# ├── SPECS
# └── SRPMS

cd ~ # User HOME

rpmdev-setuptree

export REGINA_VER="3.9.7"

cd ~/rpmbuild/SOURCES

# Download official tarball (Note: the project distributes both .tar.gz and .tar.bz2;

# the refactored .spec below uses the official .tar.gz from SourceForge)

wget -O "Regina-REXX-${REGINA_VER}.tar.gz" \
"https://downloads.sourceforge.net/project/regina-rexx/regina-rexx/${REGINA_VER}/Regina-REXX-${REGINA_VER}.tar.gz"

# Generate SHA-256 hash for auditing and traceability in air-gapped environments
sha256sum "Regina-REXX-${REGINA_VER}.tar.gz" > "Regina-REXX-${REGINA_VER}.tar.gz.sha256"
```