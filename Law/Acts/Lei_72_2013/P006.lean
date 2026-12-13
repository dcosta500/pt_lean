import Law.Common
import Law.Prazos.Counting

/-!
# Código da Estrada (republished by Lei 72/2013): removed vehicles and the road contraordenação procedure

## Articles formalized
CE 165 (presumed abandonment), 167 (mortgage creditor), 169 (who processes and fines), 171 (identification of the
arguido), 171-A (no procedure), 172 (voluntary payment), 173 (deposit), 174 (unpaid sanctions), 175 (notification and
defence), 178 (postponement of a hearing of witnesses), 181 (contents of the decision), 182 (compliance), 185 (costs),
187-A (revision). Nothing is triaged.

## Modelling choices and readings
* Days are `Date.toDays` numbers; a calendar `Cal` gives the holidays and the days on which services are closed.
* "dias úteis" (`limiteUteis`): start day excluded, only business days count, and an end on a day when the service is closed
  moves to the next open day. This is the rule of DL 433/1982 art. 60 for the impugnação (subsidiary by CE 132), used
  here for every period in "dias úteis". Judicial holidays do not suspend it.
* Plain "dias" (`limiteDias`): the Code writes "dias úteis" when it wants them, so plain days are continuous and follow
  CC 279 (by CC 296): start day excluded, "oito" and "quinze dias" are one and two weeks, "48 horas" are two days, and an
  end on Sunday or holiday moves on. If CPA 87 applied instead to 165 and 167, the periods would be longer.
* The text of 165 to 167 gives each vehicle one period for the holder (45 or 30 days).
* 167 n.ºs 2 and 5 speak of the periods of "o artigo anterior" (166), which itself refers to those of 165: they are read as the
  holder's period.
* 167 n.º 5: "entregue logo que se mostrem pagas todas as despesas": delivery also needs a request in time (n.º 4) and that
  the holder did not collect the vehicle (n.º 3).
* 171 n.ºs 5 and 6: n.º 5 lets a company that leases out the vehicle answer with the name of the lessee; n.º 6 asks for the
  driver. They are kept as two kinds of notification, as n.º 7 supposes that naming the lessee is a valid answer. If n.º 6
  ("sempre que seja notificada para tal") also covered the notification of n.º 5, the coima of n.º 8 would apply there too.
* 173 n.º 4 and 174 n.º 2: "se a sanção respeitar ao condutor / ao titular" is taken as given for each sanction. Alínea c)
  applies when it concerns a driver who is also the holder.
* 174 n.º 5: "o veículo" is the one in the inspection; the text asks nothing about whose debt it is.
* 175 n.º 2 b) and c): each names its own limit of three witnesses, so the limit is taken separately for each.
* 178 n.º 3: "se for previsível" is taken as an input. A person who first learns of the impediment fewer than five days
  before the day cannot give five days' notice (`previsto_tarde_sem_justificacao`), so the article only works if
  "previsível" means foreseeable in time to give that notice.
* 181: the decision is taken to become final at the end of the last day to challenge it.
* 185 n.º 4: a file with no pages pays nothing; from one page on, the first half UC is due. The parameter `dUC` is one tenth
  of a UC in cents, so that every amount is exact.
* 187-A n.º 1: the general regime is DL 433/1982 art. 80. Its n.º 2 limits only a revision in favour of the arguido "com base
  em novos factos ou em novos meios de prova"; 187-A n.º 2 has no such restriction. "Tenham decorrido dois anos": after the
  corresponding day.

## Findings
* 167 n.ºs 4 and 5 (`pagamento_vence_antes_do_requerimento`, `exemplo_pagamento_antes`): the creditor may ask for the vehicle
  until 20 days after his own notification, but must pay within eight days of the end of the holder's period. If he is notified
  late, the time to pay ends while he may still file the request. It depends on reading "prazos a que se refere o artigo
  anterior" as the holder's; no rule found in 165 to 168 says when the creditor must be notified.
* 174 n.ºs 5 and 7 (`veiculo_de_quem_nada_deve`): if only the driver owes and he is not the holder, only his licence is taken
  at first, but after 15 days the vehicle is seized and "responde pelo pagamento das quantias devidas", although its holder
  owes nothing. It depends on taking "o veículo" literally as the inspected one. CE 135 n.º 8 makes the holder answer in the
  second place for coimas only "quando haja utilização abusiva do veículo" or so attaches it to the recourse; either way
  174 does not ask for that condition.
* 181 n.º 3 b) and 183 n.º 2 (`aviso181_mais_curto_que_183`): the decision must tell the arguido that he may ask for instalments
  within the 15 business days to pay, but 183 n.º 2 lets him ask until the file is sent to court for enforcement.

## Left out
167 n.º 2 (contents of the notification), 169 n.ºs 5 (help of other authorities), 173 n.º 6 (length of the replacement
guides, "pelo tempo julgado necessário"), 174 n.º 5 final part (where the documents are sent), 182 n.º 1 (means of payment),
185 n.º 5 (no taxa de justiça in the enforcement).
-/

namespace Law.Acts.Lei_72_2013.P006

open Law.Prazos (Cal roll addC ccEnd addMonths)

/-! ## Periods -/

/-- Last day of `n` "dias úteis" from `s`. -/
def limiteUteis (C : Cal) (s n : Nat) : Nat := roll C.opn (addC C.biz s n)

/-- Last day of `n` plain "dias" from `s` (CC 279). -/
def limiteDias (C : Cal) (s n : Nat) : Nat := ccEnd C s n

/-- The act was done, and not after `limite`. -/
def feitoAte (limite : Nat) : Option Nat → Bool
  | some x => decide (x ≤ limite)
  | none => false

/-- On day `hoje` the period has ended and the act was not done in it. -/
def falhou (limite : Nat) (ato : Option Nat) (hoje : Nat) : Bool := decide (limite < hoje) && !feitoAte limite ato

/-- More than `k` months have gone by on day `x` since `t`. -/
def decorridosMeses (t : Date) (k x : Nat) : Bool := decide ((addMonths t k).toDays < x)

/-! ## Removed vehicles -/

