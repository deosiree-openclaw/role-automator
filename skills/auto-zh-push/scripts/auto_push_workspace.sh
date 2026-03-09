#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/home/huiyan/workspace"
README_CRED="/home/huiyan/users/git_user/README.md"

# GitHub (existing)
GITHUB_ORG="deosiree-openclaw"

# JiHuLab (dual-push target)
JIHULAB_BASE="https://jihulab.com"
JIHULAB_ROOT_PATH="deosiree-openclaw/workspace"

extract_token_by_name() {
  local key="$1"
  python3 - "$key" <<'PY'
import re, sys
key=sys.argv[1].strip().lower()
p='/home/huiyan/users/git_user/README.md'
s=open(p,'r',encoding='utf-8').read()
# 支持英文冒号: 与中文冒号：，忽略大小写
pat=rf'{re.escape(key)}\s*[：:]\s*```\s*(.*?)\s*```'
m=re.search(pat, s, re.S|re.I)
print(m.group(1).strip() if m else '')
PY
}

GITHUB_TOKEN="$(extract_token_by_name 'github PAT')"
JIHULAB_TOKEN="$(extract_token_by_name 'jihulab PAT')"

if [[ -z "$GITHUB_TOKEN" ]]; then
  echo "[ERROR] 未找到 GitHub PAT: $README_CRED"
  exit 1
fi

GITHUB_AUTH=$(printf 'x-access-token:%s' "$GITHUB_TOKEN" | base64 -w0)
ENABLE_JIHULAB=0
if [[ -n "$JIHULAB_TOKEN" ]]; then
  ENABLE_JIHULAB=1
  if ! curl -fsS -m 8 "${JIHULAB_BASE}" >/dev/null 2>&1; then
    echo "[WARN] JiHuLab 当前网络不可达，临时降级为仅 GitHub 推送"
    ENABLE_JIHULAB=0
  fi
else
  echo "[WARN] 未找到 JiHuLab PAT（README 增加 'jihulab PAT:' 后将自动开启双推）"
fi

git config --global user.name "deosiree" >/dev/null 2>&1 || true
git config --global user.email "1692592987@qq.com" >/dev/null 2>&1 || true

urlencode() {
  python3 - "$1" <<'PY'
import urllib.parse,sys
print(urllib.parse.quote(sys.argv[1], safe=''))
PY
}

repo_name_for_path() {
  local p="$1"
  local b
  b="$(basename "$p")"
  case "$b" in
    master|fe-dev|be-dev|automator) echo "role-$b" ;;
    shared|rules|knowledge|runtime|control|skills) echo "ws-$b" ;;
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

jihulab_subgroup_for_repo() {
  local repo="$1"
  case "$repo" in
    role-*) echo "roles" ;;
    openclaw|proj-*) echo "projects" ;;
    ws-skills) echo "skills" ;;
    ws-shared) echo "shared" ;;
    ws-rules) echo "rules" ;;
    ws-knowledge) echo "knowledge" ;;
    ws-runtime) echo "runtime" ;;
    ws-control) echo "control" ;;
    arc-*) echo "archive" ;;
    meta-*) echo "meta" ;;
    *) echo "misc" ;;
  esac
}

ensure_github_repo() {
  local repo="$1"
  local code
  code=$(curl -s -o "/tmp/create_gh_${repo}.json" -w "%{http_code}" \
    -X POST "https://api.github.com/orgs/${GITHUB_ORG}/repos" \
    -H "Authorization: token ${GITHUB_TOKEN}" \
    -H "Accept: application/vnd.github+json" \
    -d "{\"name\":\"${repo}\",\"private\":true}")
  if [[ "$code" != "201" && "$code" != "422" ]]; then
    echo "[ERROR] GitHub 创建仓失败 $repo http=$code"
    cat "/tmp/create_gh_${repo}.json"
    return 1
  fi
}

resolve_jihulab_group_id() {
  local group_path="$1"
  local enc
  enc="$(urlencode "$group_path")"
  curl -s -H "PRIVATE-TOKEN: ${JIHULAB_TOKEN}" "${JIHULAB_BASE}/api/v4/groups/${enc}" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("id", ""))'
}

