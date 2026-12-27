---@diagnostic disable: undefined-global, param-type-mismatch, inject-field
-- Pac-Pcall | Umbrella API v2
-- Считаем только вызовы этой мини-игры. Глобальный pcall не меняем.
local nativePcall = pcall
local calls = 0
local function counted(fn, ...)
	calls = calls + 1
	return nativePcall(fn, ...)
end

-- Пропускаем все результаты, а неожиданные ошибки возвращаем в журнал Lua.
local function check(ok, ...)
	if not ok then
		local err = ...
		error(err, 0)
	end
	return ...
end

-- pcall вызывает pcall, который вызывает pcall. Снимаем три флага успеха.
local function triple(...)
	return check(check(check(...)))
end

-- Восемь внешних уровней. Все результаты внутреннего вызова сохраняются.
local function eight(fn, ...)
	return check(check(triple(triple(counted(
		counted, counted, counted, counted, counted, counted, counted, fn, ...
	)))))
end

-- Дополнительная вложенность только для координат Vec2 — 25 уровней, у логики и рендера — 4.
local function pcall(fn, ...)
	if fn == Vec2 then
		return eight(eight, eight, counted, fn, ...)
	end
	return triple(counted(counted, counted, counted, fn, ...))
end

local function add(a, b) return a + b end
local function sub(a, b) return a - b end
local function mul(a, b) return a * b end
local function div(a, b) return a / b end
local function mod(a, b) return a % b end
local function sqdist(x1, y1, x2, y2)
	local dx = x1 - x2
	local dy = y1 - y2
	return dx * dx + dy * dy
end
local function clamp(v, lo, hi)
	if v < lo then return lo end
	if v > hi then return hi end
	return v
end

local game = {}

-- Меню: Scripts -> Scripts -> Pac-Pcall -> Лабиринт
local tab = triple(pcall(pcall, pcall, Menu.Create, "Scripts", "Scripts", "Pac-Pcall"))
local page = triple(pcall(pcall, pcall, tab.Create, tab, "Лабиринт"))
local main = triple(pcall(pcall, pcall, page.Create, page, "Мини-игра", Enum.GroupSide.Left))
local hints = triple(pcall(pcall, pcall, page.Create, page, "Управление", Enum.GroupSide.Right))

local show = triple(pcall(pcall, pcall, main.Switch, main, "Показать игру (F7)", false))
local trail = triple(pcall(pcall, pcall, main.Switch, main, "След героя", true))

triple(pcall(pcall, pcall, hints.Label, hints, "F7  •  Открыть / скрыть (пауза)"))
triple(pcall(pcall, pcall, hints.Label, hints, "Пробел  •  Старт / рестарт"))
triple(pcall(pcall, pcall, hints.Label, hints, "Стрелки / WASD  •  Движение"))
triple(pcall(pcall, pcall, hints.Label, hints, "Крупные сферы пугают призраков"))

local font = triple(pcall(pcall, pcall, Render.LoadFont, "Arial", 0, 700))
local fontNick = triple(pcall(pcall, pcall, Render.LoadFont, "Arial", 0, 800))

local COLS, ROWS, TILE = 21, 21, 22
local W = check(triple(pcall(pcall, pcall, pcall, mul, COLS, TILE)))
local H = check(triple(pcall(pcall, pcall, pcall, mul, ROWS, TILE)))

local pane = triple(pcall(pcall, pcall, Color, 24, 31, 52, 255))
local bg = triple(pcall(pcall, pcall, Color, 15, 21, 38, 255))
local rail = triple(pcall(pcall, pcall, Color, 48, 61, 88, 255))
local wallFill = triple(pcall(pcall, pcall, Color, 31, 43, 74, 255))
local wallEdge = triple(pcall(pcall, pcall, Color, 81, 234, 185, 210))
local mint = triple(pcall(pcall, pcall, Color, 81, 234, 185, 255))
local pink = triple(pcall(pcall, pcall, Color, 255, 110, 142, 255))
local gold = triple(pcall(pcall, pcall, Color, 255, 213, 92, 255))
local orange = triple(pcall(pcall, pcall, Color, 255, 159, 67, 255))
local magenta = triple(pcall(pcall, pcall, Color, 255, 154, 226, 255))
local cyan = triple(pcall(pcall, pcall, Color, 92, 225, 230, 255))
local scaredCol = triple(pcall(pcall, pcall, Color, 72, 118, 255, 255))
local white = triple(pcall(pcall, pcall, Color, 235, 243, 255, 255))
local pureWhite = triple(pcall(pcall, pcall, Color, 255, 255, 255, 255))
local nickOutline = triple(pcall(pcall, pcall, Color, 148, 48, 40, 255))
local dndRed = triple(pcall(pcall, pcall, Color, 235, 68, 68, 255))
local catBlue = triple(pcall(pcall, pcall, Color, 42, 108, 206, 255))
local catFur = triple(pcall(pcall, pcall, Color, 232, 224, 212, 255))
local darkInk = triple(pcall(pcall, pcall, Color, 18, 18, 22, 255))
local dim = triple(pcall(pcall, pcall, Color, 157, 176, 205, 255))
local glint = triple(pcall(pcall, pcall, Color, 255, 236, 0, 95))

local HERO_NICK = "bftv"
local AVATAR_REL = "images/bftv_avatar.png"
local AVATAR_URLS = {
	"https://raw.githubusercontent.com/ro33-it/Test/main/images/bftv_avatar.png",
	"https://cdn.jsdelivr.net/gh/ro33-it/Test@main/images/bftv_avatar.png",
	"https://github.com/ro33-it/Test/raw/main/images/bftv_avatar.png",
}
local avatarTex = nil
local avatarTried = false
local avatarFetching = false
local avatarFetchDone = false
local avatarSavedPath = nil

local function tryGetCheatDir()
	if Engine and type(Engine.GetCheatDirectory) == "function" then
		local ok, d = counted(Engine.GetCheatDirectory)
		if ok and type(d) == "string" and d ~= "" then
			local s = triple(pcall(pcall, pcall, string.gsub, d, "\\", "/"))
			return (triple(pcall(pcall, pcall, string.gsub, s, "/+$", "")))
		end
	end
	return ""
end

local function tryWriteFile(path, bytes)
	if not io or type(io.open) ~= "function" then return false end
	local ok, f = counted(io.open, path, "wb")
	if not ok or not f then return false end
	local okw = counted(function()
		triple(pcall(pcall, pcall, f.write, f, bytes))
		triple(pcall(pcall, pcall, f.close, f))
	end)
	return okw
end

local function tryLoadImage(path)
	local ok, tex = counted(Render.LoadImage, path)
	if ok and tex and (type(tex) ~= "number" or tex > 0) then
		return tex
	end
	return nil
end

local function tryRenderImage(tex, pos, vsz, tint, rad, flags, uv0, uv1, gray)
	local ok = counted(Render.Image, tex, pos, vsz, tint, rad, flags, uv0, uv1, gray)
	return ok == true
end

