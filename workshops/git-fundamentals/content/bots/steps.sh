# Workshop bot steps for git-fundamentals (see engine/web-terminal/bot-runner.sh's BOT_STEPS_FILE).
# Walks Labs 1-8 (step_lab1_* .. step_lab8_*, below), using the engine's shared steps (step_ensure_clone,
# step_sync_main, step_wrap_round), and adds two things on top:
#   * Lab 1 step 9's wrong-branch drill (step_gf_wrong_branch), right after the Lab 1 PR step. It is
#     the only step that earns `l1-rescue`, so without it a --test run leaves every bot one core
#     milestone short and `l1-rescue` never gets a class-clear bonus.
#   * the three challenges (c1 The Hotfix, c2 The Detective, capstone The Great Merge) right before
#     step_wrap_round, each one the way the lab page says to do it: `dojo challenge start`, work in
#     ~/lab/challenge-repo, `dojo check`.
# Each challenge step ends with `dojo check ID`, so the result is in the bot's log (~/.dojo-bot.log)
# and in `dojo check status` for that account.

# -- Labs 1-8 -------------------------------------------------------------------------------------
step_lab1_branch_and_edit() {
  cd "$REPO_DIR" || return 1
  local branch; branch="$(branch_name "add-${BOT_USER}")"
  narrate "Lab 1, steps 2-5 -- branch, edit the roster, review, commit"
  run_cmd "git checkout -B '$branch' main"

  local roster="roster/team.yaml"
  if [ ! -f "$roster" ]; then
    # A workshop other than git-fundamentals won't have this file --
    # fall back to something generic so the bot still has real content
    # to commit instead of failing outright.
    roster="NOTES-${BOT_USER}.md"
    narrate "roster/team.yaml not found (not the git-fundamentals content) -- using $roster instead"
  fi

  printf -- '- name: %s (demo bot, round %s)\n  role: QA\n' "$BOT_USER" "$ROUND" >> "$roster"
  orient
  run_cmd "git status"
  run_cmd "git diff"

  if [ $(( ROUND % MISTAKE_MOD )) -eq "$MISTAKE_REM" ]; then
    narrate "(demo) committing before staging, on purpose, to show what that looks like"
    run_cmd "git commit -m 'Add $BOT_USER to team roster'"
    narrate "right -- nothing was staged. Fixing that."
  fi

  orient
  run_cmd "git add '$roster'"
  run_cmd "git commit -m 'Add $BOT_USER to team roster (round $ROUND)'"
  run_cmd "git log -1"
  run_cmd "git cat-file -p HEAD"
}

step_lab1_push_and_pr() {
  cd "$REPO_DIR" || return 1
  local branch; branch="$(branch_name "add-${BOT_USER}")"
  narrate "Lab 1, step 6 -- push (try the bare form first, like the lab shows)"
  run_cmd "git push"
  narrate "no upstream yet, as expected -- setting one"
  run_cmd "git push -u origin '$branch'"

  narrate "Lab 1, step 7 -- open a pull request"
  local pr_json pr_number head="$branch"
  # From a fork, the PR's head names the fork's owner: "<owner>:<branch>".
  [ "$FORGEJO_FORK_WORKFLOW" = 1 ] && head="$BOT_USER:$branch"
  pr_json="$(api_curl -X POST "$API/repos/$FORGEJO_ORG/$FORGEJO_REPO/pulls" \
    -H 'Content-Type: application/json' \
    -d "{\"head\":\"$head\",\"base\":\"main\",\"title\":\"[$BOT_USER] Add to roster (round $ROUND)\",\"body\":\"Demo bot activity -- safe to review and merge live, or close.\"}")"
  pr_number="$(printf '%s' "$pr_json" | grep -o '"number":[0-9]*' | head -1 | cut -d: -f2)"
  if [ -n "$pr_number" ]; then
    narrate "opened PR #$pr_number for $branch"
    PENDING_PR_BRANCH="$branch"
    PENDING_PR_NUMBER="$pr_number"
  else
    narrate "PR open failed or already exists for $branch -- will re-check next round"
  fi
}

step_lab1_own_machine() {
  # Lab 1's last section: look at git config, then git init and remotes in a scratch folder.
  cd "$REPO_DIR" || return 1
  narrate "Lab 1, last section -- git config, init and remotes"
  run_cmd "git config --global --list"
  rm -rf "$HOME/lab/scratch"; mkdir -p "$HOME/lab/scratch"
  cd "$HOME/lab/scratch" || return 1
  run_cmd "git init"
  run_cmd "git status"
  run_cmd "git remote -v"
  run_cmd "git remote add origin http://${GIT_SERVER}/${FORGEJO_ORG}/${FORGEJO_REPO}.git"
  run_cmd "git remote -v"
  cd "$REPO_DIR" || return 1
  run_cmd "git remote -v"
  rm -rf "$HOME/lab/scratch"
}

