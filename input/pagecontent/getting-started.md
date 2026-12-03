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

**This IG** is a small worked example, built with those plugins. It contains an example measure,
[Adults With Diabetes: HbA1c Testing](measure.html): the percentage of adults with diabetes who had
an HbA1c test during the year. Alongside it is a clinical decision support rule that reminds
clinicians when a patient is due that test. The measure and the rule share their CQL, value sets and
test patients, so you can see how quality measurement and decision support fit together.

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
4. **Make a small change.** *"Add a test patient with active diabetes who had an HbA1c test last
   month, and check that they are in the measure's numerator."*
5. **Review it.** Ask *"What did you change, and why?"*, then look at the changed files yourself.

### Things measure developers can ask

| You want to | Ask the agent |
| --- | --- |
| Understand a measure's logic | *"Explain the Numerator of this measure in plain language."* |
| Write logic the recommended way | *"Write a definition for an encounter during the measurement period, following the CMS measure development patterns."* |
| Check a library | *"Review this library against the CMS measure development style guide and the US Quality Core profiles."* |
| Build test patients | *"Create test cases for each population, including near misses that should not count."* |
| Move test cases to or from MADiE | *"Check these test cases before I import them into MADiE."* |
| Find out why a patient's result is wrong | *"Why is this patient not in the Numerator?"* |
| Understand a build report | *"Build the IG and explain every error in the QA report."* |
{: .grid}

You can try the first, fourth and sixth requests on this IG's [example measure](measure.html): for
instance, ask why the `due-no-hba1c` test patient is not in the Numerator. The example is written
against base FHIR, so it doesn't use the plugins' skills for US measures (CMS measure development,
US Quality Core and MADiE); those are for your own measures.

### Checking the agent's work

The agent speeds up the work; you remain responsible for it.

- **Tests are the safety net.** Every change should come with test patients that show it works,
  and the agent can run them. See [Testing](testing.html).
- **Ask for sources.** The skills cite the specification, guide or source code behind each answer.
  If an answer has no source, ask for one.
- **Read the build report.** The IG Publisher's QA report lists every problem it found. This IG keeps
  its one known problem in a list, with the reason, so anything new stands out. See
  [Maintaining This IG](maintenance.html).

### Where to go next

- [Developing This IG With CQF Skills](skills.html): setup, and which skill helped with each step.
- [HbA1c Testing Measure](measure.html): the example measure, its populations, and its results for
  each test patient.
- [HbA1c Monitoring Recommendation](recommendation.html): the decision support rule the measure
  complements.
- [Testing](testing.html): how the test patients and the test library work.
