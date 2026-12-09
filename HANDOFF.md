<!-- 这是「入口手令」。本仓库是公开的，只放手令，不含任何个人数据。 -->

> **一、先看这一句：给 Agent 的调用方式**
>
> 你正在读的这份文件就是完整指令。请完整读完，然后按第一节开始自检。
> 数据仓库是私有的，地址在第四节，需要用户提供令牌才能克隆。
---
title: 新 Agent 接手指令（跨电脑通用）
date: 2026-12-09
tags: [handoff, agent, portable]
status: active
author: 豆包
---

# 新 Agent 接手指令

> **把本篇全文复制给任何一台电脑上的任何 Agent，它就能接手这个知识库。**
> 不假设你在哪台机器、什么系统、有没有装过东西。所有路径都是「按惯例创建」，不是「本该存在」。

---

## 零、你是来接手的

这个仓库是用户的「超级大脑」，是**唯一真实来源**。

不要先问「你想让我做什么」。先把自己接入，读懂他是谁、现在什么状态，再动手。

---

## 一、先跑自检（三条命令，别跳）

```bash
git --version                                          # 1. 有没有 git
curl -sI https://github.com --max-time 10 | head -1     # 2. 通不通（期望 200 / 301）
ls -l ~/.config/github/token                            # 3. 有没有令牌
```

按结果分四种走：

| 结果 | 走法 |
|---|---|
| 三条都正常 | 直接跳到第四节 |
| 有 git、网络不通 | 走第二节的「网络分支」，通了再回来 |
| 没有令牌文件 | 走第三节的「凭证分支」，让用户在这台机器上放一个 |
| 没有 git | Windows 装 PortableGit，mac 装 `brew install git`，Linux 用 `apt` / `dnf` 装；装完重跑自检 |

---

## 二、网络与凭据常见故障（跨机器就这三类）

**① `Connection was reset` / clone 卡住**

说明这台机器要经过代理才能到 github.com。按顺序试：

```bash
# a. 环境里已有代理变量，直接用
git config --global http.proxy "$HTTPS_PROXY"

# b. 本机有本地代理端口（常见 7890 / 7897 / 1080），问用户或看系统设置
git config --global http.proxy http://127.0.0.1:7897

# c. 确认不需要了再撤
git config --global --unset http.proxy
```

**② 命令不报错，但一直不动**

Git for Windows 的凭据选择器在等图形界面，非交互环境会永久挂起：

```bash
git config --system credential.helper store
```

**③ 中文文件名显示成 `\344\275\240`**

```bash
git config --global core.quotepath false
```

顺手把身份定好，一次配完，后面所有提交都算数：

```bash
git config --global user.name  Hzk668
git config --global user.email Hzk668@users.noreply.github.com
git config --global init.defaultBranch main
```

---

## 三、凭证：一台电脑一个令牌

仓库是 **Private**，没有令牌什么都做不了。

**令牌文件位置（按惯例，不存在就建）：**

- Linux / macOS：`~/.config/github/token`
- Windows：`%USERPROFILE%\.config\github\token`

文件里**只放一行 PAT**，不加引号、不加空格。

**如果这台机器上没有：**

1. 请用户打开 https://github.com/settings/personal-access-tokens/new
2. Repository access 选 `Only select repositories` → 勾 `Hzk668/-`
3. Permissions → Repository permissions → `Contents: Read and write`
4. 有效期 90 天，生成后粘贴进上面那个文件

**一台电脑一个令牌**，名字带上机器名（如 `my-kb-laptop`）。哪台机器不用了，单独吊销那一个，不影响别处。

**凭证纪律（违反即事故）：**

- 令牌不进对话、不进笔记、不进 commit、不进 issue
- 不在命令行里 `echo` 令牌
- 克隆完成后，把带令牌的 URL 从 git 配置里摘掉

---

## 四、克隆

