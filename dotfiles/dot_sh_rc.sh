#!/usr/bin/env bash

# Shell-agnostic definitions for interactive shells.
# - only ever sourced from top of .zshrc or .bashrc
# - definitions should depend only on ~/.sh_bootstrap (sourced by caller)
# - define functions and aliases
# - read ~/.secrets
# - augment PATH with ~/bin and/or ~/.local/bin
# - tools that expect to be initialized in .bashrc or .zshrc (e.g., Homebrew, SDKMAN)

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

.sh-rc-wrapper() {
  local dot_fname='.sh_rc'

  # Do not execute scripts if they have already been run this session and are not modified since.
  .dot-ok-to-skip ~/$dot_fname && return 

  .reload-sh-rc() {
    .dot-reset-mtimes
    eval-quiet source ~/.sh_rc
  }

  .tick-sh-rc() { .tick -s '.sh_rc' "$@"; }
  .tick-start-line .tick-sh-rc $dot_fname


   # Private env vars, etc. can be in the optional file ~/.secrets.
   .tick-and-source .tick-sh-rc ~/.secrets

  # Put homemade scripts and other miscellany here at the start of the classpath.
  if [[ -d ~/.local/bin ]]; then
    path-prepend "$HOME/.local/bin"
    .tick-sh-rc '... prepended ~/.local/bin to PATH'
  fi
  if [[ -d ~/bin ]]; then
    path-prepend "$HOME/bin"
    .tick-sh-rc '... prepended ~/bin to PATH'
  fi

  #
  ### ASDF
  #
  .tick-and-source .tick-sh-rc ~/.asdf/asdf.sh

  #
  ### DOCKER
  #
  [[ -d ~/.docker/bin ]] && path-append "$HOME/.docker/bin"

  #
  ###  HOMEBREW
  #
  .setup-homebrew() {
    .tick-sh-rc "[start] .setup-homebrew, INTELLIJ_ENVIRONMENT_READER=$INTELLIJ_ENVIRONMENT_READER"

    local brew_binary="$(glob-path-first /usr/local/bin/brew /opt/homebrew/bin/brew)"
    if [[ ! -e "$brew_binary" ]]; then
      .tick-sh-rc "... homebrew not installed"
      .tick-sh-rc "... execute: /bin/bash -c \"$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
      .tick-sh-rc "[end] .setup-homebrew"
      return 1
    fi

    eval "$($brew_binary shellenv $SHELL 2>/dev/null)"
    if [[ -d "$HOMEBREW_PREFIX" ]]; then
      .tick-sh-rc "... homebrew shellenv properly set HOMEBREW_PREFIX=$HOMEBREW_PREFIX"
    else
      .tick-sh-rc "... homebrew shellenv did not properly set \$HOMEBREW_PREFIX"
      .tick-sh-rc "[end] .setup-homebrew"
      return 1
    fi

    local brew_bin="$(substring-before-last $brew_binary '/')"
    path-prepend "$brew_bin"
    .tick-sh-rc "... prepended $brew_bin to PATH"

    local openssl_home="$HOMEBREW_PREFIX/opt/openssl@3"
    if [[ -e "$openssl_home" ]]; then
      path-prepend "$openssl_home/bin"
      .tick-sh-rc "... prepended $openssl_home/bin to PATH"
    fi

    .tick-sh-rc "[end] .setup-homebrew"
  }
  .setup-homebrew

  #
  ### JENV
  #
  if is-command jenv; then
    .setup-java-jenv() {
      .tick-sh-rc '[start] .setup-java-jenv'

      if is-zsh && [[ "$(whence -w jenv)" == "jenv: function" ]]; then
        .tick-sh-rc 'jenv already initialized'
      elif ! is-zsh && [[ "$(type -t)" == "function" ]]; then
        .tick-sh-rc 'jenv already initialized'
      else
        .tick-sh-rc '... initializing jenv'
        eval "$(jenv init --no-rehash -)"
        path-prepend "$HOME/.jenv/bin"
        .tick-sh-rc "... initialized jenv"
      fi

      local jenv_javahome="$(jenv javahome)"
      if [[ -z "$jenv_javahome" ]]; then
        .tick-sh-rc "jenv reports a blank JAVA_HOME"
      elif [[ ! -d "$jenv_javahome" ]]; then
        .tick-sh-rc "jenv reports a non-directory JAVA_HOME: $jenv_javahome"
      elif [[ ! -d "$jenv_javahome/bin" ]]; then
        .tick-sh-rc "jenv non-directory JAVA_HOME/bin: $jenv_javahome/bin"
      else
        export JAVA_HOME="$jenv_javahome"
      fi

      .tick-sh-rc "[end] .setup-java-jenv, JAVA_HOME=[$JAVA_HOME]"
    }
    .setup-java-jenv
  fi

  #
  ### MISE
  #
  if [[ -x "$HOME/.local/bin/mise" ]]; then
    .tick-sh-rc '... [start] activating mise'
    eval "$(~/.local/bin/mise activate $(shell-name))"
    .tick-sh-rc '... [end] activated mise'
  fi

  #
  ### PIPENV
  #
  if is-command pipenv; then
    export PIPENV_SHELL="$SHELL"
    .tick-sh-rc "pipenv: set PIPENV_SHELL=$PIPENV_SHELL"
  fi

  #
  ### POSTGRESQL (via Homebrew)
  #
  if [[ -z "$HOMEBREW_PREFIX" ]]; then
    .tick-sh-rc '[skip] pg: HOMEBREW_PREFIX not defined'
  elif ! is-command brew; then
    .tick-sh-rc '[skip] pg: brew command not installed'
  else
    .setup-pg() {
      export HOMEBREW_POSTGRESQL_SERVICE='postgresql@17'
      if [[ ! -e "$HOMEBREW_PREFIX/Cellar/$HOMEBREW_POSTGRESQL_SERVICE" ]]; then
        .tick-sh-rc "[skip] .setup-pg, invalid HOMEBREW_POSTGRESQL_SERVICE=$HOMEBREW_POSTGRESQL_SERVICE"
        return 1
      fi
      alias pg-restart='eval-quiet brew services restart $HOMEBREW_POSTGRESQL_SERVICE'
      alias pg-start='eval-quiet brew services start $HOMEBREW_POSTGRESQL_SERVICE'
      alias pg-stop='eval-quiet brew services stop $HOMEBREW_POSTGRESQL_SERVICE'
      alias pg-info='eval-quiet brew services info -v $HOMEBREW_POSTGRESQL_SERVICE'
    }
   .setup-pg
  fi

  #
  ### RANCHER DESKTOP
  #
  .setup-rancher-desktop() {
    if [[ -d ~/.rd/bin ]]; then
      path-append "$HOME/.rd/bin"
      .tick-sh-rc 'Rancher Desktop: appended ~/.rd/bin to PATH'
    fi
  }
  .setup-rancher-desktop

  #
  ### SCHEMASPY
  #
  if [[ -f "$HOME/lib/schemaspy.jar" ]]; then
    schemaspy() {
      local driver_path="$HOME/lib"
      local spy_output="schemaspy-out"
      while [[ "$1" =~ -[a-z] ]]; do case "$1" in
        -dp|--driver-path)    driver_path="$2"; shift 2;;
        -o|--outputDirectory) spy_output="$2"; shift 2;;
        *) break;;
      esac; done
      eval-quiet java -jar "$HOME/lib/schemaspy.jar" \
        -cat '%' \
        -dp "$driver_path" \
        -o  "$spy_output" \
        -noviews -noimplied -nopages -maxdet 9999 \
        $@
    }
    .tick-sh-rc 'schemaspy command defined'
  fi

  #
  ### SDKMAN
  #
  if [[ -f "$HOME/.sdkman/bin/sdkman-init.sh" ]]; then
    export SDKMAN_DIR="$HOME/.sdkman"
    source "$SDKMAN_DIR/bin/sdkman-init.sh"
    .tick-sh-rc '... initialized SDKMAN'
  fi

  #
  # SNOWFLAKE: added to .zshrc by Snowflake SnowSQL installer v1.2
  #
  local SNOWSQL_PKG="/Applications/SnowSQL.app/Contents/MacOS"
  if [[ -d "$SNOWSQL_PKG" ]]; then
    path-prepend "$SNOWSQL_PKG"
    .tick-sh-rc " ... prepended $SNOWSQL_PKG to PATH"
  fi

  #
  ### STARSHIP: git prompt
  #
  if is-command starship; then
    .tick-sh-rc '... [start] initializing starship'
    eval "$(starship init "$(shell-name)")"   # zsh or bash
    .tick-sh-rc "... [end] initialized starship, STARSHIP_SHELL=$STARSHIP_SHELL"
  fi


  .dot-source-extra-files $dot_fname
  .dot-store-mtime ~/$dot_fname

  .tick-sh-rc "[END-FILE] mtime=$(file-mtime ~/$dot_fname)"
}
.sh-rc-wrapper && unset -f .sh-rc-wrapper