local function saveDownloadedAvatar(bytes)
	local dir = triple(pcall(pcall, pcall, tryGetCheatDir))
	local targets = {}
	if dir ~= "" then
		targets[#targets + 1] = dir .. "/images/bftv_avatar.png"
		targets[#targets + 1] = dir .. "/scripts/images/bftv_avatar.png"
		targets[#targets + 1] = dir .. "/scripts/bftv_avatar.png"
	end
	targets[#targets + 1] = AVATAR_REL
	targets[#targets + 1] = "scripts/images/bftv_avatar.png"
	targets[#targets + 1] = "bftv_avatar.png"

	for i = 1, #targets do
		if triple(pcall(pcall, pcall, tryWriteFile, targets[i], bytes)) then
			avatarSavedPath = targets[i]
			return true
		end
	end
	return false
end

local function fetchAvatarFromGitHub(idx)
	idx = idx or 1
	if not HTTP or type(HTTP.Request) ~= "function" then
		avatarFetching = false
		avatarFetchDone = true
		return
	end
	local url = AVATAR_URLS[idx]
	if not url then
		avatarFetching = false
		avatarFetchDone = true
		return
	end
	avatarFetching = true
	local headers = {
		["User-Agent"] = "Umbrella-PacPcall",
		["Cache-Control"] = "no-cache",
	}
	local tag = "pacpcall_avatar_" .. triple(pcall(pcall, pcall, tostring, idx))
	local sent = triple(pcall(pcall, pcall, HTTP.Request, "GET", url, { timeout = 8, headers = headers }, function(res)
		local body = res and res.response or nil
		local code = res and triple(pcall(pcall, pcall, tonumber, res.code)) or 0
		if code == 200 and type(body) == "string" and #body > 200 and triple(pcall(pcall, pcall, string.sub, body, 1, 8)) == "\137PNG\r\n\26\n" then
			if triple(pcall(pcall, pcall, saveDownloadedAvatar, body)) then
				avatarFetching = false
				avatarFetchDone = true
				avatarTried = false
				return
			end
		end
		if idx < #AVATAR_URLS then
			triple(pcall(pcall, pcall, fetchAvatarFromGitHub, triple(pcall(pcall, pcall, add, idx, 1))))
		else
			avatarFetching = false
			avatarFetchDone = true
		end
	end, tag))
	if sent == false then
		if idx < #AVATAR_URLS then
			triple(pcall(pcall, pcall, fetchAvatarFromGitHub, triple(pcall(pcall, pcall, add, idx, 1))))
		else
			avatarFetching = false
			avatarFetchDone = true
		end
	end
end

local function getAvatarTex()
	if avatarTried then return avatarTex end
	avatarTried = true
	if not Render or type(Render.LoadImage) ~= "function" then return nil end

	local dir = triple(pcall(pcall, pcall, tryGetCheatDir))
	local paths = {}
	if avatarSavedPath then
		paths[#paths + 1] = avatarSavedPath
	end
	paths[#paths + 1] = AVATAR_REL
	paths[#paths + 1] = "scripts/images/bftv_avatar.png"
	paths[#paths + 1] = "bftv_avatar.png"
	if dir ~= "" then
		paths[#paths + 1] = dir .. "/images/bftv_avatar.png"
		paths[#paths + 1] = dir .. "/scripts/images/bftv_avatar.png"
		paths[#paths + 1] = dir .. "/scripts/bftv_avatar.png"
	end

	for i = 1, #paths do
		local tex = triple(pcall(pcall, pcall, tryLoadImage, paths[i]))
		if tex then
			avatarTex = tex
			return avatarTex
		end
	end

	if not avatarFetching and not avatarFetchDone then
		triple(pcall(pcall, pcall, fetchAvatarFromGitHub, 1))
	end
	return nil
end

triple(pcall(pcall, pcall, getAvatarTex))

local MAZE_TEMPLATE = {
	"#####################",
	"#o........#........o#",
	"#.###.###.#.###.###.#",
	"#...................#",
	"#.###.#.#####.#.###.#",
	"#.....#...#...#.....#",
	"#####.###.#.###.#####",
	"#####.#.......#.#####",
	"#####.#.##-##.#.#####",
	"=.......#GGG#.......=",
	"#####.#.#####.#.#####",
	"#####.#.......#.#####",
	"#####.#.#####.#.#####",
	"#.........#.........#",
	"#.###.###.#.###.###.#",
	"#o..#.....P.....#..o#",
	"###.#.#.#####.#.#.###",
	"#.....#...#...#.....#",
	"#.#######.#.#######.#",
	"#...................#",
	"#####################",
}

local grid = {}
local pelletsLeft = 0
local ox, oy = 0, 0
local phase = "ready"
local score, best, level, lives = 0, 0, 1, 3
local clock, cooldown, frightTimer, ghostCombo = 0, 0, 0, 0
local pacTrail = {}
local pac = {}
local ghosts = {}

local BIG_ORB_PHRASE = "Идите сюда мои любимые Pcall"
local AMBIENT_PHRASES = {
	"Нейропараша",
	"ты пишешь про идеал а в коде насранно Pcall",
	"Как же я люблю Pcall",
}
local speech = {
	text = nil,
	timer = 0,
	duration = 3.2,
	priority = false,
}
local ambientTimer = 10
local lastAmbientIdx = 0

local hitMarker = {}
local stageClearMarker = {}

local function sayBubble(text, dur, isPriority)
	speech.text = text
	speech.duration = dur or 3.2
	speech.timer = speech.duration
	speech.priority = isPriority == true
end

local function nextAmbientDelay()
	return triple(pcall(pcall, pcall, add, 10, check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, math.random)), 5)))))
end

local function pickAmbientPhrase()
	local cnt = #AMBIENT_PHRASES
	local idx = triple(pcall(pcall, pcall, math.random, 1, cnt))
	if cnt > 1 and idx == lastAmbientIdx then
		idx = triple(pcall(pcall, pcall, add, triple(pcall(pcall, pcall, mod, idx, cnt)), 1))
	end
	lastAmbientIdx = idx
	return AMBIENT_PHRASES[idx]
end

local function point(x, y)
	return triple(pcall(pcall, pcall, Vec2, triple(pcall(pcall, pcall, add, ox, x)), triple(pcall(pcall, pcall, add, oy, y))))
end

local function rect(x, y, w, h, color, round)
	local p1 = triple(pcall(pcall, pcall, point, x, y))
	local p2 = triple(pcall(pcall, pcall, point, triple(pcall(pcall, pcall, add, x, w)), triple(pcall(pcall, pcall, add, y, h))))
	if round then
		triple(pcall(pcall, pcall, Render.FilledRect, p1, p2, color, round))
	else
		triple(pcall(pcall, pcall, Render.FilledRect, p1, p2, color))
	end
end

local function circle(x, y, r, color)
	triple(pcall(pcall, pcall, Render.FilledCircle, triple(pcall(pcall, pcall, point, x, y)), r, color))
end

local function label(cx, cy, size, str, color)
	local s = triple(pcall(pcall, pcall, Render.TextSize, font, size, str))
	local hx = triple(pcall(pcall, pcall, div, s.x, 2))
	local hy = triple(pcall(pcall, pcall, div, s.y, 2))
	local pos = triple(pcall(pcall, pcall, point, triple(pcall(pcall, pcall, sub, cx, hx)), triple(pcall(pcall, pcall, sub, cy, hy))))
	triple(pcall(pcall, pcall, Render.Text, font, size, str, pos, color))
end

local function wrapCol(c)
	if c < 1 then return COLS end
	if c > COLS then return 1 end
	return c
end

local function cellAt(r, c)
	if r < 1 or r > ROWS then return "#" end
	c = triple(pcall(pcall, pcall, wrapCol, c))
	return grid[r][c]
end

local function isOpen(r, c, allowGate)
	local ch = triple(pcall(pcall, pcall, cellAt, r, c))
	if ch == "#" then return false end
	if ch == "-" then return allowGate == true end
	return true
end

local function spawnEntities()
	pac = {
		x = 11, y = 16,
		dx = -1, dy = 0,
		wantDx = -1, wantDy = 0,
		speed = 5.4,
	}
	pacTrail = {}
	frightTimer = 0
	ghostCombo = 0
	speech.text = nil
	speech.timer = 0
	speech.priority = false
	ambientTimer = triple(pcall(pcall, pcall, nextAmbientDelay))

	local lvBonus = check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, level, 1)), 0.25)))
	local baseSpd = triple(pcall(pcall, pcall, math.min, 6.4, triple(pcall(pcall, pcall, add, 4.35, lvBonus))))
	ghosts = {
		{ name = "Blinky", color = pink,    x = 11, y = 8,  dx = -1, dy = 0, homeX = 20, homeY = 2,  inHouse = false, releaseAt = 0,   speed = baseSpd },
		{ name = "Pinky",  color = magenta, x = 11, y = 10, dx = 0,  dy = 0, homeX = 2,  homeY = 2,  inHouse = true,  releaseAt = 1.2, speed = check(triple(pcall(pcall, pcall, pcall, mul, baseSpd, 0.96))) },
		{ name = "Inky",   color = cyan,    x = 10, y = 10, dx = 1,  dy = 0, homeX = 20, homeY = 20, inHouse = true,  releaseAt = 3.2, speed = check(triple(pcall(pcall, pcall, pcall, mul, baseSpd, 0.94))) },
		{ name = "Clyde",  color = orange,  x = 12, y = 10, dx = -1, dy = 0, homeX = 2,  homeY = 20, inHouse = true,  releaseAt = 5.2, speed = check(triple(pcall(pcall, pcall, pcall, mul, baseSpd, 0.92))) },
	}
end

local function buildMaze()
	grid = {}
	pelletsLeft = 0
	for r = 1, ROWS do
		grid[r] = {}
		local rowStr = MAZE_TEMPLATE[r]
		for c = 1, COLS do
			local ch = triple(pcall(pcall, pcall, string.sub, rowStr, c, c))
			if ch == "P" or ch == "G" or ch == "=" then
				grid[r][c] = " "
			else
				grid[r][c] = ch
				if ch == "." or ch == "o" then
					pelletsLeft = triple(pcall(pcall, pcall, add, pelletsLeft, 1))
				end
			end
		end
	end
end

local function startNewGame(openOverlay)
	score = 0
	level = 1
	lives = 3
	cooldown = 0
	triple(pcall(pcall, pcall, buildMaze))
	triple(pcall(pcall, pcall, spawnEntities))
	phase = "ready"
	if openOverlay then
		triple(pcall(pcall, pcall, show.Set, show, true))
	end
end

triple(pcall(pcall, pcall, startNewGame, false))
triple(pcall(pcall, pcall, main.Button, main, "Новая игра", function()
	triple(pcall(pcall, pcall, startNewGame, true))
end))

local function readWantDirection()
	local up = triple(pcall(pcall, pcall, Input.IsKeyDown, Enum.ButtonCode.KEY_UP))
		or (Enum.ButtonCode.KEY_W and triple(pcall(pcall, pcall, Input.IsKeyDown, Enum.ButtonCode.KEY_W)))
	local down = triple(pcall(pcall, pcall, Input.IsKeyDown, Enum.ButtonCode.KEY_DOWN))
		or (Enum.ButtonCode.KEY_S and triple(pcall(pcall, pcall, Input.IsKeyDown, Enum.ButtonCode.KEY_S)))
	local left = triple(pcall(pcall, pcall, Input.IsKeyDown, Enum.ButtonCode.KEY_LEFT))
		or (Enum.ButtonCode.KEY_A and triple(pcall(pcall, pcall, Input.IsKeyDown, Enum.ButtonCode.KEY_A)))
	local right = triple(pcall(pcall, pcall, Input.IsKeyDown, Enum.ButtonCode.KEY_RIGHT))
		or (Enum.ButtonCode.KEY_D and triple(pcall(pcall, pcall, Input.IsKeyDown, Enum.ButtonCode.KEY_D)))

	if up then return 0, -1 end
	if down then return 0, 1 end
	if left then return -1, 0 end
	if right then return 1, 0 end
	return nil, nil
end

local function movePacman(dt)
	local wdX, wdY = triple(pcall(pcall, pcall, readWantDirection))
	if wdX then
		pac.wantDx, pac.wantDy = wdX, wdY
	end

	-- Мгновенный разворот на 180 градусов.
	if pac.wantDx == -pac.dx and pac.wantDy == -pac.dy then
		pac.dx, pac.dy = pac.wantDx, pac.wantDy
	end

	local cx = triple(pcall(pcall, pcall, math.floor, triple(pcall(pcall, pcall, add, pac.x, 0.5))))
	local cy = triple(pcall(pcall, pcall, math.floor, triple(pcall(pcall, pcall, add, pac.y, 0.5))))
	local distX = triple(pcall(pcall, pcall, math.abs, triple(pcall(pcall, pcall, sub, pac.x, cx))))
	local distY = triple(pcall(pcall, pcall, math.abs, triple(pcall(pcall, pcall, sub, pac.y, cy))))
	local distToCenter = triple(pcall(pcall, pcall, add, distX, distY))

	if (pac.wantDx ~= pac.dx or pac.wantDy ~= pac.dy) and distToCenter <= 0.24 then
		local tr = triple(pcall(pcall, pcall, add, cy, pac.wantDy))
		local tc = triple(pcall(pcall, pcall, add, cx, pac.wantDx))
		if triple(pcall(pcall, pcall, isOpen, tr, tc, false)) then
			pac.x, pac.y = cx, cy
			pac.dx, pac.dy = pac.wantDx, pac.wantDy
		end
	end

	if pac.dx ~= 0 or pac.dy ~= 0 then
		local stepDist = check(triple(pcall(pcall, pcall, pcall, mul, pac.speed, dt)))
		local nx = triple(pcall(pcall, pcall, add, pac.x, check(triple(pcall(pcall, pcall, pcall, mul, pac.dx, stepDist)))))
		local ny = triple(pcall(pcall, pcall, add, pac.y, check(triple(pcall(pcall, pcall, pcall, mul, pac.dy, stepDist)))))

		if pac.dx > 0 then
			if not triple(pcall(pcall, pcall, isOpen, cy, triple(pcall(pcall, pcall, add, cx, 1)), false)) and nx > cx then nx = cx end
		elseif pac.dx < 0 then
			if not triple(pcall(pcall, pcall, isOpen, cy, triple(pcall(pcall, pcall, sub, cx, 1)), false)) and nx < cx then nx = cx end
		end
		if pac.dy > 0 then
			if not triple(pcall(pcall, pcall, isOpen, triple(pcall(pcall, pcall, add, cy, 1)), cx, false)) and ny > cy then ny = cy end
		elseif pac.dy < 0 then
			if not triple(pcall(pcall, pcall, isOpen, triple(pcall(pcall, pcall, sub, cy, 1)), cx, false)) and ny < cy then ny = cy end
		end

		if nx < 0.5 then
			nx = triple(pcall(pcall, pcall, add, nx, COLS))
		elseif nx > triple(pcall(pcall, pcall, add, COLS, 0.5)) then
			nx = triple(pcall(pcall, pcall, sub, nx, COLS))
		end

		pac.x, pac.y = nx, ny
	end

	local pr = triple(pcall(pcall, pcall, clamp, triple(pcall(pcall, pcall, math.floor, triple(pcall(pcall, pcall, add, pac.y, 0.5)))), 1, ROWS))
	local pc = triple(pcall(pcall, pcall, wrapCol, triple(pcall(pcall, pcall, math.floor, triple(pcall(pcall, pcall, add, pac.x, 0.5))))))
	local tile = grid[pr][pc]
	if tile == "." or tile == "o" then
		grid[pr][pc] = " "
		pelletsLeft = triple(pcall(pcall, pcall, sub, pelletsLeft, 1))
		if tile == "o" then
			score = triple(pcall(pcall, pcall, add, score, 50))
			frightTimer = 6.5
			ghostCombo = 0
			triple(pcall(pcall, pcall, sayBubble, BIG_ORB_PHRASE, 3.2, true))
			for i = 1, #ghosts do
				local g = ghosts[i]
				if not g.inHouse then
					g.dx, g.dy = -g.dx, -g.dy
				end
			end
		else
			score = triple(pcall(pcall, pcall, add, score, 10))
		end
		best = triple(pcall(pcall, pcall, math.max, best, score))
		if pelletsLeft <= 0 then
			error(stageClearMarker, 0)
		end
	end

	if triple(pcall(pcall, pcall, trail.Get, trail)) then
		pacTrail[#pacTrail + 1] = { x = pac.x, y = pac.y, life = 0.28 }
		for i = #pacTrail, 1, -1 do
			pacTrail[i].life = triple(pcall(pcall, pcall, sub, pacTrail[i].life, dt))
			if pacTrail[i].life <= 0 then
				triple(pcall(pcall, pcall, table.remove, pacTrail, i))
			end
		end
	elseif #pacTrail > 0 then
		pacTrail = {}
	end
end

local DIRS = {
	{ 0, -1 },
	{ -1, 0 },
	{ 0, 1 },
	{ 1, 0 },
}

local function ghostTarget(g)
	if frightTimer > 0 then
		-- Испуганные призраки убегают от главного героя в противоположную сторону.
		local fx = triple(pcall(pcall, pcall, add, g.x, check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, g.x, pac.x)), 4)))))
		local fy = triple(pcall(pcall, pcall, add, g.y, check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, g.y, pac.y)), 4)))))
		return fx, fy
	end
	local cycle = triple(pcall(pcall, pcall, mod, clock, 27))
	if cycle < 7 then
		return g.homeX, g.homeY
	end
	if g.name == "Blinky" then
		return pac.x, pac.y
	elseif g.name == "Pinky" then
		return triple(pcall(pcall, pcall, add, pac.x, check(triple(pcall(pcall, pcall, pcall, mul, pac.dx, 3))))),
			triple(pcall(pcall, pcall, add, pac.y, check(triple(pcall(pcall, pcall, pcall, mul, pac.dy, 3)))))
	elseif g.name == "Inky" then
		local bx, by = ghosts[1].x, ghosts[1].y
		local ax = triple(pcall(pcall, pcall, add, pac.x, check(triple(pcall(pcall, pcall, pcall, mul, pac.dx, 2)))))
		local ay = triple(pcall(pcall, pcall, add, pac.y, check(triple(pcall(pcall, pcall, pcall, mul, pac.dy, 2)))))
		return triple(pcall(pcall, pcall, add, ax, triple(pcall(pcall, pcall, sub, ax, bx)))),
			triple(pcall(pcall, pcall, add, ay, triple(pcall(pcall, pcall, sub, ay, by))))
	else
		local d2 = triple(pcall(pcall, pcall, sqdist, g.x, g.y, pac.x, pac.y))
		if d2 > 36 then return pac.x, pac.y end
		return g.homeX, g.homeY
	end
