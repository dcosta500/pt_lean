import Law.Prazos.Counting
import Law.Financeiro.GestaoAtivos

/-!
# Regime da Gestão de Ativos (RGA, annex to DL 27/2023) — managers, cross-border activity, third-country managers,
# replacement of manager and depositary, fees, depositary, marketing

## Articles formalized (`DL 27/2023 [anexo]`)
6, 19, 29, 33, 35, 36, 37, 42, 44, 48, 50, 51, 54, 55, 61, 72, 74, 122, 130, 135, 147, 149 (the whole batch).

## Modelling choices and readings
* Money is in cents; own-funds requirements are in 10⁻⁵ cent and reuse `Law.Financeiro.GestaoAtivos` (art. 31).
  Percentages are in milli-percent.
* Dates are `Law.Date`; the last day of a period is a day number (`Date.toDays`). Periods in months and years end on the
  corresponding day (`Law.Prazos.addMonths`, CC 279 c). A period within which the CMVM must act, when it ends on a day
  the service is closed, moves to the next open day (`monthsEnd`). The calendar `C` is a parameter.
* The RGA speaks of "dias" and of "dias úteis" and has no counting rule. "Dias úteis" are counted as such
  (`Cal.biz`). For plain "dias" the counting is a parameter (`Counting`): `civil` (CC 279, in which 15 days are two
  weeks) or `admin` (CPA 87, which skips weekends and holidays).
* A notice period ("com, pelo menos, um mês de antecedência") is counted back from the day the
  change takes effect (`mesesAntes`): the last day is the corresponding one, or the end of that
  month.
* "Alínea a) activities" are those relating to OICVM, "alínea b) activities" those relating to OIA (34 n.º 1, 41 n.º 1);
  a manager may pursue both, and then each set of rules applies to its own activity.
* Matters left to judgment ("dúvidas sobre a adequação", "interesses dos participantes", "casos excecionais"...) are
  `Bool` inputs.
* 6 n.º 1 b): "a maioria dos organismos sob gestão não sejam OIA imobiliários" has two readings, `scrOk` and
  `scrOkWeak`; `scr_readings_differ_iff` gives the exact difference (real-estate funds are exactly half).
* 35 n.º 4 and n.º 7 a): the text does not say that a refusal stops the tacit start; it is assumed that it does.
* 72 n.º 3 and 135 n.º 4: a tacit authorisation is dated on the day after the last day of the CMVM's period, because the
  CMVM can still decide on the last day.

## Findings
* `host_may_have_no_time`, `host_always_has_two_months`: depends on the reading. 35 n.º 7 a) allows
  the branch to start, without an answer, «no prazo de dois meses a contar da comunicação das
  informações previstas no n.º 1», and does not say whose communication it is.
  - the manager's own communication to the CMVM, the one that n.º 1 describes: the tacit start runs
    in parallel with the CMVM's two months for transmitting the file (n.º 2), and the branch may
    open the day after the host authority gets it;
  - the CMVM's communication to the host authority (n.º 2, «a CMVM comunica-as»): the host authority
    always has at least 59 days, as the CMVM has in the mirror case of art. 42 n.ºs 3 and 4 a). No
    defect.
* `wrong_cross_references`: 37 n.º 4 cites "n.º 6 do artigo 34.º" (34 has two paragraphs; the certificate is in 35 n.º 6);
  44 n.º 3 cites "alínea b) do n.º 1 do artigo 40.º" (40 has no numbered paragraphs; it is 41 n.º 1 b); 50 n.º 6 cites
  "alínea d) do n.º 1" (50 n.º 1 has no alíneas; the cooperation mechanisms are in n.º 3 d). The definitions below use the
  corrected references.

## Observations (not findings)
* `small_requirement_meets_large_minimum`: up to 500 M€ of net value the small manager's requirement under 31 n.º 1 a)
  never exceeds 125 000 €, the lowest initial capital of a large one, and reaches it exactly at 500 M€.
* `late_conversion_misses_three_years`: the three years of 19 n.º 2 run from the constitution of the OIA, so a fund that
  becomes of indefinite duration later than that cannot meet them literally. 215 n.º 3 c) has its own term for this case.
* `late_discovery`: 55 n.º 1 requires the CMVM to have *verified* the facts within the two years.

## Left out
* 36 n.º 8, 35 n.º 8, 42 n.º 5: conduct duties by reference to 64 n.º 1 (42 n.º 5 b, statistical reporting, has no
  period). 48 n.º 8 (means of proof), 54 n.º 5, 149 n.ºs 7, 9 and 10 (translation liability, home law, name).
-/

namespace Law.Acts.DL_27_2023.P001

open Law.Prazos

/-! ## Periods -/

/-- How a period in plain "dias" is counted. -/
inductive Counting
  /-- Código Civil 279 -/
  | civil
  /-- Código do Procedimento Administrativo 87 -/
  | admin
  deriving DecidableEq, Repr

/-- Last day of a period of `n` "dias" that starts with an event on day `s`. -/
def Counting.lastDay (r : Counting) (C : Cal) (s n : Nat) : Nat :=
  match r with
  | .civil => ccEnd C s n
  | .admin => cpaEnd C false s n

/-- Last day of a period of `n` "dias úteis" that starts with an event on day `s`. -/
def bizEnd (C : Cal) (s n : Nat) : Nat := addC C.biz s n

/-- Last day of a period of `k` months within which an authority must act, after an event on `t`. -/
def monthsEnd (C : Cal) (t : Date) (k : Nat) : Nat := roll C.opn (addMonths t k).toDays

/-- Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. A communication on
`sent` gives at least one month's notice of a change that takes effect on `effect`. -/
def oneMonthNotice (sent effect : Date) : Bool :=
  decide (sent.toDays ≤ (mesesAntes effect 1).toDays)

/-- Notice on 31 January for 28 February: the last day was 28 January. -/
example : oneMonthNotice ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Two months always span between 59 and 62 days. -/
theorem two_months_span (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    t.toDays + 59 ≤ (addMonths t 2).toDays ∧ (addMonths t 2).toDays ≤ t.toDays + 62 := by
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  unfold Date.valid at hv
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    simp at hv; omega
  cases h1 : Date.isLeap y <;> cases h2 : Date.isLeap (y + 1) <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [Date.daysInMonth, addMonths, Date.toDays, h1, h2, Nat.min_def] at hv ⊢ <;> (repeat' split) <;> omega

/-! ## Art. 6 — kinds of manager and what each may manage -/

/-- Number of collective investment undertakings under management, by type. -/
structure Portfolio where
  /-- OICVM -/
  ucits : Nat
  /-- OIA de capital de risco -/
  venture : Nat
  /-- OIA imobiliários -/
  realEstate : Nat
  /-- other OIA -/
  other : Nat

def Portfolio.total (p : Portfolio) : Nat := p.ucits + p.venture + p.realEstate + p.other

/-- Source: DL 27/2023 [anexo] art. 6 n.º 1 a) (vigor 1900-01-01). A sociedade gestora de organismos de investimento
coletivo (SGOIC) may manage any undertakings, provided they are not all venture-capital OIA. -/
def sgoicOk (p : Portfolio) : Bool := !(decide (0 < p.total) && decide (p.venture = p.total))

/-- Source: DL 27/2023 [anexo] art. 6 n.º 1 b) (vigor 1900-01-01). A sociedade de capital de risco (SCR) may manage only
OIA, at least one of them a venture-capital OIA, and more than half must not be real-estate OIA. -/
def scrOk (p : Portfolio) : Bool :=
  decide (p.ucits = 0) && decide (1 ≤ p.venture) && decide (p.total < 2 * (p.total - p.realEstate))

/-- Source: DL 27/2023 [anexo] art. 6 n.º 1 b) (vigor 1900-01-01). Other reading of the last condition: real-estate OIA
must not be the majority. -/
def scrOkWeak (p : Portfolio) : Bool :=
  decide (p.ucits = 0) && decide (1 ≤ p.venture) && !decide (p.total < 2 * p.realEstate)

/-- The two readings differ exactly when there is a venture-capital OIA, no OICVM, and real-estate OIA are half. -/
theorem scr_readings_differ_iff (p : Portfolio) :
    scrOk p ≠ scrOkWeak p ↔ p.ucits = 0 ∧ 1 ≤ p.venture ∧ 2 * p.realEstate = p.total := by
  obtain ⟨u, v, r, o⟩ := p
  by_cases h1 : u = 0 <;> by_cases h2 : 1 ≤ v <;>
    simp [scrOk, scrOkWeak, Portfolio.total, h1, h2] <;> omega

