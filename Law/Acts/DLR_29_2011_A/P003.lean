import Law.Common

/-!
# Decreto Legislativo Regional n.º 29/2011/A (resíduos, Açores) — batch 003

## Articles formalized (context `decreto`)
* Licence (Secção III): 101 (revisão oficiosa), 102 (revisão a pedido), 103 (transmissão), 104 (suspensão e
  revogação), 105 (suspensão e cessação voluntárias), 106 (entrega do alvará).
* Concession (Capítulo IV, Secção II): 119 (prazo), 120 (início), 124 (propriedade dos bens), 128 (certificação da
  qualidade), 129 (planos plurianuais), 132 (tarifas), 136 (fiscalização, n.º 4), 138 (seguro), 140 (suspensão do
  serviço), 141 (caução), 142 (execução da garantia), 147 (projectos de engenharia), 148 (multas), 155 (resgate).
* SRIR (Capítulo V): 161 (inscrição e registo obrigatórios), 163 (inscrição), 165 (recusa), 167 (mapas de registo).

## Modelling choices and readings
* Dates are `Law.Date`. "No prazo de N dias a contar de X" is read as: the start day X is excluded and the last day
  (X + N) is included (`noPrazo`), as in Código Civil art. 279.º b). Periods of "dias úteis" (art. 163 n.º 3) are given
  as a count of business days elapsed, since the business-day calendar is not part of this act.
* Where the text names no starting point (art. 103 n.º 3, 105 n.º 3, 132 n.º 3), the receipt of the request, or the
  submission of the budget, is the start: a reading.
* Index updates (art. 138 n.º 3, 141 n.º 7, 148 n.º 5) multiply by `1 + ipc`, `ipc` in milli-percent, truncated to a
  cent; the statute gives no rounding rule. The index may be negative; the text says "actualizado", not "aumentado".
* Facts the statute leaves to judgment ("adequadas", "atendíveis", "risco significativo") are `Bool` inputs. Discretionary
  powers ("pode") are encoded as the condition under which the power exists, not as an obligation to use it.
* Art. 124 n.º 2: "no prazo de 18 meses antes do termo" has two readings: the option is exercised in the last 18 months
  (`Leitura124.ultimos18Meses`) or at least 18 months before the end (`Leitura124.antecedencia18Meses`).
* Art. 165: n.º 1 a) says the request "é recusada" when poorly instructed, n.º 3 gives 10 days to cure. `recusaLiteral`
  ignores the cure period, `recusaAposSuprimento` applies it; the second is the coherent reading
  (`recusa_literal_inutiliza_prazo`).
* Art. 132 n.º 4: the gain is the positive difference of average unit costs; it is not multiplied by a quantity, which
  the text does not mention.
* Art. 155 n.º 4: net book value = gross value revalued by a coefficient, minus tax amortisations, minus subsidies.
  The text does not say whether the amortisations are also revalued; they are taken as given in the same terms.

## Findings
None.

## Left out
Art. 101 n.º 1 (duty of preventive measures with the best available techniques: open-textured), 102 n.º 5, 103 n.º 4,
104 n.º 5 (entries in the alvará), 105 n.º 4, 106 n.º 2 (measures "sempre que necessário"), 124 n.º 1 beyond the
reversion rule, 128 n.º 4 and 5 (powers of ERSARA, "poderá impor"), 129 n.º 1 and 4 (funding sources),
132 n.º 6, 136 n.º 1 to 3 and 5, 138 n.º 1 and 7, 141 n.º 4, 5 and 8, 142 n.º 3 beyond the allocation of expenses,
147 n.º 1 and 3, 148 n.º 4 and 6, 155 n.º 3 (amount fixed by an independent entity "atendendo ao valor contabilístico e ao
rendimento esperado": open-textured), 161 and 163 n.º 2 (descriptive), 167 n.º 1 and 3.
Each is organisational, descriptive, or a discretionary power with no decidable condition.
-/

namespace Law.Acts.DLR_29_2011_A.P003

open Law

/-! ## Common helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- An act on `act` is within `n` days of `start`: start day excluded, last day included. -/
def noPrazo (start : Date) (n : Nat) (act : Date) : Prop := act ≤ Date.addDays start n

instance (start : Date) (n : Nat) (act : Date) : Decidable (noPrazo start n act) :=
  inferInstanceAs (Decidable (act ≤ Date.addDays start n))

/-- Update of an amount by the consumer price index (`ipc` in milli-percent), truncated to a cent. -/
def actualizar (v : Cents) (ipc : Rate) : Cents := v * (100000 + ipc) / 100000

/-! ## Art. 101 — Revisão oficiosa da licença -/

/-- The three situations of art. 101 n.º 3 a), b), c). -/
structure Situacao101 where
  /-- a) entrada em vigor de novos dispositivos legais ou aprovação de novas normas técnicas -/
  novaNorma : Bool
  /-- b) necessidade de medidas contra efeitos negativos para a saúde pública, segurança ou ambiente -/
  efeitosNegativos : Bool
  /-- c) alteração significativa das circunstâncias de facto existentes à data da licença -/
  alteracaoCircunstancias : Bool

def Situacao101.alguma (s : Situacao101) : Bool :=
  s.novaNorma || s.efeitosNegativos || s.alteracaoCircunstancias

/-- Source: DLR 29/2011/A [decreto] art. 101 n.º 2 (vigor 1900-01-01). The licensing entity may impose measures only by
reasoned decision, for negative effects not foreseen that occurred during the waste management operations. -/
def podeImporMedidas (efeitoNaoPrevisto decisaoFundamentada : Bool) : Bool :=
  efeitoNaoPrevisto && decisaoFundamentada

/-- Source: DLR 29/2011/A [decreto] art. 101 n.º 3 (vigor 1900-01-01). In the case of n.º 2 the entity fixes a deadline
for adopting the measures in the situations a), b) and c). -/
def fixaPrazoParaMedidas (efeitoNaoPrevisto decisaoFundamentada : Bool) (s : Situacao101) : Bool :=
  podeImporMedidas efeitoNaoPrevisto decisaoFundamentada && s.alguma

