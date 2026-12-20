import Law.Common

/-!
# DL 194/2006 — vine propagating material (materiais vitícolas), batch 007

## Articles formalized ([decreto])
3 (definitions: variety conditions, material categories and their provenance, lot, marketing),
12 (producer registration: validity, automatic renewal, cancellation effects, 30-day notice),
14 (inscription of mother vineyards and nurseries: deadlines, documents, lot code),
20 (authorised inspectors: no private benefit, minimum supervision 15 % / 5 %, cancellation, annulment),
21 n.º 3 (random post-harvest inspection of at least 5 % of approved lots),
28 (supplier registration: requirement to market, conditions, filing channel),
29 (supplier registration: validity, renewal, cancellation effects, 30-day notice),
38 (accessory sanctions, two-year ceiling for b) to f)).

Triaged: art. 39 (competence only, `organisational`).

## Modelling choices and readings
* Judgment facts ("métodos geralmente admitidos", "instalações adequadas", "gravidade da infracção") are Bool inputs.
* Art. 3 k)–n): each category is a conjunction of four conditions; provenance is the only one that differs in
  structure (initial ← selected vine; base ← initial; certified ← base or initial; standard: no provenance condition,
  only varietal identity and purity). Initial material needs an official *inspection*; the others accept
  inspection *or* official supervision.
* Art. 3 w): the examples i)–ii) are read as deemed non-marketing; a service provider that acquires title falls back
  to the general test.
* Art. 12 / 29 n.º 1: validity in year `y` = year of attribution, or every intermediate year renewed (n.º 2 a) and b)
  cumulative). Once a renewal fails the registration does not revive (`valid_stays_lost`).
* Art. 12 / 29 n.º 3 grants post-cancellation marketing of earlier material only when the cancellation was for
  n.º 2 a); a cancellation for unpaid fees (n.º 2 b)) is not covered (`fee_cancel_no_old_stock`).
* Art. 12 / 29 n.º 5: 30 calendar days from the occurrence.
* Art. 14 n.º 2 c) and d) give a day and month without a year; read as the year of plantation. "Até um mês antes"
  (a)) = same day of the previous month, clamped to month length; "uma semana após" (d)) = +7 days.
* Art. 14 n.º 9 b) nursery lot code = last digit of year (1) + nursery (2) + parcel (3), encoded as a 6-digit number.
* Art. 20 n.º 5: "pelo menos nas seguintes proporções" read as supervised × 100 ≥ pct × inspections (no rounding).
* Art. 38 n.º 2: duration counted from the conviction decision, in calendar years.

## Notes (not findings)
* Art. 29 n.º 2 says "cumprimento pelos produtores" and n.º 3 "materiais produzidos" in the supplier article: copied
  from art. 12; read as "fornecedores" / "materiais adquiridos". Changes nothing operative.
* Art. 14 n.º 9 b): the nursery code uses one year digit, so codes recur every 10 years (`nursery_code_period_10`);
  harmless if the platform keeps the year elsewhere.
* Art. 20 (unamended original text) still names the DGPC and the "director-geral de Protecção das Culturas"; art. 39
  likewise names the "DRA" and refers to "alíneas a) a d)" / "e) a g)" of art. 37, which since 2021 has n.º 1 a)–g)
  and n.º 2 a)–c). Competence only (triaged).
* Art. 14 n.º 2: a certified mother vineyard may be inscribed after planting (deadline 30 June), whereas initial/base
  ones must be inscribed a month before (`certified_after_planting_ok`). Different regimes by design.

## Findings
* Art. 20 n.º 5 «As inspecções previstas no n.º 2 do artigo seguinte, quando realizadas pelos
  técnicos autorizados, são submetidas a supervisão oficial pelo menos nas seguintes proporções»:
  art. 21 n.º 2 was revoked by DL 78/2020 (in force 2020-09-30) while art. 20 was left unamended, so
  n.º 5 refers to a number that is now «(Revogado.)». Read literally, the set of inspections subject
  to the 15 % / 5 % minimum is empty and the minimum is met with any supervision
  (`supervision_minimum_void_after_2020`); the module models that literal effect but does not take
  it as the law's consequence, because art. 20 n.º 4 c) («São sujeitos a supervisão oficial») keeps
  the general duty and art. 21 n.º 1 now sets the periodicity of inspections by anexo II. What
  stands is the reference to a revoked number.

## Left out
Art. 3 a), c), g)–j), o)–p), r)–v), x) (pure vocabulary), art. 12 / 29 n.º 6 and art. 28 n.º 5–7 (procedure), the
technical content of anexos II–V.
-/

