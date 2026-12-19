#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

REPO_URL="${1:-https://github.com/fasterpsu/bw1take-scripts.git}"

if [ ! -d .git ]; then
  git init -b main
fi

git config user.name "fasterpsu"
git config user.email "fasterpsu@users.noreply.github.com"

# Regenerate standalone offline copy into reports/ automatically on every update!
python3 - << 'PY'
import os
html = open("index.html", encoding="utf-8").read()
js = open("scripts-data.js", encoding="utf-8").read()
standalone = html.replace('<script src="./scripts-data.js"></script>', f"<script>\n{js}\n</script>")
rep = "../reports/BW1Take_Mobile_Scripts_12SKUs.html"
if os.path.isdir("../reports"):
    open(rep, "w", encoding="utf-8").write(standalone)
    print("Updated standalone report:", rep)
PY

git add index.html scripts-data.js .nojekyll README.md deploy_github.sh
git commit -m "chore(scripts): update BW1Take mobile teleprompter scripts" || echo "No new changes to commit"

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "${REPO_URL}"
else
  git remote add origin "${REPO_URL}"
fi

git push -u origin main
echo "✅ อัปเดตขึ้น GitHub เรียบร้อย! เปิดดูบนมือถือได้ที่ GitHub Pages ของ Repo นี้"
