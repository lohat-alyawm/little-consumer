#!/bin/sh
# نشر اللعبة: كل نشر بياخد رقم نسخة جديد، والصفحة بتعيد تحميل نفسها لو النسخة اللي على الجهاز قديمة
set -e
cd "$(dirname "$0")"
ID=$(date -u +%Y%m%d%H%M%S)
printf '%s' "$ID" > version.txt
python3 - "$ID" <<'PY'
import io,re,sys
b=sys.argv[1]
p='index.html'; s=io.open(p,encoding='utf-8').read()
s=re.sub(r'var BUILD="[^"]*";', 'var BUILD="%s";' % b, s, count=1)
io.open(p,'w',encoding='utf-8').write(s)
PY
git add -A
git -c user.name=lohat-alyawm -c user.email=hvgpor@mail.instinct.com commit -q -m "${1:-deploy: build $ID}"
GIT_SSH_COMMAND='ssh -i /tmp/gh_key -o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes -o UserKnownHostsFile=/tmp/known_hosts' \
  git push git@github.com:lohat-alyawm/little-consumer.git HEAD:main
echo "deployed build $ID"
