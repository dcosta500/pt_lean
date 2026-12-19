import Law.Common

/-!
# Lei n.º 13/2024 (apoio aos praticantes desportivos após o termo da carreira) — batch 007

Articles formalized (context `corpo`): 1 n.º 2 and 3 (exclusion), 2 (public-employment access, window and suspension),
3 (public-employment quota), 5 (admission, age-limit bonus), 9 (temporary reintegration subsidy),
10 (complementary subsidy for female athletes), 12 (hiring and self-employment support), 13 (higher-education access),
19 (entry into force).
Triaged: none (empty triage file `results/triage/Lei_13_2024_007.jsonl`).

## Modelling choices and readings
* All dates and periods count from the "termo da carreira" date, an input; what counts as end of career (DL 272/2009,
  art. 2 al. i), cited by art. 2 n.º 4) is left to the caller. "N anos após X" is `addYears X N` (same day N years
  later, last day of the month if it does not exist) and the deadline day itself counts. This is a reading.
* Art. 1 n.º 2 and 3: an athlete serving a doping sanction or a serious/very serious disciplinary penalty is excluded;
  one who completed it is excluded until (exclusive) five years after completion. N.º 3 says "pena" while n.º 2 a) says
  "sanção"; read as covering both alíneas (note, not a finding).
* Art. 2 n.º 4 and 5: the two-year window is extended by a suspension, in whole years, equal to the normal duration of
  the course, or to the time left to finish it when it was started earlier; the suspension applies only while the
  athlete is completing a secondary or higher-education cycle (Bool input).
* Art. 2 n.º 3 (the quota beneficiaries) is applied to art. 3, read as the implementation of the quota system of
  art. 2 n.º 2. The two-year window of art. 2 n.º 4 says "o disposto no presente artigo"; we apply it to art. 2 only and
  do not extend it to art. 3 (art. 3 has no window of its own) — a reading, not a finding.
* Art. 3 n.º 1: "5 % ... com arredondamento para a unidade" is rounding to nearest, halves up: `(n + 10) / 20`.
* Art. 5 n.º 1: documents are issued "respetivamente" by three bodies (COP, CPP, IPDJ) for four categories
  (olympic, paralympic, surdolympic, A/B); the mapping is not one-to-one. We encode only the requirement of a sworn
  declaration plus a supporting document (drafting note, changes no rule).
* Art. 9: semesters counted as whole semesters (`months / 6`); the monthly amount is the scholarship value of the best
  level reached, at the rates in force at the last integration (input, cents). Medal beats diploma beats the rest.
* Art. 10: "montante mensal ... IAS, até um máximo de 120 dias": paid per day as IAS/30 (30-day month), truncated to the
  cent; the statute does not say how to prorate. IAS is a parameter.
* Art. 19: "10 dias após a data da sua publicação" (publication 2024-01-19 per DB header) = `addDays pub 10`.

## Findings
None.

## Left out
Art. 1 n.º 1 (object); art. 2 n.º 2 (creation of the quota system, implemented by art. 3); art. 5 n.º 3 (other general
admission requirements, kept as a Bool input); art. 10 n.º 2 is encoded only as "status stays valid while paid";
the content of DL 272/2009, Portaria 985/2009 and DL 76/2018 cited by the articles is not stated.
-/

namespace Law.Acts.Lei_13_2024.P007

open Law

/-! ## Calendar helper -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## Athlete profile -/

/-- Facts about an athlete that the articles test. -/
structure Athlete where
  /-- Competed for Portugal at the (summer/winter) olympic, paralympic or surdolympic games. -/
  competedGames : Bool
  /-- Selected for those games but did not take part for force majeure. -/
  selectedForceMajeure : Bool
  /-- Years (consecutive or interpolated) in the high-performance regime at level A or B. -/
  levelABYears : Nat
  /-- Years (consecutive or interpolated) in the high-performance regime (any level). -/
  highPerfYears : Nat
  /-- End of the high-performance career. -/
  careerEnd : Date
  deriving Repr

/-! ## Art. 1 — exclusion -/

/-- Status of a doping sanction or serious/very serious disciplinary penalty. -/
inductive PenaltyStatus where
  | none
  | serving
  | completed (on : Date)
  deriving Repr, DecidableEq

/-- Source: Lei 13/2024 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Athletes serving or having served a doping sanction or
serious/very serious disciplinary penalty are excluded; Source: Lei 13/2024 [corpo] art. 1 n.º 3 (vigor 1900-01-01).
the exclusion stops five years after the penalty was completed. -/
def excluded (p : PenaltyStatus) (today : Date) : Bool :=
  match p with
  | .none => false
  | .serving => true
  | .completed c => decide (today < addYears c 5)

