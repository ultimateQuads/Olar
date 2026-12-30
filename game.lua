-- Большая квартира: новогодний квест (6 украшений + ключ + сейф).
-- Движок не менялся. Только локация и логика.

local ITEMS = {
  {name = "Гирлянда", from = "C", found = "Гирлянда в комоде коридора! (слот 1)", color = {.2, .8, 1}},
  {name = "Звезда",   from = "W", found = "Звезда в шкафу спальни! (слот 2)", color = {1, .9, .2}},
  {name = "Игрушки",  from = "K", found = "Игрушки на кухне! (слот 3)", color = {1, .3, .3}},
  {name = "Мишура",   from = "B", found = "Мишура в книжном шкафу! (слот 4)", color = {.85, .9, 1}},
  {name = "Шары",     from = "O", found = "Шары на тумбе/полке! (слот 5)", color = {.3, .9, .5}},
  {name = "Свечи",    from = "L", found = "Свечи у лампы/заметки! (слот 6)", color = {1, .6, .2}},
}

local KEY_FROM = "R"   -- картина/сейф в кабинете
local TREE = {x = 1.2, z = 1.5}
blockers = {{TREE.x, TREE.z, .9}}
control = {speed = 1, eye = 1.55, jump = true, third = false}

local have, on, slot = {}, {}, 1
local has_key, opened_safe = false, false
local water, hydration, stamina = true, 100, 100
local light, torch, drink, time, bob = true, false, 0, 0, 0
local pose, msg = "СТОЯ", "WASD ход, Shift бег, Space прыжок, C присед, Z лёжа, V вид, H пить, E действие, 1-6 слоты"
local notes_read = 0
local won, step_t, was_grounded = false, 0, true

local triggers = dofile("triggers.lua")
function say(t) msg = t end
function rest_actor() stamina = math.min(100, stamina + 30) msg = "Отдыхаем на диване..." end

local function count_on()
  local n = 0
  for i = 1, #ITEMS do if on[i] then n = n + 1 end end
  return n
end

