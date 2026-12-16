import Law.Common

/-!
# Varios batch 1958: tourist trains, Presidency staff, ex-prisoner-of-war pensions, chocolate, silo concessions,
# animal-feed additives, social-security data interconnection, civil protection teams, pre-packaged products

## Articles formalized
* DL 249/2000 art. 20 (existing operators: 60 days to conform and apply), 22 (entry into force 90 days after
  publication on 2000-10-13: 2001-01-11).
* DL 288/2000 art. 15 (recruitment of the car-park foreman: ≥ 10 years as light-vehicle driver rated "Muito bom";
  index scale 190…245), 16 (mordomo: one-year commission renewable to the end of the mandate, may end at any time,
  TRU level 16), 17 (requisition / secondment ≤ 1 year, renewable, lapses at the end of the mandate), 20 n.º 3
  (project-coordinator supplement ≤ 30 index points, total ≤ chefe de divisão), 22 (fixed-term contracts ≤ 2 years,
  exceptional, one-year gap before a new contract of the same nature and object with the same worker).
* DL 161/2001 art. 3 (survivor classes a)–f) in order of preference, descendant age conditions, equal shares with the
  spouse / art. 2020.º CC person never below one half, accrual), 7 (exclusions), 12 (single joint request).
* DL 229/2003 art. 3 (vegetable fats ≤ 5 % of the product net of other edible matter; mandatory statement), 4 (labelling:
  cocoa-content statement, assortment name, quality qualifiers 43/26, 30/18/4,5, 16 %), 7 (accessory sanctions,
  b)–g) ≤ 2 years from the final decision).
* DL 29/2003 art. 3 (two contests; concedent passes from the State to APL / APDL 30 days after signature).
* DL 6/2007 art. 4 a) (definition of feed additive: at least one of seven functions).
* DL 309/2007 art. 8 (monthly update for social benefits and income), 9 (30-day answer), 10 (destruction 5 years after
  collection, or 5 years after the payment ceases; none while judicial proceedings are pending).
* DL 75/2007 art. 22 n.º 3 (team coordinator supplement 10 % of index 100, total capped).
* DL 199/2008 art. 1 (scope 5 g / 5 ml to 10 kg / 10 l), 5 (minimum digit height 6/4/3/2 mm; document retention 1/3/5
  years), 10 (contraordenação económica leve; RJCE leve frame read from DL 9/2021).

## Modelling choices and readings
* Quantities in grams or millilitres (`Nat`), percentages in tenths of a percent (4,5 % = 45), money in cents.
  Values outside the text (TRU level 16, index-point value, chefe de divisão pay, index 100 of the managers' scale,
  dirigente intermédio de 2.º grau pay) are parameters.
* Day counts are calendar days from the trigger, excluded (`Date.addDays`); year periods are added on the calendar label
  (`plusYears`), the 29 February edge not treated.
* DL 249/2000 art. 20 does not say from when the 60 days run; the trigger is a parameter, and `art20DeadlineFromEIF`
  instantiates it with the entry into force (art. 22), the natural reading.
* DL 288/2000 art. 16 and 17: a commission / requisition ends at the earliest of: its current one-year period, the end
  of the presidential mandate, and (art. 16 n.º 2) an earlier termination. Art. 17 says the mandate end causes lapse;
  art. 16 says only "até ao fim do mandato", read the same way.
* DL 161/2001 art. 3 n.º 3: with a spouse (or art. 2020.º person) and `n` beneficiaries in all, the spouse gets
  `max(1/n, 1/2)` and the others share the remainder equally. Shares are fractions `(num, den)`.
  n.º 4 (accrual) is encoded literally: the lost share is split equally among the remaining beneficiaries.
* DL 161/2001 art. 7 n.º 1: if the ex-prisoner himself falls under n.º 1 the pension "não pode ser atribuída" at all,
  so no survivor can claim it (`prisoner_exclusion_blocks_all`).
* DL 229/2003 art. 4 e) i) "43 % ... dos quais pelo menos 26 % de manteiga de cacau": both percentages read as of the
  product (the Directive 2000/36/CE reading), not 26 % of the 43 %.
* DL 309/2007 art. 10: "contando-se, neste caso" is read as referring to the payment exception only; with judicial
  proceedings pending no destruction date runs. The payment exception applies when payment is still being made when
  the 5 years from collection expire.
* DL 199/2008 art. 5 n.º 3 b) "entre 3 e 18 meses" read as 3 < s ≤ 18, so that a) "até 3 meses" keeps 3 months.

