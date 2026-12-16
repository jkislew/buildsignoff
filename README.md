# 🏗️ Termin — termin tiga tanda tangan

**A construction milestone counts as done only with three signatures on the same locked spec.**

**Live on Onyx testnet (v2.1, current):** https://onyx.testnets.gno.land/r/g1g374cr4apc3k8pc5szduxwvzhxzew44wkwk8r4/terminv21
**Realm path:** `gno.land/r/g1g374cr4apc3k8pc5szduxwvzhxzew44wkwk8r4/terminv21`
**v2 (kept live):** https://onyx.testnets.gno.land/r/g1g374cr4apc3k8pc5szduxwvzhxzew44wkwk8r4/termin
**v1 (BuildSignoff, kept live):** https://onyx.testnets.gno.land/r/g1g374cr4apc3k8pc5szduxwvzhxzew44wkwk8r4/buildsignoff
**Mainnet:** deployment pending the hackathon's mainnet GNOT batch (same deployer key, per the Dec 11 organizer update) — the mainnet link will be added at the top of the DoraHacks build details as instructed.

Built for the **Gnome Tavern Hackathon** on DoraHacks (submissions close 18 Dec 2026 01:00 UTC) by an architect who runs building projects in Central Java, Indonesia. *Termin* is the Indonesian word for a staged payment milestone — the moment a contractor claims "this stage is done, pay me."

## The problem

A building project is run by parties who do not fully trust each other's paperwork: the **owner** who pays, the **architect** who certifies the work, and the **contractor** who builds it. In practice:

- The spec a milestone is judged against is agreed in chat, then quietly re-remembered differently at payment time.
- Evidence (site photos, concrete cube tests, drawings) travels over chat and email, with no fixed record of *which* version was approved.
- Approvals are ambiguous — "ok" in a chat thread is not a sign-off, and nobody can later prove who approved what, or when.
- A rejected submission can quietly be replaced, as if the first attempt never happened.
- Progress claims ("we're 80% done") are asserted by the party being paid, not computed from certified work.

Milestone *escrow* realms already exist in this hackathon. Termin is deliberately different: **it holds no money at all.** It is the certification layer that sits before any payment — the public, tamper-evident record that a milestone was specified, evidenced, attested, and signed off by both parties who are not the builder.

## The three locks (v2)

1. **Locked spec checklist.** `AddMilestone` stores the `sha256:` hash of the specification checklist agreed *before work starts* (the checklist files live in [`evidence-v2/`](evidence-v2/)). There is no function to edit it. `SubmitEvidence` must present the exact same checklist hash — a mismatch aborts, so evidence can never quietly answer an easier spec than the one that was locked. Render shows the locked hash and a ✓ match next to every submission.
2. **Agent attester — the fourth signer.** A project may register one attester address: an AI agent that inspects the evidence bundle against the locked checklist. `Attest(milestoneID, verdict, note)` (`pass` / `concern` / `fail`) is recorded on-realm **before any human sign-off**, once per evidence revision, and only from the registered attester address. Design decision: **the agent attests, humans decide** — attestation never replaces the architect + owner sign-off, and a `fail` verdict does not auto-block; but it is public forever, so overruling the agent is a visible act, not a silent one.
3. **Dispute freeze.** `Reject` freezes the milestone: the disputed revision's evidence, both sign-offs and the attestation are snapshotted into an immutable, append-only history. Nothing can edit or delete a frozen revision; the only way forward is a brand-new contractor revision, hash-chained to the frozen one. An approved milestone is final and can never be frozen retroactively.

Plus the v1 foundations: three distinct parties (nobody certifies their own work), weighted milestones in basis points (10000 = the whole job, never more), hashed evidence with a revision chain, two-key architect + owner sign-off in any order, certified progress computed by the realm, and a public Render board anyone can audit.

### Security choices

