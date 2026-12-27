import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL 96/2014 — concession of the multimunicipal urban-waste systems (privately held concessionaires)

## Articles formalized
DL 96/2014 [decreto] art. 5 (municipalities and the concessionaire: delivery duty, diversion payment, invoices,
prescription, tariff effects, cessation by despacho), 9 (adaptation of concessions in force: 90-day deadline, effects,
5 % caução, activities kept, contract term for Base L), 11 (transitional tariff regime, first regulatory period, 2 %
deduction of the balance).
[anexo] Base I (o: large producers, 1100 litres/day), IV (50-year maximum, term at 31 December), XVIII (regulatory
period of 3 to 5 years, prior hearing), XXII (acts needing authorization, 250 000 € threshold, tacit authorization in
120 days), XXVI (projeto base above 1 000 000 €), XXVII (Conselho Consultivo: majority of present, meetings, 1/3 of
users), XXVIII (60 + 60 days, tacit approval), XXX (monthly invoices, 60 days, 2-year prescription), XLII (sanctions
0,1 %–20 %, annual cap 20 %, 30 days then caução), XLIII (sequestro, one-year limit, resolution rights), XLVIII
(rebalancing cases and 2 % threshold), L (resgate: 2/3 of the term, one-year notice, indemnity, six months to deposit,
set-off), LII (end of term: option, 18 months / 6 months, transfer to the State, 90 days, value), LIII (10 %
retention), LIV (release of caução and retention).

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`). Day periods are nominal (start + n days with
  `Date.addDays`); month/year periods use `Law.Prazos.addMonths` (CC 279 c)). The DL fixes no counting rule.
* Payments (art. 5 n.º 7, Base XXX n.º 2, Base XLII n.º 9, Base L n.º 9, Base LII n.º 4): the last
  day passes from a Sunday or holiday to the next working day (Código Civil, arts. 279 e) and 296,
  `fimDoPrazo`, `passaFim`). The other day periods are given as the nominal day.
* Publication year 2014 (DR n.º 120/2014, Série I de 2014-06-25, as shown in the DB header).
* Art. 5 n.º 8 and Base XXX n.º 3: the end of the two years of prescription passes from a Sunday or
  holiday (Código Civil arts. 279 e) and 296). The other reading: a prescription is a duration, and
  its end does not pass.
* Art. 5 n.º 3: the diversion payment is tariff × diverted quantity × (1 + surcharge), all in exact units of 10⁻⁵
  cent; the surcharge percentage set by the regulator per regulatory period is a parameter.
* Art. 11 n.ºs 4–5: deduction = min(balance, amount needed to bring the variation to 2 %), only when the estimated
  variation exceeds 2 % and the balance is positive. N.º 4 says "pode ser deduzido", n.º 5 "deve ser realizada";
  we follow n.º 5 (mandatory once triggered).
* Base IV: two readings of "último ano da concessão" for a contract of exactly 50 years (`termA`, `termB`).
* Base XLVIII n.º 2: "na medida em que o impacto … exceda 2 %" read as (A) whole impact once above 2 % or (B) only the
  excess; `reequilibrio_leituras_diferem`.
* Base L n.º 1: the 2/3 of the contract term is checked at the date the resgate takes effect; for concessions adapted
  under art. 9, the term runs from the effects of the modification (art. 9 n.º 7).
* Base L n.º 6: the indemnity is kept exact in thirds of a cent (`indemnityThirds`), since a) is an average of three
  years and the text gives no rounding. Base LIII / LIV percentages are rounded down to the cent and the remainder goes
  to the last instalment, so the instalments always add up.
* Judgment criteria (interesse público, gravidade, "razões ponderosas", fault) are `Bool` inputs.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* Base XXVI n.º 1 vs Base XXII n.º 1 c) (as amended by Lei 75-B/2020 art. 429, in force 2021-01-01
  per the DB note): Base XXVI speaks of the new infrastructure «incluídas no plano de investimentos
  aprovado pela entidade reguladora do setor», but since 2021 it is the concedente that has to
  «Aprovar o plano de investimentos das concessionárias, ouvidas a autoridade nacional de resíduos e
  a entidade reguladora do setor». The approver named in Base XXVI is out of date in any reading,
  and only this is claimed. That new infrastructure above 1 000 000 € needs no authorization of the
  projeto base is not (`novas_infraestruturas_leitura_literal` shows where the letter would lead):
  Base XXII n.º 2 h) still submits to authorization «O projeto base relativo a investimentos em
  infraestruturas, nos termos da base XXVI».

## Notes (not findings)
* Art. 5 n.º 10 lifts only "a necessidade de articulação prevista no n.º 1"; read literally the delivery duty of n.º 2
  and the diversion payment of n.º 3 survive the despacho (`despacho_literal_mantem_pagamento`). Base XLVIII n.º 1 b)
  grants rebalancing for that despacho, which suggests the duty is meant to lapse; purposive reading `duePurposive`.
* Art. 5 n.ºs 7–8 and Base XXX n.ºs 2–3 state the same invoice/prescription regime (`faturacao_coincide`).
* Art. 9 n.º 1 + art. 11 n.º 1: a privatization effective late in 2015 allows a timely modification in 2016, outside
  art. 11 n.º 1; art. 11 n.º 2 then gives no first regulatory period for it (`modificacao_tempestiva_fora_art11`).
  The consequence of missing the 90-day deadline is not stated.
* Base XLII n.º 6 refers to the period "fixado na notificação referida no número seguinte", but the notification is in
  n.º 5 and n.º 7 sets the period; Base XLIII n.º 3 sends to "n.os 7 e 8 da base anterior" for the cure process (n.º 7
  sets the period, n.º 8 the written communication). Slips that change no rule.
* Base XLII: one maximal sanction (20 %) exhausts the annual cap (`sancao_maxima_esgota_teto`); n.º 3 measures the
  turnover of the previous year, n.º 4 does not say which year. The cap (20 %) exceeds the art. 9 n.º 3 caução (5 %).
* Base LII n.º 2 "no prazo de 18 meses antes do termo": if read as "within the last 18 months", a late notice gives a
  six-month reply window that runs past the term, while n.º 4 requires payment by the term (`opcao_tardia_ultrapassa`).
* Base XXVII n.º 2: no quorum is stated, only "maioria dos membros presentes".

## Left out
Base I definitions other than o) (classificatory, no threshold); art. 5 n.ºs 1, 4, 6, art. 9 n.ºs 4, 5, 8, art. 11
n.ºs 3, 6, 8, Base XVIII n.ºs 2–3, Base XXII n.ºs 1, 3, Base XLII n.ºs 8, 10, 11, Base L n.ºs 2–5, 7, 8, Base LII
n.ºs 1, 6–9, 11 (qualitative or by reference); the commercial interest rate is a parameter.
-/

namespace Law.Acts.DL_96_2014.P007

open Law
open Law.Prazos (mesesAntes passaFim fimDoPrazo)

/-- Calendar months, CC 279 c) style (from `Law.Prazos`). -/
abbrev addMonths := Law.Prazos.addMonths
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Publication year of DL 96/2014 (DR n.º 120/2014, Série I de 2014-06-25). -/
def pubYear : Nat := 2014

/-! ## Art. 5 — municipalities and the concessionaire -/

/-- Source: DL 96/2014 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Payment for waste diverted from the system:
tariff (cents per unit) × diverted quantity (determined by the regulator) × (1 + surcharge), in 10⁻⁵ cent. Due only
if the municipality breached the n.º 2 delivery duty and the quantity was "comprovadamente determinada". -/
def diversionPayment (breach determined : Bool) (tariff : Cents) (qty : Nat) (surcharge : Rate) : Int :=
  if breach && determined then tariff * qty * (100000 + surcharge) else 0

/-- Source: DL 96/2014 [decreto] art. 5 n.º 10 (vigor 1900-01-01). The articulation of n.º 1 is required unless a
despacho of the environment minister recognizes "razões ponderosas de interesse público". -/
def articulationRequired (despacho : Bool) : Bool := !despacho

/-- Source: DL 96/2014 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Literal reading: the delivery duty is not touched
by the n.º 10 despacho, so the n.º 3 payment is still due on diversion. -/
def dueLiteral (_despacho : Bool) (diverted determined : Bool) (tariff : Cents) (qty : Nat) (s : Rate) : Int :=
  diversionPayment diverted determined tariff qty s

/-- Purposive reading of art. 5 n.ºs 2 and 10: the despacho also lifts the delivery duty. -/
def duePurposive (despacho : Bool) (diverted determined : Bool) (tariff : Cents) (qty : Nat) (s : Rate) : Int :=
  diversionPayment (diverted && articulationRequired despacho) determined tariff qty s

theorem despacho_literal_mantem_pagamento :
    dueLiteral true true true 1000 10 5000 ≠ duePurposive true true true 1000 10 5000 := by decide

theorem diversionPayment_mono_surcharge (b d : Bool) (t : Cents) (q : Nat) (s s' : Rate)
    (ht : 0 ≤ t) (hs : s ≤ s') : diversionPayment b d t q s ≤ diversionPayment b d t q s' := by
  unfold diversionPayment
  split
  · have hq : (0 : Int) ≤ t * q := Int.mul_nonneg ht (Int.natCast_nonneg q)
    exact Int.mul_le_mul_of_nonneg_left (Int.add_le_add_left hs _) hq
  · exact Int.le_refl 0

/-- Source: DL 96/2014 [decreto] art. 5 n.º 5 (vigor 1900-01-01). A modification of the concession contract extends
the delivery-and-reception contract so that its term coincides with the term of the concession. -/
def deliveryContractEnd (concessionModified : Bool) (currentEnd concessionEnd : Date) : Date :=
  if concessionModified then concessionEnd else currentEnd

/-- Source: DL 96/2014 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Monthly invoices, payment within
60 days, the end passed from a Sunday or holiday. -/
def art5PaymentDue (issue : Date) : Date := fimDoPrazo issue 60

/-- The 60 days from 7 January 2026 end on Sunday, 8 March, and pass to Monday the 9th. -/
example : art5PaymentDue ⟨2026, 1, 7⟩ = ⟨2026, 3, 9⟩ := by decide +kernel

/-- Source: DL 96/2014 [decreto] art. 5 n.º 8 (vigor 1900-01-01). Debts in arrears bear commercial interest
(rate is a parameter) and prescribe two years after the invoice is issued; the end passes from a
Sunday or holiday. -/
def art5Prescription (issue : Date) : Date := passaFim (addYears issue 2)

/-- The two years end on Sunday, 8 March 2026, and pass to Monday the 9th. -/
example : art5Prescription ⟨2024, 3, 8⟩ = ⟨2026, 3, 9⟩ := by decide +kernel

/-- Source: DL 96/2014 [decreto] art. 5 n.º 9 (vigor 1900-01-01). Tariffs take effect on the first day of the
financial year they relate to, whatever the approval date. -/
def tariffEffect (year : Nat) (_approval : Date) : Date := ⟨year, 1, 1⟩

theorem tarifa_retroage (y : Nat) (a : Date) (h : a.y = y) (hm : 1 ≤ a.m) (hd : 1 ≤ a.d) :
    tariffEffect y a ≤ a := by
  show (⟨y, 1, 1⟩ : Date).key ≤ a.key
  unfold Date.key; subst h; simp only []; omega

/-! ## Art. 9 — adaptation of concessions in force -/

/-- Source: DL 96/2014 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Concessions in force when the DL starts, whose
managing entity becomes exclusively or majority privately held, must be modified within 90 days of the date the
sale takes effect. -/
def adaptationRequired (inForce majorityPrivate : Bool) : Bool := inForce && majorityPrivate
def adaptationDeadline (saleEffect : Date) : Date := saleEffect.addDays 90

/-- Source: DL 96/2014 [decreto] art. 9 n.º 2 (vigor 1900-01-01). The modification takes effect the day after its
signature. -/
def modificationEffect (signature : Date) : Date := signature.addDays 1

/-- Source: DL 96/2014 [decreto] art. 9 n.º 3 (vigor 1900-01-01). The modification may be signed only after proof of a
caução of 5 % of the concessionaire's turnover in the year before signature. -/
def cauçãoRate : Rate := 5000
def maySign (caucao turnoverPrevYear : Cents) : Bool := caucao * 100000 ≥ turnoverPrevYear * cauçãoRate

/-- Source: DL 96/2014 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Accessory activities authorized at the date the
modification takes effect remain authorized as "outras atividades" for three years and must stop by then. -/
def accessoryAllowed (effect today : Date) : Bool := decide (today < addYears effect 3)

/-- Source: DL 96/2014 [decreto] art. 9 n.º 7 (vigor 1900-01-01). For Base L n.º 1 the contract term runs from the
effects of the modification to the last day of the concession (days, as `toDays` numbers). -/
def adaptedTermStart (effect : Date) : Nat := effect.toDays

/-! ## Art. 11 — transitional regulatory regime -/

/-- Source: DL 96/2014 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Applies when the modification takes effect in the
year of publication or the next one. -/
def art11Applies (effect : Date) : Bool := effect.y == pubYear || effect.y == pubYear + 1

/-- Source: DL 96/2014 [decreto] art. 11 n.º 1 (vigor 1900-01-01). The transitional tariffs run until the end of the
first calendar year after publication. -/
def transitionalEnd : Date := ⟨pubYear + 1, 12, 31⟩

/-- Source: DL 96/2014 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Transitional tariff: the 2014 tariff updated by
the CPI (in 10⁻⁵ cent), unless a multi-year tariff is in force at the date of the modification's effects. -/
def transitionalTariff (multiYear : Option Cents) (tariff2014 : Cents) (cpi : Rate) : Int :=
  match multiYear with
  | some t => t * 100000
  | none => tariff2014 * (100000 + cpi)

/-- Source: DL 96/2014 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The first regulatory period starts on the first day
of the second calendar year after publication. -/
def firstRegulatoryStart : Date := ⟨pubYear + 2, 1, 1⟩

theorem transicao_sem_lacuna : transitionalEnd.addDays 1 = firstRegulatoryStart := by decide +kernel

/-- A sale effective on 2015-12-01 allows a timely modification (2016-01-05, within the 90 days) outside art. 11 n.º 1. -/
theorem modificacao_tempestiva_fora_art11 :
    let sale : Date := ⟨2015, 12, 1⟩
    let sig : Date := ⟨2016, 1, 4⟩
    sig ≤ adaptationDeadline sale ∧ art11Applies (modificationEffect sig) = false := by decide

/-- Source: DL 96/2014 [decreto] art. 11 n.ºs 4 e 5 (vigor 1900-01-01). When the estimated annual tariff variation
exceeds 2 % and the balance is positive, the balance is deducted from allowed revenue as far as needed to keep the
variation at 2 % (`needed`), or entirely if it is not enough. -/
def variationCap : Rate := 2000
def art11Deduction (estVariation : Rate) (balance needed : Cents) : Cents :=
  if estVariation > variationCap && balance > 0 then min balance (max needed 0) else 0

theorem deducao_limitada (v : Rate) (b n : Cents) : 0 ≤ art11Deduction v b n ∧ art11Deduction v b n ≤ max b 0 := by
  unfold art11Deduction variationCap
  unfold Cents Rate at *
  split
  next h => simp only [Bool.and_eq_true, decide_eq_true_eq] at h; omega
  next => omega

theorem deducao_suficiente (v : Rate) (b n : Cents) (hv : v > variationCap) (hb : n ≤ b) (hn : 0 ≤ n) (h0 : 0 < b) :
    art11Deduction v b n = n := by
  unfold art11Deduction
  unfold Cents Rate at *
  rw [if_pos (by simp [hv, h0])]; omega

/-- Source: DL 96/2014 [decreto] art. 11 n.º 7 (vigor 1900-01-01). A balance left at the end of the concession is
deducted from the Base LII n.º 5 value. -/
def endValueAfterBalance (rab residualBalance : Cents) : Cents := rab - max residualBalance 0

/-! ## Base I o) — large producers -/

/-- Source: DL 96/2014 [anexo] art. Base I o) (vigor 1900-01-01). Urban waste of large producers: similar to household
waste and daily production above 1100 litres. -/
def largeProducer (similarToHousehold : Bool) (litresPerDay : Nat) : Bool :=
  similarToHousehold && litresPerDay > 1100

/-! ## Base IV — term -/

/-- Source: DL 96/2014 [anexo] art. Base IV n.º 1 (vigor 1900-01-01). Maximum 50 years including extensions, counted
from the signature of the contract. -/
def maxYears : Nat := 50
def capDate (signed : Date) : Date := ⟨signed.y + maxYears, signed.m, signed.d⟩

/-- Source: DL 96/2014 [anexo] art. Base IV n.º 2 (vigor 1900-01-01). The contract ends on 31 December of the last
year of the concession. Reading A for a 50-year contract: the last year is the one containing the last day of the 50
years (the 50-year mark itself is excluded). -/
def termA (signed : Date) : Date :=
  if signed.m = 1 ∧ signed.d = 1 then ⟨signed.y + 49, 12, 31⟩ else ⟨signed.y + 50, 12, 31⟩

/-- Source: DL 96/2014 [anexo] art. Base IV n.º 2 (vigor 1900-01-01). Reading B: the last year is the last calendar
year that ends within the 50-year cap. -/
def termB (signed : Date) : Date := ⟨signed.y + 49, 12, 31⟩

theorem termA_excede_teto (s : Date) (hm : s.m < 12) (hd : s.d ≤ 31) (hj : ¬ (s.m = 1 ∧ s.d = 1)) :
    capDate s < termA s := by
  unfold termA capDate; rw [if_neg hj]
  show Date.key _ < Date.key _
  unfold Date.key maxYears; simp only []; omega

theorem termB_dentro_teto (s : Date) (hm : 1 ≤ s.m) : termB s < capDate s := by
  unfold termB capDate
  show Date.key _ < Date.key _
  unfold Date.key maxYears; simp only []; omega

/-! ## Base XVIII — allowed revenue -/

/-- Source: DL 96/2014 [anexo] art. Base XVIII n.ºs 1 e 4 (vigor 1900-01-01). Allowed revenue is set for a regulatory
period of three to five years; every regulator rule for that purpose needs a prior hearing of the concessionaire. -/
def validRegulatoryPeriod (years : Nat) : Bool := 3 ≤ years && years ≤ 5
def ruleValid (priorHearing : Bool) : Bool := priorHearing

/-- Periods of 3 to 5 years can cover any horizon of at least 3 years (no gaps forced on the regulator). -/
theorem periodos_cobrem (n : Nat) (h : 3 ≤ n) :
    ∃ a b : Nat, n = 3 * a + 4 * b ∨ n = 3 * a + 4 * b + 5 := by
  refine ⟨?_, ?_, ?_⟩
  · exact (if n % 3 = 0 then n / 3 else if n % 3 = 1 then (n - 4) / 3 else (n - 5) / 3)
  · exact (if n % 3 = 1 then 1 else 0)
  · by_cases h0 : n % 3 = 0
    · left; simp [h0]; omega
    · by_cases h1 : n % 3 = 1
      · left; simp [h1]; omega
      · right; simp [h0, h1]; omega

/-! ## Base XXII — powers of the concedente -/

/-- Source: DL 96/2014 [anexo] art. Base XXII n.º 2 b) (vigor 2021-01-01). Transmission of the concessionaire's own
assets needs authorization above a net book value of 250 000 € (a) covers immovables affected to the concession). -/
def assetThreshold : Cents := 25000000
def transferNeedsAuth (immovableAffected : Bool) (netBookValue : Cents) : Bool :=
  immovableAffected || netBookValue > assetThreshold

/-- Source: DL 96/2014 [anexo] art. Base XXII n.º 4 (vigor 2021-01-01). Acts needing authorization are deemed
authorized if no decision is given within 120 days of the request, unless the bases set another period. -/
def tacitAuthorized (special : Option Nat) (filed : Date) (decided : Bool) (today : Date) : Bool :=
  !decided && decide (filed.addDays (special.getD 120) ≤ today)

/-! ## Base XXVI — investments (finding) -/

/-- Who approved the investment plan. -/
inductive PlanApprover | concedente | regulador
  deriving DecidableEq

inductive Investment
  | newInPlan (approver : PlanApprover)
  | requalification
  | other
  deriving DecidableEq

/-- Source: DL 96/2014 [anexo] art. Base XXVI n.º 1 (vigor 1900-01-01). Literal reading: the projeto base needs the
concedente's authorization for new infrastructure in the plan "aprovado pela entidade reguladora do setor" or for any
requalification, when the investment exceeds 1 000 000 €. -/
def investThreshold : Cents := 100000000
def projectNeedsAuth : Investment → Cents → Bool
  | .newInPlan .regulador, a => a > investThreshold
  | .requalification, a => a > investThreshold
  | _, _ => false

/-- Source: DL 96/2014 [anexo] art. Base XXII n.º 1 c) (vigor 2021-01-01). The concedente approves the investment
plan, after hearing the national waste authority and the regulator. -/
def planApproverInForce : PlanApprover := .concedente

/-- Purposive reading of Base XXVI: the approver of the plan is a label; any new infrastructure in the approved plan. -/
def projectNeedsAuthPurposive : Investment → Cents → Bool
  | .newInPlan _, a => a > investThreshold
  | .requalification, a => a > investThreshold
  | .other, _ => false

/-- Finding, in the name of the approver only: to the letter, new infrastructure in a plan approved
by the concedente would need no authorization. Base XXII n.º 2 h) keeps it, so the words are a label
of the plan (`projectNeedsAuthPurposive`). -/
theorem novas_infraestruturas_leitura_literal (a : Cents) :
    projectNeedsAuth (.newInPlan planApproverInForce) a = false ∧
    (a > investThreshold → projectNeedsAuth .requalification a = true ∧
      projectNeedsAuthPurposive (.newInPlan planApproverInForce) a = true) := by
  refine ⟨rfl, fun h => ?_⟩
  simp [projectNeedsAuth, projectNeedsAuthPurposive, h]

/-! ## Base XXVII — Conselho Consultivo -/

/-- Source: DL 96/2014 [anexo] art. Base XXVII n.º 2 (vigor 1900-01-01). Non-binding opinions are approved by a
majority of the members present. -/
def opinionApproved (votesFor present : Nat) : Bool := 2 * votesFor > present

/-- Source: DL 96/2014 [anexo] art. Base XXVII n.º 4 (vigor 1900-01-01). Ordinary meetings every quarter (convened by
the chairman of the board); extraordinary meetings when convened by the chairman or by at least 1/3 of the users. -/
def ordinaryMeetingsPerYear : Nat := 4
def extraordinaryConvened (byChairman : Bool) (requestingUsers users : Nat) : Bool :=
  byChairman || (users > 0 && 3 * requestingUsers ≥ users)

/-! ## Base XXVIII — treatment regulations -/

/-- Source: DL 96/2014 [anexo] art. Base XXVIII n.ºs 1 e 2 (vigor 1900-01-01). Municipalities give a non-binding
opinion within 60 days; after the opinion or the end of that period the regulations go to the regulator, whose
approval is deemed given if not expressly refused within 60 days (n.º 3: same for later amendments). -/
def opinionDeadline (submitted : Date) : Date := submitted.addDays 60
/-- Earliest day the regulations may go to the regulator: when the opinion arrives, or the end of the 60 days. -/
def earliestToRegulator (submitted : Date) (opinion : Option Date) : Date :=
  match opinion with
  | some o => if o ≤ opinionDeadline submitted then o else opinionDeadline submitted
  | none => opinionDeadline submitted
def tacitApproval (toRegulator : Date) : Date := toRegulator.addDays 60

/-- The regulations always reach the regulator by the end of the municipalities' 60 days. -/
theorem ate_regulador_no_prazo (s : Date) (o : Option Date) :
    earliestToRegulator s o ≤ opinionDeadline s := by
  unfold earliestToRegulator
  split
  · split
    · assumption
    · exact Nat.le_refl _
  · exact Nat.le_refl _

/-- Without any answer, tacit approval comes 120 days after the first submission (example). -/
theorem aprovacao_tacita_120 :
    tacitApproval (earliestToRegulator ⟨2024, 1, 10⟩ none) = (⟨2024, 1, 10⟩ : Date).addDays 120 ∧
    tacitApproval (earliestToRegulator ⟨2024, 1, 10⟩ none) = ⟨2024, 5, 9⟩ := by decide +kernel

/-! ## Base XXX — measurement and invoicing -/

/-- Source: DL 96/2014 [anexo] art. Base XXX n.º 2 (vigor 1900-01-01). Monthly invoices with a
60-day payment period, the end passed from a Sunday or holiday. -/
def baseXXXPaymentDue (issue : Date) : Date := fimDoPrazo issue 60

/-- Source: DL 96/2014 [anexo] art. Base XXX n.º 3 (vigor 1900-01-01). Commercial interest on arrears; prescription
two years after the invoice, the end passed from a Sunday or holiday. -/
def baseXXXPrescription (issue : Date) : Date := passaFim (addYears issue 2)

theorem faturacao_coincide (i : Date) :
    art5PaymentDue i = baseXXXPaymentDue i ∧ art5Prescription i = baseXXXPrescription i := ⟨rfl, rfl⟩

/-! ## Base XLII — pecuniary sanctions -/

/-- Source: DL 96/2014 [anexo] art. Base XLII n.º 3 (vigor 1900-01-01). Each sanction lies between 0,1 % and 20 % of
the turnover of the year before the penalty. -/
def sanctionMin : Rate := 100
def sanctionMax : Rate := 20000
def sanctionInFrame (s turnoverPrev : Cents) : Bool :=
  s * 100000 ≥ turnoverPrev * sanctionMin && s * 100000 ≤ turnoverPrev * sanctionMax

/-- Source: DL 96/2014 [anexo] art. Base XLII n.º 4 (vigor 1900-01-01). Sanctions in one financial year never exceed
20 % of the turnover. -/
def withinAnnualCap (sanctions : List Cents) (turnover : Cents) : Bool :=
  sanctions.foldl (· + ·) 0 * 100000 ≤ turnover * sanctionMax

/-- With the same turnover, a maximal sanction (`m`, exactly 20 %) leaves no room for any further sanction in the
frame that year. -/
theorem sancao_maxima_esgota_teto (T m s : Int) (hT : 0 < T) (hm : m * 100000 = T * sanctionMax)
    (hs : sanctionInFrame s T = true) : withinAnnualCap [m, s] T = false := by
  have hs' : s * 100000 ≥ T * (100 : Int) := by
    simp only [sanctionInFrame, sanctionMin, Bool.and_eq_true, decide_eq_true_eq] at hs; exact hs.1
  have hm' : m * 100000 = T * (20000 : Int) := hm
  have goal : ¬ ((0 + m + s) * 100000 ≤ T * (20000 : Int)) := by
    rw [Int.zero_add, Int.add_mul]; omega
  simp only [withinAnnualCap, sanctionMax, List.foldl, decide_eq_false_iff_not]
  exact goal

/-- Source: DL 96/2014 [anexo] art. Base XLII n.º 9 (vigor 1900-01-01). Sanctions not paid voluntarily within 30 days
of notification, the end passed from a Sunday or holiday, may be drawn from the caução. -/
def mayDrawFromCaucao (notified : Date) (paid : Bool) (today : Date) : Bool :=
  !paid && decide (fimDoPrazo notified 30 < today)

/-- Notified on 6 February 2026, the 30 days end on Sunday, 8 March: Monday the 9th is in time. -/
example : [9, 10].map (fun d => mayDrawFromCaucao ⟨2026, 2, 6⟩ false ⟨2026, 3, d⟩) =
    [false, true] := by
  decide +kernel

/-! ## Base XLIII — sequestro -/

/-- Source: DL 96/2014 [anexo] art. Base XLIII n.ºs 1 e 6 (vigor 1900-01-01). Sequestro on serious breach (actual or
imminent), for at most one year. -/
def sequestroAllowed (seriousBreachOrImminent : Bool) : Bool := seriousBreachOrImminent
def sequestroMaxEnd (start : Date) : Date := addYears start 1

/-- Source: DL 96/2014 [anexo] art. Base XLIII n.º 9 (vigor 1900-01-01). The concessionaire may terminate if the
concedente does not notify it to resume within the maximum period of the sequestro. -/
def concessionaireMayTerminate (start : Date) (resumeNotice : Option Date) : Bool :=
  match resumeNotice with
  | none => true
  | some n => decide (sequestroMaxEnd start < n)

/-- Source: DL 96/2014 [anexo] art. Base XLIII n.ºs 7 e 8 (vigor 1900-01-01). The concedente may terminate at once if
the concessionaire will not or cannot resume, or if serious deficiencies persist after resumption (or order a new
sequestro). -/
def concedenteMayTerminate (refusesOrCannotResume deficienciesPersist : Bool) : Bool :=
  refusesOrCannotResume || deficienciesPersist

/-! ## Base XLVIII — economic and financial rebalancing -/

inductive Event
  | unilateralModification
  | despachoArt5n10
  | normativeChange (fiscalOrEnvironmental coveredByRisk : Bool)
  | forceMajeure (resolvedUnderXLIn6 : Bool)
  | expresslyProvided
  deriving DecidableEq

/-- Source: DL 96/2014 [anexo] art. Base XLVIII n.º 1 (vigor 1900-01-01). Events giving a right to rebalancing. -/
def eligibleEvent : Event → Bool
  | .unilateralModification => true
  | .despachoArt5n10 => true
  | .normativeChange fe cov => !fe && !cov
  | .forceMajeure resolved => !resolved
  | .expresslyProvided => true

/-- Source: DL 96/2014 [anexo] art. Base XLVIII n.º 2 (vigor 1900-01-01). Threshold: impact above 2 % of the previous
year's turnover, not absorbable by the Base XVIII allowed-revenue regime. Reading A: whole impact. -/
def rebalanceThreshold : Rate := 2000
def rebalanceA (e : Event) (impact turnoverPrev : Cents) (absorbable : Bool) : Int :=
  if eligibleEvent e && !absorbable && impact * 100000 > turnoverPrev * rebalanceThreshold
  then impact * 100000 else 0

/-- Source: DL 96/2014 [anexo] art. Base XLVIII n.º 2 (vigor 1900-01-01). Reading B: only the part above 2 %
(in 10⁻⁵ cent). -/
def rebalanceB (e : Event) (impact turnoverPrev : Cents) (absorbable : Bool) : Int :=
  if eligibleEvent e && !absorbable && impact * 100000 > turnoverPrev * rebalanceThreshold
  then impact * 100000 - turnoverPrev * rebalanceThreshold else 0

theorem reequilibrio_leituras_diferem :
    rebalanceA .unilateralModification 300 10000 false = 30000000 ∧
    rebalanceB .unilateralModification 300 10000 false = 10000000 := by decide

theorem fiscal_excluido (cov : Bool) (i t : Cents) (a : Bool) :
    rebalanceA (.normativeChange true cov) i t a = 0 := by simp [rebalanceA, eligibleEvent]

/-! ## Base L — resgate -/

/-- Source: DL 96/2014 [anexo] art. Base L n.º 1 (vigor 1900-01-01). At least two thirds of the
contract term have elapsed (days `start`..`stop`), checked at the effect date `eff`. -/
def twoThirdsElapsed (start stop eff : Nat) : Bool := 3 * (eff - start) ≥ 2 * (stop - start)

/-- Source: DL 96/2014 [anexo] art. Base L n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Resgate needs public interest, two thirds of the term elapsed
and notice by registered letter at least one year before the effect date. -/
def resgateAllowed (publicInterest : Bool) (start stop : Nat) (notice effect : Date) : Bool :=
  publicInterest && twoThirdsElapsed start stop effect.toDays &&
  decide (notice ≤ mesesAntes effect 12)

/-- With art. 9 n.º 7, a later start of the counted term (the effects of the modification) can only postpone the
point at which the 2/3 condition is met. -/
theorem adaptacao_adia_resgate (s s' stop eff : Nat) (hs : s ≤ s') (h' : s' ≤ eff) (hst : s' ≤ stop)
    (h : twoThirdsElapsed s' stop eff = true) : twoThirdsElapsed s stop eff = true := by
  simp [twoThirdsElapsed] at *; omega

/-- Source: DL 96/2014 [anexo] art. Base L n.º 6 (vigor 1900-01-01). Indemnity = a) mean of the last three net results
before tax × remaining years + b) net fixed assets minus transferred liabilities + c) credits on users. Exact, in
thirds of a cent. -/
def indemnityThirds (r1 r2 r3 : Cents) (remainingYears : Nat) (netAssets transferredLiab credits : Cents) : Int :=
  (r1 + r2 + r3) * remainingYears + 3 * (netAssets - transferredLiab) + 3 * credits

/-- Source: DL 96/2014 [anexo] art. Base L n.º 9 (vigor 1900-01-01). Deposit within six months of
the determination, the end passed from a Sunday or holiday. -/
def depositDeadline (determined : Date) : Date := passaFim (addMonths determined 6)

example : depositDeadline ⟨2025, 9, 8⟩ = ⟨2026, 3, 9⟩ := by decide +kernel

/-- Source: DL 96/2014 [anexo] art. Base L n.º 10 (vigor 1900-01-01). The indemnity is set off against the debts to the
concedente for contractual fines and damages (thirds of a cent). -/
def indemnityAfterSetOff (indemThirds : Int) (debts : Cents) : Int := indemThirds - 3 * debts

/-! ## Base LII — end of the term -/

/-- Source: DL 96/2014 [anexo] art. Base LII n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Option notice "no prazo de 18 meses antes do termo"; the
municipalities answer within six months of receipt. Reading A: notice at least 18 months before the
term. -/
def noticeOkA (notice term : Date) : Bool := decide (notice ≤ mesesAntes term 18)

/-- Notice on 31 August 2063 for a term on 28 February 2065: the last day was 28 August. -/
example : noticeOkA ⟨2063, 8, 31⟩ ⟨2065, 2, 28⟩ = false := by decide

/-- Reading B: notice within the last 18 months before the term, also counted back. -/
def noticeOkB (notice term : Date) : Bool :=
  decide (mesesAntes term 18 ≤ notice) && decide (notice ≤ term)

/-- Term on 31 August 2064: the window opens on 28 February 2063. -/
example :
    noticeOkB ⟨2063, 2, 28⟩ ⟨2064, 8, 31⟩ = true ∧
    noticeOkB ⟨2063, 2, 27⟩ ⟨2064, 8, 31⟩ = false := by decide

def optionReplyDeadline (received : Date) : Date := addMonths received 6

theorem opcao_tardia_ultrapassa :
    let term : Date := ⟨2064, 12, 31⟩
    let notice : Date := ⟨2064, 10, 1⟩
    noticeOkB notice term = true ∧ term < optionReplyDeadline notice := by decide

inductive Transferee | municipal | estado
  deriving DecidableEq

/-- Source: DL 96/2014 [anexo] art. Base LII n.ºs 1 e 4 (vigor 1900-01-01). Assets go to the municipal side if the
option was exercised and the amount paid by the term; otherwise to the State. -/
def transferee (optionExercised paidByTerm : Bool) : Transferee :=
  if optionExercised && paidByTerm then .municipal else .estado

/-- Source: DL 96/2014 [anexo] art. Base LII n.º 4 (vigor 1900-01-01). The State pays within 90 days
of the term, the end passed from a Sunday or holiday. -/
def statePaymentDeadline (term : Date) : Date := fimDoPrazo term 90

/-- 90 days after 8 December 2025 is Sunday, 8 March 2026. -/
example : statePaymentDeadline ⟨2025, 12, 8⟩ = ⟨2026, 3, 9⟩ := by decide +kernel

/-- Source: DL 96/2014 [anexo] art. Base LII n.º 10 (vigor 1900-01-01). In the penultimate year the concessionaire
notifies the transferee, which has 180 days to refuse the continuation of legal relations. -/
def refusalDeadline (notified : Date) : Date := notified.addDays 180
def notifiedInPenultimateYear (notified term : Date) : Bool := notified.y + 1 == term.y

/-! ## Base LIII / LIV — retention and release -/

/-- Source: DL 96/2014 [anexo] art. Base LIII n.º 2 (vigor 1900-01-01). 10 % of the amounts due under Base L n.º 9
and Base LII n.º 5 is retained (rounded down to the cent). -/
def retention (due : Cents) : Cents := due * 10 / 100
/-- Base LII n.º 5 value paid at the term, after the art. 11 n.º 7 balance and the Base LIII retention. -/
def paidAtTerm (rab residualBalance : Cents) : Cents :=
  let v := endValueAfterBalance rab residualBalance
  v - retention v

/-- Source: DL 96/2014 [anexo] art. Base LIV n.º 1 (vigor 1900-01-01). Caução: 50 % released at the term, the rest one
year after. Returns (date, amount) instalments. -/
def caucaoRelease (term : Date) (c : Cents) : List (Date × Cents) :=
  [(term, c / 2), (addYears term 1, c - c / 2)]

/-- Source: DL 96/2014 [anexo] art. Base LIV n.º 3 (vigor 1900-01-01). Retained amount: 50 % one year after the term,
50 % two years after. -/
def retentionRelease (term : Date) (r : Cents) : List (Date × Cents) :=
  [(addYears term 1, r / 2), (addYears term 2, r - r / 2)]

theorem liberacoes_completas (t : Date) (c r : Cents) :
    ((caucaoRelease t c).map Prod.snd).foldl (· + ·) 0 = c ∧
    ((retentionRelease t r).map Prod.snd).foldl (· + ·) 0 = r := by
  unfold Cents at *
  simp [caucaoRelease, retentionRelease]; omega

theorem retencao_limitada (v : Cents) (h : 0 ≤ v) : 0 ≤ retention v ∧ retention v ≤ v := by
  unfold retention
  unfold Cents at *
  omega

end Law.Acts.DL_96_2014.P007
