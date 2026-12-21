import Law.Common
import Law.Penal.Frames

/-!
# Lei 174/1999 (Lei do Serviço Militar), batch 013: reserves, recruitment, effective service, dispensations,
# support measures and penalties

## Articles formalized
1 (subjection period), 3 (forms of effective service), 4 (reserva de recrutamento), 5 (reserva de
disponibilidade), 11 (Dia da Defesa Nacional), 13 (minimum age of normal recruitment), 16 and 20 (classification,
notice, appeal), 21 (compelidos), 28 (contract duration), 29 (age limits for contract), 31 (voluntariado
duration), 32 (passage to contract), 34 (convocation), 35 (refractários), 38 (dispensations, reserva de
recrutamento), 39 (dispensation, reserva de disponibilidade), 41 (amparos), 42 (amparo procedure),
54 e) f) (employment support), 55 e) (pension), 58 (contra-ordenações and crimes).

## Modelling choices and readings
* Dates are `Law.Date`; "idade" is completed years (`ageOn`, a 29 February birthday completes on 1 March in
  common years). "Ano em que completam N anos" is the calendar-year age `t.y - b.y` (`yearAge`).
* Periods "no prazo de N dias" / "antecedência mínima de N dias" are naturals (days elapsed since the trigger,
  or days of notice) counted by the caller; the text gives no calendar rule.
* Art. 4 "dos 18 aos 35 anos de idade" is read inclusively (R1, `inReservaRecrutamento`: 18 ≤ age ≤ 35); the
  exclusive reading (R2, age < 35) is `inReservaRecrutamentoExcl`.
* Art. 5 n.º 1 "idade limite dos deveres militares" is read as the end of the art. 1 n.º 6 period; the six years
  of n.º 3 run from the end of effective service to the same day six years later.
* Art. 11 n.º 4 "enquanto a mantenham" is read as: while the citizen's completed age is 18.
* Art. 29 "idades limite" is read as completed age ≤ the limit; a doctor with the internato geral also holds a
  licenciatura and takes the highest limit applicable (letters are alternative, the most specific first).
* Art. 34 n.º 1 "períodos de 4 meses prorrogáveis até ao máximo de 12 meses" is read as 1 to 3 periods of
  4 months. Art. 34 n.º 5 b) "ordem sucessiva de faixas etárias" is read youngest cohort first (the text does
  not say); c) is a tie-break inside the same cohort.
* Art. 58: durations in days with `Law.Penal.Frames.month`/`year` (30/360); "até X" frames take the general
  minimum of CP art. 41 (`Frames.effLo`). The war aggravation of n.º 5 ("agravada em um terço nos seus limites
  mínimo e máximo") is kept exact by scaling by 3 (`warAgg3`). Severity under n.º 11 is compared by the prison
  maximum. The coima amounts of n.ºs 1 and 6 are fixed in the regulation (not in the DB text) and are parameters.
* Facts left to judgment (necessity of the Armed Forces, "indispensável", "perigo de guerra", "incompatível com o
  serviço") are `Bool` inputs.

## Findings
* `reserve_convocable_outside_subjection` (art. 4 with art. 34 n.º 1 and art. 1 n.º 6): depends on
  the reading. Art. 1 n.º 6 ends the period of subjection to military obligations on «o último dia
  do ano em que completam 35 anos de idade», while art. 4 puts in the reserva de recrutamento,
  convocable under art. 34 n.º 1, «os cidadãos portugueses dos 18 aos 35 anos de idade».
  - "Aos 35" is inclusive (completed age 35, `inReservaRecrutamento`) and art. 4 is not limited by
    art. 1 n.º 6: a citizen born late in the year is still 35 for most of the following year,
    outside the period of art. 1 n.º 6, yet in the reserve and convocable.
  - The reserve ends when the citizen completes 35 (`inReservaRecrutamentoExcl`): it stays inside
    the period (`reserve_excl_within_subjection`). The same holds if art. 1 n.º 6, the general rule
    on the period, limits art. 4; no theorem encodes that variant. No defect.

## Notes (not findings)
* `ddn_window_within_subjection`: the art. 11 n.º 4 window always lies inside the art. 1 n.º 6 period (art. 57
  imposes the duty only "enquanto sujeito aos deveres militares"); its length depends on the birthday
  (`ddn_window_length_depends_on_birthday`: about one year for a 1 January birthday, about two for 31 December).
* `classification_appeal_may_outlast_incorporation`: with minimum notices (classification 40 days, art. 20 n.º 1;
  incorporation 60 days, art. 34 n.º 1), the 5 + 30 days of an art. 16 n.º 3 appeal can end after incorporation.
* `amparo_recruitment_reserve_never_convocable`: art. 41 n.º 2 limits amparos to art. 34 n.º 6 b), which only
  covers the reserva de disponibilidade, so an amparo in the reserva de recrutamento cannot be convoked at all,
  nor volunteer under art. 34 n.º 7. This looks intended (protection of the family's provider).
* `pension_ordinary_path`: the art. 55 e) pension (20 years) is out of reach of voluntariado (12 months) plus an
  ordinary contract (≤ 6 years) unless the instruction period alone were ≥ 156 months; only an art. 28 n.º 3
  regime (up to 20 years) reaches it.
* `attempt_not_punishable_peace` / `attempt_n4_punishable_war`: no crime of art. 58 has a maximum above 3 years,
  so under CP art. 23 n.º 1 no attempt is punishable in peacetime; the war aggravation of n.º 5 lifts n.º 4 to
  4 years and makes its attempt punishable.
* Art. 38 n.º 3 e) measures police service by the period «previsto para o serviço efectivo a que alude o presente
  artigo», while f) says «artigo 34.º»; art. 38 sets no period, so e) is read as art. 34 too (drafting slip).
