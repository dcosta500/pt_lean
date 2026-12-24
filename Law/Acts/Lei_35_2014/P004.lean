import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Auxiliares
import Law.Prazos.Counting
import Law.Trabalho.LTFP

/-!
# LTFP (Lei 35/2014, anexo): disciplinary appeals and reviews, cedência de interesse público, suspension,
# unpaid leave, pré-reforma, extinction of the vínculo, absences of workers' representatives

## Formalized
Articles 226, 230, 231, 237, 238, 241, 243, 278, 280, 281, 282, 284, 286, 289, 291, 292, 294-A,
299, 300, 301, 308, 309, 310, 316. None triaged.

## Units
Money is integer cents. A day of base pay is 1/30 of the month (artigo 155.º n.º 3), so amounts stated in
days are in 1/30 of a cent; artigo 309.º also divides by a 365-day year and is in 1/10950 of a cent. Nothing
is rounded. Seniority in days; a year of seniority is 365 days.

## Readings chosen
* Counting: artigo 3.º of the approving decree says "Os prazos previstos na LTFP contam-se nos termos do
  Código do Procedimento Administrativo". Periods in days therefore run in business days (CPA artigo 87.º c),
  `Law.Prazos.cpaEnd`), 48 hours are two days (87.º e)), and notice periods ("antecedência", "aviso prévio")
  run in business days too. An "antecedência" counts back from the act (`comAntecedencia`). An
  "aviso prévio" of n days runs from the notice, and the link ends with its last day
  (`avisoPrevioCumprido`). `Law.Trabalho.LTFP.exoneracaoEffect` uses continuous days for artigo
  305.º; we do not use it. Periods in months or years end on the corresponding date (artigo 279.º
  c) CC), moved to the next open day when an act must be done. The calendar `C` is an argument: a
  user can mark in `C.tol` the days on which the service or the court is closed.
* Durations that are not a period for doing something (the 60 days of artigo 280.º n.º 4, the 90 days of a
  posting, the 30 days of mora) are plain numbers of days.
* 226 n.º 3: the five days run from receipt of the appeal, and the second five from the authorization.
* 231 n.º 2: 30 days is the total after extension, not an addition to the 10. N.º 4: the 48 hours run from
  the decision to use the inquiry as the instruction phase.
* 278 n.º 3 is applied to every impediment, since it does not repeat the "não imputável" of n.º 1.
* 280 n.º 3: the 24 months and the three years are measured at the date of the decision. In d) the statute
  is read as (head of service who leads multidisciplinary teams) or (grade 3 career).
* 281 n.º 6 sends every early return to n.º 5, also when n.º 4 would have guaranteed the post.
* 281 and 282 n.º 3: `efeitosLicenca` applies 282 n.º 3 only to the spouse licence (see the findings).
* 300 n.º 3 c): a day of pay is deducted when more than 30 counted days separate it from the filing. The way
  of counting is an argument. Deductions are not floored at zero; the statute does not say what happens if
  they exceed the lost pay.
* 301 n.º 2: "por cada ano completo ou fração" counts a fraction as a whole year, unlike 309 n.º 2
  ("calculado proporcionalmente"). 301 n.º 3: the minimum of three months is for the supplement
  (`acrescimo_minimo_do_total_redundante` shows that for the total it would add nothing).
* 301 n.º 2 and 309 n.º 1 leave the amount to the court or the parties: we give the two ends of the range.
* 308 n.º 2: for the ground of 307 n.º 3 a) "logo que possível" replaces the 30 days; the form stays.
* 310 n.º 4: the missing notice is the whole notice of artigos 304.º and 305.º, because the worker left at
  once. Where 304 n.º 1 and n.º 2 overlap, n.º 2 (special rule for fixed-term contracts) is applied.
* 316: absences inside the credit of hours follow artigo 315.º and are outside this article.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* Artigo 282.º n.º 3 says "À licença prevista na presente subsecção", but the subsection (Subsecção
  III, "Licenças") holds every unpaid leave of artigos 280.º to 283.º. Confirmed only as a drafting
  error, which is there in either reading. If n.º 3 is only about the spouse leave of artigo 282.º,
  as its heading suggests, "subsecção" is the wrong word. If it is about every leave, it contradicts
  artigo 281.º n.os 3 to 5 (`licencas_conflito_posto`, `licencas_conflito_antiguidade`). The
  sentence was copied from DL 100/1999 artigo 85.º n.º 3, where the spouse leave had a subsection of
  its own. The effects on the post and on seniority are not claimed as a defect: they depend on the
  second reading, and `efeitosLicenca` follows the first.
* `recusa_sem_sancao_disciplinar` (depends on the reading): artigo 230.º n.º 5 punishes a newspaper
  that refuses to publish the notice with "a sanção disciplinar correspondente ao crime de
  desobediência qualificada". Read literally, there is none for the newspaper: the sanctions of
  artigo 180.º apply only to public workers and heads of service. Read as "a pena correspondente",
  the words of the previous text (Lei 58/2008 artigo 67.º n.º 5), the sentence works
  (`penaDesobedienciaQualificada`).

## Left out
231 n.º 4, last part, and 238 n.º 1, last part (the remaining steps follow other articles); 241 n.º 1
definition of subordinate activity; 286 n.º 4 (the amount in case of suspension is set by regulation: the
function returns `none`); the contents of artigos 78.º and 79.º of the Estatuto da Aposentação, an input in
294-A, and 294-A n.º 6 (other regimes are preserved). 289 n.º 1 and 291 are open lists ("sem prejuízo de
outras formas", "nomeadamente").
-/

namespace Law.Acts.Lei_35_2014.P004
open Law Law.Date
open Law.Civil.GeralObrigacoes (addMonths addMonths_strict)
open Law.Prazos (Cal cpaEnd addC roll bizW mesesAntes)

/-! ## Counting -/

/-- Last day for an act: `n` days from `d`, counted under the CPA (business days, `d` excluded). Day number. -/
def fim (C : Cal) (d : Date) (n : Nat) : Nat := cpaEnd C false d.toDays n

/-- The act of day `x` is done on or after the trigger `d` and within `n` days. -/
def emPrazo (C : Cal) (d : Date) (n : Nat) (x : Date) : Bool :=
  decide (d.toDays ≤ x.toDays) && decide (x.toDays ≤ fim C d n)

/-- Last day for an act to be done within one year of `d`, moved to the next open day. Day number. -/
def fimAno (C : Cal) (d : Date) : Nat := roll C.opn (addMonths d 12).toDays

/-- Notice given on `aviso` is at least `n` counted days before `alvo`: there are `n` of them from
the day of the notice, which counts, to the eve of `alvo`.

Source: Lei 35/2014 [decreto] art. 3; DL 4/2015 [anexo] art. 87 b), c) (vigor 1900-01-01), counted
back. -/
def comAntecedencia (C : Cal) (aviso alvo : Date) (n : Nat) : Bool :=
  decide (addC C.biz (aviso.toDays - 1) n < alvo.toDays)

/-- One day ahead of Monday 16 March 2026 is Friday the 13th, not Sunday the 15th; one day ahead of
Saturday the 14th is also Friday the 13th. -/
example :
    comAntecedencia Law.Prazos.pt ⟨2026, 3, 15⟩ ⟨2026, 3, 16⟩ 1 = false ∧
    comAntecedencia Law.Prazos.pt ⟨2026, 3, 13⟩ ⟨2026, 3, 16⟩ 1 = true ∧
    comAntecedencia Law.Prazos.pt ⟨2026, 3, 13⟩ ⟨2026, 3, 14⟩ 1 = true := by decide +kernel

/-- An "aviso prévio" of `n` days given on `aviso` is respected when the link ends on `ultimoDia`.
The period runs forward from the notice, whose day does not count, and `ultimoDia` is the last day
of the link, so it may be the `n`-th day itself. The first day without the link would have to be
later.

Source: Lei 35/2014 [decreto] art. 3; DL 4/2015 [anexo] art. 87 b), c) (vigor 1900-01-01). -/
def avisoPrevioCumprido (C : Cal) (aviso ultimoDia : Date) (n : Nat) : Bool :=
  decide (addC C.biz aviso.toDays n ≤ ultimoDia.toDays)

/-! ## Artigo 226.º: new evidence on appeal -/

/-- Who is behind the new evidence. -/
inductive OrigemProva
  | recorrente
  | membroGoverno

/-- Source: Lei 35/2014 [anexo] art. 226 n.os 1 e 2 (vigor 1900-01-01). The appellant may ask for new evidence or add documents only with the appeal and only if they could not have been requested or used in due time; the member of the Government may order new steps without that condition. -/
def provaAdmissivel (o : OrigemProva) (comRequerimento podiaAntes : Bool) : Bool :=
  match o with
  | .recorrente => comRequerimento && !podiaAntes
  | .membroGoverno => true

/-- Source: Lei 35/2014 [anexo] art. 226 n.º 3 (vigor 1900-01-01). Authorized or ordered within 5 days, started within the same period, finished by the date fixed by the member of the Government. -/
def diligenciasEmTempo (C : Cal) (recebido autorizada inicio conclusao fixado : Date) : Bool :=
  emPrazo C recebido 5 autorizada && emPrazo C autorizada 5 inicio && decide (conclusao ≤ fixado)

