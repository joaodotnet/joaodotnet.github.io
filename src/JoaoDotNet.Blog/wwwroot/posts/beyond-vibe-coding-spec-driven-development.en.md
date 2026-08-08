---
title: "Beyond Vibe Coding: My Experience with Spec-Driven Development and GitHub Spec Kit"
date: 2026-05-26
tags: [ai, software-architecture, spec-driven-development, github-spec-kit, github-copilot, developer-productivity, enterprise-software]
summary: "Freestyle AI coding works fine for small prototypes, but struggles in large enterprise codebases. Here is how adopting Spec-Driven Development (SDD) brought structure and guardrails to our AI workflow."
slug: beyond-vibe-coding-spec-driven-development
lang: en
coverImage: /images/profile.jpg
---

For a long time, the main bottleneck in software development was typing speed. We tuned IDE shortcuts, set up macros, and relied on boilerplate generators. 

With tools like GitHub Copilot, an LLM generates hundreds of lines of code in seconds. Typing is no longer the bottleneck. The real constraints are **clarity, intent, and boundaries**.

Generating code from vague prompts leads to what people call **"vibe coding"**: prompt, inspect, patch, prompt again, and hope everything holds together. That works fine for side projects, but breaks down when working inside large, existing enterprise codebases.

I recently gave a talk to my team at GlinttGlobal about moving past vibe coding. This post covers how we adopted **Spec-Driven Development (SDD)** using **GitHub Spec Kit**, what worked, what didn't, and why writing specifications before code makes AI assistance far more reliable.

---

## The problem with vibe coding

Going straight from a vague prompt to generated code forces the AI to guess. In complex projects, that creates predictable problems:

1. **Ambiguous requirements**: A prompt like *"add audit logging"* leaves basic questions unanswered. What gets logged, where, and in what schema?
2. **Ignored edge cases**: LLMs default to the happy path. They rarely handle network timeouts, database deadlocks, or malformed payloads unless asked directly.
3. **Silent assumptions**: When requirements are missing, the AI fills gaps with plausible defaults that often contradict project standards.
4. **Architecture drift**: Without explicit rules, the AI might add an unapproved library or pick design patterns that conflict with existing code.
5. **Lost context**: Generating code straight from chat prompts leaves no record of why decisions were made. Context stays trapped in chat history instead of version control.
6. **Wasted work**: Once requirements clear up, you end up discarding large portions of generated code.

The typical vibe coding loop looks like this:

![The Problem with Vibe Coding](/images/posts/vibe-coding-problem.svg)

---

## What is Spec-Driven Development?

**Spec-Driven Development** is a process where you define a feature's requirements and constraints before writing code. Instead of a static PDF that nobody reads, the specification lives in git as a version-controlled document that provides operational context for both developers and AI tools.

As I tell my team:
> *"This isn't documentation for documentation’s sake. It’s operational context for AI and humans."*

SDD relies on three main principles:
* **Intent first**: Focus on requirements and constraints before implementation details.
* **Step-by-step refinement**: Move through distinct stages instead of trying to generate a full feature in one prompt.
* **Explicit guardrails**: Define clear rules and boundaries that the AI must follow.

### What SDD is not

The word "spec" often makes developers think of heavy upfront planning. A few clarifications:
* **It is not Waterfall**: You write small, incremental specs per feature, not 100-page specs for the next six months.
* **It is not extra bureaucracy**: It does not replace engineering judgment; it keeps the team focused.
* **It is not a silver bullet**: It will not eliminate bugs, but it drastically reduces wrong assumptions.

---

## Using GitHub Spec Kit

