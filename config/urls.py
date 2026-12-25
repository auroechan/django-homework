from django.urls import path
from django.http import HttpResponse


def index(request):
    return HttpResponse("Python 开发部署实训作业", content_type="text/plain; charset=utf-8")


urlpatterns = [path("", index)]
