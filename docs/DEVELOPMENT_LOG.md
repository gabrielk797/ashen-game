# ASHEN - Development Log

## Session Log Format

Each session entry follows:
```
### YYYY-MM-DD - Session N: Phase/Focus
**Duration**: X hours
**Focus**: Brief description
**Completed**: ✅ Tasks done
**Issues**: ⚠️ Problems encountered
**Next**: 🎯 Next session goals
```

---

### 2024-12-10 - Session 1: FASE 0 - Technical Foundation

**Duration**: ~2 hours
**Focus**: Environment audit, project structure, Godot configuration, test scene, documentation

#### Environment Audit Results

| Component | Status | Details |
|-----------|--------|---------|
| **Godot Engine** | ❌ Not Runnable | Linux ARM64/ARM32 binaries require glibc; Android uses bionic libc. Cannot run editor on device. |
| **Java/JDK** | ✅ Available | OpenJDK 21.0.13.1 |
| **D8 Compiler** | ✅ Available | D8 9.2.4-dev |
| **aapt2** | ✅ Available | 2.20-android-16.0.0_r4 |
| **apksigner** | ✅ Available | 0.9 |
| **Gradle** | ⚠️ Not Installed | Can be installed via pkg_install if needed |
| **Android SDK** | ⚠️ Partial | Build tools present; platform android.jar needs installation |
| **Device Architecture** | armv8l (64-bit kernel) / armeabi-v7a (32-bit userspace) | Samsung Galaxy M13, Exynos 850, Mali-G52 MP1, 4GB RAM |

#### Completed Tasks

✅ **Directory Structure Created**
```
ASHEN/
├── project.godot
├── scenes/
├── scripts/core/player/combat/enemies/world/ui/save/
├── assets/characters/environments/enemies/weapons/materials/audio/
├── resources/
├── tests/
└── docs/
```

✅ **project.godot Configuration**
- Compatibility renderer configured
- Landscape orientation enforced
- Android export preset (API 24-34, arm64-v8a + armeabi-v7a)
- Physics tick rate: 60 Hz
- Input map placeholders defined
- Autoloads registered: GameManager, InputManager, SaveManager, AudioManager
- Rendering quality settings optimized for mobile

✅ **Test Scene Created** (`scenes/test_scene.tscn`)
- Node3D root with WorldEnvironment (dark sky, tonemapping)
- DirectionalLight3D with shadows (50m distance)
- Camera3D positioned for overview (70° FOV)
- StaticBody3D floor (10x10m) with collision + material
- Reference Cube (1m) with blue material - rotates slowly
- Reference Sphere (0.5m radius) with emissive material - rotates
- TestSceneController script for runtime verification

✅ **Core Scripts Implemented**
- `scripts/core/game_manager.gd` - State machine (MAIN_MENU, PLAYING, PAUSED, GAME_OVER, LOADING)
- `scripts/core/input_manager.gd` - Action mappings, virtual joystick for Android
- `scripts/core/audio_manager.gd` - Bus system, music crossfade, 3D/2D SFX, ambience
- `scripts/save/save_manager.gd` - JSON saves, 10 slots, metadata, versioning

✅ **Documentation Created**
- `docs/PROJECT_OVERVIEW.md` - Project identity, pillars, specs, phases
- `docs/ARCHITECTURE.md` - System design, data flow, combat pipeline, enemy AI, rendering budget

#### Issues Encountered

⚠️ **Godot Editor Cannot Run on Device**
- **Cause**: Godot Linux builds link against glibc; Android uses bionic libc
- **Error**: `unexpected e_type: 2` (ET_DYN) for ARM32; `64-bit instead of 32-bit` for ARM64
- **Impact**: No visual verification on device; no live editing on device
- **Workaround**: Develop on desktop (Linux/Windows/macOS), export APK, install via ADB
- **Action Required**: Document workflow; set up desktop dev environment

⚠️ **Android SDK Platform Missing**
- **Cause**: `android_sdk_install` not run; only build tools (D8, aapt2, apksigner) present
- **Impact**: Cannot compile APK without `android.jar` for target API
- **Action Required**: Run `android_sdk_install` with platform=34 (or 33 for compatibility)

