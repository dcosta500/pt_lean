import Law.Common
import Law.Prazos.Counting
import Law.Trabalho.Contraordenacoes
import Law.Trabalho.Compensacao

/-!
# Código do Trabalho (Lei 7/2009, anexo): carers, information duties, mobility, covenants, part-time, comissão de serviço,
# telework, temporary agency work

## Articles formalized
101-C and 101-E (part-time and flexible hours of the worker who is a carer), 104 (adhesion contract), 107 and 108
(means and time of the information duty), 118 and 120 (functions, functional mobility), 136 and 137 (non-competition,
permanence), 144 and 145 (fixed-term contracts: communications, preference), 154 (part-time conditions), 163 and 164
(end of the comissão de serviço), 166-A, 167, 169-A, 169-B, 170, 170-A and 171 (telework), 173, 174 and 181 (temporary
agency work).

## Modelling choices and readings
* Single days are day numbers (`Date.toDays`), so that `s + n` is the last day of a period of `n` days started by an
  event on day `s`. Periods in months and years use `Law.Prazos.addMonths`, business days `Law.Prazos.addC` with the
  calendar as a parameter. Periods in days are nominal: the transfer of an end that falls on a holiday is in
  `Law.Prazos.Counting` and is not applied here.
* `coimaNNN n` gives the severity of the contra-ordenação for breaching paragraph `n` of article NNN, `none` when the
  article provides none. Amounts are in `Law.Trabalho.Contraordenacoes`.
* Facts left to judgment are named `Bool` inputs.
* 101-E n.º 2 applies artigo 57.º n.ºs 2 to 10: `pedidoAceite` encodes its three cases of deemed acceptance and
  `recusaValida` the conditions of a refusal.
* 136 n.º 4: "até ao valor decorrente da aplicação da alínea c)" is read as the level below which the deductions cannot
  bring the compensation. The words also allow "deduct at most that value"; `compensacao136_leituras` gives the exact
  cases where the two differ and `leituraTeto_abaixo` shows that the second can pay a worker dismissed unlawfully less
  than one dismissed lawfully, which is why the first is used.
* 144 n.º 3: "antecedência mínima de cinco dias úteis a contar da data do aviso prévio" is read as counted backwards
  from the notice, the only direction compatible with "antecedência".
* 163 n.º 1: the text does not say whether the two years are measured at the notice or at the end, so the reference date
  is a parameter.
* 166-A n.ºs 2 and 3: "com idade até três anos" and "até aos 8 anos" are ambiguous between "until the birthday" and
  "while that age lasts"; the reading is the parameter `ampla`.
* 170-A n.º 6 punishes the employer for breach of "este artigo", although n.º 4 imposes a duty on the worker. Whether
  the employer is at fault for that breach is outside the article.
* 173 n.º 5 (no contract was concluded) and 181 n.º 2 (no written document) lead to different employers. 181 is read as
  presupposing a contract that was concluded without the required form.

## Findings
* 154 n.º 3 b): below five hours a day the meal allowance is proportional to the *weekly* hours. If the allowance is an
  amount per day worked, the number of days is counted twice: two workers with the same short day have different
  allowances per day (`refeicao_dias_contados_duas_vezes`), and the weekly total grows with the square of the number of
  days (`refeicao_total_semanal`). If the allowance is a fixed monthly amount the effect disappears.
* 164 n.º 1 b): the right to terminate arises "Cessando a comissão de serviço", but its 30 days run from the employer's
  decision. If the decision is the notice of artigo 163.º and the notice is respected, the 30 days never outlast the
  commission, and for commissions over two years they end 30 days before it does (`janela164_esgotada`).
* 164 n.º 1 c): the indemnity of a worker admitted for the commission has no exception for the one who stays in the
  company under artigo 162.º n.º 2, so on the letter that worker has both the job and the indemnity
  (`emprego_e_indemnizacao`).
* 170-A n.º 4: access for the health and safety professionals must be both between 9 and 19 and within the working
  hours; for a teleworker whose hours fall wholly outside 9-19 there is no admissible moment (`semJanelaSST`).
* 181 n.ºs 2 and 3: a written contract that omits both the reason and the term meets the conditions of both paragraphs,
  one giving a contract without term and the other a contract of one month (`omissao_dupla`). The text states no
  priority; `regime181` gives it to n.º 2.

## Left out
118 n.º 1 first part and 169-A n.º 4 (preferences and principles with no decidable condition), 170 n.º 4 and 169-A n.º 5
except as named inputs, the portaria of 144 n.º 2, the instruments that may depart from 120 and 164.
-/

namespace Law.Acts.Lei_7_2009.P002

open Law.Prazos (addMonths addC Cal)
open Law.Trabalho.Contraordenacoes (Grav)
open Law.Trabalho.Compensacao (compCollective ind396 den)

/-! ## 101-C — part-time work of the carer -/

/-- Source: Lei 7/2009 [anexo] art. 101-C n.º 1 (vigor 1900-01-01). Part-time periods taken, in months, consecutive or
not: together they cannot exceed four years. -/
def periodosCuidadorOk (trabalhadorCuidador : Bool) (meses : List Nat) : Bool :=
  trabalhadorCuidador && decide (meses.sum ≤ 48)

/-- How the part-time work is arranged, at the worker's request (101-C n.º 2). -/
inductive Modalidade
  | diarioManha | diarioTarde | tresDiasPorSemana
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 101-C n.º 2 (vigor 1900-01-01). Weekly part-time hours, in half-minutes: the agreed
number of minutes if there is an agreement, otherwise half of the comparable full-time minutes. -/
def pntCuidador (acordoMinutos : Option Nat) (completoMinutos : Nat) : Nat :=
  match acordoMinutos with
  | some a => 2 * a
  | none => completoMinutos

/-- Source: Lei 7/2009 [anexo] art. 101-C n.º 2 (vigor 1900-01-01). Arrangement of the hours: the one agreed, otherwise
the one the worker asked for. -/
def modalidadeCuidador (acordo : Option Modalidade) (pedida : Modalidade) : Modalidade := acordo.getD pedida

/-- Source: Lei 7/2009 [anexo] art. 101-C n.º 3 (vigor 1900-01-01). Other activity during the part-time period: not
allowed if incompatible with its purpose, in particular employment or continued services outside the usual home. -/
def outraAtividadePermitida (incompativelComFinalidade : Bool) : Bool := !incompativelComFinalidade

/-- Source: Lei 7/2009 [anexo] art. 101-C n.º 4 (vigor 1900-01-01). On a given day the worker is part-time only until the
end of the period granted; afterwards full-time work resumes. -/
def emTempoParcial (inicio fimConcedido hoje : Nat) : Bool := decide (inicio ≤ hoje ∧ hoje ≤ fimConcedido)

/-- Source: Lei 7/2009 [anexo] art. 101-C n.ºs 5 and 6 (vigor 1900-01-01). Breach of any of n.ºs 1 to 5 (n.º 5: no
penalty in appraisal or career progression) is grave. -/
def coima101C (n : Nat) : Option Grav := if n ∈ [1, 2, 3, 4, 5] then some .grave else none

/-- Half the week's work `w` done in three days makes a day no longer than the full-time day exactly when the full-time
week has at most six days: `(w/2)/3 ≤ w/n`, cross-multiplied. -/
theorem tresDias_cabe (w n : Nat) (hw : 0 < w) : w * n ≤ 6 * w ↔ n ≤ 6 := by
  rw [Nat.mul_comm 6 w]
  exact Nat.mul_le_mul_left_iff hw

/-! ## 101-E — request for part-time or flexible hours -/

inductive RegimeCuidador
  | tempoParcial | horarioFlexivel
  deriving DecidableEq

/-- Contents of the request of 101-E n.º 1. Day numbers for `recebido` and `inicioPretendido`. -/
structure PedidoCuidador where
  regime : RegimeCuidador
  escrito : Bool
  recebido : Nat
  inicioPretendido : Nat
  comprovativoEstatuto : Bool
  prazoIndicadoDentroDoLimite : Bool
  /-- c) i): the maximum duration is not exhausted. -/
  declaraMaximoNaoEsgotado : Bool
  /-- c) ii): other household members with a job are not part-time at the same time, or cannot assist. -/
  declaraOutrosMembros : Bool
  indicaModalidade : Bool

