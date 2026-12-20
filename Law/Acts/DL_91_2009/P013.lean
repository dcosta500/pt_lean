import Law.Common

/-!
# DL n.º 91/2009 (proteção na parentalidade, regime geral de segurança social) — batch 013

## Formalized
Articles formalized (context `corpo`): 7, 10, 12, 13, 14, 15, 16, 17, 19, 20, 21, 21-A, 24, 25, 28, 29, 31, 33,
35, 36, 37, 37-A, 63, 64. Triaged: none.

## Modelling choices and readings
* Periods in days (`Nat`); art. 16 and art. 20 periods in months. Money in cents, rates in milli-percent
  (`Law.Rate`, 100 % = 100000). IAS is a parameter.
* Days after birth are numbered from 1 (day 1 = first day after the birth). A block of leave is `(start, len)` and
  occupies days `start … start + len - 1`.
* Art. 12: n.º 6 (birth up to 33 weeks) adds the whole internment plus 30 days; n.º 5 adds the internment capped at
  30 days. N.º 6 adds to «n.os 1, 2 e 3» (not to n.º 5), so for a premature birth n.º 6 is applied *instead of*
  n.º 5 (reading). Art. 24 n.º 3 removes, outside a live birth, the 150-day option, the sharing bonus (n.º 2) and the
  twins bonus (n.º 3).
* Art. 12 n.os 8–9: without a sharing declaration the right goes to the mother; a non-shared leave goes to the parent
  who asks for it when the other works and has not asked. The mother keeps the art. 13 period in every case.
* Art. 14: the period is the remainder of the initial leave; when the mother is the one who died or is incapacitated,
  the father gets at least 30 days (n.º 3), also for a non-working mother when the fact occurs within 120 days of the
  birth (n.º 4). The sharing bonus counts only if its conditions held at the date of the fact (n.º 2).
* Art. 15 n.º 1 a): «nos 42 dias seguintes a este» is read with «este» = the birth (as in CT art. 43 n.º 1);
  n.º 4 (internment) pushes the 42-day window back by the internment days when the father asks for it.
* Art. 19: «maior de 12 anos» (al. b) is read as «12 or more», following CT (Lei 7/2009 [anexo]) art. 49 n.º 2
  «filho com 12 ou mais anos de idade». The hospitalisation clause of al. a) is read as: the cap is the larger of the
  annual days and the hospitalisation days. N.º 3 is read (works ∧ does not claim) ∨ unable, as art. 20 n.º 3 b) and
  CT art. 49 n.º 5 b). «Filho maior» = 18 or more.
* Art. 21 n.os 3 and 4 are encoded literally (a comma list closed by «e»: all conditions together) and, alongside, with
  the disjunctive structure of CT art. 50 n.os 4 c) and 6 b).
* Art. 25: months are given most recent first; n.º 4 restarts the count after any run of 6 consecutive months without
  registration; n.º 2 is read as a lighter, alternative guarantee period for the two subsidies it names.
* Art. 28: months are given most recent first (index 0 = the month before the event), so the reference period of
  n.º 1 is indices 2–7 (the six months before the second month before the event). Amounts exclude holiday and
  Christmas pay (n.º 4) by construction. The statute does not round; daily amounts are rounded down to the cent.
* Art. 33 n.º 3 (modality c), 20 %) is applied before n.º 2 (40 %) as the special rule; `rate33_n2First_c_never20`
  shows the other order would make n.º 3 unreachable, because CT art. 51 n.º 1 c) already requires each parent to
  take the whole leave.
* Art. 63: the 5 working days start on the day after the fact; holidays are a parameter.

## Findings
* Art. 21 n.os 3 and 4 (depends on the reading): if their comma lists are conjunctive, the
  grandparent subsidy is denied in cases where CT art. 50 n.os 4 c) and 6 b) grant the absence:
  `grandchild_literal_stricter_than_CT`, `grandbirth_literal_stricter_than_CT`. Even then the two
  rules do not contradict each other: enjoying the absence is a necessary condition of the subsidy
  (art. 24 n.º 1 a)), not said to be a sufficient one. If the lists are read with the structure of
  the CT (works, or is unable to assist), there is no divergence.

## Observations (not findings)
* Art. 14 n.º 3: the 30-day minimum can exceed what remained of the initial leave (`father_min_exceeds_remaining`);
  n.º 4 has a cliff at day 120 (`art14_4_cliff`).
