local M = {}

local function joinUrl(baseUrl, path)
    if baseUrl:sub(-1) == "/" then
        return baseUrl:sub(1, -2) .. path
    end

    return baseUrl .. path
end

local function buildPrompt(prompt, text)
    return (prompt or "Translate the following text into Chinese. Only output the translation:\n\n{text}"):gsub("{text}", text)
end

local function extractError(body)
    if type(body) ~= "table" then
        return nil
    end

    if type(body.error) == "table" and type(body.error.message) == "string" then
        return body.error.message
    end

    return nil
end

local function extractContent(body)
    if type(body) ~= "table" then
        return nil
    end

    local choices = body.choices
    if type(choices) ~= "table" or type(choices[1]) ~= "table" then
        return nil
    end

    local message = choices[1].message
    if type(message) ~= "table" or type(message.content) ~= "string" then
        return nil
    end

    local content = vim.trim(message.content)
    if content == "" then
        return nil
    end

    return content
end

function M.translate(config, text, callback)
    local payload = {
        model = config.model,
        messages = {
            {
                role = "user",
                content = buildPrompt(config.prompt, text),
            },
        },
    }

    local body = vim.json.encode(payload)
    local url = joinUrl(config.apiUrl, "/chat/completions")
    local timeout = math.max(1, math.floor((config.timeout or 30000) / 1000))

    local cmd = {
        "curl",
        "-sS",
        "--fail-with-body",
        "--max-time",
        tostring(timeout),
        "-H",
        "Content-Type: application/json",
        "-H",
        "Authorization: Bearer " .. config.apiKey,
        "-d",
        body,
        url,
    }

    vim.system(cmd, { text = true }, function(result)
        vim.schedule(function()
            if result.code ~= 0 then
                local stderr = vim.trim(result.stderr or "")
                if stderr == "" then
                    stderr = "网络请求失败"
                end

                callback(nil, stderr)
                return
            end

            local ok, decoded = pcall(vim.json.decode, result.stdout or "")
            if not ok then
                callback(nil, "API 返回格式无效")
                return
            end

            local errorMessage = extractError(decoded)
            if errorMessage then
                callback(nil, errorMessage)
                return
            end

            local content = extractContent(decoded)
            if not content then
                callback(nil, "API 返回为空")
                return
            end

            callback(content, nil)
        end)
    end)
end

return M
