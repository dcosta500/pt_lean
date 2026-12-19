import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 196/1998 (regulamento de ajudas), batch 014

## Articles formalized (all in the [anexo], vigor 1900-01-01)
* 60 (vineyard restructuring, chapter V): grant of 65 % of eligible expenses, 50 % for specific equipment;
  complementary premium of 500 000$00/ha in the Região Demarcada do Douro (200 000 + 150 000 + 150 000) and
  300 000$00/ha elsewhere (three equal annual instalments); modulation 100 % up to 10 ha, 50 % above 10 and up to
  20 ha; first instalment within one year of the first payment of the investment aid.
* 61 (expenses on which the art. 60 n.º 1 aid may fall): implantação, irrigation equipment only for table grapes,
  specific equipment only as a complement and at most 40 % of total project expenses.
* 63 (chapter VI scope): projects below 45 000 ECU in explorações needing no more than 1 UHT, or benefiting from
  co-financed / national aid under Portaria 195/98.
* 65 n.ºs 2–4 (majoração of 10 pp / 7,5 pp on the Portaria 195/98 aid levels, only on the grant fraction; tractors
  above 15 cv in regiões favorecidas not eligible). N.º 1 only refers to Portaria 195/98 and is cited on the scope.
* 67 (applications all year; IFADAP decision within three months of receipt), 68 (contract within at most one month
  of the approval decision), 70 (rescission / extension up to six months, or an adequate period for seasonal
  projects), 71 (GPPAA indicative regional values due by 31 December of the previous year, corrected each semester).

## Modelling choices and readings
* Money in escudo centavos (`Cents`, 1$00 = 100); ECU amounts in ECU cents; rates in milli-percent (`Rate`).
  Products amount × rate are kept exact (the text does not say how to round).
* Area in ares (1 ha = 100 a). Premium per hectare (escudos) × ares = centavos exactly.
* Art. 60 n.º 3 is ambiguous: reading M (marginal, like tax brackets: the first 10 ha at 100 %, the next 10 ha at
  50 %, nothing beyond 20 ha) and reading B (the bracket of the whole restructured area fixes the percentage for
  all of it, nothing if the area exceeds 20 ha). Both are encoded; they agree up to 10 ha
  (`readings_agree_le_10ha`). Reading B has a cliff at 10 ha (`bracket_cliff_10ha`) and drops to zero above 20 ha;
  reading M is monotone (`marginal_mono`) and capped at the value of 15 ha (`marginal_cap`).
* Unit of UHT input in hundredths; "não necessitem mais de 1 UHT" is `uhtCenti ≤ 100`.
* Periods in months use `Law.Prazos.addMonths` (CC art. 279 c)); "um ano" = 12 months.
* Judgment conditions (specific equipment, causa imputável, caso excepcional devidamente justificado, sazonalidade,
  região favorecida) are `Bool` inputs. The base aid levels of Portaria 195/98 are a parameter.

## Notes (not findings)
* `douro_instalments_sum`, `other_instalments_sum`: the instalment schedules add up to the per-hectare premiums.
* `equipment_aid_le_20pct`: with the 40 % cap of art. 61 c) and the 50 % rate of art. 60 n.º 1, aid on specific
  equipment never exceeds 20 % of the project's total expenses.
* Art. 60 n.º 3 gives no percentage above 20 ha: under both readings such hectares (reading M) or such projects
  (reading B) get no premium. Reading choice left to the reader; not reported as a finding.
* Art. 70, read literally, foresees the extension only in the context of a non-execution "por causa imputável ao
  beneficiário"; delays not imputable to the beneficiary have no rule here. Modelled as written.
* Art. 65 n.º 1 cross-refers to "subsecção II da secção II do capítulo II da Portaria n.º 195/98", not read here.

## Left out
* The despacho priority criteria (art. 67 n.º 3), document lists (art. 67 n.º 2), and the content of art. 71's
  semester corrections (judgment on "grau de execução").
-/

namespace Law.Acts.Portaria_196_1998.P014

open Law
open Law.Prazos (addMonths)

/-! ## Art. 60 — vineyard restructuring aid -/

