import Law.Common
import Law.Coimas.Frames

/-!
# DLR 7/2010/A (Azores): regional road freight transport regime (batch 007)

## Articles formalized
* 1: scope (≥ 2 500 kg, in the Region), the four exclusions from chapters II–III, the contract regime of n.º 3.
* 3, 4: who may be licensed (sociedades comerciais / cooperativas), the alvará term (≤ 5 years, renewable for an
  equal period on proof of requirements), the light-vehicles-only specification; access vs exercise requirements.
* 5: idoneidade (impediments a)–e), the 2-year effective prison threshold of b), loss of idoneidade during an
  interdiction for managers in office at the date of the infraction, n.º 3).
* 6: who may fill professional capacity; the one-person-one-company rule and its 51 % common-partner exception.
* 7 (+ 37 n.º 5): the two routes to the certificate (training + exam / ≥ 5 years of management + specific exam),
  the subject exemptions of n.ºs 2–3, the > 5-year validity condition of n.º 4.
* 8: minimum own capital (9 000 € / 5 000 € / 1 000 €; light-only fleets 5 000 € / 1 000 €) and admissible proof.
* 10, 11, 12: the 30-day communication duty, the one-year (+ one-year financial) cure period, the 60-day renewal
  notice, the two causes of lapse of the alvará and the lapse of all vehicle licences.
* 13: vehicle licence (fleet average age ≤ 20 years, particle filter −5 years, validity tied to the alvará).
* 21–29: every coima frame, the 25 % overload cliff, the 5 km weighing duty, imputation of overload, the 8-day
  late-document reduction.
* 31: accessory sanctions (prior conviction; three final infractions in the two prior years; ≤ 2 years).
* 34: split of coima proceeds 40 / 40 / 20.
* 36, 37: who may operate (regional alvará, IMTT licence, transitional light-vehicle exemption of 37 n.º 3), the
  31-12-2020 conformity deadline of 37 n.º 1.

Local definitions from outside the batch, each with its own `Source:` line: art. 20 n.º 2 (halving for attempt /
negligence), art. 38 (entry into force), and DL 257/2007 arts. 9 n.º 3, 14 n.º 3 and 23–34 (the national regime this
act adapts), used only for comparison theorems.

## Modelling choices and readings
* Coima amounts and capital in cents as `Nat` (as in `Law.Coimas.Frames`, so the RGCO ceilings can be compared).
* Judgments ("situação económica o justifique", "boas práticas", "pode ser concedido") are `Bool` inputs.
* Years are added as `⟨y + k, m, d⟩` (a 29 February start is not normalised); ages are completed years.
* 8 n.º 3: "pelo primeiro veículo automóvel licenciado" in a fleet with heavy vehicles is read as: the first vehicle
  is charged 9 000 € and is a heavy one; each other vehicle by its own type. If "primeiro" meant the chronologically
  first licence and that was a light vehicle, the requirement is 4 000 € higher (`art8_readings_differ`). Kept as a
  note: the lower reading matches the national rule it copies (DL 257/2007 art. 9 n.º 3, first vehicle 9 000 €).
* 13 n.º 3: the filter reduction is truncated at age 0. The average is tested exactly (`Σ age ≤ 20 · n`).
* 21: read as applying to entities that need the art. 3 alvará; IMTT-licensed companies (36 n.º 1) and holders of
  the transitional light-vehicle exemption (37 n.º 3, "não carecendo do alvará a que se refere o artigo 3.º") are
  not "entidade não licenciada", although the words of art. 21 alone would catch them (`authorisedOperator`).
* 28 n.º 2: "excesso … igual ou superior a 25 % do peso bruto": `100 · excess ≥ 25 · grossWeight`.
* 31 n.º 2: "três infracções" read as at least three, dated in the two years before the infraction being decided.

## Theorems of interest (no findings)
* `regional_frames_eq_national`: every coima frame of arts. 21–29 equals the national DL 257/2007 one.
* `natural_maxima_within_rgco`, `legal_maxima_within_rgco`, `halved_within_rgco_negligence`: all frames, and their
  art. 20 halves, stay inside RGCO art. 17 ceilings.
* `art28_cliff`, `art28_frames_overlap`: overload at 25 % raises the minimum from 500 € to 1 250 €, though the two
  frames overlap (1 250 € – 1 500 €).
* `art8_le_national`: the regional capital requirement never exceeds the national one; `art13_regional_weaker`:
  the regional age test (20 years) admits every fleet the national one (10 years) admits, and more.
* `art13_filters_raise_ceiling`: with filters on every vehicle a fleet aged on average 25 years passes.
* `art34_split_exact`: 40 + 40 + 20 % distributes the whole coima.
* `art11_financial_max_two_years`: no requirement can stay missing more than two years without lapse (12 n.º 2 a).

