#!/usr/bin/env zsh

# Acme is not a real former employer, but is commonly used to represent a company.
# The Acme-specific dotfiles are meant as templates for future hooks.

# Do not execute scripts if they have already been run this session.
(( _DOT_ZSHRC_ACME_LOADED )) && return 0

.zshrc-Acme-wrapper() {
  local dot_fname=~/.zshrc.Acme

  .reload-zshrc-Acme() {
    uinset _DOT_ZSHRC_ACME_LOADED
    eval-quiet source ~/.zshrc.Acme
  }

  .tick-start-line .tick-zshrc $dot_fname

  # Source shell-agnostic dotfile.
  .tick-and-source .tick-zshrc ~/.sh_rc.Acme


  # Insert Acme-specific initialization here.
  .tick-zshrc "... nothing to initialize in ~/$dot_fname"


  export _DOT_ZSHRC_ACME_LOADED=1
  .tick-end-line .tick-zshrc $dot_fname
}
.zshrc-Acme-wrapper && unset -f .zshrc-Acme-wrapper

