import Law.Common

/-!
# Varios batch 1852 — Lei 121/2019, Lei 74/2020, Portaria 316/2023 (Eurosorteio), DLR 5/2004/M,
# DLR 12/2020/M, DL 311/1984

All text read from `data/dre.sqlite3` (via `tools/batches.py show` / `tools/show_article.py`).

## Articles formalized
* `Lei 121/2019 [decreto] art. 6` — compulsory inscription in the Ordem one year after entry into force
  (`practiceRequiresInscription`); two-thirds majority of the comissão instaladora to accept or reject, refusal
  only on art. 61 grounds (`inscriptionDecision`).
* `Lei 121/2019 [decreto] art. 9` — entry into force 30 days after publication (2019-09-25, DB header), effects
  from the entry into force of the regulation (`lei121EffectsFrom`).
* `Lei 74/2020 [decreto] arts. 11, 12, 13` — entry into force 90 days after publication (2020-11-19, DB header),
  retroactive effects to 2020-01-01 for the amendment to Lei 55/2012 art. 10 n.º 3; 60-day regulation deadline;
  evaluation after two years.
* `Portaria 316/2023 [anexo] art. 11` (Eurosorteio prize distribution) — 52 % prize share, 45,21 / 54,79 split,
  6.th category at the bet price, 10,32 / 28,93 / 60,75 split of the remainder, roll-overs (n.º 6–7), 1.st and 2.nd
  category fixed prizes, installments, caps and over-cap division (n.º 8–15, 21–24), jackpot mode (n.º 25–26),
  n.º 18–19 ordering correction, n.º 20 rounding down to the cent.
* `Portaria 316/2023 [anexo] art. 20` — venue (n.º 1–2), terminal payment modes (n.º 8), online modes (n.º 11),
  installments (n.º 3–5), payment start (n.º 9–10), 90-day caducity (n.º 13).
* `Portaria 316/2023 [anexo] art. 21` — claim deadlines 12 / 60 days and the accumulation exception (n.º 5–6).
* `DLR 5/2004/M [corpo] arts. 3-A, 4-A, 5, 5-A, 5-B, 6` — intermediate-management recruitment area and
  first-appointment regime; jury composition, BEP-RAM 10 days, appeal deadline (8 working days, 3-day postal
  dilation); senior-management eligibility (10 / 8 years of licenciatura), 3-year commissions; cessation by change
  of Government and 45-day confirmation; substitution regime (60 / 90 / 45 days, interruption); 90-day notice.
* `DLR 12/2020/M [decreto] art. 11` — physicians' fixation incentive (700 €, 11×/year, pro rata for part time,
  2020–2022 phasing, 5-year commitment, repayment, interns, non-cumulation, retirement not a breach).
* `DL 311/1984 [corpo] arts. 10, 14, 16, 17, 19` — oral exam convocation ≥ 15 days; retake requests (30 days,
  at most twice; first-phase essay repetition); anticipation threshold 22 valores; 30-day request; 90 / 60 / 90-day
  periods and at most three anticipations.

Triaged (see `results/triage/Varios_1852.jsonl`): DLR 5/2004/M art. 3 (organisational), DLR 12/2020/M arts. 12
and 17 (superseded: limited to 31-12-2020 by their own text), art. 18 (organisational).

## Modelling choices
* Money in cents, rates in milli-percent. "N dias após a publicação" = `addDays pub N`; "um ano / dois anos /
  três anos" = same day-month of the later year.
* Portaria 316/2023 art. 11: intermediate amounts kept exact (scaled integers); the only rounding is n.º 20
  (shares floored to the cent). Unit prize values of categories 3–6 are exact rationals `num/den`, compared by
  cross-multiplication. The bet price (2,50 €) is from art. 5 (outside the batch, read from the DB). The jackpot
  amounts of n.º 21–23 may be changed by the DJSCML (n.º 27), so the first-category tier is a structure.
* n.º 19 is read as one pass, a) then b) then c), each applied to the values produced by the previous step.
* DLR 5/2004/M art. 4-A n.º 9–10: the appeal deadline is the 8.th working day after registration + 3 days; the
  working-day calendar is an input. Art. 5-B n.º 5 "interrompidos … retomando-se" is modelled as a pause (days of
  interruption added), since "retomando-se" implies resumption; this is a reading.
* Judgment facts (competence, aptidão, perfil, art. 61 refusal grounds, "motivo") are `Bool` inputs.
* DL 311/1984 art. 16: the graduação profissional (computed under DL 581/80 art. 37, not read) is an input in
  hundredths of a valor.

## Theorems
* Lottery: `prizeSplit_complete`, `remainderSplit_complete`; `standard_installments_exact`,
  `jackpot_installments_exact`, `second_installments_exact`, `standard_cap_three`, `second_cap_twelve`;
  `first_perWinner_le_value`, `first_total_le_cap`, `first_cliff_3_to_4` (3 winners get 7,2 M€ over 30 years,
  4 winners get 5,4 M€ each in one payment); `art20_installments_agree` (art. 20 n.º 3–5 = art. 11 n.º 9, 13, 22);
  `remainder_can_be_negative` (note); `n19_fails_to_restore_n18` (finding 1).
* Payment: `terminalMode_total` (bands partition the amounts), `payment_window_nonempty`,
  `claim_deadline_within_caducity`, `claim_accumulation_threshold_gap` (finding 2).
* Lei 121/2019: `inscription_deadlock` (a 50/50 split reaches neither 2/3 majority; note).
* DLR 5/2004/M: `substitution_unbounded_while_no_proposal` (note), `jury_president_strictly_above`.
* DLR 12/2020/M: `incentive_phasing_monotone`, `incentive_reaches_nominal`, `partTime_le_full`.

