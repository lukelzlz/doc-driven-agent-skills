---
name: doc-review
description: >
  经验驱动对抗审查、暴力测试与工作记忆沉淀 SOP。结合项目历史测试经验与 AGENTS.md 最短命令集，
  执行红蓝对抗审查（Skeptic 挑刺 vs Defender 释疑）、自动化暴力边界测试、本地 Docker/服务联调验证，并实施复杂度惩罚。
  质检通过后，自动将完整推演与踩坑过程沉淀为 docs/sessions/SESSION-*.md（底层工作记忆），并同步增量更新根目录 AGENTS.md 索引与部落知识。
  触发关键词：/doc-review、对抗审查、代码质检、暴力测试、沉淀记忆、doc-review、session-sync、代码审查、复杂度惩罚。
---

# 经验驱动对抗审查、暴力测试与记忆沉淀 SOP (/doc-review)

> **老冯工程原则**：
> 1. **70%~80% 的 Token 应该花在 QC 和测试上**：写代码很快，但让代码真正稳定可靠靠的是穷举测试与对抗审查。
> 2. **对抗审查（Adversarial Review）**：预设挑刺者（Skeptic）立场，死磕边界条件、竞态、向下兼容性与架构退化。
> 3. **复杂度惩罚（Complexity Penalty）**：严惩过度设计、过度分工与随意引入的抽象层/胶水层。
> 4. **失忆天才的工作记忆治理**：代码只记录 What 和 How，文档记录 Why。完整原始思考存入 `docs/sessions/`，高层索引与踩坑经验更新进 `AGENTS.md`。

---

## 核心流程图

```mermaid
flowchart TD
    A[代码实现/修复完成] --> B[加载 AGENTS.md 最短命令集与历史测试模式]
    B --> C[阶段一：红蓝对抗审查 (Skeptic Audit)]
    C --> D{发现严重漏洞/复杂度超标?}
    D -- 是 --> E[就地重构精简 / 修复边界缺陷] --> C
    D -- 否 --> F[阶段二：暴力测试与环境联调]
    F --> G[执行最短单测/边界用例 + 容器更新/日志监控]
    G --> H{测试与日志是否全绿?}
    H -- 否 --> E
    H -- 是 --> I[阶段三：双层工作记忆沉淀]
    I --> J[生成 docs/sessions/SESSION-*.md]
    J --> K[增量更新根目录 AGENTS.md 索引与部落知识]
    K --> L[更新完成度阶梯: [Tested] / [Deployed]]
```

---

## 阶段一：红蓝对抗审查 (Skeptic Audit)

审查者 Agent 以**极为严苛的怀疑论者视角（Skeptic）**对当前 Diff 进行全方位挑刺：

### 1. 核心审查维度清单 (Checklist)
- [ ] **边界与异常边界**：空指针/None、数组越界、网络超时、格式畸形、并发竞态、重试风暴是否做了防御？
- [ ] **向下兼容性与退化 (Regression)**：是否破坏了既有 API/CLI 契约？老数据/配置是否能平滑迁移？
- [ ] **复杂度惩罚检查 (Anti-Bloat)**：
  - 是否新增了非必要的接口层、工厂模式或胶水代码？
  - 能用 10 行原生逻辑解决的，是否引入了上百行的繁琐模式？
  - 是否有未使用的变量、Dead Code 或随意散落的临时文件？
- [ ] **日志与可观测性**：关键路径是否有清晰的 Debug/Info 日志？错误日志是否携带了足够的上下文？

---

## 阶段二：经验驱动暴力测试与联调

参考 `AGENTS.md` 中记录的项目历史测试经验与习惯，选择最适配的验证路径：

### 1. 执行最短验证命令 (Shortest Commands)
- 读取 `AGENTS.md` 中的 `## 2. 最短验证命令集`。
- 自动运行单元测试、类型检查或 Lint。

### 2. 暴力生成边缘测试用例
- 构造极端用例：超大 Payload、超长字符串、并发请求、空值、非法字符等，验证系统的健壮性与错误吞咽表现。

### 3. 本地容器/服务联调（符合用户高频习惯）
- 若项目涉及 Docker/容器化服务（如用户常用于本地验证的 Docker 容器）：
  - 自动指导/执行容器镜像构建或热重载：`docker compose restart` / 更新容器。
  - 实时抓取并检查容器标准输出/错误日志（`docker logs --tail 100`），确认无 panic、500 或未捕获异常。

---

## 阶段三：双层工作记忆沉淀 (Working Memory)

代码质检通过后，必须立即完成两层知识沉淀，防止新会话失忆：

### 1. 底层原始记录：`docs/sessions/SESSION-<编号>-<slug>.md`

```markdown
---
id: SESSION-001
title: 修复 Token 刷新并发死锁与拦截器死循环
date: YYYY-MM-DD
author: Agent
tags: [auth, token, bugfix, deadlock]
---

# SESSION-001: 修复 Token 刷新并发死锁与拦截器死循环

## 1. 现象与排查推演 (Investigation & Analysis)
- **初始现象**：并发 5 个请求触发 401 时，前端陷入无限重试死循环，浏览器卡死。
- **排查过程**：通过抓包和日志分析，发现 refresh 接口自身的 401 也被拦截器捕获，导致递归调用自身。

## 2. 尝试过的无效方案 (Failed Attempts & Why)
- *尝试方案 1*：在请求头中加计数器。
  - *失败原因*：跨组件并发时无法共享计数器状态，且污染了 HTTP 规范协议。

## 3. 最终落地的正确解法 (Final Solution)
- 在拦截器前置校验 `config.url.includes('/auth/refresh')`，若为刷新接口本身报错则直接 throw 熔断，清空队列并跳转登录。

## 4. 沉淀的教训与部落知识 (Lessons Learned)
- 任何全局拦截器必须对自身调用的下游接口做白名单规避，否则极易形成递归闭环。
```

### 2. 高层索引与部落知识同步：更新根目录 `AGENTS.md`

将本次沉淀的规则与 Session 索引追加至 `AGENTS.md`：
- 在 `## 4. 部落知识库 (Tribal Knowledge)` 追加新提炼的避坑规则。
- 在 `## 5. 工作记忆与变更索引 (Session Index)` 新增一条记录：

```markdown
| YYYY-MM-DD | Fix | 修复 Token 刷新并发死锁 | `docs/sessions/SESSION-001-token-fix.md` | Tested/Deployed |
```

---

## 阶段四：状态汇报与衔接

审查与测试完成后，向用户输出：
1. **质检摘要**：红蓝审查结论、已消除的风险点、测试通过情况。
2. **当前完成度**：标记为 `[Tested 单测通过]` 或 `[Deployed 容器已更新]`。
3. **后续指引**：提示用户可执行 `/doc-acceptance` 生成验收手册进行实操签字验收。
