import Law.Common

/-!
# Portaria 57-A/2015 (SI: sistemas de incentivos), batch 029: Parts III, IV, V (FSE operations, I&D in non-business
entities, collective-action support): obligations, applications, deadlines, rates, eligible expenses, changes, reductions

## Articles formalized
* Part III: art. 93 (obrigações), 94 (modalidades de candidatura), 95 (análise: 10 dias úteis), 97 (pagamentos:
  30 dias úteis), 98 (alteração da operação).
* Part IV: art. 107 (elegibilidade dos projetos), 110 (taxas), 111 (despesas elegíveis), 113 (não elegíveis),
  118 (análise), 121 (pagamentos), 122 (alteração), 124 (acompanhamento: auditoria intercalar > 24 meses).
* Part V: art. 132 (elegibilidade), 135 (taxas), 136 (despesas elegíveis), 142 (análise), 144 (obrigações),
  145 (pagamentos), 146 (alteração/prorrogação), 147 (redução).
* Nothing is triaged.

## Modelling choices and readings
* Money is `Cents`, rates milli-percent (`Law.Common`). Amounts produced from a rate are kept exact in units of
  10^-5 cent (`Law.scaled`), the text prescribing no rounding, except the 1 720-hour rate (art. 111 n.º 8 b), floored
  to the cent and said so.
* Judgment and acts of the management authority ("casos devidamente justificados", "autorização", "anuência",
  "excecionais e devidamente fundamentados") are `Bool` inputs. Ceilings set "em aviso" are parameters.
* Working days are naturals counted by the caller (`Law/Prazos` calendars are not needed: every deadline here is a
  plain count from a stated trigger). A delivery is `Option Nat`: `none` = never delivered.
* Month deadlines on dates use `addMonths` (last day of the month when the day does not exist). "Nos seis meses
  seguintes" / "no prazo máximo de três meses" are read as: start date ≤ communication date + 6 (3) months.
* Art. 93 d): "cinco anos após a conclusão da operação a contar da data do pagamento final" is read as 60 months from
  the final payment (the explicit counting rule); the authority may authorise a different period or a relocation.
* Art. 98 n.º 1 b) ends with a comma in the DB text (artefact); arts. 122 n.º 1 and 146 n.º 2 carry the same rule.
* Art. 107: the 36 (+12) months of n.º 3 c) apply to IC&DT projects and integrated programmes; internationalisation
  of I&DI has 24 (+12) (n.º 9 a); IPR protection 36 with no extension, research infrastructures 36 (+12) (n.º 10).
  n.º 5 (wider programme) is a flag: funding beyond the limits needs a new decision.
* Art. 110 n.º 2 d): the 80 % / 60 % limits are applied to the rate per activity type.
* Art. 136 n.º 3: the aviso limit is read as capping the salary already proportioned to the time allocation
  ("na proporção da afetação temporal e até ao limite"); mandatory social charges are added on top, as an amount.
* Art. 144 c): the text juxtaposes "durante o período de três anos após a conclusão do projeto, durante o período que
  venha a ser definido na formalização"; both periods are applied cumulatively (the obligation lasts while either runs).
* Art. 146 n.º 3 / 147 n.º 2: the "limite" is the 24 months of art. 132 n.º 1 g) (read from the DB, defined locally);
  months of the extension are numbered from 1, quarter q = months 3q-2..3q.

## Findings
None. Observations (not defects):
* Art. 110 n.º 2 d): the 80 % cap binds only for micro and small companies in industrial research
  (65 + 20 = 85); the 60 % cap for experimental development never binds, its maximum being exactly
  60 (`cap110_vincula_so_pequenas_ii`, `cap110_de_nunca_vincula`). The number sets both limits
  expressly, and a limit that cuts nothing contradicts nothing.
* Art. 147 n.º 2's four quarterly bands cover exactly the 12 months of extension allowed by art. 146
  n.º 3 b) (`reducao147_cobre_prorrogacao`); a non-inadmissible extension never takes a project
  beyond 36 months (`prorrogacao146_max_36`). The theorems show that the articles agree.
* Art. 132 n.º 1 g) lets a justified project exceed 24 months with no stated cap; such a project then has no
  "sem redução" extension window under art. 146 n.º 3 a) (`prorrogacao146_acima_limite_sem_janela_livre`). This is
  a consequence of the text, not a contradiction.
* Art. 107 n.º 10: IPR-protection projects cannot be extended at all (`pi107_sem_prorrogacao`). It
  is an express choice: of the two types of project of that number, only the research
  infrastructures get the extension («podendo ser prorrogável, no caso dos projetos de
  desenvolvimento e implementação de infraestruturas de investigação»).

## Left out
Art. 95 n.º 3 / 118 n.º 3 (delegation, organisational), n.º 4 (annex A); 118 n.ºs 5-6 (panels); 97 n.º 2 / 121 n.º 3 /
145 n.º 3 (procedures defined by AD&C); 113 n.º 3 (aviso limits); 124 n.ºs 1-3, 5 beyond the flags used; 136 n.º 4
(aviso limits) and n.º 7 (scholarship limits set in avisos); 147 n.º 1 (refers to art. 23 of DL 159/2014, not read).
-/

namespace Law.Acts.Portaria_57_A_2015.P029

open Law

/-! ## Helpers -/

