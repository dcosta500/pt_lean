import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 17/2024 (execução do Orçamento do Estado para 2024), batch 020

## Articles formalized
* [decreto] 47: exemption from the value limit of DL 197/99 art. 22 n.º 1 b) for recurrent expenditure (five cumulative
  requirements a)–e), the rubric list, the extra health rubric of n.º 2), publication above 500 000 € in a following
  year (n.º 3).
* [decreto] 48: limit raised to 500 000 € for the listed commemorations; n.º 2 culture-minister approval of contracts
  with municipalities/parishes.
* [decreto] 49: tacit grant after 45 working days (n.º 2); the 20 000 € annual-increase exception, save tarefa/avença
  (n.º 3); dispensation for identical-object contracts (4 % ceiling, criterion, procedure; n.º 4); global dispensation
  (n.º 1).
* [decreto] 50: tacit impossibility after 10 consecutive days (n.º 3) or 30 for a whole plan (n.º 5); 10-day
  communication to JurisAPP (n.º 4); when art. 43 LOE applies (n.º 6, 8, 9, 10).
* [decreto] 54: use of consular revenue locally (n.º 4, 5: loss > 50 %), local exchange rate (n.º 6), consignment and
  allocation of revenue (n.º 1-3, 7, 9).
* [decreto] 77: 15-year protocols with annual expense ≤ 12 000 € per entity excluding space (n.º 4); ESTAMO opinion
  dispensed (n.º 5, 6).
* [decreto] 78: quarterly transfer of 2 513 111,25 € (n.º 1); six-month settlement after homologation (n.º 2).
* [decreto] 80: charges payable by 5 January of the following year, payment means by 31 December, reissues, revenue
  collected until 5 January counting for the current year.
* [decreto] 85: prior IGCP appraisal above 500 000 € per operation or 1 250 000 € accumulated in the year, save DGTF
  operations quoted by IGCP.
* [decreto] 86, 88: prior information and the day-10 reporting deadlines (quarterly / monthly); 88 n.º 3 prior
  authorisation.
* [decreto] 90: CEDIC deadlines (15 September, 2 December), prior authorisation of deposits outside IGCP, CEDIC cap,
  competence for budget changes (n.º 9, 10).
* [decreto] 91: treasury-unity exemptions (n.º 4, 15), subjection of the n.º 5 funds, 2-year dispensation cap (n.º 7),
  reporting despite dispensation (n.º 9), delivery of income by the end of the following month (n.º 10), dispensation
  of delivery (n.º 11).
* [decreto] 92: FEFSS keeps the nominal value of Portuguese public debt held on 31 December 2023 until 31 March 2024.
* [decreto] 93: credit-card payments only with the «Tesouro Português» card, Base Viagens for travel, eligible holders,
  one-month issuance, municipalities.
* [decreto] 96, 97, 98, 99, 101, 102: reporting deadlines; 96 n.º 2 dispensation; 98 n.º 5-6 retention of 10 % and
  restitution (90 % if reiterated).
* [decreto] 105: CIG/DGO information within 60 days of entry into force and by 28 February of the following year.

## Modelling choices and readings
* Money in cents; percentages cross-multiplied, never rounded.
* Judgment facts, authorisations and the classifications of other acts are `Bool` inputs. External values (the base
  limit of DL 197/99 art. 22 n.º 1 b), the per-m² limits of art. 115 n.º 3 a), the entry-into-force date of this
  decree-law, the first working day of a year) are parameters; nothing about those texts is asserted.
* Working-day deadlines (49 n.º 2, 97 n.º 2-3) take the count of working days elapsed as input.
  Other day counts are calendar days, with the national holidays of `Law.Prazos` for their end.
* The days named, or the end of a period, for a report, a delivery or a payment pass from a Sunday
  or holiday to the next working day (`passaFim`, `fimDoPrazo`, Código Civil, arts. 279 e) and
  296): arts. 50 n.os 3 to 5, 78 n.º 2, 86, 88, 90, 91 n.º 10, 93 n.º 5, 96 to 99, 101, 102 and
  105. In the other reading they stay where they fall. The dates of arts. 80 and 92 do not pass:
  the first close the budget year, the second ends a duration. In the other reading they pass too,
  as the last day to pay, to collect or to hold (5 January 2025 was a Sunday).
* 47 n.º 1 b): "não exceda 5 % da execução" read literally (≤ 5 % of the 2023 execution) or as "não exceda em 5 %"
  (≤ 105 %); `art47_b_readings_differ`. DL 10/2023 art. 48 n.º 1 b) had 7 % of the 2022 execution;
  `art47_b_tightened_from_2023`.
* 92 "mantém o valor nominal" read as "not below" the 31 December 2023 value.

## Findings
* 47 n.º 1 c): «um perfil interanual homogéneo em que a despesa anualizada em cada um dos anos não
  ultrapasse 20 % da despesa média anualizada». Only the drafting error is claimed: as written, no
  year may exceed a fifth of the average, which only a null expenditure meets
  (`art47_c_literal_sum_nonpos`, `art47LimitWaived_literal_eq_false_of_sum_pos`). That the exemption
  of n.º 1 could never apply to a real charge is not claimed: the «perfil interanual homogéneo»
  shows that the limit is a deviation of 20 % from the average, which a flat profile meets
  (`art47_c_deviation_flat_ok`). DL 10/2023 art. 48 n.º 1 c) has the same words.
