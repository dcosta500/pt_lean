import Law.Prazos.Auxiliares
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
* `art. 28` n.º 2: last day to claim social-security benefits = the later of the end of 60 working
  days and the last day of the benefit regime;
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
* Counting. None of the four acts has a general rule, but three of them choose their words.
  - DL 81/2005 art. 8 n.º 2 (a duty to report): consecutive days.
  - DL 139/2019 says «dias úteis» in art. 28 and only «dias» in arts. 10 and 38: the latter are
    consecutive. The other reading is in working days (CPA, art. 87 c)).
  - DL 55/2020 says «dias corridos» in arts. 16 and 24 n.º 3 and only «dias» in arts. 14 n.º 13, 17
    n.º 2 and 24 n.os 2 and 6: the latter are working days (CPA, art. 87 c)), since the act wrote
    «corridos» where it wanted them. In the other reading they are consecutive, and pass: 60 days
    from 1 April 2026 end on 1 June, and not on 30 June. The 180 days of art. 18 are a period to
    legislate, and stay consecutive.
  - DL 29-B/2021 says «dias consecutivos» in art. 5 and «dias úteis» in art. 10-A.
  - «Corridos» and «consecutivos» say that every day counts, and not that the end stays where it
    falls. A period in consecutive days, or a fixed day, for an act passes from a Sunday or holiday
    to the next working day (Código Civil, arts. 279 e) and 296): `fimDoPrazo`, `passaFim`.
  - It does not pass from a Saturday: art. 16 n.º 1 of DL 55/2020 ends on Saturday, 12 September
    2020. It is a communication between public entities. The other reading (CPA, art. 87 f)) takes
    it to Monday the 14th.
  - Regional and municipal holidays are not in the calendar.
* DL 139/2019 art. 28 n.º 1 l) «anualmente»: within twelve months of the last renewal. In the other
  reading, once in each calendar year.
* DL 29-B/2021 art. 10-A n.º 5 speaks only of direct and final beneficiaries. `collector` treats an
  intermediate one, when it is itself the debtor, as a direct one: this is a reading, and the
  other is that the text names no entity.
* Dates: publication dates from the DB headers (DL 139/2019: 2019-09-16; DL 55/2020: 2020-08-12).
* Notices are counted back from the act (`mesesAntes`, in `feePublicationOk`): the last day is the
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
* `benefitClaimDeadline_ge_60_uteis`; `candidate_age_R1_vs_R3`: under R1 a 25-year-old qualifies,
  under R3 only from 26.
* Findings: `files_handover_no_start_to_letter`, `dgal_information_no_start_to_letter`.
* Dates: `regulationDeadline_value`, `dl55_entry_value`, `art16_n1_value`, `art16_n3_value`,
  `art18_deadline_value`; `art16_n4_before_2022`.
* `extension_window_after_transfer_date` (note below); `cna_paid_iff`.

## Notes (not findings)
* DL 81/2005 art. 8 n.º 1 keeps transmission "obrigatoriamente na lota correspondente ao porto de
  descarga", while n.º 2 allows landing elsewhere; art. 1 n.º 2 (read) makes this exception explicit
  ("sem prejuízo do disposto no n.º 2 do artigo 8.º"), so no conflict.
* DL 55/2020 art. 14 n.º 12 "trabalhadores referidos no n.º 5" and n.º 15 "prevista no n.º 5" (the
  transition of the workers is in n.º 6): no result here depends on them.
* DL 55/2020 art. 24 n.os 4–6: the extension communication may be made until end of February 2023, after
  the n.º 4 date 2022-03-31 by which competences "consideram-se transferidas"
  (`extension_window_after_transfer_date`). The amendment history was not read; noted only.
* DL 55/2020 art. 16 and art. 24 n.os 2–3 are spent transitional rules (2020–2023); formalized anyway.
* DL 29-B/2021 art. 10-A n.º 14 (privileges ranking after CC arts. 736, 748, 705) is not encoded: the CC
  articles were not read.

## Findings
Two wrong references of DL 55/2020 that leave a period without a start. The DB has no republication
of the act; both articles are shown as amended by DL 87-B/2022.
* `files_handover_no_start_to_letter`: art. 14 n.º 13 counts 90 days «após a publicitação referida
  no n.º 9», and n.º 9 is about «As situações de mobilidade». The only publication is the list of
  n.º 10. Modelled with n.º 10.
