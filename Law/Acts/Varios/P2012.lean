import Law.Common

/-!
# Varios batch 2012: Panteão, CNECV, student social action, ONGA register, RNAJ, gasóleo cards, SCIE fees

Articles formalized (all of the batch, 24):
* Lei 28/2000 art. 4 (waiting period for the honours of the Panteão).
* Lei 24/2009 art. 4 (CNECV composition and mandate).
* Lei 19/2013 art. 6; Lei 27/2021 arts. 21 n.º 4 and 23 (entry into force / deadlines).
* Lei 71/2017 arts. 2 and 3 (ceilings on subsidised meals and student beds, as a share of the IAS).
* Lei 36/2018 arts. 2 and 3 (government deadlines for the student-residence plan and survey).
* Portaria 478/1999 [anexo] arts. 5, 6, 13, 16, 21, 23 (ONGA register: admission, scope, duties, annulment, audits).
* Portaria 1228/2006 [decreto] art. 3 and [anexo] arts. 4, 5-A, 5-B, 11 (RNAJ register).
* Portaria 984/2008 [anexo] art. 11 (split of fees 60 % / 40 %; the fee table itself is "ver documento original").
* Portaria 1018/2009 art. 3 n.º 2 (18-month cap on recruitment reserves).
* Portaria 1054/2009 arts. 2 and 4 (SCIE fees: chargeable services, 50 % alteration fee, CPI update).

Modelling choices:
* "N dias após a publicação" is publication + N calendar days (`Date.addDays`); "N meses" is the same day N
  months later, clamped to the month's last day (`addMonths`).
* Working-day periods (Portaria 478/1999 arts. 13, 21) take the number of working days elapsed as an input,
  since no holiday calendar is in the text.
* IAS is a parameter (cents); shares are `Rate` (milli-percent): 0,63 % = 630, 30 % = 30000. Ceilings are
  compared exactly (price * 100000 ≤ IAS * rate), with no rounding, since the text gives none.
* Judgment facts (interesting activity of national / supramunicipal / municipal scope, art. 3 requirements,
  "indícios", "reconhecido mérito") are `Bool` inputs.
* Portaria 1054/2009 art. 4 rounding "à centésima casa decimal" is read as rounding to the cent, half up
  (the text gives no direction); the CPI variation is an input in milli-percent.

Notes (not findings):
* Portaria 478/1999 art. 6 n.os 6/7 and arts. 21, 23 mix "IPAMB" and "Instituto do Ambiente" (successor body):
  a renaming artefact of the consolidated text, modelled as one register authority.
* Portaria 478/1999 art. 6 n.º 6: whether an ONGA with national activity is also "supramunicipal" (n.º 4 a)) is
  open. Under the broad reading n.º 6 only adds an express-request route that n.º 4 already grants; under the
  narrow reading it is the only route to regional scope for such an ONGA. `scope_readings_differ` shows the case.
  Either reading gives a coherent result, so it is not a finding.
* Since art. 5 n.º 1 requires 100 associados for any inscription, every registered ONGA meets the member
  threshold for local scope (`registered_meets_local_members`); the scope then turns on activity alone.
* Portaria 1054/2009 art. 2 n.º 1 has two alíneas a) in the DB text (old and new wording): a DB artefact; both
  services are listed.
* Lei 24/2009 art. 4 n.º 1: 6 + 10 + (3 + 2) = 21 members; the ten designating bodies in b) are exactly ten.
* Lei 28/2000 art. 4 refers to art. 2 n.º 2 a)/b) for the two cases; their content is not read here and is an
  input (`PantheonCase`).

Findings: none.

Left out: Portaria 984/2008 art. 11 fee amounts (table missing, data-gap within an otherwise formalized article);
Portaria 1054/2009 annex amounts (other provisions); purely organisational parts (CNECV election of president,
RNAJ user access, data-protection reference, Lei 27/2021 art. 21 n.os 1–3).
-/

namespace Law.Acts.Varios.P2012

open Law

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Lei 28/2000 — Panteão -/

/-- Case of art. 2 n.º 2 under which the honours are granted. -/
inductive PantheonCase | alineaA | alineaB
  deriving DecidableEq, Repr

