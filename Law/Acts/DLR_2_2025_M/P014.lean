import Law.Common

/-!
# DLR n.º 2/2025/M (Orçamento da Região Autónoma da Madeira para 2025), batch 014

Published in the Diário da República n.º 125/2025, Série I, of 2025-07-02 (header of every article in the DB).
Art. 128 (outside the batch, read from the DB): in force the day after publication, effects from 2025-01-01.

## Articles formalized
* 61: transitional incentive for recovering clinical activity at SESARAM (eligibility n.º 1, 7, 8; amount per
  hour/act/shift n.º 2-3; weekly rest n.º 4; not overtime n.º 5; non-cumulation n.º 6).
* 64: exceptional carry-over of holidays earned in 2022-2024 (and DLR 23/2023/M days) to the end of 2025.
* 65: service-acquisition ceilings (2024 + 2,75 %), approvals, dispensation, communication, scope and exclusions,
  consultancy decisions, nullity.
* 67: extraordinary price update (eligibility, strictly-necessary cap, 30-day portaria deadline).
* 70: integration of workers of restructured/extinct public entities (conditions, placement, credited positions).
* 72 and 117: SITEPR monthly upload and S3CP submission; 10 % freeze/retention on failure.
* 74: Madeira-island insularity subsidy = IAS 2025 + 30 %.
* 75: Porto Santo insularity subsidy 2025 update brackets.
* 88: criterion for identifying consultative bodies (duplication and inactivity over 18 months).
* 114: recovery proceedings after more than 90 days of non-payment; quarterly report.
* 115: consignment of revenue (no net increase of expenditure; 30 % of road-code fines to PSP investments).
* 116: use of consigned treasury balances, repaid by the end of 2025.
* 121: 2025 collections deposited by 2026-01-31.
* 123: public-works deadline-extension regime of DLR 6/2024/M art. 117 kept until 2025-12-31.
* 125: caution regime of DLR 30/2013/M extended to 2025-12-31; two-year release period for new requests.

## Modelling choices and readings
* Money in cents, rates in milli-percent, percentages compared by cross-multiplication (exact). Judgment facts,
  despachos and agreements are `Bool` inputs; amounts fixed by despacho (61 n.º 3), the IAS (74) and the 2016-2023
  subsidy values (75) are parameters. Working days are inputs.
* 61: the incentive is for production beyond the normal schedule, which includes the hours assigned by law to
  urgent activity (n.º 7), so such hours never earn it (`urgentHours_never_paid`). Only the fixation incentive of
  DLR 12/2020/M art. 11 may be cumulated (`only_fixation_incentive_cumulates`; that article read from the DB).
* 64: n.º 5 requires an agreement for every accumulation, so the extension needs `agreement`; the deadline is the
  later of the general deadline (parameter, Labour Code) and 2025-12-31, so it never shortens a period
  (`holidayDeadline_ge_general`). n.º 3 names "o dirigente máximo ... ou quem tenha poderes delegados", n.º 5 only the
  dirigente máximo: same agreement modelled once (noted).
* 65: n.º 2 covers contracts with the same object as one in force in 2024, n.º 3 those with a different object. n.º 1 excludes co-financed contracts, n.º 2 does not (noted). n.º 9 exempts from
  n.º 2, 3 and 5 but not from the n.º 1 global ceiling (`n9_still_under_global_cap`). n.º 9 b) cites art. 23 n.º 2 i),
  which in the DB lists tourist and cultural events: consistent. n.º 2 / n.º 3 split contracts by `sameObject`.
  n.º 4 gives the dispensation to the sector member; n.º 5 b) sends n.º 3 cases that breach n.º 1 to the finance
  member "para efeitos da dispensa prevista no número anterior". Read as lex specialis, in n.º 3 cases the
  dispensation needs the finance member (`dispensationSpecial`); read with n.º 4 alone the sector member suffices
  (`dispensationGeneral`). `dispensation_readings_differ` gives the case. A competence question with a coherent
  harmonising reading: noted, not a finding.
* 67 n.º 1: "celebrados em data anterior a 1 de janeiro de 2025 ou ... as propostas ... apresentadas em data anterior"
  reduces to the proposal date whenever the proposal precedes the contract (`priceUpdate_reduces_to_proposal`).
  Portaria due 30 days after entry into force (2025-08-02). n.º 2 "nos termos do artigo 65.º" left as a reference.