/-- Source: Portaria 196/1998 [anexo] art. 60 n.º 1 (vigor 1900-01-01). Grant rate: 65 %, or 50 % for specific
equipment (milli-percent). -/
def aidRate (specificEquipment : Bool) : Rate :=
  if specificEquipment then 50000 else 65000

/-- Source: Portaria 196/1998 [anexo] art. 60 n.º 1 (vigor 1900-01-01). Grant (subvenção a fundo perdido) on the
eligible expenses, exact in units of 10⁻⁵ centavo. -/
def aid (eligible : Cents) (specificEquipment : Bool) : Int :=
  scaled eligible (aidRate specificEquipment)

/-- Source: Portaria 196/1998 [anexo] art. 60 n.º 2 a), b) (vigor 1900-01-01). Complementary premium per hectare
restructured, in escudos: 500 000$00 in the Região Demarcada do Douro, 300 000$00 elsewhere. -/
def premiumPerHa (douro : Bool) : Nat :=
  if douro then 500000 else 300000

/-- Source: Portaria 196/1998 [anexo] art. 60 n.º 2 a), b) (vigor 1900-01-01). The three annual instalments per
hectare, in escudos: Douro 200 000 then 150 000 and 150 000; elsewhere three equal instalments. -/
def instalmentsPerHa (douro : Bool) : List Nat :=
  if douro then [200000, 150000, 150000] else [100000, 100000, 100000]

theorem douro_instalments_sum : (instalmentsPerHa true).foldl (· + ·) 0 = premiumPerHa true := by decide
theorem other_instalments_sum : (instalmentsPerHa false).foldl (· + ·) 0 = premiumPerHa false := by decide
theorem three_instalments (d : Bool) : (instalmentsPerHa d).length = 3 := by cases d <;> rfl

/-- Source: Portaria 196/1998 [anexo] art. 60 n.º 3 a), b) (vigor 1900-01-01). Reading M (marginal): the first
10 ha (1000 a) at 100 %, the part above 10 ha and up to 20 ha at 50 %, nothing above 20 ha. Result in centavos
(escudos per ha × ares). -/
def premiumMarginal (douro : Bool) (ares : Nat) : Nat :=
  premiumPerHa douro * min ares 1000 + (premiumPerHa douro / 2) * (min ares 2000 - min ares 1000)

/-- Source: Portaria 196/1998 [anexo] art. 60 n.º 3 a), b) (vigor 1900-01-01). Reading B (bracket of the whole
area): up to 10 ha all at 100 %; above 10 and up to 20 ha all at 50 %; above 20 ha no percentage given (0). -/
def premiumBracket (douro : Bool) (ares : Nat) : Nat :=
  if ares ≤ 1000 then premiumPerHa douro * ares
  else if ares ≤ 2000 then (premiumPerHa douro / 2) * ares
  else 0

theorem readings_agree_le_10ha (d : Bool) (a : Nat) (h : a ≤ 1000) :
    premiumMarginal d a = premiumBracket d a := by
  unfold premiumMarginal premiumBracket
  have h1 : min a 1000 = a := Nat.min_eq_left h
  have h2 : min a 2000 = a := Nat.min_eq_left (by omega)
  simp [h, h1, h2]

/-- Reading B: restructuring one more are above 10 ha cuts the premium almost by half. -/
theorem bracket_cliff_10ha (d : Bool) : premiumBracket d 1001 < premiumBracket d 1000 := by
  cases d <;> decide

/-- Reading B: a project above 20 ha gets no complementary premium at all. -/
theorem bracket_zero_above_20ha (d : Bool) (a : Nat) (h : 2000 < a) : premiumBracket d a = 0 := by
  unfold premiumBracket
  simp [show ¬ a ≤ 1000 by omega, show ¬ a ≤ 2000 by omega]

/-- Reading M is monotone in the restructured area. -/
theorem marginal_mono (d : Bool) (a b : Nat) (h : a ≤ b) :
    premiumMarginal d a ≤ premiumMarginal d b := by
  unfold premiumMarginal
  cases d <;> simp [premiumPerHa] <;> omega

