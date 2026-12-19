import Law.Common

/-!
# DL 291/2007 (seguro obrigatório de responsabilidade civil automóvel), arts. 77-95 (selection)

## Articles formalized
* 77: data the Instituto de Seguros de Portugal (ISP) gives the injured party: insurer data within seven years of the
  accident (n.º 1), owner/driver data on legitimate interest (n.º 2), the responsible or guaranteeing entity for
  exempt vehicles (n.ºs 4-5).
* 80: circulation only with insurance (n.º 1); the insurer's 30-day communication to the IMT (n.ºs 2-3); the 15-day
  notice to deliver the documents, cancellation of the registration, seizure (n.ºs 4-6); licences and dealer delivery
  conditioned on insurance (n.ºs 7-8).
* 81: conditions for checking vehicles based in another Member State (n.º 2), retention limits of personal data
  (n.ºs 4-5), sharing (n.º 6).
* 85 n.º 3: coima for not delivering the documents (500-2500 € / 250-1250 €) and its exception.
* 86: coima frames (3000-44 890 € / 750-24 940 €), the provisions each covers, negligence halving.
* 88: 60 % / 40 % split of the coimas.
* 89 n.ºs 1-2: which coimas are published and what the publication contains.
* 93: three-year deadline of the impact report.
* 95: entry into force 60 days after publication (DR 2007-08-21).

## Modelling choices and readings
* Money in integer cents; rates in milli-percent (`Law.Common`). Day deadlines are counted as calendar days from
  the trigger date with `Date.addDays` (the statute does not say how; no suspension rule is stated in these
  articles). "Prazo de sete anos" / "três anos" are counted to the same calendar day of the target year.
