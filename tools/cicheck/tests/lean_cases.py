"""Self-test cases of the Lean rules (tools/cicheck/lean_rules.py, lexer.py): sources with the expected verdict, as data,
and the groups that give each verdict to the case function of cicheck.tests.self_test."""
import itertools
import re

from . import each, run
from ..lean_rules import CONFIG_FIELDS, INIT_PARTS, NAMED_ARGS, SUM_NAMES, TOKEN, forbidden_lean, new_decls
from ..lexer import ID_REST

# Lean: what runs at compile time or hides what does
TYPICAL = ("import Law.Common\nimport Gen.X\n\n/-! module -/\nnamespace Foo\nopen Classical in\nstructure S where\n  a : Nat\n"
           "  deriving Repr\n\ndef xs : List Nat := [\n  1,\n  2\n]\n\ndef doc : String := \"\nArtigo 1\ntext\"\n"
           "set_option maxRecDepth 2000 in\n@[simp] theorem t : True := trivial\nlocal notation \"ε\" => 0\n"
           "infixr:25 \" ⊕⊕ \" => Nat.add\nprivate theorem p : True := trivial\nnoncomputable def n : Nat := 0\n"
           "def «Transferências correntes» := 1\nderiving instance Repr for S\nend Foo\n")

FAILS = (
    "import «Lean»\nopen Lean Meta Simp\ndef foo (n : Nat) : Nat := n\nsimproc [simp] boom (foo _) := fun _ => do\n"
    "  «IO».println \"RAN\"\n  return .continue\nexample : foo 1 = 1 := by simp",
    "def s : String := \"{ /- \"\n#eval IO.println \"RAN3\"\ndef t : String := \"-/ }\"", "dbg_trace \"x\"",
    "def s := s!\"a\"", "def s := f!\"a\"", "def c := 'a's!\"x\"", "def s := m! \"a\"", "def s := Macro.trace[x] \"a\"",
    "def foo := 1 simproc [simp] boom (foo _) := fun _ => 1", "def a := 1 run_cmd foo", "def a := 1initialize x : Nat := 1",
    "def a := 1 open IO", "#guard true", "/- c -/ #eval 1", "example : True := by_elab pure ()",
    "def a : Nat := unsafeCast (1 : Nat)", "macro \"t\" : tactic => `(tactic| exact $(dbgTrace \"x\" fun _ => 1))", "export IO (println)", "opaque f : Nat", "import Init", "import Law.«X»",
    "import Law.Common Lean", "prelude", "module", "set_option trace.Meta true", "foo bar", "def f := 1\n(foo)\n.x",
    "def f := IO.println \"x\"", "#eval 1 + 1", "syntax \"foo\" : term", "theorem t : True := sorry", "-- note\n#eval 1",
    "def s := \"--\"; #eval 1", "def s := \"/-\"\n#eval 1\ndef t := \"-/\"", "/- a /- b -/ #eval 1 -/ #eval 2",
    "import Lean", "import Lean.Elab.Command", "run_cmd foo", "@[extern \"c\"] def f := 1",
    "@[inline, extern \"c\"] def f := 1", "initialize x : IO.Ref Nat <- IO.mkRef 0", "elab \"foo\" : term => pure x",
    "axiom a : False", "unsafe def f := 1", "set_option maxHeartbeats 0 in\nexample := rfl", "def c := '\"'\n#eval 1",
    "def «--» := 1; #eval IO.println \"x\"", "def «/-» := 1\n#eval 1\ndef «-/» := 2", "def «\"» := 1\n#eval 1",
    "def «'» := 1\n#eval 1", "def «x» := 1\n#eval 1", "def «x» := 1; sorry", "def «a b» := 1\n  initialize x := 1",
    "attribute [extern \"c\"] f", "attribute  [ inline, extern ] f", "attribute [local simp, extern \"c\"] f",
    "open IO in\ndef foo : IO Unit := do let _ ← Process.output {cmd := \"sh\"}\n@[init foo] opaque bar : Unit",
    "attribute [init foo] bar", "def f : Nat := (unsafeBaseIO (pure 1))", "@[simp, builtin_init x] def f := 1",
    "@[implemented_by g] def f := 1", "@[csimp] theorem t : f = g := rfl", "attribute [instance] foo",
    "@[reducible, macro x] def f := 1", "@[simp, simp [x], extern \"c\"] def f := 1", "@[] def f := 1",
    "import Lake", "import Lake.DSL", "def «x := 1\n#eval 1", "def s := \"abc\n#eval 1", "def s := r#\"abc\n#eval 1",
    "/- #eval 1", "def «a := 1", "def s := 'ab'", "def x := 1 ''",
    "notation \"q\\\"\" => 1\ndef x := q\" #eval 1",
    "macro \"boom\" : command => do let t ← `((2 + 2 : Nat)); pure ⟨Lean.Syntax.node Lean.SourceInfo.none `Lean.Parser.Command.eval"
    " #[Lean.mkAtom (\"#ev\" ++ \"al\"), t.raw]⟩\nboom", "macro \"x\" : tactic => do skip", "macro \"x\" : term => `(1)",
    "macro_rules\n  | `(x) => `(y)", "macro \"x\" : tactic => `(tactic| skip) <|> pure (Lean.mkIdent `x)",
    "macro \"x\" : tactic =>\n  `(tactic| exact $(Lean.quote 1))", "macro \"x\" : tactic => `(tactic| exact t.raw)",
    "macro \"x\" v:term : command => `(tactic| skip)", "macro \"x\" v:foo : tactic => `(tactic| skip)",
    "open Lean in macro \"x\" : tactic => `(tactic| skip)", "@[macro foo] def f := 1", "notation \"x\" => Lean.mkAtom",
    "infixl:65 \" +++ \" => Syntax.mk",
    'def s : String := include_str "x"', 'def s := include_bytes "x"', 'def s := «include_str» "x"',
    'theorem t : True := by decide (config := { kernel := true, x := System.FilePath.mk "a" })',
    'theorem t : True := by decide\n  (config := { kernel := true })', 'theorem t : True := by simp ( config:= {})',
    'def x := timeit "a" (pure ())', 'def x := allocprof "a" (pure ())', 'def x := panic! "x"',
    'def x := Lean.Elab.evalExpr', 'def x := System.FilePath.mk "a"', 'open System in\ndef x := 1',
    'theorem t : True := by simp +foo', 'theorem t : True := by decide +kernel +foo',
    'theorem t : True := by decide +native', 'theorem t : True := by omega +x',
    'theorem t : True := by\n  simp_all?\n    +arith\n  trivial', 'theorem t : True := by simp +«x y»',
    'theorem t : True := by decide (kernel := true)', 'theorem t : True := by simp (maxSteps := 10) [h]',
    'theorem t : True := by omega (splitDisjunctions := false)', 'theorem t : True := by norm_num1 +foo',
    'theorem t : True := by simp +«foo»', 'theorem t : True := by simp + «foo»',
    'theorem t : True := by simp (maxSteps := 10)', 'theorem t : True := by grind (splits := x)',
    'theorem t : True := by grind (splits := 0x10)', 'theorem t : True := by grind (splits := 1 + 1)',
    'theorem t : True := by grind (splits := 200) (maxSteps := 5)', 'theorem t : True := by grind (splits := 200) +foo',
    'theorem t : True := by decide +kernel (zeta := true)', 'theorem t : True := by simp?! (x := 1)',
    'theorem t : True := by simp_arith! +foo', 'theorem t : True := by decide(kernel := true)',
    'theorem t : True := by decide+foo', 'theorem t : True := by grind? (ematch := 1)',
    'theorem t : True := by mvcgen +foo', 'theorem t : True := by try? +foo',
    'set_option maxHeartbeats 00 in\nexample := rfl', 'set_option maxHeartbeats 0x0 in\nexample := rfl',
    'set_option maxHeartbeats 0b0 in\nexample := rfl', 'set_option maxHeartbeats 0_0 in\nexample := rfl',
    'set_option maxRecDepth 0 in\nexample := rfl', 'set_option maxRecDepth 0400 in\nexample := rfl',
    'set_option maxRecDepth 1e3 in\nexample := rfl', 'set_option maxHeartbeats\nexample := rfl',
    'theorem t : x := by\n  .decide (kernel := (panic "x" : Bool))', 'theorem t : x := by\n  .simp (maxSteps := 1)',
    'theorem t : x := by · .decide +foo', 'theorem t : x := by grind on_failure x',
    # gate of round 8, 1-4 (text only): an atom, a ' or a letter-like character before the item, autoParam
    'theorem t : x := by simp? ! (maxSteps := (panic "RAN" : Nat))', 'theorem t : x := by simpa ? (x := (panic "RAN" : Nat))',
    'theorem t : x := by decide (disch\' := 1) (kernel := (panic "RAN" : Bool))',
    'theorem t : x := by decide (disch! := 1) (kernel := (panic "RAN" : Bool))',
    'theorem t : x := by decide +kernel! (kernel := (panic "RAN" : Bool))',
    'theorem t : x := by decide (№ := 1) (kernel := (panic "RAN" : Bool))',
    'theorem t : x := by decide (disch.x := 1) (kernel := (panic "RAN" : Bool))',
    'theorem t : x := by decide (discharger := 1) (kernel := (panic "RAN" : Bool))',
    'theorem t : x := by decide+native', 'theorem t : x := by decide +kernel+native', 'theorem t : x := by decide + «native»',
    'theorem t : x := by decide +«native»', 'theorem t : x := by decide +native!', 'theorem t : x := by decide +h', 'theorem t : x := by decide+h', 'theorem t : x := by decide+c', 'def x := a+h', 'def x := a+bb',
    'theorem t : x := by decide (a.«b» := 1)', 'theorem t : x := by decide («a».b := 1)', 'theorem t : x := by decide (a. b := 1)',
    'theorem t : x := by decide ( a .b := 1)', 'theorem t : x := by decide («have» := 1)', 'theorem t : x := by decide («x y» := 1)',
    'theorem t : x := by decide (kernel := true)', 'theorem t : x := by simp (disch := decide) [f]',
    'theorem t : x := by simp (disch := omega; decide) [f]', 'theorem t : x := by simp (disch := omega)\' [f]',
    'theorem t : x := by simp (disch := (panic "x" : Nat)) [f]', 'theorem t : x := by simp (discharger := omega) [f]',
    'theorem t : x := by grind (splits := 200 + x)', 'theorem t : x := by grind (splits := 00)',
    # round 9 gate: a user instance of OfNat is what the interpreter finds for the 200 of (splits := 200)
    'instance : OfNat Nat 200 := ⟨(panic "RAN" : Nat)⟩\ntheorem t : True := by grind (splits := 200)',
    '@[instance] def x : OfNat Nat 200 := ⟨(panic "RAN" : Nat)⟩', 'def x : OfNat Nat 200 := ⟨1⟩', 'instance : «OfNat» Nat 200 := ⟨1⟩',
    'instance (priority := high) : OfNat Nat n := ⟨1⟩', 'def x := OfNat.ofNat 1', 'class C extends OfNat Nat 200',
    'def x := autoParam Nat c', 'def x := Syntax.missing', 'def x : Lean.Syntax := c', 'def x := Lean',
    'theorem t : x := by sleep 1000', 'theorem t : x := by sleep 0x10', 'theorem t : x := by sleep 0b1', 'theorem t : x := by sleep\n  0o7',
    'theorem t : x := by decide <;> sleep 5', 'set_option maxHeartbeats 4000001 in\nexample := rfl',
    'set_option maxRecDepth 200001 in\nexample := rfl', 'set_option maxHeartbeats 99999999999 in\nexample := rfl'
)

