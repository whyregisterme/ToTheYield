Scriptname TTY_SBKOBridge Hidden
{Every SimpleBleedoutKO call To the Yield makes, and nothing else: SimpleBleedoutKO's public API (SBKO_API,
 ApiVersion 2, SimpleBleedoutKO 2.3.0+). Without SimpleBleedoutKO this script cannot load, so nothing may call
 it before TTY_SBKO.Present() says it is there, and it is only ever called statically. Compiled against a copy
 of SimpleBleedoutKO 2.3.0's SBKO_API.psc in imports/; never shipped here (SimpleBleedoutKO installs its own).}

int Function ApiVersion() Global
    return SBKO_API.ApiVersion()
EndFunction

; A beaten loser: a hit knock-out ("combat"), no mark of its own (no choke bruise), SBKO's own wake timer.
; SkyrimNet: no knock-out line from SimpleBleedoutKO (To the Yield narrates it, TTY_SBKO.Told); the wake line
; follows SimpleBleedoutKO's own settings (-1). True = accepted; SBKO_KnockedOut confirms (TTY_Main.OnSBKOKnockedOut).
bool Function KnockOut(Actor akLoser, Actor akWinner) Global
    return SBKO_API.KnockOut(akLoser, akWinner, "ToTheYield.duel", "combat", 0.0, false, 0, -1)
EndFunction

bool Function Holds(Actor akNpc) Global
    return SBKO_API.Holds(akNpc)
EndFunction
