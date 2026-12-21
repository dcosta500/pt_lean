import Law.Common

/-!
# DL n.º 89/2009 (proteção na parentalidade, regime de proteção social convergente) — batch 007

## Articles formalized (context `corpo`)
6, 7, 10, 11, 12, 13, 14, 15, 16, 18, 19, 20, 22, 23, 24, 30, 38.
Triaged: none.

## Modelling choices and readings
* Periods in days (`Nat`); art. 16 in months, art. 20 in months. Money in cents, rates in milli-percent
  (`Law.Rate`, 100 % = 100000). IAS is a parameter. The statute does not round; daily amounts are rounded down to the
  cent.
* Days after birth are numbered from 1. A block of leave is `(start, len)` and occupies days `start … start+len-1`.
* Art. 11 n.º 6 (birth up to 33 weeks) adds the whole internment plus 30 days to «n.os 1, 2 e 3»; n.º 5 adds the
  internment capped at 30 days. They are read as alternatives (n.º 6 instead of n.º 5), not cumulated. N.º 12 removes,
  outside a live birth, every total of 150 or 180 days and the twins bonus: the period stays at 120 (plus internment).
* Art. 11 n.os 9–11: without a sharing declaration the father gets the subsidy only if he justifies the leave and the
  mother works and has not taken it (n.º 10: certificate when the other parent is self-employed); otherwise the mother.
* Art. 14 n.º 1 a): «nos 42 dias seguintes a este» read with «este» = the birth; n.º 4 pushes that window back by the
  internment days when the father asks for the suspension.
* Art. 7: months are given most recent first (index 0 = the month before the event). Each month is `work` (effective
  work), `equiv` (n.º 5 equivalent period) or `none`. Art. 22: the reference period of n.º 1 is indices 2–7. Amounts
  exclude holiday and Christmas pay (n.º 6) by construction.
* Art. 18 n.º 1: «maior de 12 anos» read as «12 or more», following CT (Lei 7/2009 [anexo]) art. 49 n.º 2 «filho com 12
  ou mais anos de idade»; the hospitalisation clause of al. a) is read as: the cap is the larger of the annual days and
  the hospitalisation days. «Filho maior» = 18 or more.
* Art. 23 n.º 5 i) (complementary leave in modality c), 20 %) is applied before h) (40 %): CT art. 51 n.º 1 c) itself
  requires «que a licença seja exercida na totalidade por cada um dos progenitores», so with h) first i) is never
  reached (`rate_h_first_makes_i_unreachable`).
* Art. 23 n.º 2 e) (90 %) is read as a special case of d) (180 days, 83 %): the father takes at least one block of 60
  consecutive days or two blocks of 30 consecutive days beyond his exclusive leave.
* Art. 30 n.º 1: the 5 working days start on the day after the fact; holidays are a parameter.
* Art. 38 is a 2009 transitional rule; it is encoded with the CT-revision entry date as a parameter. Its n.º 6
  deadline (3 working days after entry into force, which art. 39 sets on the 1st day of the month after publication,
  2009-04-09) is spent.

## Findings
* Art. 7 n.os 4 and 5: depends on the reading. n.º 4 restarts the guarantee count «nos casos de não
  prestação de trabalho efetivo durante seis meses consecutivos». n.º 5 makes periods «De não
  prestação de trabalho efectivo decorrente das demais eventualidades» (and paid periods without
  work) equivalent to work «Para efeitos do n.º 1».
  - «trabalho efetivo» in n.º 4 leaves out the equivalent periods of n.º 5, as the same words do in
    n.os 3 and 5 a): six consecutive months of an equivalent period (e.g. sickness) erase not only
    themselves but every earlier month (`garantia_equivalent_months_erased`, first part).
  - n.º 4 completes the condition of n.º 1, so the equivalence of n.º 5 also holds for it: those
    months do not restart the count (`art7_generalEquivReading`, second part). No defect.

## Observations (not findings)
* Art. 23 n.º 2: 180 days at 83 % pay less in total than 150 shared days at 100 % (`longer_shared_leave_pays_less`);
  with the father's 60 days (al. e), 90 %) it pays more.
* Art. 13 n.º 3: the father's 30-day minimum can exceed the remainder (`father_min_exceeds_remaining`); n.º 4 has a
  cliff at day 120 (`art13_4_cliff`).