* 70 n.º 6: the points-per-position rule of the general regime is not in this article: a parameter.
* 72 n.º 4 / 117 n.º 4: each failure is a 10 % freeze or retention "consoante a situação"; whether failing both gives
  20 % is not said (`cumulative_reading_doubles`), noted. 72 n.º 4 b) also blocks HR/procurement files.
* 74: "valor do IAS ... acrescido da taxa ... fixada em 30 %" read as 130 % of the IAS 2025 (parameter). DLR 4/90/M
  is not in the DB, so the periodicity of the subsidy is not modelled.
* 75: "mantêm-se os valores ... com as seguintes atualizações: a) 15 % ..." can mean percentage points of the
  remuneration added to the 2016-2023 value (the scale of DLR 17/2015/M art. 56 n.º 6, read from the DB, is in
  percent of remuneration) or a percentage increase of that value. Both are given (`subsidyPoints`,
  `subsidyIncrease`; `insularity_readings_differ`). The rate falls with pay (`insularityRate_antitone`); under the
  points reading one cent more pay above 915 € always lowers pay + subsidy (`insularity_cliff_points`): ordinary
  bracket design, noted. Above 2 800 € no update.
* 88 n.º 2: a) and b) are joined by "e,": a body is identified only if it duplicates competences AND has been
  inactive more than 18 months; an inactive body without duplication is not identified by n.º 2
  (`inventory_readings_differ`), though n.º 3 still lets the Government act on any unjustified body. Noted.
* 115 n.º 2 refers to school own revenue "a que se refere o artigo 47.º"; art. 47 (DB) suspends school funds: a
  plausible reference, noted. n.º 3 "pode consignar 30 %" read as exactly 30 % when the option is used.
* 123: DLR 6/2024/M art. 117 n.º 1 (DB) ran the regime until 2024-12-31; with effects from 2025-01-01 there is no
  gap (`works_regime_continuous`). The substance of art. 117 is not re-encoded here (it belongs to that act).
* 125: contracts covered are those concluded by 2025-12-31 (art. 2 n.º 4 of DLR 30/2013/M, DB). The two-year
  period applies to requests from 2025-07-03 (n.º 3). For earlier requests the period depends on whether the
  identical change by DLR 6/2024/M art. 119 n.º 2-3 (DB) still applies after its budget year: one year (text of DLR
  30/2013/M art. 3) or two; `release_readings_differ` gives the window case. Noted.

## Findings
None.

## Left out
61 n.º 9 (prevalence over other norms and IRCT), 65 n.º 10-11 (who authorizes in regional companies; application
to the Assembly), 67 n.º 2 procedure, 70 n.º 7, 72 n.º 1-2, 5-7, 88 n.º 1, 3-4, 114 n.º 1, 115 n.º 4-5, 117 n.º 1-2
(duties or competences without a decidable condition beyond what is encoded).
-/

namespace Law.Acts.DLR_2_2025_M.P014

open Law

/-! ## Dates (art. 128, outside the batch) -/

/-- Source: DLR 2/2025/M [decreto] art. 128 (vigor 1900-01-01). Publication date (DR Série I of 2025-07-02). -/
def publication : Date := ⟨2025, 7, 2⟩

/-- Source: DLR 2/2025/M [decreto] art. 128 (vigor 1900-01-01). In force the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

/-- Source: DLR 2/2025/M [decreto] art. 128 (vigor 1900-01-01). Effects from 1 January 2025. -/
def effectsFrom : Date := ⟨2025, 1, 1⟩

theorem entryIntoForce_eq : entryIntoForce = ⟨2025, 7, 3⟩ := by decide +kernel

def endOf2025 : Date := ⟨2025, 12, 31⟩

/-! ## Article 61 — incentive for recovering clinical activity -/

inductive DoctorStatus
  /-- Integrated in the medical careers, in effective functions at SESARAM (any bond, any working regime). -/
  | careerDoctor
  /-- Intern placed at SESARAM in the last year of specialist training. -/
  | internLastYear
  /-- Intern placed at SESARAM who already holds the specialist degree. -/
  | internSpecialist
  /-- Intern in an earlier year. -/
  | internOther
  | other
  deriving DecidableEq, Repr

inductive OtherIncentive | none | fixationDLR12_2020Art11 | similarOrShortageArea
  deriving DecidableEq, Repr

