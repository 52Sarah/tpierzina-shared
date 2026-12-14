#!/usr/bin/env bash

# Shell-agnostic definitions for login shells.
# - only ever sourced from top of .zprofile or .bash_profile
# - executed before .bashrc/.zshrc
# - functions defined here should depend only on ~/.sh_bootstrap (sourced by caller)

# At startup, Zsh reads, in order, from:
#   1. ~/.zshenv
#   2. ~/.zprofile for login shells
#   3. ~/.zshrc for interactive shells
#   4. ~/.zlogin for login shells; should only include late-init items
# See: https://zsh.sourceforge.io/Doc/Release/Files.html

# At startup, Bash reads from:
#   * login shells: first of ~/.bash_profile, ~/.bash_login, ~/.profile
#   * interactive shells: ~/.bashrc
#   * non-interactive shells: $BASH_ENV (set here to ~/.bashrc)
# See: https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html

sh-profile-wrapper() {
  local dot_fname='.sh_profile'

  .dot-ok-to-skip ~/$dot_fname && return 

  .reload-sh-profile() {
    .dot-reset-mtimes
    eval-quiet source ~/.sh_profile
  }

  .tick-sh-profile() { .tick -s ".sh_profile" "$SHELL \$\$=$$ $@"; }
  .tick-start-line .tick-sh-profile $dot_fname


  #
  # Insert shell-agnostic initialization here.
  #


  .dot-source-extra-files $dot_fname
  .dot-store-mtime ~/$dot_fname

  .tick-sh-profile "[END-FILE] mtime=$(file-mtime ~/$dot_fname)"
}
sh-profile-wrapper
unset -f sh-profile-wrapper