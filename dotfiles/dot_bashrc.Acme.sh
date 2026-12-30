#!/usr/bin/env bash

# Acme is not a real former employer, but is commonly used to represent a company.
# The Acme-specific dotfiles are meant as templates for future hooks.

# Do not execute scripts if they have already been run this session.
(( _DOT_BASHRC_ACME_LOADED )) && return 0

.bashrc-Acme-wrapper() {
  local dot_fname=~/.bashrc.Acme

  .reload-bashrc-Acme() {
    unset _DOT_BASHRC_ACME_LOADED
    eval-quiet source ~/.bashrc.Acme
  }

  .tick-start-line .tick-bashrc $dot_fname

  # Source shell-agnostic dotfile.
  .tick-and-source .tick-bashrc ~/.bashrc


  .tick-bashrc "\$0=$0 BASH_SOURCE=$BASH_SOURCE)"


  # Insert Acme-specific initialization here.
  .tick-bashrc "... nothing to initialize in $dot_fname"


  export _DOT_BASHRC_ACME_LOADED=1
  .tick-end-line .tick-bashrc $dot_fname
}
.bashrc-Acme-wrapper && unset -f .bashrc-Acme-wrapper

