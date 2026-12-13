import Law.Common
import Law.Prazos.Counting

/-!
# DL 280/2007 (regime do património imobiliário público), part 1

## Articles formalized
6 (consignação de receitas), 33 (consulta prévia), 47 (listas provisórias), 51 (operações urbanísticas posteriores:
cancelamento do registo), 58 (restituição de imóveis cedidos), 61 (arrendamento por ajuste directo), 64 (denúncia),
65 (indemnização), 66 (antecipação de rendas), 74 (casa de função: utilização), 75 (casa de função: restituição),
76 (despejo), 81 (escolha do procedimento de venda), 84 (informação e publicidade), 85 (modalidade de pagamento),
89 (propostas), 91 (praça), 92 (adjudicação), 93 (idoneidade), 94 (pagamento), 102 (negociação), 103 (apreciação),
107 (permuta), 109 (avaliadores qualificados).

## Modelling choices and readings
* Money is `Law.Cents`, written `Int` in the signatures so that `omega` sees through it; rates are milli-percent (5 % = `5000`). Dates are `Law.Date`; a period "de N dias" ends on
  `addDays start N` (start day excluded, consecutive days, no transfer of an end falling on a Sunday or holiday).
  Periods in months/years use `Law.Prazos.addMonths`. "Antes do termo" and "no prazo" are read as `≤` the last day; a
  default requires the last day to have passed (`<` today).
* Facts left to judgment ("interesse público", "adequado", "condições favoráveis", "globalmente menos favorável",
  "motivo justificado") are `Bool` inputs. "Pode" is encoded as what is open to the authority.
* Authorisation by the finance minister alone for State property, and by the finance minister and the supervising
  ("tutela") minister for property of an instituto público, is the same rule in 61 n.º 3, 64 n.º 4 and 66 n.º 1;
  it is `autorizadoPor`.
* 6 n.º 1: "nomeadamente" makes the list of purposes non-exhaustive, so the purpose is not a condition. The consigned
  amount is any amount from zero to the whole revenue.
* 6 n.º 2: "5 %" is read as the fixed share that the despacho may allocate (not a ceiling); the result is in units of
  10⁻⁵ cent (`Law.scaled`).
* 33 n.º 3: an answer counts as "resposta no prazo" if it arrives within 20 days of the request; a late answer is
  treated as no answer; an answer of unavailability triggers the following articles whenever it arrives.
* 51 n.º 3: "ou, em qualquer caso, sobre o início efectivo" has two readings (`Leitura51`): the 30 days run from the
  alvará if there is one and from the effective start otherwise (`alvaraSenaoInicio`), or the deadline is the earlier of
  the two (`primeiroDosDois`).
* 58 n.º 3: rent "ou fracção de renda, por cada mês" is read pro rata of the days of the incomplete month
  (rounded down), with the alternative that each month begun counts as a full rent (`LeituraFraccao`). The delay of
  n.º 1 (insufficient notice) has no end date in the text, so only the 30-day restitution of n.º 2 is given a date.
* 61 n.º 1 f): "mais de cinco anos" is measured in months (more than 60).
* 65: the compensation for improvements is the unamortised value, capped by the increase in rental value (n.º 2).
  "Um mês de antecipação" is a whole month; the number of months is an input.
* 66 n.º 1: "dois terços do prazo" is compared in any common unit (months).
* 74 n.º 1: "até ao 3.º grau da linha colateral" is read as qualifying both relatives and in-laws. The obligation of
  cohabitation or maintenance counts only if its source is a law, a court decision or a contract not directly about
  the dwelling.
* 74 n.º 3: liability "nos termos gerais" is a Bool: it arises exactly when the deterioration goes beyond prudent use.
  74 n.º 4: the service or institute bears extraordinary repairs unless they result from misuse.
* 75 n.º 3: the one-year period is counted from the notification of n.º 2 (the text does not name another start),
  and applies when the death occurred, the persons of 74 n.º 1 live there and none has another dwelling.
* 76: only the competence and the 90-day condition are encoded; who executes the eviction is left out.
* 81: negotiation with prior announcement is the default; "preferencialmente" is not a prohibition of the hasta pública
  (it is residual under n.º 4). The letter k) does not exist in the text (j is followed by l)).
* 107 n.º 1 b): "não exceda em 50 %" is read as acquired value ≤ 150 % of the value given.
* 84 n.º 2: "sem prejuízo do disposto no artigo 96.º" is read as lifting the duty to fix a reference price when the
  price is itself what is negotiated (96 a)); the criteria must always be stated.
* 85: interest on each instalment is on the outstanding capital at the annual rate given as parameter (the rate of
  "diferimento de pagamentos de dívidas ao Estado" is outside the text).
* 89: the cheque equals the announced percentage of the proposal, exactly. 92 n.º 2-3: the amount to be paid
  immediately, less the cheque, is encoded as a condition on the sum already paid, so no rounding is needed.
* 92 n.º 2: the five days to name the person run from the provisional adjudication.

## Findings
None. Properties proved: `art94_prazo_maximo` (payment falls 30 days after a notification that is itself due within 30
days of the provisional adjudication, so the cash payment is due at the latest 30 days after a notification made at most
30 days after it), `art89_cheque_minimo` and `art92_sem_pagamento_adicional` (the cheque of a proposal at the minimum
5 % already covers the immediate payment of 92 n.º 2 when the adjudication is at the proposed value),
`art51_leituras_diferem` and `art51_primeiro_nunca_depois` (the two readings of 51 n.º 3 differ exactly when the alvará
comes later than the start), `art65_limite`, `art66_nunca_todo_o_prazo`, `art58_prorata_le_mes_iniciado`.

## Left out
6 n.º 1: the legal budget framework. 33 n.º 2 and 84 n.º 1, 4, 5: content of communications, right to information, fees by
portaria and complementary publicity. 47 n.º 3 a) content of the Código do Registo Predial. 58 n.º 4: the means of
art. 76 are only recorded as a Bool. 61 n.º 5: the procedure of arts. 105 ff. 74 n.º 3: the "termos gerais" of liability.
75 n.º 1: no retention or compensation for improvements (a constant). 89 n.º 5: order of listing. 91 n.º 3: counting
the announcements is a number. 92 n.º 4: the auto de arrematação. 102 n.º 2, 4, 5: simultaneity and minutes. 107 n.º 3.
-/

namespace Law.Acts.DL_280_2007.P001

/-- Shared authorisation rule: the finance minister, and also the supervising minister for property of an instituto
público. -/
def autorizadoPor (institutoPublico : Bool) (financas tutela : Bool) : Bool :=
  financas && (!institutoPublico || tutela)

