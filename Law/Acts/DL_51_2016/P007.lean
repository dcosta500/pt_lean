import Law.Common

/-!
# DL 51/2016 (peso bruto verificado de contentores), batch 007

## Articles formalized
* Art. 2 b), c), g), h), k) (definitions with decidable content: container floor area, consolidated container,
  gross weight, verified gross weight, short international voyage).
* Art. 5 n.ºs 1, 3, 4, 5, 6, 7, 8 (accreditation for Method 2: who needs it, which certifying body fits which system,
  annual confirmation and its request deadline, invalidity if not confirmed, one-business-day duty to report changes).
* Art. 10 n.ºs 1 to 4 (offences and their coima frames; attempt and negligence punishable).
* Art. 11 n.ºs 1, 2 (accessory sanction: refusal of confirmation, at most 5 years from the final decision).
* Art. 13 (split of coima proceeds 60 / 30 / 10).
* Art. 14 n.ºs 1, 2 (monitoring group: 2-year period, constituted 15 business days after entry into force,
  semi-annual reports).
* Art. 17 n.ºs 1, 2, 4 (transitional regime: provisional accreditation until 2016-12-31, subject to the art. 16 fee).

## Modelling choices and readings
* Areas (art. 2 b) iv)) are in units of 10⁻² mm², so that both the m² figures and the ft² figures in parentheses are
  exact integers (1 ft = 0,3048 m exactly, so 1 ft² = 9 290 304 such units).
* "Dia útil" (art. 5 n.º 8, art. 14 n.º 1): Saturdays and Sundays are excluded; public holidays are an input predicate.
  "No prazo máximo de um dia útil" is read as: the communication is in time iff made no later than the first business
  day after the change. "15 dias úteis após a entrada em vigor": the day of entry into force is not counted.
* Entry into force (art. 18, read from the DB): "no dia seguinte ao da sua publicação"; publication 2016-08-23 (DR header
  shown by `show`), so 2016-08-24.
* Art. 5 n.º 5 "devendo ser requerida 30 dias antes do termo" is read as: the request is in time iff made on or before
  the term minus 30 days. The term is one year after the grant (or last confirmation); a date on 29 February rolls to
  1 March in non-leap years. n.º 7: Method 2 is lawful on a date only if accreditation exists and its term has not
  passed (the term day itself still covered).
* Art. 5 n.º 4: a) fits an ISO 9001 quality system, b) fits an alternative process-control system; the accreditation by
  IPAC or by an ECA/IAF signatory is a `Bool` input.
* Art. 10 n.º 1 e) "sem prejuízo do disposto no n.º 2 do artigo anterior": art. 9 n.º 2 (read from the DB) admits a
  discrepancy whose maximum is fixed by portaria (art. 9 n.º 3); that tolerance is a parameter. The offence is read as:
  declared VGM differs from the weight actually obtained by more than the tolerance.
* Art. 10 n.º 4: attempt and negligence are punishable; the article gives no separate frame for them, so the same frame
  is returned. Any reduction under the general coima regime is out of scope.
* Art. 11 n.º 1: "com dolo e de modo reiterado" are judgment facts (`Bool` inputs); it overrides art. 5 n.º 6.
  It names only the "carregador", so a consolidation company is not reached by this accessory sanction (noted, not a
  finding: the article simply has a narrower scope).
* Art. 13: amounts exact in cents × milli-percent (`Law.scaled`); the statute does not say how to round.
* Art. 17 n.º 4 "taxa prevista no artigo anterior": art. 16 n.º 2 (read from the DB) has two values, 200 € for the grant
  and 100 € for the confirmation. The provisional accreditation is read as a grant (200 €); the other reading is exposed
  as a parameter in `provisionalFee` and the theorem `provisional_fee_readings_differ`. Noted, not a finding.
  Art. 17 is spent since 2016-12-31; formalized because it carries a dated rule.

## Notes (not findings)
* Art. 2 b) iv): the imperial figures are not exact equivalents: 150 ft² < 14 m² and 75 ft² < 7 m², so a container
  between the two values meets the parenthetical figure but not the metric one (`imperial_metric_gap_14`,
  `imperial_metric_gap_7`). The metric figure is read as operative.
