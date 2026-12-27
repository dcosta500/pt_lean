import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 142/1973 (Estatuto do Montepio dos Servidores do Estado), batch 007

## Articles formalized (all in the body, `corpo`)
art. 8 (retroaction), 12 (cancellation), 14 (quota and rounding), 16 (contribution statement), 17 (payment of the
statement), 19 (direct payment, late-payment sanctions), 22 (restitution of quotas), 24 (debt from retroaction:
base, instalments, default choice, heirs), 26 (qualifying period), 29 (completion of a deficient request), 30
(start, end and payment of the survivor's pension, provisional pension, overpayment recovery), 31 (rounding of
pensions and deductions; stamp duty exemption), 35 (prescription), 41 (ex-spouse, unmarried partner), 42
(first-degree descendants), 48 (marriage subsidy), 61 (retroaction under DL 24046), 62 (conversion of earlier
inscription time).

## Modelling choices and readings
* Money is in centavos of escudo (`Nat`): 1$00 = 100, $50 = 50, 25$00 = 2500, 250$00 = 25000. The escudo amounts
  are kept as in the text; their euro conversion is outside the act.
* Rounding "por defeito, se a fracção for inferior a $50, e por excesso, se igual ou superior" (art. 14 n.º 3,
  art. 31 n.º 1) is half-up to whole escudos, `roundHalfUp`.
* Periods in years/months are counted with `addMonths` (same day; last day of the month if it does not exist);
  an act on the last day of the period is in time.
* A fixed date or a period for an act whose last day is a Sunday or holiday passes to the next
  working day (Código Civil, art. 279 e), `passaFim`): arts. 16 n.º 2, 17 n.os 1 and 3, 19 n.os 2
  and 4, 24 n.º 7, 29 n.º 2, 30 n.os 1, 8 and 9, 41 n.º 3 and 48 n.º 3. The act sets no counting
  rule; other reading for the periods that run inside the procedure before the Caixa or the
  Montepio (arts. 24 n.º 7 and 29 n.º 2): working days. The "quinze dias" of arts. 29 n.º 2 and
  30 n.º 9 are counted as 15 days; other reading: two weeks (art. 279 d). The prescriptions of
  arts. 22 and 35 pass too (arts. 279 e) and 296); other reading: a prescription is a duration, and
  its end does not pass.
* Art. 16 n.º 3: the statement becomes definitive on the day of confirmation, or on the 6th of the following month.
  Art. 17 n.º 3: "até ao dia 15 do mês em que aquela seja emitida" is read as the month in which the definitive
  statement is emitted; `art17_early_confirmation_reading` shows that, if "emitida" meant the day of the
  service's confirmation (n.º 3 of art. 16), a confirmation after the 15th of the month of the provisional
  statement would give a payment deadline earlier than the statement itself. The model therefore reads the
  emission month as the month after the provisional statement (when the Caixa publishes the totals, art. 17 n.º 1).
* Art. 19 n.º 3 b): the DB text contains two alíneas b): «com juros compostos à taxa de 4% ao ano» and «com
  acréscimo de juros à taxa de 4% ao ano». Both are encoded (`interestCompound`, `interestSimple`);
  `art19_two_texts_differ` shows they give different amounts. The second (simple interest) is presumably the
  amended text; the DB does not say which is in force.
* Art. 24 n.º 6: "Nos casos do n.º 3 não poderá, todavia, o número de prestações ser superior a noventa e seis"
  is read as a cap of 96 instalments for the pension case of n.º 3 (instead of 60). The maximum admissible number
  of instalments also respects the 250$00 minimum per instalment (a parameter, n.º 11).
* Art. 30 n.º 1: the 12 months are counted from the date of death ("a partir da mesma data").
* Art. 42 n.º 1: "Dos 18 aos 25 anos" and "Até aos 27 anos" are read on completed years of age (eligible while the
  age in completed years is ≤ 25, resp. ≤ 27).
* Art. 62 n.º 2: the conversion is done in days with a 30-day month (the text says "meses e dias" without fixing
  the length of a month); interest at 4% a year is simple, on a 365-day year.
* Facts left to judgment or proof (enrolment, proof of the union, impossibility to receive) are `Bool` inputs.

## Findings
* `art30_n4_dead_under_n1` (art. 30 n.ºs 1 and 4): n.º 1 makes the pension "devida desde o dia 1 do
  mês seguinte àquele em que se verificar o óbito", while n.º 4 still regulates "a parte que for
  devida relativamente aos dias decorridos desde a data do óbito até ao fim do mês em que este tiver
  ocorrido". Under n.º 1 nothing is due for those days, so n.º 4 never applies to a positive amount.
  Its wording ("na parte que for devida") is conditional and does not presuppose such an amount at
  each death. The two numbers already stood together in the wording of DL 191-B/1979.
  `deathMonthAccrualN4` (pro rata) is an assumption of this module: n.º 4 gives no formula.
