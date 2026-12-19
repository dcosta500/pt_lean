import Law.Common

/-!
# Portaria 295-A/2018 (operational programmes of fruit and vegetable producer organisations), batch 007

## Articles formalized
* Art. 7: reference period (12 months, within the three years before the aid year), one justified change,
  EU-assistance ceiling computed on the VPC of the reference period, VPC substitutions of n.ºs 5-8
  (35 % loss → 85 % / 100 % of the previous value; insurance indemnities counted when paid).
* Art. 8: at least two of the six objectives a)-f); duration 3 to 5 years.
* Art. 9: majority of the votes of the producer members present.
* Art. 12: two or more environmental actions or ≥ 10 % of the expenditure; ≥ 80 % rule for agri-environment
  commitments counting as actions.
* Art. 13: prior proof for environmental actions 7.1-7.4 and the procedure deadlines (30 Apr, 20 Jun, 30 Jun,
  31 Aug).
* Art. 15: market withdrawals: free distribution unless a despacho sets other destinations; packaging + support
  ≤ 80 % of the average market price; EU assistance 50 % raised to 100 % within 5 % of the average volume.
* Art. 19: eligible harvest-insurance contracts (parcels, named risks with their numeric thresholds, other
  climatic risks by agreement).
* Art. 23: 30 % minimum loss under exclusive catastrophe cover; conditions for pest and disease indemnities.
* Art. 25: beneficiary obligations a)-n), with h) retention for min(fiscal amortisation, 10 years) and n.º 3.
* Art. 26: force-majeure notice within 30 working days of the occurrence.
* Art. 30-A: current-year amendments (fund +25 % / −40 %, art. 5 limit, at most three by 15 November except
  withdrawals and environmental/climate adaptation, decision within 30 working days and by 31 December, 60 % cap).
* Art. 30-B: next-year amendments (two per year, by 30 September, decision by 31 December or exceptionally
  20 January with expenses eligible from 1 January).
* Art. 31: mergers (three options, merged fund +50 % / −20 %, requests by 30 September, decision dates).
* Art. 32: annual execution periods; start by 31 January in the art. 30-B n.º 3 case.
* Art. 33: payment requests (15 February, late acceptance, n.º 4 evaluation report, n.º 5 unexecuted expenditure,
  n.º 9 missing elements).
* Art. 34: advances (January / May / September, ≤ 80 % of the amount initially approved, 110 % guarantee).
* Art. 35: partial payments (April / July / October, ≤ 80 % of the aid share of the executed expenditure).
* Art. 36: payment dates (15 October, proof by 30 April, partial payments by the last day of the third month).
* Art. 38: 3 % deviation trigger and the 1 %-per-day reduction of n.º 4.
* Art. 40: composition of the Working Group and the 10-working-day designation deadline.
* Art. 42: the communication deadlines.

## Modelling choices and readings
* Money in cents, percentages compared exactly by cross-multiplication (no rounding is stated).
* Working days depend on a holiday calendar the statute does not give: parameter `addWD : Date → Nat → Date`.
* Art. 7 n.º 1: a reference period is identified by its first day `s`; it covers `[s, s + 1 year)`, and must lie in
  `[1 Jan (Y−3), 1 Jan Y)` for aid year `Y`. The ceiling rate of n.º 3 is set elsewhere (art. 5): parameter.
* Art. 7 n.ºs 6-7: "redução do valor de um produto de, pelo menos, 35 %" is measured against the value of the
  previous reference period; the result is in hundredths of a cent (85 % is not always a whole cent).
* Art. 9: "maioria de votos de membros produtores presentes" is read as more than half of the votes held by the
  producer members present (abstentions count against). A simple majority of votes cast is the other reading.
* Art. 12 n.º 2: each confirmed commitment type (organic, integrated production) counts as one action once the
  80 % threshold is met; the number of confirmed commitment types is an input.
* Art. 30-A n.º 4 lifts only the number limit of n.º 2; the 15 November date is kept for all requests.
* Art. 38 n.º 2: "desvio ... superior a 3 %" is measured against the aid established (ajuda apurada); the text
  does not say which base. Art. 38 n.º 4: the reduction is capped at 100 % (aid cannot become negative).
* Art. 40 n.º 7: publication date 2018-11-02 is taken from the DR header shown by the DB.

## Notes (not findings)
* `vpc_cliff`: art. 7 n.º 6 is not monotone: with a previous value of 100, a product worth 66 counts as 66,
  but one worth 65 (a 35 % loss) counts as 85. `vpc_adjust_never_lowers` shows the substitution never lowers VPC.
* `bands_incomparable`: the merger band of art. 31 n.º 1 b) (+50 % / −20 %) and the amendment band of art. 30-A
  (+25 % / −40 %) are not nested: a 30 % reduction is a valid amendment but not a valid merger.
* `late_merger_no_timely_request`: art. 31 n.º 2 sets the request deadline at 30 September of the merger year,
  so a merger completed after that date cannot file any of the requests of n.º 1 after the merger and on time.
  Not claimed as a finding: the request can arguably be filed while the merger is under way ("procedam a").
