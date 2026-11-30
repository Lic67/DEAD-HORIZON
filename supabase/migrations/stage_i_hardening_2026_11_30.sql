-- Stage I hardening (2026-11-30)
-- Applied directly to live project and verified through catalog inspection.
-- Removes unnecessary elevated table privileges from browser roles and prevents
-- players from updating their own player record (including is_blocked).
REVOKE TRUNCATE, REFERENCES, TRIGGER ON ALL TABLES IN SCHEMA public FROM anon, authenticated;
DROP POLICY IF EXISTS players_update_own ON public.players;
