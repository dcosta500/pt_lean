import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei n.º 71/2018 (Orçamento do Estado para 2019), batch 031

Entry into force: art. 351, "entra em vigor a 1 de janeiro de 2019" (`entradaEmVigor`).

## Articles formalized
* 3: participatory budgets (5 000 000 € for OPP/OPJP 2018 continuation; OPJP ages 14 to 30 inclusive;
  500 000 € for OPJP 2019; which DL execution regime governs transferred 2017 / 2018 sums).
* 4: cativações (n.º 1 a)-d) shares, n.º 2 excess over 102 % of 2017 execution, n.º 3 exception, n.º 4 exempt items,
  n.º 7 additional cativação on reinforcements of agrupamento 02, n.º 10 excluded entities, n.º 13 global 90 % cap).
* 6: allocation of real-estate proceeds (n.º 1, n.º 3, n.º 5 remainder), short-duration use (n.º 6: ≤ 15 days, not
  renewable), its allocation (n.º 7 / n.º 8) and the transfer deadline (n.º 9, 10th working day of next semester).
* 11: retention of transfers (n.º 1 creditors, n.º 2 5 % cap for the regions, n.º 3 municipalities under Lei 73/2013,
  n.º 4 retention for late information, n.º 5 reduction plan).
* 16: pay increases in 2019 (n.º 2 phasing taken from Lei 114/2017 art. 18 n.º 8 b), n.º 4 prizes at 50 %, n.º 5
  promotions need a despacho, n.º 6 QUAR objective: 90 % target, ≥ 50 % of the axis, ≥ 30 % of the QUAR).
* 20: exceptional extension of mobility to 31-12-2019.
* 27: variable pay of public managers (none in 2019; in 2020 up to 50 % of the limit, under contract, no arrears).
* 33 n.º 2: one-year extension of notaries' licences lapsing in 2019 (n.º 1 only keeps a Portaria in force).
* 37, 38, 39, 40, 45 n.º 2, 47 n.º 2, 51: dated duties of the Government (deadlines; ≥ 25 nature wardens; ≤ 25
  sign-language interpreters).
* 42: hiring in public higher education (3 % growth cap plus n.º 2 charges, n.º 3 project hires, n.º 4 opinion).
* 44: SNS pay ceiling (n.º 1-4) and INEM 20 % increase (n.º 6).
* 50: retired doctors (pension + 75 % of the pay, pro rata for lower hours, effects from 2019-02-01).
* 58: public-company debt growth ≤ 2 %.

## Triaged
* 9 (organisational): authorizations to the Government to make budget alterations.

## Modelling choices and readings
* Money in cents, rates in milli-percent; comparisons cross-multiply so nothing is rounded unless said.
  Judgment facts, authorizations, despachos, pareceres and RCMs are `Bool` inputs.
* 4 n.º 1/2: inputs are the national-financing amounts already net of the n.º 4 exempt dotações
  (the n.º 4 list is given as a predicate `isento4` over flags). N.º 2 reads "os valores que ...
  excedam em 2 % a execução ... de 2017" as the excess of the post-cativação agrupamento 02 amount
  over 102 % of the 2017 execution. That execution is the one of the whole agrupamento 02, and the
  b) cativo is one of those taken first, so the amount compared includes what the projects have in
  agrupamento 02 (an input), less 12,5 % (the b) cativo taken evenly over the projects).
* 4 n.º 10: "custos médios inferiores a 1 500 000 (euro) ou que não recebam transferências ... e cujas receitas
  próprias não provenham de um direito atribuído pelo Estado" groups two ways: `excluido10` (the "e" clause belongs to
  the second limb only) and `excluido10Alt` (the "e" clause applies to both). `exclusao10_leituras_diferem` gives the
  case. Not a finding: an ordinary grouping ambiguity.
* 4 n.º 1 says "Sem prejuízo do disposto nos n.os 3 e 7", but n.º 3 is an exception to the n.º 2 cativação only;
  harmless.
* 6 n.º 5: "O remanescente ..., decorrente da aplicação do disposto no número anterior" points at n.º 4 (the
  safeguards), whereas the 2018 text (Lei 114/2017 art. 6 n.º 4, read) said simply "O remanescente". Read literally,
  the share left when the despacho fixes the service below the 85 % / 95 % cap has no stated destination
  (`remanescente_n1_positivo`). Treated as a note (intended reading: everything not allocated is State revenue,
  which `receitaEstado6` implements).
* 6 n.º 8/n.º 9: for higher-education and research institutions the n.º 7 b) and c) shares revert to the institution,
  but n.º 9 still says the b)-e) amounts are transferred to DGTF. The module transfers only the shares that do not
  revert (`transferenciaDGTF`); with the literal n.º 9 the institution would send 50 % and receive 30 % back. Note.
* 6 n.º 9: the article sets only the end, so no transfer is too early. The working days are those
  of the calendar (`fimDiasUteis`).
