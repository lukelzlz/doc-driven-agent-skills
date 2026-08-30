---
name: doc-init
description: >
  文档驱动体系与历史会话挖掘初始化 SOP。在项目中一键初始化标准文档目录（docs/proposals, docs/decisions, docs/sessions, docs/acceptance），
  自动扫描挖掘本项目的全部 AGY 历史会话记录（Transcripts），逆向提炼历史架构决策、排坑经验（部落知识）、最短验证命令集与历史 Session 编年索引，
  生成宪法级根目录 AGENTS.md 并归档关键历史深坑推演。
  触发关键词：/doc-init、初始化文档体系、项目文档初始化、init docs、doc init、建立AGENTS.md、扫描历史会话。
---

# 项目文档驱动体系与历史会话挖掘初始化 SOP (/doc-init)

本 Skill 用于在新项目或已有成熟项目中一键建立**文档驱动开发（Doc-Driven Development）**体系。除了标准化创建目录与脚手架外，最核心的能力是：**自动扫描并深度挖掘本项目过去的全部 AGY 会话记录（Transcripts）**，使新 Agent 能够瞬间继承项目积累的所有部落知识、历史排坑经验、常用联调命令与变更历史。

---

## 核心流程图

```mermaid
flowchart TD
    A[触发 /doc-init] --> B[第一步：项目源码与技术栈只读探查]
    B --> C[第二步：历史会话扫描与知识逆向提炼]
    C --> D[提取最短命令集 + 部落知识踩坑 + 会话编年史]
    D --> E[第三步：创建 docs/ 标准目录结构]
    E --> F[第四步：落盘 1~3 篇关键历史深坑至 docs/sessions/SESSION-HIST-*.md]
    F --> G[第五步：生成/增量合并根目录 AGENTS.md 宪法级模板]
    G --> H[向用户汇报初始化成果与历史继承摘要]
```

---

## 阶段一：项目技术栈与代码环境探查

1. 检查根目录关键文件（如 `package.json`, `go.mod`, `pom.xml`, `build.gradle`, `requirements.txt`, `Dockerfile`, `docker-compose.yml` 等）。
2. 获取当前工作区的绝对路径 `$WORKSPACE_ROOT` 与项目名称。
3. 检查是否已有 `AGENTS.md` 或 `CLAUDE.md`，若存在则采取**增量合并与补全**，绝不暴力覆盖用户已有的个性化规则。

---

## 阶段二：历史会话全量扫描与知识挖掘 (Transcript Mining)

利用 Python 脚本自动检索并解析 `<appDataDir>/brain/` 下的全部历史会话记录：

```bash
python3 -c "
import glob, json, os, re
from collections import defaultdict

workspace = os.getcwd()
brain_dir = os.path.expanduser('~/.gemini/antigravity/brain')
transcripts = glob.glob(f'{brain_dir}/*/.system_generated/logs/transcript.jsonl')

matched_sessions = []
for t in transcripts:
    cid = t.split('/')[-4]
    is_match = False
    user_inputs = []
    executed_commands = []
    errors_and_fixes = []
    
    try:
        with open(t, 'r', encoding='utf-8') as f:
            for line in f:
                data = json.loads(line)
                # 检查 CWD 或内容是否匹配当前工作区
                if data.get('type') == 'PLANNER_RESPONSE':
                    tool_calls = data.get('tool_calls', [])
                    for tc in tool_calls:
                        args = tc.get('function', {}).get('arguments', {})
                        if isinstance(args, str):
                            try: args = json.loads(args)
                            except: pass
                        if isinstance(args, dict):
                            cwd = args.get('Cwd', '')
                            if workspace in cwd or os.path.basename(workspace) in cwd:
                                is_match = True
                            cmd = args.get('CommandLine', '')
                            if cmd and any(k in cmd for k in ['test', 'check', 'build', 'docker', 'run', 'compose']):
                                executed_commands.append(cmd)
                elif data.get('type') == 'USER_INPUT':
                    content = data.get('content', '')
                    if isinstance(content, str) and content.strip():
                        clean = re.sub(r'<[^>]+>', '', content).strip()
                        if clean:
                            user_inputs.append(clean)
                            if os.path.basename(workspace) in clean:
                                is_match = True
    except Exception:
        pass
        
    if is_match and user_inputs:
        mtime = os.path.getmtime(t)
        matched_sessions.append({
            'cid': cid,
            'mtime': mtime,
            'first_prompt': user_inputs[0][:80],
            'prompts_count': len(user_inputs),
            'commands': executed_commands
        })

matched_sessions.sort(key=lambda x: x['mtime'])
print(f'=== Matched {len(matched_sessions)} historical sessions for {workspace} ===')
for s in matched_sessions:
    print(f\"[{s['cid'][:8]}] Prompts: {s['prompts_count']} | First: {s['first_prompt']}\")
"
```

