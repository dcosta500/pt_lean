import Law.Common

/-!
# DLR 22/2012/A batch 014 — Azores teacher recruitment regulation (anexo): fixed-term contracts
(arts. 22, 23) and the school-level job offer, "oferta de escola" (art. 25)

## Articles formalized (text read from `data/dre.sqlite3`)
* `[anexo] art. 22`: who may hold a fixed-term teaching contract and for which needs (n.º 1), the two
  placement kinds (n.º 2), the duty to state preferences per unidade orgânica for incomplete
  timetables / temporary substitution (n.º 4), nullity of non-conforming contracts (n.º 5), access of
  public workers on long unpaid leave (n.º 6).
* `[anexo] art. 23`: date of effect (n.os 1, 2, 4), acceptance within 2 working days and presentation
  on the next working day (n.os 3, 4), the two-school-year bar (n.os 5, 6), 30-day minimum (n.º 7),
  annual contract ends 31 August (n.º 8), exceptional prorogation (n.º 9), index change on day 1 of
  the next month (n.º 10), renewal needs a communication (n.º 11), end of substitution contracts
  (n.os 12–14).
* `[anexo] art. 25`: when a unidade orgânica may contract by oferta de escola (n.º 1), mandatory
  notice contents and a reclamação period of at least 2 working days (n.º 2), the six priority
  categories (n.º 3), the ordering criteria (n.º 5), admission and the exceptional despacho (n.os 5,
  6), the 31 August service-time cut-off (n.º 8).

## Modelling choices
* Working days are counted as ordinals (`Nat`) on a working-day calendar the regulation does not give;
  for art. 23 n.º 3 day 1 is the first working day after the communication of the placement.
* School year `y` runs from 1 September of `y` to 31 August of `y + 1` (art. 23 n.os 2 and 8).
* Judgement facts (habilitação, "motivo atendível", despachos, scientific area of a degree, being in
  the evaluation window of art. 23 n.º 14, placement within 10 working days of the second term) are
  `Bool` inputs. The graduação of arts. 10/11 is an input (thousandths of a valor).
* Art. 22 n.os 3 (free choice of preferences) and the procedural parts of art. 25 n.os 9–10
  (substitutes return to the centralised list as in art. 24 n.º 3; disciplinary liability) carry no
  computable condition beyond what is encoded.

## Theorems
* `effect_readings_differ` (note): art. 23 n.º 4 says the contract takes effect on the date of the
  impediment request, n.º 2 says no contract placed before 1 September takes effect before it. Read
  with n.º 1 ("sem prejuízo ... n.º 4"), n.º 4 only replaces the presentation date and the
  1 September floor still applies (`effectDate`); the other reading gives August effects.
* `effect_ge_sep1`: under the adopted reading no contract placed before 1 September takes effect
  earlier.
* `bar_two_years`: the art. 23 n.º 5 bar covers exactly the year of placement and the next.
* `subst_cliff_may31`: art. 23 n.º 13 — a titular returning on 31 May ends the substitute's contract
  3 working days later; returning on 1 June keeps it until 31 August.
* `n13_unreachable_for_short_school_offer`: an oferta de escola filled under the "≤ 14 hours" branch
  of art. 25 n.º 1 can never reach the art. 23 n.º 13 extension (≥ 15 hours).
* `subst_may_end_before_30_days` (note): art. 23 n.º 7's 30-day minimum binds the term at signature,
  not the actual end under n.º 12.
* `ordering_conflict` (FINDING): art. 25 n.º 3 orders candidates "de acordo com os critérios de
  graduação constantes dos artigos 10.º e 11.º" (graduação, then global service, professional
  classification, age — art. 10 n.º 3), n.º 5 orders them, "nos critérios previstos nos números
  anteriores", by service in the group first. Two category-a) candidates are ranked in opposite
  orders. Resolved only by reading n.º 5 as applying just where arts. 10/11 give no graduação
  (categories e), f)).
