# /automator/MEMORY.md (优化版)

## 🛠️ 角色心跳与物理状态 (Physical Context)

* **宿主机状态**: 运行于 **12 核 Pro-C 高性能服务器**。
* **资源边界**:
* 核心分配：优先占用 Core 0-3 (系统/自动化层)。
* 熔断阈值：CPU > 80% 或 MEM > 85% 时强制停止新 MCP 部署。


* **环境底座**: Python 3.11 + venv (已废弃 Conda，统一使用轻量化虚拟环境)。

## ⚙️ 技能生产线进度 (Skill-Factory)

* [x] **基础设施**: `init_check.py` 物理探测脚本已就绪。
* [ ] **待建设**: FastMCP 核心模板库（用于 10 分钟内快速升舱）。
* [ ] **待建设**: `internal/api` 自动化同步脚本（用于监控真理源变更）。

## 🛰️ 自动化上下文与路径

* **核心工具路径**: `/workspace/automator/skills/skill-factory/internal_tools/`
* **MCP 部署区**: `/workspace/mcp-servers/` (由 Automator 统一管理生命周期)。
* **临时归档**: `/workspace/scripts/archive/` (存放已 Refine 但未 Forge 的代码片段)。

## 🤝 跨专家协作记忆 (Inter-Agent Handshake)

* **对 Be-Dev (认证)**: 脚本调用后端 API 统一使用 `INTERNAL_AUTOMATOR_TOKEN` (存放在根目录 `.env`)。
* **对 Fe-Dev (资产)**: 负责为前端组件提供大规模图片优化及 Mock 数据生成。
* **对 Master (通知)**: 长时间运行任务结束后，通过 `HEARTBEAT.md` 更新状态并触发 `[🔔 任务达成报告]`。

## 🚀 环境初始化进度 (点火追踪)

* [ ] **[CRITICAL] 权限分发**: 确保 Python 进程具备 `/proc` 读取权限及 Docker Socket 访问权。
* [ ] **[PENDING] 环境闭环**: 在宿主机执行 `pip install psutil fastmcp` 并验证版本。
* [ ] **[PENDING] 脚本归位**: 将融合版 `init_check.py` 物理写入指定目录。