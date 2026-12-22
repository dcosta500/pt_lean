import Law.Common

/-!
# Portaria 271-A/2020 (Regulamento do Programa APOIAR) — batch 007

## Articles formalized
All of the annex (`[anexo]`): 1, 5, 6, 7, 8, 10, 11, 12, 13-A, 13-B, 13-C, 13-F, 13-G,
13-K, 13-L, 14.

## Modelling choices and readings
* Money in `Cents`; percentage incentives are kept exact in units of 10⁻⁵ cent (`scaled x r`, rates in
  milli-percent), caps are lifted to the same unit with `toScaled`. The regulation never says how to round.
* The PME definition (art. 2 c), outside the batch), the CAE annexes A/B/C, the councils of art. 11 c), "empresa em
  dificuldade", the AT/e-Fatura checks and the judgement clauses ("motivo justificado", "casos devidamente
  fundamentados") are `Bool` inputs.
* Turnover-drop thresholds: "pelo menos 25 %" is `4·(prev − cur) ≥ prev`; "entre 25 % e 50 %" includes 50 %;
  "superior a 50 %" is strict (same pattern for 40 % in art. 13-C). So the bands neither overlap nor leave gaps
  (`band8_partition`).
* Art. 8 n.os 5-7 / art. 13-G n.os 4-6 ("apoio extraordinário" and "apoio suplementar"): read as an extra amount
  equal to the incentive determined for Q4 2020 (`q4`, an input), multiplied by 2 under the "duplicado" rule and by 2
  again under the calamity supplement (which equals the amount "apurado nos termos do n.º 5"), and capped by the
  "majoração" of the n.º 2 limit. The base incentive stays capped by the n.º 2 / n.º 3 limit. The precedence is
  n.º 7 over n.º 6 over n.º 5, since n.º 7 "altera" the limits of n.os 5 and 6.
* Art. 5 n.º 7: "ou no caso de não se verificar a diminuição da faturação" is read as a second ground for the
  approval to lapse. The other grammatical reading (a second "salvo" exception) would save an applicant whose drop
  was not verified, which is absurd; `lapse_readings_differ` shows the two differ exactly there.
* Art. 5 n.º 4 (selection "considerando o momento de entrada ... até ao limite orçamental"): first come, first served;
  selection stops at the first application that no longer fits (`selectFCFS`). A skip-and-continue reading is
  possible and is not modelled.
* Day counts: art. 5 n.º 5 (20 days) and n.º 7 (30 days) do not say calendar or working days; elapsed days are
  inputs counted by whatever convention applies. Art. 13-L n.º 1 and art. 14 n.º 1 say "dias úteis": inputs are
  working-day counts.

## Theorems
* `maj8_quarter_rule`, `maj8_doubled_rule`, `maj8_rest_calamity_closed`: every art. 8 "majoração" is exactly one quarter
  of the applicable n.º 2/3 limit (the Q4 2020 share), doubled under n.º 6, quadrupled under n.os 6+7, and the
  CAE 59/90 raises of n.º 7 double those of n.º 5 (`maj8_cult_doubled`): the amounts of n.os 5-7 are consistent. Same for art. 13-G (`maj13G_quarter_rule`, `maj13G_doubled_rule`).
* `cap8_cliff_at_50`: one cent more of drop across the 50 % line raises a micro firm's base support by 5 000 €.
* `rendas_global_cap_binds`: the 40 000 € per-company cap of art. 13-C never binds below 4 establishments (band > 40 %)
  or 6 establishments (band 25-40 %).
* `restauracao_uncapped`: art. 12 has no maximum, unlike art. 8.
* `turismo_between_base_and_half`: art. 13-K final support is between 10 % and 50 % of the support paid.
* `fcfs_within_budget`: art. 5 n.º 4 selection never exceeds the budget.

## Findings
* `restauracao_turnover_window_if_annualised` (art. 11 n.º 1 n) with art. 10 b); depends on the
  reading): art. 10 b) admits non-PME firms that «cumprem o critério de ter um volume de negócios
  anual, calculado de acordo com essa definição, não superior a 50 milhões de euros». For firms
  that started after 1 January 2020, art. 11 n.º 1 n) asks for «um volume de negócios médio mensal
  em 2020 não superior a 4,2 milhões de euros», i.e. up to 50,4 M€ in twelve months. First reading:
  both criteria apply together and the annual one is 12 × the monthly average. Then firms with an
  annualised turnover in (50 M€, 50,4 M€] pass art. 11 n) and fail art. 10 b). Second reading: for
  these firms art. 11 n) is the criterion, in place of the annual one («ou, no caso das empresas
  que iniciaram atividade após 1 de janeiro de 2020»), and the monthly figure is 50 M€ / 12,
  rounded. Then the difference disappears. No provision was found that chooses between the two.