* 11: `retencaoMax` takes the debts and the transfers of the whole year, and gives the total
  retained in it, because the 5 % of n.º 2 are of the annual transfer. That cap floors to the
  cent; the municipal cap under Lei 73/2013 is a parameter.
* 16 n.º 2: 2019 phasing (Lei 114/2017 art. 18 n.º 8 b): 75 % from 1 May, 100 % from 1 December). For a
  situation arising in 2019 before 1 May the referred schedule gives no percentage; the share paid before May is a
  parameter (`antesMaio`). `fase2019_leituras_diferem`.
* 16 n.º 6 d): the objective's QUAR weight is its axis share times the axis weight. `quar_eixo_minimo`: the 30 %
  floor is unreachable when the efficiency axis weighs less than 30 %; `quar_50_insuficiente`: with an axis below 60 %
  a 50 % share is not enough. Properties, not findings.
* 16 n.º 5: "despacho prévio favorável": the despacho comes no later than the act. Without it the
  act is null (n.º 9).
* 27: the article speaks only of 2019 and 2020. For any other year `remVariavelPermitida` gives no
  answer.
* 20: "existentes à data de entrada em vigor" = in course on 2019-01-01; n.º 2 adds those ending on 2018-12-31.
* 33 n.º 2: "por mais um ano" = same day and month a year later.
* 40: "Até setembro de 2019" is read as up to 2019-09-30 inclusive, a Monday.
* 37, 38, 39, 45 n.º 2 and 47 n.º 2: periods for an act. The last days, 2019-06-30 and 2019-03-31,
  were Sundays, and the end passes to the Monday (Código Civil, art. 279 e)).
* 42 n.º 4: the opinion sets "o número de contratos a celebrar e o montante máximo a despender".
  `parecerN4` says that there is one and that the hires fit in it; the module does not check those
  two limits.
* 42: n.º 2 charges are added to the 3 % ceiling; n.º 3 hires (exclusively funded by FCT, own or EU revenue) are left
  out of the measured 2019 expenditure. Compared with Lei 75-B/2020 art. 46 n.º 1 (5 %, read):
  `ensinoSuperior_2019_vs_2021`.
* 44 n.º 6: the LTFP art. 120 n.º 3 limit is a parameter; the 20 % increase floors.
* 50 n.º 2: the pro rata extra pay is kept exact (`acrescimo50` × 100 × regime hours). N.º 3 monthly average is an
  input (average weekly hours).
* 6 n.º 6 compared with Lei 75-B/2020 art. 5 n.º 6 (read: "não superior a dois meses"): `curtaDuracao_2019_vs_2021`.

## Findings
None.

## Left out
Art. 3 n.º 3 (RCM regulation); 4 n.os 5, 6, 8, 9, 11, 12, 14, 15 (scope, redistribution and competence rules without
an amount); 6 n.os 2, 4 (list of safeguards: a Bool), 10; 11 n.º 3 content of Lei 73/2013; 16 n.os 1, 3, 7-10 except
nullity; 27 scope details; 44 n.os 5, 7; 45 n.º 1 ("gradualmente"); 50 n.os 5-10; 58 n.º 2.
-/

namespace Law.Acts.Lei_71_2018.P031

open Law
open Law.Prazos (addMonths fimDiasUteis passaFim)

/-- Source: Lei 71/2018 [corpo] art. 351 (vigor 1900-01-01). The law enters into force on 1 January 2019. -/
def entradaEmVigor : Date := ⟨2019, 1, 1⟩

/-! ## Article 3 -/

/-- Source: Lei 71/2018 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Specific centralized appropriation of 5 000 000 €
for the 2019 continuation of OPP 2018 and OPJP 2018. -/
def verbaOPP2018 : Cents := 500000000

/-- Source: Lei 71/2018 [corpo] art. 3 n.º 2 (vigor 1900-01-01). OPJP is open to young people aged 14 to 30
inclusive; 500 000 € is assigned to it for 2019. -/
def opjpIdadeElegivel (idade : Nat) : Bool := 14 ≤ idade && idade ≤ 30

/-- Source: Lei 71/2018 [corpo] art. 3 n.º 2 (vigor 1900-01-01). OPJP 2019 allocation. -/
def verbaOPJP2019 : Cents := 50000000

inductive Regime3 | dl25_2017_art13_n4 | dl33_2018_art14_n4
  deriving DecidableEq, Repr

/-- Source: Lei 71/2018 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Regime applicable to OPP/OPJP sums: 2017 editions
follow DL 25/2017 art. 13 n.º 4; 2018 editions, if already transferred to the managing entities, DL 33/2018 art. 14
n.º 4; otherwise the article sets none. -/
def regime3 (edicao : Nat) (transferida : Bool) : Option Regime3 :=
  if edicao = 2017 then some .dl25_2017_art13_n4
  else if edicao = 2018 ∧ transferida then some .dl33_2018_art14_n4
  else none