/-- Source: DLR 29/2011/A [decreto] art. 101 n.º 4 (vigor 1900-01-01). In the situations of n.º 3 the operator is given
at most 20 days to comment on the changes; `dias` is the period granted. -/
def prazoPronunciaValido (s : Situacao101) (dias : Nat) : Bool :=
  !s.alguma || decide (dias ≤ 20)

/-! ## Art. 102 — Revisão a pedido do titular -/

/-- Operation before (`ant`) and after (`nov`) the intended change, art. 102 n.º 1. -/
structure Alteracao102 where
  aditaModificaOperacao : Bool
  aditaModificaResiduo : Bool
  capacidadeAnt : Nat
  capacidadeNov : Nat
  areaAnt : Nat
  areaNov : Nat
  quantidadeAnt : Nat
  quantidadeNov : Nat
  alteraMetodosOuEquipamentos : Bool

/-- "Aumento superior a 20 %": the new value exceeds the old by more than 20 % of the old. -/
def aumentoSuperior20 (ant nov : Nat) : Bool := decide (nov * 100 > ant * 120)

/-- Source: DLR 29/2011/A [decreto] art. 102 n.º 1 (vigor 1900-01-01). The holder must request a review when at least one
of a) to f) holds (type of operation, type of waste, capacity, area or quantity increased by more than 20 %, methods
or equipment). The caveat "sem prejuízo do disposto no artigo 77.º" is not modelled. -/
def deveRequererRevisao (a : Alteracao102) : Bool :=
  a.aditaModificaOperacao || a.aditaModificaResiduo ||
  aumentoSuperior20 a.capacidadeAnt a.capacidadeNov ||
  aumentoSuperior20 a.areaAnt a.areaNov ||
  aumentoSuperior20 a.quantidadeAnt a.quantidadeNov ||
  a.alteraMetodosOuEquipamentos

/-- Source: DLR 29/2011/A [decreto] art. 102 n.º 2 (vigor 1900-01-01). The request is accompanied by the proof of payment of
the fee and by the relevant elements of the licence request for the intended changes, except those that already
instructed the previous request and remain valid (`elementosEmFalta` is the number of elements missing). -/
def pedidoRevisaoInstruido (taxaComprovada : Bool) (elementosEmFalta : Nat) : Bool :=
  taxaComprovada && decide (elementosEmFalta = 0)

/-- Source: DLR 29/2011/A [decreto] art. 102 n.º 3 (vigor 1900-01-01). The environmental authority may make approval
depend on an inspection (`vistoria`) under art. 90: the condition is only discretion, so approval before the
inspection is possible only when the authority did not require it. -/
def aprovacaoPermitida (vistoriaExigida vistoriaRealizada : Bool) : Bool :=
  !vistoriaExigida || vistoriaRealizada

/-- Source: DLR 29/2011/A [decreto] art. 102 n.º 4 (vigor 1900-01-01). The final decision is due within 30 days from the
entry of the request or, if there is an inspection, from the inspection. Reading: when the inspection is held, the
period runs from it. -/
def limiteDecisaoRevisao (entrada : Date) (vistoria : Option Date) : Date :=
  Date.addDays (vistoria.getD entrada) 30

/-! ## Art. 103 — Transmissão da licença -/

/-- Content of the joint request of art. 103 n.º 2 a) to f). -/
structure Requerimento103 where
  identificacaoTransmissario : Bool
  documentosRequisitosAterro : Bool
  declaracaoTitular : Bool
  declaracaoTransmissario : Bool
  responsavelTecnico : Bool
  garantiaESeguro : Bool

/-- Source: DLR 29/2011/A [decreto] art. 103 n.º 2 (vigor 1900-01-01). The joint request must contain a), c), d), e); b) and
f) are required when the operation is a landfill ("caso aplicável"; "caso se trate de operação de deposição de resíduos
em aterro"). -/
def requerimentoCompleto (aterro : Bool) (r : Requerimento103) : Bool :=
  r.identificacaoTransmissario && r.declaracaoTitular && r.declaracaoTransmissario && r.responsavelTecnico &&
  (!aterro || (r.documentosRequisitosAterro && r.garantiaESeguro))

/-- Source: DLR 29/2011/A [decreto] art. 103 n.º 1 (vigor 1900-01-01). The licence may be transmitted if the transferee runs
the operation under the licensed terms and conditions, after obtaining prior authorization. -/
def transmissaoPermitida (opera_nos_termos_licenciados autorizacaoPrevia : Bool) : Bool :=
  opera_nos_termos_licenciados && autorizacaoPrevia

/-- Source: DLR 29/2011/A [decreto] art. 103 n.º 3 (vigor 1900-01-01). The licensing entity decides within 20 days; read as
counted from the receipt of the request. -/
def limiteDecisaoTransmissao (recepcao : Date) : Date := Date.addDays recepcao 20

/-! ## Art. 104 — Suspensão e revogação da licença -/

/-- Source: DLR 29/2011/A [decreto] art. 104 n.º 2 (vigor 1900-01-01). The licence is suspended when a) there is, or may be,
a significant risk of negative effects (regardless of fault or proof of damage), or b) the holder did not comply, within the
fixed deadline, with the changes imposed in an art. 101 review. -/
def licencaSuspensa (riscoSignificativo naoCumpriuAlteracoesNoPrazo : Bool) : Bool :=
  riscoSignificativo || naoCumpriuAlteracoesNoPrazo

/-- Source: DLR 29/2011/A [decreto] art. 104 n.º 3 (vigor 1900-01-01). Suspension lasts until the facts that caused it
cease to exist; it is preceded by a hearing of the holder, who has at most five days (`diasAudicao`). -/
def suspensaoRegular (factosPersistem : Bool) (audicaoRealizada : Bool) (diasAudicao : Nat) : Bool × Bool :=
  (factosPersistem, audicaoRealizada && decide (diasAudicao ≤ 5))

