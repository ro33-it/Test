---@diagnostic disable: undefined-global, param-type-mismatch, inject-field
-- Pac-Pcall | Umbrella API v2
-- Pac-Man в стиле Flappy Pcall: все шаги физики, AI и рендера идут через цепочки pcall.
-- Хоткей по умолчанию: F7 (не конфликтует с F6 в pcall_hop.lua).

local nativePcall = pcall
local calls = 0
local function counted(fn, ...)
	calls = calls + 1
	return nativePcall(fn, ...)
end

local function check(ok, ...)
	if not ok then
		local err = ...
		error(err, 0)
	end
	return ...
end

local function triple(...)
	return check(check(check(...)))
end

local function eight(fn, ...)
	return check(check(triple(triple(counted(
		counted, counted, counted, counted, counted, counted, counted, fn, ...
	)))))
end

-- У координат Vec2 вложенность 25 уровней, у логики и рендера — 4 уровня.
local function pcall(fn, ...)
	if fn == Vec2 then
		return eight(eight, eight, counted, fn, ...)
	end
	return triple(counted(counted, counted, counted, fn, ...))
end

local game = {}

-- ============================================================================
-- Меню: Scripts -> Scripts -> Pac-Pcall -> Лабиринт
-- ============================================================================
local tab = triple(pcall(pcall, pcall, Menu.Create, "Scripts", "Scripts", "Pac-Pcall"))
local page = triple(pcall(pcall, pcall, tab.Create, tab, "Лабиринт"))
local main = triple(pcall(pcall, pcall, page.Create, page, "Мини-игра", Enum.GroupSide.Left))
local hints = triple(pcall(pcall, pcall, page.Create, page, "Управление", Enum.GroupSide.Right))

local show = triple(pcall(pcall, pcall, main.Switch, main, "Показать игру (F7)", false))
local trail = triple(pcall(pcall, pcall, main.Switch, main, "След за bftv", true))

triple(pcall(pcall, pcall, hints.Label, hints, "F7  •  Открыть / скрыть (пауза)"))
triple(pcall(pcall, pcall, hints.Label, hints, "Пробел  •  Старт / рестарт"))
triple(pcall(pcall, pcall, hints.Label, hints, "Стрелки / WASD  •  Движение"))
triple(pcall(pcall, pcall, hints.Label, hints, "Крупные сферы пугают призраков"))

local font = triple(pcall(pcall, pcall, Render.LoadFont, "Arial", 0, 700))
local fontNick = triple(pcall(pcall, pcall, Render.LoadFont, "Arial", 0, 800))

-- ============================================================================
-- Палитра и геометрия (в стиле pcall_hop.lua)
-- ============================================================================
local COLS, ROWS, TILE = 21, 21, 22
local W, H = COLS * TILE, ROWS * TILE

local pane = triple(pcall(pcall, pcall, Color, 24, 31, 52, 255))
local bg = triple(pcall(pcall, pcall, Color, 15, 21, 38, 255))
local rail = triple(pcall(pcall, pcall, Color, 48, 61, 88, 255))
local wallFill = triple(pcall(pcall, pcall, Color, 31, 43, 74, 255))
local wallEdge = triple(pcall(pcall, pcall, Color, 81, 234, 185, 210))
local mint = triple(pcall(pcall, pcall, Color, 81, 234, 185, 255))
local pink = triple(pcall(pcall, pcall, Color, 255, 110, 142, 255))
local gold = triple(pcall(pcall, pcall, Color, 255, 213, 92, 255))
local pacCol = triple(pcall(pcall, pcall, Color, 255, 236, 0, 255))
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

local function getCheatDir()
	if Engine and type(Engine.GetCheatDirectory) == "function" then
		local ok, d = nativePcall(Engine.GetCheatDirectory)
		if ok and type(d) == "string" and d ~= "" then
			return (d:gsub("\\", "/"):gsub("/+$", ""))
		end
	end
	return ""
end

local function writeBinary(path, bytes)
	if not io or type(io.open) ~= "function" then return false end
	local ok, f = nativePcall(io.open, path, "wb")
	if not ok or not f then return false end
	local okw = nativePcall(function()
		f:write(bytes)
		f:close()
	end)
	return okw
end