/-! ## Article 4 -/

/-- National-financing inputs of one entity, net of the n.º 4 exempt dotações. -/
structure Cativ4 where
  reserva : Cents        -- a) rubric «Reserva» (whole)
  projNaoCofin : Cents   -- b) non-co-financed projects
  dot02 : Cents          -- c) initial agrupamento 02, excluding the d) rubrics
  dotD : Cents           -- d) rubrics papel / deslocações / estudos / outros trabalhos especializados
  deriving Repr

/-- Source: Lei 71/2018 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Amounts usable only exceptionally with the finance
minister's authorization: all of a), 12,5 % of b), 15 % of c), 25 % of d); exact, in 10⁻⁵ cent. -/
def cativoN1 (c : Cativ4) : Int :=
  c.reserva * 100000 + c.projNaoCofin * 12500 + c.dot02 * 15000 + c.dotD * 25000

/-- Further cativação: what, after the b)-d) cativos, exceeds by 2 % the 2017 execution of
agrupamento 02 (national financing). `projetos02` is what the projects of b) have in agrupamento
02. Exact, in 10⁻⁵ cent.
Source: Lei 71/2018 [corpo] art. 4 n.º 2 (vigor 1900-01-01). -/
def cativoN2 (c : Cativ4) (projetos02 exec2017 : Cents) : Int :=
  let cativo := c.dot02 * 15000 + c.dotD * 25000 + projetos02 * 12500
  max 0 ((c.dot02 + c.dotD + projetos02) * 100000 - cativo - exec2017 * 102000)

/-- Source: Lei 71/2018 [corpo] art. 4 n.º 3 (vigor 1900-01-01). The n.º 2 cativação may be lifted in duly
justified exceptional cases with prior authorization of the finance and sector members. -/
def cativoN2Efetivo (c : Cativ4) (projetos02 exec2017 : Cents)
    (excecional fundamentado autFin autSetor : Bool) : Int :=
  if excecional && fundamentado && autFin && autSetor then 0 else cativoN2 c projetos02 exec2017

theorem cativoN2_zero_iff (c : Cativ4) (p e : Cents) :
    cativoN2 c p e = 0 ↔ c.dot02 * 85000 + c.dotD * 75000 + p * 87500 ≤ e * 102000 := by
  unfold cativoN2; simp only [Cents] at *; omega

/-- An entity with projects only, 1 000 € of them in agrupamento 02 and no execution in 2017: the
875 € left after the b) cativo are all withheld. -/
example : cativoN2 ⟨0, 100000, 0, 0⟩ 100000 0 = 87500 * 100000 := by decide

/-- Moving 1 € of initial dotação from the c) bucket to a d) rubric raises the n.º 1 cativo by 10 cents. -/
theorem cativoN1_c_para_d (c : Cativ4) :
    cativoN1 { c with dot02 := c.dot02 - 100, dotD := c.dotD + 100 } = cativoN1 c + 1000000 := by
  cases c; simp only [cativoN1, Cents] at *; omega

/-- Exemption flags of n.º 4 a)-m). -/
structure Isencao4 where
  simplex : Bool
  a_cofin : Bool
  medidaListada : Bool
  fctFri : Bool
  apoioJudiciario : Bool
  passivos : Bool
  passaporte : Bool
  saude : Bool
  programacaoMilitar : Bool
  programacaoMAI : Bool
  cfpGestaoParticipada : Bool
  formacaoIEFP : Bool

/-- Source: Lei 71/2018 [corpo] art. 4 n.º 4 (vigor 1900-01-01). A dotação is exempt from the n.º 1 and n.º 2
cativações if it falls under any of a) to m). -/
def isento4 (i : Isencao4) : Bool :=
  i.simplex || i.a_cofin || i.medidaListada || i.fctFri || i.apoioJudiciario || i.passivos || i.passaporte ||
  i.saude || i.programacaoMilitar || i.programacaoMAI || i.cfpGestaoParticipada || i.formacaoIEFP

/-- Source: Lei 71/2018 [corpo] art. 4 n.º 7 (vigor 1900-01-01). Exceptional reinforcement of agrupamento 02 from
other groupings: if destined to rubrics subject to cativação, an additional cativação of 15 % (the n.º 1 c) rate) of
the reinforcement, in 10⁻⁵ cent; none between co-financed dotações (competence of the head of service). -/
def cativoAdicional7 (reforco : Cents) (rubricaCativavel cofinanciado : Bool) : Int :=
  if rubricaCativavel && !cofinanciado then reforco * 15000 else 0

inductive Entidade10 | cfp | sns | hfar | ensinoSuperior | reclassificada | outra
  deriving DecidableEq, Repr

