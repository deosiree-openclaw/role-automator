#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/home/huiyan/workspace"
ORG="deosiree-openclaw"
README_CRED="/home/huiyan/users/git_user/README.md"

extract_pat() {
  python3 - <<'PY'
import re
p='/home/huiyan/users/git_user/README.md'
s=open(p,'r',encoding='utf-8').read()
m=re.search(r'github PAT:\s*```\s*(.*?)\s*```', s, re.S)
print(m.group(1).strip() if m else '')
PY
}

TOKEN="$(extract_pat)"
if [[ -z "$TOKEN" ]]; then
  echo "[ERROR] 未找到 PAT: $README_CRED"
  exit 1
fi
AUTH=$(printf 'x-access-token:%s' "$TOKEN" | base64 -w0)

git config --global user.name "deosiree" >/dev/null 2>&1 || true
git config --global user.email "1692592987@qq.com" >/dev/null 2>&1 || true

repo_name_for_path() {
  local p="$1"
  local b
  b="$(basename "$p")"
  case "$b" in
    master|fe-dev|be-dev|automator) echo "role-$b" ;;
    shared|rules|knowledge|runtime|control) echo "ws-$b" ;;
    archive) echo "arc-workspace" ;;
    roles) echo "meta-roles" ;;
    openclaw) echo "openclaw" ;;
    *)
      if [[ "$p" == "$WORKSPACE/repos/"* ]]; then
        echo "proj-$b"
      else
        echo "ws-$b"
      fi
      ;;
  esac
}

ensure_remote_repo() {
  local repo="$1"
  local code
  code=$(curl -s -o /tmp/create_${repo}.json -w "%{http_code}" \
    -X POST "https://api.github.com/orgs/${ORG}/repos" \
    -H "Authorization: token ${TOKEN}" \
    -H "Accept: application/vnd.github+json" \
    -d "{\"name\":\"${repo}\",\"private\":true}")
  if [[ "$code" != "201" && "$code" != "422" ]]; then
    echo "[ERROR] 创建远程仓失败 $repo http=$code"
    cat "/tmp/create_${repo}.json"
    return 1
  fi
}

push_repo() {
  local path="$1"
  local repo="$2"
  cd "$path"

  [[ -d .git ]] || git init -b main >/dev/null

  # 首次提交
  if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
    [[ -f README.md ]] || echo "# $repo" > README.md
    git add -A
    git commit -m "初始化仓库：${repo}" >/dev/null || true
  fi

  git add -A
  if ! git diff --cached --quiet; then
    msg="自动同步：$(date '+%Y-%m-%d %H:%M') 功能与需求更新"
    git commit -m "$msg" >/dev/null || true
  fi

  local remote="https://github.com/${ORG}/${repo}.git"
  if git remote get-url origin >/dev/null 2>&1; then
    git remote set-url origin "$remote"
  else
    git remote add origin "$remote"
  fi

  git -c "http.https://github.com/.extraheader=AUTHORIZATION: basic ${AUTH}" push -u origin main >/dev/null 2>&1 || \
  git -c "http.https://github.com/.extraheader=AUTHORIZATION: basic ${AUTH}" push origin main >/dev/null 2>&1

  echo "[OK] ${path} -> ${repo}"
}

# 1) 顶层目录
while IFS= read -r d; do
  [[ -d "$d" ]] || continue
  base="$(basename "$d")"
  [[ "$base" == "repos" ]] && continue
  [[ "$base" == .* ]] && continue
  repo="$(repo_name_for_path "$d")"
  ensure_remote_repo "$repo"
  push_repo "$d" "$repo"
done < <(find "$WORKSPACE" -mindepth 1 -maxdepth 1 -type d | sort)

# 2) repos 下项目目录
if [[ -d "$WORKSPACE/repos" ]]; then
  while IFS= read -r d; do
    base="$(basename "$d")"
    [[ "$base" == .* ]] && continue
    repo="$(repo_name_for_path "$d")"
    ensure_remote_repo "$repo"
    push_repo "$d" "$repo"
  done < <(find "$WORKSPACE/repos" -mindepth 1 -maxdepth 1 -type d | sort)
fi

echo "[DONE] 自动中文推送完成"