structure ClinicalCase where
  status : DoctorStatus
  date : Date
  exceptionalAndJustified : Bool
  /-- Specialty proven to need recovery (identified by the joint despacho, n.º 3). -/
  specialtyNeedsRecovery : Bool
  /-- Units (hours, acts or shifts) of production performed beyond the normal schedule. -/
  unitsBeyondNormal : Nat
  /-- Units performed within the normal schedule, including hours assigned by law to urgent activity (n.º 7). -/
  unitsWithinNormal : Nat
  weeklyRestGuaranteed : Bool
  otherIncentive : OtherIncentive
  deriving Repr

/-- Source: DLR 2/2025/M [decreto] art. 61 n.º 1 e 8 (vigor 1900-01-01). Covered doctors: career doctors at SESARAM
and interns in the last year or already specialists. -/
def coveredDoctor : DoctorStatus → Bool
  | .careerDoctor | .internLastYear | .internSpecialist => true
  | _ => false

/-- Source: DLR 2/2025/M [decreto] art. 61 n.º 1, 4, 6 e 8 (vigor 1900-01-01). Eligibility: until 2025-12-31,
exceptional and justified, covered doctor, specialty needing recovery, weekly rest guaranteed, no cumulation with
similar incentives except DLR 12/2020/M art. 11. -/
def clinicalEligible (c : ClinicalCase) : Bool :=
  decide (c.date ≤ endOf2025) && c.exceptionalAndJustified && coveredDoctor c.status &&
  c.specialtyNeedsRecovery && c.weeklyRestGuaranteed && c.otherIncentive != .similarOrShortageArea

/-- Source: DLR 2/2025/M [decreto] art. 61 n.º 1, 2, 3 e 7 (vigor 1900-01-01). Amount: units beyond the normal
schedule (which includes legal urgent hours) times the amount per hour/act/shift fixed by joint despacho. -/
def clinicalIncentive (unitAmount : Cents) (c : ClinicalCase) : Cents :=
  if clinicalEligible c then (c.unitsBeyondNormal : Int) * unitAmount else 0

/-- Source: DLR 2/2025/M [decreto] art. 61 n.º 5 (vigor 1900-01-01). Production compensated by the incentive cannot
also be paid as overtime: overtime is due only on units not compensated by the incentive. -/
def overtimeUnits (c : ClinicalCase) : Nat := if clinicalEligible c then 0 else c.unitsBeyondNormal

/-- Work inside the normal schedule (including legal urgent hours) never changes the incentive. -/
theorem urgentHours_never_paid (a : Cents) (c : ClinicalCase) (k : Nat) :
    clinicalIncentive a { c with unitsWithinNormal := k } = clinicalIncentive a c := by
  simp [clinicalIncentive, clinicalEligible]

/-- Cumulation with the DLR 12/2020/M art. 11 fixation incentive keeps eligibility; a similar incentive removes it. -/
theorem only_fixation_incentive_cumulates (c : ClinicalCase) :
    clinicalEligible { c with otherIncentive := .fixationDLR12_2020Art11 } =
      clinicalEligible { c with otherIncentive := .none } ∧
    clinicalEligible { c with otherIncentive := .similarOrShortageArea } = false := by
  constructor
  · simp only [clinicalEligible]; rfl
  · simp only [clinicalEligible]
    cases decide (c.date ≤ endOf2025) <;> cases c.exceptionalAndJustified <;> cases coveredDoctor c.status <;>
      cases c.specialtyNeedsRecovery <;> cases c.weeklyRestGuaranteed <;> rfl

/-! ## Article 64 — holidays earned in 2022-2024 -/

def laterDate (a b : Date) : Date := if a ≤ b then b else a

/-- Source: DLR 2/2025/M [decreto] art. 64 n.º 1, 2, 3 e 5 (vigor 1900-01-01). Holidays earned in 2022, 2023 or
2024 may, by agreement between the top manager and the worker, be taken until the end of 2025 (including the Labour
Code art. 239 n.º 2 and 244 n.º 3 cases); otherwise the general deadline applies. -/
def holidayDeadline (earnedYear : Nat) (agreement : Bool) (general : Date) : Date :=
  if agreement && (earnedYear == 2022 || earnedYear == 2023 || earnedYear == 2024) then laterDate general endOf2025
  else general

/-- Source: DLR 2/2025/M [decreto] art. 64 n.º 4 e 5 (vigor 1900-01-01). Holiday days recognised under DLR
23/2023/M may be taken during 2025, by agreement. -/
def recognisedDaysTakeable (agreement : Bool) (taken : Date) : Bool :=
  agreement && taken.y == 2025

