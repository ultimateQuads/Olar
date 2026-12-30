-- Уровень: зоны и точки спавна. Этот файл переписывает olarsdk.
return {
  zones = {
    {name = "tree", x1 = 0.7, z1 = 1.0, x2 = 1.7, z2 = 2.0, on_enter = "near_tree", on_exit = "", on_stay = "", interval = 1, once = true},
    {name = "sofa", x1 = 0.3, z1 = 1.8, x2 = 1.2, z2 = 3.6, on_enter = "", on_exit = "", on_stay = "rest", interval = 1.5, once = false},
    {name = "kitchen_door", x1 = 5.6, z1 = 2.0, x2 = 6.4, z2 = 3.7, on_enter = "door_kitchen", on_exit = "", on_stay = "", interval = 1, once = false},
    {name = "bedroom", x1 = 0.2, z1 = 5.2, x2 = 3.5, z2 = 7.9, on_enter = "enter_bedroom", on_exit = "", on_stay = "", interval = 1, once = true},
    {name = "bathroom", x1 = 5.2, z1 = 5.3, x2 = 7.8, z2 = 7.9, on_enter = "enter_bath", on_exit = "", on_stay = "", interval = 1, once = true},
    {name = "cabinet", x1 = 8.2, z1 = 5.3, x2 = 11.9, z2 = 7.9, on_enter = "enter_cabinet", on_exit = "", on_stay = "", interval = 1, once = true},
    {name = "kitchen", x1 = 7.2, z1 = 0.3, x2 = 11.8, z2 = 4.5, on_enter = "enter_kitchen", on_exit = "", on_stay = "", interval = 1, once = true},
  },
  spawns = {
    {name = "start", x = 3.5, z = 1.5, yaw = 1.57, on_spawn = "welcome", start = true},
    {name = "kitchen", x = 9.0, z = 2.0, yaw = 0.0, on_spawn = "", start = false},
    {name = "bedroom", x = 1.5, z = 6.0, yaw = 0.0, on_spawn = "", start = false},
  },
}
