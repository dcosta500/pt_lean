import Law.Common

/-!
# DL 23/2019 (transfer of health competences to municipalities): municipal health council, monitoring commission,
# investment programmes, logistic support services, prevention programmes, staff transition, transitional rules,
# effects

## Articles formalized
DL 23/2019 [decreto] art. 9 (municipal health council: size 7 + 2 per ACES, invitation of non-voting experts on the
president's initiative or on a proposal of at least one third of the members, no payment for participation),
10 (monitoring commission: three members, meets at least quarterly, extinct on the concluding report and at the
latest after 31 December 2026, no payment), 13 (priority grounds, mapping by 31 March 2023, execution until 2030),
15 (logistic services transferred, 0,50 €/m² of uncovered area for gardening, annual inflation revision,
vehicle ownership for al. e), health professionals may drive, vehicle-ratio portaria by 31 March 2023 with binding
ANMP opinion), 16 (prevention contracts-programme: eligibility, state funding from 1 % of the soft-drinks tax up to
50 % of total expense), 18 (which workers transit, effect on publication of the list, 90 days for files, annual
revision of the transfer, ADSE/SNS regime, 12-month look-back for replacements, CT workers of ULS), 24 (ACES internal
rules adapted within 90 days of entry into force), 25 (2019 timetable: 15/30/45 days, silence = agreement, 2020 map
by 30 May 2019), 27 (non-assignable contracts run to term without renewal, delegation contracts lapse on assumption,
funding of service contracts and of later public-employment contracts, staffing portaria by end of 2022),
28 (effects from 1 January 2019, all competences deemed transferred by 31 March 2022, 2021 opt-out communication by
31 December 2020 after deliberation).

## Modelling choices and readings
* Periods "no prazo de N dias" are added to a `Date` with `Date.addDays` (art. 25 says "dias corridos").
* The act's entry-into-force date is not in the DB text (no entry-into-force article); it is a parameter.
* Judgment criteria ("considerada pertinente", "reconhecido mérito", "estado de conservação ... inadequado",
  "não disponha de motoristas suficientes", "se justifica") are `Bool` inputs.
* Art. 9 n.º 1 e) is read as two members per ACES (its executive director and the president of its clinical and
  health council); the other alíneas give one member each.
* Art. 10 n.º 4 "reúne, pelo menos, de forma trimestral": at least one meeting in each calendar quarter.
* Art. 15 n.º 4 and art. 18 n.º 9: revisions multiply by `(100000 + rate)` in milli-percent, kept exact in units of
  10⁻⁵ cent; the inflation / pay-variation rate is a parameter. "Em regra" in n.º 4 is a `Bool` input.
* Art. 16 n.º 4: the state funds each contract from the 1 % pot, capped at 50 % of its total expense; the
  municipality (or other institutions) funds the rest.
* Art. 18 n.º 12 "nos 12 meses anteriores": cessation strictly before the auto date and no more than one calendar
  year (same day and month) earlier.
* Art. 28 n.º 2: competences deemed transferred on 31 March 2022 at the latest, or earlier on acceptance.

## Findings
* Art. 15 n.º 1: depends on the reading. e) has «Encargos com meios de deslocação utilizados para a
  prestação de cuidados de saúde, exceto transporte de doentes», and f) «Encargos com meios de
  deslocação, utilizados para a prestação de cuidados de saúde».
  - Each alínea stands alone: f) covers every expense that e) covers, without the exception, so
    patient transport is transferred after all (`patient_transport_transferred_via_f`).
  - The exception in e) is a special rule that prevails over f): patient transport stays out, and f)
    only repeats the rest. No defect. No theorem encodes this reading.
  Both take patient transport as one of the «meios de deslocação», as the exception in e) does. The
  DB says that DL 84-E/2022 art. 3 amended the article, but does not have that act: whether f) is a
  leftover of the consolidation could not be checked.

## Notes (not findings)
* Art. 25: if the project of map reaches a câmara on the 15th day, its 30-day pronouncement period ends on the 45th
  day, the same day the despacho is due; any later receipt makes the pronouncement period end after the despacho
  deadline (`pronouncement_ends_after_despacho_iff_late`). The rule is spent (2019 only) and n.º 4 allows revision.
