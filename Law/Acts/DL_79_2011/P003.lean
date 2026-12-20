import Law.Common

/-!
# DL 79/2011, anexos IX to XII (extracts): peste equina, comércio de animais, doença de Newcastle, and the
# recurring coima / produto das coimas / sanções acessórias articles

## Articles formalized
* anexo14 (Anexo IX) art. 19: accessory sanctions.
* anexo15 (Anexo X, peste equina) art. 9 (zones), 12 (period of the measures), 19 (contra-ordenações and coima frame),
  20 (produto das coimas), 21 (accessory sanctions).
* anexo17 (Anexo XI, comércio) art. 6 (ungulados), 7 (aves), 8 (abelhas), 10 (cães, gatos, furões, visons, raposas),
  14 (garantias, approval of bodies, 60-day tacit approval), 18 (identification procedure), 20 (decision in 20 days),
  22 (imports), 29 (contra-ordenações), 30 (produto das coimas), 31 (accessory sanctions).
* anexo18 (Anexo XII, doença de Newcastle) art. 6 (confirmation), 8 (official control), 9 (zones), 10 (protection zone),
  11 (surveillance zone), 19 (emergency vaccination), 23 (contra-ordenações and coima frame).

## Modelling choices and readings
* Money is `Cents`, shares are milli-percent (`Rate`), distances in km, durations in days or months as `Nat`.
* The same text recurs in four places (coima frame, produto das coimas, accessory sanctions). One generic definition
  carries the rule and each article gets a wrapper that cites it; `frames_agree`/`sanction_wrappers_agree` check the
  copies cannot drift apart.
* Coima frame (art. 19/29/23 n.º 2 and 3): "A tentativa e a negligência são puníveis, sendo os limites referidos nos
  números anteriores reduzidos para metade" is read as halving BOTH the minimum and the maximum.
  Consequence (`frame_overlap`): the attempt/negligence minimum (125 €) is below the ordinary minimum (250 €).
* Produto das coimas n.º 2 ("receita própria" of the autonomous regions) has two readings as in the sibling module:
  `wholeProduct` or `stateShareOnly`.
* "Pode" powers of the DGV (art. 6, 8, 19 of anexo18) are not obligations; the conditions that the statute attaches to
  using them are encoded, the choice to use them is an input.
* Open-textured facts ("especial valor científico", "indemne", "razões para suspeitar") are `Bool` inputs.
* anexo15 art. 9 n.º 4 allows the zones to be changed on six grounds but sets no floor for the changed zones; encoded as
  "any change backed by at least one ground is lawful" (`altered_zone_unbounded`).
* anexo17 art. 6 n.º 3 c) and e) (suídeos): see Findings. Both readings are encoded (`SuidReading`).
* anexo17 art. 7 n.º 2 a): the prohibition period of "pelo menos dois meses a contar do último caso diagnosticado e de um
  tratamento" is read as: two months since the last case AND two months since a treatment under veterinary control.
* anexo17 art. 7 n.º 2 is read as cumulative with n.º 1; anexo17 art. 8 n.º 2 (Bombus) as an alternative to n.º 1 a).
* anexo17 art. 14 n.º 1: whether "a partir de e com destino a organismos aprovados" also qualifies the trade in animals
  is ambiguous; two readings (`CertReading`).
* anexo18 art. 8 n.º 5: "21 dias ... no entanto ... pelo menos sete dias": two readings (`RestrictionReading`): exactly
  21 days, or any duration between 7 and 21 days.
* anexo18 art. 10 n.º 2 b) is garbled in the DB text; read as: destination farm in the surveillance zone, without other
  poultry, used when shipping outside the surveillance zone is not possible, and placed under official control.
* Windows "nos últimos N dias" are `Bool` inputs (the statute does not say whether day N is inside); thresholds "pelo
  menos N" are `N ≤ x`.

## Findings
* `suids_e_redundant_literal`: depends on the reading. Anexo17 art. 6 n.º 3 c) requires every suídeo
  to come from «um efectivo indemne de brucelose», and e) then adds a test duty «Se não forem
  provenientes de um efectivo que satisfaça as condições previstas na alínea c)».
  - the list («devem cumprir as seguintes condições») is cumulative: a suídeo outside c) is already
    excluded, so e) never bites;
  - e) is the alternative to c) for herds that are not free of brucelose: both letters have content
    (`suids_readings_differ`). No defect.

## Left out
Which measures the DGV orders in art. 6 n.º 1 of anexo18 (the list is a menu of powers); the content of the referenced
Community annexes and regulations; art. 9 n.º 2 of anexo18 (cooperation between Member States); anexo17 art. 6 n.º 4 (test
criteria set by Community procedure); no triage: every article in the batch is formalized.
-/

namespace Law.Acts.DL_79_2011.P003

open Law

/-! ## Generic: coima frame -/

/-- Kind of offender in the coima frames. -/
inductive Offender
  | natural   -- pessoa singular
  | legal     -- pessoa colectiva
  deriving DecidableEq, Repr

/-- Degree of the act: only the three the statute distinguishes. -/
inductive Fault
  | consummatedIntentional
  | attempt
  | negligence
  deriving DecidableEq, Repr

/-- The unreduced frame in cents: 250 € to 3 740 € (natural), 250 € to 44 890 € (legal). -/
def baseFrame : Offender → Cents × Cents
  | .natural => (25000, 374000)
  | .legal => (25000, 4489000)

/-- Frame in cents for an offender and a degree: tentativa and negligência halve both limits. -/
def frame (o : Offender) (f : Fault) : Cents × Cents :=
  match f with
  | .consummatedIntentional => baseFrame o
  | .attempt | .negligence => ((baseFrame o).1 / 2, (baseFrame o).2 / 2)

/-- `amount` cents is an admissible coima. -/
def withinFrame (o : Offender) (f : Fault) (amount : Cents) : Bool :=
  decide ((frame o f).1 ≤ amount ∧ amount ≤ (frame o f).2)

theorem frame_ordered (o : Offender) (f : Fault) : (frame o f).1 ≤ (frame o f).2 := by
  cases o <;> cases f <;> decide

/-- The reduced frame starts below and ends below the ordinary frame, yet the two frames overlap. -/
theorem frame_overlap (o : Offender) (f : Fault) (hf : f ≠ .consummatedIntentional) :
    (frame o f).1 < (frame o .consummatedIntentional).1 ∧
    (frame o f).2 < (frame o .consummatedIntentional).2 ∧
    (frame o .consummatedIntentional).1 ≤ (frame o f).2 := by
  cases o <;> cases f <;> simp_all [frame, baseFrame] <;> omega

/-- 125 € is lawful for an attempt by a natural person but not for a consummated intentional act. -/
example : withinFrame .natural .attempt 12500 = true ∧
    withinFrame .natural .consummatedIntentional 12500 = false := by decide

/-! ## Generic: produto das coimas -/

