# Workshop best practices: what the research says

This page collects the research on how people learn hands-on technical skills, and what it means for Topiary
workshops. It answers one question: **how do we make a lab teach, instead of having students copy and paste
commands until they reach the end?**

It is a reference, not a rulebook. The rules for authors live in the [Authoring guide](authoring.md). This page
explains why those rules exist, and where the evidence is strong or weak. The work to apply it to every workshop
is planned in [`plans/LAB-OVERHAUL-PLAN.md`](plans/LAB-OVERHAUL-PLAN.md). It was compiled in December 2026 from
learning-science and computing-education research, MIT, Carnegie Mellon and Stanford work, and the author guides of
interactive-lab platforms.

> **Strength ratings used below.** **Strong**: a meta-analysis, or several randomised or controlled studies.
> **Moderate**: one controlled study, or a large correlational study. **Weak**: a framework or practitioner
> consensus without much outcome data.

## Contents

1. [The short version](#1-the-short-version)
2. [Core concepts at a glance](#2-core-concepts-at-a-glance)
3. [The problem: cookbook labs](#3-the-problem-cookbook-labs)
4. [How much guidance? Fading support](#4-how-much-guidance-fading-support)
5. [Making each step make students think](#5-making-each-step-make-students-think)
6. [Memory: recall, spacing, mixing](#6-memory-recall-spacing-mixing)
7. [Structuring a lab and a session](#7-structuring-a-lab-and-a-session)
8. [Feedback, checks and hints](#8-feedback-checks-and-hints)
9. [Debugging, reflection and transfer to real work](#9-debugging-reflection-and-transfer-to-real-work)
10. [Collaboration, motivation and CTFs](#10-collaboration-motivation-and-ctfs)
11. [What interactive-lab platforms do](#11-what-interactive-lab-platforms-do)
12. [Measuring whether it worked](#12-measuring-whether-it-worked)
13. [Lab design checklist](#13-lab-design-checklist)
14. [How Topiary measured up (December 2026 audit)](#14-how-topiary-measured-up-december-2026-audit)
15. [References](#15-references)

---

## 1. The short version

- **Step-by-step recipe labs teach almost nothing on their own.** Students reach the right end state without
  forming a mental model of what they did.
- **Leaving students to work it out alone fails too.** Unguided discovery is worse than plain instruction for
  beginners.
- **What works is support that fades.** Give full worked steps early. Then leave the last step blank, then the last
  two. In the end give only the goal and how success is checked. Let experienced students skip ahead.
- **Make every important step a small thinking task.** Ask for a prediction before running, and a "why did that
  happen?" after. Change something that works. Choose between two options and justify the choice.
- **Recall beats rereading.** Open each lab with a no-notes warm-up on the previous one. Put a short check question
  every 10–15 minutes.
- **Feedback at each step, in tiers.** Checks should say what is wrong and what to do next. Hints should go nudge,
  then concept, then exact command, and the system should offer them, not only wait to be asked.
- **Reflection and the link to real work make it stick.** Ask "what did you predict wrong?" and "where does this
  apply in your job?".
- **Measure learning, not how it felt.** Active learning feels less effective to students even when it works
  better.

## 2. Core concepts at a glance

The ideas that come up again and again in this field, in one place. Each row says what the concept means, what it
implies for a lab, and where this page covers it. A few are standard background that this research pass did not
re-check against the original papers; they are marked *(background)* and listed with references in §15.

### How the mind handles new material

| Concept | What it means | What it means for a lab | More |
|---|---|---|---|
| **Cognitive load theory** (Sweller) | Working memory holds only a few new items at once. Load is *intrinsic* (the difficulty of the material itself), *extraneous* (caused by poor presentation) or *germane* (the effort of building understanding). Cut the extraneous load so there is room for the rest. | One new idea per step. No hunting between the slides, the lab and the terminal for the information one step needs. Automate setup that isn't the learning goal. | §4 |
| **Split attention and redundancy** | Making learners combine two separate sources (a diagram here, its explanation there) adds load. Saying the same thing twice in two forms also adds load. | Put the explanation next to the command or diagram it explains. Don't read slide text aloud word for word. | §4 |
| **Schemas and mental models** | Experts store knowledge as connected chunks ("schemas") they can apply as a unit. Beginners don't have them yet, so everything is separate pieces. | Teach the model explicitly (working tree, index, local, remote, controller, actual state) and keep coming back to it. | §5 |
| **Notional machine** (Sorva) | A beginner's model of what the system does when a command runs. Without one, commands are magic spells. | Ask "which of these places has commit X now?" before running the command that checks. | §5 |
| **Prior knowledge and misconceptions** (*How People Learn*) | Learners arrive with existing ideas. If those aren't engaged, they fall back on them after class. | Surface common wrong ideas with check questions whose wrong answers are those ideas. | §9 |
| **Expertise reversal** (Kalyuga) | Support that helps beginners slows experts down. | A "fast lane" and per-student hints rather than one fixed level. | §4 |

### How guidance should change over time

| Concept | What it means | What it means for a lab | More |
|---|---|---|---|
| **Scaffolding** (Wood, Bruner & Ross 1976) *(background)* | Temporary support that lets a learner do what they couldn't yet do alone, removed as they become able. | Hints, worked steps, templates and checks are scaffolds. Plan when each comes off. | §4 |
| **Zone of proximal development** (Vygotsky) *(background)* | The gap between what a learner can do alone and what they can do with help. Teaching works best inside it. | Tasks should be just out of reach without help, and within reach with a hint. | §4 |
| **Worked examples and fading** (Sweller; Renkl) | Beginners learn more from studying solved examples. Remove the steps one at a time, from the end ("backward fading"). | Full commands early, goal-only late. | §4 |
| **Minimal guidance vs guided discovery** | Unguided discovery fails for beginners. Discovery with feedback and support works. | Never "fix this broken repo" with no hints or checks. | §4 |
| **Productive failure** (Kapur) | Attempting a conceptual problem *before* instruction helps, if a debrief builds on the attempts. | One struggle-first problem per workshop, for a concept, not a flag. | §7 |
| **Desirable difficulties** (Bjork) | Some difficulty that slows performance now improves long-term memory. | Recall without notes; mixed practice; don't remove every bit of effort. | §6 |

### What makes practice effective

| Concept | What it means | What it means for a lab | More |
|---|---|---|---|
| **Active learning** (Freeman 2014) | Students doing and discussing, not only listening. Raises scores and cuts failure. | Short talk blocks, mostly hands-on time. | §7 |
| **ICAP** (Chi) | Engagement ranks Interactive > Constructive > Active > Passive. | Turn copy/paste steps into predict, explain, modify or choose steps; add peer review. | §3 |
| **Doer effect** (Koedinger, CMU) | Doing practice predicts learning far better than reading or watching. | Every skill gets at least one checked practice item. | §3 |
| **Prediction** (Crouch & Mazur; PRIMM) | Predicting before seeing an outcome makes the outcome memorable. | "Predict, then run" on key steps. | §5 |
| **Self-explanation** (Chi) | Explaining *why* to yourself deepens understanding. | "Why did the reconcile undo your change?" Use it on key steps, not every one. | §5 |
| **PRIMM / Use-Modify-Create** | Read and run working code, then change it, then build your own. | Predict, run, investigate, then one modify step, then a goal-only task. | §5 |
| **Subgoal labels** (Margulieux, Morrison) | Name the stages of a procedure and reuse the names. | Fixed stage headings per workshop. | §5 |
| **Parsons problems** | Put given lines in order. As effective as writing, and faster. | Ordering exercises for command sequences. | §5 |
| **Retrieval practice / testing effect** (Roediger & Karpicke) | Recalling from memory strengthens it more than rereading. | Warm-up questions; recall prompts instead of recaps. | §6 |
| **Spacing** (Cepeda) | Practice spread over time lasts longer than the same practice massed together. | Recall across a workshop series; a follow-up challenge days later. | §6 |
| **Interleaving** (Rohrer; Brunmair & Richter) | Mixing problem types teaches when to use which. | "Is this a merge or a rebase situation?" late in a workshop. | §6 |
| **Deliberate practice** (Ericsson) *(background)* | Focused practice on specific weaknesses, just beyond current ability, with immediate feedback. | Challenges target one skill; checks give feedback at once. | §8 |
| **Mastery learning** (Bloom) *(background)* | Learners move on only after showing they've mastered a unit, with corrective help in between. Bloom's "2 sigma" result was for one-to-one tutoring plus mastery learning. | Checks gate progress softly; `dojo prep N` lets students catch up without blocking the class. | §8 |
| **Bloom's taxonomy** (revised, Anderson & Krathwohl 2001) *(background)* | Levels of thinking: remember, understand, apply, analyse, evaluate, create. | Each workshop should climb: early labs apply, later labs analyse (debug), evaluate (choose) and create. | §13 |

### Whole-task and session design

| Concept | What it means | What it means for a lab | More |
|---|---|---|---|
| **4C/ID** (van Merriënboer) | Whole realistic tasks; the "why" before; syntax just in time; drills only where needed. | One real job per lab. | §7 |
| **Merrill's First Principles** | Problem-centred: activate, demonstrate, apply, integrate. | Warm-up, demo, guided steps, then "where does this apply for you?". | §7 |
| **Gagné's nine events** *(background)* | Gain attention, state objectives, recall prior learning, present content, guide, practise, give feedback, assess, aid retention and transfer. | A useful checklist for a slide-plus-lab session. | §7 |
| **Kolb's experiential learning cycle** *(background)* | Concrete experience, reflection, abstract concept, active experimentation, around again. | Do it, then reflect, then the concept slide, then try it differently. | §9 |
| **Segmenting** (Rey 2019) | Breaking material into learner-paced pieces helps. (The "10-minute attention span" is a myth.) | Short slide blocks between labs. | §7 |
| **Constructionism** (Papert, MIT) *(background)* | People learn best by building a real, shareable artifact. | Labs end with something real: a merged PR, a working pipeline, a live record. | §9 |
| **Andragogy** (Knowles) | Adults want the *why*, and learn around real problems. Loosely supported as a theory. | State the real-world reason for each lab. | §10 |

### Feedback, help and assessment

| Concept | What it means | What it means for a lab | More |
|---|---|---|---|
| **Formative assessment** (Black & Wiliam) | Low-stakes checks during learning that change what happens next. | A check question every 10–15 minutes; the facilitator watches the results. | §8 |
| **Feedback levels** (Hattie & Timperley) | Feedback about the task, process or self-regulation helps; feedback about the person helps least. | Checks say what's wrong and what to do; no praise-only messages. | §8 |
| **Step-based tutoring** (VanLehn) | Feedback on each step gets close to a human tutor; answer-only feedback is much weaker. | `dojo check` per criterion, not one final pass/fail. | §8 |
| **Tiered hints, hint abuse, hint avoidance** (Aleven, Baker) | Hints should escalate; some students click through to the answer, others never ask. | Nudge, then concept, then command; offer hints when stuck; log use. | §8 |
| **Bottom-out hint as worked example** | The final, give-the-answer hint still teaches if studied. | Pair it with "explain what that did". | §8 |
| **Metacognition** (*How People Learn*; Loksa & Ko) | Planning, monitoring and evaluating your own thinking. | Explicit debugging procedure; exit reflection. | §9 |
| **Transfer: hugging and bridging** (Perkins & Salomon) | Make practice look like real work, and spell out the link to it. | Realistic repos and PR flows; "where does this apply at work?". | §9 |
| **Feeling of learning** (Deslauriers 2019) | Active learning feels less effective even when it works better. | Measure with quizzes and check data, not only satisfaction surveys. | §12 |

### Social learning

| Concept | What it means | What it means for a lab | More |
|---|---|---|---|
| **Peer instruction** (Mazur, Harvard) *(background)* | Students answer a concept question, discuss with a neighbour, then answer again. Understanding rises after discussion. | Use it for the check questions in a live session: vote, talk to a neighbour, vote again. | §10 |
| **Pair programming** | Two people, one driving, one navigating. A meta-analysis found gains on assignments, exams and retention. | Optional pairs with a "swap" prompt at each stage. | §10 |
| **POGIL** (guided-inquiry teams with roles) | Small teams with roles (manager, recorder, sceptic) work through guided-inquiry activities. Thin evidence in CS. | Worth trying for tables of 2–3; don't rely on it. | §10 |
| **Gamification** (Sailer & Homner) | Small positive effects; story and collaboration help; ranked leaderboards can demotivate. | Badges and story yes; ranked leaderboard opt-in. | §10 |
| **Psychological safety and climate** (Ambrose et al.) | Learners who fear looking foolish don't ask or try. Climate affects learning. | Private checks, anonymous progress, hints that cost little, raising a hand without the class seeing. | §10 |

## 3. The problem: cookbook labs

A "cookbook" lab gives the student every command and an expected result. It is reliable and finishes on time, but
the student's only job is to follow instructions.

- **Recipe labs add little to understanding.** Holmes & Wieman studied 9 introductory physics lab courses at
  3 institutions, about 3,000 students. Because the labs were optional, they could compare students who took them
  with students who didn't. There was no measurable benefit on conceptual exam questions. Their conclusion: a lab
  should teach the *practices* of the field (designing, comparing, deciding, iterating), not re-run lecture content.
  *Moderate–strong.*
- **Compare, decide, iterate.** In a controlled study, students were repeatedly prompted to compare results and act
  on the comparison, and the prompts faded out over the term. They were **12 times** more likely to improve their
  method without being prompted, and **4 times** more likely to spot a model's limits. The effect lasted into a
  later course. (Holmes, Wieman & Bonn 2015, *PNAS*.) *Strong.*
- **Even some open-endedness helps.** Across 4,915 students in 108 courses, courses with *some* open-ended labs
  produced more expert-like beliefs about experimenting than guided-only courses. This held after controlling for
  prior scores, level, major and gender. (Wilcox & Lewandowski 2016.) *Moderate.*
- **Copy/paste is the lowest level of engagement.** The ICAP framework ranks engagement as Interactive >
  Constructive > Active > Passive. Typing or pasting given commands is only "Active". Predicting, explaining,
  changing or choosing is "Constructive". Discussing with a peer, or reviewing their pull request, is "Interactive".
  (Chi & Wylie 2014.) The strict ordering is disputed (Thurn et al. 2023), so treat it as a guide. *Moderate.*
- **Doing beats reading or watching.** Carnegie Mellon's "doer effect": in online courses, doing practice
  activities predicted outcomes about six times better than watching video or reading. A causal analysis found that
  practice within a unit predicts learning of *that* unit. (Koedinger et al. 2015, 2016.) *Strong.*

**For Topiary:** a lab can keep its worked steps, but each lab needs points where the student has to think: a
prediction, a decision, a modification, an explanation. `dojo check` should test the *outcome* (the service
resolves, the drift is gone), not the exact commands typed, so more than one valid path passes.

## 4. How much guidance? Fading support

### Cognitive load: the reason guidance matters

Cognitive load theory (Sweller; Sweller, van Merriënboer & Paas 1998, 2019) underlies most of this section. Working
memory can hold only a handful of new items at a time, while long-term memory is effectively unlimited and stores
knowledge as schemas that count as one item once learned. So:

- **Intrinsic load** is the material's own complexity, given what the learner already knows. You can't remove it,
  only sequence it: simple whole tasks first, then harder ones.
- **Extraneous load** comes from how the material is presented: searching for information, combining separated
  sources (*split attention*), reading the same thing twice in two forms (*redundancy*), wrestling with setup that
  isn't the point. Remove as much of it as possible.
- **Germane load** is the effort of building the schema itself. That's the effort you want students spending.

Worked examples, fading and expertise reversal all follow from this: beginners have no schemas, so unguided problem
solving fills working memory with searching rather than learning. Experts already have the schemas, so extra
guidance becomes extraneous load. *Strong (a large body of controlled studies).*

**For Topiary:** keep what a step needs in one place (the command, its explanation and the expected output
together). Pre-build environments with `dojo prep` and seeded repos so setup isn't extraneous load. Introduce one
new idea per step.

### The guidance debate, settled

- **The critique.** Kirschner, Sweller & Clark (2006) argued that minimal guidance overloads novices' working
  memory, and that discovery-, problem- and inquiry-based teaching underperforms.
- **The reply.** Hmelo-Silver, Duncan & Chinn (2007) answered that good problem-based and inquiry teaching is
  heavily scaffolded, not unguided.
- **The evidence.** A meta-analysis of 164 studies (Alfieri et al. 2011) found *unassisted* discovery worse than
  explicit instruction (d ≈ −0.38). *Enhanced* discovery, with feedback, worked examples, scaffolding and prompted
  explanations, was better than other forms of instruction (d ≈ +0.30). *Strong.*

So both sides are partly right. Don't drop students into "here is a broken repo, fix it" with no support, and don't
spell out every keystroke for the whole workshop either.

### Worked examples, then fading

- **Worked-example effect.** Beginners learn more from studying worked solutions than from solving the same problems
  unaided. A 2023 meta-analysis of 43 studies found g = 0.48. (Barbieri et al. 2023.) *Strong.*
- **Backward fading.** Turn worked steps into problem steps one at a time, starting from the end. Example 1 leaves
  only the last step to the learner, example 2 the last two, and so on. Backward fading did better than forward
  fading. (Renkl & Atkinson 2003.) *Strong.*
- **Faded examples in practice.** *Teaching Tech Together* (Greg Wilson, used by the Carpentries) recommends the
  same thing: a complete first example, then later ones with more blanks.

### Expertise reversal: one level doesn't fit everyone

- **The effect.** Support that helps beginners can *hurt* experienced learners, who have to wade through
  explanations they don't need. (Kalyuga, Ayres, Chandler & Sweller 2003.) *Strong.*
- **Adapting it.** A quick "first-step test" (ask for the first step of a problem and see what the learner does)
  can set the level of guidance on the spot. Fading per learner did better than a fixed schedule in both lab and
  classroom studies. (Kalyuga & Sweller 2005; Salden, Aleven et al. 2010.)

DevOps classes nearly always mix beginners and experienced engineers, which makes this especially relevant.

**For Topiary:**
- Fade across a workshop:
  - first labs: full commands with expected output;
  - middle labs: the last step of each subgoal given as a goal ("now push it"), with the command hidden in a
    reveal;
  - final labs: goal and success criteria only.
- Offer a "fast lane": "Can you already do X? Try the check now." This lets experts skip worked steps.
- Pair open-ended challenges and CTFs with graded hints, a check command and a debrief, because unsupported
  discovery is the version that fails.

## 5. Making each step make students think

### Predict before running

- **Watching without predicting barely helps.** In physics demonstrations, students who only watched understood the
  result about as well as students who never saw it. Students who predicted the outcome first understood it
  significantly better. (Crouch, Fagen, Callan & Mazur 2004.) *Moderate–strong.*
- **PRIMM** structures programming lessons as Predict, Run, Investigate, Modify, Make. It was trialled with about
  500 students, with positive results (Sentance, Waite & Kallia 2019). *Moderate.* A related framework,
  **Use-Modify-Create** (Lee et al. 2011), runs from using an artifact, to changing it, to building your own.
  *Weak (framework).*
- **Notional machines.** Beginners struggle without a mental model of how the system behaves when it runs (Sorva
  2013). For GitOps, that model covers working tree, index, local repository, remote, controller, and actual cloud
  or cluster state. A question like "after the push, which of these places has commit X?" checks it directly.

### Explain why

- **Self-explanation works.** A meta-analysis of 64 studies and about 6,000 participants found g = 0.55. Explaining
  to yourself did better than being given an instructor's explanation, and it worked for procedural skills too.
  (Bisra et al. 2018.) *Strong.*
- **But don't overdo it on worked examples.** In Barbieri's meta-analysis, adding explanation prompts *to worked
  examples* reduced their benefit. Use them on key steps, not every step.
- **Use open prompts.** Multiple-choice explanation prompts were the weakest kind (Bisra).

### Decide and compare

- Give at least one real decision per lab: two configs, two branching strategies, two ways to fix drift. Students
  observe the results, choose one and justify it. This is the compare-decide-iterate pattern from section 2.

### Subgoal labels and ordering exercises

- **Subgoal labels** are short headings that name each stage of a procedure, such as "find drift, choose the
  source of truth, reconcile, verify". Labelled worked examples improve problem-solving and transfer, especially
  when the same labels are reused across tasks. (Morrison, Margulieux & Guzdial 2015.) *Moderate–strong.*
- **Parsons problems** ask students to put given lines in the right order. They took significantly less time than
  writing or fixing the same code, with no significant difference in learning. (Ericson, Margulieux & Rick 2017.)
  *Moderate.* "Distractor" lines that don't belong (say, `git push --force`) are contested: they reduced efficiency
  for young beginners in one study and helped in another. Add them only once students have the basics.

**For Topiary:** keep the existing "Your turn: predict, then reveal" pattern and build on it:
- one *modify* step per lab;
- one decision point per lab;
- a fixed set of subgoal labels per workshop, reused in every lab;
- occasional ordering exercises for command sequences (branch, commit, push, open PR, merge).

## 6. Memory: recall, spacing, mixing

- **Which study habits work.** Dunlosky et al. (2013) rated ten common learning techniques. *High utility*:
  practice testing and spacing practice out over time. *Moderate*: self-explanation, elaborative interrogation and
  interleaving. *Low*: rereading, highlighting and summarising. *Strong.*
- **Testing effect.** Restudying won on a test five minutes later, but testing won after two days and after a week,
  with about 61% recall against 40% at one week. Restudying made people *more confident* even though they
  remembered less. (Roediger & Karpicke 2006.) *Strong.*
- **Spacing.** The best gap between practice sessions grows with how long you need to remember. (Cepeda et al.
  2006, a review of 839 assessments.) *Strong.*
- **Interleaving.** Mixing different problem types, rather than grouping them by type, gave g = 0.42 overall. It
  works best when the types look alike and the material is complex. (Brunmair & Richter 2019.) *Strong.*
- **Desirable difficulties.** Difficulties that slow you down now can improve long-term memory. (Bjork & Bjork
  2011.)

**For Topiary:**
- Open each lab with a 2-minute warm-up, done without notes: "write the command that…", with the answer in a
  reveal.
- Turn end-of-lab summaries into recall prompts the student answers.
- Late in a lab or workshop, mix the tasks: "is this a rebase or a merge situation?"
- One lunch session leaves little room for spacing. Spread the recall across a workshop series, or add a short
  follow-up challenge a few days later.

## 7. Structuring a lab and a session

### Whole tasks: 4C/ID

The Four-Component Instructional Design model (van Merriënboer, *Ten Steps to Complex Learning*) is built for
complex skills like infrastructure work. MIT Open Learning endorses it. Its four parts:

1. **Learning tasks:** realistic *whole* tasks, ordered simple to complex, with support fading within each level.
   Example: "ship a DNS change through a PR all the way to apply".
2. **Supportive information:** the mental models and the "why", for the parts that change every time. Give it
   *before* the task, in slides or a concept section.
3. **Procedural information:** how-to syntax for routine steps, given *just in time*, at the step or in a
   cheat-sheet.
4. **Part-task practice:** drills, only where a lack of fluency blocks progress.

### Merrill's First Principles

Instruction works best when it is centred on a real problem and moves through four phases (Merrill 2002):
1. **Activate:** recall what learners already know.
2. **Demonstrate:** show it.
3. **Apply:** learners do it, with support that fades.
4. **Integrate:** learners connect it to their own work.

### Productive failure: struggle first, but only for concepts

- **The finding.** A meta-analysis of 53 studies and 166 comparisons found that solving a problem *before*
  instruction did better than instruction first: g = 0.36, rising to 0.37–0.58 when the design was faithful. The
  benefit reversed for young children and for general skills. (Sinha & Kapur 2021.) *Strong.*
- **The design rules.** The problem must allow several approaches. A debrief must follow that builds on the
  students' *actual* attempts. Problem-solving followed by a lecture that ignores those attempts doesn't count.

### Segment the session

- **The "10–15 minute attention span" is a myth.** It traces back to one weak 1978 source (Bradbury 2016).
- **There are real reasons to break up talk time anyway.** Segmenting helps retention and transfer, most for complex
  material and beginners (Rey et al. 2019). Active learning cuts failure rates: 22% against 34% under lecture, about
  half a letter grade (Freeman et al. 2014, a meta-analysis of 225 studies, +0.47 SD).
- **Codelab sizing.** Google Codelabs keep labs to roughly 5–10 steps, each with a stated duration, and split a lab
  that grows past about 20.

### Carnegie Mellon's principles

- **How Learning Works** (Ambrose et al. 2010) gives seven principles. Among them: prior knowledge can help or
  hinder; practice should be goal-directed and come with targeted feedback; learners need metacognition (planning
  and monitoring their own learning).
- **The KLI framework** (Koedinger, Corbett & Perfetti 2012) matches instruction to the kind of knowledge:
  - memory and fluency (commands): repetition;
  - induction (spotting patterns): varied examples;
  - sense-making (why GitOps reconciles): explanation and prediction.

**For Topiary:**
- Each lab is one realistic whole task that names 3–6 skills, each with a checked practice item.
- Split the deck into short blocks between labs, rather than one 30-minute block before them.
- Open with a 5–10 minute productive-failure problem for the one hard concept in the workshop. For example: "two
  people pushed to main; what happens and why?" The facilitator debriefs from what students actually tried.
- Keep tool syntax as worked examples: productive failure is for concepts, not flags.
- Close with a recall slide and a "where does this apply for you?" prompt.

## 8. Feedback, checks and hints

### Feedback

- **Step-level feedback gets most of the value of a human tutor.** Effect sizes against no tutoring (VanLehn
  2011), with the step-based ones close to a human:

  | Kind of tutoring | Effect size |
  |---|---|
  | Human tutors | 0.79 |
  | Step-based tutoring systems | 0.76 |
  | Substep-based systems | 0.40 |
  | Answer-only systems | about 0.3 |

  *Strong.*
- **What feedback should be about.** Feedback works at four levels: the task, the process, self-regulation, and the
  self. Feedback about the self ("great job!") is the least effective. (Hattie & Timperley 2007; a 2020 update puts
  the average feedback effect at d = 0.48, with wide variation.)
- **How to give it.** Formative feedback should explain what is wrong and how to fix it, not just right/wrong.
  Give it in small pieces, and favour a learning goal over a performance goal. Some feedback harms learning. (Shute
  2008.)
- **Most autograders don't do this.** A review of 101 automated-feedback tools found most report only correct or
  incorrect; few say how to fix the problem or what to do next. (Keuning, Jeuring & Heeren 2018.)

### Check questions

- **Frequency.** *Teaching Tech Together* recommends a check that takes a minute or two every 10–15 minutes. Good
  multiple-choice checks have plausible wrong answers, each pointing to a specific misconception. For example:
  "After `git commit`, where does the commit exist? Forgejo / your local repo / both."
- **Effect.** Formative assessment is classically estimated at 0.4–0.7 SD (Black & Wiliam 1998). A re-estimate puts
  it nearer 0.2 (Kingston & Nash).
- **Low stakes.** MIT's 6.102 grades its embedded reading exercises on effort, not correctness, so students guess
  honestly instead of copying.

### Hints

- **Students abuse hints.** Clicking through hints to reach the answer ("gaming the system") occurred on 36% of
  actions in one tutor study (14% if rapid bursts count as one), and is linked to poorer learning. (Aleven &
  Koedinger; Baker et al. 2004.)
- **Students also avoid hints.** When hints only come on request, students often don't ask when they need them. A
  2026 CMU paper finds that just having a hint button helps less than assumed. Vykopal et al. (2020) recommend that
  CTF platforms offer hints *proactively*.
- **The final hint is not a failure.** The "bottom-out" hint that gives the answer can work as a worked example
  (Shih, Koedinger & Scheines 2008).
- **Hints plus explanation.** Next-step hints with an explanation improved immediate performance, but gains on a
  later task appeared only when hints were paired with self-explanation prompts. A later classroom study found no
  conclusive gain. (Marwan, Williams & Price 2019, 2023.)
- **CTF data.** In KYPO cyber games, hints cost points and were used in 28% of cases, and 77% of the levels where a
  hint was taken were then solved. Some players refuse help on principle. (Vykopal 2016.)
- **AI help without answers.** CodeAid was deployed to about 700 students and never gave solution code. Educators
  liked the approach, but worried about occasional wrong answers. (Kazemitabaar et al. 2024.)

**For Topiary:**
- `dojo check` prints one PASS/FAIL line per criterion, with the next step and a short "why". It never ends
  silently and never gives praise alone.
- Hints come in tiers: a nudge naming the concept, then which tool or file, then the exact command. Each is
  followed by "explain what that did".
- Sensei *offers* a hint when a student fails the same check several times or goes quiet, rather than waiting.
- Rapid repeat hint requests count as one. Hint use is logged so the facilitator can see who went straight to the
  answer and who is stuck but hasn't asked.
- Hints for lab steps go through the hint command, not as plain text on the page, so their use is visible.

## 9. Debugging, reflection and transfer to real work

### Debugging and break-fix

- **How beginners debug.** In a multi-institution study, beginners found 70% of seeded bugs and fixed 68%; better
  debuggers tended to be better programmers (Fitzgerald et al. 2008).
- **Teach a procedure.** Explicitly teaching a systematic debugging process improved debugging performance and
  confidence against a control group (Michaeli & Romeike 2019). Written strategies a person can follow step by step
  also help (LaToza, Ko et al. 2020).

### Reflection and metacognition

- ***How People Learn*** (National Research Council 2000) gives three key findings:
  - learners' preconceptions must be engaged, or they fall back on them;
  - knowledge organised into frameworks is what transfers;
  - teaching learners to set goals and monitor their own progress helps.
- **Explicit problem-solving guidance** improved beginners' productivity, self-efficacy and growth mindset (Loksa,
  Ko et al. 2016).

### Transfer to real work

- **Transfer depends on context.** How far a skill carries depends on how close the domain, physical setting,
  social setting and test format are to the original (Barnett & Ceci 2002).
- **Two strategies** (Perkins & Salomon):
  - *Hugging*: make practice look like the real job: realistic repos, real PR flows, real tools.
  - *Bridging*: spell out the connection: "where would you use this at work?", analogies, explicit models.
  - Varying the scenario between labs helps the skill generalise.

**For Topiary:**
- Include break-fix labs, where `dojo prep` seeds a broken repo or pipeline.
- Teach a named debugging procedure: reproduce, read the error, form a hypothesis, test one change, verify. Ask for
  the hypothesis in writing before the change.
- End each lab with three short prompts: what did you predict wrong; what would you check first next time; where
  does this apply in your work.

## 10. Collaboration, motivation and CTFs

### Learning with other people

- **Pair programming.** A meta-analysis of 18 studies and 49 effect sizes found gains on assignments, exams and
  retention, but not on attitudes (Umapathy & Ritzhaupt 2017). One later large study found little effect, so expect
  modest gains in a short session. *Moderate.*
- **POGIL.** In CS1, POGIL sections scored higher and more consistently on a retention test after a 5-week break
  (Mayfield et al. 2022). Most other CS POGIL research measures perceptions. *Weak–moderate.*
- **Peer instruction** *(background)*. Mazur's method at Harvard: students answer a concept question alone, discuss
  with a neighbour, then answer again; correct answers rise after discussion (Crouch & Mazur 2001).
- **Interactive engagement** is the top level of ICAP (§3). Reviewing a classmate's pull request in Forgejo counts.
- **Climate.** Ambrose et al. list the course climate as a learning principle: students who fear looking foolish
  don't ask or try. Keep checks private, progress anonymous, and raising a hand invisible to the rest of the class
  (Sensei's `hand` already works this way).

**For Topiary:** optional pairs with a "swap" prompt at each stage; peer review of PRs as a built-in step; live
check questions run as peer instruction (vote, discuss, vote again).

### Motivation and games

- **Gamification has small positive effects:** g = 0.49 on learning and g = 0.36 on motivation. Only the learning
  effect held up in the more rigorous studies. A story ("game fiction") and social interaction made effects
  stronger. (Sailer & Homner 2020.) *Moderate.*
- **Leaderboards:** there is no meta-analysis of leaderboards alone. Single studies report that low-ranked, less
  competitive learners lose motivation. Competition combined with collaboration looks better.
- **CTF content is lopsided.** An analysis of 15,963 CTF write-ups found cryptography and network security dominate,
  and human-centred topics are almost absent (Švábenský et al. 2021).
- **CTF as homework** worked well, but individual flag submission invites copying inside groups (Vykopal,
  Švábenský & Chang 2020).
- **Adults** want to know *why* they are learning something, and learn best around real problems (Knowles). The
  andragogy model itself is criticised as loosely supported, so use it as a reminder, not a theory.

**For Topiary:**
- Keep badges and the story.
- Make the ranked leaderboard opt-in, or show team or class-wide progress instead.
- Keep hint costs small rather than blocking progress.
- In the CTF series, add at least one human-factors challenge, and design flags so copying inside a group doesn't
  skip the learning.

## 11. What interactive-lab platforms do

- **Instruqt.** Each challenge has setup, check, solve and cleanup scripts. A check passes when it exits 0, and the
  solve script must reach exactly the state the check tests. `instruqt track test` runs, for every challenge:
  setup, check (expect fail), solve, check (expect pass). Practitioner guidance adds:
  - check one thing at a time and print the exact fix for each failure;
  - make solve scripts safe to run twice;
  - keep a reference answer students can open but aren't pushed toward.
- **Katacoda / Killercoda.** Each step can have a verify script that gates the next step. The script can write the
  reason for a failure where the student sees it. There are solution scripts for testing the checks.
- **GitHub Skills.** GitHub Actions drive each step. Every step thanks the learner for the last one and lists the
  next. Everything that isn't a learning goal is automated, and all work happens in real issues and PRs.
- **Google Codelabs.** 5–10 steps, each with a stated duration. Open with what you'll learn, what you'll build and
  the prerequisites.
- **AWS Workshops.** Setup, then modules, then cleanup. Split anything over about 2 hours, and make later modules
  startable without redoing earlier ones (Topiary's `dojo prep N` does this).
- **Facilitator dashboards.** In a controlled study, teachers using live classroom analytics (Lumilo) reduced the
  gaps between students (Holstein, McLaren & Aleven). Teachers vary in how they read and act on dashboards, so keep
  the view simple.

## 12. Measuring whether it worked

- **Students misjudge their own learning.** In a randomised trial, students in active-learning sessions scored
  higher on tests but *felt* they had learned less, because they read the effort as a sign of poor learning
  (Deslauriers et al. 2019, *PNAS*).
- **Rereading misleads too.** It raises confidence more than recall testing does, even though people remember less
  (Roediger & Karpicke 2006).
- **What to do:**
  - Measure learning directly: a 3–4 item quiz before and after each workshop, built from the check questions.
  - Use the check data: checks failed before passing, hint tier reached.
  - Keep the end-of-class 1–5 survey, but don't treat it as the success measure.
  - Tell students at the start that the struggle is the point.

## 13. Lab design checklist

Use this when writing or reviewing a lab.

- [ ] **Goal and skills:** the lab names its goal and 3–6 skills; each skill has at least one *checked* practice
      item.
- [ ] **Warm-up:** 1–2 no-notes recall questions on the previous lab, answers in a reveal.
- [ ] **Concept first:** a short "why" section (with a diagram if it helps) before the steps. Syntax appears inline,
      where it's used.
- [ ] **Subgoal labels:** steps grouped under the workshop's fixed labels.
- [ ] **Predict, run, investigate:** on the key steps, with the answer hidden in a reveal.
- [ ] **Modify:** at least one step where the student changes something that works.
- [ ] **Decide:** at least one compare-decide-justify point.
- [ ] **Fading:** the right level for its place in the workshop (full steps early, goals only late).
- [ ] **Check question:** one every 10–15 minutes, with each wrong answer tied to a misconception.
- [ ] **Outcome checks:** `dojo check` tests results, not keystrokes, and explains each failure.
- [ ] **Hints:** tiered and served through the hint command, not as plain text on the page.
- [ ] **Troubleshooting table:** "You see | Cause / fix" (this also feeds `dojo sensei why`).
- [ ] **Exit:** what did you predict wrong; what would you check first; where does this apply in your work.
- [ ] **Size:** about 5–10 steps and 8–20 minutes; a stated time; a `dojo prep N` line for catching up.
- [ ] **Fast lane:** experienced students can test out of the worked steps.

## 14. How Topiary measured up (December 2026 audit)

**Already in line with the research:**
- Guided labs (git-fundamentals, tofu-basics, vault-fundamentals) have 4–7 "Your turn: predict, then reveal" steps.
- "Check yourself" questions ask students to apply the idea in a new situation.
- Troubleshooting tables also feed `dojo sensei why`.
- Challenges are goal-only with several valid solutions, two hints at a 25% cost each, and an outcome check
  (`modules/achievements/terminal/dojo-check.py`).
- Sensei's stuck radar flags failing, stalled and quiet students.
- CTF labs have briefings, debriefs and a reflection question.

**Gaps:**

| Gap | Research it conflicts with |
|---|---|
| Lab steps never fade: late labs spell out commands as fully as lab 1. Open tasks appear only in optional challenges. | §3, §4 |
| Predictions are free-form and never recorded; a student can reveal the answer without predicting. Every code block has a Copy button. | §5 |
| No compare-decide points; no way for experienced students to skip ahead. | §3, §4 |
| End-of-lab recaps are read, not recalled. No warm-ups, no mixed practice across labs. | §6 |
| Hints for lab steps sit as plain text on the page, so their use isn't tracked. Hints are never offered proactively. | §8 |
| No check questions inside labs; reflection only in CTF labs; no "apply it to your work" prompt. | §8, §9 |
| The `/admin` Roster tab shows no progress. There is no class-wide view by lab or step, and no hint-use data. | §8, §11 |
| Slides run as one block of about 30 minutes before about 65 minutes of labs. No struggle-first opener, no recall slide afterwards. | §7 |
| None of this is in the author docs or the lab template. | all |

The plan to close these gaps is [`plans/LAB-OVERHAUL-PLAN.md`](plans/LAB-OVERHAUL-PLAN.md) (tasks in
[`ROADMAP.md`](../ROADMAP.md) §6.5). In outline:
1. Add a lab design standard to the [Authoring guide](authoring.md) and the lab template.
2. Pilot it on git-fundamentals.
3. Improve the tooling: checks that teach, tiered and offered hints, a prediction box in the lab reader, a class
   progress view in `/admin`.
4. Measure with a quiz before and after each workshop.

## 15. References

Most claims were checked against the paper, its abstract or its publisher record. **The items marked
"(not verified)" were seen only through secondary sources.**

**Learning science**
- Alfieri, L., Brooks, P., Aldrich, N. & Tenenbaum, H. (2011). Does discovery-based instruction enhance learning? *Journal of Educational Psychology* 103(1):1–18. https://www.fisme.science.uu.nl/publicaties/literatuur/2011_alfieri_discovery_learning.pdf (exact effect sizes not verified)
- Ambrose, S. et al. (2010). *How Learning Works: Seven Research-Based Principles for Smart Teaching*. Jossey-Bass. https://www.cmu.edu/teaching/principles/learning.html
- Barbieri, C. et al. (2023). Meta-analysis of worked examples. *Educational Psychology Review* 35:11. https://link.springer.com/content/pdf/10.1007/s10648-023-09745-1.pdf
- Bisra, K. et al. (2018). Inducing self-explanation: a meta-analysis. *Educational Psychology Review* 30(3):703–725.
- Bjork, E. & Bjork, R. (2011). Making things hard on yourself, but in a good way. *Psychology and the Real World*, 56–64.
- Bransford, J., Brown, A. & Cocking, R. (eds.) (2000). *How People Learn*. National Academies Press. https://nap.nationalacademies.org/catalog/9457
- Brunmair, M. & Richter, T. (2019). Similarity matters: a meta-analysis of interleaved learning. *Psychological Bulletin* 145(11). https://pubmed.ncbi.nlm.nih.gov/31556629/
- Cepeda, N. et al. (2006). Distributed practice in verbal recall tasks. *Psychological Bulletin* 132(3):354–380. https://pubmed.ncbi.nlm.nih.gov/16719566/
- Chi, M. & Wylie, R. (2014). The ICAP framework. *Educational Psychologist* 49(4):219–243. https://csi.asu.edu/wp-content/uploads/2018/01/ChiWylie2014ICAP.pdf
- Crouch, C., Fagen, A., Callan, J. & Mazur, E. (2004). Classroom demonstrations: learning tools or entertainment? *American Journal of Physics* 72:835–838. https://works.swarthmore.edu/fac-physics/203
- Deslauriers, L. et al. (2019). Measuring actual learning versus feeling of learning. *PNAS* 116(39):19251–19257. https://pubmed.ncbi.nlm.nih.gov/31484770/
- Dunlosky, J. et al. (2013). Improving students' learning with effective learning techniques. *Psychological Science in the Public Interest*. https://www.aft.org/ae/fall2013/dunlosky
- Freeman, S. et al. (2014). Active learning increases student performance in science, engineering, and mathematics. *PNAS*. https://pmc.ncbi.nlm.nih.gov/articles/PMC4060654/
- Hattie, J. & Timperley, H. (2007). The power of feedback. *Review of Educational Research* 77(1):81–112. https://www.uky.edu/~gmswan3/575/Hattie_Timperly_2007.pdf
- Hmelo-Silver, C., Duncan, R. & Chinn, C. (2007). Scaffolding and achievement in problem-based and inquiry learning. *Educational Psychologist* 42(2):99–107. (full text not verified)
- Kalyuga, S., Ayres, P., Chandler, P. & Sweller, J. (2003). The expertise reversal effect. *Educational Psychologist* 38(1):23–31. https://ro.uow.edu.au/edupapers/136
- Kalyuga, S. & Sweller, J. (2005). Rapid dynamic assessment of expertise. *ETR&D* 53:83–93. https://doi.org/10.1007/bf02504800
- Kirschner, P., Sweller, J. & Clark, R. (2006). Why minimal guidance during instruction does not work. *Educational Psychologist* 41(2):75–86.
- Koedinger, K. et al. (2015). Learning is not a spectator sport: doing is better than watching. *L@S*. https://par.nsf.gov//servlets/purl/10277323
- Koedinger, K., Corbett, A. & Perfetti, C. (2012). The Knowledge-Learning-Instruction framework. *Cognitive Science* 36(5):757–798.
- Merrill, M. D. (2002). First principles of instruction. *ETR&D* 50(3). https://edutechwiki.unige.ch/en/First_principles_of_instruction
- MIT Open Learning: Four-Component Instructional Design. https://openlearning.mit.edu/mit-faculty/research-based-learning-findings/four-component-instructional-design-4cid
- MIT Teaching + Learning Lab. https://tll.mit.edu/
- Renkl, A. & Atkinson, R. (2003). Structuring the transition from example study to problem solving. *Educational Psychologist* 38:15–22.
- Rey, G. et al. (2019). A meta-analysis of the segmenting effect. https://is.tuebingen.mpg.de/publications/rey2018segmenting
- Roediger, H. & Karpicke, J. (2006). Test-enhanced learning. *Psychological Science* 17(3):249–255. (percentages from a press release, not verified)
- Salden, R., Aleven, V. et al. (2010). The expertise reversal effect and worked examples in tutored problem solving. *Instructional Science*. https://link.springer.com/doi/10.1007/s11251-009-9107-8
- Shute, V. (2008). Focus on formative feedback. *Review of Educational Research* 78(1):153–189. https://myweb.fsu.edu/vshute/pdf/shute%202008_b.pdf
- Sinha, T. & Kapur, M. (2021). When problem solving followed by instruction works. *Review of Educational Research*. doi:10.3102/00346543211019105
- Thurn, C. et al. (2023). Questioning central assumptions of the ICAP framework. *npj Science of Learning*. https://www.nature.com/articles/s41539-023-00197-4.pdf
- van Merriënboer, J. & Kirschner, P. *Ten Steps to Complex Learning*. Summary: https://edutechwiki.unige.ch/en/4C-ID
- VanLehn, K. (2011). The relative effectiveness of human tutoring, intelligent tutoring systems, and other tutoring systems. *Educational Psychologist* 46(4). https://eric.ed.gov/?id=EJ946764
- Wisniewski, B., Zierer, K. & Hattie, J. (2020). The power of feedback revisited. *Frontiers in Psychology*. https://www.frontiersin.org/articles/10.3389/fpsyg.2019.03087/full

**Labs and computing education**
- Ericson, B., Margulieux, L. & Rick, J. (2017). Solving Parsons problems versus fixing and writing code. *Koli Calling*. doi:10.1145/3141880.3141895 (secondary summaries only)
- Fitzgerald, S. et al. (2008). Debugging: finding, fixing and flailing. *Computer Science Education* 18(2):93.
- Holmes, N. & Wieman, C. (2018). Introductory physics labs: we can do better. *Physics Today* 71(1):38. https://physicstoday.aip.org/features/introductory-physics-labs-we-can-do-better
- Holmes, N., Wieman, C. & Bonn, D. (2015). Teaching critical thinking. *PNAS*. https://arxiv.org/abs/1508.04870
- LaToza, T., Arab, M., Loksa, D. & Ko, A. (2020). Explicit programming strategies. *Empirical Software Engineering* 25:2416. https://arxiv.org/abs/1911.00046
- Lee, I. et al. (2011). Computational thinking for youth in practice (Use-Modify-Create). *ACM Inroads* 2(1):32.
- Loksa, D., Ko, A. et al. (2016). Programming, problem solving, and self-awareness. *CHI*. https://faculty.washington.edu/ajko/papers/Loksa2016ProgrammingProblemSolving.pdf
- Mayfield, C. et al. (2022). Evidence for POGIL in CS1. *SIGCSE*. https://cspogil.github.io/research/2022/mayfield-2022-evidence
- Michaeli, T. & Romeike, R. (2019). Improving debugging skills in the classroom. *WiPSCE*. https://computingeducation.de/pub/2019_Michaeli-Romeike_WIPSCE19.pdf
- MIT 6.102 course policies (effort-graded reading exercises). https://web.mit.edu/6.102/www/sp25/general/
- MIT Missing Semester. https://missing.csail.mit.edu/about
- Morrison, B., Margulieux, L. & Guzdial, M. (2015). Subgoals, context, and worked examples in learning computing problem solving. *ICER*. https://core.ac.uk/download/519840252.pdf
- Sentance, S., Waite, J. & Kallia, M. (2019). Teaching computer programming with PRIMM. *Computer Science Education* 29(2-3). https://eprints.gla.ac.uk/229013
- Sorva, J. (2013). Notional machines and introductory programming education. *ACM TOCE* 13(2).
- Umapathy, K. & Ritzhaupt, A. (2017). A meta-analysis of pair-programming in computer programming courses. *ACM TOCE* 17(4). https://digitalcommons.unf.edu/unf_faculty_publications/1812
- Wilcox, B. & Lewandowski, H. (2016). Open-ended versus guided laboratory activities. *Physical Review PER* 12:020132. https://arxiv.org/abs/1608.01621
- Wilson, G. *Teaching Tech Together*. https://teachtogether.tech/en/index.html

**Feedback, hints, platforms and CTFs**
- Baker, R. et al. (2004). Off-task behavior and gaming the system. https://www.cs.cmu.edu/~rsbaker/BCK2004MLFinal.pdf
- Barnett, S. & Ceci, S. (2002). When and where do we apply what we learn? *Psychological Bulletin*. https://pubmed.ncbi.nlm.nih.gov/12081085/
- Bradbury, N. (2016). Attention span during lectures: 8 seconds, 10 minutes, or more? *Advances in Physiology Education*. https://pubmed.ncbi.nlm.nih.gov/28145268/
- Help abuse (LearnLab wiki). https://learnlab.org/research/wiki/index.php/Help_abuse
- Holstein, K., McLaren, B. & Aleven, V. Classroom analytics (Lumilo). https://arxiv.org/pdf/2104.01266
- Instruqt docs: lifecycle scripts and track testing. https://docs.instruqt.com/sandboxes/lifecycle-scripts/scripting-overview ; https://docs.instruqt.com/tracks/manage/test-a-track ; best-practice booklet (third-party) https://build.instruqt.com/best-practices-booklet.html
- Kazemitabaar, M. et al. (2024). CodeAid. *CHI*. https://arxiv.org/abs/2401.11314
- Keuning, H., Jeuring, J. & Heeren, B. (2018). A systematic literature review of automated feedback generation for programming exercises. *ACM TOCE*. https://research.ou.nl/en/publications/a-systematic-literature-review-of-automated-feedback-generation-f/
- Kingston, N. & Nash, B. Formative assessment re-estimate. https://kappanonline.org/?p=121546
- Marwan, S., Williams, J. & Price, T. (2019). An evaluation of the impact of automated programming hints. *ICER*. https://isnap.csc.ncsu.edu/home/public/publication/marwan-2019-icer
- O'Reilly / Katacoda verified steps. https://interactive-docs.oreilly.com/overview/verified-steps.html
- Paiva, J., Leal, J. & Figueira, Á. (2022). Automated assessment in computer science education. *ACM TOCE*. doi:10.1145/3513140
- Sailer, M. & Homner, L. (2020). The gamification of learning: a meta-analysis. *Educational Psychology Review*. https://link.springer.com/article/10.1007/s10648-019-09498-w
- Shih, B., Koedinger, K. & Scheines, R. (2008). A response time model for bottom-out hints as worked examples. *EDM*. https://www.cmu.edu/dietrich/philosophy/docs/scheines/Shih_Koedinger_Scheines_2008_EDM.pdf
- Švábenský, V. et al. (2021). What are cybersecurity education papers about? / CTF write-up analysis. *Computers & Security*. https://arxiv.org/abs/2101.01421
- Revisiting the hint button (2026). *LAK*. https://www.cs.cmu.edu/afs/cs.cmu.edu/Web/People/bmclaren/pubs/AnEtAl-RevisitingTheHintButton-LAK2026.pdf
- GitHub Skills content model. https://skills.github.com/content-model
- Vykopal, J. (2016). Design of security games (KYPO). https://is.muni.cz/publication/1351251/2016-USENIX-ASE-design-security-games-presentation.pdf
- Vykopal, J., Švábenský, V. & Chang, E. (2020). Benefits and pitfalls of using capture the flag games in university courses. *SIGCSE*. https://arxiv.org/pdf/2004.11556

**Background concepts** (standard references not re-checked against the original in this research pass)
- Anderson, L. & Krathwohl, D. (eds.) (2001). *A Taxonomy for Learning, Teaching, and Assessing* (revised Bloom's taxonomy).
- Bloom, B. (1984). The 2 sigma problem. *Educational Researcher* 13(6):4–16.
- Crouch, C. & Mazur, E. (2001). Peer instruction: ten years of experience and results. *American Journal of Physics* 69:970.
- Ericsson, K. A., Krampe, R. & Tesch-Römer, C. (1993). The role of deliberate practice in the acquisition of expert performance. *Psychological Review* 100(3):363–406.
- Gagné, R. (1985). *The Conditions of Learning* (4th ed.).
- Kolb, D. (1984). *Experiential Learning*.
- Papert, S. (1980). *Mindstorms*; Papert, S. & Harel, I. (1991). *Constructionism*. MIT Media Lab.
- Sweller, J., van Merriënboer, J. & Paas, F. (1998, 2019). Cognitive architecture and instructional design. *Educational Psychology Review* 10:251–296; 31:261–292.
- Vygotsky, L. (1978). *Mind in Society* (zone of proximal development).
- Wood, D., Bruner, J. & Ross, G. (1976). The role of tutoring in problem solving. *Journal of Child Psychology and Psychiatry* 17:89–100 (scaffolding).