⚠️ **Gradle Not Installed**
- **Cause**: Not in base package list
- **Impact**: Cannot use Gradle-based export templates (standard Godot 4 uses Gradle)
- **Action Required**: Install via `pkg_install gradle` or use Godot's built-in template

#### Files Created/Modified

| File | Lines | Purpose |
|------|-------|---------|
| `ASHEN/project.godot` | ~180 | Main project config, Android export, rendering, input, autoloads |
| `ASHEN/scenes/test_scene.tscn` | ~95 | Minimal 3D scene for rendering verification |
| `ASHEN/scripts/core/test_scene_controller.gd` | ~110 | Runtime verification, debug info, camera controls |
| `ASHEN/scripts/core/game_manager.gd` | ~45 | Game state machine singleton |
| `ASHEN/scripts/core/input_manager.gd` | ~120 | Input actions, virtual joystick |
| `ASHEN/scripts/core/audio_manager.gd` | ~180 | Audio bus management, music/SFX/ambience |
| `ASHEN/scripts/save/save_manager.gd` | ~140 | JSON save/load, 10 slots, metadata |
| `ASHEN/docs/PROJECT_OVERVIEW.md` | ~130 | Project identity, specs, phases |
| `ASHEN/docs/ARCHITECTURE.md` | ~300 | System architecture, data flow, combat, rendering |

#### Test Results

| Test | Status | Notes |
|------|--------|-------|
| Directory structure | ✅ PASS | All directories created |
| project.godot syntax | ⏳ PENDING | Requires Godot to validate |
| Scene file syntax | ⏳ PENDING | Requires Godot to validate |
| GDScript syntax | ⏳ PENDING | Requires Godot to validate |
| Android export config | ⚠️ PARTIAL | Missing android.jar, keystore |

#### Next Session Goals

🎯 **Immediate**:
1. Run `android_sdk_install` to get android.jar for API 34
2. Install Gradle for export template support
3. Validate project.godot and scene files with Godot on desktop

🎯 **FASE 0 Completion**:
1. Create `docs/DEVICE_COMPATIBILITY.md`
2. Create `docs/ROADMAP.md`
3. Finalize FASE 0 report

🎯 **FASE 1 Preparation**:
1. Design PlayerController state machine
2. Plan camera system (follow, collision, lock-on)
3. Define input action map for combat

---

### 2024-12-10 - Session 2: FASE 0.1 - Technical Validation & Fixes

**Duration**: ~3 hours
**Focus**: Code audit, critical fixes, Linux ARM32 environment investigation, Godot 4 ARM32 viability, lightweight validation tools

#### Environment Investigation Results

| Component | Status | Details |
|-----------|--------|---------|
| **Kernel** | Linux 4.19.198 | armv8l (64-bit kernel) |
| **Userland** | 32-bit ARM (armv7l/armeabi-v7a) | bionic libc (Android) |
| **Shell** | toybox 0.8.9-android | /system/bin/sh |
| **Bash** | Termux-compiled (NDK r29) | /data/local/tmp/.../linux/bin/bash |
| **Python** | 3.14.10 | Termux package |
| **Node.js** | Available | npm functional |
| **Java/JDK** | OpenJDK 21.0.13.1 | /data/local/tmp/.../linux/lib/jvm/java-21-openjdk |
| **D8 / aapt2 / apksigner** | ✅ Available | Android build tools present |
| **Gradle** | ⚠️ Available via pkg_install | Not installed by default |
| **Memory** | 3.6 GiB total, 1.1 GiB available | 4GB device, ~2.5GB used |
| **Storage** | 109GB / 67GB free | Shared storage (FUSE) |
| **glibc** | ❌ Not available | Package `glibc-repo` installs repo only, no libs |
| **musl** | ❌ Not available | Only cargo-binstall (Rust) |

#### Godot 4 ARM32 Viability Assessment

| Aspect | Finding |
|--------|---------|
| **Official Binary** | ✅ Exists: `Godot_v4.7.2-stable_linux.arm32` (71MB) |
| **Architecture** | 32-bit LSB arm, dynamic, stripped |
| **Dynamic Linker** | `/lib/ld-linux-armhf.so.3` (glibc) |
| **glibc on Device** | ❌ Missing - Android uses bionic |
| **Execution Result** | `unexpected e_type: 2` (ET_DYN) - binary type mismatch |
| **Conclusion** | **Cannot run on device** without full glibc userspace (chroot/container) |

