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

# Do not execute scripts if they have already been run this session.
(( _DOT_SH_RC_LOADED )) && return 0

source ~/.sh_bootstrap

.sh-rc-wrapper() {
  local dot_fname=~/.sh_rc

  .reload-sh-rc() {
    unset _DOT_SH_RC_LOADED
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
  ### HOMEBREW: Several tools rely on Homebrew being set up, so initialiaze it first.
  # 
  .setup-homebrew() {
    if [[ -n "$_DOT_SKIP_HOMEBREW_SETUP" ]]; then
      .tick-sh-rc "[skip] _DOT_SKIP_HOMEBREW_SETUP detected"
      return 0
    fi
    .tick-sh-rc "[start] .setup-homebrew"

    local brew_binary="$(glob-path-first /usr/local/bin/brew /opt/homebrew/bin/brew)"
    if [[ ! -e "$brew_binary" ]]; then
      .tick-sh-rc "... homebrew not installed"
      .tick-sh-rc "... execute: /bin/bash -c \"$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
      .tick-sh-rc "[end] .setup-homebrew"
      return 1
    fi

    eval "$($brew_binary shellenv $(shell-name) 2>/dev/null)"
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

    brew-bundle-dump() {
      brew bundle dump --file=~/Brewfile --force
    }
    brew-bundle-install() {
      brew bundle install --file=~/Brewfile
      brew bundle check --file=~/Brewfile   # verify, no changes
    }
    .tick-sh-rc "[end] .setup-homebrew"
  }
  .setup-homebrew

  #
  ### ASDF
  #
  if [[ -e ~/.asdf/asdf.sh ]]; then
    .tick-and-source .tick-sh-rc ~/.asdf/asdf.sh
  fi

  #
  ### DOCKER
  #
  .setup-docker() {
    if ! is-command docker; then
      [[ ! -d ~/.docker/bin ]] && return 1
      path-append "$HOME/.docker/bin"
    fi
    
    docker-ls-containers() { 
      eval-quiet docker container ls --all \
        --format "'table {{.ID}}\\t{{.Names}}\\t{{.Image}}\\t{{.Status}}\\t{{.RunningFor}}\t{{.Networks}}\\t{{.Ports}}'" $@
      }
    docker-ls-images() { 
      eval-quiet docker image ls --all \
        --format "'table {{.ID}}\\t{{.Image}}\\t{{.CreatedAt}}\\t{{.Size}}\\t{{.Networks}}\\t{{.Ports}}'" $@
      }
  }
  .setup-docker

  #
  ### GIT
  #
  .setup-git() {
    alias gbr='eval-quiet git branch'
    alias gbrv='eval-quiet git brv' # git-extras
    alias gbr-rm='eval-quiet git br-rm'
    alias gbr-mv='eval-quiet git br-mv'
    alias gbr-cp='eval-quiet git br-cp'
    #
    git-branch-print() {
      git branch --show-current
    }
    #
    # make a backup copy of current branch using timestamp 'mmdd' as default suffix
    git-branch-bak() {
      local mmdd="${1:-$(date +'%m%d')}"
      local git_branch="$(git-branch-print)"
      eval-quiet git br-cp \"$git_branch\" \"${git_branch}.BAK.${mmdd}\"
    }
    alias gbr-bak='eval-quiet git-branch-bak'
    #
    git-branch-set-upstream() {
      eval-quiet git branch --set-upstream-to "origin/$(git-branch-print)"
    }
    git-branch-set-upstream-to() { 
      eval-quiet git branch --set-upstream-to "${@:-origin/$(git-branch-print)}"
    }
    git-branch-unset-upstream() { 
      eval-quiet git branch --unset-upstream
    }
    #
    git-rebase-develop() {
      eval-quiet git fetch \
      && eval-quiet git rebase origin/develop
    }
    git-rebase-main() {
      eval-quiet git fetch \
      && eval-quiet git co main \
      && eval-quiet git pull --ff-only --progress \
      && eval-quiet git co - \
      && eval-quiet git rebase main \
      && eval-quiet git log -n 5
    }
    #
    alias gl='eval-quiet git log -n 5'
    alias glo='eval-quiet git log1 -n 5'
    alias glog='eval-quiet git log2 -n 5'
    #
    alias gpff='eval-quiet git pull --ff-only --progress'
    #
    alias git-rebase-abort='eval-quiet git rebase --abort'
    #
    alias gs='eval-quiet git stash'
    alias gs-help='eval-quiet git stash -h'
    alias gs-list='eval-quiet git stash list' 
    alias gs-listd='eval-quiet git stash list --date=short' 
    alias gs-lists='eval-quiet git stash list --stat' 
    alias gs-apply='eval-quiet git stash apply' 
    alias gs-show='eval-quiet git stash show'
    #
    alias gsa='eval-quiet gs-apply'
    alias gsl='eval-quiet gs-list' 
    alias gsld='eval-quiet gs-listd' 
    alias gsls='eval-quiet gs-list --stat' 
    alias gss='eval-quiet gs-show' 
    #
    alias gst='eval-quiet git st'
    alias gsta='eval-quiet git st1'
    alias gstat='eval-quiet git st2'
    alias gstatu='eval-quiet git st3'
    #
    gacp() {
      eval-quiet git status
      printf 'Press RETURN for git add/stage, or Ctrl-C to abort: '; IFS= read -r reply || return 0
      eval-quiet git add --verbose . || return 1
      eval-quiet git commit --verbose -F - || return 1
      printf 'Press RETURN for git push, or Ctrl-C to abort: '; IFS= read -r reply || return 0
      eval-quiet git push --verbose
    }
  }
  .setup-git

  #
  ### GRADLE
  #
  alias gw='./gradlew'

  #
  ### IntelliJ IDEA
  #
  # Use `idea` as a command-line launcher for IntelliJ IDEA
  idea() {
    open -a 'IntelliJ IDEA' $@ 2> /dev/null || open -a 'IntelliJ IDEA CE' $@
  }

  #
  ### JAVA
  #
  jh() {
    if [[ -z "$1" || "$1" == "-V" ]]; then
      eval-quiet /usr/libexec/java_home -V
      return 0
    elif [[ -n "$2" ]]; then
      echo-stderr 'usage: jh [25|21|17|11|1.8|...]'
      return 1
    fi
    local try_java_home="$(/usr/libexec/java_home -F -v $1 2> /dev/null)"
    [[ -z "$try_java_home" ]] && echo-stderr "jh: unable to locate a Java Runtime that supports: $1" && return 1
    eval-quiet export JAVA_HOME="$try_java_home"

    # Let apps launched after this see the updated JAVA_HOME value.
    eval-quiet launchctl setenv JAVA_HOME "$JAVA_HOME"
  }

  #
  ### LESS
  #
  # See: https://ss64.com/bash/less.html
  # -#, --shift               Percent of screen to scroll right and left for wide files
  # -A, --SEARCH-SKIP-SCREEN  Search just after current line, not visible page
  # -F, --quit-if-one-screen  Do not display prompt for short files
  # -g, --hilite-search       Only hilite one search result
  # -i, --ignore-case         Ignore case unless pattern contains uppercase letters
  # -J, --status-column       Displays column at left for search matches
  # -m, --long-prompt         Prompts like 'more'; -M even more verbose
  # -n, --line-numbers        Suppress line numbers in prompt
  # -N, --LINE-NUMBERS        Show line numbers at start of each line
  # -q, --quit-at-eof         Exit second time at eof, not just with 'q'; -Q quits first time
  # -r, --raw-control-chars   Render all escape sequences properly; -R renders only colors
  # -s, --squeeze-blank-lines Consecutive blank lines shown as one
  # -S, --chop-long-lines     Truncate long lines, do not wrap
  # -w, --hilite-unread       Highlight "new" line after 1+ pages forward movement; -W after any 1+ lines
  # -X, --no-init             Do not clear screen when loading
  export LESS='--shift=.33 --SEARCH-SKIP --quit-if-one --status-column --LONG-PR --quit-at-eof --raw --squeeze --HILITE-UNREAD --no-init'
  export LESSEDIT='subl --new-window --wait --stay %f\:%lm'

  #
  ### JENV
  #
  .setup-jenv() {
    if [[ -d ~/.jenv ]]; then
      .tick-sh-rc '[start] .setup-jenv'

      if ! is-command jenv; then
        .tick-sh-rc '... initializing jenv'
        eval "$(jenv init --no-rehash -)"
        .tick-sh-rc "... initialized jenv"
      fi

      local jenv_javahome="$(jenv javahome)"
      if [[ -z "$jenv_javahome" ]]; then
        .tick-sh-rc "WARNING: jenv reports a blank JAVA_HOME"
      elif [[ ! -d "$jenv_javahome/bin" ]]; then
        .tick-sh-rc "WARNING: jenv non-directory JAVA_HOME/bin: $jenv_javahome/bin"
      else
        export JAVA_HOME="$jenv_javahome"
      fi

      .tick-sh-rc "[end] .setup-jenv, JAVA_HOME=[$JAVA_HOME]"
    fi
  }
  .setup-jenv

  #
  ### KUBECTL
  #
  .setup-kubectl() {
    ! is-command kubectl && return
    .tick-sh-rc '[start] .setup-kubectl'

    k-less()      { qeval kubectl $@ | less; }
    
    k-help()      { k-less "$@" --help; }
    k-config()    { k-less config "$@"; }
    k-get()       { k-less get "$@"; }
    k-describe()  { k-less describe "$@"; }
    k-explain()   { k-less explain "$@"; }
    k-logs()      { k-less logs "$@"; }
    alias k='k-less' kh='k-help' kc='k-config' kg='k-get' kd='k-describe' ke='k-explain' kl='k-logs'
    
    # get $1 resources (pods/deployments/etc.) for $2 app
    k-get-resource-for-app() {
      local res= app=
      while [[ -n "$1" ]]; do
        [[ "$1" = "-r" ]] && res="$2" && shift 2
        [[ "$1" = "-a" ]] && app="$2" && shift 2
      done
      [[ -z "$res" && -z "$app" ]] && eecho 'usage: k-get-resource-for-app -r res -a app [kubectl_opts ...]' && return 1
      eeval k-get $res -l "app=$app" -L 'alt-name,app,version' "$@"
    }
    alias kg-res-app='k-get-resource-for-app'

    kg-ns() { qeval k-get namespaces "$@"; }

    kg-pods() { qeval k-get pods -L alt-name,app,version "$@"; }
    alias kgp='kg-pods'

    # get pods for app $1      
    kg-pods-app() {
      [[ -z "$1" ]] && eecho 'usage: kg-pods-app app [kubectl_opts ...]' && return 1
      qeval k-getres--app -r pods -a "$1"
    }
    kgp-app() { k-getpods--app "$@"; }
    
    kg-pods-grep() {
      [[ -z "$1" ]] && echo-stderr 'usage: kg-pods-grep pattern [...]' && return 1
      local patterns=
      while [[ -n "$1" ]]; do patterns="$patterns|$1"; shift; done
      qeval "kg-pods | egrep '^NAME $patterns' | egrep -v 'Completed'"
    }
    alias kgp-grep='kg-pods-grep'

    
    # delete all pods for app $1      
    k-deletepods--app() {
      [[ -z "$1" ]] && eecho 'usage: k-deletepods--app app [kubectl_opts ...]' && return 1
      local app="$1" && shift
      eeval kubectl delete pods -l "app=$app" "$@"
    }
    
    k-logs--app() {
      [[ -z "$1" ]] && eecho "usage: k-logs--app app [kubectl_opts ...]" && return 1
      local app="$1" && shift
      local now="$(date +'%Y%m%d_%H%M%S')"
      local ns="$(kubens --current)"
      eeval "kubectl logs -l app=$app --tail -1 $@" \
        "| grep -E '^\{'" \
        "| tee $ns-$app.$now.FULL.log.json" \
        "| jq '{timestamp, logger, thread, level, message}'" \
        " > $ns-$app.$now.log.json"
      ls -pghF "$ns-$app.${now:0:8}_"*
    }
    .tick-sh-rc "[end] .setup-kubectl"
  }
  .setup-kubectl

  #
  ### MISE
  #
  .setup-mise() {
    [[ -n "$_DOT_SKIP_MISE_SETUP" ]] && return 0
    [[ ! -x "$HOME/.local/bin/mise" ]] && return 0
    .tick-sh-rc "[start] .setup-mise"

    eval "$(mise activate $(shell-name))"

    .tick-sh-rc "[end] .setup-mise"
  }
  .setup-mise

  #
  ### POSTGRESQL (via Homebrew)
  #
  .setup-pg() {
    [[ -n "$_DOT_SKIP_PG_SETUP" ]] && return 0
    [[ -z "$HOMEBREW_PREFIX" ]] && .tick-sh-rc '[skip] pg: HOMEBREW_PREFIX not defined' && return 1
    .tick-sh-rc "[start] .setup-pg"

    local HOMEBREW_POSTGRESQL_SERVICE='postgresql@17'
    if [[ ! -e "$HOMEBREW_PREFIX/Cellar/$HOMEBREW_POSTGRESQL_SERVICE" ]]; then
      .tick-sh-rc "[skip] .setup-pg, invalid HOMEBREW_POSTGRESQL_SERVICE=$HOMEBREW_POSTGRESQL_SERVICE"
      return 1
    fi
    export HOMEBREW_POSTGRESQL_SERVICE

    alias pg-restart='eval-quiet brew services restart $HOMEBREW_POSTGRESQL_SERVICE'
    alias pg-start='eval-quiet brew services start $HOMEBREW_POSTGRESQL_SERVICE'
    alias pg-stop='eval-quiet brew services stop $HOMEBREW_POSTGRESQL_SERVICE'
    alias pg-info='eval-quiet brew services info -v $HOMEBREW_POSTGRESQL_SERVICE'
    .tick-sh-rc "... defined pg-* aliases for $HOMEBREW_POSTGRESQL_SERVICE"

    .tick-sh-rc "[end] .setup-pg"
  }
 .setup-pg

  #
  ### RANCHER DESKTOP
  #
  if [[ -d ~/.rd/bin ]]; then
    path-append "$HOME/.rd/bin"
    .tick-sh-rc '... Rancher Desktop: appended ~/.rd/bin to PATH'
  fi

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
  ### STARSHIP: prompt
  #
  .setup-starship() {
    [[ -n "$_DOT_SKIP_STARSHIP_SETUP" ]] && return 0
    .tick-sh-rc '[start] initializing starship'

    eval "$(starship init "$(shell-name)")"   # zsh or bash

    .tick-sh-rc "[end] initialized starship, STARSHIP_SHELL=$STARSHIP_SHELL"
  }
  .setup-starship


  # Set JDK to 17 unless overriden by _DOT_JAVA_VERSION.
  _QUIET=1 jh ${_DOT_JAVA_VERSION:=17}

  # Make key env vars available to UI apps, esp. IntelliJ
  _QUIET=1 launchctl-copyenvs PATH JAVA_HOME


  .dot-source-extra-files $dot_fname

  export _DOT_SH_RC_LOADED=1
  .tick-end-line .tick-sh-rc $dot_fname
}
.sh-rc-wrapper && unset -f .sh-rc-wrapper