local function saveDownloadedAvatar(bytes)
	local dir = getCheatDir()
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
		if writeBinary(targets[i], bytes) then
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
	local sent = HTTP.Request("GET", url, { timeout = 8, headers = headers }, function(res)
		local body = res and res.response or nil
		local code = res and tonumber(res.code) or 0
		if code == 200 and type(body) == "string" and #body > 200 and body:sub(1, 8) == "\137PNG\r\n\26\n" then
			if saveDownloadedAvatar(body) then
				avatarFetching = false
				avatarFetchDone = true
				avatarTried = false
				return
			end
		end
		if idx < #AVATAR_URLS then
			fetchAvatarFromGitHub(idx + 1)
		else
			avatarFetching = false
			avatarFetchDone = true
		end
	end, "pacpcall_avatar_" .. tostring(idx))
	if sent == false then
		if idx < #AVATAR_URLS then
			fetchAvatarFromGitHub(idx + 1)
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

	local dir = getCheatDir()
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
		local ok, tex = nativePcall(Render.LoadImage, paths[i])
		if ok and tex and (type(tex) ~= "number" or tex > 0) then
			avatarTex = tex
			return avatarTex
		end
	end

	if not avatarFetching and not avatarFetchDone then
		fetchAvatarFromGitHub(1)
	end
	return nil
end

nativePcall(getAvatarTex)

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
local phase = "ready" -- "ready" | "running" | "dead" | "gameover" | "stage_clear"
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

local function sayBubble(text, dur, isPriority)
	speech.text = text
	speech.duration = dur or 3.2
	speech.timer = speech.duration
	speech.priority = isPriority == true
end

local function nextAmbientDelay()
	return 10 + math.random() * 5
end

local function pickAmbientPhrase()
	local idx = math.random(1, #AMBIENT_PHRASES)
	if #AMBIENT_PHRASES > 1 and idx == lastAmbientIdx then
		idx = (idx % #AMBIENT_PHRASES) + 1
	end
	lastAmbientIdx = idx
	return AMBIENT_PHRASES[idx]
end

local hitMarker = {}
local stageClearMarker = {}

local function add(a, b) return a + b end
local function sub(a, b) return a - b end
local function mul(a, b) return a * b end

local function point(x, y)
	return triple(pcall(pcall, pcall, Vec2, ox + x, oy + y))
end

local function rect(x, y, w, h, color, round)
	local p1 = triple(pcall(pcall, pcall, point, x, y))
	local p2 = triple(pcall(pcall, pcall, point, x + w, y + h))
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
	local pos = triple(pcall(pcall, pcall, point, cx - s.x / 2, cy - s.y / 2))
	triple(pcall(pcall, pcall, Render.Text, font, size, str, pos, color))
end

local function wrapCol(c)
	if c < 1 then return COLS end
	if c > COLS then return 1 end
	return c
end

local function cellAt(r, c)
	if r < 1 or r > ROWS then return "#" end
	c = wrapCol(c)
	return grid[r][c]
end

local function isOpen(r, c, allowGate)
	local ch = cellAt(r, c)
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

	local baseSpd = math.min(6.4, 4.35 + (level - 1) * 0.25)
	ghosts = {
		{ name = "Blinky", color = pink,    x = 11, y = 8,  dx = -1, dy = 0, homeX = 20, homeY = 2,  inHouse = false, releaseAt = 0,   speed = baseSpd },
		{ name = "Pinky",  color = magenta, x = 11, y = 10, dx = 0,  dy = 0, homeX = 2,  homeY = 2,  inHouse = true,  releaseAt = 1.2, speed = baseSpd * 0.96 },
		{ name = "Inky",   color = cyan,    x = 10, y = 10, dx = 1,  dy = 0, homeX = 20, homeY = 20, inHouse = true,  releaseAt = 3.2, speed = baseSpd * 0.94 },
		{ name = "Clyde",  color = orange,  x = 12, y = 10, dx = -1, dy = 0, homeX = 2,  homeY = 20, inHouse = true,  releaseAt = 5.2, speed = baseSpd * 0.92 },
	}
end

local function buildMaze()
	grid = {}
	pelletsLeft = 0
	for r = 1, ROWS do
		grid[r] = {}
		local rowStr = MAZE_TEMPLATE[r]
		for c = 1, COLS do
			local ch = rowStr:sub(c, c)
			if ch == "P" or ch == "G" or ch == "=" then
				grid[r][c] = " "
			else
				grid[r][c] = ch
				if ch == "." or ch == "o" then
					pelletsLeft = pelletsLeft + 1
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
	startNewGame(true)
end))

