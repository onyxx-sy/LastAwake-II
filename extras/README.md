Use game/ as the Godot project. Everything required for gameplay is included. See game/README.md and game/licenses.
In Blender 4.3 open Performance.blend to inspect the timed property curves on the controller objects. These channels are applied to the character rigs inside intro() at runtime. Run blender -b -P direct.py from extras/ to rebuild the original controls and curves.json. This writes both files. The controllers do not include the actor meshes, which are in game/art.
The glTF files can be imported directly in Blender for editing. Extras/raw contains the pre-expression skinned geometry buffers and glTF structures. These use the textures in game/art. If you want to rebuild facial UV sets and morphs for these particular models, run python faces.py with NumPy from extras/. This writes the four actor files back into game/art. The two fictional portraits are in game/art/cast.png and are mapped to the actors by skin.gdshader.
Dialogue waveforms are ready to use. No inference weights or training data are required or included.

## Ward 14 regression checks

Import the project first. Run from game/ with an isolated user directory. The story test writes and reloads real test saves.

```sh
export XDG_DATA_HOME="$PWD/../test-data"
godot --headless --fixed-fps 60 --script ../extras/startup.gd
godot --headless --fixed-fps 60 --script ../extras/routes.gd
godot --headless --fixed-fps 60 --script ../extras/path.gd
godot --headless --fixed-fps 60 --script ../extras/logic.gd
godot --headless --fixed-fps 60 --script ../extras/circuits.gd
godot --headless --script ../extras/test.gd
```

- startup.gd runs the boot scene and the menu loading transition.
- routes.gd samples walkable floor space at 34 cm intervals with the player capsule and checks sight lines from the connected area on each level. It assumes doors are open and drawers 2 and 14 are extended.
- path.gd checks both directions on every staircase and door, then tests aiming at 102 targets from reachable standing positions.
- logic.gd exercises the story, manual interactions, save round trips and three ending branches in both languages. It also verifies the one-shot recordings, sealed entrance, mouse wheel, physical puzzles and backup recovery.
- circuits.gd exercises the 16 drawers at 20, 60 and 144 simulation steps per second, obstruction, cancelling a nail pull and paper language changes.
- test.gd uses a recorded signal on the muted audio bus. Test with an actual device separately.
- For screenshots run world.gd with a display and LAST_AWAKE_QA set to an existing output directory ending with a slash. To capture the opening, use --fixed-fps 24 --write-movie intro.avi --script ../extras/intro_preview.gd.

To regenerate the film stills, run negatives.gd with a display and LAST_AWAKE_QA set to an output directory ending in a slash. Review reel0.jpg through reel9.jpg before copying them into game/art/.

## v1.3.0 assets and visual checks

After faces.py run sculpt.py once and cases.py once to bake the two mortuary variants. The door kick remains the v1.3.0 motion. To recreate it separately, run kick.py /path/to/74_04.bvh from extras/ with NumPy, SciPy and bvh installed. These tools update the actor meshes and bake the right leg from CMU subject 74, trial 04 to strike.gltf and strike.bin. See game/licenses/ATTRIBUTION.txt for the source and credits. The game already includes the baked output.

Run review.gd with LAST_AWAKE_QA set to an output directory ending with a slash to capture the cast, inventory, new rooms, street and individual moments of the kick. thumbnails.gd renders the models for the inventory.

## Android

Use Godot 4.4.1 Standard and its Android release template. Configure Java and the Android SDK in Godot. From the repository root, stage a disposable project so the Windows imports stay unchanged. Choose an empty directory outside game/. The staged project keeps the source artwork intact and limits imported mipmapped textures to 1024 px, with a 4096 px panorama.

```sh
python3 extras/android.py build/phone
godot --headless --path build/phone --import
godot --headless --path build/phone --export-release Android ../unsigned.apk
python3 extras/android_icon.py build/unsigned.apk
zipalign -P 16 -f 4 build/unsigned.apk build/aligned.apk
apksigner sign --ks "$ANDROID_KEYSTORE" --ks-key-alias lastawake --out build/LastAwake-II-v1.4.0-Android.apk build/aligned.apk
apksigner verify --verbose build/LastAwake-II-v1.4.0-Android.apk
```

Sign in a trusted environment. Keep the release keystore and its password outside the repository. Existing Android installs require the original signer, the same package name and an increased version code for the next update.

For desktop simulation from game/ use a separate user directory as above. The touch test exercises two concurrent contacts, quick slots, tool holds, page zoom, hints and menus. The story test can drive the touch actions in both languages.

```sh
godot --headless --fixed-fps 60 --script ../extras/touch.gd -- --touch-test
godot --headless --fixed-fps 60 --script ../extras/logic.gd -- --touch-test
```

For layout captures use a display without --headless and set LAST_AWAKE_QA to an existing output directory ending in a slash. Check device-specific performance, interruptions and installation separately on physical hardware.

## v1.4.0 navigation and save profiles

The guide uses AStarGrid2D on each floor and a separate two-flight stair route. After changing collision, run routes.gd with the extra arguments below to regenerate game/waypoints.json, then repeat without them to validate the real open leaves. Use a disposable save location. The profiles check writes and deletes test campaigns and refuses to run outside a test-profiles directory.

```sh
cd game
export XDG_DATA_HOME="$PWD/../test-profiles"
godot --headless --fixed-fps 60 --script ../extras/routes.gd -- --bake
godot --headless --fixed-fps 60 --script ../extras/routes.gd
godot --headless --fixed-fps 60 --script ../extras/profiles.gd
```

The Sweet Home 3D models in art/supply are imported from the credited OBJ packages with Blender, using negative Z forward and Y up. Export to GLB with Y up. The furnishing helper normalizes each object's bounds. See the in-game licences for original archives.
