import Law.Common

/-!
# Varios batch 2077: Portarias 481/2025, 48-A/2026, 62/2026; Regulamento 239/2026; Regulamentos da CMVM 4/2015 and
# 1/2017; Azores assembly resolutions 27/2021/A, 13/2021/A, 2/2002/A, 1/2005/A, 2/2005/A; RCM 35/2017

## Articles formalized
* Portaria 481/2025 art. 13: IFAP opinion within 60 working days of submission; missing complementary elements or no
  answer is a ground for non-approval; the opinion fixes eligible expense and amount to pay.
* Portaria 48-A/2026 art. 2: suspension (until 2026-06-30) of the contributory/tax regularity condition for paying
  the subsídio social de mobilidade. Start of the suspension = the effects date of art. 3 (2026-01-07), read locally.
* Portaria 62/2026 art. 2: fee exemption for renewing a lost cartão de cidadão (n.º 1) or issuing one to replace a
  lost lifelong BI (n.º 2), within 30 days after the calamity ends; means of proof of the cause (n.º 3).
* Regulamento 239/2026 [anexo] art. 3: forms of support, non-repayable; ceiling 3 × IAS unless a justified
  exception is approved by the Comissão de Gestão.
* Regulamento da CMVM 4/2015 art. 6 (5 days), art. 7 (5 days / 3 days with their triggers; all fields vs changed
  fields; one file per register act; disciplinary file attached), art. 8 (30 April yearly; non-disclosure notice
  before the publication deadline), art. 9 (5th working day after the quarter; who must report; blank file),
  art. 18 (3 days, immediately, 3 working days), art. 20 (30 June 2016; 2 months after becoming EIP).
* Regulamento da CMVM 1/2017 art. 2: yearly report by 31 March on the previous calendar year, due even when empty.
* Resoluções ALRAA 27/2021/A art. 4 (6 months), 13/2021/A art. 5 (1 year), ALR 2/2002/A art. 5 (10 months),
  1/2005/A art. 5 (1 year), 2/2005/A art. 5 (3 months): committee report deadlines from the committee's constitution.
* RCM 35/2017 art. 1 (authorisation up to 5 577 900,00 €, condition: no EU carrier offers the route without
  compensation) and art. 3 (annual ceilings), with the carry-over of art. 4 read locally.

## Modelling choices and readings
* "N dias" are calendar days (`Date.addDays`); "N dias úteis" use a working-day calendar parameter `wd`. The same
  CMVM regulation uses both ("três dias" in art. 18 a), "3 dias úteis" in art. 18 c)), so plain "dias" is read as
  calendar days. Months use `addMonths` (same day number, clamped to the end of the month).
* Judgment facts ("situações fundamentadas", "motivo imputável aos fenómenos adversos", "imediatamente") are `Bool`
  inputs. External values (IAS, the end of the calamity declaration, the regularity requirement of Portaria 138/2025
  art. 3 n.º 4-5, the date of constitution of each committee, the transparency-report publication deadline) are
  parameters.
* Portaria 62/2026: requests are covered from the effects date (2026-01-28, art. 3, read locally).

## Findings
None.

## Notes
* RCM 35/2017 art. 3 lists ceilings for 2019-2022 and 2024, none for 2023; they add up exactly to the art. 1 total
  (`annual_caps_sum_to_total`). Read literally, no expense may be charged in 2023 (`no_cap_2023`), and art. 4's
  carry-over ("saldo remanescente do ano que antecede") only reaches 2024 through 2023's zero ceiling. Not claimed as a
  finding: the gap may reflect the planned payment schedule. The DB text keeps the original resolution numbering
  ("3 -", "4 -") inside art. 3 and 4.
* Regulamento da CMVM 4/2015 art. 20 n.º 1 (30 June 2016) is spent in the version in force from 2017-05-01; n.º 2 is
  still a live rule.
