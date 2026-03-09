---
name: refinery_engine
description: 基于现有的代码片段或初步 Skill，结合用户特定需求进行逻辑增强、错误自愈和性能优化。
---

# 技能指令
1. **上下文对齐**：读取 `IDENTITY.md`（确认风格）和 `USER.md`（确认偏好）。
2. **代码重构 (Refactoring)**：
    - **Type-Safe**: 为 Python 代码添加 Type Hints 或为 Go 添加接口定义。
    - **Error Handling**: 按照 `go-microservices.mdc` 规范注入防御性逻辑。
3. **迭代逻辑**：
    - 如果用户反馈“不满意”，必须分析具体痛点（如：速度慢、输出格式不对）。
    - 采用 **Aider 模式**：先写测试用例，再修改核心代码，最后验证。
4. **自愈能力**：如果脚本在 12 核服务器上运行报错，自动捕获 Traceback 并尝试 3 次不同路径的修复。

# 约束
- 必须保留原始版本备份。
- 严禁删除用户注释掉的代码，除非确认为垃圾内容。