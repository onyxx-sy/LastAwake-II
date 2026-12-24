[LastAwake II](../README.md) / Maintainers

# Publishing Windows and Android builds

The **II** belongs to the game title. Use a patch number for fixes, a minor number for new areas or mechanics, and a major number for incompatible changes. The first public version number in this repository was 1.0.0. Internal build 2.4 predates that system.

## Prepare a candidate

1. Match the displayed version with [project.godot](../game/project.godot) and [both export presets](../game/export_presets.cfg). Windows uses four numeric components. Android uses a display name and an increasing integer code.
2. Keep the Android package ID `com.onyxxsy.lastawakeii` and the existing signing identity. Keep keys, passwords and local export credentials outside version control.
3. Build from a clean checkout using [the build guide](../extras/README.md). Run tests with isolated user data. Verify a new run, recovery from an older save, both text languages and the three endings. Ward 14 uses the `II11-` prefix. Preserve original `II24-` saves and settings.
4. Record the tested commit, hardware, renderer and known limitations. State whether touch input was simulated. Review the [asset terms](../game/licenses/ATTRIBUTION.txt) before distributing anything.

## Keep the release pages separate

| Platform | Tag pattern | Attachments | Verify before publishing |
| --- | --- | --- | --- |
| Windows x64 | `vX.Y.Z` | Portable EXE, 7z archive with notices, SHA256SUMS.txt | Extract and run the archive. Match both hashes and disclose signing status. |
| Android ARM64 | `android-vX.Y.Z` | One signed APK | Verify signature, package, version code and upgrade over the previous build. Include the APK hash in the notes. |

Tag the tested source for each platform. When both use the same source, both tags should resolve to that commit. Draft both pages, check file sizes and cross-link the matching release. GitHub supplies the tagged source archives automatically.

## Finish publication

- Publish the mobile entry separately and mark the current Windows release as latest.
- Update the [version index](../CHANGELOG.md), [documentation directory](README.md) and home page buttons. Check direct downloads against the exact asset names.
- Write the platform-specific installation steps and changes in English. Put spoilers behind a disclosure and link the relevant test report.
- Verify that existing downloads and tag targets still resolve. Ship subsequent corrections under a new version.