* Art. 16 n.º 4 says the "restantes 50 %" are financed by the municipalities; when the 1 % pot is short the
  non-state share exceeds 50 % (`municipal_share_at_least_half`). Read as a cap, not a fixed split.
* Art. 24, 25 and 28 n.º 3 are spent; they are encoded for completeness.

## Left out
* Art. 10 n.º 1 b) refers to "artigo 5.º" (strategic objectives): reference only, not formalized.
* Art. 13 n.º 2 priorities, 9 n.º 3 and 10 n.º 1 competences, 9 n.º 4 and 10 n.º 6 (rules of procedure) are
  organisational and not encoded beyond the Bool inputs above.
-/

namespace Law.Acts.DL_23_2019.P007

open Law

/-! ## Art. 9 — conselho municipal de saúde -/

/-- Source: DL 23/2019 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Council size: a)-d), f)-h) one member each, e) two
per ACES (executive director and president of the clinical and health council). -/
def cmsSize (nAces : Nat) : Nat := 7 + 2 * nAces

/-- The council always has an odd number of members, so a full-attendance vote cannot tie. -/
theorem cmsSize_odd (n : Nat) : cmsSize n % 2 = 1 := by unfold cmsSize; omega

/-- Source: DL 23/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Proposal by at least one third of the members. -/
def oneThirdProposal (proposers members : Nat) : Bool := 3 * proposers ≥ members

/-- Source: DL 23/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The president may invite a personality of
recognised merit in health, without vote, when the contribution is pertinent, on own initiative or on a one-third
proposal. -/
def mayInviteExpert (contributionPertinent recognisedMerit presidentInitiative : Bool)
    (proposers members : Nat) : Bool :=
  contributionPertinent && recognisedMerit && (presidentInitiative || oneThirdProposal proposers members)

/-- Source: DL 23/2019 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Invited personalities have no vote. -/
def inviteeHasVote : Bool := false

/-- With one ACES (9 members) three proposers suffice and two do not. -/
theorem one_aces_threshold :
    oneThirdProposal 3 (cmsSize 1) = true ∧ oneThirdProposal 2 (cmsSize 1) = false := by decide

/-- Source: DL 23/2019 [decreto] art. 9 n.º 5 (vigor 1900-01-01). No payment of any kind for participating. -/
def cmsParticipationPayment (_meetings : Nat) : Cents := 0

/-! ## Art. 10 — comissão de acompanhamento e monitorização -/

/-- Source: DL 23/2019 [decreto] art. 10 n.º 2 (vigor 2022-12-15). Three members: mayor (presides), the ARS
representative on the health council, one representative of the ACES executive directors. -/
def cmaSize : Nat := 3

/-- Source: DL 23/2019 [decreto] art. 10 n.º 4 (vigor 2022-12-15). Meets at least once in each quarter
(list of meetings per quarter of a year). -/
def meetsQuarterly (perQuarter : List Nat) : Bool :=
  perQuarter.length == 4 && perQuarter.all (· ≥ 1)

/-- Source: DL 23/2019 [decreto] art. 10 n.º 7 (vigor 2022-12-15). Latest extinction date. -/
def cmaLimit : Date := ⟨2026, 12, 31⟩

/-- Source: DL 23/2019 [decreto] art. 10 n.º 7 (vigor 2022-12-15). Extinct from the publication of the report
recognising the process as concluded, and in any case after 31 December 2026. -/
def cmaExtinct (concludingReport : Option Date) (t : Date) : Bool :=
  decide (cmaLimit < t) ||
    match concludingReport with
    | some r => decide (r ≤ t)
    | none => false

/-- The commission can exist only up to 31 December 2026, whatever the reports. -/
theorem cma_alive_only_until_limit (r : Option Date) (t : Date) (h : cmaExtinct r t = false) :
    t ≤ cmaLimit := by
  unfold cmaExtinct at h
  simp only [Bool.or_eq_false_iff, decide_eq_false_iff_not] at h
  show t.key ≤ cmaLimit.key
  have h1 : ¬ cmaLimit.key < t.key := h.1
  omega

