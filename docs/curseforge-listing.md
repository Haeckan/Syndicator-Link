# Syndicator Link – CurseForge-Upload

Alles zum Kopieren in die Felder auf CurseForge (Projekt anlegen unter *Author Console → Create Project → World of Warcraft → Addon*).

## 1. Projektangaben

| Feld | Wert |
|---|---|
| Projektname | Syndicator Link |
| Slug (URL) | `syndicator-link` |
| Kategorie | Bags & Inventory (optional zusätzlich: Miscellaneous) |
| Lizenz | MIT (liegt als `LICENSE.txt` im Paket; Copyright-Name dort bei Bedarf anpassen) |
| Projekt-Logo | `SyndicatorLink-logo-400.png` |
| Quellcode-/Issues-Link | optional, z. B. ein GitHub-Repo, falls du eines anlegst |

**Kurzbeschreibung** (Summary, max. 250 Zeichen):

> Companion for Syndicator: syncs character inventory data (bags, bank, mail, gold) between two WoW accounts via addon whispers – automatically, with partner detection, options page and adjustable chat output.

Deutsche Variante:

> Begleiter für Syndicator: gleicht Charakterdaten (Taschen, Bank, Post, Gold) zwischen zwei WoW-Accounts automatisch per Addon-Whisper ab – mit Partnererkennung, Optionsseite und einstellbaren Chat-Meldungen.

## 2. Beziehungen (Relationships)

- **Required Dependency:** Syndicator (Projektseite von plusmouse auf CurseForge)
- **Optional Dependency:** Baganator

## 3. Beschreibung (Projektseite, Englisch)

```markdown
# Syndicator Link

**Syncs your Syndicator character data between two WoW accounts – automatically.**

Syndicator tracks bags, bank, mail, auctions and gold of every character, but only for the account it runs on. If you play two accounts (for example on one PC), the characters of the other account are invisible in your tooltips and item searches. Syndicator Link closes that gap: both accounts exchange their Syndicator data while you play, so all your characters show up on both sides.

## Features
- Automatic sync of all characters between two accounts, no manual export/import
- Only changed characters are transferred (hash comparison), compressed and throttled
- Partner detection: you enter one character of the other account once, all other characters are found automatically – character switches are handled
- Options page to switch individual partner characters on or off
- Adjustable chat output (Minimal / Normal / All)
- Available in English and German (follows the game client language)
- Synced characters appear in Syndicator tooltips and searches (and in Baganator, if you use it)
- Your own characters are never overwritten

## Setup (once per account)
1. Install Syndicator and Syndicator Link on **both** accounts.
2. Log in on each account and enter one character name of the *other* account:
   `/synlink partner CharacterName`
3. That's it. Sync starts automatically a few seconds after login and repeats every two minutes.

## Commands
- `/synlink options` – open the options page
- `/synlink status` – show active partner, number of synced characters
- `/synlink sync` – start a sync right now
- `/synlink partner <Name>` – set the start partner
- `/synlink verbose minimal|normal|all` – chat output level
- `/synlink reset` – remove all synced characters of the other account

## Chat output levels
- **Minimal** – status at login only
- **Normal** – status at login plus one message about the first sync per login
- **All** – every message (partner online/offline, every received batch)

## How it works
Data is sent as addon whispers between one online character of each account. Messages are serialized, compressed and split into small chunks with a pause in between to respect server throttling. A full first sync of about ten characters takes roughly 20 seconds, later syncs only transfer what changed.

## Requirements and limitations
- Syndicator is required (not included, install it separately)
- Both accounts must be online at the same time, on the same realm and faction (whisper limitation)
- Data is only exchanged while both accounts are logged in; each side keeps the last received state
- Guild banks and Warband data are not synced yet
- Developed and tested on WoW Forever (Camelot). The Interface versions match those of Syndicator, but other clients are untested – feedback welcome
- Addon whispers may be restricted by the game in some situations (e.g. during encounters); sync resumes afterwards

## Privacy
No data leaves the game. Data is only accepted from the start partner you entered and the characters that were synced from it. Received data is stored in the addon's SavedVariables file.

## AI disclosure
This addon was created exclusively with AI (Claude by Anthropic): all code and texts were written by AI. The author tested it in-game.

## Credits
Syndicator is made by plusmouse. Syndicator Link is an independent, unofficial companion addon and not affiliated with the Syndicator project. Bundled libraries: LibStub, LibDeflate (zlib license), LibSerialize (MIT).
```

## 4. Beschreibung (Deutsch, als zweiter Absatz oder für die deutsche Seite)