/-- Source: Lei 28/2000 [corpo] art. 4 (vigor 2016-06-14). Years that must elapse after death: 20 for art. 2 n.º 2 a), 5 for b). -/
def pantheonWaitYears : PantheonCase → Nat
  | .alineaA => 20
  | .alineaB => 5

/-- Source: Lei 28/2000 [corpo] art. 4 (vigor 2016-06-14). Honours may be granted only once the period after death has fully elapsed (anniversary reached). -/
def pantheonMayGrant (c : PantheonCase) (death grant : Date) : Bool :=
  decide (addMonths death (12 * pantheonWaitYears c) ≤ grant)

/-- Example: a death on 2004-02-29 under al. a) allows the grant from 2024-02-29 (a leap day again), not the day before. -/
example : pantheonMayGrant .alineaA ⟨2004, 2, 29⟩ ⟨2024, 2, 29⟩ = true ∧
    pantheonMayGrant .alineaA ⟨2004, 2, 29⟩ ⟨2024, 2, 28⟩ = false := by decide

/-! ## Lei 24/2009 — CNECV -/

/-- Source: Lei 24/2009 [corpo] art. 4 n.º 1 (vigor 2020-04-01). Members: 6 elected by the AR (a), 10 designated by the listed bodies (b), 3 + 2 designated by the Council of Ministers (c). -/
def cnecvMembers : Nat × Nat × Nat := (6, 10, 3 + 2)

/-- Source: Lei 24/2009 [corpo] art. 4 n.º 1 a) (vigor 2020-04-01). The AR also elects six substitutes. -/
def cnecvArSubstitutes : Nat := 6

/-- Source: Lei 24/2009 [corpo] art. 4 n.º 1 b) (vigor 2020-04-01). The ten designating bodies of al. b). -/
def cnecvDesignatingBodies : List String :=
  ["Ordem dos Médicos", "Ordem dos Enfermeiros", "Ordem dos Psicólogos Portugueses", "Ordem dos Biólogos",
   "Ordem dos Farmacêuticos", "Ordem dos Advogados", "CRUP", "Academia das Ciências de Lisboa",
   "conselho médico-legal do INML", "FCT"]

def cnecvTotal : Nat := cnecvMembers.1 + cnecvMembers.2.1 + cnecvMembers.2.2

theorem cnecv_total_21 : cnecvTotal = 21 ∧ cnecvDesignatingBodies.length = cnecvMembers.2.1 := by decide

/-- Source: Lei 24/2009 [corpo] art. 4 n.º 2 (vigor 2020-04-01). Mandate of five years, renewable at most once: a member may start a new mandate only if they have held fewer than two. -/
def cnecvMandateYears : Nat := 5

/-- Source: Lei 24/2009 [corpo] art. 4 n.º 2 (vigor 2020-04-01). May a member who has already served `served` mandates take office again? -/
def cnecvMayServeAgain (served : Nat) : Bool := served < 2

/-- Source: Lei 24/2009 [corpo] art. 4 n.os 2, 3 (vigor 2020-04-01). The mandate starts at the taking of office before the PAR and ends five years later. -/
def cnecvMandateEnd (tookOffice : Date) : Date := addMonths tookOffice (12 * cnecvMandateYears)

theorem cnecv_max_consecutive_years (n : Nat) :
    (∀ k, k < n → cnecvMayServeAgain k = true) → n * cnecvMandateYears ≤ 10 := by
  intro h
  unfold cnecvMandateYears
  by_cases hn : n ≤ 2
  · omega
  · have h2 := h 2 (by omega)
    simp [cnecvMayServeAgain] at h2

/-! ## Entry into force -/

/-- Source: Lei 19/2013 [corpo] art. 6 (vigor 1900-01-01). In force 30 days after publication (DR 2013-02-21). -/
def lei19_2013EntryIntoForce : Date := Date.addDays ⟨2013, 2, 21⟩ 30

example : lei19_2013EntryIntoForce = ⟨2013, 3, 23⟩ := by decide

/-- Source: Lei 27/2021 [corpo] art. 23 (vigor 1900-01-01). In force 60 days after publication (DR 2021-05-17). -/
def lei27_2021EntryIntoForce : Date := Date.addDays ⟨2021, 5, 17⟩ 60