/-- Source: DL 23/2019 [decreto] art. 10 n.º 8 (vigor 2022-12-15). No payment of any kind for participating. -/
def cmaParticipationPayment (_meetings : Nat) : Cents := 0

/-! ## Art. 13 — investment programmes -/

/-- Source: DL 23/2019 [decreto] art. 13 n.º 2 (vigor 2022-12-15). Mandatory priority grounds (any of them). -/
def investmentPriority (supplyShortage inadequateCondition harmfulMaterials networkRationalisation : Bool) : Bool :=
  supplyShortage || inadequateCondition || harmfulMaterials || networkRationalisation

/-- Source: DL 23/2019 [decreto] art. 13 n.º 3 (vigor 2022-12-15). Deadline for the mapping and timetable. -/
def mappingDeadline : Date := ⟨2023, 3, 31⟩

/-- Source: DL 23/2019 [decreto] art. 13 n.º 3 (vigor 2022-12-15). Mapping lawfully approved: proposal of the ARS,
municipalities, CCDR and ANMP heard, on or before 31 March 2023. -/
def mappingOnTime (arsProposal municipalitiesHeard ccdrHeard anmpHeard : Bool) (approval : Date) : Bool :=
  arsProposal && municipalitiesHeard && ccdrHeard && anmpHeard && decide (approval ≤ mappingDeadline)

/-- Source: DL 23/2019 [decreto] art. 13 n.º 3 (vigor 2022-12-15). Interventions to be executed until 2030. -/
def executionWithinHorizon (completionYear : Nat) : Bool := completionYear ≤ 2030

/-! ## Art. 15 — logistic support services -/

/-- Source: DL 23/2019 [decreto] art. 15 n.º 1 (vigor 2022-12-15). The ten logistic responsibilities a)-j). -/
inductive LogisticItem
  | cleaning | security | gardening | utilities
  | travelExceptPatients  -- e)
  | travel                -- f)
  | insurance | lifts | hvac | rents
  deriving DecidableEq, Repr

/-- Source: DL 23/2019 [decreto] art. 15 n.º 1 e) f) (vigor 2022-12-15). Whether an expense on means of travel used
for health care, possibly patient transport, falls under the alínea. -/
def travelCovered : LogisticItem → (isPatientTransport : Bool) → Bool
  | .travelExceptPatients, p => !p
  | .travel, _ => true
  | _, _ => false

/-- Source: DL 23/2019 [decreto] art. 15 n.º 1 (vigor 2022-12-15). A travel expense is transferred
if some alínea covers it (each one stands alone, see Findings). -/
def travelExpenseTransferred (isPatientTransport : Bool) : Bool :=
  travelCovered .travelExceptPatients isPatientTransport || travelCovered .travel isPatientTransport

/-- Finding that depends on the reading: if each alínea stands alone, f) covers the patient
transport that e) excludes. If the exception in e) prevails over f), there is no defect. -/
theorem patient_transport_transferred_via_f :
    travelCovered .travelExceptPatients true = false ∧ travelExpenseTransferred true = true := by decide

/-- Under the same reading, f) alone decides every case and e) adds nothing. -/
theorem e_adds_nothing (p : Bool) : travelExpenseTransferred p = travelCovered .travel p := by
  cases p <;> rfl

/-- Source: DL 23/2019 [decreto] art. 15 n.º 2 (vigor 2022-12-15). Annual gardening grant: 0,50 € per m² of
uncovered area, unless the space is part of public space or under contract. -/
def gardeningGrant (uncoveredM2 : Nat) (inPublicSpace underContract : Bool) : Cents :=
  if inPublicSpace || underContract then 0 else 50 * (uncoveredM2 : Int)

/-- Source: DL 23/2019 [decreto] art. 15 n.º 4 (vigor 2022-12-15). Annual revision by the last INE annual inflation
rate (milli-percent), exact in units of 10⁻⁵ cent. -/
def revisedLogisticsFunding (previous : Cents) (inflation : Rate) : Int := previous * (100000 + inflation)