* Art. 34 n.º 5: an 18-year-old non-defaulter is in the reserve but in no preference class (b) starts at 19).

## Left out
Arts. 1 n.ºs 1–3, 3 n.ºs 1, 3, 4, 7, 11 n.ºs 1–2, 54 a)–d), g)–i), 55 a)–d) (descriptive or
non-exhaustive lists with no decidable condition); 34 n.º 3 (financial equivalence).
-/

namespace Law.Acts.Lei_174_1999.P013

open Law
open Law.Penal.Frames (month year effLo attemptPunishable)

/-! ## Ages -/

/-- Completed years of age on `t` of a citizen born on `b`. -/
def ageOn (b t : Date) : Nat :=
  if t.m < b.m ∨ (t.m = b.m ∧ t.d < b.d) then t.y - b.y - 1 else t.y - b.y

/-- Age reached during the calendar year of `t` ("ano em que completam N anos"). -/
def yearAge (b t : Date) : Nat := t.y - b.y

/-! ## Art. 1 — subjection period; peacetime voluntariness -/

/-- Source: Lei 174/1999 [corpo] art. 1 n.º 6 (vigor 1900-01-01). Subjection to military obligations from
1 January of the year the citizen turns 18 to 31 December of the year he turns 35. -/
def subjectToObligations (b t : Date) : Prop := b.y + 18 ≤ t.y ∧ t.y ≤ b.y + 35

instance (b t : Date) : Decidable (subjectToObligations b t) := by
  unfold subjectToObligations; infer_instance

/-- Source: Lei 174/1999 [corpo] art. 1 n.ºs 4–5 (vigor 1900-01-01). Service is voluntary in peacetime, save the
recruitment duties and service by convocation or mobilization. `true` = service may only be voluntary. -/
def serviceOnlyVoluntary (peace convocationOrMobilization : Bool) : Bool :=
  peace && !convocationOrMobilization

/-! ## Art. 3 — forms of effective service; arts. 31–32 voluntariado -/

/-- Source: Lei 174/1999 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The four forms of effective service. -/
inductive Regime | quadrosPermanentes | contrato | voluntariado | convocacao
  deriving DecidableEq, Repr

/-- Source: Lei 174/1999 [corpo] art. 3 n.ºs 3–6 (vigor 1900-01-01). Only service by convocation or
mobilization is not voluntarily assumed. -/
def Regime.voluntary : Regime → Bool
  | .convocacao => false
  | _ => true

/-- Source: Lei 174/1999 [corpo] art. 3 n.º 5 (vigor 1900-01-01); Lei 174/1999 [corpo] art. 31 (vigor 1900-01-01).
Voluntariado lasts 12 months, the instruction period included. -/
def voluntariadoMonths : Nat := 12

/-- Source: Lei 174/1999 [corpo] art. 3 n.º 5 (vigor 1900-01-01); Lei 174/1999 [corpo] art. 32 n.º 1
(vigor 1900-01-01). After the voluntariado term the military may (on request) pass to contract. -/
def mayPassToContract (from_ : Regime) (monthsServed : Nat) (requested : Bool) : Bool :=
  from_ == .voluntariado && voluntariadoMonths ≤ monthsServed && requested

