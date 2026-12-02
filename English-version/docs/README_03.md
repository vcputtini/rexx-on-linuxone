# Configuring the vim Editor

Usually on RHEL, only the vim-mininal package is installed by default, so to edit REXX code comfortably we should install vim-enhanced and create a custom ~/.vimrc file for REXX.

# How to Do It

1) Install vim-enhanced

```
dnf -y install vim-enhanced
```

```
# Expected output

Updating Subscription Management repositories.
Unable to read consumer identity

This system is not registered with an entitlement server. You can use subscription-manager to register.

Last metadata expiration check: 1:03:48 ago on Tue 01 Dec 2026 05:55:35 AM CST.
Dependencies resolved.
=====================================================================================================================================================================================================
 Package                                       Architecture                           Version                                                 Repository                                        Size
=====================================================================================================================================================================================================
Installing:
 vim-enhanced                                  s390x                                  2:8.2.2637-44.el9_9                                     rhel9-appstream                                  1.7 M
Installing dependencies:
 gpm-libs                                      s390x                                  1.20.7-29.el9                                           rhel9-appstream                                   22 k
 vim-common                                    s390x                                  2:8.2.2637-44.el9_9                                     rhel9-appstream                                  7.0 M

Transaction Summary
=====================================================================================================================================================================================================
Install  3 Packages

Total download size: 8.7 M
Installed size: 35 M
Is this ok [y/N]: y
Downloading Packages:
(1/3): gpm-libs-1.20.7-29.el9.s390x.rpm                                                                                                                              2.4 MB/s |  22 kB     00:00    
(2/3): vim-enhanced-8.2.2637-44.el9_9.s390x.rpm                                                                                                                       20 MB/s | 1.7 MB     00:00    
(3/3): vim-common-8.2.2637-44.el9_9.s390x.rpm                                                                                                                         48 MB/s | 7.0 MB     00:00     
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
Total                                                                                                                                                                 58 MB/s | 8.7 MB     00:00     
Running transaction check
Transaction check succeeded.
Running transaction test
Transaction test succeeded.
Running transaction
  Preparing        :                                                                                                                                                                             1/1 
  Installing       : vim-common-2:8.2.2637-44.el9_9.s390x                                                                                                                                        1/3 
warning: /etc/vimrc created as /etc/vimrc.rpmnew

  Installing       : gpm-libs-1.20.7-29.el9.s390x                                                                                                                                                2/3 
  Installing       : vim-enhanced-2:8.2.2637-44.el9_9.s390x                                                                                                                                      3/3 
  Running scriptlet: vim-enhanced-2:8.2.2637-44.el9_9.s390x                                                                                                                                      3/3 
  Verifying        : vim-enhanced-2:8.2.2637-44.el9_9.s390x                                                                                                                                      1/3 
  Verifying        : vim-common-2:8.2.2637-44.el9_9.s390x                                                                                                                                        2/3 
  Verifying        : gpm-libs-1.20.7-29.el9.s390x                                                                                                                                                3/3 
Installed products updated.

Installed:
  gpm-libs-1.20.7-29.el9.s390x                               vim-common-2:8.2.2637-44.el9_9.s390x                               vim-enhanced-2:8.2.2637-44.el9_9.s390x                              

Complete!

```
2) Now create ~.vimrc

First let's create the ~/.vimrc file
```
touch ~/.vimrc
```

If you prefer, you can do it this way:
```
# 1) look for the vimrc file in /etc; if it exists, do: 
    mv /etc/vimrc /etc/vimrc-ORIG
# 2) Create a new vimrc file: vi|vim /etc/vimrc and copy the instructions below into it.
```

Copy the content below:
```
" ~/.vimrc - Optimized configuration for RHEL 9+ (vim-enhanced)

" --- Compatibility and Encoding ---
set nocompatible
set encoding=utf-8

" --- Syntax and Filetype Detection ---
filetype plugin indent on
syntax on
set background=dark

" --- Line Numbers ---
set number                  " Shows the absolute line number of the current line and other lines
set numberwidth=4           " Minimum width of the line number column (avoids shifting up to 9999 lines)
" set relativenumber        " Uncomment to show relative distance on other lines

" --- Default Indentation (overridden by ftplugin/rexx.vim when applicable) ---
set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab
set autoindent

" --- Interface and Search ---
set ruler                   " Shows current line and column in the bottom bar
set showcmd                 " Shows partial commands in the bottom-right corner
set showmatch               " Highlights matching parentheses/brackets
set hlsearch                " Highlights search results
set incsearch               " Incremental search while typing
set ignorecase              " Case-insensitive search...
set smartcase               " ...unless the search term contains an uppercase letter

" --- Useful Shortcuts ---
" Quickly toggle line numbers with F2 (useful for mouse selection)
nnoremap <F2> :set number!<CR>

```

3) Editing a REXX program

Standardize program file extensions to .rexx:

```
vim hello.rexx
```

4) Expected result

You should now be seeing something similar to the image.

![](tela-vim-01.png)

All set! Now you have a more comfortable environment for coding in REXX.