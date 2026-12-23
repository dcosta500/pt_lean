import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 31/2006 (Sistema Petrolífero Nacional) — batch 007

## Articles formalized
Context `corpo`: 3 (definitions with a decidable content: o), e)/f), g)/h), b)), 12-A n.º 1,
3 a), 4, 5, 6 (separation; capital caps), 12-E (certification: suspension, caducity, revocation, renunciation,
inhibition), 12-F (bank guarantee of 3 000 000 €), 23-B n.º 2 a) (10-day communication), 24 n.º 1, 2 a), 4 a)
(third-party access; 30-day reporting; 10 % short-term reserve), 32 n.º 4, 5 (ENMC participation for one year),
34-A (public interest), 40-A (12-hour provisional suspension), 40-B (coima frames, negligence, attempt), 40-C
(accessory sanctions; five-year interdiction), 40-E (split of the coimas).
Triaged: none (empty triage file).

## Modelling choices and readings
* Money in cents (`Law.Cents`); shares and percentages in milli-percent (`Law.Rate`, 100 % = 100000).
* Art. 3 o): "capacidade superior a 60.000 m3 ou 8.000 toneladas, consoante se trate de produtos de petróleo ou de
  GPL" is read as: GPL storage is measured in tonnes (> 8 000 t), every other product in m³ (> 60 000 m³). GPL is
  itself a "produto de petróleo" under al. v), so the "consoante" contrast only makes sense with GPL taken out of the
  first branch; this is a reading. Capacity in whole m³ / tonnes; "superior" is strict.
* Deadlines: "no prazo de N dias" / "no período máximo de 30 dias após a sua ocorrência" are calendar days counted
  with `Date.addDays` from the trigger, last day included. Art. 23-B n.º 2 a) does not say what starts the 10 days;
  it is read as the detection of the irregularity (the end of the audit is the other plausible trigger: an input).
* Months/years: same day N months/years later, clamped to the last day of the month (`addMonths`, `addYears`).
* Art. 12-E n.º 6: the four months are counted back from the effect date (`Law.Prazos.mesesAntes`):
  the last day is the corresponding one, or the end of that month.
* Art. 12-E n.º 5 c): "grave, reiterado ou revelador de risco sério" is a disjunction of three judgment inputs.
* Art. 12-E n.º 8 applies only to revocation "nos termos do n.º 5"; revocation after renunciation (n.º 6) carries no
  inhibition (theorem `renunciation_no_inhibition`). Whether a revocation under art. 12-F n.º 7 (guarantee not
  replenished) triggers the five-year inhibition depends on whether it is read as n.º 5 b) ("incumprimento das
  condições da certificação": the guarantee is a precondition of certification, art. 12-F n.º 1) or as one of the
  "outras situações previstas na lei" of n.º 5. Both readings are encoded (`GuaranteeRevocationReading`) and the
  theorem `guarantee_revocation_readings_differ` shows they differ. Not claimed as a finding: the "pode" in n.º 5 and
  the cross-reference "nos termos do artigo 12.º-E" leave room for the first reading.
* Art. 12-A n.º 5: caps on holders that exercise refining, storage or pipeline transport. Holdings by other persons
  (e.g. pure commercializers or distributors) are not capped by n.º 5 (theorem `commercializer_uncapped`): n.º 1
  only requires legal independence from them. Noted, not claimed as a finding (the legislature chose which
  activities to cap). N.º 6: gas/electricity transporters may hold nothing.
* Art. 40-B n.º 6: "especialmente atenuada" is applied with DL 433/82 art. 18 n.º 3 (limits halved), defined locally.
  Attempt by negligence is not modelled.
* Art. 40-C n.º 2 raises the interdiction (RGCO art. 21 n.º 1 b)) to five years; the other accessory sanctions keep
  the RGCO art. 21 n.º 2 maximum of two years (as read from the DB text of DL 433/82, vigor 1995-10-01).

