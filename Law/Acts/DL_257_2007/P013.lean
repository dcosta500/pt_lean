import Law.Common
import Law.Coimas.Frames

/-!
# DL 257/2007: national road freight transport regime (batch 013)

## Articles formalized
* 1: scope (≥ 2 500 kg) and the three exclusions of n.º 2 from the licensing regime.
* 3: who may be licensed (sociedades comerciais / cooperativas, for-hire, ≥ 2 500 kg), the alvará term (≤ 5 years,
  renewable for an equal period on proof of requirements), non-transferability, the light-vehicles-only marking.
* 5: idoneidade (impediments a)–e), the 2-year effective prison threshold of b), loss during an interdiction, n.º 3).
* 6: the person filling professional capacity; the one-person-one-company rule and its 50 % common-partner exception.
* 7: the two routes to the certificate, the subject exemptions of n.ºs 2–3, recognition of EU certificates (n.º 4),
  the > 5-year validity condition (n.ºs 5–6).
* 9: start-up share capital (125 000 € / 50 000 € light-only), running capital and reserves
  (9 000 € + 5 000 € / 1 500 € per further vehicle), admissible proof.
* 11, 12, 13: the 30-day communication duty, the one-year (+ one-year financial) cure period, the 60-day renewal
  notice, the two causes of lapse of the alvará and the lapse of all vehicle licences.
* 14: vehicle licence (new vehicles until the fleet passes 40 t / 10 t, fleet average age ≤ 10 years, particle
  filter −5 years, lapse on transfer or with the alvará).
* 17-A: cabotage by EU/EEA carriers (≤ 3 operations within 7 days of unloading; empty entry: within 3 days of entry).
* 23–32: every coima frame, the 25 % overload cliff, the 5 km weighing duty, imputation of overload, the 8-day
  late-document reduction.
* 34: accessory sanctions (three final infractions in the two prior years; prior conviction; ≤ 2 years; deposit).
* 35: non-domiciled offenders (deposit = frame maximum; seizure of documents, then of the vehicle).

Local definitions from outside the batch: none (arts. 2, 15, 16, 17, 20, 33 were read only to check readings).

## Modelling choices and readings
* Coima amounts and capital in cents as `Nat` (as in `Law.Coimas.Frames`, to compare with RGCO art. 17).
* Judgments ("situação económica o justifique", "boas práticas", "pode ser concedido/decretada") are `Bool` inputs.
* Years are added as `⟨y + k, m, d⟩` (a 29 February start is not normalised); ages are completed years.
* 9 n.º 3: "pelo primeiro veículo" read as: the first vehicle (charged 9 000 €) is a heavy one whenever the fleet has
  one; each further vehicle by its own type.
* 14 n.º 2: the 40 t / 10 t test is on the fleet already licensed, before the vehicle being licensed.
* 14 n.ºs 3, 5: the filter reduction is truncated at age 0; the average is tested exactly (`Σ age ≤ 10 · n`), on the
  fleet including the vehicle being licensed.
* 17-A n.º 2: the three-operation cap of n.º 1 is also applied after an empty entry ("transportadores a que se refere
  o número anterior").
* 31 n.º 2: "excesso … igual ou superior a 25 % do peso bruto": `100 · excess ≥ 25 · grossWeight`.
* 34 n.º 1: "três infracções" read as at least three, dated in the two years before the infraction being decided.

## Findings
* Art. 28: depends on the reading. N.º 1 punishes, with 100 to 300 €, «A realização de transportes
  sem os distintivos a que se refere o artigo 15.º, ou quando estes estejam colocados em veículo
  automóvel não licenciado»; n.º 2 punishes, with 1 250 to 3 740 €, «A ostentação dos distintivos
  do transporte por conta de outrem em veículos não licenciados para o efeito». The distintivos of
  art. 15 are those of the vehicles licensed for hire. If the second limb of n.º 1 and n.º 2 are
  the same fact, a transport made with them on an unlicensed vehicle falls under both, the frames
  are disjoint (`art28_disjoint_frames_if_same_facts`), and neither art. 28 nor art. 33 says which
  prevails. If n.º 1 is about the transport, with distintivos that are missing or on the wrong
  vehicle, and n.º 2 about showing them to pass for a licensed vehicle, they are two conducts,
  each with its frame, and there is no conflict.

## Theorems of interest
* `natural_maxima_within_rgco`, `legal_maxima_within_rgco`: every frame stays inside RGCO art. 17 ceilings.
* `art31_cliff`, `art31_frames_overlap`: overload at 25 % raises the minimum from 500 € to 1 250 €, frames overlap.
* `art9_startup_covers_heavy`, `art9_startup_covers_light`: the start-up capital alone meets the running requirement
  for up to 24 heavy / 28 light vehicles, not one more.
* `art14_filter_effect`: with filters on every vehicle a fleet aged on average 15 years passes.
* `art17A_empty_entry_stricter`: an empty-entry cabotage plan admitted under n.º 2 is admitted under n.º 1's windows.
* `art12_cure_at_most_two_years`, `art34_max_two_years`.

## Notes (not findings)
* 25 n.º 1 a)–b) join the natural/legal frames with "e" instead of "ou"; the "consoante" clause makes it harmless.
* 25 n.º 2 b) "contrato para utilização do veículo entre a empresa titular do alvará e um terceiro", read in full
  literalness, would also catch a vehicle the company itself rents without driver from a third party, which art. 14
  n.º 1 expressly allows; read as the titular giving the use to a third party (the heading: "entidade diversa").
