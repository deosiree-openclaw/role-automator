---
name: auto-zh-push
description: 自动检测 workspace 下项目与功能变更并执行 Git 提交/推送，提交信息统一使用中文。用于总控在实现新项目、新需求、新功能后进行高频同步备份；支持新目录自动初始化 git、自动绑定组织仓库、自动推送 main 分支。
---

# Auto ZH Push

执行自动巡检与推送：

1. 运行 `scripts/auto_push_workspace.sh`。
2. 默认扫描 `/home/huiyan/workspace` 下一级目录及 `repos/*` 二级项目目录。
3. 对每个仓库执行：
   - 非 git 目录：自动 `git init -b main` 并创建首提。
   - 有变更：自动生成中文 commit message 并 `git push`。
4. 新仓库自动创建远程：默认 GitHub（`deosiree-openclaw`），若配置了 JiHuLab PAT 则双推 GitHub + JiHuLab。

## 约束

- 提交信息必须中文。
- 默认分支为 `main`。
- 远程命名规则：
  - `master/fe-dev/be-dev/automator` -> `role-*`
  - `shared/rules/knowledge/runtime/control` -> `ws-*`
  - `archive` -> `arc-workspace`
  - `roles` -> `meta-roles`
  - `repos/<name>` -> `proj-<name>`（`openclaw` 保持 `openclaw`）

## 使用方式

```bash
bash /home/huiyan/workspace/automator/skills/auto-zh-push/scripts/auto_push_workspace.sh
```

## 凭据要求

在 `/home/huiyan/users/git_user/README.md` 中配置：

- `github PAT:`（必填）
- `jihulab PAT:`（可选；存在时自动开启双推）

## 定时自动推送（可选）

每 15 分钟巡检一次：

```bash
(crontab -l 2>/dev/null; echo '*/15 * * * * bash /home/huiyan/workspace/automator/skills/auto-zh-push/scripts/auto_push_workspace.sh >> /home/huiyan/workspace/automator/skills/auto-zh-push/auto-push.log 2>&1') | crontab -
```
