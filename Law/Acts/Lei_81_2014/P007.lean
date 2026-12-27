import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 81/2014 — Regime do arrendamento apoiado para habitação, batch 007

## Articles formalized (all [decreto])
3 (definitions: dependent, disabled person, RML, RMC deductions), 6 (impediments, proof of cessation,
30-day duty to report), 18 (mandatory content, declaration periodicity ≤ 3 years, art. 14 register),
19 (10-year term, cap and automatic renewal), 21 (effort rate T = 0,067 × RMC/IAS rounded to the
thousandth), 21-A (T ≤ 23 %), 22 (rent floor 1 % IAS, ceiling = renda condicionada), 23 (revision
grounds and deadlines, due day, 1,25 × surcharge, landlord fault, freeze for bad conservation,
phased increase in debt settlements), 24 (permanent use, 6-month / 2-year absence rule), 24-A (works at
least once every 8 years), 25 (resolution grounds, > 1 month stay of outsiders), 26 (renúncia by
non-use: attempts, notice, cessation and 60-day abandonment), 28 (60-day abandonment of chattels,
simultaneous execution decision), 29 (2-year access ban), 31 (≤ 30-day reply of AT / IRN),
32 (tax exemption conditions, 10-year energy certificate), 34 (≥ 30 days to send elements, 30 days to
return the contract, ≥ 90 days to vacate, edital receipt), 35 (unlawful occupation, ≥ 3 working days),
37 (transitional 10-year term, phased rent increase in thirds).
Triaged: 11 (preference criteria left to the landlord).

Also used, outside the batch (cited in `Source:` lines): art. 14 n.º 1 (urgent regime, for art. 6),
art. 20 n.º 1 (rent falls due, for art. 23 n.º 6), art. 40 (entry into force, for art. 37 n.º 1).

## Modelling choices and readings
* Money in cents. RMC is kept exact in units of 10⁻⁵ cent (`Law.scaled`: cents × milli-percent);
  the effort rate T is an integer number of thousandths (0,067 → 67), rounded half up as art. 21
  requires ("arredondado à milésima"; ties not settled by the text, half-up chosen). The rent
  `T × RMC` is kept exact in units of 10⁻⁸ cent.
* Art. 21-A "taxa de esforço máxima não pode ser superior a 23 % do rendimento mensal corrigido":
  read as T ≤ 0,230 (the rate itself), i.e. rent ≤ 23 % of RMC.
* Art. 22 n.º 2: the renda condicionada ceiling is a parameter (another regime). The floor is applied
  first and then the ceiling.
* Anexo I (fator de capitação) is "(ver documento original)" in the DB: the factor is an input
  (milli-percent of IAS) to the art. 3 g) vii) deduction.
* Art. 3 f): the "proporção correspondente ao número de meses" for incomes covering m < 12 months is
  read as annualising (× 12 / m); the alternative reading (take the income as it is) is not encoded.
  The DL 70/2010 income notion of f) ii) is an input.
* Art. 19 n.º 1: 10 years read as a ceiling (a longer stipulation is reduced, a shorter one kept);
  renewal "por igual período" = the effective period.
* Art. 23.º n.º 10 / 37.º n.º 2 "um aumento superior ao dobro da renda anterior": literal reading
  (the increase new − old exceeds 2 × old, i.e. new > 3 × old) is the main one; the reading "new rent
  above double the old" is encoded too and `phasing_readings_differ` gives the cases where they part.
* Deadlines for an act in days (arts. 6 n.º 4, 23 n.º 1 a) and n.º 4, 26 n.º 4, 28 n.º 5, 31 n.º 1,
  34 n.º 3): consecutive days, and an end on a Sunday or holiday passes to the next working day
  (`Law.Prazos.fimDoPrazo`, CC arts. 279 e) and 296). The act has no counting rule; the contract is
  governed by it, its regulations and the Código Civil (art. 17 n.º 1). Other reading: working days
  of the CPA, which arts. 5 n.º 3 and 34 n.º 4 call for access and for notifications. A fact of
  2026-03-02 is then reported by 2026-04-14, against 2026-04-01 here.
* The three-yearly reassessment (art. 23 n.º 3) and the eight-yearly works (art. 24-A c)) are
  periodicities, so their last day does not pass; other reading: deadlines for an act, which do.
* Durations do not pass: the term (arts. 19, 37), the absence (art. 24), the six months of art. 26,
  the ban (art. 29), the certificate (art. 32 n.º 2). Their last day counts. Months and years use
  `Law.Prazos.addMonths` (CC 279 c)).
* Art. 35 n.º 2 (at least three working days): `Law.Prazos.fimDiasUteis`, with the national
  holidays. Regional and municipal holidays are not in the calendar.
* Art. 34 n.º 4: the notification rules of the CPA are not modelled.
* Art. 6 n.º 2: each situation, a) and b), lapses with the proof of its own cessation. «podem não
  constituir impedimento» is read as automatic; other reading: the landlord decides.