## Theorems (no findings)
* `digitHeight_mono`, `digitHeight_scope`: the four digit-height bands of DL 199/2008 art. 5 partition the scope of
  art. 1 and never decrease with the quantity.
* `retention_readings_differ_at_3`: if "entre 3 e 18" is read inclusively, a product with a 3-month shelf life falls
  under both a) (1 year) and b) (3 years); the only overlapping point. Left as a note: the stricter period is safe.
* `spouse_share_ge_half`, `spouse_floor_binds_iff`: the spouse's floor changes the equal split exactly when there are
  three or more beneficiaries.
* `accrual_vs_recompute`: after one child loses the right (spouse + 3 children), literal accrual (n.º 4) gives the
  spouse 5/9 and each child 2/9, while recomputing n.º 3 would give 1/2 and 1/4. Note, not a finding: n.º 4 is clear.
* `destruction_cliff`: DL 309/2007 art. 10: payment ceasing one day before or after the 5-year mark moves the
  destruction date by about five years.
* `commission_within_mandate`, `art16_mordomo_ends_by_mandate`: no term outlives the mandate.
* `supplement75_total_le_cap`, `supplement288_zero_at_cap`: the caps bind as stated.
* `rjceLeve_nonempty`, `rjceLeve_mono`: the RJCE leve frames are non-empty and rise with company size.

## Notes (not findings)
* DL 288/2000 art. 15 n.º 1 "anos de serviço na categoria classificação de Muito bom" lacks a "com": read as service in
  the category with a "Muito bom" rating. Art. 22 n.º 2 "conselho sdministrativo": typo.
* DL 229/2003 art. 3 n.º 1 lists annex I part A n.os 3, 4, 5, 6, 8, 9 while art. 4 c) lists 3, 4, 5, 8, 9 (no 6);
  different purposes, not a conflict.
* DL 161/2001 art. 3 n.º 4 does not say what happens when the last member of a class loses the right (no passage to
  the next class is stated); not modelled.

## Left out
DL 249/2000 art. 18 and DL 208/2008 art. 3 (triaged); DL 288/2000 art. 20 n.º 1–2 (internal organisation);
DL 29/2003 art. 3 n.º 5–6 (committee competences); DL 6/2007 art. 4 b)–j) (classifications with no decidable
threshold); DL 309/2007 art. 9 n.º 1 (right of access by reference to Lei 67/98); negligence and attempt under the RJCE.
-/

namespace Law.Acts.Varios.P1958

open Law

/-- Same calendar label `k` years later (29 February not treated). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Same calendar label `k` months later (day not clamped). -/
def plusMonths (d : Date) (k : Nat) : Date :=
  let t := d.m - 1 + k
  ⟨d.y + t / 12, t % 12 + 1, d.d⟩

/-- Earlier of two dates. -/
def minDate (a b : Date) : Date := if a ≤ b then a else b

/-! ## DL 249/2000 (tourist trains) -/

/-- Publication date of DL 249/2000 (DR n.º 237/2000, 2000-10-13). -/
def pub249 : Date := ⟨2000, 10, 13⟩

/-- Source: DL 249/2000 [corpo] art. 22 (vigor 1900-01-01). "entra em vigor 90 dias após a sua publicação". -/
def entryIntoForce249 : Date := pub249.addDays 90

theorem entryIntoForce249_date : entryIntoForce249 = ⟨2001, 1, 11⟩ := by decide +kernel

/-- Source: DL 249/2000 [corpo] art. 20 (vigor 1900-01-01). Operators authorised under despacho 67/95 must, within
60 days, conform their vehicles and apply to the DGV for the art. 15 authorisation. Both duties must be met by
`trigger + 60` days (trigger not stated in the article: a parameter). -/
def art20Compliant (trigger : Date) (conformedOn appliedOn : Option Date) : Bool :=
  match conformedOn, appliedOn with
  | some c, some a => decide (c ≤ trigger.addDays 60) && decide (a ≤ trigger.addDays 60)
  | _, _ => false

/-- Art. 20 deadline under the reading that the 60 days run from the entry into force (art. 22). -/
def art20DeadlineFromEIF : Date := entryIntoForce249.addDays 60

theorem art20DeadlineFromEIF_date : art20DeadlineFromEIF = ⟨2001, 3, 12⟩ := by decide +kernel

/-! ## DL 288/2000 (Secretaria-Geral da Presidência da República) -/

