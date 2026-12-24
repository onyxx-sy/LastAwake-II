[LastAwake II](../README.md) / Engineering

# Reviewing Ward 14

For a release investigation, check out the matching [tag](../CHANGELOG.md) in a separate worktree. The Windows and Android tags identify the source used for each build. The default branch also contains subsequent documentation changes.

## Follow one interaction

1. Start with [project.godot](../game/project.godot). It loads [boot.tscn](../game/boot.tscn). [boot.gd](../game/boot.gd) handles startup before the game enters [main.tscn](../game/main.tscn).
2. In [main.gd](../game/main.gd), search for `start_run`, `intro` and `wake`. Much of the hospital is assembled at runtime. Run the scene to inspect the populated rooms.
3. For the projector, trace `install_reel` → `open_reel` → `reel_input` → `confirm_reel`. Compare pointer input with the simulated drag in [check152.gd](../extras/check152.gd).
4. Follow the objective in [casebook.gd](../game/casebook.gd) and the navigation marker in [guide.gd](../game/guide.gd). Check the same interaction after saving and reloading.

## Where to look next

| Symptom | Start here | Check |
| --- | --- | --- |
| An item disappears after loading | `save`, `readfile`, `writefile` and `start_run` in main.gd | [Random placement](../extras/placement.gd) and [dropped items](../extras/regression.gd) |
| A gesture equips the wrong tool | [Touch controls](../game/touch.gd) | [Touch tests](../extras/touch.gd) |
| A door or drawer blocks progress | [Waypoints](../game/waypoints.json) and runtime collision shapes | [Walkable area](../extras/routes.gd), [aim and traversal](../extras/path.gd), [drawers](../extras/circuits.gd) |
| A light disappears while turning | `refresh_power` and `light` in main.gd, [render scheduling](../game/render_budget.gd) | [Light state](../extras/check152.gd) and a visual comparison from a fixed position |
| A capture loses progress | `capture_scene`, `caught_tick` and `finish_start` | [Branch and save tests](../extras/logic.gd) |
| Subtitles and voices disagree | [Dialogue](../game/lines.json), [speech](../game/speech) and [timing](../game/mouth.json) | Replay with each text language and the same voice track |
| A prop clips through furniture | [Model sources](../game/art/modules/manifest.json) and room placement in main.gd | [Overlap candidates](../extras/audit152.gd), then inspect the reported pair in game |

## Before approving a change

- Use [isolated test data](../extras/README.md) so tests cannot replace personal saves. Try a new run and an existing save.
- Record the tag or commit, platform, renderer, resolution, room, objective and shortest reproduction steps. Include expected and actual results.
- For visual defects, compare the same camera position at several angles with the flashlight on and off. A stable light state cannot prove the rendered image stayed stable.
- Treat intersecting bounding boxes as leads. A shelf and its contents can overlap intentionally.
- Keep desktop automation, touch simulation and physical device results separate. Record untested hardware explicitly.

[Release checklist](RELEASING.md) · [Current review gaps](1.5.2.md#review-notes) · [Asset terms](../game/licenses/ATTRIBUTION.txt)
