import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 145/2016 (PDR 2020, support for vocational training in agriculture): definitions, training types,
# eligibility, obligations, support level, decision, acceptance, execution and payment requests

## Articles formalized
3 (certified training entity; *jovem agricultor*: 18 to 40 years inclusive at the application date, first
installation, as the person responsible), 6 (training types, 50 h base course, 135 / 140 h ceiling for specific
training, PRODER projects approved from 1 January 2013), 7 (eligibility criteria, subcontracting of certified
trainers, later verification of b) and of g)/h)), 11 (obligations: 3-year document retention, final report within 90
days, proof of start through a payment request, extension), 12 (non-repayable grant capped at 100 % / 80 %, flat 3 %
indirect costs, charge to trainees capped at the uncovered part), 15 (45 working days for the opinion, 60 for the
decision, 5 to communicate it, failure to deliver documents, prior hearing), 17 (30 working days to submit the term of
acceptance, caducity unless justified), 18 (start within six months, extension), 19 (payment methods, four requests per
year, last request within 90 days, closure-year cutoff six months before closure, simplified costs exempt).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). Working-day periods ("dias úteis", arts. 15 and 17) are counted with
  `Law.Prazos.addC` over the business days of a calendar `C` (start day excluded); every theorem holds for every
  calendar.
* Plain "90 dias" (art. 11 n.º 1 m), art. 19 n.º 5): the portaria gives no counting rule. The deadline is a function of
  a counting regime `count start length`; `ccCount` (Código Civil art. 279, `ccEnd`) is offered as one instance.
* Month periods (art. 18 n.º 1, art. 19 n.º 7, art. 11 n.º 1 h)) use `addMonths` / `subMonths`, clamping the day to the
  end of the target month.
* Art. 17 n.º 2 does not say when the 30 working days start; we start them from the notification of the approval
  decision (input `notified`).
* Art. 7 n.ºs 3–4 ("pode ser aferido até"): the criterion must hold on the day it is checked, and that day may be as
  late as the first payment request (b) or the term of acceptance (g, h). All other criteria are checked at the
  application.
* Art. 7 n.º 1 h) iii) "experiência profissional não inferior a três anos": at least 36 months.
* Art. 12: money in cents, rates in milli-percent; caps are rounded down to the cent (the portaria does not round).
  The grant actually awarded is an input bounded by the cap; n.º 5 bounds the charge to trainees by
  "despesa total elegível não comparticipada", read as eligible expense minus the grant actually awarded.
* Facts left to judgment (adequate degree, "devidamente justificados", annex I domains, Portaria 357-A/2008 modules,
  Portaria 60-A/2015 limits) are `Bool` inputs.

## Theorems
* `jovem_inclusive_40`: a candidate aged 40 years and 364 days qualifies; on the 41st birthday she does not.
* `base_full_grant_no_charge`, `specific_charge_le_20pct`, `grant_plus_charge_le_eligible` (art. 12 n.ºs 2 and 5).
* `opinion_before_decision`, `communication_latest` (art. 15 n.ºs 4 and 7, any calendar).
* `closure_cutoff_before_conclusion` (art. 19 n.º 7 vs n.º 5): in the closure year, when the plan ends less than six
  months before closure, the last payment request is due before the plan ends.
* `art11_ext_not_report` (art. 11 n.º 2 vs art. 19 n.º 6): an IFAP extension of the last payment request does not move
  the 90-day deadline of the final report.

## Notes (not findings)
* Art. 19 n.º 7 can bring the last-request deadline before the end of the plan (theorem above). Since n.º 7 is the
  later special rule for the closure year and n.º 6 allows extensions only of n.º 5, the two numbers do not conflict;
  they just make n.º 5 unusable for plans ending close to the PDR 2020 closure.
* Art. 11 n.º 1 m) and art. 19 n.º 5 both run 90 days from the end of the plan; art. 19 n.º 5 makes payment depend on
  verification of the report, so the paragraphs fit together.
* The DB text of art. 19 n.º 7 ends with ".;", a typographical slip.

## Left out
The content of annex I (thematic domains) and annex II (eligible expenses), the selection criteria of art. 10, and the
DL 159/2014 obligations and criteria that the articles refer to.
-/

