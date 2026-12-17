-- name: Level Warp Menu
-- description: Press L + D-Pad Up to open a level selection menu and warp anywhere!

local menuOpen = false
local selectedIndex = 1
local scrollOffset = 0
local maxVisible = 10

-- List of all standard SM64 levels (Name, Level ID, Area, Act)
local levels = {
    { name = "Castle Grounds",        level = LEVEL_CASTLE_GROUNDS, area = 1, act = 0 },
    { name = "Castle Inside",         level = LEVEL_CASTLE,         area = 1, act = 0 },
    { name = "Castle Courtyard",      level = LEVEL_CASTLE_COURTYARD, area = 1, act = 0 },
    { name = "1. Bob-omb Battlefield",level = LEVEL_BOB,            area = 1, act = 1 },
    { name = "2. Whomp's Fortress",   level = LEVEL_WF,             area = 1, act = 1 },
    { name = "3. Jolly Roger Bay",    level = LEVEL_JRB,            area = 1, act = 1 },
    { name = "4. Cool, Cool Mountain",level = LEVEL_CCM,            area = 1, act = 1 },
    { name = "5. Big Boo's Haunt",    level = LEVEL_BBH,            area = 1, act = 1 },
    { name = "6. Hazy Maze Cave",     level = LEVEL_HMC,            area = 1, act = 1 },
    { name = "7. Lethal Lava Land",   level = LEVEL_LLL,            area = 1, act = 1 },
    { name = "8. Shifting Sand Land", level = LEVEL_SSL,            area = 1, act = 1 },
    { name = "9. Dire, Dire Docks",   level = LEVEL_DDD,            area = 1, act = 1 },
    { name = "10. Snowman's Land",    level = LEVEL_SL,             area = 1, act = 1 },
    { name = "11. Wet-Dry World",     level = LEVEL_WDW,            area = 1, act = 1 },
    { name = "12. Tall, Tall Mountain",level = LEVEL_TTM,           area = 1, act = 1 },
    { name = "13. Tiny-Huge Island (Huge)", level = LEVEL_THI,      area = 1, act = 1 },
    { name = "13. Tiny-Huge Island (Tiny)", level = LEVEL_THI,      area = 2, act = 1 },
    { name = "14. Tick Tock Clock",   level = LEVEL_TTC,            area = 1, act = 1 },
    { name = "15. Rainbow Ride",      level = LEVEL_RR,             area = 1, act = 1 },
    { name = "Bowser in the Dark World", level = LEVEL_BITDW,       area = 1, act = 0 },
    { name = "Bowser 1 Fight",        level = LEVEL_BOWSER_1,       area = 1, act = 0 },
    { name = "Bowser in the Fire Sea",level = LEVEL_BITFS,          area = 1, act = 0 },
    { name = "Bowser 2 Fight",        level = LEVEL_BOWSER_2,       area = 1, act = 0 },
    { name = "Bowser in the Sky",     level = LEVEL_BITS,           area = 1, act = 0 },
    { name = "Bowser 3 Fight",        level = LEVEL_BOWSER_3,       area = 1, act = 0 },
    { name = "Princess's Secret Slide", level = LEVEL_PSS,          area = 1, act = 0 },
    { name = "Secret Aquarium",       level = LEVEL_SA,             area = 1, act = 0 },
    { name = "Tower of the Wing Cap", level = LEVEL_TOTWC,          area = 1, act = 0 },
    { name = "Cavern of the Metal Cap", level = LEVEL_COTMC,        area = 1, act = 0 },
    { name = "Vanish Cap Under Moat", level = LEVEL_VCUTM,          area = 1, act = 0 },
    { name = "Wing Mario Over Rainbow", level = LEVEL_WMOTR,        area = 1, act = 0 },
}

