import Law.Common

/-!
# Decreto 11/2002 (Convention on social security between Portugal and Australia):
# arts. 1, 2, 12, 13, 16, 17, 18, 21, 26, 30, 33

## Articles formalized
* art. 1: the cross-references of the definitions of "autoridade competente" and "legislação" (n.º 1 c), f)) to the
  items of art. 2 n.º 1; the definition of "viúva" (n.º 1 k)); the exclusion of the superannuation guarantee from
  "prestação" for Australia (n.º 1 a)).
* art. 2: the material scope (n.º 1, as finite enumerations) and the six-month objection window for laws extending
  existing legislation to new categories (n.º 3).
* art. 12 + art. 13: which Party's legislation applies to an employee (general rule, posting up to four years, public
  servants, ships/aircraft) and the written exception agreements (extension of the four years, ad hoc determination).
* art. 16: totalization for Australia (deemed residence only to complete the minimum, overlap counted once,
  discontinuous Portuguese periods treated as continuous, the 12/6-month working-life residence for non-residents).
* art. 17: the special income test (part of the Portuguese benefit = min(months, 300) · amount / 300), its
  applicability (outside Australia, proportional rate, 26 weeks of temporary presence), the exclusions for residents
  of Portugal (n.º 4) and the deduction method for persons in Australia (n.ºs 5-7).
* art. 18: totalization for Portugal (Portuguese periods below the requirement and of at least one civil year;
  non-overlapping Australian working-life residence counts) and the raised female age limit (n.º 2).
* art. 21: unemployment benefit (four weeks of contributions after the last arrival).
* art. 26: currency-transfer restrictions (one-month notice, three-month measures, retroactivity, breach) and payment
  abroad without deduction of fees.
* art. 30: review meeting within six months, in the requested Party unless agreed otherwise.
* art. 33: twelve months' notice of denunciation and the persons for whom the Convention keeps producing effects.

## Modelling choices and readings
* Dates use `Law.Date`. "Prazo de N meses a contar de" is `addMonths` (same day N months later, clamped to the last
  day of a shorter month); the act gives no end-of-month convention. A deadline is met on or before that date.
* Durations of residence and insurance are whole months (`Nat`); art. 18 n.º 1 b) "duração de pelo menos um ano
  civil" is read as at least 12 months (the stricter "one whole calendar year" reading is not adopted).
* Values set by Australian or Portuguese law (minimum periods, maximum rate, taper, female age limit, PT retirement
  age) are parameters. Judgments ("trabalhar permanentemente", "empresa associada", "a seu cargo") are `Bool` inputs.
* Art. 17 n.º 1: the division by 300 is integer (floor); the act says nothing about rounding.
* Art. 17 n.º 5 b): the remainder `máximo − prestações portuguesas` is kept as an integer, possibly negative (the
  act sets no floor); the Australian taper is a parameter applied to it.
* Art. 12: priority is art. 13 n.º 1 b) agreement > n.º 4 (public servants) > n.º 5 (ship/aircraft) > n.º 2
  (posting) > n.º 1 (territory). N.º 4 opens "Sem prejuízo do n.º 2"; under n.º 2 a posted public servant subject to
  the posting State's law ends up under the same law, so the order between them only matters in odd cases.

## Findings
* `art1_au_legislation_ref_points_to_portugal`, `art1_au_part3_ref_points_to_portugal`: wrong
  cross-reference. For Australia, art. 1 n.º 1 c) and f) cite art. 2 n.º 1 a) i), and f) cites for
  Part III «no n.º 1, alínea a), subalínea ii), do artigo 2.º». In art. 2 n.º 1, alínea a) is
  Portugal's list (a) i) = Portuguese general/special regimes, a) ii) = Portuguese work-accident
  pensions); Australia's laws are in alínea b). Only the reference is wrong: both
  definitions are given «Em relação à Austrália», and art. 2 n.º 1 b) says which laws are
  Australian. The intended items are b) i) and b) ii) (the superannuation guarantee, which only fits
  Part III); probably a reference copied from a text that lists Australia first.
