import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 82-B/2014 (Orçamento do Estado para 2015), ctx `corpo`, batch 001

## Formalized
arts. 3 (cativações), 9 (information on real-estate revenue to the DGTF), 10 (princípio da onerosidade),
11 (renewal of leases of public services), 16 (Polis funds), 17 (reorganisation of services), 18 n.º 7
(transfers between ministries, the only paragraph with amounts), 19 (requalificação transfers: 60 %),
21 (retention of State transfers), 22 (transfers to foundations), 23 and 24 (military programming cuts),
38 (ban on pay increases), 39 (performance prizes), 40 (graduation of contract soldiers),
45 (overtime rates) and 47 (recruitment control).

## Modelling choices
* Money is integer cents. A percentage of an amount is kept exact: `scaled x r = x * r` is in units of 10⁻⁵ cent
  (`Rate` is in milli-percent, as in `Law.Common`). Nothing in these articles says how to round.
* Facts that the statute leaves to judgment or to another act (an "razão excecional", the Government's despacho,
  whether a debt is "vencido e exigível", membership of the list in Lei 75/2014 art. 2 n.º 9, which is not in
  this batch) are `Bool` inputs.
* "Durante o ano de 2015" is a `Nat` year compared with 2015.
* Percent limits on head-counts (art. 39) are compared without rounding: `100 * k ≤ p * n`.
* Periods in months use `Law.Prazos.addMonths`; "60 dias de antecedência" is `toDays - 60`.
* Paragraphs that only allocate competence, restate the effect of an authorisation, or refer to other acts
  (art. 3 n.os 5, 11, 13; art. 9 n.os 2-3; art. 10 n.º 2; art. 17 n.º 4; art. 18 n.os 1-6; art. 19 n.º 2;
  art. 22 n.os 6, 15, 17; art. 38 n.os 18, 21; art. 47 n.os 3, 5, 10) are not encoded.

## Readings
* Art. 3 n.º 12: the "ou" comes only before the last condition, so the entity is excluded if it
  has no State transfers and no own revenue from a right granted by the State, or if its average
  costs are low (`excluidaEPR`). Later budgets write it so: "ou que não recebam transferências
  […], e cujas receitas próprias não provenham" (Lei 71/2018 art. 4 n.º 10). The other readings
  take the three as alternatives (`excluidaEPRAlternativa`) or as cumulative
  (`excluidaEPRCumulativa`); `n12_leituras_diferem` shows cases that differ.
* Art. 3 n.º 4 exempts only from the cativações of n.os 1 and 3; the reserve of n.º 2 is cativa in full
  (`reserva_ignora_excecoes`).
* Art. 22 n.os 1 to 3: the ceilings are only for the foundations listed in RCM 13-A/2013.
* Art. 22 n.º 9: "no prazo máximo de 30 dias" does not say from when; it is counted from the
  transfer. It is a duty to report, outside a procedure, so it follows the Código Civil (art. 279
  e)): an end on a Sunday or holiday passes to the next working day.
* Art. 22 n.º 12: "correspetiva redução" is the amount transferred in breach.
* Art. 22 n.º 10: a), b) and c) are cumulative conditions for the parecer.
* Art. 38 n.º 5: the exception for promotions that had to occur before 2011 is applied to promotions only,
  although n.os 1-2 contain no such exception (`n5_vs_n2_promocao`).
* Art. 38 n.os 4 b) and 6: "não podem produzir efeitos em data anterior" is read as "to the date of the act"
  (`efeitosNaoRetroativos`); the other reading, "to the end of the article's vigência", is
  `efeitosPosterioresAoFimDeVigencia` and `n6_leituras_diferem` shows where they differ.
* Art. 38 n.º 8: "abrange" puts its cases under n.º 7, so `atoVedado` asks the requirements of n.º
  7 of that staff too; the further conditions are in `mudancaN8Admitida`. Where publication is
  waived, the pay effects are read as starting on the date of the despacho
  (`inicioEfeitosMudancaN8`); the other reading puts that date in the place of the publication, and
  the effects on the day after (`inicioEfeitosMudancaN8Alt`).
* Art. 38 n.º 10: a concurso needed for the change of category has the same exception as the
  change, if the despacho comes first and fixes the maximum number of workers.
* Art. 47 n.º 4 counts six months from the authorisation of n.º 2 (see Findings). It is a period
  of an administrative procedure, so an end on a closed day passes to the next working day (DL
  4/2015 [anexo] art. 87 f)).
  The six months are counted without a stop on weekends and holidays. To the letter, CPA art. 87 c)
  and d) only leave out that stop above six months, but the CPA does not say how to suspend a period
  in months, and the reading followed gives the earliest end.
* Corpo de Deus, 5 October, 1 November and 1 December were not holidays from 2013 to 2015 (Lei
  23/2012 art. 10 n.º 1), so the periods are counted with `calendario`.

## Findings
1. Art. 47 n.º 4 speaks of "a autorização prevista no número anterior", but n.º 3 contains no authorisation:
   it describes the parecer of n.º 2 e). The authorisation is in n.º 2. Counted from the parecer, the six months
   end on a different day (`art47_n4_referencia_diverge`). Depends on reading "número anterior" literally.

## Observation: later extensions
The module formalizes the original text and period of application of the law. Lei 7-A/2016 art. 18
extended the effects of arts. 38 to 46 (and 73) through 2016. Lei 114/2017 art. 20 extended those
of art. 38 n.º 2 b) and d) and of arts. 39, 41, 42 and 44 through 2018, and its art. 18 allows the
increases it lists from 1 January 2018. For 2017 the extensions were not checked: the budget law of
that year, Lei 42/2016, is not in the database.

## Left out
Budget-law paragraphs that only authorise the Government to alter the budget without a figure; competence rules;
the definition of "transferência" (art. 22 n.os 6-7) beyond the PAC exclusion carried as a flag.
-/

namespace Law.Acts.Lei_82_B_2014.P001
open Law
open Law.Prazos (addMonths ccEnd pt roll)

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

/-- 60 days before a date (art. 11). -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-! ## Art. 3 — Utilização das dotações orçamentais -/

/-- The kinds of budget line that art. 3 n.os 1-3 tell apart. -/
inductive TipoLinha
  /-- "despesas afetas a projetos relativos a financiamento nacional" (n.º 1) -/
  | projetoFinanciamentoNacional
  /-- the rubric «Outras despesas correntes - Diversas - Outras - Reserva» (n.º 2) -/
  | reserva
  /-- "dotações iniciais do agrupamento 02" in the activity budgets of SI and SFA (n.º 3) -/
  | agrupamento02
  /-- any other line -/
  | outra
  deriving DecidableEq, Repr

/-- The exceptions a) to f) of n.º 4, one flag each. -/
structure Excecoes4 where
  a : Bool := false
  b : Bool := false
  c : Bool := false
  d : Bool := false
  e : Bool := false
  f : Bool := false
  deriving DecidableEq, Repr

def Excecoes4.alguma (x : Excecoes4) : Bool := x.a || x.b || x.c || x.d || x.e || x.f

structure LinhaOrcamental where
  tipo : TipoLinha
  /-- project expenses (n.º 1), amount inscribed in the reserve (n.º 2) or initial dotação (n.º 3), in cents -/
  valor : Cents
  excecoes : Excecoes4 := {}
  deriving Repr

/-- An entidade pública reclassificada, for the exclusion of n.º 12. -/
structure EPR where
  recebeTransferenciasOEouServicos : Bool
  receitasProprias_deDireitoAtribuidoPeloEstado : Bool
  /-- average cost over the last three years, in cents -/
  custoMedio3Anos : Cents

/-- 1 500 000 euros in cents. -/
def limiteCustoMedioEPR : Cents := 150000000

/-- Source: Lei 82-B/2014 [corpo] art. 3 n.º 12 (vigor 1900-01-01). Entidade pública
reclassificada excluded from the cativações: neither transfers from the State nor own revenue from
a right granted by the State, or an average cost below 1 500 000 euros. -/
def excluidaEPR (e : EPR) : Bool :=
  (!e.recebeTransferenciasOEouServicos && !e.receitasProprias_deDireitoAtribuidoPeloEstado) ||
    decide (e.custoMedio3Anos < limiteCustoMedioEPR)

/-- Source: Lei 82-B/2014 [corpo] art. 3 n.º 12 (vigor 1900-01-01). The widest reading of the same
exclusion: any of the three conditions is enough. -/
def excluidaEPRAlternativa (e : EPR) : Bool :=
  !e.recebeTransferenciasOEouServicos || !e.receitasProprias_deDireitoAtribuidoPeloEstado ||
    decide (e.custoMedio3Anos < limiteCustoMedioEPR)

