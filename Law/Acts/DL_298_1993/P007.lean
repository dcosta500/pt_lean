import Law.Common

/-!
# Decreto-Lei n.º 298/93 (regime da operação portuária) — batch 007

## Articles formalized
Context `corpo`: 11 (share capital by port, multi-port sum and ceiling), 12 (derogation from
the equipment requirement), 13 n.º 2 to 4 (application, 20-day opinion request, 3-month deadline), 14 (caução: exemption,
imputation, amount, fixed caução for companies to be constituted), 16 (provisional licence, 3 months + one 30-day
extension), 18 n.º 2 (mandatory revocation grounds), 23 (insurance policy deadline), 29 (75-year concession ceiling,
doubled caução in the last five years), 31 (coima frames), 33 (accessory interdiction up to two years), 34 (60/40 split
of coimas), 35 (deemed licence of existing companies, 3–6 month regulatory period, 10-day alvará).
Triaged: art. 36 (superseded, expired 1995-06-30). See `results/triage/DL_298_1993_007.jsonl`.

## Modelling choices and readings
* Periods counted from an event are checked at both ends: an act dated before the event is refused
  (art. 23).
* Money is in escudos (`Escudos := Int`), as in the text; no euro conversion is made. "10000 contos" is
  10 000 000$00 (1 conto = 1 000$00, unit convention).
* Month periods: `addMonths t k` keeps the day, clamped to the last day of the target month. Day periods: `Date.addDays`.
  The last day of a period counts (`act ≤ deadline`). The statute does not say how periods are counted; this is a reading.
* Art. 11: "Douro e Leixões" and "Setúbal e Sesimbra" are one port each, as the text lists them. Each "outro porto"
  carries an identifier. The list of ports is assumed to have no repetitions (caller's responsibility).
* Art. 14 n.º 3: 1/12 of the port fees and 20 % of the capital are truncated to the escudo (the text gives no rounding).
* Art. 16 n.º 2 / art. 23 n.º 2: the extension request is "anterior ao termo daquele prazo"; read as made on or
  before the last day of the period, with "pedido fundamentado" a `Bool` input.
* Art. 18 n.º 2 c) "reiteradamente" and art. 12's conditions are judgment facts (`Bool` inputs).
* Art. 29 n.º 2: years of a concession are numbered 1..term; year k is in "os últimos cinco anos" iff term − 5 < k.

## Findings
* Art. 14 n.ºs 1 and 2: n.º 1 exempts whoever has already lodged a caução «de montante superior ao
  exigido», and n.º 2 imputes one «de montante inferior ao exigido» to the amount due. A caução
  equal to the required amount is in neither (`caucaoDue_equal_gap`). Only this gap in the words is
  claimed. That the full amount is due again is not: if n.º 2 deducts a lower caução, it deducts an
  equal one all the more, and nothing is left to lodge. `caucaoDue` encodes the words as printed
  (`caucaoDue_literal_around_required`).
* `art13_art16_deadlines_differ`: depends on the reading. The requirements left for after the
  licensing (art. 13 n.º 2) must be met «nos três meses posteriores ao licenciamento» (art. 13
  n.º 4) and «nos três meses posteriores à data da notificação registada ou oficializada do
  licenciamento ao requerente, salvo uma única prorrogação de 30 dias» (art. 16 n.º 2).
  - the two periods are separate, one from the licensing and the other from its notification: the
    same requirements have two deadlines;
  - art. 16, which governs the cases «a que se refere o n.º 2 do artigo 13.º» (n.º 1), says from
    when the period of art. 13 n.º 4 runs and when it may be extended: there is one deadline, that
    of art. 16 n.º 2. No defect.

## Notes (not findings)
* Art. 11 n.º 2: the ceiling is consistent with n.º 1 (no single port exceeds it, `requiredCapital_eq_min`); it binds
  e.g. for Lisboa + Douro e Leixões + Sines (`ceiling_binds`).
* Art. 31 n.º 1 e) refers to "o seguro a que se refere o artigo 22.º"; the insurance is imposed by art. 23, which covers
  the risks of art. 22. The reference still identifies the insurance; no rule changes.