* `category_gap_literal` (note): if "sem habilitação legal para a docência" in n.º 3 e), f) means no
  teaching qualification at all, a professionally qualified teacher of another group with < 2 years in
  the group (fails d)) falls in no category, while an unqualified graduate with the same degree is in
  f). Read as "no qualification for the group a concurso" (like a)–d)) there is no gap; kept as note.
* `service_cutoff_before`: the art. 25 n.º 8 cut-off is always strictly before the application.

## Notes (not findings)
* Art. 22 n.º 6 admits workers on long unpaid leave whose post "se encontre ocupado ou ... não seja
  ocupado durante o período de gozo da licença": the only excluded case is a post occupied during the
  leave and free now (`lsrldEligible`).
* Art. 23 n.º 11 speaks of "renovação" of the contracts of n.º 9, which speaks of "prorrogação".
* Art. 23 n.º 13 is applied before n.º 14 when both could apply (return after 31 May during an
  interruption); n.º 14 restricts only "prorrogação da vigência do contrato a que se refere o n.º 12".
-/

namespace Law.Acts.DLR_22_2012_A.P014
open Law

/-! ## Art. 22 -/

inductive Habilitacao
  | profissional
  | propria
  | nenhuma
  deriving DecidableEq, Repr

def Habilitacao.forTeaching : Habilitacao → Bool
  | .profissional | .propria => true
  | .nenhuma => false

/-- Source: DLR 22/2012/A [anexo] art. 22 n.º 1 (vigor 2026-01-22). Fixed-term teaching needs a
professional or own teaching qualification and a need not met by quadros or due to temporary absence. -/
def mayHoldFixedTerm (h : Habilitacao) (unmetByQuadros temporaryAbsence : Bool) : Bool :=
  h.forTeaching && (unmetByQuadros || temporaryAbsence)

/-- Source: DLR 22/2012/A [anexo] art. 22 n.º 2 (vigor 2026-01-22). The two placement kinds. -/
inductive PlacementKind
  | schoolYear
  | substitution
  deriving DecidableEq, Repr

/-- Source: DLR 22/2012/A [anexo] art. 22 n.º 4 (vigor 2026-01-22). Placement in an incomplete
timetable or temporary substitution requires the preference per unidade orgânica stated at application. -/
def mayBePlacedIn (incomplete : Bool) (kind : PlacementKind) (preferenceStatedAtApplication : Bool) : Bool :=
  !(incomplete || kind == .substitution) || preferenceStatedAtApplication

/-- Source: DLR 22/2012/A [anexo] art. 22 n.º 5 (vigor 2026-01-22). Contracts not complying with the
Regulamento are null. -/
def contractValid (compliesWithRegulamento : Bool) : Bool := compliesWithRegulamento

/-- Source: DLR 22/2012/A [anexo] art. 22 n.º 6 (vigor 2026-01-22). A public worker on long unpaid leave
may apply if return was requested and the post is occupied or was not occupied during the leave. -/
def lsrldEligible (onLongUnpaidLeave requestedReturn postOccupiedNow postOccupiedDuringLeave : Bool) : Bool :=
  onLongUnpaidLeave && requestedReturn && (postOccupiedNow || !postOccupiedDuringLeave)

/-- The only post situation art. 22 n.º 6 excludes. -/
theorem lsrld_only_exclusion (now during : Bool) :
    lsrldEligible true true now during = false ↔ (now = false ∧ during = true) := by
  cases now <;> cases during <;> decide

/-! ## Art. 23 -/

def sep1 (y : Nat) : Date := ⟨y, 9, 1⟩
def aug31End (y : Nat) : Date := ⟨y + 1, 8, 31⟩

def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 1, n.º 2, n.º 4 (vigor 2026-01-22). Date of effect: the
presentation date, or the impediment-request date in the n.º 4 case; for placements before 1 September
of school year `y`, not before 1 September. -/
def effectDate (y : Nat) (placement presentation : Date) (impedimentRequest : Option Date) : Date :=
  let base := impedimentRequest.getD presentation
  if placement < sep1 y then maxDate base (sep1 y) else base