PASSES = (
    "/- #eval 1 -/\ndef f := 1", "/-- doc -/ def x := 1", "/- a -/ /- b -/ def x := 1", "def x := 1\n/- c\n-/ theorem t := 1", "-- syntax foo\ndef f := 1", "/-- IO.println sorry -/\ndef f := 1", "def elaborate := 1",
    "def initialized := 1", "def x := 1 -- sorry", "/- /- #eval 1 -/ sorry -/\ndef f := 1", "theorem t : True := trivial",
    "def f (x' : Nat) := x'", "def MonadIO.x := 1", "def «#eval» := 1", "def «IO.x» := 1", "def «import Lean» := 1",
    "/- «x -/\ndef f := 1", "attribute [simp] f", "def Lakes := 1", "@[simp] theorem t : True := trivial",
    "attribute [local simp] foo", "attribute [-simp] foo", "@[inherit_doc] def f := 1", "@[simp ←] theorem t : True := trivial",
    "@[simp, scoped inherit_doc] def f := 1", "def IOx := 1", "def myIO := 1", "def xs! := 1", "def s := \"a {b} c #eval 1\"",
    "def s := \"{ /- \"\ndef t := \"-/ }\"", "def f (x : Nat) := x' + 1\ndef c := 'a'\ndef d := '\\''",
    "def a := 1\nend", "end Foo", "def a := (open Classical in 1)", "set_option linter.constructorNameAsVariable false in\ndef a := 1",
    "def macroprudential := 1", "def isPrefixOf := 1", "def f (n : Nat) : Nat := f n\ntermination_by n",
    "def f (n : Nat) : Nat := f n\ntermination_by n\ndecreasing_by omega", "theorem t : 1 + 1 = 2 := by decide +kernel",
    "theorem t : 1 + 1 = 2 := by\n  simp <;> decide +revert", "theorem t : 1 + 1 = 2 := by simp +kernel [x] at h",
    "theorem t : 1 + 1 = 2 := by decide +kernel +revert", "include Foo", "def x := a+b-c", "def y := a + b - c", "def f (x : Int) := (-x) + -x",
    "theorem t (x : Int) : -x = -x := by omega", "def f := foo.decide -y", "def s := \"include_str System panic! (config := 1) +foo\"",
    "-- include_str System\ndef f := 1", "def Systems := 1", "def includes := 1", "theorem t : x = -y := by\n  rw [show -a = -a from rfl]",
    "set_option maxHeartbeats 400000 in\nexample := rfl", "set_option maxRecDepth 2000 in\nexample := rfl",
    "set_option maxHeartbeats 1 in\nexample := rfl",
    "theorem t : True := by grind (splits := 200)", "theorem t : True := by grind (splits := 0)",
    "theorem t : True := by exact f (n := 1)", "def x := f (n := 1) (m := 2)", "theorem t : True := by exact -x",
    # old verdicts that changed (round 9): `-x` has no rule (it only sets a Bool to false), and `+ x` with a space is not a config item
    "theorem t : True := by simp -zeta", "theorem t : True := by decide -kernel", "theorem t : True := by simp + foo",
    "def f (x : Int) := if x < 0 then -x else x", "def g (sleep : Bool) := if sleep then 1 else 0", "def x := a+b",
    "def x := n-1", "def x := x-y", "def x := 1+i + (n+1+i)", "def x := a+b", "def x := (a)+b+i", "theorem t : True := by decide +kernel", "theorem t : True := by decide +revert",
    "theorem t : True := by decide+kernel", "theorem t : True := by decide +kernel +revert",
    "theorem t : True := by simp (disch := omega) only [f]", "theorem t : True := by simp (disch :=\n  omega) [f]",
    "theorem t : x := by grind (splits := 200)", "def x := f (a := 1) (b := 2) (c := 3) (d := 4) (d1 := 1) (d2 := 2) (f := g)",
    "def x := f (j := 1) (k := 2) (l := 3) (m := 4) (n := 5) (n1 := 1) (n2 := 2) (p := 3) (rs := 1) (L := 1) (R := 2)",
    "theorem t : True := by (have := h; omega)", "theorem t : True := by exact (a := 1)", "def x := Nat.pow_lt_pow_left h (n := n) (by omega)",
    "def myOfNat := 1", "-- instance : OfNat Nat 200 := ⟨1⟩\ndef f := 1", 'def s := "OfNat Nat 200"', "def OfNats := 1",
    "def x := 1 + sleep", "def x := sleep + 1", "def x := f sleep (sleep + 1)", "def «sleep 1» := 1", "-- sleep 1\ndef f := 1",
    "def s := \"sleep 1000\"", "set_option maxHeartbeats 4000000 in\nexample := rfl", "set_option maxRecDepth 200000 in\nexample := rfl",
    "theorem t : True := by simp (disch := omega) only [f]", "theorem t : True := by simp (disch := omega) [f]",
    "theorem t : True := by simp +kernel (disch := omega) [f]", "def y := x.simp (n := 1)",
    "theorem t : True := by\n  decide +kernel\n  -- c\n  trivial", "def x := Nat.decide - y", "def x := simpa_x - y",
    "theorem t : True := by grind (splits := 200) +kernel",
    "def y := (f x).decide (n := 1)", "def y := x.simp (n := 1) [h]"
)

