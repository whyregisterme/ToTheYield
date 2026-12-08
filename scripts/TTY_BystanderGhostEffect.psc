Scriptname TTY_BystanderGhostEffect extends ActiveMagicEffect
{TTY_BystanderGhostAbility's effect: a bystander near the player turns ghost while a duel is fought, so
 a stray blow passes through them instead of hurting them (or counting as assault). The engine turns it
 on and off from the ability's conditions (TTY_BystanderGuard is 1, within 600 units of the player,
 not in TTY_DuelistFaction, not the player); this only flips the flag.
 Same technique as "Brawling - No Hitting Bystanders", which does it for vanilla brawls.

 0.9.0: Papyrus runs these two events late and can run them out of order. Seen live 2026-12-07: J'zargo,
 a bystander in one duel and the opponent in the next, was left a ghost with no duel running, so the
 player could not hit him. So the start checks again that a duel is on and that the actor is no duelist
 before it ghosts anyone, and everyone it ghosts goes on the StorageUtil list TTY_Ghosted, which
 TTY_Main and TTY_NpcDuel sweep when a duel starts and ends (TTY_Main.SweepGhosts).}

Keyword Property WasGhost Auto
{TTY_WasGhost: marks a bystander who was a ghost already, so we leave them one afterwards.}

Event OnEffectStart(Actor akTarget, Actor akCaster)
    if !akTarget
        return
    endif
    if akTarget.IsGhost()
        ; Ghosted by us already (a list member: a late or doubled start) is not "a ghost already".
        if StorageUtil.FormListFind(None, "TTY_Ghosted", akTarget) < 0
            PO3_SKSEFunctions.AddKeywordToRef(akTarget, WasGhost)
        endif
        return
    endif
    ; The engine's conditions held when it applied the effect; by the time this runs they may not.
    GlobalVariable guard = Game.GetFormFromFile(0x807, "ToTheYield.esp") as GlobalVariable
    Faction duelists = Game.GetFormFromFile(0x808, "ToTheYield.esp") as Faction
    if !guard || guard.GetValue() < 1.0 || (duelists && akTarget.IsInFaction(duelists))
        return
    endif
    StorageUtil.FormListAdd(None, "TTY_Ghosted", akTarget, false)
    akTarget.SetGhost(true)
EndEvent

Event OnEffectFinish(Actor akTarget, Actor akCaster)
    if !akTarget
        return
    endif
    if akTarget.HasKeyword(WasGhost)
        PO3_SKSEFunctions.RemoveKeywordFromRef(akTarget, WasGhost)
    else
        ; As before 0.9.0: whoever was not a ghost already is made solid again.
        StorageUtil.FormListRemove(None, "TTY_Ghosted", akTarget, true)
        akTarget.SetGhost(false)
    endif
EndEvent