/-- Every portfolio may be managed by at least one of the two kinds of company. -/
theorem some_manager_for_every_portfolio (p : Portfolio) : sgoicOk p = true ∨ scrOk p = true := by
  obtain ⟨u, v, r, o⟩ := p
  simp only [sgoicOk, scrOk, Portfolio.total, Bool.not_eq_true', Bool.and_eq_false_iff, Bool.and_eq_true,
    decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-- Activities under names and regimes reserved by 6 n.º 2. -/
inductive ReservedActivity
  /-- use of «EuVECA» in marketing qualifying venture capital funds -/
  | euveca
  /-- use of «EuSEF» in marketing qualifying social entrepreneurship funds -/
  | eusef
  /-- managing and marketing «ELTIF» -/
  | eltif
  /-- managing and marketing money market funds -/
  | moneyMarket

/-- Source: DL 27/2023 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Only the managers of n.º 1 may pursue the reserved
activities, on the terms of EU law (`euTerms`, per activity). -/
def mayPursue (isN1Manager : Bool) (euTerms : ReservedActivity → Bool) (a : ReservedActivity) : Bool :=
  isN1Manager && euTerms a

/-- To whom a provision of the RGA addresses a duty or imputes an act. -/
inductive Addressee | undertaking | manager
  deriving DecidableEq, Repr

/-- Who actually bears it. -/
inductive Bearer | managementCompany | selfManagedCompany
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Unless the provision means otherwise, a duty of the
undertaking is a duty of its manager (a), and "sociedade gestora" includes the self-managed investment company (b). The
result is `none` when the provision means otherwise (`otherwise`): then its own terms decide. -/
def bearer (otherwise selfManaged : Bool) (_ : Addressee) : Option Bearer :=
  if otherwise then none else some (if selfManaged then .selfManagedCompany else .managementCompany)

/-! ## Art. 19 — duration -/

inductive Duration | determinate | indeterminate
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 19 (vigor 1900-01-01). The duration is the one set in the constitutive documents
(n.º 1, input `d`). For a closed OIA of indeterminate duration they must provide for the trading of its units on a
regulated market or multilateral trading facility, to take place within three years of its constitution (n.º 2).
`tradingBy` is the date by which the documents provide for trading, if they do. -/
def durationDocsOk (closedOIA : Bool) (d : Duration) (constituted : Date) (tradingBy : Option Date) : Bool :=
  if closedOIA && d == .indeterminate then
    match tradingBy with
    | some t => decide (t.toDays ≤ (addMonths constituted 36).toDays)
    | none => false
  else true

/-- Read literally, 19 n.º 2 cannot be met by a closed OIA that becomes of indeterminate duration (215 n.º 3) after its
third year, since any trading then comes later than three years from its constitution. -/
theorem late_conversion_misses_three_years (constituted conversion t : Date)
    (h : (addMonths constituted 36).toDays < conversion.toDays) (ht : conversion.toDays ≤ t.toDays) :
    durationDocsOk true .indeterminate constituted (some t) = false := by
  simp [durationDocsOk]; omega

/-! ## Arts. 29 and 33 — requirements of the manager -/

/-- Facts on a manager with its seat in Portugal. Amounts in cents. -/
structure ManagerFacts where
  /-- sociedade anónima -/
  isSA : Bool
  /-- its exclusive object is the activities the law allows it -/
  exclusiveObject : Bool
  /-- seat and effective central administration in Portugal -/
  seatInPortugal : Bool
  /-- initial capital -/
  initialCapital : Int
  /-- fully subscribed and paid up at the date of constitution -/
  paidUpAtConstitution : Bool
  /-- own funds held -/
  ownFunds : Int
  /-- net value of the portfolios under management (31 n.ºs 3 and 4) -/
  nav : Int
  /-- guarantee accepted under 31 n.º 5 (0 if none) -/
  guarantee : Int
  /-- members of the administrative body meet the suitability requirements -/
  boardSuitable : Bool
  /-- members of the supervisory body meet the suitability requirements -/
  supervisorsSuitable : Bool
  /-- holders of qualifying holdings meet the suitability requirements -/
  holdersSuitable : Bool
  /-- persons in the "direção de topo" -/
  topManagers : Nat

/-- Own funds to be held under 31 n.º 1 a), with the relief of n.º 5, in 10⁻⁵ cent; `ci` is the minimum initial
capital. -/
def capitalBased (nav ci guarantee : Int) : Int := Law.Financeiro.GestaoAtivos.heldWithGuarantee nav ci guarantee

/-- Source: DL 27/2023 [anexo] art. 29 (vigor 2025-12-28). General requirements of the manager of OICVM and of the large
manager of OIA, to be met at all times: a) sociedade anónima; b) exclusive object; c) seat and administration in Portugal;
d) minimum initial capital (30: 125 000 €, or 150 000 € with the ancillary activity of registering and depositing units,
`registers`) fully paid up at constitution; e) own funds not below 31 (the greater of the capital-based amount and the
amount based on fixed overheads, `overheads`, plus the amount `liabilityFunds` of 31 n.º 6 a, which is 0 if insurance is
taken instead); f) suitability; g) at least two top managers; h) sound procedures and IT controls (`procedures`); i)
adequate internal control (`internalControl`). -/
def largeManagerOk (m : ManagerFacts) (registers : Bool) (overheads liabilityFunds : Int)
    (procedures internalControl : Bool) : Bool :=
  let ci := Law.Financeiro.GestaoAtivos.capIni registers
  m.isSA && m.exclusiveObject && m.seatInPortugal &&
  (decide (ci ≤ m.initialCapital) && m.paidUpAtConstitution) &&
  decide (max (capitalBased m.nav ci m.guarantee) (overheads * 100000) + liabilityFunds * 100000 ≤ m.ownFunds * 100000) &&
  (m.boardSuitable && m.supervisorsSuitable && m.holdersSuitable) &&
  decide (2 ≤ m.topManagers) && procedures && internalControl

/-- Source: DL 27/2023 [anexo] art. 33 n.º 3 a) (vigor 1900-01-01). Minimum initial capital of the small manager:
75 000 €. -/
def smallCapital : Int := 7500000

/-- Source: DL 27/2023 [anexo] art. 33 n.ºs 1 e 3 (vigor 1900-01-01). Requirements of the small manager ("de pequena
dimensão"), to be met at all times: sociedade anónima, exclusive object, seat in Portugal, 75 000 € of initial capital
paid up at constitution, own funds not below 31 n.º 1 a) (with 31 n.ºs 3 to 5, but not the fixed-overheads amount),
suitable members of the administrative body only, at least two top managers, and a compliance function that meets EU rules
(`compliance`). -/
def smallManagerOk (m : ManagerFacts) (compliance : Bool) : Bool :=
  m.isSA && m.exclusiveObject && m.seatInPortugal &&
  (decide (smallCapital ≤ m.initialCapital) && m.paidUpAtConstitution) &&
  decide (capitalBased m.nav smallCapital m.guarantee ≤ m.ownFunds * 100000) &&
  m.boardSuitable && decide (2 ≤ m.topManagers) && compliance

/-- Up to 500 M€ of net value, the small manager's capital-based requirement (without guarantee) is at most 125 000 €, the
minimum capital of a large manager, and it equals that amount exactly at 500 M€. -/
theorem small_requirement_meets_large_minimum (nav : Int) (h : nav ≤ 50000000000) :
    Law.Financeiro.GestaoAtivos.reqA nav smallCapital ≤ Law.Financeiro.GestaoAtivos.capIni false * 100000 ∧
    (Law.Financeiro.GestaoAtivos.reqA nav smallCapital = Law.Financeiro.GestaoAtivos.capIni false * 100000 ↔
      nav = 50000000000) := by
  simp [Law.Financeiro.GestaoAtivos.reqA, Law.Financeiro.GestaoAtivos.supp, Law.Financeiro.GestaoAtivos.navThr,
    Law.Financeiro.GestaoAtivos.suppRate, Law.Financeiro.GestaoAtivos.suppCap, Law.Financeiro.GestaoAtivos.capIni,
    smallCapital]
  omega

/-- A provision of the annex: article, paragraph (0 if none is meant) and alínea. `103-A` is not represented. -/
structure Provision where
  art : Nat
  para : Nat := 0
  letter : Option Char := none

/-- Source: DL 27/2023 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Which provisions govern the small manager: its own
subsection (32 and 33); a) título I (1 to 21); b) título II, capítulo I (22 to 27); c) of título III: capítulo I (63 to
75), 76, capítulo III (84 to 103) except 91, 94, 95, 97, 102 and 103, capítulo IV (104 to 139) except 108 n.º 2 a) and b),
109 to 112, 115 to 122, 123 n.ºs 2 to 4, 124, 125 and 129, and capítulo V, secção I (140 to 143); d) título V (208 to
234) except capítulo III (216 to 219); e) títulos VI to VIII (235 to 266). Provisions applied by another route (30, 31
and 246 through n.ºs 1, 3 and 5) are in `smallManagerOk` and `mergerDecisionDays`. -/
def governsSmall (p : Provision) : Bool :=
  let a := p.art
  let within (lo hi : Nat) : Bool := decide (lo ≤ a) && decide (a ≤ hi)
  within 32 33 || within 1 21 || within 22 27 || within 63 75 || a == 76 ||
  (within 84 103 && !(a == 91 || a == 94 || a == 95 || a == 97 || a == 102 || a == 103)) ||
  (within 104 139 &&
    !((a == 108 && p.para == 2 && (p.letter == some 'a' || p.letter == some 'b')) || within 109 112 || within 115 122 ||
      (a == 123 && decide (2 ≤ p.para) && decide (p.para ≤ 4)) || a == 124 || a == 125 || a == 129)) ||
  within 140 143 || (within 208 234 && !within 216 219) || within 235 266

/-- The EU passport rules (34 to 59) are not among the provisions that govern the small manager. -/
theorem no_passport_for_small (p : Provision) (h1 : 34 ≤ p.art) (h2 : p.art ≤ 59) : governsSmall p = false := by
  obtain ⟨a, n, l⟩ := p
  simp only at h1 h2
  have : a = 34 ∨ a = 35 ∨ a = 36 ∨ a = 37 ∨ a = 38 ∨ a = 39 ∨ a = 40 ∨ a = 41 ∨ a = 42 ∨ a = 43 ∨ a = 44 ∨ a = 45 ∨
    a = 46 ∨ a = 47 ∨ a = 48 ∨ a = 49 ∨ a = 50 ∨ a = 51 ∨ a = 52 ∨ a = 53 ∨ a = 54 ∨ a = 55 ∨ a = 56 ∨ a = 57 ∨
    a = 58 ∨ a = 59 := by omega
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [governsSmall]