/-- Source: Lei 82-B/2014 [corpo] art. 3 n.º 12 (vigor 1900-01-01). The strictest reading: all
three conditions. -/
def excluidaEPRCumulativa (e : EPR) : Bool :=
  !e.recebeTransferenciasOEouServicos && !e.receitasProprias_deDireitoAtribuidoPeloEstado &&
    decide (e.custoMedio3Anos < limiteCustoMedioEPR)

/-- Source: Lei 82-B/2014 [corpo] art. 3 n.º 12 (vigor 1900-01-01). The Conselho de Finanças Públicas, and an EPR
meeting the exclusion, are outside art. 3 altogether. -/
def foraDoArtigo3 (eCFP : Bool) (epr : Option EPR) : Bool :=
  eCFP || (match epr with | some e => excluidaEPR e | none => false)

/-- Source: Lei 82-B/2014 [corpo] art. 3 n.os 1, 2, 3 and 4 (vigor 1900-01-01). Amount kept cativo on a line, in
units of 10⁻⁵ cent: 12,5 % of project expenses (n.º 1), all of the reserve (n.º 2), 15 % of the initial dotação of
agrupamento 02 (n.º 3); the exceptions of n.º 4 remove n.os 1 and 3 only; an entity outside the article keeps nothing. -/
def cativo (fora : Bool) (l : LinhaOrcamental) : Int :=
  if fora then 0 else
  match l.tipo with
  | .projetoFinanciamentoNacional => if l.excecoes.alguma then 0 else scaled l.valor 12500
  | .reserva => scaled l.valor 100000
  | .agrupamento02 => if l.excecoes.alguma then 0 else scaled l.valor 15000
  | .outra => 0

/-- Source: Lei 82-B/2014 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Release of cativos (n.os 1-3) needs an exceptional
reason and the authorisation of the finance minister. -/
def descativacaoPermitida (razaoExcecional autorizacaoFinancas : Bool) : Bool :=
  razaoExcecional && autorizacaoFinancas

/-- Source: Lei 82-B/2014 [corpo] art. 3 n.os 6 and 14 (vigor 1900-01-01). Reinforcement of
agrupamento 02 between services is for the minister of the tutela when it stays in the same
programme and the offset comes from the same economic grouping (n.º 14); in every other case it
needs the exceptional reason and the finance minister (n.º 6). -/
def reforcoAg02Permitido (entreServicos mesmoPrograma contrapartidaMesmoAgrupamento
    autorizacaoTutela razaoExcecional autorizacaoFinancas : Bool) : Bool :=
  if entreServicos && mesmoPrograma && contrapartidaMesmoAgrupamento then autorizacaoTutela
  else razaoExcecional && autorizacaoFinancas

/-- Between two programmes the minister of the tutela is not enough. -/
theorem reforco_entre_programas_pede_financas (contrapartida : Bool) :
    reforcoAg02Permitido true false contrapartida true true false = false := by
  simp [reforcoAg02Permitido]

/-- Total of a list of amounts. -/
def total (xs : List Cents) : Cents := xs.foldl (· + ·) 0

/-- Source: Lei 82-B/2014 [corpo] art. 3 n.os 7 and 8 (vigor 1900-01-01). Entities may redistribute the cativo among
the projects (or among the lines of agrupamento 02) provided the total cativo is kept. -/
def redistribuicaoInternaPermitida (antes depois : List Cents) : Bool := decide (total antes = total depois)

/-- Source: Lei 82-B/2014 [corpo] art. 3 n.º 9 (vigor 1900-01-01). Redistribution of the cativo between services
requires the same ministry and the despacho of the member of the Government. -/
def redistribuicaoEntreServicosPermitida (mesmoMinisterio despachoMembroGoverno : Bool) : Bool :=
  mesmoMinisterio && despachoMembroGoverno

/-- Source: Lei 82-B/2014 [corpo] art. 3 n.º 10 (vigor 1900-01-01). A project may carry cativo if it is not
co-financed or, when no non-co-financed project is available, if it is the national counterpart of a co-financed
project whose application has not yet been submitted to a call. -/
def projetoCativavel (cofinanciado candidaturaJaSubmetida existemProjetosNaoCofinanciados : Bool) : Bool :=
  !cofinanciado || (!existemProjetosNaoCofinanciados && !candidaturaJaSubmetida)

theorem cativo_le_valor (fora : Bool) (t : TipoLinha) (v : Int) (x : Excecoes4) (h : 0 ≤ v) :
    cativo fora ⟨t, v, x⟩ ≤ v * 100000 := by
  cases fora <;> cases t <;> simp [cativo, scaled] <;> (try split) <;> omega

theorem cativo_nonneg (fora : Bool) (t : TipoLinha) (v : Int) (x : Excecoes4) (h : 0 ≤ v) :
    0 ≤ cativo fora ⟨t, v, x⟩ := by
  cases fora <;> cases t <;> simp [cativo, scaled] <;> (try split) <;> omega

/-- The exceptions of n.º 4 do not reach the reserve of n.º 2. -/
theorem reserva_ignora_excecoes (v : Cents) (x : Excecoes4) :
    cativo false ⟨.reserva, v, x⟩ = cativo false ⟨.reserva, v, {}⟩ := by
  simp [cativo]

/-- Agrupamento 02 is cativo at a higher rate than projects: for the same positive amount, n.º 3 keeps more. -/
theorem ag02_mais_que_projetos (v : Int) (hv : 0 < v) :
    cativo false ⟨.projetoFinanciamentoNacional, v, {}⟩ < cativo false ⟨.agrupamento02, v, {}⟩ := by
  simp [cativo, Excecoes4.alguma, scaled]
  omega

/-- A line with an exception of n.º 4 has no cativo under n.os 1 and 3 but the reserve keeps all. -/
theorem excecao_zera_n1_n3 (v : Cents) :
    cativo false ⟨.projetoFinanciamentoNacional, v, { a := true }⟩ = 0 ∧
    cativo false ⟨.agrupamento02, v, { e := true }⟩ = 0 := by
  simp [cativo, Excecoes4.alguma]

/-- The three readings of n.º 12 differ. With high costs, an entity without State transfers whose
own revenue comes from a right granted by the State is excluded only by the widest; one with
neither is excluded by the main reading and not by the strictest. -/
theorem n12_leituras_diferem :
    (excluidaEPRAlternativa ⟨false, true, 999999999⟩ = true ∧
      excluidaEPR ⟨false, true, 999999999⟩ = false) ∧
    (excluidaEPR ⟨false, false, 999999999⟩ = true ∧
      excluidaEPRCumulativa ⟨false, false, 999999999⟩ = false) := by
  decide

/-- The main reading lies between the other two. -/
theorem n12_leituras_ordenadas (e : EPR) :
    (excluidaEPRCumulativa e = true → excluidaEPR e = true) ∧
    (excluidaEPR e = true → excluidaEPRAlternativa e = true) := by
  unfold excluidaEPRCumulativa excluidaEPR excluidaEPRAlternativa
  cases e.recebeTransferenciasOEouServicos <;> cases e.receitasProprias_deDireitoAtribuidoPeloEstado <;> simp

/-- Whenever non-co-financed projects exist, a co-financed project can never carry cativo. -/
theorem cofinanciado_nunca_se_ha_alternativa (s : Bool) :
    projetoCativavel true s true = false := by
  simp [projetoCativavel]

/-- Redistribution preserving the total keeps the total cativo. -/
theorem redistribuicao_conserva_total (a d : List Cents) (h : redistribuicaoInternaPermitida a d = true) :
    total a = total d := by
  simpa [redistribuicaoInternaPermitida] using h

/-! ## Art. 9 — Receita de operações imobiliárias -/

/-- The information to be sent to the DGTF (n.º 1). -/
structure InformacaoImovel where
  inscricaoMatricial : Bool
  registo : Bool
  localSituacao : Bool
  tituloJuridicoOcupacao : Bool

def InformacaoImovel.completa (i : InformacaoImovel) : Bool :=
  i.inscricaoMatricial && i.registo && i.localSituacao && i.tituloJuridicoOcupacao

/-- 31 March 2015. -/
def prazoInformacaoDGTF : Date := ⟨2015, 3, 31⟩

/-- Source: Lei 82-B/2014 [corpo] art. 9 n.º 1 (vigor 1900-01-01). A service of the State or public body with legal
personality that is not a company, foundation or public association must send the DGTF, by 31 March 2015, detailed
information (matricial entry, registry, location, legal title) on the revenue from leases and other lasting uses. -/
def obrigadaAInformarDGTF (servicoEstadoOuOrganismoPublicoComPersonalidade empresaFundacaoOuAssociacaoPublica : Bool) :
    Bool :=
  servicoEstadoOuOrganismoPublicoComPersonalidade && !empresaFundacaoOuAssociacaoPublica

