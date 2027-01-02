"""Kernel axiom check for compiled Lean modules (Lean.CollectAxioms.collect).

Runs inside the Bubblewrap sandbox after `lake build`, inspecting the compiled `.olean` environment directly so that
`sorryAx` (including under `set_option warn.sorry false`, `@sorryAx`, `stop`, `apply?`, or transitive theorems),
`Lean.ofReduceBool` (`native_decide`), `Lean.trustCompiler`, and custom `axiom` declarations fail closed regardless
of syntax or suppressed warnings.
"""
import functools, os, subprocess, tempfile

say = functools.partial(print, flush=True)
ALLOWED_AXIOMS = ("propext", "Classical.choice", "Quot.sound")
CHUNK_SIZE = 200

VERIFY_LEAN = """import Lean

open Lean

private def allowedAxioms : List Name :=
  [``propext, ``Classical.choice, ``Quot.sound]

private def checkModule (env : Environment) (modName : Name) :
    IO (Nat × List (Name × List Name)) := do
  let some modIdx := env.getModuleIdx? modName
    | throw <| IO.userError s!"module not loaded: {modName}"
  let constNames := env.header.moduleData[modIdx.toNat]!.constNames
  let mut checked := 0
  let mut badDecls : List (Name × List Name) := []
  for name in constNames do
    checked := checked + 1
    let (_, st) := (CollectAxioms.collect name).run env |>.run {}
    let bad := st.axioms.toList.filter (fun ax => !allowedAxioms.contains ax)
    if !bad.isEmpty then
      badDecls := (name, bad) :: badDecls
  return (checked, badDecls.reverse)

def main (args : List String) : IO UInt32 := do
  if args.isEmpty then
    IO.eprintln "usage: verify-axioms <Module> ..."
    return 2
  initSearchPath (← findSysroot)
  let modNames := args.map (fun s => s.splitOn "." |>.foldl Name.mkStr Name.anonymous)
  let imports := modNames.toArray.map (fun m => { module := m : Import })
  let env ← importModules imports {}
  let mut total := 0
  let mut failed := false
  for modName in modNames do
    let (n, badDecls) ← checkModule env modName
    total := total + n
    for (decl, axs) in badDecls do
      failed := true
      let joined := String.intercalate "," (axs.map toString)
      IO.println s!"BAD {modName} {decl} {joined}"
  if failed then
    return 1
  IO.println s!"OK {modNames.length} {total}"
  return 0
"""


def law_modules(root="Law"):
    """All .lean modules under Law/ excluding Law/Acts/, as Lean module names."""
    out = []
    if not os.path.isdir(root):
        return out
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = sorted(d for d in dirnames if not (dirpath == root and d == "Acts"))
        for f in sorted(filenames):
            if f.endswith(".lean"):
                rel = os.path.join(dirpath, f)[:-len(".lean")]
                out.append(rel.replace(os.sep, "."))
    return sorted(out)


def expand_targets(targets, law_fn=law_modules):
    """Expand the root `Law` library target into its concrete submodules so every declaration is checked."""
    seen, out = set(), []
    for t in targets:
        items = ([t] + law_fn()) if t == "Law" else [t]
        for m in items:
            if m not in seen:
                seen.add(m)
                out.append(m)
    return out


def parse_output(returncode, stdout, stderr):
    """Return a list of failure strings from one `lean --run` invocation; empty list means clean pass."""
    fails, saw_ok = [], False
    for raw in stdout.splitlines():
        line = raw.strip()
        if line.startswith("BAD "):
            parts = line.split(" ", 3)
            if len(parts) == 4:
                _, mod, decl, axs = parts
                fails.append(f"{mod}: {decl} uses forbidden axiom(s): {axs}")
            else:
                fails.append(f"axioms: malformed finding line: {line}")
        elif line.startswith("OK "):
            saw_ok = True
    if returncode != 0 and not fails:
        detail = (stderr.strip() or stdout.strip() or f"exit status {returncode}")
        fails.append(f"axioms: verifier failed ({detail[:300]})")
    elif returncode == 0 and not saw_ok:
        fails.append("axioms: verifier exited 0 without OK summary")
    return fails


def run_chunk(script_path, mods, runner=subprocess.run):
    """Execute the kernel verifier on one chunk of compiled module names."""
    r = runner(["lake", "env", "lean", "--run", script_path, *mods],
               capture_output=True, text=True, encoding="utf-8", errors="replace")
    return parse_output(r.returncode, r.stdout, r.stderr)


def check_axioms(targets, chunk_size=CHUNK_SIZE, runner=subprocess.run, law_fn=law_modules):
    """Verify that every declaration in `targets` uses only ALLOWED_AXIOMS. Prints FAIL lines; returns True if clean."""
    mods = expand_targets(targets, law_fn=law_fn)
    if not mods:
        return True
    lake_dir = os.path.abspath(".lake")
    os.makedirs(lake_dir, exist_ok=True)
    fails = []
    with tempfile.TemporaryDirectory(dir=lake_dir) as tmp:
        script_path = os.path.join(tmp, "verify_axioms.lean")
        with open(script_path, "w", encoding="utf-8") as f:
            f.write(VERIFY_LEAN)
        for i in range(0, len(mods), chunk_size):
            fails += run_chunk(script_path, mods[i:i + chunk_size], runner=runner)
    for f in fails:
        say("FAIL", f)
    if not fails:
        say(f"axioms: {len(mods)} modules verified (only {', '.join(ALLOWED_AXIOMS)})")
    return not fails
