---
status: accepted
amends: 0008
---

# CraftProfit's prices first, when it has them

When CraftProfit is installed and has a price for a material, DustOrGold uses it before Auctionator's and its own. CraftProfit's prices come from its companion server: Blizzard's hourly auction snapshots with sales history, the price materials sold for rather than the lowest listing. It offers them through a global, `CraftProfitAPI.GetItemPrice(itemID)` -> copper (before the auction cut) and age in days, or nil.

Without a CraftProfit price, the order of ADR 0008 holds: Auctionator's when it is installed, own scans otherwise. CraftProfit never stops DustOrGold's own scans: anyone without Auctionator still scans, with CraftProfit or without it.

## Considered Options

- **Read CraftProfit's saved variables directly.** Ties DustOrGold to CraftProfit's internal data layout; a small API keeps that CraftProfit's business.
- **CraftProfit after Auctionator.** Auctionator's price is the lowest listing at the last scan; CraftProfit's is what sales went for, which is what the materials of a disenchant will fetch.

## Consequences

- Price notes say "CraftProfit" for those prices.
- Only material prices use it; the item's own auction price stays Auctionator's or our own (random suffixes would need more than an item ID).