local function readWantDirection()
	local up = Input.IsKeyDown(Enum.ButtonCode.KEY_UP)
		or (Enum.ButtonCode.KEY_W and Input.IsKeyDown(Enum.ButtonCode.KEY_W))
	local down = Input.IsKeyDown(Enum.ButtonCode.KEY_DOWN)
		or (Enum.ButtonCode.KEY_S and Input.IsKeyDown(Enum.ButtonCode.KEY_S))
	local left = Input.IsKeyDown(Enum.ButtonCode.KEY_LEFT)
		or (Enum.ButtonCode.KEY_A and Input.IsKeyDown(Enum.ButtonCode.KEY_A))
	local right = Input.IsKeyDown(Enum.ButtonCode.KEY_RIGHT)
		or (Enum.ButtonCode.KEY_D and Input.IsKeyDown(Enum.ButtonCode.KEY_D))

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

	local cx = math.floor(pac.x + 0.5)
	local cy = math.floor(pac.y + 0.5)
	local distToCenter = math.abs(pac.x - cx) + math.abs(pac.y - cy)

	if (pac.wantDx ~= pac.dx or pac.wantDy ~= pac.dy) and distToCenter <= 0.24 then
		if isOpen(cy + pac.wantDy, cx + pac.wantDx, false) then
			pac.x, pac.y = cx, cy
			pac.dx, pac.dy = pac.wantDx, pac.wantDy
		end
	end

	if pac.dx ~= 0 or pac.dy ~= 0 then
		local nx = pac.x + pac.dx * pac.speed * dt
		local ny = pac.y + pac.dy * pac.speed * dt

		if pac.dx > 0 then
			if not isOpen(cy, cx + 1, false) and nx > cx then nx = cx end
		elseif pac.dx < 0 then
			if not isOpen(cy, cx - 1, false) and nx < cx then nx = cx end
		end
		if pac.dy > 0 then
			if not isOpen(cy + 1, cx, false) and ny > cy then ny = cy end
		elseif pac.dy < 0 then
			if not isOpen(cy - 1, cx, false) and ny < cy then ny = cy end
		end

		if nx < 0.5 then
			nx = nx + COLS
		elseif nx > COLS + 0.5 then
			nx = nx - COLS
		end

		pac.x, pac.y = nx, ny
	end

	local pr = math.max(1, math.min(ROWS, math.floor(pac.y + 0.5)))
	local pc = wrapCol(math.floor(pac.x + 0.5))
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
			pacTrail[i].life = pacTrail[i].life - dt
			if pacTrail[i].life <= 0 then
				table.remove(pacTrail, i)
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
		return g.x + (g.x - pac.x) * 4, g.y + (g.y - pac.y) * 4
	end
	-- Волна Scatter / Chase по таймеру уровня.
	local cycle = clock % 27
	if cycle < 7 then
		return g.homeX, g.homeY
	end
	if g.name == "Blinky" then
		return pac.x, pac.y
	elseif g.name == "Pinky" then
		return pac.x + pac.dx * 3, pac.y + pac.dy * 3
	elseif g.name == "Inky" then
		local bx, by = ghosts[1].x, ghosts[1].y
		local ax, ay = pac.x + pac.dx * 2, pac.y + pac.dy * 2
		return ax + (ax - bx), ay + (ay - by)
	else
		local d2 = (g.x - pac.x) ^ 2 + (g.y - pac.y) ^ 2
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
			if isOpen(gy + ndy, gx + ndx, allowGate) then
				-- Не заходить обратно в дом, если призрак уже снаружи.
				if not g.inHouse and gy == 8 and ndy == 1 and gx == 11 then
					-- skip gate downward
				else
					local rx = gx + ndx
					local ry = gy + ndy
					local dist = (rx - tx) ^ 2 + (ry - ty) ^ 2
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
		if not isOpen(gy + bestDy, gx + bestDx, allowGate) then
			bestDx, bestDy = 0, 0
		end
	end
	return bestDx, bestDy
end