/-- Source: DL 288/2000 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Eligible for car-park foreman: light-vehicle
driver with at least 10 years of service in the category, rated "Muito bom", with adequate professional experience
(judgment input). -/
def foremanEligible (isLightDriver : Bool) (yearsInCategory : Nat) (ratedMuitoBom adequateExperience : Bool) : Bool :=
  isLightDriver && decide (10 ≤ yearsInCategory) && ratedMuitoBom && adequateExperience

/-- Source: DL 288/2000 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Indices 190, 200, 210, 220, 230 and 245 for
escalões 1 to 6 of the public-service pay scale (`none` outside 1..6). -/
def foremanIndex : Nat → Option Nat
  | 1 => some 190 | 2 => some 200 | 3 => some 210 | 4 => some 220 | 5 => some 230 | 6 => some 245
  | _ => none

theorem foremanIndex_strict :
    ∀ e : Fin 5, (foremanIndex (e.val + 1)).getD 0 < (foremanIndex (e.val + 2)).getD 0 := by decide

/-- End of a one-year commission / requisition that has been renewed `renewals` times, capped by the end of the
presidential mandate and by an earlier termination, if any. -/
def termEnd (start mandateEnd : Date) (renewals : Nat) (earlyEnd : Option Date) : Date :=
  let natural := minDate (plusYears start (renewals + 1)) mandateEnd
  match earlyEnd with
  | some e => minDate e natural
  | none => natural

theorem minDate_le_right (a b : Date) : (minDate a b).key ≤ b.key := by
  unfold minDate
  split
  · next h => exact h
  · exact Nat.le_refl _

theorem minDate_le_left (a b : Date) : (minDate a b).key ≤ a.key := by
  unfold minDate
  split
  · exact Nat.le_refl _
  · next h => exact Nat.le_of_lt (Nat.lt_of_not_le h)

theorem commission_within_mandate (s m : Date) (k : Nat) (e : Option Date) :
    (termEnd s m k e).key ≤ m.key := by
  unfold termEnd
  cases e with
  | none => exact minDate_le_right _ _
  | some e => exact Nat.le_trans (minDate_le_right _ _) (minDate_le_right _ _)

/-- Source: DL 288/2000 [decreto] art. 16 n.º 1 e 2 (vigor 2025-12-25). The mordomo serves in a one-year commission,
renewable by equal periods until the end of the presidential mandate; it may be ended at any time. -/
def mordomoCommissionEnd (start mandateEnd : Date) (renewals : Nat) (endedAt : Option Date) : Date :=
  termEnd start mandateEnd renewals endedAt

theorem art16_mordomo_ends_by_mandate (s m : Date) (k : Nat) (e : Option Date) :
    (mordomoCommissionEnd s m k e).key ≤ m.key := commission_within_mandate s m k e

/-- Source: DL 288/2000 [decreto] art. 16 n.º 3 (vigor 2025-12-25). The mordomo is paid at level 16 of the TRU
(`tru` supplied by the caller). -/
def mordomoPay (tru : Nat → Cents) : Cents := tru 16

/-- Source: DL 288/2000 [decreto] art. 17 n.º 1 (vigor 1900-01-01). The administrative council may authorise a
requisition or secondment only with the favourable opinion of the official's home body. -/
def requisitionAuthorisable (favourableOpinion : Bool) : Bool := favourableOpinion

/-- Source: DL 288/2000 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Periods up to one year, renewable by equal
periods; the end of the presidential mandate causes lapse. -/
def requisitionEnd (start mandateEnd : Date) (renewals : Nat) : Date :=
  termEnd start mandateEnd renewals none

/-- Source: DL 288/2000 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Project-coordinator supplement: at most 30 index
points (`pointValue` cents each), and the total pay may not exceed the pay of a chefe de divisão. -/
def supplement288Lawful (pointValue base chefeDivisao supplement : Cents) : Bool :=
  decide (0 ≤ supplement) && decide (supplement ≤ 30 * pointValue) && decide (base + supplement ≤ chefeDivisao)

theorem supplement288_zero_at_cap (pv base cd s : Cents) (h : cd ≤ base)
    (hl : supplement288Lawful pv base cd s = true) : s = 0 := by
  simp only [supplement288Lawful, Bool.and_eq_true, decide_eq_true_eq] at hl
  obtain ⟨⟨h0, _⟩, h2⟩ := hl
  unfold Cents at *
  omega

