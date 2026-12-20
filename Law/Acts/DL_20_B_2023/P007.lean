import Law.Common
import Law.Prazos.Counting

/-!
# DL 20-B/2023: extraordinary rent support and temporary mortgage-interest bonus

## Articles formalized
* 3 (âmbito): contracts celebrated up to 15 March 2023 (n.º 1); the lease extension of n.º 2 (new lease after the
  landlord ended the previous one, same tenant, same dwelling, permanent home and tax domicile).
* 4 (beneficiários): the four cumulative conditions of n.º 1; the non-filer routes of n.º 2 (social-security work
  income or one of the benefits a)-h)) and n.º 3 (CGA pensions, FCT voluntary social insurance), with the monthly
  ceiling of n.º 4 (1/14 of the sixth-bracket ceiling); n.º 5 (each co-holder may benefit).
* 5 (rendimento): annual income (n.º 1 + additions of n.º 3), couples under joint or separate taxation (n.º 2),
  monthly household income 1/14 of the annual total (n.º 4) or the three preceding months (n.º 5-6).
* 6 (modelo do apoio): rent minus 35 % of monthly income, minus other IHRU support, capped at 200 euros;
  paid by day 20; paid semestrally when under 20 euros.
* 8 (procedimento): annual transmission by 15 November; triggers for prior validation (n.º 6); validation rules
  for rent (n.º 12) and income (n.º 14); 30-day validation period (n.º 10); recalculation sent by day 5,
  retroactive to January (n.º 15).
* 9 (elementos de informação): the transmission filter (n.º 1 a), n.º 2) and the yearly dates (30 Oct, 15 Oct).
* 10 (comunicação): AT notice within 5 dias úteis of the IHRU transmission (itself by 15 November).
* 10-A (reclamações): 60 days from the notice; evidence until the last dia útil of March; recalculation by day 5,
  retroactive to the change.
* 12 (transitória 2023): first payment back to 1 January 2023; the chain of three 10-dia-útil periods.
* 13 (bonus scope): HPP credit under DL 74-A/2017, variable rate (or mixed in variable period), <= 250 000 euros.
* 14 (requisitos): regular instalments, income ceiling or a > 20 % drop, financial wealth <= 62 IAS.
* 14-A: enhanced diligence when the effort rate is >= 100 %.
* 15 (pedido): reply within 10 dias úteis; bonus from the next instalment; maintenance needs regular payment.
* 16 (bonificação): applies at index >= 3 %; base = index - 3 %; 100 % / 75 % by effort rate; 10-euro floor.
* 17: annual cap of 800 euros per contract.
* 19 (operacionalização): protocol within 15 dias úteis; no fees; first payment back to the eligibility month.
* 25 (vigência): in force the day after publication (22 March 2023); arts. 3-12 until 31 Dec 2028,
  arts. 13-21-A until 31 Dec 2024.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). The sixth-bracket ceiling of CIRS art. 68 n.º 1, the
  quociente familiar (CIRS, not in this batch), the IAS and the effort rate of DL 80-A/2022 art. 4 (art. 15 n.º 3)
  are parameters / inputs.
* Effort rate (art. 4 n.º 1 d)): annual charges >= 35 % of annual income, compared by cross-multiplication;
  annual rent charges are 12 monthly rents.
* Monthly income (art. 6 n.º 3) is held exactly as 42 x monthly income (`mi42`): 3 x annual total for the IRS route
  (1/14, art. 5 n.º 4) and 14 x the three-month total for the social-security / CGA / FCT routes (n.º 5-6, read as
  the three-month average). The support is then exact in units of 1/4 200 000 cent (`S`). The statute never rounds.
* Art. 6: the gap of n.º 3 is floored at 0; then n.º 4 deducts other IHRU support; then n.º 5 caps at 200 euros
  (reading A, the text order). Reading B (cap first, deduct after) gives a smaller or equal amount (`readingB_le_A`)
  and differs, e.g., for a 400-euro gap with 100 euros of other support (`readings_differ`).
* Art. 8 n.º 6 b) "renda superior aos rendimentos": monthly rent > monthly income (1/14 of annual).
* Art. 10-A n.º 1 (60 days before IHRU): counted under CPA art. 87 (`Law.Prazos.cpaEnd`), an administrative period.
  Dias úteis (arts. 10, 12, 15, 19) are counted with `addC Cal.biz`, start day excluded.
* Art. 14 n.º 3 (several borrowers "conjuntamente"): the inputs are the borrowers' aggregated figures.
* Art. 16 n.º 6 "será este o valor": read as a floor of 10 euros (reading A). Read as "the computed amount stays"
  (reading B) the clause is void. The bonus amount in euros needs the outstanding capital, which the text does not
  give; the input `excessInterest` is the monthly interest at the rate (index - 3 %).
