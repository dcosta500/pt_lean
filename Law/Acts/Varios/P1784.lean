import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1784: DL 24/2024 art. 7 (amendment of DL 152-D/2017, UNILEX, specific waste streams)

DL 24/2024 [decreto] art. 7 rewrites some 58 articles of DL 152-D/2017 (UNILEX). Only the text written out in
art. 7 is formalized; passages shown as «[...]» or «(Anterior ...)» are not in the DB text and are not modelled.
To keep the citation checker from attributing the rewritten provisions to articles of DL 24/2024 itself, the
amended UNILEX articles are written `§N` in docstrings (e.g. `§12 n.º 1 h)` = new art. 12 n.º 1 h) of UNILEX).

## Formalized (all from DL 24/2024 art. 7)
* §2 n.º 7 (rail, nautical and aeronautical vehicles excluded from the vehicle stream).
* §6 n.º 11 with §90 n.º 2 b) (closed list of entities allowed to transport REEE; transport by others is the
  offence of §90 n.º 2 b)).
* §8 n.os 1, 4, 5 (who must meet the qualification requirements; proof by 31 March for the previous year, on pain
  of suspension, unless operating for less than six months on that date).
* §9 n.os 4, 11, 16, 20 (30-day caução; authorisation at most 10 years + 1 exceptional year; 120-day decision; not
  for the SDR).
* §11 n.os 2, 6, 10, 11 with §16 n.º 4 (70 % producer ownership per stream, no conflicting members; reserves 10–40 %
  of previous-year costs, 10 % of budgeted costs in the first licence year; order of use of positive results;
  liquidation exception).
* §12 n.º 1 h), i), j), l), o) and n.º 3 (7.5 % / 1.5 % awareness spend; 2 % R&D and 0.5 % reuse spend; 15 April
  reports; 31 July interim report; ≥ 30 % of awareness spend on concerted actions).
* §13 n.os 2, 3, 15, 16 (network made of two or more components; free delivery except professional/industrial
  packaging; one-for-one take-back by distance sellers; prepaid postal return only for EEE and tyres).
* §14 n.os 8, 10 with §90 n.º 3 c) (tyres: fee itemised on the invoice; portable batteries: never itemised).
* §15 n.os 2, 6, 8, 9, 11 (fee formula; 45/15-day DGAE deadlines; > 10 % variation needs a demonstration;
  publication within 3 days, communication at least 30 days before application).
* §16 n.os 1, 7, 9, 11, 13, 18 (licence ≤ 10 + 1 years; 150/190-day deadlines; caução = 0.05 of first-year
  estimated fee revenue; revision on > 10 % change; ineligibility of failed managers).
* §18 n.os 3, 5, 6, 7, 10, 11, 12 with §90 n.º 7 (allocation contribution ≤ 1 % of previous-year fee revenue;
  collection by end of first semester / first quarter; 15-day payment; 15-day compensation payment; execution of the
  caução on the creditor's request; 30-day replenishment; possible cassação).
* §23 n.º 11, §24 n.os 6 and 8, §25 n.º 4, §29 n.º 9, §29-A n.os 1, 3, 6, §30 n.º 6.
* §84 n.os 3, 5, 6, 8 (30-day removal of disabled vehicles; free delivery; negative or null market value), §85
  n.os 7, 11 (five business days; five-year retention).
* §87 n.º 9 with §90 n.º 2 dddd) and §91 n.º 1 h) (which offence each prohibition maps to).
* Report and study deadlines: §7 n.º 5, §58 n.º 6, §72 n.º 4, §99 n.os 2–4.

## Modelling choices and readings
* Percentages are `Rate` in milli-percent; "X % of Y" is checked exactly by cross-multiplication (`· * 100000`).
* "Até <data>" / "até ao dia <data>": compliant iff the act is on or before that date.
* "No prazo de N dias a contar de X" / "N dias após X": last day = X + N calendar days (day of X not counted);
  "120 / 150 dias consecutivos" likewise. §85 n.º 7 "cinco dias úteis": business days by a calendar predicate
  `isBD` on day numbers (`Law.Prazos.addC`).
