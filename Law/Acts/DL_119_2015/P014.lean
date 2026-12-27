import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 119/2015 (Regulamento da Caixa de Previdência dos Advogados e Solicitadores, CPAS), batch 014

## Articles formalized (all in the `[anexo]`, the Regulamento)
* Art. 61 (survivor subsidy: who may request it, beneficiary aged 70 or with 10 years of career, no debt).
* Art. 62 (value: spouse percentage by IRS income in RMMG brackets, children 20 %/30 %, doubled without spouse,
  equal split among children).
* Art. 63 (entitlement: spouse married at least one year; spouse under 35 for five years unless incapacitated;
  children under 18, 18-25 students, incapacitated without age limit; n.º 4 income/activity condition).
* Art. 67 (five-year deadline to request), art. 68 (one-year prescription of each instalment).
* Art. 71 (assistance: categories, extension, extraordinary subsidy of one IAS for at most 180 days, n.º 5 exemption
  from the second part of art. 72 n.º 1).
* Art. 75 (application file completeness, five-day period of the rapporteur).
* Art. 79 (monthly contribution: due date, rate by year, exemptions), art. 79-A (IC update clamped to [0, 5 p.p.]).
* Art. 80 n.os 2-9 (minimum escalão, declaration deadlines, change by 30 November, official fixing).
* Art. 81-A (suspension of contributions: conditions, carência presumption, duration, prorogation, alternation),
  art. 81-B (temporary 4th escalão, at most 6 months).
* Art. 82 (suspension of benefits: frames 1-6 months and 2-12 months, effects, restitution).
* Art. 85 (allocation of contributions: at least 80 % / at most 15 % / at most 5 %), art. 87 (administration budget
  at most 5 % of total revenue).
* Art. 95, 96 (annual report calendar: 31 March, 8 April, 10-20 April, 30 April, three years online).
* Art. 102-106 (transitional regime: pension right in formation, combined pension and invalidity subsidy, ongoing
  pension improvements, contributions for the traineeship period).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). RMMG, IAS, the IPC and the pension/formula values are
  parameters. Judgment facts (incapacity attested by the junta médica, "comprovada emergência social", "quebra abrupta",
  serious illness as decided by the direção) are Bool inputs.
* Periods in months/years use `Law.Civil.GeralObrigacoes.addMonths`/`addYears`; day periods are
  calendar days (the Regulamento does not say how to count them).
* The last day to act or to pay (arts. 67, 75 n.º 5, 79 n.º 1, 80 n.os 4-5 and 8, 105 n.º 2, 106)
  passes from a Sunday or holiday to the next working day (Código Civil, arts. 279 e) and 296,
  `passaFim`, `fimDoPrazo`). Other reading for the five days of the rapporteur (art. 75 n.º 5):
  working days (CPA art. 87). The calendar dates of arts. 95 and 96 are given as written.
* Art. 68: an end of the year of prescription on a Sunday or holiday passes to the next working day
  (Código Civil, arts. 279 e) and 296, `passaFim`). The other reading: a prescription is a
  duration, and its end does not pass.
* Art. 62 n.º 1 c) "caso não haja cônjuge sobrevivo" is read literally (a surviving spouse exists), not as "no spouse
  entitled". The two readings differ when a spouse survives but is not or no longer entitled (married less than a
  year, or under 35 after five years): `art62_readings_differ`. Art. 62 n.º 2 "repartidos por igual entre os filhos"
  is read as applying to the children's amount only. Shares are kept exact (no rounding rule in the text).
* Art. 63 n.º 3 b) "Dos 18 aos 25 anos" is read as completed age 18..25 (i.e. up to the eve of the 26th birthday);
  the spouse's age in n.º 2 is taken at the date of death. Art. 63 n.º 4 "não exercerem atividade ... ou, exercendo-a
  ou não, se o respetivo rendimento ... for inferior a 12 RMMG" is read as: no such activity, or income below 12 RMMG.
* Art. 80 n.º 2 b)-d) "até ao fim do primeiro/segundo/terceiro ano civil após a inscrição" is read with the first civil
  year after inscription = inscription year + 1 (n.º 3: counted from the first inscription, suspensions irrelevant).
  The 4th-escalão minimum of d) for extraordinary beneficiaries and (when applicable) pensioners is an input flag.
* Art. 80 n.º 8: a change declared after 30 November is outside the text (`none`).
* Art. 81-A n.º 7 presumption: 4·income < 12·RMMG·(4 + 2·[spouse] + [dependents]), i.e. 12 RMMG + 50 % + 25 % each.
* Art. 82: "um a seis meses" / "dois meses a um ano" are inclusive frames in months.
* Art. 95/96 dates are per report year `y` (accounts of year `y-1`).
* Art. 103 n.º 1 formula is missing in the DB text ("ver documento original"): it is a parameter; the rest of the
  article (eligibility, full years, floor, sustainability factor, factor year) is formalized.
* Entry into force of the Regulamento: first day of the month after publication (decreto art. 5; publication
  2015-06-29, from the DB header) = 2015-07-01.

## Findings
* Art. 103 n.os 3-4, depends on the reading of the floor of n.º 3, «tem como limite mínimo o valor
  da pensão de reforma apurado nos termos dos artigos 41.º e 42.º». (A) The floor is the full
  pension of art. 41/42, factor included (art. 41 n.º 5: «é aplicável ao montante da pensão o fator
  de sustentabilidade»; art. 42 is a rule only about the factor). Then n.º 4 applies the factor
  again, «ao valor da pensão de reforma apurado nos termos dos números anteriores», and when the
  floor binds and the factor is below 1 the final pension is strictly below the floor n.º 3
  guarantees: `art103_floor_defeated_by_factor`. (B) The floor is the art. 41 amount before the
  factor, which n.º 4 then applies once to the value of n.os 1-3 (as `combinedPension` does): no
  defect.