/-- Source: Lei 174/1999 [corpo] art. 32 n.º 2 (vigor 1900-01-01). The application for contract is filed no later
than the 60th day before the end of the voluntariado. `daysBeforeEnd` = days between filing and the end. -/
def contractApplicationTimely (daysBeforeEnd : Nat) : Prop := 60 ≤ daysBeforeEnd

/-! ## Arts. 4–5 — reserves -/

/-- Source: Lei 174/1999 [corpo] art. 4 (vigor 1900-01-01). Reserva de recrutamento (reading R1, inclusive):
aged 18 to 35 and never in effective service in the ranks. -/
def inReservaRecrutamento (b t : Date) (servedInRanks : Bool) : Prop :=
  18 ≤ ageOn b t ∧ ageOn b t ≤ 35 ∧ servedInRanks = false

/-- Source: Lei 174/1999 [corpo] art. 4 (vigor 1900-01-01). Reading R2: "aos 35" exclusive (age < 35). -/
def inReservaRecrutamentoExcl (b t : Date) (servedInRanks : Bool) : Prop :=
  18 ≤ ageOn b t ∧ ageOn b t < 35 ∧ servedInRanks = false

/-- Source: Lei 174/1999 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Reserva de disponibilidade: ceased military
service, up to the age limit of military duties (art. 1 n.º 6). -/
def inReservaDisponibilidade (b t : Date) (ceasedService : Bool) : Prop :=
  ceasedService = true ∧ subjectToObligations b t

/-- Source: Lei 174/1999 [corpo] art. 5 n.º 3 (vigor 1900-01-01). For convocation the reserva de disponibilidade
covers the six years after the end of effective service, within the age limit of n.º 1. -/
def disponibilidadeForConvocation (b t endService : Date) (ceasedService : Bool) : Prop :=
  inReservaDisponibilidade b t ceasedService ∧ endService ≤ t ∧
    t ≤ ⟨endService.y + 6, endService.m, endService.d⟩

theorem reserve_year_bound (b t : Date) (s : Bool) (h : inReservaRecrutamento b t s) :
    b.y + 18 ≤ t.y ∧ t.y ≤ b.y + 36 := by
  unfold inReservaRecrutamento ageOn at h
  split at h <;> omega

/-- Finding that depends on the reading: if "aos 35" is inclusive (R1), a citizen in the reserva de
recrutamento (art. 4) can be outside the subjection period of art. 1 n.º 6. Born on 31 December
1990, on 1 June 2026 the citizen is 35 (in the reserve) but the period ended on 31 December 2025. If
the reserve ends when 35 is completed (R2), there is no defect: see
`reserve_excl_within_subjection`. -/
theorem reserve_convocable_outside_subjection :
    inReservaRecrutamento ⟨1990, 12, 31⟩ ⟨2026, 6, 1⟩ false ∧
      ¬ subjectToObligations ⟨1990, 12, 31⟩ ⟨2026, 6, 1⟩ := by
  unfold inReservaRecrutamento subjectToObligations ageOn; decide

/-- Exactly when R1 puts a citizen in the reserve outside the art. 1 n.º 6 period: in the calendar year after he
turned 35, before his birthday. -/
theorem reserve_outside_subjection_iff (b t : Date) :
    (inReservaRecrutamento b t false ∧ ¬ subjectToObligations b t) ↔
      (t.y = b.y + 36 ∧ (t.m < b.m ∨ (t.m = b.m ∧ t.d < b.d))) := by
  unfold inReservaRecrutamento subjectToObligations ageOn
  constructor
  · intro ⟨h, hn⟩
    split at h <;> omega
  · intro ⟨hy, hc⟩
    rw [if_pos hc]
    refine ⟨⟨?_, ?_, rfl⟩, ?_⟩ <;> omega

/-- On the exclusive reading R2 the reserve lies inside the subjection period. -/
theorem reserve_excl_within_subjection (b t : Date) (s : Bool) (h : inReservaRecrutamentoExcl b t s) :
    subjectToObligations b t := by
  unfold inReservaRecrutamentoExcl ageOn at h
  unfold subjectToObligations
  split at h <;> omega

/-! ## Art. 11 — Dia da Defesa Nacional -/

/-- Source: Lei 174/1999 [corpo] art. 11 n.º 4 (vigor 1900-01-01). The attendance duty may be met from 1 January
of the year the citizen turns 18 and while he is 18. -/
def ddnWindow (b t : Date) : Prop := b.y + 18 ≤ t.y ∧ ageOn b t ≤ 18

/-- Source: Lei 174/1999 [corpo] art. 11 n.º 3 (vigor 1900-01-01). The training lasts one day and ends with an
individual certificate of attendance. -/
def ddnDays : Nat := 1