* §8 n.º 5 "exercerem a atividade há menos de seis meses": the start date plus six calendar months (day clamped)
  falls after 31 March.
* §11 n.º 2 «cujas participações representem 70 %» read, with the closing words «não seja inferior», as at least
  70 % of both capital and voting rights.
* §11 n.º 6: the band 10 %–40 % is inclusive. §12 n.º 1 h): the reduction to 1.5 % is a permission ("podendo"),
  so the minimum becomes 1.5 % when every target is met.
* §15 n.º 9, §16 n.º 13: "superior a 10 %" is strict; the variation is measured against the current value.
* §29 n.º 9: a material that is at most 5 % of the packaging mass need not be reported separately.
* Judgement facts (significant or persistent deficiencies, conflicts of interest, "pequena dimensão",
  extrinsic installation, "tecnicamente viável") are `Bool` inputs.
* §11 n.º 3 (180 days from entry into force «do presente decreto-lei») and §28 n.º 7 (six months from the
  consultation) count from dates the text does not fix; not modelled.

## Findings
None.

## Notes (not findings)
* §12 n.º 3 cites «alínea i) do n.º 1» for the awareness budget and n.º 4 «alínea j)» for R&D, but in the new
  n.º 1 awareness is h) and R&D is i) (j) is the annual report). The descriptive words name the budget, so the rule
  is unaffected.
* §24 n.º 8 refers to «objetivos referidos no n.º 5»; the objectives are in n.º 6 (n.º 8 opens «para efeitos do
  disposto nos n.os 6 e 7»). Harmless slip.
* §18 n.º 6 (ERSAR contribution «paga até ao final do primeiro trimestre») and n.º 7 (payment due 15 days after
  notification) diverge when ERSAR notifies after 16 March: `art18_ersar_deadlines_diverge`. N.º 6 is addressed to
  ERSAR's collection; the payer's deadline that §90 n.º 2 o) sanctions is n.º 7.
* §29-A: n.º 1 allows adoption of self-regulation instruments until 2024-12-31, n.º 3 requires the instruments
  «adotados nos termos do n.º 1» to be presented by 2024-10-15 (`art29A_adoption_window_vs_presentation`). Read as
  "present by 15 October, adopt (after homologation) by 31 December" the two fit; recorded as a note.
* §87 n.º 9 f) (new prohibition) is not mapped to an offence by any alínea written out in art. 7 (dddd) covers
  a)–d), §91 h) covers e)); unchanged alíneas of §90/§91 are not in the text, so nothing is concluded.
* §11 n.º 10 a) cites the maximum «definido no n.º 4» (the licence limit), §11 n.º 8 the maximum «previsto no n.º 6»
  (40 %); the model uses the licence limit capped by 40 %.

## Left out
Definitions (§3), duties without a decidable condition (§6 n.º 2, §7 n.º 1, §19, §22, §23-B/C, §25-A/B, §28, §30
n.os 2–5, §31–§43 bag-contribution procedure, §48, §52, §59–§63, §73, §76, §80, §81, §92, §97), and every «[...]»
passage. Coima amounts (not in this text).
-/

namespace Law.Acts.Varios.P1784

open Law

/-! ## Helpers -/

/-- `act` is on or before the last day of a period of `n` calendar days counted from `event` (day of `event` excluded). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `part` is at least `r` milli-percent of `whole` (exact). -/
def atLeastPct (part whole : Cents) (r : Rate) : Bool := decide (whole * r ≤ part * 100000)

/-- `part` is at most `r` milli-percent of `whole` (exact). -/
def atMostPct (part whole : Cents) (r : Rate) : Bool := decide (part * 100000 ≤ whole * r)

/-- `new` differs from `old` by more than `r` milli-percent of `old` (strict). -/
def variesMoreThan (old new : Int) (r : Rate) : Bool :=
  decide (old * r < (new - old) * 100000) || decide (old * r < (old - new) * 100000)

