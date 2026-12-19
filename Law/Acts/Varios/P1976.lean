import Law.Common

/-!
# Varios batch 1976: consortium scientific council (Portaria 60/2021), 2021 wine-certification aid
# (Portaria 115-A/2021), large-taxpayers unit selection (Portaria 318/2021), Lima estuary fishing rules
# (Portaria 370/2024), natural-constraint and Natura 2000 payments (Portaria 362/2024), pensioners' annual
# proof of life (Portaria 274/2025)

## Articles formalized
* Portaria 60/2021 art. 15 (council size from a) to e), 4-year term renewable twice, 2 ordinary meetings a year).
* Portaria 115-A/2021 art. 19 (eligibility: registration, certification in 2019 and 2020, drop ≥ 5 % rounded to one
  decimal and ≥ 1000 l), art. 20 (0,43 €/l, cap 7000 € or 50 000 € for SMEs), art. 21 (prior IB registration,
  window 31 May to 25 June 2021, SNIRA declarations by 31 January 2021), art. 22 (approval by 30 June 2021),
  art. 23 (payment by 31 December 2021).
* Portaria 318/2021 art. 2 (UGC selection criteria a) to i)), art. 4 (list of four years renewed automatically,
  inclusion from the first day of the 7th month, exit of non-joining group members on the last day of the 6th
  month of the following period, individuals for the four years after the notification year).
* Portaria 370/2024 art. 3 (vessels), art. 4 (gear specifications), art. 5 (conditions, distances, soak time,
  2-hour notice), art. 8 (bivalve catch caps), art. 9 (gear marking), art. 14 (entry into force 30 days after
  publication).
* Portaria 362/2024 art. 4 (active farmer), art. 8 (annual commitment), art. 15 (Anexo III bracket payment,
  minimum stocking 0,200 / 0,100 CN/ha, fallow up to 3×), art. 19 (maximum stocking 3 / 2 CN/ha), art. 20
  (Anexo V bracket payment, minimum stocking, fallow up to 2×), art. 24 (force majeure), art. 26 (area
  penalties, stocking reduction, candidate area cap).
* Portaria 274/2025 art. 10 (three digital steps, 15 October extension), art. 13 (presential/documental outcome,
  15 October notice), art. 15 (suspension of the pension).

## Modelling choices and readings
* Lengths in millimetres or centimetres as named; areas in ares (1/100 ha); stocking in milli-CN; money in cents.
  Bracket payments (€/ha × ares) are kept exact in units of 1/100 cent; the statute states no rounding.
* Portaria 115-A/2021 art. 19 d): the percentage drop is rounded half-up to one decimal, in tenths of a percent.
  A 4,95 % drop rounds to 5,0 % and qualifies (`rounding_admits_4_95_percent`).
* Portaria 370/2024 art. 3 n.º 1: main reading A: the open-deck local vessels of DL 73/2020 art. 28 n.º 4 (≤ 7 m,
  ≤ 26 kW) with the power ceiling raised to 40 kW (as art. 28 n.º 5 allows for local rules); reading B: those
  vessels, or any fishing vessel up to 40 kW. They differ for an 8 m, 30 kW vessel (`vessel_readings_differ`).
* Portaria 370/2024 art. 4 g) «com 60 mm de malhagem» is read as an exact mesh; art. 4 h) frame «altura de 20 cm»
  as a maximum. Art. 5 n.º 1 d) «tresmalho de fundo» is read as the bottom-set trammel (solheira) of art. 4 f).
* Portaria 370/2024 art. 5 n.º 1 g): the night ban is read as covering activity from boats only.
* Portaria 370/2024 art. 5 n.º 1 j) «mais de 24 horas consecutivas em cada período de 36 horas»: reading A limits
  each continuous soak to 24 h; reading B caps the hours set in every 36-hour window at 24. A schedule of 24 h set,
  1 h out, 24 h set passes A and fails B (`soak_readings_differ`). Under A the 36-hour window adds nothing.
* Portaria 318/2021 art. 4 n.º 7 «durante os quatro anos seguintes ao da notificação»: read as up to 31 December
  of the fourth year after the notification year.
* Portaria 362/2024 art. 26 n.º 2 b) «superior a 50 %» (of what is not said) is read as 50 % of the determined
  area, like a). N.º 2 c) is applied first, as a tolerance redefining the determined area (reading A).
* Portaria 274/2025 art. 15: a successful conclusion date (if any) in the year is the input.

## Findings
None.

## Notes (not findings)
* Portaria 362/2024 art. 26 n.º 2: a) and c) overlap for small parcels (e.g. 1 ha determined, 1,08 ha declared) and
  give different bases; the article states no order (`tolerance_and_penalty_overlap`). Read as tolerance first; the
  n.º 2 opening defers to the IFAP regulation, which may settle the order.
* Portaria 362/2024 art. 26 n.º 2: cliff at 50 %: a difference of exactly 50 % leaves a basis of 25 % of the
  determined area; any larger difference leaves none (`penalty_cliff_at_half`).
* Portaria 362/2024 art. 19: cliff at 2 ha: a 2 ha farm may carry 6 CN, a 2,01 ha mountain farm only 4,02 CN
  (`stocking_cliff_at_2ha`). Art. 15 n.º 6 allows fallow up to 3× and art. 20 n.º 5 up to 2× the sown area (different
  measures, not a conflict). The Anexo III payment stops growing at 150 ha (6400 € mountain, 3755 € elsewhere,
  `anexo3_max`).
* Portaria 115-A/2021: approval (art. 22, 30 June) comes 5 days after the window closes (art. 21, 25 June).
  The aid saturates at 16 280 l (non-SME) and 116 280 l (SME) (`aid_saturates`).