## Notes (not findings)
* 22 n.º 1 a)–b) join the natural/legal frames with "e" instead of "ou"; the "consoante" clause makes it harmless.
* 24 omits "regional" from "transporte rodoviário de mercadorias"; the scope of art. 1 limits it anyway.
* 37 n.º 5 sends the self-applicant to an exam "sobre as matérias constantes do anexo ii"; the subjects are in
  anexo I (anexo II is the exam's organisation, 7 n.º 1 a). A slip; it changes no computable rule.
* 37 n.º 1 (deadline 31-12-2020) is spent; it is formalized because the text is still in force.
* 37 n.º 4 only points to Portaria 1099/99 and two despachos pending regulation: no computation.

## Left out
Article 2 definitions (read through Bool inputs), the content of the annexes, procedural competences (19, 33),
the immobilisation powers of 28 n.º 3 (no decidable condition beyond the 25 % trigger, which is modelled).
-/

namespace Law.Acts.DLR_7_2010_A.P007

open Law

/-- Add whole years to a date (29 February is not normalised). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DLR 7/2010/A [decreto] art. 38 (vigor 1900-01-01). Entry into force "no dia seguinte ao da sua
publicação" (published 2010-03-05, DR n.º 45/2010). -/
def entryIntoForce : Date := ⟨2010, 3, 6⟩

/-! ## Article 1 — scope -/

/-- A transport operation as seen by art. 1. -/
structure Operation where
  inAzores : Bool
  grossWeightKg : Nat
  agriculturalTractorTrailer : Bool   -- n.º 2 a)
  postalService : Bool                -- n.º 2 b)
  permanentEquipmentVehicle : Bool    -- n.º 2 c)
  nationalIntlOrCabotage : Bool       -- n.º 2 d)
  exclusivelyInAzores : Bool          -- n.º 3: contract performed only in the Region
deriving Repr, DecidableEq

/-- Source: DLR 7/2010/A [decreto] art. 1 n.º 1 (vigor 1900-01-01). The diploma applies to road freight in the
Azores by vehicles or combinations with gross weight ≥ 2 500 kg. -/
def inScope (o : Operation) : Bool := o.inAzores && decide (o.grossWeightKg ≥ 2500)

/-- Source: DLR 7/2010/A [decreto] art. 1 n.º 2 (vigor 1900-01-01). Chapters II and III (access to the activity
and market) apply unless one of the exclusions a)–d) holds. -/
def chaptersIIIIIApply (o : Operation) : Bool :=
  inScope o && !(o.agriculturalTractorTrailer || o.postalService || o.permanentEquipmentVehicle ||
    o.nationalIntlOrCabotage)

/-- Source: DLR 7/2010/A [decreto] art. 1 n.º 3 (vigor 1900-01-01). Contracts for services performed exclusively
in the Azores follow the national road-freight contract regime. -/
def nationalContractRegimeApplies (o : Operation) : Bool := o.exclusivelyInAzores

/-! ## Articles 3, 4 — licensing and requirements -/

inductive EntityKind | sociedadeComercial | cooperativa | pessoaSingular | outra
deriving Repr, DecidableEq

/-- Source: DLR 7/2010/A [decreto] art. 3 n.º 1 (vigor 1900-01-01). Only commercial companies and cooperatives may be
licensed for regional for-hire freight transport with vehicles ≥ 2 500 kg. -/
def mayBeLicensed : EntityKind → Bool
  | .sociedadeComercial | .cooperativa => true
  | _ => false

/-- Source: DLR 7/2010/A [decreto] art. 3 n.º 2 (vigor 1900-01-01). The alvará is issued for at most five years. -/
def alvaraTermOk (termYears : Nat) : Bool := decide (termYears ≤ 5)

/-- Source: DLR 7/2010/A [decreto] art. 3 n.º 2 (vigor 1900-01-01). Renewal "por igual período", only on proof that
the access and exercise requirements are maintained: returns the new term, or `none`. -/
def renewalTerm (termYears : Nat) (requirementsMaintained : Bool) : Option Nat :=
  if requirementsMaintained && alvaraTermOk termYears then some termYears else none

/-- Source: DLR 7/2010/A [decreto] art. 3 n.º 3 (vigor 1900-01-01). A light-vehicles-only licence must say so on
the alvará. -/
def alvaraMarkingOk (lightOnly specifiedOnAlvara : Bool) : Bool := !lightOnly || specifiedOnAlvara

/-- Source: DLR 7/2010/A [decreto] art. 4 n.º 1 (vigor 1900-01-01). Access requirements: idoneidade, professional
capacity, financial capacity. -/
def accessOk (idoneidade profCap finCap : Bool) : Bool := idoneidade && profCap && finCap

/-- Source: DLR 7/2010/A [decreto] art. 4 n.º 2 (vigor 1900-01-01). Exercise further requires regularised tax and
social-security status. -/
def exerciseOk (idoneidade profCap finCap contributionsRegular : Bool) : Bool :=
  accessOk idoneidade profCap finCap && contributionsRegular

/-! ## Article 5 — idoneidade -/