/-- Source: Lei 27/2021 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Legislation on rights in electronic administrative procedure due within 180 days after the law's entry into force. -/
def lei27_2021Art21Deadline : Date := lei27_2021EntryIntoForce.addDays 180

/-- Combined reading of arts. 21 n.º 4 and 23: the deadline falls 240 days after publication. -/
theorem lei27_2021_deadline_dates :
    lei27_2021EntryIntoForce = ⟨2021, 7, 16⟩ ∧ lei27_2021Art21Deadline = ⟨2022, 1, 12⟩ := by decide +kernel

/-! ## Lei 71/2017 — student meals and beds -/

/-- Source: Lei 71/2017 [corpo] art. 2 (vigor 1900-01-01). Maximum price of the subsidised meal: 0,63 % of the IAS. -/
def mealCapRate : Rate := 630

/-- Source: Lei 71/2017 [corpo] art. 3 (vigor 2026-07-25). Bed price for scholarship holders: at most 30 % of the IAS. -/
def bedBolseiroCapRate : Rate := 30000

/-- The IAS that governs school year starting in `year`: the one in force at the start of the year, applied from 1 October. -/
def iasUpdateDate (year : Nat) : Date := ⟨year, 10, 1⟩

/-- Source: Lei 71/2017 [corpo] art. 2 (vigor 1900-01-01). A meal price is lawful iff it does not exceed 0,63 % of the IAS in force at the start of the school year (updated each 1 October). -/
def mealPriceOk (iasAtYearStart price : Cents) : Bool :=
  decide (price * 100000 ≤ iasAtYearStart * mealCapRate)

/-- Source: Lei 71/2017 [corpo] art. 3 (vigor 2026-07-25). A bed price is lawful iff it does not exceed the cost of providing the bed, and, for scholarship holders, also 30 % of the IAS at the start of the school year. -/
def bedPriceOk (bolseiro : Bool) (iasAtYearStart cost price : Cents) : Bool :=
  decide (price ≤ cost) && (!bolseiro || decide (price * 100000 ≤ iasAtYearStart * bedBolseiroCapRate))

theorem bed_bolseiro_cap_binding (ias cost price : Cents) :
    bedPriceOk true ias cost price = true → bedPriceOk false ias cost price = true := by
  simp [bedPriceOk]; intro h _; exact h

/-- Both ceilings rise with the IAS: a price lawful under one IAS stays lawful under a higher one. -/
theorem meal_cap_monotone (i j p : Cents) (hij : i ≤ j) :
    mealPriceOk i p = true → mealPriceOk j p = true := by
  unfold mealPriceOk mealCapRate Cents Rate at *
  simp only [decide_eq_true_eq]; omega

/-! ## Lei 36/2018 — student residences -/

/-- Source: Lei 36/2018 [corpo] art. 2 n.os 1, 2 (vigor 1900-01-01). Plan due by end of 2018; its application starts in 2019. -/
def residencePlanDeadline : Date := ⟨2018, 12, 31⟩

/-- Source: Lei 36/2018 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Year the plan starts being applied. -/
def residencePlanStartYear : Nat := 2019

/-- Source: Lei 36/2018 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Survey of residences due three months after publication (DR 2018-07-24). -/
def residenceSurveyDeadline : Date := addMonths ⟨2018, 7, 24⟩ 3

/-- Source: Lei 36/2018 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Criteria the survey must take into account (non-exhaustive, "entre outros"). -/
inductive SurveyCriterion
  | displacedStudents | displacedSpecialNeeds | scholarshipHolders | infrastructure | reequipment
  deriving DecidableEq, Repr

/-- The survey (art. 3) is due before the plan (art. 2), so the plan can be based on it. -/
theorem survey_before_plan : residenceSurveyDeadline = ⟨2018, 10, 24⟩ ∧
    residenceSurveyDeadline < residencePlanDeadline := by decide

/-! ## Portaria 478/1999 — ONGA register -/

/-- Source: Portaria 478/1999 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Members of a grouping ONGA: sum of the members of its component ONGA. -/
def groupMembers (components : List Nat) : Nat := components.foldr (· + ·) 0

