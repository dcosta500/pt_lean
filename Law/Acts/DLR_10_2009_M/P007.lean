import Law.Common

/-!
# DLR 10/2009/M (Madeira road haulage of goods): scope, licensing, access requirements, coimas

## Articles formalized
1 (scope: 2500 kg, exclusions from chapters II and III, contract regime), 4 (alvará: who needs it, term at most five
years, renewal), 5 (access and exercise requirements), 6 (idoneidade impediments; loss during an interdiction period),
8 (capacidade profissional above / up to 3500 kg; five-year validity), 9 (capital and reserves per vehicle; how it is
proved), 11 (permanent requirements; 30-day duty to report), 12 (six months to cure a lost requirement, plus three on death
or incapacity of the transport manager), 13 (30-day advance renewal request; caducity of the alvará and of vehicle
licences), 14 (vehicle licences: 20-year age limit, fleet average age, term and caducity), 21 to 29 (coima frames, the
three-month line for expired alvarás, liable persons, the eight-day grace of art. 29 n.º 2).

## Modelling choices and readings
* Money in cents (`Law.Cents`); a coima frame is `⟨lo, hi⟩`. Weights in kg (`Nat`).
* Month periods (art. 12, art. 13 n.º 2 b), art. 21 n.os 1 and 2) are computed with `addMonths`, which clamps the day to the
  end of the target month. The decree gives no counting rule; this is a modelling choice.
* "Peso bruto igual ou superior a 2500 kg" (art. 1, 4, 21) is `2500 ≤ w`; "superior a 2500 kg" (art. 5) is `2500 < w`.
* Facts the decree leaves to judgment or to other acts (validity of a certificate under national law, "boas práticas",
  "infracções graves", whether the knowledge for light vehicles is recognised by portaria, whether a renewal is granted)
  are `Bool` inputs.
* Art. 9: in a fleet with at least one heavy vehicle every additional vehicle counts 5000 € (n.º 2 does not distinguish
  the type of the additional vehicles); light-only fleets fall under n.º 3. A bank guarantee is read as proving the amount
  it covers.
* Art. 14 n.º 3: ages are completed months since first registration (20 years = 240 months); "possua 3 ou mais veículos"
  is counted before the new licence. The average is compared exactly (`sum ≤ 240 · count`).
* Art. 29 n.º 2: the coima "prevista para a sua inexistência" is mapped for documents b) to e) to art. 21 n.os 3 to 5 and
  art. 26 n.º 1; for a) (vehicle licence) the frame is an input, because art. 24 n.º 1 and art. 25 n.º 1 both fit.
* Comparison with the national regime, DL 257/2007 [decreto] art. 9 n.º 3 (read this session, vigor 1900-01-01 in the DB):
  9000 € for the first vehicle and 5000 € or 1500 € per additional heavy or light vehicle. The regional rule is lower
  for light-only fleets (`regional_lightOnly_below_national`), equal for heavy-only fleets, and higher for mixed fleets,
  because each additional light vehicle costs 5000 € once a heavy one is in the fleet (`regional_mixed_above_national`).
  For the national rule we let the first vehicle be a heavy one (the cheaper reading).

## Notes (not findings)
* Art. 5 n.º 1 says "superior a 2500 kg" while art. 1, art. 4 n.º 1 and art. 21 n.º 1 say "igual ou superior a 2500 kg".
  Read literally, a carrier using only vehicles of exactly 2500 kg needs an alvará but art. 5 n.º 1 does not list the access
  requirements for it (`art5_edge_2500`). Art. 8 n.º 6 ("até 3500 kg") still fixes the capacidade profissional for such
  vehicles and arts. 6 and 9 apply on their own terms, so we treat this as a drafting slip, not a finding.
* Art. 14 n.º 3 only bites from the third vehicle on: a firm with two very old vehicles may license a third vehicle of 20
  years, reaching a fleet average far above 20 years, and only then is it blocked (`art14_threshold_three`).
