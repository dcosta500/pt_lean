import Law.Common

/-!
# DLR 29/2010/A (regime jurídico da pesca nos Açores), articles 195-A, 196, 197-A, 198, 199, 202, 210

## Articles formalized
* 195-A (medida substitutiva da medida cautelar): which seizures can be replaced by a deposit (art. 195 n.º 1 a), b)
  and n.º 3 a)), the condition "não sejam necessários para efeitos de prova", the amount (one third of the highest
  maximum coima among the imputed contraordenações, or the value of the seized fish if higher, n.º 2), and how long
  the deposit is kept (n.º 4).
* 196 (venda antecipada): when seized objects may be sold, who orders the sale (n.ºs 1-2), when undersized or unsellable
  fish may be donated (n.ºs 5-6), and destruction (n.º 7).
* 197-A (efeitos da impugnação judicial): devolutive effect by default, suspensive effect when coima plus costs are
  deposited (or covered by a first-demand bank guarantee) within the impugnation period.
* 198 (agentes não domiciliados): when the caução is due, its amount (one third of the maximum coima), and the seizure
  of the vessel or vehicle when it is not given and until when that seizure lasts.
* 199 (abandono): forfeiture to the Region of goods not claimed within two months of the notification.
* 202 (portos e núcleos de pesca): port authority for class D ports, the núcleos de pesca of classes A-C, the 90-day
  abandonment test (n.º 6), the 90-day wait before dismantling (n.º 8) and the liable persons (n.ºs 7, 9).
* 210 (entrada em vigor): 30 days from publication (DR of 2010-11-09).

## Modelling choices and readings
* Money is in cents; maximum coimas and the fish value are parameters (the coima frames are elsewhere in the act).
  The statute does not round "um terço", so the deposit is kept exact in units of one third of a cent
  (`...Thirds` definitions).
* 195-A n.º 1 "sendo mais do que uma, à de montante mais elevado": the basis is the largest maximum coima of the list
  of imputed contraordenações.
* 195-A n.º 2 applies when the cautionary measure is a seizure of fish (a `Bool` input); the deposit is then the fish
  value if it exceeds one third of the maximum coima.
* 198 n.º 1 "caso não pretenda efetuar o pagamento voluntário da coima, quando admissível": read as "the caução is
  due unless voluntary payment is admissible and the offender intends to make it".
* Days are day numbers (`Date.toDays`). 199's two months are a calendar-month addition with the day clamped to the
  month's end (`addMonths`), a common reading; the statute does not state the rule.
* 199: forfeiture is modelled as requiring a notification that carries the n.º 2 warning (reading); without it the
  period is not treated as running.
* 202 n.º 6 "período superior a 90 dias": more than 90 days elapsed. n.º 8 "Decorridos 90 dias após notificação":
  dismantling allowed once 90 full days have passed, i.e. from day `notification + 91` on (the day of notification
  not counted).
* Judgment facts ("necessários para efeitos de prova", "risco de deterioração", "conveniência de utilização imediata",
  "não seja possível aproveitá-los", "inoperacionalidade") are `Bool` inputs.

## Findings
None.

## Notes
* 195-A n.º 2 refers to "os valores referidos nos números anteriores" although only n.º 1 precedes it; drafting slip,
  no effect.
* 198 is headed "Agentes não domiciliados na Região" but its text uses "território nacional": an offender domiciled
  in mainland Portugal is not covered. The text governs; no conflict with another rule.
* 198 n.º 1 takes "a contraordenação" in the singular, while 195-A n.º 1 says what happens with several; with one
  imputed contraordenação the two amounts coincide (`deposit_eq_caution_single`).
* `earliest_dismantling` : a vessel cannot be dismantled under 202 n.º 8 earlier than 182 days after it became
  inoperable (91 days to become "abandonada", then 91 days from notification).
* 202 n.º 5 sets no removal deadline after notification; the prohibited "permanência" starts with the notification.

## Left out
196 n.ºs 3-4 (precautions and deposit of proceeds: organisational), 198 n.º 5 (communication to the flag State),
202 n.ºs 2-4 beyond the port-class mapping (delimitation by resolution, protocols, editais).
-/

namespace Law.Acts.DLR_29_2010_A.P021

open Law

/-! ## Article 195-A -/