/-- `n` months after `d`; the last day of the month when `d.d` does not exist there. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- `a ≤ r % of b`, exact. -/
def leqPct (a b : Cents) (r : Rate) : Bool := decide (a * 100000 ≤ b * r)

/-- A document requested within a working-day deadline: `entrega = some k` means delivered on working day `k` after
the trigger, `none` never delivered. -/
def entregueNoPrazo (prazo : Nat) (entrega : Option Nat) : Bool :=
  match entrega with
  | none => false
  | some k => decide (k ≤ prazo)

/-! ## Art. 93: obligations of the beneficiaries (Part III) -/

/-- Source: Portaria 57-A/2015 [anexo] art. 93 c) (vigor 1900-01-01). Breach: goods/services of the operation put to
other purposes, leased, sold or encumbered without prior authority authorisation, within the period set in the grant. -/
def violacao93c (dentroPeriodoFormalizado onerado autorizacaoPrevia : Bool) : Bool :=
  dentroPeriodoFormalizado && onerado && !autorizacaoPrevia

/-- Source: Portaria 57-A/2015 [anexo] art. 93 d) (vigor 1900-01-01). Assets kept in the activity and location kept for
5 years (60 months) from the final payment, unless the authority authorised another period (`prazoAutorizado`, months)
or the relocation. Returns true on breach. -/
def violacao93d (mesesDesdePagamentoFinal : Nat) (prazoAutorizado : Option Nat)
    (ativosAfetos localizacaoMantida relocalizacaoAutorizada : Bool) : Bool :=
  decide (mesesDesdePagamentoFinal < prazoAutorizado.getD 60) &&
    (!ativosAfetos || (!localizacaoMantida && !relocalizacaoAutorizada))

/-- Source: Portaria 57-A/2015 [anexo] art. 93 a), b), e) (vigor 1900-01-01). The other obligations, as flags. -/
def cumpreOutras93 (elementosNosPrazos comunicouAlteracoes contratacaoPublica : Bool) : Bool :=
  elementosNosPrazos && comunicouAlteracoes && contratacaoPublica

/-- After 60 months from the final payment, without another authorised period, nothing in 93 d) can be breached. -/
theorem violacao93d_expira (m : Nat) (a l r : Bool) (h : 60 ≤ m) : violacao93d m none a l r = false := by
  simp [violacao93d, Option.getD]; omega

/-! ## Art. 94: modalities of application -/

inductive Modalidade94 | concurso | convite
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 94 n.º 1 (vigor 1900-01-01). A predefined-period annual plan must programme
at least 12 months. -/
def planoAnualValido (mesesProgramados : Nat) : Bool := decide (12 ≤ mesesProgramados)

/-- Source: Portaria 57-A/2015 [anexo] art. 94 n.º 1, 2 (vigor 1900-01-01). Concurso is the rule; the invitation is
admissible only in exceptional and duly reasoned cases. -/
def modalidadeAdmissivel (m : Modalidade94) (excecional fundamentado : Bool) : Bool :=
  match m with
  | .concurso => true
  | .convite => excecional && fundamentado

/-- Mandatory content of an aviso (n.º 4). -/
structure Aviso94 where
  elementosArt16n6DL159 : Bool
  autoridadeGestao : Bool
  objetivosPrioridades : Bool
  areaGeografica : Bool
  pontuacaoMinima : Bool
  /-- n.º 3: pre-formatted operations need the structuring parameters in the aviso -/
  preFormatada : Bool
  parametrosEstruturantes : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 94 n.º 3, 4 (vigor 1900-01-01). The aviso contains the elements of
DL 159/2014 art. 16 n.º 6 and a)-d); for pre-formatted operations also the structuring parameters. -/
def avisoCompleto (a : Aviso94) : Bool :=
  a.elementosArt16n6DL159 && a.autoridadeGestao && a.objetivosPrioridades && a.areaGeografica && a.pontuacaoMinima &&
    (!a.preFormatada || a.parametrosEstruturantes)

/-- Source: Portaria 57-A/2015 [anexo] art. 94 n.º 6 (vigor 1900-01-01). Applications are submitted by electronic
form on Balcão 2020. -/
def submissaoValida (formularioBalcao2020 : Bool) : Bool := formularioBalcao2020

/-! ## Arts. 95, 118, 142: missing clarifications within 10 working days -/

/-- Generic: the application is analysed only with the available elements when the requested clarifications are not
delivered within 10 working days. -/
def soElementosDisponiveis (entrega : Option Nat) : Bool := !entregueNoPrazo 10 entrega

/-- Source: Portaria 57-A/2015 [anexo] art. 95 n.º 2 (vigor 1900-01-01). Part III: clarifications not delivered within
10 working days → analysis with the available elements only. -/
def analise95 (entrega : Option Nat) : Bool := soElementosDisponiveis entrega

/-- Source: Portaria 57-A/2015 [anexo] art. 118 n.º 2 (vigor 2018-12-11). Part IV: same 10-working-day rule. -/
def analise118 (entrega : Option Nat) : Bool := soElementosDisponiveis entrega

/-- Source: Portaria 57-A/2015 [anexo] art. 142 n.º 2 (vigor 1900-01-01). Part V: same 10-working-day rule. -/
def analise142 (entrega : Option Nat) : Bool := soElementosDisponiveis entrega