* Art. 21 n.os 1 and 2: for a legal person the coima jumps from at most 2500 € (alvará expired less than three months ago)
  to at least 4000 € (three months or more) (`art21_cliff_colectiva`). A graded scheme, not an error.
* Art. 29 n.º 2: the reduced frame (max 150 €) is below the minimum of every mapped inexistence frame
  (`art29_grace_always_cheaper`).
* Art. 24 n.º 2 (company, 100–300 €) and art. 25 n.º 2 (holder of the vehicle, 50–150 €) both cover a licensed vehicle without
  the distinctives; they target different persons (art. 25 n.º 3).

## Findings
None.

## Left out
Art. 1 n.º 3 beyond naming the applicable regime; art. 6 n.º 1 (general clause); art. 8 n.os 2 to 4 (competence, recognition);
art. 9 n.os 1 and 6; art. 11 n.º 1 (duty to prove on request); art. 28 n.º 3 (discretionary immobilisation, only its condition
is encoded).
-/

namespace Law.Acts.DLR_10_2009_M.P007

open Law

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def eur (n : Int) : Cents := n * 100

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Add `k` calendar months, clamping the day to the end of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 1: scope -/

inductive Exclusion
  | agriculturalTrailer      -- a)
  | postal                   -- b)
  | permanentEquipment       -- c)
  | nationalOrInternational  -- d) (also cabotage)
  deriving DecidableEq, Repr

/-- Source: DLR 10/2009/M [corpo] art. 1 n.º 1 (vigor 1900-01-01). The decree applies to road haulage of goods in Madeira by vehicles of gross weight ≥ 2500 kg. -/
def art1_inScope (inMadeira : Bool) (grossKg : Nat) : Bool := inMadeira && decide (2500 ≤ grossKg)

/-- Source: DLR 10/2009/M [corpo] art. 1 n.º 2 (vigor 1900-01-01). Chapters II and III (access to activity and market) apply unless one of the exclusions a) to d) holds. -/
def art1_accessRulesApply (inMadeira : Bool) (grossKg : Nat) (excl : Option Exclusion) : Bool :=
  art1_inScope inMadeira grossKg && excl.isNone

inductive ContractRegime | nationalRoadGoodsContract | notFixedHere
  deriving DecidableEq, Repr

/-- Source: DLR 10/2009/M [corpo] art. 1 n.º 3 (vigor 1900-01-01). Contracts for services performed exclusively in Madeira follow the national road goods transport contract regime. -/
def art1_contractRegime (exclusivelyInMadeira : Bool) : ContractRegime :=
  if exclusivelyInMadeira then .nationalRoadGoodsContract else .notFixedHere

/-! ## Art. 4: alvará -/

/-- Source: DLR 10/2009/M [corpo] art. 4 n.º 1 (vigor 2012-12-28). Hire-or-reward haulage exclusively regional with vehicles ≥ 2500 kg needs a company licensed by the DRTT. -/
def art4_alvaraRequired (forHire regionalOnly : Bool) (grossKg : Nat) : Bool :=
  forHire && regionalOnly && decide (2500 ≤ grossKg)

/-- Source: DLR 10/2009/M [corpo] art. 4 n.º 2 (vigor 2012-12-28). The alvará is issued for at most five years (60 months). -/
def art4_termValid (termMonths : Nat) : Bool := decide (termMonths ≤ 60)

/-- Source: DLR 10/2009/M [corpo] art. 4 n.º 2 (vigor 2012-12-28). Renewal is for an equal period, on proof that the requirements are kept; `none` = no renewal. -/
def art4_renewalTerm (termMonths : Nat) (requirementsKept : Bool) : Option Nat :=
  if requirementsKept && art4_termValid termMonths then some termMonths else none

/-! ## Art. 5: requirements -/

