---
name: doc-spec
description: >
  需求设计与架构决策 SOP。将用户的愿望/需求转化为结构化的 PRD 提案与 ADR 架构决策记录。
  通过 /grill-me 式交互对齐明确边界、非目标（Non-Goals）、异常处理、核心 User Stories 与技术选型 Why/Trade-offs。
  产出 docs/proposals/PROPOSAL-*.md 与 docs/decisions/ADR-*.md，并由用户确认 User Stories 后才允许开工。
  触发关键词：/doc-spec、/prd、需求对齐、设计需求、制定方案、撰写PRD、架构决策、doc-spec、写提案、许愿对齐。
---

# 需求设计与架构决策 SOP (/doc-spec)

> **老冯工程原则**：
> 1. **愿望许清楚，Agent 才能一口气跑几天**：糊里糊涂开工纯粹是看运气抽卡。能提前拍板的设计绝不拖到编码期。
> 2. **人类必须介入审阅**：你可以不读代码，但不能不读需求文档；至少要读里面的 **User Story（用户故事）**。
> 3. **明确 Non-Goals 与边界**：大幅缩减 AI 的搜索空间，杜绝实现已被否决的方案。

---

## 核心流程图

```mermaid
flowchart TD
    A[用户提出新功能/重构/重大变更需求] --> B[主代理只读探查现有代码与 AGENTS.md]
    B --> C[/grill-me 结构化交互对齐]
    C --> D{关键决策是否收敛?}
    D -- 否 (存在歧义/多选型) --> C
    D -- 是 --> E[生成 docs/proposals/PROPOSAL-*.md]
    E --> F[生成 docs/decisions/ADR-*.md (若涉及关键选型/Why)]
    F --> G[向用户呈现 User Stories 与核心决策摘要]
    G --> H{用户审阅 User Story 是否通过?}
    H -- 调整需求 --> C
    H -- 确认通过 (Accepted) --> I[标记状态为 Accepted，进入开发阶段]
```

---

## 阶段一：代码探查与上下文加载

1. **阅读根目录 `AGENTS.md`**：获取项目边界契约、现有架构布局与历史部落知识。
2. **只读检索相关源码**：使用 `grep_search`, `find_by_name`, `view_file` 定位受影响的模块与接口，明确改动波及面与依赖关系。
3. **严禁在未对齐前直接改写代码**。

---

## 阶段二：`/grill-me` 交互式对齐 (锁定边界与决策)

使用结构化提问（如 `ask_question` 工具或高信息量问答）向用户逐项确认以下关键维度：

1. **核心场景与用户故事 (User Stories)**：
   - 谁是使用者（人类终端用户 / 外部系统 API / 其他 Agent）？
   - 输入是什么？期望的确定性输出是什么？
2. **明确 Non-Goals（非目标与不做的事）**：
   - 本次迭代坚决不碰、不做、不引入的内容（防止 AI 自动发散与过度设计）。
3. **架构选型与权衡 (Trade-offs)**：
   - 方案 A（如复用现有组件） vs 方案 B（引入新依赖/重构）：推荐理由与风险点。
4. **异常与边缘边界 (Edge Cases)**：
   - 超时、并发冲突、网络中断、数据为空时的降级处理。

---

## 阶段三：规范文档产出与沉淀

在项目根目录下生成标准化文档（编号自增，如 `001`, `002`）：

### 1. 需求提案文件：`docs/proposals/PROPOSAL-<编号>-<slug>.md`

```markdown
---
id: PROPOSAL-001
title: 用户 Token 自动无感刷新机制
status: draft # draft | review | accepted | implemented | rejected
author: Agent & User
date: YYYY-MM-DD
---

# PROPOSAL-001: 用户 Token 自动无感刷新机制

## 1. 业务背景与问题痛点
当前用户在长时间操作时，JWT 过期会导致直接 401 弹窗并丢失未保存的表单数据。

## 2. 目标与非目标 (Goals & Non-Goals)
- **Goals**：
  - 在 Token 过期前 5 分钟内发起静默换票。
  - 请求拦截器并发去重，保证只发起一次 refresh 请求。
- **Non-Goals**：
  - 本次不重构整个 Auth 鉴权中间件。
  - 不修改后端 Session 存储结构。

## 3. 核心用户故事 (User Stories)
- **Story 1（正常换票）**：作为登录用户，在 Token 临近过期时点击“保存”，系统在后台自动刷新 Token 并成功完成保存，用户无感知。
- **Story 2（并发拦截）**：作为用户，同时触发 5 个并发请求时，拦截器挂起后续请求，等待单个 refresh 请求成功后按序重放，避免并发 401。
- **Story 3（彻底失效）**：当 Refresh Token 也过期或被拉黑时，安全清空本地状态并平滑重定向到登录页，并给出友好提示。

## 4. 验收基准 (Acceptance Criteria)
- [ ] 单测覆盖：模拟并发 10 个请求时仅产生 1 次 `/api/refresh` 调用。
- [ ] 本地容器/Docker 联调通过，网络日志清晰可见换票过程。
```

### 2. 架构决策记录：`docs/decisions/ADR-<编号>-<slug>.md`

若变更涉及架构模式、第三方依赖选型或数据协议变更，必须产出 ADR：

```markdown
---
id: ADR-001
title: 采用 Axios 响应拦截器 Promise 队列进行 Token 刷新
status: accepted # proposed | accepted | superseded | deprecated
date: YYYY-MM-DD
---

# ADR-001: 采用 Axios 响应拦截器 Promise 队列进行 Token 刷新

## 1. 决策背景 (Context)
需要在前端处理并发请求时的 Token 刷新问题。

## 2. 裁定方案 (Decision)
在 Axios 响应拦截器中维护一个 `isRefreshing` 标志与 `failedRequestsQueue` 回调队列。

## 3. 备选方案与否决理由 (Alternatives Considered & Why Rejected)
- **备选方案 A：定时器主动轮询刷新**
  - *否决理由*：用户标签页处于后台睡眠时定时器不可靠，且空闲时浪费服务端资源。
- **备选方案 B：引入第三方 Auth SDK**
  - *否决理由*：增加额外包体积和复杂度（违反复杂度惩罚原则），当前业务只需轻量队列拦截。

## 4. 后果与权衡 (Consequences & Trade-offs)
- **正面收益**：代码极简，零额外依赖，完全可控。
- **负面代价**：需严格测试网络异常导致的 Promise 挂起超时熔断。
```

---

## 阶段四：用户拍板与开工门禁

1. 在对话中向用户提炼输出：
   - 提案文件链接（[PROPOSAL-001.md](file:///path/to/docs/proposals/PROPOSAL-001.md)）
   - **核心 User Stories 摘要**
   - **拍定的关键架构决策与 Non-Goals**
2. **严禁自动开工**：必须提示用户“请核对 User Stories，确认符合预期后回复‘确认开工/Accepted’”。
3. 获得用户确认后，将提案 `status` 更新为 `accepted`，更新 `AGENTS.md` 的索引，然后方可派发开发任务或进入编码阶段。