* 23 n.º 1 has a natural-person frame although art. 3 n.º 1 licenses only companies and cooperatives: it applies to
  the unlicensed natural person, which is consistent.
* 7 n.º 6 says "por período superior a cinco" (word "anos" missing); a slip.

## Left out
Article 2 definitions (read through `Bool` inputs), the annexes, the registration duty of 3 n.º 4 (no condition),
the immobilisation and escort powers of 31 n.º 3 beyond their 25 % trigger.
-/

namespace Law.Acts.DL_257_2007.P013

open Law

/-- Add whole years to a date (29 February is not normalised). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Article 1 — scope -/

/-- A transport operation as seen by art. 1. -/
structure Operation where
  grossWeightKg : Nat
  agriculturalTractorTrailer : Bool   -- n.º 2 a)
  postalService : Bool                -- n.º 2 b)
  permanentEquipmentVehicle : Bool    -- n.º 2 c)
deriving Repr, DecidableEq

/-- Source: DL 257/2007 [decreto] art. 1 n.º 1 (vigor 1900-01-01). The diploma applies to road freight by vehicles or
combinations with gross weight ≥ 2 500 kg. -/
def inScope (o : Operation) : Bool := decide (o.grossWeightKg ≥ 2500)

/-- Source: DL 257/2007 [decreto] art. 1 n.º 2 (vigor 1900-01-01). The licensing regime applies unless one of the
exclusions a)–c) holds. -/
def licensingRegimeApplies (o : Operation) : Bool :=
  inScope o && !(o.agriculturalTractorTrailer || o.postalService || o.permanentEquipmentVehicle)

/-! ## Article 3 — licensing of the activity -/

inductive EntityKind | sociedadeComercial | cooperativa | pessoaSingular | outra
deriving Repr, DecidableEq

/-- Source: DL 257/2007 [decreto] art. 3 n.º 1 (vigor 2009-06-06). For-hire freight (national or international) with
vehicles ≥ 2 500 kg may be carried on only by commercial companies or cooperatives licensed by the IMTT. -/
def mayOperateForHire (k : EntityKind) (licensed : Bool) (grossWeightKg : Nat) : Bool :=
  if grossWeightKg ≥ 2500 then
    (match k with | .sociedadeComercial | .cooperativa => true | _ => false) && licensed
  else true

/-- Source: DL 257/2007 [decreto] art. 3 n.º 2 (vigor 2009-06-06). The alvará / Community licence is
non-transferable, issued for at most five years and renewable for an equal period on proof that the access and
exercise requirements are maintained: returns the new term, or `none`. -/
def renewalTerm (termYears : Nat) (requirementsMaintained : Bool) : Option Nat :=
  if requirementsMaintained && decide (termYears ≤ 5) then some termYears else none

/-- Source: DL 257/2007 [decreto] art. 3 n.º 2 (vigor 2009-06-06). The licence is "intransmissível": valid only in
the hands of the company it was issued to. -/
def licenceHeldValidly (issuedTo holder : Nat) : Bool := issuedTo == holder

/-- Source: DL 257/2007 [decreto] art. 3 n.º 3 (vigor 2009-06-06). A light-vehicles-only licence must say so on
the alvará. -/
def alvaraMarkingOk (lightOnly specifiedOnAlvara : Bool) : Bool := !lightOnly || specifiedOnAlvara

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

/-- An administrator, director or manager. -/
structure Manager where
  otherLegalImpediment : Bool        -- n.º 1 "impedimentos legais, nomeadamente"
  commerceBan : Bool                 -- n.º 2 a)
  convictions : List Conviction      -- n.º 2 b)
  securityMeasureInterdiction : Bool -- n.º 2 c)
  drivingTimesOrSafetyWithBan : Bool -- n.º 2 d)
  labourEnvOrLiabilityWithBan : Bool -- n.º 2 e)
  interdictions : List Interdiction  -- n.º 3
deriving Repr