* `dgal_information_no_start_to_letter`: art. 24 n.º 3 counts 30 days from «termo das datas de
  comunicação a que se refere o artigo anterior», and art. 23 has no communication. It is in n.º 2
  of art. 24 itself. Modelled with n.º 2.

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
open Law.Prazos (addMonths calendario dentroDeDiasUteis fimDiasUteis fimDoPrazo mesesAntes passaFim)

/-- A cross-reference read as written, or as the text around it shows it was meant. -/
inductive CrossReference | toLetter | asMeant deriving DecidableEq, Repr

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
in writing within five days of the landing to the operator of the lota nearest the factory. -/
def altLandingReportOk (inWriting : Bool) (landed reported : Date) (toNearestLota : Bool) : Bool :=
  inWriting && toNearestLota && decide (reported ≤ fimDoPrazo landed 5)

/-- The fifth day from Tuesday, 26 May 2026, is Sunday the 31st. -/
example : [1, 2].map (fun d => altLandingReportOk true ⟨2026, 5, 26⟩ ⟨2026, 6, d⟩ true) =
    [true, false] := by
  decide +kernel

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
def projectOnTime (applied drawnUp : Date) : Bool := decide (drawnUp ≤ fimDoPrazo applied 30)

example : [1, 2].map (fun d => projectOnTime ⟨2026, 5, 1⟩ ⟨2026, 6, d⟩) = [true, false] := by
  decide +kernel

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

/-- Source: DL 139/2019 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Last day to apply for the child's
social-security benefits: the end of 60 working days from the notification of the right, or the last
day of the benefit's own regime (`regimeLastDay`), if later. -/
def benefitClaimDeadline (notified : Date) (regimeLastDay : Option Date) : Date :=
  match regimeLastDay with
  | some own => if fimDiasUteis notified 60 < own then own else fimDiasUteis notified 60
  | none => fimDiasUteis notified 60

/-- Seventy consecutive days from 2 March 2026 end on 11 May, before the 60 working days. -/
example : benefitClaimDeadline ⟨2026, 3, 2⟩ (some ⟨2026, 5, 11⟩) = ⟨2026, 5, 27⟩ ∧
    benefitClaimDeadline ⟨2026, 3, 2⟩ (some ⟨2026, 6, 30⟩) = ⟨2026, 6, 30⟩ := by
  decide +kernel

/-- The regime of the benefit can only extend the 60 working days. -/
theorem benefitClaimDeadline_ge_60_uteis (notified : Date) (regimeLastDay : Option Date) :
    fimDiasUteis notified 60 ≤ benefitClaimDeadline notified regimeLastDay := by
  unfold benefitClaimDeadline
  cases regimeLastDay with
  | none => exact Nat.le_refl _
  | some own =>
    dsimp only
    split
    · next h => exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-- Source: DL 139/2019 [corpo] art. 28 n.º 1 l) (vigor 1900-01-01). Health and criminal-record documents
of every household member and cohabitant are renewed annually. -/
def renewalOnTime (lastRenewal nextRenewal : Date) : Bool :=
  decide (nextRenewal ≤ passaFim (addMonths lastRenewal 12))

/-- 31 May 2026 is a Sunday. -/
example : [1, 2].map (fun d => renewalOnTime ⟨2025, 5, 31⟩ ⟨2026, 6, d⟩) = [true, false] := by
  decide +kernel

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
def regulationDeadline : Date := fimDoPrazo ⟨2019, 9, 16⟩ 60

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

/-- The publication that starts the 90 days of n.º 13: that of n.º 10, as the cited n.º 9 has none.
Source: DL 55/2020 [corpo] art. 14 n.º 10 n.º 13 (vigor 2022-12-30). -/
def handoverStart (reading : CrossReference) (listPublished : Date) : Option Date :=
  match reading with
  | .toLetter => none
  | .asMeant => some listPublished

/-- Source: DL 55/2020 [corpo] art. 14 n.º 13 (vigor 2022-12-30). Last day to hand over the
individual files: 90 working days after the publication. -/
def handoverDeadline (reading : CrossReference) (listPublished : Date) : Option Date :=
  (handoverStart reading listPublished).map fun start => fimDiasUteis start 90

