# Stage I — verification and release gate

Date: 2026-11-30. This is a manual test gate for the current static web app and Supabase project.

## Tests requiring two real accounts / browser sessions
- [ ] Signup: valid email, password; confirmation-required flow; resend confirmation.
- [ ] Login/logout; refresh and reopen; expired session; verify no cross-account session leakage.
- [ ] Create player/character; verify duplicate creation is handled and profile recovery is deterministic.
- [ ] Account A cannot SELECT, UPDATE, DELETE Account B's player, character, inventory, events, or story-access rows (test using API and UI).
- [ ] Verify a player cannot set players.is_blocked or assign auth_user_id/vk_user_id to another account.
- [ ] Verify owned-character RLS permits only own records; attempt changing player_id and character ownership.
- [ ] Chat: own active character can post only in current location; reject foreign character, foreign location, inactive/dead character, oversized message and rapid spam.
- [ ] Inventory: attempt quantity 0/negative, foreign character, foreign item, duplicates, forged equipped/metadata; ensure no unauthorized access.
- [ ] Client-side game stats: inspect direct API calls for arbitrary health/stamina/hunger/thirst/day/status/credits changes. This is currently an identified risk; not considered secured until server-authoritative operations exist.
- [ ] Reload/offline: disconnect network, perform actions, reconnect; compare server and local data; check conflict behavior and recoverability.
- [ ] Two devices: simultaneous edits, stale browser, logout on one device; no silent overwrite/data loss.
- [ ] Verify location list matches approved canonical map territories and avoid treating this list as the map asset. Do not edit map geometry.
- [ ] Console/network errors, realtime subscribe/unsubscribe, audio start/stop, page navigation.
- [ ] Verify browser does not contain service-role/secret key, and sensitive account data is not logged.

## Required dashboard-only checks
- [ ] Supabase Auth: enable breached-password protection; inspect minimum password policy.
- [ ] Auth: verify SMTP sender, confirmation email, resend and redirect allowlist using a real email account.
- [ ] Backups: verify the current plan's automated backup/PITR coverage, retention and restore procedure.
- [ ] Restore drill: restore to a separate project/environment and confirm schema plus data. Never restore over production for a test.
- [ ] Review project members, API keys, and any unused credentials; rotate only with coordinated client deployment.
- [ ] Review Auth rate limits and captcha/abuse controls for public signup.

## Exit criteria
Stage I is not complete until the dashboard checks, two-account API/RLS tests, persistence/recovery tests, and a safe server-authoritative design/test are verified. No later roadmap stage may start before this gate is passed.