## Notes (not findings)
* Art. 103 n.º 4 cites «n.os 3 a 7 do artigo 41.º» for the factor, which art. 41 defines in n.os 5-7 (n.os 3-4 are the
  IPC update of remunerations): wrong cross-reference that changes nothing.
* Art. 80 n.º 2 e) «salvo se já tiver vigorado escalão superior no ano anterior, caso em que continua a ser este»
  makes the minimum a ratchet once the beneficiary is past the first years: with n.º 9 a downward change under n.º 8
  is fixed back to the previous escalão (`art80_ratchet`); only art. 81-B allows a temporary reduction.
* Art. 79 n.º 4 b): the second date («a partir da data em que completem o primeiro grupo de 12 meses ... após aquela
  idade») is always later than the 70th birthday, so read as a disjunction it never adds anything; modelled as exempt
  from age 70.
* Art. 85 c) (5 % of contributions) and art. 87 (5 % of total revenue) use different bases; the art. 85 cap is never
  above the art. 87 cap (`art85_admin_within_art87`).
* Art. 102 n.º 2 window (six years from 2015-07-01) and art. 106 n.º 1 window (60 days) are closed at the DB snapshot
  (`art102_n2_window_closed`, `art106_window_closed`); kept as rules.
* Art. 103 n.º 5 (factor of the year of turning 65) and art. 42 (factor of the year one could have retired) are
  different rules for late retirement; art. 103 is the special rule for the combined pension.
* Art. 80 n.º 2 and art. 95 n.º 4 still say «Câmara dos Solicitadores» alongside «Ordem dos Solicitadores e Agentes de
  Execução»: naming slip.

## Left out
The tables and formula the DB replaces by «(ver documento original)» (art. 80 n.º 1, art. 103
n.º 1), and the provisions with nothing to compute: art. 62 n.º 3 (new calculation when a holder
leaves or appears), art. 75 n.º 6, art. 81-A n.os 8, 9 and 12-14, art. 95 n.os 2-3.
-/

namespace Law.Acts.DL_119_2015.P014
open Law Date
open Law.Civil.GeralObrigacoes (addMonths addYears)
open Law.Prazos (passaFim fimDoPrazo)

/-- Last day of the month of `t`. -/
def endOfMonth (y m : Nat) : Date := ⟨y, m, daysInMonth y m⟩

/-- Source: DL 119/2015 [decreto] art. 5 (vigor 1900-01-01). The decree (and the Regulamento) enters into force on
the first day of the month following publication (DR 2015-06-29), i.e. 2015-07-01. -/
def publication : Date := ⟨2015, 6, 29⟩

/-- Source: DL 119/2015 [decreto] art. 5 (vigor 1900-01-01). First day of the month after publication. -/
def entryIntoForce : Date :=
  if publication.m = 12 then ⟨publication.y + 1, 1, 1⟩ else ⟨publication.y, publication.m + 1, 1⟩

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 7, 1⟩ := by decide

/-! ## Art. 61 — who may request the survivor subsidy -/

/-- Source: DL 119/2015 [anexo] art. 61 (vigor 1900-01-01). On the beneficiary's death (retired or not), the
subsidy may be requested by the surviving spouse or children if the beneficiary was 70 or had at least 10 years of
contributory career, and in either case had no contribution debt. -/
def survivorSubsidyRequestable (ageAtDeath careerYears : Nat) (noDebt : Bool)
    (claimantIsSpouseOrChild : Bool) : Bool :=
  (70 ≤ ageAtDeath || 10 ≤ careerYears) && noDebt && claimantIsSpouseOrChild

/-! ## Art. 62 — value of the survivor subsidy -/

/-- Source: DL 119/2015 [anexo] art. 62 n.º 1 a) (vigor 1900-01-01). Spouse percentage of the pension, by annual
IRS income measured in RMMG: ≤28 → 60 %, ≤42 → 50 %, ≤56 → 40 %, ≤70 → 30 %, ≤84 → 20 %, above → 10 %. -/
def spouseRate (income rmmg : Int) : Int :=
  if income ≤ 28 * rmmg then 60000
  else if income ≤ 42 * rmmg then 50000
  else if income ≤ 56 * rmmg then 40000
  else if income ≤ 70 * rmmg then 30000
  else if income ≤ 84 * rmmg then 20000
  else 10000

/-- Source: DL 119/2015 [anexo] art. 62 n.º 1 b)-c) (vigor 1900-01-01). Children's total percentage: 20 % for one,
30 % for two or more; double when there is no surviving spouse (literal reading of c)). -/
def childrenRate (spouseSurvives : Bool) (entitledChildren : Nat) : Int :=
  if entitledChildren = 0 then 0 else
  let base : Int := if entitledChildren = 1 then 20000 else 30000
  if spouseSurvives then base else 2 * base

/-- Source: DL 119/2015 [anexo] art. 62 n.os 1-2 (vigor 1900-01-01). Amounts (units of 10⁻⁵ cent) from the pension
the beneficiary received, or would have received at death: spouse amount and children's total, split equally. -/
structure SurvivorAmounts where
  spouse : Int
  childrenTotal : Int
  deriving Repr

