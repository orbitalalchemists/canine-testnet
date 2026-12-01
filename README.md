```markdown
# Jackal testnet — join instructions

A cooperative testnet (`jackal-testnet-1`) run by the Orbital Alchemists
validator. Testnet validators are set up **before launch**: this repo holds
the join script now, and the testnet genesis plus your node pack later.

## Step 1 — build the canined binary

The official `v5.1.2` release carries source only (no prebuilt binaries),
so build it — you need [Go](https://go.dev) installed first:

    git clone https://github.com/JackalLabs/canine-chain.git
    cd canine-chain
    git checkout v5.1.2
    make install

That puts `canined` in your Go bin (`~/go/bin/canined` by default). Run
`canined version` — it should print `5.1.2`. If your shell can't find the
command, that's fine: the script in Step 2 will ask you for the path.


## Step 2 — run join-testnet.sh

Download [join-testnet.sh](https://github.com/orbitalalchemists/canine-testnet/raw/join-v1/join-testnet.sh)
and check what you downloaded:

    sha256sum join-testnet.sh
    # expect: 4a1894834fff75c5f9b5337b47a182236b52ba530d52031b05aa28757b7c1c2e

Then run it:

    bash join-testnet.sh

It asks, in order:

1. **Testnet home** — press Enter to accept `~/canined-testnet`. A "home"
   is the folder where canined keeps this validator's keys and data. The
   home IS your validator's identity: created once, keys never replaced,
   **keep it until launch**.
2. **Path to the canined binary** — only if it can't find `canined` on
   your PATH; type the path to the file from Step 1 (`~/Downloads/canined`
   -style is fine).
3. **Moniker** — a short public name for your testnet validator.

A fresh key is created and its **mnemonic prints once** — save it somewhere
private. Nobody running the testnet will ever need it.

When it finishes it writes `join-info.txt` (default `~/join-info.txt`).
**Send the whole file to Orbital Alchemists.** It contains only public
information — address, consensus pubkey, moniker, chain-id, binary version
and sha — never any private key. If you already sent it, you're done.

## Re-running the script

Safe either way: if `join-info.txt` already exists it skips (send it, or
delete it to regenerate); if the home already exists it reuses everything
in it — keys are never replaced, so your identity cannot change.

## What happens next

We bake your validator into the testnet genesis from the file you sent,
then publish the launch pack in this repo (genesis, node config,
checklist).
```