* Art. 10: the two coima frames overlap (`frames_overlap`): a c)/d) offence may be fined more than the minimum for an
  a)/b)/e) offence. Ordinary design.
* Art. 10 a) and b) can be committed by the same act (unaccredited use of Method 2 outside art. 3 n.º 2); both carry
  the same frame (`ab_same_frame`).

## Findings
None.

## Left out
Art. 12 (triaged: organisational competence). Art. 2 a), d), e), f), i), j) are pure definitions with no decidable
content beyond `grossWeight`. Art. 5 n.º 2 (application by form) and art. 14 n.º 3, art. 17 n.º 3 (duties to inform,
form of request) carry no condition.
-/

namespace Law.Acts.DL_51_2016.P007

open Law

/-! ### Calendar helpers -/

/-- Same day and month `k` years later; 29 February rolls to 1 March in a non-leap target year. -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  if t.d ≤ Date.daysInMonth y t.m then ⟨y, t.m, t.d⟩ else ⟨y, t.m + 1, 1⟩

/-- Same day `k` months later, or the last day of the target month if it does not exist. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- A business day: not Saturday/Sunday and not a holiday (holidays are an input). -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool :=
  t.weekday < 5 && !holiday t

/-- The `k`-th business day strictly after `t` (searching with bounded fuel). -/
def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 =>
    let start := addBusinessDays holiday t k
    let rec next (d : Date) : Nat → Date
      | 0 => d
      | fuel + 1 =>
        let d' := Date.addDays d 1
        if isBusinessDay holiday d' then d' else next d' fuel
    next start 30

/-- Source: DL 51/2016 [decreto] art. 18 (vigor 1900-01-01). Entry into force: the day after publication (2016-08-23). -/
def entryIntoForce : Date := Date.addDays ⟨2016, 8, 23⟩ 1

/-! ### Art. 2: definitions -/

/-- Area unit: 10⁻² mm². One square metre. -/
def sqMetre : Nat := 100000000
/-- One square foot in 10⁻² mm² (0,3048² m², exact). -/
def sqFoot : Nat := 9290304

/-- Source: DL 51/2016 [decreto] art. 2 b) (vigor 1900-01-01). Floor area condition iv): at least 14 m², or at least 7 m² with top corner fittings. -/
def areaOk (area : Nat) (topCornerFittings : Bool) : Bool :=
  if topCornerFittings then decide (7 * sqMetre ≤ area) else decide (14 * sqMetre ≤ area)

/-- Same condition read with the parenthetical imperial figures (150 ft² / 75 ft²). -/
def areaOkImperial (area : Nat) (topCornerFittings : Bool) : Bool :=
  if topCornerFittings then decide (75 * sqFoot ≤ area) else decide (150 * sqFoot ≤ area)

/-- Source: DL 51/2016 [decreto] art. 2 b) (vigor 1900-01-01). A «contentor»: conditions i) to iii) (judgment facts) and the area condition iv), cumulatively. -/
def isContainer (permanentAndReusable designedForIntermodal cornerFittingsForHandling topCornerFittings : Bool)
    (area : Nat) : Bool :=
  permanentAndReusable && designedForIntermodal && cornerFittingsForHandling && areaOk area topCornerFittings

/-- Source: DL 51/2016 [decreto] art. 2 c) (vigor 1900-01-01). Consolidated container: weighed and sealed, and no cargo added afterwards. -/
def isConsolidated (weighed sealed cargoAddedAfter : Bool) : Bool :=
  weighed && sealed && !cargoAddedAfter

/-- Source: DL 51/2016 [decreto] art. 2 g) (vigor 1900-01-01). Gross weight: tare plus the weight of every content item (cargo, packaging, pallets, securing material). -/
def grossWeight (tare : Nat) (contents : List Nat) : Nat := tare + contents.foldl (· + ·) 0

/-- Weighing methods of art. 3. -/
inductive Method | m1 | m2
  deriving DecidableEq, Repr