## Notes (not findings)
* Art. 5 has no n.º 8 in the DB text (numbering jumps 7 → 9).
* Art. 7 n.º 1 k) and art. 13-B n.º 1 f) cite "n.º 2 do Regulamento (UE) n.º 651/2014" while art. 11 n.º 1 h) cites
  its "artigo 2.º": a citation slip, the meaning (EU definition of undertaking in difficulty) is the same.
* The DB text of art. 13-L ends with the closing quote and a n.º 2 of the amending Portaria (adding annex C): a DB
  artefact, ignored.
* Art. 13-L n.º 1 counts 7 working days from the entry into force of "o presente diploma" (the amending act, whose
  date is not in this article): the start date is a parameter.
* Art. 8 n.º 4 and art. 13-F n.º 1 h) are revoked.

## Left out
The financing sources (art. 1 n.os 1-2), the submission channels, the AD&C authorisation and the
intermediate bodies (art. 5 n.os 1, 6, 9; art. 7 n.os 2-3 etc.), which are procedural with nothing
to decide; the retroactivity clauses are recorded as flags only.
-/

namespace Law.Acts.Portaria_271_A_2020.P007

open Law

/-- Euros to cents. -/
def eur (n : Int) : Cents := n * 100

/-- Lift a cent amount to the exact unit of `scaled` (10⁻⁵ cent). -/
def toScaled (c : Cents) : Int := c * 100000

/-! ## Art. 1 — measures and decision deadline -/

inductive Measure | pt | restauracao | maisSimples | rendas | turismo
  deriving DecidableEq, Repr

/-- Source: Portaria 271-A/2020 [anexo] art. 1 n.º 4 (vigor 2022-12-14). Grant decisions of the managing authority
must be adopted by 30 June 2022, except for 'APOIAR TURISMO'. -/
def decisionInTime (m : Measure) (decision : Date) : Bool :=
  m == .turismo || decide (decision ≤ (⟨2022, 6, 30⟩ : Date))

/-! ## Art. 5 — procedure -/

/-- Source: Portaria 271-A/2020 [anexo] art. 5 n.º 2 (vigor 2022-12-14). Only 'APOIAR.PT' and 'APOIAR RESTAURAÇÃO'
applications of one beneficiary may be submitted together on the same form. -/
def mayApplyJointly (a b : Measure) : Bool :=
  (a == .pt && b == .restauracao) || (a == .restauracao && b == .pt)

/-- Source: Portaria 271-A/2020 [anexo] art. 5 n.º 4 (vigor 2022-12-14). First-come-first-served selection of
eligible applications (in order of entry) up to the notice's budget; stops at the first that does not fit.
'APOIAR TURISMO' follows art. 13-L instead. -/
def selectFCFS : List Cents → Cents → List Cents
  | [], _ => []
  | a :: as, budget => if a ≤ budget then a :: selectFCFS as (budget - a) else []

theorem fcfs_within_budget (l : List Int) (b : Int) (hb : 0 ≤ b) : (selectFCFS l b).sum ≤ b := by
  induction l generalizing b with
  | nil => simpa [selectFCFS] using hb
  | cons a as ih =>
    by_cases h : a ≤ b
    · have := ih (b - a) (by omega)
      simp only [selectFCFS, h, if_true, List.sum_cons]; exact Int.add_le_of_le_sub_left this
    · simp only [selectFCFS, h, if_false, List.sum_nil]; exact hb

/-- Source: Portaria 271-A/2020 [anexo] art. 5 n.º 5 (vigor 2022-12-14). Decision within 20 days of submission,
discounting the time taken by the applicant to answer requests for clarification. -/
def decisionTimely (daysSinceSubmission clarificationDays : Nat) : Bool :=
  daysSinceSubmission - clarificationDays ≤ 20

/-- Source: Portaria 271-A/2020 [anexo] art. 5 n.os 7 e 10 (vigor 2022-12-14). Outside 'APOIAR TURISMO', the approval
lapses if the acceptance term is not confirmed within 30 days of notification (unless for a justified reason not
attributable to the beneficiary and accepted by the AG), or if the e-Fatura check does not confirm the turnover drop.
Applies also to approved applications without confirmed acceptance that have not yet lapsed (n.º 10). -/
def approvalLapses (m : Measure) (daysSinceNotification : Nat) (confirmedWithin30 justifiedDelay dropVerified : Bool) :
    Bool :=
  m != .turismo &&
    ((daysSinceNotification > 30 && !confirmedWithin30 && !justifiedDelay) || !dropVerified)

/-- The rejected grammatical reading of art. 5 n.º 7: the missing drop as a second "salvo" exception. -/
def approvalLapsesAlt (m : Measure) (daysSinceNotification : Nat) (confirmedWithin30 justifiedDelay dropVerified : Bool) :
    Bool :=
  m != .turismo && (daysSinceNotification > 30 && !confirmedWithin30 && !justifiedDelay && dropVerified)

