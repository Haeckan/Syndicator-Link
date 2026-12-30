# Changelog

## 0.3.1
- Localization: English (default) and German (for deDE clients). Chat messages and the options page follow the game language.
- Chat level "Alles" is called "All" in English; `/synlink verbose` accepts `all` and `alles`.

## 0.3.0
- Options page (`/synlink options`): manage partner characters, choose chat verbosity (Minimal / Normal / Alles).
- Partners can be switched off individually; their data is removed from Syndicator and no longer synced.
- Fix: data was requested several times during the first sync (about 40 % fewer messages now).

## 0.2.0
- Automatic partner discovery: all characters of the other account are used as partners, character switches are detected.
- Hidden "player not found" messages while probing offline characters.

## 0.1.0
- First version: sync of Syndicator character data between two accounts via addon whispers.
