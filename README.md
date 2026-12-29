# Architect App — Residential Plan Generator

**Version:** 1.0.0 (Phase 1 Complete)  
**Tech Stack:** Flutter 3.0+ · Android APK  
**Status:** ✅ Screens 0-4 fully functional, basic layout engine working

---

## 📱 What's Working (Phase 1 - Completed)

### ✅ Completed Features:
- **Screen 0:** Home — 11 sub-category selection (1RK to Hostel/PG)
- **Screen 1:** Project info — complete form with all fields
- **Screen 2:** Site & bye-laws — plot dimensions, setbacks, Vastu toggle
- **Screen 3:** Building — structure, floors, stair, lift, parking
- **Screen 4:** Program — house rooms (editable), apartment unit mix, hostel config
- **Screen 5:** Result — plan preview with SVG rendering, stats, error/warning display
- **State Management:** Provider-based app state with auto-save
- **Data Models:** Complete models for all entities
- **Layout Engine:** Basic deterministic guillotine packing algorithm
- **Validation:** Setback checks, coverage validation, room size warnings
- **NBC Defaults:** Generic placeholder values (marked for verification)

### 🎨 UI:
- Dark theme matching prototype
- Responsive forms with proper validation
- Auto-save on all screens
- Bottom navigation (Back/Next)
- Professional architect-focused design

---

## 🚧 Coming in Phase 2 (Next 2-3 Days)

- **Advanced Layout Engine:**
  - Vastu rules implementation (NE pooja, SE kitchen, SW master)
  - Door/window placement with clash detection
  - Plumbing back-to-back grouping
  - Entry-to-living flow logic
  - Multi-floor generation (G+1, G+2, etc.)

- **DXF Export:**
  - Complete AutoCAD-compatible DXF generation
  - Layers (WALL, DOOR, WINDOW, DIM, TEXT, FURN, GRID, HATCH, TITLE)
  - Dimension lines (outer + room-wise)
  - Door/window schedule
  - Title block with project info

- **PDF Preview:**
  - In-app PDF generation with flutter_pdf
  - Multiple sheets (site plan, floor plans, terrace)
  - Scale selection (1:100, 1:50)
  - Paper size (A3/A2/A1)

- **Validation Report:**
  - Detailed validation with auto-fix suggestions
  - Parking ECS calculation
  - FAR compliance
  - Min room sizes per NBC

- **Draft System:**
  - SQLite-based local storage
  - Save/load/delete drafts
  - Project history

---

## 📦 Setup Instructions

### Prerequisites:
- Flutter SDK 3.0 or higher
- Android Studio / VS Code with Flutter extensions
- Android device or emulator (API 24+)

### Installation:

1. **Install Flutter** (if not already installed):
   ```bash
   # Download from https://flutter.dev/docs/get-started/install
   # Or use package manager
   ```

2. **Clone/Navigate to project:**
   ```bash
   cd "/storage/emulated/0/architect app antigem/architect_app"
   ```

3. **Get dependencies:**
   ```bash
   flutter pub get
   ```

4. **Run on device:**
   ```bash
   flutter run
   ```

5. **Build APK:**
   ```bash
   flutter build apk --release
   # APK will be in: build/app/outputs/flutter-apk/app-release.apk
   ```

---

## 📂 Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── project_model.dart
│   ├── site_model.dart
│   ├── building_model.dart
│   ├── program_model.dart
│   ├── room_model.dart
│   └── bye_laws_model.dart
├── screens/                  # UI screens
│   ├── home_screen.dart
│   ├── project_info_screen.dart
│   ├── site_screen.dart
│   ├── building_screen.dart
│   ├── program_screen.dart
│   └── result_screen.dart
├── services/                 # Business logic
│   ├── app_state.dart        # State management
│   └── layout_engine.dart    # Plan generation
├── utils/                    # Utilities
│   ├── theme.dart
│   └── room_defaults.dart
└── widgets/                  # Reusable widgets (Phase 2)
```

---

## 🎯 Sub-Categories Supported

| # | Sub-category | Status |
|---|---|---|
| 1 | 1RK | ✅ Working |
| 2 | 1BHK | ✅ Working |
| 3 | 2BHK | ✅ Working |
| 4 | 3BHK | ✅ Working |
| 5 | 4BHK+ | ✅ Working |
| 6 | Duplex | ✅ Basic (upper floor in Phase 2) |
| 7 | Row House | ✅ Working |
| 8 | Villa / Bungalow | ✅ Working |
| 9 | Farmhouse | ✅ Working |
| 10 | Apartment Building | ✅ Unit mix form (layout in Phase 2) |
| 11 | Hostel / PG | ✅ Program form (layout in Phase 2) |

---

## ⚠️ Important Notes

### NBC 2016 Values:
All NBC values in the code are marked as **placeholders** and need verification from official NBC 2016 / IS 962 documents:
- Min room areas (currently ~102 sqft / 9.5 m²)
- Passage widths (0.9 m)
- Stair dimensions (riser 6"-7", tread 10")
- Lift requirements (G+3+)
- Generic setbacks and coverage limits

### Bye-law Disclaimer:
The app uses **generic defaults** when user doesn't input city-specific bye-laws. Users are warned to verify with their local authority. No city presets are provided by design.

### Construction Disclaimer:
Generated plans are **schematic only** — NOT FOR CONSTRUCTION without review and approval by a licensed architect and local authorities.

---

## 🐛 Known Issues (Phase 1)

1. Layout engine is basic — rooms may overlap in complex cases
2. No door/window placement yet
3. Multi-floor not generated (only ground floor)
4. Apartment & Hostel layouts are placeholder
5. DXF/PDF export placeholders (Phase 2)
6. No draft save/load yet

---

## 📝 Testing

**To test Phase 1:**

1. Launch app
2. Select "3BHK" from home
3. Fill project info (all fields optional for testing)
4. Enter site: 40×50 plot, leave bye-laws blank (auto-fills)
5. Building: keep defaults or change floors to G+1
6. Program: adjust room sizes if needed, or keep defaults
7. Click Next to see generated plan
8. Check stats, errors, warnings

**Expected result:** Plan preview with rooms placed, stats showing coverage ~50-60%, warnings about NBC verification.

---

## 🚀 Next Steps (For You)

1. **Test the app:**
   ```bash
   cd "/storage/emulated/0/architect app antigem/architect_app"
   flutter pub get
   flutter run
   ```

2. **Report any issues** — I'll fix them before Phase 2

3. **Phase 2 starts tomorrow** — advanced engine + DXF/PDF export

---

## 📊 Phase Progress

- **Phase 1 (Complete):** ✅ Core screens + basic engine — **DONE** (Dec 29, 2026)
- **Phase 2 (Next):** Advanced engine + DXF/PDF — Starts Dec 30
- **Phase 3:** Validation + polish + all sub-categories
- **Phase 4:** Testing + fixes

---

## 👨‍💻 Development Notes

**Architecture:** Clean separation of concerns — models, screens, services
**State Management:** Provider (simple, effective for this app size)
**Layout Algorithm:** Guillotine packing (Phase 1), will upgrade to constraint-based in Phase 2
**Determinism:** Same input = same output (critical for architectural work)

---

**Built with ❤️ for Indian architects**

Questions? Issues? Let me know and I'll fix ASAP! 🚀
