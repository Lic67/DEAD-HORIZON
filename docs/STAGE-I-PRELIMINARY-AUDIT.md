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