* Art. 25 dates are on article numbers (14-A counted as 14, 21-A as 21).

## Findings
* `quebra_branch_dead`: depends on the reading. Art. 14 n.º 1 c) admits borrowers whose income is
  above the sixth-bracket ceiling if a drop of more than 20 % brings it under the ceiling, but the
  chapeau of n.º 1 asks for «beneficiários, nos termos do artigo 4.º», and art. 4 n.º 1 c) requires
  an annual income up to the same ceiling.
  - cumulative: the income test of art. 4 also applies, so for an IRS filer, with the same income in
    both tests, the drop branch can never be used. It stays reachable for non-filers (art. 4
    n.º 2-3) with an older assessment above the ceiling (`quebra_branch_live_nonfiler`);
  - art. 14 as a special rule: n.º 1 c) sets the income test of this support, with its own
    definition of income in n.º 2 («Para efeitos do presente apoio»), and replaces that of art. 4.
    The drop branch then works, and there is no defect.
  The theorem encodes the first. Art. 14 lapsed on 31 December 2024 (art. 25 n.º 3).

## Notes (not findings)
* `threshold_cliff`, `cliff_example`: the eligibility threshold (35 % of annual income, 12 rents) and the support
  formula (35 % of 1/14 of annual income) use different bases. At exactly 35 % effort the support is rent/7 (up to
  the 200 euro cap), and just under 35 % it is 0. After the support the household pays 35 % of 1/14, i.e. 30 % of annual
  income in yearly terms.
* `art3_n2_not_transmitted`: art. 9 n.º 1 a) sends to IHRU only contracts that started up to 15 March 2023, so a lease
  under art. 3 n.º 2 (celebrated later) is never in the automatic flow of art. 8 n.º 1. Art. 10-A n.º 2 (evidence by the
  last dia útil of March) is the path left open (`art10A_n2_open`).
* `validation_never_raises`: art. 8 n.º 12 and 14 accept only declarations at or under the AT rent and at or above the
  official income. Support recomputed on validated data is never above the support on the entities' own figures.
* `bonus_cliff_at_3`: under reading A of art. 16 n.º 6, an index of exactly 3 % gives a zero base and still a 10-euro
  bonus (n.º 1 says "igual ou superior"). `bonus_cliff_at_50`: the step from 75 % to 100 % at a 50 % effort rate.
* `annual_cap`: any sequence of monthly bonuses paid under art. 17 adds up to at most 800 euros a year.
* `bonus_regime_lapsed`: arts. 13-19 lapsed on 31 Dec 2024 (art. 25 n.º 3) and are not in force at the DB snapshot.
  Art. 12 is the spent 2023 transitional rule. Both are still encoded.

## Left out
Art. 8 n.º 1, 3-5, 7-9, 11, 13 and art. 19 n.º 1 (competence and funding), art. 9 n.º 5-6 and art. 10 n.º 4
(information duties without a decidable condition), art. 5-B (referred to in arts. 6 and 9, not in this batch),
the content of DL 80-A/2022 art. 4 and DL 74-A/2017.
-/

namespace Law.Acts.DL_20_B_2023.P007

open Law Law.Prazos

/-- Days since the epoch for a date (shorthand). -/
def day (y m d : Nat) : Nat := Date.toDays ⟨y, m, d⟩

/-! ## Article 25: entry into force and lapse -/

/-- Source: DL 20-B/2023 [corpo] art. 25 n.º 1 (vigor 1900-01-01). In force "no dia seguinte ao da sua publicação"
(published in DR of 2023-03-22): 2023-03-23. -/
def entryIntoForce : Date := ⟨2023, 3, 23⟩

/-- Source: DL 20-B/2023 [corpo] art. 25 n.º 2-3 (vigor 1900-01-01). Article `art` is in force on `d`: from entry into
force, arts. 3-12 until 31 Dec 2028, arts. 13-21(-A) until 31 Dec 2024. -/
def inForce (art : Nat) (d : Date) : Bool :=
  decide (entryIntoForce ≤ d) &&
  (if 3 ≤ art ∧ art ≤ 12 then decide (d ≤ ⟨2028, 12, 31⟩)
   else if 13 ≤ art ∧ art ≤ 21 then decide (d ≤ ⟨2024, 12, 31⟩)
   else true)

/-- The mortgage-bonus chapter (arts. 13-21-A) has lapsed at the DB snapshot; the rent support is still in force. -/
theorem bonus_regime_lapsed :
    (∀ a, 13 ≤ a → a ≤ 21 → inForce a snapshot = false) ∧ inForce 6 snapshot = true := by
  refine ⟨fun a h1 h2 => ?_, by decide⟩
  simp only [inForce]
  have : ¬ (3 ≤ a ∧ a ≤ 12) := by omega
  have h : (13 ≤ a ∧ a ≤ 21) := ⟨h1, h2⟩
  simp [this, h]; decide