/-- Source: DL 23/2019 [decreto] art. 15 n.º 4 (vigor 2022-12-15). Base amount: as a rule, the Ministry of Health's
spending in the year before the transfer; otherwise the amount fixed by despacho. -/
def baseLogisticsFunding (generalRule : Bool) (ministrySpendingPrevYear despachoAmount : Cents) : Cents :=
  if generalRule then ministrySpendingPrevYear else despachoAmount

/-- With non-negative inflation the revision never lowers the funding. -/
theorem revision_monotone (p : Cents) (i : Rate) (hp : 0 ≤ p) (hi : 0 ≤ i) :
    p * 100000 ≤ revisedLogisticsFunding p i := by
  unfold revisedLogisticsFunding
  unfold Cents Rate at *
  have : 0 ≤ p * i := Int.mul_nonneg hp hi
  rw [Int.mul_add]; omega

/-- Source: DL 23/2019 [decreto] art. 15 n.º 7 (vigor 2022-12-15). Ownership of existing vehicles and of those
acquired with EU funds passes with the al. e) competence. -/
def vehicleOwnershipTransfers (eTransferred existing euFunded : Bool) : Bool :=
  eTransferred && (existing || euFunded)

/-- Source: DL 23/2019 [decreto] art. 15 n.º 8 (vigor 2022-12-15). Health professionals may drive municipal (or
to-be-transferred) vehicles whenever the municipality lacks enough drivers. -/
def healthProfessionalMayDrive (municipalOrTransferredVehicle insufficientDrivers : Bool) : Bool :=
  municipalOrTransferredVehicle && insufficientDrivers

/-- Source: DL 23/2019 [decreto] art. 15 n.º 9 (vigor 2022-12-15). Deadline for the vehicle-ratio portaria. -/
def vehicleRatioDeadline : Date := ⟨2023, 3, 31⟩

/-- Source: DL 23/2019 [decreto] art. 15 n.º 9 (vigor 2022-12-15) and n.º 10. The portaria is lawful only if it
follows the binding ANMP opinion; on time if issued by 31 March 2023. -/
def vehicleRatioPortariaOk (conformsToAnmpOpinion : Bool) (issued : Date) : Bool × Bool :=
  (conformsToAnmpOpinion, decide (issued ≤ vehicleRatioDeadline))

/-! ## Art. 16 — prevention programmes -/

/-- Source: DL 23/2019 [decreto] art. 16 n.º 3 (vigor 1900-01-01). A contract-programme is possible only within a
DGS priority programme on prevention/promotion, with contents approved by DGS after hearing ANMP. -/
def preventionContractAllowed (dgsPriorityProgramme dgsApproved anmpHeard : Bool) : Bool :=
  dgsPriorityProgramme && dgsApproved && anmpHeard

/-- Source: DL 23/2019 [decreto] art. 16 n.º 4 (vigor 1900-01-01). The pot: 1 % of the soft-drinks tax revenue
(art. 87.º-A CIEC), in units of 10⁻⁵ cent. -/
def preventionPot (softDrinksTaxRevenue : Cents) : Int := softDrinksTaxRevenue * 1000

/-- Source: DL 23/2019 [decreto] art. 16 n.º 4 (vigor 1900-01-01). State funding of a contract: from the remaining
pot, up to 50 % of its total expense (units of 10⁻⁵ cent). -/
def stateFunding (potRemaining : Int) (totalExpense : Cents) : Int :=
  min (max potRemaining 0) (totalExpense * 50000)

/-- Source: DL 23/2019 [decreto] art. 16 n.º 4 (vigor 1900-01-01). The rest is financed by the municipalities or
other institutions (units of 10⁻⁵ cent). -/
def municipalFunding (potRemaining : Int) (totalExpense : Cents) : Int :=
  totalExpense * 100000 - stateFunding potRemaining totalExpense

