**REXX on IBM LinuxONE with RHEL 9**

In this project, we will use REXX as a language for automation in 
IBM LinuxONE (s390x) environments with RHEL9 or higher. That way, 
we can combine the clarity and portability of REXX with native Linux 
and systemd capabilities.

REXX (Restructured Extended Executor) is a language created by 
IBM that is widely used on its z/OS systems for data automation 
and integration with legacy systems. It has a simple, readable syntax, 
which makes it easy to learn, without giving up the 
flexibility needed for complex operational routines.([rexxinfo.org](https://rexxinfo.org/reference/articles/regina.pdf?share_frome=aipt))

**Why use REXX on LinuxONE?**

On IBM LinuxONE platforms that integrate native workloads such as LPARs, KVM, z/VM, storage, and network services, administrative routines inherited from the IBM Z ecosystem are very common, and REXX fulfills its role by providing a readable, portable scripting layer with low maintenance cost, such as:

    - Environment diagnostics and information gathering.
    - Command orchestration and inter-process integration.
    - Input validation, file parsing, and operational rules.
    - Reusing libraries and logic originally developed 
      for z/OS, z/VM, and AIX.
    - Everyday automations, without depending on heavy frameworks.


On RHEL 9, REXX can be run by interpreters such as **Regina REXX**([regina-rexx.sourceforge.io](https://regina-rexx.sourceforge.io/)) and 
integrates naturally with modern system features, including systemd, 
environment variables, service control, and native administrative 
tools: ([rexxinfo.orgdocs.redhat.com](https://rexxinfo.org/reference/articles/regina.pdf?share_frome=aipt))

**Bash and REXX: complementary roles**

The recommended approach is to use Bash as the integration layer and REXX as the 
logic, parsing, and decision engine.

| **Objective** | **Run in** |
| - | - |
| Environment setup and environment variables | Bash |
| Execution locks with flock | Bash |
| Descriptor redirection with systemd | Bash |
| Return codes and integration with systemd | Bash |
| Parsing, validations, and business rules | REXX |
| Structured string manipulation | REXX |
| Decimal-precision calculations | REXX |
| Command orchestration and operational decisions | REXX |

Looking at it practically, Bash prepares the environment, controls concurrency, redirects outputs, and returns status codes from systemd and native commands. REXX, on the other hand, focuses on business logic, data processing, and automation decisions.

In short, we use Bash to interact natively with commands and the operating system, and REXX to control that interaction.

**Some of the advantages of using REXX**

In Bash, we generally rely on calls to external commands to handle certain situations, such as string manipulation tasks usually passed to awk, sed, or cut, for example. If we are using REXX, we won't need that interaction, since we have the PARSE instruction, which lets us extract, split, and assign values by delimiters or fixed positions directly and legibly.

**For example:**

    - PARSE VAR: Parses the contents of a variable.
    - PARSE VALUE: Parses a given expression or value.
    - PARSE PULL: Reads and parses a line from the input queue.


**Drastically reducing the need to use external commands, which avoids spawning child processes.**


**Decimal arithmetic**

It is a fact that Bash does not handle precision numbers, since natively it only works with 64-bit integers. That brings us back to needing external commands to work with floating-point numbers or higher precision.

REXX performs decimal arithmetic with configurable precision via the NUMERIC DIGITS instruction. This approach is useful for operational calculations, validations, and conversions where binary rounding errors can produce arbitrary results.([rexxinfo.orgmanpages.ubuntu.com ](https://manpages.ubuntu.com/manpages/trusty/man1/regina.1.html?share_frome=aipt))


Examples:


```
    NUMERIC DIGITS 12

    __resultado = 1234.56 * 2

    SAY __resultado

```

**Executing Linux commands**

REXX is powerful enough to run commands as well, allowing utilities to be called in a structured and safe way. The ADDRESS SYSTEM instruction is responsible for running external commands and capturing the output into a *stem*, making it easier to handle inside the script.**

Example: ```ADDRESS SYSTEM “df -h” WITH OUTPUT STEM __saida```

The Regina REXX documentation describes using ADDRESS SYSTEM with input and output redirection, including capturing results into stem variables.([rexxinfo.org ](https://rexxinfo.org/reference/articles/regina.pdf?share_frome=aipt))

**More predictable code structure**

Long Bash scripts can become hard to review when they combine variable expansions, redirections, subshells, and 
quoting rules. O REXX offers more explicit constructs, such as: 
```DO ... END``` blocks
```SELECT, WHEN, and OTHERWISE``` conditionals
, subroutines and procedures, as well as 
condition handling with ```SIGNAL ON ERROR```, ```SIGNAL ON NOVALUE```, and ```SIGNAL ON SYNTAX```.<br>
These features make the execution flow more readable and simplify code reviews, debugging, and maintenance.

**Reusing IBM Z assets**

One of the main advantages of this approach is the ability to reuse existing REXX logic from the IBM Z ecosystem. Validation libraries, parsers, operational rules, and administrative routines developed for z/OS, z/VM, or AIX can be adapted to run on LinuxONE with RHEL 9. 
This reduces logic duplication across platforms, preserves already validated knowledge bases, makes migrating and integrating legacy routines easier, and keeps the automation foundation more consistent between IBM Z and Linux environments.

**Integration with systemd **

On RHEL 9, systemd is the system service and unit manager. It lets you define environment variables using the 
```EnvironmentFile``` option in the ```[Service]``` section of a ```.service``` file.([docs.redhat.comdocs.redhat.comdocs.fedoraproject.org](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/pdf/using_systemd_unit_files_to_customize_and_optimize_your_system/Red_Hat_Enterprise_Linux-9-Using_systemd_unit_files_to_customize_and_optimize_your_system-en-US.pdf?share_frome=aipt))