* Art. 30-A n.º 6 repeats the limits of n.º 1 b) and c) (redundant). Art. 31 n.º 4 speaks of "pedido de
  alteração" for merger requests (copied wording, harmless). Art. 25 n.º 3 lasts for the full amortisation period
  while h) stops at 10 years: different obligations, no conflict.
* Art. 7 n.º 4 and n.º 5 point to art. 10 of Portaria 169/2015 for the VPC computation; not reproduced here.

## Left out
* Judgment conditions ("devidamente justificadas", "circunstâncias excecionais", "fora do seu controlo") are
  `Bool` inputs. The content of the EU sanctions of art. 38 n.ºs 1-3 and of art. 13 n.º 1 (Reg. 1305/2013) is not
  in this act.
-/

namespace Law.Acts.Portaria_295_A_2018.P007

open Law

/-- `p` percent of `x` is at most `y`, exactly: `100·y ≥ p·x` is written `p·x ≤ 100·y`. -/
def pctLe (y : Int) (p : Int) (x : Int) : Prop := 100 * y ≤ p * x

instance (y p x : Int) : Decidable (pctLe y p x) := inferInstanceAs (Decidable (100 * y ≤ p * x))

/-! ## Art. 7 — reference period, ceiling, VPC -/

/-- Source: Portaria 295-A/2018 [decreto] art. 7 n.º 1 (vigor 2023-06-22). A 12-month reference period starting on
`s` is admissible for aid year `y` when it lies within the three years before `y`. -/
def refPeriodAdmissible (aidYear : Nat) (s : Date) : Prop :=
  (⟨aidYear - 3, 1, 1⟩ : Date) ≤ s ∧ (⟨s.y + 1, s.m, s.d⟩ : Date) ≤ ⟨aidYear, 1, 1⟩

instance (y : Nat) (s : Date) : Decidable (refPeriodAdmissible y s) := by
  unfold refPeriodAdmissible; infer_instance

/-- An admissible reference period starts in one of the years `Y−3`, `Y−2`, `Y−1`. -/
theorem refPeriod_start_year (y : Nat) (s : Date) (hm : 1 ≤ s.m ∧ s.m ≤ 12) (hd : 1 ≤ s.d ∧ s.d ≤ 31)
    (h : refPeriodAdmissible y s) : y - 3 ≤ s.y ∧ s.y + 1 ≤ y := by
  unfold refPeriodAdmissible at h
  obtain ⟨h1, h2⟩ := h
  have k1 : (y - 3) * 10000 + 1 * 100 + 1 ≤ s.y * 10000 + s.m * 100 + s.d := h1
  have k2 : (s.y + 1) * 10000 + s.m * 100 + s.d ≤ y * 10000 + 1 * 100 + 1 := h2
  constructor <;> omega

/-- Source: Portaria 295-A/2018 [decreto] art. 7 n.º 2 (vigor 2023-06-22). The reference period may be changed
during the programme only in justified and proven conditions, and only one change request is admitted. -/
def refChangeAllowed (justifiedAndProven : Bool) (priorChangeRequests : Nat) : Bool :=
  justifiedAndProven && priorChangeRequests == 0

/-- Source: Portaria 295-A/2018 [decreto] art. 7 n.º 3 (vigor 2023-06-22). The EU-assistance ceiling of each aid
year is computed on the VPC of the reference period (rate set elsewhere: parameter), in 10⁻⁵ cent. -/
def euCeiling (ceilingRate : Rate) (vpcRef : Cents) : Int := scaled vpcRef ceilingRate

/-- Source: Portaria 295-A/2018 [decreto] art. 7 n.º 5 (vigor 2023-06-22). If recognition was verified on the
value of marketable production (art. 10 n.º 9 / art. 11 of Portaria 169/2015), that value is the VPC. -/
def vpcBase (verifiedOnMarketable : Bool) (marketableValue computedVpc : Cents) : Cents :=
  if verifiedOnMarketable then marketableValue else computedVpc

/-- Inputs of the art. 7 n.ºs 6-7 product adjustment. -/
structure ProductLoss where
  prevValue : Int            -- value in the previous reference period (cents)
  curValue : Int             -- value in the current reference period
  qualifyingCause : Bool     -- natural disaster, adverse climatic event, plant disease or pest
  outsideOpControl : Bool    -- "por motivos alheios à responsabilidade e ao controlo"
  reasonsPresented : Bool    -- "devendo ... apresentar os respetivos motivos justificativos"
  demonstratedPrevention : Bool  -- n.º 7: not responsible, outside control, preventive measures taken
  deriving Repr

/-- n.º 6 trigger: reduction of at least 35 % of the previous value, for a qualifying cause. -/
def lossQualifies (p : ProductLoss) : Prop :=
  100 * (p.prevValue - p.curValue) ≥ 35 * p.prevValue ∧ p.qualifyingCause = true ∧
    p.outsideOpControl = true ∧ p.reasonsPresented = true

instance (p : ProductLoss) : Decidable (lossQualifies p) := by unfold lossQualifies; infer_instance