-- Handle button inputs before Mario moves
local function before_mario_update(m)
    if m.playerIndex ~= 0 then return end

    local pressed = m.controller.buttonPressed
    local down = m.controller.buttonDown

    -- Toggle menu with L + D-Pad Up
    if (down & L_TRIG) ~= 0 and (pressed & U_JPAD) ~= 0 then
        menuOpen = not menuOpen
        play_sound(SOUND_MENU_CHANGE_SELECT, gGlobalSoundSource)
        -- Clear input so Mario doesn't jump/attack on toggle
        m.controller.buttonPressed = 0
        return
    end

    if menuOpen then
        -- Freeze Mario while navigating the menu
        set_mario_action(m, ACT_WAITING_FOR_DIALOG, 0)

        -- Navigate Down
        if (pressed & D_JPAD) ~= 0 then
            selectedIndex = selectedIndex + 1
            if selectedIndex > #levels then
                selectedIndex = 1
                scrollOffset = 0
            elseif selectedIndex > scrollOffset + maxVisible then
                scrollOffset = scrollOffset + 1
            end
            play_sound(SOUND_MENU_CHANGE_SELECT, gGlobalSoundSource)

        -- Navigate Up
        elseif (pressed & U_JPAD) ~= 0 then
            selectedIndex = selectedIndex - 1
            if selectedIndex < 1 then
                selectedIndex = #levels
                scrollOffset = math.max(0, #levels - maxVisible)
            elseif selectedIndex <= scrollOffset then
                scrollOffset = scrollOffset - 1
            end
            play_sound(SOUND_MENU_CHANGE_SELECT, gGlobalSoundSource)

        -- Confirm Warp (A Button)
        elseif (pressed & A_BUTTON) ~= 0 then
            local target = levels[selectedIndex]
            menuOpen = false
            play_sound(SOUND_MENU_STAR_SOUND, gGlobalSoundSource)
            warp_to_level(target.level, target.area, target.act)

        -- Close Menu (B Button)
        elseif (pressed & B_BUTTON) ~= 0 then
            menuOpen = false
            play_sound(SOUND_MENU_CLICK_FILE_SELECT, gGlobalSoundSource)
        end

        -- Prevent Mario from jumping or punching when pressing A/B
        m.controller.buttonPressed = 0
    end
end

-- Draw the HUD menu
local function on_hud_render()
    if not menuOpen then return end

    djui_hud_set_resolution(RESOLUTION_N64)
    djui_hud_set_font(FONT_NORMAL)

    local screenWidth = djui_hud_get_screen_width()
    local screenHeight = djui_hud_get_screen_height()

    local boxWidth = 210
    local boxHeight = 165
    local boxX = (screenWidth - boxWidth) / 2
    local boxY = (screenHeight - boxHeight) / 2

    -- Dark semi-transparent background
    djui_hud_set_color(0, 0, 0, 210)
    djui_hud_render_rect(boxX, boxY, boxWidth, boxHeight)

    -- Border outline
    djui_hud_set_color(255, 215, 0, 255)
    djui_hud_render_rect(boxX, boxY, boxWidth, 2)
    djui_hud_render_rect(boxX, boxY + boxHeight - 2, boxWidth, 2)

    -- Title
    djui_hud_set_color(255, 215, 0, 255)
    djui_hud_print_text("LEVEL WARP MENU", boxX + 10, boxY + 6, 0.45)

    -- Render visible levels
    local startY = boxY + 24
    for i = 1, maxVisible do
        local idx = scrollOffset + i
        if idx <= #levels then
            local item = levels[idx]
            local yPos = startY + (i - 1) * 12

            if idx == selectedIndex then
                -- Highlight bar for selected item
                djui_hud_set_color(255, 255, 255, 45)
                djui_hud_render_rect(boxX + 6, yPos - 1, boxWidth - 12, 11)
                djui_hud_set_color(255, 255, 0, 255)
                djui_hud_print_text("> " .. item.name, boxX + 10, yPos, 0.38)
            else
                djui_hud_set_color(230, 230, 230, 255)
                djui_hud_print_text("  " .. item.name, boxX + 10, yPos, 0.38)
            end
        end
    end

    -- Controls footer
    djui_hud_set_color(170, 170, 170, 255)
    djui_hud_print_text("D-Pad: Move | A: Warp | B: Close", boxX + 10, boxY + boxHeight - 14, 0.32)
end

hook_event(HOOK_BEFORE_MARIO_UPDATE, before_mario_update)
hook_event(HOOK_ON_HUD_RENDER, on_hud_render)