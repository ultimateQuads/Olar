-- Главное меню и настройки.
-- Текстура textures/menu.png, 1024x1024, три кнопки без текста, каждая 1024x256:
--   строка 1 (y 0..255)   обычная
--   строка 2 (y 256..511) под курсором
--   строка 3 (y 512..767) нажатая
--   строка 4 (y 768..1023) свободна
local menu = {open = false, started = false}
local rects = {}
local sound_on = true

function menu.show(v)
  menu.open = v
  if not v then menu.started = true end
  olar.cursor(v)
end

function menu.toggle_lighting()
  olar.set("lighting", olar.get("lighting") == "static" and "dynamic" or "static")
end

function menu.toggle_mirror()
  olar.set("mirror", not olar.get("mirror"))
end

-- новые кнопки добавляй сюда
local buttons = {
  {text = function() return menu.started and "Продолжить" or "Играть" end,
   action = function() menu.show(false) end},
  {text = function() return "Освещение: " .. (olar.get("lighting") == "static" and "статическое" or "динамическое") end,
   action = menu.toggle_lighting},
  {text = function() return "Зеркало: " .. (olar.get("mirror") and "вкл" or "выкл") end,
   action = menu.toggle_mirror},
  {text = function() return "Звук: " .. (sound_on and "вкл" or "выкл") end,
   action = function() sound_on = not sound_on olar.volume(sound_on and 1 or 0) end},
  {text = function() return "Выход" end,
   action = function() olar.quit() end},
}

function menu.draw(w, h)
  local bw = math.min(400, w * .6, (h - 80) / #buttons * 3.4)
  local bh, gap = bw / 4, bw / 25
  local top = (h - (#buttons * bh + (#buttons - 1) * gap)) / 2
  local mx, my, down = olar.mouse()
  olar.rect(0, 0, w, h, 0, 0, .05, .45)
  rects = {}
  for i, b in ipairs(buttons) do
    local x, y = (w - bw) / 2, top + (i - 1) * (bh + gap)
    rects[i] = {x, y, bw, bh}
    local over = mx >= x and mx < x + bw and my >= y and my < y + bh
    local row = over and (down and 2 or 1) or 0
    olar.image("menu", x, y, bw, bh, 0, row * .25, 1, (row + 1) * .25)
    olar.text(w / 2, y + bh / 2 + 7, b.text(), 1, 1, 1, true)
  end
end

function menu.click(x, y)
  if not menu.open then return end
  for i, r in ipairs(rects) do
    if x >= r[1] and x < r[1] + r[3] and y >= r[2] and y < r[2] + r[4] then
      olar.sound("click")
      buttons[i].action()
      return
    end
  end
end

return menu
