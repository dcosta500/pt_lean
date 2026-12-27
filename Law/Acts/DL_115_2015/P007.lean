import Law.Common
import Law.Prazos.Counting

/-!
# DL 115/2015 (the "ama" childminder regime): access, authorization, duties, coimas, transition

## Articles formalized
DL 115/2015 [corpo] art. 3 (concept of ama), 7 (access requirements, conditions, initial training or its
exemptions), 9 (continuous training at least every five years), 11 (application documents; certificate older than
five years), 12 (90-day decision, refusal, tacit approval, 30-day follow-up, cessation), 14 (30-day substitution
request; refusal for a new residence failing art. 7 n.º 2), 16 (lapse on cessation or interruption over 24 months;
60-day notice), 18 (duties with a decidable content: insurance, yearly health and criminal-record documents, 10-day
delivery on change of cohabitants), 22 (11-hour daily stay as a rule; delivery only to identified persons), 29, 30, 31
(coima frames), 33 (accessory interdiction up to two years), 41 (transitional regime: 180-day request, exemption from
initial training, 120/60-day deadlines in the first year), 43 (entry into force 60 days after publication).

## Modelling choices and readings
* Amounts in cents. Periods given in months are counted in whole months; day periods are an elapsed-day count
  supplied by the caller (the counting rule is not stated in these articles).
* Exceptions to the above, read from date to date (DL 47344/1966 [anexo] art. 279 c)):
  «há mais de cinco anos» (art. 11 n.º 3) and «por período superior a 24 meses» (art. 16 n.º 1) hold
  from the day after the one on which the years or months end; «de cinco em cinco anos» (art. 9
  n.º 3) and «anualmente» (art. 18 j) and k)) are met up to that day. No last day moves from a
  Sunday or holiday.
* Art. 3: "até aos três anos de idade ou até atingirem a idade de ingresso [no] pré-escolar" is read as: the child
  is under 36 months, or has not yet reached the pre-school entry age (a `Bool` input, since that age is not fixed
  here).
* Art. 7: all judgment items (health, idoneidade under Lei 113/2009, affective capacity, sociofamily stability,
  adequate hygiene and spaces) are `Bool` inputs. N.º 6 "pelo menos, um ano, nos últimos dois anos" is read as at
  least 12 months of creche experience inside the 24 months before the application.
* Art. 11 n.º 2 e) and n.º 3: a certificate «obtido nos últimos cinco anos», counted back from the
  day of the request and with the last day of the five years included, instructs the application.
  An older one instructs it too, and the authorization is then conditional on continuous training.
* Art. 12 / 41 n.º 3: the "primeiro ano de vigência" is the year starting on the entry-into-force date of art. 43,
  computed as 2015-06-22 + 60 days = 2015-08-21 (`entryIntoForce`); the first year is [2015-08-21, 2016-08-21).
* Art. 31: applies to breaches of art. 14 and 18 "que não sejam puníveis nos termos do artigo anterior"; whether a
  breach also falls under art. 30 is an input, except that art. 18 i) (obstructing inspection) is always art. 30 c).
* Art. 33: the interdiction can only accompany a coima ("simultaneamente com a coima").

## Theorems
* `coima_tiers_ordered`: the three frames are strictly ordered at both ends, and the art. 31 maximum (930 EUR) is
  below the art. 29 minimum (935 EUR).
* `tacit_approval_possible_for_ineligible`: an applicant failing art. 7 holds a tacit authorization if ISS is late,
  and the art. 12 n.º 4-5 follow-up then forces cessation (`followup_ineligible_ceases`).
* `firstYear_deadlines_longer`: the first-year deadlines (art. 41 n.º 3) are longer, so a decision late under art. 12
  n.º 1 may still be timely in the first year.
* `exemption_n6_needs_12_months`: the creche-experience exemption needs at least 12 months.
* `art31_never_for_inspection_duty`: breach of art. 18 i) is never sanctioned under art. 31.
* `interruption_24_months_cliff`: on the day the 24 months end the authorization has not lapsed; the
  next day it has.

## Notes (not findings)
* Art. 41 n.º 4 appears in the DB as the bare number "4" with no text (DB artefact); left out.
* Art. 30 c) cites "alínea i) do artigo 18.º" without "n.º 1"; the meaning is clear.
* Art. 18 n.º 1 c) obliges the ama to attend initial training "nos termos do n.º 4 do artigo 7.º", which read with
  art. 7 n.º 5-6 and art. 41 n.º 2 does not bind those exempted; initial training is in any case an access condition.
