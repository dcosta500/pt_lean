import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DR 1/2022 (regulamentação do Estatuto do Cuidador Informal), batch 007

## Articles formalized
* [corpo] 5: the cumulative generic requirements of the carer (legal residence, age ≥ 18, health and availability,
  family tie or cohabitation for the principal carer, no absolute-invalidity / special-invalidity pension or
  dependency benefits).
* [corpo] 8: valid consent of the cared person (adult signature + medical declaration, or legal representative),
  the issuer of the medical declaration in the art. 7 n.º 4 situations, provisional consent by relatives up to the
  4.º grau (with proof of the court request, n.º 5), who may sign the cohabitation declaration (n.º 6).
* [corpo] 9: the documents of n.º 2, provisional recognition (n.º 9), the 10 working-day notice for missing
  documents (n.º 6), the 20-day decision period (n.º 7), the 90-day period for the provisional documents and the
  liminary rejection (n.º 9-10), the date the request counts as instructed (n.º 4-5), pendency (n.º 3).
* [corpo] 10: the cessation grounds of the status, the 30-day consent window after the court decision (n.º 1 d)),
  the 10 working-day duty to communicate (n.º 2).
* [corpo] 12: the PIE deadline (30 days after the recognition is granted) and the at-least-once-per-semester review.
* [corpo] 20: the household (art. 4 DL 70/2010 with alínea b) replaced by adult relatives up to the 4.º grau, plus the
  cared person) and the reference-month rules for income (second month before, three-month average if variable,
  duodécimos of holiday and Christmas pay, no retroactive amounts, more recent ISS data).
* [corpo] 26: official reassessment 12 months after the start / last reassessment, and the event triggers.
* [corpo] 28: the suspension grounds (> 30 consecutive days, minors' exception for institutionalization, loss of an
  art. 17 n.º 1 condition) and resumption in the month after ISS learns of the facts.
* [corpo] 29: the cessation grounds of the subsidy (incl. suspension > 6 months), the automatic loss of the status and
  its exception (n.º 2-4).
* [corpo] 30: the non-cumulable benefits and the two cumulative conditions for early pensions.
* [corpo] 32: the 10 working-day notice for missing proof.
* [corpo] 33: the 10 working-day duty to declare.
* [corpo] 34: five-year prescription starting the day after the benefits are placed for payment with the creditor's
  knowledge; benefits suspended for the holder's default count as placed for payment.
* [corpo] 36: the increment of 50 % of the voluntary social insurance contributions on the first escalão.
* [corpo] 45: application to pending requests and the 2022-03-31 deadline (spent transitional rule, formalized).

## Modelling choices and readings
* Judgment facts ("condições de saúde adequadas", "inobservância dos deveres ... mediante informação fundamentada",
  "pleno uso das suas faculdades") are `Bool` inputs.
* Working-day periods ("dias úteis") use `Law.Prazos.addC` over the national business-day calendar `Law.Prazos.pt`,
  on day numbers (`Date.toDays`). Plain "dias" (9 n.º 7, 9 n.º 9, 10 n.º 1 d), 12 n.º 2) are left to a counting
  function parameter `count start n` (the text does not say whether CPA or CC counting applies).
* 5 d): "nas situações de cuidador informal principal" is read (A) as limiting the whole alínea to principal carers
  (consistent with ECI art. 2 n.º 3, read in this session: the non-principal carer is just "quem acompanha e cuida
  de forma regular"), or (B) as limiting only the cohabitation alternative. `art5_readings_differ`.
* 20: the income figures (categories of DL 70/2010 art. 3) are inputs already characterised under that act; this
  module only fixes the reference month, the average and the duodécimos. Divisions are floored (the text gives no
  rounding). Membership of the household outside alínea b) of art. 4 DL 70/2010 is a `Bool` input.