/-! ## Article 3: scope -/

/-- A contract as far as art. 3 is concerned (dates as day numbers). -/
structure Contract where
  celebrated : Nat
  started : Nat
  isLease : Bool
  /-- n.º 2: the previous lease ended on the landlord's initiative (proved). -/
  prevEndedByLandlord : Bool
  /-- n.º 2: same tenant and same dwelling as the previous lease. -/
  sameTenantAndDwelling : Bool
  /-- n.º 2: permanent home and tax domicile of the tenant. -/
  permanentHomeAndDomicile : Bool

/-- Source: DL 20-B/2023 [corpo] art. 3 n.º 1 (vigor 2024-07-03). Cut-off date: 15 March 2023. -/
def cutoff : Nat := day 2023 3 15

/-- Source: DL 20-B/2023 [corpo] art. 3 n.º 1-2 (vigor 2024-07-03). The contract is in scope: celebrated up to
15 March 2023 (n.º 1), or a later lease replacing one ended by the landlord, same tenant, same dwelling, permanent home
and tax domicile (n.º 2). -/
def inScope (c : Contract) : Bool :=
  decide (c.celebrated ≤ cutoff) ||
  (c.isLease && decide (cutoff < c.celebrated) && c.prevEndedByLandlord && c.sameTenantAndDwelling &&
    c.permanentHomeAndDomicile)

/-! ## Article 4: beneficiaries -/

/-- Social-security bases of art. 4 n.º 2 (work income declared to social security, or benefits a)-h)). -/
inductive SSBasis where
  | workIncome
  | pension            -- a) velhice, sobrevivência, invalidez, social
  | unemployment       -- b)
  | parenthood         -- c)
  | sickness (months : Nat)  -- d) doença / doença profissional, with the attribution period in months
  | rsi                -- e)
  | psi                -- f)
  | csi                -- g)
  | informalCarer      -- h)

/-- Source: DL 20-B/2023 [corpo] art. 4 n.º 2 a)-h) (vigor 2023-11-10). Whether a basis qualifies; sickness benefits
only with an attribution period "não inferior a um mês". -/
def SSBasis.qualifies : SSBasis → Bool
  | .sickness m => decide (1 ≤ m)
  | _ => true

/-- How the household qualifies. -/
inductive Route where
  /-- n.º 1: IRS filer, with annual income (art. 5). -/
  | irs (annualIncome : Cents)
  /-- n.º 2: not obliged to file IRS; social-security basis; monthly income total. -/
  | ss (basis : SSBasis) (monthlyIncome : Cents)
  /-- n.º 3: not obliged to file IRS; CGA pensions or FCT voluntary social insurance; monthly income total. -/
  | cgaFct (monthlyIncome : Cents)

/-- Inputs of art. 4 common to all routes. -/
structure Household where
  taxResidentPT : Bool
  /-- n.º 1 b): registered first-home lease/sublease, or a loan for purchase, works or construction of HPP. -/
  hasQualifyingContract : Bool
  /-- n.º 1 d): annual income used for the effort rate. -/
  annualIncome : Cents
  /-- n.º 1 d): annual charges (rents or loan instalments). -/
  annualCharges : Cents

/-- Source: DL 20-B/2023 [corpo] art. 4 n.º 1 d) (vigor 2023-11-10). Effort rate >= 35 % of annual income. -/
def effortAtLeast35 (charges income : Cents) : Bool := decide (35000 * income ≤ charges * 100000)

/-- Source: DL 20-B/2023 [corpo] art. 4 n.º 1-4 (vigor 2023-11-10). Beneficiary: a), b), d) always; c) annual income
<= sixth-bracket ceiling `c6` for filers; for the non-filer routes of n.º 2-3, a qualifying basis and monthly income
<= 1/14 of `c6` (n.º 4). -/
def beneficiary (c6 : Cents) (h : Household) : Route → Bool
  | .irs y => h.taxResidentPT && h.hasQualifyingContract && decide (y ≤ c6) &&
      effortAtLeast35 h.annualCharges h.annualIncome
  | .ss b m => h.taxResidentPT && h.hasQualifyingContract && b.qualifies && decide (14 * m ≤ c6) &&
      effortAtLeast35 h.annualCharges h.annualIncome
  | .cgaFct m => h.taxResidentPT && h.hasQualifyingContract && decide (14 * m ≤ c6) &&
      effortAtLeast35 h.annualCharges h.annualIncome

/-- Source: DL 20-B/2023 [corpo] art. 4 n.º 5 (vigor 2023-11-10). With several registered holders of the lease, each
holder may benefit: the list of beneficiaries is the holders who qualify individually. -/
def coHolderBeneficiaries (c6 : Cents) (holders : List (Household × Route)) : List (Household × Route) :=
  holders.filter (fun p => beneficiary c6 p.1 p.2)