## Findings
1. Portaria 316/2023 [anexo] art. 11 n.º 18–19: n.º 18 «deve ser de valor igual ou superior ao valor unitário do
   prémio da categoria imediatamente inferior»; n.º 19 gives the correction «Caso não se verifique …» as steps
   a)–c). Applied once in that order, the steps can leave n.º 18 still violated: after b) merges 4.th and 5.th, or
   c) merges 5.th and 6.th, the merged value can exceed the category above, and the text gives no further step.
   Theorem `n19_fails_to_restore_n18`. Depends on reading n.º 19 as a single ordered pass (not "repeat until
   n.º 18 holds").
2. Portaria 316/2023 [anexo] art. 21 n.º 5: «12 dias para os prémios de valor igual ou superior a (euro) 5000,00 …
   salvo no caso de acumulação com prémios de valor superior a (euro) 5000,00» — the threshold is inclusive for the
   prize itself but strict for the accumulation exception, so a small prize on a ticket that also carries a prize
   of exactly 5 000 € keeps the 60-day deadline, while the 5 000 € prize has 12. Theorem
   `claim_accumulation_threshold_gap`. Minor; depends on reading "superior" literally (strict).

## Notes (not findings)
* Lei 121/2019 art. 6 n.º 1 counts the year from the entry into force (2020-10-25), but art. 9 makes the law
  produce effects only from the entry into force of the regulation; if the regulation came later, n.º 1's date
  precedes the law's effects. Not decidable from the text.
* Lei 121/2019 art. 6 n.º 2: a supermajority both to accept and to reject means a split commission reaches no
  decision (`inscription_deadlock`); the text gives no default.
* Portaria art. 11 n.º 3 b): the 6.th category (bet price × winners) is paid first from the 54,79 % share; the
  remainder for categories 3–5 can be negative in principle (`remainder_can_be_negative`); whether this can happen
  depends on the game's odds, not read here.
* DLR 5/2004/M art. 5-B n.º 3: while a designation procedure is pending, the 45-day cap only starts with the jury's
  proposal, so there is no ceiling before that (`substitution_unbounded_while_no_proposal`) — a design choice.
* DLR 12/2020/M art. 12 n.º 2 refers to «O subsídio previsto no artigo anterior» (art. 11) where n.º 1 is meant;
  the article is spent (until 2020-12-31) and triaged.
-/

namespace Law.Acts.Varios.P1852

open Law

/-! ## Lei 121/2019 -/

/-- Source: Lei 121/2019 [decreto] art. 9 (vigor 1900-01-01). Publication date (DR n.º 184/2019, 2019-09-25). -/
def lei121Publication : Date := ⟨2019, 9, 25⟩

/-- Source: Lei 121/2019 [decreto] art. 9 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei121EntryIntoForce : Date := lei121Publication.addDays 30

/-- Source: Lei 121/2019 [decreto] art. 9 (vigor 1900-01-01). Effects from the entry into force of the regulation
(art. 8), an input date. -/
def lei121EffectsFrom (regulationInForce : Date) : Date := regulationInForce

/-- Source: Lei 121/2019 [decreto] art. 6 n.º 1 (vigor 1900-01-01). From one year after entry into force,
practising as assistente social requires inscription as membro efetivo. -/
def practiceRequiresInscription (t : Date) : Bool :=
  decide (⟨lei121EntryIntoForce.y + 1, lei121EntryIntoForce.m, lei121EntryIntoForce.d⟩ ≤ t)

/-- Source: Lei 121/2019 [decreto] art. 6 n.º 1 (vigor 1900-01-01). May practise at date `t`. -/
def mayPractise (t : Date) (inscribedEffective : Bool) : Bool :=
  !practiceRequiresInscription t || inscribedEffective

inductive Decision | accepted | rejected | none
  deriving DecidableEq, Repr

/-- Source: Lei 121/2019 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Acceptance or rejection needs two thirds of
the members of the comissão instaladora; rejection only on the grounds of art. 61 of the Statute. -/
def inscriptionDecision (members votesAccept votesReject : Nat) (art61Ground : Bool) : Decision :=
  if 3 * votesAccept ≥ 2 * members then .accepted
  else if art61Ground && 3 * votesReject ≥ 2 * members then .rejected
  else .none

theorem lei121_entry_value : lei121EntryIntoForce = ⟨2019, 10, 25⟩ := by decide +kernel

/-- A commission split in half reaches no decision, even with an art. 61 ground. -/
theorem inscription_deadlock : inscriptionDecision 6 3 3 true = .none := by decide

/-! ## Lei 74/2020 -/

/-- Source: Lei 74/2020 [decreto] art. 13 (vigor 1900-01-01). Publication date (DR n.º 226/2020, 2020-11-19). -/
def lei74Publication : Date := ⟨2020, 11, 19⟩

/-- Source: Lei 74/2020 [decreto] art. 13 (vigor 1900-01-01). Entry into force 90 days after publication. -/
def lei74EntryIntoForce : Date := lei74Publication.addDays 90

/-- Source: Lei 74/2020 [decreto] art. 13 (vigor 1900-01-01). Date from which a provision produces effects: the
amendments to Lei 55/2012 art. 10 n.º 3 from 2020-01-01, everything else from entry into force. -/
def lei74EffectsFrom (isAmendmentToLei55Art10n3 : Bool) : Date :=
  if isAmendmentToLei55Art10n3 then ⟨2020, 1, 1⟩ else lei74EntryIntoForce

/-- Source: Lei 74/2020 [decreto] art. 11 (vigor 1900-01-01). Government regulation within 60 days of entry
into force. -/
def lei74RegulationDeadline : Date := lei74EntryIntoForce.addDays 60

/-- Source: Lei 74/2020 [decreto] art. 12 (vigor 1900-01-01). Evaluation due once two years from entry into force
have elapsed. -/
def lei74EvaluationDue (t : Date) : Bool :=
  decide (⟨lei74EntryIntoForce.y + 2, lei74EntryIntoForce.m, lei74EntryIntoForce.d⟩ ≤ t)

