# TODO

Actionable task list. Keep this file synchronized with [ROADMAP.md](ROADMAP.md); move completed items to the relevant phase notes or mark them complete here.

## P0 — Blocking research

- [x] Review public SuperWoW/Nampower documentation and a native minimap-hook precedent; record findings in `docs/PHASE_0_RESEARCH.md`.

- [x] Add a read-only environment inventory script (`tools/diagnose_environment.sh`).
- [ ] Run the inventory on the target machine and capture OctoWoW client executable version, SHA-256, architecture, and file metadata.
- [ ] Record SuperWoW and Nampower versions and how each is loaded.
- [ ] Audit the Lua API and extension hooks for selective native minimap-marker suppression.
- [ ] Inspect the exact native Find Herbs / Find Minerals marker path in the target client.
- [ ] Determine a supported 32-bit module-loading method under the current Wine/Lutris setup.
- [ ] Decide: addon/extension API only, or new native DLL.

## P1 — Proof of concept

- [ ] Create a minimal build environment for the selected implementation.
- [ ] Identify one Copper Vein marker (or another reliably reproducible gathering node).
- [ ] Demonstrate suppression of that native marker.
- [ ] Demonstrate that a second gathering-node type remains visible.
- [ ] Demonstrate that unrelated minimap markers remain visible.
- [ ] Verify no replacement marker is rendered.
- [ ] Verify no network packets or gameplay actions are changed.
- [ ] Test zone transitions and object respawn/despawn.

## P2 — Data and filtering

- [ ] Define node catalogue format and provenance fields.
- [ ] Collect OctoWoW-specific herb entry IDs.
- [ ] Collect OctoWoW-specific ore entry IDs.
- [ ] Add unknown-node-safe matching.
- [ ] Implement profession-specific All / Custom / Skill-ups only / None modes.
- [ ] Implement per-node visibility overrides.

## P3 — Addon integration

- [ ] Define native/API interface.
- [ ] Read Herbalism and Mining skill values.
- [ ] Persist settings with SavedVariables.
- [ ] Handle missing native support gracefully.
- [ ] Implement configuration UI and per-node controls.

## P4 — Skill-up validation

- [ ] Obtain or inspect OctoWoW gathering skill-up rules.
- [ ] Build a node-versus-profession-skill test matrix.
- [ ] Record observed skill-up eligibility at boundary values.
- [ ] Implement only verified thresholds/rules.
- [ ] Test updates after skill increases.

## P5 — Release

- [ ] Add build and packaging scripts.
- [ ] Add installation and removal instructions.
- [ ] Document supported client/extensions and Wine setup.
- [ ] Add troubleshooting and diagnostics.
- [ ] Run regression matrix and tag release.
