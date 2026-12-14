# Scream Shift — Evaluation Study Guide

Line numbers refer to `ScreamShift.cpp` as of commit `ff6d6da`. If you edit the file, they shift: search for the code text instead.

---

## 1. How to study 1,486 lines

You don't need to memorise 1,486 lines. You need to know **where things are** and **what each number controls**. About 70% of the file is drawing code that repeats one pattern: set a colour, `glBegin`, vertices, `glEnd`.

### Session 1: the skeleton (~150 lines, most important)
Read these in this order and trace one frame:

1. `main` (1457): window, callbacks, timer start.
2. `onTimer` (1398): runs every 16 ms and calls `update(dt)` then `glutPostRedisplay()`.
3. `update` (655): the game state machine (start / play / paused / end).
4. `display` (1359): picks which screen to draw.
5. `drawWorld` (1237): the draw order of the playing screen.

After this session you should be able to answer: *"What happens 60 times a second?"*

### Session 2: game logic (`update*` functions, lines 424–680)
`updatePlayer`, `updateRival`, `updateDoors`, `updateItems`, `resetGame`, `pickItemType`.
These hold almost every number a TA will ask you to change.

### Session 3: models (lines 683–1160)
Don't read every vertex. For each model, know:
- which function draws it,
- which primitives it uses (written in the comment above each function),
- how it animates (which variable moves it).

### Session 4: HUD, screens, input (lines 1160–1456)
`drawHUD`, `drawStartScreen`, `drawEndScreen`, `onKey`, `onMouse`, `updateHover`.

### Session 5: the two "black boxes"
Know **what** they do and **where they're called**. Line-by-line detail matters less.
- **Text** (`stampPass` / `drawText`, 174–237): the stroke font is drawn many times with small offsets to make it thick. The layers are shadow, outline, fill, top colour and shine.
- **Sound** (`Audio`, 240–390): sounds are built at startup as arrays of samples (sine and square waves) and played with `waveOut`. They're triggered by `SND(...)` calls.

### Splitting the work between you two
- Each of you owns half the file at first: one takes logic, the other takes drawing.
- Then **teach each other**. Explaining code out loud is the fastest way to find gaps.
- The brief says both of you must understand everything, so swap halves before the evaluation.

### Drill: practise the TA's requests
1. Pick a request from section 3 and set a 5-minute timer.
2. Make the change, build and run it.
3. Undo it: `git checkout -- ScreamShift.cpp`.

Do every recipe below at least once. Being able to make the change quickly matters more than memorising the answer.

---

## 2. Feature → code map

