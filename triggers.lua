-- Проверяет, вошёл ли actor в зону, вышел или стоит в ней.
local level, signals = dofile("level.lua"), dofile("signals.lua")
local T = {}
local function fire(name, obj)
  if name and name ~= "" then
    if signals[name] then signals[name](obj) else say("Нет сигнала: " .. name) end
  end
end
function spawn(name)
  for _, s in ipairs(level.spawns) do
    if s.name == name or (not name and s.start) then
      olar.teleport(s.x, s.z, s.yaw)
      fire(s.on_spawn, s)
      return true
    end
  end
  return false
end
function T.update(dt)
  for _, z in ipairs(level.zones) do
    local inside = player.x >= z.x1 and player.x <= z.x2 and player.z >= z.z1 and player.z <= z.z2
    if inside and not z.inside then
      z.t = 0
      if not (z.once and z.used) then z.used = true fire(z.on_enter, z) end
    elseif not inside and z.inside then
      fire(z.on_exit, z)
    elseif inside then
      z.t = z.t + dt
      if z.t >= math.max(.05, z.interval or 1) then z.t = 0 fire(z.on_stay, z) end
    end
    z.inside = inside
  end
end
return T