* Art. 14 n.º 1 a): the 28 mandatory days come in at most four blocks (`mandatory_blocks_le_four`).
* Art. 15 n.º 3 «acrescem 30 dias ou 2 dias, respetivamente»: «respetivamente» literally pairs with n.os 1 and 2 (the
  spouse's period), while 30/2 mirrors arts. 11 n.º 3 and 14 n.º 2: `adoption_readings_differ`.
* Art. 18 literal «menor de 12» / «maior de 12» leaves age 12 uncovered (`art18_literal_gap_at_12`).
* Art. 23 n.º 5 e)/f) monthly cap of 3 × IAS is always above the art. 24 n.º 1 floor (`floor_below_cap`).
* Art. 23 n.º 5 c) gives the adoption subsidy the rates of n.os 2 and 4 only, although art. 15 n.º 1 also makes it
  correspond to the father's exclusive and the extended subsidies; encoded with an `AdoptionAnalogue` input
  (initial → n.os 2/4; father's → 100 %; extended → 30 %) under art. 15 «com as devidas adaptações».
* Art. 4 n.º 1 j) (outside this batch) lists a «subsídio específico por internamento hospitalar do recém-nascido»
  that art. 23 gives no rate.

## Left out
Art. 6 n.º 6 (cessation of employment does not matter: the input is simply absent); art. 15 n.º 4 (foster families:
same rules); art. 30 n.º 2 (kind of liability: disciplinary and financial); art. 38 n.os 1–3, 5 (transition of
pay already running in 2009: Boolean inputs, not encoded).
-/

namespace Law.Acts.DL_89_2009.P007

open Law

/-! ## Art. 6: recognition of the right -/

/-- Who may hold the protection (art. 6 n.º 4). -/
inductive Holder | parent | adopter | tutor | entrusted | spouseOrPartner
  deriving DecidableEq, Repr

/-- Source: DL 89/2009 [corpo] art. 6 n.os 1 a 3 (vigor 2023-07-06). The right is recognised if, at the date of the
determining fact (first day of impediment), there is an impediment to work with loss of pay in an art. 4 situation and
the guarantee period is met. -/
def art6_recognised (impedimentWithLossOfPay garantiaAtFirstDay : Bool) : Bool :=
  impedimentWithLossOfPay && garantiaAtFirstDay

/-- Source: DL 89/2009 [corpo] art. 6 n.º 4 (vigor 2023-07-06). Extension to adopters, tutors, persons with judicial or
administrative custody, and spouses/partners of any of them or of the parent, if they live with the child; always only
when labour law grants them the corresponding leave, absence or dispensation. -/
def art6_holderCovered (h : Holder) (livesWithChild labourLeaveGranted : Bool) : Bool :=
  labourLeaveGranted && (h != .spouseOrPartner || livesWithChild)

/-- Source: DL 89/2009 [corpo] art. 6 n.º 5 (vigor 2023-07-06). A beneficiary totally impeded or inhibited from
parental authority keeps only the mother's 42 consecutive days after birth and the breastfeeding protection. -/
def art6_notInhibited (totallyInhibited mother42 breastfeeding : Bool) : Bool :=
  !totallyInhibited || mother42 || breastfeeding

/-! ## Art. 7: guarantee period -/

/-- A month before the event: effective work, an n.º 5 equivalent period, or neither. -/
inductive Month | work | equiv | none
  deriving DecidableEq, Repr

/-- Literal n.º 4: scan back from the most recent month; equivalent months are held as `pend` until effective work
confirms them; a run of 6 consecutive months without effective work stops the count and drops what is pending. -/
def countLiteral : List Month → Nat → Nat → Nat
  | [], _, pend => pend
  | .work :: r, _, pend => pend + 1 + countLiteral r 0 0
  | m :: r, k, pend =>
    if 6 ≤ k + 1 then 0 else countLiteral r (k + 1) (pend + (if m == .equiv then 1 else 0))

/-- Alternative reading: only 6 consecutive months with neither work nor an equivalent period restart the count. -/
def countEquiv : List Month → Nat → Nat
  | [], _ => 0
  | .none :: r, k => if 6 ≤ k + 1 then 0 else countEquiv r (k + 1)
  | _ :: r, _ => 1 + countEquiv r 0

/-- Source: DL 89/2009 [corpo] art. 7 n.os 1, 3, 4 e 5 (vigor 1900-01-01). General guarantee: six months of effective
work or equivalent (n.º 5), consecutive or not, before the event; the event month counts if it has effective work;
counting restarts after 6 consecutive months without effective work (literal n.º 4). -/
def art7_general (ms : List Month) (eventWork : Bool) : Bool :=
  6 ≤ countLiteral ms 0 0 + (if eventWork then 1 else 0)

/-- Same, with n.º 4 read as excluding the n.º 5 equivalent months from the restart. -/
def art7_generalEquivReading (ms : List Month) (eventWork : Bool) : Bool :=
  6 ≤ countEquiv ms 0 + (if eventWork then 1 else 0)