/-- The deadline of `dias` consecutive days after `inicio` has passed on `hoje`. -/
def decorrido (inicio : Date) (dias : Nat) (hoje : Date) : Bool := decide (inicio.addDays dias < hoje)

/-! ## Art. 6 -/

/-- Source: DL 280/2007 [corpo] art. 6 n.º 1 (vigor 2014-01-01). Consignação by the Orçamento do Estado law of the
whole or part of the revenue from alienation or encumbrance (incl. cedência and arrendamento) of the imóveis of
art. 1 n.º 1 b); the listed purposes ("nomeadamente") are examples and do not restrict it. -/
def consignacaoAdmitida (leiOEDetermina origemAdmitida : Bool) (receita consignado : Int) : Bool :=
  leiOEDetermina && origemAdmitida && decide (0 ≤ consignado) && decide (consignado ≤ receita)

/-- Source: DL 280/2007 [corpo] art. 6 n.º 2 (vigor 2014-01-01). By despacho of the finance minister, 5 % of the
revenue from real-estate operations on property of the State or of institutos públicos may be allocated to the current
expenses of administering State property (chapter 60 of the Finance Ministry); result in units of 10⁻⁵ cent. -/
def afetacaoDespesasCorrentes (despachoFinancas imovelEstadoOuInstituto : Bool) (receita : Int) : Int :=
  if despachoFinancas && imovelEstadoOuInstituto then Law.scaled receita 5000 else 0

theorem consignacao_nao_excede_receita (l o : Bool) (r c : Int) (h : consignacaoAdmitida l o r c = true) :
    c ≤ r := by
  unfold consignacaoAdmitida at h
  simp at h
  exact h.2

theorem afetacao_menos_que_receita (d i : Bool) (r : Int) (hr : 0 < r) :
    afetacaoDespesasCorrentes d i r < r * 100000 := by
  unfold afetacaoDespesasCorrentes Law.scaled
  split <;> omega

/-! ## Art. 33 -/

/-- Source: DL 280/2007 [corpo] art. 33 n.º 3 (vigor 1900-01-01). After the request to the DGTF, the following
articles apply if the DGTF reports that no suitable property is available, or if there is no answer within 20 days
(`respostaEm`: day of the answer counted from the request; a later answer is no answer in time). -/
def aplicamSeArtigosSeguintes (indisponibilidadeInformada : Bool) (respostaEm : Option Nat) (diasDesdePedido : Nat) :
    Bool :=
  indisponibilidadeInformada || (decide (20 < diasDesdePedido) && respostaEm.all (fun d => decide (20 < d)))

theorem art33_resposta_no_prazo_afasta (d dias : Nat) (h : d ≤ 20) :
    aplicamSeArtigosSeguintes false (some d) dias = false := by
  simp [aplicamSeArtigosSeguintes]
  omega

theorem art33_silencio (dias : Nat) :
    aplicamSeArtigosSeguintes false none dias = decide (20 < dias) := by
  simp [aplicamSeArtigosSeguintes]

/-! ## Art. 47 -/

inductive Titular
  | estado
  | institutoPublico
  deriving DecidableEq, Repr

inductive Ministro
  | financas
  | tutela
  deriving DecidableEq, Repr

structure ListaProvisoria where
  titular : Titular
  descricaoPredialComNumero : Bool
  haDuvidaSobreLimitesOuCaracteristicas : Bool
  mencoesPublicitadasPelaDescricao : Bool
  indicaIsencaoLicenciamento : Bool
  publicadaDR2aSerie : Bool
  publicadaJornalNacional : Bool
  publicadaSitioInternet : Bool
  enviadaPreviamenteADGTF : Bool

/-- Source: DL 280/2007 [corpo] art. 47 n.º 1 e 2 (vigor 1900-01-01). The DGTF draws up the list of State property,
homologated by the finance minister; each instituto público draws up its own, homologated by its supervising
minister. -/
def homologador : Titular → Ministro
  | .estado => .financas
  | .institutoPublico => .tutela

/-- Source: DL 280/2007 [corpo] art. 47 n.º 3 e 4 (vigor 1900-01-01). Content of the list: the description of each
property with the registry number if any (a), the published mentions where limits or characteristics are in doubt (b),
and the indication of exemption from licensing (n.º 4). -/
def conteudoCompleto (l : ListaProvisoria) : Bool :=
  l.descricaoPredialComNumero && (!l.haDuvidaSobreLimitesOuCaracteristicas || l.mencoesPublicitadasPelaDescricao)
    && l.indicaIsencaoLicenciamento

/-- Source: DL 280/2007 [corpo] art. 47 n.º 5 (vigor 1900-01-01). The list is published in the 2.ª série of the Diário
da República, in a national newspaper and on a public website; an instituto's list is first sent to the DGTF. -/
def publicacaoConforme (l : ListaProvisoria) : Bool :=
  l.publicadaDR2aSerie && l.publicadaJornalNacional && l.publicadaSitioInternet
    && (l.titular == .estado || l.enviadaPreviamenteADGTF)

/-- Source: DL 280/2007 [corpo] art. 47 n.º 6 (vigor 1900-01-01). Last day for the complaint against the inclusion of a
property in the definitive list: 30 days from the publication in the Diário da República. -/
def ultimoDiaReclamacao (publicacaoDR : Date) : Date := publicacaoDR.addDays 30

/-- Source: DL 280/2007 [corpo] art. 47 n.º 6 (vigor 1900-01-01). The complaint is in time if filed on or before the
last day (and not before the publication). -/
def reclamacaoAtempada (publicacaoDR dia : Date) : Bool :=
  decide (publicacaoDR ≤ dia) && decide (dia ≤ ultimoDiaReclamacao publicacaoDR)

theorem art47_reclamacao_dia30_e_31 :
    reclamacaoAtempada ⟨2024, 1, 10⟩ ⟨2024, 2, 9⟩ = true ∧ reclamacaoAtempada ⟨2024, 1, 10⟩ ⟨2024, 2, 10⟩ = false := by
  decide

theorem art47_reclamacao_mais_cedo (p d d' : Date) (h : reclamacaoAtempada p d = true) (h' : p ≤ d') (hd : d' ≤ d) :
    reclamacaoAtempada p d' = true := by
  simp only [reclamacaoAtempada, Bool.and_eq_true, decide_eq_true_eq] at *
  refine ⟨h', ?_⟩
  have := h.2
  show d'.key ≤ _
  have h3 : d'.key ≤ d.key := hd
  have h4 : d.key ≤ (ultimoDiaReclamacao p).key := this
  omega

/-! ## Art. 51 -/

inductive Leitura51
  | alvaraSenaoInicio
  | primeiroDosDois
  deriving DecidableEq, Repr