/-- Source: Lei 82-B/2014 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The duty is met by a complete submission on or
before 31 March 2015. -/
def informacaoDGTFCumprida (entrega : Option Date) (info : InformacaoImovel) : Bool :=
  match entrega with
  | some d => decide (d ≤ prazoInformacaoDGTF) && info.completa
  | none => false

theorem info_em_falta_nao_cumpre (d : Date) (i : InformacaoImovel) (h : i.registo = false) :
    informacaoDGTFCumprida (some d) i = false := by
  simp [informacaoDGTFCumprida, InformacaoImovel.completa, h]

/-! ## Art. 10 — Princípio da onerosidade -/

/-- A counterpart under the princípio da onerosidade. -/
structure Contrapartida where
  anoLiquidacao : Nat
  anoComunicacao : Nat
  anoVencimento : Nat
  /-- date of payment, if any -/
  pagamento : Option Date

/-- Source: Lei 82-B/2014 [corpo] art. 10 n.º 1 (vigor 1900-01-01). During 2015 the DGTF may
charge counterparts liquidated, communicated and due in 2014 and not paid by 31 December 2014. One
paid after that date may be charged only until it is paid. -/
def dgtfPodeCobrar (c : Contrapartida) (cobranca : Date) : Bool :=
  cobranca.y == 2015 && c.anoLiquidacao == 2014 && c.anoComunicacao == 2014 &&
    c.anoVencimento == 2014 &&
    (match c.pagamento with
    | none => true
    | some d => decide (⟨2014, 12, 31⟩ < d) && decide (cobranca ≤ d))

/-- Source: Lei 82-B/2014 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The Ministry of Foreign Affairs is exempt from the
onerosidade principle for the rent in the auto de cedência for the CPLP and Centro Norte-Sul headquarters. -/
def isentoOnerosidadeMNE (ministerioNegociosEstrangeiros rendaDoAutoCedenciaSedeCPLPeNorteSul : Bool) : Bool :=
  ministerioNegociosEstrangeiros && rendaDoAutoCedenciaSedeCPLPeNorteSul

theorem cobranca_so_em_2015 (c : Contrapartida) (d : Date) (h : d.y ≠ 2015) :
    dgtfPodeCobrar c d = false := by
  simp [dgtfPodeCobrar, h]

theorem cobranca_paga_a_tempo_nao (c : Contrapartida) (d cobranca : Date) (h : c.pagamento = some d)
    (hd : d ≤ ⟨2014, 12, 31⟩) : dgtfPodeCobrar c cobranca = false := by
  have : ¬ ((⟨2014, 12, 31⟩ : Date) < d) := fun hlt => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hlt hd)
  simp [dgtfPodeCobrar, h, this]

/-- Paid on 10 January 2015: it could be charged on the 5th, and not again in March. -/
example :
    dgtfPodeCobrar ⟨2014, 2014, 2014, some ⟨2015, 1, 10⟩⟩ ⟨2015, 1, 5⟩ = true ∧
    dgtfPodeCobrar ⟨2014, 2014, 2014, some ⟨2015, 1, 10⟩⟩ ⟨2015, 3, 2⟩ = false := by
  decide

/-! ## Art. 11 — Renovação de arrendamentos -/

/-- Source: Lei 82-B/2014 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Renewal of a lease for a public service, made in
the name of the State or by a public institute between 1990 and 2005 (both years included), needs the DGTF's opinion. -/
def renovacaoSujeitaAParecerDGTF (celebradoPeloEstadoOuInstitutoPublico : Bool) (anoContrato : Nat) : Bool :=
  celebradoPeloEstadoOuInstitutoPublico && decide (1990 ≤ anoContrato) && decide (anoContrato ≤ 2005)

/-- Source: Lei 82-B/2014 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Last day to send the contract to the DGTF: 60 days
before the start of the period (legal or contractual) for opposing renewal. -/
def ultimoDiaRemessaContrato (inicioPrazoOposicao : Date) : Date := subDays inicioPrazoOposicao 60

/-- Source: Lei 82-B/2014 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Sent in time when sent on or before that day. -/
def remessaContratoAtempo (inicioPrazoOposicao entrega : Date) : Bool :=
  decide (entrega ≤ ultimoDiaRemessaContrato inicioPrazoOposicao)

theorem remessa_exemplo :
    remessaContratoAtempo ⟨2015, 6, 1⟩ ⟨2015, 4, 2⟩ = true ∧ remessaContratoAtempo ⟨2015, 6, 1⟩ ⟨2015, 4, 3⟩ = false := by
  decide

/-! ## Art. 16 — Programa Polis -/

/-- 6 000 000 euros in cents. -/
def tetoPolis : Cents := 600000000

/-- Source: Lei 82-B/2014 [corpo] art. 16 (vigor 1900-01-01). The Ministry may allocate funds from the capital of
the Polis companies, with the finance minister's authorisation, up to 6 000 000 euros (total, in cents). -/
def alocacaoPolisPermitida (totalAlocado : Cents) (autorizacaoFinancas : Bool) : Bool :=
  autorizacaoFinancas && decide (0 ≤ totalAlocado) && decide (totalAlocado ≤ tetoPolis)

theorem polis_sem_autorizacao (t : Cents) : alocacaoPolisPermitida t false = false := by
  simp [alocacaoPolisPermitida]

/-! ## Art. 17 — Reorganização de serviços -/

/-- Source: Lei 82-B/2014 [corpo] art. 17 n.º 1 (vigor 1900-01-01). In 2015 only reorganisations in the general
reduction of dirigente posts and structures, or that reduce expense, or that improve the operational efficacy of the
security forces and the SIRP, are admitted. The article sets no limit for other years. -/
def reorganizacaoAdmitida (ano : Nat)
    (noContextoReducaoTransversal diminuiDespesa melhoraEficaciaSegurancaOuSIRP : Bool) : Bool :=
  ano != 2015 || noContextoReducaoTransversal || diminuiDespesa || melhoraEficaciaSegurancaOuSIRP

/-- Source: Lei 82-B/2014 [corpo] art. 17 n.º 2 (vigor 1900-01-01). A new service or structure, even a temporary one,
may be created only if offset by the extinction or rationalisation of existing ones in the same ministry with a
reduction of expense, unless the Council of Ministers decides otherwise expressly and with reasons. -/
def criacaoServicoAdmitida (compensadaNoMesmoMinisterioComDiminuicaoDespesa deliberacaoExpressaFundamentadaCM : Bool) : Bool :=
  deliberacaoExpressaFundamentadaCM || compensadaNoMesmoMinisterioComDiminuicaoDespesa

/-- Source: Lei 82-B/2014 [corpo] art. 17 n.º 3 (vigor 1900-01-01). The number of dirigente posts (counting those
actually filled) may not rise, except where expense falls. -/
def cargosDirigentesAdmitidos (providosAntes providosDepois : Nat) (diminuiDespesa : Bool) : Bool :=
  decide (providosDepois ≤ providosAntes) || diminuiDespesa

theorem criacao_sem_compensacao_so_com_CM (d : Bool) :
    criacaoServicoAdmitida false d = d := by simp [criacaoServicoAdmitida]

theorem cargos_sem_aumento_sempre_admitidos (a d : Nat) (h : d ≤ a) (b : Bool) :
    cargosDirigentesAdmitidos a d b = true := by simp [cargosDirigentesAdmitidos, h]

/-! ## Art. 18 n.º 7 -/

/-- 150 000 euros, to the Ministry of Justice (cents). -/
def montanteJustica : Cents := 15000000
/-- 246 800 euros, to the Agência para a Modernização Administrativa (cents). -/
def montanteAMA : Cents := 24680000

/-- Source: Lei 82-B/2014 [corpo] art. 18 n.º 7 (vigor 1900-01-01). The Government is authorised to transfer from the
Ministry of Economy 150 000 euros to Justice and 246 800 euros to the AMA (read as ceilings). -/
def transferenciaEconomiaAutorizada (paraJustica paraAMA : Cents) : Bool :=
  decide (0 ≤ paraJustica) && decide (paraJustica ≤ montanteJustica) &&
    decide (0 ≤ paraAMA) && decide (paraAMA ≤ montanteAMA)

theorem total_autorizado_art18_n7 : montanteJustica + montanteAMA = 39680000 := by decide

/-! ## Art. 19 — Requalificação -/