* Art. 17 n.ºs 1/3 and 5/7 (depends on the reading). A person who receives an Australian benefit
  only by the Convention and moves temporarily into Australia is under n.º 3 (n.ºs 1 and 2
  «continuam a aplicar-se durante um período de 26 semanas a uma pessoa que se desloque
  temporariamente para a Austrália») and also under n.º 5 («a uma pessoa que esteja na Austrália,
  apenas por aplicação da presente Convenção»), which is subject only to n.º 6. If neither rule
  prevails, the two overlap (`art17_n3_n5_overlap`) and their methods give different amounts
  (`art17_methods_differ`); the same happens in a temporary absence (n.º 7 against n.º 1). If n.ºs 3
  and 7 prevail as special rules for temporary stays and absences, only one method applies and the
  defect disappears; no definition encodes that precedence.

## Notes (not findings)
* Art. 16 n.º 1 deems Portuguese periods only "para completar o período mínimo": the total never exceeds the
  minimum (`art16_total_le_required`).
* Art. 16 n.º 4: an Australian resident needs no working-life residence; a non-resident needs 12 months with 6
  continuous (`art16_resident_always_meets_n4`).
* Art. 17 n.º 1: the counted part never exceeds the benefit and is the whole benefit from 300 months
  (`art17_part_le_amount`, `art17_part_full_at_300`, `art17_part_mono`).
* Art. 18 has a cliff at one year: 11 months of Portuguese insurance get no totalization, 12 do
  (`art18_cliff_one_year`); art. 21 requires only four weeks for unemployment benefit.
* Art. 12 n.º 5 binds only the employer and only to the Party "onde reside o empregado": if the crew member resides
  in neither Party no legislation is assigned (`art12_ship_resident_elsewhere_none`). Part III concerns the
  Australian superannuation guarantee (art. 1 f)), an employer charge, which explains the wording.
* Art. 12 four-year cliff and its extension by art. 13 n.º 1 a) (`art12_posting_ends_at_four_years`,
  `art13_extension_keeps_first_party`).
* Art. 1 g)/h) exclude deemed periods (arts. 16, 18 n.º 1) from the basic periods, preventing a loop of
  re-totalization; art. 1 a) excluding the superannuation guarantee from "prestação" is consistent with its inclusion
  in art. 2 n.º 1 b) ii), which serves Part III only.

## Left out
* Art. 1 n.º 1 b), d), e), i), j) and n.º 2 (pure definitions, used as inputs); art. 2 n.º 2 (exclusion of other
  treaties: no decidable condition); art. 13 n.º 2 (scope of agreements: categories or types of work).
-/

namespace Law.Acts.Decreto_11_2002.P007

open Law

/-- The two Parties to the Convention. -/
inductive Party | portugal | australia
  deriving DecidableEq, Repr

/-- The other Party. -/
def Party.other : Party → Party
  | .portugal => .australia
  | .australia => .portugal

/-- "Prazo de k meses a contar de t": same day k months later, clamped to the end of the month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 2 — material scope -/

/-- Source: Decreto 11/2002 [corpo] art. 2 n.º 1 (vigor 1900-01-01). The items (alínea, subalínea) of art. 2
n.º 1: a) i)-iii) are Portugal's legislation, b) i)-ii) Australia's. -/
inductive Art2Item
  | a_i   -- PT general and special regimes
  | a_ii  -- PT work accidents and occupational diseases pensions
  | a_iii -- PT non-contributory regime
  | b_i   -- AU social security law
  | b_ii  -- AU superannuation guarantee
  deriving DecidableEq, Repr

/-- Source: Decreto 11/2002 [corpo] art. 2 n.º 1 a), b) (vigor 1900-01-01). Which Party's laws each item lists. -/
def Art2Item.party : Art2Item → Party
  | .a_i | .a_ii | .a_iii => .portugal
  | .b_i | .b_ii => .australia

