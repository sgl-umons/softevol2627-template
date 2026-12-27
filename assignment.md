# Assignment

## Learning Goals

By the end of this project, you will be able to:

- turn an informal specification into precise, verifiable requirements, and trace them through all other artefacts;
- divide an application into components, separate its logic from its user interface, and model its behaviour with executable statecharts and contracts;
- verify models and code with tests at several levels, written before the behaviour that they check;
- use coding agents productively, while controlling what they produce and taking responsibility for it;
- safeguard the quality of all artefacts with automated checks, reviews and refactoring;
- change an existing application safely when the needs evolve.

## Academic integrity

**Copying the work of other students (or of other groups), in whole or in part, is strictly prohibited and will be severely penalised**. This applies to every artefact, not only to code, and to every way of copying: from their public repository, by exchanging files, or by letting a coding agent use their work as an example. Giving them your work to copy is also prohibited.

# 1. The process

This assignment is as much about *the **process** you follow* to develop an application as about the application itself. This section explains the way you are expected to work on the project, and that you should follow in every step of [section 2](#2-developing-the-application-step-by-step). Many of the principles, methods and tools will be new to you. You do not need to know them in advance, and some of them will be explained during the theoretical course sessions. 

The [appendix](#appendix-guide-to-the-methods-and-tools) at the end of this document introduces each of them in the step where you first need it, with what you are expected to do with it and where to start reading.

The project follows the usual activities of the **software development lifecycle**. Each of them produces some of the artefacts described below:

![Software development lifecycle](assignment-figures/assignment-lifecycle.svg)

Each level of testing, on the right of the figure, verifies the activity on the same level on the left.

| Activity | Question it answers | Artefacts | Where |
|---|---|---|---|
| Specification | What does the client ask for? | informal specification | given |
| Requirements analysis | What exactly must the application do, and how well? | requirements, scenarios | steps 1 and 3 |
| Design | Which components are there (*structure*), and how do these components behave (*behaviour*)? | detailed specification, component diagram, statecharts with contracts | steps 2 and 4 |
| Implementation (coding) | How does it become a working program? | application with its user interface | steps 4 and 5 |
| Testing | Do the design and the implementation do what is required? | unit tests, integration tests, acceptance tests (the scenarios), tests of the user interface | steps 3 to 5 |
| Deployment | Can someone else install and use it? | installable application, releases | step 5, and a release after every step |
| Maintenance | How does it evolve when the needs change? | new versions of all artefacts | [section 3](#3-evolution-of-the-application) |

These activities are not phases that you complete one after the other. You develop the application in small increments, and go through most of the activities again for each of them. Testing in particular does not come at the end: you write the tests *before* the behaviour that they check.

## 1.1 What you will produce

You will start from an informal specification, and develop the application step by step. Each step produces artefacts on which the next steps build. This table introduces them, with the barrier of a car park as fictitious example. [Section 2](#2-developing-the-application-step-by-step) explains how to produce each artefact.

| Artefact | What it is | Example |
|---|---|---|
| Informal specification | incomplete description of the intended application, in ordinary language | "Drivers with a valid ticket can leave the car park." |
| Requirements | precise statements, each with its own identifier, of what the application must do (*functional* requirements, FR), and of the qualities it must have or the constraints it must respect (*non-functional* requirements, NFR), such as speed, ease of use or reliability | `FR-07`: "When a valid ticket is inserted, the barrier shall open."<br>`NFR-02`: "When a valid ticket is inserted, the barrier shall be open within 3 seconds." |
| Detailed specification | precise description, in text, of the components of the application, the events they exchange, and how each component behaves, including values, delays and special cases | The ticket reader validates the parking ticket, and sends the event `ticket_accepted` to the barrier. The barrier closes 5 seconds after the car has passed. |
| Scenarios | concrete textual examples in Given/Then/When form of what the user does and observes, which can be executed as tests | "*Given* the barrier is closed, *when* the driver inserts a valid ticket, *then* the barrier opens." |
| Models | a **component diagram**, which models the structure of how the components interact by exchanging events; **executable statechart** diagrams, which model the event-driven behaviour, with contracts that express what must always hold | *Component diagram:* an arrow from the component `ticket reader` to the component `barrier`, with the event `ticket_accepted`.<br>*Statechart of the barrier:* a transition from the state `closed` to the state `open`, for the event `ticket_accepted`. |
| Tests | programs that check the models and the code, in addition to the scenarios | After the event `ticket_accepted`, the barrier is in the state `open`. |
| Application | the desktop application in Python with its graphical user interface, which executes the statecharts and contains the behaviour that is not modelled | a window with a button to insert a ticket, and an image of the barrier |

You draw the component diagram together with the detailed specification, but develop the statecharts only after the scenarios.

The **requirements** are the glue that connects all these artefacts: scenarios, contracts and tests can be *traced* back to the identifiers of the requirements that they concern. A **traceability matrix** shows, for each requirement, which scenarios and tests verify it, so that you can see what is still missing and what is affected by a change.

## 1.2 Development principles

The process you are expected to follow should combine the well-known development principles below. They should not be seen as separate steps: most of them apply in every step, and they are meant to reinforce each other. [Section 1.3](#13-the-working-cycle) shows how they come together in one working cycle.

| Principle | What it means in this assignment | How you show it |
|---|---|---|
| Spec-Driven Development (SDD) | The requirements are the reference for everything else. Every change starts from there, and every other artefact refers to the requirements it concerns. | traceability matrix |
| Test-Driven, test-first Development (TDD) | You write a test before the behaviour it checks, and see it fail first. Every change passes the existing tests, and new behaviour comes with new tests. | commits that contain each change together with its new or adapted tests |
| Behaviour-Driven Development (BDD) | You describe what the user can observe as scenarios in Given/When/Then form, which are also executable tests. | scenarios |
| Separation of concerns | Every part of the program has one responsibility, and hides how it fulfils it (*encapsulation*). This holds at every level, from the main parts of the program to a single function. In particular, you separate the logic of the application from its user interface, and from what makes the simulated time pass. Each of them can thus be understood, tested and replaced independently, for instance to offer a second user interface. | code divided into separate modules, checked by tests that do not need the user interface |
| Component-Based Development (CBD) | You apply the same principle inside the application, by dividing its logic into components. What naturally belongs together should be part of the same component (*high cohesion*), and components depend on each other as little as possible (*low coupling*): they only communicate through well-defined interfaces, namely the events they exchange and what they make available to be shown. | component diagram, and code following the same structure |
| Model-Driven Development (MDD) | You model the application before you implement it: its structure with a **component diagram**, and the behaviour that depends on events and on the state of the application with **executable statecharts**. The code executes these statecharts, and does not repeat their logic. Decide explicitly which behaviour should be modelled with statecharts and which should not, since not all behaviour lends itself to being modelled with a statechart. Other models, such as *class diagrams*, are optional: only use them if you need them, and keep them consistent with everything else. | component diagram, statecharts, and a justification of what is not modelled |
| Design by Contract (DbC) | You express what must always hold as statechart contracts: preconditions, postconditions and invariants. These contracts are checked during every execution, so that a violation is detected where it occurs. Important code outside the statecharts can be protected in the same way, with assertions. | contracts, and tests that violate them on purpose |
| Quality-driven | You check the quality of every artefact, not only of the code, and resolve the problems you find by refactoring. | reports of tools, completed checklists, reviews in pull requests |
| Agent-assisted | Coding agents may help you in every step (both locally and on GitHub), constrained by rules that you define and checks that they are not allowed to skip. | `AGENTS.md`, remarks of the review agent and your answers |
| Reproducible | Anyone should be able to install, test and run the application, on another operating system and in a few years, with the same results. | installation from a fresh copy of the repository |
| Automated | You automate whatever can be automated, in every step: running tests, detecting quality problems, checking consistency, and generating diagrams and reports. You use this automation at two levels: on your own computer while you work, to find problems early, and on GitHub for every change, so that nothing can be forgotten or skipped. | commands documented in `README.md`, GitHub Actions workflows |
| Versioned | Every step ends with a tagged release, so that you can always return to its results. | git tags, GitHub releases |

## 1.3 The working cycle

You are expected to work in small increments: address one requirement at a time, or possibly a few that belong together. Develop each increment on its own branch.

The requirements, the detailed specification with its component diagram, and the scenarios cannot be executed yet when you write them. Their cycle is therefore simple: write, improve using your checklists, and let the result be reviewed in a pull request. 

For developing the statecharts, additional behavioural code and the user interface, each increment follows a three-phased process:

**1. Expand: add or change something**

1. Start from the requirement. If it is missing, unclear or has changed, correct it first, then the detailed specification. If components or the events they exchange change, adapt the component diagram as well.
2. Make the scenarios of the requirement executable, and write the tests that verify it. Add scenarios if some are missing. Run them all, and check that they fail because the behaviour is missing, not because of a mistake in the test.
3. Extend the statecharts and their contracts for the behaviour that you model, and the code for everything else, until all tests pass: the new ones and all the existing ones.

**2. Consolidate: improve what you have, without changing its behaviour**

4. Look for **quality problems** in everything you added or changed, and in what surrounds it (see [1.4](#14-quality-analysis-of-every-artefact)).
5. Improve quality by applying **refactorings** in small steps, protected by the existing tests. If what you want to refactor is not tested well enough, add the missing tests first. All tests pass before and after each step. If a refactoring changes the structure that a test relies on, such as the name of a state or a function, adapt the test, but not the result it expects. If the expected result itself must change, it is not a refactoring: go back to phase 1.

Do not postpone the consolidation. Small problems are easy to resolve *early*; many of them together are not.
Coding agents in particular tend to make code more complex, and to repeat the problems they find in your project.

**3. Record: make the result permanent**

6. Update the traceability, and run all checks on your own computer. Commit the change together with its tests; the commit message should clearly say what changed and why, and refer to its requirement (for instance, "Open the barrier for a valid ticket (FR-07)").
7. Open a pull request. The workflows run all checks again, and the reviewers examine your changes (see [1.7](#17-pull-requests-and-reviews)).
8. Handle every remark received from reviewers: resolve it, or explain why you do not. Merge the pull request into `main` when the workflows pass and all remarks are handled.

## 1.4 Quality analysis of every artefact

Use an automated tool where one exists, and a checklist where none does. If a tool reports something that is not a problem in your case, you may ignore it, but write down why. A tool that reports nothing does not prove that there is no problem. For example, code duplication tools may only detect *syntactic clones*, but fail to detect *semantic clones*: code (or tests) that does the same thing written differently. Coding agents easily produce such code, so look for it yourself, or ask an agent to look for it.

Below are typical quality problems to look for, as inspiration for your own checklists:

| Artefact | Typical problems |
|---|---|
| Requirements | ambiguous or impossible to verify; contradictory or duplicated; several requirements in one; missing cases |
| Detailed specification | contradicts the requirements; the same rule described twice; unclear responsibilities of the components |
| Scenarios | describe the solution instead of what the user observes; test several things at once; repeat the same steps |
| Models | a component diagram that does not agree with the detailed specification or the statecharts; a component that decides for another one, has several unrelated responsibilities, or depends on many others; in statecharts: duplicated transitions or actions, states that are too large or never entered, a missing composite state, needless nesting  |
| Tests | tests that: do not fail when the behaviour is wrong; depend on each other, on real time or on chance; depend on internal details, so that every refactoring breaks them; repeat the same setup |
| Code | a user interface that contains behaviour of the application, or depends on the internal details of a component; duplication; functions that are too long or too complex; too much or too little abstraction; violations of naming and coding conventions; other bad smells; security problems |
| All artefacts together | unclear or inconsistent terms or names; missing or wrong references to the requirements; outdated documentation |



## 1.5 Working with coding agents

A coding agent can help with every artefact, but it can also produce convincing mistakes quickly. Therefore:

- **Give your coding agent(s) clear rules.** The provided `AGENTS.md` file (see [A.0](#a0-project-setup)) refers the agents to this assignment, and explains the pitfalls of Sismic and Nix. Extend it with the conventions of your project and the rules that turn out to be missing. An agent may propose changes to this file, but only makes them after your approval, through a pull request. Check that the agents actually read and follow these instructions. Improve them whenever an agent does something you did not want or expect.
- **Do not rely on rules alone.** Agents may overlook or ignore instructions. Automated (and manual) tests, consistency checks, quality tools and workflows must therefore be used continuously to verify and control what the agents really did.
- **Do not let the agent weaken the checks.** An agent may be tempted to change a test or disable a rule to make a check pass. Examine such changes with particular care. The provided `AGENTS.md` forbids this, and makes the agent report every check that it removed, loosened or disabled, with the reason. Keep this rule.
- **Review everything the agent produces**, in increments small enough to understand.
- **Remain responsible.** You must be able to explain and justify everything you hand in, whoever or whatever wrote it.

## 1.6 Introduce tools when you need them

Do not set up the entire tooling infrastructure at the start. The recommendation is to **introduce a tool or a check in the step where it becomes really useful**, both locally and, from step 3 on, in your GitHub workflows. From then on, apply it to every change. The [appendix](#appendix-guide-to-the-methods-and-tools) explains each tool and check; the steps in the table link to it.

| Step | What you introduce |
|---|---|
| [0. Project setup](#a0-project-setup) | public repository on GitHub, folder structure, minimal reproducible environment (provided), `README.md`, `AGENTS.md` (first version provided), licence, first GitHub badge, request access to the coding agents you will use (including the review agent), pull requests, protection of the `main` branch; *optional:* templates for issues and pull requests |
| [1. Requirements](#a1-requirements), [2. Detailed specification](#a2-detailed-specification) | review agent, checklists to review texts, tool to draw diagrams for the models |
| [3. User stories and scenarios](#a3-user-stories-and-scenarios) | check of the traceability, check that the images of the diagrams are up to date, first GitHub workflow (required for merging) with its badge |
| [4. Models and code](#a4-models-and-code) | quality tool for Python code, type checker, unit, integration and acceptance tests, coverage of the statecharts and of the Python code, checks of the models, automatic updates of the dependencies; *optional:* detection of copied code, property statecharts, mutation check, GitHub workflows on a second operating system |
| [5. User interface](#a5-user-interface) | tests of the user interface, installable application; *optional:* class diagram of the finished code, security analysis |

## 1.7 Pull requests and reviews

### Public repository

Every change should reach the `main` branch of your **public** GitHub repository through a pull request to ensure that `main` always contains a working version. Your repository must be public for multiple reasons:

- It allows GitHub to block pull requests that do not follow the rules below. For private repositories, this requires a paid plan or education benefits.
- Your GitHub Actions workflows can run without a limit on their total duration.
- Your teacher can follow your work, including the pull requests and their reviews.

Be aware that everyone will be able to read your public repository, including its history. Therefore, **never** commit passwords, access keys or personal data: deleting them later does not remove them from the history. If you do not want your e-mail address to be visible in your commits, let git use the anonymous address that GitHub provides.


### Branch protection

You must **protect** the `main` branch with a *ruleset* of GitHub, so that a pull request that breaks the rules cannot be merged. The rules apply to everyone, including the owner of the repository: **nobody** should be allowed to bypass them. **Never** switch off or weaken a rule to get a pull request merged, and do not let a coding agent do so either. If a pull request is blocked, resolve the cause.

| Rule | From |
|---|---|
| Changes are only possible through a pull request. | step 0 |
| All remarks of the reviewers must be marked as resolved before merging the change. | step 0 |
| The published history of `main` can never be rewritten: block force pushes. | step 0 |
| Pull requests are merged without squashing their commits ("Create a merge commit" or "Rebase and merge"), so that the history shows how the project evolved. | step 0 |
| For groups: another group member must approve the pull request before it can be merged. | step 0 |
| All GitHub workflows must succeed. Add each new workflow to the rule when you introduce it. | step 3 |


### Review by an agent

From step 1 on, every pull request must be reviewed by a **review agent**, except very small corrections such as a typo, which you check yourself. This agent should be different from the coding agent that assisted in writing the changes; or it can be a different instance of the same agent in a new session, so that it can only judge the result and not the intentions behind it.

- **Keep the cost under control.** Every review uses up a part of the limited amount of work that your subscription to an agent allows, even if that subscription is free.
  - By default, start the review yourself in a new session of your own coding agent, and add its remarks to the pull request.
  - Keep a review service such as GitHub Copilot for the important pull requests, for example the last one of each step. Do not let it review every pull request automatically.
  - Ask for one review, when the pull request is finished and the workflows succeed, and not again after every small correction.
  - Check regularly how much you have used.
- **Tell it what to look for**: your conventions and checklists, for all artefacts and not only for the code. Put them in `AGENTS.md`, or in a file that it refers to.
- **Judge its remarks yourself.** A review agent should be seen as *complementary* to a human reviewer: it may overlook some problems, and it may report some problems that do not exist or are irrelevant. The absence of remarks does not mean that there are no problems. How you handle each remark is your decision.
- **Keep pull requests small**, with one increment each. Large ones are hard to review, for an agent as well as for a person.

### Variant A: individual work

The review agent is your only reviewer. Do not require an approval in the ruleset: GitHub does not let you approve your own pull request. Before you open a pull request, review your changes yourself, using your checklists, and preferably some time after writing them.

### Variant B: work in groups of two or three

- **Two reviews.** Every pull request needs at least two reviews: one by the review agent (except for very small corrections), and one by another member of the group, who approves it before it is merged. This member forms an opinion before reading the remarks of the agent, and checks what an agent cannot judge well: whether the change is what you agreed on, and whether it is understandable.
- **Dividing the work.** Divide it by requirements, not by kind of artefact: whoever takes a requirement develops its scenarios, tests, statecharts and code. This way, everyone practises every step. Agree together on what you share: the terms, the components with their interfaces, and the conventions in `AGENTS.md`.
- **Being accountable.** Commit under your own GitHub account, and divide the reviews evenly. Each member must be able to explain the whole project, including what the others wrote.


# 2. Developing the application step by step

You develop the application in six steps, starting from only the informal specification. Each step builds on the results of the previous ones, and follows the process of [section 1](#1-the-process).

![Order of the steps](assignment-figures/assignment-steps.svg)

- **Steps 2 and 3 can be carried out in parallel**, because both only depend on the requirements. Finish both before step 4, so that you know what your models must satisfy.
- **Steps 4 and 5 consist of many small increments.** Do not finish all models and code before you test them: go through the working cycle of [1.3](#13-the-working-cycle) for one requirement after the other.
- **You may need to return to earlier steps.** If a step reveals a problem in an earlier result, correct it there first, then in everything that depends on it.

Each subsection below states, for each step, its goal, what you are expected to do, which [methods and tools](#appendix-guide-to-the-methods-and-tools) you should use, what are the expected results and where to store them, and when the step is considered finished. Use the imposed folder structure.

**Publish a release on GitHub at the end of each step**, except step 0, when all its results are on `main`. Name the release and its git tag after the step: `step-1`, `step-2`, … and `evolution` for [section 3](#3-evolution-of-the-application). If you carry out steps 2 and 3 in parallel, one release `step-3` for both is enough. Never change a release afterwards: later corrections are part of the next one. Also take a few notes for your [individual report](#4-individual-report).

## Step 0. Project setup

[Methods and tools for step 0.](#a0-project-setup)

**Goal:** Setup a GitHub repository and local clone in which you can work safely from the first change on. 

- Create your public GitHub repository from the provided template repository. It contains the folder structure that you must use, the informal specification (do not change it), a copy of this assignment, a minimal environment, and a first version of `AGENTS.md`.
- Install Nix, and check that the environment provided by the template repository works on your computer. It is minimal: it only contains Python and Sismic, in the versions that you must use. You add the other tools in the steps that need them.
- Complete the `README.md` (what the project is about, who works on it, what each folder contains). It grows in every step.
- Read the provided `AGENTS.md`, and check that your coding agent reads and follows it. It is only a starting point: improve it in every step, as explained in [1.5](#15-working-with-coding-agents).
- Choose an open-source licence for your project, and add it as the file `LICENSE`, with your name (for groups: all your names) and the year if the licence asks for them. [A.0](#a0-project-setup) explains how. The licence says what others may legally do with your work. It does not change the rule on [academic integrity](#academic-integrity): copying the work of other students remains prohibited, whatever their licence allows.
- Protect the `main` branch with the rules of [1.7](#17-pull-requests-and-reviews), request access to the coding agents you will use, and check how much your subscriptions allow.
- Try the rules out with a small change: check that you cannot change `main` directly, and that you can through a pull request.

**Results:** 
- the informal specification belongs to `specs/`, in the file `specs-informal.md`
- `README.md`, `AGENTS.md`, `LICENSE` and the files of the environment (`flake.nix` and `flake.lock`) should be in the root folder of the repository.

**Finished when** the only way to change `main` is a pull request that follows the rules, and everyone who works on the project can start Python and import Sismic in the provided environment.

## Step 1. Requirements

[Methods and tools for step 1.](#a1-requirements)

**Goal:** Understand and document precisely what the application must do, and how you will recognise that it does. 

- Derive the requirements from the informal specification: the **functional requirements (FR)** (what the application must do) with identifiers `FR-01`, `FR-02`, …, and the **non-functional requirements (NFR)** (the qualities it must have, and the constraints it must respect) with identifiers `NFR-01`, `NFR-02`, … Write each of them with one of the EARS patterns, and mention its source: the passage of the informal specification that the requirement can be derived from.
- Settle the questions that the informal specification leaves open, and record each decision as a requirement, with "design decision" as its source and your reason.
- Define the important terms of the application in a short **glossary**, one sentence each, and use the same term for the same thing in all artefacts, including the names of events, states and code.

*Guidelines:*
- Look actively for what is missing or contradictory in the informal specification: values, limits, texts shown to the user, and what happens in unusual situations.
- Do not forget the non-functional requirements: the informal specification often only hints at them. Think of speed, ease of use, reliability and safety.
- Describe what the application does, not how it is built: components, events and statecharts do not belong here.
- Write only requirements that can be verified. "The application is fast" cannot; "the application reacts within one second" can.
- Never use an identifier again for another requirement, even if you remove the first one.

**Results:** 
- put the functional requirements in `reqs/functional.md`
- put the non-functional requirements in `reqs/non-functional.md`
- put the glossary in `reqs/glossary.md`.

**Finished when** every passage of the informal specification is covered by a requirement, or you noted why it is not, and you can imagine for each requirement a test that would show that it is violated.

## Step 2. Detailed specification

[Methods and tools for step 2.](#a2-detailed-specification)

**Goal:** Decide, before the modeling phase, which **components** the application consists of, how each of them behaves and what each of them is responsible for. 

Determine the kind of each component:

| Kind | What it does | How you develop it |
|---|---|---|
| **«input»** | passes on the actions of the user or of the environment | user interface |
| **«output»** | shows or carries out what it is told | user interface |
| **«reactive»** | reacts to events, in a way that depends on what happened before | statechart |
| **«computing»** | calculates or decides something, without a behaviour that is worth modelling with a statechart | Python code |

**Interfaces.** Define the events that each component receives and sends, with their parameters and the component at the other end. Show the components and their events in a **component diagram**. For a computing component, define its functions instead, if it does not communicate through events. The diagram only shows *which* events the components exchange, not *when* or *in which order*. That is described in the text of the detailed specification, and later in the statecharts.


**Example.** This is an intentionally oversimplified component diagram of the car park of [1.1](#11-what-you-will-produce), drawn with PlantUML. You may use [its PlantUML source](assignment-figures/assignment-components.puml) as a starting point for your own diagram.

![Component diagram of a car park](assignment-figures/assignment-components.svg)

- **The components.** The *ticket reader* and the *barrier* are «reactive» components, each modelled by its own executable statechart. The *car sensor* is an «input» component, the *traffic light* an «output» component, and the *ticket check* a «computing» component, written in some programming language.
- **The arrows.** An arrow goes from the component that sends the events to the component that receives them, and shows the names of these events with their parameters. The dashed arrow is not an event: the ticket reader calls a function of the ticket check.
- The components work together as follows. The driver inserts a ticket. The ticket reader lets the ticket check verify it, and informs the barrier if it is valid. The barrier opens, and switches the traffic light to green. When the car sensor reports that the car has passed, the barrier switches the light to red, closes 5 seconds later, and informs the ticket reader. Until then, the ticket reader refuses every other ticket. This is why it needs a statechart: its reaction to a ticket depends on what happened before.

**If your diagram becomes too crowded**, for instance because many components exchange several events, list the events inside the components instead, as in the following diagram ([PlantUML source](assignment-figures/assignment-components-lists.puml)): the arrows only show which components are connected, and each event is listed twice: by the component that sends it, with the receiver, and by the one that receives it, with the sender. If a component receives the same event from several others, list it under each of them; if it must react differently depending on the sender, use different events. Choose the variant that is easiest to read for your application, and use only one of them.

![Component diagram of a car park, with the events listed inside the components](assignment-figures/assignment-components-lists.svg)

**Behaviour.** Describe how each component is expected to behave in every situation, including the unusual ones, and which properties must always hold. If this reveals an open question, settle it in the requirements first.

*Guidelines:*
- A component can never see or use the internal states and variables of another one. This also holds for the user interface: specify what each component makes available to be shown.
- Give each component the decisions that concern only itself.
- Choose names that show what an event means: use a verb for something that a component is asked to do (`ticket_insert`, `light_turn_green`), and a past tense for something that has happened (`car_passed`).
- Do not let the interfaces depend on the appearance of the user interface: an event says what the user wants, not which button was pressed.

**Results:** 
- store the detailed specification in `specs/specs-detailed.md`, and the component diagram (its source and the generated image) in `models/components/`; show the diagram in the detailed specification. The detailed specification also explains which behaviour you do not model with statecharts, and why.

**Finished when** someone else could develop any of the components from your specification, without asking you questions.

## Step 3. User stories and scenarios

[Methods and tools for step 3.](#a3-user-stories-and-scenarios)

**Goal:** to describe with concrete examples what the user will experience, in a form that can later be executed as tests. 

- Write user stories, and for each of them scenarios in Given/When/Then form, based on your requirements. Tag every scenario with the requirements that it verifies.
- Write a script that checks the traceability, and one that checks that the images of your diagrams are up to date. Run both in your first GitHub workflow, in the same environment as on your own computer.

*Guidelines:*
- Describe what the user does and observes, not the components or the events they exchange.
- Also write scenarios for what must *not* happen, such as an action that is impossible in the current situation.
- Express similar actions and observations with the same words: in step 4, you write code for each different sentence.
- Not every requirement can be verified with a scenario. Note those that need another kind of test. Until the end of step 4, the traceability script only reports the requirements that nothing verifies yet; references to requirements that do not exist are errors from the start.

**Results:** the scenarios, in `features/`; the scripts, in `tests/consistency/`; the workflow, in `.github/workflows/`.

**Finished when** each functional requirement has a scenario or a note explaining how you will verify it, and the workflow must succeed before a pull request can be merged.

## Step 4. Models and code

[Methods and tools for step 4.](#a4-models-and-code)

**Goal:** the complete behaviour of the application, partly modelled with statecharts and partly written in Python, and tested, but still without a user interface.

Before the first increment, add the tools that this step needs to your environment, and set up the quality tool for Python code and the type checker, on your own computer and in a GitHub workflow. Also apply them to the scripts of step 3.

Begin with the simplest scenario in which the user does something and observes the result, and make it work from beginning to end. Then add one requirement at a time. In every increment, you work on the parts below that it needs; they are not separate phases.

**Tests.** Write them before the behaviour that they verify, at the levels that the requirement needs, and refer to the requirements they verify:

| Level | What is tested | Folder |
|---|---|---|
| **Acceptance tests** | the scenarios, executed on all the components together | `tests/acceptance/` |
| **Unit tests** | one statechart or one computing component; the test plays the role of the other components | `tests/unit/` |
| **Integration tests** | the components connected to each other: the events they exchange, and their effect | `tests/integration/` |

**Statecharts.** Model each reactive component, in the YAML format of Sismic, and generate its diagram. Use what statecharts offer when it makes the model simpler: composite and parallel states, history states, guards, entry and exit actions. Model delays with the time functions of Sismic.

**Contracts.** Express the properties of your detailed specification as preconditions, postconditions and invariants of the statecharts, and indicate the requirements that they guarantee. *Optional:* express properties about the order of events, which contracts cannot express, as property statecharts.

**Computing components.** Develop the behaviour that you do not model with statecharts in Python, such as the calculation of the parking fee in a car park. Keep it separate from the statecharts and from the user interface, so that you can test and replace it independently:

- The same rules apply whether you write the code yourself, generate it or let a coding agent write it: tests first, references to the requirements, and a review.
- A computing component receives everything it needs as parameters, and returns its result. It never reads or changes the states and variables of a statechart.
- Protect important assumptions and results with assertions, as contracts do in the statecharts.

*Guidelines:*
- Put the code that connects the components in a separate module, and the code that moves the simulated time forward in another one: the application depends on the time, but does not decide when or how fast it passes. All your tests can use these modules, and so can the user interface in step 5. They never use the user interface themselves.
- No test waits in real time.
- Violate each contract on purpose in at least one test, for example with a faulty copy of the statechart, to check that it detects the problem.
- Together, the unit tests enter every state and process every transition. Also measure which Python code your tests execute, and examine the code that they do not reach.
- *Optional:* introduce faults in copies of your statecharts, one at a time, and check that at least one test detects each of them.

**Results:** the statecharts and their diagrams, in `models/statecharts/`; the Python code of the application, in `src/core/`; the tests, in the folders above; the generated traceability matrix, in `reqs/`.

**Finished when** all scenarios pass, every requirement is verified by a scenario or a test (except those that only concern the user interface), and the workflows run all your tests.

## Step 5. User interface

[Methods and tools for step 5.](#a5-user-interface)

**Goal:** a desktop application in Python, with a graphical user interface with which someone can use it. 

- Make a sketch of the interface first, and check that it lets the user do and observe everything that the scenarios describe.
- Develop it in increments. For each of them, first write a test that operates the interface automatically and checks what it shows: the content of each visual component, and which controls can be used. Let your tests operate the interface as a user does, with simulated clicks and typing, instead of calling the functions behind the controls: they then also detect a control that is hidden or disabled.
- *Optional:* once the application works, review the structure of its code with a **class diagram** generated from it. Compare it with your component diagram, and explain or resolve every difference that you did not expect. Leave out the details that do not help you to judge the structure. For instance:
  - Does each component of the component diagram correspond to a class or a module?
  - Does the user interface depend on the inside of a component?
  - Is there a class with too many responsibilities, or one that nothing uses?
- Make the application installable: someone who has never seen your project can install and start it with the instructions of your `README.md`.

*Guidelines:*
- The interface contains no behaviour of its own: it passes the actions of the user on as events, and shows the events that it receives and what the components make available. Check this by asking yourself whether you could replace it by a completely different interface without changing anything else.
- Disable the controls that have no effect in the current situation.
- If the application contains delays, let the user speed up the time, so that nobody has to wait while trying it out.
- Automatic tests do not tell you whether the interface is pleasant and clear. Let someone else use it without your help, and observe where they hesitate.

**Results:** the user interface, in `src/ui/`; its tests, in `tests/gui/`; the class diagram, if you make one, in `models/classes/`; instructions for installation and use, in `README.md`.

**Finished when** all requirements are verified, and someone else has installed and used the application from a fresh copy of your repository.

# 3. Evolution of the application

**Goal:** to show that your application can be changed safely. This needs no new method or tool: it shows how well everything you introduced works together.

You will receive a request to change or extend the application, in the same informal style as the original specification. Carry it out with the same process, starting from the requirements:

- First determine what the change affects, with the traceability matrix: which requirements, components, scenarios, statecharts and tests. Write this down before you change anything, in the description of a pull request or in an issue.
- Carry the change out in increments, through all the artefacts.
- Afterwards, compare what you changed with what you expected, and explain the differences.

*Guidelines:*
- If the change is difficult to make, first refactor the application so that it becomes easy, then make the change, in separate pull requests.
- If an existing test fails, find out whether the change of the requirements explains it. If not, you broke something.

**Results:** the change request, in `specs/`, and all artefacts, up to date and consistent.

**Finished when** the changed application satisfies the new and the remaining requirements, and all checks pass.

# 4. Individual report

**Goal:** to look back on what you learned, and to help improve this assignment for the students of next year.

Every student writes a personal report of two to three pages, also when working in a group. Take a few notes at the end of each step, while you still remember the details, and turn them into a report at the end of the project. Answer the following questions, with concrete examples from your project:

1. **Learning.** What did you learn, and what do you still find difficult?
2. **Process.** Which principles and practices helped you most, and which felt like a burden?
3. **Coding agents.** How did you use them? Where did they help you, where did they mislead you, and how did you notice?
4. **Difficulties.** What worked less well, for instance in the instructions, the tools, the workload or the teamwork?
5. **Recommendations.** What should be kept, changed, added or removed next year?

*Guidelines:*
- Write the report yourself, without a coding agent or any other AI tool: your own words matter, even if they are imperfect.
- Be honest: criticism is as useful as praise.

**Results:** the report, handed in through the corresponding task on Moodle. Do not put it in your public repository.

# Appendix. Guide to the methods and tools

You are expected to know how to program in Python, the basics of git, GitHub and unit testing, and what a statechart is. Everything else is introduced here: what it is, what you are expected to do with it, and where to start reading.

**How to use this guide**

- **Do not read it all at once.** It follows the steps of the assignment ([A.0](#a0-project-setup) for step 0, and so on): read the section of a step when you start that step.
- **Try something new on a small example first**, outside your project, for instance on an example of the documentation. An hour of trying saves many hours of repairing.
- **Read only what you need.** The links lead to a good starting point; you do not need the entire documentation behind them.
- **Ask a coding agent to explain**, not only to produce. Check its explanations in the documentation: it may describe another version of a tool, or options that do not exist.

What is marked with ★ is required, and what is marked *(optional)* may be left out. The rest is recommended: you may use another tool for the same purpose, if you say why in your `README.md`.

**Main sources**

The [documentation of Sismic](https://sismic.readthedocs.io) is your reference for everything that concerns statecharts, their execution and their tests. If another source contradicts it, including a coding agent, follow the documentation.

Two articles give the background:

- Alexandre Decan and Tom Mens. *Sismic – A Python library for statechart execution and testing*. SoftwareX 12, 100590, Elsevier, 2020. [doi:10.1016/j.softx.2020.100590](https://doi.org/10.1016/j.softx.2020.100590)<br>A presentation of Sismic and of what you can do with it. Start with this one.
- Tom Mens, Alexandre Decan and Nikolaos I. Spanoudakis. *A method for testing and validating executable statechart models*. Software and Systems Modeling 18, 837–863, Springer, 2018. [doi:10.1007/s10270-018-0676-3](https://doi.org/10.1007/s10270-018-0676-3) ([PDF](https://decan.lexpage.net/files/SOSYM-2018.pdf))<br>The ideas behind the process of this assignment: combining statecharts with test-driven development, behaviour-driven development, design by contract and property statecharts.

Sismic has changed since these articles were written, and the process you follow is the one of [section 1](#1-the-process), which differs from the one in the second article.

## A.0 Project setup

| | What it is | What you do with it | Start here |
|---|---|---|---|
| **Markdown** ★ | simple notation for formatted text, shown by GitHub | write all documents of the project | [Basic syntax](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax) |
| **Nix** ★ | tool that provides programs and packages in exactly the same versions on every computer, described in the file `flake.nix`; `flake.lock` fixes the versions | install it, and activate its flakes, which are still marked as experimental. On Windows, use it inside WSL2. The command `nix develop` starts the provided environment. Later, add the tools and Python packages that you need to `flake.nix`, and keep both files under version control | [Installing Nix](https://nix.dev/install-nix.html), [Flakes](https://nix.dev/concepts/flakes.html), [Python in Nix](https://wiki.nixos.org/wiki/Python), [Search for packages](https://search.nixos.org/packages) |
| **uv** *(optional)* | tool that installs Python and the packages of a project, always in the same versions | offer a second way to install your project, for people who do not use Nix. Use the same versions of Python and Sismic as in the Nix environment | [Working on projects](https://docs.astral.sh/uv/guides/projects/) |
| **`AGENTS.md`** ★ | file with instructions, which many coding agents read before they start working | start from the provided version, and extend it in every step with your conventions and the rules that are missing. Check that your agent reads this file; if it expects another file name, let that file refer to this one | [agents.md](https://agents.md/) |
| **Licence** ★ | text that says what others may do with your work; without one, they may read your code but not reuse it | compare a few licences, such as MIT (few conditions) and GPL-3.0 (changed versions that are distributed must keep the same licence), and choose one. On GitHub, create a new file with the name `LICENSE`, click "Choose a license template", select your licence, and add the file through a pull request. Mention the licence in your `README.md` | [Choose a licence](https://choosealicense.com/), [Adding a licence](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/adding-a-license-to-a-repository) |
| **Branches and pull requests** ★ | a separate line of development, and a request to merge it after a review | develop each increment on a branch, and merge it with a pull request (see [1.7](#17-pull-requests-and-reviews)) | [GitHub flow](https://docs.github.com/en/get-started/using-github/github-flow), [How to do a code review](https://google.github.io/eng-practices/review/reviewer/) |
| **Ruleset** ★ | rules that GitHub enforces on a branch | protect `main`: block every pull request that does not follow the rules of [1.7](#17-pull-requests-and-reviews) | [Creating a ruleset](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository), [Available rules](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets) |
| **Coding agent** | AI assistant that can read and change the files of your project, and run commands | let it help you in every step, following the rules of [1.5](#15-working-with-coding-agents). Check early what is free for students, and what the limits are | [GitHub Copilot for students](https://docs.github.com/en/copilot/how-tos/copilot-on-github/set-up-copilot/enable-copilot/set-up-for-students) |
| **Review agent** ★ | coding agent that examines a pull request and writes remarks | let it review your pull requests, as described in [1.7](#17-pull-requests-and-reviews): by default a new session of your coding agent, and GitHub Copilot for the important ones. Copilot is free for students, but only up to a limit; request access now, because it can take several days | [Access for students](https://docs.github.com/en/copilot/how-tos/copilot-on-github/set-up-copilot/enable-copilot/set-up-for-students), [Copilot code review](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/use-code-review) |
| **Releases** ★ | a version of the project with a name and a description, based on a git tag | publish one at the end of each step (see [section 2](#2-developing-the-application-step-by-step)) | [About releases](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases) |
| **Badges** | small images at the top of a `README.md` that show the state of a project | begin with a badge for the licence. Add one for each workflow when you introduce it (from step 3 on), and one for the latest release if you like. Only use badges that tell the reader something useful, and prefer those that are updated automatically | [Badge of a workflow](https://docs.github.com/en/actions/how-tos/monitor-workflows/add-a-status-badge), [other badges](https://shields.io/) |
| **Templates for issues and pull requests** *(optional)* | files in the folder `.github/` with a text that GitHub shows whenever you open an issue or a pull request | let the template for pull requests remind you of what to mention and check, such as the requirements concerned and your checklists | [About templates](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/about-issue-and-pull-request-templates) |

## A.1 Requirements

| | What it is | What you do with it | Start here |
|---|---|---|---|
| **EARS** ★ | a few sentence patterns for clear requirements, such as "When *something happens*, the *system* shall *react*" | write every requirement with one of the patterns | [EARS guide](https://alistairmavin.com/ears/) |
| **Traceability** ★ | links between each requirement and the artefacts that concern it | give each requirement an identifier that never changes, and mention it in scenarios, tests and properties | [Requirements traceability](https://en.wikipedia.org/wiki/Requirements_traceability) |

## A.2 Detailed specification

| | What it is | What you do with it | Start here |
|---|---|---|---|
| **PlantUML** ★ | tool that draws diagrams from text | write your diagrams as text, under version control, and generate the images from it. From step 3 on, let a small script check that every image is up to date. Do not compare the dates of the files, which Git does not keep: PlantUML stores the text of a diagram in the images it generates, so that you can compare the content | [Quick start](https://plantuml.com/starting) |
| **Component diagram** ★ | UML diagram of the components of an application and how they are connected | show your components, the kind of each, and the events they exchange | [Component diagram in PlantUML](https://plantuml.com/component-diagram), [example in step 2](#step-2-detailed-specification) |
| **Separation of concerns** ★ | giving each part of a program one responsibility, and hiding how it fulfils it | decide what belongs to the logic of the application, to the user interface, to the simulated time, and what each of them must not know about the others | [Separation of concerns](https://en.wikipedia.org/wiki/Separation_of_concerns), [Presentation, domain and data layers](https://martinfowler.com/bliki/PresentationDomainDataLayering.html) |
| **Component-based development** ★ | dividing an application into components that only communicate through their interfaces; *cohesion*: how closely the content of a component belongs together; *coupling*: how strongly components depend on each other | choose components with a high cohesion and a low coupling: if a change of one component often requires a change of another, reconsider how you divided them | [Cohesion](https://en.wikipedia.org/wiki/Cohesion_(computer_science)), [Coupling](https://en.wikipedia.org/wiki/Coupling_(computer_programming)) |

## A.3 User stories and scenarios

| | What it is | What you do with it | Start here |
|---|---|---|---|
| **User stories** ★ | short descriptions of what a user wants, and why | start each `.feature` file with one | [User story](https://martinfowler.com/bliki/UserStory.html) |
| **Behaviour-driven development** ★ | describing the expected behaviour as concrete examples, which are later executed as tests | write the scenarios before the models | [BDD](https://cucumber.io/docs/bdd/) |
| **Gherkin** ★ | the notation of these scenarios (*Given*, *When*, *Then*) | write the scenarios, and tag them with the requirements they verify | [Reference](https://cucumber.io/docs/gherkin/reference/), [Writing better Gherkin](https://cucumber.io/docs/bdd/better-gherkin/) |
| **Traceability check** ★ | a small Python script that you write yourself | report requirements that nothing verifies, and references to requirements that do not exist | – |
| **GitHub Actions** ★ | service that runs commands on GitHub after every change (a *workflow*) | run all your checks on every pull request, in the environment of your project; begin with one workflow, and add the new checks in each step. Do not limit a workflow to certain files if it is required for merging: GitHub would keep waiting for it when it is skipped. *Optional:* write the results of each check in the summary of the run, and its failures as annotations in the pull request, so that a failure can be understood without running the check again | [Quickstart](https://docs.github.com/en/actions/get-started/quickstart), [Using Nix in GitHub Actions](https://github.com/cachix/install-nix-action), [Summaries and annotations](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-commands) |

## A.4 Models and code

This step introduces the most new material. Follow the order of the table, and start with one small statechart and one scenario.

| | What it is | What you do with it | Start here |
|---|---|---|---|
| **Sismic** ★ | Python library that executes statecharts written as text (in YAML) | write and execute your statecharts | [Defining statecharts](https://sismic.readthedocs.io/en/latest/format.html), [executing them](https://sismic.readthedocs.io/en/latest/execution.html), [code in statecharts](https://sismic.readthedocs.io/en/latest/code.html) |
| **Statechart diagrams** ★ | drawings of your statecharts, made with PlantUML (see [A.2](#a2-detailed-specification)) | generate them from your statecharts; never edit the diagrams themselves, and check automatically that they are up to date | [Visualization in Sismic](https://sismic.readthedocs.io/en/latest/visualization.html) |
| **Test-driven development** ★ | writing a failing test, making it pass, then improving the design | follow this order in every increment (see [1.3](#13-the-working-cycle)) | [Test-driven development](https://martinfowler.com/bliki/TestDrivenDevelopment.html) |
| **Acceptance tests** ★ | tests of the whole application, as its users see it | execute your scenarios with `sismic-bdd`, by writing Python code for each kind of step | [BDD in Sismic](https://sismic.readthedocs.io/en/latest/behavior.html) |
| **pytest** ★ | the most used test tool for Python | write the unit and integration tests | [Get started](https://docs.pytest.org/en/stable/getting-started.html), [Statechart unit testing](https://sismic.readthedocs.io/en/latest/unittests.html) |
| **Simulated time** ★ | a clock that your program moves forward itself | test long delays without waiting | [Dealing with time](https://sismic.readthedocs.io/en/latest/time.html) |
| **Several statecharts** ★ | statecharts that send events to each other | connect your components, then test them together (integration tests) | [Running multiple statecharts](https://sismic.readthedocs.io/en/latest/concurrent.html) |
| **Contracts** ★ | conditions that must hold before, during or after a state or transition | express your properties; Sismic checks them during every execution | [Contracts in Sismic](https://sismic.readthedocs.io/en/latest/contract.html) |
| **Property statecharts** *(optional)* | statecharts that observe another one, and report a forbidden order of events | express the properties that a contract cannot express | [Monitoring properties](https://sismic.readthedocs.io/en/latest/properties.html) |
| **Refactoring** ★ | improving the structure without changing the behaviour | resolve quality problems in models, tests and code | [Refactoring](https://refactoring.guru/refactoring), [Code smells](https://refactoring.guru/refactoring/smells) |
| **Ruff** ★ | tool that finds problems in Python code, and formats it | check all your Python code, including the scripts of step 3. Its default rules do not check, for instance, whether a function is too complex: also activate the groups `B` (likely bugs), `SIM` (needlessly complex code), `C90` (complexity) and `PL` (rules of Pylint) | [Tutorial](https://docs.astral.sh/ruff/tutorial/), [Rule selection](https://docs.astral.sh/ruff/linter/#rule-selection) |
| **Type checker** | tool that uses type annotations to find values of the wrong type, without running the code (Python itself ignores the annotations) | annotate the functions of your code, and check them with mypy or Pyright, also in your workflow | [mypy](https://mypy.readthedocs.io/en/stable/getting_started.html), [Pyright](https://microsoft.github.io/pyright/) |
| **Pylint** *(optional)* | tool that, unlike Ruff, detects copied code | activate only its rule `duplicate-code`; it does not find code that does the same thing written differently (see [1.4](#14-quality-analysis-of-every-artefact)) | [duplicate-code](https://pylint.readthedocs.io/en/stable/user_guide/messages/refactor/duplicate-code.html) |
| **Statechart coverage** | the share of the states and transitions that your tests reach | find behaviour that no test executes; a small script can record the states and transitions during the tests | [Statechart execution](https://sismic.readthedocs.io/en/latest/execution.html) |
| **Code coverage** | the share of your Python code that your tests execute | find code that no test executes, and show the report in the summary of your GitHub workflow. A high percentage is not a goal in itself: code can be executed without being checked | [Coverage.py](https://coverage.readthedocs.io/en/latest/) |
| **Mutation testing** *(optional)* | introducing faults on purpose, to see whether the tests detect them | evaluate your tests, with a script that changes copies of your statecharts | [Mutation testing](https://en.wikipedia.org/wiki/Mutation_testing) |
| **Dependabot** | service of GitHub that proposes updates of the packages you use | keep your dependencies up to date; accept an update only if all checks pass | [Quickstart](https://docs.github.com/en/code-security/getting-started/dependabot-quickstart-guide) |

No tool finds bad smells in Sismic statecharts. Use a checklist, and write a small script for what can be checked automatically, such as naming conventions, or whether the component diagram and the statecharts contain the same events.

If the result of some behaviour is not predictable, for instance because it uses chance or an AI model, test what must always be true of the result instead of one exact result. In the tests of the rest of the application, replace this behaviour by a simple, predictable version.

## A.5 User interface

| | What it is | What you do with it | Start here |
|---|---|---|---|
| **Sismic in an application** ★ | ways to let Python code and statecharts work together | let your user interface execute the statecharts | [Integrate statecharts into your code](https://sismic.readthedocs.io/en/latest/integration.html) |
| **Tkinter** | library for graphical user interfaces, part of Python, but a separate package in Nix | develop the graphical user interface, and simulate clicks and typing in its tests with `event_generate` | [TkDocs tutorial](https://tkdocs.com/tutorial/) |
| **Class diagram** *(optional)* | UML diagram of the classes of a program, with their attributes, operations and relations | generate it from your finished code, with a tool such as pyreverse or a small script, and use it to review the structure (see [step 5](#step-5-user-interface)) | [Class diagram in PlantUML](https://plantuml.com/class-diagram), [pyreverse](https://pylint.readthedocs.io/en/stable/additional_tools/pyreverse/index.html) |
| **Security analysis** *(optional)* | tools that find unsafe code, and packages with known vulnerabilities | activate the security rules (`S`) of Ruff for your code, and run pip-audit on your packages, both in a workflow | [Ruff rules](https://docs.astral.sh/ruff/rules/), [pip-audit](https://pypi.org/project/pip-audit/) |
