# Click-to-Show Coordinates & Improved Display - Complete ✅

## Features Implemented

### 1. Improved Coordinate Label Appearance
Enhanced visibility and positioning of coordinate labels.

**Improvements:**
- ✅ **Larger font size** - Increased from 10px to 16px
- ✅ **Thicker outline** - Increased from 1px to 2px for better contrast
- ✅ **Better positioning** - Improved centering on isometric tiles
- ✅ **Cleaner calculation** - Uses helper function for consistency

### 2. Click-to-Show Single Coordinate
Click on any tile to see just that tile's coordinate number.

**Features:**
- ✅ **Left click tile** → Shows coordinate in styled popup
- ✅ **Right click** → Hides coordinate
- ✅ **Click empty space** → Hides coordinate
- ✅ **Styled display** - Semi-transparent black background with white border
- ✅ **Larger text** - 18px font for clicked coordinate
- ✅ **Positioned above tile** - Clear visibility

### 3. Dual Display Modes
Two ways to view coordinates based on your needs:

**Click Mode (Normal Usage):**
- Click individual tiles to see their coordinates
- Perfect for normal gameplay/development
- Minimal visual clutter
- Only shows one coordinate at a time

**Debug Mode (C key):**
- Toggle all 400 coordinates on/off
- Useful for debugging and overview
- Shows every tile coordinate simultaneously
- Larger, more visible labels (16px)

## How to Use

### Click-to-Show Coordinate (Primary Method):
1. **Run the game (F5)**
2. **Left click any tile** → Coordinate appears in styled popup
3. **Click another tile** → Previous hides, new shows
4. **Right click** or **click empty space** → Hide coordinate

### Debug Mode (All Coordinates):
1. **Press C key** → Shows all 400 coordinates
2. **Press C again** → Hides all coordinates
3. **Use for debugging** tile positions and layout

### Combined Usage:
- **Generate map (1-5)**
- **Click tiles** to inspect individual coordinates
- **Press C** to see full coordinate grid
- **Press C** to hide grid and continue clicking

## Visual Improvements

### Regular Labels (C key mode):
```
Before:
- 10px font (tiny!)
- 1px outline (barely visible)
- Poor positioning

After:
- 16px font (much more readable!)
- 2px outline (clear contrast)
- Proper tile centering
```

### Single Coordinate (Click mode):
```
Styled Popup:
┌──────────┐
│  10,15   │  ← 18px white text
└──────────┘
   ↑
Semi-transparent black background
White 2px border
Rounded corners
Positioned above tile
```

## Implementation Details

### CoordinateDisplay.gd Changes

#### New Variables:
```gdscript
# Single coordinate display
var single_label: PanelContainer          # Popup container
var single_label_text: Label              # Text inside
var single_coord_visible: bool = false    # Visibility state
var current_shown_coord: HexCoordinate    # Currently shown

# Improved settings
var font_size: int = 16                   # Increased from 10
var label_outline_size: int = 2           # Increased from 1
var single_font_size: int = 18            # Larger for popup
var single_bg_color: Color = Color(0, 0, 0, 0.7)  # Semi-transparent
```

#### New Functions:
```gdscript
create_single_label()                     # Creates styled popup
show_single_coordinate(coord)             # Shows coordinate at tile
hide_single_coordinate()                  # Hides popup
get_tile_at_position(screen_pos)          # Mouse to tile conversion
get_tile_pixel_position(coord)            # Helper for positioning
toggle_mode()                             # Smart toggle between modes
```

### Main.gd Changes

#### New Input Handling:
```gdscript
func _input(event):
    if event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_LEFT:
            handle_tile_click(event.position)      # Show coordinate
        elif event.button_index == MOUSE_BUTTON_RIGHT:
            coordinate_display.hide_single_coordinate()  # Hide
```

#### New Function:
```gdscript
func handle_tile_click(screen_pos):
    var coord = coordinate_display.get_tile_at_position(screen_pos)
    if coord:
        coordinate_display.show_single_coordinate(coord)
    else:
        coordinate_display.hide_single_coordinate()
```

## Controls Reference

| Input | Action | Mode |
|-------|--------|------|
| **Left Click** | Show coordinate of clicked tile | Click Mode |
| **Right Click** | Hide shown coordinate | Click Mode |
| **C key** | Toggle all 400 coordinates | Debug Mode |
| **Click empty space** | Hide coordinate | Click Mode |

## Use Cases