/-! ## Artigo 230.º: notices in a sindicância -/

/-- What the sindicante publishes at the start. -/
structure Publicidade where
  jornaisNacionais : Nat
  jornaisRegionais : Nat
  /-- Editais whose posting was requested from the police or administrative authorities. -/
  editaisRequisitados : Bool
  /-- The text says that anyone with a complaint may appear within the period set or complain in writing by post. -/
  declaraDireitoDeQueixa : Bool

/-- Source: Lei 35/2014 [anexo] art. 230 n.os 1 e 2 (vigor 1900-01-01). One national and one regional newspaper, plus editais, with the required statement. -/
def publicidadeRegular (p : Publicidade) : Bool :=
  decide (1 ≤ p.jornaisNacionais) && decide (1 ≤ p.jornaisRegionais) &&
    p.editaisRequisitados && p.declaraDireitoDeQueixa

/-- Source: Lei 35/2014 [anexo] art. 230 n.º 3 (vigor 1900-01-01). A written complaint must contain the full identification of the complainant; an oral one has no such rule here. -/
def queixaRegular (porEscrito identificacaoCompleta : Bool) : Bool := !porEscrito || identificacaoCompleta

/-- Source: Lei 35/2014 [anexo] art. 230 n.º 4 (vigor 1900-01-01). Within 48 hours (two days, CPA artigo 87.º e)) of receiving the complaint the complainant is notified of the day, time and place for statements. -/
def notificacaoQueixosoRegular (C : Cal) (rececao notificacao : Date) (marcaDiaHoraLocal : Bool) : Bool :=
  emPrazo C rececao 2 notificacao && marcaDiaHoraLocal

/-- Source: Lei 35/2014 [anexo] art. 230 n.º 5 (vigor 1900-01-01). Publication is compulsory for every newspaper to which the notice is sent; not publishing is the punishable refusal. (The sindicante documents the expense so that it can be paid.) -/
def recusaPunivel (remetido publicado : Bool) : Bool := remetido && !publicado

/-- Who could be given a disciplinary sanction. -/
inductive Pessoa
  | trabalhadorFuncoesPublicas
  | dirigente
  | periodico
  deriving DecidableEq

/-- The disciplinary sanctions of artigo 180.º. -/
inductive Sancao
  | repreensao | multa | suspensao | despedimentoOuDemissao | cessacaoComissao
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 180 n.os 1 e 2 (vigor 1900-01-01). To whom each disciplinary sanction applies: the four of n.º 1 to public workers (heads of service included), the ending of the comissão de serviço only to heads of service. -/
def sancaoAplicavel : Pessoa → Sancao → Bool
  | .trabalhadorFuncoesPublicas, .cessacaoComissao => false
  | .trabalhadorFuncoesPublicas, _ => true
  | .dirigente, _ => true
  | .periodico, _ => false

/-- Upper limits of an alternative criminal penalty. -/
structure Pena where
  prisaoMaxMeses : Nat
  multaMaxDias : Nat

/-- Source: DL 48/1995 [corpo] art. 348 n.º 2 (vigor 1900-01-01). Desobediência qualificada: prison up to 2 years or a fine of up to 240 days. This is what 230 n.º 5 means if "sanção disciplinar" is read as "pena", the word of Lei 58/2008 artigo 67.º n.º 5. -/
def penaDesobedienciaQualificada : Pena := ⟨24, 240⟩

/-- No disciplinary sanction of the LTFP can be applied to the newspaper that 230 n.º 5 wants to punish. -/
theorem recusa_sem_sancao_disciplinar (s : Sancao) : sancaoAplicavel .periodico s = false := by
  cases s <;> rfl

/-! ## Artigo 231.º: report of the inquiry or sindicância -/

/-- Source: Lei 35/2014 [anexo] art. 231 n.os 1 e 2 (vigor 1900-01-01). Days for the report: 10, or the total fixed by the entity that ordered the proceedings, up to 30, when complexity justifies it. -/
def diasRelatorio (complexo : Bool) (totalProrrogado : Option Nat) : Nat :=
  match totalProrrogado with
  | some n => if complexo then max 10 (min n 30) else 10
  | none => 10

/-- Source: Lei 35/2014 [anexo] art. 231 n.º 1 (vigor 1900-01-01). The report is made within the period, counted from the end of the instruction, and sent at once to the entity that ordered the proceedings. -/
def relatorioRegular (C : Cal) (complexo : Bool) (totalProrrogado : Option Nat)
    (fimInstrucao relatorio : Date) (remetidoImediatamente : Bool) : Bool :=
  emPrazo C fimInstrucao (diasRelatorio complexo totalProrrogado) relatorio && remetidoImediatamente

inductive TipoProcesso
  | inquerito
  | sindicancia
  deriving DecidableEq

/-- What follows the report. -/
inductive Seguimento
  /-- No infraction found. -/
  | semProcedimento
  /-- N.º 3: disciplinary proceedings are opened. -/
  | instauraProcedimentos
  /-- N.º 4: the inquiry is the instruction phase; last day (day number) for the accusation. -/
  | acusacaoAte (dia : Nat)

/-- Source: Lei 35/2014 [anexo] art. 231 n.os 3 e 4 (vigor 1900-01-01). If there are infractions the entity opens disciplinary proceedings; by its decision the inquiry may serve as instruction, and the accusation follows within 48 hours. -/
def seguimento (C : Cal) (haInfracoes : Bool) (decisaoServeDeInstrucao : Option Date) : Seguimento :=
  if haInfracoes then
    match decisaoServeDeInstrucao with
    | some d => .acusacaoAte (fim C d 2)
    | none => .instauraProcedimentos
  else .semProcedimento

/-- Source: Lei 35/2014 [anexo] art. 231 n.º 5 (vigor 1900-01-01). The right of the workers concerned to appoint a lawyer at any time is stated for inquiries. -/
def podeConstituirAdvogado (t : TipoProcesso) : Bool := decide (t = .inquerito)

/-! ## Artigos 237.º e 238.º: review of disciplinary proceedings -/

/-- Source: Lei 35/2014 [anexo] art. 237 n.º 1 (vigor 1900-01-01). The entity that applied the sanction decides within 30 days of receiving the request whether to grant the review. -/
def decisaoRevisaoEmTempo (C : Cal) (recebido decisao : Date) : Bool := emPrazo C recebido 30 decisao

/-- Source: Lei 35/2014 [anexo] art. 237 n.º 2 (vigor 1900-01-01). The order that refuses the review can be challenged under the CPTA. -/
def despachoImpugnavel (concedeRevisao : Bool) : Bool := !concedeRevisao

/-- Source: Lei 35/2014 [anexo] art. 238 n.º 1 (vigor 1900-01-01). When granted: request and order joined to the file, an instructor different from the first, and 10 to 20 days for the worker to answer in writing. Instructors are identified by numbers. -/
def tramitesRevisaoRegulares (concedida apensos : Bool) (primeiroInstrutor novoInstrutor diasResposta : Nat) : Bool :=
  concedida && apensos && decide (novoInstrutor ≠ primeiroInstrutor) &&
    decide (10 ≤ diasResposta) && decide (diasResposta ≤ 20)

/-- Source: Lei 35/2014 [anexo] art. 238 n.º 2 (vigor 1900-01-01). A pending review does not suspend the sanction: whether it is being served does not depend on the review. -/
def sancaoContinuaACumprirSe (emCumprimento _revisaoPendente : Bool) : Bool := emCumprimento

/-! ## Artigos 241.º e 243.º: cedência de interesse público -/

/-- The employer with which the worker has the original vínculo. -/
inductive Origem
  /-- Public employer covered by the LTFP. -/
  | publico
  /-- Employer outside the scope of the LTFP. -/
  | externo
  deriving DecidableEq

/-- An agreement: worker's employer and the employer that receives the worker, plus the consents. -/
structure AcordoCedencia where
  origem : Origem
  destino : Origem
  acordoEntreEmpregadores : Bool
  aceitacaoTrabalhador : Bool
  /-- Member of the Government with direction, superintendence or tutela over the public employer. -/
  autorizacaoTutela : Bool
  autorizacaoFinancas : Bool
  autorizacaoAdministracaoPublica : Bool

/-- Source: Lei 35/2014 [anexo] art. 241 n.os 1 e 2 (vigor 1900-01-01). One side is a public employer and the other is outside the LTFP; the worker accepts; the supervising member of the Government authorizes and, for a worker coming from outside, also those for finance and public administration. -/
def cedenciaValida (a : AcordoCedencia) : Bool :=
  decide (a.origem ≠ a.destino) && a.acordoEntreEmpregadores && a.aceitacaoTrabalhador && a.autorizacaoTutela &&
    (match a.origem with
     | .externo => a.autorizacaoFinancas && a.autorizacaoAdministracaoPublica
     | .publico => true)

/-- Source: Lei 35/2014 [anexo] art. 241 n.º 3 (vigor 1900-01-01). The vínculo of a public worker is suspended unless the law says otherwise. For a worker from outside the article is silent (`none`). -/
def suspendeVinculo (o : Origem) (disposicaoLegalContraria : Bool) : Option Bool :=
  match o with
  | .publico => some (!disposicaoLegalContraria)
  | .externo => none

