import Law.Common

/-!
# Varios batch 2020: agricultural credit lines (DL 238/1995, DL 298/1998), drug-residue coimas (DL 32-A/1997),
# municipal veterinarians (DL 116/1998), alarm systems (DL 297/1999), pensions regulation deadline (DL 9/1999),
# agricultural cooperatives (DL 335/1999), a consultative council (DL 67/2001), tractor seats and scope (DL 3/2002)

## Articles formalized
* DL 238/1995 art. 4 (one-year deferral of repayments and bonuses after the moratorium), art. 10 (interest-rate
  bonus table 10/8/6/4 % capped by the nominal rate; up to four equal annual repayments, first one year after use).
* DL 32-A/1997 art. 5 (coima frames, natural / legal person; negligence and attempt), art. 7 n.º 3 (40/60 split).
* DL 116/1998 art. 5 (60 % municipality / 40 % MADRP pay split), art. 7 (30-day process, effects from posse).
* DL 298/1998 art. 3 (1-year term, bonus = 20 % of the lower of reference and lending rate, aid cap), art. 3-A
  (50 % for family-farming entities financing at most 5 000 €), art. 5 (consequences of breach, 1-year suspension).
* DL 297/1999 art. 6 (communication duty, 3-hour switch-off), art. 12 (offences and coima frames, halved for natural
  persons), art. 13 (60/20/20 split), art. 14 (10-day reply, voluntary payment at the minimum), art. 15 (90 days).
* DL 9/1999 art. 5 (one-year deadline to approve regulations).
* DL 335/1999 art. 6 (minimum capital 5 000 €, minimum entry 100 €, one entry per section), art. 11 with the anexo map
  (statutory audit after two consecutive years beyond two of three limits), art. 12 (investment reserve ≥ 40 % of
  third-party surplus), art. 15 (2/3 of votes cast), art. 23 (tacit certification after 60 days).
* DL 67/2001 art. 5 (quarterly ordinary sessions; extraordinary on the president's initiative or 1/3 of members).
* DL 3/2002 anexo art. 1 (scope of chapter I), art. 4 (passenger-seat dimensions), art. 5 (scope of chapter II).

## Modelling choices and readings
* Money in `Cents`, escudo amounts of 1995–1999 as natural numbers of escudos (`Nat`), not converted.
  Rates in milli-percent (`Rate`); products of two rates are kept exact (units of 10⁻⁵ milli-percent), no rounding.
* "um ano" periods: `addOneYear` keeps day and month; 29 February falls back to 28 February in a common year
  (the statutes do not say). Day periods use `Date.addDays`, the start day not counted (calendar days; whether CPA
  rules on business days apply is outside the text).
* DL 238/1995 art. 10 n.º 3: the bonus of year `k` is `min(table k, nominal)`; years beyond the fourth get none.
  N.º 5 "até quatro anuidades de igual montante": a plan of `n ∈ {1..4}` equal annuities, the k-th due `k` years
  after the planned use.
* DL 32-A/1997 art. 5: «de 100000$00 a 750000$00 ou até 9000000$00, consoante o agente seja pessoa singular ou
  colectiva» is read as a shared minimum of 100 000$00 with maximum 750 000$00 (natural) or 9 000 000$00 (legal).
* DL 298/1998 art. 3 n.º 2: «excepto se esta for superior à taxa activa» → the 20 % applies to
  `min(reference, lending)`. Art. 3-A: "majorado para 50 %" replaces the 20 % by 50 % (same base); "não
  ultrapasse o limite anual de 5000 €" is read on the entity's financing in the year (`≤ 500000` cents).
  N.º 4–5: the Reg. (CE) 1535/2007 thresholds are a parameter `cap`.
* DL 297/1999 art. 12 n.º 3: natural-person frames are exactly half (all amounts are even). Art. 14 n.º 4: a
  voluntary payment requested within the 10-day reply period is settled at the minimum of the applicable frame.
  Art. 15: the date of entry into force is a parameter.
* DL 335/1999 art. 11: «ultrapassam» is strict (`>`); the obligation arises in a year when that year and the
  previous one each exceed at least two of the three limits of the map. Art. 15: "dois terços dos votos expressos"
  is `3·favour ≥ 2·cast`.
* DL 3/2002 art. 1: «compreendida entre 6 km/h e 40 km/h» is read inclusively.

## Findings
* DL 297/1999 art. 6 n.º 1 (depends on the reading) subjects «dispositivos de alarme que possuam
  sirene» to communication to the police, and art. 12 n.º 1 c) makes a contra-ordenação only of
  «sirene exterior sem comunicação». If «sirene» in art. 6 n.º 1 covers interior sirens (the text
  has no qualifier), installing one without communicating it breaches the duty and falls under no
  alínea of art. 12 n.º 1 (`interior_siren_breach_unsanctioned`), which is taken as the exhaustive
  list of offences of the diploma (art. 14 n.º 7 refers only to the general regime); a duty without
  a coima may still be a choice of the legislator. If «sirene» is the exterior one, as in art. 12
  n.º 1 c), duty and sanction coincide.

