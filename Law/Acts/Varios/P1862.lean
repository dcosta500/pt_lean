import Law.Common

/-!
# Varios batch 1862: DL 86-A/2016 (training in the public administration), DL 84/2017 (VAT restitution),
# DL 43/2019 (ICNF organic law), DL 41/2022 (teacher mobility for illness), DL 41/2023 (AIMA),
# DL 51/2024 (teaching in deficit areas)

## Articles formalized
* DL 86-A/2016 arts. 10 (n.º 2 duration bands), 12 (n.º 6 first-quarter communication of the diagnosis; n.º 4
  hearing of the workers' commission; n.º 5 "tendencialmente" as a soft target), 16 (100-hour credit and its
  extension; refusal rules of n.os 1, 6, 7, 8; the bar of n.º 10), 30 (identification of workers below level 5).
* DL 84/2017 arts. 3 (per-invoice thresholds), 4 (restitution rate), 5 (request window, 4-year archive, correction),
  6 (90-day decision after eligibility confirmation, confirming entity per beneficiary, suspension, 90-day offset).
* DL 43/2019 arts. 6 (composition 1 + 1 + 6, five regional vogais + fire vogal; €100 000 spending limit of
  n.º 7 aa)), 15-A (caps of 18 núcleo heads and 37 experts; 90/85 % pay and 30/25 % representation; TRU levels;
  3-year commission; one-third cap on hires without public employment link).
* DL 41/2022 arts. 7 (capacity ≤ 10 % of the teaching staff), 10 (one school year, renewable for two more).
* DL 41/2023 [anexo] arts. 8 (80/70/65 % pay; representation only for 1st and 2nd grade; recruitment condition of
  coordinators), 9 (commission up to three years, extendable for urgent convenience).
* DL 51/2024 arts. 4 (6-hour and 10-hour extraordinary service; n.º 5 cumulative requirements; n.º 7 conversion of
  two hours), 4-A (accumulation up to 6 hours; requirements; hours over 35 paid as extraordinary), 6 (€750 monthly
  supplement; conditions; start month; continuation to the end of the school year), 7 (escalão by service time).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Base pay of the reference posts (vogal of the board,
  group C manager pay) is a parameter.
* DL 84/2017 art. 5 n.º 1 «a partir do segundo mês seguinte à emissão»: from the first day of the second calendar
  month after the month of issue (issued in January → from 1 March); «até ao termo do prazo de um ano»: until the
  same calendar day one year later (29 February clamped to 28).
* DL 84/2017 art. 3 b) ii): the €10 000 «valor global durante o exercício» is an input (the yearly total of the
  subalínea ii) acquisitions); invoice values are net of VAT.
* DL 84/2017 art. 4: c) (added later) covers the art. 2 n.º 1 e) cases, which b) «nos restantes casos» also covers
  read literally. The model applies c) as the special rule (`rate`), and `art4_literal_overlap_e` records that the
  literal b) would give 100 %. Not a finding: the specific rule prevails.
* DL 43/2019 art. 15-A n.º 11: «um terço dos chefes ..., dos peritos-coordenadores, dos peritos e dos
  peritos-juniores» read per category (`oneThirdPerCategory`) or on the aggregate (`oneThirdAggregate`); the two
  differ (`art15A_readings_differ`). Both kept.
* DL 51/2024 art. 4 n.º 3 «pode, ainda, distribuir ... até ao limite de 10 horas semanais»: read as a higher ceiling
  (10 h in total) or as an additional 10 h on top of the 6 h of n.º 2 (16 h); `art4_readings_differ`.
* DL 51/2024 art. 7 n.º 2: b) («pelo menos, dois anos») and c) («pelo menos, seis anos») overlap from six years; the
  higher escalão is taken. Service time is counted in completed months over the n.º 3 and n.º 5 periods.
* DL 51/2024 art. 6: the age-attainment month is an input; the supplement is due from the following month (n.º 3).
* Judgement facts (special relevance, prejudice to the service, imprescindível, urgent convenience, adequate
  competence) are `Bool` inputs.

