import Law.Common

/-!
# DL 151/2019 — transfer of STCP (Porto public transport company) to the municipalities, batch 007

## Articles formalized ([decreto])
4 (transfer of the whole share capital, 60 507 813 shares of 5 €, to six municipalities in fixed proportions),
7 (financial obligations assumed by the State: debt, fleet renewal, pension complements, derivatives,
litigation liabilities, with the 2019-12-31 cut-off and the diligence / off-balance conditions of e)),
12 (scope of the pension-complement transfer and the complement formula (1,5 x N x V)/100 capped so that
complement + pension ≤ 650 €), 13 (persons covered), 17 (liquidation of the BPI pension fund within 15 days,
valuation at the last day of the preceding month, State budget covers the shortfall), 18 (STCP 30-day
information duty, ISS monthly file by the 5th business day), 21 (State/AMP/municipalities contract within 60 days
of entry into force), 23 (entry into force 2020-01-01; early provisions the day after publication; deferral of
effects to 30 days after the Tribunal de Contas visto).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* Art. 22 (norma revogatória): a single paragraph with alíneas a)–c), no n.º 2 — used only for the note on
  art. 18 n.º 1.
* Art. 10: STCP's holdings listed in annex II stay with STCP — only the cross-reference of art. 4 n.º 2.
* Art. 11 and art. 14 n.º 7 are cited by arts. 21 and 12 n.º 2 only as references; nothing is computed from them.

## Modelling choices and readings
* Money in integer cents. Art. 12 n.º 3 c): V (retribution at retirement) in cents, N in whole years. The
  statute does not say how to round (1,5 x N x V)/100; the formula is computed as `15 * N * V / 1000`, floored to
  the cent. The 650 € cap is applied by reducing the complement to `max 0 (65000 − pension)`.
* Day periods ("no prazo máximo de k dias a contar de", "k dias após") are `Date.addDays trigger k`: the trigger day
  is excluded and the period ends on the k-th following calendar day; no holiday shift is modelled.
* The publication date (2019-10-11) is the DR date shown with every article of the batch; "dia seguinte ao da
  publicação" is therefore 2019-10-12.
* Business days (art. 18 n.º 2 "5.º dia útil") are not computed: the ISS file date is checked against an input
  giving the 5th business day of the month.
* Judgment facts (art. 7 n.º 1 e) "gestor diligente, criterioso e ordenado", whether the AE grants the complement,
  whether the visto has been obtained) are Bool inputs.

## Findings
none.

## Notes (not findings)
* Art. 4: the six share lots add up exactly to 60 507 813 (`shares_sum_to_capital`), the percentages add up to
  100,00 % (`percentages_sum_to_100`) and each percentage is the share rounded to 0,01 %
  (`percentages_are_rounded_shares`). Nominal capital 302 539 065 € (`nominal_capital`).
* Art. 18 n.º 1 counts the 30 days "nos termos do disposto no n.º 2 do artigo 22.º", but art. 22 has no n.º 2;
  the intended reference is evidently art. 23 n.º 2, which brings art. 18 n.º 1 into force the day after
  publication. The two candidate starting points differ: from 2019-10-12 the period ends 2019-11-11, from the
  general entry into force (2020-01-01) it ends 2020-01-31 (`art18_deadline_readings`). Encoded with the trigger
  as an input; art. 23 n.º 2 is the natural reading.
* Art. 13 n.º 1 c) (STTAMP workers admitted until 2007-10-15) is literally contained in n.º 1 b), which covers every
  STCP worker acquiring the right under his AE (`c_subsumed_by_b`). Read as the exclusive route for STTAMP
  workers, it excludes those admitted after 2007-10-15 (`readings_of_13_differ`); since b) already defers to the
  AE's own conditions, this is a redundancy, not a gap.
* Art. 12 n.º 1 a) says "reformados até 31 de dezembro de 2019", n.º 3 a) "reformados em 31 de dezembro de 2019";
  both encode the status on that date.
* Art. 12 n.º 3 c): where the general-regime pension already reaches 650 € the complement is nil
  (`no_complement_above_cap`); the cap makes the complement non-increasing in the pension.
* Art. 17 n.º 1: the fund must be paid over by 2020-01-16, valued at 2019-12-31 (`art17_dates`). Art. 21's contract
  deadline is 2020-03-01 (2020 is a leap year) (`art21_deadline`).
* Art. 23 n.º 4 defers the effects of the whole decree-law to 30 days after the visto when the contracts lack it on
  2020-01-01; arts. 17, 18 and 21 count from "entrada em vigor", which stays 2020-01-01. Whether those periods are
  also deferred is not said; the module counts from entry into force as written.

