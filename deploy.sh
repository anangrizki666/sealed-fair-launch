#!/usr/bin/env bash
# Deploy SealedFairLaunch to BSC TESTNET (chain 97) once deployer has tBNB.
# Key lives in ~/.private/bnb-testnet-deployer.env (mode 600), never printed.
set -euo pipefail
export PATH="$HOME/.foundry/bin:$PATH"
cd "$(dirname "$0")"
set -a; source "$HOME/.private/bnb-testnet-deployer.env"; set +a
RPC=https://data-seed-prebsc-1-s1.bnbchain.org:8545
[ "$(cast chain-id --rpc-url $RPC)" = "97" ] || { echo "not chain 97"; exit 1; }
BAL=$(cast balance "$TESTNET_ADDRESS" --rpc-url $RPC)
echo "deployer $TESTNET_ADDRESS balance_wei=$BAL"
[ "$BAL" != "0" ] || { echo "no tBNB yet - claim faucet first"; exit 1; }
forge script script/Deploy.s.sol --rpc-url $RPC --broadcast --start-fresh --legacy --with-gas-price 1gwei --private-key "$TESTNET_PRIVATE_KEY" -vvv 2>&1 | tee /tmp/sfl-deploy.log | grep -viE 'private|key='
python3 - <<'PY'
import json,glob,re
f=sorted(glob.glob('broadcast/Deploy.s.sol/97/run-latest.json'))[-1]
d=json.load(open(f))
for t in d['transactions']:
    if t.get('contractName'): print(t['contractName'], t['contractAddress'], 'tx', t['hash'])
PY
