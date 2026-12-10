# Phase 0 research notes

**Status:** Preliminary source review; target-machine inventory and runtime validation are still pending.

## Findings

### 1. SuperWoW does not currently provide a documented gathering-marker filter API

The public SuperWoW project describes itself as a 1.12.1 client mod that expands the Lua API. Its README says it injects a DLL, modifies process memory, and uses code caves/function detours. It also explicitly makes no compatibility guarantee for a server's custom client.

- Project: https://github.com/balakethelock/SuperWoW
- README: https://github.com/balakethelock/SuperWoW#readme

The public README does not document a Lua function or event for selectively suppressing native Find Herbs / Find Minerals minimap markers. This is not proof that no such capability exists in a particular build; the installed build and its companion APIs still need inspection.

### 2. Nampower is not a likely marker-filter API

The public Nampower project targets the 1.12.1.5875 client and describes a spell-cast efficiency modification. Its documented loader supports loading a DLL into the client. The documented purpose is unrelated to minimap rendering.

- Project: https://github.com/namreeb/nampower
- README: https://github.com/namreeb/nampower#readme

Do not treat Nampower's presence as evidence that a suitable rendering hook is available.

### 3. A relevant native minimap-hook precedent exists

\`brues-code/VanillaMinimapTracking\` is a C++ DLL for the 1.12.1 client. Its README documents hooks around visible-object enumeration and minimap blip rendering, plus a Lua API and companion addon.

- Project: https://github.com/brues-code/VanillaMinimapTracking
- Source: https://github.com/brues-code/VanillaMinimapTracking/tree/master/src
- Relevant implementation: \`src/Blips.cpp\`, \`src/Game.h\`, and \`src/Offsets.h\`

The inspected implementation hooks \`ClntObjMgrEnumVisibleObjects\`, \`ObjectEnumProc\`, and \`RenderObjectBlips\`. Its render hook calls the original renderer and then draws its own tracked blips. This demonstrates that a native minimap integration point exists in at least one 1.12.1 client build.

**Important limitation:** this project primarily adds custom blips. It does not establish that its hooks suppress Blizzard's native gathering dots. Its object-enumeration callback conditionally skips its own original callback, but that is not proof of safe suppression in the native Find Herbs / Find Minerals tracking path. Its hard-coded addresses must not be copied into this project.

### 4. Preliminary architecture decision

Keep the architecture undecided until the exact OctoWoW executable and installed extension versions are inventoried.

- If the installed client exposes a supported selective suppression API, use it.
- Otherwise, investigate a native 32-bit hook at the actual native gathering-marker path.
- Do not implement replacement markers.
- Do not suppress objects at a broad enumeration layer unless tests prove that unrelated native minimap markers and object behaviour remain unchanged.
- Unknown node types must remain visible.

## Open questions

1. What exact executable build does this OctoWoW installation run?
2. Which loader starts the process, and how are SuperWoW/Nampower loaded under Wine?
3. Which SuperWoW/Nampower versions are installed?
4. Does the installed SuperWoW build expose additional Lua APIs beyond the public README?
5. Which client function updates or renders native gathering-node dots, and can it be filtered by object entry ID without affecting other tracked objects?
6. Do the candidate hooks in VanillaMinimapTracking match the target executable's code layout?

## Next actions

1. Run \`tools/diagnose_environment.sh\` on the OctoWoW machine.
2. Inspect the reported executable and extension hashes/build metadata.
3. Inspect the actual installed Lua API surface and loader configuration.
4. Only then identify the target function and build a one-node suppression proof of concept.