/-- Source: Lei 82-B/2014 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Of the amount budgeted for the pay of workers
placed in requalificação for the year of placement, 60 % is transferred by the originating service to the INA
(units of 10⁻⁵ cent). -/
def transferenciaINA (orcamentado : Cents) : Int := scaled orcamentado 60000

/-- Source: Lei 82-B/2014 [corpo] art. 19 n.º 1 (vigor 1900-01-01). The remainder goes to the Ministry of Finance, in
its own rubric (units of 10⁻⁵ cent). -/
def transferenciaFinancas (orcamentado : Cents) : Int := orcamentado * 100000 - transferenciaINA orcamentado

theorem requalificacao_soma (o : Cents) : transferenciaINA o + transferenciaFinancas o = o * 100000 := by
  unfold transferenciaFinancas; omega

theorem requalificacao_financas_40 (o : Cents) : transferenciaFinancas o = scaled o 40000 := by
  unfold transferenciaFinancas transferenciaINA scaled; omega

/-- The INA always receives at least as much as Finance (for non-negative budgets). -/
theorem requalificacao_ina_maior (o : Int) (h : 0 ≤ o) : transferenciaFinancas o ≤ transferenciaINA o := by
  unfold transferenciaFinancas transferenciaINA scaled; omega

/-! ## Art. 21 — Retenção de transferências -/

inductive Credor
  | cga | adse | sns | segurancaSocial | dgtf
  /-- "matéria de contribuições e impostos" -/
  | contribuicoesEImpostos
  /-- debts from not using, or misusing, FEEI funds -/
  | fundosEuropeus
  | outro
  deriving DecidableEq, Repr

inductive Devedor
  | organismoAutonomo | regiaoAutonoma | autarquiaLocal
  deriving DecidableEq, Repr

def Credor.abrangido : Credor → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 82-B/2014 [corpo] art. 21 n.os 1 and 3 (vigor 1900-01-01). State transfers may
be retained to satisfy debts "vencidos e exigíveis" to the creditors of n.º 1; for local
authorities only under Lei 73/2013 or the special regime of the Código das Expropriações, which
n.º 3 keeps. -/
def retencaoPorDebitoPermitida (devedor : Devedor) (credor : Credor)
    (vencido exigivel nosTermosLei73_2013 regimeCodigoExpropriacoes : Bool) : Bool :=
  credor.abrangido && vencido && exigivel &&
    (match devedor with
    | .autarquiaLocal => nosTermosLei73_2013 || regimeCodigoExpropriacoes
    | _ => true)

/-- Source: Lei 82-B/2014 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Retention for debts of the autonomous regions
cannot exceed 5 % of the annual transfer. -/
def retencaoRegiaoDentroDoTeto (retido transferenciaAnual : Cents) : Bool :=
  decide (retido * 100000 ≤ scaled transferenciaAnual 5000)

/-- Source: Lei 82-B/2014 [corpo] art. 21 n.º 4 (vigor 1900-01-01). When the information required by the budget
framework law is not given on time to the Ministry of Finance, for a reason imputable to the bodies, transfers may be
retained and advances refused until the situation is remedied (`sanada`). -/
def retencaoPorFaltaDeInformacao
    (informacaoTempestiva motivoImputavelAosOrgaos sanada : Bool) : Bool :=
  !informacaoTempestiva && motivoImputavelAosOrgaos && !sanada

/-- Source: Lei 82-B/2014 [corpo] art. 21 n.º 5 (vigor 1900-01-01). A request for budget reinforcement arising from
new commitments or lower own revenue must come with a plan for sustainable reduction of the corresponding expense. -/
def reforcoOrcamentalAdmissivel (novosCompromissosOuMenorReceitaPropria planoReducaoApresentado : Bool) : Bool :=
  !novosCompromissosOuMenorReceitaPropria || planoReducaoApresentado

/-- Source: Lei 82-B/2014 [corpo] art. 21 n.º 6 (vigor 1900-01-01). Transfers to local authorities
may also be retained for debts "vencidos e exigíveis" to the State from sale, encumbrance or lease
of the properties of art. 13 n.º 1 (`deImoveisDoArt13`), and the retention is revenue allocated as
there provided. -/
def retencaoAutarquiaPorImoveisEstado (deImoveisDoArt13 vencido exigivel : Bool) : Bool :=
  deImoveisDoArt13 && vencido && exigivel

theorem autarquia_exige_regime_proprio (c : Credor) (v e : Bool) :
    retencaoPorDebitoPermitida .autarquiaLocal c v e false false = false := by
  simp [retencaoPorDebitoPermitida]

theorem retencao_so_se_vencido (d : Devedor) (c : Credor) (e n x : Bool) :
    retencaoPorDebitoPermitida d c false e n x = false := by
  simp [retencaoPorDebitoPermitida]

theorem regiao_teto_5pc (retido t : Int) (h : retencaoRegiaoDentroDoTeto retido t = true) :
    20 * retido ≤ t := by
  have h' : retido * 100000 ≤ t * 5000 := of_decide_eq_true h
  omega

/-! ## Art. 22 — Transferências para fundações -/

inductive Origem
  /-- direct or indirect administration of the State, with the public higher education
  institutions -/
  | servicoOuOrganismoDoEstado
  | regiaoAutonoma | autarquiaLocal | outraEntidadePublica
  deriving DecidableEq, Repr

/-- A transfer to a foundation, with the facts that art. 22 asks about. -/
structure Transferencia where
  origem : Origem
  /-- the transferor is one of the entities of Lei 75/2014 art. 2 n.º 9 (not in this batch) -/
  entidadeN9Lei75 : Bool
  valor : Cents
  ano : Nat
  /-- n.º 7: co-financed PAC support or national agricultural/rural/fisheries aid -/
  excluidaPAC : Bool
  /-- n.º 13: Instituto Universitário de Lisboa, Universidade do Porto or Universidade de Aveiro -/
  destinatariaN13 : Bool
  /-- n.º 14 a) to e) applies -/
  excecaoN14 : Bool
  /-- n.º 4: the foundation took part in the census -/
  fundacaoAcedeuAoCenso : Bool
  /-- n.º 4: its information was complete and correct -/
  informacaoCensoUtilizavel : Bool
  /-- n.º 5: the transferor met art. 4 of Lei 1/2012 -/
  origemCumpriuLei1_2012 : Bool
  /-- n.º 5: the transferor in 2014 met n.º 7 of art. 20 of Lei 83-C/2013 -/
  origemCumpriuN7Art20em2014 : Bool
  /-- `some true` favourable opinion, `some false` unfavourable, `none` no opinion -/
  parecerFinancas : Option Bool

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.os 1, 7, 13 and 14 (vigor 1900-01-01). The article applies to transfers
made during 2015 other than PAC/national agricultural aid (n.º 7), those to the three foundations of n.º 13, and the
cases of n.º 14. -/
def abrangida (t : Transferencia) : Bool :=
  t.ano == 2015 && !t.excluidaPAC && !t.destinatariaN13 && !t.excecaoN14

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.os 4 and 5 (vigor 1900-01-01). Transfers by the direct
and indirect administration of the State are forbidden to a foundation that did not join the
census or whose information was incomplete or wrong, and from a service that did not meet art. 4
of Lei 1/2012 or, in 2014, n.º 7 of art. 20 of Lei 83-C/2013. -/
def proibida (t : Transferencia) : Bool :=
  abrangida t && t.origem == .servicoOuOrganismoDoEstado &&
    (!t.fundacaoAcedeuAoCenso || !t.informacaoCensoUtilizavel || !t.origemCumpriuLei1_2012 ||
      !t.origemCumpriuN7Art20em2014)

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.os 8 and 9 (vigor 1900-01-01). Binding prior opinion of the finance
minister is required for transfers by the entities of Lei 75/2014 art. 2 n.º 9, but not for those of the autonomous
regions and local authorities. -/
def parecerExigido (t : Transferencia) : Bool :=
  abrangida t && t.entidadeN9Lei75 && t.origem != .regiaoAutonoma && t.origem != .autarquiaLocal

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.º 9 (vigor 1900-01-01). Regions and local authorities must report each
transfer to the IGF within 30 days (counted from the transfer). -/
def comunicacaoIGFExigida (t : Transferencia) : Bool :=
  abrangida t && (t.origem == .regiaoAutonoma || t.origem == .autarquiaLocal)

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.º 9 (vigor 1900-01-01). Reported on time if within 30
days of the transfer; an end on a Sunday or holiday passes to the next working day. Source: DL
47344/1966 [anexo] art. 279 b) and e) (vigor 1900-01-01). -/
def comunicacaoIGFAtempo (dataTransferencia dataComunicacao : Date) : Bool :=
  decide (dataComunicacao.toDays ≤ ccEnd calendario dataTransferencia.toDays 30)