/-! ## Article 5: income -/

/-- Additions of art. 5 n.º 3 a)-d). -/
structure Additions where
  liberatoryNotAggregated : Cents
  art12A : Cents
  foreignExempt : Cents
  modelo43 : Cents

def Additions.total (a : Additions) : Cents :=
  a.liberatoryNotAggregated + a.art12A + a.foreignExempt + a.modelo43

/-- Source: DL 20-B/2023 [corpo] art. 5 n.º 1 and n.º 3 a)-d) (vigor 2023-11-10). Annual income of a single taxpayer:
the total income for rate determination plus the additions. -/
def annualSingle (rendTaxa : Cents) (a : Additions) : Cents := rendTaxa + a.total

/-- Source: DL 20-B/2023 [corpo] art. 5 n.º 2 a)-b) and n.º 3 (vigor 2023-11-10). Married or unido de facto: the
quociente familiar `qf` is applied to the joint total (a), or to the sum of the two separate totals (b). The additions
of n.º 3 are included before division (reading); division floors to the cent. -/
def annualCouple (qf : Nat) (joint : Bool) (jointTotal t1 t2 : Cents) (a : Additions) : Cents :=
  ((if joint then jointTotal else t1 + t2) + a.total) / (qf : Int)

/-- Source: DL 20-B/2023 [corpo] art. 5 n.º 4-6 (vigor 2023-11-10). Monthly household income, times 42 (exact):
1/14 of the annual IRS total (n.º 4), or the three preceding months apurados by social security / CGA / FCT (n.º 5-6),
read as their average. -/
def monthly42 : Route → Int
  | .irs y => 3 * y
  | .ss _ m3 => 14 * m3      -- m3 here is the three-month total
  | .cgaFct m3 => 14 * m3

/-! ## Article 6: amount of the rent support -/

/-- Scale of the exact support: 42 (monthly-income denominator) x 100 000 (milli-percent). -/
def S : Int := 4200000

def pos (x : Int) : Int := max 0 x
def capAt (c x : Int) : Int := min c x

/-- Source: DL 20-B/2023 [corpo] art. 6 n.º 3 (vigor 2023-11-10). Difference between the monthly rent and 35 % of the
monthly income, in units of 1/S cent (may be negative). -/
def gap (rent : Cents) (mi42 : Int) : Int := rent * S - 35000 * mi42

/-- Source: DL 20-B/2023 [corpo] art. 6 n.º 5 (vigor 2023-11-10). Monthly cap: 200 euros. -/
def capCents : Cents := 20000

/-- Source: DL 20-B/2023 [corpo] art. 6 n.º 1, 3, 4, 5 (vigor 2023-11-10). Monthly support (reading A, text order):
gap floored at 0, minus other IHRU rent support, floored at 0, capped at 200 euros. Units of 1/S cent. -/
def support (rent : Cents) (mi42 : Int) (otherIHRU : Cents) : Int :=
  capAt (capCents * S) (pos (pos (gap rent mi42) - otherIHRU * S))

/-- Reading B of art. 6 n.º 4-5: cap first, then deduct the other IHRU support. -/
def supportB (rent : Cents) (mi42 : Int) (otherIHRU : Cents) : Int :=
  pos (capAt (capCents * S) (pos (gap rent mi42)) - otherIHRU * S)

theorem support_bounds (r : Cents) (m : Int) (o : Cents) :
    0 ≤ support r m o ∧ support r m o ≤ capCents * S := by
  unfold support capAt pos capCents S
  omega

theorem readingB_le_A (r : Cents) (m : Int) (o : Cents) (ho : 0 ≤ o) : supportB r m o ≤ support r m o := by
  unfold supportB support capAt pos capCents S
  unfold Cents at *
  omega

/-- 400 euro gap, 100 euros other support: reading A pays 200, reading B pays 100. -/
theorem readings_differ :
    support 40000 0 10000 = 20000 * S ∧ supportB 40000 0 10000 = 10000 * S := by decide

/-- Support is monotone in the rent and antitone in income. -/
theorem support_mono (r r' : Cents) (m m' : Int) (o : Cents) (hr : r ≤ r') (hm : m' ≤ m) :
    support r m o ≤ support r' m' o := by
  unfold support capAt pos gap capCents S
  unfold Cents at *
  omega

/-- Note: at an annual effort of exactly 35 % (IRS route), the gap is rent/7 (here rent x 600 000 = rent x S/7). -/
theorem threshold_cliff (rent y : Cents) (h : 12 * rent * 100000 = 35000 * y) :
    gap rent (monthly42 (.irs y)) = rent * 600000 := by
  unfold Cents at *
  simp only [gap, monthly42, S]; omega