/-- Why the holder must be told to collect the vehicle (165 n.º 1). -/
inductive Origem165
  | remocao164
  | apreensao162Levantada
  | outra
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 165 n.º 1 (vigor 1900-01-01). The holder of the vehicle's identification document must be
notified, at the address in the register, after a removal under 164 or once a seizure under 162 n.º 1 is lifted. -/
def deveNotificarTitular165 : Origem165 → Bool
  | .remocao164 | .apreensao162Levantada => true
  | .outra => false

/-- Source: Lei 72/2013 [anexo] art. 165 n.ºs 1 to 3 (vigor 1900-01-01). Last day for the holder to collect the vehicle: 45 days,
or 30 if its general state makes it foreseeable that it will deteriorate so that a public sale may not cover the costs of removal
and deposit (a judgment). `inicio` is the day the notification was received, or posted under 166. -/
def limiteTitular165 (C : Cal) (riscoDeNaoCobrirDespesas : Bool) (inicio : Nat) : Nat :=
  limiteDias C inicio (if riscoDeNaoCobrirDespesas then 30 else 45)

/-- Source: Lei 72/2013 [anexo] art. 165 n.ºs 4 and 5 (vigor 1900-01-01). On day `hoje` the vehicle is considered abandoned (and is
acquired by the State or the local authority by occupation): it was not claimed in the period, or, at once, its owner expressly
declared on day `vontade` that he abandons it. -/
def abandonado165 (C : Cal) (risco : Bool) (inicio : Nat) (reclamacao vontade : Option Nat) (hoje : Nat) : Bool :=
  feitoAte hoje vontade || falhou (limiteTitular165 C risco inicio) reclamacao hoje

/-- Source: Lei 72/2013 [anexo] art. 167 n.º 1 (vigor 1900-01-01). When the vehicle is mortgaged, the removal must also be
notified to the creditor: at the address in the register, or by posting under 166 n.º 3. -/
def deveNotificarCredor167 (removido hipotecado : Bool) : Bool := removido && hipotecado

/-- Source: Lei 72/2013 [anexo] art. 167 n.º 4 (vigor 1900-01-01). Last day for the creditor's request: 20 days from his
notification, or the end of the holder's period if that is later. -/
def limiteRequerimento167 (C : Cal) (notifCredor limiteTitular : Nat) : Nat :=
  max (limiteDias C notifCredor 20) limiteTitular

/-- Source: Lei 72/2013 [anexo] art. 167 n.º 5 (vigor 1900-01-01). Last day for the creditor to pay the costs of removal and
deposit: eight days after the end of the holder's period. -/
def limitePagamento167 (C : Cal) (limiteTitular : Nat) : Nat := limiteDias C limiteTitular 8

/-- Source: Lei 72/2013 [anexo] art. 167 n.ºs 3 to 5 (vigor 1900-01-01). The vehicle must be handed to the creditor as fiel
depositário: he asked in time, the holder did not collect it by the end of his period, which is over, and all the costs of
removal and deposit were paid in time. -/
def entregaAoCredor167 (C : Cal) (notifCredor limiteTitular : Nat)
    (requerimento levantamentoTitular pagamentoDespesas : Option Nat) (hoje : Nat) : Bool :=
  feitoAte (limiteRequerimento167 C notifCredor limiteTitular) requerimento && feitoAte hoje requerimento &&
    falhou limiteTitular levantamentoTitular hoje &&
    feitoAte (limitePagamento167 C limiteTitular) pagamentoDespesas && feitoAte hoje pagamentoDespesas

/-- Source: Lei 72/2013 [anexo] art. 167 n.º 6 (vigor 1900-01-01). What the creditor may claim from the holder: the costs of
removal and deposit and those he bears as fiel depositário. -/
def regresso167 (remocaoEDeposito comoFielDepositario : Cents) : Cents := remocaoEDeposito + comoFielDepositario

/-- The time to pay ends before the time to ask exactly when the creditor's 20 days end after the payment period. -/
theorem pagamento_vence_antes_do_requerimento (C : Cal) (c h : Nat) :
    limitePagamento167 C h < limiteRequerimento167 C c h ↔ limitePagamento167 C h < limiteDias C c 20 := by
  have h1 : h ≤ limitePagamento167 C h := by
    have := Law.Prazos.ccEnd_ge C h 8
    unfold limitePagamento167 limiteDias; omega
  unfold limiteRequerimento167; omega

/-- Holder notified on 2 March 2026 (45 days end on 16 April); creditor notified on 10 April. He must pay by 23 April, and may
ask until 30 April. -/
theorem exemplo_pagamento_antes :
    let h := limiteTitular165 Law.Prazos.pt false (Date.toDays ⟨2026, 3, 2⟩)
    Date.ofDays h = ⟨2026, 4, 16⟩ ∧ Date.ofDays (limitePagamento167 Law.Prazos.pt h) = ⟨2026, 4, 23⟩ ∧
    Date.ofDays (limiteRequerimento167 Law.Prazos.pt (Date.toDays ⟨2026, 4, 10⟩) h) = ⟨2026, 4, 30⟩ := by decide +kernel

/-! ## Competence -/

/-- Classes of road contraordenação (CE 136). -/
inductive Classe
  | leve
  | grave
  | muitoGrave
  deriving DecidableEq

inductive Autoridade
  | ansr
  | presidenteANSR
  | camaraMunicipal
  deriving DecidableEq

/-- What 169 n.º 7 looks at. `estacionamento`: prohibited, undue or abusive parking in car parks, parking zones, roads or other
public spaces. -/
structure Infracao169 where
  classe : Classe
  estacionamento : Bool
  dentroDeLocalidade : Bool
  jurisdicaoMunicipal : Bool

/-- Source: Lei 72/2013 [anexo] art. 169 n.º 7 (vigor 2023-01-08). Minor parking infractions belong to the câmara municipal: inside
built-up areas always, outside only where the place is under municipal jurisdiction. -/
def municipal169 (i : Infracao169) : Bool :=
  decide (i.classe = .leve) && i.estacionamento && (i.dentroDeLocalidade || i.jurisdicaoMunicipal)

/-- Source: Lei 72/2013 [anexo] art. 169 n.º 1 a), n.º 7 (vigor 2023-01-08). Who processes the contraordenação. -/
def processa169 (i : Infracao169) : Autoridade := if municipal169 i then .camaraMunicipal else .ansr

/-- Source: Lei 72/2013 [anexo] art. 169 n.º 1 b), n.º 7 (vigor 2023-01-08). Who applies the coima (and, for the president of ANSR,
the accessory sanctions). -/
def aplica169 (i : Infracao169) : Autoridade := if municipal169 i then .camaraMunicipal else .presidenteANSR