/-- Source: Portaria 295-A/2018 [decreto] art. 7 n.º 6 (vigor 2023-06-22). VPC of a product after a ≥ 35 % loss:
85 % of the previous value, in hundredths of a cent.
Source: Portaria 295-A/2018 [decreto] art. 7 n.º 7 (vigor 2023-06-22). 100 % when the OP demonstrates the loss was
outside its control and it took the necessary preventive measures. -/
def productVpcX100 (p : ProductLoss) : Int :=
  if lossQualifies p then
    (if p.demonstratedPrevention then 100 * p.prevValue else 85 * p.prevValue)
  else 100 * p.curValue

/-- The substitution never lowers the product's VPC (for non-negative values). -/
theorem vpc_adjust_never_lowers (p : ProductLoss) (h0 : 0 ≤ p.prevValue) :
    100 * p.curValue ≤ productVpcX100 p := by
  unfold productVpcX100 lossQualifies
  split
  · rename_i h; obtain ⟨h1, -⟩ := h
    split <;> omega
  · omega

/-- Cliff: a larger loss can give a larger VPC (66 → 66, but 65 → 85, with previous value 100). -/
theorem vpc_cliff :
    productVpcX100 ⟨100, 66, true, true, true, false⟩ = 6600 ∧
    productVpcX100 ⟨100, 65, true, true, true, false⟩ = 8500 := by decide

/-- Source: Portaria 295-A/2018 [decreto] art. 7 n.º 8 (vigor 2023-06-22). An insurance indemnity for a
production loss from a qualifying cause may be included in the VPC of the 12-month period in which it is paid. -/
def vpcWithIndemnity (vpc indemnity : Cents) (qualifyingCause paidInThisPeriod optedToInclude : Bool) : Cents :=
  if qualifyingCause && paidInThisPeriod && optedToInclude then vpc + indemnity else vpc

/-! ## Art. 8 — objectives and duration -/

/-- The objectives a)-f) of art. 8 n.º 1. -/
inductive Objective | planning | quality | commercial | promotion | environment | crisis
  deriving DecidableEq, Repr

/-- Source: Portaria 295-A/2018 [decreto] art. 8 n.º 1 (vigor 1900-01-01). At least two distinct objectives.
Source: Portaria 295-A/2018 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Duration of 3 to 5 years. -/
def programmeValid (objs : List Objective) (durationYears : Nat) : Bool :=
  objs.eraseDups.length ≥ 2 && 3 ≤ durationYears && durationYears ≤ 5

/-! ## Art. 9 — majority -/

/-- Source: Portaria 295-A/2018 [decreto] art. 9 (vigor 1900-01-01). Deliberations on operational programmes are
taken in general assembly by a majority of the votes of the producer members present. -/
def deliberationPasses (inGeneralAssembly : Bool) (votesFor votesOfProducersPresent : Nat) : Bool :=
  inGeneralAssembly && 2 * votesFor > votesOfProducersPresent

/-! ## Art. 12 — environmental actions -/

structure EnvProfile where
  envActions : Nat           -- environmental actions in the programme
  envExpense : Cents
  totalExpense : Cents
  members : Nat
  membersCommitted : Nat     -- members under the organic / integrated production commitments
  confirmedCommitmentTypes : Nat  -- commitment types confirmed by the competent entities (0, 1 or 2)
  deriving Repr

/-- Source: Portaria 295-A/2018 [decreto] art. 12 n.º 2 (vigor 1900-01-01). When ≥ 80 % of members are under the
commitments, each confirmed commitment counts as one environmental action. -/
def commitmentActions (e : EnvProfile) : Nat :=
  if 100 * e.membersCommitted ≥ 80 * e.members then e.confirmedCommitmentTypes else 0

/-- Source: Portaria 295-A/2018 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Two or more environmental actions, or
at least 10 % of the expenditure on them. -/
def envRequirementMet (e : EnvProfile) : Prop :=
  e.envActions + commitmentActions e ≥ 2 ∨ 100 * e.envExpense ≥ 10 * e.totalExpense

instance (e : EnvProfile) : Decidable (envRequirementMet e) := by unfold envRequirementMet; infer_instance

/-- With ≥ 80 % of members under both confirmed commitments, the programme needs no own environmental action and
no environmental expenditure. -/
theorem commitments_suffice (e : EnvProfile) (h : 100 * e.membersCommitted ≥ 80 * e.members)
    (h2 : e.confirmedCommitmentTypes = 2) : envRequirementMet e := by
  unfold envRequirementMet commitmentActions
  left; simp [h, h2]

/-! ## Art. 13 — prior proof for actions 7.1-7.4 -/

inductive EnvAction | a71 | a72 | a73 | a74 | other
  deriving DecidableEq, Repr

/-- Dates of the art. 13 procedure (`none` = not done). -/
structure ProofProcedure where
  presentationYear : Nat
  validationRequest : Option Date
  validationIssued : Option Date
  proofRequest : Option Date
  proofIssued : Option Date
  independentVerifier : Bool    -- n.º 3: in-loco check by an independent listed entity
  deriving Repr