## Findings
None.

## Notes (not findings)
* DB artefact: the text of art. 12-F in the DB also carries art. 12-G (information sharing AT → DGEG/ENSE). Art. 12-G
  is not in this batch's label and is not formalized here.
* Art. 40-B n.º 1 f) and h) both sanction the art. 24-C information duties for overlapping groups of actors (same
  frame, so harmless). Al. g) names only the obligations of art. 24 n.º 1; whether the duties of art. 24 n.º 2 and 4
  (30-day reporting, 10 % reserve) are covered depends on reading n.º 2 ("Para efeitos do disposto no número
  anterior") as part of the n.º 1 regime. Encoded as an input.
* Art. 24 n.º 2 and 4 speak of "produtos petrolíferos" while n.º 1 covers crude oil too; the 10 % reserve is encoded
  as applying to every public-interest installation, with a flag for the narrow reading.
* Art. 3 and 23-B name the ENMC, E.P.E., while art. 12-E n.º 9 and 12-G name the ENSE, E. P. E. (consolidation
  artefact of the renaming).

## Left out
Art. 3 definitions without a decidable content (a, c, d, i–n, p–z: descriptive); art. 12-A n.º 2, 3 b), c);
art. 12-E n.º 9; art. 12-F n.º 8; art. 23-B n.º 1, 2 b), c), 3; art. 24 n.º 2 b), c), 3, 5–8; art. 32 n.º 1–3;
art. 40-A n.º 3; art. 40-B n.º 2–4 (personal liability: no computable content beyond the attenuation flag) —
programmatic, organisational or descriptive.
-/

namespace Law.Acts.DL_31_2006.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Calendar helpers -/

/-- Same day `n` months later; if that day does not exist, the last day of that month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let m0 := t.m - 1 + n
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Calendar-day deadline, last day included. -/
def withinDays (trigger act : Date) (n : Nat) : Bool := decide (act ≤ trigger.addDays n)

/-! ## Art. 3 — Definitions -/

/-- Product stored, for the size test of art. 3 o). -/
inductive Product | gpl | otherPetroleum
  deriving DecidableEq, Repr

/-- A storage installation, as far as art. 3 o) needs. Capacity in m³ (non-GPL) or tonnes (GPL). -/
structure StorageInstallation where
  product : Product
  capacity : Nat
  atMaritimeTerminalOrRefinery : Bool
  connectedToIt : Bool
  deriving Repr

/-- Source: DL 31/2006 [corpo] art. 3 o) (vigor 2027-01-04). «Grandes instalações de armazenamento»: capacity
strictly above 60 000 m³ (petroleum products) or 8 000 t (GPL), located at and connected to a maritime terminal or
refinery. -/
def isLargeStorage (s : StorageInstallation) : Bool :=
  (match s.product with
   | .otherPetroleum => decide (s.capacity > 60000)
   | .gpl => decide (s.capacity > 8000))
  && s.atMaritimeTerminalOrRefinery && s.connectedToIt

/-- Source: DL 31/2006 [corpo] art. 3 b) (vigor 2027-01-04). «Centros de operação logística»: large storage
installations linked to maritime terminals or refineries by pipeline transport systems. -/
def isLogisticsCentre (s : StorageInstallation) (linkedByPipeline : Bool) : Bool :=
  isLargeStorage s && linkedByPipeline

/-- Purpose of a purchase of petroleum products. -/
inductive Purpose | ownDomestic | ownProfessional | resale
  deriving DecidableEq, Repr

/-- Source: DL 31/2006 [corpo] art. 3 f) (vigor 2027-01-04). «Cliente final»: buys for own consumption. -/
def isFinalClient : Purpose → Bool
  | .ownDomestic | .ownProfessional => true
  | .resale => false

