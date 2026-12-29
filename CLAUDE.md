# CLAUDE.md

<!-- handoff:learnings:begin -->
## Session Learnings (auto-updated by handoff)

### Implicit Rules
- Flutter SDK 3.0+ required
- Android API 24+ (Android 7.0) minimum
- Provider pattern for state management
- Deterministic layout generation (reproducible results)
- Dark theme throughout app
- Auto-save all form inputs
- NBC (National Building Code of India) as default reference
- JSON serialization for all data models
- SVG for plan rendering
- No external API dependencies
- Absolute file paths required for Android environment

### Key Decisions
- Decision: Provider for state management — Reason: Simple, built-in, sufficient for single-user local app without complex async flows
- Decision: Guillotine packing algorithm for Phase 1 — Reason: Deterministic, predictable, easier to debug than constraint solver; advanced optimization deferred to Phase 2
- Decision: Auto-save on form input — Reason: Prevents data loss, mobile-friendly UX without explicit save buttons
- Decision: Generic NBC defaults with warnings — Reason: Covers all 11 sub-categories without category-specific hardcoding; warnings guide user adjustments
- Decision: Dark theme matching prototype — Reason: Professional aesthetic, user specified in original design
- Decision: Bye-law validation in layout engine — Reason: Centralized validation logic, runs at generation time to catch violations
- Decision: Room defaults in utility file — Reason: Separates data from logic, easier to maintain and extend
- Decision: Single result screen adapts by type — Reason: Reduces code duplication across 11 sub-categories

<!-- handoff:learnings:end -->
