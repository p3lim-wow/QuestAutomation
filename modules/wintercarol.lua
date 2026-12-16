local _, addon = ...
local L = addon.L

local ACTIONS = addon:T({
	1249036, -- Left Swing
	1290142, -- Ring Both
	1249039, -- Right Swing
})

local function onActionCast(_, unit, _, spellID)
	if unit ~= 'player' then
		return
	end

	if ACTIONS:contains(spellID) then
		-- bind to something useless to avoid spamming jump, the 4th action button isn't used
		addon:BindAction(4)
	end
end

local function onEmote(_, message)
	local actionID
	for actionIndex, spellID in next, ACTIONS do
		if message:match(C_Spell.GetSpellName(spellID)) then
			actionID = actionIndex
		end
	end

	if actionID then
		C_Timer.After(0.5, function()
			addon:BindAction(actionID)
		end)
	end
end

function addon:UPDATE_OVERRIDE_ACTIONBAR()
	if InCombatLockdown() then
		return
	end

	if C_UnitAuras.GetUnitAuraBySpellID('player', 1249023) then
		if not addon:IsEventRegistered('RAID_BOSS_EMOTE', onEmote) then
			-- bind to something useless to avoid spamming jump, the 4th action button isn't used
			addon:BindAction(4)

			addon:SendNotice(L['Spam SPACEBAR to complete'])
			addon:RegisterEvent('RAID_BOSS_EMOTE', onEmote)
			addon:RegisterEvent('UNIT_SPELLCAST_SUCCEEDED', onActionCast)
		end
	elseif addon:IsEventRegistered('RAID_BOSS_EMOTE', onEmote) then
		addon:UnregisterEvent('RAID_BOSS_EMOTE', onEmote)
		addon:UnregisterEvent('UNIT_SPELLCAST_SUCCEEDED', onActionCast)
		addon:Unbind()
	end
end
