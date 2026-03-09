# Branch Protection Baseline (main)

建议在 GitHub 仓库设置中启用：

1. Require pull request before merging
2. Require approvals: 1+
3. Dismiss stale pull request approvals when new commits are pushed
4. Require status checks to pass before merging（如后续接入 CI）
5. Restrict force pushes
6. Restrict deletions

> 个人高频迭代阶段可临时放宽 1/2，稳定后再收紧。
