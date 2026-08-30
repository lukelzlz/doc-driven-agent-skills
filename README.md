# 🛡️ Doc-Driven Agent Skills

> **文档驱动研发与 AI 工程质量控制 Skill 矩阵**  
> *基于老冯（冯若航 / pgsty）工程思想《如何验收 AI 拉出来的屎山？》与开源基础设施实战深度提炼*

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Antigravity](https://img.shields.io/badge/Agent-Antigravity%20%2F%20AGY-orange)](https://github.com/lukelzlz)
[![Status](https://img.shields.io/badge/PRD-Accepted-success)](#)

---

## 📖 背景与设计理念

> “AGI 机关枪发下来了，人人都能突突；但代码写得快，不等于软件做得好，更不等于半年以后还能维护。  
> Coding Agent 就像一个**失忆的天才**——业务能力顶级，但每天上班昨天的事全忘了。它能依靠的只有三样东西：**代码、测试和文档**。”  
> —— 老冯《如何验收 AI 拉出来的屎山？》

本项目旨在为 **Antigravity (AGY)** 及主流 Coding Agent 提供一套生产级的**文档驱动开发（Doc-Driven Development）与质量控制 Skill 矩阵**。

### 核心四大支柱

1. **📄 文档驱动 (Doc-Driven)**：文档是写代码前的输入与交付的第一等公民，而非事后补丁。
2. **⚔️ 对抗审查 (Adversarial Review)**：预设严苛的怀疑论者立场（Skeptic），对边界漏洞、退化风险与接口兼容性深度挑刺。
3. **💥 暴力测试 (Brute-Force Testing)**：70%~80% 的 Token 投入在 QC、边界压力测试与本地环境/容器联调上。
4. **⚖️ 复杂度惩罚 (Complexity Penalty)**：坚决杜绝过度设计、随意散落临时文件（防“随地大小便”）与滥用抽象。

---

## 🏛️ 双轨分级协作架构

针对真实开发场景，本体系采用**双轨分级治理**：

```mermaid
flowchart TD
    A[收到开发任务] --> B{任务规模判断}
    
    B -- "新项目接入 / 规范建立" --> C0["【历史挖掘与初始化】<br><b>/doc-init</b><br>扫描历史 Transcripts -> 提炼最短命令/避坑知识 -> 建立 AGENTS.md"]
    
    B -- "中大型需求 / 重构 / 架构变更" --> C["【重装甲文档驱动流水线】"]
    C --> C1["<b>/doc-spec</b>: 交互式对齐 (/grill-me) -> 产出 PRD提案 + ADR决策"]
    C1 --> C2["<b>/doc-review</b>: 经验驱动对抗审查 + 暴力测试 + 记忆沉淀"]
    C2 --> C3["<b>/doc-acceptance</b>: 生成自包含验收手册 + 用户签字门禁"]
    
    B -- "小 Bug / UI 微调 / 极简 Patch" --> D["【极速快修通道】"]
    D --> D1["<b>/doc-quickfix</b>: 零 PRD 负担 -> 最短命令自测 -> Docker 热重载 -> 1行索引同步 -> 提交推送"]
```

---

## 📦 5 个专职 Skill 矩阵清单

| Skill | 触发指令 / 关键词 | 核心职责与落地价值 |
| :--- | :--- | :--- |
| **`doc-init`** | `/doc-init`, `初始化文档体系`, `init docs`, `扫描历史会话` | **历史会话全量挖掘（Transcript Mining）**：自动检索项目历史对话，逆向提炼架构决策、踩坑避坑（部落知识）、最短验证命令集；创建标准 `docs/` 目录并生成宪法级根目录 `AGENTS.md`。 |
| **`doc-spec`** | `/doc-spec`, `/prd`, `需求对齐`, `架构决策` | **需求设计与架构决策**：通过 `/grill-me` 交互式对齐明确 Non-Goals 与边界；产出包含 User Stories 的 `docs/proposals/` 需求提案与记录 Why/取舍的 `docs/decisions/` ADR 决策记录；由人类审阅 User Story 拍板后开工。 |
| **`doc-review`** | `/doc-review`, `对抗审查`, `暴力测试`, `沉淀记忆` | **经验驱动审查与双层记忆沉淀**：结合 `AGENTS.md` 最短命令集与历史测试模式，执行 **Skeptic 红蓝对抗挑刺** 与 **复杂度惩罚**；生成暴力极端用例并联调本地 Docker/实时日志；质检通过后沉淀底层工作记忆至 `docs/sessions/` 并更新 `AGENTS.md`。 |
| **`doc-acceptance`** | `/doc-acceptance`, `生成验收手册`, `验收交付` | **验收手册生成与交付闭环**：生成自包含的 Step-by-Step 验收教程（`docs/acceptance/`）；在会话中提炼**一键复制的终端/容器验证命令与核验清单**；严格实施【用户验收门禁】，确认后辅助 Git Commit 与 Push 闭环。 |
| **`doc-quickfix`** | `/doc-quickfix`, `快速修复`, `修个小bug`, `微调` | **日常小修小补极速通道**：零 PRD/ADR 摩擦，直击根因修改，执行 `AGENTS.md` 最短单测/检查与本地 Docker 容器热更新，在 `AGENTS.md` 追加 1 行变更索引，秒级响应“更新docker”、“提交 推送”。 |

---

## 📂 标准目录与双层工作记忆规范

项目根目录下统一管理文档资产，彻底告别散落的临时 Markdown 文件：

```
<project-root>/
├── AGENTS.md               # [项目宪法 & 部落知识库 & 最短命令集 & Session索引]
└── docs/
    ├── proposals/          # [需求提案与 PRD]：PROPOSAL-XXX-title.md (含 User Stories、边界、状态: draft/accepted)
    ├── decisions/          # [架构决策记录 ADR]：ADR-XXX-title.md (选型背景、裁定方案、被否决方案与 Why)
    ├── sessions/           # [工作记忆原始记录]：SESSION-XXX-title.md / SESSION-HIST-XXX.md (底层思考与历史深坑归档)
    └── acceptance/         # [验收手册与交付指南]：ACCEPT-XXX-title.md (Step-by-Step、环境准备、验证命令)
```

### 完成度状态阶梯 (Completion States)

严格区分协作状态，杜绝混淆：
1. `[Modified 本地改动]`：代码编写完毕，尚未执行测试。
2. `[Tested 单测/检查通过]`：已通过本地最短单测与静态检查。
3. `[Deployed 容器/服务联调完成]`：已部署/更新至本地 Docker 或开发环境，且日志无报错。
4. `[Accepted 用户签字确认]`：用户已根据验收手册实操验证并明确回复“验收通过/LGTM”。
5. `[Pushed 提交与推送]`：代码已提交至 Git 并推送到远端仓库。

---

## 🚀 快速安装与配置

### 方式一：一键自动安装 (推荐)

克隆本仓库并运行安装脚本，自动将 Skill 部署到全局 Antigravity 配置目录（`~/.gemini/config/skills/`）：

```bash
git clone https://github.com/lukelzlz/doc-driven-agent-skills.git
cd doc-driven-agent-skills
./install.sh
```

### 方式二：手动复制

```bash
mkdir -p ~/.gemini/config/skills
cp -r skills/* ~/.gemini/config/skills/
```

---

## 💡 日常使用指南

### 1. 老项目或新项目初始化
在对话框中输入：
```text
/doc-init
```
> AI 将自动扫描本项目的历史会话 Transcripts，提取最短单测命令与历史避坑经验，生成 `AGENTS.md` 和 `docs/` 标准分层目录。

### 2. 接大需求 / 复杂重构
```text
/doc-spec 我们需要为用户模块增加无感 Token 刷新机制
```
> AI 将发起 `/grill-me` 交互式对齐，明确 Non-Goals 与边界，生成 `docs/proposals/PROPOSAL-001.md` 与 `docs/decisions/ADR-001.md`。你只需审阅里面的 **User Story** 即可拍板开工。

### 3. 代码开发后质检与记笔记
```text
/doc-review
```
> AI 以 Skeptic 视角对抗挑刺，执行单测与容器日志联调，自动将踩坑经验与原始思考归档至 `docs/sessions/` 并更新 `AGENTS.md`。

### 4. 验收与交付
```text
/doc-acceptance
```
> AI 生成自包含验收手册 `docs/acceptance/ACCEPT-001.md`，并在聊天窗提供一键复制的验证命令。等你实操验证并回复“验收通过”后，辅助执行 Git Commit 与 Push。

### 5. 日常小修小补
```text
/doc-quickfix 修复阅读器跨章翻页时的倒序定位异常
```
> AI 直击代码根因，自测并热重载本地 Docker 容器，仅在 `AGENTS.md` 追加 1 行索引。你只需回复“更新docker”或“提交 推送”即可秒级闭环。

---

## 📄 开源许可证

本项目基于 [MIT License](LICENSE) 开源。欢迎 Star、Fork 与提交 Pull Request！