/-- Source: Lei 35/2014 [anexo] art. 241 n.º 4 (vigor 1900-01-01). A worker who was ceded to an entity and returned cannot be ceded to the same one during the next year. `regressoDaMesma` is the date of that return, if any. -/
def novaCedenciaPermitida (regressoDaMesma : Option Date) (inicio : Date) : Bool :=
  match regressoDaMesma with
  | some r => decide (addMonths r 12 < inicio)
  | none => true

/-- The parties who can end the agreement. -/
inductive ParteCedencia
  | cedente | cessionario | trabalhador

/-- Any party, worker included, can end the agreement at any time «com aviso prévio de 30 dias». The
period runs from the notice, and `cessacao` is the last day of the agreement.

Source: Lei 35/2014 [anexo] art. 241 n.º 5 (vigor 1900-01-01). -/
def cessacaoCedenciaRegular (C : Cal) (_iniciativa : ParteCedencia) (aviso cessacao : Date) : Bool :=
  avisoPrevioCumprido C aviso cessacao 30

/-- Which rules on suspension for prolonged impediment apply. -/
inductive RegimeSuspensao
  | ltfp | codigoTrabalho

/-- Source: Lei 35/2014 [anexo] art. 241 n.º 6 (vigor 1900-01-01). If the vínculo was suspended, the end of the agreement has the effects of suspension for prolonged impediment in the LTFP or in the Código do Trabalho, according to the original vínculo. -/
def efeitosCessacao (vinculoSuspenso : Bool) (o : Origem) : Option RegimeSuspensao :=
  if vinculoSuspenso then some (match o with | .publico => .ltfp | .externo => .codigoTrabalho) else none

/-- Source: Lei 35/2014 [anexo] art. 243 n.º 1 (vigor 1900-01-01). Maximum duration in months of a cedência to a public employer: 12, or none (indeterminate) for a cargo or for a service that cannot have permanent employment relations. -/
def duracaoMaximaCedencia (paraCargo servicoSemVinculosPermanentes : Bool) : Option Nat :=
  if paraCargo || servicoSemVinculosPermanentes then none else some 12

/-- Source: Lei 35/2014 [anexo] art. 243 n.º 1 (vigor 1900-01-01). The end date respects the maximum duration. -/
def duracaoCedenciaRegular (paraCargo servicoSemVinculosPermanentes : Bool) (inicio termo : Date) : Bool :=
  match duracaoMaximaCedencia paraCargo servicoSemVinculosPermanentes with
  | some m => decide (termo ≤ addMonths inicio m)
  | none => true

/-- Source: Lei 35/2014 [anexo] art. 243 n.os 2 e 3 (vigor 1900-01-01). Duties in the service need a vínculo de emprego público, which lapses when the cedência ends. -/
def vinculoNoDestinoVigente (constituido cedenciaExtinta : Bool) : Bool := constituido && !cedenciaExtinta

/-- The duties to be performed. -/
inductive FuncoesCedencia
  /-- A cargo; `dirigente` if it is a management post. -/
  | cargo (dirigente : Bool)
  /-- A category and activity, with the academic or professional area where indispensable. -/
  | categoria (indicaAtividade areaImprescindivel indicaArea : Bool)

/-- Source: Lei 35/2014 [anexo] art. 243 n.os 4 e 5 (vigor 1900-01-01). The duties match a cargo, or a category, activity and (where indispensable) area of training; for a management post the legal recruitment requirements and procedures come first. -/
def funcoesRegulares (f : FuncoesCedencia) (recrutamentoDirigenteObservado : Bool) : Bool :=
  match f with
  | .cargo dirigente => !dirigente || recrutamentoDirigenteObservado
  | .categoria atividade imprescindivel area => atividade && (!imprescindivel || area)

/-! ## Artigo 278.º: suspension for an impediment of the worker -/

/-- An impediment that is still going on. -/
structure Impedimento where
  inicio : Date
  imputavelAoTrabalhador : Bool
  /-- N.º 4: the law provides for suspension in this case of imputable impediment. -/
  casoPrevistoNaLei : Bool
  /-- Since when it is foreseeable that it will last more than one month. -/
  previsivelDesde : Option Date
  /-- Since when it is certain that it is permanent. -/
  definitivoDesde : Option Date

inductive EstadoVinculo
  | ativo | suspenso | extinto
  deriving DecidableEq

/-- `t` is known and is not after `hoje`. -/
def ocorreu (t : Option Date) (hoje : Date) : Bool :=
  match t with
  | some d => decide (d ≤ hoje)
  | none => false

/-- Source: Lei 35/2014 [anexo] art. 278 (vigor 1900-01-01). State of the vínculo on day `hoje` of an ongoing impediment: extinct once it is certain to be permanent; suspended, if not imputable, after one month or as soon as a longer duration is foreseeable; if imputable, only where the law says so. -/
def estado (i : Impedimento) (hoje : Date) : EstadoVinculo :=
  if ocorreu i.definitivoDesde hoje then .extinto
  else if i.imputavelAoTrabalhador then (if i.casoPrevistoNaLei then .suspenso else .ativo)
  else if decide (addMonths i.inicio 1 < hoje) || ocorreu i.previsivelDesde hoje then .suspenso
  else .ativo

def EstadoVinculo.grau : EstadoVinculo → Nat
  | .ativo => 0 | .suspenso => 1 | .extinto => 2

theorem ocorreu_mono {t : Option Date} {a b : Date} (h : a ≤ b) (ha : ocorreu t a = true) : ocorreu t b = true := by
  cases t with
  | none => simp [ocorreu] at ha
  | some d =>
    simp only [ocorreu, decide_eq_true_eq] at *
    exact Nat.le_trans (show d.key ≤ a.key from ha) (show a.key ≤ b.key from h)

/-- While the impediment lasts the state only moves forward: active, suspended, extinct. -/
theorem estado_mono (i : Impedimento) {a b : Date} (h : a ≤ b) : (estado i a).grau ≤ (estado i b).grau := by
  have h1 := @ocorreu_mono i.definitivoDesde a b h
  have h2 := @ocorreu_mono i.previsivelDesde a b h
  have h3 : addMonths i.inicio 1 < a → addMonths i.inicio 1 < b := fun hx =>
    Nat.lt_of_lt_of_le (show (addMonths i.inicio 1).key < a.key from hx) (show a.key ≤ b.key from h)
  unfold estado
  cases hb : ocorreu i.definitivoDesde b
  · have ha : ocorreu i.definitivoDesde a = false := by
      cases hx : ocorreu i.definitivoDesde a
      · rfl
      · rw [h1 hx] at hb; cases hb
    rw [ha]
    cases i.imputavelAoTrabalhador
    · cases hp : ocorreu i.previsivelDesde a
      · by_cases hm : addMonths i.inicio 1 < a
        · simp [hm, h3 hm]
        · simp [hm, EstadoVinculo.grau]
      · simp [h2 hp]
    · simp
  · simp only [if_true]
    cases (if ocorreu i.definitivoDesde a then EstadoVinculo.extinto
      else if i.imputavelAoTrabalhador then (if i.casoPrevistoNaLei then .suspenso else .ativo)
      else if decide (addMonths i.inicio 1 < a) || ocorreu i.previsivelDesde a then .suspenso
      else .ativo) <;> decide

/-! ## Artigo 280.º: granting and refusing unpaid leave -/

/-- A request for unpaid leave. -/
structure PedidoLicenca where
  /-- N.º 2: training course by or under a school or training institution, approved specific programme under its pedagogical control, or course at a school. -/
  paraFormacao : Bool
  duracaoDias : Nat
  requerimento : Date
  inicio : Date
  /-- Date of the last adequate training or leave for the same purpose given to the worker, if any. -/
  ultimaFormacaoOuLicenca : Option Date
  /-- Start of seniority in the service. -/
  antiguidadeDesde : Date
  /-- Holder of a management post who leads multidisciplinary teams. -/
  dirigenteDeEquipas : Bool
  /-- Grade of functional complexity of the career or category (1 to 3). -/
  grauComplexidade : Nat
  /-- The worker can be replaced during the leave without serious harm to the service. -/
  substituivelSemPrejuizoSerio : Bool

/-- Source: Lei 35/2014 [anexo] art. 280 n.º 4 (vigor 1900-01-01). A leave is long when it exceeds 60 days. -/
def longaDuracao (dias : Nat) : Bool := decide (60 < dias)

/-- Source: Lei 35/2014 [anexo] art. 280 n.º 3 (vigor 1900-01-01). Grounds on which the employer may refuse the training leave, judged on the day `decisao`: a) training or leave in the last 24 months; b) less than three years in the service; c) less than 90 days between request and start; d) managers of teams and grade 3 staff who cannot be replaced without serious harm. -/
def podeRecusar (C : Cal) (p : PedidoLicenca) (decisao : Date) : Bool :=
  (match p.ultimaFormacaoOuLicenca with
   | some f => decide (decisao ≤ addMonths f 24)
   | none => false) ||
  decide (decisao < addMonths p.antiguidadeDesde 36) ||
  !comAntecedencia C p.requerimento p.inicio 90 ||
  ((p.dirigenteDeEquipas || decide (p.grauComplexidade = 3)) && !p.substituivelSemPrejuizoSerio)