/-- The recipients of the product of a coima. -/
inductive Recipient
  | estado
  | autuante    -- entidade que levantou o auto
  | instrutora  -- entidade que procede à instrução
  | decisora    -- entidade que decide
  | regiao      -- Região Autónoma (n.º 2)
  deriving DecidableEq, Repr

/-- Shares of n.º 1 in milli-percent: 60 %, 10 %, 10 %, 20 %. -/
def share : Recipient → Rate
  | .estado => 60000
  | .autuante => 10000
  | .instrutora => 10000
  | .decisora => 20000
  | .regiao => 0

/-- Amount (units of 10⁻⁵ cent) that recipient `r` receives from a coima of `amount` cents under n.º 1. -/
def amountOf (amount : Cents) (r : Recipient) : Int := scaled amount (share r)

/-- Two readings of n.º 2 ("receita própria" of the Regiões Autónomas). -/
inductive Reading
  | wholeProduct
  | stateShareOnly
  deriving DecidableEq, Repr

/-- Amount (units of 10⁻⁵ cent) received by `r`, in a region or not, under the reading `rd`. -/
def distribution (rd : Reading) (autonomousRegion : Bool) (amount : Cents) (r : Recipient) : Int :=
  if autonomousRegion then
    match rd with
    | .wholeProduct =>
        match r with
        | .regiao => amount * 100000
        | _ => 0
    | .stateShareOnly =>
        match r with
        | .estado => 0
        | .regiao => amountOf amount .estado
        | _ => amountOf amount r
  else amountOf amount r

/-- The shares of n.º 1 add up to 100 %. -/
theorem shares_total :
    share .estado + share .autuante + share .instrutora + share .decisora = 100000 := by decide

/-- Under every reading, in every case, the whole product is distributed. -/
theorem distribution_total (rd : Reading) (reg : Bool) (amount : Cents) :
    distribution rd reg amount .estado + distribution rd reg amount .autuante
      + distribution rd reg amount .instrutora + distribution rd reg amount .decisora
      + distribution rd reg amount .regiao = amount * 100000 := by
  cases rd <;> cases reg <;>
    simp [distribution, amountOf, scaled, share] <;> omega

/-- The two readings of n.º 2 differ exactly for positive amounts in an autonomous region (shown for the autuante). -/
theorem readings_differ (amount : Cents) (h : 0 < amount) :
    distribution .wholeProduct true amount .autuante ≠ distribution .stateShareOnly true amount .autuante := by
  simp [distribution, amountOf, scaled, share]
  have h' : (0:Int) < amount := h
  omega

/-- Outside the regions the two readings coincide. -/
theorem readings_agree_on_mainland (amount : Cents) (r : Recipient) :
    distribution .wholeProduct false amount r = distribution .stateShareOnly false amount r := rfl

/-! ## Generic: accessory sanctions -/

/-- The accessory sanctions a) to d). -/
inductive Sanction
  | perdaAnimaisOuProdutos       -- a)
  | interdicaoProfissao          -- b)
  | encerramentoEstabelecimento  -- c)
  | suspensaoAutorizacoes        -- d)
  deriving DecidableEq, Repr

/-- n.º 1: only together with a coima and as warranted by gravity and culpa (`justified`, a judgment). -/
def canApply (withCoima justified : Bool) (_s : Sanction) : Bool := withCoima && justified

/-- n.º 2: b) to d) last at most two years from the final conviction decision ("same day two years later"). -/
def durationOk (s : Sanction) (decision end_ : Date) : Bool :=
  match s with
  | .perdaAnimaisOuProdutos => true
  | _ => decide (end_.key ≤ (Date.mk (decision.y + 2) decision.m decision.d).key)

/-- Lawfully imposed: n.º 1 allows it and n.º 2's cap holds. -/
def lawful (withCoima justified : Bool) (s : Sanction) (decision end_ : Date) : Bool :=
  canApply withCoima justified s && durationOk s decision end_

theorem no_sanction_without_coima (j : Bool) (s : Sanction) (d e : Date) :
    lawful false j s d e = false := by
  simp [lawful, canApply]

theorem perda_uncapped (d e : Date) : durationOk .perdaAnimaisOuProdutos d e = true := rfl

theorem capped (s : Sanction) (hs : s ≠ .perdaAnimaisOuProdutos) (d e : Date)
    (h : durationOk s d e = true) : e.key ≤ (Date.mk (d.y + 2) d.m d.d).key := by
  cases s <;> simp_all [durationOk]

example : durationOk .interdicaoProfissao ⟨2024, 5, 1⟩ ⟨2026, 5, 1⟩ = true := by decide
example : durationOk .interdicaoProfissao ⟨2024, 5, 1⟩ ⟨2026, 5, 2⟩ = false := by decide

/-- The authority competent to apply coimas and accessory sanctions (n.º 4 of the contra-ordenação articles). -/
inductive Authority
  | dgv
  deriving DecidableEq, Repr

/-! ## anexo14 (Anexo IX) art. 19 -/

/-- Source: DL 79/2011 [anexo14] art. 19 n.º 1 (vigor 1900-01-01). Accessory sanctions a) to d) only together with a coima and as warranted by gravity and culpa. -/
def a14_art19_canApply : Bool → Bool → Sanction → Bool := canApply

/-- Source: DL 79/2011 [anexo14] art. 19 n.º 2 (vigor 1900-01-01). Sanctions b) to d) last at most two years from the final conviction decision. -/
def a14_art19_durationOk : Sanction → Date → Date → Bool := durationOk

/-! ## anexo15 (Anexo X, peste equina) -/

/-- The six grounds of n.º 4 a) to f) on which the zones may be changed. -/
structure AlterationGrounds where
  geographyAndEcology : Bool  -- a)
  weather : Bool              -- b)
  vectorPresence : Bool       -- c)
  epizootiologicalStudies : Bool -- d)
  laboratoryResults : Bool    -- e)
  controlMeasures : Bool      -- f)

/-- At least one ground is present. -/
def AlterationGrounds.any (g : AlterationGrounds) : Bool :=
  g.geographyAndEcology || g.weather || g.vectorPresence || g.epizootiologicalStudies
    || g.laboratoryResults || g.controlMeasures

/-- A delimitation of the two zones around an infected holding (km). -/
structure EquineZones where
  protectionRadiusKm : Nat
  /-- extension of the surveillance zone counted from the limits of the protection zone -/
  surveillanceExtensionKm : Nat
  noSystematicVaccinationLast12Months : Bool

/-- Source: DL 79/2011 [anexo15] art. 9 n.º 2, 3 and 4 (vigor 1900-01-01). Protection zone radius at least 100 km; surveillance zone at least 50 km beyond it, unvaccinated for 12 months; either may be changed only on one of the grounds of n.º 4 (`some g`). -/
def equineZonesOk (z : EquineZones) (alteredOn : Option AlterationGrounds) : Bool :=
  match alteredOn with
  | some g => g.any
  | none => decide (100 ≤ z.protectionRadiusKm) && decide (50 ≤ z.surveillanceExtensionKm)
      && z.noSystematicVaccinationLast12Months