inductive CrimeKind | patrimonio | estupefacientes | branqueamento | fraudeFiscalAduaneira | outro
deriving Repr, DecidableEq

/-- A criminal conviction relevant to art. 5 n.º 2 b). -/
structure Conviction where
  kind : CrimeKind
  prisonMonths : Nat
  effective : Bool     -- "pena de prisão efectiva"
  final : Bool         -- "transitada em julgado"
deriving Repr, DecidableEq

/-- An interdiction of the activity (accessory sanction) relevant to art. 5 n.º 3. -/
structure Interdiction where
  inOfficeAtInfraction : Bool
  start : Date
  stop : Date
deriving Repr, DecidableEq

/-- A director, administrator or manager. -/
structure Manager where
  otherLegalImpediment : Bool        -- n.º 1 "impedimentos legais, nomeadamente"
  commerceBan : Bool                 -- n.º 2 a)
  convictions : List Conviction      -- n.º 2 b)
  securityMeasureInterdiction : Bool -- n.º 2 c)
  drivingTimesOrSafetyWithBan : Bool -- n.º 2 d)
  labourEnvOrLiabilityWithBan : Bool -- n.º 2 e)
  interdictions : List Interdiction  -- n.º 3
deriving Repr

/-- Source: DLR 7/2010/A [decreto] art. 5 n.º 2 b) (vigor 1900-01-01). Final conviction to effective prison of at
least 2 years for a crime against property, drug trafficking, money laundering or tax/customs fraud. -/
def disqualifyingConviction (c : Conviction) : Bool :=
  c.final && c.effective && decide (c.prisonMonths ≥ 24) && c.kind != .outro

/-- Source: DLR 7/2010/A [decreto] art. 5 n.º 3 (vigor 1900-01-01). A manager in office at the date of the
infraction loses idoneidade during the interdiction period. -/
def underInterdiction (m : Manager) (t : Date) : Bool :=
  m.interdictions.any fun i => i.inOfficeAtInfraction && decide (i.start ≤ t) && decide (t ≤ i.stop)

/-- Source: DLR 7/2010/A [decreto] art. 5 n.ºs 1-3 (vigor 1900-01-01). Idoneidade of a manager at date `t`. -/
def idoneo (m : Manager) (t : Date) : Bool :=
  !m.otherLegalImpediment && !m.commerceBan && !(m.convictions.any disqualifyingConviction) &&
  !m.securityMeasureInterdiction && !m.drivingTimesOrSafetyWithBan && !m.labourEnvOrLiabilityWithBan &&
  !underInterdiction m t

/-- Source: DLR 7/2010/A [decreto] art. 5 n.º 1 (vigor 1900-01-01). The company is idónea when all its
administrators, directors and managers are. -/
def companyIdonea (ms : List Manager) (t : Date) : Bool := ms.all (idoneo · t)

/-- A prison term of 23 months never disqualifies, whatever the crime. -/
theorem art5_below_two_years (k : CrimeKind) (e f : Bool) :
    disqualifyingConviction ⟨k, 23, e, f⟩ = false := by
  cases e <;> cases f <;> simp [disqualifyingConviction]

/-! ## Article 6 — professional capacity -/

/-- Source: DLR 7/2010/A [decreto] art. 6 n.ºs 1-2 (vigor 1900-01-01). The person filling professional capacity:
holds the art. 7 certificate, may bind the company (alone or jointly), directs it permanently and effectively, and is
registered with social security as a management officer. -/
def profCapPerson (hasCertificate canBind directsPermanently ssAsManager : Bool) : Bool :=
  hasCertificate && canBind && directsPermanently && ssAsManager

/-- A company directed by the person: its share capital and the holdings of each partner. -/
structure Company where
  capital : Nat
  holdings : List (Nat × Nat)   -- (partner id, amount held)
deriving Repr, DecidableEq

/-- Amount of the capital of `c` held by partner `p`. -/
def held (c : Company) (p : Nat) : Nat := ((c.holdings.filter (·.1 == p)).map (·.2)).foldl (· + ·) 0

/-- Source: DLR 7/2010/A [decreto] art. 6 n.º 3 (vigor 1900-01-01). One person may fill professional capacity for
several companies only if at least 51 % of the capital of each belongs to the same partner. -/
def multiCompanyOk (cs : List Company) : Bool :=
  match cs with
  | [] | [_] => true
  | c :: _ => c.holdings.any fun (p, _) => cs.all fun d => decide (100 * held d p ≥ 51 * d.capital)

/-! ## Article 7 (and 37 n.º 5) — certificate of professional capacity -/

/-- A candidate for the certificate. -/
structure Candidate where
  attendedTraining : Bool
  passedExam : Bool             -- exam under anexo II (subjects of anexo I)
  managementYears : Nat         -- practical experience at management level in a licensed freight company
  passedSpecificExam : Bool     -- "exame específico de controlo"
deriving Repr, DecidableEq

