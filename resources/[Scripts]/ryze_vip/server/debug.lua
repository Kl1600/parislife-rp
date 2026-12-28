local logo = [[
  ==================================================
             P A R I S L I F E    R P
  ==================================================
]]

function custom_print(message, styles)
  local default_style = "\27[0m"  -- Style normal (réinitialisation)

  local style_codes = {
      normal = "\27[0m",      -- Style normal (réinitialisation)
      bold = "\27[1m",        -- Texte en gras
      italic = "\27[3m",      -- Texte en italique
      underline = "\27[4m",   -- Texte souligné
      highlight = "\27[7m",   -- Texte inversé (fond et texte)
      red = "\27[31m",        -- Texte en rouge
      green = "\27[32m",      -- Texte en vert
      yellow = "\27[33m",     -- Texte en jaune
      blue = "\27[34m",       -- Texte en bleu
      purple = "\27[35m",     -- Texte en violet
  }

  local styled_message = "[\27[3" .. math.random(1, 6) .. "m" .. "PL-VIP" .. default_style .. "] - "

  for _, style in ipairs(styles) do
      local code = style_codes[style]
      if code then
          styled_message = styled_message .. code
      end
  end

  styled_message = styled_message .. message .. default_style

  print(styled_message)
end

print("[PL-VIP] - Load Debug File")