/-- Source: Decreto 11/2002 [corpo] art. 2 n.º 1 a) i) (vigor 1900-01-01). Portuguese benefits covered under the
general and special regimes (civil-servant provisions excluded). -/
inductive PTBenefit
  | velhice | invalidez | sobrevivencia | subsidioMorte | complementoDependencia
  | doencaMaternidade | desemprego | funeral | subsidioFamiliarPensionistas
  deriving DecidableEq, Repr

/-- Source: Decreto 11/2002 [corpo] art. 2 n.º 1 a) i) (vigor 1900-01-01). The PT general/special regimes are
covered for the listed benefits, but not their provisions on civil servants or equivalent staff. -/
def ptRegimeCovered (_b : PTBenefit) (civilServantProvision : Bool) : Bool := !civilServantProvision

/-- Source: Decreto 11/2002 [corpo] art. 2 n.º 1 b) i) (vigor 1900-01-01). Australian benefits covered. -/
inductive AUBenefit
  | ageP | disabilitySupport | wifeP | carerPayment | widowP | bereavementAllowance
  | parentingSupplement | doubleOrphanP
  deriving DecidableEq, Repr

/-- Source: Decreto 11/2002 [corpo] art. 2 n.º 3 (vigor 1900-01-01). A law extending existing legislation to new
categories of beneficiaries is covered unless the other Government is notified in writing of an objection within
six months of its publication. `objection = none`: no objection notified. -/
def extensionCovered (publication : Date) (objection : Option Date) : Bool :=
  match objection with
  | none => true
  | some o => decide (addMonths publication 6 < o)

/-! ## Art. 1 — definitions -/

/-- Source: Decreto 11/2002 [corpo] art. 1 n.º 1 c), f) (vigor 1900-01-01). The item of art. 2 n.º 1
that the text cites, as written, for Australia's legislation outside Part III (and for its competent
authority): "n.º 1, alínea a), subalínea i)". -/
def art1_auLegislationRef : Art2Item := .a_i

/-- Source: Decreto 11/2002 [corpo] art. 1 n.º 1 f) (vigor 1900-01-01). The item that the text
cites, as written, for Australia's legislation for Part III: "n.º 1, alínea a), subalínea ii)". -/
def art1_auPart3LegislationRef : Art2Item := .a_ii

/-- Finding: wrong cross-reference. The item cited for Australia's laws is in Portugal's list; they
are in b). -/
theorem art1_au_legislation_ref_points_to_portugal :
    art1_auLegislationRef.party = .portugal ∧ art1_auLegislationRef.party ≠ .australia := by decide

/-- Finding: same wrong cross-reference for Part III (Australia's superannuation guarantee is item
b) ii)). -/
theorem art1_au_part3_ref_points_to_portugal :
    art1_auPart3LegislationRef.party = .portugal ∧ Art2Item.b_ii.party = .australia := by decide

/-- Source: Decreto 11/2002 [corpo] art. 1 n.º 1 a) (vigor 1900-01-01). For Australia a "prestação" excludes any
payment or right under the superannuation guarantee legislation. -/
def isAUPrestacao (underSuperannuationGuarantee : Bool) : Bool := !underSuperannuationGuarantee

/-- Facts about a woman for the definition of widow. -/
structure WidowFacts where
  deJureWidow : Bool
  /-- PT: judicially separated or divorced with a right to maintenance. -/
  separatedWithMaintenance : Bool
  /-- PT: person covered by art. 2020.º n.º 1 of the Civil Code (input). -/
  civilCode2020 : Bool
  /-- AU: months as member of a couple immediately before the partner's death. -/
  coupleMonthsBeforeDeath : Nat
  /-- AU: wholly or partly dependent on the partner. -/
  dependent : Bool
  /-- Has a spouse or partner now. -/
  hasPartner : Bool