theorem lei74_dates :
    lei74EntryIntoForce = ⟨2021, 2, 17⟩ ∧ lei74RegulationDeadline = ⟨2021, 4, 18⟩ := by decide +kernel

theorem lei74_retroactive_precedes_publication : lei74EffectsFrom true < lei74Publication := by decide

/-! ## Portaria 316/2023 (Eurosorteio) — art. 11 -/

/-- Source: Portaria 316/2023 [anexo] art. 5 (vigor 1900-01-01). Price of one bet: 2,50 €. -/
def betPrice : Cents := 250

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 1 (vigor 2025-07-28). Prize share of receipts: 52 %. -/
def prizeShare : Rate := 52000

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 3 a) (vigor 2025-07-28). Reserve fund: 45,21 % of prizes. -/
def reserveShare : Rate := 45210

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 3 b) (vigor 2025-07-28). Other categories: 54,79 %. -/
def othersShare : Rate := 54790

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 3 b) i)-iii) (vigor 2025-07-28). Remainder split
3.rd / 4.th / 5.th: 10,32 % / 28,93 % / 60,75 %. -/
def cat3Share : Rate := 10320
def cat4Share : Rate := 28930
def cat5Share : Rate := 60750

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 1 (vigor 2025-07-28). Prize pool, exact, in 10⁻⁵ cent. -/
def poolX (receipts : Cents) : Int := receipts * prizeShare

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 2-3 a) (vigor 2025-07-28). Reserve fund, in 10⁻¹⁰ cent. -/
def reserveX (receipts : Cents) : Int := poolX receipts * reserveShare

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 3 b) (vigor 2025-07-28). Share of the other categories,
in 10⁻¹⁰ cent. -/
def othersX (receipts : Cents) : Int := poolX receipts * othersShare

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 3 b), 17 (vigor 2025-07-28). 6.th category total = bet price ×
winners, in 10⁻¹⁰ cent. -/
def sixthTotalX (n6 : Nat) : Int := betPrice * n6 * 10000000000

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 3 b) (vigor 2025-07-28). Remainder after the 6.th category,
in 10⁻¹⁰ cent (may be negative). -/
def remainderX (receipts : Cents) (n6 : Nat) : Int := othersX receipts - sixthTotalX n6

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 3 b) i)-iii), 6, 7 (vigor 2025-07-28). Amounts for the
3.rd, 4.th, 5.th categories and the extra to the reserve fund (in 10⁻¹⁵ cent), after the roll-overs: no 3.rd
winner → to the 4.th; no 4.th winner → to the 5.th; no 5.th winner → to the reserve fund. -/
def categoryAmounts (receipts : Cents) (n3 n4 n5 n6 : Nat) : Int × Int × Int × Int :=
  let r := remainderX receipts n6
  let a3 := r * cat3Share
  let a4 := r * cat4Share
  let a5 := r * cat5Share
  let (a3, a4) := if n3 = 0 then (0, a4 + a3) else (a3, a4)
  let (a4, a5) := if n4 = 0 then (0, a5 + a4) else (a4, a5)
  let (a5, toReserve) := if n5 = 0 then (0, a5) else (a5, 0)
  (a3, a4, a5, toReserve)

theorem prizeSplit_complete (r : Cents) :
    reserveX r + othersX r = poolX r * 100000 := by
  simp only [reserveX, othersX, reserveShare, othersShare]; omega

theorem remainderSplit_complete (r : Cents) (n3 n4 n5 n6 : Nat) :
    let (a3, a4, a5, z) := categoryAmounts r n3 n4 n5 n6
    a3 + a4 + a5 + z = remainderX r n6 * 100000 := by
  simp only [categoryAmounts, cat3Share, cat4Share, cat5Share]
  by_cases h3 : n3 = 0 <;> by_cases h4 : n4 = 0 <;> by_cases h5 : n5 = 0 <;> simp [h3, h4, h5] <;> omega

/-- With 3 bets of 2,50 € and one 6.th-category winner the remainder is negative (note: depends on the odds). -/
theorem remainder_can_be_negative : remainderX (3 * betPrice) 1 < 0 := by decide

/-- First / second category tier: value per winning bet, monthly installment, number of months, category cap. -/
structure Tier where
  value : Cents
  monthly : Cents
  months : Nat
  cap : Cents

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 8-10 (vigor 2025-07-28). 1.st category: 7 200 000 €,
20 000 €/month for 30 years, cap 21 600 000 € per draw. -/
def standardFirst : Tier := ⟨720000000, 2000000, 360, 2160000000⟩

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 21-23, 27 (vigor 2025-07-28). Reserve-fund (jackpot) draws:
10 800 000 €, 30 000 €/month for 30 years, cap 32 400 000 € (alterable by the DJSCML under n.º 27). -/
def jackpotFirst : Tier := ⟨1080000000, 3000000, 360, 3240000000⟩

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 12-14 (vigor 2025-07-28). 2.nd category: 120 000 €,
2 000 €/month for 5 years, cap 1 440 000 €. -/
def secondTier : Tier := ⟨12000000, 200000, 60, 144000000⟩

/-- Payment of a fixed-tier prize: per-winner amount and whether it is paid in installments. -/
structure Payout where
  perWinner : Cents
  installments : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 8-11, 12-15, 20-24 (vigor 2025-07-28). Up to `maxWinners`
