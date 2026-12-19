import Law.Common

/-!
# Portaria 194/2014 — Centros de Referência (health reference centres), batch 007

## Articles formalized
* [decreto] art. 4 (duties n.º 1 and obligations n.º 2 of a reference centre, one-year certification deadline),
* [decreto] art. 7 (recognition valid four years, evaluation at most every three years, 30-day contraditório,
  cessation by despacho based on the evaluation),
* [decreto] art. 9 (composition of the national commission: 12 seats with h) revoked, chair's casting vote,
  renewable five-year term),
* [decreto] art. 10 (chairing of meetings, qualified-majority voting),
* [decreto] art. 11 (general recognition criteria: 9 + 9 + 10 conditions, five-year continuity plan),
* [decreto] art. 13-A (180-day deadline for the governance and financing despacho),
* [anexo] art. 2 (annual despacho on priority areas, by 31 December of the previous year),
* [anexo] art. 4-A (later applications only once three years have run from the initial application deadline;
  criteria to show).

## Modelling choices and readings
* "anos" are calendar anniversaries (`addYears`, no 29 February normalisation; immaterial for the comparisons).
  "dias" (art. 7 n.º 3, art. 13-A) are counted as calendar days with `Date.addDays`; the text does not say
  whether they are working days, so the day count of art. 7 n.º 3 is also exposed as a plain number.
* Art. 4 n.º 2 d) / art. 7 n.º 1: the recognition date (publication of the despacho) is an input.
* Art. 13-A: the 180 days have no trigger in the text (presumably entry into force of the amending act);
  the start date is an input.
* Art. 4-A n.º 1 "decorridos três anos": admissible strictly after the third anniversary of the initial deadline.
* Art. 11 n.º 2 i) "horizonte temporal de cinco anos": read as a horizon of at least five years.
* Judgment calls ("altamente qualificadas", "reconhecido mérito", each art. 11 criterion) are Bool inputs.
* Art. 10 n.º 3 "maioria qualificada" is not quantified anywhere in the batch: the threshold is a parameter
  `num/den` of the votes cast, assumed above one half.

## Notes (not findings)
* Art. 9 n.º 1 a) gives the chair a casting vote, but art. 10 n.º 3 requires a qualified majority. Under any
  threshold above one half a tie fails anyway, so the casting vote never changes an outcome
  (`casting_vote_inert`) unless "voto de qualidade" is read as more than a tie-break. Dead but harmless.
* Art. 10 n.º 2 ends with ":" and no list follows (drafting/DB artefact); nothing to formalize there.
* Art. 7 gives the recognition a four-year validity but no renewal procedure; the evaluation cycle (≤ 3 years)
  always falls inside the validity (`evaluation_inside_validity`), as does the certification deadline of
  art. 4 n.º 2 d) (`certification_deadline_inside_validity`).
* Art. 11 carries vigor 1900-01-01 in the DB (date artefact); the text is taken as is.

## Left out
Internal organisation of art. 10 n.ºs 4–10 (regulation, minutes, report, support, experts, no remuneration)
has no decidable condition beyond the annual report flag.
-/

namespace Law.Acts.Portaria_194_2014.P007

open Law

/-- Calendar-anniversary addition (no 29 February normalisation). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 4 — duties and obligations -/

/-- Source: Portaria 194/2014 [decreto] art. 4 n.º 1 (vigor 2026-07-01). The five standing duties a) to e). -/
structure Duties where
  multidisciplinaryQualifiedTeams : Bool  -- a)
  specialisedEquipment : Bool             -- b)
  highestQualityStandards : Bool          -- c)
  teachingResearchInnovation : Bool       -- d)
  articulationWithOtherUnits : Bool       -- e)

/-- Source: Portaria 194/2014 [decreto] art. 4 n.º 1 (vigor 2026-07-01). All duties of n.º 1 met. -/
def dutiesMet (d : Duties) : Bool :=
  d.multidisciplinaryQualifiedTeams && d.specialisedEquipment && d.highestQualityStandards &&
  d.teachingResearchInnovation && d.articulationWithOtherUnits