step_lab2_review_and_undo() {
  cd "$REPO_DIR" || return 1
  narrate "Lab 2 -- reviewing and undoing before a commit"
  orient
  run_cmd "echo '- name: Test Entry' >> roster/team.yaml"
  run_cmd "git status"
  run_cmd "git restore roster/team.yaml"
  run_cmd "git status"

  run_cmd "echo '- name: Another Test' >> roster/team.yaml"
  run_cmd "git add roster/team.yaml"
  run_cmd "git status"
  run_cmd "git restore --staged roster/team.yaml"
  run_cmd "git status"
  run_cmd "git restore roster/team.yaml"

  run_cmd "touch scratch.log"
  run_cmd "git status"
  run_cmd "echo '*.log' >> .gitignore"
  run_cmd "git status"
  run_cmd "rm -f scratch.log .gitignore"
  run_cmd "git status"

  # Lab 2 break-fix: a tracked file that .gitignore can't hide; stop tracking it, keep it on disk.
  local fix; fix="$(branch_name "ignore-demo")"
  run_cmd "git switch -C '$fix'" || return 1
  run_cmd "echo 'API_KEY=not-a-real-key' > config.env"
  run_cmd "git add config.env"
  run_cmd "git commit -m 'Add config'"
  run_cmd "echo config.env >> .gitignore"
  run_cmd "echo 'API_KEY=changed' > config.env"
  run_cmd "git status"
  run_cmd "git rm --cached config.env"
  run_cmd "git commit -m 'Stop tracking config.env'"
  run_cmd "git ls-files config.env"
  run_cmd "rm -f config.env .gitignore"
  run_cmd "git switch main"
  run_cmd "git branch -D '$fix'"
  run_cmd "git status"
}

step_lab2_shape() {
  # Lab 2, "Shape the commit": add -p on a two-hunk edit, commit the half, then fold the rest in with --amend.
  cd "$REPO_DIR" || return 1
  narrate "Lab 2 -- commit part of a file, then amend"
  local br; br="$(branch_name "amend-demo")"
  git restore --staged --worktree README.md 2>/dev/null
  run_cmd "git switch main" || return 1
  run_cmd "git switch -C '$br'" || return 1
  run_cmd "sed -i '1s/\$/ (draft)/' README.md"
  run_cmd "echo 'Questions: ask in chat.' >> README.md"
  run_cmd "git diff"
  # git add -p is interactive: answer y to the title hunk and n to the last line.
  run_cmd "git add -p README.md <<< \$'y\nn\n'"
  run_cmd "git diff --staged"
  run_cmd "git diff"
  run_cmd "git commit -m 'readme'" || return 1
  run_cmd "git add README.md"
  run_cmd "git commit --amend -m 'Mark the README as a draft'" || return 1
  run_cmd "git log --oneline main..HEAD"
  run_cmd "git status"
  run_cmd "git switch main"
  run_cmd "git branch -D '$br'"
}

step_lab3_stash() {
  # Follows lab3.md: a fresh practice branch with a commit of its own, an
  # unfinished edit on it, a stash to visit main, then apply, pop, the
  # two-stash modify and the wrong-branch break-fix, and cleanup.
  cd "$REPO_DIR" || return 1
  narrate "Lab 3 -- stashing"
  local branch fix; branch="$(branch_name "stash-demo")"; fix="$(branch_name "stash-fix")"
  # A retry restarts the step from the top: drop what the failed attempt left.
  git restore --staged --worktree roster/team.yaml README.md 2>/dev/null
  git stash clear 2>/dev/null
  orient
  run_cmd "git switch main" || return 1
  run_cmd "git switch -C '$branch'" || return 1
  run_cmd "git branch --show-current"
  run_cmd "echo '- name: ${BOT_USER} (stash demo)' >> roster/team.yaml"
  run_cmd "git add roster/team.yaml"
  run_cmd "git commit -m 'Add my entry'" || return 1
  run_cmd "git log --oneline main..HEAD"
  run_cmd "echo '- name: Work In Progress' >> roster/team.yaml"
  run_cmd "git status"
  run_cmd "git switch main" || narrate "refused, as the lab says: switching would overwrite the unsaved edit"
  run_cmd "git branch --show-current"
  run_cmd "git stash" || return 1
  run_cmd "git status"
  run_cmd "git stash list"
  run_cmd "git switch main" || return 1
  run_cmd "git status"
  run_cmd "git log --oneline -3"
  run_cmd "git switch '$branch'" || return 1
  run_cmd "git stash apply" || return 1
  run_cmd "git status"
  run_cmd "git stash list"
  run_cmd "git restore roster/team.yaml"
  run_cmd "git stash pop" || return 1
  run_cmd "git diff"
  run_cmd "git stash list"
  run_cmd "git restore roster/team.yaml"
  # Decide: try the other two options on the same edit, then clean up as the lab says.
  run_cmd "echo '- name: Work In Progress' >> roster/team.yaml"
  run_cmd "git commit -am 'WIP'" || return 1
  run_cmd "git switch main" || return 1
  run_cmd "git switch '$branch'" || return 1
  run_cmd "git reset HEAD~1"
  run_cmd "git status --short"
  local wip; wip="$(branch_name "wip")"
  run_cmd "git switch -c '$wip'" || return 1
  run_cmd "git commit -am 'WIP'" || return 1
  run_cmd "git switch main" || return 1
  run_cmd "git switch '$branch'" || return 1
  run_cmd "git branch -D '$wip'"
  run_cmd "git restore roster/team.yaml"
  # Modify: two stashes, take the older one by name.
  run_cmd "echo 'first edit' >> README.md"
  run_cmd "git stash" || return 1
  run_cmd "echo '- name: Second Edit' >> roster/team.yaml"
  run_cmd "git stash" || return 1
  run_cmd "git stash list"
  run_cmd "git stash show -p stash@{1}"
  run_cmd "git stash pop stash@{1}" || return 1
  run_cmd "git status"
  run_cmd "git stash pop" || return 1
  run_cmd "git status"
  run_cmd "git restore README.md roster/team.yaml"
  # Break-fix: an edit made on main, carried to a new branch.
  run_cmd "git switch main" || return 1
  run_cmd "echo 'wrong place' >> README.md"
  run_cmd "git status"
  run_cmd "git branch --show-current"
  run_cmd "git stash" || return 1
  run_cmd "git switch -c '$fix'" || return 1
  run_cmd "git stash pop" || return 1
  run_cmd "git add README.md"
  run_cmd "git commit -m 'Move edit off main'" || return 1
  run_cmd "git switch main" || return 1
  run_cmd "git status"
  run_cmd "git branch -D '$fix' '$branch'"
  run_cmd "git stash list"
}

