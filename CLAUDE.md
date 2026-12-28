# ORBIT LEAP DX

- Use Godot 4 and preserve the 480×270 landscape playfield, mobile touch controls and desktop controls.
- Start each sector stationary in open space. Use directional spaceship thrust only, with no launch impulse or launch button. Keep planets small and leave open space for steering. Match collision radii to sprites. Show only the trail behind the ship, with no trajectory preview.
- Keep the first two sectors accessible. From sector 3 onward, require mid-flight jet fuel use. Keep flight paths open for steering around physical obstacles. Avoid laser gates and mandatory thrust checkpoints.
- Before opening a game window, stop the previous running game for this project and confirm it exited. Leave the Godot editor and unrelated projects open. Keep the Android emulator stopped unless explicitly requested.
- Play all sectors in order after changing layouts or physics. Use normal controls and jet fuel, verify the victory screen, and report stars, attempts and retries. Identify scripted runs and distinguish desktop tests from Android device tests.

## Android updates

- After every change to the game, always rebuild the root `OrbitLeapDX.apk` with the Godot Android preset and verify its signature. Install it on the user's connected Android phone with `adb -s <serial> install -r OrbitLeapDX.apk` to preserve app data. Use `adb devices -l` to identify the phone. If the target is ambiguous, ask which phone to use.
- Verify the installed package `com.spacewalk.orbitleapdx` on that phone and report the result. If the phone is disconnected or unauthorized, keep the rebuilt APK and request the missing connection or authorization. Retry when connected. If installation fails, report the error and preserve the existing app and its data.