winners: the fixed value in monthly installments; more winners: the cap divided by the winners, floored to the
cent, in a single payment. -/
def tierPayout (t : Tier) (maxWinners : Nat) (winners : Nat) : Payout :=
  if winners ≤ maxWinners then ⟨t.value, true⟩ else ⟨t.cap / (winners : Int), false⟩

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 8-11, 21-24 (vigor 2025-07-28). 1.st category payout. -/
def firstPayout (jackpot : Bool) (winners : Nat) : Payout :=
  tierPayout (if jackpot then jackpotFirst else standardFirst) 3 winners

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 12-15 (vigor 2025-07-28). 2.nd category payout. -/
def secondPayout (winners : Nat) : Payout := tierPayout secondTier 12 winners

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 25-26 (vigor 2025-07-28). Jackpot mode lasts until the
1.st category is won, then the standard rules return. -/
def nextJackpotMode (jackpot : Bool) (firstWinners : Nat) : Bool := jackpot && firstWinners = 0

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 20 (vigor 2025-07-28). Equal shares, floored to the cent. -/
def share (total : Cents) (winners : Nat) : Cents := total / (winners : Int)

theorem standard_installments_exact : standardFirst.monthly * standardFirst.months = standardFirst.value := by
  decide
theorem jackpot_installments_exact : jackpotFirst.monthly * jackpotFirst.months = jackpotFirst.value := by decide
theorem second_installments_exact : secondTier.monthly * secondTier.months = secondTier.value := by decide
theorem standard_cap_three : standardFirst.cap = 3 * standardFirst.value ∧
    jackpotFirst.cap = 3 * jackpotFirst.value := by decide
theorem second_cap_twelve : secondTier.cap = 12 * secondTier.value := by decide

/-- Total paid in the 1.st category never exceeds the cap. -/
theorem first_total_le_cap (jackpot : Bool) (n : Nat) :
    (n : Int) * (firstPayout jackpot n).perWinner ≤ (if jackpot then jackpotFirst else standardFirst).cap := by
  unfold firstPayout tierPayout
  cases jackpot <;> simp only [jackpotFirst, standardFirst, Bool.false_eq_true, if_false, if_true] <;> split <;>
    dsimp only
  · omega
  · rw [Int.mul_comm]; exact Int.ediv_mul_le _ (by omega)
  · omega
  · rw [Int.mul_comm]; exact Int.ediv_mul_le _ (by omega)

/-- Nobody receives more than the fixed value. -/
theorem first_perWinner_le_value (jackpot : Bool) (n : Nat) :
    (firstPayout jackpot n).perWinner ≤ (if jackpot then jackpotFirst else standardFirst).value := by
  unfold firstPayout tierPayout
  cases jackpot <;> simp only [jackpotFirst, standardFirst, Bool.false_eq_true, if_false, if_true] <;> split <;>
    dsimp only <;> unfold Cents at *
  · exact Int.le_refl _
  · exact Int.ediv_le_of_le_mul (by omega) (by omega)
  · exact Int.le_refl _
  · exact Int.ediv_le_of_le_mul (by omega) (by omega)

/-- The cliff between 3 and 4 winners: 7,2 M€ in installments versus 5,4 M€ in one payment. -/
theorem first_cliff_3_to_4 :
    firstPayout false 3 = ⟨720000000, true⟩ ∧ firstPayout false 4 = ⟨540000000, false⟩ := by decide

/-! ### n.º 18–19: ordering of the unit prizes of categories 3–6 -/

/-- A category for n.º 18–19: unit prize `num / den` (exact) and number of winning bets. -/
structure Cat where
  num : Nat
  den : Nat
  count : Nat
  deriving DecidableEq, Repr

/-- Fresh category from its total and its winners. -/
def Cat.ofTotal (total count : Nat) : Cat := ⟨total, count, count⟩

/-- Unit prize of `a` strictly greater than that of `b`. -/
def Cat.gt (a b : Cat) : Bool := a.num * b.den > b.num * a.den

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 19 a)-c) (vigor 2025-07-28). Merge two categories: sum of
their totals divided by the sum of their winners; both get that unit value. -/
def Cat.merge (a b : Cat) : Cat × Cat :=
  let num := a.num * a.count * b.den + b.num * b.count * a.den
  let den := a.den * b.den * (a.count + b.count)
  (⟨num, den, a.count⟩, ⟨num, den, b.count⟩)

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 18 (vigor 2025-07-28). Each unit prize ≥ the next lower one
(categories 3–6). -/
def n18Holds (c3 c4 c5 c6 : Cat) : Bool := !(c4.gt c3) && !(c5.gt c4) && !(c6.gt c5)

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 19 (vigor 2025-07-28). One ordered pass of the correction:
a) 4.th above 3.rd → merge; b) 5.th above 4.th → merge; c) 5.th below the bet price → merge with the 6.th. -/
def n19Adjust (c3 c4 c5 c6 : Cat) : Cat × Cat × Cat × Cat :=
  let (c3, c4) := if c4.gt c3 then c3.merge c4 else (c3, c4)
  let (c4, c5) := if c5.gt c4 then c4.merge c5 else (c4, c5)
  let (c5, c6) := if (Cat.ofTotal betPrice.toNat 1).gt c5 then c5.merge c6 else (c5, c6)
  (c3, c4, c5, c6)

/-- Source: Portaria 316/2023 [anexo] art. 11 n.º 18-19 (vigor 2025-07-28). Final values of categories 3–6. -/
def finalUnits (c3 c4 c5 c6 : Cat) : Cat × Cat × Cat × Cat :=
  if n18Holds c3 c4 c5 c6 then (c3, c4, c5, c6) else n19Adjust c3 c4 c5 c6

