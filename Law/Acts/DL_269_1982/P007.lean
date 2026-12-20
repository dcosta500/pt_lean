import Law.Common

/-!
# DL n.º 269/82 (hydro-agricultural works) — batch 007

## Articles formalized
* Art. 12: mandatory content of the estudos prévios (n.º 2 a–n), the 1:25 000 minimum map scale (a), the
  meteorological data only "quando existentes" (j), the INAG opinion after conclusion (n.º 3) and the EIA when the
  project is subject to AIA (n.º 4).
* Art. 35: duty to tolerate occupation / passage / diversions while the studies or preparatory works last; the duty
  bites only 15 days after notification, except simple passage (n.º 2).
* Art. 37: right to compensation for damage actually caused; fixing by agreement or by a three-expert arbitral
  commission; decision by majority, otherwise the mean of the two closest laudos (n.º 3).
* Art. 52: the 60-day deadline to convene the meeting, the two-thirds quorum of the requerentes, the outcomes
  (junta / cooperativa de rega / existing association) and the second convocation with referral to the Minister.
* Art. 65: benefit-fee maps: 15-day complaint period from posting, 90 days to decide, no suspensive effect with
  deduction on the next payment, 30-day voluntary payment counted from the end of the complaint period, then
  coercive collection.
* Art. 69: the same for the conservation and operation fees (no deadline to decide) and the 50 % share of the
  late-payment interest that reverts to the managing entity.
* Art. 70 n.º 1: the cadastre must be finished by the end of the 2.ª fase (construção, art. 5 n.º 1).
* Art. 77: acquisition by the State at the pre-works value on the owner's request, until the start of the 3.ª fase
  (exploração, art. 5 n.º 1), with the published maximum prices of n.º 2.
* Art. 98: the offences (n.º 1 a–j), who can commit them, punishability of attempt and negligence (n.º 2) and the
  60 / 20 / 20 split of the coimas (n.º 4).
* Art. 99: accessory sanctions, conditional on gravity, with the two-year cap for a) and b).
* Art. 102: who can be concessionaire, the preference (associative/cooperative entities representing the majority of
  both owners and irrigators, and autarquias), and the mandatory clauses of the contract (n.º 4).
* Art. 103: reclassification of group III into group IV (n.º 1), the decision deadline 2006-06-30 (n.º 2) and the
  six-month deadline for the joint proposal (n.º 3).
* Art. 104: duty to regulate by concession contract, the five-year maximum and the automatic takeover by IHERA (n.º 3).

## Modelling choices
* Periods in days are calendar days (`Date.addDays`); the text gives no counting rule (business days, holidays), so
  none is applied. Art. 65 n.º 2 "nos 90 dias seguintes" is read as the 90 days after the end of the complaint period.
* Art. 37 n.º 3: a "maioria" among three numeric laudos means two equal laudos. Means are returned doubled
  (`a + b` instead of `(a + b) / 2`) to stay in exact integers.
* Art. 77: the acquisition price is the pre-works value, capped by the maximum price published under n.º 2 for the
  land's class (`acquisitionPrice = min`); the text only says the maximum prices are published "para os efeitos da
  aquisição".