/-- Source: DL 288/2000 [decreto] art. 22 n.º 1 b) e n.º 3 (vigor 1900-01-01). A fixed-term contract may be proposed
only exceptionally, for tasks the permanent staff cannot ensure, for at most two years (24 months), and not with the
same worker for the same nature and object before one year has passed since the end of the last such contract. -/
def fixedTermLawful (exceptional notCoverablePermanent : Bool) (durationMonths : Nat)
    (start : Date) (lastSameContractEnd : Option Date) : Bool :=
  exceptional && notCoverablePermanent && decide (durationMonths ≤ 24) &&
    match lastSameContractEnd with
    | none => true
    | some e => decide (plusYears e 1 ≤ start)

/-! ## DL 161/2001 (ex-prisoner-of-war pension) -/

/-- Survivor classes of art. 3 n.º 1, in order of preference. -/
inductive Cls | a | b | c | d | e | f
  deriving DecidableEq, Repr

def Cls.rank : Cls → Nat
  | .a => 0 | .b => 1 | .c => 2 | .d => 3 | .e => 4 | .f => 5

/-- Source: DL 161/2001 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Descendants qualify under 18; under 21 if enrolled
in and attending secondary education; under 25 if enrolled in and attending higher education; any age if absolutely
and permanently unfit for work. -/
def descendantQualifies (age : Nat) (secondary higher unfit : Bool) : Bool :=
  decide (age < 18) || (decide (age < 21) && secondary) || (decide (age < 25) && higher) || unfit

/-- Facts about a potential survivor at the date of death. -/
structure Survivor where
  dependent : Bool            -- "a seu cargo à data do óbito"
  -- a) spouse
  spouse : Bool
  notSeparated : Bool
  cohabiting : Bool
  remarriedOrUnion : Bool
  -- b) art. 2020.º CC person with a judgment fixing maintenance, still in force
  art2020WithJudgment : Bool
  -- c) ex-spouse or separated spouse with judicial maintenance
  exSpouseWithMaintenance : Bool
  -- d) raised / supported the prisoner; e) ascendant
  raisedPrisoner : Bool
  ascendant : Bool
  -- descendant / sibling
  descendant : Bool
  sibling : Bool
  orphanOfBothParents : Bool
  age : Nat
  secondary : Bool
  higher : Bool
  unfit : Bool
  deriving Repr

/-- Source: DL 161/2001 [corpo] art. 3 n.º 1 a)–f) e n.º 2 (vigor 1900-01-01). The class (if any) under which a
survivor qualifies; every class requires dependence at the date of death. Descendants join a) (and b)). -/
def survivorClass (s : Survivor) : Option Cls :=
  let desc := s.descendant && descendantQualifies s.age s.secondary s.higher s.unfit
  if !s.dependent then none
  else if (s.spouse && s.notSeparated && s.cohabiting && !s.remarriedOrUnion) || desc then some .a
  else if s.art2020WithJudgment then some .b
  else if s.exSpouseWithMaintenance && !s.remarriedOrUnion then some .c
  else if s.raisedPrisoner && (decide (65 < s.age) || s.unfit) then some .d
  else if s.ascendant && (decide (65 < s.age) || s.unfit) then some .e
  else if s.sibling && descendantQualifies s.age s.secondary s.higher s.unfit && s.orphanOfBothParents then some .f
  else none

/-- Source: DL 161/2001 [corpo] art. 3 n.º 1 e n.º 5 (vigor 1900-01-01). "sucessivamente e por ordem de
preferência": only the best-ranked class present takes the pension. -/
def takesPension (all : List Cls) (cl : Cls) : Bool :=
  all.contains cl && all.all (fun x => cl.rank ≤ x.rank)

/-- A fraction `(num, den)`. -/
abbrev Frac := Nat × Nat

/-- Source: DL 161/2001 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Share of the spouse (or art. 2020.º person) when
there are `n ≥ 1` beneficiaries: equal parts, but never less than one half. -/
def spouseShare (n : Nat) : Frac := if n ≤ 2 then (1, n) else (1, 2)

/-- Source: DL 161/2001 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Share of each other beneficiary. -/
def otherShare (hasSpouse : Bool) (n : Nat) : Frac :=
  if hasSpouse && decide (2 < n) then (1, 2 * (n - 1)) else (1, n)

theorem spouse_share_ge_half (n : Nat) :
    let s := spouseShare n; s.2 ≤ 2 * s.1 := by
  simp only [spouseShare]
  split <;> simp <;> omega