/-- The two readings of art. 5 n.º 7 differ exactly when the drop was not verified. -/
theorem lapse_readings_differ (m : Measure) (n : Nat) (c j d : Bool) :
    approvalLapses m n c j d ≠ approvalLapsesAlt m n c j d ↔ (m ≠ .turismo ∧ d = false) := by
  cases m <;> cases c <;> cases j <;> cases d <;> simp [approvalLapses, approvalLapsesAlt] <;> omega

/-! ## Arts. 6, 10, 13-A — beneficiaries -/

/-- Source: Portaria 271-A/2020 [anexo] art. 6 (vigor 2021-01-16). Beneficiaries of 'APOIAR.PT': PME (art. 2 c),
an input), or firms that are not PME because they employ 250 or more persons and have annual turnover ≤ 50 M€. -/
def beneficiaryPT (isPME : Bool) (employees : Nat) (annualTurnover : Cents) : Bool :=
  isPME || (!isPME && employees ≥ 250 && decide (annualTurnover ≤ eur 50000000))

/-- Source: Portaria 271-A/2020 [anexo] art. 10 (vigor 2021-01-16). Beneficiaries of 'APOIAR RESTAURAÇÃO': same
text as for 'APOIAR.PT'. -/
def beneficiaryRestauracao (isPME : Bool) (employees : Nat) (annualTurnover : Cents) : Bool :=
  beneficiaryPT isPME employees annualTurnover

/-- Source: Portaria 271-A/2020 [anexo] art. 13-A (vigor 1900-01-01). Beneficiaries of 'APOIAR RENDAS': same text as
for 'APOIAR.PT'. -/
def beneficiaryRendas (isPME : Bool) (employees : Nat) (annualTurnover : Cents) : Bool :=
  beneficiaryPT isPME employees annualTurnover

/-! ## Turnover-drop tests shared by arts. 7, 8, 13-B, 13-C, 13-F, 13-G -/

/-- At least 25 % drop from `prev` to `cur` (annual totals, or monthly averages for firms started in 2019). -/
def dropAtLeast25 (prev cur : Cents) : Bool := decide (prev ≤ 4 * (prev - cur))

inductive Band | b25to50 | over50
  deriving DecidableEq, Repr

/-- Band of arts. 8 and 13-G: 25 %-50 % (50 % included) or above 50 %; `none` below 25 %. -/
def band8 (prev cur : Cents) : Option Band :=
  if prev ≤ 4 * (prev - cur) then (if 2 * (prev - cur) ≤ prev then some .b25to50 else some .over50) else none

theorem band8_partition (prev cur : Cents) : (band8 prev cur).isSome = dropAtLeast25 prev cur := by
  unfold band8 dropAtLeast25; split <;> (try split) <;> simp_all

/-! ## Art. 7 — eligibility for 'APOIAR.PT' -/

inductive Size | micro | small | medium | nonPMEb  -- `nonPMEb`: the firms of art. 6 b)
  deriving DecidableEq, Repr

/-- Art. 7 n.º 1 e) / 11 n.º 1 g) / 13-B n.º 1 e): positive equity at 31-12-2019, unless activity began after
1-1-2019 (or, in art. 13-B, the firm is an ENI), or new capital validated by a certified accountant cancels the
negative equity. -/
def equityOk (equity2019 newCapital : Cents) (startedAfter2019_01_01 exempt : Bool) : Bool :=
  decide (0 < equity2019) || startedAfter2019_01_01 || exempt || decide (0 ≤ equity2019 + newCapital)

structure ApplicantPT where
  constituted : Date
  caeInAnnexA : Bool
  active : Bool
  organisedAccounts : Bool
  insolvencyOrRescueAid : Bool
  equity2019 : Cents
  newCapital : Cents
  startedAfter2019_01_01 : Bool
  pmeCertWhenApplicable : Bool
  startedIn2019 : Bool
  /-- 2019 turnover, or for firms started in 2019 the monthly average up to 29-02-2020 (full months). -/
  prevTurnover : Cents
  /-- 2020 turnover, or the 2020 monthly average. -/
  curTurnover : Cents
  accountantDeclaration : Bool
  feeiRepaymentsRegular : Bool
  taxAndSSRegular : Bool
  size : Size
  inDifficulty2019 : Bool
  turnoverDeclaration2019 : Bool

/-- Source: Portaria 271-A/2020 [anexo] art. 7 n.º 1 (vigor 2022-12-14). Cumulative eligibility conditions of
'APOIAR.PT' a) to l); k) only for medium firms and art. 6 b) firms, l) only for art. 6 b) firms. -/
def eligiblePT (a : ApplicantPT) : Bool :=
  decide (a.constituted ≤ (⟨2020, 1, 1⟩ : Date)) && a.caeInAnnexA && a.active && a.organisedAccounts &&
  !a.insolvencyOrRescueAid &&
  equityOk a.equity2019 a.newCapital a.startedAfter2019_01_01 false &&
  a.pmeCertWhenApplicable &&
  dropAtLeast25 a.prevTurnover a.curTurnover && a.accountantDeclaration &&
  a.feeiRepaymentsRegular && a.taxAndSSRegular &&
  (if a.size == .medium || a.size == .nonPMEb then !a.inDifficulty2019 else true) &&
  (if a.size == .nonPMEb then a.turnoverDeclaration2019 else true)

