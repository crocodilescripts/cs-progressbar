# cs-progressbar

Progress bar by Crocodile Scripts. Two looks: `bar` (slanted blocks) and `wheel` (circle). No HUD needed.

## Install
1. Put the folder `cs-progressbar` in your resources.
2. Add `ensure cs-progressbar` to your server.cfg.
3. If you already have a `progressbar` resource (the QBCore recipe ships one), delete it or stop starting it.

## Settings (config.lua)
- `Config.Locale` 'en' or 'ro'
- `Config.Style` 'bar' or 'wheel'
- `Config.Accent`, `Config.Cancelled`, `Config.Text`, `Config.Empty`: colours, any css colour
- `Config.Bottom`: height of the bar above the bottom of the screen, in percent
- `Config.Scale`: size, 1.0 is the largest
- `Config.Segments`, `Config.Ring`: number of blocks and dots
- `Config.CancelKey`: control that cancels, 200 is ESC
- `Config.Texts`: all texts, add your own language

## Use (same as the qb progressbar)
```lua
exports['cs-progressbar']:Progress({
    name = 'example',
    label = 'Eating',
    description = 'Burger',
    duration = 5000,
    canCancel = true,
    useWhileDead = false,
    style = 'wheel',
    controlDisables = { disableMovement = true, disableCarMovement = true, disableMouse = false, disableCombat = true },
    animation = { animDict = 'mp_player_inteat@burger', anim = 'mp_player_int_eat_burger', flags = 49 },
    prop = { model = 'prop_cs_burger_01', bone = 60309, coords = vec3(0.0, 0.0, 0.0), rotation = vec3(0.0, 0.0, 0.0) },
}, function(cancelled)
    if cancelled then return end
end)
```
Also: `ProgressWithStartEvent`, `ProgressWithTickEvent`, `ProgressWithStartAndTick`, `isDoingSomething()` and `Cancel()`.

## Credit

Made by Crocodile Scripts (byCrocodile), https://cs-script-s.tebex.store. Free to use and modify under CC BY-NC 4.0 (see LICENSE): keep the credit, do not sell it or any copy of it.