/-- Shares add up to the whole pension (spouse + `n - 1` others): `1/2 + (n-1)/(2(n-1)) = 1`. -/
theorem shares_sum_with_spouse (n : Nat) (h : 2 < n) :
    (n - 1) * (otherShare true n).1 * 2 = (otherShare true n).2 := by
  simp only [otherShare]
  simp [show decide (2 < n) = true from decide_eq_true h]
  omega

/-- The floor changes the equal split iff there are at least three beneficiaries. -/
theorem spouse_floor_binds_iff (n : Nat) : spouseShare n ≠ (1, n) ↔ 3 ≤ n := by
  simp only [spouseShare]
  constructor
  · intro hne
    by_cases h2 : n ≤ 2
    · simp [h2] at hne
    · omega
  · intro h3
    have : ¬ n ≤ 2 := by omega
    simp [this]
    omega

/-- Source: DL 161/2001 [corpo] art. 3 n.º 4 (vigor 1900-01-01). When a beneficiary loses the right, his share accrues
to the `m ≥ 1` remaining ones in equal parts: new share = old + lost / m (fractions over a common denominator). -/
def accrue (old lost : Frac) (m : Nat) : Frac :=
  (old.1 * lost.2 * m + lost.1 * old.2, old.2 * lost.2 * m)

/-- Spouse + 3 children (n = 4): spouse 1/2, each child 1/6. One child loses: literal accrual gives the spouse 5/9 and
each child 2/9; recomputing n.º 3 for n = 3 would give 1/2 and 1/4. -/
theorem accrual_vs_recompute :
    accrue (spouseShare 4) (otherShare true 4) 3 = (20, 36) ∧
    accrue (otherShare true 4) (otherShare true 4) 3 = (24, 108) ∧
    20 * 2 ≠ 36 * 1 ∧ spouseShare 3 = (1, 2) ∧ 24 * 4 ≠ 108 * 1 ∧ otherShare true 3 = (1, 4) := by decide

/-- Facts relevant to art. 7 for one person. -/
structure ExclFacts where
  crimeDolosoPrisonMonths : Option Nat   -- conviction for an intentional crime: prison frame (months)
  severeDisciplinary : Bool              -- n.º 2 a) or b)
  lei8_75 : Bool                         -- covered by Lei 8/75 as amended
  deriving Repr

/-- Source: DL 161/2001 [corpo] art. 7 n.º 1 e 2 (vigor 1900-01-01). Exclusion: conviction for an intentional crime
punishable with prison ≥ 1 year; severe disciplinary sanctions (n.º 2 list); Lei 8/75. -/
def excluded (f : ExclFacts) : Bool :=
  (match f.crimeDolosoPrisonMonths with | some m => decide (12 ≤ m) | none => false) ||
    f.severeDisciplinary || f.lei8_75

/-- Severe disciplinary sanctions of art. 7 n.º 2. -/
inductive Sanction
  | aposentacaoCompulsiva | demissao | prisaoAgravada | reservaCompulsiva | reformaCompulsiva | separacaoServico
  | other
  deriving DecidableEq, Repr

/-- Source: DL 161/2001 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The closed list of severe sanctions. -/
def Sanction.severe : Sanction → Bool
  | .other => false
  | _ => true

/-- Source: DL 161/2001 [corpo] art. 7 n.º 1, 3 e 4 (vigor 1900-01-01). A survivor may receive the pension only if
the ex-prisoner is not excluded, the survivor is not personally covered by n.º 1, and is neither unworthy nor
disinherited in relation to the ex-prisoner. -/
def survivorMayReceive (prisoner survivor : ExclFacts) (unworthyOrDisinherited : Bool) : Bool :=
  !excluded prisoner && !excluded survivor && !unworthyOrDisinherited

theorem prisoner_exclusion_blocks_all (p s : ExclFacts) (u : Bool) (h : excluded p = true) :
    survivorMayReceive p s u = false := by
  simp [survivorMayReceive, h]

/-- Source: DL 161/2001 [corpo] art. 12 (vigor 1900-01-01). A single request is required when a) the spouse or
art. 2020.º person asks for himself and for dependent descendants under 18, or b) a tutor asks for several wards. -/
def singleRequestRequired (spouseOr2020ForSelfAndMinors : Bool) (tutorWards : Nat) : Bool :=
  spouseOr2020ForSelfAndMinors || decide (2 ≤ tutorWards)

/-! ## DL 229/2003 (cocoa and chocolate products) -/

/-- Source: DL 229/2003 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Products of annex I part A to which vegetable fats
other than cocoa butter may be added: n.os 3, 4, 5, 6, 8, 9. -/
def vegFatAllowedProduct (n : Nat) : Bool := [3, 4, 5, 6, 8, 9].contains n