/-- Source: DL 27/2023 [anexo] art. 33 n.º 4 (vigor 1900-01-01). A depositary must be appointed, except for an OIA
directed exclusively at professional investors and managed by a small manager. -/
def depositaryMandatory (smallManager oia professionalsOnly : Bool) : Bool :=
  !(smallManager && oia && professionalsOnly)

/-- Source: DL 27/2023 [anexo] art. 33 n.º 5 (vigor 1900-01-01). Days the CMVM has to decide on a merger or division of
the manager, from receipt of the complete request: 60 (246 n.º 2), reduced to 30 for a small manager. -/
def mergerDecisionDays (small : Bool) : Nat := if small then 30 else 60

/-- Source: DL 27/2023 [anexo] art. 33 n.º 6 (vigor 1900-01-01). The small manager's yearly report to the CMVM covers a)
the main instruments in which it trades and b) the main risk positions and the most important concentrations of the OIA it
manages. The statute fixes the frequency, not the day: the test is that each year has a report with both. -/
def smallReportingOk (years : List Nat) (instruments positionsAndConcentrations : Nat → Bool) : Bool :=
  years.all fun y => instruments y && positionsAndConcentrations y

/-! ## Arts. 35 to 37 — a Portuguese manager in another Member State -/

/-- Activities the manager intends to pursue in the host State: those of alínea a) (OICVM) and of alínea b) (OIA) of 34
n.º 1 or 41 n.º 1. -/
structure Activities where
  a : Bool
  b : Bool

/-- Items of information in the files of 35, 36 and 42. -/
inductive Item
  /-- Member State concerned -/
  | memberState
  /-- activities and services -/
  | services
  /-- organisational structure of the branch -/
  | structureOfBranch
  /-- risk-management process and complaint-handling procedures -/
  | riskAndComplaints
  /-- OIA to be managed -/
  | fundsToManage
  /-- address of the branch in the manager's host State -/
  | branchAddress
  /-- address in the home State of the OIA -/
  | addressInFundState
  /-- identity and contacts of those responsible for the branch -/
  | responsible
  /-- investor compensation schemes -/
  | compensation
  /-- certificate of authorisation for OICVM or OIA management -/
  | certificate
  /-- scope of the authorisation -/
  | scope
  /-- restrictions on the types of OICVM -/
  | restrictions
  deriving DecidableEq, Repr

open Item

/-- Source: DL 27/2023 [anexo] art. 35 n.º 1 (vigor 1900-01-01). What the manager sends the CMVM before opening a branch
in another Member State. `managesOIA` = there are OIA to be managed. -/
def branchFile (x : Activities) (managesOIA : Bool) : List Item :=
  [memberState, services, structureOfBranch] ++ (if x.a then [riskAndComplaints] else []) ++
  (if managesOIA then [fundsToManage, addressInFundState] else []) ++ [branchAddress, responsible]

/-- Source: DL 27/2023 [anexo] art. 35 n.º 6 (vigor 1900-01-01). What the CMVM adds for the host authority: the
certificate; the scope of the authorisation, if the manager intends to manage OICVM; and any restrictions on the types of
OICVM (`restricted`). -/
def cmvmAttachments (ucits restricted : Bool) : List Item :=
  certificate :: (if ucits then [scope] else []) ++ (if restricted then [restrictions] else [])

/-- Source: DL 27/2023 [anexo] art. 35 n.ºs 2, 3 e 6 (vigor 1900-01-01). Everything the CMVM sends the host authority: the
manager's file, the data on compensation schemes for alínea a) activities, and the attachments of n.º 6. -/
def branchTransmission (x : Activities) (managesOIA restricted : Bool) : List Item :=
  branchFile x managesOIA ++ (if x.a then [compensation] else []) ++ cmvmAttachments x.a restricted

/-- Source: DL 27/2023 [anexo] art. 35 n.º 2 (vigor 1900-01-01). Last day for the CMVM to transmit the file and tell the
manager so: two months from its receipt. -/
def branchTransmissionDeadline (C : Cal) (received : Date) : Nat := monthsEnd C received 2

/-- Source: DL 27/2023 [anexo] art. 35 n.º 4 (vigor 1900-01-01). The CMVM refuses to transmit if a) it doubts the
adequacy of the administrative structure or the financial situation, for alínea a) activities, or b) it finds that the
manager breaches the RGA as to the OIA management or any other matter. -/
def branchRefused (x : Activities) (doubts breach : Bool) : Bool := (x.a && doubts) || breach

/-- Source: DL 27/2023 [anexo] art. 35 n.º 5 (vigor 1900-01-01). Last day to communicate a reasoned refusal: the period of
n.º 2, for alínea a) activities; otherwise the article sets none. -/
def branchRefusalDeadline (C : Cal) (x : Activities) (received : Date) : Option Nat :=
  if x.a then some (branchTransmissionDeadline C received) else none

/-- What starts the two months of 35 n.º 7 a). -/
inductive TacitStartReading
  /-- the manager's communication to the CMVM, described in n.º 1 -/
  | fromManagerFile
  /-- the CMVM's communication of that information to the host authority, n.º 2 -/
  | fromTransmission

/-- Source: DL 27/2023 [anexo] art. 35 n.º 7 a) (vigor 1900-01-01). Last day of the two months after which, without any
communication from the host authority, the branch may start alínea a) activities. `filed` is the date of the manager's
file, `transmitted` that of the CMVM's transmission. -/
def tacitPeriodEnd (r : TacitStartReading) (filed transmitted : Date) : Nat :=
  match r with
  | .fromManagerFile => (addMonths filed 2).toDays
  | .fromTransmission => (addMonths transmitted 2).toDays

/-- Source: DL 27/2023 [anexo] art. 35 n.º 7 a) (vigor 1900-01-01). The branch may pursue alínea a) activities on day `t`:
from the host authority's communication to that effect (`hostGo`, day received), or, if the host authority has
communicated nothing, once the two months are over. A refusal under n.º 4 is taken to stop the procedure. -/
def branchMayStartA (r : TacitStartReading) (filed transmitted : Date) (refused : Bool) (hostGo : Option Nat)
    (t : Nat) : Bool :=
  !refused && match hostGo with
  | some h => decide (h ≤ t)
  | none => decide (tacitPeriodEnd r filed transmitted < t)

/-- Source: DL 27/2023 [anexo] art. 35 n.º 7 b) (vigor 1900-01-01). The branch may pursue alínea b) activities once the
CMVM has told the manager that it transmitted the file (`told`, day); there is no tacit start. -/
def branchMayStartB (told : Option Nat) (t : Nat) : Bool :=
  match told with
  | some d => decide (d ≤ t)
  | none => false

/-- Finding that depends on the reading of 35 n.º 7 a): if the two months are counted from the
manager's file, the tacit start is open on the very day after the CMVM's last day for transmitting
it, and the host authority may have no time at all to prepare its supervision. -/
theorem host_may_have_no_time (C : Cal) (filed transmitted : Date) :
    branchMayStartA .fromManagerFile filed transmitted false none (branchTransmissionDeadline C filed + 1) = true := by
  have := roll_ge C.opn (addMonths filed 2).toDays
  simp [branchMayStartA, tacitPeriodEnd, branchTransmissionDeadline, monthsEnd]; omega

/-- Counted from the CMVM's transmission, no tacit start is possible in the first 59 days after it. -/
theorem host_always_has_two_months (filed transmitted : Date) (hv : transmitted.valid = true) (hy : 1 ≤ transmitted.y)
    (t : Nat) (h : branchMayStartA .fromTransmission filed transmitted false none t = true) :
    transmitted.toDays + 59 < t := by
  have := (two_months_span transmitted hv hy).1
  simp [branchMayStartA, tacitPeriodEnd] at h; omega

/-- Source: DL 27/2023 [anexo] art. 36 n.º 1 (vigor 1900-01-01). What the manager sends the CMVM before providing
services in another Member State without a branch. -/
def servicesFile (x : Activities) (managesOIA : Bool) : List Item :=
  [memberState, services] ++ (if x.a then [riskAndComplaints] else []) ++ (if managesOIA then [fundsToManage] else [])

/-- Source: DL 27/2023 [anexo] art. 36 n.ºs 2 a 4 (vigor 1900-01-01). What the CMVM sends the host authority: the file,
the compensation-scheme data for alínea a) activities, and the items of 35 n.º 6. -/
def servicesTransmission (x : Activities) (managesOIA restricted : Bool) : List Item :=
  servicesFile x managesOIA ++ (if x.a then [compensation] else []) ++ cmvmAttachments x.a restricted

/-- Source: DL 27/2023 [anexo] art. 36 n.º 2 (vigor 1900-01-01). Last day for the CMVM to transmit: one month from receipt
of the file. -/
def servicesTransmissionDeadline (C : Cal) (received : Date) : Nat := monthsEnd C received 1

/-- Source: DL 27/2023 [anexo] art. 36 n.º 5 (vigor 1900-01-01). The CMVM refuses to transmit only where the manager
intends to manage OIA and breaches the RGA, as to that management or any other matter. -/
def servicesRefused (managesOIA breach : Bool) : Bool := managesOIA && breach

