---
name: scout_expert
description: 针对特定技术需求，在 GitHub、LangChain、MCP 库等开源社区搜索现存的最佳实践 Skill 或代码片段。
---

# 技能指令
1. **意图解析**：提取需求中的核心关键词（如：Next.js, Go, Web Scraping, JWT）。
2. **多源搜索**：
    - 优先搜索 `Cursor Directory` (mcp) 和 `GitHub mcp-servers` 仓库。
    - 搜索 `LangChain ToolHub` 或 `CrewAI Tools` 现成组件。
3. **评估逻辑**：
    - **活跃度**：检查 GitHub Star 和最后更新日期。
    - **匹配度**：对比代码示例是否符合用户的 React/Go 技术栈。
4. **输出标准**：
    - 提供 2-3 个方案链接。
    - 简述每个方案的优缺点（Pros/Cons）。
    - **行动建议**：给出“直接使用”、“作为参考二改”或“建议自研”的明确结论。

# 约束
- 严禁直接复制未经验证的代码。
- 如果找到的是付费服务或重度依赖（如需要复杂的 API Key），必须提前标注。