/-- Source: Decreto 11/2002 [corpo] art. 1 n.º 1 k) (vigor 1900-01-01). "Viúva": for Portugal a de jure widow, a
separated/divorced woman with maintenance, or a person under art. 2020.º n.º 1 CC; for Australia a de jure widow,
or a woman member of a couple for the three years immediately before the death and dependent; in both cases not a
woman who has a spouse or partner. -/
def isWidow (p : Party) (w : WidowFacts) : Bool :=
  !w.hasPartner &&
  match p with
  | .portugal => w.deJureWidow || w.separatedWithMaintenance || w.civilCode2020
  | .australia => w.deJureWidow || (decide (36 ≤ w.coupleMonthsBeforeDeath) && w.dependent)

/-! ## Arts. 12-13 — applicable legislation -/

/-- Where the activity is carried out. -/
inductive Workplace
  | territory (p : Party)
  | shipOrAircraftIntl
  deriving DecidableEq, Repr

/-- Facts about one employee's activity for Part III. -/
structure Employment where
  workplace : Workplace
  /-- Party of residence, `none` = neither. -/
  residence : Option Party
  /-- n.º 4 a): in the Portuguese public administration, posted to Australia. -/
  ptPublicServantPostedToAU : Bool
  /-- n.º 4 b): in the Australian Government service, posted to Portugal. -/
  auGovPostedToPT : Bool
  /-- n.º 2 a): the Party whose legislation the employee was subject to, if any. -/
  firstParty : Option Party
  /-- n.º 2 b): sent by an employer subject to the first Party's legislation. -/
  sentByFirstPartyEmployer : Bool
  /-- n.º 2 c), n.º 3: working for that employer or an associated company. -/
  forEmployerOrAssociate : Bool
  /-- n.º 2 d): date of sending. -/
  sentOn : Date
  /-- n.º 2 e): working permanently in the second Party. -/
  permanent : Bool
  /-- art. 13 n.º 1 a): months by which the competent authorities extended the four years (0 = none). -/
  agreedExtensionMonths : Nat
  /-- art. 13 n.º 1 b): Party whose legislation an agreement determined, if any. -/
  agreedParty : Option Party

/-- Source: Decreto 11/2002 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Posting rule: subject to the first Party's
legislation, sent by its employer to the other Party, working there for it or an associate, four years not elapsed
since the sending, not permanently. Source: Decreto 11/2002 [corpo] art. 13 n.º 1 a) (vigor 1900-01-01). The four
years may be extended by written agreement of the competent authorities. -/
def postingApplies (e : Employment) (today : Date) : Option Party :=
  match e.firstParty, e.workplace with
  | some f, .territory w =>
      if w = f.other ∧ e.sentByFirstPartyEmployer ∧ e.forEmployerOrAssociate ∧
          today < addMonths e.sentOn (48 + e.agreedExtensionMonths) ∧ e.permanent = false
      then some f else none
  | _, _ => none

/-- Source: Decreto 11/2002 [corpo] art. 12 n.ºs 1, 2, 4, 5 (vigor 1900-01-01). Legislation applicable to the
activity: an art. 13 n.º 1 b) agreement first (Source: Decreto 11/2002 [corpo] art. 13 n.º 1 b) (vigor 1900-01-01)),
then posted public servants (n.º 4), ship/aircraft crews by the employee's residence (n.º 5, employer only), posting
(n.º 2), else the Party where the activity is carried out (n.º 1). `none`: no Party assigned. -/
def applicableLegislation (e : Employment) (today : Date) : Option Party :=
  match e.agreedParty with
  | some p => some p
  | none =>
    if e.ptPublicServantPostedToAU ∧ e.workplace = .territory .australia then some .portugal
    else if e.auGovPostedToPT ∧ e.workplace = .territory .portugal then some .australia
    else match e.workplace with
      | .shipOrAircraftIntl => e.residence
      | .territory w =>
        match postingApplies e today with
        | some f => some f
        | none => some w