/-- Source: Lei 71/2018 [corpo] art. 4 n.º 10 (vigor 1900-01-01). Entities outside the article. Reading A: a
reclassified entity is excluded if its 3-year average costs are below 1 500 000 €, or if it receives no State
transfers and its own revenue does not come from a right granted by the State. -/
def excluido10 (e : Entidade10) (custoMedio3a : Cents) (semTransferencias receitaDeDireitoEstado : Bool) : Bool :=
  match e with
  | .cfp | .sns | .hfar | .ensinoSuperior => true
  | .reclassificada => decide (custoMedio3a < 150000000) || (semTransferencias && !receitaDeDireitoEstado)
  | .outra => false

/-- Source: Lei 71/2018 [corpo] art. 4 n.º 10 (vigor 1900-01-01). Reading B: the own-revenue condition applies to
both limbs. -/
def excluido10Alt (e : Entidade10) (custoMedio3a : Cents) (semTransferencias receitaDeDireitoEstado : Bool) : Bool :=
  match e with
  | .cfp | .sns | .hfar | .ensinoSuperior => true
  | .reclassificada => (decide (custoMedio3a < 150000000) || semTransferencias) && !receitaDeDireitoEstado
  | .outra => false

/-- The readings differ exactly for a small entity living on State-granted rights (and for an entity without
transfers but with average costs ≥ 1,5 M€ they agree). -/
theorem exclusao10_leituras_diferem :
    excluido10 .reclassificada 100000000 false true = true ∧
    excluido10Alt .reclassificada 100000000 false true = false := by decide

theorem exclusao10_alt_implica (e : Entidade10) (c : Cents) (s r : Bool) :
    excluido10Alt e c s r = true → excluido10 e c s r = true := by
  cases e <;> cases s <;> cases r <;> simp [excluido10, excluido10Alt]

/-- Source: Lei 71/2018 [corpo] art. 4 n.º 13 (vigor 1900-01-01). The initial cativos of this law and of the 2019
execution decree-law must be, together, below 90 % of the 2017 initial cativos. -/
def limiteGlobal13 (cativos2019 cativos2017 : Cents) : Bool := decide (cativos2019 * 100 < cativos2017 * 90)

/-! ## Article 6 -/

/-- Source: Lei 71/2018 [corpo] art. 6 n.º 1 (vigor 1900-01-01). State real estate: service up to 85 % (only if
destined to the listed expenses, fixed by despacho), 10 % to FRCP (FSPC for culture), 5 % to DGTF. Shares in
milli-percent. -/
def afetacaoValida1 (servico : Rate) (destinoElegivel : Bool) : Bool :=
  decide (0 ≤ servico) && decide (servico ≤ 85000) && (destinoElegivel || servico == 0)

def fundo6 : Rate := 10000
def dgtf6 : Rate := 5000

/-- Source: Lei 71/2018 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Real estate of public bodies (not companies,
foundations or associations): owner up to 95 % if destined to the listed expenses, 5 % to DGTF. -/
def afetacaoValida3 (proprietario : Rate) (destinoElegivel : Bool) : Bool :=
  decide (0 ≤ proprietario) && decide (proprietario ≤ 95000) && (destinoElegivel || proprietario == 0)

/-- Source: Lei 71/2018 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Remainder of the proceeds is State revenue
(intended reading: whatever n.º 1 / n.º 3 leave unallocated). -/
def receitaEstado6 (estado : Bool) (servico : Rate) : Rate :=
  if estado then 100000 - servico - fundo6 - dgtf6 else 100000 - servico - dgtf6

theorem n1_maximos_somam_100 : (85000 : Rate) + fundo6 + dgtf6 = 100000 := by decide

/-- When the despacho fixes the service below its cap, a positive share is left over; the 2019 n.º 5, read
literally, attaches the remainder only to the n.º 4 safeguards (see header). -/
theorem remanescente_n1_positivo (s : Rate) (hs : s < 85000) : 0 < receitaEstado6 true s := by
  show (0 : Int) < 100000 - s - 10000 - 5000
  simp only [Rate] at *; omega

/-- Source: Lei 71/2018 [corpo] art. 6 n.º 6 (vigor 1900-01-01). Short-duration use by third parties: under a
regulation of the service, for tourist-cultural or sporting events, for at most 15 days, not renewable. -/
def curtaDuracaoPermitida (regulamento eventoTurCultDesp renovacao : Bool) (dias : Nat) : Bool :=
  regulamento && eventoTurCultDesp && !renovacao && decide (1 ≤ dias) && decide (dias ≤ 15)

/-- Source: Lei 75-B/2020 [decreto] art. 5 n.º 6 (vigor 1900-01-01). For comparison: in 2021 the short-duration use
may last up to two months, not renewable. -/
def curtaDuracao2021 (inicio fim : Date) : Bool :=
  decide (inicio ≤ fim) && decide (fim ≤ addMonths inicio 2)

/-- A 30-day use (1 to 30 June) was allowed in 2021 but exceeds the 2019 limit. -/
theorem curtaDuracao_2019_vs_2021 :
    curtaDuracao2021 ⟨2021, 6, 1⟩ ⟨2021, 6, 30⟩ = true ∧ curtaDuracaoPermitida true true false 30 = false := by
  decide