/-- Finding 1: the single pass of n.º 19 can leave n.º 18 violated. First case (a then b): 3.rd 1 032 € in
100 bets, 4.th 2 893 € in 1 bet, 5.th 6 075 € in 1 bet: after a) and b) the 4.th is at ≈ 3 057 €, the 3.rd at
≈ 38,86 €. Second case (b then c): 3.rd 1 000 € × 10, 4.th 100 € in 100 bets, 5.th 50 € in 10 bets, 1 000 6.th
winners at 2,50 €: after b) the 4.th and 5.th are at ≈ 1,36 €, below the bet price, so c) lifts the 5.th to
≈ 2,49 €, above the 4.th. -/
theorem n19_fails_to_restore_n18 :
    -- a) then b): the merged 4.th/5.th value ends above the 3.rd
    (let (c3, c4, c5, c6) := finalUnits (.ofTotal 103200 100) (.ofTotal 289300 1) (.ofTotal 607500 1)
        (.ofTotal 250 1)
     n18Holds c3 c4 c5 c6 = false) ∧
    -- b) then c): the merged 5.th/6.th value ends above the 4.th
    (let (c3, c4, c5, c6) := finalUnits (.ofTotal 1000000 10) (.ofTotal 10000 100) (.ofTotal 5000 10)
        (.ofTotal 250000 1000)
     n18Holds c3 c4 c5 c6 = false) := by
  decide

/-! ## Portaria 316/2023 — art. 20 (payment) and art. 21 (claims) -/

inductive Venue | anyMediatorOrDJSCML | onlyDJSCML
  deriving DecidableEq, Repr

/-- Source: Portaria 316/2023 [anexo] art. 20 n.º 1-2 (vigor 2025-07-28). Below 5 000 €: any JSE mediator or the
DJSCML; from 5 000 €: the DJSCML. -/
def venue (v : Cents) : Venue := if v < 500000 then .anyMediatorOrDJSCML else .onlyDJSCML

inductive TerminalMode | stampedPaid | transfer | transferAfterId | djscmlTransferAfterId
  deriving DecidableEq, Repr

/-- Source: Portaria 316/2023 [anexo] art. 20 n.º 8 b)-e) (vigor 2025-07-28). Terminal-registered bets:
≤ 150 € stamped «PAGO» and paid; 150–2 000 € transfer; 2 000–5 000 € transfer after identification; ≥ 5 000 € at the
DJSCML by transfer after identification. -/
def terminalMode (v : Cents) : TerminalMode :=
  if v ≤ 15000 then .stampedPaid
  else if v < 200000 then .transfer
  else if v < 500000 then .transferAfterId
  else .djscmlTransferAfterId

inductive OnlineMode | playerCard | transferToCardAccount | transferAfterEFormAndId | transferAfterEFormAndPersonalIdAtDJSCML
  deriving DecidableEq, Repr

/-- Source: Portaria 316/2023 [anexo] art. 20 n.º 11 a)-d) (vigor 2025-07-28). Online channels: ≤ 150 € to the
player card; 150–2 000 € transfer; 2 000–5 000 € e-form + identification (one of three means); ≥ 5 000 € e-form +
personal identification at the DJSCML. -/
def onlineMode (v : Cents) : OnlineMode :=
  if v ≤ 15000 then .playerCard
  else if v < 200000 then .transferToCardAccount
  else if v < 500000 then .transferAfterEFormAndId
  else .transferAfterEFormAndPersonalIdAtDJSCML

/-- Source: Portaria 316/2023 [anexo] art. 20 n.º 3-5 (vigor 2025-07-28). Monthly installments of the 1.st
(standard, jackpot) and 2.nd category prizes: 20 000 € / 360, 30 000 € / 360, 2 000 € / 60. -/
def art20Installments : List (Cents × Nat) := [(2000000, 360), (3000000, 360), (200000, 60)]

/-- Source: Portaria 316/2023 [anexo] art. 21 n.º 5 (vigor 1900-01-01). Claim deadline in days from the draw:
12 for a prize ≥ 5 000 €, 60 for others, 12 when accumulated with a prize > 5 000 €. -/
def claimDeadlineDays (v : Cents) (otherPrizesOnTicket : List Cents) : Nat :=
  if v ≥ 500000 then 12
  else if otherPrizesOnTicket.any (· > 500000) then 12
  else 60

/-- Source: Portaria 316/2023 [anexo] art. 21 n.º 5-6 (vigor 1900-01-01). A claim is considered only if it enters
the DJSCML within the deadline (caducity). -/
def claimAdmissible (draw entered : Date) (v : Cents) (others : List Cents) : Bool :=
  decide (entered ≤ draw.addDays (claimDeadlineDays v others))

/-- Source: Portaria 316/2023 [anexo] art. 20 n.º 9-10 (vigor 2025-07-28). First payment day, in days after the
draw: the day after the draw below 5 000 €, after the claim period of art. 21 n.º 5 from 5 000 €. -/
def paymentStartOffset (v : Cents) : Nat := if v < 500000 then 1 else claimDeadlineDays v [] + 1

/-- Source: Portaria 316/2023 [anexo] art. 20 n.º 9-10 (vigor 2025-07-28). First payment date. -/
def paymentStart (draw : Date) (v : Cents) : Date := draw.addDays (paymentStartOffset v)

/-- Source: Portaria 316/2023 [anexo] art. 20 n.º 13 (vigor 2025-07-28). Days after the draw after which the right
lapses. -/
def caducityDays : Nat := 90

theorem terminalMode_total (v : Cents) :
    (terminalMode v = .stampedPaid ↔ v ≤ 15000) ∧
    (terminalMode v = .djscmlTransferAfterId ↔ venue v = .onlyDJSCML) := by
  unfold terminalMode venue
  by_cases h1 : v ≤ 15000 <;> by_cases h2 : v < 200000 <;> by_cases h3 : v < 500000 <;>
    simp [h1, h2, h3] <;> unfold Cents at * <;> omega

theorem art20_installments_agree :
    art20Installments = [(standardFirst.monthly, standardFirst.months),
      (jackpotFirst.monthly, jackpotFirst.months), (secondTier.monthly, secondTier.months)] := by decide