/-- Source: DL 89/2009 [corpo] art. 7 n.os 2 e 3 (vigor 1900-01-01). Mother's exclusive subsidy after birth (art. 12)
and the father's mandatory subsidy (art. 14 n.º 1 a)): effective work or equivalent in at least one of the six months
before the event, or effective work in the event month. -/
def art7_special (ms : List Month) (eventWork : Bool) : Bool :=
  (ms.take 6).any (· != .none) || eventWork

/-- Finding that depends on the reading: 12 months of work, then 6 months of sick leave (an
equivalent period, n.º 5 a)), then the event in a month of work. If «trabalho efetivo» in n.º 4
leaves out the equivalent periods, the count restarts and only the event month counts. If they also
hold for n.º 4, 13 months count and there is no defect. -/
theorem garantia_equivalent_months_erased :
    art7_general (List.replicate 6 .equiv ++ List.replicate 12 .work) true = false ∧
    art7_generalEquivReading (List.replicate 6 .equiv ++ List.replicate 12 .work) true = true := by decide

/-- Source: DL 89/2009 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Five months without work keep an older record of six
months; six wipe it. -/
theorem garantia_gap_cliff :
    art7_general (List.replicate 5 .none ++ List.replicate 6 .work) false = true ∧
    art7_general (List.replicate 6 .none ++ List.replicate 12 .work) false = false := by decide

/-! ## Arts. 10–14: interruption of pregnancy, initial parental subsidy -/

/-- Source: DL 89/2009 [corpo] art. 10 (vigor 1900-01-01). Interruption of pregnancy: a medically certified period of
14 to 30 consecutive days. -/
def art10_valid (certified : Bool) (days : Nat) : Bool :=
  certified && 14 ≤ days && days ≤ 30

/-- A block of leave: first day (days after birth, from 1) and length. -/
structure Block where
  start : Nat
  len : Nat
  deriving Repr, DecidableEq

/-- Source: DL 89/2009 [corpo] art. 11 n.º 2 (vigor 2023-07-06). One parent's exclusive enjoyment qualifies if, after
the mother's mandatory 42 days, it has a block of 30 consecutive days or two blocks of 15 consecutive days. -/
def art11_exclusiveOK (bs : List Block) : Bool :=
  let after := bs.filter (fun b => 43 ≤ b.start)
  after.any (fun b => 30 ≤ b.len) || 2 ≤ (after.filter (fun b => 15 ≤ b.len)).length

/-- Source: DL 89/2009 [corpo] art. 11 n.º 2 (vigor 2023-07-06). The sharing bonus: each parent qualifies. -/
def art11_shared (mother father : List Block) : Bool :=
  art11_exclusiveOK mother && art11_exclusiveOK father

/-- Inputs to the length of the initial parental subsidy. -/
structure InitialCase where
  opt150 : Bool        -- n.º 1 option for 150 days
  shared : Bool        -- n.º 2 condition (`art11_shared`)
  children : Nat       -- n.º 3 number of children born (≥ 1)
  internAfter : Nat    -- n.º 5 internment days after the recommended post-partum stay
  preterm33 : Bool     -- n.º 6 birth up to 33 weeks inclusive
  internTotal : Nat    -- n.º 6 whole internment of the child
  certified : Bool     -- n.º 7 hospital certificate of the internment
  liveBirth : Bool     -- n.º 12

/-- Source: DL 89/2009 [corpo] art. 11 n.os 1, 2, 3, 5, 6, 7 e 12 (vigor 2023-07-06). Total days: 120 or 150, + 30 when
shared, + 30 per twin beyond the first, + internment (capped at 30, or for a birth up to 33 weeks the whole internment
plus 30 days) if certified. The 150/180 totals and the twins bonus only for a live birth. -/
def art11_total (c : InitialCase) : Nat :=
  (if c.opt150 && c.liveBirth then 150 else 120)
  + (if c.shared && c.liveBirth then 30 else 0)
  + (if c.liveBirth then 30 * (c.children - 1) else 0)
  + (if !c.certified then 0 else if c.preterm33 then c.internTotal + 30 else min c.internAfter 30)

/-- Source: DL 89/2009 [corpo] art. 11 n.º 12 (vigor 2023-07-06). Without a live birth the option, the sharing and the
number of children do not change the period. -/
theorem stillbirth_ignores_options (c : InitialCase) (h : c.liveBirth = false) :
    art11_total c = 120 + (if !c.certified then 0 else if c.preterm33 then c.internTotal + 30
      else min c.internAfter 30) := by
  simp [art11_total, h]

inductive Parent | mother | father
  deriving DecidableEq, Repr