* Art. 41 n.º 1 refers to cessation or interruption "nos termos do artigo 16.º"; read as the lapse events of art. 16
  n.º 1 (cessation, or interruption over 24 months).
* Art. 14 n.º 1 "artigo anterior" is art. 13, whose n.º 2 b)/c) are residence and maximum number of children
  (checked in the DB); consistent with art. 14 n.º 2.

## Findings
None.

## Left out
Art. 7 n.º 7-8 and art. 9 n.º 2, 4 (who verifies, information requests, content definition), art. 11 n.º 1, 4
(addressee, equivalent foreign documents), art. 13 n.º 3-4 and 14 n.º 3 (fees by separate diploma), art. 18 duties
turning wholly on judgment (a, d-i, l-n, q) beyond being `Bool` breach inputs, art. 33 n.º 3 (publication).
-/

namespace Law.Acts.DL_115_2015.P007

open Law

/-! ## Art. 3: concept of ama -/

/-- Facts about a childcare arrangement relevant to art. 3. -/
structure CareArrangement where
  paid : Bool                     -- "mediante pagamento pela atividade exercida"
  atOwnResidence : Bool           -- "cuida na sua residência"
  childAgeMonths : Nat
  childReachedPreschoolAge : Bool -- age of entry into pre-school education (not fixed in this act)
  duringFamilyWorkOrImpediment : Bool
  deriving Repr

/-- Source: DL 115/2015 [corpo] art. 3 (vigor 1900-01-01). Whether an arrangement is the activity of an ama. -/
def isAmaActivity (c : CareArrangement) : Bool :=
  c.paid && c.atOwnResidence && (c.childAgeMonths < 36 || !c.childReachedPreschoolAge)
    && c.duringFamilyWorkOrImpediment

/-! ## Art. 7: access requirements -/

/-- A person (applicant or cohabitant) as seen by art. 7 n.º 1 c), d). -/
structure PersonChecks where
  healthOk : Bool       -- n.º 1 c), via the declaration of art. 11 n.º 2 c)
  idoneidadeOk : Bool   -- n.º 1 d), Lei 113/2009 art. 2
  deriving Repr

/-- Facts about an applicant for art. 7. -/
structure Applicant where
  ageYears : Nat
  compulsorySchoolingDone : Bool
  self : PersonChecks
  cohabitants : List PersonChecks
  affectiveCapacity : Bool        -- n.º 1 e)
  sociofamilyStability : Bool     -- n.º 1 f)
  hygieneSafetyOk : Bool          -- n.º 2 a)
  separableSpaces : Bool          -- n.º 2 b)
  quickFamilyCommunication : Bool -- n.º 2 c)
  dualCertification : Bool        -- n.º 4 a)
  ufcdCompleted : Bool            -- n.º 4 b)
  higherEdChildhoodOrPuericulture : Bool -- n.º 5
  crecheMonthsInLast24 : Nat      -- n.º 6
  deriving Repr

/-- Source: DL 115/2015 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Personal requirements a)-f), with n.º 3 extending c), d) to cohabitants. -/
def personalRequirements (a : Applicant) : Bool :=
  decide (21 ≤ a.ageYears) && a.compulsorySchoolingDone && a.self.healthOk && a.self.idoneidadeOk
    && a.affectiveCapacity && a.sociofamilyStability
    && a.cohabitants.all (fun p => p.healthOk && p.idoneidadeOk)

/-- Source: DL 115/2015 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Housing and communication conditions a)-c). -/
def housingConditions (a : Applicant) : Bool :=
  a.hygieneSafetyOk && a.separableSpaces && a.quickFamilyCommunication

/-- Source: DL 115/2015 [corpo] art. 7 n.º 6 (vigor 1900-01-01). At least one year of creche experience in the last two years. -/
def crecheExperienceExempt (monthsInLast24 : Nat) : Bool :=
  decide (12 ≤ monthsInLast24) && decide (monthsInLast24 ≤ 24)

/-- Source: DL 115/2015 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Initial training (n.º 4 a or b), or exemption by n.º 5 (higher education) or n.º 6 (experience); `licensedUnder158_84` adds the art. 41 n.º 2 exemption. -/
def trainingOk (a : Applicant) (licensedUnder158_84 : Bool := false) : Bool :=
  a.dualCertification || a.ufcdCompleted || a.higherEdChildhoodOrPuericulture
    || crecheExperienceExempt a.crecheMonthsInLast24 || licensedUnder158_84