## Findings
* DL 84/2017 art. 6 n.º 1 does not say who confirms the eligibility of the travel agencies
  (`art6_travel_agencies_no_confirmer`, `art6_beneficiary_without_confirmer`). Art. 2 n.º 1 e)
  (vigor 2025-01-01) gives the restitution to the entities with main code '82300' «e '79110 -
  Atividades das agências de viagem'», but the list of art. 6 n.º 1 (vigor 2022-12-22) was not
  updated: g) names Turismo de Portugal, I. P., only for «'82300 - Organização de feiras, congressos
  e outros eventos similares'». Their requests must still be analysed: art. 2 gives them the right,
  and by DL 398/1998 (LGT), annex, art. 56 n.º 1, «A administração tributária está obrigada a
  pronunciar-se sobre todos os assuntos da sua competência que lhe sejam apresentados […]».

## Notes (not findings)
* DL 84/2017 art. 3 b) ii) is a cliff: an IPSS whose yearly ii) acquisitions reach €10 000,01 loses the restitution
  on every ii) invoice, including those that qualified at €10 000 (`art3_cii_cliff`). A design choice of the text.
* DL 84/2017 art. 6 n.º 1 also lists no confirming entity for «entidades titulares de sapadores florestais» of
  art. 2 n.º 1 b) unless they are municipalities or fire associations; the model maps them to `none` too, but since
  those holders are often municipalities this is recorded as a note only.
* DL 86-A/2016 art. 16 n.º 8 (no more than two consecutive refusals) and n.º 10 (failure to report bars the
  authorisation in that year and the next): n.º 10 is taken as prevailing (`art16_bar_beats_two_refusals`).
* DL 43/2019 art. 15-A n.º 2 refers to the «parte final do n.º 1 do artigo 6.º», which indeed provides the fire vogal;
  the 5 regional + 1 fire vogais exhaust the six vogais (`art6_vogais_consistent`).
* DL 41/2023 [anexo] art. 9 n.º 2 sets no cap on the number of extensions.

## Left out
* DL 86-A/2016 art. 10 n.os 1, 3 (types and forms of training); art. 12 n.os 1, 2, 3 (basis,
  priorities and place of the training plan); art. 16 n.os 3, 4, 5 (who pays, effect on service,
  content of the request) and 9 (the report, only an input of n.º 10); art. 30 n.º 2 (task of INA).
* DL 84/2017 art. 5 n.os 2, 3 (monthly requests, list of supporting documents); art. 6 n.º 1 b)
  (who confirms for the security forces: `confirmer` has one category for all of art. 2 n.º 1 a)),
  n.º 2 (data shared with the ISS).
* DL 43/2019 art. 6 n.os 2, 3, 4, 5, 6, 7 a) to z), 8 (titles, pay by reference to another act,
  competences, meetings, delegation; 7 bb) to jj) are revoked); art. 15-A n.os 1, 2, 3, 5, 8, 12, 13
  (structure, equivalence of posts, subsidiary law), n.º 10 as to the prior employment link.
* DL 41/2022 art. 7 n.º 2 (competence).
* DL 41/2023 [anexo] art. 8 n.os 1, 3, 7 (statutes, competences, pay by equivalence without a
  figure); art. 9 n.os 1, 3 to 9 (appointment, tasks and allowances set by other acts).
* DL 51/2024 art. 4 n.os 1, 6, 8, 9 (reference to the Estatuto, conversion of non-teaching hours on
  request, platform, communication), 4 (revoked); art. 4-A n.os 4, 5, 6 (safeguard, platform);
  art. 7 n.os 1, 4 (who may be hired, in-service qualification).
* Triaged: DL 86-A/2016 art. 2, DL 41/2022 art. 12 (organisational); DL 43/2019 art. 16, DL 41/2023
  [decreto] art. 47 (spent); DL 41/2023 [anexo] art. 13 (reference only).
-/

namespace Law.Acts.Varios.P1862

open Law

/-! ## DL 86-A/2016 -/

inductive DurationBand | curta | media | longa
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2016 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Duration band of a training action by hours:
up to 30 short, over 30 up to 60 medium, over 60 long. -/
def durationBand (hours : Nat) : DurationBand :=
  if hours ≤ 30 then .curta else if hours ≤ 60 then .media else .longa

theorem durationBand_monotone_boundaries :
    durationBand 30 = .curta ∧ durationBand 31 = .media ∧ durationBand 60 = .media ∧ durationBand 61 = .longa := by
  decide