/-- The non-state share is never below half; it is exactly half only when the pot covers half the expense. -/
theorem municipal_share_at_least_half (pot : Int) (e : Cents) (he : 0 ≤ e) :
    e * 50000 ≤ municipalFunding pot e ∧
    (e * 50000 ≤ pot → municipalFunding pot e = e * 50000) := by
  unfold municipalFunding stateFunding
  unfold Cents at *
  constructor
  · have := Int.min_le_right (max pot 0) (e * 50000); omega
  · intro h
    have h0 : max pot 0 = pot := Int.max_eq_left (by omega)
    rw [h0, Int.min_eq_right h]; omega

/-! ## Art. 18 — transition of workers -/

/-- Source: DL 23/2019 [decreto] art. 18 n.º 1 (vigor 2023-11-08) and n.º 13. Who transits to the municipal staff
map: public-employment assistentes operacionais of an ARS map working in ACES/DICAD units, or CT assistentes
operacionais in ACES or health centres of a ULS. -/
def workerTransits (publicBond inArsMap assistenteOperacional worksInAcesOrDicad : Bool)
    (labourCodeContract inUlsAcesOrCentre : Bool) : Bool :=
  assistenteOperacional &&
    ((publicBond && inArsMap && worksInAcesOrDicad) || (labourCodeContract && inUlsAcesOrCentre))

/-- Source: DL 23/2019 [decreto] art. 18 n.º 4 (vigor 2023-11-08). The transition takes effect on publication of
the homologated nominal list in the 2.ª série. -/
def transitionEffective (listPublished : Option Date) (t : Date) : Bool :=
  match listPublished with
  | some p => decide (p ≤ t)
  | none => false

/-- Source: DL 23/2019 [decreto] art. 18 n.º 7 (vigor 2023-11-08). Individual files delivered within 90 days of
the publication. -/
def filesDeadline (listPublished : Date) : Date := listPublished.addDays 90

/-- Source: DL 23/2019 [decreto] art. 18 n.º 9 (vigor 2023-11-08). Annual revision of the staff transfer by the
public pay variation (milli-percent), exact in units of 10⁻⁵ cent. -/
def revisedStaffTransfer (previous : Cents) (payVariation : Rate) : Int := previous * (100000 + payVariation)

/-- Source: DL 23/2019 [decreto] art. 18 n.º 11 (vigor 2023-11-08). The ADSE/SNS regime of the direct central
administration applies to transited workers, their replacements and new recruits within the ratios. -/
def adseRegimeApplies (transited replacementOfTransited newRecruitWithinRatios : Bool) : Bool :=
  transited || replacementOfTransited || newRecruitWithinRatios

