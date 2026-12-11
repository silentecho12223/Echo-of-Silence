# Echoes of Silence — 0.0.18: The Measure of Mercy

An interconnected playable chapter prototype with seven chart regions, two major encounters, optional upgrades, and persistent exploration. This is not yet a completed commercial game. The approved Sentinel, armor/cape/cannon/shield and outdoor music/panorama are retained.

## Open
Extract the ZIP, open Godot 4, Import, select Echoes_Sentinel_Lab_v018/project.godot, then press F5. Tested with Godot 4.7.2 Linux headless. No extra plugins required. Older v0.0.17 anchors use the same app storage and are compatible; previous project files are unchanged.

## Changes in 0.0.18 — The Measure of Mercy
- Sprite panels for integrity, shield charge, equipped abilities, damage trail, low-integrity warning, explored cells, zone name and boss HP. Pause opens the full suit and expedition status screen.
- Portrait dialogue with word wrapping before reveal, punctuation pauses and quiet original text Foley. Enter/Start reveals first, then advances. Major acquisitions show a dedicated modal with usage controls; E/Y or Enter/Start dismisses it. Recovered records reveal progressively.
- Pressure Conduit: two guardians, one with an armored recovery window; visible magnetized salvage; an optional vertical sealed Vessel chamber (+20 permanent integrity, maximum 140). Charge breaks the seal; ordinary fire does not.
- Weighhouse: a second original story encounter with 18 HP, three primary attack states plus phase-two sweeping floor shockwave, reflective vulnerability windows, a 32-frame procedural pixel sprite bank, and a camera framing both characters. The Weighmaster embodies hoarding and fear of scarcity without direct religious symbolism. Shield the pulse to open an aperture, fire or charge while exposed, jump the floor wave.
- Drift earned after the encounter (V / R3, airborne; consumes 12 field energy, recharges on landing). Use it at the pressure vane to unlock a shortcut back to the Cistern.
- The Lower Houses becomes accessible from the Cistern after the reservoir is restored. Explore a quiet settlement, recover a fifth record, reach the distant signal and record the far anchor.
- New original regional backgrounds and foreground terrain, 32-second combat score, 40-second restored-reservoir score and quiet dialogue Foley; measured no clipping and loop samples matched. Approved surface music and panorama are byte-identical.
- New and old anchors preserve the game state. The entire route and UI behavior were tested with Godot headless. See source/RESEARCH_V18.md and source/TEST_RESULTS_V18.txt. Visual preview is an offline composition; actual GPU visuals and listening remain to be assessed on Windows.

## Changes in 0.0.17 — The Depths Below
- An actual connected room graph below the Custodian: Cistern, Hydraulic Gallery, Memory Archive. Vertical traversal, a locked upper passage, two upgrades, an optional alcove and an unlockable service shortcut. Three new original backgrounds with native pixel-art props and articulated glider enemy art.
- Impulse permits an additional midair jump in all environments. The Memory Core increases integrity by 20 and adds a charged cannon (Q / LB, hold at least 0.55 sec, then release; uses 18 shield charge). Charged fire deals extra damage and fractures a sealed optional alcove. Lattice reduces reflection cost. The shore instrument still improves shield duration.
- Three hovering enemies with drift, warning, fan-shaped attack and recovery; three timed pressure jets. The old shore relay now falls silent after a reflected attack, providing a tutorial through gameplay.
- E / Y interacts with doors, anchor stations and optional records. Tab / Select opens a chart that reveals only discovered rooms, routes and visited patches. Pause freezes gameplay. Explicit anchor save writes persistent JSON with upgrades, defeated encounters, discoveries and checkpoint; death restores the anchor. On title Enter / Start continues if saved; N / LB begins a new run without deleting an existing save until a new anchor is used.
- A new quiet 48-second atmospheric loop below the nave, original charge and anchor Foley, outdoor score and panorama unchanged. See source/RESEARCH_V17.md and source/TEST_RESULTS_V17.txt. Delta is architectural/gameplay, not solely art polish.