/-- Source: DL 86-A/2016 [corpo] art. 12 n.º 6 (vigor 1900-01-01). The training-needs diagnosis of year `y` is
communicated to the coordinating entity in the first quarter of that year (months 1-3), electronically on the INA
model; n.º 4: the plan is drawn up after hearing the workers' (or union) commission. -/
def diagnosisTimely (y : Nat) (sent : Date) (electronicInaModel : Bool) : Bool :=
  sent.y == y && 1 ≤ sent.m && sent.m ≤ 3 && electronicInaModel

/-- Source: DL 86-A/2016 [corpo] art. 12 n.º 4 (vigor 1900-01-01). The plan is lawfully drawn up only after hearing
the workers' commission or, failing it, the union commission/delegates; n.º 5: target of one action per worker every
three years (soft: "tendencialmente"). -/
def planProcedureOk (heardWorkersRep : Bool) : Bool := heardWorkersRep

/-- Source: DL 86-A/2016 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Soft target: the worker had at least one action in
the last three years. -/
def triennialTargetMet (actionsLastThreeYears : Nat) : Bool := actionsLastThreeYears ≥ 1

/-- Source: DL 86-A/2016 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Yearly credit for worker-initiated training:
100 hours, raised up to the course's workload when the head of service finds it of special relevance. -/
def selfTrainingCredit (specialRelevance : Bool) (courseHours : Nat) : Nat :=
  if specialRelevance then max 100 courseHours else 100

theorem credit_at_least_100 (s : Bool) (c : Nat) : 100 ≤ selfTrainingCredit s c := by
  unfold selfTrainingCredit; cases s <;> simp [Nat.le_max_left]

/-- A request for self-training. -/
structure SelfTrainingRequest where
  duringWorkingHours : Bool
  inTrainingPlan : Bool         -- worker contemplated in the plan / actions of the service (n.º 7)
  priorConsecutiveRefusals : Nat
  requestYear : Nat
  failedReportYear : Option Nat -- year of a self-training without the n.º 9 report/certificate

/-- Source: DL 86-A/2016 [corpo] art. 16 n.º 10 (vigor 1900-01-01). Failure to present the report bars authorisation
in the current year and the next. -/
def barredByNoReport (r : SelfTrainingRequest) : Bool :=
  match r.failedReportYear with
  | some y => r.requestYear == y || r.requestYear == y + 1
  | none => false

/-- Source: DL 86-A/2016 [corpo] art. 16 n.os 1, 6, 7, 8 (vigor 1900-01-01). A refusal is lawful only for training
during working hours (n.º 1), with reasons (n.º 6); for a worker outside the plan only on prejudice to the service
(n.º 7) and not more than twice in a row (n.º 8); the n.º 10 bar always allows refusal. -/
def refusalLawful (r : SelfTrainingRequest) (reasoned prejudiceToService : Bool) : Bool :=
  barredByNoReport r ||
  (r.duringWorkingHours && reasoned &&
    (r.inTrainingPlan || (prejudiceToService && r.priorConsecutiveRefusals < 2)))

theorem art16_outside_hours_never_refused (r : SelfTrainingRequest) (a b : Bool)
    (h : r.duringWorkingHours = false) (hb : barredByNoReport r = false) : refusalLawful r a b = false := by
  simp [refusalLawful, h, hb]

theorem art16_third_refusal_unlawful (r : SelfTrainingRequest) (a b : Bool)
    (hp : r.inTrainingPlan = false) (h2 : r.priorConsecutiveRefusals = 2) (hb : barredByNoReport r = false) :
    refusalLawful r a b = false := by
  simp [refusalLawful, hp, h2, hb]

theorem art16_bar_beats_two_refusals :
    refusalLawful ⟨true, false, 2, 2025, some 2024⟩ false false = true := by decide

/-- Source: DL 86-A/2016 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Workers with qualifications below level 5 are to
be identified in the diagnosis. -/
def mustIdentifyForUpskilling (qualificationLevel : Nat) : Bool := qualificationLevel < 5

/-! ## DL 84/2017 -/

/-- Beneficiary/good categories of art. 2 n.º 1 (e split by CAE). -/
inductive VatCat
  | aDefence | bIcnf | bFireAssocOrMunicipality | bSapadores
  | cI | cII | cIII | dI | dII | e82300 | e79110
  deriving DecidableEq, Repr

/-- Source: DL 84/2017 [corpo] art. 2 n.º 1 e) (vigor 2025-01-01). The e) beneficiaries are the entities with main
CAE '82300' and those with main CAE '79110'. -/
def isAlineaE : VatCat → Bool
  | .e82300 | .e79110 => true
  | _ => false