* Portaria 48-A/2026: the DB vigor date (2026-04-01) differs from art. 3 ("entra em vigor no dia seguinte à sua
  publicação", effects from 7 January 2026); the effects date is what bounds the suspension here.
* CMVM 4/2015 art. 18: a complaint gets 3 calendar days, idoneidade facts 3 working days (`art18_a_vs_c_differ`).

## Left out
Portaria 481/2025 art. 13 n.º 4 (site-visit criteria are in the call notice); CMVM 4/2015 art. 7 n.º 2-3, 6 and
art. 8 n.º 2 (file formats and annex models); Regulamento 239/2026 art. 3 n.º 4 (contract).
-/

namespace Law.Acts.Varios.P2077

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- First working day on or after `t`, searching at most `fuel` days. -/
def firstWorkingFrom (wd : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | fuel + 1 => if wd t then t else firstWorkingFrom wd (t.addDays 1) fuel

/-- The `n`-th working day after `t` (`t` itself not counted). -/
def addWorkingDays (wd : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => addWorkingDays wd (firstWorkingFrom wd (t.addDays 1) 31) n

/-- Sample calendar for examples: Monday to Friday (holidays ignored). -/
def weekdaysOnly (t : Date) : Bool := decide (Date.weekday t < 5)

/-! ## Portaria 481/2025 [corpo] art. 13 — payment requests -/

/-- Source: Portaria 481/2025 [corpo] art. 13 n.º 1 (vigor 1900-01-01). IFAP issues its opinion on a payment request
at the latest on the 60th working day after submission. -/
def opinionDeadline (wd : Date → Bool) (submitted : Date) : Date := addWorkingDays wd submitted 60

/-- Source: Portaria 481/2025 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The opinion issued on `d` is timely. -/
def opinionTimely (wd : Date → Bool) (submitted d : Date) : Bool := decide (d ≤ opinionDeadline wd submitted)

/-- Source: Portaria 481/2025 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Failing to deliver requested complementary
elements, or not answering, is a ground to refuse the request (no request -> no ground). -/
def groundForNonApproval (elementsRequested delivered answered : Bool) : Bool :=
  elementsRequested && (!delivered || !answered)

/-- Source: Portaria 481/2025 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Content of the opinion: eligible expense,
amount to pay and validation of the expense declared in the request. -/
structure PaymentOpinion where
  eligibleExpense : Cents
  amountToPay : Cents
  expenseValidated : Bool

/-- With a Monday-Friday calendar, a request submitted on Friday 2 January 2026 must be decided by 27 March 2026. -/
example : opinionDeadline weekdaysOnly ⟨2026, 1, 2⟩ = ⟨2026, 3, 27⟩ := by decide +kernel

/-! ## Portaria 48-A/2026 [corpo] art. 2 — mobility subsidy, suspension -/

/-- Source: Portaria 48-A/2026 [corpo] art. 3 (vigor 1900-01-01). The portaria produces effects on 7 January 2026. -/
def suspensionEffectsFrom : Date := ⟨2026, 1, 7⟩

/-- Source: Portaria 48-A/2026 [corpo] art. 2 n.º 1 (vigor 2026-04-01). Art. 3 n.º 4 and 5 of Portaria 138/2025 are
suspended until 30 June 2026. -/
def suspensionEnd : Date := ⟨2026, 6, 30⟩

/-- Source: Portaria 48-A/2026 [corpo] art. 2 n.º 1 (vigor 2026-04-01). Date `d` lies in the suspension period. -/
def inSuspension (d : Date) : Bool := decide (suspensionEffectsFrom ≤ d) && decide (d ≤ suspensionEnd)

/-- Source: Portaria 48-A/2026 [corpo] art. 2 n.º 2 (vigor 2026-04-01). Whether payment of the subsídio social de
mobilidade depends on the beneficiary's contributory and tax regularity: not during the suspension; otherwise what
Portaria 138/2025 art. 3 n.º 4-5 requires (`baseRequirement`, not read here). -/
def paymentRequiresRegularity (baseRequirement : Bool) (d : Date) : Bool :=
  if inSuspension d then false else baseRequirement

/-- The regularity condition comes back on 1 July 2026. -/
theorem regularity_returns_july :
    paymentRequiresRegularity true ⟨2026, 6, 30⟩ = false ∧
    paymentRequiresRegularity true ⟨2026, 7, 1⟩ = true := by decide

/-! ## Portaria 62/2026 [corpo] art. 2 — fee exemption for citizen cards -/

/-- Source: Portaria 62/2026 [corpo] art. 3 (vigor 1900-01-01). Effects from 28 January 2026. -/
def cardEffectsFrom : Date := ⟨2026, 1, 28⟩

/-- Source: Portaria 62/2026 [corpo] art. 2 n.º 1 e 2 (vigor 2026-02-20). The two exempt acts: renewal of a lost,
mislaid or damaged cartão de cidadão (n.º 1), and issue of a cartão de cidadão when a lifelong BI was lost (n.º 2). -/
inductive CardAct
  | renewCC
  | issueReplacingLifelongBI
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 62/2026 [corpo] art. 2 n.º 3 (vigor 2026-02-20). The cause may be attested by a front-office
worker of the espaços cidadão, a municipal or parish declaration, or the holder's sworn declaration. -/
def causeAttested (frontOffice municipalOrParish sworn : Bool) : Bool := frontOffice || municipalOrParish || sworn

/-- Source: Portaria 62/2026 [corpo] art. 2 n.º 1 e 2 (vigor 2026-02-20). Fee exemption: an n.º 1/2 act requested
no later than 30 days after the calamity declaration ends, caused by the adverse events in a covered municipality,
with no change to the holder's data. -/
def feeExempt (act : CardAct) (requested calamityEnd : Date)
    (causedByEvents inCoveredMunicipality dataChanged : Bool) : Bool :=
  act != .other && decide (cardEffectsFrom ≤ requested) &&
    decide (requested ≤ calamityEnd.addDays 30) && causedByEvents && inCoveredMunicipality && !dataChanged

/-- Any change of the holder's data removes the exemption, whatever else holds. -/
theorem data_change_removes_exemption (a : CardAct) (r e : Date) (c m : Bool) :
    feeExempt a r e c m true = false := by
  simp [feeExempt]

/-! ## Regulamento 239/2026 [anexo] art. 3 — PAS2E support -/

/-- Source: Regulamento 239/2026 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Forms of support. -/
inductive SupportForm
  | tuitionInstalments | housingRent | meals | publicTransport | urgentHealth | otherEmergency
  deriving DecidableEq, Repr

/-- Source: Regulamento 239/2026 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Support is non-repayable. -/
def repayable (_ : SupportForm) : Bool := false

/-- Source: Regulamento 239/2026 [anexo] art. 3 n.º 3 (vigor 1900-01-01). Maximum financial support: 3 × IAS of the
year, unless a justified situation is assessed and approved by the Comissão de Gestão (then no fixed ceiling). -/
def supportAdmissible (ias amount : Cents) (justifiedExceptionApproved : Bool) : Bool :=
  justifiedExceptionApproved || decide (amount ≤ 3 * ias)

theorem support_cap_monotone_in_ias (i₁ i₂ a : Cents) (h : i₁ ≤ i₂) :
    supportAdmissible i₁ a false = true → supportAdmissible i₂ a false = true := by
  unfold supportAdmissible
  simp only [Bool.false_or, decide_eq_true_eq]
  unfold Cents at *
  intro h2; omega

/-! ## Regulamento da CMVM 4/2015 — auditors -/

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 6 (vigor 2017-05-01). Registered auditors ask for the entry of
changes to the register within five days of the facts. -/
def amendmentDeadline (fact : Date) : Date := fact.addDays 5

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). What the OROC communicates. -/
inductive OrocComm
  /-- initial registration, CMVM e-mail request (a) i)) -/
  | initialAfterCmvmRequest
  /-- initial registration, application made before the OROC inscription (a) ii)) -/
  | initialAfterOrocInscription
  /-- amendment to the register (b)) -/
  | amendment
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Deadline counted from the trigger
of each case (the CMVM request, the OROC inscription, the OROC amendment): 5, 5 and 3 days. -/
def orocDeadline (c : OrocComm) (trigger : Date) : Date :=
  match c with
  | .initialAfterCmvmRequest | .initialAfterOrocInscription => trigger.addDays 5
  | .amendment => trigger.addDays 3

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 7 n.º 4 e 5 (vigor 1900-01-01). Annex fields to fill: all of them
for an initial registration, only the changed ones for an amendment; one file per registration or amendment. -/
def fieldsToFill (c : OrocComm) (allFields changedFields : Nat) : Nat :=
  if c == .amendment then changedFields else allFields

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Exactly one file per act. -/
def filesPerAct : Nat := 1

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 7 n.º 7 (vigor 1900-01-01). A suspension or cancellation based
on a disciplinary offence must be sent with the inscription and disciplinary files. -/
def mustAttachDisciplinaryFile (suspensionOrCancellation disciplinaryGround : Bool) : Bool :=
  suspensionOrCancellation && disciplinaryGround

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 8 n.º 1 (vigor 2017-05-01). Yearly list of audited EIP and
related data: by 30 April of each year. -/
def eipListDeadline (year : Nat) : Date := ⟨year, 4, 30⟩

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 8 n.º 3 (vigor 2017-05-01). Notice of non-disclosure of audited
EIP: immediately after the decision (judgment input) and always before the end of the publication period. -/
def nonDisclosureNoticeTimely (immediate : Bool) (decision sent publicationDeadline : Date) : Bool :=
  immediate && decide (decision ≤ sent) && decide (sent < publicationDeadline)