/-- Source: DL 115/2015 [corpo] art. 7 (vigor 1900-01-01). All requirements and conditions for access to the profession. -/
def meetsArt7 (a : Applicant) (licensedUnder158_84 : Bool := false) : Bool :=
  personalRequirements a && housingConditions a && trainingOk a licensedUnder158_84

theorem exemption_n6_needs_12_months (m : Nat) (h : crecheExperienceExempt m = true) : 12 ≤ m := by
  unfold crecheExperienceExempt at h
  simp at h
  omega

/-- A single cohabitant without idoneidade bars access, whatever the applicant's own record. -/
theorem cohabitant_bars (a : Applicant) (p : PersonChecks) (hp : p ∈ a.cohabitants)
    (hbad : p.idoneidadeOk = false) : meetsArt7 a = false := by
  unfold meetsArt7 personalRequirements
  have : a.cohabitants.all (fun p => p.healthOk && p.idoneidadeOk) = false := by
    rw [List.all_eq_false]
    exact ⟨p, hp, by simp [hbad]⟩
  simp [this]

/-! ## Art. 9: continuous training -/

/-- Source: DL 115/2015 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Continuous training is up to date
if the last one (or initial training) was at most five years ago. -/
def continuousTrainingUpToDate (lastTraining today : Date) : Bool :=
  decide (today ≤ Law.Prazos.addMonths lastTraining 60)

/-- Trained on 10 January 2021: up to date on 10 January 2026, no longer the next day. -/
example : [10, 11].map (fun d => continuousTrainingUpToDate ⟨2021, 1, 10⟩ ⟨2026, 1, d⟩) =
    [true, false] := by
  decide

/-! ## Art. 11: application -/

/-- Documents attached to the application (art. 11 n.º 2). -/
structure ApplicationDocs where
  identity : Bool               -- a)
  schoolCertificate : Bool      -- b)
  healthDeclarations : Bool     -- c), applicant and cohabitants
  criminalRecords : Bool        -- d), applicant and cohabitants
  qualificationCert : Option Date -- e), the day the certificate was obtained
  experienceProof : Bool        -- f)
  deriving Repr

/-- Source: DL 115/2015 [corpo] art. 11 n.º 3 (vigor 1900-01-01). A qualification certificate older than five years makes the authorization conditional on the continuous training of art. 9 n.º 3. -/
def conditionalOnContinuousTraining (d : ApplicationDocs) (today : Date) : Bool :=
  match d.qualificationCert with
  | some obtained => decide (Law.Prazos.addMonths obtained 60 < today)
  | none => false

/-- Source: DL 115/2015 [corpo] art. 11 n.º 2 e) (vigor 1900-01-01). The certificate was obtained
in the five years before the request. -/
def certificateRecent (obtained requested : Date) : Bool :=
  decide (obtained ≤ requested) && decide (requested ≤ Law.Prazos.addMonths obtained 60)

/-- Source: DL 115/2015 [corpo] art. 11 n.º 2 e n.º 3 (vigor 1900-01-01). Application instructed:
a)-d), plus the evidence of the training route relied on: a recent certificate (e), an older one
(n.º 3), the experience of f), or b) for the higher-education exemption. -/
def applicationComplete (d : ApplicationDocs) (higherEdRoute : Bool) (requested : Date) : Bool :=
  d.identity && d.schoolCertificate && d.healthDeclarations && d.criminalRecords
    && (d.qualificationCert.any (certificateRecent · requested)
      || conditionalOnContinuousTraining d requested || d.experienceProof || higherEdRoute)

/-- A certificate obtained only after the request does not instruct it; one of any earlier day does,
by e) or by n.º 3. -/
example : [⟨2026, 1, 12⟩, ⟨2026, 1, 10⟩, ⟨2020, 1, 10⟩].map (fun obtained =>
    applicationComplete ⟨true, true, true, true, some obtained, false⟩ false ⟨2026, 1, 11⟩) =
      [false, true, true] := by
  decide