* Phase boundaries (art. 5), the start of the five-year period of art. 104 n.º 2, the date of the despacho of art. 10,
  coima amounts (RGCO, art. 98 n.º 5) and judgments ("capacidade técnica e financeira adequada", "gravidade da
  infracção") are inputs.

## Notes (not findings)
* Art. 37 n.º 3: the majority branch is subsumed by the averaging branch (two equal laudos are the closest pair and
  their mean is their common value) (`majority_is_closest_pair`).
* Art. 52 n.º 3: only requerentes count for the quorum, although all farmers and owners of the zone are convened
  (n.º 1); attendance of non-requerentes cannot make the meeting valid (`quorum_ignores_non_requerentes`).
* Art. 65: payment falls due (day 45 after posting) before the deadline to decide complaints (day 105); this is the
  design of n.º 4 (no suspensive effect, later deduction) (`art65_payment_due_before_decision`). Art. 69 has no
  deadline to decide complaints at all.
* Art. 104 n.º 2 gives no starting event for the five years; n.º 1 speaks of "à data da entrada em vigor do presente
  diploma". The DB notes art. 104 as amended by DL 169/2005 (effects from 2005-04-01); the start is left as an input.
  Art. 103 (same amendment) names the IDRHa, art. 104 the IHERA.
* Art. 103 n.º 3: six months from 2006-06-30, same day of the month, is 2006-12-30 (`art103_proposalDeadline_value`).
* Art. 70 n.º 2 (reference to art. 18) is a pure reference and is not modelled.

## Findings
* `art37_equidistant_undetermined`: depends on the reading. Without unanimity or majority, art. 37
  n.º 3 takes «a média aritmética dos laudos que mais se aproximarem». The case is three distinct,
  equally spaced laudos.
  - the mean is always of two laudos: there are two closest pairs, with two different means, and the
    text does not choose;
  - the three laudos are then equally close and the mean is of the three, which is the middle one.
    No defect. Lei 168/1999 art. 49 n.º 2 fixes the same result for expropriations: «ou o laudo
    intermédio, se as diferenças entre ele e cada um dos restantes forem iguais». Art. 37 n.º 4
    refers to the law on expropriation only for the appeal.

## Left out
* Art. 12 n.º 1 (purposes), art. 37 n.º 4 and art. 65/69 n.º 3 (appeal "nos termos gerais"), art. 65 n.ºs 7–9 and
  art. 69 n.ºs 6–8 (registration as ónus, reimbursement of nationalized areas, the percentage fixed by the
  Government), art. 98 n.º 3 (competence), art. 102 n.ºs 3 and 5 (contents and approval of the minutes).
-/

namespace Law.Acts.DL_269_1982.P007

open Law

/-! ## Phases of the works (art. 5, read for arts. 70 and 77) -/

/-- Source: DL 269/1982 [corpo] art. 5 n.º 1 (vigor 1900-01-01). The three phases: concepção, construção,
exploração. -/
inductive Phase | conception | construction | operation
  deriving DecidableEq, Repr

/-- Boundaries of the phases of one work (inputs). -/
structure PhaseDates where
  constructionEnd : Date
  operationStart  : Date

/-! ## Art. 12 — estudos prévios -/

/-- The contents of a submitted estudo prévio (one flag per alínea of n.º 2, plus the map scale). -/
structure EstudoPrevio where
  mapScaleDenominator : Nat     -- map at scale 1:N
  thematicMaps        : Bool    -- b)
  agriculturalProject : Bool    -- c)
  complementaryActions : Bool   -- d)
  landPrices          : Bool    -- e) min/max prices, sequeiro and existing regadio
  characteristics     : Bool    -- f)
  waterVolume         : Bool    -- g)
  investments         : Bool    -- h)
  currentSituation    : Bool    -- i)
  meteoData30y        : Bool    -- j)
  watercourseRegime   : Bool    -- l)
  viability           : Bool    -- m)
  environmentalImpacts : Bool   -- n)
  eiaAttached         : Bool    -- n.º 4

/-- Source: DL 269/1982 [corpo] art. 12 n.º 2 a) (vigor 2002-04-07). Delimitation map at a scale not smaller than
1:25 000, i.e. denominator at most 25 000. -/
def scaleOk (n : Nat) : Bool := 0 < n && n ≤ 25000

/-- Source: DL 269/1982 [corpo] art. 12 n.ºs 2 and 4 (vigor 2002-04-07). The estudo prévio is complete: every alínea
of n.º 2, the 30-year meteorological data only when they exist (j), and an EIA when the project is subject to
environmental impact assessment (n.º 4). -/
def estudoComplete (e : EstudoPrevio) (meteoDataExist subjectToAIA : Bool) : Bool :=
  scaleOk e.mapScaleDenominator && e.thematicMaps && e.agriculturalProject && e.complementaryActions &&
  e.landPrices && e.characteristics && e.waterVolume && e.investments && e.currentSituation &&
  (!meteoDataExist || e.meteoData30y) && e.watercourseRegime && e.viability && e.environmentalImpacts &&
  (!subjectToAIA || e.eiaAttached)

