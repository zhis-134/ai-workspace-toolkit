# 维护约定
先检查 git status、diff 与最新 docs/handoff，按需读 docs/requirements、ARCHITECTURE.md 和 docs/decisions。确认验收标准，最小兼容修改，禁止覆盖用户修改或提交秘密。重大变更先批准并写 ADR。
修复先写失败回归，运行 python scripts/check.py；报告全部失败、未测项，审查 diff。完成后更新需求、决策、Bug、计划和交接，使用 project-memory save 与 pack。无授权不提交、不推送。