/-! ## §2 n.º 7 — vehicle stream scope -/

inductive VehicleKind | road | rail | nautical | aeronautical
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §2 n.º 7. Rail, nautical and aeronautical vehicles are excluded from the specific vehicle stream of §2 n.º 1 g). -/
def vehicleStreamCovers : VehicleKind → Bool
  | .road => true
  | _ => false

/-! ## §6 n.º 11, §90 n.º 2 b) — transport of REEE -/

inductive ReeeTransporter
  | reeeProducer            -- a) incl. maintenance/repair of EEE
  | managementSystem        -- b) individual or integrated system
  | retailerUnder13n4       -- c) traders and distributors under §13 n.º 4
  | treatmentOperator       -- d)
  | municipalSystem         -- e) municipalities, municipal and multimunicipal systems
  | subcontracted (wasteManager carriesContractCopy : Bool)  -- f)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §6 n.º 11 a)–f). Closed list of entities allowed to transport REEE; a subcontractor must manage waste and carry a copy of its contract. -/
def reeeTransportAuthorized : ReeeTransporter → Bool
  | .subcontracted wm copy => wm && copy
  | .other => false
  | _ => true

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §90 n.º 2 b). Transporting REEE by an entity not authorised under §6 n.º 11 is the offence listed in §90 n.º 2 b). -/
def reeeTransportOffence (t : ReeeTransporter) : Bool := !reeeTransportAuthorized t

/-- A subcontractor without the contract copy commits the offence even if it is a waste manager. -/
theorem reee_subcontractor_needs_copy : reeeTransportOffence (.subcontracted true false) = true := rfl

/-! ## §8 — qualification of treatment operators -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §8 n.os 1 and 4. Treatment operators (incl. storage) in the specific streams must meet the qualification requirements, except inside an SIR industrial establishment unless the waste installation is extrinsic to the industrial activity. -/
def qualificationApplies (treatmentInStreams inSIR extrinsicInstallation : Bool) : Bool :=
  treatmentInStreams && (!inSIR || extrinsicInstallation)

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §8 n.º 5. Deadline (31 March of year `y+1`) for proving compliance for year `y`. -/
def qualificationProofDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §8 n.º 5. Exempt from the yearly proof due in `proofYear` if, on 31 March, the operator has been active for less than six months. -/
def qualificationProofExempt (activityStart : Date) (proofYear : Nat) : Bool :=
  decide (⟨proofYear, 3, 31⟩ < addMonths activityStart 6)

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §8 n.º 5. The licence is exposed to total or partial suspension (RGGR art. 81) when the proof for year `y` is not made by 31 March of `y+1` and no exemption applies. -/
def qualificationSuspensionExposed (applies : Bool) (activityStart : Date) (y : Nat) (proof : Option Date) : Bool :=
  applies && !qualificationProofExempt activityStart (y + 1) &&
    match proof with
    | none => true
    | some p => !decide (p ≤ qualificationProofDeadline y)

/-- The six-month cliff: an operator that started on 1 October is exempt on 31 March, one that started a day earlier is not. -/
theorem art8_six_month_cliff :
    qualificationProofExempt ⟨2023, 10, 1⟩ 2024 = true ∧ qualificationProofExempt ⟨2023, 9, 30⟩ 2024 = false := by
  decide

/-! ## §9 — individual system authorisation -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §9 n.º 4. The first-year caução of an individual system is due within 30 days after the authorisation is granted. -/
def individualCaucaoTimely (granted paid : Date) : Bool := withinDays granted paid 30

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §9 n.º 11 and §16 n.º 1. Validity of an individual-system authorisation or integrated-system licence: at most 10 years, plus at most one year by exceptional extension. -/
def termAdmissible (years extensionYears : Nat) (exceptionalExtension : Bool) : Bool :=
  decide (years ≤ 10) && (extensionYears == 0 || (exceptionalExtension && decide (extensionYears ≤ 1)))