| Feature | Where | Line |
|---|---|---|
| Window size, scene size | `W`, `H` constants | 55 |
| Floor height | `FLOOR_Y` | 56 |
| Shift length (90 s) | `SHIFT_TIME` | 60 |
| Quota (300 points) | `QUOTA` | 61 |
| Lives (5) | `MAX_LIVES` | 62 |
| Door Station cooldown (10 s) | `STATION_COOLDOWN` | 63 |
| Door warning / open / hold times | `WARN_T`, `OPEN_T`, `HOLD_T` | 64 |
| Power-up duration (6 s) | `POWER_TIME` | 65 |
| Camouflage colour (= wall colour) | `WALL_R/G/B` | 66 |
| Camouflage colour mixing | `col()` | 79 |
| Game reset / start positions | `resetGame` | 448 |
| Guaranteed power-ups (2 of each) | `Sched s[4]` | 462 |
| Item probabilities (laugh 7%…) | `pickItemType` | 478 |
| Door slide / warn / open / close | `updateDoors` | 499 |
| How often doors open | `lerpf(1.45f, 0.45f, pr)` | 536 |
| Player speed, speed boost | `270.f`, `1.75f` | 544 |
| Jump strength | `P.vy = 660` | 550 |
| Gravity | `1750.f` | 552 |
| Screen borders (player) | `clampf(P.x, 32, W - 32)` | 554 |
| Rival speed | `Rv.speed = 95 + 55*progress` | 566 |
| Camouflage cycle | `switch (Rv.camoState)` | 572 |
| Rival push-back | `P.knock = side * 520` | 589 |
| Fall-speed increase over time | `1.35f * progress()` | 596 |
| Base fall speeds per item | `v = 130 / 230 / 150 / 115` | 599 |
| Catching / scoring / power-ups / 2319 | `updateItems` switch | 619–630 |
| Rival stealing | `updateItems` "rival steals" branch | ~632 |
| Wall colour | `wb`, `wt` | 684 |
| Door colours | `DOOR_COL` | 792 |
| Player model | `drawMike` | 885 |
| Rival model | `drawSulley` | 977 |
| Canisters / toxic / power-ups | `drawCanister`, `drawSock`, `drawDuck`, `drawSuitPU`, `drawSpeedPU` | 1047–1140 |
| Falling animations (swing / spin / pulse) | `drawItem` | 1142 |
| HUD | `drawHUD` | 1160 |
| Facing direction (flip) | `glScalef((float)P.dir, 1, 1)` | 1257 (rival: 1245) |
| 2319 flash | `display`, `gAlarm` | 1368 |
| Door hover detection | `updateHover` | 1390 |
| Mouse → scene coordinates (y flip) | `toScene` | 1396 |
| Keys | `setKey`, `onKey`, `onSpecial` | 1410–1431 |
| Door Station click | `onMouse` | 1435 |

---

## 3. Likely TA requests, with ready answers

### "Make the jump higher"
Line 550: `P.vy = 660` → `P.vy = 800`.
Jump height = v² / (2 × gravity) = 660² / 3500 ≈ 124. With 800 it's ≈ 183.
Lowering gravity (line 552, `1750.f`) also makes the jump higher, and floatier.

### "Make the main character invisible"
Option A, always invisible: in `drawWorld` (lines 1256–1260), put the player block inside `if (false) { ... }`.

Option B, toggle with a key. Add a global:
```cpp
static bool gInvisible = false;
```
In `onKey`, before `setKey`:
```cpp
if (tolower(k) == 'i') { gInvisible = !gInvisible; return; }
```
In `drawWorld`, wrap the player block:
```cpp
if (!gInvisible) { /* glPushMatrix ... drawMike ... glPopMatrix */ }
```

Option C, half-transparent (reuses the camouflage trick): set `gCamo = 0.7f;` just before `drawMike(...)` and `gCamo = 0;` after it. The player's parts drawn with `col()` fade into the wall, the same way the rival does.

### "Make the player faster / slower"
Line 544: `270.f`. The speed boost multiplies it by `1.75f` (same line).

### "Give the player more / fewer lives"
Line 62: `MAX_LIVES`. The HUD loop (line 1165) adapts on its own. Each eye is 30 px wide, so more than 5 lives starts to crowd the score text at x = 182.

### "Make the game longer / the quota bigger"
Line 60 `SHIFT_TIME`, line 61 `QUOTA`.

### "Make the doors open more often / items fall faster"
- Doors: line 536, `lerpf(1.45f, 0.45f, pr)` is the wait between doors at the start and at the end of the shift. Smaller numbers mean more often.
- Falling: line 596, `1.35f` is how much faster items fall by the end. Base speeds are on line 599–600.

### "Make the laugh canister worth more / appear more often"
- Value: line 620, `gScore += 50`.
- Chance: line 481, `r < 0.07f` (7%).

### "Make the Door Station recharge faster"
Line 63: `STATION_COOLDOWN`.

### "Make the power-ups last longer"
Line 65: `POWER_TIME`.

### "Make the 2319 alarm last longer"
Line 628: `P.frozen = 1.0f; gAlarm = 1.0f;`. Change both to the same value.
Flash speed: line 1368, `gAlarm * 10` (bigger means faster flashing).