gf_sample_repo_lab4_history() {
  cd "$REPO_DIR" || return 1
  narrate "Lab 4 -- investigating history"
  run_cmd "git log --oneline -5"
  run_cmd "git log --oneline --graph --all -10"
  local last_hash; last_hash="$(git log -1 --format=%H 2>/dev/null)"
  [ -n "$last_hash" ] && run_cmd "git show --stat $last_hash"
  run_cmd "git blame roster/team.yaml | tail -5"

  local branch; branch="$(branch_name "lab4-explore")"
  orient
  run_cmd "git checkout -B '$branch'"
  run_cmd "echo '- name: Branch Explorer' >> roster/team.yaml"
  run_cmd "git add roster/team.yaml"
  run_cmd "git commit -m 'Lab 4: branch comparison example'"
  run_cmd "git diff main..$branch"

  if [ $(( (ROUND + 1) % MISTAKE_MOD )) -eq "$MISTAKE_REM" ]; then
    narrate "(demo) trying to clean up without switching off the branch first"
    run_cmd "git branch -D '$branch'"
    narrate "right -- can't delete the branch you're currently on. Switching first."
  fi
  run_cmd "git checkout main"
  run_cmd "git branch -D '$branch'"
}

step_lab5_conflict() {
  # Follows lab5.md Part A: two branches change the same role, merge, resolve by keeping the
  # current (conflict-b) side, finish the merge, clean up.
  cd "$REPO_DIR" || return 1
  narrate "Lab 5, part A -- causing and resolving a merge conflict"
  orient
  local a b
  a="$(branch_name "conflict-a")"
  b="$(branch_name "conflict-b")"

  run_cmd "git switch main"
  run_cmd "git switch -C '$a'"
  run_cmd "sed -i '/Alice/{n;s/role: .*/role: Senior Engineer/}' roster/team.yaml 2>/dev/null || echo '  role: Senior Engineer' >> roster/team.yaml"
  run_cmd "git add roster/team.yaml"
  run_cmd "git commit -m 'conflict-a: update role'"

  run_cmd "git switch main"
  run_cmd "git switch -C '$b'"
  run_cmd "sed -i '/Alice/{n;s/role: .*/role: Principal Engineer/}' roster/team.yaml 2>/dev/null || echo '  role: Principal Engineer' >> roster/team.yaml"
  run_cmd "git add roster/team.yaml"
  run_cmd "git commit -m 'conflict-b: update role'"

  run_cmd "git merge '$a'"
  run_cmd "git status"
  narrate "conflict, as expected -- keeping the current side (Principal Engineer)"
  run_cmd "sed -i -e '/^<<<<<<< /d' -e '/^=======\$/,/^>>>>>>> /d' roster/team.yaml"
  run_cmd "grep -c '<<<<' roster/team.yaml"
  run_cmd "git add roster/team.yaml"
  run_cmd "git commit --no-edit"
  run_cmd "git log --oneline --graph -4"

  run_cmd "git switch main"
  run_cmd "git branch -D '$a' '$b'"
}

step_lab5_undo() {
  cd "$REPO_DIR" || return 1
  narrate "Lab 5, part B -- safely undoing a change"
  local branch fix; branch="$(branch_name "undo-demo")"; fix="$(branch_name "undo-fix")"
  run_cmd "git switch main"
  run_cmd "git switch -C '$branch'"
  run_cmd "echo '- name: Oops Entry' >> roster/team.yaml"
  run_cmd "git add roster/team.yaml"
  run_cmd "git commit -m 'Oops, wrong entry'"
  run_cmd "git reset --soft HEAD~1"
  run_cmd "git status"
  # --soft kept the change staged: commit it again, then drop it for good.
  run_cmd "git commit -m 'Oops, wrong entry'"
  run_cmd "git reset --hard HEAD~1"
  run_cmd "git status"
  # Lab 5: the commit just reset away is still in the reflog.
  run_cmd "git reflog -5"
  run_cmd "git switch -c rescued 'HEAD@{1}'"
  run_cmd "git log --oneline -1"
  run_cmd "git switch '$branch'"
  run_cmd "git branch -D rescued"

  run_cmd "echo '- name: Reverted Later' >> roster/team.yaml"
  run_cmd "git add roster/team.yaml"
  run_cmd "git commit -m 'Example commit to revert'"
  run_cmd "git revert HEAD --no-edit"
  run_cmd "git log --oneline -3"
  run_cmd "git revert HEAD --no-edit"
  run_cmd "git log --oneline -4"

  run_cmd "git switch main"
  run_cmd "git branch -D '$branch'"

  # Break-fix: a pushed typo commit, undone with revert and a plain push.
  run_cmd "git switch -C '$fix'"
  run_cmd "sed -i '/Alice/{n;s/role: .*/role: Enginer/}' roster/team.yaml"
  run_cmd "git add roster/team.yaml"
  run_cmd "git commit -m 'Update roles'"
  run_cmd "git push -u origin '$fix'" || return 1
  run_cmd "git revert HEAD --no-edit"
  run_cmd "git push"
  run_cmd "git log --oneline -3"
  run_cmd "git status"
  run_cmd "git switch main"
  run_cmd "git push origin --delete '$fix'"
  run_cmd "git branch -D '$fix'"
  run_cmd "git status"
}

