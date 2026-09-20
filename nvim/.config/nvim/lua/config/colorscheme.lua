local wallust_path = vim.fn.expand("~/.config/nvim/colors-wallust.lua")

local ok, colors = false, nil
if vim.fn.filereadable(wallust_path) == 1 then
    ok, colors = pcall(dofile, wallust_path)
end

if ok and type(colors) == "table" then
    local hl = vim.api.nvim_set_hl

    hl(0, "Normal", { fg = colors.foreground, bg = "none" })
    hl(0, "NormalFloat", { fg = colors.foreground, bg = "none" })
    hl(0, "SignColumn", { bg = "none" })
    hl(0, "EndOfBuffer", { fg = colors.color0 })

    hl(0, "Comment", { fg = colors.color8, italic = true })
    hl(0, "Constant", { fg = colors.color3 })
    hl(0, "String", { fg = colors.color2 })
    hl(0, "Character", { fg = colors.color2 })
    hl(0, "Number", { fg = colors.color3 })
    hl(0, "Boolean", { fg = colors.color3 })
    hl(0, "Identifier", { fg = colors.color4 })
    hl(0, "Function", { fg = colors.color4, bold = true })
    hl(0, "Statement", { fg = colors.color5, bold = true })
    hl(0, "Conditional", { fg = colors.color5 })
    hl(0, "Keyword", { fg = colors.color5 })
    hl(0, "Operator", { fg = colors.foreground })
    hl(0, "PreProc", { fg = colors.color6 })
    hl(0, "Type", { fg = colors.color3 })
    hl(0, "Special", { fg = colors.color6 })
    hl(0, "Underlined", { fg = colors.color4, underline = true })
    hl(0, "Todo", { fg = colors.background, bg = colors.color3, bold = true })
    hl(0, "Error", { fg = colors.color1, bold = true })
    hl(0, "ErrorMsg", { fg = colors.color1, bold = true })
    hl(0, "WarningMsg", { fg = colors.color3, bold = true })

    hl(0, "CursorLine", { bg = colors.color0 })
    hl(0, "CursorLineNr", { fg = colors.color3, bold = true })
    hl(0, "LineNr", { fg = colors.color8 })
    hl(0, "Visual", { bg = colors.color4 })
    hl(0, "Search", { fg = colors.background, bg = colors.color3 })
    hl(0, "IncSearch", { fg = colors.background, bg = colors.color9 })
    hl(0, "Pmenu", { fg = colors.foreground, bg = colors.color0 })
    hl(0, "PmenuSel", { fg = colors.background, bg = colors.color4 })
    hl(0, "StatusLine", { fg = colors.foreground, bg = colors.color0 })
    hl(0, "VertSplit", { fg = colors.color0 })
    hl(0, "DiffAdd", { fg = colors.color2 })
    hl(0, "DiffChange", { fg = colors.color3 })
    hl(0, "DiffDelete", { fg = colors.color1 })
else
    vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
end