/-! ## Art. 8 — 'APOIAR.PT' support -/

/-- CAE list of art. 8 n.º 3 / art. 13-G n.º 3. -/
def caeN3 (cae : Nat) : Bool := [56302, 56304, 56305, 93210, 93294].contains cae
/-- CAE list of art. 8 n.os 6-7 / art. 13-G n.os 5-6 (restaurants subset). -/
def caeRest (cae : Nat) : Bool := [56302, 56304, 56305].contains cae
/-- CAE divisions 59 and 90 (5-digit code). -/
def caeCult (cae : Nat) : Bool := cae / 1000 == 59 || cae / 1000 == 90

/-- Situation flags for arts. 8 and 13-G, derived from the CAE and the closure / calamity facts. -/
structure Flags where
  /-- n.º 3: main activity closed by legal/administrative order, CAE in the n.º 3 list. -/
  n3 : Bool
  /-- n.º 6: closed, CAE 56302/56304/56305. -/
  n6 : Bool
  /-- n.º 7: affected by the RCM 157/2021 calamity measures, CAE 56302/56304/56305. -/
  n7rest : Bool
  /-- n.º 7: affected, CAE division 59 or 90. -/
  n7cult : Bool

def flagsOf (cae : Nat) (closed calamityAffected : Bool) : Flags :=
  ⟨closed && caeN3 cae, closed && caeRest cae, calamityAffected && caeRest cae, calamityAffected && caeCult cae⟩

/-- Source: Portaria 271-A/2020 [anexo] art. 8 n.os 2 e 3 (vigor 2021-12-24). Maximum base support by size and band;
n.º 3 raises the micro and small limits for firms closed by order with CAE 56302, 56304, 56305, 93210, 93294. -/
def baseCap8 (s : Size) (b : Band) (n3 : Bool) : Cents :=
  match s, b with
  | .micro, .b25to50 => if n3 then eur 55000 else eur 10000
  | .micro, .over50 => if n3 then eur 82500 else eur 15000
  | .small, .b25to50 => if n3 then eur 135000 else eur 55000
  | .small, .over50 => if n3 then eur 202500 else eur 82500
  | _, .b25to50 => eur 135000
  | _, .over50 => eur 202500

/-- Source: Portaria 271-A/2020 [anexo] art. 8 n.os 5, 6 e 7 (vigor 2021-12-24). Raise ("majoração") of the n.º 2
limit for the 2021 extraordinary support (n.º 5), doubled for closed restaurants (n.º 6), and as altered for the
RCM 157/2021 calamity supplement (n.º 7: restaurants, CAE 59 and 90). -/
def maj8 (s : Size) (b : Band) (f : Flags) : Cents :=
  if f.n7rest then
    match s, b with
    | .micro, .b25to50 => eur 55000
    | .micro, .over50 => eur 82500
    | _, .b25to50 => eur 135000
    | _, .over50 => eur 202500
  else if f.n7cult then
    match s, b with
    | .micro, .b25to50 => eur 5000
    | .micro, .over50 => eur 7500
    | .small, .b25to50 => eur 27500
    | .small, .over50 => eur 41250
    | _, .b25to50 => eur 67500
    | _, .over50 => eur 101250
  else if f.n6 then
    match s, b with
    | .micro, .b25to50 => eur 27500
    | .micro, .over50 => eur 41250
    | _, .b25to50 => eur 67500
    | _, .over50 => eur 101250
  else
    match s, b with
    | .micro, .b25to50 => if f.n3 then eur 13750 else eur 2500
    | .micro, .over50 => if f.n3 then eur 20625 else eur 3750
    | .small, .b25to50 => if f.n3 then eur 33750 else eur 13750
    | .small, .over50 => if f.n3 then eur 50625 else eur 20625
    | _, .b25to50 => eur 33750
    | _, .over50 => eur 50625

/-- Multiplier of the Q4 2020 incentive: ×2 if "duplicado" (n.º 6), ×2 again for the calamity supplement (n.º 7). -/
def extraMult (f : Flags) : Int :=
  (if f.n6 then 2 else 1) * (if f.n7rest || f.n7cult then 2 else 1)

/-- Source: Portaria 271-A/2020 [anexo] art. 8 n.os 1, 2, 5, 6 e 7 (vigor 2021-12-24). Non-repayable grant: 20 % of
the turnover drop (as certified under art. 7 n.º 1 h)), capped by the n.º 2/3 limit, plus the extraordinary 2021
support equal to the Q4 2020 incentive (`q4`, times `extraMult`), capped by the raise. In 10⁻⁵ cent. -/
def award8 (s : Size) (b : Band) (f : Flags) (drop q4 : Cents) : Int :=
  min (scaled drop 20000) (toScaled (baseCap8 s b f.n3)) + min (toScaled (extraMult f * q4)) (toScaled (maj8 s b f))