/-- Shares of the short-duration proceeds (n.º 7), milli-percent. -/
structure Partilha7 where
  servico : Rate
  ministerio : Rate
  fundo : Rate
  dgtf : Rate
  estado : Rate
  deriving Repr, DecidableEq

/-- Source: Lei 71/2018 [corpo] art. 6 n.º 7 (vigor 1900-01-01). Allocation of short-duration proceeds: 50 % service,
20 % ministry programme, 10 % FRCP/FSPC, 10 % DGTF, 10 % general State revenue. Source: Lei 71/2018 [corpo] art. 6
n.º 8 (vigor 1900-01-01): in higher-education and research institutions the 20 % and 10 % (b, c) revert to them. -/
def partilha7 (iesOuInvestigacao : Bool) : Partilha7 :=
  if iesOuInvestigacao then ⟨80000, 0, 0, 10000, 10000⟩ else ⟨50000, 20000, 10000, 10000, 10000⟩

theorem partilha7_soma (b : Bool) :
    let p := partilha7 b; p.servico + p.ministerio + p.fundo + p.dgtf + p.estado = 100000 := by
  cases b <;> decide

/-- Source: Lei 71/2018 [corpo] art. 6 n.º 9 (vigor 1900-01-01). Share transferred to DGTF's homebanking account (the
b)-e) shares that do not revert under n.º 8). -/
def transferenciaDGTF (iesOuInvestigacao : Bool) : Rate :=
  let p := partilha7 iesOuInvestigacao; p.ministerio + p.fundo + p.dgtf + p.estado

theorem transferencia_ies : transferenciaDGTF true = 20000 ∧ transferenciaDGTF false = 50000 := by decide

/-- Last day of the semester that contains `d`. -/
def fimSemestre (d : Date) : Date := if d.m ≤ 6 then ⟨d.y, 6, 30⟩ else ⟨d.y, 12, 31⟩

/-- Source: Lei 71/2018 [corpo] art. 6 n.º 9 (vigor 1900-01-01). The transfer is due by the 10th working day of the
semester following the one of the use. -/
def transferenciaATempo (uso transf : Date) : Bool :=
  decide (transf ≤ fimDiasUteis (fimSemestre uso) 10)

/-- A use of 1 March 2019 may be paid on 15 March, and until Friday, 12 July. -/
theorem prazo_julho_2019 :
    [⟨2019, 3, 15⟩, ⟨2019, 7, 12⟩, ⟨2019, 7, 15⟩].map (transferenciaATempo ⟨2019, 3, 1⟩) =
      [true, true, false] := by
  decide +kernel

/-- After a use of the second semester, the tenth working day of 2020 is 15 January. -/
example : [⟨2020, 1, 15⟩, ⟨2020, 1, 16⟩].map (transferenciaATempo ⟨2019, 9, 1⟩) =
    [true, false] := by
  decide +kernel

/-! ## Article 11 -/

inductive Destinatario11 | organismoAutonomo | regiao | autarquia
  deriving DecidableEq, Repr

/-- Source: Lei 71/2018 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Creditors whose due and payable debts justify the
retention: CGA, ADSE, SNS, social security, DGTF, taxes and contributions, misuse of FEEI. -/
inductive Credor11 | cga | adse | sns | segSocial | dgtf | impostos | feei
  deriving DecidableEq, Repr

/-- Source: Lei 71/2018 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Maximum retention in the year:
debts (due and payable), capped by the transfer, both totals of the year; for the regions also by
5 % of the annual transfer (floored to the cent); Source: Lei 71/2018 [corpo] art. 11 n.º 3 (vigor
1900-01-01): for municipalities only within the Lei 73/2013 cap (parameter). -/
def retencaoMax (d : Destinatario11) (dividas transferencia anual tetoLei73 : Cents) : Cents :=
  match d with
  | .organismoAutonomo => min dividas transferencia
  | .regiao => min (min dividas transferencia) (anual * 5 / 100)
  | .autarquia => min (min dividas transferencia) tetoLei73

theorem retencao_regiao_teto (d t a c : Cents) :
    retencaoMax .regiao d t a c * 100 ≤ a * 5 := by
  unfold retencaoMax
  have h1 : a * 5 / 100 * 100 ≤ a * 5 := Int.ediv_mul_le _ (by decide)
  have h2 : min (min d t) (a * 5 / 100) ≤ a * 5 / 100 := Int.min_le_right _ _
  simp only [Cents] at *; omega

/-- Source: Lei 71/2018 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Transfers may be retained and advances refused
while required information is not timely given for a reason imputable to the body, until remedied. -/
def retencaoPorInformacao (informacaoEmFalta imputavel sanada : Bool) : Bool :=
  informacaoEmFalta && imputavel && !sanada