* `art41_vs_art30_readings_differ`: depends on the reading. Art. 41 n.º 3 (wording in force since
  2010-09-04) makes the pension of the partner in união de facto due from the month after the death
  «quando requerida pelo membro sobrevivo nos seis meses posteriores»; art. 30 n.º 1 (since
  2019-08-18) gives the same start «quando pedida no prazo de 12 meses contados a partir da mesma
  data».
  - art. 41 n.º 3 remains as a special rule: a partner who applies 9 months after the death loses
    the arrears that any other heir would get. It is a difference of regime, which the legislator
    may have wanted, and not a contradiction;
  - art. 30 n.º 1, the later rule, governs everyone: the partner also has 12 months, and art. 41
    n.º 3 has no effect of its own. No difference.

## Left out
Art. 16 n.º 2 (user code and password), art. 17 n.º 1 b) and n.º 2 (payment channels), art. 19 n.º 4 means of
notification, art. 22 n.º 2 (who receives: by habilitation), art. 24 n.ºs 8, 9 (form of payment; reference to
art. 19), art. 30 n.ºs 5 to 7, 10, 12, 13 (payee designation, bank transfer, rectification, proof of life),
art. 41 n.º 2 (proof under Lei 7/2001), art. 42 n.ºs 2, 3 (proof by data interconnection), art. 48 n.º 2 (amount
in DL 197/77, a parameter).
-/

namespace Law.Acts.DL_142_1973.P007

open Law
open Law.Prazos (passaFim)

/-- Centavos of escudo. -/
abbrev Centavos := Nat

/-! ### Date helpers -/

/-- Add `k` calendar months; the day is clamped to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- First day of the month after the month of `t`. -/
def firstOfNextMonth (t : Date) : Date := addMonths ⟨t.y, t.m, 1⟩ 1

/-- Last day of the month of `t`. -/
def lastOfMonth (t : Date) : Date := ⟨t.y, t.m, Date.daysInMonth t.y t.m⟩

/-! ### Art. 8 — retroaction -/

/-- Source: DL 142/1973 [corpo] art. 8 n.º 2 (vigor 1979-07-01). Retroaction counts all the time already counted for retirement, up to 36 years (in months). -/
def retroactionMonths (countedForRetirementMonths : Nat) : Nat :=
  min countedForRetirementMonths (36 * 12)

/-- How a retroaction request was made. -/
structure RetroRequest where
  /-- the retroaction is indispensable for the inscription itself (n.º 3) -/
  indispensableForInscription : Bool
  /-- it was made in the art. 5 inscription request itself -/
  madeInArt5Request : Bool

/-- Source: DL 142/1973 [corpo] art. 8 n.º 3 (vigor 1979-07-01). A retroaction request may be made at any time, except when indispensable for the inscription: then only in the art. 5 request. -/
def retroRequestTimely (r : RetroRequest) : Bool :=
  !r.indispensableForInscription || r.madeInArt5Request

/-- Source: DL 142/1973 [corpo] art. 8 n.ºs 1, 4 (vigor 1979-07-01). Retroaction months: optional (n.º 1) for art. 4/5 contributors, compulsory for the pension time when inscribed as a pensioner under art. 5 n.º 2 (n.º 4). `none` = no retroaction. -/
def retroactionApplied (inscribedAsPensionerArt5n2 requested : Bool)
    (countedForRetirementMonths pensionTimeMonths : Nat) : Option Nat :=
  if inscribedAsPensionerArt5n2 then some pensionTimeMonths
  else if requested then some (retroactionMonths countedForRetirementMonths)
  else none

/-- Art. 8 n.º 2: retroaction never exceeds 36 years. -/
theorem retroaction_le_36y (n : Nat) : retroactionMonths n ≤ 432 := Nat.min_le_right _ _

/-! ### Art. 12 and 26 — qualifying period -/

/-- Source: DL 142/1973 [corpo] art. 26 n.º 1 (vigor 1979-07-01). Minimum inscription for the survivor's pension: five complete years (60 months). -/
def qualifyingMonths : Nat := 60

/-- Source: DL 142/1973 [corpo] art. 12 (vigor 1979-07-01). The inscription of a contributor who retired without completing the five years of art. 26 n.º 1 is cancelled. -/
def inscriptionCancelled (retired : Bool) (inscriptionMonths : Nat) : Bool :=
  retired && decide (inscriptionMonths < qualifyingMonths)