* Judgment facts ("interesse legítimo", "não discriminatória, necessária e proporcional", "equivalência das
  respetivas garantias") are `Bool` inputs.
* 77 n.º 2 has no time limit in its own words; the seven-year window of n.º 1 is read as not applying to it
  (`ownerData_not_time_limited` shows the consequence; a reader applying the window to n.º 2 too would differ).
* 80 n.º 6: "cancelamento da matrícula por falta de cumprimento da obrigação referida no n.º 4" is read as:
  the registration is cancelled (no proof under n.º 5) and the documents were not delivered.
* 85 n.º 3 vs 80 n.º 5: the coima exception (proof of alienation or valid insurance) and the cancellation exception
  (proof of insurance or that the vehicle is not destined to circulate) differ; `art85_vs_art80_exceptions` gives
  the two divergent cases. Whether the coima still applies to an owner who proved non-circulation depends on how
  "para os efeitos do n.º 4 do artigo 80.º" is read, so it is not claimed as a finding.
* 86 n.º 1 applies only "quando não exista sanção civil aplicável" (a `Bool`).
* 93: the three-year deadline is attached to the impact report; whether it also governs the second report
  (exempt-vehicle accidents) is syntactically open, so `reportDeadline` takes a flag.
* 95: entry into force = publication date + 60 calendar days.

## Findings
None.

## Left out
* 77 n.º 3 (how ISP gathers the data), 81 n.ºs 1 and 3 (references to the Código da Estrada and the GDPR),
  85 n.º 1 (reference to the Código da Estrada), 89 n.º 3 (website).
-/

namespace Law.Acts.DL_291_2007.P014

open Law

/-- Same calendar day `k` years later (Feb 29 maps to a non-existent date that still orders correctly). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 77 -/

/-- Exemption of the vehicle that caused the accident. -/
inductive Exemption | none | byPerson | byVehicle
  deriving DecidableEq, Repr

/-- What ISP must give the injured party. -/
structure Disclosure where
  insurerData : Bool         -- n.º 1: insurer, policy number, claims representative
  ownerData : Bool           -- n.º 2: owner, habitual driver or registered person
  responsibleEntity : Bool   -- n.º 4: entity responsible for compensation
  guarantorEntity : Bool     -- n.º 5: entity covering the vehicle where habitually based
  deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 77 n.º 1 (vigor 1900-01-01). The insurer data may be requested within seven years after the accident. -/
def withinSevenYears (accident request : Date) : Bool :=
  decide (accident ≤ request) && decide (request ≤ plusYears accident 7)

/-- Source: DL 291/2007 [corpo] art. 77 n.ºs 1, 2, 4, 5 (vigor 1900-01-01). Information ISP gives the injured party on a request made on `request`. -/
def disclosure (accident request : Date) (ex : Exemption) (legitimateInterest : Bool) : Disclosure :=
  { insurerData := withinSevenYears accident request && ex == .none
    ownerData := legitimateInterest
    responsibleEntity := ex == .byPerson
    guarantorEntity := ex == .byVehicle }

/-- On a non-exempt vehicle the insurer data stops at the 7-year anniversary: available on that day, not the day after. -/
theorem sevenYear_cliff :
    (disclosure ⟨2020, 3, 10⟩ ⟨2027, 3, 10⟩ .none false).insurerData = true ∧
    (disclosure ⟨2020, 3, 10⟩ ⟨2027, 3, 11⟩ .none false).insurerData = false := by decide

/-- Under the reading that n.º 2 is not time-limited, owner data remains available after the 7 years (while insurer data does not). -/
theorem ownerData_not_time_limited (a r : Date) (ex : Exemption) (h : withinSevenYears a r = false) :
    (disclosure a r ex true).ownerData = true ∧ (disclosure a r ex true).insurerData = false := by
  simp [disclosure, h]

/-- At most one of n.ºs 1, 4, 5 applies to a given vehicle. -/
theorem exempt_branches_exclusive (a r : Date) (ex : Exemption) (li : Bool) :
    let d := disclosure a r ex li
    ¬ (d.insurerData = true ∧ d.responsibleEntity = true) ∧
    ¬ (d.insurerData = true ∧ d.guarantorEntity = true) ∧
    ¬ (d.responsibleEntity = true ∧ d.guarantorEntity = true) := by
  cases ex <;> simp [disclosure]

/-! ## Art. 80 -/

/-- Source: DL 291/2007 [corpo] art. 80 n.º 1 (vigor 1900-01-01). A motor vehicle or trailer may circulate in national territory only if the insurance obligation is met. -/
def mayCirculate (insured : Bool) : Bool := insured

/-- Reason the insurance contract ended. -/
inductive Cessation | nonPayment | alienation | other
  deriving DecidableEq, Repr

/-- The insurer's communication to the IMT. -/
structure ImtNotice where
  required : Bool
  deadline : Date
  previousOwner : Bool   -- n.º 3: identification of the previous owner
  deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 80 n.ºs 2-3 (vigor 1900-01-01). Non-renewal or cessation for a reason other than non-payment: communication within 30 days of the start of effects; on alienation with the obliged person unknown, also the previous owner. -/
def imtNotice (reason : Cessation) (effectsStart : Date) (obligedKnown : Bool) : ImtNotice :=
  let req := reason != .nonPayment
  { required := req
    deadline := effectsStart.addDays 30
    previousOwner := req && reason == .alienation && !obligedKnown }

/-- Source: DL 291/2007 [corpo] art. 80 n.º 4 (vigor 1900-01-01). Deadline to deliver the registration documents: 15 days from the IMT notification. -/
def documentsDeadline (notified : Date) : Date := notified.addDays 15

/-- Source: DL 291/2007 [corpo] art. 80 n.º 5 (vigor 1900-01-01). The registration is cancelled unless, within the 15 days, proof is made of a new insurance contract or that the vehicle is not destined to circulate. -/
def registrationCancelled (proofInsurance proofNotCirculating : Bool) : Bool :=
  !(proofInsurance || proofNotCirculating)

/-- Source: DL 291/2007 [corpo] art. 80 n.º 6 (vigor 1900-01-01). Cancellation for failure to deliver the documents (n.º 4) leads to seizure of the vehicle. -/
def seized (proofInsurance proofNotCirculating documentsDelivered : Bool) : Bool :=
  registrationCancelled proofInsurance proofNotCirculating && !documentsDelivered

/-- Vehicle classes of art. 80 n.º 7. -/
inductive LicensedClass | heavyPassenger | heavyGoods | rental | taxi | tram
  deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 80 n.º 7 (vigor 1900-01-01). The licence of the listed vehicles is delivered only on presentation of an insurance contract with the compulsory cover. -/
def licenceMayBeDelivered (_c : LicensedClass) (contractWithCompulsoryCover : Bool) : Bool :=
  contractWithCompulsoryCover

/-- Source: DL 291/2007 [corpo] art. 80 n.º 8 (vigor 1900-01-01). A dealer delivers the vehicle to the buyer only after proof of the compulsory insurance. -/
def dealerMayDeliver (proofOfInsurance : Bool) : Bool := proofOfInsurance

/-- Cessation for non-payment never triggers the n.º 2 communication, so neither does the n.º 3 add-on. -/
theorem nonPayment_no_notice (d : Date) (k : Bool) :
    (imtNotice .nonPayment d k).required = false ∧ (imtNotice .nonPayment d k).previousOwner = false := by
  simp [imtNotice]

/-- Seizure requires cancellation: any n.º 5 proof prevents it, even without delivering the documents. -/
theorem proof_prevents_seizure (pIns pNot dd : Bool) (h : pIns = true ∨ pNot = true) :
    seized pIns pNot dd = false := by
  cases pIns <;> cases pNot <;> simp_all [seized, registrationCancelled]

/-! ## Art. 81 -/

/-- Where the checked vehicle is habitually based. -/
inductive Base | national | otherMemberState | thirdCountryViaMemberState
  deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 81 n.º 2 (vigor 2025-03-25). A vehicle based in another Member State (or a third-country vehicle entering from one) may be checked for insurance only non-discriminatorily, necessarily and proportionately, and within a check not exclusively about insurance or a general no-stop system applied to all vehicles. -/
def checkAllowed (b : Base) (proportionate notExclusivelyInsurance generalNoStopSystem : Bool) : Bool :=
  match b with
  | .national => true
  | _ => proportionate && (notExclusivelyInsurance || generalNoStopSystem)

/-- Outcome of an insurance check. -/
inductive CheckOutcome | compliant | inconclusive | uninsured
  deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 81 n.ºs 4-5 (vigor 2025-03-25). Maximum days after the check that the personal data may be kept: compliant, until the end of the next day; inconclusive, the necessary time up to five days; never beyond the contraordenação prescription period. -/
def maxRetentionDays (o : CheckOutcome) (necessaryDays prescriptionDays : Nat) : Nat :=
  let rule := match o with
    | .compliant => 1
    | .inconclusive => min necessaryDays 5
    | .uninsured => prescriptionDays
  min rule prescriptionDays

/-- Source: DL 291/2007 [corpo] art. 81 n.º 6 (vigor 2025-03-25). Data may be shared with another Member State's enforcement authority only if its data-protection guarantees are equivalent. -/
def mayShare (equivalentGuarantees : Bool) : Bool := equivalentGuarantees

/-- An inconclusive check never keeps data more than five days, whatever is "necessary". -/
theorem inconclusive_le_five (n p : Nat) : maxRetentionDays .inconclusive n p ≤ 5 := by
  simp [maxRetentionDays]; omega

/-- No outcome keeps data beyond the prescription period (n.º 4). -/
theorem retention_le_prescription (o : CheckOutcome) (n p : Nat) : maxRetentionDays o n p ≤ p := by
  simp [maxRetentionDays]; omega

/-- A check aimed only at insurance, with stops, is never allowed on a foreign-based vehicle. -/
theorem insurance_only_stop_check_forbidden (b : Base) (h : b ≠ .national) (p : Bool) :
    checkAllowed b p false false = false := by
  cases b <;> simp_all [checkAllowed]

/-! ## Art. 85 -/

/-- Vehicle type for the art. 85 n.º 3 frame. -/
inductive VehicleType | motorcycle | car | otherMotor
  deriving DecidableEq, Repr

/-- Source: DL 291/2007 [corpo] art. 85 n.º 3 (vigor 2023-07-11). Coima frame (cents) for not delivering the documents: 500-2500 € for a motorcycle or car, 250-1250 € for another motor vehicle. -/
def art85Frame : VehicleType → Cents × Cents
  | .motorcycle | .car => (50000, 250000)
  | .otherMotor => (25000, 125000)

/-- Source: DL 291/2007 [corpo] art. 85 n.º 3 (vigor 2023-07-11). Not delivering the documents under art. 80 n.º 4 is a contraordenação, unless proof of alienation or of valid insurance is made within the art. 80 n.º 5 period. -/
def art85Offence (documentsDelivered proofAlienation proofInsurance : Bool) : Bool :=
  !documentsDelivered && !(proofAlienation || proofInsurance)

/-- The two exceptions differ: proof of non-circulation avoids cancellation (art. 80 n.º 5) but not the coima,
and proof of alienation avoids the coima but not cancellation. -/
theorem art85_vs_art80_exceptions :
    (registrationCancelled false true = false ∧ art85Offence false false false = true) ∧
    (registrationCancelled false false = true ∧ art85Offence false true false = false) := by decide

/-- The car/motorcycle frame is exactly double the other-vehicle frame. -/
theorem art85_double (t : VehicleType) (h : t ≠ .otherMotor) :
    art85Frame t = (2 * (art85Frame .otherMotor).1, 2 * (art85Frame .otherMotor).2) := by
  cases t <;> simp_all [art85Frame]

/-! ## Art. 86 -/

/-- Source: DL 291/2007 [corpo] art. 86 n.º 1 (vigor 1900-01-01). Provisions covered: arts. 36 n.ºs 1, 5, 6; 37 n.ºs 1-3, 6; 38-40; 42 n.ºs 1, 5 (article, number). -/
def para1 (a n : Nat) : Prop :=
  (a = 36 ∧ (n = 1 ∨ n = 5 ∨ n = 6)) ∨ (a = 37 ∧ ((1 ≤ n ∧ n ≤ 3) ∨ n = 6)) ∨
  (38 ≤ a ∧ a ≤ 40) ∨ (a = 42 ∧ (n = 1 ∨ n = 5))

/-- Source: DL 291/2007 [corpo] art. 86 n.º 2 (vigor 1900-01-01). Provisions covered: arts. 33; 36 n.º 7; 41; 44 n.º 2; 45 n.º 2. -/
def para2 (a n : Nat) : Prop :=
  a = 33 ∨ (a = 36 ∧ n = 7) ∨ a = 41 ∨ (a = 44 ∧ n = 2) ∨ (a = 45 ∧ n = 2)

instance (a n : Nat) : Decidable (para1 a n) := by unfold para1; infer_instance
instance (a n : Nat) : Decidable (para2 a n) := by unfold para2; infer_instance

/-- Source: DL 291/2007 [corpo] art. 86 n.ºs 1-3 (vigor 1900-01-01). Coima frame (cents) for infringing art. `a` n.º `n`: 3000-44 890 € (n.º 1, only if no civil sanction applies), 750-24 940 € (n.º 2); negligence halves both bounds. -/
def art86Frame (a n : Nat) (civilSanction negligent : Bool) : Option (Cents × Cents) :=
  let base : Option (Cents × Cents) :=
    if para1 a n then (if civilSanction then none else some (300000, 4489000))
    else if para2 a n then some (75000, 2494000)
    else none
  base.map fun (lo, hi) => if negligent then (lo / 2, hi / 2) else (lo, hi)

/-- No provision falls under both n.º 1 and n.º 2. -/
theorem art86_lists_disjoint (a n : Nat) : ¬ (para1 a n ∧ para2 a n) := by
  unfold para1 para2; omega

/-- Halving is exact on every bound (no rounding question). -/
theorem art86_halving_exact :
    art86Frame 38 0 false true = some (150000, 2244500) ∧
    art86Frame 33 0 false true = some (37500, 1247000) := by decide

/-- A negligent n.º 1 infraction has a lower maximum (22 445 €) than an intentional n.º 2 one (24 940 €),
but a higher minimum (1 500 € vs 750 €). -/
theorem art86_negligent_p1_vs_intentional_p2 :
    art86Frame 38 0 false true = some (150000, 2244500) ∧
    art86Frame 33 0 false false = some (75000, 2494000) := by decide

/-- Where a civil sanction applies, the n.º 1 provisions carry no coima at all. -/
theorem art86_civil_excludes (a n : Nat) (h : para1 a n) (neg : Bool) :
    art86Frame a n true neg = none := by
  simp [art86Frame, h]

/-! ## Art. 88 -/

/-- Source: DL 291/2007 [corpo] art. 88 a)-b) (vigor 1900-01-01). Split of the coima proceeds (exact, units of 10⁻⁵ cent): 60 % to the State, 40 % to ISP. -/
def coimaSplit (x : Cents) : Int × Int := (scaled x 60000, scaled x 40000)