/-- Source: DL 31/2006 [corpo] art. 3 e) (vigor 2027-01-04). «Cliente doméstico»: final client buying for domestic
consumption, excluding commercial or professional activities. -/
def isDomesticClient (p : Purpose) : Bool := isFinalClient p && p == .ownDomestic

/-- Source: DL 31/2006 [corpo] art. 3 g) (vigor 2027-01-04). «Comercialização grossista»: buying and selling crude
or products, excluding sale to final clients. A sale is wholesale iff the buyer is not a final client. -/
def isWholesaleSale (buyer : Purpose) : Bool := !isFinalClient buyer

/-- Source: DL 31/2006 [corpo] art. 3 h) (vigor 2027-01-04). «Comercialização retalhista»: buying from wholesalers to
sell to final clients. -/
def isRetailActivity (boughtFromWholesaler : Bool) (buyer : Purpose) : Bool :=
  boughtFromWholesaler && isFinalClient buyer

/-- Every domestic client is a final client (e) ⊂ f)). -/
theorem domestic_is_final (p : Purpose) : isDomesticClient p = true → isFinalClient p = true := by
  cases p <;> decide

/-- Wholesale (g) and retail (h) sales never overlap: a sale to a final client is not wholesale. -/
theorem wholesale_retail_disjoint (b : Bool) (p : Purpose) :
    ¬ (isWholesaleSale p = true ∧ isRetailActivity b p = true) := by
  cases b <;> cases p <;> decide

/-- The two thresholds of al. o) are on different scales: a GPL store of 10 000 t is large, a non-GPL store of the
same nominal 10 000 m³ is not. -/
theorem gpl_threshold_lower :
    isLargeStorage ⟨.gpl, 10000, true, true⟩ = true ∧
    isLargeStorage ⟨.otherPetroleum, 10000, true, true⟩ = false := by decide

/-! ## Art. 12-A — Legal and ownership separation -/

/-- Activities of a participant in the SPN relevant to art. 12-A. -/
structure Activities where
  refining : Bool := false
  storage : Bool := false
  pipelineTransport : Bool := false
  pipelineDistribution : Bool := false
  commercialization : Bool := false
  gasOrElectricityTransport : Bool := false
  gasOrElectricityOther : Bool := false
  deriving Repr

/-- Source: DL 31/2006 [corpo] art. 12-A n.º 1 (vigor 2015-10-20). Storage and pipeline transport must be exercised
by an entity legally independent from refining, pipeline distribution or commercialization: one legal entity may not
combine them. -/
def legalSeparationOk (a : Activities) : Bool :=
  !((a.storage || a.pipelineTransport) &&
    (a.refining || a.pipelineDistribution || a.commercialization))

/-- Source: DL 31/2006 [corpo] art. 12-A n.º 3 a), n.º 4 (vigor 2015-10-20). An executive or supervisory officer of a
storage/pipeline entity is barred from the organs or structures of, or from serving, firms doing refining, pipeline
distribution, commercialization, or gas/electricity activities; the exercise of the shareholder function is
excepted. -/
def officerImpedimentBreached (otherFirm : Activities) (sitsOnOrganOrServes isShareholderFunctionOnly : Bool) :
    Bool :=
  let barredFirm := otherFirm.refining || otherFirm.pipelineDistribution || otherFirm.commercialization ||
    otherFirm.gasOrElectricityTransport || otherFirm.gasOrElectricityOther
  barredFirm && sitsOnOrganOrServes && !isShareholderFunctionOnly

/-- A holder of capital of an expropriated public-interest installation under concession. Share in milli-percent. -/
structure Holder where
  acts : Activities
  share : Rate
  deriving Repr

/-- Source: DL 31/2006 [corpo] art. 12-A n.º 5 a), b) (vigor 2015-10-20). Holders exercising refining, storage or
pipeline transport of crude or products are "capped": ≤ 20 % each. -/
def isCapped (h : Holder) : Bool := h.acts.refining || h.acts.storage || h.acts.pipelineTransport