LEXER_FAILS = (
    'def t : True \\/-True := Or.inl trivial\n#eval 1\n-- -/', 'def x := a <-- b\n#eval 1', "def x := f 1'\"'\n-- \"", "def x := y.'\"'",
    "def x := !'\"'", 'def x := y.r"a\\" "#eval 1 --"', "def x := #check'\"'", "def x := y[0]'\"'", 'def x := f"a"', 'def x := a--b\n#eval 1',
    "def x := f 1'", "def x := '\\q'", '/-/- -/ #eval 1 -- -/', 'def y := 1 /--/ "\n-/ #eval 1\n-- "', 'def s := "\\q #eval 1"', 'def s := "\\xZZ"', "def x := 'a''b'", "def x := \"a\"'b'"
)

LEXER_READ = (
    "def x' := 1", "def f := 'a'", "def f := ('a', \"b\")", 'def f := g "a" ["b", "c"]', "def f := x' + y.z'\n  -- c\n/- d -/", "def f := !x' && ⟨h₂', 'b'⟩",
    'def f := r"a" ++ r#"b"#', "def f := '\\n'", 'def s := "a\\n\\x41\\u00e9\\\\"', 'def s := "a\\\n  b"', "def f := ⟨\"a\", 'b'⟩"
)

MIXFIX_LABEL = (
    'notation "q\\"" => 1', 'local notation "q--" => Nat', '@[simp] local notation "a" => 1',
    '/-- d -/\nscoped infixr:25 " x " => f', 'infixl:65 " + " => f', 'prefix:max "-" => f', 'postfix:max "!" => f',
    'infix " x " => f', 'private macro "x" : tactic => `(tactic| skip)', 'open Lean in\nnotation "q--" => 1',
    '@[inherit_doc]\nnotation "x" => 1', 'macro "foo" : tactic => `(tactic| omega)', 'macro "x" : tactic =>\n  `(tactic| skip)'
)