inductive PosicaoTrabalhador
  /-- N.º 1: the employer may grant the leave. -/
  | dependeDoEmpregador
  /-- N.º 2 with a ground of n.º 3: the employer may refuse. -/
  | direitoRecusavel
  /-- N.º 2 without any ground of refusal. -/
  | direito
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 280 n.os 1 a 3 (vigor 1900-01-01). The worker has a right only to long leave for training; every other leave depends on the employer. Special law and collective agreements are not modelled. -/
def posicao (C : Cal) (p : PedidoLicenca) (decisao : Date) : PosicaoTrabalhador :=
  if p.paraFormacao && longaDuracao p.duracaoDias then
    if podeRecusar C p decisao then .direitoRecusavel else .direito
  else .dependeDoEmpregador

/-- Five weekdays after any day are at least five calendar days; `j + 1 + 5q` weekdays take `q` weeks more. -/
theorem uteis_min (C : Cal) (s j q : Nat) : s + (j + 1) + 7 * q ≤ addC C.biz s (j + 1 + 5 * q) := by
  have h1 := Law.Prazos.addC_sub C.biz bizW (Law.Prazos.biz_sub_bizW C) s (j + 1 + 5 * q)
  have h2 := Law.Prazos.bizW_mul s q j
  have h3 := Law.Prazos.addC_ge bizW s (j + 1)
  omega

/-- Because periods of the LTFP run in business days, the 90 days of 280 n.º 3 c) are at least 124 calendar days: a request made 123 days before the start can be refused. Holds for every calendar of holidays. -/
theorem antecedencia_90_sao_124 (C : Cal) (p : PedidoLicenca) (decisao : Date)
    (h : p.inicio.toDays < p.requerimento.toDays + 124) : podeRecusar C p decisao = true := by
  have hm := uteis_min C (p.requerimento.toDays - 1) 4 17
  have : comAntecedencia C p.requerimento p.inicio 90 = false := by
    simp only [comAntecedencia, decide_eq_false_iff_not]
    have e : 4 + 1 + 5 * 17 = 90 := rfl
    rw [e] at hm; omega
  simp [podeRecusar, this]

/-! ## Artigos 281.º e 282.º: effects of unpaid leave and spouse leave -/

/-- Grounds of leave that artigo 281.º tells apart. -/
inductive TipoLicenca
  /-- To accompany a spouse posted abroad (artigo 282.º). -/
  | conjuge
  /-- Work in an international body (artigo 283.º). -/
  | organismoInternacional
  /-- Other leave based on public interest. -/
  | interessePublico
  | outra
  deriving DecidableEq

/-- A granted leave. `fimConcedido` is the day after its last day, as granted. -/
structure Licenca where
  tipo : TipoLicenca
  inicio : Date
  fimConcedido : Date

def Licenca.menosDe (l : Licenca) (meses : Nat) : Bool := decide (l.fimConcedido < addMonths l.inicio meses)

/-- Source: Lei 35/2014 [anexo] art. 281 n.os 2 e 3 (vigor 1900-01-01). Leave time does not count for seniority, except in spouse, international and public interest leave. Artigo 281.º alone, before 282 n.º 3. -/
def contaAntiguidade281 (l : Licenca) : Bool := decide (l.tipo ≠ .outra)

/-- Source: Lei 35/2014 [anexo] art. 281 n.os 4 e 5 (vigor 1900-01-01). The worker has a right to a post in the service at the end of a leave of less than one year or of one of the three special kinds. Artigo 281.º alone, before 282 n.º 3. -/
def direitoAoPosto281 (l : Licenca) : Bool := l.menosDe 12 || decide (l.tipo ≠ .outra)

/-- Source: Lei 35/2014 [anexo] art. 282 n.º 3 (vigor 1900-01-01). The sentence on "licença prevista na presente subsecção": n.os 3 and 4 of 281 (seniority and post) if granted for less than two years, n.º 5 (neither) if for two years or more. -/
def regra282n3 (l : Licenca) : Bool := l.menosDe 24

/-- What a leave does to the vínculo. -/
structure EfeitosLicenca where
  /-- The vínculo is suspended, with the effects of 277 n.os 1 and 3. -/
  suspende : Bool
  /-- The time counts for seniority and the worker may go on paying to ADSE, on the pay at the start of the leave. -/
  contaAntiguidadeEDescontos : Bool
  /-- A post in the service is guaranteed at the end. -/
  direitoAoPosto : Bool
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 281 (vigor 1900-01-01). Effects of a leave, with 282 n.º 3 applied only to spouse leave. An early return never has a guaranteed post (n.º 6). -/
def efeitosLicenca (l : Licenca) (regressoAntecipado : Bool) : EfeitosLicenca where
  suspende := true
  contaAntiguidadeEDescontos := match l.tipo with
    | .conjuge => regra282n3 l
    | _ => contaAntiguidade281 l
  direitoAoPosto := !regressoAntecipado && (match l.tipo with
    | .conjuge => regra282n3 l
    | _ => direitoAoPosto281 l)

inductive Regresso
  | ocupaPosto
  /-- Waits for a free post in the staff plan; may apply to competitions of other services. -/
  | aguardaPosto
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 281 n.os 5 e 6 (vigor 1900-01-01). Return to work: without a guaranteed post and with the old one taken, the worker waits for a free post. -/
def regressoDaLicenca (l : Licenca) (regressoAntecipado postoOcupado : Bool) : Regresso :=
  if !(efeitosLicenca l regressoAntecipado).direitoAoPosto && postoOcupado then .aguardaPosto else .ocupaPosto

theorem menosDe_12_24 (l : Licenca) (h : l.menosDe 12 = true) : l.menosDe 24 = true := by
  simp only [Licenca.menosDe, decide_eq_true_eq] at *
  exact Nat.lt_trans (show l.fimConcedido.key < (addMonths l.inicio 12).key from h)
    (show (addMonths l.inicio 12).key < (addMonths l.inicio 24).key from addMonths_strict l.inicio (by decide))

/-- Read literally ("presente subsecção"), 282 n.º 3 gives a different answer from 281 n.os 4 and 5 on the right to a post exactly for special leave of two years or more and for ordinary leave from one year to less than two. -/
theorem licencas_conflito_posto (l : Licenca) :
    regra282n3 l ≠ direitoAoPosto281 l ↔
      (l.tipo ≠ .outra ∧ l.menosDe 24 = false) ∨
      (l.tipo = .outra ∧ l.menosDe 12 = false ∧ l.menosDe 24 = true) := by
  have h := menosDe_12_24 l
  unfold regra282n3 direitoAoPosto281
  by_cases ht : l.tipo = .outra <;> cases h1 : l.menosDe 12 <;> cases h2 : l.menosDe 24 <;> simp_all

/-- The same for seniority (281 n.os 2 and 3): the conflict covers special leave of two years or more and every ordinary leave of less than two. -/
theorem licencas_conflito_antiguidade (l : Licenca) :
    regra282n3 l ≠ contaAntiguidade281 l ↔
      (l.tipo ≠ .outra ∧ l.menosDe 24 = false) ∨ (l.tipo = .outra ∧ l.menosDe 24 = true) := by
  unfold regra282n3 contaAntiguidade281
  by_cases ht : l.tipo = .outra <;> cases h2 : l.menosDe 24 <;> simp_all

/-- Returning early is worse than staying to the end: whenever the post was guaranteed and has been taken, the worker who completes the leave gets a post and the one who comes back early waits. -/
theorem regresso_antecipado_perde_posto (l : Licenca) (h : (efeitosLicenca l false).direitoAoPosto = true) :
    regressoDaLicenca l false true = .ocupaPosto ∧ regressoDaLicenca l true true = .aguardaPosto := by
  constructor
  · simp [regressoDaLicenca, h]
  · simp [regressoDaLicenca, efeitosLicenca]

/-- The posting of the spouse abroad. -/
structure Colocacao where
  /-- Days of the posting; `none` if indeterminate. -/
  duracaoDias : Option Nat
  /-- Mission of defence or representation of the country's interests. -/
  missaoDoPais : Bool
  /-- International organization of which Portugal is a member. -/
  organizacaoInternacional : Bool

/-- Source: Lei 35/2014 [anexo] art. 282 n.os 1 e 2 (vigor 1900-01-01). Right to the leave: spouse (public worker or not) posted for more than 90 days or without term, in one of the two kinds of mission; granted on a reasoned request. -/
def direitoLicencaConjuge (c : Colocacao) (requerimentoFundamentado : Bool) : Bool :=
  (match c.duracaoDias with | some d => decide (90 < d) | none => true) &&
    (c.missaoDoPais || c.organizacaoInternacional) && requerimentoFundamentado