/-- Facts at the contributor's death relevant to art. 26. -/
structure DeathFacts where
  montepioMonths : Nat
  /-- compulsory inscription in social-security schemes granting survivor's pensions (n.º 3) -/
  socialSecurityMonths : Nat
  suspended : Bool
  /-- under suspension: the deceased kept the right to a retirement pension (n.º 2) -/
  keptRetirementRight : Bool
  /-- art. 28 n.º 3: extraordinary retirement pension -/
  extraordinaryPension : Bool
  /-- art. 25 n.º 1: heirs regularised inscription/retroaction/counting -/
  heirsRegularisedArt25 : Bool

/-- Source: DL 142/1973 [corpo] art. 26 n.ºs 1 to 3 (vigor 1979-07-01). Right of heirs to a survivor's pension: five complete years counting compulsory social-security time; suspended inscription qualifies iff the retirement right was kept; reserved cases of art. 25 n.º 1 and 28 n.º 3. -/
def pensionRight (f : DeathFacts) : Bool :=
  if f.suspended then f.keptRetirementRight
  else decide (qualifyingMonths ≤ f.montepioMonths + f.socialSecurityMonths)
    || f.extraordinaryPension || f.heirsRegularisedArt25

/-! ### Art. 14 and 31 — quota and rounding -/

/-- `num / den` rounded half-up to a natural number (`den > 0`). -/
def roundHalfUp (num den : Nat) : Nat := (2 * num + den) / (2 * den)

/-- Source: DL 142/1973 [corpo] art. 31 n.º 1 (vigor 1979-07-01). Pension amounts and deductions are rounded to whole escudos, down below $50, up from $50. Result in centavos. -/
def roundEscudos (c : Centavos) : Centavos := roundHalfUp c 100 * 100

/-- Source: DL 142/1973 [corpo] art. 14 n.ºs 1 to 3 (vigor 1900-01-01). Monthly quota: 1% of the CGA-relevant remuneration (actual or hypothetical, n.º 2), rounded half-up to whole escudos. Result in centavos. -/
def monthlyQuota (remuneration : Centavos) : Centavos := roundHalfUp remuneration 10000 * 100

/-- Source: DL 142/1973 [corpo] art. 31 n.º 2 (vigor 1979-07-01). Montepio pensions are exempt from stamp duty: the duty due on them is zero. -/
def stampDutyOnPension (_pension : Centavos) : Centavos := 0

/-- Rounding moves an amount by at most $50. -/
theorem roundEscudos_close (c : Nat) :
    roundEscudos c ≤ c + 50 ∧ c ≤ roundEscudos c + 50 := by
  show (2 * c + 100) / (2 * 100) * 100 ≤ c + 50 ∧ c ≤ (2 * c + 100) / (2 * 100) * 100 + 50
  omega

/-- The half-escudo cliff: 1$49 rounds to 1$00, 1$50 to 2$00. -/
example : roundEscudos 149 = 100 ∧ roundEscudos 150 = 200 := by decide

/-! ### Art. 16 and 17 — contribution statement -/

/-- Source: DL 142/1973 [corpo] art. 16 n.º 1 (vigor 2012-02-14). The provisional statement for month (y, m) is made available on the 19th. -/
def provisionalDate (y m : Nat) : Date := ⟨y, m, 19⟩

/-- Source: DL 142/1973 [corpo] art. 16 n.º 2 (vigor 2012-02-14). The service may amend and confirm until the 6th of the following month. -/
def confirmDeadline (y m : Nat) : Date := passaFim (addMonths ⟨y, m, 6⟩ 1)

/-- 6 September 2026 is a Sunday. -/
example : confirmDeadline 2026 8 = ⟨2026, 9, 7⟩ := by decide +kernel

/-- Source: DL 142/1973 [corpo] art. 16 n.º 3 (vigor 2012-02-14). The statement becomes definitive on the day of the service's confirmation, or on the last day available if it does not act (a late confirmation does not postpone it). -/
def definitiveDate (y m : Nat) (confirmedOn : Option Date) : Date :=
  match confirmedOn with
  | some c => if c ≤ confirmDeadline y m then c else confirmDeadline y m
  | none => confirmDeadline y m

/-- Source: DL 142/1973 [corpo] art. 17 n.º 1 (vigor 2012-02-14). The Caixa publishes the amounts due by the 7th of each month (here: of the month after the provisional statement). -/
def publicationDeadline (y m : Nat) : Date := passaFim (addMonths ⟨y, m, 7⟩ 1)

/-- 7 June 2026 is a Sunday. -/
example : publicationDeadline 2026 5 = ⟨2026, 6, 8⟩ := by decide +kernel

/-- Source: DL 142/1973 [corpo] art. 17 n.º 3 (vigor 2012-02-14). Services pay the definitive statement by the 15th of the month in which it is emitted (read: the month after the provisional statement). -/
def paymentDeadline (y m : Nat) : Date := passaFim (addMonths ⟨y, m, 15⟩ 1)