inductive Ato169
  | aplicarCoima
  | aplicarSancaoAcessoria
  | verificarPressupostosEOrdenarCassacao
  deriving DecidableEq

inductive Delegado169
  | dirigenteANSR
  | tecnicoSuperiorANSR
  | outro
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 169 n.º 3 (vigor 2023-01-08). The president of ANSR may delegate the power of n.º 1 b) to its
directors and senior technical staff, but not the decision on the conditions for, and the order of, cassação of the licence. -/
def delegavel169 (a : Ato169) (d : Delegado169) : Bool :=
  decide (a ≠ .verificarPressupostosEOrdenarCassacao) && decide (d ≠ .outro)

/-- Kinds of inspection system (169 n.º 8). -/
inductive Sistema169
  | medicaoVelocidadeInstantaneaOuMedia
  | outroDaRedeSINCRO
  | videovigilancia
  | outro
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 169 n.º 8 (vigor 2023-01-08). Automatic means of inspection: instruments measuring instantaneous
or average speed, fixed or mobile, and the other systems of the SINCRO network, except video surveillance that captures, records
and processes image and sound. -/
def meioAutomatico169 : Sistema169 → Bool
  | .medicaoVelocidadeInstantaneaOuMedia | .outroDaRedeSINCRO => true
  | .videovigilancia | .outro => false

/-- How ANSR staff came to know of the infraction. -/
inductive Conhecimento169
  | participacao
  | denuncia
  | conhecimentoProprio
  | sistema (s : Sistema169)
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 169 n.º 6 a), b) (vigor 2023-01-08). ANSR staff, treated as a public authority, may draw up and
notify the auto after a report, a complaint or their own knowledge, or when the facts are known by automatic means. -/
def pessoalANSRLevantaAuto169 : Conhecimento169 → Bool
  | .participacao | .denuncia | .conhecimentoProprio => true
  | .sistema s => meioAutomatico169 s

/-! ## Identification of the arguido -/

/-- Elements given to identify a person (171 n.º 1). `documentoAtividade`: number and identification of the document that
authorises the activity. -/
structure Identificacao171 where
  nomeOuDenominacao : Bool
  domicilioFiscal : Bool
  documentoPessoalNumeroDataEmissor : Bool
  nif : Bool
  tituloConducaoNumeroEmissor : Bool
  documentoAtividade : Bool

/-- Source: Lei 72/2013 [anexo] art. 171 n.º 1 (vigor 1900-01-01). The identification is complete: a) to d) and, for an infraction
committed in the course of an activity that needs a document, f). Alínea e) is revoked. -/
def completa171 (praticadaEmAtividadeTitulada : Bool) (i : Identificacao171) : Bool :=
  i.nomeOuDenominacao && i.domicilioFiscal && i.documentoPessoalNumeroDataEmissor && i.nif &&
    i.tituloConducaoNumeroEmissor && (!praticadaEmAtividadeTitulada || i.documentoAtividade)

/-- Source: Lei 72/2013 [anexo] art. 171 n.º 2 (vigor 1900-01-01). The auto is drawn up against the holder of the vehicle's
identification document when the infraction was committed in driving and the officer cannot identify its author. -/
def autoContraTitular171 (noExercicioDaConducao autorIdentificado : Bool) : Bool :=
  noExercicioDaConducao && !autorIdentificado

inductive Estado171
  | correContraTitular
  | suspensoNovoProcessoContraIdentificado
  | arquivado
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 171 n.ºs 3 and 4 (vigor 1900-01-01). State of the case against the holder. It is closed when it is
proved that someone else committed the infraction or that the vehicle was used abusively. It is suspended, with a new case against
the person named, if within the period for the defence (`limiteDefesa`) the holder names another person with all the elements of
n.º 1. Otherwise it goes on. -/
def estado171 (limiteDefesa : Nat) (indicacao : Option Nat) (pessoaDistinta identificacaoCompleta : Bool)
    (provadoOutroAutor usoAbusivo : Bool) : Estado171 :=
  if provadoOutroAutor || usoAbusivo then .arquivado
  else if feitoAte limiteDefesa indicacao && pessoaDistinta && identificacaoCompleta then
    .suspensoNovoProcessoContraIdentificado
  else .correContraTitular

/-- Who is asked to name the driver, and by which rule. -/
inductive Notificado171
  /-- n.º 5: company that holds the vehicle, when the officer cannot identify the author; `locacao` if there is an aluguer
  operacional, aluguer de longa duração or locação financeira. -/
  | pessoaColetivaTitular (locacao : Bool)
  /-- n.º 6: company notified to say who was driving. -/
  | pessoaColetiva
  /-- n.º 7: lessee named by the company. -/
  | locatario
  deriving DecidableEq

/-- Whom the notified person names. -/
inductive Indicado171
  | condutor
  | locatario
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 171 n.ºs 5 to 7 (vigor 1900-01-01). Whom the answer may name: the driver; under n.º 5, the lessee
if there is a lease. -/
def respostaAdmissivel171 : Notificado171 → Indicado171 → Bool
  | .pessoaColetivaTitular locacao, .locatario => locacao
  | .pessoaColetivaTitular _, .condutor => true
  | .pessoaColetiva, x | .locatario, x => decide (x = .condutor)

/-- Source: Lei 72/2013 [anexo] art. 171 n.ºs 5 to 7 (vigor 1900-01-01). On day `hoje` the notified person has not made the
identification: the 15 business days from the notification are over without an admissible answer with all the elements of n.º 1.
The case then runs against that person. -/
def correContraNotificado171 (C : Cal) (n : Notificado171) (notificacao : Nat)
    (resposta : Option (Nat × Indicado171)) (elementosCompletos : Bool) (hoje : Nat) : Bool :=
  decide (limiteUteis C notificacao 15 < hoje) &&
    !(match resposta with
      | some (x, q) => decide (x ≤ limiteUteis C notificacao 15) && respostaAdmissivel171 n q && elementosCompletos
      | none => false)

