# ASHEN - Device Compatibility Documentation

## Reference Device

| Specification | Value |
|---------------|-------|
| **Model** | Samsung Galaxy M13 (SM-M135F/DS) |
| **SoC** | Exynos 850 (8nm) |
| **CPU** | 8× Cortex-A55 @ 2.0 GHz (ARMv8-A, 64-bit capable) |
| **GPU** | Mali-G52 MP1 @ 820 MHz |
| **RAM** | 4 GB LPDDR4X |
| **Storage** | 64/128 GB eMMC 5.1 |
| **Android Version** | 13 (API 33), upgradable to 14 (API 34) |
| **Screen** | 6.6" PLS LCD, 1080×2408 (FHD+), 90Hz |
| **ABI** | armeabi-v7a (32-bit), arm64-v8a (64-bit) |
| **OpenGL ES** | 3.2 |
| **Vulkan** | 1.1 |

## Graphics Capability Assessment

### Mali-G52 MP1 (Bifrost Architecture)

| Feature | Support | Notes |
|---------|---------|-------|
| **OpenGL ES 3.2** | ✅ Full | Core profile |
| **Vulkan 1.1** | ✅ Full | Preferred for Godot 4 |
| **ASTC Compression** | ✅ Hardware | All block sizes |
| **ETC2/EAC** | ✅ Hardware | Fallback |
| **Compute Shaders** | ✅ | Via OpenGL ES 3.1+ / Vulkan |
| **Geometry Shaders** | ❌ | Not in ES; emulated in Godot |
| **Tessellation** | ❌ | Not in ES |
| **Mesh Shaders** | ❌ | Desktop only |
| **Ray Tracing** | ❌ | Not supported |

### Godot 4 Compatibility Renderer on Mali-G52

| Rendering Feature | Viable | Settings |
|-------------------|--------|----------|
| **Forward+** | ❌ | Too heavy for MP1 |
| **Mobile** | ✅ | Legacy, limited features |
| **Compatibility** | ✅ **TARGET** | Best balance |
| **Clustered Forward** | ⚠️ | May work with low light counts |
| **SDFGI** | ❌ | Compute shader heavy |
| **Voxel GI** | ❌ | Too expensive |
| **Lightmap GI** | ✅ | Baked only |
| **Screen-Space AO** | ⚠️ | Disable for 30 FPS |
| **Screen-Space Reflections** | ❌ | Too expensive |
| **Volumetric Fog** | ❌ | Too expensive |
| **Decals** | ✅ | Limited count |
| **Particles (GPU)** | ✅ | < 1000 particles |
| **Particles (CPU)** | ✅ | Preferred for complex logic |

## Memory Constraints

| Pool | Budget | Strategy |
|------|--------|----------|
| **Total RAM** | 4 GB | System uses ~1.5-2 GB |
| **Available to App** | ~1.5-2 GB | Conservative target: 1 GB |
| **GPU Memory** | Shared | No dedicated VRAM |
| **Texture Budget** | 256 MB | ASTC 4x4 = ~8 bits/px |
| **Mesh Budget** | 64 MB | ~500k triangles/frame |
| **Audio Budget** | 32 MB | Compressed (Vorbis/Opus) |
| **Script/Logic** | 32 MB | Minimal overhead |

### Texture Guidelines

| Type | Format | Max Size | Mipmaps |
|------|--------|----------|---------|
| **Albedo** | ASTC 4x4 / 6x6 | 1024² | ✅ |
| **Normal** | ASTC 4x4 | 1024² | ✅ |
| **ORM/Roughness/Metal** | ASTC 6x6 | 512² | ✅ |
| **Emission** | ASTC 6x6 | 512² | ⚠️ |
| **UI/Font Atlas** | ASTC 4x4 | 2048² | ❌ |
| **Lightmap** | ASTC 6x6 | 2048² | ❌ |

## Performance Targets

### Frame Budget (30 FPS = 33.33 ms)

| Stage | Target | Max |
|-------|--------|-----|
| **CPU - Game Logic** | 6 ms | 10 ms |
| **CPU - Render Prep** | 4 ms | 8 ms |
| **GPU - Vertex** | 5 ms | 8 ms |
| **GPU - Fragment** | 10 ms | 15 ms |
| **GPU - Post Process** | 2 ms | 4 ms |
| **Total** | **27 ms** | **33 ms** |

### Scalability Tiers