* 91 n.º 11: «pode autorizar a dispensa da entrega de rendimentos em 2023 prevista no número
  anterior, bem como a entrega de rendimentos obtidos em anos anteriores». Depends on the reading.
  To the letter, this 2024 decree allows a dispensation only for income of 2023 and earlier years,
  never for that of 2024 (`art91_n11_literal_excludes_2024`).
  - «2023» is a year left without an update, and the year of execution was meant: the letter leaves
    out the income of 2024. The earlier execution decrees name their own year in the same rule: «em
    2018» (DL 33/2018 art. 104 n.º 9), «em 2019» (DL 84/2019 art. 115 n.º 10), «em 2022» (DL 53/2022
    art. 102 n.º 9) and «em 2023» (DL 10/2023 art. 91 n.º 9).
  - «2023» is meant: the dispensation is only for the income of years already closed. No defect.

## Notes (not findings)
* 47 n.º 2 adds the clinical-consumables rubric "à alínea a) do número anterior"; the rubric list is in alínea e)
  (same wording in DL 10/2023 art. 48 n.º 2). Read as e); no rule is lost.
* 48 n.º 1: "considera-se aumentado para 500 000" is modelled as the limit becoming 500 000 € (if the base were higher
  the word "aumentado" would not fit; not decided).
* 85 n.º 2: an operation ≤ 500 000 € still needs appraisal once the year's accumulated borrowing exceeds 1 250 000 €
  (`art85_small_operation_caught_by_cumulative`).
* 97 n.º 4 (day 30) and n.º 6-7 (end of the month) give different quarterly deadlines in 31-day months
  (`art97_quarterly_deadlines_differ`): different documents, so no conflict.
* 98 n.º 6: under reiteration 1 % of the monthly transfer is lost for good (`art98_reiterated_loss`).

## Left out
* Pure organisational parts: 49 n.º 1 (beyond the global dispensation flag), 50 n.º 1-2, 7, 54 n.º 8, 77 n.º 1-3,
  86 a), 88 n.º 2, 90 n.º 1, 4, 6-8, 11-12, 91 n.º 1-3, 8, 12-14, 16, 92 n.º 2, 93 n.º 2, 6, 96 n.º 3, 97 n.º 1, 5, 8,
  98 n.º 1, 3, 7, 99 n.º 1 a), c), 2, 101 n.º 1 a)-c), e), 2, 5-6, 102 n.º 2 a).
-/

namespace Law.Acts.DL_17_2024.P020
open Law
open Law.Prazos (addMonths fimDoPrazo passaFim)

/-! ## Calendar helpers -/

/-- The month after (y, m). -/
def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month after (y, m). -/
def dayOfNextMonth (y m d : Nat) : Date := let p := nextMonth y m; ⟨p.1, p.2, d⟩

/-- Last day of the month after (y, m). -/
def endOfNextMonth (y m : Nat) : Date :=
  let p := nextMonth y m; ⟨p.1, p.2, Date.daysInMonth p.1 p.2⟩

/-- Last month of quarter q (1-4). -/
def quarterEndMonth (q : Nat) : Nat := 3 * q

/-! ## Art. 47 -/

/-- Economic-classification rubrics named in art. 47. -/
inductive Rubric
  | r020104 | r020105 | r020106 | r020109   -- bens
  | r020201 | r020202 | r020218             -- serviços
  | r020111                                 -- material de consumo clínico
  | other
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 47 n.º 1 e), n.º 2 (vigor 1900-01-01). Eligible rubrics; 02.01.11 only for entities
of the health budget programme. -/
def art47RubricEligible (r : Rubric) (healthProgramme : Bool) : Bool :=
  match r with
  | .r020111 => healthProgramme
  | .other => false
  | _ => true

/-- Source: DL 17/2024 [decreto] art. 47 n.º 1 b) (vigor 1900-01-01). Literal reading: the average annualised charge does
not exceed 5 % of the charge executed in 2023. -/
def art47bLiteral (avgAnnual exec2023 : Cents) : Bool := decide (avgAnnual * 100 ≤ exec2023 * 5)

/-- Source: DL 17/2024 [decreto] art. 47 n.º 1 b) (vigor 1900-01-01). Reading "não exceda em 5 %": at most 105 % of the
2023 execution. -/
def art47bIncrease (avgAnnual exec2023 : Cents) : Bool := decide (avgAnnual * 100 ≤ exec2023 * 105)

/-- Source: DL 10/2023 [decreto] art. 48 n.º 1 b) (vigor 1900-01-01). Previous year's version, literal reading: not more
than 7 % of the charge executed in 2022. -/
def dl10_2023Art48bLiteral (avgAnnual execPrev : Cents) : Bool := decide (avgAnnual * 100 ≤ execPrev * 7)

/-- Source: DL 17/2024 [decreto] art. 47 n.º 1 c) (vigor 1900-01-01). Literal reading: each year's charge is at most 20 %
of the average annualised charge (average = sum / number of years, cross-multiplied). -/
def art47cLiteral (years : List Cents) : Bool :=
  years.all fun x => decide (5 * ((years.length : Int) * x) ≤ years.sum)