/-- **Finding.** To the letter, the 90 days to hand over the files have no start. -/
theorem files_handover_no_start_to_letter (listPublished : Date) :
    handoverDeadline .toLetter listPublished = none ∧
    handoverDeadline .asMeant listPublished = some (fimDiasUteis listPublished 90) := ⟨rfl, rfl⟩

/-- Source: DL 55/2020 [corpo] art. 14 n.º 13 (vigor 2022-12-30). Individual files handed over
within 90 working days after the publication of the list. -/
def filesHandedOverOnTime (listPublished handedOver : Date) : Bool :=
  dentroDeDiasUteis calendario.biz listPublished 90 handedOver

example : [10, 11].map (fun d => filesHandedOverOnTime ⟨2026, 3, 2⟩ ⟨2026, 7, d⟩) =
    [true, false] := by
  decide +kernel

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
def art16n1Deadline : Date := fimDoPrazo dl55Entry 30

theorem art16_n1_value : art16n1Deadline = ⟨2020, 9, 12⟩ := by decide +kernel

/-- Source: DL 55/2020 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The council has 30 calendar days from
receipt to comment; silence within that period is presumed agreement. `none` = no comment. A comment
made after the period does not undo the agreement. -/
def councilAgrees (received : Date) (comment : Option (Date × Bool)) (today : Date) : Option Bool :=
  let limit := fimDoPrazo received 30
  let presumed := if limit < today then some true else none
  match comment with
  | some (d, agrees) => if d ≤ limit ∧ d ≤ today then some agrees else presumed
  | none => presumed

/-- The thirtieth day from 1 May 2026 is Sunday the 31st: an objection of Monday still counts, one
of Tuesday comes after the presumed agreement. -/
example : councilAgrees ⟨2026, 5, 1⟩ (some (⟨2026, 6, 1⟩, false)) ⟨2026, 6, 3⟩ = some false ∧
    councilAgrees ⟨2026, 5, 1⟩ (some (⟨2026, 6, 2⟩, false)) ⟨2026, 6, 3⟩ = some true ∧
    councilAgrees ⟨2026, 5, 1⟩ none ⟨2026, 6, 1⟩ = none := by
  decide +kernel

/-- Source: DL 55/2020 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Map of 2021 FFD amounts published within
90 calendar days of entry into force. -/
def art16n3Deadline : Date := fimDoPrazo dl55Entry 90

theorem art16_n3_value : art16n3Deadline = ⟨2020, 11, 11⟩ := by decide +kernel

/-- Source: DL 55/2020 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Map of 2022 amounts published by
2021-05-30, a Sunday. -/
def art16n4Deadline : Date := passaFim ⟨2021, 5, 30⟩

theorem art16_n4_before_2022 :
    art16n4Deadline = ⟨2021, 5, 31⟩ ∧ art16n4Deadline < ⟨2022, 1, 1⟩ := by decide +kernel

/-- Source: DL 55/2020 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Approved EU-funded applications are
reported to social security within 15 working days of approval. -/
def fundingReportOnTime (approved reported : Date) : Bool :=
  dentroDeDiasUteis calendario.biz approved 15 reported

