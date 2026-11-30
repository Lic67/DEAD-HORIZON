# DEAD HORIZON — Stage I preliminary audit (2026-11-30)

Scope: repository `main`, frontend/auth flow, public Supabase schema, RLS policies, effective table privileges, Supabase security/performance/health advisors. This began as a read-only audit. A non-destructive performance index was added after verification (see change log below). No game data was modified.

## Current baseline
- Public GitHub repository; static frontend (`index.html`, `styles.css`, `app.js`), no build pipeline or test suite detected at repository root.
- Frontend uses Supabase JS v2 via CDN and a publishable key (not a service-role key).
- Supabase public schema contains 12 tables; RLS is enabled on all inspected public tables.
- Seven location records are present, as expected. Canonical map geometry was not touched.
- No Supabase Edge Functions are deployed.
- Existing frontend includes auth, profile/character bootstrap, localStorage fallback, character/inventory sync, territory presence and radio chat.

## Findings (prioritized)

### Critical/high — resolve before treating this as production-ready
1. **Client-authoritative gameplay state.** The client directly writes character health, stamina, hunger, thirst, game-day/status and inventory quantity, and inserts journal events. RLS restricts ownership but does not make these values authoritative or prevent a player from manipulating their own state. Plan server-side validated game actions and master-only privileged operations; do not expose service-role credentials.
2. **Auth onboarding is not verified.** Leaked-password protection is disabled (Supabase security advisor warning). Actual mail delivery, confirmation and redirect configuration were not tested from a real mailbox/device during this audit.
3. **Data backup/recovery remains unverified.** No database backup/export restore test was performed. Before schema/security changes, arrange a verified backup and restore path.

### Medium — investigate/fix in Stage I
4. **RLS advisor findings:** `profiles` and `bot_settings` have RLS enabled but no policies. This is currently deny-by-policy behavior; confirm intended access model before adding any policy.
5. **Radio/chat policy limitation:** current chat read policy appears scoped to messages in the location of the querying user's own active character. This likely prevents players from reading messages posted by other characters in that location. Leave functional redesign for the appropriate later roadmap stage.
6. **Resolved:** added a non-destructive index on `chat_messages.character_id`; verified it exists in PostgreSQL.
7. **Static frontend dependency:** Supabase JS is loaded from a CDN without a locally pinned dependency/lockfile or automated checks.
8. **Legacy/contradictory README:** claims the build is not multiplayer and that server features will be added later, despite current server-backed profile, presence and chat code. Documentation needs updating after repairs.
9. **Persistence risk in frontend:** localStorage and remote sync coexist; inspect error/reconciliation behavior and verify that offline changes cannot silently overwrite newer server data.

## Advisor snapshot (initial)
- Security: 2 informational RLS-without-policy findings (`profiles`, `bot_settings`); 1 warning (leaked-password protection disabled).
- Performance (initial): missing index on `chat_messages.character_id`; index added and verified. Seven unused-index notices are now advisory; **do not remove indexes solely on a short/early usage sample**.
- Health: no findings returned.
- Edge functions: none deployed.

## Stage I next work (sequence)
1. Establish and verify a backup/export plus recovery plan before altering live schema or auth.
2. Verify Auth email confirmation, SMTP/delivery, redirect URLs and leaked-password protection.
3. Audit table/column grants and RLS policies as a matrix; document intended master/player privileges.
4. Close unsafe direct gameplay writes through a safe, staged server-side authority design, avoiding accidental loss or lockout.
5. Test sign-up/login, profile bootstrap, sync and data recovery.
6. Re-run security/performance/health advisors and verify every change.

## Change log\n- Added `chat_messages_character_id_idx` on `public.chat_messages(character_id)` using an idempotent migration. Confirmed the index definition in `pg_indexes`. No table rows were changed.\n\nNo changes were made to canonical Greyhaven geography or to stages II–XII.


## Additional access review
- Effective table-level grants were checked for `anon` and `authenticated`. Anonymous table-level CRUD is not granted on the player/game tables; public SELECT access is limited to catalog/location/active-quest tables, and is additionally governed by RLS. Authenticated access uses table/column grants plus RLS policies.
- `profiles` and `bot_settings` have no table-level access for anon or authenticated and no RLS policies; this is deny-by-default, not a discovered open read path.
- No database triggers were found in the public schema during this review.
- Auth settings, SMTP delivery, backup availability, and restore procedure remain unverified and require access to dashboard settings or a real end-to-end test. Do not claim these are fixed.
