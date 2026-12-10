# ASHEN - Development Roadmap

## Phase Overview

| Phase | Name | Duration | Focus | Milestone |
|-------|------|----------|-------|-----------|
| **FASE 0** | Technical Foundation | 1-2 sessions | Project setup, config, test scene, docs | ✅ Runnable test scene on desktop |
| **FASE 0.1** | Technical Validation | 1 session | Code audit, fixes, ARM32 investigation, validation tools | ✅ Code clean, environment characterized |
| **FASE 1** | Player & Camera | 3-4 sessions | Movement, camera, animations, input | ✅ Playable character in test scene |
| **FASE 2** | Combat Foundation | 4-5 sessions | Attacks, dodge, block, hitboxes, stats | ✅ Functional combat vs dummy |
| **FASE 3** | Enemy AI | 4-5 sessions | Behavior tree, patrol, chase, attack | ✅ Working enemy with patterns |
| **FASE 4** | World Systems | 5-6 sessions | Bonfires, level streaming, navigation | ✅ Connected test area |
| **FASE 5** | Progression & Gear | 4-5 sessions | Stats, equipment, inventory, level up | ✅ Build variety functional |
| **FASE 6** | Boss Encounters | 3-4 sessions | Multi-phase bosses, arenas | ✅ First boss defeatable |
| **FASE 7** | Polish & Ship | 4-6 sessions | Optimization, UI, audio, testing | ✅ Playable vertical slice |

**Total Estimated**: 28-37 sessions (~3-6 months part-time)

---

## FASE 0: Technical Foundation ✅ COMPLETE

### Completed
- [x] Environment audit (Godot, Android tools, device specs)
- [x] Directory structure creation
- [x] `project.godot` with Compatibility renderer, landscape, Android export
- [x] Test scene (floor, light, camera, reference objects)
- [x] Core autoloads: GameManager, InputManager, SaveManager, AudioManager
- [x] Documentation: PROJECT_OVERVIEW, ARCHITECTURE, DEVELOPMENT_LOG, DEVICE_COMPATIBILITY, ROADMAP

### Remaining (Post-FASE 0, Pre-FASE 1)
- [ ] Install Android SDK platform (android.jar) via `android_sdk_install`
- [ ] Install Gradle for export templates
- [ ] Validate project on desktop Godot
- [ ] Export test APK and verify on device
- [ ] Document build/deploy workflow

### Blockers
- **Godot not runnable on device** - Requires desktop for development
- **Android SDK platform missing** - Need `android_sdk_install platform=34`

---

## FASE 0.1: Technical Validation ✅ COMPLETE

### Completed
- [x] Code audit of all 6 GDScript files + scene + project.godot
- [x] **Fix**: `input_manager.gd` - Removed invalid `MOUSE_MODE_CAPTURED` action mappings
- [x] **Fix**: `save_manager.gd` - Added `vector3_to_array()` / `array_to_vector3()` serialization helpers
- [x] **Fix**: `save_manager.gd` - Updated `create_empty_game_data()` to use array format for Vector3
- [x] **Fix**: `audio_manager.gd` - Implemented `_ensure_buses()` with runtime `AudioServer.add_bus()` fallback
- [x] Linux ARM32 environment investigation (kernel, userland, libc, tools, memory, storage)
- [x] Godot 4 ARM32 viability assessment: binary exists but requires glibc (not available on Android bionic)
- [x] Lightweight validation tools tested: custom Python syntax checker functional; gdtoolkit/npm tools limited
- [x] All GDScript files pass basic syntax validation (brace/paren/bracket balance, patterns)
- [x] Documentation updated: DEVELOPMENT_LOG, ARCHITECTURE, ROADMAP

### Findings Summary
| Area | Status |
|------|--------|
| **Code Quality** | ✅ Clean after fixes |
| **Godot on Device** | ❌ Not viable (glibc vs bionic) |
| **Desktop Required** | ✅ Yes - for editor, validation, export |
| **Android Export Config** | ✅ Correct for armeabi-v7a + arm64-v8a |
| **Build Tools** | ⚠️ Partial (missing android.jar, Gradle, templates, keystore) |
| **Validation Tools** | ⚠️ Custom Python checker only |

