## Refactoring the .spec File for IBM LinuxONE (s390x)/RHEL9.8

1) Understanding what changed and why between the official .spec and s390x:

The original .spec file distributed by the upstream project has severe non-conformities for enterprise RHEL 9.8 environments on mainframe (s390x):

| Component/ Directive | Issue in Upstream .spec | Impact on IBM LinuxONE/RHEL9.8(s390x) | Fix Applied |
| :-: | :-: | :-: | :-: | 
| %define debug_package %{nil} | Disables debuginfo and build-id generation | Violates Red Hat standards, preventing core dump analysis via GDB/crash in LPARs | Removed. Kept only the standard RHEL9 debuginfo and annobin pipeline |
| Build flags: ./configure / make | Invokes bare ./configure and make without RPM macros | Ignores RHEL9 security CFLAGS/LDFLAGS (-fstack-protector-strong, -D_FORTIFY_SOURCE=2, PIE, RELRO) and architectural optimizations -march=z13/z14/z15, per the RHEL+ s390x baseline | Replaced with %configure and %make_build, which inject -j$(nproc) and redhat-rpm-config flags |
| Multilib/ /usr/lib64 | Relies on manual expansions. Does not force 64-bit in Regina's configure | Regina REXX's old configure tends to install libraries into /usr/lib instead of /usr/lib64 on s390x systems | Explicitly passing --enable-64bit and --libdir=${__libdir} (/usr/lib64) |
| BuildRoot and rm fr %{buildroot} | Legacy tags and cleanup (from RPM 4.4 / RHEL 5). | Obsolete and unnecessary in RPM 4.16+ (RHEL 9.8), generating rpmlint warnings | Removed |
| Init Conditionals (Upstart/SysV/Insserv) | Dead blocks for upstart, chkconfig, and insserv | Clutters the .spec and risks broken scriptlets; RHEL 9 uses systemd exclusively. | Removed legacy; standardized with %systemd_post, %systemd_preun, and %systemd_postun_with_restart macros |
| updatealternatives and %ghost | Uses touch in %install to create files in /etc/alternatives and marks %{_bindir}/rexx as both a regular file and %ghost | Integrity check conflict (rpm -V regina-rexx will fail with S.5....T or M on symlinks managed by alternatives) | Removed touch in /etc/alternatives; kept only %ghost on mount points managed by updatealternatives |
| Build and Runtime Dependencies | BuildRequires: gcc ncursesdevel readline-devel pkgconfig systemd; missing make, bzip2, systemd-rpm-macros | Build failure in minimal environments (Mock / Koji / Satellite / air-gapped) where make and systemd macros are not pre-installed | Added make, bzip2, systemd-rpm-macros, and gcc-c++ (if needed for extensions) |
| Tarball Name (Source) | Declares Source: %{name}- %{version}.tar.bz2, while the guide attaches Regina-REXX-3.9.7.tar.gz | Immediate File not found error during rpmbuild | Standardized Source0 to the official tarball and added ExclusiveArch: s390x (or validated multi-arch support) |
| Macro %{dist} | The official .spec uses .${?dis}, however in Red Hat Enterprise Linux (RHEL9), the %{dist} macro already includes the leading dot by default, expanding to .el9. | If used as originally written, generated packages will have duplicate .el9: (...).el9.el9(...) | Adjusted syntax to: Release: 3${?dis?}, without a manually added dot |

2) Working regina-rexx.spec file

You should save the content below to ~/rpmbuild/SPECS/regina-rexx.spec:

```
# ==============================================================================
# RPM Spec File: Regina REXX Interpreter
# Target Platform: IBM LinuxONE / IBM Z (s390x) - Red Hat Enterprise Linux 9.8
# Architecture Compliance: FHS 3.0, RHEL 9 Packaging Guidelines, Systemd Native
# By: Volnei Cervi Puttini <vcputini@vcplinux.com.br>
# ==============================================================================

%global libname       libregina3
%global upstream_name regina-rexx

%undefine _debugsource_packages

Name:           regina-rexx
Version:        3.9.7
Release:        3%{?dist}
Summary:        ANSI-compliant Regina REXX interpreter for IBM LinuxONE (s390x)
License:        LGPL-2.0-or-later
Packager:       Volnei Cervi Puttini <vcputini@vcplinux.com.br>
URL:            https://regina-rexx.sourceforge.io/
Source0:        https://downloads.sourceforge.net/project/regina-rexx/regina-rexx/%{version}/%{upstream_name}-%{version}.tar.gz


ExclusiveArch:  s390x

BuildRequires:  gcc
BuildRequires:  make
BuildRequires:  glibc-devel
BuildRequires:  ncurses-devel
BuildRequires:  readline-devel
BuildRequires:  pkgconf-pkg-config
BuildRequires:  systemd-rpm-macros
BuildRequires:  tar
BuildRequires:  gzip
BuildRequires:  bzip2

Requires:       %{libname}%{?_isa} = %{version}-%{release}
Requires(pre):  shadow-utils
Requires(post): %{_sbindir}/update-alternatives
Requires(postun): %{_sbindir}/update-alternatives
%{?systemd_requires}

Provides:       rexx = %{version}-%{release}
Obsoletes:      Regina-REXX < %{version}-%{release}

%description
Regina is an implementation of a REXX interpreter compliant with the ANSI
Standard for REXX (X3.274-1996) for IBM LinuxONE / IBM Z (s390x) on RHEL 9.

%package -n %{libname}
Summary:        Regina REXX runtime shared libraries
Obsoletes:      Regina-REXX-lib < %{version}-%{release}

%description -n %{libname}
This package provides the core shared runtime libraries (libregina) and
regutil external function package required to execute REXX programs and
native C/C++ applications linked against Regina REXX on s390x

%package -n %{libname}-devel
Summary:        Regina REXX development headers and libraries
Requires:       %{libname}%{?_isa} = %{version}-%{release}
Requires:       pkgconf-pkg-config
Obsoletes:      Regina-REXX-devel < %{version}-%{release}
Obsoletes:      regina-rexx-devel < %{version}-%{release}

%description -n %{libname}-devel
Header files (rexxsaa.h), link libraries, and pkg-config metadata for
developing with Regina REXX on s390x.

%package doc
Summary:        Regina REXX reference documentation
BuildArch:      noarch

%description doc
PDF reference manuals for Regina REXX and regutil.

%prep
%autosetup -n %{upstream_name}-%{version}

%build
%configure \
    --enable-64bit \
    --with-addon-dir=%{_libdir}/%{name}/addons \
    --sysconfdir=%{_sysconfdir}
%make_build

%install
install -d %{buildroot}%{_bindir}
install -d %{buildroot}%{_libdir}/pkgconfig
install -d %{buildroot}%{_libdir}/%{name}/%{version}
install -d %{buildroot}%{_libdir}/%{name}/addons
install -d %{buildroot}%{_includedir}
install -d %{buildroot}%{_mandir}/man1
install -d %{buildroot}%{_datadir}/%{name}/examples
install -d %{buildroot}%{_unitdir}

%make_install installsystemd systemdinstallpath=%{_unitdir}

chmod 0755 %{buildroot}%{_bindir}/*
chmod 0755 %{buildroot}%{_libdir}/libregina.so.*
find %{buildroot}%{_libdir}/%{name} -type f -name "*.so*" -exec chmod 0755 {} +

mv %{buildroot}%{_bindir}/rexx %{buildroot}%{_bindir}/rexx-%{name}
mv %{buildroot}%{_mandir}/man1/rexx.1.gz %{buildroot}%{_mandir}/man1/rexx-%{name}.1.gz
mv %{buildroot}%{_bindir}/rxqueue %{buildroot}%{_bindir}/rxqueue-%{name}
mv %{buildroot}%{_mandir}/man1/rxqueue.1.gz %{buildroot}%{_mandir}/man1/rxqueue-%{name}.1.gz

install -d %{buildroot}%{_sysconfdir}/alternatives
# ln -sf %{_sysconfdir}/alternatives/rexx %{buildroot}%{_bindir}/rexx
# ln -sf %{_sysconfdir}/alternatives/rexx.1.gz %{buildroot}%{_mandir}/man1/rexx.1.gz
# ln -sf %{_sysconfdir}/alternatives/rxqueue %{buildroot}%{_bindir}/rxqueue
# ln -sf %{_sysconfdir}/alternatives/rxqueue.1.gz %{buildroot}%{_mandir}/man1/rxqueue.1.gz
ln -sf ../../etc/alternatives/rexx %{buildroot}%{_bindir}/rexx
ln -sf ../../../../etc/alternatives/rexx.1.gz %{buildroot}%{_mandir}/man1/rexx.1.gz
ln -sf ../../etc/alternatives/rxqueue %{buildroot}%{_bindir}/rxqueue
ln -sf ../../../../etc/alternatives/rxqueue.1.gz %{buildroot}%{_mandir}/man1/rxqueue.1.gz

%pre
getent group rxstack >/dev/null || groupadd -r rxstack
getent passwd rxstack >/dev/null || \
    useradd -r -g rxstack -d / -s /sbin/nologin -c "Regina REXX Stack Daemon" rxstack
exit 0

%post
%systemd_post rxstack.service
%{_sbindir}/update-alternatives --install %{_bindir}/rexx rexx %{_bindir}/rexx-%{name} 15 \
    --slave %{_bindir}/rxqueue rxqueue %{_bindir}/rxqueue-%{name} \
    --slave %{_mandir}/man1/rexx.1.gz rexx.1.gz %{_mandir}/man1/rexx-%{name}.1.gz \
    --slave %{_mandir}/man1/rxqueue.1.gz rxqueue.1.gz %{_mandir}/man1/rxqueue-%{name}.1.gz

%preun
%systemd_preun rxstack.service
if [ "$1" -eq 0 ]; then
    %{_sbindir}/update-alternatives --remove rexx %{_bindir}/rexx-%{name}
fi

%postun
%systemd_postun_with_restart rxstack.service

%ldconfig_scriptlets -n %{libname}

%files
%license COPYING-LIB
%doc README.397 BUGS TODO
%{_bindir}/regina
%{_bindir}/rexx-%{name}
%{_bindir}/rxqueue-%{name}
%{_bindir}/rxstack
%ghost %{_bindir}/rexx
%ghost %{_bindir}/rxqueue
%{_mandir}/man1/regina.1*
%{_mandir}/man1/rxstack.1*
%{_mandir}/man1/rexx-%{name}.1*
%{_mandir}/man1/rxqueue-%{name}.1*
%ghost %{_mandir}/man1/rexx.1.gz
%ghost %{_mandir}/man1/rxqueue.1.gz
%config(noreplace) %{_sysconfdir}/rxstack.conf
%{_unitdir}/rxstack.service
%dir %{_datadir}/%{name}
%{_datadir}/%{name}/*.mtb
%{_datadir}/%{name}/examples/
%{_libdir}/%{name}/addons/librxtest1.so
%{_libdir}/%{name}/addons/librxtest2.so
%{_libdir}/%{name}/%{version}/librxtest1.so
%{_libdir}/%{name}/%{version}/librxtest2.so

%files -n %{libname}
%license COPYING-LIB
%dir %{_libdir}/%{name}
%dir %{_libdir}/%{name}/addons
%dir %{_libdir}/%{name}/%{version}
%{_libdir}/libregina.so.3*
%{_libdir}/%{name}/addons/libregutil.so
%{_libdir}/%{name}/%{version}/libregutil.so

%files -n %{libname}-devel
%{_includedir}/rexxsaa.h
%{_bindir}/regina-config
%{_mandir}/man1/regina-config.1*
%{_libdir}/libregina.so
%{_libdir}/libregina.a
%{_libdir}/pkgconfig/libregina.pc

%files doc
%license COPYING-LIB
%doc doc/regina.pdf doc/regutil.pdf

%changelog
* Thu Nov 26 2026 Volnei Cervi Puttini <vcputini@vcplinux.com.br> - 3.9.7-3.el9
- Refactored upstream spec for IBM LinuxONE (s390x) on RHEL 9.8
- Enforced LP64 64-bit build flags (--enable-64bit) and /usr/lib64 multilib paths
- Enabled RHEL 9 hardening flags and debuginfo generation
- Replaced legacy SysV/Upstart scriptlets with native RHEL 9 systemd macros
- Fixed update-alternatives %ghost file ownership conflicts
- Fixed %doc README.39 BUGS TODO to %doc README.397 BUGS TODO
- Fixed the composition of the Release macro: changed from Release: 3.%{?dist} to Release: 3%{?dist}.In RHEL 9, the %{dist} macro ALREADY INCLUDES the leading dot by default

```	

