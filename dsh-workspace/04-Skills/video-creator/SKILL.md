---
name: video-creator
description: 用于科技短视频、真实软件演示、Remotion 视频制作、样片预览、质量检查、发布包和运营复盘。Use for topic, script, storyboard, assets, create, preview, review, render, publish-kit, analyze.
metadata:
  version: "1.0.1-dsh"
---
DSH 专用副本：默认工作区 E:/AI-WorkspaceDSH/07-AI-Videos，不写 Codex 的 E:/AI-Workspace。先读 01-Brand 和 02-Templates。编码时复用 remotion-best-practices 官方技能；不可用时查 https://www.remotion.dev/docs/agents/skills 。外部技能仅作技术参考。
1. topic 确认受众、平台和验证问题；script 输出中文口播；storyboard 逐段列时间、画面、证据；assets 对照 03-Assets 登记来源与授权。文案分镜未获批先停，样片授权不等于正片。
2. create 在 05-Projects 下新建唯一编号，复制模板源码、package.json 和锁文件，不复制缓存、成片或未授权素材；改用本期字幕和音频。装依赖、付费、外传前确认。真实界面需脱敏，模拟画面标注，测试结果需可核对。
3. preview 本地 npm.cmd run dev 或用本地 CLI still 输出关键帧；review 核对中文字体、对齐、节奏、音量、版权、模拟标识及平台 AI 披露要求。
4. render 用项目本地 remotion render index.jsx 合成名 新路径 --codec=h264；运行 python E:/AI-WorkspaceDSH/10-Tools/video-check.py 成片 秒数（1080x1920 30fps）。不得覆盖已审核版本。
5. publish-kit 汇总工程、MP4、封面、SRT、发布文案、授权表；绝不自动发布。analyze 仅按用户提供的真实指标每 5 至 10 条比较留存、完播、互动、收藏、净增粉和样本量，写下下一轮单变量实验。