/-- Source: DL 17/2024 [decreto] art. 47 n.º 1 c) (vigor 1900-01-01). Intended reading: each year's charge deviates from
the average by at most 20 % of the average. -/
def art47cDeviation (years : List Cents) : Bool :=
  years.all fun x =>
    decide (5 * ((years.length : Int) * x - years.sum) ≤ years.sum) &&
    decide (5 * (years.sum - (years.length : Int) * x) ≤ years.sum)

/-- Source: DL 17/2024 [decreto] art. 47 n.º 1 (vigor 1900-01-01). The value limit does not apply when a)–e) hold
cumulatively (b) and c) passed in, so either reading can be plugged). -/
def art47LimitWaived (identicalObject condB condC arrears : Bool) (r : Rubric) (healthProgramme : Bool) : Bool :=
  identicalObject && condB && condC && !arrears && art47RubricEligible r healthProgramme

/-- Source: DL 17/2024 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Publication in the DR when the commitment exceeds
500 000 € in some economic year following that of the opening of the procedure. -/
def art47PublicationRequired (followingYears : List Cents) : Bool :=
  followingYears.any fun x => decide (50000000 < x)

theorem art47_b_readings_differ :
    art47bLiteral 102000 100000 = false ∧ art47bIncrease 102000 100000 = true := by decide

/-- The 2024 literal ceiling (5 %) is strictly tighter than the 2023 one (7 %). -/
theorem art47_b_tightened_from_2023 (a e : Cents) (he : 0 ≤ e) :
    art47bLiteral a e = true → dl10_2023Art48bLiteral a e = true := by
  simp only [art47bLiteral, dl10_2023Art48bLiteral, decide_eq_true_eq]
  unfold Cents at *; omega

private theorem sum_bound (c k b : Int) :
    ∀ l : List Int, (∀ x ∈ l, c * (k * x) ≤ b) → c * (k * l.sum) ≤ (l.length : Int) * b
  | [], _ => by simp
  | x :: t, h => by
    have hx := h x (by simp)
    have ht := sum_bound c k b t (fun y hy => h y (by simp [hy]))
    simp only [List.sum_cons, List.length_cons]
    push_cast
    rw [Int.mul_add, Int.mul_add, Int.add_mul, Int.one_mul]
    omega

/-- Finding (drafting error only): read literally, n.º 1 c) forces the total (hence, with
non-negative years, every year) to be zero. -/
theorem art47_c_literal_sum_nonpos (years : List Cents) (hne : years ≠ [])
    (h : art47cLiteral years = true) : years.sum ≤ 0 := by
  have hall : ∀ x ∈ years, 5 * ((years.length : Int) * x) ≤ years.sum := by
    intro x hx
    have := List.all_eq_true.mp h x hx
    simpa using this
  have hb := sum_bound 5 (years.length : Int) years.sum years hall
  have hn : (0 : Int) < years.length := by
    cases years with
    | nil => exact absurd rfl hne
    | cons _ _ => simp
  apply Int.not_lt.mp
  intro hs
  have := Int.mul_pos hn hs
  omega

/-- The same drafting error: under the literal reading no commitment with positive charges gets the
waiver. That the exemption never applies is not claimed: «perfil interanual homogéneo» shows that
the limit is a deviation from the average. -/
theorem art47LimitWaived_literal_eq_false_of_sum_pos (years : List Cents) (hne : years ≠ [])
    (hpos : 0 < years.sum) (a d : Bool) (r : Rubric) (hp b : Bool) :
    art47LimitWaived a b (art47cLiteral years) d r hp = false := by
  have : art47cLiteral years = false := by
    cases hc : art47cLiteral years
    · rfl
    · have := art47_c_literal_sum_nonpos years hne hc
      unfold Cents at *; omega
  simp [art47LimitWaived, this]

/-- Under the deviation reading a flat three-year profile qualifies. -/
theorem art47_c_deviation_flat_ok : art47cDeviation [100000, 100000, 100000] = true := by decide

/-! ## Art. 48 -/

/-- Source: DL 17/2024 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Value limit of DL 197/99 art. 22 n.º 1 b) (a
parameter) raised to 500 000 € for the 25 April 50th anniversary, 50 years of democracy, Camões V centenary and capitals
of culture. -/
def art48ValueLimit (coveredInitiative : Bool) (baseLimit : Cents) : Cents :=
  if coveredInitiative then 50000000 else baseLimit

/-- Source: DL 17/2024 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Contracts or protocols with municipalities or parishes
for those initiatives: Lei 73/2013 art. 22 does not apply; approval of the culture minister required. -/
def art48ContractAllowed (cultureMinisterApproved : Bool) : Bool := cultureMinisterApproved

/-! ## Art. 49 -/

/-- Source: DL 17/2024 [decreto] art. 49 n.º 2 (vigor 1900-01-01). The art. 42 n.º 4 LOE authorisation is deemed granted
after 45 working days without a decision of the sectoral minister. -/
def art49Granted (expressDecision : Option Bool) (workingDaysElapsed : Nat) : Bool :=
  match expressDecision with
  | some d => d
  | none => decide (45 ≤ workingDaysElapsed)

