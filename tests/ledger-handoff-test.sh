#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
export fixture
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
export PATH="$fixture:$PATH"
cat > "$fixture/git" <<'STUB'
#!/bin/bash
case $1 in
  rev-parse) pwd -P ;;
  remote) echo dummy-private-origin ;;
esac
STUB
cat > "$fixture/gh" <<'STUB'
#!/bin/bash
[[ $3 == dummy-private-origin ]] || exit 1
echo "$access"
STUB
cat > "$fixture/t3" <<'STUB'
#!/bin/bash
echo dummy-private-output >&2
case "$*" in
  "thread list --project $fixture --json") [[ $failure != list ]] ;;
  "thread start --title Document verified server change $fixture -")
    [[ $failure != start ]] || exit 1
    cat > "$fixture/message"
    echo dummy-thread ;;
  *) exit 1 ;;
esac
STUB
chmod +x "$fixture"/{git,gh,t3}
key=$(printf '%064d' 1)
run() { bash utils/ledger-handoff.sh "$fixture" "$@" 2>&1; }
pending() {
  if output=$(run "$@"); then exit 1; fi
  [[ $output == 'handoff pending' && ! -e $fixture/message ]]
}
export access
for access in 'PUBLIC ADMIN' 'PRIVATE READ' ''; do
  pending dns "$key"
done
access='PRIVATE WRITE'
export failure
for failure in list start; do
  pending dns "$key"
done
failure=''
pending 'dns private-data' "$key"
pending dns raw-identifier
[[ $(run dns "$key") == 'handoff queued' ]]
grep -Fq "change key $key and category dns" "$fixture/message"
if grep -Eq 'dummy|private-data|raw-identifier' "$fixture/message"; then exit 1; fi
echo 'Isolated handoff checks passed'