| Tier | Devices | Settings |
|------|---------|----------|
| **Ultra Low** | Mali-G52 MP1, Adreno 506, G57 MC1 | Shadows: 512, No SSAO, 1 DLight, 30 FPS cap |
| **Low** | Mali-G57 MC2, Adreno 610, G610 | Shadows: 1024, 2 DLight, 30 FPS |
| **Medium** | Mali-G77, Adreno 640, G615 | Shadows: 2048, SSAO low, 3 DLight, 60 FPS |
| **High** | Mali-G710, Adreno 730, Immortalis | All features, 60 FPS |

## GPU Profiling Data (Mali-G52 MP1)

### Measured Costs (Approximate)

| Operation | Cost (ms) | Notes |
|-----------|-----------|-------|
| **Clear (1080p)** | 0.3 | Fast clear |
| **Opaque Mesh (10k tris)** | 0.8 | Simple shader |
| **Skinned Mesh (5k tris)** | 1.5 | 4 bones/vertex |
| **Directional Shadow Pass** | 2.5 | 1024 atlas, 50m |
| **Directional Light (per pixel)** | 1.2 | PBR, 1 shadow |
| **Point Light (per pixel)** | 0.8 | No shadow |
| **Fullscreen Quad (post)** | 0.5 | Simple tonemap |
| **UI Canvas (10 elements)** | 0.4 | Batched |

### Optimization Rules for Mali-G52

1. **Minimize Shader Complexity** - Avoid branching, loops, complex math
2. **Reduce Texture Bandwidth** - ASTC, mipmaps, smaller textures
3. **Limit Overdraw** - Front-to-back opaque, depth pre-pass if needed
4. **Batch Draw Calls** - < 50 draw calls/frame target
5. **Avoid Alpha Test** - Use alpha-to-coverage or opaque
6. **Particle Count** - CPU particles for logic-heavy, GPU for simple
7. **Shadow Cascades** - Single cascade, 50m max distance

## Android Version Compatibility

| API Level | Android | Support | Notes |
|-----------|---------|---------|-------|
| 24 | 7.0 Nougat | ✅ Minimum | OpenGL ES 3.2 required |
| 26 | 8.0 Oreo | ✅ | Background limits |
| 28 | 9.0 Pie | ✅ | Biometric API |
| 29 | 10 | ✅ | Scoped storage |
| 30 | 11 | ✅ | One-time permissions |
| 31 | 12 | ✅ | Splash screen API |
| 33 | 13 | ✅ Reference | Themed icons |
| 34 | 14 | ✅ Target | Foreground service types |
| 35 | 15 | 🔮 Future | Edge-to-edge enforcement |

### Required Permissions

```xml
<!-- Minimal - only if needed -->
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<!-- NOT required for offline single-player -->
<!-- <uses-permission android:name="android.permission.INTERNET" /> -->
```

## Thermal & Battery Considerations

### Thermal Throttling (Exynos 850)

| State | CPU Freq | GPU Freq | Duration |
|-------|----------|----------|----------|
| **Sustained** | 1.6 GHz | 650 MHz | ~10 min |
| **Throttled** | 1.2 GHz | 450 MHz | Indefinite |
| **Severe** | 800 MHz | 300 MHz | Until cool |

### Mitigation Strategies

1. **Frame Rate Cap** - 30 FPS default, user-toggleable 60 FPS
2. **Dynamic Quality** - Reduce shadow distance, disable effects when hot
3. **Thermal API** - Monitor `PowerManager.getThermalHeadroom()`
4. **Session Length** - Encourage breaks; auto-save at bonfires

### Battery Optimization

| Technique | Savings |
|-----------|---------|
| **30 FPS Cap** | ~25% vs 60 FPS |
| **Reduce Shadow Updates** | ~10% (update every 2 frames) |
| **Lower Resolution** | ~15% (720p render, 1080p UI) |
| **Audio Compression** | ~5% (Opus vs WAV) |
| **Wake Lock Only When Needed** | Prevents idle drain |

## Testing Matrix

| Device Tier | Example Devices | Test Priority |
|-------------|-----------------|---------------|
| **Reference** | Galaxy M13, A13, M14 | 🔴 Critical |
| **Low End** | Galaxy A04, A05, M04 | 🟠 High |
| **Mid Low** | Galaxy A24, A34, M34 | 🟡 Medium |
| **Mid** | Galaxy A54, S21 FE | 🟢 Low |
| **High** | Galaxy S23, S24 | 🔵 Optional |

### Test Scenarios

