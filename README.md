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
    prompt = "将以下文本翻译成中文，只输出翻译结果. 如果只有一个单词，需要显示单词的常见词性，意思\n{text}",

})

vim.keymap.set({ "n", "x" }, "<space>df", function()
    require("translator").translate()
end, { desc = "翻译单词或选区" })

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
