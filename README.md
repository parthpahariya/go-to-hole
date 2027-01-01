# Orbit Leap DX

[Play in your browser](https://orbit-leap-dx-pp.aryanpaharia.chatgpt.site) · [Android APK](OrbitLeapDX.apk)

Pilot a spaceship through 20 sectors and reach the glowing **EXIT** before you drift off course. Each sector starts with the ship at rest. Your first thrust sets you moving, and releasing the controls lets you coast. Gravity keeps bending your path even when the engine is off.

## First flight

1. On a phone, turn the screen to landscape. On desktop, click the game if it needs keyboard focus.
2. In **First Slingshot**, thrust diagonally up and right to pass above the purple well. Release to coast and watch how the ship curves.
3. Use short bursts to line up with the exit. Thrust against your direction of travel to slow down. The exit pulls you in at close range.
4. If you crash or drift off the playfield, the sector restarts automatically. Each fresh start gives you 100% fuel.

## Controls

| Action | Keyboard | Touch or mouse |
| --- | --- | --- |
| Thrust | WASD or arrow keys, combine for diagonals | Drag the joystick below the playfield in any direction. Release to coast. |
| Coast | Release the keys | Release the pad |
| Fire the ship’s cannon | Space | Tap FIRE while steering or click FIRE |
| Restart the sector | R | Exit to the map and replay the sector |
| Return to the map | Esc | Tap EXIT below the playfield |
| Choose any sector | Left or right, then Enter | Tap a glowing galaxy |
| Toggle sound effects | — | Tap the gear on the map and switch Sound on or off |
| Return after victory | — | Select SECTOR MAP |

The opening burst forms a spiral, then expands into the sector map. Tap to skip it. Follow the numbered routes or pick any galaxy. The gold ring marks the current sector.

Tap any of the 20 spiral galaxies to fly its sector. You can play them in any order. **EXIT** returns you to the map.

### Ship shop

Tap **Shop** at the top left of the map or press **B**. The shop opens on **Paint**. Tap **Fuel**, **Laser**, or **Ship Design** to change categories. Choose a paint color, engine and laser, then select **Equip** to save them locally. All choices are free. Eco uses 20% less fuel and Ultra uses 40% less. Twin fires two parallel lasers. Spread fires three angled shots. Each mode keeps the three-volley burst.

### Ship design

Tap **Shop** at the top left of the map, then **Ship Design**. Choose Pioneer, Ember, Manta or Phantom and tap **Equip**. Each hull flies and collides the same way. Your choice saves locally.

### Settings

Select **Move Controls** in the map settings. Drag the stick and Fire button to reposition them, then tap **Save**. Reset restores the default layout in the preview. Cancel discards changes.

Tap the top-right gear on the galaxy map. **Sound** switches effects on at full volume or off. **Joystick Sensitivity** sets how far you drag before thrust starts. Choose Low, Normal or High. Changes save locally. Open **How to Play** for a quick guide to steering, firing and clearing sectors.


| Galaxy | Sectors |
| --- | --- |
| Lyra | 1–4 |
| Vela | 5–8 |
| Aurora | 9–12 |
| Nova | 13–16 |
| Sol | 17–20 |


## Ship cannon

Press **Space**, click **FIRE** or tap **FIRE** in any of the 20 sectors. You can shoot before takeoff without moving the ship or using fuel. Hold the control to repeat three-shot bursts after a 0.45-second recharge.

Aim with the ship’s nose. Each laser travels straight along the heading at the moment it fires. Turn during a burst to spread the shots, or keep a steady heading to group them. Rocks and gravity cores block shots. In sectors 4–11, one hit destroys the pursuing alien.

## Fuel and progress

**JET** shows remaining fuel. Continuous thrust costs 14 percentage points per second, giving you just over seven seconds of thrust on a full tank. At zero fuel you can still coast into the exit.

Fuel only decreases during flight. Coasting and gravity assists conserve fuel. Each new attempt starts with a full tank.

**PULL** shows the strength of a nearby gravity well. For a **slingshot**, fly within 46 game pixels of its center, avoid the core, then leave its 84-pixel field faster than 180 pixels per second.

An attempt starts with your first thrust. Manual retries and automatic restarts after a crash both count as retries. Clearing sector 20 after unlocking it in sequence opens the victory screen. The game saves your campaign progress locally.

## Sector guide

Moving rocks and comets follow timed paths. Watch the warning arrows before thrusting. In sectors 4–11, a portal opens when you start moving. An alien emerges after 0.65 seconds and pursues you. It steers around gravity wells and boulders, and a moving asteroid can destroy it.

| # | Sector | What to watch for |
| --- | --- | --- |
| 1 | First Slingshot | Practice coasting around a single 0.8G well toward the upper exit. |
| 2 | Gravity Wells | A 1.4G well sits above your route. Time the asteroid crossing before the lower exit. |
| 3 | Twin Horizons | Steer between a low well and a high well. Watch for the rising rock near the start. |
| 4 | Alien Corridor | Use the two wells to put distance between you and the first pursuer. |
| 5 | Asteroid Belt | Three timed rock passes cross the field. Save thrust for the last crossing. |
| 6 | Eclipse Pass | Rocks travel both ways along one lane. The lower well pulls harder. |
| 7 | Rift Run | A rising rock crosses the starting area. Aim below the stronger upper well. |
| 8 | Triple Orbit | Three wells alternate high, low and high. Correct your heading between them. |
| 9 | Plasma Storm | Dodge two opposing rock passes and climb toward the upper exit. |
| 10 | Singularity Finale | Give the 3.0G core extra room and watch the weaker well near the exit. |
| 11 | Orbital Slalom | Weave around three fixed boulders and a moving rock. |
| 12 | Switcheroo | The paired rifts teleport you both ways. At x = 245 the old exit becomes a boulder and the real exit appears above it. |
| 13 | Comet Crossing | Two staggered comets sweep upward on a 2.65-second cycle. Cross just after a comet passes. |
| 14 | Salvage Yard | Avoid three ice chunks and a satellite that swings across the route. |
| 15 | Magnetic Tide | Two mines attract the ship. A downward current runs through the middle of the field. |
| 16 | Mirror Drift | Use the paired rifts. At x = 236 gravity flips upward and a new boulder appears below the exit. |
| 17 | Planet Siege | Watch for the cannon flash. Change course after the turret locks on. |
| 18 | Solar Transit | Gold warns of an approaching planet. Red marks the dangerous part of its orbit. Avoid the sun throughout the flight. |
| 19 | Meteor Shower | Watch the warning arrows and steer between diagonal waves. Shoot the glowing heads to clear a path. |
| 20 | Asteroid Passage | Thrust upward into the first bend, dive between the asteroid clusters, then turn back up toward the exit. |

## Godot assets

Open `orbit.tscn` and select **Orbit**. Expand **Art** to replace ship, hazard, interface, background and sound resources. The shared defaults live in `assets/default.tres`. The Planet Siege and Solar Transit groups control firing speed, timing, positions and the orbit. Replacement textures fit the existing gameplay dimensions.

## Run locally

### Play the existing web build

From the project root, run the following with Python 3, then open [localhost:8000](http://localhost:8000/). Stop the server with Ctrl+C.

```sh
python3 -m http.server 8000 --bind 127.0.0.1 --directory orbit-web/dist
```

Use a browser with WebGL 2, WebAssembly and gzip support through the DecompressionStream API. Serve the files over HTTP so the loader can fetch the game data and engine.

### Run from source

Open the root [project.godot](project.godot) in Godot 4.8 and press **F5**. If the Godot executable is on your PATH, you can also run these commands from the root.

```sh
godot --path .
```

To display the touch interface on desktop, pass the game's touch flag.

```sh
godot --path . -- --touch
```

## Project layout

| Path | Purpose |
| --- | --- |
| [orbit.gd](orbit.gd) | Sector data, flight physics, input, collisions, procedural artwork, HUD and synthesized sound effects |
| [orbit.tscn](orbit.tscn) | Main scene with a single Node2D running the game script |
| [project.godot](project.godot) | 480 × 270 base flight area with extra steering space on wider displays, pixel filtering and compatibility renderer |
| [export_presets.cfg](export_presets.cfg) | Android export settings |
| [orbit-web/](orbit-web/) | Separate Godot project for the website, with its own source copies and Web preset |
| [orbit-web/dist/](orbit-web/dist/) | Browser files served by the website |
| [OrbitLeapDX.apk](OrbitLeapDX.apk) | Android package for ARM64 and x86-64 |

## Build and update

Install the Godot 4.8 export templates matching your editor. The root and web projects have separate copies of the game. After editing the root project, compare the copies and bring the intended changes into the web project before exporting. Keep the platform-specific export presets separate.

### Web

Export the **Web** preset from the web project with thread support disabled. To test a fresh export separately from the published files, use an empty directory outside the project.

```sh
output_dir=$(mktemp -d)
godot --headless --path orbit-web --export-release Web "$output_dir/index.html"
python3 -m http.server 8000 --bind 127.0.0.1 --directory "$output_dir"
```

The hosted build compresses the exported WebAssembly file with gzip as `engine.bin`. Its [HTML loader](orbit-web/dist/index.html) decompresses that file and returns it as `application/wasm`. A standard Godot export loads `index.wasm` directly. To reproduce the hosted packaging, gzip the new WASM file into `engine.bin` and copy the fetch wrapper immediately before the new `index.js` script tag. Keep the freshly generated engine configuration and file sizes. Test the complete output together before replacing the hosted build.

### Android

Configure the Android SDK, Java SDK and signing settings in Godot. Open the root project, choose **Project → Export → Android**, then export an APK. The preset uses package ID `com.spacewalk.orbitleapdx`, immersive mode, ARM64 and x86-64. Use the same signing key when updating an existing installation.

## Editing and testing sectors

In [orbit.gd](orbit.gd), each `MAPS` entry contains the sector name, exit position, gravity wells and moving rock lanes. Coordinates start at the upper left, with positive Y pointing down. A well stores its center and a tier index into `G`. Each rock lane stores the top X coordinate, bottom X coordinate, signed vertical speed and start delay. Special sectors add hazards in `reset()`, `gravity()`, `contact()` and `trick_sector()`.

After changing layouts or physics, play all 20 sectors in order using normal controls. Check stationary starts, collision boundaries, fuel rewards, automatic retries, sector transitions and the victory screen. Record stars, attempts and retries for each run, along with the platform and whether the run was manual or scripted.
