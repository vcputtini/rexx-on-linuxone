# Configurando o Editor vim

Geralmente no RHEL, por padrão apenas o pacote vim-mininal é instalado, então para que possamos editar o código REXX com conforto devemos instalar o vim-enhanced e criar um arquivo ~/.vimrc personalizado para o REXX.

# Como Fazer

1) Instale o vim-enhanced

```
dnf -y install vim-enhanced
```

```
# Resultado esperado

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
  Verifying        : gpm-libs-1.20.7-29.el9.s390x                                                                                                                                                1/3 
  Verifying        : vim-common-2:8.2.2637-44.el9_9.s390x                                                                                                                                        2/3 
  Verifying        : vim-enhanced-2:8.2.2637-44.el9_9.s390x                                                                                                                                      3/3 
Installed products updated.

Installed:
  gpm-libs-1.20.7-29.el9.s390x                               vim-common-2:8.2.2637-44.el9_9.s390x                               vim-enhanced-2:8.2.2637-44.el9_9.s390x                              

Complete!

```
2) Cria agora o ~.vimrc

Primeiro vamous criar o arquivo ~/.vimrc
```
touch ~/.vimrc
```

Se preferir voce pode fazer desse modo:
```
# 1) procure pelo arquivo vimrc no /etc, se ele existir faça: 
    mv /etc/vimrc /etc/vimrc-ORIG
# 2) Crie um novo arquivo vimrc: vi|vim /etc/vimrc e copie as instruções abaixo para ele.
```

Copie o conteúdo abaixo:
```
" ~/.vimrc - Configuracao otimizada para RHEL 9+ (vim-enhanced)

" --- Compatibilidade e Encoding ---
set nocompatible
set encoding=utf-8

" --- Sintaxe e Deteccao de Tipo de Arquivo ---
filetype plugin indent on
syntax on
set background=dark

" --- Numeracao de Linhas ---
set number                  " Exibe o numero absoluto da linha atual e demais linhas
set numberwidth=4           " Largura minima da coluna de numeracao (evita deslocamento ate 9999 linhas)
" set relativenumber        " Descomente para exibir distancia relativa nas demais linhas

" --- Indentacao Padrao (sobrescrita pelo ftplugin/rexx.vim quando aplicavel) ---
set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab
set autoindent

" --- Interface e Busca ---
set ruler                   " Mostra linha e coluna atuais na barra inferior
set showcmd                 " Exibe comandos parciais no canto inferior direito
set showmatch               " Destaca parenteses/colchetes correspondentes
set hlsearch                " Destaca resultados da busca
set incsearch               " Busca incremental enquanto digita
set ignorecase              " Ignora maiusculas/minusculas na busca...
set smartcase               " ...exceto se houver letra maiuscula no termo buscado

" --- Atalhos Uteis ---
" Alterna rapidamente a numeracao de linhas com F2 (util para selecao com mouse)
nnoremap <F2> :set number!<CR>

```

3) Editando um programa REXX

Padronize as extensões dos nomes dos arquivos de programa para .rexx:

```
vim hello.rexx
```

4) Resultado esperado

Voce agora deverá estar vendo algo parecido com a imagem.

![](tela-vim-01.png)

Pronto! Agora você tem um ambiente mais confortável paa codificar em REXX.