/-- A 1 000-euro rent with 35 000 euros income (effort 34.3 %) is not eligible although the formula would give
about 125 euros; at 34 285.71... euros income the effort is 35 %. -/
theorem cliff_example :
    effortAtLeast35 (12 * 100000) 3500000 = false ∧ 0 < gap 100000 (monthly42 (.irs 3500000)) := by decide

/-- Source: DL 20-B/2023 [corpo] art. 6 n.º 2, 6 (vigor 2023-11-10). Paid monthly by day 20, but semestrally when the
amount is positive and under 20 euros. -/
inductive Schedule where | monthlyByDay20 | semestral | none
  deriving DecidableEq, Repr

/-- Source: DL 20-B/2023 [corpo] art. 6 n.º 2, 6 (vigor 2023-11-10). Payment schedule for an amount in 1/S cent. -/
def schedule (amt : Int) : Schedule :=
  if amt ≤ 0 then .none else if amt < 2000 * S then .semestral else .monthlyByDay20

/-! ## Article 8: procedure and validation -/

/-- Source: DL 20-B/2023 [corpo] art. 8 n.º 2 (vigor 2023-11-10). IHRU transmits to social security by 15 November
of year `y`, for monthly payment in year `y + 1`. -/
def transmissionDeadline (y : Nat) : Date := ⟨y, 11, 15⟩

/-- Source: DL 20-B/2023 [corpo] art. 8 n.º 6 a)-b) (vigor 2023-11-10). Prior validation is required when AT flags an
incongruence (a) or the monthly rent exceeds monthly income, 1/14 of annual (b). -/
def needsValidation (incongruence : Bool) (rent annualIncome : Cents) : Bool :=
  incongruence || decide (annualIncome < 14 * rent)

/-- Source: DL 20-B/2023 [corpo] art. 8 n.º 11-12 (vigor 2023-11-10). Declared rent validated when <= the AT annual
rent (receipts, modelo 44 or invoices) divided by 12. -/
def rentValidated (declared atAnnual : Cents) : Bool := decide (12 * declared ≤ atAnnual)

/-- Source: DL 20-B/2023 [corpo] art. 8 n.º 13-14 (vigor 2023-11-10). Declared income validated when >= the amount the
entities apurar. -/
def incomeValidated (declared official : Int) : Bool := decide (official ≤ declared)

/-- Note: support recomputed on validated data never exceeds the support on the validating entities' figures
(AT monthly rent `atAnnual/12`, official monthly income). Stated with `atAnnual = 12 * atRent`. -/
theorem validation_never_raises (decRent atRent : Cents) (decInc offInc : Int) (o : Cents)
    (hr : rentValidated decRent (12 * atRent) = true) (hi : incomeValidated decInc offInc = true) :
    support decRent decInc o ≤ support atRent offInc o := by
  simp [rentValidated, incomeValidated] at hr hi
  exact support_mono _ _ _ _ _ (by omega) hi

/-- Source: DL 20-B/2023 [corpo] art. 8 n.º 10 (vigor 2023-11-10). Validation by AT / social security / CGA / FCT
within 30 days of receiving the information from IHRU. -/
def validationPeriodDays : Nat := 30

/-- Source: DL 20-B/2023 [corpo] art. 8 n.º 15 (vigor 2023-11-10). After a validated recalculation, IHRU tells social
security by day 5 of the month; payments are adjusted retroactively to January. Arrears (positive) or overpayment
(negative) for a recalculation taking effect in month `m` (months 1..m-1 already paid at `old`). -/
def arrears8 (new old : Int) (m : Nat) : Int := (new - old) * ((m - 1 : Nat) : Int)

/-- Source: DL 20-B/2023 [corpo] art. 8 n.º 15 (vigor 2023-11-10). The recalculation reaches social security in time for
month `m` processing if communicated by day 5. -/
def recalcInTime (commDay : Nat) : Bool := decide (commDay ≤ 5)

/-! ## Article 9: transmission by AT -/

/-- Source: DL 20-B/2023 [corpo] art. 9 n.º 1 a) and n.º 2 a)-c) (vigor 2023-11-10). AT sends a tenant's data only for
active permanent-housing leases that started by 15 March 2023, with effort >= 35 %, annual income <= `c6`, and the
holder not listed as non-resident. -/
def atTransmits (c6 : Cents) (c : Contract) (charges income : Cents) (nonResident : Bool) : Bool :=
  c.isLease && decide (c.started ≤ cutoff) && effortAtLeast35 charges income && decide (income ≤ c6) && !nonResident

/-- Source: DL 20-B/2023 [corpo] art. 9 n.º 1, 3, 4 (vigor 2023-11-10). Yearly dates: AT to IHRU by 30 October (n.º 1);
AT to SS/CGA/FCT/IHRU by 15 October when it lacks the income data (n.º 3); SS/CGA/FCT to IHRU by 30 October (n.º 4). -/
def atToIHRU (y : Nat) : Date := ⟨y, 10, 30⟩
/-- Source: DL 20-B/2023 [corpo] art. 9 n.º 3 (vigor 2023-11-10). AT to SS/CGA/FCT/IHRU by 15 October. -/
def atToSS (y : Nat) : Date := ⟨y, 10, 15⟩