/-- No admissible combination exceeds 11 years in total. -/
theorem term_at_most_eleven (y e : Nat) (x : Bool) (h : termAdmissible y e x = true) : y + e ≤ 11 := by
  unfold termAdmissible at h
  cases x <;> simp at h <;> omega

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §9 n.os 16 and 20. APA and DGAE decide on an individual-system authorisation within 120 consecutive days; §9 does not apply to the deposit-refund system (`none`). -/
def individualDecisionTimely (isSDR : Bool) (submitted decided : Date) : Option Bool :=
  if isSDR then none else some (withinDays submitted decided 120)

/-! ## §11 — managing entity -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §11 n.º 2 and §16 n.º 4. Producers (or packers) hold at least 70 % of capital and of voting rights, checked for each stream separately, and no member has a conflicting activity (e.g. waste operators). -/
def ownershipOk (perStream : List (Rate × Rate)) (conflictingMember : Bool) : Bool :=
  !conflictingMember && perStream.all (fun (cap, vote) => decide (70000 ≤ cap) && decide (70000 ≤ vote))

/-- A candidate for two streams that meets 70 % on aggregate but not in one stream fails. -/
theorem ownership_checked_per_stream : ownershipOk [(90000, 90000), (60000, 60000)] false = false := rfl

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §11 n.º 6. Reserves must lie between 10 % and 40 % of the previous year's costs; in the first licence year the amount included in the fee calculation is 10 % of the costs budgeted for that year. -/
def reservesOk (firstLicenceYear : Bool) (reserves prevYearCosts budgetedCosts : Cents) : Bool :=
  if firstLicenceYear then decide (reserves * 100000 = budgetedCosts * 10000)
  else atLeastPct reserves prevYearCosts 10000 && atMostPct reserves prevYearCosts 40000

/-- Uses of positive net results, in the order of §11 n.º 10. -/
inductive ResultUse | reinforceReserves | targetActions | reduceFee
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §11 n.os 9–11. Positive results go first to reserves up to the maximum (licence limit, capped by the 40 % of n.º 6), then to target actions if targets are not assured, else to reducing the producers' fee; no distribution ever; not applicable on liquidation for loss of object (`none`). -/
def resultUse (liquidation : Bool) (reserves maxReserves : Cents) (targetsAssured : Bool) : Option ResultUse :=
  if liquidation then none
  else if reserves < maxReserves then some .reinforceReserves
  else if targetsAssured then some .reduceFee
  else some .targetActions

/-! ## §12 — obligations of the managing entity -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §12 n.º 1 h). Minimum awareness/communication/education spend: 7.5 % of forecast fee revenue, reducible to 1.5 % when every target is fully met (milli-percent). -/
def awarenessMinRate (allTargetsMet : Bool) : Rate := if allTargetsMet then 1500 else 7500

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §12 n.º 1 h), i) and n.º 3. Spend check: awareness ≥ 7.5 % (1.5 %), R&D ≥ 2 %, reuse ≥ 0.5 % when applicable, all of forecast fee revenue; at least 30 % of the awareness spend on concerted actions. -/
def spendOk (revenue awareness concerted rnd reuse : Cents) (allTargetsMet reuseApplicable : Bool) : Bool :=
  atLeastPct awareness revenue (awarenessMinRate allTargetsMet) && atLeastPct rnd revenue 2000 &&
    (!reuseApplicable || atLeastPct reuse revenue 500) && atLeastPct concerted awareness 30000

/-- Full compliance divides the awareness floor by five. -/
theorem awareness_floor_cliff : awarenessMinRate false = 5 * awarenessMinRate true := rfl

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §12 n.º 1 j), k), l), o). Annual activity report, accounts, summary report and SIRER annual report for year `y`: by 15 April of `y+1`. -/
def annualReportDeadline (y : Nat) : Date := ⟨y + 1, 4, 15⟩

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §12 n.º 1 o). SIRER interim report for the first half of year `y`: by 31 July of `y`. -/
def interimReportDeadline (y : Nat) : Date := ⟨y, 7, 31⟩

