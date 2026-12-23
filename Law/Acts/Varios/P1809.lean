import Law.Common
import Law.Prazos.Counting
import Law.Idades.Ages

/-!
# Varios batch 1809 — DL 81/2005 (fish first sale), DL 139/2019 (foster care), DL 55/2020
# (decentralisation of social action), DL 29-B/2021 (PRR governance)

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 81/2005 [corpo] art. 8`: exemption from compulsory auction (art. 1 n.º 1) for PO members that
  capture and process, or sell under supply contracts, within PO rules (`exemptFromAuction`); n.º 2
  landing outside the lota port on request, and the 5-day written report (`altLandingAllowed`,
  `altLandingReportOk`); n.º 4 lota pre-emption at the contracted value (`preemptionPrice`).
* `DL 81/2005 [corpo] art. 13`: first-sale fee = percentage of the value traded, payable by producers
  and buyers (`firstSaleFee`, `firstSaleFeePayer`); n.º 7 publication at least one month before entry
  into force (`feePublicationOk`).
* `DL 139/2019 [corpo] art. 10` n.º 1: 30-day deadline for the promotion-and-protection project.
* `art. 14`: eligibility of the foster-care responsible person (`candidateEligible`) and n.º 2
  extension of e)–g) to cohabitants; n.º 3 extra assessment for adoption candidates.
* `art. 22` n.º 3: follow-up of at least six months after the measure ends.
* `art. 28` n.º 2: deadline to claim social-security benefits = max(60 working days, regime deadline);
  n.º 1 l) annual renewal of health and criminal-record documents.
* `art. 30`: monthly allowance 1,2 × IAS per child, plus 15 % for a) children up to 6 or b) disability /
  chronic illness (`allowance`).
* `art. 38`: 60-day regulation deadline from publication (2019-09-16).
* `DL 55/2020 [corpo] art. 14`: n.º 6 tripartite agreement for transfer of workers, n.º 7 at least one
  senior technician (or its cost) per municipality, n.º 13 90-day hand-over of files, n.º 17 ADSE/SNS
  regime for transferred, replacement and new staff.
* `art. 16`: the 30/30/90-day deadlines and the 2021-05-30 date, with tacit agreement (n.º 2).
* `art. 17`: 15-day report of approved EU-funded applications.
* `art. 18`: 180-day deadline to adapt organic laws.
* `art. 24`: entry into force (day after publication 2020-08-12), 2021 opt-out, deemed transfer by
  2022-03-31 with extension to 2023-04-03 if communicated by end of February 2023; DGAL→ISS 5 days.
* `DL 29-B/2021 [corpo] art. 5`: CNA meets at least twice a year; 30 consecutive days to give its
  opinion on PRR reports; extinction with the opinion on the final report.
* `art. 6` n.os 3–5: pay of Recuperar Portugal staff capped at TRU level 70; mobility at most one
  position above.
* `art. 8`: who on the CNA / CAC is paid (president: 1st-grade director; art. 5 n.º 2 b) and art. 7 n.º 2
  b) members: attendance fees; others nothing).
* `art. 9` n.º 6: access and retention obligation during closure and at least until 2031-12-31;
  n.º 5 beneficiary definitions.
* `art. 10-A`: recovery (compensation preferred), 30 working days to repay before default interest and
  debt certificate, which entity collects, 180 working days for intermediaries to return amounts
  under coercive collection.

## Triaged
* `DL 139/2019 [corpo] art. 34` (composition and powers of the monitoring commission): organisational.

## Modelling choices
* Deadlines given only as "N dias" with no counting rule in the article are modelled as a count of
  elapsed days `≤ N` supplied by the caller (the counting rule — calendar or working days — is not
  in these articles). "Dias corridos" / "consecutivos" use `Date.addDays`; "dias úteis" are counts.
* Dates: publication dates from the DB headers (DL 139/2019: 2019-09-16; DL 55/2020: 2020-08-12).
  The day of the triggering event is excluded (deadline = trigger + N days); this is a modelling choice.
* Months: corresponding day of the target month, clamped to its last day (`addMonths`), a local
  modelling choice.
  Notices are counted back from the act (`mesesAntes`, in `feePublicationOk`): the last day is the
  corresponding one, or the end of that month.
* Money in cents; IAS is a parameter. The art. 30 allowance is in units of 10⁻⁵ cent (exact).
* "Até 6 anos de idade" (art. 30 n.º 3 a)) is read as completed years ≤ 6 (`upTo6Incl`); the strict
  reading (< 6) is `upTo6Strict`; they differ exactly at 6 completed years (`upTo6_readings_differ`).
* Art. 30 n.º 3: one 15 % majoration per child when a) *or* b) holds ("uma majoração de 15 %, por cada
  criança ... quando"); the reading that a) and b) cumulate is `allowanceCumulative`
  (`allowance_readings_differ`).
* Art. 14 a) "idade superior a 25 anos" takes a reading `older` of the age comparison from
  `Law.Idades.Ages` (R1/R2/R3).

## Theorems
* `exempt_requires_po_rules`; `altLanding_only_exempt`; `preemption_protects_producer`.
* `firstSaleFee_mono`.
* `allowance_bounds`: 1,2 IAS ≤ allowance ≤ 1,38 IAS; `allowance_readings_differ`;
  `upTo6_readings_differ`.
* `benefitClaimDeadline_ge_60`; `candidate_age_R1_vs_R3`: under R1 a 25-year-old qualifies, under R3
  only from 26.
* Dates: `regulationDeadline_value`, `dl55_entry_value`, `art16_n1_value`, `art16_n3_value`,
  `art18_deadline_value`; `art16_n4_before_2022`.
* `extension_window_after_transfer_date` (note below); `cna_paid_iff`; `recovery_interest_after_30`.

## Notes (not findings)
* DL 81/2005 art. 8 n.º 1 keeps transmission "obrigatoriamente na lota correspondente ao porto de
  descarga", while n.º 2 allows landing elsewhere; art. 1 n.º 2 (read) makes this exception explicit
  ("sem prejuízo do disposto no n.º 2 do artigo 8.º"), so no conflict.
* DL 55/2020 art. 14 cross-references look shifted by one number: n.º 12 "trabalhadores referidos no
  n.º 5" and n.º 15 "prevista no n.º 5" (workers' transition is n.º 6), n.º 13 "publicitação referida no
  n.º 9" (the publication is in n.º 10). The intended referents are evident; modelled with n.º 6 / n.º 10.
* DL 55/2020 art. 24 n.º 3 "comunicação a que se refere o artigo anterior" means n.º 2 (art. 23 has no
  communication).
* DL 55/2020 art. 24 n.os 4–6: the extension communication may be made until end of February 2023, after
  the n.º 4 date 2022-03-31 by which competences "consideram-se transferidas"
  (`extension_window_after_transfer_date`). The amendment history was not read; noted only.
* DL 55/2020 art. 16 and art. 24 n.os 2–3 are spent transitional rules (2020–2023); formalized anyway.
* DL 29-B/2021 art. 10-A n.º 14 (privileges ranking after CC arts. 736, 748, 705) is not encoded: the CC
  articles were not read.

## Findings
None.

## Left out
Numbers that no definition cites: competences, contents of documents and procedure, except where
another reason is given.
* DL 81/2005: 8 n.º 3; 13 n.ºs 1, 2 and 4 to 6.
* DL 139/2019: 10 n.ºs 2 and 3; 22 n.ºs 1 and 2; 28 n.º 3; 30 n.º 1.
* DL 55/2020: 14 n.ºs 1 to 5, 8 to 12 and 14 to 16; 16 n.º 5; 17 n.º 1. Of these, 14 n.º 4 updates
  the transfers each year «nos termos equivalentes à variação prevista para as remunerações» of the
  public workers: the transfers themselves are not computed here. 14 n.º 10 only fixes when the
  transition of the workers takes effect, the publication of a list; the 90 days counted from it are
  in n.º 13 (`filesHandedOverOnTime`).
* DL 29-B/2021: 5 n.ºs 1, 2, 4, 6 and 7; 6 n.ºs 1, 2 and 6 to 11; 9 n.ºs 1 to 4 and 7; 10-A n.ºs 3,
  4, 9 to 11, 13 and 14. Of these, 6 n.º 10 («não é devida qualquer remuneração») is a rule with no
  condition to compute, and 10-A n.º 13 (subsidiary liability of the managers in the tax
  enforcement) refers to the lei geral tributária.
-/

namespace Law.Acts.Varios.P1809

open Law
open Law.Prazos (mesesAntes)

/-- Local helper: add `k` months, keeping the day and clamping to the last day of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DL 81/2005 art. 8 — supply contracts -/

structure CatchCase where
  /-- Captured by a member of a producers' organisation. -/
  poMember : Bool
  /-- a) the producer captures and processes fish. -/
  capturesAndProcesses : Bool
  /-- b) caught under a supply contract with the PO, traders or industry. -/
  supplyContract : Bool
  /-- The activity / contract fits the PO marketing and production rules (EU law). -/
  withinPORules : Bool

/-- Source: DL 81/2005 [corpo] art. 8 n.º 1 a) b) (vigor 1900-01-01). Exemption from the compulsory
first sale by auction in lota (art. 1 n.º 1); delivery still goes through the lota. -/
def exemptFromAuction (c : CatchCase) : Bool :=
  c.poMember && c.withinPORules && (c.capturesAndProcesses || c.supplyContract)

theorem exempt_requires_po_rules (c : CatchCase) :
    exemptFromAuction c = true → c.poMember = true ∧ c.withinPORules = true := by
  cases c; simp [exemptFromAuction]; intro h1 h2 _; exact ⟨h1, h2⟩

/-- Source: DL 81/2005 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Landing in port facilities other than
the lota's, on request of a n.º 1 producer, if functional and more appropriate for the processing
industry (`functional`, `moreAppropriate` are judgments). -/
def altLandingAllowed (c : CatchCase) (requested functional moreAppropriate : Bool) : Bool :=
  exemptFromAuction c && requested && functional && moreAppropriate

theorem altLanding_only_exempt (c : CatchCase) (r f m : Bool) :
    altLandingAllowed c r f m = true → exemptFromAuction c = true := by
  simp [altLandingAllowed]; intro h _ _ _; exact h

/-- Source: DL 81/2005 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Quantity and value per species reported
in writing within five days to the operator of the lota nearest the factory. -/
def altLandingReportOk (inWriting : Bool) (daysElapsed : Nat) (toNearestLota : Bool) : Bool :=
  inWriting && toNearestLota && decide (daysElapsed ≤ 5)

/-- Source: DL 81/2005 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The lota operator may pre-empt fish under
a supply contract, guaranteeing the producer the contracted value. -/
def preemptionPrice (contractedValue : Cents) : Cents := contractedValue

theorem preemption_protects_producer (v : Cents) : preemptionPrice v = v := rfl

/-! ## DL 81/2005 art. 13 — fees -/

/-- Source: DL 81/2005 [corpo] art. 13 n.º 3 (vigor 1900-01-01). First-sale fee: a percentage `r`
(milli-percent, fixed by portaria under n.º 4) of the value of fish traded in lota; result in 10⁻⁵ cent. -/
def firstSaleFee (value : Cents) (r : Rate) : Int := scaled value r

inductive Party | producer | buyer | other deriving DecidableEq, Repr

/-- Source: DL 81/2005 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Taxable persons: producers and buyers. -/
def firstSaleFeePayer : Party → Bool
  | .producer => true
  | .buyer => true
  | .other => false

/-- Source: DL 81/2005 [corpo] art. 13 n.º 7 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. Fees are published (incl. Internet) until one month before their
entry into force. -/
def feePublicationOk (published entry : Date) : Bool := decide (published ≤ mesesAntes entry 1)

/-- Published on 31 January for entry on 28 February: the last day was 28 January. -/
example : feePublicationOk ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

theorem firstSaleFee_mono (v w : Cents) (r : Rate) (hr : 0 ≤ r) (h : v ≤ w) :
    firstSaleFee v r ≤ firstSaleFee w r := by
  unfold firstSaleFee scaled; exact Int.mul_le_mul_of_nonneg_right h hr

/-! ## DL 139/2019 — foster care -/

/-- Source: DL 139/2019 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The promotion-and-protection project is
drawn up within at most 30 days of the application of the measure by the CPCJ or the court. -/
def projectOnTime (daysSinceApplication : Nat) : Bool := decide (daysSinceApplication ≤ 30)

structure Person where
  age : Law.Idades.Ages.Age
  healthCertified : Bool        -- c) medical declaration
  housingAdequate : Bool        -- d) per despacho
  suitableLei113 : Bool         -- e) idoneidade, art. 2 Lei 113/2009
  noViolentSexualCrimeRecord : Bool  -- f) not indicted/accused/convicted, even without res judicata
  parentalRightsIntact : Bool   -- g) not inhibited / limited under CC art. 1918

/-- e) to g), which also apply to cohabitants (n.º 2). -/
def personalConditions (p : Person) : Bool :=
  p.suitableLei113 && p.noViolentSexualCrimeRecord && p.parentalRightsIntact

/-- Source: DL 139/2019 [corpo] art. 14 n.º 1 n.º 2 (vigor 1900-01-01). Eligibility of the responsible
person (in addition to art. 12): a) age over 25 (under a reading `older`), c)–g); every cohabitant must
meet e)–g). `art12ok` is the art. 12 family-form requirement, an input. -/
def candidateEligible (older : Nat → Law.Idades.Ages.Age → Prop)
    [∀ a, Decidable (older 25 a)] (art12ok : Bool) (p : Person) (cohabitants : List Person) : Bool :=
  art12ok && decide (older 25 p.age) && p.healthCertified && p.housingAdequate &&
    personalConditions p && cohabitants.all personalConditions

/-- Source: DL 139/2019 [corpo] art. 14 n.º 3 (vigor 1900-01-01). A candidate who is also an adoption
candidate needs a special technical assessment. -/
def specialAssessmentRequired (adoptionCandidate : Bool) : Bool := adoptionCandidate

instance (a : Law.Idades.Ages.Age) : Decidable (Law.Idades.Ages.completed 25 a) :=
  inferInstanceAs (Decidable (25 ≤ a.y))
instance (a : Law.Idades.Ages.Age) : Decidable (Law.Idades.Ages.olderR3 25 a) :=
  inferInstanceAs (Decidable (25 < a.y))

/-- Under R1 a person with 25 completed years meets a); under R3 only from 26 completed years. -/
theorem candidate_age_R1_vs_R3 (a : Law.Idades.Ages.Age) :
    (Law.Idades.Ages.completed 25 a ∧ ¬ Law.Idades.Ages.olderR3 25 a) ↔ a.y = 25 := by
  unfold Law.Idades.Ages.completed Law.Idades.Ages.olderR3; omega

/-- Source: DL 139/2019 [corpo] art. 22 n.º 3 (vigor 1900-01-01). After the measure ends the technical
team keeps informed of the child's life path for at least six months. -/
def followUpOk (cessation followUpEnd : Date) : Bool := decide (addMonths cessation 6 ≤ followUpEnd)

/-- Source: DL 139/2019 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Deadline (working days from
notification of the right) to apply for the child's social-security benefits: 60 working days, or the
benefit regime's own deadline if longer. -/
def benefitClaimDeadline (regimeDeadline : Option Nat) : Nat :=
  match regimeDeadline with
  | some d => max 60 d
  | none => 60

theorem benefitClaimDeadline_ge_60 (r : Option Nat) : 60 ≤ benefitClaimDeadline r := by
  cases r <;> simp [benefitClaimDeadline] <;> omega

/-- Source: DL 139/2019 [corpo] art. 28 n.º 1 l) (vigor 1900-01-01). Health and criminal-record documents
of every household member and cohabitant are renewed annually. -/
def renewalOnTime (lastRenewal nextRenewal : Date) : Bool :=
  decide (nextRenewal ≤ addMonths lastRenewal 12)

/-- Source: DL 139/2019 [corpo] art. 30 n.º 2 n.º 3 (vigor 1900-01-01). Monthly allowance per child, in
10⁻⁵ cent: 1,2 × IAS, plus a 15 % majoration when a) the child is up to 6 or b) has a certified
disability / chronic illness. -/
def allowance (ias : Cents) (upTo6 disabilityOrChronic : Bool) : Int :=
  let base := scaled ias 120000
  if upTo6 || disabilityOrChronic then base + base * 15 / 100 else base

/-- Alternative reading: a) and b) each give 15 %. -/
def allowanceCumulative (ias : Cents) (upTo6 disabilityOrChronic : Bool) : Int :=
  let base := scaled ias 120000
  base + (if upTo6 then base * 15 / 100 else 0) + (if disabilityOrChronic then base * 15 / 100 else 0)

/-- Source: DL 139/2019 [corpo] art. 30 n.º 3 a) (vigor 1900-01-01). "Crianças até 6 anos de idade",
inclusive reading (completed years ≤ 6). -/
def upTo6Incl (completedYears : Nat) : Bool := decide (completedYears ≤ 6)
def upTo6Strict (completedYears : Nat) : Bool := decide (completedYears < 6)

theorem upTo6_readings_differ (y : Nat) : upTo6Incl y ≠ upTo6Strict y ↔ y = 6 := by
  unfold upTo6Incl upTo6Strict
  by_cases h1 : y ≤ 6 <;> by_cases h2 : y < 6 <;> simp [h1, h2] <;> omega

theorem allowance_bounds (ias : Cents) (h : 0 ≤ ias) (a b : Bool) :
    ias * 120000 ≤ allowance ias a b ∧ allowance ias a b ≤ ias * 138000 := by
  simp only [Cents] at *; unfold allowance scaled
  cases a <;> cases b <;> simp <;> omega

/-- The two readings differ exactly when both a) and b) hold (and IAS > 0). -/
theorem allowance_readings_differ (ias : Cents) (h : 0 < ias) (a b : Bool) :
    allowance ias a b ≠ allowanceCumulative ias a b ↔ (a = true ∧ b = true) := by
  simp only [Cents] at *; unfold allowance allowanceCumulative scaled
  cases a <;> cases b <;> simp <;> omega

/-- Source: DL 139/2019 [corpo] art. 38 (vigor 1900-01-01). The implementing portaria is due within 60
days of publication (2019-09-16). -/
def regulationDeadline : Date := Date.addDays ⟨2019, 9, 16⟩ 60

theorem regulationDeadline_value : regulationDeadline = ⟨2019, 11, 15⟩ := by decide +kernel

/-! ## DL 55/2020 — decentralisation of social action -/

/-- Source: DL 55/2020 [corpo] art. 24 n.º 1 (vigor 2022-12-30). Entry into force the day after
publication (2020-08-12). -/
def dl55Entry : Date := Date.addDays ⟨2020, 8, 12⟩ 1

theorem dl55_entry_value : dl55Entry = ⟨2020, 8, 13⟩ := by decide +kernel

/-- Source: DL 55/2020 [corpo] art. 14 n.º 6 (vigor 2022-12-30). A public-employment worker of ISS
transfers to the municipality only by agreement of the worker, ISS and the municipal council. -/
def workerTransfers (workerAgrees issAgrees councilAgrees : Bool) : Bool :=
  workerAgrees && issAgrees && councilAgrees

/-- Source: DL 55/2020 [corpo] art. 14 n.º 7 (vigor 2022-12-30). Each municipality receives at least one
senior technician, or the allocation for the corresponding pay and annual charges. -/
def minTransferOk (seniorTechniciansTransferred : Nat) (equivalentAllocation : Bool) : Bool :=
  decide (1 ≤ seniorTechniciansTransferred) || equivalentAllocation

/-- Source: DL 55/2020 [corpo] art. 14 n.º 13 (vigor 2022-12-30). Individual files handed over within 90
days after the publication of the list (n.º 10; the text says "n.º 9"). -/
def filesHandedOverOnTime (daysAfterListPublication : Nat) : Bool :=
  decide (daysAfterListPublication ≤ 90)

inductive StaffKind
  | transferred        -- a) transferred from central administration
  | replacement        -- b) replaces an a) worker who ceased (LTFP art. 289 causes)
  | newWithinRatios    -- c) new recruitment within the defined ratios
  | other
  deriving DecidableEq, Repr

/-- Source: DL 55/2020 [corpo] art. 14 n.º 17 (vigor 2022-12-30). The ADSE and SNS regime of central
administration workers applies to a)–c). -/
def adseRegimeApplies : StaffKind → Bool
  | .other => false
  | _ => true

/-- Source: DL 55/2020 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Draft map sent to each council within 30
calendar days of entry into force. -/
def art16n1Deadline : Date := Date.addDays dl55Entry 30

theorem art16_n1_value : art16n1Deadline = ⟨2020, 9, 12⟩ := by decide +kernel

/-- Source: DL 55/2020 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The council has 30 calendar days from
receipt to comment; silence within that period is presumed agreement. `none` = no comment. -/
def councilAgrees (received : Date) (comment : Option (Date × Bool)) (today : Date) : Option Bool :=
  match comment with
  | some (d, agrees) => if d ≤ Date.addDays received 30 then some agrees
      else if Date.addDays received 30 < today then some true else none
  | none => if Date.addDays received 30 < today then some true else none

/-- Source: DL 55/2020 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Map of 2021 FFD amounts published within
90 calendar days of entry into force. -/
def art16n3Deadline : Date := Date.addDays dl55Entry 90

theorem art16_n3_value : art16n3Deadline = ⟨2020, 11, 11⟩ := by decide +kernel

/-- Source: DL 55/2020 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Map of 2022 amounts published by
2021-05-30. -/
def art16n4Deadline : Date := ⟨2021, 5, 30⟩

theorem art16_n4_before_2022 : art16n4Deadline < ⟨2022, 1, 1⟩ := by decide

/-- Source: DL 55/2020 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Approved EU-funded applications are
reported to social security within 15 days of approval. -/
def fundingReportOnTime (daysAfterApproval : Nat) : Bool := decide (daysAfterApproval ≤ 15)

/-- Source: DL 55/2020 [corpo] art. 18 (vigor 1900-01-01). Organic laws adapted within at most 180 days
of entry into force. -/
def art18Deadline : Date := Date.addDays dl55Entry 180

theorem art18_deadline_value : art18Deadline = ⟨2021, 2, 9⟩ := by decide +kernel

/-- Source: DL 55/2020 [corpo] art. 24 n.º 2 (vigor 2022-12-30). Opt-out for 2021: prior deliberation of
the deliberative body and communication to DGAL within 60 days after the publication of the art. 16
n.º 3 despacho and of the art. 10/11 portarias (the later of them). -/
def optOut2021Valid (deliberated : Bool) (lastPublication communicated : Date) : Bool :=
  deliberated && decide (communicated ≤ Date.addDays lastPublication 60)

/-- Source: DL 55/2020 [corpo] art. 24 n.º 3 (vigor 2022-12-30). DGAL informs social security within 30
calendar days of the end of the communication period. -/
def dgalInfoDeadline (communicationPeriodEnd : Date) : Date := Date.addDays communicationPeriodEnd 30

/-- Source: DL 55/2020 [corpo] art. 24 n.º 4 n.º 5 n.º 6 (vigor 2022-12-30). Date by which competences
are deemed transferred: 2022-03-31, or 2023-04-03 for a municipality that deliberated and
communicated to DGAL its intention to extend by the end of February 2023. -/
def transferDate (deliberated : Bool) (extensionCommunicated : Option Date) : Date :=
  match extensionCommunicated with
  | some d => if deliberated && decide (d ≤ ⟨2023, 2, 28⟩) then ⟨2023, 4, 3⟩ else ⟨2022, 3, 31⟩
  | none => ⟨2022, 3, 31⟩

/-- Source: DL 55/2020 [corpo] art. 24 n.º 6 (vigor 2022-12-30). DGAL informs ISS within 5 days of
receipt of the extension communication. -/
def dgalToIssOnTime (daysAfterReceipt : Nat) : Bool := decide (daysAfterReceipt ≤ 5)

/-- Note: an extension communicated on 2023-02-28 — eleven months after the n.º 4 date — is still
effective. -/
theorem extension_window_after_transfer_date :
    ⟨2022, 3, 31⟩ < (⟨2023, 2, 28⟩ : Date) ∧ transferDate true (some ⟨2023, 2, 28⟩) = ⟨2023, 4, 3⟩ := by
  decide

/-! ## DL 29-B/2021 — PRR governance -/

/-- Source: DL 29-B/2021 [corpo] art. 5 n.º 3 (vigor 2026-10-30). The CNA meets ordinarily at least twice
a year. -/
def cnaOrdinaryMeetingsOk (meetingsInYear : Nat) : Bool := decide (2 ≤ meetingsInYear)

/-- Source: DL 29-B/2021 [corpo] art. 5 n.º 5 d) (vigor 2026-10-30). Opinion on the half-yearly, annual
and final PRR reports within at most 30 consecutive days of receipt. -/
def cnaOpinionDeadline (received : Date) : Date := Date.addDays received 30

/-- Source: DL 29-B/2021 [corpo] art. 5 n.º 8 (vigor 2026-10-30). The CNA is extinguished on issuing its
opinion on the final PRR report. -/
def cnaExists (finalReportOpinionIssued : Bool) : Bool := !finalReportOpinionIssued

/-- Source: DL 29-B/2021 [corpo] art. 6 n.º 3 n.º 5 (vigor 2026-10-30). Pay of senior technicians (and,
with adaptations, technical and operational assistants) of «Recuperar Portugal» up to TRU level 70. -/
def rpPayLevelOk (truLevel : Nat) : Bool := decide (truLevel ≤ 70)

/-- Source: DL 29-B/2021 [corpo] art. 6 n.º 4 (vigor 2026-10-30). A worker recruited by mobility who
already holds a public employment relation may get at most the next pay position. -/
def mobilityPositionOk (currentPosition newPosition : Nat) : Bool :=
  decide (newPosition ≤ currentPosition + 1)

inductive Member
  | cnaPresident            -- art. 5 n.º 2 a)
  | cnaDesignatedByCI       -- art. 5 n.º 2 b)
  | cnaOther                -- art. 5 n.º 2 c)–l)
  | cacCoopted              -- art. 7 n.º 2 b)
  | cacOther
  deriving DecidableEq, Repr

inductive Pay | director1stGrade | attendanceFees | none deriving DecidableEq, Repr

/-- Source: DL 29-B/2021 [corpo] art. 8 (vigor 2023-07-25). CNA/CAC members are unpaid, except the CNA
president (paid as 1st-grade senior director, with an option for the origin salary) and the art. 5 n.º 2
b) and art. 7 n.º 2 b) members (attendance fees and allowances). -/
def memberPay : Member → Pay
  | .cnaPresident => .director1stGrade
  | .cnaDesignatedByCI => .attendanceFees
  | .cacCoopted => .attendanceFees
  | _ => .none

theorem cna_paid_iff (m : Member) :
    memberPay m ≠ .none ↔ m = .cnaPresident ∨ m = .cnaDesignatedByCI ∨ m = .cacCoopted := by
  cases m <;> simp [memberPay]

/-- Source: DL 29-B/2021 [corpo] art. 9 n.º 6 (vigor 2026-10-30). Beneficiaries must grant access to
premises, data and documents during the closure phase and at least until 2031-12-31. -/
def accessRequired (inClosurePhase : Bool) (d : Date) : Bool :=
  inClosurePhase || decide (d ≤ ⟨2031, 12, 31⟩)

inductive Beneficiary | direct | intermediate | final deriving DecidableEq, Repr

/-- Source: DL 29-B/2021 [corpo] art. 9 n.º 5 (vigor 2026-10-30). Classification: implements itself
(direct); public entity whose execution is by third parties it selects (intermediate); else final. -/
def classify (implementsItself publicEntityUsingThirdParties : Bool) : Beneficiary :=
  if publicEntityUsingThirdParties then .intermediate
  else if implementsItself then .direct else .final

inductive Collector | agencia | dgtf | recuperarPortugal | intermediary deriving DecidableEq, Repr

/-- Source: DL 29-B/2021 [corpo] art. 10-A n.º 5 n.º 6 (vigor 2023-07-25). Who carries out recovery by
restitution: for direct beneficiaries the Agência (DGTF for loans); for final beneficiaries Recuperar
Portugal, or the intermediary when it already collects for other EU funds or the contract assigns it. -/
def collector (b : Beneficiary) (isLoan intermediaryAssigned : Bool) : Collector :=
  match b with
  | .direct => if isLoan then .dgtf else .agencia
  | .final => if intermediaryAssigned then .intermediary else .recuperarPortugal
  | .intermediate => if isLoan then .dgtf else .agencia

inductive RecoveryMethod | compensation | restitution deriving DecidableEq, Repr

/-- Source: DL 29-B/2021 [corpo] art. 10-A n.º 1 n.º 2 (vigor 2023-07-25). Recovery is preferably by
compensation with other PRR amounts of the same beneficiary, otherwise by restitution order. -/
def recoveryMethod (compensationAvailable : Bool) : RecoveryMethod :=
  if compensationAvailable then .compensation else .restitution

inductive DebtState | due | dueWithInterestAndCertificate deriving DecidableEq, Repr

/-- Source: DL 29-B/2021 [corpo] art. 10-A n.º 7 n.º 8 (vigor 2023-07-25). Repayment within 30 working days
of notification; afterwards default interest (tax-debt rate) runs and a debt certificate is issued for
coercive collection by the AT (n.º 9). -/
def debtState (workingDaysSinceNotification : Nat) : DebtState :=
  if workingDaysSinceNotification ≤ 30 then .due else .dueWithInterestAndCertificate

theorem recovery_interest_after_30 (n : Nat) :
    debtState n = .dueWithInterestAndCertificate ↔ 30 < n := by
  unfold debtState; split <;> simp <;> omega

/-- Source: DL 29-B/2021 [corpo] art. 10-A n.º 12 (vigor 2023-07-25). Under coercive collection the
intermediary returns the amount to the Agência / DGTF within 180 working days of the certificate's
delivery to the AT. -/
def intermediaryReturnOnTime (workingDaysSinceCertificate : Nat) : Bool :=
  decide (workingDaysSinceCertificate ≤ 180)

end Law.Acts.Varios.P1809
