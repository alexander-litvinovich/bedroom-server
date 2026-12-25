## Finish a server change

Keep all server changes in Bedroom Server. After verifying a live change, automatically hand it off before replying.
Cover Docker, services, DNS, networking, reverse proxies, exposure, backup or restore settings, permissions and deployments.
Skip documentation, unapplied attempts and full rollbacks. Report any confirmed residual change.

1. Use `t3_project_list` on this server. Require one active Infrastructure Ledger project. Match its checkout and origin to the trusted Ledger repository.
2. For the key, SHA-256 hash a stable change reference (deployment, commit or thread plus change number). Reuse it on retries.
3. Run `bash utils/ledger-handoff.sh "$workspaceRoot" "$category" "$key"` with the exact registered project root. Use the affected category from the script. Repeat for distinct categories.
4. If identity, privacy, access or submission is uncertain, report `handoff pending` without details. Retry pending work on the next server task.
5. Report acceptance as queued. Claim a Ledger update only after confirmation.

Keep private links, paths, identifiers, topology, credentials, configurations and logs out of public output.