theorem ddn_window_within_subjection (b t : Date) (h : ddnWindow b t) : subjectToObligations b t := by
  unfold ddnWindow ageOn at h
  unfold subjectToObligations
  split at h <;> omega

/-- Born 31 December: still in the window on 30 December two years after the window opened; born 1 January:
already out of it on 1 January one year after. -/
theorem ddn_window_length_depends_on_birthday :
    ddnWindow ⟨2000, 12, 31⟩ ⟨2019, 12, 30⟩ ∧ ¬ ddnWindow ⟨2000, 1, 1⟩ ⟨2019, 1, 1⟩ := by
  unfold ddnWindow ageOn; decide

/-! ## Arts. 13, 29 — ages for normal recruitment and contract -/

/-- Source: Lei 174/1999 [corpo] art. 13 (vigor 1900-01-01). Normal recruitment admits volunteers aged at least
18. -/
def normalRecruitmentOk (age : Nat) (volunteers : Bool) : Prop := 18 ≤ age ∧ volunteers = true

/-- Source: Lei 174/1999 [corpo] art. 29 (vigor 1900-01-01). Qualification classes of a) to c). -/
inductive Qualification | medicinaInternato | bachLic | outros
  deriving DecidableEq, Repr

/-- Source: Lei 174/1999 [corpo] art. 29 a)–c) (vigor 1900-01-01). Age limits for applying to contract: 30, 27,
24. -/
def contractAgeLimit : Qualification → Nat
  | .medicinaInternato => 30
  | .bachLic => 27
  | .outros => 24

/-- Source: Lei 174/1999 [corpo] art. 29 (vigor 1900-01-01); Lei 174/1999 [corpo] art. 13 (vigor 1900-01-01).
A contract applicant must be at least 18 and not above the limit for his qualification. -/
def contractApplicantAgeOk (q : Qualification) (age : Nat) : Prop := 18 ≤ age ∧ age ≤ contractAgeLimit q

/-! ## Arts. 16, 20, 21 — classification and selection -/

/-- Source: Lei 174/1999 [corpo] art. 16 n.ºs 1–2 (vigor 1900-01-01). Apto / Inapto, or awaiting classification
when none can be given during the tests. -/
inductive Classification | apto | inapto | aguarda
  deriving DecidableEq, Repr

/-- Source: Lei 174/1999 [corpo] art. 16 n.ºs 1–2 (vigor 1900-01-01); Lei 174/1999 [corpo] art. 20 n.º 2
(vigor 1900-01-01) (same rule for convoked citizens). -/
def classify (decidable fit : Bool) : Classification :=
  if !decidable then .aguarda else if fit then .apto else .inapto

/-- Source: Lei 174/1999 [corpo] art. 16 n.º 5 (vigor 1900-01-01); Lei 174/1999 [corpo] art. 20 n.º 5
(vigor 1900-01-01). Those found fit are proclaimed recruits. -/
def proclaimedRecruit (c : Classification) : Bool := c == .apto

/-- Source: Lei 174/1999 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Hierarchical appeal within 5 days. -/
def classificationAppealDays : Nat := 5
/-- Source: Lei 174/1999 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Decision within 30 days, on a new examination. -/
def classificationDecisionDays : Nat := 30

/-- Source: Lei 174/1999 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Citizens convoked under art. 34 n.º 1 are
notified at least 40 days before the classification tests. -/
def classificationNoticeOk (noticeDays : Nat) : Prop := 40 ≤ noticeDays

/-- Source: Lei 174/1999 [corpo] art. 21 (vigor 1900-01-01). Notified citizen who does not attend and does not
justify within 10 days, or refuses a test, is "compelido". `justifiedAfter` = days after the missed test. -/
def compelido (notified attended refused : Bool) (justifiedAfter : Option Nat) : Bool :=
  notified && (refused || (!attended && match justifiedAfter with
    | some d => decide (10 < d)
    | none => true))

/-- Source: Lei 174/1999 [corpo] art. 35 (vigor 1900-01-01). Convoked citizen who does not report for
incorporation and does not justify within 30 days is "refractário". -/
def refractario (reported : Bool) (justifiedAfter : Option Nat) : Bool :=
  !reported && match justifiedAfter with
    | some d => decide (30 < d)
    | none => true

/-! ## Art. 28 — contract duration -/

