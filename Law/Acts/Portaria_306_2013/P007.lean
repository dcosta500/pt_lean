import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 306/2013 [anexo] — temporary cessation of trawl fishing (Pescada Branca do Sul / Lagostim)

Articles formalized: anexo arts. 2, 3, 4, 6, 7, 8, 9, 12.

Modelling choices:
* Business days ("dias úteis") are not defined by the text: the calendar of business days is an input
  `isBD : Date → Bool`. `bdCount isBD a b` counts the business days in `(a, b]`.
* Plain "dias" (art. 7 n.º 2, art. 8 n.os 2 and 3, art. 4 n.º 1 duration "dias seguidos") are calendar days.
* The day the stoppage begins is day 1; a stoppage of `n` days ends on `start + (n-1)`.
* Catch volumes are in kilograms (6 toneladas = 6000 kg).
* Money in cents, rates in milli-percent (`Law.Common`). The 75 % tranche is rounded down to the cent
  and the second tranche is the exact remainder, so the two always add up to the financial compensation
  (the text does not say how to round).
* The amounts of art. 5 n.º 1 a) / b) (quadros I and II of the annex) are parameters: they are not in
  this batch.
* Art. 12 n.º 2 "reembolso pro rata temporis em função do número de dias em incumprimento": read as
  (aid received) × (days short of the declared period) / (declared period). The text does not say which
  base the pro-rata is taken on; this is the natural reading.
* Judgement facts ("devidamente comprovadas", "motivo não imputável ao armador", the generic access
  conditions of DL 81/2008 art. 4) are `Bool` inputs.

Notes (not findings):
* Art. 3 n.º 1 a) repeats only the licence types of art. 2 n.º 1; the 6-tonne 2013 catch condition of
  art. 2 n.º 1 b) still applies through art. 2 (beneficiaries). `fullyEligible` combines both.
* Art. 12 n.º 1 creates a deliberate cliff: 29 days of stoppage refunds everything, 30 days refunds at most
  the pro-rata share (theorem `refund_cliff_at_30`).

Findings: none.
Left out: art. 2 n.º 2 a) definition of «armador» (no decidable condition beyond holding the title).
-/

namespace Law.Acts.Portaria_306_2013.P007

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Business-day counting -/

/-- Number of business days in the half-open interval `(a, b]` (0 if `b ≤ a`). -/
def bdCount (isBD : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays)).filter
    (fun i => isBD (Date.ofDays (a.toDays + i + 1)))).length

/-! ## Art. 2 — Beneficiaries -/

/-- Trawl licence classes by mesh size. -/
inductive TrawlLicence
  | mesh55to59
  | mesh65to69
  | mesh70plus
  deriving DecidableEq, Repr

/-- Source: Portaria 306/2013 [anexo] art. 2 n.º 1 (vigor 1900-01-01). Vessel qualifies: covered by the
Plan and licensed for 55–59 mm trawl, or for 65–69 mm / ≥ 70 mm trawl with 2013 catches ≥ 6 t. -/
def vesselQualifies (coveredByPlan : Bool) (lic : TrawlLicence) (catches2013Kg : Nat) : Bool :=
  coveredByPlan &&
    match lic with
    | .mesh55to59 => true
    | .mesh65to69 | .mesh70plus => decide (6000 ≤ catches2013Kg)

/-- Source: Portaria 306/2013 [anexo] art. 2 n.º 2 b) (vigor 1900-01-01). «Pescador»: on the vessel's
crew roll, working on board, resident in Community territory. -/
def isPescador (onCrewRoll worksOnBoard residentInEU : Bool) : Bool :=
  onCrewRoll && worksOnBoard && residentInEU

/-! ## Art. 3 — Specific access conditions -/

/-- Source: Portaria 306/2013 [anexo] art. 3 n.os 1 e 2 (vigor 1900-01-01). Access: general conditions
(DL 81/2008 art. 4, an input), Plan coverage with an art. 2 n.º 1 trawl licence, and ≥ 75 days of
operation in the 12 months before the stoppage, unless (n.º 2) inactivity is due to proven repairs or the
vessel is a new build replacing a Plan vessel. -/
def accessOk (generalConditions coveredByPlan hasArt2Licence : Bool) (daysOperated12m : Nat)
    (provenRepairs newReplacementVessel : Bool) : Bool :=
  generalConditions && coveredByPlan && hasArt2Licence &&
    (decide (75 ≤ daysOperated12m) || provenRepairs || newReplacementVessel)

/-- Combined arts. 2 n.º 1 and 3: the vessel's operator is a beneficiary and meets access conditions. -/
def fullyEligible (generalConditions coveredByPlan : Bool) (lic : TrawlLicence) (catches2013Kg : Nat)
    (daysOperated12m : Nat) (provenRepairs newReplacementVessel : Bool) : Bool :=
  vesselQualifies coveredByPlan lic catches2013Kg &&
    accessOk generalConditions coveredByPlan true daysOperated12m provenRepairs newReplacementVessel