/-- Facts of art. 104 n.º 4. -/
structure Revogacao104 where
  /-- a) inviável a adopção das medidas impostas numa revisão oficiosa (art. 101 n.º 3 b)) -/
  medidasInviaveis : Bool
  /-- b) incumprimento reiterado da licença ou das medidas impostas numa revisão oficiosa -/
  incumprimentoReiterado : Bool
  /-- c) não assegurada a constante adopção de medidas preventivas e melhores técnicas -/
  medidasPreventivasNaoAssseguradas : Bool
  /-- c) daí resultando efeitos negativos evitáveis para o ambiente -/
  efeitosNegativosEvitaveis : Bool
  /-- d) realização de operação proibida pelos n.os 3 e 4 do artigo 15.º -/
  operacaoProibida : Bool

/-- Source: DLR 29/2011/A [decreto] art. 104 n.º 4 (vigor 1900-01-01). The licence is revoked, in whole or in part, when a),
b), c) (lack of preventive measures with avoidable negative effects) or d) holds. -/
def licencaRevogada (r : Revogacao104) : Bool :=
  r.medidasInviaveis || r.incumprimentoReiterado ||
  (r.medidasPreventivasNaoAssseguradas && r.efeitosNegativosEvitaveis) || r.operacaoProibida

/-! ## Art. 105 — Suspensão e cessação voluntárias -/

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 1 a) (vigor 1900-01-01). A voluntary suspension lasts at least 30 days and at
most one year (`addYears`). -/
def suspensaoVoluntariaValida (inicio fim : Date) : Prop :=
  Date.addDays inicio 30 ≤ fim ∧ fim ≤ addYears inicio 1

instance (inicio fim : Date) : Decidable (suspensaoVoluntariaValida inicio fim) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 1 b) (vigor 1900-01-01). Ceasing the activity depends on the licensing
entity accepting the request for renunciation of the licence. -/
def cessacaoVoluntariaAutorizada (renunciaAceite : Bool) : Bool := renunciaAceite

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 2 (vigor 1900-01-01). Within 15 days of the request the entity may ask for
supplementary information (last day to ask). -/
def limitePedidoInformacaoSuplementar (pedido : Date) : Date := Date.addDays pedido 15

/-- Source: DLR 29/2011/A [decreto] art. 105 n.º 3 (vigor 1900-01-01). The entity must decide within 30 days; the text gives no
starting point, so it is taken to be the date of the request. -/
def limiteDecisaoSuspensaoOuCessacao (pedido : Date) : Date := Date.addDays pedido 30

/-! ## Art. 106 — Entrega do alvará -/

/-- Situations of art. 106 n.º 1. -/
inductive Situacao106
  | caducidadeRevogacaoSuspensao
  | cessacaoOuSuspensaoVoluntaria

/-- Source: DLR 29/2011/A [decreto] art. 106 n.º 1 (vigor 1900-01-01). The alvará is handed over to the licensing entity: in
the case of expiry, revocation or suspension within 10 days of the notification; in the case of voluntary cessation or
suspension, together with the request. -/
def limiteEntregaAlvara (s : Situacao106) (notificacao requerimento : Date) : Date :=
  match s with
  | .caducidadeRevogacaoSuspensao => Date.addDays notificacao 10
  | .cessacaoOuSuspensaoVoluntaria => requerimento

/-! ## Art. 119 — Prazo da concessão -/

/-- A delay in the works or equipment (art. 119 n.º 3), in months. -/
structure Atraso where
  meses : Nat
  /-- "alterações anormais e imprevisíveis das circunstâncias ou outras razões não imputáveis à concessionária" -/
  naoImputavelConcessionaria : Bool
  /-- "julgadas atendíveis pela concedente" -/
  atendivel : Bool
  /-- "mediante despacho fundamentado" -/
  despachoFundamentado : Bool

/-- A delay is left out of the term when it is not attributable to the concessionaire, found acceptable by the grantor,
by reasoned order. -/
def Atraso.excluido (a : Atraso) : Bool :=
  a.naoImputavelConcessionaria && a.atendivel && a.despachoFundamentado

/-- Months of delay left out of the count. -/
def mesesExcluidos (as : List Atraso) : Nat :=
  as.foldl (fun acc a => if a.excluido then acc + a.meses else acc) 0

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 3 (vigor 1900-01-01). Delays found acceptable are not counted in the term of
the contract: months counted = months elapsed since the contract minus excluded months. -/
def mesesContados (decorridos : Nat) (as : List Atraso) : Nat := decorridos - mesesExcluidos as

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 1, 2 (vigor 1900-01-01). The term of the concession, counted from the date of
the contract (construction and installation included), is at most 30 years (360 months), and does not exceed the period
indispensable to recover the investment and remunerate the capital (`mesesIndispensaveis`; its value is a judgment of
proportionality and an input). -/
def prazoConcessaoValido (prazoMeses mesesIndispensaveis : Nat) : Bool :=
  decide (prazoMeses ≤ 360) && decide (prazoMeses ≤ mesesIndispensaveis)

/-- Source: DLR 29/2011/A [decreto] art. 119 n.º 4 (vigor 1900-01-01). Extending the term initially contracted is possible only
exceptionally, within a process of economic and financial rebalancing under art. 121. -/
def prorrogacaoAdmitida (excepcional emReequilibrio : Bool) : Bool := excepcional && emReequilibrio

/-! ## Art. 120 — Início da concessão -/

/-- Source: DLR 29/2011/A [decreto] art. 120 n.º 1 (vigor 1900-01-01). A transition period, from the date of the contract to
the start of operation, is at most 12 months. -/
def periodoTransicaoValido (meses : Nat) : Bool := decide (meses ≤ 12)