* Portaria 318/2021 art. 4 n.º 3-4: for a calendar tax year, a group member that never joins the group regime is
  followed from 1 July of the year to 30 June of the next (`calendar_year_phantom_member`).
* Portaria 274/2025: suspension happens exactly when no proof of life succeeds by 15 October
  (`suspended_iff_not_by_oct15`). Art. 13 n.º 4 tells of the 15 October deadline only after a failed attempt made by
  15 September; a later failed attempt still has until 15 October under art. 10 n.º 3 / art. 15.

## Left out
Judgement-based items (merit of council members, «relevantes», «parte importante», «força maior» comprovativos) are
Bool inputs; the IFAP/AT procedures; Anexo I CN conversion (the stocking inputs are already in CN); art. 26 n.º 7
reduction «a fixar em diploma próprio» (input).
-/

namespace Law.Acts.Varios.P1976

open Law

/-! ## Portaria 60/2021 art. 15 -/

/-- Source: Portaria 60/2021 [corpo] art. 15 n.º 1 (vigor 2024-04-06). Council size: one each from the science and health ministers, one per founding member, per partner and per municipality of the founding members. -/
def councilSize (founders partners municipalities : Nat) : Nat :=
  1 + 1 + founders + partners + municipalities

/-- Source: Portaria 60/2021 [corpo] art. 15 n.º 3 (vigor 2024-04-06). Four-year term, renewable for two more consecutive terms: at most 3 consecutive terms. -/
def councilTermYears : Nat := 4
def councilMaxConsecutiveTerms : Nat := 1 + 2

/-- Source: Portaria 60/2021 [corpo] art. 15 n.º 3 (vigor 2024-04-06). May a member start term number `k` (1-based) in a row? -/
def councilTermAllowed (k : Nat) : Bool := 1 ≤ k && k ≤ councilMaxConsecutiveTerms

/-- Source: Portaria 60/2021 [corpo] art. 15 n.º 4 (vigor 2024-04-06). Two ordinary meetings a year. -/
def councilOrdinaryMeetingsPerYear : Nat := 2

theorem council_max_continuous_service :
    (∀ k, councilTermAllowed k = true → k * councilTermYears ≤ 12) ∧ councilTermAllowed 3 = true := by
  refine ⟨fun k h => ?_, rfl⟩
  simp [councilTermAllowed, councilMaxConsecutiveTerms] at h
  simp [councilTermYears]; omega

/-! ## Portaria 115-A/2021 arts. 19-23 -/

/-- Drop in certified volume from 2019 to 2020, litres (0 if no drop). -/
def volumeDrop (v2019 v2020 : Nat) : Nat := v2019 - v2020

/-- Source: Portaria 115-A/2021 [decreto] art. 19 d) (vigor 1900-01-01). Percentage drop rounded half-up to one decimal, in tenths of a percent. -/
def dropTenthsPct (v2019 v2020 : Nat) : Nat :=
  if v2019 = 0 then 0 else (2000 * volumeDrop v2019 v2020 + v2019) / (2 * v2019)

/-- Source: Portaria 115-A/2021 [decreto] art. 19 (vigor 1900-01-01). Cumulative conditions a) to d): registration (when applicable), DO/IG certification in 2019 and 2020, DMEC record (or Porto seals) in both years, drop ≥ 5,0 % and ≥ 1000 l. -/
def wineAidEligible (registered certified2019 certified2020 recorded2019 recorded2020 : Bool)
    (v2019 v2020 : Nat) : Bool :=
  registered && certified2019 && certified2020 && recorded2019 && recorded2020 &&
    decide (50 ≤ dropTenthsPct v2019 v2020) && decide (1000 ≤ volumeDrop v2019 v2020)

/-- Source: Portaria 115-A/2021 [decreto] art. 20 (vigor 1900-01-01). 0,43 € per litre of drop, capped at 7000 € per beneficiary, 50 000 € for an SME. -/
def wineAid (sme : Bool) (v2019 v2020 : Nat) : Cents :=
  let cap : Int := if sme then 5000000 else 700000
  min (43 * (volumeDrop v2019 v2020 : Int)) cap

theorem rounding_admits_4_95_percent :
    wineAidEligible true true true true true 200000 190100 = true := by decide

theorem aid_saturates (v19 v20 : Nat) :
    (16280 ≤ volumeDrop v19 v20 → wineAid false v19 v20 = 700000) ∧
    (volumeDrop v19 v20 < 16280 → wineAid false v19 v20 < 700000) ∧
    (116280 ≤ volumeDrop v19 v20 → wineAid true v19 v20 = 5000000) := by
  simp only [wineAid, Bool.false_eq_true, if_false, if_true, Int.min_def]
  refine ⟨fun h => ?_, fun h => ?_, fun h => ?_⟩ <;> split <;> (unfold Cents at *; omega)

theorem eligible_aid_at_least_430 (r a b c d : Bool) (v19 v20 : Nat) (sme : Bool)
    (h : wineAidEligible r a b c d v19 v20 = true) : 43000 ≤ wineAid sme v19 v20 := by
  simp [wineAidEligible] at h
  cases sme <;> simp only [wineAid, Bool.false_eq_true, if_false, if_true, Int.min_def] <;> split <;> (unfold Cents at *; omega)

/-- Source: Portaria 115-A/2021 [decreto] art. 21 n.º 1 a n.º 3 (vigor 2021-06-19). Application valid: IB registered beforehand, submitted between 31 May and 25 June 2021. -/
def applicationTimely (ibRegisteredBefore : Bool) (submitted : Date) : Bool :=
  ibRegisteredBefore && decide (⟨2021, 5, 31⟩ ≤ submitted) && decide (submitted ≤ (⟨2021, 6, 25⟩ : Date))

