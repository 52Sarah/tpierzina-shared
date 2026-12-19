#!/usr/bin/env bash

# Shell-agnostic definitions for login shells.
# - only ever sourced from top of .zlogin or .bash_login
# - definitions should depend only on ~/.sh_bootstrap (sourced by caller)
# - define functions and aliases
# - tools that expect to be initialized in .zlogin or .bash_login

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

.sh-login-wrapper() {
  local dot_fname='.sh_login'

  # Do not execute scripts if they have already been sourced this session.
  .dot-ok-to-skip ~/$dot_fname && return 

  .reload-sh-login() { .dot-reset-mtimes; eval-quiet source ~/.sh_login; }

  export _TICK_INDENT=
  .tick-sh-login() { .tick -s ".sh_login" "$@"; }
  .tick-start-line .tick-sh-login $dot_fname


  #
  ### Insert .*login specific setup here.
  #


  .dot-source-extra-files $dot_fname
  .dot-store-mtime ~/$dot_fname

  .tick-end-line .tick-sh-login $dot_fname

}
.sh-login-wrapper && unset -f .sh-login-wrapper
