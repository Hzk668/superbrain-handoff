#!/usr/bin/env bash
# 超级大脑接入脚本 —— Linux / macOS / Git Bash
# 用法：bash tools/setup.sh [目录名，默认 my-kb]
set -u

OWNER="Hzk668"
REPO="-"
DIR="${1:-my-kb}"
TOKEN_FILE="${TOKEN_FILE:-$HOME/.config/github/token}"

say() { printf '\n== %s\n' "$*"; }
die() { printf '\n❌ %s\n' "$*"; exit 1; }

command -v git >/dev/null 2>&1 || die "没有 git，先安装 git 再重跑"
[ -f "$TOKEN_FILE" ] || die "找不到令牌文件：$TOKEN_FILE（把 PAT 写成一行放进这个文件）"

TOKEN=$(tr -d ' \r\n' < "$TOKEN_FILE")
[ ${#TOKEN} -ge 20 ] || die "令牌文件内容不对（长度不足 20），确认里面只有一行 PAT"

say "1/5 配置 git 身份"
git config --global user.name  "$OWNER"
git config --global user.email "$OWNER@users.noreply.github.com"
git config --global init.defaultBranch main
git config --global core.quotepath false
git config --global credential.helper store

say "2/5 测试连通性"
if ! git ls-remote --exit-code "https://github.com/$OWNER/$REPO.git" >/dev/null 2>&1; then
  if [ -n "${HTTPS_PROXY:-}" ]; then
    say "直连失败，改用环境里的 HTTPS_PROXY"
    git config --global http.proxy "$HTTPS_PROXY"
  else
    say "直连失败且没有代理变量，尝试本地代理 127.0.0.1:7897"
    git config --global http.proxy "http://127.0.0.1:7897"
  fi
fi

say "3/5 克隆 / 更新"
if [ -d "$DIR/.git" ]; then
  say "$DIR 已存在，直接更新"
  cd "$DIR" || die "进不去 $DIR"
  git pull --rebase || die "更新失败：查网络、代理、令牌权限"
else
  git clone "https://$OWNER:$TOKEN@github.com/$OWNER/$REPO.git" "$DIR" \
    || die "克隆失败：查网络、代理、令牌是否给了 Contents 读写"
  cd "$DIR" || die "进不去 $DIR"
  git remote set-url origin "https://github.com/$OWNER/$REPO.git"   # 摘掉 URL 里的令牌
fi

say "4/5 保存凭据（仅本机，权限 600）"
printf 'https://%s:%s@github.com\n' "$OWNER" "$TOKEN" > "$HOME/.git-credentials"
chmod 600 "$HOME/.git-credentials" 2>/dev/null || true

say "5/5 验证读写"
git fetch --all --quiet || die "读失败：令牌无效或已过期"
say "✅ 已接通：$(git rev-parse --short HEAD)  $(git log -1 --format=%s)"

cat <<'EOF'

下一步（不要跳）：
  1. 读 AGENTS.md
  2. 读 30-Resources/Skills/超级大脑知识库读写（knowledge-vault）技能.md
  3. 读 50-Me/00-我的档案.md 与 50-Me/01-目标与当前状态.md
  4. 在 00-Inbox/ 写 _握手.md，commit + push + pull 读回，通过才算接入完成
EOF
