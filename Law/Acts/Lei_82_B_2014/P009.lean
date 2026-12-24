import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 82-B/2014 (Orçamento do Estado para 2015), ctx `corpo` — batch 009

Arts. 55, 57, 61, 63, 64, 66, 70, 74, 75, 78, 79, 80, 83, 84 and 85.

## Formalized
* art. 55: no compensação por caducidade for MEC teachers if a new contract is concluded by 31 December of the
  following school year, and payment only from 1 January of that school year.
* art. 57: ceiling of 400 doutorados / 13 429 890 € of FCT in 2015, with the cumulative quarterly ceilings.
* art. 61: the 2015 operating-cost targets of the public companies (15 % cut for loss-making ones, falling weight of the
  costs for those with positive EBITDA, communications/travel at the 2014 level, vehicle costs, 3 % debt growth).
* art. 63: the 3 % / 2 % minimum staff reduction of indebted municipalities, the exclusions of n.º 3, the inclusions of
  n.º 4 and the cut of transfers of n.º 2 and 5.
* art. 64: conditions for recruitment in municipalities, the six-month deadline for homologation, the nullity and the
  cut of transfers, the quarterly report to the DGAL.
* art. 66: quarterly report to the DGAL and the equivalence of failure to report to non-compliance.
* art. 70: the quarterly deadline (day 15) and the consequence of failure for military personnel processes.
* art. 74: ceiling of the recapitalization of the Hospitais E. P. E.
* art. 75: scope of the prior binding opinion on service contracts, the 5 000 € threshold, the exemptions, the base of
  the reduction, the opinion's requirements, the nullity.
* art. 78: the cap on pension complements in loss-making public companies.
* art. 79: the contribuição extraordinária de solidariedade (brackets, n.º 5 floor, n.º 6 payments, n.º 10 phase-out,
  beneficiary of the revenue, deadlines).
* art. 80: means-tested subvenções vitalícias (limit of 2 000 €, deadline of the IRS declaration, advance, settlement).
* art. 83 n.º 2: the sustainability factor for requests received up to 2013-12-31.
* art. 84: relevance for retirement of the pré-reforma period.
* art. 85: the right to have the 2010-12-31 remuneration used, with the deadline of 90 working days.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); a rate times money is in units of 10⁻⁵ cent (`scaled`).
* "Ano letivo" Y/Y+1 is identified with its first calendar year `Y`. Art. 55: "31 de dezembro do ano letivo seguinte"
  is read as 31 December of `Y+1` (the school year `Y+1/Y+2` begins in September `Y+1`), and "1 de janeiro do ano letivo
  seguinte" as 1 January `Y+2` (that school year contains it). With this reading the payment date is exactly the day
  after the last day for the new contract (`art55_pagamento_depois_do_prazo`). If the first reading were applied to both
  ("ano letivo seguinte" = calendar year `Y+1` for both), the payment of n.º 2 (1 January `Y+1`) would come before the end
  of the window of n.º 1 (31 December `Y+1`); that reading is incoherent and is not used.
* Fixed dates for an act (art. 64 n.º 7, art. 70 n.º 2, art. 79 n.os 7 and 8, art. 80 n.º 3): one
  that falls on a Sunday or holiday passes to the next working day (Código Civil, art. 279 e)).
  The 31 December of art. 55 is a condition of the right, not a period for an act, and does not
  move.
* Art. 64 n.º 3: the "seis meses" end on the same day of the sixth following month, or on its last
  day if it has no such day. It is a period of an administrative procedure, so an end on a closed
  day passes to the next working day (CPA, art. 87 f)).
  The six months are counted without a stop on weekends and holidays. To the letter, CPA art. 87 c)
  and d) only leave out that stop above six months, but the CPA does not say how to suspend a period
  in months, and the reading followed gives the earliest end.
* Corpo de Deus, 5 October, 1 November and 1 December were not holidays from 2013 to 2015 (Lei
  23/2012 art. 10 n.º 1), so the periods are counted with `calendario`.
* Art. 63: the required reduction is the number of workers rounded up (`ceil`), as one cannot
  dismiss a fraction; "dívida total ultrapasse" 2,25 times the average is strict (exactly 2,25
  gives 2 %). The remuneration cut of n.º 2/5 is the sum of the lowest annual remunerations, as
  many as the missing workers; the list is sorted inside the definition. To the letter, n.º 2
  takes the saving of the whole reduction "prevista", even if part of it was made
  (`art63CorteLiteral`); the two can differ when part was made (`art63_leituras_diferem`).
* Art. 61 n.º 1 a): "EBITDA nulo" is read as at least zero: it asks for a balanced budget, and a
  profit meets it. The hospitals E. P. E. are excepted only from n.º 1, where the exception is
  written; n.os 4 and 5 speak of "empresas públicas", and n.º 3 names no one. In the other reading
  the exception covers the whole article, and n.os 3 to 5 do not apply to them.
* Art. 61 n.º 1 b): "redução do peso" is read as strictly smaller opex/volume ratio than in the reference year the
  caller gives (the article does not fix it); compared by cross-multiplication.
* Art. 75 n.º 1: the reduction is only for contracts of the entities of n.º 3 that are renewed in
  2015, or concluded in 2015 with the same object or counterparty as one in force in 2014. A new
  contract with no such antecedent is out.
* Art. 75: facts left to judgment (scope, "serviços essenciais", framework agreement, ...) are `Bool` inputs. The
  percentage of the reduction of n.º 1 is in Lei 75/2014 and is not in this text, so only its base is encoded.
  N.º 20 is read as not dispensing the opinion for tarefa/avença contracts for which the check of n.º 6 a) is required.
* Art. 78: "resultados líquidos negativos nos três últimos exercícios" is all three negative; after three consecutive
  positive years the cap no longer applies (n.º 6). The result is `none` when the payment is not limited.
* Art. 79: the 14th month and the Christmas subsidy are payments of their own (n.º 6), so the
  function takes one payment. In 2016 the percentages are halved and from 2017 they are zero (n.º
  10). The article sets no rate for the years before 2015, which had their own budgets.