/-- Source: DL 280/2007 [corpo] art. 51 n.º 3 (vigor 1900-01-01). Last day to apply for the cancellation of the registry
entry: 30 days after the alvará (if any) and, in any case, counted from the effective start of the urbanistic
operation, under the two readings of "em qualquer caso, sobre o início efectivo". -/
def ultimoDiaCancelamento (l : Leitura51) (alvara : Option Date) (inicio : Date) : Date :=
  match l, alvara with
  | _, none => inicio.addDays 30
  | .alvaraSenaoInicio, some a => a.addDays 30
  | .primeiroDosDois, some a => if a.addDays 30 ≤ inicio.addDays 30 then a.addDays 30 else inicio.addDays 30

inductive Requerente
  | adquirente
  | transmitente
  deriving DecidableEq, Repr

/-- Source: DL 280/2007 [corpo] art. 51 n.º 2 e 3 (vigor 1900-01-01). The registry entry is cancelled on application of
the acquirer, or of the State, instituto or privatised company when it promotes the operation, or ex officio when the
competent organs learn of the operation in the exercise of their functions. -/
def cancelamentoPossivel (quem : Requerente) (operacaoPromovidaPeloTransmitente : Bool)
    (orgaoTomouConhecimentoNoExercicio : Bool) : Bool :=
  orgaoTomouConhecimentoNoExercicio ||
    match quem with
    | .adquirente => true
    | .transmitente => operacaoPromovidaPeloTransmitente

theorem art51_leituras_diferem :
    ultimoDiaCancelamento .alvaraSenaoInicio (some ⟨2024, 3, 1⟩) ⟨2024, 1, 15⟩ = ⟨2024, 3, 31⟩ ∧
    ultimoDiaCancelamento .primeiroDosDois (some ⟨2024, 3, 1⟩) ⟨2024, 1, 15⟩ = ⟨2024, 2, 14⟩ := by
  decide

theorem art51_primeiro_nunca_depois_sem_alvara (i : Date) :
    ultimoDiaCancelamento .primeiroDosDois none i = ultimoDiaCancelamento .alvaraSenaoInicio none i := rfl

theorem art51_primeiro_nunca_depois (a i : Date) :
    (ultimoDiaCancelamento .primeiroDosDois (some a) i).key ≤
      (ultimoDiaCancelamento .alvaraSenaoInicio (some a) i).key := by
  show (if a.addDays 30 ≤ i.addDays 30 then a.addDays 30 else i.addDays 30).key ≤ (a.addDays 30).key
  by_cases h : a.addDays 30 ≤ i.addDays 30
  · rw [if_pos h]; exact Nat.le_refl _
  · rw [if_neg h]
    have h' : ¬ (a.addDays 30).key ≤ (i.addDays 30).key := h
    exact Nat.le_of_lt (Nat.lt_of_not_le h')

/-! ## Art. 58 -/

/-- Source: DL 280/2007 [corpo] art. 58 n.º 1 (vigor 1900-01-01). The vacating of the property must be communicated by
the cessionário to the DGTF at least 120 days in advance. -/
def comunicacaoDesocupacaoAtempada (comunicacao desocupacao : Date) : Bool :=
  decide (comunicacao.addDays 120 ≤ desocupacao)

/-- Source: DL 280/2007 [corpo] art. 58 n.º 2 (vigor 1900-01-01). After the finance minister declares breach of the
conditions or the inconvenience of keeping the cession, the cessionário must return the property within 30 days of
notification, without any indemnity. -/
def ultimoDiaRestituicaoCedencia (notificacao : Date) : Date := notificacao.addDays 30

inductive LeituraFraccao
  | proRata
  | mesIniciado
  deriving DecidableEq, Repr

/-- Source: DL 280/2007 [corpo] art. 58 n.º 3 (vigor 1900-01-01). Indemnity to the State for late return: one rent for
each month of delay, or a fraction of the rent for a fraction of a month (`diasFraccao` of a month of `diasDoMes`). -/
def indemnizacaoAtraso (l : LeituraFraccao) (renda : Int) (mesesCompletos diasFraccao diasDoMes : Nat) : Int :=
  renda * (mesesCompletos : Int) +
    match l with
    | .proRata => renda * (diasFraccao : Int) / (diasDoMes : Int)
    | .mesIniciado => if 0 < diasFraccao then renda else 0

/-- Source: DL 280/2007 [corpo] art. 58 n.º 4 (vigor 1900-01-01). Failure to return within the 30 days of n.º 2 lets the
DGTF use the eviction of art. 76. -/
def podeRecorrerAoDespejo58 (notificacao hoje : Date) (restituiu : Bool) : Bool :=
  !restituiu && decorrido notificacao 30 hoje

theorem art58_prorata_le_mes_iniciado (renda : Int) (m f d : Nat) (hr : 0 ≤ renda) (hf : f ≤ d) (hd : 0 < d) :
    indemnizacaoAtraso .proRata renda m f d ≤ indemnizacaoAtraso .mesIniciado renda m f d := by
  simp only [indemnizacaoAtraso]
  have h1 : renda * (f : Int) ≤ renda * (d : Int) := Int.mul_le_mul_of_nonneg_left (by omega) hr
  have h2 : renda * (f : Int) / (d : Int) ≤ renda := by
    apply Int.ediv_le_of_le_mul (by omega)
    omega
  have h3 : renda ≥ 0 := hr
  by_cases hf0 : 0 < f
  · simp only [if_pos hf0]; omega
  · simp only [if_neg hf0]
    have : f = 0 := by omega
    subst this
    simp

/-! ## Art. 61 -/

structure FactosAjuste61 where
  rendaAnual : Int
  semPropostasNaNegociacao : Bool
  hastaPublicaDeserta : Bool
  arrendatarioSetorPublicoOuEmpresarialEstado : Bool
  arrendatarioUtilidadePublica : Bool
  imovelParaOsSeusFinsPorPeriodoDeterminado : Bool
  mesesDeOcupacao : Nat
  arrendatarioEOOcupante : Bool
  interessePublicoFundamentado : Bool

/-- Source: DL 280/2007 [corpo] art. 61 n.º 1 a) (vigor 2015-01-01). Ground a): annual rent below 7 500 €. -/
def fundamento61a (f : FactosAjuste61) : Bool := decide (f.rendaAnual < 750000)