* 28 n.º 1: "por período superior a 30 dias seguidos": strictly more than 30 days.
* 29 n.º 1 h): "por período superior a 6 meses": the current date is strictly after the suspension start + 6 months.
* 30 n.º 2 b): "redução superior a 20 %": strictly above 20 000 milli-percent.
* 34: the five years end on the corresponding day (`Law.Prazos.addMonths` by 60 months) counted
  from placement, passed from a Sunday or holiday (Código Civil arts. 279 e) and 296); the right is
  prescribed on any later day. Without the creditor's knowledge the period never starts. The other
  reading: a prescription is a duration, and its end does not pass.
* 36: the contribution on the first escalão of CRC art. 180 is an input (not read); the increment is kept exact with
  `Law.scaled` at 50 % (units of 10⁻⁵ cent).

## Findings
* `noncumulable_benefit_both_suspends_and_ceases`: depends on the reading. Art. 28 n.º 3 suspends
  the subsidy «sempre que deixe de se verificar uma das condições previstas no n.º 1 do artigo
  17.º», and one of them, c), is «Não seja beneficiário de prestações, nos termos do artigo 30.º».
  Art. 29 n.º 1 g) ends the right when the carer starts «a receber uma prestação não acumulável com
  o subsídio».
  - both rules apply to the same fact: the subsidy is suspended, and resumed when the fact ends (28
    n.º 4), and at the same time it ceases, and with it the recognition of the carer (29 n.º 2);
  - art. 29 n.º 1 g) is the special rule for that fact and prevails, and the suspension is for the
    other conditions of art. 17 n.º 1: there is one effect. No defect.

## Notes (not findings)
* 8 n.º 3 cites "n.º 4 do artigo anterior"; in the DB version of art. 7 (vigor 2026-01-03) n.º 4 is the rule that the
  status lasts until the dependency is found not to exist, while the SVI evaluation is in n.º 3. Probably a
  renumbering artefact; modelled as an input `art7n4Situation`.
* 45 n.º 2 cites "nos n.os 2 e 4 do artigo 8.º" for the medical declaration and the proof of the court request; in
  the DB version of art. 8 the proof is in n.º 5 (art. 8 was amended, vigor 2024-11-11). Spent rule; no effect.
* 9 n.º 9 lists d), e), f) as the documents to be delivered within 90 days but not g) (cohabitation declaration),
  added to n.º 2; the general notice of n.º 6 still covers a missing g).
* `art5_excludes_art30_bc`: a recognised carer cannot hold the benefits of 30 n.º 1 b)-c) at recognition, so these
  grounds only bite for benefits granted later (30 n.º 1 says "que sejam atribuídas").

## Left out
* The content of the PIE (12 n.º 1, 3, 4) and the list of proof means (32 n.º 1) beyond their deadlines.
-/

namespace Law.Acts.DR_1_2022.P007

open Law
open Law.Prazos (passaFim)

/-- Ten working days after day number `s` (start day excluded), national calendar. -/
def tenWorkingDays (s : Nat) : Nat := Law.Prazos.addC Law.Prazos.pt.biz s 10

/-! ## Art. 5 — generic requirements of the carer -/

/-- Family tie with the cared person. -/
inductive Tie where
  | spouseOrPartner
  | kin (degree : Nat)      -- parente ou afim, straight or collateral line, with its degree
  | none
  deriving DecidableEq, Repr

def Tie.qualifies : Tie → Bool
  | .spouseOrPartner => true
  | .kin g => decide (g ≤ 4)
  | .none => false

structure Carer where
  legalResidence : Bool
  age : Nat
  healthAdequate : Bool
  available : Bool
  tie : Tie
  cohabits : Bool
  principal : Bool
  absInvalidityPension : Bool
  specialInvalidityPension : Bool
  dependencyBenefit : Bool

/-- 5 d), reading A: the whole alínea applies only to the principal carer. -/
def art5dA (c : Carer) : Bool :=
  !c.principal || c.tie.qualifies || (c.tie == .none && c.cohabits)