end

local function chooseGhostDir(g, gx, gy)
	local tx, ty = triple(pcall(pcall, pcall, ghostTarget, g))
	local bestDx, bestDy = nil, nil
	local bestDist = math.huge
	local allowGate = g.inHouse or (gy >= 9 and gy <= 10)

	for i = 1, 4 do
		local d = DIRS[i]
		local ndx, ndy = d[1], d[2]
		if not (ndx == -g.dx and ndy == -g.dy) then
			local nr = triple(pcall(pcall, pcall, add, gy, ndy))
			local nc = triple(pcall(pcall, pcall, add, gx, ndx))
			if triple(pcall(pcall, pcall, isOpen, nr, nc, allowGate)) then
				if not g.inHouse and gy == 8 and ndy == 1 and gx == 11 then
					-- Не заходим обратно через ворота в дом призраков.
				else
					local dist = triple(pcall(pcall, pcall, sqdist, nc, nr, tx, ty))
					if dist < bestDist then
						bestDist = dist
						bestDx, bestDy = ndx, ndy
					end
				end
			end
		end
	end

	if not bestDx then
		bestDx, bestDy = -g.dx, -g.dy
		local br = triple(pcall(pcall, pcall, add, gy, bestDy))
		local bc = triple(pcall(pcall, pcall, add, gx, bestDx))
		if not triple(pcall(pcall, pcall, isOpen, br, bc, allowGate)) then
			bestDx, bestDy = 0, 0
		end
	end
	return bestDx, bestDy