/-! ## §13 — reception and collection network -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §13 n.º 2. The network combines two or more of the components a)–e) (given as a list of distinct component indices 0–4). -/
def networkOk (components : List Nat) : Bool :=
  components.eraseDups.length ≥ 2 && components.all (· < 5)

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §13 n.º 3. Delivery to the network is free for the holder, except professional or industrial packaging waste, whose reception may be charged. -/
def deliveryMayBeCharged (professionalOrIndustrialPackaging : Bool) : Bool := professionalOrIndustrialPackaging

inductive DistanceProduct | eee | tyres | portableBatteries
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §13 n.os 15 and 16. Distance sellers of EEE, tyres and portable batteries must offer one-for-one free take-back; only for EEE and tyres of small size may it be done by prepaid postal return. -/
def postalReturnAllowed (p : DistanceProduct) (smallSize : Bool) : Bool :=
  smallSize && (p == .eee || p == .tyres)

theorem postal_return_never_for_batteries (s : Bool) : postalReturnAllowed .portableBatteries s = false := by
  cases s <;> rfl

/-! ## §14 — itemisation of the financial contribution -/

inductive InvoiceStream | tyres | portableBatteries | otherStream
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §14 n.os 8 and 10 with §90 n.º 3 c). Whether the invoice complies: tyres must itemise the fee, portable batteries must not; other streams are not governed here (`none`). Breach is the offence listed in §90 n.º 3 c). -/
def invoiceItemisationOk (s : InvoiceStream) (itemised : Bool) : Option Bool :=
  match s with
  | .tyres => some itemised
  | .portableBatteries => some !itemised
  | .otherStream => none

/-- The same invoice practice is compliant for one stream and an offence for the other. -/
theorem itemisation_opposite (b : Bool) :
    invoiceItemisationOk .tyres b ≠ invoiceItemisationOk .portableBatteries b := by
  cases b <;> decide

/-! ## §15 — fee model -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §15 n.º 2. Financial contribution = operating costs + non-operating costs + reserves − other income. -/
def financialContribution (opCosts nonOpCosts reserves otherIncome : Cents) : Cents :=
  opCosts + nonOpCosts + reserves - otherIncome

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §15 n.os 6 and 8. DGAE's opinion on the fee model: within 45 days; on an update proposal: within 15 days. -/
def dgaeOpinionTimely (isUpdate : Bool) (submitted opinion : Date) : Bool :=
  withinDays submitted opinion (if isUpdate then 15 else 45)

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §15 n.º 9. An update raising or lowering a value by more than 10 % (per material, category or chemical system) requires the economic-financial demonstration. -/
def updateNeedsDemonstration (old new : Cents) : Bool := variesMoreThan old new 10000

/-- Exactly 10 % does not trigger the demonstration; 10 % plus one cent on 100 € does. -/
theorem art15_ten_percent_strict :
    updateNeedsDemonstration 10000 11000 = false ∧ updateNeedsDemonstration 10000 11001 = true := by decide

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §15 n.º 11. New values: published within 3 days of DGAE approval and communicated to members at least 30 days before they apply. -/
def updatePublicityOk (approved published communicated applied : Date) : Bool :=
  withinDays approved published 3 && decide (communicated.toDays + 30 ≤ applied.toDays)

/-! ## §16 — integrated-system licence -/

/-! ## §16 — integrated-system licence -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §16 n.os 7 and 9. APA and DGAE give their opinion within 150 consecutive days of the application and decide on the licence within 190 days of its submission. -/
def licenceStepsTimely (submitted opinion decision : Date) : Bool :=
  withinDays submitted opinion 150 && withinDays submitted decision 190

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §16 n.º 11. Caução of an integrated system = 0.05 of the fee revenue estimated for the first licence year (exact, as a `Rate` of 5 %). -/
def licenceCaucaoOk (caucao estimatedFirstYearRevenue : Cents) : Bool :=
  decide (caucao * 100000 = estimatedFirstYearRevenue * 5000)

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §16 n.º 13. The caução must be revised when its reference value changes by more than 10 %. -/
def caucaoRevisionDue (refAtFixing refNow : Cents) : Bool := variesMoreThan refAtFixing refNow 10000

