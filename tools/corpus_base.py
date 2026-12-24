"""Which database the corpus files of `main` come from, for gen_prazos.py, gen_coimas.py and gen_penal_frames.py.

They come from a database with the consolidated texts of the DRE (`acts.source = 'dre'`) and also the texts of the
original publication (`source = 'dump'`). tools/dre_articles.py builds only the first ones, and the script that loaded
the others is not in the repository. With the database of dre_articles.py alone, the three generators would write a
part of the data: 24 389 of 79 021 deadlines, 2 586 of 7 118 fines and 2 003 of 3 825 criminal penalties.
"""
import sys


def require_dump(db, output):
    """Stop, before `output` is written, if the database does not have the texts of the original publication."""
    if not db.execute("select exists(select 1 from acts where source = 'dump')").fetchone()[0]:
        sys.exit(f"{output} was not changed: the database has no texts of the original publication (acts.source = 'dump'), "
                 f"and `main` was generated with them. Writing now would drop most of the data. See tools/corpus_base.py.")