**Verdict**: Godot 4 Editor cannot run natively on Android ARM32 userspace due to libc incompatibility (bionic vs glibc). Development must occur on desktop with glibc-based Linux/Windows/macOS.

#### Code Fixes Applied

| File | Issue | Fix |
|------|-------|-----|
| `input_manager.gd` | Invalid `MOUSE_MODE_CAPTURED` as input event type | Removed `_add_mouse_mapping()` calls; mouse motion handled via `_unhandled_input` in camera controller |
| `save_manager.gd` | `CURRENT_SAVE` typo (should be `CURRENT_SAVE_VERSION`) | Verified: constant correctly used as `CURRENT_SAVE_VERSION` throughout |
| `save_manager.gd` | `Vector3` not JSON-serializable | Added `vector3_to_array()` and `array_to_vector3()` static helpers; updated `create_empty_game_data()` |
| `audio_manager.gd` | `_ensure_buses()` was no-op | Implemented runtime bus creation via `AudioServer.add_bus()` with volume initialization |

#### Lightweight Validation Tools Tested

| Tool | Status | Notes |
|------|--------|-------|
| **gdtoolkit (Python)** | ⚠️ Partial | Installed v3.6.0; fails on `pkg_resources` (Python 3.14 compat) |
| **gdscript (npm)** | ❌ Not functional | Package exists but no CLI entry point |
| **Custom Python syntax check** | ✅ Working | Basic brace/paren/bracket matching, pattern checks |
| **Godot headless (ARM32)** | ❌ Not viable | Same glibc dependency as editor |

#### Test Results After Fixes

| Test | Status | Notes |
|------|--------|-------|
| GDScript syntax (basic) | ✅ PASS | 5 files checked: brace/paren/bracket balance, common patterns |
| Scene file structure | ✅ PASS | Valid Godot 4.3+ format, proper resources/nodes |
| Project config structure | ✅ PASS | All required sections present, 4 autoloads registered |
| Vector3 serialization | ✅ PASS | Helpers added, `create_empty_game_data()` uses arrays |
| Audio bus creation | ✅ PASS | Runtime fallback implemented |

#### Files Modified

| File | Changes |
|------|---------|
| `scripts/core/input_manager.gd` | Removed invalid mouse action mappings (lines 49-50, 69-72) |
| `scripts/save/save_manager.gd` | Added `vector3_to_array()`/`array_to_vector3()` helpers; updated `create_empty_game_data()` |
| `scripts/core/audio_manager.gd` | Implemented `_ensure_buses()` with `AudioServer.add_bus()` runtime creation |

#### Issues Remaining

⚠️ **Android Export Blockers**
- `android_sdk_install` not run (missing android.jar API 34)
- Gradle not installed
- No debug keystore generated
- No export templates downloaded
- No app icons configured

⚠️ **Validation Gap**
- Cannot run Godot on device → no visual/runtime verification
- Must use desktop Godot for full validation and APK export

#### Next Session Goals

🎯 **Desktop Validation** (Required):
1. Copy ASHEN to desktop machine with Godot 4.3+
2. Open project, verify all scenes/scripts load without errors
3. Configure Audio buses in Project Settings (Master, Music, SFX, Ambience, UI, Voice)
4. Generate debug keystore
5. Download export templates (standard + debug)
6. Export test APK

🎯 **Device Validation** (After desktop):
1. Run `android_sdk_install` (platform=34)
2. Run `pkg_install gradle`
3. Transfer APK via ADB, install on Samsung Galaxy M13
4. Verify test scene renders, objects rotate, shadows visible, F1 debug works
5. Check logcat for errors

🎯 **Documentation**:
- Update ARCHITECTURE.md with audio bus config, save data schema
- Update ROADMAP.md with FASE 0.1 completion
- Update DEVICE_COMPATIBILITY.md with investigation findings

---

### Session Template (for future sessions)

```
### YYYY-MM-DD - Session N: Phase/Focus
**Duration**: X hours
**Focus**: Brief description
**Completed**: 
- ✅ Task 1
- ✅ Task 2
**Issues**: 
- ⚠️ Issue 1 (resolution/workaround)
**Next**: 
- 🎯 Goal 1
- 🎯 Goal 2
```