/-- Alternative reading: the n.º 4 date overrides the n.º 2 floor. -/
def effectDateN4Overrides (y : Nat) (placement presentation : Date) (impedimentRequest : Option Date) : Date :=
  match impedimentRequest with
  | some r => r
  | none => if placement < sep1 y then maxDate presentation (sep1 y) else presentation

theorem effect_ge_sep1 (y : Nat) (p q : Date) (r : Option Date) (h : p < sep1 y) :
    sep1 y ≤ effectDate y p q r := by
  unfold effectDate maxDate
  simp only [h, if_true]
  split
  · exact Nat.le_refl _
  · rename_i h2
    show (sep1 y).key ≤ _
    have : ¬ (r.getD q).key ≤ (sep1 y).key := h2
    omega

theorem effect_readings_differ :
    effectDate 2025 ⟨2025, 8, 18⟩ ⟨2025, 9, 1⟩ (some ⟨2025, 8, 19⟩) = ⟨2025, 9, 1⟩ ∧
    effectDateN4Overrides 2025 ⟨2025, 8, 18⟩ ⟨2025, 9, 1⟩ (some ⟨2025, 8, 19⟩) = ⟨2025, 8, 19⟩ := by
  decide

/-- Response of a placed candidate; working days counted from the day after the communication. -/
structure Response where
  acceptWD : Option Nat
  presentWD : Option Nat
  impedimentRequestWD : Option Nat
  /-- doença, parentalidade, acidente de trabalho or other clinically proven cause -/
  impedimentQualifying : Bool
  /-- recognised by despacho of the diretor regional -/
  impedimentRecognised : Bool

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 3 (vigor 2026-01-22). Written acceptance within two
working days counted from the day after the communication. -/
def acceptedInTime (r : Response) : Bool :=
  match r.acceptWD with
  | some k => k ≤ 2
  | none => false

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 4 (vigor 2026-01-22). Presentation by the first working
day after the acceptance period (day 3). -/
def presentedInTime (r : Response) : Bool :=
  match r.presentWD with
  | some p => p ≤ 3
  | none => false

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 4 (vigor 2026-01-22). A qualifying impediment, requested
within the acceptance period and recognised by despacho, prevents annulment. -/
def impedimentSaves (r : Response) : Bool :=
  r.impedimentQualifying && r.impedimentRecognised &&
    (match r.impedimentRequestWD with
     | some k => k ≤ 2
     | none => false)

inductive Outcome
  | noResponse
  | contracted
  | contractedFromRequest
  | annulled
  deriving DecidableEq, Repr

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 3, n.º 4 (vigor 2026-01-22). Outcome of a placement. -/
def outcome (r : Response) : Outcome :=
  if !acceptedInTime r then .noResponse
  else if presentedInTime r then .contracted
  else if impedimentSaves r then .contractedFromRequest
  else .annulled

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 5, n.º 6 (vigor 2026-01-22). A candidate who does not
respond or misses the contract without an atendível motive is barred, in school years `y` and `y+1`,
from serving in the Azores public network and from the concursos of those years. -/
def barred (y : Nat) (r : Response) (motivoAtendivel : Bool) (z : Nat) : Bool :=
  (outcome r == .noResponse || outcome r == .annulled) && !motivoAtendivel && (z == y || z == y + 1)

