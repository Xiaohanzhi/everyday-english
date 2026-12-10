#!/usr/bin/env bash
# 情景英语 发布脚本：同步干净的 _deploy_v2 → 体积校验 → 豆包云整目录发布
# 用法： bash scripts/deploy.sh [--dry-run]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPLOY="$ROOT/_deploy_v2"
APP_ID="app_17ezea00f0p"
MAX_ZIP=50500000          # 50.5MB，给 52MB 上限留余量
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

cd "$ROOT"

echo "== 1/4 同步发布目录（只保留 index.html + assets/）"
mkdir -p "$DEPLOY/assets/img" "$DEPLOY/assets/audio"
cp -f index.html "$DEPLOY/index.html"
# 部署用素材：场景图 1400 宽 q70、漫画 800 宽 q70（见 _suggestions/v192/recompress.py）
python3 - <<'PY'
import os
from PIL import Image
root=os.getcwd(); dep=os.path.join(root,'_deploy_v2','assets','img')
def sync(src,dst,width,q):
    if not os.path.exists(src): return
    if os.path.exists(dst) and os.path.getmtime(dst) >= os.path.getmtime(src): return
    im=Image.open(src).convert('RGB')
    h=round(im.size[1]*width/im.size[0])
    im.resize((width,h), Image.LANCZOS).save(dst, quality=q, optimize=True, progressive=True)
for u in range(1,74):
    sync(f'assets/img/unit{u}.jpg',       f'_deploy_v2/assets/img/unit{u}.jpg',       1400, 70)
    sync(f'assets/img/unit{u}-comic.jpg', f'_deploy_v2/assets/img/unit{u}-comic.jpg', 800, 70)
print('图片同步完成')
PY

# 音频：部署用 32kbps 单声道（源仓库保持高码率，原始备份在 _suggestions/backup_audio_v194/）
python3 - <<'PY'
import os, subprocess
src='assets/audio'; dst='_deploy_v2/assets/audio'
os.makedirs(dst, exist_ok=True)
for name in sorted(os.listdir(src)):
    if not name.endswith('.mp3'): continue
    s=os.path.join(src,name); d=os.path.join(dst,name)
    if os.path.exists(d) and os.path.getsize(d) < os.path.getsize(s)*0.6: continue
    subprocess.run(['ffmpeg','-v','error','-y','-i',s,'-ac','1','-ar','22050',
                    '-b:a','32k','-id3v2_version','0',d], check=True)
print('音频同步完成')
PY

echo "== 2/4 清理发布目录里的非发布文件"
# 只允许 index.html 与 assets/ 两类内容；剔除备份/报告/脚本/隐藏目录
find "$DEPLOY" -mindepth 1 -maxdepth 1 \
     ! -name index.html ! -name assets -exec rm -rf {} +
find "$DEPLOY/assets" -mindepth 1 -maxdepth 1 \
     ! -name img ! -name audio -exec rm -rf {} +
find "$DEPLOY/assets/img" -type f ! -name '*.jpg' -delete
find "$DEPLOY/assets/audio" -type f ! -name '*.mp3' -delete

echo "== 3/4 体积校验（zip 上限 ${MAX_ZIP} B）"
TMPZ="$(mktemp -u /tmp/eea_deploy_XXXX.zip)"
( cd "$DEPLOY" && zip -r -q "$TMPZ" . )
SIZE=$(stat -c%s "$TMPZ")
FILES=$( ( cd "$DEPLOY" && find . -type f | wc -l ) )
echo "   zip = ${SIZE} B，文件 ${FILES} 个"
rm -f "$TMPZ"
if [ "$SIZE" -gt "$MAX_ZIP" ]; then
  echo "❌ 体积超限：${SIZE} B > ${MAX_ZIP} B，已中止发布。"
  echo "   请先压缩素材（音频 32kbps 单声道 / 图片体积）后重试。"
  exit 2
fi
if [ "$DRY_RUN" = "1" ]; then
  echo "✅ 校验通过（dry-run，不发布）"
  exit 0
fi

echo "== 4/4 发布到豆包云应用 ${APP_ID}"
cd "$DEPLOY"
lark-cli apps +deploy --dir . --app-id "$APP_ID"
