---
name: doc-acceptance
description: >
  验收手册生成与交付闭环 SOP。生成自包含的 Step-by-Step 验收教程与实操手册（docs/acceptance/ACCEPT-*.md），
  并在会话中提炼一键复制的终端/容器验证命令（如 Docker 重载、curl 测试、UI 点击路径）与核验清单。
  设立严格的【用户验收门禁】，在用户实操跑通并明确回复“验收通过/LGTM”前严禁擅自标记交付或合入推送代码。
  触发关键词：/doc-acceptance、生成验收手册、验收交付、验收测试、doc-acceptance、交付闭环、准备验收、验收手册。
---

# 验收手册生成与交付闭环 SOP (/doc-acceptance)

> **老冯工程原则**：
> 1. **验收等于拿自己的信誉去背书**：监工和签字是工程师绝不能外包给 AI 的底线。
> 2. **交付的不仅是代码，更是配套使用手册与教程**：人或上层 Agent 验收时，照着手册走一遍 Get Started，验证核心流程是否真实跑通。
> 3. **极简低摩擦**：会话中提炼一键复制的命令与清晰步骤，拒绝繁琐低效的冗余信息。

---

## 核心流程图

```mermaid
flowchart TD
    A[代码自测与质检完成 (Tested / Deployed)] --> B[生成 docs/acceptance/ACCEPT-*.md 验收手册]
    B --> C[在会话中输出【一键复制验证命令】与【验收清单】]
    C --> D[提示用户进行实操验证并等待回复]
    D --> E{用户验收是否通过?}
    E -- 发现问题/有修改意见 --> F[进入修复流 (/doc-review 或重新对齐)]
    E -- 明确回复确认 (通过 / LGTM) --> G[更新状态为 [Accepted]]
    G --> H[辅助执行 Git Commit 与 Push]
    H --> I[更新状态为 [Pushed]，完成闭环]
```

---

## 阶段一：生成自包含验收手册文件

在 `docs/acceptance/ACCEPT-<编号>-<slug>.md` 中生成标准化验收指引，确保任何新人或外部 Agent 均可从零照着跑通：

```markdown
---
id: ACCEPT-001
title: 用户 Token 自动无感刷新机制验收手册
proposal: PROPOSAL-001
date: YYYY-MM-DD
author: Agent
---

# ACCEPT-001: 用户 Token 自动无感刷新机制验收手册

## 1. 快速开始与环境准备 (Get Started)
确保本地开发服务或 Docker 容器已处于最新状态：
\`\`\`sh
# 重新构建并启动本地容器
docker compose up -d --build
\`\`\`

## 2. 核心功能验收步骤 (Step-by-Step Verification)

### 用例 1：正常过期无感静默刷新 (Happy Path)
1. 打开浏览器控制台并访问：`http://localhost:3000/login`，登录管理员账号。
2. 在控制台 Application -> LocalStorage 中将 `token_expires_at` 手动调至当前时间后 10 秒。
3. 点击页面中的任一“保存/更新”按钮。
4. **预期表现**：
   - 界面无 401 报错弹窗，数据保存成功。
   - Network 面板可见先发出 `POST /api/auth/refresh` 返回 200，随后自动发出原业务请求。

### 用例 2：并发请求拦截去重验证 (Concurrency Test)
1. 运行以下快速验证脚本或触发批量保存：
   \`\`\`sh
   curl -s -X POST http://localhost:3000/api/test/trigger-concurrent
   \`\`\`
2. **预期表现**：
   - 服务端日志仅记录 1 次 refresh 请求。

## 3. 预期日志参考 (Expected Log Output)
\`\`\`log
[INFO] 2026-08-30T21:40:00 [AuthMiddleware] Token refresh initiated for user_id=1001
[INFO] 2026-08-30T21:40:01 [AuthMiddleware] Token refreshed successfully, queue replay done.
\`\`\`

## 4. 回归与异常检查项 (Sanity & Edge Checks)
- [ ] 正常退出登录功能不受影响。
- [ ] Refresh Token 彻底无效时，能否正确跳转到登录页。
```

---

## 阶段二：会话内双端极简交付 (Dual Delivery)

主代理在对话中输出**高度浓缩、可一键复制**的验证材料，避免用户翻阅长篇文档：

```markdown
### 🚀 验收材料与快捷验证指引

完整验收手册已生成至：[ACCEPT-001.md](file:///path/to/docs/acceptance/ACCEPT-001.md)

#### 📋 一键验证命令：
\`\`\`sh
# 1. 容器/本地更新命令
docker compose restart app

# 2. 验证触发与日志监控
docker logs -f --tail 50 app_container
\`\`\`

#### ✅ 快速核验清单：
1. **[核心流程]**：执行操作时是否无报错且符合预期？
2. **[UI/响应]**：界面渲染与交互是否流畅？
3. **[日志确认]**：后台日志是否全绿且无未捕获异常？

---
> ⚠️ **【验收门禁】**：请在实操验证无误后回复 **“验收通过”** 或 **“LGTM”**。收到确认后将为你执行最终的 Git 提交与推送！
```

---

## 阶段三：用户签字门禁与提交闭环 (Acceptance Gate)

1. **严格等待用户明确确认**：
   - 只有当用户输入“验收通过”、“LGTM”、“过了”、“可以提交”等明确肯定词时，方可进入交付闭环。
2. **辅助执行 Git 提交与推送**：
   - 当用户确认通过后，向用户提供原子性 Git 命令或自动执行提交：
     ```bash
     git add docs/ .
     git commit -m "feat(auth): support silent token refresh with acceptance manual"
     git push
     ```
3. **更新完成度状态**：
   - 将 `AGENTS.md` 索引中的状态更新为 `[Accepted & Pushed]`。
   - 向用户汇报最终闭环成果。