/-- Source: DL 51/2016 [decreto] art. 2 h) (vigor 1900-01-01). A verified gross weight: of a consolidated container, obtained by Method 1 or 2, attested by the authorised person's signature or name. -/
def isVerifiedGrossWeight (consolidated : Bool) (method : Option Method) (attested : Bool) : Bool :=
  consolidated && method.isSome && attested

/-- Source: DL 51/2016 [decreto] art. 2 k) (vigor 1900-01-01). Short international voyage: never more than 200 nm from a port or safe place, and outbound and return distances each at most 600 nm. -/
def isShortInternationalVoyage (maxDistanceFromSafePlace outbound returnLeg : Nat) : Bool :=
  decide (maxDistanceFromSafePlace ≤ 200) && decide (outbound ≤ 600) && decide (returnLeg ≤ 600)

theorem imperial_metric_gap_14 :
    areaOkImperial (150 * sqFoot) false = true ∧ areaOk (150 * sqFoot) false = false := by decide

theorem imperial_metric_gap_7 :
    areaOkImperial (75 * sqFoot) true = true ∧ areaOk (75 * sqFoot) true = false := by decide

/-- The metric reading is the stricter one: whatever meets it meets the imperial reading. -/
theorem metric_implies_imperial (a : Nat) (top : Bool) :
    areaOk a top = true → areaOkImperial a top = true := by
  cases top <;> simp [areaOk, areaOkImperial, sqMetre, sqFoot] <;> omega

/-! ### Art. 5: accreditation -/

/-- Kind of process system of art. 3 n.º 2 the entity has implemented. -/
inductive SystemKind | iso9001 | alternativeProcessControl
  deriving DecidableEq, Repr

/-- Kind of certifying body of art. 5 n.º 4. -/
inductive BodyKind | iso17021 | iso17065
  deriving DecidableEq, Repr

/-- Source: DL 51/2016 [decreto] art. 5 n.º 4 (vigor 1900-01-01). A body is habilitated iff accredited (IPAC or ECA/IAF signatory) and of the kind matching the entity's system: ISO/IEC 17021 for ISO 9001, ISO/IEC 17065 for an alternative system. -/
def habilitatedBody (body : BodyKind) (accreditedByIpacOrEcaIaf : Bool) (sys : SystemKind) : Bool :=
  accreditedByIpacOrEcaIaf &&
    match body, sys with
    | .iso17021, .iso9001 => true
    | .iso17065, .alternativeProcessControl => true
    | _, _ => false

/-- Source: DL 51/2016 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The application is supported iff the evidence that Method 2 is used in the art. 3 situations is issued by a habilitated body. -/
def applicationSupported (evidenceOfArt3Use : Bool) (body : BodyKind) (accredited : Bool) (sys : SystemKind) : Bool :=
  evidenceOfArt3Use && habilitatedBody body accredited sys

/-- Accreditation state: date of grant or last confirmation, if any. -/
structure Accreditation where
  lastGrantOrConfirmation : Date
  deriving Repr

/-- Source: DL 51/2016 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Term of the current accreditation: one year after grant or last confirmation (annual confirmation). -/
def term (a : Accreditation) : Date := addYears a.lastGrantOrConfirmation 1

/-- Source: DL 51/2016 [decreto] art. 5 n.º 5 (vigor 1900-01-01). The confirmation request is in time iff made at least 30 days before the term. -/
def confirmationRequestInTime (a : Accreditation) (request : Date) : Bool :=
  decide (Date.addDays request 30 ≤ term a)

/-- Source: DL 51/2016 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Accreditation is valid on `t` iff its term has not passed (unconfirmed accreditation is invalid). -/
def validOn (a : Accreditation) (t : Date) : Bool := decide (t ≤ term a)

/-- Source: DL 51/2016 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Shippers and consolidation companies may use Method 2 only if accredited (validly, on the date of use); Method 1 needs no accreditation. -/
def mayUseMethod (m : Method) (acc : Option Accreditation) (t : Date) : Bool :=
  match m with
  | .m1 => true
  | .m2 => match acc with
    | some a => validOn a t
    | none => false

/-- Source: DL 51/2016 [decreto] art. 5 n.º 8 (vigor 1900-01-01). Deadline to report a change in the accreditation elements to IMT: the first business day after the change. -/
def changeReportDeadline (holiday : Date → Bool) (change : Date) : Date :=
  addBusinessDays holiday change 1

