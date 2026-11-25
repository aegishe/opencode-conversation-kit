# update.ps1 —— opencode-conversation-kit 消费端更新脚本
# 用法：任务计划（登录时 + 每天定时）或 opencode 启动 wrapper 调用。
# 行为：3 天节流（距上次成功更新 < 3 天则跳过）→ git pull 库 → 把库 AGENTS.md 合并进全局 AGENTS.md 的标记块 → 复制 skills 到全局。

$ErrorActionPreference = 'SilentlyContinue'

$kitDir       = Join-Path $HOME '.config\opencode\opencode-conversation-kit'
$stampFile    = Join-Path $kitDir '.last-update'
$globalAgents = Join-Path $HOME '.config\opencode\AGENTS.md'
$kitAgents    = Join-Path $kitDir 'AGENTS.md'
$globalSkills = Join-Path $HOME '.config\opencode\skills'
$kitSkills    = Join-Path $kitDir 'skills'

$startMark = '<!-- opencode-conversation-kit:start -->'
$endMark   = '<!-- opencode-conversation-kit:end -->'
$utf8      = New-Object System.Text.UTF8Encoding($false)

# 1) 3 天节流：距上次成功更新 < 3 天则退出
$now = Get-Date
if (Test-Path $stampFile) {
    try {
        $last = [datetime]::Parse((Get-Content $stampFile -Raw).Trim())
        if (($now - $last).TotalDays -lt 3) { exit 0 }
    } catch {}
}

# 2) git pull（git 不存在或 pull 失败都不更新时间戳，下次再试）
$pullOk = $false
if (Get-Command git -ErrorAction SilentlyContinue) {
    if (Test-Path (Join-Path $kitDir '.git')) {
        git -C $kitDir pull --ff-only 2>$null
        $pullOk = ($LASTEXITCODE -eq 0)
    }
}
if (-not $pullOk) { exit 0 }

# 3) 把库 AGENTS.md 合并进全局 AGENTS.md 的标记块（标记外内容一律不动）
$kitContent = Get-Content $kitAgents -Raw -Encoding UTF8
$kitBlock   = $startMark + "`n" + $kitContent + "`n" + $endMark

if (Test-Path $globalAgents) { $global = Get-Content $globalAgents -Raw -Encoding UTF8 } else { $global = '' }

if ($global -and $global.Contains($startMark)) {
    $pattern = '(?s)' + [regex]::Escape($startMark) + '.*?' + [regex]::Escape($endMark)
    $global  = [regex]::Replace($global, $pattern, $kitBlock)
} else {
    if ($global -and -not $global.EndsWith("`n")) { $global += "`n" }
    $global += "`n" + $kitBlock + "`n"
}
[System.IO.File]::WriteAllText($globalAgents, $global, $utf8)

# 4) 复制 skills 到全局（只覆盖 kit 的两个，不碰其他 skill）
New-Item -ItemType Directory -Force -Path $globalSkills | Out-Null
foreach ($s in @('standard-search', 'use-tinyfish')) {
    $dst = Join-Path $globalSkills $s
    New-Item -ItemType Directory -Force -Path $dst | Out-Null
    Copy-Item -Path (Join-Path $kitSkills "$s\SKILL.md") -Destination $dst -Force
}

# 5) 更新时间戳
[System.IO.File]::WriteAllText($stampFile, $now.ToString('yyyy-MM-ddTHH:mm:ss'), $utf8)

exit 0
