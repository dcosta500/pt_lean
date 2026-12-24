"""Self-test cases of tools/corpus_base.py: the generators of the corpus files, run on copies in a temporary folder, do not
write with a database that has only the consolidated texts."""
import os, shutil, sqlite3, subprocess, sys, tempfile

TOOLS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
GENERATORS = (("gen_prazos.py", [], "Law/Prazos/Corpus.lean"), ("gen_coimas.py", [], "Law/Coimas/Frames.lean"),
              ("gen_penal_frames.py", ["--write"], "Law/Penal/Frames.lean"))
KEPT = "-- BEGIN GENERATED\nkept\n-- END GENERATED\n"


def run_generator(script, args, output, sources):
    """(exit status, errors, text of the output file) of a generator with one act of each source in the database."""
    with tempfile.TemporaryDirectory() as tmp:
        for folder in ("tools", "data", "results", os.path.dirname(output)):
            os.makedirs(os.path.join(tmp, folder))
        for name in (script, "corpus_base.py", "prazos_corpus.lean.tmpl"):
            shutil.copy(os.path.join(TOOLS, name), os.path.join(tmp, "tools", name))
        path = os.path.join(tmp, output)
        with open(path, "w", encoding="utf-8") as f:
            f.write(KEPT)
        db = sqlite3.connect(os.path.join(tmp, "data", "dre.sqlite3"))
        db.execute("create table acts(id integer primary key, key text, tipo text, title text, source text, revoked_by text)")
        db.executemany("insert into acts(source) values (?)", [(s,) for s in sources])
        db.commit()
        db.close()
        r = subprocess.run([sys.executable, os.path.join("tools", script), *args], cwd=tmp, capture_output=True, text=True,
                           encoding="utf-8")
        with open(path, encoding="utf-8") as f:
            return r.returncode, r.stderr, f.read()


def all_cases(case):
    for script, args, output in GENERATORS:
        status, err, text = run_generator(script, args, output, ["dre"])
        case(f"corpus: {script} without the original publications stops and does not write",
             status == 1 and err.startswith(f"{output} was not changed") and text == KEPT)
        # there is no table frags: going past the check shows as an error of SQLite
        status, err, text = run_generator(script, args, output, ["dre", "dump"])
        case(f"corpus: {script} with the original publications goes on",
             status == 1 and "no such table: frags" in err and "was not changed" not in err)