/-- Source: DL 280/2007 [corpo] art. 61 n.º 1 (vigor 2015-01-01). A lease may be authorised by direct award in the
situations a) to g): rent below 7 500 € a year, no proposals in the negotiation, empty auction, public-sector or
state-enterprise tenant, public-utility tenant for its own purposes, occupation for more than five years by the tenant
himself, or duly justified public interest. -/
def ajusteDirectoArrendamentoAdmitido (f : FactosAjuste61) : Bool :=
  fundamento61a f || f.semPropostasNaNegociacao || f.hastaPublicaDeserta || f.arrendatarioSetorPublicoOuEmpresarialEstado
    || (f.arrendatarioUtilidadePublica && f.imovelParaOsSeusFinsPorPeriodoDeterminado)
    || (decide (60 < f.mesesDeOcupacao) && f.arrendatarioEOOcupante) || f.interessePublicoFundamentado

/-- Source: DL 280/2007 [corpo] art. 61 n.º 1, 2 e 3 (vigor 2015-01-01). Authorisation of the direct award: finance
minister for State property; finance and supervising ministers for property of an instituto público. -/
def arrendamentoAjusteAutorizado (f : FactosAjuste61) (institutoPublico financas tutela : Bool) : Bool :=
  ajusteDirectoArrendamentoAdmitido f && autorizadoPor institutoPublico financas tutela

/-- Source: DL 280/2007 [corpo] art. 61 n.º 6 (vigor 2015-01-01). Income-based (renda apoiada) rent may apply only in
the case of ground f) and if the tenants meet the legal requirements. -/
def rendaApoiadaAplicavel (f : FactosAjuste61) (requisitosLegais : Bool) : Bool :=
  decide (60 < f.mesesDeOcupacao) && f.arrendatarioEOOcupante && requisitosLegais

theorem art61_renda_7500_nao_basta (f : FactosAjuste61) (h : f.rendaAnual = 750000) : fundamento61a f = false := by
  simp [fundamento61a, h]

theorem art61_instituto_precisa_tutela (f : FactosAjuste61) (fin : Bool) :
    arrendamentoAjusteAutorizado f true fin false = false := by
  simp [arrendamentoAjusteAutorizado, autorizadoPor]

/-! ## Art. 64 -/

/-- Source: DL 280/2007 [corpo] art. 64 n.º 1 (vigor 2013-01-01). The State may denounce a lease before its term or
renewal, without court action, when the building serves its services or other public-interest purposes. -/
def podeDenunciarArrendamento (destinadoAServicosOuInteressePublico : Bool) : Bool :=
  destinadoAServicosOuInteressePublico

/-- Source: DL 280/2007 [corpo] art. 64 n.º 2 e 4 (vigor 2013-01-01). The denunciation is authorised by the finance
minister (and also by the supervising minister for property of an instituto público); the DGTF notifies the tenant. -/
def denunciaAutorizada (institutoPublico financas tutela : Bool) : Bool := autorizadoPor institutoPublico financas tutela

/-- Source: DL 280/2007 [corpo] art. 64 n.º 3 (vigor 2013-01-01). A tenant who has not left 120 days after the
notification is subject to immediate eviction under art. 76 n.º 3, without court action. -/
def despejoDenuncia (notificacao hoje : Date) (aindaOcupa : Bool) : Bool :=
  aindaOcupa && decorrido notificacao 120 hoje

/-! ## Art. 65 -/

/-- Source: DL 280/2007 [corpo] art. 65 n.º 1 e 2 (vigor 2013-01-01). Compensation for improvements previously
authorised, not amortised, that raised the rental value: the unamortised value, not above the increase. -/
def compensacaoBenfeitorias (autorizadas : Bool) (valorNaoAmortizado aumentoValorLocativo : Int) : Int :=
  if autorizadas && decide (0 ≤ valorNaoAmortizado) && decide (0 ≤ aumentoValorLocativo)
  then min valorNaoAmortizado aumentoValorLocativo else 0

/-- Source: DL 280/2007 [corpo] art. 65 n.º 1 e 3 (vigor 2013-01-01). On vacating after a denunciation for public
interest the tenant receives one rent per month of anticipation, up to 12 rents, plus the compensation for improvements;
nothing if he is given a functionally identical property. -/
def indemnizacaoDenuncia (renda : Int) (mesesAntecipacao : Nat) (autorizadas : Bool)
    (valorNaoAmortizado aumentoValorLocativo : Int) (recebeImovelEquivalente : Bool) : Int :=
  if recebeImovelEquivalente then 0
  else renda * ((min mesesAntecipacao 12 : Nat) : Int) + compensacaoBenfeitorias autorizadas valorNaoAmortizado aumentoValorLocativo

theorem art65_limite (renda : Int) (m : Nat) (a : Bool) (v u : Int) (e : Bool) (hr : 0 ≤ renda) :
    indemnizacaoDenuncia renda m a v u e ≤ renda * 12 + max u 0 := by
  unfold indemnizacaoDenuncia compensacaoBenfeitorias
  have h1 : renda * ((min m 12 : Nat) : Int) ≤ renda * 12 := Int.mul_le_mul_of_nonneg_left (by omega) hr
  have h2 : 0 ≤ renda * 12 := by omega
  split
  · omega
  · split <;> omega

theorem art65_imovel_equivalente_exclui (renda : Int) (m : Nat) (a : Bool) (v u : Int) :
    indemnizacaoDenuncia renda m a v u true = 0 := by
  simp [indemnizacaoDenuncia]

theorem art65_satura_nos_12 (renda : Int) (m : Nat) (a : Bool) (v u : Int) (e : Bool) (h : 12 ≤ m) :
    indemnizacaoDenuncia renda m a v u e = indemnizacaoDenuncia renda 12 a v u e := by
  simp only [indemnizacaoDenuncia]
  have : min m 12 = 12 := by omega
  simp [this]

theorem art65_compensacao_nao_excede_aumento (a : Bool) (v u : Int) (hu : 0 ≤ u) :
    compensacaoBenfeitorias a v u ≤ u := by
  unfold compensacaoBenfeitorias
  split <;> omega

/-! ## Art. 66 -/

/-- Source: DL 280/2007 [corpo] art. 66 n.º 1 (vigor 2013-01-01). Rent may be paid in advance for a period of at most
two thirds of the contract term, with authorisation of the finance minister (State property) or of the finance and
supervising ministers (instituto público). -/
def antecipacaoRendasAdmitida (prazoContrato periodoAntecipado : Nat) (institutoPublico financas tutela : Bool) : Bool :=
  decide (3 * periodoAntecipado ≤ 2 * prazoContrato) && autorizadoPor institutoPublico financas tutela

/-- Source: DL 280/2007 [corpo] art. 66 n.º 2 (vigor 2013-01-01). During the period of advance the State or institute
may not denounce, unless it returns the advance rents with monetary correction (the indemnity of art. 65 is
unaffected); `denunciaArt64` is the outcome of the other conditions of the denunciation. -/
def denunciaPermitidaComAntecipacao (denunciaArt64 duranteAntecipacao devolveRendasComCorrecao : Bool) : Bool :=
  denunciaArt64 && (!duranteAntecipacao || devolveRendasComCorrecao)

