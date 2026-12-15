#!/usr/bin/env zsh

.zshrc-Acme-wrapper() {
  local dot_fname='.zshrc.Acme'

  # Do not execute scripts if they have already been run this session and are not modified since.
  .dot-ok-to-skip ~/$dot_fname && return 

  .reload-zshrc-Acme() {
    .dot-reset-mtimes
    eval-quiet source ~/.zshrc.Acme
  }

  .tick-zshrc-Acme() { .tick -s '.zshrc.Acme' "$SHELL \$\$=$$ $@"; }
  .tick-start-line .tick-zshrc-Acme $dot_fname

  .tick-zshrc-Acme "\$0=$0"


  # Insert initialization here.
  .tick-zshrc-Acme "... nothing to initialize in ~/$dot_fname"


  .dot-store-mtime ~/$dot_fname
  .tick-zshrc-Acme "[END-FILE] mtime=$(file-mtime ~/$dot_fname)"
}
.zshrc-Acme-wrapper && unset -f .zshrc-Acme-wrapper