/-- Source: Portaria 478/1999 [anexo] art. 5 n.º 1 (vigor 1900-01-01). May apply for inscription: meets art. 3 requirements and has at least 100 members. -/
def mayRegister (meetsArt3 : Bool) (members : Nat) : Bool := meetsArt3 && decide (100 ≤ members)

/-- Scope attributed at registration. -/
inductive Scope | national | regional | local | none
  deriving DecidableEq, Repr

/-- Geographic reach of the regular and permanent activity (art. 6 n.os 3 a), 4 a), 5 a)). -/
inductive Reach | national | supramunicipal | municipal
  deriving DecidableEq, Repr

/-- Source: Portaria 478/1999 [anexo] art. 6 n.º 9 (vigor 2003-01-25). For a grouping ONGA only component associations devoted exclusively to environment / heritage / nature count. `(members, exclusivelyEnvironmental)`. -/
def groupMembersForScope (components : List (Nat × Bool)) : Nat :=
  (components.filter (·.2)).foldr (fun c s => c.1 + s) 0

/-- Source: Portaria 478/1999 [anexo] art. 6 n.os 3–8 (vigor 2003-01-25). Scope: national (national reach, ≥2000); regional (supramunicipal reach, ≥400); local (municipal reach, ≥100); an ONGA short of the national (resp. regional) count may on express request be regional with ≥400 (resp. local with ≥100) (n.os 6, 7); otherwise no scope (n.º 8). `supraCountsNational` selects whether national reach also satisfies n.º 4 a). -/
def scope (supraCountsNational : Bool) (reach : Reach) (members : Nat)
    (requestRegional requestLocal : Bool) : Scope :=
  if reach = .national ∧ 2000 ≤ members then .national
  else if (reach = .supramunicipal ∨ (supraCountsNational ∧ reach = .national)) ∧ 400 ≤ members then .regional
  else if reach = .municipal ∧ 100 ≤ members then .local
  else if reach = .national ∧ members < 2000 ∧ requestRegional ∧ 400 ≤ members then .regional
  else if (reach = .national ∨ reach = .supramunicipal) ∧ members < 400 ∧ requestLocal ∧ 100 ≤ members then .local
  else .none

/-- Source: Portaria 478/1999 [anexo] art. 6 n.os 2, 8, 10 (vigor 2003-01-25). Right of representation (Lei 35/98 art. 7) only with a scope; for a grouping ONGA exercising it, its members may not. -/
def mayRepresent (s : Scope) (memberOfRepresentingGroup : Bool) : Bool :=
  s != .none && !memberOfRepresentingGroup

theorem registered_meets_local_members (a3 : Bool) (m : Nat) :
    mayRegister a3 m = true → 100 ≤ m := by simp [mayRegister]

/-- A national-reach ONGA with 400–1999 members gets regional scope without request only on the broad reading. -/
theorem scope_readings_differ :
    scope true .national 500 false false = .regional ∧ scope false .national 500 false false = .none ∧
    scope false .national 500 true false = .regional := by decide

/-- Under either reading, a request never lowers the scope of an ONGA that already meets n.os 3–5. -/
theorem scope_national_ignores_requests (b r l : Bool) (m : Nat) (h : 2000 ≤ m) :
    scope b .national m r l = .national := by simp [scope, h]

/-- Source: Portaria 478/1999 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Changes to listed elements must be sent within 30 working days after they occur. -/
def changeReportOnTime (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 30

/-- Source: Portaria 478/1999 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Annual documents due by 30 April of each year; member count as of 31 December of the previous year. -/
def annualReportDeadline (year : Nat) : Date := ⟨year, 4, 30⟩

/-- Source: Portaria 478/1999 [anexo] art. 13 n.º 2 b) (vigor 1900-01-01). Reference date of the member-count declaration due in `year`. -/
def memberCountReferenceDate (year : Nat) : Date := ⟨year - 1, 12, 31⟩