* Art. 15 n.º 1 a): the 28 mandatory days are at most four blocks (`mandatory_blocks_le_four`).
* Art. 17 n.º 3 «acrescem 30 dias ou 2 dias, respetivamente»: «respetivamente» literally pairs with n.os 1 and 2, while
  the 30/2 split mirrors arts. 12 n.º 3 and 15 n.º 2 (parental vs father's exclusive): `adoption_readings_differ`.
* Art. 19 literal «menor de 12» / «maior de 12» leaves age 12 uncovered (`art19_literal_gap_at_12`); CT art. 49 n.º 2
  closes it.
* Art. 19 n.º 4 + art. 21 n.º 1 b): parents' and grandparents' days share one cap (`pooled_cap`).
* Art. 25 n.º 1 says «com exceção do disposto no n.º 4», but n.º 4 is a counting rule and the real exception is n.º 2;
  n.º 1 implies n.º 2 (`garantia_general_implies_special`); the 6-month gap cliff: `garantia_gap_cliff`.
* Art. 28 n.º 2 agrees with n.º 1 for a steady monthly pay (`steady_pay_formulas_agree`).
* Art. 37-A caps the compensatory benefit at 2 IAS only for the leave «para assistência a filho com deficiência ou
  doença crónica» (text in force since 2012); the same CT art. 53 leave now also covers «doença oncológica».
  Literally the oncology case is uncapped (`compensatory_readings_differ`).
* Art. 20 has no counterpart of CT art. 53 n.º 4 (no limit for terminal illness): the subsidy stops at 6 years.

## Left out
Art. 7 n.º 1 and n.º 2 as a list (encoded as the `Subsidy` type); art. 12 n.os 4 and 7 (declaration and part-time
right: Boolean inputs); art. 17 n.º 4 (foster families: same rules); art. 36 n.os 4–5 (hospital transport, portaria);
art. 64 n.º 2 (subsidiary DL 64/89).
-/

namespace Law.Acts.DL_91_2009.P013

open Law

/-! ## Art. 7: the subsidies and who may receive them -/

/-- Source: DL 91/2009 [corpo] art. 7 n.º 1 (vigor 2023-11-21). The subsidies of the chapter (al. a) to k)). -/
inductive Subsidy
  | riscoClinico | deslocacao | interrupcao | parental | parentalAlargado | adocao | riscosEspecificos
  | assistenciaFilho | assistenciaFilhoDeficiencia | assistenciaNeto | internamentoRecemNascido
  deriving DecidableEq, Repr

/-- Source: DL 91/2009 [corpo] art. 7 n.º 3 (vigor 2023-11-21). Subsidies of al. d) to i). -/
def Subsidy.inDtoI : Subsidy → Bool
  | .parental | .parentalAlargado | .adocao | .riscosEspecificos
  | .assistenciaFilho | .assistenciaFilhoDeficiencia => true
  | _ => false

/-- Source: DL 91/2009 [corpo] art. 7 n.º 3 (vigor 2023-11-21). After the birth, al. d) to i) are recognised only to
beneficiaries not totally impeded or inhibited from parental authority, except the mother's 42-day initial parental
subsidy and the specific-risks subsidy during breastfeeding. -/
def art7_eligible (s : Subsidy) (afterBirth totallyInhibited mother42 breastfeedingRisk : Bool) : Bool :=
  if s.inDtoI && afterBirth && totallyInhibited then
    (s == .parental && mother42) || (s == .riscosEspecificos && breastfeedingRisk)
  else true

/-- Source: DL 91/2009 [corpo] art. 7 n.º 4 (vigor 2023-11-21). The compensatory benefits of n.º 2 (holiday,
Christmas pay) are not part of the protection of independent workers. -/
def art7_compensatoryCovered (independent : Bool) : Bool := !independent

/-! ## Art. 10: interruption of pregnancy -/

/-- Source: DL 91/2009 [corpo] art. 10 (vigor 1900-01-01). The subsidy is due for a medically certified interruption
that prevents work, for a certified period between 14 and 30 days. -/
def art10_valid (certified preventsWork : Bool) (days : Nat) : Bool :=
  certified && preventsWork && 14 ≤ days && days ≤ 30

/-! ## Arts. 12–14: initial parental subsidy -/

/-- A block of leave: first day (days after birth, from 1) and length. -/
structure Block where
  start : Nat
  len : Nat
  deriving Repr, DecidableEq

/-- Source: DL 91/2009 [corpo] art. 12 n.º 2 (vigor 2023-07-06). One parent's exclusive enjoyment counts for the
bonus if, after the mother's 42 days, it has a block of 30 consecutive days or two blocks of 15 consecutive days. -/
def art12_exclusiveOK (bs : List Block) : Bool :=
  let after := bs.filter (fun b => 43 ≤ b.start)
  after.any (fun b => 30 ≤ b.len) || 2 ≤ (after.filter (fun b => 15 ≤ b.len)).length

/-- Source: DL 91/2009 [corpo] art. 12 n.º 2 (vigor 2023-07-06). The sharing condition: each parent qualifies. -/
def art12_shared (mother father : List Block) : Bool :=
  art12_exclusiveOK mother && art12_exclusiveOK father