/-- Source: Lei 71/2018 [corpo] art. 11 n.º 5 (vigor 1900-01-01). A reinforcement request arising from new
commitments or lower own revenue needs a sustainable expenditure-reduction plan. -/
def reforcoAdmissivel (novosCompromissos quebraReceita planoReducao : Bool) : Bool :=
  !(novosCompromissos || quebraReceita) || planoReducao

/-! ## Article 16 -/

/-- Source: Lei 114/2017 [corpo] art. 18 n.º 8 b) (vigor 1900-01-01). 2019 phasing of pay increases: 75 % from
1 May, 100 % from 1 December (percent of the increase). Before 1 May the text gives no figure (`antesMaio`). -/
def fase2019 (antesMaio : Nat) (t : Date) : Nat :=
  if 20191201 ≤ t.key then 100 else if 20190501 ≤ t.key then 75 else antesMaio

/-- Source: Lei 71/2018 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Increase paid at date `t` for an obligatory
repositioning / progression arising in 2018 or 2019, with the 2019 phasing (in cents × 1/100). -/
def acrescimoPago16 (antesMaio : Nat) (acrescimo : Cents) (t : Date) : Int :=
  acrescimo * (fase2019 antesMaio t : Int)

/-- For a 2019 progression in March the two candidate readings (nothing before May, or the 50 % reached in 2018)
give different pay in April 2019. -/
theorem fase2019_leituras_diferem : fase2019 0 ⟨2019, 4, 15⟩ ≠ fase2019 50 ⟨2019, 4, 15⟩ := by decide

theorem fase2019_mono (a : Nat) (ha : a ≤ 75) (t u : Date) (h : t ≤ u) : fase2019 a t ≤ fase2019 a u := by
  change t.key ≤ u.key at h
  unfold fase2019
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- Source: Lei 71/2018 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Performance prizes at 50 % of the regulated value,
within the initial dotação for prizes (cross-multiplied: total of regulated values × 1/2 ≤ dotação). -/
def premiosPermitidos (somaValoresRegulamentados dotacaoInicial : Cents) : Bool :=
  decide (somaValoresRegulamentados ≤ dotacaoInicial * 2)

/-- A promotion, nomination, graduation or internal selection procedure is valid only with a
favourable despacho that comes before it (of the sector and finance members, or, in regional and
local administration, of the president of the executive body); otherwise the act is null.
Source: Lei 71/2018 [corpo] art. 16 n.º 5 e 9 (vigor 1900-01-01). -/
def promocaoValida16 (ato : Date) (despachoFavoravel : Option Date) : Bool :=
  despachoFavoravel.any fun d => decide (d ≤ ato)

/-- A despacho given afterwards does not make the promotion valid. -/
example : [none, some ⟨2019, 4, 30⟩, some ⟨2019, 5, 2⟩].map (promocaoValida16 ⟨2019, 5, 1⟩) =
    [false, true, false] := by
  decide

/-- Source: Lei 71/2018 [corpo] art. 16 n.º 6 (vigor 1900-01-01). QUAR 2019 objective: target met when ≥ 90 % of the
workers are processed in the month after their appraisal ends; the objective weighs ≥ 50 % of its axis and its
relative weight in the QUAR (axis share × axis weight, percent) is ≥ 30 %. -/
def quarConforme (processados total pesoNoEixo pesoEixo : Nat) : Bool :=
  decide (total * 9 ≤ processados * 10) && decide (50 ≤ pesoNoEixo) && decide (pesoNoEixo ≤ 100) &&
  decide (3000 ≤ pesoNoEixo * pesoEixo)

theorem quar_eixo_minimo (p n w e : Nat) (he : e < 30) : quarConforme p n w e = false := by
  unfold quarConforme
  cases h : decide (w ≤ 100) with
  | false => simp
  | true =>
    have hw : w ≤ 100 := of_decide_eq_true h
    have : w * e ≤ 100 * e := Nat.mul_le_mul_right e hw
    have : ¬ 3000 ≤ w * e := by omega
    simp [this]

theorem quar_50_insuficiente (p n e : Nat) (he : e < 60) : quarConforme p n 50 e = false := by
  unfold quarConforme
  have : ¬ 3000 ≤ 50 * e := by omega
  simp [this]

/-! ## Article 20 -/

/-- Source: Lei 71/2018 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Mobility in course on entry into force whose
maximum duration ends in 2019 (n.º 2: or which ended on 2018-12-31) may be extended to 2019-12-31 by agreement;
Source: Lei 71/2018 [corpo] art. 20 n.º 3 (vigor 1900-01-01): for cedência de interesse público, only with a
favourable opinion (finance and public administration, or the municipal executive president, n.º 4). -/
def prorrogacaoMobilidade (emCurso : Bool) (termo : Date) (acordo cedencia parecerFavoravel : Bool) : Option Date :=
  if ((emCurso && termo.y == 2019) || termo == ⟨2018, 12, 31⟩) && acordo && (!cedencia || parecerFavoravel)
  then some ⟨2019, 12, 31⟩ else none