/-- Source: Portaria 57-A/2015 [anexo] art. 142 n.º 3 (vigor 1900-01-01). A negotiation phase may occur only for
applications by invitation. -/
def negociacaoPossivel142 (m : Modalidade94) : Bool := m == .convite

/-! ## Arts. 97, 121, 145: advances on invoices -/

/-- Source: Portaria 57-A/2015 [anexo] art. 97 n.º 1, 3 (vigor 1900-01-01). An advance paid on invoices obliges the
beneficiary to prove full payment of the underlying expense within 30 working days of the advance. True = complied. -/
def comprovativos97 (adiantamentoSobreFaturas : Bool) (entrega : Option Nat) : Bool :=
  !adiantamentoSobreFaturas || entregueNoPrazo 30 entrega

/-- Source: Portaria 57-A/2015 [anexo] art. 121 n.º 1, 4 (vigor 1900-01-01). Same 30-working-day obligation (Part IV). -/
def comprovativos121 (adiantamentoSobreFaturas : Bool) (entrega : Option Nat) : Bool :=
  !adiantamentoSobreFaturas || entregueNoPrazo 30 entrega

/-- Basis for an advance under art. 145 n.º 4. -/
inductive BaseAdiantamento | garantia | faturas | nenhuma
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 145 n.º 4, 5 (vigor 2018-12-11). An advance requires a bank / mutual
guarantee or invoices (then 30 working days to prove payment); FSE-cofinanced innovation/entrepreneurship and
internationalisation projects follow the specific CIC regime instead (`regimeFSE`, not modelled: returns true). -/
def adiantamento145Ok (regimeFSE : Bool) (b : BaseAdiantamento) (entrega : Option Nat) : Bool :=
  regimeFSE ||
    match b with
    | .garantia => true
    | .faturas => entregueNoPrazo 30 entrega
    | .nenhuma => false

/-! ## Arts. 98, 122, 146: changes to the operation -/

/-- Calendar update before the acceptance term: start delayed by at most 3 months, approved duration unchanged. -/
def calendarioOk (antesTermoAceitacao : Bool) (inicioPrevisto inicioNovo : Date) (duracaoAprovada duracaoNova : Nat) :
    Bool :=
  antesTermoAceitacao && decide (inicioNovo ≤ addMonths inicioPrevisto 3) && duracaoNova == duracaoAprovada

/-- Source: Portaria 57-A/2015 [anexo] art. 98 n.º 1 (vigor 1900-01-01). Calendar update (Part III). -/
def calendario98 := calendarioOk

/-- Source: Portaria 57-A/2015 [anexo] art. 122 n.º 1 (vigor 1900-01-01). Calendar update (Part IV). -/
def calendario122 := calendarioOk

/-- Source: Portaria 57-A/2015 [anexo] art. 146 n.º 2 (vigor 2017-04-21). Calendar update (Part V). -/
def calendario146 := calendarioOk

/-- Categories of n.º 2 of art. 98. -/
inductive Alteracao98
  | beneficiario | designacaoTipologia | descricaoObjetivosIndicadores | datas | despesaCofinanciamento | localizacao
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 98 n.º 2, 3, 4 (vigor 1900-01-01). A change of a n.º 2 category takes
effect only with the explicit consent of the managing authority and, in co-promotion with more than one beneficiary,
the consent of all beneficiaries. -/
def alteracao98Concretizada (_c : Alteracao98) (copromocao todosAnuem anuenciaExplicitaAG : Bool) : Bool :=
  anuenciaExplicitaAG && (!copromocao || todosAnuem)

/-- Revision of contracted results (DL 159/2014 art. 20 n.º 8) on the beneficiary's request. -/
def revisaoResultadosOk (pedido superveniente imprevisivel incontornavel naoImputavel mantemCondicoesMinimas : Bool) :
    Bool :=
  pedido && superveniente && imprevisivel && incontornavel && naoImputavel && mantemCondicoesMinimas

/-- Source: Portaria 57-A/2015 [anexo] art. 98 n.º 5 (vigor 1900-01-01). Revision of results (Part III). -/
def revisao98 := revisaoResultadosOk

/-- Source: Portaria 57-A/2015 [anexo] art. 122 n.º 3 (vigor 1900-01-01). Revision of results (Part IV). -/
def revisao122 := revisaoResultadosOk

/-- Source: Portaria 57-A/2015 [anexo] art. 146 n.º 4 (vigor 2017-04-21). Revision of results (Part V). -/
def revisao146 := revisaoResultadosOk

/-! ## Art. 107: eligibility of I&D projects (Part IV) -/

inductive Tipo107
  | icdt | programaIntegrado | internacionalizacaoIDI | protecaoPI | infraestrutura | pac | provaConceito
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 107 n.º 3 c), n.º 9 a), n.º 10 (vigor 2018-12-11). Maximum duration in
months and the extension allowed in justified cases: IC&DT / integrated programmes 36 + 12; internationalisation of
I&DI 24 + 12; IPR protection 36 + 0; research infrastructures 36 + 12. `none`: no duration rule in this article. -/
def duracao107 : Tipo107 → Option (Nat × Nat)
  | .icdt | .programaIntegrado => some (36, 12)
  | .internacionalizacaoIDI => some (24, 12)
  | .protecaoPI => some (36, 0)
  | .infraestrutura => some (36, 12)
  | .pac | .provaConceito => none

