#!/usr/bin/env bash
# Smoke test for git_flow.sh — non-mutating except .git/hooks (cleaned up)
# and repo-local git identity if unset. Exit 0 iff no FAILs.
set -uo pipefail
cd "$(dirname "$0")/../../../.." || exit 99
PASS=0; FAIL=0
ok()  { PASS=$((PASS+1)); echo "PASS: $1"; }
bad() { FAIL=$((FAIL+1)); echo "FAIL: $1"; }
check_contains() { grep -qF -- "$3" "$2" 2>/dev/null && ok "$1" || bad "$1 (missing: $3)"; }

echo "== syntax / version =="
bash -n git_flow.sh 2>/tmp/gf_e && ok "bash -n syntax" || bad "bash -n: $(cat /tmp/gf_e)"
v_script=$(grep -oE 'VERSION="[0-9.]+"' git_flow.sh | head -1 | cut -d'"' -f2)
v_cli=$(bash git_flow.sh --version 2>/dev/null)
[[ "$v_cli" == "$v_script" ]] && ok "--version matches script ($v_script)" || bad "--version '$v_cli' != script '$v_script'"

echo "== help flags =="
bash git_flow.sh --help > /tmp/gf_help.txt 2>&1
for f in --wizard --health --status --sync --branch --commit --push --mr --mr-text \
         --undo-commit --update --discard --jira-status --repo-status --install-hook \
         --install-push-hook --cleanup-stale-branches --squash --conventional-type \
         --worktree --jira-api-token --gitlab-token --webhook-url --commit-template \
         --mr-template --prune-remote --validate-config --completion --dry-run --carry; do
  check_contains "help has $f" /tmp/gf_help.txt "$f"
done

echo "== completion =="
bash git_flow.sh --completion > /tmp/gf_comp.txt 2>&1
check_contains "completion defines _git_flow" /tmp/gf_comp.txt "_git_flow"

echo "== validate-config =="
git config user.name "Test User" >/dev/null 2>&1
git config user.email "test@example.com" >/dev/null 2>&1
bash git_flow.sh --validate-config > /tmp/gf_vc.txt 2>&1; rc=$?
[[ $rc -eq 0 ]] && ok "validate-config exit 0 (warnings allowed)" || bad "validate-config exit $rc"

echo "== health / status =="
bash git_flow.sh --health > /tmp/gf_h.txt 2>&1 && ok "--health exit 0" || bad "--health failed"
check_contains "health shows CURRENT marker" /tmp/gf_h.txt "[CURRENT]"
bash git_flow.sh --status > /tmp/gf_s.txt 2>&1 && ok "--status exit 0" || bad "--status failed"

echo "== repo-status (--base main, this repo) =="
bash git_flow.sh --repo-status "$(basename "$PWD")" --base main --no-fetch > /tmp/gf_rs.txt 2>&1 \
  && ok "--repo-status exit 0" || bad "--repo-status failed"
n_remote=$(grep -c "^Remote" /tmp/gf_rs.txt)
[[ "$n_remote" -eq 1 ]] && ok "repo-status single Remote line" || bad "repo-status Remote lines = $n_remote"

echo "== jira-status =="
bash git_flow.sh --jira-status PROJ-123 --base main --no-fetch > /tmp/gf_js.txt 2>&1 \
  && ok "--jira-status exit 0" || bad "--jira-status failed"
check_contains "jira-status shows MR section" /tmp/gf_js.txt "MR:"
bash git_flow.sh --jira-status BADID --base main --no-fetch >/dev/null 2>&1; rc=$?
[[ $rc -eq 2 ]] && ok "--jira-status invalid ID exits 2" || bad "--jira-status invalid exit $rc"

echo "== hooks (installed then removed) =="
bash git_flow.sh --install-hook >/dev/null 2>&1
[[ -x .git/hooks/pre-commit ]] && ok "--install-hook executable" || bad "--install-hook"
check_contains "pre-commit validates WI format" .git/hooks/pre-commit "WI:"
rm -f .git/hooks/pre-commit
bash git_flow.sh --install-push-hook >/dev/null 2>&1
[[ -x .git/hooks/pre-push ]] && ok "--install-push-hook executable" || bad "--install-push-hook"
rm -f .git/hooks/pre-push

echo "== dry-run branch (no mutation) =="
before=$(git branch --show-current)
bash git_flow.sh -c "$(basename "$PWD")" --branch -j PROJ-123 -d "test check" --base main --dry-run --no-fetch -y > /tmp/gf_dr.txt 2>&1
after=$(git branch --show-current)
[[ "$before" == "$after" ]] && ok "dry-run branch leaves branch unchanged" || bad "dry-run changed branch: $before -> $after"
check_contains "dry-run prints would-run checkout" /tmp/gf_dr.txt "would run: git checkout -b"

echo "== template substitution (throwaway feature branch) =="
printf 'handle {JIRA_ID} on {BRANCH} type {TYPE}\n' > /tmp/gf_commit_template.txt
printf 'MR for {JIRA_ID} branch {BRANCH} base {BASE_BRANCH} remote {REMOTE}\n' > /tmp/gf_mr_template.md
if git checkout -q -b feature/PROJ-123-test 2>/dev/null; then
  # Ensure there is something to commit even in a pristine clone/CI checkout
  # (locally this test previously passed only thanks to unrelated dirty files).
  printf '\ntemplate smoke test\n' >> .gf-template-probe.txt
  bash git_flow.sh -c "$(basename "$PWD")" --commit --commit-template /tmp/gf_commit_template.txt \
    --all --base main --dry-run --no-fetch -y -j PROJ-123 --conventional-type fix > /tmp/gf_tpl.txt 2>&1
  check_contains "commit template + conventional prefix" /tmp/gf_tpl.txt "fix: WI: PROJ-123: handle PROJ-123 on feature/PROJ-123-test type fix"
  bash git_flow.sh --mr-text --mr-template /tmp/gf_mr_template.md --base main --no-fetch -y -j PROJ-123 > /tmp/gf_mrt.txt 2>&1
  check_contains "MR template substitution" /tmp/gf_mrt.txt "MR for PROJ-123 branch feature/PROJ-123-test"
  git checkout -q main >/dev/null 2>&1 || git checkout -q - 2>/dev/null
  git branch -D feature/PROJ-123-test >/dev/null 2>&1
  rm -f .gf-template-probe.txt
else
  bad "could not create throwaway feature branch for template test"
fi

echo ""
echo "===== SUMMARY: PASS=$PASS FAIL=$FAIL ====="
[[ $FAIL -eq 0 ]]
