# AGENTS.md

Rules for coding agents that work on this project. The students who own this project ("the user") are responsible for
everything in it, and must be able to explain it.

## The assignment

[`assignment.md`](assignment.md) describes the process to follow, the artefacts to produce, the folders to use and when a step
is finished. It is not repeated here. If this file contradicts the assignment, follow the assignment and tell the user. Do not
change the assignment, nor the informal specification `specs/specs-informal.md`.

- Before you start working, read section 1 of the assignment, the section of the current step, and the section of the appendix
  for that step. If you do not know which step the user is working on, ask.
- Work on the current step only, in small increments (section 1.3): do not produce the results of later steps in advance.
- If the user asks for something that contradicts the assignment, say so before you do it.
- Ask the user for their own ideas before you propose requirements, components or scenarios.
- If the specification or the requirements leave a question open, ask the user. Never decide silently.
- Explain what you did and why, so that the user can judge it. Say what you did not check.

## Never weaken a check to make it pass

When a check fails (test, scenario, contract, quality tool, type checker, workflow), find the cause and fix it there. Never
delete, skip or loosen a check, or add an exception to it, just to make it pass. If the check itself seems wrong, ask the user.
Report every check that was removed, loosened or disabled, with the reason, also in the commit message.

## Git and GitHub

- Never change `main` directly: work on a branch, and let the change reach `main` through a pull request (section 1.7).
- Ask the user before you commit, before you push, and before you open a pull request. Never merge a pull request.

## Improving this file

This file is only a starting point. Propose an improvement when:

- the user corrects you, or you make a mistake that a rule could have prevented;
- you need a rule or a convention to respect the assignment, and it is missing or unclear here;
- a step introduces a tool, a command, a check or a convention that you must know in later sessions;
- you discover another pitfall of Sismic, Nix or another tool.

Rules and conventions of the project belong in this file, not in your own memory, so that everyone and every agent follows the same
ones.

For every improvement:

1. Show the user the exact text that you want to add or change, and why. Keep it short, and refer to the assignment instead of
   repeating it.
2. Change this file only after the user has confirmed it, on a branch and through a pull request.
3. Never remove or weaken an existing rule, unless the user explicitly asks for it. Never propose it to make your own work easier.

## Environment (Nix)

`flake.nix` describes the environment, and `flake.lock` fixes all versions. It starts with only Python and Sismic.

- `nix develop` opens an interactive shell. To run one command, use `nix develop --command <command>`, for example
  `nix develop --command python --version`.
- Always run it from the main folder of the project: Python then finds the code with `import src.core...`.
- Never install what the project needs with `pip`, `uv`, `brew` or `apt`. Add it to `flake.nix`, in the step that needs it: Python packages next
  to `python.sismic` (such as `python.pytest`, `python.tkinter`), other programs in the list below them (such as `pkgs.ruff`,
  `pkgs.plantuml`). Look names up on https://search.nixos.org/packages.
- The shell also finds the programs installed on the computer itself. A tool that works may therefore still be missing in
  `flake.nix`, and fail on GitHub. Check with `nix develop --ignore-environment --command <command>`.
- Nix only sees the files that git knows: after creating a file that `flake.nix` uses, run `git add` on it. The warning that the
  git tree is dirty is harmless.
- Do not run `nix flake update` unless the user asks for it: it changes the versions of everything, including Python and Sismic.

## Sismic

The [documentation of Sismic](https://sismic.readthedocs.io) is the reference; do not rely on what you remember of it. The
following was checked with Sismic 1.7.0 and Python 3.14. When in doubt, try it out on a small statechart first.

**Code in statecharts**

- Functions cannot see the variables of the statechart. This holds for a `def` in the preamble, a `lambda`, and the part of a
  generator expression after its first `in`: `any(x == k for x in l)` fails with `name 'k' is not defined`. Use a list
  comprehension (`any([x == k for x in l])`), or pass the variables as parameters. A `def` in the preamble does not see the
  modules imported there either.
- Keep calculations out of the statechart. Write them as Python functions, with unit tests, and make them available when the
  statechart is executed: `Interpreter(statechart, initial_context={"parking_fee": parking_fee})`. If the preamble defines the
  same name, the preamble wins.
- Do not write `import math` in the preamble: every postcondition and invariant then fails with `cannot pickle 'module' object`. Write
  `from math import sqrt` instead.
- A variable created in the entry action of a state is visible everywhere. Define all variables in the preamble.
- Syntax errors in guards, actions and contracts are only found when that code is executed. A test must reach every transition.
- In YAML, a code text that contains `: ` (such as a `lambda` or a dictionary) must be in quotes or in a block (`|`).

**Events**

- An event that no transition accepts is ignored without any message, and so is an event with a misspelt name. Check
  automatically that every event that is sent also exists in the statechart that receives it.
- A statechart also receives the events that it sends itself, and handles them before the other waiting events. Do not use the
  same event name for what a component sends and what it receives.
- `a.bind(b)` passes the events of `a` on to `b`, but does not execute `b`: call `b.execute()` yourself. If components answer each
  other, execute them in turn until all events are handled.
- An event passes on its parameters without copying them: if the sender or the receiver changes a list, the other one sees the
  change. Send values that cannot be changed, such as a tuple.
- Do not call an event parameter `name` or `data`: Sismic uses these names itself.
- Two transitions that are possible for the same event in the same state cause a `NonDeterminismError`, also if only one of them has
  a guard. Give them guards that exclude each other, or a different `priority`.
- An inner state goes before the outer state that contains it: only one of their transitions for the same event is executed.

**Time**

- By default, the time of an interpreter stands still. Give all interpreters of the application the same `SimulatedClock`
  (`Interpreter(statechart, clock=clock)`), increase `clock.time`, and execute them after every increase.
- After a jump of 10 seconds, a transition with the guard `idle(1)` happens once, not ten times. Let the time advance in small,
  equal steps if a statechart counts them.
- `after(n)` counts from the moment the state was entered; `idle(n)` counts from the last transition of the state, also one without
  target. An ignored event does not restart `idle`.
- A transition with only the guard `after(n)` and no target remains possible, and makes `execute()` run forever.

**Executing and contracts**

- An interpreter has no active state before the first call to `execute()`.
- `execute()` handles all waiting events, `execute_once()` only one step.
- In contracts, `__old__.x` is the earlier value of `x`, and `sent('e')` and `received('e')` tell which events occurred. `sent` and
  `received` do not exist in guards and actions.
- `__old__` contains shallow copies: if an action changes a list inside another list (`grid[0][0] = 1`), `__old__.grid` changes
  along with it, and the contract compares the new value with itself. Let the action build a new value instead of changing the
  existing one.
- The variables of an interpreter can be changed from outside (`interpreter.context`). Never do this in the application; in a test,
  it is useful to violate a contract on purpose.

**Scenarios with `sismic-bdd`**

- Every scenario needs at least one *When* step before its first *Then* step. Use "When I do nothing" if there is no action.
- The provided *Then* steps about events and entered states only look at the *When* steps just before them, not at the *Given* steps.
- `sismic-bdd` creates and executes only the one statechart given on the command line. Your own step definitions must create the
  other components, connect them, and execute them.
- The provided steps, such as "When I send event ...", mention events and states. The assignment asks for scenarios about what the
  user does and observes: write your own steps for them.