/-- Source: DL 89/2009 [corpo] art. 11 n.os 9 a 11 (vigor 2023-07-06). Without a sharing declaration: the father
receives the subsidy if he justifies the leave (to the employer, or by certificate of non-request when the mother is
self-employed, n.º 10) and the mother works and has not taken it; otherwise the mother. -/
def art11_noDeclRecipient (fatherJustified motherWorks motherTook : Bool) : Parent :=
  if fatherJustified && motherWorks && !motherTook then .father else .mother

/-- Source: DL 89/2009 [corpo] art. 12 (vigor 2023-07-06). The mother's exclusive subsidy: up to 30 optional days
before the birth and 42 mandatory consecutive days after it, inside the initial period. -/
def art12_valid (preDays postDays total : Nat) : Bool :=
  preDays ≤ 30 && postDays == 42 && preDays + postDays ≤ total

/-- Source: DL 89/2009 [corpo] art. 12 (vigor 2023-07-06). Even the shortest initial period holds the full exclusive
part of the mother. -/
theorem art12_fits (c : InitialCase) : art12_valid 30 42 (art11_total c) = true := by
  simp only [art12_valid, art11_total]; split <;> simp <;> omega

/-- Source: DL 89/2009 [corpo] art. 13 n.os 1 a 5 (vigor 1900-01-01). Days due to a parent when the other dies or is
incapacitated: the remainder of the initial leave (the total computed with the sharing bonus only if it held at the
date of the fact, n.º 2); at least 30 days for the father when it is the mother; for a non-working mother only if the
fact is within 120 days after birth; only for a live birth. `none` = no right. -/
def art13_days (liveBirth motherIsTheOne motherWorks : Bool) (total used factDay : Nat) : Option Nat :=
  if !liveBirth then none
  else if motherIsTheOne && !motherWorks && 120 < factDay then none
  else
    let rem := total - used
    some (if motherIsTheOne then max rem 30 else rem)

theorem father_min_exceeds_remaining :
    art13_days true true true 150 140 140 = some 30 ∧ 150 - 140 < 30 := by decide

theorem art13_4_cliff :
    art13_days true true false 150 120 120 = some 30 ∧ art13_days true true false 150 121 121 = none := by decide

/-- Blocks are in order and do not overlap. -/
def ordered : List Block → Bool
  | b :: c :: r => decide (b.start + b.len ≤ c.start) && ordered (c :: r)
  | _ => true

def totalLen (bs : List Block) : Nat := (bs.map Block.len).sum

/-- Source: DL 89/2009 [corpo] art. 14 n.º 1 a) e n.º 4 (vigor 2023-07-06). The 28 mandatory days: blocks of at least
7 days, the first 7 consecutive immediately after birth, all within the 42 days after birth (window pushed back by the
internment days when the father asks for the suspension). -/
def art14_mandatoryOK (bs : List Block) (suspend : Bool) (internDays : Nat) : Bool :=
  let window := 42 + (if suspend then internDays else 0)
  match bs with
  | [] => false
  | b :: _ =>
    b.start == 1 && bs.all (fun x => 7 ≤ x.len && x.start + x.len ≤ window + 1)
      && ordered bs && totalLen bs == 28

/-- Source: DL 89/2009 [corpo] art. 14 n.º 1 b), n.os 2 e 3 (vigor 2023-07-06). Father's exclusive subsidy days:
28 mandatory, 7 optional if simultaneous with the mother's initial leave, 2 working days per twin beyond the first;
the optional days and the twins bonus only for a live birth. Returns (mandatory, optional, extra). -/
def art14_days (liveBirth simultaneous : Bool) (children : Nat) : Nat × Nat × Nat :=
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

/-- Source: DL 89/2009 [corpo] art. 14 n.º 1 a) (vigor 2023-07-06). The mandatory days come in at most four blocks. -/
theorem mandatory_blocks_le_four (bs : List Block) (s : Bool) (k : Nat)
    (h : art14_mandatoryOK bs s k = true) : bs.length ≤ 4 := by
  cases bs with
  | nil => simp [art14_mandatoryOK] at h
  | cons b r =>
    simp only [art14_mandatoryOK, Bool.and_eq_true, beq_iff_eq] at h
    have h7 : (b :: r).all (fun x => 7 ≤ x.len) = true := by
      have := h.1.1.2
      simp only [List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq] at this ⊢
      intro x hx; exact (this x hx).1
    have := seven_mul_length_le _ h7
    omega

example : art14_mandatoryOK [⟨1, 7⟩, ⟨15, 7⟩, ⟨25, 7⟩, ⟨36, 7⟩] false 0 = true := by decide

/-! ## Arts. 15–16: adoption, extended parental subsidy -/