/-- Duration test: within the base, or within base + extension when justified. -/
def duracaoOk107 (t : Tipo107) (meses : Nat) (justificado : Bool) : Bool :=
  match duracao107 t with
  | none => true
  | some (b, e) => decide (meses ≤ b) || (justificado && decide (meses ≤ b + e))

/-- Source: Portaria 57-A/2015 [anexo] art. 107 n.º 1 c) (vigor 2018-12-11). Execution starts within the six months
after the communication of the funding decision, unless justified and authorised. -/
def inicio107Ok (comunicacao inicio : Date) (justificadoAutorizado : Bool) : Bool :=
  decide (inicio ≤ addMonths comunicacao 6) || justificadoAutorizado

/-- Source: Portaria 57-A/2015 [anexo] art. 107 n.º 2 (vigor 2018-12-11). With companies as co-promoters: incentive
effect, companies' eligible expense ≤ 30 % of the project total, and no indirect aid (condition i or ii). -/
def empresas107Ok (comEmpresas efeitoIncentivo : Bool) (despesaEmpresas totalProjeto : Cents)
    (piEntidadesNaoEmpresariais piRepartidaProporcional : Bool) : Bool :=
  !comEmpresas ||
    (efeitoIncentivo && leqPct despesaEmpresas totalProjeto 30000 &&
      (piEntidadesNaoEmpresariais || piRepartidaProporcional))

/-- Source: Portaria 57-A/2015 [anexo] art. 107 n.º 7 (vigor 2018-12-11). PAC: total investment ≥ 1 million euros. -/
def pac107Ok (investimentoTotal : Cents) : Bool := decide (100000000 ≤ investimentoTotal)

/-- Inputs of art. 107 other than duration, start and companies. -/
structure Projeto107 where
  tipo : Tipo107
  ris3 : Bool
  orcamentoDetalhado : Bool
  fontesAsseguradas : Bool
  /-- n.º 3 a), b), d)-h) (IC&DT / integrated programmes), as one flag each -/
  contributoEstrategia : Bool
  planoDivulgacao : Bool
  protocoloCopromocao : Bool
  responsavelIdentificado : Bool
  irSemIncumprimento : Bool
  irVinculo : Bool
  trl04 : Bool
  /-- n.º 6, 8, 9 b), c) -/
  noRoteiroInfraestruturas : Bool
  equipaConcluiuProjetos : Bool
  planoProgramasUE24 : Bool
  historicoUE : Bool
  adicionalidade : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 107 n.º 1 a), b), d), n.º 3, 6, 8, 9 (vigor 2018-12-11). Remaining
eligibility criteria by project type. -/
def criterios107 (p : Projeto107) : Bool :=
  p.ris3 && p.orcamentoDetalhado && p.fontesAsseguradas &&
  (match p.tipo with
   | .icdt | .programaIntegrado =>
       p.contributoEstrategia && p.planoDivulgacao && p.protocoloCopromocao && p.responsavelIdentificado &&
       p.irSemIncumprimento && p.irVinculo && p.trl04
   | .infraestrutura => p.noRoteiroInfraestruturas
   | .provaConceito => p.equipaConcluiuProjetos
   | .internacionalizacaoIDI => p.planoProgramasUE24 && (!p.historicoUE || p.adicionalidade)
   | _ => true)

/-- Source: Portaria 57-A/2015 [anexo] art. 107 n.º 5 (vigor 2018-12-11). A wider work programme may be presented;
funding the months beyond the n.º 3 c) limits needs a new decision after evaluating the results. -/
def financiaAlemLimite107 (t : Tipo107) (meses : Nat) (novaDecisao : Bool) : Bool :=
  match t with
  | .icdt | .programaIntegrado => decide (meses ≤ 48) || novaDecisao
  | _ => false

/-- Source: Portaria 57-A/2015 [anexo] art. 122 n.º 2 (vigor 1900-01-01). An extension of the art. 107 execution
period takes effect only with explicit consent of the managing authority (on top of the art. 107 limits). -/
def prorrogacao122 (t : Tipo107) (meses : Nat) (justificado anuenciaAG : Bool) : Bool :=
  duracaoOk107 t meses justificado &&
    (match duracao107 t with
     | some (b, _) => decide (meses ≤ b) || anuenciaAG
     | none => true)

/-- IPR-protection projects can never exceed 36 months, justified or not. -/
theorem pi107_sem_prorrogacao (m : Nat) (j : Bool) (h : duracaoOk107 .protecaoPI m j = true) : m ≤ 36 := by
  cases j <;> simp [duracaoOk107, duracao107] at h <;> omega

/-! ## Art. 110: funding rates (Part IV) -/

/-- Source: Portaria 57-A/2015 [anexo] art. 110 n.º 1 (vigor 2015-06-20). Maximum ERDF rate for public and private
non-profit entities: 85 % (avisos may set lower effective rates). -/
def taxaMaxNaoEmpresarial110 : Rate := 85000

inductive Dimensao | micro | pequena | media | grande
  deriving DecidableEq, Repr