/-- A transfer of 1 May 2015: the 30th day is a Sunday, and the report of 1 June is in time. -/
example :
    comunicacaoIGFAtempo ⟨2015, 5, 1⟩ ⟨2015, 6, 1⟩ = true ∧
    comunicacaoIGFAtempo ⟨2015, 5, 1⟩ ⟨2015, 6, 2⟩ = false := by
  decide +kernel

/-- 5 October 2015 was a working Monday, so a transfer of 5 September is reported by then. -/
example :
    comunicacaoIGFAtempo ⟨2015, 9, 5⟩ ⟨2015, 10, 5⟩ = true ∧
    comunicacaoIGFAtempo ⟨2015, 9, 5⟩ ⟨2015, 10, 6⟩ = false ∧
    comunicacaoIGFAtempo ⟨2015, 5, 5⟩ ⟨2015, 6, 5⟩ = false := by
  decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.º 10 (vigor 1900-01-01). The parecer may be issued only after checking
a) compliance with RCM 13-A/2013 and art. 20 of Lei 83-C/2013, b) the transferor's compliance with Lei 1/2012 and
c) the foundation's situation under the Lei-Quadro das Fundações. -/
def parecerPodeSerEmitido (cumprimentoRCMeArt20 transferenteCumpriuLei1_2012 situacaoFundacaoValidada : Bool) : Bool :=
  cumprimentoRCMeArt20 && transferenteCumpriuLei1_2012 && situacaoFundacaoValidada

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.º 11 (vigor 1900-01-01). A transfer made without the prior opinion, or
against its sense, gives rise to civil, financial and disciplinary liability. -/
def geraResponsabilidade (t : Transferencia) : Bool :=
  parecerExigido t && t.parecerFinancas != some true

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.º 12 (vigor 1900-01-01). For autonomous bodies, regions and local
authorities, a transfer in breach reduces their State-budget transfers by the corresponding amount (read as the
amount transferred in breach). -/
def reducaoTransferenciasOE (autonomaRegionalOuLocal : Bool)
    (valorEmIncumprimento : Cents) : Cents :=
  if autonomaRegionalOuLocal then valorEmIncumprimento else 0

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.º 2 (vigor 1900-01-01). For a State service that made
the foundation no transfer in 2008-2010, the total of 2015 is at most the lowest annual total of
2012-2014 reduced as RCM 13-A/2013 provides (`reducao`); `none` for the other cases. -/
def tetoN2 (servicoDoEstado semTransferenciasEm2008a2010 : Bool) (menorTotalAnual2012a2014 : Cents)
    (reducao : Cents → Cents) : Option Cents :=
  if servicoDoEstado && semTransferenciasEm2008a2010 then some (reducao menorTotalAnual2012a2014)
  else none

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.º 3 (vigor 1900-01-01). The global amount that the
State services may give in 2015 to a foundation listed in RCM 13-A/2013 is at most what it
received from them in 2014. -/
def tetoGlobalRespeitado (fundacaoNaRCM13A : Bool) (transferencias2015 : List Cents)
    (recebido2014 : Cents) : Bool :=
  !fundacaoNaRCM13A || decide (total transferencias2015 ≤ recebido2014)

/-- Source: Lei 82-B/2014 [corpo] art. 22 n.os 1, 2 and 16 (vigor 1900-01-01). Cap on one transferor
in 2015 for a foundation in RCM 13-A/2013: the amount granted under art. 20 n.º 1 of Lei 83-C/2013,
unless a despacho of the two ministers (n.º 16) allows more in exceptional and specially justified
cases; and the ceiling of n.º 2 (`tetoN2`), which the despacho does not lift. -/
def valorAdmissivel (fundacaoNaRCM13A despachoDoN16 : Bool) (valor concedidoArt20 : Cents)
    (limiteN2 : Option Cents) : Bool :=
  !fundacaoNaRCM13A || ((despachoDoN16 || decide (valor ≤ concedidoArt20)) &&
    (match limiteN2 with
    | some limite => decide (valor ≤ limite)
    | none => true))

/-- The despacho of n.º 16 exceeds the ceiling of n.º 1, and not that of n.º 2. -/
theorem despacho_n16_nao_levanta_n2 (despacho : Bool) (valor concedido limite : Cents)
    (h : valorAdmissivel true despacho valor concedido (some limite) = true) : valor ≤ limite := by
  simp [valorAdmissivel] at h
  exact h.2

/-- With the despacho and no ceiling of n.º 2, any amount is allowed; without it, up to n.º 1. -/
example :
    valorAdmissivel true true 200 100 none = true ∧
    valorAdmissivel true false 200 100 none = false ∧
    valorAdmissivel true true 200 100 (tetoN2 true true 90 id) = false := by decide

/-- The bans of n.os 4 and 5 are for the State services: a region or a municipality is never
caught by them. -/
theorem proibicao_so_para_o_estado (t : Transferencia)
    (h : t.origem ≠ .servicoOuOrganismoDoEstado) :
    proibida t = false := by
  simp [proibida, h]

/-- A transfer excluded by n.º 7, n.º 13 or n.º 14 is never forbidden, needs no opinion and no report. -/
theorem excluidas_livres (t : Transferencia) (h : abrangida t = false) :
    proibida t = false ∧ parecerExigido t = false ∧ comunicacaoIGFExigida t = false ∧ geraResponsabilidade t = false := by
  simp [proibida, parecerExigido, comunicacaoIGFExigida, geraResponsabilidade, h]

/-- Regions and local authorities never need the opinion; they must report instead. -/
theorem regioes_autarquias_comunicam (t : Transferencia) (h : t.origem = .regiaoAutonoma ∨ t.origem = .autarquiaLocal)
    (ha : abrangida t = true) : parecerExigido t = false ∧ comunicacaoIGFExigida t = true := by
  rcases h with h | h <;> simp [parecerExigido, comunicacaoIGFExigida, h, ha]

/-- Liability arises exactly when an opinion was required and it is not a favourable one. -/
theorem responsabilidade_iff (t : Transferencia) :
    geraResponsabilidade t = true ↔ parecerExigido t = true ∧ t.parecerFinancas ≠ some true := by
  simp [geraResponsabilidade]

/-- A favourable opinion does not lift the bans of n.os 4 and 5. It does exclude the liability of
n.º 11, which looks only at the opinion. -/
theorem parecer_favoravel_nao_levanta_proibicao (t : Transferencia) :
    proibida { t with parecerFinancas := some true } = proibida t ∧
    geraResponsabilidade { t with parecerFinancas := some true } = false :=
  ⟨rfl, by simp [geraResponsabilidade]⟩

/-- Conditions a), b), c) of n.º 10 are cumulative: no single one is enough. -/
theorem parecer_exige_as_tres (a b c : Bool) (h : parecerPodeSerEmitido a b c = true) : a = true ∧ b = true ∧ c = true := by
  simpa [parecerPodeSerEmitido, and_assoc] using h

/-! ## Arts. 23 and 24 — Programação militar -/

/-- Source: Lei 82-B/2014 [corpo] art. 23 (vigor 1900-01-01). In 2015 the dotação of mapa XV (Lei de Programação
Militar) is reduced by 33,34 % relative to the amounts of the Lei Orgânica n.º 4/2006; result in units of 10⁻⁵ cent. -/
def dotacaoLPM2015 (montanteLeiOrganica : Cents) : Int := montanteLeiOrganica * 100000 - scaled montanteLeiOrganica 33340

/-- Source: Lei 82-B/2014 [corpo] art. 24 (vigor 1900-01-01). In 2015, and until the revision following the approval of
the Armed Forces dispositivo, the dotação of the Lei de Programação das Infraestruturas Militares is reduced by
50,89 % relative to the amounts of the Lei Orgânica n.º 3/2008 (units of 10⁻⁵ cent); after the revision the article
fixes no amount. -/
def dotacaoLPIM2015 (montanteLeiOrganica : Cents) (revisaoJaEfetuada : Bool) : Option Int :=
  if revisaoJaEfetuada then none else some (montanteLeiOrganica * 100000 - scaled montanteLeiOrganica 50890)

/-- 33,34 % is more than a third: the cut is slightly larger than the "one third" it resembles. -/
theorem lpm_corte_mais_de_um_terco (m : Int) (h : 0 < m) : m * 100000 < 3 * scaled m 33340 := by
  unfold scaled; omega