theorem holidayDeadline_ge_general (y : Nat) (ag : Bool) (g : Date) : g ≤ holidayDeadline y ag g := by
  unfold holidayDeadline laterDate
  show g.key ≤ _
  split
  · split
    · assumption
    · exact Nat.le_refl _
  · exact Nat.le_refl _

/-! ## Article 65 — service acquisition contracts -/

structure SvcScope where
  /-- n.º 7 a)-e): the contracting entity is in scope. -/
  inScope : Bool
  /-- n.º 8 a)-l). -/
  excludedN8 : Bool
  /-- n.º 9 a)-b). -/
  excludedN9 : Bool
  deriving Repr

/-- Source: DLR 2/2025/M [decreto] art. 65 n.º 7 e 8 (vigor 1900-01-01). n.º 1-6 apply to in-scope entities
unless excluded by n.º 8. -/
def appliesN1to6 (s : SvcScope) : Bool := s.inScope && !s.excludedN8

/-- Source: DLR 2/2025/M [decreto] art. 65 n.º 9 (vigor 1900-01-01). n.º 2, 3 and 5 also do not apply to n.º 9
contracts. -/
def appliesN235 (s : SvcScope) : Bool := appliesN1to6 s && !s.excludedN9

structure SvcAct where
  /-- Global charges (co-financed contracts excluded) in 2025 and paid in 2024 (n.º 1). -/
  global2025 : Cents
  global2024 : Cents
  /-- Same object as a contract in force in 2024 (n.º 2) or different object (n.º 3). -/
  sameObject : Bool
  /-- n.º 2: amounts paid in 2025 and in 2024 for the renewed/identical-object contracts, globally. -/
  value2025 : Cents
  value2024 : Cents
  /-- n.º 3: prior authorization of the sector member, with the compensation for n.º 1 indicated. -/
  n3Authorized : Bool
  compensationIndicated : Bool
  /-- n.º 4: exceptional situation, prior justification by the top manager. -/
  justified : Bool
  sectorDispensation : Bool
  financeDispensation : Bool
  /-- n.º 12: studies, opinions, projects, consultancy or other specialised work, contracted to the private sector. -/
  studyOrConsultancy : Bool
  decidedByTopManager : Bool
  exceptionalJustified : Bool
  deriving Repr

/-- Source: DLR 2/2025/M [decreto] art. 65 n.º 1 (vigor 1900-01-01). Global charges ≤ 2024 + 2,75 %. -/
def globalCapOk (a : SvcAct) : Bool := decide (a.global2025 * 10000 ≤ a.global2024 * 10275)

/-- Source: DLR 2/2025/M [decreto] art. 65 n.º 2 (vigor 1900-01-01). Renewed or identical-object contracts:
amounts paid ≤ 2024 + 2,75 %. -/
def n2CapOk (a : SvcAct) : Bool := decide (a.value2025 * 10000 ≤ a.value2024 * 10275)

/-- Source: DLR 2/2025/M [decreto] art. 65 n.º 4 (vigor 1900-01-01). Dispensation of n.º 1-2 by the sector member,
reading n.º 4 alone. -/
def dispensationGeneral (a : SvcAct) : Bool := a.justified && a.sectorDispensation

/-- Source: DLR 2/2025/M [decreto] art. 65 n.º 4 e 5 (vigor 1900-01-01). Lex specialis reading: for an n.º 3
contract that does not assure n.º 1, the dispensation goes through the finance member (n.º 5 b)). -/
def dispensationSpecial (a : SvcAct) : Bool :=
  a.justified && (if !a.sameObject && !globalCapOk a then a.financeDispensation else a.sectorDispensation)

/-- Source: DLR 2/2025/M [decreto] art. 65 n.º 1 a 5, 12 e 13 (vigor 1900-01-01). Valid (not null) act, given one
reading of the dispensation. -/
def svcActValid (disp : SvcAct → Bool) (s : SvcScope) (a : SvcAct) : Bool :=
  (!appliesN1to6 s || disp a || globalCapOk a) &&
  (!appliesN235 s || !a.sameObject || disp a || n2CapOk a) &&
  (!appliesN235 s || a.sameObject || (a.n3Authorized && a.compensationIndicated)) &&
  (!a.studyOrConsultancy || (a.decidedByTopManager && a.exceptionalJustified))