## Left out
Art. 7 n.º 1 b) amount (fixed by portaria — input); the content of the AEs and of DL 317/72; annex II.
-/

namespace Law.Acts.DL_151_2019.P007

open Law

/-! ## Art. 4 — transfer of the share capital -/

/-- The six transferee municipalities of art. 4 n.º 1. -/
inductive Municipality
  | gondomar | maia | matosinhos | porto | valongo | vilaNovaDeGaia
  deriving DecidableEq, Repr

open Municipality

def allMunicipalities : List Municipality :=
  [gondomar, maia, matosinhos, porto, valongo, vilaNovaDeGaia]

/-- Source: DL 151/2019 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Total STCP share capital in shares. -/
def totalShares : Nat := 60507813

/-- Source: DL 151/2019 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Nominal value per share, in cents (5 €). -/
def shareNominal : Cents := 500

/-- Source: DL 151/2019 [decreto] art. 4 n.º 1 a)–f) (vigor 1900-01-01). Shares transferred to each municipality. -/
def sharesOf : Municipality → Nat
  | gondomar => 4404969
  | maia => 5814801
  | matosinhos => 7248836
  | porto => 32486644
  | valongo => 3267422
  | vilaNovaDeGaia => 7285141

/-- Source: DL 151/2019 [decreto] art. 4 n.º 1 a)–f) (vigor 1900-01-01). Stated percentage, in hundredths of a percent. -/
def percentOf : Municipality → Nat
  | gondomar => 728
  | maia => 961
  | matosinhos => 1198
  | porto => 5369
  | valongo => 540
  | vilaNovaDeGaia => 1204

/-- Source: DL 151/2019 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The transfer covers all STCP rights and obligations,
including its holdings in other companies, subject to art. 10 (annex II holdings stay with STCP). Holdings kept by STCP
under art. 10 are not transferred. -/
def holdingTransfersWithShares (listedInAnnexII : Bool) : Bool := !listedInAnnexII

theorem shares_sum_to_capital :
    (allMunicipalities.map sharesOf).foldl (· + ·) 0 = totalShares := by decide

theorem percentages_sum_to_100 :
    (allMunicipalities.map percentOf).foldl (· + ·) 0 = 10000 := by decide

/-- Each stated percentage is the exact share ratio rounded to the nearest 0,01 %. -/
theorem percentages_are_rounded_shares :
    ∀ m ∈ allMunicipalities,
      (2 * sharesOf m * 10000 + totalShares) / (2 * totalShares) = percentOf m := by decide

/-- Porto alone holds an absolute majority of the shares. -/
theorem porto_majority : 2 * sharesOf porto > totalShares := by decide

theorem nominal_capital : (totalShares : Int) * shareNominal = 30253906500 := by decide

/-! ## Art. 7 — obligations assumed by the State -/

/-- Source: DL 151/2019 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Cut-off date for the obligations assumed. -/
def cutoff : Date := ⟨2019, 12, 31⟩

/-- Categories of liability in art. 7 n.º 1 a)–e). -/
inductive Liability
  /-- a) financial debt recognised in the balance on 2019-12-31 (and its later charges). -/
  | debt (recognisedAtCutoff : Bool)
  /-- b) fleet renewal and other costs approved in 2017–2019 and in progress, per the plans. -/
  | fleetRenewal (approvalYear : Nat) (inProgress inPlans : Bool)
  /-- c) pension complements of workers retired or in service on 2019-12-31, under the AEs. -/
  | pensionComplement (retiredOrInServiceAtCutoff : Bool)
  /-- d) liabilities from derivative contracts concluded by STCP up to the given date. -/
  | derivatives (contractDate : Date) (definitive : Bool)
  /-- e) other definitive liabilities. -/
  | litigation (definitive : Bool) (diligentManagement : Bool)
      (factsStart factsFormed : Date) (revealedIn2019Balance : Bool)

/-- Source: DL 151/2019 [decreto] art. 7 n.º 1 a)–e) (vigor 1900-01-01). Whether the State assumes the liability.
For e): STCP acted as a diligent manager, the facts formed by the cut-off or started by it (and formed later), and the
liability is not shown in the 2019 balance. -/
def stateAssumes : Liability → Bool
  | .debt r => r
  | .fleetRenewal y p pl => decide (2017 ≤ y ∧ y ≤ 2019) && p && pl
  | .pensionComplement s => s
  | .derivatives d df => decide (d ≤ cutoff) && df
  | .litigation df dil st fo rev =>
      df && dil && (decide (fo ≤ cutoff) || decide (st ≤ cutoff)) && !rev