* Art. 31 n.º 2 cites "artigo 19.º" while n.º 1 d) cites "n.os 2 e 3 do artigo 19.º"; art. 19 n.º 1 lists rights only,
  so the scope is the same. The fixed 250 000$00 lies inside both frames (`first_cooperation_within_frames`).
* Art. 29 n.º 2 doubles "a caução anual a que se refere o n.º 1 do artigo 14.º" (the licensing caução) for concessions.

## Left out
Art. 13 n.º 1 (general eligibility by reference), art. 18 n.º 1 (revocation "nos termos gerais"), art. 34 n.º 1
(competence), art. 36 (triaged).
-/

namespace Law.Acts.DL_298_1993.P007

open Law

/-- Amounts in escudos, as in the 1993 text. -/
abbrev Escudos := Int

/-! ## Calendar helpers -/

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same month and day `n` years later, clamped to the last day of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-! ## Art. 11 — share capital -/

/-- The ports listed in art. 11 n.º 1; `outro i` is any other port, identified by `i`. -/
inductive Port
  | aveiro | douroLeixoes | lisboa | setubalSesimbra | sines | outro (id : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 298/1993 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Paid-up capital required per port, in escudos. -/
def portCapital : Port → Escudos
  | .aveiro => 50000000
  | .douroLeixoes => 200000000
  | .lisboa => 200000000
  | .setubalSesimbra => 75000000
  | .sines => 150000000
  | .outro _ => 25000000

/-- Source: DL 298/1993 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Ceiling of the multi-port capital requirement. -/
def multiPortCeiling : Escudos := 500000000

/-- Source: DL 298/1993 [corpo] art. 11 n.º 1 e 2 (vigor 1900-01-01). Capital required for licensing in the listed
ports: one port, its own amount; more than one, the sum capped at 500 000 000$00. -/
def requiredCapital (ports : List Port) : Escudos :=
  let s := (ports.map portCapital).sum
  if ports.length ≤ 1 then s else min s multiPortCeiling

/-- Source: DL 298/1993 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The capital requirement for licensing and activity
is met when the paid-up capital reaches the required amount. -/
def meetsCapital (paidUp : Escudos) (ports : List Port) : Prop := requiredCapital ports ≤ paidUp

theorem portCapital_le_ceiling (p : Port) : portCapital p ≤ multiPortCeiling := by
  cases p <;> simp only [portCapital, multiPortCeiling] <;> decide

/-- n.º 1 and n.º 2 agree: the requirement is always `min (sum) ceiling`, the ceiling never cuts a single port. -/
theorem requiredCapital_eq_min (ps : List Port) :
    requiredCapital ps = min (ps.map portCapital).sum multiPortCeiling := by
  unfold requiredCapital
  match ps with
  | [] => decide
  | [p] =>
    have h := portCapital_le_ceiling p
    simp [Int.min_eq_left h]
  | _ :: _ :: _ => simp

/-- The ceiling binds: Lisboa + Douro e Leixões + Sines would sum to 550 000 000$00. -/
theorem ceiling_binds :
    ([Port.lisboa, .douroLeixoes, .sines].map portCapital).sum = 550000000 ∧
    requiredCapital [Port.lisboa, .douroLeixoes, .sines] = 500000000 := by decide

/-! ## Art. 12 — derogation from the equipment requirement (art. 9 n.º 3 c)) -/

/-- Facts the port authority must assess (judgment inputs). -/
structure DerogationFacts where
  lowTrafficMakesInvestmentUnviable : Bool
  manifestInterestForPort : Bool
  usableEquipmentAvailableInPort : Bool

/-- Source: DL 298/1993 [corpo] art. 12 (vigor 1900-01-01). A derogation from the own-equipment requirement may be
granted only if low cargo traffic makes the investment unviable, the activity is of manifest interest for the port,
and usable equipment is available there. -/
def derogationAllowed (f : DerogationFacts) : Bool :=
  f.lowTrafficMakesInvestmentUnviable && f.manifestInterestForPort && f.usableEquipmentAvailableInPort

/-- Source: DL 298/1993 [corpo] art. 12 (vigor 1900-01-01). End of a derogation granted on `start` for one year and
renewed `renewals` times by equal periods. -/
def derogationEnd (start : Date) (renewals : Nat) : Date := addYears start (1 + renewals)

/-! ## Art. 13 and 16 — application and provisional licence -/

/-- Source: DL 298/1993 [corpo] art. 13 n.º 2 (vigor 1900-01-01). An application may be filed for a legal person to be
constituted, or by a constituted company deferring another access requirement; in both cases a provisional licence
follows (art. 16 n.º 1). -/
def deferredRequirements (toBeConstituted defersRequirement : Bool) : Bool := toBeConstituted || defersRequirement

/-- Source: DL 298/1993 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Last day for the port authority to send a copy of
the application to the Instituto do Trabalho Portuário for an opinion. -/
def itpCopyDeadline (receipt : Date) : Date := receipt.addDays 20

/-- Source: DL 298/1993 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Deferred requirements must be fulfilled within three
months after the licensing. -/
def art13Deadline (licensing : Date) : Date := addMonths licensing 3

/-- Source: DL 298/1993 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Deadline to fulfil the missing requirements: three
months after the registered notification of the licensing, plus 30 days if a reasoned extension request was made by
the end of that period (one extension only). `request` is the date of the request and whether it was reasoned. -/
def art16Deadline (notification : Date) (request : Option (Date × Bool)) : Date :=
  let base := addMonths notification 3
  match request with
  | some (r, reasoned) => if reasoned && decide (r ≤ base) then base.addDays 30 else base
  | none => base

/-- Source: DL 298/1993 [corpo] art. 16 n.º 1 e 2 (vigor 1900-01-01). The definitive licence may be issued for a
provisional licensee only if the missing requirements were fulfilled by the art. 16 deadline. -/
def definitiveLicenceIssuable (notification fulfilment : Date) (request : Option (Date × Bool)) : Prop :=
  fulfilment ≤ art16Deadline notification request

/-- Finding that depends on the reading: if the periods of art. 13 n.º 4 and art. 16 n.º 2 are
separate, the same requirements have different deadlines. Licensed 2024-01-10, notified 2024-01-20,
requirements fulfilled 2024-04-15: late under art. 13 n.º 4, in time under art. 16 n.º 2 even
without the extension; with a reasoned extension, 2024-05-15 is also in time under art. 16. No
defect if art. 16 n.º 2 specifies the period of art. 13 n.º 4. -/
theorem art13_art16_deadlines_differ :
    art13Deadline ⟨2024, 1, 10⟩ < ⟨2024, 4, 15⟩ ∧
    definitiveLicenceIssuable ⟨2024, 1, 20⟩ ⟨2024, 4, 15⟩ none ∧
    definitiveLicenceIssuable ⟨2024, 1, 20⟩ ⟨2024, 5, 15⟩ (some (⟨2024, 4, 1⟩, true)) := by
  unfold definitiveLicenceIssuable; decide

/-! ## Art. 14 — caução -/

/-- Source: DL 298/1993 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Annual caução: 1/12 of the port fees paid in the
previous calendar year, or 20 % of the share capital in the first year of activity (truncated to the escudo). -/
def requiredCaucao (firstYear : Bool) (prevYearPortFees shareCapital : Escudos) : Escudos :=
  if firstYear then shareCapital * 20 / 100 else prevYearPortFees / 12

/-- Source: DL 298/1993 [corpo] art. 14 n.º 1 e 2 (vigor 1900-01-01). Caução still to be lodged with the application,
given an existing caução (if any) lodged for a private-use concession or licence: none if the existing one is higher,
the difference if it is lower; an equal one is in neither number (first reading, see Findings). -/
def caucaoDue (required : Escudos) (existing : Option Escudos) : Escudos :=
  match existing with
  | none => required
  | some e => if required < e then 0 else if e < required then required - e else required

/-- Source: DL 298/1993 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Caução for the art. 13 n.º 2 case (requirements
deferred): 10 000 contos, returned whether the licence is granted or refused. -/
def deferredRequirementsCaucao : Escudos := 10000000

/-- Finding, in the words only: an existing caução equal to the required amount is neither
«superior» (n.º 1) nor «inferior» (n.º 2), so to the letter it gives no relief. It is not the effect
of the law, since an equal amount is imputed like a lower one. -/
theorem caucaoDue_equal_gap (r : Escudos) : caucaoDue r (some r) = r := by
  simp [caucaoDue]

/-- To the letter, an existing caução 1$00 below the required amount leaves 1$00 to lodge, an equal
one the whole amount, and one 1$00 above it nothing. It shows the gap at the equal amount, not what
is due. -/
theorem caucaoDue_literal_around_required (r : Escudos) (h : 2 ≤ r) :
    caucaoDue r (some (r - 1)) = 1 ∧ caucaoDue r (some r) = r ∧ caucaoDue r (some (r + 1)) = 0 ∧
    caucaoDue r (some (r - 1)) < caucaoDue r (some r) := by
  unfold Escudos at *
  have h1 : ¬ r < r - 1 := by omega
  have h2 : r - 1 < r := by omega
  have h3 : r < r + 1 := by omega
  have e1 : caucaoDue r (some (r - 1)) = 1 := by simp only [caucaoDue, if_neg h1, if_pos h2]; unfold Escudos; omega
  have e2 : caucaoDue r (some r) = r := caucaoDue_equal_gap r
  have e3 : caucaoDue r (some (r + 1)) = 0 := by simp [caucaoDue, h3]
  refine ⟨e1, e2, e3, ?_⟩
  rw [e1, e2]; omega

/-! ## Art. 18 — mandatory revocation -/

/-- Facts relevant to art. 18 n.º 2. -/
structure RevocationFacts where
  /-- a): date of the authority's notification that access/exercise conditions are no longer met, if any. -/
  lossNotified : Option Date
  /-- a): date on which the conditions were restored, if any. -/
  restoredOn : Option Date
  /-- b): start of a period without own activity, if any, and whether it is due to force majeure. -/
  inactiveSince : Option Date
  inactivityForceMajeure : Bool
  /-- c): reiterated breach of legal or contractual obligations (judgment). -/
  reiteratedBreach : Bool
  /-- d): conviction for anticompetitive practices. -/
  anticompetitiveConviction : Bool