/-- Kinds of service contract for art. 49 n.º 3. -/
inductive ServiceKind | tarefa | avenca | other
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 49 n.º 3 (vigor 1900-01-01). Exempt from the prior authorisation of art. 42 n.º 1-3
LOE when the global annual increase over the previous year, per entity, is at most 20 000 €, save tarefa/avença
(art. 44 LOE). -/
def art49n3Exempt (k : ServiceKind) (thisYear prevYear : Cents) : Bool :=
  k == .other && decide (thisYear - prevYear ≤ 2000000)

/-- Procedures allowed by art. 49 n.º 4 c). -/
inductive Procedure | publicTender | limitedTenderPrequal | other
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 49 n.º 4 (vigor 1900-01-01). Dispensation from art. 42 n.º 2 LOE for a contract
with identical object to one in force in 2023: base price ≤ 104 % of the 2023 annualised price, criterion of CCP
art. 74 n.º 1 b), public tender or limited tender with prequalification. -/
def art49n4Dispensed (identicalObject2023 : Bool) (basePrice price2023 : Cents) (criterionB : Bool)
    (p : Procedure) : Bool :=
  identicalObject2023 && decide (basePrice * 100 ≤ price2023 * 104) && criterionB && p != .other

/-- Source: DL 17/2024 [decreto] art. 49 n.º 1 (vigor 1900-01-01). The art. 42 n.º 4 LOE dispensation may be granted
globally to a set of contracts: one dispensation covers each contract in the set. -/
def art49CoveredByGlobal (inSet globalDispensation : Bool) : Bool := inSet && globalDispensation

/-! ## Art. 50 -/

/-- Source: DL 17/2024 [decreto] art. 50 n.º 3, 5 (vigor 1900-01-01). Impossibility deemed demonstrated without a reply
once 10 consecutive days are over, or 30 for a request covering the whole activity plan. -/
def art50ImpossibilityDeemed (planRequest : Bool) (submitted today : Date) (replied : Bool) : Bool :=
  !replied && decide (fimDoPrazo submitted (if planRequest then 30 else 10) < today)

/-- Asked on 4 March 2024, the entity may still answer on the 14th; asked on the 7th, until Monday
the 18th. -/
example : [14, 15].map (fun d => art50ImpossibilityDeemed false ⟨2024, 3, 4⟩ ⟨2024, 3, d⟩ false) =
      [false, true] ∧
    [18, 19].map (fun d => art50ImpossibilityDeemed false ⟨2024, 3, 7⟩ ⟨2024, 3, d⟩ false) =
      [false, true] := by
  decide +kernel

/-- Source: DL 17/2024 [decreto] art. 50 n.º 4 (vigor 1900-01-01). Hiring external lawyers for judicial representation
is communicated to JurisAPP within 10 days. -/
def art50JurisAppTimely (hired communicated : Date) : Bool :=
  decide (communicated ≤ fimDoPrazo hired 10)

/-- Hired on 7 March 2024, the ten days end on Sunday the 17th and pass to the 18th. -/
example : [18, 19].map (fun d => art50JurisAppTimely ⟨2024, 3, 7⟩ ⟨2024, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 17/2024 [decreto] art. 50 n.º 6, 8, 9, 10 (vigor 1900-01-01). Whether art. 43 LOE (save its n.º 3-4 for
n.º 10) applies: not for IT work on the entity's mission, MNE external services, SOEs (art. 51 instead), or DL 54/2022
work. -/
def art50Art43Applies (itOnMission mneExternal soe dl54_2022 : Bool) : Bool :=
  !itOnMission && !mneExternal && !soe && !dl54_2022

/-! ## Art. 54 -/

/-- Source: DL 17/2024 [decreto] art. 54 n.º 4, 5 (vigor 1900-01-01). Consular revenue may fund the posts in the country
of origin when repatriation is impossible for reasons beyond the MNE, or when external exchange rates cause a loss above
50 % of the revenue collected. -/
def art54LocalUseAllowed (repatriationImpossible : Bool) (loss collected : Cents) : Bool :=
  repatriationImpossible || decide (2 * loss > collected)

/-- Source: DL 17/2024 [decreto] art. 54 n.º 6 (vigor 1900-01-01). Exceptionally, a local exchange rate may be applied
when the Banco de Portugal rate causes a loss above 50 % of the revenue that would be collected. -/
def art54LocalRateAllowed (lossAtBdPRate wouldCollect : Cents) : Bool := decide (2 * lossAtBdPRate > wouldCollect)

/-- Destinations of revenue in art. 54. -/
inductive RevenueKind | mneSpaces | taxRefundsFRI | cooperationCofinancing | mneProperty | inovContacto | other
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 54 n.º 1, 2, 3, 7, 9 (vigor 1900-01-01). Whether the revenue is consigned or
allocated by art. 54. -/
def art54Allocated : RevenueKind → Bool
  | .other => false
  | _ => true

/-! ## Art. 77 -/

/-- Source: DL 17/2024 [decreto] art. 77 n.º 4 (vigor 1900-01-01). Lojas/Espaços Cidadão protocols: up to 15 years and
annual expense ≤ 12 000 € per entity, excluding the space-occupation value. -/
def art77ProtocolWithinLimits (years : Nat) (annualTotal spaceComponent : Cents) : Bool :=
  decide (years ≤ 15) && decide (annualTotal - spaceComponent ≤ 1200000)

/-- Source: DL 17/2024 [decreto] art. 77 n.º 5, 6 (vigor 1900-01-01). ESTAMO opinion dispensed (mere communication) when
the price per m² does not exceed the art. 115 n.º 3 a) limit for the location (a parameter). -/
def art77EstamoDispensed (pricePerM2 limitForLocation : Cents) : Bool := decide (pricePerM2 ≤ limitForLocation)