/-- 15 November 2026 is a Sunday. -/
example : paymentDeadline 2026 10 = ⟨2026, 11, 16⟩ := by decide +kernel

/-- The definitive date never exceeds the confirmation deadline. -/
theorem definitive_le_deadline (y m : Nat) (c : Option Date) :
    definitiveDate y m c ≤ confirmDeadline y m := by
  unfold definitiveDate
  cases c with
  | none => exact Nat.le_refl _
  | some c =>
    simp only
    split
    · assumption
    · exact Nat.le_refl _

/-- The cycle for December 2025: provisional 19 Dec, definitive by 6 Jan, totals by 7 Jan, payment by 15 Jan. -/
example : confirmDeadline 2025 12 = ⟨2026, 1, 6⟩ ∧ publicationDeadline 2025 12 = ⟨2026, 1, 7⟩ ∧
    paymentDeadline 2025 12 = ⟨2026, 1, 15⟩ := by decide +kernel

/-- If "emitida" meant the day of confirmation, a service confirming on 20 March would have to pay by 15 March,
before the statement exists. -/
theorem art17_early_confirmation_reading :
    let c : Date := ⟨2026, 3, 20⟩
    definitiveDate 2026 3 (some c) = c ∧ passaFim ⟨c.y, c.m, 15⟩ < c := by decide +kernel

/-! ### Art. 19 — direct payment and late payment -/

/-- Source: DL 142/1973 [corpo] art. 19 n.º 2 (vigor 1979-07-01). A directly paid quota is due by the last day of the month it refers to. -/
def directPaymentDeadline (y m : Nat) : Date := passaFim (lastOfMonth ⟨y, m, 1⟩)

/-- 31 May 2026 is a Sunday. -/
example : directPaymentDeadline 2026 5 = ⟨2026, 6, 1⟩ := by decide +kernel

/-- Source: DL 142/1973 [corpo] art. 19 n.º 3 b) (vigor 1979-07-01). Arrears with simple interest at 4% a year, for `days` of delay (365-day year), rounded down. -/
def interestSimple (arrears : Centavos) (days : Nat) : Centavos := arrears * 4 * days / 36500

/-- Source: DL 142/1973 [corpo] art. 19 n.º 3 b) (vigor 1979-07-01). Variant text in the DB: compound interest at 4% a year, over whole years. -/
def interestCompound (arrears : Centavos) (years : Nat) : Centavos :=
  arrears * 104 ^ years / 100 ^ years - arrears

/-- Outcome of a late direct payment. -/
structure LateOutcome where
  interestDue : Bool
  /-- art. 19 n.º 3 a): the period of default is deducted from inscription time -/
  timeDeducted : Bool
  deriving DecidableEq, Repr

/-- Source: DL 142/1973 [corpo] art. 19 n.ºs 1, 3, 4 (vigor 1979-07-01). After a deliberation of the board, a late direct payer owes interest; the period of default is deducted only if, once notified, he does not pay the whole debt plus interest within 30 days. -/
def lateOutcome (late boardDeliberated : Bool) (notifiedOn : Option Date) (paidInFullOn : Option Date) :
    LateOutcome :=
  if late && boardDeliberated then
    { interestDue := true,
      timeDeducted :=
        match notifiedOn with
        | none => false
        | some n => match paidInFullOn with
          | none => true
          | some p => decide (passaFim (Date.addDays n 30) < p) }
  else { interestDue := false, timeDeducted := false }

/-- Thirty days from 16 October 2026 end on Sunday, 15 November. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (fun p =>
    (lateOutcome true true (some ⟨2026, 10, 16⟩) (some p)).timeDeducted) = [false, true] := by
  decide +kernel

/-- No time deduction without notification (art. 19 n.º 4). -/
theorem no_deduction_without_notice (l b : Bool) (p : Option Date) :
    (lateOutcome l b none p).timeDeducted = false := by
  unfold lateOutcome; cases l <;> cases b <;> rfl

/-- The two alíneas b) in the DB give different amounts: 100$00 two years late, 8$00 vs 8$16. -/
theorem art19_two_texts_differ :
    interestSimple 10000 730 = 800 ∧ interestCompound 10000 2 = 816 := by decide

/-! ### Art. 22 — restitution of quotas -/

/-- Source: DL 142/1973 [corpo] art. 22 n.ºs 1, 3 (vigor 1979-07-01). Restitution: undue quotas in full (a); all quotas less 10% if the contributor dies before the qualifying period (b); amounts below 25$00 are not restituted. -/
def restitution (undueQuotas : Centavos) (diedBeforeQualifying : Bool) (allQuotasPaid : Centavos) : Centavos :=
  let total := undueQuotas + (if diedBeforeQualifying then allQuotasPaid * 90 / 100 else 0)
  if total < 2500 then 0 else total