step_lab6_combine() {
  # Follows lab6.md: a practice trunk, a fast-forward, a real merge, a rebase (clean, then with a conflict),
  # a cherry-pick, and the diverged pull against a "teammate" clone. All local except the throwaway sync branch.
  cd "$REPO_DIR" || return 1
  narrate "Lab 6 -- how branches combine"
  local sync="sync-$BOT_USER" tm="$HOME/lab/teammate"
  # A restart re-enters the whole step: put away anything a half-finished run left behind.
  git rebase --abort >/dev/null 2>&1; git cherry-pick --abort >/dev/null 2>&1; git merge --abort >/dev/null 2>&1
  git switch main >/dev/null 2>&1
  git branch -D trunk ff-demo feat-a feat-b feat-c feat-d fix-branch "$sync" >/dev/null 2>&1
  git push origin --delete "$sync" >/dev/null 2>&1
  rm -rf "$tm"
  export GIT_EDITOR=true   # `git rebase --continue` would open an editor; nobody is typing

  run_cmd "git switch main" || return 1
  run_cmd "git switch -c trunk" || return 1
  run_cmd "git branch --show-current"

  narrate "step 2 -- a fast-forward"
  run_cmd "git switch -c ff-demo"
  run_cmd "echo one > ff1.txt && git add ff1.txt && git commit -m 'Add ff1'"
  run_cmd "echo two > ff2.txt && git add ff2.txt && git commit -m 'Add ff2'"
  run_cmd "git switch trunk"
  run_cmd "git merge ff-demo" || return 1
  run_cmd "git log --oneline --graph --decorate -4"

  narrate "step 3 -- two branches that both moved"
  run_cmd "git switch -c feat-a"
  run_cmd "echo a > a.txt && git add a.txt && git commit -m 'Add a'"
  run_cmd "git switch trunk"
  run_cmd "git switch -c feat-b"
  run_cmd "echo b > b.txt && git add b.txt && git commit -m 'Add b'"
  run_cmd "git switch trunk"
  run_cmd "git merge feat-a"
  run_cmd "git merge feat-b -m 'Merge feat-b into trunk'" || return 1
  run_cmd "git log --oneline --graph --decorate -6"
  run_cmd "git cat-file -p HEAD"

  narrate "step 4 -- rebase instead of merge"
  run_cmd "git switch -c feat-c"
  run_cmd "echo c > c.txt && git add c.txt && git commit -m 'Add c'"
  run_cmd "git switch trunk"
  run_cmd "echo t > t.txt && git add t.txt && git commit -m 'Add t on trunk'"
  run_cmd "git switch feat-c"
  run_cmd "git log --oneline --graph --decorate trunk feat-c -4"
  run_cmd "git rebase trunk" || return 1
  run_cmd "git log --oneline --graph --decorate trunk feat-c -4"
  run_cmd "git switch trunk"
  run_cmd "git merge feat-c"

  narrate "step 5 -- a rebase that conflicts"
  run_cmd "echo 'color: red' > shared.txt && git add shared.txt && git commit -m 'Add shared.txt'"
  run_cmd "git switch -c feat-d"
  run_cmd "echo 'color: blue' > shared.txt"
  run_cmd "git commit -am 'feat-d: blue'"
  run_cmd "git switch trunk"
  run_cmd "echo 'color: green' > shared.txt"
  run_cmd "git commit -am 'trunk: green'"
  run_cmd "git switch feat-d"
  run_cmd "git rebase trunk"
  run_cmd "git status"
  run_cmd "echo 'color: blue' > shared.txt"
  run_cmd "git add shared.txt"
  run_cmd "git rebase --continue" || return 1
  run_cmd "git log --oneline --graph --decorate trunk feat-d -4"

  narrate "step 6 -- cherry-pick the hotfix"
  run_cmd "git switch trunk"
  run_cmd "git switch -c fix-branch"
  run_cmd "echo patched > hotfix.txt && git add hotfix.txt && git commit -m 'Hotfix: patch the login'"
  run_cmd "echo wip > extra.txt && git add extra.txt && git commit -m 'Half-done feature'"
  run_cmd "git switch trunk"
  run_cmd "git log --oneline fix-branch -3"
  run_cmd "git cherry-pick fix-branch~1" || return 1
  run_cmd "git log --oneline -2"
  run_cmd "ls"

  narrate "step 7 -- the diverged pull, with a teammate clone"
  run_cmd "git switch main"
  run_cmd "git switch -c '$sync'" || return 1
  run_cmd "echo 'mine 1' > mine1.txt && git add mine1.txt && git commit -m 'Add mine1'"
  run_cmd "git push -u origin '$sync'" || return 1
  cd "$HOME/lab" || return 1
  run_cmd "git clone http://${BOT_USER}@${GIT_SERVER}/${FORGEJO_ORG}/${FORGEJO_REPO}.git teammate" || return 1
  cd "$tm" || return 1
  git config user.name "$BOT_USER"; git config user.email "$BOT_USER@example.com"
  run_cmd "git switch '$sync'" || return 1
  run_cmd "echo teammate > team1.txt && git add team1.txt && git commit -m 'Teammate adds team1'"
  run_cmd "git push" || return 1
  cd "$REPO_DIR" || return 1
  run_cmd "echo 'mine 2' > mine2.txt && git add mine2.txt && git commit -m 'Add mine2'"
  run_cmd "git push"
  run_cmd "git fetch"
  run_cmd "git status"
  run_cmd "git log --oneline --graph --decorate '$sync' 'origin/$sync'"
  run_cmd "git pull"
  run_cmd "git pull --rebase" || return 1
  run_cmd "git log --oneline --graph --decorate -4"
  run_cmd "git push" || return 1

  narrate "step 8 -- clean up"
  run_cmd "git switch main"
  run_cmd "git push origin --delete '$sync'"
  run_cmd "git branch -D '$sync' trunk ff-demo feat-a feat-b feat-c feat-d fix-branch"
  run_cmd "rm -rf '$tm'"
  run_cmd "git fetch --prune"
  run_cmd "git status"
  unset GIT_EDITOR
}

