#!/usr/bin/env bash

#
### PYTHON - PIPENV
#
if is-command pipenv; then
  export PIPENV_SHELL="$SHELL"
  .tick-sh-rc "pipenv: set PIPENV_SHELL=$PIPENV_SHELL"
fi

#
### PYTHON - PYENV
#
.setup-pyenv() {
  is-command pyenv || return
  .tick-sh-profile '[start] .setup-pyenv'

  export PYENV_ROOT="$HOME/.pyenv"
  path-prepend "$PYENV_ROOT/bin"
  eval "$(pyenv init --path)"
  eval "$(pyenv init -)"
  
  # .tick-sh-profile -e 'echo "... using $(2>&1 pyenv -v)"'
  # .tick-sh-profile -e 'echo "... using python version $(2>&1 pyenv version)"'
  # .tick-sh-profile -e 'echo "... $ which python: $(2>&1 which python)"'
  # .tick-sh-profile -e 'echo "... $ python -V: $(2>&1 python -V)"'

  pyenv-rehash-ln() {
    local opt_verbose=; [[ "$1" =~ -v ]] && opt_verbose='-v' && shift
    _verbose && opt_verbose='-v'

    local py_bin="$(brew --prefix)/Cellar/python@3.9/$(pyenv version-name)/bin"
    local py_shims="$PYENV_ROOT/shims"
    for f in "$py_bin"/*; do eval-verbose ln -sf $opt_verbose "$f" "$py_shims"; done
    if _verbose; then
      eval-echo ll $py_shims/
      echo 'python3 ...'; which python3; python3 -V
      echo 'python ...'; which python; python -V
      echo 'pip ...'; which pip; pip -V
    fi
  }
  ((_DOT_PYENV_REASH)) && .tick-sh-profile '... calling pyenv-rehash-ln'
  pyenv-rehash-ln
  # .tick-sh-profile -e 'echo "... $ which python: $(2>&1 which python)"'
  # .tick-sh-profile -e 'echo "... $ python -V: $(2>&1 python -V)"'

  .tick-sh-profile '[finish] .setup-pyenv'
}
.setup-pyenv

#
### PYTHON - PIP
#
.setup-pip() {
  ! is-command python && ! is-command python3 && return
  .tick-sh-profile '[start] .setup-pip'

  # .tick-sh-profile -e 'echo "... using pip version $(2>&1 pip --version)"'

  export VIRTUALENVWRAPPER_PYTHON="$(which python)"
  export VIRTUALENVWRAPPER_HOOK_DIR="$HOME/.virtualenvs"

  .tick-sh-profile '[finish] .setup-pip'
}
.setup-pip