/-- Source: DLR 7/2010/A [decreto] art. 7 n.º 1 (vigor 1900-01-01). Route a): training + exam; route b): at least
five years of management experience + specific exam. Source: DLR 7/2010/A [decreto] art. 37 n.º 5 (vigor 2019-01-12).
While no training entity is accredited in the Region, the exam alone suffices (self-application). -/
def certificateEligible (c : Candidate) (trainingEntityAccredited : Bool) : Bool :=
  ((c.attendedTraining || !trainingEntityAccredited) && c.passedExam) ||
  (decide (c.managementYears ≥ 5) && c.passedSpecificExam)

/-- Source: DLR 7/2010/A [decreto] art. 7 n.ºs 2-3 (vigor 1900-01-01). Subjects still to be examined: anexo I
subjects not covered by a higher-education / recognised course (n.º 2) nor common to a DL 3/2001 certificate held
(n.º 3); the exemption is a power ("podem ser dispensadas"), so `exemptionGranted`. -/
def subjectsToExamine (annex covered commonWithOldCert : List Nat) (exemptionGranted : Bool) : List Nat :=
  if exemptionGranted then annex.filter (fun s => !(covered.contains s) && !(commonWithOldCert.contains s))
  else annex

/-- Source: DLR 7/2010/A [decreto] art. 7 n.º 4 (vigor 1900-01-01). Beyond five years the certificate stays valid
only with good professional practice (infractions and training, assessed by the administration). -/
def certificateValid (ageYears : Nat) (goodPractice : Bool) : Bool := decide (ageYears ≤ 5) || goodPractice

/-- Under route b) four years of experience are never enough without the ordinary exam route. -/
theorem art7_four_years_insufficient (t s : Bool) :
    certificateEligible ⟨t, false, 4, s⟩ true = false := by
  cases t <;> cases s <;> decide

/-! ## Article 8 — financial capacity -/

/-- Source: DLR 7/2010/A [decreto] art. 8 n.ºs 3-4 (vigor 2019-01-12). Minimum own capital (cents) for `h` heavy
and `l` light licensed vehicles: with heavies, 9 000 € for the first (a heavy) + 5 000 € per further heavy +
1 000 € per light; light-only, 5 000 € + 1 000 € per further light. -/
def minOwnCapital (h l : Nat) : Nat :=
  if h ≥ 1 then 900000 + 500000 * (h - 1) + 100000 * l
  else if l ≥ 1 then 500000 + 100000 * (l - 1)
  else 0

/-- Alternative reading of art. 8 n.º 3: the chronologically first licensed vehicle was a light one. -/
def minOwnCapitalFirstLight (h l : Nat) : Nat := 900000 + 500000 * h + 100000 * (l - 1)

theorem art8_readings_differ (h l : Nat) (hh : h ≥ 1) (hl : l ≥ 1) :
    minOwnCapitalFirstLight h l = minOwnCapital h l + 400000 := by
  simp only [minOwnCapitalFirstLight, minOwnCapital, if_pos hh]
  cases h with
  | zero => omega
  | succ h => cases l with
    | zero => omega
    | succ l => simp only [Nat.add_sub_cancel, Nat.mul_succ]; omega

inductive CapitalProof | lastIrcBalance | bankGuarantee | shareCapitalCertificate
deriving Repr, DecidableEq

/-- Source: DLR 7/2010/A [decreto] art. 8 n.ºs 5-6 (vigor 2019-01-12). Admissible proof of own capital: the last IRC
balance or a bank guarantee; before the first IRC balance (legal persons), the share capital in the commercial
register certificate or a bank guarantee. -/
def proofAdmissible (beforeFirstBalance : Bool) : CapitalProof → Bool
  | .bankGuarantee => true
  | .lastIrcBalance => !beforeFirstBalance
  | .shareCapitalCertificate => beforeFirstBalance

/-- Source: DLR 7/2010/A [decreto] art. 8 n.ºs 1, 3-4 (vigor 2019-01-12). Financial capacity test. -/
def financialCapacity (ownCapital h l : Nat) : Bool := decide (ownCapital ≥ minOwnCapital h l)

/-- Source: DL 257/2007 [decreto] art. 9 n.º 3 (vigor 1900-01-01). National rule: 9 000 € for the first vehicle and
5 000 € or 1 500 € per further heavy or light vehicle. -/
def nationalMinCapital (h l : Nat) : Nat :=
  if h ≥ 1 then 900000 + 500000 * (h - 1) + 150000 * l
  else if l ≥ 1 then 900000 + 150000 * (l - 1)
  else 0

theorem art8_le_national (h l : Nat) : minOwnCapital h l ≤ nationalMinCapital h l := by
  unfold minOwnCapital nationalMinCapital
  by_cases hh : h ≥ 1
  · simp only [if_pos hh]; omega
  · simp only [if_neg hh]
    by_cases hl : l ≥ 1
    · simp only [if_pos hl]; omega
    · simp only [if_neg hl]; omega