/-- Inputs to the length of the initial parental subsidy. -/
structure InitialCase where
  opt150 : Bool        -- n.º 1 option for 150 days
  shared : Bool        -- n.º 2 condition (`art12_shared`)
  children : Nat       -- n.º 3 number of children born (≥ 1)
  internAfter : Nat    -- n.º 5 internment days after the recommended post-partum stay
  preterm33 : Bool     -- n.º 6 birth up to 33 weeks inclusive
  internTotal : Nat    -- n.º 6 whole internment of the child
  liveBirth : Bool     -- art. 24 n.º 3

/-- Source: DL 91/2009 [corpo] art. 12 n.os 1, 2, 3, 5, 6 (vigor 2023-07-06). Total days: 120 or 150, + 30 when
shared, + 30 per twin beyond the first, + internment (capped at 30, or for a birth up to 33 weeks the whole internment
plus 30 days). Also Source: DL 91/2009 [corpo] art. 24 n.º 3 (vigor 1900-01-01): the 150-day option and n.os 2 and 3
apply only to a live birth. -/
def art12_total (c : InitialCase) : Nat :=
  (if c.opt150 && c.liveBirth then 150 else 120)
  + (if c.shared && c.liveBirth then 30 else 0)
  + (if c.liveBirth then 30 * (c.children - 1) else 0)
  + (if c.preterm33 then c.internTotal + 30 else min c.internAfter 30)

/-- Source: DL 91/2009 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Without a live birth the option, the sharing and
the number of children do not change the period. -/
theorem stillbirth_ignores_options (c : InitialCase) (h : c.liveBirth = false) :
    art12_total c = 120 + (if c.preterm33 then c.internTotal + 30 else min c.internAfter 30) := by
  simp [art12_total, h]

/-- Source: DL 91/2009 [corpo] art. 12 n.os 8 e 9 (vigor 2023-07-06). Who receives the (non-exclusive part of the)
initial subsidy: without a sharing declaration, the mother; when shared, either; when not shared, the parent who asks
for it, if the other works and has not asked. -/
def art12_recipientOK (isMother declared shared otherWorks otherRequested : Bool) : Bool :=
  if !declared then isMother
  else if shared then true
  else otherWorks && !otherRequested

/-- Source: DL 91/2009 [corpo] art. 13 (vigor 2023-07-06). The mother's exclusive subsidy: up to 30 optional days
before the birth and 42 mandatory consecutive days after it, inside the initial period. -/
def art13_valid (preDays postDays total : Nat) : Bool :=
  preDays ≤ 30 && postDays == 42 && preDays + postDays ≤ total

/-- Source: DL 91/2009 [corpo] art. 13 (vigor 2023-07-06). Even the shortest initial period holds the mother's full
exclusive part. -/
theorem art13_fits (c : InitialCase) : art13_valid 30 42 (art12_total c) = true := by
  simp [art13_valid, art12_total]; split <;> omega

/-- Source: DL 91/2009 [corpo] art. 14 n.os 1 a 4 (vigor 1900-01-01). Days due to a parent when the other dies or is
incapacitated: the remainder of the initial leave (total computed with the sharing bonus only if it held at the date
of the fact); at least 30 days for the father when it is the mother; for a non-working mother only if the fact is
within 120 days after the birth. Only for a live birth (art. 24 n.º 3). `none` = no right. -/
def art14_days (liveBirth motherIsTheOne motherWorks : Bool) (total used factDay : Nat) : Option Nat :=
  if !liveBirth then none
  else if motherIsTheOne && !motherWorks && 120 < factDay then none
  else
    let rem := total - used
    some (if motherIsTheOne then max rem 30 else rem)

/-- Source: DL 91/2009 [corpo] art. 14 n.º 3 (vigor 1900-01-01). The 30-day minimum can exceed the remainder of the
initial leave (mother dies after 140 of 150 days). -/
theorem father_min_exceeds_remaining :
    art14_days true true true 150 140 140 = some 30 ∧ 150 - 140 < 30 := by decide

/-- Source: DL 91/2009 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Cliff: a non-working mother's death on day 120 gives
the father at least 30 days, on day 121 nothing. -/
theorem art14_4_cliff :
    art14_days true true false 150 120 120 = some 30 ∧ art14_days true true false 150 121 121 = none := by decide

/-! ## Art. 15: father's exclusive subsidy -/

/-- Blocks are in order and do not overlap. -/
def ordered : List Block → Bool
  | b :: c :: r => decide (b.start + b.len ≤ c.start) && ordered (c :: r)
  | _ => true

/-- Total length of blocks. -/
def totalLen (bs : List Block) : Nat := (bs.map Block.len).sum

