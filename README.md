# Python 开发部署实训作业

根路径由 config/urls.py 处理。Gunicorn 在容器内监听 0.0.0.0:8000，Docker 将宿主机 8000 端口映射到容器的 8000 端口。首页返回 UTF-8 纯文本 `Python 开发部署实训作业`。无需数据库。

## 本地运行

使用 Python 3.11、Django 4.2.30 和 Gunicorn 23.0.0。部署主机使用 Linux，需安装 Git、Docker 和 curl。以下命令均在包含 manage.py 的项目根目录执行。

```sh
python3 --version
git --version
docker version
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
python manage.py check
python manage.py test config
python manage.py runserver 127.0.0.1:8000
```

打开 http://127.0.0.1:8000/ 核对文字。按 Ctrl+C 停止开发服务，释放端口。

## Git 与 GitHub

在 GitHub 新建空仓库 django-homework。以下命令适用于解压的源码，请先将 USERNAME 换成自己的用户名。若已经有本地提交，从添加远程仓库开始。

```sh
git init -b main
git add .
git commit -m "Implement Django homepage and Docker deployment"
git remote add origin https://github.com/USERNAME/django-homework.git
git push -u origin main
```

推送后在 GitHub 的 Actions 中查看 Linux Docker 验证。流程执行两遍脚本，检查容器确实被替换，并从宿主机核对返回值。运行结束后临时主机会释放。

## Linux 手动部署

将 USERNAME 替换后执行。若已克隆，直接进入仓库目录。

```sh
git clone https://github.com/USERNAME/django-homework.git
cd django-homework
docker build -t django-homework:latest .
docker run -d --name django-homework -p 8000:8000 django-homework:latest
docker ps
docker logs django-homework
curl -i http://127.0.0.1:8000/
```

首次启动稍等几秒，应收到 HTTP 200 和指定文字。手动部署和下面的脚本可任选其一。脚本会替换同名容器。

## 自动部署与更新

在 Linux 的 main 分支克隆目录执行。若从其他电脑访问，请将下方示例 IP 换成服务器实际 IP。仅本机验证可省略第一行。

```sh
export DJANGO_ALLOWED_HOSTS="localhost,127.0.0.1,192.0.2.10"
sh deploy.sh
docker ps
curl -i http://127.0.0.1:8000/
```

浏览器访问 http://服务器IP:8000/ 。每次代码推送后，在部署主机同一目录重新执行 sh deploy.sh。脚本先拉取当前跟踪分支，再构建镜像，成功后替换旧容器并检查响应。拉取或构建失败会停止，替换后启动失败请查看日志。新终端需重新设置自定义主机名。

## 排错

- 端口冲突时先停止开发服务，用 docker ps 检查端口占用。
- 返回 400 时核对 DJANGO_ALLOWED_HOSTS 是否包含浏览器使用的 IP 或域名，不带协议及端口。
- 容器退出时用 docker ps -a 和 docker logs django-homework 查看原因。
- 拉取失败时用 git status 和 git branch -vv 检查工作区、上游分支及仓库访问权限。
- 停止服务可执行 docker stop django-homework。