/-- Source: Lei 174/1999 [corpo] art. 28 n.ºs 1 and 3 (vigor 1900-01-01). Contract between 2 and 6 years; a
decree-law regime may raise the maximum, up to 20 years. Months; `dlMax` = maximum set by such a decree-law. -/
def contractMonthsOk (dlRegime : Option Nat) (months : Nat) : Prop :=
  24 ≤ months ∧ months ≤ (match dlRegime with
    | some dlMax => min dlMax (20 * 12)
    | none => 6 * 12)

/-- Source: Lei 174/1999 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Within the maximum the contract must be
renewed if a vacancy remains, the military asks for it and his service rating allows it. -/
def mustRenew (monthsAfterRenewal maxMonths : Nat) (vacancy wants ratingOk : Bool) : Bool :=
  decide (monthsAfterRenewal ≤ maxMonths) && vacancy && wants && ratingOk

/-- Source: Lei 174/1999 [corpo] art. 28 n.º 4 (vigor 1900-01-01). Instruction time is the probation period and
counts for every legal effect except the computation of the contract's duration. -/
def contractComputedMonths (serviceMonths instructionMonths : Nat) : Nat := serviceMonths - instructionMonths

/-! ## Art. 34 — convocation -/

/-- Reserve situation of a citizen for art. 34. -/
inductive Reserve | recrutamento | disponibilidade
  deriving DecidableEq, Repr

/-- Legal ground of a convocation under art. 34. -/
inductive Ground | n1 | n6a | n6b | n7offer
  deriving DecidableEq, Repr

/-- Source: Lei 174/1999 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Convocation from the reserva de recrutamento:
needs of the Armed Forces affected, notice ≥ 60 days, 1 to 3 periods of 4 months (max 12 months). -/
def convocationN1Ok (r : Reserve) (necessity : Bool) (noticeDays periods : Nat) : Prop :=
  r = .recrutamento ∧ necessity = true ∧ 60 ≤ noticeDays ∧ 1 ≤ periods ∧ 4 * periods ≤ 12

/-- Source: Lei 174/1999 [corpo] art. 34 n.º 2 (vigor 1900-01-01). The convocation decree-law enters into force
30 days after its publication. -/
def convocationInForce (published : Date) : Date := published.addDays 30

/-- Source: Lei 174/1999 [corpo] art. 34 n.º 6 a) (vigor 1900-01-01). Convocation from the reserva de
disponibilidade for refresher training or exercises: notice ≥ 60 days, total of all periods ≤ 2 months, while
the military duties last. -/
def convocationN6aOk (r : Reserve) (subject : Bool) (noticeDays monthsSoFar newMonths : Nat) : Prop :=
  r = .disponibilidade ∧ subject = true ∧ 60 ≤ noticeDays ∧ monthsSoFar + newMonths ≤ 2

/-- Source: Lei 174/1999 [corpo] art. 34 n.º 6 b) (vigor 1900-01-01). By Government decree in case of danger of
war or imminent or actual aggression, while it lasts and mobilization is not decreed. -/
def convocationN6bOk (r : Reserve) (warDanger mobilizationDecreed : Bool) : Prop :=
  r = .disponibilidade ∧ warDanger = true ∧ mobilizationDecreed = false

/-- Source: Lei 174/1999 [corpo] art. 34 n.ºs 1, 4, 6 and 7 (vigor 1900-01-01); Lei 174/1999 [corpo] art. 41
n.º 2 (vigor 1900-01-01). Which grounds are open: n.º 1 for the reserva de recrutamento; n.º 6 a), b) and n.º 7
(on offer) for the reserva de disponibilidade; those who served under n.º 1 (n.º 4) and amparos (art. 41 n.º 2)
only under n.º 6 b). -/
def groundOpen (r : Reserve) (servedUnderN1 amparo offered : Bool) : Ground → Bool
  | .n1 => r == .recrutamento && !servedUnderN1 && !amparo
  | .n6a => r == .disponibilidade && !servedUnderN1 && !amparo
  | .n6b => r == .disponibilidade
  | .n7offer => r == .disponibilidade && offered && !servedUnderN1 && !amparo

theorem amparo_recruitment_reserve_never_convocable (s o : Bool) (g : Ground) :
    groundOpen .recrutamento s true o g = false := by
  cases g <;> cases s <;> cases o <;> rfl

/-- Source: Lei 174/1999 [corpo] art. 34 n.º 5 (vigor 1900-01-01). Preference classes: a) unjustified defaulters
of military duties; b) from the year the citizen turns 19, by successive age cohorts; c) within b), the
unmarried. Key compared lexicographically, smaller = called first (youngest cohort first: reading). `none` =
in no preference class. -/
def priorityKey (defaulter married : Bool) (yAge : Nat) : Option (Nat × Nat × Nat) :=
  if defaulter then some (0, 0, 0)
  else if 19 ≤ yAge then some (1, yAge - 19, if married then 1 else 0)
  else none

