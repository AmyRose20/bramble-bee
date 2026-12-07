# 🐝 Bramble Bee

A small 2D arcade game for Android, built with **Godot 4** and **GDScript**.

Fly a bee through an Irish hedgerow, hop between leaf platforms and collect every flower to finish the level.

> **Status:** In closed testing on Google Play. Public release planned for early 2027.

## About

Bramble Bee is a portfolio project and my first game. The idea was inspired by the bee arcade minigame in *GTA: San Andreas*, reimagined as an original game with its own name, artwork and levels. Not affiliated with or endorsed by Rockstar Games.

## Features so far

- Gravity-based flying with a thrust button, and quick recovery when you press Fly while falling
- On-screen touch controls with multi-touch (fly and steer at the same time)
- One-way leaf platforms: fly up through them, land on top
- Collectable flowers with a live counter
- "Level complete" when every flower is collected
- Bramble hazards that cost a life and send the bee back to the start
- 3 lives shown as hearts, with a short flashing safe period after each hit
- Game over with a quick restart
- Patrolling wasp enemy with adjustable speed and patrol distance (introduced from Level 3)
- Title screen, pause menu, level complete and game over screens
- Star rating (1–3 stars based on lives left) with time and flower stats
- Shared UI theme so every button and panel matches
- 10 levels with a rising difficulty curve, from a one-screen tutorial to a four-screen finale
- Scrolling camera that follows the bee through taller levels
- Progress saved on the device: unlocked levels, best stars and best times
- Levels screen showing stars earned, with locked levels greyed out
- Touch zones around the on-screen buttons, so near-misses still count
- Controls stay pinned to the bottom on any phone screen size
- Tested on a real Android phone
- Score system: points for flowers, lives left and finishing quickly, with personal bests saved per level
- Redesigned HUD with a flowers progress bar
- Redesigned level complete card with stat boxes, a score box and "New best!"
- Animated bee and wasps, with wings that rest when the bee lands on a leaf
- Parallax scrolling backgrounds with drifting clouds, hills and a sun
- Floating pink flowers that gently bob in mid-air
- Sound effects for collecting, getting hit, game over and level complete
- Mute button on the title screen that remembers your choice
- Custom app icon, including adaptive icons for modern Android phones

## Controls

| Action | Phone | PC (for testing) |
|---|---|---|
| Move left | ◀ button | Left arrow / A |
| Move right | ▶ button | Right arrow / D |
| Fly | Yellow Fly button | Space / Up arrow |
On phones, each button has a large invisible touch zone: the left half of the bottom strip steers, the right half flies.

## Roadmap

### Phase 1: Build the game
- [x] Part 1: Project setup
- [x] Part 2: The bee flies
- [x] Part 3: Leaves and flowers
- [x] Part 4: Brambles and lives
- [x] Part 5: The wasp
- [x] Part 6: Screens (title, HUD, pause, level complete, game over)
- [x] Part 7: Ten levels and saving progress
- [x] Part 8: Art and sound
- [x] Part 9: Upload for closed testing

### Phase 2: Testing and launch
- [ ] Part 10: Closed testing (14 days)
- [ ] Part 11: Fixes from tester feedback
- [ ] Part 12: Store listing and launch on Google Play
- [ ] Part 13: README polish, screenshots and demo video

## Tech

- **Engine:** Godot 4.7 (Compatibility renderer, portrait 720×1280)
- **Language:** GDScript
- **Platform:** Android

## Running it locally

1. Install [Godot 4.7](https://godotengine.org/download) (standard version, not .NET).
2. Clone this repo and open the folder in Godot's Project Manager.
3. Press **F5** to play on your PC.

To run on an Android phone, set the Java and Android SDK paths in **Editor → Editor Settings → Export → Android**, enable USB or wireless debugging on the phone, and use **Remote Deploy**.

## Privacy

Bramble Bee collects no personal data. Progress, scores and the sound setting are saved only on your device. Read the full [privacy policy](https://amyrose20.github.io/bramble-bee/privacy-policy.html).

## Author

Amy McNabb · [GitHub](https://github.com/AmyRose20)