/-- Source: DL 298/1993 [corpo] art. 18 n.º 2 (vigor 1900-01-01). The port authority must revoke the licence on
`today` if: a) conditions lost and not restored within two months of notification; b) no own activity for more than six
months, not due to force majeure; c) reiterated breach; d) conviction for anticompetitive practices. -/
def mustRevoke (f : RevocationFacts) (today : Date) : Prop :=
  (match f.lossNotified with
    | some n =>
      addMonths n 2 < today ∧ (match f.restoredOn with
        | some r => addMonths n 2 < r
        | none => True)
    | none => False) ∨
  (match f.inactiveSince with
    | some s => addMonths s 6 < today ∧ f.inactivityForceMajeure = false
    | none => False) ∨
  f.reiteratedBreach = true ∨ f.anticompetitiveConviction = true

/-! ## Art. 23 — insurance policy -/

/-- Source: DL 298/1993 [corpo] art. 23 n.º 1 e 2 (vigor 1900-01-01). The policy is sent in time if within 30 days
after the licensing, or within 30 days after notification of the licensing, extendable once by 30 days on a reasoned
request made within that period (art. 16 regime). -/
def policyInTime (licensing notification submission : Date) (request : Option (Date × Bool)) : Prop :=
  licensing ≤ submission ∧ (submission ≤ licensing.addDays 30 ∨
  (let base := notification.addDays 30
   match request with
   | some (r, reasoned) =>
     submission ≤ (if reasoned && decide (r ≤ base) then base.addDays 30 else base)
   | none => submission ≤ base))

