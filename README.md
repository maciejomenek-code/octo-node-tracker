# Octo Node Tracker

A client-side minimap filter for gathering-node markers in **OctoWoW** (WoW 1.12.1).

Octo Node Tracker is intended to let players control which native **Find Herbs** and **Find Minerals** minimap markers are displayed, without replacing Blizzard's marker rendering or changing gameplay/network behaviour.

> **Development status:** Planning / research. No working client hook or filtering implementation exists yet.

## Goals

- Filter gathering-node minimap markers only.
- Preserve original Blizzard marker rendering for nodes that remain enabled.
- Completely suppress markers for filtered nodes; do not draw replacement markers.
- Provide independent Herbalism and Mining settings.
- Support All, Custom, Skill-ups only, and None filtering modes.
- Offer per-node show/hide controls in the addon configuration.
- Keep filtering local to the client: no packet modification, additional server requests, or automated gathering.

## Non-goals

- Replacing the minimap or its marker artwork.
- Filtering world-map icons, tracking spells, or unrelated minimap markers.
- Automating movement, targeting, interaction, or gathering.
- Modifying OctoWoW server behaviour or network protocol.
- Assuming vanilla gathering thresholds or node IDs are correct for OctoWoW without verification.

## Planned architecture

The current working hypothesis is a small **32-bit client-side native component** plus a Lua addon:

- **Native component (DLL):** identify native gathering-node markers at the appropriate client rendering stage and suppress only markers rejected by the filter.
- **Lua addon:** configuration UI, SavedVariables, profession-skill reading, node catalogue, filter modes, and communication of filter state to the native component.

This architecture is provisional. Before committing to a DLL, the project must audit the APIs exposed by the exact OctoWoW client build and installed extensions (especially SuperWoW and Nampower). If an existing supported API can selectively suppress native markers, prefer that over a new injected component.

The native component must not alter packets or gameplay actions. Its only intended effect is local minimap presentation.

## Compatibility targets

- OctoWoW client based on the 1.12.1 client.
- 32-bit client process.
- SuperWoW and Nampower coexistence.
- Wine on Linux (the primary development/test environment).

Compatibility must be demonstrated against the actual OctoWoW executable. Offsets and hooks from other Vanilla clients are references, not proof of compatibility.

## Filtering behaviour

Each profession has its own mode and node overrides:

| Mode | Behaviour |
|---|---|
| All | Show every recognized node for that profession. |
| Custom | Show only individually enabled nodes. |
| Skill-ups only | Show nodes currently eligible to grant a profession skill-up, according to verified OctoWoW rules. |
| None | Hide all recognized nodes for that profession. |

The initial implementation should validate the native suppression mechanism with one known node before implementing the full catalogue or skill-up calculations.

### Skill-up rules

Do not hard-code assumed orange/yellow/green/grey thresholds until verified. The project needs an OctoWoW-specific test matrix covering profession skill, node type, and whether gathering actually awards a skill point. Unknown cases should fail safely and be documented.

## Development

See [ROADMAP.md](ROADMAP.md) for phases, [TODO.md](TODO.md) for actionable work, and [docs/PHASE_0_RESEARCH.md](docs/PHASE_0_RESEARCH.md) for the preliminary client-extension and native-hook review.

The first milestone is a proof of concept that can reliably identify and suppress one known native gathering marker while leaving every unrelated minimap marker unchanged.


### Phase 0 environment inventory

On the Linux machine that runs OctoWoW, run the read-only diagnostic:

```bash
curl -fsSLo /tmp/octo-node-tracker-diagnose.sh https://raw.githubusercontent.com/maciejomenek-code/octo-node-tracker/main/tools/diagnose_environment.sh
bash /tmp/octo-node-tracker-diagnose.sh
```

The script checks likely client executables, extension module filenames, addon directories, and Wine/Lutris availability. It reports file metadata and SHA-256 hashes; it does not modify the game installation or print Lutris configuration contents. If OctoWoW is installed elsewhere, set `OCTOWOW_DIR` and/or `WINEPREFIX` before running it.

Paste the output into the project discussion so the compatibility audit can use the exact installed build.
