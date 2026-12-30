# dotfiles README

At startup, Zsh reads, in order, from:
  1. ~/.zshenv
  2. ~/.zprofile for login shells
  3. ~/.zshrc for interactive shells
  4. ~/.zlogin for login shells; should only include late-init items
See: https://zsh.sourceforge.io/Doc/Release/Files.html

At startup, Bash reads from:
  * login shells: first of ~/.bash_profile, ~/.bash_login, ~/.profile
  * interactive shells: ~/.bashrc
  * non-interactive shells: $BASH_ENV (set here to ~/.bashrc)
See: https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html

## Overview

These startup files are intended to support Zsh or Bash, and to provide for easily enabling
only certain functionality depending on the tools installed/configured. They also provide for
configurable logging at login, as well as quiet/verbose/debugging output.

It is expected that symlinks in $HOME will link to these dotfiles. Only files needed for the
current setup should be symlinked. Files follow this convention:
  * `.sh_bootstrap*` are shell-agnostic and are read at the top of the corresponding `.bash*` or `.z*` file
  * `.tick*` are files controlling startup file tracing and logging

## Linking from $HOME to dotfiles repo

This is generally a one-time setup, unless a new dotfile is created (say, for a new tool). 
The following terminal commands demonstrate the process. 
The `-s` option to `ln` creates a symbolic link, and `-f` forces the link to be created even if the target file already exists.

```bash
DOTFILES=~/tpierzina-shared/dotfiles
PRIVATE_DOTFILES=~/tpiew-private/dotfiles # e.g., employer-internal

ln -sfv $DOTFILES/dot_sh_bootstrap.sh ~/.sh_bootstrap

# Any of the following files can be omitted if they have no actual initialization to perform
ln -sfv $DOTFILES/dot_sh_profile.sh ~/.sh_profile
ln -sfv $DOTFILES/dot_sh_rc.sh ~/.sh_rc
ln -sfv $DOTFILES/dot_sh_login.sh ~/.sh_login

ln -sfv $DOTFILES/dot_zshenv.IGNORE.zsh ~/.zshenv
ln -sfv $DOTFILES/dot_zprofile.zsh ~/.zprofile
ln -sfv $DOTFILES/dot_zshrc.zsh ~/.zshrc
ln -sfv $DOTFILES/dot_zlogin.zsh ~/.zlogin

ln -sfv $DOTFILES/dot_bash_profile.sh ~/.bash_profile
ln -sfv $DOTFILES/dot_bashrc.sh ~/.bashrc
ln -sfv $DOTFILES/dot_profile.sh ~/.profile

ln -sfv $DOTFILES/dot_tick.sh ~/.tick
touch ~/.tick.enabled

ln -sfv $DOTFILES/dot_.gitconfig ~/.config/git/config
ln -sfv $DOTFILES/dot_.gitignore ~/.config/git/ignore

ln -sfv $PRIVATE_DOTFILES/dot_zshrc.Acme.zsh ~/.zshrc.Acme.zsh
ln -sfv $PRIVATE_DOTFILES/dot_m2_settings.xml ~/.m2/settings.xml
ln -sfv $PRIVATE_DOTFILES/dot_m2_settings.xml ~/.m2/settings.xml
ln -sfv $PRIVATE_DOTFILES/dot_.gitconfig.HOME ~/.gitconfig
```

## Environment variables and files

The dotfile scripts can be controlled without modifying the files themselves for most common
use cases. Generally this is done by setting environment files and creating indicator files in ~.

### Environment variables

Checked in ~/.sh_bootstrap:
  - `_DOT_MTIMES_IGNORE`: if 1 then `.dot-ok-to-skip` will always return false
  - `_DEBUG`, `_VERBOSE`, `_QUIET`: used to control echo/printf/eval helpers, set to 1 if enabled

Checked in ~/.sh_rc:
  - `_DOT_SKIP_HOMEBREW_SETUP`
  - `_DOT_SKIP_MISE_SETUP`
  - `_DOT_SKIP_STARSHIP_SETUP`
  - `_DOT_SKIP_ITERM_SETUP`
  - `_DOT_JAVA_VERSION`

Checked in ~/.zprofile:
  - `_DOT_OPTIN_OHMYZSH` must be 1 for oh-my-zsh to be loaded, even if ~/.oh-my-zsh is present

Used internally in .tick:
  - `_DOT_MTIMES_DIR` - the directory used to hold saved mtimes
  - `_TICK_LAST_MS` - used to determine gap between calls to .tick
  - `_TICK_INDENT` - indents at [start] lines, outdents at [end]/[finish] lines


### Indicator files

Checked in tick logging files:
- ~/.tick.disabled - globally disable
- ~/.tick.enabled - globally enable
- ~/.tick.stdout - globally enable and echo all lines to stdout
- ~/.tick.stderr - globally enable and echo all lines to stderr


## Startup file loading

