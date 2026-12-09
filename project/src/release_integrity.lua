local M = {}
-- 原版发布包清单哈希（开发模式下由 src.dev_config.DISABLE_RELEASE_INTEGRITY 自动跳过）
local EXPECTED_MANIFEST_SHA256 = "a6b2df44c52948ec79ec543b6bae58940324fd26dfecd8c55fc1e2b9964adac5"
local verified = false

local function abortIntegrity(reason)
	error("SlotBound could not start because its game files were modified or corrupted. " .. "Please reinstall an official copy. (" .. tostring(reason or "integrity check failed") .. ")", 0)
end

local function sha256Hex(data)
	local ldata = love and love.data

	if not ldata or not ldata.hash or not ldata.encode then
		abortIntegrity("SHA-256 support is unavailable")
	end

	local ok, res = pcall(ldata.hash, "sha256", data)

	if not ok or type(res) ~= "string" then
		abortIntegrity("SHA-256 calculation failed")
	end

	local ok2, res2 = pcall(ldata.encode, "string", "hex", res)

	if not ok2 or type(res2) ~= "string" then
		abortIntegrity("SHA-256 encoding failed")
	end

	return res2:lower()
end

local function readAssetBytes(relPath)
	local fs = love and love.filesystem

	if not fs or not fs.read then
		abortIntegrity("filesystem access is unavailable")
	end

	local ok, res = pcall(fs.read, relPath)

	if not ok or type(res) ~= "string" then
		abortIntegrity("missing file: " .. tostring(relPath))
	end

	return res
end

local function isSafeRelPath(relPath)
	if type(relPath) ~= "string" or relPath == "" then
		return false
	end

	if relPath:sub(1, 1) == "/" or relPath:find("\\", 1, true) then
		return false
	end

	if relPath:find(":", 1, true) or relPath:find("[%c]") or relPath:find("//", 1, true) or relPath:sub(-1) == "/" then
		return false
	end

	for seg in relPath:gmatch("[^/]+") do
		if seg == "." or seg == ".." then
			return false
		end
	end

	return true
end

-- 解析 SBIM001 清单格式（首行条数 + 后续每行 sha256\tsize\tpath）
local function parseManifest(rawText)
	if #rawText > 16777216 then
		abortIntegrity("integrity manifest is too large")
	end

	local countStr, cursor = rawText:match("^SBIM001\n([1-9][0-9]*)\n()")
	local expectedCount = tonumber(countStr)

	if not expectedCount or expectedCount > 100000 then
		abortIntegrity("invalid integrity manifest header")
	end

	local entries = {}
	local seen = {}
	local prevPath

	while cursor <= #rawText do
		local nlPos = rawText:find("\n", cursor, true)

		if not nlPos then
			abortIntegrity("truncated integrity manifest")
		end

		local digest, sizeStr, relPath = rawText:sub(cursor, nlPos - 1):match("^([0-9a-f]+)\t([0-9]+)\t(.+)$")
		local fileSize = tonumber(sizeStr)

		if not digest or #digest ~= 64 or not fileSize or fileSize > 536870912 or #sizeStr > 1 and sizeStr:sub(1, 1) == "0" or not isSafeRelPath(relPath) or seen[relPath] or prevPath and relPath <= prevPath then
			abortIntegrity("invalid integrity manifest entry")
		end

		seen[relPath] = true
		prevPath = relPath
		entries[#entries + 1] = {
			path = relPath,
			digest = digest,
			size = fileSize
		}

		if expectedCount < #entries then
			abortIntegrity("protected file count mismatch")
		end

		cursor = nlPos + 1
	end

	if #entries ~= expectedCount then
		abortIntegrity("protected file count mismatch")
	end

	return entries
end

function M.verify()
	if require("src.dev_config").DISABLE_RELEASE_INTEGRITY then
		verified = true

		return true
	end

	if verified then
		return true
	end

	if type(EXPECTED_MANIFEST_SHA256) ~= "string" then
		verified = true

		return true
	end

	if not EXPECTED_MANIFEST_SHA256:match("^[0-9a-f][0-9a-f]+$") or #EXPECTED_MANIFEST_SHA256 ~= 64 then
		abortIntegrity("invalid embedded manifest hash")
	end

	local manifestRaw = readAssetBytes("src/release_integrity_manifest.bin")

	if sha256Hex(manifestRaw) ~= EXPECTED_MANIFEST_SHA256 then
		abortIntegrity("integrity manifest mismatch")
	end

	local entries = parseManifest(manifestRaw)

	for i, entry in ipairs(entries) do
		local verifyProtected = love and love.filesystem and love.filesystem._verifyProtected

		if type(verifyProtected) ~= "function" then
			local fileData = readAssetBytes(entry.path)

			if #fileData ~= entry.size or sha256Hex(fileData) ~= entry.digest then
				abortIntegrity("modified file: " .. entry.path)
			end
		elseif not verifyProtected(entry.path, entry.size, entry.digest) then
			abortIntegrity("modified file: " .. entry.path)
		end
	end

	verified = true

	return true
end

return M