/-- Source: DL 89/2009 [corpo] art. 15 n.º 1 (vigor 2023-07-06). Adoption subsidy: proven adoption of a child under
15, unless the child is the beneficiary's spouse's or partner's. -/
def art15_eligible (age : Nat) (proven childOfSpouseOrPartner : Bool) : Bool :=
  decide (age < 15) && proven && !childOfSpouseOrPartner

/-- Source: DL 89/2009 [corpo] art. 15 n.º 2 (vigor 2023-07-06). The spouse of an adopter who died or is incapacitated
before using up the subsidy: the remainder or at least 14 days, if the spouse is a beneficiary and lives with the
adoptee. -/
def art15_spouseDays (beneficiary livesWithAdoptee : Bool) (remaining : Nat) : Option Nat :=
  if beneficiary && livesWithAdoptee then some (max remaining 14) else none

/-- Source: DL 89/2009 [corpo] art. 15 n.º 3 (vigor 2023-07-06). Extra days per adoption beyond the first, mirror
reading: 30 for the initial-parental analogue, 2 for the father's-exclusive analogue (arts. 11 n.º 3, 14 n.º 2). -/
def art15_extraMirror (adoptions : Nat) (fatherExclusive _spouseCase : Bool) : Nat :=
  (adoptions - 1) * (if fatherExclusive then 2 else 30)

/-- Source: DL 89/2009 [corpo] art. 15 n.º 3 (vigor 2023-07-06). Literal «respetivamente» with the «números
anteriores»: 30 for the periods of n.º 1, 2 for the spouse's period of n.º 2. -/
def art15_extraLiteral (adoptions : Nat) (_fatherExclusive spouseCase : Bool) : Nat :=
  (adoptions - 1) * (if spouseCase then 2 else 30)

theorem adoption_readings_differ :
    art15_extraMirror 2 false true = 30 ∧ art15_extraLiteral 2 false true = 2 ∧
    art15_extraMirror 2 true false = 2 ∧ art15_extraLiteral 2 true false = 30 := by decide

/-- The modalities of CT (Lei 7/2009 [anexo]) art. 51 n.º 1 a) to e). -/
inductive CTModality | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: DL 89/2009 [corpo] art. 16 (vigor 2023-07-06). Extended parental subsidy: up to three months, to either or
both parents, only for complementary leave in modalities a), c) and d) of CT art. 51 n.º 1. -/
def art16_maxMonths (m : CTModality) : Nat :=
  if m == .a || m == .c || m == .d then 3 else 0

/-! ## Arts. 18–20: assistance to children and grandchildren -/

/-- Source: DL 89/2009 [corpo] art. 18 n.os 1 e 2 (vigor 1900-01-01). Yearly cap of days (age read as CT art. 49 n.º 2):
30 under 12 or with disability or chronic illness (or the whole hospitalisation), else 15; plus one day per child
beyond the first. -/
def art18_cap (age : Nat) (disabledOrChronic : Bool) (children hospitalDays : Nat) : Nat :=
  if age < 12 || disabledOrChronic then max (30 + (children - 1)) hospitalDays
  else 15 + (children - 1)

/-- Literal categories of art. 18 n.º 1: «menor de 12» → a), «maior de 12» → b). -/
def art18_literalCategory (age : Nat) (disabledOrChronic : Bool) : Option Bool :=
  if age < 12 || disabledOrChronic then some true else if 12 < age then some false else none

theorem art18_literal_gap_at_12 :
    art18_literalCategory 12 false = none ∧ art18_cap 12 false 1 0 = 15 := by decide

/-- Source: DL 89/2009 [corpo] art. 18 n.º 3 (vigor 1900-01-01). The other parent works and does not claim, or is
unable to assist; an adult child must be in the beneficiary's household. -/
def art18_eligible (otherWorks otherClaims otherUnable : Bool) (age : Nat) (inHousehold : Bool) : Bool :=
  ((otherWorks && !otherClaims) || otherUnable) && (decide (age < 18) || inHousehold)

/-- Source: DL 89/2009 [corpo] art. 18 n.º 5 (vigor 1900-01-01). Days granted to grandparents under art. 19 n.º 1 b)
count toward the cap. -/
def art18_withinCap (cap parentDays grandparentDays : Nat) : Bool :=
  parentDays + grandparentDays ≤ cap

/-- Source: DL 89/2009 [corpo] art. 19 n.os 1 a) e 3 (vigor 1900-01-01). Birth of a grandchild: up to 30 consecutive
days after birth, grandchild living with the beneficiary and child of an adolescent under 16; if not shared, the other
grandparent works and has not claimed, or is unable to assist. -/
def art19_birthOK (livesWith : Bool) (parentAge days : Nat) (shared otherWorks otherClaimed otherUnable : Bool) :
    Bool :=
  livesWith && decide (parentAge < 16) && days ≤ 30
    && (shared || (otherWorks && !otherClaimed) || otherUnable)