/-- Source: DLR 10/2009/M [corpo] art. 5 n.º 1 (vigor 2012-12-28). The requirements are listed for vehicles "superior a 2500 kg". -/
def art5_requirementsApply (grossKg : Nat) : Bool := decide (2500 < grossKg)

/-- Source: DLR 10/2009/M [corpo] art. 5 n.º 1 (vigor 2012-12-28). Access: idoneidade, capacidade profissional and capacidade financeira. -/
def art5_accessOk (grossKg : Nat) (idoneo capProf capFin : Bool) : Bool :=
  !art5_requirementsApply grossKg || (idoneo && capProf && capFin)

/-- Source: DLR 10/2009/M [corpo] art. 5 n.º 2 (vigor 2012-12-28). Exercise also requires a stable establishment in Portugal and a regular tax and social security position. -/
def art5_exerciseOk (grossKg : Nat) (idoneo capProf capFin establishment taxSsRegular : Bool) : Bool :=
  art5_accessOk grossKg idoneo capProf capFin && establishment && taxSsRegular

/-- Note: at exactly 2500 kg an alvará is needed but art. 5 n.º 1 lists no requirement. -/
theorem art5_edge_2500 :
    art4_alvaraRequired true true 2500 = true ∧ art5_accessOk 2500 false false false = true := by decide

/-! ## Art. 6: idoneidade -/

structure Art6Record where
  commerceBan : Bool                 -- a)
  listedCrime : Bool                 -- b) património, estupefacientes, branqueamento, fraude fiscal/aduaneira
  effectivePrison : Bool
  prisonMonths : Nat
  finalJudgment : Bool               -- trânsito em julgado (b) to e))
  securityMeasureInterdiction : Bool -- c)
  seriousDrivingRestOrSafety : Bool  -- d) "infracções graves"
  labourSafetyEnvLiability : Bool    -- e)
  professionInterdictionDecreed : Bool -- d), e)
  deriving Repr

/-- Source: DLR 10/2009/M [corpo] art. 6 n.º 2 (vigor 2012-12-28). Impediments a) to e); b) needs effective prison ≥ 2 years. -/
def art6_impediment (r : Art6Record) : Bool :=
  r.commerceBan
  || (r.finalJudgment && r.effectivePrison && r.listedCrime && decide (24 ≤ r.prisonMonths))
  || (r.finalJudgment && r.securityMeasureInterdiction)
  || (r.finalJudgment && r.seriousDrivingRestOrSafety && r.professionInterdictionDecreed)
  || (r.finalJudgment && r.labourSafetyEnvLiability && r.professionInterdictionDecreed)

/-- Source: DLR 10/2009/M [corpo] art. 6 n.º 3 (vigor 2012-12-28). A manager in office at the date of an infraction punished with interdiction of the activity is not idóneo during the interdiction period `[start, start + days)`. -/
def art6_interdictionBars (inOfficeAtInfraction : Bool) (start : Date) (days : Nat) (today : Date) : Bool :=
  inOfficeAtInfraction && decide (start.toDays ≤ today.toDays) && decide (today.toDays < start.toDays + days)

/-- Source: DLR 10/2009/M [corpo] art. 6 n.º 2 (vigor 2012-12-28). Idóneo: no impediment and not within an art. 6 n.º 3 bar. -/
def art6_idoneo (r : Art6Record) (barred : Bool) : Bool := !art6_impediment r && !barred

/-- A 23-month effective sentence for a listed crime is not an impediment under b). -/
theorem art6_b_threshold (r : Art6Record) (h : r.prisonMonths < 24) (ha : r.commerceBan = false)
    (hc : r.securityMeasureInterdiction = false) (hd : r.professionInterdictionDecreed = false) :
    art6_impediment r = false := by
  have : decide (24 ≤ r.prisonMonths) = false := by simp; omega
  simp [art6_impediment, ha, hc, hd, this]

/-! ## Art. 8: capacidade profissional -/