inductive Atividade | investigacaoIndustrial | desenvolvimentoExperimental
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 110 n.º 2 a), b), c) (vigor 2015-06-20). Base rate + majoration: industrial
research 65 %, experimental development 40 %; +10 p.p. medium, +20 p.p. micro and small. -/
def taxaBruta110 (d : Dimensao) (a : Atividade) : Rate :=
  (match a with | .investigacaoIndustrial => 65000 | .desenvolvimentoExperimental => 40000) +
  (match d with | .micro | .pequena => 20000 | .media => 10000 | .grande => 0)

/-- Source: Portaria 57-A/2015 [anexo] art. 110 n.º 2 d) (vigor 2015-06-20). Global ceiling per activity: 80 % (industrial
research), 60 % (experimental development). -/
def cap110 : Atividade → Rate
  | .investigacaoIndustrial => 80000
  | .desenvolvimentoExperimental => 60000

/-- Maximum rate for companies after the ceiling. -/
def taxaEmpresa110 (d : Dimensao) (a : Atividade) : Rate := min (taxaBruta110 d a) (cap110 a)

/-- Source: Portaria 57-A/2015 [anexo] art. 110 n.º 3 (vigor 2015-06-20). Patent expenses (art. 111 n.º 1 a) vi) and
company participation in IPR / internationalisation projects: 50 %; for non-SMEs this is de minimis aid. -/
def taxaPI110 : Rate := 50000

/-- Whether the n.º 3 incentive is de minimis aid. -/
def deMinimis110 (naoPME : Bool) : Bool := naoPME

theorem cap110_vincula_so_pequenas_ii (d : Dimensao) (a : Atividade) :
    (taxaBruta110 d a > cap110 a) ↔ (a = .investigacaoIndustrial ∧ (d = .micro ∨ d = .pequena)) := by
  cases d <;> cases a <;> decide

theorem cap110_de_nunca_vincula (d : Dimensao) :
    taxaEmpresa110 d .desenvolvimentoExperimental = taxaBruta110 d .desenvolvimentoExperimental := by
  cases d <;> decide

/-- No company rate exceeds the non-business rate, and smaller companies never get less. -/
theorem taxa110_ordem (a : Atividade) :
    taxaEmpresa110 .grande a ≤ taxaEmpresa110 .media a ∧ taxaEmpresa110 .media a ≤ taxaEmpresa110 .pequena a ∧
    taxaEmpresa110 .pequena a = taxaEmpresa110 .micro a ∧ taxaEmpresa110 .micro a ≤ taxaMaxNaoEmpresarial110 := by
  cases a <;> decide

/-! ## Art. 111: eligible expenses (Part IV) -/

inductive TipoProj111 | geral | infraestrutura | protecaoPI | internacionalizacao
  deriving DecidableEq, Repr

inductive Item111
  -- n.º 1 a) i)-x), b)
  | rh | missoes | aquisicaoEquip | amortizacaoEquip | subcontratos | patentes | divulgacao | adaptacaoEdificios
  | outrosBens | especie | indiretos
  -- n.º 2
  | infraConstrucao | infraEquip | infraRH
  -- n.º 3
  | intRH | intDeslocacoes | intServicos | intEspecie
  -- n.º 4
  | piObtencao
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 111 n.º 1, 2, 3, 4 (vigor 2015-10-03). Which items each project type may
claim (n.º 1 applies to all types except infrastructures, IPR and internationalisation; n.ºs 3, 4 are exhaustive). -/
def itemDoTipo111 (t : TipoProj111) (i : Item111) : Bool :=
  match t, i with
  | .geral, .rh | .geral, .missoes | .geral, .aquisicaoEquip | .geral, .amortizacaoEquip
  | .geral, .subcontratos | .geral, .patentes | .geral, .divulgacao | .geral, .adaptacaoEdificios
  | .geral, .outrosBens | .geral, .especie | .geral, .indiretos => true
  | .infraestrutura, .infraConstrucao | .infraestrutura, .infraEquip | .infraestrutura, .infraRH => true
  | .internacionalizacao, .intRH | .internacionalizacao, .intDeslocacoes
  | .internacionalizacao, .intServicos | .internacionalizacao, .intEspecie => true
  | .protecaoPI, .piObtencao => true
  | _, _ => false

/-- Source: Portaria 57-A/2015 [anexo] art. 111 n.º 5 (vigor 2015-10-03). For companies, building adaptation
(n.º 1 a) viii) and proposal-preparation staff (n.º 3 a) are not eligible. -/
def elegivel111 (t : TipoProj111) (i : Item111) (empresa : Bool) : Bool :=
  itemDoTipo111 t i && !(empresa && (i == .adaptacaoEdificios || i == .intRH))

/-- Source: Portaria 57-A/2015 [anexo] art. 111 n.º 5 (vigor 2015-10-03). Patent expenses of non-SMEs are supported
under de minimis. -/
def deMinimis111 (i : Item111) (naoPME : Bool) : Bool := i == .patentes && naoPME

/-- Source: Portaria 57-A/2015 [anexo] art. 111 n.º 7 (vigor 2015-10-03). Indirect costs: flat 25 % of the eligible
direct costs excluding subcontracting and third-party resources (units of 10^-5 cent). -/
def custosIndiretos111 (diretos subcontratacao terceiros : Cents) : Int :=
  scaled (diretos - subcontratacao - terceiros) 25000