* Art. 6 n.º 1 b) «sem prejuízo do disposto no artigo 14.º»: in the urgent or temporary regime of
  art. 14, b) does not impede. Other reading: only when b) is incompatible with the situation in
  the concrete case (`urgentArt14` is then that judgment). Art. 14 n.º 1 sets aside any
  incompatible provision; whether a) is one in a given case is not modelled.
* Art. 23 n.º 6: the revised rent falls due on the first working day of the second month (art. 20
  n.º 1); a different contractual stipulation is not modelled.
* Art. 23 n.ºs 1 and 4: the elements count only when the landlord asked for them.
* Art. 26 n.º 2: an attempt on the last day of the six months is within them.
* Art. 28 n.º 5 lets an agreement keep the chattels from being abandoned «após qualquer forma de
  cessação do contrato», renúncia included. Other reading: art. 26 n.º 4, which has no such
  exception, is the special rule for renúncia.
* Art. 32 n.º 1: «de que são proprietárias ou superficiárias» is read as covering both the mainly
  residential buildings and the dwellings. Other reading: it covers only the dwellings, and such
  buildings are exempt whoever owns them.
* Art. 34 n.º 3: the 30 days run from the day the copies are sent; other reading: from receipt.
* Art. 37 n.º 1 «salvo se tiver sido estabelecido contratualmente prazo inferior»: a shorter agreed
  term (under 10 years) is counted from the entry into force. Other reading: the contract keeps its
  own term, counted from its own start.
* Art. 29: the start of the 2-year ban is not stated; it is an input date.
* Judgment calls (adequacy of a dwelling, "falsas declarações", "carência habitacional", landlord
  evaluation under art. 6 n.º 3) are Bool inputs.

## Findings
* `negative_rmc_pays_more`, `negative_rmc_rate_nonpos`: depends on the reading. Art. 3 g) defines
  the RMC as «o rendimento mensal líquido deduzido das quantias indicadas de seguida» (fixed IAS
  percentages and the capitação amount) and sets no minimum, and by art. 21 «T = 0,067 x (RMC/IAS)».
  - the RMC can be negative in the formula: T ≤ 0 and the rent T × RMC is ≥ 0 and grows as the RMC
    falls further. With IAS = 500 € (illustrative), RMC = −2 IAS gives a rent of 134 € (0,268 IAS)
    and RMC = +1 IAS gives 33,50 €;
  - an income does not go below zero: the household pays the minimum rent of art. 22 n.º 1, «1 % do
    indexante dos apoios sociais (IAS)». No defect.

## Notes (not findings)
* `rent_mono`: for RMC ≥ 0 the rent is monotone in RMC (rounding of T never inverts the order).
* `phasing_cliff`: under the literal art. 37 n.º 2 threshold, a rent that triples exactly is charged in
  full at once (3 × old) while one that is a cent higher is phased (first year ≈ 5/3 × old) — an
  intended threshold, noted only.
* Art. 37 n.º 1 cites "as alíneas do n.º 2 do artigo anterior"; art. 36 n.º 2 (references to «renda
  técnica») has no such cases — the cases are in art. 39 n.º 2 a)–b). A numbering slip; the scope is
  taken from art. 39 n.º 2 (input flag `transitional`).
* Art. 26 n.º 3 c) gives ≥ 30 days to vacate after the six months while n.º 4 lets the landlord take
  possession at the end of the six months; read as possession after that period.
* Art. 21-A is phrased as a percentage of RMC applied to a rate; read as T ≤ 23 %.

## Left out
Art. 3 n.º 2 (source of figures: AT declaration of the previous year), art. 24-A a), b), d)–i),
art. 31 n.ºs 2–6 (data protection duties), art. 28 n.ºs 1, 2, 6, art. 34 n.º 4 a)–e) (addresses),
the annual update coefficient of CC art. 1077 (outside data).
-/

namespace Law.Acts.Lei_81_2014.P007

open Law

/-! ### Helpers -/

/-- Calendar years as 12-month steps (CC 279 c) via `Law.Prazos.addMonths`). -/
def addYears (t : Date) (k : Nat) : Date := Law.Prazos.addMonths t (12 * k)

/-! ### Art. 3 — definitions -/

/-- Source: Lei 81/2014 [decreto] art. 3 n.º 1 b) (vigor 2016-09-01). Dependent: a minor, or under 26
with monthly net income not above the IAS. -/
def isDependent (age : Nat) (memberRml ias : Cents) : Bool :=
  age < 18 || (age < 26 && memberRml ≤ ias)

/-- Source: Lei 81/2014 [decreto] art. 3 n.º 1 c) (vigor 2016-09-01). Disabled: certified incapacity
of at least 60 %. -/
def isDisabled (incapacityPct : Nat) : Bool := 60 ≤ incapacityPct