/-- A certificate held on the day of the request is either recent or makes the authorization
conditional, and not both. -/
theorem certificate_routes (d : ApplicationDocs) (obtained requested : Date)
    (h : d.qualificationCert = some obtained) (hp : obtained ≤ requested) :
    certificateRecent obtained requested = !conditionalOnContinuousTraining d requested := by
  simp only [certificateRecent, conditionalOnContinuousTraining, h, hp, decide_true, Bool.true_and]
  generalize Law.Prazos.addMonths obtained 60 = fim
  by_cases hf : fim < requested
  · have hn : ¬ requested ≤ fim := Nat.not_le.mpr hf
    simp [hf, hn]
  · have hy : requested ≤ fim := Nat.le_of_not_lt hf
    simp [hf, hy]

/-- With a)-d) and a certificate of any age the application is instructed. -/
theorem any_certificate_instructs (d : ApplicationDocs) (obtained requested : Date)
    (hd : d.identity = true ∧ d.schoolCertificate = true ∧ d.healthDeclarations = true ∧
      d.criminalRecords = true)
    (h : d.qualificationCert = some obtained) (hp : obtained ≤ requested) :
    applicationComplete d false requested = true := by
  have hr := certificate_routes d obtained requested h hp
  cases hc : conditionalOnContinuousTraining d requested
  all_goals
    rw [hc] at hr
    simp [applicationComplete, hd.1, hd.2.1, hd.2.2.1, hd.2.2.2, h, hc, hr]

/-- A certificate of 10 January 2021 makes the authorization conditional from 11 January 2026 on. -/
example (d : ApplicationDocs) :
    let c := { d with qualificationCert := some ⟨2021, 1, 10⟩ }
    conditionalOnContinuousTraining c ⟨2026, 1, 10⟩ = false ∧
      conditionalOnContinuousTraining c ⟨2026, 1, 11⟩ = true := by
  simp only [conditionalOnContinuousTraining]
  decide

/-! ## Art. 43 and 41 n.º 3: entry into force and first year -/

/-- Publication date of DL 115/2015 (DR n.º 119/2015, Série I, 2015-06-22). -/
def publication : Date := ⟨2015, 6, 22⟩

/-- Source: DL 115/2015 [corpo] art. 43 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

example : entryIntoForce = ⟨2015, 8, 21⟩ := by decide +kernel

/-- Source: DL 115/2015 [corpo] art. 41 n.º 3 (vigor 2017-08-10). Whether a date falls in the first year of vigência. -/
def inFirstYear (t : Date) : Bool :=
  decide (entryIntoForce ≤ t) && decide (t < (⟨2016, 8, 21⟩ : Date))

/-! ## Art. 12: decision -/

/-- Source: DL 115/2015 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Decision deadline in days from receipt of the complete application (120 in the first year, art. 41 n.º 3). -/
def decisionDeadline (firstYear : Bool) : Nat := if firstYear then 120 else 90

/-- Source: DL 115/2015 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Follow-up deadline in days from tacit approval (60 in the first year, art. 41 n.º 3). -/
def followupDeadline (firstYear : Bool) : Nat := if firstYear then 60 else 30

/-- Facts about a pending application. -/
structure Pending where
  complete : Bool             -- instructed per art. 11
  daysSinceReceipt : Nat
  decided : Bool              -- express decision given in time
  delayImputableToApplicant : Bool
  firstYear : Bool
  deriving Repr

/-- Source: DL 115/2015 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Tacit approval: no decision within the deadline, delay not imputable to the applicant, complete file. -/
def tacitlyApproved (p : Pending) : Bool :=
  p.complete && !p.decided && !p.delayImputableToApplicant
    && decide (decisionDeadline p.firstYear < p.daysSinceReceipt)

/-- Source: DL 115/2015 [corpo] art. 12 n.º 2 (vigor 1900-01-01). An express decision refuses exactly when art. 7 is not met. -/
def expressDecisionGrants (a : Applicant) (licensed : Bool := false) : Bool := meetsArt7 a licensed

/-- Source: DL 115/2015 [corpo] art. 12 n.º 5 (vigor 1900-01-01). After tacit approval, the follow-up finding art. 7 unmet determines immediate cessation. -/
def followupCeases (a : Applicant) (licensed : Bool := false) : Bool := !meetsArt7 a licensed

theorem tacit_approval_possible_for_ineligible :
    ∃ (a : Applicant) (p : Pending), meetsArt7 a = false ∧ tacitlyApproved p = true := by
  refine ⟨⟨18, true, ⟨true, true⟩, [], true, true, true, true, true, true, false, false, 0⟩,
    ⟨true, 91, false, false, false⟩, by decide, by decide⟩

