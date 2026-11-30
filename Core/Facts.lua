-- Plain item facts from what the game reports about an item.
--
-- Pure (docs/adr/0006): the game layer reads the values, this turns them
-- into the item facts Valuation.Evaluate takes.
local _, ns = ...

local Facts = {}
ns.Facts = Facts

-- Items the game refuses to disenchant although their tooltip has no
-- "Cannot be disenchanted" line (seen on WoW Forever, 2026-11-30): the
-- enchanter-made wands, so dust can't be turned into a wand and back.
Facts.NEVER_DISENCHANTABLE = {
  [11287] = true, -- Lesser Magic Wand
  [11288] = true, -- Greater Magic Wand
  [11289] = true, -- Lesser Mystic Wand
  [11290] = true, -- Greater Mystic Wand
}

-- info:  { isWeapon, isArmor, isCosmetic, quality, itemLevel, sellPrice, itemID }
-- lines: the left-hand texts of the item's tooltip
-- texts: { bound = { [text] = true }, cannotDisenchant = text }
function Facts.FromGame(info, lines, texts)
  local kind
  if info.isWeapon then
    kind = "weapon"
  elseif info.isArmor and not info.isCosmetic then
    kind = "armor"
  end

  local isBound = false
  local cannotDisenchant = Facts.NEVER_DISENCHANTABLE[info.itemID] == true
  for _, text in ipairs(lines) do
    if texts.bound[text] then isBound = true end
    if text == texts.cannotDisenchant then cannotDisenchant = true end
  end

  return {
    kind = kind,
    quality = info.quality,
    itemLevel = info.itemLevel,
    vendorValue = info.sellPrice or 0,
    isBound = isBound,
    cannotDisenchant = cannotDisenchant,
  }
end