/-- Source: DLR 10/2009/M [corpo] art. 8 n.º 1 (vigor 2012-12-28). Above 3500 kg: valid certificate of professional capacity (national, international or recognised under n.º 4). Source: DLR 10/2009/M [corpo] art. 8 n.º 6 (vigor 2012-12-28). Up to 3500 kg, exclusively regional: knowledge recognised by portaria. -/
def art8_capProf (grossKg : Nat) (regionalOnly validCertificate recognisedKnowledge : Bool) : Bool :=
  if 3500 < grossKg then validCertificate else regionalOnly && recognisedKnowledge

/-- Source: DLR 10/2009/M [corpo] art. 8 n.º 5 (vigor 2012-12-28). Validity beyond five years depends on good professional practice. -/
def art8_certStillValid (monthsSinceIssue : Nat) (goodPractice : Bool) : Bool :=
  decide (monthsSinceIssue ≤ 60) || goodPractice

/-! ## Art. 9: capacidade financeira -/

/-- Source: DLR 10/2009/M [corpo] art. 9 n.º 2 (vigor 2012-12-28). With heavy vehicles: 9000 € for the first and 5000 € per additional vehicle. Source: DLR 10/2009/M [corpo] art. 9 n.º 3 (vigor 2012-12-28). Light vehicles only: 5000 € and 1000 €. -/
def art9_minCapital (heavies lights : Nat) : Cents :=
  let n := heavies + lights
  if n = 0 then 0
  else if 0 < heavies then eur 9000 + eur 5000 * ((n : Int) - 1)
  else eur 5000 + eur 1000 * ((n : Int) - 1)

/-- Source: DLR 10/2009/M [corpo] art. 9 n.º 4 (vigor 2012-12-28). Proof by last IRC balance or bank guarantee. Source: DLR 10/2009/M [corpo] art. 9 n.º 5 (vigor 2012-12-28). Before the first balance: share capital in the commercial register certificate, or bank guarantee. -/
def art9_proofOk (firstBalanceFiled : Bool) (balanceCapitalReserves shareCapital guarantee required : Cents) : Bool :=
  (if firstBalanceFiled then decide (required ≤ balanceCapitalReserves) else decide (required ≤ shareCapital))
  || decide (required ≤ guarantee)

/-- Source: DL 257/2007 [decreto] art. 9 n.º 3 (vigor 1900-01-01). National rule: 9000 € for the first vehicle, 5000 € or 1500 € per additional heavy or light vehicle (first vehicle taken as heavy when there is one). -/
def national_minCapital (heavies lights : Nat) : Cents :=
  if heavies + lights = 0 then 0
  else if 0 < heavies then eur 9000 + eur 5000 * ((heavies : Int) - 1) + eur 1500 * (lights : Int)
  else eur 9000 + eur 1500 * ((lights : Int) - 1)

theorem art9_monotone_heavy (h l : Nat) : art9_minCapital h l ≤ art9_minCapital (h + 1) l := by
  unfold art9_minCapital eur
  by_cases h0 : h = 0
  · subst h0; by_cases hl : l = 0
    · subst hl; simp
    · simp [hl]; unfold Cents at *; omega
  · have : 0 < h := Nat.pos_of_ne_zero h0
    simp [h0, this]; unfold Cents at *; omega

theorem regional_lightOnly_below_national (l : Nat) (hl : 0 < l) :
    art9_minCapital 0 l < national_minCapital 0 l := by
  unfold art9_minCapital national_minCapital eur
  have : l ≠ 0 := by omega
  simp [this]; unfold Cents at *; omega

theorem regional_heavyOnly_equal_national (h : Nat) : art9_minCapital h 0 = national_minCapital h 0 := by
  unfold art9_minCapital national_minCapital
  by_cases h0 : h = 0
  · simp [h0]
  · have : 0 < h := Nat.pos_of_ne_zero h0
    simp [h0, this]

