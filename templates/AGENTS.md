# AGENTS.md

本项目采用**文档驱动（Doc-Driven）**与工程质量控制规范。所有参与本项目的 AI Agent 必须严格遵守以下约定：

## 1. 仓库边界与防乱建规则 (Repository Boundary & Cleanliness)

- **严禁随地大小便**：严禁在项目根目录或业务源码目录中散落 `PLAN.md`, `NOTES.md`, `TODO.md`, `temp/`, `plan/` 等临时文件。
- **文档统一收敛**：
  - 需求与设计提案归入 `docs/proposals/<slug>.md`
  - 架构决策记录 (ADR) 归入 `docs/decisions/<slug>.md`
  - 原始推演与排错工作记忆归入 `docs/sessions/<slug>.md`
  - 交付与验收手册归入 `docs/acceptance/<slug>.md`
- **代码结构整洁**：严禁为了单一修复随意增加无意义的抽象层、胶水层或重复冗余工具库（执行复杂度惩罚）。

## 2. 最短验证命令集 (Shortest Verification Commands)

AI 在修改代码后，必须优先执行本节定义的最短、最精准的检查与测试命令自测：

```sh
# 1. 静态语法与代码风格检查
npm run lint

# 2. 核心单元测试与类型检查
npm test

# 3. 容器/本地环境热重载与联调（按需）
docker compose restart app
```

## 3. 完成度状态阶梯 (Completion States)

AI 与人类协作时必须明确当前达到的完成度阶梯，严禁混淆概念：
1. `[Modified 本地改动]`：代码已编写完成，但尚未执行测试。
2. `[Tested 单测/检查通过]`：已通过本地最短单测与静态检查。
3. `[Deployed 容器/服务联调完成]`：已部署/更新至本地 Docker 容器或开发环境，且日志无报错。
4. `[Accepted 用户签字确认]`：用户已根据验收手册实操验证并明确回复“验收通过/LGTM”。
5. `[Pushed 提交与推送]`：代码已提交至 Git 并推送到远端仓库。

## 4. 部落知识库与历史踩坑 (Tribal Knowledge)

记录本项目独有的架构潜规则、兼容性陷阱与历史踩坑点：
- **[规则 1]**: 项目基础配置与环境约束。
- **[规则 2]**: 历史典型踩坑点与避坑规范。

## 5. 工作记忆与变更索引 (Session & Proposal Index)

| 日期 / ID | 类型 | 标题 / 议题 | 关联文档 | 状态 |
| :--- | :--- | :--- | :--- | :--- |
| YYYY-MM-DD | Init | 初始化项目文档体系与规范 | `docs/` | Accepted |