/-! ## Art. 29 — concession term -/

/-- Source: DL 298/1993 [corpo] art. 29 n.º 1 (vigor 2024-11-30). A cargo-handling concession term is valid if it
matches the amortization and remuneration period of the invested capital (judgment) and does not exceed 75 years. -/
def concessionTermValid (years : Nat) (matchesAmortizationPeriod : Bool) : Prop :=
  matchesAmortizationPeriod = true ∧ years ≤ 75

/-- Source: DL 298/1993 [corpo] art. 29 n.º 2 (vigor 2024-11-30). Multiplier of the annual caução of art. 14 n.º 1 in
year `k` (1-based) of a concession of `term` years: doubled in the last five years. -/
def caucaoMultiplier (term k : Nat) : Nat := if term - 5 < k then 2 else 1

/-- For a concession of at most five years, the caução is doubled throughout. -/
theorem short_concession_always_doubled (term k : Nat) (ht : term ≤ 5) (hk : 1 ≤ k) :
    caucaoMultiplier term k = 2 := by
  unfold caucaoMultiplier; split <;> omega

/-! ## Art. 31, 33, 34 — sanctions -/

inductive Offender | singular | colectiva
  deriving DecidableEq, Repr

/-- Infractions listed in art. 31 n.º 1. -/
inductive Infraction
  | exclusiveViolation      -- a) art. 7 exclusive
  | safetyConditions        -- b)
  | unauthorizedUse         -- c)
  | cooperationDuties       -- d) art. 19 n.os 2 e 3
  | caucaoOrInsurance       -- e)
  deriving DecidableEq, Repr