- Authorization uses the **immediate caller** (`cur.Previous().Address()`), never the transaction origin, so a hostile realm cannot act for a party who merely signed a call somewhere else.
- Every mutating call must be a **direct user call** (`IsUserCall()`), rejecting cross-realm impersonation — covered by a hostile-realm attack test using `testing.NewCodeRealm`.
- Approvals and attestations are locked per revision: no double approval, no replaying a frozen revision's approval into the next revision, no attesting after a human has signed, no second attestation to change the agent's mind.
- Inputs are length-bounded and markdown-escaped in `Render`, so user text cannot break or inject into the public board.
- No coin custody, no banker, no transfers — the realm cannot lose or lock anyone's funds.

## Live demo state (Onyx testnet, v2)

Realm deployed at height **1890451** from the same deployer key as v1. Project #0, **"Klinik Sehat — two-storey clinic"** (Semarang), is seeded with a real four-signer flow — every step is an on-chain transaction from that party's own key (architect `g1g374…k8r4`, owner `g1tgrv…f52`, contractor `g1qjjr…2kd`, agent attester `g1ewyd…3h`):

| Step | Actor | Height |
|---|---|---|
| CreateProject (with agent attester) + 4 milestones, each locking its checklist hash (25/35/20/20%) | architect | 1890476–1890484 |
| Foundation evidence rev 1 (checklist ✓ match) | contractor | 1890486 |
| **Agent attestation: PASS** | attester | 1890487 |
| Architect + owner sign-off → **approved (25%)** | both | 1890489–1890490 |
| Structure evidence rev 1 | contractor | 1890492 |
| **Agent attestation: CONCERN** (tile batch certificate missing) | attester | 1890494 |
| Architect sign-off | architect | 1890496 |
| **Rejected → 🧊 frozen** — cracked north-slope roof tiles | owner | 1890498 |
| Structure evidence **rev 2** (chains the frozen hash, same locked checklist) | contractor | 1890500 |
| **Agent attestation: PASS** | attester | 1890502 |
| Architect + owner sign-off → **approved (60%)** | both | 1890504–1890506 |
| Roofing/MEP evidence + agent PASS + architect sign-off (awaiting owner) | contractor + attester + architect | 1890508–1890512 |

Open the realm and click the project: the board shows **60.0% certified**, every locked checklist with its match status, the agent verdicts, and the frozen rev 1 dispute record (evidence hash, `concern` verdict, freeze reason) preserved under the approved rev 2. Checklist and evidence bundles live in [`evidence-v2/`](evidence-v2/) — their SHA-256 hashes match the hashes recorded on-chain, so anyone can verify exactly which spec and which evidence each signature referred to.

## v2.1 — hardened, 3 projects / 30 milestones (17 Dec 2026)

v2.1 ([`termin-v21/`](termin-v21/), realm `terminv21`, deployed Onyx height
1911045, gpas auto-approver passed) hardens v2 after an adversarial review:
markdown-link injection in Render is escaped including the evidence URL; a
registered agent attester can no longer be skipped — human sign-off aborts
until the current revision is attested; project scope locks after the first
approval and every milestone records the height its checklist was locked;
hashes must be exactly `sha256:` plus 64 hex; a dispute-freeze snapshot also
preserves the evidence URL and contractor note. **29/29 tests pass.**

Seeded live with **3 projects, 30 milestones** ([`evidence-v21/`](evidence-v21/)
checklists + evidence bundles, hashes match on-chain), four separate party
keys, ~110 on-chain transactions: Klinik Sehat clinic **47.0%** certified
(4/10 approved, roof milestone frozen in dispute), Rumah Tinggal house
**56.0%** (5/10, one freeze answered by a certified revision 2), Ruko
Fit-Out shophouse **32.0%** (3/10, fire-safety frozen, HVAC carrying a
public agent FAIL verdict awaiting human decision). Board totals:
12 approved, 2 frozen, 10 submitted (attested/submitted awaiting sign-off),
6 planned.

v1 remains live and untouched at the `buildsignoff` path (60.0% certified, 8 tests) as the safeguard submission; v2 is the same codebase evolved, in [`termin/`](termin/).