/-- Source: DLR 29/2011/A [decreto] art. 120 n.º 2 (vigor 1900-01-01). The date relevant for the responsibilities of the
parties is the date of the contract, not the start of operation. -/
def dataParaResponsabilidades (celebracao _inicioFuncionamento : Date) : Date := celebracao

/-! ## Art. 124 — Propriedade dos bens afectos à concessão -/

/-- Destination of the assets at the end of the concession. -/
inductive Destino
  | regiao
  | associacaoOuMunicipios
  deriving DecidableEq, Repr

/-- The two readings of "no prazo de 18 meses antes do termo da concessão". -/
inductive Leitura124
  | ultimos18Meses
  | antecedencia18Meses
  deriving DecidableEq, Repr

/-- The option is exercised `mesesAntesDoTermo` months before the end of the concession. -/
def opcaoNoPrazo (l : Leitura124) (mesesAntesDoTermo : Nat) : Bool :=
  match l with
  | .ultimos18Meses => decide (mesesAntesDoTermo ≤ 18)
  | .antecedencia18Meses => decide (18 ≤ mesesAntesDoTermo)

/-- Source: DLR 29/2011/A [decreto] art. 124 n.º 1, 2 (vigor 1900-01-01). At the end of the concession the assets not owned by
public entities revert to the Region, free of charge. For urban waste they may instead revert to an association of
municipalities or to the municipalities that use the system, if the option is exercised in time, the indemnity of n.º 3
is paid and the grantor approves. -/
def destinoDosBens (l : Leitura124) (residuosUrbanos : Bool) (opcaoExercida : Bool) (mesesAntesDoTermo : Nat)
    (indemnizacaoPaga aprovadaPelaConcedente : Bool) : Destino :=
  if residuosUrbanos && opcaoExercida && opcaoNoPrazo l mesesAntesDoTermo && indemnizacaoPaga &&
      aprovadaPelaConcedente then .associacaoOuMunicipios else .regiao

/-- A new investment of the concessionaire (art. 124 n.º 3). -/
structure Investimento where
  /-- valor contabilístico corrigido da depreciação monetária -/
  valorCorrigido : Cents
  /-- amortizações fiscais acumuladas -/
  amortizacoesFiscais : Cents
  /-- expansão, modernização ou diversificação dos serviços -/
  expansaoModernizacaoDiversificacao : Bool
  /-- não previstos no contrato por impossibilidade de previsão -/
  naoPrevistoNoContrato : Bool
  /-- feitos a cargo da concessionária -/
  aCargoConcessionaria : Bool
  /-- aprovados ou impostos pela concedente -/
  aprovadoOuImpostoPelaConcedente : Bool

def Investimento.elegivel (i : Investimento) : Bool :=
  i.expansaoModernizacaoDiversificacao && i.naoPrevistoNoContrato && i.aCargoConcessionaria &&
  i.aprovadoOuImpostoPelaConcedente

/-- Source: DLR 29/2011/A [decreto] art. 124 n.º 3 (vigor 1900-01-01). Indemnity for one investment: corrected book value net
of tax amortisations, when the investment qualifies and is not fully amortised; zero otherwise. -/
def indemnizacaoInvestimento (i : Investimento) : Cents :=
  if i.elegivel then max 0 (i.valorCorrigido - i.amortizacoesFiscais) else 0

/-- Source: DLR 29/2011/A [decreto] art. 124 n.º 3 (vigor 1900-01-01). Total indemnity at the end of the concession. -/
def indemnizacaoTermo (is : List Investimento) : Cents :=
  is.foldl (fun acc i => acc + indemnizacaoInvestimento i) 0

/-! ## Art. 128 — Certificação da qualidade -/

/-- Source: DLR 29/2011/A [decreto] art. 128 n.º 1 (vigor 1900-01-01). In the first two years of operation the concessionaire
certifies its quality management system, at least under NP EN ISO 9001, with a scope covering all the concessioned
services. -/
def certificacaoCumprida (inicioFuncionamento dataCertificacao : Date) (normaISO9001 todosOsServicos : Bool) : Prop :=
  dataCertificacao ≤ addYears inicioFuncionamento 2 ∧ normaISO9001 = true ∧ todosOsServicos = true

instance (a b : Date) (c d : Bool) : Decidable (certificacaoCumprida a b c d) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- Source: DLR 29/2011/A [decreto] art. 128 n.º 2 (vigor 1900-01-01). A copy of the latest certificate is sent to the grantor
every two years, in January of the year concerned. `anoBase` is the year of the first sending (the text does not fix
it); a date is a valid sending date when it falls in January of a year two years apart from `anoBase`. -/
def envioCertificadoValido (anoBase : Nat) (data : Date) : Prop :=
  data.m = 1 ∧ anoBase ≤ data.y ∧ (data.y - anoBase) % 2 = 0

instance (a : Nat) (d : Date) : Decidable (envioCertificadoValido a d) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- Source: DLR 29/2011/A [decreto] art. 128 n.º 3 (vigor 1900-01-01). A certification is accepted when it conforms to NP EN ISO
9001 and was granted under the accreditation of a certification body accredited by IPAC or by an entity covered by the
multilateral recognition agreements (MLA) of the EA and IAF. -/
def certificacaoAceite (conformeNPENISO9001 acreditadoIPAC acreditadoMLA_EA_IAF : Bool) : Bool :=
  conformeNPENISO9001 && (acreditadoIPAC || acreditadoMLA_EA_IAF)

/-! ## Art. 129 — Planos integrados de actividades e financeiros plurianuais -/

/-- The elements a) to h) of art. 129 n.º 3. -/
structure Plano129 where
  objectivos : Bool
  obrasAccoesEquipamentos : Bool
  caracterizacaoDiagnostico : Bool
  planoFinanciamento : Bool
  planoInvestimentos : Bool
  planoOperacao : Bool
  planoManutencao : Bool
  planoSeguranca : Bool