/-- Source: DL 51/2016 [decreto] art. 5 n.º 8 (vigor 1900-01-01). A change report is in time iff not after the deadline. -/
def changeReportInTime (holiday : Date → Bool) (change report : Date) : Bool :=
  decide (report ≤ changeReportDeadline holiday change)

/-- A change on Friday 2016-09-02 must be reported by Monday 2016-09-05 when there is no holiday. -/
example : changeReportDeadline (fun _ => false) ⟨2016, 9, 2⟩ = ⟨2016, 9, 5⟩ := by decide +kernel

theorem method2_requires_accreditation (t : Date) : mayUseMethod .m2 none t = false := rfl

/-! ### Art. 10: offences and coima frames -/

/-- The offences of art. 10 n.º 1. -/
inductive Offence
  | a_art3Violation      -- VGM obtained in breach of art. 3
  | b_unaccreditedMethod2 -- Method 2 by an unaccredited entity
  | c_changeNotReported  -- breach of art. 5 n.º 8
  | d_evidenceMissing    -- art. 7 n.º 4 element not available
  | e_wrongVgmDeclared   -- declared VGM differs from the weight obtained
  deriving DecidableEq, Repr

/-- Source: DL 51/2016 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Coima frame (min, max) in cents: a), b), e) 10 000,00 € to 44 891,81 €. Source: DL 51/2016 [decreto] art. 10 n.º 3 (vigor 1900-01-01). c), d) 5 000,00 € to 25 000,00 €. -/
def coimaFrame : Offence → Cents × Cents
  | .a_art3Violation | .b_unaccreditedMethod2 | .e_wrongVgmDeclared => (1000000, 4489181)
  | .c_changeNotReported | .d_evidenceMissing => (500000, 2500000)

/-- Form of culpability / execution. -/
inductive Culpa | dolo | negligencia | tentativa
  deriving DecidableEq, Repr

/-- Source: DL 51/2016 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Attempt and negligence are punishable; the article gives them the same frame. -/
def punishableFrame (o : Offence) (_c : Culpa) : Option (Cents × Cents) := some (coimaFrame o)

/-- Source: DL 51/2016 [decreto] art. 10 n.º 1 d) (vigor 1900-01-01). Offence d): any one of the eight art. 7 n.º 4 elements a)–h) is not kept available. -/
def evidenceOffence (elementsAvailable : List Bool) : Bool :=
  elementsAvailable.length != 8 || elementsAvailable.any (· == false)

/-- Source: DL 51/2016 [decreto] art. 10 n.º 1 e) (vigor 1900-01-01). Offence e), subject to the art. 9 n.º 2 tolerance (fixed by portaria, a parameter): declared and obtained weight differ by more than the tolerance. -/
def wrongVgmOffence (tolerance declared obtained : Nat) : Bool :=
  decide (tolerance < declared - obtained ∨ tolerance < obtained - declared)

/-- Source: DL 51/2016 [decreto] art. 10 n.º 1 b) (vigor 1900-01-01). Offence b): Method 2 used while not validly accredited. -/
def unaccreditedOffence (m : Method) (acc : Option Accreditation) (t : Date) : Bool :=
  !mayUseMethod m acc t

theorem frames_well_formed (o : Offence) : (coimaFrame o).1 < (coimaFrame o).2 := by
  cases o <;> decide

theorem frames_overlap :
    (coimaFrame .a_art3Violation).1 < (coimaFrame .c_changeNotReported).2 := by decide

theorem ab_same_frame : coimaFrame .a_art3Violation = coimaFrame .b_unaccreditedMethod2 := rfl

/-- Within the tolerance, a differing declaration is not offence e). -/
theorem within_tolerance_no_offence (tol d o : Nat) (h1 : d - o ≤ tol) (h2 : o - d ≤ tol) :
    wrongVgmOffence tol d o = false := by
  simp [wrongVgmOffence]; omega

/-! ### Art. 11: accessory sanction -/