/-- One household member's income data for art. 3 f). -/
structure Member where
  globalIncome : Cents      -- rendimento global (AT declaration)
  netTax : Cents            -- coleta líquida
  declared : Bool           -- a declaration was legally due and filed
  dl70Income : Cents        -- total annual income under DL 70/2010 art. 3 (input)
  months : Nat              -- months the income relates to (12 = full year)

/-- Source: Lei 81/2014 [decreto] art. 3 n.º 1 f) i)-ii) (vigor 2016-09-01). Annual net income of a
member: global income minus net tax, or (net tax zero / no declaration due) the DL 70/2010 income;
an income for m < 12 months is annualised (× 12 / m). -/
def memberAnnualNet (p : Member) : Cents :=
  let base := if p.netTax = 0 || !p.declared then p.dl70Income else p.globalIncome - p.netTax
  if p.months = 0 || 12 ≤ p.months then base else base * 12 / p.months

/-- Source: Lei 81/2014 [decreto] art. 3 n.º 1 f) (vigor 2016-09-01). RML: one twelfth of the sum of the
members' annual net incomes (rounded down to the cent; the text sets no rounding). -/
def rml (ms : List Member) : Cents := (ms.map memberAnnualNet).foldl (· + ·) 0 / 12

/-- Source: Lei 81/2014 [decreto] art. 3 n.º 1 g) i)-iii) (vigor 2016-09-01). Dependent deduction in
milli-percent of IAS: 10 % for the first, 15 % for the second, 20 % for each further one. -/
def dependentDeduction (n : Nat) : Rate :=
  if n = 0 then 0 else if n = 1 then 10000 else 25000 + 20000 * ((n - 2 : Nat) : Int)

/-- Household composition for art. 3 g). -/
structure Household where
  dependents : Nat
  disabled : Nat          -- counted also when they are dependents (g) iv) "acresce")
  aged65 : Nat
  singleParent : Bool
  capitacao : Rate        -- Anexo I factor, milli-percent of IAS (input: table not in DB)

/-- Source: Lei 81/2014 [decreto] art. 3 n.º 1 g) (vigor 2016-09-01). Total deduction from RML, in
milli-percent of IAS: dependents, 10 % per disabled person, 10 % per member aged ≥ 65, 20 % for a
single-parent family, plus the capitação factor (vii). -/
def totalDeduction (h : Household) : Rate :=
  dependentDeduction h.dependents + 10000 * (h.disabled : Int) + 10000 * (h.aged65 : Int)
    + (if h.singleParent then 20000 else 0) + h.capitacao

/-- Source: Lei 81/2014 [decreto] art. 3 n.º 1 g) (vigor 2016-09-01). RMC in units of 10⁻⁵ cent:
RML minus the deductions. No floor at zero appears in the text. -/
def rmcScaled (ias rmlC : Cents) (h : Household) : Int :=
  scaled rmlC 100000 - scaled ias (totalDeduction h)

/-! ### Arts. 21, 21-A, 22 — rent -/

/-- Source: Lei 81/2014 [decreto] art. 21 (vigor 1900-01-01). Effort rate T = 0,067 × RMC / IAS, in
thousandths, rounded half up to the thousandth (`r` = RMC in 10⁻⁵ cent). -/
def rateRaw (ias : Cents) (r : Int) : Int := (134 * r + ias * 100000) / (2 * ias * 100000)

/-- Source: Lei 81/2014 [decreto] art. 21-A (vigor 1900-01-01). The effort rate may not exceed 23 %. -/
def rate (ias : Cents) (r : Int) : Int := min (rateRaw ias r) 230

/-- Source: Lei 81/2014 [decreto] art. 22 n.º 1-2 (vigor 2016-09-01). Rent in 10⁻⁸ cent: T × RMC,
not below 1 % of the IAS, not above the renda condicionada ceiling `maxCond` (cents). -/
def rent (ias maxCond : Cents) (r : Int) : Int :=
  min (maxCond * 100000000) (max (ias * 1000000) (rate ias r * r))

/-- Monotonicity for non-negative RMC: rounding never inverts the order. -/
theorem rent_mono (ias maxCond : Int) (hi : 0 < ias) (r s : Int) (hr : 0 ≤ r) (hrs : r ≤ s) :
    rent ias maxCond r ≤ rent ias maxCond s := by
  have hd : 0 < 2 * ias * 100000 := by omega
  have h1 : rateRaw ias r ≤ rateRaw ias s := Int.ediv_le_ediv hd (by omega)
  have h0 : 0 ≤ rateRaw ias r := Int.ediv_nonneg (by omega) (by omega)
  have ht : rate ias r ≤ rate ias s := by unfold rate; omega
  have ht0 : 0 ≤ rate ias r := by unfold rate; omega
  have hm : rate ias r * r ≤ rate ias s * s := Int.mul_le_mul ht hrs hr (by omega)
  unfold rent; omega

