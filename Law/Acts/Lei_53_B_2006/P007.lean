import Law.Common

/-!
# Lei n.º 53-B/2006 (indexante dos apoios sociais, IAS), batch 007

## Articles formalized
Art. 2 (scope of the IAS as referential), art. 3 (IAS for 2007), art. 5 (IAS update rule and rounding),
art. 6 (pension update by bracket, the no-overtaking floor of n.º 5, scope of n.º 1, 7, 8), art. 7-A (safeguard
clause: no nominal decrease; a negative IAS update keeps the previous IAS), art. 8 (IAS replaces RMMG / pensão social
as referential), art. 10 (freeze of pensions above 12 × IAS under DL 329/93 and DL 35/2002), art. 11 (extraordinary
increase of January 2008 and the portaria deadline), art. 12 (five-yearly reassessment years).

Triaged: art. 1 (object), art. 7 (the coefficients are in the annex, which the DB gives only as
"ver documento original").

## Modelling choices and readings
* Inputs `g` (average real GDP growth, art. 4 n.º 1 a)) and `i` (IPC without housing, art. 4 n.º 1 b)) are `Rate`s in
  milli-percent (1 % = 1000). Art. 4 is outside this batch; its indicators are inputs here.
* Update rates are kept exact in `FineRate` units of 1/40 milli-percent (1 % = 40 000), so that 20 % of `g` (art. 5)
  and 12,5 % of `g` (art. 6 n.º 3 a)) are both integers. "A taxa de crescimento real do PIB" in the alíneas is read as the
  same average `g` that selects the alínea.
* Art. 5 n.º 2 "arredondadas até à primeira casa decimal": rounded to the nearest 0,1 percentage point, halves upwards.
  Art. 6 n.º 2 applies "a regra prevista no n.º 1 do artigo 5.º"; we read the rounded rate as the one that rule yields.
  The rates of art. 6 n.º 3 and 4 are not rounded (the text gives no rounding for them).
* Pension brackets: n.º 2 "igual ou inferior a duas vezes", n.º 3 "entre duas vezes e seis vezes" (read as (2, 6]),
  n.º 4 "superior a seis vezes". Increases are exact, in units of 1/4 000 000 cent (cents × FineRate).
