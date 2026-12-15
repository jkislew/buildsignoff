# 🏗️ BuildSignoff — construction milestone sign-off ledger on Gno.land

**Live on Onyx testnet:** https://onyx.testnets.gno.land/r/g1g374cr4apc3k8pc5szduxwvzhxzew44wkwk8r4/buildsignoff
**Realm path:** `gno.land/r/g1g374cr4apc3k8pc5szduxwvzhxzew44wkwk8r4/buildsignoff`
**Mainnet:** deployment pending the hackathon's mainnet GNOT batch (same deployer key, per the Dec 11 organizer update) — the mainnet link will be added at the top of the DoraHacks build details as instructed.

Built for the **Gnome Tavern Hackathon** on DoraHacks (submissions close 18 Dec 2026 01:00 UTC) by an architect who runs building projects in Central Java, Indonesia.

## The problem

A building project is run by three parties who do not fully trust each other's paperwork: the **owner** who pays, the **architect** who certifies the work, and the **contractor** who builds it. In practice:

- Evidence for a finished milestone (site photos, concrete cube tests, drawings) travels over chat and email, with no fixed record of *which* version was approved.
- Approvals are ambiguous — "ok" in a chat thread is not a sign-off, and nobody can later prove who approved what, or when.
- A rejected submission can quietly be replaced, as if the first attempt never happened.
- Progress claims ("we're 80% done") are asserted by the party being paid, not computed from certified work.

Milestone *escrow* realms already exist in this hackathon. BuildSignoff is deliberately different: **it holds no money at all.** It is the certification layer that sits before any payment — the public, tamper-evident record that a milestone was evidenced, reviewed, and signed off by both parties who are not the builder.

## How it works

1. **CreateProject** — registers a project with exactly one owner, one architect and one contractor. All three addresses must be distinct (nobody certifies their own work) and the creator must be one of the three.
2. **AddMilestone** — the architect or owner defines scope as weighted milestones (basis points, 10000 = the whole job; weights per project can never exceed 10000). The contractor cannot invent work to certify.
3. **SubmitEvidence** — the contractor submits a content hash (`sha256:…`) of the evidence bundle plus a URL where reviewers can fetch it. Resubmitting after a rejection increments a **revision counter** and records the hash it replaces, forming a tamper-evident revision chain.
4. **Approve / Reject** — a milestone is approved only when **both** the architect **and** the owner have signed off on the same revision, in any order. Either reviewer can reject with a reason; the reason and the rejected revision stay on the public record, and sign-offs reset for the next revision.
5. **Render** — a public board anyone can audit: certified progress computed by the realm from approved weights, evidence hashes, who signed off, and at which block height.

### Security choices

- Authorization uses the **immediate caller** (`cur.Previous().Address()`), never `unsafe.OriginCaller()`, so a hostile realm cannot act for a party who merely signed a call somewhere else.
- Every mutating call must be a **direct user call** (`IsUserCall()`), rejecting cross-realm impersonation.
- Inputs are length-bounded and markdown-escaped in `Render`, so user text cannot break or inject into the public board.
- No coin custody, no banker, no transfers — the realm cannot lose or lock anyone's funds.

## Live demo state (Onyx testnet)

Project #0, **"Klinik Sehat — two-storey clinic"** (Semarang), is seeded with a real three-party flow — every step below is an on-chain transaction from the named party's own key:

| Step | Actor | Height |
|---|---|---|
| CreateProject + 4 milestones (25/35/20/20%) | architect `g1g374…k8r4` | 1867492–1867500 |
| Foundation evidence rev 1 | contractor `g1qjjr…2kd` | 1867502 |
| Architect sign-off → still in review | architect | 1867504 |
| Owner sign-off → **approved (25%)** | owner `g1tgrv…f52` | 1867506 |
| Structure evidence rev 1 | contractor | 1867507 |
| **Rejected** — cracked north-slope roof tiles | owner | 1867509 |
| Structure evidence **rev 2** (chains rejected hash) | contractor | 1867511 |
| Architect + owner sign-off → **approved (60%)** | both | 1867513–1867515 |
| Roofing/MEP evidence + architect sign-off (awaiting owner) | contractor + architect | 1867517–1867519 |