/-- Source: DL 27/2023 [anexo] art. 36 n.ºs 6 e 7 (vigor 1900-01-01). Start on day `t`: for OIA, once the CMVM has
notified the manager of the transmission (`notified`); for alínea a) activities, once it has transmitted the file
(`transmitted`). No tacit start in either case. -/
def servicesMayStart (forOIA : Bool) (transmitted notified : Option Nat) (t : Nat) : Bool :=
  match if forOIA then notified else transmitted with
  | some d => decide (d ≤ t)
  | none => false

/-- A change to the information communicated for a branch. -/
structure Change where
  /-- it concerns the Member State itself, 35 n.º 1 a) -/
  onlyMemberState : Bool
  /-- it was planned ("previstas") -/
  planned : Bool
  effect : Date

/-- Source: DL 27/2023 [anexo] art. 37 n.º 1 a) (vigor 1900-01-01). For alínea a) activities, changes to the items of 35
n.º 1 b) to d) go to the CMVM and to the host authority at least one month before they take effect. -/
def changeNoticeOkA (c : Change) (toCMVM toHost : Option Date) : Bool :=
  c.onlyMemberState ||
  match toCMVM, toHost with
  | some x, some y => oneMonthNotice x c.effect && oneMonthNotice y c.effect
  | _, _ => false

/-- Source: DL 27/2023 [anexo] art. 37 n.º 1 b) (vigor 1900-01-01). For alínea b) activities, changes to any item of 35 n.º
1 go to the CMVM only: planned ones at least 30 days before they take effect, unforeseen ones immediately after they
occur (`immediate`, a judgment). The 30 days are counted as days before the effect. -/
def changeNoticeOkB (c : Change) (toCMVM : Option Date) (immediate : Bool) : Bool :=
  match toCMVM with
  | none => false
  | some x => if c.planned then decide (x.toDays + 30 ≤ c.effect.toDays)
      else decide (c.effect.toDays ≤ x.toDays) && immediate

/-- What the CMVM does about a change. -/
inductive Reaction
  /-- opposes it and notifies the manager, within 15 business days of receiving the communication -/
  | oppose
  /-- informs the host authority of the opposition -/
  | informHostOfOpposition
  /-- takes the necessary measures and notifies the host authority immediately -/
  | measures
  /-- informs the host authority of the change -/
  | informHostOfChange
  /-- updates the certificate and informs the host authority -/
  | updateCertificate
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 37 n.ºs 2 a 4 (vigor 1900-01-01). Alínea a) activities. If the change would make the
manager cease to comply (`nonCompliant`), the CMVM opposes it, informs the host authority, and takes measures if the
manager goes ahead after notice of the opposition (`implementedAnyway`). Independently, it informs the host authority of
changes to what it communicated under 35 n.ºs 2 and 3, and updates the certificate when the items of 35 n.º 6 change
(`attachmentsChange`; n.º 4 says "n.º 6 do artigo 34.º"). -/
def reactionsA (nonCompliant implementedAnyway attachmentsChange : Bool) : List Reaction :=
  (if nonCompliant then [.oppose, .informHostOfOpposition] ++ (if implementedAnyway then [.measures] else []) else []) ++
  [.informHostOfChange] ++ (if attachmentsChange then [.updateCertificate] else [])

/-- Source: DL 27/2023 [anexo] art. 37 n.ºs 4 a 6 (vigor 1900-01-01). Alínea b) activities. If the manager or the
management of the OIA would cease to comply, the CMVM opposes the change; it takes measures if the manager makes the
opposed change anyway or if an unforeseen change has that effect. Changes it does not oppose are passed on to the host
authority immediately. -/
def reactionsB (nonCompliant planned implementedAnyway attachmentsChange : Bool) : List Reaction :=
  (if nonCompliant then .oppose :: (if implementedAnyway || !planned then [.measures] else [])
   else [.informHostOfChange]) ++ (if attachmentsChange then [.updateCertificate] else [])

/-- Source: DL 27/2023 [anexo] art. 37 n.ºs 2 a) e 5 a) (vigor 1900-01-01). Last day for the CMVM to oppose a change and
notify the manager: 15 business days from receipt of the communication. -/
def oppositionDeadline (C : Cal) (received : Nat) : Nat := bizEnd C received 15

/-! ## Arts. 42 and 44 — an EU manager's branch in Portugal -/

/-- Source: DL 27/2023 [anexo] art. 42 n.ºs 1 e 2 (vigor 1900-01-01). What the home authority's notification must contain
for the branch to be possible: address, programme of activities (with risk and complaints for alínea a) activities and
the OIA to be managed, if any), those responsible, compensation schemes for alínea a) activities, and the certificate,
the scope of the authorisation for OICVM management and any restrictions. -/
def inboundNotification (x : Activities) (managesOIA restricted : Bool) : List Item :=
  [branchAddress, services, structureOfBranch] ++ (if x.a then [riskAndComplaints] else []) ++
  (if managesOIA then [fundsToManage] else []) ++ [responsible] ++ (if x.a then [compensation] else []) ++
  [certificate] ++ (if x.a then [scope] else []) ++ (if restricted then [restrictions] else [])

/-- The file the CMVM sends abroad under 35 holds everything that 42 asks of a foreign authority. -/
theorem outbound_covers_inbound (x : Activities) (o r : Bool) :
    ∀ i ∈ inboundNotification x o r, i ∈ branchTransmission x o r := by
  obtain ⟨a, b⟩ := x
  cases a <;> cases o <;> cases r <;>
    simp [inboundNotification, branchTransmission, branchFile, cmvmAttachments]

/-- Source: DL 27/2023 [anexo] art. 42 n.º 3 (vigor 1900-01-01). For alínea a) activities, last day for the CMVM to
organise the supervision of the branch and tell the manager that it may open it: two months from the home authority's
notification. -/
def inboundDeadline (C : Cal) (notified : Date) : Nat := monthsEnd C notified 2

/-- Source: DL 27/2023 [anexo] art. 42 n.º 4 (vigor 1900-01-01). The branch may open on day `t` only after the CMVM has
received the home authority's notification (`notified`, n.º 1). For alínea a) activities (`forA`): from the CMVM's notice
(`cmvmNotice`), or, without one, once the two months of n.º 3 are over. For alínea b) activities: once the home authority
has told the manager that it sent the file (`told`). -/
def inboundMayStart (C : Cal) (forA : Bool) (notified : Option Date) (cmvmNotice told : Option Nat) (t : Nat) : Bool :=
  match notified with
  | none => false
  | some n => decide (n.toDays ≤ t) &&
    if forA then
      match cmvmNotice with
      | some d => decide (d ≤ t)
      | none => decide (inboundDeadline C n < t)
    else
      match told with
      | some d => decide (d ≤ t)
      | none => false

/-- Source: DL 27/2023 [anexo] art. 42 n.º 6 (vigor 1900-01-01). All the establishments in Portugal of one EU manager
count as a single branch. -/
def branchesOf (establishments : Nat) : Nat := min 1 establishments

/-- In the mirror case of art. 42 the CMVM is never surprised: without its notice, no alínea a) activity can start in the
59 days after the notification. -/
theorem cmvm_always_has_two_months (C : Cal) (n : Date) (hv : n.valid = true) (hy : 1 ≤ n.y) (told : Option Nat)
    (t : Nat) (h : inboundMayStart C true (some n) none told t = true) : n.toDays + 59 < t := by
  have h1 := (two_months_span n hv hy).1
  have h2 := roll_ge C.opn (addMonths n 2).toDays
  simp [inboundMayStart, inboundDeadline, monthsEnd] at h; omega

/-- Source: DL 27/2023 [anexo] art. 44 n.º 1 (vigor 1900-01-01). For alínea a) activities, changes to the items of 42 n.º 1
a) to c) (`concernsAtoC`) go in writing to the CMVM and to the home authority at least one month before they take effect.
For alínea b) activities the article puts no duty on the manager. -/
def inboundChangeOk (forA concernsAtoC : Bool) (effect : Date) (writtenCMVM writtenHome : Option Date) : Bool :=
  !(forA && concernsAtoC) ||
  match writtenCMVM, writtenHome with
  | some x, some y => oneMonthNotice x effect && oneMonthNotice y effect
  | _, _ => false

/-- What has happened with a change to the items of 42 n.º 1 a) to c). -/
structure HomeEvent where
  /-- the home authority opposed the change -/
  opposed : Bool
  /-- the manager made the change after (and in spite of) the opposition -/
  madeAnyway : Bool
  /-- the change was unforeseen and makes the manager or the management of the OIA cease to comply -/
  unforeseenBreach : Bool

/-- What the home authority communicates to the CMVM. -/
inductive HomeNotice | opposition | measures | nonOpposition
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 44 n.ºs 2 a 4 (vigor 1900-01-01). What the home authority must communicate to the CMVM
immediately. Alínea a) activities (n.º 2): its opposition, and the measures taken if the change is made in spite of it.
Alínea b) activities (n.º 3, which says "alínea b) do n.º 1 do artigo 40.º"): the measures, if an opposed change is made
or an unforeseen change causes a breach. Both (n.º 4): its non-opposition; an unforeseen change that causes a breach is
treated as not being one of those. -/
def homeNotices (forA : Bool) (e : HomeEvent) : List HomeNotice :=
  if forA then
    if e.opposed then .opposition :: (if e.madeAnyway then [.measures] else []) else [.nonOpposition]
  else if (e.opposed && e.madeAnyway) || e.unforeseenBreach then [.measures]
  else if e.opposed then [] else [.nonOpposition]

