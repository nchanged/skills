---
description: Launch 5 specialized Go code review agents in parallel, flush the reports directory, and automatically apply fixes using a consolidator agent.
argument-hint: [file-paths | blank for changed files]
---

# Go Multi-Agent Code Review & Auto-Fix Workflow

**Input**: $ARGUMENTS

---

## Phase 1 — Cleanup & Preparation

1. Clean up any stale reports from previous runs and create a fresh `.agent/reports/` directory:
   ```bash
   rm -rf .agent/reports && mkdir -p .agent/reports
   ```
2. Identify target files:
   - If `$ARGUMENTS` is provided, use those Go files/directories.
   - Otherwise, list the modified Go files in the current git workspace:
     ```bash
     git diff --name-only HEAD | grep "\.go$" || true
     ```
   - If no files are returned, default to reviewing all `.go` files in the current repository directory.

---

## Phase 2 — Register Subagents

Define the 5 reviewer agents and the consolidator agent using the `define_subagent` tool with their respective prompts in `.agent/skills/`:

1. **Go Security Reviewer** (`go-security-reviewer.md`)
2. **Go Concurrency Reviewer** (`go-concurrency-reviewer.md`)
3. **Go Idiomatic Reviewer** (`go-idiomatic-reviewer.md`)
4. **Go Clean Code Reviewer** (`go-cleancode-reviewer.md`)
5. **Go Architecture Reviewer** (`go-architecture-reviewer.md`)
6. **Go Consolidator & Fixer** (`go-consolidator-fixer.md`) - **Must have write permissions (`enable_write_tools: true`)**

---

## Phase 3 — Parallel Review Execution

Launch the 5 reviewer agents in parallel using a single call to `invoke_subagent`.

* **Prompt for Reviewers**:
  "Review the following target Go files: [target-files]. Read the full content of these files, run your specialized analysis, and write your report to `.agent/reports/[your-agent-name].md`."

Wait for all 5 reviewers to finish and write their reports.

---

## Phase 4 — Consolidation & Auto-Fixing

Once all 5 reviewer agents have finished, invoke the `go-consolidator-fixer` agent.

* **Prompt for Consolidator**:
  "Read the reports under `.agent/reports/` (security, concurrency, idiomatic, cleancode, and architecture reports). Deduplicate findings, prioritize them by severity, apply the fixes directly to the Go source files, verify compilation, and write the final summary report to `.agent/reports/consolidation-summary.md`."

---

## Phase 5 — Present Report

1. Present the consolidation summary located in `.agent/reports/consolidation-summary.md` to the user.
2. Show the `git diff` of applied fixes:
   ```bash
   git diff
   ```