/-- Source: DL 142/1973 [corpo] art. 22 n.º 3 (vigor 1979-07-01). A shortfall below 25$00 found in the pension procedure is not claimed from the contributor. -/
def shortfallClaimable (shortfall : Centavos) : Centavos := if shortfall < 2500 then 0 else shortfall

/-- Source: DL 142/1973 [corpo] art. 22 n.ºs 4, 5 (vigor 1979-07-01). The right to restitution
prescribes 3 years after knowledge, and the right to collect an authorised one 1 year after the
decision is communicated; both ends are passed from a Sunday or holiday. -/
def restitutionRightAlive (knowledge request : Date) : Bool :=
  request ≤ passaFim (addMonths knowledge 36)

/-- Source: DL 142/1973 [corpo] art. 22 n.º 5 (vigor 1979-07-01). Collection of an authorised
restitution within 1 year of the communication, the end passed from a Sunday or holiday. -/
def restitutionCollectable (communication collection : Date) : Bool :=
  collection ≤ passaFim (addMonths communication 12)

/-- Art. 22 n.º 1 b): the deduction never takes more than 10%. -/
theorem restitution_keeps_90 (q : Nat) (h : 2500 ≤ q * 90 / 100) :
    restitution 0 true q = q * 90 / 100 := by
  show (if 0 + q * 90 / 100 < 2500 then 0 else 0 + q * 90 / 100) = q * 90 / 100
  rw [if_neg (by omega)]; omega

/-! ### Art. 24 and 61 — debt from retroaction and counting -/

/-- Which remuneration grounds the debt (n.ºs 1 to 4). -/
inductive DebtCase
  | art9Counting     -- n.º 1: remuneration used by the CGA for that time
  | art8Retroaction  -- n.º 2: art. 48 EA remuneration of the current post
  | art8n4Pensioner  -- n.º 3: gross pension at the date of the request
  deriving DecidableEq, Repr

/-- Source: DL 142/1973 [corpo] art. 24 n.ºs 1 to 5 (vigor 1985-06-30). Debt without interest: months × 1% quota on the remuneration of the case (hypothetical CGA remuneration for non-subscribers, n.º 4), less quotas transferred to the Montepio under art. 23 n.º 2. -/
def retroDebt (_c : DebtCase) (remuneration : Centavos) (months : Nat) (transferred : Centavos) : Centavos :=
  months * monthlyQuota remuneration - transferred

/-- Source: DL 142/1973 [corpo] art. 24 n.º 6 (vigor 1985-06-30). Maximum number of instalments: 60, or 96 in the case of n.º 3. -/
def instalmentCap (c : DebtCase) : Nat := if c = .art8n4Pensioner then 96 else 60

/-- Source: DL 142/1973 [corpo] art. 24 n.ºs 6, 11 (vigor 1985-06-30). A plan of `n` instalments is lawful iff 1 ≤ n ≤ cap and each instalment is at least the minimum (250$00 unless changed by order). -/
def planValid (c : DebtCase) (minInstalment debt n : Nat) : Bool :=
  decide (1 ≤ n) && decide (n ≤ instalmentCap c) && (n == 1 || decide (n * minInstalment ≤ debt))

/-- Source: DL 142/1973 [corpo] art. 24 n.º 6 (vigor 1985-06-30). The 250$00 minimum instalment (default value of the parameter). -/
def defaultMinInstalment : Centavos := 25000

/-- Source: DL 142/1973 [corpo] art. 24 n.º 7 (vigor 1985-06-30). The declaration is made within
30 days of the dispatch of the notice. -/
def declarationTimely (dispatch declared : Date) : Bool :=
  decide (declared ≤ passaFim (dispatch.addDays 30))

example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (declarationTimely ⟨2026, 10, 16⟩) =
    [true, false] := by
  decide +kernel

/-- Source: DL 142/1973 [corpo] art. 24 n.ºs 6, 7 (vigor 1985-06-30). Number of instalments:
`declared` is the choice made in time (`declarationTimely`); otherwise the maximum admissible. -/
def instalmentsChosen (c : DebtCase) (minInstalment debt : Nat) (declared : Option Nat) : Nat :=
  match declared with
  | some n => n
  | none => max 1 (min (instalmentCap c) (if minInstalment = 0 then instalmentCap c else debt / minInstalment))

/-- Source: DL 142/1973 [corpo] art. 24 n.º 10 (vigor 1985-06-30). Debt unpaid at death: heirs pay it from the survivor's pension in the instalments still missing. -/
def heirsRemainingInstalments (chosen paid : Nat) : Nat := chosen - paid