/-- Source: DL 91/2009 [corpo] art. 15 n.º 1 a) e n.º 4 (vigor 2023-07-06). The 28 mandatory days: blocks of at least
7 days, the first 7 consecutive immediately after the birth, all within the 42 days after the birth (window pushed back
by the internment days when the father asks for the suspension). -/
def art15_mandatoryOK (bs : List Block) (suspend : Bool) (internDays : Nat) : Bool :=
  let window := 42 + (if suspend then internDays else 0)
  match bs with
  | [] => false
  | b :: _ =>
    b.start == 1 && bs.all (fun x => 7 ≤ x.len && x.start + x.len ≤ window + 1)
      && ordered bs && totalLen bs == 28

/-- Source: DL 91/2009 [corpo] art. 15 n.º 1 b), n.º 2 (vigor 2023-07-06). Days of the father's exclusive subsidy:
28 mandatory, 7 optional if taken simultaneously with the mother's initial leave, and 2 per twin beyond the first;
the optional days and the twins bonus only for a live birth (art. 24 n.º 3). Returns (mandatory, optional, extra). -/
def art15_days (liveBirth simultaneous : Bool) (children : Nat) : Nat × Nat × Nat :=
  (28, (if liveBirth && simultaneous then 7 else 0), (if liveBirth then 2 * (children - 1) else 0))

theorem seven_mul_length_le (bs : List Block) (h : bs.all (fun x => 7 ≤ x.len) = true) :
    7 * bs.length ≤ totalLen bs := by
  induction bs with
  | nil => simp [totalLen]
  | cons b r ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih h.2
    simp [totalLen, List.map_cons, List.sum_cons] at this ⊢
    omega

/-- Source: DL 91/2009 [corpo] art. 15 n.º 1 a) (vigor 2023-07-06). The mandatory days come in at most four blocks. -/
theorem mandatory_blocks_le_four (bs : List Block) (s : Bool) (k : Nat)
    (h : art15_mandatoryOK bs s k = true) : bs.length ≤ 4 := by
  cases bs with
  | nil => simp [art15_mandatoryOK] at h
  | cons b r =>
    simp only [art15_mandatoryOK, Bool.and_eq_true, beq_iff_eq] at h
    have h7 : (b :: r).all (fun x => 7 ≤ x.len) = true := by
      have := h.1.1.2
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq] at this ⊢
      intro x hx; exact (this x hx).1
    have := seven_mul_length_le _ h7
    omega

example : art15_mandatoryOK [⟨1, 7⟩, ⟨15, 7⟩, ⟨25, 7⟩, ⟨36, 7⟩] false 0 = true := by decide

/-! ## Arts. 16–17: extended parental subsidy, adoption -/

/-- The modalities of CT (Lei 7/2009 [anexo]) art. 51 n.º 1 a) to e). -/
inductive CTModality | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: DL 91/2009 [corpo] art. 16 (vigor 2023-07-06). Months of extended parental subsidy for one parent: up to
three months, only for complementary leave in modalities a), c) and d); only for a live birth (art. 24 n.º 3). -/
def art16_maxMonths (liveBirth : Bool) (m : CTModality) : Nat :=
  if liveBirth && (m == .a || m == .c || m == .d) then 3 else 0

/-- Source: DL 91/2009 [corpo] art. 17 n.º 1 (vigor 2023-07-06). Adoption subsidy: adoption of a child under 15 that
prevents work, unless the child is the spouse's or the partner's. -/
def art17_eligible (age : Nat) (preventsWork childOfSpouseOrPartner : Bool) : Bool :=
  decide (age < 15) && preventsWork && !childOfSpouseOrPartner

/-- Source: DL 91/2009 [corpo] art. 17 n.º 2 (vigor 2023-07-06). The spouse of an adopter who died or is
incapacitated before using up the subsidy: the remainder or at least 14 days, if the spouse is a beneficiary and lives
with the adoptee. -/
def art17_spouseDays (beneficiary livesWithAdoptee : Bool) (remaining : Nat) : Option Nat :=
  if beneficiary && livesWithAdoptee then some (max remaining 14) else none

/-- Source: DL 91/2009 [corpo] art. 17 n.º 3 (vigor 2023-07-06). Extra days per adoption beyond the first, mirror
reading: 30 for the parental-initial analogue and 2 for the father's-exclusive analogue (arts. 12 n.º 3, 15 n.º 2).
`fatherExclusive` selects the analogue; `spouseCase` (n.º 2) does not matter. -/
def art17_extraMirror (adoptions : Nat) (fatherExclusive _spouseCase : Bool) : Nat :=
  (adoptions - 1) * (if fatherExclusive then 2 else 30)

/-- Source: DL 91/2009 [corpo] art. 17 n.º 3 (vigor 2023-07-06). Literal reading of «respetivamente» with the
«números anteriores»: 30 for the periods of n.º 1, 2 for the spouse's period of n.º 2. -/
def art17_extraLiteral (adoptions : Nat) (_fatherExclusive spouseCase : Bool) : Nat :=
  (adoptions - 1) * (if spouseCase then 2 else 30)

