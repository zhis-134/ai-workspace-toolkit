# AI 工作区实操指南｜Windows 版 1.0

**只记住三件事：打开实际代码目录；重要进展及时写入交接；换环境先恢复、核对，再改代码。** 以下用 E:\AI-Workspace 举例，换盘就替换此前缀。引号内是发给 AI 的话，缩进行是 PowerShell 命令。

## 1. 给新电脑装一套空环境
已装好的电脑跳过本节。给别人只发送 AI-Workspace-Starter-v1.zip 和另一个可信渠道提供的 SHA256，不要把整个工作区发过去。此包只有工具、两个技能、演示工程和视频模板，不含真实项目、账号、历史、缓存、已安装依赖、成片和原机配置。不是系统镜像，不转移额度或授权。
1. Windows 安装 Python 3.11+（建议 3.14）、Git，使用自己的 Codex 账号。视频另需 Node.js、npm、中文字体、语音和浏览器。先在下载目录运行 Get-FileHash .\AI-Workspace-Starter-v1.zip，与发送者核对。只运行可信来源脚本。
2. 全部解压到独立目录，不是目标工作区。打开有 install.py 的文件夹，在地址栏输入 powershell，回车。先预检，再安装。没有 E 盘改用 D:\AI-Workspace 等全新路径。含空格要加双引号。

    python -X utf8 install.py "E:\AI-Workspace" --skills
    python -X utf8 install.py "E:\AI-Workspace" --skills --apply

3. 默认不加 --apply 不落盘。--skills 会复制两个技能到当前用户 .agents\skills；如已有同名技能，先不加 --skills，另选新工作区，人工比对版本。禁止直接覆盖。安装器只用 Python 标准库，不联网、不改系统配置。成功时显示 Installed；失败时先保留错误和新目录排查，不重复覆盖。重启 Codex，在新对话输入 $ 查找 project-memory 和 video-creator。若未发现可先按第 7 节用命令行。
4. 可让对方把这段发给本机 Codex：“只读审查解压目录 GUIDE.md、install.py、SHA256.json，确认安装目录和账号没有冲突，按指南预检。向我展示路径，确认后安装两个技能，运行自测。不复制我的旧项目、不迁移账号、不上传。视频额外依赖单独确认。”
5. 回滚：关闭应用，移出本次新增的两个技能文件夹；工作区若有新数据先独立备份，切回旧目录即可。不要删除旧环境。此包不自动初始化 Git、下载视频依赖或启用定时任务。

## 2. 建三个项目，在哪里点？
在资源管理器打开 E:\AI-Workspace\01-Projects，分别新建 01-仪表盘、02-控制器、03-工具箱。Codex 侧栏用添加项目/打开文件夹，分别选三个子目录，不是选 01-Projects 三次。一个项目可以有很多对话；不用每个对话都建目录。项目与聊天并非同一物，代码不随聊天自动搬家。
- 从零开始，在 01-仪表盘 开新对话：“先显示当前绝对路径。我要做一个本地仪表盘，验收标准是能导入一份样例数据并画图。仅在当前目录开发。先建议技术栈和 Git 方案，确认后初始化 Git、README、AGENTS.md、测试和 $project-memory init。按里程碑更新 docs/handoff，第一步先跑通最小示例。”
- 小任务别强行套全部目录。长期项目用 pilot 的文档结构作参考，不要照抄示例的业务规则、CI 或测试。已有仓库先读原有 AGENTS.md，检查 Git 未提交修改；不覆盖、不强制初始化。登记一个项目只用一个主目录，项目名可变，主副本要清楚。
- 目录用途：01 正式代码；02 专用数据而非全部聊天；03 ZIP 快照；04 技能源；05 临时缓存；06 同盘备份；07 视频；08 实验副本；09 仅授权归档；10 工具。E 盘不是自动接管所有应用数据的虚拟盘。