/-- Sum of shares of capped holders. -/
def cappedTotal : List Holder → Rate
  | [] => 0
  | h :: hs => (if isCapped h then h.share else 0) + cappedTotal hs

/-- Source: DL 31/2006 [corpo] art. 12-A n.º 5 a), b), n.º 6 (vigor 2015-10-20). Ownership rules of the public
service concession after expropriation: each capped holder ≤ 20 %, capped holders together ≤ 45 %, and no
gas/electricity transporter holds any share. -/
def ownershipOk (hs : List Holder) : Bool :=
  hs.all (fun h => !isCapped h || decide (h.share ≤ 20000)) &&
  decide (cappedTotal hs ≤ 45000) &&
  hs.all (fun h => !h.acts.gasOrElectricityTransport || decide (h.share ≤ 0))

/-- Three refiners at the maximal 20 % each break the 45 % global cap; two fit. So the global cap binds before the
individual cap from the third capped holder on. -/
theorem three_refiners_at_cap_fail :
    ownershipOk [⟨{ refining := true }, 20000⟩, ⟨{ refining := true }, 20000⟩] = true ∧
    ownershipOk [⟨{ refining := true }, 20000⟩, ⟨{ refining := true }, 20000⟩,
      ⟨{ refining := true }, 5000⟩, ⟨{}, 55000⟩] = true ∧
    ownershipOk [⟨{ refining := true }, 20000⟩, ⟨{ refining := true }, 20000⟩,
      ⟨{ refining := true }, 20000⟩, ⟨{}, 40000⟩] = false := by decide

/-- A pure commercializer is not capped by n.º 5: it may hold the whole concession capital. -/
theorem commercializer_uncapped :
    ownershipOk [⟨{ commercialization := true }, 100000⟩] = true := by decide

/-! ## Art. 12-E — Certification -/

/-- Source: DL 31/2006 [corpo] art. 12-E n.º 2 (vigor 2027-01-04). Suspension on request and with authorization, for
at most three years: the requested end date must not be after start + 3 years. -/
def suspensionOk (requested authorized : Bool) (start finish : Date) : Bool :=
  requested && authorized && decide (finish ≤ addYears start 3)

/-- Facts that cause caducity. -/
inductive CaducityEvent | death | dissolution | cessation | liquidationApprovedInInsolvency
  deriving DecidableEq, Repr

/-- Source: DL 31/2006 [corpo] art. 12-E n.º 3, 4 (vigor 2027-01-04). Certification lapses on death, dissolution,
cessation of activity, or approval of liquidation in insolvency proceedings. -/
def lapses (events : List CaducityEvent) : Bool := !events.isEmpty

/-- Grounds for revocation by the DGEG. -/
structure RevocationFacts where
  falseDeclarations : Bool := false
  breachOfConditions : Bool := false
  breachOfDuties : Bool := false
  breachGrave : Bool := false
  breachReiterated : Bool := false
  breachSeriousRisk : Bool := false
  otherLegalGround : Bool := false
  deriving Repr

/-- Source: DL 31/2006 [corpo] art. 12-E n.º 5 a), b), c) (vigor 2027-01-04). Grounds under n.º 5 itself: false
declarations; breach of certification conditions; breach of activity duties (tax, renewable incorporation,
compensations) that is grave, reiterated or reveals serious risk. -/
def n5Ground (f : RevocationFacts) : Bool :=
  f.falseDeclarations || f.breachOfConditions ||
  (f.breachOfDuties && (f.breachGrave || f.breachReiterated || f.breachSeriousRisk))

/-- Source: DL 31/2006 [corpo] art. 12-E n.º 5 (vigor 2027-01-04). DGEG may revoke ("pode") on a n.º 5 ground or on
"outras situações previstas na lei". -/
def mayRevoke (f : RevocationFacts) : Bool := n5Ground f || f.otherLegalGround