/-- Source: Lei 174/1999 [corpo] art. 58 n.º 1 (vigor 2008-05-11). Missing the Dia da Defesa Nacional subjects
the citizen immediately to art. 34 n.º 5 a) (first preference class). -/
def defaulterForPriority (missedDDN otherUnjustifiedDefault : Bool) : Bool := missedDDN || otherUnjustifiedDefault

/-- With minimum notices the classification appeal (5 + 30 days after the tests) may still be pending at
incorporation. -/
theorem classification_appeal_may_outlast_incorporation :
    ∃ cls inc : Nat, classificationNoticeOk cls ∧ 60 ≤ inc ∧
      inc < cls + classificationAppealDays + classificationDecisionDays := by
  refine ⟨40, 60, ?_, ?_, ?_⟩ <;>
    simp [classificationNoticeOk, classificationAppealDays, classificationDecisionDays]

/-! ## Arts. 38–39 — dispensations -/

/-- Facts relevant to art. 38. -/
structure Art38Facts where
  hasHigherEdQualification : Bool
  yearAge : Nat
  inHigherEdWithSuccess : Bool
  apprenticeOrTraining : Bool
  permanentResidenceAbroad : Bool
  birthYear : Nat
  naturalizationYear : Option Nat
  servedAbroadAsOriginal : Bool
  clergyOrReligious : Bool
  policeMonths : Nat
  firefighterMonths : Nat
  soleCareChildUnder10 : Bool
  brotherIncorporated : Bool
  statusDispensation : Bool
  childOrSiblingFallenOrDisabled60 : Bool
  incompatibleSentence : Bool
  prolongedIllness : Bool

/-- Source: Lei 174/1999 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Grounds for postponing the classification
tests: higher-education entry qualification up to the year of turning 20, or attending higher education with
success; apprenticeship, training course or traineeship. -/
def adiamentoProvas (f : Art38Facts) : Bool :=
  (f.hasHigherEdQualification && decide (f.yearAge ≤ 20)) || f.inHigherEdWithSuccess || f.apprenticeOrTraining

/-- Source: Lei 174/1999 [corpo] art. 38 n.º 5 (vigor 1900-01-01). Grounds dispensing both the tests and
incorporation. -/
def dispensaAmbos (f : Art38Facts) : Bool :=
  f.statusDispensation || f.childOrSiblingFallenOrDisabled60 || f.incompatibleSentence || f.prolongedIllness

/-- Source: Lei 174/1999 [corpo] art. 38 n.º 3 (vigor 1900-01-01). Grounds dispensing the tests; `serviceMonths`
= period of effective service of the convocation (art. 34), compared with police (e) and firefighter (f)
service. -/
def dispensaProvas (f : Art38Facts) (serviceMonths : Nat) : Bool :=
  f.permanentResidenceAbroad ||
  (match f.naturalizationYear with
    | some y => decide (f.birthYear + 18 ≤ y)
    | none => false) ||
  f.servedAbroadAsOriginal || f.clergyOrReligious ||
  decide (serviceMonths ≤ f.policeMonths) || decide (serviceMonths ≤ f.firefighterMonths) ||
  f.soleCareChildUnder10 || dispensaAmbos f

/-- Source: Lei 174/1999 [corpo] art. 38 n.º 4 (vigor 1900-01-01). Dispensed from incorporation: a brother
incorporated under the same convocation (or any n.º 5 ground). -/
def dispensaIncorporacao (f : Art38Facts) : Bool := f.brotherIncorporated || dispensaAmbos f

/-- Source: Lei 174/1999 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Art. 38 applies only to citizens of the
reserva de recrutamento convoked under art. 34 n.ºs 1 to 3. -/
def art38Applies (r : Reserve) (g : Ground) : Bool := r == .recrutamento && g == .n1

/-- Source: Lei 174/1999 [corpo] art. 39 n.º 1 (vigor 1900-01-01). Dispensation on request in the reserva de
disponibilidade for functions indispensable to essential public services, vital private activities or the
Armed Forces. -/
def dispensaDisponibilidade (r : Reserve) (requested indispensableFunctions : Bool) : Bool :=
  r == .disponibilidade && requested && indispensableFunctions

/-- Source: Lei 174/1999 [corpo] art. 39 n.º 2 (vigor 1900-01-01). Appeal to the Minister within 5 days, decided
within 10 days. (appeal days, decision days) -/
def art39Appeal : Nat × Nat := (5, 10)

