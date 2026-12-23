# The Last Frequency · Episode 1 implementation plan

**Proposed work for versions 0.2–0.6** · Based on the 0.1 prototype at `8a0d033`, reviewed 18 December 2026. Contains story spoilers. Checkboxes track implementation progress.

**First playable goal** — Restore power, find 88.7 MHz by ear or by reading, hear three knocks and breaking glass over the radio, then hear the same sequence in the house. A player with sound muted should recognize the prediction too.

**Episode goal** — In an unassisted first playthrough of roughly 20–30 minutes, players can explain why Brian returned, what his parents investigated and how they know the signal anticipated an event. Keep the woman's identity, the parents' fate and the origin of the warning open. Measure the time before adding more puzzles.

Use the [implementation notes](CHAPTER1_IMPLEMENTATION.md) for current behavior, the [episode checklist](CHAPTER1_PROGRESS.md) for narrative sign-off and playtest evidence, and this document for engineering order. The [story bible](../STORY_BIBLE_LA_ULTIMA_FRECUENCIA.md), [voice guide](../VOICES.md) and [graphics plan](../PERFORMANCE_OPTIMIZATION_PLAN.md) constrain the work.

## Current handoff · 23 December 2026

**Next step — [R3 · Two discovery routes](#r3).** R2 is complete. The [receiver](#r2d) mixes static, hum and filtered speech and follows each caption cue on the audio clock. Reading the study notebook is still required. Start R3 by reviewing the free-tuning proposal against the story bible and the narrative plan.

The workshop shortcut, six doors, six windows, expanded note views, PBR imports and first-frame intro skip are covered by the [episode checklist](CHAPTER1_PROGRESS.md). The two automated walkthroughs use different paths through the house. Both read the notebook. Neither substitutes for the unassisted playtest or a listening review. The cabinet hint still needs its [voice take](../VOICES.md).

All 16 Godot suites passed from a clean import with R2d. The [dial checks](../tests/radio_check.gd) also passed at 30, 60, 120 and 144 fixed FPS. [Radio audio](../tests/radio_audio_check.gd) checks cue timing and pause in real time with Master audible and muted. [U1 and U2](#release) cover graphics settings and some Android controls. The [test log](CHAPTER1_PROGRESS.md#registro-de-pruebas) distinguishes simulated touches from device testing. Recheck performance against the [Foundation baseline](FOUNDATION_VALIDATION.md) with the current materials and presets.

## Delivery order

Each ID is a reviewable change or a small sequence of pull requests. Estimates are planning ranges in **person-days** for one developer familiar with Godot, including tests and a first polish pass. They assume existing art tools and available recording talent. Allow separate time for scheduling actors and testers, obtaining devices and revising the game after playtests. Re-estimate after 0.2.

| Milestone | Work and dependencies | Playable result | Estimate |
|---|---|---|---:|
| [Foundation](#foundation) | F1–F3. F2 and F3 can proceed independently after F1. | Repeatable checks, credible benchmarks, unchanged chapter | 4–7 |
| [0.2 · Radio](#radio) | R1–R4 after F3. Prepare temporary station cues for R2. | Two discovery routes, physical receiver and one complete prediction | 7–12 |
| [0.3 · House](#house) | H1–H4 after R4. Visual work can start after F2. | Inspectable clues, changes on revisits, weather and sound pass | 10–16 |
| [0.4 · Power and evidence](#power) | P1–P3 after H1 and R4. Prototype the circuit puzzle earlier on paper. | Reversible power puzzle, research log, resumable chapter | 7–12 |
| [0.5 · Basement](#basement) | B1–B3 after P1. Block out the space once F3 lands. | Walkable finale, father's tape, credits and exit | 8–14 |
| [0.6 · Controls and release](#release) | U1–U4 build on R1. Start device checks at F1 and verify the full route after B3. | Keyboard, gamepad and touch completion, tuned builds | 9–16 |

Total working estimate **45–77 person-days**. The first decision point is the 0.2 playtest. If players miss the connection between the two sounds, adjust the staging before producing the other anomalies. Keep each milestone playable with the existing ending until B3 replaces it.

<a id="foundation"></a>

## Foundation · Keep a working baseline

See the [Foundation validation report](FOUNDATION_VALIDATION.md) for the automated route, test isolation checks, GPU baseline and comparison with the original chapter. The first human playtest is still open.

### F1 · Isolate tests and run them on pull requests

- [x] Add `tools/test.sh` with a configurable Godot executable, explicit suite list, timeouts, nonzero failure status and a separate log for each test. Import the project once in a fresh checkout. Use disposable user data per run, including for captures and benchmarks. On Linux set `XDG_DATA_HOME` before launching Godot. Keep reports outside the disposable directory.
- [x] Protect direct tool invocations too. Route settings writes for test and capture modes to a temporary config path before the Settings autoload reads or writes. Cover the resets in [graphics_check.gd](../tests/graphics_check.gd) and [capture_graphics.gd](../tools/capture_graphics.gd). P3 covers checkpoint isolation when saves are introduced. Seed a non-default profile, run tools successfully and interrupt a run, then compare the original files byte for byte.
- [x] Add `.github/workflows/game-checks.yml` for pull requests and pushes to main. Pin the tested Godot 4.8 release, use a clean import, run the [documented suites](../README.md#validation) and publish failure logs. Run `intro_voice_check` in real time and the others at fixed 60 FPS. Fail on script errors even if the process exits successfully. Keep the existing Pages deployment separate.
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

## 0.2 · Investigate the signal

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

Keep each step playable and commit it separately. Run `tools/test.sh radio radio_audio foundation chapter_one route` after changes to the dial.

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

| Dial reading | Proposed content | Source and purpose |
|---|---|---|
| 87.5 MHz | Static and low hum | Teach the weak end of the scale |
| 87.9 MHz | Distant conversation | Fragment of the parents' experiment, indistinct words |
| 88.2 MHz | Three knocks followed by breaking glass | Early opportunity to hear the complete prediction |
| 88.5 MHz | A woman whispers Brian's name | Playable excerpt from the incoming call |
| 88.7 MHz | Clear instruction about the family photo | Playable `radio_call.wav`, advances the chapter |
| 89.1 MHz | Father's recording | Short excerpt of the later tape, with the same room tone |
| 89.8 MHz | Brian speaks before he says the line | Playable excerpt from `stairs.wav` until the B2 recording |

Only 88.5, 88.7 and 89.8 MHz have playable clips today. The other rows describe planned content. Use the matching recordings for the R4 prediction and B2 voices.

<a id="r3"></a>

### R3 · Make both discovery routes work

- [ ] Propose the free-tuning change in story bible §9 and the [narrative plan](CHAPTER1_NARRATIVE_PLAN.md). The current notebook gives the answer and unlocks the control. Allow tuning after the first warning with study power. Update the interaction handler, `radio_tuning_unlocked`, [transmission requirements](../resources/transmissions/chapter_one_call.tres) and objective selection together.
- [ ] If Brian reads first, keep the two handwriting samples and matching 03:17 readings. If he tunes first, let him recognize both parents' marks on the receiver's calibration strip. Use a short alternate thought and caption. Never reference a notebook he has not read. After a successful lock, route hints to the photograph regardless of reading order.
- [ ] Record a successful call once. Allow the player to review its text or tune for optional fragments later. Do not repeat the revelation or revoke access when the notebook is read late. If the power cuts before a required line finishes, make that line available again.

### R4 · Deliver the prediction in the house

- [ ] Author one recognizable rhythm and one glass break. Reuse the same timing and recordings through a filtered radio mix and later as dry spatial sounds. Track the sequence as `unheard → preview_complete → waiting_for_hall → knocks_played → glass_broken`. Mark each beat only when delivered.
- [ ] If the player skipped 88.2 or left halfway through it, play the full preview at 88.7 before the photo instruction. Once the required call finishes, arm the real event. On returning through the hall, briefly quiet the storm, play the three knocks at the entrance, then break a visible glass in the kitchen. Leave shards at the source. Give both versions timed, source-specific captions.
- [ ] Queue the event if speech or inspection is active. If Brian already crossed the trigger, deliver it at the next safe moment on the direct route. Do not require entering the kitchen. Avoid competing thunder, random creaks or a second trigger on backtracking. Give required beats time to finish before the ending.

**0.2 exit test** — Extend [radio checks](../tests/radio_check.gd) and add `prediction_check.gd`. Send actual input events through the 12 steps from 87.5 to 88.7, sweep past it, reverse, close and reopen. Complete both routes with the prediction heard, missed and interrupted. Verify one photo unlock, one matching sequence, persistent shards, no stale hints, and equivalent information with sound muted. Ask a fresh player what they heard twice before explaining the mechanic.

<a id="house"></a>

## 0.3 · Let players investigate a changing house

### H1 · Inspect and return objects

- [ ] Evolve [photo_view.tscn](../scenes/interactables/photo_view.tscn) into a reusable inspector with an isolated preview, bounded zoom, rotation, flip, reset, readable transcript and return. Give each item front/back artwork or a preview mesh, captions and optional discovery callbacks. Manipulate the preview so the world object and collider stay put.
- [ ] Migrate the family and river photos first. Preserve the blue-ink comparison in either order. After the call, separate flipping the print from confirming *Mover el marco*. Cancel leaves the frame and collision intact. Confirm moves the frame and exposes the button only once.
- [ ] Add the photograph backs, a childhood drawing and one familiar mark Brian remembers from the house. Use the mark to suggest where to press. Make this association optional. Add an accessible text equivalent for handwriting and marks. Reuse the inspector for the experiment log, fuse label and tape sleeve.

**Pass when** a player can inspect both faces in either order, return, revisit after restoring power and still finish without inspecting the optional objects. Test zoom at both limits, menu interruption, rapid input and leaving the scene mid-inspection.

### H2 · Stage environmental clues and revisits

Use a small event list keyed by discovery, room entry and visibility. Store event IDs in chapter state. Apply the resulting room state on reload without replaying its sound or animation. Keep one major cue active at a time.

| Place and trigger | World change | Implementation and fallback |
|---|---|---|
| Entry before power | Both sets of keys, calendar with interrupted routine, worn family belongings | Keep existing keys. Add a marked appointment without fixing an unresolved story date. |
| Entry after first warning | Clock starts at 03:17, advances briefly, later returns to 03:17 after the signal | Pivot hands around the center. Inspection text follows the actual reading. Defer changes during inspection. |
| Kitchen on a return visit | Cold meal for two, displaced chair, cup near the edge, later a broken glass | Move the chair once while out of sight and the destination is clear. Move its collider with it. Keep the glass intact until R4. |
| Study after tuning | Notes in two hands, worn dial marks and a desk drawer left ajar | Leave a clear approach to the notebook and radio. Keep documents short. |
| Hall revisited | A different angle reveals existing blue ink on the photographs | Change light or framing while out of view. Preserve both original prints and the evidence in the inspector. |
| Window during a later storm | A fleeting human-shaped shadow in a flash | Use an exterior branch or coat silhouette, visible for one eligible storm beat. Skip entirely when flashes are disabled. |
| Optional return to entry | Disconnected phone rings once | Defer until the prediction resolves. Silence it on interaction and suppress it during essential dialogue. |

The channel carries audio. Give each visual anomaly a physical explanation and keep it independent of puzzle completion. Check visibility from the active camera, including the inspection and reveal cameras. Defer a change if a player or door occupies the target space.

### H3 · Make weather and wear visible

- [ ] In [arrival.gd](../scripts/world/arrival.gd), add sparse shallow puddles along the stone path, masked wet roughness on timber and stone, and subtle reflected sky and porch light. Reuse existing probes where supported. Use material highlights on Low. Keep collision and step-surface classification unchanged.
- [ ] Drive crown and grass vertex movement from the pause-aware clock in [storm.gd](../scripts/world/storm.gd). Anchor roots, vary phase across the existing MultiMesh instances and share gust intensity with rain. Expand bounds for maximum sway so trees do not pop at the edge of the view.
- [ ] Add sparse dust motes inside the flashlight cone. Fade them near walls and in daylight, and stop emission outdoors or when the light is off. Retain the existing beam on Low, use a small particle budget on Medium and combine particles with volumetric fog on High.
- [ ] Extend `tools/generate_graphics_assets.py` and shared materials for peeling paint, moisture at window bases, scratches near handles and chipped furniture edges. Use a few reusable wear masks or atlases. Keep normal maps, roughness, UV scale, texture compression and batching intact.
- [ ] Build on the kitchen-to-hall light sequence. Animate fixture emission with actual light energy, relay clicks and a short settling period. Keep moonlight independent of breaker state. Provide a steady transition with reduced flashes. P1 will drive the same functions per circuit.

### H4 · Place sounds in rooms

- [ ] Derive the listener's room from the shared layout. Blend short wood-room, brighter kitchen and longer stone-stair/basement reverbs at thresholds. Route spatial effects through room sends. Keep thoughts and essential speech intelligible.
- [ ] Extend the front door's existing rain mix with a low-pass filter and attenuation based on door angle, room separation and distance. Use known openings for interior paths. Test inside, outside and halfway through the doorway. Avoid filtering the same sound twice.
- [ ] Add a quiet electrical hum at powered equipment. Schedule a separate floorboard creak from the last room Brian left. Suppress it while the prediction or dialogue is pending. Trigger restrained breathing after a disturbance, then decay to silence. Keep camera motion and breathing audio independently controllable.
- [ ] Create a brief deliberate silence before the real knocks and the final return signal. Fade weather, creaks, breathing and hum down and back up, preserving user volume ratios. Restore the mix on pause/resume, cancellation, scene change and checkpoint load.

**0.3 exit test** — Add `inspection_check.gd`, extend storm and house checks, and compare fixed captures with each effect toggled. Complete a direct run and a backtracking run. Check for blocked paths, visible furniture jumps, repeated events, clipped captions and stale sounds. Review one headphone run, one speaker run and one muted run. Record real GPU impact per effect.

<a id="power"></a>

## 0.4 · Restore power, read the evidence and resume

### P1 · Make the electrical puzzle reversible

- [ ] Keep the spare fuse and kitchen cabinet. Installing the fuse powers the board and its labels. Replace the four decorative slots with three named toggles and a two-circuit meter. Give the board its own clear, readable close-up. A third selection explains capacity and preserves the active pair. Always allow switching a circuit off.
- [ ] Separate `fuse_installed`, active circuits and permanent discoveries. For the first repair, guide the player to the Study feed. The first time it becomes live, play the warning and reveal once. After that, losing power closes the tuner safely. Restoring it resumes access without repeating the warning.
- [ ] Use the proposed pairings below. Make the choice matter by requiring a switch from Study to Service after discovering the button. Supply a labeled hint at the relay and a power-independent path back to the board. Keep the flashlight, cabinet and front door usable under every combination.

| Circuit | What it powers | What remains possible when off |
|---|---|---|
| A · Casa | Kitchen, entry, hall, porch and the frame's release relay | Walk, read labels, move the frame, find the button |
| B · Estudio | Study lighting and receiver | Inspect the desk and review a previously found clue |
| C · Servicio | Hidden panel motor, stairs and basement equipment | Return up the stairs and correct the board |

**Solution** — A+B supplies comfortable exploration and tuning. B+C permits tuning in a dark house. A+C energizes both halves of the hidden release. A failed button press identifies the missing feed. Latch the opening mechanically once the panel clears. Never close it on Brian. If C is off downstairs, show the route back to the board and leave the tape available for a later attempt.

**Test** all eight switch combinations, including rejection of the third active circuit, starting from each valid pair. Cut study power before and after tuning. Restore power after an incomplete call. Toggle feeds after opening the panel. Verify no duplicate warnings, trapped player, lost evidence or inaccessible control.

### P2 · Turn the notebook into an experiment log

- [ ] Create two short entries in distinct handwriting, a failed measurement and a margin correction. Show the corresponding dial scale and repeated 03:17 readings. Let players infer the shared 88.7 mark, with a legible transcript and the current explicit frequency hint as a fallback.
- [ ] Distinguish a visit in darkness, recognizing handwriting and actually reading the figures. Use light from the study fixture or a deliberately aimed flashlight for the detailed view. Keep tuning available without reading. Preserve discovery after power changes.
- [ ] Update the hint table for missing circuits, an unpowered receiver, the exposed button and an unpowered tape deck. Use knowledge Brian has actually acquired. Reset the next hint only when the relevant objective changes. Repeated toggle presses must not replay completed thoughts.

**Pass when** one fresh player deduces the dial from the log, a second finds it by experimentation and both can explain who was investigating. Check large text, muted audio and finding the log before the fuse.

### P3 · Save stable checkpoints

- [ ] Add a versioned single-slot save under `user://`, separate from settings. Save at safe points after first entry/recap, first warning, successful call with prediction queued, completed knocks, glass break, frame displacement and panel opening. Add basement arrival in B1. Commit only when a cue, inspection or movement sequence has reached a stable boundary.
- [ ] Store a named safe spawn and facing, flashlight, door state, circuit mask, discoveries, dial, heard station IDs, prediction stage, persistent room changes, hint progress and completion. Exclude live nodes, tweens, audio positions and arbitrary player coordinates. Save a pending required event at a restartable boundary. A loaded game must neither skip the next sound nor play an already completed one.
- [ ] Write a temporary file, validate it and replace the slot while retaining a last-good backup. Reject impossible combinations and unknown future versions with a readable recovery message. Keep the previous slot until a confirmed new game reaches a valid checkpoint. On completion, mark the run finished and offer a clearly labeled replay option.
- [ ] Add *Continuar partida* to [main_menu.gd](../scripts/menu/main_menu.gd) for valid unfinished runs. Rebuild the connected scene, apply state before guidance or triggers start, then enable input. Clear pending intro recap, stale focus and modal locks. Handle backgrounding on Android by preserving the latest stable snapshot.

**0.4 exit test** — Add `circuits_check.gd` and `checkpoint_check.gd`. Round-trip every checkpoint in a fresh process, including a pending prediction, a displaced frame and a dark study. Test a truncated file, interrupted write, obsolete version, absent slot, two successive new games and unchanged settings.

<a id="basement"></a>

## 0.5 · Finish the descent

### B1 · Build the basement in the connected level

- [ ] Extend the service stairs to a small equipment room. Block out the route with a clear landing, desk, recorder, transmitter, cable runs and return path. Check headroom, slopes, sight lines, interaction reach and shadow leaks before art. Keep the ground shell clear of the descent.
- [ ] Update the service end wall, perimeter guards, floor and ceiling, layout bounds, height-aware room detection, fall recovery and footstep surfaces together. The current service floor limit is −0.95 m. Test overlapping floors in X/Z using height so the player cannot recover into a room above.
- [ ] Add a separate basement scene instanced into the same level. Batch fixed equipment and leave tape reels, switches, lamps and the indicator dynamic. Connect C to basement lighting and sound. Add capture poses at the stair turn, room entrance and recorder, plus a safe checkpoint before interacting.

**Pass when** the player can descend and return twice with recovery guards disabled, then recover safely from a deliberate fall with them enabled. Check there is no shortcut through the yard, overhead slab, closed panel or outer wall.

### B2 · Produce the tape and matching fragments

- [ ] Draft a short recording in which the father describes a failed attempt to shut the equipment down. Establish what both parents investigated, leave their fate unresolved and avoid explaining the whole phenomenon. Make the tape playable with one clear action and caption each speaker neutrally.
- [ ] Prepare a recording list for the father, the interrupted call's continuation, Brian's later line, the alternate direct-tuning thought, power hints and the voice below. The voice guide currently covers Brian and the woman. Choose a distinct authorized voice for the father. Record the full takes first. Derive 87.9, 88.5, 89.1 and 89.8 from the corresponding performances.
- [ ] Keep radio degradation in the mix. Follow [VOICES.md](../VOICES.md) for offline mono WAV format, loudness, true peak and import metadata. Record actual cue times, subtitles, asset paths, speaker source and replay policy. Listen against storm, static and silence. Keep all essential text available without spoken audio.

### B3 · Move the episode ending downstairs

Propose updating story bible §9 and the episode script before changing the ending. Today the stair interaction ends the chapter with a text card. Preserve the existing warning as a transition and move completion to the last transmission.

| Beat | Presentation | State and interruption handling |
|---|---|---|
| Panel opens | Keep «Ya no podemos apagarla» on the panel. | Preserve the note for review. Finish opening before saving. |
| Stair landing | Call from below, a pause, then «No deberías haber vuelto» from behind Brian. | Trigger once. Keep the stairs playable and show directional captions. |
| Recorder | Player starts the father's tape. Reels turn, meter moves, room goes quiet. | Pause freezes the sequence. Leaving before completion permits replay. |
| Original message | Reuse the interrupted phone message and let it finish with «…no me contestes». | Keep this continuation exclusive to the basement, including after skipping the intro. |
| Return signal | Illuminate *TRANSMITIENDO*. Play Brian's line over the receiver just before he speaks it in the room. | Use the same take as the 89.8 fragment. Keep the speaker label neutral until the match is audible. |
| Cut and credits | Fade after the response, show credits, then offer menu and quit. | Set completion once. Preserve pause and focus. Allow skipping credits without returning to disabled gameplay. |

**0.5 exit test** — Extend `house_check.gd`, `chapter_one_check.gd` and `ux_regressions_check.gd`. Test full and skipped introductions, arrival without power, tape interruption, resume before the tape, backtracking, pausing at each beat, credits skip, menu return and a new game. Verify captions against real playback and test with no audio.

<a id="release"></a>

## 0.6 · Controls, accessibility and release

### U1 · Share settings and support keyboard and gamepad

- [x] Share [advanced graphics controls](../scripts/menu/graphics_controls.gd) between the main and pause menus. Persist custom options and reset them by reselecting a preset. [Menu checks](../tests/phase1_check.gd) cover both menus and [graphics checks](../tests/graphics_check.gd) verify the three relief modes.
- [ ] Reuse one settings panel and binding controller from both main and pause menus. Version the config in [settings.gd](../scripts/settings.gd). Migrate existing version 2 preferences without resetting quality, render scale or VSync. Validate values, show previews and provide per-section resets.
- [ ] Expose mouse sensitivity and base FOV in [player_camera.gd](../scripts/player/player_camera.gd). Preserve the current defaults of 0.002 and 75°. Apply sprint offsets relative to the selected FOV. Restore that FOV after the receiver reveal. Add stick sensitivity and dead zone. Use frame-rate-independent right-stick look and preserve analog movement magnitude.
- [ ] Add remapping with conflict resolution, cancel, reset and a guaranteed way back to menus. Update the HUD, tutorials, photos, tuner and board when the active device changes. Map left stick to movement, right stick to look, stick press to sprint, face buttons to interact/cancel/flashlight, shoulders to tune or flip, triggers to zoom and Start to pause. Support focus navigation, hot-plug and disconnect while moving.
- [ ] Add independent camera bob/roll, camera shake and lightning intensity controls, including zero flashes. Migrate the existing motion-off preference to reduced effects without silently increasing flashes. Apply the setting to storm, power flicker and reveal sequences. Keep cues readable at zero motion.
- [ ] Add subtitle size and background opacity previews. Share styles across intro, HUD, receiver, inspector, tape and ending. Repaginate long text at large sizes. Expose Dialogue, Ambience and Effects sliders, with independent mute, sample playback and persisted levels. Include a breathing toggle.

**Pass when** new and migrated profiles agree between both menus after restart. Complete the chapter keyboard/mouse-only and controller-only. Verify maximal text at 960×540, 1280×720 and a wide phone aspect ratio, including paused captions and no overlapping prompts.

### U2 · Make the APK playable with touch alone

- [x] Add the [Android overlay](../scripts/player/mobile_controls.gd) with a left stick, right-side look, interaction and flashlight buttons. Check each input with [simulated touches](../tests/mobile_controls_check.gd).
- [ ] Add sprint and pause. Verify simultaneous movement, looking and use on a device. Respect safe areas and avoid covering subtitles or the reticle.
- [x] Hide exploration controls during close-ups. Drag the receiver knob or scale with one finger and tap **Cerrar** to return. [Radio checks](../tests/radio_check.gd) simulate cancellation and a second finger.
- [ ] Add drag rotation, pinch zoom, flip, confirm and return for inspections. Add precise ±0.1 MHz buttons to the receiver. Make circuit toggles, tape controls, skip, credits and menus tappable. Route gestures through R1 actions. Suppress duplicate emulated mouse actions.
- [ ] Release all held actions on touch cancellation, focus loss, device changes and backgrounding. Android Back dismisses the current modal or opens pause. On resume, restore focus and the current input layer without a jump in aim. Keep hardware keyboard and controller usable on phones.

**Pass when** a tester can go from fresh install to credits using only touch. Hold movement while looking, use the door, retune both ways, cancel the frame, change circuits, suspend during a sequence and return to the menu. Test at least two screen shapes, including a cutout.

### U3 · Tune graphics and verify package identity

- [ ] Preserve Forward+ and the existing desktop quality profiles. Start Android testing with a first-run battery preset based on Low at 75% scale and a balanced preset based on Medium at 75%. Offer 50% and native scale. Tune rain count, dust, wind and shadow costs on hardware. Preserve explicit player choices. Hide desktop window and fullscreen controls where irrelevant.
- [ ] On a representative lower-end and mid-range ARM64 phone, measure a 15-minute loop through yard, powered house, effects and basement. Record frame pacing, heat-related slowdown, memory pressure and readability. Proposed minimum on the lower device is 30 FPS sustained, with p95 near 33.3 ms. Revisit the preset if it fails. Keep clue visibility independent of shadows and particle count.
- [ ] Review the Android application ID in [the sample preset](../tools/export_presets.cfg.example). It currently ends in `thelastfrequenct`. Check distribution history before changing it. If unpublished, confirm the intended namespace and correct the typo to `thelastfrequency` in the template and local preset. If already distributed, preserve the existing ID for updates and document the decision.
- [x] Verify that [build.sh](../build.sh) preserves local presets and respects existing [signing settings](../README.md#android-release-signing). Check the APK's ID, version, architecture and certificate. See the [test log](CHAPTER1_PROGRESS.md#registro-de-pruebas).
- [ ] Test a clean install on ARM64. Verify an upgrade between two builds signed with the same key, preserving an existing checkpoint and customized preferences.

### U4 · Release verification

- [ ] Add the new suites to F1 as each feature lands. Use the existing audio teardown helper in headless scripts. Check live rendering and audio separately. Keep timing-sensitive dialogue tests in real time.
- [ ] Run `./build.sh --all --debug`, then release exports on a configured machine with local signing. Launch each exported build from outside the source tree. Check offline assets, menu, intro/skip, save and resume, the final transmission, credits and quit. Record OS, hardware, version and commit for Linux x86-64, Windows x86-64 and Android ARM64.
- [ ] Update the README controls, validation commands, shipping features and next milestones. Refresh episode implementation notes, voice inventory, agreed story changes and progress checklist. Align any public landing-page claims with shipped behavior and run `node --test tests/landing_page_check.mjs`. Keep distribution a separate decision.

## Verification and handoff

### Test matrix

Use at least these journeys. Repeat each affected journey after fixing a progression issue. A script that assigns the target frequency directly can test state transitions, but also exercise the actual controls.

| Run | Choices and interruptions | Evidence to collect |
|---|---|---|
| A · First play | Watch intro, read notebook, tune directly, skip optional props | No external help, prediction plays in order, time to credits and hints used |
| B · Curious player | Skip intro, examine both photos early, tune before reading, revisit yard | One recap, correct alternate thought, optional clues remain available |
| C · Disruptions | Interrupt preview, reverse dial, sprint into hall, pause during knocks, reload | No missing glass, duplicate event, locked camera or stalled objective |
| D · Power | Try every pair, cut study power after lock, return upstairs from a dark basement | Open passage stays safe, board reachable, no repeated warning |
| E · Accessibility | Mute audio, maximize text, turn off motion and flashes, remap interaction | Every required clue is legible and every prompt matches its action |
| F · Devices | Controller disconnect, phone background/resume, fresh install and upgrade | No stuck actions, lost save or keyboard-only screen |
| G · Completion | Skip credits, return to menu, restart, play a second time | No inherited flags, voices, pending recap or leftover UI |

### Performance and visual review

1. Use [graphics_poses.gd](../tools/graphics_poses.gd) and the capture tool with four separate output folders for default, `--powered`, `--arrival` and `--arrival --powered`. Capture flashlight off/on at Low, Medium and High. Add close-ups of the dial, photos, glass, board and basement. Keep seed, storm phase, camera, brightness and resolution fixed for comparisons.
2. Compare with the F2 baseline on the same adapter. Investigate a repeatable increase above 5% in median p95 frame time across three runs on unchanged poses. Treat that percentage as a proposed review threshold. Report new locations separately. Inspect dark routes for navigation, wet surfaces for glare and light leaks, and shadows for lost clues.
3. If effects exceed the budget, reduce dust, wind detail, reflection updates and decorative lights first. Retest after each change. Keep core reception, captions, interaction feedback and the prediction on every preset.

### First-play evidence

Observe a baseline run, another after 0.2 and fresh players after 0.5. For the release candidate, aim for five unassisted first plays across input types, including a muted run. Log build, device, route, minutes, first stall, hints, missed clues and any intervention in the [episode checklist](CHAPTER1_PROGRESS.md). Ask afterward what brought Brian back, what his parents were doing, and which event the player recognized. Avoid suggesting answers.

**Proposed release criteria** — All required journeys finish, no known progression or save-loss defect remains, and at least four of five first-time testers can explain the investigation and recognize the prediction without coaching. Treat a small sample as design feedback. Review any repeated stall even when most players finish. Record unresolved issues and the next change to test.
