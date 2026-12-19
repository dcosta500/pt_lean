import Law.Common

/-!
# Varios batch 2017: bonified credit lines (Portaria 90/2021, Portaria 433/2026), autonomy residences for
# persons with disabilities (Portaria 77/2022), USF modelo C (Portaria 302/2024), CENFIC/CICCOPN merger
# (Portaria 328/2024), pre-school room incentive (Portaria 185-B/2025), CMVM complaints (Regulamento da CMVM 2/2016)

## Articles formalized
* Portaria 90/2021 art. 5 (written contract by 2022-06-30, contracts already formalized saved), art. 6 (term ≤ 6
  years, ≤ 3 draws within 12 months, first amortization one year after the planned first draw, interest-rate
  bonification up to 100 % / 90 % by turnover tier, applied on min(reference rate, bank rate), turnover tier from the
  two-year average or the last year, floor = IBOR + 25/50/100 bp by loan year).
* Portaria 77/2022 art. 6 (adults ≥ 18 with disability), art. 7 (capacity ≤ 5), art. 14 (director qualification;
  25 % allocation per residence), art. 15 (minimum staff for 5 residents, scaled down proportionally; volunteers do not
  count), art. 19 (PIA mandatory, reviewed at least every 6 months, signed), art. 21 (internal regulation; changes
  notified to ISS at least 30 days before entry into force), art. 28 (24-month adaptation deadline).
* Portaria 302/2024 art. 2 (cumulative need criteria: coverage below the national average for more than a year and
  ≥ 4 000 users without family doctor), art. 4 n.º 3 (3-year bar on prior indefinite public-health contracts),
  art. 5 n.º 7 (award: lowest price, or 65 % price / 35 % objective factors), art. 13 (2024 identification within
  30 days of entry into force).
* Portaria 328/2024 art. 4 (protocol within 30 consecutive days, subject to homologation), art. 12 (old protocols
  kept; evaluation within 90 days of entry into force; references to CENFIC read as CICCOPN).
* Portaria 185-B/2025 art. 15 (15 000 € per new room, ≥ 20 children, ≥ 3 school years, agreement coverage ≤ 80 % of
  capacity), art. 16 (payment by 31 October, conditioned on n.º 3; restitution if < 3 school years).
* Portaria 433/2026 art. 1 n.º 3 (restructuring ≤ 50 % of the amount financed), art. 3 (110 000 000 € line,
  pro-rata reduction), art. 4 (individual ceiling; de minimis 300 000 € over three years), art. 7 (term ≤ 3 years,
  first amortization ≤ 2 years, ≤ 3 draws within 9 months with the first at signature, bonification 75 % / 50 % on
  min(nominal, reference rate)).
* Regulamento da CMVM 2/2016 art. 6-A (prior complaint to the entity; 15 business days), art. 10 (liminary archive;
  10 business days to complete), art. 11 (15 business days for replies, + 5 for special complexity).

## Modelling choices and readings
* Rates are milli-percent (`Rate`); 1 basis point = 10. Bonified rates are kept exact in units of 10⁻⁵ milli-percent
  (`rate * 100000`), no rounding being stated.
* «até 100 % / até 90 % de bonificação» (Port. 90/2021 art. 6 n.º 5) are ceilings: the granted percentage is an input,
  capped. The turnover average is compared without division (`last + prev ≤ 2 × 500 000 €`).
* Port. 90/2021 art. 6 n.º 8: the floor margin applies by contract year 1..6; outside that range there is no loan.
* Port. 77/2022 art. 14 n.º 4 «aumentada de forma proporcional, conforme o número de residências» is read as 25 % per
  residence managed. Art. 15 n.º 4 scales by capacity («capacidade inferior a 5»), kept exact (`alloc × 5 ≥ base ×
  capacity`); the two direct-action helpers (100 % + 50 %) are counted as a 150 % total.
* Port. 77/2022 entry into force (art. 31: first business day after publication on 2022-02-03, DB header) is computed
  with the holiday calendar as an input.
* Port. 302/2024 art. 4 n.º 3 «nos últimos três anos»: a contract that ended at least 36 months before the reference
  date no longer bars; a current one always does. The saving clause of art. 8 n.º 3 of the RJ USF (not read here) is a
  Boolean input. Port. 302/2024 has no entry-into-force article in the DB, so art. 13's start is a parameter.
* Port. 328/2024 enters into force the day after publication (art. 13; published 2024-12-18 per DB header). Art. 4's
  30 days have no stated trigger: parameter.