namespace Law.Acts.Portaria_145_2016.P007
open Law Law.Date Law.Prazos

/-! ## Art. 3 — definitions -/

/-- Completed years of age on day `d` for someone born on `birth`. -/
def ageYears (birth d : Date) : Nat :=
  d.y - birth.y - (if d.m < birth.m || (d.m == birth.m && d.d < birth.d) then 1 else 0)

structure YoungFarmer where
  birth : Date
  /-- date of submission of the application -/
  application : Date
  /-- installs for the first time on an agricultural holding -/
  firstInstallation : Bool
  /-- does so as the person responsible for the holding -/
  responsible : Bool

/-- Source: Portaria 145/2016 [decreto] art. 3 b) (vigor 1900-01-01). «Jovem agricultor»: aged 18 to 40 inclusive at the
application date, first installation, as responsible for the holding. -/
def isJovemAgricultor (f : YoungFarmer) : Bool :=
  let a := ageYears f.birth f.application
  decide (18 ≤ a) && decide (a ≤ 40) && f.firstInstallation && f.responsible

/-- "Inclusive" covers the whole 41st year of life: the day before the 41st birthday qualifies, the birthday does not. -/
theorem jovem_inclusive_40 :
    isJovemAgricultor ⟨⟨1980, 5, 17⟩, ⟨2021, 5, 16⟩, true, true⟩ = true ∧
    isJovemAgricultor ⟨⟨1980, 5, 17⟩, ⟨2021, 5, 17⟩, true, true⟩ = false ∧
    isJovemAgricultor ⟨⟨2003, 5, 17⟩, ⟨2021, 5, 16⟩, true, true⟩ = false := by decide

/-! ## Art. 6 — training types and durations -/

inductive Typology
  /-- n.º 1 a) i): base training, young farmers with installation approved under PDR 2020 -/
  | baseJovemPDR
  /-- n.º 1 a) ii): base training, young farmers with installation approved under PRODER -/
  | baseJovemPRODER
  /-- n.º 1 b) i): specific training, workers of farms, forest holdings, agri-food firms (annex I TFEU), ZIF managers -/
  | specificWorker
  /-- n.º 1 b) ii): specific training, senior technicians giving technical support in the sector -/
  | specificTechnician
  deriving DecidableEq, Repr

def Typology.isBase : Typology → Bool
  | .baseJovemPDR | .baseJovemPRODER => true
  | _ => false

structure Trainee where
  jovemAgricultor : Bool
  installationApprovedPDR : Bool
  installationApprovedPRODER : Bool
  /-- approval date of the PRODER investment project, if any -/
  proderInvestmentApproval : Option Date
  /-- worker of a farm / forest holding / annex-I agri-food firm / ZIF managing entity -/
  sectorWorker : Bool
  /-- senior technician acting in technical support in the agricultural, agri-food or forest sector -/
  supportTechnician : Bool

/-- Source: Portaria 145/2016 [decreto] art. 6 n.º 1 (vigor 2019-07-27). Who each training type may be addressed to;
PRODER projects only if the investment was approved from 1 January 2013. -/
def traineeFits : Typology → Trainee → Bool
  | .baseJovemPDR, t => t.jovemAgricultor && t.installationApprovedPDR
  | .baseJovemPRODER, t =>
      t.jovemAgricultor && t.installationApprovedPRODER &&
      (match t.proderInvestmentApproval with
       | some d => decide ((⟨2013, 1, 1⟩ : Date) ≤ d)
       | none => false)
  | .specificWorker, t => t.sectorWorker
  | .specificTechnician, t => t.supportTechnician

/-- Source: Portaria 145/2016 [decreto] art. 6 n.º 4 (vigor 2019-07-27). Ceiling of specific training: 135 h in
Portugal, 140 h in another EU Member State. -/
def specificMaxHours (otherMemberState : Bool) : Nat := if otherMemberState then 140 else 135

structure Course where
  typology : Typology
  hours : Nat
  otherMemberState : Bool
  /-- n.º 2: built on the short units of reference 621312, code 7580 -/
  followsRef621312 : Bool
  /-- n.º 3: respects the modules of annex I of Portaria 357-A/2008 -/
  followsP357A2008 : Bool
  /-- n.º 4: domain of annex I, matching DGADR's sectoral needs -/
  annexIDomain : Bool
  /-- n.º 4: could be framed in an ESF operational programme -/
  fseFundable : Bool