def onOrBefore (x : Option Date) (lim : Date) : Bool :=
  match x with
  | some t => decide (t ≤ lim)
  | none => false

/-- Source: Portaria 295-A/2018 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Applicant's steps on time: for 7.1/7.2,
validation requested by 30 April, then proof requested by 30 June after the validation; for 7.3/7.4, proof requested
by 30 June. -/
def applicantOnTime (a : EnvAction) (p : ProofProcedure) : Bool :=
  let y := p.presentationYear
  match a with
  | .a71 | .a72 =>
      onOrBefore p.validationRequest ⟨y, 4, 30⟩ && onOrBefore p.proofRequest ⟨y, 6, 30⟩ &&
      (match p.validationIssued, p.proofRequest with
       | some v, some r => decide (v ≤ r)
       | _, _ => false)
  | .a73 | .a74 => onOrBefore p.proofRequest ⟨y, 6, 30⟩
  | .other => true

/-- Source: Portaria 295-A/2018 [decreto] art. 13 n.º 4 a) i) (vigor 1900-01-01). Validation due by 20 June.
Source: Portaria 295-A/2018 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Proof opinion due by 31 August following
the request. -/
def administrationDeadlines (p : ProofProcedure) : Date × Option Date :=
  (⟨p.presentationYear, 6, 20⟩, p.proofRequest.map (fun r => ⟨r.y, 8, 31⟩))

/-- Source: Portaria 295-A/2018 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Actions 7.1-7.4 are eligible only
with the prior proof; for 7.1/7.2 (n.º 3) the proof follows validation by an independent entity. -/
def envActionEligible (a : EnvAction) (meetsAgriEnvReqs : Bool) (p : ProofProcedure) : Bool :=
  meetsAgriEnvReqs &&
  match a with
  | .a71 | .a72 => p.validationIssued.isSome && p.independentVerifier && p.proofIssued.isSome
  | .a73 | .a74 => p.proofIssued.isSome
  | .other => true

/-! ## Art. 15 — market withdrawals -/

/-- Source: Portaria 295-A/2018 [decreto] art. 15 n.º 2 (vigor 2023-06-22). Withdrawn products go to free
distribution to charities, unless a despacho under n.º 7 admits another destination. -/
def destinationAdmissible (freeDistributionToCharity allowedByDespacho : Bool) : Bool :=
  freeDistributionToCharity || allowedByDespacho

/-- Source: Portaria 295-A/2018 [decreto] art. 15 n.º 4 (vigor 2023-06-22). For annex IV products of Reg.
2017/891, packaging costs plus withdrawal support ≤ 80 % of the 3-year average market price. -/
def packagingCapMet (packaging support avgMarketPrice : Cents) : Prop :=
  pctLe (packaging + support) 80 avgMarketPrice

/-- Source: Portaria 295-A/2018 [decreto] art. 15 n.º 5 (vigor 2023-06-22). EU assistance rate (milli-percent):
50 %, raised to 100 % for withdrawals ≤ 5 % of the 3-year average marketed volume sent to free distribution. -/
def withdrawalEuRate (withdrawnVolume avgMarketedVolume : Nat) (freeDistribution : Bool) : Rate :=
  if freeDistribution && 100 * withdrawnVolume ≤ 5 * avgMarketedVolume then 100000 else 50000

/-! ## Art. 19 — eligible harvest insurance -/

/-- Risks of art. 19 n.º 2 with the facts their definitions turn on. -/
inductive Risk
  | lightning (permanentDamage : Bool)
  | frost
  | hail
  | snow
  | tornado (windKmh : Nat) (treesDownWithin5km : Bool)
  | cloudburst (mmIn10min : Nat) (localRainfall : Bool)
  | pests (notControllableDueToClimate : Bool)
  | otherAgreed (climaticOrigin : Bool)       -- n.º 3
  deriving Repr

/-- Source: Portaria 295-A/2018 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Named risks and their thresholds
(wind > 80 km/h or trees down within 5 km; rainfall ≥ 10 mm in ten minutes, local).
Source: Portaria 295-A/2018 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Other risks agreed, if climatic. -/
def riskCovered : Risk → Bool
  | .lightning dmg => dmg
  | .frost | .hail | .snow => true
  | .tornado w trees => w > 80 || trees
  | .cloudburst mm loc => mm ≥ 10 && loc
  | .pests nc => nc
  | .otherAgreed clim => clim

/-- Source: Portaria 295-A/2018 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Only parcels of the OP or of producer
members whose production is marketed by the OP for the recognised product; and at least one covered risk. -/
def insuranceEligible (parcelsOwnOrMembersMarketed : Bool) (risks : List Risk) : Bool :=
  parcelsOwnOrMembersMarketed && risks.any riskCovered

/-! ## Art. 23 — indemnities -/

