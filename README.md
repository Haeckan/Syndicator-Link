<p align="center">
  <img src="docs/logo.png" width="120" alt="Syndicator Link logo">
</p>

<h1 align="center">Syndicator Link</h1>

<p align="center">
  Syncs your <a href="https://www.curseforge.com/wow/addons/syndicator">Syndicator</a> character data between two World of Warcraft accounts – automatically.
</p>

<p align="center">
  <a href="https://github.com/Haeckan/Syndicator-Link/releases"><img alt="Latest release" src="https://img.shields.io/github/v/release/Haeckan/Syndicator-Link?include_prereleases"></a>
  <a href="LICENSE.txt"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue"></a>
  <img alt="Made with AI" src="https://img.shields.io/badge/made%20with-AI-8A2BE2">
</p>

---

Syndicator keeps track of bags, bank, mail, auctions and gold of all your characters – but only for the account it runs on. If you play two accounts, the characters of the other account are missing from item tooltips and searches.

**Syndicator Link** is a small companion addon that closes that gap. Both accounts exchange their Syndicator data while you play, so every character shows up on both sides.

## Features

- **Automatic sync** of all characters between two accounts – no manual export/import, no file copying
- **Only changes are transferred** (hash comparison); data is serialized, compressed and throttled
- **Partner detection:** enter one character of the other account once, all other characters are found automatically; switching characters is handled
- **Options page** to switch individual partner characters on or off
- **Adjustable chat output:** Minimal / Normal / All
- Synced characters appear in Syndicator **tooltips and searches** (and in Baganator, if you use it)
- Your own characters are **never overwritten**
- English and German (follows the game client language)

## Installation

