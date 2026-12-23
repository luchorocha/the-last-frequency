# The Last Frequency · Episode 1 roadmap

**23 December 2026 · Story V3 · Internal spoilers through the ending.** V3 is the narrative revision. The game still runs the R2d prototype at `10a4cec`. Versions 0.2–0.6 below are delivery milestones. Checked boxes describe work already verified on the prototype.

**Next change — [R3a](R3_IMPLEMENTATION_PLAN.md#r3a).** Reuse the existing transmission IDs to track which messages finished playing. Verify that an interrupted last line can be recovered. Two different messages must work on one fixed frequency. Keep the current chapter playable until the opening, receiver, hints and photo progression switch together in R3b.

**First playable goal for 0.2.** A distress call brings Brian home. Restore power, hear a plea on the study radio, consult the next message at 88.7 MHz and open the passage behind the portrait. A player who skips the intro, ignores the notebook and plays muted must understand whom Brian hopes to rescue and where to go.

**Episode goal for 0.5.** Follow what appears to be a rescue into a reconstruction of the family's last night. By the credits, players can explain the delayed call, the forged reply, who sent the messages and why no rescue was possible. Measure the first unassisted run against the provisional 20–30 minute target before adding puzzles.

## Which documents to use

- The [V3 story](la-última-frecuencia-versión-3-0.md) establishes the events. The [V3 audio list](lista-de-audios---la-última-frecuencia-v3.md) supplies IDs 01–08 and draft performances. The [narrative plan](CHAPTER1_NARRATIVE_PLAN.md) reconciles the two. Check proposed staging against both before recording.
- [Implementation notes](CHAPTER1_IMPLEMENTATION.md) and the [voice inventory](../VOICES.md) describe the running build. The [episode checklist](CHAPTER1_PROGRESS.md) separates completed work and evidence from V3 acceptance. The [graphics plan](../PERFORMANCE_OPTIMIZATION_PLAN.md) still applies.
- [Foundation](#foundation), [R1–R2d](#radio) and parts of [U1–U3](#release) are the starting point. R2d passed 16 Godot suites on a clean import. Both automated routes read the notebook. Human comprehension, listening and real device checks remain open.

## What changes in V3

| Existing feature or earlier proposal | V3 direction | Owner |
|---|---|---|
| Interrupted phone warning and recap | A workshop autodialer relays a plea for help before arrival. Preserve the drive, skip and recap. | R3 |
| Notebook unlock, 87.5–90.0 dial, fragments and free-tuning proposal | Fixed study receiver at 88.7. Keep the model, close-up, static, hum and timed captions. The notebook becomes optional evidence. | R3 |
| Station consumed on lock | Complete individual messages at natural playback end. Retry interrupted messages and review completed transcripts. | R3 |
| Predicted knocks, future Brian and changing clock | Trace a delayed recording from the basement to the study and phone. Broken glass belongs to the earlier struggle on tape 05. | R4, H2, B2 |
| Blue-ink comparison and passage warning | Retain the frame, button and sliding panel. Connect the river photograph to Elena and the service cable to the lower bench. | R3, R4, H1 |
| Single-floor house, three-circuit puzzle proposal | Move the study upstairs after the first playable. Keep the fuse and add the local breaker mentioned in 04. | H2, P1 |
| Stair ending, father's solo tape and unresolved identity | Build the bench, assembly room and laboratory. Follow two tapes, letters and a final recording through credits. | B1–B3 |

## Delivery order

| Milestone | Dependency and work | Playable result |
|---|---|---|
| [Foundation](#foundation) and [R1–R2d](#radio) | Existing baseline | Current route to the stairs |
| [0.2 · Distress call](#r3) | R3a–d, then R4 | Phone and messages 01–02 lead to the passage on the existing floor plan |
| [0.3 · House](#house) | H1 and H2 after R4. H3–H4 can proceed on stable rooms. | Inspectable evidence, upstairs study and a readable route back to the portrait |
| [0.4 · Power and evidence](#power) | P1–P2 after H1–H2. P3 persists stable state. | Switchable mains, evidence review and resume through the open panel |
| [0.5 · Basement](#basement) | B1 extends the layout and P1–P3. B2 adds 03–05. B3 completes 06–07. | Full story, credits and replay. 08 is optional. |
| [0.6 · Controls and release](#release) | Continue U1–U3 on each playable build. U4 after B3. | Keyboard, controller and touch completion on verified packages |

Retire the previous person-day estimate. It assumed a single basement room, fewer performers and no upstairs rebuild. Re-estimate after testing 0.2 and blocking out both staircases. Track recording, art, device access and unassisted playtests separately. Keep a neutral demo boundary at the last finished location until B3.

<a id="foundation"></a>

## Foundation · Keep a working baseline

See the [Foundation validation report](FOUNDATION_VALIDATION.md) for the automated route, test isolation checks, GPU baseline and comparison with the original chapter. The first human playtest is still open.

### F1 · Isolate tests and run them on pull requests

- [x] Add `tools/test.sh` with a configurable Godot executable, explicit suite list, timeouts, nonzero failure status and a separate log for each test. Import the project once in a fresh checkout. Use disposable user data per run, including for captures and benchmarks. On Linux set `XDG_DATA_HOME` before launching Godot. Keep reports outside the disposable directory.
- [x] Protect direct tool invocations too. Route settings writes for test and capture modes to a temporary config path before the Settings autoload reads or writes. Cover the resets in [graphics_check.gd](../tests/graphics_check.gd) and [capture_graphics.gd](../tools/capture_graphics.gd). P3 covers checkpoint isolation when saves are introduced. Seed a non-default profile, run tools successfully and interrupt a run, then compare the original files byte for byte.
- [x] Add `.github/workflows/game-checks.yml` for pull requests and pushes to main. Pin the tested Godot 4.8 release, use a clean import, run the [documented suites](../README.md#validation) and publish failure logs. Run `intro_voice` and `radio_audio` in real time and the others at fixed 60 FPS. Fail on script errors even if the process exits successfully. Keep the existing Pages deployment separate.
- [x] Audit legacy `phase1_check.gd` separately. Port still-useful controls and persistence cases into current suites. Document obsolete assumptions about the old room and radio. Keep real GPU checks out of headless CI.

**Pass when** a clean checkout passes, a deliberately broken assertion fails the job, and local saves and preferences survive. Record the current unassisted route and a muted run as the gameplay baseline.

### F2 · Fix measurements before adding effects

- [x] In [benchmark_perf.gd](../tools/benchmark_perf.gd), split each option at the first equals sign, then parse the key/value pair for `--set`. Validate keys, types and ranges. Report invalid input and stop. Record requested and effective values.
- [x] In [graphics.gd](../scripts/graphics/graphics.gd), merge temporary overrides into a fresh preset before applying it to the viewport, environment, lights, probes and post-processing. Keep overrides active for newly added nodes and preset changes during the run. Clear them at teardown. Avoid persisting overrides.
- [x] Add a regression test for `--presets=medium --set=positional_shadow_atlas_size=1024 --no=glow`. The old parser dropped the override, and changing the dictionary alone left the viewport at 2048. Assert both dictionary and viewport read 1024, glow is off in the scene, and an ordinary Medium run restores its preset and glow. The original Medium atlas was 2048. Since `eb3fb82` it is 1024, so the High preset switch in [the regression test](../tests/benchmark_check.gd) verifies the atlas override against a different default.
- [x] Extend the report with actual window and render sizes, adapter, preset, VSync, seed and commit. Add configurable warm-up and sample lengths. Use a deterministic storm and fixed poses for comparisons, plus a separate live-storm run. Repeat three times per preset with at least 600 measured frames per pose for release comparisons. A 60-frame p99 is just the slowest frame.

**Pass when** a real GPU run produces comparable reports for the connected yard and house before and after power, with overrides verified. Keep CPU/GPU times, p95/p99 frame time, draw calls, VRAM and load time. Rebaseline after the single-level rebuild before adopting historical performance targets.

### F3 · Split chapter responsibilities incrementally

- [x] Keep [chapter_one.gd](../scripts/world/chapter_one.gd) as the scene coordinator. Preserve the `ChapterOne` node, `chapter_progression` group, `interact(actor)` contract and public methods used by tools while moving one responsibility at a time. Run the chapter, house and reveal suites after each extraction.
- [x] Move assembly and furnishing into a house builder using [house_layout.gd](../scripts/world/house_layout.gd). Return explicit handles to lights, props and moving parts. Batch only immutable surfaces. [StaticMeshBatcher](../scripts/world/mesh_batcher.gd) removes the original meshes.
- [x] Introduce per-run chapter state with a single place to apply transitions. Separate permanent discoveries, current circuit power and pending events. Derive the current objective from that state. Retain the existing flags as a compatibility view during migration. Test starting a second game in the same process.
- [x] Extract hints and timed sequences from geometry. Let the receiver, inspector and circuit board own their UI. Give one interaction controller responsibility for entering and leaving a close-up, disabling movement, hiding prompts, restoring the camera, cursor and focus, and consuming the closing input once.

**Pass when** the original power-to-stairs route still works, before and after exploring rooms early. Check return to the yard, pause, skipping the radio reveal, cancelling a photo and restarting from the menu. Compare fixed views to catch missing meshes or altered lighting.

<a id="radio"></a>

## 0.2 · From the receiver prototype to the distress call

These completed checks describe the previous script. R3 replaces the playable dial and story gates. Preserve the verified interaction, rendering and sound behavior that V3 still uses.

### R1 · Establish controls, sound and caption ownership

- [x] Define actions in [project.godot](../project.godot) for tuning left/right, confirming, cancelling, inspecting, rotating, zooming, skipping and pausing. Preserve WASD, arrows, E, F, Shift, Enter, Space and Esc in their current contexts. Replace direct key checks in the tuner and reveal. Make prompts resolve the active binding. U1 and U2 add device mappings.
- [x] Add Dialogue, Ambience and Effects audio buses. Route Brian, the phone and clear transmissions to Dialogue, weather and sustained room tones to Ambience, and footsteps, impacts and static to Effects. Keep spatial sources in the world. Give one mixer responsibility for smoothly lowering ambience and effects under speech. Migrate the existing storm attenuation without doubling it.
- [x] Give critical lines and story sounds priority over thoughts, incidental sounds and hints. Put timed captions on a separate channel from interaction prompts and short inspection messages. Pause the two 45-second hint timers outside, during pause, speech, reading, the tuner, other close-ups and cinematics. Recheck eligibility before playing queued cues. Stop old sounds and callbacks on scene exit.
- [x] Center [intro](../scenes/cinematics/intro.tscn) and [gameplay](../scenes/player/player.tscn) subtitles at the bottom, 32 px above the edge on the 1280 × 720 reference canvas. Keep wrapped lines clear of interaction prompts, notes, photos and the skip hint. Subtitle size and background controls remain in U1.
- [x] Move the movement/look hint to the yard if the player hesitates. Show the bound interaction action within reach of the front door. Suggest looking for a flashlight only inside the dark house, after the skipped-intro recap. Teach its bound toggle on pickup. Dismiss learned prompts immediately.

**Pass when** the first door is discoverable from a stationary start, a close-up never moves the player, Esc closes only the active layer and a radio line cannot lose its caption to a prop or hint.

**Verified 22 December 2026.** [Arrival](../tests/arrival_check.gd) covers hesitation, the front door and the recap. [Notes](../tests/notes_check.gd) and [chapter progression](../tests/chapter_one_check.gd) cover input locks, interruptions and caption priority. Both [automated routes](../tests/route_check.gd) finish. Dial steps now have local feedback. See [R2](#r2) for station selection, the physical receiver and continuous reception.

<a id="r2"></a>

### R2 · Build the receiver and station catalog

The R2d catalog contains 88.5, 88.7 and 89.8 MHz. The original 87.9, 88.2 and 89.1 proposals are retired.

- [x] **R2a · Transmission data.** Extend [RadioTransmission](../scripts/interactables/radio_transmission.gd) with an audio clip, caption cues, reception width, dwell time and internal source/payoff notes. Reuse identifier, priority, prerequisites and one-shot behavior. Keep clip references and metadata in `resources/transmissions/`. Reuse the existing WAV in `assets/audio/`. Never expose internal speaker identities or source times in the UI. Migrate [the existing call](../resources/transmissions/chapter_one_call.tres) first. Test that it loads with the same ID, 88.7 MHz, prerequisites, caption and one-shot policy. Keep the dial and chapter progression unchanged. [Foundation checks](../tests/foundation_check.gd) verify the clip, cue order and full transcript.

<a id="r2b"></a>

- [x] **R2b · Station selection.**
  - [x] **Integer dial.** Store the [tuner](../scripts/interactables/radio_tuner.gd) position as 875–900 in tenths of MHz. Keep the readout and needle in sync. Verify both limits, 12 steps from 87.5 to 88.7, reopening at the last position and restarting at 87.5.
  - [x] **Catalog.** Choose the closest eligible station. Break ties by priority, then stable ID. Use each station's `reception_width_mhz` for a smooth strength curve and `tolerance_mhz` for lock eligibility.
  - [x] **Dwell.** Start playback after `dwell_seconds` in range. Pause freezes the wait. Retuning away or closing the tuner cancels it. [Radio checks](../tests/radio_check.gd) sweep past 88.7 to 89.8 MHz, reverse and reopen. Both [routes](../tests/route_check.gd) wait for the call.

<a id="r2c"></a>

- [x] **R2c · Physical receiver.**
  - [x] Keep `TuningKnob` and `ScaleNeedle` in `no_batch` on the [receiver](../scenes/interactables/radio.tscn). Calibrate the [backlit scale](../assets/textures/radio_scale.svg) for all 26 positions. Turn the knob and move the needle together.
  - [x] Frame the desk radio with its own camera. Skip the approach when motion is off. Keep the [readout and signal meter](../scenes/interactables/radio_tuner.tscn) above the receiver, controls below it and captions at the bottom.
  - [x] Support single steps, held input, direct scale selection and horizontal knob dragging. Cancel held input and drags on exit. Restore the player camera, cursor and focus. Reopen at the previous frequency.

<a id="r2d"></a>

- [x] **R2d · Continuous reception.**
  - [x] Generate and cache [seamless hiss and hum](../scripts/interactables/radio_reception.gd). Keep the one-second power-on burst separate. Drive the blend, meter and backlight with the same strength curve.
  - [x] After 0.4 s of interference, play only the filtered opening words if available. Keep progression and station history unchanged until the dial locks. Fade on retune, exit and power loss. Stop the old voice before starting a new clip.
  - [x] Advance [captions](../scripts/interactables/radio_voice.gd) with the recording, including when muted. Allow transcript review after the call. Test interruption during warm-up, tuning, filtered speech and the call.

<a id="r3"></a>

### R3 · Replace tuning with the distress call

Follow the [implementation plan](R3_IMPLEMENTATION_PLAN.md) for file changes, state transitions, test commands and cutover order.

- [ ] **R3a · Message completion.** Add stable IDs, cue validation and a test for loss of power during the final line. Keep R2d playable.
- [ ] **R3b · Switch the route.** Replace the phone request and recap. Start 01 after fuse repair, play 02 on interaction at the receiver, and require its completion to move the frame. Remove tuning and notebook requirements across resources, state, UI and hints. Replace the old ending with a neutral demo exit.
- [ ] **R3c · Recover and review.** Preserve pause, restart interrupted messages and offer text review without replay. Prevent stale callbacks after power changes, scene exit and a new game.
- [ ] **R3d · Exercise both paths.** Walk to the kitchen via hall and workshop. Vary reading order, mute and early inspection independently. Verify the passage unlocks exactly once.

<a id="r4"></a>

### R4 · Make the phone call traceable

- [ ] Stage the ordinary receiver, workshop autodialer and cable into the service passage. Prototype backup power and stored messages on the autodialer to explain the pre-fuse phone call and flexible listening time. These are proposed props in the [adaptation notes](CHAPTER1_NARRATIVE_PLAN.md), subject to the first playtest.
- [ ] Give the player a recognizable link between the phone and 01, such as the same breath and opening address, with a matching caption and caller indication. Preserve separate lines for the request to return and the plea from below. Keep the device markings neutral.
- [ ] Replace the passage note with a service label for the speaker line. Add a short test entry with separate transmit and receive times in the study. Show an empty warranty folder in the workshop. Defer the explanation of the delay to 03 and the missing documents to the lab.
- [ ] Review 01–02 in context before final takes. Remove the alternate basement entrance from the proposed line while there is only one opening. Keep the front door usable and silence incidental effects under essential speech.

**0.2 exit test.** Extend `arrival`, `notes`, `reveal`, `radio_audio` and `route`. Skip the intro, cut power during each clip, leave the room, visit the photo early and finish without reading. Verify the fixed scale, equivalent information muted and no future dialogue in review. Ask a fresh player why Brian returned, what the caller wants and how to get downstairs. Record misunderstandings before expanding the house.

<a id="house"></a>

## 0.3 · Rebuild the house around the evidence

### H1 · Inspect and return objects

- [ ] Extend [photo_view.tscn](../scenes/interactables/photo_view.tscn) into an inspector with bounded zoom, rotation, flip, reset, a readable transcript and return. Keep world objects and colliders in place while manipulating the preview. Use the shared interaction controller.
- [ ] Preserve optional visits to either hall photograph. A matching riverside landmark can later connect the house print with Elena's copy. Remove the impossible figure and blue-ink comparison from artwork, captions and hints together. Only the explicit *Mover el marco* action after 02 moves the portrait.
- [ ] Support letters, carbon copies, service labels and tape sleeves. Keep both faces readable with large text and motion off. Record discovery only when the relevant face is presented. Cancel and revisit without duplicating progress.

### H2 · Separate the study, workshop and basement

- [ ] Block out an upstairs study and accessible stairs. Keep the workshop shortcut between entry and kitchen. Reserve a separate lower workbench, assembly room and locked lab for B1. Test the entire route in simple geometry before detailing walls.
- [ ] Change [house_layout.gd](../scripts/world/house_layout.gd), [house_builder.gd](../scripts/world/house_builder.gd), room detection, roof and floor openings, windows, footsteps, lighting, capture poses and last-safe recovery together. Use height to distinguish overlapping X/Z coordinates. Update waypoints, spoken directions and the radio reveal for the new floor.
- [ ] Keep keys, cold meal, workshop cabinet and stopped clock as physical evidence. Route the phone lead upstairs and the speaker lead through the panel. Preserve grounded signs of the family's absence on revisits. Use lighting and sound to draw attention to existing clues.
- [ ] Make 01 intelligible at the fuse box after moving the study. Test with the door shut, the camera reveal skipped and Master muted. Use the wired speaker line where needed. Use an explicit receiver prompt for 02 and guide the return to the hall.

### H3 · Make weather and wear visible

- [ ] In [arrival.gd](../scripts/world/arrival.gd), add sparse shallow puddles along the stone path, masked wet roughness on timber and stone, and subtle reflected sky and porch light. Reuse existing probes where supported. Use material highlights on Low. Keep collision and step-surface classification unchanged.
- [ ] Drive crown and grass vertex movement from the pause-aware clock in [storm.gd](../scripts/world/storm.gd). Anchor roots, vary phase across the existing MultiMesh instances and share gust intensity with rain. Expand bounds for maximum sway so trees do not pop at the edge of the view.
- [ ] Add sparse dust motes inside the flashlight cone. Fade them near walls and in daylight, and stop emission outdoors or when the light is off. Retain the existing beam on Low, use a small particle budget on Medium and combine particles with volumetric fog on High.
- [ ] Extend `tools/generate_graphics_assets.py` and shared materials for peeling paint, moisture at window bases, scratches near handles and chipped furniture edges. Use a few reusable wear masks or atlases. Keep normal maps, roughness, UV scale, texture compression and batching intact.
- [ ] Build on the kitchen-to-hall light sequence. Animate fixture emission with actual light energy, relay clicks and a short settling period. Keep moonlight independent of breaker state. Provide a steady transition with reduced flashes. P1 separates the lower work lights from the main feed.

### H4 · Place sounds in rooms

- [ ] Derive the listener's room from the shared layout. Blend short wood-room, brighter kitchen and longer stone-stair/basement reverbs at thresholds. Route spatial effects through room sends. Keep thoughts and essential speech intelligible.
- [ ] Extend the front door's existing rain mix with a low-pass filter and attenuation based on door angle, room separation and distance. Use known openings for interior paths. Test inside, outside and halfway through the doorway. Avoid filtering the same sound twice.
- [ ] Add a quiet electrical hum at powered equipment. Schedule a separate floorboard creak from the last room Brian left. Suppress it while a recording or dialogue is pending. Trigger restrained breathing after a disturbance, then decay to silence. Keep camera motion and breathing audio independently controllable.
- [ ] Create a brief deliberate silence before the struggle on tape 05 and after the last breath in 07. Fade weather, creaks, breathing and hum down and back up, preserving user volume ratios. Restore the mix on pause/resume, cancellation, scene change and checkpoint load.

**0.3 exit test** — Add `inspection_check.gd`, extend storm, house, route and reveal checks, and compare fixed captures with each effect toggled. Complete a direct run and a backtracking run. Check for blocked paths, visible furniture jumps, repeated events, clipped captions and stale sounds. Review one headphone run, one speaker run and one muted run. Record real GPU impact per effect.

<a id="power"></a>

## 0.4 · Restore power, collect evidence and resume

### P1 · Keep the route recoverable

- [ ] Keep the workshop spare fuse, kitchen board and one main feed for the house, receiver and wired output. The proposed backup powers reception, message storage and automatic dialing. A main outage silences the speaker without losing stored messages or completed discoveries. Make the existing kitchen switch operable after repair. Until P1, simulate outages in tests.
- [ ] Build and test the wall breaker mentioned in 04 as a local control for the assembly room lights. Place it on the approach in B1. Preserve a visible route and an operable switch in darkness even if the flashlight was missed. Show the state before and after use. Never strand the player behind the panel.
- [ ] Give the two tape recorders their own power. Test main and local power independently with the frame moved and panel open. Keep the last path back to the kitchen accessible. Remove obsolete three-circuit labels, prompts and test expectations from the design.

### P2 · Let evidence support the deduction

- [ ] Reuse H1 for the optional upstairs log, service label and folder. Maintain separate discoveries for visiting a room, viewing an item and reading its relevant face. The log corroborates delayed reception and never gates the radio.
- [ ] Prepare required lab evidence IDs for Elena's originals, the forged reply's carbon copy and the river photo. Accept any order. Make the handwriting comparison understandable from the lab evidence alone. In 0.4 validate the logic with fixtures, keeping the actual documents out of the upstairs route.
- [ ] Review discovered documents and completed messages without changing progress. Key hints to the next missing clue, with two 45-second intervals of active exploration. Test reading before power, late reading, blocked speech and cancellation.

### P3 · Save stable checkpoints

- [ ] Add a versioned single slot under `user://`, separate from settings. Save after entry and recap, fuse repair, 01, 02, frame displacement and complete panel opening. Extend to the lower landing, 03–06, stable evidence discoveries and completion in B1–B3.
- [ ] Store named safe spawn, floor and facing, flashlight, doors, power, permanent discoveries, completed message IDs, pending required step, hints and completion. Reconstruct the next eligible action. Never serialize a live node, tween, partially played clip, tuner position or transient camera.
- [ ] Write and validate a temporary file, replace the slot and retain a last-good backup. Reject impossible combinations and future versions with a readable recovery path. Keep the old slot until a confirmed new game reaches a safe checkpoint.
- [ ] Add *Continuar partida* in [main_menu.gd](../scripts/menu/main_menu.gd). Restore world state before triggers, recap and input. Handle backgrounding from an inspection or recording by resuming the last stable state. Offer replay after completion.

**0.4 exit test.** Add `power_check.gd` and `checkpoint_check.gd`. Reload each checkpoint in a fresh process. Include an incomplete 02, a late photo inspection, an open panel, a simulated lower light failure, a truncated file, interrupted write, obsolete version and two new games. Keep preferences byte-for-byte intact.

<a id="basement"></a>

## 0.5 · Reconstruct the last night

### B1 · Connect the basement

- [ ] Extend the service stair past the current −0.95 m limit. Replace the stair's `chapter_completed` interaction and demo exit with a walkable landing and checkpoint. Keep the previous menu and quit options at the new demo boundary until the ending ships.
- [ ] Build the lower bench, passage by the shelves, wall breaker, assembly area, lab threshold and transmitter room in the same connected level. Test headroom, slopes, floors above, solid ground, shadow leaks, fallback guards and the route back to the kitchen.
- [ ] Place the father in the assembly area and mother at the lab threshold. Use the broken glass, amplifier and trail to connect the scene to tape 05. Reserve the view of Mara and the documents for the lab. Prototype a mechanical emergency release for the door she locked from inside. Show how it works and keep it usable without power.
- [ ] Place a wired speaker, two identifiable local recorders and the transmitter with a stuck switch. Keep moving parts out of static batching. Add capture and benchmark poses on both staircases and at each device.

### B2 · Play recordings 03–05 in context

- [ ] Follow the [audio production table](../VOICES.md#v3). Cast distinct voices for Brian's parents and maintain the caller's voice across phone, radio, tapes and monitor. Record clean performances before applying device effects. Register all active players with [DialogueMixer](../scripts/dialogue_mixer.gd).
- [ ] At the bench, play local tape 03 on interaction. The parents describe delayed transmission and the visitor's reaction to the paperwork. On the approach to assembly, deliver 04 through the wired speaker. Use 04 to guide the breaker and seed the seventeen-year grievance.
- [ ] At the parents' bodies, let the player start tape 05. Stage the struggle as an earlier recording. Caption the voices, impacts and breaking glass at their actual cue times. Use the discovery of the recorder and access to its controls as the player action.
- [ ] Keep 03–05 in order without relying on a single doorway crossing. If Brian walks ahead, retain pending messages and direct him to the missed device. Allow inspection of reachable evidence without playing later cues over earlier ones. Expose the lab release after 05 through a visible clue on the recorder or its case. Confirm the clue in a playtest.

**Implementation across B1–B3.** Extend the R3 message resource with a playback source and caption cues for significant sounds. Bind the lower devices in [house_builder.gd](../scripts/world/house_builder.gd). Route interactions through [chapter_one.gd](../scripts/world/chapter_one.gd) and keep discoveries and completion in [chapter_state.gd](../scripts/world/chapter_state.gd). Keep room triggers separate from playback completion.

| Source | If playback is interrupted | Resume rule |
|---|---|---|
| Local recorders 03 and 05 | Leaving the device cancels the attempt. Main power has no effect. | Keep the recorder usable. Start the incomplete tape again on interaction. |
| Wired speaker 04 and 06 | Leaving earshot or switching off the main feed preserves the pending ID. | Retry at the next safe moment in range with power. Recheck on room entry, power restoration and inspection close. |
| Transmitter monitor 07 | Leaving the equipment or cutting its main feed cancels the ending attempt. | Keep the comparison and 06 complete. Allow a fresh interaction once powered. |

### B3 · Reveal the deception and finish

| Required action | Payoff and progression |
|---|---|
| Enter the lab and examine Mara at the transmitter | Establish that she died before Brian arrived. Let the player find the original letters, carbon copy and photograph beside her in any order. |
| Compare the evidence | Brian recognizes Elena and denies writing the reply. Show how his parents forged it. Mark comparison only after the relevant text and photograph were presented. |
| Finish 05 and the comparison, discover Mara and close the inspector | Start 06 over the wired speaker at the next safe moment. Complete the admission and accusation. Her words were prepared in advance. Keep any latch sound free of irreversible effects. |
| Inspect the transmitter after 06 | Switch to the local, unfiltered tail 07. The recognition ends with «Hola, papá», breath, click and silence. Protect the last caption. |
| Finish 07 naturally | Move the final call to `state.finish()` here. Replace the stair card in [chapter_sequences.gd](../scripts/world/chapter_sequences.gd) with credits. Save once and offer replay, menu and quit. Pause and credits skip must preserve focus. 08 is a separate optional epilogue experiment, excluded from the required route and saves. |

**0.5 exit test.** Add `recordings_check.gd` and `ending_check.gd`. Extend `house`, `route`, `chapter_one`, `checkpoint` and `ux_regressions`. Test an early approach, reversed evidence order, missing optional clues, losing the speaker feed, leaving a tape, reloading before 06 and interrupting 07. Check one ending, a clean restart and source-specific captions with sound muted. Ask players to reconstruct what happened before explaining the solution.

<a id="release"></a>

## 0.6 · Controls, accessibility and release

### U1 · Share settings and support keyboard and gamepad

- [x] Share [advanced graphics controls](../scripts/menu/graphics_controls.gd) between the main and pause menus. Persist custom options and reset them by reselecting a preset. [Menu checks](../tests/phase1_check.gd) cover both menus and [graphics checks](../tests/graphics_check.gd) verify the three relief modes.
- [ ] Reuse one settings panel and binding controller from both main and pause menus. Version the config in [settings.gd](../scripts/settings.gd). Migrate existing version 2 preferences without resetting quality, render scale or VSync. Validate values, show previews and provide per-section resets.
- [ ] Expose mouse sensitivity and base FOV in [player_camera.gd](../scripts/player/player_camera.gd). Preserve the current defaults of 0.002 and 75°. Apply sprint offsets relative to the selected FOV. Restore that FOV after the receiver reveal. Add stick sensitivity and dead zone. Use frame-rate-independent right-stick look and preserve analog movement magnitude.
- [ ] Add remapping with conflict resolution, cancel, reset and a guaranteed way back to menus. Update the HUD, tutorials, photos, receiver and recorders when the active device changes. Map left stick to movement, right stick to look, stick press to sprint, face buttons to interact/cancel/flashlight, shoulders to page or flip, triggers to zoom and Start to pause. Support focus navigation, hot-plug and disconnect while moving.
- [ ] Add independent camera bob/roll, camera shake and lightning intensity controls, including zero flashes. Migrate the existing motion-off preference to reduced effects without silently increasing flashes. Apply the setting to storm, power flicker and reveal sequences. Keep cues readable at zero motion.
- [ ] Add subtitle size and background opacity previews. Share styles across intro, HUD, receiver, inspector, tape and ending. Repaginate long text at large sizes. Expose Dialogue, Ambience and Effects sliders, with independent mute, sample playback and persisted levels. Include a breathing toggle.

**Pass when** new and migrated profiles agree between both menus after restart. Complete the chapter keyboard/mouse-only and controller-only. Verify maximal text at 960×540, 1280×720 and a wide phone aspect ratio, including paused captions and no overlapping prompts.

### U2 · Make the APK playable with touch alone

- [x] Add the [Android overlay](../scripts/player/mobile_controls.gd) with a left stick, right-side look, interaction and flashlight buttons. Check each input with [simulated touches](../tests/mobile_controls_check.gd).
- [ ] Add sprint and pause. Verify simultaneous movement, looking and use on a device. Respect safe areas and avoid covering subtitles or the reticle.
- [x] Hide exploration controls during close-ups. R2d supported dragging the dial and tapping **Cerrar**. [Radio checks](../tests/radio_check.gd) simulate cancellation and a second finger.
- [ ] Add drag rotation, pinch zoom, flip, confirm and return for inspections. Make the fixed receiver, transcript list, breaker, recorders, comparison, skip, credits and menus tappable. Route gestures through R1 actions. Suppress duplicate emulated mouse actions.
- [ ] Release all held actions on touch cancellation, focus loss, device changes and backgrounding. Android Back dismisses the current modal or opens pause. On resume, restore focus and the current input layer without a jump in aim. Keep hardware keyboard and controller usable on phones.

**Pass when** a tester can go from fresh install to credits using only touch. Hold movement while looking, use the door, consult both messages, cancel the frame, use the breaker, suspend during a sequence and return to the menu. Test at least two screen shapes, including a cutout.

### U3 · Tune graphics and verify package identity

- [ ] Preserve Forward+ and the existing desktop quality profiles. Start Android testing with a first-run battery preset based on Low at 75% scale and a balanced preset based on Medium at 75%. Offer 50% and native scale. Tune rain count, dust, wind and shadow costs on hardware. Preserve explicit player choices. Hide desktop window and fullscreen controls where irrelevant.
- [ ] On a representative lower-end and mid-range ARM64 phone, measure a 15-minute loop through yard, powered house, effects and basement. Record frame pacing, heat-related slowdown, memory pressure and readability. Proposed minimum on the lower device is 30 FPS sustained, with p95 near 33.3 ms. Revisit the preset if it fails. Keep clue visibility independent of shadows and particle count.
- [ ] Review the Android application ID in [the sample preset](../tools/export_presets.cfg.example). It currently ends in `thelastfrequenct`. Check distribution history before changing it. If unpublished, confirm the intended namespace and correct the typo to `thelastfrequency` in the template and local preset. If already distributed, preserve the existing ID for updates and document the decision.
- [x] Verify that [build.sh](../build.sh) preserves local presets and respects existing [signing settings](../README.md#android-release-signing). Check the APK's ID, version, architecture and certificate. See the [test log](CHAPTER1_PROGRESS.md#registro-de-pruebas).
- [ ] Test a clean install on ARM64. Verify an upgrade between two builds signed with the same key, preserving an existing checkpoint and customized preferences.

### U4 · Release verification

- [ ] Add the new suites to F1 as each feature lands. Use the existing audio teardown helper in headless scripts. Check live rendering and audio separately. Keep timing-sensitive dialogue tests in real time.
- [ ] Run `./build.sh --all --debug`, then release exports on a configured machine with local signing. Launch each exported build from outside the source tree. Check offline assets, menu, intro/skip, save and resume, the final transmission, credits and quit. Record OS, hardware, version and commit for Linux x86-64, Windows x86-64 and Android ARM64.
- [ ] Update the README controls, validation commands, shipping features and next milestones. Refresh episode implementation notes, voice inventory, agreed story changes and progress checklist. Update public references to tuning, the shortwave receiver and the notebook in the landing page and development notes when the playable build changes. Keep the web dial clearly labeled as a demo if retained. Review for spoilers and run `node --test tests/landing_page_check.mjs`. Keep distribution a separate decision.

## Verification and handoff

Run [the test runner](../tools/test.sh) after each playable change and register new suites when they exist. Preserve the old [test log](CHAPTER1_PROGRESS.md#registro-de-pruebas). Passing R2d checks establish a baseline only.

| Journey | Choices and interruptions | Evidence to collect |
|---|---|---|
| A · First play | Full intro, hall, no optional clues | Motive, successful rescue setup, time to passage and credits, hints used |
| B · Curious player | Skip intro, workshop shortcut, early study and portrait, return to yard | One recap, no premature transcript, reversible inspection, same destination |
| C · Interruptions | Cut 01, last phrase of 02, rush past 04, leave tape 05, reload before 06 and during 07 | Correct retry, no stale captions, stuck camera or duplicate completion |
| D · Evidence | Inspect the lab in different orders, only read the notebook afterward or omit it | Identify the forged reply and the sender from required evidence alone |
| E · Accessibility | Mute audio, maximize text, disable motion and flashes, remap interaction | Distinguish phone, radio, cassette and monitor by captions and visual cues |
| F · Devices | Disconnect controller, background phone, resume and upgrade | No stuck actions, lost settings, lost checkpoint or keyboard-only screen |
| G · Completion | Skip credits, return to menu and replay | Fresh state, no recordings, old messages or pending cues inherited |

### Performance and visual review

1. Use [graphics_poses.gd](../tools/graphics_poses.gd) and the capture tool for default, `--powered`, `--arrival` and `--arrival --powered`. Compare flashlight off/on at Low, Medium and High with fixed seed, storm phase, brightness and resolution. Add the upstairs landing, receiver, documents, breaker, recorders and lab.
2. Compare unchanged poses with the F2 baseline on the same adapter. Investigate repeatable increases above 5% in median p95 frame time across three runs as a proposed threshold. Report new locations separately. Check dark routes, glare on paper, shadow leaks between floors and readability at low settings.
3. Reduce decorative effects first if over budget. Preserve critical lighting, evidence detail, readable captions and intelligible speech on every preset.

### First-play evidence

Observe an unassisted run at 0.2 and fresh players at 0.5. Use the [narrative questions](CHAPTER1_NARRATIVE_PLAN.md#validación-narrativa) after each run. Log build, device, route, minutes, first stall, hints, missed evidence and intervention in the [checklist](CHAPTER1_PROGRESS.md). Separate human observation, listening, rendering, device and automated evidence.

**Proposed release criteria.** All required journeys finish with no known progression or save-loss defect. Aim for at least four of five fresh players across input types, including a muted run, to explain the delayed call, forged reply and caller's motive without coaching. Treat repeated misunderstandings as design feedback and retest them.
