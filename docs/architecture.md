# Architecture notes

## Current implementation
Flutter / Dart, using the official standalone material_ui package. SharedWorld is an in-memory local domain model; UI reads it and calls domain methods. TicTacToe validates turns locally. There is no backend or secure data store in v0.1; the sender switch is a demo control, not an identity or authentication system.

## Proposed production boundary (not implemented)
Flutter -> authenticated API / realtime transport -> authoritative social/game services -> PostgreSQL. Evaluate Nakama for auth, private chat and matches. Use private S3-compatible media storage, FCM/APNs for notifications. Keep clients replaceable; do not make UI state the authority for pair membership, XP, rewards or game turns.

Suggested entities: user, pair, pair_member, pair_invite, conversation, message, attachment, game_session, game_move, pet, inventory, daily_task, activity_event, reward_ledger, streak.

Server derives sender identity from authenticated sessions; every read and write validates active membership. Use transactionally unique reward keys (pair, day, mission) and idempotency keys for messages and game moves. Game outcomes are calculated server-side. Streak dates use an explicitly agreed pair timezone and server time. Store only necessary user data. Blocking, leaving a pair, deletion and media access revocation require explicit lifecycle rules.

## Licensing
The first prototype is original implementation. Do not import PairNest, Duet, Garabu or other source until repository license, asset licenses, dependency licenses and attribution requirements have been checked. The Ozayga repository is public but has no project license chosen by the owner.

## Verification
Run flutter analyze and flutter test. Future integration tests must exercise two distinct authenticated users and deny unrelated-account access, duplicate rewards, stale game moves, revoked invitations and unauthorized media downloads.