/-- If the RMC can be negative, the effort rate is then not positive (so T × RMC ≥ 0). -/
theorem negative_rmc_rate_nonpos (ias : Int) (hi : 0 < ias) (r : Int) (hr : r < 0) :
    rate ias r ≤ 0 := by
  have hd : 0 < 2 * ias * 100000 := by omega
  have : rateRaw ias r < 1 := by
    unfold rateRaw
    apply Int.ediv_lt_of_lt_mul hd
    omega
  unfold rate; omega

/-- Finding that depends on the reading: if the RMC can be negative in the formula, with IAS = 500 €
(illustrative) and any ceiling ≥ 1000 €, a household with RMC = −2 IAS pays 134 € while one with RMC
= +1 IAS pays 33,50 €. No defect if the RMC stops at zero: the first pays the minimum rent. -/
theorem negative_rmc_pays_more (maxCond : Int) (hc : 100000 ≤ maxCond) :
    rent 50000 maxCond (-2 * 50000 * 100000) = 13400 * 100000000 ∧
    rent 50000 maxCond (50000 * 100000) = 3350 * 100000000 := by
  have h1 : rate 50000 (-2 * 50000 * 100000) = -134 := by decide
  have h2 : rate 50000 (50000 * 100000) = 67 := by decide
  unfold rent; rw [h1, h2]; omega

/-! ### Art. 19 and 37 n.º 1 — term -/

/-- Source: Lei 81/2014 [decreto] art. 19 n.º 1-2 (vigor 2016-09-01). Effective term in years: 10, a
longer stipulation being reduced to 10; renewed automatically for the same period. -/
def termYears (stipulated : Nat) : Nat := min stipulated 10

/-- Source: Lei 81/2014 [decreto] art. 19 n.º 2 (vigor 2016-09-01). End of the `k`-th renewal period. -/
def endAfterRenewals (start : Date) (stipulated k : Nat) : Date :=
  addYears start (termYears stipulated * (k + 1))

/-- Source: Lei 81/2014 [decreto] art. 40 (vigor 1900-01-01). Entry into force: first day of the third
month after the month of publication. -/
def entryIntoForce (pub : Date) : Date :=
  let m0 := pub.m - 1 + 3
  ⟨pub.y + m0 / 12, m0 % 12 + 1, 1⟩

/-- Source: Lei 81/2014 [decreto] art. 40 (vigor 1900-01-01). Publication 2014-12-19 (DR 245/2014). -/
def lawInForce : Date := entryIntoForce ⟨2014, 12, 19⟩

example : lawInForce = ⟨2015, 3, 1⟩ := by decide

/-- Source: Lei 81/2014 [decreto] art. 37 n.º 1 (vigor 2016-09-01). Contracts in the transitional
regime: 10 years from entry into force, unless a shorter term was agreed (then that term from the
same date). -/
def transitionalEnd (agreedYears : Option Nat) : Date :=
  match agreedYears with
  | some y => if y < 10 then addYears lawInForce y else addYears lawInForce 10
  | none => addYears lawInForce 10

/-! ### Art. 37 n.º 2-4 and art. 23 n.º 10 — phasing -/

/-- Source: Lei 81/2014 [decreto] art. 37 n.º 2 (vigor 2016-09-01). Literal threshold: the increase
exceeds twice the previous rent. -/
def needsPhasing (old new : Cents) : Bool := new - old > 2 * old

/-- Source: Lei 81/2014 [decreto] art. 37 n.º 2 (vigor 2016-09-01). Alternative reading: the new rent
exceeds double the previous one. -/
def needsPhasingAlt (old new : Cents) : Bool := new > 2 * old

/-- Source: Lei 81/2014 [decreto] art. 37 n.º 2 a)-b) (vigor 2016-09-01). Rent ×3 in contract year
`yr` (1, 2, 3…): old + yr/3 of the increase while phased (years 1–3), else the new rent. Kept ×3 to
stay exact. -/
def phasedRent3 (old new : Cents) (yr : Nat) : Int :=
  if needsPhasing old new && yr ≤ 3 then 3 * old + (yr : Int) * (new - old) else 3 * new

/-- Source: Lei 81/2014 [decreto] art. 23 n.º 10 (vigor 2023-05-30). In a debt settlement, a revised rent
above the stated threshold is phased over the first three years from the settlement agreement,
under art. 37 n.º 2 a)-b). `yr` counts years from the agreement. -/
def debtSettlementRent3 (old revised : Cents) (yr : Nat) : Int := phasedRent3 old revised yr

/-- Source: Lei 81/2014 [decreto] art. 37 n.º 3-4 (vigor 2016-09-01). During phasing there is no annual
update; the tenant may still ask for revision; the landlord may accept another phasing. -/
def annualUpdateApplies (old new : Cents) (yr : Nat) : Bool := !(needsPhasing old new && yr ≤ 3)