### 重点提取四大维度：
1. **高频有效测试/构建命令**：用户或 Agent 在历史中频繁执行并验证通过的最短命令（如 `npm run check`, `docker compose up -d --build`）。
2. **部落知识与历史深坑 (Tribal Knowledge)**：过去会话中排查过的隐蔽 Bug、500/Crash 根因、被证明无效的尝试及最终解法。
3. **架构选型与隐性契约**：如“禁用 Android 依赖”、“Token 刷新拦截器需排除自身”、“跨章翻页定位规则”等。
4. **历史会话编年史 (Session History Index)**：提取各会话的核心主题与时间，编排成历史索引表。

---

## 阶段三：创建标准文档目录结构

```bash
mkdir -p docs/proposals docs/decisions docs/sessions docs/acceptance
```

- `docs/proposals/`：需求提案与 PRD。
- `docs/decisions/`：架构决策记录 (ADR)。
- `docs/sessions/`：工作记忆原始记录（含历史挖掘出的深坑推演）。
- `docs/acceptance/`：验收手册与实操指南。

---

## 阶段四：归档关键历史深坑至 `docs/sessions/`

将扫描出的 1~3 个最具代表性、过程曲折的重大排错/重构历史会话，反向整理并写入 `docs/sessions/SESSION-HIST-<ID>-<topic>.md`：

```markdown
---
id: SESSION-HIST-001
title: 历史会话归档：<重大排查/重构主题>
date: <历史日期>
type: historical_archive
original_conversation_id: <CID>
---

# 历史推演归档：<主题>

## 1. 历史问题现象与排查背景
...
## 2. 曾尝试的无效路径与失败原因
...
## 3. 最终落地的解决策略
...
## 4. 沉淀至部落知识库的经验条目
...
```

---

## 阶段五：生成/更新宪法级 `AGENTS.md`

将提炼出的全部历史资产组装成项目专属的 `AGENTS.md`：

```markdown
# AGENTS.md

本项目采用文档驱动（Doc-Driven）与工程质量控制规范。所有参与本项目的 AI Agent 必须严格遵守以下约定：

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
# [基于历史会话自动提炼的最短命令]
# 1. 静态检查/语法校验: npm run check / ./gradlew :server:test
# 2. 单元测试: npm test / pytest
# 3. 容器联调: docker compose restart <service>
```

## 3. 完成度状态阶梯 (Completion States)

AI 与人类协作时必须明确当前达到的完成度阶梯，严禁混淆概念：
1. `[Modified 本地改动]`：代码已编写完成，但尚未执行测试。
2. `[Tested 单测/检查通过]`：已通过本地最短单测与静态检查。
3. `[Deployed 容器/服务联调完成]`：已部署/更新至本地 Docker 容器或开发环境，且日志无报错。
4. `[Accepted 用户签字确认]`：用户已根据验收手册实操验证并明确回复“验收通过/LGTM”。
5. `[Pushed 提交与推送]`：代码已提交至 Git 并推送到远端仓库。

## 4. 部落知识库与历史踩坑 (Tribal Knowledge)

[基于历史会话扫描提炼的架构潜规则与避坑指南]：
- **[知识 1]**：...
- **[知识 2]**：...

## 5. 工作记忆与变更索引 (Session & Proposal Index)

[基于历史会话反向编排的编年史]：
| 日期 / ID | 类型 | 标题 / 议题 | 关联文档 | 状态 |
| :--- | :--- | :--- | :--- | :--- |
| YYYY-MM-DD | Hist | 修复跨章翻页定位与缓存并发问题 | `docs/sessions/SESSION-HIST-001.md` | Pushed |
| YYYY-MM-DD | Init | 初始化文档体系与历史记忆继承 | `docs/` | Accepted |
```

---

## 阶段六：完成汇报与引导

输出初始化与历史挖掘总结报告：
- 成功扫描并继承的历史会话数量。
- 提炼出的部落知识点与最短命令集。
- 生成的 `docs/` 目录与历史 Session 归档。
- 提示后续可执行 `/doc-spec`（新需求）、`/doc-quickfix`（小修补）、`/doc-review`（质检）或 `/doc-acceptance`（验收）。
