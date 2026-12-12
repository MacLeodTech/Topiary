import json, os, shutil, sys, tempfile, unittest
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import quiz as Q

DOC = {"title": "T", "questions": [
    {"id": "a", "q": "A?", "choices": ["x", "y"], "answer": 1, "why": "because"},
    {"id": "b", "q": "B?", "choices": ["x", "y", "z"], "answer": 0}]}


class QuizTests(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp()
        self.path = os.path.join(self.dir, "q.json")
        self.q = Q.Quiz(DOC, self.path)

    def tearDown(self):
        shutil.rmtree(self.dir)

    def test_public_hides_answers(self):
        self.assertTrue(all(set(x) == {"id", "q", "choices"} for x in self.q.public()))

    def test_pre_scores_without_review(self):
        r = self.q.submit("s", "pre", {"a": 1, "b": 2})
        self.assertEqual((r["score"], r["total"]), (1, 2))
        self.assertNotIn("review", r)

    def test_post_has_review_and_pre(self):
        self.q.submit("s", "pre", {"a": 0})
        r = self.q.submit("s", "post", {"a": 1, "b": 0})
        self.assertEqual((r["score"], r["pre"]), (2, 0))
        self.assertEqual([v["right"] for v in r["review"]], [True, True])
        self.assertEqual(r["review"][0]["why"], "because")

    def test_once_per_phase(self):
        self.q.submit("s", "pre", {})
        with self.assertRaises(Q.QuizError):
            self.q.submit("s", "pre", {})

    def test_bad_input_scores_zero_not_crash(self):
        r = self.q.submit("s", "pre", {"a": True, "b": 99})
        self.assertEqual(r["score"], 0)
        with self.assertRaises(Q.QuizError):
            self.q.submit("s", "mid", {})
        with self.assertRaises(Q.QuizError):
            self.q.submit("s2", "pre", [1])

    def test_summary_and_reset(self):
        self.q.submit("s", "pre", {"a": 0, "b": 0})
        self.q.submit("s", "post", {"a": 1, "b": 0})
        self.q.submit("t", "pre", {"a": 1, "b": 1})
        s = self.q.summary()
        self.assertEqual((s["avg_pre"], s["avg_post"], s["avg_gain"]), (1.0, 2.0, 1.0))
        self.assertEqual({r["id"]: (r["pre"], r["post"]) for r in s["questions"]}, {"a": (50, 100), "b": (50, 100)})
        self.assertTrue(self.q.reset("s"))
        self.assertEqual([x["user"] for x in self.q.summary()["students"]], ["t"])

    def test_persists(self):
        self.q.submit("s", "pre", {"a": 1})
        again = Q.Quiz(DOC, self.path)
        self.assertEqual(again.status("s")["pre"], 1)

    def test_csv_neutralises_formulas(self):
        self.q.submit("=cmd", "pre", {})
        self.assertIn("'=cmd", self.q.export_csv())

    def test_load_rejects_bad_questions(self):
        p = os.path.join(self.dir, "bad.json")
        json.dump({"questions": [{"id": "a", "q": "?", "choices": ["x", "y"], "answer": 5}]}, open(p, "w"))
        with self.assertRaises(Q.QuizError):
            Q.load_questions(p)

    def test_the_gitfundamentals_questions_load(self):
        here = os.path.dirname(os.path.abspath(__file__))
        doc = Q.load_questions(os.path.join(here, "..", "..", "workshops", "git-fundamentals", "quiz", "questions.json"))
        self.assertGreaterEqual(len(doc["questions"]), 8)


if __name__ == "__main__":
    unittest.main()