/-- Source: DL 51/2016 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Confirmation is refused when the shipper committed offence e) with intent and repeatedly; otherwise art. 5 n.º 6 applies (granted iff requirements still met). -/
def confirmationGranted (isShipper requirementsStillMet intentional repeated : Bool) : Bool :=
  if isShipper && intentional && repeated then false else requirementsStillMet

/-- Source: DL 51/2016 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The accessory sanction lasts at most 5 years from the final decision; a chosen end date is lawful iff not later. -/
def sanctionDurationOk (finalDecision sanctionEnd : Date) : Bool :=
  decide (sanctionEnd ≤ addYears finalDecision 5)

theorem art11_overrides_art5_6 (req : Bool) : confirmationGranted true req true true = false := rfl

/-- The accessory sanction does not reach a consolidation company (not a shipper). -/
theorem art11_only_shippers (req i r : Bool) : confirmationGranted false req i r = req := by
  simp [confirmationGranted]

/-! ### Art. 13: destination of coima proceeds -/

/-- Source: DL 51/2016 [decreto] art. 13 (vigor 1900-01-01). Shares in milli-percent: State 60 %, IMT 30 %, port administration that issued the auto 10 %. -/
def shares : Rate × Rate × Rate := (60000, 30000, 10000)

/-- Source: DL 51/2016 [decreto] art. 13 (vigor 1900-01-01). Split of a coima (exact, in units of 10⁻⁵ cent). -/
def split (coima : Cents) : Int × Int × Int :=
  (scaled coima shares.1, scaled coima shares.2.1, scaled coima shares.2.2)

theorem split_exhaustive (c : Cents) :
    (split c).1 + (split c).2.1 + (split c).2.2 = c * 100000 := by
  simp only [split, scaled, shares]; omega

/-! ### Art. 14: monitoring -/

/-- Source: DL 51/2016 [decreto] art. 14 n.º 1 (vigor 1900-01-01). End of the 2-year monitoring period counted from entry into force. -/
def monitoringEnd : Date := addYears entryIntoForce 2

/-- Source: DL 51/2016 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Date of constitution of the working group: 15 business days after entry into force (holidays are an input). -/
def groupConstitution (holiday : Date → Bool) : Date := addBusinessDays holiday entryIntoForce 15

/-- Source: DL 51/2016 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Ends of the semi-annual reporting periods within the 2-year period. -/
def reportPeriodEnds : List Date := (List.range 4).map (fun k => addMonths entryIntoForce (6 * (k + 1)))

/-- With no holiday in the interval, the group is constituted on 2016-09-14. -/
example : groupConstitution (fun _ => false) = ⟨2016, 9, 14⟩ := by decide +kernel

/-- The last semi-annual period ends exactly at the end of the monitoring period. -/
theorem last_report_at_end : reportPeriodEnds.getLast? = some monitoringEnd := by decide

/-! ### Art. 17: transitional regime -/

/-- Source: DL 51/2016 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Deadline to meet the art. 5 n.º 3 requirements. -/
def transitionalDeadline : Date := ⟨2016, 12, 31⟩

/-- Source: DL 51/2016 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Fee for granting accreditation (cents). -/
def grantFee : Cents := 20000
/-- Source: DL 51/2016 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Fee for confirming accreditation (cents). -/
def confirmationFee : Cents := 10000

/-- Source: DL 51/2016 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Fee for the provisional accreditation: the art. 16 fee; `asGrant = true` reads it as the grant fee. -/
def provisionalFee (asGrant : Bool := true) : Cents := if asGrant then grantFee else confirmationFee

/-- Source: DL 51/2016 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Method 2 under the transitional regime on date `t`: provisional accreditation requested and its fee paid, and `t` not after 2016-12-31. -/
def mayUseMethod2Provisionally (requested feePaid : Bool) (t : Date) : Bool :=
  requested && feePaid && decide (t ≤ transitionalDeadline)

theorem provisional_fee_readings_differ : provisionalFee true ≠ provisionalFee false := by decide

theorem transitional_spent (r f : Bool) : mayUseMethod2Provisionally r f ⟨2017, 1, 1⟩ = false := by
  cases r <;> cases f <;> decide

end Law.Acts.DL_51_2016.P007
