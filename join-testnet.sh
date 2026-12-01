#!/usr/bin/env bash
# join-testnet.sh — prepare for the Jackal testnet (jackal-testnet-1) run by
# Orbital Alchemists: create your testnet identities and the small info file
# to send back.
#
# A "home" is a folder where canined keeps keys and data. Your testnet
# validator gets its OWN home, so your existing node, keys and data are
# never touched.
set -euo pipefail

CANINED="${CANINED:-canined}"   # path to the canined binary, if not on PATH
KEY_NAME="${KEY_NAME:-testnet}"
CHAIN_ID="jackal-testnet-1"
OUT="${OUT:-$HOME/join-info.txt}"

# --- THE HOME — asked first, in plain words ----------------------------------
DEFAULT_HOME="${TESTNET_HOME:-$HOME/canined-testnet}"
echo "Your testnet validator lives in its own HOME: the folder where canined"
echo "keeps this validator's keys and data. The home IS your validator's"
echo "identity — created once, kept for the whole testnet."
read -rp "Testnet home (press Enter for $DEFAULT_HOME): " ANSWER
TESTNET_HOME="${ANSWER:-$DEFAULT_HOME}"
TESTNET_HOME="${TESTNET_HOME/#\~/$HOME}"   # accept "~/x" spelling
echo "Testnet home: $TESTNET_HOME   (keep this folder until launch)"

# --- the binary ---------------------------------------------------------------
if ! command -v "$CANINED" >/dev/null 2>&1; then
  echo
  echo "canined is not on your PATH — that's fine."
  read -rp "Path to the canined binary you got in Step 1 (e.g. $HOME/Downloads/canined): " CANINED
  CANINED="${CANINED/#\~/$HOME}"
  [ -x "$CANINED" ] || { echo "REFUSING: $CANINED is not an executable file — check the path"; exit 1; }
fi
echo "canined: $(command -v "$CANINED")  version: $("$CANINED" version 2>/dev/null | head -n1)"

if pgrep -x canined >/dev/null 2>&1; then
  echo "NOTE: a canined process is running (likely your mainnet node) — that is fine."
  echo "      Everything happens in the separate testnet home: $TESTNET_HOME"
  echo "      Your running node, its keys and its data are never touched."
fi

# --- the info file ------------------------------------------------------------
if [ -f "$OUT" ]; then
  echo "SKIP: $OUT already exists — send it to Orbital Alchemists, or delete it to regenerate."
  exit 0
fi

# --- the home: reuse it if it exists, create it only if it doesn't ------------
if [ -f "$TESTNET_HOME/config/genesis.json" ]; then
  echo "NOTE: this home already exists — keeping everything in it (keys are never replaced)."
  MONIKER="$(sed -n 's/^moniker = "\(.*\)"$/\1/p' "$TESTNET_HOME/config/config.toml")"
  [ -n "$MONIKER" ] || { echo "REFUSING: could not read the moniker from the home's config.toml"; exit 1; }
  echo "      Moniker (read from the home): $MONIKER"
else
  read -rp "Moniker (a short public name for your testnet validator): " MONIKER
  [ -n "$MONIKER" ] || { echo "REFUSING: a moniker is required"; exit 1; }
  "$CANINED" init "$MONIKER" --chain-id "$CHAIN_ID" --home "$TESTNET_HOME"
fi

# --- the account key ----------------------------------------------------------
if "$CANINED" keys show "$KEY_NAME" --home "$TESTNET_HOME" --keyring-backend test >/dev/null 2>&1; then
  echo "NOTE: key '$KEY_NAME' already exists in the testnet home — reusing it."
else
  echo "Creating a fresh key. The mnemonic prints ONCE below — save it somewhere private."
  echo "Orbital Alchemists never needs it and must never see it."
  "$CANINED" keys add "$KEY_NAME" --home "$TESTNET_HOME" --keyring-backend test
fi

ADDRESS=$("$CANINED" keys show "$KEY_NAME" -a --home "$TESTNET_HOME" --keyring-backend test)
PUBKEY=$("$CANINED" tendermint show-validator --home "$TESTNET_HOME")

{
  echo "# Testnet join info — send this whole file to Orbital Alchemists"
  echo "address:    $ADDRESS"
  echo "consensus:  $PUBKEY"
  echo "moniker:    $MONIKER"
  echo "chain_id:   $CHAIN_ID"
  echo "version:    $("$CANINED" version 2>/dev/null | head -n1)"
  echo "binary_sha: $(sha256sum "$(command -v "$CANINED")" | awk '{print $1}')"
} > "$OUT"

echo
echo "============================================================"
echo " JOIN INFO WRITTEN: $OUT"
cat "$OUT"
echo "============================================================"
echo "Send this file to Orbital Alchemists. NEVER send your mnemonic,"
echo "private keys, or any priv_validator_key.json — nobody but you may hold those."
echo "Keep your testnet home until launch — it holds your validator identity:"
echo "$TESTNET_HOME"