import Law.Common

/-!
# Portaria 99/2008 — online vehicle registration, batch 007

## Articles formalized ([corpo])
9 (payment within 5 days of the payment reference, else cancellation), 10 (2 working days for processing after
payment confirmation; subsequent steps), 15 (six-month subscription to the certidão online), 17 (conditions for the
special emolument regime of resellers), 18 (resellers' specificities: originals by the end of the 2nd following
month, no certificate on acquisition, officious certificate after 180 days), 19 (idoneidade for the electronic
lists), 24 (transitional regime for unregistered verbal sales: 10-day opposition, 5 € / 10 € emolument),
27 (effects from 2008-02-01, art. 22 from 2007-12-31, art. 24 until 2008-12-31).

## Modelling choices and readings
* Working days = Monday–Friday minus a holiday predicate (input). "N dias úteis a contar de D" = the N-th working
  day after D. Plain "dias" (art. 9, 18 f), 24 n.º 4, 17 n.º 2) are calendar days counted from the day after the
  trigger: the text itself distinguishes "dias úteis" from "dias".
* Art. 15: "seis meses" = same day six months later (clamped to the month's last day); the subscription covers
  the days strictly before that date.
* Art. 17 n.º 2 only replaces the deadline of n.º 1 b) (2 working days → 30 days); a) and c) still apply because
  n.º 2 speaks of a request "promovido nos termos do número anterior".
* Art. 17 n.º 1 c), exception: "tenha promovido aquele registo em cumprimento do disposto na alínea anterior" read
  as: the transmitter (itself a reseller) promoted the registration of the transfer to our reseller within its own
  b) deadline. Whether it complied is an input.
* Art. 19 n.º 2 is non-exhaustive ("designadamente"): the listed grounds are decided; any other ground of
  non-idoneidade is a `Bool` input. "Incumprimento reiterado" (d) and "irregularidade" (a) are inputs.
  b) "pena superior a 3 anos" = maximum penalty in months > 36. c) "nos últimos 15 anos" = declaration date after
  the date of verification minus 15 years.
* Art. 24 n.º 1: the entry-into-force date of DL 178-A/2005 is not in this batch; it is a parameter.
* Art. 24 n.º 7 "ciclomotor ou motociclo, triciclo ou quadriciclo com cilindrada não superior a 50 cm3": main
  reading = the 50 cm3 limit qualifies every listed category; the alternative (limit only on the last ones, any
  ciclomotor pays 5 €) is also encoded; `emolumento_readings_differ` shows they part only for a ciclomotor above
  50 cm3.
* Art. 27 n.º 2 "aplicável até 31 de Dezembro de 2008": read as applying to requests filed up to that date.

## Notes (not findings)
* Art. 24 + 27 n.º 2: a request filed on 2008-12-31 has its 10-day opposition period running into 2009
  (`late_request_opposition_in_2009`), so the registration itself happens after the regime ends; under the
  request-date reading this is unproblematic, under a registration-date reading such requests could not be
  completed. Noted as a reading.
* Art. 18 f) (180 days) and art. 17 n.º 2 (30 days) concern different things (certificate vs emolument regime).
* Art. 10's 2-working-day period is a duty of the service with no stated consequence on failure.

## Findings
None.

## Left out
Art. 9 n.º 3 and 18 a), c), d) (other payment modes / evidentiary value / authentication: no decidable condition
beyond what is encoded), the content of "artigos 3.º e seguintes", art. 22.
-/

namespace Law.Acts.Portaria_99_2008.P007

open Law

/-! ## Calendar helpers -/

/-- A working day: Monday–Friday and not a holiday (holidays are an input). -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool :=
  t.weekday < 5 && !holiday t

