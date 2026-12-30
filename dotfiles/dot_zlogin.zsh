#!/usr/bin/env zsh

# At startup, Zsh reads, in order, from:
#   1. ~/.zshenv
#   2. ~/.zprofile for login shells
#   3. ~/.zshrc for interactive shells
#   4. ~/.zlogin for login shells; should only include late-init items
# See: https://zsh.sourceforge.io/Doc/Release/Files.html

# Do not execute scripts if they have already been run this session.
(( _DOT_ZLOGIN_LOADED )) && return 0

source ~/.sh_bootstrap

.zlogin-wrapper() {
  local dot_fname=~/.zlogin

  .reload-zlogin() {
    unset _DOT_ZLOGIN_LOADED
    eval-quiet source ~/.zlogin
  }

  .tick-zlogin() { .tick -s ".zlogin" "$@"; }
  .tick-start-line .tick-zlogin $dot_fname

  # A non-interactive login shell requires the interactive environment setup.
  .tick-and-source .tick-zlogin ~/.zshrc

  # Source shell-agnostic dotfile.
  .tick-and-source .tick-zlogin ~/.sh_login


  # Shell scripts executed with sh will read this file.
  export ENV=$dot_fname


  # iTerm2 shell integration needs to run after all other env setup
  .setup-iterm() {
    if [[ -n "$_DOT_SKIP_ITERM_SETUP" ]]; then
      .tick-zlogin "[skip] _DOT_SKIP_ITERM_SETUP detected"
      return 0
    fi
  
    [[ -e ~/.iterm2_shell_integration.zsh ]] && .tick-and-source .tick-zlogin ~/.iterm2_shell_integration.zsh
  }
  .setup-iterm
  

  .dot-source-extra-files $dot_fname

  export _DOT_ZLOGIN_LOADED=1
  .tick-end-line .tick-zlogin $dot_fname
}
.zlogin-wrapper && unset -f .zlogin-wrapper
