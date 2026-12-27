local SettingsButton = {
    Rectangle = { Y = 0, Width = 410, Height = 40 },
    Text = { X = -12, Y = 9.5, Scale = 0.25 },
    LeftBadge = { Y = 30, Width = 37, Height = 37 },
    RightBadge = { X = 365, Y = 18, Width = 20, Height = 20 }, 
    RightText = { X = 405, Y = 0, Scale = 0.20 },
    SelectedSprite = { Dictionary = "commonmenu", Texture = "background", Y = 5, Width = 440, Height = 38 },
}

---ButtonWithStyle
---@param Label string
---@param Description string
---@param Style table
---@param Enabled boolean
---@param Callback function
---@param Submenu table
---@return nil
---@public

local progressValue = 0
local isStarted = false
local canInteract = true
local isThreadCreateded = false
local alpha = 100

function RageUI.Button(Label, Description, Style, Enabled, Action, Submenu)
    Enabled = Enabled and (not isWaitingForServer)
    local CurrentMenu = RageUI.CurrentMenu
    if CurrentMenu ~= nil and CurrentMenu() then
        ---@type number
        local Option = RageUI.Options + 1

        if CurrentMenu.Pagination.Minimum <= Option and CurrentMenu.Pagination.Maximum >= Option then
            ---@type boolean
            local Active = CurrentMenu.Index == Option
            
            RageUI.ItemsSafeZone(CurrentMenu)
            local buttonOffset = RageUI.GetButtonOffset and RageUI.GetButtonOffset(CurrentMenu, SettingsButton) or 0

            local haveLeftBadge = Style.LeftBadge and Style.LeftBadge ~= RageUI.BadgeStyle.None
            local haveRightBadge = (Style.RightBadge and Style.RightBadge ~= RageUI.BadgeStyle.None) or (not Enabled and Style.LockBadge ~= RageUI.BadgeStyle.None)
            local LeftBadgeOffset = haveLeftBadge and 27 or 0
            local RightBadgeOffset = haveRightBadge and 32 or 0

            RenderSprite("commonmenu", "bouton", CurrentMenu.X + 7 + buttonOffset,
            CurrentMenu.Y + 5 + SettingsButton.SelectedSprite.Y + CurrentMenu.SubtitleHeight + RageUI
            .ItemOffset, SettingsButton.SelectedSprite.Width + CurrentMenu.WidthOffset - 55,
            SettingsButton.SelectedSprite.Height - 1, 0, 0, 0, 0, 100)

            do
                local bx = CurrentMenu.X + 7 + buttonOffset
                local by = CurrentMenu.Y + 5 + SettingsButton.SelectedSprite.Y + CurrentMenu.SubtitleHeight + RageUI.ItemOffset
                local bw = SettingsButton.SelectedSprite.Width + CurrentMenu.WidthOffset - 55
                local bh = SettingsButton.SelectedSprite.Height - 1
                local r, g, b = RageUI.Config.Menu.ButtonColor.R, RageUI.Config.Menu.ButtonColor.G, RageUI.Config.Menu.ButtonColor.B
                local thickness = Active and 2 or 1
                local alpha = Active and 255 or 90

                RenderRectangle(bx, by, bw, thickness, r, g, b, alpha) -- haut
                RenderRectangle(bx, by + bh - thickness, bw, thickness, r, g, b, alpha) -- bas
                RenderRectangle(bx, by, thickness, bh, r, g, b, alpha) -- gauche
                RenderRectangle(bx + bw - thickness, by, thickness, bh, r, g, b, alpha) -- droite
            end

            if Enabled then
                if haveLeftBadge then
                    if (Style.LeftBadge ~= nil) then
                        local LeftBadge = Style.LeftBadge(Active)
                        RenderSprite(LeftBadge.BadgeDictionary or "commonmenu", LeftBadge.BadgeTexture or "", CurrentMenu.X + 7 + buttonOffset, CurrentMenu.Y + SettingsButton.LeftBadge.Y + CurrentMenu.SubtitleHeight + RageUI.ItemOffset, SettingsButton.LeftBadge.Width, SettingsButton.LeftBadge.Height, 0, LeftBadge.BadgeColour and LeftBadge.BadgeColour.R or 255, LeftBadge.BadgeColour and LeftBadge.BadgeColour.G or 255, LeftBadge.BadgeColour and LeftBadge.BadgeColour.B or 255, LeftBadge.BadgeColour and LeftBadge.BadgeColour.A or 255)
                    end
                end
                if haveRightBadge then
                    if (Style.RightBadge ~= nil) then
                        local RightBadge = Style.RightBadge(Active)
                        RenderSprite(RightBadge.BadgeDictionary or "commonmenu", RightBadge.BadgeTexture or "", CurrentMenu.X + SettingsButton.RightBadge.X + CurrentMenu.WidthOffset + buttonOffset, CurrentMenu.Y + SettingsButton.RightBadge.Y + CurrentMenu.SubtitleHeight + RageUI.ItemOffset, SettingsButton.RightBadge.Width, SettingsButton.RightBadge.Height, 0, RightBadge.BadgeColour and RightBadge.BadgeColour.R or 255, RightBadge.BadgeColour and RightBadge.BadgeColour.G or 255, RightBadge.BadgeColour and RightBadge.BadgeColour.B or 255, RightBadge.BadgeColour and RightBadge.BadgeColour.A or 255)
                    end
                end
                
                if Style.RightLabel then
                    local rightR, rightG, rightB = 255, 255, 255
                    local menuTextColor = RageUI.Config and RageUI.Config.Menu and RageUI.Config.Menu.TextColor
                    if Active and menuTextColor then
                        rightR, rightG, rightB = menuTextColor.R or rightR, menuTextColor.G or rightG, menuTextColor.B or rightB
                    end
                    if Style.RightLabelColor then
                        rightR = Style.RightLabelColor.R or Style.RightLabelColor.r or Style.RightLabelColor.x or Style.RightLabelColor[1] or rightR
                        rightG = Style.RightLabelColor.G or Style.RightLabelColor.g or Style.RightLabelColor.y or Style.RightLabelColor[2] or rightG
                        rightB = Style.RightLabelColor.B or Style.RightLabelColor.b or Style.RightLabelColor.z or Style.RightLabelColor[3] or rightB
                    end
                    RenderText(Style.RightLabel, CurrentMenu.X + SettingsButton.RightText.X - RightBadgeOffset + CurrentMenu.WidthOffset - 25 + buttonOffset, 20 + CurrentMenu.Y + SettingsButton.RightText.Y + CurrentMenu.SubtitleHeight + RageUI.ItemOffset, 0, RageUI.GetTextScale(SettingsButton.RightText.Scale), rightR, rightG, rightB, 255, 2)
                end
                                
                local R_ITEM_BUTTON = not Active and 150 or 255; 
                local G_ITEM_BUTTON = not Active and 150 or 255;
                local B_ITEM_BUTTON = not Active and 150 or 255;

                -- Détermine la couleur du texte selon le thème
                local textR, textG, textB = 255, 255, 255
                local menuTextColor = RageUI.Config and RageUI.Config.Menu and RageUI.Config.Menu.TextColor
                if Active and menuTextColor then
                    textR, textG, textB = menuTextColor.R or textR, menuTextColor.G or textG, menuTextColor.B or textB
                end
                if RageUI.Config.Personnaliser == "Gris" then
                    textR, textG, textB = 255, 255, 255  -- Texte Gris pour thème Gris
                end
                if Style.Color then
                    textR = Style.Color.R or Style.Color.r or Style.Color.x or Style.Color[1] or textR
                    textG = Style.Color.G or Style.Color.g or Style.Color.y or Style.Color[2] or textG
                    textB = Style.Color.B or Style.Color.b or Style.Color.z or Style.Color[3] or textB
                end

                RenderText(not Active and Label or Label, CurrentMenu.X + SettingsButton.Text.X + LeftBadgeOffset + 28 + buttonOffset, 5 + CurrentMenu.Y + SettingsButton.Text.Y + CurrentMenu.SubtitleHeight + RageUI.ItemOffset, fontIdButton, RageUI.GetTextScale(SettingsButton.Text.Scale), textR, textG, textB, 255);
            else
                if haveRightBadge then
                    local RightBadge = RageUI.BadgeStyle.Lock(Active)
                    RenderSprite(RightBadge.BadgeDictionary or "commonmenu", RightBadge.BadgeTexture or "", CurrentMenu.X + SettingsButton.RightBadge.X + CurrentMenu.WidthOffset - 2 + buttonOffset, CurrentMenu.Y + SettingsButton.RightBadge.Y + CurrentMenu.SubtitleHeight + RageUI.ItemOffset - 2, 25, 25, 0, 255, 255, 255, 255)
                end

                local R_ITEM_BUTTON = not Active and 104 or 124; 
                local G_ITEM_BUTTON = not Active and 108 or 129;
                local B_ITEM_BUTTON = not Active and 114 or 135;
                
                local textR, textG, textB = 255, 255, 255
                local menuTextColor = RageUI.Config and RageUI.Config.Menu and RageUI.Config.Menu.TextColor
                if Active and menuTextColor then
                    textR, textG, textB = menuTextColor.R or textR, menuTextColor.G or textG, menuTextColor.B or textB
                end
                RenderText(Label,
                CurrentMenu.X + SettingsButton.Text.X + LeftBadgeOffset + 28 + buttonOffset,
                5 + CurrentMenu.Y + SettingsButton.Text.Y + CurrentMenu.SubtitleHeight + RageUI.ItemOffset,
                fontIdButton,
                RageUI.GetTextScale(SettingsButton.Text.Scale),
                textR,
                textG,
                textB,
                255)
            end

            RageUI.ItemOffset = RageUI.ItemOffset + SettingsButton.Rectangle.Height
            
            RageUI.ItemsDescription(CurrentMenu, Description, Active);
            
            if Enabled then
                local Hovered = CurrentMenu.EnableMouse and (CurrentMenu.CursorStyle == 0 or CurrentMenu.CursorStyle == 1) and RageUI.ItemsMouseBounds(CurrentMenu, Active, Option + 1, SettingsButton);
                local Selected = (CurrentMenu.Controls.Select.Active or (Hovered and CurrentMenu.Controls.Click.Active)) and Active
                if (Action.onHovered ~= nil) and Hovered then
                    Action.onHovered();
                end
                if (Action.onActive ~= nil) and Active then
                    Action.onActive();
                end
                if Selected then
                    local Audio = RageUI.Settings.Audio
                    RageUI.PlaySound(Audio[Audio.Use].Select.audioName, Audio[Audio.Use].Select.audioRef)
                    if (Action.onSelected ~= nil) then
                        Citizen.CreateThread(function()
                            Action.onSelected();
                        end)
                    end
                    if Submenu and Submenu() then
                        RageUI.NextMenu = Submenu
                    end
                end
            end
        end
        RageUI.Options = RageUI.Options + 1
    end
end