* Art. 6 n.º 5 (literal reading A): the floor for a n.º 3 pension is the n.º 2 rate applied to 2 × IAS, and the floor for
  a n.º 4 pension is the n.º 3 rate applied to 6 × IAS ("valor máximo de actualização resultante das regras previstas
  no n.º 3"), not counting the n.º 5 floor itself. Reading B counts the floor that n.º 3 pensions get under n.º 5.
* Art. 7-A n.º 1 is applied as a lower bound of zero on every increase computed under art. 6.
* Art. 10: frozen iff the pension exceeds 12 × IAS; updates resume when 12 × IAS is no longer below it. The case
  "ultrapassado" (strictly) vs. equal is left at the article's own threshold ("superior a"); harmless.
* Art. 11 n.º 1: the extra increase is 2/14 of the normal increase, so the January 2008 increase is 16/14 = 8/7 of it;
  amounts are kept in sevenths. Rate inputs are assumed above -100 % only where a theorem needs it.

## Findings
* Art. 6 n.º 5: depends on the reading. The increase of n.º 4 pensions cannot be lower than the
  «valor máximo de actualização resultante das regras previstas» in n.º 3, and the act does not say
  if that maximum includes the floor that n.º 5 itself gives to n.º 3 pensions:
  - reading A, it does not: at the 6 × IAS boundary the order of two pensions can reverse. A n.º 3
    pension can receive the n.º 2 floor (2 × IAS × n.º 2 rate) while a slightly larger n.º 4 pension
    receives only 6 × IAS × n.º 3 rate, which is smaller when the n.º 2 rate exceeds three times the
    n.º 3 rate (e.g. GDP < 2 % and IPC below 0,75 %). `art6_n5_rank_reversal` (IPC 0,6 %, GDP 1 %,
    IAS 1000 €: a 6000 € pension ends at 6012 €, a 6001 € pension at 6007 €);
  - reading B, it does: no reversal in the same case (`art6_n5_readingB_no_reversal`). An argument
    for it, not in the text: if the purpose of n.º 5 is to keep the increases in order at the
    brackets, this reading serves it.

## Notes
* Art. 12 n.º 1 says the pension update methodology is "prevista no artigo 5.º"; the pension rules are in art. 6 (which
  uses art. 5 n.º 1 for the lowest bracket). Harmless cross-reference slip: the reassessment duty is the same.
* Art. 3 and art. 11 are spent rules (2007 and January 2008); they are formalized as stated.
* The pension rates satisfy n.º 2 ≥ n.º 3 ≥ n.º 4 for every `g`, `i` (`art6_rates_ordered`); the IAS update has a
  cliff of exactly 0,5 p.p. at 2 % GDP growth (`art5_cliff_at_2pct`) and none at 3 %.

## Left out
Art. 6 n.º 9, art. 5 n.º 3 (the update is published by portaria: organisational); art. 6 n.º 7 minimum pension
values (they depend on the annex coefficients, missing from the DB).
-/

namespace Law.Acts.Lei_53_B_2006.P007

open Law

/-- Update rates in units of 1/40 milli-percent (1 % = 40 000). -/
abbrev FineRate := Int

/-- Milli-percent → FineRate. -/
def fine (r : Rate) : FineRate := 40 * r

/-! ### Art. 2 and art. 8: scope of the IAS -/

/-- The administration granting the support or charging the revenue (art. 2 n.º 1). -/
inductive Administration | central | autonomousRegion | localAuthority | other
  deriving DecidableEq, Repr

/-- The counterparty of the support or revenue (art. 2 n.º 2). -/
inductive Counterparty | privatePerson | publicBusinessEntity | otherPublicEntity
  deriving DecidableEq, Repr

/-- Source: Lei 53-B/2006 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The IAS is the determining referential for a
support, expense or revenue of the central State, autonomous regions or local authorities provided in legislative or
regulatory acts (n.º 2: with private persons or public business entities), unless n.º 3 (own competences of
regions/local authorities with another indexation rule) or n.º 4 (another indexation fixed by law) applies. -/
def iasIsReferential (adm : Administration) (cp : Counterparty) (inLegalAct : Bool)
    (ownCompetenceOtherRule : Bool) (otherIndexationByLaw : Bool) : Bool :=
  let admOk := adm == .central || adm == .autonomousRegion || adm == .localAuthority
  let cpOk := cp == .privatePerson || cp == .publicBusinessEntity
  let n3 := ownCompetenceOtherRule && (adm == .autonomousRegion || adm == .localAuthority)
  admOk && cpOk && inLegalAct && !n3 && !otherIndexationByLaw

/-- Former referentials. -/
inductive Referential | rmmg | pensaoSocial | ias | other
  deriving DecidableEq, Repr

/-- Source: Lei 53-B/2006 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The IAS replaces the RMMG as referential within the
scope of art. 2 n.º 1, and (n.º 2) the pensão social for social benefits, when applicable. -/
def newReferential (r : Referential) (inArt2Scope : Bool) (socialBenefitApplicable : Bool) : Referential :=
  match r with
  | .rmmg => if inArt2Scope then .ias else .rmmg
  | .pensaoSocial => if socialBenefitApplicable then .ias else .pensaoSocial
  | x => x

/-! ### Art. 3: IAS for 2007 -/

/-- Source: Lei 53-B/2006 [decreto] art. 3 (vigor 1900-01-01). IAS for 2007 = RMMG in force in 2006 updated by the IPC
without housing (12-month average available on 30 November 2006); exact, in units of 1/100 000 cent. -/
def ias2007Exact (rmmg2006 : Cents) (ipc : Rate) : Int := rmmg2006 * (100000 + ipc)

/-! ### Art. 5: IAS update -/

/-- Source: Lei 53-B/2006 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Unrounded IAS update rate: a) g ≥ 3 %: IPC + 20 % of g;
b) 2 % ≤ g < 3 %: same, at least IPC + 0,5 p.p.; c) g < 2 %: IPC. -/
def iasRateRaw (g i : Rate) : FineRate :=
  if g ≥ 3000 then fine i + 8 * g
  else if g ≥ 2000 then max (fine i + 8 * g) (fine i + 20000)
  else fine i

/-- Source: Lei 53-B/2006 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Rounding to the first decimal place of a percentage
(0,1 % = 4000 FineRate units), halves upwards. -/
def round1dec (r : FineRate) : FineRate := ((r + 2000) / 4000) * 4000

/-- Source: Lei 53-B/2006 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The rounded IAS update rate. -/
def iasRate (g i : Rate) : FineRate := round1dec (iasRateRaw g i)

/-- Source: Lei 53-B/2006 [decreto] art. 7-A n.º 2 (vigor 2021-02-26). New IAS (exact, units of 1/4 000 000 cent): a negative
update keeps the previous IAS. -/
def newIAS (ias : Cents) (g i : Rate) : Int :=
  let r := iasRate g i
  if r < 0 then ias * 4000000 else ias * 4000000 + ias * r