/-- Source: DL 229/2003 [decreto] art. 3 n.º 1 e 2 (vigor 1900-01-01). Vegetable fats (grams) are lawful iff the
product admits them, they do not exceed 5 % of the finished product net of other edible matter, and the minimum
cocoa butter / total dry cocoa contents are not reduced. -/
def vegFatLawful (product : Nat) (finished otherEdible vegFat : Nat) (cocoaMinimaKept : Bool) : Bool :=
  vegFat == 0 ||
    (vegFatAllowedProduct product && decide (100 * vegFat ≤ 5 * (finished - otherEdible)) && cocoaMinimaKept)

/-- More other edible matter never raises the admissible vegetable fat. -/
theorem vegFat_antitone_other (p fin o o' v : Nat) (k : Bool) (h : o ≤ o')
    (hl : vegFatLawful p fin o' v k = true) : vegFatLawful p fin o v k = true := by
  simp only [vegFatLawful, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at *
  rcases hl with hl | ⟨⟨a, b⟩, c⟩
  · exact Or.inl hl
  · exact Or.inr ⟨⟨a, by omega⟩, c⟩

/-- Source: DL 229/2003 [decreto] art. 3 n.º 3 (vigor 1900-01-01). When vegetable fats are added, the label must carry
«contém outras gorduras vegetais além da manteiga de cacau» in the field of view of the ingredients list but
distinct from it, in bold at least as large as the ingredients list, near the sales name. -/
def vegFatLabelOk (vegFat : Nat) (statementPresent sameFieldDistinct boldAtLeastSize nearName : Bool) : Bool :=
  vegFat == 0 || (statementPresent && sameFieldDistinct && boldAtLeastSize && nearName)

/-- Source: DL 229/2003 [decreto] art. 4 b) (vigor 1900-01-01). Products whose name may be replaced by «chocolates
sortidos» when sold in assortments: annex I part A n.os 3, 4, 5, 6, 7, 10. -/
def assortmentNameAllowed (n : Nat) : Bool := [3, 4, 5, 6, 7, 10].contains n

/-- Source: DL 229/2003 [decreto] art. 4 c) (vigor 1900-01-01). The «cacau: ...% mínimo» statement is required for
annex I part A n.os 3, 4, 5, 8, 9 (n.º 2 c) and d) are modelled by the caller as `extra2cd`). -/
def cocoaStatementRequired (n : Nat) (extra2cd : Bool) : Bool := extra2cd || [3, 4, 5, 8, 9].contains n

/-- The three products whose names may carry quality qualifiers. -/
inductive Choc | chocolate | milk | couverture
  deriving DecidableEq, Repr

/-- Composition in tenths of a percent of the product. -/
structure Comp where
  dryCocoa : Nat
  cocoaButter : Nat
  milkSolids : Nat
  milkFat : Nat
  fatFreeCocoa : Nat
  deriving Repr

/-- Source: DL 229/2003 [decreto] art. 4 e) (vigor 1900-01-01). Quality qualifiers are allowed iff: chocolate ≥ 43 %
dry cocoa with ≥ 26 % cocoa butter; milk chocolate ≥ 30 % dry cocoa and ≥ 18 % milk solids with ≥ 4,5 % milk fat;
couverture ≥ 16 % fat-free dry cocoa. -/
def qualityQualifierAllowed : Choc → Comp → Bool
  | .chocolate, c => decide (430 ≤ c.dryCocoa) && decide (260 ≤ c.cocoaButter)
  | .milk, c => decide (300 ≤ c.dryCocoa) && decide (180 ≤ c.milkSolids) && decide (45 ≤ c.milkFat)
  | .couverture, c => decide (160 ≤ c.fatFreeCocoa)

/-- Accessory sanctions of DL 229/2003 art. 7 n.º 1. -/
inductive Acc229 | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: DL 229/2003 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Sanctions b) to g) last at most two years, counted from
the final decision; a) (forfeiture) has no duration. Maximum duration in years. -/
def acc229MaxYears : Acc229 → Option Nat
  | .a => none
  | _ => some 2

/-- Source: DL 229/2003 [decreto] art. 7 n.º 2 (vigor 1900-01-01). A durational sanction is lawful iff it ends no
later than two years after the decision became final. -/
def acc229Lawful (s : Acc229) (finalDecision sanctionEnd : Date) : Bool :=
  match acc229MaxYears s with
  | none => true
  | some k => decide (sanctionEnd ≤ plusYears finalDecision k)