namespace Law.Acts.DL_194_2006.P007

open Law

/-! ### Art. 3 — definitions -/

/-- Source: DL 194/2006 [decreto] art. 3 b) (vigor 2020-09-30). A variety needs all three conditions i)–iii). -/
def isVariety (definedByGenotype distinctByOneCharacter propagableUnchanged : Bool) : Bool :=
  definedByGenotype && distinctByOneCharacter && propagableUnchanged

/-- Categories of viticultural material. -/
inductive Category | initial | base | certified | standard
  deriving DecidableEq, Repr

/-- Where the material comes from. -/
inductive Origin | selectedVine | material (c : Category) | other
  deriving DecidableEq, Repr

/-- What the material is destined for. -/
inductive Use | baseOrCertifiedProduction | certifiedProduction | grapePlantations | other
  deriving DecidableEq, Repr

structure MaterialFacts where
  origin : Origin
  use : Use
  generallyAcceptedMethods : Bool   -- k) i) / l) i)
  varietalIdentityPurity : Bool     -- n) i)
  meetsRequirements : Bool          -- iii)
  officialInspection : Bool         -- iv)
  officialSupervision : Bool        -- iv) (not for initial)
  deriving Repr

/-- Source: DL 194/2006 [decreto] art. 3 k) l) m) n) (vigor 2020-09-30). Whether material qualifies for a category
(four cumulative conditions; provenance chain initial → base → certified, certified also directly from initial). -/
def qualifies (c : Category) (f : MaterialFacts) : Bool :=
  match c with
  | .initial => f.origin == .selectedVine && f.generallyAcceptedMethods
      && f.use == .baseOrCertifiedProduction && f.meetsRequirements && f.officialInspection
  | .base => f.origin == .material .initial && f.generallyAcceptedMethods
      && f.use == .certifiedProduction && f.meetsRequirements
      && (f.officialInspection || f.officialSupervision)
  | .certified => (f.origin == .material .base || f.origin == .material .initial)
      && f.use == .grapePlantations && f.meetsRequirements
      && (f.officialInspection || f.officialSupervision)
  | .standard => f.varietalIdentityPurity
      && f.use == .grapePlantations && f.meetsRequirements
      && (f.officialInspection || f.officialSupervision)

/-- Initial material cannot rest on official supervision alone. -/
theorem initial_needs_inspection (f : MaterialFacts) (h : f.officialInspection = false) :
    qualifies .initial f = false := by
  simp [qualifies, h]

/-- Standard is the only category with no provenance condition: it qualifies from any origin. -/
theorem standard_any_origin (f : MaterialFacts) (o : Origin) :
    qualifies .standard { f with origin := o } = qualifies .standard f := by
  simp [qualifies]

/-- Certified material whose origin is itself certified (or standard) never qualifies. -/
theorem certified_not_from_certified (f : MaterialFacts)
    (h : f.origin = .material .certified ∨ f.origin = .material .standard) :
    qualifies .certified f = false := by
  rcases h with h | h <;> simp [qualifies, h]

/-- Source: DL 194/2006 [decreto] art. 3 q) (vigor 2020-09-30). A lot: initial/base from a single parcel;
certified/standard from one or several parcels of the same site and producer. -/
def lotParcelsOk (c : Category) (parcels : List Nat) (sameSiteAndProducer : Bool) : Bool :=
  match parcels with
  | [] => false
  | p :: ps =>
    match c with
    | .initial | .base => ps.all (· == p)
    | .certified | .standard => sameSiteAndProducer

/-- Recipient of a transfer of material. -/
inductive Recipient | researchOrControlBody | serviceProvider (acquiresTitle : Bool) | other
  deriving DecidableEq, Repr

/-- Source: DL 194/2006 [decreto] art. 3 w) (vigor 2020-09-30). Marketing: transfer to a third party, paid or not,
aimed at commercial exploitation, minus the deemed exchanges i) (research/control bodies) and ii) (service providers
that do not acquire title). -/
def isMarketing (toThirdParty forCommercialExploitation : Bool) (r : Recipient) : Bool :=
  let deemedExempt := match r with
    | .researchOrControlBody => true
    | .serviceProvider t => !t
    | .other => false
  toThirdParty && forCommercialExploitation && !deemedExempt

theorem provider_with_title_not_exempt (b : Bool) :
    isMarketing true b (.serviceProvider true) = b := by
  cases b <;> rfl

/-! ### Art. 12 / 29 — registration validity and renewal -/