theorem caucao_revision_strict :
    caucaoRevisionDue 1000000 900000 = false ∧ caucaoRevisionDue 1000000 899999 = true := by decide

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §16 n.º 18. Barred from applying: entities with significant or persistent deficiencies in a previous licence, e.g. repeated target failures attributable to them or negative equity amounting to technical bankruptcy in the last two years of that licence (judgements as inputs). -/
def licenceCandidateEligible (significantOrPersistentDeficiencies repeatedImputableTargetFailure
    technicalBankruptcyLastTwoYears : Bool) : Bool :=
  !(significantOrPersistentDeficiencies || repeatedImputableTargetFailure || technicalBankruptcyLastTwoYears)

/-! ## §18 — allocation and compensation mechanisms -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §18 n.º 3. Annual contribution per stream to the allocation/compensation mechanisms: at most 1 % of the previous year's fee revenue. -/
def allocationContributionOk (contribution prevYearFeeRevenue : Cents) : Bool :=
  decide (0 ≤ contribution) && atMostPct contribution prevYearFeeRevenue 1000

/-- Collector of the contribution. -/
inductive Collector | apaForCager | ersar
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §18 n.os 5 and 6. Collection deadline for year `y`: APA (DUC, CAGER contribution) by the end of the first semester; ERSAR (packaging stream) invoiced and paid by the end of the first quarter. -/
def collectionDeadline : Collector → Nat → Date
  | .apaForCager, y => ⟨y, 6, 30⟩
  | .ersar, y => ⟨y, 3, 31⟩

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §18 n.º 7. The contribution is paid within 15 days of receipt of the electronic notification. -/
def contributionPaidTimely (notified paid : Date) : Bool := withinDays notified paid 15

/-- Note: a notification by ERSAR on 20 March gives, under n.º 7, until 4 April — after the n.º 6 end of quarter. -/
theorem art18_ersar_deadlines_diverge :
    contributionPaidTimely ⟨2025, 3, 20⟩ ⟨2025, 4, 4⟩ = true ∧
    ¬ (⟨2025, 4, 4⟩ : Date) ≤ collectionDeadline .ersar 2025 := by decide

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §18 n.os 10–12 and §90 n.os 2 p) and 7. Status of a compensation owed: paid within 15 days of the CAGER/ERSAR communication is compliant; otherwise APA may execute the caução if the creditor asks, the debtor must replenish within 30 days of execution, and the offence may lead to cassação of the licence. -/
structure CompensationCase where
  communicated : Date
  paid : Option Date
  creditorRequestsExecution : Bool
  executed : Option Date
  replenished : Option Date

def compensationPaidTimely (c : CompensationCase) : Bool :=
  match c.paid with
  | some p => withinDays c.communicated p 15
  | none => false

def caucaoExecutable (c : CompensationCase) : Bool := !compensationPaidTimely c && c.creditorRequestsExecution

def replenishmentOk (c : CompensationCase) : Bool :=
  match c.executed, c.replenished with
  | none, _ => true
  | some e, some r => withinDays e r 30
  | some _, none => false

/-- Offence of §90 n.º 2 p) (failure to pay compensations or to replenish the caução); cassação is then possible (§90 n.º 7). -/
def compensationOffence (c : CompensationCase) : Bool := !compensationPaidTimely c || !replenishmentOk c

/-- Execution of the caução always presupposes the offence of late payment. -/
theorem execution_implies_offence (c : CompensationCase) (h : caucaoExecutable c = true) :
    compensationOffence c = true := by
  unfold caucaoExecutable at h; unfold compensationOffence
  cases hp : compensationPaidTimely c <;> simp_all