theorem regional_mixed_above_national (h l : Nat) (hh : 0 < h) (hl : 0 < l) :
    national_minCapital h l < art9_minCapital h l := by
  unfold art9_minCapital national_minCapital eur
  simp [hh]; unfold Cents at *; omega

/-! ## Art. 11, 23: duty to report changes -/

/-- Source: DLR 10/2009/M [corpo] art. 11 n.º 2 (vigor 1900-01-01). Changes to the pacto social (management, seat) must be reported to the DRTT within 30 days of their occurrence. -/
def art11_reportedInTime (occurred : Date) (reported : Option Date) : Bool :=
  match reported with
  | some r => decide (r.toDays ≤ occurred.toDays + 30)
  | none => false

/-- Source: DLR 10/2009/M [corpo] art. 23 (vigor 1900-01-01). Failure to report within 30 days: coima 50 € to 150 €. -/
def art23_coima (occurred : Date) (reported : Option Date) : Option Frame :=
  if art11_reportedInTime occurred reported then none else some ⟨eur 50, eur 150⟩

/-! ## Art. 12, 13: loss of requirements, renewal, caducity -/

/-- Source: DLR 10/2009/M [corpo] art. 12 n.º 1 (vigor 2012-12-28). Six months to cure a lost requirement. Source: DLR 10/2009/M [corpo] art. 12 n.º 2 (vigor 2012-12-28). Renewable by three months when caused by death or physical incapacity of the transport manager. -/
def art12_cureMonths (deathOrIncapacityOfManager renewalGranted : Bool) : Nat :=
  if deathOrIncapacityOfManager && renewalGranted then 9 else 6

def art12_cureDeadline (occurred : Date) (deathOrIncapacityOfManager renewalGranted : Bool) : Date :=
  addMonths occurred (art12_cureMonths deathOrIncapacityOfManager renewalGranted)

/-- Source: DLR 10/2009/M [corpo] art. 13 n.º 1 (vigor 2012-12-28). Renewal must be requested at least 30 days before the alvará expires. -/
def art13_renewalRequestTimely (request expiry : Date) : Bool :=
  decide (request.toDays + 30 ≤ expiry.toDays)

/-- Source: DLR 10/2009/M [corpo] art. 13 n.º 2 (vigor 2012-12-28). The alvará lapses a) when the art. 12 period ends without cure, or b) when no vehicle was licensed within one year of issue. -/
def art13_alvaraLapsed (today : Date) (lostReq : Option (Date × Bool × Bool)) (cured : Bool)
    (issued : Date) (vehicleLicensedWithinYear : Bool) : Bool :=
  let a := match lostReq with
    | some (occ, death, renewal) => !cured && decide ((art12_cureDeadline occ death renewal).toDays < today.toDays)
    | none => false
  let b := !vehicleLicensedWithinYear && decide ((addMonths issued 12).toDays < today.toDays)
  a || b

/-! ## Art. 14: vehicle licences -/

/-- Source: DLR 10/2009/M [corpo] art. 14 n.º 2 (vigor 2012-12-28). At initial allocation a vehicle may not be more than 20 years from its first registration. -/
def art14_ageOk (firstRegistration licensing : Date) : Bool :=
  decide (licensing.key ≤ (⟨firstRegistration.y + 20, firstRegistration.m, firstRegistration.d⟩ : Date).key)

/-- Source: DLR 10/2009/M [corpo] art. 14 n.º 3 (vigor 2012-12-28). With 3 or more vehicles, a new one is licensed only if the fleet average age (months) does not come to exceed 20 years. -/
def art14_fleetOk (fleetAgesMonths : List Nat) (newAgeMonths : Nat) : Bool :=
  if 3 ≤ fleetAgesMonths.length then
    decide ((newAgeMonths :: fleetAgesMonths).sum ≤ 240 * (fleetAgesMonths.length + 1))
  else true

