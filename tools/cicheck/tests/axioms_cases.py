"""Self-test cases for the kernel axiom verifier (tools/cicheck/axioms.py) and issue #54 sorryAx/apply?/stop rules."""
import argparse, contextlib, io, subprocess
from unittest import mock

from .. import axioms, build as builder
from ..lean_rules import forbidden_lean


def fake_run(returncode=0, stdout="OK 1 10\n", stderr=""):
    """Build a fake subprocess runner returning a fixed CompletedProcess."""
    seen = []

    def run(cmd, **kw):
        seen.append(cmd)
        return subprocess.CompletedProcess(cmd, returncode, stdout, stderr)

    return run, seen


def static_cases(case):
    # issue #54 table: sorryAx and apply? fail static policy; stop as a variable/field name passes (0 false positives on main)
    case("axioms: @sorryAx False true fails forbidden_lean",
         forbidden_lean("theorem t : False := @sorryAx False true") != [])
    case("axioms: sorryAx _ true fails forbidden_lean",
         forbidden_lean("theorem t : False := sorryAx _ true") != [])
    case("axioms: by apply? fails forbidden_lean",
         forbidden_lean("theorem t : False := by apply?") != [])
    case("axioms: set_option warn.sorry false with sorry fails forbidden_lean",
         forbidden_lean("set_option warn.sorry false in\ntheorem t : False := by sorry") != [])
    case("axioms: stop used as a variable or field name passes forbidden_lean",
         forbidden_lean("structure S where\n  stop : Nat\ndef f (stop : Nat) : Nat := stop") == [])


def parser_cases(case):
    case("axioms: clean OK summary passes", axioms.parse_output(0, "OK 2 42\n", "") == [])
    bad = axioms.parse_output(1, "BAD Law.X t sorryAx\n", "")
    case("axioms: BAD sorryAx line fails with module and declaration",
         len(bad) == 1 and "Law.X: t uses forbidden axiom(s): sorryAx" in bad[0])
    bad_nd = axioms.parse_output(1, "BAD Law.X t Lean.ofReduceBool,Lean.trustCompiler\n", "")
    case("axioms: BAD native_decide axioms line fails",
         len(bad_nd) == 1 and "Lean.ofReduceBool" in bad_nd[0])
    case("axioms: non-zero exit without BAD line fails closed",
         len(axioms.parse_output(1, "", "importModules failed")) == 1)
    case("axioms: exit 0 without OK summary fails closed",
         len(axioms.parse_output(0, "", "")) == 1)
    case("axioms: malformed BAD line fails closed",
         len(axioms.parse_output(1, "BAD broken\n", "")) == 1)


def runner_cases(case):
    expanded = axioms.expand_targets(["Law", "Law.Acts.A.P001", "Law.Common"],
                                     law_fn=lambda: ["Law.Common", "Law.IRS.Tabela"])
    case("axioms: expand_targets expands Law into submodules without duplicates",
         expanded == ["Law", "Law.Common", "Law.IRS.Tabela", "Law.Acts.A.P001"])

    run, seen = fake_run(0, "OK 2 5\n", "")
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        ok = axioms.check_axioms(["M1", "M2", "M3"], chunk_size=2, runner=run, law_fn=list)
    case("axioms: check_axioms chunks large target lists and passes when all chunks are OK",
         ok and len(seen) == 2 and seen[0][-2:] == ["M1", "M2"] and seen[1][-1:] == ["M3"])

    run_bad, _ = fake_run(1, "BAD Law.Acts.SyncMod t sorryAx\n", "")
    out_bad = io.StringIO()
    with contextlib.redirect_stdout(out_bad):
        ok_bad = axioms.check_axioms(["Law.Acts.SyncMod"], runner=run_bad, law_fn=list)
    case("axioms: check_axioms fails when a sync-exempt module uses sorryAx",
         (not ok_bad) and "FAIL Law.Acts.SyncMod: t uses forbidden axiom(s): sorryAx" in out_bad.getvalue())


def build_integration_cases(case):
    # build() must run check_axioms on sync-exempt modules even when check_built passes (warn.sorry false)
    args = argparse.Namespace(build=True, build_all=False, base="origin/main", upstream="refs/upstream/main",
                              pr_head=("dcosta500", "sync/test", "dcosta500/pt_lean"))
    out = io.StringIO()
    with (mock.patch.object(builder, "lean_targets", return_value=(["Law.Acts.Sync.P001"], ["Law/Acts/Sync/P001.lean"], [])),
          mock.patch.object(builder, "touched_modules", return_value=["Law/Acts/Sync/P001.lean"]),
          mock.patch.object(builder, "dependents", return_value=[]),
          mock.patch.object(builder, "upstream_modules", return_value={"Law/Acts/Sync/P001.lean"}),
          mock.patch.object(builder.subprocess, "run", return_value=subprocess.CompletedProcess([], 0)),
          mock.patch.object(builder, "check_built", return_value=True),
          mock.patch.object(builder, "check_axioms", return_value=False) as chk,
          mock.patch.object(builder, "compile_modules", return_value=({}, [])),
          contextlib.redirect_stdout(out)):
        status = builder.build(args)
    case("axioms: build() fails a sync PR when check_axioms rejects an exempt module",
         status == 1 and chk.called and chk.call_args[0][0] == ["Law.Acts.Sync.P001"])


def all_cases(case):
    for group in (static_cases, parser_cases, runner_cases, build_integration_cases):
        group(case)
