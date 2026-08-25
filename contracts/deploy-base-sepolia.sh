#!/usr/bin/env bash
# Redeploy LTPAnchorRegistry to Base Sepolia with the regenesis SUWAPPUDB-ANCHOR
# domain (baked into src/LTPAnchorRegistry.sol, no constructor args).
#
# Prereqs (yours — not committable):
#   foundryup            # if `forge --version` doesn't show Foundry
#   export PRIVATE_KEY=0x...                 # funded Base Sepolia deployer
#   export BASE_SEPOLIA_RPC_URL=https://sepolia.base.org   # or your own RPC
#   export BASESCAN_API_KEY=...              # optional, for --verify
#
# Then:  bash deploy-base-sepolia.sh
set -euo pipefail
cd "$(dirname "$0")"
: "${PRIVATE_KEY:?set PRIVATE_KEY to the funded Base Sepolia deployer key}"
RPC="${BASE_SEPOLIA_RPC_URL:-https://sepolia.base.org}"

# Prefer the real Foundry forge over /usr/bin/forge (the ZOE gene tool).
export PATH="$HOME/.foundry/bin:$PATH"
forge --version | grep -qi foundry || { echo "real Foundry not found — run foundryup first"; exit 1; }
[ -d lib/forge-std ] || git clone --depth 1 https://github.com/foundry-rs/forge-std lib/forge-std
echo "Building (confirms SUWAPPUDB-ANCHOR bytecode)…"
forge build

VERIFY=()
[ -n "${BASESCAN_API_KEY:-}" ] && VERIFY=(--verify --etherscan-api-key "$BASESCAN_API_KEY" --chain 84532)

echo "Deploying to Base Sepolia (chainid 84532) via $RPC …"
forge script script/Deploy.s.sol:Deploy \
  --rpc-url "$RPC" \
  --private-key "$PRIVATE_KEY" \
  --broadcast "${VERIFY[@]}"

echo
echo "Done. Grab 'LTPAnchorRegistry deployed at: 0x…' above and set it as the"
echo "runtime ANCHOR_REGISTRY / registry_address for your Base Sepolia config,"
echo "then approve the signer + setChainKey if not done via INITIAL_* env."
