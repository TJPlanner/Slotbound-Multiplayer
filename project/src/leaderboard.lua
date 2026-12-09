local M = {
	HOSTS = {
		"https://lb.slotboundgame.org",
		"https://slotbound-lb.slotbound-lb.workers.dev"
	}
}

M.URL = M.HOSTS[1] .. "/v1/submit"
M.DIR = "endless_reports/outbox"
M.START_DELAY = 2
M.MAX_OUTBOX = 20
M.MAX_AGE = 2592000
M.MAX_TRIES = 5
M.WAITS = {
	15,
	60,
	300,
	900
}
M.SLOW_DOWN_WAIT = 65
M.MAX_BODY = 6283264

local s1 = {
	not_ranked = true,
	review = true,
	pending = true,
	ranked = true
}
local s2 = {
	enabled = false,
	began = false,
	clock = 0,
	nextTry = 0,
	queue = {},
	tries = {}
}
local s3 = {}
local s4 = {
	at = 1,
	down = false
}

local function fn1()
	if M._steam then
		return M._steam
	end

	local StoveClient = require("src.stove_client")

	return StoveClient.present() and StoveClient or require("src.steam_client")
end

local function fn2()
	return M._fs or love and love.filesystem
end

local function fn3()
	return M._now and M._now() or s2.clock
end

local function fn4(a1)
	return (tostring(a1 or ""):lower():match("^%s*(.-)%s*$"))
end

local function fn5()
	if M._sends ~= nil then
		return M._sends
	end

	local v1 = fn2()

	if not v1 or not v1.getInfo then
		return false
	end

	if v1.getInfo("release.flag", "file") then
		local ok, res = pcall(v1.read, "release.flag")

		return ok and fn4(res) == "full"
	end

	if v1.getInfo("build_release.flag", "file") then
		return false
	end

	return os and os.getenv and os.getenv("SLOTBOUND_LB_DEV") == "1" or false
end

local function fn6(queue)
	return M.DIR .. "/" .. queue .. ".json"
end

local function fn7(queue)
	return type(queue) == "string" and queue:match("^%x+$") and #queue == 32
end

local function fn8(queue)
	local v1 = fn2()

	if not v1 or not v1.getInfo or not v1.getInfo(fn6(queue), "file") then
		return nil
	end

	local ok, res = pcall(v1.read, fn6(queue))

	return ok and type(res) == "string" and res or nil
end

local function fn9(queue)
	local v1 = fn2()

	if v1 and v1.remove then
		pcall(v1.remove, fn6(queue))
	end

	for i = #s2.queue, 1, -1 do
		if s2.queue[i] == queue then
			table.remove(s2.queue, i)
		end
	end

	s2.tries[queue] = nil
end

local function fn10(queue, a1)
	s3[queue] = a1
end

local function fn11(a1)
	return tonumber(a1 and a1:match("\"ended\":(%d+)")) or 0
end