/-- Source: DL 257/2007 [decreto] art. 5 n.º 2 b) (vigor 1900-01-01). Final conviction to effective prison of at
least 2 years for a crime against property, drug trafficking, money laundering or tax/customs fraud. -/
def disqualifyingConviction (c : Conviction) : Bool :=
  c.final && c.effective && decide (c.prisonMonths ≥ 24) && c.kind != .outro

/-- Source: DL 257/2007 [decreto] art. 5 n.º 3 (vigor 1900-01-01). A manager in office at the date of the
infraction loses idoneidade during the interdiction period fixed in the decision. -/
def underInterdiction (m : Manager) (t : Date) : Bool :=
  m.interdictions.any fun i => i.inOfficeAtInfraction && decide (i.start ≤ t) && decide (t ≤ i.stop)

/-- Source: DL 257/2007 [decreto] art. 5 n.ºs 1-3 (vigor 1900-01-01). Idoneidade of a manager at date `t`. -/
def idoneo (m : Manager) (t : Date) : Bool :=
  !m.otherLegalImpediment && !m.commerceBan && !(m.convictions.any disqualifyingConviction) &&
  !m.securityMeasureInterdiction && !m.drivingTimesOrSafetyWithBan && !m.labourEnvOrLiabilityWithBan &&
  !underInterdiction m t

/-- Source: DL 257/2007 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The company meets idoneidade when all its
administrators, directors and managers do. -/
def companyIdonea (ms : List Manager) (t : Date) : Bool := ms.all (idoneo · t)

/-- A prison term under 2 years never disqualifies, whatever the crime, even if effective and final. -/
theorem art5_below_two_years (k : CrimeKind) (n : Nat) (h : n < 24) (e f : Bool) :
    disqualifyingConviction ⟨k, n, e, f⟩ = false := by
  have : decide (n ≥ 24) = false := by simp; omega
  simp [disqualifyingConviction, this]

/-! ## Article 6 — professional capacity -/

/-- Source: DL 257/2007 [decreto] art. 6 n.ºs 1-2 (vigor 1900-01-01). The person filling professional capacity:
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

/-- Source: DL 257/2007 [decreto] art. 6 n.º 3 (vigor 1900-01-01). One person may fill professional capacity for
several companies only if at least 50 % of the capital of each belongs to the same partner (natural or legal). -/
def multiCompanyOk (cs : List Company) : Bool :=
  match cs with
  | [] | [_] => true
  | c :: _ => c.holdings.any fun (p, _) => cs.all fun d => decide (100 * held d p ≥ 50 * d.capital)

/-- Exactly 50 % suffices ("pelo menos 50 %"). -/
example : multiCompanyOk [⟨100, [(1, 50), (2, 50)]⟩, ⟨200, [(1, 100), (3, 100)]⟩] = true := by decide
/-- Two companies without a common partner cannot share the person. -/
example : multiCompanyOk [⟨100, [(1, 100)]⟩, ⟨100, [(2, 100)]⟩] = false := by decide

/-! ## Article 7 — certificate of professional capacity -/

/-- A candidate for the certificate. -/
structure Candidate where
  attendedTraining : Bool
  passedExam : Bool             -- exam under anexo II on the subjects of anexo I
  managementYears : Nat         -- practical management experience in a licensed freight company
  passedSpecificExam : Bool     -- "exame específico de controlo"
  euCertificate : Bool          -- certificate issued in another EU Member State (n.º 4)
deriving Repr, DecidableEq

/-- Source: DL 257/2007 [decreto] art. 7 n.º 1 (vigor 2009-06-06). Route a): training + exam; route b): at least
five years of management experience + specific exam. Source: DL 257/2007 [decreto] art. 7 n.º 4 (vigor 2009-06-06).
Certificates of other EU Member States are recognised. -/
def certificateEligible (c : Candidate) : Bool :=
  (c.attendedTraining && c.passedExam) || (decide (c.managementYears ≥ 5) && c.passedSpecificExam) ||
  c.euCertificate

/-- Source: DL 257/2007 [decreto] art. 7 n.ºs 2-3 (vigor 2009-06-06). Subjects still to be examined: anexo I
subjects not covered by a higher-education / recognised course (n.º 2) nor common to a DL 3/2001 certificate held
(n.º 3); the exemption is a power ("podem ser dispensadas"), so `exemptionGranted`. -/
def subjectsToExamine (annex covered commonWithOldCert : List Nat) (exemptionGranted : Bool) : List Nat :=
  if exemptionGranted then annex.filter (fun s => !(covered.contains s) && !(commonWithOldCert.contains s))
  else annex

/-- Source: DL 257/2007 [decreto] art. 7 n.ºs 5-6 (vigor 2009-06-06). Beyond five years the certificate stays valid
only with good professional practice (infractions and training, on conditions set by portaria). -/
def certificateValid (ageYears : Nat) (goodPractice : Bool) : Bool := decide (ageYears ≤ 5) || goodPractice