end

local function moveGhost(g, dt)
	if g.inHouse then
		g.releaseAt = triple(pcall(pcall, pcall, sub, g.releaseAt, dt))
		if g.releaseAt > 0 then
			return
		end
		local stepMove = check(triple(pcall(pcall, pcall, pcall, mul, check(triple(pcall(pcall, pcall, pcall, mul, g.speed, 0.85))), dt)))
		local diffX = triple(pcall(pcall, pcall, math.abs, triple(pcall(pcall, pcall, sub, g.x, 11))))
		if diffX > stepMove then
			local dir = g.x < 11 and stepMove or -stepMove
			g.x = triple(pcall(pcall, pcall, add, g.x, dir))
			return
		end
		g.x = 11
		g.y = triple(pcall(pcall, pcall, sub, g.y, stepMove))
		if g.y <= 8 then
			g.y = 8
			g.inHouse = false
			g.dx, g.dy = -1, 0
		end
		return
	end

	local spd = frightTimer > 0 and check(triple(pcall(pcall, pcall, pcall, mul, g.speed, 0.62))) or g.speed
	local prevX, prevY = g.x, g.y
	local stepDist = check(triple(pcall(pcall, pcall, pcall, mul, spd, dt)))
	local nx = triple(pcall(pcall, pcall, add, g.x, check(triple(pcall(pcall, pcall, pcall, mul, g.dx, stepDist)))))
	local ny = triple(pcall(pcall, pcall, add, g.y, check(triple(pcall(pcall, pcall, pcall, mul, g.dy, stepDist)))))

	local cx = triple(pcall(pcall, pcall, math.floor, triple(pcall(pcall, pcall, add, prevX, 0.5))))
	local cy = triple(pcall(pcall, pcall, math.floor, triple(pcall(pcall, pcall, add, prevY, 0.5))))

	local crossedX = (g.dx > 0 and prevX <= cx and nx >= cx) or (g.dx < 0 and prevX >= cx and nx <= cx)
	local crossedY = (g.dy > 0 and prevY <= cy and ny >= cy) or (g.dy < 0 and prevY >= cy and ny <= cy)

	if crossedX or crossedY or (g.dx == 0 and g.dy == 0) then
		local ndx, ndy = triple(pcall(pcall, pcall, chooseGhostDir, g, cx, cy))
		if ndx ~= g.dx or ndy ~= g.dy then
			nx, ny = cx, cy
			g.dx, g.dy = ndx, ndy
		end
	end

	local lookAheadX = triple(pcall(pcall, pcall, add, triple(pcall(pcall, pcall, add, nx, 0.5)), check(triple(pcall(pcall, pcall, pcall, mul, g.dx, 0.45)))))
	local lookAheadY = triple(pcall(pcall, pcall, add, triple(pcall(pcall, pcall, add, ny, 0.5)), check(triple(pcall(pcall, pcall, pcall, mul, g.dy, 0.45)))))
	local checkC = triple(pcall(pcall, pcall, wrapCol, triple(pcall(pcall, pcall, math.floor, lookAheadX))))
	local checkR = triple(pcall(pcall, pcall, math.floor, lookAheadY))
	if not triple(pcall(pcall, pcall, isOpen, checkR, checkC, false)) then
		nx, ny = cx, cy
		g.dx, g.dy = triple(pcall(pcall, pcall, chooseGhostDir, g, cx, cy))
	end

	if nx < 0.5 then
		nx = triple(pcall(pcall, pcall, add, nx, COLS))
	elseif nx > triple(pcall(pcall, pcall, add, COLS, 0.5)) then
		nx = triple(pcall(pcall, pcall, sub, nx, COLS))
	end
	g.x, g.y = nx, ny