/-- Source: Portaria 145/2016 [decreto] art. 6 n.ºs 2–4 (vigor 2019-07-27). Content and duration of each type:
PDR base course = unit 7580 of 50 h; PRODER base course = modules of Portaria 357-A/2008; specific training at most
135 / 140 h, on annex I domains, not ESF-fundable. -/
def courseOk (c : Course) : Bool :=
  match c.typology with
  | .baseJovemPDR => c.followsRef621312 && c.hours == 50
  | .baseJovemPRODER => c.followsP357A2008
  | .specificWorker | .specificTechnician =>
      decide (c.hours ≤ specificMaxHours c.otherMemberState) && c.annexIDomain && !c.fseFundable

/-! ## Art. 7 — eligibility of the beneficiary (the training entity) -/

structure Staff where
  adequateDegree : Bool
  pedagogicalRequired : Bool
  pedagogicalSkills : Bool
  experienceMonths : Nat
  trainingInDomain : Bool

/-- Source: Portaria 145/2016 [decreto] art. 7 n.º 1 h) (vigor 1900-01-01). Staff requirements: adequate degree,
pedagogical skills when required, at least three years' experience or training in the domains. -/
def staffOk (s : Staff) : Bool :=
  s.adequateDegree && (!s.pedagogicalRequired || s.pedagogicalSkills) &&
  (decide (36 ≤ s.experienceMonths) || s.trainingInDomain)

structure Applicant where
  legallyConstituted : Bool
  /-- b): tax and social-security situation regular on a given day -/
  taxRegularOn : Nat → Bool
  /-- day on which b) is checked -/
  taxCheckDay : Nat
  feaderRepaymentsRegularOrGuarantee : Bool
  convictedFeaderFunds : Bool
  accountsOk : Bool
  /-- f): certified by DGERT (or the sectoral body) for the domains -/
  certified : Bool
  /-- n.º 2: subcontracts certified trainers (art. 3 a)) identified in the application with their domains -/
  subcontractsCertifiedIdentified : Bool
  /-- g): material means allocated, on a given day -/
  materialMeansOn : Nat → Bool
  /-- h): staff allocated, on a given day -/
  staffOn : Nat → List Staff
  /-- day on which g) and h) are checked -/
  ghCheckDay : Nat
  applicationDay : Nat
  acceptanceDay : Nat
  firstPaymentRequestDay : Nat

/-- Source: Portaria 145/2016 [decreto] art. 7 n.ºs 1–4 (vigor 1900-01-01). Criteria a)–h); f) may be replaced by
subcontracting certified trainers (n.º 2, art. 3 a)); b) may be checked up to the first payment request (n.º 3) and
g), h) up to the term of acceptance (n.º 4). Source: Portaria 145/2016 [decreto] art. 3 a) (vigor 1900-01-01). -/
def applicantEligible (a : Applicant) : Bool :=
  a.legallyConstituted &&
  (a.taxRegularOn a.taxCheckDay && decide (a.applicationDay ≤ a.taxCheckDay) &&
    decide (a.taxCheckDay ≤ a.firstPaymentRequestDay)) &&
  a.feaderRepaymentsRegularOrGuarantee && !a.convictedFeaderFunds && a.accountsOk &&
  (a.certified || a.subcontractsCertifiedIdentified) &&
  (decide (a.applicationDay ≤ a.ghCheckDay) && decide (a.ghCheckDay ≤ a.acceptanceDay) &&
    a.materialMeansOn a.ghCheckDay &&
    !(a.staffOn a.ghCheckDay).isEmpty && (a.staffOn a.ghCheckDay).all staffOk)

/-! ## Art. 12 — form, level and limits of the support -/

/-- Source: Portaria 145/2016 [decreto] art. 12 n.º 2 (vigor 2019-07-27). Cap of the grant: 100 % of eligible expense for
base training, 80 % for specific training (milli-percent). -/
def capRate (base : Bool) : Rate := if base then 100000 else 80000

def grantCap (base : Bool) (eligible : Cents) : Cents := eligible * capRate base / 100000