/-- Source: Portaria 115-A/2021 [decreto] art. 21 n.º 4 (vigor 2021-06-19). For chapters III and IV only stock declarations submitted to SNIRA by 31 January 2021 count. -/
def snirDeclarationCounts (submitted : Date) : Bool := decide (submitted ≤ (⟨2021, 1, 31⟩ : Date))

/-- Source: Portaria 115-A/2021 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Approval by the Managing Authority, on IFAP proposal, within budget, by 30 June 2021. -/
def approvalValid (ifapProposal withinBudget : Bool) (approved : Date) : Bool :=
  ifapProposal && withinBudget && decide (approved ≤ (⟨2021, 6, 30⟩ : Date))

/-- Source: Portaria 115-A/2021 [decreto] art. 22 n.º 4 (vigor 1900-01-01). The acceptance term is authenticated by submitting the application. -/
def acceptanceAuthenticated (applicationSubmitted : Bool) : Bool := applicationSubmitted

/-- Source: Portaria 115-A/2021 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Payment by IFAP by bank transfer by 31 December 2021. -/
def paymentTimely (bankTransfer : Bool) (paid : Date) : Bool :=
  bankTransfer && decide (paid ≤ (⟨2021, 12, 31⟩ : Date))

theorem approval_five_days_after_window :
    (Date.addDays ⟨2021, 6, 25⟩ 5) = ⟨2021, 6, 30⟩ := by decide

/-! ## Portaria 318/2021 arts. 2 and 4 -/

/-- Inputs for an entity under art. 2 a) to e). -/
structure UgcEntity where
  bdpSupervised : Bool
  asfSupervisedNotDistributor : Bool
  cmvmFund : Bool
  nonResidentBdpActivity : Bool
  turnover : Cents          -- volume de negócios (or total income for an SGPS)
  art121A4 : Bool            -- covered by CIRC art. 121.º-A n.º 4
  taxesPaid : Cents
  apaInForce : Bool          -- acordo prévio sobre preços de transferência
  relevantRelation : Bool    -- d): judgement
  groupMemberQualifies : Bool -- e): some RETGS group member meets a) to d)

/-- Source: Portaria 318/2021 [corpo] art. 2 a) v) (vigor 2021-12-25). Turnover above 200 M€, or above 100 M€ for an entity under CIRC art. 121.º-A n.º 4. -/
def turnoverCriterion (e : UgcEntity) : Bool :=
  decide (e.turnover > (if e.art121A4 then 10000000000 else 20000000000))

/-- Source: Portaria 318/2021 [corpo] art. 2 a) a e) (vigor 2021-12-25). Entity criteria: supervision, turnover, taxes above 20 M€, APA, relevance, group membership. -/
def entitySelected (e : UgcEntity) : Bool :=
  e.bdpSupervised || e.asfSupervisedNotDistributor || e.cmvmFund || e.nonResidentBdpActivity ||
    turnoverCriterion e || decide (e.taxesPaid > 2000000000) || e.apaInForce || e.relevantRelation ||
    e.groupMemberQualifies

/-- Source: Portaria 318/2021 [corpo] art. 2 f) a i) (vigor 2021-12-25). Individuals: income above 750 000 €, wealth above 5 M€, congruent signs of wealth, or a relevant relation (judgement inputs). -/
def individualSelected (income wealth : Cents) (signsOfWealth relevantRelation : Bool) : Bool :=
  decide (income > 75000000) || decide (wealth > 500000000) || signsOfWealth || relevantRelation

/-- First month (year, month) `k` months after (y, m). -/
def monthShift (y m k : Nat) : Nat × Nat :=
  let i := y * 12 + (m - 1) + k
  (i / 12, i % 12 + 1)

/-- Source: Portaria 318/2021 [corpo] art. 4 n.º 3 (vigor 1900-01-01). A later e)-entity is included from the first day of the 7th month of the tax period of the RETGS declaration. -/
def groupInclusionDate (periodStart : Date) : Date :=
  let p := monthShift periodStart.y periodStart.m 6
  ⟨p.1, p.2, 1⟩

/-- Source: Portaria 318/2021 [corpo] art. 4 n.º 4 (vigor 1900-01-01). A declared member that never joins the group regime leaves on the last day of the 6th month of the following tax period. -/
def phantomMemberExitDate (periodStart : Date) : Date :=
  let p := monthShift periodStart.y periodStart.m (12 + 5)
  ⟨p.1, p.2, Date.daysInMonth p.1 p.2⟩

theorem calendar_year_phantom_member (y : Nat) :
    groupInclusionDate ⟨y, 1, 1⟩ = ⟨y, 7, 1⟩ ∧ phantomMemberExitDate ⟨y, 1, 1⟩ = ⟨y + 1, 6, 30⟩ := by
  simp only [groupInclusionDate, phantomMemberExitDate, monthShift]
  have h1 : (y * 12 + (1 - 1) + 6) / 12 = y := by omega
  have h2 : (y * 12 + (1 - 1) + 6) % 12 + 1 = 7 := by omega
  have h3 : (y * 12 + (1 - 1) + (12 + 5)) / 12 = y + 1 := by omega
  have h4 : (y * 12 + (1 - 1) + (12 + 5)) % 12 + 1 = 6 := by omega
  rw [h1, h2, h3, h4]
  exact ⟨rfl, rfl⟩

/-- Source: Portaria 318/2021 [corpo] art. 4 n.º 1, n.º 3 e n.º 6 (vigor 1900-01-01). Listed entities stay followed while the list is in force, whether or not they still meet the criteria; the list lasts 4 years and renews automatically unless revised by despacho. -/
def listedEntityFollowed (onList revisedByDespacho : Bool) (_stillMeetsCriteria : Bool) : Bool :=
  onList && !revisedByDespacho