/-- Source: DL 31/2006 [corpo] art. 12-E n.º 6 (vigor 2027-01-04); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. Revocation on renunciation filed via the electronic platform at
least four months before the intended effect date. -/
def renunciationOnTime (viaPlatform : Bool) (filed effect : Date) : Bool :=
  viaPlatform && decide (filed ≤ mesesAntes effect 4)

/-- Notice on 31 October for 28 February: the last day was 28 October. -/
example : renunciationOnTime true ⟨2028, 10, 31⟩ ⟨2029, 2, 28⟩ = false := by decide

/-- Basis of an actual revocation. -/
inductive RevocationBasis | n5 | renunciation | otherLaw
  deriving DecidableEq, Repr

/-- Source: DL 31/2006 [corpo] art. 12-E n.º 8 (vigor 2027-01-04). Revocation under n.º 5 bars the holder, its
directors/managers and its group/participated entities from the activity for five years; returns the end of the bar.
-/
def inhibitionUntil (basis : RevocationBasis) (revokedOn : Date) : Option Date :=
  match basis with
  | .n5 => some (addYears revokedOn 5)
  | _ => none

/-- Source: DL 31/2006 [corpo] art. 12-E n.º 7 (vigor 2027-01-04). Certification is personal and non-transferable,
except in corporate restructuring. -/
def transferAllowed (corporateRestructuring : Bool) : Bool := corporateRestructuring

/-- Renouncing never triggers the five-year bar. -/
theorem renunciation_no_inhibition (d : Date) : inhibitionUntil .renunciation d = none := rfl

/-- A duty breach that is neither grave, reiterated nor risky is not a n.º 5 c) ground. -/
theorem minor_breach_not_ground :
    n5Ground { breachOfDuties := true } = false := by decide

/-! ## Art. 12-F — Bank guarantee of commercializers -/

/-- Source: DL 31/2006 [corpo] art. 12-F n.º 1 (vigor 2027-01-04). Amount of the autonomous bank guarantee:
3 000 000 €, in cents. -/
def guaranteeAmount : Cents := 300000000

/-- Source: DL 31/2006 [corpo] art. 12-F n.º 1, 3 (vigor 2027-01-04). Certification and the exercise of the
commercialization activity require a valid autonomous bank guarantee of at least 3 000 000 €, at all times. -/
def guaranteeOk (autonomousBankGuarantee valid : Bool) (amount : Cents) : Bool :=
  autonomousBankGuarantee && valid && decide (amount ≥ guaranteeAmount)

/-- Source: DL 31/2006 [corpo] art. 12-F n.º 4, 5 (vigor 2027-01-04). DGEG may call the guarantee, totally or
partially, on breach of the obligations of n.º 2; the amount called is at most the guarantee and is set by the
amount/gravity of the breaches (input). Returns the amount called, or `none` when no call is allowed. -/
def callGuarantee (breach : Bool) (guarantee requested : Cents) : Option Cents :=
  if breach && decide (0 < requested) then some (min requested guarantee) else none

/-- Source: DL 31/2006 [corpo] art. 12-F n.º 6, 7 (vigor 2027-01-04). After a call, the shortfall must be restored
within the period set by DGEG; failure is sufficient ground for revocation under art. 12-E. -/
def revocationGroundForNonRestoration (called : Bool) (deadline : Date) (restoredOn : Option Date) : Bool :=
  called && match restoredOn with
    | none => true
    | some d => !decide (d ≤ deadline)

/-- Two readings of how a revocation under art. 12-F n.º 7 is classified for art. 12-E n.º 8. -/
inductive GuaranteeRevocationReading | asBreachOfConditions | asOtherLegalGround
  deriving DecidableEq, Repr

