Scriptname TTY_SBKOBridge Hidden
{Every SimpleBleedoutKO call To the Yield makes, and nothing else: SimpleBleedoutKO's public API (SBKO_API,
 ApiVersion 1, SimpleBleedoutKO 2.2.x). Without SimpleBleedoutKO this script cannot load, so nothing may call
 it before TTY_SBKO.Present() says it is there, and it is only ever called statically. Compiled against
 SimpleBleedoutKO's own SBKO_API.psc, which it installs; never shipped here.}

int Function ApiVersion() Global
    return SBKO_API.ApiVersion()
EndFunction

; afChokeSeconds is 0: no choke, so SimpleBleedoutKO leaves no neck mark.
bool Function TakeOver(Actor akLoser, Actor akWinner) Global
    return SBKO_API.TakeOver(akLoser, akWinner, "ToTheYield.duel", 0.0)
EndFunction

bool Function Holds(Actor akNpc) Global
    return SBKO_API.Holds(akNpc)
EndFunction