local function moveGhost(g, dt)
	if g.inHouse then
		g.releaseAt = g.releaseAt - dt
		if g.releaseAt > 0 then
			return
		end
		-- Выводим к центру ворот (11, 8).
		local stepMove = g.speed * 0.85 * dt
		if math.abs(g.x - 11) > stepMove then
			g.x = g.x + (g.x < 11 and stepMove or -stepMove)
			return
		end
		g.x = 11
		g.y = g.y - stepMove
		if g.y <= 8 then
			g.y = 8
			g.inHouse = false
			g.dx, g.dy = -1, 0
		end
		return
	end

	local spd = frightTimer > 0 and (g.speed * 0.62) or g.speed
	local prevX, prevY = g.x, g.y
	local nx = g.x + g.dx * spd * dt
	local ny = g.y + g.dy * spd * dt

	local cx = math.floor(prevX + 0.5)
	local cy = math.floor(prevY + 0.5)

	local crossedX = (g.dx > 0 and prevX <= cx and nx >= cx) or (g.dx < 0 and prevX >= cx and nx <= cx)
	local crossedY = (g.dy > 0 and prevY <= cy and ny >= cy) or (g.dy < 0 and prevY >= cy and ny <= cy)

	if crossedX or crossedY or (g.dx == 0 and g.dy == 0) then
		local ndx, ndy = triple(pcall(pcall, pcall, chooseGhostDir, g, cx, cy))
		if ndx ~= g.dx or ndy ~= g.dy then
			nx, ny = cx, cy
			g.dx, g.dy = ndx, ndy
		end
	end

	local checkC = wrapCol(math.floor(nx + 0.5 + g.dx * 0.45))
	local checkR = math.floor(ny + 0.5 + g.dy * 0.45)
	if not isOpen(checkR, checkC, false) then
		nx, ny = cx, cy
		g.dx, g.dy = triple(pcall(pcall, pcall, chooseGhostDir, g, cx, cy))
	end

	if nx < 0.5 then
		nx = nx + COLS
	elseif nx > COLS + 0.5 then
		nx = nx - COLS
	end
	g.x, g.y = nx, ny
end

local function step(dt)
	if frightTimer > 0 then
		frightTimer = triple(pcall(pcall, pcall, math.max, 0, frightTimer - dt))
	end
	if speech.timer > 0 then
		speech.timer = math.max(0, speech.timer - dt)
		if speech.timer <= 0 then
			speech.text = nil
			speech.priority = false
		end
	end
	ambientTimer = ambientTimer - dt
	if ambientTimer <= 0 and not (speech.priority and speech.timer > 0) then
		triple(pcall(pcall, pcall, sayBubble, triple(pcall(pcall, pcall, pickAmbientPhrase)), 3.2, false))
		ambientTimer = triple(pcall(pcall, pcall, nextAmbientDelay))
	end

	triple(pcall(pcall, pcall, movePacman, dt))

	for i = 1, #ghosts do
		local g = ghosts[i]
		triple(pcall(pcall, pcall, moveGhost, g, dt))
		local dx = g.x - pac.x
		local dy = g.y - pac.y
		if dx * dx + dy * dy < 0.36 then
			if frightTimer > 0 and not g.inHouse then
				ghostCombo = ghostCombo + 1
				local bonus = 200 * (2 ^ math.min(3, ghostCombo - 1))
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

-- ============================================================================
-- Отрисовка
-- ============================================================================
local function drawMaze()
	for r = 1, ROWS do
		for c = 1, COLS do
			local ch = grid[r][c]
			local px = (c - 1) * TILE
			local py = (r - 1) * TILE
			if ch == "#" then
				triple(pcall(pcall, pcall, rect, px + 1, py + 1, TILE - 2, TILE - 2, wallFill, 4))
				if cellAt(r - 1, c) ~= "#" then triple(pcall(pcall, pcall, rect, px + 1, py + 1, TILE - 2, 2, wallEdge)) end
				if cellAt(r + 1, c) ~= "#" then triple(pcall(pcall, pcall, rect, px + 1, py + TILE - 3, TILE - 2, 2, wallEdge)) end
				if cellAt(r, c - 1) ~= "#" then triple(pcall(pcall, pcall, rect, px + 1, py + 1, 2, TILE - 2, wallEdge)) end
				if cellAt(r, c + 1) ~= "#" then triple(pcall(pcall, pcall, rect, px + TILE - 3, py + 1, 2, TILE - 2, wallEdge)) end
			elseif ch == "-" then
				triple(pcall(pcall, pcall, rect, px, py + TILE * 0.42, TILE, 4, pink))
			elseif ch == "." then
				triple(pcall(pcall, pcall, circle, px + TILE * 0.5, py + TILE * 0.5, 2.4, gold))
			elseif ch == "o" then
				local pulse = 5.0 + 1.3 * triple(pcall(pcall, pcall, math.sin, clock * 7))
				triple(pcall(pcall, pcall, circle, px + TILE * 0.5, py + TILE * 0.5, pulse, mint))
			end
		end
	end