/-- Source: Portaria 145/2016 [decreto] art. 12 n.ºs 1–2 (vigor 2019-07-27). A non-repayable grant within the cap. -/
def grantOk (base : Bool) (eligible grant : Cents) : Bool :=
  decide (0 ≤ grant) && decide (grant ≤ grantCap base eligible)

/-- Source: Portaria 145/2016 [decreto] art. 12 n.º 3 (vigor 2019-07-27). Indirect costs: flat rate of 3 % of the direct
staff costs (annex II, II.A.1 and III.A.1), rounded down to the cent. -/
def indirectCosts (directStaff : Cents) : Cents := directStaff * 3000 / 100000

/-- Source: Portaria 145/2016 [decreto] art. 12 n.º 5 (vigor 2019-07-27). What may be charged to trainees is at most the
eligible expense not covered by the grant. -/
def traineeChargeOk (eligible grant charge : Cents) : Bool :=
  decide (0 ≤ charge) && decide (charge ≤ eligible - grant)

/-- Base training with the full 100 % grant leaves nothing to charge to trainees. -/
theorem base_full_grant_no_charge (e c : Cents) :
    traineeChargeOk e (grantCap true e) c = true ↔ c = 0 := by
  simp only [traineeChargeOk, grantCap, capRate, if_true, decide_eq_true_eq, Bool.and_eq_true]
  rw [Int.mul_ediv_cancel _ (by decide)]
  unfold Cents at *
  constructor
  · intro h; omega
  · intro h; omega

/-- Specific training: when the full 80 % grant is awarded, trainees bear at most 20 % (plus at most one cent of
rounding). -/
theorem specific_charge_le_20pct (e c : Cents) (h : traineeChargeOk e (grantCap false e) c = true) :
    c * 5 ≤ e + 5 := by
  simp only [traineeChargeOk, grantCap, capRate, Bool.false_eq_true, if_false, decide_eq_true_eq,
    Bool.and_eq_true] at h
  unfold Cents at *
  have := Int.emod_add_ediv (e * 80000) 100000
  have := Int.emod_nonneg (e * 80000) (by decide : (100000 : Int) ≠ 0)
  have := Int.emod_lt_of_pos (e * 80000) (by decide : (0 : Int) < 100000)
  omega

/-- Grant and charge together never exceed the eligible expense. -/
theorem grant_plus_charge_le_eligible (e g c : Cents) (hc : traineeChargeOk e g c = true) :
    g + c ≤ e := by
  simp only [traineeChargeOk, decide_eq_true_eq, Bool.and_eq_true] at hc; unfold Cents at *; omega

/-! ## Art. 15 — analysis and decision -/

/-- Source: Portaria 145/2016 [decreto] art. 15 n.º 4 (vigor 1900-01-01). The managing authority's opinion is due within
45 working days of the closing date for applications. -/
def opinionDeadline (C : Cal) (closing : Nat) : Nat := addC C.biz closing 45

/-- Source: Portaria 145/2016 [decreto] art. 15 n.º 7 (vigor 1900-01-01). Decision within 60 working days of the closing
date, after hearing the management committee; communicated within 5 working days of its issue. -/
def decisionDeadline (C : Cal) (closing : Nat) : Nat := addC C.biz closing 60
def communicationDeadline (C : Cal) (issued : Nat) : Nat := addC C.biz issued 5

structure Procedure where
  /-- n.º 3: documents or further elements were requested -/
  docsRequested : Bool
  docsDelivered : Bool
  /-- n.º 6: prior hearing under the CPA before the final decision -/
  heard : Bool
  /-- n.º 7: management committee heard -/
  committeeHeard : Bool
  meetsCriteria : Bool

/-- Source: Portaria 145/2016 [decreto] art. 15 n.ºs 3, 6, 7 (vigor 1900-01-01). Approval requires the requested
documents (failure to deliver is a ground for non-approval), prior hearing and hearing of the committee. -/
def mayApprove (p : Procedure) : Bool :=
  (!p.docsRequested || p.docsDelivered) && p.heard && p.committeeHeard && p.meetsCriteria

theorem addC_strict (c : Nat → Bool) (s : Nat) {j k : Nat} (h : j < k) : addC c s j < addC c s k :=
  Nat.lt_of_lt_of_le (addC_lt c s j) (addC_mono_k c s h)

