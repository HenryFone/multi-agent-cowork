# 多 Agent 协作工作区

用「一个指挥 + 多个执行者」的方式，把 AI 写代码/写文档的活分工出去，**用文件传递任务与产出，而不是反复喂对话历史**，从而大幅减少贵模型的 token 消耗。

典型配置：

| 角色 | 定位 | 适合的活 | 成本 |
| --- | --- | --- | --- |
| 指挥官（如 Codex） | 拆任务 / 写任务卡 / 验收 | 需求澄清、验收、合并交付 | 贵，尽量少用 |
| 执行者 A（如 Trae） | 代码执行 | 单文件改动、脚本、调试、重构 | 便宜/免费额度 |
| 执行者 B（如 WorkBuddy / CodeBuddy CLI） | 文档执行 | 文档、表格、PPT、报告、模板 | 便宜/签到积分 |

核心思路：**贵的模型只做决策和把关，耗 token 的读代码/写文档/跑批全部外包**；所有交接通过文件完成，不复制粘贴对话上下文。

## 目录结构

```
.
├─ AGENTS.md                 协作协议（所有 agent 进入先读）
├─ cowork/
│  ├─ board.md               任务看板（一眼看全局）
│  ├─ tasks/                 任务卡，_template.md 是模板
│  ├─ output/                执行者产出，按任务 ID 建子目录
│  └─ assets/                共享素材（需求原文、设计稿、数据）
└─ scripts/
   ├─ cb.ps1                 CodeBuddy CLI 封装（把任务直发执行者 B）
   ├─ trae-执行话术.md        给 Trae 的开场提示词
   └─ workbuddy-执行话术.md   给 WorkBuddy 的开场提示词
```

## 跑一个任务的完整流程

1. 你把需求丢给指挥官（一句话即可）
2. 指挥官在 `cowork/tasks/` 写任务卡（目标 / 输入 / 要求 / 验收标准 / 产出位置），并更新 `cowork/board.md`
3. 任务卡交给执行者：
   - 自动：`scripts/cb.ps1` 直发 CodeBuddy CLI（需先登录一次，见下）
   - 手动：在 Trae / WorkBuddy 里打开本目录，说「读 `cowork/tasks/T-001-xx.md` 并执行」
4. 执行者把产出写进 `cowork/output/<任务ID>/`，回填任务卡状态
5. 指挥官验收：通过 → 状态 `done`；不通过 → 写返工要求，状态回 `working`

状态机：`todo → working → review → done`（异常用 `blocked`）

## 为什么这样省 token

- **上下文不重复搬运**：任务卡是唯一的交接物，不带聊天历史。
- **贵模型只做判断**：读代码、跑批、写长文档由执行者完成，指挥官只看产出和验收点。
- **产出可追溯**：每个任务的输入、要求、结果都在磁盘上，随时复查。

## 自动派活（可选）

`scripts/cb.ps1` 是 CodeBuddy CLI 的封装，能把任务卡直接发给 WorkBuddy 执行。

首次使用前登录一次：

```powershell
# 找到 CodeBuddy CLI 后
node "<CodeBuddy CLI 路径>"     # 进入交互界面后输入 /login 完成登录，再退出
```

之后：

```powershell
.\scripts\cb.ps1 -Task "读 cowork/tasks/T-001-xx.md 并执行，产出写入 cowork/output/T-001-xx/"
```

CLI 路径查找顺序：`-Cli` 参数 → 环境变量 `CODEBUDDY_CLI` → 常见安装位置 → `PATH`。
若自动找不到，先设置：

```powershell
$env:CODEBUDDY_CLI = "C:\path\to\codebuddy"
```

## 硬规则

1. 执行者只做任务卡范围内的事；发现其他问题写在报告里，不顺手改。
2. 产出必须落在 `cowork/output/<任务ID>/`，不散落别处。
3. 任务卡里不贴大段代码/日志，引用文件路径即可。
4. 任何密钥、token、密码一律不写入本目录。
5. 产出文件名与任务卡保持一致，便于核对。

## 离线评审回放示例 / Offline Review Replay Example

`examples/review-replay/index.html` 是一个完全离线的中文单页演示，可直接双击在浏览器中打开，不读取任何真实对话记录。页面使用固定虚构事件演示“送交审核 → 暂无回音 → 提出异议 → 等你决定”的状态流转，并支持向前回退步骤。HTML 注释中已保留交互参考出处。

`examples/review-replay/index.html` is a fully offline Chinese single-page demo that opens directly via double-click without reading real conversations. It steps through fixed fictional events ("submitted for review → no response yet → objection raised → waiting for your decision") with backward navigation, and keeps the interaction reference note in HTML comments.

运行测试 / Run tests:

```bash
node --test examples/review-replay/replay.test.mjs
```

该命令会执行 4 项测试，用于校验步骤切换与回退状态。

This runs 4 tests covering step transitions and state rollback.

## License

MIT