/-- Source: Lei 72/2013 [anexo] art. 171 n.º 8 (vigor 1900-01-01). Coima (cents) for breaking n.ºs 6 and 7, that of 4 n.º 2: 120 to
600 €, if no heavier sanction applies by another provision. Breaking n.º 5 is not listed. -/
def coima171 (n : Notificado171) (incumpriu sancaoMaisGrave : Bool) : Option (Cents × Cents) :=
  match n with
  | .pessoaColetivaTitular _ => none
  | .pessoaColetiva | .locatario => if incumpriu && !sancaoMaisGrave then some (12000, 60000) else none

/-- The same silence has the same effect on the case under n.ºs 5 and 6, but a coima only under n.º 6. -/
theorem silencio_n5_n6 (C : Cal) (loc : Bool) (s hoje : Nat) (e : Bool) :
    correContraNotificado171 C (.pessoaColetivaTitular loc) s none e hoje =
      correContraNotificado171 C .pessoaColetiva s none e hoje ∧
    coima171 (.pessoaColetivaTitular loc) true false = none ∧
    coima171 .pessoaColetiva true false = some (12000, 60000) := ⟨rfl, rfl, rfl⟩

/-- Who committed the facts (171-A). -/
inductive Agente171A
  | forcaDeSegurancaOuOPC
  | condutorSocorroOuServicoUrgente
  | outro
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 171-A (vigor 2021-01-08). No procedure is opened for facts justified under 64 when: a) for
agents of the security forces and criminal police, the competent entity declares that they acted in their mission; or b) for drivers on
an urgent rescue mission or urgent service of public interest, the entity that directs or supervises the driver files the grounds of
the justification and their proof in 15 business days from the notification by the authority. -/
def dispensa171A (C : Cal) (justificado64 : Bool) (agente : Agente171A) (declaracaoEmMissao : Bool)
    (notificacao : Nat) (fundamentosEProva : Option Nat) : Bool :=
  justificado64 &&
    match agente with
    | .forcaDeSegurancaOuOPC => declaracaoEmMissao
    | .condutorSocorroOuServicoUrgente => feitoAte (limiteUteis C notificacao 15) fundamentosEProva
    | .outro => false

/-! ## Costs, voluntary payment and deposit -/

/-- Data of a file relevant for the costs (185). Amounts in cents. -/
structure Processo185 where
  folhas : Nat
  /-- b) medical exams and toxicological analyses legally provided to determine the influence of alcohol or psychotropic
  substances -/
  examesMedicos : Cents
  /-- c) inspections imposed on vehicles -/
  inspecoesVeiculos : Cents
  /-- d) evidence asked for by the arguido -/
  diligenciasDoArguido : Cents
  /-- other costs covered by n.º 1 ("entre outras") -/
  outras : Cents
  /-- n.º 6: costs under another act -/
  outroDiploma : Cents
  /-- a) defence, request to pay in instalments, or request on how to comply with the accessory sanction -/
  defesaOuRequerimento : Bool

/-- Source: Lei 72/2013 [anexo] art. 185 n.º 4 (vigor 1900-01-01). Reimbursement of postal and communication costs, in tenths of
a UC: five for the first 50 pages or part of them, one for each further set of 25 pages or part of it. -/
def decimosUC185 (folhas : Nat) : Nat :=
  if folhas = 0 then 0 else 5 + (folhas - 50 + 24) / 25

/-- Source: Lei 72/2013 [anexo] art. 185 n.ºs 1 to 4 and 6 (vigor 1900-01-01). Costs (cents; `dUC` is a tenth of a UC). A coima paid
in the 15 business days of 172 n.º 2 bears no costs, unless there was a defence or request of a); the expenses of b) to d) are due
even then, and so are the costs of other acts. -/
def custas185 (dUC : Cents) (p : Processo185) (pagoNoPrazo172 : Bool) : Cents :=
  let semDispensa := p.examesMedicos + p.inspecoesVeiculos + p.diligenciasDoArguido + p.outroDiploma
  if pagoNoPrazo172 && !p.defesaOuRequerimento then semDispensa
  else semDispensa + p.outras + (decimosUC185 p.folhas : Int) * dUC

theorem decimosUC185_mono {a b : Nat} (h : a ≤ b) : decimosUC185 a ≤ decimosUC185 b := by
  unfold decimosUC185; split <;> split <;> omega

/-- From 51 pages on, each 25 further pages add exactly a tenth of a UC. -/
theorem decimosUC185_passo (n : Nat) (h : 50 ≤ n) : decimosUC185 (n + 25) = decimosUC185 n + 1 := by
  unfold decimosUC185; split <;> split <;> omega

/-- Source: Lei 72/2013 [anexo] art. 172 n.ºs 1 to 3 (vigor 1900-01-01). What is paid (coima plus costs) by a voluntary payment on
day `pagamento`: the minimum of the coima, with the costs of 185 depending on whether it is made in 15 business days from the
notification. After that it is possible only before the decision (`decisao`, `none` if not yet given). -/
def pagamentoVoluntario172 (C : Cal) (dUC minimo : Cents) (p : Processo185) (notificacao : Nat) (decisao : Option Nat)
    (pagamento : Nat) : Option Cents :=
  if pagamento ≤ limiteUteis C notificacao 15 then some (minimo + custas185 dUC p true)
  else if (match decisao with | none => true | some d => decide (pagamento < d)) then
    some (minimo + custas185 dUC p false)
  else none

inductive Efeito172
  | arquivado
  | prossegueSoSancaoAcessoria
  | prossegue
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 172 n.º 4 (vigor 1900-01-01). Effect of the voluntary payment: the case is closed, unless a
defence was filed (it goes on) or an accessory sanction applies (it goes on only for that). -/
def efeito172 (sancaoAcessoriaAplicavel defesa : Bool) : Efeito172 :=
  if defesa then .prossegue else if sancaoAcessoriaAplicavel then .prossegueSoSancaoAcessoria else .arquivado