/-- Source: DL 119/2015 [anexo] art. 62 n.os 1-2 (vigor 1900-01-01). Computes the amounts. -/
def survivorAmounts (pension : Cents) (spouseSurvives spouseEntitled : Bool) (spouseIncome rmmg : Int)
    (entitledChildren : Nat) : SurvivorAmounts :=
  { spouse := if spouseSurvives && spouseEntitled then scaled pension (spouseRate spouseIncome rmmg) else 0
    childrenTotal := scaled pension (childrenRate spouseSurvives entitledChildren) }

/-- Source: DL 119/2015 [anexo] art. 62 n.os 2-3 (vigor 1900-01-01). Each child's equal share of the children's
amount (floor division in 10⁻⁵ cent; the text has no rounding rule). Recomputed whenever a holder's right ends or a
new holder appears (n.º 3): call again with the new `entitledChildren`. -/
def childShare (a : SurvivorAmounts) (entitledChildren : Nat) : Int := a.childrenTotal / entitledChildren

/-- The spouse brackets are a non-increasing step function of income (no gap, no overlap). -/
theorem spouseRate_antitone (i j rmmg : Int) (h : i ≤ j) :
    spouseRate j rmmg ≤ spouseRate i rmmg := by
  unfold spouseRate
  repeat' split
  all_goals omega

theorem spouseRate_bounds (i rmmg : Int) : 10000 ≤ spouseRate i rmmg ∧ spouseRate i rmmg ≤ 60000 := by
  unfold spouseRate
  repeat' split
  all_goals omega

/-- Cliff: one cent above 28 RMMG costs the spouse 10 % of the pension. -/
theorem spouseRate_cliff (rmmg : Int) (hr : 0 < rmmg) :
    spouseRate (28 * rmmg) rmmg - spouseRate (28 * rmmg + 1) rmmg = 10000 := by
  unfold spouseRate
  repeat' split
  all_goals omega

/-- Total percentage paid never exceeds 90 % of the pension (spouse 60 % + children 30 %); without a surviving
spouse the children get at most 60 %. -/
theorem total_rate_le_90 (survives entitled : Bool) (inc rmmg : Int) (n : Nat) :
    (if survives && entitled then spouseRate inc rmmg else 0) + childrenRate survives n ≤ 90000 := by
  have h1 := spouseRate_bounds inc rmmg
  have h2 : childrenRate survives n ≤ (if survives then 30000 else 60000) := by
    unfold childrenRate
    cases survives <;> simp only [Bool.false_eq_true, if_true, if_false] <;> (repeat' split) <;> omega
  cases survives <;> cases entitled <;> simp only [Bool.false_eq_true, if_true, if_false, Bool.and_true,
    Bool.and_false] at h2 ⊢ <;> omega

/-- Literal reading of c) (surviving spouse) vs "no entitled spouse": with a surviving but non-entitled spouse and
one child, the child gets 20 % under the literal reading and 40 % under the other. -/
theorem art62_readings_differ :
    childrenRate true 1 = 20000 ∧ childrenRate false 1 = 40000 := by decide

/-! ## Art. 63 — entitlement -/

/-- Source: DL 119/2015 [anexo] art. 63 n.os 1-2 (vigor 1900-01-01). The spouse is entitled at date `t` if married
at least one year at death; a spouse under 35 at death is entitled only for five years from death unless totally
and permanently incapacitated (junta médica, art. 50). -/
def spouseEntitledAt (marriage death t : Date) (ageAtDeath : Nat) (totalIncapacity : Bool) : Bool :=
  decide (addYears marriage 1 ≤ death) &&
    (35 ≤ ageAtDeath || totalIncapacity || decide (t < addYears death 5))

/-- Source: DL 119/2015 [anexo] art. 63 n.os 3-4 (vigor 1900-01-01). A child is entitled: under 18; from 18 to 25 if
enrolled and attending with success a secondary or higher course, and either not in an activity with mandatory
social protection or with income below 12 RMMG; without age limit if permanently and totally incapacitated. -/
def childEntitled (age : Nat) (enrolledWithSuccess worksMandatory permanentIncapacity : Bool)
    (income rmmg : Int) : Bool :=
  age < 18 ||
  (18 ≤ age && age ≤ 25 && enrolledWithSuccess && (!worksMandatory || decide (income < 12 * rmmg))) ||
  permanentIncapacity

/-- A child student working with mandatory social protection keeps the subsidy if income is below 12 RMMG. -/
theorem student_worker_low_income (age : Nat) (h1 : 18 ≤ age) (h2 : age ≤ 25) (inc rmmg : Int)
    (h : inc < 12 * rmmg) : childEntitled age true true false inc rmmg = true := by
  simp [childEntitled]; omega

/-! ## Art. 67, 68 — deadlines -/

/-- Source: DL 119/2015 [anexo] art. 67 (vigor 1900-01-01). The subsidy must be requested within five years of the
beneficiary's death, otherwise the right lapses; the end passes from a Sunday or holiday. -/
def requestTimely (death request : Date) : Bool := decide (request ≤ passaFim (addYears death 5))

