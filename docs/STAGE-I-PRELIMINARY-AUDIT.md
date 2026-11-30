# DEAD HORIZON — Stage I audit (2026-11-30)

Scope: static frontend, Supabase public schema/RLS/grants and advisors. No gameplay rows or canonical map geometry were altered.

## Baseline
- Static HTML/CSS/JS; no build/test pipeline observed.
- Supabase JS v2 via CDN and publishable key.
- 12 public tables with RLS enabled, 7 locations, no deployed Edge Functions.
- Client currently directly mutates character stats and inventory and stores fallback state locally. Ownership RLS does not validate game rules.

## Findings and changes
1. **Client-authoritative gameplay (critical, unresolved):** client directly writes character attributes and inventory. Needs server-validated game operations; not rewritten without tests and backup.
2. **Auth hardening pending:** leaked-password protection disabled per Auth Advisor. Mail delivery/confirmation/redirects require dashboard and real-device tests.
3. **Backup/restore pending:** availability and restore tests remain unverified. Avoid destructive schema changes until verified.
4. **RLS findings:** profiles and bot_settings have RLS but no policies; deny-by-default. No policies added.
5. **Radio/chat policy:** location read policy appears tied to own active character's location; needs testing/redesign in later appropriate stage.
6. **Performance:** chat_messages.character_id index previously added and verified. Do not remove unused-index notices based on early usage.
7. **Dependency/testing:** Supabase JS loaded via CDN; pinning and automated tests absent.
8. **Persistence risk:** localStorage and remote sync coexist; conflict/recovery tests pending.
9. **Privilege hardening applied:** revoked TRUNCATE, REFERENCES, TRIGGER on public tables from anon/authenticated. Verified no remaining matching grants.
10. **Player self-modification fix applied:** removed players_update_own policy (users could modify their player row, including is_blocked). Remaining player policies: read-own/create-own.

## Applied live changes
- REVOKE TRUNCATE, REFERENCES, TRIGGER ON ALL TABLES IN SCHEMA public FROM anon, authenticated;
- DROP POLICY IF EXISTS players_update_own ON public.players;
- SQL record: supabase/migrations/stage_i_hardening_2026_11_30.sql
- No game rows changed; no map changes.

## Advisor baseline
- Security: profiles and bot_settings RLS-without-policy informational; leaked-password warning.
- Performance: chat_messages.character_id index issue resolved; seven unused-index notices retained for observation.
- Health: no findings returned initially. No Edge Functions.

## Stage I outstanding
- Verify backup and restore.
- Enable breached-password protection and verify auth settings/delivery.
- Build/test server-validated gameplay operations and safely migrate client writes.
- End-to-end auth/profile/character/inventory/sync tests, persistence recovery tests, rerun advisors.

Stage I is not complete. Stages II–XII have not been started.

## Additional verification (2026-11-30)
- Project state: ACTIVE_HEALTHY, PostgreSQL 17.12. This confirms service availability only, not backup/restore coverage.
- RLS catalog audit confirmed ownership predicates for characters, inventory, game_events, player_quests, story_access, players and location-scoped chat. No public write policies found for catalog/locations/quests.
- `characters_update_own` still lets the owner directly alter gameplay fields; `inventory_insert_own`/`inventory_update_own` similarly allow client-authoritative inventory. This is a functional integrity vulnerability, not an ownership isolation bypass. Removing these write policies now would break the current app sync and could strand user progress; they must be replaced with tested server-side operations before revocation.
- `players_create_own` currently validates `auth_user_id = auth.uid()`; players update policy has been removed. Column grants still exist, but without an update policy the self-update is blocked by RLS.
- Confirmed no deployed Edge Functions. Server-validated game operations do not yet exist.
- Auth configuration and backup restore coverage cannot be verified through currently available project tools; no destructive restore was attempted.
- A manual two-account, recovery, offline, realtime and browser abuse test gate is documented in `docs/STAGE-I-VERIFICATION-CHECKLIST.md`.

Stage I remains open. Blocking exit criteria: Auth breached-password setting/email confirmation tests, backup/restore drill, two-account RLS tests, client-authoritative game state replacement and end-to-end recovery validation. No later stages started.

## Static client review — app.js (2026-11-30)
- Client-authoritative sync is confirmed in source: direct UPDATE to characters for health/stamina/hunger/thirst/day/status/name; inventory upsert/delete; direct chat inserts; direct location updates. Ownership policies alone do not enforce gameplay legitimacy.
- Local state and server state have separate mutation/sync paths. Remote character loading maps hunger/thirst inversely into local food/water. Reconciliation has not been exercised and must be tested before altering this flow.
- Sync persists character values and inventory, but not the character's location in the periodic sync payload; movement uses a separate direct update call. This separation increases risk of stale state/partial failure.
- Remote inventory sync upserts existing catalog items and removes items whose local quantity is absent/zero; unknown local items without catalog matches are skipped. This needs an explicit reconciliation test before modifying inventory logic.
- Auth state callback is deferred with setTimeout to avoid work directly in the auth callback. Profile load and remote sync still lack automated regression tests.
- Client includes publishable Supabase key only; no service-role key observed in app.js/index.html. Publishable keys are intended for client exposure; security relies on RLS.
- Chat client-side throttle (1.8 sec) is not a server-side abuse control. Message size is client-limited to 500 characters; verify DB/server enforcement.
- Presence and realtime functionality are browser/session dependent and still require multi-user test.
- Audio is generated locally using Web Audio API, not external media assets; browser gesture and device restrictions need testing.
- Stage I has not been completed. No code change was made during this source review to avoid introducing an untested auth/sync regression.

## Policy and database integrity review — follow-up
- Policy definitions were re-read directly from pg_policies. Characters and inventory use ownership predicates through players.auth_user_id; chat INSERT additionally checks character ownership, matching location and active status; chat SELECT requires an active owned character in the message location.
- Public reads are limited by policies to item_catalog and locations, and active quests. No public write policy was found on these tables.
- player_quests and story_access are read-only to authenticated clients under current policy set; profiles and bot_settings have RLS but no policies (deny by default).
- DB-level integrity constraints include health/stamina/hunger/thirst bounds, nonnegative credits and game_day >= 1, inventory quantity > 0 and uniqueness per character/item, and chat message length. These constraints are useful but do not prevent owners from setting otherwise valid arbitrary gameplay values.
- No destructive policy or gameplay write revocation performed: app's current persistence is dependent on those writes, and backup/recovery and regression test gate is not yet passed.


## Repeat audit — 2026-11-30 10:43 local follow-up
- Supabase Security Advisor still reports leaked-password protection disabled (WARN); this remains a dashboard/plan-gated blocker.
- RLS policy catalog re-read: characters UPDATE remains owner-scoped but client-authoritative; inventory CRUD remains owner-scoped but client-authoritative; chat INSERT is owner/current-location/active-character scoped; chat SELECT location-scoped for an active owned character; game_events insert/read scoped to owned character; players insert/read own only.
- Advisor Health remains clean (no findings); no Edge Functions exist; migrations are present through stage_i_privilege_hardening_20261130.
- profiles and bot_settings remain RLS-enabled with no policies (deny-by-default); kept intentionally rather than granting access.
- This repeat review does not certify backup, restore, signup-email, multi-account isolation, offline reconciliation, or abuse controls; these require user/dashboard or isolated test environment validation.