/-- Adding the first heavy vehicle to a light-only fleet of `l ≥ 1` raises the requirement by 5 000 €. -/
theorem art8_first_heavy_jump (l : Nat) (hl : l ≥ 1) :
    minOwnCapital 1 l = minOwnCapital 0 l + 500000 := by
  simp only [minOwnCapital, if_pos (show 1 ≥ 1 by omega), if_neg (show ¬ 0 ≥ 1 by omega), if_pos hl]
  omega

/-! ## Articles 10, 11, 12 — duties, cure periods, renewal and lapse -/

/-- Source: DLR 7/2010/A [decreto] art. 10 n.º 2 (vigor 1900-01-01). Changes to the articles of association,
management or seat must be reported within 30 days of their occurrence. -/
def communicationOnTime (occurred reported : Date) : Bool := decide (reported ≤ occurred.addDays 30)

/-- Source: DLR 7/2010/A [decreto] art. 11 n.ºs 1-2 (vigor 1900-01-01). Deadline to cure a supervening lack of a
requirement: one year; for financial capacity, one more year if the economic situation justifies it, a financial
plan is presented and the extension is granted. -/
def cureDeadline (occurred : Date) (financial justified planPresented granted : Bool) : Date :=
  if financial && justified && planPresented && granted then addYears occurred 2 else addYears occurred 1

theorem art11_financial_max_two_years (o : Date) (f j p g : Bool) :
    cureDeadline o f j p g = addYears o 1 ∨ cureDeadline o f j p g = addYears o 2 := by
  unfold cureDeadline; split <;> simp

/-- Source: DLR 7/2010/A [decreto] art. 12 n.º 1 (vigor 1900-01-01). Renewal must be requested at least 60 days
before the alvará expires. -/
def renewalRequestOnTime (request expiry : Date) : Bool := decide (request.addDays 60 ≤ expiry)

/-- Source: DLR 7/2010/A [decreto] art. 12 n.º 2 (vigor 1900-01-01). The alvará lapses at date `t`: a) the art. 11
cure period ran out with the lack still uncured; b) one year after issue no vehicle has been licensed. -/
def alvaraLapsed (t issue : Date) (lackUncuredPastDeadline : Bool) (firstVehicleLicensed : Option Date) : Bool :=
  lackUncuredPastDeadline ||
  (decide (addYears issue 1 < t) &&
    match firstVehicleLicensed with
    | none => true
    | some v => decide (addYears issue 1 < v))

/-- Source: DLR 7/2010/A [decreto] art. 12 n.º 3 (vigor 1900-01-01) and art. 13 n.º 5 (vigor 2019-01-12). A vehicle
licence lapses with the alvará or on transfer of ownership/possession of the vehicle; it lasts as long as the
alvará. -/
def vehicleLicenceLapsed (alvaraLapsedNow transferred : Bool) : Bool := alvaraLapsedNow || transferred

/-! ## Article 13 — vehicle licences -/

/-- A vehicle of the fleet: completed years since first registration and approved particle filter. -/
structure Vehicle where
  age : Nat
  filter : Bool
deriving Repr, DecidableEq

/-- Source: DLR 7/2010/A [decreto] art. 13 n.ºs 3-4 (vigor 2019-01-12). Age for the fleet test: minus five years
with an approved, verified particle filter (kept effective at periodic inspection). -/
def countedAge (v : Vehicle) : Nat := if v.filter then v.age - 5 else v.age

/-- Source: DLR 7/2010/A [decreto] art. 13 n.º 2 b) (vigor 2019-01-12). Issue and renewal of a vehicle licence
require the fleet's average age not to exceed twenty years. -/
def fleetAgeOk (fleet : List Vehicle) : Bool :=
  decide ((fleet.map countedAge).foldl (· + ·) 0 ≤ 20 * fleet.length)

/-- Source: DL 257/2007 [decreto] art. 14 n.ºs 3, 5 (vigor 2009-06-06). National test: average age ≤ 10 years (same
five-year filter reduction). -/
def nationalFleetAgeOk (fleet : List Vehicle) : Bool :=
  decide ((fleet.map countedAge).foldl (· + ·) 0 ≤ 10 * fleet.length)

theorem art13_regional_weaker (fleet : List Vehicle) :
    nationalFleetAgeOk fleet = true → fleetAgeOk fleet = true := by
  simp only [nationalFleetAgeOk, fleetAgeOk, decide_eq_true_eq]; omega

theorem art13_regional_strictly_weaker :
    fleetAgeOk [⟨20, false⟩] = true ∧ nationalFleetAgeOk [⟨20, false⟩] = false := by decide

theorem art13_filters_raise_ceiling :
    fleetAgeOk [⟨25, true⟩, ⟨25, true⟩] = true ∧ fleetAgeOk [⟨26, true⟩, ⟨25, true⟩] = false := by decide

/-! ## Article 20 n.º 2 (outside the batch) and coima frames -/

/-- A coima frame in cents. -/
structure Frame where
  lo : Nat
  hi : Nat