/-- Source: Portaria 318/2021 [corpo] art. 4 n.º 6 (vigor 1900-01-01). End of the `k`-th four-year period of the list (k ≥ 1). -/
def listPeriodEnd (start : Date) (k : Nat) : Date := ⟨start.y + 4 * k, start.m, start.d⟩

/-- Source: Portaria 318/2021 [corpo] art. 4 n.º 7 (vigor 1900-01-01). A notified individual stays followed until 31 December of the fourth year after the notification year (renewed automatically unless notified otherwise). -/
def individualFollowedUntil (notification : Date) : Date := ⟨notification.y + 4, 12, 31⟩

/-! ## Portaria 370/2024 (Lima estuary) -/

/-- Source: Portaria 370/2024 [corpo] art. 3 n.º 1 (vigor 2026-03-10). Reading A: open-deck local vessel (≤ 7 m) with power raised to ≤ 40 kW. Length in cm, power in tenths of kW. -/
def vesselAllowedA (openDeckInlandLicensed : Bool) (lengthCm powerDeciKw : Nat) : Bool :=
  openDeckInlandLicensed && decide (lengthCm ≤ 700) && decide (powerDeciKw ≤ 400)

/-- Source: DL 73/2020 [decreto] art. 28 n.º 4 (vigor 2020-09-23). Open-deck local vessels in inland waters: ≤ 7 m and ≤ 26 kW. -/
def openDeckLocalVessel (openDeckInlandLicensed : Bool) (lengthCm powerDeciKw : Nat) : Bool :=
  openDeckInlandLicensed && decide (lengthCm ≤ 700) && decide (powerDeciKw ≤ 260)

/-- Source: Portaria 370/2024 [corpo] art. 3 n.º 1 (vigor 2026-03-10). Reading B: an open-deck local vessel, or any fishing vessel with ≤ 40 kW. -/
def vesselAllowedB (openDeckInlandLicensed : Bool) (lengthCm powerDeciKw : Nat) : Bool :=
  openDeckLocalVessel openDeckInlandLicensed lengthCm powerDeciKw || decide (powerDeciKw ≤ 400)

/-- Source: Portaria 370/2024 [corpo] art. 3 n.º 2 (vigor 2026-03-10). Shore gatherers and fishers on foot authorised by DGRM may also fish. -/
def onFootAllowed (dgrmAuthorised : Bool) : Bool := dgrmAuthorised

theorem vessel_readings_differ :
    vesselAllowedA true 800 300 = false ∧ vesselAllowedB true 800 300 = true := by decide

/-- Gear of art. 4 with its measured characteristics (mm unless named cm). -/
inductive Gear where
  | corrico (hookOpeningMm lures : Nat)
  | cana (hooks hookOpeningMm : Nat)
  | linhaMao (hooks hookOpeningMm : Nat)
  | nassa (lengthCm heightCm widthCm meshMm teias traps : Nat)
  | tresmalhoSavel (lengthCm heightCm meshMm : Nat)
  | tresmalhoLampreia (lengthCm heightCm meshMm : Nat)
  | solheira (lengthCm heightCm meshMm : Nat)
  | mugeira (lengthCm heightCm meshMm : Nat)
  | draga (poleCm barCm teethCm spacingMm : Nat) (bag : Option (Nat × Nat))
      (frame : Option (Nat × Nat × Nat × Nat)) (onFootDistanceM : Option Nat)
  | faca
  | sacho
  | ancinho (barCm teeth teethCm spacingMm handleCm : Nat)
  | engaco
  | bicheiro
  | camaroeiro (meshMm : Nat)
  deriving DecidableEq

/-- Source: Portaria 370/2024 [corpo] art. 4 n.º 1 e n.º 2 (vigor 1900-01-01). Each gear meets the characteristics of a) to l) and of the auxiliary gear. -/
def gearCompliant : Gear → Bool
  | .corrico o l => decide (8 ≤ o) && decide (l ≤ 3)
  | .cana h o | .linhaMao h o => decide (h ≤ 3) && decide (8 ≤ o)
  | .nassa len hgt wid mesh teias traps =>
      decide (len ≤ 70) && decide (hgt ≤ 30) && decide (wid ≤ 30) && decide (30 ≤ mesh) &&
        decide (teias ≤ 4) && decide (traps ≤ 40)
  | .tresmalhoSavel len hgt mesh => decide (len ≤ 12000) && decide (hgt ≤ 340) && decide (120 ≤ mesh)
  | .tresmalhoLampreia len hgt mesh => decide (len ≤ 16000) && decide (hgt ≤ 340) && decide (70 ≤ mesh)
  | .solheira len hgt mesh => decide (len ≤ 18000) && decide (hgt ≤ 200) && decide (100 ≤ mesh)
  | .mugeira len hgt mesh => decide (len ≤ 12000) && decide (hgt ≤ 340) && decide (mesh = 60)
  | .draga pole bar teeth spacing bag frame dist =>
      decide (pole ≤ 1000) && decide (bar ≤ 100) && decide (teeth ≤ 15) && decide (15 ≤ spacing) &&
        (match bag with | none => true | some (l, m) => decide (l ≤ 150) && decide (30 ≤ m)) &&
        (match frame with
          | none => true
          | some (l, d, h, m) => decide (l ≤ 50) && decide (d ≤ 40) && decide (h ≤ 20) && decide (20 ≤ m)) &&
        (match dist with | none => true | some x => decide (x ≤ 50))
  | .faca | .sacho | .engaco | .bicheiro => true
  | .ancinho bar teeth teethCm spacing handle =>
      decide (bar ≤ 30) && decide (8 ≤ teeth) && decide (teeth ≤ 10) && decide (teethCm ≤ 10) &&
        decide (15 ≤ spacing) && decide (handle ≤ 25)
  | .camaroeiro mesh => decide (20 ≤ mesh)