/-- Source: DL 31/2006 [corpo] art. 12-F n.º 7 (vigor 2027-01-04). Basis of the revocation for non-restoration of
the guarantee, depending on the reading. -/
def guaranteeRevocationBasis : GuaranteeRevocationReading → RevocationBasis
  | .asBreachOfConditions => .n5
  | .asOtherLegalGround => .otherLaw

/-- The readings differ: only the "breach of conditions" reading carries the five-year bar. -/
theorem guarantee_revocation_readings_differ (d : Date) :
    (inhibitionUntil (guaranteeRevocationBasis .asBreachOfConditions) d).isSome = true ∧
    inhibitionUntil (guaranteeRevocationBasis .asOtherLegalGround) d = none := ⟨rfl, rfl⟩

/-- A call never exceeds the guarantee. -/
theorem call_le_guarantee (b : Bool) (g r c : Cents) (h : callGuarantee b g r = some c) : c ≤ g := by
  unfold callGuarantee at h
  split at h
  · cases h; exact Int.min_le_right _ _
  · cases h

/-! ## Art. 23-B — Transparency -/

/-- Source: DL 31/2006 [corpo] art. 23-B n.º 2 a) (vigor 2015-10-20). ENMC communicates every irregularity found in
the audits to the competent entities within 10 days (counted here from `trigger`, read as the detection). -/
def irregularityCommunicatedOnTime (trigger communicated : Date) : Bool := withinDays trigger communicated 10

/-! ## Art. 24 — Access to public-interest installations -/

/-- Source: DL 31/2006 [corpo] art. 24 n.º 1 (vigor 2015-10-20). Holders of public-interest pipeline or storage
installations (art. 34-A) must grant negotiated access on non-discriminatory, transparent, objective terms with
published prices. -/
def accessDutyMet (publicInterest negotiated nonDiscriminatory transparent objective pricesPublished : Bool) : Bool :=
  !publicInterest || (negotiated && nonDiscriminatory && transparent && objective && pricesPublished)

/-- Source: DL 31/2006 [corpo] art. 24 n.º 2 a) (vigor 2015-10-20). Access requests, contracts, prices, terms and
their changes must be communicated to ENMC within at most 30 days of their occurrence. -/
def accessEventReportedOnTime (occurred reported : Date) : Bool := withinDays occurred reported 30

/-- Source: DL 31/2006 [corpo] art. 24 n.º 4 a) (vigor 2015-10-20). Public-interest installations must reserve at
least 10 % of capacity for short-term uses. `narrowReading`: the duty is limited to installations for petroleum
products (wording of n.º 4), so a crude-only installation is exempt. -/
def shortTermReserveOk (publicInterest crudeOnly narrowReading : Bool) (capacity reservedShortTerm : Nat) : Bool :=
  !publicInterest || (narrowReading && crudeOnly) || decide (10 * capacity ≤ 100 * reservedShortTerm)

/-! ## Art. 32 — Logistics centres -/

/-- Source: DL 31/2006 [corpo] art. 32 n.º 5 (vigor 2015-10-20). ENMC's holding in a logistics-centre company lasts
one year from its commercial registration; it may be held later only under an extension by despacho of the energy
minister in duly reasoned exceptional cases (end date of the extension given as input). -/
def enmcHoldingAllowed (registered today : Date) (extensionUntil : Option Date) : Bool :=
  decide (today ≤ addYears registered 1) ||
  match extensionUntil with
  | some e => decide (today ≤ e)
  | none => false

/-- Source: DL 31/2006 [corpo] art. 32 n.º 4 (vigor 2015-10-20). The impediments of art. 12-A n.º 3 apply to the
companies owning logistics centres. -/
def logisticsCentreOfficerImpedimentBreached := officerImpedimentBreached

/-! ## Art. 34-A — Public interest -/

