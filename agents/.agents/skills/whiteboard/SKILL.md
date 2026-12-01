---
name: whiteboard
description: Whiteboard defense of a branch or PR stack. Five questions on the changed code, then a grade on code, logic, and architecture.
disable-model-invocation: true
argument-hint: "Branch, PR number(s) or URL(s) for a stack, or nothing for the current branch"
---

# Whiteboard

Run a **whiteboard defense**: "I should be able to pull you aside at any moment and ask you to explain any customer-facing system you've shipped" (Mitchell Hashimoto). The user shipped, or is about to ship, the changes in scope. Your job is to pull them aside, ask five questions, and grade whether they can defend the code without help.

The session is read-only. Inspect the repository and GitHub; change nothing.

## 1. Resolve the scope

Resolve the argument to one or more diffs:

- **Nothing**: the current branch against its base (the PR base if `gh pr view` finds one, else the default branch's merge base).
- **Branch**: that branch against its base, resolved the same way.
- **One PR**: its diff against its own base (`gh pr view <n> --json baseRefName,headRefName,title,body` and `gh pr diff <n>`).
- **Several PRs**: a stack. Order them bottom-up by base. Take each PR's diff against its own base, so each layer is its own change.

Ask the user only when nothing resolves. Done when you can name every commit range in scope.

## 2. Build the answer key

Read each diff, then read beyond it until you know the true answer to anything you could ask: the callers of changed code, the data that flows in and out, the tests, and the code the change replaced. Use the PR description as a claim to check, not as truth.

Write a private **answer key**, kept out of the chat. For each question, write the answer at **whiteboard level**: the one to three points a senior engineer would sketch with boxes and arrows, such as the components, the rule that holds, and the reason. Function names, call order, and line-level detail are below whiteboard level. Keep `path:line` evidence beside each point to back your key and your corrections; the user does not need to reproduce it. Done when every key point rests on code you read.

## 3. Ask five questions

First tell the user the rules in two lines: answer from memory, without opening the code; "I don't know" is a valid answer.

Ask exactly five questions, one at a time. Give each question one dimension:

| # | Dimension | Target |
|---|---|---|
| 1 | Architecture | The whole change at the whiteboard: the problem, and the shape of the solution across components. |
| 2 | Logic | The main path: the steps that matter, from trigger to result. |
| 3 | Code | One mechanism that carries the change: how it works and why it is built that way. |
| 4 | Logic | A failure or edge case: what happens when an input is invalid, a dependency fails, or two things race. |
| 5 | Architecture | A decision: why this design over a plausible alternative, or what other part of the system now depends on it. |

Pick the question in each slot that an owner must answer when a production incident or a reviewer reaches that code. Prefer the non-obvious decision, the invariant that breaks under change, and the path a bug report would follow. Phrase each question so that a whiteboard-level answer of two to five sentences earns full marks. Ask causal questions ("what happens if", "why", "walk me through"). For a stack, make at least one question span two layers.

After each answer, acknowledge it in one line and ask the next question. Hold all corrections until the grade, so earlier feedback does not leak later answers. Done when the user answers or skips all five.

## 4. Grade

Score each answer against the answer key:

- **2, defended**: the key points are right and the reasoning holds, in the user's own words.
- **1, partial**: the right direction, but one key point is missing, or one claim is wrong in a way that misleads someone who debugs or changes this code.
- **0, not defended**: wrong, blank, or "I don't know".

Grade the mental model, not recall of the code. A correct sketch with no identifiers, an approximate order of steps, or a different name for a concept earns 2. Take points only for gaps in the answer key's points. Give the same score for the same answer every time.

Report in this order:

1. **Total** out of 10, and a verdict: 9–10 **Defended**, 6–8 **Shaky**, 0–5 **Not defended**.
2. **Per-dimension** subtotals: Code out of 2, Logic out of 4, Architecture out of 4.
3. **Per question**: the score, what the answer got right, what it missed, and the correct answer with `path:line` evidence.
4. **Re-study**: for each question below 2, the one or two files or functions to read to close the gap. Omit this section when the total is 10.
