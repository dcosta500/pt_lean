import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1810 — DL 29-B/2021 (PRR), Lei 4/2009, DLR 14/2010/M, DL 178/94 (SIFIT III),
# DL 113/2011 (taxas moderadoras), Lei 65/2019 (BUPi / RGG)

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 29-B/2021 [corpo] art. 11`: n.º 6 b) publication of half-yearly / annual monitoring reports within 10 working
  days of their appreciation by the Comissão Interministerial; n.os 8–9 publicity of approved applications in one of
  the two most-read local/regional newspapers and in a national one, within three months of the communication.
* `DL 29-B/2021 [corpo] art. 12-A`: n.º 3 retention of PRR evidence for five years from the final payment and in any
  case at least until 2031-12-31; n.º 4 extension until the end of audits / litigation / OLAF enquiries.
* `Lei 4/2009 [corpo] art. 7, 11`: who is in the regime geral (art. 7 a) / b)) and who is in the regime de protecção
  social convergente (art. 11).
* `DLR 14/2010/M [corpo] art. 4, 6, 10, 15, 16`: regional derrama of 2,5 % on taxable profit above 2 000 000 €,
  per company even in a group; additional payments on account of 2 % of the previous year's excess; 2010
  cativações (30 % / 100 % / 30 % / 25 %); suspension of reorganisations and creation of services until 2010-12-31;
  10 % cut of 2010 indemnizações compensatórias.
* `DL 178/1994 [corpo] art. 4, 6, 7, 8, 13` (SIFIT III): eligible investment expenses; exclusions; access conditions of
  promoters and projects (3 months / 25 % / 90 days); 20-day clarification period and deemed withdrawal; rescission
  grounds, 90-day restitution with interest at the Fundo's maximum active rate + 6 points.
* `DL 113/2011 [corpo] art. 3, 4, 6, 7, 8-A`: cap of one third of the SNS price; exemptions; economic insufficiency
  (≤ 1,5 IAS) and 24-month bar; 10-day payment period; the contraordenação for non-payment (coima frame, presumed
  notification date, second notification, 10 € threshold for the debt certificate, 40/35/25 split of the proceeds).
* `Lei 65/2019 [decreto] art. 7-C, 7-D, 7-F, 14, 17`: public consultation (60, 90 and 90 working
  days) and the trigger for the unknown-owner procedure; inscription of omitted rustic property
  (two neighbours, 30 working days, one year); special annexation procedure (90 / 10 days,
  outcomes); free regime until 2026-09-30 for ≤ 50 ha or baldios, and the 15 € / 10 € RGG fee from
  2026-10-01; evaluation report by 2025-07-31.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentages kept exact (units of 10⁻⁵ cent) unless the text
  rounds. Areas in m² (50 ha = 500 000 m²). Judgments ("viabilidade", "capacidade técnica", "devidamente fundamentado",
  "custos médios do mercado") are `Bool` inputs.
* Counting. Periods the text gives in «dias úteis», and those of an administrative procedure (DL
  178/94 art. 8 n.º 2; Lei 65/2019 art. 7-C n.º 5 c), whose n.º 8 sends to the CPA), run in working
  days of the national calendar (`fimDiasUteis`). The other reading of these two counts consecutive
  days, as the texts do not say «úteis».
* The other periods for an act run in consecutive days or months and pass from a Sunday or holiday
  to the next working day (Código Civil arts. 279 e) and 296): DL 29-B/2021 art. 11 n.º 9, DL
  178/94 art. 13 n.º 2, DL 113/2011 arts. 7 n.º 3 and 8-A n.os 1 and 5. «Dias seguidos» excludes a
  pause at the weekend, not the passing of the last day. Before the land registry (Lei 65/2019
  arts. 7-D n.º 6 and 7-F) the end also passes from a Saturday (Código do Registo Predial art. 155
  n.º 3).
* Durations and time limits that are not for an act do not pass: DL 29-B/2021 art. 12-A, DL 113/2011
  art. 6 n.º 4.
* A failure exists only after the last day: `hoje` / `today` is an input, and an act dated after it
  does not exist yet.
* DL 29-B/2021 art. 11 n.º 9 «nos três meses seguintes à data em que o beneficiário intermediário
  comunique»: this sets the last day; publicity made earlier is accepted. On the other reading it
  must come after the communication.
* DLR 14/2010/M arts. 4 and 6: who is covered (art. 20 n.º 1 of Lei Orgânica 1/2010, main activity,
  duty to make payments on account) are inputs; `lucro` is the profit subject to IRC and not exempt.
* DLR 14/2010/M art. 6 n.º 2: the 2 % is read as the total of the three additional payments of art. 5 n.º 1 a) (art. 5
  read: "Em três pagamentos adicionais por conta"); under a per-instalment reading the three would add up to 6 %, more
  than the 2,5 % derrama itself, which art. 5 n.º 2 (read) would refund.
* DL 178/94 art. 6 d) "há menos de três anos": measured at the application date. Art. 7 n.º 2 a): the exclusion of
  art. 4 n.º 1 c) expenses is applied to both executed and total fixed-capital investment. «Há mais
  de três meses à data da apresentação» compares the two dates: works begun on 28-2-2026 are more
  than three months old after 28-5. On the other reading the three months are counted back from the
  application, and one of 31-5-2026 still accepts works begun on 28-2.
* DL 178/94 art. 13 n.º 1 c): the ground is that the development was not kept in tourism for the
  portaria period, the commitment of art. 7 n.º 1 g). To the letter, it could also be a
  non-affectation that itself lasts that period.
* DL 178/94 art. 8 n.º 3: the suspension is read as ending with the answer. The text speaks of the
  «prazo estabelecido», so on the other reading it lasts the whole period.
* DL 113/2011 art. 8-A n.º 5: the 15 days for the second letter are consecutive, like those of n.º 1
  for the same collection, and counted to the letter; the other readings are working days, or two
  weeks (Código Civil art. 279 d)).
* DL 113/2011 art. 8-A n.º 6: the RGCO ceilings are those of DL 433/82 art. 17 (read): 3 740,98 € for natural persons,
  44 891,81 € for legal persons; n.º 7 halves the maximum resulting from n.º 6 (cap included). Negligent maxima are
  halved with integer division (the text does not say how to round). The art. 6 n.º 4 bar is applied to the benefit
  that was improperly granted, given as an input.
* Lei 65/2019 art. 7-C n.º 5 c): whoever acts after the 90 working days, but before the day asked,
  still avoids the unknown-owner procedure, because the owner is then known. To the letter («no
  prazo de 90 dias […] sem que o tenham efetuado»), a late act does not count.
* Lei 65/2019 art. 7-C n.º 3 states no trigger for the 90 working days: counted from the end of the consultation.

## Findings
* `DL 113/2011 art. 8-A n.º 6/7` (`frame_empty_iff_doloso`, `frame_empty_iff_negligent`; depends on
  the reading): the minimum coima is «cinco vezes o valor das taxas moderadoras em dívida, mas nunca
  inferior a (euro) 30», the maximum is five times the minimum «com respeito pelos limites máximos
  previstos no artigo 17.º» of the RGCO. If those ceilings only limit the maximum, as the text says,
  then for a natural person, once the debt exceeds 748,19 €, the minimum is above the RGCO ceiling
  of 3 740,98 €, and with negligence (n.º 7 halves the maximum) already once the debt reaches
  374,10 €: the frame is empty. If they limit the whole frame, minimum included, the minimum never
  passes the maximum and the defect disappears. With negligence this holds only with the ceiling
  that RGCO art. 17 n.º 3 sets for it: «Em caso de negligência, se o contrário não resultar de
  lei, os montantes máximos previstos nos números anteriores são, respectivamente, de (euro)
  1870,49» for a natural person, which is half of 3 740,98 €. `coimaMin` and `coimaMax` encode the
  first reading; no definition encodes the second. In both, n.º 16 (RGIT subsidiary) does not
  apply since the limits are expressly regulated.

## Notes (not findings)
* DL 113/2011 art. 3: the automatic inflation update of n.º 1 can push a taxa above the n.º 2 cap of one third of the
  SNS price when the price table is not updated (`inflation_update_can_breach_cap`); n.º 2 «não podem exceder»
  governs, so the update is bounded by it.
* DLR 14/2010/M art. 4 n.º 2: the threshold applies per company of a group, so splitting profit across group companies
  lowers the derrama (`group_split_lowers_derrama`); this is what the text chooses.
* DLR 14/2010/M arts. 10, 15, 16 are 2010 measures (spent); formalized as rules with the date as input.
* Lei 65/2019 art. 14: the free regime ends on 2026-09-30 and the fee starts on 2026-10-01: no overlap
  (`free_fee_disjoint`); the fee total is 15 € × n up to 9 RGGs and 135 € + 10 € × (n − 9) after (`rggFeeTotal_closed`).
  Whose count the "9.ª RGG" is (per interessado) is not said; modelled per interessado.
* Lei 4/2009: for public employees with a real date the two regimes partition the population (`public_partition`).

## Left out
DL 29-B/2021 art. 11 n.os 1–5, 7 and art. 12-A n.os 1–2, 5 (organisational duties); DL 178/94 art.
7 n.º 4 (complementary projects: viability and regional interest, judgments); DL 113/2011 art. 6
n.º 2 (yearly proof, on the income of the previous year) and art. 8-A n.os 8–11, 13, 15–17
(competences, procedure); Lei 65/2019 art. 7-C n.os 7–9, 7-F n.º 6 (competences, subsidiary law),
art. 14 n.º 2 (acts whose title also covers urban property are equally free), n.º 6 (an area
change does not count for taxes) and n.º 8 (technicians who validate the RGG).
-/

namespace Law.Acts.Varios.P1810
open Law
open Law.Prazos (addMonths calendario emFalta fimDiasUteis fimDoPrazo fimNoRegisto passaFim
  passaFimNoRegisto roll)

/-! ## Calendar helpers -/

def dmax (a b : Date) : Date := if a ≤ b then b else a

theorem le_dmax_left (a b : Date) : a ≤ dmax a b := by
  show a.key ≤ (dmax a b).key
  unfold dmax
  split
  · rename_i h; exact h
  · exact Nat.le_refl _

theorem le_dmax_right (a b : Date) : b ≤ dmax a b := by
  show b.key ≤ (dmax a b).key
  unfold dmax
  split
  · exact Nat.le_refl _
  · rename_i h
    have : ¬ a.key ≤ b.key := h
    omega

/-! ## DL 29-B/2021 art. 11 — Mecanismo de informação e transparência -/

/-- Source: DL 29-B/2021 [corpo] art. 11 n.º 6 b) (vigor 2024-09-10). Half-yearly and annual monitoring reports are
published «no prazo máximo de 10 dias úteis após a sua apreciação pela Comissão Interministerial». -/
def art11ReportDeadline (appreciated : Date) : Date := fimDiasUteis appreciated 10

def art11ReportOnTime (appreciated published : Date) : Bool :=
  decide (published ≤ art11ReportDeadline appreciated)

example : art11ReportDeadline ⟨2026, 12, 15⟩ = ⟨2026, 12, 30⟩ := by decide +kernel

/-- How an approved PRR application was publicised. -/
structure Publicity where
  /-- published in one of the two local or regional newspapers of largest circulation of the concelho(s) -/
  topLocalOrRegional : Bool
  /-- published in a newspaper of national circulation -/
  national : Bool
  published : Date

/-- Source: DL 29-B/2021 [corpo] art. 11 n.º 8 e n.º 9 (vigor 2024-09-10). Approved applications are publicised in one
of the two most-read local/regional newspapers and in a national one, within the three months after the intermediary
beneficiary communicates the signature of the acceptance term or contract. -/
def art11PublicityOk (communicated : Date) (p : Publicity) : Bool :=
  p.topLocalOrRegional && p.national &&
    decide (p.published ≤ passaFim (addMonths communicated 3))

/-- Communicated on 5-1-2026: the three months end on Sunday, 5-4, and pass to the 6th. -/
example : [6, 7].map (fun d => art11PublicityOk ⟨2026, 1, 5⟩ ⟨true, true, ⟨2026, 4, d⟩⟩) =
    [true, false] := by
  decide +kernel

/-! ## DL 29-B/2021 art. 12-A — retention of data -/

def retentionFloor : Date := ⟨2031, 12, 31⟩

/-- Source: DL 29-B/2021 [corpo] art. 12-A n.º 3 (vigor 2026-10-30). Evidence is kept «durante cinco anos a contar da
data do respetivo pagamento final e, em qualquer caso, pelo menos até 31 de dezembro de 2031». -/
def keepUntilN3 (finalPayment : Date) : Date := dmax (addMonths finalPayment 60) retentionFloor

/-- An audit, appeal, litigation, claim or OLAF enquiry about the records. -/
inductive ProcedureStatus
  | noProcedure
  | pending
  | concluded (fim : Date)
  deriving DecidableEq, Repr

/-- Source: DL 29-B/2021 [corpo] art. 12-A n.º 4 (vigor 2026-10-30). Records of audits, appeals,
litigation, claims or OLAF enquiries are kept until those procedures end, when that is later than
the n.º 3 date. The result `none`: the procedure is pending, and the last day is not known yet. -/
def keepUntilN4 (finalPayment : Date) (procedure : ProcedureStatus) : Option Date :=
  match procedure with
  | .noProcedure => some (keepUntilN3 finalPayment)
  | .pending => none
  | .concluded fim => some (dmax (keepUntilN3 finalPayment) fim)

/-- Source: DL 29-B/2021 [corpo] art. 12-A n.os 3 e 4 (vigor 2026-10-30). On the day `today` the
records must still be kept. -/
def mustKeep (finalPayment today : Date) (procedure : ProcedureStatus) : Bool :=
  (keepUntilN4 finalPayment procedure).all fun fim => decide (today ≤ fim)

/-- Final payment on 1-6-2026: a litigation still pending in 2032 keeps the records. -/
example : [ProcedureStatus.noProcedure, .pending, .concluded ⟨2032, 5, 3⟩].map
    (mustKeep ⟨2026, 6, 1⟩ ⟨2032, 3, 1⟩) = [false, true, true] := by
  decide +kernel

theorem addMonths_d_le (t : Date) (k : Nat) : (addMonths t k).d ≤ 31 := by
  have h31 : ∀ y m, Date.daysInMonth y m ≤ 31 := by
    intro y m
    unfold Date.daysInMonth
    split
    all_goals (try split) <;> omega
  exact Nat.le_trans (Nat.min_le_right _ _) (h31 _ _)

/-- For any final payment made up to 2026, the 2031-12-31 floor is what binds. -/
theorem n3_floor_binds (p : Date) (hy : p.y ≤ 2026) (hm1 : 1 ≤ p.m) (hm : p.m ≤ 12) :
    keepUntilN3 p = retentionFloor := by
  have h : addMonths p 60 ≤ retentionFloor := by
    show (addMonths p 60).key ≤ retentionFloor.key
    have hd := addMonths_d_le p 60
    have hyy : (addMonths p 60).y = p.y + (p.m - 1 + 60) / 12 := rfl
    have hmm : (addMonths p 60).m = (p.m - 1 + 60) % 12 + 1 := rfl
    simp only [Date.key, retentionFloor]
    omega
  simp [keepUntilN3, dmax, h]

/-- For a final payment from 2027 on, the five-year period binds and ends after the floor. -/
theorem n3_five_years_bind (p : Date) (hy : 2027 ≤ p.y) :
    keepUntilN3 p = addMonths p 60 := by
  have h : ¬ addMonths p 60 ≤ retentionFloor := by
    show ¬ (addMonths p 60).key ≤ retentionFloor.key
    simp only [addMonths, Date.key, retentionFloor]
    omega
  simp [keepUntilN3, dmax, h]

/-- n.º 4 never shortens the n.º 3 period. -/
theorem n4_never_shorter (p : Date) (procedure : ProcedureStatus) :
    ∀ fim ∈ keepUntilN4 p procedure, keepUntilN3 p ≤ fim := by
  intro fim h
  cases procedure with
  | noProcedure =>
    cases h
    exact Nat.le_refl _
  | pending => cases h
  | concluded dia =>
    cases h
    exact le_dmax_left _ _

/-! ## Lei 4/2009 arts. 7 and 11 -/

structure Worker where
  publicEmployment : Bool
  /-- date on which the employment relationship was constituted -/
  constituted : Date
  enrolledRGSS : Bool

def jan2006 : Date := ⟨2006, 1, 1⟩
def dec2005 : Date := ⟨2005, 12, 31⟩

/-- Source: Lei 4/2009 [corpo] art. 7 a) (vigor 1900-01-01). Public employees whose relationship was constituted
from 2006-01-01 are in the regime geral. -/
def art7a (w : Worker) : Bool := w.publicEmployment && decide (jan2006 ≤ w.constituted)

/-- Source: Lei 4/2009 [corpo] art. 7 b) (vigor 1900-01-01). The other workers, with a relationship constituted up
to 2005-12-31 and enrolled in the regime geral, are in the regime geral. -/
def art7b (w : Worker) : Bool := !art7a w && decide (w.constituted ≤ dec2005) && w.enrolledRGSS

def regimeGeral (w : Worker) : Bool := art7a w || art7b w

/-- Source: Lei 4/2009 [corpo] art. 11 (vigor 1900-01-01). The convergent regime covers public employees with a
relationship constituted up to 2005-12-31 not covered by art. 7 b). -/
def convergent (w : Worker) : Bool :=
  w.publicEmployment && decide (w.constituted ≤ dec2005) && !art7b w

theorem split2006 (c : Date) (hm1 : 1 ≤ c.m) (hm : c.m ≤ 12) (hd1 : 1 ≤ c.d) (hd : c.d ≤ 31) :
    decide (jan2006 ≤ c) = !decide (c ≤ dec2005) := by
  have : jan2006 ≤ c ↔ ¬ c ≤ dec2005 := by
    show jan2006.key ≤ c.key ↔ ¬ c.key ≤ dec2005.key
    simp only [Date.key, jan2006, dec2005]; omega
  by_cases h : c ≤ dec2005 <;> simp_all

/-- Every public employee is in exactly one of the two regimes. -/
theorem public_partition (w : Worker) (hp : w.publicEmployment = true)
    (hm1 : 1 ≤ w.constituted.m) (hm : w.constituted.m ≤ 12) (hd1 : 1 ≤ w.constituted.d)
    (hd : w.constituted.d ≤ 31) :
    (regimeGeral w = true ∨ convergent w = true) ∧ ¬ (regimeGeral w = true ∧ convergent w = true) := by
  have hs := split2006 w.constituted hm1 hm hd1 hd
  unfold regimeGeral convergent art7b art7a
  rw [hp, hs]
  cases decide (w.constituted ≤ dec2005) <;> cases w.enrolledRGSS <;> simp

/-! ## DLR 14/2010/M -/

def derramaThreshold : Cents := 200000000

def excessProfit (p : Cents) : Cents := if p > derramaThreshold then p - derramaThreshold else 0

/-- Source: DLR 14/2010/M [corpo] art. 4 n.º 1 (vigor 1900-01-01). What decides whether a taxpayer
is subject to the regional derrama, and on how much. -/
structure SujeitoPassivo where
  /-- covered by art. 20 n.º 1 of Lei Orgânica 1/2010 -/
  enquadradoArt20 : Bool
  /-- its main activity is commercial, industrial or agricultural -/
  atividadePrincipal : Bool
  /-- taxable profit subject to IRC and not exempt -/
  lucro : Cents

/-- Source: DLR 14/2010/M [corpo] art. 4 n.º 1 (vigor 1900-01-01). Additional rate of 2,5 % on the
part of taxable profit above 2 000 000 € (exact, units of 10⁻⁵ cent), for the covered taxpayers
whose main activity is commercial, industrial or agricultural. -/
def derrama (s : SujeitoPassivo) : Int :=
  if s.enquadradoArt20 && s.atividadePrincipal then scaled (excessProfit s.lucro) 2500 else 0

/-- Source: DLR 14/2010/M [corpo] art. 4 n.º 2 (vigor 1900-01-01). In a group, the rate applies to
each company's individual taxable profit, the dominant one included. -/
def derramaGroup (ss : List SujeitoPassivo) : Int := (ss.map derrama).sum

/-- Source: DLR 14/2010/M [corpo] art. 6 n.º 1 e n.º 2 (vigor 1900-01-01). Additional payments on
account are due from who must make payments on account and special payments on account (`obrigada`),
when derrama was due in the previous period; their value is 2 % of that period's profit above
2 000 000 €. -/
def additionalPaymentsTotal (obrigada : Bool) (prev : SujeitoPassivo) : Int :=
  if obrigada && decide (derrama prev > 0) then scaled (excessProfit prev.lucro) 2000 else 0

/-- 3 000 000 € of profit: 25 000 € of derrama for a company, none for an association whose main
activity is not commercial. -/
example : derrama ⟨true, true, 300000000⟩ = 2500000 * 100000 ∧
    derrama ⟨true, false, 300000000⟩ = 0 ∧
    additionalPaymentsTotal true ⟨true, false, 300000000⟩ = 0 := by
  decide

theorem group_split_lowers_derrama :
    derramaGroup [⟨true, true, 200000000⟩, ⟨true, true, 200000000⟩] = 0 ∧
      derrama ⟨true, true, 400000000⟩ > 0 := by
  decide

/-- If a taxpayer still covered does not see its profit fall, the additional payments never exceed
the derrama finally due. -/
theorem additionalPayments_le_derrama (obrigada : Bool) (prev cur : SujeitoPassivo)
    (hcur : (cur.enquadradoArt20 && cur.atividadePrincipal) = true) (h : prev.lucro ≤ cur.lucro) :
    additionalPaymentsTotal obrigada prev ≤ derrama cur := by
  have hprofit : scaled (excessProfit prev.lucro) 2000 ≤ scaled (excessProfit cur.lucro) 2500 := by
    unfold excessProfit scaled derramaThreshold
    unfold Cents at *
    split
    all_goals split <;> omega
  have hzero : (0 : Int) ≤ scaled (excessProfit cur.lucro) 2500 := by
    unfold excessProfit scaled derramaThreshold
    unfold Cents at *
    split <;> omega
  have hderrama : derrama cur = scaled (excessProfit cur.lucro) 2500 := by
    simp only [derrama, hcur, if_true]
  rw [hderrama]
  unfold additionalPaymentsTotal
  split
  · exact hprofit
  · exact hzero

inductive Rubric
  | horasExtraordinarias      -- 01.02.02
  | outrosSuplementosPremios  -- 01.02.13
  | outrosAbonos              -- 01.02.14
  | bensServicos              -- 02.01.00 / 02.02.00
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 14/2010/M [corpo] art. 10 n.º 1 (vigor 1900-01-01). Cativação rates on available appropriations:
30 %, 100 %, 30 %, 25 %. -/
def cativoRate : Rubric → Rate
  | .horasExtraordinarias => 30000
  | .outrosSuplementosPremios => 100000
  | .outrosAbonos => 30000
  | .bensServicos => 25000
  | .other => 0

def cativo (r : Rubric) (available : Cents) : Int := scaled available (cativoRate r)

/-- Source: DLR 14/2010/M [corpo] art. 10 n.º 2 (vigor 1900-01-01). Release without compensation: exceptional,
duly reasoned, authorised by the Secretário Regional do Plano e Finanças. -/
def releaseWithoutCompensation (exceptional reasoned authorised : Bool) : Bool :=
  exceptional && reasoned && authorised

def suspensionEnd2010 : Date := ⟨2010, 12, 31⟩

/-- Source: DLR 14/2010/M [corpo] art. 15 n.º 1 e n.º 3 (vigor 1900-01-01). Until 2010-12-31 a reorganisation is
allowed only if it proves to lower expense, and never increasing the number of senior posts. -/
def reorganisationAllowed (d : Date) (provenDecrease moreSeniorPosts : Bool) : Bool :=
  if suspensionEnd2010 < d then true else provenDecrease && !moreSeniorPosts

/-- Source: DLR 14/2010/M [corpo] art. 15 n.º 2 e n.º 3 (vigor 1900-01-01). Until 2010-12-31 a new service needs the
extinction/rationalisation of services in the same regional department, with lower expense, and no more senior posts. -/
def creationAllowed (d : Date) (compensatedSameDept decrease moreSeniorPosts : Bool) : Bool :=
  if suspensionEnd2010 < d then true else compensatedSameDept && decrease && !moreSeniorPosts

/-- Source: DLR 14/2010/M [corpo] art. 16 (vigor 1900-01-01). 2010 indemnizações compensatórias are cut by 10 % from
2009 (units of 10⁻⁵ cent); co-financed ones are excepted (`none` = not capped by this article). -/
def ic2010Cap (v2009 : Cents) (coFinanced : Bool) : Option Int :=
  if coFinanced then none else some (scaled v2009 90000)

/-! ## DL 178/94 (SIFIT III) -/

inductive ExpKind
  | infrastructure  -- a) infra-estruturas e edifícios
  | equipment       -- b)
  | studies         -- c) acompanhamento técnico e estudos
  | other
  deriving DecidableEq, Repr

structure Expense where
  kind : ExpKind
  /-- declared amount at current prices, VAT included -/
  amount : Cents
  vat : Cents
  propertyAcquisition : Bool
  usedGoods : Bool
  /-- conclusion date (studies) -/
  concluded : Option Date
  /-- declared value matches average market costs (n.º 4) -/
  marketConsistent : Bool
  /-- value as adjusted by the Fundo de Turismo when not market-consistent (net of deductible VAT) -/
  adjusted : Cents

/-- Source: DL 178/1994 [corpo] art. 4 n.º 1 e n.º 2 (vigor 1997-12-24). Eligible kinds: buildings (not acquisition
of immovables), equipment, studies not concluded more than one year before the application; never used goods. -/
def eligibleExpense (app : Date) (e : Expense) : Bool :=
  !e.usedGoods &&
  match e.kind with
  | .infrastructure => !e.propertyAcquisition
  | .equipment => true
  | .studies => match e.concluded with
    | none => true
    | some c => decide (app ≤ addMonths c 12)
  | .other => false

/-- Source: DL 178/1994 [corpo] art. 4 n.º 3 e n.º 4 (vigor 1997-12-24). Current prices, net of VAT when the promoter
can deduct it; values not matching average market costs are replaced by the Fundo's adjustment. -/
def eligibleAmount (vatDeductible : Bool) (app : Date) (e : Expense) : Cents :=
  if eligibleExpense app e then
    if e.marketConsistent then (if vatDeductible then e.amount - e.vat else e.amount) else e.adjusted
  else 0

def eligibleTotal (vatDeductible : Bool) (app : Date) (es : List Expense) : Cents :=
  (es.map (eligibleAmount vatDeductible app)).sum

structure ExclusionFacts where
  newOrExpansion : Bool
  saturatedZone : Bool
  specificRegionalScheme : Bool
  timeshare : Bool
  /-- end of material execution of a previous project supported under DL 215/92 or DL 178/94 -/
  priorSupportEnd : Option Date
  /-- overall incentives received under those diplomas, including this one -/
  overallIncentives : Cents

/-- Source: DL 178/1994 [corpo] art. 6 (vigor 1997-12-24). Excluded projects: a) new / expanded in saturated zones,
b) covered by specific regional schemes, c) timeshare, d) previously supported less than three years ago, unless the
overall incentives do not exceed the per-project maximum of art. 2 n.º 3 (`cap`, fixed by portaria). -/
def excludedArt6 (cap : Cents) (app : Date) (x : ExclusionFacts) : Bool :=
  (x.newOrExpansion && x.saturatedZone) || x.specificRegionalScheme || x.timeshare ||
  match x.priorSupportEnd with
  | none => false
  | some e => decide (app < addMonths e 36) && decide (x.overallIncentives > cap)

structure Promoter where
  legalCapacity : Bool
  technicalCapacity : Bool
  balancedFinances : Bool        -- c)
  regularAccounts : Bool         -- d)
  noStateDebts : Bool            -- e)
  socialSecurityRegular : Bool   -- f)
  affectationCommitment : Bool   -- g)
  /-- incorporation date, for legal persons -/
  incorporated : Option Date

/-- Source: DL 178/1994 [corpo] art. 7 n.º 5 (vigor 1997-12-24). Legal persons incorporated in the 90 days before the
application are dispensed from n.º 1 c), d) and e). -/
def recentlyIncorporated (app : Date) (p : Promoter) : Bool :=
  match p.incorporated with
  | none => false
  | some c => decide (c ≤ app) && decide (app ≤ c.addDays 90)

/-- Source: DL 178/1994 [corpo] art. 7 n.º 1 (vigor 1997-12-24). Cumulative promoter conditions. -/
def promoterOk (app : Date) (p : Promoter) : Bool :=
  p.legalCapacity && p.technicalCapacity &&
  (recentlyIncorporated app p || (p.balancedFinances && p.regularAccounts && p.noStateDebts)) &&
  p.socialSecurityRegular && p.affectationCommitment

structure ProjectFacts where
  oldestInvoice : Option Date
  /-- start date proved by the Fundo de Turismo against the presumption -/
  fundoProvedStart : Option Date
  /-- fixed-capital investment already executed, excluding art. 4 n.º 1 c) expenses -/
  executedFixed : Cents
  /-- total planned fixed-capital investment, excluding art. 4 n.º 1 c) expenses -/
  plannedFixed : Cents
  viable : Bool
  adequateEquity : Bool
  /-- overall fixed-capital investment at current prices -/
  overallFixed : Cents

/-- Source: DL 178/1994 [corpo] art. 7 n.º 3 (vigor 1997-12-24). Works start on the date of the oldest invoice, unless
the Fundo de Turismo proves otherwise. -/
def worksStart (p : ProjectFacts) : Option Date :=
  match p.fundoProvedStart with
  | some d => some d
  | none => p.oldestInvoice

/-- Source: DL 178/1994 [corpo] art. 7 n.º 2 (vigor 1997-12-24). a) works not started more than three months before
the application and executed at most 25 % of planned fixed capital; b) viability; c) equity per portaria; d) overall
investment not below the portaria minimum (`minInvestment`). -/
def projectOk (minInvestment : Cents) (app : Date) (p : ProjectFacts) : Bool :=
  (match worksStart p with
   | none => true
   | some s => decide (app ≤ addMonths s 3)) &&
  decide (100 * p.executedFixed ≤ 25 * p.plannedFixed) &&
  p.viable && p.adequateEquity && decide (minInvestment ≤ p.overallFixed)

inductive Art8Outcome
  | pending
  | proceeds
  | withdrawn
  | reinstated
  deriving DecidableEq, Repr

/-- Source: DL 178/1994 [corpo] art. 8 n.º 2 (vigor 1997-12-24). Last day for the clarifications: 20
working days, the maximum the Fundo may give. -/
def clarificationDeadline (requested : Date) : Date := fimDiasUteis requested 20

/-- Source: DL 178/1994 [corpo] art. 8 n.º 4 (vigor 1997-12-24). Outcome on the day `today`:
answered in time → proceeds; after the last day, deemed withdrawn, unless a reasoned justification
is accepted by the Fundo. -/
def art8Outcome (requested today : Date) (answered : Option Date) (justificationAccepted : Bool) :
    Art8Outcome :=
  if answered.any (fun a => decide (a ≤ today) && decide (a ≤ clarificationDeadline requested)) then
    .proceeds
  else if !emFalta (clarificationDeadline requested) today answered then .pending
  else if justificationAccepted then .reinstated
  else .withdrawn

/-- Asked on 2-3-2026: the last day is 30-3, and the withdrawal comes only after it. -/
example : [30, 31].map (fun d => art8Outcome ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ none false) =
      [.pending, .withdrawn] ∧
    art8Outcome ⟨2026, 3, 2⟩ ⟨2026, 4, 9⟩ (some ⟨2026, 3, 30⟩) false = .proceeds ∧
    art8Outcome ⟨2026, 3, 2⟩ ⟨2026, 4, 9⟩ (some ⟨2026, 4, 8⟩) true = .reinstated := by
  decide +kernel

/-- Source: DL 178/1994 [corpo] art. 8 n.º 3 (vigor 1997-12-24). The clarification period suspends
the final decision: calendar days of suspension, from the request to the answer or the end of the
period, here the 20 days (the Fundo may give fewer). -/
def suspensionDays (requested : Date) (answered : Option Date) : Nat :=
  let endD := (clarificationDeadline requested).toDays
  let stop := match answered with
    | some a => Nat.min a.toDays endD
    | none => endD
  stop - requested.toDays

structure RescissionFacts where
  notExecutedByPromoter : Bool          -- a)
  missedRepaymentOrInterest : Bool      -- b)
  /-- c) months in tourism when the affectation ceased (0: never began); `none`: not ceased -/
  affectedMonths : Option Nat
  timeshare : Bool                      -- d)
  falsifiedData : Bool                  -- e)
  legalTaxDefault : Bool                -- f)
  unapprovedFinancialChanges : Bool     -- g)
  art15Breach : Bool                    -- h)
  tourismInterestRevoked : Bool         -- i) (when required by art. 5)

/-- Source: DL 178/1994 [corpo] art. 13 n.º 1 (vigor 1997-12-24). Grounds for rescission (c: the
affectation to tourism ceased before the portaria period `prazoMonths` was complete). -/
def rescissionGround (prazoMonths : Nat) (f : RescissionFacts) : Bool :=
  f.notExecutedByPromoter || f.missedRepaymentOrInterest ||
  f.affectedMonths.any (fun months => decide (months < prazoMonths)) ||
  f.timeshare || f.falsifiedData || f.legalTaxDefault || f.unapprovedFinancialChanges ||
  f.art15Breach || f.tourismInterestRevoked

/-- Portaria period of 60 months: ceasing after 24 is a ground, after 60 it is not. -/
example : [some 24, some 60, none].map (fun months =>
    rescissionGround 60 ⟨false, false, months, false, false, false, false, false, false⟩) =
      [true, false, false] := by
  decide

/-- Source: DL 178/1994 [corpo] art. 13 n.º 2 (vigor 1997-12-24). Restitution within 90 days of receiving the
notification. -/
def restitutionDeadline (notificationReceived : Date) : Date := fimDoPrazo notificationReceived 90

/-- Notified on 2-3-2026: the 90 days end on Sunday, 31-5. -/
example : restitutionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 6, 1⟩ := by decide +kernel

/-- Source: DL 178/1994 [corpo] art. 13 n.º 2 (vigor 1997-12-24). Interest at the Fundo's maximum active rate plus
six percentage points, from receipt of the amounts. -/
def restitutionRate (maxActiveRate : Rate) : Rate := maxActiveRate + 6000

/-! ## DL 113/2011 — taxas moderadoras -/

/-- Source: DL 113/2011 [corpo] art. 3 n.º 2 (vigor 1900-01-01). A taxa cannot exceed one third of the SNS price. -/
def withinCap (taxa snsPrice : Cents) : Bool := decide (3 * taxa ≤ snsPrice)

/-- Source: DL 113/2011 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Automatic update by the previous year's inflation
(milli-percent); result in units of 10⁻⁵ cent. -/
def inflationUpdated (taxa : Cents) (inflation : Rate) : Int := taxa * (100000 + inflation)

theorem inflation_update_can_breach_cap :
    withinCap 100 300 = true ∧ ¬ (3 * inflationUpdated 100 1000 ≤ 300 * 100000) := by decide

/-- Source: DL 113/2011 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Economic insufficiency: household average monthly
income ≤ 1,5 × IAS. -/
def insufficient (ias householdMonthlyIncome : Cents) : Bool := decide (2 * householdMonthlyIncome ≤ 3 * ias)

structure Utente where
  pregnantOrParturient : Bool
  age : Nat
  incapacityPct : Nat
  householdMonthlyIncome : Cents
  dependentInInsufficientHousehold : Bool
  bloodDonor : Bool
  livingDonor : Bool
  firefighter : Bool
  transplanted : Bool
  militaryPermanentlyDisabled : Bool
  unemployedRegistered : Bool
  unemploymentBenefit : Cents
  /-- cannot prove insufficiency under art. 6 (transitory situation / under one year) -/
  cannotProveInsufficiency : Bool
  spouseOrDependentOfQualifyingUnemployed : Bool
  youngProtectionMeasure : Bool    -- k)
  youngTutelaryMeasure : Bool      -- l)
  youngJudicialCare : Bool         -- m)
  asylumRefugeeOrFamily : Bool     -- n)

/-- Source: DL 113/2011 [corpo] art. 4 n.º 1 j) (vigor 2016-03-31). Registered unemployed with benefit ≤ 1,5 IAS who
cannot prove insufficiency. -/
def qualifyingUnemployed (ias : Cents) (u : Utente) : Bool :=
  u.unemployedRegistered && decide (2 * u.unemploymentBenefit ≤ 3 * ias) && u.cannotProveInsufficiency

/-- Source: DL 113/2011 [corpo] art. 4 n.º 1 (vigor 2016-03-31). Exemptions a) to n), before art.
6 n.º 4: a benefit under that bar (`benefitBarred`) is not granted. -/
def exempt (ias : Cents) (u : Utente) : Bool :=
  u.pregnantOrParturient || decide (u.age < 18) || decide (60 ≤ u.incapacityPct) ||
  insufficient ias u.householdMonthlyIncome || u.dependentInInsufficientHousehold ||
  u.bloodDonor || u.livingDonor || u.firefighter || u.transplanted || u.militaryPermanentlyDisabled ||
  qualifyingUnemployed ias u || u.spouseOrDependentOfQualifyingUnemployed ||
  ((u.youngProtectionMeasure || u.youngTutelaryMeasure || u.youngJudicialCare) && u.cannotProveInsufficiency) ||
  u.asylumRefugeeOrFamily

/-- Source: DL 113/2011 [corpo] art. 6 n.º 4 (vigor 1900-01-01). After an improper benefit imputable to the utente,
the benefit cannot be granted for 24 months after the authorities learn of it, the last day
included. -/
def benefitBarred (known today : Date) : Bool :=
  decide (known ≤ today) && decide (today ≤ addMonths known 24)

example : [11, 12].map (fun d => benefitBarred ⟨2024, 3, 11⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 113/2011 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Charged at the time of the act, unless the utente
cannot pay because of health or lack of means, or internal organisation rules say otherwise. -/
def chargedAtAct (healthImpossible noMeans internalRule : Bool) : Bool := !(healthImpossible || noMeans || internalRule)

/-- Source: DL 113/2011 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Otherwise the utente pays within the 10 days after
notification. -/
def paymentDeadline (notified : Date) : Date := fimDoPrazo notified 10

/-- Source: DL 113/2011 [corpo] art. 8-A n.º 1 (vigor 1900-01-01). Contraordenação on the day
`today`: no payment (`paid`, its date) within the 10 consecutive days after notification. A later
payment does not undo it. -/
def infraction (notified today : Date) (paid : Option Date) : Bool :=
  emFalta (paymentDeadline notified) today paid

/-- Notified on 5-3-2026: the 10 days end on Sunday, 15-3, and pass to the 16th. -/
example : [16, 17].map (fun d => infraction ⟨2026, 3, 5⟩ ⟨2026, 3, d⟩ none) = [false, true] ∧
    infraction ⟨2026, 3, 5⟩ ⟨2026, 4, 30⟩ (some ⟨2026, 3, 16⟩) = false ∧
    infraction ⟨2026, 3, 2⟩ ⟨2026, 4, 30⟩ (some ⟨2026, 4, 15⟩) = true := by
  decide +kernel

/-- Source: DL 113/2011 [corpo] art. 8-A n.º 4 (vigor 1900-01-01). Notification presumed on the 3rd
day after registration, or the next working day if that is not one. -/
def presumedNotification (registered : Date) : Date :=
  Date.ofDays (roll calendario.biz (registered.addDays 3).toDays)

/-- Source: DL 113/2011 [corpo] art. 8-A n.º 5 (vigor 1900-01-01). Second registered letter within
15 days of the return. -/
def secondNotificationDeadline (returned : Date) : Date := passaFim (returned.addDays 15)

/-- A letter registered on Wednesday, 1-4-2026, counts from Monday, 6-4; one returned on 2-3 is sent
again by 17-3, and one returned on 14-3, whose 15 days end on a Sunday, by 30-3. -/
example : presumedNotification ⟨2026, 4, 1⟩ = ⟨2026, 4, 6⟩ ∧
    secondNotificationDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 17⟩ ∧
    secondNotificationDeadline ⟨2026, 3, 14⟩ = ⟨2026, 3, 30⟩ := by
  decide +kernel

/-- RGCO maxima. Source: DL 433/1982 [corpo] art. 17 n.º 1 e n.º 2 (vigor 2002-01-01). 3 740,98 € (natural persons),
44 891,81 € (legal persons). -/
def rgcoMax (legalPerson : Bool) : Cents := if legalPerson then 4489181 else 374098

/-- Source: DL 113/2011 [corpo] art. 8-A n.º 6 (vigor 1900-01-01). Minimum coima: five times the debt, never below
30 €. `debt` is that of one 90-day period in a single entity (n.º 1), not a sum over several. -/
def coimaMin (debt : Cents) : Cents := if 5 * debt < 3000 then 3000 else 5 * debt

/-- Source: DL 113/2011 [corpo] art. 8-A n.º 6 e n.º 7 (vigor 1900-01-01). Maximum: five times the minimum, within
the RGCO art. 17 ceilings; halved for negligence (integer division). -/
def coimaMax (legalPerson negligent : Bool) (debt : Cents) : Cents :=
  let m := if 5 * coimaMin debt ≤ rgcoMax legalPerson then 5 * coimaMin debt else rgcoMax legalPerson
  if negligent then m / 2 else m

def frameNonEmpty (legalPerson negligent : Bool) (debt : Cents) : Bool :=
  decide (coimaMin debt ≤ coimaMax legalPerson negligent debt)

/-- Finding (depends on the reading): if the RGCO ceiling only limits the maximum, for a natural
person acting with intent the frame is empty exactly when the debt exceeds 748,19 €. If it also
limits the minimum, the frame is never empty. -/
theorem frame_empty_iff_doloso (debt : Cents) :
    frameNonEmpty false false debt = false ↔ 74820 ≤ debt := by
  unfold frameNonEmpty coimaMax coimaMin rgcoMax
  unfold Cents at *
  simp only [Bool.false_eq_true, ↓reduceIte, decide_eq_false_iff_not]
  split <;> split <;> omega

/-- Finding (depends on the reading, as `frame_empty_iff_doloso`): with negligence, the frame is
already empty from a debt of 374,10 €. -/
theorem frame_empty_iff_negligent (debt : Cents) :
    frameNonEmpty false true debt = false ↔ 37410 ≤ debt := by
  unfold frameNonEmpty coimaMax coimaMin rgcoMax
  unfold Cents at *
  simp only [Bool.false_eq_true, ↓reduceIte, decide_eq_false_iff_not]
  split <;> split <;> omega

/-- Source: DL 113/2011 [corpo] art. 8-A n.º 12 (vigor 1900-01-01). The debt certificate is sent to the AT when the
debt is at least 10 €. -/
def certificateSent (debt : Cents) : Bool := decide (1000 ≤ debt)

/-- Source: DL 113/2011 [corpo] art. 8-A n.º 14 (vigor 1900-01-01). Proceeds: 40 % State, 35 % the entity drawing up
the auto, 25 % AT (units of 10⁻⁵ cent). -/
def coimaSplit (collected : Cents) : Int × Int × Int :=
  (scaled collected 40000, scaled collected 35000, scaled collected 25000)

theorem coimaSplit_exhaustive (c : Cents) :
    (coimaSplit c).1 + (coimaSplit c).2.1 + (coimaSplit c).2.2 = scaled c 100000 := by
  simp only [coimaSplit, scaled]; unfold Cents at *; omega

/-! ## Lei 65/2019 -/

/-- Source: Lei 65/2019 [decreto] art. 7-C n.º 2 (vigor 2026-04-16). The consultation notice stays online for 60
working days. -/
def consultationEnd (start : Date) : Date := fimDiasUteis start 60

/-- Source: Lei 65/2019 [decreto] art. 7-C n.º 3 (vigor 2026-04-16). Claims are decided within 90 working days
(counted from the end of the consultation). -/
def claimsDecisionDeadline (start : Date) : Date := fimDiasUteis (consultationEnd start) 90

structure Neighbour where
  identifiedInConsultation : Bool
  describedInLandRegistry : Bool
  inscribedInMatrix : Bool
  /-- date the matrix holders were notified by the Centro de Coordenação Técnica; if they name
  another owner (n.º 6), the date that person was notified, which starts a new period -/
  notified : Option Date
  /-- by the day asked, even after the 90 days, the person notified registered or obtained the RGG,
  or declared the owner (and, under n.º 6, the person named did) -/
  acted : Bool

/-- Source: Lei 65/2019 [decreto] art. 7-C n.º 5 (vigor 2026-04-16). The unknown-owner procedure of DL 15/2019 starts
if the neighbour was not identified and not described, is inscribed in the matrix, and its holders, notified, did not
act within 90 working days. -/
def startUnknownOwner (today : Date) (n : Neighbour) : Bool :=
  !n.identifiedInConsultation && !n.describedInLandRegistry && n.inscribedInMatrix &&
  match n.notified with
  | none => false
  | some d => decide (fimDiasUteis d 90 < today) && !n.acted

/-- Notified on 2-3-2026: the 90 working days end on 10-7. -/
example : [10, 13].map (fun d =>
    startUnknownOwner ⟨2026, 7, d⟩ ⟨false, false, true, some ⟨2026, 3, 2⟩, false⟩) =
      [false, true] := by
  decide +kernel

/-- Source: Lei 65/2019 [decreto] art. 7-D n.º 1 (vigor 2026-04-16). Applies only in municipalities with no cadastre
regime in force. -/
def applies7D (municipalityHasCadastre : Bool) : Bool := !municipalityHasCadastre

/-- Source: Lei 65/2019 [decreto] art. 7-D n.º 2 e n.º 3 (vigor 2026-04-16). Pending RGG and declaration; if the RGG
is not validated, acceptance of the boundaries by at least two identified neighbours outside the public domain. -/
def inscriptionFilingOk (pendingRgg declaration rggValidated : Bool) (acceptingNeighbours : Nat) : Bool :=
  pendingRgg && declaration && (rggValidated || decide (2 ≤ acceptingNeighbours))

/-- Source: Lei 65/2019 [decreto] art. 7-D n.º 5 (vigor 2026-04-16). The RGG must be concluded within 30 working days
of the matrix inscription, else the provisional RGG and article are cancelled. -/
def cancelledN5 (inscribed today : Date) (concluded : Option Date) : Bool :=
  emFalta (fimDiasUteis inscribed 30) today concluded

/-- Source: Lei 65/2019 [decreto] art. 7-D n.º 6 (vigor 2026-04-16). Registration must be requested within one year of
the RGG's conclusion, else RGG and matrix inscription are cancelled. -/
def cancelledN6 (rggConcluded today : Date) (requested : Option Date) : Bool :=
  emFalta (fimNoRegisto rggConcluded 12) today requested

/-- Concluded on 14-3-2026: the year ends on Sunday, 14-3-2027, and passes to the 15th. -/
example : [15, 16].map (fun d => cancelledN6 ⟨2026, 3, 14⟩ ⟨2027, 3, d⟩ none) = [false, true] ∧
    cancelledN6 ⟨2026, 3, 14⟩ ⟨2027, 5, 3⟩ (some ⟨2027, 3, 15⟩) = false := by
  decide +kernel

/-- Source: Lei 65/2019 [decreto] art. 7-F n.º 1 (vigor 2026-04-16). With an RGG in BUPi, the registry starts the
special annexation procedure within 90 days of the request. -/
def annexationStartDeadline (requested : Date) : Date :=
  passaFimNoRegisto (requested.addDays 90)

example : annexationStartDeadline ⟨2026, 1, 5⟩ = ⟨2026, 4, 6⟩ := by decide +kernel

inductive AnnexOutcome
  | pending
  | registered
  | ended
  | extinguished
  deriving DecidableEq, Repr

/-- Source: Lei 65/2019 [decreto] art. 7-F n.º 2 a n.º 5 (vigor 2026-04-16). A general request extinguishes the
procedure; defects not curable ex officio must be cured within 10 days of the communication; then registration,
otherwise the procedure ends and the RGG is cancelled. -/
def annexOutcome (generalRequest defects curableExOfficio : Bool) (communicated today : Date)
    (cured : Option Date) : AnnexOutcome :=
  let limite := passaFimNoRegisto (communicated.addDays 10)
  if generalRequest then .extinguished
  else if !defects || curableExOfficio then .registered
  else if cured.any (fun c => decide (c ≤ today) && decide (c ≤ limite)) then .registered
  else if emFalta limite today cured then .ended
  else .pending

/-- Defects communicated on 4-3-2026: the 10 days end on Saturday, 14-3, and pass to the 16th. -/
example : [5, 16, 17].map (fun d =>
      annexOutcome false true false ⟨2026, 3, 4⟩ ⟨2026, 3, d⟩ none) = [.pending, .pending, .ended] ∧
    annexOutcome false true false ⟨2026, 3, 4⟩ ⟨2026, 3, 20⟩ (some ⟨2026, 3, 16⟩) =
      .registered := by
  decide +kernel

/-- Source: Lei 65/2019 [decreto] art. 7-F n.º 7 (vigor 2026-04-16). A general registration request precludes the
challenge (or counts as withdrawal of a pending one). -/
def challengeAvailable (generalRequest : Bool) : Bool := !generalRequest

def freeUntil : Date := ⟨2026, 9, 30⟩
def feeFrom : Date := ⟨2026, 10, 1⟩

/-- Source: Lei 65/2019 [decreto] art. 14 n.º 1 e n.º 3 (vigor 2026-04-16). Free until 2026-09-30 for rustic or mixed
property up to 50 ha (500 000 m²), whatever the area for baldios. -/
def free14 (d : Date) (areaM2 : Nat) (baldio : Bool) : Bool :=
  decide (d ≤ freeUntil) && (decide (areaM2 ≤ 500000) || baldio)

/-- Source: Lei 65/2019 [decreto] art. 14 n.º 7 (vigor 2026-04-16). From 2026-10-01, RGGs by municipal technicians cost
15 € each up to the 9th and 10 € from the 10th. -/
def feeApplies (d : Date) (municipalTechnician : Bool) : Bool := decide (feeFrom ≤ d) && municipalTechnician

def rggFee (n : Nat) : Cents := if n ≤ 9 then 1500 else 1000

def rggFeeTotal : Nat → Cents
  | 0 => 0
  | n + 1 => rggFeeTotal n + rggFee (n + 1)

/-- Source: Lei 65/2019 [decreto] art. 14 n.º 4 e n.º 5 (vigor 2026-04-16). Inscribing omitted rustic property (or
updating undeclared changes) gives rise to no coimas, infraction proceedings or back taxes. -/
def backTaxesDue (omittedInscription : Bool) (otherwiseDue : Cents) : Cents :=
  if omittedInscription then 0 else otherwiseDue

theorem free_fee_disjoint (d : Date) (a : Nat) (b m : Bool) :
    ¬ (free14 d a b = true ∧ feeApplies d m = true) := by
  intro ⟨h1, h2⟩
  simp only [free14, feeApplies, Bool.and_eq_true, decide_eq_true_eq] at h1 h2
  have k1 : d.key ≤ freeUntil.key := h1.1
  have k2 : feeFrom.key ≤ d.key := h2.1
  simp only [Date.key, freeUntil, feeFrom] at k1 k2
  omega

theorem rggFeeTotal_closed (n : Nat) :
    rggFeeTotal n = if n ≤ 9 then 1500 * n else 13500 + 1000 * (n - 9) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [rggFeeTotal, ih, rggFee]
    unfold Cents at *
    split <;> split <;> omega

def evaluationReportDeadline : Date := ⟨2025, 7, 31⟩

/-- Source: Lei 65/2019 [decreto] art. 17 n.º 1 e n.º 2 (vigor 2023-11-02). On the day `today`:
annual report on the regime (`year`, one whose report is already due: the text gives no date), and
the evaluation report to the Assembleia da República, missing only after 2025-07-31. -/
def art17Compliant (annualReportYears : List Nat) (year : Nat) (evaluationPresented : Option Date)
    (today : Date) : Bool :=
  annualReportYears.contains year && !emFalta evaluationReportDeadline today evaluationPresented

example : [⟨2025, 7, 31⟩, ⟨2025, 8, 1⟩].map (art17Compliant [2024] 2024 none) = [true, false] := by
  decide +kernel

end Law.Acts.Varios.P1810