/-- Source: DLR 10/2009/M [corpo] art. 14 n.º 4 (vigor 2012-12-28). Vehicle licences run with the alvará and lapse with it (also art. 13 n.º 3). Source: DLR 10/2009/M [corpo] art. 14 n.º 5 (vigor 2012-12-28). They lapse on transfer of ownership or possession. Source: DLR 10/2009/M [corpo] art. 13 n.º 3 (vigor 2012-12-28). -/
def art14_vehicleLicenceValid (alvaraValid transferred : Bool) (today alvaraExpiry : Date) : Bool :=
  alvaraValid && !transferred && decide (today.key ≤ alvaraExpiry.key)

theorem art14_threshold_three :
    art14_fleetOk [400, 400] 240 = true ∧ art14_fleetOk [400, 400, 240] 240 = false := by decide

/-! ## Art. 21 to 29: coimas -/

/-- Status of the carrier with respect to the alvará at the date of the transport. -/
inductive AlvaraStatus
  | never
  | expired (on : Date)
  deriving DecidableEq, Repr

/-- Source: DLR 10/2009/M [corpo] art. 21 n.º 1 (vigor 1900-01-01). No alvará, or alvará lapsed three or more months ago: 1000–3000 € (singular) or 4000–12000 € (colectiva). Source: DLR 10/2009/M [corpo] art. 21 n.º 2 (vigor 1900-01-01). Lapsed less than three months ago: 500–2500 €. Applies to vehicles ≥ 2500 kg. -/
def art21_unlicensed (grossKg : Nat) (p : Person) (s : AlvaraStatus) (transport : Date) : Option Frame :=
  if grossKg < 2500 then none else
  let heavy : Frame := match p with
    | .singular => ⟨eur 1000, eur 3000⟩
    | .colectiva => ⟨eur 4000, eur 12000⟩
  match s with
  | .never => some heavy
  | .expired on =>
    if (addMonths on 3).key ≤ transport.key then some heavy else some ⟨eur 500, eur 2500⟩

/-- Source: DLR 10/2009/M [corpo] art. 21 n.º 3 (vigor 1900-01-01). International or cabotage transport through Madeira without the certified copy of the Community licence. -/
def art21_n3 : Person → Frame
  | .singular => ⟨eur 1250, eur 3740⟩
  | .colectiva => ⟨eur 5000, eur 15000⟩

/-- Source: DLR 10/2009/M [corpo] art. 21 n.º 4 (vigor 1900-01-01). Third-country driver without the driver attestation. -/
def art21_n4 : Frame := ⟨eur 750, eur 2250⟩

/-- Source: DLR 10/2009/M [corpo] art. 21 n.º 5 (vigor 1900-01-01). Non-EU non-resident carrier without authorisation. -/
def art21_n5 : Frame := ⟨eur 1000, eur 3000⟩

theorem art21_cliff_colectiva :
    art21_unlicensed 3500 .colectiva (.expired ⟨2024, 1, 31⟩) ⟨2024, 4, 29⟩ = some ⟨eur 500, eur 2500⟩ ∧
    art21_unlicensed 3500 .colectiva (.expired ⟨2024, 1, 31⟩) ⟨2024, 4, 30⟩ = some ⟨eur 4000, eur 12000⟩ := by
  decide

/-- Source: DLR 10/2009/M [corpo] art. 22 n.º 2 (vigor 1900-01-01). Transport deemed made by an entity other than the alvará holder: liberal-regime invoicing, or a vehicle-use contract with a third party. -/
def art22_byOtherEntity (actuallyOther liberalInvoice vehicleUseContract : Bool) : Bool :=
  actuallyOther || liberalInvoice || vehicleUseContract

inductive Art22Party | holder | performer
  deriving DecidableEq, Repr