/-- Source: Lei 35/2014 [anexo] art. 282 n.º 4 (vigor 1900-01-01). The leave lasts as long as the posting. It may start later if the worker alleges convenience, and end earlier if the worker asks. -/
def periodoLicencaConjugeRegular (inicioColocacao fimColocacao inicio termo : Date)
    (alegaConveniencia pedeRegressoAntecipado : Bool) : Bool :=
  (decide (inicio = inicioColocacao) || (alegaConveniencia && decide (inicioColocacao < inicio))) &&
  (decide (termo = fimColocacao) || (pedeRegressoAntecipado && decide (termo < fimColocacao)))

inductive Modalidade
  | contrato | nomeacao | comissaoServico
  deriving DecidableEq

inductive DestinoVinculo
  | regressa
  /-- Presumed wish to end the vínculo by denúncia (contract). -/
  | presumeDenuncia
  /-- Presumed wish to end the vínculo by exoneração (nomeação). -/
  | presumeExoneracao
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 282 n.os 5 e 6 (vigor 1900-01-01). After the posting ends the worker has 90 days to ask to return; otherwise the wish to end the vínculo is presumed, by exoneração for nomeação and denúncia otherwise (artigo 303.º). -/
def aposColocacao (C : Cal) (m : Modalidade) (fimColocacao : Date) (pedido : Option Date) : DestinoVinculo :=
  let presumido := if m = .nomeacao then .presumeExoneracao else .presumeDenuncia
  match pedido with
  | some p => if p.toDays ≤ fim C fimColocacao 90 then .regressa else presumido
  | none => presumido

/-! ## Artigos 284.º e 286.º: pré-reforma -/

inductive TipoPreReforma
  | reducao | suspensao
  deriving DecidableEq

/-- An agreement of pré-reforma. -/
structure AcordoPreReforma where
  tipo : TipoPreReforma
  nascimento : Date
  acordoDasPartes : Bool
  autorizacaoFinancas : Bool
  autorizacaoAdministracaoPublica : Bool
  /-- a) start date, if stated. -/
  dataInicio : Option Date
  /-- b) amount of the benefit, if stated. -/
  montante : Option Cents
  /-- c) organization of working time stated. -/
  indicaOrganizacaoTempo : Bool

/-- Source: Lei 35/2014 [anexo] art. 284 n.os 1 a 3 (vigor 1900-01-01). Worker aged 55 or more at the start, agreement, prior authorization by finance and public administration, and the required contents; the organization of working time only in case of reduction. -/
def preReformaValida (a : AcordoPreReforma) : Bool :=
  a.acordoDasPartes && a.autorizacaoFinancas && a.autorizacaoAdministracaoPublica && a.montante.isSome &&
  (match a.dataInicio with
   | some d => decide (addMonths a.nascimento (12 * 55) ≤ d)
   | none => false) &&
  (decide (a.tipo = .suspensao) || a.indicaOrganizacaoTempo)

inductive Instituicao
  | segurancaSocial | caixaGeralAposentacoes
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 284 n.º 4 (vigor 1900-01-01). The employer sends the agreement to social security (or to the CGA, where that is the case) together with the pay sheet of the month in which it takes effect. The sheet is given by year and month. -/
def remessaRegular (inscritoCGA : Bool) (entradaEmVigor : Date) (para : Instituicao) (anoFolha mesFolha : Nat) : Bool :=
  decide (para = if inscritoCGA then .caixaGeralAposentacoes else .segurancaSocial) &&
    decide (anoFolha = entradaEmVigor.y) && decide (mesFolha = entradaEmVigor.m)

/-- Source: Lei 35/2014 [anexo] art. 286 n.os 1 e 4 (vigor 1900-01-01). Monthly benefit in case of reduction: last pay in proportion to the weekly hours agreed, in units of 1/`horasNormais` cent. In case of suspension the rule is in a decreto regulamentar (`none`). -/
def prestacaoPreReforma (t : TipoPreReforma) (ultimaRemuneracao : Cents) (horasAcordadas : Nat) : Option Int :=
  match t with
  | .reducao => some (ultimaRemuneracao * horasAcordadas)
  | .suspensao => none

/-- Source: Lei 35/2014 [anexo] art. 286 n.º 2 (vigor 1900-01-01). Yearly update of the benefit by the percentage `r` of the pay rise the worker would have had in full service. Result in 1/100000 of the unit of `prestacao`. -/
def prestacaoAtualizada (prestacao : Int) (r : Rate) : Int := prestacao * (100000 + r)

/-- What the worker may do when the benefit is not paid. -/
inductive ReacaoMora
  /-- Return to full service, keeping seniority. -/
  | retomaPlenoExercicio
  /-- End the contract with the indemnity of 287 n.os 2 and 3, in cents. -/
  | resolveContrato (indemnizacao : Cents)

/-- Source: Lei 35/2014 [anexo] art. 286 n.º 3 (vigor 1900-01-01). If mora lasts more than 30 days the worker chooses between full service and ending the contract, with an indemnity equal to the benefits due until the legal retirement age, at the amount of the last benefit (287 n.os 2 and 3). -/
def reacoesMora (diasMora : Nat) (ultimaPrestacao : Cents) (mesesAteIdadeReforma : Nat) : List ReacaoMora :=
  if 30 < diasMora then [.retomaPlenoExercicio, .resolveContrato (ultimaPrestacao * mesesAteIdadeReforma)] else []

/-! ## Artigo 289.º: ways of ending the vínculo -/

inductive CausaExtincao
  | caducidade | acordo | motivosDisciplinares | trabalhadorComAvisoPrevio | trabalhadorComJustaCausa
  /-- Denúncia of the comissão de serviço, by the worker or the employer. -/
  | denunciaComissao
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 289 n.os 1 e 3 (vigor 2017-06-01). Five causes are common to every vínculo; denúncia by either party is specific to the comissão de serviço. Other forms may exist in other provisions. -/
def causaPrevista (m : Modalidade) (c : CausaExtincao) : Bool :=
  match c with
  | .denunciaComissao => decide (m = .comissaoServico)
  | _ => true

/-- Source: Lei 35/2014 [anexo] art. 289 n.º 4 (vigor 2017-06-01). Notice for the denúncia of a comissão de serviço: the one fixed by another legal provision, or at least 30 days. -/
def denunciaComissaoRegular (C : Cal) (prazoLegalDiverso : Option Nat) (aviso cessacao : Date) : Bool :=
  comAntecedencia C aviso cessacao (prazoLegalDiverso.getD 30)

/-! ## Artigos 291.º e 292.º: caducidade -/

/-- Facts that make the vínculo lapse. -/
structure FactosCaducidade where
  /-- Term of the vínculo, if it has one. -/
  termo : Option Date
  /-- Date of a supervening, absolute and permanent impossibility of working. -/
  impossibilidade : Option Date
  nascimento : Date
  /-- When the employer learned of the retirement for old age or invalidity. -/
  reformaConhecidaEmpregador : Option Date
  /-- When the worker learned of it. -/
  reformaConhecidaTrabalhador : Option Date

/-- The 70th birthday, as a day number. -/
def setentaAnos (nascimento : Date) : Nat := (addMonths nascimento (12 * 70)).toDays

/-- Source: Lei 35/2014 [anexo] art. 292 n.º 2 (vigor 2019-02-01). Lapse by retirement happens once 30 days have passed since both parties know of it. Day number; `none` while one of them does not know. -/
def caducidadePorReforma (C : Cal) (f : FactosCaducidade) : Option Nat :=
  match f.reformaConhecidaEmpregador, f.reformaConhecidaTrabalhador with
  | some e, some t => some (addC C.biz (max e.toDays t.toDays) 30)
  | _, _ => none

/-- The earlier of a day and a possible day. -/
def antes (o : Option Nat) (n : Nat) : Nat := match o with | some d => min d n | none => n

/-- Source: Lei 35/2014 [anexo] art. 291 (vigor 2019-02-01). Day on which the vínculo lapses: the first of a) its term, b) the impossibility, c) retirement or the 70th birthday. Staying on after 70 needs the new vínculo of 294-A. -/
def diaCaducidade (C : Cal) (f : FactosCaducidade) : Nat :=
  antes (f.termo.map Date.toDays) (antes (f.impossibilidade.map Date.toDays)
    (antes (caducidadePorReforma C f) (setentaAnos f.nascimento)))

/-- Source: Lei 35/2014 [anexo] art. 292 n.º 1 (vigor 2019-02-01). Lapse by retirement or at 70, whichever comes first. -/
def caducidadeReformaOuIdade (C : Cal) (f : FactosCaducidade) : Nat :=
  antes (caducidadePorReforma C f) (setentaAnos f.nascimento)

theorem antes_le (o : Option Nat) (n : Nat) : antes o n ≤ n := by
  cases o with
  | none => exact Nat.le_refl _
  | some d => exact Nat.min_le_right d n

/-- No fact can keep the original vínculo alive beyond the 70th birthday. -/
theorem caducidade_ate_aos_70 (C : Cal) (f : FactosCaducidade) : diaCaducidade C f ≤ setentaAnos f.nascimento :=
  Nat.le_trans (antes_le _ _) (Nat.le_trans (antes_le _ _) (antes_le _ _))

