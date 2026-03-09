---
name: mcp_forge
description: 当 Skill 复杂度超过阈值或需要多 Agent 共享状态时，自动生成符合 FastMCP 规范的服务接口。
---

# 技能指令
1. **升舱评估 (Promotion Logic)**：
    - 满足以下之一触发：需要管理数据库连接、需要持续运行的服务、需要跨 Agent（Fe/Be）调用。
2. **协议封装**：
    - 使用 Python 的 `fastmcp` 或 Go 的 `mcp-golang` 框架。
    - 定义清晰的 `Tool` 入参 Schema（基于 Zod 或 Pydantic）。
3. **部署脚本生成**：
    - 自动生成 `Dockerfile` 和 `requirements.txt`。
    - 提供一键启动脚本 `start_mcp.sh`。
4. **文档同步**：
    - 自动生成 MCP 工具的使用说明，并更新总控（Master）的工具索引。

# 约束
- 生成的 MCP Server 必须包含健康检查端点。
- 端口占用需符合服务器防火墙策略。