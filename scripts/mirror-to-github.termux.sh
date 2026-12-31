#!/usr/bin/env bash
# ESPEJO ESTANDAR - Termux/Android
# Instalacion: pkg update && pkg install git openssh
# Uso: export GH_TOKEN=... && ./scripts/mirror-to-github.termux.sh
set -euo pipefail
if [[ ! -d /data/data/com.termux/files/usr ]] && [[ -z "${TERMUX_VERSION:-}" ]]; then
  printf '[aviso] Script preparado para Termux; funciona tambien en Linux con git instalado.\n' >&2
fi
# GitLab -> GitHub: empuja ramas y etiquetas a GitHub.

: "${GH_TOKEN:?Define GH_TOKEN (variable CI/CD en GitLab)}"

GITHUB_REPO="${GITHUB_REPO:-BENDER35/msword.git}"
REMOTE_URL="${MIRROR_URL:-https://x-access-token:${GH_TOKEN}@github.com/${GITHUB_REPO}}"
REMOTE_NAME="github-mirror"

git remote remove "${REMOTE_NAME}" 2>/dev/null || true
git remote add "${REMOTE_NAME}" "${REMOTE_URL}"

if [[ "$(git rev-parse --is-shallow-repository)" == "true" ]]; then
  git fetch --unshallow --tags origin >/dev/null 2>&1 || true
fi
git fetch --force --prune --prune-tags --tags origin >/dev/null

declare -a refspecs=()
declare -a keep_branches=()
while IFS= read -r ref; do
  branch="${ref#refs/remotes/origin/}"
  [[ "${branch}" == "HEAD" ]] && continue
  refspecs+=("${ref}:refs/heads/${branch}")
  keep_branches+=("${branch}")
done < <(git for-each-ref --format='%(refname)' refs/remotes/origin/)

(( ${#refspecs[@]} > 0 )) || { printf '[error] no se encontraron ramas en origin\n' >&2; exit 1; }

git -c credential.helper= push --force --prune "${REMOTE_NAME}" "${refspecs[@]}" '+refs/tags/*:refs/tags/*'

# Prune mirror branches that no longer exist on origin.
while IFS= read -r remote_ref; do
  remote_branch="${remote_ref#refs/heads/}"
  found=0
  for keep in "${keep_branches[@]}"; do
    if [[ "${keep}" == "${remote_branch}" ]]; then
      found=1
      break
    fi
  done
  if (( found == 0 )); then
    git -c credential.helper= push "${REMOTE_NAME}" ":refs/heads/${remote_branch}"
  fi
done < <(git ls-remote --heads "${REMOTE_NAME}" | awk '{print $2}')
printf '[ok] espejo GitLab -> GitHub actualizado\n'
