local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
---
--- @author Kenshi
--- @version 2.7.5
--- @since 2025

---@type table
local SettingsButton = {
    Rectangle = { Y = 0, Width = 410, Height = 43 },
    Text = { X = 7.5, Y = 15, Scale = 0.30 },
}

function RageUI.LeftSeparator(Label)
    local CurrentMenu = RageUI.CurrentMenu
    if CurrentMenu ~= nil then
        if CurrentMenu() then
            local Option = RageUI.Options + 1
            if CurrentMenu.Pagination.Minimum <= Option and CurrentMenu.Pagination.Maximum >= Option then
                if (Label ~= nil) then
                    local buttonOffset = (RageUI.GetButtonOffset and RageUI.GetButtonOffset(CurrentMenu, SettingsButton) or 0) + 6
                    -- Utilise la font native GTA 0 (standard). Si caractères spéciaux, utiliser une font custom.
                    RenderText("~h~"..Label, CurrentMenu.X + SettingsButton.Text.X + buttonOffset, CurrentMenu.Y + SettingsButton.Text.Y + CurrentMenu.SubtitleHeight + RageUI.ItemOffset, 0, RageUI.GetTextScale(0.35), 255, 255, 255, 255)
                end
                RageUI.ItemOffset = RageUI.ItemOffset + SettingsButton.Rectangle.Height
                if (CurrentMenu.Index == Option) then
                    if (RageUI.LastControl) then
                        CurrentMenu.Index = Option - 1
                        if (CurrentMenu.Index < 1) then
                            CurrentMenu.Index = RageUI.CurrentMenu.Options
                        end
                    else
                        CurrentMenu.Index = Option + 1
                    end
                end
            end
            RageUI.Options = RageUI.Options + 1
        end
    end
end
PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
