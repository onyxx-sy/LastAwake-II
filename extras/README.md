Use game/ as the Godot project. Everything required for gameplay is included. See game/README.md and game/licenses.
In Blender 4.3 open Performance.blend to inspect the timed property curves on the controller objects. These channels are applied to the character rigs inside intro() at runtime. Run blender -b -P direct.py from extras/ to rebuild the original controls and curves.json. This writes both files. The controllers do not include the actor meshes, which are in game/art.
The glTF files can be imported directly in Blender for editing. Extras/raw contains the pre-expression skinned geometry buffers and glTF structures. These use the textures in game/art. If you want to rebuild facial UV sets and morphs for these particular models, run python faces.py with NumPy from extras/. This writes the four actor files back into game/art. The two fictional portraits are in game/art/cast.png and are mapped to the actors by skin.gdshader.
Dialogue waveforms are ready to use. No inference weights or training data are required or included.

Run regression tests from game/ after import using an isolated user data directory. Tests create and overwrite saves. For example on Linux
    XDG_DATA_HOME=$PWD/../test-data godot --headless --fixed-fps 60 --script ../extras/path.gd
    XDG_DATA_HOME=$PWD/../test-data godot --headless --fixed-fps 60 --script ../extras/logic.gd
    XDG_DATA_HOME=$PWD/../test-data godot --headless --script ../extras/test.gd
Use real time for test.gd to exercise the audio mixer with a recorded voice. It checks the capture bus and AI logic independently of any physical microphone. For world.gd and circuits.gd run with a graphical display, a preexisting output directory and LAST_AWAKE_QA set to its absolute path ending with a slash. The integrated QA run uses --fixed-fps 30 -- test and LAST_AWAKE_QA. Record the opening scene with --fixed-fps 24 --write-movie intro.avi --script ../extras/intro_preview.gd.