/-- 5 d), reading B: the family tie is always required; the cohabitation alternative is for principal carers. -/
def art5dB (c : Carer) : Bool :=
  c.tie.qualifies || (c.principal && c.tie == .none && c.cohabits)

/-- Source: DR 1/2022 [corpo] art. 5 a)-e) (vigor 2024-11-11). Cumulative generic requirements of the carer
(reading A of alínea d)). -/
def art5Eligible (c : Carer) : Bool :=
  c.legalResidence && decide (18 ≤ c.age) && c.healthAdequate && c.available && art5dA c &&
  !c.absInvalidityPension && !c.specialInvalidityPension && !c.dependencyBenefit

def art5EligibleB (c : Carer) : Bool :=
  c.legalResidence && decide (18 ≤ c.age) && c.healthAdequate && c.available && art5dB c &&
  !c.absInvalidityPension && !c.specialInvalidityPension && !c.dependencyBenefit

/-- The two readings of 5 d) differ exactly for a non-principal carer without a qualifying tie. -/
theorem art5_readings_differ :
    ∃ c : Carer, art5Eligible c = true ∧ art5EligibleB c = false :=
  ⟨⟨true, 30, true, true, .none, false, false, false, false, false⟩, by decide, by decide⟩

theorem art5_readings_agree_for_principal (c : Carer) (h : c.principal = true) :
    art5Eligible c = art5EligibleB c := by
  simp [art5Eligible, art5EligibleB, art5dA, art5dB, h]

/-- A 4.º grau relative qualifies, a 5.º grau one does not (unless cohabiting principal carer, without tie). -/
theorem kin_degree_cliff : (Tie.kin 4).qualifies = true ∧ (Tie.kin 5).qualifies = false := by decide

/-! ## Art. 8 — consent of the cared person -/

inductive MedIssuer where
  | anyDoctor
  | issSVI          -- serviços de verificação de incapacidade permanente do ISS
  deriving DecidableEq, Repr

structure Consent where
  caredAdult : Bool
  fullFaculties : Bool
  signedByCared : Bool
  medicalDecl : Option MedIssuer
  signedByLegalRep : Bool
  art7n4Situation : Bool      -- "situações previstas no n.º 4 do artigo anterior"
  -- provisional consent (n.º 4-5)
  provisionalSignerTie : Option Tie
  courtRequestProof : Bool

/-- Source: DR 1/2022 [corpo] art. 8 n.º 2-3 (vigor 2024-11-11). Definitive consent: signed by the adult cared
person with a medical declaration of full faculties (issued by the ISS SVI in the art. 7 n.º 4 situations), or by the
legal representative. -/
def definitiveConsent (k : Consent) : Bool :=
  k.signedByLegalRep ||
  (k.caredAdult && k.signedByCared &&
    match k.medicalDecl with
    | some i => !k.art7n4Situation || i == .issSVI
    | none => false)

/-- Source: DR 1/2022 [corpo] art. 8 n.º 4-5 (vigor 2024-11-11). Provisional consent: cared person not in full
faculties, given by a spouse/partner or relative up to the 4.º grau, the request instructed with proof of the court
request for suprimento de consentimento. -/
def provisionalConsent (k : Consent) : Bool :=
  !k.fullFaculties &&
  (match k.provisionalSignerTie with
   | some t => t.qualifies
   | none => false) && k.courtRequestProof

/-- Source: DR 1/2022 [corpo] art. 8 n.º 6 (vigor 2024-11-11). Who may sign the cohabitation declaration when the
cared person is not in full faculties. -/
def mayDeclareCohabitation (fullFaculties : Bool) (signerIsCared : Bool) (signerTie : Tie) : Bool :=
  if fullFaculties then signerIsCared else signerTie.qualifies

/-- In the art. 7 n.º 4 situations a declaration from an ordinary doctor does not suffice. -/
theorem svi_required (k : Consent) (h4 : k.art7n4Situation = true) (hr : k.signedByLegalRep = false)
    (hm : k.medicalDecl = some .anyDoctor) : definitiveConsent k = false := by
  simp [definitiveConsent, h4, hr, hm]