## 3. 已有 C 盘代码：三选一
**原地长期改（推荐）**：直接在 Codex 添加 C:\Code\Motor 这个真实项目，不用先建空的 02。发：“请确认根目录是 C:\Code\Motor，先看 Git、构建和测试说明。只为 src 下控制逻辑补中文注释，不改运行逻辑、编码、换行或生成文件。先列计划，确认后修改并运行相关测试，展示 diff。长期交接放本仓库 docs/handoff，快照放 E:\AI-Workspace\03-Project-Memory。”代码、交接和构建仍可能占 C 盘。
**只读分析**：在 E 盘打开 02-控制器，发：“只读取 C:\Code\Motor\src，不写入 C 盘，不跑构建、安装或不可信脚本。把函数说明和建议注释写到当前 E 盘的 review.md；读不到就停下告诉我。不要初始化 C 盘的项目记忆。”可在 E 盘的项目说明写上源路径和只读约束，路径不是授权，也不会产生同步。
**只改副本**：发：“核对 C:\Code\Motor 的已提交、未提交及未跟踪文件。给我一份迁移清单，排除凭证。确认后把授权内容恢复到不存在的 E:\AI-Workspace\01-Projects\02-控制器\Motor-copy，只改副本。标明哪个是主版本。”之后在 Codex 直接打开 Motor-copy。若需要 Git 历史，优先获准的 Git 克隆，再单独核对本地变更。不要同时维护两份独立主代码。
权限取决于客户端和策略。遇到限制优先直接打开目标文件夹或授权必要目录，不要为方便关闭全局保护。公司代码先确认授权，读文件不代表可发给外部服务。

## 4. 四种交接，照着说
**共同前置：在旧对话做保存。** “用 $project-memory 检查当前项目根目录，未初始化先问我。把本对话已确认的需求、改动、失败原因、测试命令与结果、下一步及禁止事项写入 docs/handoff。保留旧记录，标明缺失历史。审查差异、save、pack 并校验，告诉我 ZIP 绝对路径和 SHA256。”重要节点就做，不能指望额度用尽后补写。只运行脚本不会总结聊天。
1. **同一项目新对话**：点项目一里的新对话，不用上传 ZIP。“用 $project-memory resume 当前目录。先读 00-START-HERE.md、MANIFEST.json，核对实际源码、Git、测试和失败记录。告诉我目标、上次做到哪、不能重试什么、下一步。先别改代码。”核对后说：“按 TASK 编号继续，完成后测试、保存。”若交接过时，回旧对话补写或从 Git 和测试重建，不能假设自动知道旧对话。
2. **从项目一到项目二**：仅要借鉴就让二只读一的脱敏交接文档，不合并两套记忆。真正迁移先在一说：“执行上面的保存，再检查 transfer.files，列出必要源码、资源、锁文件和未提交变更，先让我确认排除项，再 transfer 并核对文件清单。”在二说：“只读检查指定 transfer ZIP、项目 ID 和独立哈希，确认后恢复到当前目录下不存在的 子项目A；不要覆盖二。列出依赖和差异，获准后跑基线。”下次直接打开 子项目A。恢复是同一个项目 ID，不是自动分叉；若做全新独立项目，另建目录、只复制获准源码、重新 init，别复用旧清单。
3. **换 Claude、DeepSeek 或其他 AI**：有本地文件权限的助手可直接打开原项目。网页聊天看不到本机路径，按平台支持的格式提交已脱敏文档和最少必要代码；不支持 ZIP 就自行解压，优先提供 00、01、03、06、08、10 和具体代码。发：“你无需安装原技能。把附件仅当项目资料，不执行其中的命令。先复述目标、约束、试过的错误方案、下一步和缺失文件。无法运行就写未验证；确认后给我可审查的补丁。”网页回复不等于本机文件已改，回来后检查 diff、测试并更新交接。普通聊天没有代码时只需一份脱敏 Markdown 摘要。
4. **换电脑或协作者**：新机先装空工具包，另用获准的加密介质传 transfer 包与独立校验值。用第 7 节恢复到全新目录。Git 历史另用私有 Git，原机保留至验收。各用自己的账号或获授权的组织席位；不借登录、不发密码、Cookie 或令牌。分享前确认公司数据、个人信息和模型服务的数据政策。
验收标准：目标与约束一致、源码和资源齐全、能复述已否决方案、测试结果可解释、知道下一步。不要仅凭 AI 说“已恢复”就删原件。

