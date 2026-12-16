import Law.Common
import Law.Prazos.Counting

/-!
# Decreto Regulamentar n.º 1-A/2011 (regulamento do Código Contributivo) — batch 014

Articles formalized (`corpo`):
* art. 84 — four-month validity of the declaração de situação contributiva (`declValid`).
* art. 89 n.ºs 1–5 — NIF of self-employed workers: 15-day duty to supply it (`nifOnTime`), duty to
  inform on income (n.º 2, input), legacy contribution base kept until the information exists
  (`baseApplied`), ex officio end of the enquadramento after three years without information
  (`ceased`), correction on regularisation (n.º 5, `corrected`).
* art. 90 — contribution rate of 5 % borne by the Instituto Camões, I. P. for Portuguese teaching
  abroad (`epeRate`, `epeContribution`, `epePayer`).
Triaged: none.

## Modelling choices and readings
* Art. 84: "a declaração" is, by its place in Capítulo VII Secção II (arts. 82–83, read from the DB),
  the declaração de situação contributiva. Four months are counted under CC 279 c) through
  `Law.Prazos.addMonths` (corresponding day, clamped to the end of the month); the declaration is
  valid from its issue date up to and including that day (a reading: the article does not say
  whether the issue day counts). Consequence (`two_issues_same_expiry`): declarations issued on
  29, 30 and 31 Oct 2026 all expire on 28 Feb 2027.
* Art. 89 n.º 1: the 15 days run from the request and are counted in calendar days on
  `Date.toDays` (the article does not say "úteis"; reading).
* Art. 89 n.º 4: "Decorridos três anos" gives no starting point; it is an input `start` (natural
  candidates: the request of n.º 1 or the entry into force of the Código). "a partir dessa data" is
  read as the date on which the three years elapse (`addMonths start 36`). Information supplied
  before that date prevents the cessation (`info_in_time_never_ceased`); failing the 15-day
  deadline of n.º 1 has, in this article, no consequence before the three years
  (`ceased_only_after_three_years`). Note, not a finding: the article sets no sanction for the
  breach of n.º 1 itself.
* Art. 89 n.º 5 points to art. 163 n.º 4 of the Código for the effective date of the correction;
  that date is an input (not read here). "correcção que se mostre adequada" is judgment: the
  corrected base is an input.
* Art. 90: the rate (5 % = `5000` milli-percent) is stated in the article itself; the incidence base
  is an input. The references to DL 165/2006 art. 36-A n.º 4 and Código arts. 51 and 110 are only
  cited, not re-encoded.

## Findings
None.
-/

namespace Law.Acts.DR_1_A_2011.P014

open Law Law.Date

/-! ## Art. 84 — validity of the declaration -/

/-- Source: DR 1-A/2011 [corpo] art. 84 (vigor 1900-01-01). Validity period of the declaração de
situação contributiva, in months: "quatro meses". -/
def validityMonths : Nat := 4

/-- Source: DR 1-A/2011 [corpo] art. 84 (vigor 1900-01-01). Last day of validity of a declaration
issued on `issue` (CC 279 c) month counting). -/
def expiry (issue : Date) : Date := Law.Prazos.addMonths issue validityMonths

/-- Source: DR 1-A/2011 [corpo] art. 84 (vigor 1900-01-01). A declaration issued on `issue` is
valid on day `t` iff `issue ≤ t ≤ expiry issue`. -/
def declValid (issue t : Date) : Bool := decide (issue ≤ t) && decide (t ≤ expiry issue)

/-- End-of-month clamping: three different issue dates share the same expiry. -/
theorem two_issues_same_expiry :
    expiry ⟨2026, 10, 29⟩ = ⟨2027, 2, 28⟩ ∧ expiry ⟨2026, 10, 30⟩ = ⟨2027, 2, 28⟩ ∧
    expiry ⟨2026, 10, 31⟩ = ⟨2027, 2, 28⟩ := by decide

/-- "Quatro meses" are not a fixed number of days: 120 days from 31 Oct 2026, 122 days from
31 Mar 2027. -/
theorem window_lengths :
    (expiry ⟨2026, 10, 31⟩).toDays - (⟨2026, 10, 31⟩ : Date).toDays = 120 ∧
    (expiry ⟨2027, 3, 31⟩).toDays - (⟨2027, 3, 31⟩ : Date).toDays = 122 := by decide

/-! ## Art. 89 — NIF and income information of self-employed workers -/

/-- Source: DR 1-A/2011 [corpo] art. 89 n.º 1 (vigor 1900-01-01). Days to supply the NIF after
the request of the social security institution. -/
def nifDays : Nat := 15