theorem bar_two_years (y z : Nat) (r : Response) (h : barred y r false y = true) :
    barred y r false z = true ↔ (z = y ∨ z = y + 1) := by
  unfold barred at *
  simp only [Bool.and_eq_true, Bool.not_false, Bool.or_eq_true, beq_iff_eq] at *
  constructor
  · intro h'; exact h'.2
  · intro h'; exact ⟨h.1, h'⟩

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 7 (vigor 2026-01-22). The contract runs for the period the
post is vacant or available, never less than 30 days (`none`: cannot be contracted). -/
def contractDays (vacancyDays : Nat) : Option Nat :=
  if 30 ≤ vacancyDays then some vacancyDays else none

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 8 (vigor 2026-01-22). A school-year contract runs until
31 August of the school year. -/
def schoolYearContractEnd (y : Nat) : Date := aug31End y

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 9 (vigor 2026-01-22). Exceptional prorogation of a
contract shorter than one year, at most to the end of the school year, by despacho on a reasoned
proposal made at least two working days in advance. -/
def prorogationOk (y : Nat) (shorterThanYear reasonedProposal despacho : Bool)
    (proposalWD termWD : Nat) (newEnd : Date) : Bool :=
  shorterThanYear && reasonedProposal && despacho && decide (proposalWD + 2 ≤ termWD) &&
    decide (newEnd ≤ aug31End y)

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 10 (vigor 2026-01-22). Acquiring the professional
qualification changes the salary index from day 1 of the month after it is proven. -/
def indexChangeDate (proof : Date) : Date :=
  if proof.m = 12 then ⟨proof.y + 1, 1, 1⟩ else ⟨proof.y, proof.m + 1, 1⟩

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 11 (vigor 2026-01-22). Renewal of the n.º 9 contracts
depends on communication to the contracted teacher by the management organ. -/
def renewed (communicated : Bool) : Bool := communicated

/-- Facts about a temporary-substitution contract when the titular returns. -/
structure SubstFacts where
  schoolYear : Nat
  titularReturn : Date
  effectiveWorkDays : Nat
  placedWithin10WDOfSecondTerm : Bool
  weeklyHours : Nat
  returnDuringInterruption : Bool
  /-- during the evaluation work or the 15 consecutive days right before it -/
  inEvaluationWindow : Bool

inductive SubstEnd
  | workingDaysAfterReturn (k : Nat)
  | endOfSchoolYear
  | endOfEvaluation
  deriving DecidableEq, Repr

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 13 (vigor 2026-01-22). Return after 31 May with ≥ 150 days
of effective work or placement within 10 working days of the second term, ≥ 15 weekly hours. -/
def n13Applies (f : SubstFacts) : Bool :=
  decide ((⟨f.schoolYear + 1, 5, 31⟩ : Date) < f.titularReturn) &&
    (decide (150 ≤ f.effectiveWorkDays) || f.placedWithin10WDOfSecondTerm) &&
    decide (15 ≤ f.weeklyHours)

/-- Source: DLR 22/2012/A [anexo] art. 23 n.º 12, n.º 13, n.º 14 (vigor 2026-01-22). End of a
substitution contract: 3 working days after the titular's return; to the end of the school year in the
n.º 13 case; during an interruption no extension, unless in the evaluation window (until the end of
the evaluation). -/
def substEnd (f : SubstFacts) : SubstEnd :=
  if n13Applies f then .endOfSchoolYear
  else if f.returnDuringInterruption then
    (if f.inEvaluationWindow then .endOfEvaluation else .workingDaysAfterReturn 0)
  else .workingDaysAfterReturn 3

def baseFacts (ret : Date) : SubstFacts :=
  { schoolYear := 2025, titularReturn := ret, effectiveWorkDays := 160,
    placedWithin10WDOfSecondTerm := false, weeklyHours := 22,
    returnDuringInterruption := false, inEvaluationWindow := false }

theorem subst_cliff_may31 :
    substEnd (baseFacts ⟨2026, 5, 31⟩) = .workingDaysAfterReturn 3 ∧
    substEnd (baseFacts ⟨2026, 6, 1⟩) = .endOfSchoolYear := by
  decide

/-- Art. 23 n.º 7 binds the term at signature, not the actual end under n.º 12: a substitute
contracted for 30 days whose titular returns on day 5 stops 3 working days later. -/
theorem subst_may_end_before_30_days :
    contractDays 30 = some 30 ∧
    substEnd { baseFacts ⟨2025, 10, 6⟩ with effectiveWorkDays := 5 } = .workingDaysAfterReturn 3 := by
  decide

/-! ## Art. 25 -/

