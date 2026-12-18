## REXX on IBM LinuxONE with RHEL 9

Using REXX since the 80s and UNIX-like operating systems during that same period, and in the 90s working on lower-end platforms, specifically IBM OS/2, I developed several REXX projects, going so far as to use Watcom VX/REXX for OS/2 to build administrative systems (Accounts payable/receivable, inventory, etc.) with IBM DB2—in some cases the database was on the mainframe, in others we used DB2 for OS/2, among others. In the early 2000s, I learned about Regina REXX and decided to test it. I immediately saw that it was a solid, reliable interpreter, so I've been using Regina REXX ever since.

REXX is a lesser-known language among Linux system users, and I see a great opportunity on LinuxONE to use this language to streamline administrative operations and add more power to Bash shell scripts.<br>

Since LinuxONE is part of the IBM Z family, it makes complete sense to integrate REXX into the operational routines of this fantastic platform.


## TABLE OF CONTENTS

1. [Introduction: REXX on IBM LinuxONE with RHEL 9](docs/README_00.md)
2. [IBM LinuxONE Architecture](docs/README_01.md)
3. Installing Regina Rexx on IBM LinuxONE (RHEL9.8/s390x)<br>
3.1 [Prerequisites/Environment Setup](docs/README_02_01.md)<br>
3.2 [Refactored .spec File for RHEL9/s390x](docs/README_02_02.md)<br>
4. [Configuring the VIM Editor](docs/README_03.md)
5. [Examples](docs/README_04.md)
6. [Emulating LinuxONE/s390x on x86_64](docs/README_05.md)

## [The Rexx Language Association ](https://www.rexxla.org/)
<img src="docs/rexxla.png" alt="markdown language" width="100" height="100">


## LICENSE
Copyright © 2026 by Volnei Cervi Puttini [README FIRST](LICENSE.md)


## CREDITS

- Regina REXX: Copyright © 2025 Mark Hessling, <mark@rexx.org>.
- REXX: IBM; ANSI and Rexx Language Association(RexxLA).
- IBM and LinuxONE: International Business Machines Corporation.
- Red Hat Enterprise Linux (RHEL): Red Hat Inc.
- Linux: Trademark of Linus Torvalds.
- Other brands belong to their owners.