theorem prorrogacao_nao_encurta (e : Bool) (t : Date) (a c p : Bool) (hv : t.valid = true) (d : Date)
    (h : prorrogacaoMobilidade e t a c p = some d) : t ≤ d := by
  unfold prorrogacaoMobilidade at h
  split at h
  · cases h
    rename_i hc
    simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
    have hd : Date.daysInMonth t.y t.m ≤ 31 := by
      unfold Date.daysInMonth; split <;> (try split) <;> omega
    simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hc
    show t.key ≤ (⟨2019, 12, 31⟩ : Date).key
    unfold Date.key
    rcases hc with ⟨⟨⟨_, hy⟩ | ht, _⟩, _⟩
    · simp only [hy]; omega
    · subst ht; decide
  · cases h

/-! ## Article 27 -/

/-- Variable performance pay of public managers: none may be granted in 2019 (n.º 2); in 2020 it
may be paid, under a 2019 management contract, up to 50 % of the limit, unless the company had
arrears at the end of 2019. `none`: the article says nothing of that year.
Source: Lei 71/2018 [corpo] art. 27 n.º 1 e 2 (vigor 1900-01-01). -/
def remVariavelPermitida (ano : Nat) (contratoGestao atrasosFim2019 : Bool)
    (montante limite : Cents) : Option Bool :=
  if ano = 2019 then some (montante == 0)
  else if ano = 2020 then
    some (montante == 0 || (contratoGestao && !atrasosFim2019 && decide (montante * 2 ≤ limite)))
  else none

/-! ## Article 33 -/

/-- Source: Lei 71/2018 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Notaries and notary staff whose licence lapses in
2019 may, on request, have its maximum duration extended by one year. -/
def novaCaducidadeLicenca (caducidade : Date) (requerimento : Bool) : Date :=
  if caducidade.y = 2019 && requerimento then ⟨caducidade.y + 1, caducidade.m, caducidade.d⟩ else caducidade

/-! ## Dated duties of the Government (arts. 37-40, 45, 47, 51) -/

/-- Source: Lei 71/2018 [corpo] art. 37 n.º 1 (vigor 1900-01-01). Procedures for access to adjunto and admission of
court clerks start by the end of June 2019. -/
def cumpre37 (inicio : Date) : Bool := decide (inicio ≤ passaFim ⟨2019, 6, 30⟩)

/-- Source: Lei 71/2018 [corpo] art. 38 (vigor 1900-01-01). Competitions for Polícia Judiciária inspectors opened by
the end of June 2019. -/
def cumpre38 (abertura : Date) : Bool := decide (abertura ≤ passaFim ⟨2019, 6, 30⟩)

/-- Source: Lei 71/2018 [corpo] art. 39 (vigor 1900-01-01). Competitions for non-police SEF workers opened by the end
of June 2019. -/
def cumpre39 (abertura : Date) : Bool := decide (abertura ≤ passaFim ⟨2019, 6, 30⟩)

/-- Source: Lei 71/2018 [corpo] art. 40 (vigor 1900-01-01). A competition for at least 25 more nature wardens opened
by September 2019. -/
def cumpre40 (abertura : Date) (vagas : Nat) : Bool := decide (abertura ≤ ⟨2019, 9, 30⟩) && decide (25 ≤ vagas)

/-- Source: Lei 71/2018 [corpo] art. 45 n.º 2 (vigor 1900-01-01). The programme replacing subcontracted health
professionals is presented by the end of the first semester of 2019. -/
def cumpre45 (apresentacao : Date) : Bool := decide (apresentacao ≤ passaFim ⟨2019, 6, 30⟩)

/-- Source: Lei 71/2018 [corpo] art. 47 n.º 2 (vigor 1900-01-01). The despacho identifying the reinforced vacancies is
published by the end of the first quarter of 2019. -/
def cumpre47 (publicacao : Date) : Bool := decide (publicacao ≤ passaFim ⟨2019, 3, 31⟩)

/-- Both last days were Sundays, and the Monday after them is still in time. -/
example : [⟨2019, 7, 1⟩, ⟨2019, 7, 2⟩].map cumpre38 = [true, false] ∧
    [⟨2019, 4, 1⟩, ⟨2019, 4, 2⟩].map cumpre47 = [true, false] := by
  decide +kernel

/-- Source: Lei 71/2018 [corpo] art. 51 (vigor 1900-01-01). In 2019 up to 25 Portuguese Sign Language interpreters
are hired for the SNS. -/
def contratacao51Admissivel (contratados : Nat) : Bool := decide (contratados ≤ 25)

/-! ## Article 42 -/