/-- Four years of management experience never qualify under route b). -/
theorem art7_four_years_insufficient (t s : Bool) :
    certificateEligible ⟨t, false, 4, s, false⟩ = false := by
  cases t <;> cases s <;> decide

/-! ## Article 9 — financial capacity -/

/-- Source: DL 257/2007 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Minimum share capital (cents) to start:
125 000 €, or 50 000 € when operating exclusively with light vehicles. -/
def minStartCapital (lightOnly : Bool) : Nat := if lightOnly then 5000000 else 12500000

/-- Source: DL 257/2007 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Minimum capital and reserves (cents) during the
activity for `h` heavy and `l` light licensed vehicles: 9 000 € for the first and 5 000 € / 1 500 € per further
heavy / light vehicle. -/
def minRunningCapital (h l : Nat) : Nat :=
  if h ≥ 1 then 900000 + 500000 * (h - 1) + 150000 * l
  else if l ≥ 1 then 900000 + 150000 * (l - 1)
  else 0

inductive CapitalProof | registerCertificateAndIrcBalance | bankGuarantee | other
deriving Repr, DecidableEq

/-- Source: DL 257/2007 [decreto] art. 9 n.ºs 4-5 (vigor 1900-01-01). Proof: commercial register certificate (paper
or permanent-certificate access code) with the last IRC balance, or a bank guarantee. -/
def proofAdmissible : CapitalProof → Bool
  | .registerCertificateAndIrcBalance | .bankGuarantee => true
  | .other => false

/-- Source: DL 257/2007 [decreto] art. 9 n.ºs 1-3 (vigor 1900-01-01). Financial capacity at the start (share
capital) and during the activity (capital and reserves). -/
def financialCapacity (starting : Bool) (lightOnly : Bool) (amount h l : Nat) : Bool :=
  if starting then decide (amount ≥ minStartCapital lightOnly) else decide (amount ≥ minRunningCapital h l)

/-- The 125 000 € start-up capital covers the running requirement of a heavy-only fleet of up to 24 vehicles. -/
theorem art9_startup_covers_heavy (h : Nat) (hh : h ≥ 1) :
    minRunningCapital h 0 ≤ minStartCapital false ↔ h ≤ 24 := by
  simp only [minRunningCapital, minStartCapital, if_pos hh, Bool.false_eq_true, ↓reduceIte]; omega

/-- The 50 000 € light-only start-up capital covers up to 28 light vehicles. -/
theorem art9_startup_covers_light (l : Nat) (hl : l ≥ 1) :
    minRunningCapital 0 l ≤ minStartCapital true ↔ l ≤ 28 := by
  simp only [minRunningCapital, minStartCapital, if_neg (show ¬ 0 ≥ 1 by omega), if_pos hl, ↓reduceIte]; omega

/-- The running requirement grows with each vehicle added. -/
theorem art9_mono (h l : Nat) :
    minRunningCapital h l < minRunningCapital (h + 1) l ∧ minRunningCapital h l < minRunningCapital h (l + 1) := by
  unfold minRunningCapital
  by_cases hh : h ≥ 1
  · simp only [if_pos hh, if_pos (show h + 1 ≥ 1 by omega)]; omega
  · have : h = 0 := by omega
    subst this
    by_cases hl : l ≥ 1
    · simp [hl]; omega
    · have : l = 0 := by omega
      subst this; decide

/-! ## Articles 11, 12, 13 — duties, cure periods, renewal and lapse -/

/-- Source: DL 257/2007 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Requirements are verified permanently: the
company must prove them whenever asked. Source: DL 257/2007 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Changes to
the articles of association, management or seat must be reported to the IMTT within 30 days of their occurrence. -/
def communicationOnTime (occurred reported : Date) : Bool := decide (reported ≤ occurred.addDays 30)

/-- Source: DL 257/2007 [decreto] art. 12 n.ºs 1-2 (vigor 1900-01-01). Deadline to cure a supervening lack of
idoneidade, professional or financial capacity: one year; for financial capacity, one more year if the economic
situation justifies it, a financial plan is presented and the extension is granted. -/
def cureDeadline (occurred : Date) (financial justified planPresented granted : Bool) : Date :=
  if financial && justified && planPresented && granted then addYears occurred 2 else addYears occurred 1

theorem art12_cure_at_most_two_years (o : Date) (f j p g : Bool) :
    cureDeadline o f j p g = addYears o 1 ∨ cureDeadline o f j p g = addYears o 2 := by
  unfold cureDeadline; split <;> simp

/-- Only financial capacity can get the second year. -/
theorem art12_second_year_only_financial (o : Date) (j p g : Bool) :
    cureDeadline o false j p g = addYears o 1 := by simp [cureDeadline]

