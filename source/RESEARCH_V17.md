# Echoes of Silence — A new design foundation (v0.0.17)

## The gap between v0.0.16 and a substantial exploration game
The original shoreline was a continuous horizontal demonstration of art, movement, weather and a boss. It offered little destination choice, almost no persistent exploration state and only one optional upgrade. Its progression was largely a sequence of triggers rather than a player-driven investigation. A single horizontal route cannot by itself produce the spatial memory, recontextualization and anticipation characteristic of a large interconnected adventure.

### Research
- Sakamoto interview, https://www.gamesradar.com/making-of-super-metroid/ — environmental constraints guide independent discoveries, rather than explaining everything in text.
- GameDeveloper/Boss Keys overview, https://www.gamedeveloper.com/design/looking-back-at-the-level-design-triumphs-of-i-super-metroid-i- — the dependency graph of rooms and powers is a central design tool. A place can be visible before it becomes reachable.
- Joshua Bycer, https://www.bloomsburyvisualarts.com/app/downloadpdf?cachepagetype=%24cachepagetype&chapterPdfId=9780429440120_ch-002.pdf — abilities need a secondary use beyond serving as a key; returning through a prior location should become easier or differently interesting.
- Yasuhiko Fujii interview, https://shmuplations.com/yasuhikofujii/ — diverse enemy movement patterns and fair, readable boss encounters were deliberately developed and tested.
- Hoek and Zagal, https://dl.digra.org/index.php/dl/article/download/2448/2441/2477 — navigation involves deciding on a destination, planning a route, and executing it. This suggests testing the room graph separately from actual movement.
- Mawhorter et al., https://cs.wellesley.edu/~pmwh/mvmap/papers/reimg/reimg.html — progress can be represented as a changing graph of known rooms, constraints and optional rewards. The in-game chart records discovered routes; it does not reveal the whole region at start.
- Previous direct Snes9x frame measurements and technical analysis remain in RESEARCH_V16.md and snes_motion_probe.csv.txt. This iteration's research was focused on level design and did not claim a fresh complete emulator playthrough. No original game's levels, code, sprites, dialogue, or samples were copied.

## Independent design response
Shore / nave [Resonance] -> Cistern central room -> Hydraulic Gallery [Impulse]
Cistern high terrace [requires Impulse: physical 100-unit rise after two gradual steps] -> Memory Archive [Memory Core; charge shot; integrity +20]
Archive -> Gallery [service shortcut unlocked by memory]
Gallery upper alcove [requires Impulse + charged fire] -> Lattice (reduces shield reflection cost)
Optional shoreline instrument [Resonance] -> Field Harmonics (extends shield duration)
Three recoverable records, distinct anchor stations, persistent checkpoint saved on explicit action.

The player receives abilities after encounters, learns their use via geometry and can revisit earlier chambers. Impulse is useful in all rooms, not just the gate. The archive's charged discharge is useful in combat in addition to the brittle seal, and draws on the same resource as defense. This is a decision between force and endurance rather than a purely numerical weapon upgrade. The Custodian is alive and his gift of Resonance remains the foundation for the descent. Records hint at humans learning to relinquish control without explicit religious icons or exposition.

## Technical design
- Room definitions in expedition.gd; one active room's collision geometry and local actor coordinates; world geometry and state swapped coherently.
- Map state records explored shore segments, room cells, discovered passages and gated links; map pauses physics. Optional records close with E/Y.
- JSON slot uses explicit anchor writes, validated schema and location, temporary file then rename; persists upgrades and resolved encounters. Death restores last recorded state. This is one slot; choosing New does not erase it until another anchor is recorded.
- Original soundtrack, player assets and panorama retained. New original generated background atlas and transparent prop atlas stored in reference; scripts prepare_depths_v17.py and prepare_props_v17.py produce individual assets. A 48-second ambient loop and charge/anchor sound synthesis are independent.
- Continuous controller-input route ran from the crash through the Custodian and all new regions, acquiring optional Lattice; scripted tests sometimes set facing to automate aim and auto-advance dialogue. This validates behavior, not human enjoyment or discovery quality.
- Untested: real display and speaker playback, actual physical controller hardware, Windows save semantics, long campaign pacing. Xorg dummy initialized but socket operations denied by host, so no actual rendered gameplay capture was possible. Headless draw callbacks executed and did not report unexpected errors. Preview is an offline scene composite, not an in-engine screenshot.
