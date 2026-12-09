# 超级大脑 · 入口手令

这个仓库**只放一份手令**，不放任何个人数据。它的作用是让任何一台电脑上的任何 Agent，都能读到「怎么接入我的知识库」。

## 怎么用

把下面这条链接甩给 Agent，或者把 [`HANDOFF.md`](HANDOFF.md) 全文复制给它：

```
https://raw.githubusercontent.com/Hzk668/superbrain-handoff/main/HANDOFF.md
```

一句话版：

> 读这个文件并严格照做：https://raw.githubusercontent.com/Hzk668/superbrain-handoff/main/HANDOFF.md

Agent 读完会自己完成：环境自检 → 配好 git → 用你给的令牌克隆私有仓库 → 读三份必读文件 → 写一篇握手笔记推上去验证。

## 仓库里有什么

| 文件 | 作用 |
|---|---|
| `HANDOFF.md` | 完整手令，跨电脑通用，OS 不限 |
| `tools/setup.sh` | Linux / macOS / Git Bash 一键接入 |
| `tools/setup.ps1` | Windows PowerShell 一键接入 |

## 脚本怎么跑

```bash
# macOS / Linux / Git Bash
curl -sO https://raw.githubusercontent.com/Hzk668/superbrain-handoff/main/tools/setup.sh
bash setup.sh
```

```powershell
# Windows
curl.exe -sO https://raw.githubusercontent.com/Hzk668/superbrain-handoff/main/tools/setup.ps1
powershell -ExecutionPolicy Bypass -File setup.ps1
```

脚本会先检查令牌文件在不在；没有会直接告诉你放哪，不会乱跑。

## 安全边界

- 这里**没有**令牌、没有客户信息、没有个人资料，全部是公开可读的操作说明。
- 真正的数据在私有仓库里，没有令牌打不开。
- 令牌只存本地 `~/.config/github/token`（Windows：`%USERPROFILE%\.config\github\token`），一台电脑一个，丢了单独吊销即可。