/-- At the end of year 3 the phased rent equals the new rent. -/
theorem phasing_reaches_full (old new : Int) : phasedRent3 old new 3 = 3 * new := by
  unfold phasedRent3; split <;> omega

/-- Cliff: an exact tripling is charged in full in year 1, one cent more is phased (≈ 5/3 × old). -/
theorem phasing_cliff (old : Int) (h : 0 < old) :
    phasedRent3 old (3 * old + 1) 1 < phasedRent3 old (3 * old) 1 := by
  have h1 : (3 * old + 1 - old > 2 * old) = True := by simp; omega
  have h2 : (3 * old - old > 2 * old) = False := by simp; omega
  unfold phasedRent3 needsPhasing
  simp only [h1, h2, decide_true, decide_false, Bool.true_and, Bool.false_and]
  simp; omega

/-- The two readings of the threshold differ exactly for 2·old < new ≤ 3·old. -/
theorem phasing_readings_differ (old new : Int) :
    (needsPhasingAlt old new = true ∧ needsPhasing old new = false) ↔
      (2 * old < new ∧ new ≤ 3 * old) := by
  unfold needsPhasingAlt needsPhasing; simp; omega

/-! ### Art. 23 — update and revision -/

/-- The change is reported within 30 days of the occurrence and, when the landlord asked for
elements (`elements`: dates of the notification and of the delivery), these are delivered within 30
days of the notification.
Source: Lei 81/2014 [decreto] art. 23 n.º 1 a) and n.º 4 (vigor 2023-05-30). -/
def tenantTimely (occurrence reported : Date) (elements : Option (Date × Date)) : Bool :=
  decide (reported ≤ Law.Prazos.fimDoPrazo occurrence 30) &&
    elements.all fun (notified, delivered) =>
      decide (delivered ≤ Law.Prazos.fimDoPrazo notified 30)

/-- A fact of 2026-01-09: the 30th day is Sunday, 8 February, so Monday the 9th is in time. -/
example : [9, 10].map (fun d => tenantTimely ⟨2026, 1, 9⟩ ⟨2026, 2, d⟩ none) = [true, false] ∧
    tenantTimely ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ (some (⟨2026, 1, 9⟩, ⟨2026, 2, 9⟩)) = true ∧
    tenantTimely ⟨2026, 3, 2⟩ ⟨2026, 4, 2⟩ none = false := by
  decide +kernel

/-- The day from which the updated or revised rent is due: the first working day of the second month
after the one in which the tenant receives the landlord's communication.
Source: Lei 81/2014 [decreto] art. 23 n.º 6 (vigor 2023-05-30); art. 20 n.º 1 (vigor
2016-09-01). -/
def revisedRentDueFrom (received : Date) : Date :=
  let m0 := received.m - 1 + 2
  let first : Date := ⟨received.y + m0 / 12, m0 % 12 + 1, 1⟩
  Date.ofDays (Law.Prazos.roll Law.Prazos.calendario.biz first.toDays)

/-- Received in March 2026: 1 May is a holiday and 2-3 May a weekend, so it is due on the 4th. -/
example : revisedRentDueFrom ⟨2026, 3, 10⟩ = ⟨2026, 5, 4⟩ := by decide +kernel

/-- Source: Lei 81/2014 [decreto] art. 23 n.º 7-8 (vigor 2023-05-30). Back amount the landlord may claim
(×4, exact): 1,25 × the accumulated difference when the revision raises the rent and the tenant was
late; nothing when the failure to update/revise is imputable to the landlord. -/
def backClaim4 (increase tenantLate landlordFault : Bool) (diff : Cents) : Int :=
  if landlordFault then 0 else if increase && tenantLate then 5 * diff else 0

/-- Source: Lei 81/2014 [decreto] art. 23 n.º 9 (vigor 2023-05-30). No increase by annual update while
an inspection finds bad / very bad conservation not imputable to the tenant. -/
def updateIncreaseAllowed (badConservation imputableToTenant : Bool) : Bool :=
  !(badConservation && !imputableToTenant)

/-- Last day for the landlord's next reassessment, at least every three years.
Source: Lei 81/2014 [decreto] art. 23 n.º 3 (vigor 2023-05-30). -/
def reassessmentDue (last : Date) : Date := addYears last 3

/-- Source: Lei 81/2014 [decreto] art. 23 n.º 1 b) (vigor 2023-05-30). Revision ground: supervening
incapacity ≥ 60 % or age ≥ 65 of a member. -/
def revisionGroundSupervening (newIncapacityPct newAge : Nat) : Bool :=
  isDisabled newIncapacityPct || 65 ≤ newAge

/-! ### Art. 6 and 29 — impediments and sanctions -/

/-- Source: Lei 81/2014 [decreto] art. 29 n.º 1 a)-b) (vigor 2016-09-01). Two-year ban on access for
fraud / false declarations / wilful omission, or for handing the dwelling to third parties. -/
def banActive (fraud cession : Bool) (banStart t : Date) : Bool :=
  (fraud || cession) && banStart ≤ t && t ≤ addYears banStart 2