ensure_jihulab_repo() {
  local repo="$1"
  [[ "$ENABLE_JIHULAB" == "1" ]] || return 0

  local subgroup
  subgroup="$(jihulab_subgroup_for_repo "$repo")"
  local ns_path="${JIHULAB_ROOT_PATH}/${subgroup}"
  local project_path="${ns_path}/${repo}"
  local project_enc
  project_enc="$(urlencode "$project_path")"
  local code
  code=$(curl -s -o "/tmp/jh_get_${repo}.json" -w "%{http_code}" \
    -H "PRIVATE-TOKEN: ${JIHULAB_TOKEN}" \
    "${JIHULAB_BASE}/api/v4/projects/${project_enc}")
  if [[ "$code" == "200" ]]; then
    return 0
  fi

  local gid
  gid="$(resolve_jihulab_group_id "$ns_path")"
  if [[ -z "$gid" ]]; then
    echo "[ERROR] JiHuLab 组不存在或 PAT 无权限：${ns_path}"
    return 1
  fi

  code=$(curl -s -o "/tmp/jh_create_${repo}.json" -w "%{http_code}" \
    -X POST "${JIHULAB_BASE}/api/v4/projects" \
    -H "PRIVATE-TOKEN: ${JIHULAB_TOKEN}" \
    --data-urlencode "name=${repo}" \
    --data-urlencode "path=${repo}" \
    --data-urlencode "namespace_id=${gid}" \
    --data-urlencode "visibility=private")
  if [[ "$code" != "201" && "$code" != "409" && "$code" != "400" ]]; then
    echo "[ERROR] JiHuLab 创建仓失败 $repo http=$code"
    cat "/tmp/jh_create_${repo}.json"
    return 1
  fi
}

push_repo() {
  local path="$1"
  local repo="$2"
  cd "$path"

  [[ -d .git ]] || git init -b main >/dev/null

  if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
    [[ -f README.md ]] || echo "# $repo" > README.md
    git add -A
    git commit -m "初始化仓库：${repo}" >/dev/null || true
  fi

  git add -A
  if ! git diff --cached --quiet; then
    local msg
    msg="自动同步：$(date '+%Y-%m-%d %H:%M') 功能与需求更新"
    git commit -m "$msg" >/dev/null || true
  fi

  local gh_remote="https://github.com/${GITHUB_ORG}/${repo}.git"
  if git remote get-url origin >/dev/null 2>&1; then
    git remote set-url origin "$gh_remote"
  else
    git remote add origin "$gh_remote"
  fi

  git -c "http.https://github.com/.extraheader=AUTHORIZATION: basic ${GITHUB_AUTH}" push -u origin main >/dev/null 2>&1 || \
  git -c "http.https://github.com/.extraheader=AUTHORIZATION: basic ${GITHUB_AUTH}" push origin main >/dev/null 2>&1

  if [[ "$ENABLE_JIHULAB" == "1" ]]; then
    local subgroup
    subgroup="$(jihulab_subgroup_for_repo "$repo")"
    local jh_path="${JIHULAB_ROOT_PATH}/${subgroup}/${repo}"
    local jh_remote="${JIHULAB_BASE}/${jh_path}.git"
    if git remote get-url jihulab >/dev/null 2>&1; then
      git remote set-url jihulab "$jh_remote"
    else
      git remote add jihulab "$jh_remote"
    fi

    git push "https://oauth2:${JIHULAB_TOKEN}@jihulab.com/${jh_path}.git" main >/dev/null 2>&1
  fi

  if [[ "$ENABLE_JIHULAB" == "1" ]]; then
    echo "[OK] ${path} -> ${repo} (GitHub + JiHuLab)"
  else
    echo "[OK] ${path} -> ${repo} (GitHub)"
  fi
}

while IFS= read -r d; do
  [[ -d "$d" ]] || continue
  base="$(basename "$d")"
  [[ "$base" == "repos" ]] && continue
  [[ "$base" == .* ]] && continue
  repo="$(repo_name_for_path "$d")"
  ensure_github_repo "$repo"
  ensure_jihulab_repo "$repo"
  push_repo "$d" "$repo"
done < <(find "$WORKSPACE" -mindepth 1 -maxdepth 1 -type d | sort)

if [[ -d "$WORKSPACE/repos" ]]; then
  while IFS= read -r d; do
    base="$(basename "$d")"
    [[ "$base" == .* ]] && continue
    repo="$(repo_name_for_path "$d")"
    ensure_github_repo "$repo"
    ensure_jihulab_repo "$repo"
    push_repo "$d" "$repo"
  done < <(find "$WORKSPACE/repos" -mindepth 1 -maxdepth 1 -type d | sort)
fi

echo "[DONE] 自动中文推送完成"