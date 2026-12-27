function RageUI.Info(Title, RightText, LeftText)
    local LineCount = #RightText >= #LeftText and #RightText or #LeftText
    local PanelX, PanelY = 10, 10 -- vraiment ancré en haut à gauche de l'écran
    if Title ~= nil then
        RenderText("~h~" .. Title .. "~s~", PanelX + 20, PanelY + 7, 0, 0.30, 255, 255, 255, 255, 0)
    end
    if RightText ~= nil then
        RenderText(table.concat(RightText, "\n"), PanelX + 20, PanelY + (Title ~= nil and 37 or 7), 0, 0.25, 255, 255, 255, 255, 0)
    end
    if LeftText ~= nil then
        RenderText(table.concat(LeftText, "\n"), PanelX + 20 + 432, PanelY + (Title ~= nil and 37 or 7), 0, 0.25, 255, 255, 255, 255, 2)
    end
    
    RenderRectangle(PanelX + 10, PanelY, 432, Title ~= nil and 50 + (LineCount * 20) or ((LineCount + 1) * 20), 18, 18, 18, 90)
end