/-- Source: Portaria 194/2014 [decreto] art. 4 n.º 2 d) (vigor 2026-07-01). Last day to start certification and
accreditation: one year after recognition. -/
def certificationDeadline (recognition : Date) : Date := addYears recognition 1

/-- Facts relevant to the obligations of art. 4 n.º 2. -/
structure ObligationFacts where
  recognition : Date
  criteriaKept : Bool                       -- a) criteria complied with promptly and fully
  annualReportSubmitted : Bool              -- b) annual activity report to the Commission
  changeOccurred : Bool                     -- c) a change/event affecting the recognition
  changeCommunicated : Bool
  certificationStart : Option Date          -- d) start of certification/accreditation
  finalReportsSentToCommission : Bool       -- d) final reports communicated
  appliedToERN : Bool                       -- e) applied to a European Reference Network
  ernApplicationAndResultNotified : Bool

/-- Source: Portaria 194/2014 [decreto] art. 4 n.º 2 (vigor 2026-07-01). Obligations a) to e) met as of `today`:
certification must have started within one year of recognition (not yet due before the deadline); changes and
ERN applications must be notified. -/
def obligationsMet (f : ObligationFacts) (today : Date) : Bool :=
  let certOk :=
    match f.certificationStart with
    | some s => decide (s ≤ certificationDeadline f.recognition)
    | none => decide (today ≤ certificationDeadline f.recognition)
  f.criteriaKept && f.annualReportSubmitted && (!f.changeOccurred || f.changeCommunicated) &&
  certOk && f.finalReportsSentToCommission && (!f.appliedToERN || f.ernApplicationAndResultNotified)

/-! ## Art. 7 — recognition, evaluation, cessation -/

/-- Source: Portaria 194/2014 [decreto] art. 7 n.º 1 (vigor 2026-07-01). Recognition is valid four years from
the published despacho. -/
def recognitionExpiry (recognition : Date) : Date := addYears recognition 4

/-- Source: Portaria 194/2014 [decreto] art. 7 n.º 1 (vigor 2026-07-01). Recognition in force on `t`. -/
def recognitionInForce (recognition t : Date) (ceased : Bool) : Bool :=
  !ceased && decide (recognition ≤ t) && decide (t < recognitionExpiry recognition)

/-- Source: Portaria 194/2014 [decreto] art. 7 n.º 2 (vigor 2026-07-01). The evaluation periodicity set by the
Commission (in years) is lawful only if it does not exceed three years. -/
def evaluationPeriodLawful (periodYears : Nat) : Bool := 0 < periodYears && periodYears ≤ 3

/-- Source: Portaria 194/2014 [decreto] art. 7 n.º 3 (vigor 2026-07-01). Days granted to the board of the host unit
to answer the Commission's evaluation. -/
def contraditorioDays : Nat := 30

/-- Source: Portaria 194/2014 [decreto] art. 7 n.º 3 (vigor 2026-07-01). The contraditório window is still open
`elapsed` days after notice of the evaluation. -/
def contraditorioOpen (elapsed : Nat) : Bool := elapsed ≤ contraditorioDays

/-- Source: Portaria 194/2014 [decreto] art. 7 n.º 4 (vigor 2026-07-01). Cessation is lawful when decreed by the
health minister's despacho published in the DR and based on a Commission evaluation (n.ºs 2–3), after the
contraditório window closed or was used. -/
def cessationLawful (ministerialDespachoPublished evaluationNegative : Bool)
    (daysSinceNotice : Nat) (replyReceived : Bool) : Bool :=
  ministerialDespachoPublished && evaluationNegative &&
  (replyReceived || !contraditorioOpen daysSinceNotice)

theorem key_addYears_lt (r : Date) {a b : Nat} (h : a < b) : (addYears r a).key < (addYears r b).key := by
  simp only [addYears, Date.key]
  have : (r.y + a) * 10000 + 10000 ≤ (r.y + b) * 10000 := by
    have := Nat.mul_le_mul_right 10000 (show r.y + a + 1 ≤ r.y + b by omega)
    simpa [Nat.add_mul] using this
  omega