/-- Unaltered zones reach at least 150 km from the infected holding. -/
theorem outer_radius_unaltered (z : EquineZones) (h : equineZonesOk z none = true) :
    150 ≤ z.protectionRadiusKm + z.surveillanceExtensionKm := by
  simp [equineZonesOk] at h
  omega

/-- n.º 4 sets no floor: once a ground is present, any zone (even 0 km) is lawful. -/
theorem altered_zone_unbounded (z : EquineZones) (g : AlterationGrounds) (h : g.any = true) :
    equineZonesOk z (some g) = true := h

/-- Source: DL 79/2011 [anexo15] art. 12 (vigor 1900-01-01). Period of the measures: set by the Community procedure (`procedureMonths`) but never below 12 months when vaccination was done under art. 7 n.º 1 or art. 10 n.º 2. -/
def appliedPeriodMonths (procedureMonths : Nat) (vaccinatedUnderArt7n1OrArt10n2 : Bool) : Nat :=
  if vaccinatedUnderArt7n1OrArt10n2 then max procedureMonths 12 else procedureMonths

theorem period_floor (p : Nat) : 12 ≤ appliedPeriodMonths p true := by
  simp [appliedPeriodMonths]; omega

theorem period_monotone (v : Bool) (p q : Nat) (h : p ≤ q) :
    appliedPeriodMonths p v ≤ appliedPeriodMonths q v := by
  cases v <;> simp [appliedPeriodMonths] <;> omega

/-- Infractions of art. 19 n.º 1 (peste equina). -/
inductive Infraction15
  | notifyDGV            -- a) art. 3
  | suspicionMeasures    -- b) art. 5
  | vaccination          -- c) arts. 6 and 11
  | confirmationMeasures -- d) art. 7
  | zoneMeasures         -- e) arts. 9 and 10
  | applicationMeasures  -- f) arts. 12 and 13
  | obstruction          -- g) arts. 5, 7, 9 to 14
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo15] art. 19 n.º 1 (vigor 1900-01-01). An act is a contra-ordenação when at least one of the seven listed infractions occurs. -/
def isContraOrdenacao15 (occurs : Infraction15 → Bool) : Bool :=
  [Infraction15.notifyDGV, .suspicionMeasures, .vaccination, .confirmationMeasures, .zoneMeasures,
    .applicationMeasures, .obstruction].any occurs

/-- Source: DL 79/2011 [anexo15] art. 19 n.º 2 and 3 (vigor 1900-01-01). Coima frame by offender and degree; tentativa and negligência halve both limits. -/
def a15_art19_frame : Offender → Fault → Cents × Cents := frame

/-- Source: DL 79/2011 [anexo15] art. 19 n.º 4 (vigor 1900-01-01). Coimas and accessory sanctions are applied by the DGV. -/
def a15_art19_competent : Authority := .dgv

/-- Source: DL 79/2011 [anexo15] art. 20 n.º 1 (vigor 1900-01-01). Shares of the product of the coimas: 60 % Estado, 10 % autuante, 10 % instrução, 20 % decisão. -/
def a15_art20_share : Recipient → Rate := share

/-- Source: DL 79/2011 [anexo15] art. 20 n.º 2 (vigor 1900-01-01). Product in the Regiões Autónomas is the regions' own revenue (two readings). -/
def a15_art20_distribution : Reading → Bool → Cents → Recipient → Int := distribution

/-- Source: DL 79/2011 [anexo15] art. 21 n.º 1 (vigor 1900-01-01). Accessory sanctions a) to d) together with a coima, by gravity and culpa. -/
def a15_art21_canApply : Bool → Bool → Sanction → Bool := canApply

/-- Source: DL 79/2011 [anexo15] art. 21 n.º 2 (vigor 1900-01-01). Sanctions b) to d) last at most two years from the final decision. -/
def a15_art21_durationOk : Sanction → Date → Date → Bool := durationOk

/-! ## anexo17 (Anexo XI, comércio de animais) -/

/-- Reading of art. 6 n.º 3 c)/e) for suídeos. -/
inductive SuidReading
  | cumulative   -- c) and e) both required
  | alternative  -- c) or the test of e)
  deriving DecidableEq, Repr

/-- Conditions common to all ungulates, n.º 1 a) to e). -/
structure Ungulate where
  identifiedPortaria575 : Bool           -- a)
  notEradicationCull : Bool              -- b)
  notFmdVaccinated : Bool                -- c), first limb
  meetsDL108AndAnnexI : Bool             -- c), second limb
  holdingNotUnderPoliceMeasures : Bool   -- d), holding as in art. 4 n.º 2 c) and d) of the intra-Community regime
  heldSinceBirth : Bool                  -- d)
  daysOnHoldingBeforeDispatch : Nat      -- d)
  hasCertificate : Bool                  -- e)

/-- n.º 2: ruminants. -/
structure Ruminant where
  fromTbBrucellosisFreeHerd : Bool       -- a)
  meetsPolicingRules : Bool              -- b)
  noCaseLast42DaysBeforeLoading : Bool   -- c)
  testDaysBeforeDispatch : Nat           -- c)
  testsNegative : Bool                   -- c)

/-- n.º 3: suídeos. -/
structure Suid where
  notFromAfricanSwineFeverZone : Bool    -- a)
  notRestrictedClassicalSwineFever : Bool -- b)
  fromBrucellosisFreeHerd : Bool         -- c)
  meetsPolicingRulesSwine : Bool         -- d)
  testDaysBeforeDispatch : Nat           -- e)
  testNegative : Bool                    -- e)

/-- Species group of the ungulate being traded. -/
inductive UngulateKind
  | ruminant (r : Ruminant)
  | suid (s : Suid)
  | other

/-- The test of n.º 3 e): done at most 30 days before dispatch, negative. -/
def Suid.testedOk (s : Suid) : Bool := decide (s.testDaysBeforeDispatch ≤ 30) && s.testNegative

/-- The condition of n.º 3 e): a suídeo not from a free herd must have been tested. -/
def Suid.eCondition (s : Suid) : Bool := s.fromBrucellosisFreeHerd || s.testedOk

/-- n.º 3 under a reading. -/
def suidOk (rd : SuidReading) (s : Suid) : Bool :=
  s.notFromAfricanSwineFeverZone && s.notRestrictedClassicalSwineFever && s.meetsPolicingRulesSwine &&
  match rd with
  | .cumulative => s.fromBrucellosisFreeHerd && s.eCondition
  | .alternative => s.fromBrucellosisFreeHerd || s.testedOk

/-- n.º 2. -/
def ruminantOk (r : Ruminant) : Bool :=
  r.fromTbBrucellosisFreeHerd && r.meetsPolicingRules && r.noCaseLast42DaysBeforeLoading &&
  decide (r.testDaysBeforeDispatch ≤ 30) && r.testsNegative

