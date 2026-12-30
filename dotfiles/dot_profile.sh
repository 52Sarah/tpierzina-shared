#!/usr/bin/env bash

# At startup, Bash reads from:
#   * login shells: first of ~/.bash_profile, ~/.bash_login, ~/.profile
#   * interactive shells: ~/.bashrc
#   * non-interactive shells: $BASH_ENV (set here to ~/.bashrc)
#   * shells invoked as 'sh':
#     - login shells: ~/.profile
#     - interactive shells: $ENV file (set here to ~/.profile)
# See: https://www.gnu.org/software/bash/manual/html_node/Bash-Startup-Files.html

# Do not execute scripts if they have already been run this session.
(( _DOT_PROFILE_LOADED )) && return 0

source ~/.sh_bootstrap

.profile-wrapper() {
  local dot_fname=~/.profile

  .reload-profile() { 
    unset _DOT_PROFILE_LOADED
    eval-quiet source ~/.profile
  }

  .tick-profile() { .tick -s '.profile' "$@"; }
  .tick-start-line .tick-profile $dot_fname

  # Source shell-agnostic dotfile.
  .tick-and-source .tick-profile ~/.sh_profile

  #
  # Insert Bash-specific ~/.profile initialization here.
  #
  .tick-profile "... nothing to initialize in $dot_fname"

  
  .dot-source-extra-files $dot_fname
  
  export _DOT_PROFILE_LOADED=1
  .tick-end-line .tick-profile $dot_fname
}
.profile-wrapper && unset -f .profile-wrapper .tick-profile