/-- A 15-year protocol of 50 000 € a year stays within the cap when 40 000 € of it is space occupation. -/
theorem art77_space_excluded : art77ProtocolWithinLimits 15 5000000 4000000 = true := by decide

/-! ## Art. 78 -/

/-- Source: DL 17/2024 [decreto] art. 78 n.º 1 (vigor 1900-01-01). Amount transferred by DGTF at the end of each quarter
for Azores inter-island public service. -/
def art78QuarterlyTransfer : Cents := 251311125

/-- Source: DL 17/2024 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Settlements within six months of homologation of the
IGF report. -/
def art78SettlementDeadline (homologation : Date) : Date := passaFim (addMonths homologation 6)

theorem art78_annual_total : 4 * art78QuarterlyTransfer = 1005244500 := by decide

/-! ## Art. 80 -/

/-- Source: DL 17/2024 [decreto] art. 80 n.º 1 (vigor 1900-01-01). No charges may be incurred that cannot be paid by
5 January of the following year. -/
def art80ChargeAllowed (y : Nat) (latestPayment : Date) : Bool := decide (latestPayment ≤ ⟨y + 1, 1, 5⟩)

/-- Source: DL 17/2024 [decreto] art. 80 n.º 2 (vigor 1900-01-01). Payment means issued by 31 December; reissues reported
to 31 December allowed while the effective value date is not after 5 January. -/
def art80PaymentValid (y : Nat) (issued valueDate : Date) (reissue : Bool) : Bool :=
  if reissue then decide (valueDate ≤ ⟨y + 1, 1, 5⟩) else decide (issued ≤ ⟨y, 12, 31⟩)

/-- Source: DL 17/2024 [decreto] art. 80 n.º 3 (vigor 1900-01-01). Revenue originated or authorised by 31 December and
collected by 5 January counts for year y. -/
def art80CountsForYear (y : Nat) (originated collected : Date) : Bool :=
  decide (originated ≤ ⟨y, 12, 31⟩) && decide (collected ≤ ⟨y + 1, 1, 5⟩)

/-! ## Art. 85 -/

/-- Source: DL 17/2024 [decreto] art. 85 n.º 1-3 (vigor 1900-01-01). Prior IGCP appraisal of a financing operation of a
service/fund with administrative and financial autonomy (incl. EPR): above 500 000 €, or when the year's accumulated
borrowing exceeds 1 250 000 €; not for DGTF financing subject to IGCP quotation. -/
def art85NeedsIgcp (amount accumulatedInYear : Cents) (dgtfQuoted : Bool) : Bool :=
  !dgtfQuoted && (decide (50000000 < amount) || decide (125000000 < accumulatedInYear))

theorem art85_small_operation_caught_by_cumulative :
    art85NeedsIgcp 10000000 130000000 false = true := by decide

/-! ## Art. 86, 88 -/

/-- Source: DL 17/2024 [decreto] art. 86 b) (vigor 1900-01-01). Quarterly information to DGTF on guaranteed operations
by day 10 of the month after the quarter (a) prior binding opinion on each guarantee is the input `priorOpinion`). -/
def art86ReportDeadline (y q : Nat) : Date := passaFim (dayOfNextMonth y (quarterEndMonth q) 10)

/-- Source: DL 17/2024 [decreto] art. 86 a) (vigor 1900-01-01). A guarantee may be granted only after DGTF's prior
binding opinion on its cabimento. -/
def art86GuaranteeAllowed (priorOpinionFavourable : Bool) : Bool := priorOpinionFavourable

/-- Source: DL 17/2024 [decreto] art. 88 n.º 1 b) (vigor 1900-01-01). Monthly registration with DGO of loans and active
operations by day 10 of the following month. -/
def art88ReportDeadline (y m : Nat) : Date := passaFim (dayOfNextMonth y m 10)

/-- Source: DL 17/2024 [decreto] art. 88 n.º 3 (vigor 1900-01-01). Reimbursable, nationally funded financing that may earn
a performance prize needs prior authorisation of the finance and sectoral ministers. -/
def art88NeedsPriorAuthorisation (reimbursable national prizeEligible : Bool) : Bool :=
  reimbursable && national && prizeEligible

theorem art86_deadline_q4 : art86ReportDeadline 2024 4 = ⟨2025, 1, 10⟩ := by decide +kernel

/-- 10 March 2024 was a Sunday: the movements of February could be registered on the 11th. -/
example : art88ReportDeadline 2024 2 = ⟨2024, 3, 11⟩ := by decide +kernel


/-! ## Art. 90 -/

/-- Source: DL 17/2024 [decreto] art. 90 n.º 2 (vigor 1900-01-01). Projected CEDIC applications communicated to IGCP by
15 September. -/
def art90CedicProjectionDeadline (y : Nat) : Date := passaFim ⟨y, 9, 15⟩

/-- Source: DL 17/2024 [decreto] art. 90 n.º 3 (vigor 1900-01-01). Totals of cash and applications communicated by
2 December; amounts outside IGCP need its prior authorisation. -/
def art90TotalsDeadline (y : Nat) : Date := passaFim ⟨y, 12, 2⟩