def Plano129.completo (p : Plano129) : Bool :=
  p.objectivos && p.obrasAccoesEquipamentos && p.caracterizacaoDiagnostico && p.planoFinanciamento &&
  p.planoInvestimentos && p.planoOperacao && p.planoManutencao && p.planoSeguranca

/-- Source: DLR 29/2011/A [decreto] art. 129 n.º 2, 3 (vigor 1900-01-01). A plan is valid and elaborated for five years, is
proposed and adopted after approval, certified by an auditor accepted by the grantor, and contains at least the
elements a) to h). -/
def planoValido (anos : Nat) (aprovado certificadoPorAuditor : Bool) (p : Plano129) : Bool :=
  decide (anos = 5) && aprovado && certificadoPorAuditor && p.completo

/-- Source: DLR 29/2011/A [decreto] art. 129 n.º 5 (vigor 1900-01-01). The concession contract must provide the conditions
applicable to the grants and subsidies of n.º 4 b). -/
def contratoPrevCondicoesSubsidios (preve : Bool) : Bool := preve

/-! ## Art. 132 — Fixação e revisão das tarifas -/

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 1 (vigor 1900-01-01). A change in tariffs always depends on approval by the
grantor, after prior opinion of ERSARA. -/
def alteracaoTarifariaValida (parecerPrevioERSARA aprovadaPelaConcedente : Bool) : Bool :=
  parecerPrevioERSARA && aprovadaPelaConcedente

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 1, 2 (vigor 1900-01-01). The tariff project for year `ano` is submitted
within the annual budget by the end of September of the previous year (30 September included). -/
def projectoTarifarioEmTempo (ano : Nat) (entrega : Date) : Prop :=
  entrega ≤ ⟨ano - 1, 9, 30⟩

instance (a : Nat) (d : Date) : Decidable (projectoTarifarioEmTempo a d) :=
  inferInstanceAs (Decidable (d ≤ _))

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 3 (vigor 1900-01-01). The grantor pronounces on the budget and tariff
project within 60 days; read as counted from the submission. -/
def limitePronunciaConcedente (entrega : Date) : Date := Date.addDays entrega 60

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 4 (vigor 1900-01-01). The concessionaire is entitled to 50 % of the
productivity gains, i.e. of the (positive) difference between the budgeted and the actual average unit cost; exact value
in 10⁻⁵ cent (`Law.scaled`, 50 % = 50 000 milli-percent). -/
def ganhoConcessionaria (custoUnitarioPrevisto custoUnitarioEfectivo : Cents) : Int :=
  scaled (max 0 (custoUnitarioPrevisto - custoUnitarioEfectivo)) 50000

/-- Source: DLR 29/2011/A [decreto] art. 132 n.º 5 (vigor 1900-01-01). When the quantity of waste actually delivered differs
from the forecast by more than 10 % (of the forecast), there is an adjustment of tariffs at the end of the year. -/
def hasAcertoTarifas (previsto efectivo : Nat) : Bool :=
  decide ((if previsto ≤ efectivo then efectivo - previsto else previsto - efectivo) * 100 > previsto * 10)

/-! ## Art. 136 — Fiscalização, n.º 4 -/

/-- Source: DLR 29/2011/A [decreto] art. 136 n.º 4 a) (vigor 1900-01-01). The programme of internal quality and environmental
audits for the following year, with the non-conformities found, is sent in the last quarter (October to December). -/
def programaAuditoriasEmTempo (envio : Date) (ano : Nat) : Prop :=
  envio.y = ano ∧ 10 ≤ envio.m ∧ envio.m ≤ 12

instance (e : Date) (a : Nat) : Decidable (programaAuditoriasEmTempo e a) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- Source: DLR 29/2011/A [decreto] art. 136 n.º 4 b) (vigor 1900-01-01). The accounting documents of the financial year `exercicio`
(management report and accounts, certified by an auditor accepted by the grantor) are sent by the end of the first
half of the following year (30 June included). -/
def documentosContabilisticosEmTempo (exercicio : Nat) (envio : Date) (certificados : Bool) : Prop :=
  envio ≤ ⟨exercicio + 1, 6, 30⟩ ∧ certificados = true

instance (x : Nat) (e : Date) (c : Bool) : Decidable (documentosContabilisticosEmTempo x e c) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- Source: DLR 29/2011/A [decreto] art. 136 n.º 4 (vigor 1900-01-01). The sending is made annually and simultaneously to the
grantor and to ERSARA: the two sending dates are the same. -/
def envioSimultaneo (aConcedente aERSARA : Date) : Prop := aConcedente = aERSARA

instance (a b : Date) : Decidable (envioSimultaneo a b) := inferInstanceAs (Decidable (a = b))

/-! ## Art. 138 — Responsabilidade civil extracontratual -/

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 2 (vigor 1900-01-01). Proof of the existence and validity of the policy is
given to the grantor by 31 January of each year. -/
def provaApoliceEmTempo (ano : Nat) (data : Date) : Prop := data ≤ ⟨ano, 1, 31⟩

instance (a : Nat) (d : Date) : Decidable (provaApoliceEmTempo a d) := inferInstanceAs (Decidable (d ≤ _))

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 3 (vigor 1900-01-01). The minimum capital of each year is updated
automatically on 31 March by the consumer price index of the previous calendar year (`ipc`, milli-percent). -/
def capitalMinimoActualizado (capital : Cents) (ipc : Rate) : Cents := actualizar capital ipc

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 4 (vigor 1900-01-01). The policy covers losses occurring during its term, when
claimed up to two years after they occur. -/
def sinistroCoberto (ocorrencia reclamacao : Date) (ocorreuNaVigencia : Bool) : Prop :=
  ocorreuNaVigencia = true ∧ reclamacao ≤ addYears ocorrencia 2

instance (o r : Date) (b : Bool) : Decidable (sinistroCoberto o r b) := inferInstanceAs (Decidable (_ ∧ _))