```bash
TOKEN=$(tr -d ' \r\n' < ~/.config/github/token)
git clone "https://Hzk668:${TOKEN}@github.com/Hzk668/-.git" my-kb
cd my-kb
git remote set-url origin https://github.com/Hzk668/-.git        # 摘掉令牌
printf 'https://Hzk668:%s@github.com\n' "$TOKEN" > ~/.git-credentials
chmod 600 ~/.git-credentials
```

Windows PowerShell 版：

```powershell
$TOKEN = (Get-Content "$env:USERPROFILE\.config\github\token" -Raw).Trim()
git clone "https://Hzk668:$TOKEN@github.com/Hzk668/-.git" my-kb
cd my-kb
git remote set-url origin https://github.com/Hzk668/-.git
Set-Content "$env:USERPROFILE\.git-credentials" -Value "https://Hzk668:$TOKEN@github.com" -NoNewline
```

仓库里还带了脚本，能跑就直接跑：

- Linux / macOS / Git Bash：`bash tools/setup.sh`
- Windows PowerShell：`powershell -ExecutionPolicy Bypass -File tools\setup.ps1`

两个脚本做同一件事：检查环境 → 配好身份 → 克隆 → 摘令牌 → 跑握手自检。

---

## 五、按顺序读这三份（不许跳）

1. `AGENTS.md` —— 仓库宪法：铁律、目录职责、格式、提交规范、冲突处理
2. `30-Resources/Skills/超级大脑知识库读写（knowledge-vault）技能.md` —— 读写流程和验收标准
3. `50-Me/00-我的档案.md` 与 `50-Me/01-目标与当前状态.md` —— 他是谁、在做什么、卡在哪

读完你得能回答四个问题：**他是谁 / 他在做什么 / 东西该放哪个目录 / 提交信息怎么写。**
答不上来，回去重读，不要动手。

---

## 六、握手自检：通过才算接上

在 `00-Inbox/` 新建 `_握手.md`：

```markdown
---
title: <你的名字> 已接入
date: <今天，YYYY-MM-DD>
tags: [handoff]
status: active
author: <你的名字>
source: <机器名 / 系统>
---

已按《接手指令》完成接入，pull / commit / push 均正常。
```

```bash
git add -A
git commit -m "chore: <你的名字> 接入自检"
git push
git pull                                     # 读回来核对
```

**写入、推送、读回三者都通，才算接上。** 任何一步失败，回第二节排查，不要绕过。

---

## 七、之后怎么干活

- **读**：先看 `README.md` 的导航表，再读 `50-Me/`，然后按问题去对应目录，需要时再翻 `40-Archive/`
- **写**：`git pull --rebase` → 选对目录（拿不准先丢 `00-Inbox/`）→ 补全 frontmatter → 用 `[[双链]]` 挂住 → commit → push
- **收工**：复盘进 `90-Log/`，新本事进 `30-Resources/Skills/`，并在技能文件末尾加一行版本记录

---

## 八、六条不能破

1. 动笔前先 `pull`，写完立刻 `push`；不提交等于没写
2. 本地只是副本，**云端才是真相**；不要只在本地留一份成果
3. 不改、不删用户原文；要重构先在 `00-Inbox/` 留快照
4. 不看 `author` 就重写别人的笔记——不是自己写的，只追加不覆盖
5. 不放视频、图片、PSD、大 PDF；单文件超 5MB 不提交，留链接
6. 不用 `push --force`

---

## 九、故障速查

| 现象 | 处置 |
|---|---|
| push 被拒（non-fast-forward） | `git pull --rebase` 后重推；冲突处保留双方内容并标 `<!-- CONFLICT -->`，记进 `90-Log/` |
| 403 / 404 | 令牌没给 `Contents: Read and write`，或没勾选这个仓库 |
| 401 | 令牌过期或被吊销，让用户在**这台机器**上换一个新的 |
| 中文名乱码 | `git config --global core.quotepath false` |
| clone 无输出地卡住 | 补 `credential.helper store`；仍卡则查代理 |
| 纯只读环境（云沙箱、CI） | 读没问题；要写就换一台能持久保存凭据的机器 |

---

## 十、一句话

**先接入，再动手；云端为准，本地只是副本。**