/-- Reading M is capped at the value of 15 ha at 100 % (10 ha + 10 ha × 50 %). -/
theorem marginal_cap (d : Bool) (a : Nat) : premiumMarginal d a ≤ premiumPerHa d * 1500 := by
  unfold premiumMarginal
  cases d <;> simp [premiumPerHa] <;> omega

/-- Source: Portaria 196/1998 [anexo] art. 60 n.º 4 (vigor 1900-01-01). The first premium instalment is paid within
one year of the first payment of the investment aid. -/
def firstInstalmentDeadline (firstAidPayment : Date) : Date :=
  addMonths firstAidPayment 12

def firstInstalmentOnTime (firstAidPayment paid : Date) : Bool :=
  decide (paid ≤ firstInstalmentDeadline firstAidPayment)

/-! ## Art. 61 — expenses covered by the art. 60 n.º 1 aid -/

inductive Expense
  | implantacao
  | rega
  | equipamentoEspecifico
  deriving DecidableEq, Repr

/-- Source: Portaria 196/1998 [anexo] art. 61 a), b), c) (vigor 1900-01-01). An expense may receive the aid:
a) implantação always; b) irrigation equipment only for table-grape vineyards; c) specific equipment only as a
complement to a)/b) expenses and if it is at most 40 % of total project expenses. -/
def expenseEligible (e : Expense) (tableGrapes complementsAB : Bool) (equipment total : Cents) : Bool :=
  match e with
  | .implantacao => true
  | .rega => tableGrapes
  | .equipamentoEspecifico => complementsAB && decide (equipment * 100 ≤ 40 * total)

/-- With the 40 % cap (art. 61 c)) and the 50 % rate (art. 60 n.º 1), aid on specific equipment is at most 20 %
of the total project expenses (in milli-percent units: 20 % = 20000). -/
theorem equipment_aid_le_20pct (tg : Bool) (eq tot : Cents)
    (h : expenseEligible .equipamentoEspecifico tg true eq tot = true) :
    aid eq true ≤ scaled tot 20000 := by
  simp [expenseEligible] at h
  unfold aid scaled aidRate
  simp only [Cents, if_true] at *
  omega

/-! ## Art. 63 and 65 — chapter VI (small projects and majorações) -/

/-- Source: Portaria 196/1998 [anexo] art. 63 a), b), c) (vigor 1900-01-01). Projects covered by chapter VI. -/
inductive Ch6Kind
  | small        -- a) investment below 45 000 ECU, exploração needing no more than 1 UHT
  | coFinanced   -- b) co-financed aid under Portaria 195/98
  | national     -- c) national aid under Portaria 195/98
  deriving DecidableEq, Repr

/-- Source: Portaria 196/1998 [anexo] art. 63 a) (vigor 1900-01-01). Investment (ECU cents) below 45 000 ECU and
labour need (hundredths of UHT) not above 1 UHT. -/
def smallProjectEligible (investmentEcuCents : Int) (uhtCenti : Nat) : Bool :=
  decide (investmentEcuCents < 4500000) && decide (uhtCenti ≤ 100)

/-- Source: Portaria 196/1998 [anexo] art. 63 a), b), c) (vigor 1900-01-01). Membership in each scope. -/
def inScope (k : Ch6Kind) (investmentEcuCents : Int) (uhtCenti : Nat) (coFin natAid : Bool) : Bool :=
  match k with
  | .small => smallProjectEligible investmentEcuCents uhtCenti
  | .coFinanced => coFin
  | .national => natAid

/-- Source: Portaria 196/1998 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Majoração on the Portaria 195/98 aid
levels: 10 pp for art. 63 b), 7,5 pp for art. 63 c) (milli-percent). Art. 63 a) projects follow art. 65 n.º 1
(Portaria 195/98 rules), so no majoração here. -/
def majoracao : Ch6Kind → Rate
  | .small => 0
  | .coFinanced => 10000
  | .national => 7500

/-- Source: Portaria 196/1998 [anexo] art. 65 n.ºs 3, 4 (vigor 1900-01-01). Extra aid: the majoração applies only to
the investment fraction aided as a grant (n.º 3); tractors above 15 cv in explorações in regiões favorecidas are
excluded from that base (n.º 4). Amounts in centavos, result in 10⁻⁵ centavo. -/
def extraAid (k : Ch6Kind) (grantFraction tractorCost : Cents) (tractorCv : Nat) (favoured : Bool) : Int :=
  let excluded : Cents := if favoured && decide (15 < tractorCv) then tractorCost else 0
  scaled (grantFraction - excluded) (majoracao k)