/-! ## Art. 9 — recognition procedure -/

structure Docs where
  a_id : Bool
  b_residence : Bool          -- "quando aplicável": true if not applicable
  c_honourDecl : Bool
  d_consent : Bool
  e_courtRequest : Bool       -- true if not applicable
  f_mutualAid : Bool          -- true if not applicable
  g_cohabitation : Bool       -- true if not applicable

/-- Source: DR 1/2022 [corpo] art. 9 n.º 2 (vigor 2024-11-11). The request is complete. -/
def Docs.complete (d : Docs) : Bool :=
  d.a_id && d.b_residence && d.c_honourDecl && d.d_consent && d.e_courtRequest && d.f_mutualAid &&
  d.g_cohabitation

/-- Source: DR 1/2022 [corpo] art. 9 n.º 9 (vigor 2024-11-11). Provisional recognition on submission with a)-c) and
the declaration that the requirements are met. -/
def provisionalRecognition (d : Docs) (declaresRequirements : Bool) : Bool :=
  d.a_id && d.b_residence && d.c_honourDecl && declaresRequirements

/-- Source: DR 1/2022 [corpo] art. 9 n.º 9-10 (vigor 2024-11-11). Liminary rejection after provisional
recognition: some of d)-f) not delivered by the end of the 90 days (`count` = counting rule). -/
def provisionalRejected (count : Nat → Nat → Nat) (submitted : Nat) (deliveredBy : Option Nat)
    (d : Docs) : Bool :=
  let ok := d.d_consent && d.e_courtRequest && d.f_mutualAid
  match deliveredBy with
  | some t => !ok || decide (count submitted 90 < t)
  | none => true

/-- Source: DR 1/2022 [corpo] art. 9 n.º 6 (vigor 2024-11-11). Missing documents: 10 working days from
notification, else liminary rejection. -/
def missingDocsRejected (notified : Nat) (deliveredOn : Option Nat) : Bool :=
  match deliveredOn with
  | some t => decide (tenWorkingDays notified < t)
  | none => true

/-- Source: DR 1/2022 [corpo] art. 9 n.º 7 (vigor 2024-11-11). Decision deadline: 20 days from the request or from
the perfected request, if there was one. -/
def decisionDeadline (count : Nat → Nat → Nat) (request : Nat) (perfected : Option Nat) : Nat :=
  count (perfected.getD request) 20

/-- Source: DR 1/2022 [corpo] art. 9 n.º 4-5 (vigor 2024-11-11). Date the request counts as instructed when it
depends on the transitory-dependency certification: holder of CD 1.º grau → date of the doctor's/services'
declaration; not holder → date of the SVI certification; otherwise the submission date. -/
def instructedOn (submitted : Nat) (needsTransitoryCare : Bool) (holdsCD1 : Bool)
    (doctorDecl sviCert : Option Nat) : Option Nat :=
  if needsTransitoryCare then (if holdsCD1 then doctorDecl else sviCert) else some submitted

/-- Source: DR 1/2022 [corpo] art. 9 n.º 3 (vigor 2024-11-11). The recognition stays pending while the benefits of
art. 7 n.º 1 c) requested simultaneously are undecided. -/
def pendingOnBenefits (simultaneousBenefitRequest benefitDecided : Bool) : Bool :=
  simultaneousBenefitRequest && !benefitDecided

/-- Provisional recognition is possible with g) missing; completeness (n.º 2) is not. -/
theorem provisional_without_g :
    ∃ d : Docs, provisionalRecognition d true = true ∧ d.complete = false :=
  ⟨⟨true, true, true, true, true, true, false⟩, by decide, by decide⟩

/-! ## Art. 10 — cessation of the status -/