/-- Last day of quarter `q` (1-4) of year `y`. -/
def quarterEnd (y q : Nat) : Date :=
  match q with
  | 1 => ⟨y, 3, 31⟩
  | 2 => ⟨y, 6, 30⟩
  | 3 => ⟨y, 9, 30⟩
  | _ => ⟨y, 12, 31⟩

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 9 n.º 1 (vigor 2017-05-01). Report communication: by the 5th
working day after the quarter concerned. -/
def quarterlyReportDeadline (wd : Date → Bool) (y q : Nat) : Date := addWorkingDays wd (quarterEnd y q) 5

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 9 n.º 2 (vigor 2017-05-01). Due by every auditor with active
registration during the quarter, unless linked to an SROC in exclusivity for the whole period. -/
def quarterlyReportDue (activeInQuarter exclusiveSrocWholeQuarter : Bool) : Bool :=
  activeInQuarter && !exclusiveSrocWholeQuarter

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 9 n.º 3 (vigor 2017-05-01). With no reports issued the data
file is still sent, blank (no characters at all). -/
def fileMustBeBlank (reportsIssued : Nat) : Bool := reportsIssued == 0

/-- Exclusivity for part of the quarter only does not exempt. -/
theorem partial_exclusivity_still_due : quarterlyReportDue true false = true := rfl

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 18 (vigor 2017-05-01). OROC communications to the CMVM. -/
inductive Art18Comm
  /-- a) complaint against an EIP auditor -/
  | complaint
  /-- b) start of suspension/cancellation on the OROC's own initiative -/
  | suspensionStart
  /-- c) facts relevant to idoneidade -/
  | idoneidade
  deriving DecidableEq, Repr

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 18 (vigor 2017-05-01). Deadline from receipt/knowledge:
a) three days, b) immediately (same day), c) 3 working days. -/
def art18Deadline (wd : Date → Bool) (c : Art18Comm) (known : Date) : Date :=
  match c with
  | .complaint => known.addDays 3
  | .suspensionStart => known
  | .idoneidade => addWorkingDays wd known 3