/-- Source: Portaria 295-A/2018 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Under exclusive cover of
catastrophe-like climatic events, losses below 30 % of the insured value are not indemnifiable.
Source: Portaria 295-A/2018 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Pest/disease losses need correct
phytosanitary records and compliance with the warnings, attested.
Source: Portaria 295-A/2018 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Compliance is impossible under persistent
rain or waterlogged ground. -/
def indemnifiable (loss insuredValue : Cents) (exclusiveCatastropheCover : Bool)
    (pestOrDisease recordsKept warningsFollowed persistentRain waterlogged attested : Bool) : Bool :=
  !(exclusiveCatastropheCover && decide (100 * loss < 30 * insuredValue)) &&
  (!pestOrDisease || (recordsKept && (warningsFollowed || persistentRain || waterlogged) && attested))

/-! ## Art. 25 — obligations -/

/-- Source: Portaria 295-A/2018 [decreto] art. 25 n.º 1 h) (vigor 1900-01-01). Retention of physical assets until the
end of the fiscal amortisation period or 10 years, whichever is shorter. -/
def retentionYears (fiscalAmortisationYears : Nat) : Nat := min fiscalAmortisationYears 10

structure Obligations where
  (a_executed b_recognition c_access d_singleAccount e_allMembers f_statutes g_assetUse : Bool)
  (heldYears fiscalAmortYears : Nat)
  (i_transparency j_indicators k_annualReports l_evaluation m_communications n_repaid : Bool)
  annexIICommitments : Bool          -- n.º 2
  memberHoldsOpAsset : Bool          -- n.º 3
  memberAccessYears : Nat            -- years the member granted access to the OP
  deriving Repr

/-- Source: Portaria 295-A/2018 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Obligations a)-n).
Source: Portaria 295-A/2018 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Annex II commitments.
Source: Portaria 295-A/2018 [decreto] art. 25 n.º 3 (vigor 1900-01-01). A member holding an OP-owned asset grants
access during the fiscal amortisation period. -/
def obligationsMet (o : Obligations) : Bool :=
  o.a_executed && o.b_recognition && o.c_access && o.d_singleAccount && o.e_allMembers && o.f_statutes &&
  o.g_assetUse && decide (o.heldYears ≥ retentionYears o.fiscalAmortYears) && o.i_transparency &&
  o.j_indicators && o.k_annualReports && o.l_evaluation && o.m_communications && o.n_repaid &&
  o.annexIICommitments && (!o.memberHoldsOpAsset || decide (o.memberAccessYears ≥ o.fiscalAmortYears))

theorem retention_le_ten (n : Nat) : retentionYears n ≤ 10 := Nat.min_le_right _ _

/-! ## Art. 26 — force majeure -/

/-- Source: Portaria 295-A/2018 [decreto] art. 26 (vigor 1900-01-01). Force majeure is notified to the IFAP with
proof within 30 working days of the occurrence. -/
def forceMajeureTimely (addWD : Date → Nat → Date) (occurrence notice : Date) (proofAttached : Bool) : Bool :=
  proofAttached && decide (notice ≤ addWD occurrence 30)

/-! ## Art. 30-A — current-year amendments -/

/-- Source: Portaria 295-A/2018 [decreto] art. 30-A n.º 1 b) (vigor 2023-06-22). Increase up to 25 %.
Source: Portaria 295-A/2018 [decreto] art. 30-A n.º 1 c) (vigor 2023-06-22). Reduction up to 40 %; both within the
art. 5 limit.
Source: Portaria 295-A/2018 [decreto] art. 30-A n.º 6 (vigor 2023-06-22). Same band for any fund change. -/
def amendedFundOk (initial new : Cents) (art5Respected objectivesUnchanged : Bool) : Prop :=
  100 * new ≤ 125 * initial ∧ 60 * initial ≤ 100 * new ∧ art5Respected = true ∧
    (new ≤ initial ∨ objectivesUnchanged = true)

instance (i n : Cents) (a o : Bool) : Decidable (amendedFundOk i n a o) := by
  unfold amendedFundOk; infer_instance

/-- Source: Portaria 295-A/2018 [decreto] art. 30-A n.º 5 (vigor 2023-06-22). Content amendments ≤ 60 % of the value
approved for the year. -/
def contentAmendmentOk (amended approvedForYear : Cents) : Prop := pctLe amended 60 approvedForYear

/-- Source: Portaria 295-A/2018 [decreto] art. 30-A n.º 2 (vigor 2023-06-22). At most three current-year
amendments, filed by 15 November.
Source: Portaria 295-A/2018 [decreto] art. 30-A n.º 4 (vigor 2023-06-22). Withdrawals and environmental / climate
adaptation do not count towards the limit. -/
def currentYearRequestAdmissible (year : Nat) (filed : Date) (countedBefore : Nat) (exempt : Bool) : Bool :=
  decide (filed ≤ ⟨year, 11, 15⟩) && (exempt || countedBefore < 3)

/-- Source: Portaria 295-A/2018 [decreto] art. 30-A n.º 3 (vigor 2023-06-22). Decision within 30 working days of
filing, and at the latest by 31 December of the year concerned. -/
def currentYearDecisionDeadline (addWD : Date → Nat → Date) (year : Nat) (filed : Date) : Date :=
  let a := addWD filed 30
  if a ≤ (⟨year, 12, 31⟩ : Date) then a else ⟨year, 12, 31⟩