theorem lpm_resto_menos_de_dois_tercos (m : Int) (h : 0 < m) : 3 * dotacaoLPM2015 m < 2 * (m * 100000) := by
  unfold dotacaoLPM2015 scaled; omega

theorem lpim_resto_menos_de_metade (m : Int) (h : 0 < m) :
    ∃ r, dotacaoLPIM2015 m false = some r ∧ 2 * r < m * 100000 := by
  refine ⟨m * 100000 - scaled m 50890, by simp [dotacaoLPIM2015], ?_⟩
  unfold scaled; omega

/-! ## Art. 38 — Proibição de valorizações remuneratórias -/

inductive Ato
  | alteracaoPosicionamento | progressao | promocao | nomeacaoOuGraduacaoSuperior
  /-- prémio or similar benefit above the limits of art. 39 -/
  | premioAcimaDoLimite
  | concursoCategoriaSuperior
  /-- remuneração diferente da da categoria de origem, mobilidade na categoria, new situations -/
  | remuneracaoDiferenteMobilidadeNaCategoria
  /-- n.º 3: mobilidade intercarreiras ou categorias -/
  | mobilidadeIntercarreiras
  | outro
  deriving DecidableEq, Repr

/-- n.º 2 a) to d): the acts that count as "valorizações" (n.º 3 takes intercarreiras mobility out). -/
def Ato.eValorizacao : Ato → Bool
  | .mobilidadeIntercarreiras => false
  | .outro => false
  | _ => true

/-- The four cumulative requirements of n.º 7. -/
structure Requisitos7 where
  cargoOuFuncoesPrevistosEmLeiOuEstatuto : Bool
  leiPrevMudancaComoCondicaoOuConsequencia : Bool
  demaisRequisitosPreenchidos : Bool
  designacaoImprescindivel : Bool

def Requisitos7.todos (r : Requisitos7) : Bool :=
  r.cargoOuFuncoesPrevistosEmLeiOuEstatuto && r.leiPrevMudancaComoCondicaoOuConsequencia &&
    r.demaisRequisitosPreenchidos && r.designacaoImprescindivel

/-- What may save an act from the ban. -/
structure Ressalvas where
  /-- n.º 5: the promotion had to occur, under the general law until 31 December 2010, before the article's start -/
  promocaoDevidaAntesDe2011 : Bool := false
  /-- n.º 7: requirements of the change of category/post needed for an office -/
  n7 : Option Requisitos7 := none
  /-- n.º 9: prior favourable despacho of the finance minister and of the minister of the area (or the competent
  organ of the region or municipality) -/
  despachoPrevioN9 : Bool := false
  /-- n.º 10: the despacho came before the concurso was opened or continued -/
  despachoAnteriorAoConcurso : Bool := false
  /-- n.º 10: the despacho fixed the maximum number of workers -/
  numeroLimiteFixado : Bool := false
  /-- art. 39: the prize is within the limits -/
  premioDentroDosLimites : Bool := false
  /-- n.os 15, 16, 17: internship concluded, completed transition of revised careers, university/polytechnic career
  transitions -/
  ressalvaN15a17 : Bool := false

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.º 10 (vigor 1900-01-01). When the change depends on a
concurso, the despacho must come before the concurso is opened or continued and fix the maximum
number of workers covered. -/
def concursoParaMudancaN10Admitido (despachoAnterior : Bool) (numeroLimiteFixado : Bool) : Bool :=
  despachoAnterior && numeroLimiteFixado

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.os 7, 9 and 10 (vigor 1900-01-01). The exception for a
change of category or post needed for an office, and for the concurso on which it depends. -/
def excecaoMudancaCategoria (ato : Ato) (r : Ressalvas) : Bool :=
  (match r.n7 with
  | some q => q.todos
  | none => false) && r.despachoPrevioN9 &&
    (match ato with
    | .nomeacaoOuGraduacaoSuperior | .promocao => true
    | .concursoCategoriaSuperior =>
        concursoParaMudancaN10Admitido r.despachoAnteriorAoConcurso r.numeroLimiteFixado
    | _ => false)

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.os 1, 2, 3, 5, 7, 9, 10, 15, 16 and 17 (vigor
1900-01-01). Whether an act in favour of the covered staff is forbidden: it must be a valorização
of n.º 2 and no ressalva applies. -/
def atoVedado (pessoalAbrangido : Bool) (ato : Ato) (r : Ressalvas) : Bool :=
  pessoalAbrangido && ato.eValorizacao &&
    !(r.ressalvaN15a17) &&
    !(ato == .promocao && r.promocaoDevidaAntesDe2011) &&
    !excecaoMudancaCategoria ato r &&
    !(ato == .premioAcimaDoLimite && r.premioDentroDosLimites)

/-- The same ban without the exception of n.º 5, read strictly from n.os 1 and 2. -/
def atoVedadoSemN5 (pessoalAbrangido : Bool) (ato : Ato) (r : Ressalvas) : Bool :=
  atoVedado pessoalAbrangido ato { r with promocaoDevidaAntesDe2011 := false }

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.º 8 (vigor 1900-01-01). In 2015, for the listed
military and police staff, a change of category or post needed for an office takes effect only
from the day after publication in the Diário da República (or, if publication is waived, on the
date of the appointing despacho, as read here). -/
def inicioEfeitosMudancaN8 (publicacao : Date) (dispensadaPublicacao : Bool) (despachoNomeacao : Date) : Date :=
  if dispensadaPublicacao then despachoNomeacao else publicacao.addDays 1

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.º 8 a) (vigor 1900-01-01). The other reading: the
despacho takes the place of the publication, and the effects start on the day after either. -/
def inicioEfeitosMudancaN8Alt (publicacao : Date) (dispensadaPublicacao : Bool)
    (despachoNomeacao : Date) : Date :=
  (if dispensadaPublicacao then despachoNomeacao else publicacao).addDays 1

/-- The two readings differ by a day when publication is waived. -/
example :
    inicioEfeitosMudancaN8 ⟨2015, 3, 2⟩ true ⟨2015, 3, 2⟩ = ⟨2015, 3, 2⟩ ∧
    inicioEfeitosMudancaN8Alt ⟨2015, 3, 2⟩ true ⟨2015, 3, 2⟩ = ⟨2015, 3, 3⟩ := by
  decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.º 8 (vigor 1900-01-01). Conditions of the n.º 8
change: in 2015, for the listed staff, with its need justified, effects not before the date above,
and no increase in personnel expense in the entity. -/
def mudancaN8Admitida (ano : Nat) (pessoalListado necessidadeJustificada : Bool)
    (inicioPermitido inicioEfetivo : Date) (variacaoDespesaPessoal : Int) : Bool :=
  ano == 2015 && pessoalListado && necessidadeJustificada &&
    decide (inicioPermitido ≤ inicioEfetivo) && decide (variacaoDespesaPessoal ≤ 0)

/-- Result for a pending concurso of n.º 2 c) (n.º 12). -/
inductive EstadoConcurso | suspenso | prossegueComDespacho | cessado
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.º 12 (vigor 1900-01-01). Pending concursos stay suspended, unless the
head of the service decides to end them, or a despacho under n.º 9 lets them go on. -/
def estadoConcursoPendente (dirigenteDecideCessar despachoN9 : Bool) : EstadoConcurso :=
  if dirigenteDecideCessar then .cessado else if despachoN9 then .prossegueComDespacho else .suspenso

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.os 13 and 14 (vigor 1900-01-01). Service rendered while the article is in
force by the covered staff counts for no promotion, progression, change of pay position or category that depends on
time served; the exception is the service of the n.º 8 staff, for change of category or post. Result in days. -/
def tempoServicoContado (dias : Nat) (prestadoNaVigencia pessoalDoN1 pessoalDoN8 mudancaDeCategoriaOuPosto : Bool) : Nat :=
  if prestadoNaVigencia && pessoalDoN1 && !(pessoalDoN8 && mudancaDeCategoriaOuPosto) then 0 else dias

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.os 4 b) and 6 (vigor 1900-01-01). A change of pay position, progression or
promotion after the article's vigência may not take effect before the date on which it is made. -/
def efeitosNaoRetroativos (dataDaAlteracao dataDeEfeitos : Date) : Bool := decide (dataDaAlteracao ≤ dataDeEfeitos)

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.os 4 b) and 6 (vigor 1900-01-01). The other reading:
the effects may not be earlier than the end of the article's vigência (31 December 2015, in its
original period of application). -/
def efeitosPosterioresAoFimDeVigencia (dataDeEfeitos : Date) : Bool := decide ((⟨2015, 12, 31⟩ : Date) < dataDeEfeitos)