theorem adoption_readings_differ :
    art17_extraMirror 2 false true = 30 ∧ art17_extraLiteral 2 false true = 2 ∧
    art17_extraMirror 2 true false = 2 ∧ art17_extraLiteral 2 true false = 30 := by decide

/-! ## Arts. 19–21: assistance to children and grandchildren -/

/-- Source: DL 91/2009 [corpo] art. 19 n.os 1 e 2 (vigor 1900-01-01). Yearly cap of days (age read as in CT art. 49
n.º 2, «12 ou mais»): 30 under 12 or with disability or chronic illness (or the whole hospitalisation), else 15;
plus one day per child beyond the first. -/
def art19_cap (age : Nat) (disabledOrChronic : Bool) (children hospitalDays : Nat) : Nat :=
  if age < 12 || disabledOrChronic then max (30 + (children - 1)) hospitalDays
  else 15 + (children - 1)

/-- Literal categories of art. 19 n.º 1: «menor de 12» → a), «maior de 12» → b). -/
def art19_literalCategory (age : Nat) (disabledOrChronic : Bool) : Option Bool :=
  if age < 12 || disabledOrChronic then some true else if 12 < age then some false else none

/-- Source: DL 91/2009 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Literally, a 12-year-old without disability is in
neither alínea; the CT reading (`art19_cap`) gives 15 days. -/
theorem art19_literal_gap_at_12 :
    art19_literalCategory 12 false = none ∧ art19_cap 12 false 1 0 = 15 := by decide

/-- Source: DL 91/2009 [corpo] art. 19 n.º 3 (vigor 1900-01-01). The other parent works and does not claim, or is
unable to assist; an adult child must be in the beneficiary's household. -/
def art19_eligible (otherWorks otherClaims otherUnable : Bool) (age : Nat) (inHousehold : Bool) : Bool :=
  ((otherWorks && !otherClaims) || otherUnable) && (decide (age < 18) || inHousehold)

/-- Source: DL 91/2009 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Days granted to grandparents under art. 21 n.º 1 b)
count toward the cap. -/
def art19_withinCap (cap parentDays grandparentDays : Nat) : Bool :=
  parentDays + grandparentDays ≤ cap

/-- Source: DL 91/2009 [corpo] art. 20 n.os 1 e 2 (vigor 1900-01-01). Months of the subsidy for a child with
disability, chronic or oncological illness: up to 6 months, extendable to 4 years, or 6 years with a specialist's
declaration of need. -/
def art20_maxMonths (specialistDeclaration : Bool) : Nat :=
  if specialistDeclaration then 72 else 48

/-- Source: DL 91/2009 [corpo] art. 20 n.os 1 e 3 (vigor 1900-01-01). A grant (first period up to 6 months, total
within the limit) requires the child living with the beneficiary and the other parent working without claiming, or
unable. -/
def art20_ok (livesWith otherWorks otherClaims otherUnable specialist : Bool) (firstPeriod total : Nat) : Bool :=
  livesWith && ((otherWorks && !otherClaims) || otherUnable)
    && firstPeriod ≤ 6 && total ≤ art20_maxMonths specialist

/-- Source: DL 91/2009 [corpo] art. 21 n.º 1 a) (vigor 1900-01-01). Birth of a grandchild: up to 30 consecutive days
after the birth, the grandchild living with the beneficiary and child of an adolescent under 16. -/
def art21_birthOK (livesWith : Bool) (parentAge days : Nat) : Bool :=
  livesWith && decide (parentAge < 16) && days ≤ 30

/-- Source: DL 91/2009 [corpo] art. 21 n.º 1 b) (vigor 1900-01-01). Assistance to a grandchild: the days left
unused by the parents under art. 19. -/
def art21_remaining (cap parentDays : Nat) : Nat := cap - parentDays

theorem pooled_cap (cap p g : Nat) (h : g ≤ art21_remaining cap p) (hp : p ≤ cap) :
    art19_withinCap cap p g = true := by
  simp [art19_withinCap, art21_remaining] at *; omega

/-- Source: DL 91/2009 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Literal: a non-shared grandchild-birth subsidy needs
the other grandparent to work, be unable to assist and not have claimed. -/
def art21_3_literal (otherWorks otherUnable otherClaimed : Bool) : Bool :=
  otherWorks && otherUnable && !otherClaimed

/-- Source: DL 91/2009 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Disjunctive reading, as CT art. 50 n.º 4 c): the
spouse works or is unable (and has not claimed). -/
def art21_3_CT (otherWorks otherUnable otherClaimed : Bool) : Bool :=
  (otherWorks || otherUnable) && !otherClaimed