* Art. 84: the day on which the subscriber "completa 55 anos" is the 55th birthday (29 February
  birthdays are not treated). The law entered into force on 1 January 2015 (art. 261 n.º 1), and
  that day already counts.
* Art. 85: the statute does not say what starts the 90 days; the starting date is a parameter. It
  is a request to the CGA, an administrative procedure, so the days are working days (CPA, art. 87
  c)); art. 72 of the CPA of 1991, in force until April 2015, counted them in the same way. From
  the entry into force, the last day is 11 May 2015.

## Observation: art. 80 was declared unconstitutional
The DB says of art. 80: "Declarada Inconstitucionalidade pelo/a Acórdão do Tribunal Constitucional
n.º 3/2016 - Diário da República n.º 22/2016, Série I de 2016-02-02, produz efeitos a partir de
2016-01-13". The definitions formalize the text of the article, and do not say what was due after
the decision.

## Findings
None. (Observations proved as theorems, which are consequences of the text and not defects: `ces_n5_nunca_aplica`,
`art78_n5_no_limite_600`.)

## Left out
Art. 57 n.º 2 (type of contract; no decidable condition beyond the dispensation of the parecer), art. 61 n.º 1
"designadamente", art. 63 n.º 4 "influência dominante" (a `Bool` input), art. 64 n.º 1, 5, 6, 8, 9 (scope, precedence,
legal nature), art. 70 n.º 1 (list of data), n.º 3, 5, 6, art. 75 n.º 7, 11 to 13, 19 and the percentage of n.º 1, art. 78
n.º 7 and 8, art. 79 n.º 2, 3, 9, 11, art. 80 n.º 1 (means-test regime of DL 70/2010), art. 83 n.º 1, art. 84 n.º 1
(relevance "nos termos do regime geral") and n.º 4.
-/

namespace Law.Acts.Lei_82_B_2014.P009

open Law
open Law.Prazos (addMonths ccOpen cpaEnd pt roll)

/-! ## Date helpers -/

/-- The holidays that did not count from 2013 to 2015: Corpo de Deus, 5 October, 1 November and 1
December. Source: Lei 23/2012 [corpo] art. 10 n.º 1 (vigor 2013-10-01); they are back in Lei 7/2009
[anexo] art. 234 n.º 1 (vigor 2016-04-02). -/
def feriadoSuspenso (n : Nat) : Bool :=
  let d := Date.ofDays n
  decide (2013 ≤ d.y ∧ d.y ≤ 2015) &&
    (n == Law.Prazos.easter d.y + 60 || (d.m == 10 && d.d == 5) || (d.m == 11 && d.d == 1) ||
      (d.m == 12 && d.d == 1))

/-- The national calendar, without those holidays in 2013 to 2015. -/
def calendario : Law.Prazos.Cal :=
  { pt with hol := fun n => pt.hol n && !feriadoSuspenso n }

/-- A fixed date for an act: a Sunday or holiday passes to the next working day.
Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). -/
def dataParaAto (d : Date) : Date := Date.ofDays (roll (ccOpen calendario) d.toDays)

/-- Day `d` (clamped) of the month following the end of quarter `q` (1 to 4) of year `y`. -/
def dayOfMonthAfterQuarter (y q d : Nat) : Date :=
  let qm := 3 * q
  if qm ≥ 12 then ⟨y + 1, 1, min d 31⟩
  else ⟨y, qm + 1, min d (Date.daysInMonth y (qm + 1))⟩

/-- Last day of the month following the end of quarter `q` of year `y`. -/
def endOfMonthAfterQuarter (y q : Nat) : Date := dayOfMonthAfterQuarter y q 31

/-- Last day of quarter `q` of year `y`. -/
def quarterEnd (y q : Nat) : Date :=
  ⟨y, 3 * q, Date.daysInMonth y (3 * q)⟩

/-- Day `d` of the month after the month of `t` (year rolls over in December). -/
def dayOfNextMonth (t : Date) (d : Nat) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, d⟩ else ⟨t.y, t.m + 1, d⟩

/-! ## Art. 55 -/

/-- Source: Lei 82-B/2014 [corpo] art. 55 n.º 1 (vigor 1900-01-01). Last day for the new successive contract so that
the compensação por caducidade is not due: 31 December of the school year following the one (`anoLetivo`, first calendar
year) in which the contract lapsed. -/
def art55PrazoNovoContrato (anoLetivo : Nat) : Date := ⟨anoLetivo + 1, 12, 31⟩

/-- Source: Lei 82-B/2014 [corpo] art. 55 n.º 1 (vigor 1900-01-01). Compensation due to a MEC fixed-term teacher: zero
if a new successive contract is concluded by the deadline (`novoContrato = none` means none was concluded), otherwise the
compensation of arts. 293 n.º 3 / 294 n.º 4 LTFP, given as `compensacao`. -/
def art55CompensacaoDevida (anoLetivo : Nat) (novoContrato : Option Date) (compensacao : Cents) : Cents :=
  match novoContrato with
  | some d => if d ≤ art55PrazoNovoContrato anoLetivo then 0 else compensacao
  | none => compensacao

/-- Source: Lei 82-B/2014 [corpo] art. 55 n.º 2 (vigor 1900-01-01). Earliest date of payment of the compensation that
turned out to be due: 1 January of the school year following that of the lapse. -/
def art55PrimeiroPagamento (anoLetivo : Nat) : Date := ⟨anoLetivo + 2, 1, 1⟩

/-- The payment date is exactly the day after the last day of the window, so no compensation is paid while the
teacher can still avoid it. -/
theorem art55_pagamento_depois_do_prazo (a : Nat) :
    art55PrazoNovoContrato a < art55PrimeiroPagamento a := by
  show Date.key _ < Date.key _
  simp [art55PrimeiroPagamento, art55PrazoNovoContrato, Date.key]
  omega

/-! ## Art. 57 -/

/-- Source: Lei 82-B/2014 [corpo] art. 57 n.º 1 (vigor 1900-01-01). Maximum number of new doutorado contracts in 2015. -/
def art57MaxContratacoes : Nat := 400

