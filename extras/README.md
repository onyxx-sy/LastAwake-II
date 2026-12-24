[LastAwake II](../README.md) / Engineering

# Build and test the game

Use **Godot 4.4.1 Standard** with matching export templates. Open [game/project.godot](../game/project.godot), wait for imports and press F5. The repository includes prepared assets and dialogue. You can run the game without rebuilding the cast or installing Blender.

[Source guide](../docs/REVIEW.md) · [Android](#android) · [Release checklist](../docs/RELEASING.md)

## Windows x64

Configure rcedit for the icon and Windows version metadata. On Linux, configure Wine for rcedit. The Windows Desktop preset embeds the PCK. From the repository root run

```sh
mkdir -p build
cd game
godot --headless --import
godot --headless --export-release "Windows Desktop" ../build/LastAwake-II-v1.5.2-Windows-x64.exe
```

## Ward 14 regression checks

Import the project first. Run from game/ with an isolated user directory. The story test writes and reloads real test saves.

```sh
export XDG_DATA_HOME="$PWD/../test-data"
godot --headless --fixed-fps 60 --script ../extras/startup.gd
godot --headless --fixed-fps 60 --script ../extras/routes.gd
godot --headless --fixed-fps 60 --script ../extras/path.gd
godot --headless --fixed-fps 60 --script ../extras/logic.gd
godot --headless --fixed-fps 60 --script ../extras/circuits.gd
godot --headless --fixed-fps 60 --script ../extras/regression.gd -- --touch-test
godot --headless --fixed-fps 60 --script ../extras/check152.gd
godot --headless --fixed-fps 60 --script ../extras/audit152.gd
godot --headless --script ../extras/test.gd
```

- [check152.gd](check152.gd) checks lighting across 216 headings, the clock, phone, UV visibility, touch input on the reel, gaze and capture recovery.
- [audit152.gd](audit152.gd) reports overlap candidates and the aggregate high-detail wire triangle count. Inspect reported pairs in context.
- startup.gd runs the boot scene and the menu loading transition.
- routes.gd samples walkable floor space at 34 cm intervals with the player capsule and checks sight lines from the connected area on each level. It assumes doors are open and drawers 2 and 14 are extended.
- path.gd checks both directions on every staircase and door, then tests aiming at interaction targets from reachable standing and crouched positions.
- logic.gd exercises the story, manual interactions, save round trips and three ending branches in both languages. It also verifies the one-shot recordings, sealed entrance, mouse wheel, physical puzzles and backup recovery.
- regression.gd checks the opening without the flashlight, swiping, equipping, dropping, recovering persisted items and both outcomes of the wardrobe pursuit. The channel tests in logic.gd cover an extra press during static.
- circuits.gd exercises the 16 drawers at 20, 60 and 144 simulation steps per second, obstruction, cancelling a nail pull and paper language changes.
- test.gd uses a recorded signal on the muted audio bus. Test with an actual device separately.
- For screenshots run world.gd with a display and LAST_AWAKE_QA set to an existing output directory ending with a slash. To capture the opening, use --fixed-fps 24 --write-movie intro.avi --script ../extras/intro_preview.gd.

The v1.5 projector renders one on-demand camera exposure per reel position. Earlier versions used negatives.gd. The old reel JPEGs are excluded from both exports.

## Android

Use Godot 4.4.1 Standard and its Android release template. Configure Java and the Android SDK in Godot. From the repository root, stage a disposable project so the Windows imports stay unchanged. Choose an empty directory outside game/. The staged project keeps the source artwork intact and limits most mipmapped textures to 1024 px. The staging rules allow 2048 px for selected head and hospital textures, and 4096 px for the panorama, burn maps and cable materials.

```sh
python3 extras/android.py build/phone
godot --headless --path build/phone --import
godot --headless --path build/phone --export-release Android ../unsigned.apk
python3 extras/android_icon.py build/unsigned.apk
zipalign -P 16 -f 4 build/unsigned.apk build/aligned.apk
apksigner sign --ks "$ANDROID_KEYSTORE" --ks-key-alias lastawake --out build/LastAwake-II-v1.5.2-Android.apk build/aligned.apk
apksigner verify --verbose build/LastAwake-II-v1.5.2-Android.apk
```

Sign in a trusted environment. Keep the release keystore and its password outside the repository. Existing Android installs require the original signer, the same package name and an increased version code for the next update.

For desktop simulation from game/ use a separate user directory as above. The touch test exercises two concurrent contacts, quick slots, tool holds, page zoom, hints and menus. The story test can drive the touch actions in both languages.

```sh
godot --headless --fixed-fps 60 --script ../extras/touch.gd -- --touch-test
godot --headless --fixed-fps 60 --script ../extras/logic.gd -- --touch-test
```

For layout captures use a display without --headless and set LAST_AWAKE_QA to an existing output directory ending in a slash. Check device-specific performance, interruptions and installation separately on physical hardware.

## Navigation and save profiles

The guide uses AStarGrid2D on each floor and a separate two-flight stair route. After changing collision, run routes.gd with the extra arguments below to regenerate game/waypoints.json, then repeat without them to validate the real open leaves. Use a disposable save location. The profiles check writes and deletes test campaigns and refuses to run outside a test-profiles directory.

```sh
cd game
export XDG_DATA_HOME="$PWD/../test-profiles"
godot --headless --fixed-fps 60 --script ../extras/routes.gd -- --bake
godot --headless --fixed-fps 60 --script ../extras/routes.gd
godot --headless --fixed-fps 60 --script ../extras/profiles.gd
```

## Rendering and asset checks

The Sweet Home 3D models in art/supply use negative Z forward and Y up in Blender. Export to GLB with Y up. The furnishing helper normalizes each object’s bounds.

- Run `settings.gd` to exercise music, effects, ambience, speech, rendering and adaptive workload thresholds. Set LEGACY_SLOT to a copy of a v1.4 save for the optional migration check.
- Run `renderbench.gd` with an OpenGL display to report visible draw counts and wall time for 1,800 interaction queries. Set LAST_AWAKE_QA to an existing output directory ending in a slash for PNG frames. Use `showcase.gd` there to inspect the opening, held objects, apparition and ending card.
- The scheduler indexes interaction points including their entire range of motion. `routes.gd` covers every possible drawer assignment. The dynamic resolution switch is separate from instancing, visibility and scheduling.
- To rebuild the cast, use the [Microsoft Rocketbox](https://github.com/microsoft/Microsoft-Rocketbox) source tree. Run Blender 4.3 in its root with `blender -b -P /path/to/extras/rocketbox_extract.py`. Then run `python3 /path/to/extras/rocketbox_build.py /path/to/game/art/cast` with NumPy 2, SciPy and Pillow. Include the MIT notice.
- `polyhaven.txt` lists the additional 1k glTF sets. For Scopia downloads, the original OBJ archives are listed in game/licenses/ATTRIBUTION.txt. Put them into an assets/props folder next to game and run `blender -b -P ../extras/supply_pack.py` from assets. The game already includes the adapted files.

### Models and memory

- Run `python3 extras/audit_models.py` from the repository root. The [component inventory](../game/art/modules/manifest.json) links each normalized mesh to its original file or catalog entry. Triangle counts, primitive indices, axis changes and SHA-256 are included. The OBJ components are ready for Godot. Rebuilding the FBX cast or redownloading the libraries is optional.
- From the game folder, run `godot --headless --fixed-fps 60 --script ../extras/placement.gd` to test 200 runs. The test checks JSON round-trips and the placement fallback for old runs.
- With a GL display, run `godot --audio-driver Dummy --fixed-fps 30 --script ../extras/detail.gd` to exercise close-up loading, facial morph retention, material retention, the 8 GB profile and eviction. Run `gatecheck.gd` the same way for frame comparisons. For screenshots, run `inspect.gd` with LAST_AWAKE_QA set to an output folder with a trailing slash. Use a separate test data directory.
- Windows imports S3TC assets. The Android staging script enables ETC2 import, keeps the full 4K burn maps and limits other mobile surfaces. Near character meshes are streamed on demand. The Auto setting keeps the standard models on mobile and on entry-level devices.


## Original production files

In Blender 4.3 open Performance.blend to inspect the timed property curves on the controller objects. These channels are applied to the character rigs inside intro() at runtime. Run blender -b -P direct.py from extras/ to rebuild the original controls and curves.json. This writes both files. The controllers do not include the actor meshes, which are in game/art.
The current cast is under game/art/cast. Older MakeHuman conversion scripts and raw buffers remain for historical builds. Do not run faces.py to rebuild the v1.5 cast.
Dialogue waveforms are ready to use. No inference weights or training data are required or included.

### Historical v1.3.0 workflow

In a separate historical checkout, run faces.py, then sculpt.py and cases.py once to bake the two mortuary variants. The door kick remains the v1.3.0 motion. To recreate it separately, run kick.py /path/to/74_04.bvh from extras/ with NumPy, SciPy and bvh installed. These tools update the actor meshes and bake the right leg from CMU subject 74, trial 04 to strike.gltf and strike.bin. See game/licenses/ATTRIBUTION.txt for the source and credits. The game already includes the baked output.

Run review.gd with LAST_AWAKE_QA set to an output directory ending with a slash to capture the cast, inventory, new rooms, street and individual moments of the kick. thumbnails.gd renders the models for the inventory.