/-! ## Arts. 48, 50, 51, 54 and 55 — third-country managers -/

/-- What a third-country manager plans to do. -/
inductive Plan
  /-- manage one or more EU OIA: how many of them were constituted in Portugal, how many in all, the volume of assets
  managed in Portugal and in each of the other Member States -/
  | manage (inPT total : Nat) (volumePT : Nat) (volumeOthers : List Nat)
  /-- market a single OIA (of the EU or of a third country): whether Portugal is its home State, whether it is to be
  marketed in Portugal, and whether it is to be marketed in other Member States -/
  | marketOne (homePT inPT elsewhere : Bool)
  /-- market several EU OIA: how many have Portugal as home State, how many are to be marketed in Portugal, how many in
  all -/
  | marketSeveralEU (homePT marketedPT total : Nat)

/-- Source: DL 27/2023 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Activities subject to prior authorisation by the CMVM: a)
managing OIA constituted in Portugal without marketing them; b) marketing EU and third-country OIA only to professional
investors, where most of them (`inPT` of `total`) are marketed in Portugal. -/
def n1Applies (managesPortugueseOIA marketsThem : Bool) (marketsOIA professionalsOnly : Bool) (inPT total : Nat) : Bool :=
  (managesPortugueseOIA && !marketsThem) || (marketsOIA && professionalsOnly && decide (total < 2 * inPT))

/-- Source: DL 27/2023 [anexo] art. 48 n.º 2 (vigor 1900-01-01). When the request goes to the CMVM: a) managing EU OIA, if
most were constituted in Portugal or the largest volume of assets is managed there (no other State has a larger one); b)
marketing a single OIA in one State, if Portugal is its home State or that State; c) in several States, if Portugal is its
home State or one of them; d) marketing several EU OIA, if Portugal is the home State of all or the State where most are to
be marketed. -/
def requestToCMVM : Plan → Bool
  | .manage inPT total vPT vs => decide (1 ≤ total) && (decide (total < 2 * inPT) || vs.all (fun v => decide (v ≤ vPT)))
  | .marketOne homePT inPT elsewhere => (inPT || elsewhere) && (homePT || inPT)
  | .marketSeveralEU homePT mPT total => decide (2 ≤ total) && (decide (homePT = total) || decide (total < 2 * mPT))

/-- For a single OIA, marketing it in further Member States never takes the request away from the CMVM. -/
theorem marketOne_more_states (homePT inPT : Bool) (h : requestToCMVM (.marketOne homePT inPT false) = true) :
    requestToCMVM (.marketOne homePT inPT true) = true := by
  cases homePT <;> cases inPT <;> simp_all [requestToCMVM]

/-- Source: DL 27/2023 [anexo] art. 48 n.ºs 3 e 4 (vigor 1900-01-01). The authorisation request needs the elements of
anexo iii; a manager planning an activity of n.º 2 that finds another possible reference State must also ask for the
reference State to be determined. -/
def requestRegular (annexIII n2Activity otherPossibleState askedDetermination : Bool) : Bool :=
  annexIII && (!(n2Activity && otherPossibleState) || askedDetermination)

/-- Source: DL 27/2023 [anexo] art. 48 n.º 5 (vigor 1900-01-01). Last day for the authorities to decide jointly on the
reference State: one month from receipt of the request. -/
def referenceStateDeadline (C : Cal) (received : Date) : Nat := monthsEnd C received 1

/-- Source: DL 27/2023 [anexo] art. 48 n.º 7 (vigor 1900-01-01). On day `t` the manager may itself choose Portugal as
reference State if there was no decision within the period of n.º 5, or if it was not informed of the decision (day
`informed`) within seven days of it. EU rules on determining the reference State are reserved. -/
def mayChoosePortugal (C : Cal) (r : Counting) (received : Date) (decided informed : Option Nat) (t : Nat) : Bool :=
  let m := referenceStateDeadline C received
  match decided with
  | some d =>
    if d ≤ m then
      let lim := r.lastDay C d 7
      decide (lim < t) && (match informed with | some i => decide (lim < i) | none => true)
    else decide (m < t)
  | none => decide (m < t)

/-- Conditions of 50 n.º 3 for a third-country manager. -/
structure ThirdCountryFacts where
  /-- a) Portugal is the reference State under 48 n.ºs 1 and 2 and 49 was observed -/
  portugalIsReference : Bool
  /-- b) a legal representative established in Portugal was appointed -/
  representativeInPortugal : Bool
  /-- c) i) the representative is the contact point in the EU -/
  contactPoint : Bool
  /-- c) ii) it performs the compliance function and has the means to do so -/
  complianceFunction : Bool
  /-- d) adequate cooperation between the CMVM, the home authorities of the EU OIA and the third-country supervisor -/
  cooperation : Bool
  /-- e) i) the third country is on the GAFI list -/
  onGafiList : Bool
  /-- e) ii) tax information agreement with Portugal in line with art. 26 of the OECD Model -/
  taxAgreement : Bool
  /-- f) supervision by the CMVM is hindered by third-country rules or by the limits of its supervisors -/
  supervisionHindered : Bool
  /-- g) initial capital, in cents -/
  initialCapital : Int
  /-- g) own funds held meet the RGA -/
  ownFundsOk : Bool

/-- Source: DL 27/2023 [anexo] art. 50 n.º 3 (vigor 1900-01-01). The CMVM grants the authorisation only if a) to g) are all
met; the minimum initial capital is 125 000 €. -/
def thirdCountryAuthorised (f : ThirdCountryFacts) : Bool :=
  f.portugalIsReference && f.representativeInPortugal && (f.contactPoint && f.complianceFunction) && f.cooperation &&
  (!f.onGafiList && f.taxAgreement) && !f.supervisionHindered &&
  (decide (12500000 ≤ f.initialCapital) && f.ownFundsOk)

/-- Source: DL 27/2023 [anexo] art. 50 n.ºs 1 e 2 (vigor 1900-01-01). Whether a rule of the RGA binds the third-country
manager. The rules on cross-border marketing of EU OIA in the EU by EU managers never do (`euCrossBorderMarketing`). Any
other rule does, unless it is incompatible with the law of the manager or of the third-country OIA marketed in the EU and
the manager shows that a) compliance with both is impossible, b) that law has an equivalent rule with the same purpose and
the same protection of investors, and c) the manager or the OIA complies with it. -/
def ruleBindsThirdCountry (euCrossBorderMarketing incompatible impossible equivalentRule compliesWithIt : Bool) : Bool :=
  !euCrossBorderMarketing && !(incompatible && impossible && equivalentRule && compliesWithIt)

/-- Disagreements in which the CMVM is concerned. -/
inductive Dispute
  /-- another authority's assessment of a condition of n.º 3 -/
  | condition (letter : Char) (sub : Nat)
  /-- the home authority of an EU OIA does not enter into the cooperation of n.º 3 d) within a reasonable time -/
  | noCooperation
  /-- an authority refuses an exchange of information under that cooperation -/
  | refusedExchange
  /-- the authorisation granted by the authorities of the reference State -/
  | authorisationElsewhere

/-- Source: DL 27/2023 [anexo] art. 50 n.ºs 4 a 6 e 8 (vigor 1900-01-01). Disputes the CMVM may take to the ESMA: the
assessment of n.º 3 a) to d) and e) i), lack of cooperation, refused exchanges (n.º 6 says "alínea d) do n.º 1") and
authorisations granted elsewhere. The conditions e) ii), f) and g) are not among them. -/
def mayReferToESMA : Dispute → Bool
  | .condition l s => l == 'a' || l == 'b' || l == 'c' || l == 'd' || (l == 'e' && s == 1)
  | _ => true

/-- Source: DL 27/2023 [anexo] art. 50 n.º 7 (vigor 1900-01-01). With clear and demonstrable reasons to disagree with the
authorisation granted by the reference State, the CMVM notifies the competent authority (259 n.º 3). It may take its own
measures, after informing that authority, only if the manager goes on acting to the detriment of investors, financial
stability or market integrity (259 n.º 4). -/
def ownMeasures (clearReasons notifiedAuthority stillHarmful informedBefore : Bool) : Bool :=
  clearReasons && notifiedAuthority && stillHarmful && informedBefore

/-- Number of days in which at least one of two ESMA opinions was pending. An interval `(p, q)` runs from the request on
day `p` to the receipt on day `q`. -/
def pendingDays : Option (Nat × Nat) → Option (Nat × Nat) → Nat
  | none, none => 0
  | some (p, q), none => q - p
  | none, some (p, q) => q - p
  | some (p, q), some (p', q') => (q - p) + (q' - p') - (min q q' - max p p')

/-- Source: DL 27/2023 [anexo] art. 51 n.ºs 1 e 2 (vigor 1900-01-01). Last day to notify the decision on the authorisation:
three months from receipt of the complete request, suspended while the ESMA opinions of 49 n.º 1 b) (`reference`) and 52
n.º 1 (`waiver`) are pending. The article attaches no effect to silence. -/
def thirdCountryDecisionDeadline (C : Cal) (received : Date) (reference waiver : Option (Nat × Nat)) : Nat :=
  roll C.opn ((addMonths received 3).toDays + pendingDays reference waiver)

/-- Two opinions requested and received on the same days suspend the period only once. -/
theorem parallel_opinions_count_once (C : Cal) (received : Date) (p q : Nat) :
    thirdCountryDecisionDeadline C received (some (p, q)) (some (p, q)) =
      thirdCountryDecisionDeadline C received (some (p, q)) none := by
  simp [thirdCountryDecisionDeadline, pendingDays]