* Port. 185-B/2025 art. 16 n.º 3: «até 31 de outubro» gives no year; the year is a parameter.
* Port. 433/2026 art. 3 n.º 2: each application is reduced to `req × cap / total` (floor in cents); art. 4: the gross
  grant equivalent of a loan is computed under Regulation (EU) 2023/2831, outside the text: input.
* CMVM business-day periods use a business-day index (calendar outside the text). Art. 6-A n.º 3 «Findo o prazo»: the
  complainant may go to the CMVM from the business day after the 15th.

## Findings
None.

## Notes (not findings)
* Port. 90/2021 art. 6: with bank rate ≤ reference rate and 100 % bonification the borrower would pay 0 %, so the n.º 8
  floor is what the small firm pays (`small_firm_full_bonus_pays_floor`).
* Port. 77/2022 art. 14 n.º 4: from 5 residences the director's allocation exceeds 100 % (`director_over_full_time`),
  so it cannot be met by a single full-time director; the text is silent.
* Port. 302/2024 art. 13 gives the 2024 identification to ACSS, I. P., whereas art. 2 n.º 1 gives the annual one to the
  DE-SNS, I. P.; a transitional allocation, not a conflict.
* Port. 185-B/2025 art. 15 n.º 3 says «apoio financeiro previsto no n.º 2» though the support is set in n.º 1 (n.º 2
  refers back to it); harmless. Support requires a room capacity ≥ 20 (`support_needs_capacity_20`), and under n.º 6
  only 20 of the ≥ 20 children can be under a cooperation agreement when capacity is 25 (`agreement_cap_25`).
* Port. 433/2026 art. 7: with the first amortization at month 24 of a 36-month loan only two annual instalments
  remain (`instalments_first_at_24`). The borrower always pays at least 25 % / 50 % of the nominal rate
  (`borrower_pays_quarter_of_nominal`).
* CMVM art. 6-A n.º 3: an early reply does not open the CMVM route before the 15 business days end
  (`early_reply_no_shortcut`).

## Left out
Portaria 302/2024 art. 4 n.ºs 1–2 and art. 5 n.ºs 1–5 (team adequacy, publication and content of the notice:
judgment / procedure, folded into Boolean inputs where they condition a rule). Powers of the technical director and
team (Port. 77/2022 art. 14 n.ºs 2–3, art. 15 n.ºs 3, 5–6) and the PIA principles (art. 19 n.º 2) are descriptive.
-/

namespace Law.Acts.Varios.P2017

open Law

/-! ## Shared helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `a` is no later than `b`, by day count. -/
def onOrBefore (a b : Date) : Bool := decide (a.toDays ≤ b.toDays)

/-! ## Portaria 90/2021 — bonified loans to beneficiaries of DL 15/2020 -/

/-- Source: Portaria 90/2021 [corpo] art. 5 (vigor 2022-02-03). A loan is validly formalized if it was already formalized when the portaria entered into force, or by written contract (in IFAP terms) signed by 30 June 2022. -/
def loanFormalizedInTime (alreadyFormalized writtenContract ifapTerms : Bool) (signing : Date) : Bool :=
  alreadyFormalized || (writtenContract && ifapTerms && onOrBefore signing ⟨2022, 6, 30⟩)

/-- Source: Portaria 90/2021 [corpo] art. 6 n.ºs 1–2 (vigor 1900-01-01). Loan structure: term at most 6 years (72 months) from signature, between 1 and 3 draws, all within 12 months of signature. -/
def loan90StructureOk (termMonths draws lastDrawMonth : Nat) : Bool :=
  decide (termMonths ≤ 72) && decide (1 ≤ draws) && decide (draws ≤ 3) && decide (lastDrawMonth ≤ 12)

/-- Source: Portaria 90/2021 [corpo] art. 6 n.º 1 (vigor 1900-01-01). The first (annual, equal) amortization falls due one year after the planned date of the first draw. -/
def loan90FirstAmortization (plannedFirstDraw : Date) : Date := addMonths plannedFirstDraw 12

/-- Source: Portaria 90/2021 [corpo] art. 6 n.ºs 5, 7 (vigor 1900-01-01). Turnover tier: firms in activity for under two years use the last year; others the average of the last two years. True = up to 500 000 € (100 % tier). Compared without division. -/
def smallTurnover (underTwoYears : Bool) (last prev : Cents) : Bool :=
  if underTwoYears then decide (last ≤ 50000000) else decide (last + prev ≤ 2 * 50000000)