theorem currentYear_decision_by_dec31 (addWD : Date → Nat → Date) (year : Nat) (filed : Date) :
    currentYearDecisionDeadline addWD year filed ≤ ⟨year, 12, 31⟩ := by
  unfold currentYearDecisionDeadline
  simp only
  split
  · assumption
  · exact Nat.le_refl _

/-! ## Art. 30-B — next-year amendments -/

/-- Source: Portaria 295-A/2018 [decreto] art. 30-B n.º 2 (vigor 2023-06-22). At most two next-year amendment
requests per year, filed by 30 September of the year before the year amended. -/
def nextYearRequestAdmissible (amendedYear : Nat) (filed : Date) (requestsThisYear : Nat) : Bool :=
  decide (filed ≤ ⟨amendedYear - 1, 9, 30⟩) && requestsThisYear < 2

/-- Source: Portaria 295-A/2018 [decreto] art. 30-B n.º 2 (vigor 2023-06-22). Decision by 31 December of the filing
year.
Source: Portaria 295-A/2018 [decreto] art. 30-B n.º 3 (vigor 2023-06-22). Exceptionally by 20 January of the next
year, with expenses eligible from 1 January of that year. Returns (decision deadline, expense eligibility start). -/
def nextYearDecision (filingYear : Nat) (exceptional : Bool) : Date × Option Date :=
  if exceptional then (⟨filingYear + 1, 1, 20⟩, some ⟨filingYear + 1, 1, 1⟩)
  else (⟨filingYear, 12, 31⟩, none)

/-! ## Art. 31 — mergers -/

inductive MergerOption | separateUntilJan1 | mergePrograms | parallelUntilEnd
  deriving DecidableEq, Repr

/-- Source: Portaria 295-A/2018 [decreto] art. 31 n.º 1 (vigor 2023-06-22). Each option needs a request; b) the merged
fund may not rise more than 50 % nor fall more than 20 % of the original funds' total. -/
def mergerOk (opt : MergerOption) (requestFiled : Bool) (originalTotal merged : Cents) : Prop :=
  requestFiled = true ∧
  (opt = .mergePrograms → 100 * merged ≤ 150 * originalTotal ∧ 80 * originalTotal ≤ 100 * merged)

instance (o : MergerOption) (r : Bool) (a b : Cents) : Decidable (mergerOk o r a b) := by
  unfold mergerOk; infer_instance

/-- Source: Portaria 295-A/2018 [decreto] art. 31 n.º 2 (vigor 2023-06-22). Requests filed by 30 September of the
merger year. -/
def mergerRequestTimely (mergerYear : Nat) (filed : Date) : Bool := decide (filed ≤ ⟨mergerYear, 9, 30⟩)

/-- Source: Portaria 295-A/2018 [decreto] art. 31 n.º 3 (vigor 2023-06-22). Decision notified by 31 December of the
filing year.
Source: Portaria 295-A/2018 [decreto] art. 31 n.º 4 (vigor 2023-06-22). Exceptionally by 20 January of the next
year, expenses eligible from 1 January. -/
def mergerDecision (filingYear : Nat) (exceptional : Bool) : Date × Option Date :=
  nextYearDecision filingYear exceptional

/-- A merger completed after 30 September cannot file a request after the merger and on time. -/
theorem late_merger_no_timely_request (merger filed : Date)
    (hlate : (⟨merger.y, 9, 30⟩ : Date) < merger) (hafter : merger ≤ filed) :
    mergerRequestTimely merger.y filed = false := by
  have h1 : (⟨merger.y, 9, 30⟩ : Date).key < merger.key := hlate
  have h2 : merger.key ≤ filed.key := hafter
  simp only [Date.key] at h1 h2
  have h3 : ¬ (filed ≤ (⟨merger.y, 9, 30⟩ : Date)) := by
    show ¬ (filed.y * 10000 + filed.m * 100 + filed.d ≤ merger.y * 10000 + 9 * 100 + 30); omega
  unfold mergerRequestTimely
  exact decide_eq_false h3

/-- The art. 31 and art. 30-A bands are not nested: a 30 % reduction passes 30-A but fails 31 n.º 1 b), and a
40 % increase passes 31 n.º 1 b) but fails 30-A. -/
theorem bands_incomparable :
    amendedFundOk 1000 700 true true ∧ ¬ mergerOk .mergePrograms true 1000 700 ∧
    mergerOk .mergePrograms true 1000 1400 ∧ ¬ amendedFundOk 1000 1400 true true := by decide

/-! ## Art. 32 — execution periods -/

/-- Source: Portaria 295-A/2018 [decreto] art. 32 n.º 1 (vigor 2023-06-22). Annual execution from 1 January to
31 December of the year after approval.
Source: Portaria 295-A/2018 [decreto] art. 32 n.º 2 (vigor 2023-06-22). In the art. 30-B n.º 3 case execution starts
by 31 January of the approval year. Returns (latest start, end of the first annual period). -/
def executionWindow (approvalYear : Nat) (art30Bn3 : Bool) : Date × Date :=
  if art30Bn3 then (⟨approvalYear, 1, 31⟩, ⟨approvalYear, 12, 31⟩)
  else (⟨approvalYear + 1, 1, 1⟩, ⟨approvalYear + 1, 12, 31⟩)