/-- Source: DL 31/2006 [corpo] art. 34-A n.º 1, 2, 3 (vigor 2015-10-20). A storage installation may be declared of
public interest when it is a logistics centre or large storage installation (art. 3 b), o)) without viable
alternatives, by the energy minister on ENMC's proposal after consulting the CNC and the Competition Authority. -/
def mayBeDeclaredPublicInterest (s : StorageInstallation) (linkedByPipeline noViableAlternative byMinister
    enmcProposal cncConsulted adcConsulted : Bool) : Bool :=
  (isLargeStorage s || isLogisticsCentre s linkedByPipeline) && noViableAlternative &&
  byMinister && enmcProposal && cncConsulted && adcConsulted

/-- Source: DL 31/2006 [corpo] art. 34-A n.º 4 (vigor 2015-10-20). The Competition Authority gives its opinion within
at most 30 days. -/
def adcOpinionOnTime (consulted opinion : Date) : Bool := withinDays consulted opinion 30

/-- Source: DL 31/2006 [corpo] art. 34-A n.º 5 (vigor 2015-10-20). An installation is of public interest if it is
one of the existing CLC installations (art. 3 p)), declared by law, or if it was declared under n.º 1–3. -/
def isPublicInterest (existingClcInstallation declaredUnderN3 : Bool) : Bool :=
  existingClcInstallation || declaredUnderN3

/-- A logistics centre is always a large storage installation, so al. b) adds nothing to al. o) in n.º 2. -/
theorem logistics_centre_is_large (s : StorageInstallation) (l : Bool) :
    isLogisticsCentre s l = true → isLargeStorage s = true := by
  unfold isLogisticsCentre; cases isLargeStorage s <;> simp

/-- The CLC installations are of public interest whatever their size. -/
theorem clc_public_interest_regardless_of_size (s : StorageInstallation) :
    isPublicInterest true false = true ∧ (isLargeStorage s = false → isPublicInterest true false = true) :=
  ⟨rfl, fun _ => rfl⟩

/-! ## Art. 40-A — Provisional suspension -/

/-- Source: DL 31/2006 [corpo] art. 40-A n.º 1, 2 (vigor 2015-10-20). During inspection, the activity may be
suspended immediately for at most 12 hours, while indispensable for gathering evidence or identifying the agents, or
when the safety of persons and goods is at stake. -/
def provisionalSuspensionOk (duringInspection indispensable gatheringEvidence identifyingAgents safetyAtStake : Bool)
    (hours : Nat) : Bool :=
  duringInspection && decide (hours ≤ 12) &&
  ((indispensable && (gatheringEvidence || identifyingAgents)) || safetyAtStake)

/-! ## Art. 40-B — Coimas -/

/-- Kind of offender. -/
inductive Offender | natural | legal
  deriving DecidableEq, Repr

/-- Form of the offence. -/
inductive Form | intentional | negligent | attempt
  deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 18 n.º 3 (vigor 1995-10-01). Special attenuation halves both limits of the
coima. -/
def speciallyAttenuated (frame : Cents × Cents) : Cents × Cents := (frame.1 / 2, frame.2 / 2)

/-- Source: DL 31/2006 [corpo] art. 40-B n.º 1 (vigor 2027-01-04). Base frame for every offence of al. a) to i):
1 000 € – 50 000 € (natural persons), 5 000 € – 1 000 000 € (legal persons), in cents. -/
def baseFrame : Offender → Cents × Cents
  | .natural => (100000, 5000000)
  | .legal => (500000, 100000000)

/-- Source: DL 31/2006 [corpo] art. 40-B n.º 5, 6 (vigor 2027-01-04). Negligence halves the limits; attempt is
punished with the frame of the consummated offence, specially attenuated (DL 433/82 art. 18 n.º 3: halved). -/
def coimaFrame (o : Offender) : Form → Cents × Cents
  | .intentional => baseFrame o
  | .negligent => ((baseFrame o).1 / 2, (baseFrame o).2 / 2)
  | .attempt => speciallyAttenuated (baseFrame o)

