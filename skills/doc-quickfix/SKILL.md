---
name: doc-quickfix
description: >
  日常小 Bug、UI 微调与局部缺陷的极速快修 SOP（Fast-Track Quickfix）。
  跳过冗长 PRD/ADR 文档流程，直奔代码根因，执行 AGENTS.md 最短验证命令与本地 Docker/容器热更新。
  支持轻量级工作记忆沉淀（仅在 AGENTS.md 追加一行变更索引，避坑经验写入部落知识），并无缝响应“更新docker”、“提交 推送”等极简指令。
  触发关键词：/doc-quickfix、快速修复、修个小bug、微调、快速修bug、quickfix、patch、修bug。
---

# 极速快修与轻量微调 SOP (/doc-quickfix)

> **核心理念**：
> 1. **大路重装甲，小路极速道**：小修小补坚决不搞形式主义，不写长篇 PRD 与 ADR，直击根因。
> 2. **最短命令验证 + 容器联调**：利用 `AGENTS.md` 最短命令集快速自测，无缝支持本地 Docker 镜像更新与日志观察。
> 3. **轻量记录防失忆**：只在 `AGENTS.md` 追加一行索引；若遇到隐蔽深坑，顺手在部落知识库记下一条避坑要点。
> 4. **秒级响应极简指令**：深度适配“更新到本机docker容器”、“提交 推送”、“现在的密码是多少”等高频极简操作。

---

## 核心快修流程

```mermaid
flowchart TD
    A[用户输入小 Bug 现象 / UI 微调要求] --> B[只读定位受影响代码与 AGENTS.md 约束]
    B --> C[精准修改代码 (最小改动原则)]
    C --> D[执行 AGENTS.md 最短验证/构建命令 (如 npm run check, gradle test)]
    D --> E{用户是否需要 Docker / 容器联调?}
    E -- 是 (用户要求更新docker/默认有容器) --> F[执行本地 Docker 重载并检查日志]
    E -- 否 --> G[在 AGENTS.md 变更表追加 1 行记录]
    F --> G
    G --> H[等待用户实操确认]
    H --> I[用户输入 '提交 推送' / '过了'] --> J[原子提交 Git Commit 并 Push]
```

---

## 阶段一：闪电定位与最小修改

1. **只读探查**：
   - 快速定位相关文件（使用 `grep_search` / `find_by_name` / `view_file`）。
   - 检查 `AGENTS.md`，确认没有违反架构边界契约。
2. **最小可行修改**：
   - 遵循**复杂度惩罚**：用最直接、干净的方式修复 Bug，不引入无意义的间接层与临时文件。

---

## 阶段二：最短验证与 Docker 联调

1. **执行最短验证命令 (Shortest Commands)**：
   - 优先执行 `AGENTS.md` 中声明的最短单测或语法类型检查（例如 `npm run check` 或 `./gradlew :server:test`）。
2. **Docker / 容器环境就绪（按需）**：
   - 若用户提到“更新docker”或项目主要运行在本地容器中：
     - 构建/重启容器：`docker compose up -d --build` 或 `docker restart <container>`。
     - 检查容器最近 20 行日志确认无崩溃无报错。
     - 输出精简的容器状态或访问地址。

---

## 阶段三：轻量记忆沉淀 (1 行追加)

绝不在项目各处散落临时的 `fix_notes.md` 或 `TODO.md`，统一按以下轻量方式处理：

1. **常规修改**：
   - 仅在根目录 `AGENTS.md` 的 `## 5. 工作记忆与变更索引` 表格中追加 1 行：
     ```markdown
     | YYYY-MM-DD | Fix | 修复翻页跨章倒序定位问题 | - | Tested |
     ```
2. **深坑与排错心得（仅限隐蔽 Bug）**：
   - 若此 Bug 排查过程极具参考价值，在 `AGENTS.md` 的 `## 4. 部落知识库` 追加 1~2 条避坑要点，或在 `docs/sessions/` 沉淀简短 Session Log。

---

## 阶段四：极简指令闭环响应

随时就绪接收以下用户经典指令：

- **“更新到本机docker容器” / “更新本机docker”**：
  - 立即执行容器构建重载命令并汇报状态。
- **“提交 推送” / “提交 push” / “这个过了 提交”**：
  - 自动生成清晰规范的中文 Imperative Commit Message（如 `git commit -m "fix(reader): 修复翻页跨章倒序定位问题"`）。
  - 执行 `git push`。
  - 将 `AGENTS.md` 中对应行的状态标记为 `Pushed`。