/-- Source: DL 84/2017 [corpo] art. 3 (vigor 2022-12-22). Per-invoice eligibility (values net of VAT, cents):
a)/b) and c) i) ≥ €1 000; c) ii) ≥ €100 with the yearly ii) total ≤ €10 000; c) iii), d), e) no limit. -/
def invoiceEligible (c : VatCat) (invoiceNet yearlyCiiTotal : Cents) : Bool :=
  match c with
  | .aDefence | .bIcnf | .bFireAssocOrMunicipality | .bSapadores | .cI => invoiceNet ≥ 100000
  | .cII => invoiceNet ≥ 10000 && yearlyCiiTotal ≤ 1000000
  | .cIII | .dI | .dII | .e82300 | .e79110 => true

theorem art3_cii_cliff :
    invoiceEligible .cII 500000 1000000 = true ∧ invoiceEligible .cII 500000 1000001 = false := by decide

/-- Source: DL 84/2017 [corpo] art. 4 (vigor 2022-12-22). Restitution rate (milli-percent) applied to the base:
a) 50 % for art. 2 n.º 1 c); c) 50 % (of the non-deductible VAT) for e); b) 100 % otherwise. -/
def rate : VatCat → Rate
  | .cI | .cII | .cIII => 50000
  | .e82300 | .e79110 => 50000
  | _ => 100000

/-- Literal reading of art. 4 b) «nos restantes casos» ignoring c). -/
def rateLiteralB : VatCat → Rate
  | .cI | .cII | .cIII => 50000
  | _ => 100000

theorem art4_literal_overlap_e : rate .e82300 ≠ rateLiteralB .e82300 := by decide

/-- Source: DL 84/2017 [corpo] art. 4 (vigor 2022-12-22). Amount restituted (10⁻⁵ cent): for e) the base is the VAT
not deductible under art. 21 n.º 2 d) CIVA; otherwise the VAT borne. Zero if the invoice fails art. 3. -/
def restitution (c : VatCat) (vatBorne nonDeductibleVat invoiceNet yearlyCiiTotal : Cents) : Int :=
  if invoiceEligible c invoiceNet yearlyCiiTotal then
    scaled (if isAlineaE c then nonDeductibleVat else vatBorne) (rate c)
  else 0

/-- First day of the second month after the month of `t`. -/
def secondMonthAfter (t : Date) : Date :=
  if t.m ≤ 10 then ⟨t.y, t.m + 2, 1⟩ else ⟨t.y + 1, t.m + 2 - 12, 1⟩

/-- Same day one year later, 29 February clamped. -/
def plusOneYear (t : Date) : Date :=
  ⟨t.y + 1, t.m, min t.d (Date.daysInMonth (t.y + 1) t.m)⟩

/-- Source: DL 84/2017 [corpo] art. 5 n.os 1 e 5 (vigor 1900-01-01). A restitution request (or its correction) may be
filed from the second month after issue of the supporting documents up to one year from issue. -/
def requestInWindow (issue filed : Date) : Bool :=
  decide (secondMonthAfter issue ≤ filed) && decide (filed ≤ plusOneYear issue)

/-- Source: DL 84/2017 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Supporting documents are kept for four years. -/
def archiveYears : Nat := 4

theorem art5_window_nonempty (t : Date) (hm : 1 ≤ t.m ∧ t.m ≤ 12) :
    secondMonthAfter t < plusOneYear t := by
  unfold secondMonthAfter plusOneYear
  show Date.key _ < Date.key _
  split <;> simp only [Date.key] <;> omega

/-- Confirming entity of art. 6 n.º 1. -/
inductive Confirmer
  | defenceHeads | securityHeads | civilProtection | ippsTutelage | icnfPresident | fct | turismoPortugal
  deriving DecidableEq, Repr

/-- Source: DL 84/2017 [corpo] art. 6 n.º 1 (vigor 2022-12-22). Entity that confirms eligibility before the AT
analyses the request: a) armed forces (security forces under b)), c) fire associations and municipalities, d) SCML and
IPSS, e) ICNF, f) higher education and science, g) only CAE '82300'. -/
def confirmer : VatCat → Option Confirmer
  | .aDefence => some .defenceHeads
  | .bIcnf => some .icnfPresident
  | .bFireAssocOrMunicipality => some .civilProtection
  | .bSapadores => none
  | .cI | .cII | .cIII => some .ippsTutelage
  | .dI | .dII => some .fct
  | .e82300 => some .turismoPortugal
  | .e79110 => none