theorem iasRate_mono_g (i g₁ g₂ : Rate) (h : g₁ ≤ g₂) : iasRate g₁ i ≤ iasRate g₂ i := by
  unfold iasRate round1dec iasRateRaw fine
  simp only [FineRate, Rate] at *
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- The 2 % cliff: crossing from 1,999 % to 2 % GDP growth adds exactly 0,5 p.p. to the IAS update. -/
theorem art5_cliff_at_2pct (i : Rate) : iasRate 2000 i = iasRate 1999 i + 20000 := by
  unfold iasRate round1dec iasRateRaw fine
  simp only [FineRate, Rate] at *
  simp
  omega

/-- No cliff at 3 %: alínea b) at 2,999 % and alínea a) at 3 % differ by at most one rounding step. -/
theorem art5_no_jump_at_3pct (i : Rate) : iasRate 3000 i - iasRate 2999 i ≤ 4000 := by
  unfold iasRate round1dec iasRateRaw fine
  simp only [FineRate, Rate] at *
  simp
  omega

theorem newIAS_never_decreases (ias : Cents) (g i : Rate) (h : 0 ≤ ias) : ias * 4000000 ≤ newIAS ias g i := by
  have hm : 0 ≤ iasRate g i → 0 ≤ ias * iasRate g i := fun h' => Int.mul_nonneg h h'
  unfold newIAS
  simp only [FineRate, Cents] at *
  split <;> omega

/-! ### Art. 6: pension update -/

/-- Pension brackets of art. 6 n.º 2–4. -/
inductive Bracket | upTo2 | from2to6 | above6
  deriving DecidableEq, Repr

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 2 (vigor 2024-11-01). Bracket by pension value relative to the IAS:
≤ 2 × IAS (n.º 2), between 2 and 6 × IAS (n.º 3), above 6 × IAS (n.º 4). -/
def bracket (p ias : Cents) : Bracket :=
  if p ≤ 2 * ias then .upTo2 else if p ≤ 6 * ias then .from2to6 else .above6

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 2 (vigor 2024-11-01). Rate for pensions ≤ 2 × IAS: the rule of art. 5 n.º 1
(rounded as in art. 5 n.º 2). -/
def rate2 (g i : Rate) : FineRate := iasRate g i

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 3 (vigor 2024-11-01). Rate for pensions between 2 and 6 × IAS: a) IPC + 12,5 %
of g; b) IPC; c) IPC − 0,5 p.p. -/
def rate3 (g i : Rate) : FineRate :=
  if g ≥ 3000 then fine i + 5 * g else if g ≥ 2000 then fine i else fine i - 20000

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 4 (vigor 2024-11-01). Rate for pensions above 6 × IAS: a) IPC; b) IPC − 0,25 p.p.;
c) IPC − 0,75 p.p. -/
def rate4 (g i : Rate) : FineRate :=
  if g ≥ 3000 then fine i else if g ≥ 2000 then fine i - 10000 else fine i - 30000

/-- Lower pensions never get a lower rate than higher ones. -/
theorem art6_rates_ordered (g i : Rate) : rate3 g i ≤ rate2 g i ∧ rate4 g i ≤ rate3 g i := by
  unfold rate2 rate3 rate4 iasRate round1dec iasRateRaw fine
  simp only [FineRate, Rate] at *
  constructor <;> split <;> (try split) <;> omega

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 5 (vigor 2024-11-01). Floor (reading A, literal): a n.º 3 pension gets at least
the n.º 2 rate on 2 × IAS; a n.º 4 pension at least the n.º 3 rate on 6 × IAS. Units: cents × FineRate. -/
def floorA (b : Bracket) (ias : Cents) (g i : Rate) : Int :=
  match b with
  | .upTo2 => 0
  | .from2to6 => 2 * ias * rate2 g i
  | .above6 => 6 * ias * rate3 g i

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 5 (vigor 2024-11-01). Floor (reading B): for n.º 4 pensions, the maximum
increase actually resulting for n.º 3 pensions, counting their own n.º 5 floor. -/
def floorB (b : Bracket) (ias : Cents) (g i : Rate) : Int :=
  match b with
  | .upTo2 => 0
  | .from2to6 => 2 * ias * rate2 g i
  | .above6 => max (6 * ias * rate3 g i) (2 * ias * rate2 g i)

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 2 (vigor 2024-11-01). Bracket rate. -/
def bracketRate (b : Bracket) (g i : Rate) : FineRate :=
  match b with
  | .upTo2 => rate2 g i
  | .from2to6 => rate3 g i
  | .above6 => rate4 g i

