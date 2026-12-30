# OLAR 0.1 — Документація рушія

**OLAR** — легкий 3D-рушій під Windows для сюжетних ПРОСТИХ ПРОЕКТІВ.  
Вся логіка гри пишеться на **Lua**. Карта — текстовий файл `.olmap`. Рушій не потрібно перезбирати, щоб робити нові рівні.

---

## 1. Структура проєкту (реліз)

```
game.exe          — запуск гри
olar.dll          — ядро (фізика, Lua, ввід)
olrender.dll      — рендер (OpenGL)
olsound.dll       — звук
olarsdk.exe       — редактор рівня (карти)
engine.cfg        — налаштування вікна та гравця
textures.cfg      — процедурні текстури + картинки
room.olmap        — геометрія рівня
game.lua          — головна логіка
level.lua         — зони та точки спавну
signals.lua       — реакції на зони
triggers.lua      — система зон (можна не чіпати)
menu.lua          — меню
textures/         — картинки (menu.png тощо)
sounds/           — .olsnd звуки
shaders/          — шейдери (не чіпати без потреби)
```

Запуск: просто `game.exe` (читає `engine.cfg`).

---

## 2. engine.cfg

```ini
[window]
title = Назва вікна
width = 1280
height = 720

[game]
script = game.lua          ; головний Lua-файл
textures = textures.cfg

[graphics]
lighting = static          ; static | dynamic  (у грі перемикається F2)
mirror = 1                 ; 0/1, дзеркало (F3)

[player]
speed = 2.2
jump = 4.9
gravity = 16
mouse = 0.0028
radius = 0.2               ; радіус колізії
camera_distance = 2.2      ; для 3-ї особи
```

---

## 3. Формат карти — room.olmap

Текстовий файл. Кожен рядок — команда.

```
SPAWN  x  y  z  yaw  pitch     ; стартова позиція (y зазвичай 0)
BOUNDS x1 x2 z1 z2             ; межі світу (не можна вийти)
TREE   x z                     ; опційно, маркер ялинки (не обов'язковий)

BOX x1 y1 z1  x2 y2 z2  r g b  ID
```

- `BOX` — прямокутний паралелепіпед від (x1,y1,z1) до (x2,y2,z2)
- `r g b` — колір 0..1
- `ID` — **один символ** (літера). За ним:
  - обирається текстура з `textures.cfg` (поле `ids`)
  - `olar.look()` повертає цей символ, коли гравець дивиться на об'єкт

Приклад:
```
BOX 0.3 0.0 1.8 1.1 0.45 3.6  0.36 0.22 0.62  S
```

