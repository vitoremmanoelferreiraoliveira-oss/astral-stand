# Astral Stand Requiem for Roblox Studio

This version is for an experience you own and runs as Roblox Studio scripts; it is not an Executor/loadstring script.

## Install

1. Copy `Studio/ServerScriptService/AstralStandServer.server.lua` into a **Script** under `ServerScriptService`.
2. Copy `Studio/ServerScriptService/RequiemAppearance.server.lua` into another **Script** under `ServerScriptService`.
3. Copy `Studio/StarterPlayer/StarterPlayerScripts/AstralStandClient.client.lua` into a **LocalScript** under `StarterPlayer > StarterPlayerScripts`.
4. Test with **Test > Start** and at least two players. The server creates and animates the stand, so everyone in that server sees it floating beside its owner.

The Requiem appearance adds articulated glowing wings, a rotating halo, a brighter core, and a gentle float animation. The attack remains player-triggered with the on-screen button or **F**. Server-side checks enforce team, facing, range, and cooldown, with capped knockback rather than fling. Tune `ATTACK_RANGE`, `ATTACK_COOLDOWN`, and `MAX_HORIZONTAL_SPEED` in the main server script for your game's balance.