theorem followup_ineligible_ceases (a : Applicant) (l : Bool) (h : meetsArt7 a l = false) :
    followupCeases a l = true ∧ expressDecisionGrants a l = false := by
  simp [followupCeases, expressDecisionGrants, h]

theorem firstYear_deadlines_longer :
    decisionDeadline false < decisionDeadline true ∧ followupDeadline false < followupDeadline true := by
  decide

/-- On day 100 a complete, undecided, non-imputable file is tacitly approved in normal years but not in the first. -/
theorem day100_differs :
    tacitlyApproved ⟨true, 100, false, false, false⟩ = true ∧
    tacitlyApproved ⟨true, 100, false, false, true⟩ = false := by decide

/-! ## Art. 14: substitution -/

/-- Source: DL 115/2015 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Substitution of the authorization requested in time after a change of residence or maximum number of children. -/
def substitutionTimely (daysSinceChange : Nat) : Bool := decide (daysSinceChange ≤ 30)

/-- Source: DL 115/2015 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Substitution is refused if the new residence fails the art. 7 n.º 2 conditions. -/
def substitutionRefused (residenceChanged newResidenceMeets7n2 : Bool) : Bool :=
  residenceChanged && !newResidenceMeets7n2

/-! ## Art. 16: cessation and interruption -/

/-- Source: DL 115/2015 [corpo] art. 16 n.º 1 (vigor 1900-01-01). The authorization lapses on
cessation or an interruption longer than 24 months.

`today` is the day the interruption ended, or the current day while it lasts. -/
def authorizationLapses (ceased : Bool) (interruptedSince : Option Date) (today : Date) : Bool :=
  ceased || interruptedSince.any (fun d => decide (Law.Prazos.addMonths d 24 < today))

/-- Source: DL 115/2015 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The intention to interrupt or cease is notified at least 60 days ahead. -/
def noticeTimely (daysAhead : Nat) : Bool := decide (60 ≤ daysAhead)

theorem interruption_24_months_cliff (since last later : Date)
    (h : ¬ Law.Prazos.addMonths since 24 < last) (h' : Law.Prazos.addMonths since 24 < later) :
    authorizationLapses false (some since) last = false ∧
      authorizationLapses false (some since) later = true := by
  simp [authorizationLapses, h, h']

/-- Interrupted on 10 January 2024: the authorization lapses on 11 January 2026. -/
example : [10, 11].map (fun d =>
    authorizationLapses false (some ⟨2024, 1, 10⟩) ⟨2026, 1, d⟩) = [false, true] := by
  decide

/-! ## Art. 18: duties -/

/-- Facts about the ama's compliance with the decidable duties of art. 18 n.º 1. -/
structure DutyFacts where
  withinInstitution : Bool        -- instituição de enquadramento
  hasAccidentInsurance : Bool     -- b)
  healthDocsRenewed : Date        -- j)
  criminalRecordsPresented : Date -- k)
  today : Date
  cohabitantsChanged : Bool       -- p)
  daysToDeliverDocs : Nat         -- p)
  daysNoticeToFamily : Nat        -- o), with art. 16 n.º 2
  stoppingActivity : Bool
  deriving Repr

/-- Source: DL 115/2015 [corpo] art. 18 n.º 1 b), j), k), o), p) (vigor 1900-01-01). Compliance with the duties that have a decidable content. -/
def decidableDutiesMet (f : DutyFacts) : Bool :=
  (f.withinInstitution || f.hasAccidentInsurance)
    && decide (f.today ≤ Law.Prazos.addMonths f.healthDocsRenewed 12)
    && decide (f.today ≤ Law.Prazos.addMonths f.criminalRecordsPresented 12)
    && (!f.cohabitantsChanged || decide (f.daysToDeliverDocs ≤ 10))
    && (!f.stoppingActivity || noticeTimely f.daysNoticeToFamily)

/-! ## Art. 22: stay and delivery -/

/-- Source: DL 115/2015 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Daily stay at most 11 hours "em regra"; a justified exception is an input. -/
def dailyStayOk (hours : Nat) (justifiedException : Bool) : Bool :=
  decide (hours ≤ 11) || justifiedException

