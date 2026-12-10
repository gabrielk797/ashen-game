# ASHEN - Architecture Documentation

## Overview

This document describes the technical architecture of ASHEN, including system design, data flow, and implementation patterns. It serves as a reference for maintaining consistency across development phases.

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        GAME LOOP (60 FPS)                       │
├─────────────────────────────────────────────────────────────────┤
│  InputManager → PlayerController → CombatSystem → WorldManager  │
│       ↑              ↑                ↑              ↑          │
│       └──────────────┴────────────────┴──────────────┘          │
│                            │                                     │
│                    ┌───────▼───────┐                             │
│                    │  GameManager  │  (State Machine)            │
│                    └───────┬───────┘                             │
│                            │                                     │
│         ┌──────────────────┼──────────────────┐                 │
│         ▼                  ▼                  ▼                 │
│   ┌──────────┐       ┌──────────┐       ┌──────────┐           │
│   │ SaveMgr  │       │AudioMgr  │       │  UI Mgr  │           │
│   └──────────┘       └──────────┘       └──────────┘           │
└─────────────────────────────────────────────────────────────────┘
```

## Core Systems (Autoloads)

### GameManager (`scripts/core/game_manager.gd`)
- **Responsibility**: Global game state machine, scene transitions, pause/resume
- **Signals**: `game_paused`, `game_resumed`, `game_over`
- **State**: `GameState` enum (MAIN_MENU, PLAYING, PAUSED, GAME_OVER, LOADING)

### InputManager (`scripts/core/input_manager.gd`)
- **Responsibility**: Centralized action mapping, keyboard/mouse/touch abstraction
- **Key Feature**: Virtual joystick support for Android touch controls
- **Actions**: Movement, combat, camera, UI navigation, system

### SaveManager (`scripts/save/save_manager.gd`)
- **Responsibility**: JSON-based save/load with metadata, slot management
- **Format**: Versioned JSON with timestamp, game_data payload
- **Slots**: 10 slots, quick save/load support
- **Serialization Helpers**: `vector3_to_array(v: Vector3) -> Array[float]` and `array_to_vector3(arr: Array) -> Vector3` for JSON-compatible Vector3 storage
- **Data Schema** (from `create_empty_game_data()`):
  ```json
  {
    "player": {
      "position": [0.0, 0.0, 0.0],
      "rotation": [0.0, 0.0, 0.0],
      "stats": {},
      "inventory": [],
      "equipment": {},
      "bonfire_last": ""
    },
    "world": {
      "current_scene": "",
      "flags": {},
      "enemies_defeated": [],
      "items_collected": []
    },
    "progress": {
      "playtime": 0.0,
      "deaths": 0,
      "bonfires_lit": []
    }
  }
  ```

### AudioManager (`scripts/core/audio_manager.gd`)
- **Responsibility**: Bus-based audio, music crossfading, 3D/2D SFX, ambience
- **Buses**: Master, Music, SFX, Ambience, UI, Voice
- **Features**: Volume control per bus, fade transitions, auto-cleanup
- **Bus Initialization**: Runtime fallback via `AudioServer.add_bus()` if not configured in Project Settings; volumes applied on init
- **Configuration Required**: In Project Settings → Audio → Buses, create 6 buses (Master, Music, SFX, Ambience, UI, Voice) with Master as root

## Player Architecture

```
Player (CharacterBody3D)
├── PlayerController (script)          # Movement, input handling
├── PlayerStats (resource)             # Health, stamina, stats
├── PlayerEquipment (resource)         # Weapon, armor, rings
├── PlayerAnimation (AnimationPlayer)  # Animation state machine
├── Camera3D (child)                   # Follow camera
├── HitboxComponent (Area3D)           # Hurtbox for taking damage
├── WeaponSocket (Node3D)              # Weapon attachment point
└── InteractionRay (RayCast3D)         # Interaction detection
```

### PlayerController States
- `IDLE` - Standing still
- `WALKING` - Moving with analog input
- `RUNNING` - Sprinting (stamina cost)
- `DODGING` - Invincibility frames, directional
- `ATTACKING` - Committed animation, cancel windows
- `BLOCKING` - Stamina drain on hit, stability
- `INTERACTING` - Locked animation
- `DEAD` - Death animation, respawn logic

## Combat System

### Damage Pipeline
```
Attacker → Hitbox (Area3D) → [Collision] → Target Hurtbox (Area3D)
                                              │
                                              ▼
                                    DamageCalculator (static)
                                              │
                                              ▼
                                    Target.take_damage(amount, type, source)
                                              │
                                              ▼
                                    HitReaction (knockback, hitstun, effects)