## Notes (not findings)
* DL 3/2002: chapter I (track ≥ 1250 mm) and chapter II (track < 1150 mm of the larger-tyre axle) cannot both
  apply to a tractor with a single track value (`chapters_disjoint_same_track`).
* DL 238/1995 art. 10: the bonus never exceeds the nominal rate and is non-increasing over the years
  (`bonus238_le_nominal`, `bonus238_antitone`).
* DL 298/1998 art. 3-A only ever raises the bonus (`bonus298_family_ge`).
* DL 32-A/1997 art. 7 n.º 1, n.º 2 and DL 297/1999 art. 14 n.ºs 1–2, 5–7 are procedural/competence rules and are
  only described; DL 116/1998 art. 5 n.ºs 2–4 are budget allocation rules without a decidable condition.

## Left out
Which credit operations fall under DL 238/1995 art. 1 (an input), the content of the alarm communication form
(art. 6 n.º 3 fields are `Bool` inputs), the de minimis thresholds of Reg. 1535/2007 (parameter), DL 3/2002 art. 4
n.ºs 3–4 ("adequados" apoios, stuffing: `Bool` inputs).
-/

namespace Law.Acts.Varios.P2020

open Law

/-! ## Shared helpers -/

/-- Same day and month one year later; 29 February maps to 28 February in a common year (reading). -/
def addOneYear (t : Date) : Date :=
  if t.m = 2 ∧ t.d = 29 ∧ Date.isLeap (t.y + 1) = false then ⟨t.y + 1, 2, 28⟩ else ⟨t.y + 1, t.m, t.d⟩

