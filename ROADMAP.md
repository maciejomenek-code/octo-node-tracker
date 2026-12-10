# Roadmap

This roadmap is deliberately proof-of-concept-first. The largest risks are client-build compatibility and finding a hook that suppresses the native marker without affecting unrelated minimap blips.

## Phase 0 — Establish the target and audit existing APIs

**Exit criteria:** documented client/build identity, extension versions, and a tested decision on whether an addon/API-only implementation is possible.

- [ ] Record the exact OctoWoW client executable version, hash, architecture, and build.
- [ ] Record SuperWoW and Nampower versions and installation/loading method.
- [ ] Inspect available Lua APIs and extension-provided hooks relevant to minimap tracking, visible objects, game objects, and blip rendering.
- [ ] Review VanillaMinimapTracking as a technical reference; do not reuse its hard-coded offsets without validating them against OctoWoW.
- [ ] Determine how a native 32-bit module can be loaded in the user's Wine/Lutris setup.
- [ ] Document the chosen interception point and why it preserves the original Blizzard rendering path.
- [ ] Decide whether a new DLL is actually required.

## Phase 1 — Native marker identification and suppression proof of concept

**Exit criteria:** one known gathering node can be hidden while all other minimap markers remain native and unaffected.

- [ ] Build a minimal 32-bit test module only if Phase 0 proves it necessary.
- [ ] Identify the native code path responsible for Find Herbs / Find Minerals minimap markers.
- [ ] Identify one test node using stable object identity (prefer game-object entry ID; use names only as a diagnostic fallback).
- [ ] Suppress that node's native marker without drawing a replacement.
- [ ] Verify unrelated gathering nodes remain visible.
- [ ] Verify non-gathering minimap markers remain visible.
- [ ] Verify no packet or gameplay-action modifications occur.
- [ ] Test repeated zone changes, object despawns/respawns, tracking toggles, and client reloads.
- [ ] Test under Wine with SuperWoW and Nampower loaded.

## Phase 2 — Filter engine and node catalogue

**Exit criteria:** a data-driven filter can make per-node decisions for both professions.

- [ ] Define a stable node catalogue schema (entry ID, display name, profession, source/evidence, enabled default).
- [ ] Collect and verify OctoWoW gathering-node entry IDs.
- [ ] Identify herb and ore nodes independently.
- [ ] Include server-specific or custom nodes only after verification.
- [ ] Implement profession-level modes: All, Custom, Skill-ups only, None.
- [ ] Implement per-node overrides for Custom mode.
- [ ] Ensure unknown objects are never suppressed.
- [ ] Add diagnostics for recognized, allowed, and suppressed nodes.

## Phase 3 — Lua integration and persistence

**Exit criteria:** settings survive relog/restart and are applied consistently.

- [ ] Define a narrow Lua-to-native interface (or the supported extension API discovered in Phase 0).
- [ ] Expose filter mode and per-node enabled state to the native filter.
- [ ] Read current Herbalism and Mining skill from the client API.
- [ ] Persist settings in SavedVariables.
- [ ] Handle missing native component/API gracefully without breaking normal tracking.
- [ ] Define configuration defaults and migration/versioning behaviour.

## Phase 4 — Skill-ups-only mode

**Exit criteria:** the filter's decision matches observed OctoWoW skill-up eligibility across the tested node/skill matrix.

- [ ] Research OctoWoW server-side gathering skill-up rules or source, if available.
- [ ] Build an empirical test matrix for orange/yellow/green/grey and skill-up outcomes.
- [ ] Test boundary values for every supported node family.
- [ ] Implement the verified eligibility model.
- [ ] Document exceptions, server customizations, and unknown cases.
- [ ] Ensure the mode updates when profession skill changes.

## Phase 5 — Configuration UI

**Exit criteria:** users can configure both professions without editing files.

- [ ] Add independent Herbalism and Mining sections.
- [ ] Add All / Custom / Skill-ups only / None mode selection.
- [ ] Add a per-node show/hide list.
- [ ] Group nodes by profession and sensible categories.
- [ ] Show current profession skill and active mode.
- [ ] Make changes apply immediately where supported.
- [ ] Add reset-to-default controls.

## Phase 6 — Compatibility, packaging, and release

**Exit criteria:** reproducible build and installation instructions, with known limitations documented.

- [ ] Test with supported OctoWoW client build(s).
- [ ] Test with SuperWoW and Nampower individually and together.
- [ ] Test on Wine/Linux and document loader requirements.
- [ ] Confirm no regressions to tracking, minimap markers, or gameplay networking.
- [ ] Add build scripts and reproducible dependency/version documentation.
- [ ] Package addon and native component with clear installation/uninstallation steps.
- [ ] Document troubleshooting and diagnostic logging.
- [ ] Tag the first release only after the native suppression proof of concept and compatibility tests pass.

## Release gates

A release must not:

- hide non-gathering minimap markers;
- replace native Blizzard markers with custom-drawn markers;
- suppress unknown objects by default;
- depend on unverified offsets;
- claim skill-up accuracy without OctoWoW-specific validation;
- require packet manipulation or automated gameplay.


## Phase 0 research record

Preliminary public-source findings are tracked in [docs/PHASE_0_RESEARCH.md](docs/PHASE_0_RESEARCH.md). They establish a native minimap-hook precedent, but do not yet identify a safe gathering-marker suppression point in the OctoWoW executable. Target-machine inventory remains a blocking dependency.