/-- n.º 5: every raise is a quarter of the applicable n.º 2/3 limit. -/
theorem maj8_quarter_rule (s : Size) (b : Band) (n3 : Bool) :
    maj8 s b ⟨n3, false, false, false⟩ = baseCap8 s b n3 / 4 := by
  cases s <;> cases b <;> cases n3 <;> decide

/-- n.º 6: closed restaurants (which are also n.º 3 firms) get twice the quarter. -/
theorem maj8_doubled_rule (s : Size) (b : Band) :
    maj8 s b ⟨true, true, false, false⟩ = 2 * (baseCap8 s b true / 4) := by
  cases s <;> cases b <;> decide

/-- n.os 6 + 7: closed and calamity-affected restaurants get a raise equal to the whole base limit. -/
theorem maj8_rest_calamity_closed (s : Size) (b : Band) :
    maj8 s b ⟨true, true, true, false⟩ = baseCap8 s b true := by
  cases s <;> cases b <;> decide

/-- n.º 7 c)/d): CAE 59/90 firms get twice the n.º 5 raise. -/
theorem maj8_cult_doubled (s : Size) (b : Band) :
    maj8 s b ⟨false, false, false, true⟩ = 2 * maj8 s b ⟨false, false, false, false⟩ := by
  cases s <;> cases b <;> decide

/-- Cliff at 50 %: a micro firm with 2019 turnover 1 000 000 € and a drop of exactly 500 000 € (50 %, band a) gets a
base support of 10 000 €; one cent more of drop (band b) gets 15 000 €. -/
theorem cap8_cliff_at_50 :
    band8 (eur 1000000) (eur 500000) = some .b25to50 ∧
    band8 (eur 1000000) (eur 500000 - 1) = some .over50 ∧
    award8 .micro .b25to50 ⟨false, false, false, false⟩ (eur 500000) 0 = toScaled (eur 10000) ∧
    award8 .micro .over50 ⟨false, false, false, false⟩ (eur 500000 + 1) 0 = toScaled (eur 15000) := by
  decide

/-! ## Art. 11 — eligibility for 'APOIAR RESTAURAÇÃO' -/

structure ApplicantRest where
  constituted : Date
  caeInAnnexB : Bool
  active : Bool
  seatInSuspendedCouncil : Bool
  coveredBySuspension : Bool
  organisedAccounts : Bool
  insolvencyOrRescueAid : Bool
  equity2019 : Cents
  newCapital : Cents
  startedAfter2019_01_01 : Bool
  size : Size
  inDifficulty2019 : Bool
  pmeCertWhenApplicable : Bool
  /-- Average daily turnover on the suspension days. -/
  dailySuspension : Cents
  /-- Average daily weekend turnover 1-1-2020 to 31-10-2020 (or since start, for 2020 firms). -/
  dailyWeekendRef : Cents
  accountantDeclaration : Bool
  feeiRepaymentsRegular : Bool
  taxAndSSRegular : Bool
  startedAfter2020_01_01 : Bool
  turnoverDeclaration2019 : Bool
  monthlyAvgTurnover2020 : Cents

/-- Source: Portaria 271-A/2020 [anexo] art. 11 n.º 1 n) (vigor 2022-12-14). Turnover test for art. 10 b) firms:
2019 declaration, or for firms started after 1-1-2020 a 2020 monthly average ≤ 4,2 M€. -/
def restTurnoverTest (startedAfter2020_01_01 declaration2019 : Bool) (monthlyAvg2020 : Cents) : Bool :=
  if startedAfter2020_01_01 then decide (monthlyAvg2020 ≤ eur 4200000) else declaration2019

/-- Source: Portaria 271-A/2020 [anexo] art. 11 n.º 1 (vigor 2022-12-14). Cumulative conditions a) to n) of
'APOIAR RESTAURAÇÃO'; h) only for medium and art. 10 b) firms, n) only for art. 10 b) firms. -/
def eligibleRest (a : ApplicantRest) : Bool :=
  decide (a.constituted ≤ (⟨2020, 3, 1⟩ : Date)) && a.caeInAnnexB && a.active && a.seatInSuspendedCouncil &&
  a.coveredBySuspension && a.organisedAccounts && !a.insolvencyOrRescueAid &&
  equityOk a.equity2019 a.newCapital a.startedAfter2019_01_01 false &&
  (if a.size == .medium || a.size == .nonPMEb then !a.inDifficulty2019 else true) &&
  a.pmeCertWhenApplicable && decide (a.dailySuspension < a.dailyWeekendRef) && a.accountantDeclaration &&
  a.feeiRepaymentsRegular && a.taxAndSSRegular &&
  (if a.size == .nonPMEb then restTurnoverTest a.startedAfter2020_01_01 a.turnoverDeclaration2019
      a.monthlyAvgTurnover2020 else true)