/-- `k` years later (iterated `addOneYear`). -/
def addYears (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => addOneYear (addYears t k)

/-! ## DL 238/1995 -/

/-- Source: DL 238/1995 [corpo] art. 4 (vigor 1900-01-01). Repayments and bonuses of the art. 1 credit operations
falling due on or after the start of the moratorium are deferred by one year; earlier ones are unchanged. -/
def deferred238 (moratoriumStart due : Date) : Date :=
  if moratoriumStart ≤ due then addOneYear due else due

/-- Source: DL 238/1995 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Bonus table by year of the loan (milli-percent):
1.º 10 %, 2.º 8 %, 3.º 6 %, 4.º 4 %, none afterwards. -/
def bonusTable238 : Nat → Rate
  | 1 => 10000
  | 2 => 8000
  | 3 => 6000
  | 4 => 4000
  | _ => 0

/-- Source: DL 238/1995 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Bonus of year `k`: the table rate, unless the
nominal rate is lower, in which case the bonus equals the nominal rate. -/
def bonus238 (k : Nat) (nominal : Rate) : Rate := min (bonusTable238 k) nominal

/-- Source: DL 238/1995 [corpo] art. 10 n.º 1 e 2 (vigor 1900-01-01). Interest of one period on the outstanding
capital at the contracted rate, paid at the repayment date (exact, units of 10⁻⁵ cent). -/
def interest238 (outstanding : Cents) (nominal : Rate) : Int := scaled outstanding nominal

/-- Source: DL 238/1995 [corpo] art. 10 n.º 5 (vigor 1900-01-01). A repayment plan: `n` equal annuities, with
`1 ≤ n ≤ 4`, each of the same amount, together repaying the capital. -/
def validPlan238 (capital : Cents) (n : Nat) (annuity : Cents) : Prop :=
  1 ≤ n ∧ n ≤ 4 ∧ annuity * n = capital

/-- Source: DL 238/1995 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Due date of the k-th annuity (k ≥ 1): the first
falls one year after the planned use of the credit, the next ones yearly. -/
def annuityDue238 (plannedUse : Date) (k : Nat) : Date := addYears plannedUse k

theorem bonus238_le_nominal (k : Nat) (r : Rate) : bonus238 k r ≤ r := by
  unfold bonus238 Rate at *; omega

theorem bonus238_antitone (k : Nat) (r : Rate) (hk : 1 ≤ k) : bonus238 (k + 1) r ≤ bonus238 k r := by
  unfold bonus238 bonusTable238 Rate at *
  rcases k with _ | _ | _ | _ | _ | k <;> simp_all <;> omega

/-! ## DL 32-A/1997 -/

/-- Source: DL 32-A/1997 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Coima frame in escudos for breach of arts. 1
and 2: 100 000$00 to 750 000$00 (natural person) or up to 9 000 000$00 (legal person). -/
def frame32A (legalPerson : Bool) : Nat × Nat :=
  if legalPerson then (100000, 9000000) else (100000, 750000)

/-- Source: DL 32-A/1997 [decreto] art. 5 n.º 1 e 2 (vigor 1900-01-01). A coima `c` is admissible if within the frame;
the offence is punishable when intentional, negligent, or attempted. -/
def admissible32A (legalPerson : Bool) (c : Nat) : Prop :=
  (frame32A legalPerson).1 ≤ c ∧ c ≤ (frame32A legalPerson).2

/-- Source: DL 32-A/1997 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Negligence and attempt are punishable. -/
def punishable32A (intentional negligent attempt : Bool) : Bool := intentional || negligent || attempt

/-- Source: DL 32-A/1997 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Revenue from coimas: 40 % to the SNS and 60 % to
the inspecting body (INFARMED, DGS, DGV or DGFCQA), exact (units of 10⁻⁵ cent). -/
def split32A (x : Cents) : Int × Int := (scaled x 40000, scaled x 60000)

theorem split32A_total (x : Cents) : (split32A x).1 + (split32A x).2 = scaled x 100000 := by
  simp only [split32A, scaled]; omega

/-! ## DL 116/1998 -/

/-- Source: DL 116/1998 [corpo] art. 5 n.º 1 (vigor 2019-08-13). Monthly pay of a municipal veterinarian: 60 % borne
by the municipality, 40 % by the MADRP (exact, units of 10⁻⁵ cent). -/
def paySplit116 (monthly : Cents) : Int × Int := (scaled monthly 60000, scaled monthly 40000)

theorem paySplit116_total (x : Cents) : (paySplit116 x).1 + (paySplit116 x).2 = scaled x 100000 := by
  simp only [paySplit116, scaled]; omega

/-- Source: DL 116/1998 [corpo] art. 7 n.º 2 (vigor 2019-08-13). Deadline for the regional services to organise the
process recognising the MADRP-paid remuneration: 30 days from the taking of office (posse). -/
def processDeadline116 (posse : Date) : Date := posse.addDays 30

/-- Source: DL 116/1998 [corpo] art. 7 n.º 2 (vigor 2019-08-13). Once recognised by ministerial despacho, the right
to the MADRP-paid remuneration takes effect from the posse, whatever the date of the despacho. -/
def effectsFrom116 (posse _despacho : Date) : Date := posse

/-! ## DL 298/1998 -/

/-- Source: DL 298/1998 [corpo] art. 3 n.º 1 (vigor 2008-06-09). The maturity of the credit may not exceed one year
from the first (or only) use. -/
def termOk298 (firstUse maturity : Date) : Prop := maturity ≤ addOneYear firstUse

/-- Source: DL 298/1998 [corpo] art. 3-A (vigor 2021-11-10). Bonus level (milli-percent of the base rate): 50 % for
an entity holding the family-farming status title (DL 64/2018) whose annual financing does not exceed 5 000 €;
otherwise the 20 % of art. 3 n.º 2. -/
def level298 (familyFarming : Bool) (annualFinancing : Cents) : Rate :=
  if familyFarming ∧ annualFinancing ≤ 500000 then 50000 else 20000

/-- Source: DL 298/1998 [corpo] art. 3 n.º 2 (vigor 2008-06-09). Bonus = level × reference rate (DL 359/89) in force
at the concession, or × the lending rate of the bank if the reference rate is higher (exact, 10⁻⁵ milli-percent). -/
def bonus298 (familyFarming : Bool) (annualFinancing : Cents) (reference lending : Rate) : Int :=
  level298 familyFarming annualFinancing * min reference lending

/-- Source: DL 298/1998 [corpo] art. 3 n.º 4 e 5 (vigor 2008-06-09). The aid over three fiscal years, cumulated with
other de minimis aid under Reg. (CE) 1535/2007, may not exceed the threshold `cap` of art. 3 n.ºs 2–3 of that
Regulation (parameter). -/
def aidOk298 (aidThisScheme otherDeMinimis cap : Cents) : Prop := aidThisScheme + otherDeMinimis ≤ cap

theorem bonus298_family_ge (f : Bool) (a : Cents) (r l : Rate) (hr : 0 ≤ r) (hl : 0 ≤ l) :
    bonus298 false a r l ≤ bonus298 f a r l := by
  unfold bonus298 level298 Rate at *
  have : 0 ≤ min r l := by rw [Int.min_def]; split <;> omega
  split <;> split <;> simp_all <;> omega

/-- The bonus never exceeds half of the lending rate (nor 20 % of it outside art. 3-A). -/
theorem bonus298_le_half_lending (f : Bool) (a : Cents) (r l : Rate) (hr : 0 ≤ r) (hl : 0 ≤ l) :
    bonus298 f a r l ≤ 50000 * l := by
  unfold bonus298 level298 Rate at *
  have h1 : min r l ≤ l := Int.min_le_right r l
  have h0 : 0 ≤ min r l := by rw [Int.min_def]; split <;> omega
  split
  · have := Int.mul_le_mul_of_nonneg_left h1 (show (0:Int) ≤ 50000 by decide); omega
  · have := Int.mul_le_mul_of_nonneg_left h1 (show (0:Int) ≤ 20000 by decide); omega

/-- Source: DL 298/1998 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Consequences of any breach by the beneficiary:
immediate end of bonus payments, restitution of bonuses already processed, and suspension of access to subsidised
credit lines for one year from the maturity date of the credit. -/
structure Breach298 where
  stopBonus : Bool
  restitution : Int
  suspendedUntil : Date
  deriving Repr

/-- Source: DL 298/1998 [corpo] art. 5 n.º 1 (vigor 1900-01-01). -/
def onBreach298 (bonusesProcessed : Int) (maturity : Date) : Breach298 :=
  { stopBonus := true, restitution := bonusesProcessed, suspendedUntil := addOneYear maturity }

/-! ## DL 297/1999 -/

/-- Source: DL 297/1999 [corpo] art. 6 n.º 1 e 3 (vigor 2011-12-01). Communication duty: an alarm with a siren
(interior or exterior) must be communicated to the police, with the name, address and telephone of who can switch it
off; the fee of n.º 2 must be paid. -/
def commOk297 (hasSiren communicated feePaid hasContacts : Bool) : Bool :=
  !hasSiren || (communicated && feePaid && hasContacts)

/-- Source: DL 297/1999 [corpo] art. 6 n.º 4 (vigor 2011-12-01). The owner/user must ensure the alarm is switched off
within three hours (180 minutes) of the police requesting presence. -/
def switchOffOk297 (minutesAfterRequest : Nat) : Bool := minutesAfterRequest ≤ 180

/-- Source: DL 297/1999 [corpo] art. 12 n.º 1 (vigor 2011-12-01). The contra-ordenações a)–f). -/
inductive Offence297
  | noCentralLink      -- a) no legally required link to a public alarm central
  | circuitChanged     -- b) circuits removed/moved/replaced without authorisation
  | exteriorSirenNoComm -- c) exterior siren without communication
  | noSwitchOff        -- d) breach of art. 6 n.º 4
  | maintenance        -- e) breach of art. 7 n.ºs 1 and 2
  | falseAlarm         -- f) false alarm
  deriving DecidableEq, Repr

