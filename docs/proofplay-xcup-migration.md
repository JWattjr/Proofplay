# ProofPlay X Cup Rebuild Audit

## Features And Files To Remove Or Disable

- Physical check-in, QR/NFC, proof missions: `src/hooks/useMissionVerification.ts`, `src/components/CheckInModal.tsx`, `src/components/MissionVerifyAction.tsx`, `src/components/MissionQRCodePanel.tsx`, `src/lib/check-in.ts`, `src/lib/verification.ts`.
- Organizer event SaaS flows: legacy `/app/create`, `/organizer/create`, `/organizer/event/[id]`, event registration APIs, entry dialogs, and attendee tables.
- Social/friend/connection signals: `src/app/api/connections/route.ts`, friend signal panels, profile connection tags.
- XP, badges, reputation, 0G proof agent: `src/lib/reputation-agent.ts`, `src/app/0g-proof`, `/api/reputation/summary`, badge sections, XP leaderboards.
- Generic event categories and POAP-style attendance: legacy `community_events`, `event_registrations`, `proof_records`, and `user_connections` tables should stay during migration but no longer drive the product UX.

## Features To Keep And Adapt

- Wallet and Privy sign-in: `ProofPlayAuthProvider`, `WalletLoginButton`.
- UI shell, cards, modals, responsive layouts, and table/card patterns.
- Profile basics via `user_profiles`.
- Leaderboard UI patterns, now changed from XP to points.
- Token and contract interaction patterns, now targeting USDT-backed predictions.
- NFT reward architecture ideas, now scoped to optional football event rewards.

## New Models, Components, And Contracts

- Models: `GameEvent`, `Market`, `Prediction`, `GameLeaderboard`, `PvPMatch`, `UserPvPStats`, `NFTReward`.
- Components: football home cards, game event page, market list, `PredictionModal`, match leaderboard, PvP leaderboard, admin dashboard.
- Contract: `contracts/FootballPredictionGame.sol` with admin game/market creation, USDT staking, market resolution, 0/1 point recording, claim winnings, and refunds.

## Migration Plan

1. Route main UX to football games and disable old user-created event/mission flows.
2. Add MongoDB football collections beside legacy Supabase tables.
3. Move read/write APIs from mock football data to MongoDB `game_events`, `markets`, `predictions`, PvP matches, and leaderboards.
4. Deploy the football prediction contract with USDT token address and platform fee.
5. Wire `Back Pick` to USDT approval and `placePrediction`.
6. Wire admin resolution to `resolveMarket`, recalculate DB leaderboards, and expose claim/refund states.
7. Migrate or archive legacy proof/mission data once production football data is confirmed.

## Implementation Order

1. Static football domain and visible UX rebuild.
2. MongoDB persistence and admin-only route guards.
3. USDT approval and prediction placement.
4. Admin market close/resolve/cancel/refund.
5. Point and leaderboard sync.
6. NFT reward claim or admin distribution.