/-- The two shares add up to the whole amount. -/
theorem coimaSplit_total (x : Cents) : (coimaSplit x).1 + (coimaSplit x).2 = scaled x 100000 := by
  simp [coimaSplit, scaled]; omega

/-! ## Art. 89 -/

/-- Source: DL 291/2007 [corpo] art. 89 n.ºs 1-2 (vigor 1900-01-01). An insurer is listed publicly only for coimas of this section in final decisions; the listing gives the insurer, the number of coimas and the provisions infringed. -/
def publishedRecord (insurer : String) (coimas : List (Bool × String)) : Option (String × Nat × List String) :=
  let final := coimas.filter (·.1)
  if final.isEmpty then none else some (insurer, final.length, final.map (·.2))

/-- Coimas not yet final are never published. -/
theorem nonfinal_not_published (i : String) (cs : List String) :
    publishedRecord i (cs.map fun s => (false, s)) = none := by
  induction cs with
  | nil => rfl
  | cons _ _ ih => simp_all [publishedRecord]

/-! ## Arts. 93 and 95 -/

/-- Publication date of DL 291/2007 (DR n.º 160/2007, Série I). -/
def publication : Date := ⟨2007, 8, 21⟩

/-- Source: DL 291/2007 [corpo] art. 95 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

/-- Source: DL 291/2007 [corpo] art. 93 (vigor 1900-01-01). Deadline of the impact report: three years after entry into force; `secondReportToo` applies it also to the exempt-vehicle report (reading). -/
def reportDeadline (impactReport secondReportToo : Bool) : Option Date :=
  if impactReport || secondReportToo then some (plusYears entryIntoForce 3) else none

/-- Under calendar-day counting the decree entered into force on 2007-10-20 and the impact report was due 2010-10-20. -/
theorem dates : entryIntoForce = ⟨2007, 10, 20⟩ ∧ reportDeadline true false = some ⟨2010, 10, 20⟩ := by
  have h : entryIntoForce = ⟨2007, 10, 20⟩ := by unfold entryIntoForce publication; decide
  simp [reportDeadline, plusYears, h]

/-- The two readings of art. 93 differ exactly on the second report. -/
theorem art93_readings : reportDeadline false false = none ∧ reportDeadline false true = some ⟨2010, 10, 20⟩ := by
  have h : entryIntoForce = ⟨2007, 10, 20⟩ := by unfold entryIntoForce publication; decide
  simp [reportDeadline, plusYears, h]

end Law.Acts.DL_291_2007.P014