/-- Every prize, small or large, has a non-empty payment window before caducity, and large prizes are paid
only after the claim period. -/
theorem payment_window_nonempty (v : Cents) :
    paymentStartOffset v ≤ caducityDays ∧ (v ≥ 500000 → paymentStartOffset v > claimDeadlineDays v []) := by
  unfold paymentStartOffset claimDeadlineDays caducityDays
  unfold Cents at *
  by_cases h : v < 500000
  · simp [h]; intro h2; omega
  · have h' : 500000 ≤ v := by omega
    simp [h, h']

theorem claim_deadline_within_caducity (v : Cents) (o : List Cents) : claimDeadlineDays v o ≤ 90 := by
  unfold claimDeadlineDays; split <;> (try split) <;> omega

/-- Finding 2: a 10 € prize on a ticket that also wins exactly 5 000 € keeps 60 days; with 5 000,01 € it gets 12. -/
theorem claim_accumulation_threshold_gap :
    claimDeadlineDays 500000 [1000] = 12 ∧ claimDeadlineDays 1000 [500000] = 60 ∧
    claimDeadlineDays 1000 [500001] = 12 := by decide

/-! ## DLR 5/2004/M -/

inductive InterGrade | first | second
  deriving DecidableEq, Repr

/-- Source: DLR 5/2004/M [corpo] art. 3-A n.º 1 (vigor 2016-07-07). Years of experience required: 6 (1.º grau),
4 (2.º grau). -/
def interExperience : InterGrade → Nat
  | .first => 6
  | .second => 4

structure InterCandidate where
  publicWorkerIndeterminate : Bool
  licenciado : Bool
  superiorCourseNonLicenciatura : Bool
  integratedInGrade3SpecificCareer : Bool
  integratedInServiceSpecificCareer : Bool
  competentAndApt : Bool
  yearsRelevantExperience : Nat

structure InterContext where
  grade : InterGrade
  unitIsGrade3Specific : Bool
  organicLawAllowsSpecificCareers : Bool
  previousProcedureDesertedOrNoneSuitable : Bool
  authorisedByAPMember : Bool

/-- Source: DLR 5/2004/M [corpo] art. 3-A n.º 1-4 (vigor 2016-07-07). Recruitment area for intermediate
management: n.º 1 base rule; n.º 2 grade-3 careers with non-licenciatura higher course; n.º 3 service-specific
careers when the organic law allows; n.º 4 licenciados without public link in a subsequent procedure, authorised. -/
def interEligible (ctx : InterContext) (c : InterCandidate) : Bool :=
  let exp := decide (c.yearsRelevantExperience ≥ interExperience ctx.grade)
  let base := c.publicWorkerIndeterminate && c.licenciado && c.competentAndApt && exp
  let n2 := ctx.unitIsGrade3Specific && c.publicWorkerIndeterminate && c.integratedInGrade3SpecificCareer &&
    c.superiorCourseNonLicenciatura && c.competentAndApt && exp
  let n3 := ctx.organicLawAllowsSpecificCareers && c.publicWorkerIndeterminate &&
    c.integratedInServiceSpecificCareer && c.competentAndApt
  let n4 := ctx.previousProcedureDesertedOrNoneSuitable && ctx.authorisedByAPMember && c.licenciado &&
    c.competentAndApt && exp
  base || n2 || n3 || n4

/-- Source: DLR 5/2004/M [corpo] art. 3-A n.º 5-6 (vigor 2016-07-07). New services: first appointment by choice
for one year; the selection procedure must open no later than 120 days before the end; the commission lasts until
the procedure ends. -/
def firstAppointmentEnd (start : Date) : Date := ⟨start.y + 1, start.m, start.d⟩

/-- Source: DLR 5/2004/M [corpo] art. 3-A n.º 5 (vigor 2016-07-07). Latest opening date of the procedure. -/
def selectionOpeningDeadline (start : Date) : Date := Date.ofDays ((firstAppointmentEnd start).toDays - 120)

/-- Source: DLR 5/2004/M [corpo] art. 4-A n.º 2 (vigor 2016-07-07). Days of publicity in the BEP-RAM. -/
def bepRamDays : Nat := 10

structure JuryMember where
  level : Nat          -- higher number = higher level and grade
  service : Nat

/-- Source: DLR 5/2004/M [corpo] art. 4-A n.º 3 (vigor 2016-07-07). President of higher level/grade than the
post; vogais not lower; at least one vogal from another service. -/
def juryValid (postLevel postService : Nat) (president : JuryMember) (vogais : List JuryMember) : Bool :=
  decide (president.level > postLevel) && vogais.all (fun v => decide (v.level ≥ postLevel)) &&
    vogais.any (fun v => v.service != postService)

/-- Advance `n` working days after `d` (fuel-bounded). -/
def advanceWorkingDays (isWorkingDay : Date → Bool) : Date → Nat → Nat → Date
  | d, _, 0 => d
  | d, n, fuel + 1 =>
    if n = 0 then d
    else
      let d' := d.addDays 1
      if isWorkingDay d' then advanceWorkingDays isWorkingDay d' (n - 1) fuel
      else advanceWorkingDays isWorkingDay d' n fuel

/-- Source: DLR 5/2004/M [corpo] art. 4-A n.º 9-10 (vigor 2016-07-07). Appeal to the Government member within
8 working days of notification, counted from the registration date plus 3 days of postal dilation. -/
def appealDeadline (isWorkingDay : Date → Bool) (registration : Date) : Date :=
  advanceWorkingDays isWorkingDay (registration.addDays 3) 8 400

/-- Source: DLR 5/2004/M [corpo] art. 4-A n.º 5-8 (vigor 2016-07-07). Single admitted candidate: the jury may
propose directly; otherwise the selection methods are applied; the jury may find nobody suitable. -/
def proceedsToMethods (admitted : Nat) (juryUsesSingleCandidateFaculty : Bool) : Bool :=
  admitted ≥ 2 || (admitted = 1 && !juryUsesSingleCandidateFaculty)

inductive SeniorGrade | first | second
  deriving DecidableEq, Repr

/-- Source: DLR 5/2004/M [corpo] art. 5 n.º 1 (vigor 2016-07-07). Minimum years since licenciatura: 10 (1.º grau)
or 8 (2.º grau); free appointment, linked or not to the Administration, with the qualities required. -/
def seniorEligible (g : SeniorGrade) (yearsSinceLicenciatura : Nat) (competenceAptitudeExperienceTraining : Bool) :
    Bool :=
  decide (yearsSinceLicenciatura ≥ (match g with | .first => 10 | .second => 8)) &&
    competenceAptitudeExperienceTraining

/-- Source: DLR 5/2004/M [corpo] art. 5 n.º 1, 6 (vigor 2016-07-07). Commission of service of senior and
intermediate managers: three years, renewable for equal periods. -/
def commissionEnd (start : Date) (renewals : Nat) : Date := ⟨start.y + 3 * (renewals + 1), start.m, start.d⟩

/-- Source: DLR 5/2004/M [corpo] art. 5-A n.º 1 (vigor 2016-07-07). On a change of Regional Government the
commission may be confirmed by the competent member within 45 days of his taking office, for the rest of the
triennium. -/
def confirmationValid (memberTookOffice confirmation : Date) : Bool :=
  decide (memberTookOffice ≤ confirmation ∧ confirmation ≤ memberTookOffice.addDays 45)

/-- Source: DLR 5/2004/M [corpo] art. 5-A n.º 2 (vigor 2016-07-07). A 2.º-grau senior commission is suspended
when the holder is appointed to a post whose commission can cease by change of Government. -/
def secondGradeSuspended (appointedToGovernmentDependentPost : Bool) : Bool := appointedToGovernmentDependentPost

/-- Source: DLR 5/2004/M [corpo] art. 5-B n.º 1 (vigor 1900-01-01). Substitution allowed for absence expected to
last more than 60 days, or vacancy. -/
def substitutionAllowed (expectedAbsenceDays : Nat) (vacancy : Bool) : Bool :=
  decide (expectedAbsenceDays > 60) || vacancy

/-- Source: DLR 5/2004/M [corpo] art. 5-B n.º 3-5 (vigor 1900-01-01). Has the substitution ceased by day `t`
(days counted as day numbers)? Titular returns; 90 days after vacancy unless a designation procedure is under way,
then on appointment but at most 45 days after the jury's proposal; `pausedDays` = interruption under n.º 5;
n.º 4 discretionary end. -/
def substitutionCeased (t : Nat) (titularReturned : Bool) (vacancyDay : Option Nat) (procedureOngoing : Bool)
    (appointedDay proposalDay : Option Nat) (pausedDays : Nat) (discretionaryEnd : Bool) : Bool :=
  titularReturned || discretionaryEnd ||
  match vacancyDay with
  | none => false
  | some v =>
    if !procedureOngoing then decide (t ≥ v + 90 + pausedDays)
    else (match appointedDay with | some a => decide (t ≥ a) | none => false) ||
         (match proposalDay with | some p => decide (t ≥ p + 45 + pausedDays) | none => false)

/-- Source: DLR 5/2004/M [corpo] art. 6 (vigor 1900-01-01). Latest day to notify the Government member of the end
of an intermediate commission: 90 days before its end. -/
def renewalNoticeDeadline (commissionEndDate : Date) : Date := Date.ofDays (commissionEndDate.toDays - 90)

theorem jury_president_strictly_above (pl ps : Nat) (p : JuryMember) (vs : List JuryMember)
    (h : juryValid pl ps p vs = true) : p.level > pl := by
  simp [juryValid] at h; exact h.1.1

/-- Note: with a procedure pending and no jury proposal yet, the substitution never ceases by lapse of time. -/
theorem substitution_unbounded_while_no_proposal (v t : Nat) :
    substitutionCeased t false (some v) true none none 0 false = false := by
  simp [substitutionCeased]

/-! ## DLR 12/2020/M art. 11 -/

/-- Source: DLR 12/2020/M [decreto] art. 11 n.º 1, 7 (vigor 2025-12-31). Monthly incentive (full time):
250 € in 2020, 500 € in 2021, 700 € from 2022 (nominal 700 €); none before 2020. -/
def monthlyIncentive (year : Nat) : Cents :=
  if year < 2020 then 0 else if year = 2020 then 25000 else if year = 2021 then 50000 else 70000

/-- Source: DLR 12/2020/M [decreto] art. 11 n.º 1 (vigor 2025-12-31). Paid 11 times a year. -/
def paymentsPerYear : Nat := 11

structure Physician where
  atSESARAMorIASAUDE : Bool
  employmentContract : Bool
  intern : Bool
  internPlacedAtSESARAM : Bool
  commitsFiveYears : Bool                 -- n.º 3 (or n.º 4 b) for interns)
  internshipCommitmentYears : Nat         -- n.º 4 b): commitment for the internship's duration
  receivesDLR16_2018Art4Incentive : Bool  -- n.º 6
  weeklyHours : Nat
  fullTimeHours : Nat