/-- If one of the parties learns of the retirement less than 40 calendar days before the 70th birthday, the 30 (business) days never run out: the vínculo lapses on the birthday. -/
theorem reforma_conhecida_perto_dos_70 (C : Cal) (f : FactosCaducidade) (e t : Date)
    (he : f.reformaConhecidaEmpregador = some e) (ht : f.reformaConhecidaTrabalhador = some t)
    (h : setentaAnos f.nascimento < max e.toDays t.toDays + 40) :
    caducidadeReformaOuIdade C f = setentaAnos f.nascimento := by
  have hm := uteis_min C (max e.toDays t.toDays) 4 5
  have e30 : 4 + 1 + 5 * 5 = 30 := rfl
  rw [e30] at hm
  simp only [caducidadeReformaOuIdade, caducidadePorReforma, he, ht, antes]
  omega

/-! ## Artigo 294.º-A: staying on after 70 -/

/-- A request to stay on. -/
structure PedidoAos70 where
  nascimento : Date
  requerimento : Date
  /-- The wish is express and in writing, addressed to the employer. -/
  expressoPorEscrito : Bool
  /-- Holder of a vínculo governed by the LTFP who wants to keep the same duties. -/
  mesmasFuncoes : Bool
  interessePublicoExcecional : Bool
  /-- Conditions and authorization of artigos 78.º and 79.º of the Estatuto da Aposentação. -/
  autorizadoEstatutoAposentacao : Bool

/-- Source: Lei 35/2014 [anexo] art. 294-A n.º 1 (vigor 2019-02-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The request is made at least six months before the 70th
birthday. -/
def pedidoTempestivo (p : PedidoAos70) : Bool :=
  decide (p.requerimento ≤ mesesAntes (addMonths p.nascimento (12 * 70)) 6)

/-- Born on 28 February 1956: a request of 31 August 2025 is late, the last day was 28 August. -/
example : pedidoTempestivo
    ⟨⟨1956, 2, 28⟩, ⟨2025, 8, 31⟩, true, true, true, true⟩ = false := by decide

/-- Source: Lei 35/2014 [anexo] art. 294-A n.os 1 e 2 (vigor 2019-02-01). Conditions for staying on after retirement at 70. -/
def podeContinuar (p : PedidoAos70) : Bool :=
  p.interessePublicoExcecional && p.mesmasFuncoes && p.expressoPorEscrito && pedidoTempestivo p &&
    p.autorizadoEstatutoAposentacao

/-- The new vínculo. -/
inductive NovoVinculo
  | contratoTermoResolutivo | nomeacaoTransitoria | comissaoServico
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 294-A n.º 3 (vigor 2019-02-01). Type of the new vínculo: fixed-term contract for duties of artigo 7.º, transitional nomeação for those of artigo 8.º, comissão de serviço for cargos of artigo 9.º. -/
def novoVinculo : Modalidade → NovoVinculo
  | .contrato => .contratoTermoResolutivo
  | .nomeacao => .nomeacaoTransitoria
  | .comissaoServico => .comissaoServico

/-- Source: Lei 35/2014 [anexo] art. 294-A n.º 4 a) (vigor 2019-02-01). `n` consecutive terms of six months are allowed up to five years in all and, for a comissão de serviço, up to the maximum (in months) fixed for that comissão and its renewal. -/
def termosPermitidos (v : NovoVinculo) (maximoComissaoMeses : Option Nat) (n : Nat) : Bool :=
  decide (1 ≤ n) && decide (6 * n ≤ 60) &&
    (match v, maximoComissaoMeses with
     | .comissaoServico, some m => decide (6 * n ≤ m)
     | _, _ => true)

inductive Iniciativa
  | empregador | trabalhador

/-- Source: Lei 35/2014 [anexo] art. 294-A n.º 4 b) (vigor 2019-02-01). Notice of the lapse of the contract or nomeação and of the denúncia of the comissão: 30 days from the employer, 15 from the worker. -/
def avisoAos70 : Iniciativa → Nat
  | .empregador => 30
  | .trabalhador => 15

/-- Regular end of the new vínculo: notice in time, and no compensation is due (second component, in
cents). The lapse and the denúncia «ficam sujeitas a aviso prévio de 30 ou 15 dias»: the period runs
from the notice, and `cessacao` is the last day of the vínculo.

Source: Lei 35/2014 [anexo] art. 294-A n.º 4 b) e c) (vigor 2019-02-01). -/
def cessacaoAos70 (C : Cal) (i : Iniciativa) (aviso cessacao : Date) : Bool × Cents :=
  (avisoPrevioCumprido C aviso cessacao (avisoAos70 i), 0)

/-- Source: Lei 35/2014 [anexo] art. 294-A n.º 5 (vigor 2019-02-01). The regime may be extended to a retired person over 70 appointed in comissão de serviço to a management post, when Lei 2/2004 does not apply or allows the appointment without a competition. -/
def podeEstenderADirigente (reformadoComMaisDe70 comissaoEmCargoDirigente aplicaLei2_2004 dispensaConcurso : Bool) : Bool :=
  reformadoComMaisDe70 && comissaoEmCargoDirigente && (!aplicaLei2_2004 || dispensaConcurso)

/-- Source: Lei 35/2014 [anexo] art. 294-A n.º 7 (vigor 2019-02-01). Authorizations are published by extract in the 2nd series of the Diário da República, with their grounds. -/
def publicacaoRegular (extratoNa2aSerie identificaFundamentos : Bool) : Bool := extratoNa2aSerie && identificaFundamentos

/-- The new vínculo has at most ten terms of six months, whatever its type. -/
theorem no_maximo_dez_termos (v : NovoVinculo) (m : Option Nat) (n : Nat) (h : termosPermitidos v m n = true) :
    n ≤ 10 := by
  simp only [termosPermitidos, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ## Artigo 299.º: challenging the dismissal in court -/

/-- Source: Lei 35/2014 [anexo] art. 299 n.º 1 (vigor 1900-01-01). The action against the despedimento or demissão is brought within one year of the date on which the extinction takes effect. -/
def acaoTempestiva (C : Cal) (efeitos proposta : Date) : Bool := decide (proposta.toDays ≤ fimAno C efeitos)

/-- Source: Lei 35/2014 [anexo] art. 299 n.º 2 (vigor 1900-01-01). The interim measure to suspend the dismissal is requested within 30 days of the same date. -/
def cautelarTempestiva (C : Cal) (efeitos pedido : Date) : Bool := decide (pedido.toDays ≤ fim C efeitos 30)

/-! ## Artigo 300.º: consequences of an invalid dismissal -/

/-- Counted days (kind `c`) among the `k` days that end on day `b`. -/
def contadosAte (c : Nat → Bool) (b : Nat) : Nat → Nat
  | 0 => 0
  | k + 1 => contadosAte c b k + (if c (b - k) then 1 else 0)

/-- Counted days after day `a` up to and including day `b`. -/
def contados (c : Nat → Bool) (a b : Nat) : Nat := contadosAte c b (b - a)

theorem contadosAte_mono (c : Nat → Bool) (b : Nat) {j k : Nat} (h : j ≤ k) :
    contadosAte c b j ≤ contadosAte c b k := by
  induction k with
  | zero => have : j = 0 := by omega
            subst this; exact Nat.le_refl _
  | succ k ih =>
    rcases Nat.lt_or_eq_of_le h with h | h
    · have := ih (by omega); simp only [contadosAte]; omega
    · subst h; exact Nat.le_refl _

theorem contadosAte_le (c : Nat → Bool) (b k : Nat) : contadosAte c b k ≤ k := by
  induction k with
  | zero => exact Nat.le_refl _
  | succ k ih => simp only [contadosAte]; split <;> omega

theorem contados_seguidos (a b : Nat) : contados (fun _ => true) a b = b - a := by
  unfold contados
  generalize b - a = k
  induction k with
  | zero => rfl
  | succ k ih => simp only [contadosAte, ih, if_true]

theorem contadosAte_fim (c : Nat → Bool) (b k : Nat) :
    contadosAte c (b + 1) (k + 1) = contadosAte c b k + (if c (b + 1) then 1 else 0) := by
  induction k with
  | zero => simp [contadosAte]
  | succ k ih =>
    rw [contadosAte, ih, contadosAte, show b + 1 - (k + 1) = b - k by omega]
    omega

theorem contados_eq_uteisEntre (c : Nat → Bool) (a n : Nat) :
    contados c a (a + n) = Law.Prazos.uteisEntre c a (a + n) := by
  unfold contados Law.Prazos.uteisEntre
  rw [Nat.add_sub_cancel_left]
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [← Nat.add_assoc, contadosAte_fim, ih, List.range_succ, List.countP_append]
    simp [Nat.add_right_comm]

/-- A challenge on or before the last of `n` counted days has at most `n` of them behind it. -/
theorem contados_le_de_tempestiva (c : Nat → Bool) (a n b : Nat)
    (h : Law.Prazos.dentroDeUteis c a n b = true) : contados c a b ≤ n := by
  simp only [Law.Prazos.dentroDeUteis, decide_eq_true_eq] at h
  by_cases hb : b ≤ a
  · simp [contados, Nat.sub_eq_zero_of_le hb, contadosAte]
  · obtain ⟨k, rfl⟩ : ∃ k, b = a + k + 1 := ⟨b - a - 1, by omega⟩
    rw [Nat.add_sub_cancel, ← contados_eq_uteisEntre] at h
    have := contadosAte_fim c (a + k) k
    simp only [contados, Nat.add_sub_cancel_left] at h
    rw [contados, show a + k + 1 - a = k + 1 by omega, this]
    split <;> omega

/-- Source: Lei 35/2014 [anexo] art. 300 n.º 3 c) (vigor 1900-01-01). The pay of day `dia` is deducted: the challenge (`impugnacao`) did not come in the 30 days after the effects began, and the day lies in the stretch from then until 30 days before the challenge. Day numbers; `c` is the kind of day counted (`C.biz` under the CPA, every day in a continuous count). -/
def diaDeduzido (c : Nat → Bool) (efeitos impugnacao dia : Nat) : Bool :=
  decide (efeitos ≤ dia) && !Law.Prazos.dentroDeUteis c efeitos 30 impugnacao &&
    decide (30 < contados c dia impugnacao)