## Changes in 0.0.16 — The Weight of the Journey
- Fully replaced the prior warped running intermediates with an articulated raster gait based on the approved Sentinel armor. 32 distinct samples each for walk, run, walk-fire and run-fire; distance-driven stride, separate support/swing phases, arm/cape sway, phase-coherent switching at footfall. Four banks total 128 samples. Feet are analytically anchored during stance, with visual surface correction; the cannon remains raised while firing.
- Better acceleration, braking and air steering; low-speed analog walk; moving landing flows into gait instead of forcing a stiff standing frame. Camera motion sampled at native drawing density rather than full logical pixels. Controller Start advances dialogue rather than pausing it.
- New optional shore instrument on a jump ledge: Resonance from the Custodian opens it when the shield is held nearby, reducing shield drain from 14 to 10 units per second. The player may leave without it; discovery is encouraged, not forced. Progress is retained at the chapter checkpoint after the Custodian yields.
- Weather, rain, thunder volume and stone/wet footstep sound adapt reversibly when crossing the shelter threshold. The approved panorama and score are unchanged. New original wet-stone footsteps and charging Foley; fixed repeated shield SFX, added prioritized voice allocation for overlapping combat audio.
- Direct emulator motion trace, developer interviews and technical research are in source/RESEARCH_V16.md. Source/TEST_RESULTS_V16.txt and motion_trace_v16.csv.txt document headless tests. No external game's code, art, samples or ROM are included. Real hardware visual/audio feedback remains needed.

## Changes in 0.0.15 — The First Conviction
- 32 distinct running and sustained firing samples per cycle, derived from eight approved keyframes each; single-source nearest-neighbor intermediate motion avoids blended duplicate limbs. Distance-driven gait and footfall timing, gentler acceleration, no high-speed start/stop pose interruption.
- Twenty original dialogue lines across the Custodian encounter, cinematic framing, typed text, music ducking, and Enter/Start to advance. The Sentinel questions whether he survived; the Custodian challenges his self-reliance without explicitly religious imagery.
- The Custodian's shell blocks direct shots. Face and reflect three pulses to earn passage. He yields, speaks, grants Resonance and withdraws alive for future encounters.
- Original score and panoramic art retained. No borrowed game assets or source code. Animation intermediates remain estimates, not individually hand-drawn frames.
- See source/RESEARCH_V15.md and source/TEST_RESULTS_V15.txt for observations and verification.

## Changes in 0.0.14 — The Silent Nave
- New start screen with original storm artwork, animated rain and title, Enter/Start to begin. Opening and location-triggered dialogue; no explicit religious symbols.
- World extended from 2880 to 4480 logical units. Original shoreline panorama and score are byte-identical. The new 2172x724 cathedral panorama crossfades in on approach. Rain and score mix adapt indoors. Four additional ledges, optional suit-restoring sanctuary cell, automatic checkpoint upon entering the nave.
- First boss: the Custodian, eight original pixel-art poses. Armored guard, warning, projectile volley, exposed-core window, higher projectile count below half health. Reflect attacks with shield or wait to fire at the exposed core. Twelve HP. Defeat grants Resonance (faster reflected pulse) and opens passage. Original 32-second boss arrangement crossfades in and out; sanctuary music remains unchanged.
- Run and sustained run-fire now use paired eight-pose source atlases, common sizing within each cycle and helmet-centered alignment. Sixteen runtime slots per cycle use each keyframe twice instead of distorted optical-flow intermediates. Slower distance-driven cadence, milder recoil, directional aerial fire selected by ascent/apex/descent rather than every shot forcing an apex pose. Not a fully hand-animated final run cycle.
- Invisible collision surface retained; art-only irregular top mesh and overlapping alpha-cutout ledge rubble replace straight collision outlines and rectangular platform slices. Some natural masonry edges remain; visual QA on a real display is still needed.
- Original 0.67s 32kHz stereo cannon: quantized descending harmonic steps, sample-hold noise, bass onset, compression and short stereo delay. Peak 0.88 full scale, RMS 0.2033. No borrowed game sample. Auditory quality not verified by listening in this environment.
- Research: direct libretro controller replay of three existing saves, frame capture and live WRAM sampling. See source/RESEARCH_V14.md. No original game code or assets are included.
- Import, regression, route, chapter/checkpoint and full continuous campaign tests recorded in source/TEST_RESULTS.txt. Headless only; visual/audio runtime validation requires playtesting on a real device.