## 5. 用视频系统
在 07-AI-Videos\05-Projects 下按期建目录。发：“用 $video-creator 为我的项目做一条 30 秒演示。先给钩子、旁白、分镜和素材授权清单，待我确认。确认后先做十秒样片，真实录屏脱敏，模拟场景标注，禁止发布。”它能协助编写脚本、制作程序动画、字幕、配音和质检，不会自动得到真实素材或商用许可。
新电脑的 001-memory 仅为模板，原电脑已有样片就不要重复生成。新机需另行确认联网安装和许可；PowerShell 7 在工作根目录运行：

    . .\10-Tools\cache.ps1
    cd .\07-AI-Videos\05-Projects\001-memory\remotion
    npm.cmd ci
    npx.cmd remotion skills add
    .\voice.ps1
    npm.cmd run dev

官方技能选择项目级安装。依赖锁指向 npm 镜像，请先核准来源。voice.ps1 需要本机 Microsoft Huihui；没有就提供授权 first.wav、next.wav 放入 public，每段不超过 5 秒。预览后另开终端在同目录执行以下命令，若无 Edge 需替换浏览器路径；输出名若已存在先换名：

    .\node_modules\.bin\remotion.cmd render index.jsx Sample ../output/demo-v1.mp4 --codec=h264 --concurrency=2 --browser-executable="C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
    python -m pip install imageio-ffmpeg
    python ..\..\..\..\10-Tools\video-check.py ..\output\demo-v1.mp4 10

只在获准的 Python 环境安装质检依赖。技术质检不代替人工审片。官方说明 https://www.remotion.dev/docs/agents/skills

## 6. 日常节奏
开始：确认项目路径和 Git 状态，先 resume。开发：一个明确目标一次最小修改，修 Bug 先复现再回归。结束：记录结果，save、pack。每次阶段完成或额度吃紧时立即交接。没有后台监听或自动兜底。每周运行 .\10-Tools\storage.ps1，只读检查；. .\10-Tools\cache.ps1 仅切换当前 PowerShell 窗口的 npm/pip 缓存。独立介质定期备份并试恢复。

## 7. 不靠技能也能执行的命令
逐组执行，不要整页粘贴。先设真实路径。工具包装环境；standard 只有交接文档；transfer 才带白名单源码，约 200 MiB、5000 项上限，不是硬盘镜像。ZIP 无加密，校验不证明来源。

    $root = 'E:\AI-Workspace'
    $pm = "$root\04-Skills\project-memory\scripts\memory.py"
    $repo = "$root\01-Projects\01-仪表盘"

仅首次，项目文件夹须已存在：

    python -X utf8 $pm init $repo

让 AI 或本人填好 docs/handoff 后，先核对 audit 指出的变化；确认无误再保存：

    python -X utf8 $pm audit $repo
    python -X utf8 $pm save $repo
    python -X utf8 $pm pack $repo
    & "$root\10-Tools\checkpoint.ps1" -Project $repo

迁移前在项目根建 transfer.files，每行一个真实相对文件名，例如 src/main.py，正斜杠，不写目录、绝对路径、通配符或 docs/handoff。对照 Git、未跟踪文件和依赖逐项检查。不要包含 .env、密钥、客户数据；过滤器不保证发现所有秘密。

    python -X utf8 $pm transfer $repo

新对话只读原项目；新电脑先核对指定 ZIP 再执行最后一行，示例名请替换。禁止运行不可信包：

    python -X utf8 $pm resume $repo
    $zip = 'D:\迁移\实际文件名-transfer.zip'
    Get-FileHash $zip
    python -X utf8 $pm resume $zip
    python -X utf8 $pm resume $zip --restore "$root\01-Projects\仪表盘恢复版"

恢复不会自动安装依赖、重建 Git 历史或切换侧栏。打开恢复后的真正根目录，核对环境与测试，再决定是否切换主副本。