/-- Source: DL 298/1993 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Minimum coima, in escudos. -/
def coimaMin : Escudos := 50000

/-- Source: DL 298/1993 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Maximum coima by offender, in escudos. -/
def coimaMax : Offender → Escudos
  | .singular => 500000
  | .colectiva => 6000000

/-- Source: DL 298/1993 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Fixed coima for the first breach of the
cooperation duties of art. 19. -/
def firstCooperationCoima : Escudos := 250000

/-- Source: DL 298/1993 [corpo] art. 31 n.º 1 e 2 (vigor 1900-01-01). A coima amount is lawful: fixed 250 000$00 for a
first cooperation infraction, otherwise within the frame for the offender. -/
def coimaLawful (o : Offender) (i : Infraction) (firstOffence : Bool) (amount : Escudos) : Prop :=
  if i = .cooperationDuties ∧ firstOffence = true then amount = firstCooperationCoima
  else coimaMin ≤ amount ∧ amount ≤ coimaMax o

instance (o : Offender) (i : Infraction) (b : Bool) (a : Escudos) : Decidable (coimaLawful o i b a) := by
  unfold coimaLawful; infer_instance

theorem first_cooperation_within_frames (o : Offender) :
    coimaMin ≤ firstCooperationCoima ∧ firstCooperationCoima ≤ coimaMax o := by
  cases o <;> decide

/-- Source: DL 298/1993 [corpo] art. 33 (vigor 1900-01-01). The accessory interdiction from acting as a stevedoring
company in national ports may last at most two years (24 months). -/
def interdictionLawful (months : Nat) : Prop := months ≤ 24

/-- Source: DL 298/1993 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Share of coima proceeds to the State, milli-percent. -/
def stateShare : Rate := 60000

/-- Source: DL 298/1993 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Share of coima proceeds to the port authority. -/
def portAuthorityShare : Rate := 40000

theorem shares_exhaust (total : Escudos) :
    scaled total stateShare + scaled total portAuthorityShare = total * 100000 := by
  simp only [scaled, stateShare, portAuthorityShare]; omega

/-! ## Art. 35 — existing port operators -/

/-- Source: DL 298/1993 [corpo] art. 35 n.º 2 (vigor 1900-01-01). The proof period set by the regulations of art. 13
n.º 1 must be between three and six months. -/
def proofPeriodLawful (months : Nat) : Prop := 3 ≤ months ∧ months ≤ 6

/-- Source: DL 298/1993 [corpo] art. 35 n.º 1 (vigor 1900-01-01). An existing port-operation company is deemed licensed
(within its title) iff it proves to the port authority that it meets the requirements of art. 13 n.º 1. -/
def deemedLicensed (provedRequirements : Bool) : Bool := provedRequirements

/-- Source: DL 298/1993 [corpo] art. 35 n.º 3 (vigor 1900-01-01). Last day to issue the alvará after the proof. -/
def alvaraDeadline (proof : Date) : Date := proof.addDays 10

end Law.Acts.DL_298_1993.P007