MIXFIX_FAILS = (
    'notation "q--" => 1\ndef x := q-- #eval (40 + 2 : Nat)', 'notation "q/-" => 1\ndef x := q/- #eval 1\n-/',
    'notation "q--" => 1', 'macro "x\\y" : tactic => `(tactic| skip)', 'infixl:65 " ' + "'" + ' " => f',
    'def x := 1 notation "q--" => 1', 'def x := 1 macro "q" : tactic => `(tactic| skip)', 'def x := 1 infixl:65 " + " => f',
    'def x := 1 prefix:max "-" => f', 'def x := 1 postfix:max "!" => f', 'def x := 1\n  notation "a" => 1',
    'local notation "Dia" => Nat\n  def x := 1 notation "a" => 1'
)

DBG_FAILS = (
    "def f (n : Nat) : Bool := dbgTrace \"RAN\" fun _ => n == 1\ntheorem t : f 1 = true := by decide +native",
    "def g : Bool := f 1\ntheorem t : g = true := Lean.ofReduceBool g true rfl", "def x := Lean.reduceBool f", "def x := Lean.reduceNat f",
    "def x := Lean.trustCompiler", "def x := dbgTraceIfShared \"a\" 1", "def x := dbgSleep 1 fun _ => 1",
    "def x := dbgStackTrace fun _ => 1", "def x := dbgTraceVal 1", "theorem t : f 1 = true := by decide +native"
)