/-- Source: Lei 82-B/2014 [corpo] art. 57 n.º 1 (vigor 1900-01-01). Maximum total public expenditure: 13 429 890 €. -/
def art57MaxDespesa : Cents := 1342989000

/-- Source: Lei 82-B/2014 [corpo] art. 57 n.º 3 (vigor 1900-01-01). Cumulative ceiling at the end of quarter `q` (1 to 4):
100, 200, 300, 400. -/
def art57TetoAcumulado (q : Nat) : Nat := if q ≥ 4 then 400 else 100 * q

/-- Source: Lei 82-B/2014 [corpo] art. 57 n.º 1 (vigor 1900-01-01). A plan is valid if the cumulative numbers `c1 ≤ c2 ≤
c3 ≤ c4` at the end of each quarter respect the ceilings of n.º 3, the total respects n.º 1 and the expenditure is within
the limit. -/
def art57PlanoValido (c1 c2 c3 c4 : Nat) (despesa : Cents) : Bool :=
  c1 ≤ art57TetoAcumulado 1 && c2 ≤ art57TetoAcumulado 2 && c3 ≤ art57TetoAcumulado 3 &&
  c4 ≤ art57TetoAcumulado 4 && c1 ≤ c2 && c2 ≤ c3 && c3 ≤ c4 && c4 ≤ art57MaxContratacoes &&
  despesa ≤ art57MaxDespesa

/-- The ceiling is on the cumulative number, so unused quota carries over: all 400 can be hired in the fourth quarter. -/
theorem art57_quota_transita : art57PlanoValido 0 0 0 400 art57MaxDespesa = true := by decide

/-- No more than 100 can be hired in the first quarter and no more than 200 up to the second. -/
theorem art57_primeiro_trimestre (c1 c2 c3 c4 : Nat) (d : Int)
    (h : art57PlanoValido c1 c2 c3 c4 d = true) : c1 ≤ 100 ∧ c2 ≤ 200 := by
  simp [art57PlanoValido, art57TetoAcumulado, art57MaxContratacoes] at h
  omega

/-! ## Art. 61 -/

/-- Source: Lei 82-B/2014 [corpo] art. 61 n.º 1 a), 2 (vigor 1900-01-01). Costs of a loss-making company relevant for
the 15 % cut: cost of goods sold and materials, external supplies and services, and personnel costs; termination
payments are not personnel costs (n.º 2). -/
def art61CustosRelevantes (cmvmc fse pessoal indemnizacoesRescisao : Cents) : Cents :=
  cmvmc + fse + (pessoal - indemnizacoesRescisao)

/-- Source: Lei 82-B/2014 [corpo] art. 61 n.º 1 a) (vigor 1900-01-01). A loss-making public
company (not a hospital EPE) complies if its 2015 EBITDA is not negative and its relevant costs
are at least 15 % below those of 2010. -/
def art61DeficitariaCumpre (hospitalEPE : Bool) (ebitda2015 custos2010 custos2015 : Cents) : Bool :=
  hospitalEPE || (decide (0 ≤ ebitda2015) && custos2015 * 100 ≤ custos2010 * 85)

/-- With any EBITDA from zero up, only the cut of the costs decides. -/
theorem art61_so_o_corte_decide (ebitda c2010 c2015 : Cents) (h : 0 ≤ ebitda) :
    art61DeficitariaCumpre false ebitda c2010 c2015 = decide (c2015 * 100 ≤ c2010 * 85) := by
  simp [art61DeficitariaCumpre, h]

/-- Source: Lei 82-B/2014 [corpo] art. 61 n.º 1 b) (vigor 1900-01-01). A company with positive EBITDA complies if the
weight of operating costs in turnover (net of operating subsidies and compensatory payments) falls: strictly smaller
ratio than in the reference year, by cross-multiplication (turnovers positive). -/
def art61EbitdaPositivoCumpre (hospitalEPE : Bool) (gastosRef volumeRef gastos2015 volume2015 : Cents) : Bool :=
  hospitalEPE || (0 < volumeRef && 0 < volume2015 && gastos2015 * volumeRef < gastosRef * volume2015)

/-- Source: Lei 82-B/2014 [corpo] art. 61 n.º 3 (vigor 1900-01-01). Communications, travel, allowances and lodging costs
must stay at the level of 31 December 2014, unless the increase comes from internationalization or activity growth duly
justified and accepted by the supervisory entities. -/
def art61DeslocacoesCumpre (gastos2014 gastos2015 : Cents)
    (aumentoJustificadoEAceite : Bool) : Bool :=
  gastos2015 ≤ gastos2014 || aumentoJustificadoEAceite

/-- Source: Lei 82-B/2014 [corpo] art. 61 n.º 4 (vigor 1900-01-01). The fleet costs in 2015 must be lower than at
31 December 2014. -/
def art61FrotaCumpre (gastos2014 gastos2015 : Cents) : Bool := gastos2015 < gastos2014

/-- Source: Lei 82-B/2014 [corpo] art. 61 n.º 5 (vigor 1900-01-01). Debt growth (remunerated financing corrected by paid-up
capital) is limited to 3 %. -/
def art61EndividamentoCumpre (divida2014 divida2015 : Cents) : Bool :=
  scaled divida2015 100000 ≤ scaled divida2014 (100000 + 3000)

/-! ## Art. 63 -/

/-- Source: Lei 82-B/2014 [corpo] art. 63 n.º 1 (vigor 1900-01-01). Minimum reduction (milli-percent) of the number of
workers: 3 % if the total debt exceeds 2,25 times the average current net revenue of the three previous years
(strict), 2 % in the other cases. Only applies to municipalities above the debt limit of art. 52 of Lei 73/2013. -/
def art63TaxaReducao (dividaTotal mediaReceita3Anos : Cents) : Rate :=
  if dividaTotal * 100 > mediaReceita3Anos * 225 then 3000 else 2000

/-- Source: Lei 82-B/2014 [corpo] art. 63 n.º 1, 3, 4 (vigor 1900-01-01). Base of the reduction: workers at 2014-12-31,
without the staff for transferred competences and assisted digital service (n.º 3) and with those of dominated local
companies and mobility workers (n.º 4). -/
def art63Base (trabalhadores2014 pessoalExcluidoN3 pessoalIncluidoN4 : Nat) : Nat :=
  trabalhadores2014 - pessoalExcluidoN3 + pessoalIncluidoN4