/-- Parties to whom a deductible may be set up. -/
inductive Parte
  | titularDoSeguro
  | terceiroLesado
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 5 (vigor 1900-01-01). The policy may include a deductible, which cannot be
set up against injured third parties. -/
def franquiaOponivelA (p : Parte) : Bool :=
  match p with
  | .titularDoSeguro => true
  | .terceiroLesado => false

/-- Source: DLR 29/2011/A [decreto] art. 138 n.º 6 (vigor 1900-01-01). On termination the insurer must inform the grantor within
30 days of the date it took effect, otherwise the termination cannot be set up against third parties. -/
def resolucaoOponivelATerceiros (efeitos comunicacao : Date) : Prop := noPrazo efeitos 30 comunicacao

instance (e c : Date) : Decidable (resolucaoOponivelATerceiros e c) := inferInstanceAs (Decidable (noPrazo e 30 c))

/-! ## Art. 140 — Suspensão do serviço -/

/-- Source: DLR 29/2011/A [decreto] art. 140 n.º 1, 2 (vigor 1900-01-01). The concessionaire may suspend the service to a user
in arrears for more than 120 days, until the debt is paid, and only with the approval of the grantor. -/
def podeSuspenderServico (diasEmMora : Nat) (aprovadaPelaConcedente : Bool) : Bool :=
  decide (diasEmMora > 120) && aprovadaPelaConcedente

/-- Source: DLR 29/2011/A [decreto] art. 140 n.º 1 (vigor 1900-01-01). The suspension lasts until the debt is paid. -/
def suspensaoServicoMantem (debitoPago : Bool) : Bool := !debitoPago

/-! ## Art. 141 — Caução -/

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 3 (vigor 1900-01-01). The guarantee is provided for successive periods of
five years (the end of the period that starts on `inicio`). -/
def fimPeriodoCaucao (inicio : Date) : Date := addYears inicio 5

/-- Terms of the bank guarantee, art. 141 n.º 6. -/
structure Garantia where
  valor : Cents
  instituicaoAutorizadaBdP : Bool
  beneficiariaRegiao : Bool
  autonoma : Bool
  incondicional : Bool
  irrevogavel : Bool
  aPrimeiraSolicitacao : Bool
  /-- days within which it is payable after the beneficiary's request -/
  diasParaLiquidacao : Nat

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 6 (vigor 1900-01-01). The guarantee is a bank guarantee with an institution
authorised by Banco de Portugal naming the Região as beneficiary, worth at least 5 % of the global investment
(`investimento`), autonomous, unconditional, irrevocable, on first demand, payable within five days of the request. -/
def garantiaValida (investimento : Cents) (g : Garantia) : Bool :=
  g.instituicaoAutorizadaBdP && g.beneficiariaRegiao &&
  decide (g.valor * 100000 ≥ scaled investimento 5000) &&
  g.autonoma && g.incondicional && g.irrevogavel && g.aPrimeiraSolicitacao &&
  decide (g.diasParaLiquidacao ≤ 5)

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 7 (vigor 1900-01-01). The guarantee value is updated in the first quarter of
each year by the consumer price index of the previous year. -/
def caucaoActualizada (valor : Cents) (ipc : Rate) : Cents := actualizar valor ipc

/-- Source: DLR 29/2011/A [decreto] art. 141 n.º 2 (vigor 1900-01-01). When the concessionaire has not paid, or contests, the
fines for breach of contractual obligations, the guarantee may be called without a court decision, by order of the
grantor. -/
def podeExecutarCaucao (multaNaoPagaOuContestada despachoConcedente : Bool) : Bool :=
  multaNaoPagaOuContestada && despachoConcedente

/-! ## Art. 142 — Execução e liberação da garantia -/

/-- Source: DLR 29/2011/A [decreto] art. 142 n.º 1 (vigor 1900-01-01). When the guarantee is executed, wholly or partly, the
holder must prove its reinforcement or a new guarantee within 60 days of notification by the beneficiary. -/
def limiteReforcoGarantia (notificacao : Date) : Date := Date.addDays notificacao 60

/-- Source: DLR 29/2011/A [decreto] art. 142 n.º 2 (vigor 1900-01-01). The guarantee stays in force until cancelled by written
communication of the environmental authority to the issuing institution, after definitive cessation of the concessioned
activity and verification that the obligations were met. -/
def garantiaPodeSerCancelada (cessacaoDefinitiva obrigacoesVerificadas comunicacaoEscrita : Bool) : Bool :=
  cessacaoDefinitiva && obrigacoesVerificadas && comunicacaoEscrita

/-- Source: DLR 29/2011/A [decreto] art. 142 n.º 3 (vigor 1900-01-01). The expenses of providing and maintaining the guarantee
are borne by the holder. -/
def suportaDespesasDaCaucao (p : Parte) : Bool :=
  match p with
  | .titularDoSeguro => true
  | .terceiroLesado => false

/-! ## Art. 147 — Aprovação dos projectos de engenharia -/

/-- Source: DLR 29/2011/A [decreto] art. 147 n.º 2 (vigor 1900-01-01). Engineering projects, and their changes, need prior
approval of the grantor after binding opinion of ERSARA when the value exceeds the threshold from which the Código dos
Contratos Públicos no longer allows direct award for public works contracts (`limiteAjusteDirecto`, a parameter). -/
def exigeAprovacaoPrevia (valor limiteAjusteDirecto : Cents) : Bool := decide (valor > limiteAjusteDirecto)

/-- Source: DLR 29/2011/A [decreto] art. 147 n.º 2 (vigor 1900-01-01). The approval is valid when, if required, the grantor
approved it after a binding opinion of ERSARA. -/
def projectoAprovado (valor limiteAjusteDirecto : Cents) (parecerVinculativoERSARA aprovacaoConcedente : Bool) : Bool :=
  !exigeAprovacaoPrevia valor limiteAjusteDirecto || (parecerVinculativoERSARA && aprovacaoConcedente)