/-- Source: Lei 7/2009 [anexo] art. 101-E n.º 1 (vigor 1900-01-01). Whether the request is regular: in writing, 30 days
before the start, with proof of status and the period, and for part-time also the three elements of alínea c). -/
def pedidoRegular (p : PedidoCuidador) : Bool :=
  p.escrito && decide (p.recebido + 30 ≤ p.inicioPretendido) && p.comprovativoEstatuto && p.prazoIndicadoDentroDoLimite &&
  (p.regime != .tempoParcial || (p.declaraMaximoNaoEsgotado && p.declaraOutrosMembros && p.indicaModalidade))

/-- What happened after the request, in day numbers (artigo 57.º n.ºs 2 to 8). -/
structure Procedimento where
  pedido : Nat
  /-- Day the worker received the written intention to refuse. -/
  intencaoRecusa : Option Nat
  /-- Day the file was sent to the equality body. -/
  envioEntidade : Option Nat
  /-- Day the opinion was notified, and whether it favours the employer. -/
  parecer : Option (Nat × Bool)
  /-- Day the worker was told the final decision. -/
  decisaoFinal : Option Nat
  /-- Imperative needs of the business, or indispensable worker who cannot be replaced. -/
  fundamentoAdmissivel : Bool
  decisaoJudicialReconheceMotivo : Bool

/-- Whether an event happened, no later than `limite`. -/
def ate (e : Option Nat) (limite : Nat) : Bool := e.any (· ≤ limite)

/-- Opinion issued within its 30 days, if any. -/
def parecerTempestivo (p : Procedimento) (envio : Nat) : Option (Nat × Bool) :=
  p.parecer.filter (fun x => x.1 ≤ envio + 30)

/-- Source: Lei 7/2009 [anexo] art. 101-E n.º 2 (vigor 1900-01-01), applying artigo 57.º n.º 8. The request is deemed
accepted, once the time limits have run, if the intention to refuse was not communicated within 20 days; if the file
was not sent within 5 days of the end of the worker's own 5 days; or if the decision was not given within 5 days of the
opinion or of the end of its 30 days. -/
def pedidoAceite (p : Procedimento) : Bool :=
  match p.intencaoRecusa, p.envioEntidade with
  | some i, some e =>
    !(decide (i ≤ p.pedido + 20)) || !(decide (e ≤ i + 5 + 5)) ||
      !(ate p.decisaoFinal (((parecerTempestivo p e).map (·.1)).getD (e + 30) + 5))
  | _, _ => true

/-- Source: Lei 7/2009 [anexo] art. 101-E n.º 2 (vigor 1900-01-01), applying artigo 57.º n.ºs 2, 6 and 7. A refusal
stands only if the request was not deemed accepted, has one of the two admissible grounds, and the opinion is favourable
(or was not issued in time, which counts as favourable) or a court recognised the ground. -/
def recusaValida (p : Procedimento) : Bool :=
  !pedidoAceite p && p.fundamentoAdmissivel &&
    (p.decisaoJudicialReconheceMotivo ||
      match p.envioEntidade with
      | some e => ((parecerTempestivo p e).map (·.2)).getD true
      | none => false)

/-- Source: Lei 7/2009 [anexo] art. 101-E n.ºs 3 and 4 (vigor 1900-01-01). Whether the worker returns to the previous
regime: at the end of the period, or before it if the circumstances changed and the employer agrees. -/
def regressaRegimeAnterior (fimPeriodo hoje : Nat) (circunstanciasAlteradas acordoEmpregador : Bool) : Bool :=
  decide (fimPeriodo < hoje) || (circunstanciasAlteradas && acordoEmpregador)

/-- Source: Lei 7/2009 [anexo] art. 101-E n.º 4 (vigor 1900-01-01). The worker tells the employer of a change of
circumstances within five business days. -/
def informaAlteracaoATempo (C : Cal) (alteracao informacao : Nat) : Bool :=
  decide (alteracao ≤ informacao ∧ informacao ≤ addC C.biz alteracao 5)

/-- Source: Lei 7/2009 [anexo] art. 101-E n.º 5 (vigor 1900-01-01). Only the breach of n.º 3 is punished here; breaches of
the procedure are punished by artigo 57.º n.º 10, which n.º 2 also applies. -/
def coima101E (n : Nat) : Option Grav := if n = 3 then some .grave else none

/-- A refusal against an unfavourable opinion issued in time needs a court decision. -/
theorem recusa_contra_parecer (p : Procedimento) (e d : Nat) (he : p.envioEntidade = some e)
    (hp : p.parecer = some (d, false)) (hd : d ≤ e + 30) (h : recusaValida p = true) :
    p.decisaoJudicialReconheceMotivo = true := by
  simp [recusaValida, parecerTempestivo, he, hp, Option.filter, hd] at h
  exact h.2

/-! ## 104 — adhesion to the internal regulation -/

/-- Source: Lei 7/2009 [anexo] art. 104 n.º 2 (vigor 1900-01-01). Last day to oppose the regulation: 21 days from the
start of performance, or from the disclosure of the regulation if later. -/
def limiteOposicao (inicioExecucao divulgacao : Nat) : Nat := max inicioExecucao divulgacao + 21

/-- Source: Lei 7/2009 [anexo] art. 104 n.ºs 1 and 2 (vigor 1900-01-01). Whether on day `hoje` the worker's will counts as
given by adhesion: expressly, tacitly, or by the presumption that applies when the period passed without written
opposition. `ilidida` says whether the presumption was rebutted. -/
def adesao (expressa tacita : Bool) (inicioExecucao divulgacao : Nat) (oposicaoEscrita : Option Nat)
    (ilidida : Bool) (hoje : Nat) : Bool :=
  expressa || tacita ||
    (decide (limiteOposicao inicioExecucao divulgacao < hoje) &&
      !(ate oposicaoEscrita (limiteOposicao inicioExecucao divulgacao)) && !ilidida)

/-! ## 107 — how and when the information is given -/

/-- The items of information of artigo 106.º n.º 3. -/
inductive Item106
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 107 n.º 2 (vigor 2023-05-01). The core items, alíneas a) to e), h), i), o) and q),
which one single document must contain when there are several. -/
def itemNuclear : Item106 → Bool
  | .a | .b | .c | .d | .e | .h | .i | .o | .q => true
  | _ => false

/-- Source: Lei 7/2009 [anexo] art. 107 n.º 4 (vigor 2023-05-01). Last day to communicate an item: the seventh day after
the start of performance for the core items, one month from the start for the others. -/
def limiteInformacao (inicio : Date) (x : Item106) : Nat :=
  if itemNuclear x then inicio.toDays + 7 else (addMonths inicio 1).toDays

/-- A document with information. A written employment contract or promise of contract counts as one (n.º 3). -/
structure Documento107 where
  contem : List Item106
  assinadoPeloEmpregador : Bool
  papelOuEletronico : Bool
  comunicado : Nat

/-- Source: Lei 7/2009 [anexo] art. 107 n.ºs 1 to 4 (vigor 2023-05-01). Whether the duty is fulfilled for the items due in
the case (some, such as alíneas e), n) or q), only arise for certain contracts): each is in a signed document
communicated in time on paper or electronically and, if there are several documents, one has all the core items due. -/
def deverCumprido107 (inicio : Date) (devidos : List Item106) (docs : List Documento107) : Bool :=
  devidos.all (fun x => docs.any (fun doc =>
    doc.contem.contains x && doc.assinadoPeloEmpregador && doc.papelOuEletronico &&
      decide (doc.comunicado ≤ limiteInformacao inicio x))) &&
  (decide (docs.length ≤ 1) ||
    docs.any (fun doc => (devidos.filter itemNuclear).all doc.contem.contains))

/-- Source: Lei 7/2009 [anexo] art. 107 n.ºs 5 and 6 (vigor 2023-05-01). Duties after communication: keep proof of
transmission or receipt, and give the information to public bodies that ask for it. -/
def deveresPosteriores107 (conservaProva pedidoDeEntidadePublica prestada : Bool) : Bool :=
  conservaProva && (!pedidoDeEntidadePublica || prestada)

/-- Source: Lei 7/2009 [anexo] art. 107 n.º 7 (vigor 2023-05-01). -/
def coima107 (n : Nat) : Option Grav := if n ∈ [1, 2, 4] then some .grave else none

/-! ## 108 — work abroad -/

