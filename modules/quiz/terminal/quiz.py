#!/usr/bin/env python3
# dojo-summary: the pre/post quiz: what you know before the workshop and after
"""dojo quiz: the same short quiz at the start and the end, so you (and the facilitator) can see what you learned.

  dojo quiz pre               take the quiz before the workshop (once; it shows your score, not the answers)
  dojo quiz post              take it again at the end (once; it shows every answer and why)
  dojo quiz status            your scores so far
  dojo quiz pre|post --answers abcdabcdab   give every answer at once (a letter per question, in order)

It is not graded and nobody is ranked by it. A blank answer or a guess is fine at the start: "I don't know yet"
is the point. Proves who you are with your own Forgejo token (~/.git-credentials). Stdlib only.
"""
import json
import os
import sys
import urllib.error
import urllib.request

BASE = os.environ.get("QUIZ_URL", "http://quiz:8080")
HOST = "git-server:3000"
HOME = os.path.expanduser("~")


def token():
    try:
        with open(os.path.join(HOME, ".git-credentials")) as f:
            for line in f:
                line = line.strip().replace("%3a", ":").replace("%3A", ":")
                if line.startswith("http://") and line.endswith("@" + HOST):
                    return line[len("http://"):-len("@" + HOST)].split(":", 1)[1]
    except (OSError, IndexError):
        pass
    return None


def call(action, body):
    tok = token()
    if not tok:
        return 0, {"error": "no Forgejo token in ~/.git-credentials"}
    req = urllib.request.Request(BASE + "/api/student/" + action, data=json.dumps(body).encode(), method="POST",
                                 headers={"Authorization": "token " + tok, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=15) as r:
            return r.status, json.load(r)
    except urllib.error.HTTPError as e:
        try:
            return e.code, json.load(e)
        except ValueError:
            return e.code, {"error": "HTTP %d" % e.code}
    except (urllib.error.URLError, OSError, ValueError) as e:
        return 0, {"error": "the quiz service is not reachable (%s)" % e}


def letter(i):
    return chr(ord("a") + i)


def ask_all(questions):
    """Prompt for each question; a blank line skips it."""
    answers = {}
    for n, q in enumerate(questions, 1):
        print("\n%d. %s" % (n, q["q"]))
        for i, c in enumerate(q["choices"]):
            print("   %s) %s" % (letter(i), c))
        while True:
            try:
                raw = input("   your answer (blank to skip): ").strip().lower()
            except EOFError:
                raw = ""
            if raw == "":
                break
            if len(raw) == 1 and 0 <= ord(raw) - ord("a") < len(q["choices"]):
                answers[q["id"]] = ord(raw) - ord("a")
                break
            print("   pick one of: " + ", ".join(letter(i) for i in range(len(q["choices"]))))
    return answers


def from_letters(questions, s):
    s = s.strip().lower()
    if len(s) != len(questions):
        sys.exit("--answers needs %d letters, one per question; you gave %d." % (len(questions), len(s)))
    out = {}
    for q, ch in zip(questions, s):
        i = ord(ch) - ord("a")
        if 0 <= i < len(q["choices"]):
            out[q["id"]] = i
    return out


def take(phase, argv):
    code, d = call("questions", {})
    if code != 200:
        sys.exit(d.get("error", "could not load the quiz"))
    st = d["status"]
    if st.get(phase) is not None:
        sys.exit("You have already taken the %s quiz: %d/%d." % (phase, st[phase], st["total"]))
    if phase == "post" and st.get("pre") is None:
        print("(You skipped the pre quiz, so there is no 'before' to compare with. That is fine.)")
    if "--answers" in argv:
        try:
            answers = from_letters(d["questions"], argv[argv.index("--answers") + 1])
        except IndexError:
            sys.exit("--answers needs a string of letters, like abcdabcdab")
    else:
        print(d["title"] + " (%d questions)" % len(d["questions"]))
        answers = ask_all(d["questions"])
    code, r = call("submit", {"phase": phase, "answers": answers})
    if code != 200:
        sys.exit(r.get("error", "could not save your answers"))
    print("\nScore: %d/%d" % (r["score"], r["total"]))
    if phase == "pre":
        print("Saved. You will see the answers, and what changed, when you take `dojo quiz post` at the end.")
        return
    if "pre" in r:
        print("Before: %d/%d, now: %d/%d (%+d)" % (r["pre"], r["total"], r["score"], r["total"], r["score"] - r["pre"]))
    for i, v in enumerate(r["review"], 1):
        print("\n%d. %s  %s" % (i, "PASS" if v["right"] else "MISS", v["q"]))
        if not v["right"]:
            print("   answer: %s" % v["answer"])
        if v["why"]:
            print("   why: %s" % v["why"])


def main(argv):
    if not argv or argv[0] in ("help", "-h", "--help"):
        print(__doc__.strip())
    elif argv[0] in ("pre", "post"):
        take(argv[0], argv[1:])
    elif argv[0] == "status":
        code, d = call("status", {})
        if code != 200:
            sys.exit(d.get("error", "could not load your status"))
        f = lambda v: "not taken" if v is None else "%d/%d" % (v, d["total"])
        print("pre: %s\npost: %s" % (f(d["pre"]), f(d["post"])))
    else:
        sys.exit("unknown quiz command %r. Try `dojo quiz help`." % argv[0])


if __name__ == "__main__":
    main(sys.argv[1:])