/-- 74 days of operation bars access unless one of the n.º 2 exceptions applies. -/
theorem days74_needs_exception (g c l r n : Bool) :
    accessOk g c l 74 r n = (g && c && l && (r || n)) := by
  cases g <;> cases c <;> cases l <;> cases r <;> cases n <;> rfl

/-- A 65–69 mm vessel with 5 999 kg of 2013 catches is never a beneficiary, whatever its activity. -/
theorem catches_below_6t_excluded (g c : Bool) (d : Nat) (r n : Bool) :
    fullyEligible g c .mesh65to69 5999 d r n = false := by
  simp [fullyEligible, vesselQualifies]

/-! ## Art. 4 — Stoppage period -/

/-- Source: Portaria 306/2013 [anexo] art. 4 n.º 1 (vigor 1900-01-01). The stoppage starts on the third
business day after the regime enters into force: `start` is a business day and is the 3rd one in
`(entryIntoForce, start]`. -/
def validStart (isBD : Date → Bool) (entryIntoForce start : Date) : Bool :=
  isBD start && bdCount isBD entryIntoForce start == 3

/-- Source: Portaria 306/2013 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Duration declared in the
application: between 30 and 45 consecutive days. -/
def validDuration (days : Nat) : Bool := 30 ≤ days && days ≤ 45

/-- Last day of a stoppage of `days` consecutive days starting on `start` (day 1 = `start`). -/
def stoppageEnd (start : Date) (days : Nat) : Date := start.addDays (days - 1)

/-- Source: Portaria 306/2013 [anexo] art. 4 n.º 2 (vigor 1900-01-01). The owner hands the fishing
licence to the Capitania no later than the first day of the stoppage. -/
def licenceDeliveredInTime (delivery start : Date) : Bool := decide (delivery ≤ start)

/-! ## Art. 6 — Crew access to the wage compensation -/

/-- Source: Portaria 306/2013 [anexo] art. 6 a)-d) (vigor 1900-01-01). Crew member qualifies: on the crew
roll and paid as crew in the 30 days before the stoppage (each excused by sick leave), registered with
Social Security as crew, and seaman's book handed to the owner by the first day of the stoppage. -/
def crewQualifies (onRoll30d sickLeaveRoll : Bool) (ssRegisteredAsCrew : Bool)
    (paid30d sickLeavePay : Bool) (cedulaDelivery start : Date) : Bool :=
  (onRoll30d || sickLeaveRoll) && ssRegisteredAsCrew && (paid30d || sickLeavePay) &&
    decide (cedulaDelivery ≤ start)

/-! ## Art. 7 — Applications -/

/-- Source: Portaria 306/2013 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Application lodged with the DRAP
within 15 business days counted from the start of the stoppage. -/
def applicationInTime (isBD : Date → Bool) (start lodged : Date) : Bool :=
  decide (start ≤ lodged) && dentroDeDiasUteis (porData isBD) start 15 lodged

/-- Source: Portaria 306/2013 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Reply period to a DRAP request:
10 days unless another period is fixed. -/
def replyPeriod (fixed : Option Nat) : Nat := fixed.getD 10

/-- Source: Portaria 306/2013 [anexo] art. 7 n.º 2 (vigor 1900-01-01). The file is archived when no
reply arrives by the end of the reply period counted from the request. -/
def archived (request : Date) (fixed : Option Nat) (reply : Option Date) : Bool :=
  match reply with
  | none => true
  | some r => decide (request.addDays (replyPeriod fixed) < r)

/-! ## Art. 8 — Decision -/

/-- Source: Portaria 306/2013 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Decision deadline: 25 days from
lodging (complete file), suspended for the days during which clarifications or documents were pending. -/
def decisionDeadline (lodged : Date) (suspendedDays : Nat) : Date :=
  lodged.addDays (25 + suspendedDays)

/-- Source: Portaria 306/2013 [anexo] art. 8 n.º 3 (vigor 1900-01-01). IFAP notifies the final decision
within 10 days after learning of it (no formal contract needed). -/
def notificationDeadline (known : Date) : Date := known.addDays 10

/-! ## Art. 9 — Payment in two tranches -/

/-- 75 % in milli-percent. -/
def firstShare : Rate := 75000

/-- Source: Portaria 306/2013 [anexo] art. 9 n.º 1 a) (vigor 1900-01-01). First tranche: 75 % of the
financial compensation (art. 5 n.º 1 a)) plus the whole wage compensation (art. 5 n.º 1 b)). -/
def firstTranche (financial wage : Cents) : Cents :=
  financial * firstShare / 100000 + wage

/-- Source: Portaria 306/2013 [anexo] art. 9 n.º 1 b) (vigor 1900-01-01). Second tranche: the remaining
25 % of the financial compensation, paid only once proof of the bank transfer to the crew is presented. -/
def secondTranche (financial : Cents) (crewPaymentProved : Bool) : Cents :=
  if crewPaymentProved then financial - financial * firstShare / 100000 else 0

