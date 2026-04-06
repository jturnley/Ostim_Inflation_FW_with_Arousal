# Changelog

All notable changes to this project will be documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

---

## [1.0.0] — 2026-04-06

Initial release.

### Added
- Orgasm belly inflation: four-channel belly morph (Belly, BellyMid, BellyUnder, BellyPregnancy) applied on vaginal, anal, and oral orgasm events
- Optional **Require Schlong** gate — restricts orgasm inflation to schlong-equipped actors
- Arousal-based morph scaling during scenes (breasts, nipples, labia/genitals), all removed cleanly on scene end
- NipBGone fade-in at scene start (3BA only)
- LabiaNeat closed-to-open progression with arousal (3BA / GT Softbody)
- Gradual post-scene deflation with configurable delay, rate, and interval
- Mid-scene rapid deflation when penetration action stops
- Up to 20 simultaneous OStim threads tracked
- MCM Helper integration: four pages (General, Orgasm, Arousal, Deflation)
- `ResetAllInflation()` console emergency-reset function
- `OnPlayerLoadGame` alias script for safe re-registration on game load
- `Maintenance()` function for state recovery after save/load mid-scene
- SSEEdit Pascal script (`CreateOStimInflationFWPlugin.pas`) to generate the ESP
- Stub script set in `Tools/StubScripts/` enabling standalone compilation without the full CK source tree
