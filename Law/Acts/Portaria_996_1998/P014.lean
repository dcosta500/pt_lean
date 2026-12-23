import Law.Common

/-!
# Portaria 996/1998 — Tabela de emolumentos do notariado, arts. 18, 20, 22

## Validity
DL 322-A/2001 [decreto] art. 2 n.º 1 b) revoked Portaria 996/98 from 2002-01-01 (art. 6), «excepto
nas disposições relativas aos emolumentos pessoais e respectivas regras de distribuição». Art. 20
is one of those rules and stays in force, «com as necessárias adaptações» (art. 4). Arts. 18 and
22 are revoked, although the DB prints them as in force: for them this module formalizes the text
before the revocation.

## Articles formalized
All from `[anexo]`, the notarial fee table:
* art. 18 (vigor 1999-08-25) — percentage reductions (75 %, 50 %, 20 %) of the art. 5 emoluments for listed
  deeds, the "more favourable benefit" saving clause, and their extension to `instrumentos públicos avulsos`
  drawn up in place of a deed (n.º 4).
* art. 20 (vigor 1900-01-01) — personal emoluments: which articles they come from, their distribution
  (whole to the clerk; 2/3 notary, 1/3 officials pro rata of salaries) and the monthly cap
  (a fixed amount not above half the salary).
* art. 22 (vigor 1900-01-01) — per-act ceiling of 15 000 000$00 and the value-tiered ceilings for the acts of
  art. 18 n.º 1 b).

## Modelling choices and readings
* Money is in whole escudos (`Nat`); the statute does not say how fractions are rounded, so reductions are kept
  exact in hundredths of an escudo (`reducedHundredths`) and pro-rata shares as exact numerator/denominator.
* The art. 5 emolument itself (value-based scale) is an input: this batch only reduces it.
* A deed can satisfy several heads of art. 18 at once (a deed that only changes the seat is both n.º 1 b) and a
  partial modification of the pacto, n.º 3 a)). The text gives no priority rule; we apply the largest applicable
  reduction, consistent with the saving clause "Se outro benefício mais favorável não decorrer da lei"
  (theorem `seatChange_gets_75_not_20`). Other legal benefits are an input `otherBenefitPct`.
* Art. 22 caps "os emolumentos a cobrar", read as the amount after the art. 18 reduction (`chargeable`).
  The other order (cap, then reduce) gives a different result (`reduce_then_cap_ne_cap_then_reduce`).
* Judgment-laden facts (habitação própria permanente, "apenas" reproduce the pacto, etc.) are `Bool` inputs.

## Notes (not findings)
* Art. 22 n.º 2 points to "alínea b) do n.º 1 do artigo 18.º". In the last text of art. 18 (1999
  wording) that is the 75 % head for deeds only changing seat/firm/reducing capital to cover losses;
  art. 22 is in its original wording (vigor 1900-01-01).
  The DB `[anexo]` mixes several fee tables, so the original notarial art. 18 could
  not be read to check whether the reference was renumbered. Read literally it still yields an operative rule,
  formalized as written.
* The tiered ceilings of art. 22 n.º 2 (max 1 000 000$00) are all below the general ceiling of n.º 1
  (`tier_caps_below_general`), so n.º 1 never binds for those acts.
* Art. 20 n.º 3 fixes the cap "em montante não superior a metade" of the salary: the actual amount is an input
  constrained to be ≤ salary/2.

## Findings
None.

## Left out
Art. 20 n.º 2 b): when the legal substitute takes the notary's share (vacancy or impediment).
-/

namespace Law.Acts.Portaria_996_1998.P014

/-! ## Art. 18 — reductions -/

/-- Heads of art. 18 (with the factual conditions stated in each alínea). -/
inductive DeedKind where
  /-- n.º 1 a): declarative deed that only reproduces the pacto social in force. -/
  | declarativePactoOnly
  /-- n.º 1 b): only seat change, firm modification and/or capital reduction to cover losses. -/
  | seatFirmLossReductionOnly
  /-- n.º 2 a): onerous acquisition of a property; `ownPermanentOrSocial` = for habitação própria permanente
      or habitação social. -/
  | propertyAcquisition (onerous ownPermanentOrSocial : Bool)
  /-- n.º 2 b): partilha; `incapableOrLegalPerson` = incapazes or pessoas colectivas are interested;
      `value` in escudos. -/
  | partition (incapableOrLegalPerson : Bool) (value : Nat)
  /-- n.º 2 c): reforço de hipoteca. -/
  | mortgageIncrease
  /-- n.º 3 a): partial modification of the pacto; flags for the two exclusions. -/
  | partialPactoModification (capitalIncreaseOnlyClause capitalReduction : Bool)
  /-- n.º 3 b): quitação de dívida. -/
  | debtDischarge
  /-- n.º 3 c): distrate, resolução or revogação of notarial acts. -/
  | rescission
  /-- n.º 3 d), first case: EIRL into sociedade unipessoal por quotas (at any time). -/
  | eirlToSUQ
  /-- n.º 3 d), second case: SQ into SUQ under CSC art. 270.º-A n.º 2; `monthsSinceConcentration` counted
      from the date the quotas were concentrated (whole months elapsed). -/
  | sqToSUQ (csc270A2 : Bool) (monthsSinceConcentration : Nat)
  /-- Any other deed. -/
  | other
  deriving Repr