/-- The first working day strictly after `t` (searching at most `fuel` days). -/
def nextWorkingDay (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isWorkingDay holiday u then u else nextWorkingDay holiday u fuel

/-- The `n`-th working day after `t`. -/
def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextWorkingDay holiday (addWorkingDays holiday t n) 366

/-- Last day of a month. -/
def lastDayOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-- Add `k` months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` years (29 February clamped to 28 February in a non-leap year). -/
def subYears (t : Date) (k : Nat) : Date :=
  let y := t.y - k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-! ## Art. 9 — payment -/

/-- Source: Portaria 99/2008 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Last day to pay: five days after the
payment reference is generated. -/
def paymentDeadline (referenceGenerated : Date) : Date := referenceGenerated.addDays 5

/-- Source: Portaria 99/2008 [corpo] art. 9 n.º 1-2 (vigor 1900-01-01). The registration request is cancelled
unless payment is made by the deadline (`none` = not paid). -/
def requestCancelled (referenceGenerated : Date) (paidOn : Option Date) : Bool :=
  match paidOn with
  | none => true
  | some p => decide (paymentDeadline referenceGenerated < p)

/-! ## Art. 10 — subsequent steps -/

/-- Source: Portaria 99/2008 [corpo] art. 10 (vigor 1900-01-01). The service must process the request within two
working days counted from the confirmation of payment. -/
def processingDeadline (holiday : Date → Bool) (paymentConfirmed : Date) : Date :=
  addWorkingDays holiday paymentConfirmed 2

inductive Diligence where
  | supplyDeficiencies     -- a)
  | registerFacts          -- b)
  | notifyByEmail          -- b)
  | notifyBySms            -- b) "sempre que possível"
  | providePaymentProof    -- c)
  | promoteCertificate     -- d)
  | otherNormativeSteps    -- e)
  deriving DecidableEq, Repr

/-- Source: Portaria 99/2008 [corpo] art. 10 a)-e) (vigor 1900-01-01). The subsequent steps due: deficiencies are
supplied only if there are any, SMS only when possible, the certificate only when the act determines it. -/
def diligences (hasDeficiencies smsPossible actDeterminesCertificate : Bool) : List Diligence :=
  (if hasDeficiencies then [.supplyDeficiencies] else []) ++
  [.registerFacts, .notifyByEmail] ++
  (if smsPossible then [.notifyBySms] else []) ++
  [.providePaymentProof] ++
  (if actDeterminesCertificate then [.promoteCertificate] else []) ++
  [.otherNormativeSteps]

/-! ## Art. 15 — certidão online -/

/-- Source: Portaria 99/2008 [corpo] art. 15 (vigor 1900-01-01). The certidão online subscription lasts six
months; it covers the days from the start up to (excluding) the same day six months later. -/
def subscriptionActive (start onDay : Date) : Bool :=
  decide (start ≤ onDay) && decide (onDay < addMonths start 6)

/-! ## Art. 17 — conditions of the resellers' special emolument regime -/

structure ResaleRegistration where
  /-- The seller's main activity is buying vehicles for resale and it sells in that activity. -/
  sellerIsReseller : Bool
  saleDate : Date
  /-- a) the sale registration is promoted electronically. -/
  saleRegElectronic : Bool
  saleRegRequested : Date
  /-- n.º 2: the request is accompanied by a financial lease, long-term rental or voluntary mortgage act. -/
  withLeaseRentalOrMortgage : Bool
  /-- c) the earlier transfer to the reseller. -/
  acquisitionDate : Date
  acqRegByReseller : Bool
  acqRegElectronic : Bool
  acqRegRequested : Date
  /-- c) exception: the transmitter is also a reseller ... -/
  transmitterIsReseller : Bool
  /-- ... and promoted that registration in compliance with b). -/
  transmitterComplied : Bool

/-- Source: Portaria 99/2008 [corpo] art. 17 n.º 1 b), n.º 2 (vigor 2009-01-01). Deadline for promoting the sale
registration: 2 working days from the sale, or 30 days when a lease / long-term rental / mortgage act accompanies it. -/
def saleRegDeadline (holiday : Date → Bool) (r : ResaleRegistration) : Date :=
  if r.withLeaseRentalOrMortgage then r.saleDate.addDays 30
  else addWorkingDays holiday r.saleDate 2

/-- Source: Portaria 99/2008 [corpo] art. 17 n.º 1 c) (vigor 2009-01-01). The transfer to the
reseller was registered by the reseller itself, electronically, within 2 working days of
acquisition and not before it («registo de transmissão do veículo a favor do revendedor»), unless
the transmitter is a reseller who promoted that registration in compliance with b). -/
def acquisitionConditionMet (holiday : Date → Bool) (r : ResaleRegistration) : Bool :=
  (r.acqRegByReseller && r.acqRegElectronic && decide (r.acquisitionDate ≤ r.acqRegRequested) &&
    decide (r.acqRegRequested ≤ addWorkingDays holiday r.acquisitionDate 2)) ||
  (r.transmitterIsReseller && r.transmitterComplied)

/-- Source: Portaria 99/2008 [corpo] art. 17 n.º 1-3 (vigor 2009-01-01). The reseller benefits from
the special emolument regime only if all conditions of n.º 1 (with the n.º 2 deadline where it
applies) are met. The registration is of «propriedade adquirida em virtude de alienação de veículo»,
so a request made before the sale does not count. -/
def specialRegimeApplies (holiday : Date → Bool) (r : ResaleRegistration) : Bool :=
  r.sellerIsReseller && r.saleRegElectronic && decide (r.saleDate ≤ r.saleRegRequested) &&
  decide (r.saleRegRequested ≤ saleRegDeadline holiday r) &&
  acquisitionConditionMet holiday r

/-- A later request never helps: if the regime applies to a request, it applies to any earlier one
made from the day of the sale on. -/
theorem specialRegime_earlier_since_sale_ok (holiday : Date → Bool) (r : ResaleRegistration)
    (d : Date) (hs : r.saleDate ≤ d) (hd : d ≤ r.saleRegRequested)
    (h : specialRegimeApplies holiday r = true) :
    specialRegimeApplies holiday { r with saleRegRequested := d } = true := by
  simp only [specialRegimeApplies, saleRegDeadline, acquisitionConditionMet, Bool.and_eq_true,
    decide_eq_true_eq] at *
  obtain ⟨⟨⟨⟨h1, h2⟩, _⟩, h3⟩, h4⟩ := h
  refine ⟨⟨⟨⟨h1, h2⟩, hs⟩, ?_⟩, h4⟩
  show d.key ≤ _
  have : r.saleRegRequested.key ≤ _ := h3
  exact Nat.le_trans hd this

private def noHoliday : Date → Bool := fun _ => false

private def exampleResale (lease : Bool) : ResaleRegistration :=
  { sellerIsReseller := true, saleDate := ⟨2009, 3, 2⟩, saleRegElectronic := true,
    saleRegRequested := ⟨2009, 3, 9⟩, withLeaseRentalOrMortgage := lease,
    acquisitionDate := ⟨2009, 2, 2⟩, acqRegByReseller := true, acqRegElectronic := true,
    acqRegRequested := ⟨2009, 2, 3⟩, transmitterIsReseller := false, transmitterComplied := false }

/-- n.º 2 cliff: a sale registered one week after the sale keeps the regime only if it is accompanied by a
lease / rental / mortgage act. -/
theorem lease_extends_deadline :
    specialRegimeApplies noHoliday (exampleResale true) = true ∧
    specialRegimeApplies noHoliday (exampleResale false) = false := by decide

/-- Sold on 2 March 2009 and acquired on 2 February: a request made before either does not count. -/
example :
    specialRegimeApplies noHoliday
      { exampleResale true with saleRegRequested := ⟨2009, 3, 2⟩ } = true ∧
    specialRegimeApplies noHoliday
      { exampleResale true with saleRegRequested := ⟨2009, 2, 27⟩ } = false ∧
    acquisitionConditionMet noHoliday
      { exampleResale true with acqRegRequested := ⟨2009, 2, 2⟩ } = true ∧
    acquisitionConditionMet noHoliday
      { exampleResale true with acqRegRequested := ⟨2009, 1, 30⟩ } = false := by decide

/-! ## Art. 18 — specificities for resellers -/

/-- Source: Portaria 99/2008 [corpo] art. 18 b) (vigor 1900-01-01). Originals of digitised documents must be
delivered or posted by the end of the 2nd month following the month in which the registration was promoted. -/
def originalsDeadline (promoted : Date) : Date :=
  let n := addMonths ⟨promoted.y, promoted.m, 1⟩ 2
  lastDayOfMonth n.y n.m

/-- Source: Portaria 99/2008 [corpo] art. 18 e) (vigor 1900-01-01). No registration certificate is issued when the
registered fact is the acquisition of ownership by a reseller (the vehicle circulates with the substitute document). -/
def certificateIssuedOnRegistration (factIsAcquisitionByReseller : Bool) : Bool :=
  !factIsAcquisitionByReseller

/-- Source: Portaria 99/2008 [corpo] art. 18 f) (vigor 1900-01-01). In the case of e), if the sale is not
requested for registration within 180 days after acquisition, the service issues the certificate ex officio
(evaluated at `today`; `none` = sale registration not requested). -/
def officiousCertificateDue (acquisition today : Date) (saleRegRequested : Option Date) : Bool :=
  let limit := acquisition.addDays 180
  match saleRegRequested with
  | some d => decide (limit < d) && decide (limit < today)
  | none => decide (limit < today)

example : originalsDeadline ⟨2008, 12, 15⟩ = ⟨2009, 2, 28⟩ := by decide
example : originalsDeadline ⟨2008, 2, 29⟩ = ⟨2008, 4, 30⟩ := by decide

/-! ## Art. 19 — idoneidade -/

structure IdoneidadeFacts where
  /-- a) irregular situation with the tax administration or social security. -/
  taxOrSocialSecurityIrregular : Bool
  /-- b) final convictions for intentional crimes of the entity or its managers: maximum penalty, in months. -/
  convictionMaxPenaltyMonths : List Nat
  /-- c) dates of final insolvency (or insolvency-liability) declarations of the entity or its managers. -/
  insolvencyDeclarations : List Date
  /-- d) repeated non-compliance with art. 17 n.º 1-2 (judgment). -/
  repeatedNonComplianceArt17 : Bool
  /-- Other grounds ("designadamente"). -/
  otherGround : Bool

/-- Source: Portaria 99/2008 [corpo] art. 19 n.º 1-2 (vigor 2009-01-01). The entity is idóneo (and may be put on
the electronic list) only if none of the grounds of n.º 2 holds at the date of verification. -/
def idoneo (verification : Date) (f : IdoneidadeFacts) : Bool :=
  !f.taxOrSocialSecurityIrregular &&
  !(f.convictionMaxPenaltyMonths.any (fun m => decide (36 < m))) &&
  !(f.insolvencyDeclarations.any
      (fun d => decide (subYears verification 15 < d) && decide (d ≤ verification))) &&
  !f.repeatedNonComplianceArt17 &&
  !f.otherGround

/-- b) threshold: a conviction for a crime punishable with exactly 3 years does not exclude; 3 years and one month does. -/
theorem idoneo_three_year_boundary (v : Date) :
    idoneo v ⟨false, [36], [], false, false⟩ = true ∧
    idoneo v ⟨false, [37], [], false, false⟩ = false := by
  simp [idoneo]

/-! ## Art. 24 — transitional regime for unregistered verbal sales -/

/-- Source: Portaria 99/2008 [corpo] art. 24 n.º 1 (vigor 1900-01-01). The regime covers ownership acquired by
verbal sale before DL 178-A/2005 entered into force (date = parameter) and not yet registered. -/
def transitionalCaseCovered (dl178A2005InForce acquisition : Date) (verbalSale registered : Bool) : Bool :=
  verbalSale && !registered && decide (acquisition < dl178A2005InForce)

/-- Source: Portaria 99/2008 [corpo] art. 24 n.º 4 (vigor 1900-01-01). Last day for the non-requesting party to
oppose: 10 days after notification. -/
def oppositionDeadline (notified : Date) : Date := notified.addDays 10

inductive OppositionStatus where
  | none        -- no opposition filed
  | pending     -- filed, not yet decided
  | upheld      -- considered well founded
  | dismissed   -- considered improcedente
  deriving DecidableEq, Repr

/-- Source: Portaria 99/2008 [corpo] art. 24 n.º 4-5 (vigor 1900-01-01). The service registers the fact when no
opposition was filed within the 10 days (and they have elapsed by `today`) or the opposition was dismissed. An
opposition filed after the deadline counts as none. -/
def registerTransitional (notified today : Date) (status : OppositionStatus) (filedOn : Option Date) : Bool :=
  let late := match filedOn with
    | some d => decide (oppositionDeadline notified < d)
    | none => true
  match status with
  | .dismissed => true
  | .upheld => late && decide (oppositionDeadline notified < today)
  | .pending => late && decide (oppositionDeadline notified < today)
  | .none => decide (oppositionDeadline notified < today)

inductive VehicleCategory where
  | ciclomotor | motociclo | triciclo | quadriciclo | other
  deriving DecidableEq, Repr

/-- Source: Portaria 99/2008 [corpo] art. 24 n.º 7 (vigor 1900-01-01). Emolument in cents: 5 € for a moped,
motorcycle, tricycle or quadricycle not above 50 cm3; 10 € for any other vehicle (main reading: the 50 cm3 limit
qualifies all four categories). -/
def emolumento (cat : VehicleCategory) (cc : Nat) : Cents :=
  if cat ≠ .other ∧ cc ≤ 50 then 500 else 1000

/-- Art. 24 n.º 7, alternative reading: any ciclomotor pays 5 €; the 50 cm3 limit binds only the other three. -/
def emolumentoAlt (cat : VehicleCategory) (cc : Nat) : Cents :=
  if cat = .ciclomotor ∨ (cat ≠ .other ∧ cc ≤ 50) then 500 else 1000

/-- The two readings of n.º 7 differ exactly for a ciclomotor above 50 cm3. -/
theorem emolumento_readings_differ (cat : VehicleCategory) (cc : Nat) :
    emolumento cat cc ≠ emolumentoAlt cat cc ↔ (cat = .ciclomotor ∧ 50 < cc) := by
  cases cat <;> by_cases h : cc ≤ 50 <;> simp [emolumento, emolumentoAlt, h] <;> omega

/-! ## Art. 27 — application in time -/

/-- Source: Portaria 99/2008 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Date from which a provision of the
Portaria produces effects: 2007-12-31 for art. 22, 2008-02-01 for the rest. -/
def effectsFrom (article : Nat) : Date :=
  if article = 22 then ⟨2007, 12, 31⟩ else ⟨2008, 2, 1⟩

/-- Source: Portaria 99/2008 [corpo] art. 27 n.º 2 (vigor 1900-01-01). The art. 24 regime applies to requests
filed from the start of effects up to 2008-12-31. -/
def art24Available (requested : Date) : Bool :=
  decide (effectsFrom 24 ≤ requested) && decide (requested ≤ (⟨2008, 12, 31⟩ : Date))

/-- A request on the last day of the regime, notified the same day, has its opposition period ending in 2009. -/
theorem late_request_opposition_in_2009 :
    art24Available ⟨2008, 12, 31⟩ = true ∧
    oppositionDeadline ⟨2008, 12, 31⟩ = ⟨2009, 1, 10⟩ := by decide

end Law.Acts.Portaria_99_2008.P007