/-- Note: a lease brought in by art. 3 n.º 2 (celebrated after 15 March 2023, started no earlier than celebrated) is in
scope but never part of the AT transmission. -/
theorem art3_n2_not_transmitted (c6 : Cents) (c : Contract) (ch inc : Cents) (nr : Bool)
    (hcel : cutoff < c.celebrated) (hstart : c.celebrated ≤ c.started) :
    atTransmits c6 c ch inc nr = false := by
  have : ¬ c.started ≤ cutoff := by omega
  simp [atTransmits, this]

/-! ## Article 10 and 10-A: notice, complaints -/

/-- Source: DL 20-B/2023 [corpo] art. 10 n.º 2 (vigor 2023-11-10). IHRU sends AT the basis and amount by 15 November. -/
def ihruToAT (y : Nat) : Date := ⟨y, 11, 15⟩

/-- Source: DL 20-B/2023 [corpo] art. 10 n.º 3 (vigor 2023-11-10). AT notifies beneficiaries within 5 dias úteis of the
IHRU communication (day `s`). -/
def noticeDeadline (C : Cal) (s : Nat) : Nat := addC C.biz s 5

/-- Source: DL 20-B/2023 [corpo] art. 10-A n.º 1 (vigor 1900-01-01). Complaints within 60 days of the notice (CPA count). -/
def complaintDeadline (C : Cal) (notice : Nat) : Nat := cpaEnd C false notice 60

/-- Source: DL 20-B/2023 [corpo] art. 10-A n.º 2 (vigor 1900-01-01). Households that received no notice may send
evidence until the last dia útil of March of the support year `y`. -/
def lastBizMarch (C : Cal) (y : Nat) : Nat :=
  let e := day y 3 31
  match (List.range 7).find? (fun k => C.biz (e - k)) with
  | some k => e - k
  | none => e

/-- Source: DL 20-B/2023 [corpo] art. 10-A n.º 2 (vigor 1900-01-01). Evidence route open on day `d` for a household
without notice. -/
def evidenceOpen (C : Cal) (y : Nat) (receivedNotice : Bool) (d : Nat) : Bool :=
  !receivedNotice && decide (d ≤ lastBizMarch C y)

/-- An art. 3 n.º 2 tenant gets no notice (not transmitted), so art. 10-A n.º 2 is open to them through the last dia
útil of March. 2025: Monday 31 March. -/
theorem art10A_n2_open : evidenceOpen pt 2025 false (day 2025 3 31) = true := by decide

/-- Source: DL 20-B/2023 [corpo] art. 10-A n.º 4 (vigor 1900-01-01). Recalculation retroactive to the month of the
change `from`, up to month `m`; negative amounts are compensated in later payments. -/
def arrears10A (new old : Int) (fromM m : Nat) : Int := (new - old) * ((m - fromM : Nat) : Int)

/-! ## Article 12: 2023 transitional rule -/

/-- Source: DL 20-B/2023 [corpo] art. 12 n.º 1 (vigor 1900-01-01). The first 2023 payment covers every month from
January up to and including the month `m` of payment. -/
def firstPayment2023 (monthly : Int) (m : Nat) : Int := monthly * (m : Int)

/-- Source: DL 20-B/2023 [corpo] art. 12 n.º 2 a)-d) (vigor 1900-01-01). Deadlines for 2023: AT 10 dias úteis from
entry into force (a); SS 10 dias úteis after receiving the AT data (b); IHRU 10 dias úteis after (c), and the same
deadline to AT (d). Worst case: each step at its deadline. -/
def chain2023 (C : Cal) : Nat × Nat × Nat × Nat :=
  let e := entryIntoForce.toDays
  let a := addC C.biz e 10
  let b := addC C.biz a 10
  let c := addC C.biz b 10
  (a, b, c, c)

/-- The whole 2023 chain is 30 dias úteis from entry into force, for any calendar. -/
theorem chain2023_total (C : Cal) : (chain2023 C).2.2.1 = addC C.biz entryIntoForce.toDays 30 := by
  simp only [chain2023]
  rw [← addC_add, ← addC_add]

/-- With the national calendar: AT by 6 April 2023, last step by 9 May 2023. -/
theorem chain2023_dates :
    Date.ofDays (chain2023 pt).1 = ⟨2023, 4, 6⟩ ∧ Date.ofDays (chain2023 pt).2.2.1 = ⟨2023, 5, 9⟩ := by
  decide +kernel

/-! ## Article 13: scope of the interest bonus -/