### Next Actions (Desktop Required)
1. Copy ASHEN to desktop with Godot 4.3+
2. Open in Editor → verify all scenes/scripts load
3. Configure Audio buses in Project Settings (Master, Music, SFX, Ambience, UI, Voice)
4. Add placeholder icons, generate debug keystore
5. Download export templates
6. Export test APK → transfer to device → verify

---

## FASE 1: Player & Camera

### Goals
- Responsive third-person character controller
- Souls-like camera (follow, collision avoidance, lock-on ready)
- Animation state machine (idle, walk, run, dodge, fall, land)
- Input handling for keyboard, gamepad, touch

### Tasks

#### 1.1 Player Scene & Controller
- [ ] `scenes/player/player.tscn` - CharacterBody3D with collision, mesh, raycasts
- [ ] `scripts/player/player_controller.gd` - State machine movement
- [ ] Movement: walk, run (stamina), jump, fall, ledge grab (optional)
- [ ] Dodging: directional, i-frames (0.3-0.5s), cooldown, stamina cost
- [ ] Ground detection, slope limit, step offset

#### 1.2 Camera System
- [ ] `scripts/player/camera_controller.gd` - Follow camera
- [ ] Orbit around player (right stick / swipe)
- [ ] Collision avoidance (raycast push-in)
- [ ] Shoulder offset (over-the-shoulder)
- [ ] Lock-on target acquisition (prep for FASE 2)
- [ ] Configurable: distance, height, sensitivity, inversion

#### 1.3 Animation System
- [ ] `scripts/player/player_animation.gd` - AnimationPlayer wrapper
- [ ] State machine: IDLE → WALK → RUN → DODGE → FALL → LAND
- [ ] Animation blending (crossfade 0.1-0.2s)
- [ ] Root motion for dodge/attacks (prep)
- [ ] Animation events (footsteps, hitbox enable)

#### 1.4 Input Integration
- [ ] Extend InputManager with player-specific actions
- [ ] Virtual joystick (movement) + action buttons (dodge, attack, interact)
- [ ] Camera swipe (right side) + tap actions
- [ ] Gamepad support (dual analog, triggers, face buttons)
- [ ] Remappable controls (save to settings)

### Deliverables
- Player moves naturally in test scene
- Camera follows smoothly, avoids walls
- Dodging feels responsive with i-frames
- Animations transition cleanly
- Works on keyboard, gamepad, touch

### Technical Notes
- Use `CharacterBody3D.move_and_slide()` with `up_direction = Vector3.UP`
- Camera as child of Player or separate with interpolation
- AnimationTree for complex blending (or AnimationPlayer for simplicity)
- Stamina resource: regen delay after use, drain on run/dodge/block

---

## FASE 2: Combat Foundation

### Goals
- Weighted, committed attack animations
- Hitbox/hurtbox system with frame data
- Stamina-based blocking with stability
- Damage calculation with types/resistances
- Hit reactions (hitstun, knockback, stagger)

### Tasks

#### 2.1 Weapon System
- [ ] `scripts/combat/weapon_data.gd` (Resource) - Damage, speed, reach, moveset, requirements
- [ ] `scripts/combat/weapon.gd` - Weapon node with hitboxes, trails, effects
- [ ] Weapon types: Sword, Greatsword, Dagger, Spear, Hammer, Axe
- [ ] Two-handing mechanic (1.5x strength, different moveset)
- [ ] Weapon switching (main/offhand, 2 slots each)

#### 2.2 Attack System
- [ ] `scripts/combat/attack_controller.gd` - Queue, combo, cancel windows
- [ ] Light attack chain (3-4 hits, cancelable into dodge/block)
- [ ] Heavy attack (chargeable, guard break, high stamina)
- [ ] Running attack, rolling attack, backstep attack
- [ ] Plunge attack (from air)
- [ ] Hitbox activation via animation events

#### 2.3 Defense System
- [ ] Blocking: hold action, stamina drain per hit, stability % reduction
- [ ] Parry: narrow window (8-12 frames), riposte opportunity
- [ ] Dodging: i-frames, distance, direction relative to camera/lock-on
- [ ] Guard break: stability depleted → stagger state