/-- Source: DL 142/1973 [corpo] art. 61 n.ºs 1, 3, 4 (vigor 1991-09-22). DL 24046 contributors: retroaction up to 36 years; quotas already paid are imputed to the debt; an excess is cancelled unless it can be set against future quotas. Returns (debt still due, credit kept for future quotas). -/
def art61Settlement (debt quotasPaid : Centavos) (canOffsetFuture : Bool) : Centavos × Centavos :=
  (debt - quotasPaid, if canOffsetFuture then quotasPaid - debt else 0)

/-- Source: DL 142/1973 [corpo] art. 61 n.ºs 1, 2 (vigor 1991-09-22). Retroaction months for DL 24046 contributors (Montepio time plus other retirement time), capped at 36 years; requestable at any time. -/
def art61RetroMonths (montepioMonths otherMonths : Nat) : Nat := min (montepioMonths + otherMonths) 432

/-- The default choice is always a lawful plan (when the debt reaches the minimum, or is paid at once). -/
theorem default_plan_valid (c : DebtCase) (debt : Nat) :
    planValid c defaultMinInstalment debt (instalmentsChosen c defaultMinInstalment debt none) = true := by
  unfold planValid instalmentsChosen instalmentCap defaultMinInstalment
  cases c <;> simp <;> omega

/-- The 96-instalment cap is only reachable in the pension case. -/
theorem cap96_only_pension (c : DebtCase) : 60 < instalmentCap c ↔ c = .art8n4Pensioner := by
  cases c <;> decide

/-! ### Art. 29, 30, 35, 41, 42, 48 — pension procedure -/

/-- Source: DL 142/1973 [corpo] art. 29 n.º 2 (vigor 1979-07-01). A deficient request lapses unless completed within the period fixed, which may not be under 15 days; `none` = the period fixed is unlawful. -/
def deficientRequestOutcome (periodDays : Nat) (notified : Date) (completedOn : Option Date) : Option Bool :=
  if periodDays < 15 then none
  else some (match completedOn with
    | some c => decide (c ≤ passaFim (Date.addDays notified periodDays))
    | none => false)

/-- Fifteen days from 31 October 2026 end on Sunday, 15 November. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map
    (fun c => deficientRequestOutcome 15 ⟨2026, 10, 31⟩ (some c)) = [some true, some false] := by
  decide +kernel

/-- Source: DL 142/1973 [corpo] art. 30 n.º 1 (vigor 2019-08-18). Start of the survivor's pension: 1st of the month after death if requested within 12 months of death; otherwise 1st of the month after the request. -/
def pensionStart (death request : Date) : Date :=
  if request ≤ passaFim (addMonths death 12) then firstOfNextMonth death
  else firstOfNextMonth request

/-- 15 November 2020 is a Sunday. -/
example : [⟨2020, 11, 16⟩, ⟨2020, 11, 17⟩].map (pensionStart ⟨2019, 11, 15⟩) =
    [⟨2019, 12, 1⟩, ⟨2020, 12, 1⟩] := by
  decide +kernel

/-- Source: DL 142/1973 [corpo] art. 30 n.º 2 (vigor 2019-08-18). The pension is due until the last day of the month the pensioner status ends. -/
def pensionEnd (statusEnds : Date) : Date := lastOfMonth statusEnds

/-- Source: DL 142/1973 [corpo] art. 30 n.º 1 (vigor 2019-08-18). Pension owed for the days of the month of death under n.º 1: nothing (the pension starts on the 1st of the following month). -/
def deathMonthAccrualN1 (_pension : Centavos) (_death : Date) : Centavos := 0

/-- Source: DL 142/1973 [corpo] art. 30 n.ºs 3, 4 (vigor 2019-08-18). The part for the days from death to the end of that month, paid on the 1st of the next month with that month's full pension (pro rata on the days after the death day). -/
def deathMonthAccrualN4 (pension : Centavos) (death : Date) : Centavos :=
  pension * (Date.daysInMonth death.y death.m - death.d) / Date.daysInMonth death.y death.m

/-- Source: DL 142/1973 [corpo] art. 30 n.º 8 (vigor 2019-08-18). Death of a pensioner: provisional pension of half the retirement pension, paid within 60 days of death. Returns (amount, deadline). -/
def provisionalOnPensionerDeath (retirementPension : Centavos) (death : Date) : Centavos × Date :=
  (retirementPension / 2, passaFim (Date.addDays death 60))

/-- Sixty days from 16 September 2026 end on Sunday, 15 November. -/
example : (provisionalOnPensionerDeath 1000 ⟨2026, 9, 16⟩).2 = ⟨2026, 11, 16⟩ := by
  decide +kernel