inductive Item108
  | a | b | c | d | e | f | g
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 108 n.º 1 (vigor 2023-05-01). The duty exists for a contract governed by Portuguese law
when the work in another State lasts more than one month. `fim` is the day the work abroad ends. -/
def deverInformar108 (leiPortuguesa : Bool) (partida fim : Date) : Bool :=
  leiPortuguesa && decide (addMonths partida 1 < fim)

/-- Source: Lei 7/2009 [anexo] art. 108 n.º 1 a) to g) (vigor 2023-05-01). Which items are due: e) and g) concern postings
(destacamento), f) posting allowances and expenses when applicable. -/
def itemDevido108 (destacamento subsidiosOuDespesas : Bool) : Item108 → Bool
  | .a | .b | .c | .d => true
  | .e | .g => destacamento
  | .f => destacamento && subsidiosOuDespesas

/-- Source: Lei 7/2009 [anexo] art. 108 n.º 2 (vigor 2023-05-01). Items that may be replaced by a reference to the law, a
collective instrument or the internal regulation. -/
def substituivelPorReferencia : Item108 → Bool
  | .b | .c | .e => true
  | _ => false

/-- Source: Lei 7/2009 [anexo] art. 108 n.ºs 1 and 2 (vigor 2023-05-01). An item is properly given if in writing, no later
than the departure, and in full or by an admissible reference. -/
def itemPrestado108 (x : Item108) (escrito : Bool) (entrega partida : Nat) (porReferencia : Bool) : Bool :=
  escrito && decide (entrega ≤ partida) && (!porReferencia || substituivelPorReferencia x)

/-- Source: Lei 7/2009 [anexo] art. 108 n.º 3 (vigor 2023-05-01). -/
def coima108 (n : Nat) : Option Grav := if n ∈ [1, 2] then some .grave else none

/-! ## 118 and 120 — functions and functional mobility -/

/-- Source: Lei 7/2009 [anexo] art. 118 n.ºs 2 and 3 (vigor 1900-01-01). Whether a function is within the contracted
activity: it is the one contracted, or it is related, the worker is qualified for it and it implies no professional
devaluation. Functions in the same group or career are related, unless the collective instrument (`irct`) says
otherwise. -/
def compreendidaNaAtividade (contratada mesmoGrupoOuCarreira outraLigacaoFuncional : Bool) (irct : Option Bool)
    (qualificacaoAdequada desvalorizacao : Bool) : Bool :=
  contratada ||
    (irct.getD (mesmoGrupoOuCarreira || outraLigacaoFuncional) && qualificacaoAdequada && !desvalorizacao)

/-- Source: Lei 7/2009 [anexo] art. 118 n.º 4 (vigor 1900-01-01). Minimum hours of training per year due when accessory
functions require special qualification. -/
def horasFormacaoAcessorias (exerceAcessorias exigemEspecialQualificacao : Bool) : Nat :=
  if exerceAcessorias && exigemEspecialQualificacao then 10 else 0

/-- Source: Lei 7/2009 [anexo] art. 118 n.º 5 (vigor 1900-01-01). Only the training duty is punished. -/
def coima118 (n : Nat) : Option Grav := if n = 4 then some .grave else none

/-- An agreement widening or restricting the employer's power (120 n.º 2). -/
structure AcordoMobilidade where
  celebrado : Date
  /-- First application of the agreement, if any. -/
  aplicadoEm : Option Date
  /-- Whether its terms allow the order in question. -/
  permite : Bool

/-- Source: Lei 7/2009 [anexo] art. 120 n.º 2 (vigor 1900-01-01). The agreement lapses after two years if it was not
applied in that time. -/
def acordoVigente (a : AcordoMobilidade) (hoje : Date) : Bool :=
  decide (hoje ≤ addMonths a.celebrado 24) || a.aplicadoEm.any (fun d => decide (d ≤ addMonths a.celebrado 24))

/-- An order to perform functions outside the contracted activity. -/
structure OrdemMobilidade where
  data : Date
  interesseDaEmpresa : Bool
  modificacaoSubstancial : Bool
  acordo : Option AcordoMobilidade
  justificada : Bool
  mencionaAcordo : Bool
  /-- Expected duration stated in the order: start and end. -/
  duracaoIndicada : Option (Date × Date)

/-- The agreement that applies on the day of the order, if any. -/
def acordoAplicavel (o : OrdemMobilidade) : Option AcordoMobilidade := o.acordo.filter (acordoVigente · o.data)

/-- Source: Lei 7/2009 [anexo] art. 120 n.ºs 1 to 3 (vigor 1900-01-01). Validity of the order where no collective
instrument departs from the article (n.º 6): the power exists under n.º 1, or as widened or restricted by an agreement in
force; the order is justified, mentions the agreement when there is one, and states an expected duration of at most two
years. -/
def ordemValida (o : OrdemMobilidade) : Bool :=
  (match acordoAplicavel o with
    | some a => a.permite && o.mencionaAcordo
    | none => o.interesseDaEmpresa && !o.modificacaoSubstancial) &&
  o.justificada && o.duracaoIndicada.any (fun (i, f) => decide (f ≤ addMonths i 24))

/-- Source: Lei 7/2009 [anexo] art. 120 n.º 4 (vigor 1900-01-01). Pay during the temporary functions: never less than
before, and the pay of the functions performed if more favourable. -/
def retribuicaoMobilidade (propria inerenteAsFuncoes : Cents) : Cents := max propria inerenteAsFuncoes

/-- Source: Lei 7/2009 [anexo] art. 120 n.º 5 (vigor 1900-01-01). The category of the temporary functions is acquired only
if some provision says so. -/
def adquireCategoria (disposicaoEmContrario : Bool) : Bool := disposicaoEmContrario

/-- Source: Lei 7/2009 [anexo] art. 120 n.º 7 (vigor 1900-01-01). -/
def coima120 (n : Nat) : Option Grav := if n ∈ [1, 3, 4] then some .grave else none

/-! ## 136 — non-competition -/

/-- A clause limiting the worker's activity after the end of the contract. Dates: end of the contract and of the
limitation. -/
structure PactoNaoConcorrencia where
  cessacao : Date
  fimLimitacao : Date
  /-- a): written agreement, such as the employment contract or its revocation; a collective instrument is not one. -/
  acordoEscrito : Bool
  atividadePodeCausarPrejuizo : Bool
  /-- c): compensation during the limitation. -/
  compensacao : Nat
  /-- n.º 5: special relation of trust, or access to particularly sensitive information. -/
  confiancaOuInformacaoSensivel : Bool

/-- Source: Lei 7/2009 [anexo] art. 136 n.ºs 2 and 5 (vigor 1900-01-01). Last day a limitation may reach: two years after
the end of the contract, three in the cases of n.º 5. -/
def limiteNaoConcorrencia (p : PactoNaoConcorrencia) : Date :=
  addMonths p.cessacao (if p.confiancaOuInformacaoSensivel then 36 else 24)

/-- Source: Lei 7/2009 [anexo] art. 136 n.ºs 1, 2 and 5 (vigor 1900-01-01). A clause that may hinder the freedom to work
after the contract is null unless it meets all the conditions of n.º 2 within the maximum duration. -/
def pactoLicito (p : PactoNaoConcorrencia) : Bool :=
  p.acordoEscrito && p.atividadePodeCausarPrejuizo && decide (0 < p.compensacao) &&
    decide (p.fimLimitacao ≤ limiteNaoConcorrencia p)

/-- Source: Lei 7/2009 [anexo] art. 136 n.º 3 (vigor 1900-01-01). Compensation raised to the base pay at the end of the
contract when the dismissal was declared unlawful or the worker resolved with just cause for an unlawful act of the
employer. `acordada` is the compensation of n.º 2 c), after any equitable reduction; all amounts refer to the same
period. -/
def compensacaoElevada (acordada base : Nat) : Nat := max acordada base

/-- Source: Lei 7/2009 [anexo] art. 136 n.ºs 2 c), 3 and 4 (vigor 1900-01-01). Compensation due. In the cases of n.º 3 the
earnings from another activity started after the end of the contract are deducted from the raised amount, but not below
the compensation of n.º 2 c). -/
def compensacao136 (casoDoN3 : Bool) (acordada base outrosRendimentos : Nat) : Nat :=
  if casoDoN3 then max acordada (compensacaoElevada acordada base - outrosRendimentos) else acordada