/-! ## Arts. 41–42 — amparos -/

/-- Source: Lei 174/1999 [corpo] art. 41 n.º 1 (vigor 1900-01-01). Amparo de família: sole support of a spouse,
ascendant, descendant, sibling or nephew who is incapacitated or under 18 and not emancipated, or of the person
who raised him, who has proven no means of subsistence. -/
def amparo (soleCharge : Bool) (dependentIncapacitated : Bool) (dependentAge : Nat) (emancipated : Bool)
    (raisedHim : Bool) (noMeans : Bool) : Bool :=
  soleCharge && noMeans &&
    (dependentIncapacitated || (decide (dependentAge < 18) && !emancipated) || raisedHim)

/-- Source: Lei 174/1999 [corpo] art. 41 n.º 3 (vigor 1900-01-01). An amparo whose service is deemed
indispensable gets a State subsidy not below the national minimum wage (cents, parameter). -/
def amparoSubsidyOk (indispensable : Bool) (subsidy minimumWage : Cents) : Prop :=
  indispensable = true → minimumWage ≤ subsidy

/-- Source: Lei 174/1999 [corpo] art. 42 n.ºs 1–2 (vigor 1900-01-01). Decision within 45 days of receipt; appeal
to the Minister within 10 days, decided within 10 days. (decision, appeal, appeal decision) -/
def amparoDeadlines : Nat × Nat × Nat := (45, 10, 10)

/-! ## Arts. 54–55 — support measures -/

/-- Source: Lei 174/1999 [corpo] art. 54 e) (vigor 1900-01-01). Employers hiring a citizen with at least five
years of effective service, within six years of the end of his contract, get the first-employment benefits. -/
def employerBenefit (serviceMonths monthsSinceContractEnd : Nat) : Prop :=
  5 * 12 ≤ serviceMonths ∧ monthsSinceContractEnd ≤ 6 * 12

/-- Source: Lei 174/1999 [corpo] art. 54 f) (vigor 1900-01-01). Right to apply to internal public-service
competitions for the first intermediate category, after serving under contract, in a matching functional area,
the time required for promotion to it. -/
def internalCompetitionRight (sameArea : Bool) (contractMonthsInArea promotionMonths : Nat) : Prop :=
  sameArea = true ∧ promotionMonths ≤ contractMonthsInArea

/-- Source: Lei 174/1999 [corpo] art. 55 e) (vigor 1900-01-01). Contract and voluntariado military are entitled
to a pension after 20 years of service. -/
def pensionEligible (serviceMonths : Nat) : Prop := 20 * 12 ≤ serviceMonths

/-- Voluntariado plus an ordinary contract reaches the 20-year pension only if instruction alone took ≥ 156
months; the art. 28 n.º 3 maximum is exactly 20 years. -/
theorem pension_ordinary_path (instr c : Nat) (hc : contractMonthsOk none c) :
    (pensionEligible (voluntariadoMonths + instr + c) → 156 ≤ instr) ∧
      pensionEligible (voluntariadoMonths + 0 + 6 * 12 + 156) := by
  unfold contractMonthsOk at hc
  dsimp only at hc
  unfold pensionEligible voluntariadoMonths
  omega

/-! ## Art. 58 — contra-ordenações and crimes -/

/-- A criminal frame in days: prison minimum (0 = CP general minimum), prison maximum, fine maximum in days
(0 = none) and whether the fine is cumulative ("e multa") or alternative ("ou multa"). -/
structure Frame where
  prisonLo : Nat
  prisonHi : Nat
  fineHi : Nat
  cumulative : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 174/1999 [corpo] art. 58 n.º 3 (vigor 2008-05-11). Failing service by convocation under art. 34