/-- The opinion is always due strictly before the decision, under any calendar. -/
theorem opinion_before_decision (C : Cal) (s : Nat) : opinionDeadline C s < decisionDeadline C s :=
  addC_strict _ _ (by decide)

/-- A decision issued on its last day reaches the applicant at the latest 65 working days after closing. -/
theorem addC_comp (c : Nat → Bool) (s j k : Nat) : addC c (addC c s j) k = addC c s (j + k) := by
  induction k with
  | zero => rfl
  | succ k ih => rw [addC_succ, ih]; rfl

theorem communication_latest (C : Cal) (s : Nat) :
    communicationDeadline C (decisionDeadline C s) = addC C.biz s 65 :=
  addC_comp _ _ 60 5

/-! ## Art. 17 — term of acceptance -/

/-- Source: Portaria 145/2016 [decreto] art. 17 n.º 2 (vigor 1900-01-01). 30 working days to submit the term of
acceptance (counted here from notification of the approval). -/
def acceptanceDeadline (C : Cal) (notified : Nat) : Nat := addC C.biz notified 30

/-- Source: Portaria 145/2016 [decreto] art. 17 n.º 2 (vigor 1900-01-01). The approval lapses if the term is not
submitted in time, unless a justified reason not attributable to the beneficiary is accepted by the managing authority. -/
def approvalLapses (C : Cal) (notified : Nat) (submitted : Option Nat) (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted &&
  (match submitted with
   | some d => decide (acceptanceDeadline C notified < d)
   | none => true)

/-! ## Art. 18 — execution -/

/-- `t` minus `k` months, day clamped to the end of the target month. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.y * 12 + (t.m - 1) - k
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (daysInMonth y m)⟩

/-- Source: Portaria 145/2016 [decreto] art. 18 n.ºs 1–2 (vigor 1900-01-01). Physical execution must start within six
months of the authenticated submission of the term of acceptance, unless the manager extends it. -/
def startDeadline (acceptance : Date) (extension : Option Date) : Date :=
  match extension with
  | some e => e
  | none => addMonths acceptance 6

/-- Source: Portaria 145/2016 [decreto] art. 18 n.ºs 1–2 (vigor 1900-01-01). Start in time and conclusion within the
period of the approved plan (or its extension). -/
def executionOnTime (acceptance start conclusion planEnd : Date) (startExt endExt : Option Date) : Bool :=
  decide (start ≤ startDeadline acceptance startExt) &&
  decide (conclusion ≤ (endExt.getD planEnd))

/-! ## Art. 11 — obligations of beneficiaries -/

/-- Counting regime for plain "dias": `count start n` is the last day. -/
abbrev Count := Nat → Nat → Nat

/-- Código Civil art. 279 counting on the national calendar (one possible reading). -/
def ccCount : Count := ccEnd pt

/-- Source: Portaria 145/2016 [decreto] art. 11 n.º 1 m) (vigor 2018-11-27). Final execution report due within 90 days
of the conclusion of the training plan. -/
def finalReportDeadline (count : Count) (conclusion : Nat) : Nat := count conclusion 90

/-- Source: Portaria 145/2016 [decreto] art. 11 n.º 1 h) (vigor 2018-11-27). Documents kept for three years from closure
(or from the Commission's acceptance of the closure declaration), or longer if national or state-aid law says so. -/
def retentionEnd (closure : Date) (longerLegal : Option Date) : Date :=
  let base := addMonths closure 36
  match longerLegal with
  | some l => if base < l then l else base
  | none => base

structure Conduct where
  /-- a), b), c), d), f), g), i), j), k), l), n), o): qualitative duties -/
  executesAsApproved : Bool
  keepsLegalConditions : Bool
  publicProcurement : Bool
  publicity : Bool
  accounts : Bool
  singleBankAccountOrJustified : Bool
  organisedFile : Bool
  disseminatesCourses : Bool
  certificatesToSuccessfulTrainees : Bool
  evaluationReport : Bool
  allowsAccess : Bool
  providesMonitoringData : Bool
  /-- e): tax / social-security regular at each payment request -/
  taxRegularAtEachRequest : Bool
  /-- h): documents kept until this date -/
  keptUntil : Date
  /-- m): day of delivery of the final report -/
  finalReportDay : Nat
  /-- p): first payment request date, proving the start of execution -/
  firstPaymentRequest : Date

