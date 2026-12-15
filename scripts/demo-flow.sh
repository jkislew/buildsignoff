#!/bin/bash
# Reproduces the seeded three-party demo flow on Onyx testnet.
# Needs three funded gnokey keys named: jimkis (architect), siteowner, contractor.
# Each call prompts for that key's password.
set -eu
export PATH="$HOME/.gno/bin:$PATH"
ADDR=g1g374cr4apc3k8pc5szduxwvzhxzew44wkwk8r4
OWNER=g1tgrvjgkuxlhp73ca9rre54lweu07k0mn4k2f52
CONTRACTOR=g1qjjr434uy6pa76xsmrewdwt3tgjl9lacs8t2kd
PKG=gno.land/r/$ADDR/buildsignoff
RPC=https://rpc.onyx.testnets.gno.land
call() { local key=$1; shift; local func=$1; shift; local f=(); for a in "$@"; do f+=(-args "$a"); done
  gnokey maketx call -pkgpath $PKG -func "$func" "${f[@]}" -gas-fee 10000ugnot -gas-wanted 10000000 -chainid onyx-1 -remote $RPC "$key"; }
# See README "Live demo state" for the exact call sequence and heights.
gnokey query vm/qrender -data "$PKG:" -remote $RPC
gnokey query vm/qrender -data "$PKG:project/0" -remote $RPC