/-- The five years from 8 March 2021 end on a Sunday: Monday, 9 March 2026, is still in time. -/
example : [9, 10].map (fun d => requestTimely ⟨2021, 3, 8⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 119/2015 [anexo] art. 68 (vigor 1900-01-01). Each instalment prescribes in favour of
the assistance fund one year after it falls due, the end passed from a Sunday or holiday. -/
def instalmentPrescribed (due t : Date) : Bool := decide (passaFim (addYears due 1) < t)

/-- Due on 8 March 2025: 8 March 2026 is a Sunday, and Monday the 9th is still in time. -/
example : [9, 10].map (fun d => instalmentPrescribed ⟨2025, 3, 8⟩ ⟨2026, 3, d⟩) =
    [false, true] := by
  decide +kernel

/-! ## Art. 71 — assistance -/

/-- Source: DL 119/2015 [anexo] art. 71 n.º 1 (vigor 2021-01-01). Ordinary assistance categories: holders of a
retirement pension or invalidity subsidy, or of a survivor subsidy; subject to the fund's annual availability. -/
def assistanceCategory (pensionOrInvalidity survivorSubsidy : Bool) : Bool := pensionOrInvalidity || survivorSubsidy

/-- Source: DL 119/2015 [anexo] art. 72 n.º 1 (vigor 1900-01-01). Assistance only for beneficiaries of art. 71 in
economic need and after exhausting recourse to the persons of art. 2009 n.º 1 of the Código Civil. -/
def art72Conditions (economicNeed relativesExhausted : Bool) : Bool := economicNeed && relativesExhausted

/-- Source: DL 119/2015 [anexo] art. 71 n.os 1-2 (vigor 2021-01-01). Ordinary assistance (n.º 1) or its extension to
(former) ordinary beneficiaries in proven social emergency by direção measures after favourable council opinion
(n.º 2); both subject to art. 72 n.º 1 and the fund's availability. -/
def ordinaryAssistanceAdmissible (category : Bool) (formerOrOrdinary emergency measure councilFavourable : Bool)
    (economicNeed relativesExhausted fundsAvailable : Bool) : Bool :=
  (category || (formerOrOrdinary && emergency && measure && councilFavourable)) &&
    art72Conditions economicNeed relativesExhausted && fundsAvailable

/-- Source: DL 119/2015 [anexo] art. 71 n.os 3-5 (vigor 2021-01-01). Extraordinary subsidy: abrupt drop of activity
not imputable to the beneficiary, in a situation (emergency, calamity, contingency, alert or other) so considered in
law; the first part of art. 72 n.º 1 (economic need) still applies, the second (relatives) does not. -/
def extraordinarySubsidyEligible (abruptDrop notImputable legalSituation economicNeed : Bool) : Bool :=
  abruptDrop && notImputable && legalSituation && economicNeed

/-- Source: DL 119/2015 [anexo] art. 71 n.º 3 (vigor 2021-01-01). Value one IAS, for at most 180 days. -/
def extraordinarySubsidy (ias : Cents) (days : Nat) : Option Cents :=
  if days ≤ 180 then some ias else none

/-- n.º 5 matters: an applicant who has not exhausted recourse to relatives gets the extraordinary subsidy but not
ordinary assistance. -/
theorem art71_n5_effect :
    extraordinarySubsidyEligible true true true true = true ∧
    ordinaryAssistanceAdmissible true false false false false true false true = false := by decide

/-! ## Art. 75 — application -/

/-- Source: DL 119/2015 [anexo] art. 75 n.os 1-4 (vigor 1900-01-01). The file is distributed to a vogal once the
applicant justified the quality, described the need, joined the proofs of need and income, and filled the inquiry. -/
def fileComplete (qualityJustified needDescribed documentsJoined inquiryFilled : Bool) : Bool :=
  qualityJustified && needDescribed && documentsJoined && inquiryFilled

/-- Source: DL 119/2015 [anexo] art. 75 n.º 5 (vigor 1900-01-01). The rapporteur carries out the requested or
necessary evidence within five days (calendar days counted from distribution, the end passed from a
Sunday or holiday). -/
def rapporteurDeadline (distributed : Date) : Date := fimDoPrazo distributed 5

/-- Distributed on 3 March 2026, the five days end on Sunday the 8th and pass to the 9th. -/
example : rapporteurDeadline ⟨2026, 3, 3⟩ = ⟨2026, 3, 9⟩ := by decide +kernel

/-! ## Art. 79 — contributions -/

/-- Source: DL 119/2015 [anexo] art. 79 n.º 1 (vigor 2019-01-01). Monthly contributions are paid by the last day of
each month, the end passed from a Sunday or holiday. -/
def contributionDue (y m : Nat) : Date := passaFim (endOfMonth y m)

/-- 31 May 2026 is a Sunday. -/
example : contributionDue 2026 5 = ⟨2026, 6, 1⟩ := by decide +kernel

/-- Source: DL 119/2015 [anexo] art. 79 n.º 2 (vigor 2019-01-01). Contribution rate by year: 2017 19 %, 2018 21 %,
2019 23 %, 2020 and later 24 % (earlier years: not set by this article). -/
def contributionRate (year : Nat) : Option Rate :=
  if year < 2017 then none
  else if year = 2017 then some 19000
  else if year = 2018 then some 21000
  else if year = 2019 then some 23000
  else some 24000

/-- Source: DL 119/2015 [anexo] art. 79 n.º 1 (vigor 2019-01-01). Contribution = rate × conventional remuneration of
the chosen escalão (art. 80), in 10⁻⁵ cent. -/
def monthlyContribution (year : Nat) (conventionalRemuneration : Cents) : Option Int :=
  (contributionRate year).map (scaled conventionalRemuneration)

/-- Source: DL 119/2015 [anexo] art. 79 n.os 3-5 (vigor 2019-01-01). Obliged to contribute unless: trainee (n.º 3,
may opt in), pensioner no longer registered in the professional body (n.º 4 a)), pensioner aged 70 or more
(n.º 4 b), may pay voluntarily, n.º 5), or invalidity-subsidy beneficiary (n.º 4 c)). -/
def obligedToContribute (trainee pensioner registered : Bool) (age : Nat) (invalidity : Bool) : Bool :=
  !trainee && !(pensioner && !registered) && !(pensioner && 70 ≤ age) && !invalidity