/-- Source: DL 194/2006 [decreto] art. 12 n.º 2 (vigor 2020-09-30). Producer renewal: compliance with art. 11 n.º 2
and the decree (a)) and payment of the art. 35 fees (b)), cumulatively. -/
def producerRenewalOk (compliant feesPaid : Bool) : Bool := compliant && feesPaid

/-- Source: DL 194/2006 [decreto] art. 29 n.º 2 (vigor 2020-09-30). Supplier renewal: compliance with art. 28 n.º 2,
art. 18.º-A and anexos III–V (a)) and payment of the art. 35 fees (b)), cumulatively. -/
def supplierRenewalOk (compliant feesPaid : Bool) : Bool := compliant && feesPaid

/-- Source: DL 194/2006 [decreto] art. 12 n.º 1 (vigor 2020-09-30). Also art. 29 n.º 1 (same wording).
Registration attributed in year `a` is valid in year `y` iff `y = a`, or it was renewed in every year up to `y`
(`renewed k` = renewal conditions verified for year `k`). -/
def validIn (a : Nat) (renewed : Nat → Bool) : Nat → Bool
  | 0 => a == 0
  | y + 1 => if y + 1 ≤ a then y + 1 == a else validIn a renewed y && renewed (y + 1)

/-- Source: DL 194/2006 [decreto] art. 29 n.º 1 (vigor 2020-09-30). Supplier registration validity (same rule
as art. 12 n.º 1). -/
def supplierValidIn (a : Nat) (renewed : Nat → Bool) (y : Nat) : Bool := validIn a renewed y

/-- Source: DL 194/2006 [decreto] art. 12 n.º 1 (vigor 2020-09-30). Each validity period ends on 31 December. -/
def validityEnd (y : Nat) : Date := ⟨y, 12, 31⟩

/-- Never valid before the year of attribution. -/
theorem not_valid_before (a : Nat) (r : Nat → Bool) (y : Nat) (h : y < a) : validIn a r y = false := by
  cases y with
  | zero => simp [validIn]; omega
  | succ y => simp [validIn, show y + 1 ≤ a by omega]; omega

/-- A lapsed registration never revives by renewal: a new registration is needed. -/
theorem valid_stays_lost (a : Nat) (r : Nat → Bool) (y : Nat) (h : validIn a r y = false) (hy : a ≤ y) :
    ∀ k, validIn a r (y + k) = false := by
  intro k
  induction k with
  | zero => simpa using h
  | succ k ih =>
    show validIn a r (y + k + 1) = false
    simp only [validIn]
    have : ¬ (y + k + 1 ≤ a) := by omega
    simp [this, ih]

/-- Why a registration was cancelled. -/
inductive CancelCause | nonCompliance | unpaidFees
  deriving DecidableEq, Repr

/-- Source: DL 194/2006 [decreto] art. 12 n.º 3 (vigor 2020-09-30). Also art. 29 n.º 3. After cancellation for
non-compliance (n.º 2 a)) material produced before the cancellation may still be marketed if shown to meet all
requirements; the permission does not extend to cancellation for unpaid fees. -/
def oldStockMarketable (cause : CancelCause) (producedBeforeCancel meetsAll : Bool) : Bool :=
  cause == .nonCompliance && producedBeforeCancel && meetsAll

/-- Source: DL 194/2006 [decreto] art. 29 n.º 3 (vigor 2020-09-30). Supplier version of the same rule. -/
def supplierOldStockMarketable (cause : CancelCause) (beforeCancel meetsAll : Bool) : Bool :=
  oldStockMarketable cause beforeCancel meetsAll

theorem fee_cancel_no_old_stock (b m : Bool) : oldStockMarketable .unpaidFees b m = false := rfl

/-- Source: DL 194/2006 [decreto] art. 12 n.º 4 (vigor 2020-09-30). Also art. 29 n.º 4. After cancellation for
unpaid fees, a new application only once the outstanding fees are paid. -/
def mayReapply (cause : CancelCause) (outstandingFeesPaid : Bool) : Bool :=
  cause != .unpaidFees || outstandingFeesPaid

/-- Source: DL 194/2006 [decreto] art. 12 n.º 5 (vigor 2020-09-30). Also art. 29 n.º 5. Cessation or change of
activity or registered data must be notified to the DRAP or DGAV within 30 days of the occurrence. -/
def notifyDeadline (occurrence : Date) : Date := occurrence.addDays 30

def notifiedOnTime (occurrence filed : Date) : Bool := decide (filed ≤ notifyDeadline occurrence)