/-- Source: Lei 7/2009 [anexo] art. 136 n.º 4 (vigor 1900-01-01). The other reading: the value of n.º 2 c) is the most that
can be deducted. -/
def compensacao136Teto (casoDoN3 : Bool) (acordada base outrosRendimentos : Nat) : Nat :=
  if casoDoN3 then compensacaoElevada acordada base - min outrosRendimentos acordada else acordada

/-- Source: Lei 7/2009 [anexo] art. 136 n.º 3 (vigor 1900-01-01). In the cases of n.º 3 the employer can invoke the
limitation only if it pays the amount due. -/
def limitacaoInvocavel (casoDoN3 : Bool) (acordada base outrosRendimentos paga : Nat) : Bool :=
  !casoDoN3 || decide (compensacao136 casoDoN3 acordada base outrosRendimentos ≤ paga)

/-- The two readings of n.º 4 agree exactly when the earnings exceed neither the agreed compensation nor the amount of the
raise, or when the raise exactly doubles the agreed compensation. -/
theorem compensacao136_leituras (c b e : Nat) :
    compensacao136 true c b e = compensacao136Teto true c b e ↔
      (e ≤ c ∧ e ≤ compensacaoElevada c b - c) ∨ compensacaoElevada c b = 2 * c := by
  simp only [compensacao136, compensacao136Teto, compensacaoElevada, if_true]; omega

/-- With a ceiling on the deduction, a worker of n.º 3 gets less than the compensation agreed for an ordinary end of the
contract exactly when the raised amount is under twice the agreed one and the earnings exceed the raise. -/
theorem leituraTeto_abaixo (c b e : Nat) :
    compensacao136Teto true c b e < compensacao136Teto false c b e ↔
      compensacaoElevada c b < 2 * c ∧ compensacaoElevada c b - c < e := by
  simp only [compensacao136Teto, compensacaoElevada, if_true, Bool.false_eq_true, if_false]; omega

/-! ## 137 — permanence -/

/-- Source: Lei 7/2009 [anexo] art. 137 n.º 1 (vigor 1900-01-01). Validity of the covenant not to denounce the contract: at
most three years, as compensation for substantial expenses on the worker's training. -/
def pactoPermanenciaValido (convencionado despesasAvultadasFormacao : Bool) (inicio fim : Date) : Bool :=
  convencionado && despesasAvultadasFormacao && decide (fim ≤ addMonths inicio 36)

/-- Source: Lei 7/2009 [anexo] art. 137 n.ºs 1 and 2 (vigor 1900-01-01). Whether the covenant still prevents the worker
from denouncing: it is valid, its period runs, and the worker has not paid the amount of the expenses. The amount is the
whole of the expenses; the article provides no reduction for the time already served. -/
def vinculadoPermanencia (valido : Bool) (fim hoje : Date) (despesas pago : Cents) : Bool :=
  valido && decide (hoje ≤ fim) && decide (pago < despesas)

/-! ## 144 and 145 — fixed-term contracts -/

/-- Source: Lei 7/2009 [anexo] art. 144 n.º 1 (vigor 2023-05-01). Communication of the conclusion (with its reason) or of
the end of a fixed-term contract to the works council and to the worker's trade union: within five business days. -/
def comunicacaoTermoATempo (C : Cal) (facto comunicacao : Nat) : Bool :=
  decide (comunicacao ≤ addC C.biz facto 5)

/-- Source: Lei 7/2009 [anexo] art. 144 n.ºs 1 and 4 (vigor 2023-05-01). Content of the employer's duties: the communication
of the conclusion states the reason, and permanent vacancies are posted. -/
def conteudo144Ok (indicaMotivo haPostosPermanentesDisponiveis afixados : Bool) : Bool :=
  indicaMotivo && (!haPostosPermanentesDisponiveis || afixados)

/-- Source: Lei 7/2009 [anexo] art. 144 n.º 3 (vigor 2023-05-01). Protected workers whose non-renewal must be explained to
the equality body. -/
def naoRenovacaoProtegida (gravidaPuerperaOuLactante emLicencaParental cuidador : Bool) : Bool :=
  gravidaPuerperaOuLactante || emLicencaParental || cuidador

/-- Source: Lei 7/2009 [anexo] art. 144 n.º 3 (vigor 2023-05-01). The reason must reach the equality body at least five
business days before the day of the notice of non-renewal. -/
def motivoNaoRenovacaoATempo (C : Cal) (comunicacao avisoPrevio : Nat) : Bool :=
  decide (addC C.biz comunicacao 5 ≤ avisoPrevio)

/-- Source: Lei 7/2009 [anexo] art. 144 n.º 5 (vigor 2023-05-01). -/
def coima144 (n : Nat) : Option Grav :=
  if n ∈ [1, 2, 4] then some .leve else if n = 3 then some .grave else none

/-- Source: Lei 7/2009 [anexo] art. 145 n.º 1 (vigor 1900-01-01). Whether the former fixed-term worker has preference in a
contract without term: external recruitment up to 30 days after the end of the contract, for identical functions, in
equal conditions. -/
def temPreferencia (cessacao recrutamento : Nat)
    (recrutamentoExterno funcoesIdenticas igualdadeDeCondicoes : Bool) : Bool :=
  decide (cessacao ≤ recrutamento ∧ recrutamento ≤ cessacao + 30) && recrutamentoExterno && funcoesIdenticas &&
    igualdadeDeCondicoes

/-- Source: Lei 7/2009 [anexo] art. 145 n.ºs 2 and 3 (vigor 1900-01-01). Indemnity for breach of the preference: three months
of base pay. The worker has to allege the breach; the employer has to prove compliance. -/
def indemnizacaoPreferencia (trabalhadorAlegou empregadorProvouCumprimento : Bool) (base : Cents) : Cents :=
  if trabalhadorAlegou && !empregadorProvouCumprimento then 3 * base else 0

/-- Source: Lei 7/2009 [anexo] art. 145 n.º 4 (vigor 1900-01-01). -/
def coima145 (n : Nat) : Option Grav := if n = 1 then some .grave else none

/-! ## 154 — part-time conditions -/

/-- Source: Lei 7/2009 [anexo] art. 154 n.º 1 (vigor 1900-01-01). A rule of law or collective instrument applies to the
part-time worker unless by its nature it implies full-time work. -/
def regimeAplicavelATempoParcial (implicaTempoCompleto : Bool) : Bool := !implicaTempoCompleto

/-- Source: Lei 7/2009 [anexo] art. 154 n.º 2 (vigor 1900-01-01). Less favourable treatment than a comparable full-time worker
is lawful only for objective reasons. -/
def tratamentoLicito (menosFavoravel razoesObjetivas : Bool) : Bool := !menosFavoravel || razoesObjetivas

/-- Source: Lei 7/2009 [anexo] art. 154 n.º 3 a) (vigor 1900-01-01). Base pay and other benefits: those of the law or
collective instrument, or those of a comparable full-time worker if more favourable, in proportion to the weekly hours
`w` of `W`. Exact, in units of `1/W` of the money unit. -/
def prestacaoTempoParcial (previsto praticadoTempoCompleto w : Nat) : Nat := max previsto praticadoTempoCompleto * w

/-- Source: Lei 7/2009 [anexo] art. 154 n.º 3 b) (vigor 1900-01-01). Meal allowance: the one of the collective instrument, or
the company's if more favourable, in full; when the normal working day is shorter than five hours (300 minutes), in
proportion to the weekly hours `w` of `W`. Exact, in units of `1/W` of the money unit. -/
def subsidioRefeicao (irct empresa minutosDia w W : Nat) : Nat :=
  if minutosDia < 300 then max irct empresa * w else max irct empresa * W

/-- Source: Lei 7/2009 [anexo] art. 154 n.º 4 (vigor 1900-01-01). -/
def coima154 (n : Nat) : Option Grav := if n ∈ [1, 2, 3] then some .grave else none