/-- Source: Portaria 90/2021 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Maximum bonification (milli-percent of the base rate): 100 % up to 500 000 € of turnover, 90 % above. -/
def maxBonus90 (small : Bool) : Rate := if small then 100000 else 90000

/-- Source: Portaria 90/2021 [corpo] art. 6 n.º 8 (vigor 1900-01-01). Credit-risk margin over the IBOR floor (milli-percent; 1 bp = 10) by contract year: 25 bp in year 1, 50 bp in years 2–3, 100 bp in years 4–6. -/
def floorMargin : Nat → Option Rate
  | 1 => some 250
  | 2 | 3 => some 500
  | 4 | 5 | 6 => some 1000
  | _ => none

/-- Source: Portaria 90/2021 [corpo] art. 6 n.ºs 3, 5, 6, 8 (vigor 1900-01-01). Rate borne by the beneficiary, scaled by 100 000: bank rate minus the granted bonification (capped by tier) applied on the lower of reference rate and bank rate, but never below IBOR + margin for that contract year. `none` outside years 1–6. -/
def borrowerRate90 (small : Bool) (granted bank ref ibor : Rate) (year : Nat) : Option Int :=
  match floorMargin year with
  | none => none
  | some mg =>
    let pct := max 0 (min granted (maxBonus90 small))
    let base := min ref bank
    some (max (bank * 100000 - pct * base) ((ibor + mg) * 100000))

/-- The floor margin never decreases over the life of the loan. -/
theorem floorMargin_monotone (a b : Nat) (ma mb : Rate) (hab : a ≤ b)
    (ha : floorMargin a = some ma) (hb : floorMargin b = some mb) : ma ≤ mb := by
  have hb6 : b < 7 := by
    rcases Nat.lt_or_ge b 7 with h | h
    · exact h
    · obtain ⟨n, rfl⟩ : ∃ n, b = n + 7 := ⟨b - 7, by omega⟩
      simp [floorMargin] at hb
  have ha1 : 1 ≤ a := by
    rcases a with _ | a
    · simp [floorMargin] at ha
    · omega
  have key : ∀ x y : Fin 7, 1 ≤ x.val → x ≤ y →
      (floorMargin x.val).getD 0 ≤ (floorMargin y.val).getD 0 := by decide
  have := key ⟨a, by omega⟩ ⟨b, hb6⟩ ha1 hab
  simp only [ha, hb, Option.getD_some] at this
  exact this

/-- Small firm, 100 % bonification and a bank rate not above the reference rate: the bonification wipes out the
interest, so the beneficiary pays exactly the n.º 8 floor (whenever that floor is non-negative). -/
theorem small_firm_full_bonus_pays_floor (bank ref ibor : Rate) (year : Nat) (mg : Rate)
    (hm : floorMargin year = some mg) (hb : bank ≤ ref) (hf : 0 ≤ ibor + mg) :
    borrowerRate90 true 100000 bank ref ibor year = some ((ibor + mg) * 100000) := by
  unfold borrowerRate90; rw [hm]
  have hp : max (0 : Int) (min 100000 100000) = 100000 := by decide
  have hmin : min ref bank = bank := Int.min_eq_right hb
  simp only [maxBonus90, if_true, hp, hmin, Option.some.injEq]
  have h0 : bank * 100000 - 100000 * bank = 0 := Int.sub_eq_zero.2 (Int.mul_comm _ _)
  rw [h0]; exact Int.max_eq_right (by unfold Rate at *; omega)