/-- Source: DL 91/2009 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Literal: the parents work, are unable to assist and
do not claim, and no other relative of the same degree is absent for the same reason. -/
def art21_4_literal (parentsWork parentsUnable parentsClaim otherRelative : Bool) : Bool :=
  parentsWork && parentsUnable && !parentsClaim && !otherRelative

/-- Source: DL 91/2009 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Disjunctive reading, as CT art. 50 n.º 6 b): the
parents work and do not claim, or are unable; no other relative of the same degree is absent. -/
def art21_4_CT (parentsWork parentsUnable parentsClaim otherRelative : Bool) : Bool :=
  ((parentsWork && !parentsClaim) || parentsUnable) && !otherRelative

/-- Finding (depends on the reading): with the list read as conjunctive, working parents who are not
«impossibilitados» and do not claim have the CT absence but not the subsidy. The literal condition
always implies the CT one. -/
theorem grandchild_literal_stricter_than_CT :
    art21_4_CT true false false false = true ∧ art21_4_literal true false false false = false ∧
    ∀ a b c d, art21_4_literal a b c d = true → art21_4_CT a b c d = true := by
  refine ⟨rfl, rfl, ?_⟩; decide

theorem grandbirth_literal_stricter_than_CT :
    art21_3_CT true false false = true ∧ art21_3_literal true false false = false ∧
    ∀ a b c, art21_3_literal a b c = true → art21_3_CT a b c = true := by
  refine ⟨rfl, rfl, ?_⟩; decide

/-! ## Arts. 21-A and 37-A: compensatory benefit for holiday and Christmas pay -/

/-- Source: DL 91/2009 [corpo] art. 21-A (vigor 1900-01-01). Due when the employer does not pay those amounts (in
whole or in part) and the impediment lasts 30 or more consecutive days; not for independent workers (art. 7 n.º 4). -/
def art21A_eligible (independent employerWithholds : Bool) (consecutiveDays : Nat) : Bool :=
  !independent && employerWithholds && 30 ≤ consecutiveDays

/-- Kind of leave behind the compensatory benefit. -/
inductive LeaveKind | disabilityChronic | oncological | other
  deriving DecidableEq, Repr

/-- Source: DL 91/2009 [corpo] art. 37-A (vigor 2012-07-01). 80 % of what the employer stops paying (cents, rounded
down); for leave to assist a child with disability or chronic illness, at most 2 × IAS. `capOncology` chooses whether
the cap also covers the oncological case of the same CT art. 53 leave. -/
def art37A_amount (capOncology : Bool) (k : LeaveKind) (lost ias : Cents) : Cents :=
  let base := lost * 80 / 100
  if k == .disabilityChronic || (capOncology && k == .oncological) then min base (2 * ias) else base

theorem compensatory_readings_differ :
    art37A_amount false .oncological 300000 50000 = 240000 ∧
    art37A_amount true .oncological 300000 50000 = 100000 := by decide

/-! ## Arts. 24–25: common conditions, guarantee period -/

/-- Source: DL 91/2009 [corpo] art. 24 n.os 1 e 2 (vigor 1900-01-01). Common conditions: unpaid leave, absence or
dispensation under the CT, or an equivalent period (independent activity, subsidised unemployment, or another case
where the activity has no such leave — a judgment input), and the guarantee period. -/
def art24_ok (enjoysLeave independent subsidisedUnemployed otherEquivalent garantia : Bool) : Bool :=
  (enjoysLeave || independent || subsidisedUnemployed || otherEquivalent) && garantia

/-- Registered months counted from the most recent back, stopping at the first run of 6 months without registration
(art. 25 n.º 4). `run` = current run of empty months. -/
def countSinceGap : List Bool → Nat → Nat
  | [], _ => 0
  | true :: r, _ => 1 + countSinceGap r 0
  | false :: r, k => if 6 ≤ k + 1 then 0 else countSinceGap r (k + 1)

/-- Source: DL 91/2009 [corpo] art. 25 n.os 1, 3 e 4 (vigor 1900-01-01). Six registered months (consecutive or not)
before the event, the event month counting if registered; after 6 consecutive months without registration, counting
restarts. `regs` = months before the event month, most recent first. -/
def art25_general (regs : List Bool) (eventReg : Bool) : Bool :=
  6 ≤ countSinceGap regs 0 + (if eventReg then 1 else 0)

/-- Source: DL 91/2009 [corpo] art. 25 n.os 2 e 3 (vigor 1900-01-01). Mother's exclusive subsidy after birth and the
father's mandatory subsidy: registration in at least one of the six months before the event (or in the event month). -/
def art25_special (regs : List Bool) (eventReg : Bool) : Bool :=
  (regs.take 6).any id || eventReg