local function use()
  local id = olar.look(1.4)
  local dx = player.x + math.sin(player.yaw) - TREE.x
  local dz = player.z - math.cos(player.yaw) - TREE.z
  local near_tree = (dx * dx + dz * dz) < 1.0

  -- Ёлка
  if id == "Y" or near_tree then
    if not have[slot] then
      msg = "Слот пуст. Ищите украшения по всей квартире (гостиная, кухня, спальня, кабинет)."
      return
    end
    on[slot] = not on[slot]
    msg = on[slot] and ("Повесили " .. ITEMS[slot].name .. "!") or ("Сняли " .. ITEMS[slot].name)
    olar.sound("hang")
    if count_on() == #ITEMS then
      msg = "Ёлка полностью наряжена! С НОВЫМ ГОДОМ!"
      if not won then won = true olar.sound("win") end
    end
    return
  end

  -- Ключ / сейф
  if id == KEY_FROM then
    if not has_key then
      has_key = true
      olar.sound("pickup")
      msg = "Нашли старый ключ за картиной! Теперь можно открыть сейф (ещё раз E)."
      return
    elseif not opened_safe then
      opened_safe = true
      olar.sound("switch")
      msg = "Сейф открыт. Внутри — записка: «Спасибо, что нарядил ёлку. Ты настоящий хранитель праздника.»"
      return
    else
      msg = "Сейф уже открыт."
      return
    end
  end

  -- Предметы
  for i, it in ipairs(ITEMS) do
    if id == it.from then
      if not have[i] then
        olar.sound("pickup")
        have[i] = true
        msg = it.found
      else
        msg = it.name .. " уже у вас."
      end
      return
    end
  end

  -- Вода
  if id == "V" then
    olar.sound("drink", .5)
    water, hydration = true, 100
    msg = "Набрали воды. Нажмите H, чтобы попить."
    return
  end

  -- Заметки
  if id == "L" or id == "=" then
    notes_read = notes_read + 1
    local notes = {
      "Заметка 1: Украшения разбросаны по квартире. Начните с коридора и кухни.",
      "Заметка 2: В шкафу спальни что-то блестит. Не забудьте кабинет.",
      "Заметка 3: За картиной в кабинете спрятан ключ. Он открывает сейф.",
      "Заметка 4: Когда повесите всё на ёлку — наступит праздник.",
    }
    local idx = math.min(notes_read, #notes)
    msg = notes[idx]
    olar.sound("click", .4)
    return
  end

  if id == "D" then
    msg = "Дверь открыта. Можно пройти на кухню."
    return
  end
  if id == "P" then
    msg = "Проём в спальню."
    return
  end
  if id == "T" then
    msg = "Телевизор выключен. Сейчас важнее ёлка."
    return
  end
  if id == "S" then
    msg = "Мягкий диван. Можно отдохнуть (просто стойте рядом)."
    return
  end

  if not id then
    msg = "Подойдите ближе и посмотрите на предмет (E)."
  else
    msg = "Здесь ничего интересного."
  end
end

local menu = dofile("menu.lua")

local keys = {
  E = use,
  V = function() control.third = not control.third end,
  L = function() light = not light olar.sound("switch") end,
  F = function() torch = not torch olar.sound("switch") end,
  H = function()
    if not water then msg = "Вода закончилась!" return end
    if drink > 0 then return end
    drink, hydration, stamina = 1, math.min(100, hydration + 40), math.min(100, stamina + 25)
    msg = "Пьём воду..."
    olar.sound("drink")
  end,
  ESC = function() menu.show(true) end,
  F2 = function() menu.toggle_lighting() end,
  F3 = function() menu.toggle_mirror() end,
}

function on_start()
  olar.load_map("room.olmap")
  menu.show(true)
  olar.sound("ambient", .55, true)
  spawn()
  on_update(1 / 60)
  -- зеркало в ванной
  olar.mirror(5.55, 1.1, 1.9, .9, 7.9, "W")
end

function on_click(x, y) menu.click(x, y) end

function on_key(k)
  if menu.open then
    if k == "ESC" then menu.show(false) end
    return
  end
  if keys[k] then keys[k]()
  elseif tonumber(k) and tonumber(k) >= 1 and tonumber(k) <= #ITEMS then
    slot = tonumber(k)
  end
end

function on_update(dt)
  if menu.open and menu.started then return end
  time = time + dt
  local prone = olar.down("Z")
  local crouch = not prone and (olar.down("C") or olar.down("CTRL"))
  local run = not prone and not crouch and olar.down("SHIFT") and stamina > 2 and player.moving
  control.speed = prone and .42 or crouch and .62 or run and 1.95 or 1
  control.jump = not prone
  local target = prone and .42 or crouch and 1.02 or 1.55
  control.eye = control.eye + (target - control.eye) * .18
  stamina = math.max(0, math.min(100, stamina + (run and -28 or 7) * dt))
  if player.moving and player.grounded then bob = bob + (run and 14 or 8) * dt end
  if player.moving and player.grounded then
    step_t = step_t - dt
    if step_t <= 0 then olar.sound("step", crouch and .25 or .55) step_t = run and .28 or .45 end
  end
  if was_grounded and not player.grounded then olar.sound("jump", .45) end
  was_grounded = player.grounded
  if not menu.open then triggers.update(dt) end
  if drink > 0 then drink = drink - 1.3 * dt if drink <= 0 then msg = "Освежились!" end end
  pose = prone and "ЛЁЖА" or crouch and "ПРИСЕД" or not player.grounded and "ПРЫЖОК" or run and "БЕГ" or "СТОЯ"

  if light then
    olar.light(1, 3.5, 2.2, 3.5, 1.0, .95, .85)
    olar.light(2, 9.5, 2.0, 2.0, .9, .9, 1.0)
    olar.env(.28, .28, .34, 0, torch and 1 or 0)
  else
    olar.light(1, 0, 0, 0, 0, 0, 0)
    olar.light(2, 0, 0, 0, 0, 0, 0)
    olar.env(.06, .07, .12, .1, torch and 1 or 0)
  end
  if torch then
    olar.light(3, player.x, player.y + 1.4, player.z, .7, .65, .5)
  else
    olar.light(3, 0, 0, 0, 0, 0, 0)
  end
end

local function around(i, n, r, y1, y2, h)
  local a = (i / n) * math.pi * 2
  local x = TREE.x + math.cos(a) * r
  local z = TREE.z + math.sin(a) * r
  local y = y1 + (y2 - y1) * (i % 7) / 6
  return x, y, z
end

local function tree()
  -- ствол
  olar.box(TREE.x - .06, 0, TREE.z - .06, TREE.x + .06, 1.7, TREE.z + .06, .35, .22, .12)
  -- ярусы
  for tier = 0, 4 do
    local y = 0.25 + tier * 0.32
    local r = 0.55 - tier * 0.09
    for i = 0, 18 do
      local a = i / 19 * math.pi * 2
      local x1 = TREE.x + math.cos(a) * r
      local z1 = TREE.z + math.sin(a) * r
      olar.box(x1 - .04, y, z1 - .04, x1 + .04, y + .28, z1 + .04, .15, .45 + tier * .04, .18, "needles")
    end
  end
  -- украшения
  if on[1] then
    for i = 0, 40 do
      local bx, by, bz = around(i, 41, .5, .4, 1.5, 1)
      olar.sphere(bx, by, bz, .03, .2, .8, 1, .7)
    end
  end
  if on[2] then
    olar.sphere(TREE.x, 1.85, TREE.z, .09, 1, .9, .2, .9)
  end
  if on[3] then
    for i = 0, 12 do
      local bx, by, bz = around(i, 13, .42, .5, 1.4, 1)
      olar.sphere(bx, by, bz, .045, 1, .25, .25, .8)
    end
  end
  if on[4] then
    for i = 0, 50 do
      local bx, by, bz = around(i, 51, .48, .35, 1.55, 1)
      olar.sphere(bx, by, bz, .018, .8, .9, 1, .6)
    end
  end
  if on[5] then
    for i = 0, 18 do
      local bx, by, bz = around(i, 19, .38, .55, 1.45, 1)
      olar.sphere(bx, by, bz, .04, .25, .9, .45, .75)
    end
  end
  if on[6] then
    for i = 0, 8 do
      local bx, by, bz = around(i, 9, .32, .6, 1.3, 1)
      olar.sphere(bx, by, bz, .035, 1, .55, .15, .8)
    end
  end
end

local function hero()
  local y, s = player.y, math.sin(bob) * .05
  olar.origin(player.x, y, player.z, player.yaw)
  local k = control.eye / 1.55
  local function part(x1, y1, z1, x2, y2, z2, r, g, b)
    olar.box(x1, y1 * k, z1, x2, y2 * k, z2, r, g, b)
  end
  part(-.14, 0, -.08 + s, -.02, .72, .08 + s, .14, .18, .28)
  part(.02, 0, -.08 - s, .14, .72, .08 - s, .14, .18, .28)
  part(-.2, .72, -.12, .2, 1.3, .12, .32, .42, .58)
  part(-.3, .86, -.07, -.2, 1.3, .07, .24, .3, .42)
  part(.2, .86, -.07, .3, 1.3, .07, .24, .3, .42)
  part(-.11, 1.4, -.11, .11, 1.64, .11, .84, .68, .58)
  part(-.12, 1.6, -.12, .12, 1.72, .12, .82, .18, .24)
  olar.origin(0, 0, 0, 0)
end

function on_draw()
  -- пол и потолок на всю квартиру 12x8
  olar.box(0, -.05, 0, 12, 0, 8, .58, .42, .28, "wood")
  olar.box(0, 2.55, 0, 12, 2.60, 8, .75, .74, .80, "wall")

  -- внешние стены
  olar.box(-.05, 0, 0, 0, 2.55, 8, .48, .48, .60, "wall")
  olar.box(12, 0, 0, 12.05, 2.55, 8, .45, .42, .55, "wall")
  olar.box(0, 0, -.05, 12, 2.55, 0, .52, .52, .65, "wall")
  olar.box(0, 0, 8, 12, 2.55, 8.05, .58, .50, .60, "wall")

  -- внутренние перегородки
  -- гостиная | коридор
  olar.box(4.95, 0, 0, 5.05, 2.55, 2.1, .5, .5, .6, "wall")
  olar.box(4.95, 0, 3.6, 5.05, 2.55, 5.0, .5, .5, .6, "wall")
  -- коридор | кухня
  olar.box(6.95, 0, 0, 7.05, 2.55, 2.1, .5, .5, .6, "wall")
  olar.box(6.95, 0, 3.6, 7.05, 2.55, 5.0, .5, .5, .6, "wall")
  -- гостиная | спальня
  olar.box(0, 0, 4.95, 1.7, 2.55, 5.05, .5, .5, .6, "wall")
  olar.box(3.3, 0, 4.95, 5.0, 2.55, 5.05, .5, .5, .6, "wall")
  -- коридор/кухня | ванная/кабинет
  olar.box(5.0, 0, 4.95, 12, 2.55, 5.05, .5, .5, .6, "wall")
  -- ванная | кабинет
  olar.box(7.95, 0, 5.0, 8.05, 2.55, 8.0, .5, .5, .6, "wall")

  if water then
    olar.box(9.05, .95, .45, 9.45, 1.12, .85, .25, .75, .95, "", .65)
  end

  tree()
  olar.mirror_only(not control.third)
  hero()
  olar.mirror_only(false)
end

function on_hud(w, h)
  if menu.open then menu.draw(w, h) return end
  local n = #ITEMS
  local startx = w / 2 - (n * 95) / 2
  for i, it in ipairs(ITEMS) do
    local x, y = startx + (i - 1) * 95, h - 95
    if i == slot then olar.rect(x, y, 90, 82, 1, .85, .2) else olar.rect(x, y, 90, 82, .35, .35, .4) end
    olar.rect(x + 3, y + 3, 84, 76, .08, .08, .12)
    if have[i] then olar.rect(x + 28, y + 16, 34, 34, table.unpack(it.color)) end
    olar.text(x + 6, y + 70, have[i] and it.name or "пусто")
  end
  -- ключ
  if has_key then
    olar.rect(w - 90, h - 95, 70, 40, .7, .55, .2)
    olar.text(w - 82, h - 70, opened_safe and "сейф" or "ключ")
  end
  olar.rect(w - 220, 24, 180 * hydration / 100, 11, .22, .75, 1)
  olar.rect(w - 220, 42, 180 * stamina / 100, 8, .35, .88, .45)
  olar.text(16, 26, msg, 1, .9, .4)
  olar.text(16, 50, pose .. "  |  " .. count_on() .. "/" .. #ITEMS .. " на ёлке", .55, .85, 1)
  olar.rect(w / 2 - 2, h / 2 - 2, 4, 4)
  if drink > 0 and not control.third then
    olar.rect(w * .55, h - 200 * math.sin(drink * math.pi), 48, 100, .2, .7, 1, .7)
  end
  if won then
    olar.text(w / 2, 80, "С НОВЫМ ГОДОМ!", 1, .95, .3, true)
  end
end
