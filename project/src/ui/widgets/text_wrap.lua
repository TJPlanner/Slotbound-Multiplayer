-- Submodule: src.ui.widgets.text_wrap

local M = {}
local seen = {}
local seen2 = {}
local s1 = "[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*"

for i in (".。,，、!！?？;；:：%％‰)]}）］｝〉》」』】〕〗〙〛’”»…"):gmatch(s1) do
	seen[i] = true
end

for j in ("([{（［｛〈《「『【〔〖〘〚‘“«"):gmatch(s1) do
	seen2[j] = true
end

function M.splitUnits(self)
	local list = {}
	local v1 = 1

	while v1 <= #self do
		local v2 = self:sub(v1)
		local v3 = v2:match("^%{[%w_%-]+%.png%}")

		if not v3 then
			v3 = v2:match("^[%+%-]?%d[%d,%.]*%%?") or v2:match("^" .. s1)
		else
			local v4 = v2:sub(#v3 + 1):match("^%s*[%+%-]?%d[%d,%.]*%%?")

			if v4 then
				v3 = v3 .. v4
			end
		end

		if not v3 then
			break
		end

		local v5 = list[#list]
		local v6

		if v5 then
			for idx in v5:gmatch(s1) do
				v6 = idx
			end
		end

		if not v5 or not seen[v3] and not seen2[v6] then
			list[#list + 1] = v3
		else
			list[#list] = v5 .. v3
		end

		v1 = v1 + #v3
	end

	return list
end

function M.wrap(a1, a2, fn, a3)
	a1, a2 = tostring(a1 or ""), math.max(1, tonumber(a2) or 1)

	local list = {}

	for idx in (a1 .. "\n"):gmatch("(.-)\n") do
		local list2 = {}

		for idx2 in idx:gmatch("%S+") do
			local v1 = list2[#list2]
			local v2

			if v1 then
				for idx3 in v1:gmatch(s1) do
					v2 = idx3
				end
			end

			local v3 = true

			for idx4 in idx2:gmatch(s1) do
				if not seen[idx4] then
					v3 = false

					break
				end
			end

			if v1 and (v3 or seen2[v2]) then
				list2[#list2] = v1 .. idx2
			elseif v1 and (v1:match("%{[%w_%-]+%.png%}$") and idx2:match("^[%+%-]?%d") or a3 and v1:match("^[%+%-]?%d[%d,%.]*%%?$")) then
				list2[#list2] = v1 .. " " .. idx2
			else
				list2[#list2 + 1] = idx2
			end
		end

		local v4 = ""

		for k, item in ipairs(list2) do
			local v5 = v4 == "" and item or v4 .. " " .. item

			if a2 >= fn(v5) then
				v4 = v5
			elseif a2 < fn(item) and item:find("[\xE3-\xE9]") then
				v4 = v4 == "" and "" or v4 .. " "

				for i2, splitUnit in ipairs(M.splitUnits(item)) do
					if v4 ~= "" and a2 < fn(v4 .. splitUnit) then
						local v6 = v4:gsub(" +$", "")

						if v6 ~= "" then
							list[#list + 1] = v6
						end

						v4 = ""
					end

					v4 = v4 .. splitUnit
				end
			else
				if v4 ~= "" then
					list[#list + 1] = v4
				end

				v4 = ""

				if not (a2 >= fn(item)) then
					for i3, splitUnit2 in ipairs(M.splitUnits(item)) do
						if v4 ~= "" and a2 < fn(v4 .. splitUnit2) then
							list[#list + 1], v4 = v4, ""
						end

						v4 = v4 .. splitUnit2
					end
				else
					v4 = item
				end
			end
		end

		if v4 ~= "" or #list2 == 0 then
			list[#list + 1] = v4
		end
	end

	return list
end

return M
