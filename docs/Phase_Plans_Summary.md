# Phase Plans Summary - TaskProject3

**Project:** Godot 4.5 Hex-Based Turn-Based Strategy Game
**Inspired by:** EcoGnomix (7-action system, adjacency-based harvesting)
**Last Updated:** 2025-11-25

---

## Project Overview

This is a hex-based 2D strategy game where:
- Players control 3 specialized characters (Hunter, Chopper, Miner)
- Each turn has 7 actions per character
- Characters harvest resources from ADJACENT tiles (not standing on them)
- Game phases: PLANNING → EXECUTING → RESOLUTION
- Upkeep system: Pay food each turn or lose

---

## Phase 1: Turn System Implementation ✅ COMPLETED

### What Was Implemented

**Core Systems:**
- `TurnManager.gd` singleton with game phase state machine
  - PLANNING phase: Player positions characters and assigns resources
  - EXECUTING phase: Characters perform 7 actions simultaneously
  - RESOLUTION phase: Pay upkeep, check win/loss, start next turn
  - GAME_OVER phase: Game ended
- `CharacterManager.gd` for tracking all characters
- 7-action system with 0.3s delays between actions
- Synchronized execution (all characters act at the same time)
- Upkeep system (food expense per turn, increases every 5 turns)
- Loss condition: Food ≤ 0

**Turn System UI:**
- Execute Turn button (center-bottom of screen)
- Phase indicator (top-left: "PLANNING", "EXECUTING", etc.)
- Turn counter (top-right: "Turn: 1")
- Upkeep warning (top-right: "Next upkeep: 5 food")
- Action progress counter (top-left: "Action X/7")

**Testing Setup:**
- Starting resources: 50 food, 50 wood, 50 gold
- Starting upkeep: 5 food per turn

### Files Created
- `src/Systems/TurnBased/TurnManager.gd` (255 lines)
- `src/Systems/Characters/CharacterManager.gd` (107 lines)

### Files Modified
- `src/Scenes/Main.gd` (added turn system integration and UI)
- `src/Systems/Characters/Character.gd` (added `character_class` and `assigned_resource`)
- `src/Systems/Resources/ResourceStatus.gd` (added `actions_remaining`, `exists`, `position` alias)
- `src/Systems/TurnBased/HarvestingSystem.gd` (added `execute_single_harvest_action()`)
- `src/Systems/Game/GameStatus.gd` (set starting resources to 50 each)
- `project.godot` (added TurnManager as AutoLoad)

### Key Code Locations
- Turn execution logic: `TurnManager.gd:87-167`
- Phase transitions: `TurnManager.gd:228-238`
- UI creation: `Main.gd:280-356`
- Execute turn handler: `Main.gd:462-469`

---

## Phase 2: Three Specialized Characters ✅ COMPLETED

### What Was Implemented

**Character System:**
Replaced single Archer with 3 specialized characters:

1. **Hunter** (Archer sprite)
   - Position: (9, 10)
   - Ability: Can hunt animals ONLY (`canHunt = true`)
   - Sprite: `res://Character/Player/Archer_Idle.png`

2. **Chopper** (Warrior sprite)
   - Position: (10, 10)
   - Ability: Can chop trees ONLY (`canChop = true`)
   - Sprite: `res://Character/Player/Warrior_Idle.png`

3. **Miner** (Pawn sprite)
   - Position: (11, 10)
   - Ability: Can mine rocks ONLY (`canMine = true`)
   - Sprite: `res://Character/Player/Pawn_Blue.png`

**Character Properties:**
- Each has `character_class` property set
- Each has abilities set via `set_abilities(canHunt, canChop, canMine)`
- All registered with CharacterManager
- All have selection highlighting system

**Sprite Sheet Handling:**
- Fixed horizontal sprite sheet detection (Archer, Warrior)
- Added grid sprite sheet detection for Pawn_Blue.png (1152x1152, 6x6 grid)
- Auto-scaling to 70px target size

### Files Modified
- `src/Scenes/Main.gd:127-158` (character creation)
- `src/Systems/Characters/CharacterRenderer.gd:83-92` (grid sprite sheet support)

### Key Code Locations
- Character creation: `Main.gd:127-158`
- Grid sprite detection: `CharacterRenderer.gd:83-92`
- Character registration: `Main.gd:219-221`

---

## Phase 3: Adjacency-Based Resource Harvesting 🔄 IN PROGRESS

### Research Completed ✅

**Existing Systems Ready to Use:**
- ✅ Hex adjacency calculations (`HexCoordinate.get_neighbors()`)
- ✅ Character selection system with highlights
- ✅ `Character.assigned_resource` field exists
- ✅ TurnManager already checks assigned_resource during execution
- ✅ Idling behavior already implemented for unassigned characters
- ✅ Mouse click handling with world position conversion