/-- Source: DL 257/2007 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Renewal must be requested at least 60 days
before the alvará / Community licence expires. -/
def renewalRequestOnTime (request expiry : Date) : Bool := decide (request.addDays 60 ≤ expiry)

/-- Source: DL 257/2007 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The licence lapses (a) when the art. 12 cure
deadline passes without cure, or (b) when no vehicle is licensed within one year of the issue. -/
def alvaraLapsed (t : Date) (cureDeadline? : Option Date) (cured : Bool) (issued : Date)
    (firstVehicleLicensed : Option Date) : Bool :=
  (match cureDeadline? with
   | some dl => !cured && decide (dl < t)
   | none => false) ||
  (decide (addYears issued 1 < t) &&
    match firstVehicleLicensed with
    | some v => decide (addYears issued 1 < v)
    | none => true)

/-- Source: DL 257/2007 [decreto] art. 13 n.º 3 (vigor 1900-01-01) and art. 14 n.º 4 (vigor 2009-06-06). A vehicle
licence (or certified copy of the Community licence) lapses with the alvará, and on transfer of ownership or
possession of the vehicle. -/
def vehicleLicenceValid (alvaraValid transferred : Bool) : Bool := alvaraValid && !transferred

/-! ## Article 14 — vehicle licences -/

/-- A vehicle of the fleet. -/
structure Vehicle where
  grossWeightKg : Nat
  ageYears : Nat           -- completed years since first registration
  particleFilter : Bool    -- approved filter, verified at periodic inspection (n.ºs 5-6)
deriving Repr, DecidableEq

/-- Source: DL 257/2007 [decreto] art. 14 n.ºs 3, 5, 6 (vigor 2009-06-06). Age counted for the fleet average:
an approved and verified particle filter reduces it by 5 years. -/
def countedAge (v : Vehicle) : Nat := if v.particleFilter then v.ageYears - 5 else v.ageYears

/-- Sum of the counted ages. -/
def sumAges (fleet : List Vehicle) : Nat := (fleet.map countedAge).foldl (· + ·) 0

/-- Sum of the gross weights. -/
def sumWeights (fleet : List Vehicle) : Nat := (fleet.map (·.grossWeightKg)).foldl (· + ·) 0

/-- Source: DL 257/2007 [decreto] art. 14 n.º 3 (vigor 2009-06-06). The average age of the fleet (with the vehicle
being licensed) must not exceed 10 years. -/
def fleetAgeOk (fleet : List Vehicle) : Bool := decide (sumAges fleet ≤ 10 * fleet.length)

/-- Source: DL 257/2007 [decreto] art. 14 n.º 2 (vigor 2009-06-06). Until the gross weights of the company's vehicles
exceed 40 t (10 t light-only), vehicles licensed after the alvará must be new (at most one year since first
registration). -/
def newVehicleRuleOk (licensedFleet : List Vehicle) (lightOnly : Bool) (v : Vehicle) : Bool :=
  let limit := if lightOnly then 10000 else 40000
  decide (sumWeights licensedFleet > limit) || decide (v.ageYears ≤ 1)

/-- Source: DL 257/2007 [decreto] art. 14 n.ºs 1-3 (vigor 2009-06-06). A for-hire vehicle (owned, leased or rented
without driver) gets its IMTT licence if both conditions hold. -/
def vehicleLicenceIssuable (licensedFleet : List Vehicle) (lightOnly : Bool) (v : Vehicle) : Bool :=
  newVehicleRuleOk licensedFleet lightOnly v && fleetAgeOk (v :: licensedFleet)

/-- With filters on every vehicle, a fleet of 15-year-old vehicles passes the 10-year average. -/
theorem art14_filter_effect (n : Nat) :
    fleetAgeOk (List.replicate (n + 1) ⟨40000, 15, true⟩) = true := by
  have h : ∀ k acc, (List.map countedAge (List.replicate k (⟨40000, 15, true⟩ : Vehicle))).foldl (· + ·) acc
      = acc + 10 * k := by
    intro k; induction k with
    | zero => intro acc; simp
    | succ k ih => intro acc; simp only [List.replicate_succ, List.map_cons, List.foldl_cons]; rw [ih]
                   simp [countedAge]; omega
  simp only [fleetAgeOk, sumAges, h, List.length_replicate]; simp

/-- Without filters, the same fleet fails. -/
example : fleetAgeOk (List.replicate 3 ⟨40000, 15, false⟩) = false := by decide

/-! ## Article 17-A — cabotage by EU / EEA carriers -/

/-- A cabotage plan following an international transport. -/
structure Cabotage where
  afterIntlSameVehicle : Bool   -- same vehicle, or tractor of the same combination
  unloading : Date              -- unloading of the international transport
  emptyEntry : Option Date      -- entry into Portugal empty, if so
  operations : List Date        -- dates of the cabotage operations
  proofOnBoard : Bool           -- n.º 3: CMR consignment note, guia or equivalent
