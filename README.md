# Windows AI 开发工具箱

在同一台电脑上换对话、把项目带去另一台电脑、给一段软件演示配字幕，分别需要哪些文件？这里把日常使用的工作台、交接脚本、技能和示例按任务放在一起。可单独取用。运行环境以 Windows 为主，Python 脚本需 3.11 或更高版本。

## 按任务选择

| 想做什么 | 打开这里 | 说明 |
| --- | --- | --- |
| 在新电脑准备工作台 | [部署指南](workspace/10-Tools/portable-v1/GUIDE.md) · [下载工作台包](https://github.com/zhis-134/ai-workspace-toolkit/releases/tag/v1.0.0) | 含两个技能、演示项目、视频模板和检查脚本 |
| 保存进度、打包、恢复 | [通用版](workspace/04-Skills/project-memory/SKILL.md) · [DSH 版](dsh-workspace/04-Skills/project-memory/SKILL.md) | 交接资料与白名单源码分开处理 |
| 检查空间、切换缓存、创建检查点 | [通用脚本](workspace/10-Tools) · [DSH 工作台](dsh-workspace/10-Tools/使用手册.md) | 两套默认工作根目录不同 |
| 检查 Git 提交并推送 | [git-save](skills/git-save/SKILL.md) | 先核对分支、远程地址和待上传文件 |
| 制作软件演示 | [视频技能](workspace/04-Skills/video-creator/SKILL.md) · [DSH 版](dsh-workspace/04-Skills/video-creator/SKILL.md) · [模板与样例](workspace/07-AI-Videos) | 30 fps 竖屏样例，附时长、音量、编码检查 |
| 把口播稿做成竖屏解说 | [配音和字幕](skills/ai-douyin-explain-video/SKILL.md) | 25 fps 的独立流程，在线配音会发送文稿，仅用已授权内容 |
| 给 DSH 配置手机访问 | [配置、验证和恢复](dsh-remote-access-kit/使用说明.md) | 需先有远程访问插件。只给可信设备配对 |
| 清理聊天记录或检查临时文件 | [独立清理工具仓库](https://github.com/zhis-134/dsh-workspace-chat-cleaner) · [Gitee](https://gitee.com/zyhg123223/dsh-workspace-chat-cleaner) | 只读预览后再处理，备份单独管理 |

更多例子见[开发工作流总清单](WORKFLOWS.md)。

## 最小示例

下载源码后进入仓库根目录。先运行演示项目的检查。第二条命令会在临时目录内模拟交接、阻止敏感样例并校验恢复结果。

```powershell
python -B -X utf8 workspace/01-Projects/pilot/scripts/check.py
python -B -X utf8 workspace/10-Tools/memory-test.py
```

要搭建新工作台，使用发行页的 AI-Workspace-Starter-v1.zip。解压后进入带有 install.py 的目录，用下面的命令预检。只有明确加上 --apply 才会安装。目标目录必须是新路径。安装包只含通用工作台，独立技能、DSH 版本和远程配置在源码目录中。

```powershell
python -B -X utf8 install.py "D:\AI-Workspace"
```

若要从源码重建该包，在新检出的仓库根目录执行以下两条命令。构建脚本拒绝覆盖已有包，验证脚本会创建临时用户目录、测试冲突保护并检查恢复文件。

```powershell
python -B -X utf8 workspace/10-Tools/portable-v1/build.py
python -B -X utf8 workspace/10-Tools/portable-v1/verify.py
```

## 使用边界

- 直接运行源码时，默认路径使用 E 盘示例。运行前核对工作根目录和输出位置。迁移包不加密，分享前逐项检查文件清单，不要放入凭证、聊天、真实客户数据和无关项目。
- 竖屏解说脚本需要 FFmpeg、字幕滤镜和中文字体。按顺序使用 img1、img2 等素材目录，每个目录只放对应的一张图。为每个视频使用新的输出目录，避免覆盖成片。在线配音与图片生成需要可用的第三方服务。
- 手机访问脚本仅适配说明中的 DSH 及插件版本。它将启用公网中继，空闲有效期默认长达 365 天。先了解风险，按需缩短或停用。不要共享配对码或配置文件。恢复配置后需另行核对设备授权。
- 已用本地样例验证项目交接、模拟配置恢复、两段视频字幕合成。未验证真实跨机恢复、在线配音、真实设备连接或生产环境兼容性。

## 许可

仓库自有代码与说明使用 [MIT 许可](LICENSE)。外部应用、插件、字体、语音服务和依赖分别遵循各自的许可及服务条款。仓库不分发这些第三方软件或账号。