example : notifyDeadline ⟨2026, 12, 15⟩ = ⟨2027, 1, 14⟩ := by decide

/-! ### Art. 14 — inscription of parcels -/

inductive ParcelKind
  | motherInitialBase | motherCertified | motherStandardScions | nurseryOpenAir | nurseryConfined
  deriving DecidableEq, Repr

/-- Same day of the previous month, clamped to that month's length. -/
def monthBefore (t : Date) : Date :=
  let (y, m) := if t.m ≤ 1 then (t.y - 1, 12) else (t.y, t.m - 1)
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 194/2006 [decreto] art. 14 n.º 2 (vigor 2020-09-30). Last day to inscribe a parcel, given the
plantation date: a) one month before; b) 30 June of the plantation year; c) 31 May; d) 30 June open-air, one week
after plantation in a confined environment. -/
def inscriptionDeadline : ParcelKind → Date → Date
  | .motherInitialBase, p => monthBefore p
  | .motherCertified, p => ⟨p.y, 6, 30⟩
  | .motherStandardScions, p => ⟨p.y, 5, 31⟩
  | .nurseryOpenAir, p => ⟨p.y, 6, 30⟩
  | .nurseryConfined, p => p.addDays 7

/-- Source: DL 194/2006 [decreto] art. 14 n.º 6 (vigor 2020-09-30). The certification label (n.º 5 c)) is required
for every parcel except mother vineyards for standard material. -/
def needsCertLabel : ParcelKind → Bool
  | .motherStandardScions => false
  | _ => true

/-- Source: DL 194/2006 [decreto] art. 14 n.º 8 (vigor 2020-09-30). Inscription accepted only if timely and with the
documents of n.º 5 (sketch a), nematode analyses b), label c) where required). -/
def inscriptionAccepted (k : ParcelKind) (plantation filed : Date)
    (sketch nematodeAnalyses certLabel : Bool) : Bool :=
  decide (filed ≤ inscriptionDeadline k plantation) && sketch && nematodeAnalyses
    && (!needsCertLabel k || certLabel)

/-- Source: DL 194/2006 [decreto] art. 14 n.º 5 c) (vigor 2020-09-30). Original labels kept at least two years. -/
def labelRetentionOk (yearsKept : Nat) : Bool := 2 ≤ yearsKept

theorem certified_after_planting_ok :
    inscriptionAccepted .motherCertified ⟨2026, 3, 1⟩ ⟨2026, 6, 1⟩ true true true = true ∧
    inscriptionAccepted .motherInitialBase ⟨2026, 3, 1⟩ ⟨2026, 2, 2⟩ true true true = false := by
  decide

/-- Source: DL 194/2006 [decreto] art. 14 n.º 9 b) (vigor 2020-09-30). Nursery lot code: last digit of the year,
nursery number (2 digits), parcel number (3 digits). `none` if the numbers do not fit. -/
def nurseryLotCode (year nursery parcel : Nat) : Option Nat :=
  if nursery < 100 ∧ parcel < 1000 then some ((year % 10) * 100000 + nursery * 1000 + parcel) else none

/-- Source: DL 194/2006 [decreto] art. 14 n.º 9 a) (vigor 2020-09-30). Mother-vineyard lot code: last two digits of
the year, then the order number in CERTIGES (kept as a pair; its width is not fixed). -/
def motherLotCode (year order : Nat) : Nat × Nat := (year % 100, order)

theorem nursery_code_period_10 (y n p : Nat) : nurseryLotCode (y + 10) n p = nurseryLotCode y n p := by
  simp [nurseryLotCode, Nat.add_mod_right]

/-! ### Art. 20 — authorised inspectors -/

/-- Source: DL 194/2006 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Minimum share of supervised inspections, in
percent: 15 % for base, 5 % for certified and standard (initial not listed). -/
def supervisionPct : Category → Nat
  | .base => 15
  | .certified | .standard => 5
  | .initial => 0

/-- Date on which art. 21 n.º 2 is shown revoked (vigor of art. 21). -/
def art21n2RevokedFrom : Date := ⟨2020, 9, 30⟩

/-- Source: DL 194/2006 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Only the inspections "previstas no n.º 2 do
artigo seguinte" count; after art. 21 n.º 2 was revoked there are none. -/
def coveredInspections (d : Date) (inspections : Nat) : Nat :=
  if d < art21n2RevokedFrom then inspections else 0

/-- Source: DL 194/2006 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Supervision meets the minimum proportion. -/
def supervisionOk (d : Date) (c : Category) (inspections supervised : Nat) : Bool :=
  decide (supervisionPct c * coveredInspections d inspections ≤ 100 * supervised)