deriving Repr, DecidableEq

/-- Source: DLR 7/2010/A [decreto] art. 20 n.º 2 (vigor 1900-01-01). Attempt and negligence: both limits halved. -/
def halved (f : Frame) : Frame := ⟨f.lo / 2, f.hi / 2⟩

/-- Source: DLR 7/2010/A [decreto] art. 21 (vigor 1900-01-01). Regional for-hire transport (≥ 2 500 kg) by an
entity without the art. 3 alvará: 1 250–3 740 € (natural person) or 5 000–15 000 € (legal person). -/
def art21Frame (legalPerson : Bool) : Frame := if legalPerson then ⟨500000, 1500000⟩ else ⟨125000, 374000⟩

/-- Source: DLR 7/2010/A [decreto] art. 22 n.º 1 (vigor 1900-01-01). Transport by an entity other than the alvará
holder: the holder 1 250–3 740 € / 5 000–15 000 €; the person carrying out the transport 500–1 500 € /
1 500–4 500 €. -/
def art22Frame (holder legalPerson : Bool) : Frame :=
  if holder then art21Frame legalPerson
  else if legalPerson then ⟨150000, 450000⟩ else ⟨50000, 150000⟩

/-- Source: DLR 7/2010/A [decreto] art. 22 n.º 2 (vigor 1900-01-01). Deemed transport by another entity: invoicing
or receipt as a liberal professional, or a contract for use of the vehicle between the holder and a third party. -/
def deemedOtherEntity (liberalInvoice vehicleUseContract : Bool) : Bool := liberalInvoice || vehicleUseContract

/-- Source: DLR 7/2010/A [decreto] art. 23 (vigor 1900-01-01). Missing art. 10 n.º 2 communication: 250–750 €. -/
def art23Frame : Frame := ⟨25000, 75000⟩

/-- Source: DLR 7/2010/A [decreto] art. 24 (vigor 1900-01-01). For-hire transport in a vehicle without the art. 13
licence: 750–2 250 €. -/
def art24Frame : Frame := ⟨75000, 225000⟩

/-- Source: DLR 7/2010/A [decreto] art. 25 (vigor 1900-01-01). n.º 1: no identification marks 100–300 €; n.º 2:
marks displayed on an unlicensed vehicle 1 250–3 740 €. -/
def art25Frame (displayedOnUnlicensed : Bool) : Frame :=
  if displayedOnUnlicensed then ⟨125000, 374000⟩ else ⟨10000, 30000⟩

/-- Source: DLR 7/2010/A [decreto] art. 26 (vigor 1900-01-01). Exceptional transport (art. 15) without
authorisation: 1 250–3 740 € or 3 500–10 500 €. -/
def art26Frame (legalPerson : Bool) : Frame := if legalPerson then ⟨350000, 1050000⟩ else ⟨125000, 374000⟩

/-- Source: DLR 7/2010/A [decreto] art. 27 (vigor 1900-01-01). n.º 1 missing transport document 250–750 €; n.º 2
wrong or incomplete filling 100–300 €, charged to whoever (shipper or carrier) had to fill it in. -/
def art27Frame (missing : Bool) : Frame := if missing then ⟨25000, 75000⟩ else ⟨10000, 30000⟩

inductive Party | expedidor | transportador
deriving Repr, DecidableEq

/-- Source: DLR 7/2010/A [decreto] art. 27 n.º 2 (vigor 1900-01-01). Liability for wrong filling follows the duty
to fill in. -/
def art27n2Liable (dutyHolder : Party) : List Party := [dutyHolder]

/-- Source: DLR 7/2010/A [decreto] art. 28 n.ºs 1-2 (vigor 1900-01-01). Overload: 500–1 500 €; overload of 25 % or
more of the vehicle's gross weight: 1 250–3 740 €. -/
def art28Frame (excessKg grossWeightKg : Nat) : Frame :=
  if 100 * excessKg ≥ 25 * grossWeightKg then ⟨125000, 374000⟩ else ⟨50000, 150000⟩

/-- Source: DLR 7/2010/A [decreto] art. 28 n.º 3 (vigor 1900-01-01). Immobilisation until the excess is unloaded may
be ordered only for the n.º 2 (≥ 25 %) overload. -/
def immobilisationAllowed (excessKg grossWeightKg : Nat) : Bool := decide (100 * excessKg ≥ 25 * grossWeightKg)

/-- Source: DLR 7/2010/A [decreto] art. 28 n.º 4 (vigor 1900-01-01). Overload in a full-load transport: shipper and
carrier jointly, but only the shipper if he (his agents or the loader) had weighing equipment at the loading place
or the units had predefined unit weight. Otherwise (art. 30) the carrier. -/
def art28Liable (fullLoad weighingAtLoading predefinedUnitWeight : Bool) : List Party :=
  if fullLoad then
    if weighingAtLoading || predefinedUnitWeight then [.expedidor] else [.expedidor, .transportador]
  else [.transportador]