3) Building the package 

```
cd ~/rpmbuild/SPECS
rpmbuild -ba --clean regina-rexx.spec
```

Wait for the build and package creation to finish; the expected result is the tree shown below:

```
rpmbuild
├── BUILD
├── BUILDROOT
├── RPMS
│   ├── noarch
│   │   └── regina-rexx-doc-3.9.7-3.el9.noarch.rpm
│   └── s390x
│       ├── libregina3-3.9.7-3.el9.s390x.rpm
│       ├── libregina3-devel-3.9.7-3.el9.s390x.rpm
│       └── regina-rexx-3.9.7-3.el9.s390x.rpm
├── SOURCES
│   ├── regina-rexx-3.9.7.tar.gz
│   └── Regina-REXX-3.9.7.tar.gz
├── SPECS
│   ├── regina-rexx.sh
│   ├── regina-rexx.spec
│   └── regina-rexx.spec-ORIG-PROD
└── SRPMS
    └── regina-rexx-3.9.7-3.el9.src.rpm

```	

Now you can install the interpreter:

```
# via DNF
dnf install ~/rpmbuild/RPMS/s390x/regina-rexx-3.9.7-3.el9.s390x.rpm

# Expected output via DNF
dnf install RPMS/s390x/regina-rexx-3.9.7-3.el9.s390x.rpm RPMS/s390x/libregina3-3.9.7-3.el9.s390x.rpm 
Updating Subscription Management repositories.
Unable to read consumer identity

This system is not registered with an entitlement server. You can use subscription-manager to register.

Last metadata expiration check: 0:48:46 ago on Mon 30 Nov 2026 12:30:44 PM CST.
Dependencies resolved.
========================================================================================================================================================================
 Package                                  Architecture                       Version                                    Repository                                 Size
========================================================================================================================================================================
Installing:
 libregina3                               s390x                              3.9.7-3.el9                                @commandline                              313 k
 regina-rexx                              s390x                              3.9.7-3.el9                                @commandline                              334 k

Transaction Summary
========================================================================================================================================================================
Install  2 Packages

Total size: 646 k
Installed size: 1.8 M
Is this ok [y/N]: y
Downloading Packages:
Running transaction check
Transaction check succeeded.
Running transaction test
Transaction test succeeded.
Running transaction
  Preparing        :                                                                                                                                                1/1 
  Installing       : libregina3-3.9.7-3.el9.s390x                                                                                                                   1/2 
  Running scriptlet: regina-rexx-3.9.7-3.el9.s390x                                                                                                                  2/2 
  Installing       : regina-rexx-3.9.7-3.el9.s390x                                                                                                                  2/2 
  Running scriptlet: regina-rexx-3.9.7-3.el9.s390x                                                                                                                  2/2 
  Verifying        : regina-rexx-3.9.7-3.el9.s390x                                                                                                                  1/2 
  Verifying        : libregina3-3.9.7-3.el9.s390x                                                                                                                   2/2 
Installed products updated.

Installed:
  libregina3-3.9.7-3.el9.s390x                                                        
  regina-rexx-3.9.7-3.el9.s390x                                                      

Complete!


```