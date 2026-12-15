#!/usr/bin/env bash

# Acme is not a real former employer, but is commonly used to represent a company.
# The Acme-specific dotfiles are meant as templates for future hooks.

.sh-rc-Acme-wrapper() {
  local dot_fname='.sh_rc.Acme'

  # Do not execute scripts if they have already been run this session and are not modified since.
  .dot-ok-to-skip ~/$dot_fname && return 

  .reload-sh-rc-Acme() {
    .dot-reset-mtimes
    eval-quiet source ~/.sh_rc.Acme
  }

  .tick-sh-rc-Acme() { .tick -s '.sh_rc.Acme' "$SHELL \$\$=$$ $@"; }
  .tick-start-line .tick-sh-rc-Acme $dot_fname


  #
  ### GCLOUD aliases
  #
  alias gcp='gcloud'
  alias gcp-projects-list='eval-quiet gcloud projects list'
  alias gcp-config-list='eval-quiet gcloud config list'
  alias gcp-config-set-project-sandbox-devl='eval-quiet gcloud config set project sandbox-devl-3470794309'
  alias gcp-config-set-project-dlic-np-dev='eval-quiet gcloud config set project dlic-np-dev-3824380783'

  #
  ### GRADLE aliases
  #
  alias gw='eval-quiet ./gradlew'
  alias gw-tasks='eval-quiet ./gradlew tasks'
  alias gw-tasks-application='eval-quiet ./gradlew tasks --group application'
  alias gw-tasks-build='eval-quiet ./gradlew tasks --group build'
  #
  alias gwh='eval-quiet ./gradlew help'
  alias gwh-task='eval-quiet ./gradlew help --task'
  #
  alias gw-ktlint-format='eval-quiet ./gradlew ktlintFormat'
  alias gwkf='eval-quiet gw-ktlint-format'
  #
  alias gw-onyx-generate-graphql-code='eval-quiet ./gradlew generateGraphQLCode'
  #
  alias gw-liquibase-drop-all='eval-quiet ./gradlew liquibaseDropAll'
  alias gw-liquibase-history='eval-quiet ./gradlew liquibaseHistory'
  alias gw-liquibase-rollback-1='eval-quiet ./gradlew liquibaseRollbackCount -PliquibaseCommandValue=1'
  alias gw-liquibase-rollback-1-sql='eval-quiet ./gradlew liquibaseRollbackCountSql -PliquibaseCommandValue=1'
  alias gw-liquibase-status='eval-quiet ./gradlew liquibaseStatus'
  alias gw-liquibase-update='eval-quiet ./gradlew liquibaseUpdate'
  alias gwlu='eval-quiet gw-liquibase-update'
  #
  alias gw-publish-to-maven-local='eval-quiet ./gradlew publishToMavenLocal'
  #
  alias gw-integrationTest='eval-quiet ./gradlew :server:integrationTest'
  alias gw-unitTest='eval-quiet ./gradlew :server:test'

  # #
  # ### Windsurf
  # if [[ -d "$HOME/.codeium/windsurf/bin" ]]; then
  #   path-append "$HOME/.codeium/windsurf/bin"
  # fi

  #
  ### ONYX environment initialization
  #
  if ! is-shell-interactive; then
    .tick-sh-rc-Acme "[skip] Onyx: shell is not interactive"
  else
    .setup-onyx() {
      .tick-sh-rc-Acme "[start] Onyx initialization, INTELLIJ_ENVIRONMENT_READER='$INTELLIJ_ENVIRONMENT_READER'"

      export ONYX_DEBUG=false; [[ -n "$INTELLIJ_ENVIRONMENT_READER" ]] && export ONYX_DEBUG=false
      export ONYX_TRACE=false
      export ONYX_NO_PROFILE=true
      export LOAD_PARALLEL=true

      .tick-sh-rc-Acme " [end] Onyx initialization"
    }
    .setup-onyx
  fi

  .dot-source-extra-files $dot_fname
  .dot-store-mtime ~/$dot_fname

  .tick-sh-rc-Acme "[END-FILE] mtime=$(file-mtime ~/$dot_fname)"
}
.sh-rc-Acme-wrapper && unset -f .sh-rc-Acme-wrapper