/-- Source: DLR 10/2009/M [corpo] art. 22 n.º 1 (vigor 1900-01-01). Holder of the alvará or Community licence: 4000–12000 €; person performing the transport: 500–2500 €. -/
def art22_coima : Art22Party → Frame
  | .holder => ⟨eur 4000, eur 12000⟩
  | .performer => ⟨eur 500, eur 2500⟩

/-- Source: DLR 10/2009/M [corpo] art. 24 n.º 1 (vigor 1900-01-01). Valid alvará, vehicle not licensed: 500–2500 €; Source: DLR 10/2009/M [corpo] art. 24 n.º 2 (vigor 1900-01-01). licensed vehicle without distinctives: 100–300 €. -/
def art24_coima (vehicleLicensed showsDistinctives : Bool) : Option Frame :=
  if !vehicleLicensed then some ⟨eur 500, eur 2500⟩
  else if !showsDistinctives then some ⟨eur 100, eur 300⟩ else none

/-- Source: DLR 10/2009/M [corpo] art. 25 n.º 1 (vigor 1900-01-01). Circulating with distinctives and no valid licence: 500–2500 €; Source: DLR 10/2009/M [corpo] art. 25 n.º 2 (vigor 1900-01-01). licensed vehicle circulating without distinctives: 50–150 €. -/
def art25_coima (validLicence showsDistinctives : Bool) : Option Frame :=
  if showsDistinctives && !validLicence then some ⟨eur 500, eur 2500⟩
  else if validLicence && !showsDistinctives then some ⟨eur 50, eur 150⟩ else none

inductive Holder
  | owner | buyerRetentionOfTitle | usufructuary | financialLessee
  | lessee (months : Nat) | registeredPossessor | other
  deriving DecidableEq, Repr

/-- Source: DLR 10/2009/M [corpo] art. 25 n.º 3 (vigor 1900-01-01). Liable: owner, buyer with retention of title, usufructuary, financial lessee, lessee for more than one year, or registered possessor. -/
def art25_liable : Holder → Bool
  | .lessee months => decide (12 < months)
  | .other => false
  | _ => true

/-- Source: DLR 10/2009/M [corpo] art. 26 n.º 1 (vigor 2012-12-28). Exceptional transport without the art. 16 n.º 1 authorisation: 500–2500 €. Source: DLR 10/2009/M [corpo] art. 26 n.º 2 (vigor 2012-12-28). The same frame for the unlicensed light vehicle case of art. 16 n.º 2. -/
def art26_coima : Frame := ⟨eur 500, eur 2500⟩

inductive GuideField
  | shipper | consignee | goods | loadingPlaceDate | deliveryPlace | other
  deriving DecidableEq, Repr

inductive Party | shipper | carrier
  deriving DecidableEq, Repr

/-- Source: DLR 10/2009/M [corpo] art. 27 n.º 3 (vigor 1900-01-01). The shipper answers for the fields on shipper, consignee, goods, loading place and date and delivery place; the carrier for the rest. -/
def art27_responsible : GuideField → Party
  | .other => .carrier
  | _ => .shipper

/-- Source: DLR 10/2009/M [corpo] art. 27 n.º 1 (vigor 1900-01-01). No transport guide: 250–750 € (carrier). Source: DLR 10/2009/M [corpo] art. 27 n.º 2 (vigor 1900-01-01). Incorrect or incomplete guide: 100–300 €. -/
def art27_coima (guidePresent guideCorrect : Bool) : Option Frame :=
  if !guidePresent then some ⟨eur 250, eur 750⟩
  else if !guideCorrect then some ⟨eur 100, eur 300⟩ else none

/-- Source: DLR 10/2009/M [corpo] art. 28 n.º 1 (vigor 2021-12-31). Overload: 500–2500 €; Source: DLR 10/2009/M [corpo] art. 28 n.º 2 (vigor 2021-12-31). overload ≥ 25 % of the gross weight: 1250–3740 €. -/
def art28_coima (grossKg excessKg : Nat) : Option Frame :=
  if excessKg = 0 then none
  else if 25 * grossKg ≤ 100 * excessKg then some ⟨eur 1250, eur 3740⟩
  else some ⟨eur 500, eur 2500⟩