/-- Any lawful evaluation cycle (art. 7 n.º 2) yields the first evaluation before the four-year recognition
lapses (art. 7 n.º 1). -/
theorem evaluation_inside_validity (r : Date) (p : Nat) (h : evaluationPeriodLawful p = true) :
    addYears r p < recognitionExpiry r := by
  simp [evaluationPeriodLawful] at h
  exact key_addYears_lt r (by omega)

/-- The certification deadline of art. 4 n.º 2 d) falls well inside the recognition's validity. -/
theorem certification_deadline_inside_validity (r : Date) :
    certificationDeadline r < recognitionExpiry r :=
  key_addYears_lt r (by decide)

/-! ## Art. 9 and 10 — the national commission -/

/-- Source: Portaria 194/2014 [decreto] art. 9 n.º 1 (vigor 2026-07-01). Seats per paragraph, a) to k); h) revoked. -/
def seats : List (String × Nat) :=
  [("a", 1), ("b", 3), ("c", 1), ("d", 1), ("e", 1), ("f", 1), ("g", 1), ("h", 0),
   ("i", 1), ("j", 1), ("k", 1)]

/-- Source: Portaria 194/2014 [decreto] art. 9 n.º 1 (vigor 2026-07-01). Total membership. -/
def totalSeats : Nat := (seats.map Prod.snd).foldl (· + ·) 0

/-- The commission has an even number of members (12), so ties are possible in principle. -/
theorem totalSeats_eq : totalSeats = 12 := by decide

/-- Source: Portaria 194/2014 [decreto] art. 9 n.º 2 (vigor 2026-07-01). Term of office: five years, renewable,
ending earlier if the member ceases functions. -/
def termEnd (appointment : Date) : Date := addYears appointment 5

/-- Source: Portaria 194/2014 [decreto] art. 9 n.º 2 (vigor 2026-07-01). Member in office on `t`. -/
def memberInOffice (appointment t : Date) (ceased : Bool) : Bool :=
  !ceased && decide (appointment ≤ t) && decide (t < termEnd appointment)

inductive Chair | president | vicePresident | none
  deriving DecidableEq, Repr

/-- Source: Portaria 194/2014 [decreto] art. 10 n.º 1 (vigor 2026-07-01). Who convenes and chairs the plenary. -/
def chair (presidentImpeded vicePresidentImpeded : Bool) : Chair :=
  if !presidentImpeded then .president
  else if !vicePresidentImpeded then .vicePresident else .none

/-- Source: Portaria 194/2014 [decreto] art. 10 n.º 3 (vigor 2026-07-01). Qualified majority of the votes cast,
threshold `num/den` (not fixed by the text). -/
def passes (num den yes no : Nat) : Bool := decide (yes * den ≥ num * (yes + no)) && decide (0 < yes)

/-- Source: Portaria 194/2014 [decreto] art. 9 n.º 1 a) (vigor 2026-07-01). Outcome with the chair's casting vote
used to break a tie (`chairYes` = the chair's side). -/
def passesWithCasting (num den yes no : Nat) (chairYes : Bool) : Bool :=
  if yes = no then (chairYes && passes num den yes no) else passes num den yes no

/-- With any qualified threshold above one half, a tied vote fails, so the casting vote is inert. -/
theorem casting_vote_inert (num den yes no : Nat) (chairYes : Bool) (hq : den < 2 * num) :
    passesWithCasting num den yes no chairYes = passes num den yes no := by
  unfold passesWithCasting
  split
  · next h =>
    subst h
    have hf : passes num den yes yes = false := by
      rcases Nat.eq_zero_or_pos yes with h0 | hp
      · simp [passes, h0]
      · have h1 : yes * den < yes * (2 * num) := Nat.mul_lt_mul_of_pos_left hq hp
        have h2 : num * (yes + yes) = yes * (2 * num) := by
          rw [Nat.two_mul, Nat.mul_add, Nat.mul_add, Nat.mul_comm num yes]
        have : ¬ (yes * den ≥ num * (yes + yes)) := by omega
        simp [passes, this]
    cases chairYes <;> simp [hf]
  · rfl

/-! ## Art. 11 — general recognition criteria -/

/-- Source: Portaria 194/2014 [decreto] art. 11 (vigor 1900-01-01). Recognition requires every general criterion
of n.º 1 (a–i), every capacity of n.º 2 (a–i, with a continuity plan of at least five years under i)) and
every demonstration of n.º 3 (a–j). -/
def generalCriteriaMet (n1 : Fin 9 → Bool) (n2 : Fin 9 → Bool) (n3 : Fin 10 → Bool)
    (continuityPlanHorizonYears : Nat) : Bool :=
  decide (∀ i, n1 i = true) && decide (∀ i, n2 i = true) && decide (∀ i, n3 i = true) &&
  decide (5 ≤ continuityPlanHorizonYears)