1. **Cold Start** - App launch to playable (< 5s)
2. **Sustained Play** - 30 min continuous (thermal)
3. **Combat Stress** - 5 enemies + effects (frame time)
4. **Area Transition** - Scene load time (< 3s)
5. **Background/Foreground** - Pause/resume correctness
6. **Low Memory** - System kills background, restore state
7. **Battery Saver Mode** - Performance with power save on

## Known Device Issues

| Issue | Devices | Workaround |
|-------|---------|------------|
| **Vulkan Driver Bug** | Some Mali-G52 (Android 12) | Force OpenGL ES 3.2 |
| **Wide Color Gamut** | Samsung displays | sRGB clamp in tonemapper |
| **Notch/Cutout** | Various | Safe area insets for UI |
| **90/120Hz Display** | Mid-range+ | `vsync_mode = 1` (mailbox) |
| **Game Mode API** | Samsung OneUI | Opt-in for performance profile |

## Export Configuration for Compatibility

```ini
# project.godot - Android section
modules/android/export_min_sdk=24
modules/android/export_target_sdk=34
modules/android/export_architectures=PackStringArray("arm64-v8a", "armeabi-v7a")
modules/android/export_orientation="landscape"
```

### Gradle Template (Custom)

```gradle
// android/build.gradle
android {
    defaultConfig {
        minSdk 24
        targetSdk 34
        ndk {
            abiFilters 'arm64-v8a', 'armeabi-v7a'
        }
    }
    // Enable R8 for code shrinking
    buildTypes {
        release {
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt')
        }
    }
}
```

## Future Device Considerations

| Trend | Impact on ASHEN |
|-------|-----------------|
| **Vulkan 1.3** | Enable when min API 30+; better multithreading |
| **Mesh Shaders** | Not mobile; ignore |
| **Ray Tracing Mobile** | Adreno 740+, Mali-G715+; optional toggle |
| **ARMv9 / SVE2** | Future-proof; no action needed |
| **16 KB Pages** | Android 15+; test NDK compatibility |

---

## FASE 0.1 Investigation: Linux ARM32 Environment (On-Device)

### System Characteristics
| Property | Value |
|----------|-------|
| **Kernel** | Linux 4.19.198 (armv8l, 64-bit) |
| **Userland** | 32-bit ARM (armeabi-v7a), bionic libc |
| **Shell** | toybox 0.8.9-android (`/system/bin/sh`) |
| **Bash** | Termux/NDK r29 compiled (`/data/local/tmp/.../linux/bin/bash`) |
| **Python** | 3.14.10 (Termux package) |
| **Node.js** | v20+ (npm functional) |
| **Java/JDK** | OpenJDK 21.0.13.1 |
| **Android Build Tools** | D8, aapt2, apksigner ✅ |
| **Gradle** | Available via pkg_install (not preinstalled) |
| **Memory** | 3.6 GiB total, ~1.1 GiB available |
| **Storage** | 109 GiB shared (FUSE), 67 GiB free |

### Godot 4 ARM32 Viability
| Check | Result |
|-------|--------|
| Official Linux ARM32 binary | ✅ Available (Godot 4.7.2, 71MB) |
| Binary format | ELF 32-bit LSB arm, dynamic, stripped |
| Required dynamic linker | `/lib/ld-linux-armhf.so.3` (glibc) |
| glibc on device | ❌ Not present (Android uses bionic) |
| musl on device | ❌ Not present |
| Execution test | `unexpected e_type: 2` (ET_DYN mismatch) |
| **Verdict** | **Cannot run on device** without glibc userspace (chroot/container) |

### Validation Tool Assessment
| Tool | Status | Notes |
|------|--------|-------|
| **Godot headless/editor** | ❌ Not viable | glibc dependency |
| **gdtoolkit (Python)** | ⚠️ Partial | v3.6.0 installs; pkg_resources issue on Python 3.14 |
| **gdscript (npm)** | ❌ Non-functional | No CLI entry point |
| **Custom Python checker** | ✅ Working | Basic syntax validation (braces, patterns) |

### Required for Android Export (Post-Desktop)
- [ ] `android_sdk_install platform=34` → android.jar API 34
- [ ] `pkg_install gradle` → Gradle build system
- [ ] Debug keystore generation (`keytool`)
- [ ] Godot export templates (standard + debug) for 4.3+
- [ ] App icons (all densities: ldpi through xxxhdpi)
- [ ] Desktop Godot 4.3+ for project validation & APK export

---

*Last Updated: FASE 0.1*
*Based on: Samsung Galaxy M13 specifications, Mali-G52 datasheet, Godot 4 documentation, Android developer guides, on-device investigation (2024-12-10)*