/-- Sum of `g` over the `n` days from `a`. -/
def somaDias (g : Nat → Cents) (a : Nat) : Nat → Cents
  | 0 => 0
  | n + 1 => somaDias g a n + g (a + n)

/-- Source: Lei 35/2014 [anexo] art. 300 n.os 2 e 3 (vigor 1900-01-01). Back pay for the worker: the pay `rem` of each day from the effects of the sanction to the final judgment, less c) the days before the late challenge, a) what the worker earned because of the extinction, and b) the unemployment benefit. -/
def salariosIntercalares (c : Nat → Bool) (rem : Nat → Cents) (efeitos impugnacao transito : Nat)
    (ganhosPelaExtincao subsidioDesemprego : Cents) : Cents :=
  somaDias (fun t => if diaDeduzido c efeitos impugnacao t then 0 else rem t) efeitos (transito - efeitos)
    - ganhosPelaExtincao - subsidioDesemprego

/-- What the service is ordered to do. -/
structure Condenacao where
  /-- 1 a): compensation for all pecuniary and non-pecuniary damage. -/
  danos : Cents
  /-- 1 b): the worker's present hypothetical situation is rebuilt, unless the indemnity of 301 was chosen. -/
  reconstituiSituacao : Bool
  /-- 2 and 3: back pay for the worker. -/
  remuneracoes : Cents
  /-- 3 b): amount the service hands over to social security. -/
  entregaSegurancaSocial : Cents

/-- Source: Lei 35/2014 [anexo] art. 300 (vigor 1900-01-01). Order against the service when the sanction is annulled or declared void (`none` otherwise). `optouIndemnizacao` is the choice of artigo 301.º, `recebeIndemnizacao`. -/
def condenacao300 (anulada optouIndemnizacao : Bool) (danos remuneracoes subsidioDesemprego : Cents) : Option Condenacao :=
  if anulada then some ⟨danos, !optouIndemnizacao, remuneracoes, subsidioDesemprego⟩ else none

/-- There is no cliff at the 30th day: if the challenge comes in time, no day lies more than 30 days before it, so the proviso of 300 n.º 3 c) only confirms what the stretch already says. Any way of counting days. -/
theorem ressalva_dos_30_dias_redundante (c : Nat → Bool) (e f t : Nat) :
    diaDeduzido c e f t = (decide (e ≤ t) && decide (30 < contados c t f)) := by
  unfold diaDeduzido
  by_cases he : e ≤ t
  · have hm : contados c t f ≤ contados c e f := contadosAte_mono c f (by omega)
    by_cases h30 : Law.Prazos.dentroDeUteis c e 30 f = true
    · have := contados_le_de_tempestiva c e 30 f h30
      have : ¬ 30 < contados c t f := by omega
      simp [h30, this]
    · simp [h30]
  · simp [he]

/-- Effects on Friday, 9 January 2026: the 30 working days end on Friday, 20 February. A challenge
on Saturday is late, but no day lies more than 30 working days before it, so no pay is deducted. -/
example :
    let dia := fun m d => Date.toDays ⟨2026, m, d⟩
    [dia 2 20, dia 2 21].map (Law.Prazos.dentroDeUteis Law.Prazos.calendario.biz (dia 1 9) 30) =
      [true, false] ∧
    diaDeduzido Law.Prazos.calendario.biz (dia 1 9) (dia 2 21) (dia 1 9) = false := by
  decide +kernel

/-- In continuous days, exactly the days more than 30 before the challenge are lost. -/
theorem deducao_dias_seguidos (e f t : Nat) :
    diaDeduzido (fun _ => true) e f t = true ↔ e ≤ t ∧ t + 30 < f := by
  rw [ressalva_dos_30_dias_redundante, contados_seguidos]
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Counting business days (artigo 3.º of the decree) never deducts a day that continuous counting would pay. -/
theorem deducao_uteis_favorece_trabalhador (c : Nat → Bool) (e f t : Nat) (h : diaDeduzido c e f t = true) :
    diaDeduzido (fun _ => true) e f t = true := by
  rw [ressalva_dos_30_dias_redundante] at *
  rw [contados_seguidos]
  simp only [Bool.and_eq_true, decide_eq_true_eq] at *
  have : contados c t f ≤ f - t := contadosAte_le c f _
  omega

/-! ## Artigo 301.º: indemnity instead of reinstatement -/

/-- Source: Lei 35/2014 [anexo] art. 301 n.os 1 e 5 (vigor 1900-01-01). The worker may choose the indemnity until the date of the judgment; the court is then bound by the choice. -/
def recebeIndemnizacao (opcao : Option Date) (decisao : Date) : Bool :=
  match opcao with
  | some o => decide (o ≤ decisao)
  | none => false

/-- Source: Lei 35/2014 [anexo] art. 301 n.os 2 e 4 (vigor 1900-01-01). Years that count: public service until the sanction took effect plus the days from then to the final judgment, a fraction counting as a year. -/
def anos301 (diasAteEfeitos diasAteTransito : Nat) : Nat := (diasAteEfeitos + diasAteTransito + 364) / 365

/-- The amount for `d` days of pay a year and `anos` years, with the floor of three months. In 1/30 cent. -/
def valor301 (d rb anos : Nat) : Nat := max (d * anos * rb) (90 * rb)

/-- Source: Lei 35/2014 [anexo] art. 301 n.º 2 (vigor 1900-01-01). Range within which the court fixes the indemnity: 15 to 45 days of base pay `rb` for each year or fraction, never less than three months. In 1/30 cent. -/
def faixa301 (rb anos : Nat) : Nat × Nat := (valor301 15 rb anos, valor301 45 rb anos)

/-- Source: Lei 35/2014 [anexo] art. 301 n.º 3 (vigor 1900-01-01). Supplement when the sanction was the end of the comissão de serviço: one month of base pay for each complete month left, a fraction (`dias` of 30) in proportion, at least three months. In 1/30 cent. -/
def acrescimoComissao (rb meses dias : Nat) : Nat := max ((30 * meses + dias) * rb) (90 * rb)

/-- Source: Lei 35/2014 [anexo] art. 301 n.os 2 e 3 (vigor 1900-01-01). Range of the total; `faltava` gives the months and days left in the comissão when the sanction was its cessation. In 1/30 cent. -/
def faixaTotal301 (rb anos : Nat) (faltava : Option (Nat × Nat)) : Nat × Nat :=
  let extra := match faltava with
    | some (m, d) => acrescimoComissao rb m d
    | none => 0
  ((faixa301 rb anos).1 + extra, (faixa301 rb anos).2 + extra)

/-- The court has no room to weigh the pay or the unlawfulness exactly when the service counted is up to two years: both ends of the range are the three-month floor. -/
theorem sem_margem_ate_2_anos (rb anos : Nat) (h : 0 < rb) :
    (faixa301 rb anos).1 = (faixa301 rb anos).2 ↔ anos ≤ 2 := by
  simp only [faixa301, valor301]
  constructor
  · intro he
    by_cases h2 : anos ≤ 2
    · exact h2
    · exfalso
      have a1 : 15 * anos * rb < 45 * anos * rb := Nat.mul_lt_mul_of_pos_right (by omega) h
      have a2 : 90 * rb < 45 * anos * rb := Nat.mul_lt_mul_of_pos_right (by omega) h
      omega
  · intro h2
    have a1 : 15 * anos * rb ≤ 90 * rb := Nat.mul_le_mul_right rb (by omega)
    have a2 : 45 * anos * rb ≤ 90 * rb := Nat.mul_le_mul_right rb (by omega)
    omega

/-- If the three-month minimum of n.º 3 were a minimum for the total, it would never matter, since n.º 2 already guarantees it. Hence the reading that it is a minimum for the supplement. -/
theorem acrescimo_minimo_do_total_redundante (d rb anos extra : Nat) :
    max (valor301 d rb anos + extra) (90 * rb) = valor301 d rb anos + extra := by
  unfold valor301; omega

/-! ## Artigos 308.º, 309.º e 310.º: the worker ends the vínculo for just cause -/