deriving Repr

/-- Source: DL 257/2007 [decreto] art. 17-A n.º 1 (vigor 2009-06-06). At most three operations, within seven days of
the unloading, after an international transport with the same vehicle. -/
def cabotageN1 (c : Cabotage) : Bool :=
  c.afterIntlSameVehicle && decide (c.operations.length ≤ 3) &&
  c.operations.all fun d => decide (c.unloading ≤ d) && decide (d ≤ c.unloading.addDays 7)

/-- Source: DL 257/2007 [decreto] art. 17-A n.ºs 2-3 (vigor 2009-06-06). After an empty entry, each operation must
also fall within three days of the entry; proof of the preceding international transport must be on board. -/
def cabotageAllowed (c : Cabotage) : Bool :=
  cabotageN1 c && c.proofOnBoard &&
  match c.emptyEntry with
  | none => true
  | some e => c.operations.all fun d => decide (e ≤ d) && decide (d ≤ e.addDays 3)

theorem art17A_empty_entry_stricter (c : Cabotage) (h : cabotageAllowed c = true) : cabotageN1 c = true := by
  unfold cabotageAllowed at h; simp only [Bool.and_eq_true] at h; exact h.1.1

/-- A fourth operation is never allowed, even inside the windows. -/
theorem art17A_four_ops (c : Cabotage) (h : c.operations.length = 4) : cabotageAllowed c = false := by
  simp [cabotageAllowed, cabotageN1, h]

/-! ## Articles 23–32 — coima frames -/

/-- A coima frame in cents. -/
structure Frame where
  lo : Nat
  hi : Nat
deriving Repr, DecidableEq

/-- Source: DL 257/2007 [decreto] art. 23 n.ºs 1-2 (vigor 1900-01-01). Transport by an entity without the alvará
(including international/cabotage without the certified copy of the Community licence): 1 250–3 740 € natural,
5 000–15 000 € legal person. -/
def art23 (legal : Bool) : Frame := if legal then ⟨500000, 1500000⟩ else ⟨125000, 374000⟩

/-- Source: DL 257/2007 [decreto] art. 23-A (vigor 2009-06-06). Cabotage in breach of art. 17-A: 1 250–3 740 €. -/
def art23A : Frame := ⟨125000, 374000⟩

/-- Source: DL 257/2007 [decreto] art. 24 (vigor 1900-01-01). Third-country driver without the driver attestation:
750–2 250 €. -/
def art24 : Frame := ⟨75000, 225000⟩

/-- Source: DL 257/2007 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Transport by an entity other than the holder:
a) the holder 1 250–3 740 € / 5 000–15 000 €; b) the carrier 500–1 500 € / 1 500–4 500 €. -/
def art25 (holder legal : Bool) : Frame :=
  match holder, legal with
  | true, false => ⟨125000, 374000⟩
  | true, true => ⟨500000, 1500000⟩
  | false, false => ⟨50000, 150000⟩
  | false, true => ⟨150000, 450000⟩

/-- Source: DL 257/2007 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Deemed by another entity: invoicing or receipt
as a liberal profession, or a contract between the holder and a third party for the use of the vehicle. -/
def deemedOtherEntity (liberalInvoice useContractWithThirdParty : Bool) : Bool :=
  liberalInvoice || useContractWithThirdParty

/-- Source: DL 257/2007 [decreto] art. 26 (vigor 1900-01-01). Failure to report under art. 11 n.º 2: 250–750 €. -/
def art26 : Frame := ⟨25000, 75000⟩

/-- Source: DL 257/2007 [decreto] art. 27 (vigor 1900-01-01). Transport with a vehicle without the art. 14 licence:
750–2 250 €. -/
def art27 : Frame := ⟨75000, 225000⟩

/-- Source: DL 257/2007 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Transport without the art. 15 distintivos, or
with them on an unlicensed vehicle: 100–300 €. -/
def art28n1 : Frame := ⟨10000, 30000⟩

/-- Source: DL 257/2007 [decreto] art. 28 n.º 2 (vigor 1900-01-01). Displaying for-hire distintivos on a vehicle not
licensed for it: 1 250–3 740 €. -/
def art28n2 : Frame := ⟨125000, 374000⟩

/-- Facts relevant to art. 28. -/
structure DistintivoFacts where
  transporting : Bool
  vehicleLicensed : Bool
  displaysDistintivos : Bool
deriving Repr, DecidableEq

/-- Source: DL 257/2007 [decreto] art. 28 n.º 1 (vigor 1900-01-01). Conduct of n.º 1. -/
def art28n1Applies (f : DistintivoFacts) : Bool :=
  f.transporting && ((f.vehicleLicensed && !f.displaysDistintivos) || (!f.vehicleLicensed && f.displaysDistintivos))