/-- A ban that starts on 2024-03-10 still holds on 2026-03-10. -/
example : [10, 11].map (fun d => banActive true false ⟨2024, 3, 10⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Inputs of art. 6 n.º 1 a). -/
structure OtherDwelling where
  holdsRight : Bool          -- owner, usufructuary, tenant or other title
  sameOrBorderingMunicipality : Bool
  adequate : Bool
  thirdPartyResidence : Bool -- permanent residence of third parties with rights over it

/-- Impediment to take or keep the lease: a) another suitable dwelling, b) public housing support or
public dwelling, d) art. 29 ban. a) and b) each lapse with the proof of its own cessation by the
contract date (`ceasedA`, `ceasedB`), and b) does not apply under art. 14. In case a) the landlord
decides when unsuitability or a partial holding is proved (`landlordAdmits`).
Source: Lei 81/2014 [decreto] art. 6 n.º 1-3 (vigor 2021-11-04); art. 14 n.º 1 (vigor
1900-01-01). -/
def impeded (o : OtherDwelling) (housingSupport urgentArt14 ceasedA ceasedB : Bool)
    (unsuitableOrPartialProved landlordAdmits banned : Bool) : Bool :=
  let a := o.holdsRight && o.sameOrBorderingMunicipality && o.adequate && !o.thirdPartyResidence
  let a' := a && !ceasedA && !(unsuitableOrPartialProved && landlordAdmits)
  let b := housingSupport && !ceasedB && !urgentArt14
  a' || b || banned

/-- The support ceased but an adequate home is still owned in the municipality: still impeded. -/
example : impeded ⟨true, true, true, false⟩ true false false true false false false = true := by
  decide

/-- A victim of domestic violence, partner of the holder of a public dwelling, is not impeded under
art. 14, and is impeded outside it. -/
example : impeded ⟨false, false, false, false⟩ true true false false false false false = false ∧
    impeded ⟨false, false, false, false⟩ true false false false false false false = true := by
  decide

/-- The last day for the tenant to report an impediment.
Source: Lei 81/2014 [decreto] art. 6 n.º 4 (vigor 2021-11-04). -/
def impedimentReportDeadline (occurrence : Date) : Date := Law.Prazos.fimDoPrazo occurrence 30

/-- A fact of 2026-01-09 is reported by Monday, 9 February, and one of 2026-03-02 by 1 April. -/
example : impedimentReportDeadline ⟨2026, 1, 9⟩ = ⟨2026, 2, 9⟩ ∧
    impedimentReportDeadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 1⟩ := by
  decide +kernel

/-! ### Art. 18 — contract -/

/-- Source: Lei 81/2014 [decreto] art. 18 n.º 1-3 (vigor 2016-09-01). Contract formally valid: written
with all mentions a)-g) and a declaration periodicity of at most 3 years (h), plus the informative
unsupported rent (n.º 2); in the art. 14 urgent regime a register entry suffices. -/
def contractCompliant (urgentArt14 registerEntry written allMentions informativeRent : Bool)
    (declPeriodYears : Nat) : Bool :=
  (urgentArt14 && registerEntry) ||
    (written && allMentions && informativeRent && 0 < declPeriodYears && declPeriodYears ≤ 3)

/-! ### Art. 24 and 24-A — obligations -/

/-- Breach of permanent use: a continuous absence of more than six months, unless it has a listed
ground (illness, work abroad or public mission for a fixed time, detention, care of a person with a
disability of 60 % or more), is communicated and proved in writing, and lasts at most two years.
Source: Lei 81/2014 [decreto] art. 24 n.º 1 b) and n.º 2 (vigor 2016-09-01). -/
def absenceBreach (absentFrom absentUntil : Date) (listedGround writtenProof : Bool) : Bool :=
  decide (Law.Prazos.addMonths absentFrom 6 < absentUntil) &&
    !(listedGround && writtenProof && decide (absentUntil ≤ Law.Prazos.addMonths absentFrom 24))

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split
  · split <;> omega
  all_goals omega

theorem six_months_le_two_years (t : Date) :
    Law.Prazos.addMonths t 6 ≤ Law.Prazos.addMonths t 24 := by
  have h6 := daysInMonth_le (t.y + (t.m - 1 + 6) / 12) ((t.m - 1 + 6) % 12 + 1)
  change Date.key _ ≤ Date.key _
  simp only [Law.Prazos.addMonths, Date.key]
  omega