structure StatusFacts where
  residenceLost : Bool
  carerInvalidOrDependent : Bool
  dutiesBreachedReported : Bool
  requirementsArts4_5_7Lost : Bool
  withdrawalOrDeath : Bool
  -- d): consent after the maior acompanhado decision
  courtDecisionCommunicated : Option Nat
  companionConsentOn : Option Nat

/-- Source: DR 1/2022 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The status ceases on any ground a)-f); for d), the
companion's consent not delivered within 30 days of the communication of the court decision (`today` = day number). -/
def statusCeases (count : Nat → Nat → Nat) (f : StatusFacts) (today : Nat) : Bool :=
  let d := match f.courtDecisionCommunicated with
    | some c =>
      let e := count c 30
      match f.companionConsentOn with
      | some t => decide (e < t) && decide (e < today)
      | none => decide (e < today)
    | none => false
  f.residenceLost || f.carerInvalidOrDependent || f.dutiesBreachedReported || d ||
  f.requirementsArts4_5_7Lost || f.withdrawalOrDeath

/-- Source: DR 1/2022 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Deadline (day number) to communicate a change in the
requirements: 10 working days. -/
def statusChangeDeadline (changeDay : Nat) : Nat := tenWorkingDays changeDay

/-! ## Art. 12 — PIE -/

/-- Source: DR 1/2022 [corpo] art. 12 n.º 2 (vigor 1900-01-01). The PIE is drawn up at most 30 days after the
recognition is granted. -/
def pieOnTime (count : Nat → Nat → Nat) (granted drawnUp : Nat) : Bool :=
  decide (drawnUp ≤ count granted 30)

/-- Source: DR 1/2022 [corpo] art. 12 n.º 5-6 (vigor 1900-01-01). Next compulsory review: at least once per semester
after the last one (earlier whenever needs change). -/
def pieNextReviewDue (lastReview : Date) : Date := Law.Prazos.addMonths lastReview 6

def pieReviewRequired (lastReview today : Date) (needsChanged : Bool) : Bool :=
  needsChanged || decide (pieNextReviewDue lastReview ≤ today)

/-! ## Art. 20 — reference income -/

structure Member where
  isCaredPerson : Bool
  otherArt4Member : Bool          -- member under the other alíneas of art. 4 DL 70/2010
  kinDegree : Option Nat          -- parente/afim, straight or collateral line
  adult : Bool

/-- Source: DR 1/2022 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Household: art. 4 DL 70/2010 plus the cared person,
alínea b) replaced by adult relatives up to the 4.º grau. -/
def Member.inHousehold (m : Member) : Bool :=
  m.isCaredPerson || m.otherArt4Member ||
  (m.adult && match m.kinDegree with
    | some g => decide (g ≤ 4)
    | none => false)

structure WorkIncome where
  variable_ : Bool
  secondMonthBefore : Cents       -- remuneration registered for the second month before the request
  arrearsForEarlier : Cents       -- part of it relating to earlier activity (n.º 6)
  equivalenceRegistrations : Cents -- registrations by equivalence (n.º 5)
  last3 : Cents × Cents × Cents   -- last three months, for variable income (n.º 7)
  holidayPay : Cents              -- annual subsídio de férias
  christmasPay : Cents            -- annual subsídio de Natal

/-- Source: DR 1/2022 [corpo] art. 20 n.º 5-8 (vigor 1900-01-01). Monthly dependent-work income: second month before
the request, without equivalence registrations or arrears for earlier activity; three-month average if variable;
plus the duodécimos of holiday and Christmas pay. -/
def WorkIncome.monthly (w : WorkIncome) : Cents :=
  let base :=
    if w.variable_ then (w.last3.1 + w.last3.2.1 + w.last3.2.2) / 3
    else w.secondMonthBefore - w.arrearsForEarlier - w.equivalenceRegistrations
  base + (w.holidayPay + w.christmasPay) / 12

