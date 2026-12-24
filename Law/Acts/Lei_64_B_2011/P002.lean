import Law.Common
import Law.Prazos.Suspensos

/-!
# Lei n.º 64-B/2011 (Orçamento do Estado para 2012), batch 002

## Articles formalized
Art. 51 (quarterly reporting on military personnel); art. 54 (revision deadline, parliamentary staff statute); art. 56 (funds for parish-council presidents); art. 58 (municipal
debts in water/sanitation/waste); art. 63 (0,1 % FEF retention); art. 64 (decree-law deadline); art. 65 (commitments
without cabimento, arrears reduction); art. 66 (municipal debt in 2012); art. 79 (suspension of IAS and pension updates);
art. 87 (leasing ceiling); art. 88 (advance of EU funds); art. 92 (balances of chapter 60); art. 95, 96, 97, 98, 99, 101, 104
(State financing, debt ceilings and debt management); art. 105 (transfers to the autonomous regions); art. 111
(transitional IRS rules); art. 127 (IVA on gaseous fuels); art. 128 (VAT authorizations);  art. 135 (petroleum surcharge).
Art. 54 (deadline to revise the Parliamentary staff statute) and art. 128 (content of the VAT legislative authorizations)
are formalized as the conditions of the duty / of the authorised content.

## Modelling choices and readings
* A period or a fixed date for an act that ends on a Sunday or holiday passes to the next working
  day (Código Civil, art. 279 e), `passaFim`): arts. 51 n.º 2, 58 n.º 1, 64, 65 n.os 3 and 5,
  and 66 n.º 6. The other fixed dates (arts. 54, 56, 88, 92 and 127) are not Sundays or holidays.
  A date fixed by despacho (art. 51 n.º 3) is taken as the last day already worked out, because
  art. 296 of the Código Civil applies art. 279 also to the terms fixed by any other authority.
* Money is `Cents` (1 € = 100). Rates are `Rate` in milli-percent. Per-litre amounts are in milli-cents (1/1000 cent).
* Quarters are calendar quarters (the text says only "trimestre"). Art. 51 n.º 2 and art. 66 n.º 6:
  the deadline is day 15 of the month after the quarter ends, or the next working day; reporting on
  the last day is in time.
* Art. 65 n.º 4: "um sétimo da despesa ... deduzidos dos valores correspondentes aos subsídios" has two readings:
  (A) one seventh of the 2011 spending, minus the subsidies; (B) one seventh of (spending minus subsidies). Both are
  defined; `art65_reading_B_stricter` shows B demands at least as much, and `art65_readings_differ` gives a case where it is strictly more.
  Requirements are ceilings to the cent (a reduction meets a requirement iff it is at least the exact amount).
* Art. 65 n.º 4 "por esta ordem": the amount is applied first to the arrears (up to the stock), then to the EANP (up to its
  value), and the rest to medium/long-term debt; the capacities a) and b) are inputs.
* Art. 66 n.º 3: "corrigido ... pelo valor das amortizações efectuadas no ano de 2011" is ambiguous (replace, or add);
  both readings are defined. Before the day the correction is made the pool is that of 2010.
  Art. 66 n.º 2: a municipality's limit is the exact pro-rata share, compared by
  cross-multiplication (no rounding).
* Art. 66 n.º 5: the net debt due to the excepted loans does not count for n.º 1. Another reading:
  the despacho lifts the ceiling of n.º 1 for that municipality.
* Art. 79: the suspension covers the year 2012 only; for other years the update regime applies and is an input.
* Art. 88 n.º 3: compensation between the two limits needs the authorization of the member of Government; with it, any
  amount may move either way as long as neither limit becomes negative.
* Art. 97: the ceiling is the sum of the three items of n.º 1; the limits of art. 95 and 104 are inputs (they change with art. 101
  n.º 4 and art. 95 n.º 2).
* Art. 111 n.º 4/5: for years before 2013 the article says nothing, so the schedule returns `none`.
* Art. 111 n.º 6/7: the excluded 10 % is capped at 2500 € per category; amounts are in units of 10^-5 cent (exact).
* Art. 127: the deduction requires the inventory (complete, electronic, by the end of January 2012); this is the reading of
  n.º 2 together with n.º 3 and 5. Judgment on "vantagens injustificadas" (n.º 8) is a Bool input.
* Art. 101 n.º 1 d): «quando as condições dos mercados financeiros assim o aconselharem» is read
  to govern both ways of converting (terms of the issue or contract, or agreement with the holders).
* Art. 128 n.º 2: b) prevails over a) when the pleasure boat is made available where the supplier
  has its seat or establishment and supplies from it; otherwise a) applies to the boat too. Another
  reading: b) replaces a) for every pleasure boat, and failing its condition the general rule of
  CIVA art. 6 n.º 1 b) applies.
* Art. 128 n.º 4: a) covers only the exempt intra-Community supplies; acquisitions follow d), even
  when continuous.
* Art. 135: the surcharge is stated for 2012 only (`none` otherwise). The fund's «receita própria»
  is the proceeds less the retention of n.º 3, and the 30 M€ cap is measured on what the fund
  receives. Another reading measures the cap on the proceeds before the retention. The text does not
  say where any excess goes.

## Findings
* Art. 54 n.º 2 takes the adaptations of SIADAP from «a Lei n.º 66-B/2008, de 28 de Dezembro»,
  while n.º 1 of the same article cites «a Lei n.º 66-B/2007, de 28 de Dezembro», which is the law
  that establishes SIADAP (`art54_n2_cites_another_year`). The obvious reading is that n.º 2 means
  the law of 2007.

## Observations that are not findings
* Art. 66 n.º 7 reduces «o valor disponível para rateio nos termos dos n.os 1 e 2», but the rateio
  is in n.os 2 and 3, as n.º 4 says («O rateio referido nos n.os 2 e 3»). The code reduces the pool
  of n.º 2.

## Left out
Art. 51 n.º 3/6 (despachos altering terms are an input, the GNR instrument is just the same duty), art. 66 n.º 4
("prioritariamente") is only encoded as an ordering test, and the content of cited acts (Lei 2/2007, CIRS art. 53/55/68-A/85,
CIVA) is outside this batch.
-/

namespace Law.Acts.Lei_64_B_2011.P002

open Law
open Law.Prazos (passaFim)