/-- Read literally, after 2020-09-30 the minimum of art. 20 n.º 5 covers no inspection, so it is met
even with no supervision. This is the effect of the reference to a revoked number, not a rule the
law is taken to state. -/
theorem supervision_minimum_void_after_2020 (d : Date) (h : art21n2RevokedFrom ≤ d) (c : Category) (n : Nat) :
    supervisionOk d c n 0 = true := by
  have : ¬ d < art21n2RevokedFrom := by
    change art21n2RevokedFrom.key ≤ d.key at h
    change ¬ d.key < art21n2RevokedFrom.key
    omega
  simp [supervisionOk, coveredInspections, this]

/-- Before the revocation, base inspections by authorised technicians needed supervision (e.g. 1 of 7). -/
example : supervisionOk ⟨2019, 1, 1⟩ .base 7 0 = false ∧ supervisionOk ⟨2019, 1, 1⟩ .base 7 2 = true := by decide

/-- Source: DL 194/2006 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Also n.º 4 a). An authorised technician is
compliant only with no private benefit from the inspection and a written undertaking filed. -/
def technicianCompliant (privateBenefit undertakingFiled inspectsPerDecree : Bool) : Bool :=
  !privateBenefit && undertakingFiled && inspectsPerDecree

/-- Source: DL 194/2006 [decreto] art. 20 n.º 6 (vigor 1900-01-01). Also n.º 7. On non-compliance the authorisation
may be cancelled and the certification of the inspected material may be annulled, unless that material is shown to
still meet all requirements. -/
def mayAnnulCertification (technicianInfringed stillMeetsAll : Bool) : Bool :=
  technicianInfringed && !stillMeetsAll

/-! ### Art. 21 n.º 3 — random post-harvest inspection -/

/-- Source: DL 194/2006 [decreto] art. 21 n.º 3 (vigor 2020-09-30). At least 5 % of approved lots inspected yearly
after harvest. -/
def randomInspectionOk (approvedLots inspectedLots : Nat) : Bool :=
  decide (5 * approvedLots ≤ 100 * inspectedLots)

/-- Any approved lot forces at least one inspection. -/
theorem random_at_least_one (a i : Nat) (ha : 0 < a) (h : randomInspectionOk a i = true) : 0 < i := by
  simp [randomInspectionOk] at h; omega

/-! ### Art. 28 — supplier registration -/

/-- Source: DL 194/2006 [decreto] art. 28 n.º 2 (vigor 2020-09-30). Conditions for a supplier registration;
movement records kept at least one year. -/
def supplierEligible (adequatePremises keptSeparate originProvable : Bool) (recordMonthsKept : Nat) : Bool :=
  adequatePremises && keptSeparate && originProvable && decide (12 ≤ recordMonthsKept)

/-- Source: DL 194/2006 [decreto] art. 28 n.º 1 (vigor 2020-09-30). Only DGAV-registered persons may market
material. -/
def mayMarket (registeredSupplier : Bool) : Bool := registeredSupplier

inductive Channel | certiges | otherLegalMeans
  deriving DecidableEq, Repr

/-- Source: DL 194/2006 [decreto] art. 28 n.º 4 (vigor 2020-09-30). Also n.º 3. Filing through CERTIGES; another
legal means (e.g. e-mail to the DRAP) only when the platforms are unavailable. -/
def filingChannelOk (platformUnavailable : Bool) : Channel → Bool
  | .certiges => true
  | .otherLegalMeans => platformUnavailable

/-! ### Art. 38 — accessory sanctions -/

inductive Accessory
  | lossOfObjects | professionBan | subsidyDeprivation | fairBan | establishmentClosure | authorisationSuspension
  deriving DecidableEq, Repr

/-- Source: DL 194/2006 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Maximum duration in years: two for b) to f);
loss of objects (a)) is not durational (`none`). -/
def maxYears : Accessory → Option Nat
  | .lossOfObjects => none
  | _ => some 2

/-- Source: DL 194/2006 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Also n.º 2. An accessory sanction is lawful only
together with a coima, if justified by gravity and fault, and (for b)–f)) ending within two years of the decision. -/
def accessoryOk (s : Accessory) (withCoima justifiedByGravityAndFault : Bool) (decision finish : Date) : Bool :=
  withCoima && justifiedByGravityAndFault &&
    match maxYears s with
    | none => true
    | some k => decide (finish ≤ ⟨decision.y + k, decision.m, decision.d⟩)

end Law.Acts.DL_194_2006.P007