/-- Source: Lei 35/2014 [anexo] art. 308 (vigor 1900-01-01). The declaration is in writing, states the facts briefly, and is made within 30 days of knowing them; for the ground of 307 n.º 3 a) (legal duties incompatible with the vínculo) it is made as soon as possible. -/
def declaracaoRegular (C : Cal) (escrita indicaFactos obrigacoesLegaisIncompativeis logoQuePossivel : Bool)
    (conhecimento declaracao : Date) : Bool :=
  escrita && indicaFactos &&
    (if obrigacoesLegaisIncompativeis then logoQuePossivel else emPrazo C conhecimento 30 declaracao)

/-- The amount for `d` days of pay a year and `s` days of seniority (n.º 2: fractions in proportion), with the floor of three months and, for a fixed-term contract, that of the pay still to come (`vincendas`, cents). In 1/10950 cent. -/
def valor309 (d rb s : Nat) (vincendas : Option Nat) : Nat :=
  max (max (d * s * rb) (90 * 365 * rb)) (30 * 365 * vincendas.getD 0)

/-- Source: Lei 35/2014 [anexo] art. 309 (vigor 1900-01-01). Range of the indemnity: 30 to 60 days of base pay `rb` per year of seniority, only for the grounds of 307 n.º 2 (faults of the employer); `none` for the others. `s` is seniority in days, `vincendas` is given for fixed-term contracts. In 1/10950 cent. -/
def faixa309 (fundamento307n2 : Bool) (rb s : Nat) (vincendas : Option Nat) : Option (Nat × Nat) :=
  if fundamento307n2 then some (valor309 30 rb s vincendas, valor309 60 rb s vincendas) else none

/-- Without a fixed term, the range of 309 is a single value exactly up to 547 days of seniority (a year and a half). -/
theorem sem_margem_ate_ano_e_meio (rb s : Nat) (h : 0 < rb) :
    valor309 30 rb s none = valor309 60 rb s none ↔ s ≤ 547 := by
  simp only [valor309, Option.getD_none]
  constructor
  · intro he
    by_cases h2 : s ≤ 547
    · exact h2
    · exfalso
      have a1 : 30 * s * rb < 60 * s * rb := Nat.mul_lt_mul_of_pos_right (by omega) h
      have a2 : 90 * 365 * rb < 60 * s * rb := Nat.mul_lt_mul_of_pos_right (by omega) h
      omega
  · intro h2
    have a1 : 30 * s * rb ≤ 90 * 365 * rb := Nat.mul_le_mul_right rb (by omega)
    have a2 : 60 * s * rb ≤ 90 * 365 * rb := Nat.mul_le_mul_right rb (by omega)
    omega

/-- For the same whole number of years, both ends of the range of 309 are at least those of 301: leaving for the employer's fault pays no less than being unlawfully dismissed and giving up reinstatement (365 converts the units). -/
theorem justa_causa_nao_paga_menos (rb anos : Nat) :
    365 * (faixa301 rb anos).1 ≤ valor309 30 rb (365 * anos) none ∧
    365 * (faixa301 rb anos).2 ≤ valor309 60 rb (365 * anos) none := by
  have key : ∀ a b : Nat, a ≤ b → 365 * valor301 a rb anos ≤ valor309 b rb (365 * anos) none := by
    intro a b hab
    simp only [valor301, valor309, Option.getD_none]
    have e1 : b * (365 * anos) * rb = 365 * (b * anos * rb) := by
      rw [Nat.mul_left_comm b 365 anos, Nat.mul_assoc 365]
    have e2 : a * anos * rb ≤ b * anos * rb :=
      Nat.mul_le_mul_right rb (Nat.mul_le_mul_right anos hab)
    rw [e1]; omega
  exact ⟨key 15 30 (by decide), key 45 60 (by decide)⟩

/-- Source: Lei 35/2014 [anexo] art. 310 n.º 1 (vigor 1900-01-01). The employer sues within one year of the date of the declaration. -/
def acaoEmpregadorTempestiva (C : Cal) (declaracao proposta : Date) : Bool :=
  decide (proposta.toDays ≤ fimAno C declaracao)

/-- Source: Lei 35/2014 [anexo] art. 310 n.º 2 (vigor 1900-01-01). Only the facts stated in the declaration of 308 n.º 1 can justify the extinction. Facts are identified by numbers. -/
def factosAtendiveis (comunicados alegados : List Nat) : List Nat := alegados.filter (comunicados.contains ·)

/-- Source: Lei 35/2014 [anexo] art. 310 n.º 3 (vigor 1900-01-01). If the challenge rests on a fault in the procedure of 308 n.º 1, the worker may correct it until the end of the period to contest, and only once. -/
def podeCorrigirVicio (impugnadaPorVicioDeProcedimento jaCorrigiu : Bool) (correcao fimContestacao : Date) : Bool :=
  impugnadaPorVicioDeProcedimento && !jaCorrigiu && decide (correcao ≤ fimContestacao)

/-- What the vínculo requires as notice (artigos 304.º and 305.º). -/
inductive AvisoDevido
  /-- Contract without term; whether seniority in the service exceeds two years. -/
  | contratoSemTermo (maisDeDoisAnos : Bool)
  /-- Fixed-term contract; duration in complete months. -/
  | contratoATermo (duracao : Nat)
  | nomeacao
  /-- Recognized victim of domestic violence: no notice is due. -/
  | vitimaViolenciaDomestica

/-- Days of notice, from artigos 304.º n.os 1, 2 and 4 and 305.º n.os 1 and 2. -/
def diasAviso : AvisoDevido → Nat
  | .contratoSemTermo maisDeDoisAnos => if maisDeDoisAnos then 60 else 30
  | .contratoATermo duracao => Law.Trabalho.LTFP.denuncia304n2 duracao
  | .nomeacao => 30
  | .vitimaViolenciaDomestica => 0

/-- Source: Lei 35/2014 [anexo] art. 310 n.º 4 (vigor 1900-01-01). If just cause is not proved the employer is compensated for the loss suffered, at least the base pay of the missing notice (artigo 306.º). `prejuizos` in cents, result in 1/30 cent. -/
def indemnizacaoEmpregador (justaCausaProvada : Bool) (prejuizos rb : Nat) (a : AvisoDevido) : Nat :=
  if justaCausaProvada then 0
  else max (30 * prejuizos) (Law.Trabalho.LTFP.indemn306 (diasAviso a) 0 * rb)

/-! ## Artigo 316.º: absences of workers' representatives -/

inductive Representante
  /-- Elected to a structure of collective representation. -/
  | eleito
  | delegadoSindical

/-- An absence of a representative. -/
structure Ausencia where
  quem : Representante
  /-- Within the credit of hours (artigo 315.º). -/
  dentroDoCredito : Bool
  noDesempenhoDasFuncoes : Bool
  /-- Caused by necessary acts that cannot be postponed. -/
  atosNecessariosInadiaveis : Bool
  primeiroDia : Date
  /-- The absence could be foreseen. -/
  previsivel : Bool
  /-- Date of the written notice, by the worker or the structure, with the dates and number of days needed. -/
  comunicacao : Option Date

/-- Source: Lei 35/2014 [anexo] art. 316 n.º 3 (vigor 1900-01-01). Written notice one day ahead or, if the absence could not be foreseen, within the 48 hours (two days, CPA artigo 87.º e)) after its first day. -/
def comunicadaEmTempo (C : Cal) (a : Ausencia) : Bool :=
  match a.comunicacao with
  | none => false
  | some c =>
    if a.previsivel then comAntecedencia C c a.primeiroDia 1
    else decide (c.toDays ≤ fim C a.primeiroDia 2)

inductive Falta
  /-- Use of the credit of hours, outside artigo 316.º. -/
  | creditoDeHoras
  | justificada
  | injustificada
  deriving DecidableEq

/-- Source: Lei 35/2014 [anexo] art. 316 n.os 1, 2 e 4 (vigor 1900-01-01). Beyond the credit of hours, the absence of an elected representative in the exercise of the duties is justified; that of a union delegate only for necessary acts that cannot wait. Without notice in time it is unjustified. -/
def classifica (C : Cal) (a : Ausencia) : Falta :=
  if a.dentroDoCredito then .creditoDeHoras
  else if a.noDesempenhoDasFuncoes &&
      (match a.quem with | .eleito => true | .delegadoSindical => a.atosNecessariosInadiaveis) &&
      comunicadaEmTempo C a then .justificada
  else .injustificada

/-- Source: Lei 35/2014 [anexo] art. 316 n.os 1 e 2 (vigor 1900-01-01). Effects of a justified absence of this article: it counts as service (first component) except for pay (second component). `none` where the article gives no effect. -/
def efeitosFalta : Falta → Option (Bool × Bool)
  | .justificada => some (true, false)
  | _ => none

/-- "48 horas" counted under the CPA can last five days: for an unforeseen absence on Friday 4 December 2026 the notice may come until Wednesday 9 December, because the 8th is a holiday. -/
theorem quarenta_e_oito_horas_de_sexta :
    ofDays (fim Law.Prazos.pt ⟨2026, 12, 4⟩ 2) = ⟨2026, 12, 9⟩ := by decide +kernel

end Law.Acts.Lei_35_2014.P004