/-- Source: DR 1/2022 [corpo] art. 20 n.º 8-9 (vigor 1900-01-01). Monthly pension/social benefit income: second month
before the request, without retroactive amounts, plus the duodécimos of holiday and Christmas pay (pensions only). -/
def pensionMonthly (secondMonthBefore retroactive holidayPay christmasPay : Cents) : Cents :=
  secondMonthBefore - retroactive + (holidayPay + christmasPay) / 12

/-- Source: DR 1/2022 [corpo] art. 20 n.º 2, 10 (vigor 1900-01-01). Reference income: sum over the household members;
ISS may use more recent data where it holds it. -/
def referenceIncome (members : List (Member × Cents)) (moreRecent : Option Cents) : Cents :=
  match moreRecent with
  | some r => r
  | none => (members.filter (fun p => p.1.inHousehold)).foldl (fun acc p => acc + p.2) 0

/-- A minor 2.º grau relative counts only through another alínea of art. 4 DL 70/2010. -/
theorem minor_relative_not_by_n1 :
    Member.inHousehold ⟨false, false, some 2, false⟩ = false := by decide

/-! ## Art. 26 — reassessment -/

/-- Source: DR 1/2022 [corpo] art. 26 n.º 1-3 (vigor 1900-01-01). Reassessment: officially 12 months after the start
or the last reassessment; also on a communicated change of household or income, or a change of the resource
condition. -/
def reassessmentDue (startOrLast today : Date) (householdChangeCommunicated incomeChangeCommunicated
    resourceConditionChanged : Bool) : Bool :=
  decide (Law.Prazos.addMonths startOrLast 12 ≤ today) || householdChangeCommunicated ||
  incomeChangeCommunicated || resourceConditionChanged

/-! ## Art. 28 — suspension and resumption -/

structure SuspFacts where
  careInterruptedDays : Nat       -- consecutive days without permanent care
  institutionalizedDays : Nat     -- consecutive days in social response / RNCCI / hospital
  caredIsMinor : Bool
  carerKeepsAccompanying : Bool
  art17n1Holds : Bool             -- all conditions of art. 17 n.º 1 (a)-c)) hold

/-- Source: DR 1/2022 [corpo] art. 28 n.º 1-3 (vigor 1900-01-01). Suspension grounds. -/
def suspended (s : SuspFacts) : Bool :=
  decide (30 < s.careInterruptedDays) ||
  (decide (30 < s.institutionalizedDays) && !(s.caredIsMinor && s.carerKeepsAccompanying)) ||
  !s.art17n1Holds

/-- Source: DR 1/2022 [corpo] art. 28 n.º 4 (vigor 1900-01-01). Payment resumes in the month after the month in
which ISS learned of the facts: returns (year, month). -/
def resumeMonth (known : Date) : Nat × Nat :=
  if known.m = 12 then (known.y + 1, 1) else (known.y, known.m + 1)

theorem thirty_days_no_suspension (s : SuspFacts) (h1 : s.careInterruptedDays ≤ 30)
    (h2 : s.institutionalizedDays ≤ 30) (h3 : s.art17n1Holds = true) : suspended s = false := by
  have a : decide (30 < s.careInterruptedDays) = false := by simp; omega
  have b : decide (30 < s.institutionalizedDays) = false := by simp; omega
  simp [suspended, a, b, h3]

/-- The minors' exception covers only institutionalization: an interruption of care still suspends. -/
theorem minor_exception_not_for_interruption (s : SuspFacts) (h : 30 < s.careInterruptedDays) :
    suspended s = true := by
  simp [suspended, h]

/-! ## Art. 30 — cumulation -/

inductive Benefit where
  | unemployment
  | dependency
  | absInvalidity               -- or special-regime invalidity pension
  | oldAge (early : Bool)
  | occupationalAbsolute        -- occupational disease, absolute permanent incapacity for any work
  | other
  deriving DecidableEq, Repr