/-- Source: Lei 82-B/2014 [corpo] art. 63 n.º 1 (vigor 1900-01-01). Minimum number of workers to be shed: the base times
the rate, rounded up. -/
def art63ReducaoMinima (base : Nat) (taxa : Rate) : Nat := (base * taxa.toNat + 99999) / 100000

/-- Source: Lei 82-B/2014 [corpo] art. 63 n.º 2, 5 (vigor 1900-01-01). Cut of the transfers of the State budget for a
missing reduction: the sum of the lowest annual remunerations, as many as the workers still missing. -/
def art63CorteTransferencias (reducaoMinima reducaoEfetiva : Nat) (remuneracoesAnuais : List Cents) : Cents :=
  ((remuneracoesAnuais.mergeSort (· ≤ ·)).take (reducaoMinima - reducaoEfetiva)).foldl (· + ·) 0

/-- Source: Lei 82-B/2014 [corpo] art. 63 n.º 2, 5 (vigor 1900-01-01). The literal reading of the
same cut: the saving of the whole reduction required, unless it was made. -/
def art63CorteLiteral (reducaoMinima reducaoEfetiva : Nat)
    (remuneracoesAnuais : List Cents) : Cents :=
  if reducaoMinima ≤ reducaoEfetiva then 0
  else art63CorteTransferencias reducaoMinima 0 remuneracoesAnuais

/-- One worker short of a reduction of two: the cut is one annual pay, or both to the letter. -/
theorem art63_leituras_diferem :
    art63CorteTransferencias 2 1 [1000000, 1200000] = 1000000 ∧
    art63CorteLiteral 2 1 [1000000, 1200000] = 2200000 := by
  constructor <;>
    simp [art63CorteLiteral, art63CorteTransferencias, List.mergeSort,
      List.MergeSort.Internal.splitInTwo]

/-- "Ultrapasse" is strict: a debt of exactly 2,25 times the average gives the 2 % rate. -/
theorem art63_limiar_estrito (d m : Int) (h : d * 100 = m * 225) : art63TaxaReducao d m = 2000 := by
  unfold art63TaxaReducao
  have : ¬ (d * 100 > m * 225) := by omega
  rw [if_neg this]

/-- If the effective reduction reaches the minimum no transfer is cut. -/
theorem art63_sem_corte (m e : Nat) (l : List Cents) (h : m ≤ e) : art63CorteTransferencias m e l = 0 := by
  unfold art63CorteTransferencias
  rw [Nat.sub_eq_zero_of_le h]
  simp

/-! ## Art. 64 -/

/-- Source: Lei 82-B/2014 [corpo] art. 64 n.º 2 (vigor 1900-01-01). The deliberative body may authorize a recruitment
procedure only if the requirements of arts. 62 n.º 2 to 6 and 47 n.º 2 b), d) hold (`requisitosOutrosArtigos`), the
recruitment is indispensable (a) and its cost is in the budget (b). -/
def art64PodeAutorizar (requisitosOutrosArtigos imprescindivel encargosOrcamentados : Bool) : Bool :=
  requisitosOutrosArtigos && imprescindivel && encargosOrcamentados

/-- Last day to homologate the final classification list: six months from the authorizing
deliberation, passed from a closed day to the next working day (renewal, if duly justified, is not
modelled). Source: Lei 82-B/2014 [corpo] art. 64 n.º 3 (vigor 1900-01-01); DL 4/2015 [anexo] art.
87 f) (vigor 1900-01-01). -/
def art64PrazoHomologacao (deliberacao : Date) : Date :=
  Date.ofDays (roll calendario.opn (addMonths deliberacao 6).toDays)

/-- Authorised on 11 April 2015: the end falls on Sunday, 11 October, and passes to Monday. -/
example : art64PrazoHomologacao ⟨2015, 4, 11⟩ = ⟨2015, 10, 12⟩ := by decide +kernel

example : art64PrazoHomologacao ⟨2015, 8, 31⟩ = ⟨2016, 2, 29⟩ := by decide +kernel

/-- 5 October and 1 December 2015 were working days. -/
example :
    art64PrazoHomologacao ⟨2015, 4, 5⟩ = ⟨2015, 10, 5⟩ ∧
    art64PrazoHomologacao ⟨2015, 6, 1⟩ = ⟨2015, 12, 1⟩ := by decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 64 n.º 3 (vigor 1900-01-01). The homologation is on time if by the deadline. -/
def art64HomologacaoEmPrazo (deliberacao homologacao : Date) : Bool :=
  decide (homologacao ≤ art64PrazoHomologacao deliberacao)

/-- Source: Lei 82-B/2014 [corpo] art. 64 n.º 4 (vigor 1900-01-01). A hiring made in violation is null and the transfers
are cut by the amount spent on it. -/
def art64Nula (emViolacao : Bool) : Bool := emViolacao

/-- Source: Lei 82-B/2014 [corpo] art. 64 n.º 4 (vigor 1900-01-01). Cut of the transfers: the amount spent on the
hirings made in violation. -/
def art64CorteTransferencias (despesasContratacoesEmViolacao : List Cents) : Cents :=
  despesasContratacoesEmViolacao.foldl (· + ·) 0

/-- Source: Lei 82-B/2014 [corpo] art. 64 n.º 7 (vigor 1900-01-01). Last day to inform the DGAL of the workers recruited
in quarter `q` of year `y`: the end of the following month, or the next working day. -/
def art64PrazoInformacaoDGAL (y q : Nat) : Date := dataParaAto (endOfMonthAfterQuarter y q)

/-- 31 January 2016 is a Sunday. -/
example : art64PrazoInformacaoDGAL 2015 4 = ⟨2016, 2, 1⟩ := by decide +kernel

/-! ## Art. 66 -/

/-- Source: Lei 82-B/2014 [corpo] art. 66 n.º 1 (vigor 1900-01-01). Day of the report to the DGAL: the end of each
quarter. -/
def art66DataReporte (y q : Nat) : Date := quarterEnd y q