/-- Whatever is granted, the beneficiary's rate is at least the floor and at most the bank rate or the floor. -/
theorem borrowerRate90_bounds (s : Bool) (g bank ref ibor : Rate) (year : Nat) (r : Int) (hb : 0 ≤ bank) (hr0 : 0 ≤ ref)
    (h : borrowerRate90 s g bank ref ibor year = some r) :
    ∃ mg, floorMargin year = some mg ∧ (ibor + mg) * 100000 ≤ r ∧ r ≤ max (bank * 100000) ((ibor + mg) * 100000) := by
  unfold borrowerRate90 at h
  cases hm : floorMargin year with
  | none => rw [hm] at h; contradiction
  | some mg =>
    rw [hm] at h; simp only [Option.some.injEq] at h
    refine ⟨mg, rfl, ?_, ?_⟩
    · rw [← h]; exact Int.le_max_right _ _
    · rw [← h]
      have hp : 0 ≤ max 0 (min g (maxBonus90 s)) := Int.le_max_left _ _
      have hbase : 0 ≤ min ref bank := by
        rcases Int.le_total ref bank with h' | h'
        · rw [Int.min_eq_left h']; exact hr0
        · rw [Int.min_eq_right h']; exact hb
      have : 0 ≤ max 0 (min g (maxBonus90 s)) * min ref bank := Int.mul_nonneg hp hbase
      apply Int.max_le.2
      constructor
      · exact Int.le_trans (Int.sub_le_self _ this) (Int.le_max_left _ _)
      · exact Int.le_max_right _ _

/-! ## Portaria 77/2022 — Residência de Autonomização e Inclusão (RAI) -/

/-- Source: Portaria 77/2022 [decreto] art. 31 (vigor 1900-01-01). Publication date (DB header) of the portaria; it enters into force on the first business day after it. -/
def portaria77Publication : Date := ⟨2022, 2, 3⟩

/-- First day after `t` that is a weekday and not a holiday (search bounded to 14 days). -/
def firstBusinessDayAfter (isHoliday : Date → Bool) (t : Date) : Date :=
  go 14 1
where
  go : Nat → Nat → Date
  | 0, k => t.addDays k
  | fuel + 1, k =>
    let c := t.addDays k
    if c.weekday < 5 && !isHoliday c then c else go fuel (k + 1)

/-- Source: Portaria 77/2022 [decreto] art. 31 (vigor 1900-01-01). Entry into force: the first business day after publication (holidays are an input). -/
def portaria77Entry (isHoliday : Date → Bool) : Date := firstBusinessDayAfter isHoliday portaria77Publication

/-- Source: Portaria 77/2022 [decreto] art. 6 (vigor 1900-01-01). Addressees: persons with disability, aged 18 or more, whose autonomy project can be supported towards community living (judgment input). -/
def raiAddressee (disability : Bool) (age : Nat) (autonomyProjectSupportable : Bool) : Bool :=
  disability && decide (18 ≤ age) && autonomyProjectSupportable

/-- Source: Portaria 77/2022 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The capacity of a RAI is at most 5 persons. -/
def raiCapacityOk (capacity : Nat) : Bool := decide (capacity ≤ 5)

/-- Source: Portaria 77/2022 [decreto] art. 14 n.ºs 1, 4 (vigor 2025-05-01). Technical director: a higher-education graduate in social/behavioural sciences, social work or health; minimum allocation (percent of full time) 25 % per residence managed by the entity. -/
def directorOk (higherEducation relevantArea : Bool) (residences allocationPct : Nat) : Bool :=
  higherEducation && relevantArea && decide (25 * residences ≤ allocationPct)

/-- From 5 residences the required allocation is above one full-time post. -/
theorem director_over_full_time (h e : Bool) (n p : Nat) (hn : 5 ≤ n) (hok : directorOk h e n p = true) :
    100 < p := by
  unfold directorOk at hok; simp at hok; omega

/-- Professional roles of art. 15 n.º 2. -/
inductive RaiRole | psychologist | socialWorker | rehabilitation | directActionHelpers
  deriving DecidableEq, Repr

/-- Source: Portaria 77/2022 [decreto] art. 15 n.º 2 (vigor 2025-05-01). Minimum allocation (percent) for a 5-resident RAI: psychologist 25 %, social worker 25 %, rehabilitation technician 25 %, direct-action helpers 100 % + 50 %. -/
def raiStaffBase : RaiRole → Nat
  | .psychologist => 25
  | .socialWorker => 25
  | .rehabilitation => 25
  | .directActionHelpers => 150

/-- Source: Portaria 77/2022 [decreto] art. 15 n.ºs 2, 4, 7 (vigor 2025-05-01). Staffing check: for each role the paid staff allocation must reach the base scaled by capacity/5 (n.º 4 for capacity below 5). Volunteers' allocation is passed but never counted (n.º 7). -/
def raiStaffOk (capacity : Nat) (paid _volunteers : RaiRole → Nat) : Bool :=
  [RaiRole.psychologist, .socialWorker, .rehabilitation, .directActionHelpers].all
    fun r => decide (raiStaffBase r * min capacity 5 ≤ paid r * 5)

/-- A staffing that suffices for some capacity suffices for any smaller one. -/
theorem raiStaff_antitone (c c' : Nat) (p v : RaiRole → Nat) (h : c' ≤ c) (hok : raiStaffOk c p v = true) :
    raiStaffOk c' p v = true := by
  unfold raiStaffOk at *
  simp only [List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true, decide_eq_true_eq] at *
  have hm : min c' 5 ≤ min c 5 := by omega
  obtain ⟨h1, h2, h3, h4⟩ := hok
  exact ⟨Nat.le_trans (Nat.mul_le_mul_left _ hm) h1, Nat.le_trans (Nat.mul_le_mul_left _ hm) h2,
    Nat.le_trans (Nat.mul_le_mul_left _ hm) h3, Nat.le_trans (Nat.mul_le_mul_left _ hm) h4⟩

/-- Source: Portaria 77/2022 [decreto] art. 19 n.ºs 2–3 (vigor 1900-01-01). The (mandatory) PIA must be reviewed at least every six months: latest date for the next review. -/
def piaNextReview (lastReview : Date) : Date := addMonths lastReview 6

/-- Source: Portaria 77/2022 [decreto] art. 19 n.ºs 2, 3, 5 (vigor 1900-01-01). PIA compliance at date `t`: it exists, it is dated and signed by the resident (or representative) and all participating professionals, and `t` is no later than six months after the last review. -/
def piaCompliant (exists_ datedSigned : Bool) (lastReview t : Date) : Bool :=
  exists_ && datedSigned && onOrBefore t (piaNextReview lastReview)

/-- Source: Portaria 77/2022 [decreto] art. 21 n.ºs 1, 3, 4 (vigor 1900-01-01). A change to the (mandatory) internal regulation is lawful when made with the residents' participation, communicated to them, and communicated to ISS, I. P., at least 30 days before it enters into force. -/
def regulationChangeOk (residentsParticipated communicatedToResidents : Bool) (issNotice entry : Date) : Bool :=
  residentsParticipated && communicatedToResidents && decide (issNotice.toDays + 30 ≤ entry.toDays)

/-- Source: Portaria 77/2022 [decreto] art. 28 (vigor 1900-01-01). RAI already operating must adapt within 24 months of the portaria's entry into force: deadline. -/
def raiAdaptationDeadline (isHoliday : Date → Bool) : Date := addMonths (portaria77Entry isHoliday) 24

/-- With no holiday on the intervening days, the portaria entered into force on Friday 2022-02-04 and the adaptation
deadline is 2024-02-04. -/
example : portaria77Entry (fun _ => false) = ⟨2022, 2, 4⟩ ∧
    raiAdaptationDeadline (fun _ => false) = ⟨2024, 2, 4⟩ := by decide +kernel

/-! ## Portaria 302/2024 — USF modelo C -/

/-- Source: Portaria 302/2024 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Need for a USF modelo C (cumulative): family-doctor coverage below the national average for more than a year at the assessment date, and at least 4 000 users without a family doctor (or the saving clause of art. 8 n.º 3 of the RJ USF applies — input). -/
def usfCNeed (coverage nationalAvg : Rate) (belowSince assessment : Date) (usersWithoutDoctor : Nat)
    (art8n3Applies : Bool) : Bool :=
  decide (coverage < nationalAvg) && decide ((addMonths belowSince 12).toDays < assessment.toDays)
    && (decide (4000 ≤ usersWithoutDoctor) || art8n3Applies)

/-- Source: Portaria 302/2024 [corpo] art. 4 n.º 3 (vigor 1900-01-01). A team member or promoter's partner is eligible unless he has an indefinite-term contract with the public health sector, or had one ending less than three years before the reference date. -/
def usfCMemberEligible (currentIndefinite : Bool) (lastIndefiniteEnd : Option Date) (reference : Date) : Bool :=
  !currentIndefinite &&
    match lastIndefiniteEnd with
    | none => true
    | some e => onOrBefore (addMonths e 36) reference

/-- Award criterion of the ULS (art. 5 n.º 7). -/
inductive UsfAward | lowestPrice | mostAdvantageous
  deriving DecidableEq, Repr

/-- Source: Portaria 302/2024 [corpo] art. 5 n.º 7 (vigor 1900-01-01). Score of a bid (higher is better) from a price score and an objective-factors score (each 0–100): under the most-advantageous criterion price weighs 65 % and the objective factors 35 %; under lowest price only price counts. -/
def usfCScore (c : UsfAward) (priceScore otherScore : Nat) : Nat :=
  match c with
  | .lowestPrice => 100 * priceScore
  | .mostAdvantageous => 65 * priceScore + 35 * otherScore

/-- Under the most-advantageous criterion no objective-factor advantage can beat a price score lead of more than
35/65 of the gap: a bid that is 54 points better on price always wins (with scores in 0–100). -/
theorem price_lead_decides (p1 o1 p2 o2 : Nat) (ho : o2 ≤ 100) (hp : p2 + 54 ≤ p1) :
    usfCScore .mostAdvantageous p2 o2 < usfCScore .mostAdvantageous p1 o1 := by
  simp only [usfCScore]; omega

/-- Source: Portaria 302/2024 [corpo] art. 13 (vigor 1900-01-01). For 2024, ACSS identifies the needs within 30 days after the portaria's entry into force (entry date: parameter). -/
def usfC2024IdentificationDeadline (entry : Date) : Date := entry.addDays 30

/-! ## Portaria 328/2024 — merger of CENFIC into CICCOPN -/

/-- Source: Portaria 328/2024 [corpo] art. 13 (vigor 1900-01-01). Entry into force: the day after publication (art. 13), published 2024-12-18 (DB header). -/
def portaria328Entry : Date := (⟨2024, 12, 18⟩ : Date).addDays 1

/-- Source: Portaria 328/2024 [corpo] art. 4 (vigor 1900-01-01). IEFP concludes the protocol within 30 consecutive days (trigger not stated: `start`), and it takes effect only once homologated by the minister. -/
def mergerProtocolOk (start signed : Date) (homologated : Bool) : Bool :=
  onOrBefore signed (start.addDays 30) && homologated

/-- Source: Portaria 328/2024 [corpo] art. 12 n.ºs 1–2 (vigor 2025-09-20). Deadline for IEFP's evaluation of the CENFIC/CICCOPN protocols, which remain in force meanwhile: 90 days from entry into force. -/
def protocolEvaluationDeadline : Date := portaria328Entry.addDays 90

example : portaria328Entry = ⟨2024, 12, 19⟩ ∧ protocolEvaluationDeadline = ⟨2025, 3, 19⟩ := by decide +kernel

/-- Training centres named in art. 12 n.º 3. -/
inductive Centre | CENFIC | CICCOPN | other
  deriving DecidableEq, Repr

/-- Source: Portaria 328/2024 [corpo] art. 12 n.º 3 (vigor 2025-09-20). Legal references to CENFIC are read as references to CICCOPN. -/
def readReference : Centre → Centre
  | .CENFIC => .CICCOPN
  | c => c

/-! ## Portaria 185-B/2025 — new pre-school rooms in IPSS -/

/-- Source: Portaria 185-B/2025 [corpo] art. 15 n.ºs 1–3 (vigor 1900-01-01). One-off compensation per new room: 15 000 € if the legal requirements and the amendment to the operating licence are met and the room is actually occupied by at least 20 children; otherwise nothing. -/
def roomCompensation (requirementsMet licenceAmended : Bool) (children : Nat) : Cents :=
  if requirementsMet && licenceAmended && decide (20 ≤ children) then 1500000 else 0

/-- Source: Portaria 185-B/2025 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Users covered by a cooperation agreement: at most 80 % of the capacity installed. -/
def agreementUsersOk (users capacity : Nat) : Bool := decide (100 * users ≤ 80 * capacity)

/-- With a capacity of 25, at most 20 users are covered (the text's own example). -/
theorem agreement_cap_25 (u : Nat) : agreementUsersOk u 25 = true ↔ u ≤ 20 := by
  simp [agreementUsersOk]; omega

/-- Paying a room requires a capacity of at least 20 (children cannot exceed capacity). -/
theorem support_needs_capacity_20 (r l : Bool) (children capacity : Nat) (hc : children ≤ capacity)
    (h : roomCompensation r l children ≠ 0) : 20 ≤ capacity := by
  unfold roomCompensation at h
  split at h
  · rename_i hh; simp at hh; omega
  · exact absurd rfl h

/-- Source: Portaria 185-B/2025 [corpo] art. 16 n.ºs 3–4 (vigor 1900-01-01). Payment is lawful if the n.º 3 of art. 15 requirement (≥ 20 children) still holds and it is made in full by 31 October of the year concerned (parameter). -/
def paymentOk (year : Nat) (children : Nat) (paidOn : Date) : Bool :=
  decide (20 ≤ children) && onOrBefore paidOn ⟨year, 10, 31⟩

/-- Source: Portaria 185-B/2025 [corpo] art. 16 n.º 5 (vigor 1900-01-01). Amount to restitute: the support received if the room did not operate for the minimum three school years (art. 15 n.º 4), else nothing. -/
def roomRestitution (received : Cents) (schoolYearsOperated : Nat) : Cents :=
  if schoolYearsOperated < 3 then received else 0

/-! ## Portaria 433/2026 — «Linha de Tesouraria - Setor Vinícola II» -/

/-- Source: Portaria 433/2026 [corpo] art. 1 n.ºs 2–3 (vigor 1900-01-01). Restructuring of credits under Portaria 221-A/2024/1 is eligible only for outstanding capital and if its art. 7 n.º 2 was complied with (input), and may not exceed 50 % of the amount financed under this line. -/
def restructuringOk (art7n2Complied : Bool) (restructuring financed : Cents) : Bool :=
  art7n2Complied && decide (2 * restructuring ≤ financed)

/-- Source: Portaria 433/2026 [corpo] art. 3 (vigor 1900-01-01). Global amount of the line: 110 000 000 € (cents). -/
def wineLineCap : Nat := 11000000000

/-- Source: Portaria 433/2026 [corpo] art. 3 n.º 2 (vigor 1900-01-01). If total demand exceeds the cap, each application is reduced in proportion (floor, cents). -/
def proRata (req total : Nat) : Nat :=
  if total ≤ wineLineCap then req else req * wineLineCap / total

theorem proRata_le (req total : Nat) : proRata req total ≤ req := by
  unfold proRata; split
  · exact Nat.le_refl _
  · rename_i h
    have ht : 0 < total := by unfold wineLineCap at h; omega
    apply (Nat.div_le_iff_le_mul_add_pred ht).2
    have : req * wineLineCap ≤ req * total := Nat.mul_le_mul_left _ (by omega)
    calc req * wineLineCap ≤ req * total := this
      _ ≤ req * total + (total - 1) := Nat.le_add_right _ _
      _ = total * req + (total - 1) := by rw [Nat.mul_comm]

private theorem div_add_div_le (a b t : Nat) : a / t + b / t ≤ (a + b) / t := by
  rcases Nat.eq_zero_or_pos t with h | h
  · subst h; simp
  · apply (Nat.le_div_iff_mul_le h).2
    have h1 := Nat.div_mul_le_self a t
    have h2 := Nat.div_mul_le_self b t
    rw [Nat.add_mul]; omega

private theorem sum_scaled_le (l : List Nat) (c t : Nat) :
    (l.map (fun r => r * c / t)).sum ≤ l.sum * c / t := by
  induction l with
  | nil => simp
  | cons a l ih =>
    simp only [List.map_cons, List.sum_cons]
    calc a * c / t + (l.map (fun r => r * c / t)).sum ≤ a * c / t + l.sum * c / t := Nat.add_le_add_left ih _
      _ ≤ (a * c + l.sum * c) / t := div_add_div_le _ _ _
      _ = (a + l.sum) * c / t := by rw [Nat.add_mul]

/-- After the pro-rata reduction the applications fit within the 110 M€ line. -/
theorem proRata_fits (l : List Nat) : (l.map (fun r => proRata r l.sum)).sum ≤ wineLineCap := by
  by_cases h : l.sum ≤ wineLineCap
  · simp only [proRata, h, if_true, List.map_id']
  · simp only [proRata, h, if_false]
    have ht : 0 < l.sum := by unfold wineLineCap at h; omega
    calc (l.map (fun r => r * wineLineCap / l.sum)).sum ≤ l.sum * wineLineCap / l.sum := sum_scaled_le _ _ _
      _ = wineLineCap := by rw [Nat.mul_comm]; exact Nat.mul_div_cancel _ ht

/-- Source: Portaria 433/2026 [corpo] art. 4 (vigor 1900-01-01). Individual credit is lawful if it does not exceed the unpaid value of the 2025 harvest plus the annual grape purchases of the best of the last three closed years, plus the outstanding capital restructured under art. 1 n.ºs 2–3, and if the de minimis aid it generates (gross grant equivalent, input) added to the undertaking's de minimis aid of the three-year period does not exceed 300 000 €. -/
def wineCreditOk (credit unpaid2025 p1 p2 p3 restructuring priorDeMinimis gge : Cents) : Bool :=
  decide (credit ≤ unpaid2025 + max p1 (max p2 p3) + restructuring) &&
    decide (priorDeMinimis + gge ≤ 30000000)

/-- Loan purpose (art. 7 n.º 5). -/
inductive WinePurpose | grapePayment | restructuring
  deriving DecidableEq, Repr

/-- Source: Portaria 433/2026 [corpo] art. 7 n.ºs 1–2 (vigor 1900-01-01). Loan structure (months from signature): term ≤ 36, first amortization ≤ 24, 1–3 draws all within 9 months, the first at signature (month 0). -/
def wineLoanStructureOk (termMonths firstAmortMonth draws firstDrawMonth lastDrawMonth : Nat) : Bool :=
  decide (termMonths ≤ 36) && decide (firstAmortMonth ≤ 24) && decide (1 ≤ draws) && decide (draws ≤ 3)
    && decide (firstDrawMonth = 0) && decide (lastDrawMonth ≤ 9)

/-- Source: Portaria 433/2026 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Number of annual equal capital instalments, from the first amortization month to the end of the term. -/
def wineInstalments (termMonths firstAmortMonth : Nat) : Nat := (termMonths - firstAmortMonth) / 12 + 1

theorem instalments_first_at_24 : wineInstalments 36 24 = 2 ∧ wineInstalments 36 12 = 3 := by decide

/-- Source: Portaria 433/2026 [corpo] art. 7 n.ºs 5–6 (vigor 1900-01-01). Bonification percentage: 75 % for grape-payment credit, 50 % for restructuring credit. -/
def wineBonus : WinePurpose → Rate
  | .grapePayment => 75000
  | .restructuring => 50000

/-- Source: Portaria 433/2026 [corpo] art. 7 n.ºs 3, 5, 6 (vigor 1900-01-01). Rate borne by the borrower (scaled by 100 000): nominal rate minus the bonification percentage applied on the nominal rate, or on the reference rate (DL 359/89) if that is lower. -/
def wineBorrowerRate (p : WinePurpose) (nominal ref : Rate) : Int :=
  nominal * 100000 - wineBonus p * min nominal ref

/-- The borrower always pays at least 25 % (grape payment) or 50 % (restructuring) of the nominal rate, and never
more than the nominal rate. -/
theorem borrower_pays_quarter_of_nominal (p : WinePurpose) (nominal ref : Rate) (hn : 0 ≤ nominal) (hr : 0 ≤ ref) :
    (100000 - wineBonus p) * nominal ≤ wineBorrowerRate p nominal ref ∧ wineBorrowerRate p nominal ref ≤ nominal * 100000 := by
  unfold wineBorrowerRate
  rcases Int.le_total nominal ref with h' | h'
  · rw [Int.min_eq_left h']
    cases p <;> simp only [wineBonus] <;> unfold Rate at * <;> omega
  · rw [Int.min_eq_right h']
    cases p <;> simp only [wineBonus] <;> unfold Rate at * <;> omega

/-! ## Regulamento da CMVM 2/2016 — complaints (business-day index) -/

/-- Source: Regulamento da CMVM 2/2016 [corpo] art. 6-A (vigor 2019-03-28). A complaint may be filed with the CMVM on business day `now` only if it was first filed in writing with the entity (on day `filed`) and the entity's 15-business-day reply period has ended, whether or not it replied. -/
def mayComplainToCMVM (priorWrittenComplaint : Bool) (filed now : Nat) (_replied : Bool) : Bool :=
  priorWrittenComplaint && decide (filed + 15 < now)

theorem early_reply_no_shortcut (f n : Nat) (h : n ≤ f + 15) : mayComplainToCMVM true f n true = false := by
  simp [mayComplainToCMVM]; omega

/-- Source: Regulamento da CMVM 2/2016 [corpo] art. 10 (vigor 2019-03-28). Archive: liminary when the parties cannot be identified, the text is unintelligible or the complaint is manifestly groundless; otherwise, when data were requested (on business day `requested`), if they are not sent within 10 business days. -/
def complaintArchived (unidentified unintelligible manifestlyGroundless : Bool) (requested : Option Nat)
    (supplied : Option Nat) : Bool :=
  unidentified || unintelligible || manifestlyGroundless ||
    match requested with
    | none => false
    | some r => match supplied with
      | none => true
      | some s => decide (r + 10 < s)

/-- Source: Regulamento da CMVM 2/2016 [corpo] art. 11 n.ºs 3–4 (vigor 2019-03-28). Last business day for a party's reasoned reply to a CMVM request: 15 business days, extendable by the CMVM by up to 5 more in cases of special complexity. A missing reply does not stop the analysis (so no sanction is modelled). -/
def partyReplyDeadline (request : Nat) (specialComplexity : Bool) (extension : Nat) : Nat :=
  request + 15 + (if specialComplexity then min extension 5 else 0)

theorem partyReply_max (r e : Nat) (c : Bool) : partyReplyDeadline r c e ≤ r + 20 := by
  unfold partyReplyDeadline; cases c <;> simp <;> omega

end Law.Acts.Varios.P2017
