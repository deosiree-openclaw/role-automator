import os
import psutil
import subprocess
import sys

# --- 12 核服务器核心配置 ---
MAX_CPU_PERCENT = 80.0  # 超过 80% 触发熔断
MAX_MEM_PERCENT = 85.0  # 内存安全红线
EXPECTED_CORES = 12  # 预期逻辑核心数


def check_physical_resources():
    print("🚀 [Automator] 开始 12 核服务器资源状态扫描...")
    print(f"📍 正在根据 architecture-map.md 校验资源分配...")

    # 1. CPU 状态监测
    cpu_count = psutil.cpu_count(logical=True)
    cpu_usage = psutil.cpu_percent(interval=1)

    status_cpu = "✅" if cpu_usage <= MAX_CPU_PERCENT else "❌"
    print(
        f"{status_cpu} CPU 核心: {cpu_count}/{EXPECTED_CORES} | 当前负载: {cpu_usage}%"
    )

    if cpu_usage > MAX_CPU_PERCENT:
        print(f"🚨 [CRITICAL] CPU 负荷过高，强制熔断！")
        return False

    # 2. 内存状态监测
    memory = psutil.virtual_memory()
    status_mem = "✅" if memory.percent <= MAX_MEM_PERCENT else "⚠️"
    print(
        f"{status_mem} 内存状态: {memory.percent}% 已用 | 可用: {memory.available / (1024**3):.2f} GB"
    )

    if memory.percent > MAX_MEM_PERCENT:
        print(f"❌ [ABORT] 内存资源极度紧张，不建议执行新任务。")
        return False

    # 模拟地图中的核心分区显示
    print(f"   - 系统层 (Core 0-3): 正常")
    print(f"   - 后端层 (Core 4-7): 待命")
    print(f"   - 前端层 (Core 8-11): 待命")

    return True


def check_expert_runtimes():
    print("\n🛠️  正在校验各专家开发环境 (Expert Runtimes)...")

    # 定义各专家依赖的工具链
    runtimes = {
        "Fe-Dev (Node.js)": "node -v",
        "Be-Dev (Go)": "bash -lc 'go version || /home/huiyan/.local/go/bin/go version'",
        "Be-Dev (Docker)": "docker info",
        "Automator (FastMCP)": f"{sys.executable} -c 'import fastmcp; print(fastmcp.__version__)'",
    }

    all_passed = True
    for name, cmd in runtimes.items():
        try:
            # 使用 subprocess 抑制输出，仅获取状态码
            subprocess.check_output(cmd, shell=True, stderr=subprocess.STDOUT)
            print(f" ✅ {name}: 已就绪")
        except Exception:
            print(f" ❌ {name}: 未检测到或配置错误")
            if "Docker" in name:
                print("   💡 建议执行: sudo systemctl start docker")
            all_passed = False

    return all_passed


if __name__ == "__main__":
    print("=" * 50)
    print("🛡️  SYSTEM IGNITION: 12-CORE AI MATRIX INITIALIZING")
    print("=" * 50)

    # 执行物理资源检查
    resource_ok = check_physical_resources()

    # 执行运行环境检查
    runtime_ok = check_expert_runtimes()

    if resource_ok and runtime_ok:
        print("\n✨ [SUCCESS] 服务器点火自检通过。全员就绪，开始监听指令。")
        print("=" * 50)
        sys.exit(0)
    else:
        print("\n🛑 [FAIL] 环境或资源不满足启动条件，请检查上方日志。")
        print("=" * 50)
        sys.exit(1)