/-- Source: DL 269/1982 [corpo] art. 12 n.º 3 (vigor 2002-04-07). After conclusion by the IHERA the estudo prévio
goes to an INAG opinion (domínio público hídrico); the opinion is required before it is final. -/
def estudoReady (e : EstudoPrevio) (meteoDataExist subjectToAIA inagOpinion : Bool) : Bool :=
  estudoComplete e meteoDataExist subjectToAIA && inagOpinion

theorem scale_1_50000_rejected : scaleOk 50000 = false := by decide

/-- Missing meteorological data never makes a study incomplete when no such data exist. -/
theorem meteo_only_when_existing (e : EstudoPrevio) (s : Bool) :
    estudoComplete e false s = estudoComplete { e with meteoData30y := true } false s := by
  simp [estudoComplete]

/-! ## Art. 35 — duty to tolerate occupation -/

/-- The kind of burden on the land. -/
inductive Burden | simplePassage | occupation | waterDiversion | roadDiversion
  deriving DecidableEq, Repr

/-- Source: DL 269/1982 [corpo] art. 35 n.º 2 (vigor 2002-04-07). First day on which the duty is enforceable: for
simple passage, at once (from the start of the works); otherwise 15 days after the notification. `none` if a non-passage
burden was never notified. -/
def dutyEffectiveFrom (b : Burden) (worksStart : Date) (notification : Option Date) : Option Date :=
  match b with
  | .simplePassage => some worksStart
  | _ => notification.map (fun n => n.addDays 15)

/-- Source: DL 269/1982 [corpo] art. 35 n.ºs 1–2 (vigor 2002-04-07). On day `t` the owner or legitimate possessor
must tolerate the burden: public entity, studies or preparatory works still under way, and the duty already
effective. -/
def mustTolerate (publicEntity : Bool) (b : Burden) (worksStart worksEnd : Date) (notification : Option Date)
    (t : Date) : Bool :=
  publicEntity && decide (t ≤ worksEnd) &&
  match dutyEffectiveFrom b worksStart notification with
  | some d => decide (d ≤ t)
  | none => false

/-- Without notification, occupation can never be imposed. -/
theorem occupation_needs_notification (p : Bool) (s e t : Date) :
    mustTolerate p .occupation s e none t = false := by
  simp [mustTolerate, dutyEffectiveFrom]

example : mustTolerate true .occupation ⟨2024,1,1⟩ ⟨2024,12,31⟩ (some ⟨2024,3,1⟩) ⟨2024,3,15⟩ = false := by decide
example : mustTolerate true .occupation ⟨2024,1,1⟩ ⟨2024,12,31⟩ (some ⟨2024,3,1⟩) ⟨2024,3,16⟩ = true := by decide

/-! ## Art. 37 — compensation and arbitration -/

/-- Source: DL 269/1982 [corpo] art. 37 n.º 1 (vigor 1900-01-01). Compensation covers only the damage actually
caused by the studies and works (owners and possessors of arts. 35 and 36). -/
def compensation (actualDamage : Cents) : Cents := max actualDamage 0

/-- Source: DL 269/1982 [corpo] art. 37 n.º 2 (vigor 1900-01-01). Deadline of 6 months to fix the compensation
(start event not stated: input): same day of the month six months later, or the last day of a shorter month. -/
def fixingDeadline (start : Date) : Date :=
  let m := start.m + 6
  let (y, m) := if m ≤ 12 then (start.y, m) else (start.y + 1, m - 12)
  ⟨y, m, min start.d (Date.daysInMonth y m)⟩

/-- How the compensation is fixed. -/
inductive FixedBy | agreement | arbitralCommission
  deriving DecidableEq, Repr