theorem art66_nunca_todo_o_prazo (prazo : Nat) (hp : 0 < prazo) (i f t : Bool) :
    antecipacaoRendasAdmitida prazo prazo i f t = false := by
  simp [antecipacaoRendasAdmitida]
  omega

theorem art66_bloqueio_sem_devolucao (a : Bool) :
    denunciaPermitidaComAntecipacao a true false = false := by
  simp [denunciaPermitidaComAntecipacao]

/-! ## Art. 74 -/

inductive FonteObrigacao
  | lei
  | decisaoJudicial
  | negocioNaoRespeitaAHabitacao
  | negocioRespeitaAHabitacao
  deriving DecidableEq, Repr

inductive Coabitante
  | conjuge
  | unidoDeFacto
  | economiaComum
  | parenteLinhaRecta
  | afimLinhaRecta
  | parenteColateral (grau : Nat)
  | afimColateral (grau : Nat)
  | obrigacaoConvivenciaOuAlimentos (fonte : FonteObrigacao)
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 280/2007 [corpo] art. 74 n.º 1 (vigor 1900-01-01). Besides the user, only the spouse or de facto partner
or person in a shared household, relatives and in-laws in the direct line or up to the 3rd degree of the collateral
line, and persons to whom there is an obligation of cohabitation or maintenance (by law, court decision or a contract not
directly about housing) may live in a casa de função. -/
def podeResidir : Coabitante → Bool
  | .conjuge | .unidoDeFacto | .economiaComum | .parenteLinhaRecta | .afimLinhaRecta => true
  | .parenteColateral g | .afimColateral g => decide (g ≤ 3)
  | .obrigacaoConvivenciaOuAlimentos f => f != .negocioRespeitaAHabitacao
  | .outro => false

/-- Source: DL 280/2007 [corpo] art. 74 n.º 2 (vigor 1900-01-01). The casa de função may not be given any use, free or
paid, other than the mere housing of the persons of n.º 1. -/
def usoPermitido (soHabitacaoDasPessoasDoN1 : Bool) : Bool := soHabitacaoDasPessoasDoN1

/-- Source: DL 280/2007 [corpo] art. 74 n.º 3 (vigor 1900-01-01). The user must keep and return the house as received,
apart from deterioration inherent in prudent use; otherwise he is liable under the general law. -/
def utilizadorResponsavelPelaDeterioracao (deterioracaoAlemDoUsoPrudente : Bool) : Bool := deterioracaoAlemDoUsoPrudente

/-- Source: DL 280/2007 [corpo] art. 74 n.º 4 (vigor 1900-01-01). Extraordinary repairs are borne by the service or
instituto that assigned the house, unless they result from misuse. -/
def servicoSuportaReparacaoExtraordinaria (resultaDeMaUtilizacao : Bool) : Bool := !resultaDeMaUtilizacao

theorem art74_grau4_nao (_ : Unit) : podeResidir (.parenteColateral 4) = false ∧ podeResidir (.afimColateral 3) = true := by
  decide

theorem art74_negocio_de_habitacao_nao :
    podeResidir (.obrigacaoConvivenciaOuAlimentos .negocioRespeitaAHabitacao) = false ∧
    podeResidir (.obrigacaoConvivenciaOuAlimentos .lei) = true := by decide

/-! ## Art. 75 -/

inductive CausaRestituicao
  | aposentacao
  | exoneracaoOuDemissao
  | falecimento
  | alteracaoSituacaoProfissional
  | transferenciaLocalidade
  deriving DecidableEq, Repr

/-- Source: DL 280/2007 [corpo] art. 75 n.º 1 (vigor 1900-01-01). The situations that end the right to the casa de
função: a) retirement, b) dismissal or removal, c) death, d) change of professional situation ending the activity
(temporarily or not), e) transfer to another locality. -/
def causaDeRestituicao (c : CausaRestituicao) : Bool :=
  match c with
  | .aposentacao | .exoneracaoOuDemissao | .falecimento | .alteracaoSituacaoProfissional | .transferenciaLocalidade => true

/-- Source: DL 280/2007 [corpo] art. 75 n.º 2 e 3 (vigor 1900-01-01). Last day to return the casa de função after the
notification: 90 days; one year if the user died and the persons of art. 74 n.º 1 live there without another dwelling. -/
def ultimoDiaRestituicaoCasa (c : CausaRestituicao) (pessoasDoN1ResidemNaCasa algumaTemOutraHabitacao : Bool)
    (notificacao : Date) : Date :=
  if c == .falecimento && pessoasDoN1ResidemNaCasa && !algumaTemOutraHabitacao
  then Law.Prazos.addMonths notificacao 12 else notificacao.addDays 90

/-- Source: DL 280/2007 [corpo] art. 75 n.º 4 (vigor 1900-01-01). When the deadlines pass without return, the minister
responsible for the service or instituto orders immediate eviction, without court action. -/
def despejoCasaFuncao (c : CausaRestituicao) (pessoas outra : Bool) (notificacao hoje : Date) (aindaOcupa : Bool) : Bool :=
  aindaOcupa && decide (ultimoDiaRestituicaoCasa c pessoas outra notificacao < hoje)

theorem art75_prazo_falecimento_exemplo :
    ultimoDiaRestituicaoCasa .falecimento true false ⟨2024, 1, 10⟩ = ⟨2025, 1, 10⟩ ∧
    ultimoDiaRestituicaoCasa .falecimento true true ⟨2024, 1, 10⟩ = ⟨2024, 4, 9⟩ ∧
    ultimoDiaRestituicaoCasa .aposentacao true false ⟨2024, 1, 10⟩ = ⟨2024, 4, 9⟩ := by decide

/-! ## Art. 76 -/

/-- Source: DL 280/2007 [corpo] art. 76 n.º 1 e 2 (vigor 1900-01-01). Whoever occupies State or instituto property
without title and does not leave within 90 days of notification is subject to immediate eviction, without court action,
ordered by the finance minister (State) or the supervising minister (instituto). -/
def despejoSemTitulo (semTitulo aindaOcupa : Bool) (notificacao hoje : Date) : Bool :=
  semTitulo && aindaOcupa && decorrido notificacao 90 hoje

/-- Source: DL 280/2007 [corpo] art. 76 n.º 2 (vigor 1900-01-01). Minister who orders the eviction. -/
def ministroDoDespejo (imovelDoEstado : Bool) : Ministro := if imovelDoEstado then .financas else .tutela

/-! ## Art. 81 -/

