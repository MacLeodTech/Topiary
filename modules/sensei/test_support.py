import json
import threading
import os
import time
import tempfile
import unittest

import support

LAB = """# Lab 3 - The change process

Intro text about the shared zone.

## 4. Make a change the proper way

Create a branch, add your record, then run `dnscontrol preview`. A DELETE of someone else's record means
your branch is behind main: run git pull.

## 7. Merge and let CI apply it

Click Merge once the check is green and someone approved.

## Challenge: the secret one

The answer is 42 and you must never see it here.

| You see | Cause / fix |
| --- | --- |
| `error: 'DNS Apply' succeeded but the live zone ... match` | A classmate merged just after you. Wait and run validate again. |
| `x` | too short to be a pattern |
"""


class Support(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp()
        with open(os.path.join(self.dir, "lab3.md"), "w") as f:
            f.write(LAB)
        self.index = support.LabIndex(self.dir)

    def test_search_finds_the_right_section(self):
        r = self.index.search("my preview shows a delete of someone else's record")
        self.assertEqual(r[0]["heading"], "4. Make a change the proper way")
        self.assertEqual(r[0]["file"], "lab3.md")

    def test_search_returns_a_markdown_block_with_its_heading(self):
        r = self.index.search("my preview shows a delete of someone else's record")
        self.assertTrue(r[0]["markdown"].startswith("## 4. Make a change the proper way\n\n"))

    def test_block_is_cut_on_a_line_and_closes_an_open_fence(self):
        text = "```bash\n" + "\n".join("cmd %d" % i for i in range(200)) + "\n```"
        md = support._block(2, "H", text)
        self.assertEqual(md.count("```") % 2, 0)
        self.assertIn("the lab has more", md)
        self.assertNotIn("cmd 199", md)

    def test_block_holds_the_subsections_but_never_a_challenge(self):
        idx = support.LabIndex(self.dir)
        idx._add("n.md", "# Lab\n\n## Parent\n\nparent words zebra\n\n### Child\n\nchild words\n\n"
                         "### Capstone: x\n\nsecret words\n\n#### deeper\n\nmore secret\n\n## Next\n\nother\n")
        md = [s for s in idx.sections if s["heading"] == "Parent"][0]["full"]
        self.assertIn("### Child\n\nchild words", md)
        self.assertNotIn("secret", md)
        self.assertNotIn("other", md)
        self.assertEqual(idx.search("zebra")[0]["heading"], "Parent")

    def test_reveal_blocks_stay_out_of_the_index(self):
        idx = support.LabIndex(self.dir)
        idx._add("r.md", "# Lab\n\n## Step\n\nPredict the output of quokka.\n\n"
                         "<!-- dojo-reveal: Show the answer -->\n\nhidden walrus answer\n\n<!-- /dojo-reveal -->\n\nafter text\n")
        sec = [s for s in idx.sections if s["heading"] == "Step"][0]
        self.assertNotIn("walrus", sec["full"])
        self.assertNotIn("dojo-reveal", sec["full"])
        self.assertIn("after text", sec["full"])

    def test_ready_answers_match_common_questions(self):
        a = support.Answers.load([os.path.join(os.path.dirname(os.path.abspath(__file__)), "answers", "shared.json")])
        for q, want in [("how do I undo a pushed change", "undo-pushed"), ("revert my last push", "undo-pushed"),
                        ("why can't I push to main", "push-main"), ("how do I make a new branch", "branch"),
                        ("I have a merge conflict", "conflict"), ("discard my changes to a file", "discard-changes"),
                        ("how to get the latest main", "get-latest")]:
            self.assertEqual((a.find(q) or {}).get("id"), want, q)
        self.assertIsNone(a.find("kubernetes ingress controller"))
        self.assertIsNone(a.find("what is a CNAME record"))

    def test_every_answers_examples_still_find_that_answer(self):
        """Each answer lists questions that must reach it, so a new answer cannot quietly steal an older one's."""
        here = os.path.dirname(os.path.abspath(__file__))
        shared = os.path.join(here, "answers", "shared.json")
        mine = [os.path.join(here, "..", "..", "workshops", d, "sensei", "answers.json")
                for d in sorted(os.listdir(os.path.join(here, "..", "..", "workshops")))]
        for path in [shared] + [p for p in mine if os.path.exists(p)]:
            with open(path, encoding="utf-8") as f:
                entries = json.load(f)["answers"]
            a = support.Answers.load([path, shared])
            for e in entries:
                for q in e.get("examples", []):
                    with self.subTest(answer=e["id"], question=q):
                        self.assertEqual((a.find(q) or {}).get("id"), e["id"])

    def test_terminal_and_class_answers_do_not_steal_git_questions(self):
        """The broad everyday answers (copy, paste, behind, edit a file) must leave real git questions to the git answers."""
        here = os.path.dirname(os.path.abspath(__file__))
        a = support.Answers.load([os.path.join(here, "..", "..", "workshops", "git-fundamentals", "sensei", "answers.json"),
                                  os.path.join(here, "answers", "shared.json")])
        everyday = {"what-next", "caught-up", "terminal-stuck", "copy-paste", "where-am-i", "open-file", "shell-basics",
                    "lost-work", "what-can-sensei"}
        for q in ["how do I copy a commit to another branch", "I skipped a commit in the rebase", "my branch is behind origin",
                  "how do I delete a file from git", "how do I move a file in git", "how do I create a file and commit it",
                  "what branch is this commit on", "how do I edit an old commit", "how do I copy a file from another branch",
                  "what does git rm do", "the remote is ahead and my branch is behind"]:
            with self.subTest(question=q):
                self.assertNotIn((a.find(q) or {}).get("id"), everyday)

    def test_every_pattern_examples_still_match_that_pattern(self):
        """Real error output each pattern must recognise, with the lab-derived and shared tables loaded as on the server."""
        here = os.path.dirname(os.path.abspath(__file__))
        shared = os.path.join(here, "patterns", "shared.json")
        wsdir = os.path.join(here, "..", "..", "workshops")
        mine = [(d, os.path.join(wsdir, d, "sensei", "patterns.json")) for d in sorted(os.listdir(wsdir))]
        for d, path in [("", shared)] + [m for m in mine if os.path.exists(m[1])]:
            with open(path, encoding="utf-8") as f:
                entries = json.load(f)["patterns"]
            lab_dir = os.path.join(wsdir, d, "content", "lab") if d else None
            table = support.Patterns.load(lab_dir, [path, shared])
            for e in entries:
                for text in e.get("examples", []):
                    with self.subTest(pattern=e["id"], text=text):
                        got = (table.match("$ git something\n" + text + "\n") or {}).get("id", "")
                        # the lab's own "You see" table (ids like lab6.md:25) may already cover the same message
                        self.assertTrue(got == e["id"] or (":" in got and got.startswith("lab")), got)

    def test_git_fundamentals_answers_route_the_questions_its_labs_invite(self):
        here = os.path.dirname(os.path.abspath(__file__))
        a = support.Answers.load([os.path.join(here, "..", "..", "workshops", "git-fundamentals", "sensei", "answers.json"),
                                  os.path.join(here, "answers", "shared.json")])
        for q, want in [("how do I undo my last commit", "which-undo"), ("how do I undo a pushed change", "undo-pushed"),
                        ("difference between stash pop and apply", "stash"), ("I committed on main by mistake", "wrong-branch"),
                        ("how do I hide a file from git", "ignore"), ("who changed this line", "history"),
                        ("how do I compare two branches", "compare"), ("what does git switch do", "switch-restore"),
                        ("what is a fast-forward", "combine"), ("should I merge or rebase", "combine"),
                        ("my push was rejected fetch first", "pull-diverged"), ("need to specify how to reconcile divergent branches", "pull-diverged"),
                        ("how do I cherry-pick one commit", "cherry-pick"), ("I'm in detached HEAD state", "detached-head"),
                        ("how do I tag a release", "tag"), ("which commit broke the build", "bisect"),
                        ("how do I commit only part of a file", "add-patch"), ("how do I amend my last commit", "amend"),
                        ("git commit says please tell me who you are", "git-setup"), ("what does git pull do", "pull-diverged"),
                        ("I lost a commit after reset hard", "reflog"), ("how do I squash commits", "squash"),
                        ("how do I use force with lease", "force-push"), ("undo a rebase", "orig-head"),
                        ("how do I use git worktree", "worktree"), ("my submodule folder is empty", "submodule"),
                        ("how do I add a pre-commit hook", "hooks"), ("my clone is huge, can I do a shallow clone", "shallow-sparse"),
                        ("how do I delete untracked files", "clean"), ("how do I make a git alias", "alias"),
                        ("how do I undo git add", "unstage"), ("how do I delete a branch", "delete-branch"),
                        ("how do I rename a branch", "rename-branch"), ("what is a pull request", "what-is-pr"),
                        ("what is origin/main", "head-origin"), ("why do I need git add", "staging-area"),
                        ("what makes a good commit message", "commit-message"), ("gitignore is not working on a tracked file", "tracked-ignore"),
                        ("I committed a password", "secret-committed"), ("how do I see a teammate's branch", "see-others-work"),
                        ("what is a branch", "what-is-branch"), ("how do I check my work", "check-work"),
                        ("I'm stuck in vim", "editor-stuck"), ("the screen shows (END)", "pager-stuck"),
                        ("how do I start the lab over", "reset-lab"), ("how do certificates work", "points-achievements"),
                        ("when do I take the quiz", "quiz")]:
            self.assertEqual((a.find(q) or {}).get("id"), want, q)
        for e in a.items:  # every pointer must name a real heading in a real lab
            if e.get("where"):
                idx = support.LabIndex(os.path.join(here, "..", "..", "workshops", "git-fundamentals", "content", "lab"))
                self.assertTrue(any(s["file"] == e["where"] and s["heading"] == e["section"] for s in idx.sections), e["id"])

    def test_workshop_answer_replaces_a_shared_one_with_the_same_id(self):
        a = support.Answers([{"id": "x", "match": ["foo"], "markdown": "workshop"},
                             {"id": "x", "match": ["foo"], "markdown": "shared"}, {"id": "bad", "match": ["("], "markdown": "m"}])
        self.assertEqual(a.find("foo")["markdown"], "workshop")
        self.assertEqual(len(a.items), 1)

    def test_nothing_matching_says_nothing(self):
        self.assertEqual(self.index.search("kubernetes ingress controller"), [])
        self.assertEqual(self.index.search("the a of"), [])

    def test_challenge_sections_are_never_searchable(self):
        self.assertEqual(self.index.search("secret answer 42"), [])

    def test_patterns_are_derived_from_troubleshooting_tables(self):
        pats = support.derive_patterns(self.dir)
        self.assertEqual(len(pats), 1)  # the one-letter row is too short to be a pattern
        m = support.Patterns(pats).match("some output\nerror: 'DNS Apply' succeeded but the live zone still doesn't match\n")
        self.assertIn("classmate merged", m["explain"])
        self.assertEqual(m["where"], "lab3.md")

    def test_the_last_error_wins_and_unknown_output_matches_nothing(self):
        p = support.Patterns([{"id": "a", "regex": "alpha", "title": "A"}, {"id": "b", "regex": "beta", "title": "B"}])
        self.assertEqual(p.match("beta first\nalpha last")["id"], "a")
        self.assertIsNone(p.match("all fine here"))

    def test_shared_patterns_load_and_recognise_git(self):
        here = os.path.dirname(os.path.abspath(__file__))
        p = support.Patterns.load(None, [os.path.join(here, "patterns", "shared.json")])
        self.assertEqual(p.match("! [remote rejected] main -> main (protected branch hook declined)")["id"], "git-protected")
        self.assertEqual(p.match("fatal: The current branch x has no upstream branch.")["id"], "git-upstream")


class Desk(unittest.TestCase):
    def setUp(self):
        self.now = [1000.0]
        self.path = os.path.join(tempfile.mkdtemp(), "help.json")
        self.desk = support.HelpDesk(self.path, clock=lambda: self.now[0])

    def test_raise_reply_inbox_close(self):
        r, problem = self.desk.raise_hand("amy", "stuck on lab 3", "$ git push\nrejected")
        self.assertEqual(problem, "")
        self.assertEqual(self.desk.open_count(), 1)
        self.assertTrue(self.desk.reply(r["id"], "pull first"))
        self.assertEqual(self.desk.open_count(), 0)
        box = self.desk.inbox("amy")
        self.assertEqual(box[0]["replies"][0]["text"], "pull first")
        self.assertEqual(self.desk.inbox("bob"), [])
        self.assertTrue(self.desk.close(r["id"]))
        self.assertEqual(self.desk.inbox("amy"), [])

    def test_notify_reports_each_facilitator_reply_once(self):
        r, _ = self.desk.raise_hand("amy", "stuck")
        self.assertEqual(self.desk.notify("amy"), [])
        self.desk.reply(r["id"], "pull first")
        self.assertEqual(self.desk.notify("bob"), [])
        self.assertEqual(self.desk.notify("amy"), [{"id": r["id"], "text": "pull first"}])
        self.assertEqual(self.desk.notify("amy"), [])
        self.assertFalse(self.desk.inbox("amy", mark_seen=False)[0]["replies"][0]["seen"])
        self.desk.reply(r["id"], "then push")
        self.assertEqual([x["text"] for x in self.desk.notify("amy")], ["then push"])

    def test_notify_is_per_surface_and_long_polls(self):
        r, _ = self.desk.raise_hand("amy", "stuck")
        self.desk.reply(r["id"], "pull first")
        self.assertEqual(len(self.desk.notify("amy", "vscode")), 1)
        self.assertEqual(self.desk.notify("amy", "vscode"), [])
        self.assertEqual(len(self.desk.notify("amy", "terminal")), 1)
        got = []
        t = threading.Thread(target=lambda: got.extend(self.desk.notify("amy", "vscode", wait=5)))
        t.start()
        time.sleep(0.2)
        self.desk.reply(r["id"], "then push")
        t.join(3)
        self.assertEqual([x["text"] for x in got], ["then push"])
        self.assertEqual(self.desk.notify("amy", "zellij", wait=0.1)[0]["text"], "pull first")

    def test_student_reply_returns_request_to_the_queue(self):
        r, _ = self.desk.raise_hand("amy", "stuck")
        self.desk.reply(r["id"], "try pull")
        self.assertEqual(self.desk.open_count(), 0)
        self.assertFalse(self.desk.reply(r["id"], "not mine", who="bob"))
        self.now[0] += 60
        self.assertTrue(self.desk.reply(r["id"], "still rejected", who="amy"))
        self.assertEqual(self.desk.open_count(), 1)
        self.assertEqual([x["from"] for x in self.desk.snapshot()[0]["replies"]], ["facilitator", "amy"])
        self.desk.close(r["id"])
        self.assertFalse(self.desk.reply(r["id"], "late", who="amy"))

    def test_empty_message_is_refused_and_flooding_is_limited(self):
        self.assertIsNone(self.desk.raise_hand("amy", "  ")[0])
        self.assertIsNotNone(self.desk.raise_hand("amy", "one")[0])
        self.assertIsNone(self.desk.raise_hand("amy", "two")[0])  # too soon
        for i in range(2):
            self.now[0] += 30
            self.assertIsNotNone(self.desk.raise_hand("amy", "more %d" % i)[0])
        self.now[0] += 30
        self.assertIsNone(self.desk.raise_hand("amy", "fourth")[0])  # three open is the cap

    def test_survives_a_restart(self):
        r, _ = self.desk.raise_hand("amy", "stuck")
        self.desk.reply(r["id"], "ok")
        again = support.HelpDesk(self.path, clock=lambda: self.now[0])
        self.assertEqual(again.inbox("amy")[0]["replies"][0]["text"], "ok")
        self.assertEqual(again.raise_hand("bob", "me too")[0]["id"], 2)


def act(**kw):
    a = {"since_cmd": 30, "since_progress": 60, "since_first": 900, "streak": 0, "cmds": 5, "fails": 0,
         "percent": 20, "complete": False}
    a.update(kw)
    return a


class RadarTests(unittest.TestCase):
    def test_flags_failing_stalled_and_quiet_worst_first(self):
        got = support.stuck({
            "ok": act(),
            "quiet1": act(since_cmd=20 * 60, since_progress=40 * 60),
            "stall1": act(since_progress=12 * 60),
            "fail1": act(streak=6),
        })
        self.assertEqual([(r["user"], r["level"]) for r in got],
                         [("fail1", "failing"), ("stall1", "stalled"), ("quiet1", "quiet")])
        self.assertIn("6 failed commands in a row", got[0]["why"][0])

    def test_mostly_failing_window_counts(self):
        got = support.stuck({"a": act(cmds=10, fails=8)})
        self.assertEqual(got[0]["level"], "failing")
        self.assertEqual(support.stuck({"a": act(cmds=10, fails=5)}), [])

    def test_leaves_out_finished_absent_and_long_gone(self):
        got = support.stuck({"done": act(streak=9, complete=True), "new": act(since_cmd=None, streak=9),
                             "gone": act(since_cmd=2 * 3600)})
        self.assertEqual(got, [])

    def test_never_progressed_counts_from_first_command(self):
        got = support.stuck({"a": act(since_progress=None, since_first=11 * 60)})
        self.assertEqual(got[0]["level"], "stalled")

    def test_marks_a_raised_hand(self):
        got = support.stuck({"a": act(streak=5)}, helping={"a"})
        self.assertTrue(got[0]["hand"])

    def test_busy_but_recent_progress_is_fine(self):
        self.assertEqual(support.stuck({"a": act(since_progress=60, streak=2)}), [])


class AchievementsClientTests(unittest.TestCase):
    def test_off_without_url_or_key(self):
        self.assertIsNone(support.Achievements("", "k").activity())
        self.assertIsNone(support.Achievements("http://a", "").progress("x"))

    def test_caches_and_quotes_the_user(self):
        calls = []
        t = [0]
        c = support.Achievements("http://a", "k", ttl=10, clock=lambda: t[0],
                                 opener=lambda p: calls.append(p) or {"students": {"x": 1}})
        self.assertEqual(c.activity(), {"x": 1})
        c.activity()
        self.assertEqual(len(calls), 1)
        t[0] = 11
        c.activity()
        self.assertEqual(len(calls), 2)
        c.progress("a b/c")
        self.assertEqual(calls[-1], "/api/sensei/progress?user=a%20b%2Fc")

    def test_unreachable_is_none(self):
        c = support.Achievements("http://a", "k", opener=lambda p: None)
        self.assertIsNone(c.activity())
        self.assertIsNone(c.progress("x"))


class CurrentLabTests(unittest.TestCase):
    def test_first_unfinished_lab_and_what_is_missing(self):
        m = lambda i, d: {"id": i, "title": "T" + i, "when": "w" + i, "done": d}
        prog = {"labs": [{"id": "l1", "title": "One", "milestones": [m("a", True)]},
                         {"id": "l2", "title": "Two", "milestones": [m("b", True), m("c", False)]}],
                "done": 2, "total": 3, "percent": 66, "complete": False}
        r = support.current_lab(prog)
        self.assertEqual(r["current"]["title"], "Two")
        self.assertEqual(r["current"]["missing"], [{"title": "Tc", "when": "wc"}])
        self.assertEqual(r["current"]["done"], ["Tb"])
        self.assertEqual(r["labs"][0], {"title": "One", "done": 1, "total": 1})

    def test_all_done_has_no_current(self):
        prog = {"labs": [{"id": "l1", "title": "One", "milestones": [{"id": "a", "title": "A", "when": "", "done": True}]}],
                "done": 1, "total": 1, "percent": 100, "complete": True}
        self.assertIsNone(support.current_lab(prog)["current"])



HINT_LAB = """# Lab 9 - x

## Stage: One

### 2. Do the thing

**Goal:** make the thing. **Done when:** it is made.

<!-- dojo-reveal: Hint 1: a nudge -->
nudge text
<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 2: the steps -->
step text
<!-- /dojo-reveal -->

<!-- dojo-reveal: Hint 3: the exact commands -->
```sh
git thing
```
<!-- /dojo-reveal -->

### 3. Other

<!-- dojo-reveal: What you should see -->
not a hint
<!-- /dojo-reveal -->

**Goal:** second goal.

<!-- dojo-reveal: Hint: the command -->
only one
<!-- /dojo-reveal -->
"""


class Hints(unittest.TestCase):
    def setUp(self):
        d = tempfile.mkdtemp()
        with open(os.path.join(d, "lab9.md"), "w") as f:
            f.write(HINT_LAB)
        self.idx = support.HintIndex(d)
        self.clock = [1000.0]
        self.desk = support.HintDesk(clock=lambda: self.clock[0])

    def test_ladders_are_grouped_under_their_goal(self):
        g = self.idx.for_lab("lab9")
        self.assertEqual([x["id"] for x in g], ["lab9:1", "lab9:2"])
        self.assertEqual(g[0]["heading"], "2. Do the thing")
        self.assertEqual(g[0]["goal"], "make the thing.")
        self.assertEqual([t["title"][:6] for t in g[0]["tiers"]], ["Hint 1", "Hint 2", "Hint 3"])
        self.assertEqual(len(g[1]["tiers"]), 1)   # a non-hint reveal does not join a ladder

    def test_find_by_number_and_id(self):
        self.assertEqual(self.idx.find("2", "lab9")["id"], "lab9:2")
        self.assertEqual(self.idx.find("lab9:1")["id"], "lab9:1")
        self.assertIsNone(self.idx.find("9", "lab9"))

    def test_each_call_gives_the_next_tier_and_stops_at_the_last(self):
        g = self.idx.find("1", "lab9")
        self.assertEqual([self.desk.next("amy", g)[0] for _ in range(4)], [1, 2, 3, 3])
        self.assertEqual(self.desk.next("bob", g)[0], 1)   # tiers are per student

    def test_deep_lists_students_on_a_last_hint_and_expires(self):
        g = self.idx.find("1", "lab9")
        for _ in range(3):
            self.desk.next("amy", g)
        self.desk.next("bob", g)
        self.assertEqual(list(self.desk.deep()), ["amy"])
        self.clock[0] += 16 * 60
        self.assertEqual(self.desk.deep(), {})

    def test_stuck_flags_a_student_on_the_last_hint(self):
        students = {"amy": {"since_cmd": 30, "since_progress": 60, "cmds": 3, "fails": 0, "percent": 10}}
        out = support.stuck(students, (), 10, {"amy": {"heading": "2. Do the thing", "minutes": 2}})
        self.assertEqual(out[0]["user"], "amy")
        self.assertIn("last hint", out[0]["why"][0])
        self.assertEqual(support.stuck(students, (), 10), [])

    def test_the_real_labs_have_hints_in_every_lab_that_asks_for_a_goal(self):
        here = os.path.dirname(os.path.abspath(__file__))
        real = support.HintIndex(os.path.join(here, "..", "..", "workshops", "git-fundamentals", "content", "lab"))
        self.assertTrue(real.for_lab("lab7") and real.for_lab("lab5"))
        for g in real.groups:
            self.assertTrue(g["heading"], g["id"])


if __name__ == "__main__":
    unittest.main()


class CommandsTests(unittest.TestCase):
    def setUp(self):
        self.c = support.Commands([
            {"cmd": "git rebase", "explain": "replay", "flags": {"-i": "interactive"}, "undo": "abort"},
            {"cmd": "git", "explain": "generic"},
            {"cmd": "git push", "explain": "upload", "flags": {"--force-with-lease": "safe"}},
            {"cmd": "", "explain": "ignored"}])

    def test_longest_prefix_wins_and_flags_are_explained(self):
        m = self.c.explain("git rebase -i HEAD~3")
        self.assertEqual(m["cmd"], "git rebase")
        self.assertEqual(m["parts"], [{"word": "-i", "explain": "interactive"}])
        self.assertEqual(m["undo"], "abort")

    def test_flag_with_a_value_and_unknown_words(self):
        m = self.c.explain("git push --force-with-lease=main origin xyz")
        self.assertEqual([p["word"] for p in m["parts"]], ["--force-with-lease"])

    def test_unknown_command_is_none(self):
        self.assertIsNone(self.c.explain("ls -la"))
        self.assertIsNone(self.c.explain(""))

    def test_bad_file_is_ignored(self):
        self.assertEqual(support.Commands.load(["/nonexistent.json"]).items, [])

    def test_the_git_table_loads_and_has_no_empty_entries(self):
        here = os.path.dirname(os.path.abspath(__file__))
        c = support.Commands.load([os.path.join(here, "..", "..", "workshops", "git-fundamentals", "sensei", "commands.json")])
        self.assertGreater(len(c.items), 20)
        self.assertIn("-i", c.explain("git rebase -i HEAD~2")["parts"][0]["word"])


class PersistTests(unittest.TestCase):
    def test_missed_and_hints_survive_a_restart(self):
        with tempfile.TemporaryDirectory() as d:
            m = support.Missed(os.path.join(d, "m.json"))
            m.record("ask", "zebra", "a", "lab2"); m.record("ask", "zebra", "b", "lab2"); m.record("ask", "zebra", "b", "lab3")
            top = support.Missed(os.path.join(d, "m.json")).top()
            self.assertEqual((top[0]["text"], top[0]["students"], top[0]["count"], top[0]["lab"]), ("zebra", 2, 3, "lab2"))
            h = support.HintDesk(path=os.path.join(d, "h.json"))
            g = {"id": "lab2:1", "lab_id": "lab2", "heading": "Step", "tiers": [{"title": "Hint 1"}, {"title": "Hint 2"}]}
            h.next("a", g); h.next("a", g); h.next("b", g)
            again = support.HintDesk(path=os.path.join(d, "h.json"))
            self.assertEqual(again.summary(), [{"lab": "lab2", "heading": "Step", "students": 2, "last": 1}])
            self.assertEqual(again.next("b", g)[0], 2)

    def test_a_damaged_file_starts_empty(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "x.json")
            with open(p, "w") as f:
                f.write("{not json")
            self.assertEqual(support.Missed(p).top(), [])
            self.assertEqual(support.HintDesk(path=p).summary(), [])


class LastCommandTests(unittest.TestCase):
    def test_long_hostile_lines_stay_fast(self):
        import time
        for junk in ("-" * 50000, "a@" + "-@-:" * 12000, "x" * 100000 + "$"):
            t0 = time.time()
            support.last_command(junk + "\nuser@host:~$ git status")
            self.assertLess(time.time() - t0, 0.5)
        self.assertEqual(support.last_command("-" * 50000 + "\nuser@host:~$ git status"), "git status")

    def test_finds_the_command_above_the_sensei_line(self):
        screen = ("testuser1@84546087fd0b:~/lab/sample-training-repo$ git push -u origin main\n"
                  "remote: ok\n"
                  "testuser1@84546087fd0b:~/lab/sample-training-repo$ git status\n"
                  "On branch main\n"
                  "testuser1@84546087fd0b:~/lab/sample-training-repo$ dojo sensei explain\n")
        self.assertEqual(support.last_command(screen), "git status")

    def test_plain_prompt_and_nothing_typed(self):
        self.assertEqual(support.last_command("$ git log --oneline\noutput\n$ "), "git log --oneline")
        self.assertEqual(support.last_command("user@h:~$ \nuser@h:~$ dojo sensei why\n"), "")
        self.assertEqual(support.last_command(""), "")

    def test_server_explains_the_last_command_from_the_screen(self):
        import server
        server.commands = support.Commands([{"cmd": "git status", "explain": "Shows the state."}])
        server.missed = support.Missed()
        r = server.explain("", "amy", "u@h:~/lab$ git status\nOn branch main\nu@h:~/lab$ dojo sensei explain\n")
        self.assertEqual(r["cmd"], "git status")
        self.assertEqual(r["match"]["explain"], "Shows the state.")
        r = server.explain("cd ~/lab && git status", "amy")
        self.assertEqual(r["match"]["explain"], "Shows the state.")
        r = server.explain("", "amy", "just some output\nand more\n")
        self.assertIsNone(r["match"])
        self.assertIn("couldn't find a command", r["message"])


class LabAwareTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        for name, body in (("lab2.md", "# Lab 2\n\n## Undo an edit\n\nUse restore to undo an edit you have not committed yet.\n"),
                           ("lab5.md", "# Lab 5\n\n## Undo an edit\n\nUse revert to undo an edit that was already committed and pushed to the server.\n")):
            with open(os.path.join(self.tmp, name), "w") as f:
                f.write(body)
        self.index = support.LabIndex(self.tmp)

    def test_the_current_lab_is_listed_first_and_flagged(self):
        first = self.index.search("undo an edit", prefer="lab5")[0]
        self.assertEqual((first["file"], first["current"]), ("lab5.md", True))
        first = self.index.search("undo an edit", prefer="lab2")[0]
        self.assertEqual((first["file"], first["current"]), ("lab2.md", True))
        self.assertFalse(any(f["current"] for f in self.index.search("undo an edit")))

    def test_the_other_lab_is_still_found(self):
        files = {f["file"] for f in self.index.search("undo an edit", prefer="lab2")}
        self.assertEqual(files, {"lab2.md", "lab5.md"})

    def test_a_tie_between_answers_goes_to_the_current_lab(self):
        a = support.Answers([{"id": "x", "markdown": "x", "match": ["undo"], "where": "lab2.md"},
                             {"id": "y", "markdown": "y", "match": ["undo"], "where": "lab5.md"}])
        self.assertEqual(a.find("undo")["id"], "x")
        self.assertEqual(a.find("undo", "lab5")["id"], "y")
        self.assertEqual(a.find("undo", "lab9")["id"], "x")
        self.assertIsNone(a.find("nothing here", "lab5"))


class StubTests(unittest.TestCase):
    def test_drafts_for_each_kind_ranked_by_reach(self):
        m = support.Missed()
        m.record("ask", "how do I squash three commits", "amy", "lab7")
        m.record("ask", "how do I squash three commits", "bo", "lab7")
        m.record("why", "fatal: weird thing 42", "amy", "lab3")
        m.record("explain", "git frobnicate --all ~/x", "bo", "lab6")
        s = m.stubs()
        a = s["answers"][0]
        self.assertEqual((a["markdown"], a["where"], a["_students"], a["examples"]), ("", "lab7.md", 2, ["how do I squash three commits"]))
        self.assertRegex("how do I squash three commits", a["match"][0])
        p = s["patterns"][0]
        self.assertRegex("fatal: weird thing 42", p["regex"])
        self.assertEqual(p["explain"], "")
        c = s["commands"][0]
        self.assertEqual((c["cmd"], c["explain"]), ("git frobnicate", ""))

    def test_a_draft_is_ignored_until_it_is_written(self):
        m = support.Missed()
        m.record("ask", "what is the weather", "amy")
        m.record("explain", "git frobnicate", "amy")
        s = m.stubs()
        self.assertIsNone(support.Answers(s["answers"]).find("what is the weather"))
        self.assertEqual(support.Commands(s["commands"]).items, [])
        s["answers"][0]["markdown"] = "It is sunny."
        self.assertEqual(support.Answers(s["answers"]).find("what is the weather")["id"], s["answers"][0]["id"])

    def test_ids_do_not_collide(self):
        m = support.Missed()
        m.record("ask", "undo it!", "a")
        m.record("ask", "undo it?", "b")
        ids = [x["id"] for x in m.stubs()["answers"]]
        self.assertEqual(len(ids), len(set(ids)))


class MissedTests(unittest.TestCase):
    def test_counts_students_and_orders_by_reach(self):
        m = support.Missed()
        m.record("ask", "how do I x", "a"); m.record("ask", "How do I   X", "b"); m.record("ask", "rare", "a"); m.record("ask", "rare", "a")
        top = m.top()
        self.assertEqual((top[0]["text"], top[0]["students"], top[0]["count"]), ("how do I x", 2, 2))
        self.assertEqual(top[1]["count"], 2)
        m.record("ask", "   ")
        self.assertEqual(len(m.top()), 2)

    def test_is_capped(self):
        m = support.Missed()
        for i in range(300):
            m.record("ask", "q%d" % i)
        self.assertEqual(len(m.items), support.Missed.MAX)

    def test_suggest_and_topics(self):
        a = support.Answers([{"id": "delete-branch", "title": "Delete a branch", "match": ["x"], "markdown": "m"},
                             {"id": "stash", "title": "Set work aside", "match": ["y"], "markdown": "m"}])
        self.assertEqual(support.suggest("remove my old branch please", a)[0]["id"], "delete-branch")
        self.assertEqual(support.suggest("zebra", a), [])
        t = support.topics(a, support.Patterns([{"id": "p", "regex": "z", "title": "T"}]), support.Commands([{"cmd": "git x", "explain": "e"}]))
        self.assertEqual((len(t["answers"]), t["errors"], t["commands"]), (2, ["T"], ["git x"]))
