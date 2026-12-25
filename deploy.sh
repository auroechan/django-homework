#!/bin/sh
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
command -v git >/dev/null
command -v docker >/dev/null
# 有未提交修改时停止，避免覆盖本地工作。
[ -z "$(git status --porcelain)" ] || { echo "请先提交或处理本地修改"; exit 1; }
git pull --ff-only
# 构建成功后才替换旧容器。
docker build -t django-homework:latest .
if docker container inspect django-homework >/dev/null 2>&1; then
    docker rm -f django-homework
fi
docker run -d --name django-homework --restart unless-stopped \
    -p 8000:8000 \
    -e DJANGO_ALLOWED_HOSTS="${DJANGO_ALLOWED_HOSTS:-localhost,127.0.0.1,[::1]}" \
    -e DJANGO_SECRET_KEY="${DJANGO_SECRET_KEY:-classroom-demo-key-do-not-use-for-real-data}" \
    django-homework:latest
# 等待实际响应，失败时打印日志并返回错误。
i=0
while [ "$i" -lt 30 ]; do
    if docker exec django-homework python -c "import urllib.request; r=urllib.request.urlopen('http://127.0.0.1:8000/', timeout=2); assert r.read().decode() == 'Python 开发部署实训作业'" 2>/dev/null; then
        echo "部署成功：请访问 http://服务器IP:8000/"
        exit 0
    fi
    i=$((i + 1))
    sleep 1
done
docker logs django-homework
exit 1