/-- Source: Lei 82-B/2014 [corpo] art. 66 n.º 2 (vigor 1900-01-01). A violation of the duty to inform up to the end of
the 3rd quarter counts as non-compliance with the objectives of arts. 62 and 63. -/
def art66IncumprimentoObjetivos (cumpriuObjetivos violouDeverInformarAteT3 : Bool) : Bool :=
  !cumpriuObjetivos || violouDeverInformarAteT3

/-! ## Art. 70 -/

/-- Source: Lei 82-B/2014 [corpo] art. 70 n.º 2 (vigor 1900-01-01). Deadline for the quarterly information of the armed
forces branches: day 15 of the month following the quarter, or the next working day. -/
def art70PrazoInformacao (y q : Nat) : Date := dataParaAto (dayOfMonthAfterQuarter y q 15)

example : art70PrazoInformacao 2015 4 = ⟨2016, 1, 15⟩ := by decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 70 n.º 4 (vigor 1900-01-01). A military personnel process that depends on a
parecer of the finance and defence members of the Government is processed only if the branch complied with the
information duty. -/
def art70TramitacaoPermitida (cumpriuInformacao dependeDeParecer : Bool) : Bool :=
  cumpriuInformacao || !dependeDeParecer

/-! ## Art. 74 -/

/-- Source: Lei 82-B/2014 [corpo] art. 74 (vigor 1900-01-01). Ceiling of the recapitalization of the Hospitais E. P. E.
in 2015: 241 000 000 €. -/
def art74Teto : Cents := 24100000000

/-- Source: Lei 82-B/2014 [corpo] art. 74 (vigor 1900-01-01). A total recapitalization is allowed if within the ceiling. -/
def art74Permitida (total : Cents) : Bool := total ≤ art74Teto

/-! ## Art. 75 -/

/-- Facts about a services-acquisition contract for art. 75. -/
structure Contrato75 where
  /-- n.º 3: the buyer is one of the entities listed there. -/
  entidadeN3 : Bool
  /-- n.º 1: renewed in 2015, or concluded in 2015 with the same object or counterparty as one in
  force in 2014. -/
  sucedeContratoDe2014 : Bool
  valor : Cents
  tarefaOuAvenca : Bool
  avenca : Bool
  consultoriaTecnica : Bool
  /-- n.º 8 a) to e), n.º 8 exemptions taken together (essential services, framework agreement, between entities,
  lowest-price renewal, G19 mission). -/
  isencaoN8 : Bool
  /-- n.º 15: peripheral services of the Ministry of Foreign Affairs. -/
  isencaoN15 : Bool
  /-- n.º 16, 17 or 18: operational acquisitions, translation/expertise, IGFSS financial services. -/
  isencaoN16a18 : Bool
  /-- n.º 9: renewal already reduced and with a favourable opinion. -/
  renovacaoJaReduzidaN9 : Bool
  /-- n.º 10: third contract, after two reductions, with quantity and value not above the last reduction. -/
  terceiroContratoN10 : Bool
  /-- Entity is a higher-education institution or Camões, I. P. -/
  ensinoSuperiorOuCamoes : Bool
  /-- n.º 20: the rules of DL 107/2012 were complied with. -/
  cumpriuDL107 : Bool
  /-- n.º 20: the check of n.º 6 a) is imposed for a tarefa/avença contract. -/
  imposta6a : Bool

/-- Source: Lei 82-B/2014 [corpo] art. 75 n.º 4 (vigor 1900-01-01). Base of the reduction: the total value of the
contract, except for avenças, where it falls on the monthly amount; `valorMensal` is that monthly amount. -/
def art75BaseReducao (c : Contrato75) (valorMensal : Cents) : Cents :=
  if c.avenca then valorMensal else c.valor

/-- Source: Lei 82-B/2014 [corpo] art. 75 n.º 2 (vigor 1900-01-01). When the same counterparty provides several services
to the same buyer in 2015, the aggregate total value is considered. -/
def art75ValorAgregado (valores : List Cents) : Cents := valores.foldl (· + ·) 0

/-- Source: Lei 82-B/2014 [corpo] art. 75 n.º 1, 3, 8, 9, 10, 15 (vigor 1900-01-01). The reduction
of n.º 1 applies to a contract of an entity of n.º 3 that succeeds one in force in 2014, unless an
exemption of n.º 8, 9, 10 or 15 holds. -/
def art75SujeitoReducao (c : Contrato75) : Bool :=
  c.entidadeN3 && c.sucedeContratoDe2014 &&
    !(c.isencaoN8 || c.isencaoN15 || c.renovacaoJaReduzidaN9 || c.terceiroContratoN10)

/-- Source: Lei 82-B/2014 [corpo] art. 75 n.º 5, 8, 14, 15, 16, 17, 18, 20 (vigor 1900-01-01). The prior binding opinion
of the finance member is needed for an entity within `LTFP`/DL 47/2013 (`noAmbito`), except higher-education/Camões, the
exemptions of n.º 8, 15, 16 to 18, contracts up to 5 000 € that are not tarefa/avença, and (n.º 20) when DL 107/2012
was complied with, save tarefa/avença for which the check of n.º 6 a) is imposed. -/
def art75ParecerNecessario (noAmbito : Bool) (c : Contrato75) : Bool :=
  noAmbito && !c.ensinoSuperiorOuCamoes && !c.isencaoN8 && !c.isencaoN15 && !c.isencaoN16a18 &&
  !(c.valor ≤ 500000 && !c.tarefaOuAvenca) &&
  !(c.cumpriuDL107 && !(c.tarefaOuAvenca && c.imposta6a))

/-- Source: Lei 82-B/2014 [corpo] art. 75 n.º 6, 9, 10 (vigor 1900-01-01). The opinion can be given only if the n.º 2 of
art. 32 LTFP check and absence of requalification staff (a), the budget commitment declaration (b) and the compliance
with the reduction (c; nothing to check where n.º 1 does not apply, as in n.º 9 and 10) hold. -/
def art75ParecerPodeSerDado (c : Contrato75) (verificacaoA declaracaoCabimentoB reducaoCumpridaC : Bool) : Bool :=
  verificacaoA && declaracaoCabimentoB && (reducaoCumpridaC || !art75SujeitoReducao c)