/-- Source: DL 89/2009 [corpo] art. 19 n.os 1 b) e 4 (vigor 1900-01-01). Assistance to a grandchild: the days left
unused by the parents under art. 18, if the parents work and do not claim, or are unable. -/
def art19_remaining (cap parentDays : Nat) (parentsWork parentsClaim parentsUnable : Bool) : Nat :=
  if (parentsWork && !parentsClaim) || parentsUnable then cap - parentDays else 0

theorem pooled_cap (cap p g : Nat) (w c u : Bool) (h : g ≤ art19_remaining cap p w c u) (hp : p ≤ cap) :
    art18_withinCap cap p g = true := by
  simp only [art19_remaining, art18_withinCap, decide_eq_true_eq] at *
  split at h <;> omega

/-- Source: DL 89/2009 [corpo] art. 20 n.os 1 e 2 (vigor 1900-01-01). Child with disability, chronic or oncological
illness: up to 6 months, extendable to 4 years, or 6 years with a specialist's declaration (months). -/
def art20_maxMonths (specialistDeclaration : Bool) : Nat :=
  if specialistDeclaration then 72 else 48

/-- Source: DL 89/2009 [corpo] art. 20 n.os 1 a 3 (vigor 1900-01-01). A grant (first period up to 6 months, total within
the limit) requires the child living with the beneficiary and the other parent working without claiming, or unable. -/
def art20_ok (livesWith otherWorks otherClaims otherUnable specialist : Bool) (firstPeriod total : Nat) : Bool :=
  livesWith && ((otherWorks && !otherClaims) || otherUnable)
    && firstPeriod ≤ 6 && total ≤ art20_maxMonths specialist

/-! ## Art. 22: reference pay -/

/-- A month's pay without holiday and Christmas pay (n.º 6); `none` = no pay received. -/
abbrev MonthPay := Option Cents

def payTotal (ms : List MonthPay) : Cents := (ms.map (fun m => m.getD 0)).sum
def payCount (ms : List MonthPay) : Nat := (ms.filter Option.isSome).length

structure RefPay where
  total : Cents
  days : Nat
  deriving Repr

/-- Source: DL 89/2009 [corpo] art. 22 n.os 1 a 4 e 6 (vigor 1900-01-01). `ms` = months before the event month, most
recent first; a month with no pay because of another eventuality carries the reference pay of that benefit (n.º 2,
supplied by the caller). N.º 1: R/180 over indices 2–7. N.º 3 (totalisation, fewer than six paid months there) and
n.º 4 (art. 7 n.º 2 subsidies, no pay there): R/(30 × n) from the start of the reference period to the day before
the event, n = months paid. -/
def art22_refPay (ms : List MonthPay) (eventPart : MonthPay) (totalisation art7_2case : Bool) : RefPay :=
  let ref := (ms.drop 2).take 6
  let alt := (totalisation && payCount ref < 6) || (art7_2case && payCount ref == 0)
  if alt then
    let span := ms.take 8 ++ [eventPart]
    ⟨payTotal span, 30 * payCount span⟩
  else ⟨payTotal ref, 180⟩

/-- Daily amount (cents, rounded down) at rate `r` (milli-percent) of the reference pay. -/
def daily (rp : RefPay) (r : Rate) : Cents :=
  if rp.days = 0 then 0 else rp.total * r / ((rp.days : Int) * 100000)

/-- Source: DL 89/2009 [corpo] art. 22 n.os 1 e 3 (vigor 1900-01-01). With a steady monthly pay `w` over `n` months,
R/(30 n) equals the R/180 of six such months (as fractions). -/
theorem steady_pay_formulas_agree (w n : Int) : (n * w) * 180 = (6 * w) * (30 * n) := by
  have h : (6 * w) * (30 * n) = (n * w) * (6 * 30) := by
    simp only [Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]
  rw [h]; omega

/-! ## Arts. 23–24: amounts -/

/-- Source: DL 89/2009 [corpo] art. 23 n.º 2 e) (vigor 2026-01-01). The father takes, beyond his exclusive leave, one
block of 60 consecutive days or two blocks of 30 consecutive days. -/
def art23_father60 (fatherBlocks : List Block) : Bool :=
  fatherBlocks.any (fun b => 60 ≤ b.len) || 2 ≤ (fatherBlocks.filter (fun b => 30 ≤ b.len)).length