/-- Source: Lei 53-B/2006 [decreto] art. 7-A n.º 1 (vigor 2021-02-26). Pension increase (units cents × FineRate): the
bracket rate, raised to the n.º 5 floor, never negative (no nominal decrease). `readingB` selects the n.º 5 reading. -/
def pensionIncrease (readingB : Bool) (p ias : Cents) (g i : Rate) : Int :=
  let b := bracket p ias
  let fl := if readingB then floorB b ias g i else floorA b ias g i
  max 0 (max (p * bracketRate b g i) fl)

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 1 (vigor 2024-11-01). Pensions are updated every year from the year after
their attribution, with effects from 1 January. -/
def updateApplies (attributionYear year : Nat) : Bool := attributionYear < year

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 1 (vigor 2024-11-01). Effective date of the annual update. -/
def updateEffective (year : Nat) : Date := ⟨year, 1, 1⟩

/-- Source: Lei 53-B/2006 [decreto] art. 10 (vigor 1900-01-01). Pensions under DL 329/93 or DL 35/2002 art. 13 n.º 1 a) above
12 × IAS are not updated until the limit overtakes them. -/
def art10Frozen (coveredRegime : Bool) (p ias : Cents) : Bool := coveredRegime && decide (p > 12 * ias)

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 7 (vigor 2024-11-01). Updated pension (units of 1/4 000 000 cent), or `none`
when the rules do not apply (Banco de Angola fund, railway and STCP special regimes), when the pension was attributed in the
same year (n.º 1), and unchanged when frozen under art. 10. -/
def updatedPension (readingB excludedRegime art10Regime : Bool) (attributionYear year : Nat)
    (p ias : Cents) (g i : Rate) : Option Int :=
  if excludedRegime || !updateApplies attributionYear year then none
  else if art10Frozen art10Regime p ias then some (p * 4000000)
  else some (p * 4000000 + pensionIncrease readingB p ias g i)

/-- Source: Lei 53-B/2006 [decreto] art. 6 n.º 8 (vigor 2024-11-01). A survivor pension is its calculation percentage
(milli-percent) of the updated invalidity/old-age pension it is based on. -/
def survivorPension (pct : Rate) (updatedBase : Int) : Int := updatedBase * pct

/-- Art. 7-A n.º 1: no update ever lowers a pension's nominal value. -/
theorem pension_never_decreases (rb ex a10 : Bool) (ay y : Nat) (p ias : Cents) (g i : Rate) (v : Int)
    (h : updatedPension rb ex a10 ay y p ias g i = some v) : p * 4000000 ≤ v := by
  unfold updatedPension at h
  split at h
  · cases h
  · split at h
    · cases h; exact Int.le_refl _
    · cases h
      have : 0 ≤ pensionIncrease rb p ias g i := Int.le_max_left _ _
      simp only [Cents] at *
      omega

/-- Finding that depends on the reading: rank reversal at 6 × IAS under reading A of art. 6 n.º 5.
IAS 1000 €, IPC 0,6 %, GDP 1 %: a 6000 € pension (n.º 3) ends at 6012 €, a 6001 € pension (n.º 4) at
6007 €. -/
theorem art6_n5_rank_reversal :
    updatedPension false false false 2020 2021 600000 100000 1000 600 = some (601200 * 4000000) ∧
    updatedPension false false false 2020 2021 600100 100000 1000 600 = some (600700 * 4000000) := by
  decide

/-- Under reading B of art. 6 n.º 5 the same two pensions keep their order. -/
theorem art6_n5_readingB_no_reversal :
    updatedPension true false false 2020 2021 600000 100000 1000 600 = some (601200 * 4000000) ∧
    updatedPension true false false 2020 2021 600100 100000 1000 600 = some (601300 * 4000000) := by
  decide

/-! ### Art. 11: extraordinary increase of January 2008 -/

/-- Source: Lei 53-B/2006 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Increase in January 2008 = normal increase + 2/14 of it;
returned in sevenths of the input unit (8/7 in January 2008, 7/7 otherwise). -/
def increaseSevenths (year month : Nat) (normalIncrease : Int) : Int :=
  if year = 2008 ∧ month = 1 then 8 * normalIncrease else 7 * normalIncrease

/-- Source: Lei 53-B/2006 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The portaria with the new indexation must be published
by 31 December 2007. -/
def art11PortariaOnTime (published : Date) : Bool := decide (published ≤ ⟨2007, 12, 31⟩)

/-! ### Art. 12: reassessment -/

/-- Source: Lei 53-B/2006 [decreto] art. 12 n.º 1 (vigor 1900-01-01). The update criteria are reassessed every five years,
the first time in 2012 (n.º 2). -/
def isReassessmentYear (y : Nat) : Bool := 2012 ≤ y && (y - 2012) % 5 == 0

end Law.Acts.Lei_53_B_2006.P007
