#!/usr/bin/env bash
set -euo pipefail

JH_BASE="https://jihulab.com"
ROOT_NS="deosiree-openclaw/workspace"
README_CRED="/home/huiyan/users/git_user/README.md"

extract_token() {
  python3 - <<'PY'
import re
s=open('/home/huiyan/users/git_user/README.md','r',encoding='utf-8').read()
m=re.search(r'jihulab\s*pat\s*[：:]\s*```\s*(.*?)\s*```', s, re.S|re.I)
print(m.group(1).strip() if m else '')
PY
}

urlencode(){ python3 - "$1" <<'PY'
import urllib.parse,sys
print(urllib.parse.quote(sys.argv[1], safe=''))
PY
}

subgroup_for_repo(){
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
    *) echo "projects" ;;
  esac
}

TOKEN="$(extract_token)"
if [[ -z "$TOKEN" ]]; then
  echo "[ERROR] 未找到 JiHuLab PAT: $README_CRED"
  exit 1
fi

root_code=$(curl -s -o /tmp/jh_root.json -w '%{http_code}' -H "PRIVATE-TOKEN: $TOKEN" "${JH_BASE}/api/v4/groups/$(urlencode "$ROOT_NS")")
if [[ "$root_code" != "200" ]]; then
  echo "[ERROR] 根组不存在：$ROOT_NS"
  cat /tmp/jh_root.json
  exit 1
fi
root_id=$(python3 -c "import json;print(json.load(open('/tmp/jh_root.json'))['id'])")

echo "[INFO] root group id: $root_id"
for sg in roles projects skills shared rules knowledge runtime control archive meta; do
  code=$(curl -s -o "/tmp/jh_group_${sg}.json" -w '%{http_code}' -H "PRIVATE-TOKEN: $TOKEN" "${JH_BASE}/api/v4/groups/$(urlencode "$ROOT_NS/$sg")")
  if [[ "$code" != "200" ]]; then
    c2=$(curl -s -o "/tmp/jh_group_create_${sg}.json" -w '%{http_code}' -X POST "${JH_BASE}/api/v4/groups" -H "PRIVATE-TOKEN: $TOKEN" --data-urlencode "name=${sg}" --data-urlencode "path=${sg}" --data-urlencode "parent_id=${root_id}")
    echo "[INFO] create subgroup ${sg}: http=${c2}"
  fi
done

repos=(
  role-master role-fe-dev role-be-dev role-automator
  openclaw proj-frontend-slides proj-energy-cloud-platform
  ws-skills ws-shared ws-rules ws-knowledge ws-runtime ws-control
  arc-workspace meta-roles
)

for repo in "${repos[@]}"; do
  subgroup="$(subgroup_for_repo "$repo")"
  target_path="${ROOT_NS}/${subgroup}/${repo}"
  flat_path="deosiree-openclaw/${repo}"

  tcode=$(curl -s -o "/tmp/jh_t_${repo}.json" -w '%{http_code}' -H "PRIVATE-TOKEN: $TOKEN" "${JH_BASE}/api/v4/projects/$(urlencode "$target_path")")
  if [[ "$tcode" == "200" ]]; then
    echo "[SKIP] already target: $target_path"
    continue
  fi

  fcode=$(curl -s -o "/tmp/jh_f_${repo}.json" -w '%{http_code}' -H "PRIVATE-TOKEN: $TOKEN" "${JH_BASE}/api/v4/projects/$(urlencode "$flat_path")")
  if [[ "$fcode" != "200" ]]; then
    echo "[MISS] not found at flat path: $flat_path"
    continue
  fi

  pid=$(python3 -c "import json;print(json.load(open('/tmp/jh_f_${repo}.json'))['id'])")
  mcode=$(curl -s -o "/tmp/jh_m_${repo}.json" -w '%{http_code}' -X PUT "${JH_BASE}/api/v4/projects/${pid}/transfer?namespace=${ROOT_NS}/${subgroup}" -H "PRIVATE-TOKEN: $TOKEN" -d '')
  if [[ "$mcode" == "200" ]]; then
    echo "[OK] moved ${repo} -> ${target_path}"
  else
    echo "[ERROR] move failed ${repo} http=${mcode}"
    cat "/tmp/jh_m_${repo}.json"
  fi
done

echo "[DONE] migrate_jihulab_workspace"