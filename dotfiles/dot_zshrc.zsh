#!/usr/bin/env zsh

# At startup, Zsh reads, in order, from:
#   1. ~/.zshenv
#   2. ~/.zprofile for login shells
#   3. ~/.zshrc for interactive shells
#   4. ~/.zlogin for login shells; should only include late-init items
# See: https://zsh.sourceforge.io/Doc/Release/Files.html

source ~/.sh_bootstrap

.zshrc-wrapper() {
  local dot_fname='.zshrc'

  # Do not execute scripts if they have already been run this session and are not modified since.
  .dot-ok-to-skip ~/$dot_fname && return 

  .reload-zshrc() { .dot-reset-mtimes; eval-quiet source ~/.zshrc; }
  alias .rlzrc='eval-verbose .reload-zshrc'

  .tick-zshrc() { .tick -s '.zshrc' "$@"; }
  .tick-start-line .tick-zshrc $dot_fname

  .tick-and-source .tick-zshrc ~/.sh_rc


  #
  ### ZSH
  #
  .setup-zsh() {
    .tick-zshrc "[start] .setup-zsh"

    [[ -d "$HOMEBREW_PREFIX/share/zsh/site-functions" ]] && path-prepend -v FPATH "$HOMEBREW_PREFIX/share/zsh/site-functions"
    [[ -d ~/.local/share/zsh/site-functions ]] && path-append -v FPATH "$HOME/.local/share/zsh/site-functions"

    # Terminal setup for Zsh.
    # Settings commented with "#!" represent the Zsh default.
    # See: https://zsh.sourceforge.io/Doc/Release/Options.html
    #
    export EDITOR=vi
    #
    # Note: CLICOLOR_FORCE has an adverse interaction with a few tools.
    export CLICOLOR=1 CLICOLOR_FORCE=1
    #
    # ## history
    export HISTSIZE=100000
    export SAVEHIST=$HISTSIZE
    #
    setopt no__BANG_HIST          # do not perform ! history expansion
    setopt EXTENDED_HISTORY       # save timestamp and duration seconds to history file
    setopt HIST_EXPIRE_DUPS_FIRST
    setopt HIST_IGNORE_ALL_DUPS
    setopt HIST_IGNORE_DUPS       # ignore subsequent identical lines
    setopt HIST_IGNORE_SPACE      # ignore lines beginning with space
    setopt HIST_REDUCE_BLANKS
    setopt HIST_VERIFY            # load line into buffer, do not execute immediately
    setopt SHARE_HISTORY
    #
    # ## changing directories
    #! setopt no__AUTO_CD         # if command is not defined, try to cd instead
    setopt AUTO_PUSHD             # cd pushes onto stack
    setopt PUSHD_IGNORE_DUPS
    setopt PUSHD_MINUS            # more intuitive +/- when moving to stack by position
    setopt PUSHD_TO_HOME          # pushd with no args goes to $HOME
    #
    # ## completion
    setopt ALWAYS_TO_END          # move cursor to end of word after any completion
    #! setopt AUTO_LIST           # list completions if ambiguous
    setopt AUTO_MENU              # menu completion if ambiguous
    setopt no__BEEP
    #! setopt LIST_AMBIGUOUS      # insert unambiguous part of completion before listing
    setopt no__LIST_BEEP
    setopt LIST_PACKED            # list completions in columns with different widths
    #! setopt no__LIST_ROWS_FIRST # list completions in rows first
    setopt COMPLETE_IN_WORD       # complete from both ends of word
    #
    # ## expansion and globbing
    setopt EXTENDED_GLOB
    #! setopt BAD_PATTERN         # print error msg for bad glob pattern
    #! setopt CASE_GLOB           # glob case-sensitive
    #! setopt CASE_MATCH          # regex case-sensitive
    setopt CASE_PATHS             # paths case-sensitive
    #! setopt GLOB                # perform globbing
    #! setopt GLOB_DOTS           # complete dotfiles
    #! setopt no__GLOB_SUBST      # enable globbing after parameter substitution
    setopt no__NOMATCH            # if glob has no matches, error
    #! setopt WARN_CREATE_GLOBAL  # warn if global parameter created in function
    #! setopt WARN_NESTED_VAR     # warn if enclosing function parameter is set
    #
    #
    # ## input/output
    setopt CORRECT              # try to correct only command
    #! setopt no__CORRECT_ALL   # try to correct spelling of entire line
    setopt INTERACTIVE_COMMENTS # allow comments in interactive shells
    setopt PATH_SCRIPT          # check current directory for script, then command path
    #
    # ## job control
    setopt LONG_LIST_JOBS
    #! setopt no__MONITOR       # allow job control
    #
    # ## prompting
    setopt PROMPT_SUBST         # expansion and substitution are performed in prompts

    # use vi-style history editing
    bindkey -v

    # See: https://zsh.sourceforge.io/Doc/Release/Prompt-Expansion.html#Prompt-Expansion
    # Use: green ./red ! based on $?; PWD (~ as $HOME); $
    # export PROMPT="%0(?:%B%F{green}.%f%b:%B%F{red}!%f%b) %~ \$ "

    # Global aliases, used anywhere on command line
    alias -g H='| head'
    alias -g T='| tail'
    alias -g L='| less'
    alias -g G='| egrep'
    alias -g NOUT='>& /dev/null'
    alias -g NERR='2> /dev/null'

    # Add selected functions from the Zsh distribution.
    # See: https://zsh.sourceforge.io/Doc/Release/User-Contributions.html#Other-Functions-1
    autoload -U zed               # use ZLE editor to edit a file, function (-f), or history (-h)
    autoload -U regexp-replace    # replace regex matches in a string: regexp-replace var regex replacement

    # See: https://stackoverflow.com/questions/4405382/how-can-i-read-documentation-about-built-in-zsh-commands
    unalias run-help NERR
    autoload -U run-help
    export HELPDIR=/usr/share/zsh/$ZSH_VERSION/help

    # Initialize zsh completion system.
    # See: https://zsh.sourceforge.io/Doc/Release/Completion-System.html#Completion-System-Configuration-1
    autoload -U compinit && compinit -u
    zstyle ':completion:*' menu select
    zstyle ':completion:*' verbose yes
    zstyle ':completion:*:*:kill:*:*' verbose no

    .tick-zshrc "[end] .setup-zsh"
  }
  .setup-zsh

  #
  ### DIRENV
  #
  is-command direnv && eval "$(direnv hook zsh)"


  .dot-source-extra-files $dot_fname
  .dot-store-mtime ~/$dot_fname

  .tick-end-line .tick-zshrc $dot_fname
}
.zshrc-wrapper && unset -f .zshrc-wrapper