/-- The exclusion lapses exactly on the fifth anniversary of completion. -/
theorem exclusion_lapses (c t : Date) (h : addYears c 5 ≤ t) :
    excluded (.completed c) t = false := by
  simp only [excluded, decide_eq_false_iff_not]
  intro h'; exact absurd h (Nat.not_le.mpr h')

/-! ## Art. 2 — public employment -/

/-- Source: Lei 13/2024 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Beneficiaries of the public-employment quota: games
participants (or selected and prevented by force majeure), or at least eight years at level A or B. -/
def quotaBeneficiary (a : Athlete) : Bool :=
  a.competedGames || a.selectedForceMajeure || decide (8 ≤ a.levelABYears)

/-- Suspension of the window for studies (art. 2 n.º 5). -/
structure StudySuspension where
  /-- Completing a secondary or higher-education cycle. -/
  studying : Bool
  /-- Course started before the end of the window period. -/
  startedBefore : Bool
  /-- Normal duration of the course, in years. -/
  normalYears : Nat
  /-- Years left to finish it (when started before). -/
  remainingYears : Nat
  deriving Repr

/-- Source: Lei 13/2024 [corpo] art. 2 n.º 5 (vigor 1900-01-01). Length of the suspension: the normal duration of the
course, or the time left to finish it when started earlier; none if not studying. -/
def suspensionYears (s : StudySuspension) : Nat :=
  if !s.studying then 0 else if s.startedBefore then s.remainingYears else s.normalYears

/-- Source: Lei 13/2024 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Last day the art. 2 measures apply: two years after the
end of the career, plus the art. 2 n.º 5 suspension. -/
def art2Deadline (a : Athlete) (s : StudySuspension) : Date :=
  addYears a.careerEnd (2 + suspensionYears s)

/-- Source: Lei 13/2024 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Right to apply to concursos reserved for candidates
with a prior indefinite public-employment bond: at least eight years at level A or B, within the art. 2 n.º 4 window,
and not excluded under art. 1. -/
def mayApplyToBondedConcurso (a : Athlete) (s : StudySuspension) (p : PenaltyStatus) (today : Date) : Bool :=
  decide (8 ≤ a.levelABYears) && decide (today ≤ art2Deadline a s) && !excluded p today

/-- Games participation alone does not open bonded concursos (n.º 1 requires eight years at A/B). -/
theorem games_alone_not_bonded (a : Athlete) (s : StudySuspension) (p : PenaltyStatus) (t : Date)
    (h : a.levelABYears < 8) : mayApplyToBondedConcurso a s p t = false := by
  simp [mayApplyToBondedConcurso, Nat.not_le.mpr h]

/-! ## Art. 3 — quota -/

/-- Kinds of recruitment procedure relevant to art. 3 n.º 3 and 4. -/
inductive ProcKind where
  | generalPA
  | civilStaffSecurityForces
  | civilStaffArmedForces
  | armedForcesPermanent
  | policeCareer
  | gnrForestGuard
  | prisonGuard
  deriving Repr, DecidableEq

/-- Source: Lei 13/2024 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Also civil staff of security and armed forces;
Source: Lei 13/2024 [corpo] art. 3 n.º 4 (vigor 1900-01-01). not armed-forces permanent staff, police careers, GNR
forest guards or the Corpo da Guarda Prisional. -/
def quotaApplies : ProcKind → Bool
  | .generalPA | .civilStaffSecurityForces | .civilStaffArmedForces => true
  | _ => false

/-- Source: Lei 13/2024 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Mandatory quota (in seats) for concursos without prior
bond with at least 15 seats: 5 % of the seats, rounded to the nearest unit (halves up). -/
def mandatoryQuota (k : ProcKind) (seats : Nat) : Nat :=
  if quotaApplies k && decide (15 ≤ seats) then (seats + 10) / 20 else 0

/-- Source: Lei 13/2024 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Maximum optional quota: one seat when 3 to 14 seats
are put out to concurso (the hiring entity "pode"). -/
def optionalQuotaMax (k : ProcKind) (seats : Nat) : Nat :=
  if quotaApplies k && decide (3 ≤ seats) && decide (seats < 15) then 1 else 0

/-- No cliff at 15: the mandatory quota is never below the optional one just under it (at least one seat). -/
theorem mandatory_at_least_one (seats : Nat) (h : 15 ≤ seats) :
    1 ≤ mandatoryQuota .generalPA seats := by
  simp [mandatoryQuota, quotaApplies, h]; omega

