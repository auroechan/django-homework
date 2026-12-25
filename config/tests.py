from django.test import SimpleTestCase


class HomeTest(SimpleTestCase):
    def test_home(self):
        response = self.client.get("/", HTTP_HOST="localhost:8000")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.content.decode("utf-8"), "Python 开发部署实训作业")