BAD_ROOTS = "IO Lean System Lake EIO BaseIO ST Task".split()      # the namespaces of code that runs (ALWAYS_FAIL)

OPEN_FAILS = (
    "open Nat", "open scoped Nat", "open Nat (succ)", "open Nat hiding succ", "open Nat renaming succ → s",
    "open Nat in\ndef x := 1", "def x := (open Nat in 1)", "open Law.Lake", "open Law Law.Task.X",
    "namespace Nat\nend Nat\nopen Nat", "inductive Option where\n  | a\nopen Option", "open Foo", "open Date",
    "open Classical Date", "open Law Nat", "open «a b»", "open", "def x := (open)", "open Law; def x := 1",
    "open Law :=",
    "namespace ST\nnamespace Prim\nend Prim\nopen Prim", "namespace ST\nopen Law Prim",
    "namespace Task\nnamespace Priority\nend Priority\nopen Priority in\ndef x := 1",
    "open Law _root_.Std",
    "namespace _root_.Std\nend _root_.Std\nopen _root_.Std", "namespace Std\nnamespace Format\nend Format\nopen Format",
    "namespace Prim\nend Prim\ndef ST.zz := (open Prim in 1)",
    "open Law Order", "namespace Order\nend Order\nopen Order", "namespace Prim\nend Prim\nopen Prim",
    # the current namespace is never read: whatever sets it, a name like a component of Init fails
    "namespace Prim\nend Prim\nclass\nabbrev ST.C := Inhabited (let _ := (open Prim in @mkRef); Nat)",
    "namespace Law\nend Law\nclass\nabbrev ST.C := Inhabited (let _ := (open Law Prim in @mkRef); Nat)",
    "class\nabbrev Task.C := Inhabited (let _ := (open Priority in @Priority.default); Nat)\n"
    "namespace Priority\nend Priority",
    *[f"namespace Prim\nend Prim\n{d}" for d in (
        "private def ST.zz := (open Prim in 1)", "protected def ST.zz := (open Prim in 1)",
        "noncomputable def ST.zz := (open Prim in 1)", "@[simp] theorem ST.t : True := (open Prim in trivial)",
        "def\n  ST.zz := (open Prim in 1)")],
    # «...» that is not a simple name is the atom «x», which hides an Init component (GetElem?, get!): it fails
    "namespace Law\nend Law\nopen Law «GetElem?»", "namespace «GetElem?»\nend «GetElem?»\nopen «GetElem?»",
    "namespace Array\nnamespace «findIdx?»\nend «findIdx?»\nopen «findIdx?»\nend Array", "open «Law.Date»",
    "open «Prim»", "open «x y»", "open Law.«GetElem?».x", "open «GetElem?» in\ndef x := 1",
    "def x := (open Law «get!» in 1)",
    # the lexer reads a simple «in», «hiding», «renaming» or «scoped» as the keyword of open: forbidden in «»
    "namespace Law\nend Law\nnamespace «in»\nend «in»\ndef ST.zz := (open Law «in» Prim in @mkRef)",
    "open Law «hiding» Prim", "open Law «renaming» Prim", "open «scoped» Prim", "open Law «in»", "def «in» := 1",
    "open scoped", "open scoped in\ndef x := 1", "open Law )", "open Classical.Foo",
    *[f"open {x}" for x in BAD_ROOTS], *[f"open Law {x}" for x in BAD_ROOTS],
    *[f"def a := (open {x} in 1)" for x in BAD_ROOTS]
)