/-- Source: Portaria 478/1999 [anexo] art. 16 n.os 1, 2 (vigor 2003-01-25). Inscription is annulled on the ONGA's request, on a reasoned decision following an audit, or when suspended for more than two years. -/
def annulled (requested auditDecision : Bool) (suspendedFrom : Option Date) (today : Date) : Bool :=
  requested || auditDecision ||
    match suspendedFrom with
    | some s => decide (addMonths s 24 < today)
    | none => false

/-- Source: Portaria 478/1999 [anexo] art. 21 n.º 1 (vigor 2003-01-25). Notice of an audit by registered letter at least five working days ahead. -/
def auditNoticeOk (registeredLetterAR : Bool) (workingDaysNotice : Nat) : Bool :=
  registeredLetterAR && decide (5 ≤ workingDaysNotice)

/-- Facts relevant to triggering an extraordinary audit (art. 23). -/
structure AuditFacts where
  indicatesRequirementsLost : Bool
  indicatesActionsOutsideObject : Bool
  monthsWithoutActivity : Nat
  monthsWithoutAssembly : Nat
  indicatesFundingIrregularity : Bool
  failedArt13Duties : Bool
  failedFundedActionReports : Bool

/-- Source: Portaria 478/1999 [anexo] art. 23 n.º 1 (vigor 2003-01-25). Grounds for an extraordinary audit by the president's decision: indications of a)–e), with no activity for more than 6 months or no general assembly for more than 18 months. -/
def extraordinaryAuditGroundN1 (f : AuditFacts) : Bool :=
  f.indicatesRequirementsLost || f.indicatesActionsOutsideObject || decide (6 < f.monthsWithoutActivity) ||
    decide (18 < f.monthsWithoutAssembly) || f.indicatesFundingIrregularity

/-- Source: Portaria 478/1999 [anexo] art. 23 n.º 2 (vigor 2003-01-25). Further discretionary grounds: failure to send art. 13 elements or reports on funded actions. -/
def extraordinaryAuditGroundN2 (f : AuditFacts) : Bool :=
  f.failedArt13Duties || f.failedFundedActionReports

/-! ## Portaria 1228/2006 — RNAJ -/

/-- Source: Portaria 1228/2006 [decreto] art. 3 n.os 5, 6 (vigor 1900-01-01). The transition must be complete one month before the application date; without a timely reply / documents the association cannot apply. -/
def transitionDeadline (applicationDate : Date) : Date :=
  let m0 := applicationDate.y * 12 + (applicationDate.m - 1) - 1
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min applicationDate.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 1228/2006 [decreto] art. 3 n.º 6 (vigor 1900-01-01). May the association apply to the support programmes? -/
def mayApplyAfterTransition (repliedInTime : Bool) : Bool := repliedInTime

/-- Source: Portaria 1228/2006 [anexo] art. 4 n.os 1, 6 (vigor 2020-12-15). Associations without legal personality register only after recognition; the IPJ notifies the outcome within 15 days of confirmation / receipt. -/
def rnajNoticeDeadline (confirmed : Date) : Date := confirmed.addDays 15

/-- Source: Portaria 1228/2006 [anexo] art. 4 n.º 1 (vigor 2020-12-15). Eligibility of an association without legal personality for RNAJ inscription. -/
def mayRegisterNoPersonality (recognised : Bool) : Bool := recognised

/-- Documents delivered for recognition of an association of youth character (art. 5-A n.º 2). -/
structure YouthCharacterDocs where
  statutes : Bool
  electionMinutes : Bool
  historyThreeYears : Bool
  opinionOfPartner : Bool

/-- Source: Portaria 1228/2006 [anexo] art. 5-A n.os 1, 2 (vigor 2020-12-15). Recognition file is complete when a)–d) are delivered (e) is optional); inscription only after recognition. -/
def youthCharacterFileComplete (d : YouthCharacterDocs) : Bool :=
  d.statutes && d.electionMinutes && d.historyThreeYears && d.opinionOfPartner

/-- Source: Portaria 1228/2006 [anexo] art. 5-B (vigor 2020-12-15). For a youth association seated abroad, the proof required: a general-assembly resolution attesting a strict majority of members are Portuguese or lusodescendentes. -/
def abroadProofOk (seatedAbroad : Bool) (members portugueseOrDescendant : Nat) : Bool :=
  !seatedAbroad || decide (members < 2 * portugueseOrDescendant)

