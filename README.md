# translate-ai

使用 AI 将光标下英文单词或可视模式选中内容翻译成中文，并通过浮窗展示结果。

## 安装后配置

```lua
require("translator").setup({
    api_url = "https://api.openai.com/v1",
    api_key = os.getenv("OPENAI_API_KEY"),
    model = "gpt-4o-mini",
    timeout = 30000,
    show_source_text = false,
})

vim.keymap.set("n", "<leader>tr", function()
    require("translator").translate("n")
end, { desc = "翻译光标单词" })

vim.keymap.set("x", "<leader>tr", function()
    require("translator").translate("x")
end, { desc = "翻译选区" })

-- 如果你的映射会先退出 visual，再调用函数，也可以这样写
vim.keymap.set("x", "<leader>tr", function()
    vim.schedule(function()
        require("translator").translate("x")
    end)
end, { desc = "翻译选区" })
```

## 行为

- normal 模式下翻译光标所在单词
- visual 模式下翻译选中内容
- 结果显示在浮窗中
- 在浮窗中按任意键关闭

## 配置项

- `api_url`: OpenAI 兼容接口地址，默认 `https://api.openai.com/v1`
- `api_key`: API 密钥，必填
- `model`: 模型名，默认 `gpt-4o-mini`
- `timeout`: 请求超时，单位毫秒，默认 `30000`
- `show_source_text`: 是否在浮窗中显示原文，默认 `false`
