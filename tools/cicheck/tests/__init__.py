"""Self-test cases of the checker (ci_check.py --self-test): each group is a function that gives its (name, ok) pairs, in
order, to the case function of self_test."""


def each(case, sources, name, test):
    """One case per source: name(src) and test(src), in the order of sources."""
    for src in sources:
        case(name(src), test(src))


def run(case, groups):
    for group in groups:
        group(case)