/-- Source: DL 142/1973 [corpo] art. 30 n.º 9 (vigor 2019-08-18). Death of an active CGA subscriber: the service sends the biographical note within 15 days; payment within 60 days of the moment both request and note are at the Montepio. Returns (note deadline, payment deadline). -/
def provisionalOnActiveDeath (death request noteReceived : Date) : Date × Date :=
  let both := if request ≤ noteReceived then noteReceived else request
  (passaFim (Date.addDays death 15), passaFim (Date.addDays both 60))

/-- 15 November 2026 and 17 January 2027 are Sundays. -/
example : provisionalOnActiveDeath ⟨2026, 10, 31⟩ ⟨2026, 11, 18⟩ ⟨2026, 11, 18⟩ =
    (⟨2026, 11, 16⟩, ⟨2027, 1, 18⟩) := by
  decide +kernel

/-- Source: DL 142/1973 [corpo] art. 30 n.º 11 (vigor 2019-08-18). Monthly recovery of an overpayment: the rest of the debt, at most 10% of each pension. -/
def overpaymentDeduction (pension remainingDebt : Centavos) : Centavos := min remainingDebt (pension / 10)

/-- Source: DL 142/1973 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Each monthly pension prescribes
one year after it falls due, the end passed from a Sunday or holiday. -/
def instalmentPrescribed (due now : Date) : Bool := passaFim (addMonths due 12) < now

/-- Source: DL 142/1973 [corpo] art. 35 n.ºs 2, 3 (vigor 1900-01-01). The unitary right prescribes
after 3 consecutive years without collection, counted from the first uncollected pension, the end
passed from a Sunday or holiday; monthly processing does not interrupt it. -/
def unitaryRightPrescribed (firstUncollectedDue : Date) (collectedSince : Bool) (_processedMonthly : Bool)
    (now : Date) : Bool :=
  !collectedSince && passaFim (addMonths firstUncollectedDue 36) < now