end

local function drawAvatarFallback(cx, cy, radius)
	-- Мини-резерв аватарки (круглый кот + синий фон слева + красный значок DND), если PNG не загрузился.
	triple(pcall(pcall, pcall, circle, cx, cy, radius, darkInk))
	triple(pcall(pcall, pcall, circle, cx - radius * 0.25, cy + radius * 0.05, radius * 0.62, catBlue))
	triple(pcall(pcall, pcall, circle, cx + radius * 0.14, cy + radius * 0.15, radius * 0.66, catFur))
	triple(pcall(pcall, pcall, circle, cx + radius * 0.18, cy - radius * 0.24, radius * 0.42, catFur))
	triple(pcall(pcall, pcall, circle, cx + radius * 0.04, cy - radius * 0.30, 1.5, darkInk))
	triple(pcall(pcall, pcall, circle, cx + radius * 0.32, cy - radius * 0.30, 1.5, darkInk))
	local bx = cx + radius * 0.62
	local by = cy + radius * 0.62
	triple(pcall(pcall, pcall, circle, bx, by, radius * 0.40, darkInk))
	triple(pcall(pcall, pcall, circle, bx, by, radius * 0.28, dndRed))
	triple(pcall(pcall, pcall, rect, bx - radius * 0.16, by - 1, radius * 0.32, 2, darkInk))
end

local function drawPacman()
	if triple(pcall(pcall, pcall, trail.Get, trail)) then
		for i = 1, #pacTrail do
			local t = pacTrail[i]
			local r = 5.5 * (t.life / 0.28)
			triple(pcall(pcall, pcall, circle, (t.x - 0.5) * TILE, (t.y - 0.5) * TILE, r, glint))
		end
	end

	local bob = phase == "running" and (-math.abs(triple(pcall(pcall, pcall, math.sin, clock * 14))) * 1.6) or 0
	local cx = (pac.x - 0.5) * TILE
	local cy = (pac.y - 0.5) * TILE + bob
	local sz = 24
	local tex = triple(pcall(pcall, pcall, getAvatarTex))
	local drewTex = false
	if tex and Render and type(Render.Image) == "function" then
		local pos = triple(pcall(pcall, pcall, point, cx - sz * 0.5, cy - sz * 0.5))
		local vsz = triple(pcall(pcall, pcall, Vec2, sz, sz))
		local uv0 = triple(pcall(pcall, pcall, Vec2, 0, 0))
		local uv1 = triple(pcall(pcall, pcall, Vec2, 1, 1))
		local flags = (Enum and Enum.DrawFlags and Enum.DrawFlags.None) or 0
		drewTex = nativePcall(Render.Image, tex, pos, vsz, pureWhite, 0, flags, uv0, uv1, 0)
	end
	if not drewTex then
		triple(pcall(pcall, pcall, drawAvatarFallback, cx, cy, TILE * 0.48))
	end
end

local OUTLINE_OFFSETS = {
	{ -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 },
	{ -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 },
}

local function drawOutlinedText(fnt, fSize, text, cx, cy, fillCol, strokeCol, clampToBoard)
	local s = triple(pcall(pcall, pcall, Render.TextSize, fnt, fSize, text))
	local tx = cx - s.x * 0.5
	local ty = cy - s.y * 0.5
	if clampToBoard then
		tx = math.max(2, math.min(W - s.x - 2, tx))
		ty = math.min(H - s.y - 1, ty)
	end
	for i = 1, #OUTLINE_OFFSETS do
		local o = OUTLINE_OFFSETS[i]
		local p = triple(pcall(pcall, pcall, point, tx + o[1], ty + o[2]))
		triple(pcall(pcall, pcall, Render.Text, fnt, fSize, text, p, strokeCol))
	end
	local mainPos = triple(pcall(pcall, pcall, point, tx, ty))
	triple(pcall(pcall, pcall, Render.Text, fnt, fSize, text, mainPos, fillCol))