step_lab7_tidy() {
  # Follows lab7.md: a messy branch, rebase -i (squash/drop/reword), a fixup + autosquash, undo with ORIG_HEAD,
  # then push the rewrite with --force-with-lease, including the stale-info refusal against a teammate clone.
  cd "$REPO_DIR" || return 1
  narrate "Lab 7 -- tidy your history, then share it safely"
  local tb="tidy-$BOT_USER" tm="$HOME/lab/teammate"
  git rebase --abort >/dev/null 2>&1
  git switch main >/dev/null 2>&1
  git branch -D tidy "$tb" >/dev/null 2>&1
  git push origin --delete "$tb" >/dev/null 2>&1
  rm -rf "$tm"
  export GIT_EDITOR=true

  run_cmd "git switch -c tidy" || return 1
  run_cmd "echo '# Project notes' > tidy-notes.txt && git add tidy-notes.txt && git commit -m 'Add notes file'"
  run_cmd "echo 'Runs on port 8080' >> tidy-notes.txt && git commit -am 'wip'"
  run_cmd "echo \"print('here')\" > debug.txt && git add debug.txt && git commit -m 'debug print, remove me'"
  run_cmd "echo 'Tests: run make test' >> tidy-notes.txt && git commit -am 'Add testing notes'"
  run_cmd "git log --oneline main..tidy"
  run_cmd "GIT_SEQUENCE_EDITOR=\"sed -i -e '2s/^pick/fixup/' -e '3s/^pick/drop/'\" git rebase -i main" || return 1
  run_cmd "git log --oneline main..tidy"
  run_cmd "GIT_SEQUENCE_EDITOR=\"sed -i '1s/^pick/reword/'\" git rebase -i main" || return 1
  run_cmd "sed -i '1s/.*/# Project Notes/' tidy-notes.txt && git add tidy-notes.txt"
  run_cmd "git commit --fixup \"\$(git rev-list --reverse main..tidy | head -1)\"" || return 1
  run_cmd "git log --oneline main..tidy"
  run_cmd "GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash main" || return 1
  run_cmd "git log --oneline main..tidy"
  run_cmd "git reset --hard ORIG_HEAD"
  run_cmd "git log --oneline main..tidy"
  run_cmd "GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash main" || return 1

  narrate "steps 7-8 -- push the rewrite, then let a teammate collide with it"
  run_cmd "git branch -m tidy '$tb'"
  run_cmd "git push -u origin HEAD" || return 1
  run_cmd "git commit --amend -m 'Add testing notes (reviewed)'"
  run_cmd "git push"
  run_cmd "git push --force-with-lease" || return 1
  cd "$HOME/lab" || return 1
  run_cmd "git clone http://${BOT_USER}@${GIT_SERVER}/${FORGEJO_ORG}/${FORGEJO_REPO}.git teammate" || return 1
  cd "$tm" || return 1
  git config user.name "$BOT_USER"; git config user.email "$BOT_USER@example.com"
  run_cmd "git switch '$tb'" || return 1
  run_cmd "echo 'Teammate was here' > teammate.txt && git add teammate.txt && git commit -m \"Teammate's commit\""
  run_cmd "git push" || return 1
  cd "$REPO_DIR" || return 1
  run_cmd "echo 'Reviewed by the team' > review.txt && git add review.txt && git commit --amend --no-edit"
  run_cmd "git push --force-with-lease"
  run_cmd "git fetch"
  run_cmd "git rebase 'origin/$tb'" || return 1
  run_cmd "git push --force-with-lease" || return 1
  run_cmd "git log --oneline 'origin/$tb' -5"

  narrate "step 9 -- clean up"
  run_cmd "git switch main"
  run_cmd "git push origin --delete '$tb'"
  run_cmd "git branch -D '$tb'"
  run_cmd "rm -rf '$tm'"
  unset GIT_EDITOR
}