/-- Is the gear a drift trammel net (art. 4 n.º 1 e)). -/
def Gear.isDriftTrammel : Gear → Bool
  | .tresmalhoSavel .. | .tresmalhoLampreia .. => true
  | _ => false

/-- Source: Portaria 370/2024 [corpo] art. 4 n.º 1 e) (vigor 1900-01-01). On board: every gear compliant and at most one drift trammel net per vessel. -/
def onBoardCompliant (gs : List Gear) : Bool :=
  gs.all gearCompliant && decide ((gs.filter Gear.isDriftTrammel).length ≤ 1)

/-- Coarse gear class for art. 5. -/
inductive GearClass where
  | net | crabTrap | dredge | rodOrHandline | other
  deriving DecidableEq

def Gear.cls : Gear → GearClass
  | .tresmalhoSavel .. | .tresmalhoLampreia .. | .solheira .. | .mugeira .. => .net
  | .nassa .. => .crabTrap
  | .draga .. => .dredge
  | .cana .. | .linhaMao .. => .rodOrHandline
  | _ => .other

def Gear.isBottomTrammel : Gear → Bool
  | .solheira .. => true
  | _ => false

def Gear.isTrammel : Gear → Bool
  | .tresmalhoSavel .. | .tresmalhoLampreia .. | .solheira .. => true
  | _ => false

/-- Source: Portaria 370/2024 [corpo] art. 5 n.º 1 d) e e) (vigor 2026-03-10). Setting distances: ≥ 50 m from gear already set (except the bottom trammel) and ≥ 25 m from land; at most half the wet bed (of the channel). -/
def settingAllowed (g : Gear) (distToSetGearM : Option Nat) (distToLandM : Nat)
    (blockedWidth bedWidth : Nat) (harmsSetGear : Bool) : Bool :=
  !harmsSetGear &&
    (g.isBottomTrammel ||
      ((match distToSetGearM with | none => true | some x => decide (50 ≤ x)) && decide (25 ≤ distToLandM))) &&
    decide (2 * blockedWidth ≤ bedWidth)

/-- Source: Portaria 370/2024 [corpo] art. 5 n.º 1 g) e k) (vigor 2026-03-10). No fishing from boats between sunset and sunrise except with nets, crab traps and the dredge; from dry land only rod and handline. -/
def activityAllowed (g : Gear) (fromBoat night fromDryLand : Bool) : Bool :=
  (!(fromBoat && night) || g.cls == .net || g.cls == .crabTrap || g.cls == .dredge) &&
    (!fromDryLand || g.cls == .rodOrHandline)

/-- Source: Portaria 370/2024 [corpo] art. 5 n.º 1 l) (vigor 2026-03-10). On a tide when the mugeira is used, no shad, twaite shad or lamprey caught or kept. -/
def mugeiraTideCatchAllowed (mugeiraUsed : Bool) (shadOrLamprey : Bool) : Bool :=
  !(mugeiraUsed && shadOrLamprey)

/-- Longest run of `true` in an hourly schedule. -/
def maxRun : List Bool → Nat
  | l => (l.foldl (fun (p : Nat × Nat) b => if b then (p.1 + 1, max p.2 (p.1 + 1)) else (0, p.2)) (0, 0)).2

/-- Every window of `w` consecutive hours (or the whole schedule if shorter). -/
def windows (w : Nat) (l : List Bool) : List (List Bool) :=
  if l.length ≤ w then [l] else (List.range (l.length - w + 1)).map fun i => (l.drop i).take w

/-- Source: Portaria 370/2024 [corpo] art. 5 n.º 1 j) (vigor 2026-03-10). Reading A: no continuous soak of a trammel net above 24 h. -/
def soakOkA (hourly : List Bool) : Bool := decide (maxRun hourly ≤ 24)

/-- Source: Portaria 370/2024 [corpo] art. 5 n.º 1 j) (vigor 2026-03-10). Reading B: in every 36-hour window, at most 24 hours set. -/
def soakOkB (hourly : List Bool) : Bool :=
  (windows 36 hourly).all fun w => decide ((w.filter id).length ≤ 24)

theorem soak_readings_differ :
    let s := List.replicate 24 true ++ [false] ++ List.replicate 24 true
    soakOkA s = true ∧ soakOkB s = false := by decide +kernel

/-- Source: Portaria 370/2024 [corpo] art. 5 n.º 2 (vigor 2026-03-10). Safety zones: not downstream of buoy 11; ≥ 100 m from sewer outlets, 50 m from docks, marinas, piers, shipyards, 200 m from dams, sluices, spillways, 150 m from weirs; ≥ 50 m from the beach line in bathing season, not in extraction areas; no drift gear in poor visibility. -/
def safetyZoneOk (downstreamOfBuoy11 : Bool) (sewerM dockM damM weirM : Option Nat)
    (bathingSeasonBeachM : Option Nat) (extractionArea driftGear poorVisibility : Bool) : Bool :=
  let far (o : Option Nat) (k : Nat) := match o with | none => true | some x => decide (k ≤ x)
  !downstreamOfBuoy11 && far sewerM 100 && far dockM 50 && far damM 200 && far weirM 150 &&
    far bathingSeasonBeachM 50 && !extractionArea && !(driftGear && poorVisibility)