| Source | How |
|---|---|
| **CurseForge** | Install *Syndicator Link* with your addon manager (listing coming soon) |
| **GitHub** | Download `SyndicatorLink-<version>.zip` from the [Releases](https://github.com/Haeckan/Syndicator-Link/releases) page and extract the `SyndicatorLink` folder into `Interface\AddOns` |

Install it – together with [Syndicator](https://www.curseforge.com/wow/addons/syndicator) – on **both** accounts.

## Setup (once per account)

1. Log in on both accounts.
2. On each account, enter one character name of the **other** account:
   ```
   /synlink partner CharacterName
   ```
3. Done. The sync starts a few seconds after login and repeats every two minutes. A first sync of about ten characters takes roughly 20 seconds; afterwards only changed characters are sent.

From then on all characters of the other account are known to the addon and used as partners automatically – you never have to enter a name again, even if you switch characters.

## Commands

| Command | Description |
|---|---|
| `/synlink options` | Open the options page |
| `/synlink status` | Show active partner, candidates and number of synced characters |
| `/synlink sync` | Start a sync right now |
| `/synlink partner <name>` | Set the start partner (character of the other account) |
| `/synlink verbose minimal\|normal\|all` | Set the chat output level |
| `/synlink reset` | Remove all synced characters of the other account |

## Options

Open the options with `/synlink options` or in the game menu under *AddOns → Syndicator Link*.

- **Partner list:** all known characters of the other account. Untick a character to stop syncing it – its data is removed from Syndicator right away. Tick it again to get it back at the next sync.
- **Start partner:** add a character of the other account manually.
- **Chat messages:**

  | Level | Output |
  |---|---|
  | Minimal | status at login only |
  | Normal | status at login + one message about the first sync per login |
  | All | additionally every message (partner online/offline, every received batch) |

## How it works

Data travels as **addon whispers** between one online character of each account. Syndicator's data table (`SYNDICATOR_DATA.Characters`) is serialized with [LibSerialize](https://github.com/rossnichols/LibSerialize), compressed with [LibDeflate](https://github.com/SafeteeWoW/LibDeflate) and sent in small chunks with a pause in between to respect server throttling.

```mermaid
sequenceDiagram
    participant A as Account A (online character)
    participant B as Account B (online character)
    A->>B: P (ping all known partner characters)
    B-->>A: A (ack – this one is online)
    A->>B: H (hello: hash of every own character)
    B->>A: R (request: changed / missing characters)
    A->>B: D (data of the requested characters, compressed)
    Note over A,B: Both directions work the same way. Hello repeats every 2 minutes as keep-alive.
```

Received characters are stored in the addon's own SavedVariables (`SyndicatorLinkDB`) and injected into Syndicator's data at login and on arrival. They are removed from Syndicator's file again at logout, so Syndicator itself never stores them permanently.

## Requirements and limitations

- [Syndicator](https://www.curseforge.com/wow/addons/syndicator) is required (not included). [Baganator](https://www.curseforge.com/wow/addons/baganator) is optional.
- Both accounts must be **online at the same time**, on the **same realm and faction** (addon whisper limitation). Each side keeps the last received state.
- Guild banks and Warband data are **not** synced yet.
- Addon messages can be restricted by the game in some situations (for example during encounters); the sync resumes afterwards.
- Developed and tested on **WoW Forever (Camelot)**. The `## Interface` versions match those of Syndicator, but other clients are untested – feedback welcome.

## Troubleshooting

- **Nothing syncs:** run `/synlink status` on both accounts. *Active partner: –* means no partner was found. Check that both accounts are online, on the same realm and faction, and that a start partner is set on **both** sides.
- **A character does not show up:** it only appears after it has been logged in with Syndicator active at least once on its own account, and it must not be unticked in the options.
- **Too many chat messages:** lower the level with `/synlink verbose minimal`.
- **Start over:** `/synlink reset` removes all synced characters of the other account; they are fetched again at the next sync.

## Releases and development

The addon lives in the repository root. A release zip contains **only the addon** (`SyndicatorLink/…`), not the repository files – this is controlled by [`.pkgmeta`](.pkgmeta).

Releases are built by [GitHub Actions](.github/workflows/release.yml) with the [BigWigs packager](https://github.com/BigWigsMods/packager):

```bash
# 1. add the changes to CHANGELOG.md and commit
# 2. tag and push – the workflow builds the zip and publishes the GitHub release
git tag v0.3.2          # use v0.3.2-beta / -alpha to publish as beta / alpha
git push origin v0.3.2
```

A manual run of the workflow (*Actions → Release → Run workflow*, *dry run* enabled) only builds the zip and attaches it to the run.

**CurseForge upload:** if the TOC contains `## X-Curse-Project-ID: <id>` and the repository secret `CF_API_KEY` is set, the same workflow also uploads the file to CurseForge. Setup steps are in [`docs/curseforge-listing.md`](docs/curseforge-listing.md) (listing texts) and the section below.

<details>
<summary>Connect the repository to CurseForge</summary>

1. Create the project on CurseForge (*Author Console → Create Project → World of Warcraft → Addon*) with the texts from [`docs/curseforge-listing.md`](docs/curseforge-listing.md). Add *Syndicator* as required and *Baganator* as optional dependency.
2. Copy the numeric **Project ID** from the project's *Overview* page and add it to `SyndicatorLink.toc` (replace the comment line):
   ```
   ## X-Curse-Project-ID: 123456
   ```
3. Create an API token at <https://wow.curseforge.com/account/api-tokens>.
4. Add it as repository secret `CF_API_KEY` (*Settings → Secrets and variables → Actions*) – or with `gh secret set CF_API_KEY`.
5. Push a new tag. The workflow now uploads the zip to CurseForge as well.

CurseForge only accepts game versions it knows; if an upload is rejected because of a version in the `## Interface` line, the packager log shows which one.

</details>

## About this project

This addon was created **exclusively with AI** ([Claude](https://claude.ai) by Anthropic): all code and texts were written by AI. The author tested it in-game.

Syndicator Link is an independent, unofficial companion addon and not affiliated with the Syndicator project by [plusmouse](https://www.curseforge.com/members/plusmouse).

## License

[MIT](LICENSE.txt). Bundled libraries: LibStub (public domain), LibDeflate (zlib), LibSerialize (MIT) – see [THIRD-PARTY.txt](THIRD-PARTY.txt).

---

<details>
<summary><b>Deutsch</b></summary>

### Was ist das?

Syndicator zeigt Taschen, Bank, Post, Auktionen und Gold deiner Charaktere – aber nur für den Account, auf dem es läuft. **Syndicator Link** gleicht die Daten zwischen zwei WoW-Accounts automatisch ab, sodass alle Charaktere in Tooltips und der Suche auf beiden Seiten sichtbar sind.

### Einrichtung (einmal pro Account)

1. Syndicator und Syndicator Link auf **beiden** Accounts installieren.
2. Auf jedem Account einen Charakternamen des **anderen** Accounts eintragen: `/synlink partner Charaktername`
3. Fertig. Der Abgleich startet wenige Sekunden nach dem Login und wiederholt sich alle zwei Minuten. Danach werden alle Charaktere des anderen Accounts automatisch als Partner erkannt.

### Befehle

`/synlink options` · `/synlink status` · `/synlink sync` · `/synlink partner <Name>` · `/synlink verbose minimal|normal|alles` · `/synlink reset`

### Meldungsstufen

- **Minimal:** nur der Status beim Login
- **Normal:** Status beim Login + eine Meldung zum ersten Abgleich je Login
- **Alles:** zusätzlich jede Meldung (Partner online/weg, jeder Empfang)

### Einschränkungen

Beide Accounts müssen gleichzeitig online sein (gleicher Realm, gleiche Fraktion). Gildenbanken und Warband-Daten werden noch nicht abgeglichen. Entwickelt und getestet auf WoW Forever (Camelot); andere Clients sind ungetestet.

### Entstehung

Dieses Addon wurde ausschließlich mit KI erstellt (Claude von Anthropic): Code und Texte stammen komplett von der KI. Der Autor hat es im Spiel getestet.

</details>