/-- A sample posted worker: Portugal → Australia, sent 2010-03-01. -/
def samplePosted (ext : Nat) : Employment :=
  { workplace := .territory .australia, residence := some .portugal, ptPublicServantPostedToAU := false,
    auGovPostedToPT := false, firstParty := some .portugal, sentByFirstPartyEmployer := true,
    forEmployerOrAssociate := true, sentOn := ⟨2010, 3, 1⟩, permanent := false,
    agreedExtensionMonths := ext, agreedParty := none }

/-- Four-year cliff: the day before four years the posted worker stays under Portuguese law; on the fourth
anniversary Australian law applies. -/
theorem art12_posting_ends_at_four_years :
    applicableLegislation (samplePosted 0) ⟨2014, 2, 28⟩ = some .portugal ∧
    applicableLegislation (samplePosted 0) ⟨2014, 3, 1⟩ = some .australia := by decide

/-- Art. 13 n.º 1 a): a 12-month extension keeps the first Party's legislation past four years. -/
theorem art13_extension_keeps_first_party :
    applicableLegislation (samplePosted 12) ⟨2014, 3, 1⟩ = some .portugal ∧
    applicableLegislation (samplePosted 12) ⟨2015, 3, 1⟩ = some .australia := by decide

/-- Art. 12 n.º 5: a crew member residing in neither Party gets no legislation assigned. -/
theorem art12_ship_resident_elsewhere_none (e : Employment) (t : Date)
    (h1 : e.agreedParty = none) (h2 : e.workplace = .shipOrAircraftIntl) (h3 : e.residence = none) :
    applicableLegislation e t = none := by
  simp [applicableLegislation, h1, h2, h3]

/-- Outside ships/aircraft, a Party is always assigned. -/
theorem art12_territory_always_assigned (e : Employment) (t : Date) (p : Party)
    (h : e.workplace = .territory p) : (applicableLegislation e t).isSome := by
  unfold applicableLegislation
  rw [h]
  cases e.agreedParty with
  | some q => rfl
  | none =>
    simp only
    split
    · rfl
    · split
      · rfl
      · cases postingApplies e t <;> rfl

/-! ## Art. 16 — totalization for Australia -/

/-- Inputs of an Australian claim under art. 16 (months). -/
structure AUClaim where
  /-- Period as Australian resident. -/
  auResidence : Nat
  /-- Period required by Australian law for the benefit (parameter). -/
  required : Nat
  /-- Period of working-life residence in Australia (art. 1 g)). -/
  workingLifeResidence : Nat
  /-- Longest continuous stretch of that working-life residence. -/
  workingLifeContinuous : Nat
  /-- The claimant is an Australian resident. -/
  isAUResident : Bool
  /-- Portuguese insurance period (art. 1 h)). -/
  ptInsurance : Nat
  /-- Months in which AU residence and PT insurance coincide (n.º 3). -/
  overlap : Nat
  /-- The PT period has been or can be used to acquire a Portuguese benefit. -/
  ptUsableForPT : Bool

/-- Source: Decreto 11/2002 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Working-life residence for n.º 1 b): none
for an Australian resident; otherwise 12 months, of which at least 6 continuous. -/
def workingLifeOK (c : AUClaim) : Bool :=
  c.isAUResident || (decide (12 ≤ c.workingLifeResidence) && decide (6 ≤ c.workingLifeContinuous))

/-- Source: Decreto 11/2002 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Totalization is triggered when AU residence
is below the requirement, the working-life residence condition holds and there is a PT insurance period. -/
def totalizationApplies (c : AUClaim) : Bool :=
  decide (c.auResidence < c.required) && workingLifeOK c && decide (0 < c.ptInsurance)

/-- Source: Decreto 11/2002 [corpo] art. 16 n.ºs 1, 3 (vigor 1900-01-01). Months of PT insurance deemed AU
residence: only if usable for a PT benefit, only to complete the minimum, coinciding months counted once (as AU
residence). -/
def deemedAUResidence (c : AUClaim) : Nat :=
  if totalizationApplies c ∧ c.ptUsableForPT then min (c.ptInsurance - c.overlap) (c.required - c.auResidence)
  else 0

