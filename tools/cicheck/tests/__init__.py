"""Self-test cases of the checker (ci_check.py --self-test): each group is a function that gives its (name, ok) pairs, in
order, to the case function of self_test."""


def each(case, sources, name, test):
    """One case per source: name(src) and test(src), in the order of sources."""
    for src in sources:
        case(name(src), test(src))


def run(case, groups):
    for group in groups:
        group(case)


def self_test():
    from . import (axioms_cases, base_cases, corpus_cases, dependents_cases, files_cases, findings_cases, lean_cases,
                   paths_cases, pr_cases, sources_cases, style_cases, sync_cases, warnings_cases)
    results = []

    def case(name, ok):
        results.append(ok)
        print("PASS" if ok else "FAIL", name)

    run(case, (files_cases.scope_cases, pr_cases.gate_cases, pr_cases.dco_cases, lean_cases.all_cases, files_cases.content_cases,
               pr_cases.settings_cases, pr_cases.settings_more_cases, pr_cases.human_cases, pr_cases.cap_cases, sync_cases.all_cases,
               sources_cases.api_cases, pr_cases.agent_cases, pr_cases.dependabot_cases, pr_cases.notation_cases,
               files_cases.binary_cases, files_cases.mode_cases, sources_cases.head_modes_cases, files_cases.clash_cases,
               warnings_cases.all_cases, style_cases.all_cases, pr_cases.style_check_cases,
               paths_cases.all_cases, pr_cases.sensitive_cases, base_cases.all_cases, findings_cases.all_cases,
               dependents_cases.all_cases, corpus_cases.all_cases, axioms_cases.all_cases))
    print(f"{sum(results)} of {len(results)} cases passed")
    return 0 if all(results) else 1