/-- Source: DL 297/1999 [corpo] art. 12 n.º 1 (vigor 2011-12-01). Offences committed by an installation, given its
facts; f) is excluded when the false alarm is caused by anomalies external to the user's premises. -/
def offences297 (requiredLinkMissing circuitChangedNoAuth exteriorSiren communicated
    switchOffBreach art7Breach falseAlarm externalAnomaly : Bool) : List Offence297 :=
  (if requiredLinkMissing then [.noCentralLink] else []) ++
  (if circuitChangedNoAuth then [.circuitChanged] else []) ++
  (if exteriorSiren && !communicated then [.exteriorSirenNoComm] else []) ++
  (if switchOffBreach then [.noSwitchOff] else []) ++
  (if art7Breach then [.maintenance] else []) ++
  (if falseAlarm && !externalAnomaly then [.falseAlarm] else [])

/-- Source: DL 297/1999 [corpo] art. 12 n.º 2 e 3 (vigor 2011-12-01). Coima frame in escudos: legal persons
50 000–500 000 (a, b, d, e), 10 000–100 000 (c), 15 000–150 000 (f); natural persons: both limits halved. -/
def frame297 (legalPerson : Bool) (o : Offence297) : Nat × Nat :=
  let (lo, hi) : Nat × Nat := match o with
    | .exteriorSirenNoComm => (10000, 100000)
    | .falseAlarm => (15000, 150000)
    | _ => (50000, 500000)
  if legalPerson then (lo, hi) else (lo / 2, hi / 2)

