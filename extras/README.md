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

After faces.py run sculpt.py once, then kick.py /path/to/74_04.bvh from extras/ with NumPy, SciPy and bvh installed. These tools update the actor meshes and bake the right leg from CMU subject 74, trial 04 to strike.gltf and strike.bin. See game/licenses/ATTRIBUTION.txt for the source and credits. The game already includes the baked output.

Run review.gd with LAST_AWAKE_QA set to an output directory ending with a slash to capture the cast, inventory, new rooms, street and individual moments of the kick. thumbnails.gd renders the models for the inventory.