/-- Source: DL 79/2011 [anexo17] art. 6 n.º 1, 2, 3 and 4 (vigor 1900-01-01). An ungulate may be traded only if n.º 1 a) to e) hold and, for ruminants, n.º 2 and, for suídeos, n.º 3 (two readings of c)/e)); n.º 4 test criteria are set elsewhere. -/
def ungulateTradeOk (rd : SuidReading) (u : Ungulate) (k : UngulateKind) : Bool :=
  u.identifiedPortaria575 && u.notEradicationCull && u.notFmdVaccinated && u.meetsDL108AndAnnexI &&
  u.holdingNotUnderPoliceMeasures && (u.heldSinceBirth || decide (30 ≤ u.daysOnHoldingBeforeDispatch)) &&
  u.hasCertificate &&
  match k with
  | .ruminant r => ruminantOk r
  | .suid s => suidOk rd s
  | .other => true

/-- Finding that depends on the reading: if the list of n.º 3 is cumulative, e) adds nothing, and
the suid test is the same as without e). No defect if e) is the alternative to c). -/
theorem suids_e_redundant_literal (s : Suid) :
    suidOk .cumulative s =
      (s.notFromAfricanSwineFeverZone && s.notRestrictedClassicalSwineFever && s.meetsPolicingRulesSwine &&
        s.fromBrucellosisFreeHerd) := by
  cases h : s.fromBrucellosisFreeHerd <;> simp [suidOk, Suid.eCondition, h]

/-- The two readings differ: a suid from a non-free herd but tested negative is lawful only under `alternative`. -/
theorem suids_readings_differ :
    ∃ s : Suid, suidOk .cumulative s = false ∧ suidOk .alternative s = true :=
  ⟨⟨true, true, false, true, 10, true⟩, by decide, by decide⟩

/-- The alternative reading is strictly weaker: whatever passes the cumulative reading passes it. -/
theorem suid_cumulative_implies_alternative (s : Suid) (h : suidOk .cumulative s = true) :
    suidOk .alternative s = true := by
  cases h1 : s.fromBrucellosisFreeHerd <;> simp [suidOk, Suid.eCondition, Suid.testedOk, h1] at h ⊢ <;> simp_all

/-- Bird trade, n.º 1. -/
structure BirdTrade where
  noInfluenzaDiagnosedLast30Days : Bool  -- a)
  notUnderNewcastleRestrictions : Bool   -- b)
  importedFromThirdCountry : Bool        -- c)
  quarantined : Bool                     -- c)

/-- State of a prohibition that lasts `min` units after the last case and after the end of the control/treatment
(`none`: no case; `some (sinceCase, none)`: case, controls not yet completed). -/
def prohibitionLifted (min : Nat) : Option (Nat × Option Nat) → Bool
  | none => true
  | some (_, none) => false
  | some (sinceCase, some sinceControl) => decide (min ≤ sinceCase) && decide (min ≤ sinceControl)

/-- n.º 2: psitacídeos. -/
structure Psittacine where
  psittacosisHistory : Option (Nat × Option Nat) -- months since last case, months since treatment under vet control
  identifiedPortaria575 : Bool                  -- b)
  commercialDocumentVisaed : Bool               -- c)

/-- Source: DL 79/2011 [anexo17] art. 7 n.º 1 and 2 (vigor 1900-01-01). Birds not covered by other legislation may be traded only if no avian influenza in the last 30 days, no Newcastle restriction and, if imported, quarantined; psitacídeos must in addition meet n.º 2 a) to c). -/
def birdTradeOk (b : BirdTrade) (p : Option Psittacine) : Bool :=
  b.noInfluenzaDiagnosedLast30Days && b.notUnderNewcastleRestrictions &&
  (!b.importedFromThirdCountry || b.quarantined) &&
  match p with
  | none => true
  | some p => prohibitionLifted 2 p.psittacosisHistory && p.identifiedPortaria575 && p.commercialDocumentVisaed

/-- Source: DL 79/2011 [anexo17] art. 7 n.º 3 (vigor 1900-01-01). When a health certificate is required for birds moving in national territory, the birds must be accompanied by it. -/
def birdCirculationOk (certificateRequired accompaniedByCertificate : Bool) : Bool :=
  !certificateRequired || accompaniedByCertificate

/-- The genus of traded bees. -/
inductive BeeGenus
  | apis
  | bombus
  deriving DecidableEq, Repr

/-- The isolated structure of n.º 2 (Bombus). -/
structure IsolatedStructure where
  recognisedAndSupervised : Bool
  foulbroodFree : Bool
  inspectedJustBeforeDispatch : Bool
  noClinicalSignsOrSuspicion : Bool

/-- All conditions of the isolated structure. -/
def IsolatedStructure.ok (s : IsolatedStructure) : Bool :=
  s.recognisedAndSupervised && s.foulbroodFree && s.inspectedJustBeforeDispatch && s.noClinicalSignsOrSuspicion

/-- Facts for trade in bees. -/
structure BeeTrade where
  /-- a): `none` no case of loque americana in the zone; `some (days since last case, days since all hives within 3 km were checked by the DGV and infected hives burned/treated and checked)` -/
  foulbrood : Option (Nat × Option Nat)
  freeRadiusKm : Nat                    -- b)
  noInfestationRecorded : Bool          -- b)
  visualExamDone : Bool                 -- c)
  healthCertificate : Bool              -- d)

/-- Source: DL 79/2011 [anexo17] art. 8 n.º 1 and 2 (vigor 1900-01-01). Bees may be traded if a) the foulbrood prohibition (30 days from last case and from completed controls) is over, b) no Aethina/Tropilaelaps restriction within 100 km, c) visual exam, d) certificate; Bombus may replace a) by an isolated structure. -/
def beeTradeOk (g : BeeGenus) (t : BeeTrade) (iso : Option IsolatedStructure) : Bool :=
  let a := prohibitionLifted 30 t.foulbrood
  let a' := match g, iso with
    | .bombus, some s => a || s.ok
    | _, _ => a
  a' && decide (100 ≤ t.freeRadiusKm) && t.noInfestationRecorded && t.visualExamDone && t.healthCertificate

/-- Source: DL 79/2011 [anexo17] art. 10 n.º 1 (vigor 2015-02-04). Trade in visons and raposas from holdings (or in contact with animals of holdings) with rabies in the last six months is prohibited unless systematically vaccinated. -/
def furAnimalTradeProhibited (rabiesInLast6Months systematicVaccination : Bool) : Bool :=
  rabiesInLast6Months && !systematicVaccination

/-- Facts for trade in cães, gatos e furões. -/
structure PetTrade where
  meetsReg576Art6AndIfApplicableArt7 : Bool  -- n.º 2 a)
  clinicalExamHoursBeforeDispatch : Nat      -- n.º 2 b)
  examByAuthorisedVet : Bool                 -- n.º 2 b)
  accompaniedByTracesCertificate : Bool      -- n.º 2 c)
  certificateSignedByOfficialVet : Bool      -- n.º 3
  certificateDeclaresAttestationInIdDocument : Bool -- n.º 3
  examFoundFitForJourney : Bool              -- n.º 3