/-- Source: DLR 10/2009/M [corpo] art. 28 n.º 3 (vigor 2021-12-31). Immobilisation may be ordered only in the n.º 2 case. -/
def art28_immobilisationAllowed (grossKg excessKg : Nat) : Bool :=
  decide (0 < excessKg) && decide (25 * grossKg ≤ 100 * excessKg)

/-- Source: DLR 10/2009/M [corpo] art. 28 n.º 4 (vigor 2021-12-31). In a full-load transport both shipper and carrier answer for the overload; otherwise the carrier. -/
def art28_liable (fullLoad : Bool) (p : Party) : Bool :=
  match p with
  | .carrier => true
  | .shipper => fullLoad

/-- Source: DLR 10/2009/M [corpo] art. 28 n.º 5 (vigor 2021-12-31). Refusing to take the vehicle to a scale within 1 km: the n.º 2 frame. -/
def art28_refusalCoima (scaleDistanceM : Nat) : Option Frame :=
  if scaleDistanceM ≤ 1000 then some ⟨eur 1250, eur 3740⟩ else none

/-- Refusing to be weighed (n.º 5) never has a lower minimum than any overload frame of n.os 1 and 2. -/
theorem art28_refusal_worse (g e : Nat) (fr : Frame) (h : art28_coima g e = some fr) :
    fr.lo ≤ eur 1250 := by
  unfold art28_coima at h
  split at h
  · simp at h
  · split at h <;> (cases h; decide)

inductive OnboardDoc
  | vehicleLicence | communityLicenceCopy | exceptionalAuthorisation | nonResidentAuthorisation | driverAttestation
  deriving DecidableEq, Repr

/-- Source: DLR 10/2009/M [corpo] art. 29 n.º 1 (vigor 1900-01-01). Frame "for the inexistence" of documents b) to e); a) is an input (art. 24 n.º 1 or art. 25 n.º 1). -/
def art29_inexistenceFrame (p : Person) (vehicleLicenceFrame : Frame) : OnboardDoc → Frame
  | .vehicleLicence => vehicleLicenceFrame
  | .communityLicenceCopy => art21_n3 p
  | .exceptionalAuthorisation => art26_coima
  | .nonResidentAuthorisation => art21_n5
  | .driverAttestation => art21_n4

/-- Source: DLR 10/2009/M [corpo] art. 29 n.º 2 (vigor 1900-01-01). Not showing a document: the inexistence frame, unless it is presented within eight days, then 50–150 €. -/
def art29_coima (p : Person) (vehicleLicenceFrame : Frame) (d : OnboardDoc) (presentedAfterDays : Option Nat) : Frame :=
  match presentedAfterDays with
  | some k => if k ≤ 8 then ⟨eur 50, eur 150⟩ else art29_inexistenceFrame p vehicleLicenceFrame d
  | none => art29_inexistenceFrame p vehicleLicenceFrame d

theorem art29_grace_always_cheaper (p : Person) (d : OnboardDoc) (h : d ≠ .vehicleLicence) :
    eur 150 < (art29_inexistenceFrame p ⟨0, 0⟩ d).lo := by
  cases d <;> cases p <;> simp_all [art29_inexistenceFrame, art21_n3, art21_n4, art21_n5, art26_coima, eur]

/-- Every fixed frame of arts. 21 to 29 has `lo ≤ hi`. -/
theorem frames_wellFormed :
    ∀ fr ∈ [art21_n3 .singular, art21_n3 .colectiva, art21_n4, art21_n5, art22_coima .holder,
            art22_coima .performer, art26_coima, (⟨eur 1250, eur 3740⟩ : Frame)], fr.lo ≤ fr.hi := by
  decide

end Law.Acts.DLR_10_2009_M.P007