/-- Source: Decreto 11/2002 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Continuity: if the AU continuous residence is
below the continuous minimum and the PT periods (in several stretches) total at least that minimum, their total
counts as one continuous period. Returns the continuous period credited from the PT segments. -/
def ptContinuousCredit (auContinuous minContinuous : Nat) (ptSegments : List Nat) : Nat :=
  let total := ptSegments.foldl (· + ·) 0
  if auContinuous < minContinuous ∧ 2 ≤ ptSegments.length ∧ minContinuous ≤ total then total
  else ptSegments.foldl max 0

/-- Totalization never takes a claimant beyond the minimum period. -/
theorem art16_total_le_required (c : AUClaim) (h : c.auResidence < c.required) :
    c.auResidence + deemedAUResidence c ≤ c.required := by
  unfold deemedAUResidence; split <;> omega

/-- An Australian resident always meets n.º 4. -/
theorem art16_resident_always_meets_n4 (c : AUClaim) (h : c.isAUResident = true) : workingLifeOK c = true := by
  simp [workingLifeOK, h]

/-! ## Art. 17 — calculation of Australian benefits -/

/-- Source: Decreto 11/2002 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Part of the Portuguese benefit (under art. 2
n.º 1 a) i) or ii)) counted as income: full months of residence in Australia (at most 300) × amount / 300. -/
def countedPTIncome (monthsInAU : Nat) (ptAmount : Cents) : Cents :=
  (min monthsInAU 300 : Nat) * ptAmount / 300

/-- Source: Decreto 11/2002 [corpo] art. 17 n.ºs 1-3 (vigor 1900-01-01). The special income test applies to a
person outside Australia, or temporarily in Australia for at most 26 weeks, and only while the Australian benefit
is paid at a proportional rate. -/
def specialIncomeTestApplies (outsideAU : Bool) (weeksTemporarilyInAU : Option Nat) (proportional : Bool) : Bool :=
  proportional &&
  (outsideAU || match weeksTemporarilyInAU with | some w => decide (w ≤ 26) | none => false)

/-- Source: Decreto 11/2002 [corpo] art. 17 n.º 4 (vigor 1900-01-01). For a resident of Portugal, Australia
disregards PT non-contributory benefits (art. 2 n.º 1 a) iii)) and the non-contributory minimum-pension top-up. -/
def ptIncomeForResidentOfPT (contributoryPT nonContributoryPT minimumTopUp : Cents) : Cents :=
  let _ := nonContributoryPT; let _ := minimumTopUp
  contributoryPT

/-- Source: Decreto 11/2002 [corpo] art. 17 n.ºs 5, 7 (vigor 1900-01-01). The deduction method applies to a person
in Australia paid only by the Convention, or temporarily absent for at most 26 weeks. -/
def deductionMethodApplies (inAU onlyByConvention : Bool) (weeksTemporarilyAbsent : Option Nat) : Bool :=
  onlyByConvention &&
  (inAU || match weeksTemporarilyAbsent with | some w => decide (w ≤ 26) | none => false)

/-- Source: Decreto 11/2002 [corpo] art. 17 n.º 6 (vigor 1900-01-01). When a member of a couple or the couple has
PT benefits, each member is deemed to receive half of the total. -/
def ptBenefitShare (coupleTotal : Cents) : Cents := coupleTotal / 2

/-- Source: Decreto 11/2002 [corpo] art. 17 n.º 5 (vigor 1900-01-01). Deduction method: (a) income assessed under
AU law without the PT benefits; (b) PT benefits deducted from the AU maximum; (c) the AU taper (parameter) applied to
the remainder with income (a). -/
def deductionMethodAmount (taper : Cents → Cents → Cents) (auMax ptReceived incomeExclPT : Cents) : Cents :=
  taper (auMax - ptReceived) incomeExclPT