/-- Source: Lei 82-B/2014 [corpo] art. 75 n.º 21 (vigor 1900-01-01). A contract is null if concluded or renewed without
a required opinion or without applying a due reduction. -/
def art75Nulo (noAmbito : Bool) (c : Contrato75) (parecerObtido reducaoAplicada : Bool) : Bool :=
  (art75ParecerNecessario noAmbito c && !parecerObtido) || (art75SujeitoReducao c && !reducaoAplicada)

/-- A new contract, with no antecedent in 2014, is not null for lack of a reduction. -/
theorem art75_contrato_novo_sem_reducao (n : Bool) (c : Contrato75)
    (h : c.sucedeContratoDe2014 = false) :
    art75Nulo n c true false = false := by
  simp [art75Nulo, art75SujeitoReducao, h]

/-- Source: Lei 82-B/2014 [corpo] art. 75 n.º 14 (vigor 1900-01-01). Up to 5 000 € (inclusive) a contract that is not a
tarefa/avença is excepted from the opinion. -/
theorem art75_limite_5000_inclusivo (c : Contrato75) (h1 : c.valor = 500000) (h2 : c.tarefaOuAvenca = false) :
    art75ParecerNecessario true c = false := by
  simp [art75ParecerNecessario, h1, h2]

/-! ## Art. 78 -/

/-- Source: Lei 82-B/2014 [corpo] art. 78 n.º 1 (vigor 1900-01-01). The regime applies to a public-sector company with
negative net results in the last three exercises at the date of entry into force. -/
def art78Abrangida (r1 r2 r3 : Int) : Bool := r1 < 0 && r2 < 0 && r3 < 0

/-- Source: Lei 82-B/2014 [corpo] art. 78 n.º 1, 3, 4, 5, 6, 8 (vigor 1900-01-01). Maximum monthly pension complement a
covered company may pay: `none` = unlimited (company not covered, complement fully financed by workers' contributions,
three consecutive positive years, or an approved restructuring agreement); otherwise `some 0` (suspended) or, in the case
of n.º 4 (company already paying at 2014-12-31 and total pensions ≤ 600 €), the lesser of the complement paid then and the
difference to 600 €. -/
def art78LimiteComplemento (abrangida financiadoPelosTrabalhadores tresAnosPositivos acordoAprovado : Bool)
    (jaPagavaEm20141231 : Bool) (complementoPago20141231 somaPensoes : Cents) : Option Cents :=
  if !abrangida || financiadoPelosTrabalhadores || tresAnosPositivos || acordoAprovado then none
  else if jaPagavaEm20141231 && somaPensoes ≤ 60000 then some (min complementoPago20141231 (60000 - somaPensoes))
  else some 0

/-- With the n.º 4 exception, pensions plus complement never exceed 600 € a month. -/
theorem art78_n5_no_limite_600 (paid pensions : Int) (h : pensions ≤ 60000) :
    ∃ L, art78LimiteComplemento true false false false true paid pensions = some L ∧ pensions + L ≤ 60000 := by
  refine ⟨min paid (60000 - pensions), ?_, ?_⟩
  · simp [art78LimiteComplemento, h]
  · omega

/-- At pensions of exactly 600 € the n.º 4 exception ("igual ou inferior") applies but n.º 5 allows a complement of
zero: the boundary of the exception is empty. -/
theorem art78_n4_fronteira_vazia (paid : Int) :
    art78LimiteComplemento true false false false true paid 60000 = some (min paid 0) := by
  simp [art78LimiteComplemento]

/-! ## Art. 79 -/

/-- Source: Lei 82-B/2014 [corpo] art. 79 n.º 1, 10 (vigor 1900-01-01). Rates of the CES
(milli-percent) of the 11-to-17 IAS bracket and the above-17 IAS bracket in `ano`: 15 % and 40 %
in 2015, halved in 2016, zero from 2017. `none` before 2015: the article does not cover those
years, and in 2014 there was a CES under Lei 83-C/2013 art. 76. -/
def cesTaxas (ano : Nat) : Option (Rate × Rate) :=
  if ano < 2015 then none
  else if ano = 2015 then some (15000, 40000)
  else if ano = 2016 then some (7500, 20000)
  else some (0, 0)

/-- Raw CES on one monthly payment `p` with the two rates (units of 10⁻⁵ cent): `r1` on the part above 11 IAS up to
17 IAS, `r2` on the part above 17 IAS. -/
def cesBruta (ias : Cents) (r1 r2 : Rate) (p : Cents) : Int :=
  max 0 (min p (17 * ias) - 11 * ias) * r1 + max 0 (p - 17 * ias) * r2

/-- CES on one payment with explicit rates: the bracket amount, but never more than what brings the gross payment down
to 11 IAS (n.º 5). In units of 10⁻⁵ cent. -/
def cesDevidaCom (ias : Cents) (r1 r2 : Rate) (p : Cents) : Int :=
  min (cesBruta ias r1 r2 p) (max 0 (p - 11 * ias) * 100000)

/-- Source: Lei 82-B/2014 [corpo] art. 79 n.º 1, 5, 6, 10 (vigor 1900-01-01). CES due on one monthly payment `p` (the 14th
month and the Christmas subsidy are separate payments, n.º 6) in year `ano`, given the IAS: the bracket amounts, but never
more than what brings the gross payment down to 11 IAS (n.º 5). In units of 10⁻⁵ cent; `none`
before 2015. -/
def cesDevida (ias : Cents) (ano : Nat) (p : Cents) : Option Int :=
  (cesTaxas ano).map fun t => cesDevidaCom ias t.1 t.2 p

/-- Source: Lei 82-B/2014 [corpo] art. 79 n.º 4 (vigor 1900-01-01). The base is the sum of all the benefits received by the
same holder, whatever their origin. -/
def cesSomaPrestacoes (prestacoes : List Cents) : Cents := prestacoes.foldl (· + ·) 0

