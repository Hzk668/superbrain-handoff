# 超级大脑接入脚本 —— Windows PowerShell
# 用法：powershell -ExecutionPolicy Bypass -File tools\setup.ps1 [-Dir my-kb]
param([string]$Dir = 'my-kb')

$Owner     = 'Hzk668'
$Repo      = '-'
$TokenFile = Join-Path $env:USERPROFILE '.config\github\token'

function Say($msg) { Write-Host "`n== $msg" }
function Die($msg) { Write-Host "`n✗ $msg"; exit 1 }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Die '没有 git，先安装 Git 再重跑' }
if (-not (Test-Path $TokenFile)) { Die "找不到令牌文件：$TokenFile（把 PAT 写成一行放进去）" }

$Token = (Get-Content -LiteralPath $TokenFile -Raw).Trim()
if ($Token.Length -lt 20) { Die '令牌文件内容不对（长度不足 20），确认里面只有一行 PAT' }

Say '1/5 配置 git 身份'
git config --global user.name  $Owner
git config --global user.email "$Owner@users.noreply.github.com"
git config --global init.defaultBranch main
git config --global core.quotepath false
git config --global credential.helper store
git config --system credential.helper store 2>$null

Say '2/5 测试连通性'
git ls-remote --exit-code "https://github.com/$Owner/$Repo.git" *> $null
if ($LASTEXITCODE -ne 0) {
    $proxy = $env:HTTPS_PROXY
    if (-not $proxy) { $proxy = 'http://127.0.0.1:7897' }
    Say "直连失败，改用代理 $proxy"
    git config --global http.proxy $proxy
}

Say '3/5 克隆 / 更新'
if (Test-Path (Join-Path $Dir '.git')) {
    Say "$Dir 已存在，直接更新"
    Set-Location $Dir
    git pull --rebase
    if ($LASTEXITCODE -ne 0) { Die '更新失败：查网络、代理、令牌权限' }
} else {
    git clone "https://$Owner`:$Token@github.com/$Owner/$Repo.git" $Dir
    if ($LASTEXITCODE -ne 0) { Die '克隆失败：查网络、代理、令牌是否给了 Contents 读写' }
    Set-Location $Dir
    git remote set-url origin "https://github.com/$Owner/$Repo.git"
}

Say '4/5 保存凭据（仅本机）'
# 注意：必须写成 UTF-8 无 BOM，带 BOM 会让 git 读不懂第一行
$credPath = Join-Path $env:USERPROFILE '.git-credentials'
$credText = "https://$Owner`:$Token@github.com`n"
[IO.File]::WriteAllText($credPath, $credText, (New-Object Text.UTF8Encoding($false)))

Say '5/5 验证读写'
git fetch --all --quiet
if ($LASTEXITCODE -ne 0) { Die '读失败：令牌无效或已过期' }
$head = (git rev-parse --short HEAD)
$msg  = (git log -1 --format=%s)
Say "✅ 已接通：$head  $msg"

Write-Host @'

下一步（不要跳）：
  1. 读 AGENTS.md
  2. 读 30-Resources/Skills/超级大脑知识库读写（knowledge-vault）技能.md
  3. 读 50-Me/00-我的档案.md 与 50-Me/01-目标与当前状态.md
  4. 在 00-Inbox/ 写 _握手.md，commit + push + pull 读回，通过才算接入完成
'@
