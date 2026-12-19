# AUTOSAR Git + Jira + GitLab Complete Documentation (`git_flow` v3.1.1)

This document covers every detail of the `git_flow` workflow assistant: why it exists, where to put it, how to run it, every screen and prompt in sequence, every safety check and edge case, all command-line flags, environment variables, exit codes, and recovery steps.

---

## Table of Contents

1. [Why This Tool Exists (The AUTOSAR + GitLab Problem)](#1-why-this-tool-exists-the-autosar--gitlab-problem)
2. [Files Included & Where to Place Them](#2-files-included--where-to-place-them)
3. [Quick Start (Daily Workflow in 2 Steps)](#3-quick-start-daily-workflow-in-2-steps)
4. [Detailed Step-by-Step Flow & Every Case Handled](#4-detailed-step-by-step-flow--every-case-handled)
   - [Phase 1: Startup & Dry-Run Mode](#phase-1-startup--dry-run-mode)
   - [Phase 2: Workspace Overview Dashboard (Seeing All Changes)](#phase-2-workspace-overview-dashboard-seeing-all-changes)
   - [Phase 3: Syncing ALL Repositories (`s` or `--sync`)](#phase-3-syncing-all-repositories-s-or---sync)
   - [Phase 4: Pre-Flight Health Checks on a Component](#phase-4-pre-flight-health-checks-on-a-component)
   - [Phase 5: Action 1 — Starting a New Branch](#phase-5-action-1--starting-a-new-branch)
   - [Phase 6: Action 2 — Committing Changes](#phase-6-action-2--committing-changes)
   - [Phase 7: Action 3 — Pushing & Raising the GitLab MR](#phase-7-action-3--pushing--raising-the-gitlab-mr)
   - [Phase 8: Action 4 — Generating MR Text Only](#phase-8-action-4--generating-mr-text-only)
   - [Phase 9: Multi-Component Loop](#phase-9-multi-component-loop)
   - [Phase 10: Menu Failure Resilience](#phase-10-menu-failure-resilience-never-kicked-out-mid-task)
5. [Fast One-Line CLI Commands (Non-Menu Usage)](#5-fast-one-line-cli-commands-non-menu-usage)
6. [Complete CLI Flags Reference](#6-complete-cli-flags-reference)
7. [Environment Variables (Team Customization)](#7-environment-variables-team-customization)
8. [Exit Codes Reference](#8-exit-codes-reference)
8.5. [Advanced Features](#85-advanced-features)
9. [Troubleshooting & Recovery Cheat-Sheet](#9-troubleshooting--recovery-cheat-sheet)
10. [Safe Rollout & First-Time Verification Checklist (Company Codebase)](#10-safe-rollout--first-time-verification-checklist-company-codebase)

---

## 1. Why This Tool Exists (The AUTOSAR + GitLab Problem)

In an AUTOSAR project hosted on GitLab, developers work with a **Main Repository** that contains a `.repo` directory and many **nested component repositories** (e.g., `dcm`, `can`, `rte`, `dem`, `com`).

Doing Git operations manually across nested repos causes frequent mistakes and wasted time:
1. **Forgetting `git fetch --all` in `.repo` and in the component:** Developers start work without fetching the latest remote state.
2. **`develop` not showing up in `git branch`:** Because AUTOSAR components often check out in **Detached HEAD** state (`HEAD detached at <commit>`), running `git branch` does not list `develop` at all—`origin/develop` is only visible in VS Code's **Git Graph**. Developers have to manually find `origin/develop`, create a local tracking `develop` branch, and pull it.
3. **Branching from the wrong place:** Developers forget to switch to `develop` and pull before creating a new branch, accidentally branching off an old branch or stale commit.
4. **Committing directly on `develop` or in `Detached HEAD`:** Developers edit files and commit before realizing they never created a task branch.
5. **Inconsistent branch names & commit messages:** Forgetting the Jira ID or description in branch names (`PROJ-123-title` or `feature/PROJ-123-title`) or in `git commit -m "PROJ-123: description"`, leading to GitLab push-hook or pipeline rejections.
6. **Committing unwanted generated files:** AUTOSAR tools (DaVinci, EB Tresos, code generators) often modify extra `.arxml` or log files that shouldn't be committed with `git add -A`.
7. **Manual upstream push commands:** Having to type `git push --set-upstream origin <long-branch-name>` every time.
8. **Repetitive GitLab MR creation:** Manually copying branch names, commit logs, and descriptions into GitLab.

`git_flow` automates all 8 of these from the **Main Repo folder** while never force-pushing or deleting your work.

---

## 2. Files Included & Where to Place Them

Copy these files into your **Main AUTOSAR Project Root folder**:

```text
My_AUTOSAR_Project/                <-- Place all git_flow files HERE (Main Repo Root)
 ├── .git/                         (Main repository)
 ├── .repo/                        (Optional .repo directory)
 ├── git_flow.bat                  <-- Windows launcher (legacy, see deprecation note below)
 ├── git_flow.ps1                  <-- PowerShell engine (legacy, see deprecation note below)
 ├── git_flow.sh                   <-- Bash engine — canonical, fully-featured (Git Bash / WSL / Linux / macOS)
 ├── .gitattributes                <-- Line-ending rules (.sh/.md = LF, .ps1/.bat = CRLF)
 ├── GIT_FLOW_PLAYBOOK.md          <-- This documentation
 └── components/                   (Nested AUTOSAR component folders)
      ├── can/                     (.git inside)
      ├── dcm/                     (.git inside)
      └── rte/                     (.git inside)
```

### Why is there a `git_flow.bat` file for Windows?
Many corporate Windows laptops block `.ps1` scripts by default with:
`File git_flow.ps1 cannot be loaded. The file is not digitally signed (PSSecurityException).`
Running **`.\git_flow.bat`** automatically invokes PowerShell with `-NoProfile -ExecutionPolicy Bypass` for that single run—so it works on every Windows PC without admin rights. It also pauses before closing if someone double-clicks `git_flow.bat` in Windows File Explorer.

> **Deprecation note (v3.1.0):** `git_flow.ps1` / `git_flow.bat` are now **legacy**. All new features
> (`.git_flowrc`, `--jira-status`, `--repo-status`, `--worktree`, webhooks, `--squash`, conventional
> commit prefixes, template files, shell completion, `--validate-config`, pre-push hook, and menu
> failure resilience) are implemented **only in `git_flow.sh`**. To avoid maintaining two engines in
> parallel, standardize on `git_flow.sh` via **Git Bash or WSL** on Windows. The `.ps1`/`.bat` files
> remain in the repo for basic workflow compatibility but will not receive new features.

---

## 3. Quick Start (Daily Workflow in 2 Steps)

Always open your terminal in the **Main Project Root** (`My_AUTOSAR_Project/`) and run:

```powershell
# Windows (PowerShell or Command Prompt):
.\git_flow.bat

# Git Bash / Linux:
./git_flow.sh
```

1. **To Start a Task:**
   Run `.\git_flow.bat` -> Pick your component number (e.g., `2` for `dcm`) -> Pick **`[1] Start New Branch`** -> Enter your Jira ID (`PROJ-123`), choose prefix (`[1] none` for `PROJ-123-title` or `[2] feature` for `feature/PROJ-123-title`), and enter the branch title (`fix can parser`).
2. **To Finish a Task & Raise an MR:**
   Run `.\git_flow.bat` -> Pick the component marked with `*` (modified files) -> Pick **`[2] Commit changes (+ Push & Raise GitLab MR)`** -> Enter your commit description (`handle empty frame`).

---

## 4. Detailed Step-by-Step Flow & Every Case Handled

Below is the exact chronological sequence of what happens when you run `.\git_flow.bat` (or `./git_flow.sh`).

```mermaid
flowchart TD
    A["Run .\git_flow.bat from Main Repo"] --> C["Scan Main Repo + All Nested Component Repos"]
    C --> D["Display Workspace Overview Dashboard"]
    D --> E{"What do you select?"}
    
    E -->|"Type 's' (Sync All)"| F["Fetch .repo + Fetch All Components"]
    F --> G["Create/Checkout local 'develop' & Pull latest in all clean repos"]
    
    E -->|"Pick Component (1..N or name)"| H["Pre-Flight Checks + Fetch .repo + git fetch --all"]
    H --> I{"Main Action Menu"}
    
    I -->|"[1] Start New Branch"| J["Validate Jira ID + Prefix Type + Required Title"]
    J --> K["Guard Dirty Tree (Stash) & Detached Commits (Rescue)"]
    K --> L["Find origin/develop -> Create/Checkout local 'develop' -> git pull"]
    L --> M["git checkout -b <branch-name>"]
    
    I -->|"[2] Commit + Push + MR"| N{"On develop or Detached HEAD?"}
    N -->|"Yes"| O["Auto-Rescue: Move edits & commits to a new Jira branch"]
    N -->|"No"| P["Stage All OR Interactive File Picker (1 3)"]
    O --> P
    P --> Q["Secret Scan + Commit 'JIRA-123: description'"]
    Q --> R["Conflict Check vs origin/develop + git push --set-upstream"]
    R --> S["GitLab Auto-MR + Copy MR Description to Clipboard + Open Browser"]
```

---

### Phase 1: Startup & Explicit Dry-Run Mode (`--dry-run`)

Running `.\git_flow.bat` or `./git_flow.sh` starts immediately in **Normal Mode** — there is **no startup prompt**. To preview commands without modifying anything, pass `--dry-run` (or `-n`):
- Read-only checks (`git status`, `git fetch --all`, conflict checks) still run so the preview is 100% accurate.
- Every command that would modify your repo (`git checkout`, `git pull`, `git add`, `git commit`, `git push`) is **not executed**—it is only printed in yellow as `[dry-run] would run: git ...`.
- During dry-run, push/MR/commit success messages are prefixed with `(simulated)` instead of `[OK]` so you never mistake a preview for a real action.

---

### Phase 2: Workspace Overview Dashboard (Seeing All Changes)

Next, the script scans your Main Repo and all nested subfolders (up to depth 10, skipping `build`, `out`, `dist`, `node_modules`, `.venv`, `.repo`, etc.) for Git repositories and displays the **Workspace Overview**:

```text
==> Workspace Overview (4 repositories under C:\Projects\My_AUTOSAR_Project)
    [1]   My_AUTOSAR_Project (Main Repo) [develop]                    -> clean
    [2] * components/can                 [DETACHED@371a656]           -> 2 changed file(s)
             M src/can_driver.c
            ?? cfg/can_temp.arxml
    [3] ^ components/dcm                 [PROJ-123-fix-can-parser]    -> clean (1 unpushed commit(s) ready to push)
    [4]   components/rte                 [develop]                    -> clean
```

#### What every symbol and label means:
- **`[1]..[N]`:** The repository number you can type to select it.
- **`*` (Yellow row):** This repository has **uncommitted modified, staged, or untracked files**. Up to 6 changed file paths are listed directly underneath (`M` = modified, `A` = staged, `??` = untracked) so you can see all changes across your entire AUTOSAR project from the Main Repo.
- **`^` (Cyan row):** This repository's working tree is clean, but it is on a task branch with **local commits that have not been pushed to GitLab yet** (`1 unpushed commit(s) ready to push`).
- **Blank marker (Green/Gray row):** Working tree is clean with nothing unpushed.
- **`[DETACHED@371a656 (manifest-managed)]`:** The component is in **Detached HEAD** state at commit `371a656` (normal for `.repo` manifest-managed components like `rte`, `ucl-gen`, `mcal-gen` when not actively being edited).

#### Compact Workspace Health Summary (`--health` or typing `h`):
In large 45+ repo workspaces, run `.\git_flow.bat --health` (or `./git_flow.sh --health`, or type **`h`** at the repository selection prompt) for a concise summary instead of scanning 45 rows:
```text
==> Workspace Health
Repositories: 45

Changed:
  osk-arch-design-model (2 file(s)) [CURRENT]
  bl-app (1 file(s))

Change types:
  Modified:
    osk-arch-design-model (1 modified)
    bl-app (1 modified)
  Untracked:
    osk-arch-design-model (1 untracked)

Ahead of remote:
  none

Detached (manifest-managed):
  39 repos

On develop:
  bsw-gen
  swc-gen
```

#### What the health markers mean:
- **`[CURRENT]`** (next to a repo name): That's the repository your terminal is currently inside.
- **`Modified` / `Untracked` / `Deleted`**: Changes are broken down by type so you know exactly what action each repo needs (e.g. untracked files need `git add` first; deleted files may need `git rm`).
- **`^` (Cyan row in dashboard):** Working tree is clean, but it is on a task branch with **local commits that have not been pushed to GitLab yet** (`1 unpushed commit(s) ready to push`).
- **Blank marker (Green/Gray row):** Working tree is clean with nothing unpushed.
- **`[DETACHED@371a656 (manifest-managed)]`:** The component is in **Detached HEAD** state at commit `371a656` (normal for `.repo` manifest-managed components like `rte`, `ucl-gen`, `mcal-gen` when not actively being edited).
- **A number (`1`–`4`):** Selects that repository.
- **Multiple numbers or names (`2 3` or `can,dcm`):** Launches **Multi-Component Branching** — enter your Jira ID, prefix, and branch title **once**, and the script fetches, syncs `develop`, and creates the exact same branch across all selected components in one step!
- **A component folder name (`dcm` or `components/dcm`):** Finds and selects that component directly. (If two nested repos have the same folder name, it shows a numbered pick-list to disambiguate).
- **`s` (or `0`):** Runs **Sync ALL repos** across the entire workspace (see Phase 3).
- **`q`:** Quits without changing anything.

*(Note: You can also run `.\git_flow.bat --status` anytime to print this dashboard and exit immediately.)*

---

### Phase 3: Syncing ALL Repositories (`s` or `--sync`)

When you type `s` at the repository prompt, pick `[5]` in the action menu, or run `.\git_flow.bat --sync`:

1. **Fetches `.repo` first (if present):**
   - Checks if `<Main_Repo>/.repo` exists and is a Git repository (and checks `.repo/manifests`). If found, runs:
     ```bash
     git -C .repo fetch --all --prune
     ```
2. **Loops through the Main Repo and every nested component repo:**
   In each repository, it runs `git fetch --all --prune` and handles 4 cases safely:

   | Case in Component Repo | What `--sync` Does |
   |---|---|
   | **Case A: `develop` is NOT listed in `git branch` (Detached HEAD)** | Locates `origin/develop` on the remote (even if the repo was cloned with a single-branch refspec, it explicitly fetches `+refs/heads/develop:refs/remotes/origin/develop`), then runs `git checkout -b develop --track origin/develop`. Local `develop` now exists and is up to date! |
   | **Case B: `develop` exists locally and repo is clean** | Switches to `develop` (`git checkout develop`), sets upstream tracking to `origin/develop`, and pulls latest changes (`git pull --ff-only origin develop`). |
   | **Case C: Component has uncommitted file changes** | **Never overwrites your work.** Runs `git fetch --all` in the background, leaves your files and current branch untouched, and logs: `Has uncommitted tracked changes - kept current branch untouched.` |
   | **Case D: Component is on an active task branch (e.g. `PROJ-123-...`)** | **Never switches you off your active task branch.** Fetches latest remote refs in the background and keeps your task branch checked out. |

3. **Prints a final summary:**
   `[OK] Synced to 'develop': 12 | Kept as-is (dirty/feature branch): 2 | Failed: 0`

---

### Phase 4: Pre-Flight Health Checks on a Component

When you select a specific component (e.g., `dcm`), the script automatically enters that component folder and runs **Pre-Flight Checks** before showing the action menu:

1. **Broken Git State Detection:**
   - Checks `.git/` for an unfinished **rebase** (`rebase-merge` / `rebase-apply`), **merge** (`MERGE_HEAD`), **cherry-pick** (`CHERRY_PICK_HEAD`), **revert** (`REVERT_HEAD`), or unresolved merge conflicts (`git diff --diff-filter=U`).
   - If found, it stops immediately and prints the exact `--continue` or `--abort` command so you don't corrupt your history.
2. **Automatic Remote Name Detection:**
   - Defaults to `origin`.
   - If `origin` is not configured in that component (for example, `.repo` manifests sometimes name the remote `gitlab`, `upstream`, or `autosar`), the script automatically inspects `git remote` and selects the remote that carries `develop`.
3. **SSH Hang Protection:**
   - If you don't have a custom `GIT_SSH_COMMAND`, it sets `ssh -o ConnectTimeout=20` so an unplugged VPN fails with a clear message after 20 seconds instead of freezing your terminal indefinitely.
4. **Automatic `.repo` + Component `git fetch --all --prune`:**
   - Fetches `.repo` (if present in the workspace root) and then runs `git fetch --all --prune` in the selected component.
   - **If network/auth fails:** Clearly distinguishes between **VPN/DNS/Proxy unreachable** (exit code `5`, advising you to check VPN or use `--no-fetch`) vs. **Authentication/Permission failure** (SSH key not loaded or GitLab PAT expired).
5. **AUTOSAR & Rhapsody Grouped File Summary:**
   - Instead of a raw flat `git status` list, displays a clean design-review summary grouped into:
     - **Rhapsody Changes** (`.rpwx`, `.rpy`, `.sbsx`, `.sbs`, `.cls`, `.clsx`, `.cmp`, `.omdx`, `.mscx`, etc.)
     - **AUTOSAR / ARXML Changes** (`.arxml`, `.dbc`, `.ldf`, `.a2l`, `.cdd`, `.odx`, `.dpa`, etc.)
     - **Deleted Artifacts** (any deleted model/config/source file, highlighted in red)
     - **Source / Other Changes** (`.c`, `.h`, scripts, docs, etc.)

---

### Phase 5: Action 1 — Starting a New Branch

When you choose **`[1] Start New Branch`** from the menu (or run `.\git_flow.bat -c dcm --branch`):

#### Step 5.1: Jira ID, Prefix Type & Mandatory Branch Title
1. **Jira Task ID (Auto-Detected from Branch or Changed Files):**
   - Automatically checks for a Jira ID (like `OSKDC33837-14809`) in priority order:
     1. Your **current branch name** (e.g. `feature/OSKDC33837-14809-ucl-10-02`)
     2. The **last commit message** (e.g. `OSKDC33837-14809: fix can parser`)
     3. Your **interactive prompt** (press Enter to accept the detected default)
   - *(File content scanning was intentionally removed — Jira IDs found in documentation or multiple files could pick the wrong ticket.)*
   - Pre-fills `[OSKDC33837-14809]` at the prompt so you just press **Enter** — or pass `--jira-from-branch` on the CLI to extract it automatically without prompting!
   - Automatically converts lowercase (`oskdc33837-14809` -> `OSKDC33837-14809`) and validates against `<PROJECT_KEY>-<NUMBER>`.
2. **Branch Prefix / Type:**
   ```text
   Select branch prefix / type:
     [1] none     (direct Jira ID + title: PROJ-123-your-title)
     [2] feature  (feature/PROJ-123-your-title)
     [3] bugfix   (bugfix/PROJ-123-your-title)
     [4] hotfix   (hotfix/PROJ-123-your-title)
   Enter number [1]:
   ```
   - Press **Enter** (or `1`) for direct Jira ID + title (`PROJ-123-fix-can-parser`).
   - Or pick `2`, `3`, `4` for prefixed branches (`feature/PROJ-123-fix-can-parser`, etc.).
3. **Branch Title / Short Description (Required):**
   - Prompts: `Branch title / short description (required, e.g. update-can-parser):`
   - **Cannot be empty:** Every branch must have a descriptive title after the Jira ID.
   - Automatically sanitizes spaces and punctuation into clean lowercase hyphens (max 50 characters):
     `"Fix CAN frame parser (DLC=0)!"` -> `fix-can-frame-parser-dlc-0`
   - Final branch name: **`PROJ-123-fix-can-frame-parser-dlc-0`** (or `bugfix/PROJ-123-fix-can-frame-parser-dlc-0`).

#### Step 5.2: Existing Branch Recovery
- **Case: Branch already exists locally:**
  - Warns you and asks: `Switch to existing local branch 'PROJ-123-...' instead? [Y/n]`
- **Case: Branch already exists on GitLab (`origin`):**
  - Warns you and asks: `Check out and track existing remote branch 'origin/PROJ-123-...'? [Y/n]`

#### Step 5.3: Protecting Uncommitted Changes & Detached HEAD Commits
- **Case: You made commits while in Detached HEAD (`Protect-DetachedHead`):**
  - If your current HEAD commit is not reachable from any branch or tag, switching branches would orphan those commits.
  - The script offers to save them on a safety branch first:
    `Create safety branch 'rescue/detached-<sha>' to keep them? [Y/n]`
- **Case: You have uncommitted modified files (e.g. Rhapsody `.rpwx` / `.sbsx` edits made before branching):**
  - By default, the script **carries** your uncommitted changes onto the new branch (just like Git itself):
    - Runs `git checkout -b <branch-name>` directly so your open Rhapsody / model files are **carried onto the new branch without being stashed, reverted, or touched on disk**.
    - If your current base is behind `origin/develop`, it reminds you to run `[7] Update branch with latest develop` after committing.
  - If the checkout fails because an untracked file conflicts with the new branch, it asks:
    ```text
    How would you like to proceed?
      [1] Stash changes and create clean branch
      [2] Skip this repository
      [3] Cancel all
    ```
  - **`--stash`** (auto-stash mode): If you pass `--stash`, it stashes tracked changes before creating a clean branch off latest `develop`, then prints a reminder on how to restore with `git stash pop`.
  - **Multi-component branching:** Before touching any repo, the script scans all selected repos and presents Carry/Stash/Skip decisions **upfront** for repos with uncommitted changes — so you're not interrupted mid-loop halfway through.

#### Step 5.4: Finding, Checking Out & Pulling `develop`, Then Creating Your Branch
1. Verifies `origin/develop` exists on the remote (explicitly fetching `+refs/heads/develop:refs/remotes/origin/develop` if missing from local remote-tracking refs).
   - If a component uses `main` or `master` instead of `develop`, it detects the remote's default branch and asks: `Use 'main' as the base branch for this component? [Y/n]`.
2. **If `develop` was NOT in `git branch` yet:**
   ```bash
   git checkout -b develop --track origin/develop
   ```
3. **If `develop` already existed in `git branch`:**
   ```bash
   git checkout develop
   git pull --ff-only origin develop
   ```
4. **Creates your new branch off the freshly updated `develop`:**
   ```bash
   git checkout -b PROJ-123-fix-can-parser
   ```
   *(Fallback safety: If an untracked file on disk or old local commit on `develop` prevents checking out/fast-forwarding local `develop`, it logs a warning and cuts your new branch directly from `origin/develop` so you are never blocked.)*

---

### Phase 6: Action 2 — Committing Changes

When you finish editing code and choose **`[2] Commit changes (+ Push & Raise GitLab MR)`**:

#### Step 6.1: Protected Branch & Detached HEAD Auto-Rescue
What if you forgot to create a branch first, and edited files (or even made commits!) directly on **`develop`**, **`main`**, or in **`Detached HEAD`**?
- The script **blocks** committing or pushing directly to `develop` / `main` / `release/*`.
- Instead of making you manually untangle Git, it asks:
  ```text
  [!!] 'develop' is a protected branch - direct commits/pushes are blocked.
  Move your current work (uncommitted changes + 0 local commit(s)) onto a new properly named branch? [Y/n]:
  ```
- When you press **Enter (`Y`)**, it asks for your Jira ID, prefix type, and branch title, creates the new branch, and **automatically brings all your modified files and local commits onto the new branch!**

#### Step 6.2: Branch Name & Jira Ticket Validation
1. **Branch Naming Check:** Verifies your current branch matches either `<JIRA-ID>-<title>` or `<feature|bugfix|hotfix>/<JIRA-ID>-<title>`. If not, warns you and shows the `git branch -m` rename command.
2. **Automatic Jira ID Extraction:**
   - Automatically extracts `PROJ-123` from your branch name `PROJ-123-fix-can-parser` and confirms:
     `Jira Task ID [PROJ-123]:` (just press Enter).
   - If someone passed `--jira PROJ-999` while on a `PROJ-123` branch, it warns and blocks to prevent linking a commit to the wrong Jira ticket.

#### Step 6.3: Smart Commit Message Formatting
- Prompts: `Commit description (WI: PROJ-123 will be added automatically):`
- Whether a developer types just the description OR includes the Jira ID themselves, the script normalizes it cleanly into **`WI: PROJ-123: <description>`** without ever duplicating the Jira ID:
  - `handle empty frame` -> **`WI: PROJ-123: handle empty frame`**
  - `WI: PROJ-123 handle empty frame` -> **`WI: PROJ-123: handle empty frame`**
  - `WI: PROJ-123: handle empty frame` -> **`WI: PROJ-123: handle empty frame`**
  - `[PROJ-123] handle empty frame` -> **`WI: PROJ-123: handle empty frame`**
  - `PROJ-123 - handle empty frame` -> **`WI: PROJ-123: handle empty frame`**
- All commits run with **`git commit --no-verify`** to skip slow pre-commit hooks (e.g. Klocwork / devNext code analysis) that can block commits on corporate laptops.
- **Blocks empty descriptions:** If someone only types `PROJ-123` with no description, it rejects it (`Commit message cannot be just the Jira ID - please add a description of what changed`) and asks again.

#### Step 6.4: Staging Files (All Files, Rhapsody Model Files Only, OR Interactive File Picker)
- **Case A (You already staged specific files with `git add` before running the script):**
  - Shows `git diff --cached --stat` and commits **only** your staged changes, leaving unstaged files alone.
- **Case B (Nothing is staged yet):**
  - Displays the grouped **Rhapsody / AUTOSAR / Deleted / Source** change summary and asks:
    ```text
    How would you like to stage files for this commit?
      [1] Commit ALL changes (git add -A)
      [2] Commit Rhapsody model files only (2 file(s): *.rpwx, *.sbsx, *.rpy - skips .bak/.tmp/generated)
      [3] Pick specific files from a numbered list
      [q] Cancel
    Enter choice [1]:
    ```
  - **Option `[1]` (`--all`):** Stages everything (`git add -A`).
  - **Option `[2]` (`--model-only`):** Stages **only Rhapsody model files** (`*.rpwx`, `*.sbsx`, `*.rpy` — including deletions) and automatically skips `.bak`, `.tmp`, logs, and generated build artifacts!
  - **Option `[3]` (Interactive Selective File Picker):** Shows a numbered list of every modified/untracked file so you can type `1 2` to commit only specific files.

#### Step 6.5: Secret Scanner & Safe Commit
- Scans candidate files for accidental secrets/keys (`.env`, `*.pem`, `*.key`, `*.p12`, `*.pfx`, `*.jks`, `*.keystore`, `id_rsa`, `id_ed25519`). Warns and blocks if found.
- Commits the staged changes using a UTF-8 temporary file (`git commit -F`) on Windows so special characters or quotes in commit messages never break.

---

### Phase 7: Action 3 — Pushing & Raising the GitLab MR

Right after committing (or when you pick **`[3] Push existing commits`**):

1. **Auto-Fix Manual Commits Missing the Jira ID:**
   - If you committed manually outside the script (e.g., `git commit -m "fix can timing"`) and forgot `PROJ-123:`, the script detects it before pushing and asks:
     `Your latest commit message ("fix can timing") does not start with Jira ID 'PROJ-123:'. Automatically prefix 'PROJ-123: ' to your latest commit before pushing? [Y/n]`
   - Press **Enter (`Y`)**, and it runs `git commit --amend -m "PROJ-123: fix can timing"` automatically!
2. **Diverged Remote Branch Check:**
   - If your branch already exists on GitLab and has commits you don't have locally, it **never force-pushes**. It offers to run `git pull --rebase origin <your-branch>` for you.
3. **In-Memory Merge Conflict Prediction Against `origin/develop`:**
   - Checks if `origin/develop` has received new commits from other teammates since you branched.
   - If `origin/develop` is ahead, it runs `git merge-tree --write-tree HEAD origin/develop` in memory (without touching your working files):
     - **If conflicts exist:** Warns `WARNING: The MR will have MERGE CONFLICTS with develop!` and asks `Push anyway even though it has merge conflicts with 'develop'? [y/N]`. If VS Code is installed, offers to open the conflicting files directly for resolution.
     - **If no conflicts:** Confirms `No conflicts detected with origin/develop` and offers to **automatically update your branch before pushing** (using `git rebase origin/develop` if never pushed yet, or a safe `git merge --no-edit origin/develop` if already pushed — never requiring a force-push!).
4. **Choose How to Raise the MR (GitLab GUI in Microsoft Edge vs. Auto-Create from CLI):**
   - Right before pushing, the script asks:
     ```text
     How would you like to raise the Merge Request on GitLab?
       [1] GitLab GUI (open MR page in Microsoft Edge so you can review/add notes & click Create)
       [2] Auto-create from CLI (create MR automatically during push with Assignee/Reviewer CDS ID)
       [3] Push only (skip raising MR for now)
     ```
   - For options `[1]` and `[2]`, it asks for your optional **GitLab Assignee CDS ID** (e.g. `jfernan1`) and **Reviewer CDS ID(s)** (e.g. `rkumar2` or `rkumar2 asmith3`) — both are remembered across components!
   - **Option `[1]` — GitLab GUI (Opens in Microsoft Edge):**
     - Runs `git push --set-upstream origin <your-branch>`.
     - Pre-fills the `/merge_requests/new` link with target branch (`develop`), title, and `force_remove_source_branch=1`.
     - Copies the MR Description (with `/assign @<cdsid>` and `/assign_reviewer @<cdsid>` at the bottom) to your clipboard.
     - **Automatically opens the GitLab MR link in Microsoft Edge** (falling back to your default browser if Edge is not installed). Just press `Ctrl+V` in the Description box if you want the template/CDS IDs, add any extra notes, and click **Create merge request**!
   - **Option `[2]` — Auto-Create from CLI (During Push):**
     - Uses **GitLab's built-in push options** directly inside `git push` (no extra tools like `glab` required!), passing title, description, Assignee CDS ID, Reviewer Quick Action, target branch (`develop`), and delete-after-merge (`-o merge_request.remove_source_branch`), then asks if you want to view the created MR in Microsoft Edge.
   - **Option `[3]` — Push Only:**
     - Simply pushes with `git push --set-upstream` without prompting for Assignee/Reviewer or opening a browser.
     - GitLab creates the Merge Request on the server immediately during push. (If `glab` or `gh` CLI is installed, it can also use that; if a local test remote doesn't support push options, it automatically retries a normal `git push --set-upstream`).
5. **MR Hand-Off (Clipboard + Browser Launch):**
   - Generates a complete **MR Title** and **MR Description** (Summary section, Jira ticket link, `branch -> develop`, commit list with short SHAs, changed files diffstat, test section, and review checklist).
   - Saves it to `.git/MR_DESCRIPTION.md`.
   - **Automatically copies the MR Description to your clipboard.**
   - Prints the GitLab MR URL returned by the server and asks:
     `Open the GitLab MR link in your browser now? [Y/n]:`
   - Press **Enter (`Y`)**, and your default browser opens directly to the GitLab MR page where you can press `Ctrl+V`.

---

### Phase 8: Additional Safe Menu Actions (`[4]`, `[6]`, `[7]`, `[8]`)

- **`[4] Show MR title/description for this branch` (`--mr-text`):** Generates the MR Title and Markdown Description for your current branch, saves it to `.git/MR_DESCRIPTION.md`, and copies it to your clipboard without committing or pushing.
- **`[6] Undo last unpushed commit` (`--undo-commit`):** Safely undoes your last commit (`git reset --soft HEAD~1`) while **keeping all your code changes intact and staged**. Blocked on protected branches and blocked if the commit was already pushed to GitLab.
- **`[7] Update current branch with latest develop` (`--update`):** Checks for merge conflicts in memory first. If zero conflicts exist, automatically updates your branch with `origin/develop` (via `git rebase` if unpushed, or safe `git merge --no-edit` if already pushed) and auto-aborts safely if anything unexpected occurs.
- **`[8] Discard unwanted file changes` (`--discard`):** Displays a numbered list of modified and untracked files (ideal for cleaning up accidental DaVinci / EB Tresos `.arxml` edits). Before discarding your selected files, it **automatically saves a safety backup in `git stash`** (`git stash push --include-untracked -m "git_flow backup before discard ..." -- <files>`) so you can always restore them with `git stash pop` if you change your mind!

---

### Phase 9: Multi-Component Loop

In AUTOSAR, a single Jira ticket (`PROJ-123`) often requires changes in 2 or 3 components (`can`, `dcm`, `rte`).
At the end of an interactive action, the script returns to the Main Repo root and asks:
```text
Work on another component / perform another action in this workspace? [y/N]:
```
- If you type **`y`**, it displays the refreshed **Workspace Overview Dashboard**, lets you pick the next component, and **remembers your Jira ID (`[PROJ-123]`)** as the default for the next branch or commit!

---

### Phase 10: Menu Failure Resilience (Never Kicked Out Mid-Task)

If a command fails while you are working inside the interactive menu (for example a push is rejected, a rebase hits conflicts, or a branch already exists), the script **does not exit**. Instead it:

1. **Prints the failure reason**, e.g.:
   ```text
   [ERR] Branch 'feature/PROJ-123-fix' already exists locally.
   [!!] Action failed (exit 4: repository state blocked the action). Returning to the menu - your work was not lost.
        -> The error details are printed above. Fix the cause, then retry from the menu.
   ```
2. **Returns you to the same repository's action menu** (without re-running the slow `fetch --all` preflight).
3. Keeps looping until **you** choose `[q] Quit` (or press Ctrl+C).

Additional guarantees:
- An **invalid menu choice** just re-prompts instead of exiting.
- Each action runs **isolated** (in a subshell), so a failure cannot corrupt the rest of your session, and any `git stash` created before the failure is still reported to you at exit.
- Exit codes are unchanged for scripted/CLI usage: outside the menu, a failure still exits with its documented code (see Section 8).

---

## 5. Fast One-Line CLI Commands (Non-Menu Usage)

For developers who prefer single-line commands instead of the interactive menu, run these from the **Main Project Root**:

```powershell
# 1. See all branches, modified files (*), and unpushed commits (^) across all components
.\git_flow.bat --status

# 2. Sync ALL repos (.repo + Main Repo + all components: fetch --all, checkout develop, pull)
.\git_flow.bat --sync

# 3a. Create a direct Jira ID + title branch in 'dcm' (fetches, syncs develop, creates branch)
.\git_flow.bat -c dcm --branch -j PROJ-123 -d "fix can parser"
#     -> Creates branch: PROJ-123-fix-can-parser

# 3b. Or create a prefixed branch (feature / bugfix / hotfix)
.\git_flow.bat -c dcm --branch -j PROJ-123 -t bugfix -d "fix can parser"
#     -> Creates branch: bugfix/PROJ-123-fix-can-parser

# 4. Stage all changes, commit as "PROJ-123: handle empty frame", push (--set-upstream), and auto-create GitLab MR
.\git_flow.bat -c dcm --commit "handle empty frame" --all --push --mr

# 5. Preview any command safely without changing anything (--dry-run)
.\git_flow.bat -c dcm --commit "handle empty frame" --all --push --mr --dry-run
```

*(In Git Bash, replace `.\git_flow.bat` with `./git_flow.sh`.)*

---

## 6. Complete CLI Flags Reference

Both `git_flow.ps1` / `git_flow.bat` and `git_flow.sh` accept identical flags (PowerShell also accepts native `-Component`, `-Jira`, `-DryRun` casing):

| Flag | Shorthand | Description |
|---|---|---|
| `--wizard` | | Complete end-to-end daily workflow in one command: **Branch + Commit + Push + MR** (also `[0]` in menu) |
| `--health` | | Compact workspace health summary for large multi-repo workspaces (Changed, Ahead, Detached, On `develop`) |
| `--status` | | Scan Main Repo + all nested components and show branches, changed files (`*`), and unpushed commits (`^`) |
| `--sync` | | Run `git fetch --all --prune`, checkout `develop`, and `git pull --ff-only` across all workspace repos (or single repo if `-c` is given) |
| `--branch` | | Fetch, sync `develop`, and create a new Jira branch (implied if `-j` / `-d` / `-t` are passed without `--commit`/`--push`) |
| `--commit "<msg>"` | `-m "<msg>"` | Commit staged (or `--all`) changes with automatic `WI: <JIRA-ID>: <msg>` prefix (`--no-verify` applied automatically) |
| `--push` | `-p` | Push current branch with `git push --set-upstream` and generate/copy MR title & description |
| `--mr` | | Push and auto-create the Merge Request on GitLab (via GitLab push options or `glab`/`gh`) |
| `--draft` | | When used with `--mr`, creates the Merge Request as a **Draft** MR |
| `--mr-text` | | Only print & copy the MR Title and Description to clipboard (no commit or push) |
| `--undo-commit` | `--undo` | Safely undo the last **unpushed** commit (`git reset --soft HEAD~1`), keeping all file edits intact |
| `--update` | | Update current work branch with latest `origin/develop` (conflict-checked; rebase if unpushed, merge if pushed) |
| `--discard` | | Safely discard unwanted modified/untracked files (automatically saves a `git stash` backup first) |
| `--component <name>` | `-c <name>` | Target component repo name (e.g. `dcm`), relative path (`components/dcm`), or comma-separated list for multi-component branching (`can,dcm`) |
| `--jira <ID>` | `-j <ID>` | Jira Task ID (e.g. `OSKDC33837-14809`) |
| `--jira-from-branch` | | Automatically extract the Jira ID from the current branch name (or last commit) |
| `--jira-status <ID>` | | Show branches, unique commits, modified files & MR status for a Jira ID across all matching branches |
| `--repo-status <name>` | | Detailed status for a single repository (branch, changes by type, remote, develop sync ahead/behind) — faster than `--status` |
| `--install-hook` | | Install a pre-commit git hook that validates `WI:` commit format and scans for secrets |
| `--cleanup-stale-branches` | | List and delete branches whose MR/PR is already merged |
| `--squash` | | Squash all local commits into one before pushing |
| `--conventional-type <t>` | | Conventional commit prefix: `feat|fix|docs|refactor|test|chore|style|perf|ci|build|revert` (prepended to `WI:` prefix) |
| `--worktree <name>` | | Create a linked git worktree for the new branch |
| `--jira-api-token <token>` | | Jira API token for transitioning ticket status to "In Progress" |
| `--gitlab-token <token>` | | GitLab API token for pipeline status checks before MR creation |
| `--webhook-url <url>` | | Webhook URL (Teams/Slack) for push/MR notifications |
| `--commit-template <file>` | | Load commit message from a template file |
| `--mr-template <file>` | | Load MR description from a template file |
| `--prune-remote` | | Prune stale remote-tracking branches before push |
| `--validate-config` | | Validate .git_flowrc and environment variables at startup |
| `--completion` | | Print bash/zsh shell completion script |
| `--install-push-hook` | | Install a pre-push git hook that runs pre-push safety checks |
| `--type <type>` | `-t <type>` | Branch prefix type: `none` (default: `PROJ-123-title`), `feature`, `bugfix`, or `hotfix` |
| `--desc "<title>"` | `-d "<title>"` | Required branch title / short description |
| `--base <branch>` | `-b <branch>` | Target base branch (default: `develop`) |
| `--remote <name>` | `-r <name>` | Remote name (default: `origin`, or auto-detected if `origin` doesn't exist) |
| `--assignee <cdsid>` | `-a <cdsid>` | GitLab Assignee CDS ID (e.g. `jfernan1`) |
| `--reviewer <cdsid>` | | GitLab Reviewer CDS ID(s) (e.g. `rkumar2` or `"rkumar2,asmith3"`) |
| `--all` | | Automatically stage all modified and untracked files (`git add -A`) when committing |
| `--model-only` | | Stage only Rhapsody model files (`*.rpwx`, `*.sbsx`, `*.rpy`), skipping `.bak`/`.tmp`/generated files |
| `--carry` | | Carry uncommitted changes directly onto the new branch without stashing (ideal for Rhapsody `.rpwx`/`.sbsx` edits) |
| `--stash` | | Automatically stash uncommitted tracked changes before creating a new branch |
| `--dry-run` | `-n` | Simulate and print every mutating Git command without executing it |
| `--yes` | `-y` | Non-interactive mode: never prompt, use safe defaults, fail fast if required input is missing |
| `--no-fetch` | | Offline mode: skip `git fetch --all` |
| `--force` | | Bypass branch-name convention, Jira-ID mismatch, or secret-file warnings (**never** bypasses protected-branch blocking) |
| `--no-color` | | Disable terminal colors |
| `--help` / `--version` | `-h` | Print help or version (`2.2.0`) |

---

### 6.5. Config File (`.git_flowrc`)

For team-shared defaults, create a `.git_flowrc` file in your **Main Repo root** (or in your home directory `~/.git_flowrc` for personal defaults). The repo-level file takes precedence over the home-level file.

**Format:** `KEY=VALUE` (shell-compatible), comments start with `#`.

```text
# .git_flowrc example
GIT_FLOW_BASE=develop
GIT_FLOW_REMOTE=origin
GIT_FLOW_ASSIGNEE=jfernan1
GIT_FLOW_REVIEWER=rkumar2,asmith3
GIT_FLOW_JIRA_URL=https://jira.company.com
GIT_FLOW_JIRA_PATTERN=[A-Z][A-Z0-9_]*-[0-9]+
GIT_FLOW_PROTECTED=release/*
GIT_FLOW_MAX_DEPTH=10
GIT_FLOW_EXCLUDES=.repo node_modules build
GIT_FLOW_JIRA_API_TOKEN=your-jira-api-token
GIT_FLOW_GITLAB_TOKEN=your-gitlab-api-token
GIT_FLOW_WEBHOOK_URL=https://outlook.office.com/webhook/...
GIT_FLOW_WORKTREE_DIR=$HOME/worktrees
```

**Config precedence (lowest to highest):**
1. Hardcoded defaults in the script
2. `.git_flowrc` values (repo-level overrides home-level)
3. Environment variables (always win)

This lets your team commit shared defaults to version control while individual developers can still override via environment variables.

---

## 7. Environment Variables (Team Customization)

You can set these optional environment variables in your Windows profile or `~/.bashrc` to customize defaults for your project:

| Variable | Default | Purpose |
|---|---|---|
| `GIT_FLOW_BASE` | `develop` | Default base/target branch for branching, syncing, and MRs |
| `GIT_FLOW_REMOTE` | `origin` | Default Git remote name |
| `GIT_FLOW_ASSIGNEE` | *(empty)* | Default GitLab Assignee CDS ID (e.g. your own CDS ID `jfernan1`) |
| `GIT_FLOW_REVIEWER` | *(empty)* | Default GitLab Reviewer CDS ID(s) |
| `GIT_FLOW_JIRA_URL` | *(empty)* | Base Jira URL (e.g. `https://jira.company.com`) — turns the Jira ID in MR descriptions into a clickable link |
| `GIT_FLOW_JIRA_PATTERN` | `[A-Z][A-Z0-9_]*-[0-9]+` | Regex pattern used to validate and extract Jira ticket IDs |
| `GIT_FLOW_PROTECTED` | *(empty)* | Space-separated extra branch globs to protect from direct commits/pushes (in addition to `main`, `master`, `develop`, `release/*`) |
| `GIT_FLOW_EXCLUDES` | *(empty)* | Space-separated extra directory names to skip when scanning for component repos |
| `GIT_FLOW_MAX_DEPTH` | `10` | Maximum folder depth when scanning the workspace for nested component repos |
| `NO_COLOR` | *(empty)* | Set to `1` to disable colored output |

---

## 8. Exit Codes Reference

| Exit Code | Meaning |
|---|---|
| `0` | Success |
| `1` | Unexpected internal error |
| `2` | Invalid command-line usage or missing required input (such as missing Jira ID or branch title) |
| `3` | Component repository or base branch (`origin/develop`) not found, or ambiguous component name in non-interactive mode |
| `4` | Repository state blocked the action (unfinished rebase/merge, unresolved conflicts, dirty tree not stashed, secret file detected, or merge conflicts with `develop`) |
| `5` | Network, VPN, SSH key, or GitLab PAT authentication failure |
| `6` | Protected branch (`develop`, `main`, `master`, `release/*`) blocked direct commit or push |
| `7` | A Git command failed (e.g. pre-commit hook failure, non-fast-forward push rejection) |
| `8` | Branch pushed successfully, but automatic CLI MR creation failed (MR title & description are still printed and copied to clipboard) |
| `130` | Cancelled by user (`q` or `Ctrl+C`) |

---

## 8.5. Advanced Features

### Jira Ticket Status Transition

When `GIT_FLOW_JIRA_API_TOKEN` and `GIT_FLOW_JIRA_URL` are set, the script automatically transitions your Jira ticket to "In Progress" (configurable via `GIT_FLOW_JIRA_TARGET_STATUS`) when you create a new branch:

```bash
export GIT_FLOW_JIRA_URL=https://jira.company.com
export GIT_FLOW_JIRA_API_TOKEN=your-api-token
./git_flow.sh --branch -j OSKDC33837-14809 -d "sequence diagrams"
# Jira ticket OSKDC33837-14809 is transitioned to "In Progress"
```

### GitLab Pipeline Status Gate

When `GIT_FLOW_GITLAB_TOKEN` is set, the script checks if the GitLab pipeline for your branch is green before creating an MR. If the pipeline is red/failed, it prompts you to confirm:

```bash
export GIT_FLOW_GITLAB_TOKEN=your-gl-token
./git_flow.sh --push --mr
# Checks pipeline status before creating MR
```

### Git Worktree Support

Create a linked worktree for your new branch so you can work on multiple branches simultaneously without stashing:

```bash
./git_flow.sh --worktree feature/OSKDC33837-14809-ucl-10-02 --branch -j OSKDC33837-14809 -d "sequence diagrams"
# Creates worktree at ~/worktrees/feature/OSKDC33837-14809-ucl-10-02
# Switch with: cd ~/worktrees/feature/OSKDC33837-14809-ucl-10-02
```

Custom worktree directory: `export GIT_FLOW_WORKTREE_DIR=$HOME/my-worktrees`

### Teams/Slack Webhook Notifications

Send a notification to Microsoft Teams or Slack when a push/MR is completed:

```bash
export GIT_FLOW_WEBHOOK_URL=https://outlook.office.com/webhook/...
./git_flow.sh --push --mr
# Sends notification: "feature/OSKDC33837-14809 pushed to origin and MR created"
```

Works with both Microsoft Teams webhooks (`outlook.com`, `webhook.office.com`) and Slack webhooks.

### Auto-Assignee Per Component

Auto-suggest an assignee based on the component you're working in. Set `GIT_FLOW_ASSIGNEE_<COMPONENT_NAME>` (component name in uppercase):

```bash
export GIT_FLOW_ASSIGNEE_DCM=jferna22
export GIT_FLOW_ASSIGNEE_CAN=rkumar2
```

When you create a branch or MR in `dcm`, `jferna22` will be auto-suggested as assignee.

### Failure Webhook Notification

If `WEBHOOK_URL` is set, the script sends a notification when a push fails (in addition to the success notification):

```bash
export GIT_FLOW_WEBHOOK_URL=https://outlook.office.com/webhook/...
./git_flow.sh --push --mr
# Sends failure notification if push is rejected
```

Works with both Microsoft Teams and Slack webhooks.

### Template File Loading

Load commit messages or MR descriptions from template files:

```bash
# Commit message from template
./git_flow.sh --commit-template commit_msg.txt --all --push --mr

# MR description from template
./git_flow.sh --mr-template mr_description.md --push --mr
```

Template files are plain text. For commit templates, the content is used as the commit description (the `WI: <JIRA-ID>:` prefix is added automatically). For MR templates, the content is used as the full MR description.

### Remote Prune

Prune stale remote-tracking branches (branches deleted on remote but still tracked locally):

```bash
./git_flow.sh --prune-remote --push --mr
```
1. Run `git remote prune <remote>` to remove stale remote-tracking refs
2. Detect local branches that tracked deleted remote branches
3. Offer to delete those stale local branches (interactive, can be skipped with `--yes`)

### Configuration Validation (`--validate-config`)

Validate your `.git_flowrc` files and environment variables before using the script:

```bash
./git_flow.sh --validate-config
```

This checks:
- `.git_flowrc` files in repo root and home directory
- All environment variables (GIT_FLOW_BASE, GIT_FLOW_REMOTE, GIT_FLOW_JIRA_URL, etc.)
- Git user.name and user.email configuration
- Configured git remotes
- Availability of optional CLI tools (glab, gh, curl)

### Shell Completion (`--completion`)

Generate a bash/zsh completion script for tab-completing all flags:

```bash
# Source in your shell:
source <(./git_flow.sh --completion)

# Or add to your .bashrc / .zshrc:
echo 'source <(./git_flow.sh --completion)' >> ~/.bashrc
```

### Pre-Push Hook (`--install-push-hook`)

Install a `pre-push` git hook that runs safety checks before every push:

```bash
./git_flow.sh --install-push-hook
```

The hook checks:
- No uncommitted changes
- Not pushing to a protected branch (main, master, develop, release/*)
- All commit messages match the `WI: <JIRA-ID>: <description>` format

Bypass with `git push --no-verify` (not recommended).

### Template Variable Substitution

Template files support variable substitution:

| Variable | Replaced With |
|----------|-------------|
| `{JIRA_ID}` | The Jira ticket ID (e.g. `OSKDC33837-14809`) |
| `{BRANCH}` | Current branch name |
| `{DESC}` | Branch description |
| `{TYPE}` | Conventional commit type (e.g. `fix`, `feat`) |
| `{BASE_BRANCH}` | Target base branch (e.g. `develop`) |
| `{REMOTE}` | Remote name (e.g. `origin`) |

Example commit template (`commit_msg.txt`):
```
{FIX}: {JIRA_ID}: {DESC}

Fixes {JIRA_ID} on branch {BRANCH}.
```

Example MR template (`mr_description.md`):
```
## MR for {JIRA_ID}

Branch: {BRANCH} -> {BASE_BRANCH}
Remote: {REMOTE}

Changes:
- Description here
```

---

## 9. Troubleshooting & Recovery Cheat-Sheet

### A. "The MR will have MERGE CONFLICTS with `develop`"
Your branch and `origin/develop` modified the same lines of code. To fix it cleanly before raising the MR:
```bash
cd components/<your-component>
git fetch --all
git rebase origin/develop
# 1. Open the conflicting files in VS Code and resolve the <<<<<<< markers
# 2. Stage the resolved files:
git add <resolved-files>
# 3. Continue the rebase:
git rebase --continue
# (If you ever want to cancel the rebase and go back to how it was: git rebase --abort)
```
Then push:
- If you had **never pushed** this branch before: run `.\git_flow.bat` and choose `[3] Push`.
- If you had **already pushed** this branch before rebasing: run `git push --force-with-lease origin <your-branch>`.

### B. Committed on `develop` or in `Detached HEAD` by mistake
Just run `.\git_flow.bat`, select the component, and choose **`[2] Commit changes`** (or **`[3] Push`**).
The script will detect you are on `develop` / `Detached HEAD` and ask:
`Move your current work onto a new properly named branch? [Y/n]`
Press **Enter (`Y`)**, enter your Jira ID and title, and it will move your work to the new branch automatically.

### C. Restoring Changes After Auto-Stash
If you answered `y` to `"Stash uncommitted changes so the new branch starts clean?"`, your changes are safely stored in Git's stash list:
```bash
git stash list          # see your stashed changes
git stash pop           # re-apply them to your current working tree
```

### D. Wrong Jira ID in Branch Name or Commit Message
- **To fix the last commit message (not pushed yet):**
  ```bash
  git commit --amend -m "PROJ-456: correct commit description"
  ```
- **To rename your local branch (not pushed yet):**
  ```bash
  git branch -m PROJ-456-correct-branch-title
  ```
- **If already pushed with the wrong branch name:**
  ```bash
  git branch -m PROJ-456-correct-branch-title
  git push --set-upstream origin PROJ-456-correct-branch-title
  git push origin --delete <old-branch-name>
  ```

---

## 10. Safe Rollout & First-Time Verification Checklist (Company Codebase)

Before sharing `git_flow` with your whole team, run this **2-minute zero-risk checklist** on your company's actual AUTOSAR codebase and GitLab server.

### Why It Is Safe to Test on Production Workspaces
- **Standard Git only:** Under the hood it only runs normal `git` commands (`fetch --all`, `checkout`, `pull --ff-only`, `add`, `commit`, `push --set-upstream`, `stash`).
- **Zero destructive commands:** It **never** runs `git push --force`, **never** runs `git reset --hard`, **never** deletes branches, and **never** discards files without saving a `git stash` backup first.
- **Built-in Dry-Run (`--dry-run`):** Preview every exact `git` command it would run without modifying a single file.

### Step 0: Keep `git_flow` Files Out of `git status`
When you copy `git_flow.bat`, `git_flow.ps1`, `git_flow.sh`, and `GIT_FLOW_PLAYBOOK.md` into your company's Main Repo root, add these 4 lines to your Main Repo's local `.git/info/exclude` file (so they never show as untracked files and you don't have to edit the company's `.gitignore`):

```text
git_flow.bat
git_flow.ps1
git_flow.sh
GIT_FLOW_PLAYBOOK.md
```

### Step 1: 2-Minute Zero-Risk Verification Plan
1. **Read-Only Check #1 — Component Discovery (`--status`):**
   ```powershell
   .\git_flow.bat --status
   ```
   *Changes nothing.* Confirm that your Main Repo and all nested AUTOSAR component repos appear in the list with the right branch names, `DETACHED` states, and modified files.

2. **Read-Only Check #2 — Dry-Run Branch Creation (`--dry-run`):**
   ```powershell
   .\git_flow.bat -c <one-component-name> --branch -j PROJ-123 -d "test check" --dry-run
   ```
   *Changes nothing.* Confirm that `git fetch --all` succeeds on your company VPN/GitLab, `.repo` is fetched (if present), and `origin/develop` is found.

3. **One Real Throwaway Test:**
   Run `.\git_flow.bat` normally on one small component, create a throwaway test branch, make a tiny comment edit, push it, and verify:
   - Your company's GitLab server accepts the commit message format (`PROJ-123: description`).
   - Option `[1] GitLab GUI` opens the pre-filled MR link in **Microsoft Edge** cleanly.
   - Option `[2] Auto-create from CLI` creates the MR via push options (or falls back cleanly to normal push + Edge link if your GitLab server has push options disabled).
   *(Delete the throwaway test branch afterward.)*

### 4 Company-Specific Things to Watch For During Your First Test
1. **Exact `.repo` folder name/path:** The script automatically checks `.repo` and `.repo/manifests` at the workspace root. If your company uses a different folder name (e.g. `.repos`), adjust `Invoke-DotRepoFetch` in `git_flow.ps1` and `fetch_dotrepo` in `git_flow.sh`.
2. **Custom GitLab commit-message hook:** If your GitLab server rejects `PROJ-123: description` because it expects a different separator (like `[PROJ-123] description` or `PROJ-123 description`), update the single `$script:FormattedMsg` / `FORMATTED_MSG` line in `Format-CommitMessage` / `format_commit_message`.
3. **GitLab Push Options:** Some self-hosted GitLab instances disable `-o merge_request.create`. If disabled, the script automatically retries a normal `git push --set-upstream` and opens the GitLab GUI link in Microsoft Edge.
4. **Corporate Windows PowerShell Policy:** If IT policies block PowerShell scripts even via `git_flow.bat`, use `./git_flow.sh` in **Git Bash** — it has 100% identical features.