/-- 15 September 2024 was a Sunday, and 2 December a Monday. -/
example : art90CedicProjectionDeadline 2024 = ⟨2024, 9, 16⟩ ∧
    art90TotalsDeadline 2024 = ⟨2024, 12, 2⟩ := by decide +kernel

/-- Source: DL 17/2024 [decreto] art. 90 n.º 3 (vigor 1900-01-01). Deposits or applications outside IGCP require IGCP's
prior authorisation. -/
def art90OutsideDepositAllowed (outsideIgcp igcpAuthorised : Bool) : Bool := !outsideIgcp || igcpAuthorised

/-- Source: DL 17/2024 [decreto] art. 90 n.º 5 (vigor 1900-01-01). Year-end CEDIC application by IGCP, maturing on the
first working day of the next year (a parameter), up to the year's financing needs. -/
def art90CedicValid (amount financingNeeds : Cents) (maturity firstWorkingDayNextYear : Date) : Bool :=
  decide (amount ≤ financingNeeds) && maturity == firstWorkingDayNextYear

/-- Who approves a budget change for CEDIC applications. -/
inductive Approver | entityHead | authorisedByLaw | general
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 90 n.º 9, 10 (vigor 1900-01-01). Budget changes for CEDIC: authorised directly
(n.º 10, constitution under n.º 5-6, not financed by general tax revenue); otherwise the entity head when the
expenditure increase is compensated by own or consigned revenue (n.º 9). -/
def art90BudgetChangeApprover (underN5N6 taxFinanced compensatedByOwnRevenue : Bool) : Approver :=
  if underN5N6 && !taxFinanced then .authorisedByLaw
  else if compensatedByOwnRevenue then .entityHead
  else .general

/-! ## Art. 91 -/

/-- Entities listed in art. 91 n.º 4 and n.º 15. -/
inductive TreasuryEntity
  | schoolAbroad | mneExternalNetwork | mdnExternal | dl133Art29n3 | scml | cga | flad | cplOrHigherEd
  | significantCreditInstitution | nonHigherSchool | other
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 91 n.º 4, 15 (vigor 1900-01-01). Exemption from treasury unity for the given
revenue: b) only revenue obtained and held abroad; f) only the protocol matters; h) only heritage, legacies and
donations for testamentary dispositions; n.º 15 schools save tax revenue and EU funds. -/
def art91Exempt (e : TreasuryEntity) (abroad protocolMatter testamentary taxOrEuFunds : Bool) : Bool :=
  match e with
  | .mneExternalNetwork => abroad
  | .cga => protocolMatter
  | .cplOrHigherEd => testamentary
  | .nonHigherSchool => !taxOrEuFunds
  | .other => false
  | _ => true

/-- Source: DL 17/2024 [decreto] art. 91 n.º 5, 6 (vigor 1900-01-01). FAT, FGA, FGD, Fundo de Resolução and SII are
subject to treasury unity for sight balances and matured applications, unless dispensed by the finance minister. -/
def art91FundSubject (sightOrMatured dispensed : Bool) : Bool := sightOrMatured && !dispensed

/-- Source: DL 17/2024 [decreto] art. 91 n.º 7 (vigor 1900-01-01). IGCP dispensation in exceptional, reasoned cases, for
two years at most. -/
def art91IgcpDispensationValid (exceptionalReasoned : Bool) (years : Nat) : Bool :=
  exceptionalReasoned && decide (years ≤ 2)

/-- Source: DL 17/2024 [decreto] art. 91 n.º 9 (vigor 1900-01-01). The n.º 1-2 reporting is owed whether or not the entity
is dispensed. -/
def art91ReportingOwed (_dispensed : Bool) : Bool := true

/-- Source: DL 17/2024 [decreto] art. 91 n.º 10 (vigor 1900-01-01). Income earned outside treasury unity is delivered to
the central treasury by the end of the month after it was obtained. -/
def art91DeliveryDeadline (obtained : Date) : Date :=
  passaFim (endOfNextMonth obtained.y obtained.m)

/-- Source: DL 17/2024 [decreto] art. 91 n.º 11 (vigor 1900-01-01). Literal reading: the finance minister may dispense
delivery of income of 2023 and earlier years (exceptional cases, deposit-protection systems or dispensed entities). -/
def art91n11DispensableLiteral (eligibleCase : Bool) (incomeYear : Nat) : Bool :=
  eligibleCase && decide (incomeYear ≤ 2023)

/-- Source: DL 17/2024 [decreto] art. 91 n.º 11 (vigor 1900-01-01). Current-year reading: "2023" taken as the year of
execution (2024), plus earlier years. -/
def art91n11DispensableCurrentYear (eligibleCase : Bool) (incomeYear : Nat) : Bool :=
  eligibleCase && decide (incomeYear ≤ 2024)

/-- Finding that depends on the reading: to the letter no 2024 income can be dispensed, and it can
if «2023» stands for the year of execution. It is no defect if only the income of closed years was
meant. -/
theorem art91_n11_literal_excludes_2024 (c : Bool) :
    art91n11DispensableLiteral c 2024 = false ∧ art91n11DispensableCurrentYear true 2024 = true := by
  cases c <;> decide

