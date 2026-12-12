"""quiz module service: a pre/post quiz for the class (see README.md).

Student (the `dojo quiz` command, lab network only, own Forgejo token):
  POST /api/student/{questions,status,submit}
Facilitator (route /quiz-admin, facilitator gate, prefix stripped):
  GET  /  /admin.js  /style.css   the results page
  GET  /api/summary, /api/export  per-question and per-student results, as JSON / CSV
  POST /api/reset                 {user}: let one student retake
"""
import http.server
import json
import os
import socketserver
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "..", "achievements", "service"))
sys.path[:0] = [os.path.join(HERE, "..", "_shared"), os.path.join(HERE, "_shared")]
import dojo_http  # noqa: E402
import quiz as quizlib  # noqa: E402
import identity  # noqa: E402  (the achievements service's Forgejo token -> login)

GATEWAY_TOKEN = os.environ.get("GATEWAY_TOKEN", "")
FACILITATOR = os.environ.get("FACILITATOR_USERNAME", "root")
FORGEJO_URL = os.environ.get("FORGEJO_URL", "http://git-server:3000")
STATIC = os.path.join(HERE, "static")
PAGES = {"/": "admin.html", "/admin.js": "admin.js", "/style.css": "style.css"}
quiz = None
resolver = None


def log(msg):
    print("[quiz] " + msg, flush=True)


class Handler(http.server.BaseHTTPRequestHandler):
    server_version = "quiz"

    def log_message(self, *a):
        pass

    def _json(self, code, doc):
        dojo_http.send_json(self, code, doc)

    def _body(self, limit=8192):
        try:
            n = int(self.headers.get("Content-Length") or 0)
            return json.loads(self.rfile.read(min(n, limit)) or b"{}")
        except ValueError:
            return None

    def _facilitator(self):
        return dojo_http.is_facilitator(self.headers, GATEWAY_TOKEN, FACILITATOR)

    def _student(self, action, body):
        user = resolver.resolve(self.headers.get("Authorization")) if resolver else None
        if not user:
            return self._json(401, {"error": "no valid Forgejo token"})
        if action == "questions":
            return self._json(200, {"title": quiz.title, "questions": quiz.public(), "status": quiz.status(user)})
        if action == "status":
            return self._json(200, quiz.status(user))
        if action == "submit":
            try:
                return self._json(200, quiz.submit(user, str(body.get("phase", "")), body.get("answers")))
            except quizlib.QuizError as e:
                return self._json(400, {"error": str(e)})
        self._json(404, {"error": "not found"})

    def do_GET(self):
        if self.path == "/healthz":
            return self._json(200, {"ok": True})
        if not self._facilitator():
            return self._json(403, {"error": "facilitator only"})
        if self.path in PAGES:
            name = PAGES[self.path]
            with open(os.path.join(STATIC, name), "rb") as f:
                return dojo_http.send(self, 200, f.read(), "text/html; charset=utf-8" if name.endswith("html")
                                      else "text/javascript" if name.endswith(".js") else "text/css")
        if self.path == "/api/summary":
            return self._json(200, quiz.summary())
        if self.path == "/api/export":
            return dojo_http.send(self, 200, quiz.export_csv().encode(), "text/csv",
                                  {"Content-Disposition": "attachment; filename=quiz.csv"})
        self._json(404, {"error": "not found"})

    def do_POST(self):
        body = self._body(16384)
        if body is None:
            return self._json(400, {"error": "bad json"})
        if self.path.startswith("/api/student/"):
            return self._student(self.path.rsplit("/", 1)[1], body)
        if not self._facilitator() or self.headers.get("X-Requested-With") != "dojo-admin":
            return self._json(403, {"error": "facilitator only"})
        if self.path == "/api/reset" and isinstance(body.get("user"), str):
            return self._json(200, {"ok": quiz.reset(body["user"])})
        self._json(404, {"error": "not found"})


class Server(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True


def main():
    global quiz, resolver
    workshop = os.environ.get("WORKSHOP_DIR", "/opt/workshop")
    path = os.path.join(workshop, "quiz", "questions.json")
    if not os.path.exists(path):
        log("no quiz/questions.json in this workshop: nothing to serve")
        sys.exit(1)
    quiz = quizlib.Quiz(quizlib.load_questions(path), os.path.join(os.environ.get("DATA_DIR", "/data"), "quiz.json"))
    resolver = identity.Resolver(identity.forgejo_fetch(FORGEJO_URL))
    log("%d questions" % len(quiz.questions))
    Server(("0.0.0.0", 8080), Handler).serve_forever()


if __name__ == "__main__":
    main()