/-- Same day and month one year later (local helper for "12 meses"). -/
def oneYearAfter (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Source: DL 23/2019 [decreto] art. 18 n.º 12 (vigor 2023-11-08). The regime extends to recruiting for a post of
an eligible worker who left definitively in the 12 months before the auto of transfer. -/
def replacementCovered (wouldHaveTransited definitiveCessation : Bool) (cessation autoDate : Date) : Bool :=
  wouldHaveTransited && definitiveCessation &&
    decide (cessation < autoDate) && decide (autoDate ≤ oneYearAfter cessation)

/-! ## Art. 24 — ACES internal rules -/

/-- Source: DL 23/2019 [decreto] art. 24 (vigor 1900-01-01). ACES adapt their internal rules within 90 days of the
act's entry into force (a parameter: not in the DB text). -/
def acesRulesDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-! ## Art. 25 — 2019 and 2020 financial resources -/

/-- Source: DL 23/2019 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Project of map sent within 15 calendar days. -/
def projectDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 15

/-- Source: DL 23/2019 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Câmara pronouncement within 30 calendar days of
receipt. -/
def pronouncementDeadline (receipt : Date) : Date := receipt.addDays 30

/-- Source: DL 23/2019 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Without pronouncement the câmara is presumed to
agree with the project. -/
def presumedAgreement (pronouncedInTime : Bool) : Bool := !pronouncedInTime

/-- Source: DL 23/2019 [decreto] art. 25 n.º 3 (vigor 1900-01-01). 2019 map published within 45 calendar days. -/
def despachoDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 45

/-- Source: DL 23/2019 [decreto] art. 25 n.º 5 (vigor 1900-01-01). 2020 map published by 30 May 2019. -/
def map2020Deadline : Date := ⟨2019, 5, 30⟩

/-- Counted in days after entry into force (receipt on day `r`): the pronouncement period ends after the despacho
deadline exactly when the project was received after the 15th day; received on day 15, both end on day 45. -/
theorem pronouncement_ends_after_despacho_iff_late (r : Nat) :
    r + 30 > 45 ↔ r > 15 := by omega

/-! ## Art. 27 — transitional provisions -/

/-- Source: DL 23/2019 [decreto] art. 27 n.º 2 (vigor 1900-01-01). A logistics/maintenance contract with the ARS that
does not allow assignment per municipality stays (with the ARS) in force until its term. -/
def arsContractKeptUntilTerm (assignable : Bool) (termEnd t : Date) : Bool :=
  !assignable && decide (t ≤ termEnd)

/-- Source: DL 23/2019 [decreto] art. 27 n.º 2 (vigor 1900-01-01). A non-assignable contract cannot be renewed,
whatever its own renewal clause. -/
def arsContractRenewable (assignable ownRenewalClause : Bool) : Bool := assignable && ownRenewalClause

/-- Source: DL 23/2019 [decreto] art. 27 n.º 3 (vigor 1900-01-01) and n.º 4. Delegation contracts and execution
agreements stay in force until, and lapse on, the date the municipality assumes the competences. -/
def delegationInForce (assumption : Option Date) (t : Date) : Bool :=
  match assumption with
  | some a => decide (t < a)
  | none => true

/-- Source: DL 23/2019 [decreto] art. 27 n.º 5 (vigor 1900-01-01) and n.º 6. Transfer for a service contract with
assistente-operacional content: its cost while it must be kept; if a public-employment contract is later justified,
its remuneration and charges, capped by the staffing allocation of n.º 7. -/
def serviceContractTransfer (mustKeep laterPublicContract : Bool)
    (serviceCost remunerationAndCharges allocationCap : Cents) : Cents :=
  if laterPublicContract then min remunerationAndCharges allocationCap
  else if mustKeep then serviceCost else 0

/-- Source: DL 23/2019 [decreto] art. 27 n.º 7 (vigor 1900-01-01). Deadline for the staffing-formula portaria. -/
def staffingPortariaDeadline : Date := ⟨2022, 12, 31⟩

/-! ## Art. 28 — effects -/

/-- Source: DL 23/2019 [decreto] art. 28 n.º 1 (vigor 1900-01-01). The act produces effects from 1 January 2019. -/
def effectsFrom : Date := ⟨2019, 1, 1⟩

/-- Source: DL 23/2019 [decreto] art. 28 n.º 2 (vigor 1900-01-01). All competences deemed transferred by this date. -/
def transferLimit : Date := ⟨2022, 3, 31⟩

/-- Source: DL 23/2019 [decreto] art. 28 n.º 1 (vigor 1900-01-01) and n.º 2. Competences held by a municipality at
`t`: from acceptance (not before 1 January 2019), and in any case from 31 March 2022. -/
def competencesTransferred (acceptance : Option Date) (t : Date) : Bool :=
  decide (transferLimit ≤ t) ||
    match acceptance with
    | some a => decide (effectsFrom ≤ t) && decide (a ≤ t)
    | none => false

/-- Source: DL 23/2019 [decreto] art. 28 n.º 3 (vigor 1900-01-01). Communication to DGAL that the 2021 competences
are not accepted: after deliberation of the deliberative organ, by 31 December 2020. -/
def optOut2021Valid (deliberated : Bool) (communicated : Date) : Bool :=
  deliberated && decide (communicated ≤ (⟨2020, 12, 31⟩ : Date))

/-- At the DB snapshot every municipality holds the competences, whatever it accepted or communicated. -/
theorem all_transferred_at_snapshot (a : Option Date) : competencesTransferred a snapshot = true := by
  have h : decide (transferLimit ≤ snapshot) = true := by decide
  unfold competencesTransferred; rw [h]; rfl

end Law.Acts.DL_23_2019.P007