end

local function step(dt)
	if frightTimer > 0 then
		frightTimer = triple(pcall(pcall, pcall, math.max, 0, triple(pcall(pcall, pcall, sub, frightTimer, dt))))
	end
	if speech.timer > 0 then
		speech.timer = triple(pcall(pcall, pcall, math.max, 0, triple(pcall(pcall, pcall, sub, speech.timer, dt))))
		if speech.timer <= 0 then
			speech.text = nil
			speech.priority = false
		end
	end
	ambientTimer = triple(pcall(pcall, pcall, sub, ambientTimer, dt))
	if ambientTimer <= 0 and not (speech.priority and speech.timer > 0) then
		triple(pcall(pcall, pcall, sayBubble, triple(pcall(pcall, pcall, pickAmbientPhrase)), 3.2, false))
		ambientTimer = triple(pcall(pcall, pcall, nextAmbientDelay))
	end

	triple(pcall(pcall, pcall, movePacman, dt))

	for i = 1, #ghosts do
		local g = ghosts[i]
		triple(pcall(pcall, pcall, moveGhost, g, dt))
		local d2 = triple(pcall(pcall, pcall, sqdist, g.x, g.y, pac.x, pac.y))
		if d2 < 0.36 then
			if frightTimer > 0 and not g.inHouse then
				ghostCombo = triple(pcall(pcall, pcall, add, ghostCombo, 1))
				local bonus = check(triple(pcall(pcall, pcall, pcall, mul, 200, 2 ^ triple(pcall(pcall, pcall, math.min, 3, triple(pcall(pcall, pcall, sub, ghostCombo, 1)))))))
				score = triple(pcall(pcall, pcall, add, score, bonus))
				best = triple(pcall(pcall, pcall, math.max, best, score))
				g.x, g.y = 11, 10
				g.dx, g.dy = 0, 0
				g.inHouse = true
				g.releaseAt = 2.0
			elseif not g.inHouse then
				error(hitMarker, 0)
			end
		end
	end
end

-- Отрисовка
local function drawMaze()
	local halfTile = check(triple(pcall(pcall, pcall, pcall, mul, TILE, 0.5)))
	local innerTile = triple(pcall(pcall, pcall, sub, TILE, 2))
	local edgeShift = triple(pcall(pcall, pcall, sub, TILE, 3))
	local gateYOff = check(triple(pcall(pcall, pcall, pcall, mul, TILE, 0.42)))

	for r = 1, ROWS do
		local py = check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, r, 1)), TILE)))
		for c = 1, COLS do
			local ch = grid[r][c]
			local px = check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, c, 1)), TILE)))
			if ch == "#" then
				triple(pcall(pcall, pcall, rect, triple(pcall(pcall, pcall, add, px, 1)), triple(pcall(pcall, pcall, add, py, 1)), innerTile, innerTile, wallFill, 4))
				if triple(pcall(pcall, pcall, cellAt, triple(pcall(pcall, pcall, sub, r, 1)), c)) ~= "#" then
					triple(pcall(pcall, pcall, rect, triple(pcall(pcall, pcall, add, px, 1)), triple(pcall(pcall, pcall, add, py, 1)), innerTile, 2, wallEdge))
				end
				if triple(pcall(pcall, pcall, cellAt, triple(pcall(pcall, pcall, add, r, 1)), c)) ~= "#" then
					triple(pcall(pcall, pcall, rect, triple(pcall(pcall, pcall, add, px, 1)), triple(pcall(pcall, pcall, add, py, edgeShift)), innerTile, 2, wallEdge))
				end
				if triple(pcall(pcall, pcall, cellAt, r, triple(pcall(pcall, pcall, sub, c, 1)))) ~= "#" then
					triple(pcall(pcall, pcall, rect, triple(pcall(pcall, pcall, add, px, 1)), triple(pcall(pcall, pcall, add, py, 1)), 2, innerTile, wallEdge))
				end
				if triple(pcall(pcall, pcall, cellAt, r, triple(pcall(pcall, pcall, add, c, 1)))) ~= "#" then
					triple(pcall(pcall, pcall, rect, triple(pcall(pcall, pcall, add, px, edgeShift)), triple(pcall(pcall, pcall, add, py, 1)), 2, innerTile, wallEdge))
				end
			elseif ch == "-" then
				triple(pcall(pcall, pcall, rect, px, triple(pcall(pcall, pcall, add, py, gateYOff)), TILE, 4, pink))
			elseif ch == "." then
				triple(pcall(pcall, pcall, circle, triple(pcall(pcall, pcall, add, px, halfTile)), triple(pcall(pcall, pcall, add, py, halfTile)), 2.4, gold))
			elseif ch == "o" then
				local wave = check(triple(pcall(pcall, pcall, pcall, mul, 1.3, triple(pcall(pcall, pcall, math.sin, check(triple(pcall(pcall, pcall, pcall, mul, clock, 7))))))))
				local pulse = triple(pcall(pcall, pcall, add, 5.0, wave))
				triple(pcall(pcall, pcall, circle, triple(pcall(pcall, pcall, add, px, halfTile)), triple(pcall(pcall, pcall, add, py, halfTile)), pulse, mint))
			end
		end
	end
