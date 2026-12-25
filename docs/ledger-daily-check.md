# Daily reconciliation proposal

Keep this disabled until the owner approves the private Ledger baseline.
Build the collector against that baseline in the private project. Keep server changes in Bedroom Server.

## Before starting an agent

Run the following check once a day locally. T3 fixed-time schedules start an agent even on quiet days.
Use a local timer after approval if unchanged days must cost zero model tokens.

1. Acquire a nonblocking exclusive lock shared by the collector and Ledger writers. Skip overlapping runs.
2. Read only approved configuration fields from live sources. Include deployed image digests and durable settings.
3. Drop uptime, timestamps, counters, transient IDs and secrets. Sort unordered lists and serialize with stable keys.
4. If any required read fails, flag an incomplete check locally. Preserve the last accepted snapshot.
5. Compare each category with the last accepted snapshot. Exit silently on equality.
6. For each difference, key the pending record by category, baseline revision and new snapshot digest.
7. Save pending records atomically. Release the lock before dispatch. Skip queued keys with an active run.
8. Verify the private destination as for a live change. Send only the category and key with the prompt below.
9. Retry failed or abandoned runs. Advance the snapshot only after the Ledger confirms the same verified change under lock.

## Review prompt

> Review the pending category and key in the private Ledger. Recheck only the affected facts read-only.
> Merge duplicates with existing handoffs. Label evidence verified or unverified. Keep unknown changes pending for review.
> Update only private documentation. Never change the server. Route remediation to Bedroom Server.
> Return a status without private details.

## Acceptance checks

Use dummy snapshots before activation. Reordering and uptime changes must yield zero dispatches.
A changed digest must yield one dispatch across concurrent runs. A failed read must preserve the baseline.
A failed dispatch must remain retryable. A confirmed change must produce no further dispatch.