/-- Source: DL 151/2019 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Assumption of a) and c), recognised in the 2019
balance, is made to cover losses. -/
def coversLosses : Liability → Bool
  | .debt r => r
  | .pensionComplement s => s
  | _ => false

/-- Source: DL 151/2019 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Assuming the a) debt extinguishes the DGTF loans to STCP. -/
def dgtfLoansExtinguished (l : Liability) : Bool :=
  match l with
  | .debt r => stateAssumes (.debt r)
  | _ => false

/-- In e), the start-date limb makes the formation date irrelevant: facts begun by 2019-12-31 qualify however
late they form. -/
theorem litigation_started_before_cutoff (fo st : Date) (h : st ≤ cutoff) :
    stateAssumes (.litigation true true st fo false) = true := by
  simp [stateAssumes, h]

/-- A liability already revealed in the 2019 balance is never assumed under e). -/
theorem litigation_revealed_excluded (df dil : Bool) (st fo : Date) :
    stateAssumes (.litigation df dil st fo true) = false := by
  simp [stateAssumes]

/-! ## Art. 12 — pension complement -/

/-- Source: DL 151/2019 [decreto] art. 12 n.º 3 c) (vigor 1900-01-01). Ceiling on complement + pension: 650 €. -/
def pensionCap : Cents := 65000

/-- Source: DL 151/2019 [decreto] art. 12 n.º 3 c) (vigor 1900-01-01). Uncapped complement (1,5 x N x V)/100, N years of
seniority, V retribution at retirement (cents), floored to the cent. -/
def rawComplement (n : Nat) (v : Cents) : Cents := 15 * (n : Int) * v / 1000

/-- Source: DL 151/2019 [decreto] art. 12 n.º 3 c) (vigor 1900-01-01). Complement payable: the formula, reduced so that
complement + general-regime pension never exceeds 650 €. -/
def complement (n : Nat) (v pension : Cents) : Cents :=
  min (rawComplement n v) (max 0 (pensionCap - pension))

theorem complement_plus_pension_le_cap (n : Nat) (v p : Cents) (hp : p ≤ pensionCap) :
    complement n v p + p ≤ pensionCap := by
  unfold complement pensionCap at *; unfold Cents at *; omega

theorem complement_nonneg (n : Nat) (v p : Cents) (hv : 0 ≤ v) : 0 ≤ complement n v p := by
  unfold complement rawComplement pensionCap; unfold Cents at *
  have : 0 ≤ 15 * (n : Int) * v := Int.mul_nonneg (by omega) hv
  have : 0 ≤ 15 * (n : Int) * v / 1000 := Int.ediv_nonneg this (by decide)
  omega

theorem no_complement_above_cap (n : Nat) (v p : Cents) (hv : 0 ≤ v) (hp : pensionCap ≤ p) :
    complement n v p = 0 := by
  have := complement_nonneg n v p hv
  unfold complement pensionCap at *; unfold Cents at *; omega

/-- A higher pension never increases the complement. -/
theorem complement_antitone_pension (n : Nat) (v p q : Cents) (h : p ≤ q) :
    complement n v q ≤ complement n v p := by
  unfold complement pensionCap; unfold Cents at *; omega

/-- More seniority never lowers the complement. -/
theorem complement_monotone_seniority (n m : Nat) (v p : Cents) (hv : 0 ≤ v) (h : n ≤ m) :
    complement n v p ≤ complement m v p := by
  unfold complement rawComplement; unfold Cents at *
  have : 15 * (n : Int) * v ≤ 15 * (m : Int) * v :=
    Int.mul_le_mul_of_nonneg_right (by omega) hv
  have : 15 * (n : Int) * v / 1000 ≤ 15 * (m : Int) * v / 1000 := Int.ediv_le_ediv (by decide) this
  omega

example : complement 30 100000 40000 = 25000 := by decide  -- 45 % of 1 000 € = 450 €, cut to 250 €
example : complement 10 100000 40000 = 15000 := by decide  -- 150 €, under the cap

/-- Which responsibilities chapter II transfers (art. 12 n.º 1 and n.º 2). -/
inductive TransferredResp
  | formed      -- n.º 1 a): complements of workers retired by 2019-12-31
  | inFormation -- n.º 1 b): complements of workers in service on 2019-12-31
  | deathGrant  -- n.º 2: complementary death grant, ex-Caixa de Previdência (DL 317/72)
  deriving DecidableEq, Repr

