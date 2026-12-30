### Added
- **Experimental style for Union, Plasma 6.8's new style engine.** Install with
  `--union` and the KDE apps, System Settings and Discover included, get the
  pills, cards and switches of Lunaria from Union instead of Kvantum. The same
  style serves the light and dark versions and follows the accent of the color
  scheme, also when you switch between light and dark. Union is still in
  development at KDE: Kvantum stays the default, and
  installing again without `--union` goes back to it.

### For developers
- `tools/lunaria/union.py` generates `union/lunaria/` from the tokens and from a
  copy of Breeze's own Union style. How to update and test it:
  `tools/union-src/README.md`.
