---
name: git-save
description: 把当前项目存档并推送到 Gitee（或其他 origin 远程仓库）。当用户说"存档""备份""推到 Gitee 上""存一下进度""git-save"时使用。
user-invocable: true
allowed-tools:
  - Read
  - Bash(git *)
  - Bash(ls *)
  - Bash(find *)
---

# /git-save —— 存档到 Gitee

**这是全局技能**，在任何项目里都能用。它把当前项目的改动提交并推送到远程仓库。

⚠️ **推送是撤不回来的外部动作**——东西一旦推上去，就算删掉，Gitee 的历史里也还留着。所以这个技能的第一要务不是"快"，是**别推错东西**。

---

## 第零步：先搞清楚这是什么仓库

```bash
git rev-parse --is-inside-work-tree    # 这是个 git 仓库吗
git remote get-url origin              # 有没有连远程
git rev-parse --abbrev-ref HEAD        # 现在在哪个分支
git status --short                     # 有什么改动
```

**任何一种情况都要停下来问用户，不要自己动手：**

| 情况 | 怎么办 |
|---|---|
| 不是 git 仓库 | **停下**。不要 `git init`——那是用户的决定。告诉他"这个文件夹还没连 Git，要不要我帮你建？" |
| 没有 origin | **停下**。不要自己加远程地址。告诉用户缺远程仓库，问他 Gitee 上的地址 |
| 改动是空的 | 一句话报"没有改动，不用存档"，结束 |

## 第一步：危险扫描（**这一步不能跳**）

`git add -A` 是"把一切都加进来"。项目里可能混有密码、截图或大文件。

**先列出待提交的文件，逐个检查：**

```bash
git status --porcelain
find . -path ./.git -prune -o -type f -size +5M -print   # 超过 5MB 的文件
```

**发现下面任何一类，立刻停下，把文件列给用户看，让他决定：**

| 危险信号 | 例子 |
|---|---|
| 密码 / 配置文件 | `.env`、`.env.local`、`config.secret.*` |
| 密钥 / 证书 | `*.key`、`*.pem`、`*.p12`、`id_rsa*` |
| 依赖目录 | `node_modules/`、`vendor/`、`__pycache__/`、`.venv/` |
| 单个大文件 | 超过 5MB（视频、安装包、数据库文件） |
| 打包成品 | `dist/`、`build/`、`*.exe`（除非用户明确要存档成品） |

**没有 `.gitignore` 的项目要特别小心**——`git add -A` 会把上面那些全加进去。先提醒用户。

## 第二步：提交

```bash
git add -- <已核对的文件路径>
git diff --cached --stat     # 确认一下到底加了什么
```

然后用**中文写一句人话**做提交说明，说清这次改了啥，别写"update"这种废话：

- 好：「新增打包功能：C 写启动器 + gcc 编译出 exe」
- 好：「修消消乐死局判定，补 6 项测试」
- 差：「更新」「修改」「一些改动」

提交说明格式：

```bash
git commit -m "$(cat <<'EOF'
新增打包功能：C 写启动器 + gcc 编译出 exe
EOF
)
```

## 第三步：推送

```bash
git push                    # 已有上游时
git push -u origin HEAD     # 第一次推这个分支时
```

**推送失败怎么办：**

| 报错里出现 | 原因 | 怎么办 |
|---|---|---|
| `Permission denied` / `Host key verification failed` | SSH 没配好 | 告诉用户要配 SSH 密钥，别自己乱改配置 |
| `rejected` / `non-fast-forward` | 远程有你本地没有的东西（换电脑改过） | **不要强推**（`--force` 会抹掉别人的东西）。先用 git fetch 核对差异，确认如何整合后再继续 |
| `could not resolve host` | 断网了 | 让用户检查网络 |

## 第四步：报告

短。固定这几行：

```
已存档，推到 Gitee 了。
分支：main
这次的说明：新增打包功能：C 写启动器 + gcc 编译出 exe
推上去的文件：5 个（CLAUDE.md、.gitignore、packaging/launcher.c ...）
没推的：dist/（在忽略名单里）
```

**要主动说清楚"哪些没推上去"** —— 用户最怕的是"我以为存了，其实没存"。

## 绝对不许做的事

- **不许 `git push --force`** —— 会抹掉远程上已有的东西，撤不回来
- **不许 `git reset --hard`** —— 会抹掉用户本地没提交的改动
- **不许自己 `git init` 或 `git remote add`** —— 建仓库、连远程是用户的决定
- **不许在扫描到密钥/密码后继续推** —— 先停下来问
- **不许把 `.git` 目录删掉重建** —— 会毁掉全部历史