/-- Source: DR 1-A/2011 [corpo] art. 89 n.º 1 (vigor 1900-01-01). The NIF supplied on `given` in
reply to a request on `request` is on time iff within 15 (calendar) days. -/
def nifOnTime (request given : Date) : Bool := decide (given.toDays ≤ request.toDays + nifDays)

/-- Source: DR 1-A/2011 [corpo] art. 89 n.º 2 (vigor 1900-01-01). The duty to inform on income
arises when no income declaration was filed with the tax system or the institution cannot
determine the income. -/
def mustInformIncome (filedTaxReturn incomeDeterminable : Bool) : Bool :=
  !filedTaxReturn || !incomeDeterminable

/-- Source: DR 1-A/2011 [corpo] art. 89 n.º 4 (vigor 1900-01-01). Years without the information
after which the enquadramento ends ex officio. -/
def ceaseYears : Nat := 3

/-- Source: DR 1-A/2011 [corpo] art. 89 n.º 4 (vigor 1900-01-01). Date on which the three years
counted from `start` elapse. -/
def ceaseDate (start : Date) : Date := Law.Prazos.addMonths start (12 * ceaseYears)

/-- Source: DR 1-A/2011 [corpo] art. 89 n.º 4 (vigor 1900-01-01). The enquadramento has ceased on
day `t` iff the information of n.ºs 1–2 was not supplied before the three years elapsed
(`info = none` or later), and `t` is on or after that date. -/
def ceased (start : Date) (info : Option Date) (t : Date) : Bool :=
  let c := ceaseDate start
  let missing := match info with
    | none => true
    | some d => decide (c ≤ d)
  missing && decide (c ≤ t)

/-- Source: DR 1-A/2011 [corpo] art. 89 n.º 3 (vigor 1900-01-01). Contribution base applied on
day `t`: the base in force at the entry into force of the Código (`legacy`) until the information
is available, then the base determined from it (`fromInfo`). -/
def baseApplied (legacy fromInfo : Cents) (info : Option Date) (t : Date) : Cents :=
  match info with
  | some d => if d ≤ t then fromInfo else legacy
  | none => legacy

/-- Source: DR 1-A/2011 [corpo] art. 89 n.º 5 (vigor 1900-01-01). On regularisation the base is
corrected (corrected base an input, "correcção que se mostre adequada") with effect from the date
fixed under art. 163 n.º 4 of the Código (`effFrom`, input). -/
def corrected (old adequate : Cents) (effFrom t : Date) : Cents :=
  if effFrom ≤ t then adequate else old

theorem ceased_only_after_three_years (start t : Date) (info : Option Date)
    (h : ceased start info t = true) : ceaseDate start ≤ t := by
  unfold ceased at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2

theorem info_in_time_never_ceased (start d t : Date) (h : d < ceaseDate start) :
    ceased start (some d) t = false := by
  unfold ceased
  have : ¬ (ceaseDate start ≤ d) := by
    show ¬ ((ceaseDate start).key ≤ d.key)
    have : d.key < (ceaseDate start).key := h
    omega
  simp [this]

/-- Without any information the base stays the legacy one indefinitely, even after cessation:
n.º 3 and n.º 4 do not conflict, because n.º 4 removes the enquadramento itself. -/
theorem no_info_legacy (legacy fromInfo : Cents) (t : Date) :
    baseApplied legacy fromInfo none t = legacy := rfl

/-! ## Art. 90 — Portuguese teaching abroad -/

/-- Source: DR 1-A/2011 [corpo] art. 90 (vigor 1900-01-01). Contribution rate for the teachers of
art. 36-A n.º 4 of DL 165/2006: 5 % (milli-percent). -/
def epeRate : Rate := 5000

/-- Source: DR 1-A/2011 [corpo] art. 90 (vigor 1900-01-01). Who bears the contribution. -/
inductive Payer | institutoCamoes | worker
  deriving DecidableEq, Repr

/-- Source: DR 1-A/2011 [corpo] art. 90 (vigor 1900-01-01). The 5 % is "a cargo do Instituto
Camões, I. P.". -/
def epePayer : Payer := .institutoCamoes

/-- Source: DR 1-A/2011 [corpo] art. 90 (vigor 1900-01-01). Contribution on base `b` cents, in
units of 10⁻⁵ cent (exact). -/
def epeContribution (b : Cents) : Int := scaled b epeRate

theorem epe_twentieth (b : Cents) : epeContribution b * 20 = b * 100000 := by
  unfold epeContribution scaled epeRate; omega

end Law.Acts.DR_1_A_2011.P014