theorem countSinceGap_six_false (r : List Bool) (k : Nat) :
    countSinceGap (false :: false :: false :: false :: false :: false :: r) k = 0 := by
  simp only [countSinceGap]
  repeat (first | split | rfl | omega)

theorem garantia_general_implies_special (regs : List Bool) (e : Bool)
    (h : art25_general regs e = true) : art25_special regs e = true := by
  simp only [art25_general, art25_special, decide_eq_true_eq] at *
  cases e
  · match regs with
    | [] => simp [countSinceGap] at h
    | true :: _ => simp
    | false :: true :: _ => simp
    | false :: false :: true :: _ => simp
    | false :: false :: false :: true :: _ => simp
    | false :: false :: false :: false :: true :: _ => simp
    | false :: false :: false :: false :: false :: true :: _ => simp
    | false :: false :: false :: false :: false :: false :: r =>
      rw [countSinceGap_six_false] at h; simp at h
    | [false] => simp [countSinceGap] at h
    | [false, false] => simp [countSinceGap] at h
    | [false, false, false] => simp [countSinceGap] at h
    | [false, false, false, false] => simp [countSinceGap] at h
    | [false, false, false, false, false] => simp [countSinceGap] at h
  · simp

/-- Source: DL 91/2009 [corpo] art. 25 n.º 4 (vigor 1900-01-01). Five empty months keep an older record of six
registered months; six empty months wipe it. -/
theorem garantia_gap_cliff :
    art25_general (List.replicate 5 false ++ List.replicate 6 true) false = true ∧
    art25_general (List.replicate 6 false ++ List.replicate 12 true) false = false := by decide

/-! ## Art. 28 and the amounts (arts. 29–37) -/

/-- A month's registration, without holiday and Christmas pay (art. 28 n.º 4); `none` = no registration. -/
abbrev MonthReg := Option Cents

def regTotal (ms : List MonthReg) : Cents := (ms.map (fun m => m.getD 0)).sum
def regCount (ms : List MonthReg) : Nat := (ms.filter Option.isSome).length

/-- Reference pay as a fraction: total and number of days. -/
structure RefPay where
  total : Cents
  days : Nat
  deriving Repr

/-- Source: DL 91/2009 [corpo] art. 28 n.os 1 a 4 (vigor 1900-01-01). `ms` = months before the event month, most
recent first; `eventPart` = registration of the event month up to the day before the event. N.º 1: R/180 over the six
months before the second month before the event (indices 2–7). N.º 2 (totalisation with fewer than six registered
months there) and n.º 3 (art. 25 n.º 2 subsidies with no registration there): R/(30 × n) from the start of the
reference period to the day before the event, n = months with registration. -/
def art28_refPay (ms : List MonthReg) (eventPart : MonthReg) (totalisation art25_2case : Bool) : RefPay :=
  let ref := (ms.drop 2).take 6
  let n2 := (totalisation && regCount ref < 6) || (art25_2case && regCount ref == 0)
  if n2 then
    let span := ms.take 8 ++ [eventPart]
    ⟨regTotal span, 30 * regCount span⟩
  else ⟨regTotal ref, 180⟩

/-- Daily amount (cents, rounded down) at rate `r` (milli-percent) of the reference pay. -/
def daily (rp : RefPay) (r : Rate) : Cents :=
  if rp.days = 0 then 0 else rp.total * r / ((rp.days : Int) * 100000)

/-- Source: DL 91/2009 [corpo] art. 28 n.os 1 e 2 (vigor 1900-01-01). With a steady monthly pay `w` over `n` months,
R/(30 n) equals the R/180 of six such months (as fractions). -/
theorem steady_pay_formulas_agree (w n : Int) : (n * w) * 180 = (6 * w) * (30 * n) := by
  have h : (6 * w) * (30 * n) = (n * w) * (6 * 30) := by
    simp only [Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]
  rw [h]; omega

/-- The kinds that carry a daily rate. -/
inductive RateCase
  | riscoClinico | deslocacao | acompanhamento | interrupcao     -- art. 29
  | paiExclusivo                                                  -- art. 31
  | alargado (m : CTModality) (bothWhole : Bool)                  -- art. 33
  | riscosEspecificos | assistenciaFilho                          -- art. 35
  | filhoDeficienciaCronica | filhoOncologico                     -- art. 36
  | netoNascimento | netoAssistencia                              -- art. 37

/-- Source: DL 91/2009 [corpo] art. 33 n.os 1 a 3 (vigor 2023-07-06). Extended parental subsidy: 30 %; 40 % when
each parent takes the whole extended leave; 20 % in modality c) of CT art. 51 n.º 1 (applied first, as special). -/
def rate33 (m : CTModality) (bothWhole : Bool) : Rate :=
  if m == .c then 20000 else if bothWhole then 40000 else 30000

