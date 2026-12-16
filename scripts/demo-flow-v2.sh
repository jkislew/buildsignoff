#!/bin/bash
# Termin v2 live state queries (Onyx testnet). Seeded flow heights are in README.
set -eu
export PATH="$HOME/.gno/bin:$PATH"
PKG=gno.land/r/g1g374cr4apc3k8pc5szduxwvzhxzew44wkwk8r4/termin
RPC=https://rpc.onyx.testnets.gno.land
gnokey query vm/qrender -data "$PKG:" -remote $RPC
gnokey query vm/qrender -data "$PKG:project/0" -remote $RPC
gnokey query vm/qeval -data "$PKG.ProgressBps(0)" -remote $RPC
gnokey query vm/qeval -data "$PKG.FrozenRevisions(1)" -remote $RPC