/-- Source: Portaria 996/1998 [anexo] art. 18 n.º 1 (vigor 1999-08-25). Reduction percentage of the head a deed
    falls under (0 if none). -/
def headPct : DeedKind → Nat
  | .declarativePactoOnly => 75
  | .seatFirmLossReductionOnly => 75
  | .propertyAcquisition onerous own => if onerous && own then 50 else 0
  | .partition inc v => if inc && v > 50000 then 50 else 0
  | .mortgageIncrease => 50
  | .partialPactoModification incOnly red => if !incOnly && !red then 20 else 0
  | .debtDischarge => 20
  | .rescission => 20
  | .eirlToSUQ => 20
  | .sqToSUQ c m => if c && m < 12 then 20 else 0
  | .other => 0

/-- Source: Portaria 996/1998 [anexo] art. 18 n.º 1 b) (vigor 1999-08-25). A deed that only changes seat/firm
    (no capital change) is also a partial modification of the pacto (n.º 3 a)): applicable heads as a list. -/
def applicablePcts (k : DeedKind) : List Nat :=
  match k with
  | .seatFirmLossReductionOnly => [75, headPct (.partialPactoModification false false)]
  | k => [headPct k]

/-- Source: Portaria 996/1998 [anexo] art. 18 n.º 4 (vigor 1999-08-25). The document is a deed, or an
    `instrumento público avulso` drawn up in substitution of a deed; otherwise no reduction applies. -/
def reducibleDocument (isDeed avulsoInSubstitution : Bool) : Bool := isDeed || avulsoInSubstitution

/-- Source: Portaria 996/1998 [anexo] art. 18 n.º 1 (vigor 1999-08-25). Effective reduction %: the largest
    applicable head, unless a more favourable benefit (`otherBenefitPct`) results from the law. -/
def effectivePct (k : DeedKind) (isDeed avulsoInSubstitution : Bool) (otherBenefitPct : Nat) : Nat :=
  let own := if reducibleDocument isDeed avulsoInSubstitution then (applicablePcts k).foldl max 0 else 0
  max own otherBenefitPct

/-- Source: Portaria 996/1998 [anexo] art. 18 n.º 1 (vigor 1999-08-25). Reduced art. 5 emolument, exact, in
    hundredths of an escudo (`base` in escudos, `pct` ≤ 100). -/
def reducedHundredths (base pct : Nat) : Nat := base * (100 - pct)

theorem seatChange_gets_75_not_20 :
    effectivePct .seatFirmLossReductionOnly true false 0 = 75 := by decide

/-- The partilha head needs the value to *exceed* 50 000$00: exactly 50 000$00 gets nothing. -/
theorem partition_threshold_strict :
    headPct (.partition true 50000) = 0 ∧ headPct (.partition true 50001) = 50 := by decide

/-- SQ→SUQ only within the 12 months after concentration; EIRL→SUQ at any time. -/
theorem sqToSUQ_window (m : Nat) :
    headPct (.sqToSUQ true m) = (if m < 12 then 20 else 0) := by simp [headPct]

/-- An avulso instrument not in substitution of a deed gets no art. 18 reduction. -/
theorem avulso_not_substituting_no_reduction (k : DeedKind) :
    effectivePct k false false 0 = 0 := by
  simp [effectivePct, reducibleDocument]

/-- Every head's percentage is at most 75, so the reduced emolument is never zero. -/
theorem headPct_le_75 (k : DeedKind) : headPct k ≤ 75 := by
  cases k <;> simp only [headPct] <;> (try split) <;> omega

/-! ## Art. 20 — personal emoluments -/

/-- Articles whose emoluments are personal (art. 20 n.º 1). -/
inductive PersonalSource where
  | art4n3 | art7n1 | art14 | art15 | art16
  deriving DecidableEq, Repr

/-- Source: Portaria 996/1998 [anexo] art. 20 n.º 2 a) (vigor 1900-01-01). Arts. 4 n.º 3 and 7 n.º 1: wholly
    to the clerk who did the service. -/
def wholeToClerk : PersonalSource → Bool
  | .art4n3 | .art7n1 => true
  | _ => false

