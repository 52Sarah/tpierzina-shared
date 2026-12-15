#!/usr/bin/env bash

# Acme is not a real former employer, but is commonly used to represent a company.
# The Acme-specific dotfiles are meant as templates for future hooks.

.bashrc-Acme-wrapper() {
  local dot_fname='.bashrc.Acme'

  # Do not execute scripts if they have already been run this session and are not modified since.
  .dot-ok-to-skip ~/$dot_fname && return 

  .reload-bashrc-Acme() {
    .dot-reset-mtimes
    eval-quiet source ~/.bashrc.Acme
  }

  .tick-bashrc-Acme() { .tick -s '.bashrc.Acme' "$SHELL \$\$=$$ $@"; }
  .tick-start-line .tick-bashrc-Acme $dot_fname

  .tick-bashrc-Acme "\$0=$0 BASH_SOURCE=$BASH_SOURCE)"


  # Insert initialization here.
  .tick-bashrc-Acme "... nothing to initialize in ~/$dot_fname"

  .dot-store-mtime ~/$dot_fname

  .tick-bashrc-Acme "[END-FILE] mtime=$(file-mtime ~/$dot_fname)"
}
.bashrc-Acme-wrapper && unset -f .bashrc-Acme-wrapper

