# Alpine Rush — Design Spec

**Date:** 2026-08-13  
**Status:** Approved  
**Package:** `com.alpine.rush`  
**Project root:** `<project-root>`

## Product

3D snowboard endless runner for Android. Subway Surfers lanes, colorful cartoon, downhill mountain.

### Core

- 3 lanes, swipe L/R, jump, slide
- Auto downhill, rising speed
- Hazards: block / jump / slide
- Coins and power-ups (magnet, shield, ×2, boost)
- Local + Play Games highscore
- Shop with 6 skins, 3 rotating missions

### Play Games + Sidekick

- Package `com.alpine.rush`
- Play Games Services v2: sign-in, distance leaderboard, 10 achievements
- Play Games Sidekick (new Game Bar overlay) via AAB + Play Console “Sidekick is on by default”
- Local highscore always works without credentials