/-- Source: DL 27/2023 [anexo] art. 51 n.º 3 (vigor 1900-01-01). Grounds of 25 n.º 1 on which the authorisation of a
third-country manager is revoked, besides those of the Código dos Valores Mobiliários 364-A (`cvm364A`): activities not
started within 12 months of notification of the authorisation (plus any extension under 25 n.º 4 is not mentioned in 51),
activities ceased for at least 6 months, or express renunciation. -/
def thirdCountryRevoked (cvm364A started : Bool) (notified today : Date) (ceasedOn : Option Date) (renounced : Bool) :
    Bool :=
  cvm364A || (!started && decide ((addMonths notified 12).toDays < today.toDays)) ||
  (match ceasedOn with | some c => decide ((addMonths c 6).toDays ≤ today.toDays) | none => false) || renounced

/-- Source: DL 27/2023 [anexo] art. 51 n.º 4 (vigor 1900-01-01). Changes to the initial conditions of the authorisation
follow 26 n.ºs 5 and 6: substantial ones are notified beforehand and the CMVM may oppose or restrict them within 15 days of
receiving the notice; the others are communicated within 15 business days of occurring. Result: the last day of the
period, counted from the notice (`substantial`) or from the change. -/
def conditionChangeDeadline (C : Cal) (r : Counting) (substantial : Bool) (event : Nat) : Nat :=
  if substantial then r.lastDay C event 15 else bizEnd C event 15

/-- The two years after the initial authorisation (54 n.º 2 and 55 n.º 1). -/
def inFirstTwoYears (authorised day : Date) : Bool := decide (day.toDays ≤ (addMonths authorised 24).toDays)

/-- Source: DL 27/2023 [anexo] art. 54 n.ºs 1 e 2 (vigor 1900-01-01). The development of the manager's activities does not
affect the choice of Portugal. It must notify the CMVM, before implementing it, of a change of marketing strategy made
within two years of the initial authorisation that leads to another reference State. -/
def mustNotifyStrategy (authorised change : Date) (otherReferenceState : Bool) : Bool :=
  inFirstTwoYears authorised change && otherReferenceState

/-- Source: DL 27/2023 [anexo] art. 54 n.ºs 2 e 3 (vigor 1900-01-01). The notice is regular: sent before the change is
implemented; it names the new reference State; justifies the assessment with the new strategy; and identifies the new
legal representative, established in the new reference State. States are compared by name. -/
def strategyNoticeOk (sent implemented : Nat) (justified : Bool) (newState representativeState : Option String) : Bool :=
  decide (sent < implemented) && justified &&
  match newState, representativeState with
  | some s, some r => s == r && s != "Portugal"
  | _, _ => false

/-- Who receives the CMVM's decision or information. -/
inductive Recipient
  | manager | initialRepresentative | esma | newReferenceAuthority | marketingStates | homeStatesOfOIA
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 54 n.ºs 4, 6 e 8 (vigor 1900-01-01). The CMVM assesses the notice and asks the ESMA for
an opinion; once it has it, it notifies its decision to the manager, the initial representative and the ESMA, and to the
authority of the new reference State if it agrees with the ESMA's assessment. If its final assessment is contrary to the
opinion it also informs, with reasons, the States where the units are marketed and the home States of the OIA, if any. -/
def decisionRecipients (agreesWithESMA : Bool) : List Recipient :=
  [.manager, .initialRepresentative, .esma] ++
  (if agreesWithESMA then [.newReferenceAuthority] else [.marketingStates, .homeStatesOfOIA])

/-- Source: DL 27/2023 [anexo] art. 54 n.º 7 (vigor 1900-01-01). The CMVM supervises the manager under this section until
the day it transmits the copy of the file to the new reference State; from that date its functions cease. -/
def cmvmSupervises (fileTransmitted : Option Nat) (day : Nat) : Bool :=
  match fileTransmitted with
  | some d => decide (day < d)
  | none => true

/-- Facts the CMVM verified about the strategy of a third-country manager authorised in Portugal. -/
structure StrategyFindings where
  /-- a) the strategy presented at authorisation was not carried out -/
  notExecuted : Bool
  /-- b) the information on it did not meet art. 7 of the Código dos Valores Mobiliários -/
  deficientInformation : Bool
  /-- c) 54 n.ºs 2 and 3 were not complied with when the strategy changed -/
  breached54 : Bool

/-- Source: DL 27/2023 [anexo] art. 55 n.º 1 (vigor 1900-01-01). The CMVM requires the manager to indicate the reference
State according to the strategy actually carried out when, within the two years after the authorisation, it has verified
(on `verified`) any of a) to c). The procedure of 54 n.ºs 2 to 8 applies (n.º 4). -/
def cmvmDemands (authorised verified : Date) (f : StrategyFindings) : Bool :=
  inFirstTwoYears authorised verified && (f.notExecuted || f.deficientInformation || f.breached54)

/-- Source: DL 27/2023 [anexo] art. 55 n.º 2 (vigor 1900-01-01). The authorisation is revoked if the manager does not
comply with the CMVM's demand. -/
def revokedForStrategy (demanded complied : Bool) : Bool := demanded && !complied

/-- Source: DL 27/2023 [anexo] art. 55 n.º 3 (vigor 1900-01-01). After those two years the manager may ask the CMVM to
change its reference State because its marketing strategy changed. The procedure of 54 n.ºs 2 to 8 applies (n.º 4). -/
def mayRequestNewState (authorised request : Date) (strategyChanged : Bool) : Bool :=
  !inFirstTwoYears authorised request && strategyChanged

/-- Whatever the facts, nothing verified after the two years supports the demand of 55 n.º 1. -/
theorem late_discovery (authorised verified : Date) (f : StrategyFindings)
    (h : (addMonths authorised 24).toDays < verified.toDays) : cmvmDemands authorised verified f = false := by
  simp [cmvmDemands, inFirstTwoYears]; omega

/-! ## Art. 61 — investment companies -/

/-- Source: DL 27/2023 [anexo] art. 61 n.º 1 (vigor 1900-01-01). The company is self-managed ("autogerida") when it does
not appoint a third party to manage it, and externally managed ("heterogerida") when it does. -/
def selfManaged (thirdPartyAppointed : Bool) : Bool := !thirdPartyAppointed

/-- Source: DL 27/2023 [anexo] art. 61 n.º 4 (vigor 1900-01-01). Minimum initial capital: 50 000 € if externally managed,
300 000 € if self-managed. -/
def companyCapital (thirdPartyAppointed : Bool) : Cents := if selfManaged thirdPartyAppointed then 30000000 else 5000000

/-- Source: DL 27/2023 [anexo] art. 61 n.º 3 (vigor 1900-01-01). Requirements of the investment company at all times:
sociedade anónima, seat and effective central administration in Portugal, and the minimum initial capital fully subscribed
and paid up at the date of constitution. -/
def companyOk (isSA seatInPortugal thirdPartyAppointed paidUpAtConstitution : Bool) (capital : Cents) : Bool :=
  isSA && seatInPortugal && decide (companyCapital thirdPartyAppointed ≤ capital) && paidUpAtConstitution

/-- Procedure for a change of the type of management. -/
inductive ConversionProcedure
  /-- the procedure for replacing the manager -/
  | managerReplacement
  /-- the procedure for constituting a self-managed investment company -/
  | selfManagedConstitution
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 61 n.º 2 (vigor 1900-01-01). A change of the type of management is possible if the
constitutive documents provide for it: becoming self-managed follows the procedure for constituting such a company, and
becoming externally managed that for replacing the manager. -/
def conversion (documentsAllow toSelfManaged : Bool) : Option ConversionProcedure :=
  if documentsAllow then some (if toSelfManaged then .selfManagedConstitution else .managerReplacement) else none

/-! ## Arts. 72 and 135 — replacement of the manager and of the depositary -/

/-- A decision of the CMVM, with the day it was notified. -/
structure Decision where
  notified : Nat
  granted : Bool

/-- The day on which a request received on `received` is authorised when the CMVM has 15 days to notify its decision and
silence counts as authorisation: the day of a timely favourable decision, or the day after the period if there was no
decision in it. -/
def authorisedOn (C : Cal) (r : Counting) (received : Nat) (d : Option Decision) : Option Nat :=
  let last := r.lastDay C received 15
  match d with
  | some x => if x.notified ≤ last then (if x.granted then some x.notified else none) else some (last + 1)
  | none => some (last + 1)

/-- Last day of the month after that of `t`. -/
def endOfNextMonth (t : Date) : Date :=
  let y := if t.m = 12 then t.y + 1 else t.y
  let m := if t.m = 12 then 1 else t.m + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- Source: DL 27/2023 [anexo] art. 72 n.ºs 1 e 5 (vigor 1900-01-01). What replacing the manager needs: in an open
undertaking, authorisation by the CMVM; in a closed OIA, an immediate communication to the CMVM (`false`). -/
def managerReplacementNeedsAuthorisation (openUndertaking : Bool) : Bool := openUndertaking

/-- Source: DL 27/2023 [anexo] art. 72 n.º 1 (vigor 1900-01-01). Conditions for replacing the manager of an open
undertaking: provided for in the constitutive documents, requested by the manager itself, and no harm to the interests of
the participants or to the regular working of the market. -/
def managerReplacementAdmissible (inDocuments requestedByManager harmsParticipants harmsMarket : Bool) : Bool :=
  inDocuments && requestedByManager && !harmsParticipants && !harmsMarket