/-- Source: DR 1/2022 [corpo] art. 30 n.º 2 (vigor 1900-01-01). Early pension cumulable only if the household
included a CD 2.º grau / third-person-assistance holder (or CD 1.º grau in ECI art. 3 n.º 2 cases) at the pension
request or within 12 months after it, and the pension was reduced by more than 20 % (milli-percent). -/
def earlyPensionCumulable (qualifyingHouseholdWithin12m : Bool) (reduction : Rate) : Bool :=
  qualifyingHouseholdWithin12m && decide (20000 < reduction)

/-- Source: DR 1/2022 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Benefit not cumulable with the subsidy. -/
def nonCumulable (b : Benefit) (qualifyingHouseholdWithin12m : Bool) (reduction : Rate) : Bool :=
  match b with
  | .unemployment | .dependency | .absInvalidity | .occupationalAbsolute => true
  | .oldAge false => true
  | .oldAge true => !earlyPensionCumulable qualifyingHouseholdWithin12m reduction
  | .other => false

theorem early_pension_20_percent_cliff :
    nonCumulable (.oldAge true) true 20000 = true ∧ nonCumulable (.oldAge true) true 20001 = false := by
  decide

/-- Art. 5 e) already excludes, at recognition, holders of the benefits of 30 n.º 1 b)-c). -/
theorem art5_excludes_art30_bc (c : Carer) (h : art5Eligible c = true) :
    c.absInvalidityPension = false ∧ c.specialInvalidityPension = false ∧ c.dependencyBenefit = false := by
  simp [art5Eligible] at h
  refine ⟨?_, ?_, ?_⟩ <;> simp_all

/-! ## Art. 29 — cessation of the subsidy -/

inductive CessCause where
  | residence | cohabitation | invalidity | withdrawalOrDeath | duties | recognitionConditions
  | nonCumulableBenefit | longSuspension | resourceCondition | oldAgePension
  deriving DecidableEq, Repr

structure CessFacts where
  residenceLost : Bool
  cohabitationEnded : Bool
  carerInvalidOrDependent : Bool
  withdrawalOrDeath : Bool
  dutiesBreachedReported : Bool
  recognitionConditionsLost : Bool
  newBenefit : Option Benefit
  qualifyingHouseholdWithin12m : Bool
  pensionReduction : Rate
  suspendedSince : Option Date

/-- Source: DR 1/2022 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Cessation grounds a)-h); h): suspended for more than
6 months. -/
def subsidyCeases (f : CessFacts) (today : Date) : Bool :=
  f.residenceLost || f.cohabitationEnded || f.carerInvalidOrDependent || f.withdrawalOrDeath ||
  f.dutiesBreachedReported || f.recognitionConditionsLost ||
  (match f.newBenefit with
   | some b => nonCumulable b f.qualifyingHouseholdWithin12m f.pensionReduction
   | none => false) ||
  (match f.suspendedSince with
   | some s => decide (Law.Prazos.addMonths s 6 < today)
   | none => false)

/-- Source: DR 1/2022 [corpo] art. 29 n.º 2-4 (vigor 1900-01-01). Status after the subsidy ceases: lost
automatically, unless the cause is a change of the resource condition or an old-age pension and the official
reassessment finds the recognition conditions still met. -/
def statusKeptAfterCessation (cause : CessCause) (reassessmentConfirms : Bool) : Bool :=
  (cause == .resourceCondition || cause == .oldAgePension) && reassessmentConfirms

/-- Finding that depends on the reading: if 28 n.º 3 and 29 n.º 1 g) both apply, starting a
non-cumulable benefit suspends the subsidy and is also a ground of cessation. No defect if g), as
the special rule, prevails. That art. 17 n.º 1 c) then fails is a hypothesis (`h17`), not derived.
-/
theorem noncumulable_benefit_both_suspends_and_ceases (s : SuspFacts) (f : CessFacts) (today : Date)
    (b : Benefit) (hb : f.newBenefit = some b)
    (hn : nonCumulable b f.qualifyingHouseholdWithin12m f.pensionReduction = true)
    (h17 : s.art17n1Holds = false) :
    suspended s = true ∧ subsidyCeases f today = true := by
  constructor
  · simp [suspended, h17]
  · simp [subsidyCeases, hb, hn]