### What Needs Implementation

**1. Resource Highlighting System** (ResourceRenderer.gd)
- Add `resource_highlights` dictionary to store highlight sprites
- Add `show_adjacent_highlights(character)` method
- Add `hide_all_highlights()` method
- Green-cyan color for adjacent harvestable resources
- Yellow color for assigned resources
- z_index = 49 (just below resources at 50)

**2. Click-to-Assign System** (Main.gd)
- Modify `handle_tile_click()` to detect resource clicks when character selected
- Add `assign_resource_to_character(character, resource)` method
- Validate adjacency: `character.position.distance_to(resource.position) <= 1`
- Validate ability: character can harvest this resource type
- Set `character.assigned_resource = resource`
- Update visual feedback (highlight changes color)

**3. Adjacency Validation** (HarvestingSystem.gd)
- Add distance check in `execute_single_harvest_action()`
- If distance > 1: return 0, character idles
- Prevents bugs if assignment system fails

**4. Visual Feedback System**
- When character selected: show highlights for adjacent resources
- When character deselected: hide all resource highlights
- When resource assigned: change highlight color to indicate assignment
- When character moves: update highlights or clear assignment

### Files to Modify
- `src/Systems/Resources/ResourceRenderer.gd` (add highlighting - MAJOR)
- `src/Scenes/Main.gd` (add resource click handling - MEDIUM)
- `src/Systems/TurnBased/HarvestingSystem.gd` (add adjacency check - MINOR)

### Design Decisions
- Resources BLOCK movement (characters must go around)
- Character harvests ONE adjacent resource only (pre-logging system)
- When resource depletes early, character idles for remaining actions
- Assignment cleared if character moves (simpler approach)
- Multiple characters can target same resource (handled by depletion logic)

### Implementation Pattern
Copy character selection highlight system from `CharacterRenderer.gd:117-136` and adapt for resources.

---

## Phase 4: Clustered Resource Placement 📋 PENDING

### Plan

**Goal:** Make resource distribution feel more natural and strategic (like EcoGnomix)

**Implementation:**
- Generate resources in clusters (70-80%)
  - Pick random center point
  - Place 3-5 resources of same type in adjacent hexes
  - Repeat for multiple clusters
- Generate scattered resources (20-30%)
  - Random individual resources across map
  - Ensures variety and exploration

**Benefits:**
- More strategic positioning (set up character near resource cluster)
- Multiple characters can work same cluster
- Rewards planning and efficiency

### Files to Modify
- `src/Scenes/Main.gd` (modify `place_test_resources()` function)

### Algorithm Sketch
```gdscript
func place_clustered_resources():
    # 70% clustered
    for i in range(num_clusters):
        var center = get_random_valid_coordinate()
        var resource_type = pick_random_type()
        var cluster_size = randi_range(3, 5)

        place_resource_at(center, resource_type)
        var neighbors = center.get_neighbors()
        for j in range(cluster_size - 1):
            if j < neighbors.size():
                place_resource_at(neighbors[j], resource_type)

    # 30% scattered
    for i in range(num_scattered):
        var pos = get_random_valid_coordinate()
        var type = pick_random_type()
        place_resource_at(pos, type)
```

---

## Phase 5: Character Info Panel UI 📋 PENDING

### Plan

**Goal:** Show player information about selected character

**UI Elements:**
- Character info panel (right side of screen or bottom-left)
- Display when character is selected:
  - Character name (e.g., "Hunter")
  - Character class with icon
  - Abilities:
    - ✓ Can hunt (if Hunter)
    - ✗ Cannot chop
    - ✗ Cannot mine
  - Current position (q, r coordinates)
  - Assigned resource (if any)
    - Resource type
    - Distance to resource
    - Estimated yield
- Hide when no character selected

**Additional UI (Optional):**
- Win/loss screens
  - Show final statistics
  - Show reason for game over
  - Restart button
  - Return to main menu button
- Help/tutorial overlay
  - Explain game phases
  - Explain character abilities
  - Explain adjacency harvesting

### Files to Modify
- `src/Scenes/Main.gd` (create info panel UI)
- Possibly create new script: `CharacterInfoPanel.gd`

### Design Mockup
```
┌─────────────────────┐
│ HUNTER              │
│ [Archer Icon]       │
│                     │
│ Position: (9, 10)   │
│                     │
│ Abilities:          │
│ ✓ Hunt Animals      │
│ ✗ Chop Trees        │
│ ✗ Mine Rocks        │
│                     │
│ Assigned Resource:  │
│ → Deer at (9, 11)   │
│   Distance: 1 hex   │
│   Yield: ~8 food    │
└─────────────────────┘
```

---