/-- Source: Portaria 57-A/2015 [anexo] art. 111 n.º 8 b) (vigor 2015-10-03). Simplified personnel cost: hours worked
× (latest documented gross annual cost / 1 720 h); floored to the cent (no rounding is stated). -/
def custoPessoalHorario111 (custoAnualBruto : Cents) (horas : Nat) : Cents :=
  custoAnualBruto * horas / 1720

/-- Source: Portaria 57-A/2015 [anexo] art. 111 n.º 6 (vigor 2015-10-03). Real costs justified by paid invoices or
equivalent, unless simplified costs apply. -/
def justificacao111Ok (faturaPagaOuEquivalente custosSimplificados : Bool) : Bool :=
  faturaPagaOuEquivalente || custosSimplificados

/-- A full year (1 720 h) at the hourly rate never exceeds the annual cost. -/
theorem custoPessoal111_ano (c : Cents) : custoPessoalHorario111 c 1720 = c := by
  unfold custoPessoalHorario111; simp only [Cents] at *; omega

/-! ## Art. 113: non-eligible expenses (Part IV) -/

/-- The facts of art. 113 n.º 1, 2 about an expense. -/
structure Despesa113 where
  financeira : Bool          -- a)
  veiculo : Bool             -- b)
  imovel : Bool              -- c)
  imovelPrevisto : Bool      -- c) exception
  complementoBolsa : Bool    -- d)
  premio : Bool              -- e)
  multa : Bool               -- f)
  ivaRecuperavel : Bool      -- g)
  outroImposto : Bool        -- h)
  impostoSuportado : Bool    -- h) exception
  amortizacaoCofinanciada : Bool -- i)
  transacaoEntreParticipantes : Bool -- j)
  numerario : Bool           -- k)
  numerarioMaisFrequente : Bool
  valorUnitario : Cents
  outroFinanciamento : Bool  -- l)
  auxilioEstadoArt112 : Bool -- l) exception
  intermediarioPercentagem : Bool -- n)
  foraContaBancaria : Bool   -- o)
  contaImpossivelComFluxo : Bool -- o) exception
  documentoInternoSemFatura : Bool -- p)
  manutencaoInfraestrutura : Bool -- n.º 2

/-- Source: Portaria 57-A/2015 [anexo] art. 113 n.º 1 k) (vigor 2018-12-11). Cash payments are admitted only when cash
is the most frequent means for that kind of expense and the unit amount is below 250 euros. -/
def numerarioAdmitido (maisFrequente : Bool) (valorUnitario : Cents) : Bool :=
  maisFrequente && decide (valorUnitario < 25000)

/-- Source: Portaria 57-A/2015 [anexo] art. 113 n.º 1 a)-p), n.º 2 (vigor 2018-12-11). Non-eligible expense
(m) is revoked; n.º 2 for research infrastructures). -/
def naoElegivel113 (e : Despesa113) (infraestrutura : Bool) : Bool :=
  e.financeira || e.veiculo || (e.imovel && !e.imovelPrevisto) || e.complementoBolsa || e.premio || e.multa ||
  e.ivaRecuperavel || (e.outroImposto && !e.impostoSuportado) || e.amortizacaoCofinanciada ||
  e.transacaoEntreParticipantes || (e.numerario && !numerarioAdmitido e.numerarioMaisFrequente e.valorUnitario) ||
  (e.outroFinanciamento && !e.auxilioEstadoArt112) || e.intermediarioPercentagem ||
  (e.foraContaBancaria && !e.contaImpossivelComFluxo) || e.documentoInternoSemFatura ||
  (infraestrutura && e.manutencaoInfraestrutura)

/-! ## Art. 124: interim audit -/

/-- Source: Portaria 57-A/2015 [anexo] art. 124 n.º 2, 3, 4 (vigor 1900-01-01). Administrative checks of each payment
request and on-site checks may occur at any phase; an interim technical-scientific audit is possible only for
projects whose execution period exceeds 24 months. -/
def auditoriaIntercalarPossivel (prazoMeses : Nat) : Bool := decide (24 < prazoMeses)

/-! ## Art. 132: eligibility (Part V) -/

inductive Tipologia132 | transferencia | redes | internacionalizacao | empreendedorismo | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 132 n.º 1 g) (vigor 2018-12-11). Maximum execution: 24 months, except in
duly justified cases. -/
def duracaoMax132 : Nat := 24

/-- Inputs of art. 132. -/
structure Projeto132 where
  tipologia : Tipologia132
  dataCandidatura : Date
  inicioTrabalhos : Date
  comunicacaoDecisao : Date
  inicioExecucao : Date
  inicioJustificadoAutorizado : Bool
  duracaoMeses : Nat
  duracaoJustificada : Bool
  /-- b): which financing sources are used, and whether each is documented -/
  autofinanciamento : Bool
  fluxosHistoricos : Bool
  bancario : Bool
  compromissoBanco : Bool
  outras : Bool
  documentoOrgao : Bool
  naturezaColetiva : Bool         -- c)
  efeitoIncentivo : Bool          -- d)
  ris3 : Bool                     -- e)
  turismo : Bool                  -- f)
  alinhadoEstrategiaTurismo : Bool
  regiaoOuBeneficiaRegiao : Bool  -- i)
  temFormacao : Bool              -- j)
  formacaoCoerente : Bool
  enquadravelAuxiliosEstado : Bool -- k)
  copromocao : Bool               -- n.º 2
  liderIdentificado : Bool
  protocolo : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 132 n.º 1 a)-k), n.º 2 (vigor 2018-12-11). Eligibility of the project. -/
