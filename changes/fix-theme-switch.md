### Fixed
- **Apps keep the Lunaria style when you switch between light and dark**, from
  System Settings, with the automatic day/night mode or with
  `plasma-apply-lookandfeel`. They went back to the square Breeze style; now
  they change to the other Lunaria version, open windows included.

### For developers
- The test session reads `~/.config/kdedefaults`, as a real login does, and
  `testenv.sh switch NAME` checks a light/dark switch and back.