/-- Source: DL 79/2011 [anexo17] art. 10 n.º 2 and 3 (vigor 2015-02-04). Dogs, cats and ferrets may be traded if they meet Reg. 576/2013, had a clinical exam by an authorised veterinarian within 48 hours before dispatch, and travel with a TRACES certificate signed by an official veterinarian with the n.º 3 declarations. -/
def petTradeOk (t : PetTrade) : Bool :=
  t.meetsReg576Art6AndIfApplicableArt7 && decide (t.clinicalExamHoursBeforeDispatch ≤ 48) && t.examByAuthorisedVet &&
  t.accompaniedByTracesCertificate && t.certificateSignedByOfficialVet &&
  t.certificateDeclaresAttestationInIdDocument && t.examFoundFitForJourney

/-- Whether "a partir de e com destino a organismos aprovados" also qualifies the trade in animals. -/
inductive CertReading
  | approvedBodiesBothLimbs
  | approvedBodiesOnlyGametes
  deriving DecidableEq, Repr

/-- What is traded. -/
inductive Merchandise
  | animals
  | gametes   -- sémen, óvulos ou embriões
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo17] art. 14 n.º 1 (vigor 1900-01-01). A certificate is required for trade in animals sensitive to the diseases in annexes A or B when the destination State has a surveillance/control programme or is free, and for their gametes between approved bodies (two readings of the scope of "organismos aprovados"). -/
def certificateRequired (rd : CertReading) (what : Merchandise) (sensitive destinationProgrammeOrFree betweenApprovedBodies : Bool) : Bool :=
  sensitive &&
  match what with
  | .animals => destinationProgrammeOrFree && (rd == .approvedBodiesOnlyGametes || betweenApprovedBodies)
  | .gametes => betweenApprovedBodies

/-- The readings differ for sensitive animals bound for a State with a programme but not between approved bodies. -/
theorem cert_readings_differ :
    certificateRequired .approvedBodiesBothLimbs .animals true true false = false ∧
    certificateRequired .approvedBodiesOnlyGametes .animals true true false = true := by decide

/-- Source: DL 79/2011 [anexo17] art. 14 n.º 2 (vigor 1900-01-01). The certificate is issued by the veterinarian responsible for the origin body, states the approved origin and accompanies the consignment. -/
def certificateValid (issuedByResponsibleVet statesApprovedOrigin accompaniesTransport : Bool) : Bool :=
  issuedByResponsibleVet && statesApprovedOrigin && accompaniesTransport

/-- Source: DL 79/2011 [anexo17] art. 14 n.º 3 (vigor 1900-01-01). To be approved, a body must submit to the DGV all supporting documents on annex C requirements. -/
def approvalDossierSubmitted (allDocumentsOnAnnexC : Bool) : Bool := allDocumentsOnAnnexC

/-- Outcome of an application. -/
inductive Decision
  | granted
  | refused
  deriving DecidableEq, Repr

/-- Status of an application. -/
inductive Status
  | pending
  | granted
  | refused
  deriving DecidableEq, Repr

/-- Status `elapsed` days after receipt when a decision may have been communicated (`some (day, d)`); after `limit`
days without communication the application is deemed granted, and a later refusal changes nothing. -/
def tacitStatus (limit elapsed : Nat) (communicated : Option (Nat × Decision)) : Status :=
  match communicated with
  | some (k, d) =>
      if k ≤ limit then (match d with | .granted => .granted | .refused => .refused) else .granted
  | none => if limit < elapsed then .granted else .pending

/-- Source: DL 79/2011 [anexo17] art. 14 n.º 4 (vigor 1900-01-01). The DGV decides within 60 days of receiving the dossier; if no decision was communicated by then the application is deemed granted. -/
def approvalStatus (elapsedDays : Nat) (communicated : Option (Nat × Decision)) : Status :=
  tacitStatus 60 elapsedDays communicated

/-- A refusal communicated after the 60 days is ineffective: the approval is already tacit. -/
theorem late_refusal_ineffective (k elapsed : Nat) (h : 60 < k) :
    approvalStatus elapsed (some (k, .refused)) = .granted := by
  simp [approvalStatus, tacitStatus]
  omega

/-- Nothing is pending after 60 days. -/
theorem not_pending_after_deadline (elapsed : Nat) (c : Option (Nat × Decision)) (h : 60 < elapsed) (hc : c = none) :
    approvalStatus elapsed c ≠ .pending := by
  subst hc; simp [approvalStatus, tacitStatus, h]

/-- Source: DL 79/2011 [anexo17] art. 14 n.º 5 (vigor 1900-01-01). Approved bodies receive an approval number and are listed publicly. -/
def approvedBodyListed (hasApprovalNumber onPublicList : Bool) : Bool := hasApprovalNumber && onPublicList

/-- n.º 1 of art. 18: the application form content. -/
structure RegistrationForm where
  identification : Bool          -- a)
  activitiesDescribed : Bool     -- b)
  responsibleVetNamed : Bool     -- c)

/-- n.º 2: the accompanying documents. -/
structure RegistrationDocs where
  termoDeResponsabilidade : Bool           -- a)
  licenceOrTacitApproval : Bool            -- b)
  floorPlanAndDescription : Bool           -- c)
  quarantinePlan : Bool                    -- d)
  prophylaxisPlan : Bool                   -- e)
  vetAcceptance : Bool                     -- f)
  feePaid : Bool                           -- g)

/-- Source: DL 79/2011 [anexo17] art. 18 n.º 1 and 2 (vigor 1900-01-01). The form and all documents a) to g) are required (the quarantine plan only where applicable). -/
def registrationComplete (f : RegistrationForm) (d : RegistrationDocs) (quarantineApplicable : Bool) : Bool :=
  f.identification && f.activitiesDescribed && f.responsibleVetNamed &&
  d.termoDeResponsabilidade && d.licenceOrTacitApproval && d.floorPlanAndDescription &&
  (!quarantineApplicable || d.quarantinePlan) && d.prophylaxisPlan && d.vetAcceptance && d.feePaid

/-- Source: DL 79/2011 [anexo17] art. 18 n.º 3 (vigor 1900-01-01). For an electronic submission the date of sending is the date of presentation; the text says nothing for other means (`none`). -/
def presentationDate (electronic : Bool) (sent : Date) : Option Date :=
  if electronic then some sent else none

/-- Source: DL 79/2011 [anexo17] art. 18 n.º 4 (vigor 1900-01-01). The DGV must ask for missing items within 5 days of receiving the form and gives an unextendable deadline of at most 10 days. -/
def requestCompliant (received requested : Date) (fixedDeadlineDays : Nat) : Bool :=
  decide (received.toDays ≤ requested.toDays) && decide (requested.toDays ≤ received.toDays + 5) &&
  decide (fixedDeadlineDays ≤ 10)

/-- Source: DL 79/2011 [anexo17] art. 18 n.º 4 (vigor 1900-01-01). Subsequent steps are suspended during the fixed deadline, counted from the request. -/
def processSuspended (today requested : Date) (fixedDeadlineDays : Nat) : Bool :=
  decide (requested.toDays ≤ today.toDays) && decide (today.toDays ≤ requested.toDays + fixedDeadlineDays)