/-- Source: DLR 7/2010/A [decreto] art. 28 n.º 5 (vigor 1900-01-01). A driver refusing to take the vehicle to a
scale within 5 km of the inspection incurs the n.º 2 frame. -/
def art28n5Frame (scaleDistanceM : Nat) (refused : Bool) : Option Frame :=
  if refused && decide (scaleDistanceM ≤ 5000) then some ⟨125000, 374000⟩ else none

/-- Source: DLR 7/2010/A [decreto] art. 29 (vigor 1900-01-01). Documents of art. 18 not shown at inspection: the
coima of the case, unless shown within eight days to the indicated authority, then 50–150 €. -/
def art29Frame (caseFrame : Frame) (daysToPresent : Option Nat) : Frame :=
  match daysToPresent with
  | some d => if d ≤ 8 then ⟨5000, 15000⟩ else caseFrame
  | none => caseFrame

theorem art28_cliff (g : Nat) (hg : g ≥ 4) :
    (art28Frame (g / 4 - 1) g).lo = 50000 ∧ (art28Frame ((g + 3) / 4) g).lo = 125000 := by
  unfold art28Frame
  constructor
  · rw [if_neg (by omega)]
  · rw [if_pos (by omega)]

theorem art28_frames_overlap : (art28Frame 25 100).lo < (art28Frame 24 100).hi := by decide

/-- The late-document reduction (8 days) never raises the ceiling of an art. 22 frame. -/
theorem art29_reduction_lowest (lp h : Bool) (d : Nat) (hd : d ≤ 8) :
    (art29Frame (art22Frame h lp) (some d)).hi ≤ (art22Frame h lp).hi := by
  simp only [art29Frame, if_pos hd, art22Frame, art21Frame]
  cases h <;> cases lp <;> decide

/-! ## Comparison with the national regime and the RGCO -/

/-- Source: DL 257/2007 [decreto] art. 23 n.º 1 (vigor 1900-01-01). National: unlicensed entity. -/
def natArt23 (lp : Bool) : Frame := if lp then ⟨500000, 1500000⟩ else ⟨125000, 374000⟩
/-- Source: DL 257/2007 [decreto] art. 25 n.º 1 (vigor 1900-01-01). National: transport by an entity other than the
holder. -/
def natArt25 (holder lp : Bool) : Frame :=
  if holder then natArt23 lp else if lp then ⟨150000, 450000⟩ else ⟨50000, 150000⟩
/-- Source: DL 257/2007 [decreto] art. 26 (vigor 1900-01-01). National: missing communication. -/
def natArt26 : Frame := ⟨25000, 75000⟩
/-- Source: DL 257/2007 [decreto] art. 27 (vigor 1900-01-01). National: vehicle without licence. -/
def natArt27 : Frame := ⟨75000, 225000⟩
/-- Source: DL 257/2007 [decreto] art. 28 (vigor 1900-01-01). National: identification marks. -/
def natArt28 (displayed : Bool) : Frame := if displayed then ⟨125000, 374000⟩ else ⟨10000, 30000⟩
/-- Source: DL 257/2007 [decreto] art. 29 n.º 1 (vigor 2009-06-06). National: exceptional transport. -/
def natArt29 (lp : Bool) : Frame := if lp then ⟨350000, 1050000⟩ else ⟨125000, 374000⟩
/-- Source: DL 257/2007 [decreto] art. 30 (vigor 1900-01-01). National: transport document. -/
def natArt30 (missing : Bool) : Frame := if missing then ⟨25000, 75000⟩ else ⟨10000, 30000⟩
/-- Source: DL 257/2007 [decreto] art. 31 n.ºs 1-2 (vigor 1900-01-01). National: overload. -/
def natArt31 (e g : Nat) : Frame := if 100 * e ≥ 25 * g then ⟨125000, 374000⟩ else ⟨50000, 150000⟩

theorem regional_frames_eq_national (lp h m d : Bool) (e g : Nat) :
    art21Frame lp = natArt23 lp ∧ art22Frame h lp = natArt25 h lp ∧ art23Frame = natArt26 ∧
    art24Frame = natArt27 ∧ art25Frame d = natArt28 d ∧ art26Frame lp = natArt29 lp ∧
    art27Frame m = natArt30 m ∧ art28Frame e g = natArt31 e g := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- All natural-person maxima of arts. 21–29. -/
def naturalFrames : List Frame :=
  [art21Frame false, art22Frame true false, art22Frame false false, art23Frame, art24Frame, art25Frame false,
   art25Frame true, art26Frame false, art27Frame false, art27Frame true, art28Frame 0 1, art28Frame 1 1,
   ⟨5000, 15000⟩]

/-- All legal-person frames of arts. 21–26. -/
def legalFrames : List Frame := [art21Frame true, art22Frame true true, art22Frame false true, art26Frame true]

theorem natural_maxima_within_rgco : naturalFrames.all (·.hi ≤ Law.Coimas.rgcoMaxNat) = true := by decide