/-- `omega` after unfolding the `Cents`/`Rate` abbreviations (omega does not see through them). -/
macro "cents_omega" : tactic =>
  `(tactic| first | omega | (simp only [Cents, Rate] at *; omega))

/-! ### Quarter helpers (art. 51 n.º 2, art. 66 n.º 6) -/

/-- Last day of calendar quarter `q` (1..4) of year `y`. -/
def quarterEnd (y q : Nat) : Date := ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

/-- Day 15 of the month following the end of quarter `q` of year `y`, before any passing. -/
def quarterReportDay (y q : Nat) : Date :=
  if q ≥ 4 then ⟨y + 1, 1, 15⟩ else ⟨y, 3 * q + 1, 15⟩

/-- Last day to report on quarter `q` of year `y`: day 15, or the next working day when it is a
Sunday or holiday. -/
def quarterReportDeadline (y q : Nat) : Date := passaFim (quarterReportDay y q)

/-- In 2012, 15 April and 15 July are Sundays. -/
example : [1, 2, 3, 4].map (quarterReportDeadline 2012) =
    [⟨2012, 4, 16⟩, ⟨2012, 7, 16⟩, ⟨2012, 10, 15⟩, ⟨2013, 1, 15⟩] := by
  decide +kernel

/-! ### Art. 51 -/

/-- The six items (alíneas a to f) of the data that each branch must make available. -/
structure MilitaryReport where
  authorizedVacancies : Bool
  occupyingVacancies : Bool
  supranumerary : Bool
  otherEntities : Bool
  promotions : Bool
  contractVolunteers : Bool

/-- Source: Lei 64-B/2011 [decreto] art. 51 n.º 1 (vigor 1900-01-01). The report is complete only if all items a) to f) are provided. -/
def MilitaryReport.complete (r : MilitaryReport) : Bool :=
  r.authorizedVacancies && r.occupyingVacancies && r.supranumerary && r.otherEntities && r.promotions &&
    r.contractVolunteers

/-- Source: Lei 64-B/2011 [decreto] art. 51 n.º 2 e 3 (vigor 1900-01-01). Deadline: day 15 of the
month after each quarter, passed to a working day; a date set by despacho (n.º 3) replaces it. -/
def art51Deadline (y q : Nat) (despachoOverride : Option Date) : Date :=
  match despachoOverride with
  | some d => d
  | none => quarterReportDeadline y q

/-- Source: Lei 64-B/2011 [decreto] art. 51 n.º 2 (vigor 1900-01-01). The branch complied if the complete report was made available by the deadline. -/
def art51Complied (y q : Nat) (despachoOverride : Option Date) (r : MilitaryReport) (madeAvailable : Date) : Bool :=
  r.complete && decide (madeAvailable ≤ art51Deadline y q despachoOverride)

/-- Source: Lei 64-B/2011 [decreto] art. 51 n.º 4 (vigor 1900-01-01). After non-compliance, the
military-personnel processes that the branch in default sends and that depend on an opinion of the
finance and/or defence members of Government are not processed. -/
def art51ProcessBlocked (complied militaryPersonnelProcess sentByThatBranch
    dependsOnFinanceOrDefenceOpinion : Bool) : Bool :=
  !complied && militaryPersonnelProcess && sentByThatBranch && dependsOnFinanceOrDefenceOpinion

/-- A process of another branch is not held back. -/
example : art51ProcessBlocked false true true true = true ∧
    art51ProcessBlocked false true false true = false := by decide

/-- A date set by despacho is the last day already worked out, and is not passed again. -/
example : art51Deadline 2012 1 (some ⟨2012, 4, 15⟩) = ⟨2012, 4, 15⟩ := by decide

theorem art51_day15_after_quarter_end (y q : Nat) (h1 : 1 ≤ q) (h4 : q ≤ 4) :
    quarterEnd y q < quarterReportDay y q := by
  have : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;>
    (show Date.key _ < Date.key _
     simp [quarterEnd, quarterReportDay, Date.daysInMonth, Date.key]
     try omega)

/-- Day 15, before any passing, comes before the next quarter closes. -/
theorem art51_day15_before_next_quarter_end (y q : Nat) (h1 : 1 ≤ q) (h4 : q ≤ 4) :
    quarterReportDay y q <
      quarterEnd (if q = 4 then y + 1 else y) (if q = 4 then 1 else q + 1) := by
  have : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;>
    (show Date.key _ < Date.key _
     simp [quarterEnd, quarterReportDay, Date.daysInMonth, Date.key]
     try omega)

/-! ### Art. 54 -/

/-- Source: Lei 64-B/2011 [decreto] art. 54 n.º 1 (vigor 1900-01-01). Last day for the revision of the Estatuto dos Funcionários Parlamentares. -/
def art54Deadline : Date := ⟨2012, 12, 31⟩

/-- Source: Lei 64-B/2011 [decreto] art. 54 n.º 1 (vigor 1900-01-01). The year of the Lei
n.º 66-B that n.º 1 cites among the principles to converge with: 2007. -/
def art54n1SiadapYear : Nat := 2007

/-- Source: Lei 64-B/2011 [decreto] art. 54 n.º 2 (vigor 1900-01-01). The year of the Lei
n.º 66-B that n.º 2 cites for the adaptations of SIADAP, as written: 2008. -/
def art54n2SiadapYear : Nat := 2008

/-- **Finding.** n.º 1 and n.º 2 cite SIADAP's law with different years. -/
theorem art54_n2_cites_another_year : art54n2SiadapYear ≠ art54n1SiadapYear := by decide

/-- Source: Lei 64-B/2011 [decreto] art. 54 n.º 2 (vigor 1900-01-01). The matters in which the
evaluation revision must respect SIADAP's law (cited as «66-B/2008»; see Findings). -/
structure Art54Evaluation where
  principlesObjectivesSubsystems : Bool
  objectivesVsResultsAndCompetences : Bool
  differentiationMinimumMentionsAndMaxPercentages : Bool

/-- Source: Lei 64-B/2011 [decreto] art. 54 n.º 2 (vigor 1900-01-01). The evaluation revision respects a), b) and c). -/
def Art54Evaluation.respected (e : Art54Evaluation) : Bool :=
  e.principlesObjectivesSubsystems && e.objectivesVsResultsAndCompetences && e.differentiationMinimumMentionsAndMaxPercentages

/-- Source: Lei 64-B/2011 [decreto] art. 54 n.º 1 (vigor 1900-01-01). The statute is revised by 31 December 2012 so as to converge (where it does not yet) with the principles of the cited laws; n.º 2: evaluation per SIADAP adaptations. -/
def art54StatuteRevisionOk (revisionDate : Date) (converges : Bool) (e : Art54Evaluation) : Bool :=
  decide (revisionDate ≤ art54Deadline) && converges && e.respected

/-- Source: Lei 64-B/2011 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Within the same deadline of n.º 1 the staff maps of the support bodies and services of the Assembleia da República are revised, observing arts. 4 and 5 of Lei 12-A/2008. -/
def art54StaffMapsRevisionOk (revisionDate : Date) (observesArts4And5 : Bool) : Bool :=
  decide (revisionDate ≤ art54Deadline) && observesArts4And5

/-- A revision after 31 December 2012 never satisfies n.º 1, whatever its content. -/
theorem art54_late_revision_fails (d : Date) (c : Bool) (e : Art54Evaluation) (h : art54Deadline < d) :
    art54StatuteRevisionOk d c e = false := by
  have : ¬ d ≤ art54Deadline := fun hh => by
    have hh' : d.key ≤ art54Deadline.key := hh
    have h' : art54Deadline.key < d.key := h
    simp only [art54Deadline, Date.key] at hh' h'
    omega
  simp [art54StatuteRevisionOk, this]

/-! ### Art. 56 -/

/-- Source: Lei 64-B/2011 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Total budget line: 7 394 370 € for the parish presidents' remuneration (in cents). -/
def art56Budget : Cents := 739437000

/-- Source: Lei 64-B/2011 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Last day to request the funds through the electronic form to the DGAL. -/
def art56RequestDeadline : Date := ⟨2012, 2, 28⟩

/-- Source: Lei 64-B/2011 [decreto] art. 56 n.º 1 (vigor 1900-01-01). A parish gets the remuneration and charges of a president in permanent regime (full or half time), minus the monthly compensation he would have had in non-permanent regime; only if the parish is in art. 27 n.º 1 or 2 of Lei 169/99 and the request reached the DGAL by the deadline. -/
def art56Allocation (inArt27 optedPermanent requestedViaForm : Bool) (requestDate : Date)
    (remunerationAndCharges nonPermanentCompensation : Cents) : Cents :=
  if inArt27 && optedPermanent && requestedViaForm && requestDate ≤ art56RequestDeadline then
    max 0 (remunerationAndCharges - nonPermanentCompensation)
  else 0

/-- Source: Lei 64-B/2011 [decreto] art. 56 n.º 1 (vigor 1900-01-01). The sum of the allocations must not exceed the budget line. -/
def art56WithinBudget (allocations : List Cents) : Bool :=
  decide (allocations.foldl (· + ·) 0 ≤ art56Budget)

/-- A request after 28 February 2012 receives nothing. -/
theorem art56_late_request_zero (a b : Bool) (d : Date) (r c : Int) (h : art56RequestDeadline < d) :
    art56Allocation a b true d r c = 0 := by
  have : ¬ d ≤ art56RequestDeadline := fun hh => by
    have hh' : d.key ≤ art56RequestDeadline.key := hh
    have h' : art56RequestDeadline.key < d.key := h
    simp only [art56RequestDeadline, Date.key] at hh' h'
    cents_omega
  simp [art56Allocation, this]

theorem art56_allocation_nonneg (a b c : Bool) (d : Date) (r k : Int) : 0 ≤ art56Allocation a b c d r k := by
  unfold art56Allocation; split <;> cents_omega

/-! ### Art. 58 -/

/-- Source: Lei 64-B/2011 [decreto] art. 58 n.º 1 (vigor 1900-01-01). Last day to present the
settlement conditions to the sector ministry: 15 February, or the next working day. -/
def art58SettlementDeadline (year : Nat) : Date := passaFim ⟨year, 2, 15⟩

/-- Source: Lei 64-B/2011 [decreto] art. 58 n.º 1 (vigor 1900-01-01). A municipality with overdue
debts to such an entity complies if it presents the conditions by the deadline. -/
def art58Complied (hasOverdueDebt : Bool) (year : Nat) (presented : Date) : Bool :=
  !hasOverdueDebt || decide (presented ≤ art58SettlementDeadline year)

/-- 15 February 2015 is a Sunday. -/
example : art58Complied true 2015 ⟨2015, 2, 16⟩ = true ∧
    art58Complied true 2015 ⟨2015, 2, 17⟩ = false := by
  decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 58 n.º 2 (vigor 1900-01-01). Credit privilege in the deduction from transfers (art. 34 Lei 2/2007): during 2012, for debts incurred from January 2012, in favour of multimunicipal water, sanitation and waste entities. -/
def art58HasPrivilege (creditorIsMultimunicipalEntity : Bool) (deductionYear : Nat) (debtIncurred : Date) : Bool :=
  creditorIsMultimunicipalEntity && deductionYear == 2012 && decide (⟨2012, 1, 1⟩ ≤ debtIncurred)

/-- A debt incurred before 1 January 2012 never carries the privilege. -/
theorem art58_no_privilege_before_2012 (c : Bool) (y : Nat) (d : Date) (h : d < ⟨2012, 1, 1⟩) :
    art58HasPrivilege c y d = false := by
  have : ¬ (⟨2012, 1, 1⟩ : Date) ≤ d := by
    intro hh
    have hh' : (⟨2012, 1, 1⟩ : Date).key ≤ d.key := hh
    have h' : d.key < (⟨2012, 1, 1⟩ : Date).key := h
    omega
  simp [art58HasPrivilege, this]

/-! ### Art. 63 -/

/-- Source: Lei 64-B/2011 [decreto] art. 63 (vigor 1900-01-01). Retention rate of the FEF: 0,1 % = 100 milli-percent. -/
def art63Rate : Rate := 100

/-- Source: Lei 64-B/2011 [decreto] art. 63 (vigor 1900-01-01). DGAL's own revenue: 0,1 % of the FEF of each municipality of the mainland (zero for others), in units of 10^-5 cent. -/
def art63Retention (isMainlandMunicipality : Bool) (fef : Cents) : Int :=
  if isMainlandMunicipality then scaled fef art63Rate else 0

theorem art63_monotone (a b : Int) (h : a ≤ b) (m : Bool) : art63Retention m a ≤ art63Retention m b := by
  unfold art63Retention scaled art63Rate; split <;> cents_omega

/-! ### Art. 64 -/

/-- Source: Lei 64-B/2011 [decreto] art. 64 (vigor 1900-01-01). The decree-law on
cabimento/commitments of local government is to be approved within 60 days of this law entering
into force; an end on a Sunday or holiday passes to the next working day. -/
def art64Deadline (entryIntoForce : Date) : Date := passaFim (entryIntoForce.addDays 60)

/-- Source: Lei 64-B/2011 [decreto] art. 64 (vigor 1900-01-01). The duty is met if the decree-law is approved on or before the deadline. -/
def art64Met (entryIntoForce approved : Date) : Bool := decide (approved ≤ art64Deadline entryIntoForce)

/-- The 60th day after 4 January 2012 is Sunday, 4 March. -/
example : art64Deadline ⟨2012, 1, 4⟩ = ⟨2012, 3, 5⟩ := by decide +kernel

/-! ### Art. 65 -/

/-- Ceiling division by a positive `k` (a requirement of "at least x/k" in whole cents). -/
def ceilDiv (a : Int) (k : Int) : Int := (a + (k - 1)) / k

/-- Source: Lei 64-B/2011 [decreto] art. 65 n.º 1 (vigor 1900-01-01). A supplier cannot claim payment from the municipality if the commitment document lacks the cabimento number or the clear identification of the issuing entity. -/
def art65SupplierBarred (hasCabimentoNumber hasIssuerIdentification : Bool) : Bool :=
  !(hasCabimentoNumber && hasIssuerIdentification)

/-- Source: Lei 64-B/2011 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Managers assuming commitments or issuing orders without cabimento number incur disciplinary, financial, civil or criminal liability. -/
def art65OfficialLiable (displaysCabimentoNumber : Bool) : Bool := !displaysCabimentoNumber

/-- Source: Lei 64-B/2011 [decreto] art. 65 n.º 3 (vigor 1900-01-01). Minimum reduction of overdue payments over 90 days (registered in SIIAL in September 2011): 10 %, by the end of 2012. -/
def art65MinReduction3 (stockSep2011 : Cents) : Cents := ceilDiv stockSep2011 10

/-- Source: Lei 64-B/2011 [decreto] art. 65 n.º 3 (vigor 1900-01-01). Complied iff a reduction of
at least 10 % of the stock is achieved (on `reducedOn`) by the end of 2012. -/
def art65Complied3 (stockSep2011 reduction : Cents) (reducedOn : Date) : Bool :=
  decide (art65MinReduction3 stockSep2011 ≤ reduction) &&
    decide (reducedOn ≤ passaFim ⟨2012, 12, 31⟩)

/-- The two readings of "um sétimo da despesa ... deduzidos dos valores correspondentes aos subsídios". -/
inductive Art65Reading | oneSeventhMinusSubsidies | oneSeventhOfNet
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 65 n.º 4 (vigor 1900-01-01). Additional reduction: one seventh of the 2011 spending on regular remuneration, less the 2012 holiday/Christmas subsidies due under art. 21 (two readings; never below zero). -/
def art65AddReduction (reading : Art65Reading) (remuneration2011 subsidies2012 : Cents) : Cents :=
  match reading with
  | .oneSeventhMinusSubsidies => max 0 (ceilDiv remuneration2011 7 - subsidies2012)
  | .oneSeventhOfNet => max 0 (ceilDiv (remuneration2011 - subsidies2012) 7)

/-- Source: Lei 64-B/2011 [decreto] art. 65 n.º 4 (vigor 1900-01-01). The additional reduction is applied, in this order, to a) overdue payments, b) the average EANP, c) medium and long-term debt: result is the triple (a, b, c). -/
def art65Allocate (amount overdueCapacity eanpCapacity : Cents) : Cents × Cents × Cents :=
  let a := min amount overdueCapacity
  let b := min (amount - a) eanpCapacity
  (a, b, amount - a - b)

/-- Source: Lei 64-B/2011 [decreto] art. 65 n.º 5 (vigor 1900-01-01). Municipalities reduce by 5 %,
by the end of June 2012, the payments over 90 days overdue registered in SIIAL between June and
December 2011. -/
def art65Complied5 (stockJunDec2011 reduction : Cents) (reducedOn : Date) : Bool :=
  decide (ceilDiv stockJunDec2011 20 ≤ reduction) &&
    decide (reducedOn ≤ passaFim ⟨2012, 6, 30⟩)

/-- 30 June 2012 is a Saturday, which does not move; a reduction of 1 July is late. -/
example : art65Complied5 1000 50 ⟨2012, 6, 30⟩ = true ∧
    art65Complied5 1000 50 ⟨2012, 7, 1⟩ = false ∧
    art65Complied3 1000 100 ⟨2012, 12, 31⟩ = true ∧
    art65Complied3 1000 100 ⟨2013, 1, 1⟩ = false := by
  decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 65 n.º 6 (vigor 1900-01-01). Transfers from the State Budget are cut by the amount of the shortfall in each reduction (n.º 3, 4 and 5). -/
def art65TransferCut (required achieved : Cents) : Cents := max 0 (required - achieved)

theorem art65_complied3_iff (s r : Int) (d : Date) :
    art65Complied3 s r d = true ↔ s ≤ 10 * r ∧ d ≤ passaFim ⟨2012, 12, 31⟩ := by
  unfold art65Complied3 art65MinReduction3 ceilDiv
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  exact and_congr (by cents_omega) Iff.rfl

theorem art65_reading_B_stricter (rem sub : Int) (hs : 0 ≤ sub) (hr : 0 ≤ rem) :
    art65AddReduction .oneSeventhMinusSubsidies rem sub ≤ art65AddReduction .oneSeventhOfNet rem sub := by
  unfold art65AddReduction ceilDiv; cents_omega

/-- With positive subsidies below the spending, the readings give different requirements (700 000 cents, subsidy 70 000). -/
theorem art65_readings_differ :
    art65AddReduction .oneSeventhMinusSubsidies 700000 70000 ≠ art65AddReduction .oneSeventhOfNet 700000 70000 := by decide

theorem art65_allocate_sum (x a b : Int) :
    let r := art65Allocate x a b; r.1 + r.2.1 + r.2.2 = x := by
  unfold art65Allocate; simp only; cents_omega

theorem art65_transfer_cut_zero_iff (r a : Int) : art65TransferCut r a = 0 ↔ r ≤ a := by
  unfold art65TransferCut; cents_omega

/-! ### Art. 66 -/

/-- Source: Lei 64-B/2011 [decreto] art. 66 n.º 1 e 5 (vigor 1900-01-01). Net debt at 31 Dec 2012
must not exceed that at 31 Dec 2011, leaving out the debt due to loans excepted under n.º 5. -/
def art66NetDebtOk (debt2012 debt2011 exceptedLoans : Cents) : Bool :=
  decide (debt2012 - max 0 exceptedLoans ≤ debt2011)

/-- A rise of 30 due to an excepted loan of 30 does not break the ceiling. -/
example : art66NetDebtOk 130 100 30 = true ∧ art66NetDebtOk 130 100 0 = false := by decide

/-- How n.º 3 "corrige" the 2010 amortizations by those of 2011. -/
inductive Art66Correction | replaceBy2011 | add2011
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 66 n.º 3 (vigor 1900-01-01). Global amortizations for the
rateio on `day`: those of 2010 until the correction by those of 2011 is made (due by 30 June);
two readings of the correction, replace or add. -/
def art66CorrectedPool (reading : Art66Correction) (amort2010 amort2011 : Cents)
    (correctedOn : Option Date) (day : Date) : Cents :=
  if correctedOn.any fun d => decide (d ≤ day) then
    match reading with
    | .replaceBy2011 => amort2011
    | .add2011 => amort2010 + amort2011
  else amort2010

/-- Correction of 29 June: the day before, and with no correction, the pool is that of 2010. -/
example : art66CorrectedPool .add2011 100 50 (some ⟨2012, 6, 29⟩) ⟨2012, 6, 28⟩ = 100 ∧
    art66CorrectedPool .add2011 100 50 (some ⟨2012, 6, 29⟩) ⟨2012, 6, 29⟩ = 150 ∧
    art66CorrectedPool .add2011 100 50 none ⟨2012, 7, 1⟩ = 100 := by decide

/-- Source: Lei 64-B/2011 [decreto] art. 66 n.º 7 (vigor 1900-01-01). The amount available for the rateio is reduced by 150 million euros (15 000 000 000 cents), never below zero. -/
def art66AvailablePool (pool : Cents) : Cents := max 0 (pool - 15000000000)

/-- Source: Lei 64-B/2011 [decreto] art. 66 n.º 2 (vigor 1900-01-01). Total pool shared among
municipalities on `day`: the amortizations as they stand under n.º 3, then reduced by n.º 7. -/
def art66Pool (reading : Art66Correction) (amort2010 amort2011 : Cents)
    (correctedOn : Option Date) (day : Date) : Cents :=
  art66AvailablePool (art66CorrectedPool reading amort2010 amort2011 correctedOn day)

/-- Source: Lei 64-B/2011 [decreto] art. 66 n.º 2 (vigor 1900-01-01). In 2012 new medium and long-term loans of a municipality are limited to its share of the pool, proportional to its available borrowing capacity (exact cross-multiplied test). -/
def art66WithinShare (pool capacity totalCapacity newLoans : Cents) : Bool :=
  decide (newLoans * totalCapacity ≤ pool * capacity)

/-- Source: Lei 64-B/2011 [decreto] art. 66 n.º 5 (vigor 1900-01-01). A loan may be exempted from n.º 1 and 2 by despacho of the finance member in duly justified exceptional situations. -/
def art66LoanAllowed (withinShare exemptByDespacho justifiedExceptional : Bool) : Bool :=
  withinShare || (exemptByDespacho && justifiedExceptional)

/-- Source: Lei 64-B/2011 [decreto] art. 66 n.º 4 (vigor 1900-01-01). The rateio goes first to QREN / urban rehabilitation loans: any other use presupposes that the priority need is already met. -/
def art66PriorityRespected (usedPriority usedOther priorityNeed : Cents) : Bool :=
  decide (usedOther = 0 ∨ priorityNeed ≤ usedPriority)

/-- Source: Lei 64-B/2011 [decreto] art. 66 n.º 6 (vigor 1900-01-01). Municipalities report to
DGAL, by day 15 after each quarter or the next working day, on new loans, amounts used on bank
credit and amortizations. -/
def art66ReportOnTime (y q : Nat) (sent : Date) : Bool := decide (sent ≤ quarterReportDeadline y q)

/-- 15 July 2012 is a Sunday. -/
example : art66ReportOnTime 2012 2 ⟨2012, 7, 16⟩ = true ∧
    art66ReportOnTime 2012 2 ⟨2012, 7, 17⟩ = false := by
  decide +kernel

theorem art66_readings_pool_differ :
    art66CorrectedPool .replaceBy2011 100 50 (some ⟨2012, 6, 30⟩) ⟨2012, 7, 1⟩ ≠
      art66CorrectedPool .add2011 100 50 (some ⟨2012, 6, 30⟩) ⟨2012, 7, 1⟩ := by decide

theorem art66_available_pool_le (p : Int) (h : 0 ≤ p) : art66AvailablePool p ≤ p := by
  unfold art66AvailablePool; cents_omega

/-- A municipality with zero capacity can borrow nothing under the share rule (when the pool is non-negative and others have capacity). -/
theorem art66_zero_capacity (pool total loans : Int) (hp : 0 ≤ pool) (ht : 0 < total) (hl : 0 < loans) :
    art66WithinShare pool 0 total loans = false := by
  unfold art66WithinShare
  simp only [decide_eq_false_iff_not]
  have : 0 < loans * total := Int.mul_pos hl ht
  cents_omega

/-! ### Art. 79 -/

/-- Source: Lei 64-B/2011 [decreto] art. 79 a) (vigor 1900-01-01). IAS kept at 419,22 € (41922 cents) in 2012. -/
def art79IAS : Cents := 41922

/-- Source: Lei 64-B/2011 [decreto] art. 79 a) (vigor 1900-01-01). IAS for a year: the frozen value in 2012, otherwise the value from the ordinary update regime (input). -/
def art79IASFor (year : Nat) (ordinaryUpdate : Cents) : Cents := if year = 2012 then art79IAS else ordinaryUpdate

/-- Source: Lei 64-B/2011 [decreto] art. 79 b) (vigor 1900-01-01). Pensions and other social security benefits: no update in 2012 (current value kept), otherwise the update of Lei 53-B/2006 arts. 4 to 6. -/
def art79BenefitFor (year : Nat) (current updated : Cents) : Cents := if year = 2012 then current else updated

/-- Source: Lei 64-B/2011 [decreto] art. 79 c) (vigor 1900-01-01). Pensions of the convergent social protection regime (Lei 52/2007 art. 6): no update in 2012. -/
def art79ConvergentPensionFor (year : Nat) (current updated : Cents) : Cents := if year = 2012 then current else updated

theorem art79_freezes_regardless_of_update (u c : Int) :
    art79IASFor 2012 u = 41922 ∧ art79BenefitFor 2012 c u = c ∧ art79ConvergentPensionFor 2012 c u = c := by
  simp [art79IASFor, art79BenefitFor, art79ConvergentPensionFor, art79IAS]

/-! ### Art. 87 -/

/-- Source: Lei 64-B/2011 [decreto] art. 87 (vigor 1900-01-01). Ceiling for charges on public-investment leasing contracts: 96 838 000 € (cents). -/
def art87Limit : Cents := 9683800000

/-- Source: Lei 64-B/2011 [decreto] art. 87 (vigor 1900-01-01). The Government may meet leasing instalments only up to the ceiling. -/
def art87Authorized (totalCharges : Cents) : Bool := decide (totalCharges ≤ art87Limit)

/-! ### Art. 88 -/

/-- Source: Lei 64-B/2011 [decreto] art. 88 n.º 1 (vigor 1900-01-01). Treasury operations for QCA III closure and QREN must be regularised by the end of the 2013 budget year. -/
def art88RegularisationDeadline : Date := ⟨2013, 12, 31⟩

/-- Source: Lei 64-B/2011 [decreto] art. 88 n.º 2 a) (vigor 1900-01-01). Ceiling of advances for programmes co-financed by FEDER, Community initiatives and Cohesion Fund: 1 500 000 000 €. -/
def art88LimitFEDER : Cents := 150000000000

/-- Source: Lei 64-B/2011 [decreto] art. 88 n.º 2 b) (vigor 1900-01-01). Ceiling of advances for programmes co-financed by FEOGA, FEADER, IFOP and FEP: 430 000 000 €. -/
def art88LimitFEOGA : Cents := 43000000000

/-- Source: Lei 64-B/2011 [decreto] art. 88 n.º 3 (vigor 1900-01-01). Effective ceilings after a compensation `c` moved from the FEOGA ceiling to the FEDER ceiling (negative: the other way); only with authorization and keeping both ceilings non-negative. -/
def art88EffectiveLimits (authorized : Bool) (c : Int) : Option (Cents × Cents) :=
  if authorized && decide (0 ≤ art88LimitFEDER + c) && decide (0 ≤ art88LimitFEOGA - c) then
    some (art88LimitFEDER + c, art88LimitFEOGA - c)
  else if c = 0 then some (art88LimitFEDER, art88LimitFEOGA) else none

/-- Source: Lei 64-B/2011 [decreto] art. 88 n.º 2 (vigor 1900-01-01). Advances (including those made up to 2011, n.º 4) respect both ceilings at every moment. -/
def art88AdvancesOk (authorized : Bool) (c : Int) (feder feoga : Cents) : Bool :=
  match art88EffectiveLimits authorized c with
  | some (a, b) => decide (feder ≤ a ∧ feoga ≤ b)
  | none => false

/-- Source: Lei 64-B/2011 [decreto] art. 88 n.º 6 (vigor 1900-01-01). Advances for FSE-co-financed programmes on social security funds, counted since 2007, may not exceed 200 000 000 € at any moment. -/
def art88LimitFSE : Cents := 20000000000

/-- Source: Lei 64-B/2011 [decreto] art. 88 n.º 6 (vigor 1900-01-01). FSE advances respect the ceiling. -/
def art88FSEOk (advancesSince2007 : Cents) : Bool := decide (advancesSince2007 ≤ art88LimitFSE)

/-- Source: Lei 64-B/2011 [decreto] art. 88 n.º 7 (vigor 1900-01-01). The FSE advances are regularised by the end of the 2013 budget year (IGFSS may reimburse itself from the Commission's transfers). -/
def art88FSERegularised (date : Date) : Bool := decide (date ≤ art88RegularisationDeadline)

/-- Compensation only moves the ceilings: their sum stays 1 930 000 000 €. -/
theorem art88_total_limit_invariant (a : Bool) (c : Int) (x y : Int)
    (h : art88EffectiveLimits a c = some (x, y)) : x + y = art88LimitFEDER + art88LimitFEOGA := by
  unfold art88EffectiveLimits at h
  split at h
  · simp at h; cents_omega
  · split at h
    · simp at h; cents_omega
    · simp at h

/-- Without authorization no compensation is possible. -/
theorem art88_no_compensation_without_authorization (c : Int) (h : c ≠ 0) :
    art88EffectiveLimits false c = none := by
  simp [art88EffectiveLimits, h]

/-! ### Art. 92 -/

/-- The four economic-classification rubrics of chapter 60 (Ministério das Finanças) named in n.º 1. -/
inductive Chapter60Rubric | currentTransfers | subsidies | financialAssets | otherCurrentExpenses
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 92 n.º 1 (vigor 1900-01-01). Balances of those rubrics of the 2012 budget may pay expenses payable by 15 Feb 2013 whose State obligation was incurred by 31 Dec 2012 and whose amount was then known or estimable. -/
def art92CanUseBalance (rubric : Option Chapter60Rubric) (obligationDate paymentDate : Date)
    (amountKnownOrEstimable : Bool) : Bool :=
  rubric.isSome && decide (obligationDate ≤ ⟨2012, 12, 31⟩) && decide (paymentDate ≤ ⟨2013, 2, 15⟩) &&
    amountKnownOrEstimable

/-- Source: Lei 64-B/2011 [decreto] art. 92 n.º 2 (vigor 1900-01-01). The special account holding the amounts must be closed by 15 February 2013. -/
def art92AccountClosedInTime (closing : Date) : Bool := decide (closing ≤ ⟨2013, 2, 15⟩)

/-! ### Art. 95, 104 and 101 n.º 4 -/

/-- Source: Lei 64-B/2011 [decreto] art. 95 n.º 1 (vigor 2012-05-15). Maximum increase of direct global net debt: 18 910 000 000 € (cents). -/
def art95Limit : Cents := 1891000000000

/-- Source: Lei 64-B/2011 [decreto] art. 95 n.º 2 (vigor 2012-05-15). The limit may be increased by the anticipated financing allowed by art. 16-A n.º 2 of the LEO (input, non-negative). -/
def art95LimitWithAnticipation (anticipation : Cents) : Cents := art95Limit + max 0 anticipation

/-- Source: Lei 64-B/2011 [decreto] art. 104 (vigor 1900-01-01). Exceptional increase of net direct debt for financial stability: 12 000 000 000 €, on top of art. 95. -/
def art104Limit : Cents := 1200000000000

/-- Source: Lei 64-B/2011 [decreto] art. 104 (vigor 1900-01-01). Combined ceiling: art. 95 limit plus art. 104 limit. -/
def combinedNetDebtLimit : Cents := art95Limit + art104Limit

/-- Source: Lei 64-B/2011 [decreto] art. 101 n.º 4 (vigor 1900-01-01). Net debt increase needed for the art. 101 n.º 3 operations, up to 1 500 000 000 €, is offset by an equal cut in the art. 104 ceiling; returns the remaining art. 104 ceiling, or `none` if the increase is above 1.5 bn. -/
def art101RemainingArt104 (increaseForArt101n3 : Cents) : Option Cents :=
  if 0 ≤ increaseForArt101n3 ∧ increaseForArt101n3 ≤ 150000000000 then some (art104Limit - increaseForArt101n3) else none

theorem art101_conserves_art104 (x : Int) (r : Int) (h : art101RemainingArt104 x = some r) :
    x + r = art104Limit := by
  unfold art101RemainingArt104 at h
  split at h
  · simp at h; cents_omega
  · simp at h

/-! ### Art. 96 -/

/-- Source: Lei 64-B/2011 [decreto] art. 96 n.º 1 a) (vigor 1900-01-01). IHRU may borrow up to 20 000 000 € to finance its lending. -/
def art96IHRULimit : Cents := 2000000000

/-- Source: Lei 64-B/2011 [decreto] art. 96 n.º 1 a) (vigor 1900-01-01). IHRU borrowing is authorized up to the limit. -/
def art96IHRUAuthorized (borrowing : Cents) : Bool := decide (borrowing ≤ art96IHRULimit)

/-- Source: Lei 64-B/2011 [decreto] art. 96 n.º 1 b) (vigor 1900-01-01). IHRU may use loans under art. 110 n.º 1 a) of Lei 67-A/2007 for rehabilitation promoted by municipalities and urban rehabilitation companies, or for recovering degraded housing. -/
def art96IHRUUseAllowed (rehabByMunicipalOrSRU recoveryOfDegradedHousing : Bool) : Bool :=
  rehabByMunicipalOrSRU || recoveryOfDegradedHousing

/-- Source: Lei 64-B/2011 [decreto] art. 96 n.º 2 (vigor 1900-01-01). The IHRU borrowing counts towards the art. 95 limit: the sum of all increases must stay within it. -/
def art96CountsToward95 (otherIncreases ihruBorrowing : Cents) (anticipation : Cents) : Bool :=
  decide (otherIncreases + ihruBorrowing ≤ art95LimitWithAnticipation anticipation)

/-- IHRU borrowing never enlarges the global ceiling: if the total fits, the IHRU part alone is below the art. 95 limit. -/
theorem art96_ihru_within_95 (o i an : Int) (ho : 0 ≤ o) (h : art96CountsToward95 o i an = true) :
    i ≤ art95LimitWithAnticipation an := by
  unfold art96CountsToward95 at h
  simp only [decide_eq_true_eq] at h
  cents_omega

/-! ### Art. 97 -/

/-- Source: Lei 64-B/2011 [decreto] art. 97 n.º 1 (vigor 1900-01-01). Ceiling of net issuance proceeds: limits of arts. 95 and 104, plus amortizations of the year (scheduled at contractual value, anticipated at foreseeable market cost), plus other debt-reducing operations at market acquisition cost. -/
def art97Ceiling (limit95 limit104 scheduledAmort anticipatedAmortCost otherReductionCost : Cents) : Cents :=
  (limit95 + limit104) + (scheduledAmort + anticipatedAmortCost) + otherReductionCost

/-- Source: Lei 64-B/2011 [decreto] art. 97 n.º 2 (vigor 1900-01-01). Amortizations made by the FRDP out of privatization revenue do not count for the item b) of n.º 1. -/
def art97AmortCounted (amount : Cents) (byFRDPFromPrivatization : Bool) : Cents :=
  if byFRDPFromPrivatization then 0 else amount

/-- Source: Lei 64-B/2011 [decreto] art. 97 n.º 3 (vigor 1900-01-01). Maturity of loans and borrowing operations under n.º 1 may not exceed 50 years. -/
def art97MaturityOk (years : Nat) : Bool := decide (years ≤ 50)

/-- Source: Lei 64-B/2011 [decreto] art. 97 n.º 1 (vigor 1900-01-01). Issuance within the ceiling. -/
def art97IssuanceOk (netProceeds ceiling : Cents) : Bool := decide (netProceeds ≤ ceiling)

theorem art97_ceiling_base : art97Ceiling art95Limit art104Limit 0 0 0 = combinedNetDebtLimit := by decide

/-! ### Art. 98 -/

/-- A financial liability with the information needed for the foreign-exchange exposure (n.º 2). -/
structure Liability where
  amount : Cents
  denominatedInOtherCurrency : Bool
  currencyRiskCovered : Bool

/-- Source: Lei 64-B/2011 [decreto] art. 98 n.º 2 (vigor 1900-01-01). Foreign-exchange exposure: financial liabilities (including those of derivatives tied to loan contracts) in currencies other than the euro whose currency risk is not covered. -/
def art98Exposure (ls : List Liability) : Cents :=
  (ls.filter (fun l => l.denominatedInOtherCurrency && !l.currencyRiskCovered)).foldl (fun s l => s + l.amount) 0

/-- Source: Lei 64-B/2011 [decreto] art. 98 n.º 1 (vigor 1900-01-01). At every moment the exposure may not exceed 10 % of the total direct State debt. -/
def art98Ok (exposure totalDebt : Cents) : Bool := decide (10 * exposure ≤ totalDebt)

/-! ### Art. 99 -/

/-- Source: Lei 64-B/2011 [decreto] art. 99 (vigor 1900-01-01). Ceiling of outstanding floating debt at any moment: 30 000 000 000 €. -/
def art99Limit : Cents := 3000000000000

/-- Source: Lei 64-B/2011 [decreto] art. 99 (vigor 1900-01-01). Outstanding floating-debt issues within the ceiling. -/
def art99Ok (outstanding : Cents) : Bool := decide (outstanding ≤ art99Limit)

/-! ### Art. 101 n.º 1 to 3 -/

/-- Operations of art. 101 (n.º 1 a-d, n.º 2 repo, n.º 3 market-making issuance). -/
inductive DebtMgmtOp
  | substitutionOfModalities | reinforceAmortization | prepayment | conversion | repo | marketMakingIssue
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 101 n.º 1 a 3 (vigor 1900-01-01). Through the finance
member; conversion when markets advise it, on the terms of the issue or contract or by agreement
with the holders; repo may be delegated; n.º 3 issuance needs its purpose. -/
def art101Authorized (op : DebtMgmtOp) (byFinanceMember delegated marketConditionsAdvise
    underTermsOfIssueOrContract agreedWithHolders purposeLiquidityOrDerivatives : Bool) : Bool :=
  match op with
  | .substitutionOfModalities | .reinforceAmortization | .prepayment => byFinanceMember
  | .conversion => byFinanceMember && marketConditionsAdvise &&
      (underTermsOfIssueOrContract || agreedWithHolders)
  | .repo => byFinanceMember || delegated
  | .marketMakingIssue => purposeLiquidityOrDerivatives

/-- A conversion against the contract and without agreement is not authorised. -/
example : art101Authorized .conversion true false true false false false = false ∧
    art101Authorized .conversion true false true true false false = true ∧
    art101Authorized .conversion true false true false true false = true := by decide

/-! ### Art. 105 -/

/-- The two autonomous regions. -/
inductive Region | acores | madeira
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 105 n.º 1 (vigor 1900-01-01). Transfers under art. 37 of Lei Orgânica 1/2007: 289 874 773 € (Açores), 189 690 880 € (Madeira), in cents. -/
def art105n1 : Region → Cents
  | .acores => 28987477300
  | .madeira => 18969088000

/-- Source: Lei 64-B/2011 [decreto] art. 105 n.º 2 (vigor 1900-01-01). Transfers under art. 38 of Lei Orgânica 1/2007: 36 234 347 € (Açores), 0 € (Madeira). -/
def art105n2 : Region → Cents
  | .acores => 3623434700
  | .madeira => 0

/-- Source: Lei 64-B/2011 [decreto] art. 105 n.º 3 (vigor 1900-01-01). Further 50 000 000 € to Madeira under art. 4 n.º 1 c) of Lei Orgânica 2/2010. -/
def art105n3 : Region → Cents
  | .acores => 0
  | .madeira => 5000000000

/-- Source: Lei 64-B/2011 [decreto] art. 105 n.º 4 (vigor 1900-01-01). Total transfers of n.º 1 to 3; n.º 4 says n.º 1 and 2 already include every adjustment due until the end of 2012, so nothing is added for them. -/
def art105Total (r : Region) : Cents := art105n1 r + art105n2 r + art105n3 r

theorem art105_totals : art105Total .acores = 32610912000 ∧ art105Total .madeira = 23969088000 := by decide

/-! ### Art. 111 -/

/-- Source: Lei 64-B/2011 [decreto] art. 111 n.º 1 (vigor 1900-01-01). Value used to index in art. 53 CIRS: the 2010 RMMG while the IAS is below it, otherwise the IAS. -/
def art111IndexValue (ias rmmg2010 : Cents) : Cents := if ias < rmmg2010 then rmmg2010 else ias

/-- Source: Lei 64-B/2011 [decreto] art. 111 n.º 2 (vigor 1900-01-01). Art. 55 n.º 2, 3 and 5 CIRS apply to losses determined in 2012 and later years. -/
def art111Art55Applies (lossYear : Nat) : Bool := decide (2012 ≤ lossYear)

/-- Source: Lei 64-B/2011 [decreto] art. 111 n.º 3 (vigor 1900-01-01). Art. 68-A CIRS applies only to income earned in 2012 and 2013. -/
def art111Art68AApplies (incomeYear : Nat) : Bool := incomeYear == 2012 || incomeYear == 2013

/-- Source: Lei 64-B/2011 [decreto] art. 111 n.º 4 (vigor 1900-01-01). Percentage (milli-percent) of the art. 85 n.º 1 a), b), c) CIRS limit that counts: 75 %, 50 %, 25 % in 2013, 2014, 2015; 0 from 2016; `none` before 2013 (the article is silent). -/
def art111PctABC (year : Nat) : Option Rate :=
  if year < 2013 then none
  else if year = 2013 then some 75000
  else if year = 2014 then some 50000
  else if year = 2015 then some 25000
  else some 0

/-- Source: Lei 64-B/2011 [decreto] art. 111 n.º 5 (vigor 1900-01-01). Percentage (milli-percent) of the art. 85 n.º 1 d) CIRS limit that counts: 85, 70, 55, 40, 25 % in 2013 to 2017; 0 from 2018; `none` before 2013. -/
def art111PctD (year : Nat) : Option Rate :=
  if year < 2013 then none
  else if year = 2013 then some 85000
  else if year = 2014 then some 70000
  else if year = 2015 then some 55000
  else if year = 2016 then some 40000
  else if year = 2017 then some 25000
  else some 0

/-- Source: Lei 64-B/2011 [decreto] art. 111 n.º 4 (vigor 1900-01-01). The deduction limit that applies, from the statutory limit (cents) and the percentage, in units of 10^-5 cent. -/
def art111ScaledLimit (legalLimit : Cents) (pct : Option Rate) : Option Int := pct.map (scaled legalLimit ·)

/-- Taxpayer income categories relevant to n.º 6. -/
inductive IRSCategory | A | B | H | other
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 111 n.º 6 (vigor 1900-01-01). In 2012, gross income of categories A, B and H of taxpayers with disability counts for 90 %; n.º 7: the excluded part may not exceed 2500 € per category. Result: taxable amount in units of 10^-5 cent (an exact 90 % of the gross, or gross minus 2500 € when the cap binds). -/
def art111DisabledTaxable (year : Nat) (disabled : Bool) (cat : IRSCategory) (gross : Cents) : Int :=
  if year = 2012 && disabled && cat != .other then
    gross * 100000 - min (gross * 10000) (250000 * 100000)
  else gross * 100000

/-- Both schedules strictly decrease year by year until they reach zero (ABC: 2013 to 2016, D: 2013 to 2018). -/
theorem art111_schedules_decreasing :
    (∀ y ∈ [2013, 2014, 2015], (art111PctABC (y + 1)).getD 0 < (art111PctABC y).getD 0) ∧
    (∀ y ∈ [2013, 2014, 2015, 2016, 2017], (art111PctD (y + 1)).getD 0 < (art111PctD y).getD 0) := by
  decide

/-- Rubric d) always keeps at least as large a share as a) to c) from 2013 on (checked for 2013 to 2018). -/
theorem art111_d_at_least_abc : ∀ y ∈ [2013, 2014, 2015, 2016, 2017, 2018],
    (art111PctABC y).getD 0 ≤ (art111PctD y).getD 0 := by decide

/-- The cap of n.º 7 binds exactly when the gross income exceeds 25 000 €; there the taxable amount is gross minus 2500 €. -/
theorem art111_cap_binds (g : Int) (h : 2500000 ≤ g) :
    art111DisabledTaxable 2012 true .A g = (g - 250000) * 100000 := by
  unfold art111DisabledTaxable
  simp only [Bool.and_true, ne_eq]
  have : (250000 * 100000 : Int) ≤ g * 10000 := by cents_omega
  simp [Int.min_eq_right this]
  cents_omega

/-- Below 25 000 € the taxable amount is exactly 90 % of the gross income. -/
theorem art111_below_cap_90pct (g : Int) (h : g ≤ 2500000) :
    art111DisabledTaxable 2012 true .A g = g * 90000 := by
  unfold art111DisabledTaxable
  have : g * 10000 ≤ (250000 * 100000 : Int) := by cents_omega
  simp [Int.min_eq_left this]
  cents_omega

/-! ### Art. 127 -/

/-- Tax regime for gaseous fuels. -/
inductive FuelRegime | special | normal
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 127 n.º 1 (vigor 1900-01-01). The special regime of art. 32 Lei 9/86 is replaced by normal VAT from 1 January 2012 (and art. 32 is revoked by n.º 9). -/
def art127Regime (d : Date) : FuelRegime := if (⟨2012, 1, 1⟩ : Date) ≤ d then .normal else .special

/-- One line of the stock inventory; `none` means the item is missing. -/
structure InventoryLine where
  description : Option String
  quantity : Option Nat
  purchasePrice : Option Cents
  taxSuffered : Option Cents

/-- Source: Lei 64-B/2011 [decreto] art. 127 n.º 3 (vigor 1900-01-01). The inventory must show, for each line, the quantities, the description, the purchase price and the tax suffered. -/
def InventoryLine.complete (l : InventoryLine) : Bool :=
  l.description.isSome && l.quantity.isSome && l.purchasePrice.isSome && l.taxSuffered.isSome

/-- Source: Lei 64-B/2011 [decreto] art. 127 n.º 5 (vigor 1900-01-01). The inventory is complete and was sent electronically through the Portal das Finanças by the end of January 2012. -/
def art127InventoryValid (lines : List InventoryLine) (sentElectronically : Bool) (sent : Date) : Bool :=
  lines.all InventoryLine.complete && sentElectronically && decide (sent ≤ ⟨2012, 1, 31⟩)

/-- Source: Lei 64-B/2011 [decreto] art. 127 n.º 2 (vigor 1900-01-01). Deductible tax on stock at the end of the special regime: the tax suffered on the inventory, when the inventory is valid (n.º 3 and 5); to be deducted in the periodic declaration of the date of entry into force (n.º 4). -/
def art127Deductible (lines : List InventoryLine) (sentElectronically : Bool) (sent : Date) : Cents :=
  if art127InventoryValid lines sentElectronically sent then
    lines.foldl (fun s l => s + l.taxSuffered.getD 0) 0
  else 0

/-- Source: Lei 64-B/2011 [decreto] art. 127 n.º 7 (vigor 1900-01-01). Taxpayers in the special exemption regime or small-retailer regime may opt for normal taxation by presenting the declaration (art. 31 or 32 CIVA) during January 2012; effects from 1 January 2012. Result: the date the option takes effect, if valid. -/
def art127OptionEffective (inExemptionOrSmallRetailer : Bool) (presented : Date) : Option Date :=
  if inExemptionOrSmallRetailer && decide ((⟨2012, 1, 1⟩ : Date) ≤ presented) && decide (presented ≤ ⟨2012, 1, 31⟩)
  then some ⟨2012, 1, 1⟩ else none

/-- Source: Lei 64-B/2011 [decreto] art. 127 n.º 8 (vigor 1900-01-01). Those who opt are subject to n.º 2 to 6; the DGCI may take measures against unjustified advantages or losses (judgment input). -/
def art127OptedSubjectToDeduction (optionEffective : Option Date) : Bool := optionEffective.isSome

theorem art127_late_option_invalid (e : Bool) (d : Date) (h : (⟨2012, 1, 31⟩ : Date) < d) :
    art127OptionEffective e d = none := by
  have : ¬ d ≤ (⟨2012, 1, 31⟩ : Date) := fun hh => by
    have hh' : d.key ≤ (⟨2012, 1, 31⟩ : Date).key := hh
    have h' : (⟨2012, 1, 31⟩ : Date).key < d.key := h
    simp only [Date.key] at hh' h'
    cents_omega
  simp [art127OptionEffective, this]

/-! ### Art. 128 -/

/-- What is leased, for art. 128 n.º 2. -/
inductive Art128Leased
  | embarcacaoRecreio
  | otherMeansOfTransport
  | notMeansOfTransport
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 128 n.º 2 (vigor 1900-01-01). Lease, not short-term, to a
non-taxable person: b) a pleasure boat supplied from a seat where it is made available is located
there; otherwise a), where the recipient is established. `none`: the general rule stays. -/
def art128LeasePlace {Place : Type} (asset : Art128Leased) (shortTerm recipientNonTaxable
    suppliedFromSeatThere : Bool) (recipientPlace placeMadeAvailable : Place) : Option Place :=
  if asset == .notMeansOfTransport || shortTerm || !recipientNonTaxable then none
  else if asset == .embarcacaoRecreio && suppliedFromSeatThere then some placeMadeAvailable
  else some recipientPlace

/-- A boat made available in the port where the supplier has its seat is located in the port. -/
example : art128LeasePlace .embarcacaoRecreio false true true "residence" "port" = some "port" ∧
    art128LeasePlace .embarcacaoRecreio false true false "residence" "port" = some "residence" ∧
    art128LeasePlace .otherMeansOfTransport false true true "residence" "port" =
      some "residence" := by decide

/-- The operations of art. 128 n.º 4: exempt intra-Community supply of goods, or acquisition. -/
inductive Art128Operation
  | transmissaoIsenta
  | aquisicao
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 128 n.º 4 c) d) (vigor 1900-01-01). The date of the
invoice or, if none was issued by the fixed date, the end of the deadline to issue it. -/
def art128InvoiceMoment (invoiceDate : Option Date) (invoiceDeadlineEnd : Date) : Date :=
  match invoiceDate with
  | some d => if d ≤ invoiceDeadlineEnd then d else invoiceDeadlineEnd
  | none => invoiceDeadlineEnd

/-- Source: Lei 64-B/2011 [decreto] art. 128 n.º 4 a) c) d) (vigor 1900-01-01). a) exempt supplies
continuous for over a calendar month: end of each month; c) other exempt supplies and d) every
acquisition: the invoice moment. -/
def art128Chargeability (op : Art128Operation) (continuousOverMoreThanAMonth : Bool)
    (monthEnd : Date) (invoiceDate : Option Date) (invoiceDeadlineEnd : Date) : Option Date :=
  match op with
  | .transmissaoIsenta =>
    if continuousOverMoreThanAMonth then some monthEnd
    else some (art128InvoiceMoment invoiceDate invoiceDeadlineEnd)
  | .aquisicao => some (art128InvoiceMoment invoiceDate invoiceDeadlineEnd)
  | .other => none

/-- A continuous acquisition invoiced on 5 March 2013 is chargeable that day; a supply, on the
31st. -/
example :
    art128Chargeability .aquisicao true ⟨2013, 3, 31⟩ (some ⟨2013, 3, 5⟩) ⟨2013, 4, 15⟩ =
      some ⟨2013, 3, 5⟩ ∧
    art128Chargeability .transmissaoIsenta true ⟨2013, 3, 31⟩ (some ⟨2013, 3, 5⟩) ⟨2013, 4, 15⟩ =
      some ⟨2013, 3, 31⟩ := by decide

/-- Source: Lei 64-B/2011 [decreto] art. 128 n.º 4 b) (vigor 1900-01-01). Art. 8 CIVA (the general chargeability rules) does not apply to intra-Community services whose tax is due by the acquirer under art. 2 n.º 1 e) CIVA, nor to intra-Community supplies of goods. -/
def art128Art8CIVAApplies (intraCommunityServiceDueByAcquirer intraCommunitySupplyOfGoods : Bool) : Bool :=
  !(intraCommunityServiceDueByAcquirer || intraCommunitySupplyOfGoods)

theorem art128_invoice_moment_le (inv : Option Date) (dl : Date) :
    art128InvoiceMoment inv dl ≤ dl := by
  have self : dl ≤ dl := show dl.key ≤ dl.key from Nat.le_refl _
  cases inv with
  | none => exact self
  | some i =>
    simp only [art128InvoiceMoment]
    split
    · assumption
    · exact self

/-- The chargeability date never falls after the end of the invoicing deadline in the
non-continuous case. -/
theorem art128_chargeability_not_after_deadline (op : Art128Operation) (m : Date)
    (inv : Option Date) (dl d : Date) (h : art128Chargeability op false m inv dl = some d) :
    d ≤ dl := by
  cases op <;> simp [art128Chargeability] at h
  all_goals
    subst h
    exact art128_invoice_moment_le inv dl

/-! ### Art. 135 -/

/-- Fuels subject to the surcharge. -/
inductive Fuel | gasoline | roadDiesel | colouredMarkedDiesel | other
  deriving DecidableEq, Repr

/-- Source: Lei 64-B/2011 [decreto] art. 135 n.º 1 (vigor 1900-01-01). Surcharge per litre in 2012, in milli-cents: 0,005 € (500) for gasoline, 0,0025 € (250) for road diesel and coloured and marked diesel; `none` for other fuels or years. -/
def art135Surcharge (year : Nat) (f : Fuel) : Option Int :=
  if year = 2012 then
    match f with
    | .gasoline => some 500
    | .roadDiesel | .colouredMarkedDiesel => some 250
    | .other => none
  else none

/-- Source: Lei 64-B/2011 [decreto] art. 135 n.º 1 (vigor 1900-01-01). Annual cap on the revenue of the fund (30 000 000 €), in milli-cents. -/
def art135CapMilliCents : Int := 3000000000000

/-- Source: Lei 64-B/2011 [decreto] art. 135 n.º 1 (vigor 1900-01-01). Proceeds of the surcharge on a list of (fuel, litres) sales, in milli-cents. -/
def art135Proceeds (year : Nat) (sales : List (Fuel × Nat)) : Int :=
  sales.foldl (fun acc fl => acc + fl.2 * (art135Surcharge year fl.1).getD 0) 0

/-- Source: Lei 64-B/2011 [decreto] art. 135 n.º 2 (vigor 1900-01-01). The surcharge is part of (not added to) the unit rate fixed under art. 92 n.º 1 CIEC: the component of the rate without the surcharge. -/
def art135RateWithoutSurcharge (year : Nat) (f : Fuel) (unitRate : Int) : Int :=
  unitRate - (art135Surcharge year f).getD 0

/-- Source: Lei 64-B/2011 [decreto] art. 135 n.º 3 (vigor 1900-01-01). The DGAIEC retains between 2 % and 3 % (2000 to 3000 milli-percent, fixed by despacho) of the surcharge proceeds as its own revenue, in units of 10^-5 of the proceeds' unit. -/
def art135Retention (proceeds : Int) (pct : Rate) : Option Int :=
  if 2000 ≤ pct ∧ pct ≤ 3000 then some (proceeds * pct) else none

/-- Source: Lei 64-B/2011 [decreto] art. 135 n.º 1 e 3 (vigor 1900-01-01). Own revenue of the fund,
in 10^-5 milli-cents: the proceeds less the DGAIEC retention, up to 30 000 000 € a year. `none` for
a retention percentage outside 2 % to 3 %. -/
def art135FundRevenue (year : Nat) (sales : List (Fuel × Nat)) (pct : Rate) : Option Int :=
  (art135Retention (art135Proceeds year sales) pct).map fun retained =>
    min (art135CapMilliCents * 100000) (art135Proceeds year sales * 100000 - retained)

/-- 100 million litres of gasoline give 500 000 €: at 2 % the fund keeps 490 000 € and the DGAIEC
10 000 €. -/
example : art135FundRevenue 2012 [(.gasoline, 100000000)] 2000 = some (49000000000 * 100000) ∧
    art135Retention (art135Proceeds 2012 [(.gasoline, 100000000)]) 2000 =
      some (1000000000 * 100000) := by decide

theorem art135_diesel_half_of_gasoline :
    ∀ f, f = Fuel.roadDiesel ∨ f = Fuel.colouredMarkedDiesel →
      (art135Surcharge 2012 f).getD 0 * 2 = (art135Surcharge 2012 .gasoline).getD 0 := by
  intro f h; rcases h with rfl | rfl <;> decide

theorem art135_retention_bounds (p : Int) (pct : Int) (r : Int) (h : art135Retention p pct = some r) :
    2000 ≤ pct ∧ pct ≤ 3000 := by
  unfold art135Retention at h
  split at h
  · assumption
  · simp at h

theorem art135_revenue_le_cap (y : Nat) (sales : List (Fuel × Nat)) (pct : Rate) (r : Int)
    (h : art135FundRevenue y sales pct = some r) : r ≤ art135CapMilliCents * 100000 := by
  simp only [art135FundRevenue, Option.map_eq_some_iff] at h
  obtain ⟨_, _, rfl⟩ := h
  exact Int.min_le_left _ _

/-- What the fund and the DGAIEC get never exceeds the proceeds. -/
theorem art135_fund_and_retention_le_proceeds (y : Nat) (sales : List (Fuel × Nat)) (pct : Rate)
    (r retained : Int) (h : art135FundRevenue y sales pct = some r)
    (hr : art135Retention (art135Proceeds y sales) pct = some retained) :
    r + retained ≤ art135Proceeds y sales * 100000 := by
  simp only [art135FundRevenue, hr, Option.map_some, Option.some.injEq] at h
  have := Int.min_le_right (art135CapMilliCents * 100000)
    (art135Proceeds y sales * 100000 - retained)
  omega

/-- Outside 2012 the surcharge is zero for every fuel, so the fund receives nothing. -/
theorem art135_other_years_zero (y : Nat) (h : y ≠ 2012) (f : Fuel) : art135Surcharge y f = none := by
  simp [art135Surcharge, h]

end Law.Acts.Lei_64_B_2011.P002