## Changes in 0.0.13 — cannon integrity
- Recovered the verified v0.0.12 checkpoint rather than discarding its progress. Corrected three horizontal airborne cannon sprites and one running-fire keyframe with targeted original-art edits. Replaced two suspect blended inbetweens with held neighboring checked poses (16 running-fire slots, 14 unique images). All 32 high-detail combat slots visually reviewed as extracted assets; no visible duplicated cannon. The approved armor, cape, visor and shield are retained.
- Ground contact lookup now accounts for cannon recoil displacement. Removed whole-logical-pixel rounding from actor placement for smoother movement on the high-density canvas.
- Retains v0.0.12 terrain zones, explosive cannon audio, sustained fire, airborne aim and Veilback encounter. The approved score and panorama are byte-identical to v0.0.11.
- Headless import, regression and full no-jump route passed in Godot 4.7.2. No real display or speaker playback was available. Asset preview is not an in-engine screenshot.
- Corrected source sheets and repeatable extraction script are included in reference/ and source/prepare_combat_v13.py. Run the v12 preparation first if rebuilding all art, then v13 correction.

## Changes in 0.0.12 — first creature encounter and art pass
- Grounding: actual per-frame opaque sole coordinates measured on loaded sprite pixels. Grounded actor drawing follows the physical surface under the planted foot (including slopes) and uses a compact contact shadow. One-way ledge art now starts at the true collider height. Continuous floor and safe traversal retained.
- New 2172×724 original three-region terrain atlas (1,572,528 pixels, compared with 187,272 in the old main tile). Each zone uses one globally mapped unique wide surface: ship wreckage, wild wet shore, weathered cathedral masonry. Full surface extends to frame bottom rather than leaving unfinished holes. Existing backdrop landmarks preserved.
- Native 2880×1620 canvas (2.25× the 1920×1080 pixel count), same logical 640×360 gameplay view and 1280×720 initial window / maximized setting. New high-resolution run/idle/held cannon/airborne aim/run-fire source sprites are prepared on 400×320 transparent cells versus 200×160. 184 loaded Sentinel frames; 16-frame running and running-fire cycles, 12 idle frames, four held aim states and four airborne firing poses each for level, diagonal, vertical. Some motion inbetweens are nearest-sampled local flow estimates. Other preexisting frames remain 200×160. Not every asset has yet been redrawn.
- Firing uses sustained aim states: recoil and recovery keep the arm raised across the fire cadence and landing while firing. Three directional airborne firing states use bent knees and correct cannon direction. Automatic muzzle anchor measurement from each new combat pose, so shots originate at the visible barrel. Existing collision and jump physics unchanged.
- All 96 energy frames rasterized afresh at 4× logical pixels (twice linear resolution / four times pixel count versus the prior energy atlases); additional fine plasma filaments. Shield/muzzle/bolt shape and timing retained.
- New original 0.82s stereo 48 kHz cannon sound: layered explosive sub impulse, noisy pressure wave, electronic tearing discharge, and stereo reflection. Peak 0.85 (no clipping), RMS 0.1496 (old sound 0.067), game volume -4 dB. No borrowed game/movie audio. Approved score unchanged.
- Veilback: original non-demonic quadrupedal alien with slate-blue armor plating and amber sensor, eight original pose states. Patrol, warning glow, defensive energy pulse, brief attack movement, recovery and stagger. Health and hit feedback, directional shield reflect, defeat after five cannon hits (non-gory retreat), suit protection meter and damage/reset. Encounter placed on a relatively level section (near x1960) so standing horizontal cannon reaches shell. Optional original practice beacon remains near cathedral.
- Art extraction and preparation: source/prepare_art_v12.py, source/make_energy_fx_v12.py, source/make_cannon_v12.py; generated source sheets in reference. Built-in image generation used for the original terrain and creature/character atlases; source/ART_PROMPTS.txt records prompt summaries.
- Verification: all headless checks and no-jump route passed (see TEST_RESULTS.txt). Actual player shots defeated the creature in five hits. Visual appearance and sound require human playback testing; this environment cannot show real gameplay or play through speakers. Preview is a production-asset sheet, not a rendered screenshot.