### "Make the rival faster / never camouflage / always camouflaged"
- Speed: line 566.
- Never camouflage: in `resetGame` (line 451) set `Rv.camoTimer = 99999;`.
- Hidden longer: line 574, `Rv.camoTimer = 2.2f`.

### "Make the rival hurt the player"
In `updateRival`, inside the collision `else` branch (line 588), copy the 2319 code from line 628:
```cpp
if (P.suit <= 0 && P.frozen <= 0) { P.lives--; P.frozen = 1.0f; gAlarm = 1.0f; SND(sAlarm); }
```

### "Make the rival stop stealing"
In `updateItems`, delete the `else if (!isToxic(...) ...rx0...)` branch (around line 632).

### "Make the player bigger"
In `drawWorld` line 1257, add `glScalef(1.5f, 1.5f, 1);` after the translate. Then enlarge the hitboxes too:
- `updateItems`: `P.x - 26` / `P.x + 26` / `P.y + 80`
- `updateRival`: `24` / `78`

Mention the hitboxes yourself; it shows you understand that drawing and collision are separate.

### "Add a double jump"
Add `static int gJumps = 0;`. Change line 550 to:
```cpp
if (gJumpQueued && (P.onGround || gJumps < 2)) { P.vy = 660; P.onGround = false; gJumps++; }
```
On landing (line 553), set `gJumps = 0;`. Each new jump counts, so `gJumps < 2` allows one extra jump in the air.

### "Add a 5th door"
Change every `4` that refers to doors:
- `doors[4]` (409)
- `xs[4]` and its loop (452–453); add a 5th x position and space them out
- loops on 501, 533, 1240, 1392
- `DOOR_COL` (792): add a 5th colour

Mind the spacing: doors must be at least `DOOR_W + 30` apart, or they block each other.

### "Change the colour of X"
- Player: first lines of `drawMike` (885), `b0, b1, b2`.
- Rival: first line of `drawSulley`.
- Doors: `DOOR_COL` (792).
- Wall: line 684.
- Clear colour: line 1464.

### "Stop the toxic items from spinning / make them spin faster"
- Spin speed is random per item: `it.spin` in `spawnItem` (~line 494).
- The rotation is applied in `drawItem` with `glRotatef(it.angle, ...)`.

### "Let the player wrap around the screen edges"
Line 554: replace the clamp with:
```cpp
if (P.x < 0) P.x = W; if (P.x > W) P.x = 0;
```

---

## 4. Concept questions to be ready for

- **Why `glPushMatrix` / `glPopMatrix`?** They save and restore the transformation, so one object's translate, rotate or scale doesn't affect the objects drawn after it.
- **How does the flip work?** `glScalef(-1, 1, 1)` mirrors every x coordinate. The models are drawn facing right around x = 0, so scaling by `dir` (+1 or −1) makes them face their direction.
- **Why translate first, then scale?** Transformations apply to the vertices in reverse order. The model is scaled around its own origin (its feet), then moved into place.
- **Why `GLUT_DOUBLE` and `glutSwapBuffers`?** The frame is drawn off-screen and shown all at once, so there's no flicker.
- **What does `dt` do?** Movement is speed × time per frame, so the game runs at the same speed on fast and slow PCs.
- **How does collision work?** Axis-aligned boxes: two boxes overlap if they overlap on both x and y (see line 581).
- **How does the hover work?** The mouse's y is measured from the top of the window, so it's flipped (`toScene`). Then it's checked against each door's rectangle, as in Lab 3.
- **How does camouflage work?** `col()` blends each colour toward the wall colour and lowers its alpha. Blending (`GL_BLEND`) makes the low alpha see-through.
- **How does the game speed up?** `progress()` goes from 0 to 1 over the shift and scales the door timer, the fall speeds and the rival's speed.
- **Primitive counts:** the comment above each model lists its primitives. Know the counts for the rail, floor, doors, player, rival, canister, toxic items, power-ups and HUD.