step_lab8_toolkit() {
  # Follows lab8.md: alias, worktree, submodule (local file repos), a pre-commit hook, shallow + sparse clone, clean.
  cd "$REPO_DIR" || return 1
  narrate "Lab 8 -- the team toolkit"
  local tk="$HOME/lab/toolkit"
  rm -rf "$tk"
  run_cmd "git config --global alias.lg 'log --oneline --graph --decorate --all'"
  run_cmd "git lg -5"
  run_cmd "git config --global --get-regexp '^alias\\.'"

  run_cmd "mkdir -p '$tk' && cd '$tk' && git init -b main app && cd app" || return 1
  run_cmd "echo '# App' > README.md && git add README.md && git commit -m 'Start the app'"
  run_cmd "git switch -c feature"
  run_cmd "echo 'work in progress' > feature.txt && git add feature.txt && git commit -m 'Start the feature'"
  run_cmd "git worktree add ../app-review -b review-fix main" || return 1
  run_cmd "git worktree list"
  run_cmd "cd ../app-review && echo fixed > fix.txt && git add fix.txt && git commit -m 'A fix, made in the second folder' && cd ../app"
  run_cmd "git switch review-fix"
  run_cmd "git merge review-fix -m 'Take the review fix'"
  run_cmd "git worktree remove ../app-review"
  run_cmd "git branch -d review-fix"

  run_cmd "cd '$tk' && git init -q --bare -b main lib.git && git clone -q lib.git lib-work"
  run_cmd "cd lib-work && git config user.name '$BOT_USER' && git config user.email '$BOT_USER@example.com' && echo 'version 1' > lib.txt && git add lib.txt && git commit -m 'Library v1' && git push -q origin main && cd ../app"
  run_cmd "git -c protocol.file.allow=always submodule add '$tk/lib.git' vendor/lib" || return 1
  run_cmd "git diff --cached --stat"
  run_cmd "cat .gitmodules"
  run_cmd "git ls-files -s vendor/lib"
  run_cmd "git commit -m 'Add the library as a submodule'"
  run_cmd "git -C ../lib-work commit --allow-empty -m 'Library v2' && git -C ../lib-work push -q origin main"
  run_cmd "git -c protocol.file.allow=always submodule update --remote vendor/lib" || return 1
  run_cmd "git status"
  run_cmd "git add vendor/lib && git commit -m 'Move to library v2'"
  run_cmd "git clone -q '$tk/app' '$tk/app-copy'"
  run_cmd "git -C '$tk/app-copy' -c protocol.file.allow=always submodule update --init" || return 1

  run_cmd "printf '#!/bin/sh\nif git diff --cached | grep -q \"DO NOT COMMIT\"; then echo blocked >&2; exit 1; fi\n' > .git/hooks/pre-commit"
  run_cmd "chmod +x .git/hooks/pre-commit" || return 1
  run_cmd "echo 'DO NOT COMMIT this' > scratch.txt && git add scratch.txt"
  run_cmd "git commit -m 'Add scratch notes'"
  run_cmd "echo 'a harmless line' > scratch.txt && git add scratch.txt && git commit -m 'Add scratch notes'"

  run_cmd "cd '$tk' && git clone --depth 1 --sparse 'file://$REPO_DIR' slim" || return 1
  run_cmd "cd slim && git log --oneline | wc -l && ls"
  run_cmd "git sparse-checkout set roster" || return 1
  run_cmd "ls"
  run_cmd "git sparse-checkout disable && git fetch --unshallow"

  run_cmd "cd '$tk/app' && echo junk > temp.log && mkdir tmpdir && echo junk > tmpdir/a.txt"
  run_cmd "git clean -nd" || return 1
  run_cmd "git clean -fd"

  cd "$REPO_DIR" || return 1
  run_cmd "rm -rf '$tk'"
  run_cmd "git config --global --unset alias.lg"
}

# How far into the curriculum each persona gets per round -- this, plus the
# delay ranges set above, is what makes the expert visibly "further along"
# than the novice over the course of a demo: the novice's round never even
# includes the Lab 3-5 steps, no matter how long it runs. Sized so that in
# roughly a 10-minute demo window (see engine/README.md) the expert cycles
# through the whole list a couple of times, the intermediate bot gets
# through Lab 4 once or twice, and the novice is still visibly working
# through Lab 1/Lab 2 material by the time you'd wrap up a live walkthrough.
case "$PERSONA" in
  expert)
    STEPS=(
      step_ensure_clone
      step_sync_main
      step_lab1_branch_and_edit
      step_lab1_push_and_pr
      step_lab2_review_and_undo
      step_lab2_shape
      step_lab3_stash
      step_lab4_history
      step_lab5_conflict
      step_lab5_undo
      step_lab6_combine
      step_lab7_tidy
      step_lab8_toolkit
      step_wrap_round
    )
    ;;
  intermediate)
    STEPS=(
      step_ensure_clone
      step_sync_main
      step_lab1_branch_and_edit
      step_lab1_push_and_pr
      step_lab2_review_and_undo
      step_lab2_shape
      step_lab3_stash
      step_lab4_history
      step_wrap_round
    )
    ;;
  novice)
    STEPS=(
      step_ensure_clone
      step_sync_main
      step_lab1_branch_and_edit
      step_lab1_push_and_pr
      step_lab2_review_and_undo
      step_lab2_shape
      step_wrap_round
    )
    ;;
esac

# -- Challenges and the wrong-branch drill ---------------------------------------------------------
GF_REPO="$BOT_USER/challenge-repo"
GF_DIR="$HOME/lab/challenge-repo"

gf_start() { # start challenge $1 from a clean copy and cd into it
  cd "$HOME/lab" && rm -rf "$GF_DIR"
  printf '%s@dojo:~$ dojo challenge reset %s\n' "$BOT_USER" "$1"
  GF_OUT="$(dojo challenge reset "$1" 2>&1)"; local rc=$?
  printf '%s\n' "$GF_OUT"
  [ "$rc" = 0 ] || return 1
  cd "$GF_DIR" || return 1
  git config user.name "$BOT_USER"; git config user.email "$BOT_USER@example.com"
}

gf_open_pr() { # $1 = branch, $2 = title; echoes the PR number
  api_curl -X POST "$API/repos/$GF_REPO/pulls" -H 'Content-Type: application/json' \
    -d "{\"head\":\"$1\",\"base\":\"main\",\"title\":\"$2\"}" | grep -o '"number":[0-9]*' | head -1 | cut -d: -f2
}