/-- Source: DLR 12/2020/M [decreto] art. 11 n.º 1, 3, 4, 6 (vigor 2025-12-31). Eligibility: physicians with an
employment contract at SESARAM or IASAÚDE who commit to keep the link ≥ 5 years, or interns placed at SESARAM who
commit to stay for the internship's duration, at least 5 years; not cumulable with DLR 16/2018/M art. 4. -/
def incentiveEligible (p : Physician) : Bool :=
  !p.receivesDLR16_2018Art4Incentive &&
  ((p.atSESARAMorIASAUDE && p.employmentContract && p.commitsFiveYears) ||
   (p.intern && p.internPlacedAtSESARAM && p.commitsFiveYears && decide (p.internshipCommitmentYears ≥ 5)))

/-- Source: DLR 12/2020/M [decreto] art. 11 n.º 1-2, 7 (vigor 2025-12-31). Monthly amount, pro rata for part time
(floored to the cent; the text does not round). -/
def monthlyAmount (p : Physician) (year : Nat) : Cents :=
  if !incentiveEligible p || p.fullTimeHours = 0 then 0
  else if p.weeklyHours ≥ p.fullTimeHours then monthlyIncentive year
  else monthlyIncentive year * p.weeklyHours / p.fullTimeHours

/-- Source: DLR 12/2020/M [decreto] art. 11 n.º 3, 5, 8-10 (vigor 2025-12-31). Repayment of all amounts received
(plus employer charges) when the link ends before the committed 5 years (or the new 5-year declaration is not made),
except on retirement. -/
def mustRepay (yearsKept : Nat) (renewalDeclarationMissing : Bool) (endedByRetirement : Bool) : Bool :=
  !endedByRetirement && (decide (yearsKept < 5) || renewalDeclarationMissing)