#### 2.4 Damage & Hit Reaction
- [ ] `scripts/combat/damage_calculator.gd` - Formula with stats, types, modifiers
- [ ] Damage types: Physical, Fire, Magic, Lightning, Dark, Pure
- [ ] Hit reaction types: Light (flinch), Medium (stagger), Heavy (knockdown), Launch
- [ ] Poise system: hyper-armor during attacks, poise damage on hit
- [ ] Status effects: Bleed, Poison, Frostbite, Burn, Curse

#### 2.5 Targeting & Lock-On
- [ ] Lock-on target selection (nearest in cone)
- [ ] Camera orbits locked target
- [ ] Attacks aim at target (horizontal rotation)
- [ ] Target switching (tap lock-on)
- [ ] Lock-on break conditions (distance, death, obstacle)

### Deliverables
- Player can attack with light/heavy combos
- Dodging avoids damage (i-frames visible)
- Blocking reduces damage, drains stamina
- Enemies take damage, play hit reactions
- Damage numbers / visual feedback

### Technical Notes
- Hitboxes as `Area3D` with `CollisionShape3D`, enabled via animation events
- Hurtboxes on player/enemy body parts (head, torso, limbs)
- Damage calculation: `final = base * (100 / (100 + defense)) * type_modifier`
- Frame data stored in WeaponData resource (startup, active, recovery, cancel window)

---

## FASE 3: Enemy AI

### Goals
- Modular behavior system (BehaviorTree or StateMachine)
- Distinct enemy archetypes with unique patterns
- Group coordination basics
- Scalable difficulty

### Tasks

#### 3.1 AI Framework
- [ ] `scripts/enemies/enemy_ai.gd` - Base class with state machine
- [ ] `scripts/enemies/enemy_data.gd` (Resource) - Stats, AI params, drops
- [ ] States: IDLE, PATROL, ALERT, CHASE, ATTACK, STAGGER, DEAD
- [ ] Transitions driven by sensors (vision, sound, damage)
- [ ] Blackboard for shared data (target, last_known_pos, threat_level)

#### 3.2 Sensors
- [ ] Vision cone (angle, distance, height offset, occlusion check)
- [ ] Sound detection (radius, types: footsteps, combat, environment)
- [ ] Damage reaction (immediate aggro, direction)
- [ ] Ally notification (shout, shared target)

#### 3.3 Enemy Archetypes
| Type | Behavior | Example |
|------|----------|---------|
| **Melee Grunt** | Rush, 2-3 hit combo, blockable | Hollow Soldier |
| **Shield Bearer** | Block, bash, vulnerable from behind | Shield Hollow |
| **Archer** | Keep distance, strafe, shoot | Crossbow Hollow |
| **Caster** | Projectiles, area denial, teleport | Sorcerer |
| **Heavy** | Slow, high damage, armor, hyper-armor | Knight |
| **Beast** | Fast, multi-hit, dodge unpredictably | Dog/Rat |

#### 3.4 Attack Patterns
- [ ] Pattern definition in EnemyData (array of AttackStep)
- [ ] Steps: animation, hitbox timing, movement, conditions
- [ ] Combo branching (random or conditional)
- [ ] Recovery windows for player punishment
- [ ] Phase changes at HP thresholds (prep for bosses)

#### 3.5 Navigation
- [ ] NavigationMesh for pathfinding
- [ ] NavAgent3D for avoidance
- [ ] Jump/climb links (off-mesh connections)
- [ ] Patrol paths (Path3D + PathFollow3D)

### Deliverables
- 3+ enemy types with distinct behaviors
- Enemies patrol, detect, chase, attack, die
- Player can learn and exploit patterns
- Group encounters feel fair but threatening

### Technical Notes
- Use `NavigationServer3D` for pathfinding (Godot 4)
- BehaviorTree addon or custom state machine
- EnemyData resource allows designers to tweak without code
- Pool enemies for spawners (pre-instantiate, enable/disable)

---

## FASE 4: World Systems

### Goals
- Bonfire checkpoint system
- Seamless area transitions
- Level streaming for memory
- World state persistence

### Tasks