/-- Source: DL 79/2011 [anexo17] art. 18 n.º 5 (vigor 1900-01-01). The file is duly instructed on the date of receipt of the last missing item (else on receipt). -/
def instructionDay (received : Date) (missingItemReceipts : List Date) : Nat :=
  missingItemReceipts.foldl (fun m d => max m d.toDays) received.toDays

theorem foldl_max_ge (l : List Date) (init : Nat) : init ≤ l.foldl (fun m d => max m d.toDays) init := by
  induction l generalizing init with
  | nil => simp
  | cons x xs ih => exact Nat.le_trans (Nat.le_max_left _ _) (ih _)

/-- The file is never instructed before it was received; late items push the date (and so the 20-day decision
deadline of art. 20) forward. -/
theorem instruction_after_receipt (received : Date) (items : List Date) :
    received.toDays ≤ instructionDay received items := foldl_max_ge items _

/-- Source: DL 79/2011 [anexo17] art. 20 (vigor 1900-01-01). The director-general decides within 20 days of the correct instruction of the request. -/
def decisionTimely (instructionDay decisionDay : Nat) : Bool :=
  decide (decisionDay ≤ instructionDay + 20)

/-- Source: DL 79/2011 [anexo17] art. 22 n.º 1, 2 and 3 (vigor 2015-02-04). Import conditions must be at least equivalent to chapter II (and, for dogs, cats and ferrets, to the cited provisions of Reg. 576/2013) and such animals travel with a certificate signed by an official veterinarian declaring the clinical exam within 48 hours before dispatch by an authorised veterinarian and fitness for the journey. -/
def importOk (equivalentToChapterII : Bool) (isPet : Bool) (equivalentToReg576Provisions : Bool)
    (certificateSignedByOfficialVet : Bool) (examHoursBeforeDispatch : Nat) (examByAuthorisedVet fitForJourney : Bool) : Bool :=
  equivalentToChapterII &&
  (!isPet || (equivalentToReg576Provisions && certificateSignedByOfficialVet &&
    decide (examHoursBeforeDispatch ≤ 48) && examByAuthorisedVet && fitForJourney))

/-- Infractions of art. 29 n.º 1. -/
inductive Infraction17
  | notifyDGV        -- a) art. 4 n.º 2
  | tradeAnimals     -- b) arts. 5 to 10
  | tradeGametes     -- c) arts. 11 and 12
  | operatorActivity -- d) art. 15
  | imports          -- e) arts. 22 to 24
  | obstruction      -- f)
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo17] art. 29 n.º 1 (vigor 1900-01-01). An act is a contra-ordenação when one of the six listed infractions occurs. -/
def isContraOrdenacao17 (occurs : Infraction17 → Bool) : Bool :=
  [Infraction17.notifyDGV, .tradeAnimals, .tradeGametes, .operatorActivity, .imports, .obstruction].any occurs

/-- Source: DL 79/2011 [anexo17] art. 29 n.º 2 and 3 (vigor 1900-01-01). Coima frame; tentativa and negligência halve both limits. -/
def a17_art29_frame : Offender → Fault → Cents × Cents := frame

/-- Source: DL 79/2011 [anexo17] art. 29 n.º 4 (vigor 1900-01-01). Coimas and accessory sanctions are applied by the DGV. -/
def a17_art29_competent : Authority := .dgv

/-- Source: DL 79/2011 [anexo17] art. 30 n.º 1 (vigor 1900-01-01). Shares of the product of the coimas: 60 % Estado, 10 % autuante, 10 % instrução, 20 % decisão. -/
def a17_art30_share : Recipient → Rate := share

/-- Source: DL 79/2011 [anexo17] art. 30 n.º 2 (vigor 1900-01-01). Product in the Regiões Autónomas is the regions' own revenue (two readings). -/
def a17_art30_distribution : Reading → Bool → Cents → Recipient → Int := distribution

/-- Source: DL 79/2011 [anexo17] art. 31 n.º 1 (vigor 1900-01-01). Accessory sanctions a) to d) together with a coima, by gravity and culpa. -/
def a17_art31_canApply : Bool → Bool → Sanction → Bool := canApply

/-- Source: DL 79/2011 [anexo17] art. 31 n.º 2 (vigor 1900-01-01). Sanctions b) to d) last at most two years from the final decision. -/
def a17_art31_durationOk : Sanction → Date → Date → Bool := durationOk

/-! ## anexo18 (Anexo XII, doença de Newcastle) -/

/-- Conditions of the derogation of art. 6 n.º 4. -/
structure Derogation where
  officialSurveillanceDays : Nat
  art5Measures : Bool              -- a), b), d), e), f) of art. 5 n.º 2 applied
  birdsLeaveOnlyToDesignatedSlaughterhouse : Bool

/-- Source: DL 79/2011 [anexo18] art. 6 n.º 1 e) and 4 (vigor 1900-01-01). Poultry may be reintroduced after at least 21 days of vazio sanitário when that measure was determined; the derogation of n.º 4 needs 30 days of official surveillance, the art. 5 measures and direct shipping only to the designated slaughterhouse. -/
def restockingAllowed (emptyMeasureDetermined : Bool) (emptyDays : Nat) (d : Option Derogation) : Bool :=
  match d with
  | some d => decide (30 ≤ d.officialSurveillanceDays) && d.art5Measures && d.birdsLeaveOnlyToDesignatedSlaughterhouse
  | none => !emptyMeasureDetermined || decide (21 ≤ emptyDays)

/-- Source: DL 79/2011 [anexo18] art. 6 n.º 2 (vigor 1900-01-01). Cleaning and disinfection may be ordered after the slaughter and destruction operations of n.º 1 a) and b). -/
def mayOrderCleaning (slaughterDone destructionDone : Bool) : Bool := slaughterDone && destructionDone

/-- Source: DL 79/2011 [anexo18] art. 6 n.º 3 (vigor 1900-01-01). The n.º 1 measures may be extended to another holding when its location, topography or contacts allow suspecting contamination. -/
def mayExtendMeasures (suspectedContaminationByLocationTopographyOrContacts : Bool) : Bool :=
  suspectedContaminationByLocationTopographyOrContacts

/-- Source: DL 79/2011 [anexo18] art. 6 n.º 5 (vigor 1900-01-01). The slaughterhouse authority is told in advance and the birds are kept and slaughtered separately. -/
def slaughterhouseHandlingOk (authorityInformed keptAndSlaughteredSeparately : Bool) : Bool :=
  authorityInformed && keptAndSlaughteredSeparately

/-- Source: DL 79/2011 [anexo18] art. 8 n.º 1 (vigor 1900-01-01). A holding must be placed under official control when the official veterinarian suspects poultry may be contaminated. -/
def mustBeUnderOfficialControl (officialVetSuspectsContamination : Bool) : Bool := officialVetSuspectsContamination

