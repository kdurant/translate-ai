local api = require("translator.api")
local ui = require("translator.ui")

local M = {}

local defaultConfig = {
    apiUrl = "https://api.openai.com/v1",
    apiKey = nil,
    model = "gpt-4o-mini",
    timeout = 30000,
    showSourceText = false,
    prompt = "Translate the following text into Chinese. Only output the translation:\n\n{text}",
}

local config = vim.deepcopy(defaultConfig)

local function notify(message, level)
    vim.notify(message, level or vim.log.levels.INFO, { title = "translator" })
end

local function normalizeConfig(opts)
    local normalized = vim.deepcopy(opts or {})

    if normalized.api_url and not normalized.apiUrl then
        normalized.apiUrl = normalized.api_url
    end

    if normalized.api_key and not normalized.apiKey then
        normalized.apiKey = normalized.api_key
    end

    return normalized
end

local function shouldUseVisualSelection(mode)
    if mode == "x" or mode == "v" then
        return true
    end

    local currentMode = vim.fn.mode()
    if currentMode == "v" or currentMode == "V" or currentMode == "\22" then
        return true
    end

    return false
end

local function getVisualSelection()
    local startPos, endPos, selMode

    local currentMode = vim.api.nvim_get_mode().mode
    if currentMode == "v" or currentMode == "V" or currentMode == "\22" then
        -- 通过 <cmd> 映射调用时仍处于可视模式，'< '> 尚未更新
        -- 使用 v 标记（选区锚点）和光标位置获取当前选区
        startPos = vim.fn.getpos("v")
        endPos = vim.fn.getpos(".")
        selMode = currentMode
    else
        -- 已退出可视模式，'< '> 标记已正确更新
        startPos = vim.fn.getpos("'<")
        endPos = vim.fn.getpos("'>")
        selMode = vim.fn.visualmode()
    end

    local startRow = startPos[2]
    local startCol = startPos[3]
    local endRow = endPos[2]
    local endCol = endPos[3]

    if startRow == 0 or endRow == 0 then
        return nil
    end

    if startRow > endRow or (startRow == endRow and startCol > endCol) then
        startRow, endRow = endRow, startRow
        startCol, endCol = endCol, startCol
    end

    local lines = vim.api.nvim_buf_get_lines(0, startRow - 1, endRow, false)
    if #lines == 0 then
        return nil
    end

    if selMode == "V" then
        return table.concat(lines, "\n")
    end

    if selMode == "\22" then
        local blockLines = {}
        for _, line in ipairs(lines) do
            table.insert(blockLines, string.sub(line, startCol, endCol))
        end

        return table.concat(blockLines, "\n")
    end

    local textLines = vim.api.nvim_buf_get_text(0, startRow - 1, startCol - 1, endRow - 1, endCol, {})
    if #textLines == 0 then
        return nil
    end

    return table.concat(textLines, "\n")
end

local function captureVisualSelection(mode)
    if not shouldUseVisualSelection(mode) then
        return nil
    end

    local visualText = getVisualSelection()

    if visualText == nil or vim.trim(visualText) == "" then
        return nil
    end

    return visualText
end

local function getWordUnderCursor()
    local word = vim.fn.expand("<cword>")
    if word == nil or word == "" then
        return nil
    end

    return word
end

local function getText(mode, selectedText)
    if selectedText and vim.trim(selectedText) ~= "" then
        return selectedText, nil
    end

    if shouldUseVisualSelection(mode) then
        local visualText = captureVisualSelection(mode)
        if visualText then
            return visualText, nil
        end

        return nil, "选区为空"
    end

    local word = getWordUnderCursor()
    if word then
        return word, nil
    end

    return nil, "光标下没有可翻译内容"
end

function M.setup(opts)
    config = vim.tbl_deep_extend("force", vim.deepcopy(defaultConfig), normalizeConfig(opts))
end

function M.translate(mode)
    if not config.apiUrl or config.apiUrl == "" then
        notify("未配置 apiUrl", vim.log.levels.ERROR)
        return
    end

    if not config.apiKey or config.apiKey == "" then
        notify("未配置 apiKey", vim.log.levels.ERROR)
        return
    end

    local actualMode = mode
    if actualMode == nil then
        actualMode = "n"
    end

    local selectedText = captureVisualSelection(actualMode)
    local text, errorMessage = getText(actualMode, selectedText)
    if not text then
        notify(errorMessage, vim.log.levels.WARN)
        return
    end

    api.translate(config, text, function(result, apiError)
        if apiError then
            notify(apiError, vim.log.levels.ERROR)
            return
        end

        ui.show(text, result, {
            showSourceText = config.showSourceText,
        })
    end)
end

return M
