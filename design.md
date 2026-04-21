# 目标
实现一个使用AI将光标下英文词或选中区域英文翻译成中文的功能

# 语言
- lua5.1 

# 快捷键
- 提供接口，具体快捷键，配置文件里设置
- normal 模式和visual 模式使用同一个快捷键

# 基本功能

## 模式一：光标单词翻译
- 获取当前光标所在单词（expand('<cword>')）
- 调用 AI 翻译 API
- 返回翻译结果


## 模式二：选中区域翻译
- 支持 visual mode（v/V/CTRL-V）
- 获取选中内容
- 调用 AI 翻译


# 显示方式
## 浮窗
- 使用 nvim_open_win
- 自动换行
- <esc>关闭


# AI 接口设计
要求：
- 支持自定义 API endpoint
- 支持 API Key
- 默认兼容 OpenAI 风格接口

```lua
{
  api_url = "https://api.xiaomimimo.com/v1",
  api_key = "mimo-v2-flash",
  model = "gpt-4o-mini",
}
```

# Prompt 设计

- 翻译 prompt：

Translate the following text into Chinese. Only output the translation:

## 要求：
- 不要解释
- 不要额外内容

# 插件结构（Lua）
```
lua/
  translator/
    init.lua
    api.lua
    ui.lua
```

# 错误处理
- API 超时
- 返回为空
- 网络错误
- 显示友好提示