Almost all logic is in the shell-agnostic files, which are read by the shell-specific files. This allows
for simpler setups to possibly omit certain files from startup. 

Care is taken to avoid extraneous executions, by checking the file's mtime against the mtime of the file when last read. 
This allows, for example. .zprofile to read .zshrc without worrying about triggering a recursion or needless re-loading.

### ~/.sh_bootstrap

Shell-agnostic minimal bootstrap functions for all login scripts.
Functions defined here do not depend on any other startup files.
Tick logging is loaded (lazily) in this file, but no logging calls are made from here.

Highlights:
- initializes mtime staleness directory and related functions: `.dot-ok-to-skip` and `.dot-store-mtime`
- shell detection
- quiet/verbose/debug handling: echo/printf, eval
- terminal/pipe handling
- string functions
- reflection/inspections functions
- safe-source function
- path and glob handling
- echo-status, echo-unescape, and echo-variables functions
- du helpers
- tilde/home handling
- launchtctl helpers
- ln-valid function
- many command aliases and helper functions
- .dot-source-extra-files (sources any files with given prefix)
- .reload-shell
- at end: loads any ~/.sh_bootstrap.* files

### ~/.sh_profile

Shell-agnostic bootstrap functions for all login shells.

- checks mtime staleness
- reads ~/.sh_rcrc
- lazily loads tick
- [other login bootstrap setup]

### ~/.sh_rc

Shell-agnostic bootstrap functions for interactive shells.
Functions defined here should not depend on only ~/.sh_bootstrap.
No references to tick logging in this file.

- reads ~/.sh_bootstrap
- checks mtime staleness
- defines following shell functions:
    - echo-status, echo-unescape, echo-variables
    - du-dir (uses `find` to better control `du`)
    - array/lines functions: join-array, uniq-array, join-lines, splt-lines
    - path-list
    - string helpers: ends-with, starts-with, trim, rtrim, ltrim, upper, lower
    - path helpers: tilde-compress, tilde-expand, home-compress, home-expand
- at end: loads any ~/.sh_rcrc.* files, saves mtime

### ~/.sh_login

Shell-agnostic bootstrap functions and aliases for login shells.

- reads ~/.sh_bootstrap
- checks mtime staleness
- lazily loads tick
- defines:
    - LESS, LESSEDIT; l, less-trunc
    - HISTCONTROL, HISTSIZE, HISTFILESIZE
    - EDITOR
    - CLICOLOR, CLICOLOR_FORCE
    - ack helpers: ack-help-types, ack-java
    - cd helper: cd-ln
    - chmod helper: chx
    - ls helpers
    - nc helper: ncz
    - ps helpers: ps-grep, ps-java, ps-java-pid-class, ps-ports*
    - tail helpers: t, tf
    - term-wrap, term-trunc, echo-color
    - touch helpers: touchd, touchd-R
    - ln-valid
- initializes tools:
    - .setup-homebrew
    - .setup-iterm
    - .setup-java-sdkman
    - .setup-java-jenv
    - .setup-pg
    - .setup-schemaspy
- at end: loads any ~/.sh_bootstrap_login_.* files, saves mtime

## Zsh and Bash startup files

The descriptions here are for Zsh, but the same applies to Bash with the corresponding files.

### ~/.zshenv
  - can set any of the environment variables used in other start scripts (e.g., TICK_STDERR)
  
### ~/.zprofile for login shells
  - checks mtime staleness
  - reads ~/.sh_rcprofile
      - reads ~/.sh_rcrc
          - reads ~/.sh_bootstrap
  - lazily loads tick 
  - reads ~/.zshrc
  - [other loading, setup and initialization as needed]
  - at end: loads any ~/.zprofile.* files, saves mtime
  
### ~/.zshrc for interactive shells
  - reads ~/.sh_rcrc
      - reads ~/.sh_bootstrap
  - checks mtime staleness
  - lazily loads tick
  - reads ~/.secrets, if it exists
  - [other loading, setup and initialization as needed]
  - at end: loads any ~/.zshrc.* files, saves mtime
  
### ~/.zlogin for login shells
  - reads ~/.sh_bootstrap_login
      - reads ~/.sh_bootstrap
  - checks mtime staleness
  - lazily loads tick
  - initializes oh-my-sh if desired
  - [other login setup]
  - at end: loads any ~/.zlogin.* files, saves mtime

### lazy reading

Each file is intended to have as few dependencies on the others as possible. This allows
for simpler setups to possibly omit certain files from startup.

The .reload-* functions will always force a reload by removing the mtime for the specified file.

### "tick" logging

To facilitate tracing and troubleshooting login without cluttering the console, the .tick subsystem provides configurable logging.

It can be controlled with the following variables and/or marker files.
As soon as the first match is found, .tick will stop looking.
  - ~/.tick.disabled - globally disable
  - ~/.tick.enabled - globally enable
  - ~/.tick.stdout - globally enable and echo all lines to stdout
  - ~/.tick.stderr - globally enable and echo all lines to stderr
