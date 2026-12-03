A content IG changes for three reasons: its content changes, its dependencies release new
versions, and its tools (the IG Publisher, the template, the CQL translator and engine) change
behaviour. This page lists the checks that catch each, and the problems found while building this
IG, with their evidence.

### Checks

Run these from the repository root before pushing. Every push is also built by the FHIR
auto-builder (see [Continuous build](#continuous-build)), but it only builds: it doesn't run these
checks or the CQL tests. The tests run through cql-mcp, from the agent or VS Code (see
[Testing](testing.html#running-the-tests)), so run them before pushing a change to the CQL or the
test cases.

| Check | Command | Catches |
| --- | --- | --- |
| Build | `java -jar input-cache/publisher.jar -ig . -tx n/a` | Everything below starts from a build |
| QA errors | `python scripts/check_qa.py` | Any error in `output/qa.txt` not listed, with its reason, in `scripts/known-qa-errors.txt`. The publisher itself exits 0 when QA has errors, and an error in `ignoreWarnings.txt` is still an error |
| Library Reference | `python scripts/gen_library_reference.py scripts/reference-config.json --root . --check` | A reference page that no longer matches the CQL or the pages |
{: .grid}

Build locally with a pinned publisher, 3.0.9, downloaded into `input-cache/`: a local build then
doesn't change with the day it's run. The template is pinned in `ig.ini` (`cqf.fhir.template#2.0.0`).

### Continuous build

The [FHIR auto-builder](https://github.com/FHIR/auto-ig-builder) builds every push to a public GitHub
repository that has its GitHub App or webhook enabled, and publishes the result:

| Branch | Published at |
| --- | --- |
| `main` | <https://build.fhir.org/ig/cqframework/cqf-skills-demo/> |
| any other | `https://build.fhir.org/ig/cqframework/cqf-skills-demo/branches/<branch>/` |
{: .grid}

Each build's log is `build.log` in the same folder (`failure/build.log` when the build failed), and
results are announced in the `committers/notification` stream on chat.fhir.org, topic `ig-build`.
Branch names may use only letters, digits and `. _ + , -`: a `/` doesn't work.

The auto-builder chooses its own publisher version, and builds with the terminology server rather than
`-tx n/a`, so its `qa.txt` can differ from a local build's; the version is at the top of its
`qa.txt`. On it, the template's scripts run only for a released version of a trusted template, which
`cqf.fhir.template#2.0.0` is (skill: `ig-publisher`). After a build, compare its error count with
`scripts/known-qa-errors.txt`.

### When something changes

| Change | What to do | Skill |
| --- | --- | --- |
| A `.cql` file | Run the tests with cql-mcp, regenerate the Library Reference, rebuild and read the CQL messages in `qa.txt` | `cql`, `vscode-cql`, `library-reference`, `ig-publisher` |
| A page that discusses the libraries | Regenerate the Library Reference | `library-reference` |
| A new IG Publisher release | Ask which pinned claims the release touches, download it into `input-cache/`, rebuild, and compare `qa.json`'s counts (including `suppressed-*`) with the previous build: a reworded message can stop matching an `ignoreWarnings.txt` line | `ig-publisher` |
| A new CRMI or CPG release | Rebuild the knowledge base and check each artifact against the profiles it claims | `crmi`, `cpg` |
| A new Quality Measure IG release | Check the Measure against the `cqm-` profiles it claims, and rebuild. No skill covers this IG yet, so read its profiles in the package | |
| A new clinical-reasoning release | Run `scripts/apply.sh` on the cases in [What $apply returns](recommendation.html#what-apply-returns), and compare | `plan-definition` |
{: .grid}

### Known publisher issues

Found while building this IG with IG Publisher 3.0.9, and checked against its source at tag `3.0.9`
(`org.hl7.fhir.publisher.core/src/main/java/org/hl7/fhir/igtools/publisher/CqlSubSystem.java`).

**A canonical containing "example" gets no effective data requirements.** For a PlanDefinition,
ActivityDefinition, Measure or Questionnaire with one library, the publisher computes effective data
requirements from the compiled CQL, unless the library canonical is an example. Its test is
`canonical.contains("example")` (`CqlSubSystem.java:235-238`, called at `:1425`), and it skips
without any message. With this IG's first canonical, `http://example.org/fhir/...`, the
PlanDefinition had no data requirements and its narrative's logic links were broken. The IG now
uses `http://fhir.org/guides/cqf/skills-demo`.

**A versioned library canonical isn't matched.** The publisher finds the library by
`Utilities.tail(canonical)`, the text after the last `/` (`CqlSubSystem.java:1429`), and compares it
with the CQL library name, so `.../Library/DiabetesHbA1cMonitoring|0.1.0` doesn't match
(*by code read*). The PlanDefinition's `library` is therefore unversioned. Separately, the template's
PlanDefinition narrative builds its logic anchors from the canonical with any version left in.

**The effective data requirements name an unresolvable FHIRHelpers.** For an IG that depends on
`hl7.fhir.uv.cql` 2.0.0, the publisher rewrites the FHIR-ModelInfo dependency to the `uv/cql` URL
but leaves FHIRHelpers as `http://hl7.org/fhir/Library/FHIRHelpers|4.0.1`, the translator's built-in
canonical (`CqlSubSystem.java:1552-1573`; the CQF Common branch just before it rewrites both). That
is a QA error for each artifact with effective data requirements (the PlanDefinition and the Measure)
that the IG can't fix, and `ignoreWarnings.txt` can't suppress it. It is listed once in
`scripts/known-qa-errors.txt`, which matches both.

**The published Libraries don't declare their FHIR-ModelInfo and FHIRHelpers dependencies.** Using
CQL With FHIR requires a `depends-on` related artifact for each `using` and `include` (4.5). The
publisher replaces a Library's `depends-on` entries with what the translator reports, and the
published DiabetesHbA1cMonitoring lists only DemoCommon and its value sets (observed).

**Other things to know.** The CQF template's footer links to `license.html`, so the IG needs a
License page. The publisher writes `Requirements-fromNarrative.json` into the IG's root on every
build; it's in `.gitignore`. Moving the canonical off `example.org` turned the value sets' "should
have an OID" message into an error, so the IG sets `auto-oid-root` (a UUID-based `2.25` OID, which
needs no registration), and the publisher records the assignments in `input/oids.ini`.

### Backlog

- Namespace the CQL libraries (Using CQL With FHIR 2.4 says a namespace SHOULD be used).
- Report the three publisher issues above upstream, and remove the known error when one is fixed:
  `check_qa.py` says when a known error no longer occurs.