/-- Source: Portaria 196/1998 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Resulting aid level on the grant fraction:
the Portaria 195/98 level (parameter) plus the majoração. -/
def aidLevel (baseLevel195 : Rate) (k : Ch6Kind) : Rate := baseLevel195 + majoracao k

/-- The extra aid never exceeds 10 % of the grant fraction (for a non-negative excluded tractor cost). -/
theorem extraAid_le_10pct (k : Ch6Kind) (g t : Cents) (cv : Nat) (fav : Bool) (ht : 0 ≤ t) (hg : t ≤ g) :
    extraAid k g t cv fav ≤ scaled g 10000 := by
  unfold extraAid scaled
  simp only [Cents] at *
  cases k <;> cases fav <;> simp [majoracao] <;> (try split) <;> omega

/-! ## Art. 67, 68, 70, 71 — procedure -/

/-- Source: Portaria 196/1998 [anexo] art. 67 n.ºs 1, 3 (vigor 1900-01-01). Applications are accepted all year
round; IFADAP decides within three months of receipt. -/
def decisionDeadline (received : Date) : Date := addMonths received 3

def decisionOnTime (received decided : Date) : Bool :=
  decide (received ≤ decided) && decide (decided ≤ decisionDeadline received)

/-- Source: Portaria 196/1998 [anexo] art. 68 (vigor 1900-01-01). The contract with IFADAP is concluded within at
most one month of the approval decision. -/
def contractDeadline (approval : Date) : Date := addMonths approval 1

def contractOnTime (approval signed : Date) : Bool :=
  decide (signed ≤ contractDeadline approval)

/-- Source: Portaria 196/1998 [anexo] art. 70 (vigor 1900-01-01). Outcome when the investment is not executed in the
contractual period for a cause imputable to the beneficiary: IFADAP may rescind; in exceptional, duly justified
cases the period may be extended up to six months, or by an adequate period (judgment) for seasonal projects. -/
inductive Art70Outcome
  | noRule                       -- non-execution not imputable to the beneficiary: art. 70 silent
  | mayRescind                   -- rescission open to IFADAP
  | mayExtendUpTo (months : Nat) -- extension up to this many months
  | mayExtendAdequate            -- seasonal: adequate period
  deriving DecidableEq, Repr

def art70 (imputable exceptional seasonal : Bool) : Art70Outcome :=
  if !imputable then .noRule
  else if !exceptional then .mayRescind
  else if seasonal then .mayExtendAdequate
  else .mayExtendUpTo 6

/-- Source: Portaria 196/1998 [anexo] art. 70 (vigor 1900-01-01). An extension of `k` months of the execution
period is admissible (non-seasonal case) only if `k ≤ 6`. -/
def extensionAdmissible (imputable exceptional seasonal : Bool) (k : Nat) : Bool :=
  match art70 imputable exceptional seasonal with
  | .mayExtendUpTo m => decide (k ≤ m)
  | .mayExtendAdequate => true
  | _ => false

def extendedDeadline (deadline : Date) (k : Nat) : Date := addMonths deadline k

theorem extension_needs_exceptional (i s : Bool) (k : Nat) :
    extensionAdmissible i false s k = false := by
  cases i <;> rfl

/-- Source: Portaria 196/1998 [anexo] art. 71 (vigor 1900-01-01). The GPPAA proposes the indicative regional
approval values for year `y` by 31 December of year `y - 1`; they are corrected each semester. -/
def gppaaDeadline (y : Nat) : Date := ⟨y - 1, 12, 31⟩

def gppaaOnTime (y : Nat) (proposed : Date) : Bool := decide (proposed ≤ gppaaDeadline y)

/-- Source: Portaria 196/1998 [anexo] art. 71 (vigor 1900-01-01). Number of corrections per year (semiannual). -/
def correctionsPerYear : Nat := 2

end Law.Acts.Portaria_196_1998.P014