/-- Source: Portaria 145/2016 [decreto] art. 11 n.ºs 1–2 (vigor 2018-11-27). All duties a)–p): retention until
`retentionEnd`, final report within 90 days of conclusion, start proved by a payment request within the start
deadline of art. 18 (extendable by the manager, n.º 2). Source: Portaria 145/2016 [decreto] art. 18 n.º 1
(vigor 1900-01-01). -/
def compliant (count : Count) (k : Conduct) (closure : Date) (longerLegal : Option Date)
    (conclusionDay : Nat) (acceptance : Date) (startExt : Option Date) : Bool :=
  k.executesAsApproved && k.keepsLegalConditions && k.publicProcurement && k.publicity &&
  k.taxRegularAtEachRequest && k.accounts && k.singleBankAccountOrJustified &&
  decide (retentionEnd closure longerLegal ≤ k.keptUntil) &&
  k.organisedFile && k.disseminatesCourses && k.certificatesToSuccessfulTrainees && k.evaluationReport &&
  decide (k.finalReportDay ≤ finalReportDeadline count conclusionDay) &&
  k.allowsAccess && k.providesMonitoringData &&
  decide (k.firstPaymentRequest ≤ startDeadline acceptance startExt)

/-! ## Art. 19 — payment requests -/

inductive PayMethod | transfer | directDebit | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 145/2016 [decreto] art. 19 n.ºs 2, 3, 8 (vigor 2018-11-27). Only expenses actually paid by bank
transfer, direct debit or cheque, proved by bank statement; not required for simplified costs. -/
def expenseAccepted (simplifiedCost paid : Bool) (m : PayMethod) (bankStatement : Bool) : Bool :=
  simplifiedCost ||
  (paid && (m == .transfer || m == .directDebit || m == .cheque) && bankStatement)

/-- Source: Portaria 145/2016 [decreto] art. 19 n.º 4 (vigor 2018-11-27). At most four payment requests per year and per
approved application. -/
def requestsPerYearOk (n : Nat) : Bool := decide (n ≤ 4)

/-- Source: Portaria 145/2016 [decreto] art. 19 n.ºs 5–7 (vigor 2018-11-27). Last request within 90 days of the
conclusion of the plan (IFAP may extend, n.º 6); in the closure year of PDR 2020 also no later than six months before
the closure date. -/
def lastRequestDeadline (count : Count) (conclusion : Nat) (ifapExt : Option Nat)
    (closureThisYear : Option Date) : Nat :=
  let n5 := ifapExt.getD (count conclusion 90)
  match closureThisYear with
  | some c => min n5 (subMonths c 6).toDays
  | none => n5

/-- In the closure year, a plan ending later than six months before closure must have its last payment request
submitted before it ends: n.º 7 overrides the 90 days of n.º 5. -/
theorem closure_cutoff_before_conclusion (count : Count) (conclusion : Nat) (ext : Option Nat) (c : Date)
    (h : (subMonths c 6).toDays < conclusion) :
    lastRequestDeadline count conclusion ext (some c) < conclusion := by
  simp only [lastRequestDeadline]; omega

/-- Concrete case: closure on 2025-12-31, plan ends 2025-09-01; the last request is due 2025-06-30. -/
example : lastRequestDeadline ccCount (Date.toDays ⟨2025, 9, 1⟩) none (some ⟨2025, 12, 31⟩) =
    Date.toDays ⟨2025, 6, 30⟩ := by decide

/-- Art. 19 n.º 6 lets IFAP extend the last payment request, but no rule extends the final report of art. 11 n.º 1 m)
(art. 11 n.º 2 extends only p)): the report deadline is independent of the extension. -/
theorem art11_ext_not_report (count : Count) (concl e : Nat) (h : count concl 90 < e) :
    finalReportDeadline count concl < lastRequestDeadline count concl (some e) none := by
  simp only [finalReportDeadline, lastRequestDeadline, Option.getD]; exact h

end Law.Acts.Portaria_145_2016.P007