example : [23, 24].map (fun d => fundingReportOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 55/2020 [corpo] art. 18 (vigor 1900-01-01). Organic laws adapted within at most 180 days
of entry into force. -/
def art18Deadline : Date := fimDoPrazo dl55Entry 180

theorem art18_deadline_value : art18Deadline = ⟨2021, 2, 9⟩ := by decide +kernel

/-- Source: DL 55/2020 [corpo] art. 24 n.º 2 (vigor 2022-12-30). Last day of the opt-out for 2021:
60 working days after the publication of the art. 16 n.º 3 despacho and of the art. 10/11
portarias (the later of them). -/
def optOutDeadline (lastPublication : Date) : Date := fimDiasUteis lastPublication 60

/-- Source: DL 55/2020 [corpo] art. 24 n.º 2 (vigor 2022-12-30). Opt-out for 2021: prior deliberation of
the deliberative body and communication to DGAL in time. -/
def optOut2021Valid (deliberated : Bool) (lastPublication communicated : Date) : Bool :=
  deliberated && decide (communicated ≤ optOutDeadline lastPublication)

/-- From 1 April 2026: 60 working days, and the 60 consecutive ones of the other reading, whose last
day is a Sunday. -/
example : optOutDeadline ⟨2026, 4, 1⟩ = ⟨2026, 6, 30⟩ ∧
    fimDoPrazo ⟨2026, 4, 1⟩ 60 = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- The end of the communications that starts the 30 days of n.º 3: that of n.º 2, since the cited
«artigo anterior» has no communication.
Source: DL 55/2020 [corpo] art. 24 n.º 2 n.º 3 (vigor 2022-12-30). -/
def communicationEnd (reading : CrossReference) (lastPublication : Date) : Option Date :=
  match reading with
  | .toLetter => none
  | .asMeant => some (optOutDeadline lastPublication)

/-- Source: DL 55/2020 [corpo] art. 24 n.º 3 (vigor 2022-12-30). DGAL informs social security within 30
calendar days of the end of the communication period. -/
def dgalInfoDeadline (communicationPeriodEnd : Date) : Date := fimDoPrazo communicationPeriodEnd 30

example : dgalInfoDeadline ⟨2026, 5, 1⟩ = ⟨2026, 6, 1⟩ := by decide +kernel

/-- **Finding.** To the letter, the 30 days of DGAL have no start. -/
theorem dgal_information_no_start_to_letter (lastPublication : Date) :
    (communicationEnd .toLetter lastPublication).map dgalInfoDeadline = none ∧
    (communicationEnd .asMeant lastPublication).map dgalInfoDeadline =
      some (dgalInfoDeadline (optOutDeadline lastPublication)) := ⟨rfl, rfl⟩

/-- Source: DL 55/2020 [corpo] art. 24 n.º 4 n.º 5 n.º 6 (vigor 2022-12-30). Date by which competences
are deemed transferred: 2022-03-31, or 2023-04-03 for a municipality that deliberated and
communicated to DGAL its intention to extend by the end of February 2023. -/
def transferDate (deliberated : Bool) (extensionCommunicated : Option Date) : Date :=
  match extensionCommunicated with
  | some d => if deliberated && decide (d ≤ ⟨2023, 2, 28⟩) then ⟨2023, 4, 3⟩ else ⟨2022, 3, 31⟩
  | none => ⟨2022, 3, 31⟩

/-- Source: DL 55/2020 [corpo] art. 24 n.º 6 (vigor 2022-12-30). DGAL informs ISS within 5 working
days of receipt of the extension communication. -/
def dgalToIssOnTime (received informed : Date) : Bool :=
  dentroDeDiasUteis calendario.biz received 5 informed

/-- From Friday, 24 February 2023, to Friday, 3 March. -/
example : [3, 4].map (fun d => dgalToIssOnTime ⟨2023, 2, 24⟩ ⟨2023, 3, d⟩) = [true, false] := by
  decide +kernel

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
def cnaOpinionDeadline (received : Date) : Date := fimDoPrazo received 30

example : cnaOpinionDeadline ⟨2026, 5, 1⟩ = ⟨2026, 6, 1⟩ := by decide +kernel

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
Portugal, or the intermediary when it already collects for other EU funds or the contract assigns
it. The text does not name an entity for an intermediary's own debt; it is read as a direct one.
-/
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

/-- Source: DL 29-B/2021 [corpo] art. 10-A n.º 7 n.º 8 (vigor 2023-07-25). State on `today` of a
debt not yet repaid: 30 working days from notification; afterwards default interest (tax-debt
rate) runs and a debt certificate is issued for coercive collection by the AT (n.º 9). -/
def debtState (notified today : Date) : DebtState :=
  if fimDiasUteis notified 30 < today then .dueWithInterestAndCertificate else .due

example : [14, 15].map (fun d => debtState ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) =
    [.due, .dueWithInterestAndCertificate] := by
  decide +kernel

/-- Source: DL 29-B/2021 [corpo] art. 10-A n.º 12 (vigor 2023-07-25). Under coercive collection the
intermediary returns the amount to the Agência / DGTF within 180 working days of the certificate's
delivery to the AT. -/
def intermediaryReturnOnTime (certificateDelivered returned : Date) : Bool :=
  dentroDeDiasUteis calendario.biz certificateDelivered 180 returned

/-- 180 working days from 3 March 2026 end on 17 November. -/
example : [17, 18].map (fun d => intermediaryReturnOnTime ⟨2026, 3, 3⟩ ⟨2026, 11, d⟩) =
    [true, false] := by
  decide +kernel

end Law.Acts.Varios.P1809