/-- Sunday, 8 March 2026, ends the periods of arts. 22 and 35 that start on 8 March 2023 or 2025:
Monday the 9th is still within them. -/
example :
    [9, 10].map (fun d => restitutionRightAlive ⟨2023, 3, 8⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [9, 10].map (fun d => restitutionCollectable ⟨2025, 3, 8⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [9, 10].map (fun d => instalmentPrescribed ⟨2025, 3, 8⟩ ⟨2026, 3, d⟩) = [false, true] ∧
    [9, 10].map (fun d => unitaryRightPrescribed ⟨2023, 3, 8⟩ false true ⟨2026, 3, d⟩) =
      [false, true] := by
  decide +kernel

/-- Source: DL 142/1973 [corpo] art. 41 n.º 1 (vigor 2010-09-04). A divorced or judicially separated person is an heir only with a judicially fixed or approved maintenance right at the death. -/
def exSpouseHeir (maintenanceJudiciallyFixed : Bool) : Bool := maintenanceJudiciallyFixed

/-- Source: DL 142/1973 [corpo] art. 41 n.ºs 2, 3 (vigor 2010-09-04). Unmarried partner: pension conditional on proof of the union; read as a special rule, it runs from the month after death if requested within 6 months, else from the month after the request. -/
def partnerPensionStart (unionProved : Bool) (death request : Date) : Option Date :=
  if !unionProved then none
  else if request ≤ passaFim (addMonths death 6) then some (firstOfNextMonth death)
  else some (firstOfNextMonth request)

/-- 15 November 2026 is a Sunday. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (partnerPensionStart true ⟨2026, 5, 15⟩) =
    [some ⟨2026, 6, 1⟩, some ⟨2026, 12, 1⟩] := by
  decide +kernel

/-- Education level for art. 42. -/
inductive Study
  | none
  | secondaryOrHigher  -- secundário, pós-secundário não superior, superior
  | postgraduate       -- pós-graduação, mestrado, doutoramento, or required traineeship
  deriving DecidableEq, Repr

/-- Source: DL 142/1973 [corpo] art. 42 n.º 1 (vigor 2019-08-18). First-degree descendants: under 18; 18 to 25 if enrolled in secondary or higher education; up to 27 in postgraduate studies; any age if disabled and receiving family benefits or the social inclusion benefit. -/
def descendantEligible (age : Nat) (s : Study) (disabledWithBenefit : Bool) : Bool :=
  decide (age < 18) || disabledWithBenefit ||
  (match s with
   | .none => false
   | .secondaryOrHigher => decide (age ≤ 25)
   | .postgraduate => decide (age ≤ 27))

/-- Source: DL 142/1973 [corpo] art. 48 n.ºs 1 to 3 (vigor 1979-07-01). Marriage subsidy: descendants, widowed or divorced persons who lose the pension by marriage and are not covered by DL 197/77; lump sum equal to that act's benefit (parameter); requested within 6 months of the marriage. -/
def marriageSubsidy (lostPensionByMarriage coveredByDL197_77 : Bool) (marriage request : Date)
    (dl197Amount : Centavos) : Centavos :=
  if lostPensionByMarriage && !coveredByDL197_77 && request ≤ passaFim (addMonths marriage 6) then
    dl197Amount
  else 0

example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (marriageSubsidy true false ⟨2026, 5, 15⟩ · 10000) =
    [10000, 0] := by
  decide +kernel

/-! ### Art. 62 — conversion of earlier time -/

/-- Source: DL 142/1973 [corpo] art. 62 n.ºs 1, 2 (vigor 1991-09-22). Without retroaction, earlier inscription time is converted: quotas due plus simple 4% interest, divided by the monthly quota of art. 24 n.ºs 2 to 4, in days (30-day month), capped at 36 years and at the service actually rendered. -/
def convertedDays (quotasDue interestDays monthlyQuotaArt24 serviceDays : Nat) : Nat :=
  let value := quotasDue + interestSimple quotasDue interestDays
  let raw := if monthlyQuotaArt24 = 0 then 0 else value * 30 / monthlyQuotaArt24
  min raw (min (36 * 12 * 30) serviceDays)

/-- Source: DL 142/1973 [corpo] art. 62 n.º 3 (vigor 1991-09-22). Value in excess of the conversion limits is cancelled unless it can be set against future quotas; returns the credit kept. -/
def conversionExcessKept (value valueOfLimit : Centavos) (canOffsetFuture : Bool) : Centavos :=
  if canOffsetFuture then value - valueOfLimit else 0

/-! ### Theorems on the pension procedure -/

/-- Cliff of art. 30 n.º 1: one day later than 12 months after death costs a year of arrears. -/
theorem art30_12_month_cliff :
    pensionStart ⟨2025, 1, 10⟩ ⟨2026, 1, 10⟩ = ⟨2025, 2, 1⟩ ∧
    pensionStart ⟨2025, 1, 10⟩ ⟨2026, 1, 11⟩ = ⟨2026, 2, 1⟩ := by decide

/-- Finding: n.º 1 owes nothing for the days after death in the death month, so n.º 4 has no amount
to apply to. The positive amount is the pro rata assumed by `deathMonthAccrualN4`; the text of n.º 4
is conditional ("na parte que for devida"). -/
theorem art30_n4_dead_under_n1 (p : Centavos) (d : Date) (hp : 31 ≤ p) (hd : d.d < Date.daysInMonth d.y d.m)
    (hm : Date.daysInMonth d.y d.m ≤ 31) :
    deathMonthAccrualN1 p d = 0 ∧ 0 < deathMonthAccrualN4 p d := by
  refine ⟨rfl, ?_⟩
  unfold deathMonthAccrualN4
  apply Nat.div_pos
  · have h1 : 1 ≤ Date.daysInMonth d.y d.m - d.d := by omega
    calc Date.daysInMonth d.y d.m ≤ 31 := hm
      _ ≤ p := hp
      _ = p * 1 := (Nat.mul_one p).symm
      _ ≤ p * (Date.daysInMonth d.y d.m - d.d) := Nat.mul_le_mul_left _ h1
  · omega

/-- Finding that depends on the reading: for a death on 10 January and a partner who applies on 10
October, the pension starts on 1 November if art. 41 n.º 3 is a special rule, and on 1 February,
like any other heir, if art. 30 n.º 1 governs. -/
theorem art41_vs_art30_readings_differ :
    partnerPensionStart true ⟨2025, 1, 10⟩ ⟨2025, 10, 10⟩ = some ⟨2025, 11, 1⟩ ∧
    pensionStart ⟨2025, 1, 10⟩ ⟨2025, 10, 10⟩ = ⟨2025, 2, 1⟩ := by decide

/-- Overpayment recovery never takes more than 10% of a pension. -/
theorem overpayment_le_tenth (p r : Centavos) : overpaymentDeduction p r ≤ p / 10 := Nat.min_le_right _ _

/-- Monthly processing has no effect on the unitary prescription (art. 35 n.º 3). -/
theorem processing_irrelevant (f : Date) (c : Bool) (n : Date) :
    unitaryRightPrescribed f c true n = unitaryRightPrescribed f c false n := rfl

/-- A 26-year-old in a master's programme keeps the pension; one in a bachelor's degree does not. -/
example : descendantEligible 26 .postgraduate false = true ∧
    descendantEligible 26 .secondaryOrHigher false = false := by decide

/-- Conversion never exceeds 36 years. -/
theorem converted_le_36y (q i m s : Nat) : convertedDays q i m s ≤ 12960 := by
  unfold convertedDays; simp only; omega

end Law.Acts.DL_142_1973.P007