/-- Source: Portaria 996/1998 [anexo] art. 20 n.º 2 b) (vigor 1900-01-01). Notary's (or legal substitute's)
    share of arts. 14–16 emoluments, exact, in thirds of an escudo: two thirds. -/
def notaryShareThirds (total : Nat) : Nat := 2 * total

/-- Source: Portaria 996/1998 [anexo] art. 20 n.º 2 b) (vigor 1900-01-01). Officials' pooled share, in thirds of
    an escudo: one third. -/
def officialsShareThirds (total : Nat) : Nat := total

/-- Source: Portaria 996/1998 [anexo] art. 20 n.º 2 b) (vigor 1900-01-01). Each official's share in proportion
    to category salaries: numerator `total * salary` over denominator `3 * sum of salaries` (escudos). -/
def officialShareNum (total salary : Nat) : Nat := total * salary

def sumList : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumList xs

theorem notary_plus_officials (total : Nat) :
    notaryShareThirds total + officialsShareThirds total = 3 * total := by
  simp [notaryShareThirds, officialsShareThirds]; omega

/-- The pro-rata shares of all officials add up exactly to the officials' third
    (numerators sum to `total * Σ salaries`, over the common denominator `3 * Σ salaries`). -/
theorem officials_shares_exhaust (total : Nat) (sal : List Nat) :
    sumList (sal.map (officialShareNum total)) = total * sumList sal := by
  induction sal with
  | nil => simp [sumList]
  | cons s ss ih => simp [sumList, officialShareNum, ih, Nat.mul_add]

/-- Source: Portaria 996/1998 [anexo] art. 20 n.º 3 (vigor 1900-01-01). The fixed monthly cap must not exceed
    half the official's category salary. -/
def validMonthlyCap (cap salary : Nat) : Prop := 2 * cap ≤ salary

/-- Source: Portaria 996/1998 [anexo] art. 20 n.º 3 (vigor 1900-01-01). Monthly emoluments an official may
    receive under arts. 14 n.º 4 and 15: earnings, limited by the fixed cap. -/
def monthlyReceived (earned cap : Nat) : Nat := min earned cap

theorem monthlyReceived_le_half_salary (earned cap salary : Nat) (h : validMonthlyCap cap salary) :
    2 * monthlyReceived earned cap ≤ salary := by
  simp only [validMonthlyCap, monthlyReceived] at *; omega

/-! ## Art. 22 — ceilings -/

/-- Source: Portaria 996/1998 [anexo] art. 22 n.º 1 (vigor 1900-01-01). General per-act ceiling, escudos. -/
def generalCap : Nat := 15000000

/-- Source: Portaria 996/1998 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Ceiling for each act of art. 18 n.º 1 b),
    by the act's value (escudos). -/
def tierCap (value : Nat) : Nat :=
  if value ≤ 1000000000 then 300000
  else if value ≤ 10000000000 then 500000
  else 1000000

/-- Source: Portaria 996/1998 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Ceiling applicable to an act: the tiered
    ceiling for art. 18 n.º 1 b) acts ("sem prejuízo do disposto no número seguinte"), otherwise the general one. -/
def actCap (k : DeedKind) (value : Nat) : Nat :=
  match k with
  | .seatFirmLossReductionOnly => min generalCap (tierCap value)
  | _ => generalCap

/-- Source: Portaria 996/1998 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Emolument to charge (hundredths of an
    escudo): the art. 18-reduced amount, limited by the ceiling. -/
def chargeable (k : DeedKind) (value base pct : Nat) : Nat :=
  min (reducedHundredths base pct) (100 * actCap k value)

theorem tier_caps_below_general (v : Nat) : tierCap v < generalCap := by
  unfold tierCap generalCap; split <;> (try split) <;> omega

theorem tierCap_monotone (v w : Nat) (h : v ≤ w) : tierCap v ≤ tierCap w := by
  unfold tierCap; split <;> split <;> (try split) <;> (try split) <;> omega

theorem chargeable_le_general (k : DeedKind) (value base pct : Nat) :
    chargeable k value base pct ≤ 100 * generalCap := by
  unfold chargeable actCap; cases k <;> simp only [] <;> omega

/-- Reading matters: reducing by 75 % and then capping differs from capping and then reducing (base 2 000 000$00,
    value ≤ 1 000 000 000$00). Reduce-then-cap: 300 000$00; cap-then-reduce: 75 000$00. -/
theorem reduce_then_cap_ne_cap_then_reduce :
    chargeable .seatFirmLossReductionOnly 1000 2000000 75 = 100 * 300000 ∧
    reducedHundredths (min 2000000 (actCap .seatFirmLossReductionOnly 1000)) 75 = 100 * 75000 := by
  decide

end Law.Acts.Portaria_996_1998.P014
