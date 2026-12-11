Scriptname SBKO_API Native Hidden
{SimpleBleedoutKO's public API (ApiVersion 2). Another mod can knock an NPC out through SimpleBleedoutKO (SBKO), wake her, ask how she
 is down, and listen to SBKO's two events. The natives live in SimpleBleedoutKO.dll (plugin name SimpleBleedoutKO). Call them only with
 SimpleBleedoutKO_001.esp loaded, through your own gate script (so your scripts still load without SBKO). An older SBKO DLL leaves the
 new ones unbound: one Papyrus error line and False / "" back - check ApiVersion() >= 2 first.

 KnockOut   -> True  = accepted: SBKO knocks her out on the next frame. The SBKO_KnockedOut event below confirms it (numArg 1) or
                       says it did not happen (numArg 0, with the reason).
               False = refused at once (SBKO not ready, no / dead / unloaded target, the player, not an NPC, a child or a rider,
                       already knocked out, another mod has her, an unknown type, or "dead" on an essential / protected NPC) - the
                       same SBKO_KnockedOut event (numArg 0) carries the reason.
 WakeUp     -> True  = she is SBKO's: she wakes at the first settled moment (at once, or at SBKO's next check if her knock-out is
                       still landing) - SBKO_WokeUp follows, reason "api". False = SBKO does not hold her.
 GetKOType  -> how SBKO holds her now: "bleedout" / "combat" / "choke" / "sleep", or "" (not knocked out by SBKO).
 Holds      -> SBKO holds her knocked out right now (or is about to).

 EVENTS - for EVERY knock-out SBKO makes (its own and yours). Register with RegisterForModEvent; the sender is the NPC:
   Event OnSbkoKnockedOut(String asEventName, String asArg, Float afNum, Form akSender)   ; "SBKO_KnockedOut"
     asArg = "<kind>|<source>" (+ "|<reason>" when afNum is 0)  -  afNum 1 = she is knocked out (or killed: kind dead / dead_all),
     0 = it did not happen. <source> = the asSource you passed ("SimpleBleedoutKO" for SBKO's own knock-outs).
   Event OnSbkoWokeUp(String asEventName, String asArg, Float afNum, Form akSender)        ; "SBKO_WokeUp"
     asArg = "<reason>|<source>"  -  afNum 1 = she is awake and free (reason heal / timer / woken / api / load),
     0 = SBKO lost her (reason died / taken = another mod took her / gone = the game deleted her).
     An NPC who is not in memory at that moment (load / gone) comes with no sender.
 Filter on <source> to react only to your own knock-outs. With narration off, push your own SkyrimNet lines from these events.
 If SBKO later takes back an NPC another mod let go of, that is SBKO's own knock-out (source "SimpleBleedoutKO").}

Int Function ApiVersion() Global Native
	; 1 = TakeOver / Holds / ChokeReleased; 2 = + KnockOut / WakeUp / GetKOType and the two events

Bool Function KnockOut(Actor akTarget, Actor akAggressor, String asSource, String asType, Float afDurationHours, Bool abMarks, Int aiNarrateKO, Int aiNarrateWake) Global Native
	; akAggressor: who did it (None = nobody); SkyrimNet's knock-out line names them; the killer for "dead" / "dead_all".
	; asSource: your mod's name - it comes back in both events.
	; asType: "bleedout" (SBKO's ordinary knock-out), "combat" (a hit knock-out: held at her Health), "choke" (choked unconscious:
	;   SkyrimNet says so, a neck bruise), "sleep" (a deep magical sleep: a hit or talking to her wakes her), "dead" (kills an
	;   ordinary NPC; refused for an essential / protected one), "dead_all" (kills essential / protected too - a quest that keeps
	;   her alive still wins: then afNum 0, "she survived").
	; afDurationHours: game hours until SBKO's timer wakes her; 0 or less = SBKO's own 6-12 h roll. A heal still wakes her.
	; abMarks: False = this knock-out leaves no mark of its own (today: the choke's neck bruise).
	; aiNarrateKO / aiNarrateWake: how SkyrimNet is told she went down / woke up: 0 off, 1 out loud (nearby NPCs react),
	;   2 quiet (they know and remember it, no dialogue), -1 = SBKO's own settings (no line at the knock-out; the wake by the ini).
	;   SBKO's onlooker context (NPCs nearby see her lying there) stays on either way.

Bool Function WakeUp(Actor akTarget, String asSource) Global Native

String Function GetKOType(Actor akTarget) Global Native

Bool Function TakeOver(Actor akTarget, Actor akAggressor, String asSource, Float afChokeSeconds) Global Native
	; ApiVersion 1 (VRTouchEvents' choke): asSource "VRTouchEvents.choke", afChokeSeconds = how long the choke was held at the passout.

Bool Function Holds(Actor akTarget) Global Native

Function ChokeReleased(Actor akVictim, Float afSecondsHeld) Global Native
	; ApiVersion 1: once, when the player lets go of the choke - the total seconds held (SBKO's neck mark).