/-- Inputs of art. 13 (plus art. 3 n.º 1). -/
structure Loan where
  hppPurpose : Bool          -- acquisition, construction or works on HPP, under DL 74-A/2017
  institutionInPT : Bool     -- credit institution, financial company or branch operating in Portugal
  variableRate : Bool
  mixedInVariablePeriod : Bool
  initialAmount : Cents
  celebrated : Nat

/-- Source: DL 20-B/2023 [corpo] art. 13 a)-b) (vigor 1900-01-01). Eligible loan: HPP credit from an institution in
Portugal, variable rate (or mixed in its variable period), initial amount <= 250 000 euros; and (art. 3 n.º 1)
celebrated up to 15 March 2023. -/
def loanEligible (l : Loan) : Bool :=
  l.hppPurpose && l.institutionInPT && (l.variableRate || l.mixedInVariablePeriod) &&
  decide (l.initialAmount ≤ 25000000) && decide (l.celebrated ≤ cutoff)

/-! ## Article 14: borrower requirements -/

/-- Source: DL 20-B/2023 [corpo] art. 14 n.º 1 c) (vigor 2023-10-12). Income test: annual income <= `c6`, or above it
with a drop of more than 20 % (current < 80 % of previous) that brings it to <= `c6`. -/
def incomeTest14 (c6 prev current : Cents) : Bool :=
  decide (prev ≤ c6) || (decide (c6 < prev) && decide (current * 100 < prev * 80) && decide (current ≤ c6))

/-- Source: DL 20-B/2023 [corpo] art. 14 n.º 2 (vigor 2023-10-12). Not eligible with financial wealth above 62 IAS. -/
def wealthOk (ias wealth : Cents) : Bool := decide (wealth ≤ 62 * ias)

/-- Source: DL 20-B/2023 [corpo] art. 14 n.º 1 a), c), n.º 2, n.º 3 (vigor 2023-10-12). Eligible borrower: beneficiary
under art. 4, regular instalments, the income test (previous = last assessment, art. 14 n.º 2 measure), wealth <= 62
IAS; figures aggregated over all borrowers (n.º 3). -/
def borrowerEligible (c6 ias : Cents) (h : Household) (r : Route) (regular : Bool)
    (prev current wealth : Cents) : Bool :=
  beneficiary c6 h r && regular && incomeTest14 c6 prev current && wealthOk ias wealth

/-- Finding that depends on the reading: if the income test of art. 4 also applies, then for an IRS
filer with the same income in both tests the drop branch of art. 14 n.º 1 c) changes nothing. If
art. 14 n.º 1 c) replaces that test, the branch works. -/
theorem quebra_branch_dead (c6 ias : Cents) (h : Household) (y : Cents) (regular : Bool) (cur w : Cents) :
    borrowerEligible c6 ias h (.irs y) regular y cur w =
      (beneficiary c6 h (.irs y) && regular && decide (y ≤ c6) && wealthOk ias w) := by
  by_cases hy : y ≤ c6
  · simp [borrowerEligible, incomeTest14, hy]
  · simp [borrowerEligible, beneficiary, incomeTest14, hy]

/-- The drop branch is reachable for a non-filer (art. 4 n.º 2) with an older assessment above the ceiling. -/
theorem quebra_branch_live_nonfiler :
    borrowerEligible 100 1 ⟨true, true, 0, 0⟩ (.ss .workIncome 1) true 200 50 0 = true := by decide

/-- Source: DL 20-B/2023 [corpo] art. 14-A (vigor 2023-10-12). Enhanced diligence (documents, and notice that the
supervisors may access the information) when the effort rate is >= 100 %. -/
def enhancedDiligence (effort : Rate) : Bool := decide (100000 ≤ effort)

/-! ## Article 15: request -/

/-- Source: DL 20-B/2023 [corpo] art. 15 n.º 4 (vigor 1900-01-01). The institution replies within 10 dias úteis of the
complete request (received on day `s`). -/
def replyDeadline (C : Cal) (s : Nat) : Nat := addC C.biz s 10

/-- Source: DL 20-B/2023 [corpo] art. 15 n.º 5 (vigor 1900-01-01). The bonus applies from the instalment immediately
after the communication (day `c`), given the instalment dates. -/
def firstBonifiedInstalment (instalments : List Nat) (c : Nat) : Option Nat := instalments.find? (fun d => c < d)

/-- Source: DL 20-B/2023 [corpo] art. 15 n.º 6 (vigor 1900-01-01). The bonus is kept only while instalments are paid. -/
def bonusKept (regular : Bool) : Bool := regular

/-! ## Article 16-17: the bonus -/

/-- Source: DL 20-B/2023 [corpo] art. 16 n.º 5 a)-b) (vigor 2023-10-12). Share of the base: 100 % at effort >= 50 %,
75 % at 35 % <= effort < 50 %, otherwise none. -/
def bonusShare (effort : Rate) : Int :=
  if 50000 ≤ effort then 100 else if 35000 ≤ effort then 75 else 0

