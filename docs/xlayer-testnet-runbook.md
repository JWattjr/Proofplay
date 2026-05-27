# X Layer Testnet Runbook

## 1. Prepare A Testnet Deployer

Create or choose a throwaway wallet for X Layer testnet deployment.

Add testnet OKB for gas, then set:

```bash
XLAYER_PRIVATE_KEY=0x...
XLAYER_CHAIN_ID=1952
XLAYER_RPC_URL=https://testrpc.xlayer.tech/terigon
XLAYER_EXPLORER_URL=https://www.okx.com/web3/explorer/xlayer-test
```

Do not commit the private key.

## 2. Deploy And Seed

```bash
npm run deploy:xlayer
```

The script deploys:

- `TestUSDT.sol`
- `FootballPredictionGame.sol`

Then it seeds:

- 3 football game events
- 12 markets matching the UI's deterministic market IDs

Copy the printed values into `.env`:

```bash
NEXT_PUBLIC_TEST_USDT_ADDRESS=0x...
NEXT_PUBLIC_FOOTBALL_PREDICTION_ADDRESS=0x...
NEXT_PUBLIC_XLAYER_RPC_URL=https://testrpc.xlayer.tech/terigon
```

Restart the dev server after changing public env vars.

## 3. Test User Flow

1. Run `npm run dev -- --port 3000`.
2. Open `/app`.
3. Connect wallet.
4. Enter `USA vs Paraguay`.
5. Open a market.
6. Click `Claim Test USDT`.
7. Select a pick and stake amount.
8. Click `Back Pick`.
9. Confirm Test USDT approval if prompted.
10. Confirm `placePrediction`.
11. Save the shown prediction ID and explorer link.

## 4. Test Admin Flow

1. Connect the deployer/owner wallet.
2. Open `/organizer`.
3. In `X Layer Testnet Controls`, enter a market ID.
4. Optional: close the market.
5. Resolve with the winning option index.
6. Confirm the X Layer transaction.

For YES/NO markets:

- `0` = Yes
- `1` = No

## 5. Test Claim Flow

1. Open `/app/profile`.
2. Enter the prediction ID from the user flow.
3. Click `Claim Winnings` after a correct pick resolves.
4. If the market was refunded instead, click `Claim Refund`.

## Demo Loop

For the hackathon video, use market `1` (`USA wins`) and option `0` (`Yes`):

1. Claim Test USDT.
2. Back `USA wins -> Yes`.
3. Admin resolves market `1` with winning option `0`.
4. Claim winnings.
5. Show OKX explorer links for deployment, pick, resolution, and claim.