/-- A proved listed ground excuses every absence of up to two years, and none that is longer. -/
theorem absence_excused_band (absentFrom absentUntil : Date) :
    absenceBreach absentFrom absentUntil true true = true ↔
      Law.Prazos.addMonths absentFrom 24 < absentUntil := by
  have h : (Law.Prazos.addMonths absentFrom 6).key ≤ (Law.Prazos.addMonths absentFrom 24).key :=
    six_months_le_two_years absentFrom
  change _ ↔ (Law.Prazos.addMonths absentFrom 24).key < absentUntil.key
  unfold absenceBreach
  simp only [Bool.and_true, Bool.true_and, Bool.and_eq_true, Bool.not_eq_true',
    decide_eq_true_eq, decide_eq_false_iff_not]
  change (_ < absentUntil.key ∧ ¬ absentUntil.key ≤ _) ↔ _
  omega

/-- Absent from 2026-01-10: six months and ten days is a breach, six months is not. With a proved
ground, two years are excused and ten days more are not. -/
example : absenceBreach ⟨2026, 1, 10⟩ ⟨2026, 7, 20⟩ false false = true ∧
    absenceBreach ⟨2026, 1, 10⟩ ⟨2026, 7, 10⟩ false false = false ∧
    absenceBreach ⟨2026, 1, 10⟩ ⟨2028, 1, 10⟩ true true = false ∧
    absenceBreach ⟨2026, 1, 10⟩ ⟨2028, 1, 20⟩ true true = true := by
  decide +kernel

/-- Last day for the next conservation works, at least once in every eight years.
Source: Lei 81/2014 [decreto] art. 24-A c) (vigor 2016-09-01). -/
def worksDueBy (lastWorks : Date) : Date := addYears lastWorks 8

/-! ### Art. 25 — resolution -/

/-- Source: Lei 81/2014 [decreto] art. 25 n.º 1-2 (vigor 2016-09-01). Landlord's resolution grounds:
breach of art. 24, known art. 6 impediment, false declarations, outsider staying more than one month
without prior authorisation. Operates by reasoned communication after hearing the tenant. -/
def resolutionGround (breach24 impedimentKnown falseDecl : Bool) (outsiderFrom outsiderUntil : Date)
    (authorised : Bool) : Bool :=
  breach24 || impedimentKnown || falseDecl ||
    (!authorised && Law.Prazos.addMonths outsiderFrom 1 < outsiderUntil)

/-- The resolution operates by a reasoned communication, after the tenant is heard.
Source: Lei 81/2014 [decreto] art. 25 n.º 2 (vigor 2016-09-01). -/
def resolutionEffective (ground heard reasoned : Bool) : Bool := ground && heard && reasoned

/-! ### Art. 26 — renúncia -/

/-- Consecutive attempts at least two weeks apart. -/
def gapsOk : List Date → Bool
  | a :: b :: rest => a.toDays + 14 ≤ b.toDays && gapsOk (b :: rest)
  | _ => true

/-- Source: Lei 81/2014 [decreto] art. 26 n.º 1-2 (vigor 2016-09-01). Non-use proven: within six months
of the first attempt, at least three attempts ≥ 2 weeks apart, a notice posted ≥ 30 days, and utility
records showing no supply contracts or consumption. -/
def nonUseProven (attempts : List Date) (noticeDays : Nat) (noUtilities : Bool) : Bool :=
  match attempts with
  | [] => false
  | first :: _ =>
    3 ≤ attempts.length && gapsOk attempts &&
      attempts.all (fun a => a ≤ Law.Prazos.addMonths first 6) &&
      30 ≤ noticeDays && noUtilities

/-- First attempt on 2026-01-10: a third one on 10 July is within the six months, one on the 11th
is not. -/
example : [10, 11].map (fun d =>
    nonUseProven [⟨2026, 1, 10⟩, ⟨2026, 1, 24⟩, ⟨2026, 7, d⟩] 30 true) = [true, false] := by
  decide +kernel

/-- Source: Lei 81/2014 [decreto] art. 26 n.º 1 and 4 (vigor 2016-09-01). Cessation for renúncia
operates at the end of six months from the first attempt, if non-use is proven and lasted that long. -/
def renunciaCessation (attempts : List Date) (noticeDays : Nat) (noUtilities stillUnused : Bool) :
    Option Date :=
  match attempts with
  | [] => none
  | first :: _ =>
    if nonUseProven attempts noticeDays noUtilities && stillUnused
    then some (Law.Prazos.addMonths first 6) else none

/-- Source: Lei 81/2014 [decreto] art. 26 n.º 3 c) (vigor 2016-09-01). The vacating period stated in
the communication is at least 30 days after the six months. -/
def vacatePeriodOk (days : Nat) : Bool := 30 ≤ days

/-- Chattels left in the dwelling are abandoned to the landlord once the 60 days after taking
possession have passed with no claim (`claimed`: its date), unless otherwise agreed.
Source: Lei 81/2014 [decreto] art. 26 n.º 4 (vigor 2016-09-01); art. 28 n.º 5 (vigor
2016-09-01). -/
def chattelsAbandoned (agreedOtherwise : Bool) (claimed : Option Date) (possession t : Date) :
    Bool :=
  !agreedOtherwise && Law.Prazos.emFalta (Law.Prazos.fimDoPrazo possession 60) t claimed