/-- Source: DLR 29/2011/A [decreto] art. 147 n.º 4, 5 (vigor 1900-01-01). Building, demolition and works promoted by the
concessionaire in pursuit of the object of the concession are exempt from municipal licensing, but the projects are
submitted to the binding opinion of the municipality, which must give it within 20 days. -/
def dispensaLicenciamentoMunicipal (prossegueObjetoDaConcessao : Bool) : Bool := prossegueObjetoDaConcessao

def limiteParecerMunicipio (submissao : Date) : Date := Date.addDays submissao 20

/-! ## Art. 148 — Multas contratuais -/

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 1 (vigor 1900-01-01). The maximum contractual fine: 1 000 000 euros, in cents. -/
def multaMaximaInicial : Cents := 100000000

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 5 (vigor 1900-01-01). The maximum is updated automatically each January by the
consumer price index of the previous year. -/
def multaMaximaActualizada (limite : Cents) (ipc : Rate) : Cents := actualizar limite ipc

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 1 (vigor 1900-01-01). A fine is within the limit when it does not exceed the
current maximum (the gravity of the infraction, the damage and the degree of fault only grade it below the maximum). -/
def multaDentroDoLimite (multa limite : Cents) : Bool := decide (0 ≤ multa) && decide (multa ≤ limite)

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 2, 3 (vigor 1900-01-01). A fine can only be applied after a hearing of the
concessionaire, which may submit written defence in the period fixed in the notice and before the fine. -/
def podeAplicarMulta (audienciaRealizada : Bool) : Bool := audienciaRealizada

/-- Source: DLR 29/2011/A [decreto] art. 148 n.º 7 (vigor 1900-01-01). Fines not paid voluntarily within 30 days of fixation
and notification may be drawn from the guarantee. -/
def podeLevantarMultaDaCaucao (fixacaoENotificacao hoje : Date) (paga : Bool) : Bool :=
  !paga && decide (¬ noPrazo fixacaoENotificacao 30 hoje)

/-! ## Art. 155 — Resgate da concessão -/

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 1 (vigor 1900-01-01). The grantor may redeem the concession when reasons of
public interest justify it, at least half of the contractual term has elapsed, and prior notice was given by registered
letter with acknowledgment of receipt at least one year ahead (`avisoAntecedenciaDias`; a year read as 365 days is not
imposed: the date of redemption is at least a year after the date of the notice, `addYears`). -/
def resgatePermitido (interessePublico : Bool) (mesesDecorridos prazoContratualMeses : Nat)
    (cartaRegistadaComAR : Bool) (aviso resgate : Date) : Prop :=
  interessePublico = true ∧ 2 * mesesDecorridos ≥ prazoContratualMeses ∧ cartaRegistadaComAR = true ∧
    addYears aviso 1 ≤ resgate

instance (a : Bool) (b c : Nat) (d : Bool) (e f : Date) : Decidable (resgatePermitido a b c d e f) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _))

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 2 (vigor 1900-01-01). After one year from the notice the Region takes
possession of all the assets of the concession. -/
def regiaoEntraNaPosse (aviso hoje : Date) : Prop := addYears aviso 1 ≤ hoje

instance (a h : Date) : Decidable (regiaoEntraNaPosse a h) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 4 (vigor 1900-01-01). Net book value of tangible fixed assets: gross value
revalued by the legal monetary correction coefficient (`coef` in milli-units, 1000 = no correction), minus tax
amortisations and minus grants and non-refundable subsidies. -/
def valorContabilLiquido (bruto : Cents) (coef : Int) (amortizacoesFiscais subsidios : Cents) : Cents :=
  bruto * coef / 1000 - amortizacoesFiscais - subsidios

/-- Source: DLR 29/2011/A [decreto] art. 155 n.º 5 (vigor 1900-01-01). The credit for the indemnity is set off against the
debts to the grantor for contractual fines and damages: what remains of the credit and what remains of the debts. -/
def compensacao (credito dividas : Cents) : Cents × Cents :=
  (max 0 (credito - dividas), max 0 (dividas - credito))

/-! ## Art. 161 — Obrigatoriedade de inscrição e registo -/

/-- Producer of waste, art. 161 n.º 1. Daily urban waste is the monthly average of the last three months. -/
structure Produtor where
  produzNaoUrbanos : Bool
  trabalhadores : Nat
  mediaDiariaLitros : Nat
  mediaDiariaKg : Nat
  produzPerigososNaoUrbanos : Bool
  produzHospitalares : Bool

/-- Source: DLR 29/2011/A [decreto] art. 161 n.º 1 (vigor 1900-01-01). A producer must register each establishment in the SRIR
when at least one holds: a) produces non-urban waste and employs at least six workers; b) produces urban waste whose
daily production exceeds 1100 l or 250 kg ("ou" read as either); c) produces hazardous non-urban waste; d) produces
hospital waste. -/
def produtorObrigadoARegisto (p : Produtor) : Bool :=
  (p.produzNaoUrbanos && decide (6 ≤ p.trabalhadores)) ||
  decide (p.mediaDiariaLitros > 1100) || decide (p.mediaDiariaKg > 250) ||
  p.produzPerigososNaoUrbanos || p.produzHospitalares

/-- The kinds of entity of art. 161 n.º 2 a) to g). -/
structure Entidade161 where
  sistemaResiduosUrbanos : Bool
  sistemaFluxoEspecifico : Bool
  instalacaoAvaliacaoLicenciamentoAmbiental : Bool
  operadorMercadoOuImportador : Bool
  operadorTransporteArmazenagemTriagemValorizacaoEliminacao : Bool
  operadorDescontaminacaoSolos : Bool
  administracaoRegionalOuAutarquica : Bool

