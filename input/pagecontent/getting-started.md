This page is a short introduction for measure developers. It explains what the cqf-skills plugins
do, what you need to start, and what to ask an AI agent on your first day. No programming is needed
to follow it.

### What this is

**An AI agent** such as Claude Code can write and review CQL, build test cases and explain
publisher errors, working in the same folder as your IG. On its own, it answers from general
knowledge, which can be out of date or wrong in the details that matter for measures.

**The cqf-skills plugins** give the agent expert reference material to work from: the CQL
specification, FHIR and its implementation guides (US Core, US Quality Core, CRMI, CPG), the CMS
measure development guidance, the IG Publisher, the VS Code CQL extension and MADiE. Each is pinned
to a specific version, and the agent cites where each answer comes from.

**This IG** is a small worked example, built with those plugins. It is a clinical decision support
recommendation rather than a measure, but it uses the same building blocks as a measure IG: CQL
libraries, value sets, test patients and the IG Publisher.

### What you need

| What | Who sets it up |
| --- | --- |
| VS Code with the Claude Code extension | Once per computer, usually with your IT team |
| Java 17 or later, to run CQL | Once per computer |
| A copy of the IG's repository | Once per IG |
| The cqf-skills plugins, installed for the repository | Once per IG: see [Developing This IG](skills.html#setting-up) |
{: .grid}

Once this is in place, you work by typing requests in plain language.

### Your first session

1. **Open the IG's folder** in VS Code, and open the Claude Code panel.
2. **Ask for a tour.** *"Explain what this IG contains and how its pieces fit together."*
3. **Run the tests.** *"Run the test cases and tell me whether any fail."* The agent runs every test
   patient through the CQL and reports what it found.
4. **Make a small change.** *"Add a test patient whose diabetes is active but who had an HbA1c test
   last month, and check that the recommendation doesn't apply."*
5. **Review it.** Ask *"What did you change, and why?"*, then look at the changed files yourself.

### Things measure developers can ask

| You want to | Ask the agent |
| --- | --- |
| Understand a measure's logic | *"Explain the Denominator Exclusions of this measure in plain language."* |
| Write logic the recommended way | *"Write a definition for an encounter during the measurement period, following the CMS measure development patterns."* |
| Check a library | *"Review this library against the CMS measure development style guide and the US Quality Core profiles."* |
| Build test patients | *"Create test cases for each population, including near misses that should not count."* |
| Move test cases to or from MADiE | *"Check these test cases before I import them into MADiE."* |
| Find out why a patient's result is wrong | *"Why is this patient not in the Numerator?"* |
| Understand a build report | *"Build the IG and explain every error in the QA report."* |
{: .grid}

The plugins this IG installs already include the measure skills (CMS measure development,
US Quality Core and MADiE). This IG doesn't use them, because it isn't a measure.

### Checking the agent's work

The agent speeds up the work; you remain responsible for it.

- **Tests are the safety net.** Every change should come with test patients that show it works,
  and the agent can run them. See [Testing](testing.html).
- **Ask for sources.** The skills cite the specification, guide or source code behind each answer.
  If an answer has no source, ask for one.
- **Read the build report.** The IG Publisher's QA report lists every problem it found. This IG keeps
  its one known error in a list, with the reason, so anything new stands out. See
  [Maintaining This IG](maintenance.html).

### Where to go next

- [Developing This IG With CQF Skills](skills.html): setup, and which skill helped with each step.
- [HbA1c Monitoring Recommendation](recommendation.html): the example content.
- [Testing](testing.html): how the test patients and the test library work.