/-- Source: Lei 71/2018 [corpo] art. 42 n.º 1 (vigor 1900-01-01). Public higher-education institutions may hire if
2019 staff expenses do not grow more than 3 % over 2018; Source: Lei 71/2018 [corpo] art. 42 n.º 2 (vigor
1900-01-01): plus the PREVPAP and DL 45/2016 / 57/2016 charges; Source: Lei 71/2018 [corpo] art. 42 n.º 3 (vigor
1900-01-01): fixed-term project hires funded exclusively by FCT, own or EU revenue are outside the limit; Source:
Lei 71/2018 [corpo] art. 42 n.º 4 (vigor 1900-01-01): beyond it only with the exceptional prior opinion. -/
def contratacao42 (pessoal2018 pessoal2019 encargosN2 encargosN3 : Cents) (parecerN4 : Bool) : Bool :=
  parecerN4 || decide ((pessoal2019 - encargosN3) * 100 ≤ pessoal2018 * 103 + encargosN2 * 100)

/-- Source: Lei 75-B/2020 [decreto] art. 46 n.º 1 (vigor 1900-01-01). For comparison: in 2021 hiring was allowed up
to 5 % of the 2020 staff expenses. -/
def contratacao2021 (pessoalAnterior aumento : Cents) : Bool := decide (aumento * 100 ≤ pessoalAnterior * 5)

/-- A 4 % increase was within the 2021 limit but needs the n.º 4 opinion in 2019. -/
theorem ensinoSuperior_2019_vs_2021 :
    contratacao42 10000000 10400000 0 0 false = false ∧ contratacao2021 10000000 400000 = true := by decide

/-! ## Article 44 -/

/-- Source: Lei 71/2018 [corpo] art. 44 n.º 1 (vigor 1900-01-01). SNS employment contracts concluded after entry into
force may not pay more (including supplements and, n.º 2, night / rest-day / holiday premia) than the corresponding
public-function career; Source: Lei 71/2018 [corpo] art. 44 n.º 4 (vigor 1900-01-01): unless authorized by the
finance and health members. N.º 3 extends this to all SNS health professionals. -/
def nivelRetributivoPermitido (celebradoApos : Date) (servicoSNS : Bool) (paga pagaPublica : Cents)
    (autorizado : Bool) : Bool :=
  !servicoSNS || decide (celebradoApos < entradaEmVigor) || decide (paga ≤ pagaPublica) || autorizado

/-- Source: Lei 71/2018 [corpo] art. 44 n.º 6 (vigor 1900-01-01). In exceptional time-limited situations recognized
by RCM, the LTFP art. 120 n.º 3 limit may be raised by 20 % for INEM workers (floored). -/
def limiteINEM (limiteLTFP : Nat) (rcmExcecional : Bool) : Nat :=
  if rcmExcecional then limiteLTFP * 120 / 100 else limiteLTFP

/-! ## Article 50 -/

/-- Source: Lei 71/2018 [corpo] art. 50 n.º 2 (vigor 1900-01-01). Retired doctor's extra pay times `100 * regime`:
75 % of the pay of the category held at retirement, pro rata the contracted weekly hours if below the regime hours
(n.º 3: monthly average if weeks differ). Source: Lei 71/2018 [corpo] art. 50 n.º 1 (vigor 1900-01-01): the pension
is kept in full. -/
def acrescimo50x (remuneracao : Cents) (horas regime : Nat) : Int :=
  75 * remuneracao * (min horas regime : Nat)

/-- Total monthly amount (pension + extra), exact: `pensao + acrescimo50x / (100 * regime)`. -/
def total50x (pensao remuneracao : Cents) (horas regime : Nat) : Int :=
  pensao * 100 * (regime : Int) + acrescimo50x remuneracao horas regime

theorem acrescimo50_teto (r : Cents) (hr : 0 ≤ r) (h n : Nat) :
    acrescimo50x r h n ≤ 75 * r * (n : Int) := by
  unfold acrescimo50x
  apply Int.mul_le_mul_of_nonneg_left
  · exact Int.ofNat_le.mpr (Nat.min_le_right h n)
  · simp only [Cents] at *; omega

/-- Source: Lei 71/2018 [corpo] art. 50 n.º 4 (vigor 1900-01-01). For situations in course, the regime takes effect
on the first day of the month after entry into force. -/
def efeitos50 : Date :=
  if entradaEmVigor.m = 12 then ⟨entradaEmVigor.y + 1, 1, 1⟩ else ⟨entradaEmVigor.y, entradaEmVigor.m + 1, 1⟩

theorem efeitos50_fev : efeitos50 = ⟨2019, 2, 1⟩ := by decide

/-! ## Article 58 -/

/-- Source: Lei 71/2018 [corpo] art. 58 n.º 1 (vigor 1900-01-01). Global growth of public companies' debt
(remunerated financing corrected by paid-up capital, investments excluded) is limited to 2 %. -/
def endividamentoConforme (divida2018 divida2019 : Cents) : Bool :=
  decide (divida2019 * 100 ≤ divida2018 * 102)

end Law.Acts.Lei_71_2018.P031