/-- Kinds of cautionary seizure of art. 195 (only those relevant to 195-A are distinguished).
Source: DLR 29/2010/A [decreto] art. 195 n.º 1 a) (vigor 2020-04-14). Seizure of gear and objects used. -/
inductive Seizure where
  | gear          -- art. 195 n.º 1 a)
  | illegalFish   -- art. 195 n.º 1 b)
  | saleProceeds  -- art. 195 n.º 1 c)
  | vesselVehicleProducts  -- art. 195 n.º 3 a)
  | other         -- art. 195 n.º 3 b)-f)
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 195-A n.º 1 (vigor 2020-04-14). Seizures that may be replaced by a deposit:
those of art. 195 n.º 1 a), b) and n.º 3 a). -/
def substitutable : Seizure → Bool
  | .gear | .illegalFish | .vesselVehicleProducts => true
  | _ => false

/-- Source: DLR 29/2010/A [decreto] art. 195-A n.º 1 (vigor 2020-04-14). The offender may request the substitution
when the seizure is of a listed kind and the goods are not needed as evidence. -/
def substitutionAllowed (s : Seizure) (neededAsEvidence requested : Bool) : Bool :=
  substitutable s && !neededAsEvidence && requested

/-- Source: DLR 29/2010/A [decreto] art. 195-A n.º 1 (vigor 2020-04-14). The coima basis: the maximum coima of the
imputed contraordenação or, with several, the highest one. -/
def coimaBasis : List Cents → Cents
  | [] => 0
  | m :: ms => max m (coimaBasis ms)

/-- Source: DLR 29/2010/A [decreto] art. 195-A n.ºs 1-2 (vigor 2020-04-14). Deposit in thirds of a cent: one third
of the coima basis or, for a seizure of fish, the fish value if that is higher. -/
def depositThirds (maxCoimas : List Cents) (fishSeizure : Bool) (fishValue : Cents) : Int :=
  if fishSeizure && 3 * fishValue > coimaBasis maxCoimas then 3 * fishValue else coimaBasis maxCoimas

/-- Source: DLR 29/2010/A [decreto] art. 195-A n.º 4 (vigor 2020-04-14). The deposit is kept until the coima is paid
or the offender is acquitted (forfeiture to the Region remaining possible). -/
def depositHeld (coimaPaid acquitted forfeited : Bool) : Bool :=
  !coimaPaid && !acquitted && !forfeited

theorem coimaBasis_ge (m : Cents) (ms : List Cents) (h : m ∈ ms) : m ≤ coimaBasis ms := by
  induction ms with
  | nil => cases h
  | cons a t ih =>
    unfold coimaBasis
    cases h with
    | head => exact Int.le_max_left _ _
    | tail _ h' => exact Int.le_trans (ih h') (Int.le_max_right _ _)

/-- Adding an imputed contraordenação never lowers the deposit. -/
theorem deposit_mono_cons (m : Cents) (ms : List Cents) (f : Bool) (v : Cents) :
    depositThirds ms f v ≤ depositThirds (m :: ms) f v := by
  have h : coimaBasis (m :: ms) = max m (coimaBasis ms) := rfl
  unfold depositThirds
  rw [h]
  generalize coimaBasis ms = b
  have := Int.le_max_right m b
  have := Int.le_max_left m b
  generalize max m b = c at *
  unfold Cents at *
  cases f <;> simp only [Bool.false_and, Bool.true_and, decide_eq_true_eq, Bool.false_eq_true, if_false]
  · omega
  · split <;> split <;> omega

/-- The deposit is never below one third of the highest maximum coima, and for a fish seizure never below the
fish value. -/
theorem deposit_lower_bounds (ms : List Cents) (f : Bool) (v : Cents) :
    coimaBasis ms ≤ depositThirds ms f v ∧ (f = true → 3 * v ≤ depositThirds ms f v) := by
  unfold depositThirds
  generalize coimaBasis ms = b
  unfold Cents at *
  constructor
  · cases f <;> simp only [Bool.false_and, Bool.true_and, decide_eq_true_eq, Bool.false_eq_true, if_false]
    · omega
    · split <;> omega
  · intro hf; subst hf; simp only [Bool.true_and, decide_eq_true_eq]; split <;> omega

/-- Seizures under art. 195 n.º 1 c) (sale proceeds) and n.º 3 b)-f) cannot be replaced. -/
theorem not_substitutable_proceeds (e r : Bool) :
    substitutionAllowed .saleProceeds e r = false ∧ substitutionAllowed .other e r = false := by
  cases e <;> cases r <;> decide

/-! ## Article 196 -/