/-- Source: DL 84/2017 [corpo] art. 6 n.os 1, 4 (vigor 2022-12-22). The AT decides within 90 days
after the eligibility confirmation; payment is suspended while the applicant's tax situation is not
regularised. Returns the decision deadline (none if n.º 1 names no confirming entity). -/
def decisionDeadline (c : VatCat) (confirmedOn : Date) : Option Date :=
  (confirmer c).map fun _ => confirmedOn.addDays 90

/-- Source: DL 84/2017 [corpo] art. 6 n.º 4 (vigor 2022-12-22). Restitution is payable only if authorised and the
tax situation is regularised (paid by transfer to the IBAN on AT records, n.º 5). -/
def payable (authorised taxSituationRegular ibanOnRecord : Bool) : Bool :=
  authorised && taxSituationRegular && ibanOnRecord

/-- Source: DL 84/2017 [corpo] art. 6 n.º 3 (vigor 2022-12-22). Amount owed after a correction is offset against
restitutions in the following 90 days; the remainder is assessed. -/
def correctionRemainder (owed offsetWithin90Days : Cents) : Cents :=
  if owed ≤ offsetWithin90Days then 0 else owed - offsetWithin90Days

/-- Finding: art. 6 n.º 1 names no entity to confirm the eligibility of the travel agencies, so the
90 days have no stated start. The AT must analyse their requests all the same. -/
theorem art6_travel_agencies_no_confirmer :
    isAlineaE .e79110 = true ∧ decisionDeadline .e79110 ⟨2025, 1, 1⟩ = none := by decide

/-- Finding: art. 2 n.º 1 e) has a beneficiary for which art. 6 n.º 1 names no confirming entity. -/
theorem art6_beneficiary_without_confirmer :
    ∃ c, isAlineaE c = true ∧ confirmer c = none := ⟨.e79110, by decide⟩

/-! ## DL 43/2019 -/

/-- Source: DL 43/2019 [corpo] art. 6 n.º 1 (vigor 2025-05-01). Board: a president, a vice-president, six vogais,
five of them heading the five regional directorates and one for rural fire management. -/
structure IcnfBoard where
  presidents : Nat := 1
  vicePresidents : Nat := 1
  vogais : Nat := 6
  regionalVogais : Nat := 5
  fireVogais : Nat := 1

def icnfBoard : IcnfBoard := {}

theorem art6_vogais_consistent :
    icnfBoard.regionalVogais + icnfBoard.fireVogais = icnfBoard.vogais ∧
    icnfBoard.presidents + icnfBoard.vicePresidents + icnfBoard.vogais = 8 := by decide

/-- Source: DL 43/2019 [corpo] art. 6 n.º 7 aa) (vigor 2025-05-01). A regional vogal may authorise expenditure on
goods and services up to €100 000, VAT excluded. -/
def regionalVogalMayAuthorise (amountNetVat : Cents) : Bool := amountNetVat ≤ 10000000

/-- Source: DL 43/2019 [corpo] art. 15-A n.º 4 (vigor 2021-06-12). At most 18 sub-regional núcleo heads and at most
37 experts in total (coordinators, experts, juniors). -/
def fireAreaCapsOk (heads coord experts juniors : Nat) : Bool :=
  heads ≤ 18 && coord + experts + juniors ≤ 37

/-- Source: DL 43/2019 [corpo] art. 15-A n.os 6, 7 (vigor 2021-06-12). Base pay and representation expenses of the
national fire-programme director (90 %, 30 %) and the deputy regional directors (85 %, 25 %) as milli-percent of the
vogal's. -/
def fireDirectorPay (national : Bool) : Rate × Rate :=
  if national then (90000, 30000) else (85000, 25000)

/-- Source: DL 43/2019 [corpo] art. 15-A n.º 9 (vigor 2021-06-12). TRU level of experts: coordinators 47, experts
43, juniors 28. -/
def expertTruLevel : Fin 3 → Nat
  | 0 => 47 | 1 => 43 | 2 => 28

/-- Source: DL 43/2019 [corpo] art. 15-A n.º 10 (vigor 2021-06-12). Commission of service of the fire-area managers
and experts: three years. -/
def fireCommissionYears : Nat := 3