/-- Source: DL 20-B/2023 [corpo] art. 16 n.º 1, 3, 5 (vigor 2023-10-12). Bonified rate (milli-percent x 100): share of
(index - 3 %) when the index is >= 3 %. -/
def bonusRate (index effort : Rate) : Int :=
  if 3000 ≤ index then (index - 3000) * bonusShare effort else 0

/-- Source: DL 20-B/2023 [corpo] art. 16 n.º 1, 5, 6 (vigor 2023-10-12). Monthly bonus in 1/100 cent: share of the
monthly interest at rate (index - 3 %) (`excessInterest`, cents), with the 10-euro floor of n.º 6 (reading A) whenever
the bonus applies. -/
def monthlyBonus (index effort : Rate) (excessInterest : Cents) : Int :=
  if 3000 ≤ index ∧ 35000 ≤ effort then
    (if excessInterest * bonusShare effort < 100000 then 100000 else excessInterest * bonusShare effort)
  else 0

/-- Note: at an index of exactly 3 % the base is zero and the bonus is 10 euros; just below it is zero. -/
theorem bonus_cliff_at_3 (e : Rate) (he : 35000 ≤ e) :
    monthlyBonus 3000 e 0 = 100000 ∧ monthlyBonus 2999 e 0 = 0 := by
  simp [monthlyBonus, he]

/-- Note: the share jumps from 75 % to 100 % at a 50 % effort rate. -/
theorem bonus_cliff_at_50 : bonusShare 49999 = 75 ∧ bonusShare 50000 = 100 := by decide

theorem monthlyBonus_floor (i e : Rate) (x : Cents) (hi : 3000 ≤ i) (he : 35000 ≤ e) :
    100000 ≤ monthlyBonus i e x := by
  simp only [monthlyBonus, hi, he, and_self, if_true]
  generalize x * bonusShare e = v
  unfold Cents Rate at *
  split <;> omega

/-- Source: DL 20-B/2023 [corpo] art. 17 (vigor 2023-10-12). Annual cap per contract: 800 euros (in 1/100 cent). -/
def annualCap : Int := 8000000

/-- Source: DL 20-B/2023 [corpo] art. 17 (vigor 2023-10-12). Paying a year of monthly bonuses: each payment is cut so
that the year total stays within the cap; `paid` is what was paid earlier in the year. -/
def payYear (paid : Int) : List Int → List Int
  | [] => []
  | b :: bs =>
    let p := capAt (pos (annualCap - paid)) (pos b)
    p :: payYear (paid + p) bs

theorem payYear_sum (paid : Int) (bs : List Int) (h : paid ≤ annualCap) :
    paid + (payYear paid bs).foldr (· + ·) 0 ≤ annualCap := by
  induction bs generalizing paid with
  | nil => simp [payYear]; exact h
  | cons b bs ih =>
    simp only [payYear, List.foldr]
    have hp : capAt (pos (annualCap - paid)) (pos b) ≤ annualCap - paid := by
      unfold capAt pos
      omega
    have hp0 : 0 ≤ capAt (pos (annualCap - paid)) (pos b) := by
      unfold capAt pos
      omega
    have := ih (paid + capAt (pos (annualCap - paid)) (pos b)) (by omega)
    omega

/-- Note: whatever the monthly bonuses, a year's payments add up to at most 800 euros. -/
theorem annual_cap (bs : List Int) : (payYear 0 bs).foldr (· + ·) 0 ≤ annualCap := by
  have := payYear_sum 0 bs (by decide); omega

/-! ## Article 19 -/

/-- Source: DL 20-B/2023 [corpo] art. 19 n.º 2 (vigor 1900-01-01). DGTF-institution protocol within 15 dias úteis of
entry into force. -/
def protocolDeadline (C : Cal) : Nat := addC C.biz entryIntoForce.toDays 15

theorem protocolDeadline_pt : Date.ofDays (protocolDeadline pt) = ⟨2023, 4, 14⟩ := by decide +kernel

/-- Source: DL 20-B/2023 [corpo] art. 19 n.º 3 (vigor 1900-01-01). No fee or charge for processing the bonus: a fee
charged is a breach. -/
def feeBreach (fee : Cents) : Bool := decide (0 < fee)

/-- Source: DL 20-B/2023 [corpo] art. 19 n.º 4 (vigor 1900-01-01). The first payment includes the months of 2023 from the
month `e` in which the requirements were met up to the month `m` of the first payment (inclusive). -/
def firstBonusPayment (monthly : Int) (e m : Nat) : Int := monthly * ((m + 1 - e : Nat) : Int)

end Law.Acts.DL_20_B_2023.P007
