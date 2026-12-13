# opencode-conversation-kit

opencode 的**对话规则 + 搜索增强包**。零依赖起步：opencode 自带 `websearch` 就能跑；TinyFish 是可选的中文增强。

## 包里有什么

| 内容 | 作用 |
|---|---|
| `AGENTS.md` | 对话规则：9 条表达习惯 + 被动查证（核心，装进全局 AGENTS.md 的标记块） |
| `skills/standard-search` | 检索纪律：事实核查 vs 广度覆盖先分流、四类扇出／五路广度模板、命中必开正文、追引文、口径缺席、"未找到"判定（工具无关） |
| `skills/use-tinyfish` | TinyFish 后端手册（可选，只有配了 TinyFish 才看） |
| `update.ps1` | 消费端自动更新：3 天节流 + git pull + 合并进全局 |

## 安装（一次性）

1. clone 到固定位置：

   ```powershell
   git clone <本库地址> $HOME\.config\opencode\opencode-conversation-kit
   ```

2. 跑一次更新脚本（首次会把 AGENTS.md 合并进全局、复制 skills）：

   ```powershell
   powershell -ExecutionPolicy Bypass -File $HOME\.config\opencode\opencode-conversation-kit\update.ps1
   ```

3. 之后全靠 `update.ps1` 自动更新，不用再手动。

## 自动更新

`update.ps1` 的行为：

- **3 天节流**：距上次成功更新 < 3 天直接跳过；
- `git pull --ff-only` 拉最新（pull 失败不记时间戳，下次再试）；
- 把库的 `AGENTS.md` 合并进 `~/.config/opencode/AGENTS.md` 的 `<!-- opencode-conversation-kit:start -->` / `<!-- opencode-conversation-kit:end -->` 标记块，**标记外你已有的内容一律不动**；
- 复制两个 skill 到 `~/.config/opencode/skills/`。

触发方式二选一：

- **任务计划**：登录时 + 每天定时各跑一次（脚本内已节流，多余调用自动跳过）；
- **wrapper**：写个 `opencode.bat`，先调 `update.ps1` 再 `opencode`，用它启动 opencode。

## 搜索能力：零配置 vs TinyFish

**零配置**：opencode 较新版本自带 `websearch` provider，装完 kit 直接能搜。
**TinyFish（可选）**：中文长尾召回更好，需要一把免费 key（到 tinyfish.ai 注册，搜索/抓取免费）。

### 方案 A：内置 websearch provider（较新 opencode）

```jsonc
{
  "websearch": { "provider": "tinyfish" }
}
```

前提：环境变量 `TINYFISH_API_KEY` 已设，并重开终端。

### 方案 B：tinyfish-mcp（参数更全，能传 language:zh）

```powershell
opencode mcp add tinyfish-search --global --env TINYFISH_API_KEY="{env:TINYFISH_API_KEY}" -- npx -y tinyfish-mcp
```

两种方案都用 `TINYFISH_API_KEY`，skill 对两种工具名都兼容。

## 常见坑

| 现象 | 处理 |
|---|---|
| 全局 AGENTS.md 里没出现 kit 规则 | 手动跑一次 update.ps1；确认全局 AGENTS.md 有标记块 |
| skill 列表里没有 standard-search | `SKILL.md` 全大写、frontmatter 的 name 和目录名一致、opencode 版本够新 |
| 搜不出东西 | 自带 websearch 没开 → 用 TinyFish 方案 A/B；或 opencode 版本太旧 |
| update.ps1 报 git 错误 | 确认 git 已装、仓库已 clone 到指定路径 |
