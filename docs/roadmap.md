# Product roadmap

Ozayga is a chat-first shared world, for friends as well as romantic partners. The name is provisional as a commercial brand until trademark/store checks. No public discovery or dating features in the first release.

## v0.1 — local prototype
- [x] Four connected screens: chat, games, world, missions.
- [x] Local sender switch, text messages, daily reciprocal streak.
- [x] Pass-and-play XOX and a sample Turkish word puzzle.
- [x] Shared pet feeding, XP/coins, daily rewards.
- [x] Domain and widget tests written.
- [ ] Verify Flutter CI and native device rendering.

## v0.2 — private social foundation
- [ ] Evaluate Nakama (Apache-2.0 upstream) against requirements; pin versions after testing. PostgreSQL and Docker Compose for local development; Coolify deployment guide.
- [ ] Auth and session lifecycle, secure token storage, profile settings, mutually accepted expiring invitations, pair membership authorization and revocation.
- [ ] Chat history with cursor pagination, realtime updates, delivery/reconnection, idempotent sends, block/report, rate limits and notification preferences.
- [ ] Object storage for photos with signed access, content validation, size limits and deletion. No public media buckets.
- [ ] Turkish and English localization, accessibility, dark mode.

## v0.3 — games and shared progression
- [ ] Authoritative turn-based game sessions with chat invites, reconnect and rematch.
- [ ] Word chain, hangman, XOX, word guessing; curated/licensed dictionaries.
- [ ] Daily tasks (send a photo, play together, mutual messages, configurable high-volume milestones); avoid incentivizing spam and unsolicited photos.
- [ ] Server-calculated streak, shared day boundary, duplicate event protection, opt-out and grace policy.
- [ ] Pet adoption, asynchronous care, animations, shared inventory and cosmetic unlocks.

## v0.4 — closed beta
- [ ] Store-ready account deletion, privacy notice, safety/report workflows, age eligibility, retention and data export.
- [ ] CI for Android/iOS, integration tests using two accounts, load testing, backups, monitoring and recovery.
- [ ] Optional cosmetics/subscriptions only after the core experience is reliable.

## First release non-goals
No public feed, forced streak notifications, loot boxes, or payment integration in the prototype. No claim of encrypted messaging until the security design and implementation support it.