/-- Source: DL 269/1982 [corpo] art. 37 n.º 2 (vigor 1900-01-01). Agreement between the parties; failing it, a
commission of 3 experts. -/
def fixedBy (agreementReached : Bool) : FixedBy := if agreementReached then .agreement else .arbitralCommission

/-- Source: DL 269/1982 [corpo] art. 37 n.º 2 (vigor 1900-01-01). Composition: one expert named by the owner, one by
the public service, the third chosen by those two or, at either party's request, by the judge. -/
structure Commission where
  byOwner : Bool
  byService : Bool
  thirdByExpertsOrJudge : Bool

def Commission.valid (c : Commission) : Bool := c.byOwner && c.byService && c.thirdByExpertsOrJudge

/-- Absolute difference. -/
def dist (x y : Int) : Int := if x ≤ y then y - x else x - y

/-- Source: DL 269/1982 [corpo] art. 37 n.º 3 (vigor 1900-01-01). Majority: two of the three laudos coincide. -/
def majority (a b c : Int) : Option Int :=
  if a = b then some a else if a = c then some a else if b = c then some b else none

/-- Source: DL 269/1982 [corpo] art. 37 n.º 3 (vigor 1900-01-01). Fallback: arithmetic mean of the laudos closest to
each other. Returns every candidate (doubled mean) — one per pair at minimal distance. -/
def closestPairCandidates (a b c : Int) : List Int :=
  let m := min (dist a b) (min (dist a c) (dist b c))
  (if dist a b = m then [a + b] else []) ++ (if dist a c = m then [a + c] else []) ++
    (if dist b c = m then [b + c] else [])

/-- Source: DL 269/1982 [corpo] art. 37 n.º 3 (vigor 1900-01-01). The arbitral decision, doubled: the majority value,
otherwise the mean of the closest laudos when that pair is unique; `none` when the text does not determine it. -/
def arbitralDecision2 (a b c : Int) : Option Int :=
  match majority a b c with
  | some v => some (2 * v)
  | none =>
    match closestPairCandidates a b c with
    | [v] => some v
    | _ => none

/-- Two equal laudos are the closest pair; their mean is the majority value, so the averaging rule alone would give
the same result. -/
theorem majority_is_closest_pair (a c : Int) (h : a ≠ c) :
    closestPairCandidates a a c = [a + a] := by
  have e0 : dist a a = 0 := by unfold dist; simp
  have pos : 0 < dist a c := by unfold dist; split <;> omega
  have hm : min 0 (min (dist a c) (dist a c)) = 0 := by omega
  have hne : ¬ (dist a c = 0) := by omega
  simp only [closestPairCandidates, e0, hm, hne, if_true, if_false]; rfl

/-- Finding that depends on the reading: if the mean is always of two laudos, equally spaced
distinct laudos give two closest pairs with different means (a + d/2 and a + 3d/2). No defect if the
mean is then of the three laudos, which is the middle one (a + d). -/
theorem art37_equidistant_undetermined (a d : Int) (hd : 0 < d) :
    closestPairCandidates a (a + d) (a + 2 * d) = [a + (a + d), (a + d) + (a + 2 * d)] ∧
    arbitralDecision2 a (a + d) (a + 2 * d) = none := by
  have e1 : dist a (a + d) = d := by unfold dist; split <;> omega
  have e2 : dist a (a + 2 * d) = 2 * d := by unfold dist; split <;> omega
  have e3 : dist (a + d) (a + 2 * d) = d := by unfold dist; split <;> omega
  have hm : min d (min (2 * d) d) = d := by omega
  have hne : ¬ (2 * d = d) := by omega
  have c : closestPairCandidates a (a + d) (a + 2 * d) = [a + (a + d), (a + d) + (a + 2 * d)] := by
    simp only [closestPairCandidates, e1, e2, e3, hm, hne, if_true, if_false]; rfl
  refine ⟨c, ?_⟩
  have hmaj : majority a (a + d) (a + 2 * d) = none := by
    unfold majority
    rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]
  simp [arbitralDecision2, hmaj, c]