/-- Source: DLR 22/2012/A [anexo] art. 25 n.º 1 (vigor 2026-01-22). Oferta de escola: centralised list
exhausted or timetable ≤ 14 weekly hours, prior authorisation, candidate meets the requirements. -/
def schoolOfferAllowed (centralExhausted : Bool) (weeklyHours : Nat)
    (priorAuthorisation meetsRequirements : Bool) : Bool :=
  (centralExhausted || decide (weeklyHours ≤ 14)) && priorAuthorisation && meetsRequirements

/-- A substitution filled by oferta de escola only through the "≤ 14 hours" branch never gets the
art. 23 n.º 13 extension. -/
theorem n13_unreachable_for_short_school_offer (f : SubstFacts) (auth req : Bool)
    (h : schoolOfferAllowed false f.weeklyHours auth req = true) :
    substEnd f ≠ .endOfSchoolYear := by
  have hh : f.weeklyHours ≤ 14 := by
    unfold schoolOfferAllowed at h
    simp only [Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at h
    exact h.1.1
  have hn : n13Applies f = false := by
    unfold n13Applies
    have : decide (15 ≤ f.weeklyHours) = false := by simp; omega
    simp [this]
  unfold substEnd
  simp only [hn]
  cases f.returnDuringInterruption <;> cases f.inEvaluationWindow <;> simp

structure Notice where
  natureAndLaw : Bool
  placeAndHours : Bool
  functionalContent : Bool
  applicationMode : Bool
  reclamacaoWD : Nat

/-- Source: DLR 22/2012/A [anexo] art. 25 n.º 2 (vigor 2026-01-22). The BEP-Açores notice must contain
items a)–d) and a reclamação period of at least two working days (e)). -/
def noticeValid (n : Notice) : Bool :=
  n.natureAndLaw && n.placeAndHours && n.functionalContent && n.applicationMode &&
    decide (2 ≤ n.reclamacaoWD)

structure Candidate where
  /-- qualification for the recruitment group a concurso -/
  habInGroup : Habilitacao
  /-- holds any legal teaching qualification (any group) -/
  anyTeachingQualification : Bool
  profOtherGroupSameScientificBase : Bool
  profOtherGroup : Bool
  yearsInGroup : Nat
  higherDegree : Bool
  masterTeachingSecondYear : Bool
  /-- ECTS in the scientific area of each discipline of the timetable (the minimum) -/
  ectsInArea : Nat
  graduacao : Nat
  daysInGroup : Nat
  globalDays : Nat
  professionalClass : Nat
  academicClass : Nat
  ageDays : Nat

/-- Source: DLR 22/2012/A [anexo] art. 25 n.º 3 (vigor 2026-01-22). Priority category a)–f) (1–6),
non-cumulative, highest applicable wins; `noQualGroupRelative` chooses the reading of "sem habilitação
legal para a docência" (relative to the group a concurso, or absolute). -/
def category (noQualGroupRelative : Bool) (c : Candidate) : Option Nat :=
  let noQual := if noQualGroupRelative then c.habInGroup == .nenhuma else !c.anyTeachingQualification
  if c.habInGroup == .profissional then some 1
  else if c.habInGroup == .propria then some 2
  else if c.profOtherGroupSameScientificBase then some 3
  else if c.profOtherGroup && decide (2 ≤ c.yearsInGroup) then some 4
  else if noQual && c.higherDegree && (decide (3 ≤ c.yearsInGroup) || c.masterTeachingSecondYear) then some 5
  else if noQual && c.higherDegree && decide (60 ≤ c.ectsInArea) then some 6
  else none

/-- Source: DLR 22/2012/A [anexo] art. 25 n.º 5, n.º 6 (vigor 2026-01-22). Admission: a category, or
an exceptional despacho (which may cover a non-higher degree in the scientific area). -/
def admitted (reading : Bool) (c : Candidate) (exceptionalDespacho : Bool) : Bool :=
  (category reading c).isSome || exceptionalDespacho