n.º 1 or n.º 6 a): prison up to 3 months or fine up to 60 days. -/
def frameN3 : Frame := ⟨0, 3 * month, 60, false⟩
/-- Source: Lei 174/1999 [corpo] art. 58 n.º 4 (vigor 2008-05-11). Failing convocation under art. 34 n.º 6 b):
prison from 6 months to 3 years. -/
def frameN4 : Frame := ⟨6 * month, 3 * year, 0, false⟩
/-- Source: Lei 174/1999 [corpo] art. 58 n.º 7 (vigor 2008-05-11). False statements for recruitment: prison up
to 3 months or fine up to 60 days. -/
def frameN7 : Frame := ⟨0, 3 * month, 60, false⟩
/-- Source: Lei 174/1999 [corpo] art. 58 n.º 8 (vigor 2008-05-11). Fraudulent alteration or omission of personal
data files: prison up to 6 months and fine up to 80 days. -/
def frameN8 : Frame := ⟨0, 6 * month, 80, true⟩
/-- Source: Lei 174/1999 [corpo] art. 58 n.º 9 (vigor 2008-05-11). Evading military duties, or obtaining a
different test result, by fraud: prison up to 6 months and fine up to 80 days. -/
def frameN9 : Frame := ⟨0, 6 * month, 80, true⟩
/-- Source: Lei 174/1999 [corpo] art. 58 n.º 10 (vigor 2008-05-11). Accepting or using influence for the results
of n.º 9: prison up to 3 months and fine up to 40 days. -/
def frameN10 : Frame := ⟨0, 3 * month, 40, true⟩

/-- Source: Lei 174/1999 [corpo] art. 58 n.º 5 (vigor 2008-05-11). In wartime the sanction of the faltoso,
compelido or refractário is raised by one third in its minimum and maximum. Values ×3 (exact). -/
def warAgg3 (x : Nat) : Nat := 4 * x

/-- Effective frame limits ×3, applying the n.º 5 aggravation when `war`. (lo, hi, fine) -/
def limits3 (f : Frame) (war : Bool) : Nat × Nat × Nat :=
  let k := fun x => if war then warAgg3 x else 3 * x
  (k (effLo f.prisonLo), k f.prisonHi, k f.fineHi)

/-- Source: Lei 174/1999 [corpo] art. 58 n.º 11 (vigor 2008-05-11). For n.ºs 8–10, a heavier penalty under
another legal provision prevails (severity compared by prison maximum: reading). -/
def applicableFrame (own : Frame) (other : Option Frame) : Frame :=
  match other with
  | some o => if own.prisonHi < o.prisonHi then o else own
  | none => own

/-- Source: Lei 174/1999 [corpo] art. 58 n.ºs 1 and 6 (vigor 2008-05-11). Coimas for the art. 57 duties (Dia da
Defesa Nacional included), amount fixed by the regulation (`base`), doubled in wartime. -/
def coima57 (base : Cents) (war : Bool) : Cents := if war then 2 * base else base

/-- Source: Lei 174/1999 [corpo] art. 58 n.º 2 (vigor 2008-05-11). Paying the coima does not discharge the
military duty: a new deadline is set. The duty stays owed while unmet, whether or not the coima was paid. -/
def dutyOwed (dutyMet _coimaPaid : Bool) : Bool := !dutyMet

/-- Military penalties of art. 58 n.º 13. -/
inductive MilPenalty | presidioMilitar | prisaoMilitar | prisaoDisciplinar | other
  deriving DecidableEq, Repr

/-- How a citizen in the reserva de disponibilidade returns to service to serve a penalty. -/
inductive Return | automatic | convokedByCentralOrgan | none
  deriving DecidableEq, Repr

/-- Source: Lei 174/1999 [corpo] art. 58 n.ºs 12–14 (vigor 2008-05-11). A citizen who committed a disciplinary
offence or strictly military crime during effective service, penalised after passing to the reserva de
disponibilidade, returns automatically on a final conviction to presídio militar, prisão militar or prisão
disciplinar; otherwise he is convoked by the head of the central recruitment organ. -/
def returnToService (offenceDuringService penaltyAfterPassage finalJudgment : Bool) (p : MilPenalty) : Return :=
  if !(offenceDuringService && penaltyAfterPassage) then .none
  else if finalJudgment && p != .other then .automatic
  else .convokedByCentralOrgan

/-- Under CP art. 23 n.º 1, no attempt of an art. 58 crime is punishable in peacetime (no maximum above 3 years). -/
theorem attempt_not_punishable_peace :
    ∀ f ∈ [frameN3, frameN4, frameN7, frameN8, frameN9, frameN10], ¬ attemptPunishable f.prisonHi := by
  unfold attemptPunishable frameN3 frameN4 frameN7 frameN8 frameN9 frameN10 month year; decide

/-- In wartime the n.º 5 aggravation lifts n.º 4 to 8 months – 4 years, making its attempt punishable. -/
theorem attempt_n4_punishable_war :
    limits3 frameN4 true = (3 * (8 * month), 3 * (4 * year), 0) ∧
      attemptPunishable (warAgg3 frameN4.prisonHi / 3) := by
  unfold limits3 warAgg3 attemptPunishable frameN4 effLo month year; decide

end Law.Acts.Lei_174_1999.P013