/-- Source: Portaria 370/2024 [corpo] art. 5 n.º 3 (vigor 2026-03-10). Notice to the Harbour Master within 2 hours of mooring/anchoring (or of the skipper's arrival if the vessel is lost); times in minutes. -/
def incidentNoticeTimely (referenceMin noticeMin : Nat) : Bool :=
  decide (noticeMin ≤ referenceMin + 120)

/-- Source: Portaria 370/2024 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Per-vessel caps: 20 kg/day each clam, 300 kg/day cockle up to 1200 kg/week (kg). -/
def bivalveCatchOk (boaDaily machaDaily : List Nat) (cockleDaily : List Nat) : Bool :=
  boaDaily.all (· ≤ 20) && machaDaily.all (· ≤ 20) && cockleDaily.all (· ≤ 300) &&
    decide (cockleDaily.foldl (· + ·) 0 ≤ 1200)

theorem weekly_cockle_cap_binds :
    bivalveCatchOk [] [] [300, 300, 300, 300] = true ∧
    bivalveCatchOk [] [] [300, 300, 300, 300, 1] = false := by decide

/-- Colours relevant to art. 9. -/
inductive Colour where
  | green | red | white | yellow | other
  deriving DecidableEq

/-- End buoy of art. 9 n.º 3. -/
structure EndBuoy where
  mastCm : Nat
  buoyColour : Colour
  flags : Nat
  flagGapCm : Nat
  flagColour : Colour
  yellowLights : Nat
  flashPeriodS : Nat
  band : Option (Nat × Colour) -- width in cm, colour

/-- Source: Portaria 370/2024 [corpo] art. 9 n.º 3 (vigor 1900-01-01). End buoy: mast ≥ 1 m, coloured but not green/red, 1-2 flags ≥ 20 cm apart if two, flags non-white, 1-2 yellow lights flashing every 5 s, optional band ≥ 6 cm not red/green. -/
def endBuoyOk (b : EndBuoy) : Bool :=
  decide (100 ≤ b.mastCm) && b.buoyColour != .green && b.buoyColour != .red &&
    decide (1 ≤ b.flags) && decide (b.flags ≤ 2) && (b.flags != 2 || decide (20 ≤ b.flagGapCm)) &&
    b.flagColour != .white && decide (1 ≤ b.yellowLights) && decide (b.yellowLights ≤ 2) &&
    b.flashPeriodS == 5 &&
    (match b.band with | none => true | some (w, c) => decide (6 ≤ w) && c != .red && c != .green)

/-- Source: Portaria 370/2024 [corpo] art. 9 n.º 1, n.º 2, n.º 3 c) e n.º 4 (vigor 1900-01-01). A set gear is marked with the vessel identification; anchored gear has buoys with it; both ends' flags match; drift gear's part tied to the boat needs no marking. -/
def gearMarkingOk (marked : Bool) (anchored buoysWithId : Bool) (ends : EndBuoy × EndBuoy)
    (driftPartTiedToBoat : Bool) : Bool :=
  driftPartTiedToBoat ||
    (marked && (!anchored || buoysWithId) && endBuoyOk ends.1 && endBuoyOk ends.2 &&
      ends.1.flagColour == ends.2.flagColour)

/-- Publication of Portaria 370/2024 (DR n.º 253/2024, 2024-12-31). -/
def publication370 : Date := ⟨2024, 12, 31⟩

/-- Source: Portaria 370/2024 [corpo] art. 14 (vigor 1900-01-01). The regulation enters into force 30 days after publication. -/
def regulationInForce : Date := publication370.addDays 30

theorem regulation_in_force_date : regulationInForce = ⟨2025, 1, 30⟩ := by decide +kernel

/-! ## Portaria 362/2024 -/

/-- Source: Portaria 362/2024 [decreto] art. 4 n.º 1 a n.º 4 (vigor 1900-01-01). Active farmer: IFAP and AT registration (agricultural CAE for a legal person), iSIP parcels or SNIRA mark, and minimum non-productive activity evidence when there is no productive activity; or, alternatively, a previous-year direct-payment claim of at most 2000 €. -/
def activeFarmer (ifapRegistered nifRegistered legalPerson agriCae parcelsOrMark productive : Bool)
    (evidenceWoody evidencePlanting evidenceMaintenance : Bool)
    (prevYearClaim : Bool) (prevYearDirectPayments : Cents) : Bool :=
  (ifapRegistered && nifRegistered && (!legalPerson || agriCae) && parcelsOrMark &&
    (productive || evidenceWoody || evidencePlanting || evidenceMaintenance)) ||
  (prevYearClaim && decide (prevYearDirectPayments ≤ 200000))

/-- Source: Portaria 362/2024 [decreto] art. 4 n.º 3 (vigor 1900-01-01). In a baldio, minimum activity under n.º 2 a) is local grazing by ruminants/equines with the commoner tied to the baldio's mark. -/
def baldioEvidence (localGrazing commonerLinkedToMark : Bool) : Bool := localGrazing && commonerLinkedToMark

/-- Source: Portaria 362/2024 [decreto] art. 8 (vigor 1900-01-01). Commitments are annual: from 1 January to 31 December of the application year. -/
def commitmentPeriod (applicationYear : Nat) : Date × Date := (⟨applicationYear, 1, 1⟩, ⟨applicationYear, 12, 31⟩)

/-- Successive brackets: upper bounds in ares (`none` = open) and rates in cents/ha; result in 1/100 cent. -/
def bracketPay : List (Option Nat × Nat) → Nat → Nat → Nat
  | [], _, _ => 0
  | (ub, r) :: rest, lo, a =>
    match ub with
    | none => r * (a - lo)
    | some u => r * (min a u - lo) + (if a ≤ u then 0 else bracketPay rest u a)

/-- Zone type for Anexo III. -/
inductive Zone3 where
  | mountain | significant | specific
  deriving DecidableEq

