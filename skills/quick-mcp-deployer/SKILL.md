---
name: quick-mcp-deployer
description: 接收一段逻辑，自动将其封装为 MCP 工具并热加载到系统中。
---

# 指令
1. 解析用户需求的输入输出参数。
2. 使用 FastMCP (Python 框架) 编写接口代码。
3. 自动生成项目的 `requirements.txt`。
4. 在服务器上启动该 MCP 服务，并返回 `mcp_url` 给总控。