/-- Order with n.º 2 checked first. -/
def rate33_n2First (m : CTModality) (bothWhole : Bool) : Rate :=
  if bothWhole then 40000 else if m == .c then 20000 else 30000

/-- Source: DL 91/2009 [corpo] art. 33 n.os 2 e 3 (vigor 2023-07-06). Modality c) requires each parent to take the
whole leave (CT art. 51 n.º 1 c)), so with n.º 2 first the 20 % of n.º 3 is never reached. -/
theorem rate33_n2First_c_never20 : rate33_n2First .c true ≠ 20000 ∧ rate33 .c true = 20000 := by decide

/-- Source: DL 91/2009 [corpo] art. 29 (vigor 2023-11-21), art. 31 (vigor 1900-01-01), art. 33 (vigor 2023-07-06),
art. 35 (vigor 1900-01-01), art. 36 n.os 1 e 2 (vigor 2026-01-01), art. 37 (vigor 1900-01-01). Daily rate as a
percentage of the reference pay. -/
def dailyRate : RateCase → Rate
  | .riscoClinico | .deslocacao | .acompanhamento | .interrupcao => 100000
  | .paiExclusivo => 100000
  | .alargado m w => rate33 m w
  | .riscosEspecificos | .assistenciaFilho => 100000
  | .filhoDeficienciaCronica => 80000
  | .filhoOncologico => 100000
  | .netoNascimento => 100000
  | .netoAssistencia => 65000

/-- Source: DL 91/2009 [corpo] art. 36 n.os 1 e 2 (vigor 2026-01-01). Monthly amount of the subsidy for a child with
disability, chronic or oncological illness: daily amount times days, at most 3 × IAS a month. -/
def art36_monthly (oncological : Bool) (rp : RefPay) (days : Nat) (ias : Cents) : Cents :=
  min (daily rp (dailyRate (if oncological then .filhoOncologico else .filhoDeficienciaCronica)) * days) (3 * ias)

theorem art36_monthly_le_cap (o : Bool) (rp : RefPay) (d : Nat) (ias : Cents) :
    art36_monthly o rp d ias ≤ 3 * ias := Int.min_le_right _ _

/-- Source: DL 91/2009 [corpo] art. 36 n.º 3 (vigor 2026-01-01). Monthly travel and lodging contribution cap for
families of children with oncological illness receiving the n.º 2 subsidy, living more than 100 km from treatment,
going more than once a week, without temporary lodging: 0,5 × IAS (rounded down); otherwise none. -/
def art36_travelCap (receivesN2 : Bool) (distanceKm tripsPerWeek : Nat) (lodgingAvailable : Bool)
    (ias : Cents) : Option Cents :=
  if receivesN2 && 100 < distanceKm && 1 < tripsPerWeek && !lodgingAvailable then some (ias / 2) else none

/-! ## Arts. 63–64: duty to report, coima -/

def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !holiday t

/-- Next working day after `t` (searching at most `fuel` days). -/
def nextWorkingDay (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | f + 1 => let u := t.addDays 1; if isWorkingDay holiday u then u else nextWorkingDay holiday u f

def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextWorkingDay holiday (addWorkingDays holiday t n) 30

/-- Source: DL 91/2009 [corpo] art. 63 n.º 1 (vigor 2026-08-14). Last day to report a fact ending the right (art. 24
n.º 1 a)): the fifth working day after it. -/
def art63_deadline (holiday : Date → Bool) (fact : Date) : Date := addWorkingDays holiday fact 5

/-- Source: DL 91/2009 [corpo] art. 63 n.os 1 e 2 (vigor 2026-08-14). Breach of the duty: not reported or reported after
the deadline. Restitution of what was unduly granted follows a breach or a fraudulent means. -/
def art63_breach (holiday : Date → Bool) (fact : Date) (reported : Option Date) : Bool :=
  match reported with
  | none => true
  | some r => decide (art63_deadline holiday fact < r)

def art63_restitution (holiday : Date → Bool) (fact : Date) (reported : Option Date) (fraud : Bool) : Bool :=
  art63_breach holiday fact reported || fraud

/-- Source: DL 91/2009 [corpo] art. 64 n.º 1 (vigor 2026-08-14). Contraordenação: coima between 100 € and 700 €. -/
def art64_frame : Cents × Cents := (10000, 70000)

/-- Source: DL 91/2009 [corpo] art. 64 n.º 1 (vigor 2026-08-14). The offence (failure to report within 5 working days,
or fraud leading to an undue grant) and the coima within the frame. -/
def art64_coimaOK (holiday : Date → Bool) (fact : Date) (reported : Option Date) (fraudUndue : Bool)
    (coima : Cents) : Bool :=
  (art63_breach holiday fact reported || fraudUndue) && art64_frame.1 ≤ coima && coima ≤ art64_frame.2

end Law.Acts.DL_91_2009.P013