/-- A complaint received on a Friday must be reported by Monday; an idoneidade fact known that Friday by Wednesday. -/
theorem art18_a_vs_c_differ :
    art18Deadline weekdaysOnly .complaint ⟨2026, 1, 2⟩ = ⟨2026, 1, 5⟩ ∧
    art18Deadline weekdaysOnly .idoneidade ⟨2026, 1, 2⟩ = ⟨2026, 1, 7⟩ := by decide +kernel

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 20 n.º 1 (vigor 2017-05-01). Supervised entities request extranet
access by 30 June 2016 (spent date). -/
def extranetDeadline : Date := ⟨2016, 6, 30⟩

/-- Source: Regulamento da CMVM 4/2015 [decreto] art. 20 n.º 2 (vigor 2017-05-01). An EIP (or its managing entity)
requests extranet access and EIP code within two months of becoming an EIP. -/
def eipExtranetDeadline (becameEip : Date) : Date := addMonths becameEip 2

/-! ## Regulamento da CMVM 1/2017 [decreto] art. 2 — property valuers -/

/-- Source: Regulamento da CMVM 1/2017 [decreto] art. 2 n.º 1 (vigor 2021-07-01). The report on calendar year
`activityYear` is due by 31 March of the following year. -/
def valuerReportDeadline (activityYear : Nat) : Date := ⟨activityYear + 1, 3, 31⟩

/-- Source: Regulamento da CMVM 1/2017 [decreto] art. 2 n.º 2 (vigor 2021-07-01). The annex is sent within the same
deadline even when there is no information for the period. -/
def valuerReportDue (_hasInformation : Bool) : Bool := true