/-- Source: DL 257/2007 [decreto] art. 28 n.º 2 (vigor 1900-01-01). Conduct of n.º 2. -/
def art28n2Applies (f : DistintivoFacts) : Bool := !f.vehicleLicensed && f.displaysDistintivos

/-- With each paragraph taken by its words alone, a transport with distintivos on an unlicensed
vehicle falls under both, and the n.º 1 maximum (300 €) is below the n.º 2 minimum (1 250 €). A
conflict only if the two describe the same fact. -/
theorem art28_disjoint_frames_if_same_facts :
    ∃ f, art28n1Applies f = true ∧ art28n2Applies f = true ∧ art28n1.hi < art28n2.lo :=
  ⟨⟨true, false, true⟩, by decide⟩

/-- Every n.º 1 case on an unlicensed vehicle is also an n.º 2 case. -/
theorem art28_n1_unlicensed_within_n2 (f : DistintivoFacts) (h : art28n1Applies f = true)
    (hv : f.vehicleLicensed = false) : art28n2Applies f = true := by
  cases f; simp_all [art28n1Applies, art28n2Applies]

/-- Source: DL 257/2007 [decreto] art. 29 n.ºs 1-2 (vigor 2009-06-06). Exceptional transport (art. 16) without
authorisation: 1 250–3 740 € / 3 500–10 500 €; international or cabotage without the art. 17 authorisations:
1 250–3 740 €. -/
def art29 (exceptional legal : Bool) : Frame :=
  if exceptional && legal then ⟨350000, 1050000⟩ else ⟨125000, 374000⟩

/-- Source: DL 257/2007 [decreto] art. 30 n.ºs 1-2 (vigor 1900-01-01). No transport guia: 250–750 €; guia filled in
incorrectly or incompletely (by whoever must fill it, sender or carrier): 100–300 €. -/
def art30 (missing : Bool) : Frame := if missing then ⟨25000, 75000⟩ else ⟨10000, 30000⟩

/-- Source: DL 257/2007 [decreto] art. 31 n.ºs 1-2 (vigor 1900-01-01). Overload: 500–1 500 €; when the excess is at
least 25 % of the gross weight, 1 250–3 740 €. -/
def art31Frame (excessKg grossWeightKg : Nat) : Frame :=
  if 100 * excessKg ≥ 25 * grossWeightKg then ⟨125000, 374000⟩ else ⟨50000, 150000⟩

/-- Source: DL 257/2007 [decreto] art. 31 n.º 3 (vigor 1900-01-01). Immobilisation until transfer of the excess load
may be ordered only for the n.º 2 (≥ 25 %) infraction. -/
def art31ImmobilisationAvailable (excessKg grossWeightKg : Nat) : Bool := decide (100 * excessKg ≥ 25 * grossWeightKg)

/-- Who answers for overload (art. 31 n.º 4) or, by default, the carrier (art. 33 read for context). -/
inductive Liable | carrier | senderAndCarrier | senderOnly
deriving Repr, DecidableEq

/-- Source: DL 257/2007 [decreto] art. 31 n.º 4 (vigor 1900-01-01). In full-load transport overload is imputed to
sender and carrier jointly, unless the sender (agents, loader) has weighing equipment at the loading place or the
packages have a predefined unit weight, in which case only the sender answers. -/
def art31Liable (fullLoad weighingAtLoading predefinedUnitWeight : Bool) : Liable :=
  if !fullLoad then .carrier
  else if weighingAtLoading || predefinedUnitWeight then .senderOnly
  else .senderAndCarrier

/-- Source: DL 257/2007 [decreto] art. 31 n.º 5 (vigor 1900-01-01). A driver refusing to take the vehicle to a scale
within 5 km of the inspection is punished with the n.º 2 frame. -/
def art31RefusalFrame (scaleDistanceM : Nat) (refused : Bool) : Option Frame :=
  if refused && scaleDistanceM ≤ 5000 then some ⟨125000, 374000⟩ else none

theorem art31_cliff (g : Nat) (hg : g ≥ 4) :
    (art31Frame (g / 4 - 1) g).lo + 75000 = (art31Frame ((g + 3) / 4) g).lo := by
  have h1 : ¬ 100 * (g / 4 - 1) ≥ 25 * g := by omega
  have h2 : 100 * ((g + 3) / 4) ≥ 25 * g := by omega
  simp only [art31Frame, if_neg h1, if_pos h2]

theorem art31_frames_overlap : (art31Frame 25 100).lo < (art31Frame 24 100).hi := by decide