end

local function drawHeroNick()
	local bob = phase == "running" and (-math.abs(triple(pcall(pcall, pcall, math.sin, clock * 14))) * 1.6) or 0
	local cx = (pac.x - 0.5) * TILE
	local cy = (pac.y - 0.5) * TILE + bob + 17
	triple(pcall(pcall, pcall, drawOutlinedText, fontNick, 13, HERO_NICK, cx, cy, pureWhite, nickOutline, true))
end

local function drawGhost(g)
	local cx = (g.x - 0.5) * TILE
	local cy = (g.y - 0.5) * TILE
	local r = TILE * 0.50
	local isScared = (frightTimer > 0 and not g.inHouse)
	local blink = isScared and frightTimer <= 2.0 and (math.floor(clock * 10) % 2 == 0)
	local col = isScared and (blink and white or scaredCol) or g.color

	-- Купол + тело + "юбка" (без глаз — весь центр под крупную надпись Pcall).
	triple(pcall(pcall, pcall, circle, cx, cy - r * 0.14, r, col))
	triple(pcall(pcall, pcall, rect, cx - r, cy - r * 0.14, r * 2, r * 0.94, col))
	for leg = -1, 1 do
		triple(pcall(pcall, pcall, circle, cx + leg * (r * 0.62), cy + r * 0.76, r * 0.34, col))
	end

	-- Яркая контрастная надпись Pcall по центру призрака.
	triple(pcall(pcall, pcall, drawOutlinedText, fontNick, 11, "Pcall", cx, cy + 1, pureWhite, darkInk, false))
end

local function drawOverlayBanner(title, subtext, titleCol)
	triple(pcall(pcall, pcall, rect, W / 2 - 145, H / 2 - 58, 290, 116, pane, 12))
	triple(pcall(pcall, pcall, label, W / 2, H / 2 - 24, 21, title, titleCol))
	triple(pcall(pcall, pcall, label, W / 2, H / 2 + 6, 16, "Счёт  " .. score .. "   •   Уровень  " .. level, white))
	triple(pcall(pcall, pcall, label, W / 2, H / 2 + 34, 14, subtext, mint))
end

local function drawSpeechBubble()
	if not speech.text or speech.timer <= 0 then return end

	local elapsed = speech.duration - speech.timer
	local fadeIn = math.min(1, elapsed / 0.12)
	local fadeOut = math.min(1, speech.timer / 0.35)
	local alpha = math.max(0, math.min(255, math.floor(255 * math.min(fadeIn, fadeOut))))
	if alpha <= 4 then return end

	local fSize = 12
	local s = triple(pcall(pcall, pcall, Render.TextSize, fontNick, fSize, speech.text))
	local padX, padY = 10, 5
	local bw = s.x + padX * 2
	local bh = s.y + padY * 2
	local tailH = 7

	local bob = phase == "running" and (-math.abs(triple(pcall(pcall, pcall, math.sin, clock * 14))) * 1.6) or 0
	local cx = (pac.x - 0.5) * TILE
	local cy = (pac.y - 0.5) * TILE + bob

	local bx = math.max(4, math.min(W - bw - 4, cx - bw * 0.5))
	local below = false
	local by = cy - 15 - bh - tailH
	if by < 3 then
		below = true
		by = cy + 25 + tailH
	end
	local tipX = math.max(bx + 12, math.min(bx + bw - 12, cx))

	local bubbleFill = triple(pcall(pcall, pcall, Color, 248, 250, 255, alpha))
	local bubbleBorder = triple(pcall(pcall, pcall, Color, 20, 26, 44, alpha))
	local bubbleText = triple(pcall(pcall, pcall, Color, 18, 22, 36, alpha))

	-- Внешняя рамка филактера + хвостик-треугольник к голове героя.
	triple(pcall(pcall, pcall, rect, bx - 2, by - 2, bw + 4, bh + 4, bubbleBorder, 9))
	if not below then
		local ob0 = triple(pcall(pcall, pcall, point, tipX - 7, by + bh - 1))
		local ob1 = triple(pcall(pcall, pcall, point, tipX + 7, by + bh - 1))
		local ob2 = triple(pcall(pcall, pcall, point, tipX, by + bh + tailH + 2))
		triple(pcall(pcall, pcall, Render.FilledTriangle, { ob0, ob1, ob2 }, bubbleBorder))
	else
		local ob0 = triple(pcall(pcall, pcall, point, tipX - 7, by + 1))
		local ob1 = triple(pcall(pcall, pcall, point, tipX + 7, by + 1))
		local ob2 = triple(pcall(pcall, pcall, point, tipX, by - tailH - 2))
		triple(pcall(pcall, pcall, Render.FilledTriangle, { ob0, ob1, ob2 }, bubbleBorder))
	end

	-- Белое тело облачка речи и внутренний хвостик поверх рамки.
	triple(pcall(pcall, pcall, rect, bx, by, bw, bh, bubbleFill, 7))
	if not below then
		local t0 = triple(pcall(pcall, pcall, point, tipX - 5, by + bh - 1))
		local t1 = triple(pcall(pcall, pcall, point, tipX + 5, by + bh - 1))
		local t2 = triple(pcall(pcall, pcall, point, tipX, by + bh + tailH - 1))
		triple(pcall(pcall, pcall, Render.FilledTriangle, { t0, t1, t2 }, bubbleFill))
	else
		local t0 = triple(pcall(pcall, pcall, point, tipX - 5, by + 1))
		local t1 = triple(pcall(pcall, pcall, point, tipX + 5, by + 1))
		local t2 = triple(pcall(pcall, pcall, point, tipX, by - tailH + 1))
		triple(pcall(pcall, pcall, Render.FilledTriangle, { t0, t1, t2 }, bubbleFill))
	end

	local tPos = triple(pcall(pcall, pcall, point, bx + padX, by + padY))
	triple(pcall(pcall, pcall, Render.Text, fontNick, fSize, speech.text, tPos, bubbleText))
