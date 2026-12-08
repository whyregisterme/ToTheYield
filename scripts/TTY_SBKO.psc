Scriptname TTY_SBKO Hidden
{Whether a duel's loser can be handed to SimpleBleedoutKO (Telord72612), and the hand-over itself. Names no
 SimpleBleedoutKO type, so it loads with or without that mod; TTY_SBKOBridge holds the calls themselves.

 A loser who went down and is still on the ground when the duel ends (any ending but a death) is handed to
 SBKO_API.TakeOver with the source "ToTheYield.duel": SBKO knocks them out and holds them, and they wake on
 SBKO's own timer or a real heal. To the Yield then leaves them on the ground instead of standing them up.
 The player is never handed over (SBKO refuses the player). When SBKO declines, or is missing or too old,
 To the Yield ends the duel as it always has.

 0.9.1-test1: SimpleBleedoutKO 2.2.2 accepts only its own choke sources, so this needs a SimpleBleedoutKO
 DLL that also accepts "ToTheYield.duel" (a local test build). The official one declines, and nothing changes.}

bool Function Present() Global
    ; GetPluginVersion is -1 when SimpleBleedoutKO.dll is not loaded.
    return SKSE.GetPluginVersion("SimpleBleedoutKO") > 0 && Game.GetModByName("SimpleBleedoutKO_001.esp") != 255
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
    elseif !Present()
        why = "SimpleBleedoutKO is not loaded"
    elseif TTY_SBKOBridge.ApiVersion() < 1
        why = "SimpleBleedoutKO has no SBKO_API"
    endif
    if why != ""
        if akLoser
            Debug.Trace("[TTY] SimpleBleedoutKO: " + akLoser.GetDisplayName() + " not handed over: " + why)
        endif
        return false
    endif
    bool taken = TTY_SBKOBridge.TakeOver(akLoser, akWinner)
    Debug.Trace("[TTY] SimpleBleedoutKO take-over of " + akLoser.GetDisplayName() + " (" + asHow + "): " + taken)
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