/-- Source: DL 257/2007 [decreto] art. 32 (vigor 1900-01-01). Failure to show the art. 20 documents: the frame of the
case, unless the document is presented within eight days to the indicated authority, then 50–150 €. -/
def art32Frame (caseFrame : Frame) (presentedWithinDays : Option Nat) : Frame :=
  match presentedWithinDays with
  | some d => if d ≤ 8 then ⟨5000, 15000⟩ else caseFrame
  | none => caseFrame

/-- All frames for natural persons. -/
def naturalFrames : List Frame :=
  [art23 false, art23A, art24, art25 true false, art25 false false, art26, art27, art28n1, art28n2,
   art29 true false, art29 false false, art30 true, art30 false, art31Frame 0 1, art31Frame 1 1, ⟨5000, 15000⟩]

/-- All frames for legal persons. -/
def legalFrames : List Frame :=
  naturalFrames ++ [art23 true, art25 true true, art25 false true, art29 true true]

theorem natural_maxima_within_rgco : naturalFrames.all (·.hi ≤ Law.Coimas.rgcoMaxNat) = true := by decide
theorem legal_maxima_within_rgco : legalFrames.all (·.hi ≤ Law.Coimas.rgcoMaxLeg) = true := by decide
theorem frames_well_formed : legalFrames.all (fun f => f.lo ≤ f.hi) = true := by decide

/-! ## Article 34 — accessory sanctions -/

/-- Source: DL 257/2007 [decreto] art. 34 n.º 1 (vigor 1900-01-01). With a coima under art. 31 n.º 2, suspension of
the vehicle licence (for-hire) or seizure of the registration certificate (own account) may be decreed if the carrier
has at least three final infractions of the same nature in the two years before the infraction being decided. -/
def art34n1Available (t : Date) (priorFinalSameNature : List Date) : Bool :=
  decide ((priorFinalSameNature.filter fun d => decide (d < t) && decide (t ≤ addYears d 2)).length ≥ 3)

/-- Source: DL 257/2007 [decreto] art. 34 n.º 2 (vigor 1900-01-01). With a coima under art. 25 n.º 1 a), interdiction
of the activity may be decreed if there was a prior conviction for the same infraction. -/
def art34n2Available (priorConvictionSame : Bool) : Bool := priorConvictionSame

/-- Source: DL 257/2007 [decreto] art. 34 n.ºs 3-5 (vigor 1900-01-01). Accessory sanctions last at most two years;
interdiction entails suspension and deposit of all the company's licences at the IMTT; licences or registration
certificates stay deposited during an n.º 1 sanction. -/
def accessoryDurationOk (months : Nat) : Bool := decide (months ≤ 24)

theorem art34_max_two_years (m : Nat) : accessoryDurationOk m = true ↔ m ≤ 24 := by simp [accessoryDurationOk]

/-- Two prior infractions are never enough. -/
theorem art34_two_priors (t a b : Date) : art34n1Available t [a, b] = false := by
  simp only [art34n1Available, decide_eq_false_iff_not]
  have := List.length_filter_le (fun d => decide (d < t) && decide (t ≤ addYears d 2)) [a, b]
  simp at this ⊢; omega

/-! ## Article 35 — offenders not domiciled in Portugal -/

/-- Source: DL 257/2007 [decreto] art. 35 n.ºs 1-2 (vigor 1900-01-01). A non-domiciled offender who does not pay
voluntarily on the spot must deposit the maximum of the applicable frame (guarantee for coima and costs). -/
def depositDue (domiciledInPT paysVoluntarily : Bool) (f : Frame) : Nat :=
  if !domiciledInPT && !paysVoluntarily then f.hi else 0

inductive Seizure | none | documents | vehicle
deriving Repr, DecidableEq

/-- Source: DL 257/2007 [decreto] art. 35 n.ºs 3-6 (vigor 1900-01-01). If the offender wants to pay or deposit but
cannot on the spot, the vehicle documents are seized (substitute guias valid to the first working day after the
infraction); failing payment or deposit, the vehicle is seized until payment, deposit or acquittal, and answers as
the deposit would. -/
def seizure (domiciledInPT paidOrDeposited declaresIntent : Bool) : Seizure :=
  if domiciledInPT || paidOrDeposited then .none
  else if declaresIntent then .documents
  else .vehicle

/-- Source: DL 257/2007 [decreto] art. 35 n.º 4 (vigor 1900-01-01). Substitute guias are valid until the first
working day after the day of the infraction (searched within 14 days; `isWorkingDay` is a parameter). -/
def substituteGuideExpiry (infraction : Date) (isWorkingDay : Date → Bool) : Option Date :=
  ((List.range 14).map (fun k => infraction.addDays (k + 1))).find? isWorkingDay

/-- The deposit for the heaviest legal-person frame (art. 23) is 15 000 €. -/
example : depositDue false false (art23 true) = 1500000 := by decide

end Law.Acts.DL_257_2007.P013