/-- From 15 to 29 seats the mandatory quota is exactly one seat; the second seat comes at 30. -/
theorem quota_table :
    (List.range 46).map (mandatoryQuota .generalPA) =
      [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2] := by
  decide

/-- The mandatory quota grows with the number of seats. -/
theorem mandatory_mono (k : ProcKind) (a b : Nat) (h : a ≤ b) :
    mandatoryQuota k a ≤ mandatoryQuota k b := by
  unfold mandatoryQuota
  cases quotaApplies k <;> simp
  by_cases ha : 15 ≤ a
  · have hb : 15 ≤ b := by omega
    simp [ha, hb]; exact Nat.div_le_div_right (by omega)
  · simp [ha]

/-- Below 3 seats there is no quota at all, mandatory or optional. -/
theorem no_quota_below_three (k : ProcKind) (s : Nat) (h : s < 3) :
    mandatoryQuota k s = 0 ∧ optionalQuotaMax k s = 0 := by
  constructor
  · simp [mandatoryQuota, show ¬ 15 ≤ s by omega]
  · simp [optionalQuotaMax, show ¬ 3 ≤ s by omega]

/-! ## Art. 5 — admission -/

/-- Source: Lei 13/2024 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Admission as athlete-beneficiary requires a sworn
declaration in the application and a supporting document from COP, CPP or IPDJ; Source: Lei 13/2024 [corpo] art. 5
n.º 3 (vigor 1900-01-01). plus the legally required qualifications and other admission requirements. -/
def admittedAsAthlete (declaredOnHonour hasDocument meetsOtherRequirements : Bool) : Bool :=
  declaredOnHonour && hasDocument && meetsOtherRequirements

/-- Source: Lei 13/2024 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Age limit for concursos to special careers: five years
more for beneficiaries; Source: Lei 13/2024 [corpo] art. 5 n.º 4 (vigor 1900-01-01). not in concursos for the armed
forces' permanent staff. -/
def ageLimit (legalLimit : Nat) (beneficiary : Bool) (k : ProcKind) : Nat :=
  if beneficiary && k != .armedForcesPermanent then legalLimit + 5 else legalLimit

/-- Source: Lei 13/2024 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Age requirement met under the (raised) limit. -/
def ageOk (age legalLimit : Nat) (beneficiary : Bool) (k : ProcKind) : Bool :=
  decide (age ≤ ageLimit legalLimit beneficiary k)

/-! ## Art. 9 — temporary reintegration subsidy -/

/-- Best result at the games. -/
inductive GamesResult where
  | medal
  | diploma
  | other
  deriving Repr, DecidableEq

/-- Source: Lei 13/2024 [corpo] art. 9 n.º 2 a) (vigor 1900-01-01). Cap in months: 36 for medal, 24 for diploma
(n.º 2 b)), 16 otherwise (n.º 2 c)). -/
def capMonths : GamesResult → Nat
  | .medal => 36
  | .diploma => 24
  | .other => 16

/-- Source: Lei 13/2024 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Eligible after the career with at least six years
(72 months) in the olympic/paralympic/surdolympic project. -/
def subsidyEligible (projectMonths : Nat) (careerEnded : Bool) : Bool :=
  careerEnded && decide (72 ≤ projectMonths)

/-- Source: Lei 13/2024 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Number of monthly payments: one per whole semester in
the project, capped by result. -/
def subsidyMonths (projectMonths : Nat) (careerEnded : Bool) (r : GamesResult) : Nat :=
  if subsidyEligible projectMonths careerEnded then min (projectMonths / 6) (capMonths r) else 0

/-- Source: Lei 13/2024 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Total subsidy: monthly scholarship value of the best
level at the last integration, times the number of months. -/
def subsidyTotal (monthlyBolsa : Cents) (projectMonths : Nat) (careerEnded : Bool) (r : GamesResult) : Cents :=
  monthlyBolsa * (subsidyMonths projectMonths careerEnded r : Int)

/-- An eligible athlete always gets at least 12 monthly payments (six years = 12 semesters, below every cap). -/
theorem subsidy_at_least_twelve (m : Nat) (r : GamesResult) (h : 72 ≤ m) :
    12 ≤ subsidyMonths m true r := by
  cases r <;> simp [subsidyMonths, subsidyEligible, capMonths, h] <;> omega

/-- The caps bind only after 8 (other), 12 (diploma) and 18 (medal) years in the project. -/
theorem cap_reached_at (m : Nat) :
    (subsidyMonths m true .other = 16 ↔ 96 ≤ m) ∧
    (subsidyMonths m true .diploma = 24 ↔ 144 ≤ m) ∧
    (subsidyMonths m true .medal = 36 ↔ 216 ≤ m) := by
  simp only [subsidyMonths, subsidyEligible, capMonths, Bool.true_and]
  refine ⟨?_, ?_, ?_⟩ <;> by_cases h : 72 ≤ m <;> simp [h] <;> omega