/-- Source: DL 79/2011 [anexo18] art. 8 n.º 3 and 4 (vigor 1900-01-01). From a holding under control, poultry may leave only by direct transport to a slaughterhouse under official surveillance for immediate slaughter, and that authorisation depends on a clinical exam of all poultry excluding Newcastle disease. -/
def poultryMayLeave (underOfficialControl directToSlaughterUnderSurveillance clinicalExamExcludesDisease : Bool) : Bool :=
  !underOfficialControl || (directToSlaughterUnderSurveillance && clinicalExamExcludesDisease)

/-- Readings of art. 8 n.º 5. -/
inductive RestrictionReading
  | exactly21
  | between7And21
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo18] art. 8 n.º 5 (vigor 1900-01-01). Movement restrictions apply 21 days from the last potential contamination, never less than 7 days (two readings). -/
def restrictionDurationOk (rd : RestrictionReading) (days : Nat) : Bool :=
  match rd with
  | .exactly21 => decide (days = 21)
  | .between7And21 => decide (7 ≤ days) && decide (days ≤ 21)

/-- Whether the restrictions still apply `daysSince` days after the last potential contamination. -/
def restrictionsApply (duration daysSince : Nat) : Bool := decide (daysSince < duration)

theorem exactly21_implies_flexible (d : Nat) (h : restrictionDurationOk .exactly21 d = true) :
    restrictionDurationOk .between7And21 d = true := by
  simp [restrictionDurationOk] at h ⊢
  omega

/-- Source: DL 79/2011 [anexo18] art. 8 n.º 6 (vigor 1900-01-01). The measures may be limited to part of the holding if its poultry are housed, treated and fed completely separately and by different staff. -/
def mayLimitToPart (housedSeparately treatedAndFedSeparately distinctStaff : Bool) : Bool :=
  housedSeparately && treatedAndFedSeparately && distinctStaff

/-- Source: DL 79/2011 [anexo18] art. 8 n.º 7 (vigor 1900-01-01). With grounds to suspect a loft of homing pigeons, transport out of the loft is prohibited for 21 days. -/
def pigeonTransportProhibited (suspected : Bool) (daysSinceRestriction : Nat) : Bool :=
  suspected && decide (daysSinceRestriction < 21)

/-- Source: DL 79/2011 [anexo18] art. 9 n.º 1 and 3 (vigor 1900-01-01). On confirmation the protection zone has radius at least 3 km inside a surveillance zone of radius at least 10 km; both may be reduced if the epidemiological inquiry shows the outbreak has no extension. -/
def newcastleZonesOk (protectionKm surveillanceKm : Nat) (inquiryShowsNoExtension : Bool) : Bool :=
  decide (protectionKm ≤ surveillanceKm) &&
  (inquiryShowsNoExtension || (decide (3 ≤ protectionKm) && decide (10 ≤ surveillanceKm)))

/-- Measures of the protection zone, n.º 1 a) to g) of art. 10. -/
structure ProtectionMeasures where
  identifiedHoldings : Bool        -- a)
  periodicVisits : Bool            -- b)
  housing : Bool                   -- c)
  disinfectionAtEntries : Bool     -- d)
  movementControl : Bool           -- e)
  manureBan : Bool                 -- f)
  gatheringsBan : Bool             -- g)

/-- All seven measures applied. -/
def ProtectionMeasures.complete (m : ProtectionMeasures) : Bool :=
  m.identifiedHoldings && m.periodicVisits && m.housing && m.disinfectionAtEntries &&
  m.movementControl && m.manureBan && m.gatheringsBan

/-- Kinds of authorised exit from a holding in the protection zone. -/
inductive ExitKind
  | poultryToSlaughter   -- a)
  | dayOldOrLayers       -- b)
  | hatchingEggs         -- c)
  deriving DecidableEq, Repr

/-- Facts for an exit authorisation. -/
structure ExitFacts where
  dgvAuthorised : Bool
  destinationDesignatedByDGV : Bool          -- a) slaughterhouse, c) hatchery
  meatBearsSalubrityMark : Bool              -- a)
  destinationInSurveillanceZoneNoOtherPoultry : Bool -- b)
  shippingOutsideSurveillanceImpossible : Bool -- b)
  destinationUnderOfficialControl : Bool     -- b)
  eggsAndPackagingDisinfected : Bool         -- c)
  directTransport : Bool                     -- d)
  underOfficialControl : Bool                -- d)
  sanitaryInspectionByOfficialVet : Bool     -- d)
  vehiclesCleanedAndDisinfected : Bool       -- d)

/-- Source: DL 79/2011 [anexo18] art. 10 n.º 1 and 2 (vigor 1900-01-01). The seven protection-zone measures apply; poultry and hatching eggs may leave a holding only with DGV authorisation for the three listed movements, each under its conditions and always under n.º 2 d). -/
def exitAllowed (k : ExitKind) (f : ExitFacts) : Bool :=
  f.dgvAuthorised && f.directTransport && f.underOfficialControl && f.sanitaryInspectionByOfficialVet &&
  f.vehiclesCleanedAndDisinfected &&
  match k with
  | .poultryToSlaughter => f.destinationDesignatedByDGV && f.meatBearsSalubrityMark
  | .dayOldOrLayers => f.destinationInSurveillanceZoneNoOtherPoultry && f.shippingOutsideSurveillanceImpossible &&
      f.destinationUnderOfficialControl
  | .hatchingEggs => f.destinationDesignatedByDGV && f.eggsAndPackagingDisinfected

/-- Without DGV authorisation nothing leaves. -/
theorem no_exit_without_authorisation (k : ExitKind) (f : ExitFacts) (h : f.dgvAuthorised = false) :
    exitAllowed k f = false := by
  simp [exitAllowed, h]

/-- Source: DL 79/2011 [anexo18] art. 10 n.º 3 (vigor 1900-01-01). Protection-zone measures last at least 21 days after the preliminary cleaning and disinfection of the infected holding, after which the zone becomes part of the surveillance zone. -/
def protectionMeasuresRequired (daysSinceCleaning : Nat) : Bool := decide (daysSinceCleaning < 21)

/-- Measures of the surveillance zone, art. 11 n.º 1 a) to g). -/
structure SurveillanceMeasures where
  identifiedHoldings : Bool        -- a)
  movementControl : Bool           -- b)
  poultryExitRules : Bool          -- c)
  hatchingEggRules : Bool          -- d)
  manureLeaveBan : Bool            -- e)
  gatheringsBan : Bool             -- f)
  transportBan : Bool              -- g)

/-- All seven measures applied. -/
def SurveillanceMeasures.complete (m : SurveillanceMeasures) : Bool :=
  m.identifiedHoldings && m.movementControl && m.poultryExitRules && m.hatchingEggRules &&
  m.manureLeaveBan && m.gatheringsBan && m.transportBan