/-- Source: DL 89/2009 [corpo] art. 23 n.º 2 (vigor 2026-01-01). Initial parental subsidy rate: 120 days 100 %; 150
days (n.º 1) 80 %; 150 days by sharing (n.º 2) 100 %; 180 days 83 %, or 90 % with the father's 60 days. -/
def art23_initialRate (opt150 shared father60 : Bool) : Rate :=
  match opt150, shared with
  | false, false => 100000
  | true, false => 80000
  | false, true => 100000
  | true, true => if father60 then 90000 else 83000

/-- Source: DL 89/2009 [corpo] art. 23 n.º 2 (vigor 2026-01-01). In day-equivalents of pay, the 180-day shared leave
at 83 % pays less than the 150-day shared leave at 100 %; with the father's 60 days it pays more. -/
theorem longer_shared_leave_pays_less :
    180 * art23_initialRate true true false < 150 * art23_initialRate false true false ∧
    180 * art23_initialRate true true true > 150 * art23_initialRate false true false := by decide

/-- Source: DL 89/2009 [corpo] art. 23 n.os 2, 3 e 4 (vigor 2026-01-01). Rate of an initial-parental day: added days
(twins, internment: art. 11 n.os 3, 5, 6) 100 %; otherwise the n.º 2 rate, halved for part-time leave under CT
art. 40 n.os 4–5. -/
def art23_initialDayRate (opt150 shared father60 addedDay partTime : Bool) : Rate :=
  if addedDay then 100000
  else
    let r := art23_initialRate opt150 shared father60
    if partTime then r / 2 else r

/-- Which subsidy of art. 15 n.º 1 the adoption subsidy corresponds to. -/
inductive AdoptionAnalogue | initial | fatherExclusive | extended
  deriving DecidableEq, Repr

/-- The kinds that carry a daily rate. -/
inductive Kind
  | riscoClinico | riscosEspecificos | deslocacao | acompanhamento | interrupcao        -- n.º 1
  | initial (opt150 shared father60 addedDay partTime : Bool)                          -- n.os 2–4
  | paiExclusivo                                                                        -- n.º 5 a)
  | alargado (m : CTModality) (bothWhole : Bool)                                        -- n.º 5 b), h), i)
  | adocao (a : AdoptionAnalogue) (opt150 shared father60 addedDay partTime : Bool)    -- n.º 5 c)
  | assistenciaFilho | filhoDeficienciaCronica | filhoOncologico                        -- n.º 5 d)–f)
  | netoNascimento | netoAssistencia                                                    -- n.º 5 g)

/-- Source: DL 89/2009 [corpo] art. 23 n.º 5 b), h) e i) (vigor 2026-01-01). Extended parental subsidy: 30 %; 40 % when
each parent takes the whole extended leave; 20 % in modality c) (applied first, as special). -/
def rateAlargado (m : CTModality) (bothWhole : Bool) : Rate :=
  if m == .c then 20000 else if bothWhole then 40000 else 30000

/-- Order with h) checked first. -/
def rateAlargado_hFirst (m : CTModality) (bothWhole : Bool) : Rate :=
  if bothWhole then 40000 else if m == .c then 20000 else 30000

/-- Source: DL 89/2009 [corpo] art. 23 n.º 5 h) e i) (vigor 2026-01-01). Modality c) of CT art. 51 n.º 1 requires each
parent to take the whole leave, so with h) first the 20 % of i) is never reached. -/
theorem rate_h_first_makes_i_unreachable :
    rateAlargado_hFirst .c true ≠ 20000 ∧ rateAlargado .c true = 20000 := by decide

/-- Source: DL 89/2009 [corpo] art. 23 n.os 1 a 5 (vigor 2026-01-01). Daily rate as a percentage of the reference pay.
Adoption (n.º 5 c)): the n.os 2/4 rate for the initial analogue; for the other analogues, the rate of the subsidy it
corresponds to (art. 15 n.º 1 «com as devidas adaptações», reading). -/
def dailyRate : Kind → Rate
  | .riscoClinico | .riscosEspecificos | .deslocacao | .acompanhamento | .interrupcao => 100000
  | .initial o s f a p => art23_initialDayRate o s f a p
  | .paiExclusivo => 100000
  | .alargado m w => rateAlargado m w
  | .adocao .initial o s f a p => art23_initialDayRate o s f a p
  | .adocao .fatherExclusive _ _ _ _ _ => 100000
  | .adocao .extended _ _ _ _ _ => 30000
  | .assistenciaFilho => 100000
  | .filhoDeficienciaCronica => 80000
  | .filhoOncologico => 100000
  | .netoNascimento => 100000
  | .netoAssistencia => 65000