/-- Source: DL 43/2019 [corpo] art. 15-A n.os 10, 11 (vigor 2021-06-12). Designation without a prior public
employment link: never for the directors (n.º 10); for heads and experts at most one third, per category. -/
def oneThirdPerCategory (withoutLink inOffice : List Nat) : Bool :=
  (withoutLink.zip inOffice).all fun (w, t) => 3 * w ≤ t

/-- Source: DL 43/2019 [corpo] art. 15-A n.º 11 (vigor 2021-06-12). Aggregate reading of the one-third cap. -/
def oneThirdAggregate (withoutLink inOffice : List Nat) : Bool :=
  3 * withoutLink.foldl (· + ·) 0 ≤ inOffice.foldl (· + ·) 0

theorem art15A_readings_differ :
    oneThirdAggregate [3, 0, 0, 0] [6, 3, 0, 0] = true ∧ oneThirdPerCategory [3, 0, 0, 0] [6, 3, 0, 0] = false := by
  decide

/-! ## DL 41/2022 -/

/-- Source: DL 41/2022 [corpo] art. 7 n.º 1 (vigor 2025-03-27). The hosting capacity fixed by DGAE cannot exceed
10 % of the destination's global teaching staff allocation. -/
def capacityOk (capacity staff : Nat) : Bool := 10 * capacity ≤ staff

/-- Source: DL 41/2022 [corpo] art. 10 (vigor 2025-03-27). Mobility for illness lasts one school year, renewable for
two more while the requirements hold (subject to the art. 9 situations, an input). -/
def mayRenewMobility (yearsAlready : Nat) (requirementsHold art9Situation : Bool) : Bool :=
  art9Situation || (requirementsHold && 1 ≤ yearsAlready && yearsAlready < 3)

theorem art10_max_three_years (r : Bool) : mayRenewMobility 3 r false = false := by
  cases r <;> rfl

/-! ## DL 41/2023 -/

inductive AimaPost | dirDepartamento | dirServico | coordUnidade
  deriving DecidableEq, Repr

/-- Source: DL 41/2023 [anexo] art. 8 n.os 5, 6 (vigor 2026-11-03). Base pay (milli-percent of the vogal's): 80 %,
70 %, 65 %; representation expenses only for 1st and 2nd grade, at the same percentages. -/
def aimaPay : AimaPost → Rate × Option Rate
  | .dirDepartamento => (80000, some 80000)
  | .dirServico => (70000, some 70000)
  | .coordUnidade => (65000, none)

/-- Source: DL 41/2023 [anexo] art. 8 n.º 4 (vigor 2026-11-03). Unit coordinators are recruited among workers with an
indefinite-term public employment relationship having the adequate competence and domain experience. -/
def coordinatorEligible (indefinitePublicEmployment adequateCompetence domainExperience : Bool) : Bool :=
  indefinitePublicEmployment && adequateCompetence && domainExperience

/-- Source: DL 41/2023 [anexo] art. 9 n.º 2 (vigor 2025-08-21). Immigration liaison officers serve in commission up
to three years, extendable for urgent convenience of service (no cap on extensions). -/
def liaisonCommissionOk (years : Nat) (extendedForUrgentConvenience : Bool) : Bool :=
  years ≤ 3 || extendedForUrgentConvenience

/-! ## DL 51/2024 -/

/-- Source: DL 51/2024 [corpo] art. 4 n.os 2, 3 (vigor 1900-01-01). Weekly extraordinary hours a director in a deficit
QZP may distribute: up to 6, or up to 10 when indispensable (temporary-need procedures failed) with the teacher's
express agreement. Higher-ceiling reading. -/
def extraCeiling (deficitZone indispensable agreement : Bool) : Nat :=
  if !deficitZone then 0 else if indispensable && agreement then 10 else 6

/-- Cumulative reading of n.º 3 ("ainda"): 10 hours on top of the 6 of n.º 2. -/
def extraCeilingCumulative (deficitZone indispensable agreement : Bool) : Nat :=
  if !deficitZone then 0 else if indispensable && agreement then 16 else 6

theorem art4_readings_differ : extraCeiling true true true ≠ extraCeilingCumulative true true true := by decide

/-- Source: DL 51/2024 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Extraordinary service to teachers with art. 79
reductions in a deficit QZP requires a), b), c) cumulatively. -/
def extraForReducedOk (deficitZone indispensableCurriculum notCoverableArt83 agreement : Bool) : Bool :=
  deficitZone && indispensableCurriculum && notCoverableArt83 && agreement