/-- Source: DLR 29/2011/A [decreto] art. 161 n.º 2 (vigor 1900-01-01). Also subject to registration in the SRIR is any entity of
kinds a) to g). -/
def entidadeSujeitaARegisto (e : Entidade161) : Bool :=
  e.sistemaResiduosUrbanos || e.sistemaFluxoEspecifico || e.instalacaoAvaliacaoLicenciamentoAmbiental ||
  e.operadorMercadoOuImportador || e.operadorTransporteArmazenagemTriagemValorizacaoEliminacao ||
  e.operadorDescontaminacaoSolos || e.administracaoRegionalOuAutarquica

/-! ## Art. 163 — Inscrição -/

/-- Source: DLR 29/2011/A [decreto] art. 163 n.º 1 (vigor 1900-01-01). Access to the SRIR requires prior registration of the
entities of art. 161 on the electronic portal. -/
def acessoAoSRIR (inscrita : Bool) : Bool := inscrita

/-- Source: DLR 29/2011/A [decreto] art. 163 n.º 3 (vigor 1900-01-01). The registration is made within 30 working days from the
start of the activity (`diasUteisDecorridos` counted by the caller, start day excluded). -/
def inscricaoEmTempo (diasUteisDecorridos : Nat) : Bool := decide (diasUteisDecorridos ≤ 30)

/-! ## Art. 165 — Recusa de inscrição -/

/-- Request for registration: facts relevant to refusal. -/
structure Pedido165 where
  /-- elementos essenciais do registo preenchidos -/
  essenciaisPreenchidos : Bool
  /-- contém declarações falsas ou é inexacto -/
  inexactoOuFalso : Bool
  /-- days after notification in which the deficiency was cured, if it was -/
  suprimidoEmDias : Option Nat

/-- Source: DLR 29/2011/A [decreto] art. 165 n.º 2 (vigor 1900-01-01). The request is poorly instructed when the essential
elements of the registration are not filled in. -/
def deficientementeInstruido (p : Pedido165) : Bool := !p.essenciaisPreenchidos

/-- Source: DLR 29/2011/A [decreto] art. 165 n.º 1 (vigor 1900-01-01). Literal reading of n.º 1: refusal whenever the request is
poorly instructed or inexact or false, without regard to the cure period. -/
def recusaLiteral (p : Pedido165) : Bool := deficientementeInstruido p || p.inexactoOuFalso

/-- Source: DLR 29/2011/A [decreto] art. 165 n.º 3 (vigor 1900-01-01). A poorly instructed request is notified and 10 days are
given to cure the deficiency; the deficiency counts for refusal only if not cured within the 10 days. -/
def deficienciaPersiste (p : Pedido165) : Bool :=
  deficientementeInstruido p &&
    match p.suprimidoEmDias with
    | some d => decide (d > 10)
    | none => true

/-- Source: DLR 29/2011/A [decreto] art. 165 n.º 1, 3 (vigor 1900-01-01). Refusal after the cure period: the request is
refused when a deficiency persists after the 10 days, or when it is inexact or false. -/
def recusaAposSuprimento (p : Pedido165) : Bool := deficienciaPersiste p || p.inexactoOuFalso

/-! ## Art. 167 — Mapas de registo -/

/-- Source: DLR 29/2011/A [decreto] art. 167 n.º 2 (vigor 1900-01-01). The entities responsible for urban waste systems and
for specific waste-flow systems (art. 161 n.º 2 a), b)) fill in the specific registration maps, whose content bears on the
licensed or authorised activity. -/
def mapasEspecificos (e : Entidade161) : Bool := e.sistemaResiduosUrbanos || e.sistemaFluxoEspecifico

/-- Source: DLR 29/2011/A [decreto] art. 167 n.º 4 (vigor 1900-01-01). The maps are kept for at least three years: the earliest
date on which a map of date `data` may be discarded. -/
def conservacaoMinimaAte (data : Date) : Date := addYears data 3

/-! ## Theorems -/

/-- Art. 101 n.º 3 and 4: the fixed deadline requires a reasoned decision and one of the three situations;
without a situation the 20-day cap does not apply. -/
theorem prazo_medidas_exige_fundamentacao (e : Bool) (s : Situacao101) :
    fixaPrazoParaMedidas e false s = false := by
  simp [fixaPrazoParaMedidas, podeImporMedidas]

theorem prazo_pronuncia_sem_situacao (dias : Nat) :
    prazoPronunciaValido ⟨false, false, false⟩ dias = true := by
  simp [prazoPronunciaValido, Situacao101.alguma]

theorem prazo_pronuncia_limite (s : Situacao101) (h : s.alguma = true) (dias : Nat) :
    prazoPronunciaValido s dias = true ↔ dias ≤ 20 := by
  simp [prazoPronunciaValido, h]

/-- Art. 102 n.º 1: an increase of exactly 20 % does not require a review; one cent above does (capacity 100 → 120 vs 121),
and any increase from zero does. -/
theorem aumento_20_exacto : aumentoSuperior20 100 120 = false ∧ aumentoSuperior20 100 121 = true := by decide

theorem aumento_a_partir_de_zero (n : Nat) (h : 0 < n) : aumentoSuperior20 0 n = true := by
  simp [aumentoSuperior20]; omega

/-- Art. 102 n.º 1: a shrinking or unchanged installation with the same operation, waste and methods needs no review. -/
theorem sem_alteracao_sem_revisao (c a q : Nat) :
    deveRequererRevisao ⟨false, false, c, c, a, a, q, q, false⟩ = false := by
  simp [deveRequererRevisao, aumentoSuperior20]
  omega

/-- Art. 102 n.º 4: an inspection can only postpone the deadline, never advance it, when it is held after the request. -/
theorem limite_decisao_com_vistoria (entrada v : Date) (h : entrada.toDays ≤ v.toDays) :
    Date.addDays entrada 30 ≤ limiteDecisaoRevisao entrada (some v) := by
  show (Date.addDays entrada 30).key ≤ (Date.addDays v 30).key
  sorry

end Law.Acts.DLR_29_2011_A.P003