/-- An n.º 9 contract escapes n.º 2, 3, 5 but is still null if the global ceiling is broken without dispensation. -/
theorem n9_still_under_global_cap (d : SvcAct → Bool) (s : SvcScope) (a : SvcAct) (h : appliesN1to6 s = true)
    (hd : d a = false) (hg : globalCapOk a = false) : svcActValid d s a = false := by
  simp [svcActValid, h, hd, hg]

/-- A new different-object contract breaking the global ceiling, dispensed by the sector member only: valid when
n.º 4 is read alone, null under the n.º 5 b) reading. -/
theorem dispensation_readings_differ :
    let s : SvcScope := ⟨true, false, false⟩
    let a : SvcAct := ⟨110, 100, false, 0, 0, true, true, true, true, false, false, false, false⟩
    svcActValid dispensationGeneral s a = true ∧ svcActValid dispensationSpecial s a = false := by decide

inductive SectorDecision | approve | unfavourable | forwardToFinance
  deriving DecidableEq, Repr

/-- Source: DLR 2/2025/M [decreto] art. 65 n.º 5 (vigor 1900-01-01). In n.º 3 cases where n.º 1 is not assured the
sector member must issue an unfavourable despacho or forward to the finance member. -/
def sectorDecisionAllowed (n1Assured : Bool) : SectorDecision → Bool
  | .approve => n1Assured
  | _ => true

/-- Source: DLR 2/2025/M [decreto] art. 65 n.º 6 (vigor 1900-01-01). Acquisitions (except those forwarded under
n.º 5 b)) are communicated in the first 15 working days of the month after the one they concern (months as absolute
indices, working day of the month as input). -/
def communicationTimely (forwardedN5b : Bool) (acqMonth commMonth workingDayOfMonth : Nat) : Bool :=
  forwardedN5b || (commMonth == acqMonth + 1 && 1 ≤ workingDayOfMonth && workingDayOfMonth ≤ 15)

/-! ## Article 67 — extraordinary price update -/

inductive ServiceKind | cleaning | securityHuman | maintenance | canteen | other
  deriving DecidableEq, Repr

structure PriceUpdateCase where
  kind : ServiceKind
  multiannual : Bool
  concluded : Date
  proposal : Date
  /-- Labour component indexed to the RMMG proven to be the determining factor of the price. -/
  rmmgLabourDetermining : Bool
  /-- Impacted by the regional decree updating the RMMG. -/
  impactedByRmmgUpdate : Bool
  deriving Repr

def cutoff2025 : Date := ⟨2025, 1, 1⟩

/-- Source: DLR 2/2025/M [decreto] art. 67 n.º 1 (vigor 1900-01-01). Eligibility: covered multiannual service,
concluded before 2025-01-01 or based on a proposal submitted before that date, RMMG labour determining and
impacted. -/
def priceUpdateEligible (c : PriceUpdateCase) : Bool :=
  c.kind != .other && c.multiannual &&
  (decide (c.concluded < cutoff2025) || decide (c.proposal < cutoff2025)) &&
  c.rmmgLabourDetermining && c.impactedByRmmgUpdate

/-- Source: DLR 2/2025/M [decreto] art. 67 n.º 1 (vigor 1900-01-01). The update is admitted only to the extent
strictly necessary to restore the value of the contracted services. -/
def priceUpdateOk (c : PriceUpdateCase) (oldPrice newPrice strictlyNecessary : Cents) : Bool :=
  priceUpdateEligible c && decide (newPrice - oldPrice ≤ strictlyNecessary)

/-- Source: DLR 2/2025/M [decreto] art. 67 n.º 2 (vigor 1900-01-01). Portaria due within 30 days of entry into
force. -/
def priceUpdatePortariaDeadline : Date := entryIntoForce.addDays 30

theorem priceUpdatePortariaDeadline_eq : priceUpdatePortariaDeadline = ⟨2025, 8, 2⟩ := by decide +kernel

/-- When the proposal precedes the contract, the date condition is just "proposal before 2025". -/
theorem priceUpdate_reduces_to_proposal (c : PriceUpdateCase) (h : c.proposal ≤ c.concluded) :
    priceUpdateEligible c = priceUpdateEligible { c with concluded := c.proposal } := by
  have h' : c.proposal.key ≤ c.concluded.key := h
  simp only [priceUpdateEligible]
  by_cases hc : c.concluded < cutoff2025
  · have hp : c.proposal < cutoff2025 := by
      show c.proposal.key < cutoff2025.key
      have : c.concluded.key < cutoff2025.key := hc
      omega
    simp [hc, hp]
  · simp [hc]

/-! ## Article 70 — integration of workers of restructured public entities -/