## Changes in 0.0.11 — The Fallen Shore
- Single continuous 2880-unit shore (28.6% longer than 2240). Former 95-unit gaps replaced with shallow walkable rocky depressions. Optional jump ledges remain; none is required to cross the map. The route extends to a new cathedral approach. The practice beacon remains at the far end.
- Original 2172×724 continuous pixel-art panorama, increased from 1672×720. Crashed spacecraft is prominently visible at the start; horizontal camera crop and subtle approach zoom gradually reveal the ruined cathedral. Existing live rain, wind, distant thunder, fog and splashes continue over the panorama. 11 pools, 11 ledges, 19 irregular outcrops and 73 small fragments add foreground detail.
- 1920×1080 native canvas, up from 1280×720 (+125% raster pixels). Retains the same logical character size and collision. Existing sprite, terrain and VFX raster sources remain at their native resolution and are nearest-filtered, not falsely claimed to have gained newly drawn pixel detail.
- Expanded animation library from 96 to 160 loaded poses. 64 new motion-estimated, nearest-sampled in-betweens preserve the approved Sentinel silhouette, armor colors and original keyframes. Run, idle, run-fire and shield walk have 12 frames per cycle; eight six-frame action sequences now have 11. The 12 original forward rolls remain. These are intermediate raster poses, not 64 newly hand-drawn poses; human review may reveal artifacts to refine.
- The approved Signal in the Rain score (112 seconds) is now integrated with circular looping and existing combat ducking. Existing weapon Foley, control mappings, shield behavior, collision dimensions and original movement physics preserved.
- Headless verification: import passed, all regression tests passed, sprint from crash site to end without jumping passed (x=2800.14, 12.24s, deepest y=291.22, camera at end, 7 practice hits). See source/TEST_RESULTS.txt. No on-screen or audible playback validation in this environment.
- Source artwork and prompt are preserved in reference/Aurelion-crash-to-cathedral.png and source/ART_PROMPTS.txt; built-in image generation. source/prepare_motion_v11.py recreates interpolation; source/make_retro_score_v10.py recreates approved music.

## Changes from 0.0.7 — soundtrack only
- The 112-second original composition is retained exactly in its lead notes, harmonic sequence, phrase timing, and dynamic progression.
- New original 12-bit quantized instrument samples (12–20 kHz source rates), transposed sampled piano, cycling string ensemble, warm pulse-like bass, quiet crystal accents and discrete low-pass stereo echo. These evoke late cartridge and early CD-era sound palettes without using existing game audio or emulating a specific sound chip.
- The Godot score asset remains stereo 32 kHz PCM, with the original explicit looping and game mix. All visuals, inputs, movement and sound effects are unchanged.
- Regenerate the arrangement with source/make_retro_score_v8.py (NumPy/SciPy); it reads the original chord and melody data from make_score_and_combat_v7.py.

## Controls
- A/D or left/right: move (left stick/D-pad supported)
- Shift / right shoulder: sprint
- Space or Z / gamepad A: jump, tap for short jump and hold for full jump
- X or J / gamepad X: fire
- W or Up: aim upward; hold a direction to aim diagonally
- S or Down: crouch
- C or K / gamepad B: directional shield, reflect practice pulses
- E / Y: interact with door, anchor or record; Tab / Select: exploration chart
- Q / LB: hold then release charged cannon once unlocked; second jump after Impulse
- R: return to previous anchor (or reset unanchored opening); F1: diagnostic readings; Esc / Start: pause; M: mute; F11: fullscreen

The shore relay sends warning pulses until a returned pulse quiets it. Descend beyond the Custodian to explore the connected underground region.