### 1. Normal Development
```
Scenario: Want to reference specific tiles
Solution: Click tiles to see their coordinates
Benefit: Minimal clutter, quick reference
```

### 2. Debugging Layout
```
Scenario: Check if tiles are positioned correctly
Solution: Press C to show all coordinates
Benefit: See entire grid structure at once
```

### 3. Map Design
```
Scenario: Document interesting tile locations
Solution: Click tiles, note coordinates
Benefit: Easy to write down specific positions
```

### 4. Tutorial Creation
```
Scenario: Need to reference tiles in documentation
Solution: Click tiles, take screenshots
Benefit: Clear coordinate labels in images
```

## Console Output

### When Clicking Tiles:
```
✓ Showing coordinate at (5, 10)
✓ Showing coordinate at (12, 8)
✓ Coordinate hidden
```

### When Using C Key:
```
✓ Coordinate display: ON
✓ Coordinate display: OFF
```

## Customization Options

### Change Single Popup Size:
```gdscript
# In CoordinateDisplay.gd, line 26
var single_font_size: int = 18  # Change to 20, 24, etc.
```

### Change Popup Background:
```gdscript
# In CoordinateDisplay.gd, line 25
var single_bg_color: Color = Color(0, 0, 0, 0.7)  # Adjust transparency
```

### Change Regular Label Size:
```gdscript
# In CoordinateDisplay.gd, line 18
var font_size: int = 16  # Change to 14, 18, etc.
```

### Change Label Colors:
```gdscript
# In CoordinateDisplay.gd, lines 19-20
var label_color: Color = Color.WHITE       # Change text color
var label_outline_color: Color = Color.BLACK  # Change outline
```

## Testing Checklist

### Test Click-to-Show:
- [ ] Left click tile → Coordinate appears
- [ ] Popup has black background and white border
- [ ] Text is 18px and readable
- [ ] Positioned above tile clearly
- [ ] Click another tile → Previous hides, new shows
- [ ] Right click → Coordinate hides
- [ ] Click empty space → Coordinate hides

### Test Debug Mode:
- [ ] Press C → All 400 coordinates appear
- [ ] Labels are 16px (larger than before)
- [ ] All positioned correctly on tiles
- [ ] Press C again → All hide

### Test Combined Usage:
- [ ] Click tile while C mode is off → Shows single
- [ ] Press C while single is showing → Shows all, hides single
- [ ] Press C again → Hides all
- [ ] Click again → Single works

## Performance Notes

### Click Mode:
- **Memory:** Only 1 PanelContainer + 1 Label
- **Performance:** Negligible overhead
- **Rendering:** Only redraws on click
- **Recommended:** For normal usage

### Debug Mode (C key):
- **Memory:** 400 Label nodes
- **Performance:** Minimal when hidden
- **Rendering:** All 400 labels when visible
- **Recommended:** For debugging only

## Benefits

### Before:
- ❌ Small 10px text (hard to read)
- ❌ Only toggle all or nothing
- ❌ Visual clutter with all 400 coordinates
- ❌ Thin outline (poor contrast)

### After:
- ✅ Large 16-18px text (clear and readable)
- ✅ Click to show individual coordinates
- ✅ Minimal clutter (one at a time)
- ✅ Styled popup with background
- ✅ Thick outline for better visibility
- ✅ Both modes available (click + debug)

## Complete Control Summary

```
DISPLAY OPTIONS:

Normal Usage:
  [Left Click] - Show coordinate of clicked tile
  [Right Click] - Hide shown coordinate

Debug Mode:
  [C] - Toggle all 400 coordinates

Features:
  • Click mode: One coordinate at a time
  • Debug mode: All coordinates visible
  • Improved fonts: 16-18px (was 10px)
  • Styled popup: Background + border
  • Better positioning: Centered on tiles
```

## Files Modified

1. ✅ **src/Systems/Tilemap/CoordinateDisplay.gd**
   - Added single label system (lines 11-26)
   - Increased font sizes (lines 18, 26)
   - Added create_single_label() (lines 38-78)
   - Improved positioning (lines 104-105, 181-184)
   - Added show/hide functions (lines 186-216)
   - Added get_tile_at_position() (lines 218-236)
   - Added helper functions (lines 181-248)

2. ✅ **src/Scenes/Main.gd**
   - Updated _input() for clicks (lines 90-103)
   - Added handle_tile_click() (lines 316-326)
   - Updated controls display (lines 255-259)

---

**Status: ✅ COMPLETE**
**Click-to-show coordinates with improved styling!**
**Date: 2025-11-12**