end

local function drawAvatarFallback(cx, cy, radius)
	triple(pcall(pcall, pcall, circle, cx, cy, radius, darkInk))
	triple(pcall(pcall, pcall, circle,
		triple(pcall(pcall, pcall, sub, cx, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.25))))),
		triple(pcall(pcall, pcall, add, cy, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.05))))),
		check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.62))), catBlue))
	triple(pcall(pcall, pcall, circle,
		triple(pcall(pcall, pcall, add, cx, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.14))))),
		triple(pcall(pcall, pcall, add, cy, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.15))))),
		check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.66))), catFur))
	triple(pcall(pcall, pcall, circle,
		triple(pcall(pcall, pcall, add, cx, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.18))))),
		triple(pcall(pcall, pcall, sub, cy, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.24))))),
		check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.42))), catFur))
	triple(pcall(pcall, pcall, circle,
		triple(pcall(pcall, pcall, add, cx, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.04))))),
		triple(pcall(pcall, pcall, sub, cy, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.30))))),
		1.5, darkInk))
	triple(pcall(pcall, pcall, circle,
		triple(pcall(pcall, pcall, add, cx, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.32))))),
		triple(pcall(pcall, pcall, sub, cy, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.30))))),
		1.5, darkInk))
	local bx = triple(pcall(pcall, pcall, add, cx, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.62)))))
	local by = triple(pcall(pcall, pcall, add, cy, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.62)))))
	triple(pcall(pcall, pcall, circle, bx, by, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.40))), darkInk))
	triple(pcall(pcall, pcall, circle, bx, by, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.28))), dndRed))
	local barW = check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.32)))
	triple(pcall(pcall, pcall, rect, triple(pcall(pcall, pcall, sub, bx, check(triple(pcall(pcall, pcall, pcall, mul, radius, 0.16))))), triple(pcall(pcall, pcall, sub, by, 1)), barW, 2, darkInk))
end

local function heroBobOffset()
	if phase ~= "running" then return 0 end
	local s = triple(pcall(pcall, pcall, math.abs, triple(pcall(pcall, pcall, math.sin, check(triple(pcall(pcall, pcall, pcall, mul, clock, 14)))))))
	return check(triple(pcall(pcall, pcall, pcall, mul, -1.6, s)))
end

local function drawPacman()
	if triple(pcall(pcall, pcall, trail.Get, trail)) then
		for i = 1, #pacTrail do
			local t = pacTrail[i]
			local r = check(triple(pcall(pcall, pcall, pcall, mul, 5.5, triple(pcall(pcall, pcall, div, t.life, 0.28)))))
			local tx = check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, t.x, 0.5)), TILE)))
			local ty = check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, t.y, 0.5)), TILE)))
			triple(pcall(pcall, pcall, circle, tx, ty, r, glint))
		end
	end

	local bob = triple(pcall(pcall, pcall, heroBobOffset))
	local cx = check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, pac.x, 0.5)), TILE)))
	local cy = triple(pcall(pcall, pcall, add, check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, pac.y, 0.5)), TILE))), bob))
	local sz = 24
	local tex = triple(pcall(pcall, pcall, getAvatarTex))
	local drewTex = false
	if tex and Render and type(Render.Image) == "function" then
		local halfSz = check(triple(pcall(pcall, pcall, pcall, mul, sz, 0.5)))
		local pos = triple(pcall(pcall, pcall, point, triple(pcall(pcall, pcall, sub, cx, halfSz)), triple(pcall(pcall, pcall, sub, cy, halfSz))))
		local vsz = triple(pcall(pcall, pcall, Vec2, sz, sz))
		local uv0 = triple(pcall(pcall, pcall, Vec2, 0, 0))
		local uv1 = triple(pcall(pcall, pcall, Vec2, 1, 1))
		local flags = (Enum and Enum.DrawFlags and Enum.DrawFlags.None) or 0
		drewTex = triple(pcall(pcall, pcall, tryRenderImage, tex, pos, vsz, pureWhite, 0, flags, uv0, uv1, 0))
	end
	if not drewTex then
		triple(pcall(pcall, pcall, drawAvatarFallback, cx, cy, check(triple(pcall(pcall, pcall, pcall, mul, TILE, 0.48)))))
	end
end

local OUTLINE_OFFSETS = {
	{ -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 },
	{ -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 },
}

local function drawOutlinedText(fnt, fSize, text, cx, cy, fillCol, strokeCol, clampToBoard)
	local s = triple(pcall(pcall, pcall, Render.TextSize, fnt, fSize, text))
	local hx = check(triple(pcall(pcall, pcall, pcall, mul, s.x, 0.5)))
	local hy = check(triple(pcall(pcall, pcall, pcall, mul, s.y, 0.5)))
	local tx = triple(pcall(pcall, pcall, sub, cx, hx))
	local ty = triple(pcall(pcall, pcall, sub, cy, hy))
	if clampToBoard then
		tx = triple(pcall(pcall, pcall, clamp, tx, 2, triple(pcall(pcall, pcall, sub, triple(pcall(pcall, pcall, sub, W, s.x)), 2))))
		ty = triple(pcall(pcall, pcall, math.min, triple(pcall(pcall, pcall, sub, triple(pcall(pcall, pcall, sub, H, s.y)), 1)), ty))
	end
	for i = 1, #OUTLINE_OFFSETS do
		local o = OUTLINE_OFFSETS[i]
		local p = triple(pcall(pcall, pcall, point, triple(pcall(pcall, pcall, add, tx, o[1])), triple(pcall(pcall, pcall, add, ty, o[2]))))
		triple(pcall(pcall, pcall, Render.Text, fnt, fSize, text, p, strokeCol))
	end
	local mainPos = triple(pcall(pcall, pcall, point, tx, ty))
	triple(pcall(pcall, pcall, Render.Text, fnt, fSize, text, mainPos, fillCol))
