Scriptname TTY_SBKO Hidden
{Whether a duel's loser can be handed to SimpleBleedoutKO (Telord72612), and the hand-over itself. Names no
 SimpleBleedoutKO type, so it loads with or without that mod; TTY_SBKOBridge holds the calls themselves.

 A loser who went down and is still on the ground when the duel ends (any ending but a death) is handed to
 SBKO_API.KnockOut (SimpleBleedoutKO 2.3.0+, ApiVersion 2) as a hit knock-out, source "ToTheYield.duel": SBKO
 knocks them out and holds them, and they wake on SBKO's own timer or a real heal. To the Yield then leaves them
 on the ground instead of standing them up. The player is never handed over (SBKO refuses the player). When
 SBKO declines at once, or is missing or older than 2.3.0, To the Yield ends the duel as it always has; when it
 accepts but the knock-out then does not land, TTY_Main.OnSBKOKnockedOut gets them up.}

bool Function Present() Global
    ; GetPluginVersion is -1 when SimpleBleedoutKO.dll is not loaded. SimpleBleedoutKO_001.esp is a light plugin,
    ; which Game.GetModByName does not see: look for one of its records (0x803, a faction) instead, as its guide says.
    return SKSE.GetPluginVersion("SimpleBleedoutKO") > 0 && Game.GetFormFromFile(0x803, "SimpleBleedoutKO_001.esp") != None
EndFunction

; True = SimpleBleedoutKO holds akLoser knocked out from now on: do not stand them up.
; abWentDown: whether the loser was on the ground when the duel was decided, read BEFORE any cleanup. test1 read
; it here instead, after SeverActions' Duel_End, which had already put a companion back (seen live 2026-12-08:
; Vyctorelle beaten, never handed over). Every skip is traced, with its reason.
bool Function KnockOut(Actor akLoser, Actor akWinner, string asHow, bool abWentDown) Global
    string why = ""
    if !akLoser
        why = "no loser"
    elseif akLoser == Game.GetPlayer()
        why = "the loser is the player"
    elseif asHow == "killed" || akLoser.IsDead()
        why = "the loser is dead"
    elseif !abWentDown
        why = "the loser did not go down (" + asHow + ")"
    elseif akLoser.GetActorValuePercentage("Health") > 0.25          ; still hurt = a quarter of their Health or less
        ; test8: back on their feet in all but name (the yield card can take a while, and essential NPCs and regen
        ; abilities refill Health): a knock-out now is SBKO's HIT knock-out of someone UPRIGHT, which froze Vyctorelle
        ; standing (2026-12-11). They get up as in 0.9.0.
        why = "the loser has recovered (" + ((akLoser.GetActorValuePercentage("Health") * 100.0) as int) + "% Health)"
    elseif akLoser.GetActorValue("Paralysis") > 0.0 && PO3_SKSEFunctions.HasMagicEffectWithArchetype(akLoser, "Paralysis")
        ; test8: a paralysis ending (Crush's 5 s pin) clears SBKO's own Paralysis at once ("CLEARED externally").
        ; 0.9.1: only while a paralysis EFFECT is on them. The value alone can be left over: an NPC who died in the
        ; middle of a knock-out and was resurrected kept Paralysis 1 with nothing on them (Onmund, 2026-12-19), and
        ; every later hand-over of theirs was skipped.
        why = "the loser is paralysed (a spell such as Crush)"
    elseif !Enabled()
        why = "turned off in the hub's Settings (TTY_KnockOutLosers 0)"
    elseif !Present()
        why = "SimpleBleedoutKO is not loaded"
    elseif TTY_SBKOBridge.ApiVersion() < 2
        why = "SimpleBleedoutKO is older than 2.3.0 (no SBKO_API.KnockOut)"
    endif
    if why != ""
        if akLoser
            Debug.Trace("[TTY] SimpleBleedoutKO: " + akLoser.GetDisplayName() + " not handed over: " + why)
        endif
        return false
    endif
    bool taken = TTY_SBKOBridge.KnockOut(akLoser, akWinner)
    Debug.Trace("[TTY] SimpleBleedoutKO knock-out of " + akLoser.GetDisplayName() + " (" + asHow + ") accepted: " + taken)
    if !taken && TTY_SBKOBridge.Holds(akLoser)
        ; test8: SBKO's own bleedout rule took them first (they left the brawl faction a moment ago: Raddsgar,
        ; 2026-12-11, "already knocked out by SBKO"). They are down and held all the same: count it.
        taken = true
        Debug.Trace("[TTY] SimpleBleedoutKO already holds " + akLoser.GetDisplayName() + " (its own knock-out): counted as knocked out")
    endif
    if taken
        ; test3: watched until SimpleBleedoutKO lets them go, then steadied (TTY_Main.WatchKnockedOut).
        StorageUtil.FormListAdd(None, "TTY_KOWatch", akLoser, false)
        int h = ModEvent.Create("TTY_KOWatch")
        if h
            ModEvent.Send(h)
        endif
    endif
    return taken
EndFunction

; test7: the hub's "Losers stay down" switch, global TTY_KnockOutLosers (ToTheYield.esp 0x814, default 1; console:
; set TTY_KnockOutLosers to 0). Off: every duel ends as in 0.9.0, the loser helped up.
bool Function Enabled() Global
    GlobalVariable g = Game.GetFormFromFile(0x814, "ToTheYield.esp") as GlobalVariable
    return !g || g.GetValue() > 0
EndFunction

Function SetEnabled(bool abOn) Global
    GlobalVariable g = Game.GetFormFromFile(0x814, "ToTheYield.esp") as GlobalVariable
    if g
        g.SetValue(abOn as int)
    endif
    Debug.Trace("[TTY] SimpleBleedoutKO knock-outs for duel losers: " + abOn)
EndFunction

; Whether the switch can do anything: SimpleBleedoutKO 2.3.0+ is loaded (the hub greys it out otherwise).
bool Function Available() Global
    return Present() && TTY_SBKOBridge.ApiVersion() >= 2
EndFunction

; Whether SimpleBleedoutKO still holds akNpc. False when SimpleBleedoutKO is gone.
bool Function Holds(Actor akNpc) Global
    return Present() && TTY_SBKOBridge.Holds(akNpc)
EndFunction

; The narration for a loser SimpleBleedoutKO took: they stay down.
string Function Told(Actor akWinner, Actor akLoser) Global
    string w = "the winner"
    if akWinner
        w = akWinner.GetDisplayName()
    endif
    return "*" + akLoser.GetDisplayName() + " goes down and stays down, knocked out cold. " + w + " has won the duel.*"
EndFunction