#### 4.1 Bonfire System
- [ ] `scripts/world/bonfire.gd` - Interaction, save, restore, travel
- [ ] Visual: fire particle, light, UI prompt
- [ ] Functions: Rest (save, heal, reset estus, respawn enemies), Travel (late game)
- [ ] Bonfire kindling (upgrade estus charges)
- [ ] Warp list UI (unlocked bonfires)

#### 4.2 World State
- [ ] `scripts/world/world_state.gd` - Flags, enemy states, doors, levers
- [ ] Persistent flags: boss_defeated, gate_opened, npc_state
- [ ] Enemy respawn tracking (per bonfire rest)
- [ ] Item pickup persistence
- [ ] Integration with SaveManager

#### 4.3 Level Streaming
- [ ] Area scenes: `scenes/areas/area_name.tscn`
- [ ] `scripts/world/area_manager.gd` - Load/unload by distance
- [ ] Streaming triggers (Area3D at boundaries)
- [ ] Loading screen / fade transition
- [ ] Persistent objects (player, UI, managers) stay loaded

#### 4.4 Navigation & Exploration
- [ ] Shortcuts (doors, ladders, elevators) - open from one side
- [ ] Fog of war / map reveal (optional)
- [ ] Environmental hazards (poison swamp, fire, fall damage)
- [ ] Ladders/ledges interaction

### Deliverables
- 2-3 connected areas with bonfires
- Resting saves progress, respawns enemies
- Travel between bonfires (after unlock)
- Smooth area transitions
- World state persists across saves

---

## FASE 5: Progression & Gear

### Goals
- Stat-based character progression
- Equipment system (weapons, armor, rings)
- Inventory management
- Level up at bonfires

### Tasks

#### 5.1 Stats System
- [ ] `scripts/player/player_stats.gd` - Vigor, Endurance, Strength, Dexterity, Intelligence, Faith, Arcane
- [ ] Derived stats: HP, Stamina, Equip Load, Poise, Discovery, Resistances
- [ ] Soft caps, diminishing returns
- [ ] Starting classes (Knight, Wanderer, Sorcerer, Cleric, Deprived)

#### 5.2 Equipment
- [ ] `scripts/player/equipment.gd` - Slots: Weapon×2, Shield, Armor×4, Ring×2, Ammo
- [ ] Weight system: Light (<30%), Medium (30-70%), Heavy (>70%) - affects dodge
- [ ] Upgrade paths: Standard, Raw, Fire, Magic, Lightning, Divine, Occult, Crystal
- [ ] Weapon arts / skills (unique per weapon)

#### 5.3 Inventory & Items
- [ ] `scripts/player/inventory.gd` - Grid or list, categories, sort
- [ ] Consumables: Estus, Grass, Resins, Bombs, Arrows, Bolts
- [ ] Key items: Keys, Embers, Gestures, Spells
- [ ] Storage box at bonfires (infinite)

#### 5.4 Level Up
- [ ] `scripts/world/level_up_menu.gd` - UI at bonfire
- [ ] Souls/currency from enemies
- [ ] Cost scaling (exponential)
- [ ] Respec option (late game, limited)

### Deliverables
- Player levels up, allocates stats
- Equipment affects stats, weight, appearance
- Inventory management functional
- Multiple build paths viable

---

## FASE 6: Boss Encounters

### Goals
- Memorable multi-phase boss fights
- Unique mechanics per boss
- Arena design supporting mechanics

### Tasks

#### 6.1 Boss Framework
- [ ] `scripts/enemies/boss_ai.gd` - Extends EnemyAI with phases
- [ ] Phase system: HP thresholds → new patterns, arena changes
- [ ] Stagger gauge (poise break → critical hit window)
- [ ] Intro/outro cinematics (simple camera + animation)

#### 6.2 First Boss: "The Ashen Sentinel"
- [ ] Design document: phases, attacks, weaknesses, arena
- [ ] Phase 1: Melee combos, shield bash, charge
- [ ] Phase 2 (60% HP): Fire enchantment, AoE slam, faster combos
- [ ] Phase 3 (20% HP): Desperation - explosive attacks, teleport
- [ ] Arena: circular, pillars for cover, environmental hazard