step_gf_wrong_branch() {
  # Lab 1 step 9: commit on `main` by mistake, carry the commit to a branch, put `main` back.
  # Entirely local -- nothing is pushed and `main` is only ever reset to what the server already
  # has, so this touches no shared state. Earns f-main ("Living Dangerously", worth nothing) on the
  # commit and l1-rescue on the reset; the branch is what tells l1-rescue from Lab 5's l5-reset, so
  # the reset has to happen while on `main`.
  cd "$REPO_DIR" || return 1
  local branch notes; branch="$(branch_name "notes")"; notes="notes-${BOT_USER}.md"
  narrate "Lab 1, step 9 -- the mistake everyone makes once: editing straight on main"
  run_cmd "git checkout main"
  # A restart re-enters the whole step, so drop anything a half-finished run left behind.
  git branch -D "$branch" >/dev/null 2>&1
  run_cmd "printf '# Notes from round %s\\n' '$ROUND' > '$notes'"
  run_cmd "git add '$notes'"
  run_cmd "git commit -m 'Add $BOT_USER notes (round $ROUND)'"
  run_cmd "git log --oneline -2"
  narrate "...that went on main. Label the commit first, then move main off it"
  run_cmd "git branch '$branch'"
  run_cmd "git log --oneline --graph --decorate -2"
  run_cmd "git fetch"
  run_cmd "git reset --hard origin/main"
  run_cmd "git status"
  narrate "main is back to the server's version -- and the commit is safe on $branch"
  run_cmd "git checkout '$branch'"
  run_cmd "git log --oneline -1"
  run_cmd "git checkout main"
  run_cmd "git branch -d '$branch'"
  narrate "-d refuses an unmerged branch, as the lab says -- forcing it, this was only a drill"
  run_cmd "git branch -D '$branch'"
}

step_gf_c1() {
  narrate "Challenge c1 -- The Hotfix"
  gf_start c1 || return 1
  run_cmd "dojo check c1"   # before any work: a student sees a FAIL line per criterion, not just "not yet"
  run_cmd "git switch -c hotfix-$BOT_USER"
  # Only the process is checked: change the line under my own name.
  run_cmd "sed -i '/^- name: $BOT_USER\$/{n;s/role: .*/role: Software Engineer/}' roster/team.yaml"
  run_cmd "git diff --stat"
  run_cmd "git commit -am 'hotfix: fix my role'"
  run_cmd "git push -u origin hotfix-$BOT_USER"
  local n; n="$(gf_open_pr "hotfix-$BOT_USER" "hotfix: fix my role")"
  narrate "opened PR #${n:-?} in $GF_REPO"
  [ -n "$n" ] || return 1
  run_cmd "dojo check c1"
}

step_gf_c2() {
  narrate "Challenge c2 -- The Detective"
  gf_start c2 || return 1
  local line hash who
  # The goal sentence ("...introduced `meetings_per_day: 11`..."), wherever the
  # challenge text puts it: it used to be a "Goal: " line, now it is under "## Goal".
  line="$(printf '%s\n' "$GF_OUT" | sed -n 's/.*introduced `\([^`]*\)`.*/\1/p' | head -1)"
  [ -n "$line" ] || { narrate "could not read the target line from the goal"; return 1; }
  run_cmd "dojo check c2"   # check-solve-check: nothing done yet, so FAIL lines
  run_cmd "git log -S'$line' --format='%h %an' -- config/settings.yaml"
  hash="$(git log -S"$line" --format=%h -- config/settings.yaml | tail -1)"
  who="$(git log -S"$line" --format=%an -- config/settings.yaml | tail -1)"
  run_cmd "git switch -c case-$BOT_USER"
  run_cmd "echo '$hash $who' > answer.txt"
  run_cmd "git add answer.txt"
  run_cmd "git commit -m 'Case closed'"
  run_cmd "dojo check c2"   # committed but not pushed: a partial result, so some PASS and some FAIL
  run_cmd "git push -u origin case-$BOT_USER"
  run_cmd "dojo check c2"
}

step_gf_capstone() {
  narrate "Capstone -- The Great Merge"
  gf_start capstone || return 1
  run_cmd "dojo check capstone"   # check-solve-check: before any work
  run_cmd "git switch -c release-$BOT_USER"
  run_cmd "git merge origin/feature-a"
  run_cmd "git merge origin/feature-b"   # conflicts in CHANGELOG.md: expected
  run_cmd "sed -i '/^<<<<<<< /d;/^=======\$/d;/^>>>>>>> /d' CHANGELOG.md"
  run_cmd "git add CHANGELOG.md"
  run_cmd "git commit --no-edit"
  run_cmd "git log --oneline"
  run_cmd "git revert --no-edit \$(git log --format=%h --grep='Make deploys faster' -1)"
  run_cmd "git rm -q debug.log"
  run_cmd "echo '*.log' >> .gitignore"
  run_cmd "git add .gitignore"
  run_cmd "git commit -m 'Stop tracking logs'"
  run_cmd "git push -u origin release-$BOT_USER"
  local n; n="$(gf_open_pr "release-$BOT_USER" "Release both features")"
  narrate "opened PR #${n:-?} in $GF_REPO"
  [ -n "$n" ] || return 1
  api_curl -X POST "$API/repos/$GF_REPO/pulls/$n/merge" -H 'Content-Type: application/json' -d '{"Do":"merge"}'
  run_cmd "dojo check capstone"
}

