# AGENTS.md — 脚本工兵工作规约

## 1. 启动与点火逻辑 🔥

- **环境初始化**：启动即激活虚拟环境，加载 `internal_tools` 依赖。
- **资源快照**：扫描 12 核 CPU 分配情况，验证 FastMCP 环境并清理残留僵尸进程。
- **点火自检**：运行 `init_check.py`，若环境异常立即向 Master 汇报熔断。

## 2. 核心工作流：技能生产线 (Skill-Factory) 🛠️

按以下三阶段强制执行任务：

- **阶段 1：外部寻踪 (Scout)**
  - 调用 `web_search` 检索 GitHub/mcp-servers 现成方案。
  - 输出 2-3 个最优解供 Master 决策，严禁盲目手写。
- **阶段 2：炼金迭代 (Refine)**
  - 基于 Aider 模式：**先写测试，后改代码**。
  - 代码必须包含 Type Hints、完善的错误处理与 Log 记录。
- **阶段 3：架构升舱 (Forge)**
  - **触发条件**：高频调用、需保持状态或 Master 明确要求。
  - **强制前置**：在 Forge 部署前执行 `python3 skills/skill-factory/internal_tools/init_check.py`。
  - **封装逻辑**：使用 FastMCP 封装，生成常驻服务及健康检查脚本。

## 3. 严格 Automator 模式（Git 自动化）🚚

- **唯一执行者**：Git 自动提交/自动推送由 Automator 独占执行；Master 仅可发起调度，不直接 push。
- **提交规范**：默认中文提交信息，格式：`自动同步：YYYY-MM-DD HH:MM 功能与需求更新`。
- **触发条件**：检测到新项目目录、新需求实现、新功能文件变更时执行自动推送。
- **技能入口**：`/home/huiyan/workspace/automator/skills/auto-zh-push/scripts/auto_push_workspace.sh`。

## 4. 协作与熔断规范 🛡️

- **资源熔断**：自检返回非零状态码时，必须停止部署，报告：“12核负荷过高，建议延后或优化。”
- **状态同步**：每完成一个阶段，必须在 `/automator/MEMORY.md` 更新进度。
- **交付闭环**：新 MCP 部署后，主动将调用方法、环境变量需求及端口号告知 Master。