theorem abroad_half_not_enough (n : Nat) : abroadProofOk true (2 * n) n = false := by
  simp [abroadProofOk]

/-- Source: Portaria 1228/2006 [anexo] art. 11 n.º 2 (vigor 2020-12-15). Six members (CNJ, which presides, FNAJ, youth assoc., student assoc., youth-character assoc., IPDJ). -/
def rnajCommitteeSize : Nat := 6

/-- Source: Portaria 1228/2006 [anexo] art. 11 n.os 3, 4 (vigor 2020-12-15). Non-binding opinion on RNAJ reports due within 15 days of receipt. -/
def rnajOpinionDeadline (received : Date) : Date := received.addDays 15

/-- Source: Portaria 1228/2006 [anexo] art. 11 n.º 5 (vigor 2020-12-15). The ordinary annual meeting must fall in the second semester. -/
def ordinaryMeetingOk (meeting : Date) : Bool := decide (7 ≤ meeting.m ∧ meeting.m ≤ 12)

/-! ## Portaria 984/2008 — gasóleo colorido cards -/

/-- Source: Portaria 984/2008 [anexo] art. 11 n.os 2, 4 (vigor 2019-05-18). Fee paid on filing at the DRAP and split 60 % to the collecting DRAP and 40 % to the DGADR (in 10⁻⁵ cent). -/
def feeSplit (fee : Cents) : Int × Int := (fee * 60000, fee * 40000)

theorem fee_split_exhaustive (fee : Cents) : (feeSplit fee).1 + (feeSplit fee).2 = fee * 100000 := by
  unfold feeSplit Cents at *; simp only; omega

/-! ## Portaria 1018/2009 — recruitment reserves -/

/-- Source: Portaria 1018/2009 [corpo] art. 3 n.os 2, 3 (vigor 2020-07-17). A service recruitment reserve lasts at most 18 months from homologation of the final list; no ECR reserve. -/
def reserveValid (homologation today : Date) : Bool :=
  decide (homologation ≤ today) && decide (today ≤ addMonths homologation 18)

/-! ## Portaria 1054/2009 — SCIE fees -/

/-- Source: Portaria 1054/2009 [decreto] art. 2 n.º 1 (vigor 2021-08-01). SCIE services subject to fees (al. e) and i) revoked). -/
inductive ScieService
  | specialtyProjectOpinion | scieConditionsOpinion | inspectionVisit | regularInspection
  | selfProtectionOpinion | accreditation | authorRegistration | companyRegistration
  deriving DecidableEq, Repr

/-- Source: Portaria 1054/2009 [decreto] art. 2 n.º 3 (vigor 2021-08-01). Alteration of registered data changing the technician or equipment: 50 % of the fee (in 10⁻⁵ cent). -/
def alterationFee (baseFee : Cents) : Int := baseFee * 50000

/-- Source: Portaria 1054/2009 [decreto] art. 4 n.º 1 (vigor 2021-08-01). Updated fee: old fee × (1 + CPI variation, milli-percent), rounded to the cent (half up). -/
def updatedFee (fee : Cents) (cpiVariation : Rate) : Cents :=
  (fee * (100000 + cpiVariation) + 50000) / 100000

/-- Source: Portaria 1054/2009 [decreto] art. 4 n.º 1 (vigor 2021-08-01). The update despatch is due at most 45 days after publication of the December index. -/
def updateDeadline (decemberIndexPublished : Date) : Date := decemberIndexPublished.addDays 45

theorem updated_fee_zero_variation (fee : Cents) : updatedFee fee 0 = fee := by
  unfold updatedFee Cents at *; omega

theorem updated_fee_monotone (fee : Cents) (r s : Rate) (h0 : 0 ≤ fee) (h : r ≤ s) :
    updatedFee fee r ≤ updatedFee fee s := by
  unfold updatedFee Cents Rate at *
  apply Int.ediv_le_ediv (by decide)
  have : fee * (100000 + r) ≤ fee * (100000 + s) := Int.mul_le_mul_of_nonneg_left (by omega) h0
  omega

end Law.Acts.Varios.P2012