```

### Damage Types
| Type | Description | Resistance Stat |
|------|-------------|-----------------|
| Physical | Standard weapon damage | Physical Defense |
| Fire | Burning, lingering | Fire Resistance |
| Magic | Spell damage | Magic Resistance |
| Lightning | Stun chance | Lightning Resistance |
| Dark | Status effects | Dark Resistance |
| Pure | Ignores defenses | None |

### Hitbox/Hurtbox System
- **Hitbox**: Area3D on weapon, enabled during attack frames
- **Hurtbox**: Area3D on character body parts
- **Collision Layers**: Player attacks hit Enemies; Enemy attacks hit Player
- **Hit Data**: Damage, type, knockback, hitstun, element, source reference

## Enemy Architecture

```
Enemy (CharacterBody3D)
├── EnemyAI (script)                    # Behavior tree / state machine
├── EnemyData (Resource)                # Stats, resistances, drops
├── EnemyAnimation (AnimationPlayer)    # Animation state machine
├── PatrolPath (Path3D, optional)       # Patrol routes
├── DetectionZone (Area3D)              # Aggro range
├── AttackHitboxes (Area3D[])           # Weapon hitboxes
├── Hurtboxes (Area3D[])                # Body part hurtboxes
└── LootDropper (script)                # Drop table handling
```

### AI States
- `IDLE` - Waiting, ambient animations
- `PATROL` - Following path
- `ALERT` - Investigating noise/sight
- `CHASE` - Moving to attack range
- `ATTACK` - Executing attack pattern
- `STAGGERED` - Hit reaction, vulnerable
- `DEAD` - Death sequence, loot drop

### Behavior Patterns (Data-Driven)
Each enemy type defines:
- Attack patterns (sequence, timing, conditions)
- Movement speeds per state
- Detection ranges (sight, sound)
- Resistance/weakness table
- Drop table with weights

## World System

### Scene Structure
```
World (Node3D)
├── LevelGeometry (StaticBody3D + MeshInstance3D)
├── NavigationMesh (NavigationRegion3D)
├── Bonfires (Area3D + script)          # Checkpoints
├── EnemySpawners (Node3D + script)     # Spawn management
├── ItemPickups (Area3D + script)       # World items
├── FogVolumes (Volume3D)               # Atmospheric fog
├── LightProbes (LightmapGI)            # Baked lighting
└── Transitions (Area3D)                # Scene boundaries
```

### Bonfire System
- **Activation**: Player interacts → saves game, respawns enemies, restores resources
- **Fast Travel**: Unlocked after specific progression milestone
- **Data Stored**: Position, world state flags, enemy states

### Level Streaming
- **Additive Scenes**: Sub-levels loaded/unloaded based on distance
- **Loading Zones**: Triggered by player proximity
- **Memory Budget**: Target < 500MB on reference device

## Rendering Pipeline (Compatibility Renderer)

### Settings (project.godot)
```ini
rendering/renderer/rendering_method="compatibility"
rendering/quality/shadows/atlas_size=1024
rendering/limits/rendering/max_renderable_lights=16
rendering/quality/ssao/enable=false
rendering/quality/ssr/enable=false
rendering/quality/volumetric_fog/enable=false
```

### Mobile Optimizations
- **Baked Lighting**: LightmapGI for static geometry
- **Shader Variants**: Minimal, pre-compiled
- **Texture Compression**: ASTC for Android (ETC2 fallback)
- **LOD System**: Mesh LOD for distant objects
- **Culling**: Frustum + occlusion (if supported)
- **Batch Groups**: Static mesh merging

### Target Frame Budget (30 FPS = 33.3ms)
| Stage | Budget |
|-------|--------|
| CPU Game Logic | 8ms |
| CPU Render Prep | 5ms |
| GPU Vertex | 6ms |
| GPU Fragment | 10ms |
| GPU Post-Process | 2ms |
| **Total** | **~31ms** |

## Input Architecture

### Action Map (InputMap)
All gameplay actions defined in InputManager, mapped to:
- **Keyboard/Mouse**: WASD, Space, J/K/L, Mouse, Escape
- **Gamepad**: Left stick, Face buttons, Triggers, D-pad
- **Touch**: Virtual joystick (left), Action buttons (right), Swipe camera

### Virtual Joystick (Android)
- **Left Zone**: Movement (deadzone, radius configurable)
- **Right Zone**: Camera look (swipe) + Action taps
- **Gestures**: Tap = Light Attack, Hold = Heavy, Double-tap = Dodge

## Save Data Schema

```json
{
  "version": 1,
  "timestamp": 1700000000,
  "timestamp_iso": "2024-01-15 14:30:00",
  "game_data": {
    "player": {
      "position": [x, y, z],
      "rotation": [x, y, z],
      "stats": { "vigor": 15, "endurance": 12, ... },
      "inventory": [ { "item_id": "sword_01", "quantity": 1 }, ... ],
      "equipment": { "weapon_main": "sword_01", "armor_chest": "armor_01", ... },
      "bonfire_last": "bonfire_undead_burg"
    },
    "world": {
      "current_scene": "res://scenes/areas/undead_burg.tscn",
      "flags": { "boss_taurus_defeated": true, "gate_opened": false },
      "enemies_defeated": ["enemy_001", "enemy_002"],
      "items_collected": ["item_estus_flask", "item_key_01"]
    },
    "progress": {
      "playtime": 3600.5,
      "deaths": 12,
      "bonfires_lit": ["bonfire_undead_burg", "bonfire_firelink"]
    }
  }
}
```

## Resource Management

### Resource Types
- **EnemyData** (Resource): Stats, AI params, drops
- **WeaponData** (Resource): Damage, moveset, requirements
- **ArmorData** (Resource): Defense, weight, poise
- **ItemData** (Resource): Consumables, keys, materials
- **SpellData** (Resource): Magic, miracles, pyromancies
- **LevelData** (Resource): Enemy placements, item locations

### Loading Strategy
- **Preload**: Core resources (player, basic enemies, UI)
- **Lazy Load**: Area-specific resources on scene load
- **Cache**: Reference-counted, auto-free on scene change

## Networking (Future)

Not in scope for initial release. Architecture supports:
- **Peer-to-peer** for co-op (max 3 players)
- **Dedicated server** for PvP (optional)
- **Ghost system** for async multiplayer (bloodstains, messages)

## Testing Strategy

### Unit Tests (`tests/`)
- Damage calculation
- Stat formulas
- Save/load serialization
- Inventory logic

### Integration Tests
- Scene loading/unloading
- Combat flow (attack → hit → reaction → death)
- Bonfire activation → save → respawn

### Performance Tests
- Frame time profiling (on device)
- Memory tracking
- Battery/thermal monitoring

## Configuration Files

| File | Purpose |
|------|---------|
| `project.godot` | Engine settings, input map, Android export |
| `export_presets.cfg` | Export templates, keystore (gitignored) |
| `scripts/core/*.gd` | Autoload singleton initialization order |
| `resources/theme.tres` | UI theme (colors, fonts, styles) |
| `scripts/save/save_manager.gd` | Save data schema, version, serialization helpers |

---

*Last Updated: FASE 0.1*
*Architecture Version: 1.1*