def elegivel132 (p : Projeto132) : Bool :=
  let redes := p.tipologia == .redes
  (!redes || decide (p.dataCandidatura < p.inicioTrabalhos)) &&
  (!p.autofinanciamento || p.fluxosHistoricos) && (!p.bancario || p.compromissoBanco) &&
  (!p.outras || p.documentoOrgao) &&
  p.naturezaColetiva &&
  (!redes || p.efeitoIncentivo) &&
  (!(redes || p.tipologia == .transferencia) || p.ris3) &&
  (!p.turismo || p.alinhadoEstrategiaTurismo) &&
  (decide (p.duracaoMeses ≤ duracaoMax132) || p.duracaoJustificada) &&
  (decide (p.inicioExecucao ≤ addMonths p.comunicacaoDecisao 3) || p.inicioJustificadoAutorizado) &&
  p.regiaoOuBeneficiaRegiao &&
  (!p.temFormacao || p.formacaoCoerente) &&
  (redes || !p.enquadravelAuxiliosEstado) &&
  (!p.copromocao || (p.liderIdentificado && p.protocolo))

/-! ## Art. 135: funding rates (Part V) -/

/-- Source: Portaria 57-A/2015 [anexo] art. 135 n.º 1 (vigor 1900-01-01). Maximum ERDF/ESF rate: 85 %; 50 % for
entities whose activities fall under state-aid rules. -/
def taxaMax135 (auxilioEstado : Bool) : Rate := if auxilioEstado then 50000 else 85000

/-- Source: Portaria 57-A/2015 [anexo] art. 135 n.º 2 (vigor 1900-01-01). The aviso sets the rate, at most the
maximum. -/
def taxaAviso135Ok (auxilioEstado : Bool) (taxaAviso : Rate) : Bool :=
  decide (0 ≤ taxaAviso ∧ taxaAviso ≤ taxaMax135 auxilioEstado)

/-! ## Art. 136: eligible expenses (Part V) -/

/-- Groups of expenses of art. 136. -/
inductive Grupo136
  | geral          -- n.º 1 a)-m)
  | pessoal        -- n.º 2-4
  | transferencia  -- n.º 5
  | redes          -- n.º 6
  | bolsaJovem     -- n.º 7
  | internacional  -- n.º 8
  | formacao       -- n.º 9
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 136 n.º 1, 5, 6, 7, 8, 9 (vigor 2020-06-16). Which groups each typology
may claim (n.ºs 1-4 always, the rest by typology; n.º 9 when the project integrates training), provided the expense is
directly related, at market conditions and to a capable supplier (n.º 1). -/
def grupoElegivel136 (t : Tipologia132) (g : Grupo136) (integraFormacao relacionadaMercado : Bool) : Bool :=
  relacionadaMercado &&
  match g with
  | .geral | .pessoal => true
  | .transferencia => t == .transferencia
  | .redes => t == .redes
  | .bolsaJovem => t == .empreendedorismo
  | .internacional => t == .internacionalizacao
  | .formacao => integraFormacao

/-- Source: Portaria 57-A/2015 [anexo] art. 136 n.º 2 (vigor 2020-06-16). Staff: existing staff with specific
competences and an employment bond, or new hires (full or part time) with qualification level ≥ 6. -/
def pessoal136Ok (contratar : Bool) (nivelQualificacao : Nat) (competencias vinculo : Bool) : Bool :=
  if contratar then decide (6 ≤ nivelQualificacao) else competencias && vinculo

/-- Source: Portaria 57-A/2015 [anexo] art. 136 n.º 3 (vigor 2020-06-16). Eligible monthly staff cost: base salary in
proportion to the time allocation (`afetacao`, milli-percent), up to the aviso limit, plus mandatory social charges
(units of 10^-5 cent). -/
def custoPessoal136 (salarioBase limiteAviso encargos : Cents) (afetacao : Rate) : Int :=
  min (scaled salarioBase afetacao) (limiteAviso * 100000) + encargos * 100000

/-- Source: Portaria 57-A/2015 [anexo] art. 136 n.º 9 (vigor 2020-06-16). Training: trainers' costs plus a flat rate of
up to 40 % of direct costs (units of 10^-5 cent); `none` when the rate exceeds 40 %. -/
def formacao136 (encargosFormadores custosDiretos : Cents) (taxaFixa : Rate) : Option Int :=
  if 0 ≤ taxaFixa ∧ taxaFixa ≤ 40000 then some (encargosFormadores * 100000 + scaled custosDiretos taxaFixa) else none

/-- Source: Portaria 57-A/2015 [anexo] art. 136 n.º 10 (vigor 2020-06-16). Real costs justified by paid invoices or
equivalent, unless the aviso sets simplified costs (DL 159/2014 art. 7). -/
def justificacao136Ok (faturaPagaOuEquivalente avisoCustosSimplificados : Bool) : Bool :=
  faturaPagaOuEquivalente || avisoCustosSimplificados

/-- The staff cost is bounded by the aviso limit plus the social charges, whatever the salary. -/
theorem custoPessoal136_limite (s l e : Cents) (a : Rate) :
    custoPessoal136 s l e a ≤ l * 100000 + e * 100000 := by
  unfold custoPessoal136; simp only [Cents] at *; omega