/-- Source: Portaria 306/2013 [anexo] art. 9 n.os 2 e 3 (vigor 1900-01-01). Proof of crew payment is due
within 15 business days of receiving the first tranche; when the delay is not attributable to the owner
an additional period (granted on request, an input) is added. -/
def proofInTime (isBD : Date → Bool) (firstReceived proof : Date)
    (notAttributable : Bool) (extraBusinessDays : Nat) : Bool :=
  dentroDeDiasUteis (porData isBD) firstReceived
    (15 + if notAttributable then extraBusinessDays else 0) proof

/-- From Friday, 9 January 2026, the 15 business days end on Friday the 30th: Saturday is late. -/
example :
    let util := fun t : Date => decide (t.weekday < 5)
    [⟨2026, 1, 30⟩, ⟨2026, 1, 31⟩].map (applicationInTime util ⟨2026, 1, 9⟩) = [true, false] ∧
    [⟨2026, 1, 30⟩, ⟨2026, 1, 31⟩].map (proofInTime util ⟨2026, 1, 9⟩ · false 0) =
      [true, false] := by decide +kernel

/-- The two tranches add up exactly to financial + wage compensation once proof is given. -/
theorem tranches_sum (f w : Cents) :
    firstTranche f w + secondTranche f true = f + w := by
  simp only [firstTranche, secondTranche, firstShare, if_true]; unfold Cents at *; omega

/-- Without proof of crew payment the owner keeps the wage money but loses the last 25 %. -/
theorem no_proof_no_second (f : Cents) : secondTranche f false = 0 := rfl

/-! ## Art. 12 — Financial corrections -/

/-- Source: Portaria 306/2013 [anexo] art. 12 n.os 1 e 2 (vigor 1900-01-01). Refund owed by the owner,
given the aid received under art. 9 n.º 1 a) and b), the declared period and the effective stoppage
days: everything if fewer than 30 days; pro rata of the days short if the declared period exceeds 30 and
at least 30 days were kept; nothing otherwise. Rounded down to the cent. -/
def refund (received : Cents) (declared effective : Nat) : Cents :=
  if effective < 30 then received
  else if 30 < declared ∧ effective < declared then
    received * ((declared - effective : Nat) : Int) / (declared : Int)
  else 0

/-- Source: Portaria 306/2013 [anexo] art. 12 n.º 3 (vigor 1900-01-01). Wage compensation refunded pro
rata for the stoppage days on which its assumptions ceased (e.g. sickness benefit received). -/
def wageRefund (wage : Cents) (declared affectedDays : Nat) : Cents :=
  if declared = 0 then 0
  else wage * ((min affectedDays declared : Nat) : Int) / (declared : Int)

/-- Cliff at day 30: 29 days refunds everything, while at 30 days at most 15/45 = 1/3 is refunded. -/
theorem refund_cliff_at_30 (r : Cents) (hr : 0 ≤ r) (d : Nat) (hd : validDuration d = true) :
    refund r d 29 = r ∧ 3 * refund r d 30 ≤ r := by
  simp [validDuration] at hd
  refine ⟨by simp [refund], ?_⟩
  unfold refund
  simp only [show ¬ (30:Nat) < 30 from by omega, if_false]
  split
  · rename_i h
    have hdpos : (0:Int) < d := by omega
    have hle : 3 * (r * ((d - 30 : Nat) : Int)) ≤ r * d := by
      have : 3 * ((d - 30 : Nat) : Int) ≤ (d : Int) := by omega
      have := Int.mul_le_mul_of_nonneg_left this hr
      calc 3 * (r * ((d - 30 : Nat) : Int)) = r * (3 * ((d - 30 : Nat) : Int)) := by
              rw [Int.mul_left_comm]
        _ ≤ r * d := this
    have hdiv : r * ((d - 30 : Nat) : Int) / d * d ≤ r * ((d - 30 : Nat) : Int) :=
      Int.ediv_mul_le _ (by omega)
    have hq : 3 * (r * ((d - 30 : Nat) : Int) / d) * d ≤ r * d := by
      calc 3 * (r * ((d - 30 : Nat) : Int) / d) * d
            = 3 * (r * ((d - 30 : Nat) : Int) / d * d) := by rw [Int.mul_assoc]
        _ ≤ 3 * (r * ((d - 30 : Nat) : Int)) := Int.mul_le_mul_of_nonneg_left hdiv (by decide)
        _ ≤ r * d := hle
    exact Int.le_of_mul_le_mul_right hq hdpos
  · unfold Cents at *; omega

/-- Keeping the whole declared period means no refund under n.os 1–2. -/
theorem full_period_no_refund (r : Cents) (d e : Nat) (hd : validDuration d = true) (he : d ≤ e) :
    refund r d e = 0 := by
  simp [validDuration] at hd
  unfold refund
  rw [if_neg (by omega), if_neg (by omega)]

end Law.Acts.Portaria_306_2013.P007
