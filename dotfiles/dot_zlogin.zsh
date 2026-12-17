#!/usr/bin/env zsh

# At startup, Zsh reads, in order, from:
#   1. ~/.zshenv
#   2. ~/.zprofile for login shells
#   3. ~/.zshrc for interactive shells
#   4. ~/.zlogin for login shells; should only include late-init items
# See: https://zsh.sourceforge.io/Doc/Release/Files.html

source ~/.sh_bootstrap

.zlogin-wrapper() {
  local dot_fname='.zlogin'

  # Do not execute scripts if they have already been run this session and are not modified since.
  .dot-ok-to-skip ~/$dot_fname && return 

  .reload-zlogin() { plugins=(); .dot-reset-mtimes; eval-quiet . ~/.zlogin; }

  .tick-zlogin() { .tick -s ".zlogin" "$@"; }
  .tick-start-line .tick-zlogin $dot_fname

  # A non-interactive login shell requires the interactive environment setup.
  .tick-and-source .tick-zlogin ~/.zshrc

  .tick-and-source .tick-zlogin ~/.sh_login

  # Shell scripts executed with sh will read this file.
  export ENV=~/.zlogin


  # iTerm2 shell integration needs to run after all other env setup
  .setup-iterm() {
    if [[ -n "$_DOT_SKIP_ITERM_SETUP" ]]; then
      .tick-sh-rc "[skip] _DOT_SKIP_ITERM_SETUP detected"
      return 0
    fi
  
    [[ -e ~/.iterm2_shell_integration.zsh ]] && .tick-and-source .tick-zlogin ~/.iterm2_shell_integration.zsh
  }
  .setup-iterm
  

  .dot-source-extra-files $dot_fname
  .dot-store-mtime ~/$dot_fname

  .tick-zlogin "[END-FILE] mtime=$(file-mtime ~/$dot_fname)"
}
.zlogin-wrapper && unset -f .zlogin-wrapper