theorem contributionRate_mono (a b : Nat) (h : a ≤ b) (ra rb : Rate)
    (ha : contributionRate a = some ra) (hb : contributionRate b = some rb) : ra ≤ rb := by
  unfold contributionRate at ha hb
  repeat' split at ha
  all_goals (repeat' split at hb)
  all_goals (try cases ha)
  all_goals (try cases hb)
  all_goals (simp only [Rate] at *; omega)

/-! ## Art. 79-A — Indexante Contributivo -/

/-- Source: DL 119/2015 [anexo] art. 79-A n.º 3 (vigor 2019-01-01). The IPC update is limited to [0, 5 p.p.]. -/
def icUpdateRate (ipc : Rate) : Rate := max 0 (min ipc 5000)

/-- Source: DL 119/2015 [anexo] art. 79-A n.º 2 (vigor 2019-01-01). IC updated on 1 January by the IPC without
housing (in 10⁻⁵ cent). -/
def updatedIC (ic : Cents) (ipc : Rate) : Int := ic * (100000 + icUpdateRate ipc)

/-- Source: DL 119/2015 [anexo] art. 79-A n.os 2, 4 (vigor 2019-01-01). For year `y`: IPC published by INE until
1 October of `y-1`, IC disclosed by the Caixa until 15 October of `y-1`, effective 1 January of `y`. -/
def icCalendar (y : Nat) : Date × Date × Date := (⟨y - 1, 10, 1⟩, ⟨y - 1, 10, 15⟩, ⟨y, 1, 1⟩)

theorem updatedIC_bounds (ic : Int) (ipc : Int) (h : 0 ≤ ic) :
    ic * 100000 ≤ updatedIC ic ipc ∧ updatedIC ic ipc ≤ ic * 105000 := by
  unfold updatedIC icUpdateRate
  have h1 : 0 ≤ max 0 (min ipc 5000) := by omega
  have h2 : max 0 (min ipc 5000) ≤ 5000 := by omega
  constructor
  · have := Int.mul_le_mul_of_nonneg_left (show (100000:Int) ≤ 100000 + max 0 (min ipc 5000) by omega) h
    exact this
  · have := Int.mul_le_mul_of_nonneg_left (show 100000 + max 0 (min ipc 5000) ≤ (105000:Int) by omega) h
    exact this

/-! ## Art. 80 — escalões -/

/-- Status relevant to the minimum escalão. -/
inductive Status where
  | trainee
  /-- registered advogado/solicitador; `firstYear` = civil year of first inscription (n.º 3) -/
  | member (firstYear : Nat)
  /-- extraordinary beneficiary, or pensioner where d) applies -/
  | extraordinaryOrPensioner
  deriving DecidableEq, Repr

/-- Source: DL 119/2015 [anexo] art. 80 n.os 2-3 (vigor 2019-01-01). Minimum escalão in civil year `year`:
trainees 1st; members 2nd up to the end of the first civil year after inscription, 3rd up to the second, 4th up to
the third; extraordinary beneficiaries and (where applicable) pensioners 4th; otherwise 5th, or the previous year's
escalão if higher. -/
def minEscalao (s : Status) (year prevEscalao : Nat) : Nat :=
  match s with
  | .trainee => 1
  | .extraordinaryOrPensioner => 4
  | .member fy =>
    if year ≤ fy + 1 then 2
    else if year = fy + 2 then 3
    else if year = fy + 3 then 4
    else max 5 prevEscalao

/-- Source: DL 119/2015 [anexo] art. 80 n.os 6, 7, 9 (vigor 2019-01-01). Escalão applied: the declared one if any
(otherwise kept, n.º 7, or the minimum, n.º 6), raised officially to the minimum when below it. -/
def appliedEscalao (declared : Option Nat) (kept : Option Nat) (minimum : Nat) : Nat :=
  match declared, kept with
  | some e, _ => max e minimum
  | none, some k => max k minimum
  | none, none => minimum

/-- Source: DL 119/2015 [anexo] art. 80 n.os 4-5 (vigor 2019-01-01). Initial declaration within 30 days of the
Caixa's notification after inscription (or of the new situation for extraordinary beneficiaries/pensioners). -/
def initialDeclarationTimely (trigger declared : Date) : Bool :=
  decide (declared ≤ fimDoPrazo trigger 30)