/-- Source: Portaria 362/2024 [anexo3] art. Anexo III (vigor 1900-01-01). €/ha by bracket: up to 3, 10, 30, 150 ha; mountain 296/216/68/22, other zones 130/95/27/18. -/
def anexo3 : Zone3 → List (Option Nat × Nat)
  | .mountain => [(some 300, 29600), (some 1000, 21600), (some 3000, 6800), (some 15000, 2200), (none, 0)]
  | _ => [(some 300, 13000), (some 1000, 9500), (some 3000, 2700), (some 15000, 1800), (none, 0)]

/-- Source: Portaria 362/2024 [decreto] art. 15 n.º 1 e n.º 2 (vigor 2025-10-25). Annual payment: successive application of the Anexo III brackets to the eligible area (ares), in 1/100 cent. -/
def ncPayment (z : Zone3) (ares : Nat) : Nat := bracketPay (anexo3 z) 0 ares

theorem anexo3_max (a : Nat) (h : 15000 ≤ a) :
    ncPayment .mountain a = 640000 * 100 ∧ ncPayment .significant a = 375500 * 100 := by
  simp only [ncPayment, anexo3, bracketPay]
  have h1 : ¬ a ≤ 300 := by omega
  have h2 : ¬ a ≤ 1000 := by omega
  have h3 : ¬ a ≤ 3000 := by omega
  have h4 : ¬ a ≤ 15000 ∨ a = 15000 := by omega
  rcases h4 with h4 | h4
  · simp [h1, h2, h3, h4, Nat.min_def]
  · subst h4; decide

/-- Source: Portaria 362/2024 [decreto] art. 15 n.º 3 a n.º 5 (vigor 2025-10-25). Forage area counts if own grazing stock ≥ 0,200 CN/ha of forage area (0,100 under recognised epizootic or extreme/severe drought); stock in milli-CN, area in ares. -/
def forageCounts15 (crisis : Bool) (ownMilliCn forageAres : Nat) : Bool :=
  decide ((if crisis then 100 else 200) * forageAres ≤ 100 * ownMilliCn)

/-- Source: Portaria 362/2024 [decreto] art. 15 n.º 6 (vigor 2025-10-25). Fallow counted up to 3× the sown temporary-crop area. -/
def fallowCounted15 (fallow sown : Nat) : Nat := min fallow (3 * sown)

/-- Source: Portaria 362/2024 [decreto] art. 19 n.º 1 b) (vigor 2025-10-25). Maximum stocking (own and others', milli-CN): ≤ 2 ha: 3 CN/ha of agricultural area; mountain > 2 ha: 2 CN/ha agricultural area; elsewhere > 2 ha: 2 CN/ha forage area. -/
def stockingLimitScaled (mountain : Bool) (agriAres forageAres : Nat) : Nat :=
  if agriAres ≤ 200 then 3000 * agriAres
  else if mountain then 2000 * agriAres else 2000 * forageAres

/-- Source: Portaria 362/2024 [decreto] art. 19 n.º 1 (vigor 2025-10-25). Commitments: keep eligibility and stay within the stocking limit (stock in milli-CN; the limit is in milli-CN × ares / 100). -/
def natura2000CommitmentsMet (eligible mountain : Bool) (agriAres forageAres totalMilliCn : Nat) : Bool :=
  eligible && decide (100 * totalMilliCn ≤ stockingLimitScaled mountain agriAres forageAres)

theorem stocking_cliff_at_2ha :
    natura2000CommitmentsMet true true 200 0 6000 = true ∧
    natura2000CommitmentsMet true true 201 201 4021 = false := by decide

/-- Rede Natura restriction type (Anexo V). -/
inductive Restriction where
  | type1 | type2 | type3
  deriving DecidableEq

/-- Source: Portaria 362/2024 [anexo5] art. Anexo V (vigor 1900-01-01). €/ha by bracket: up to 100 ha, 100-300 ha, above 300 ha; type 1: 20/16/12, type 2: 40/32/24, type 3: 44/36/27. -/
def anexo5 : Restriction → List (Option Nat × Nat)
  | .type1 => [(some 10000, 2000), (some 30000, 1600), (none, 1200)]
  | .type2 => [(some 10000, 4000), (some 30000, 3200), (none, 2400)]
  | .type3 => [(some 10000, 4400), (some 30000, 3600), (none, 2700)]

/-- Source: Portaria 362/2024 [decreto] art. 20 n.º 1 e n.º 2 (vigor 1900-01-01). Annual Natura payment: successive Anexo V brackets on the eligible area (ares), in 1/100 cent. -/
def naturaPayment (r : Restriction) (ares : Nat) : Nat := bracketPay (anexo5 r) 0 ares

/-- Source: Portaria 362/2024 [decreto] art. 20 n.º 3 e n.º 4 (vigor 1900-01-01). Forage area (art. 19 n.º 2 definition) counts if own grazing stock ≥ 0,200 CN/ha (0,100 in crisis). -/
def forageCounts20 (crisis : Bool) (ownMilliCn forageAres : Nat) : Bool :=
  decide ((if crisis then 100 else 200) * forageAres ≤ 100 * ownMilliCn)

/-- Source: Portaria 362/2024 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Fallow eligible up to 2× the sown temporary-crop area. -/
def fallowCounted20 (fallow sown : Nat) : Nat := min fallow (2 * sown)

/-- Source: Portaria 362/2024 [decreto] art. 24 (vigor 1900-01-01). Extra force-majeure cases: incapacity over 6 months, unforeseeable expropriation of all or an important part, land consolidation; then the full payment of that year is kept if the payment claim was filed. -/
def forceMajeure (incapacityMonths : Nat) (expropriation importantPart foreseeableAtClaim consolidation : Bool) : Bool :=
  decide (6 < incapacityMonths) || (expropriation && importantPart && !foreseeableAtClaim) || consolidation

def keepsFullPayment (fm otherFm claimFiled : Bool) : Bool := (fm || otherFm) && claimFiled

/-- Source: Portaria 362/2024 [decreto] art. 26 n.º 2 e n.º 8 (vigor 2026-01-01). Area basis (in m², areas in ares) after on-the-spot checks, reading A (tolerance c) first): determined ≥ declared → declared; c) difference ≤ 0,1 ha and ≤ 20 % of declared → declared; b) difference > 50 % of determined → 0; a) difference > 3 % or > 2 ha → determined − 1,5 × difference; else determined. -/
def areaBasisA (declared determined : Nat) : Int :=
  let diff := declared - determined
  if declared ≤ determined then 100 * (declared : Int)
  else if diff ≤ 10 ∧ 100 * diff ≤ 20 * declared then 100 * (declared : Int)
  else if 100 * diff > 50 * determined then 0
  else if 100 * diff > 3 * determined ∨ diff > 200 then 100 * (determined : Int) - 150 * (diff : Int)
  else 100 * (determined : Int)