Колізія: усі BOX з `y1 < 1` вважаються перешкодами (низькі об'єкти). Високі (стіни, шафи) також блокують, якщо гравець упирається в них по XZ.

Додатково в Lua можна задати `blockers = {{x, z, radius}, ...}` — круглі перешкоди (наприклад, ялинка).

---

## 4. textures.cfg

```ini
[wood]
type = planks          ; noise | planks | rib | needles | checker | brick | image
color = 225,178,126
scale = 8
ids = LOKBY            ; які ID-боксів використовують цю текстуру

[menu]
type = image
file = textures/menu.png
```

- `ids` — рядок символів. Бокс з ID з цього рядка отримає текстуру.
- `type = image` — звичайна картинка (для меню та HUD).

---

## 5. Lua API (таблиця `olar`)

### Геометрія (малювати кожен кадр у `on_draw`)

```lua
olar.box(x1,y1,z1, x2,y2,z2, r,g,b [, textureName] [, alpha] [, emit])
olar.sphere(x,y,z, radius, r,g,b [, emit])
olar.cone(x,y,z, radius, height, r,g,b [, textureName])
olar.origin(x, y, z, yaw)   -- зсув/поворот локальної системи (для моделей)
```

### Освітлення

```lua
olar.light(index, x,y,z, r,g,b)   -- index 1..4
olar.env(ar, ag, ab, fogDensity, flash)
```

### Дзеркало

```lua
olar.mirror(x1, y1, y2, z1, z2, skipId)  -- площина дзеркала, skipId — ID який не малювати у відбитті
olar.mirror_only(true/false)             -- малювати тільки в дзеркалі (для героя)
```

### Карта та взаємодія

```lua
olar.load_map("room.olmap")
local id = olar.look(1.4)     -- символ ID бокса перед гравцем (або nil)
olar.teleport(x, z, yaw)
```

### Звук

```lua
olar.sound("ім'я", volume, loop)   -- файл sounds/ім'я.olsnd
olar.stop(voiceId)                 -- 0 = усі
olar.volume(0..1)                  -- мастер
```

Імена звуків = ім'я файлу без `.olsnd` (click, step, jump, hang, pickup, drink, switch, win, ambient...).

### HUD

```lua
olar.rect(x, y, w, h, r,g,b [, a])
olar.text(x, y, "текст", r,g,b [, centered])
olar.image("menu", x,y,w,h, u1,v1,u2,v2)
```

### Ввід і система

```lua
olar.down("W") / olar.down("SHIFT") / olar.down("E") ...  -- чи затиснута клавіша
olar.mouse() → mx, my, leftDown
olar.cursor(true/false)          -- показати курсор (меню)
olar.set("lighting", "static"|"dynamic")
olar.set("mirror", true/false)
olar.get("lighting") / olar.get("mirror")
olar.quit()
```

### Глобальні таблиці, які читає рушій

```lua
player = { x, y, z, yaw, pitch, moving, grounded }  -- оновлюється рушієм кожен кадр

control = {
  speed = 1,      -- множник швидкості
  eye = 1.55,     -- висота камери
  jump = true,    -- чи можна стрибати
  third = false,  -- 3-я особа
}

blockers = { {x, z, radius}, ... }  -- додаткові круглі колізії
```

---

## 6. Callbacks (обов'язкові/рекомендовані)

Рушій викликає глобальні функції:

| Функція              | Коли                           |
|----------------------|--------------------------------|
| `on_start()`         | один раз після завантаження скрипта |
| `on_update(dt)`      | кожен тік фізики               |
| `on_draw()`          | кожен кадр (тільки 3D)         |
| `on_hud(w, h)`       | кожен кадр (2D поверх)         |
| `on_key(keyName)`    | натискання клавіші             |
| `on_click(x, y)`     | клік миші (коли курсор видно)  |

Типовий `on_start`:
```lua
function on_start()
  olar.load_map("room.olmap")
  olar.sound("ambient", 0.5, true)
  spawn()          -- з triggers.lua
end
```

---

## 7. Система зон (level.lua + signals.lua + triggers.lua)

`level.lua` повертає таблицю:

```lua
return {
  zones = {
    {
      name = "tree",
      x1=..., z1=..., x2=..., z2=...,
      on_enter = "near_tree",   -- ім'я функції в signals
      on_exit  = "",
      on_stay  = "",
      interval = 1,             -- сек між on_stay
      once = true,              -- on_enter тільки один раз
    },
  },
  spawns = {
    { name="start", x=..., z=..., yaw=..., on_spawn="welcome", start=true },
  },
}
```

`signals.lua` — звичайні функції:
```lua
function signals.welcome()
  say("Текст...")
  olar.sound("click")
end
```

`triggers.lua` уже вміє:
- викликати сигнали при вході/виході/перебуванні в зоні
- `spawn(name)` — телепорт на точку спавну

Можна не змінювати `triggers.lua`.

---

## 8. Керування за замовчуванням

| Клавіша     | Дія                         |
|-------------|-----------------------------|
| WASD / стрілки | Ходьба                   |
| Shift       | Біг                         |
| Space       | Стрибок                     |
| C / Ctrl    | Присід                      |
| Z           | Лежати                      |
| E           | Взаємодія (look)            |
| 1–9         | Вибір слота інвентаря       |
| V           | 1-а / 3-я особа             |
| L           | Світло вкл/викл             |
| F           | Ліхтарик                    |
| H           | Пити (якщо реалізовано)     |
| ESC         | Меню                        |
| F2          | static / dynamic lighting   |
| F3          | дзеркало вкл/викл           |

---

## 9. Редактор olarsdk.exe

- Відкриває/зберігає `room.olmap`
- Список боксів, зони, спавни
- Можна конвертувати WAV → `.olsnd`
- Кнопка «Запустити game.exe»

Редактор жорстко працює з файлом `room.olmap` у своїй папці.

---

## 10. Звуки (.olsnd)

Формат: заголовок `OLSN` + PCM.  
Конвертація: через `olarsdk.exe` (кнопка) або програмно `ols_convert_wav`.

У Lua:
```lua
olar.sound("pickup", 0.8)          -- один раз
olar.sound("ambient", 0.5, true)   -- loop
```

---

## 11. Мінімальний новий рівень (без зміни рушія)

1. Відредагувати / замінити `room.olmap`
2. Прописати зони в `level.lua`
3. Написати сигнали в `signals.lua`
4. Переписати логіку в `game.lua` (ITEMS, use(), on_draw, on_hud…)
5. За потреби додати ID в `textures.cfg`
6. Запустити `game.exe`

Вихідні коди C++ чіпати **не потрібно**.

---

## 12. Обмеження 0.1

- Тільки Windows
- Один завантажений `.olmap` за раз
- Колізія спрощена (XZ + висота підлоги 0)
- Максимум 4 джерела світла
- Немає скелетної анімації, немає справжніх моделей — тільки бокси/сфери/конуси
- Немає мережевої гри

---

## Швидкий старт для нової локації

```lua
-- game.lua (мінімум)
function on_start()
  olar.load_map("room.olmap")
  olar.sound("ambient", 0.5, true)
end

function on_update(dt)
  -- світло, стаміна тощо
  olar.light(1, 3, 2.5, 3, 1, 0.95, 0.85)
  olar.env(0.25, 0.25, 0.32, 0, 0)
end

function on_draw()
  olar.box(0, -0.05, 0, 10, 0, 8, 0.6, 0.45, 0.3, "wood")  -- підлога
  -- стіни, меблі...
end

function on_hud(w, h)
  olar.text(20, 30, "Привіт, світ", 1, 1, 1)
end

function on_key(k)
  if k == "E" then
    local id = olar.look(1.5)
    if id then print("Дивлюсь на", id) end
  end
end
```

---

**OLAR 0.1** — рушій готовий до релізу.  
Уся кастомізація рівнів робиться через `.olmap` + Lua.
