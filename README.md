# Roblox Client Loading Screens

Four independent Roblox LocalScripts:

- `Christmas.lua`
- `BubbleTap.lua`
- `Basic.lua`
- `Snake.lua`

Each script creates a fullscreen client-side loading interface. The status text rotates every 2.5 seconds and refers to client LocalScript setup steps (Roblox services, PlayerGui, ScreenGui creation, and initialization), not bubble/snow effects or fake external injection.

## Install
Put exactly one chosen LocalScript in `ReplicatedFirst`. Each screen runs for 32 seconds measured from that script's start. The Snake version supports keyboard controls and touch swipes.

Note: Roblox LocalScripts run in the Roblox client. They do not inject arbitrary scripts into the game or act as an executor.