/-- **Finding**: for the same day of `h < 300` minutes, the allowance for one day is proportional to the number of days worked
in the week: it counts the days that the payment per day already counts. -/
theorem refeicao_dias_contados_duas_vezes (i e h d d' W : Nat) (hh : h < 300) :
    subsidioRefeicao i e h (h * d) W * d' = subsidioRefeicao i e h (h * d') W * d := by
  simp only [subsidioRefeicao, hh, if_true]
  simp only [Nat.mul_assoc, Nat.mul_comm d d']

/-- **Finding**: paid per day worked, the weekly total for a short day is `A·h·d²/W`, quadratic in the number of days `d`. -/
theorem refeicao_total_semanal (i e h d W : Nat) (hh : h < 300) :
    d * subsidioRefeicao i e h (h * d) W = max i e * h * (d * d) := by
  simp only [subsidioRefeicao, hh, if_true]
  ac_rfl

/-- A worker with five hours on a single day has a larger daily allowance than any worker with shorter days, however many
weekly hours below full time the latter works. -/
theorem refeicao_limiar_cinco_horas (i e h w W : Nat) (hA : 0 < max i e) (hh : h < 300) (hw : w < W) :
    subsidioRefeicao i e h w W < subsidioRefeicao i e 300 300 W := by
  simp only [subsidioRefeicao, hh, if_true, Nat.lt_irrefl, if_false]
  exact Nat.mul_lt_mul_of_pos_left hw hA

/-! ## 163 and 164 — end of the comissão de serviço -/

/-- Source: Lei 7/2009 [anexo] art. 163 n.º 1 (vigor 1900-01-01). Minimum written notice by either party, in days: 30 if the
commission lasted up to two years, 60 if longer. -/
def aviso163 (inicio referencia : Date) : Nat := if referencia ≤ addMonths inicio 24 then 30 else 60

/-- Source: Lei 7/2009 [anexo] art. 163 n.º 2 (vigor 1900-01-01). Without notice the commission still ends, and the defaulting
party pays, under artigo 401.º, the base pay and diuturnidades of the missing days: here monthly amount times missing
days, in units of 1/30. Nothing is due by a worker with the status of victim of domestic violence. -/
def indemnizacaoAviso163 (aviso dado retribuicaoMensal : Nat) (faltosoVitimaViolenciaDomestica : Bool) : Nat :=
  if faltosoVitimaViolenciaDomestica then 0 else retribuicaoMensal * (aviso - dado)

/-- How a commission ended. -/
structure FimComissao where
  /-- Admitted from outside to work in comissão de serviço. -/
  admitidoParaComissao : Bool
  /-- Stays in the company after the commission. -/
  mantemSeAoServico : Bool
  iniciativaEmpregador : Bool
  despedimentoImputavelAoTrabalhador : Bool

/-- Activities a worker who stays may claim (164 n.º 1 a)). -/
inductive AtividadeApos
  | anterior | categoriaPromovida | previstaNoAcordo
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 164 n.º 1 a) (vigor 2012-08-01). Right of the worker who stays: the previous activity,
that of the category to which promoted, or the one in the agreement of artigo 162.º n.º 3 c) or d), each if it exists. -/
def direitoAtividade (f : FimComissao) (existe : AtividadeApos → Bool) (x : AtividadeApos) : Bool :=
  f.mantemSeAoServico && existe x

/-- Source: Lei 7/2009 [anexo] art. 164 n.º 1 b) (vigor 2012-08-01). Last day to terminate the employment contract: 30 days
after the employer's decision to end the commission. -/
def limiteResolucao164 (decisao : Nat) : Nat := decisao + 30

/-- Source: Lei 7/2009 [anexo] art. 164 n.º 1 b) (vigor 2012-08-01). Right to the indemnity on terminating the contract. -/
def indemnizacaoB (f : FimComissao) (decisao resolucao : Nat) : Bool :=
  f.iniciativaEmpregador && decide (decisao ≤ resolucao ∧ resolucao ≤ limiteResolucao164 decisao)

/-- Source: Lei 7/2009 [anexo] art. 164 n.º 1 c) (vigor 2012-08-01). Right to the indemnity of the worker admitted for the
commission when the employer ends it, other than by dismissal for a fault of the worker. -/
def indemnizacaoC (f : FimComissao) : Bool :=
  f.admitidoParaComissao && f.iniciativaEmpregador && !f.despedimentoImputavelAoTrabalhador

/-- Source: Lei 7/2009 [anexo] art. 164 n.ºs 1 b), 1 c) and 2 (vigor 2012-08-01). Amount of the indemnity: that of artigo
366.º (units of `Compensacao.den`; RMMG `R`, monthly base pay `base`, seniority `s` days), which a collective instrument
or the contract may only increase. -/
def valorIndemnizacao164 (R base s acordado : Nat) : Nat := max (compCollective R base s) acordado

/-- Source: Lei 7/2009 [anexo] art. 164 n.º 2 (vigor 2012-08-01). A collective instrument or the contract may increase the
notice of artigo 163.º, not reduce it. -/
def aviso163Convencionado (legal convencionado : Nat) : Nat := max legal convencionado

/-- Source: Lei 7/2009 [anexo] art. 164 n.º 3 (vigor 2012-08-01). -/
def coima164 (n : Nat) : Option Grav := if n = 1 then some .grave else none

/-- **Finding**: if the employer's decision is the notice and at least the legal notice is given, the 30 days to terminate end
no later than the commission itself; when the notice is 60 days they end at least 30 days before. Read with "Cessando a
comissão de serviço", the right would arise on the last day of its period at best, and after it in the longer commissions. -/
theorem janela164_esgotada (inicio referencia : Date) (decisao cessacao : Nat)
    (h : decisao + aviso163 inicio referencia ≤ cessacao) :
    limiteResolucao164 decisao ≤ cessacao ∧
    (¬ referencia ≤ addMonths inicio 24 → limiteResolucao164 decisao + 30 ≤ cessacao) := by
  unfold aviso163 at h; unfold limiteResolucao164
  split at h
  · exact ⟨h, fun h' => absurd ‹_› h'⟩
  · exact ⟨by omega, fun _ => by omega⟩

/-- **Finding**: on the letter of c), a worker admitted for the commission who stays in the company has the new activity and the
indemnity at once, whenever the employer ends the commission without a disciplinary dismissal. -/
theorem emprego_e_indemnizacao (f : FimComissao) (existe : AtividadeApos → Bool) (x : AtividadeApos)
    (h1 : f.admitidoParaComissao = true) (h2 : f.iniciativaEmpregador = true)
    (h3 : f.despedimentoImputavelAoTrabalhador = false) (h4 : f.mantemSeAoServico = true) (h5 : existe x = true) :
    direitoAtividade f existe x = true ∧ indemnizacaoC f = true := by
  simp [direitoAtividade, indemnizacaoC, h1, h2, h3, h4, h5]

/-! ## 166-A — right to telework -/

/-- Age limit on a day, in the two readings of "idade até k anos": until the `k`-th birthday, or (`ampla`) until the day
before the next one. -/
def idadeAte (ampla : Bool) (nascimento hoje : Date) (k : Nat) : Bool :=
  if ampla then decide (hoje < addMonths nascimento (12 * (k + 1))) else decide (hoje ≤ addMonths nascimento (12 * k))

/-- Source: Lei 7/2009 [anexo] art. 166-A n.º 1 (vigor 2023-05-01). Victim of domestic violence meeting the conditions of
artigo 195.º n.º 1 (criminal complaint, leaving the family home), when telework is compatible with the activity. -/
def teletrabalhoVitima (vitima queixaCrime saidaDaCasa compativel : Bool) : Bool :=
  vitima && queixaCrime && saidaDaCasa && compativel

structure Filho where
  nascimento : Date
  deficienciaOuDoencaCronicaOuOncologica : Bool
  comunhaoMesaEHabitacao : Bool

/-- How the parents stand regarding telework (166-A n.º 3). -/
inductive SituacaoProgenitores
  /-- a): both can telework; days of telework of each in the reference period, its length in months, and whether the
  periods are successive. -/
  | ambosReunem (diasA diasB referenciaMeses : Nat) (sucessivos : Bool)
  /-- b): single-parent family. -/
  | monoparental
  /-- b): only one parent, with proof, can telework. -/
  | soUmReune
  | outra

/-- Source: Lei 7/2009 [anexo] art. 166-A n.º 3 a) and b) (vigor 2023-05-01). Situations that extend the right to the age of
eight. -/
def situacaoAlarga : SituacaoProgenitores → Bool
  | .ambosReunem a b r s => decide (0 < a ∧ a = b ∧ r ≤ 12) && s
  | .monoparental | .soUmReune => true
  | .outra => false