/-- For a file without defence or request, paying after the 15 business days but before the decision costs at least half a UC
more. -/
theorem atraso_custa_meia_UC (C : Cal) (dUC m : Cents) (p : Processo185) (s x y : Nat)
    (hd : 0 ≤ dUC) (ho : 0 ≤ p.outras) (hf : p.folhas ≠ 0) (hdef : p.defesaOuRequerimento = false)
    (hx : x ≤ limiteUteis C s 15) (hy : limiteUteis C s 15 < y) :
    ∃ a b, pagamentoVoluntario172 C dUC m p s none x = some a ∧ pagamentoVoluntario172 C dUC m p s none y = some b ∧
      a + 5 * dUC ≤ b := by
  have e1 : pagamentoVoluntario172 C dUC m p s none x = some (m + custas185 dUC p true) := by
    simp [pagamentoVoluntario172, hx]
  have e2 : pagamentoVoluntario172 C dUC m p s none y = some (m + custas185 dUC p false) := by
    simp [pagamentoVoluntario172, Nat.not_le.mpr hy]
  refine ⟨_, _, e1, e2, ?_⟩
  have h5 : (5 : Int) ≤ (decimosUC185 p.folhas : Int) := by
    unfold decimosUC185; rw [if_neg hf]; omega
  have := Int.mul_le_mul_of_nonneg_right h5 hd
  have hd' : (0 : Int) ≤ dUC := hd
  have ho' : (0 : Int) ≤ p.outras := ho
  have key : 5 * dUC ≤ p.outras + (decimosUC185 p.folhas : Int) * dUC :=
    Int.le_trans this (Int.le_add_of_nonneg_left ho')
  simp [custas185, hdef]
  generalize (decimosUC185 p.folhas : Int) * dUC = q at *
  show (_ : Int) ≤ (_ : Int)
  omega

/-- How the infraction was notified (173 n.ºs 1 and 2). -/
inductive Via173
  | noAto
  | postal
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 173 n.ºs 1 and 2 (vigor 2021-01-08). Last day for the deposit: 48 hours from the notification,
counted as two days (CC 279 d)). Notified on the spot the offender must make it; notified by post he may. -/
def limiteDeposito173 (C : Cal) (notificacao : Nat) : Nat := limiteDias C notificacao 2

/-- Source: Lei 72/2013 [anexo] art. 173 n.ºs 1 and 2 (vigor 2021-01-08). The deposit is a duty only when the notification was made in
the act of finding the contraordenação. -/
def depositoObrigatorio173 : Via173 → Bool
  | .noAto => true
  | .postal => false

/-- Source: Lei 72/2013 [anexo] art. 173 n.ºs 1 and 2 (vigor 2021-01-08). Amount of the deposit: the minimum of the applicable coima. -/
def valorDeposito173 (minimoCoima : Cents) : Cents := minimoCoima

/-- Documents seized: driving licence; vehicle identification document and property registration. -/
structure Documentos where
  tituloConducao : Bool
  documentosVeiculo : Bool
  deriving DecidableEq

def nenhum : Documentos := ⟨false, false⟩

/-- Source: Lei 72/2013 [anexo] art. 173 n.º 4 a) to c), art. 174 n.º 2 a) to c). Documents seized according to whom the sanction
concerns: the driver (licence), the holder (vehicle documents), a driver who is also the holder (all). -/
def documentosAApreender (respeitaCondutor respeitaTitular condutorETitular : Bool) : Documentos :=
  ⟨respeitaCondutor, respeitaTitular || (respeitaCondutor && condutorETitular)⟩

/-- Source: Lei 72/2013 [anexo] art. 173 n.ºs 4 and 5 (vigor 2021-01-08). Documents provisionally seized on day `hoje`: when the
deposit of n.º 1 was due and not made in time, or when, on presenting documents under 85, it turns out that the driver did not make a
deposit or pay a coima ordered before. -/
def apreensao173 (C : Cal) (via : Via173) (notificacao : Nat) (deposito : Option Nat) (hoje : Nat)
    (faltaAnteriorNaApresentacao85 : Bool) (respeitaCondutor respeitaTitular condutorETitular : Bool) : Documentos :=
  if (depositoObrigatorio173 via && falhou (limiteDeposito173 C notificacao) deposito hoje) || faltaAnteriorNaApresentacao85 then
    documentosAApreender respeitaCondutor respeitaTitular condutorETitular
  else nenhum

/-- Source: Lei 72/2013 [anexo] art. 173 n.º 6 (vigor 2021-01-08). The documents go back to the offender before the end of the case if
he proves the deposit or the payment of the coima under 172. -/
def devolucao173 (provaDeposito provaPagamento172 : Bool) : Bool := provaDeposito || provaPagamento172

inductive Destino173
  | convertidoEmPagamento (efeito : Efeito172)
  | garanteCoima
  | devolvido
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 173 n.ºs 3 and 7 (vigor 2021-01-08). What happens to a deposit once the period for the defence is
over: without a defence in time it becomes payment, with the effects of 172 n.º 4; with one it guarantees the coima, and is returned
if there is no conviction. -/
def destinoDeposito173 (defesaNoPrazo sancaoAcessoriaAplicavel condenacao : Bool) : Destino173 :=
  if !defesaNoPrazo then .convertidoEmPagamento (efeito172 sancaoAcessoriaAplicavel false)
  else if condenacao then .garanteCoima else .devolvido

