# Test Reporting Inventory

## Scope

This document indexes every result-producing script under `tests/`. It fixes
the suite boundaries, stable identity membership, STEP ownership, and
conditional-result mappings preserved by the shared reporter.

Current expected check and STEP counts are maintained only in
[`reporting-counts.csv`](reporting-counts.csv). Each suite compares its real
closed catalog with that CSV before environment preflight.

## Suite Inventory

| Suite | Script | Scope | Runner | Category | Inventory |
| --- | --- | --- | --- | --- | --- |
| container-lifecycle | test-container-lifecycle.bash | container | source or installed | lifecycle-behavior | CONTAINER_LIFECYCLE_INVENTORY.md |
| error-handling | test-error-handling.bash | none | source | error-contract | ERROR_HANDLING_INVENTORY.md |
| list-states | test-list-states.bash | local or system | source or installed | lifecycle-behavior | [LIST_STATES_INVENTORY.md](LIST_STATES_INVENTORY.md) |
| local-lifecycle | test-local-lifecycle.bash | local | source or installed | lifecycle-behavior | LOCAL_LIFECYCLE_INVENTORY.md |
| source-regression | test-source-regression.bash | system | source | source-regression | SOURCE_REGRESSION_INVENTORY.md |
| system-infra | test-system-infra.bash | system | none | installed-conformance | SYSTEM_INFRA_INVENTORY.md |
| system-lifecycle | test-system-lifecycle.bash | system | source or installed | lifecycle-behavior | SYSTEM_LIFECYCLE_INVENTORY.md |

`run-all-tests.bash` is a collector and dispatcher. It owns no product check ID
and must not create a terminal state for a suite check. It accepts only a
complete machine-record file validated against the producer exit status and
keeps child human output outside that validation boundary.

`run-sudoers-boundary-series.bash` is the mutation series of step S06 of the
system-infra suite. It runs that suite in disposable containers, reads its
machine records and query records, and reports one verdict for each run of
`fixtures/sudoers-boundary-mutations.txt`. It owns no product check ID and
emits no shared `TEST`/`STEP`/`SUITE` record.

`run-environment-file-series.bash` is the mutation series of steps S35 and S38
of the system lifecycle suite. It installs changed copies of the tree on a
disposable host, reads the machine records of the suite, and reports one
verdict for each row. It owns no product check ID and emits no shared record.

`run-service-account-series.bash` is the mutation series of step S39 of the
system lifecycle suite, of the ACL checks of S02 of the infrastructure suite,
and of the checks of S16, S19 and S22 of the source regression suite that
concern the service account; its rows A1 to A4 prove the checks of step S28
of that suite. It changes a copy of the tree or an ACL entry of a
disposable host, reads the machine records of one suite for each row, and
reports one verdict. It owns no product check ID and emits no shared record.

Each of these drivers and `run-container-conf-series.bash` also accepts
`--check-rows`: it applies every row that changes the tree to a copy of the
tree, or builds the policy file of every run in the sudoers boundary driver,
runs no suite, and prints one line `ROWS series=<name> applied=<n> host=<k>`.
`<n>` is the number of rows that applied, and `<k>` the number of rows that
change an installed host, which the option counts and does not check. Step
S28 of the source regression suite reads that line.

## Fixed-Vector Rules

Standalone installation boundary regressions in `test-install-boundaries.bash`
report per-case assertion totals and native CLI evidence as described in
`tests/README.md`. They do not emit shared `TEST`/`STEP`/`SUITE` records and
are outside the suite counts in `reporting-counts.csv`.

- Every suite declares its complete ordered identity set before the first
  environment probe or behavior check.
- Source and installed lifecycle runs share identities; runner records origin.
- OS-specific and permission-specific branches retain their identities and
  close them through explicit prerequisite or applicability states.
- A required missing artifact fails its own identity and skips its dependents.
- An unexpected abort closes all remaining identities as SCRIPT_ERROR.
- Human and machine output use the same ledger and the same registered catalog.

## Method and Category Boundary

The former error-handling S12 checks and eight S13 checks have an accepted
destination at local-lifecycle S35; one duplicate S13 check is removed. Twelve
S14 through S16 source contracts have accepted destinations at
source-regression S15 through S17. S18 has an accepted real-path destination
at local-lifecycle S35. S20 has an accepted destination at source-regression
S18. S22 through S34 have accepted destinations at source-regression S19
through S21. Two S34 behavior checks duplicate real softIoc coverage in
local-lifecycle S30 and are removed. No accepted catalog check uses a
hand-built reproduction. M7 adds eleven source-regression S22 checks that execute
the shipped full setup in a private mount namespace. S24 executes the staged
setup path with real sudo, and S25 executes the push driver with only SSH
transport replaced by a local outer-boundary helper.

## Completeness Conditions

Step 1 is complete when every source assertion and conditional result branch
has one mapping, each real suite catalog matches its `reporting-counts.csv`
row, and no moved S07-S14 source-regression identity remains in system-infra.


## Shared Startup Extension

Local S41 and System S36 share the original generated IOC catalog. The native
severity extension contributes 82 checks per suite, and the outer filesystem
log inputs contribute 70. The lifecycle inventories define their identities
and evidence boundaries; the runtime catalog and `reporting-counts.csv` remain
the count authority. New regression checks intentionally fail when the same
test tree selects the unchanged baseline executable. Those baseline results
are distinct from candidate acceptance and from a complete Gate verdict.