/-- Source: Portaria 362/2024 [decreto] art. 26 n.º 2 (vigor 2026-01-01). Reading B: the penalty of a) takes precedence over the tolerance of c). -/
def areaBasisB (declared determined : Nat) : Int :=
  let diff := declared - determined
  if declared ≤ determined then 100 * (declared : Int)
  else if 100 * diff > 50 * determined then 0
  else if 100 * diff > 3 * determined ∨ diff > 200 then 100 * (determined : Int) - 150 * (diff : Int)
  else if diff ≤ 10 ∧ 100 * diff ≤ 20 * declared then 100 * (declared : Int)
  else 100 * (determined : Int)

theorem tolerance_and_penalty_overlap :
    areaBasisA 108 100 = 10800 ∧ areaBasisB 108 100 = 8800 := by decide

theorem penalty_cliff_at_half :
    areaBasisA 15000 10000 = 250000 ∧ areaBasisA 15001 10000 = 0 := by decide

theorem areaBasisA_nonneg (c d : Nat) : 0 ≤ areaBasisA c d := by
  unfold areaBasisA
  simp only
  repeat' split
  all_goals omega

/-- Source: Portaria 362/2024 [decreto] art. 26 n.º 3 e n.º 4 (vigor 2026-01-01). Full repayment and end of the commitment on breach of any eligibility criterion, or (C.1.2.1) when farming stops during the commitment. -/
def fullRepayment (eligibilityBreach : Bool) (c121 farmingStopped : Bool) : Bool :=
  eligibilityBreach || (c121 && farmingStopped)

/-- Source: Portaria 362/2024 [decreto] art. 26 n.º 5 e n.º 6 (vigor 2026-01-01). Natura payment: stocking above the art. 19 limit reduces the aid by (verified − limit) / limit (rounded down, floored at 0). -/
def stockingReducedAid (aid : Nat) (limit verified : Nat) : Nat :=
  if verified ≤ limit then aid else aid * (2 * limit - verified) / limit

theorem stocking_reduction_wipes_at_double (aid limit verified : Nat) (hl : 0 < limit)
    (h : 2 * limit ≤ verified) :
    stockingReducedAid aid limit verified = 0 := by
  unfold stockingReducedAid
  split
  · omega
  · have : 2 * limit - verified = 0 := by omega
    simp [this]

/-! ## Portaria 274/2025 (proof of life) -/

/-- Source: Portaria 274/2025 [corpo] art. 3 (vigor 1900-01-01). The proof of life is made each year between 1 May and 15 September. -/
def proofWindow (y : Nat) : Date × Date := (⟨y, 5, 1⟩, ⟨y, 9, 15⟩)

/-- Source: Portaria 274/2025 [corpo] art. 10 n.º 1 (vigor 1900-01-01). A digital proof counts only if all three steps of art. 7 n.º 1 succeed. -/
def digitalProofDone (authenticated documentShown faceRecognised : Bool) : Bool :=
  authenticated && documentShown && faceRecognised

/-- Source: Portaria 274/2025 [corpo] art. 10 n.º 3 (vigor 1900-01-01). If not concluded within the art. 3 window, it may be concluded until 15 October. -/
def extendedDeadline (y : Nat) : Date := ⟨y, 10, 15⟩

/-- Source: Portaria 274/2025 [corpo] art. 13 n.º 3 e n.º 4 (vigor 2026-05-20). After a failed presential/documental proof the pensioner is told to retry; if the attempt was made by 15 September the notice states the 15 October deadline. -/
def noticeStatesOct15 (accepted : Bool) (attempt : Date) : Bool :=
  !accepted && decide (attempt ≤ (proofWindow attempt.y).2)

/-- Source: Portaria 274/2025 [corpo] art. 15 (vigor 1900-01-01). Pension suspended if the proof was not made by 15 September or a new proof was required, and it was not concluded by 15 October (`success`: first successful conclusion in year `y`, on or after 1 May). -/
def pensionSuspended (y : Nat) (success : Option Date) (renotified : Bool) : Bool :=
  let bySep15 := match success with | some t => decide (t ≤ (proofWindow y).2) | none => false
  let byOct15 := match success with | some t => decide (t ≤ extendedDeadline y) | none => false
  (!bySep15 || renotified) && !byOct15

theorem suspended_iff_not_by_oct15 (y : Nat) (success : Option Date) (r : Bool) :
    pensionSuspended y success r = true ↔
      match success with | some t => extendedDeadline y < t | none => True := by
  cases success with
  | none => simp [pensionSuspended]
  | some t =>
    simp only [pensionSuspended, proofWindow, extendedDeadline]
    simp only [LE.le, LT.lt, Date.key] at *
    cases r <;> simp <;> omega

end Law.Acts.Varios.P1976