theorem art91_delivery_example : art91DeliveryDeadline ⟨2024, 1, 15⟩ = ⟨2024, 2, 29⟩ := by
  decide +kernel

/-! ## Art. 92 -/

/-- Source: DL 17/2024 [decreto] art. 92 n.º 1 (vigor 1900-01-01). Until 31 March 2024 the FEFSS keeps (does not go
below) the nominal value of Portuguese public debt held on 31 December 2023. -/
def art92HoldingCompliant (d : Date) (nominalNow nominal20231231 : Cents) : Bool :=
  !decide (d ≤ ⟨2024, 3, 31⟩) || decide (nominal20231231 ≤ nominalNow)

/-! ## Art. 93 -/

/-- Means used for a credit-card payment. -/
inductive Card | tesouroPortugues | tesouroBaseViagens | otherCard
  deriving DecidableEq, Repr

/-- Source: DL 17/2024 [decreto] art. 93 n.º 1, 3, 7 (vigor 1900-01-01). Credit-card payments by entities subject to
treasury unity (and municipalities with IGCP accounts holding the card) only with «Tesouro Português»; travel and
lodging under Portaria 194/2018 with its Base Viagens version. -/
def art93CardPaymentAllowed (subject : Bool) (travel : Bool) (c : Card) : Bool :=
  if !subject then true
  else if travel then c == .tesouroBaseViagens
  else c != .otherCard

/-- Source: DL 17/2024 [decreto] art. 93 n.º 4 (vigor 1900-01-01). Eligible holders: top managers or equivalent, and
managers or staff with own or delegated purchasing competence. -/
def art93HolderEligible (topManager purchasingCompetence : Bool) : Bool := topManager || purchasingCompetence

/-- Source: DL 17/2024 [decreto] art. 93 n.º 5 (vigor 1900-01-01). IGCP ensures the card within one month of the
request. -/
def art93IssueDeadline (requested : Date) : Date := passaFim (addMonths requested 1)

theorem art93_issue_end_of_january : art93IssueDeadline ⟨2024, 1, 31⟩ = ⟨2024, 2, 29⟩ := by
  decide +kernel

/-! ## Art. 96 -/

/-- Source: DL 17/2024 [decreto] art. 96 n.º 1 (vigor 1900-01-01). Monthly registration of available funds, commitments,
payables and arrears by day 10 of the following month. -/
def art96RegistrationDeadline (y m : Nat) : Date := passaFim (dayOfNextMonth y m 10)

/-- Source: DL 17/2024 [decreto] art. 96 n.º 4 (vigor 1900-01-01). ACSS, DGAL, IGFSS and the regional subsector send the
compiled information to DGO by day 15 of that month. -/
def art96CompiledDeadline (y m : Nat) : Date := passaFim (dayOfNextMonth y m 15)

/-- Source: DL 17/2024 [decreto] art. 96 n.º 2 (vigor 1900-01-01). Municipalities/parishes that met art. 58 n.º 5-6 LOE
and are outside Lei 8/2012 and DL 127/2012 need not send the available-funds map; arrears still reported. -/
def art96FundsMapOwed (municipality metArt58 excludedFromLcpa : Bool) : Bool :=
  !(municipality && metArt58 && excludedFromLcpa)

/-! ## Art. 97 -/

/-- Source: DL 17/2024 [decreto] art. 97 n.º 2, 3 (vigor 1900-01-01). Monthly SIGO registration by the 3rd working day of
the following month; during the first semester exceptionally by the 5th. `workingDay` is the ordinal of the working day
of the following month on which it is made. -/
def art97MonthlyTimely (reportMonth workingDay : Nat) : Bool :=
  decide (workingDay ≤ (if reportMonth ≤ 6 then 5 else 3))

/-- Source: DL 17/2024 [decreto] art. 97 n.º 4 (vigor 1900-01-01). Quarterly budget-execution report by day 30 of the
month after the quarter (not for art. 34 entities). -/
def art97ReportDeadline (y q : Nat) (art34Entity : Bool) : Option Date :=
  if art34Entity then none else some (passaFim (dayOfNextMonth y (quarterEndMonth q) 30))

/-- Source: DL 17/2024 [decreto] art. 97 n.º 6, 7 (vigor 1900-01-01). Quarterly trial balance and debt-stock information
by the end of the month after the quarter. -/
def art97BalanceDeadline (y q : Nat) : Date := passaFim (endOfNextMonth y (quarterEndMonth q))

theorem art97_quarterly_deadlines_differ :
    art97ReportDeadline 2024 2 false = some ⟨2024, 7, 30⟩ ∧
      art97BalanceDeadline 2024 2 = ⟨2024, 7, 31⟩ := by decide +kernel

/-! ## Art. 98 -/

/-- Source: DL 17/2024 [decreto] art. 98 n.º 2 (vigor 1900-01-01). Monthly accounts sent to ACSS by day 10 of the
following month. -/
def art98MonthlyDeadline (y m : Nat) : Date := passaFim (dayOfNextMonth y m 10)

/-- Source: DL 17/2024 [decreto] art. 98 n.º 4 (vigor 1900-01-01). ACSS sends SNS execution to DGO by day 15. -/
def art98AcssToDgoDeadline (y m : Nat) : Date := passaFim (dayOfNextMonth y m 15)

