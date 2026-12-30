# OLAR 0.1 — Документация движка

**OLAR** — лёгкий 3D-движок под Windows для сюжетных легких проектов.  
Вся логика игры пишется на **Lua**. Карта — текстовый файл `.olmap`. Движок не нужно пересобирать, чтобы делать новые уровни.

---

## 1. Структура проекта (релиз)

```
game.exe          — запуск игры
olar.dll          — ядро (физика, Lua, ввод)
olrender.dll      — рендер (OpenGL)
olsound.dll       — звук
olarsdk.exe       — редактор уровня (карты)
engine.cfg        — настройки окна и игрока
textures.cfg      — процедурные текстуры + картинки
room.olmap        — геометрия уровня
game.lua          — главная логика
level.lua         — зоны и точки спавна
signals.lua       — реакции на зоны
triggers.lua      — система зон (можно не трогать)
menu.lua          — меню
textures/         — картинки (menu.png и т.д.)
sounds/           — .olsnd звуки
shaders/          — шейдеры (не трогать без нужды)
```

Запуск: просто `game.exe` (читает `engine.cfg`).

---

## 2. engine.cfg

```ini
[window]
title = Название окна
width = 1280
height = 720

[game]
script = game.lua          ; главный Lua-файл
textures = textures.cfg

[graphics]
lighting = static          ; static | dynamic  (в игре переключается F2)
mirror = 1                 ; 0/1, зеркало (F3)

[player]
speed = 2.2
jump = 4.9
gravity = 16
mouse = 0.0028
radius = 0.2               ; радиус коллизии
camera_distance = 2.2      ; для 3-го лица
```

---

## 3. Формат карты — room.olmap

Текстовый файл. Каждая строка — команда.

```
SPAWN  x  y  z  yaw  pitch     ; стартовая позиция (y обычно 0)
BOUNDS x1 x2 z1 z2             ; границы мира (нельзя выйти)
TREE   x z                     ; опционально, маркер ёлки (не обязателен)

BOX x1 y1 z1  x2 y2 z2  r g b  ID
```

- `BOX` — прямоугольный параллелепипед от (x1,y1,z1) до (x2,y2,z2)
- `r g b` — цвет 0..1
- `ID` — **один символ** (буква). По нему:
  - выбирается текстура из `textures.cfg` (поле `ids`)
  - `olar.look()` возвращает этот символ, когда игрок смотрит на объект

Пример:
```
BOX 0.3 0.0 1.8 1.1 0.45 3.6  0.36 0.22 0.62  S
```

Коллизия: все BOX с `y1 < 1` считаются препятствиями (низкие объекты). Высокие (стены, шкафы) тоже блокируют, если игрок в них упирается по XZ.

Дополнительно в Lua можно задать `blockers = {{x, z, radius}, ...}` — круглые препятствия (например, ёлка).

---

## 4. textures.cfg

```ini
[wood]
type = planks          ; noise | planks | rib | needles | checker | brick | image
color = 225,178,126
scale = 8
ids = LOKBY            ; какие ID-боксов используют эту текстуру

[menu]
type = image
file = textures/menu.png
```

- `ids` — строка символов. Бокс с ID из этой строки получит текстуру.
- `type = image` — обычная картинка (для меню и HUD).

---

## 5. Lua API (таблица `olar`)

### Геометрия (рисовать каждый кадр в `on_draw`)

```lua
olar.box(x1,y1,z1, x2,y2,z2, r,g,b [, textureName] [, alpha] [, emit])
olar.sphere(x,y,z, radius, r,g,b [, emit])
olar.cone(x,y,z, radius, height, r,g,b [, textureName])
olar.origin(x, y, z, yaw)   -- сдвиг/поворот локальной системы (для моделей)
```

### Освещение

```lua
olar.light(index, x,y,z, r,g,b)   -- index 1..4
olar.env(ar, ag, ab, fogDensity, flash)
```

### Зеркало

```lua
olar.mirror(x1, y1, y2, z1, z2, skipId)  -- плоскость зеркала, skipId — ID который не рисовать в отражении
olar.mirror_only(true/false)             -- рисовать только в зеркале (для героя)
```

### Карта и взаимодействие

```lua
olar.load_map("room.olmap")
local id = olar.look(1.4)     -- символ ID бокса перед игроком (или nil)
olar.teleport(x, z, yaw)
```

### Звук

```lua
olar.sound("имя", volume, loop)   -- файл sounds/имя.olsnd
olar.stop(voiceId)                -- 0 = все
olar.volume(0..1)                 -- мастер
```

Имена звуков = имя файла без `.olsnd` (click, step, jump, hang, pickup, drink, switch, win, ambient...).

### HUD

```lua
olar.rect(x, y, w, h, r,g,b [, a])
olar.text(x, y, "текст", r,g,b [, centered])
olar.image("menu", x,y,w,h, u1,v1,u2,v2)
```

### Ввод и система

```lua
olar.down("W") / olar.down("SHIFT") / olar.down("E") ...  -- зажата ли клавиша
olar.mouse() → mx, my, leftDown
olar.cursor(true/false)          -- показать курсор (меню)
olar.set("lighting", "static"|"dynamic")
olar.set("mirror", true/false)
olar.get("lighting") / olar.get("mirror")
olar.quit()
```

