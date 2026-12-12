"""The pre/post quiz: the same questions before and after the workshop, so the class gain is a number.

Pure logic, no network. One submission per student per phase (a second pre would hide what they knew;
the facilitator can reset a student). Answers are never sent to a student before they have submitted the
post quiz; the pre quiz never shows them at all, only the score.
"""
import json
import os
import tempfile
import threading
import time

PHASES = ("pre", "post")


class QuizError(Exception):
    pass


def load_questions(path):
    """Questions file: {"title": ..., "questions": [{"id","q","choices":[...],"answer":int,"why":str}]}."""
    with open(path) as f:
        doc = json.load(f)
    seen = set()
    for q in doc.get("questions", []):
        if not (q.get("id") and q.get("q") and isinstance(q.get("choices"), list) and len(q["choices"]) >= 2
                and isinstance(q.get("answer"), int) and 0 <= q["answer"] < len(q["choices"])):
            raise QuizError("bad question: %r" % (q.get("id"),))
        if q["id"] in seen:
            raise QuizError("duplicate question id %r" % q["id"])
        seen.add(q["id"])
    return doc


class Quiz:
    def __init__(self, doc, data_path=None, clock=time.time):
        self.title = doc.get("title", "Quiz")
        self.questions = doc.get("questions", [])
        self.path = data_path
        self.clock = clock
        self.lock = threading.Lock()
        self.data = {}      # user -> {"pre": {...}, "post": {...}}
        if data_path and os.path.exists(data_path):
            try:
                with open(data_path) as f:
                    self.data = json.load(f)
            except (OSError, ValueError):
                self.data = {}

    def _save(self):
        if not self.path:
            return
        d = os.path.dirname(self.path) or "."
        fd, tmp = tempfile.mkstemp(dir=d)
        with os.fdopen(fd, "w") as f:
            json.dump(self.data, f)
        os.replace(tmp, self.path)

    def public(self):
        """What a student may see: no answers, no explanations."""
        return [{"id": q["id"], "q": q["q"], "choices": q["choices"]} for q in self.questions]

    def status(self, user):
        mine = self.data.get(user, {})
        return {"title": self.title, "total": len(self.questions),
                "pre": mine["pre"]["score"] if "pre" in mine else None,
                "post": mine["post"]["score"] if "post" in mine else None}

    def submit(self, user, phase, answers):
        """answers: {question id: chosen index}. Returns the score, plus the review for the post quiz."""
        if phase not in PHASES:
            raise QuizError("phase must be pre or post")
        if not isinstance(answers, dict):
            raise QuizError("answers must be an object")
        with self.lock:
            mine = self.data.setdefault(user, {})
            if phase in mine:
                raise QuizError("you have already taken the %s quiz (score %d/%d)" % (phase, mine[phase]["score"], len(self.questions)))
            given, review, score = {}, [], 0
            for q in self.questions:
                a = answers.get(q["id"])
                a = a if isinstance(a, int) and not isinstance(a, bool) and 0 <= a < len(q["choices"]) else None
                given[q["id"]] = a
                ok = a == q["answer"]
                score += ok
                review.append({"id": q["id"], "q": q["q"], "yours": a, "correct": q["answer"], "right": ok,
                               "answer": q["choices"][q["answer"]], "why": q.get("why", "")})
            mine[phase] = {"score": score, "answers": given, "at": int(self.clock())}
            self._save()
            out = {"phase": phase, "score": score, "total": len(self.questions)}
            if phase == "post":
                out["review"] = review
                if "pre" in mine:
                    out["pre"] = mine["pre"]["score"]
            return out

    def reset(self, user):
        with self.lock:
            gone = self.data.pop(user, None) is not None
            self._save()
            return gone

    def summary(self):
        """The facilitator's view: per-question % right before and after, and each student's scores."""
        with self.lock:
            n = len(self.questions)
            per = []
            for q in self.questions:
                row = {"id": q["id"], "q": q["q"]}
                for ph in PHASES:
                    took = [u for u in self.data.values() if ph in u]
                    right = sum(1 for u in took if u[ph]["answers"].get(q["id"]) == q["answer"])
                    row[ph] = round(100 * right / len(took)) if took else None
                per.append(row)
            students, pre_all, post_all, gains = [], [], [], []
            for user in sorted(self.data):
                m = self.data[user]
                pre = m["pre"]["score"] if "pre" in m else None
                post = m["post"]["score"] if "post" in m else None
                if pre is not None:
                    pre_all.append(pre)
                if post is not None:
                    post_all.append(post)
                if pre is not None and post is not None:
                    gains.append(post - pre)
                students.append({"user": user, "pre": pre, "post": post,
                                 "gain": post - pre if pre is not None and post is not None else None})

            def avg(a):
                return round(sum(a) / len(a), 1) if a else None
            return {"title": self.title, "total": n, "questions": per, "students": students,
                    "avg_pre": avg(pre_all), "avg_post": avg(post_all), "avg_gain": avg(gains),
                    "took_pre": len(pre_all), "took_post": len(post_all)}

    def export_csv(self):
        def cell(v):
            s = "" if v is None else str(v)
            return "'" + s if s[:1] in "=+-@" else s   # neutralise spreadsheet formulas
        lines = ["user,pre,post,gain"]
        for s in self.summary()["students"]:
            lines.append(",".join(cell(s[k]) for k in ("user", "pre", "post", "gain")))
        return "\n".join(lines) + "\n"