We implemented SDD using [GitHub Spec Kit](https://speckit.org/), an open-source, repository-native toolkit for AI-assisted development.

Spec Kit works inside your repo and integrates with tools like GitHub Copilot Chat. It structures work into six steps, generating reviewable Markdown files under `specs/`:

![GitHub Spec Kit Workflow](/images/posts/speckit-workflow.svg)

Each command produces a specific artifact in `.specify/memory/` or `specs/001-feature/`:

| Command | Output Artifact | Purpose |
| :--- | :--- | :--- |
| `/speckit.constitution` | `constitution.md` | Project rules, security requirements, and coding standards. |
| `/speckit.specify` | `spec.md` | User stories, acceptance criteria, and functional requirements. |
| `/speckit.clarify` | Chat log | Prompts the AI to surface missing edge cases before implementation. |
| `/speckit.plan` | `plan.md` | Technical approach, affected files, schemas, and contracts. |
| `/speckit.tasks` | `tasks.md` | Sequential checklist of implementation steps. |
| `/speckit.implement` | Code & tests | Implementation guided by the plan and constitution. |

---

## The Constitution: Enforcing team rules

The `constitution.md` file is the most effective part of this setup for teams.

Enterprise codebases have non-negotiable standards: compliance policies, security rules, testing requirements, and tech stack restrictions. An LLM has no context for those constraints out of the box. Left unguided, it will suggest unvetted libraries, use unsupported test frameworks, or leave open security risks.

> *"Without a constitution, the AI improvises. With a constitution, it operates within your engineering standards."*

Our constitution includes rules like:
* **Unit Testing**: Business logic requires unit tests using our existing test setup.
* **Security**: Secrets cannot be hardcoded, and mutation endpoints must check user roles.
* **Architecture**: Respect the project's Clean Architecture structure; do not access the database directly from controllers or UI layers.
* **Dependencies**: New third-party packages require approval.

When the AI drafts a plan or writes code, it evaluates its output against these rules. If a plan suggests pulling in an unapproved package, the constitution blocks it before implementation starts.

---

## SDD in brownfield codebases

Demos usually show an AI generating a Todo app from scratch. Real work happens in brownfield codebases with legacy patterns, technical debt, and existing conventions.

In these environments, specs are particularly useful:
* **Pattern matching**: The AI analyzes existing error handling or logging conventions and writes code that matches the project style.
* **Auditable PRs**: Having `spec.md` and `plan.md` in git allows reviewers to compare code against the planned design instead of inferring intent from a massive diff.
* **Safer refactoring**: When modifying legacy modules, specs explicitly capture existing behavior alongside new constraints to prevent regression.

---

## What worked and what was difficult

Changing workflows always comes with friction. Here is what we observed after using SDD on real tasks.

### What worked
* **Higher first-pass accuracy**: Once requirements and architectural rules were explicit, generated code needed far fewer revisions.
* **Fewer prompt loops**: We spent less time re-prompting Copilot to fix forgotten rules or missing parameters.
* **Earlier alignment**: Reviewing `spec.md` and `plan.md` in a pull request before code generation caught design flaws when they were easy to fix.
* **Clearer task breakdown**: A structured `tasks.md` made implementation steps clear and isolated independent work.

### What was difficult
* **Overhead on small tasks**: Writing a spec, running clarification rounds, and drafting a plan is unnecessary for a ten-minute bug fix.
* **Resisting immediate coding**: It takes discipline to pause, write down requirements, and review a plan before opening code files.
* **Plan verification**: Generated plans require thorough review. Accepting a plan without checking it just automates mistakes.
* **Keeping specs updated**: If requirements shift mid-task, you must update the spec and plan so the AI context remains accurate.

### Practical takeaways
1. **Match process to complexity**: Use full SDD for complex features or architectural changes. Skip it or keep it minimal for trivial edits.
2. **Keep the constitution updated**: Add rules as you establish new patterns or catch recurring mistakes.
3. **Maintain human ownership**: SDD is guided engineering. The developer owns architecture and verification; the AI handles execution.

---

## Other spec-driven tooling

GitHub Spec Kit is part of a broader shift toward spec-driven development across the industry:

* **Kiro (AWS)**: A VS Code-based environment that builds specs, steering rules, and automation hooks into the editor.
* **BMAD**: An open-source framework mapping AI agents to agile roles (Product Manager, Architect, QA) to generate specs and stories before coding.
* **OpenSpec**: An open standard for machine-readable software specifications.

---

## Adopting SDD in your team

You do not need to change your entire workflow at once. A gradual transition works better:

![SDD Adoption Maturity Model](/images/posts/maturity-model.svg)

A practical starting point is Level 2 or 3: create a constitution with basic project rules, then write a simple Markdown spec for your next feature. Evaluate the generated code, adjust your rules, and build from there.

---

## Summary

As AI models get faster, speed of code generation is no longer the main differentiator. Value comes from defining requirements clearly, setting architectural boundaries, and maintaining solid verification loops.

Spec-Driven Development gives teams a structured way to manage AI assistance. Writing specifications upfront ensures AI tools build software that aligns with your engineering standards.

---

### Links and references
- [GitHub Spec Kit](https://speckit.org/)
- [GitHub Spec Kit Repository](https://github.com/github/spec-kit)
- [Microsoft Learn: Spec-Driven Development for Enterprise Developers](https://learn.microsoft.com/en-us/training/modules/spec-driven-development-github-spec-kit-enterprise-developers/)
- [GitHub Blog: Spec-Driven Development with AI](https://github.blog/ai-and-ml/generative-ai/spec-driven-development-with-ai-get-started-with-a-new-open-source-toolkit/)
- [Kiro (AWS) Documentation](https://kiro.dev/docs/)

---

*Based on an internal tech talk given at GlinttGlobal.*
