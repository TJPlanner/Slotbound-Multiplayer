local M = {}
-- 安全存档反序列化限额：防恶意超大文件、深层递归与 Lua 代码注入（拒绝字节码/函数）
local DEFAULT_LIMITS = {
	maxEntries = 1000000,
	maxDepth = 64,
	maxSourceBytes = 50331648,
	maxTotalStringBytes = 50331648,
	maxStringBytes = 4194304
}

local function isFiniteNumber(num)
	return num == num and num ~= math.huge and num ~= -math.huge
end

local function normalizeLimits(opts)
	local limits = {}

	for k, v in pairs(DEFAULT_LIMITS) do
		local rawVal = type(opts) == "table" and tonumber(opts[k]) or nil

		limits[k] = rawVal and isFiniteNumber(rawVal) and rawVal >= 1 and math.floor(rawVal) or v
	end

	return limits
end

-- 纯词法递归下降解析 `return { ... }` 存档字面量，全程不调用 loadstring
local function parseTableSource(src, limits)
	local pos = 1
	local srcLen = #src
	local entryCount = 0
	local totalStrBytes = 0

	local function fail(msg)
		error(msg, 0)
	end

	local function skipWs()
		local ch = src:byte(pos)

		if ch ~= 32 and ch ~= 9 and ch ~= 10 and ch ~= 13 and ch ~= 11 and ch ~= 12 then
			return
		end

		local _s, wsEnd = src:find("^[ \t\r\n\v\f]*", pos)

		pos = (wsEnd or pos - 1) + 1
	end

	local function expectLiteral(literal)
		skipWs()

		if src:sub(pos, pos + #literal - 1) ~= literal then
			fail("expected " .. literal)
		end

		pos = pos + #literal
	end

	local function accountString(strVal)
		totalStrBytes = totalStrBytes + #strVal

		if #strVal > limits.maxStringBytes or totalStrBytes > limits.maxTotalStringBytes then
			fail("string limit exceeded")
		end

		return strVal
	end

	local ESCAPES = {
		n = "\n",
		["\""] = "\"",
		["\\"] = "\\",
		b = "\b",
		["'"] = "'",
		t = "\t",
		f = "\f",
		r = "\r",
		v = "\v",
		a = "\a"
	}

	local function parseString()
		local quote = src:sub(pos, pos)
		local scanPat = quote == "\"" and "[\"\\\r\n]" or "['\\\r\n]"
		local fastEnd = src:find(scanPat, pos + 1)

		if fastEnd and src:sub(fastEnd, fastEnd) == quote then
			local simpleStr = accountString(src:sub(pos + 1, fastEnd - 1))

			pos = fastEnd + 1

			return simpleStr
		end

		local chunks = {}
		local curStrBytes = 0

		pos = pos + 1

		while pos <= srcLen do
			local segStart = pos

			pos = src:find(scanPat, pos) or srcLen + 1

			local piece = src:sub(segStart, pos - 1)

			curStrBytes = curStrBytes + #piece

			if curStrBytes > limits.maxStringBytes then
				fail("string limit exceeded")
			end

			chunks[#chunks + 1] = piece

			local ch = src:sub(pos, pos)

			if ch == quote then
				pos = pos + 1

				return accountString(table.concat(chunks))
			end

			if ch ~= "\\" then
				fail("unterminated string")
			end

			pos = pos + 1

			local esc = src:sub(pos, pos)

			if ESCAPES[esc] then
				piece, pos = ESCAPES[esc], pos + 1
			elseif esc:match("%d") then
				local digits = src:match("^(%d%d?%d?)", pos)
				local byteVal = tonumber(digits)

				if byteVal > 255 then
					fail("invalid decimal escape")
				end

				piece, pos = string.char(byteVal), pos + #digits
			elseif esc == "x" then
				local hexStr = src:sub(pos + 1, pos + 2)

				if not hexStr:match("^%x%x$") then
					fail("invalid hexadecimal escape")
				end

				piece, pos = string.char(tonumber(hexStr, 16)), pos + 3
			elseif esc == "z" then
				pos = pos + 1

				skipWs()

				piece = ""
			elseif esc == "\r" or esc == "\n" then
				pos = pos + 1

				local nextNl = src:sub(pos, pos)

				if (nextNl == "\r" or nextNl == "\n") and nextNl ~= esc then
					pos = pos + 1
				end

				piece = "\n"
			else
				fail("invalid string escape")
			end

			curStrBytes = curStrBytes + #piece

			if curStrBytes > limits.maxStringBytes then
				fail("string limit exceeded")
			end

			chunks[#chunks + 1] = piece
		end

		fail("unterminated string")
	end

	local parseValue

	local function parseTable(depth)
		if depth > limits.maxDepth then
			fail("table depth limit exceeded")
		end

		expectLiteral("{")

		local tbl = {}
		local arrayIdx = 1

		skipWs()

		while src:sub(pos, pos) ~= "}" do
			entryCount = entryCount + 1

			if entryCount > limits.maxEntries then
				fail("table entry limit exceeded")
			end

			local key
			local val

			if src:sub(pos, pos) ~= "[" then
				key, arrayIdx = arrayIdx, arrayIdx + 1
				val = parseValue(depth + 1)
			else
				pos = pos + 1
				key = parseValue(depth + 1)

				if type(key) ~= "number" and type(key) ~= "string" and type(key) ~= "boolean" then
					fail("invalid table key")
				end

				expectLiteral("]")
				expectLiteral("=")

				val = parseValue(depth + 1)
			end

			tbl[key] = val

			skipWs()

			local sep = src:sub(pos, pos)

			if sep == "," then
				pos = pos + 1

				skipWs()
			elseif sep ~= "}" then
				fail("expected table separator")
			end
		end

		pos = pos + 1

		return tbl
	end

	function parseValue(depth)
		skipWs()

		local ch = src:sub(pos, pos)

		if ch == "{" then
			return parseTable(depth)
		end

		if ch == "\"" or ch == "'" then
			return parseString()
		end

		if src:sub(pos, pos + 3) == "true" then
			pos = pos + 4

			return true
		end

		if src:sub(pos, pos + 4) == "false" then
			pos = pos + 5

			return false
		end

		if src:sub(pos, pos + 2) == "nil" then
			pos = pos + 3

			return nil
		end

		local numStr = src:match("^%-?%d+%.?%d*[eE][%+%-]?%d+", pos) or src:match("^%-?%d+%.?%d*", pos)

		if not numStr then
			fail("non-literal value is not allowed")
		end

		local numVal = tonumber(numStr)

		if not numVal or not isFiniteNumber(numVal) then
			fail("invalid or non-finite number")
		end

		pos = pos + #numStr

		return numVal
	end

	if src:sub(1, 3) == "﻿" then
		pos = 4
	end

	expectLiteral("return")

	if src:sub(pos, pos):match("[%w_]") then
		fail("invalid return token")
	end

	local rootTable = parseValue(1)

	if type(rootTable) ~= "table" then
		fail("save root must be a table")
	end

	skipWs()

	if pos <= srcLen then
		fail("trailing save data")
	end

	return rootTable
end

-- 安全解码持久化 Lua 表文本，返回 (table) 或 (nil, errMsg)
function M.decode(src, opts)
	if type(src) ~= "string" or src == "" then
		return nil, "empty save data"
	end

	local limits = normalizeLimits(opts)

	if #src > limits.maxSourceBytes then
		return nil, "save source limit exceeded"
	end

	if src:byte(1) == 27 then
		return nil, "Lua bytecode is not allowed"
	end

	local ok, res = pcall(parseTableSource, src, limits)

	if not ok then
		return nil, tostring(res)
	end

	return res
end

function M.validate(rootTable, opts)
	if type(rootTable) ~= "table" then
		return false, "save root must be a table"
	end

	local limits = normalizeLimits(opts)
	local seen = {}
	local entryCount = 0
	local totalStrBytes = 0

	local function validateNode(node, depth)
		local nodeType = type(node)

		if nodeType == "number" then
			return isFiniteNumber(node)
		end

		if nodeType == "string" then
			totalStrBytes = totalStrBytes + #node

			return #node <= limits.maxStringBytes and totalStrBytes <= limits.maxTotalStringBytes
		end

		if nodeType == "boolean" or nodeType == "nil" then
			return true
		end

		if nodeType ~= "table" or depth > limits.maxDepth or seen[node] or getmetatable(node) ~= nil then
			return false
		end

		seen[node] = true

		for k, v in next, node do
			entryCount = entryCount + 1

			local keyType = type(k)

			if entryCount > limits.maxEntries or keyType ~= "number" and keyType ~= "string" and keyType ~= "boolean" or not validateNode(k, depth + 1) or not validateNode(v, depth + 1) then
				return false
			end
		end

		seen[node] = nil

		return true
	end

	if not validateNode(rootTable, 1) then
		return false, "invalid save value or data limit exceeded"
	end

	return true
end

return M