/-- A single failed criterion defeats recognition. -/
theorem one_failed_criterion_blocks (n1 n2 : Fin 9 → Bool) (n3 : Fin 10 → Bool) (h : Nat) (i : Fin 10)
    (hi : n3 i = false) : generalCriteriaMet n1 n2 n3 h = false := by
  have : ¬ (∀ j, n3 j = true) := fun hall => by simp [hall i] at hi
  simp [generalCriteriaMet, this]

/-! ## Art. 13-A — governance and financing model -/

/-- Source: Portaria 194/2014 [decreto] art. 13-A (vigor 2026-07-01). Last day for the despacho defining the
governance and financing model: 180 days from the (input) start date. -/
def governanceDeadline (start : Date) : Date := Date.addDays start 180

/-- Source: Portaria 194/2014 [decreto] art. 13-A (vigor 2026-07-01). Despacho issued in time. -/
def governanceDespachoTimely (start issued : Date) : Bool := decide (issued ≤ governanceDeadline start)

/-! ## Anexo art. 2 — priority areas -/

/-- Source: Portaria 194/2014 [anexo] art. 2 (vigor 2026-07-01). The despacho defining priority areas for year
`year` must be issued by 31 December of the previous year. -/
def areasDespachoDeadline (year : Nat) : Date := ⟨year - 1, 12, 31⟩

/-- Source: Portaria 194/2014 [anexo] art. 2 (vigor 2026-07-01). Areas despacho timely: Commission proposal,
articulation with DE-SNS, and issued by the deadline. -/
def areasDespachoTimely (year : Nat) (issued : Date) (commissionProposal articulatedWithDESNS : Bool) : Bool :=
  commissionProposal && articulatedWithDESNS && decide (issued ≤ areasDespachoDeadline year)

/-! ## Anexo art. 4-A — later applications -/

/-- Source: Portaria 194/2014 [anexo] art. 4-A n.º 1 (vigor 2017-02-03). A later application may be assessed only
once three years have run from the initial application deadline in the opening notice. -/
def laterApplicationAdmissible (initialDeadline submitted : Date) : Bool :=
  decide (addYears initialDeadline 3 < submitted)

/-- Source: Portaria 194/2014 [anexo] art. 4-A n.ºs 2-3 (vigor 2017-02-03). Evidence must cover the criteria of the
initial notice and, where newer general/specific criteria were published for the area, those too. -/
def laterApplicationEvidenceComplete (meetsInitialCriteria newerCriteriaPublished meetsNewerCriteria : Bool) :
    Bool :=
  meetsInitialCriteria && (!newerCriteriaPublished || meetsNewerCriteria)

/-- Source: Portaria 194/2014 [anexo] art. 4-A (vigor 2017-02-03). Later application can be assessed. -/
def laterApplicationAssessable (initialDeadline submitted : Date)
    (meetsInitial newerPublished meetsNewer : Bool) : Bool :=
  laterApplicationAdmissible initialDeadline submitted &&
  laterApplicationEvidenceComplete meetsInitial newerPublished meetsNewer

/-- An application lodged on the third anniversary itself is still too early. -/
theorem third_anniversary_too_early (d : Date) : laterApplicationAdmissible d (addYears d 3) = false := by
  simp only [laterApplicationAdmissible, decide_eq_false_iff_not]
  exact Nat.lt_irrefl _

end Law.Acts.Portaria_194_2014.P007