structure IntegrationFacts where
  restructuringOrExtinction : Bool
  /-- Already in the regional public administration universe on 2011-12-31. -/
  inRegionalAPOn20111231 : Bool
  jointDespacho : Bool
  workerAcceptsExpressly : Bool
  /-- n.º 5: despacho fully grounded and published in the JORAM. -/
  despachoGroundedAndPublished : Bool
  deriving Repr

/-- Source: DLR 2/2025/M [decreto] art. 70 n.º 1, 2 e 5 (vigor 1900-01-01). Conditions of integration. -/
def integrationAllowed (f : IntegrationFacts) : Bool :=
  f.restructuringOrExtinction && f.inRegionalAPOn20111231 && f.jointDespacho && f.workerAcceptsExpressly &&
  f.despachoGroundedAndPublished

inductive Placement
  | equivalentLevel (level : Nat)
  | virtualLevel
  | concursalMinimum
  deriving DecidableEq, Repr

/-- Source: DLR 2/2025/M [decreto] art. 70 n.º 3 e 4 (vigor 1900-01-01). TRU level equivalent to the base pay;
failing that, a virtual level, unless the origin pay is below the minimum concursal placement, which then applies. -/
def placement (equivalent : Option Nat) (originPay concursalMinimumPay : Cents) : Placement :=
  match equivalent with
  | some l => .equivalentLevel l
  | none => if originPay < concursalMinimumPay then .concursalMinimum else .virtualLevel

/-- Source: DLR 2/2025/M [decreto] art. 70 n.º 6 (vigor 1900-01-01). One point per complete year of service in the
entity; credited towards mandatory changes up to 2 positions (`pointsPerPosition` is a parameter). -/
def creditedPositions (completeYears pointsPerPosition : Nat) : Nat :=
  min (completeYears / pointsPerPosition) 2

theorem creditedPositions_le_two (y p : Nat) : creditedPositions y p ≤ 2 := Nat.min_le_right _ _

/-! ## Articles 72 and 117 — information duties -/

inductive FundingSituation | ownAppropriations | transfersFromBudget
  deriving DecidableEq, Repr

structure Sanction where
  /-- 10 % frozen (own appropriations) or retained (transfers), in 10⁻⁵ cent. -/
  frozenScaled : Int
  retainedScaled : Int
  /-- 72 n.º 4 b): HR and procurement files not processed by the finance department. -/
  filesBlocked : Bool
  deriving DecidableEq, Repr

def tenPercent (situation : FundingSituation) (base : Cents) : Int × Int :=
  match situation with
  | .ownAppropriations => (scaled base 10000, 0)
  | .transfersFromBudget => (0, scaled base 10000)

/-- Source: DLR 2/2025/M [decreto] art. 72 n.º 3, 4 e 7 (vigor 1900-01-01). Monthly SITEPR upload (public companies
included); failure freezes 10 % of appropriations or retains 10 % of transfers in the following month(s), and blocks
HR/procurement files. -/
def sitepSanction (uploadedThisMonth : Bool) (situation : FundingSituation) (base : Cents) : Sanction :=
  if uploadedThisMonth then ⟨0, 0, false⟩
  else ⟨(tenPercent situation base).1, (tenPercent situation base).2, true⟩

/-- Source: DLR 2/2025/M [decreto] art. 117 n.º 3 e 4 (vigor 1900-01-01). Failure to submit the financial
statements in the S3CP freezes 10 % of appropriations or retains 10 % of transfers. -/
def s3cpSanction (submitted : Bool) (situation : FundingSituation) (base : Cents) : Sanction :=
  if submitted then ⟨0, 0, false⟩
  else ⟨(tenPercent situation base).1, (tenPercent situation base).2, false⟩

/-- If the two 10 % sanctions are cumulated, an entity failing both duties loses 20 % of its appropriations. -/
theorem cumulative_reading_doubles (base : Cents) :
    (sitepSanction false .ownAppropriations base).frozenScaled +
      (s3cpSanction false .ownAppropriations base).frozenScaled = scaled base 20000 := by
  simp [sitepSanction, s3cpSanction, tenPercent, scaled]; omega

/-! ## Article 74 — Madeira-island insularity subsidy -/

/-- Source: DLR 2/2025/M [decreto] art. 74 (vigor 1900-01-01). Subsidy updated to the IAS 2025 plus the 30 %
insularity-overcost rate (10⁻⁵ cent; `ias2025` is a parameter). -/
def madeiraInsularitySubsidy (ias2025 : Cents) : Int := scaled ias2025 130000