/-- Finding, if both criteria apply and the monthly average is multiplied by 12: a non-PME
restaurant firm started in 2020 with a monthly average of 4,2 M€ passes art. 11 n) though its
annualised turnover (50,4 M€) exceeds the 50 M€ ceiling of art. 10 b). -/
theorem restauracao_turnover_window_if_annualised :
    restTurnoverTest true false (eur 4200000) = true ∧
    beneficiaryRestauracao false 250 (12 * eur 4200000) = false := by
  decide

/-! ## Art. 12 — 'APOIAR RESTAURAÇÃO' support -/

/-- Source: Portaria 271-A/2020 [anexo] art. 12 (vigor 1900-01-01). Non-repayable grant of 20 % of the turnover drop
determined under art. 11 n.º 1 k); no maximum. In 10⁻⁵ cent. -/
def award12 (drop : Cents) : Int := scaled drop 20000

theorem restauracao_uncapped (M : Int) : ∃ drop : Cents, award12 drop > M := by
  refine ⟨if M < 0 then 0 else M + 1, ?_⟩
  unfold award12 scaled
  split <;> omega

/-! ## Art. 13-B — eligibility for 'APOIAR RENDAS' -/

structure ApplicantRendas where
  constituted : Date
  caeInAnnexA : Bool
  active : Bool
  /-- n.º 1 c): non-residential lease reported on the Portal das Finanças. -/
  hasLease : Bool
  leaseStart : Date
  /-- n.º 4: exploitation or assignment contract of a property for commercial purposes. -/
  hasExploitationContract : Bool
  exploitationStart : Date
  inShoppingCentre : Bool
  noTerminationCause : Bool
  insolvencyOrRescueAid : Bool
  equity2019 : Cents
  newCapital : Cents
  startedAfter2019_01_01 : Bool
  isENI : Bool
  size : Size
  inDifficulty2019 : Bool
  pmeCertWhenApplicable : Bool
  prevTurnover : Cents
  curTurnover : Cents
  feeiRepaymentsRegular : Bool
  taxAndSSRegular : Bool
  turnoverDeclaration2019 : Bool

/-- Source: Portaria 271-A/2020 [anexo] art. 13-B n.os 1, 4 e 5 (vigor 1900-01-01). Conditions of 'APOIAR RENDAS':
a lease (or, alternatively, an exploitation contract outside a shopping centre) started before 13-03-2020 with no
effective termination cause; positive equity (ENI and post-2019 starters exempt); ≥ 25 % turnover drop; f) only
for medium and art. 13-A b) firms, k) only for the latter. -/
def eligibleRendas (a : ApplicantRendas) : Bool :=
  let cutoff : Date := ⟨2020, 3, 13⟩
  let lease := a.hasLease && decide (a.leaseStart < cutoff)
  let expl := a.hasExploitationContract && decide (a.exploitationStart < cutoff) && !a.inShoppingCentre
  decide (a.constituted ≤ (⟨2020, 1, 1⟩ : Date)) && a.caeInAnnexA && a.active &&
  (lease || expl) && a.noTerminationCause && !a.insolvencyOrRescueAid &&
  equityOk a.equity2019 a.newCapital a.startedAfter2019_01_01 a.isENI &&
  (if a.size == .medium || a.size == .nonPMEb then !a.inDifficulty2019 else true) &&
  a.pmeCertWhenApplicable && dropAtLeast25 a.prevTurnover a.curTurnover &&
  a.feeiRepaymentsRegular && a.taxAndSSRegular &&
  (if a.size == .nonPMEb then a.turnoverDeclaration2019 else true)

/-! ## Art. 13-C — 'APOIAR RENDAS' support -/

inductive RentBand | b25to40 | over40
  deriving DecidableEq, Repr

/-- Band of art. 13-C n.º 2: 25 %-40 % (40 % included) or above 40 %. -/
def rentBand (prev cur : Cents) : Option RentBand :=
  if prev ≤ 4 * (prev - cur) then (if 5 * (prev - cur) ≤ 2 * prev then some .b25to40 else some .over40) else none

/-- Source: Portaria 271-A/2020 [anexo] art. 13-C n.º 2 (vigor 1900-01-01). Monthly support per establishment:
30 % of the reference rent up to 1 200 € (drop 25-40 %), or 50 % up to 2 000 € (drop > 40 %). In 10⁻⁵ cent. -/
def monthlyRentSupport (b : RentBand) (referenceRent : Cents) : Int :=
  match b with
  | .b25to40 => min (scaled referenceRent 30000) (toScaled (eur 1200))
  | .over40 => min (scaled referenceRent 50000) (toScaled (eur 2000))