/-- Source: DL 115/2015 [corpo] art. 22 n.º 2 (vigor 1900-01-01). The child may only be handed to the family or to someone previously identified in writing by it. -/
def deliveryAllowed (isFamily identifiedInWritingBefore : Bool) : Bool :=
  isFamily || identifiedInWritingBefore

/-! ## Art. 29-31: coimas (in cents) -/

/-- A coima frame. -/
structure Frame where
  min : Cents
  max : Cents
  deriving Repr, DecidableEq

/-- Source: DL 115/2015 [corpo] art. 29 (vigor 1900-01-01). Exercising the activity without the authorization of art. 13: 935 to 3 740 EUR. -/
def frameNoAuthorization : Frame := ⟨93500, 374000⟩

/-- Source: DL 115/2015 [corpo] art. 30 (vigor 1900-01-01). Excess children, inadequate premises, obstructing inspection, no written contract, missing equipment: 374 to 1 870 EUR. -/
def frameInstallations : Frame := ⟨37400, 187000⟩

/-- Source: DL 115/2015 [corpo] art. 31 (vigor 1900-01-01). Breach of art. 14 or 18 obligations not punishable under art. 30: 150 to 930 EUR. -/
def frameObligations : Frame := ⟨15000, 93000⟩

/-- Breaches of art. 30. -/
inductive Art30Breach
  | excessChildren (authorized actual : Nat)  -- a)
  | inadequatePremises                       -- b)
  | obstructsInspection                      -- c)
  | noWrittenContract                        -- d)
  | missingEquipment                         -- e)
  deriving Repr

/-- Source: DL 115/2015 [corpo] art. 30 a) (vigor 1900-01-01). Excess over the number fixed in the authorization. -/
def excessChildrenBreach (authorized actual : Nat) : Bool := decide (authorized < actual)

/-- Duty of art. 18 n.º 1, by letter, or of art. 14. -/
inductive Obligation
  | art14
  | art18 (letter : Char)
  deriving Repr, DecidableEq

/-- Source: DL 115/2015 [corpo] art. 31 (vigor 1900-01-01). Frame for a breach of an art. 14/18 obligation; art. 18 i) is always art. 30 c); other overlaps with art. 30 are an input. -/
def frameForObligation (o : Obligation) (alsoUnderArt30 : Bool) : Frame :=
  if o = .art18 'i' || alsoUnderArt30 then frameInstallations else frameObligations

/-- Whether a coima amount fits a frame. -/
def inFrame (f : Frame) (x : Cents) : Bool := decide (f.min ≤ x) && decide (x ≤ f.max)

theorem coima_tiers_ordered :
    frameObligations.min < frameInstallations.min ∧ frameInstallations.min < frameNoAuthorization.min ∧
    frameObligations.max < frameInstallations.max ∧ frameInstallations.max < frameNoAuthorization.max ∧
    frameObligations.max < frameNoAuthorization.min := by decide

theorem art31_never_for_inspection_duty (b : Bool) :
    frameForObligation (.art18 'i') b = frameInstallations := by
  simp [frameForObligation]

/-! ## Art. 33: accessory sanction -/

/-- Source: DL 115/2015 [corpo] art. 33 n.º 1-2 (vigor 1900-01-01). Interdiction only together with a coima, for at most two years from the final decision. -/
def interdictionLawful (withCoima : Bool) (months : Nat) : Bool :=
  withCoima && decide (months ≤ 24)

/-! ## Art. 41: transitional regime -/

/-- Source: DL 115/2015 [corpo] art. 41 n.º 2 (vigor 2017-08-10). Holders of a valid licence under DL 158/84 request the authorization within 180 days of the entry into force of the art. 13 n.º 1 portaria. -/
def transitionalRequestTimely (portariaInForce request : Date) : Bool :=
  decide (portariaInForce ≤ request) && decide (request ≤ portariaInForce.addDays 180)

/-- Source: DL 115/2015 [corpo] art. 41 n.º 1 (vigor 2017-08-10). ISS-framed activity under DL 158/84 ends for each ama on the art. 16 lapse events. -/
def framedActivityEnds (ceased : Bool) (interruptedSince : Option Date) (today : Date) : Bool :=
  authorizationLapses ceased interruptedSince today

/-- A DL 158/84 licence holder (art. 41 n.º 2) needs no initial training to meet art. 7. -/
theorem licensed_exempt_training (a : Applicant) : trainingOk a true = true := by
  simp [trainingOk]

end Law.Acts.DL_115_2015.P007