inductive Procedimento
  | negociacao
  | ajusteDirecto
  | hastaPublica
  deriving DecidableEq, Repr

structure FactosAjuste81 where
  valorImovel : Int
  semPropostasNaNegociacao : Bool
  hastaPublicaDeserta : Bool
  ameacaRuinaEUrgenciaESolucaoRecuperacao : Bool
  adquirenteSetorPublicoOuEmpresarialEstado : Bool
  adquirenteUtilidadePublicaParaOsSeusFins : Bool
  adquirenteFundoMaioritariamenteDoVendedor : Bool
  mesesOcupadoPeloAdquirente : Nat
  adquirenteComproprietario : Bool
  mesesLitigioPendenteComAdquirenteParte : Nat
  excepcionalInteressePublicoFundamentado : Bool

/-- Source: DL 280/2007 [corpo] art. 81 n.º 2 a) (vigor 1900-01-01). Ground a): value below 150 000 €. -/
def fundamento81a (f : FactosAjuste81) : Bool := decide (f.valorImovel < 15000000)

/-- Source: DL 280/2007 [corpo] art. 81 n.º 2 (vigor 1900-01-01). Direct award is admitted only in the situations a) to
j) and l): value below 150 000 €, no proposals in the negotiation, empty auction, ruin or unhealthy property with an urgent
sale and a recovery solution, public-sector buyer, public-utility buyer for its own purposes, property fund mostly held by
the seller, occupation for over 10 years by the buyer, sale to a co-owner, litigation pending over five years with the
buyer as main party, or exceptional public interest. -/
def ajusteDirectoVendaAdmitido (f : FactosAjuste81) : Bool :=
  fundamento81a f || f.semPropostasNaNegociacao || f.hastaPublicaDeserta || f.ameacaRuinaEUrgenciaESolucaoRecuperacao
    || f.adquirenteSetorPublicoOuEmpresarialEstado || f.adquirenteUtilidadePublicaParaOsSeusFins
    || f.adquirenteFundoMaioritariamenteDoVendedor || decide (120 < f.mesesOcupadoPeloAdquirente)
    || f.adquirenteComproprietario || decide (60 < f.mesesLitigioPendenteComAdquirenteParte)
    || f.excepcionalInteressePublicoFundamentado

/-- Source: DL 280/2007 [corpo] art. 81 n.º 1 e 4 (vigor 1900-01-01). Default procedure: negotiation with prior
announcement if conditions are favourable, otherwise the hasta pública (residual, n.º 4). -/
def procedimentoPorOmissao (condicoesFavoraveisANegociacao : Bool) : Procedimento :=
  if condicoesFavoraveisANegociacao then .negociacao else .hastaPublica

/-- Source: DL 280/2007 [corpo] art. 81 n.º 2 e 4 (vigor 1900-01-01). A procedure is admissible: negotiation and hasta
pública always, direct award only under n.º 2. -/
def procedimentoAdmissivel (p : Procedimento) (f : FactosAjuste81) : Bool :=
  match p with
  | .ajusteDirecto => ajusteDirectoVendaAdmitido f
  | _ => true

/-- Source: DL 280/2007 [corpo] art. 81 n.º 3 (vigor 1900-01-01). A direct award on the ground of exceptional public
interest (l) is always authorised by resolution of the Council of Ministers. -/
def exigeResolucaoConselhoMinistros (fundamentoL : Bool) : Bool := fundamentoL

theorem art81_150000_nao_basta (f : FactosAjuste81) (h : f.valorImovel = 15000000) : fundamento81a f = false := by
  simp [fundamento81a, h]

theorem art81_ajuste_so_com_fundamento (f : FactosAjuste81) (h : procedimentoAdmissivel .ajusteDirecto f = true) :
    ajusteDirectoVendaAdmitido f = true := h

/-! ## Art. 84 -/

structure Anuncio where
  publicadoEmSitioInternet : Bool
  prazoPropostasDias : Nat
  fixaPrecoReferencia : Bool
  precoEMateriaDeNegociacao : Bool
  fixaCriteriosAdjudicacao : Bool

/-- Source: DL 280/2007 [corpo] art. 84 n.º 2 e 3 (vigor 1900-01-01). The announcement of a hasta pública or of a
negotiation with prior announcement is on a public website, gives at least 20 days for proposals, and fixes the
reference price (unless the price is itself negotiable under art. 96) and the adjudication criteria. -/
def anuncioConforme (a : Anuncio) : Bool :=
  a.publicadoEmSitioInternet && decide (20 ≤ a.prazoPropostasDias)
    && (a.fixaPrecoReferencia || a.precoEMateriaDeNegociacao) && a.fixaCriteriosAdjudicacao

theorem art84_prazo_19_nao (a : Anuncio) (h : a.prazoPropostasDias = 19) : anuncioConforme a = false := by
  simp [anuncioConforme, h]

/-! ## Art. 85 -/

/-- Source: DL 280/2007 [corpo] art. 85 n.º 1 e 2 (vigor 2014-01-01). Payment of the price is in cash; instalments may be
admitted, in a payment plan (period and periodicity) not exceeding 15 years (180 months). -/
def planoPrestacoesValido (prestacoesAdmitidas : Bool) (duracaoMeses periodicidadeMeses : Nat) : Bool :=
  prestacoesAdmitidas && decide (duracaoMeses ≤ 180) && decide (0 < periodicidadeMeses)

/-- Source: DL 280/2007 [corpo] art. 85 n.º 1 (vigor 2014-01-01). Instalments include interest on the outstanding
capital at the annual rate in force for the deferral of debts to the State (parameter, milli-percent); the interest of
one period of `periodosPorAno` per year, in units of 10⁻⁵ cent. -/
def jurosDaPrestacao (capitalEmDivida : Int) (taxaAnual : Rate) (periodosPorAno : Nat) : Int :=
  Law.scaled capitalEmDivida taxaAnual / (periodosPorAno : Int)

theorem art85_15_anos_e_o_limite :
    planoPrestacoesValido true 180 1 = true ∧ planoPrestacoesValido true 181 1 = false := by decide

/-! ## Art. 89 -/

inductive Entrega
  | pessoal
  | correioRegistado
  | outra
  deriving DecidableEq, Repr

structure Proposta where
  valor : Int
  cheque : Int
  chequeAOrdemDoIGCP : Bool
  sobrescritoFechadoIdentificaProponenteEImovel : Bool
  segundoSobrescritoAoPresidenteDaComissao : Bool
  entrega : Entrega