/-! ## §23, §24, §25 — reuse, SGRU, carrier bags -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §23 n.º 11. Packers with reuse systems report on their operation for year `y` by 30 April of `y+1`. -/
def reuseReportDeadline (y : Nat) : Date := ⟨y + 1, 4, 30⟩

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §24 n.os 6 and 8. An SGRU that misses an APA objective for a material in two consecutive years must coordinate with the packaging managing entities, which present the contract proposal by 30 April of the year after the failure is verified (`none` if no duty arises). -/
def sgruProposalDeadline (missedYears : List Nat) (verifiedYear : Nat) : Option Date :=
  if missedYears.any (fun y => missedYears.contains (y + 1)) then some ⟨verifiedYear + 1, 4, 30⟩ else none

theorem sgru_one_failure_no_duty : sgruProposalDeadline [2023, 2025] 2025 = none := rfl

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §25 n.º 4. Giving out carrier bags (sacos de caixa, any material, incl. pouches and cones) for free is prohibited, also between operators, except bags filled at the point of sale with bulk products. -/
def freeBagProhibited (free forBulkProducts : Bool) : Bool := free && !forBulkProducts

/-! ## §29, §29-A, §30 — packaging targets and reuse -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §29 n.º 9. Materials of a composite packaging that must be reported separately in SIRER: those above 5 % of the packaging mass (shares in milli-percent). -/
def materialsReportedSeparately (shares : List (String × Rate)) : List String :=
  (shares.filter (fun (_, r) => decide (5000 < r))).map (·.1)

theorem five_percent_material_not_separate :
    materialsReportedSeparately [("paper", 95000), ("alu", 5000)] = ["paper"] := by decide

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §29-A n.os 1, 3 and 6. Deadlines: adoption of self-regulation instruments by 2024-12-31; their presentation for homologation by 2024-10-15; reuse systems for beverage packaging by 2025-01-01. -/
def selfRegulationAdoptionDeadline : Date := ⟨2024, 12, 31⟩
def selfRegulationPresentationDeadline : Date := ⟨2024, 10, 15⟩
def beverageReuseSystemDeadline : Date := ⟨2025, 1, 1⟩

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §29-A n.os 1 and 3. Literal reading: an instrument is compliant if adopted by 31 December and, being «adotado», presented by 15 October. -/
def selfRegulationCompliantLiteral (adopted presented : Date) : Bool :=
  decide (adopted ≤ selfRegulationAdoptionDeadline) && decide (adopted ≤ presented) &&
    decide (presented ≤ selfRegulationPresentationDeadline)

/-- Note: under the literal reading an instrument adopted after 15 October, though within the n.º 1 date, can never be presented in time. -/
theorem art29A_adoption_window_vs_presentation (p : Date) :
    selfRegulationCompliantLiteral ⟨2024, 11, 1⟩ p = false := by
  have key : ¬ ((⟨2024, 11, 1⟩ : Date) ≤ p ∧ p ≤ selfRegulationPresentationDeadline) := by
    intro ⟨a, b⟩
    change 2024 * 10000 + 11 * 100 + 1 ≤ p.key at a
    change p.key ≤ 2024 * 10000 + 10 * 100 + 15 at b
    omega
  unfold selfRegulationCompliantLiteral
  by_cases a : (⟨2024, 11, 1⟩ : Date) ≤ p <;> by_cases b : p ≤ selfRegulationPresentationDeadline <;> simp_all

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §30 n.º 6. SGRU and SIGRE managing entities characterise at least 10 % by weight of the material taken back in the previous year (kg). -/
def characterisationOk (characterisedKg prevYearTakenBackKg : Nat) : Bool :=
  decide (prevYearTakenBackKg * 10 ≤ characterisedKg * 100)