/-- Source: DLR 29/2010/A [decreto] art. 196 n.º 1 (vigor 2020-04-14). Early sale is possible once the objects are no
longer needed for the investigation, if there is risk of deterioration, convenience of immediate market supply, or
a request of the owner or holder. -/
def earlySaleAllowed (neededForInvestigation deteriorationRisk marketSupply ownerRequest : Bool) : Bool :=
  !neededForInvestigation && (deteriorationRisk || marketSupply || ownerRequest)

/-- Who orders the sale. -/
inductive SaleOrderer where
  | investigatingEntity
  | coimaEntityOrCourt
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 196 n.ºs 1-2 (vigor 2020-04-14). During investigation/instruction the
investigating entity orders the sale; at any other moment, the entity competent for the coima or the court. -/
def saleOrderer (duringInvestigation : Bool) : SaleOrderer :=
  if duringInvestigation then .investigatingEntity else .coimaEntityOrCourt

/-- Source: DLR 29/2010/A [decreto] art. 196 n.ºs 5-6 (vigor 2020-04-14). Seized fish may be donated (to public
entities, IPSS or non-profit/public-utility bodies) when it is undersized, not subject to the landing obligation and
seized in inspection actions, or when its sale is impossible (legal impediment or lack of means). -/
def donationAllowed (undersized landingObligation seizedInInspection saleImpossible : Bool) : Bool :=
  (undersized && !landingObligation && seizedInInspection) || saleImpossible

/-- Source: DLR 29/2010/A [decreto] art. 196 n.º 7 (vigor 2020-04-14). Seized goods are destroyed whenever they
cannot be used without breaching the act. -/
def mustDestroy (usableLawfully : Bool) : Bool := !usableLawfully

/-! ## Article 197-A -/

/-- Source: DLR 29/2010/A [decreto] art. 197-A n.ºs 1-3 (vigor 2020-04-14). The judicial impugnation suspends the
decision only if, within the impugnation period, coima and costs are deposited (or a first-demand bank guarantee is
given); otherwise it is merely devolutive. Days are day numbers. -/
def impugnationSuspensive (coima costs secured : Cents) (securedOn periodEnd : Nat) : Bool :=
  decide (securedOn ≤ periodEnd) && decide (coima + costs ≤ secured)

/-- Depositing only the coima, without the costs, never gives suspensive effect when costs are due. -/
theorem coima_only_not_suspensive (coima costs : Cents) (d e : Nat) (h : 0 < costs) :
    impugnationSuspensive coima costs coima d e = false := by
  unfold impugnationSuspensive
  have : ¬ (coima + costs ≤ coima) := by unfold Cents at *; omega
  simp [this]

/-! ## Article 198 -/

/-- Source: DLR 29/2010/A [decreto] art. 198 n.º 1 (vigor 2024-12-31). A caução is due when the offender is not
domiciled in national territory, unless voluntary payment is admissible and the offender intends to make it. -/
def cautionRequired (domiciledNational voluntaryAdmissible intendsToPay : Bool) : Bool :=
  !domiciledNational && !(voluntaryAdmissible && intendsToPay)

/-- Source: DLR 29/2010/A [decreto] art. 198 n.º 1 (vigor 2024-12-31). Caução in thirds of a cent: one third of the
maximum coima of the imputed contraordenação. -/
def cautionThirds (maxCoima : Cents) : Int := maxCoima

/-- Source: DLR 29/2010/A [decreto] art. 198 n.º 3 (vigor 2024-12-31). Failure to give the caução leads to seizure of
the fishing vessel or transport vehicle, kept until the caução is given, the coima paid or the offender acquitted. -/
def vesselSeized (required given coimaPaid acquitted : Bool) : Bool :=
  required && !given && !coimaPaid && !acquitted

/-- With one imputed contraordenação and no fish seizure, the 195-A deposit equals the 198 caução. -/
theorem deposit_eq_caution_single (m v : Cents) :
    depositThirds [m] false v = cautionThirds (max m 0) := by
  simp [depositThirds, coimaBasis, cautionThirds]

/-- A non-domiciled offender for whom voluntary payment is not admissible always owes the caução. -/
theorem caution_when_no_voluntary (p : Bool) : cautionRequired false false p = true := by
  cases p <;> rfl

/-! ## Article 199 -/

/-- Calendar-month addition, day clamped to the end of the target month (reading, see header). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DLR 29/2010/A [decreto] art. 199 n.º 1 (vigor 1900-01-01). Last day to claim seized goods or sums: two
months from the notification of the order to hand them over. -/
def claimDeadline (notification : Date) : Date := addMonths notification 2