/-- Source: Decreto 11/2002 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Special income test method: AU law (taper)
applied to the full maximum, with only the counted part of the PT benefit as income. -/
def specialTestAmount (taper : Cents → Cents → Cents) (auMax otherIncome ptAmount : Cents) (months : Nat) : Cents :=
  taper auMax (otherIncome + countedPTIncome months ptAmount)

theorem art17_part_le_amount (n : Nat) (a : Cents) (ha : 0 ≤ a) : countedPTIncome n a ≤ a := by
  unfold countedPTIncome
  have hm : ((min n 300 : Nat) : Int) ≤ 300 := by omega
  have : ((min n 300 : Nat) : Int) * a ≤ 300 * a := Int.mul_le_mul_of_nonneg_right hm ha
  have h2 := Int.ediv_le_ediv (c := 300) (by decide) this
  rwa [Int.mul_ediv_cancel_left a (by decide)] at h2

theorem art17_part_full_at_300 (n : Nat) (a : Cents) (h : 300 ≤ n) : countedPTIncome n a = a := by
  unfold countedPTIncome
  rw [Nat.min_eq_right h]
  exact Int.mul_ediv_cancel_left a (by decide)

theorem art17_part_mono (n m : Nat) (a : Cents) (ha : 0 ≤ a) (h : n ≤ m) :
    countedPTIncome n a ≤ countedPTIncome m a := by
  unfold countedPTIncome
  have hm : ((min n 300 : Nat) : Int) ≤ ((min m 300 : Nat) : Int) := by omega
  exact Int.ediv_le_ediv (by decide) (Int.mul_le_mul_of_nonneg_right hm ha)

/-- Finding (depends on the reading): a proportional-rate Convention beneficiary temporarily in
Australia (10 weeks) falls under both n.º 3 (n.º 1 continues) and n.º 5 (in Australia, paid only by
the Convention). If n.º 3 prevails as the special rule, there is no conflict. -/
theorem art17_n3_n5_overlap :
    specialIncomeTestApplies false (some 10) true = true ∧ deductionMethodApplies true true none = true := by
  decide

/-- Finding (depends on the reading, as above): the two methods give different amounts (identity
taper `max − income`, AU max 1000 €, PT benefit 600 €, 120 months in Australia, no other income). -/
theorem art17_methods_differ :
    let taper : Cents → Cents → Cents := fun base inc => base - inc
    specialTestAmount taper 100000 0 60000 120 ≠ deductionMethodAmount taper 100000 60000 0 := by decide

/-! ## Art. 18 — totalization for Portugal -/

/-- Source: Decreto 11/2002 [corpo] art. 18 n.º 1 (vigor 1900-01-01). When the PT insurance periods are below the
requirement and last at least one civil year (12 months), non-overlapping AU working-life residence counts as PT
insurance. Returns the total period credited for PT purposes. -/
def ptTotalizedPeriod (ptMonths required auWorkingLife overlapping : Nat) : Nat :=
  if ptMonths < required ∧ 12 ≤ ptMonths then ptMonths + (auWorkingLife - overlapping) else ptMonths

/-- Source: Decreto 11/2002 [corpo] art. 18 n.º 2 (vigor 1900-01-01). For this article the female upper age limit
of AU working-life residence is raised to the PT female retirement age for the old-age pension (both parameters);
"elevado" — never lowered. -/
def femaleWorkingLifeAgeLimit (auLimit ptRetirementAge : Nat) : Nat := max auLimit ptRetirementAge

theorem art18_cliff_one_year (req au : Nat) (hreq : 12 < req) (hau : 0 < au) :
    ptTotalizedPeriod 11 req au 0 = 11 ∧ ptTotalizedPeriod 12 req au 0 = 12 + au := by
  unfold ptTotalizedPeriod; constructor <;> split <;> omega

/-! ## Art. 21 — unemployment -/