/-! ## Azores assembly resolutions — committee report deadlines -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma dos Açores 27/2021/A [corpo] art. 4
(vigor 1900-01-01). The Comissão para a Reforma do Regimento reports within six months of its constitution. -/
def reportDeadline27_2021 (constituted : Date) : Date := addMonths constituted 6

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma dos Açores 13/2021/A [corpo] art. 5
(vigor 1900-01-01). The committee reports within one year of its constitution. -/
def reportDeadline13_2021 (constituted : Date) : Date := addMonths constituted 12

/-- Source: Resolução da Assembleia Legislativa Regional 2/2002/A [corpo] art. 5 (vigor 1900-01-01). The committee
reports within 10 months of its constitution. -/
def reportDeadline2_2002 (constituted : Date) : Date := addMonths constituted 10

/-- Source: Resolução da Assembleia Legislativa Regional 1/2005/A [corpo] art. 5 (vigor 1900-01-01). The committee
reports within one year of its constitution. -/
def reportDeadline1_2005 (constituted : Date) : Date := addMonths constituted 12

/-- Source: Resolução da Assembleia Legislativa Regional 2/2005/A [corpo] art. 5 (vigor 1900-01-01). The committee
reports within three months of its constitution. -/
def reportDeadline2_2005 (constituted : Date) : Date := addMonths constituted 3

/-! ## RCM 35/2017 — Porto Santo/Funchal air route -/

/-- Source: RCM 35/2017 [corpo] art. 1 (vigor 1900-01-01). Maximum authorised expense: 5 577 900,00 € (VAT exempt). -/
def maxExpense : Cents := 557790000

/-- Source: RCM 35/2017 [corpo] art. 1 (vigor 1900-01-01). The concession expense is authorised only if no EU carrier
intends to run the route sustainably without compensation, and up to the maximum. -/
def expenseAuthorised (euCarrierWithoutCompensation : Bool) (amount : Cents) : Bool :=
  !euCarrierWithoutCompensation && decide (amount ≤ maxExpense)

/-- Source: RCM 35/2017 [corpo] art. 1 (vigor 1900-01-01). Concession period: three years. -/
def concessionYears : Nat := 3

/-- Source: RCM 35/2017 [corpo] art. 3 (vigor 1900-01-01). Annual ceiling per economic year (0 for unlisted years). -/
def annualCap (year : Nat) : Cents :=
  match year with
  | 2019 => 100000000
  | 2020 => 110124900
  | 2021 => 173470000
  | 2022 => 151320000
  | 2024 => 22875100
  | _ => 0

/-- Source: RCM 35/2017 [corpo] art. 4 (vigor 1900-01-01). The yearly ceiling may be increased by the remaining
balance of the preceding year. -/
def capWithCarry (year : Nat) (prevBalance : Cents) : Cents := annualCap year + prevBalance

/-- Remaining balance after spending `spent` against the effective ceiling. -/
def remaining (year : Nat) (prevBalance spent : Cents) : Cents := capWithCarry year prevBalance - spent

/-- Source: RCM 35/2017 [corpo] art. 3 e 4 (vigor 1900-01-01). Spending in `year` is within the ceiling. -/
def spendingWithinCap (year : Nat) (prevBalance spent : Cents) : Bool :=
  decide (spent ≤ capWithCarry year prevBalance)

/-- The annual ceilings add up exactly to the art. 1 total. -/
theorem annualCap_2023 : annualCap 2023 = 0 := rfl

theorem annual_caps_sum_to_total :
    annualCap 2019 + annualCap 2020 + annualCap 2021 + annualCap 2022 + annualCap 2023 + annualCap 2024
      = maxExpense := by decide +kernel

/-- No ceiling is set for 2023: without carry-over nothing can be spent that year. -/
theorem no_cap_2023 (s : Cents) (h : 0 < s) : spendingWithinCap 2023 0 s = false := by
  unfold spendingWithinCap capWithCarry
  rw [annualCap_2023]
  unfold Cents at *
  simp only [decide_eq_false_iff_not]; omega

/-- Whatever is left of 2022 can still be spent in 2024 only if it is not spent in 2023: the 2023 balance passes
through unchanged when nothing is spent. -/
theorem balance_passes_2023 (b : Cents) : remaining 2023 b 0 = b := by
  unfold remaining capWithCarry
  rw [annualCap_2023]
  unfold Cents at *; omega

end Law.Acts.Varios.P2077
