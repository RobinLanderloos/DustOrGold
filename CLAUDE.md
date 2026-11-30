# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

DustOrGold is a World of Warcraft addon for the WoW Forever client (`## Interface: 16001`, retail-style API) that shows whether an item is worth more sold to a vendor or disenchanted. Auctionator is an optional dependency.

## Commands

Run from the project root with LuaJIT (Lua 5.1):

```
luajit tests/run.lua          # all unit tests for Core/ (exit code 1 on failure)
luajit tests/smoke_test.lua   # loads every file listed in the .toc, in order, against a stub game API
pwsh scripts/package.ps1      # builds dist/DustOrGold-<version>.zip and dist/release.json
```

There is no per-test filter: `tests/run.lua` defines `test`/`eq`, runs its own Valuation tests, then loads each `tests/*_test.lua` as a chunk receiving `(ns, test, eq)`. To run a subset, temporarily comment out entries in the file list at the bottom of `run.lua`. A new test file must be added to that list (and a new Core file to the load list at the top) or it will not run.

Release: bump `## Version:` in `DustOrGold.toc`, run the package script, attach the zip and `release.json` to a GitHub release tagged `v<version>` (pre-release for betas). WowUp Hub picks it up from there. `dist/` is gitignored.

## Architecture

Two layers, split by ADR 0006:

- **`Core/` is pure Lua**: no WoW globals (`C_Item`, `Enum`, frames, `Auctionator`, etc.). It takes plain item facts and a `getPrice(itemID)` function and returns verdicts and text. Keep it that way, since that is what makes it testable outside the game.
  - `Table.lua`: the disenchant table (material IDs, bands by kind/quality/item level). Vanilla community numbers, not yet confirmed for WoW Forever.
  - `Valuation.lua`: band lookup, expected disenchant value (minus the 5% auction cut), lesser-essence conversion, and `Evaluate` → verdict `vendor` / `disenchant` / `close` / `noprice`, or `nil` plus a reason (`kept`, `bound`, `noEnchanter`, ...).
  - `Facts.lua` turns raw game values into item facts; `Display`, `BagReport`, `Results`, `PriceBook`, `Settings`, `KeepList` are pure helpers for text, the list window's groups, the disenchant results log, own auction prices, saved-settings normalization and the keep list.
- **`Game/` talks to the client.** `Adapter.lua` (`ns.Game`) is the single place that reads item info, prices and enchanting ability for the pure code, and loads `DustOrGoldDB` into `ns.settings` on `ADDON_LOADED`. The other files are UI and event handlers: `Tooltip`, `ListWindow`, `Options`, `MinimapButton`, `Slash` (`/dog`), `ResultsCapture` (records each disenchant), `Scanner` (own AH scans).
- All files share the addon namespace (`local _, ns = ...`), each module exporting e.g. `ns.Valuation`. User-facing strings live in `Locales/enUS.lua` as `ns.L`. **Load order is the `.toc` list**: Locales, then Core, then Game. A new file must go in the `.toc` (and in `tests/run.lua` if it is Core). The package script fails if a `.toc` file is missing.
- `Game/Skin.lua` is shared by several of the author's addons (FieldGuide, OpenSpot, RouteKeeper, Warehouse, WhosHiring). Keep the copies identical.

## Design rules (docs/adr/)

Read the relevant ADR before changing behaviour. The non-obvious ones:

- Verdict = vendor price vs. net disenchant value, with a close-call band (default 20% margin). A missing price for a material that drops 1% of the time or more gives "no price", never "vendor". The item's own auction price is shown as information only and never changes the verdict (0003).
- Who gets a verdict depends on who can disenchant: an enchanter gets verdicts on soulbound items, a non-enchanter only on mailable items and only if they have an enchanter alt (0004).
- Advice only: no automatic selling. The only action is a Disenchant button (0005).
- Prices: Auctionator's when it is installed, and then no own scans at all. Own scans only run without Auctionator; each source fills gaps in the other (0007, amended by 0008).

`docs/prd/` holds the product requirements and `docs/issues/` the work items. `docs/issues/010` lists client assumptions that the smoke test's stub cannot prove.

## Debugging in-game

Output gets read from the SavedVariables (`DustOrGoldDB`), not copied from chat: `/dog debug` turns on debug mode (it stays on through `/reload`) and stores the report output in `DustOrGoldDB.report`. `ResultsCapture` writes its last 40 steps to `DustOrGoldDB.trace`.