Open the realm and click the project: the board shows **60.0% certified**, the revision chain, and the milestone still in review. Evidence bundles live in [`evidence/`](evidence/) — their SHA-256 hashes match the hashes recorded on-chain, so anyone can verify the bundle a sign-off referred to.

## API

| Function | Caller | Effect |
|---|---|---|
| `CreateProject(cur, name, location, owner, architect, contractor) int` | one of the three parties | registers a project, returns its ID |
| `AddMilestone(cur, projectID, title, detail, weightBps) int` | architect or owner | adds a weighted milestone (sum ≤ 10000 bps) |
| `SubmitEvidence(cur, milestoneID, evidenceHash, evidenceURL, note) int` | contractor | submits/resubmits evidence, returns revision |
| `Approve(cur, milestoneID, note) string` | architect or owner | records one sign-off; approves when both are in |
| `Reject(cur, milestoneID, reason) string` | architect or owner | sends milestone back with a public reason |
| `ProgressBps(projectID) int` | anyone (query) | certified-complete share in basis points |
| `MilestoneStatus(milestoneID) string` | anyone (query) | `planned` / `submitted` / `approved` / `rejected` |
| `Render(path)` | anyone (query) | `""` = project board, `"project/<id>"` = project page |

## Run the tests

Requires the Gno toolchain v1.8.1. Note: the prebuilt binaries ship with a CI `GNOROOT` (`/__w/gno/gno`) that does not exist locally, so point `GNOROOT` at a source checkout of the same tag:

```bash
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh
export PATH="$HOME/.gno/bin:$PATH"
git clone --depth 1 --branch v1.8.1 https://github.com/gnolang/gno.git ~/gno-src
export GNOROOT=~/gno-src
cd buildsignoff
gno fmt -w ./... && gno lint ./... && gno test -v .
```

8 tests cover: role separation on creation, duplicate/stranger party rejection, weight-overflow and scope guards, two-key sign-off (one signature is not enough, contractor cannot self-approve), reject → resubmit revision chaining with sign-off reset, evidence guards, full completion + Render, and markdown escaping. Crossing-call aborts are asserted with `revive()`, and caller identity is simulated with `testing.SetRealm(testing.NewUserRealm(addr))`.

## Deploy

```bash
gnokey add jimkis                       # deployer key (testnet-only)
# fund it at https://faucet.gno.land (Onyx testnet)
gnokey maketx addpkg \
  -pkgpath "gno.land/r/<your-g1-addr>/buildsignoff" \
  -pkgdir ./buildsignoff \
  -gas-fee 50000ugnot -gas-wanted 40000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land \
  jimkis
```

Two field notes from the actual deploy: use the RPC **without** an explicit `:443` port (the explicit port timed out from our network; the bare host worked), and a fresh package takes ~30–60 s to activate before `vm/qrender` finds it.

## Roadmap (retention period)

- Mainnet deployment with the same key + seeded demo project, per the organizer's Dec 11 update.
- Variation orders: architect-approved scope changes that re-weight remaining milestones with a public reason.
- Photo-evidence anchoring helpers (hash a folder of site photos into one bundle hash) and an Adena-friendly web form over the realm's Actions.
- Retention/handover certificate: a final Render page summarizing the whole build as a printable completion record for the owner and the bank/insurer.

## References

- Gnome Tavern Hackathon (DoraHacks): https://dorahacks.io/hackathon/gnome-tavern
- Gno.land documentation — Getting started: https://docs.gno.land/builders/getting-started/
- Gno.land documentation — Running & testing Gno code: https://docs.gno.land/resources/gno-testing/
- Gno.land: https://gno.land · X: https://x.com/_gnoland
- Faucet: https://faucet.gno.land · Onyx explorer: https://onyx.testnets.gno.land

## License

MIT