/-- Possession on 2026-01-07: the 60th day is Sunday, 8 March, so the claim may be made on the 9th
and the chattels are abandoned only on the 10th. A claim on the 10th is late. -/
example : [9, 10].map (fun d => chattelsAbandoned false none ⟨2026, 1, 7⟩ ⟨2026, 3, d⟩) =
      [false, true] ∧
    [9, 10].map (fun d =>
      chattelsAbandoned false (some ⟨2026, 3, d⟩) ⟨2026, 1, 7⟩ ⟨2026, 4, 1⟩) = [false, true] := by
  decide +kernel

/-- Source: Lei 81/2014 [decreto] art. 28 n.º 3 (vigor 2016-09-01). When eviction is for unpaid rent,
charges or expenses, the decision to enforce must be taken together with the eviction decision. -/
def evictionDecisionValid (forArrears : Bool) (evictionDay enforcementDay : Option Date) : Bool :=
  if forArrears then evictionDay.isSome && evictionDay == enforcementDay else evictionDay.isSome

/-! ### Art. 31, 32 -/

/-- Last day for AT / IRN to reply to the landlord's request.
Source: Lei 81/2014 [decreto] art. 31 n.º 1 (vigor 2016-09-01). -/
def infoReplyDeadline (request : Date) : Date := Law.Prazos.fimDoPrazo request 30

example : infoReplyDeadline ⟨2026, 1, 9⟩ = ⟨2026, 2, 9⟩ := by decide +kernel

/-- Exemption from municipal property taxes and fees: an art. 2 n.º 1 entity that owns, or holds in
surface right, what is let in arrendamento apoiado, be it a mainly residential building or a
dwelling.
Source: Lei 81/2014 [decreto] art. 32 n.º 1 (vigor 2016-09-01). -/
def municipalExemption (art2Entity mainlyResidential dwelling ownerOrSurface letApoiado : Bool) :
    Bool :=
  art2Entity && ownerOrSurface && (mainlyResidential || dwelling) && letApoiado

/-- A municipality that rents from a private owner and sublets has no exemption. -/
example : municipalExemption true true true false true = false ∧
    municipalExemption true false true true true = true := by
  decide

/-- Source: Lei 81/2014 [decreto] art. 32 n.º 2 (vigor 2016-09-01). Energy certificate valid 10 years. -/
def certificateValidUntil (issued : Date) : Date := addYears issued 10

/-! ### Art. 34, 35 — communications and unlawful occupation -/

/-- Source: Lei 81/2014 [decreto] art. 34 n.º 1 a), 3 and 6 (vigor 2016-09-01). Periods in the
communications: at least 30 days to send the elements, the signed copy returned within 30 days,
at least 90 days to vacate after resolution / cessation. -/
def communicationPeriodsOk (elementsDays vacateDays : Nat) : Bool :=
  30 ≤ elementsDays && 90 ≤ vacateDays

/-- Last day to return the signed copy of the contract.
Source: Lei 81/2014 [decreto] art. 34 n.º 3 (vigor 2016-09-01). -/
def contractReturnDeadline (sent : Date) : Date := Law.Prazos.fimDoPrazo sent 30

example : contractReturnDeadline ⟨2026, 1, 9⟩ = ⟨2026, 2, 9⟩ := by decide +kernel

/-- Source: Lei 81/2014 [decreto] art. 34 n.º 4 f) and n.º 5 (vigor 2016-09-01). A communication refused
in hand is received on the day the edital is posted; failing or insufficient reply in time, or
refusal to sign, grounds resolution / cessation. -/
def receivedOn (handRefused : Bool) (handed editalPosted : Date) : Date :=
  if handRefused then editalPosted else handed

/-- Ground for resolution or cessation: no reply in time, an insufficient one, or refusal to sign.
Source: Lei 81/2014 [decreto] art. 34 n.º 5 (vigor 2016-09-01). -/
def art34Ground (repliedInTime replySufficient refusedToSign : Bool) : Bool :=
  !repliedInTime || !replySufficient || refusedToSign

/-- Source: Lei 81/2014 [decreto] art. 35 n.º 1-3 (vigor 2016-09-01). Occupation without title must end
by the period fixed in the communication, not less than 3 working days; otherwise eviction (art. 28). -/
def occupationPeriodOk (notified deadline : Date) : Bool :=
  decide (Law.Prazos.fimDiasUteis notified 3 ≤ deadline)

/-- Notified on Wednesday, 2026-04-01: with Good Friday and the weekend, the third working day is
Tuesday the 7th. -/
example : [6, 7].map (fun d => occupationPeriodOk ⟨2026, 4, 1⟩ ⟨2026, 4, d⟩) = [false, true] := by
  decide +kernel

end Law.Acts.Lei_81_2014.P007