/-- Source: DL 27/2023 [anexo] art. 72 n.ºs 2 e 3 (vigor 1900-01-01). Day on which the replacement is authorised: the CMVM
has 15 days from receipt of the complete request to notify its decision, and silence is authorisation. -/
def managerReplacementAuthorised (C : Cal) (r : Counting) (complete : Nat) (d : Option Decision) : Option Nat :=
  authorisedOn C r complete d

/-- Source: DL 27/2023 [anexo] art. 72 n.º 4 (vigor 1900-01-01). The replacement takes effect at the end of the month after
the one in which it is authorised, or on another date indicated by the applicant with the express agreement of the
managers and of the depositary. -/
def managerReplacementEffect (authorised : Date) (otherDate : Option Date) (managersAgree depositaryAgrees : Bool) : Date :=
  match otherDate with
  | some x => if managersAgree && depositaryAgrees then x else endOfNextMonth authorised
  | none => endOfNextMonth authorised

/-- Source: DL 27/2023 [anexo] art. 135 n.ºs 1 e 6 (vigor 1900-01-01). What replacing the depositary needs: for an OICVM,
authorisation by the CMVM; for an OIA, open or closed, an immediate communication to the CMVM (`false`). -/
def depositaryReplacementNeedsAuthorisation (ucits : Bool) : Bool := ucits

/-- Who requests the replacement of the depositary. -/
inductive Applicant
  /-- the manager, with (`true`) or without the express agreement of the future depositary -/
  | manager (futureDepositaryAgrees : Bool)
  /-- the depositary in office -/
  | currentDepositary

/-- Source: DL 27/2023 [anexo] art. 135 n.º 2 (vigor 1900-01-01). The manager requests the replacement with the express
agreement of the future depositary; alone, the manager or the depositary in office may do so only in exceptional, duly
reasoned cases. -/
def depositaryRequestAdmissible (a : Applicant) (exceptionalAndReasoned : Bool) : Bool :=
  match a with
  | .manager true => true
  | _ => exceptionalAndReasoned

/-- Source: DL 27/2023 [anexo] art. 135 n.ºs 3 e 4 (vigor 1900-01-01). Day on which the replacement is authorised: 15 days
from receipt of the complete request to notify the decision, and silence is authorisation. -/
def depositaryReplacementAuthorised (C : Cal) (r : Counting) (complete : Nat) (d : Option Decision) : Option Nat :=
  authorisedOn C r complete d

/-- Source: DL 27/2023 [anexo] art. 135 n.º 5 (vigor 1900-01-01). The replacement takes effect at the end of the month after
the one in which it is authorised, or on another date indicated by the applicant with the express agreement of the
entities mentioned in n.º 2 (`allAgree`: manager, future depositary and depositary in office, as applicable). -/
def depositaryReplacementEffect (authorised : Date) (otherDate : Option Date) (allAgree : Bool) : Date :=
  match otherDate with
  | some x => if allAgree then x else endOfNextMonth authorised
  | none => endOfNextMonth authorised

/-- In an open OIA the manager cannot be replaced without authorisation, but the depositary can. -/
theorem open_oia_asymmetry :
    managerReplacementNeedsAuthorisation true = true ∧ depositaryReplacementNeedsAuthorisation false = false := by
  decide

/-- Without an agreed date, the replacement takes effect between 28 and 61 days after it is authorised. -/
theorem effect_delay (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    t.toDays + 28 ≤ (endOfNextMonth t).toDays ∧ (endOfNextMonth t).toDays ≤ t.toDays + 61 := by
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  unfold Date.valid at hv
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    simp at hv; omega
  cases h1 : Date.isLeap y <;> cases h2 : Date.isLeap (y + 1) <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [Date.daysInMonth, endOfNextMonth, Date.toDays, h1, h2] at hv ⊢ <;> omega

/-- Both bounds occur: authorised on 31 January 2027, effective 28 days later; on 1 July 2027, 61 days later. -/
theorem effect_delay_attained :
    (endOfNextMonth ⟨2027, 1, 31⟩).toDays = Date.toDays ⟨2027, 1, 31⟩ + 28 ∧
    (endOfNextMonth ⟨2027, 7, 1⟩).toDays = Date.toDays ⟨2027, 7, 1⟩ + 61 := by decide

/-! ## Art. 74 — fees -/

/-- How the undertaking invested in is linked to the manager of the investing one. -/
structure Link where
  /-- it is managed, directly or by delegation, or marketed by the same manager -/
  sameManager : Bool
  /-- it is so managed or marketed by an entity in a control or group relation with that manager -/
  groupEntity : Bool
  /-- or by an entity linked to it through common management -/
  commonManagement : Bool
  /-- or by an entity linked to it by a direct or indirect capital holding of this size (milli-percent; 0 if none) -/
  holding : Nat

/-- Source: DL 27/2023 [anexo] art. 74 n.º 2 (vigor 1900-01-01). No subscription or redemption fee may be charged when an
undertaking invests in units of another that is managed or marketed by the same manager, by an entity in a control or group
relation with it, or by one linked to it through common management or a holding above 20 %. -/
def entryExitFeesBanned (l : Link) : Bool :=
  l.sameManager || l.groupEntity || l.commonManagement || decide (20000 < l.holding)

/-- Source: DL 27/2023 [anexo] art. 74 n.ºs 1 e 2 (vigor 1900-01-01). A subscription, redemption or transfer fee may be
charged to participants only as the constitutive documents provide; in the operations of n.º 2 (`l`, if the participant is
another undertaking) no subscription or redemption fee may be charged at all. Transfer fees are not covered by the ban. -/
def feeAllowed (inDocuments isTransferFee : Bool) (l : Option Link) : Bool :=
  inDocuments && (isTransferFee || match l with | some x => !entryExitFeesBanned x | none => true)

/-- Source: DL 27/2023 [anexo] art. 74 n.º 3 (vigor 1900-01-01). An undertaking that plans to invest 30 % or more of its
assets (`planned`, milli-percent) in units of another states in its constitutive documents the maximum level of management
fees chargeable to both, and in its annual report the percentage charged to both. -/
def managementFeeDisclosureOk (planned : Nat) (maximumInDocuments percentageInReport : Bool) : Bool :=
  !decide (30000 ≤ planned) || (maximumInDocuments && percentageInReport)

/-! ## Art. 122 — discretionary pension benefits -/

/-- How the employee's relation with the manager ends. -/
inductive Departure | beforeRetirement | atRetirement
  deriving DecidableEq, Repr

/-- Who holds the instruments during the five years. -/
inductive Holder | manager | employee
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 122 n.º 2 (vigor 1900-01-01). Discretionary pension benefits take the form of the
instruments of 120. If the employee leaves before retirement, the manager keeps them for five years; on retirement they
are paid to the employee, who must retain them for five years. Result: the holder and the date the five years end. -/
def pensionBenefit (e : Departure) (date : Date) : Holder × Date :=
  (match e with | .beforeRetirement => .manager | .atRetirement => .employee, addMonths date 60)

/-- Source: DL 27/2023 [anexo] art. 122 (vigor 1900-01-01). The benefits are regular when compatible with the strategy,
objectives, values and long-term interests of the manager and the undertakings (n.º 1, a judgment), granted in the
instruments of 120, and not released before the five years end (n.º 2). -/
def pensionBenefitOk (compatible inInstruments : Bool) (e : Departure) (date : Date) (released : Option Date) : Bool :=
  compatible && inInstruments &&
  match released with
  | some x => decide ((pensionBenefit e date).2.toDays ≤ x.toDays)
  | none => true

/-! ## Art. 130 — depositary -/

/-- Minimum requirements of 130 n.º 2 b) for an investment firm (judgments on the facts). -/
structure FirmRequirements where
  /-- i) instruments in custody can be registered in an account in its books -/
  accounts : Bool
  /-- ii) policies to ensure compliance by itself, its board and its staff -/
  compliancePolicies : Bool
  /-- iii) sound administrative, accounting, internal-control, risk and IT procedures -/
  procedures : Bool
  /-- iv) arrangements against conflicts of interest -/
  conflicts : Bool
  /-- v) adequate records of services, activities and transactions -/
  records : Bool
  /-- vi) continuity and regularity of its functions -/
  continuity : Bool
  /-- vii) board and top managers of good repute and with sufficient knowledge, skills and experience -/
  repute : Bool
  /-- viii) board collectively able to understand the activities and main risks of the depositary -/
  collectiveKnowledge : Bool
  /-- ix) board and top managers act with honesty and integrity -/
  integrity : Bool

def FirmRequirements.all (f : FirmRequirements) : Bool :=
  f.accounts && f.compliancePolicies && f.procedures && f.conflicts && f.records && f.continuity && f.repute &&
  f.collectiveKnowledge && f.integrity

/-- Candidate depositary. -/
inductive Institution
  /-- credit institution, with its own funds in cents -/
  | credit (ownFunds : Cents)
  /-- investment firm: authorised to register and deposit instruments for clients; subject to EU own-funds requirements,
  including for operational risk; the minimum requirements -/
  | firm (authorised ownFundsRules : Bool) (req : FirmRequirements)
  | otherEntity

/-- Source: DL 27/2023 [anexo] art. 130 n.º 2 (vigor 1900-01-01). Who may be a depositary: a) credit institutions with own
funds of at least 5 000 000 €; b) investment firms authorised to register and deposit instruments for clients, subject to
EU own-funds requirements, that meet i) to ix). -/
def mayBeDepositary : Institution → Bool
  | .credit f => decide (500000000 ≤ f)
  | .firm authorised rules req => authorised && rules && req.all
  | .otherEntity => false