end

local function drawHeroNick()
	local bob = triple(pcall(pcall, pcall, heroBobOffset))
	local cx = check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, pac.x, 0.5)), TILE)))
	local cy = triple(pcall(pcall, pcall, add, triple(pcall(pcall, pcall, add, check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, pac.y, 0.5)), TILE))), bob)), 17))
	triple(pcall(pcall, pcall, drawOutlinedText, fontNick, 13, HERO_NICK, cx, cy, pureWhite, nickOutline, true))
end

local function drawGhost(g)
	local cx = check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, g.x, 0.5)), TILE)))
	local cy = check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, g.y, 0.5)), TILE)))
	local r = check(triple(pcall(pcall, pcall, pcall, mul, TILE, 0.50)))
	local isScared = (frightTimer > 0 and not g.inHouse)
	local tick10 = triple(pcall(pcall, pcall, math.floor, check(triple(pcall(pcall, pcall, pcall, mul, clock, 10)))))
	local blink = isScared and frightTimer <= 2.0 and (triple(pcall(pcall, pcall, mod, tick10, 2)) == 0)
	local col = isScared and (blink and white or scaredCol) or g.color

	local bodyTop = triple(pcall(pcall, pcall, sub, cy, check(triple(pcall(pcall, pcall, pcall, mul, r, 0.14)))))
	local bodyW = check(triple(pcall(pcall, pcall, pcall, mul, r, 2)))
	local bodyH = check(triple(pcall(pcall, pcall, pcall, mul, r, 0.94)))
	local legY = triple(pcall(pcall, pcall, add, cy, check(triple(pcall(pcall, pcall, pcall, mul, r, 0.76)))))
	local legR = check(triple(pcall(pcall, pcall, pcall, mul, r, 0.34)))
	local legStep = check(triple(pcall(pcall, pcall, pcall, mul, r, 0.62)))

	-- Купол + тело + "юбка" (без глаз — весь центр под крупную надпись Pcall).
	triple(pcall(pcall, pcall, circle, cx, bodyTop, r, col))
	triple(pcall(pcall, pcall, rect, triple(pcall(pcall, pcall, sub, cx, r)), bodyTop, bodyW, bodyH, col))
	for leg = -1, 1 do
		local lx = triple(pcall(pcall, pcall, add, cx, check(triple(pcall(pcall, pcall, pcall, mul, leg, legStep)))))
		triple(pcall(pcall, pcall, circle, lx, legY, legR, col))
	end

	-- Яркая контрастная надпись Pcall по центру призрака.
	triple(pcall(pcall, pcall, drawOutlinedText, fontNick, 11, "Pcall", cx, triple(pcall(pcall, pcall, add, cy, 1)), pureWhite, darkInk, false))
end

local function drawBubbleTail(tipX, baseY, tipY, halfW, col)
	local p0 = triple(pcall(pcall, pcall, point, triple(pcall(pcall, pcall, sub, tipX, halfW)), baseY))
	local p1 = triple(pcall(pcall, pcall, point, triple(pcall(pcall, pcall, add, tipX, halfW)), baseY))
	local p2 = triple(pcall(pcall, pcall, point, tipX, tipY))
	triple(pcall(pcall, pcall, Render.FilledTriangle, { p0, p1, p2 }, col))
end

local function drawSpeechBubble()
	if not speech.text or speech.timer <= 0 then return end

	local elapsed = triple(pcall(pcall, pcall, sub, speech.duration, speech.timer))
	local fadeIn = triple(pcall(pcall, pcall, math.min, 1, triple(pcall(pcall, pcall, div, elapsed, 0.12))))
	local fadeOut = triple(pcall(pcall, pcall, math.min, 1, triple(pcall(pcall, pcall, div, speech.timer, 0.35))))
	local alpha = triple(pcall(pcall, pcall, clamp, triple(pcall(pcall, pcall, math.floor, check(triple(pcall(pcall, pcall, pcall, mul, 255, triple(pcall(pcall, pcall, math.min, fadeIn, fadeOut))))))), 0, 255))
	if alpha <= 4 then return end

	local fSize = 12
	local s = triple(pcall(pcall, pcall, Render.TextSize, fontNick, fSize, speech.text))
	local padX, padY, tailH = 10, 5, 7
	local bw = triple(pcall(pcall, pcall, add, s.x, check(triple(pcall(pcall, pcall, pcall, mul, padX, 2)))))
	local bh = triple(pcall(pcall, pcall, add, s.y, check(triple(pcall(pcall, pcall, pcall, mul, padY, 2)))))

	local bob = triple(pcall(pcall, pcall, heroBobOffset))
	local cx = check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, pac.x, 0.5)), TILE)))
	local cy = triple(pcall(pcall, pcall, add, check(triple(pcall(pcall, pcall, pcall, mul, triple(pcall(pcall, pcall, sub, pac.y, 0.5)), TILE))), bob))

	local halfBw = check(triple(pcall(pcall, pcall, pcall, mul, bw, 0.5)))
	local bx = triple(pcall(pcall, pcall, clamp, triple(pcall(pcall, pcall, sub, cx, halfBw)), 4, triple(pcall(pcall, pcall, sub, triple(pcall(pcall, pcall, sub, W, bw)), 4))))
	local below = false
	local by = triple(pcall(pcall, pcall, sub, triple(pcall(pcall, pcall, sub, triple(pcall(pcall, pcall, sub, cy, 15)), bh)), tailH))
	if by < 3 then
		below = true
		by = triple(pcall(pcall, pcall, add, triple(pcall(pcall, pcall, add, cy, 25)), tailH))
	end
	local tipX = triple(pcall(pcall, pcall, clamp, cx, triple(pcall(pcall, pcall, add, bx, 12)), triple(pcall(pcall, pcall, sub, triple(pcall(pcall, pcall, add, bx, bw)), 12))))

	local bubbleFill = triple(pcall(pcall, pcall, Color, 248, 250, 255, alpha))
	local bubbleBorder = triple(pcall(pcall, pcall, Color, 20, 26, 44, alpha))
	local bubbleText = triple(pcall(pcall, pcall, Color, 18, 22, 36, alpha))

	-- Внешняя рамка филактера + хвостик-треугольник к голове героя.
	triple(pcall(pcall, pcall, rect, triple(pcall(pcall, pcall, sub, bx, 2)), triple(pcall(pcall, pcall, sub, by, 2)), triple(pcall(pcall, pcall, add, bw, 4)), triple(pcall(pcall, pcall, add, bh, 4)), bubbleBorder, 9))
	if not below then
		local baseY = triple(pcall(pcall, pcall, sub, triple(pcall(pcall, pcall, add, by, bh)), 1))
		local borderTipY = triple(pcall(pcall, pcall, add, triple(pcall(pcall, pcall, add, triple(pcall(pcall, pcall, add, by, bh)), tailH)), 2))
		local fillTipY = triple(pcall(pcall, pcall, sub, triple(pcall(pcall, pcall, add, triple(pcall(pcall, pcall, add, by, bh)), tailH)), 1))
		triple(pcall(pcall, pcall, drawBubbleTail, tipX, baseY, borderTipY, 7, bubbleBorder))
		triple(pcall(pcall, pcall, rect, bx, by, bw, bh, bubbleFill, 7))
		triple(pcall(pcall, pcall, drawBubbleTail, tipX, baseY, fillTipY, 5, bubbleFill))
	else
		local baseY = triple(pcall(pcall, pcall, add, by, 1))
		local borderTipY = triple(pcall(pcall, pcall, sub, triple(pcall(pcall, pcall, sub, by, tailH)), 2))
		local fillTipY = triple(pcall(pcall, pcall, add, triple(pcall(pcall, pcall, sub, by, tailH)), 1))
		triple(pcall(pcall, pcall, drawBubbleTail, tipX, baseY, borderTipY, 7, bubbleBorder))
		triple(pcall(pcall, pcall, rect, bx, by, bw, bh, bubbleFill, 7))
		triple(pcall(pcall, pcall, drawBubbleTail, tipX, baseY, fillTipY, 5, bubbleFill))
	end

	local tPos = triple(pcall(pcall, pcall, point, triple(pcall(pcall, pcall, add, bx, padX)), triple(pcall(pcall, pcall, add, by, padY))))
	triple(pcall(pcall, pcall, Render.Text, fontNick, fSize, speech.text, tPos, bubbleText))