OPEN_PASSES = (
    "open Law", "open Law.Prazos (addMonths)", "open Law.Prazos (addMonths\n  addC)", "open PtLaw PtLaw.Acts",
    "open Gen.X",
    "open scoped Law", "open Law hiding x", "open Law renaming a → b", "open Law\n  Law.Date", "open Law Date",
    "open Law Law.Date Law.Prazos", "open Classical in\ndef x := 1", "open Mod in\ndef x := 1",
    "inductive Ramo where\n  | a\nopen Ramo in\ndef x := a", "structure Frame where\n  a : Nat\nopen Frame",
    "namespace Foo\nend Foo\nopen Foo", "class Foo (a : Nat) where\nopen Foo", "open Law Date in\ndef x := 1",
    "namespace Foo\nnamespace Bar\nend Bar\nopen Bar", "namespace Foo\nend Foo\ndef Foo.x := (open Foo in 1)",
    "namespace Foo\nend Foo\ndef Nat.x := (open Foo in 1)", "namespace Nat\nnamespace Foo\nend Foo\nopen Foo\nend Nat",
    "def Date.x := (open Law Date in 1)",
    # a simple «name» is read by the lexer as the name, which is what Lean opens
    "open «Law»", "open Law «Date»",
    "def a := (open Law Date in 1)", "open Law\ndef x := 1", "def ccOpen := 1\ndef opened := 2"
)

# A word the rules look for is the shorter of Python's \w and Lean's identifier: a character Lean does not take in one ends the
# word, so `λopen` is `open`; an exemption (`in`, `deriving instance`, `defλ`) needs a word that touches no [\w'!?].
TOKEN_FAILS = (
    *[f"def a := 1 {c}{r}" for c in "λΣ" for r in (
        "open Task.Priority", "export Nat (succ)", "run_cmd pure ()", "axiom bad : False", 'macro "x" : term => `(1)', "IO.println")],
    "def a := 1 x中open Task.Priority", "def a := 1 ²export Nat (succ)", "def a := 1 xλIO.println", "def a := 1 ₀axiom bad : False",
    "def a := 1 λsleep 5", "def a := 1 λattribute [extern] f", "import Law.Xλopen",
    "defλ x := 1", "def a := 1 set_option hygiene false xλin x", "def a := 1 xλderiving instance Repr for S",
    "def a := 1\nderiving λ instance : Foo := x", "def a := 1 deriving 中 instance : Foo := x"
)

# `deriving instance` is exempt only with spaces and line breaks between the words: a tab, a lone \r, \x0c or \xa0 is an error
# in Lean, after which it still runs the command. The label is the text from `deriving`, as splitlines() also splits at these.
BLANK_FAILS = tuple(f"def a := 1\nderiving{c}instance : Foo := x" for c in (
    "\t", "\x0b", "\x0c", "\r", "\x1c", "\x1f", " \t", "\x85 ", "\xa0 ", "\u3000 "))

TOKEN_PASSES = ("open Classical in\ndef a := 1", "deriving instance Repr for S", "def a := (set_option hygiene false in 1)",
                "def x := p.2.hi + 1.5 + 2e3 + 0xff + 0b1 + 0o7 + 1_000", "def a := 0xDEF + 0xabc",
                "deriving  instance Repr for S", "deriving\n  instance Repr for S", "deriving\r\n  instance Repr for S")

