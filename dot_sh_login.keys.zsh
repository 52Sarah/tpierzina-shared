#!/usr/bin/env zsh

# Shell-agnostic functions for managing macOS applicatioon shortcut keys.
.sh-login-keys-wrapper() {
  local dot_fname='.sh_login.keys'

  # Do not execute scripts if they have already been run this session and are not modified since.
  .dot-ok-to-skip ~/$dot_fname && return 

  .reload-sh-login-keys() {
    .dot-reset-mtimes
    eval-quiet source ~/$dot_fname
  }

  .tick-sh-login-keys() { .tick -s $dot_fname "$SHELL \$\$=$$ $@"; }
  .tick-start-line .tick-sh-login-keys $dot_fname

  function keys-usage() {
    [[ -n "$1" ]] && echo-stderr "$*"
    echo-stderr "usage: keys [--list]"
    echo-stderr "            --add domain key_string"
    echo-stderr "            --export [~/.config/macos_keys.yaml]"
    echo-stderr "            --import [~/.config/macos_keys.yaml]"
  }

  function keys() {
    if [[ -z "$1" ]] || matches "$1" '^(-l|--list)$'; then
      keys-list
    elif matches "$1" '^(-a|--add)$' && [[ -n "$3" ]]; then
      keys-add "$2" "$3"
    elif matches "$1" '^(-e|--export)$'; then
      local yaml_file="${2:-$HOME/.config/macos_keys.yaml}"
      echo-debug "YF: $yaml_file"
      local yaml_dir="$(dirname "$yaml_file")"
      echo-debug "YD: $yaml_dir"
      eval-echo mkdir -p "$yaml_dir"
      eval-debug keys-export > "$yaml_file"
    elif matches "$1" '^(-i|--import)$'; then
      local yaml_file="${2:-$HOME/.config/macos_keys.yaml}"
      echo-debug "YF: $yaml_file"
      [[ ! -e "$yaml_file" ]] && keys-usage "keys: $yaml_file: no such file" && return 1
      eval-debug keys-import < "$yaml_file"
    else
      keys-usage && return 1
    fi
  }

  function keys-list() {
    local domain=''
    defaults find NSUserKeyEquivalents 2>&1 | while read line; do
      echo-debug "L: $line"
      if matches "$line" "^Found 1 keys in domain '.+': \{\$"; then
        domain="$(sed -E -n "s/^Found 1 keys in domain '(.+)': {\$/\\1/p" <<< "$line")"
        echo-debug "D: $domain"
      # # "033Actions033Markdown033Markdown List" = "@$8";
      elif matches "$line" "^\"033.+\" = \".+\";\$"; then
        local menu="$(sed -E -n 's/^"033(.+)" = ".+";$/\1/p' <<< "$line")"
        echo-debug " - M: $menu"
        local key_string="$(sed -E -n 's/^"033.+" = "(.+)";$/\1/p' <<< "$line")"
        echo-debug "   K: $key_string"
        local key_names="${key_string//\@/[⌘] + }"
        local key_names="${key_names//\^/[^] + }"
        local key_names="${key_names//\$/[Shift] + }"
        local key_names="${key_names//\~/[⌥] + }"
        echo-debug "   N: $key_names"
        printf "  keys --add %-40s %-60s %-16s  # %s\n" "'$domain'" "'${menu//033/->}'" "'$key_string'" "$key_names"
      else
        echo-debug "IGNORE"
      fi
    done
  }

  function keys-add() {
    echo "keys-add $1 $2"
  }

  function keys-export() {
    local domain=''
    defaults find NSUserKeyEquivalents 2>&1 | while read line; do
      if matches "$line" "^Found 1 keys in domain '.+': \{\$"; then
        domain="$(sed -E -n "s/^Found 1 keys in domain '(.+)': {\$/\\1/p" <<< "$line")"
        printf '\n%s:\n' "$domain"
        echo-debug "D: $domain"
      # # "033Actions033Markdown033Markdown List" = "@$8";
      elif matches "$line" "^\"033.+\" = \".+\";\$"; then
        local menu="$(sed -E -n 's/^"033(.+)" = ".+";$/\1/p' <<< "$line")"
        echo-debug " - M: $menu"
        local key_string="$(sed -E -n 's/^"033.+" = "(.+)";$/\1/p' <<< "$line")"
        echo-debug "   K: $key_string"
        local key_names="$(key-names "$key_string")"
        echo-debug "   N: $key_names"
        printf '  - menu: "%s"\n' "${menu//033/->}"
        printf '    key_string: "%s"  # %s\n' "$key_string" "$key_names"
      else
        echo-debug "IGNORE"
      fi
    done
  }

  # pipe yaml in
  function keys-import() {
    local domain=''
    while read line; do
      echo-debug "L: $line"
      if matches "$line" '^.+:$'; then
        domain="$(sed -E -n 's/^(.+):$/\1/p' <<< "$line")"
        echo-debug "D: $domain"
      elif matches "$line" '^ {0,1}- menu: ".+"$'; then
        local menu="$(sed -E -n 's/^ {0,1}- menu: "(.+)"$/\1/p' <<< "$line")"
        echo-debug " - M: $menu"
      elif matches "$line" '^ {0,3}key_string: ".+".*$'; then
        local key_string="$(sed -E -n 's/^ {0,3}key_string: "(.+)".*$/\1/p' <<< "$line")"
        echo-debug "   K: $key_string"
        printf "keys-add '%s' '%s'\n" "$domain" "$key_string"
      else
        echo-debug "IGNORE"
        continue
      fi
    done
  }

  function key-names() {
    [[ -z "$1" ]] && echo-stderr "usage: key-names key_string" && return 1
    local key_names="${1//\@/[⌘] + }"
    key_names="${key_names//\^/[^] + }"
    key_names="${key_names//\$/[Shift] + }"
    key_names="${key_names//\~/[⌥] + }"
    if matches "$key_names" '^.*[a-z]$'; then
      local letter="$(upper <<< "${key_names[-1]}")"
      key_names="${key_names[0,-2]}${letter}"
    fi
    echo "$key_names"
  }

  .dot-store-mtime ~/$dot_fname
  .tick-sh-login-keys "[END-FILE] mtime=$(file-mtime ~/$dot_fname)"
}
.sh-login-keys-wrapper && unset -f .sh-login-keys-wrapper