local function fn12()
	local v1 = fn2()

	if not v1 or not v1.getDirectoryItems then
		return
	end

	local ok, res = pcall(v1.getDirectoryItems, M.DIR)

	if not ok or type(res) ~= "table" then
		return
	end

	local list = {}
	local v2 = os.time()

	for i, item in ipairs(res) do
		local queue = item:match("^(%x+)%.json$")

		if fn7(queue) then
			local v3 = fn8(queue)
			local v4 = fn11(v3)

			if not v3 or v4 > 0 and v2 - v4 > M.MAX_AGE then
				fn9(queue)
			else
				list[#list + 1] = {
					runId = queue,
					ended = v4
				}
			end
		end
	end

	table.sort(list, function(a, b)
		if a.ended ~= b.ended then
			return a.ended < b.ended
		end

		return a.runId < b.runId
	end)

	for j, item2 in ipairs(list) do
		local v5 = false

		for k, item3 in ipairs(s2.queue) do
			if item3 == item2.runId then
				v5 = true
			end
		end

		if not v5 then
			s2.queue[#s2.queue + 1] = item2.runId
		end

		if not s3[item2.runId] then
			fn10(item2.runId, {
				state = "queued"
			})
		end
	end

	while #s2.queue > M.MAX_OUTBOX do
		local queue2 = s2.queue[1]

		fn9(queue2)
		fn10(queue2, {
			state = "failed"
		})
	end
end

local function fn13()
	if s2.began then
		return s2.enabled
	end

	s2.began = true

	if not fn5() then
		return false
	end

	local v1 = fn1()
	local v2 = v1.start()

	s2.enabled = v2 == true

	if s2.enabled then
		fn12()

		if v1.ipCountry and v1.ipCountry() == "CN" then
			s4.down = true
		end
	end

	return s2.enabled
end

function M.enabled()
	return s2.began and s2.enabled
end

local function fn14(queue, a1)
	local tries = s2.tries[queue] or 0

	if a1 then
		tries = tries + 1
		s2.tries[queue] = tries
	end

	local WAITS = a1 and (M.WAITS[math.min(tries, #M.WAITS)] or M.WAITS[#M.WAITS]) or M.SLOW_DOWN_WAIT

	s2.nextTry = fn3() + WAITS

	fn10(queue, {
		state = "queued"
	})
end

local function fn15(a1, a2, a3)
	return type(a1) == "string" and a1:match("\"" .. a2 .. "\"%s*:%s*" .. a3) or nil
end

local function fn16(queue, a1, a2)
	s2.sending = nil

	local v1 = fn15(a2, "status", "\"([%w_]+)\"")

	if a1 == 200 and s1[v1] then
		fn9(queue)
		fn10(queue, {
			state = v1,
			rank = tonumber(fn15(a2, "rank", "(%d+)")),
			previousRank = tonumber(fn15(a2, "previousRank", "(%d+)")),
			best = fn15(a2, "best", "(true)") == "true"
		})

		if v1 == "ranked" and s2.sendingStage then
			M.invalidate(s2.sendingStage)
		end

		if v1 == "ranked" then
			require("src.game.achievements").onRanked(s2.sendingMode)
		end

		local v2 = tonumber(fn15(a2, "season", "(%d+)"))

		if v2 and v2 ~= M.seasonId() then
			M.askSeason()
		end

		s2.nextTry = fn3() + 1
	elseif a1 == 400 or a1 == 413 then
		fn9(queue)
		fn10(queue, {
			state = "failed"
		})

		s2.nextTry = fn3() + 1
	elseif a1 == 429 then
		fn14(queue, false)
	else
		fn14(queue, true)
	end
end

local function fn17(a1, distFn)
	if a1.credential then
		return a1.credential(distFn)
	end

	a1.webTicket(function(a2, a3)
		if not a2 then
			distFn(nil)

			return
		end

		distFn("\"ticket\":\"" .. a2 .. "\"", a3)
	end)
end

local function fn18(a1, a2, fn)
	local v1 = fn1()
	local HOSTS = M.HOSTS
	local count = #HOSTS
	local v2 = s4.at >= 1 and count >= s4.at and s4.at or 1

	local function fn33(a3)
		local v3 = (v2 + a3 - 2) % count + 1

		local function fn34(a4, a5, a6)
			if a4 == nil and a3 < count then
				return fn33(a3 + 1)
			end

			if a4 ~= nil then
				s4.at, s4.down = v3, false
			else
				if not s4.down and M.askSeasonSoon then
					M.askSeasonSoon()
				end

				s4.down = true
			end

			fn(a4, a5, a6)
		end

		if a2 then
			v1.post(HOSTS[v3] .. a1, a2, "application/json", fn34)
		else
			v1.get(HOSTS[v3] .. a1, fn34)
		end
	end

	fn33(1)
end

local function fn19()
	local queue

	for i, item in ipairs(s2.queue) do
		if (s2.tries[item] or 0) < M.MAX_TRIES then
			queue = item

			break
		end
	end

	if not queue then
		return
	end

	local v1 = fn8(queue)

	if not v1 then
		fn9(queue)

		return
	end

	if #v1 > M.MAX_BODY then
		fn9(queue)
		fn10(queue, {
			state = "failed"
		})

		return
	end

	s2.sending = queue
	s2.sendingStage = tonumber(v1:match("\"stage\":(%d+)"))
	s2.sendingMode = "endless"

	if v1:find("\"mode\":\"campaign\"", 1, true) then
		s2.sendingStage = M.campaignKey(s2.sendingStage, tonumber(v1:match("\"difficulty\":(%d+)")))
		s2.sendingMode = "campaign"
	end

	fn10(queue, {
		state = "sending"
	})

	local v2 = fn1()

	fn17(v2, function(a1, a2)
		if not a1 then
			fn16(queue, nil, nil)

			return
		end

		local v3 = "{" .. a1 .. ",\"report\":" .. v1 .. "}"

		fn18("/v1/submit", v3, function(a3, a4)
			v2.cancelTicket(a2)
			fn16(queue, a3, a4)
		end)
	end)
end

function M.submit(self)
	if type(self) ~= "table" or type(self.result) ~= "table" or not fn7(self.runId) then
		return false
	end

	if not fn13() then
		return false
	end

	if self.partial or self.truncated then
		fn10(self.runId, {
			state = "unsent"
		})

		return false
	end

	local v1 = fn2()

	if not v1 or not v1.write then
		return false
	end

	if v1.createDirectory then
		pcall(v1.createDirectory, M.DIR)
	end

	local runReportJson = require("src.game.run_report").json(self)
	local ok, res = pcall(v1.write, fn6(self.runId), runReportJson)

	if not ok or not res then
		return false
	end

	local v2 = false

	for i, item in ipairs(s2.queue) do
		if item == self.runId then
			v2 = true
		end
	end

	if not v2 then
		s2.queue[#s2.queue + 1] = self.runId
	end

	s2.tries[self.runId] = nil

	fn10(self.runId, {
		state = "queued"
	})

	for j in pairs(s2.tries) do
		s2.tries[j] = 0
	end

	s2.nextTry = 0

	while #s2.queue > M.MAX_OUTBOX do
		local queue = s2.queue[1]

		fn9(queue)
		fn10(queue, {
			state = "failed"
		})
	end

	return true
end

function M.update(dt)
	s2.clock = s2.clock + (tonumber(dt) or 0)

	if not s2.began then
		if s2.clock < M.START_DELAY then
			return
		end

		fn13()
	end

	if not s2.enabled then
		return
	end

	local v1 = fn1()

	v1.poll()

	if v1.takeNotice then
		local v2 = v1.takeNotice()

		if v2 then
			require("src.ui.flow").stove_notice.show(v2)
		end
	end

	if not s2.sending and #s2.queue > 0 and fn3() >= s2.nextTry then
		fn19()
	end

	M.seasonUpdate()
end

function M.noFriends()
	return fn1().noFriends == true
end

function M.status(a1)
	return a1 and s3[a1] or nil
end

function M.pending()
	return #s2.queue
end

function M.shutdown()
	if s2.enabled then
		fn1().shutdown()
	end

	s2.enabled = false
end

M.READ_TTL = 60
M.VIEWS = {
	global = {
		view = "global"
	},
	around = {
		view = "around"
	},
	me = {
		view = "me"
	},
	previous = {
		view = "global",
		previous = true
	},
	previousMe = {
		view = "me",
		previous = true
	},
	country = {
		country = true
	},
	friends = {
		friends = true
	}
}

local s5 = {}
local s6 = {}

M.SEASON_URL = M.HOSTS[1] .. "/v1/season"
M.BOARD_URL = M.HOSTS[1] .. "/v1/board"
M.SEASON_FILE = "endless_reports/season.txt"
M.SEASON_TTL = 3600
M.SEASON_ENDED_TTL = 300
M.SEASON_RETRY = 60

local s7 = "^endless_stage{stage}_s%d+$"
local s8 = "^campaign_stage{stage}_d{difficulty}_s%d+$"

local function fn20(a1)
	return "campaign_stage{stage}_d{difficulty}_s" .. tostring(a1)
end

local s9 = {
	nextAsk = 0,
	asking = false,
	id = 1,
	boards = "endless_stage{stage}_s1",
	loaded = false,
	campaign = fn20(1)
}

local function fn21(a1, a2)
	if type(a1) ~= "string" then
		return nil
	end

	local function fn33(a3)
		return tonumber(a2 and a1:match("\"" .. a3 .. "\"%s*:%s*(%d+)") or a1:match("\n?" .. a3 .. "=(%d+)"))
	end

	local function fn34(a3, a4)
		local v5 = a2 and a1:match("\"" .. a3 .. "\"%s*:%s*\"([^\"]*)\"") or a1:match("\n?" .. a3 .. "=([^\n]*)")

		return v5 and v5:match(a4 or s7) and v5 or nil
	end

	local v1 = fn33("id")
	local v2 = fn34("boards")

	if not v1 or not (v1 >= 1) or not v2 then
		return nil
	end

	local v3 = {
		id = v1,
		boards = v2,
		started = fn33("started"),
		ends = fn33("ends"),
		previousId = fn33("previousId"),
		previousBoards = fn34("previousBoards"),
		campaign = fn34("campaignBoards", s8) or fn20(v1)
	}

	if not v3.previousId or not v3.previousBoards then
		v3.previousId, v3.previousBoards = nil
	end

	if v3.previousId then
		v3.previousCampaign = fn34("previousCampaignBoards", s8) or fn20(v3.previousId)
	end

	local v4 = fn33("now")

	v3.skew = v4 and v4 / 1000 - os.time() or 0

	return v3
end

local function fn22(a1)
	if a1.id ~= s9.id or a1.started ~= s9.started then
		s5, s6 = {}, {}
	end

	a1.loaded, a1.nextAsk, a1.asking = true, s9.nextAsk, s9.asking
	s9 = a1
end

local function fn23()
	if s9.loaded then
		return
	end

	s9.loaded = true

	local v1 = fn2()

	if not v1 or not v1.getInfo or not v1.getInfo(M.SEASON_FILE, "file") then
		return
	end

	local ok, res = pcall(v1.read, M.SEASON_FILE)
	local v2 = ok and fn21("\n" .. tostring(res), false)

	if v2 then
		fn22(v2)
	end
end

local function fn24()
	local v1 = fn2()

	if not v1 or not v1.write then
		return
	end

	if v1.createDirectory then
		pcall(v1.createDirectory, "endless_reports")
	end

	local v2 = {
		"id=" .. s9.id,
		"boards=" .. s9.boards,
		"campaignBoards=" .. s9.campaign
	}

	if s9.started then
		v2[#v2 + 1] = "started=" .. s9.started
	end

	if s9.ends then
		v2[#v2 + 1] = "ends=" .. s9.ends
	end

	if s9.previousId then
		v2[#v2 + 1] = "previousId=" .. s9.previousId
		v2[#v2 + 1] = "previousBoards=" .. s9.previousBoards
		v2[#v2 + 1] = "previousCampaignBoards=" .. s9.previousCampaign
	end

	pcall(v1.write, M.SEASON_FILE, table.concat(v2, "\n") .. "\n")
end

local function fn25()
	if not s9.ends then
		return nil
	end

	return s9.ends / 1000 - (os.time() + (s9.skew or 0))
end

function M.askSeason()
	s9.nextAsk = 0
end

function M.askSeasonSoon()
	s9.nextAsk = math.min(s9.nextAsk, fn3() + M.SEASON_RETRY)
end

function M.seasonUpdate()
	fn23()

	local v1 = fn1()

	if s9.asking or not v1.get or fn3() < s9.nextAsk then
		return
	end

	s9.asking = true

	fn18("/v1/season", nil, function(a1, a2)
		s9.asking = false

		local v2 = a1 == 200 and fn21(a2, true)

		if v2 then
			fn22(v2)
			fn24()

			local v3 = fn25()

			s9.nextAsk = fn3() + (v3 and v3 <= 0 and M.SEASON_ENDED_TTL or M.SEASON_TTL)
		else
			s9.nextAsk = fn3() + M.SEASON_RETRY
		end
	end)
end

function M.seasonId()
	fn23()

	return s9.id
end

function M.season()
	fn23()

	return {
		id = s9.id,
		secondsLeft = fn25(),
		previousId = s9.previousId
	}
end

function M.campaignKey(a1, a2)
	return ("c%dd%d"):format(math.max(1, math.floor(tonumber(a1) or 1)), math.max(1, math.min(3, math.floor(tonumber(a2) or 1))))
end

function M.boardName(a1, a2)
	fn23()

	local v1, v2 = tostring(a1):match("^c(%d+)d(%d+)$")
	local v3

	if not a2 then
		v3 = v1 and s9.campaign or s9.boards
	else
		v3 = v1 and s9.previousCampaign or not v1 and s9.previousBoards or nil
	end

	if not v3 then
		return nil
	end

	local v4 = v1 or tostring(math.max(1, math.floor(tonumber(a1) or 1)))

	return (v3:gsub("{stage}", v4):gsub("{difficulty}", v2 or "1"))
end

local function fn26(a1, distFn)
	if not a1 then
		return distFn(nil, "missing")
	end

	local v1 = s5[a1]

	if v1 and v1.handle then
		return distFn(v1.handle)
	end

	if v1 and v1.waiting then
		v1.waiting[#v1.waiting + 1] = distFn

		return
	end

	local v2 = {
		waiting = {
			distFn
		}
	}

	s5[a1] = v2

	fn1().findLeaderboard(a1, function(a2, a3)
		local waiting = v2.waiting

		v2.waiting = nil

		if a2 then
			v2.handle = a2
		elseif s5[a1] == v2 then
			s5[a1] = nil
		end

		for i, item in ipairs(waiting) do
			item(a2, a3)
		end
	end)
end

local function fn27(a1)
	if type(a1) ~= "string" then
		return nil
	end

	local v1, v2, v3, v4 = a1:match("^ok\t(%d+)\t([^\t\n]*)\t([^\t\n]*)\n(.*)$")

	if not v1 then
		return nil
	end

	local list = {}

	for i, j, idx, idx2 in v4:gmatch("(%d+)\t([^\t\n]+)\t(%-?%d+)\t([^\n]*)\n") do
		list[#list + 1] = {
			id = j,
			rank = tonumber(i),
			score = tonumber(idx),
			name = idx2 ~= "" and idx2 or nil
		}
	end

	return {
		total = tonumber(v1),
		place = tonumber(v2),
		country = v3:match("^%u%u$"),
		rows = list
	}
end

local function fn28(a1, a2)
	a1.loading, a1.at = false, fn3()

	if a2 then
		a1.rows, a1.total, a1.myRank, a1.country, a1.status = a2.rows, a2.total, a2.place, a2.country, "ready"
		a1.source = a2.source or "checker"
	elseif a1.status ~= "ready" then
		a1.status = "error"
	end
end

local s10 = {
	global = {
		1,
		100
	},
	around = {
		-4,
		3
	},
	me = {
		0,
		0
	}
}

local function fn29(a1, a2, ctx)
	local v1 = fn1()

	if not v1.findLeaderboard or not v1.downloadEntries or not v1.REQUEST then
		fn28(a2, nil)

		return
	end

	fn26(a1, function(a3, a4)
		if not a3 then
			fn28(a2, nil)

			if a4 == "missing" and a2.status ~= "ready" then
				a2.status = "missing"
			end

			return
		end

		local view = s10[ctx.view] or s10.global
		local v2 = ctx.view == "global" and v1.REQUEST.global or v1.REQUEST.around

		v1.downloadEntries(a3, v2, view[1], view[2], function(a5)
			if not a5 then
				fn28(a2, nil)

				return
			end

			table.sort(a5, function(a, b)
				return (tonumber(a.rank) or 0) < (tonumber(b.rank) or 0)
			end)

			local v3 = M.myId()
			local v4

			for i, item in ipairs(a5) do
				if v3 and item.id == v3 then
					v4 = tonumber(item.rank)
				end
			end

			if ctx.view == "me" then
				local v5 = {}

				for j, item2 in ipairs(a5) do
					if v3 and item2.id == v3 then
						v5[1] = item2
					end
				end

				a5 = v5
			elseif ctx.view ~= "global" and not v4 then
				a5 = {}
			end

			local v6 = v1.leaderboardEntryCount and tonumber(v1.leaderboardEntryCount(a3)) or nil

			fn28(a2, {
				source = "steam",
				rows = a5,
				total = v6 and v6 > 0 and v6 or #a5,
				place = v4
			})
		end)
	end)
end

local function fn30(a1, a2, ctx)
	local v1 = M.boardName(a1, ctx.previous)

	if not v1 then
		a2.loading, a2.at, a2.status = false, fn3(), "missing"

		return
	end

	local v2 = "?board=" .. v1 .. "&view=" .. ctx.view

	if ctx.view ~= "global" then
		local v3 = M.myId()

		if not v3 then
			fn28(a2, nil)

			return
		end

		v2 = v2 .. "&player=" .. v3
	end

	if s4.down then
		return fn29(v1, a2, ctx)
	end

	fn18("/v1/board" .. v2, nil, function(a3, a4)
		if a3 == nil then
			return fn29(v1, a2, ctx)
		end

		fn28(a2, a3 == 200 and fn27(a4) or nil)
	end)
end

local function fn31(a1, a2)
	local v1 = fn1()
	local v2 = M.boardName(a1)

	if not v2 or not v1.credential and not v1.webTicket or not v1.post then
		fn28(a2, nil)

		return
	end

	fn17(v1, function(a3, a4)
		if not a3 then
			fn28(a2, nil)

			return
		end

		local v3 = "{" .. a3 .. ",\"board\":\"" .. v2 .. "\"}"

		fn18("/v1/board", v3, function(a5, a6)
			v1.cancelTicket(a4)
			fn28(a2, a5 == 200 and fn27(a6) or nil)
		end)
	end)
end

local function fn32(a1, a2)
	fn26(M.boardName(a1), function(a3, a4)
		if not a3 then
			a2.loading, a2.at = false, fn3()
			a2.status = a4 == "missing" and "missing" or "error"

			return
		end

		local v1 = fn1()

		v1.downloadEntries(a3, v1.REQUEST.friends, 0, 0, function(a5)
			a2.loading, a2.at = false, fn3()

			if a5 then
				table.sort(a5, function(a, b)
					return (tonumber(a.rank) or 0) < (tonumber(b.rank) or 0)
				end)

				for i, item in ipairs(a5) do
					item.rank = i
				end

				a2.rows, a2.status = a5, "ready"
			elseif a2.status ~= "ready" then
				a2.status = "error"
			end
		end)
	end)
end

function M.view(a1, a2)
	if not fn13() or not s2.enabled then
		return {
			status = "unavailable",
			rows = {}
		}
	end

	local v1 = tostring(a1) .. ":" .. tostring(a2)
	local v2 = s6[v1]
	local v3 = fn3()

	if v2 and (v2.loading or v2.at and v3 - v2.at < M.READ_TTL and not v2.stale) then
		return v2
	end

	v2 = v2 or {
		status = "loading",
		rows = {}
	}
	s6[v1] = v2
	v2.loading, v2.stale, v2.at = true, nil, v3

	local VIEWS = M.VIEWS[a2] or M.VIEWS.global

	if VIEWS.country then
		fn31(a1, v2)
	elseif VIEWS.friends then
		fn32(a1, v2)
	else
		fn30(a1, v2, VIEWS)
	end

	return v2
end

function M.invalidate(a1)
	local v1 = tostring(a1) .. ":"

	for k, v in pairs(s6) do
		if k:sub(1, #v1) == v1 then
			v.stale = true
		end
	end
end

function M.countryCode(a1)
	local v1 = s6[tostring(a1) .. ":country"]

	if v1 and v1.country then
		return v1.country
	end

	if not s2.began or not s2.enabled then
		return nil
	end

	local v2 = fn1()

	return v2.ipCountry and v2.ipCountry() or nil
end

function M.myId()
	if not s2.began or not s2.enabled then
		return nil
	end

	return fn1().steamId()
end

function M.nameOf(self)
	if not self or not s2.enabled then
		return nil
	end

	return fn1().personaName(self.user or self.id)
end

function M._setView(a1, a2, a3)
	s6[tostring(a1) .. ":" .. tostring(a2)] = a3
end

function M._setStatus(a1, a2)
	s3[a1] = a2
end

function M._reset()
	s2 = {
		enabled = false,
		began = false,
		clock = 0,
		nextTry = 0,
		queue = {},
		tries = {}
	}
	s3 = {}
	s5, s6 = {}, {}
	s9 = {
		nextAsk = 0,
		asking = false,
		id = 1,
		boards = "endless_stage{stage}_s1",
		loaded = false,
		campaign = fn20(1)
	}
	s4 = {
		at = 1,
		down = false
	}
end

function M._down()
	return s4.down
end

function M._at()
	return s4.at
end

return M