/-! ## DL 29/2003 (silo concessions) -/

/-- Silos covered by DL 29/2003 art. 3. -/
inductive Silo | trafaria | beato | valeFigueira | leixoes
  deriving DecidableEq, Repr

/-- Concedent entities. -/
inductive Concedent | estado | apl | apdl
  deriving DecidableEq, Repr

/-- Source: DL 29/2003 [corpo] art. 3 n.º 1 (vigor 1900-01-01). The concessions are awarded through two distinct
international public tenders. -/
def numberOfTenders : Nat := 2

/-- Source: DL 29/2003 [corpo] art. 3 n.º 2 a 4 (vigor 1900-01-01). The State is concedent; its position passes to
APL (Trafaria, Beato, Vale de Figueira) or APDL (Leixões) 30 days after signature of the concession contract. -/
def concedentOn (s : Silo) (signature t : Date) : Concedent :=
  if t < signature.addDays 30 then .estado
  else match s with
    | .leixoes => .apdl
    | _ => .apl

/-! ## DL 6/2007 (feed additives) -/

/-- Source: DL 6/2007 [decreto] art. 4 a) (vigor 1900-01-01). A substance, micro-organism or preparation is an
additive iff it is not feed material nor premix, is intentionally added to feed or water, and performs at least one of
the functions i) to vii) (`functions` lists which of the seven it performs). -/
def isAdditive (notFeedMaterialNorPremix intentionallyAdded : Bool) (functions : List (Fin 7)) : Bool :=
  notFeedMaterialNorPremix && intentionallyAdded && !functions.isEmpty

/-! ## DL 309/2007 (social-security data interconnection) -/

/-- Source: DL 309/2007 [corpo] art. 8 (vigor 1900-01-01). Update period (months): the agreed one, except for social
benefits and income, where it is one month. -/
def updatePeriodMonths (benefitsOrIncome : Bool) (agreed : Nat) : Nat :=
  if benefitsOrIncome then 1 else agreed

/-- Source: DL 309/2007 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The entities must satisfy the data subject's
request, or tell him what they see fit, within 30 days. -/
def accessAnswerTimely (request answer : Date) : Bool :=
  decide (request ≤ answer) && decide (answer ≤ request.addDays 30)

/-- Source: DL 309/2007 [corpo] art. 10 (vigor 1900-01-01). Mandatory destruction date of interconnected data:
none while judicial proceedings are pending or while the benefit is still paid at the 5-year mark (`ceased = none`
means still paid); otherwise 5 years after collection, or 5 years after the payment ceased if it was still being paid
when the 5 years from collection expired. -/
def destructionDate (collected : Date) (judicialPending : Bool) (paidBenefit : Bool) (ceased : Option Date) :
    Option Date :=
  if judicialPending then none
  else if !paidBenefit then some (plusYears collected 5)
  else match ceased with
    | none => none
    | some c => if plusYears collected 5 < c then some (plusYears c 5) else some (plusYears collected 5)

/-- Cliff: a benefit ceasing the day before the 5-year mark gives destruction at the mark (2025-06-01); ceasing the
day after it postpones destruction to 2030-06-02. -/
theorem destruction_cliff :
    destructionDate ⟨2020, 6, 1⟩ false true (some ⟨2025, 5, 31⟩) = some ⟨2025, 6, 1⟩ ∧
    destructionDate ⟨2020, 6, 1⟩ false true (some ⟨2025, 6, 2⟩) = some ⟨2030, 6, 2⟩ := by decide

/-! ## DL 75/2007 (ANPC technical teams) -/

/-- Source: DL 75/2007 [decreto] art. 22 n.º 3 (vigor 1900-01-01). The team coordinator receives 10 % of index 100 of
the managers' pay scale (`idx100` cents), but the total pay may not exceed that of a second-degree intermediate
manager (`cap`): the supplement is reduced accordingly (never negative). -/
def supplement75 (idx100 base cap : Cents) : Cents :=
  max 0 (min (idx100 / 10) (cap - base))

theorem supplement75_total_le_cap (i b c : Cents) (h : b ≤ c) : b + supplement75 i b c ≤ c := by
  unfold supplement75
  unfold Cents at *
  omega

/-! ## DL 199/2008 (pre-packaged products) -/

