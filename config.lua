-- CS Progressbar by Crocodile Scripts (byCrocodile) - https://cs-script-s.tebex.store
-- Free to use and modify (CC BY-NC 4.0, see LICENSE). Keep this credit. Not for sale.

Config = {}

Config.Locale = 'ro'                                -- 'en' or 'ro'
Config.Style = 'bar'                                -- 'bar' (v2, slanted blocks) or 'wheel' (v1, circle)
Config.Bottom = 18                                  -- distance from the bottom of the screen in percent, higher number = higher bar
Config.Scale = 0.72                                 -- size of the bar, 1.0 = full size
Config.Accent = '#29d9c8'                           -- colour of the bar, the circle and the title (any css colour, e.g. '#ff8800' or 'orange')
Config.Cancelled = '#e5484d'                        -- colour shown when the player cancels
Config.Segments = 20                                -- slanted blocks in the bar
Config.Ring = 48                                    -- small dots in the circle
Config.CancelKey = 200                              -- control that cancels (200 = ESC)

Config.Texts = {
    en = { cancelled = 'Cancelled' },
    ro = { cancelled = 'Anulat' },
}

Config.Text = '#f2f2f2'                             -- colour of the description and the percent
Config.Empty = 'rgba(255, 255, 255, 0.22)'          -- colour of the unfilled blocks and dots