## Changes from 0.0.6 — movement, audio, visual density and storm direction
- Native canvas increased from 960×540 to 1280×720 (+77.8% pixel count), with nearest texture sampling. Window defaults to maximized, with a 1280×720 initial override and fractional stretch so larger displays are not locked to 1x integer scaling. F11 toggles fullscreen. Godot's embedded editor preview may control the host window size.
- Existing source atlas artwork is re-extracted at higher resolution rather than merely enlarging the old 150×120 frames. New 200×160 character cells, 160–176 color quantization, original full-width 1672×720 panorama crop and higher-resolution terrain / rock assets. Logical scale, collision, acceleration, jump height and route unchanged.
- Twelve new original hand-pose-like raster cells: six bent-leg descent frames and six moving landing frames. Four late somersault poses re-authored from the descent set. Running landing settles into a matched run-cycle phase rather than standing upright. Stationary landing is distinct. Aerial firing/shield poses still reuse combat art and merit separate animation work later.
- New 112-second original score in 28 measures, progressing through quiet introduction, development, rising hope, and reprise. Layered struck-string/piano synthesis, chordal string swells, soft bass pulses, stereo reflections, and mixed dynamics. Replaces the prior 64-second ambient bed. No sampled or copied music.
- Cannon audio replaced with explosive broadband pressure transient, low-end impact, actuator noise, hot trailing hiss, and a short stereo reflection. Shield opening, closing and reflected impacts replaced; sustained charge field has a separate loop that fades with shield use. Audio playback quality requires listening feedback.
- All 96 energy effect cells newly generated at 2x native density. Bright plasma core, turbulent filaments, pressure rings, layered shock and discharge sparks; shield has a deeper segmented field membrane and moving energy patterns. Dynamic cyan light masks on muzzle/projectile/shield. Retains collision, cooldown and reflection behavior.
- Storm art direction: sparse longer tapered foreground streaks, shorter wind-banded middle layer, fine distant grain; camera-parallax weather, two moving pixel-fog planes, more varied runoff, air/ground splashes, live flat-surface puddles, armor and shield contacts, distant thunder and subtle lighting.
- Verification: see source/TEST_RESULTS.txt. All headless test suites pass. Graphical display remains unavailable (virtual X server could not establish required sockets); audio rendered and validated numerically but not audibly evaluated. The MP3 soundtrack preview is the actual score asset; separate animation GIF is an asset-only old/new comparison, not captured gameplay.
- Development research: earlier emulator save states were re-opened in a controlled SNES core; see source/QUALITY_RESEARCH.md for observations and original design response, not copied game assets.

## Changes from 0.0.5 (recovery branch)
This is a freshly implemented recovery from the last accessible and tested build, v0.0.5. It is not a recovered copy of the scheduled overnight 0.0.10 candidate whose archive could not be accessed.
- New original 64-second circular stereo ambient score: sparse struck strings, low harmonic beds, subtle drift and long diffuse reflections. No borrowed music or recordings. Godot explicitly loops the WAV.
- Distant seven-second stereo thunder synthesis, subdued light pulses and delayed thunder events. Wind and rain volume vary slowly; score ducks during combat.
- 1180 depth-layered rain particles, varied streak lengths, quieter distant dots and storm-responsive coloring. Eight shallow surface pools on flat terrain, animated highlights, and contact-triggered ripples with capped lifetime.
- Existing backdrop, 84 Sentinel frames, 96 combat VFX frames and course mechanics preserved.
- This remains a movement laboratory with a practice beacon, not the enemy encounter from the unavailable overnight candidate. No graphical or audible playback verification yet; tests run headlessly.

## Changes from 0.0.4
- Original high-detail 1672×941 storm-environment artwork, prepared as a 1440×540 scrolling native pixel panorama. Deep midnight and cobalt, cyan atmospheric mist, ancient monumental arches, muted amber structural lighting, mountains and a cloud-shrouded planetary sky. No rain baked into the image; the previous live weather remains intact.
- 12 new forward somersault poses bring the character atlas to 84 frames. The Sentinel automatically rolls forward during moving jumps after reaching 60% of running speed or while sprinting with direction held. Stationary jumps retain the original animation. The cape and armor turn together, and the roll pivots around the body. The roll mirrors with takeoff direction, accelerates when jump is released, and can be interrupted by firing or shielding.
- Original acceleration, jump height, air steering, collision, shield and firing mechanics retained. No forced movement changes. The animation returns to normal aerial and landing poses.
- All headless movement, animation, energy, weather-contact, and route regressions pass. Route: 9.17 seconds, four target hits. Visual and audio playback remain unverified on a real display.