# A word after a number, or after a run of literal characters that Lean does not read as one number, runs in Lean
# (`1e5axiom`, `p.1e+1e1axiom`): words() reads a word at every position of the run.
NUMBER_FAILS = (
    "def a := 1e5axiom bad : False", "def a := 0xFopen Nat", "def a := 0b1open Nat", "def a := 0o7export Nat (succ)",
    "def a := 1_000open Nat", "def a := 1.5e3run_cmd pure ()", "def a := 0bopen Nat", "def a := 1_open Nat",
    "def a := 1e+open Nat", 'def a := 0b1_IO.println "x"', "def a := 0open Task.Priority",
    "def a := 1.open Task.Priority in\ndef b := dedicated", "def a := 2.open Task.Priority in\ndef b := dedicated",
    "def a := 1_0.open Task.Priority in\ndef b := dedicated", "def a := 1.open ST.Prim in\ndef b := 1",
    "def a := x|>.open Task.Priority in\ndef b := dedicated", "def a := 1.sleep 5", "def a := 1sleep 5000",
    "def a := 0xFsleep 300", "def a := 1_0sleep 300",
    "def a := p.1e+1e1axiom bad : False", "def a := p.1.0bopen Nat", 'def a := p.1e+1e1macro "zz" : term => `(1)',
    "def a := p.1.0x_open Nat", "def a := p.1.0.e1open Nat", "def a := 0.open Task.Priority in\ndef b := dedicated",
    "def a := 1..open Task.Priority in\ndef b := dedicated", "def a := 0xdef",
    *[f"def a := {q}{r}" for q in ("(p).", "⟨p⟩.", "«p».", "0xF.", "1.5.", "p |>.")
      for r in ("1e+1e1axiom bad : False", "1.0bopen Nat")],
    # Lean takes ! and ? inside a name but not first: 0x1!sorry is 0x1, ! and sorry
    *[f"def a := {q}axiom bad : False" for q in "0x? 0x! 0_! 0b? 0o! 1_? p.0x! 1e5! 0xF! 1e5? 0x1!? 0xF??".split()],
    "def a := 0x1!open ST.Prim in true", "def a := 1_!open Nat", "def a := 0xF!sleep 300"
)

# the same in a do block, where the source is long: the label is the last line
DO_FAILS = (
    *[f"def a : Bool := Id.run do\n  let _x := {lit}!sorry" for lit in "0x1 0xF 1_0 0b1 0o7 1e5 1.5e3 1_000".split()],
    *[f"def a : Bool := Id.run do\n  let _x := 0x1!{w}" for w in (
        "open ST.Prim in true", "System.Platform.isWindows", "Lean.versionString.isEmpty")]
)


def typical_cases(case):
    case("lean: a typical file of main passes", forbidden_lean(TYPICAL) == [])


def fail_cases(case):
    each(case, FAILS, lambda src: f"lean: {src.splitlines()[-1][:40]!r} fails", lambda src: (forbidden_lean(src) or new_decls(src)) != [])


def pass_cases(case):
    each(case, PASSES, lambda src: f"lean: {src.splitlines()[0][:40]!r} passes", lambda src: forbidden_lean(src) == [])


def config_cases(case):
    # the names allowed as named arguments are not config fields of Init, Std or Lean 4.23.0 (CONFIG_FIELDS): if one is, `tac (n := 1)` is
    # a config item the interpreter evaluates. Whoever adds a name to NAMED_ARGS that is a field of a tactic config fails here.
    clash = sorted(NAMED_ARGS & CONFIG_FIELDS)
    case(f"config: no named argument allowed is a field of a *Config* structure {clash}", not clash)
    case("config: the instance of the gate is found as OfNat", "OfNat" in forbidden_lean('instance : OfNat Nat 200 := ⟨(panic "RAN" : Nat)⟩\ngrind (splits := 200)'))
    case("config: @[instance] def x : OfNat is found as OfNat", "OfNat" in forbidden_lean('@[instance] def x : OfNat Nat 200 := ⟨1⟩'))
    case("config: a glued +n says to write the sum with spaces", any("with spaces" in f and "+n" in f for f in forbidden_lean("def x := a+n")))
    case("config: CONFIG_FIELDS has native, kernel, zeta, maxSteps and splits, and the fields of omega, rw and contradiction",
         {"native", "kernel", "zeta", "maxSteps", "splits", "splitDisjunctions", "newGoals", "useDecide"} <= CONFIG_FIELDS
         and len(CONFIG_FIELDS) > 100)
    case("config: no field has one letter (`h` was only in a docstring of Contradiction.Config), and the sums b and i are not fields",
         not [f for f in CONFIG_FIELDS if len(f) == 1] and not SUM_NAMES & CONFIG_FIELDS)


