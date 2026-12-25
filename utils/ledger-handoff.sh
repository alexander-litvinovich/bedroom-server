#!/usr/bin/env bash
# Resolve the trusted project in T3 first. Never forward task text or tool output.
set -eu
trap 'echo "handoff pending"' EXIT
exec 2>/dev/null
[[ $# == 3 && $1 == /* && $3 =~ ^[0-9a-f]{64}$ ]] || exit 1
case $2 in
  docker|service|dns|network|proxy|exposure|backup|restore|permissions|deployment) ;;
  *) exit 1 ;;
esac

cd -- "$1"
[[ $(git rev-parse --show-toplevel) == "$(pwd -P)" ]]
origin=$(git remote get-url origin)
access=$(gh repo view "$origin" --json visibility,viewerPermission --jq '.visibility + " " + .viewerPermission')
case $access in
  "PRIVATE ADMIN"|"PRIVATE MAINTAIN"|"PRIVATE WRITE") ;;
  *) exit 1 ;;
esac
t3 thread list --project "$1" --json >/dev/null
t3 thread start --title 'Document verified server change' "$1" - >/dev/null <<MESSAGE
Bedroom Server verified a live $2 change. Deduplicate by change key $3 and category $2.
Check existing records and concurrent work first. Read only the relevant live state.
Update only the private Ledger. Mark verified facts and unverified claims separately.
If scope is unclear, record uncertainty. Never change the server or publish anything.
Exclude secrets, raw logs and configs. Confirm the result without private details.
MESSAGE
trap - EXIT
echo 'handoff queued'