/-- Consequences of acting against a ban of this kind. -/
structure Consequencia where
  nulo : Bool
  responsabilidadeCivilFinanceiraDisciplinar : Bool
  pagamentosIndevidos : Bool
  /-- the act keeps its effects for the time it was executed -/
  efeitosPreservadosEnquantoExecutado : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.os 19 and 20 (vigor 1900-01-01). An act in breach is null, its authors
are civilly, financially and disciplinarily liable, and the spending is "pagamento indevido". No saving of the effects
already produced. -/
def consequenciaViolacao38 (violacao : Bool) : Option Consequencia :=
  if violacao then some ⟨true, true, true, false⟩ else none

/-- Source: Lei 82-B/2014 [corpo] art. 38 n.º 3 (vigor 1900-01-01). Intercarreiras mobility is never caught by the
ban of n.os 1 and 2. -/
theorem mobilidade_intercarreiras_livre (p : Bool) (r : Ressalvas) : atoVedado p .mobilidadeIntercarreiras r = false := by
  simp [atoVedado, Ato.eValorizacao]

/-- A promotion that the general law made obligatory before 2011 is allowed under n.º 5, but would be forbidden
under n.os 1-2 alone: the two readings differ. -/
theorem n5_vs_n2_promocao :
    atoVedado true .promocao { promocaoDevidaAntesDe2011 := true } = false ∧
    atoVedadoSemN5 true .promocao { promocaoDevidaAntesDe2011 := true } = true := by
  decide

/-- n.º 7 needs all four requirements: with one missing, the n.º 9 despacho does not save the act.
-/
theorem n7_exige_quatro (r : Requisitos7) (h : r.todos = false) (p : Bool) (rr : Ressalvas)
    (hr : rr.n7 = some r) (hn : rr.ressalvaN15a17 = false) :
    atoVedado p .nomeacaoOuGraduacaoSuperior rr = p := by
  have e1 : (Ato.nomeacaoOuGraduacaoSuperior == Ato.promocao) = false := by decide
  have e2 : (Ato.nomeacaoOuGraduacaoSuperior == Ato.premioAcimaDoLimite) = false := by decide
  simp [atoVedado, excecaoMudancaCategoria, Ato.eValorizacao, hr, hn, h, e1, e2]

/-- With the requirements of n.º 7 and the despacho of n.º 9, a concurso is allowed exactly on the
conditions of n.º 10. -/
theorem concurso_n10_iff (r : Requisitos7) (h : r.todos = true) (rr : Ressalvas)
    (hr : rr.n7 = some r) (hd : rr.despachoPrevioN9 = true) (hn : rr.ressalvaN15a17 = false) :
    atoVedado true .concursoCategoriaSuperior rr =
      !concursoParaMudancaN10Admitido rr.despachoAnteriorAoConcurso rr.numeroLimiteFixado := by
  have e1 : (Ato.concursoCategoriaSuperior == Ato.promocao) = false := by decide
  have e2 : (Ato.concursoCategoriaSuperior == Ato.premioAcimaDoLimite) = false := by decide
  simp [atoVedado, excecaoMudancaCategoria, Ato.eValorizacao, hr, hd, hn, h, e1, e2]

/-- A prize above the art. 39 limits is forbidden, one within them is not. -/
theorem premio_vedado_so_acima_do_limite (rr : Ressalvas) (hn : rr.ressalvaN15a17 = false) :
    atoVedado true .premioAcimaDoLimite rr = !rr.premioDentroDosLimites := by
  simp [atoVedado, excecaoMudancaCategoria, Ato.eValorizacao, hn]

/-- Published on 31 March 2015: the effects start on 1 April. -/
theorem n8_inicio_exemplo :
    inicioEfeitosMudancaN8 ⟨2015, 3, 31⟩ false ⟨2015, 3, 1⟩ = ⟨2015, 4, 1⟩ := by decide

/-- The n.º 13 freeze: staff of n.º 1 get nothing from service in the period, except the n.º 8 staff for category/post. -/
theorem n13_n14 (d : Nat) :
    tempoServicoContado d true true false false = 0 ∧ tempoServicoContado d true true true true = d := by
  simp [tempoServicoContado]

/-- The two readings of "em data anterior" differ: effects on 1 January 2016 for a change made in March 2016. -/
theorem n6_leituras_diferem :
    efeitosNaoRetroativos ⟨2016, 3, 1⟩ ⟨2016, 1, 1⟩ = false ∧ efeitosPosterioresAoFimDeVigencia ⟨2016, 1, 1⟩ = true := by
  decide

theorem violacao38_nula (c : Consequencia) (h : consequenciaViolacao38 true = some c) :
    c.nulo = true ∧ c.efeitosPreservadosEnquantoExecutado = false := by
  simp [consequenciaViolacao38] at h
  subst h
  simp

/-! ## Art. 39 — Prémios de desempenho -/

/-- `k` prizes within `p` % of `n` workers, without rounding. -/
def dentroDePercentagem (premiados trabalhadores percentagem : Nat) : Bool :=
  decide (100 * premiados ≤ percentagem * trabalhadores)

/-- Source: Lei 82-B/2014 [corpo] art. 39 n.os 1 and 2 (vigor 1900-01-01). Performance prizes may be given, as an
exception, to at most 2 % of the service's workers (5 % under the portaria's efficiency criteria), on the latest
performance evaluation, provided there is no overall increase in personnel expense in the entity. -/
def premiosPermitidos (premiados trabalhadores : Nat) (excecional baseadoNaUltimaAvaliacao criteriosPortariaEficiencia
    aumentoGlobalDespesaPessoal : Bool) : Bool :=
  excecional && baseadoNaUltimaAvaliacao && !aumentoGlobalDespesaPessoal &&
    dentroDePercentagem premiados trabalhadores (if criteriosPortariaEficiencia then 5 else 2)

theorem limite5_maior_que_limite2 (k n : Nat) (h : dentroDePercentagem k n 2 = true) : dentroDePercentagem k n 5 = true := by
  simp [dentroDePercentagem] at *
  omega

/-- The extension to 5 % does not lift the ban on an increase of personnel expense. -/
theorem aumento_de_despesa_proibe_sempre (k n : Nat) (e a c : Bool) :
    premiosPermitidos k n e a c true = false := by
  simp [premiosPermitidos]

/-- Without rounding, a service with fewer than 50 workers can give no prize under the 2 % limit, and one with fewer
than 20 none under 5 %. If the limit were rounded up the answer would differ; the article does not say. -/
theorem servico_pequeno (n : Nat) (h : n < 50) : dentroDePercentagem 1 n 2 = false := by
  simp [dentroDePercentagem]; omega

theorem servico_pequeno5 (n : Nat) (h : n < 20) : dentroDePercentagem 1 n 5 = false := by
  simp [dentroDePercentagem]; omega

/-- With exactly 50 workers one prize fits under 2 %. -/
theorem cinquenta_trabalhadores : dentroDePercentagem 1 50 2 = true := by decide

/-! ## Art. 40 — Graduação de militares -/

/-- The date three months after the start of instrução complementar. -/
def tresMesesDepois (inicio : Date) : Date := addMonths inicio 3

/-- What happens to a militar at the end of instrução complementar. -/
inductive PassagemDePosto
  /-- graduated on that date -/
  | graduacaoEm (d : Date)
  /-- the instruction ended earlier; promotion to the post follows its end -/
  | promocaoAposFimDaInstrucao (fim : Date)
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 40 n.os 1 and 2 (vigor 1900-01-01). The graduations of the Estatuto dos
Militares das Forças Armadas occur three months after the start of the instrução complementar (n.º 1); if the
instruction lasts less than three months, the promotion to the post that follows its end is not affected (n.º 2). -/
def passagemDePosto (inicioInstrucao fimInstrucao : Date) : PassagemDePosto :=
  if fimInstrucao < tresMesesDepois inicioInstrucao then .promocaoAposFimDaInstrucao fimInstrucao
  else .graduacaoEm (tresMesesDepois inicioInstrucao)

/-- The graduation never falls after the end of the instruction. -/
theorem graduacao_nao_depois_do_fim (i f d : Date) (h : passagemDePosto i f = .graduacaoEm d) : d ≤ f := by
  unfold passagemDePosto at h
  split at h
  · cases h
  · rename_i hn
    injection h with h
    subst h
    exact Nat.le_of_not_lt hn

theorem exemplo_40 :
    passagemDePosto ⟨2015, 1, 31⟩ ⟨2015, 6, 30⟩ = .graduacaoEm ⟨2015, 4, 30⟩ ∧
    passagemDePosto ⟨2015, 1, 31⟩ ⟨2015, 4, 29⟩ = .promocaoAposFimDaInstrucao ⟨2015, 4, 29⟩ := by decide