/-- Source: DL 17/2024 [decreto] art. 98 n.º 5 (vigor 1900-01-01). Retention of 10 % of the monthly transfer for
missing, insufficient or unreliable information (by ACSS for SOEs, DGO for SPA), in 10⁻⁵ cent. -/
def art98Retention (breach : Bool) (monthlyTransfer : Cents) : Int :=
  if breach then scaled monthlyTransfer 10000 else 0

/-- Source: DL 17/2024 [decreto] art. 98 n.º 6 (vigor 1900-01-01). Restitution in tenths: all once the information is
provided, only 90 % if reiterated. -/
def art98RestitutionTenths (retained : Int) (provided reiterated : Bool) : Int :=
  if !provided then 0 else if reiterated then 9 * retained else 10 * retained

/-- Under reiteration 1 % of the monthly transfer is lost for good (in 10⁻⁶ cent: tenths of 10⁻⁵ cent). -/
theorem art98_reiterated_loss (t : Cents) :
    10 * art98Retention true t - art98RestitutionTenths (art98Retention true t) true true = scaled t 10000 := by
  simp [art98Retention, art98RestitutionTenths]; omega

/-! ## Art. 99 -/

/-- Source: DL 17/2024 [decreto] art. 99 n.º 1 b) (vigor 1900-01-01). Regional monthly budget execution to DGO by day 15
of the following month. -/
def art99MonthlyDeadline (y m : Nat) : Date := passaFim (dayOfNextMonth y m 15)

/-- Source: DL 17/2024 [decreto] art. 99 n.º 1 d) (vigor 1900-01-01). Reclassified regional entities: by the end of the
month after the quarter. -/
def art99ReclassifiedDeadline (y q : Nat) : Date := passaFim (endOfNextMonth y (quarterEndMonth q))

/-- Source: DL 17/2024 [decreto] art. 99 n.º 1 e) (vigor 1900-01-01). Budget-balance and debt-limit information by
15 February of the following year. -/
def art99BalanceDebtDeadline (y : Nat) : Date := passaFim ⟨y + 1, 2, 15⟩

/-! ## Art. 101 -/

/-- Source: DL 17/2024 [decreto] art. 101 n.º 1 d) (vigor 1900-01-01). FSM eligible-expenditure statement per semester:
by the end of July (1st) and of January of the following year (2nd). -/
def art101FsmDeadline (y semester : Nat) : Date :=
  passaFim (if semester = 1 then ⟨y, 7, 31⟩ else ⟨y + 1, 1, 31⟩)

/-- Source: DL 17/2024 [decreto] art. 101 n.º 3 (vigor 1900-01-01). Local subsector commitments and arrears: monthly by
day 10 of the following month. -/
def art101ArrearsDeadline (y m : Nat) : Date := passaFim (dayOfNextMonth y m 10)

/-- Source: DL 17/2024 [decreto] art. 101 n.º 4 (vigor 1900-01-01). Intermunicipal entities: loans and total debt within
the 10 days after the quarter. -/
def art101IntermunicipalDeadline (y q : Nat) : Date :=
  passaFim (dayOfNextMonth y (quarterEndMonth q) 10)

/-! ## Art. 102 -/

/-- Source: DL 17/2024 [decreto] art. 102 n.º 1 (vigor 1900-01-01). Social-security bodies send monthly execution to
IGFSS by the 7th day of the following month. -/
def art102ToIgfssDeadline (y m : Nat) : Date := passaFim (dayOfNextMonth y m 7)

/-- Source: DL 17/2024 [decreto] art. 102 n.º 2 b) (vigor 1900-01-01). IGFSS registers monthly execution by day 18. -/
def art102MonthlyDeadline (y m : Nat) : Date := passaFim (dayOfNextMonth y m 18)

/-- Source: DL 17/2024 [decreto] art. 102 n.º 2 c), d), e), g) (vigor 1900-01-01). Quarterly items: c), d) by day 18 of
the month after the quarter; e), g) by its end. -/
def art102QuarterlyDeadline (y q : Nat) (byDay18 : Bool) : Date :=
  passaFim (if byDay18 then dayOfNextMonth y (quarterEndMonth q) 18
    else endOfNextMonth y (quarterEndMonth q))

/-- Source: DL 17/2024 [decreto] art. 102 n.º 2 f) (vigor 1900-01-01). Debt and assets data under Reg. 479/2009 by
31 January and 31 July. -/
def art102DebtDataDeadlines (y : Nat) : List Date :=
  [passaFim ⟨y, 1, 31⟩, passaFim ⟨y, 7, 31⟩]

/-- For the months of 2024, IGFSS receives the data before the last day to register them, once both
days have passed to a working day. -/
example : ∀ m ∈ List.range' 1 12,
    art102ToIgfssDeadline 2024 m < art102MonthlyDeadline 2024 m := by decide +kernel

/-! ## Art. 105 -/

/-- Source: DL 17/2024 [decreto] art. 105 a), b) (vigor 1900-01-01). Domestic-violence budget information to CIG and DGO:
appropriations within 60 days of entry into force (a parameter); execution and exemption estimate by 28 February of the
following year. -/
def art105Deadline (appropriations : Bool) (entryIntoForce : Date) (y : Nat) : Date :=
  passaFim (if appropriations then entryIntoForce.addDays 60 else ⟨y + 1, 2, 28⟩)

end Law.Acts.DL_17_2024.P020