```markdown
# Syndicator Link (Deutsch)

**Gleicht Syndicator-Charakterdaten zwischen zwei WoW-Accounts automatisch ab.**

Syndicator zeigt Taschen, Bank, Post, Auktionen und Gold deiner Charaktere – aber nur für den Account, auf dem es läuft. Mit zwei Accounts fehlen die Charaktere des anderen in Tooltips und Suche. Syndicator Link gleicht beide Seiten während des Spielens ab, sodass alle Charaktere überall sichtbar sind.

## Einrichtung (einmal pro Account)
1. Syndicator und Syndicator Link auf **beiden** Accounts installieren.
2. Auf jedem Account einen Charakternamen des *anderen* Accounts eintragen: `/synlink partner Charaktername`
3. Fertig. Der Abgleich startet wenige Sekunden nach dem Login und wiederholt sich alle zwei Minuten.

## Befehle
`/synlink options` · `/synlink status` · `/synlink sync` · `/synlink partner <Name>` · `/synlink verbose minimal|normal|alles` · `/synlink reset`

## Einschränkungen
Beide Accounts müssen gleichzeitig online sein (gleicher Realm, gleiche Fraktion). Gildenbanken und Warband-Daten werden noch nicht abgeglichen. Entwickelt und getestet auf WoW Forever (Camelot); andere Clients sind ungetestet.

**Hinweis zur Entstehung:** Dieses Addon wurde ausschließlich mit KI erstellt (Claude von Anthropic): Code und Texte stammen komplett von der KI. Der Autor hat es im Spiel getestet.

Syndicator stammt von plusmouse. Syndicator Link ist ein unabhängiges, inoffizielles Begleit-Addon.
```

## 5. Release (Datei-Upload)

| Feld | Wert |
|---|---|
| Datei | `SyndicatorLink-0.3.1.zip` |
| Anzeigename | Syndicator Link 0.3.1 |
| Release-Typ | **Beta** (im Spiel erst mit einem Setup getestet) |
| Spielversion | die Version wählen, die zu deinem Forever-Client passt (siehe Hinweis unten) |

**Changelog (Englisch, Markdown):**

```markdown
- Localization: English (default) and German (deDE clients); chat messages and options page follow the game language
- Chat level "Alles" is now called "All" in English; `/synlink verbose` accepts `all` and `alles`
- Options page (`/synlink options`): manage partner characters and choose chat verbosity (Minimal / Normal / All)
- Individual partner characters can be switched off; their data is removed from Syndicator and no longer synced
- Fix: data was requested several times during the first sync (about 40 % fewer messages)
- Automatic partner detection: all characters of the other account are used as partners, character switches are detected
```

## 6. Hinweise

- **Sprache:** Das Addon ist zweisprachig. Chat-Meldungen und Optionsseite folgen der Sprache des Spielclients: Englisch ist Standard, deutsche Clients (deDE) bekommen Deutsch. Die TOC hat englische und deutsche Titel/Notizen. Die englische Beschreibung oben ist die Hauptbeschreibung der Projektseite, die deutsche kommt darunter.

- **Spielversion:** Ob CurseForge „WoW Forever" als eigene Spielversion anbietet, konnte ich nicht prüfen. Wähle im Upload-Dialog die Version, die deinem Client am nächsten kommt. Der Dialog zeigt nur die Versionen, die es gibt.
- **Rechtliches:** Das Paket enthält keinen Syndicator-Code, nur eigenen Code und die drei Bibliotheken samt Lizenztexten. Syndicator steht unter „All Rights Reserved", ein Companion-Addon, das nur dessen Datenstruktur liest, ist damit unproblematisch. Es ist trotzdem höflich, plusmouse kurz Bescheid zu geben, bevor du den Namen „Syndicator Link" nutzt.
- **Lizenzwahl:** MIT ist ein Vorschlag. Wenn du den Code nicht freigeben willst, ersetze `LICENSE.txt` und die Angabe auf der Projektseite (z. B. „All Rights Reserved").
- **Autorenname:** In `SyndicatorLink.toc` und `LICENSE.txt` steht „Stefan". Passe das an, falls du unter anderem Namen veröffentlichst, und baue das Zip danach neu.
- **Screenshots:** Mach 1–2 Screenshots im Spiel (Optionsseite und ein Tooltip mit Charakteren des anderen Accounts). Ich habe keine erzeugt, weil ich das Addon nicht im Spiel sehen kann.
- **Prüfung durch CurseForge:** Neue Projekte werden manuell freigegeben, das kann einige Tage dauern.
