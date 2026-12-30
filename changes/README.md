# Release notes in progress

One file per branch, `<type>-<name>.md` (`feat-gtk-theme.md` for the branch
`feat/gtk-theme`), written for users, with any of these headings:

```markdown
### Added
- **GTK apps follow Lunaria.** What changes, and where to see it.

### Changed
### Fixed
### For developers
```

`tools/changelog.py X.Y.Z` joins them into the section of a release in
`CHANGELOG.md`. Only the release branch runs it and changes `VERSION`.