## Changes from 0.0.3
- 96 newly generated, native-resolution pixel-art effect frames in seven atlases, independent of the 72 character frames.
- 12-frame expanding muzzle corona with forked pressure collar and dispersing sparks. Oriented to aim and attached at measured weapon-tip offsets for the standing, running, diagonal and overhead poses.
- 12-frame cyan plasma bolts and separate amber hostile bolts; their cores, twisting filament and moving sparks cycle continuously. The wake grows from the muzzle as the bolt travels, instead of prematurely drawing through the character.
- 12-frame shield formation, 24-frame circulating energy loop, 12-frame collapse. Partially deployed shields reverse smoothly on a quick release. Field luminosity responds to remaining charge.
- 12-frame impact atlas applied to reflected pulses at the shield rim and hits on the target. Impacts expand and fade rather than appearing as a still spark.
- Original movement, weather, terrain, armor, sound and practice-beacon mechanics preserved; shot origins are now aligned to the visible cannon.

## Existing changes from 0.0.2
- 72 extracted sprite frames, up from 24, from three original art atlases. New six-frame standing fire, running fire, shield deployment, shield walking, shield retraction, jump launch, landing recovery, and diagonal fire sequences. Straight-up aim, apex and fall still use individual poses.
- Separate shield opening/closing audio, expansion/contraction and impact energy effects, cannon recoil and flash. Original temporary score retained.
- Landing speed controls impact sound, compression/recovery timing, wet debris, camera shake and a brief movement damping window. Jump foley added. Original acceleration, jump height, coyote time and buffering retained.
- 960×540 native pixel canvas (2.25x the pixel count of 640×360), nearest filtering, same logical gameplay scale; higher-resolution original backdrop, terrain textures and eight irregular rock silhouettes. Walkable collision is still deliberately simpler than visual detail.
- No fixed rain painted into the new background. 920 live drops across three depth layers (distant pixel stipple, mid-depth short streaks, foreground streaks), variable wind, terrain contacts, wet splashes, highlights and runoff. Original generated stereo rain ambience.
- No copied game sprites, music, ROM assets or maps. Rain research was based on design principles extracted from observation.

## Verification
See source/TEST_RESULTS.txt. All automated checks succeeded, including six distinct firing frame states; six shield deploy and retract frame states; shield walking; six landing frame states; 72 loaded assets; terrain rain contacts and jump/land foley triggers. Complete course route passes in 9.17 seconds, with both gaps crossed and four target hits.

Additional effect tests cover all 12 muzzle and bolt states, all 12/24/12 shield phases, quick-tap reversal, reflection ripple and target impact lifetime. The standalone animated GIF is an isolated preview made from the actual effect and character assets, not captured gameplay. These are logic and asset-loading tests, not a visual/audio quality certification. This environment has no working graphical display or audible playback; motion appearance, lighting, audio mix and physical controller playtesting on Windows remain unverified. The new atlas art is iterative and cape motion is drawn into the frames, not simulated cloth. No claim of final polish or equivalence to a released game.

## Human quality gate
Try both slow and fast movement, firing while stationary and running, shielding while walking, releasing the shield, and a full-height versus tapped jump. Compare the rain at rest and during camera movement; listen for the difference between a short and hard landing. Tell us which details still feel artificial, stiff or too busy.

## Source
lab.gd contains the standalone controller, renderer and tests. source/prepare_flip_and_backdrop.py prepares the v0.0.5 art; source/prepare_art.py extracts earlier native pixel assets with Pillow/NumPy/SciPy; source/make_foley.py generates original temporary WAVs. source/make_storm_score.py synthesizes prior score and thunder; source/make_score_and_combat_v7.py creates the current arrangement and weapon Foley. source/make_energy_fx_v7.py and source/make_weather_v7.py create current raster VFX/mist. source/prepare_descent.py extracts the new descent/landing atlas. source/make_energy_fx.py generates the original energy atlases, source/preview_energy_fx.py generates the isolated comparison GIF. Neither is needed to run the game. source/ART_PROMPTS.txt logs image generation prompts. reference/ contains approved design and original generated source atlases.

Test commands:
godot --headless --path . --fixed-fps 120 -- --test
godot --headless --path . --fixed-fps 120 -- --route