/-- Source: DL 297/1999 [corpo] art. 12 n.º 4 (vigor 2011-12-01). Attempt and negligence are punishable. -/
def punishable297 (intentional negligent attempt : Bool) : Bool := intentional || negligent || attempt

/-- Source: DL 297/1999 [corpo] art. 14 n.º 3 e 4 (vigor 2011-12-01). Reply deadline: 10 days from notification of
the auto de notícia; a voluntary payment requested within it is settled at the minimum of the frame. -/
def replyDeadline297 (notified : Date) : Date := notified.addDays 10

/-- Source: DL 297/1999 [corpo] art. 14 n.º 4 (vigor 2011-12-01). Amount due on a voluntary payment request made on
`requestDay`: the frame minimum if within the 10-day period, otherwise no voluntary-payment right (`none`). -/
def voluntaryPayment297 (legalPerson : Bool) (o : Offence297) (notified requestDay : Date) : Option Nat :=
  if requestDay ≤ replyDeadline297 notified then some (frame297 legalPerson o).1 else none

/-- Source: DL 297/1999 [corpo] art. 13 (vigor 2011-12-01). Revenue from coimas: 60 % State, 20 % the police force
that drew up the auto, 20 % IGAI (exact, units of 10⁻⁵ cent). -/
def split297 (x : Cents) : Int × Int × Int := (scaled x 60000, scaled x 20000, scaled x 20000)

theorem split297_total (x : Cents) :
    (split297 x).1 + (split297 x).2.1 + (split297 x).2.2 = scaled x 100000 := by
  simp only [split297, scaled]; omega