example : arbitralDecision2 1000 1100 3000 = some 2100 := by decide
example : arbitralDecision2 1000 1000 3000 = some 2000 := by decide

/-! ## Art. 52 — meeting to set up the junta / cooperative -/

/-- Source: DL 269/1982 [corpo] art. 52 n.º 1 (vigor 2002-04-07). The DRA convenes the meeting within 60 days of the
approval of the execution project of a group IV work. -/
def meetingDeadline (approval : Date) : Date := approval.addDays 60

/-- Source: DL 269/1982 [corpo] art. 52 n.º 3 (vigor 2002-04-07). Quorum: two thirds of the requerentes present or
represented (only requerentes count). -/
def quorum (requerentes requerentesPresent : Nat) : Bool := 2 * requerentes ≤ 3 * requerentesPresent

/-- Outcome of the meeting procedure. -/
inductive MeetingOutcome | junta | cooperativaDeRega | existingAssociation | newConvocation | referredToMinister
  deriving DecidableEq, Repr

/-- What the valid meeting decides (n.º 2). -/
inductive Resolution | electJunta | formCooperative | joinAssociation
  deriving DecidableEq, Repr

/-- Source: DL 269/1982 [corpo] art. 52 n.ºs 2–4 (vigor 2002-04-07). A valid meeting elects a junta unless it resolves
to form a cooperativa de rega or join an existing association (binding on all); a failed first meeting leads to a new
convocation, a failed second one to the Minister. `attempt` is 1 or 2. -/
def meetingOutcome (attempt requerentes present : Nat) (r : Resolution) : MeetingOutcome :=
  if quorum requerentes present then
    match r with
    | .electJunta => .junta
    | .formCooperative => .cooperativaDeRega
    | .joinAssociation => .existingAssociation
  else if attempt ≤ 1 then .newConvocation else .referredToMinister

/-- Source: DL 269/1982 [corpo] art. 52 n.ºs 1 and 3 (vigor 2002-04-07). Validity of the meeting given everyone
present: requerentes and the other convened farmers and owners. -/
def meetingValid (requerentes requerentesPresent othersPresent : Nat) : Bool :=
  let _ := othersPresent
  quorum requerentes requerentesPresent