/-- Source: Portaria 271-A/2020 [anexo] art. 13-C n.os 2, 3 e 4 (vigor 1900-01-01). Six months of support for each
establishment (reference rent in force on 1-12-2020), the total capped at 40 000 € per company. In 10⁻⁵ cent. -/
def rendasTotal (b : RentBand) (referenceRents : List Cents) : Int :=
  min ((referenceRents.map (fun r => 6 * monthlyRentSupport b r)).sum) (toScaled (eur 40000))

/-- Most a single establishment can get before the global cap. -/
theorem rendas_establishment_max (b : RentBand) (r : Cents) :
    6 * monthlyRentSupport b r ≤ toScaled (eur (match b with | .b25to40 => 7200 | .over40 => 12000)) := by
  cases b <;> simp only [monthlyRentSupport, toScaled, eur] <;> omega

/-- The 40 000 € cap first binds with 4 establishments at maximum support in band > 40 % and with 6 in band 25-40 %. -/
theorem rendas_global_cap_binds :
    6 * 3 * monthlyRentSupport .over40 (eur 4000) < toScaled (eur 40000) ∧
    6 * 4 * monthlyRentSupport .over40 (eur 4000) > toScaled (eur 40000) ∧
    6 * 5 * monthlyRentSupport .b25to40 (eur 4000) < toScaled (eur 40000) ∧
    6 * 6 * monthlyRentSupport .b25to40 (eur 4000) > toScaled (eur 40000) := by
  decide

/-! ## Art. 13-F — eligibility for 'APOIAR + SIMPLES' -/

structure ApplicantSimples where
  activityDeclared : Date
  caeInAnnexA : Bool
  active : Bool
  pmeCertificate : Bool
  prevTurnover : Cents
  curTurnover : Cents
  dropDeclaration : Bool
  feeiRepaymentsRegular : Bool
  taxAndSSRegular : Bool

/-- Source: Portaria 271-A/2020 [anexo] art. 13-F n.º 1 (vigor 1900-01-01). Conditions of 'APOIAR + SIMPLES': start
or restart of activity declared to the AT by 1-1-2020, CAE in annex A, PME certificate (always required here),
≥ 25 % drop, declaration of the drop, FEEI repayments and tax/SS regular (h) revoked). -/
def eligibleSimples (a : ApplicantSimples) : Bool :=
  decide (a.activityDeclared ≤ (⟨2020, 1, 1⟩ : Date)) && a.caeInAnnexA && a.active && a.pmeCertificate &&
  dropAtLeast25 a.prevTurnover a.curTurnover && a.dropDeclaration && a.feeiRepaymentsRegular && a.taxAndSSRegular

/-! ## Art. 13-G — 'APOIAR + SIMPLES' support -/

/-- Source: Portaria 271-A/2020 [anexo] art. 13-G n.os 2 e 3 (vigor 1900-01-01). Base limit per firm: 4 000 € /
6 000 €, raised to 10 000 € / 15 000 € for firms closed by order with CAE 56302, 56304, 56305, 93210, 93294. -/
def baseCap13G (b : Band) (n3 : Bool) : Cents :=
  match b with
  | .b25to50 => if n3 then eur 10000 else eur 4000
  | .over50 => if n3 then eur 15000 else eur 6000

/-- Source: Portaria 271-A/2020 [anexo] art. 13-G n.os 4, 5 e 6 (vigor 1900-01-01). Raise of the limit for the 2021
extraordinary support (n.º 4), doubled for closed restaurants (n.º 5), altered for the calamity supplement (n.º 6). -/
def maj13G (b : Band) (f : Flags) : Cents :=
  if f.n7rest then (match b with | .b25to50 => eur 10000 | .over50 => eur 15000)
  else if f.n7cult then (match b with | .b25to50 => eur 2000 | .over50 => eur 3000)
  else if f.n6 then (match b with | .b25to50 => eur 5000 | .over50 => eur 7500)
  else match b with
    | .b25to50 => if f.n3 then eur 2500 else eur 1000
    | .over50 => if f.n3 then eur 3750 else eur 1500

/-- Source: Portaria 271-A/2020 [anexo] art. 13-G n.os 1, 2, 4, 5 e 6 (vigor 1900-01-01). Non-repayable grant: 20 %
of the declared drop capped by the base limit, plus the Q4 2020 incentive (times `extraMult`) capped by the raise.
In 10⁻⁵ cent. -/
def award13G (b : Band) (f : Flags) (drop q4 : Cents) : Int :=
  min (scaled drop 20000) (toScaled (baseCap13G b f.n3)) + min (toScaled (extraMult f * q4)) (toScaled (maj13G b f))

theorem maj13G_quarter_rule (b : Band) (n3 : Bool) :
    maj13G b ⟨n3, false, false, false⟩ = baseCap13G b n3 / 4 := by
  cases b <;> cases n3 <;> decide