/-- Source: Lei 7/2009 [anexo] art. 166-A n.ºs 2, 3 and 7 (vigor 2023-05-01). Right of a worker with a child in the household:
child up to three, or of any age with disability, chronic or oncological illness; up to eight in the situations of n.º 3,
except in a microempresa. The activity must be compatible and the employer have the resources. -/
def teletrabalhoFilho (ampla : Bool) (c : Filho) (hoje : Date) (s : SituacaoProgenitores)
    (microempresa compativel recursosEMeios : Bool) : Bool :=
  c.comunhaoMesaEHabitacao && compativel && recursosEMeios &&
    (idadeAte ampla c.nascimento hoje 3 || c.deficienciaOuDoencaCronicaOuOncologica ||
      (idadeAte ampla c.nascimento hoje 8 && situacaoAlarga s && !microempresa))

/-- Source: Lei 7/2009 [anexo] art. 166-A n.º 5 (vigor 2023-05-01). Right of the recognised non-principal informal carer, for
at most four years in total, consecutive or not (`meses`, the periods including the one requested). -/
def teletrabalhoCuidador (estatutoComprovado compativel recursosEMeios : Bool) (meses : List Nat) : Bool :=
  estatutoComprovado && compativel && recursosEMeios && decide (meses.sum ≤ 48)

/-- Ground of the request, with whether its conditions are met. -/
inductive FundamentoTeletrabalho
  | vitima (reune : Bool)
  | filho (reune : Bool)
  | cuidador (reune : Bool)

/-- Source: Lei 7/2009 [anexo] art. 166-A n.ºs 4 and 6 (vigor 2023-05-01). Whether the employer may oppose the request. If the
conditions of n.ºs 1 to 3 are met it may not; against a carer it may also rely on imperative needs of the business,
following the procedure of artigo 57.º n.ºs 3 to 10. -/
def empregadorPodeOporSe (exigenciasImperiosas : Bool) : FundamentoTeletrabalho → Bool
  | .vitima r | .filho r => !r
  | .cuidador r => !r || exigenciasImperiosas

/-- Source: Lei 7/2009 [anexo] art. 166-A n.º 8 (vigor 2023-05-01). -/
def coima166A (n : Nat) : Option Grav := if n ∈ [1, 2, 3, 4, 5, 6, 7] then some .grave else none

/-! ## 167 — duration and end of the telework agreement -/

/-- Source: Lei 7/2009 [anexo] art. 167 n.ºs 1 and 2 (vigor 2022-01-01). The agreement may have no term (`none`) or a term of at
most six months. -/
def duracaoAcordoOk (inicio : Date) (termo : Option Date) : Bool :=
  match termo with
  | none => true
  | some t => decide (t ≤ addMonths inicio 6)

/-- Source: Lei 7/2009 [anexo] art. 167 n.º 2 (vigor 2022-01-01). Automatic renewal for an equal period, unless a party declared
in writing, up to 15 days before the term, that it does not want it. -/
def renovaAutomaticamente (termo : Nat) (declaracaoEscrita : Option Nat) : Bool :=
  !(declaracaoEscrita.any (fun d => decide (d + 15 ≤ termo)))

/-- Source: Lei 7/2009 [anexo] art. 167 n.º 3 (vigor 2022-01-01). An agreement without term ends on the 60th day after the written
communication of either party. -/
def fimAcordoIndeterminado (comunicacao : Nat) : Nat := comunicacao + 60

/-- Source: Lei 7/2009 [anexo] art. 167 n.º 4 (vigor 2022-01-01). Either party may denounce the agreement during the first 30
days of its performance; the first day of performance is the first of the 30. -/
def podeDenunciarAcordo (inicioExecucao hoje : Nat) : Bool :=
  decide (inicioExecucao ≤ hoje ∧ hoje < inicioExecucao + 30)

/-- Source: Lei 7/2009 [anexo] art. 167 n.º 5 (vigor 2022-01-01). When the agreement ends the worker resumes work on site, with
the same rights, if the employment contract has no term or its term was not reached. -/
def retomaPresencial (contratoSemTermo termoAtingido : Bool) : Bool := contratoSemTermo || !termoAtingido

/-- Source: Lei 7/2009 [anexo] art. 167 n.º 6 (vigor 2022-01-01). -/
def coima167 (n : Nat) : Option Grav := if n = 5 then some .grave else none

/-- After the last day to oppose renewal, a party to an agreement with a term stays bound longer than it would under one
without term exactly when the renewal period `d` (in days) is over 46 days. The day `termo - 14` is the first too late. -/
theorem termo_prende_mais (termo d : Nat) (h : 14 ≤ termo) :
    renovaAutomaticamente termo (some (termo - 14)) = true ∧
    (fimAcordoIndeterminado (termo - 14) < termo + d ↔ 46 < d) := by
  simp only [renovaAutomaticamente, fimAcordoIndeterminado, Option.any_some]
  constructor
  · simp; omega
  · omega

/-! ## 169-A and 169-B — organisation of telework and special duties -/

/-- Source: Lei 7/2009 [anexo] art. 169-A n.º 1 (vigor 2022-01-01). Remote meetings and tasks at precise times in coordination
with others must be within working hours. Scheduling them 24 hours ahead is only preferred, see `agendamentoPreferido`. -/
def reuniaoRemotaLicita (dentroDoHorario : Bool) : Bool := dentroDoHorario

/-- Source: Lei 7/2009 [anexo] art. 169-A n.º 1 (vigor 2022-01-01). The preference ("preferencialmente") for 24 hours' notice. -/
def agendamentoPreferido (horasAntecedencia : Nat) : Bool := decide (24 ≤ horasAntecedencia)

/-- Source: Lei 7/2009 [anexo] art. 169-A n.º 2 (vigor 2022-01-01). The worker must attend in person when the situation requires
physical presence and the call came at least 24 hours before. -/
def obrigadoAComparecer (exigePresencaFisica : Bool) (horasAntecedencia : Nat) : Bool :=
  exigePresencaFisica && decide (24 ≤ horasAntecedencia)

/-- Source: Lei 7/2009 [anexo] art. 169-A n.º 3 (vigor 2022-01-01). The employer bears the cost of those trips only in the part
above the normal cost from home to the place of on-site work. -/
def custoDeslocacaoEmpregador (custo custoNormal : Cents) : Cents := max 0 (custo - custoNormal)

/-- Source: Lei 7/2009 [anexo] art. 169-A n.º 5 (vigor 2022-01-01). Control of the work: proportionate and transparent, and never
by permanent connection through image or sound. -/
def controloLicito (proporcionalETransparente conexaoPermanenteImagemOuSom : Bool) : Bool :=
  proporcionalETransparente && !conexaoPermanenteImagemOuSom

/-- Source: Lei 7/2009 [anexo] art. 169-A n.º 6 (vigor 2022-01-01). -/
def coima169A (n : Nat) : Option Grav := if n ∈ [1, 3] then some .mg else none

/-- Source: Lei 7/2009 [anexo] art. 169-B n.º 1 c) (vigor 2022-01-01). Last day for the next in-person contact with managers and
colleagues: the interval in the telework agreement, in months here, or two months if the agreement is silent. -/
def limiteContactoPresencial (ultimo : Date) (periodicidadeAcordada : Option Nat) : Date :=
  addMonths ultimo (periodicidadeAcordada.getD 2)

/-- Facts on the employer's special duties, 169-B n.º 1. -/
structure DeveresEmpregador where
  informacaoNecessaria : Bool
  informou : Bool
  contactouEmDescanso : Bool
  forcaMaior : Bool
  ultimoContacto : Date
  proximoContacto : Date
  periodicidadeAcordada : Option Nat
  haAvaria : Bool
  garanteOuCusteiaReparacao : Bool
  introduzMudancas : Bool
  consultouPorEscritoAntes : Bool
  careceDeFormacao : Bool
  facultouFormacao : Bool

/-- Source: Lei 7/2009 [anexo] art. 169-B n.º 1 a) to f) (vigor 2022-01-01). Whether the employer fulfils them all: information on
the monitoring systems when necessary; no contact in rest periods except force majeure (artigo 199.º-A); in-person
contacts in time; repairs, whoever owns the equipment; written consultation before changes; training. -/
def deveresEmpregadorCumpridos (x : DeveresEmpregador) : Bool :=
  (!x.informacaoNecessaria || x.informou) &&
  (!x.contactouEmDescanso || x.forcaMaior) &&
  decide (x.proximoContacto ≤ limiteContactoPresencial x.ultimoContacto x.periodicidadeAcordada) &&
  (!x.haAvaria || x.garanteOuCusteiaReparacao) &&
  (!x.introduzMudancas || x.consultouPorEscritoAntes) &&
  (!x.careceDeFormacao || x.facultouFormacao)

