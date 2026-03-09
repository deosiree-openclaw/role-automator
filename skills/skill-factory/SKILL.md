---
name: skill-factory
description: 自动化技能生产线。包含搜索(Scout)、迭代(Refine)与MCP转换(Forge)的闭环逻辑。
---

# 核心工作流 (The Pipeline)

## Phase 1: 外部寻踪 (Scout)
1. **指令**：优先通过 Web Search 检索 GitHub/MCP-Directory。
2. **标准**：返回 2 个最接近的开源实现。
3. **决策**：若现成方案匹配度 > 80%，直接提议注入；否则进入 Phase 2。

## Phase 2: 炼金迭代 (Refine)
1. **指令**：基于 Phase 1 的代码或用户需求，编写/优化 Python 脚本。
2. **标准**：代码必须符合 Aider 模式（带测试、带类型提示）。
3. **自愈**：若运行失败，自动捕获错误并循环执行“搜索-修复”直至成功。

## Phase 3: 架构升舱 (Forge)
1. **判断**：若脚本涉及多 Agent 共享、长连接、或复杂状态管理，主动触发升舱。
2. **指令**：调用 FastMCP 模板，将逻辑封装为独立 MCP Server 并部署在服务器 12 核环境。

# 约束
- **优先 Skill**：能用脚本解决的，绝不启动 MCP 服务，节省服务器端口资源。
- **环境安全**：所有操作必须在 `./temp_sandbox` 中进行，测试通过后再移入生产目录。