/-- Source: DL 51/2024 [corpo] art. 4 n.º 7 (vigor 1900-01-01). A class director given extraordinary service has two
establishment hours converted into individual work. -/
def convertedHoursClassDirector (extraAssigned classDirector : Bool) : Nat :=
  if extraAssigned && classDirector then 2 else 0

/-- Source: DL 51/2024 [corpo] art. 4-A n.os 1, 2 (vigor 1900-01-01). Accumulation in another public school, at most 6
teaching hours a week, if same or neighbouring QZP, temporary need not met by competition, compatible timetable, with
the origin director's favourable opinion. -/
def accumulationOk (hours : Nat) (deficitZone sameOrBorderingQzp unmetNeed compatible favourableOpinion : Bool) :
    Bool :=
  hours ≤ 6 && deficitZone && sameOrBorderingQzp && unmetNeed && compatible && favourableOpinion

/-- Source: DL 51/2024 [corpo] art. 4-A n.º 3 (vigor 1900-01-01). Accumulation hours beyond the 35 weekly hours are
paid as extraordinary service. -/
def accumulationPaidAsExtra (originHours accumHours : Nat) : Nat :=
  min accumHours (originHours + accumHours - 35)

theorem art4A_extra_le_accum (o a : Nat) : accumulationPaidAsExtra o a ≤ a := Nat.min_le_left _ _

/-- Source: DL 51/2024 [corpo] art. 6 n.os 1, 2 (vigor 1900-01-01). €750 monthly supplement for teachers in a deficit
QZP meeting retirement requirements and still teaching, on request, if a)-d) hold. -/
def supplementEligible (deficitZone retirementReqs request teachingComponent effectiveTeaching
    noInternalCover noCandidates : Bool) : Bool :=
  deficitZone && retirementReqs && request && teachingComponent && effectiveTeaching && noInternalCover &&
    noCandidates

/-- Source: DL 51/2024 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Monthly supplement: €750. -/
def supplementCents : Cents := 75000

/-- Source: DL 51/2024 [corpo] art. 6 n.º 3 (vigor 1900-01-01). First month (y, m) of the supplement: the month after
the one in which the personal or normal pension age is reached. -/
def supplementFirstMonth (ageYear ageMonth : Nat) : Nat × Nat :=
  if ageMonth < 12 then (ageYear, ageMonth + 1) else (ageYear + 1, 1)

/-- Source: DL 51/2024 [corpo] art. 6 n.os 3, 4 (vigor 1900-01-01). Supplement due for month index `k` (y*12+m-1):
from the month after the age month, while teaching, or until the end of the school year once teaching to its end. -/
def supplementDue (eligible : Bool) (ageIdx k : Nat) (teachingThisMonth taughtToYearEnd inSchoolYear : Bool) :
    Cents :=
  if eligible && ageIdx < k && (teachingThisMonth || (taughtToYearEnd && inSchoolYear)) then supplementCents else 0

inductive ServiceKind
  | schools | autonomousRegions | publicHigherEd | otherMinistryProtocol | abroad | privateCoop
  | rdNationalSystem | other
  deriving DecidableEq, Repr

/-- Source: DL 51/2024 [corpo] art. 7 n.os 3, 5 (vigor 1900-01-01). Service that counts: teaching in a)-f) and R&D in
the national science system. -/
def counts : ServiceKind → Bool
  | .other => false
  | _ => true

/-- Source: DL 51/2024 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Escalão of a contracted teacher by counted service
months: < 24 → 1st, ≥ 24 → 2nd, ≥ 72 → 3rd. -/
def escalao (periods : List (ServiceKind × Nat)) : Nat :=
  let months := (periods.filter (fun p => counts p.1)).foldl (fun s p => s + p.2) 0
  if months ≥ 72 then 3 else if months ≥ 24 then 2 else 1

theorem escalao_boundaries :
    escalao [(.schools, 23)] = 1 ∧ escalao [(.schools, 12), (.rdNationalSystem, 12)] = 2 ∧
    escalao [(.publicHigherEd, 72)] = 3 ∧ escalao [(.other, 100)] = 1 := by decide

end Law.Acts.Varios.P1862