/-- Attendance of non-requerentes (convened under n.º 1) never changes validity. -/
theorem quorum_ignores_non_requerentes (req p o o' : Nat) :
    meetingValid req p o = meetingValid req p o' := rfl

theorem quorum_exact_two_thirds : quorum 30 20 = true ∧ quorum 30 19 = false := by decide

/-! ## Art. 65 — taxa de beneficiação: posting, complaints, collection -/

/-- Source: DL 269/1982 [corpo] art. 65 n.º 2 (vigor 2002-04-07). Complaint period: 15 days from posting of the maps.
-/
def art65ComplaintDays : Nat := 15

/-- Source: DL 269/1982 [corpo] art. 65 n.º 2 (vigor 2002-04-07). Complaints decided within the following 90 days. -/
def art65DecisionDays : Nat := 90

/-- Source: DL 269/1982 [corpo] art. 65 n.º 6 (vigor 2002-04-07). Voluntary payment within 30 days counted from the
end of the complaint period. -/
def art65PaymentDays : Nat := 30

/-- Source: DL 269/1982 [corpo] art. 65 n.ºs 2, 5, 6 (vigor 2002-04-07). Key dates from the posting date: end of
complaints (and dispatch of the maps to the tax offices), deadline to decide, end of voluntary payment. -/
def art65ComplaintEnd (posting : Date) : Date := posting.addDays art65ComplaintDays
def art65DecisionDeadline (posting : Date) : Date := posting.addDays (art65ComplaintDays + art65DecisionDays)
def art65PaymentDeadline (posting : Date) : Date := posting.addDays (art65ComplaintDays + art65PaymentDays)

/-- Source: DL 269/1982 [corpo] art. 65 n.º 6 (vigor 2002-04-07). Collection is coercive (execuções fiscais) once the
voluntary payment period has passed without payment. -/
def art65Coercive (posting today : Date) (paid : Bool) : Bool :=
  !paid && decide (art65PaymentDeadline posting < today)

/-- Source: DL 269/1982 [corpo] art. 65 n.º 2 (vigor 2002-04-07). A complaint is admissible if filed within the 15
days. -/
def art65ComplaintTimely (posting filed : Date) : Bool := decide (filed ≤ art65ComplaintEnd posting)

/-- Source: DL 269/1982 [corpo] art. 65 n.º 4 (vigor 2002-04-07). No suspensive effect: the fee is paid as assessed;
if the complaint or appeal succeeds, the overpayment is deducted from the first payment after the final decision. -/
def art65NextPayment (nextFee overpaid : Cents) (upheld : Bool) : Cents :=
  if upheld then nextFee - overpaid else nextFee

/-- Payment falls due (day 45) before the deadline to decide complaints (day 105). -/
theorem art65_payment_due_before_decision :
    art65ComplaintDays + art65PaymentDays < art65ComplaintDays + art65DecisionDays := by decide

/-! ## Art. 69 — conservation and operation fees -/

/-- Source: DL 269/1982 [corpo] art. 69 n.º 2 (vigor 2002-04-07). Complaint period: 15 days from posting. -/
def art69ComplaintEnd (posting : Date) : Date := posting.addDays 15

/-- Source: DL 269/1982 [corpo] art. 69 n.º 5 (vigor 2002-04-07). Voluntary payment within 30 days counted from the
end of the complaint period. -/
def art69PaymentDeadline (posting : Date) : Date := (art69ComplaintEnd posting).addDays 30

/-- Source: DL 269/1982 [corpo] art. 69 n.º 5 (vigor 2002-04-07). Coercive collection after the voluntary period. -/
def art69Coercive (posting today : Date) (paid : Bool) : Bool :=
  !paid && decide (art69PaymentDeadline posting < today)

/-- Source: DL 269/1982 [corpo] art. 69 n.º 5 (vigor 2002-04-07). 50 % of the late-payment interest reverts to the
managing entity (exact, in 10⁻⁵ cent). -/
def art69EntityInterestShare (interest : Cents) : Int := scaled interest 50000

/-- Source: DL 269/1982 [corpo] art. 69 n.º 4 (vigor 2002-04-07). No suspensive effect; overpayment deducted on the
first payment after the final decision. -/
def art69NextPayment (nextFee overpaid : Cents) (upheld : Bool) : Cents :=
  if upheld then nextFee - overpaid else nextFee

/-- The two fee regimes have the same complaint and payment calendar. -/
theorem art65_art69_same_calendar (p : Date) :
    art69ComplaintEnd p = art65ComplaintEnd p := rfl

example : art69Coercive ⟨2024,1,10⟩ ⟨2024,2,24⟩ false = false := by decide
example : art69Coercive ⟨2024,1,10⟩ ⟨2024,2,25⟩ false = true := by decide

/-! ## Art. 70 — cadastre -/

/-- Source: DL 269/1982 [corpo] art. 70 n.º 1 (vigor 1900-01-01). The organization or revision of the cadastre must be
concluded by the end of the 2.ª fase (construção). -/
def cadastreOnTime (ph : PhaseDates) (concluded : Date) : Bool := decide (concluded ≤ ph.constructionEnd)

/-! ## Art. 77 — acquisition of land by the State -/

/-- Land class for the maximum prices of n.º 2. -/
inductive LandClass | sequeiro | existingRegadio
  deriving DecidableEq, Repr

/-- Source: DL 269/1982 [corpo] art. 77 n.º 1 (vigor 2002-04-07). The State may acquire a plot in the zone, on the
owner's request, until the start of the 3.ª fase (exploração). -/
def acquisitionAdmissible (ph : PhaseDates) (inZone ownerRequest : Bool) (requestDate : Date) : Bool :=
  inZone && ownerRequest && decide (requestDate < ph.operationStart)

/-- Source: DL 269/1982 [corpo] art. 77 n.ºs 1–2 (vigor 2002-04-07). Price: the pre-works value, within the maximum
price published for the land's class. -/
def acquisitionPrice (preWorksValue : Cents) (maxPrice : LandClass → Cents) (c : LandClass) : Cents :=
  min preWorksValue (maxPrice c)

theorem acquisitionPrice_le_max (v : Cents) (mp : LandClass → Cents) (c : LandClass) :
    acquisitionPrice v mp c ≤ mp c := by
  unfold acquisitionPrice; exact Int.min_le_right _ _

/-- Once exploração has started, no request is admissible. -/
theorem no_acquisition_after_operation (ph : PhaseDates) (z r : Bool) (t : Date) (h : ph.operationStart ≤ t) :
    acquisitionAdmissible ph z r t = false := by
  unfold acquisitionAdmissible
  have : ¬ (t < ph.operationStart) := by
    intro h'; exact absurd (Nat.lt_of_lt_of_le h' h) (Nat.lt_irrefl _)
  simp [this]