/-- Source: DLR 29/2010/A [decreto] art. 199 n.ºs 1-2 (vigor 1900-01-01). Goods and sums are forfeited to the Region
if not claimed by the deadline, the notification having carried the warning of n.º 2. -/
def forfeited (notification : Date) (warned : Bool) (claimedOn : Option Date) (today : Date) : Bool :=
  warned && decide (claimDeadline notification < today) &&
    match claimedOn with
    | none => true
    | some c => decide (claimDeadline notification < c)

example : claimDeadline ⟨2024, 12, 31⟩ = ⟨2025, 2, 28⟩ := by decide

/-- A claim made on or before the deadline always prevents forfeiture. -/
theorem timely_claim_saves (n : Date) (w : Bool) (c t : Date) (h : c ≤ claimDeadline n) :
    forfeited n w (some c) t = false := by
  unfold forfeited
  have : ¬ (claimDeadline n < c) := by
    show ¬ ((claimDeadline n).key < c.key); exact Nat.not_lt.mpr h
  simp [this]

/-! ## Article 202 -/

/-- Port classes of the Sistema Portuário dos Açores. -/
inductive PortClass where
  | A | B | C | D
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 202 n.ºs 1-2 (vigor 2026-01-04). Class D ports are under the port authority of
the regional fisheries department (unless another entity is designated by despacho); the fishing areas of class A, B
and C ports are núcleos de pesca. -/
def fisheriesDeptIsPortAuthority (c : PortClass) (otherEntityDesignated : Bool) : Bool :=
  c == .D && !otherEntityDesignated

/-- Source: DLR 29/2010/A [decreto] art. 202 n.º 2 (vigor 2026-01-04). The fishing areas of class A, B, C ports are
núcleos de pesca. -/
def isNucleoDePesca (c : PortClass) : Bool := c != .D

/-- Source: DLR 29/2010/A [decreto] art. 202 n.º 6 (vigor 2026-01-04). A vessel is abandoned when it has been
inoperable in a port or núcleo for more than 90 days without the owner or shipowner asking for a parking
authorization. Days are day numbers. -/
def abandoned (inoperableSince today : Nat) (parkingRequested : Bool) : Bool :=
  !parkingRequested && decide (inoperableSince + 90 < today)

/-- Source: DLR 29/2010/A [decreto] art. 202 n.º 8 (vigor 2026-01-04). After 90 days have elapsed from the notification
of the owner or shipowner, the department may dismantle, demolish or remove the abandoned vessel. -/
def dismantlingAllowed (isAbandoned : Bool) (notification today : Nat) : Bool :=
  isAbandoned && decide (notification + 90 < today)

/-- Liable persons. -/
inductive Person where
  | owner | shipowner | master | other
  deriving DecidableEq, Repr

/-- Source: DLR 29/2010/A [decreto] art. 202 n.º 7 (vigor 2026-01-04). The owner, the shipowner and the master
(mestre ou arrais) are liable for breaches of the edital and for the abandonment. -/
def liableForAbandonment : Person → Bool
  | .other => false
  | _ => true

/-- Source: DLR 29/2010/A [decreto] art. 202 n.º 9 (vigor 2026-01-04). The costs of dismantling are charged to the
owner or shipowner only (not to the master). -/
def bearsDismantlingCosts : Person → Bool
  | .owner | .shipowner => true
  | _ => false

/-- The master is liable for the abandonment (n.º 7) but is not charged the dismantling costs (n.º 9). -/
theorem master_liable_not_charged : liableForAbandonment .master = true ∧ bearsDismantlingCosts .master = false :=
  ⟨rfl, rfl⟩

/-- A vessel cannot lawfully be dismantled earlier than 182 days after it became inoperable, if the notification
is made only once it is abandoned. -/
theorem earliest_dismantling (s n t : Nat) (p : Bool)
    (hn : abandoned s n p = true) (ht : dismantlingAllowed (abandoned s n p) n t = true) : s + 182 ≤ t := by
  unfold dismantlingAllowed abandoned at *
  simp at hn ht
  omega

/-! ## Article 210 -/

/-- Source: DLR 29/2010/A [decreto] art. 210 (vigor 1900-01-01). Entry into force 30 days after publication
(Diário da República of 2010-11-09), counting from the day after publication. -/
def entryIntoForce : Date := Date.addDays ⟨2010, 11, 9⟩ 30

theorem entryIntoForce_date : entryIntoForce = ⟨2010, 12, 9⟩ := by decide

end Law.Acts.DLR_29_2010_A.P021