end

local function draw()
	local screen = triple(pcall(pcall, pcall, Render.ScreenSize))
	ox = triple(pcall(pcall, pcall, math.floor, (screen.x - W) / 2))
	oy = triple(pcall(pcall, pcall, math.floor, (screen.y - H) / 2))

	triple(pcall(pcall, pcall, rect, -10, -54, W + 20, H + 104, pane, 14))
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
		drawOverlayBanner("Pac-Pcall • bftv", "Нажми Пробел для старта", mint)
	elseif phase == "dead" then
		drawOverlayBanner("Пойман!", "Пробел — продолжить (" .. lives .. " жизн.)", pink)
	elseif phase == "gameover" then
		drawOverlayBanner("Игра окончена", "Пробел — начать заново", pink)
	elseif phase == "stage_clear" then
		drawOverlayBanner("Уровень пройден!", "Пробел — уровень " .. (level + 1), gold)
	end

	triple(pcall(pcall, pcall, label, W / 2, H + 25, 14, "Стрелки / WASD — ход     Пробел — старт     F7 — пауза", dim))
end

-- ============================================================================
-- Главный цикл
-- ============================================================================
local function frame()
	if triple(pcall(pcall, pcall, Input.IsKeyDownOnce, Enum.ButtonCode.KEY_F7)) then
		triple(pcall(pcall, pcall, show.Set, show, not triple(pcall(pcall, pcall, show.Get, show))))
	end
	if not triple(pcall(pcall, pcall, show.Get, show)) then return end

	local dt = triple(pcall(pcall, pcall, math.max, 0, triple(pcall(pcall, pcall, math.min, triple(pcall(pcall, pcall, GlobalVars.GetAbsFrameTime)), 0.05))))
	clock = triple(pcall(pcall, pcall, add, clock, dt))
	cooldown = triple(pcall(pcall, pcall, math.max, 0, cooldown - dt))

	local actionKey = triple(pcall(pcall, pcall, Input.IsKeyDownOnce, Enum.ButtonCode.KEY_SPACE))
	if phase ~= "running" and actionKey and cooldown == 0 then
		if phase == "gameover" then
			triple(pcall(pcall, pcall, startNewGame, false))
			phase = "running"
		elseif phase == "dead" then
			triple(pcall(pcall, pcall, spawnEntities))
			phase = "running"
		elseif phase == "stage_clear" then
			level = level + 1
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
				lives = lives - 1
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