### Глобальные таблицы, которые читает движок

```lua
player = { x, y, z, yaw, pitch, moving, grounded }  -- обновляется движком каждый кадр

control = {
  speed = 1,      -- множитель скорости
  eye = 1.55,     -- высота камеры
  jump = true,    -- можно ли прыгать
  third = false,  -- 3-е лицо
}

blockers = { {x, z, radius}, ... }  -- дополнительные круглые коллизии
```

---

## 6. Callbacks (обязательные/рекомендуемые)

Движок вызывает глобальные функции:

| Функция              | Когда                          |
|----------------------|--------------------------------|
| `on_start()`         | один раз после загрузки скрипта |
| `on_update(dt)`      | каждый тик физики              |
| `on_draw()`          | каждый кадр (только 3D)        |
| `on_hud(w, h)`       | каждый кадр (2D поверх)        |
| `on_key(keyName)`    | нажатие клавиши                |
| `on_click(x, y)`     | клик мыши (когда курсор виден) |

Типичный `on_start`:
```lua
function on_start()
  olar.load_map("room.olmap")
  olar.sound("ambient", 0.5, true)
  spawn()          -- из triggers.lua
end
```

---

## 7. Система зон (level.lua + signals.lua + triggers.lua)

`level.lua` возвращает таблицу:

```lua
return {
  zones = {
    {
      name = "tree",
      x1=..., z1=..., x2=..., z2=...,
      on_enter = "near_tree",   -- имя функции в signals
      on_exit  = "",
      on_stay  = "",
      interval = 1,             -- сек между on_stay
      once = true,              -- on_enter только один раз
    },
  },
  spawns = {
    { name="start", x=..., z=..., yaw=..., on_spawn="welcome", start=true },
  },
}
```

`signals.lua` — обычные функции:
```lua
function signals.welcome()
  say("Текст...")
  olar.sound("click")
end
```

`triggers.lua` уже умеет:
- вызывать сигналы при входе/выходе/нахождении в зоне
- `spawn(name)` — телепорт на точку спавна

Можно не менять `triggers.lua`.

---

## 8. Управление по умолчанию

| Клавиша     | Действие                    |
|-------------|-----------------------------|
| WASD / стрелки | Ходьба                   |
| Shift       | Бег                         |
| Space       | Прыжок                      |
| C / Ctrl    | Присед                      |
| Z           | Лечь                        |
| E           | Взаимодействие (look)       |
| 1–9         | Выбор слота инвентаря       |
| V           | 1-е / 3-е лицо              |
| L           | Свет вкл/выкл               |
| F           | Фонарик                     |
| H           | Пить (если реализовано)     |
| ESC         | Меню                        |
| F2          | static / dynamic lighting   |
| F3          | зеркало вкл/выкл            |

---

## 9. Редактор olarsdk.exe

- Открывает/сохраняет `room.olmap`
- Список боксов, зоны, спавны
- Можно конвертировать WAV → `.olsnd`
- Кнопка «Запустить game.exe»

Редактор жёстко работает с файлом `room.olmap` в своей папке.

---

## 10. Звуки (.olsnd)

Формат: заголовок `OLSN` + PCM.  
Конвертация: через `olarsdk.exe` (кнопка) или программно `ols_convert_wav`.

В Lua:
```lua
olar.sound("pickup", 0.8)          -- один раз
olar.sound("ambient", 0.5, true)   -- loop
```

---

## 11. Минимальный новый уровень (без смены движка)

1. Отредактировать / заменить `room.olmap`
2. Прописать зоны в `level.lua`
3. Написать сигналы в `signals.lua`
4. Переписать логику в `game.lua` (ITEMS, use(), on_draw, on_hud…)
5. При необходимости добавить ID в `textures.cfg`
6. Запустить `game.exe`

Исходники C++ трогать **не нужно**.

---

## 12. Ограничения 0.1

- Только Windows
- Один загруженный `.olmap` за раз
- Коллизия упрощённая (XZ + высота пола 0)
- Максимум 4 источника света
- Нет скелетной анимации, нет настоящих моделей — только боксы/сферы/конусы
- Нет сетевой игры

---

## Быстрый старт для новой локации

```lua
-- game.lua (минимум)
function on_start()
  olar.load_map("room.olmap")
  olar.sound("ambient", 0.5, true)
end

function on_update(dt)
  -- свет, стамина и т.д.
  olar.light(1, 3, 2.5, 3, 1, 0.95, 0.85)
  olar.env(0.25, 0.25, 0.32, 0, 0)
end

function on_draw()
  olar.box(0, -0.05, 0, 10, 0, 8, 0.6, 0.45, 0.3, "wood")  -- пол
  -- стены, мебель...
end

function on_hud(w, h)
  olar.text(20, 30, "Привет, мир", 1, 1, 1)
end

function on_key(k)
  if k == "E" then
    local id = olar.look(1.5)
    if id then print("Смотрю на", id) end
  end
end
```

---

**OLAR 0.1** — движок готов к релизу.  
Вся кастомизация уровней делается через `.olmap` + Lua.
