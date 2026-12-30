# Translating Lunaria

Lunaria follows the language of Plasma (System Settings, Region & Language). A
text without a translation is shown in English.

## Improve a language

Edit the `msgstr` lines of `translations/<language>.po`, in a text editor or in
Lokalize or Poedit, then:

```bash
python3 tools/generate.py translations
python3 tools/translations.py --check
```

Commit the `.po` file with everything that changed: the compiled `.mo` files and
the names of the packages come from it.

## Add a language

```bash
touch translations/nl.po          # the code of the language: nl, pt_BR...
python3 tools/generate.py translations
```

The new file lists every text. `PLURALS` in `tools/translations.py` has the plural
rule of the languages that do not count like English: add yours if needed.
German, Spanish, Italian and Portuguese are only started (the launcher).

## Writing texts

- In a widget: `i18n("Text")`, `i18n("Until %1", time)`,
  `i18np("%1 minute", "%1 minutes", n)`. Never glue pieces of a sentence.
- The same English word with two meanings: `i18nc("what it is", "Clear")`.
- Outside a widget (wallpaper settings): `i18nd("lunaria", "Text")`.
- In a list that is read later: `QT_TR_NOOP("Text")` there, `i18n(variable)`
  where it is shown.
- Not in a QML singleton, which has no `i18n()`: `timer/TimerWords.qml` shows how
  a widget gives it the texts.
- `i18nd("plasma...")` and the like are texts of KDE, which KDE translates.
- The login screen has SDDM's own words (`sddm/lunaria/Texts.qml`). The clock in
  words is in `tools/qml/words.js`, one function per language.
- Dates and numbers: `Qt.locale().toString(date, format)`. `Qt.formatDate` with a
  format of your own always writes the names of the days in English.

The messages of `install.sh` and `uninstall.sh` in the terminal are in English.

## Trying it

`testenv.sh start fr --lang fr` runs the test session in French
([how](../tools/testenv/README.md)).
