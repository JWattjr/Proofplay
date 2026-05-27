# MongoDB Data Model

ProofPlay X Cup uses MongoDB as the app database. Supabase tables are legacy migration artifacts and should not be used for new football prediction features.

## Collections

- `users`
- `game_events`
- `markets`
- `predictions`
- `game_leaderboards`
- `pvp_matches`
- `user_pvp_stats`
- `nft_rewards`

## Seed Data

Set:

```bash
MONGODB_URI=
MONGODB_DB_NAME=proofplay_xcup
```

Then run:

```bash
npm run seed:mongodb
```

The seed script inserts the current X Cup demo games, markets, PvP standings, and NFT reward configs.

## Recommended Document Shapes

`game_events`

```json
{
  "id": "usa-paraguay",
  "chainGameId": 1,
  "teamA": "USA",
  "teamB": "Paraguay",
  "title": "USA vs Paraguay",
  "competition": "ProofPlay X Cup",
  "matchStartTime": "2026-06-12T20:00:00Z",
  "marketCloseTime": "2026-06-12T19:45:00Z",
  "status": "OPEN",
  "totalPool": 18420,
  "rewardMode": "PLAYER"
}
```

`markets`

```json
{
  "id": "m1",
  "chainMarketId": 1,
  "gameId": "usa-paraguay",
  "title": "USA wins",
  "category": "Match Result",
  "type": "YES_NO",
  "options": [
    { "id": "yes", "optionIndex": 0, "label": "Yes" },
    { "id": "no", "optionIndex": 1, "label": "No" }
  ],
  "minStake": 5,
  "totalPool": 6200,
  "status": "OPEN"
}
```

`predictions`

```json
{
  "id": "prediction_...",
  "chainPredictionId": "1",
  "userId": "0x...",
  "gameId": "usa-paraguay",
  "marketId": "m1",
  "optionId": "yes",
  "optionIndex": 0,
  "amountUSDT": 25,
  "txHash": "0x...",
  "status": "ACTIVE",
  "isCorrect": null,
  "pointsEarned": 0,
  "claimed": false,
  "createdAt": "2026-05-26T00:00:00.000Z"
}
```

`pvp_matches`

```json
{
  "id": "pvp-usa-1",
  "gameEventId": "usa-paraguay",
  "playerAId": "user-1",
  "playerBId": null,
  "playerAHits": 0,
  "playerBHits": 0,
  "playerAPickCount": 2,
  "playerBPickCount": 0,
  "result": null,
  "playerAPoints": 0,
  "playerBPoints": 0,
  "status": "PENDING",
  "createdAt": "2026-06-12T19:45:00Z"
}
```

`user_pvp_stats`

```json
{
  "userId": "user-1",
  "player": "Alex Rivera",
  "totalPvPPoints": 2840,
  "rankTitle": "Veteran",
  "wins": 23,
  "losses": 6,
  "draws": 7,
  "byes": 1,
  "matchesPlayed": 37
}
```

## Indexes

The seed script creates the key indexes:

- unique `game_events.id`
- unique `markets.id`
- unique `markets.chainMarketId`
- unique `predictions.id`
- `predictions.userId + predictions.gameId`
- `markets.gameId + markets.status`
- unique leaderboard rows per game/user
- unique `pvp_matches.id`
- `pvp_matches.gameEventId + pvp_matches.status`
- `pvp_matches.playerAId + gameEventId` and `playerBId + gameEventId`
- unique `user_pvp_stats.userId`
- `user_pvp_stats.totalPvPPoints` descending

## PvP Resolution Notes

PvP is separate from market payouts. At match start, pair users who have at least one USDT-backed prediction for the game. Prefer the 1-2 pick, 3-4 pick, and 5-6 pick buckets. After admin market resolution, count correct predictions as hits, assign 100/30/50/50 PvP points, then update `user_pvp_stats`.

Current MVP endpoints:

- `POST /api/xcup/pvp/pair` with `{ "gameEventId": "usa-paraguay" }`
- `POST /api/xcup/pvp/resolve` with `{ "gameEventId": "usa-paraguay" }`

These endpoints use MongoDB predictions only. They do not modify USDT market payouts.