/-- Source: Lei 7/2009 [anexo] art. 169-B n.ºs 2 and 3 (vigor 2022-01-01). Breach by the worker of any duty of n.º 2 (a: report
faults, b: information security, c: limits on private use, d: health and safety) opens disciplinary liability and may
open civil liability under the general rules (`pressupostosCivis`). Result: (disciplinary, civil). -/
def responsabilidadeTrabalhador (violaA violaB violaC violaD pressupostosCivis : Bool) : Bool × Bool :=
  let v := violaA || violaB || violaC || violaD
  (v, v && pressupostosCivis)

/-- Source: Lei 7/2009 [anexo] art. 169-B n.º 4 (vigor 2022-01-01). Only the employer's duties are punished. -/
def coima169B (n : Nat) : Option Grav := if n = 1 then some .grave else none

/-! ## 170, 170-A and 171 — visits, health and safety, inspection -/

/-- A visit of the employer to the place of telework. -/
structure Visita where
  noDomicilio : Bool
  horasAviso : Nat
  concordancia : Bool
  /-- Only to control the work and the work instruments. -/
  objetoLicito : Bool
  naPresencaDoTrabalhador : Bool
  dentroDoHorarioAcordado : Bool
  /-- n.º 4: adequate and proportionate to the purpose. -/
  proporcional : Bool

/-- Source: Lei 7/2009 [anexo] art. 170 n.ºs 2 to 4 (vigor 2022-01-01). Lawfulness of a visit to the worker's home: 24 hours'
notice and consent, only to control the work and the instruments, in the worker's presence, within the agreed working
hours, and proportionate. The paragraphs do not govern a place of work other than the home. -/
def visitaLicita (v : Visita) : Bool :=
  !v.noDomicilio ||
    (decide (24 ≤ v.horasAviso) && v.concordancia && v.objetoLicito && v.naPresencaDoTrabalhador &&
      v.dentroDoHorarioAcordado && v.proporcional)

/-- Source: Lei 7/2009 [anexo] art. 170 n.º 5 (vigor 2022-01-01). Capture and use of image, sound, writing or history, or other
means of control, is forbidden when it may affect the worker's privacy. -/
def meioDeControloVedado (podeAfetarPrivacidade : Bool) : Bool := podeAfetarPrivacidade

/-- Source: Lei 7/2009 [anexo] art. 170 n.ºs 6 and 7 (vigor 2022-01-01). n.º 1 is the duty to respect privacy, working hours and
family rest, and to provide good conditions. -/
def coima170 (n : Nat) : Option Grav :=
  if n ∈ [1, 2, 3, 4] then some .grave else if n = 5 then some .mg else none

/-- Source: Lei 7/2009 [anexo] art. 171 n.º 2 (vigor 2022-01-01). Inspection visit to the worker's home: the worker's consent and
communication at least 48 hours before. -/
def inspecaoDomicilioLicita (anuencia : Bool) (horasAntecedencia : Nat) : Bool :=
  anuencia && decide (48 ≤ horasAntecedencia)

/-- The inspectorate needs twice the notice of the employer: with the worker's consent and the other conditions of 170 met, a
notice from 24 to 47 hours allows the employer in and not the inspector. -/
theorem aviso_inspecao_maior (v : Visita) (h0 : v.noDomicilio = true) (h1 : v.concordancia = true)
    (h2 : v.objetoLicito = true) (h3 : v.naPresencaDoTrabalhador = true) (h4 : v.dentroDoHorarioAcordado = true)
    (h5 : v.proporcional = true) :
    (visitaLicita v = true ∧ inspecaoDomicilioLicita true v.horasAviso = false) ↔
      24 ≤ v.horasAviso ∧ v.horasAviso < 48 := by
  simp [visitaLicita, inspecaoDomicilioLicita, h0, h1, h2, h3, h4, h5]

/-- Source: Lei 7/2009 [anexo] art. 170-A n.º 1 (vigor 2022-01-01). Telework is forbidden in activities with dangerous substances
or materials, unless done in premises certified for it. -/
def teletrabalhoVedado (substanciasPerigosas instalacoesCertificadas : Bool) : Bool :=
  substanciasPerigosas && !instalacoesCertificadas

/-- Source: Lei 7/2009 [anexo] art. 170-A n.º 3 (vigor 2022-01-01). Health examinations: one before telework starts, then one every
year. `exames` are the dates in order, starting with the first. -/
def examesEmDia (inicioTeletrabalho hoje : Date) : List Date → Bool
  | [] => false
  | e :: es => decide (e ≤ inicioTeletrabalho) && intervalos inicioTeletrabalho es
where
  /-- Each later examination, and today, within a year of the previous reference date. -/
  intervalos (ref : Date) : List Date → Bool
    | [] => decide (hoje ≤ addMonths ref 12)
    | x :: xs => decide (x ≤ addMonths ref 12) && intervalos x xs

/-- Source: Lei 7/2009 [anexo] art. 170-A n.º 4 (vigor 2022-01-01). Whether the worker must give access to the professionals in
charge of health and safety at minute `m` of the day: a period agreed in advance, between 9 and 19, within the working
hours (`noHorario`). -/
def acessoSST (acordadoPreviamente : Bool) (noHorario : Nat → Bool) (m : Nat) : Bool :=
  acordadoPreviamente && decide (9 * 60 ≤ m ∧ m ≤ 19 * 60) && noHorario m

/-- Source: Lei 7/2009 [anexo] art. 170-A n.º 5 (vigor 2022-01-01). Accidents at work in telework: the place of work is the one
the worker chose for habitual work, the working time any in which the worker is proved to be working. -/
def localETempoDeTrabalho (noLocalEscolhidoHabitual comprovadamenteATrabalhar : Bool) : Bool :=
  noLocalEscolhidoHabitual && comprovadamenteATrabalhar

/-- Source: Lei 7/2009 [anexo] art. 170-A n.º 6 (vigor 2022-01-01). Imputable to the employer. -/
def coima170A (n : Nat) : Option Grav := if n ∈ [1, 2, 3, 4, 5] then some .mg else none

/-- **Finding**: no moment of access exists exactly when the working hours fall wholly outside 9-19. -/
theorem semJanelaSST (noHorario : Nat → Bool) :
    (∀ m, acessoSST true noHorario m = false) ↔ ∀ m, 9 * 60 ≤ m → m ≤ 19 * 60 → noHorario m = false := by
  constructor
  · intro h m h1 h2
    have := h m
    simpa [acessoSST, h1, h2] using this
  · intro h m
    by_cases h1 : 9 * 60 ≤ m ∧ m ≤ 19 * 60
    · simp [acessoSST, h m h1.1 h1.2]
    · simp only [acessoSST, h1, decide_false, Bool.and_false, Bool.false_and]

/-- A teleworker with a schedule from 20:00 to 04:00 is such a case. -/
theorem semJanelaSST_noturno (m : Nat) :
    acessoSST true (fun m => decide (20 * 60 ≤ m) || decide (m < 4 * 60)) m = false := by
  refine (semJanelaSST _).2 (fun m h1 h2 => ?_) m
  simp; omega

/-! ## 173 and 174 — unlawful assignment and liability -/

/-- The irregular situations of 173. -/
inductive CedenciaIrregular
  /-- n.ºs 1 and 3: agency without a licence. -/
  | empresaNaoLicenciada
  /-- n.ºs 2 and 4: contract by which one agency assigns a worker to another for later assignment. -/
  | entreEmpresasDeTrabalhoTemporario
  /-- n.º 5: licensed agency that assigned the worker without a temporary or permanent-assignment contract. -/
  | licenciadaSemContrato
  deriving DecidableEq

inductive Empregador
  | utilizador | empresaQueContrata | empresaTrabalhoTemporario
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 173 n.ºs 1 and 2 (vigor 2023-05-01). Whether a contract of the situation is null. In the first
case these are the use contract, the temporary employment contract and the permanent contract for temporary assignment;
in the second, the contract between the agencies. In the third there is no contract to be null. -/
def contratoNulo173 : CedenciaIrregular → Bool
  | .empresaNaoLicenciada | .entreEmpresasDeTrabalhoTemporario => true
  | .licenciadaSemContrato => false