/-- The 30 days end on Sunday, 8 March 2026: Monday the 9th is in time. -/
example : [9, 10].map (fun d => initialDeclarationTimely ⟨2026, 2, 6⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 119/2015 [anexo] art. 80 n.º 8 (vigor 2019-01-01). A change declared by 30 November takes effect on
1 January of the next year; a change after a lifted suspension, reinscription or other change of situation must be
declared within 30 days of it. Other late declarations are outside the text (`none`). -/
def changeEffective (declared : Date) (situationChange : Option Date) : Option Date :=
  if declared ≤ passaFim ⟨declared.y, 11, 30⟩ then some ⟨declared.y + 1, 1, 1⟩
  else match situationChange with
    | some c => if declared ≤ fimDoPrazo c 30 then some declared else none
    | none => none

/-- 30 November 2025 is a Sunday and 1 December a holiday: a change declared on 2 December is still
in time for 1 January. The 30 days from 13 November 2026 end on Sunday, 13 December. -/
example : changeEffective ⟨2025, 12, 2⟩ none = some ⟨2026, 1, 1⟩ ∧
    changeEffective ⟨2026, 12, 14⟩ (some ⟨2026, 11, 13⟩) = some ⟨2026, 12, 14⟩ := by
  decide +kernel

/-- Ratchet (note): from the fourth civil year after inscription, whatever is declared, the applied escalão is never
below the previous year's. -/
theorem art80_ratchet (fy year prev : Nat) (declared : Option Nat) (kept : Option Nat)
    (h : fy + 3 < year) : prev ≤ appliedEscalao declared kept (minEscalao (.member fy) year prev) := by
  simp only [minEscalao]
  have h1 : ¬ year ≤ fy + 1 := by omega
  have h2 : ¬ year = fy + 2 := by omega
  have h3 : ¬ year = fy + 3 := by omega
  simp only [h1, h2, h3, if_false]
  unfold appliedEscalao
  split <;> omega

/-! ## Art. 81-A, 81-B — suspension and reduction -/

/-- Source: DL 119/2015 [anexo] art. 81-A n.º 7 (vigor 2019-01-01). Presumed economic need: household IRS income
below 12 RMMG, plus 50 % with spouse/partner and 25 % per dependent. -/
def carenciaPresumed (income rmmg : Int) (spouse : Bool) (dependents : Nat) : Bool :=
  decide (4 * income < 12 * rmmg * (4 + (if spouse then 2 else 0) + dependents))

/-- Source: DL 119/2015 [anexo] art. 81-A n.º 4 (vigor 2019-01-01). Parenthood windows: mother from start of
gestation to six months after birth; father six months after birth; adopters six months after adoption. -/
inductive Parent where
  | mother (gestationStart birth : Date)
  | father (birth : Date)
  | adopter (adoption : Date)

/-- Source: DL 119/2015 [anexo] art. 81-A n.º 4 (vigor 2019-01-01). Is `t` in the parenthood window? -/
def inParenthoodWindow (p : Parent) (t : Date) : Bool :=
  match p with
  | .mother g b => decide (g ≤ t) && decide (t ≤ addMonths b 6)
  | .father b => decide (b ≤ t) && decide (t ≤ addMonths b 6)
  | .adopter a => decide (a ≤ t) && decide (t ≤ addMonths a 6)

/-- Source: DL 119/2015 [anexo] art. 81-A n.os 1-3, 7 (vigor 2019-01-01). May request the suspension: serious illness
(as framed by the direção) or parenthood, plus, cumulatively, certified temporary incapacity, economic need (presumed
under n.º 7 or otherwise proven) and no contribution debt. -/
def maySuspend (seriousIllness parenthood incapacityCertified needPresumed needProven noDebt : Bool) : Bool :=
  (seriousIllness || parenthood) && incapacityCertified && (needPresumed || needProven) && noDebt

/-- Source: DL 119/2015 [anexo] art. 81-A n.os 10-11 (vigor 2019-01-01). Months of suspension (from the month after
the request): the certified incapacity, at most 3, extended once by up to 3 more on deliberation of the direção. -/
def suspensionMonths (incapacityMonths : Nat) (prorogued : Bool) : Nat :=
  min incapacityMonths (if prorogued then 6 else 3)

/-- Source: DL 119/2015 [anexo] art. 81-A n.os 5-6 (vigor 2019-01-01). Alternating suspension between two parent
beneficiaries: each period at least one calendar month, total within the maximum. -/
def alternationValid (periods : List Nat) (prorogued : Bool) : Bool :=
  periods.all (1 ≤ ·) && decide (periods.foldl (· + ·) 0 ≤ (if prorogued then 6 else 3))

/-- Source: DL 119/2015 [anexo] art. 81-B n.os 1-3 (vigor 2019-01-01). Alternative: contributions on the 4th escalão
for at most 6 months, from the first day of the month after the request, under the art. 81-A n.º 1 conditions and
an annual direção deliberation. -/
def mayReduce (conditions81A annualDeliberation : Bool) (months : Nat) : Bool :=
  conditions81A && annualDeliberation && decide (months ≤ 6)

/-- Source: DL 119/2015 [anexo] art. 81-B n.º 1 (vigor 2019-01-01). Escalão during the reduction. -/
def reducedEscalao : Nat := 4

theorem suspension_le_six (m : Nat) (p : Bool) : suspensionMonths m p ≤ 6 := by
  unfold suspensionMonths; cases p <;> simp <;> omega

theorem carencia_mono_dependents (inc rmmg : Int) (s : Bool) (d : Nat) (hr : 0 ≤ rmmg)
    (h : carenciaPresumed inc rmmg s d = true) : carenciaPresumed inc rmmg s (d + 1) = true := by
  unfold carenciaPresumed at *
  simp only [decide_eq_true_eq] at *
  have : 12 * rmmg * (4 + (if s then 2 else 0) + ↑d) ≤ 12 * rmmg * (4 + (if s then 2 else 0) + ↑(d + 1)) := by
    apply Int.mul_le_mul_of_nonneg_left <;> omega
  omega

/-! ## Art. 82 — suspension of benefits -/

/-- Source: DL 119/2015 [anexo] art. 82 n.º 1 (vigor 1900-01-01). Frames in months: a) attempt to deceive the Caixa
1-6 months; b) fraudulent obtaining of undue benefits 2-12 months. -/
def benefitSuspensionFrame (fraudObtained : Bool) : Nat × Nat := if fraudObtained then (2, 12) else (1, 6)