/-- Source: Decreto 11/2002 [corpo] art. 21 (vigor 1900-01-01). With at least four weeks of PT contributions after
the last arrival in Portugal, AU working-life residence periods in employment or with job-search allowance count
for PT unemployment benefit, if not overlapping. Returns the period (weeks) credited. -/
def unemploymentCredit (ptWeeksSinceArrival auQualifyingWeeks overlapping : Nat) : Nat :=
  if 4 ≤ ptWeeksSinceArrival then ptWeeksSinceArrival + (auQualifyingWeeks - overlapping)
  else ptWeeksSinceArrival

/-! ## Art. 26 — payment of benefits -/

/-- Source: Decreto 11/2002 [corpo] art. 26 n.º 2 (vigor 1900-01-01). The restricting Party must inform the other
within one calendar month of imposing the restrictions and adopt the measures within three months; failing either,
the other Party may treat it as a substantial breach justifying termination or suspension. -/
def mayTreatAsBreach (imposed : Date) (informed measures : Option Date) : Bool :=
  let late (d : Option Date) (k : Nat) := match d with
    | none => true
    | some x => decide (addMonths imposed k < x)
  late informed 1 || late measures 3

/-- Source: Decreto 11/2002 [corpo] art. 26 n.º 1 (vigor 1900-01-01). The measures take effect retroactively to the
date the restrictions were imposed. -/
def measuresEffectiveFrom (imposed _adopted : Date) : Date := imposed

/-- Source: Decreto 11/2002 [corpo] art. 26 n.º 3 (vigor 1900-01-01). A Convention benefit paid outside the paying
Party's territory is paid without deduction of administrative fees and charges. -/
def amountPaidAbroad (gross _fees : Cents) : Cents := gross

/-! ## Art. 30 — review -/

/-- Source: Decreto 11/2002 [corpo] art. 30 (vigor 1900-01-01). Latest date of the review meeting: six months after
the request. -/
def reviewMeetingDeadline (request : Date) : Date := addMonths request 6

/-- Source: Decreto 11/2002 [corpo] art. 30 (vigor 1900-01-01). Venue: the territory of the Party to which the
request was made, unless the Parties agree otherwise. -/
def reviewMeetingVenue (requested : Party) (agreed : Option Party) : Party := agreed.getD requested

/-! ## Art. 33 — termination -/

/-- Source: Decreto 11/2002 [corpo] art. 33 n.º 1 (vigor 1900-01-01). After a denunciation notice is received
through diplomatic channels the Convention stays in force until 12 months from receipt expire. -/
def inForce (noticeReceived : Option Date) (d : Date) : Bool :=
  match noticeReceived with
  | none => true
  | some n => decide (d < addMonths n 12)

/-- Situation of a person when the Convention ends. -/
structure EndSituation where
  receivingBenefits : Bool
  /-- Claimed and acquired a right before the end date, under this Convention or the 1991 one. -/
  claimedAndAcquiredBefore : Bool
  /-- Immediately before the end, subject only to one Party's law by art. 12 n.º 2 or n.º 4. -/
  underArt12n2or4 : Bool
  /-- Still meets the criteria of that paragraph. -/
  stillMeetsCriteria : Bool

/-- Source: Decreto 11/2002 [corpo] art. 33 n.º 2 (vigor 1900-01-01). After termination the Convention keeps
producing effects for persons receiving benefits, persons who claimed and acquired rights before, and posted
workers / public servants under art. 12 n.º 2 or 4 while they keep meeting its criteria. -/
def continuesToApply (s : EndSituation) : Bool :=
  s.receivingBenefits || s.claimedAndAcquiredBefore || (s.underArt12n2or4 && s.stillMeetsCriteria)

example : inForce (some ⟨2025, 1, 15⟩) ⟨2026, 1, 14⟩ = true ∧ inForce (some ⟨2025, 1, 15⟩) ⟨2026, 1, 15⟩ = false := by
  decide

end Law.Acts.Decreto_11_2002.P007