/-! ## Article 75 — Porto Santo insularity subsidy -/

/-- Source: DLR 2/2025/M [decreto] art. 75 n.º 1 (vigor 1900-01-01). 2025 update rate by remuneration: 15 % up to
915 €, 12,5 % up to 1 020 €, 10 % up to 1 400 €, 7,5 % up to 1 900 €, 5 % up to 2 800 €, none above. -/
def insularityRate (rem : Cents) : Rate :=
  if rem ≤ 91500 then 15000
  else if rem ≤ 102000 then 12500
  else if rem ≤ 140000 then 10000
  else if rem ≤ 190000 then 7500
  else if rem ≤ 280000 then 5000
  else 0

/-- Source: DLR 2/2025/M [decreto] art. 75 n.º 1 e 2 (vigor 1900-01-01). Points reading: the 2016-2023 value plus
the bracket rate applied to the remuneration (10⁻⁵ cent), for covered workers (incl. mobility or cedência). -/
def subsidyPoints (covered : Bool) (prior rem : Cents) : Int :=
  if covered then prior * 100000 + rem * insularityRate rem else 0

/-- Source: DLR 2/2025/M [decreto] art. 75 n.º 1 e 2 (vigor 1900-01-01). Increase reading: the 2016-2023 value
increased by the bracket rate (10⁻⁵ cent). -/
def subsidyIncrease (covered : Bool) (prior rem : Cents) : Int :=
  if covered then prior * (100000 + insularityRate rem) else 0

theorem insularityRate_antitone (a b : Cents) (h : a ≤ b) : insularityRate b ≤ insularityRate a := by
  unfold insularityRate
  unfold Cents Rate at *
  repeat' split
  all_goals omega

/-- With a 100 € prior subsidy and 900 € pay the two readings give 235 € and 115 €. -/
theorem insularity_readings_differ :
    subsidyPoints true 10000 90000 = 235 * 100 * 100000 ∧
    subsidyIncrease true 10000 90000 = 115 * 100 * 100000 := by decide

/-- Points reading: whatever the prior value, earning 915,01 € leaves less (pay + subsidy) than earning 915 €. -/
theorem insularity_cliff_points (prior : Cents) :
    91501 * 100000 + subsidyPoints true prior 91501 < 91500 * 100000 + subsidyPoints true prior 91500 := by
  simp [subsidyPoints, insularityRate]; omega

/-! ## Article 88 — consultative bodies -/

/-- Source: DLR 2/2025/M [decreto] art. 88 n.º 2 (vigor 1900-01-01). A consultative body is identified when it
duplicates or overlaps competences and has been inactive for more than 18 months (literal "e,"). -/
def bodyIdentified (duplication : Bool) (inactiveMonths : Nat) : Bool :=
  duplication && decide (18 < inactiveMonths)

/-- Disjunctive alternative, for comparison only. -/
def bodyIdentifiedOr (duplication : Bool) (inactiveMonths : Nat) : Bool :=
  duplication || decide (18 < inactiveMonths)

/-- A body inactive for 24 months without duplication is identified only under the disjunctive reading; exactly 18
months of inactivity never suffices. -/
theorem inventory_readings_differ :
    bodyIdentified false 24 = false ∧ bodyIdentifiedOr false 24 = true ∧
    ∀ d, bodyIdentified d 18 = false := by
  refine ⟨rfl, rfl, ?_⟩
  intro d; cases d <;> rfl

/-! ## Article 114 — rents of regional leases and concessions -/

/-- Source: DLR 2/2025/M [decreto] art. 114 n.º 2 (vigor 1900-01-01). Proceedings must be started when payment is
more than 90 days overdue without a voluntary settlement agreement. -/
def mustStartRecovery (daysOverdue : Nat) (settlementAgreement : Bool) : Bool :=
  decide (90 < daysOverdue) && !settlementAgreement

/-- Source: DLR 2/2025/M [decreto] art. 114 n.º 3 (vigor 1900-01-01). Quarterly report to the Património
department. -/
def rentReportsPerYear : Nat := 4

/-! ## Article 115 — consignment of revenue -/

/-- Source: DLR 2/2025/M [decreto] art. 115 n.º 1 (vigor 1900-01-01). Consignment allowed by joint despacho only if
it causes no net increase of expenditure. -/
def consignmentAllowed (jointDespacho : Bool) (netExpenditureIncrease : Cents) : Bool :=
  jointDespacho && decide (netExpenditureIncrease ≤ 0)