/-- Source: DL 31/2006 [corpo] art. 40-B n.º 4 (vigor 2027-01-04). Directors may be specially attenuated when,
cumulatively, they were not directly in charge of the area and are liable only for not stopping a known (or knowable)
infringement. -/
def directorAttenuationAvailable (notDirectlyResponsible liableOnlyForNotStopping : Bool) : Bool :=
  notDirectlyResponsible && liableOnlyForNotStopping

/-- Source: DL 31/2006 [corpo] art. 40-B n.º 1 (vigor 2027-01-04). A coima is within the frame. -/
def coimaInFrame (o : Offender) (f : Form) (amount : Cents) : Bool :=
  decide ((coimaFrame o f).1 ≤ amount) && decide (amount ≤ (coimaFrame o f).2)

/-- With the RGCO halving, the attempt frame coincides with the negligence frame. -/
theorem attempt_eq_negligence (o : Offender) : coimaFrame o .attempt = coimaFrame o .negligent := by
  cases o <;> rfl

/-- The legal-person minimum (5 000 €) is above the natural-person minimum, but the natural-person maximum
(50 000 €) is above the legal-person minimum: the frames overlap. -/
theorem frames_overlap : coimaInFrame .natural .intentional 1000000 = true ∧
    coimaInFrame .legal .intentional 1000000 = true := by decide

/-! ## Art. 40-C — Accessory sanctions -/

/-- Source: DL 433/1982 [corpo] art. 21 n.º 2 (vigor 1995-10-01). Accessory sanctions b) to g) last at most two years
from the final conviction. -/
def rgcoAccessoryMaxYears : Nat := 2

/-- Accessory sanctions of DL 433/82 art. 21 n.º 1. -/
inductive Accessory | forfeiture | interdiction | subsidyLoss | fairsBan | tendersBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 31/2006 [corpo] art. 40-C n.º 1, 2 (vigor 2027-01-04). Maximum duration in years of an accessory
sanction applied under this decree-law: interdiction up to five years; the others keep the RGCO maximum;
forfeiture has no duration. -/
def accessoryMaxYears : Accessory → Option Nat
  | .forfeiture => none
  | .interdiction => some 5
  | _ => some rgcoAccessoryMaxYears

/-- Source: DL 31/2006 [corpo] art. 40-C n.º 1, 2 (vigor 2027-01-04). An accessory sanction is lawful if justified
by gravity and guilt and, when it has a duration, ends no later than the maximum counted from the final decision. -/
def accessoryOk (s : Accessory) (justifiedByGravityAndGuilt : Bool) (finalDecision ends : Date) : Bool :=
  justifiedByGravityAndGuilt &&
  match accessoryMaxYears s with
  | none => true
  | some n => decide (ends ≤ addYears finalDecision n)

/-- The interdiction ceiling (40-C) matches the inhibition period after a n.º 5 revocation (12-E n.º 8). -/
theorem interdiction_matches_inhibition (d : Date) :
    inhibitionUntil .n5 d = (accessoryMaxYears .interdiction).map (addYears d) := rfl

/-! ## Art. 40-E — Destination of the coimas -/

/-- Recipients of the coimas. -/
inductive Recipient | state | enmc | dgeg
  deriving DecidableEq, Repr

/-- Source: DL 31/2006 [corpo] art. 40-E a), b), c) (vigor 2015-10-20). Share of the coimas in milli-percent: 60 %
State, 30 % ENMC, 10 % DGEG. -/
def coimaShare : Recipient → Rate
  | .state => 60000
  | .enmc => 30000
  | .dgeg => 10000

/-- The shares add up to exactly 100 %, so for any total the parts add up to the whole. -/
theorem coima_shares_total (total : Cents) :
    scaled total (coimaShare .state) + scaled total (coimaShare .enmc) + scaled total (coimaShare .dgeg) =
    scaled total 100000 := by
  simp only [scaled, coimaShare]; omega

end Law.Acts.DL_31_2006.P007
