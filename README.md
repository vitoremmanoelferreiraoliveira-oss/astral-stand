# Astral Stand for Roblox Studio

This version is for an experience you own and runs as Roblox Studio scripts; it is not an Executor/loadstring script.

## Install

1. Copy `Studio/ServerScriptService/AstralStandServer.server.lua` into a **Script** under `ServerScriptService`.
2. Copy `Studio/StarterPlayer/StarterPlayerScripts/AstralStandClient.client.lua` into a **LocalScript** under `StarterPlayer > StarterPlayerScripts`.
3. Test with **Test > Start** and at least two players. The stand is created by the server, so everyone in that server sees it.

The attack is player-triggered with the on-screen button or **F**. The server checks the target, team, facing, range, and cooldown, then applies capped knockback. It does not auto-target players or apply fling. Tune `ATTACK_RANGE`, `ATTACK_COOLDOWN`, and `MAX_HORIZONTAL_SPEED` near the top of the server script for your own game's balance.