/-- Source: DLR 2/2025/M [decreto] art. 115 n.º 3 (vigor 1900-01-01). 30 % of road-code fines collected in the
Region may be consigned to PSP acquisitions and investments (10⁻⁵ cent). -/
def pspConsignment (used : Bool) (finesCollected : Cents) : Int :=
  if used then scaled finesCollected 30000 else 0

/-! ## Article 116 — treasury balances -/

/-- Source: DLR 2/2025/M [decreto] art. 116 (vigor 1900-01-01). Consigned balances may be used for public interest,
without delaying funds owed to third parties, if repaid by the end of 2025. -/
def consignedBalanceUseOk (publicInterest noDelayToThirdParties : Bool) (repaid : Option Date) : Bool :=
  publicInterest && noDelayToThirdParties &&
  match repaid with
  | some d => decide (d ≤ endOf2025)
  | none => false

/-! ## Article 121 — collections -/

/-- Source: DLR 2/2025/M [decreto] art. 121 (vigor 1900-01-01). Revenue from 2025 collections deposited by
2026-01-31 may be counted as of 2025-12-31. -/
def mayCountAs2025 (collected deposited : Date) : Bool :=
  collected.y == 2025 && decide (deposited ≤ (⟨2026, 1, 31⟩ : Date))

/-! ## Article 123 — public-works deadline-extension regime -/

/-- Source: DLR 6/2024/M [decreto] art. 117 n.º 1 (vigor 1900-01-01). The regime was instituted until 2024-12-31. -/
def worksRegimeEnd2024 : Date := ⟨2024, 12, 31⟩

/-- Source: DLR 2/2025/M [decreto] art. 123 (vigor 1900-01-01). The regime of DLR 6/2024/M art. 117 is kept in force
in the Region until 2025-12-31. -/
def worksRegimeInForce (d : Date) : Bool := decide (d ≤ endOf2025)

/-- With effects from 2025-01-01 the extension starts the day after the 2024 end date: no gap. -/
theorem works_regime_continuous :
    worksRegimeEnd2024.addDays 1 = effectsFrom ∧ worksRegimeInForce effectsFrom = true := by decide +kernel

/-! ## Article 125 — caution regime of DLR 30/2013/M -/

/-- Source: DLR 30/2013/M [decreto] art. 2 n.º 4 (vigor 2013-12-10). Original regime: contracts concluded by
2016-12-31. -/
def cautionRegimeEnd2013 : Date := ⟨2016, 12, 31⟩

/-- Source: DLR 2/2025/M [decreto] art. 125 n.º 1 (vigor 1900-01-01). Regime extended to contracts concluded by
2025-12-31. -/
def cautionContractCovered (concluded : Date) : Bool := decide (concluded ≤ endOf2025)

/-- Source: DLR 30/2013/M [decreto] art. 3 n.º 1, 4 e 5 (vigor 2013-12-10). Release after one year. -/
def releasePeriod2013 : Nat := 1

/-- Source: DLR 2/2025/M [decreto] art. 125 n.º 2 e 3 (vigor 1900-01-01). Two years for requests filed from entry
into force; before that, `earlier` years (1 per the text of DLR 30/2013/M, or 2 if the identical 2024 change still
applies). -/
def releasePeriodYears (earlier : Nat) (request : Date) : Nat :=
  if entryIntoForce ≤ request then 2 else earlier

/-- A caution release request is timely if the period, counted from reception (or service start), has elapsed. -/
def releaseTimely (earlier : Nat) (start request : Date) : Bool :=
  decide ((⟨start.y + releasePeriodYears earlier request, start.m, start.d⟩ : Date) ≤ request)

/-- Reception on 2024-03-01, request on 2025-05-01: timely if the earlier period is one year, not if it is two;
from 2025-07-03 both readings agree. -/
theorem release_readings_differ :
    releaseTimely releasePeriod2013 ⟨2024, 3, 1⟩ ⟨2025, 5, 1⟩ = true ∧
    releaseTimely 2 ⟨2024, 3, 1⟩ ⟨2025, 5, 1⟩ = false ∧
    ∀ s r, entryIntoForce ≤ r → releaseTimely releasePeriod2013 s r = releaseTimely 2 s r := by
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro s r h
  simp [releaseTimely, releasePeriodYears, h]

end Law.Acts.DLR_2_2025_M.P014
