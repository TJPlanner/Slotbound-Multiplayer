-- Submodule: src.ui.flow.core_select

local M = {
	getCapacity = function(a1, a2)
		local v1 = a2 and a2.getActive and a2.getActive() or {}
		local valType = type(v1) == "table" and #v1 or 0
		local max = a1 and a1.coreCountDisplay and a1.coreCountDisplay.max or 8
		local v2 = math.max(1, math.floor(tonumber(max) or 8))

		return valType, v2
	end
}

function M.isFull(a1, a2)
	local v1, v2 = M.getCapacity(a1, a2)

	return v2 <= v1
end

M.MANUAL_USE = {
	CrookedFang = true,
	BanStamp = true,
	X2 = true,
	MercContract = true,
	OldCrown = true
}

function M.isManualUse(self)
	return self ~= nil and (self.manualUse == true or M.MANUAL_USE[self.key] == true)
end

function M.getButtonMode(a1, a2, a3)
	if a3 == "detail" then
		return "detail"
	end

	if M.isFull(a1, a2) then
		return "capacity"
	end

	return "normal"
end

function M.hasPending(self)
	if not self then
		return false
	end

	local coreSelect = self._coreSelect
	local deferredCoreSelect = self._deferredCoreSelect

	return (coreSelect and coreSelect.active and coreSelect.mode ~= "detail") == true or deferredCoreSelect ~= nil and deferredCoreSelect.mode ~= "detail"
end

function M.defer(self, a1)
	if not self or not self._coreSelect or not self._coreSelect.active then
		return false
	end

	local coreSelect = self._coreSelect

	coreSelect.active = false
	coreSelect._returnPromptT0 = a1 or 0
	coreSelect._btnHoverState = nil
	coreSelect._hoverState = nil
	coreSelect._denyShake = nil
	coreSelect._discardConfirm = nil
	self._deferredCoreSelect = coreSelect
	self._coreSelect = nil

	return true
end

function M.resume(self, a1)
	if not self or not self._deferredCoreSelect then
		return false
	end

	if self._coreSelect and self._coreSelect.active then
		return false
	end

	local deferredCoreSelect = self._deferredCoreSelect

	self._deferredCoreSelect = nil
	deferredCoreSelect.active = true
	deferredCoreSelect.fromCountdown = true
	deferredCoreSelect.startT = a1 or 0
	deferredCoreSelect.left = nil
	deferredCoreSelect.mid = nil
	deferredCoreSelect.right = nil
	deferredCoreSelect._btnHoverState = nil
	deferredCoreSelect._hoverState = nil
	deferredCoreSelect._denyShake = nil
	self._coreSelect = deferredCoreSelect

	return true
end

function M.clearDeferred(self)
	if not self then
		return
	end

	self._deferredCoreSelect = nil
	self._coreSelectReturnHover = nil
	self._coreSelectDeniedAt = nil
end

function M.skipPending(self)
	if not self then
		return false
	end

	local v1 = self._coreSelect and self._coreSelect.active and self._coreSelect.mode ~= "detail"
	local v2 = self._deferredCoreSelect ~= nil

	if not v1 and not v2 then
		return false
	end

	if v1 then
		self._coreSelect.active = false
		self._coreSelect = nil
	end

	M.clearDeferred(self)

	return true
end

return M