/-- Source: Lei 82-B/2014 [corpo] art. 79 n.º 7 (vigor 1900-01-01). The CES goes to the IGFSS for social-security and CPAS
pensions, and to the CGA otherwise; `true` = IGFSS. -/
def cesRevertePara (pensaoSegurancaSocialOuCPAS : Bool) : Bool := pensaoSegurancaSocialOuCPAS

/-- Source: Lei 82-B/2014 [corpo] art. 79 n.º 7 (vigor 1900-01-01). The paying entities must
deduct and deliver the CES by day 15 of the month following the one in which the benefits fall due
(`devido` = a date in that month), or on the next working day. -/
def cesPrazoEntrega (devido : Date) : Date := dataParaAto (dayOfNextMonth devido 15)

/-- Source: Lei 82-B/2014 [corpo] art. 79 n.º 8 (vigor 1900-01-01). The entities must report to the CGA by day 20 of each
month the amounts paid in that month, or on the next working day. -/
def cesPrazoComunicacao (mes : Date) : Date := dataParaAto ⟨mes.y, mes.m, 20⟩

/-- 15 February and 20 December 2015 are Sundays. -/
example :
    cesPrazoEntrega ⟨2015, 1, 1⟩ = ⟨2015, 2, 16⟩ ∧
    cesPrazoComunicacao ⟨2015, 12, 1⟩ = ⟨2015, 12, 21⟩ := by
  decide +kernel

/-- From 2015 the rates are one of the three pairs of n.os 1 and 10. -/
theorem cesTaxas_casos (ano : Nat) (h : 2015 ≤ ano) :
    cesTaxas ano = some (15000, 40000) ∨ cesTaxas ano = some (7500, 20000) ∨
      cesTaxas ano = some (0, 0) := by
  unfold cesTaxas
  rw [if_neg (by omega)]
  split
  · exact Or.inl rfl
  · split
    · exact Or.inr (Or.inl rfl)
    · exact Or.inr (Or.inr rfl)

/-- The article says nothing about 2014. -/
example (ias p : Cents) : cesDevida ias 2014 p = none := rfl

/-- The n.º 5 floor never changes the result with the rates of n.º 1 (2015): the bracket amount
always leaves the gross payment above 11 IAS. -/
theorem ces_n5_nunca_aplica (ias p : Int) (hi : 0 ≤ ias) :
    cesDevida ias 2015 p = some (cesBruta ias 15000 40000 p) := by
  have e : cesDevida ias 2015 p = some (cesDevidaCom ias 15000 40000 p) := rfl
  rw [e, Option.some.injEq]
  unfold cesDevidaCom cesBruta
  omega

/-- No CES up to 11 IAS. -/
theorem ces_zero_ate_11_IAS (ias p : Int) (hi : 0 ≤ ias) (ano : Nat) (ha : 2015 ≤ ano)
    (h : p ≤ 11 * ias) : cesDevida ias ano p = some 0 := by
  rcases cesTaxas_casos ano ha with e | e | e <;>
    simp only [cesDevida, e, Option.map_some, Option.some.injEq, cesDevidaCom, cesBruta] <;> omega

/-- The net payment after CES never decreases when the gross payment increases: no cliff at 11 or
17 IAS (2015 rates). -/
theorem ces_liquido_monotono (ias p q : Int) (hi : 0 ≤ ias) (h : p ≤ q) :
    p * 100000 - cesDevidaCom ias 15000 40000 p ≤ q * 100000 - cesDevidaCom ias 15000 40000 q := by
  unfold cesDevidaCom cesBruta
  omega

/-- The CES is nondecreasing in the payment. -/
theorem ces_monotona (ias p q : Int) (hi : 0 ≤ ias) (h : p ≤ q) (ano : Nat) (ha : 2015 ≤ ano) :
    ∃ a b, cesDevida ias ano p = some a ∧ cesDevida ias ano q = some b ∧ a ≤ b := by
  rcases cesTaxas_casos ano ha with e | e | e <;>
    refine ⟨_, _, congrArg _ e, congrArg _ e, ?_⟩ <;>
    simp only [cesDevidaCom, cesBruta] <;> omega

/-- From 2017 no CES is due. -/
theorem ces_extinta_2017 (ias p : Int) (ano : Nat) (h : 2017 ≤ ano) :
    cesDevida ias ano p = some 0 := by
  have e : cesTaxas ano = some (0, 0) := by
    unfold cesTaxas
    rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]
  simp only [cesDevida, e, Option.map_some, Option.some.injEq, cesDevidaCom, cesBruta]
  omega

/-! ## Art. 80

Declared unconstitutional by Acórdão do Tribunal Constitucional n.º 3/2016, with effects from
2016-01-13. The definitions formalize the text. -/

/-- Source: Lei 82-B/2014 [corpo] art. 80 n.º 2 (vigor 1900-01-01). Reference value: 2 000 €. -/
def art80Referencia : Cents := 200000

/-- Source: Lei 82-B/2014 [corpo] art. 80 n.º 2, 9 (vigor 1900-01-01). Monthly subvenção payable from 1 January of the
next year, given the subvenção `s` and the average monthly income `r` of the beneficiary and household excluding the
subvenção: zero (suspended) if the income exceeds 2 000 €, otherwise limited to the difference to 2 000 €. The subvenções of
Lei 26/84 (`excecaoLei26_84`) are outside. -/
def art80Subvencao (excecaoLei26_84 : Bool) (s r : Cents) : Cents :=
  if excecaoLei26_84 then s else if r > art80Referencia then 0 else min s (art80Referencia - r)

/-- Source: Lei 82-B/2014 [corpo] art. 80 n.º 3 (vigor 1900-01-01). Last day to hand in the IRS
declaration (or certificate) for the previous year: 31 May, or the next working day. Art. 80 was
declared unconstitutional (see the section). -/
def art80PrazoDeclaracao (ano : Nat) : Date := dataParaAto ⟨ano, 5, 31⟩