theorem incentive_phasing_monotone (y₁ y₂ : Nat) (h : y₁ ≤ y₂) :
    monthlyIncentive y₁ ≤ monthlyIncentive y₂ := by
  unfold monthlyIncentive Cents at *
  (repeat' split) <;> first | omega | (exfalso; omega) | decide

theorem incentive_reaches_nominal (y : Nat) (h : y ≥ 2022) :
    monthlyIncentive y = 70000 ∧ paymentsPerYear * monthlyIncentive y = 770000 := by
  unfold monthlyIncentive paymentsPerYear Cents at *
  (repeat' split) <;> first | omega | (exfalso; omega) | decide

theorem partTime_le_full (p : Physician) (y : Nat) : monthlyAmount p y ≤ monthlyIncentive y := by
  have h0 : 0 ≤ monthlyIncentive y := by
    unfold monthlyIncentive Cents at *
    (repeat' split) <;> first | omega | decide
  unfold monthlyAmount
  split
  · exact h0
  · split
    · exact Int.le_refl _
    · rename_i _ h
      have hf : (0 : Int) < p.fullTimeHours := by simp_all; omega
      apply Int.ediv_le_of_le_mul hf
      have : (p.weeklyHours : Int) ≤ p.fullTimeHours := by omega
      exact Int.mul_le_mul_of_nonneg_left this h0

/-! ## DL 311/1984 -/

/-- Source: DL 311/1984 [corpo] art. 10 n.º 1, 4 (vigor 1900-01-01). Pass/fail outcome; an oral exam (when the
jury considers it necessary) requires convocation at least 15 days in advance. -/
def oralConvocationValid (convocation exam : Date) : Bool := decide (convocation.addDays 15 ≤ exam)

/-- Source: DL 311/1984 [corpo] art. 14 n.º 1-2 (vigor 1900-01-01). A failed candidate may request the new
presential exam within 30 days of the publication of the results; the new exam can be held at most twice. -/
def retakeRequestValid (resultsPublished request : Date) (retakesAlreadyHeld : Nat) : Bool :=
  decide (request ≤ resultsPublished.addDays 30) && decide (retakesAlreadyHeld < 2)

inductive FirstPhaseRepeat | essay | presentialExam | none
  deriving DecidableEq, Repr

/-- Source: DL 311/1984 [corpo] art. 14 n.º 3-4 (vigor 1900-01-01). First-phase candidates who fail: one essay
repetition, then (if failed again) one presential exam, then nothing. -/
def firstPhaseNextRepeat (failedRepeats : Nat) : FirstPhaseRepeat :=
  match failedRepeats with
  | 0 => .essay
  | 1 => .presentialExam
  | _ => .none

/-- Source: DL 311/1984 [corpo] art. 16 n.º 1, 3 (vigor 1900-01-01). Anticipation requires a professional
graduação ≥ 22 valores (input in hundredths, computed under DL 581/80 art. 37). -/
def anticipationEligible (graduacaoHundredths : Nat) : Bool := decide (graduacaoHundredths ≥ 2200)

/-- Source: DL 311/1984 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Passing the anticipated exam places the teacher in
the 1.st salary step from the date of the jury's last decision for the group and phase. -/
def firstStepFrom (lastJuryDecision : Date) : Date := lastJuryDecision

/-- Source: DL 311/1984 [corpo] art. 17 n.º 1 (vigor 1900-01-01). The anticipation request is due within 30 days
of the start of the phase. -/
def anticipationRequestValid (phaseStart request : Date) : Bool := decide (request ≤ phaseStart.addDays 30)

/-- Source: DL 311/1984 [corpo] art. 19 n.º 1-3 (vigor 1900-01-01). Theme list within 90 days of the official
start; essay up to 60 days after the list; withdrawal (to attend the courses) within 90 days of the start;
anticipation authorised at most three times. -/
structure Art19Dates where
  phaseStart : Date
  themesListed : Date
  essayPresented : Option Date
  withdrawal : Option Date
  previousAuthorisations : Nat

def art19ThemesOnTime (a : Art19Dates) : Bool := decide (a.themesListed ≤ a.phaseStart.addDays 90)
def art19EssayOnTime (a : Art19Dates) : Bool :=
  match a.essayPresented with
  | some e => decide (e ≤ a.themesListed.addDays 60)
  | none => false
def art19WithdrawalOnTime (a : Art19Dates) : Bool :=
  match a.withdrawal with
  | some w => decide (w ≤ a.phaseStart.addDays 90)
  | none => false
def art19MayAuthorise (a : Art19Dates) : Bool := decide (a.previousAuthorisations < 3)

end Law.Acts.Varios.P1852
