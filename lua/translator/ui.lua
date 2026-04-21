local M = {}

local state = {
    winId = nil,
    bufId = nil,
}

local closeKeys = {
    "<Esc>",
    "<CR>",
    "<Space>",
    "<BS>",
    "<Tab>",
    "<Left>",
    "<Right>",
    "<Up>",
    "<Down>",
}

local function closeWindow()
    if state.winId and vim.api.nvim_win_is_valid(state.winId) then
        vim.api.nvim_win_close(state.winId, true)
    end

    state.winId = nil
    state.bufId = nil
end

local function getLines(text)
    local lines = vim.split(text, "\n", { plain = true })
    if #lines == 0 then
        return { "" }
    end

    return lines
end

local function appendSection(lines, title, text)
    table.insert(lines, title)

    for _, line in ipairs(getLines(text)) do
        table.insert(lines, line)
    end
end

local function mapCloseKeys(bufId)
    for charCode = 32, 126 do
        local key = string.char(charCode)
        vim.keymap.set("n", key, closeWindow, { buffer = bufId, silent = true, nowait = true })
    end

    for _, key in ipairs(closeKeys) do
        vim.keymap.set("n", key, closeWindow, { buffer = bufId, silent = true, nowait = true })
    end
end

function M.show(sourceText, translatedText, opts)
    closeWindow()

    local showSourceText = opts and opts.showSourceText
    local lines = {}

    if showSourceText then
        appendSection(lines, "原文：", sourceText)
        table.insert(lines, "")
        appendSection(lines, "译文：", translatedText)
    else
        lines = getLines(translatedText)
    end

    local width = math.max(20, math.floor(vim.o.columns * 0.4))
    local height = math.min(#lines, math.max(1, math.floor(vim.o.lines * 0.4)))

    local bufId = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(bufId, 0, -1, false, lines)
    vim.bo[bufId].bufhidden = "wipe"
    vim.bo[bufId].filetype = "markdown"
    vim.bo[bufId].modifiable = false

    local row = math.max(1, math.floor((vim.o.lines - height) / 2) - 1)
    local col = math.max(0, math.floor((vim.o.columns - width) / 2))

    local winId = vim.api.nvim_open_win(bufId, true, {
        relative = "editor",
        row = row,
        col = col,
        width = width,
        height = height,
        style = "minimal",
        border = "rounded",
        title = " 翻译 ",
        title_pos = "center",
    })

    vim.wo[winId].wrap = true
    vim.wo[winId].linebreak = true
    vim.wo[winId].cursorline = false

    mapCloseKeys(bufId)

    state.winId = winId
    state.bufId = bufId
end

return M