/-- For every calendar without endless closures, the 48 hours for the deposit end before the 15 business days for voluntary
payment of the same amount: a person notified on the spot who waits has the documents seized while he may still pay. -/
theorem deposito_antes_do_pagamento (C : Cal) (hA : Law.Prazos.Adequate C.biz) (s : Nat) :
    limiteDeposito173 C s < limiteUteis C s 15 := by
  have hb : C.biz (addC C.biz s 2) = true := Law.Prazos.addC_hit C.biz hA s 1
  have ho : Law.Prazos.ccOpen C (addC C.biz s 2) = true := by
    simp only [Law.Prazos.Cal.biz, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at hb
    have h6 : Law.Prazos.isSun (addC C.biz s 2) = false := by
      have hw := hb.1
      simp only [Law.Prazos.isSun, beq_eq_false_iff_ne]; omega
    simp only [Law.Prazos.ccOpen, h6, Bool.false_or, Bool.not_eq_true']; exact hb.2
  have h1 : limiteDeposito173 C s ≤ addC C.biz s 2 :=
    Law.Prazos.firstFrom_le_of _ _ _ _ (Law.Prazos.addC_ge C.biz s 2) ho
  have h2 := Law.Prazos.addC_strict C.biz s (show 2 < 15 by omega)
  have h3 := Law.Prazos.roll_ge C.opn (addC C.biz s 15)
  unfold limiteUteis; omega

/-! ## Unpaid sanctions -/

/-- Situation in an inspection (174). Debts are pecuniary sanctions applied "a título definitivo" and not paid. -/
structure Fiscalizacao174 where
  deveCondutor : Bool
  deveTitular : Bool
  condutorETitular : Bool

/-- Source: Lei 72/2013 [anexo] art. 174 n.º 1 (vigor 1900-01-01). The driver must pay at once, whether the debt is his or the
holder's. -/
def condutorDevePagar174 (f : Fiscalizacao174) : Bool := f.deveCondutor || f.deveTitular

/-- Source: Lei 72/2013 [anexo] art. 174 n.º 2 (vigor 1900-01-01). Documents provisionally seized if it is not paid at once. -/
def apreensao174 (f : Fiscalizacao174) (pagoDeImediato : Bool) : Documentos :=
  if pagoDeImediato then nenhum else documentosAApreender f.deveCondutor f.deveTitular f.condutorETitular

/-- Source: Lei 72/2013 [anexo] art. 174 n.º 3 (vigor 1900-01-01). Last day of validity of the replacement guides: 15 days from their
issue. -/
def limiteGuias174 (C : Cal) (emissao : Nat) : Nat := limiteDias C emissao 15

/-- Source: Lei 72/2013 [anexo] art. 174 n.º 4 (vigor 1900-01-01). The documents are returned if the debt is paid in that period. -/
def devolucao174 (C : Cal) (emissao : Nat) (pagamento : Option Nat) : Bool := feitoAte (limiteGuias174 C emissao) pagamento

/-- Source: Lei 72/2013 [anexo] art. 174 n.ºs 5 and 7 (vigor 1900-01-01). On day `hoje` the vehicle is to be seized, and answers for
the amounts owed: the debt was not paid at once nor in the period of the guides. -/
def apreensaoVeiculo174 (C : Cal) (f : Fiscalizacao174) (pagoDeImediato : Bool) (emissao : Nat) (pagamento : Option Nat)
    (hoje : Nat) : Bool :=
  condutorDevePagar174 f && !pagoDeImediato && falhou (limiteGuias174 C emissao) pagamento hoje

/-- Accessory sanction not complied with (174 n.º 6). -/
inductive SancaoPorCumprir
  | inibicaoDeConduzir
  | apreensaoDoVeiculo
  deriving DecidableEq

inductive Apreendido174
  | tituloConducao
  | veiculo
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 174 n.º 6 (vigor 1900-01-01). What is effectively seized so that the sanction is served. -/
def apreensaoEfetiva174 : SancaoPorCumprir → Apreendido174
  | .inibicaoDeConduzir => .tituloConducao
  | .apreensaoDoVeiculo => .veiculo

/-- Only the driver owes, and the vehicle is another person's: the first seizure spares the vehicle's documents, but once the 15
days end without payment the vehicle is seized and answers for a debt that is not its holder's. -/
theorem veiculo_de_quem_nada_deve (C : Cal) (emissao hoje : Nat) (h : limiteGuias174 C emissao < hoje) :
    let f : Fiscalizacao174 := ⟨true, false, false⟩
    (apreensao174 f false).documentosVeiculo = false ∧ apreensaoVeiculo174 C f false emissao none hoje = true := by
  simp [apreensao174, documentosAApreender, apreensaoVeiculo174, condutorDevePagar174, falhou, feitoAte, h]

/-! ## Notification and defence -/

/-- What the notification says (175 n.º 1). -/
structure Notificacao175 where
  factos : Bool
  legislacaoInfringidaESancionatoria : Bool
  sancoesAplicaveis : Bool
  prazoELocalDefesaEAtenuacaoOuSuspensao : Bool
  pagamentoVoluntarioDepositoPrazoModoEConsequencias : Bool
  pagamentoEmPrestacoes : Bool
  prazoIdentificacaoDoAutor : Bool

/-- Source: Lei 72/2013 [anexo] art. 175 n.º 1 a) to g) (vigor 2016-06-01). After the auto, the arguido must be notified of all of
these. -/
def notificacaoCompleta175 (n : Notificacao175) : Bool :=
  n.factos && n.legislacaoInfringidaESancionatoria && n.sancoesAplicaveis && n.prazoELocalDefesaEAtenuacaoOuSuspensao &&
    n.pagamentoVoluntarioDepositoPrazoModoEConsequencias && n.pagamentoEmPrestacoes && n.prazoIdentificacaoDoAutor

/-- What the arguido may do (175 n.º 2), with the number of witnesses named. -/
inductive Faculdade175
  | pagamentoVoluntario
  | defesa (testemunhas : Nat)
  | atenuacaoOuSuspensaoDaSancao (testemunhas : Nat)
  | prestacoes
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 175 n.º 2 (vigor 2016-06-01). The act may be done on day `x`: in 15 business days from the
notification, with at most three witnesses, and for instalments only if the minimum of the coima is at least 2 UC (`dUC` is a tenth
of a UC). -/
def admissivel175 (C : Cal) (dUC minimoCoima : Cents) (notificacao x : Nat) (f : Faculdade175) : Bool :=
  decide (x ≤ limiteUteis C notificacao 15) &&
    match f with
    | .pagamentoVoluntario => true
    | .defesa t | .atenuacaoOuSuspensaoDaSancao t => decide (t ≤ 3)
    | .prestacoes => decide (20 * dUC ≤ minimoCoima)

/-- Form of the defence or request (175 n.º 3). -/
structure Peca175 where
  escrita : Bool
  emPortugues : Bool
  numeroDoAuto : Bool
  nomeDoArguido : Bool
  factosFundamentacaoEPedido : Bool
  assinaturaArguidoOuMandatarioOuRepresentante : Bool

/-- Source: Lei 72/2013 [anexo] art. 175 n.º 3 (vigor 2016-06-01). -/
def formaRegular175 (p : Peca175) : Bool :=
  p.escrita && p.emPortugues && p.numeroDoAuto && p.nomeDoArguido && p.factosFundamentacaoEPedido &&
    p.assinaturaArguidoOuMandatarioOuRepresentante

/-- Source: Lei 72/2013 [anexo] art. 175 n.º 4 (vigor 2016-06-01). The evidence offered in the defence is rejected if the defence does
not say expressly which facts it is about. -/
def provasIndeferidas175 (apresentaProvas indicaFactosSobreQueIncidem : Bool) : Bool :=
  apresentaProvas && !indicaFactosSobreQueIncidem