/-! ## Art. 33 — payment requests -/

/-- Source: Portaria 295-A/2018 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Payment requests by 15 February of the
year after execution.
Source: Portaria 295-A/2018 [decreto] art. 33 n.º 7 (vigor 1900-01-01). Later requests may be accepted in justified
exceptional cases if controls were done and the art. 36 n.º 1 payment date has not passed. -/
def paymentRequestAccepted (execYear : Nat) (filed : Date) (exceptional controlsDone : Bool) : Bool :=
  decide (filed ≤ ⟨execYear + 1, 2, 15⟩) ||
  (exceptional && controlsDone && decide (filed ≤ ⟨execYear + 1, 10, 15⟩))

/-- Source: Portaria 295-A/2018 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Requests cover expenditure paid, with
proof and the annual report.
Source: Portaria 295-A/2018 [decreto] art. 33 n.º 4 (vigor 1900-01-01). For the penultimate programme year, also
the evaluation report.
Source: Portaria 295-A/2018 [decreto] art. 33 n.º 9 (vigor 1900-01-01). Missing requested elements ground
non-approval. -/
def paymentRequestComplete (proofDocs annualReport penultimateYear evaluationReport
    extraRequested extraDelivered : Bool) : Bool :=
  proofDocs && annualReport && (!penultimateYear || evaluationReport) && (!extraRequested || extraDelivered)

/-- Source: Portaria 295-A/2018 [decreto] art. 33 n.º 5 (vigor 1900-01-01). Programmed but unexecuted expenditure
may be claimed if the actions could not be done by 31 December for reasons outside the OP, are executed by 30 April
of the next year, and an equivalent OP contribution stays in the fund. -/
def unexecutedClaimAdmissible (aidYear : Nat) (externalReasons : Bool) (executed : Date)
    (contributionKept : Bool) : Bool :=
  externalReasons && decide (executed ≤ ⟨aidYear + 1, 4, 30⟩) && contributionKept

/-! ## Art. 34 — advances -/

/-- Source: Portaria 295-A/2018 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Advance requests for four-month
periods are filed in January, May or September.
Source: Portaria 295-A/2018 [decreto] art. 34 n.º 4 (vigor 1900-01-01). Total advances for a year ≤ 80 % of the
amount initially approved; payment needs a guarantee of 110 % of the advance. -/
def advanceOk (filed : Date) (totalAdvancesYear initiallyApproved guarantee : Cents) : Prop :=
  (filed.m = 1 ∨ filed.m = 5 ∨ filed.m = 9) ∧ pctLe totalAdvancesYear 80 initiallyApproved ∧
    10 * guarantee ≥ 11 * totalAdvancesYear

instance (f : Date) (a b c : Cents) : Decidable (advanceOk f a b c) := by unfold advanceOk pctLe; infer_instance

/-! ## Art. 35 — partial payments -/

/-- Source: Portaria 295-A/2018 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Partial-payment requests in April,
July or October, with proof of payment.
Source: Portaria 295-A/2018 [decreto] art. 35 n.º 3 (vigor 1900-01-01). At most 80 % of the aid share of the
expenditure executed in the period. -/
def partialPaymentOk (filed : Date) (proofOfPayment : Bool) (payment aidShareOfExecuted : Cents) : Prop :=
  (filed.m = 4 ∨ filed.m = 7 ∨ filed.m = 10) ∧ proofOfPayment = true ∧ pctLe payment 80 aidShareOfExecuted

instance (f : Date) (b : Bool) (a c : Cents) : Decidable (partialPaymentOk f b a c) := by
  unfold partialPaymentOk pctLe; infer_instance

/-! ## Art. 36 — payments -/

/-- Source: Portaria 295-A/2018 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Payment by 15 October of the year after
execution. -/
def paymentDeadline (execYear : Nat) : Date := ⟨execYear + 1, 10, 15⟩

/-- Source: Portaria 295-A/2018 [decreto] art. 36 n.º 2 (vigor 1900-01-01). Art. 33 n.º 5 aid and the release of the
art. 34 guarantee require proof of execution by 30 April of the year after the programmed year. -/
def releaseAllowed (programmedYear : Nat) (proof : Option Date) : Bool :=
  onOrBefore proof ⟨programmedYear + 1, 4, 30⟩

/-- Source: Portaria 295-A/2018 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Partial payments by the last day of the
third month after the month of receipt. -/
def partialPaymentDeadline (received : Date) : Date :=
  let y := received.y + (received.m - 1 + 3) / 12
  let m := (received.m - 1 + 3) % 12 + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- The art. 33 n.º 7 late window always closes on the art. 36 n.º 1 payment date. -/