def open_cases(case):
    # the namespaces of `open`: a project root, Classical, Mod, a name the file declares or one that follows Law
    each(case, OPEN_FAILS, lambda src: f"open: {src.splitlines()[0][:40]!r} fails",
         lambda src: forbidden_lean(src) != [])
    each(case, OPEN_PASSES, lambda src: f"open: {src.splitlines()[0][:40]!r} passes",
         lambda src: forbidden_lean(src) == [])
    case("open: a keyword of open in «» is named",
         "keyword of open written as «hiding»: not allowed" in forbidden_lean("open Law «hiding» Prim"))
    case("open: the message names the namespace",
         "open outside the allowed namespaces: Nat" in forbidden_lean("open Nat"))
    local = "Alinea Classe CrimeDuplaUtilizacao Frame Item Office Posto Ramo".split()      # the local names of main
    case("open: INIT_PARTS has the components of code that runs, Nat, Classical, Mod, Prim, Format, Order, Priority",
         set(BAD_ROOTS) - {"Lake"} | set("Nat Classical Mod Prim Format Order Priority".split()) <= INIT_PARTS)
    case("open: INIT_PARTS has more than 1000 names, none of the project nor of the local names of main",
         len(INIT_PARTS) > 1000 and not {"Law", "PtLaw", "Gen", "Lake", "Date", *local} & INIT_PARTS)


def lexer_cases(case):
    # the scanner opens a comment, string or character only where Lean also starts a token (the examples are text only)
    each(case, LEXER_FAILS, lambda src: f"lexer: {src.splitlines()[0][:30]!r} fails", lambda src: forbidden_lean(src) != [])
    each(case, LEXER_READ, lambda src: f"lexer: {src.splitlines()[0][:30]!r} is read", lambda src: forbidden_lean(src) == [])


def mixfix_cases(case):
    # notations and macros: only what main has, the rest needs the label decisão-humana (A of round 4)
    dia = 'local notation "Dia" => Nat'
    case("mixfix: a declaration copied from main passes", new_decls(dia) == [] and forbidden_lean(dia) == [])
    case("mixfix: the same with another atom needs the label", new_decls('local notation "Dix" => Nat') != [])
    case("mixfix: the same without local needs the label", new_decls('notation "Dia" => Nat') != [])
    case("mixfix: a trailing blank and a docstring above do not matter", new_decls("/-- doc -/\n" + dia + "  \n\ndef x := 1") == [])
    case("mixfix: a line added to a declaration of main needs the label", new_decls(dia + "\n  #eval 1") != [])
    each(case, MIXFIX_LABEL, lambda src: f"mixfix: {src.splitlines()[-1][:40]!r} needs the label", lambda src: new_decls(src) != [])
    each(case, MIXFIX_FAILS, lambda src: f"mixfix: {src.splitlines()[-1][:40]!r} fails, label or not", lambda src: forbidden_lean(src) != [])


def dbg_cases(case):
    each(case, DBG_FAILS, lambda src: f"lean: {src.splitlines()[-1][:40]!r} fails", lambda src: forbidden_lean(src) != [])
    case("lean: the reason of an unreadable source", forbidden_lean("/- x")[0].startswith("unreadable Lean source ("))


def token_cases(case):
    each(case, TOKEN_FAILS, lambda src: f"token: {src.splitlines()[0][:40]!r} fails", lambda src: forbidden_lean(src) != [])
    each(case, TOKEN_PASSES, lambda src: f"token: {src.splitlines()[0][:40]!r} passes", lambda src: forbidden_lean(src) == [])
    each(case, NUMBER_FAILS, lambda src: f"token: {src[9:40]!r} fails", lambda src: forbidden_lean(src) != [])
    each(case, DO_FAILS, lambda src: f"token: {src.splitlines()[-1][:40]!r} fails in a do", lambda src: forbidden_lean(src) != [])
    each(case, BLANK_FAILS, lambda src: f"token: {src[src.index('deriving'):]!r} fails",
         lambda src: forbidden_lean(src) != [])
    tails = ("".join(t) for n in range(4) for t in itertools.product("01.e+-_xEbo!?", repeat=n))
    case("token: no run of literal characters after p.1 hides an open",
         all(forbidden_lean(f"def a := p.1{t}open Task.Priority in\ndef b := dedicated") != [] for t in tails))
    case("token: a word ends at a character that Lean or \\w does not take, and keeps one-letter words",
         TOKEN.findall("a λb x₁ α ٣c x℀open") == ["a", "b", "x₁", "α", "٣", "c", "x", "open"])
    # every character that \w takes and Lean's isIdRest does not (137 676 with the Unicode 15.1 of Python 3.13; fewer in older Pythons) ends a word before `open`
    chars = [chr(i) for i in range(0x110000) if not 0xD800 <= i <= 0xDFFF and re.match(r"\w", chr(i)) and not ID_REST.match(chr(i))]
    case(f"token: `open` is found after each of the {len(chars)} characters of \\w that Lean does not take in a word",
         len(chars) > 130000 and all("open" in TOKEN.findall(f"x{c}open") for c in chars))


GROUPS = [typical_cases, fail_cases, pass_cases, open_cases, config_cases, lexer_cases, mixfix_cases, dbg_cases, token_cases]


def all_cases(case):
    run(case, GROUPS)