/-! ## §84, §85 — end-of-life vehicles -/

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §84 n.os 3 and 5. A disabled vehicle (Código da Estrada art. 119 n.º 1 b)) is sent to a treatment operator at the owner's cost within 30 days of being disabled (exceptions of DL 31/85 art. 1 a), b) as input); for insurers the costs are imputed within 30 days of the vehicle being considered disabled or a total loss. -/
def disabledVehicleTimely (exceptedDL31_85 : Bool) (disabled forwarded : Date) : Bool :=
  exceptedDL31_85 || withinDays disabled forwarded 30

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §84 n.º 8. Market value is negative or null when reception and transport costs from the treatment centre exceed the value of materials and components. -/
def marketValueNegativeOrNull (receptionAndTransportCosts materialsValue : Cents) : Bool :=
  decide (materialsValue < receptionAndTransportCosts)

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §84 n.os 6, 7 and 9. Delivery of an ELV to a treatment centre designated by the producer is free for the owner, even with negative or null market value (the producer then bears transport costs), except in the cases of n.º 9 a), b) (input). -/
def elvDeliveryFree (designatedByProducer n9Exception : Bool) : Bool := designatedByProducer && !n9Exception

/-- Who bears transport costs from the treatment centre: the producer when the value is negative or null (§84 n.º 7). -/
def producerBearsTransport (costs value : Cents) : Bool := marketValueNegativeOrNull costs value

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §85 n.º 7. The dismantler sends the destruction certificate within five business days of receiving the ELV (`isBD` = business-day calendar on `Date.toDays` numbers). -/
def destructionCertificateTimely (isBD : Nat → Bool) (received sent : Date) : Bool :=
  decide (sent.toDays ≤ Law.Prazos.addC isBD received.toDays 5)

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §85 n.º 11. Destruction certificates are kept for no less than five years. -/
def certificateRetentionOk (issued discarded : Date) : Bool := decide (addMonths issued 60 ≤ discarded)

/-! ## §87 n.º 9 — offence mapping -/

inductive OffenceKind | art90n2 | art91n1Economic
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §90 n.º 2 dddd) and §91 n.º 1 h). Breach of the prohibitions of §87 n.º 9 a)–d) is the offence of §90 n.º 2 dddd), of e) the economic offence of §91 n.º 1 h); f) is not mapped by any alínea written out in this article (`none`). -/
def art87n9Offence (alinea : Char) : Option OffenceKind :=
  if alinea ∈ ['a', 'b', 'c', 'd'] then some .art90n2
  else if alinea = 'e' then some .art91n1Economic
  else none

/-! ## Report and study deadlines -/

/-- Reports and studies with a fixed date. -/
inductive Study
  | eprStudyReport      -- §7 n.º 5: Government report on the study of n.º 4 to Parliament
  | reeeIncentive       -- §58 n.º 6: REEE incentive/deposit feasibility (managing entities)
  | batteryIncentive    -- §72 n.º 4: portable batteries incentive/deposit feasibility
  | textileDurability   -- §99 n.º 2
  | rcdEpr              -- §99 n.º 3
  | sdrReview           -- §99 n.º 4
  deriving DecidableEq, Repr

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §7 n.º 5, §58 n.º 6, §72 n.º 4, §99 n.os 2–4. Last day for each report or study. -/
def studyDeadline : Study → Date
  | .eprStudyReport => ⟨2024, 12, 31⟩
  | .reeeIncentive => ⟨2024, 6, 30⟩
  | .batteryIncentive => ⟨2024, 6, 30⟩
  | .textileDurability => ⟨2024, 6, 30⟩
  | .rcdEpr => ⟨2024, 12, 31⟩
  | .sdrReview => ⟨2026, 12, 31⟩

/-- Source: DL 24/2024 [decreto] art. 7 (vigor 1900-01-01), UNILEX §90 n.º 3 o) and x). Whether a report or study was not presented by its date; for the managing entities' studies of §58 n.º 6 and §72 n.º 4 this is the offence listed in §90 n.º 3 o) and x). -/
def studyLate (s : Study) (presented : Option Date) : Bool :=
  match presented with
  | none => true
  | some p => !decide (p ≤ studyDeadline s)

end Law.Acts.Varios.P1784
