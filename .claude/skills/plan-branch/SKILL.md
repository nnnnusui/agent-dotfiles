---
name: plan-branch
description: Carry out an implementation plan (docs/plan) on a new branch in one run, committing step by step, then open its issue and pull request. Only when the user invokes it explicitly.
argument-hint: <docs/plan/... file>
disable-model-invocation: true
---

# Plan Branch

Carry out the plan given as the argument on a new branch, from its first step to its last in one run, committing at
each step, then publish it as a GitHub issue and pull request for the user to review and merge. This overrides the
usual rule of staging and leaving commits to the user, on that branch only.

## Start

1. Read the plan and find its **critical steps**: steps whose outcome decides whether the rest is worth doing, such as
   a prototype or a measurement that only the user can make in the running product.
2. Create a branch from the current `HEAD`, named `<plan_name>` (snake_case, as in the plan's file name). Commit the plan first
   if it is not committed yet.
3. Add a `## Test Cases` section and a `## Pending Checks` section to the plan if they are missing.

## Critical Steps

Do critical steps before anything that depends on them. Prepare what the user needs (a prototype, a build deployed to
the test environment, a debug command), then stop and warn the user: what to check, how to check it, and what decides
whether to continue. Resume only after the user answers, following their decision.

## Steps

For each step:

1. Implement it.
2. Verify it: run `{{project.lint_command}}` and check its exit code (never trust a silent run), and run the specs related to
   the change.
3. Run the test cases that apply (see below), and record their results.
4. Tick the step in the plan.
5. Commit the step's changes (one commit per step; split a large step into meaningful commits).
6. Check the commit message against the commit message rules of the Git instructions (`git log -1 --format=%B`): the
   emoji prefix from `.gitmessage` or none, the empty second line, the exact `Created with AI (...) in ...` third line,
   details as bullets of intent only, English only. Amend it if anything is off.

Never commit outside the branch, never push before **Publish**, and leave unrelated changes in the working tree
uncommitted.

## Checks Needing the User

When a non-critical step raises a point only the user can check (how something looks in the product, a design choice), write
it to `## Pending Checks` with what to check and why, and go on with the next step that does not depend on it.

## Test Cases

You may check the change in the test environment yourself, as `{{project.test_environment_doc}}` describes: deploy it, start or
restart it, run its commands, and read its logs for errors. Write each check as a test case in `## Test Cases` before
running it, so the user can follow and repeat it:

| ID | Procedure | Expected | Result |
| --- | --- | --- | --- |
| T1 | Deploy the build, then read the server log | The server starts without errors | Pass (step 3) |

A case that needs what you cannot operate, such as a client or a device, goes to `## Pending Checks` instead.

## Finish

1. Rename the plan to `<timestamp>_done_<plan_name>.md` only when every step is done and no check is pending; commit
   the rename. Otherwise report the commits, the test case results and the pending checks, and stop before Publish.
2. Publish (below).
3. Report the commits of the branch, the test case results, and the URLs of the issue and the pull request.

## Publish

The issue gives the plan's overview and links to it; the pull request gathers its commits for review. Use `gh`.

1. **Issue**: `gh issue create` with a title that states the change as a sentence, and this body, the plan linked at
   the branch's last commit (`git rev-parse HEAD`) so the link outlives later moves:

   ```markdown
   ## Overview

   <the purpose and the gist of the change, in a few sentences>

   ## Plans

   The details are in the plans, in the order they were carried out.

   | Plan | What |
   | ---- | ---- |
   | [<the plan's H1>](https://github.com/<owner>/<repo>/blob/<sha>/docs/plan/<done plan file>) | <what it covers> |
   ```

2. **Branch**: rename it to `#<issue_id>-<plan_name>` (`git branch -m`; quote it in the shell, as `#` starts a comment).
3. **Push**: `git push -u origin "#<issue_id>-<plan_name>"`.
4. **Pull request**: `gh pr create --base main` with the title `#<issue_id> <plan_name>` and the body `close #<issue_id>`
   only.

Never merge the pull request: the user reviews and merges it.
