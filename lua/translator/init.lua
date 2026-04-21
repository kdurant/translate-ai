local api = require("translator.api")
local ui = require("translator.ui")

local M = {}

local defaultConfig = {
    apiUrl = "https://api.openai.com/v1",
    apiKey = nil,
    model = "gpt-4o-mini",
    timeout = 30000,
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

local function getVisualSelection()
    local startPos = vim.fn.getpos("'<")
    local endPos = vim.fn.getpos("'>")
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

    local mode = vim.fn.visualmode()
    local lines = vim.api.nvim_buf_get_lines(0, startRow - 1, endRow, false)
    if #lines == 0 then
        return nil
    end

    if mode == "V" then
        return table.concat(lines, "\n")
    end

    lines[1] = string.sub(lines[1], startCol)
    lines[#lines] = string.sub(lines[#lines], 1, endCol)

    return table.concat(lines, "\n")
end

local function getWordUnderCursor()
    local word = vim.fn.expand("<cword>")
    if word == nil or word == "" then
        return nil
    end

    return word
end

local function getText()
    local visualText = getVisualSelection()
    if visualText and vim.trim(visualText) ~= "" then
        return visualText, nil
    end

    local word = getWordUnderCursor()
    if word then
        return word, nil
    end

    return nil, "没有可翻译内容"
end

function M.setup(opts)
    config = vim.tbl_deep_extend("force", vim.deepcopy(defaultConfig), normalizeConfig(opts))
end

function M.translate()
    if not config.apiUrl or config.apiUrl == "" then
        notify("未配置 apiUrl", vim.log.levels.ERROR)
        return
    end

    if not config.apiKey or config.apiKey == "" then
        notify("未配置 apiKey", vim.log.levels.ERROR)
        return
    end

    local text, errorMessage = getText()
    if not text then
        notify(errorMessage, vim.log.levels.WARN)
        return
    end

    api.translate(config, text, function(result, apiError)
        if apiError then
            notify(apiError, vim.log.levels.ERROR)
            return
        end

        ui.show(result)
    end)
end

return M
