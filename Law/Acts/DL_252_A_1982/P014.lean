import Law.Common
import Law.Prazos.Counting

/-!
# DL 252-A/1982 (customs services organisation) — arts. 150 and 155

Articles formalized:
* art. 150 n.º 1–3 — deadline for restructuring the regional and peripheral services (6 to 12 months from entry
  into force), the decree power over the existing customs houses (n.º 2), and the transitional survival of the
  organisation rules of the Reforma Aduaneira (DL 46311 of 1965-04-27) until the restructuring (n.º 3).
* art. 155 n.º 1–2 — revision of the decree-law within at most 2 years of entry into force, and the matters of
  chapter III that may be revised by decreto regulamentar.

Modelling choices:
* The entry-into-force date is a parameter (`entrada`); it is not stated in these articles.
* Month periods use `Law.Prazos.addMonths` (same day of the month, clipped at month end); 2 years = 24 months.
* 150 n.º 1 "no prazo de 6 a 12 meses" is read as a window: the restructuring is timely when done no earlier
  than 6 and no later than 12 months after entry into force (`Leitura150.janela`). The alternative reading — the
  12 months are the only binding limit and the 6 months are a target — is `Leitura150.soLimite`;
  `leituras150_diferem` shows they differ exactly for a restructuring done before the 6-month mark.
* 150 n.º 2/3: which rules govern the organisation of a customs house: a decree under n.º 2 ("sem prejuízo")
  prevails; otherwise the restructured regime once the restructuring exists; otherwise the Reforma Aduaneira.
* 155 n.º 2: the enumeration is encoded as a predicate on (section, subsection) of chapter III.

Notes (not findings):
* Neither article attaches a consequence to missing its deadline; both deadlines bind the Government only.
  The transitional regime of 150 n.º 3 is tied to the restructuring actually happening, not to the 12-month
  deadline, so the old rules survive a missed deadline (`transitorio_sobrevive_prazo`): this is the intended
  effect of "Enquanto não forem reestruturados", not a gap.

Findings: none.
-/

namespace Law.Acts.DL_252_A_1982.P014

open Law Law.Date Law.Prazos

/-! ## Art. 150 -/

/-- Source: DL 252-A/1982 [corpo] art. 150 n.º 1 (vigor 1900-01-01). Earliest point of the restructuring
window: 6 months after the decree-law's entry into force. -/
def inicioJanelaReestruturacao (entrada : Date) : Date := addMonths entrada 6

/-- Source: DL 252-A/1982 [corpo] art. 150 n.º 1 (vigor 1900-01-01). Last day for the restructuring of the
regional and peripheral services: 12 months after entry into force. -/
def fimPrazoReestruturacao (entrada : Date) : Date := addMonths entrada 12

/-- Readings of "no prazo de 6 a 12 meses" (art. 150 n.º 1). -/
inductive Leitura150 where
  /-- Window: not before 6 months and not after 12 months. -/
  | janela
  /-- Only the 12-month limit binds. -/
  | soLimite
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 150 n.º 1 (vigor 1900-01-01). The restructuring, done on `feita`, is
timely under the chosen reading. -/
def reestruturacaoTempestiva (l : Leitura150) (entrada feita : Date) : Bool :=
  match l with
  | .janela => decide (inicioJanelaReestruturacao entrada ≤ feita) && decide (feita ≤ fimPrazoReestruturacao entrada)
  | .soLimite => decide (feita ≤ fimPrazoReestruturacao entrada)

/-- Source of the organisation rules governing an existing customs house. -/
inductive RegimeAlfandega where
  /-- A decree under art. 150 n.º 2. -/
  | decreto
  /-- The restructured regime under art. 150 n.º 1. -/
  | reestruturado
  /-- The Reforma Aduaneira (DL 46311 of 1965-04-27) and complementary legislation. -/
  | reformaAduaneira
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 150 n.º 2 e 3 (vigor 1900-01-01). Which rules govern the organisation and
functioning of an existing customs house on a matter: a decree issued under n.º 2 on that matter prevails
("sem prejuízo"); otherwise, once the services are restructured, the new regime; until then, the Reforma Aduaneira
rules stay in force (n.º 3). -/
def regimeAplicavel (decretoN2SobreMateria reestruturados : Bool) : RegimeAlfandega :=
  if decretoN2SobreMateria then .decreto
  else if reestruturados then .reestruturado
  else .reformaAduaneira

/-- Helper: a later year, or the same year and a later month, gives a later date (day of month at most 31). -/
theorem key_lt_of (a b : Date) (hm : a.m ≤ 12) (hd : a.d ≤ 31) (hbd : 1 ≤ b.d)
    (h : a.y < b.y ∨ (a.y = b.y ∧ a.m < b.m)) : a < b := by
  show a.key < b.key
  unfold key
  rcases h with h | ⟨h1, h2⟩
  · have : a.y * 10000 + 10000 ≤ b.y * 10000 := by omega
    omega
  · rw [h1]; omega