/-- Source: DL 119/2015 [anexo] art. 82 n.os 2-3 (vigor 1900-01-01). Effects: loss of pending cash benefits,
contributions still due; restitution (possibly by set-off) only in case b). -/
structure SuspensionEffects where
  losesPendingBenefits : Bool
  contributionsStillDue : Bool
  restitution : Bool
  deriving DecidableEq, Repr

/-- Source: DL 119/2015 [anexo] art. 82 n.os 2-3 (vigor 1900-01-01). -/
def suspensionEffects (fraudObtained : Bool) : SuspensionEffects := ⟨true, true, fraudObtained⟩

/-- The two frames overlap on 2-6 months. -/
theorem art82_frames_overlap (m : Nat) :
    (1 ≤ m ∧ m ≤ 6 ∧ 2 ≤ m ∧ m ≤ 12) ↔ (2 ≤ m ∧ m ≤ 6) := by omega

/-! ## Art. 85, 87 — allocation -/

/-- Source: DL 119/2015 [anexo] art. 85 (vigor 1900-01-01). Allocation of monthly contributions: at least 80 % to
pensions, at most 15 % to assistance, at most 5 % to administration. -/
def validAllocation (pensions assistance admin : Rate) : Prop :=
  80000 ≤ pensions ∧ 0 ≤ assistance ∧ assistance ≤ 15000 ∧ 0 ≤ admin ∧ admin ≤ 5000 ∧
    pensions + assistance + admin = 100000

/-- Source: DL 119/2015 [anexo] art. 87 (vigor 1900-01-01). Administration budget at most 5 % of total revenue. -/
def adminBudgetOk (budget totalRevenue : Cents) : Prop := 100 * budget ≤ 5 * totalRevenue

/-- Art. 85 c) never permits more than art. 87 when contributions are part of total revenue. -/
theorem art85_admin_within_art87 (contrib total admin : Int) (h0 : 0 ≤ contrib) (h : contrib ≤ total)
    (ha5 : admin ≤ 5000) : admin * contrib ≤ 5000 * total := by
  have h1 : admin * contrib ≤ 5000 * contrib := Int.mul_le_mul_of_nonneg_right ha5 h0
  have h2 : 5000 * contrib ≤ 5000 * total := Int.mul_le_mul_of_nonneg_left h (by omega)
  omega

theorem art85_feasible : validAllocation 80000 15000 5000 := by unfold validAllocation; decide

/-! ## Art. 95, 96 — accounts calendar -/

/-- Source: DL 119/2015 [anexo] art. 95 n.os 1, 4, 5 (vigor 1900-01-01). For report year `y`: accounts drawn up by
31 March; available (and copies sent to the professional bodies' councils) from 10 to 20 April; kept online at least
three years after approval. -/
def accountsDeadline (y : Nat) : Date := ⟨y, 3, 31⟩
/-- Source: DL 119/2015 [anexo] art. 95 n.º 4 (vigor 1900-01-01). Availability window. -/
def availabilityWindow (y : Nat) : Date × Date := (⟨y, 4, 10⟩, ⟨y, 4, 20⟩)
/-- Source: DL 119/2015 [anexo] art. 95 n.º 5 (vigor 1900-01-01). Minimum online period, years after approval. -/
def onlineYears : Nat := 3

/-- Source: DL 119/2015 [anexo] art. 96 n.os 1-2 (vigor 1900-01-01). Conselho de fiscalização opinion by 8 April;
conselho geral opinion by 30 April; then ministerial approval. -/
def fiscalOpinionDeadline (y : Nat) : Date := ⟨y, 4, 8⟩
/-- Source: DL 119/2015 [anexo] art. 96 n.º 2 (vigor 1900-01-01). -/
def generalCouncilDeadline (y : Nat) : Date := ⟨y, 4, 30⟩

/-- The calendar is consistent: accounts < fiscal opinion < availability window < general council opinion. -/
theorem accounts_calendar_ordered (y : Nat) :
    accountsDeadline y < fiscalOpinionDeadline y ∧ fiscalOpinionDeadline y < (availabilityWindow y).1 ∧
    (availabilityWindow y).2 < generalCouncilDeadline y := by
  refine ⟨?_, ?_, ?_⟩ <;>
  (show Date.key _ < Date.key _
   simp only [Date.key, accountsDeadline, fiscalOpinionDeadline, availabilityWindow, generalCouncilDeadline]
   omega)

/-! ## Art. 102-106 — transitional regime -/

/-- Source: DL 119/2015 [anexo] art. 102 n.º 1 (vigor 1900-01-01). Beneficiaries meeting at entry into force one
requirement of art. 13 n.º 1 b) of the 1983 Regulamento acquire the right at 60 years of age and 36 years of
contributions cumulatively (pension computed under art. 101). -/
def rightInFormationAcquired (metOldRequirement : Bool) (age contributionYears : Nat) : Bool :=
  metOldRequirement && 60 ≤ age && 36 ≤ contributionYears

/-- Source: DL 119/2015 [anexo] art. 102 n.º 2 (vigor 1900-01-01). Others who, within six years after entry into
force, reach 60 with at least 36 years of career and no debt, and request it within that period. -/
def transitionalRight (metOldRequirement : Bool) (conditionsMet request : Date) (noDebt : Bool) : Bool :=
  !metOldRequirement && noDebt && decide (conditionsMet ≤ addYears entryIntoForce 6) &&
    decide (request ≤ addYears entryIntoForce 6)