/-- Source: Lei 7/2009 [anexo] art. 173 n.ºs 3 to 5 (vigor 2023-05-01). To whom the work is deemed provided, under a contract
without term. -/
def empregador173 : CedenciaIrregular → Empregador
  | .empresaNaoLicenciada | .licenciadaSemContrato => .utilizador
  | .entreEmpresasDeTrabalhoTemporario => .empresaQueContrata

/-- Source: Lei 7/2009 [anexo] art. 173 n.º 6 (vigor 2023-05-01). The worker may choose an indemnity instead of the contract, within
30 days of starting work. -/
def opcaoATempo (inicioAtividade opcao : Nat) : Bool :=
  decide (inicioAtividade ≤ opcao ∧ opcao ≤ inicioAtividade + 30)

/-- Source: Lei 7/2009 [anexo] art. 173 n.º 6 (vigor 2023-05-01). Amount of that indemnity, under artigo 396.º n.ºs 1 to 4: `d` days
(15 to 45) of pay per year and not less than three months, or the higher damage proved, and for a fixed-term contract not
less than the pay still to fall due. Units of `Compensacao.den`; seniority `s` in days. -/
def indemnizacao173 (d base s danos retribuicoesVincendas : Nat) : Nat :=
  max (max (ind396 d base s) (danos * den)) (retribuicoesVincendas * den)

/-- Source: Lei 7/2009 [anexo] art. 173 n.º 7 (vigor 2023-05-01). Coima, for both the agency and the user, for concluding a use
contract with an agency without a licence. The article punishes neither the assignment between agencies nor the
assignment without contract. -/
def coima173 : CedenciaIrregular → Option Grav
  | .empresaNaoLicenciada => some .mg
  | _ => none

/-- With seniority counted from the start of the work, the option expires before the 15 to 45 days per year can matter: without
greater damage or pay still due, the indemnity is always exactly the minimum of three months. -/
theorem opcao173_tres_meses (d base inicio opcao : Nat) (hd : d ≤ 45) (h : opcaoATempo inicio opcao = true) :
    indemnizacao173 d base (opcao - inicio) 0 0 = 3 * base * den := by
  have hs : opcao - inicio ≤ 30 := by simp [opcaoATempo] at h; omega
  have h1 : d * base * (opcao - inicio) ≤ 45 * base * 30 := Nat.mul_le_mul (Nat.mul_le_mul_right _ hd) hs
  simp only [indemnizacao173, ind396, den] at *
  omega

/-- Kinds of liability of 174. -/
inductive Responsabilidade
  | solidaria | subsidiaria | nenhuma
  deriving DecidableEq

/-- Persons named in 174. -/
inductive Responsavel
  | empresaTrabalhoTemporario | utilizador
  /-- Managers, administrators or directors of either. -/
  | gerenteAdministradorDiretor
  /-- Companies in reciprocal holdings, control or group relation with either. -/
  | sociedadeColigada
  | terceiro
  deriving DecidableEq

/-- Debts covered by 174. -/
inductive Divida
  /-- Worker's credit, and whether it relates to the last three years. -/
  | creditoTrabalhador (ultimosTresAnos : Bool)
  /-- Social charges corresponding to a credit, and whether that credit relates to the last three years. -/
  | encargosSociais (ultimosTresAnos : Bool)
  | coima
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 174 n.º 1 (vigor 2016-09-22). Whether a credit relates to the last three years before the
reference day (the text does not say which day that is). -/
def ultimosTresAnos (vencimento referencia : Date) : Bool := decide (referencia ≤ addMonths vencimento 36)

/-- Source: Lei 7/2009 [anexo] art. 174 n.ºs 1 and 2 (vigor 2016-09-22). Liability of each person. With an agency without a licence,
the agency and the user are jointly liable for credits of the last three years and the corresponding charges; otherwise,
and for the other persons, liability for credits, charges and coimas is subsidiary. The principal debtor is liable as
such, outside this article. -/
def responsabilidade174 (etLicenciada : Bool) (r : Responsavel) (d : Divida) : Responsabilidade :=
  match r, d with
  | .terceiro, _ => .nenhuma
  | .empresaTrabalhoTemporario, .creditoTrabalhador true | .utilizador, .creditoTrabalhador true
  | .empresaTrabalhoTemporario, .encargosSociais true | .utilizador, .encargosSociais true =>
    if etLicenciada then .subsidiaria else .solidaria
  | _, _ => .subsidiaria

/-- Joint liability is confined to the agency without a licence, its user, and debts other than coimas of the last three
years. -/
theorem solidaria_iff (l : Bool) (r : Responsavel) (d : Divida) :
    responsabilidade174 l r d = .solidaria ↔
      l = false ∧ (r = .empresaTrabalhoTemporario ∨ r = .utilizador) ∧
        (d = .creditoTrabalhador true ∨ d = .encargosSociais true) := by
  cases l <;> cases r <;> rcases d with (_ | _) | (_ | _) | _ <;> decide

/-! ## 181 — form and content of the temporary employment contract -/

/-- A temporary employment contract, with the elements of 181 n.º 1. -/
structure ContratoTemporario where
  escrito : Bool
  emDoisExemplares : Bool
  /-- a): parties, signatures, addresses and licence. -/
  identificacao : Bool
  /-- b): the reason, with sufficient mention of the facts. -/
  motivoSuficiente : Bool
  atividade : Bool
  localEPeriodoNormal : Bool
  retribuicao : Bool
  dataInicio : Bool
  mencaoDoTermo : Bool
  dataCelebracao : Bool
  exemplarAoTrabalhador : Bool

/-- Source: Lei 7/2009 [anexo] art. 181 n.ºs 1 and 4 (vigor 2019-10-01). Full compliance with form and content. -/
def conforme181 (c : ContratoTemporario) : Bool :=
  c.escrito && c.emDoisExemplares && c.identificacao && c.motivoSuficiente && c.atividade && c.localEPeriodoNormal &&
    c.retribuicao && c.dataInicio && c.mencaoDoTermo && c.dataCelebracao && c.exemplarAoTrabalhador

/-- Source: Lei 7/2009 [anexo] art. 181 n.º 2 (vigor 2019-10-01). Condition of n.º 2: no written document, or the reason is missing
or insufficient. -/
def condicaoN2 (c : ContratoTemporario) : Bool := !c.escrito || !c.motivoSuficiente

/-- Source: Lei 7/2009 [anexo] art. 181 n.º 3 (vigor 2019-10-01). Condition of n.º 3: the written contract does not mention its term. -/
def condicaoN3 (c : ContratoTemporario) : Bool := c.escrito && !c.mencaoDoTermo

inductive Regime181
  /-- Contract without term with the agency; the worker may opt for the indemnity of artigo 173.º n.º 6. -/
  | semTermoComEmpresaTrabalhoTemporario
  /-- One month, with no renewal. -/
  | umMesSemRenovacao
  | termoEstipulado
  deriving DecidableEq

/-- Source: Lei 7/2009 [anexo] art. 181 n.ºs 2 and 3 (vigor 2019-10-01). Regime of the contract. When both conditions hold n.º 2 is
given priority, which the text does not state. -/
def regime181 (c : ContratoTemporario) : Regime181 :=
  if condicaoN2 c then .semTermoComEmpresaTrabalhoTemporario
  else if condicaoN3 c then .umMesSemRenovacao
  else .termoEstipulado

/-- Source: Lei 7/2009 [anexo] art. 181 n.º 5 (vigor 2019-10-01). Coima, imputable to the agency, for lack of the elements a) to f) or
of the worker's copy. The omission of the term (g) or of the date of conclusion (h) is not punished. -/
def coima181 (c : ContratoTemporario) : Option Grav :=
  if c.identificacao && c.motivoSuficiente && c.atividade && c.localEPeriodoNormal && c.retribuicao && c.dataInicio &&
    c.exemplarAoTrabalhador then none else some .grave

/-- **Finding**: the conditions of n.ºs 2 and 3, whose consequences exclude each other, hold together exactly for a written
contract that lacks both the reason and the term. -/
theorem omissao_dupla (c : ContratoTemporario) :
    (condicaoN2 c = true ∧ condicaoN3 c = true) ↔
      c.escrito = true ∧ c.motivoSuficiente = false ∧ c.mencaoDoTermo = false := by
  cases h1 : c.escrito <;> cases h2 : c.motivoSuficiente <;> cases h3 : c.mencaoDoTermo <;>
    simp [condicaoN2, condicaoN3, h1, h2, h3]

end Law.Acts.Lei_7_2009.P002