/-- Cessation for an ordinary ground always takes the status with it. -/
theorem status_lost_on_benefit (r : Bool) :
    statusKeptAfterCessation .nonCumulableBenefit r = false := by
  cases r <;> decide

/-! ## Art. 32, 33 — proof and duty to declare -/

/-- Source: DR 1/2022 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Missing proof: 10 working days from notification,
else the request is rejected. -/
def subsidyProofRejected (notified : Nat) (deliveredOn : Option Nat) : Bool :=
  match deliveredOn with
  | some t => decide (tenWorkingDays notified < t)
  | none => true

/-- Source: DR 1/2022 [corpo] art. 33 (vigor 1900-01-01). Deadline (day number) to declare a suspension/cessation
event (residence, household, income, work, impossibility, institutional care, withdrawal/death): 10 working days
from its occurrence. -/
def declarationDeadline (occurrence : Nat) : Nat := tenWorkingDays occurrence

theorem declaration_deadline_at_least_ten_days (o : Nat) : o + 10 ≤ declarationDeadline o := by
  unfold declarationDeadline tenWorkingDays
  exact Law.Prazos.addC_ge Law.Prazos.pt.biz o 10

/-! ## Art. 34 — prescription -/

/-- Source: DR 1/2022 [corpo] art. 34 n.º 1-3 (vigor 1900-01-01). The right to an instalment is prescribed (and
reverts to ISS) after five years running from the day after it was placed for payment with the
creditor's knowledge, the end passed from a Sunday or holiday; an instalment suspended for the
holder's default counts as placed for payment on its suspension date. -/
def prescribed (placedForPayment : Option Date) (creditorKnew : Bool) (suspendedForDefault : Option Date)
    (today : Date) : Bool :=
  let start := match suspendedForDefault with
    | some s => some s
    | none => if creditorKnew then placedForPayment else none
  match start with
  | some p => decide (passaFim (Law.Prazos.addMonths p 60) < today)
  | none => false

/-- The five years end on Sunday, 8 March 2026: Monday the 9th is still in time. -/
example : prescribed (some ⟨2021, 3, 8⟩) true none ⟨2026, 3, 9⟩ = false ∧
    prescribed (some ⟨2021, 3, 8⟩) true none ⟨2026, 3, 10⟩ = true := by
  decide +kernel

theorem no_knowledge_no_prescription (p : Option Date) (t : Date) :
    prescribed p false none t = false := by
  simp [prescribed]

/-! ## Art. 36 — increment for voluntary social insurance -/

/-- Source: DR 1/2022 [corpo] art. 36 n.º 1-2 (vigor 1900-01-01). Increment (units of 10⁻⁵ cent): 50 % of the
contributions on the first escalão of CRC art. 180, while enrolled in the voluntary social insurance and paying
regularly. -/
def svIncrement (enrolledSSV payingRegularly : Bool) (contributionFirstEscalao : Cents) : Int :=
  if enrolledSSV && payingRegularly then Law.scaled contributionFirstEscalao 50000 else 0

/-! ## Art. 45 — transitional rule -/

/-- Source: DR 1/2022 [corpo] art. 45 n.º 2 (vigor 1900-01-01). Last day to deliver the medical declaration and the
proof of the request for the maior acompanhado action. -/
def transitionalDeadline : Date := ⟨2022, 3, 31⟩

/-- Source: DR 1/2022 [corpo] art. 45 n.º 1-2 (vigor 1900-01-01). The decree applies to requests pending at its
entry into force; for those, the documents delivered by 2022-03-31 are on time. -/
def transitionalDocsOnTime (pendingAtEntry : Bool) (delivered : Date) : Bool :=
  pendingAtEntry && decide (delivered ≤ transitionalDeadline)

end Law.Acts.DR_1_2022.P007