/-- Source: DL 199/2008 [decreto] art. 1 n.º 2 e 3 (vigor 1900-01-01). Scope: pre-packages of nominal quantity from
5 g / 5 ml to 10 kg / 10 l (quantity in g or ml), except annex I n.º 2 products sold in duty-free shops for
consumption outside the EU. -/
def inScope199 (q : Nat) (dutyFreeAnnexProduct : Bool) : Bool :=
  decide (5 ≤ q) && decide (q ≤ 10000) && !dutyFreeAnnexProduct

/-- Source: DL 199/2008 [decreto] art. 5 n.º 1 a) (vigor 2009-04-11). Minimum height (mm) of the digits of the
nominal quantity: 6 above 1 kg / 1 l; 4 from 1 kg incl. down to 200 g excl.; 3 from 200 g incl. down to 50 g excl.;
2 at 50 g or less. -/
def digitHeight (q : Nat) : Nat :=
  if 1000 < q then 6 else if 200 < q then 4 else if 50 < q then 3 else 2

theorem digitHeight_mono (q q' : Nat) (h : q ≤ q') : digitHeight q ≤ digitHeight q' := by
  unfold digitHeight
  repeat' split
  all_goals omega

theorem digitHeight_scope (q : Nat) : digitHeight q ∈ [2, 3, 4, 6] := by
  unfold digitHeight
  repeat' split
  all_goals simp

/-- Source: DL 199/2008 [decreto] art. 5 n.º 1 b) e n.º 4 (vigor 2009-04-11). The label must identify the packer,
the person who ordered the packing or the importer, established in the EU; the 'e' mark is optional. -/
def labelOk199 (q : Nat) (heightMm : Nat) (euIdentification : Bool) : Bool :=
  decide (digitHeight q ≤ heightMm) && euIdentification

/-- Source: DL 199/2008 [decreto] art. 5 n.º 3 (vigor 2009-04-11). Retention of the measurement records (years) by
shelf life in months: ≤ 3 → 1; 3 < s ≤ 18 → 3; > 18 → 5. -/
def retentionYears (shelfMonths : Nat) : Nat :=
  if shelfMonths ≤ 3 then 1 else if shelfMonths ≤ 18 then 3 else 5

/-- Inclusive reading of b) "entre 3 e 18 meses". -/
def retentionBInclusive (s : Nat) : Bool := decide (3 ≤ s) && decide (s ≤ 18)

theorem retention_readings_differ_at_3 :
    (∀ s, s ≤ 3 → retentionBInclusive s = true → s = 3) ∧ retentionYears 3 = 1 ∧ retentionBInclusive 3 = true := by
  refine ⟨?_, rfl, rfl⟩
  intro s h1 h2
  simp [retentionBInclusive] at h2
  omega

/-- Company size classes of the RJCE. -/
inductive Size | singular | micro | pequena | media | grande
  deriving DecidableEq, Repr

def Size.rank : Size → Nat
  | .singular => 0 | .micro => 1 | .pequena => 2 | .media => 3 | .grande => 4

/-- Source: DL 9/2021 [decreto] art. 167 (vigor 2021-01-29), as printed in the DB (RJCE "Montante das coimas" a)).
Leve frame in cents: singular 150–500 €, micro 250–1 500 €, pequena 600–4 000 €, média 1 250–8 000 €,
grande 1 500–12 000 €. -/
def rjceLeve : Size → Nat × Nat
  | .singular => (15000, 50000)
  | .micro => (25000, 150000)
  | .pequena => (60000, 400000)
  | .media => (125000, 800000)
  | .grande => (150000, 1200000)

/-- Source: DL 199/2008 [decreto] art. 10 n.º 1 e 3 (vigor 2021-07-28). Infringing arts. 4.º to 7.º is a leve
economic contraordenação under the RJCE; the coima is lawful iff within the leve frame for the offender's size; the
inspector-general of the ASAE applies it. -/
def coima199Lawful (infringedArt : Nat) (s : Size) (amount : Nat) : Bool :=
  decide (4 ≤ infringedArt) && decide (infringedArt ≤ 7) &&
    decide ((rjceLeve s).1 ≤ amount) && decide (amount ≤ (rjceLeve s).2)

theorem rjceLeve_nonempty : ∀ s : Size, (rjceLeve s).1 < (rjceLeve s).2 := by
  intro s; cases s <;> decide

theorem rjceLeve_mono : ∀ s t : Size, s.rank ≤ t.rank →
    (rjceLeve s).1 ≤ (rjceLeve t).1 ∧ (rjceLeve s).2 ≤ (rjceLeve t).2 := by
  intro s t; cases s <;> cases t <;> decide

end Law.Acts.Varios.P1958