/-- Source: DL 297/1999 [corpo] art. 15 (vigor 1900-01-01). Public and private institutions using anti-theft or
intrusion equipment had 90 days from the entry into force of the diploma to adapt. -/
def adaptDeadline297 (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-- Natural-person frames are exactly half of the legal-person ones (no rounding occurs). -/
theorem frame297_half_exact (o : Offence297) :
    2 * (frame297 false o).1 = (frame297 true o).1 ∧ 2 * (frame297 false o).2 = (frame297 true o).2 := by
  cases o <;> decide

/-- FINDING (depends on the reading): if art. 6 n.º 1 covers interior sirens, an alarm with one
installed without communication breaches it but triggers no offence of art. 12 n.º 1 (no exterior
siren, all other facts clean). -/
theorem interior_siren_breach_unsanctioned :
    commOk297 true false false false = false ∧
    offences297 false false false false false false false false = [] := by
  decide

/-! ## DL 9/1999 -/

/-- Source: DL 9/1999 [corpo] art. 5 (vigor 1900-01-01). Deadline for approving the terms of early old-age pension
and temporary protection measures (DL 329/93 art. 22 b), c)) and the regulation of its art. 38-A n.º 5: one year from
the entry into force of DL 9/1999 (a parameter). -/
def regulationDeadline9 (entryIntoForce : Date) : Date := addOneYear entryIntoForce

/-! ## DL 335/1999 -/

/-- Source: DL 335/1999 [decreto] art. 6 n.º 1 e 2 (vigor 2001-02-04). Statutory minimum capital of the cooperative
(≥ 5 000 €) and minimum entry per member (≥ 100 €). -/
def capitalOk335 (minCapital minEntry : Cents) : Prop := 500000 ≤ minCapital ∧ 10000 ≤ minEntry

/-- Source: DL 335/1999 [decreto] art. 6 n.º 3 (vigor 2001-02-04). In a multi-purpose cooperative a member subscribes
one minimum entry per section joined. -/
def requiredSubscription335 (minEntry : Cents) (sections : Nat) : Cents := minEntry * sections

/-- Source: DL 335/1999 [anexo] art. Anexo (vigor 2001-02-04). Map of art. 11: balance sheet 1 500 000 €, net sales and
other income 3 000 000 €, 50 employees on average. -/
structure YearFigures where
  balance : Cents
  sales : Cents
  employees : Nat
  deriving Repr

/-- Source: DL 335/1999 [anexo] art. Anexo (vigor 2001-02-04). Number of map limits strictly exceeded in a year. -/
def limitsExceeded335 (f : YearFigures) : Nat :=
  (if f.balance > 150000000 then 1 else 0) + (if f.sales > 300000000 then 1 else 0) +
  (if f.employees > 50 then 1 else 0)

/-- Source: DL 335/1999 [decreto] art. 11 (vigor 1900-01-01). Statutory audit (certificação legal de contas) is
required when in two consecutive years at least two of the three limits of the map are exceeded. -/
def auditRequired335 (previous current : YearFigures) : Bool :=
  2 ≤ limitsExceeded335 previous && 2 ≤ limitsExceeded335 current

/-- Source: DL 335/1999 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Minimum allocation to the investment reserve: the
general-assembly percentage `agPct` of the surplus from operations with members plus at least 40 % of the surplus
from operations with third parties (exact, units of 10⁻⁵ cent). -/
def investReserveMin335 (agPct : Rate) (surplusMembers surplusThird : Cents) : Int :=
  scaled surplusMembers agPct + scaled surplusThird 40000

/-- Source: DL 335/1999 [decreto] art. 12 n.º 2 b) (vigor 1900-01-01). The percentage of third-party surplus fixed
for the reserve is admissible when it is at least 40 %. -/
def thirdPctOk335 (pct : Rate) : Prop := 40000 ≤ pct

/-- Source: DL 335/1999 [decreto] art. 15 (vigor 1900-01-01). Creation or extinction of a section: general assembly,
on the board's proposal, by two thirds of votes cast. -/
def sectionApproved335 (boardProposal : Bool) (favour cast : Nat) : Bool :=
  boardProposal && 0 < cast && decide (2 * cast ≤ 3 * favour)

/-- Source: DL 335/1999 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Agricultural-nature certification is effective
unless a refusal is communicated within 60 days of receipt of the request (`refusalDay` = days after receipt). -/
def certified335 (refusalDay : Option Nat) : Bool :=
  match refusalDay with
  | none => true
  | some d => decide (60 < d)