/-- Source: DL 89/2009 [corpo] art. 24 (vigor 2023-07-06). Daily floor (cents, rounded down): 80 % of IAS/30; 40 % of
IAS/30 for the extended parental subsidy (n.º 2); for part-time initial parental subsidy 50 % of the n.º 1 floor. -/
def art24_floor (k : Kind) (ias : Cents) : Cents :=
  match k with
  | .alargado _ _ => ias * 40 / 3000
  | .initial _ _ _ false true => ias * 40 / 3000
  | _ => ias * 80 / 3000

/-- Source: DL 89/2009 [corpo] art. 23 n.º 5 e) e f) (vigor 2026-01-01) and art. 24 (vigor 2023-07-06). Monthly
amount: daily amount (at least the floor) times days; for a child with disability, chronic or oncological illness at
most 3 × IAS a month. -/
def monthlyAmount (k : Kind) (rp : RefPay) (days : Nat) (ias : Cents) : Cents :=
  let d := max (daily rp (dailyRate k)) (art24_floor k ias)
  match k with
  | .filhoDeficienciaCronica | .filhoOncologico => min (d * days) (3 * ias)
  | _ => d * days

/-- Source: DL 89/2009 [corpo] art. 24 n.º 1 (vigor 2023-07-06). In a month of at most 31 days the floor never reaches
the 3 × IAS cap of art. 23 n.º 5 e)/f), so the cap never cuts below the floor. -/
theorem floor_below_cap (ias : Int) (days : Nat) (h : 0 ≤ ias) (hd : days ≤ 31) :
    ias * 80 / 3000 * days ≤ 3 * ias := by
  have h2 : ias * 80 / 3000 * 3000 ≤ ias * 80 := Int.ediv_mul_le _ (by decide)
  have h3 : 0 ≤ ias * 80 / 3000 := Int.ediv_nonneg (by omega) (by decide)
  have h4 : ias * 80 / 3000 * (days : Int) ≤ ias * 80 / 3000 * 31 :=
    Int.mul_le_mul_of_nonneg_left (by omega) h3
  omega

/-! ## Art. 30: duties -/

def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !holiday t

def nextWorkingDay (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | f + 1 => let u := t.addDays 1; if isWorkingDay holiday u then u else nextWorkingDay holiday u f

def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextWorkingDay holiday (addWorkingDays holiday t n) 30

/-- Source: DL 89/2009 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Last day to report to the employer a fact ending the
right: the fifth working day after it. -/
def art30_deadline (holiday : Date → Bool) (fact : Date) : Date := addWorkingDays holiday fact 5

/-- Source: DL 89/2009 [corpo] art. 30 n.os 1 e 2 (vigor 1900-01-01). Disciplinary and financial liability follows a
late or missing report, or a fraudulent means that led to an undue grant. -/
def art30_liable (holiday : Date → Bool) (fact : Date) (reported : Option Date) (fraudUndue : Bool) : Bool :=
  fraudUndue || match reported with
    | none => true
    | some r => decide (art30_deadline holiday fact < r)

example : art30_deadline (fun _ => false) ⟨2026, 12, 11⟩ = ⟨2026, 12, 18⟩ := by decide +kernel

/-! ## Art. 38: transitional regime (2009) -/

/-- Source: DL 89/2009 [corpo] art. 38 n.º 4 (vigor 1900-01-01). The father's mandatory exclusive subsidy (art. 14
n.º 1 a)) only when the determining fact is after the entry into force of the revised CT (date as a parameter). -/
def art38_fatherMandatoryApplies (ctEntry fact : Date) : Bool := decide (ctEntry < fact)

/-- Source: DL 89/2009 [corpo] art. 39 (vigor 1900-01-01). Entry into force: 1st day of the month after publication. -/
def entryIntoForce (pub : Date) : Date :=
  if pub.m = 12 then ⟨pub.y + 1, 1, 1⟩ else ⟨pub.y, pub.m + 1, 1⟩

/-- Publication in Diário da República n.º 70/2009, Série I, of 2009-04-09 (DB header of the act). -/
def publication : Date := ⟨2009, 4, 9⟩

/-- Source: DL 89/2009 [corpo] art. 38 n.º 6 (vigor 1900-01-01). Where the new declaration was not made, the employer
notifies the worker within 3 working days after entry into force; the worker then has 15 days to make it. Returns
(employer's deadline, worker's deadline counted from the actual notification). -/
def art38_6_deadlines (holiday : Date → Bool) (notified : Date) : Date × Date :=
  (addWorkingDays holiday (entryIntoForce publication) 3, notified.addDays 15)

/-- Source: DL 89/2009 [corpo] art. 38 n.º 6 (vigor 1900-01-01). The employer's deadline is long spent. -/
theorem art38_6_spent : (art38_6_deadlines (fun _ => false) publication).1 < snapshot := by decide +kernel

end Law.Acts.DL_89_2009.P007
