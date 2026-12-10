# ASHEN - Project Overview

## Project Identity

**ASHEN** is a 3D action RPG for Android inspired by the mechanics and design philosophy of Dark Souls 1. The project emphasizes deliberate combat, interconnected world exploration, and atmospheric medieval dark fantasy setting.

All characters, environments, names, stories, models, and narrative elements are **original creations**.

## Core Pillars

| Pillar | Description |
|--------|-------------|
| **Deliberate Combat** | Weighty, committed animations; stamina management; positioning matters |
| **Interconnected World** | Non-linear exploration; shortcuts; environmental storytelling |
| **Challenging Enemies** | Distinct behaviors; pattern recognition required; fair but unforgiving |
| **Boss Encounters** | Multi-phase fights; unique mechanics; memorable arena design |
| **Character Progression** | Stat allocation; equipment choices; build diversity |
| **Bonfire System** | Checkpoints; resource reset; enemy respawn; fast travel (late game) |
| **Death Mechanics** | Experience/currency loss; retrieval mechanic; consequence without frustration |

## Technical Specifications

| Aspect | Specification |
|--------|---------------|
| **Engine** | Godot 4.3+ |
| **Language** | GDScript |
| **Graphics** | 3D (Compatibility Renderer) |
| **Platform Priority** | Android (ARM64 + ARM32) |
| **Orientation** | Landscape |
| **Model Format** | GLB/glTF 2.0 |
| **Reference Device** | Samsung Galaxy M13 (Exynos 850, Mali-G52 MP1, 4GB RAM) |
| **Minimum Android** | API 24 (Android 7.0) |
| **Target Android** | API 34 (Android 14) |

## Development Phases

| Phase | Focus | Status |
|-------|-------|--------|
| **FASE 0** | Technical Foundation | 🔄 In Progress |
| FASE 1 | Player Controller & Camera | ⏳ Planned |
| FASE 2 | Combat System Foundation | ⏳ Planned |
| FASE 3 | Enemy AI & Behavior | ⏳ Planned |
| FASE 4 | World & Level Design | ⏳ Planned |
| FASE 5 | Progression & Equipment | ⏳ Planned |
| FASE 6 | Boss Encounters | ⏳ Planned |
| FASE 7 | Polish & Optimization | ⏳ Planned |

## Architecture Principles

1. **Modularity** - Systems decoupled via signals and autoloads
2. **Data-Driven** - Configuration over hardcoding
3. **Performance First** - Mobile constraints guide all decisions
4. **No Premature Optimization** - Profile before optimizing
5. **Clean GDScript** - Typed, documented, consistent style
6. **Android-First** - Touch controls, thermal throttling, battery awareness

## Directory Structure

```
ASHEN/
├── project.godot              # Main project configuration
├── scenes/                    # Scene files (.tscn)
├── scripts/
│   ├── core/                  # Core systems (GameManager, InputManager, etc.)
│   ├── player/                # Player controller, stats, equipment
│   ├── combat/                # Combat mechanics, hitboxes, damage
│   ├── enemies/               # Enemy AI, behaviors, data
│   ├── world/                 # World management, bonfires, transitions
│   ├── ui/                    # UI systems, menus, HUD
│   └── save/                  # Save/load system
├── assets/
│   ├── characters/            # Player models, animations
│   ├── environments/          # Level geometry, props
│   ├── enemies/               # Enemy models, animations
│   ├── weapons/               # Weapon models, effects
│   ├── materials/             # Shaders, material presets
│   └── audio/                 # Sound effects, music, ambience
├── resources/                 # Generated resources, themes
├── tests/                     # Test scenes, unit tests
└── docs/                      # Documentation
```

## Current Limitations (FASE 0)

- **Godot Editor not runnable on device** - Linux binaries require glibc; Android uses bionic libc
- **Development workflow** - Edit on desktop with Godot Editor; export/test on device via ADB
- **No visual verification on device yet** - Requires exported APK installation
- **Asset pipeline** - External tools needed for model/texture creation

## Next Steps

1. Complete FASE 0 documentation
2. Set up desktop development environment
3. Begin FASE 1: Player Controller & Camera
4. Establish CI/CD for Android builds

---

*Last Updated: FASE 0 - Technical Foundation*
*Document Version: 1.0*