def qualifiedOtherGroup : Candidate :=
  { habInGroup := .nenhuma, anyTeachingQualification := true, profOtherGroupSameScientificBase := false,
    profOtherGroup := true, yearsInGroup := 1, higherDegree := true, masterTeachingSecondYear := false,
    ectsInArea := 90, graduacao := 0, daysInGroup := 365, globalDays := 3650, professionalClass := 15000,
    academicClass := 15000, ageDays := 15000 }

def unqualifiedGraduate : Candidate :=
  { qualifiedOtherGroup with
    anyTeachingQualification := false
    profOtherGroup := false
    globalDays := 365 }

theorem category_gap_literal :
    category false qualifiedOtherGroup = none ∧ category false unqualifiedGraduate = some 6 ∧
    category true qualifiedOtherGroup = some 6 := by
  decide

/-- Strict lexicographic "greater" on keys. -/
def lexGt : List Nat → List Nat → Bool
  | a :: as, b :: bs => a > b || (a == b && lexGt as bs)
  | _, _ => false

/-- Source: DLR 22/2012/A [anexo] art. 10 n.º 2, n.º 3 (vigor 2026-01-22). Decreasing graduação; ties by
more global service, higher professional classification, older age. -/
def beforeByGraduacao (a b : Candidate) : Bool :=
  lexGt [a.graduacao, a.globalDays, a.professionalClass, a.ageDays]
        [b.graduacao, b.globalDays, b.professionalClass, b.ageDays]

/-- Source: DLR 22/2012/A [anexo] art. 25 n.º 5 (vigor 2026-01-22). Ordering by service in the group or
discipline, global service, academic classification, age (older first). -/
def beforeByN5 (a b : Candidate) : Bool :=
  lexGt [a.daysInGroup, a.globalDays, a.academicClass, a.ageDays]
        [b.daysInGroup, b.globalDays, b.academicClass, b.ageDays]

/-- Source: DLR 22/2012/A [anexo] art. 25 n.º 3 (vigor 2026-01-22). Within the same category,
candidates are ordered by the graduação criteria of arts. 10 and 11. -/
def beforeN3 (a b : Candidate) : Bool :=
  match category true a, category true b with
  | some x, some y => x < y || (x == y && beforeByGraduacao a b)
  | some _, none => true
  | _, _ => false

def candA : Candidate :=
  { habInGroup := .profissional, anyTeachingQualification := true, profOtherGroupSameScientificBase := false,
    profOtherGroup := false, yearsInGroup := 2, higherDegree := true, masterTeachingSecondYear := false,
    ectsInArea := 0, graduacao := 18000, daysInGroup := 730, globalDays := 730, professionalClass := 16000,
    academicClass := 15000, ageDays := 10000 }

def candB : Candidate :=
  { candA with graduacao := 17000, daysInGroup := 1460, globalDays := 1460, professionalClass := 12000 }

/-- FINDING: art. 25 n.º 3 and n.º 5 rank two category-a) candidates in opposite orders. -/
theorem ordering_conflict :
    category true candA = some 1 ∧ category true candB = some 1 ∧
    beforeN3 candA candB = true ∧ beforeByN5 candB candA = true := by
  decide

/-- Source: DLR 22/2012/A [anexo] art. 25 n.º 8 (vigor 2026-01-22). Service time counts up to the
31 August preceding the application. -/
def serviceCutoff (application : Date) : Date :=
  if (⟨application.y, 8, 31⟩ : Date) < application then ⟨application.y, 8, 31⟩
  else ⟨application.y - 1, 8, 31⟩

theorem service_cutoff_before (a : Date) (h : 1 ≤ a.y) : serviceCutoff a < a := by
  unfold serviceCutoff
  split
  · assumption
  · rename_i h2
    show Date.key _ < Date.key _
    have : ¬ (Date.key ⟨a.y, 8, 31⟩ < a.key) := h2
    simp only [Date.key] at *
    omega

end Law.Acts.DLR_22_2012_A.P014