## API (v2)

| Function | Caller | Effect |
|---|---|---|
| `CreateProject(cur, name, location, owner, architect, contractor, attester) int` | one of the three humans | registers a project; `attester` may be `""` |
| `AddMilestone(cur, projectID, title, detail, weightBps, checklistHash) int` | architect or owner | adds a weighted milestone and **locks** its checklist hash |
| `SubmitEvidence(cur, milestoneID, evidenceHash, evidenceURL, note, checklistHash) int` | contractor | submits/resubmits evidence; checklist hash must match the locked one |
| `Attest(cur, milestoneID, verdict, note) string` | registered agent attester | records `pass`/`concern`/`fail` before human sign-off, once per revision |
| `Approve(cur, milestoneID, note) string` | architect or owner | records one sign-off; approves when both are in |
| `Reject(cur, milestoneID, reason) string` | architect or owner | **freezes** the disputed revision into immutable history |
| `ProgressBps(projectID) int` | anyone (query) | certified-complete share in basis points |
| `MilestoneStatus(milestoneID) string` | anyone (query) | `planned` / `submitted` / `approved` / `frozen` |
| `ChecklistHashOf(milestoneID) string` | anyone (query) | the locked checklist hash |
| `AttestationOf(milestoneID) string` | anyone (query) | current revision's agent verdict |
| `FrozenRevisions(milestoneID) int` | anyone (query) | dispute-history depth |
| `Render(path)` | anyone (query) | `""` = project board, `"project/<id>"` = project page |

## Tests — 29 passing (v2.1) / 24 passing (v2), including attack tests

Requires the Gno toolchain v1.8.1. Note: the prebuilt binaries ship with a CI `GNOROOT` that does not exist locally, so point `GNOROOT` at a source checkout of the same tag:

```bash
export PATH="$HOME/.gno/bin:$PATH"
git clone --depth 1 --branch v1.8.1 https://github.com/gnolang/gno.git ~/gno-src
export GNOROOT=~/gno-src
cd termin
gno fmt -w ./... && gno lint ./... && gno test -v .
```

10 functional tests cover: project creation with/without attester, locked checklist readability, attestation ordering, a `fail` verdict that humans may visibly overrule, freeze → new revision with untouched history, Render (board, frozen history, escaping) and full completion. 14 attack tests cover: **checklist mismatch**, **attestation by non-agent** (architect/owner/contractor/stranger), **double approval**, wrong signers (incl. the attester trying to approve), **replay of a frozen revision's approval**, editing evidence after lock, attesting after human sign-off, double attestation, attesting an approved/frozen milestone, retroactive rejection of an approved milestone, **hostile-realm indirect calls**, duplicate/party-attester registration, scope/checklist guards, and evidence guards. Crossing-call aborts are asserted with `revive()`; caller identity is simulated with `testing.SetRealm(testing.NewUserRealm(addr))` and `testing.NewCodeRealm(...)` for the hostile realm.

## Deploy

```bash
gnokey add jimkis                       # deployer key (testnet-only)
# fund it at https://faucet.gno.land (Onyx testnet)
gnokey maketx addpkg \
  -pkgpath "gno.land/r/<your-g1-addr>/termin" \
  -pkgdir ./termin \
  -gas-fee 100000ugnot -gas-wanted 60000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land \
  jimkis
```

Field notes from the actual deploys: use the RPC **without** an explicit `:443` port (the explicit port timed out from our network; the bare host worked), a fresh package takes ~30–60 s to activate before `vm/qrender` finds it, and the v2 realm used 54.3M gas to deploy.

## Roadmap (retention period)

- Mainnet deployment with the same key + seeded demo project, per the organizer's Dec 11 update.
- More seeded projects/milestones and a live-flow demo video of the final version.
- Variation orders: architect-approved scope changes that re-lock a new checklist version with a public reason (the old checklist stays in history).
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