/-- Source: Lei 82-B/2014 [corpo] art. 80 n.º 4 (vigor 1900-01-01). The payment is suspended at once if the declaration was
not delivered by the deadline of the year `ano`, and is again due from the first day of the month after delivery; `entrega =
none` means not delivered. -/
def art80Suspensa (ano : Nat) (entrega : Option Date) (hoje : Date) : Bool :=
  match entrega with
  | none => decide (art80PrazoDeclaracao ano < hoje)
  | some e => decide (art80PrazoDeclaracao ano < hoje) && decide (hoje < dayOfNextMonth e 1)
    && decide (art80PrazoDeclaracao ano < e)

/-- 31 May 2015 is a Sunday: on 1 June the payment is not yet suspended, on 2 June it is. -/
example :
    art80Suspensa 2015 none ⟨2015, 6, 1⟩ = false ∧
    art80Suspensa 2015 none ⟨2015, 6, 2⟩ = true := by
  decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 80 n.º 5, 6 (vigor 1900-01-01). An advance request received on `pedido` produces
effects from the month after it is received up to May of the following year. -/
def art80AntecipacaoVigente (pedido hoje : Date) : Bool :=
  decide (dayOfNextMonth pedido 1 ≤ hoje) && decide (hoje ≤ ⟨pedido.y + 1, 5, 31⟩)

/-- Source: Lei 82-B/2014 [corpo] art. 80 n.º 7 (vigor 1900-01-01). Final settlement in June of the next year, in the
following month: the difference between what was due and what was paid; positive is credited to the beneficiary, negative is
demanded from him. -/
def art80Acerto (devido pago : Cents) : Int := devido - pago

/-- Source: Lei 82-B/2014 [corpo] art. 80 n.º 8 (vigor 1900-01-01). Amount to repay for subvenções received in violation: the
excess of what was received over what was due, at least zero, deducted from later payments of the same year. -/
def art80Reposicao (recebido devido : Cents) : Cents := max 0 (recebido - devido)

/-- With the limit of n.º 2 b) the subvenção plus income never exceeds 2 000 € and there is no cliff at 2 000 €: the
subvenção is already zero when income equals the reference value. -/
theorem art80_sem_degrau (s r : Int) (hs : 0 ≤ s) (h : r ≤ art80Referencia) :
    r + art80Subvencao false s r ≤ art80Referencia ∧ art80Subvencao false s art80Referencia = 0 := by
  simp only [art80Referencia] at h
  refine ⟨?_, by simp [art80Subvencao, art80Referencia]; exact Int.min_eq_right hs⟩
  simp only [art80Subvencao, art80Referencia]
  simp only [Bool.false_eq_true, if_false]
  split <;> omega

/-! ## Art. 83 -/

/-- Source: Lei 82-B/2014 [corpo] art. 83 n.º 2 (vigor 1900-01-01). Sustainability factor (milli-percent) for a voluntary
retirement request received by the CGA up to 2013-12-31 and dispatched afterwards: the 2013 factor, unless the 2014 regime
is more favourable (a higher factor). -/
def art83Fator (recebido despachado : Date) (fator2013 fator2014 : Rate) (fatorNormal : Rate) : Rate :=
  if recebido ≤ ⟨2013, 12, 31⟩ && ⟨2013, 12, 31⟩ < despachado then max fator2013 fator2014 else fatorNormal

/-! ## Art. 84 -/

/-- Source: Lei 82-B/2014 [corpo] art. 261 n.º 1 (vigor 1900-01-01). The law enters into force on
1 January 2015. -/
def entradaEmVigor : Date := ⟨2015, 1, 1⟩

/-- Source: Lei 82-B/2014 [corpo] art. 84 n.º 1, 2, 3 (vigor 1900-01-01). A day of reduced or
suspended contract in pré-reforma counts for retirement if the law was already in force,
contributions to the CGA are kept by subscriber and employer, and, when before the 55th birthday
of the subscriber, only if the CGA does not bear the cost. -/
def art84DiaRelevante (nascimento dia : Date)
    (contribuicoesMantidas cgaResponsavel : Bool) : Bool :=
  decide (entradaEmVigor ≤ dia) && contribuicoesMantidas &&
    (decide (⟨nascimento.y + 55, nascimento.m, nascimento.d⟩ ≤ dia) || !cgaResponsavel)

/-! ## Art. 85 -/

/-- Source: Lei 82-B/2014 [corpo] art. 85 n.º 1 (vigor 1900-01-01). Last day to ask the CGA to use the remuneration in force
at 2010-12-31: 90 working days from `inicio` (not fixed by the text, so an input).
Source: DL 4/2015 [anexo] art. 87 b), c) and f) (vigor 1900-01-01). -/
def art85Prazo (inicio : Date) : Date := Date.ofDays (cpaEnd calendario false inicio.toDays 90)

/-- Counted from the entry into force. -/
theorem art85_prazo_desde_entrada_em_vigor : art85Prazo entradaEmVigor = ⟨2015, 5, 11⟩ := by
  decide +kernel

/-- Counted from 4 May 2015, across 4 June (Corpo de Deus), a working day in 2015. -/
example : art85Prazo ⟨2015, 5, 4⟩ = ⟨2015, 9, 8⟩ := by decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 85 n.º 1 (vigor 1900-01-01). The remuneration used in the pension: that of
31 December 2010 if the subscriber already met the conditions then, the regime uses the remuneration at retirement, and
the request is made within the deadline; otherwise the remuneration at retirement. -/
def art85Remuneracao (reuniaCondicoes2010 regimeUsaRemuneracaoAposentacao : Bool)
    (inicio pedido : Date) (remun2010 remunAposentacao : Cents) : Cents :=
  if reuniaCondicoes2010 && regimeUsaRemuneracaoAposentacao && decide (pedido ≤ art85Prazo inicio)
  then remun2010 else remunAposentacao

/-- Source: Lei 82-B/2014 [corpo] art. 85 n.º 2 (vigor 1900-01-01). For subscribers who retired voluntarily in 2014 the
same applies, with effects from the date of leaving the service for retirement. -/
def art85EfeitosDesde (aposentadoVoluntarioEm2014 : Bool) (desligacao : Date) : Option Date :=
  if aposentadoVoluntarioEm2014 then some desligacao else none

end Law.Acts.Lei_82_B_2014.P009