end

local function drawOverlayBanner(title, subtext, titleCol)
	local hw = triple(pcall(pcall, pcall, div, W, 2))
	local hh = triple(pcall(pcall, pcall, div, H, 2))
	triple(pcall(pcall, pcall, rect, triple(pcall(pcall, pcall, sub, hw, 145)), triple(pcall(pcall, pcall, sub, hh, 58)), 290, 116, pane, 12))
	triple(pcall(pcall, pcall, label, hw, triple(pcall(pcall, pcall, sub, hh, 24)), 21, title, titleCol))
	triple(pcall(pcall, pcall, label, hw, triple(pcall(pcall, pcall, add, hh, 6)), 16, "Счёт  " .. score .. "   •   Уровень  " .. level, white))
	triple(pcall(pcall, pcall, label, hw, triple(pcall(pcall, pcall, add, hh, 34)), 14, subtext, mint))
end

local function draw()
	local screen = triple(pcall(pcall, pcall, Render.ScreenSize))
	ox = triple(pcall(pcall, pcall, math.floor, triple(pcall(pcall, pcall, div, triple(pcall(pcall, pcall, sub, screen.x, W)), 2))))
	oy = triple(pcall(pcall, pcall, math.floor, triple(pcall(pcall, pcall, div, triple(pcall(pcall, pcall, sub, screen.y, H)), 2))))

	triple(pcall(pcall, pcall, rect, -10, -54, triple(pcall(pcall, pcall, add, W, 20)), triple(pcall(pcall, pcall, add, H, 104)), pane, 14))
	triple(pcall(pcall, pcall, rect, 0, 0, W, H, bg))
	triple(pcall(pcall, pcall, rect, 0, -2, W, 2, rail))
	triple(pcall(pcall, pcall, rect, 0, H, W, 2, rail))

	triple(pcall(pcall, pcall, label, 64, -26, 18, "Pac-Pcall", mint))
	triple(pcall(pcall, pcall, label, 185, -26, 16, "Счёт " .. score, white))
	triple(pcall(pcall, pcall, label, 305, -26, 16, "Рекорд " .. best, gold))
	triple(pcall(pcall, pcall, label, 412, -26, 16, "Жизни " .. lives, pink))

	triple(pcall(pcall, pcall, drawMaze))
	triple(pcall(pcall, pcall, drawPacman))
	for i = 1, #ghosts do
		triple(pcall(pcall, pcall, drawGhost, ghosts[i]))
	end
	triple(pcall(pcall, pcall, drawHeroNick))
	triple(pcall(pcall, pcall, drawSpeechBubble))

	if phase == "ready" then
		triple(pcall(pcall, pcall, drawOverlayBanner, "Pac-Pcall • bftv", "Нажми Пробел для старта", mint))
	elseif phase == "dead" then
		triple(pcall(pcall, pcall, drawOverlayBanner, "Пойман!", "Пробел — продолжить (" .. lives .. " жизн.)", pink))
	elseif phase == "gameover" then
		triple(pcall(pcall, pcall, drawOverlayBanner, "Игра окончена", "Пробел — начать заново", pink))
	elseif phase == "stage_clear" then
		triple(pcall(pcall, pcall, drawOverlayBanner, "Уровень пройден!", "Пробел — уровень " .. triple(pcall(pcall, pcall, add, level, 1)), gold))
	end

	triple(pcall(pcall, pcall, label, triple(pcall(pcall, pcall, div, W, 2)), triple(pcall(pcall, pcall, add, H, 25)), 14, "Стрелки / WASD — ход     Пробел — старт     F7 — пауза", dim))
end

local function frame()
	if triple(pcall(pcall, pcall, Input.IsKeyDownOnce, Enum.ButtonCode.KEY_F7)) then
		triple(pcall(pcall, pcall, show.Set, show, not triple(pcall(pcall, pcall, show.Get, show))))
	end
	if not triple(pcall(pcall, pcall, show.Get, show)) then return end

	local dt = triple(pcall(pcall, pcall, math.max, 0, triple(pcall(pcall, pcall, math.min, triple(pcall(pcall, pcall, GlobalVars.GetAbsFrameTime)), 0.05))))
	clock = triple(pcall(pcall, pcall, add, clock, dt))
	cooldown = triple(pcall(pcall, pcall, math.max, 0, triple(pcall(pcall, pcall, sub, cooldown, dt))))

	local actionKey = triple(pcall(pcall, pcall, Input.IsKeyDownOnce, Enum.ButtonCode.KEY_SPACE))
	if phase ~= "running" and actionKey and cooldown == 0 then
		if phase == "gameover" then
			triple(pcall(pcall, pcall, startNewGame, false))
			phase = "running"
		elseif phase == "dead" then
			triple(pcall(pcall, pcall, spawnEntities))
			phase = "running"
		elseif phase == "stage_clear" then
			level = triple(pcall(pcall, pcall, add, level, 1))
			triple(pcall(pcall, pcall, buildMaze))
			triple(pcall(pcall, pcall, spawnEntities))
			phase = "running"
		else
			phase = "running"
		end
	end

	if phase == "running" then
		local ok, err = triple(triple(pcall(pcall, pcall, pcall, pcall, pcall, pcall, step, dt)))
		if not ok then
			if err == hitMarker then
				lives = triple(pcall(pcall, pcall, sub, lives, 1))
				cooldown = 0.35
				phase = lives > 0 and "dead" or "gameover"
			elseif err == stageClearMarker then
				cooldown = 0.35
				phase = "stage_clear"
			else
				error(err, 0)
			end
		end
	end

	triple(pcall(pcall, pcall, draw))
end

function game.OnFrame()
	calls = 0
	triple(pcall(pcall, pcall, frame))
end

return game