/-! ## Art. 144: obligations (Part V) -/

/-- Source: Portaria 57-A/2015 [anexo] art. 144 c) (vigor 1900-01-01). Breach: goods/services encumbered without prior
authorisation while either the 3 years after conclusion or the period set in the grant runs (cumulative reading). -/
def violacao144c (mesesDesdeConclusao : Nat) (dentroPeriodoFormalizado onerado autorizacaoPrevia : Bool) : Bool :=
  (decide (mesesDesdeConclusao < 36) || dentroPeriodoFormalizado) && onerado && !autorizacaoPrevia

/-- Source: Portaria 57-A/2015 [anexo] art. 144 g) (vigor 1900-01-01). Public dissemination actions notified at least
10 working days in advance. -/
def comunicacaoDisseminacao144Ok (diasUteisAntecedencia : Nat) : Bool := decide (10 ≤ diasUteisAntecedencia)

/-- Source: Portaria 57-A/2015 [anexo] art. 144 h) (vigor 1900-01-01). Free, universal access to the products for at
least three years (36 months) after conclusion. -/
def disponibilizacao144Ok (mesesDisponivel : Nat) : Bool := decide (36 ≤ mesesDisponivel)

/-- Source: Portaria 57-A/2015 [anexo] art. 144 a), b), d), e), f) (vigor 1900-01-01). The other obligations as flags;
public procurement only "quando aplicável". -/
def cumpreOutras144 (elementos comunicaAlteracoes situacaoRegularizada contratacaoAplicavel contratacaoCumprida
    divulgacaoLivre : Bool) : Bool :=
  elementos && comunicaAlteracoes && situacaoRegularizada && (!contratacaoAplicavel || contratacaoCumprida) &&
    divulgacaoLivre

/-! ## Arts. 146, 147: extension and reduction (Part V) -/

/-- Source: Portaria 57-A/2015 [anexo] art. 146 n.º 1 (vigor 2017-04-21). Changes of DL 159/2014 art. 20 n.º 7 need a
new decision of the managing authority, except the calendar update of n.º 2. -/
def requerNovaDecisao146 (atualizacaoCalendario : Bool) : Bool := !atualizacaoCalendario

inductive Prorrogacao | semReducao | comReducao | inadmissivel
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 146 n.º 3 (vigor 2017-04-21). Extension (justified cases only): up to the
24-month limit of art. 132 n.º 1 g) without reduction; beyond it, up to 12 months, with the art. 147 reduction. -/
def prorrogacao146 (duracaoTotal : Nat) (justificado : Bool) : Prorrogacao :=
  if !justificado then .inadmissivel
  else if duracaoTotal ≤ duracaoMax132 then .semReducao
  else if duracaoTotal ≤ duracaoMax132 + 12 then .comReducao
  else .inadmissivel

/-- Source: Portaria 57-A/2015 [anexo] art. 147 n.º 2 (vigor 2017-04-21). Reduction of the eligible expenses realised
in month `k` (from 1) of the extension of art. 146 n.º 3 b): 5/10/15/20 % in quarters 1-4. -/
def reducao147 (k : Nat) : Option Rate :=
  match (k + 2) / 3 with
  | 1 => some 5000
  | 2 => some 10000
  | 3 => some 15000
  | 4 => some 20000
  | _ => none

/-- Reduced value (units of 10^-5 cent) of an expense realised in month `k` of the extension. -/
def valorAposReducao147 (despesa : Cents) (k : Nat) : Option Int :=
  (reducao147 k).map fun r => despesa * (100000 - r)

/-- Source: Portaria 57-A/2015 [anexo] art. 147 n.º 3 (vigor 2017-04-21). The authority may waive the reduction on
force majeure causing an irrecoverable delay, proven within 30 days of its occurrence. -/
def dispensa147 (forcaMaiorAtrasoIrrecuperavel : Bool) (diasAteComprovar : Nat) (autoridadeDispensa : Bool) : Bool :=
  forcaMaiorAtrasoIrrecuperavel && decide (diasAteComprovar ≤ 30) && autoridadeDispensa

/-- The four bands of art. 147 n.º 2 cover exactly the 12 months of art. 146 n.º 3 b). -/
theorem reducao147_cobre_prorrogacao :
    (∀ k, k < 20 → 1 ≤ k → k ≤ 12 → (reducao147 k).isSome = true) ∧ reducao147 13 = none := by decide

/-- An admissible extension never takes the project beyond 36 months. -/
theorem prorrogacao146_max_36 (n : Nat) (j : Bool) (h : prorrogacao146 n j ≠ .inadmissivel) : n ≤ 36 := by
  unfold prorrogacao146 duracaoMax132 at h
  cases j <;> simp at h
  split at h
  · omega
  · split at h
    · omega
    · exact absurd rfl h

/-- A project approved above 24 months under the art. 132 g) exception has no reduction-free extension window. -/
theorem prorrogacao146_acima_limite_sem_janela_livre (n : Nat) (j : Bool) (h : 24 < n) :
    prorrogacao146 n j ≠ .semReducao := by
  have h1 : ¬ n ≤ 24 := by omega
  by_cases h2 : n ≤ 36 <;> cases j <;> simp [prorrogacao146, duracaoMax132, h1, h2]

end Law.Acts.Portaria_57_A_2015.P029
