# To the Yield 0.9.0 release review (2026-12-07)

Baseline: v0.8.1 GitHub release zip (sha256 c30fd016..., identical to dist/ToTheYield-0.8.1.zip). Confirmed by the author.
Reviewable sources: git tag v0.9.0 (scripts/, layer/, magelight/, spriggit/).

Scope: 21 of 42 files changed or added (Magelight icon/manifest/page; 4 scripts: Main, NpcDuel, UI, BystanderGhostEffect;
ChallengeDuel.yaml + layer manifest; 7 other .pex differ only by compile timestamp, decompiled identical). ESP unchanged.

Author-tested (in game, on the byte-identical 0.9.0-test1 build): hub card (record + picker), arranged player vs NPC
(SA follower Vyctorelle), arranged NPC vs NPC. Not tested: challenge blows-to-accept, dare-back, ghost sweep, summon fix
(summon never engaged: duel was vs a follower).

Release build vs tested build: only the two manifests' version strings differ; .pex differ only in the header timestamp
(Champollion identical for 11; TTY_NpcDuel does not decompile, 2 header bytes differ).

Checks: Caprica 0 errors; ESP round trip 0 differences; release check 0 problems; content-validate 0 errors/0 warnings;
save compatibility SAFE (no ESP change, no new VMAD properties). TTY_NpcDuel decompile cross-check NOT VERIFIED
(Champollion fails on its OnUpdate).

Findings and answers:
- D1 version strings 0.9.0-test1 -> 0.9.0: fixed (going to GitHub).
- D2 no 0.9.0 changelog: written, nexus/changelog-0.9.0.txt, used as GitHub release notes.
- D3 README "never turns into a real fight to the death": softened (S1 left).
- S1 blows-to-accept refuses if combat lasts over 2 s (worst case = 0.8.1 behaviour): author: leave it.
- S2 summon fix untested in game: author expects it fixed by the changes; left as is.
- Note: Papyrus Extender functions added (GetCommandingActor, GetCommandedActors, FindAllReferencesWithKeyword) are long-standing; no minimum version stated (pre-existing practice).