/-- Source: DL 79/2011 [anexo18] art. 11 n.º 1 c) and d) (vigor 1900-01-01). In the first 15 days poultry may leave the surveillance zone only directly to a slaughterhouse designated by the DGV; hatching eggs only to designated hatcheries, disinfected. -/
def surveillanceExitAllowed (isEggs : Bool) (daysSinceZoneStart : Nat) (toDesignatedDestination directToSlaughter disinfected : Bool) : Bool :=
  if isEggs then toDesignatedDestination && disinfected
  else decide (15 ≤ daysSinceZoneStart) || (toDesignatedDestination && directToSlaughter)

/-- Source: DL 79/2011 [anexo18] art. 11 n.º 2 (vigor 1900-01-01). Surveillance-zone measures last at least 30 days after the preliminary cleaning and disinfection of the infected holding. -/
def surveillanceMeasuresRequired (daysSinceCleaning : Nat) : Bool := decide (daysSinceCleaning < 30)

/-- Whichever of the two regimes is required on a day after cleaning: protection, then surveillance. -/
def regimeRequired (daysSinceCleaning : Nat) : Bool :=
  protectionMeasuresRequired daysSinceCleaning || surveillanceMeasuresRequired daysSinceCleaning

/-- No gap: for the first 30 days after cleaning some regime always applies, so when the protection zone becomes part of
the surveillance zone after 21 days the area stays covered until day 30. -/
theorem no_gap_after_protection (d : Nat) (h : d < 30) : regimeRequired d = true := by
  simp [regimeRequired, surveillanceMeasuresRequired, h]

/-- Source: DL 79/2011 [anexo18] art. 19 n.º 1 and 2 (vigor 1900-01-01). On confirmation the DGV may delimit a zone and period of systematic vaccination; in that case vaccination or revaccination is prohibited on holdings under the art. 5 restrictions. -/
def vaccinationAllowedOnHolding (emergencyVaccinationOrdered underArt5Restrictions : Bool) : Bool :=
  !(emergencyVaccinationOrdered && underArt5Restrictions)

/-- Source: DL 79/2011 [anexo18] art. 19 n.º 3 b) and 7 (vigor 1900-01-01). All poultry of the designated species born or introduced in the vaccination zone must be vaccinated, except flocks of special scientific value exempted by the DGV with protection and periodic serological controls. -/
def mustBeVaccinated (designatedSpecies bornOrIntroducedInZone : Bool) (exempt : Bool) (protectedAndSerologicallyControlled : Bool) : Bool :=
  designatedSpecies && bornOrIntroducedInZone && !(exempt && protectedAndSerologicallyControlled)

/-- Source: DL 79/2011 [anexo18] art. 19 n.º 3 c) and 4 (vigor 1900-01-01). During the vaccination operations designated poultry stay on the holding, except day-old chicks moved to a holding in the zone where they are vaccinated and poultry going directly to immediate slaughter (if the slaughterhouse is outside the zone, only after a sanitary inspection by the official veterinarian). -/
def mayLeaveDuringVaccination (dayOldToVaccinationHolding directToSlaughter slaughterhouseOutsideZone inspectedByOfficialVet : Bool) : Bool :=
  dayOldToVaccinationHolding || (directToSlaughter && (!slaughterhouseOutsideZone || inspectedByOfficialVet))

/-- Exits permitted after the operations, n.º 5. -/
inductive PostVaccinationExit
  | dayOldForMeat           -- a)
  | vaccinatedForSlaughter  -- b)
  | hatchingEggs            -- c)
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo18] art. 19 n.º 5 (vigor 1900-01-01). After the vaccination operations: day-old meat chicks to a holding where they are vaccinated and kept under surveillance until slaughter; birds vaccinated more than 21 days ago for immediate slaughter; hatching eggs from breeders vaccinated at least 21 days ago, disinfected with their packaging. -/
def postVaccinationExitAllowed (k : PostVaccinationExit) (daysSinceVaccination : Nat)
    (destinationVaccinatesAndUnderSurveillance eggsAndPackagingDisinfected : Bool) : Bool :=
  match k with
  | .dayOldForMeat => destinationVaccinatesAndUnderSurveillance
  | .vaccinatedForSlaughter => decide (21 < daysSinceVaccination)
  | .hatchingEggs => decide (21 ≤ daysSinceVaccination) && eggsAndPackagingDisinfected

/-- The two thresholds differ by one day: a bird vaccinated exactly 21 days ago may not go to slaughter under b) but its
eggs may leave under c). -/
theorem threshold_21_days :
    postVaccinationExitAllowed .vaccinatedForSlaughter 21 false false = false ∧
    postVaccinationExitAllowed .hatchingEggs 21 false true = true := by decide

/-- Source: DL 79/2011 [anexo18] art. 19 n.º 6 (vigor 1900-01-01). The measures of n.º 3 b) and n.º 5 stay after the end of the vaccination for three months, renewable for successive three-month periods. -/
def vaccinationMeasuresInForce (monthsSinceEnd renewals : Nat) : Bool :=
  decide (monthsSinceEnd < 3 * (renewals + 1))

/-- Infractions of art. 23 n.º 1. -/
inductive Infraction18
  | notifyDGV            -- a) art. 4
  | suspicionMeasures    -- b) art. 5
  | confirmationMeasures -- c) art. 6
  | protectionZone       -- d) art. 10
  | surveillanceZone     -- e) art. 11
  | movementMeasures     -- f) art. 12
  | cleaning             -- g) art. 13
  | vaccination          -- h) art. 18 n.º 1
  | kitchenWaste         -- i) art. 20
  | obstruction          -- j) arts. 5, 6, 8 to 13, 22
  deriving DecidableEq, Repr

/-- Source: DL 79/2011 [anexo18] art. 23 n.º 1 (vigor 1900-01-01). An act is a contra-ordenação when one of the ten listed infractions occurs. -/
def isContraOrdenacao18 (occurs : Infraction18 → Bool) : Bool :=
  [Infraction18.notifyDGV, .suspicionMeasures, .confirmationMeasures, .protectionZone, .surveillanceZone,
    .movementMeasures, .cleaning, .vaccination, .kitchenWaste, .obstruction].any occurs

/-- Source: DL 79/2011 [anexo18] art. 23 n.º 2 and 3 (vigor 1900-01-01). Coima frame; tentativa and negligência halve both limits. -/
def a18_art23_frame : Offender → Fault → Cents × Cents := frame

/-- Source: DL 79/2011 [anexo18] art. 23 n.º 4 (vigor 1900-01-01). Coimas and accessory sanctions are applied by the DGV. -/
def a18_art23_competent : Authority := .dgv

/-- The four copies of the coima frame are the same function. -/
theorem frames_agree : a15_art19_frame = a17_art29_frame ∧ a17_art29_frame = a18_art23_frame := ⟨rfl, rfl⟩

/-- The sanction rules of the three articles are the same functions. -/
theorem sanction_wrappers_agree :
    a14_art19_canApply = a15_art21_canApply ∧ a15_art21_canApply = a17_art31_canApply ∧
    a14_art19_durationOk = a15_art21_durationOk ∧ a15_art21_durationOk = a17_art31_durationOk := ⟨rfl, rfl, rfl, rfl⟩

end Law.Acts.DL_79_2011.P003