/-- Source: DL 151/2019 [decreto] art. 12 n.º 1 a)–b) and n.º 2 (vigor 1900-01-01). Classification of an STCP person's
responsibility: retired at the cut-off → formed; in service → in formation; ex-Caixa coverage → death-grant financing. -/
def transferredResps (retiredAtCutoff inServiceAtCutoff exCaixa : Bool) : List TransferredResp :=
  (if retiredAtCutoff then [.formed] else []) ++
  (if inServiceAtCutoff then [.inFormation] else []) ++
  (if exCaixa then [.deathGrant] else [])

/-! ## Art. 13 — persons covered -/

/-- The three company agreements of art. 12 n.º 3 d). -/
inductive Agreement
  | fectrans | speue | sttamp
  deriving DecidableEq, Repr

structure Person where
  /-- receiving an STCP complement on 2019-12-31 -/
  beneficiaryAtCutoff : Bool
  /-- STCP worker on 2019-12-31 -/
  workerAtCutoff : Bool
  agreement : Agreement
  admission : Date
  /-- acquires the right after 2019-12-31 by old-age or invalidity retirement, under the AE conditions -/
  acquiresRightUnderAE : Bool
  /-- pensioner from STCP on 2019-12-31 -/
  pensionerAtCutoff : Bool
  /-- covered by the ex-Caixa de Previdência do Pessoal dos Serviços de Transportes Coletivos do Porto -/
  exCaixa : Bool

/-- Source: DL 151/2019 [decreto] art. 13 n.º 1 c) (vigor 1900-01-01). STTAMP admission cut-off. -/
def sttampAdmissionCutoff : Date := ⟨2007, 10, 15⟩

def coveredB (p : Person) : Bool := p.workerAtCutoff && p.acquiresRightUnderAE

def coveredC (p : Person) : Bool :=
  p.workerAtCutoff && p.agreement == .sttamp && decide (p.admission ≤ sttampAdmissionCutoff)
    && p.acquiresRightUnderAE

/-- Source: DL 151/2019 [decreto] art. 13 n.º 1 a)–c) (vigor 1900-01-01). Persons covered by the complement transfer
(literal reading: union of a), b), c)). -/
def coveredComplement (p : Person) : Bool := p.beneficiaryAtCutoff || coveredB p || coveredC p

/-- Alternative reading: c) is the only route for STTAMP workers. -/
def coveredComplementSttampExclusive (p : Person) : Bool :=
  p.beneficiaryAtCutoff || (p.agreement != .sttamp && coveredB p) || coveredC p

/-- Source: DL 151/2019 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Persons covered by the death-grant transfer of
art. 12 n.º 2: STCP pensioners on 2019-12-31 and serving workers, who were covered by the ex-Caixa. -/
def coveredDeathGrant (p : Person) : Bool := (p.pensionerAtCutoff || p.workerAtCutoff) && p.exCaixa

theorem c_subsumed_by_b (p : Person) : coveredC p = true → coveredB p = true := by
  simp [coveredC, coveredB]; intro h1 _ _ h4; exact ⟨h1, h4⟩

theorem readings_of_13_differ :
    ∃ p : Person, coveredComplement p = true ∧ coveredComplementSttampExclusive p = false :=
  ⟨{ beneficiaryAtCutoff := false, workerAtCutoff := true, agreement := .sttamp,
     admission := ⟨2010, 1, 1⟩, acquiresRightUnderAE := true, pensionerAtCutoff := false,
     exCaixa := false }, by decide⟩

/-! ## Art. 23 — entry into force -/

/-- Source: DL 151/2019 [decreto] art. 23 n.º 1 (vigor 2019-12-28). General entry into force. -/
def entryIntoForce : Date := ⟨2020, 1, 1⟩

/-- Publication date of the decree-law in the DR (2019-10-11, as shown with the act). -/
def publication : Date := ⟨2019, 10, 11⟩

/-- Source: DL 151/2019 [decreto] art. 23 n.º 2 and n.º 3 (vigor 2019-12-28). Art. 18 n.º 1, art. 2 n.º 3, art. 3 n.º 6
and art. 8 n.º 2 enter into force the day after publication. -/
def earlyEntryIntoForce : Date := publication.addDays 1

/-- Source: DL 151/2019 [decreto] art. 23 n.º 4 (vigor 2019-12-28). Date from which the decree-law produces effects:
if the contracts of n.º 3 do not meet the efficacy conditions (e.g. Tribunal de Contas visto) on 2020-01-01, 30 days
after the visto is obtained; otherwise 2020-01-01. `none` while the visto is still pending. -/
def effectsDate (conditionsMetOnEntry : Bool) (vistoDate : Option Date) : Option Date :=
  if conditionsMetOnEntry then some entryIntoForce
  else vistoDate.map (·.addDays 30)