/-! ## Art. 98 — contra-ordenações -/

/-- Source: DL 269/1982 [corpo] art. 98 n.º 1 (vigor 1900-01-01). The offences a)–j). -/
inductive Offence
  | unauthorizedWorks | ignoringEmbargo | damagingInfrastructure | unauthorizedPlanting | breachingRegulations
  | noIrrigation | belowYieldStandards | obstructingInspection | unpaidFees | breachingTransferRules
  deriving DecidableEq, Repr

/-- Who the act is committed by. -/
inductive Agent | owner | usufructuary | beneficiary | precariousUser | thirdParty
  deriving DecidableEq, Repr

/-- Source: DL 269/1982 [corpo] art. 98 n.ºs 1–2 (vigor 1900-01-01). The act is a contra-ordenação when committed by
an owner, usufructuary, beneficiary or precarious user; attempt and negligence are punishable. -/
def isContraOrdenacao (_o : Offence) (a : Agent) (_attemptOrNegligence : Bool) : Bool :=
  a != .thirdParty

/-- Source: DL 269/1982 [corpo] art. 98 n.º 4 (vigor 1900-01-01). Split of the coima: 60 % State, 20 % IHERA, 20 %
managing entity (exact, in 10⁻⁵ cent). -/
def coimaToState (c : Cents) : Int := scaled c 60000
def coimaToIHERA (c : Cents) : Int := scaled c 20000
def coimaToEntity (c : Cents) : Int := scaled c 20000

theorem coima_split_total (c : Cents) :
    coimaToState c + coimaToIHERA c + coimaToEntity c = scaled c 100000 := by
  unfold coimaToState coimaToIHERA coimaToEntity scaled
  rw [← Int.mul_add, ← Int.mul_add]; rfl

/-! ## Art. 99 — accessory sanctions -/

/-- Source: DL 269/1982 [corpo] art. 99 (vigor 2002-04-07). Accessory sanctions; durations in months. -/
inductive Accessory
  | activityBan (months : Nat)
  | subsidyLoss (months : Nat)
  | seizure
  deriving DecidableEq, Repr

/-- Source: DL 269/1982 [corpo] art. 99 (vigor 2002-04-07). Lawful only for an offence of art. 98 n.º 1, when the
gravity justifies it, and for at most two years in a) and b). -/
def accessoryLawful (isArt98Offence gravityJustifies : Bool) : Accessory → Bool
  | .activityBan m => isArt98Offence && gravityJustifies && m ≤ 24
  | .subsidyLoss m => isArt98Offence && gravityJustifies && m ≤ 24
  | .seizure => isArt98Offence && gravityJustifies

theorem accessory_needs_gravity (b : Bool) (s : Accessory) : accessoryLawful b false s = false := by
  cases s <;> simp [accessoryLawful]

/-! ## Art. 102 — concession -/