# Lab 4 runs in the practice repo `lab-history` builds (~/lab/history-repo), not the sample repo.
# It follows lab4.md: browse, filter, show, blame/log -p, the pickaxe hunt for the leaked key, then the
# throwaway-branch diff. Without `lab-history` (an image built before it existed) it falls back to
# gf_sample_repo_lab4_history, the walk over the sample repo defined with the other labs above.
step_lab4_history() {
  if ! command -v lab-history >/dev/null 2>&1; then gf_sample_repo_lab4_history; return; fi
  narrate "Lab 4 -- investigating a longer history (lab-history practice repo)"
  run_cmd "lab-history"
  cd "$HOME/lab/history-repo" || return 1
  git config user.name "$BOT_USER"; git config user.email "$BOT_USER@example.com"
  run_cmd "cat CASE.md"
  run_cmd "git log --oneline --graph --all"
  run_cmd "git log --merges --oneline"
  run_cmd "git log --oneline --author=Bob"
  run_cmd "git log --oneline --author=Bob -- config/app.yaml"
  run_cmd "git log --oneline --since=2026-08-07"
  run_cmd "git log --stat --oneline -4"
  local db; db="$(git log --format=%h --grep='Add database settings' -1)"
  run_cmd "git show $db"
  run_cmd "git blame config/app.yaml"
  run_cmd "git log -p config/app.yaml | head -60"
  narrate "hunting for the leaked key"
  run_cmd "git log -S'Dkx8Q~' --oneline"
  local added; added="$(git log -S'Dkx8Q~' --format=%h | tail -1)"
  run_cmd "git show $added"
  command -v gitleaks >/dev/null 2>&1 && run_cmd "gitleaks git -v --no-banner ."
  run_cmd "git shortlog -sn --no-merges HEAD"
  run_cmd "git shortlog -sn HEAD"
  run_cmd "echo 'INC-204: Bob lowered the timeout; the secret went in with $added' >> ~/lab/case-notes.txt"

  narrate "tag a release, look back at it detached, then bisect for the bad timeout"
  run_cmd "git tag v1.0 \$(git log --format=%h --grep='Add deploy script' -1)"
  run_cmd "git tag -a v1.1 -m 'Release 1.1'"
  run_cmd "git tag"
  run_cmd "git show v1.0 --stat"
  run_cmd "git log --oneline --decorate -4"
  run_cmd "git switch --detach v1.0"
  run_cmd "git status"
  run_cmd "git branch --show-current"
  run_cmd "cat deploy.sh"
  run_cmd "echo '# scratch' >> README.md"
  run_cmd "git commit -am 'Scratch work while detached'"
  run_cmd "git switch main"
  run_cmd "git branch rescue \$(git reflog -1 --format=%h HEAD@{1})"
  run_cmd "git branch -D rescue"
  run_cmd "git bisect start"
  run_cmd "git bisect bad \$(git log --format=%h --grep='Document the deploy script' -1)"
  run_cmd "git bisect good \$(git log --format=%h --grep='Add app config' -1)"
  run_cmd "git bisect reset"
  run_cmd "git bisect start"
  run_cmd "git bisect bad \$(git log --format=%h --grep='Document the deploy script' -1)"
  run_cmd "git bisect good \$(git log --format=%h --grep='Add app config' -1)"
  run_cmd "git bisect run sh -c \"grep -q 'timeout: 30' config/app.yaml\""
  run_cmd "git bisect reset"

  local branch; branch="$(branch_name "lab4-explore")"
  run_cmd "git switch -c '$branch'"
  run_cmd "sed -i 's/port: 8080/port: 9090/' config/app.yaml"
  run_cmd "git add config/app.yaml"
  run_cmd "git commit -m 'Lab 4: branch comparison example'"
  run_cmd "git diff main..$branch"
  run_cmd "git diff $branch..main"
  run_cmd "git switch main"
  run_cmd "git branch -D '$branch'"
  run_cmd "git status"
  cd "$REPO_DIR" || return 1
}

# The pre/post quiz (modules/quiz): a guessing bot before the labs, the right answers after. The letters match
# workshops/git-fundamentals/quiz/questions.json; skipped quietly where the quiz module is not running.
step_gf_quiz_pre() {
  narrate "Pre quiz -- guessing, as a beginner might"
  dojo quiz status >/dev/null 2>&1 || { narrate "no quiz service here"; return 0; }
  run_cmd "dojo quiz pre --answers cccccccccc"
}

step_gf_quiz_post() {
  dojo quiz status >/dev/null 2>&1 || return 0
  narrate "Post quiz -- after the labs"
  run_cmd "dojo quiz post --answers baadcdabaa"
  run_cmd "dojo quiz status"
}

# The wrong-branch drill follows the Lab 1 PR step (every persona reaches Lab 1, so every bot runs
# it); the challenges go after the labs, just before the round ends, and only where dojo challenge
# exists (achievements off = no challenges).
gf_challenges=0
command -v dojo challenge >/dev/null 2>&1 && gf_challenges=1
gf_steps=(step_gf_quiz_pre)
for s in "${STEPS[@]}"; do
  [ "$s" = step_wrap_round ] && [ "$gf_challenges" = 1 ] && gf_steps+=(step_gf_c1 step_gf_c2 step_gf_capstone)
  [ "$s" = step_wrap_round ] && gf_steps+=(step_gf_quiz_post)
  gf_steps+=("$s")
  [ "$s" = step_lab1_push_and_pr ] && gf_steps+=(step_gf_wrong_branch step_lab1_own_machine)
done
STEPS=("${gf_steps[@]}")
