# 🎮 Tetris Game - Project Plan

## Overview
Building a casual, accessible Tetris game for Android with swipe controls, customizable themes, and persistent save states.

---

## 🎯 Core Features (Must-Haves)

### Gameplay
- [x] One set speed + adjustable slider in settings
- [x] Block rotation on tap
- [x] Swipe left/right to move piece
- [x] Swipe down to lock/drop piece immediately
- [x] Hold pieces feature
- [x] Next piece preview (at bottom)
- [x] Visual "where block will land" indicator (accessibility aid)
- [x] Game over state with restart option

### Persistence
- [x] Save game state anytime (pause/progress)
- [x] Resume from saved state
- [x] Main menu options: New Game / Continue Game

### Settings (Accessible in-game + settings screen)
- [x] Adjustable speed (slider control)
- [x] Theme styles: Black & White | Rainbow | One Colour (customizable)
- [x] Sound on/off toggle (default ON)
- [x] Optional future: different color palettes

### Menu Structure
```
Main Menu
├── Play
│   ├── New Game
│   └── Continue Game (if saved exists)
├── Settings
└── Quit (with save prompt?)
```

---

## 🎨 Design Decisions Captured

### Controls Philosophy
- **Rotate:** Tap screen wherever → piece rotates
- **Move Left/Right:** Swipe left/right on screen
- **Drop/Dock:** Swipe down → locks piece immediately
- Simple, intuitive, minimal friction

### Settings Philosophy
- Accessible both from Main Menu AND during gameplay (pause menu)
- All customizable options grouped logically
- Defaults that work for most people first

---

## 🚧 Phase 1: MVP Foundation
**Priority:** Get it playable first!

1. Game loop & piece rotation logic
2. Swipe control implementation
3. Hold slot functionality
4. Next piece preview
5. Accessibility "land indicator"
6. Basic save/load system (just store game state to file)
7. Main menu skeleton (play new/continue settings)
8. Sound placeholder (beep tones if possible, else silent fallback)

---

## 🚀 Phase 2: Polish & Features
Once MVP is solid and playable:

1. Settings screen with sliders for speed
2. Theme system (B&W / Rainbow / One Colour)
3. Main menu polish (icons, layout)
4. Sound effects implementation
5. Game over + restart flow
6. Score tracking

---

## 📂 File Structure Plan
```
tetris-game/
├── lib/
│   ├── main.dart
│   ├── screens/
│   │   ├── game_screen.dart
│   │   ├── menu_screen.dart
│   │   └── settings_screen.dart
│   ├── widgets/
│   │   ├── tetris_block.dart
│   │   ├── next_piece_preview.dart
│   │   ├── hold_slot.dart
│   │   └── land_indicator.dart
│   ├── models/
│   │   ├── piece.dart
│   │   └── game_state.dart
│   └── services/
│       └── save_manager.dart
├── assets/
│   └── sounds/
└── PLANNING.md
```

---

## 🧪 Testing Goals (Post-MVP)
- Can I rotate pieces reliably?
- Does the hold slot feel responsive?
- Is the land indicator clear and helpful?
- Does saving/resuming feel instant and safe?
- Do swipe gestures feel natural?

---

## 💡 Fun Extras (Future-ish)
- Different block shapes for new player modes
- Sound effects library
- High score save
- Day/Night theme cycle
- Particle effects on clear lines

---

**Session Note:** 2026-03-12 21:12 — Initial planning captured. Ready to start Phase 1 MVP foundation!