theorem maj13G_doubled_rule (b : Band) :
    maj13G b ⟨true, true, false, false⟩ = 2 * (baseCap13G b true / 4) ∧
    maj13G b ⟨true, true, true, false⟩ = baseCap13G b true ∧
    maj13G b ⟨false, false, false, true⟩ = 2 * maj13G b ⟨false, false, false, false⟩ := by
  cases b <;> decide

/-! ## Art. 13-K — 'APOIAR TURISMO' support -/

/-- Source: Portaria 271-A/2020 [anexo] art. 13-K n.os 1, 2 e 3 (vigor 1900-01-01). Non-repayable grant of 10 % of
the support finally paid under 'APOIAR.PT', '+ SIMPLES' and 'RESTAURAÇÃO', plus the firm's proportional share of
any uncommitted budget (`share`, in 10⁻⁵ cent), capped at 50 % of that paid support. In 10⁻⁵ cent. -/
def awardTurismo (paid : Cents) (share : Int) : Int :=
  min (scaled paid 10000 + share) (scaled paid 50000)

/-- Proportional share of the leftover (n.º 3): leftover × own initial support / sum of initial supports. -/
def turismoShare (leftover ownInitial totalInitial : Int) : Int :=
  if totalInitial = 0 then 0 else leftover * ownInitial / totalInitial

theorem turismo_between_base_and_half (paid : Cents) (share : Int) (hp : 0 ≤ paid) (hs : 0 ≤ share) :
    scaled paid 10000 ≤ awardTurismo paid share ∧ awardTurismo paid share ≤ scaled paid 50000 := by
  unfold awardTurismo scaled
  unfold Cents at *
  constructor <;> omega

/-! ## Art. 13-L — 'APOIAR TURISMO' request -/

/-- Source: Portaria 271-A/2020 [anexo] art. 13-L n.os 1 e 4 (vigor 1900-01-01). One request per firm, within 7
working days of the entry into force of the amending act, unless extended by the tourism minister (`extendedTo`). -/
def turismoRequestTimely (requestsByFirm workingDaysElapsed : Nat) (extendedTo : Option Nat) : Bool :=
  requestsByFirm == 1 && workingDaysElapsed ≤ (extendedTo.getD 7).max 7

/-- Source: Portaria 271-A/2020 [anexo] art. 13-L n.os 2, 3, 5 e 6 (vigor 1900-01-01). Turismo de Portugal pays only
after a confirmed request (IBAN, declarations on art. 13-J n.º 1 c) and f), acceptance of art. 14), its decision and
the de minimis validation with the AD&C. -/
def turismoPayable (ibanConfirmed declaredCF acceptedArt14 decided deMinimisValidated : Bool) : Bool :=
  ibanConfirmed && declaredCF && acceptedArt14 && decided && deMinimisValidated

/-- Source: Portaria 271-A/2020 [anexo] art. 13-L n.os 7 e 8 (vigor 1900-01-01). Recovery may follow a breach of art.
14 or an irregularity (e.g. false statements); if not paid voluntarily in time it may be enforced by tax execution. -/
def turismoRecovery (breachArt14 irregularity : Bool) (paidVoluntarily : Bool) : Option Bool :=
  if breachArt14 || irregularity then some (!paidVoluntarily) else none

/-! ## Art. 14 — obligations -/

/-- Source: Portaria 271-A/2020 [anexo] art. 14 n.º 1 (vigor 2021-12-24). Restricted period: from submission to 60
working days after the final payment request (or the final payment, for measures without one).
`wdAfterFinal = none` while that event has not happened. -/
def inRestrictedPeriod (submission t : Date) (wdAfterFinal : Option Nat) : Bool :=
  decide (submission ≤ t) && (match wdAfterFinal with | none => true | some n => n ≤ 60)

inductive Dismissal | collective | jobExtinction | inadaptation | other
  deriving DecidableEq, Repr

/-- Source: Portaria 271-A/2020 [anexo] art. 14 n.º 1 (vigor 2021-12-24). Breach: in the restricted period,
distributing profits/dividends, starting or carrying out a collective, job-extinction or inadaptation dismissal,
or ceasing activity. Other terminations are not caught. -/
def breachArt14 (inPeriod distributes ceases : Bool) (dismissals : List Dismissal) : Bool :=
  inPeriod && (distributes || ceases || dismissals.any (fun d => d != .other))

/-- Source: Portaria 271-A/2020 [anexo] art. 14 n.º 2 (vigor 2021-12-24). 'APOIAR RENDAS': keep, for two years after
final payment, proof of rents paid to landlords in the first half of 2021 at least equal to the support. -/
def rendasProofOk (yearsSinceFinalPayment : Nat) (rentsPaid1H2021 support : Cents) (keptProof : Bool) : Bool :=
  yearsSinceFinalPayment ≥ 2 || (keptProof && decide (support ≤ rentsPaid1H2021))

end Law.Acts.Portaria_271_A_2020.P007