theorem daysInMonth_le_31 (y m : Nat) : daysInMonth y m ≤ 31 := by
  unfold daysInMonth; split <;> (try split) <;> omega

theorem daysInMonth_pos (y m : Nat) : 1 ≤ daysInMonth y m := by
  unfold daysInMonth; split <;> (try split) <;> omega

/-- Adding `j` months gives an earlier date than adding `k > j` months, for a valid start date. -/
theorem addMonths_lt (e : Date) (h : e.valid = true) (j k : Nat) (hjk : j < k) :
    addMonths e j < addMonths e k := by
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at h
  apply key_lt_of
  · simp only [addMonths]; omega
  · simp only [addMonths]; have := daysInMonth_le_31 (e.y + (e.m - 1 + j) / 12) ((e.m - 1 + j) % 12 + 1); omega
  · simp only [addMonths]; have := daysInMonth_pos (e.y + (e.m - 1 + k) / 12) ((e.m - 1 + k) % 12 + 1); omega
  · simp only [addMonths]
    by_cases hy : (e.m - 1 + j) / 12 < (e.m - 1 + k) / 12
    · left; omega
    · right; constructor <;> omega

/-- The window is non-empty and lies before the end of the period (for any valid entry date). -/
theorem janela_antes_do_fim (e : Date) (h : e.valid = true) :
    inicioJanelaReestruturacao e < fimPrazoReestruturacao e :=
  addMonths_lt e h 6 12 (by decide)

/-- The two readings of art. 150 n.º 1 differ exactly on a restructuring done before the 6-month mark. -/
theorem leituras150_diferem (e f : Date) :
    reestruturacaoTempestiva .janela e f ≠ reestruturacaoTempestiva .soLimite e f ↔
      (f < inicioJanelaReestruturacao e ∧ f ≤ fimPrazoReestruturacao e) := by
  show _ ≠ _ ↔ (f.key < (inicioJanelaReestruturacao e).key ∧ f.key ≤ (fimPrazoReestruturacao e).key)
  simp only [reestruturacaoTempestiva]
  show (decide ((inicioJanelaReestruturacao e).key ≤ f.key) && decide (f.key ≤ (fimPrazoReestruturacao e).key))
      ≠ decide (f.key ≤ (fimPrazoReestruturacao e).key) ↔ _
  by_cases h1 : (inicioJanelaReestruturacao e).key ≤ f.key <;>
    by_cases h2 : f.key ≤ (fimPrazoReestruturacao e).key <;> simp [h1, h2] <;> omega

/-- The transitional regime of n.º 3 depends only on the restructuring having happened, not on the date: when
no n.º 2 decree covers the matter and the services are not restructured, the Reforma Aduaneira rules govern even
after the 12-month deadline of n.º 1 has passed. -/
theorem transitorio_sobrevive_prazo (e hoje : Date) (_h : fimPrazoReestruturacao e < hoje) :
    regimeAplicavel false false = .reformaAduaneira := rfl

/-- A decree under n.º 2 prevails whatever the state of the restructuring. -/
theorem decreto_prevalece (r : Bool) : regimeAplicavel true r = .decreto := rfl

/-! ## Art. 155 -/

/-- Source: DL 252-A/1982 [corpo] art. 155 n.º 1 (vigor 1900-01-01). Last day for the revision of the
decree-law: at most 2 years (24 months) after its entry into force. -/
def prazoRevisao (entrada : Date) : Date := addMonths entrada 24

/-- Source: DL 252-A/1982 [corpo] art. 155 n.º 1 (vigor 1900-01-01). The revision, made on `revisto`, met the
deadline. -/
def revisaoTempestiva (entrada revisto : Date) : Bool := decide (revisto ≤ prazoRevisao entrada)

/-- Source: DL 252-A/1982 [corpo] art. 155 n.º 2 (vigor 1900-01-01). A matter in chapter III, section `sec`
(and subsection `subsec`, `none` if not in a subsection), may be revised by decreto regulamentar: subsection II of
section II, and sections V, VI, VII, XII and XIII. -/
def revisivelPorDecretoRegulamentar (sec : Nat) (subsec : Option Nat) : Bool :=
  (sec == 2 && subsec == some 2) || sec ∈ [5, 6, 7, 12, 13]

/-- Section II is revisable by decreto regulamentar only in its subsection II. -/
theorem seccao2_so_subseccao2 (s : Option Nat) :
    revisivelPorDecretoRegulamentar 2 s = true ↔ s = some 2 := by
  cases s with
  | none => decide
  | some n => simp [revisivelPorDecretoRegulamentar]

/-- The revision deadline of art. 155 n.º 1 falls after the restructuring deadline of art. 150 n.º 1. -/
theorem revisao_depois_reestruturacao (e : Date) (h : e.valid = true) :
    fimPrazoReestruturacao e < prazoRevisao e :=
  addMonths_lt e h 12 24 (by decide)

end Law.Acts.DL_252_A_1982.P014