/-- Source: DL 335/1999 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Technical or financial support depends on the
INSCOOP credential and on the agricultural-nature certification. -/
def supportEligible335 (inscoopCredential : Bool) (refusalDay : Option Nat) : Bool :=
  inscoopCredential && certified335 refusalDay

/-- One year beyond two limits is not enough; the audit needs two consecutive years. -/
theorem audit_needs_both_years (p c : YearFigures) (h : limitsExceeded335 p < 2) :
    auditRequired335 p c = false := by
  unfold auditRequired335; simp; omega

/-! ## DL 67/2001 -/

/-- Source: DL 67/2001 [decreto] art. 5 n.º 2 (vigor 1900-01-01). An extraordinary plenary is held on the president's
initiative or on request of at least one third of the members. -/
def extraordinary67 (presidentInitiative : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || decide (members ≤ 3 * requesters)

/-- Source: DL 67/2001 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Ordinary sessions are quarterly: every quarter of
the year has at least one. -/
def ordinaryOk67 (sessionsPerQuarter : Fin 4 → Nat) : Bool :=
  (List.finRange 4).all fun q => 1 ≤ sessionsPerQuarter q

/-! ## DL 3/2002 anexo -/

/-- Source: DL 3/2002 [anexo] art. 1 (vigor 1900-01-01). Chapter I (passenger seats) applies to wheeled tractors with
at least two axles, maximum design speed between 6 and 40 km/h (inclusive), track at least 1250 mm. -/
def chapterI (axles speedKmh trackMm : Nat) : Bool :=
  2 ≤ axles && 6 ≤ speedKmh && speedKmh ≤ 40 && 1250 ≤ trackMm

/-- Passenger-seat measurements (mm) and facts for art. 4. -/
structure Seat where
  width : Nat
  depth : Nat
  lateralSupport : Bool
  backrest : Nat
  cabinIsBackrest : Bool
  upholstered : Bool
  footRestsAndGrips : Bool
  headroom : Nat
  cannotReach920 : Bool
  roofPadding : Bool
  rearLateralRadius : Nat
  increasesWidth : Bool
  deriving Repr

/-- Source: DL 3/2002 [anexo] art. 4 (vigor 1900-01-01). Seat ≥ 400 × 300 mm; lateral support; backrest ≥ 200 mm
unless the cab/ROPS frame is the backrest; upholstered or flexible; foot rests and grips; headroom ≥ 920 mm, or
≥ 800 mm when the construction prevents 920 and the roof is padded above the seat; rear/lateral limitation radius
≤ 300 mm; the seat may not increase the tractor's overall width. -/
def seatOk (s : Seat) : Bool :=
  400 ≤ s.width && 300 ≤ s.depth && s.lateralSupport &&
  (s.cabinIsBackrest || 200 ≤ s.backrest) && s.upholstered && s.footRestsAndGrips &&
  (920 ≤ s.headroom || (s.cannotReach920 && s.roofPadding && 800 ≤ s.headroom)) &&
  s.rearLateralRadius ≤ 300 && !s.increasesWidth

theorem seat_headroom_floor (s : Seat) (h : seatOk s = true) : 800 ≤ s.headroom := by
  simp [seatOk] at h; omega

/-- Source: DL 3/2002 [anexo] art. 5 (vigor 1900-01-01). Chapter II applies to tractors with ground clearance
≤ 600 mm, track of the larger-tyre axle < 1150 mm (with the other-axle alignment condition when it is set at
most 1150 mm, or both tracks < 1150 mm when both axles have equal tyres), and unladen mass > 600 kg. -/
def chapterII (clearanceMm bigAxleTrackMm otherTrackMm : Nat) (sameTyres otherAligns : Bool) (massKg : Nat) : Bool :=
  clearanceMm ≤ 600 && bigAxleTrackMm < 1150 && otherAligns &&
  (!sameTyres || otherTrackMm < 1150) && 600 < massKg

theorem chapters_disjoint_same_track (ax sp tr cl ot m : Nat) (st al : Bool) :
    ¬ (chapterI ax sp tr = true ∧ chapterII cl tr ot st al m = true) := by
  simp [chapterI, chapterII]; omega

end Law.Acts.Varios.P2020