/-- A better result never gives fewer months. -/
theorem medal_ge_diploma_ge_other (m : Nat) (e : Bool) :
    subsidyMonths m e .other ≤ subsidyMonths m e .diploma ∧
    subsidyMonths m e .diploma ≤ subsidyMonths m e .medal := by
  unfold subsidyMonths
  split <;> simp [capMonths] <;> omega

/-! ## Art. 10 — complementary subsidy for female athletes -/

/-- Source: Lei 13/2024 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Female high-performance athlete not covered by Lei
54/2017, after the end of the subsídio social parental: entitled to the subsidy. -/
def complementaryEligible (female highPerf coveredByLei54_2017 parentalSubsidyEnded : Bool) : Bool :=
  female && highPerf && !coveredByLei54_2017 && parentalSubsidyEnded

/-- Source: Lei 13/2024 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Amount for `days` of entitlement: IAS per month
(prorated per day as IAS/30, truncated), for at most 120 days. -/
def complementaryAmount (ias : Cents) (days : Nat) (eligible : Bool) : Cents :=
  if eligible then ias * ((min days 120 : Nat) : Int) / 30 else 0

/-- Source: Lei 13/2024 [corpo] art. 10 n.º 2 (vigor 1900-01-01). While the subsidy is paid the high-performance status
stays valid, whatever DL 272/2009 art. 11 n.º 3 would otherwise give. -/
def highPerfStatusValid (validOtherwise beingPaid : Bool) : Bool :=
  beingPaid || validOtherwise

/-- The subsidy never exceeds four IAS. -/
theorem complementary_le_four_ias (ias : Cents) (d : Nat) (e : Bool) (h : 0 ≤ ias) :
    complementaryAmount ias d e ≤ 4 * ias := by
  unfold complementaryAmount
  unfold Cents at *
  split
  · have hm : ((min d 120 : Nat) : Int) ≤ 120 := by omega
    have : ias * ((min d 120 : Nat) : Int) ≤ ias * 120 := Int.mul_le_mul_of_nonneg_left hm h
    have := Int.ediv_le_ediv (by decide : (0:Int) < 30) this
    have e120 : ias * 120 / 30 = 4 * ias := by omega
    omega
  · omega

/-! ## Art. 12 — hiring and self-employment -/

/-- Source: Lei 13/2024 [corpo] art. 12 n.º 1 (vigor 1900-01-01). An open-ended employment contract with an athlete
with at least eight years at level A or B counts, for social-security contributions, as a first-job contract with a
young person. -/
def treatedAsYoungFirstJob (openEnded : Bool) (a : Athlete) : Bool :=
  openEnded && decide (8 ≤ a.levelABYears)

/-- Source: Lei 13/2024 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Recipient of the PAECPE business-creation measures:
games athlete or at least eight years at A/B; able and available to work; secondary education / qualification level 3
completed or in progress; within two years of the end of the career; registered at an IEFP job centre. -/
def paecpeRecipient (a : Athlete) (ableAndAvailable secondaryOrLevel3OrInProgress registeredIEFP : Bool)
    (today : Date) : Bool :=
  (a.competedGames || decide (8 ≤ a.levelABYears)) && ableAndAvailable && secondaryOrLevel3OrInProgress
    && registeredIEFP && decide (today ≤ addYears a.careerEnd 2)

/-! ## Art. 13 — higher-education access -/

/-- Source: Lei 13/2024 [corpo] art. 13 (vigor 1900-01-01). Late use of the special higher-education access regime of
DL 272/2009 art. 27: at least five years of high performance, regime not used yet, within three years of the end of
the career. -/
def lateHigherEdAccess (a : Athlete) (alreadyUsed : Bool) (today : Date) : Bool :=
  decide (5 ≤ a.highPerfYears) && !alreadyUsed && decide (today ≤ addYears a.careerEnd 3)

/-! ## Art. 19 — entry into force -/

/-- Source: Lei 13/2024 [corpo] art. 19 (vigor 1900-01-01). Publication date (DR n.º 14/2024, 2024-01-19). -/
def publication : Date := ⟨2024, 1, 19⟩

/-- Source: Lei 13/2024 [corpo] art. 19 (vigor 1900-01-01). Entry into force 10 days after publication. -/
def entryIntoForce : Date := Date.addDays publication 10

theorem entryIntoForce_date : entryIntoForce = ⟨2024, 1, 29⟩ := by decide +kernel

end Law.Acts.Lei_13_2024.P007