/-- A candidate concessionaire. -/
structure Candidate where
  legalPerson     : Bool   -- pessoa colectiva pública ou privada
  adequateCapacity : Bool  -- capacidade técnica e financeira adequada (judgment)
  associativeOrCoop : Bool
  ownersRepresented : Nat
  irrigatorsRepresented : Nat
  isAutarquia     : Bool

/-- Source: DL 269/1982 [corpo] art. 102 n.º 1 (vigor 2002-04-07). Who can be concessionaire. -/
def eligible (c : Candidate) : Bool := c.legalPerson && c.adequateCapacity

/-- Source: DL 269/1982 [corpo] art. 102 n.º 1 (vigor 2002-04-07). Preference: associative or cooperative entities
representing the majority of the owners and of the irrigators, and local authorities. -/
def preferred (owners irrigators : Nat) (c : Candidate) : Bool :=
  eligible c &&
  ((c.associativeOrCoop && decide (owners < 2 * c.ownersRepresented) &&
      decide (irrigators < 2 * c.irrigatorsRepresented)) || c.isAutarquia)

/-- An association with the majority of owners but not of irrigators has no preference (unless an autarquia). -/
theorem owners_majority_not_enough :
    preferred 100 100 ⟨true, true, true, 80, 50, false⟩ = false := by decide

/-- Source: DL 269/1982 [corpo] art. 102 n.º 4 (vigor 2002-04-07). Clauses the contract must contain expressly. -/
structure ConcessionContract where
  grantorMayAmendRegulations : Bool
  grantorPenalties           : Bool
  suspensionConditions       : Bool
  directTakeover             : Bool
  unilateralTerminationForTypifiedSeriousBreach : Bool

def ConcessionContract.compliant (k : ConcessionContract) : Bool :=
  k.grantorMayAmendRegulations && k.grantorPenalties && k.suspensionConditions && k.directTakeover &&
  k.unilateralTerminationForTypifiedSeriousBreach

/-! ## Art. 103 — group III works -/

/-- Group of a work (only III and IV matter here). -/
inductive Group | III | IV
  deriving DecidableEq, Repr

/-- Source: DL 269/1982 [corpo] art. 103 n.ºs 1–2 (vigor 1900-01-01). Former group III works become group IV, unless
the Minister decided (on IDRHa proposal) that they are to be conceded and classified in group III. -/
def classifyFormerGroupIII (ministerialDecisionGroupIII : Bool) : Group :=
  if ministerialDecisionGroupIII then .III else .IV

/-- Source: DL 269/1982 [corpo] art. 103 n.º 2 (vigor 1900-01-01). Deadline of the ministerial decision. -/
def art103DecisionDeadline : Date := ⟨2006, 6, 30⟩

/-- Source: DL 269/1982 [corpo] art. 103 n.º 3 (vigor 1900-01-01). Joint IDRHa / INAG proposal within six months of
the date of n.º 2 (same day of the month). -/
def art103ProposalDeadline : Date := fixingDeadline art103DecisionDeadline

theorem art103_proposalDeadline_value : art103ProposalDeadline = ⟨2006, 12, 30⟩ := by decide

/-! ## Art. 104 — concession regime for works already handed over -/

/-- Source: DL 269/1982 [corpo] art. 104 n.º 2 (vigor 1900-01-01). Concession contracts within five years at most
(start event as input). -/
def art104Deadline (start : Date) : Date := ⟨start.y + 5, start.m, start.d⟩

/-- Who conserves and operates the work. -/
inductive Manager | association | concessionaire | ihera
  deriving DecidableEq, Repr

/-- Source: DL 269/1982 [corpo] art. 104 n.ºs 1–3 (vigor 1900-01-01). A work handed over to (or due to) an association
must be governed by a concession contract; once the five years are over without one, IHERA takes over automatically.
-/
def art104Manager (start today : Date) (contractSigned : Bool) : Manager :=
  if contractSigned then .concessionaire
  else if art104Deadline start < today then .ihera else .association

theorem art104_takeover (s t : Date) (h : art104Deadline s < t) : art104Manager s t false = .ihera := by
  simp [art104Manager, h]

end Law.Acts.DL_269_1982.P007