theorem early_entry_date : earlyEntryIntoForce = ⟨2019, 10, 12⟩ := by decide +kernel

/-- With the visto on 2020-02-10 the effects start 2020-03-11, after the art. 21 contract deadline (2020-03-01). -/
theorem late_visto_effects_after_art21_deadline :
    effectsDate false (some ⟨2020, 2, 10⟩) = some ⟨2020, 3, 11⟩ := by decide

/-! ## Art. 17 — liquidation of the pension fund and budget support -/

/-- Source: DL 151/2019 [decreto] art. 17 n.º 1 (vigor 1900-01-01). The fund manager delivers the whole fund to CGA
within 15 days of entry into force. -/
def fundDeliveryDeadline : Date := entryIntoForce.addDays 15

/-- Source: DL 151/2019 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Valuation at market value on the last day of the
month immediately preceding entry into force. -/
def fundValuationDate : Date :=
  if entryIntoForce.m = 1 then ⟨entryIntoForce.y - 1, 12, 31⟩
  else ⟨entryIntoForce.y, entryIntoForce.m - 1, Date.daysInMonth entryIntoForce.y (entryIntoForce.m - 1)⟩

/-- Source: DL 151/2019 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Delivery is timely when made (in cash or Portuguese
public-debt securities) by the deadline. -/
def fundDeliveryTimely (delivery : Date) (cashOrPublicDebt : Bool) : Bool :=
  cashOrPublicDebt && decide (delivery ≤ fundDeliveryDeadline)

/-- Source: DL 151/2019 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The Adesão n.º 24 contract is extinct once the
manager has fully complied with n.º 1. -/
def adhesionContractExtinct (fullyComplied : Bool) : Bool := fullyComplied

/-- Source: DL 151/2019 [decreto] art. 17 n.º 4 (vigor 1900-01-01). CGA charges not covered by the transferred assets
are borne in full by the State budget. -/
def stateBudgetShare (charges fundAssets : Cents) : Cents := max 0 (charges - fundAssets)

/-- Fund assets (exclusively allocated, n.º 2) plus the budget share always cover the charges. -/
theorem charges_fully_covered (c a : Cents) : c ≤ min c a + stateBudgetShare c a := by
  unfold stateBudgetShare; unfold Cents at *; omega

theorem art17_dates :
    fundDeliveryDeadline = ⟨2020, 1, 16⟩ ∧ fundValuationDate = ⟨2019, 12, 31⟩ := by decide +kernel

/-! ## Art. 18 — information duties -/

/-- Source: DL 151/2019 [decreto] art. 18 n.º 1 (vigor 1900-01-01). STCP must supply ISS with the data within 30 days
of the trigger. The text points to "n.º 2 do artigo 22.º", which does not exist; the trigger is an input (natural
reading: the early entry into force of art. 23 n.º 2). -/
def stcpInfoDeadline (trigger : Date) : Date := trigger.addDays 30

def stcpInfoTimely (trigger delivery : Date) : Bool := decide (delivery ≤ stcpInfoDeadline trigger)

/-- Source: DL 151/2019 [decreto] art. 18 n.º 2 (vigor 1900-01-01). ISS sends CGA the monthly file by the 5th business
day of the month (that date is an input). -/
def issFileTimely (fifthBusinessDay sent : Date) : Bool := decide (sent ≤ fifthBusinessDay)

theorem art18_deadline_readings :
    stcpInfoDeadline earlyEntryIntoForce = ⟨2019, 11, 11⟩ ∧
    stcpInfoDeadline entryIntoForce = ⟨2020, 1, 31⟩ := by decide +kernel

/-- Under the art. 23 n.º 2 reading the data reach ISS before ISS takes over the complements on 2020-01-01. -/
theorem art18_early_reading_before_takeover : stcpInfoDeadline earlyEntryIntoForce < entryIntoForce := by decide

/-! ## Art. 21 — contract between State, AMP and municipalities -/

/-- Source: DL 151/2019 [decreto] art. 21 (vigor 1900-01-01). The State, AMP and the six municipalities conclude the
contract of art. 10 n.º 6 RJSPTP within 60 days of entry into force. -/
def contractDeadline : Date := entryIntoForce.addDays 60

def contractTimely (signed : Date) : Bool := decide (signed ≤ contractDeadline)

theorem art21_deadline : contractDeadline = ⟨2020, 3, 1⟩ := by decide +kernel

end Law.Acts.DL_151_2019.P007
