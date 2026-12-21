# To the Yield 0.9.1 release review (2026-12-19)

Baseline: releases/0.9.0 (SHIPPED-MANIFEST, zip sha256 8e499ea1...; git 8ce38cb = tag v0.9.0).
Reviewable sources: this commit (scripts/, layer/, magelight/, spriggit/, nexus/).

Scope: 8 test commits (test1-test8) + review fixes. Changed: TTY_Main, TTY_NpcDuel; new TTY_SBKO, TTY_SBKOBridge
(compiled against imports/SBKO_API.psc from SimpleBleedoutKO 2.3.0, never shipped); ChallengeDuel.yaml; hub page
(Settings tab); both manifests; ESP adds global TTY_KnockOutLosers 0x814 (appended, default 1); verify_release.py.

Author-tested (in game): SBKO hand-over on test6 (NPC duel KO, heal wake, 2026-12-11) and test8 (2026-12-19:
4 accepted, 2 skipped as recovered 98-99%, conceded skipped; installed bytes = test8 dist zip); steadying after a
duel; Arrange a duel with spawned NPCs (test5 era); ChallengeDuel fired 5x 2026-12-19; Magelight retry (test4,
reported working by a Lorerim user). Not seen in game: SBKO-already-holds path, paralysed-loser skip,
SBKO_KnockedOut 0 path.

Checks: Caprica compile OK (build step 1); ESP round trip 13 files 0 differences; release check 46 files 0 problems;
save compatibility SAFE (one appended global, two new scripts, no new VMAD properties, nothing removed).
TTY_SBKO.pex decompile cross-check NOT VERIFIED (Champollion fails on it); the new call's name is in the pex string table.

Findings and answers:
- D1 manifests said 0.9.1-test8 (earlier: test5): set to 0.9.1. Fixed (author: fix everything).
- D2 EngageGraceSeconds comment on the KOWatchSeconds line; stray spaces in RetryUi trace: fixed.
- D3 no changelog-0.9.1; README / Nexus text did not mention SimpleBleedoutKO 2.3.0, Losers stay down, the Settings
  tab or TTY_KnockOutLosers: written (nexus/changelog-0.9.1.txt, README, nexus/description.bbcode).
- README tagline "Nobody dies." (open since 0.8): now the Nexus wording ("unless someone chooses a fight to the death...").
- D4 nexus/ was untracked: committed.
- S1 decline on SimpleBleedoutKO older than 2.3.0: PASSED by reading (2.0-2.2.2 ApiVersion = 1 -> "older than 2.3.0"
  skip; switch greyed). Not run in game (author's install has 2.3.0).
- S2 empty-state OnUpdate during Yielding/Asking/Ending: harmless by reading (no state OnUpdate there; the fight's
  RegisterForSingleUpdate replaces it on resume).
- F1 (SUSPECTED, new in test8) Paralysis > 0 skip fooled by a leftover value (MEASURED: Onmund Paralysis 1.0, no
  effect, after dying mid-SBKO-knock-out and console resurrect). Author: fix. Now also needs an active Paralysis-archetype
  effect (PO3_SKSEFunctions.HasMagicEffectWithArchetype; probed live: true for the player's Script/Cloak effects).
  RE-TEST 2026-12-20 (Crush, Hlandria): PASSED, "not handed over: the loser is paralysed".
- F2 (found in that re-test, MEASURED): the paralysed loser was left writhing on the floor (paralysis gone, Paralysis 0,
  not bleeding out) after SteadyUp forced IdleForceDefaultState at the end of Crush's pin (12:27:46, duel end 12:27:41).
  Released live with Paralysis 1 -> 0. Author: fix. SteadyUp now defers a paralysed NPC to the KO watch, which steadies
  them one look after the paralysis effect ends (TTY_Main.Paralysed). RE-TEST: another Crush-ended duel; the loser
  gets up on their own and the log says 'is paralysed: steadied once it wears off', then 'steadied after the duel'.
  RE-TEST 2026-12-20 14:32 (Crush, Hlandria): PASSED. Papyrus log: 'not handed over: the loser is paralysed',
  'is paralysed: steadied once it wears off' (14:32:39), 'steadied after the duel' (14:32:50). The 46 installed files
  match SHIPPED-MANIFEST.json byte for byte, so the re-test ran the release build.

Publish gate: every finding answered; author's go 2026-12-20 ("push TTY .9.1 to Github"). Shipped as v0.9.1.

Not in scope: Onmund's death 2026-12-19 was real (author resurrects NPCs with the console); no upstream reports.
