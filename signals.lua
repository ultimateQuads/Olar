-- Сигналы зон. Имя функции пишется в поле зоны в olarsdk.
-- zone - таблица зоны. Доступно: say(text), rest_actor(), olar.sound(имя), spawn(имя)
local signals = {}
function signals.welcome()
  say("Новогодняя ночь. В квартире тихо. Нужно нарядить ёлку — найдите 6 украшений.")
end
function signals.near_tree(zone)
  say("Ёлка. Выберите слот 1-6 и нажмите E, чтобы повесить украшение.")
  olar.sound("hang", .4)
end
function signals.door_kitchen()
  say("Дверь в кухню. Можно пройти.")
  olar.sound("switch", .3)
end
function signals.enter_bedroom()
  say("Спальня. Здесь пахнет старым деревом.")
end
function signals.enter_bath()
  say("Ванная. В зеркале что-то мелькнуло...")
end
function signals.enter_cabinet()
  say("Кабинет. На стене странная картина. Может, там что-то спрятано?")
end
function signals.enter_kitchen()
  say("Кухня. На стене заметка.")
end
function signals.rest()
  rest_actor()
end
return signals