inductive Requerimento175
  | atenuacaoOuSuspensao
  | prestacoes
  | consultaDoProcesso
  | identificacaoDoAutor
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 175 n.º 5 (vigor 2016-06-01). Requests that need the form approved by the president of ANSR. -/
def exigeImpresso175 : Requerimento175 → Bool
  | .prestacoes | .consultaDoProcesso | .identificacaoDoAutor => true
  | .atenuacaoOuSuspensao => false

/-! ## Absence at a hearing -/

/-- Notice that a witness, expert or technical adviser cannot come (178 n.ºs 2 to 4). -/
structure Falta178 where
  naoImputavelEImpeditiva : Bool
  previsivel : Bool
  comunicacao : Option Nat
  indicaMotivoEDuracao : Bool
  provaComAComunicacao : Bool

/-- Source: Lei 72/2013 [anexo] art. 178 n.º 3 (vigor 1900-01-01). The impediment was communicated in time: five days before the
hearing (`dia`) if foreseeable, up to the third day after it if not. -/
def comunicadaATempo178 (C : Cal) (dia : Nat) (f : Falta178) : Bool :=
  match f.comunicacao with
  | none => false
  | some x => if f.previsivel then decide (x + 5 ≤ dia) else decide (x ≤ limiteDias C dia 3)

/-- Source: Lei 72/2013 [anexo] art. 178 n.ºs 2 to 4 (vigor 1900-01-01). The absence is justified: a fact not attributable to the person
prevented it, it was communicated in time with the reason and the foreseeable duration, and the proof came with the communication. -/
def justificada178 (C : Cal) (dia : Nat) (f : Falta178) : Bool :=
  f.naoImputavelEImpeditiva && comunicadaATempo178 C dia f && f.indicaMotivoEDuracao && f.provaComAComunicacao

/-- Source: Lei 72/2013 [anexo] art. 178 n.º 1 (vigor 1900-01-01). The hearing may be postponed: never postponed before, and the
absence at the first date was justified. -/
def podeAdiar178 (adiamentosAnteriores : Nat) (faltaJustificada : Bool) : Bool :=
  decide (adiamentosAnteriores = 0) && faltaJustificada

/-- A foreseeable impediment first known (day `k`) fewer than five days before the hearing can never be justified. -/
theorem previsto_tarde_sem_justificacao (C : Cal) (dia k : Nat) (f : Falta178) (hp : f.previsivel = true)
    (hk : ∀ x, f.comunicacao = some x → k ≤ x) (h : dia < k + 5) : justificada178 C dia f = false := by
  have : comunicadaATempo178 C dia f = false := by
    unfold comunicadaATempo178
    cases hc : f.comunicacao with
    | none => rfl
    | some x => have := hk x hc; simp [hp]; omega
  simp [justificada178, this]

/-! ## The decision and its enforcement -/

/-- Contents of the decision (181 n.ºs 1 to 3). `fundamentacaoPropria`: summary of facts, evidence and circumstances;
`remissaoParaAuto`: a mere reference to the auto de notícia. -/
structure Decisao181 where
  identificacaoInfrator : Bool
  fundamentacaoPropria : Bool
  remissaoParaAuto : Bool
  normasVioladas : Bool
  coimaESancaoAcessoria : Bool
  condenacaoEmCustas : Bool
  avisoImpugnacaoEDefinitividade : Bool
  avisoDecisaoPorDespacho : Bool
  ordemDePagamentoEm15DiasUteis : Bool
  avisoPrestacoes : Bool

/-- Source: Lei 72/2013 [anexo] art. 181 n.ºs 1 to 4 (vigor 1900-01-01). The decision has all the required contents. The grounds may be
a mere reference to the auto only if the arguido did not use the right of defence. -/
def decisaoCompleta181 (exerceuDefesa : Bool) (d : Decisao181) : Bool :=
  d.identificacaoInfrator && (d.fundamentacaoPropria || (!exerceuDefesa && d.remissaoParaAuto)) && d.normasVioladas &&
    d.coimaESancaoAcessoria && d.condenacaoEmCustas && d.avisoImpugnacaoEDefinitividade && d.avisoDecisaoPorDespacho &&
    d.ordemDePagamentoEm15DiasUteis && d.avisoPrestacoes

/-- A judicial challenge of the decision (181 n.º 2 a)). -/
structure Impugnacao181 where
  dia : Nat
  escrita : Bool
  alegacoesEConclusoes : Bool
  juntoDaAutoridadeQueAplicouACoima : Bool

/-- Source: Lei 72/2013 [anexo] art. 181 n.º 2 a) (vigor 1900-01-01). Last day to challenge the decision: 15 business days after the
arguido learnt of it. -/
def limiteImpugnacao181 (C : Cal) (conhecimento : Nat) : Nat := limiteUteis C conhecimento 15

/-- Source: Lei 72/2013 [anexo] art. 181 n.º 2 a) (vigor 1900-01-01). The conviction is final and enforceable on day `hoje`: the period
ended without a challenge made in writing, with allegations and conclusions, to the authority that applied the coima. -/
def definitiva181 (C : Cal) (conhecimento : Nat) (i : Option Impugnacao181) (hoje : Nat) : Bool :=
  decide (limiteImpugnacao181 C conhecimento < hoje) &&
    !(match i with
      | some i => decide (i.dia ≤ limiteImpugnacao181 C conhecimento) && i.escrita && i.alegacoesEConclusoes &&
          i.juntoDaAutoridadeQueAplicouACoima
      | none => false)

/-- Source: Lei 72/2013 [anexo] art. 181 n.º 2 b) (vigor 1900-01-01). The court may decide by simple despacho, without a hearing, only if
neither the arguido nor the Ministério Público objects. -/
def podeDecidirPorDespacho181 (opoeArguido opoeMP : Bool) : Bool := !opoeArguido && !opoeMP

/-- Source: Lei 72/2013 [anexo] art. 181 n.º 3 a) (vigor 1900-01-01), art. 182 n.º 1 (vigor 1900-01-01). Last day to pay the coima and the
costs: 15 business days from the day the decision became final. -/
def limitePagamento182 (C : Cal) (definitividade : Nat) : Nat := limiteUteis C definitividade 15

/-- Source: Lei 72/2013 [anexo] art. 181 n.º 3 b) (vigor 1900-01-01). The time in which, as the decision must say, instalments may be
requested: the period to pay. -/
def avisoPrestacoes181 (C : Cal) (definitividade pedido : Nat) : Bool := decide (pedido ≤ limitePagamento182 C definitividade)