/-- Source: DL 27/2023 [anexo] art. 130 n.º 1 (vigor 1900-01-01). All the assets in the portfolio are entrusted to exactly
one depositary, established in Portugal (second component) and eligible under n.º 2. `mandatory` comes from 33 n.º 4
(`depositaryMandatory`); where it is false, having no depositary is also allowed. -/
def depositaryOk (mandatory : Bool) : List (Institution × Bool) → Bool
  | [] => !mandatory
  | [(i, inPortugal)] => mayBeDepositary i && inPortugal
  | _ => false

/-- Source: DL 27/2023 [anexo] art. 130 n.ºs 3 e 4 (vigor 1900-01-01). What the depositary may receive or acquire: it is
paid through a deposit fee, and it may subscribe units of the undertakings for which it acts. -/
inductive DepositaryRight | depositFee | subscribeUnitsOfServedUndertaking

/-! ## Art. 147 — pre-marketing -/

/-- Content of the communication of 147 n.º 1. -/
structure PreMarketingNotice where
  sent : Nat
  /-- in writing, on a durable medium -/
  writtenDurable : Bool
  /-- a) the Member States and periods -/
  statesAndPeriods : Bool
  /-- a) short description of the activities, with the strategies presented -/
  activities : Bool
  /-- b) list of the OIA and autonomous compartments concerned, where applicable -/
  fundList : Bool

/-- Source: DL 27/2023 [anexo] art. 147 n.ºs 1 e 4 (vigor 1900-01-01). The Portuguese manager informs the CMVM at most two
weeks after the start of pre-marketing; no notice is due before it. `fundsApply` = there are OIA or compartments to list.
A period in weeks ends on the same weekday (CC 279 c) and moves past Sundays and holidays. -/
def preMarketingNoticeOk (C : Cal) (start : Nat) (fundsApply : Bool) (n : PreMarketingNotice) : Bool :=
  decide (n.sent ≤ roll (ccOpen C) (start + 14)) && n.writtenDurable && n.statesAndPeriods && n.activities &&
  (!fundsApply || n.fundList)

/-- Role in which the CMVM acts. -/
inductive CmvmRole | home | host
  deriving DecidableEq, Repr

/-- Powers and duties as to pre-marketing information. -/
inductive PreMarketingAct
  /-- forward the information at once to the authority of the State where pre-marketing takes or took place -/
  | forward
  /-- ask the home authority for further information -/
  | askMore
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 147 n.ºs 2 e 3 (vigor 1900-01-01). As home authority the CMVM must forward the
information at once and the host authority may ask for more; n.º 3 gives the CMVM the same position when it is the host. -/
def preMarketingAct : CmvmRole → PreMarketingAct
  | .home => .forward
  | .host => .askMore

/-! ## Art. 149 — EU OICVM marketed in Portugal -/

/-- Languages in which a document may be drawn up. -/
inductive Language | portuguese | english | other (approvedByCMVM : Bool)
  deriving DecidableEq, Repr

/-- Documents of 149. -/
inductive Document
  /-- notification letter (n.º 1 a) -/
  | notificationLetter
  /-- certificate of the home authority (n.º 1 d) -/
  | homeCertificate
  /-- key information document -/
  | keyInformation
  | prospectus
  /-- annual and half-yearly reports and accounts -/
  | reports
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 149 n.ºs 3 e 6 (vigor 1900-01-01). Languages allowed: Portuguese, English or another
approved by the CMVM; for the key information document and its changes, English is not allowed as such. -/
def languageOk (d : Document) : Language → Bool
  | .portuguese => true
  | .english => d != .keyInformation
  | .other ok => ok

/-- What the home authority sends the CMVM under 149 n.º 1. -/
structure UcitsNotification where
  /-- a) notification letter with i) to iv) -/
  letter : Bool
  /-- b) up-to-date constitutive documents, last annual report and later half-yearly reports -/
  annexes : Bool
  /-- c) how the CMVM can access those documents electronically -/
  accessInformation : Bool
  /-- d) certificate that the OICVM meets EU requirements -/
  certificate : Bool

/-- Source: DL 27/2023 [anexo] art. 149 n.º 1 (vigor 1900-01-01). The notification is complete. -/
def ucitsNotificationComplete (n : UcitsNotification) : Bool :=
  n.letter && n.annexes && n.accessInformation && n.certificate

/-- Source: DL 27/2023 [anexo] art. 149 n.º 2 (vigor 1900-01-01). Marketing may start on day `t` from the date the home
authority notified the manager (`toldManager`) that it had sent the CMVM the items of a), b) and d). -/
def ucitsMarketingMayStart (n : UcitsNotification) (toldManager : Option Nat) (t : Nat) : Bool :=
  n.letter && n.annexes && n.certificate && match toldManager with | some d => decide (d ≤ t) | none => false

/-- Marketing may start although the notification is incomplete for lack of the access information of n.º 1 c). -/
theorem start_without_access_information (d : Nat) :
    ucitsNotificationComplete ⟨true, true, false, true⟩ = false ∧
    ucitsMarketingMayStart ⟨true, true, false, true⟩ (some d) d = true := by
  simp [ucitsNotificationComplete, ucitsMarketingMayStart]

/-- Source: DL 27/2023 [anexo] art. 149 n.º 4 (vigor 1900-01-01). Changes: a) to the letter, in writing to the CMVM and to
the home authority at least one month before the change; b) to the documents of n.º 1 b), to the CMVM, saying how to access
them electronically (no period is set). -/
def ucitsChangeOk (toLetter : Bool) (change : Date) (writtenCMVM writtenHome : Option Date) (saysHowToAccess : Bool) : Bool :=
  if toLetter then
    match writtenCMVM, writtenHome with
    | some x, some y => oneMonthNotice x change && oneMonthNotice y change
    | _, _ => false
  else writtenCMVM.isSome && saysHowToAccess

/-- Source: DL 27/2023 [anexo] art. 149 n.º 5 (vigor 1900-01-01). What the home authority communicates to the CMVM on a
change to the letter that makes the OICVM breach its law: its opposition, and immediately the measures taken (which may
include a ban on marketing) if the manager makes the change after it. -/
def ucitsHomeNotices (breachesHomeLaw madeAnyway : Bool) : List HomeNotice :=
  if breachesHomeLaw then .opposition :: (if madeAnyway then [.measures] else []) else []

/-- Where information for investors is published. -/
inductive Website | manager | marketingEntity
  deriving DecidableEq, Repr

/-- Information for investors. -/
inductive InvestorInformation | prospectus | keyInformation | reports | unitValue
  deriving DecidableEq, Repr

/-- Source: DL 27/2023 [anexo] art. 149 n.º 8 (vigor 1900-01-01). Websites on which the information must appear, where the
marketing entity is (`sameEntity`) or is not the manager: a) prospectus and key information document, on the marketing
entity's if it is another entity; b) and c) reports and the value of the units, on both if they are different. Where they
are the same entity, the sites coincide and the general duty of n.º 6 and 99 governs; b) is then read as requiring that one
site. -/
def websites (sameEntity : Bool) : InvestorInformation → List Website
  | .prospectus | .keyInformation => if sameEntity then [] else [.marketingEntity]
  | .reports | .unitValue => if sameEntity then [.manager] else [.manager, .marketingEntity]

/-! ## Opposition before the change -/

/-- In the national calendar, for every communication made from 2026 to 2030, the 15 business days for opposing a change
(37 n.ºs 2 a and 5 a) end at most 26 days later, so before any change notified with one month's (at least 28 days) or 30
days' notice can take effect. -/
theorem opposition_before_effect :
    ∀ k < 1826, oppositionDeadline pt (Date.toDays ⟨2026, 1, 1⟩ + k) ≤ Date.toDays ⟨2026, 1, 1⟩ + k + 26 := by
  decide +kernel

/-! ## Cross-references that lead nowhere -/

/-- Number of numbered paragraphs of the articles involved, in the DRE text (0 = the article is not divided). -/
def paragraphs : Nat → Nat
  | 34 => 2
  | 35 => 8
  | 40 => 0
  | 41 => 2
  | 50 => 8
  | _ => 0

/-- Whether paragraph `n` of article `a` exists and has alínea `l`, for the references at issue (alíneas listed for those
paragraphs only). -/
def hasLetter (a n : Nat) (l : Char) : Bool :=
  match a, n with
  | 34, 1 => l == 'a' || l == 'b'
  | 35, 6 => l == 'a' || l == 'b' || l == 'c'
  | 41, 1 => l == 'a' || l == 'b'
  | 50, 3 => l == 'a' || l == 'b' || l == 'c' || l == 'd' || l == 'e' || l == 'f' || l == 'g'
  | _, _ => false

/-- FINDING. 37 n.º 4 cites 34 n.º 6 a), 44 n.º 3 cites 40 n.º 1 b) and 50 n.º 6 cites 50 n.º 1 d): none exists. The
provisions that fit their content, 35 n.º 6 a), 41 n.º 1 b) and 50 n.º 3 d), do. -/
theorem wrong_cross_references :
    (paragraphs 34 < 6 ∧ paragraphs 40 < 1 ∧ hasLetter 50 1 'd' = false) ∧
    (hasLetter 35 6 'a' = true ∧ hasLetter 41 1 'b' = true ∧ hasLetter 50 3 'd' = true) := by decide

end Law.Acts.DL_27_2023.P001