theorem art102_n2_window_closed : addYears entryIntoForce 6 = ⟨2021, 7, 1⟩ ∧
    addYears entryIntoForce 6 < snapshot := by decide

/-- Source: DL 119/2015 [anexo] art. 103 n.os 1-2 (vigor 1900-01-01). Combined pension applies to beneficiaries not
under art. 101 or art. 102 n.º 1 with at least 15 full years (12 months each) of contributions. -/
def combinedPensionApplies (under101 under102n1 : Bool) (contributionMonths : Nat) : Bool :=
  !under101 && !under102n1 && 15 ≤ contributionMonths / 12

/-- Source: DL 119/2015 [anexo] art. 103 n.º 5 (vigor 1900-01-01). Year of the sustainability factor: the year of
the start of the pension (or of convolação), or for a beneficiary over 65 the year in which 65 was completed. -/
def factorYear (startYear birthYear ageAtStart : Nat) : Nat :=
  if 65 < ageAtStart then birthYear + 65 else startYear

/-- Source: DL 119/2015 [anexo] art. 103 n.os 1, 3, 4 (vigor 1900-01-01). Monthly pension: the formula value (missing
in the DB text, a parameter) floored at the art. 41/42 pension, then multiplied by the sustainability factor `fs`
(milli-percent of 100 %, i.e. 100000 = 1). Units: 10⁻⁵ cent. -/
def combinedPension (formula art41Pension : Cents) (fs : Rate) : Int :=
  scaled (max formula art41Pension) fs

/-- Reading (A) of the floor, which already carries the factor: when the floor binds and the factor
is below 1, the final pension is below the floor guaranteed by n.º 3 (compared in the same units).
Under reading (B) the floor is taken before the factor and there is no such gap. -/
theorem art103_floor_defeated_by_factor (formula floor : Int) (fs : Int) (hb : formula ≤ floor)
    (hpos : 0 < floor) (hfs : fs < 100000) :
    combinedPension formula floor fs < floor * 100000 := by
  unfold combinedPension scaled
  have : max formula floor = floor := by omega
  rw [this]
  exact Int.mul_lt_mul_of_pos_left hfs hpos

/-- Source: DL 119/2015 [anexo] art. 104 (vigor 1900-01-01). Invalidity subsidy for beneficiaries with at least 10
full years of contributions at entry into force: computed as in art. 103, floored at the art. 41/51 value. -/
def combinedInvalidityApplies (contributionMonthsAtEntry : Nat) : Bool := 10 ≤ contributionMonthsAtEntry / 12

/-- Source: DL 119/2015 [anexo] art. 104 n.º 2 (vigor 1900-01-01). Floor at the art. 41 (via art. 51) value. -/
def combinedInvalidity (art103Value art41Value : Int) : Int := max art103Value art41Value

/-- Source: DL 119/2015 [anexo] art. 105 n.º 1 (vigor 1900-01-01). Paying contributions for pension improvement
(old Regulamento art. 14 n.º 3) ceases once 12 months have elapsed since the last improvement. -/
def improvementPaymentOpen (lastImprovement t : Date) : Bool := decide (t < addMonths lastImprovement 12)

/-- Source: DL 119/2015 [anexo] art. 105 n.º 2 (vigor 1900-01-01). The improvement is lost unless contributions are
paid by the last day of the month in which the new improvement would vest, passed from a Sunday or
holiday. -/
def improvementKept (vestYear vestMonth : Nat) (paid : Date) : Bool :=
  decide (paid ≤ passaFim (endOfMonth vestYear vestMonth))

/-- 31 May 2026 is a Sunday: a payment of 1 June keeps the improvement. -/
example : improvementKept 2026 5 ⟨2026, 6, 1⟩ = true := by decide +kernel

/-- Source: DL 119/2015 [anexo] art. 106 n.º 1 (vigor 1900-01-01). Rights of art. 5-A n.º 1 of the
old Regulamento (contributions for traineeship / provisional suspension) exercisable within 60 days
of entry into force, the end passed from a Sunday or holiday. -/
def traineeshipRightTimely (exercised : Date) : Bool :=
  decide (exercised ≤ fimDoPrazo entryIntoForce 60)

/-- The 60 days end on Sunday, 30 August 2015. -/
example : traineeshipRightTimely ⟨2015, 8, 31⟩ = true := by decide +kernel

/-- Source: DL 119/2015 [anexo] art. 106 n.º 2 (vigor 1900-01-01). Contributions must be paid by the
last day of the month after the Caixa's notification, the end passed from a Sunday or holiday;
otherwise the right is lost. -/
def traineeshipPaymentTimely (notified paid : Date) : Bool :=
  let (y, m) := if notified.m = 12 then (notified.y + 1, 1) else (notified.y, notified.m + 1)
  decide (paid ≤ passaFim (endOfMonth y m))

/-- Notified in April 2026: 31 May is a Sunday, so 1 June is still in time. -/
example : traineeshipPaymentTimely ⟨2026, 4, 10⟩ ⟨2026, 6, 1⟩ = true := by decide +kernel

theorem art106_window_closed : fimDoPrazo entryIntoForce 60 = ⟨2015, 8, 31⟩ ∧
    fimDoPrazo entryIntoForce 60 < snapshot := by decide +kernel

end Law.Acts.DL_119_2015.P014