/-- Rule of 183 n.º 2 on the same request: until the file is sent to court for enforcement (`none`: not sent). -/
def pedidoPrestacoes183 (envioParaExecucao : Option Nat) (pedido : Nat) : Bool :=
  match envioParaExecucao with
  | none => true
  | some e => decide (pedido ≤ e)

/-- The text the arguido reads and 183 n.º 2 disagree exactly on requests made after the period to pay but before the file goes to
court (or, the other way round, if it went to court inside that period). -/
theorem aviso181_mais_curto_que_183 (C : Cal) (d x : Nat) (e : Option Nat) :
    (pedidoPrestacoes183 e x = true ∧ avisoPrestacoes181 C d x = false) ↔
      limitePagamento182 C d < x ∧ ∀ y, e = some y → x ≤ y := by
  cases e <;> simp [pedidoPrestacoes183, avisoPrestacoes181] <;> omega

/-- Source: Lei 72/2013 [anexo] art. 182 n.º 2 (vigor 1900-01-01). Last day to pay the coima: no extension, except when payment in
instalments was granted, and then the day set for it (`prestacoes`). -/
def limiteCoima182 (C : Cal) (definitividade : Nat) (prestacoes : Option Nat) : Nat :=
  prestacoes.getD (limitePagamento182 C definitividade)

/-- Accessory sanctions (182 n.º 3). -/
inductive SancaoAcessoria182
  | inibicaoEfetiva
  | apreensaoDoVeiculo (titularFielDepositario : Bool)
  | outra
  deriving DecidableEq

inductive Modo182
  | entregaDoTitulo
  | entregaDoVeiculoEDocumentos
  | entregaSoDosDocumentos
  | comoIndicadoNaDecisao
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 182 n.º 3 (vigor 1900-01-01). How compliance begins: handing over the licence to the competent
entity; the vehicle with its identification document, property registration and livrete, at the place set in the decision, or only the
documents if the holder is named fiel depositário; otherwise as the decision says. -/
def modo182 : SancaoAcessoria182 → Modo182
  | .inibicaoEfetiva => .entregaDoTitulo
  | .apreensaoDoVeiculo titularFielDepositario =>
      if titularFielDepositario then .entregaSoDosDocumentos else .entregaDoVeiculoEDocumentos
  | .outra => .comoIndicadoNaDecisao

/-- Source: Lei 72/2013 [anexo] art. 182 n.º 3 (vigor 1900-01-01). Compliance with the accessory sanction was begun in time: in the
period of n.º 1, whatever was granted for the coima. -/
def inicioSancaoEmTempo182 (C : Cal) (definitividade : Nat) (inicio : Option Nat) : Bool :=
  feitoAte (limitePagamento182 C definitividade) inicio

/-- If the decision is not challenged, at least 40 days pass from learning of it to the last day to pay, for every calendar. -/
theorem pagar_pelo_menos_40_dias (C : Cal) (s : Nat) :
    s + 40 ≤ limitePagamento182 C (limiteImpugnacao181 C s) := by
  have h1 : addC C.biz s 30 ≤ limitePagamento182 C (limiteImpugnacao181 C s) := by
    have e : addC C.biz s 30 = addC C.biz (addC C.biz s 15) 15 := Law.Prazos.addC_add C.biz s 15 15
    have a := Law.Prazos.roll_ge C.opn (addC C.biz s 15)
    have b := Law.Prazos.addC_mono_s C.biz a 15
    have c := Law.Prazos.roll_ge C.opn (addC C.biz (roll C.opn (addC C.biz s 15)) 15)
    unfold limitePagamento182 limiteImpugnacao181 limiteUteis
    omega
  have h2 := Law.Prazos.addC_sub C.biz Law.Prazos.bizW (Law.Prazos.biz_sub_bizW C) s 30
  have h3 := (Law.Prazos.bizW_bounds s 30 (by omega)).1
  omega

/-! ## Revision -/

/-- Ground of a revision in favour of the arguido. -/
inductive Fundamento
  | novosFactosOuProvas
  | outro
  deriving DecidableEq

/-- General regime (DL 433/1982 art. 80 n.º 2), applied through 187-A n.º 1: a revision for new facts or evidence is excluded if only a
coima below 37,41 € was applied, or after five years. -/
def excluidaRegimeGeral (f : Fundamento) (soCoima : Bool) (coima : Cents) (definitividade : Date) (pedido : Nat) : Bool :=
  decide (f = .novosFactosOuProvas) &&
    ((soCoima && decide (coima < 3741)) || decorridosMeses definitividade 60 pedido)

/-- Source: Lei 72/2013 [anexo] art. 187-A n.ºs 1 and 2 (vigor 1900-01-01). A revision in favour of the arguido is admissible on day
`pedido`: there is a ground of the general regime (`fundamentoLegal`, which sends to the CPP), that regime does not exclude it, and it
is not the case that the infraction is leve and two years have passed since the decision became final. -/
def revisaoAFavor187A (classe : Classe) (fundamentoLegal : Bool) (f : Fundamento) (soCoima : Bool) (coima : Cents)
    (definitividade : Date) (pedido : Nat) : Bool :=
  fundamentoLegal && !(decide (classe = .leve) && decorridosMeses definitividade 24 pedido) &&
    !excluidaRegimeGeral f soCoima coima definitividade pedido

/-- Source: Lei 72/2013 [anexo] art. 187-A n.º 3 (vigor 1900-01-01). A revision against the arguido is admissible only to convict him of
a crime. -/
def revisaoContra187A (fundamentoLegal visaCondenacaoPorCrime : Bool) : Bool := fundamentoLegal && visaCondenacaoPorCrime

/-- For a ground other than new facts or evidence, a grave or muito grave infraction can be revised at any time, a leve one only for
two years. -/
theorem revisao_sem_limite_exceto_leve (c : Classe) (sc : Bool) (v : Cents) (t : Date) (x : Nat) :
    revisaoAFavor187A c true .outro sc v t x = (decide (c ≠ .leve) || !decorridosMeses t 24 x) := by
  cases c <;> simp [revisaoAFavor187A, excluidaRegimeGeral]

end Law.Acts.Lei_72_2013.P006