## Implementation Timeline

### Completed
- ✅ Phase 1: Turn System Implementation
- ✅ Phase 2: Three Specialized Characters

### Current Priority
- 🔄 Phase 3: Adjacency-Based Resource Harvesting (IN PROGRESS - research complete)

### Next Steps
1. Implement resource highlighting in ResourceRenderer.gd
2. Add resource assignment in Main.gd
3. Add adjacency validation in HarvestingSystem.gd
4. Test complete adjacency workflow
5. Move to Phase 4 (clustered resources)
6. Move to Phase 5 (character info panel)

---

## Key Architecture Decisions

### 1. Turn-Based Design
- Discrete phases prevent race conditions
- Player can plan entire turn before execution
- All characters act simultaneously (not sequential)
- 7 actions per turn matches EcoGnomix design

### 2. Adjacency-Based Harvesting
- Resources block movement (strategic positioning required)
- Characters harvest from adjacent tiles (not current tile)
- Pre-logging system (assign in PLANNING, execute in EXECUTING)
- Prevents "standing on resource" overlap issues

### 3. Character Specialization
- Each character has ONE ability (not multi-purpose)
- Forces player to use all three characters effectively
- Creates strategic team composition decisions
- Hunter → Animals, Chopper → Trees, Miner → Rocks

### 4. Resource Depletion
- Resources have 7 actions (same as character actions)
- Multiple characters can target same resource
- When depleted, characters idle for remaining actions
- Encourages spread-out resource assignment

### 5. Upkeep System
- Food expense per turn (starts at 5)
- Increases every 5 turns (+1 food)
- Creates pressure to gather food efficiently
- Loss condition: food ≤ 0

---

## Technical Notes

### Godot 4 Differences
- `.get()` method only accepts 1 parameter (not 2 like Godot 3)
  - Old: `dict.get("key", default)`
  - New: `dict["key"] if "key" in dict else default`
- AutoLoad singletons configured in `project.godot`
- TileMapLayer uses `map_to_local()` for hex coordinate conversion

### Hex Coordinate System
- Axial coordinates (q, r)
- Flat-top hex layout
- 6 directions: Right, Upper-right, Upper-left, Left, Lower-left, Lower-right
- Distance formula: `(abs(q1-q2) + abs(r1-r2) + abs(q1+r1-q2-r2)) / 2`

### Signal-Based Architecture
- TurnManager emits: `phase_changed`, `turn_started`, `turn_ended`, `action_executed`, `execution_completed`, `game_over`
- CharacterManager emits: `character_added`, `character_removed`, `character_selected`
- GameStatus emits: `resources_changed`, `level_changed`
- Loose coupling between systems

### Z-Index Layering
- 0: Terrain (base TileMapLayer)
- 20: Environmental assets
- 50: Resources
- 99: Character selection highlights
- 100: Characters
- 1000+: UI elements

---

## Bug Fixes Applied

### Phase 1 Issues
1. CharacterManager type not found → Added `class_name CharacterManager`
2. `.get()` with 2 parameters → Changed to Godot 4 syntax
3. `get_food_expense()` method doesn't exist → Use `food_expense_per_turn` property
4. UI buttons off-screen → Changed to viewport-relative positioning
5. Game over too quickly → Set starting resources to 50 each

### Phase 2 Issues
1. Miner character not visible → Fixed sprite path to `Pawn_Blue.png`
2. Miner sprite garbled → Added grid sprite sheet detection (6x6 grid)

### UI Issues
1. Action progress overlapping Turn counter → Moved to top-left corner at (20, 60)

---

## Future Enhancements (Post-Phase 5)

### Gameplay
- Win conditions (resource thresholds, survival turns, quests)
- Enemy characters or environmental hazards
- Character leveling/upgrades
- More resource types (stone, iron, gems)
- Special abilities (heal, boost, scout)
- Day/night cycle affecting yields

### UI/UX
- Minimap
- Resource yield preview before assignment
- Undo last action in planning phase
- Save/load game state
- Settings menu (volume, controls)
- Tooltips on hover

### Technical
- Animation system for harvesting actions
- Particle effects for resource collection
- Sound effects and music
- Pathfinding for character movement
- Fog of war / vision system
- Procedural map generation

---

## References

- **EcoGnomix**: Steam game that inspired 7-action system and adjacency harvesting
- **Godot Documentation**: https://docs.godotengine.org/
- **Hex Grid Guide**: https://www.redblobgames.com/grids/hexagons/

---

## Notes for Future Development

- Keep debug logging (`DEBUG_MODE = true`) until all phases complete
- Test adjacency system thoroughly before moving to Phase 4
- Consider adding unit tests for hex distance calculations
- Document any new design decisions in this file
- Update "Last Updated" date when making changes