theorem late_window_is_payment_date (y : Nat) (f : Date) (h : f > paymentDeadline y) :
    paymentRequestAccepted y f true true = false := by
  have h1 : (paymentDeadline y).key < f.key := h
  simp only [paymentDeadline, Date.key] at h1
  have h2 : ¬ (f ≤ (⟨y + 1, 2, 15⟩ : Date)) := by
    show ¬ (f.y * 10000 + f.m * 100 + f.d ≤ (y + 1) * 10000 + 2 * 100 + 15); omega
  have h3 : ¬ (f ≤ (⟨y + 1, 10, 15⟩ : Date)) := by
    show ¬ (f.y * 10000 + f.m * 100 + f.d ≤ (y + 1) * 10000 + 10 * 100 + 15); omega
  unfold paymentRequestAccepted
  rw [decide_eq_false h2, decide_eq_false h3]; rfl

/-! ## Art. 38 — sanctions and reductions -/

/-- Source: Portaria 295-A/2018 [decreto] art. 38 n.º 2 (vigor 1900-01-01). A deviation between aid requested and
aid established above 3 % triggers the art. 61 Reg. 2017/891 sanction (base: aid established). -/
def deviationSanctionApplies (requested established : Cents) : Bool :=
  decide (100 * (requested - established) > 3 * established)

/-- Source: Portaria 295-A/2018 [decreto] art. 38 n.º 4 (vigor 1900-01-01). In the art. 33 n.º 5 case the aid is
reduced by 1 % per day of delay (capped at 100 %), in hundredths of a cent. -/
def delayedAidX100 (aid : Cents) (daysLate : Nat) : Int :=
  aid * (100 - (min daysLate 100 : Nat) : Int)

theorem aid_zero_after_100_days (aid : Cents) (d : Nat) (h : 100 ≤ d) : delayedAidX100 aid d = 0 := by
  unfold delayedAidX100
  rw [Nat.min_eq_right h]; simp

/-! ## Art. 40 — Working Group -/

inductive WGMember | ifap | gpp | draps | azores | madeira
  deriving DecidableEq, Repr

/-- Source: Portaria 295-A/2018 [decreto] art. 40 n.º 2 (vigor 1900-01-01). IFAP (coordinator), GPP, DRAPs.
Source: Portaria 295-A/2018 [decreto] art. 40 n.º 3 (vigor 1900-01-01). One representative of each autonomous
region. -/
def wgComposed (ms : List WGMember) : Bool :=
  [WGMember.ifap, .gpp, .draps, .azores, .madeira].all (ms.contains ·)

/-- Source: Portaria 295-A/2018 [decreto] art. 40 n.º 7 (vigor 1900-01-01). Representatives designated to the IFAP
within ten working days of publication (2018-11-02). -/
def wgDesignationDeadline (addWD : Date → Nat → Date) : Date := addWD ⟨2018, 11, 2⟩ 10

/-! ## Art. 42 — communications -/

inductive Communication
  | forecastNoAmendment      -- n.º 2: OP → DRAP (programme without amendment)
  | annualReportToCommission -- n.º 3: IFAP → Commission
  | opReportsToIfap          -- n.º 4: OP → IFAP
  | draptoIfap               -- n.º 6: DRAP → IFAP
  | drapToGpp                -- n.º 7: DRAP → GPP
  | gppTotalFunds            -- n.º 8: GPP → Commission
  | drapToManagingAuth       -- n.º 9
  deriving DecidableEq, Repr

/-- Source: Portaria 295-A/2018 [decreto] art. 42 n.º 2 (vigor 1900-01-01). 30 September.
Source: Portaria 295-A/2018 [decreto] art. 42 n.º 3 (vigor 1900-01-01). 15 November.
Source: Portaria 295-A/2018 [decreto] art. 42 n.º 4 (vigor 1900-01-01). 15 February.
Source: Portaria 295-A/2018 [decreto] art. 42 n.º 6 (vigor 1900-01-01). 31 December, or 20 January when applicable.
Source: Portaria 295-A/2018 [decreto] art. 42 n.º 7 (vigor 1900-01-01). Same as n.º 6.
Source: Portaria 295-A/2018 [decreto] art. 42 n.º 8 (vigor 1900-01-01). 31 January.
Source: Portaria 295-A/2018 [decreto] art. 42 n.º 9 (vigor 1900-01-01). 31 December.
Deadline in year `y` (`late` = the 20 January case of n.ºs 6-7, falling in `y + 1`). -/
def commDeadline (c : Communication) (y : Nat) (late : Bool) : Date :=
  match c with
  | .forecastNoAmendment => ⟨y, 9, 30⟩
  | .annualReportToCommission => ⟨y, 11, 15⟩
  | .opReportsToIfap => ⟨y, 2, 15⟩
  | .draptoIfap | .drapToGpp => if late then ⟨y + 1, 1, 20⟩ else ⟨y, 12, 31⟩
  | .gppTotalFunds => ⟨y, 1, 31⟩
  | .drapToManagingAuth => ⟨y, 12, 31⟩

/-- Source: Portaria 295-A/2018 [decreto] art. 42 n.º 5 (vigor 1900-01-01). One-off: GPP notifies the national
strategy evaluation report by 15 November 2020. -/
def nsEvaluationDeadline : Date := ⟨2020, 11, 15⟩

end Law.Acts.Portaria_295_A_2018.P007