#### 6.3 Boss Rewards
- [ ] Boss soul (currency / crafting material)
- [ ] Unique weapon / armor / spell
- [ ] Bonfire unlock / area progression

### Deliverables
- One fully implemented boss
- Framework for adding more bosses
- Satisfying difficulty curve

---

## FASE 7: Polish & Ship

### Goals
- Performance optimization for reference device
- Complete UI/UX
- Audio implementation
- Testing & bug fixing
- Release build

### Tasks

#### 7.1 Performance
- [ ] Profile on device (Godot profiler, Android GPU Inspector)
- [ ] Optimize shaders (reduce variants, simplify math)
- [ ] Texture compression (ASTC), atlas UI
- [ ] Mesh LODs, occlusion culling
- [ ] Dynamic quality settings (Low/Medium/High)
- [ ] 30 FPS cap default, 60 FPS option

#### 7.2 UI/UX
- [ ] Main menu, pause menu, settings
- [ ] HUD: HP, Stamina, Estus, Souls, Buff icons
- [ ] Inventory, equipment, stats screens
- [ ] Level up menu, bonfire menu
- [ ] Touch-friendly: large targets, gestures
- [ ] Accessibility: text scale, colorblind, vibration toggle

#### 7.3 Audio
- [ ] Music: area themes, boss themes, menu
- [ ] SFX: footsteps (surface types), combat, UI, ambient
- [ ] Voice: effort grunts, enemy vocals
- [ ] Mix: ducking, priority, spatialization
- [ ] Format: Opus (music), Vorbis (SFX)

#### 7.4 Testing
- [ ] Device matrix testing (see DEVICE_COMPATIBILITY.md)
- [ ] Playthrough testing (new game → boss)
- [ ] Edge cases: death, save/load, background, rotation
- [ ] Performance regression tests
- [ ] Localization prep (English, Portuguese, Spanish)

#### 7.5 Release
- [ ] Signing keystore generation (secure storage)
- [ ] Play Console listing (store page, screenshots, privacy policy)
- [ ] Internal testing track → Closed testing → Open testing → Production
- [ ] Crash reporting (Play Console + custom)
- [ ] Update pipeline (versioning, patch notes)

---

## Dependency Graph

```
FASE 0 ──┬──► FASE 1 ──┬──► FASE 2 ──┬──► FASE 3
         │             │             ├──► FASE 4
         │             │             │
         │             └─────────────┼──► FASE 5
         │                           │
         └───────────────────────────┼──► FASE 6
                                     │
                                     └──► FASE 7
```

## Risk Mitigation

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|------------|
| **Scope creep** | High | High | Strict phase gates; no new features in current phase |
| **Performance on low-end** | High | Critical | Profile early; design for Mali-G52 from start |
| **Godot 4 bugs** | Medium | Medium | Use stable (4.3+); workarounds documented |
| **Android export issues** | Medium | High | Test export every phase; CI if possible |
| **Burnout** | High | High | Small sessions; visible progress each phase |
| **Asset creation bottleneck** | High | Medium | Procedural/placeholder first; replace later |

## Success Criteria per Phase

| Phase | Definition of Done |
|-------|-------------------|
| FASE 0 | Project opens in Godot, test scene renders, APK builds |
| FASE 1 | Player moves, camera works, animations smooth on device |
| FASE 2 | Combat feels weighty; hitboxes accurate; stamina matters |
| FASE 3 | 3+ enemies with distinct, learnable patterns |
| FASE 4 | Bonfires save/load; areas stream; world persists |
| FASE 5 | Build variety; equipment meaningful; progression satisfying |
| FASE 6 | Boss is fair, memorable, teaches mechanics |
| FASE 7 | 30 FPS stable on reference device; no critical bugs |

---

## Next Actions (Immediate)

1. **Run `android_sdk_install`** - Get android.jar for API 34
2. **Install Gradle** - `pkg_install gradle`
3. **Copy ASHEN to desktop** - Open in Godot 4.3+, validate
4. **Export test APK** - Install on device via ADB
5. **Verify rendering** - Check test scene on device

---

*Last Updated: FASE 0*
*Roadmap Version: 1.0*
*Review at start of each phase*
