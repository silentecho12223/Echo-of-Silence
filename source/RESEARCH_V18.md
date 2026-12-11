# Echoes of Silence v0.0.18 — design research and implementation notes

## Reference observations
The project remains original. No Super Metroid ROM, program code, copyrighted visual assets or sound samples were copied into the project. The existing Snes9x/libretro environment was used to observe the player's experience. The v0.0.16 motion trace and preceding research remain in this project.

This turn resumed the previously earned Power Bomb checkpoint and captured 320 emulated frames (still 120, right 90, jump 50, Start 60); 170599 stereo audio sample pairs were produced. The acquisition panel remained during attempted movement, and Start moved to a map interface. The initial controller dismissal attempt did not dismiss that particular panel; no claim of successfully playing a new segment. A second trace, including the earlier Kraid rise checkpoint, captured 408 frames and 217514 audio sample pairs. Kraid's room-scale silhouette, pose changes, incoming projectile and immediate health threat were visible; no new defeat asserted. Samples were counted, not listened to as a human would.

Research also reviewed the official manual's functional health/equipment/map roles, designer accounts of differentiated enemy behavior, environmental teaching and intentional nonlinear progression. General principles implemented independently:
- Acquisition is a meaningful pause, with a useful control hint and original art.
- Information hierarchy: stable health and field meters, status/readiness and local navigation; full inventory and objectives accessible only when paused.
- Information should precede danger: the conduit guardian introduces armor; a record foreshadows the pressure reservoir. Boss has a clearly timed warning, returned pulse opening, and sweeping floor hazard after half health.
- Reward changes traversal, not merely stats: Drift is used physically at the pressure vane, not simply as a key.
- A new ability can make familiar geography relevant: return to the Cistern, access a route previously observed but blocked; optional Vessel encourages vertical exploration.
- Environment changes after victory: the reservoir runs, the new route opens, the score resolves from tension to restrained hope.
- Boss framing should show its actual threat and silhouette, including in the cutscene.
- Theme through mechanics and environmental consequence: the Weighmaster's compulsion to preserve his own reserve caused the lower houses to suffer. Release enables life to return. The protagonist receives an ability and continues with a different perspective, not an explicit sermon.

## Limitations
The new art is original concept-to-production imagery assembled into sprites with chroma-key cleanup and procedural raster motion, not fully hand-animated studio art. Headless Godot tests execute geometry, action input, draw callbacks, panels, state and save/load but do not render GPU screenshots or allow human audition. The PNG preview is an offline composition of actual assets and positions. Human perception of motion, sound and world readability requires further playtesting. No claim that this reaches Super Metroid's level of craft yet.