theorem legal_maxima_within_rgco : legalFrames.all (·.hi ≤ Law.Coimas.rgcoMaxLeg) = true := by decide

theorem halved_within_rgco_negligence :
    naturalFrames.all (fun f => (halved f).hi ≤ Law.Coimas.rgcoNegMaxNat) = true ∧
    legalFrames.all (fun f => (halved f).hi ≤ Law.Coimas.rgcoNegMaxLeg) = true := by decide

/-! ## Article 31 — accessory sanctions -/

/-- Source: DLR 7/2010/A [decreto] art. 31 n.º 1 (vigor 1900-01-01). Interdiction of the activity may accompany the
coima of art. 22 n.º 1 a) (holder) only after a previous conviction for the same infraction. -/
def interdictionAvailable (art22aHolderConviction previousSameConviction : Bool) : Bool :=
  art22aHolderConviction && previousSameConviction

/-- Source: DLR 7/2010/A [decreto] art. 31 n.º 2 (vigor 1900-01-01). Suspension of the licence (for hire) or seizure
of the registration certificate (own account) may accompany the art. 28 n.º 2 coima if the carrier committed three
infractions of the same nature, with final decision, in the two years before the infraction being decided. -/
def suspensionAvailable (infraction : Date) (priorFinalSameNature : List Date) : Bool :=
  decide ((priorFinalSameNature.filter fun d =>
    decide (⟨infraction.y - 2, infraction.m, infraction.d⟩ ≤ d) && decide (d < infraction)).length ≥ 3)

/-- Source: DLR 7/2010/A [decreto] art. 31 n.º 3 (vigor 1900-01-01). Accessory sanctions last at most two years. -/
def accessoryDurationOk (months : Nat) : Bool := decide (months ≤ 24)

/-- Source: DLR 7/2010/A [decreto] art. 31 n.ºs 4-5 (vigor 1900-01-01). An interdiction suspends all the company's
licences and they are deposited with the regional directorate; under n.º 2 the licence or registration certificate
is deposited for the duration. -/
def licencesDeposited (interdiction suspensionOrSeizure : Bool) : Bool := interdiction || suspensionOrSeizure

/-! ## Article 34 — proceeds of coimas -/

/-- Source: DLR 7/2010/A [decreto] art. 34 (vigor 1900-01-01). Shares in milli-percent: Region 40 %, Fundo Regional
dos Transportes 40 %, inspecting entity 20 %. -/
def proceedsShares : Rate × Rate × Rate := (40000, 40000, 20000)

theorem art34_split_exact (x : Cents) :
    scaled x proceedsShares.1 + scaled x proceedsShares.2.1 + scaled x proceedsShares.2.2 = x * 100000 := by
  simp only [scaled, proceedsShares]; omega

/-! ## Articles 36, 37 — harmonisation and transitional rules -/

/-- An operator's titles, as relevant to arts. 3, 36 and 37. -/
structure Operator where
  regionalAlvara : Bool
  imttLicence : Bool                       -- 36 n.º 1
  otherAlvaraAtEntryIntoForce : Bool       -- 37 n.º 3: other transport or transitário alvará on 2010-03-06
  lightVehiclesOnly : Bool
deriving Repr, DecidableEq

/-- Source: DLR 7/2010/A [decreto] art. 36 n.º 1 (vigor 1900-01-01) and art. 37 n.º 3 (vigor 2019-01-12). Who may
carry out regional for-hire transport ≥ 2 500 kg: holders of the art. 3 alvará; companies licensed by IMTT (under
DL 257/2007, with arts. 19, 33, 34 of this diploma, n.º 3); and, for light vehicles only, companies holding another
transport or transitário alvará at the entry into force. -/
def authorisedOperator (o : Operator) : Bool :=
  o.regionalAlvara || o.imttLicence || (o.otherAlvaraAtEntryIntoForce && o.lightVehiclesOnly)

/-- Source: DLR 7/2010/A [decreto] art. 36 n.º 4 (vigor 1900-01-01). Certificates issued by IMTT or by another EU
Member State under Directive 96/26/CE are recognised. -/
def certificateRecognised (regional imtt euMemberState : Bool) : Bool := regional || imtt || euMemberState

/-- Source: DLR 7/2010/A [decreto] art. 37 n.º 1 (vigor 2019-01-12). Operators already active at the entry into force
had until 31 December 2020 to meet the licensing requirements. -/
def transitionalGrace (activeAtEntryIntoForce : Bool) (t : Date) : Bool :=
  activeAtEntryIntoForce && decide (t ≤ ⟨2020, 12, 31⟩)

/-- The transitional light-vehicle exemption needs no art. 3 alvará, but only for light-only fleets. -/
theorem art37_exemption_light_only :
    authorisedOperator ⟨false, false, true, true⟩ = true ∧
    authorisedOperator ⟨false, false, true, false⟩ = false := by decide

end Law.Acts.DLR_7_2010_A.P007