/-! ## Art. 45 — Trabalho extraordinário -/

inductive DiaTrabalho | normal | descansoSemanalOuFeriado
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 45 n.os 1 and 2 (vigor 1900-01-01). The increase on the hourly pay for overtime
in 2015: on a normal day 12,5 % for the first hour and 18,75 % for each later hour or fraction; on a rest or holiday
day 25 % for each hour. Computed per minute: result is milli-percent × minutes, so the increase in cents is
`retribuicaoHoraria * result / (100000 * 60)`. -/
def acrescimoMilliPercentMinutos (dia : DiaTrabalho) (minutos : Nat) : Nat :=
  match dia with
  | .normal => 12500 * min minutos 60 + 18750 * (minutos - 60)
  | .descansoSemanalOuFeriado => 25000 * minutos

/-- Source: Lei 82-B/2014 [corpo] art. 45 n.os 1, 2 and 3 (vigor 1900-01-01). The regime applies
in 2015, its original period, to the staff of Lei 75/2014 art. 2 n.º 9 whose normal period does
not exceed 420 minutes a day and 2100 a week, whatever the collective agreements say (n.º 3).
Returns the increase in the units above, times the hourly pay in cents, or `none`. -/
def acrescimoHorasExtra (ano : Nat) (pessoalN9Lei75 : Bool) (periodoDiarioMin periodoSemanalMin : Nat)
    (dia : DiaTrabalho) (retribuicaoHoraria : Cents) (minutos : Nat) : Option Int :=
  if ano == 2015 && pessoalN9Lei75 && periodoDiarioMin ≤ 420 && periodoSemanalMin ≤ 2100 then
    some (retribuicaoHoraria * (acrescimoMilliPercentMinutos dia minutos : Nat))
  else none

theorem acrescimo_normal_mono (m m' : Nat) (h : m ≤ m') :
    acrescimoMilliPercentMinutos .normal m ≤ acrescimoMilliPercentMinutos .normal m' := by
  simp only [acrescimoMilliPercentMinutos]
  omega

/-- A normal day never pays more than a rest day for the same time. -/
theorem normal_nao_mais_que_descanso (m : Nat) :
    acrescimoMilliPercentMinutos .normal m ≤ acrescimoMilliPercentMinutos .descansoSemanalOuFeriado m := by
  simp only [acrescimoMilliPercentMinutos]
  omega

/-- The first hour on a normal day pays exactly half the rest-day rate. -/
theorem primeira_hora_metade : acrescimoMilliPercentMinutos .normal 60 * 2 = acrescimoMilliPercentMinutos .descansoSemanalOuFeriado 60 := by
  decide

/-- Two hours on a normal day are 31,25 % of the hourly pay; on a rest day 50 %. -/
theorem duas_horas :
    acrescimoMilliPercentMinutos .normal 120 = 31250 * 60 ∧ acrescimoMilliPercentMinutos .descansoSemanalOuFeriado 120 = 50000 * 60 := by
  decide

/-- The regime does not cover staff with longer normal hours: for them the article gives no figure. -/
theorem periodo_longo_sem_regime (r : Cents) (m : Nat) (dia : DiaTrabalho) :
    acrescimoHorasExtra 2015 true 421 2100 dia r m = none := by
  simp [acrescimoHorasExtra]

/-! ## Art. 47 — Controlo de recrutamento -/

/-- The cumulative requirements of n.º 2 a) to e). -/
structure Requisitos47 where
  relevanteInteressePublico : Bool
  impossibilidadeOcuparComVinculoOuRequalificacao : Bool
  cabimentoOrcamental : Bool
  deveresInformacaoLei57_2011 : Bool
  parecerPrevioFavoravelDaTutela : Bool

def Requisitos47.todos (r : Requisitos47) : Bool :=
  r.relevanteInteressePublico && r.impossibilidadeOcuparComVinculoOuRequalificacao && r.cabimentoOrcamental &&
    r.deveresInformacaoLei57_2011 && r.parecerPrevioFavoravelDaTutela

/-- Source: Lei 82-B/2014 [corpo] art. 47 n.os 1 and 2 (vigor 1900-01-01). Opening a concurso for
candidates without a prior permanent public-employment bond is forbidden; in an exceptional
situation, duly justified, the finance and public-administration ministers may authorise it, with
a maximum number, if all five requirements hold. -/
def aberturaConcursoPermitida
    (visadoPeloN1 situacaoExcecionalFundamentada autorizacaoMinistrosFinancasEAP : Bool)
    (r : Requisitos47) : Bool :=
  !visadoPeloN1 || (situacaoExcecionalFundamentada && autorizacaoMinistrosFinancasEAP && r.todos)

/-- Source: Lei 82-B/2014 [corpo] art. 47 n.º 2 (vigor 1900-01-01). The authorisation fixes a maximum; recruiting
more is outside it. -/
def recrutamentoDentroDoMaximo (recrutados maximoFixado : Nat) : Bool := decide (recrutados ≤ maximoFixado)

/-- Last day of the six months of art. 47 n.º 4, passed from a closed day to the next working day.
Source: Lei 82-B/2014 [corpo] art. 47 n.º 4 (vigor 1900-01-01);
DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def fimSeisMesesHomologacao (inicio : Date) : Nat :=
  roll calendario.opn (addMonths inicio 6).toDays

/-- 1 December was a working day in 2015 and is a holiday again in 2016. -/
example :
    fimSeisMesesHomologacao ⟨2015, 6, 1⟩ = Date.toDays ⟨2015, 12, 1⟩ ∧
    fimSeisMesesHomologacao ⟨2016, 6, 1⟩ = Date.toDays ⟨2016, 12, 2⟩ := by
  decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 47 n.os 4 and 8 (vigor 1900-01-01). Six months after the
authorisation without homologation of the final list, the recruiting service must, once the
selection methods were applied, ask the ministers for authorisation to continue; also for
procedures in course when the law entered into force. -/
def devePedirNovaAutorizacao (dataAutorizacao hoje : Date)
    (listaHomologada metodosSelecaoAplicados : Bool) : Bool :=
  !listaHomologada && metodosSelecaoAplicados &&
    decide (fimSeisMesesHomologacao dataAutorizacao < hoje.toDays)

/-- The same six months counted from the parecer of n.º 3, the only thing n.º 3 contains. -/
def devePedirNovaAutorizacaoDesdeParecer (dataParecer hoje : Date)
    (listaHomologada metodosSelecaoAplicados : Bool) : Bool :=
  !listaHomologada && metodosSelecaoAplicados &&
    decide (fimSeisMesesHomologacao dataParecer < hoje.toDays)

/-- Source: Lei 82-B/2014 [corpo] art. 47 n.os 6 and 7 (vigor 1900-01-01). Hirings and appointments after a concurso
in breach are null and their authors are liable, but they keep full effect for the time they were executed; the payments
made to those hired are "pagamentos indevidos". -/
def consequenciaViolacao47 (violacao : Bool) : Option Consequencia :=
  if violacao then some ⟨true, true, true, true⟩ else none

/-- Source: Lei 82-B/2014 [corpo] art. 47 n.º 9 (vigor 1900-01-01). During 2015 the Government promotes centralised
recruitment by the INA, except for special-regime careers. -/
def recrutamentoCentralizadoINA (ano : Nat) (carreiraRegimeEspecial : Bool) : Bool :=
  ano == 2015 && !carreiraRegimeEspecial

theorem sem_requisito_so_se_nao_visado (v : Bool) (r : Requisitos47) (h : r.cabimentoOrcamental = false) :
    aberturaConcursoPermitida v true true r = !v := by
  simp [aberturaConcursoPermitida, Requisitos47.todos, h]

/-- The ban of art. 38 and that of art. 47 differ on the effects: art. 47 saves what was executed, art. 38 does not. -/
theorem nulidades_diferem :
    consequenciaViolacao38 true ≠ consequenciaViolacao47 true := by decide

/-- The reference in n.º 4 is to "a autorização prevista no número anterior" but n.º 3 has no authorisation; counted from
the parecer instead of the authorisation, the service has to ask earlier. -/
theorem art47_n4_referencia_diverge :
    ∃ aut parecer hoje : Date, parecer < aut ∧
      devePedirNovaAutorizacao aut hoje false true = false ∧
      devePedirNovaAutorizacaoDesdeParecer parecer hoje false true = true :=
  ⟨⟨2015, 3, 10⟩, ⟨2015, 2, 1⟩, ⟨2015, 8, 15⟩, by decide, by decide, by decide⟩

end Law.Acts.Lei_82_B_2014.P001