/-- Source: DL 280/2007 [corpo] art. 89 n.º 1 e 2 (vigor 2012-01-01). A proposal offers a value above the base bid, with a
cheque to the order of the IGCP for the percentage of the proposal fixed in the announcement, which is at least 5 %
(`pct` in milli-percent). -/
def chequeConforme (pct : Rate) (p : Proposta) : Bool :=
  decide (5000 ≤ pct) && decide (p.cheque * 100000 = p.valor * pct) && p.chequeAOrdemDoIGCP

/-- Source: DL 280/2007 [corpo] art. 89 n.º 1, 3 e 4 (vigor 2012-01-01). Valid proposal: value strictly above the base
bid; cheque; double sealed envelope as described; delivery in person or by registered post. -/
def propostaValida (base : Int) (pct : Rate) (p : Proposta) : Bool :=
  decide (base < p.valor) && chequeConforme pct p && p.sobrescritoFechadoIdentificaProponenteEImovel
    && p.segundoSobrescritoAoPresidenteDaComissao && (p.entrega != .outra)

theorem art89_cheque_minimo (base : Int) (hb0 : 0 ≤ base) (pct : Rate) (p : Proposta) (h : propostaValida base pct p = true) :
    5 * p.valor ≤ 100 * p.cheque := by
  simp only [propostaValida, chequeConforme, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨hb, ⟨⟨h5, he⟩, _⟩⟩, _⟩, _⟩, _⟩ := h
  have h1 : p.valor * 5000 ≤ p.valor * pct := Int.mul_le_mul_of_nonneg_left h5 (by omega)
  omega

/-! ## Art. 91 -/

/-- Source: DL 280/2007 [corpo] art. 91 n.º 1 (vigor 1900-01-01). Bidding starts from the highest valid proposal or, if
there is none, from the announced base bid. -/
def valorInicialLicitacao (base : Int) (propostasValidas : List Int) : Int :=
  match propostasValidas with
  | [] => base
  | p :: ps => ps.foldl max p

/-- Source: DL 280/2007 [corpo] art. 91 n.º 2 (vigor 1900-01-01). The minimum raise fixed by the commission is at least
1 % of the base bid. -/
def lancoMinimoAdmitido (base lancoMinimo : Int) : Bool := decide (base ≤ 100 * lancoMinimo)

/-- Source: DL 280/2007 [corpo] art. 91 n.º 3 (vigor 1900-01-01). Bidding ends when the president has announced the
highest bid three times and it was not covered. -/
def licitacaoTermina (anunciosSemCobertura : Nat) : Bool := decide (3 ≤ anunciosSemCobertura)

/-- Source: DL 280/2007 [corpo] art. 91 n.º 4 (vigor 1900-01-01). If the proponent(s) of the highest proposal show
interest, bidding reopens between them and the last bidder (counted once if distinct from them). -/
def participantesNaReaberturaN4 (proponentesDaMaisElevada : Nat) (interessados : Bool) (ultimoLicitanteDistinto : Bool) :
    Nat :=
  if interessados then proponentesDaMaisElevada + (if ultimoLicitanteDistinto then 1 else 0) else 0

/-- Source: DL 280/2007 [corpo] art. 91 n.º 5 (vigor 1900-01-01). After the preference rights are exercised, a new
bidding between them reopens if more than one person with equal right prefers. -/
def reaberturaPorPreferencia (preferentesComIgualDireito : Nat) : Bool := decide (1 < preferentesComIgualDireito)

theorem art91_inicio_nao_abaixo_da_base (base : Int) (ps : List Int) (h : ∀ p ∈ ps, base ≤ p) :
    base ≤ valorInicialLicitacao base ps := by
  unfold valorInicialLicitacao
  split
  · exact Int.le_refl _
  · rename_i p qs
    have hp : base ≤ p := h p (by simp_all)
    have key : ∀ (l : List Int) (a : Int), base ≤ a → base ≤ l.foldl max a := by
      intro l
      induction l with
      | nil => intro a ha; exact ha
      | cons x xs ih => intro a ha; exact ih _ (by omega)
    exact key qs p hp

/-! ## Art. 92 -/

inductive Orgao
  | directorGeralTesouroFinancas
  | orgaoDirecaoDoInstituto
  deriving DecidableEq, Repr

/-- Source: DL 280/2007 [corpo] art. 92 n.º 2 e 3 (vigor 2014-01-01). The provisional adjudicatee must pay at once 5 % of
the adjudication value (or the higher amount fixed in the announcement); a cheque delivered with a proposal under art. 89
counts towards it, so only the difference is due. The test is on `jaPago + cheque`. -/
def pagamentoImediatoSuficiente (valorAdjudicacao : Int) (montanteAnunciado : Option Int) (cheque jaPago : Int) : Bool :=
  decide (5 * valorAdjudicacao ≤ 100 * (jaPago + cheque)) && decide ((montanteAnunciado.getD 0) ≤ jaPago + cheque)

/-- Source: DL 280/2007 [corpo] art. 92 n.º 2 (vigor 2014-01-01). The person to be designated by the provisional
adjudicatee must be identified within five days. -/
def designacaoAtempada (adjudicacaoProvisoria identificacao : Date) : Bool :=
  decide (identificacao ≤ adjudicacaoProvisoria.addDays 5)

/-- Source: DL 280/2007 [corpo] art. 92 n.º 5 (vigor 2014-01-01). The definitive adjudication (or refusal) belongs to the
DGTF director-general for State property and to the instituto's direction organ for its own. -/
def orgaoAdjudicacaoDefinitiva (imovelDoEstado : Bool) : Orgao :=
  if imovelDoEstado then .directorGeralTesouroFinancas else .orgaoDirecaoDoInstituto

/-- Source: DL 280/2007 [corpo] art. 92 n.º 5 (vigor 2014-01-01). The interested party is notified within 30 days of the
provisional adjudication. -/
def notificacaoDecisaoAtempada (adjudicacaoProvisoria notificacao : Date) : Bool :=
  decide (notificacao ≤ adjudicacaoProvisoria.addDays 30)

theorem art92_sem_pagamento_adicional (valor : Int) (hv : 0 ≤ valor) (pct : Rate) (hp : 5000 ≤ pct)
    (cheque : Int) (hc : cheque * 100000 = valor * pct) :
    pagamentoImediatoSuficiente valor none cheque 0 = true := by
  have h1 : valor * 5000 ≤ valor * pct := Int.mul_le_mul_of_nonneg_left hp hv
  simp only [pagamentoImediatoSuficiente, Bool.and_eq_true, decide_eq_true_eq, Option.getD_none]
  omega

/-! ## Art. 93 -/

/-- Source: DL 280/2007 [corpo] art. 93 (vigor 1900-01-01). The provisional adjudicatee (or the third party for whom
he contracted) must prove regular tax and contribution status within 10 days of the provisional adjudication; the period
may be extended, for a duly justified reason, by the director-general (State) or the instituto's direction organ. -/
def ultimoDiaIdoneidade (adjudicacaoProvisoria : Date) (prorrogacaoDias : Nat) (prorrogacaoJustificadaEConcedida : Bool) :
    Date :=
  adjudicacaoProvisoria.addDays (10 + if prorrogacaoJustificadaEConcedida then prorrogacaoDias else 0)

/-! ## Art. 94 -/

/-- Source: DL 280/2007 [corpo] art. 94 n.º 1 (vigor 2014-01-01). Cash payment: the remainder is paid within 30 days of
the notification of the definitive adjudication. -/
def ultimoDiaPagamentoAPronto (notificacaoDefinitiva : Date) : Date := notificacaoDefinitiva.addDays 30

/-- A payment due on `vencimento` is in default if made late, or not made and the date has passed. -/
def emIncumprimento (vencimento : Date) (pagouEm : Option Date) (hoje : Date) : Bool :=
  match pagouEm with
  | some d => decide (vencimento < d)
  | none => decide (vencimento < hoje)

/-- Source: DL 280/2007 [corpo] art. 94 n.º 2 e 3 (vigor 2014-01-01). Instalment payment: each instalment is due as fixed
in the payment plan (art. 85 n.º 2). -/
def incumprimentoDoPlano (plano : List (Date × Option Date)) (hoje : Date) : Bool :=
  plano.any (fun p => emIncumprimento p.1 p.2 hoje)

/-- Source: DL 280/2007 [corpo] art. 94 n.º 3 (vigor 2014-01-01). Default of the adjudicatee (cash or instalments) means
loss of all rights acquired over the property and of the sums already paid, in full. -/
def perdaDeDireitosEImportancias (incumpriu : Bool) : Bool := incumpriu

theorem art94_prazo_maximo (prov notif : Date) (h : notificacaoDecisaoAtempada prov notif = true) :
    ultimoDiaPagamentoAPronto notif = notif.addDays 30 ∧ notif ≤ prov.addDays 30 := by
  refine ⟨rfl, ?_⟩
  simpa [notificacaoDecisaoAtempada] using h

/-! ## Art. 102 -/

/-- Source: DL 280/2007 [corpo] art. 102 n.º 1 (vigor 1900-01-01). The competitors whose proposals were admitted are
notified at least five days before the negotiation session. -/
def convocatoriaAtempada (notificacao sessao : Date) : Bool := decide (notificacao.addDays 5 ≤ sessao)

/-- Source: DL 280/2007 [corpo] art. 102 n.º 3 (vigor 1900-01-01). The conditions are freely negotiable, but the result may
not be globally less favourable to the contracting entity than the initial proposals. -/
def resultadoDaNegociacaoAdmitido (globalmenteMenosFavoravel : Bool) : Bool := !globalmenteMenosFavoravel

/-- Source: DL 280/2007 [corpo] art. 102 n.º 4 e 5 (vigor 1900-01-01). Minutes of each session identify the competitors
and the final result, and are signed by the commission members and the competitors. -/
def ataConforme (identificaConcorrentes registaResultado assinadaPelaComissao assinadaPelosConcorrentes : Bool) : Bool :=
  identificaConcorrentes && registaResultado && assinadaPelaComissao && assinadaPelosConcorrentes

/-! ## Art. 103 -/

/-- Source: DL 280/2007 [corpo] art. 103 n.º 3 (vigor 2014-01-01). The commission's final report goes to the finance
minister for adjudication only after the written prior hearing of the competitors. -/
def relatorioFinalSubmetivel (audienciaPreviaEscritaRealizada : Bool) : Bool := audienciaPreviaEscritaRealizada

/-- Source: DL 280/2007 [corpo] art. 103 n.º 4 (vigor 2014-01-01). The finance minister's adjudication decision is notified
to all competitors within 10 days. -/
def decisaoNotificadaATodosAtempada (decisao : Date) (notificacoes : List Date) : Bool :=
  notificacoes.all (fun n => decide (n ≤ decisao.addDays 10))

theorem art103_uma_tardia_basta (d n : Date) (ns : List Date) (h : ¬ n ≤ d.addDays 10) :
    decisaoNotificadaATodosAtempada d (n :: ns) = false := by
  simp [decisaoNotificadaATodosAtempada, h]

/-! ## Art. 107 -/

/-- Source: DL 280/2007 [corpo] art. 107 n.º 1 (vigor 1900-01-01). An exchange requires both: special interest of the
State or instituto in the properties acquired, and an appraised (or declared, for future goods) value of those not
exceeding by 50 % the value of those given. -/
def permutaAdmitida (interesseEspecial : Bool) (valorAAdquirir valorDado : Int) : Bool :=
  interesseEspecial && decide (100 * valorAAdquirir ≤ 150 * valorDado)

/-- Source: DL 280/2007 [corpo] art. 107 n.º 2 (vigor 1900-01-01). Property assigned to public-interest purposes may be
exchanged provided the pursuit of such purposes remains assured. -/
def permutaDeImovelAfetoAdmitida (afetoAFinsDeInteressePublico continuidadeAssegurada : Bool) : Bool :=
  !afetoAFinsDeInteressePublico || continuidadeAssegurada

theorem art107_igual_valor_passa (v : Int) (hv : 0 ≤ v) : permutaAdmitida true v v = true := by
  simp [permutaAdmitida]
  omega

theorem art107_sem_valor_dado (v : Int) (hv : 0 < v) (b : Bool) : permutaAdmitida b v 0 = false := by
  cases b <;> simp [permutaAdmitida] <;> omega

/-! ## Art. 109 -/

/-- Source: DL 280/2007 [corpo] art. 109 n.º 1 (vigor 1900-01-01). The DGTF may set up a pool of expert appraisers,
observing the public procurement rules for the acquisition of services. -/
def bolsaPeritosConstituivel (observaContratacaoPublica : Bool) : Bool := observaContratacaoPublica

/-- Source: DL 280/2007 [corpo] art. 109 n.º 2 (vigor 1900-01-01). The pool must be updated at intervals of at most three
years. -/
def atualizacaoAtempada (ultimaAtualizacao proximaAtualizacao : Date) : Bool :=
  decide (proximaAtualizacao ≤ Law.Prazos.addMonths ultimaAtualizacao 36)

theorem art109_tres_anos :
    atualizacaoAtempada ⟨2024, 5, 31⟩ ⟨2027, 5, 31⟩ = true ∧ atualizacaoAtempada ⟨2024, 5, 31⟩ ⟨2027, 6, 1⟩ = false := by
  decide

end Law.Acts.DL_280_2007.P001
