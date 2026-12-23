import Law.Common
import Law.Prazos.Counting
import Law.Financeiro.RGICSF

/-!
# RGICSF (DL 298/92 [corpo]), articles 42-A to 116-C: cross-border activity, registration, insider credit, records, reserves, supervision

## Articles formalized
42-A (subsidiaries in third countries), 43 (freedom to provide services), 43-A (holdings abroad), 43-C (tied agents),
50 and 51 (branches of EU institutions: supervision, changes), 56-A (significant branch), 58 (authorisation of
third-country branches), 62 (representative offices), 71 (registration periods), 85 and 85-A (credit to members of the
governing bodies), 90-A (records), 90-D (suspension of sales), 97 (legal reserve), 102-A (qualifying holding declared
by the Banco de Portugal), 110 (list of shareholders), 114 (acquisitions in repayment of own credit), 115-G (staff paid
1 000 000 euros or more), 115-W (benchmarking of internal methods), 115-X (internal reports of irregularities), 116-B
(interest-rate trigger, implicit support), 116-C (corrective measures).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`); a period that starts on a date takes a `Date`. Art. 12-A n.º 1 makes the
  periods of the act continuous; their end is the one of Código Civil 279, for any calendar `C`: start day excluded,
  months by corresponding day, an end on a Sunday or holiday moved to the next open day (`fimDias`, `fimMeses`).
  A minimum notice ("com a antecedência de") counts back from the act (`mesesAntes` for months),
  without moving any end.
* Art. 12-A n.ºs 2 and 3 (requests for information stop periods of 30 days or one month of the Banco de Portugal, for
  at most 60 days in all) reach arts. 43 n.º 2, 51 n.º 2 and 102-A n.º 3. They are modelled as days
  added to the last day, before it is moved from a Sunday or holiday (`fimComInterrupcao`); the
  other reading (the count restarts) is studied in `Law.Financeiro.RGICSF`. They do not
  reach the two and three months of arts. 42-A and 50. Art. 71 n.º 4 has its own rule, used alone here.
* 42-A n.º 3 and 50: a decision given after the period is not considered; the text says nothing about it. 42-A does not
  say when the three months start: the day of the communication is used.
* An answer (42-A n.º 3, 50 n.º 2) or an objection (71 n.º 4) counts only from the day of the
  communication or request on. In 71 n.º 4 that is the request, also when further information was
  asked for: an objection made before the information arrives counts.
* 43-A: "participações que representem 10% ..." is read as the holding being acquired in the operation; `leituras_43A`
  gives the cases that change if the total holding after the operation counts instead.
  «com sede no estrangeiro» is read as qualifying only «instituições de crédito», so a financial
  institution counts wherever its seat is. The heading («em empresas com sede no estrangeiro»)
  supports the other reading, in which both kinds must have the seat abroad.
* 56-A: the "novo prazo de dois meses" starts at the end of the first one. Two readings of n.º 7, see below.
  The joint decision of n.º 3 is an agreement between authorities, not an answer: one taken before
  the request is received counts. The other reading takes only decisions «no prazo de dois meses a
  contar da receção do pedido» (n.º 4).
* 62 n.º 2: the extension "por igual período" is read as one period of six months from the registration.
* 85 n.º 4: "em condições similares" is read as qualifying only the credit card case. 85 n.º 3 (acquisition of capital)
  can only concern companies and other entities. 85 n.º 8 has two readings, see Findings.
* 90-A n.º 4 and 115-X n.º 5 do not say when the five years start: the start is a parameter. An aviso that sets less
  than five or more than seven years is outside the power of 90-A n.º 4 and is ignored.
* 90-D n.º 3: "prorrogada dentro deste prazo" is read as 180 days for the suspension and all its extensions together.
* 97 n.º 1: the limit is the larger of the two amounts ("se superior"). Profits and reserves are in cents.
* 114: two readings of when the two years start, see Other results.
* 115-G n.º 2: each band contains its lower bound, because the duty starts at "iguais ou superiores a 1 000 000".
* 115-X n.º 3: "que seja suscetível de a colocar em situação de desequilíbrio financeiro" is read as qualifying both the
  serious irregularity and the signs of infringement.
* 114: the extension granted by the Banco de Portugal ("nas condições que este determinar") is a parameter in months; art.
  114 is only a tolerance for excess caused by acquisitions in repayment of own credit.

## Findings
* 115-W n.º 7: the Banco de Portugal ensures that the measures "a) Não conduzem a uma normalização ...; b) Não criam
  incentivos errados; ou c) Não incentivam outras instituições a adotar métodos idênticos". With "ou" between
  negative conditions, the literal rule is met by a measure that has one or two of the three defects. The literal and
  the cumulative readings differ exactly when the measure keeps the objectives and has one or two of them
  (`leituras_115W`). It is a drafting ambiguity: the cumulative reading is the likely purpose.
* 85 n.º 8 (drafting ambiguity, depends on the grammar of the second limb): members "não podem participar na apreciação e
  decisão de operações ... a sociedades ... de que sejam gestores ..., bem como na apreciação e decisão dos casos
  abrangidos pelo n.º 7". If the relative clause "de que sejam gestores ..." qualifies only the first object, every member
  is barred in the cases of n.º 7 and nobody is left to form the majority of the "restantes membros" that the same
  paragraph requires (`literal85_sem_restantes`, `literal85_nunca_aprova`). The reading in which the
  bar reaches only members linked to the
  beneficiary leaves a workable body (`coerente85_restantes`) and is the purposive one.

## Other results (readings and consequences, not errors)
* 114: "Os limites previstos nos artigos 100.º e 101.º podem ser excedidos": art. 100 is revoked in the DRE text (DL
  157/2014, art. 24, in force from 2014-11-23) and art. 114 was not changed, so that reference has no object if the
  revocation flag is read as current law. No theorem: it is a fact of the data, not a computed consequence.
* `antecedencia51_vs_mes`: a change announced exactly 30 days ahead can take effect before the one month of the Banco
  de Portugal (51 n.º 2) is over: by one day, exactly when that month has 31 days. Arts. 40 and 42 ask for one month.
* `leituras_56A`: 56-A n.º 7 ("antes do final do prazo inicial de dois meses ... ou da tomada de uma decisão conjunta").
* `afim_fora_85A`: relatives by marriage are presumed to be indirect beneficiaries (85 n.º 2) but are the only family
  members missing from the documentation duty of 85-A.
* `reserva97_nunca_chega`: an institution whose free reserves and retained earnings exceed its legal
  reserve, and that retains all its profits, never reaches the limit of 97 n.º 1, because the limit grows faster.
* `lista110_max_49`: at most 49 shareholders have to be in the list of art. 110.
* `leituraA_114_inutil`: if the two years of art. 114 start at the acquisition, they end before the three years that
  art. 101 already gives for any holding; for art. 101 the exception is useful only if they start with the excess.


## Left out
43 n.º 3, 43-C n.º 1 c), e), h) and n.º 4, and 115-G n.º 5 (references); 56-A n.ºs 1, 5, 6, 8 (form and effects of the decisions) and 10 (power to refer);
58 n.º 4, 115-G n.ºs 1, 3, 4 (reporting to the EBA, regulations); 85 n.º 9, 115-X n.ºs 1, 2, 7, 8 (annual reports, systems);
90-A n.ºs 1 to 3, 7, 8; 97 n.ºs 2 and 3; 115-W n.ºs 4 and 5; 116-B n.ºs 1 to 3 and 5 to 10 (content of the review);
116-C n.º 2 (open list of measures) and n.º 8 (extension to financial holding companies).
-/

namespace Law.Acts.DL_298_1992.P002

open Law Law.Date
open Law.Prazos (Cal roll ccOpen ccEnd addMonths)

/-! ## Counting -/

/-- End of a continuous period of `n` days that starts on day `s`.
Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 b), d), e) (vigor 1900-01-01). -/
def fimDias (C : Cal) (s n : Nat) : Nat := ccEnd C s n

/-- End of a continuous period of `k` months that starts on date `t`.
Source: DL 298/1992 [corpo] art. 12-A n.º 1 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 c), e) (vigor 1900-01-01). -/
def fimMeses (C : Cal) (t : Date) (k : Nat) : Nat := roll (ccOpen C) (addMonths t k).toDays

/-- Date `k` months before `t`, with the corresponding day or the last one of that month: the last
day for an act that must come `k` months before `t`.
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def mesesAntes (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - k
  let ano := total / 12
  let mes := total % 12 + 1
  ⟨ano, mes, min t.d (daysInMonth ano mes)⟩

/-- End of a 30-day or one-month period of the Banco de Portugal that was stopped for `parado` days
by requests for information, at most 60 days in all. `ultimo` is the last day of the period before
any move: the end moves from a Sunday or holiday only once, after the stopped days are added.

Source: DL 298/1992 [corpo] art. 12-A n.ºs 2, 3 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279
e) (vigor 1900-01-01). -/
def fimComInterrupcao (C : Cal) (ultimo parado : Nat) : Nat :=
  roll (ccOpen C) (ultimo + min parado 60)

/-- Without a stop, the period ends where `fimMeses` says. -/
theorem fimComInterrupcao_sem_paragem (C : Cal) (t : Date) (k : Nat) :
    fimComInterrupcao C (addMonths t k).toDays 0 = fimMeses C t k := rfl

open Law.Prazos (pt) in
/-- 30 days from 3 January 2026 end on Monday 2 February; with 6 days stopped they end on Sunday 8
February and move to the 9th. From 2 January, with the same stop, they end on Saturday the 7th. -/
example :
    fimComInterrupcao pt (Date.toDays ⟨2026, 1, 3⟩ + 30) 6 = Date.toDays ⟨2026, 2, 9⟩ ∧
    fimComInterrupcao pt (Date.toDays ⟨2026, 1, 2⟩ + 30) 6 = Date.toDays ⟨2026, 2, 7⟩ := by
  decide +kernel

/-- Authorities that receive or send communications. -/
inductive Autoridade | bancoDePortugal | cmvm | supervisorAcolhimento | esma
  deriving DecidableEq

/-! ## 42-A — subsidiaries in third countries -/

/-- Source: DL 298/1992 [corpo] art. 42-A n.º 1 (vigor 1900-01-01). Prior communication of the project: institution with its
seat in Portugal that wants a subsidiary in a country outside the European Community. -/
def deveComunicar42A (sedePortugal paisMembro : Bool) : Bool := sedePortugal && !paisMembro

/-- Source: DL 298/1992 [corpo] art. 42-A n.º 2 (vigor 1900-01-01). Refusal needs a justified reason; an inadequate financial
situation is the example given. -/
def podeRecusar42A (situacaoFinanceiraInadequada outroMotivoFundado : Bool) : Bool :=
  situacaoFinanceiraInadequada || outroMotivoFundado

/-- State of a project on a given day. -/
inductive Estado | pendente | recusada | naoRecusada
  deriving DecidableEq

/-- State on day `hoje` of a project communicated on `com`: `decisao` is the day of the decision and
whether it is a refusal; three months of silence mean refusal. A decision from before the
communication does not decide the project: «A decisão será tomada no prazo de três meses».

Source: DL 298/1992 [corpo] art. 42-A n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def estado42A (C : Cal) (com : Date) (decisao : Option (Nat × Bool)) (hoje : Nat) : Estado :=
  let silencio := if fimMeses C com 3 < hoje then Estado.recusada else .pendente
  match decisao with
  | none => silencio
  | some (d, recusa) =>
    if com.toDays ≤ d ∧ d ≤ hoje ∧ d ≤ fimMeses C com 3 then
      (if recusa then .recusada else .naoRecusada)
    else silencio

/-! ## 43 — freedom to provide services in the Union -/

/-- A service that an institution with its seat in Portugal wants to start providing. -/
structure Servico where
  /-- provided in another Member State -/
  noutroEstadoMembro : Bool
  /-- on the list of annex I to Directive 2013/36/EU -/
  naLista : Bool
  /-- the institution is authorised to provide it in Portugal -/
  autorizadoEmPortugal : Bool
  /-- provided through a permanent establishment of the institution in the recipient's country of residence -/
  porEstabelecimento : Bool

/-- Source: DL 298/1992 [corpo] art. 43 n.º 1 (vigor 2018-08-01). Prior notification to the Banco de Portugal, stating the
activities. -/
def deveNotificar43 (sedePortugal : Bool) (s : Servico) : Bool :=
  sedePortugal && s.noutroEstadoMembro && s.naLista && s.autorizadoEmPortugal && !s.porEstabelecimento

/-- Last day for the Banco de Portugal to send the notification to the host supervisor and certify
that the operations are covered by the authorisation: one month from the notification, plus the days
stopped.

Source: DL 298/1992 [corpo] art. 43 n.º 2 (vigor 2018-08-01), art. 12-A n.ºs 2, 3 (vigor
2022-12-10); DL 47344/1966 [anexo] art. 279 c), e) (vigor 1900-01-01). -/
def fimComunicacao43 (C : Cal) (notificacao : Date) (parado : Nat) : Nat :=
  fimComInterrupcao C (addMonths notificacao 1).toDays parado

/-- Source: DL 298/1992 [corpo] art. 43 n.ºs 2, 4 (vigor 2018-08-01). Who receives the information from the Banco de Portugal:
also the CMVM when some activity is financial intermediation. -/
def destinatarios43 (intermediacaoFinanceira : Bool) : List Autoridade :=
  .supervisorAcolhimento :: if intermediacaoFinanceira then [.cmvm] else []

/-! ## 43-A — qualifying holdings abroad -/

/-- Kind of company in which the holding is acquired. -/
inductive Alvo43A | instituicaoCreditoEstrangeira | instituicaoFinanceira | outra
  deriving DecidableEq

/-- Prior communication by an institution with its seat in Portugal: the holding is 10% or more of
the capital `capAlvo` of the target, or 2% or more of the capital `capProprio` of the acquirer.
`parte` is the part of the target's capital acquired, directly or indirectly, and `valor` the
amount compared with the acquirer's own capital. A financial institution counts wherever its seat
is: «instituições de crédito com sede no estrangeiro ou em instituições financeiras».

Source: DL 298/1992 [corpo] art. 43-A (vigor 2002-10-01). -/
def deveComunicar43A (alvo : Alvo43A) (parte capAlvo valor capProprio : Nat) : Prop :=
  alvo ≠ .outra ∧ (capAlvo ≤ 10 * parte ∨ 2 * capProprio ≤ 100 * valor)

/-- The two readings of "participações que representem" (only the 10% test, holding `prev` before the operation and
acquiring `parte`): counting the total instead of the operation adds exactly the operations below 10% that lead to a
total of 10% or more. -/
theorem leituras_43A (prev parte capAlvo : Nat) :
    (capAlvo ≤ 10 * (prev + parte) ∧ ¬ capAlvo ≤ 10 * parte) ↔
      (10 * parte < capAlvo ∧ capAlvo ≤ 10 * (prev + parte)) := by omega

/-! ## 43-C — investment services through tied agents -/

/-- Source: DL 298/1992 [corpo] art. 43-C n.º 1 a) (vigor 1900-01-01). The notifications of arts. 36 n.º 1 and 43 n.º 1 also go
to the CMVM. -/
def destinatariosNotificacao43C : List Autoridade := [.bancoDePortugal, .cmvm]

/-- Source: DL 298/1992 [corpo] art. 43-C n.º 1 b) (vigor 1900-01-01). Communications and certificates go to the host supervisor
only if both the Banco de Portugal and the CMVM are in favour. -/
def podeTransmitir43C (favoravelBdP favoravelCMVM : Bool) : Bool := favoravelBdP && favoravelCMVM

/-- Source: DL 298/1992 [corpo] art. 43-C n.º 1 d) (vigor 1900-01-01). What can be provided: investment services and activities
(section A) and ancillary services (section B), the latter only together with one of the former. -/
def ofertaAdmissivel43C (temSecaoA temSecaoB temOutros : Bool) : Bool :=
  !temOutros && (!temSecaoB || temSecaoA)

/-- Content of a notification under arts. 36 n.º 1 or 43 n.º 1 for tied agents. -/
structure Notificacao43C where
  /-- the institution intends to use tied agents in the host State -/
  recorreAgentes : Bool
  /-- the institution has a branch in the host State -/
  temSucursal : Bool
  /-- the agent is established in the host State -/
  agenteNoAcolhimento : Bool
  indicaIntencao : Bool
  indicaIdentidadeEEstado : Bool
  /-- programme of activities with services, use of the agent and organisational structure -/
  indicaPrograma : Bool
  /-- address where documents can be obtained and names of those who manage the agents -/
  indicaEnderecoEResponsaveis : Bool

/-- The notification has what alínea f) adds: the intention always, identity and State of the agents
if they are used, the programme if there is no branch and the agent is in the host State, the
address and the persons responsible. What arts. 36 n.º 1 and 43 n.º 1 themselves require is still
needed and is not tested here.

Source: DL 298/1992 [corpo] art. 43-C n.º 1 f) (vigor 1900-01-01). -/
def completa43C (n : Notificacao43C) : Bool :=
  n.indicaIntencao && (!n.recorreAgentes || n.indicaIdentidadeEEstado) &&
  (!(!n.temSucursal && n.agenteNoAcolhimento) || n.indicaPrograma) && n.indicaEnderecoEResponsaveis

/-- A change is communicated in writing to both the Banco de Portugal and the CMVM at least one
month before it is implemented, counted back: «com a antecedência mínima de um mês face à data da
sua implementação».

Source: DL 298/1992 [corpo] art. 43-C n.º 1 g) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01). -/
def alteracaoRegular43C (comunicacao implementacao : Date) (porEscrito aoBdP aCMVM : Bool) : Prop :=
  comunicacao.toDays ≤ (mesesAntes implementacao 1).toDays ∧ porEscrito ∧ aoBdP ∧ aCMVM

/-- For a change on 28 February 2026 the last day is 28 January; the 31st is too late. -/
example : alteracaoRegular43C ⟨2026, 1, 28⟩ ⟨2026, 2, 28⟩ true true true ∧
    ¬ alteracaoRegular43C ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ true true true := by
  unfold alteracaoRegular43C; decide

/-- The subparagraphs of art. 43-C n.º 1. -/
inductive Alinea43C | a | b | c | d | e | f | g | h
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 43-C n.º 2 (vigor 1900-01-01). The CMVM sends to the host supervisor the information of
b), c), e), f), g) and h); a) and d) involve no transmission. -/
def transmite43C : Alinea43C → Option Autoridade
  | .a | .d => none
  | _ => some .cmvm

/-- Rules that govern the use of a tied agent. -/
inductive Regime43C | sucursalExistente | estabelecimentoDeSucursal | prestacaoDeServicos
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 43-C n.ºs 1, 3 (vigor 1900-01-01). An agent established in another Member State is treated
as the branch that the institution already has there or, if it has none, under the rules for establishing a branch; an
agent established in Portugal falls under the provision of services. -/
def regime43C (agenteNoutroEstado temSucursalAi : Bool) : Regime43C :=
  if agenteNoutroEstado then (if temSucursalAi then .sucursalExistente else .estabelecimentoDeSucursal)
  else .prestacaoDeServicos

/-- Source: DL 298/1992 [corpo] art. 43-C n.ºs 5, 6 (vigor 1900-01-01). When the Banco de Portugal or the CMVM is notified that an
institution breaches rules whose supervision does not belong to the host supervisor, measures must be adopted and the
CMVM communicates them to the authorities listed. `none`: no duty under this article. -/
def medidas43C (notificadoIncumprimento competeAoAcolhimento : Bool) : Option (List Autoridade) :=
  if notificadoIncumprimento && !competeAoAcolhimento then some [.supervisorAcolhimento, .esma] else none

/-! ## 50 and 51 — branches of institutions authorised in the Union -/

/-- The branch can be established on day `hoje`: the Banco de Portugal has notified it
(`notificacao` is the day of receipt), or two months have passed in silence since it received the
communication of art. 49 (`rececao`). A notification from before that receipt does not count:
«Recebida a comunicação […], após o que notificará a instituição de crédito».

Source: DL 298/1992 [corpo] art. 50 n.ºs 1, 2 (vigor 2018-08-01); DL 47344/1966 [anexo] art. 279 c),
e) (vigor 1900-01-01). -/
def podeEstabelecer50 (C : Cal) (rececao : Date) (notificacao : Option Nat) (hoje : Nat) : Prop :=
  (∃ d, notificacao = some d ∧ rececao.toDays ≤ d ∧ d ≤ hoje) ∨ fimMeses C rececao 2 < hoje

/-- Source: DL 298/1992 [corpo] art. 50 n.º 2 (vigor 2018-08-01). It can start its activity once the rules on registration are also
complied with. -/
def podeIniciar50 (C : Cal) (rececao : Date) (notificacao : Option Nat) (registoCumprido : Bool) (hoje : Nat) : Prop :=
  podeEstabelecer50 C rececao notificacao hoje ∧ registoCumprido = true

/-- Source: DL 298/1992 [corpo] art. 50 n.º 3 (vigor 2018-08-01). The information is sent to the CMVM when the programme includes
financial intermediation. -/
def enviaCMVM50 (intermediacaoFinanceira : Bool) : Bool := intermediacaoFinanceira

/-- Elements of the communication of art. 49 n.º 1: a) programme, b) address, c) persons responsible, d) own funds,
e) solvency ratio, f) deposit guarantee, g) investor compensation. -/
inductive Elemento49 | a | b | c | d | e | f | g
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 51 n.º 1 (vigor 2015-03-31). Changes that must be communicated: elements a) to c) and f) of
art. 49 n.º 1. -/
def alteracaoComunicavel51 : Elemento49 → Bool
  | .a | .b | .c | .f => true
  | .d | .e | .g => false

/-- Source: DL 298/1992 [corpo] art. 51 n.º 1 (vigor 2015-03-31). A change that takes effect on day `alteracao` was regularly
communicated on day `comunicacao`: in writing and 30 days ahead, or no communication is due. -/
def alteracaoRegular51 (e : Elemento49) (comunicacao alteracao : Nat) (porEscrito : Bool) : Prop :=
  alteracaoComunicavel51 e = true → comunicacao + 30 ≤ alteracao ∧ porEscrito = true

/-- Period of the Banco de Portugal to organise supervision after a change: one month instead of
two, plus the days stopped.

Source: DL 298/1992 [corpo] art. 51 n.º 2 (vigor 2015-03-31), art. 50 n.º 1 (vigor 2018-08-01), art.
12-A n.ºs 2, 3 (vigor 2022-12-10); DL 47344/1966 [anexo] art. 279 c), e) (vigor 1900-01-01). -/
def fimSupervisao51 (C : Cal) (comunicacao : Date) (parado : Nat) : Nat :=
  fimComInterrupcao C (addMonths comunicacao 1).toDays parado

/-- One month after a date is later than 30 days after it exactly when the month of that date has 31 days and the next
month has a corresponding day; the difference is then one day. So the minimum notice of 51 n.º 1 can expire before the
one month of 51 n.º 2. -/
theorem antecedencia51_vs_mes (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    (addMonths t 1).toDays ≤ t.toDays + 31 ∧
    (t.toDays + 30 < (addMonths t 1).toDays ↔
      daysInMonth t.y t.m = 31 ∧ t.d ≤ (addMonths t 1).d) := by
  obtain ⟨y, m, d⟩ := t
  simp only at hy
  unfold Date.valid at hv
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨hm1, hm2⟩, hd1⟩, hd2⟩ := hv
  have hL : ∀ z, isLeap z = true ↔ (z % 4 = 0 ∧ z % 100 ≠ 0) ∨ z % 400 = 0 := by
    intro z; simp [isLeap]
  have hL0 := hL y
  have hL1 := hL (y+1)
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    omega
  cases h1 : isLeap y <;> cases h2 : isLeap (y+1) <;> simp only [h1, h2] at hL0 hL1 <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
  simp [addMonths, toDays, daysInMonth, h1] at hd2 ⊢ <;> omega

/-! ## 56-A — significant branch -/

/-- Source: DL 298/1992 [corpo] art. 56-A n.º 2 a) (vigor 1900-01-01). One of the reasons the request indicates: the branch holds
more than 2% of the deposits in Portugal. -/
def quotaRelevante56A (depositosSucursal depositosPortugal : Nat) : Prop :=
  2 * depositosPortugal < 100 * depositosSucursal

/-- Source: DL 298/1992 [corpo] art. 56-A n.º 4 (vigor 1900-01-01). End of the initial two months, from receipt of the request. -/
def fimInicial56A (C : Cal) (rececao : Date) : Nat := fimMeses C rececao 2

/-- Source: DL 298/1992 [corpo] art. 56-A n.º 4 (vigor 1900-01-01). End of the new two months in which the Banco de Portugal decides
alone. -/
def fimDecisaoPropria56A (C : Cal) (rececao : Date) : Nat := fimMeses C (ofDays (fimInicial56A C rececao)) 2

/-- The matter was referred to the EBA (day `x`) before the joint decision, if there was one. -/
def antesDaConjunta (conjunta : Option Nat) (x : Nat) : Bool :=
  match conjunta with
  | none => true
  | some c => decide (x < c)

/-- Source: DL 298/1992 [corpo] art. 56-A n.º 7 (vigor 1900-01-01). The referral to the European Banking Authority on day `x` binds
the Banco de Portugal. `literal := true`: before the end of the two months *or* before the joint decision.
`literal := false`: before whichever of the two comes first. -/
def remessaEficaz56A (literal : Bool) (C : Cal) (rececao : Date) (conjunta : Option Nat) (x : Nat) : Bool :=
  if literal then decide (x ≤ fimInicial56A C rececao) || antesDaConjunta conjunta x
  else decide (x ≤ fimInicial56A C rececao) && antesDaConjunta conjunta x

/-- Where the decision on the significance of the branch comes from. -/
inductive Origem56A
  /-- joint decision of the authorities (n.º 3) -/
  | conjunta
  /-- the Banco de Portugal waits for the EBA and decides accordingly (n.º 7) -/
  | conformeABE
  /-- own decision of the Banco de Portugal, until the given day (n.º 4) -/
  | propria (ate : Nat)
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 56-A n.ºs 3, 4, 7, 9 (vigor 1900-01-01). Origin of the decision on a request received on
`rececao`: `conjunta` is the day of a joint decision and `remessa` the day of a referral to the EBA. The same rule applies, with the
roles exchanged, to requests made to the Banco de Portugal by a host State. -/
def origem56A (literal : Bool) (C : Cal) (rececao : Date) (conjunta remessa : Option Nat) : Origem56A :=
  if (match remessa with | none => false | some x => remessaEficaz56A literal C rececao conjunta x) then .conformeABE
  else match conjunta with
    | some c => if c ≤ fimInicial56A C rececao then .conjunta else .propria (fimDecisaoPropria56A C rececao)
    | none => .propria (fimDecisaoPropria56A C rececao)

/-- The readings of n.º 7 differ exactly for a referral after the two months but before any joint decision, and for a
referral within the two months but not before the joint decision. -/
theorem leituras_56A (C : Cal) (r : Date) (conj : Option Nat) (x : Nat) :
    remessaEficaz56A true C r conj x ≠ remessaEficaz56A false C r conj x ↔
      (fimInicial56A C r < x ∧ antesDaConjunta conj x = true) ∨
      (x ≤ fimInicial56A C r ∧ antesDaConjunta conj x = false) := by
  unfold remessaEficaz56A
  by_cases h : x ≤ fimInicial56A C r <;> cases antesDaConjunta conj x <;> simp [h] <;> omega

/-! ## 58 — authorisation of branches of third-country institutions -/

/-- Elements of the request: those of art. 49 n.º 1 and those of art. 58 n.º 2 a) to e). -/
inductive Elemento58
  | do49 (e : Elemento49) | segurancaEMeios | implantacao | contasPrevisionais (ano : Nat) | contratoSociedade
  | compromissoDeposito
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 58 n.º 2 (vigor 2022-12-10). Everything the request must contain; projected accounts for each
of the first three years. -/
def exigidos58 : List Elemento58 :=
  [.do49 .a, .do49 .b, .do49 .c, .do49 .d, .do49 .e, .do49 .f, .do49 .g, .segurancaEMeios, .implantacao,
   .contasPrevisionais 1, .contasPrevisionais 2, .contasPrevisionais 3, .contratoSociedade, .compromissoDeposito]

/-- A request for authorisation of a branch and what the Banco de Portugal finds. -/
structure Pedido58 where
  entregues : List Elemento58
  /-- the request has inaccuracies or falsehoods (art. 20 n.º 1 b)) -/
  inexatidoes : Bool
  /-- technical means and financial resources are enough for the operations (art. 20 n.º 1 f)) -/
  meiosSuficientes : Bool
  /-- the requirements of art. 57 are met (cooperation and tax agreements, no more favourable treatment) -/
  requisitos57 : Bool

/-- Source: DL 298/1992 [corpo] art. 58 n.º 2 (vigor 2022-12-10). The request has all its elements. -/
def completo58 (p : Pedido58) : Bool := exigidos58.all (fun e => p.entregues.contains e)

/-- Source: DL 298/1992 [corpo] art. 58 n.º 3 (vigor 2022-12-10); art. 20 n.º 1 a), b), f) (vigor 2022-12-10). Cases in which the Banco de
Portugal may refuse ("pode recusar"); for a new institution the same grounds make refusal compulsory (art. 20). -/
def podeRecusar58 (p : Pedido58) : Bool :=
  !completo58 p || p.inexatidoes || !p.meiosSuficientes || !p.requisitos57

/-- Source: DL 298/1992 [corpo] art. 58 n.º 1 (vigor 2022-12-10). The branch can be established only with the authorisation. -/
def podeEstabelecer58 (autorizada : Bool) : Bool := autorizada

/-! ## 62 — representative offices -/

/-- Source: DL 298/1992 [corpo] art. 62 n.º 1 (vigor 1900-01-01). Registration needs a certificate of the supervisors of the country
of origin that specifies the legal regime of the institution. -/
def registoInstruido62 (certificadoDaOrigem especificaRegime : Bool) : Bool := certificadoDaOrigem && especificaRegime

/-- Source: DL 298/1992 [corpo] art. 62 n.º 2 (vigor 1900-01-01). Last day to start the activity: three months from the registration,
or six if the Banco de Portugal extends the period for a justified reason. -/
def fimInicio62 (C : Cal) (registo : Date) (prorrogado motivoFundado : Bool) : Nat :=
  fimMeses C registo (if prorrogado && motivoFundado then 6 else 3)

/-- Source: DL 298/1992 [corpo] art. 62 n.ºs 1, 2 (vigor 1900-01-01). The office started regularly: after its registration and within
the period. -/
def inicioRegular62 (C : Cal) (registo : Option Date) (prorrogado motivoFundado : Bool) (inicio : Nat) : Prop :=
  ∃ r, registo = some r ∧ r.toDays ≤ inicio ∧ inicio ≤ fimInicio62 C r prorrogado motivoFundado

/-! ## 71 — registration -/

/-- What is to be registered. -/
inductive Registo71
  /-- initial registration of a credit institution -/
  | inicialInstituicao
  /-- authorisation of foreign entities to establish in Portugal -/
  | habilitacaoEstrangeira
  /-- any other without which the activity is not allowed -/
  | condicaoDaAtividade
  | outro
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 71 n.ºs 1, 2 (vigor 2014-11-23). Last day to apply for registration of a fact of day `facto`: 30
days, or no time limit (`none`). -/
def fimRequerimento71 (C : Cal) (r : Registo71) (facto : Nat) : Option Nat :=
  match r with
  | .outro => some (fimDias C facto 30)
  | _ => none

/-- Source: DL 298/1992 [corpo] art. 71 n.º 3 (vigor 2014-11-23). Refusal for defects that the interested parties could correct: only
after they were notified to correct them in a reasonable period and did not. -/
def recusaPorInsuficiencia71 (insuficienciaSuprivel notificados prazoRazoavelDecorrido supriram : Bool) : Bool :=
  insuficienciaSuprivel && notificados && prazoRazoavelDecorrido && !supriram

/-- Further information asked by the Banco de Portugal. -/
inductive Informacoes71 | naoPedidas | porReceber | recebidas (dia : Nat)

/-- Source: DL 298/1992 [corpo] art. 71 n.º 4 (vigor 2014-11-23). Day on which the 30 days start: receipt of the properly documented
request, or receipt of the further information if it was asked; they do not run while it is missing. -/
def inicio71 (pedidoInstruido : Nat) : Informacoes71 → Option Nat
  | .naoPedidas => some pedidoInstruido
  | .porReceber => none
  | .recebidas d => some d

/-- The registration is deemed made on day `hoje`: the 30 days are over and the Banco de Portugal
did not object between the request and their end: «se o Banco de Portugal nada objectar no prazo de
30 dias a contar da data em que receber o pedido devidamente instruído». An objection made after the
request but before the further information arrives still counts.

Source: DL 298/1992 [corpo] art. 71 n.º 4 (vigor 2014-11-23); DL 47344/1966 [anexo] art. 279 b), e)
(vigor 1900-01-01). -/
def registoTacito71 (C : Cal) (pedidoInstruido : Nat) (info : Informacoes71) (objecao : Option Nat) (hoje : Nat) : Prop :=
  ∃ s, inicio71 pedidoInstruido info = some s ∧ fimDias C s 30 < hoje ∧
    ¬ ∃ dia, objecao = some dia ∧ pedidoInstruido ≤ dia ∧ dia ≤ fimDias C s 30

/-- Source: DL 298/1992 [corpo] art. 71 n.º 5 (vigor 2014-11-23). Certificates for whoever shows a legitimate interest. -/
def direitoCertidao71 (interesseLegitimo : Bool) : Bool := interesseLegitimo

/-! ## 85 and 85-A — credit to members of the governing bodies -/

/-- Family links that arts. 85 and 85-A mention or leave out. -/
inductive Familiar | conjuge | unidoDeFacto | parente1 | afim1
  deriving DecidableEq

/-- Link between the beneficiary and the members of the management or supervisory bodies. -/
inductive Beneficiario
  | membro
  /-- company or other entity directly or indirectly dominated by a member -/
  | entidadeDeMembro
  | familiar (f : Familiar)
  /-- company directly or indirectly dominated by one or more of those family members -/
  | sociedadeDeFamiliar (f : Familiar)
  | terceiro
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 85 n.º 2 (vigor 2017-11-25). Beneficiaries for whom the indirect character of the credit is
presumed: spouse, de facto partner, relative by blood or marriage in the first degree, and companies they dominate. -/
def presumido85 : Beneficiario → Bool
  | .familiar _ | .sociedadeDeFamiliar _ => true
  | _ => false

/-- Form of the operation. -/
inductive Forma85 | creditoOuGarantia | aquisicaoDeCapital
  deriving DecidableEq

/-- An operation of a credit institution. -/
structure Operacao85 where
  beneficiario : Beneficiario
  forma : Forma85
  /-- proved that a member is the indirect beneficiary, whoever receives the credit -/
  indiretoProvado : Bool
  /-- the presumption was rebutted before the board of directors … -/
  ilididaPeranteAdministracao : Bool
  /-- … before the credit was granted … -/
  ilididaAntesDaConcessao : Bool
  /-- … with prior communication to the Banco de Portugal -/
  comunicadaAoBdP : Bool
  /-- operation of a social nature or purpose, or resulting from staff policy -/
  socialOuPessoal : Bool
  /-- credit from the use of a credit card linked to the deposit account -/
  cartaoDeCredito : Bool
  /-- on terms similar to those for other clients of similar profile and risk -/
  condicoesSimilares : Bool
  /-- the beneficiary is a credit institution, financial company or SGPS inside the perimeter of consolidated supervision -/
  noPerimetro : Bool
  /-- the beneficiary is a pension fund manager, insurer, broker or insurance intermediary that dominates or is dominated by
  an entity of that perimeter -/
  seguradoraLigadaAoPerimetro : Bool

/-- Source: DL 298/1992 [corpo] art. 85 n.º 2 (vigor 2017-11-25). The presumption was rebutted in the way the law accepts. -/
def ilidida85 (o : Operacao85) : Bool :=
  o.ilididaPeranteAdministracao && o.ilididaAntesDaConcessao && o.comunicadaAoBdP

/-- Source: DL 298/1992 [corpo] art. 85 n.ºs 1, 2, 3 (vigor 2017-11-25). The operation favours, directly or indirectly, a member or an
entity dominated by one. The acquisition of capital counts as credit and concerns only companies and other entities. -/
def abrangida85 (o : Operacao85) : Bool :=
  match o.forma, o.beneficiario with
  | .aquisicaoDeCapital, .membro | .aquisicaoDeCapital, .familiar _ | .aquisicaoDeCapital, .terceiro => false
  | _, .membro | _, .entidadeDeMembro => true
  | _, b => o.indiretoProvado || (presumido85 b && !ilidida85 o)

/-- Source: DL 298/1992 [corpo] art. 85 n.º 4 (vigor 2017-11-25). Operations not subject to the prohibition by their nature. -/
def ressalvada85 (o : Operacao85) : Bool := o.socialOuPessoal || (o.cartaoDeCredito && o.condicoesSimilares)

/-- Source: DL 298/1992 [corpo] art. 85 n.º 7 (vigor 2017-11-25). Beneficiaries to which n.ºs 1 to 4 do not apply. -/
def excluida85 (o : Operacao85) : Bool := o.noPerimetro || o.seguradoraLigadaAoPerimetro

/-- Source: DL 298/1992 [corpo] art. 85 n.ºs 1, 2, 3, 4, 7 (vigor 2017-11-25). The operation is prohibited. -/
def proibida85 (o : Operacao85) : Bool := abrangida85 o && !ressalvada85 o && !excluida85 o

/-- A member and his link to the beneficiary of one operation. -/
structure Membro85 where
  /-- manages the beneficiary or has a qualifying holding in it -/
  gestorOuParticipacaoQualificada : Bool

/-- Source: DL 298/1992 [corpo] art. 85 n.º 8 (vigor 2017-11-25). The member cannot take part in the assessment and decision:
`incluidaN1` says that the company is one of those of n.º 1 and `casoN7` that the operation falls under n.º 7. `literal := true` bars every
member in the cases of n.º 7; `literal := false` only the members linked to the beneficiary. -/
def impedido85 (literal incluidaN1 casoN7 : Bool) (m : Membro85) : Bool :=
  (!incluidaN1 && m.gestorOuParticipacaoQualificada) ||
  (casoN7 && (literal || m.gestorOuParticipacaoQualificada))

/-- The "restantes membros" of the management body. -/
def restantes85 (literal incluidaN1 casoN7 : Bool) (orgao : List Membro85) : List Membro85 :=
  orgao.filter (fun m => !impedido85 literal incluidaN1 casoN7 m)

/-- Approval in the cases of n.º 8: at least two thirds of the remaining members of the management
body, of whom there must be at least one, and a favourable opinion of the supervisory body.

Source: DL 298/1992 [corpo] art. 85 n.º 8 (vigor 2017-11-25). -/
def aprovada85 (restantes favoraveis : Nat) (parecerFavoravel : Bool) : Prop :=
  0 < restantes ∧ favoraveis ≤ restantes ∧ 2 * restantes ≤ 3 * favoraveis ∧ parecerFavoravel = true

/-- Read literally, in the cases of n.º 7 no member of the management body is left to vote. -/
theorem literal85_sem_restantes (incluidaN1 : Bool) (orgao : List Membro85) :
    restantes85 true incluidaN1 true orgao = [] := by
  simp [restantes85, impedido85]

/-- So, read literally, no credit of n.º 7 can be approved. -/
theorem literal85_nunca_aprova (incluidaN1 : Bool) (orgao : List Membro85) (favoraveis : Nat)
    (parecer : Bool) :
    ¬ aprovada85 (restantes85 true incluidaN1 true orgao).length favoraveis parecer := by
  simp [aprovada85, literal85_sem_restantes]

/-- With the other reading, in the cases of n.º 7 the remaining members are exactly those who are not managers of the beneficiary and have no qualifying holding in it. -/
theorem coerente85_restantes (incluidaN1 : Bool) (orgao : List Membro85) (m : Membro85) :
    m ∈ restantes85 false incluidaN1 true orgao ↔
      m ∈ orgao ∧ m.gestorOuParticipacaoQualificada = false := by
  cases incluidaN1 <;> simp [restantes85, impedido85]

/-- Source: DL 298/1992 [corpo] art. 85 n.º 6 (vigor 2017-11-25); art. 109 n.ºs 1, 2, 3 (vigor 2017-11-25). When the Banco de Portugal
extends art. 109 to members of other bodies with equivalent functions and the entities they dominate, a credit needs: at most 10% of own funds for the
member and his entities, at most 30% for all, two thirds of the management body and a favourable opinion of the
supervisory body. Without that decision this paragraph imposes nothing. -/
def conforme85n6 (determinado : Bool) (fundosProprios individual : Nat) (todos : List Nat)
    (membrosAdm favoraveis : Nat) (parecerFavoravel : Bool) : Prop :=
  determinado = true →
    Law.Financeiro.RGICSF.limiteIndividual109 fundosProprios individual ∧
    Law.Financeiro.RGICSF.limiteAgregado109 fundosProprios todos ∧
    2 * membrosAdm ≤ 3 * favoraveis ∧ parecerFavoravel = true

/-- Source: DL 298/1992 [corpo] art. 85-A b) (vigor 2012-12-10). Family members whose loans must be documented: spouse, de facto partner
and relative by blood in the first degree. -/
def familiar85A : Familiar → Bool
  | .conjuge | .unidoDeFacto | .parente1 => true
  | .afim1 => false

/-- What links a company to a member of the bodies, or to a family member of art. 85-A b). -/
structure Ligacao85A where
  /-- `none`: the person is a member; `some f`: a family member of one -/
  pessoa : Option Familiar
  /-- holding in capital and in votes, in basis points (10% = 1000) -/
  capitalPb : Nat
  votosPb : Nat
  influenciaSignificativa : Bool
  direcaoDeTopo : Bool
  membroAdministracao : Bool

/-- Borrower for the purposes of art. 85-A. -/
inductive Mutuario85A | membro | familiar (f : Familiar) | sociedade (l : Ligacao85A) | outro

/-- Source: DL 298/1992 [corpo] art. 85-A (vigor 2012-12-10). The institution documents the loan and gives the data to the Banco de
Portugal on request: members, family members, and companies in which one of them has 10% or more of capital or votes, significant
influence, a senior management position or a seat on the board. -/
def documentar85A : Mutuario85A → Bool
  | .membro => true
  | .familiar f => familiar85A f
  | .sociedade l =>
    (match l.pessoa with | none => true | some f => familiar85A f) &&
    (decide (1000 ≤ l.capitalPb) || decide (1000 ≤ l.votosPb) || l.influenciaSignificativa || l.direcaoDeTopo ||
      l.membroAdministracao)
  | .outro => false

/-- Every family member of 85-A is covered by the presumption of 85 n.º 2; the converse fails exactly for relatives by
marriage. -/
theorem afim_fora_85A (f : Familiar) :
    presumido85 (.familiar f) = true ∧ (documentar85A (.familiar f) = false ↔ f = .afim1) := by
  cases f <;> simp [presumido85, documentar85A, familiar85A]

/-! ## 90-A and 90-D — records and suspension of sales -/

/-- Source: DL 298/1992 [corpo] art. 90-A n.º 4 (vigor 2018-08-01). Years for which communications with clients for the conclusion of
contracts are kept: five, or more and up to seven if an aviso says so. -/
def anosConservacao90A (aviso : Option Nat) : Nat :=
  match aviso with
  | some a => if 5 < a ∧ a ≤ 7 then a else 5
  | none => 5

/-- Source: DL 298/1992 [corpo] art. 90-A n.ºs 4, 5 (vigor 2018-08-01). A record (telephone calls and electronic communications included) whose
period started on `inicio` must still be kept on day `hoje`. -/
def deveConservar90A (C : Cal) (inicio : Date) (aviso : Option Nat) (hoje : Nat) : Prop :=
  inicio.toDays ≤ hoje ∧ hoje ≤ fimMeses C inicio (12 * anosConservacao90A aviso)

/-- Source: DL 298/1992 [corpo] art. 90-A n.º 6 (vigor 2018-08-01). Staff and service providers communicate with clients for the
conclusion of contracts only with equipment supplied or authorised by the institution. -/
def equipamentoRegular90A (fornecido autorizado : Bool) : Bool := fornecido || autorizado

/-- Source: DL 298/1992 [corpo] art. 90-D n.º 1 (vigor 2018-08-01). Grounds for suspending the sale of deposits and credit products: no
effective approval process developed or applied, or other breach of arts. 90-B and 90-C, and in both cases a risk of
seriously harming clients. -/
def fundamento90D (processoDesenvolvido processoAplicado cumpre90Be90C riscoSerioClientes : Bool) : Bool :=
  (!(processoDesenvolvido && processoAplicado) || !cumpre90Be90C) && riscoSerioClientes

/-- Source: DL 298/1992 [corpo] art. 90-D n.º 2 (vigor 2018-08-01). Form of the measure: necessary, adequate and proportionate, and after
hearing the interested party unless that endangers its purpose or effectiveness. -/
def procedimento90D (proporcional audicao audicaoPoeEmRisco : Bool) : Bool :=
  proporcional && (audicao || audicaoPoeEmRisco)

/-- Source: DL 298/1992 [corpo] art. 90-D n.º 3 (vigor 2018-08-01). Admissible duration in days: `inicial` plus the extensions, each with
its length and whether the grounds of n.º 1 persisted; 180 days at most for everything. -/
def duracaoAdmissivel90D (inicial : Nat) (prorrogacoes : List (Nat × Bool)) : Prop :=
  inicial + (prorrogacoes.map (·.1)).sum ≤ 180 ∧ ∀ p ∈ prorrogacoes, p.2 = true

/-! ## 97 — legal reserve -/

/-- Source: DL 298/1992 [corpo] art. 97 n.º 1 (vigor 2002-10-01). Limit of the legal reserve: the share capital or, if larger, the sum of
free reserves and retained earnings. -/
def limite97 (capital livres transitados : Nat) : Nat := max capital (livres + transitados)

/-- Source: DL 298/1992 [corpo] art. 97 n.º 1 (vigor 2002-10-01). The amount `d` put into the legal reserve out of the net profit
`lucro` of the year is enough: at least 10% of it, or what is missing to reach the limit if that is less. -/
def dotacaoSuficiente97 (lucro reserva limite d : Nat) : Prop :=
  min lucro (10 * (limite - reserva)) ≤ 10 * d

/-- One year in which the profit is `10 * d`, the legal reserve gets the minimum `d` and all the rest stays in free
reserves or retained earnings. State: (legal reserve, free reserves + retained earnings). -/
def anoRetido (s : Nat × Nat) (d : Nat) : Nat × Nat := (s.1 + d, s.2 + 9 * d)

/-- If free reserves and retained earnings exceed the legal reserve and nothing is distributed, the legal reserve stays below
its limit whatever the profits and the number of years: the duty to allocate 10% never ends. -/
theorem reserva97_nunca_chega (capital : Nat) (ds : List Nat) (s : Nat × Nat) (h : s.1 < s.2) :
    (ds.foldl anoRetido s).1 < limite97 capital (ds.foldl anoRetido s).2 0 := by
  have key : ∀ (ds : List Nat) (s : Nat × Nat), s.1 < s.2 → (ds.foldl anoRetido s).1 < (ds.foldl anoRetido s).2 := by
    intro ds
    induction ds with
    | nil => intro s h; simpa using h
    | cons d ds ih => intro s h; exact ih _ (by simp only [anoRetido]; omega)
  have := key ds s h
  unfold limite97; omega

/-! ## 102-A — qualifying holding declared by the Banco de Portugal -/

/-- Source: DL 298/1992 [corpo] art. 102-A n.ºs 1, 2 (vigor 2002-10-01). At any time the Banco de Portugal may declare a holding
qualifying: relevant facts whose communication was omitted or wrong, or facts that can change the influence of the holder on
the management. -/
def podeDeclarar102A (factoRelevante comunicacaoOmitidaOuIncorreta podeAlterarInfluencia : Bool) : Bool :=
  (factoRelevante && comunicacaoOmitidaOuIncorreta) || podeAlterarInfluencia

/-- Last day for the decision when the interested party asked for the assessment of n.º 2: 30 days
from receipt of the request, plus the days stopped. `none`: no time limit when the Banco de Portugal
acts on its own. The article attaches no effect to silence.

Source: DL 298/1992 [corpo] art. 102-A n.º 3 (vigor 2002-10-01), art. 12-A n.ºs 2, 3 (vigor
2022-12-10); DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDecisao102A (C : Cal) (pedidoInteressado : Option Nat) (parado : Nat) : Option Nat :=
  pedidoInteressado.map (fun pedido => fimComInterrupcao C (pedido + 30) parado)

/-! ## 110 — list of shareholders -/

/-- Source: DL 298/1992 [corpo] art. 110 n.º 2 (vigor 1900-01-01). The shareholder must be in the list: holding above 2% of the
capital. -/
def incluir110 (capital participacao : Nat) : Bool := decide (2 * capital < 100 * participacao)

/-- Source: DL 298/1992 [corpo] art. 110 n.ºs 1, 3 (vigor 1900-01-01). The list was regularly published before a general meeting on day
`assembleia`: in two of the most read newspapers of the place of the seat, at least five days before, with the holdings. Not
required for meetings under art. 54 of the Código das Sociedades Comerciais. -/
def publicacaoRegular110 (assembleia publicacao jornais : Nat) (indicaParticipacoes artigo54CSC : Bool) : Prop :=
  artigo54CSC = false → publicacao + 5 ≤ assembleia ∧ 2 ≤ jornais ∧ indicaParticipacoes = true

/-- However the capital is divided, at most 49 shareholders have to be listed. -/
theorem lista110_max_49 (capital : Nat) (ps : List Nat) (hsum : ps.sum ≤ capital) :
    (ps.filter (incluir110 capital)).length ≤ 49 := by
  have key : ∀ ps : List Nat,
      (ps.filter (incluir110 capital)).length * (2 * capital + 1) ≤ 100 * ps.sum := by
    intro ps
    induction ps with
    | nil => simp
    | cons p ps ih =>
      by_cases h : 2 * capital < 100 * p
      · have hf : incluir110 capital p = true := by simp [incluir110, h]
        rw [List.filter_cons_of_pos hf, List.length_cons, List.sum_cons, Nat.succ_mul]
        omega
      · have hf : incluir110 capital p = false := by simp [incluir110, h]
        rw [List.filter_cons_of_neg (by simp [hf]), List.sum_cons]
        omega
  have h := key ps
  apply Nat.le_of_not_lt
  intro hlt
  have h2 := Nat.mul_le_mul_right (2 * capital + 1) (show 50 ≤ _ from hlt)
  omega

/-! ## 114 — acquisitions in repayment of own credit -/

/-- Source: DL 298/1992 [corpo] art. 114 (vigor 1900-01-01). Last day to regularise a situation that started on `inicio`: two years, plus
the months of an extension by the Banco de Portugal for a justified reason. -/
def fimRegularizacao114 (C : Cal) (inicio : Date) (mesesProrrogacao : Nat) (motivoFundado : Bool) : Nat :=
  fimMeses C inicio (24 + if motivoFundado then mesesProrrogacao else 0)

/-- Source: DL 298/1992 [corpo] art. 114 (vigor 1900-01-01). The excess over one of the three rules is tolerated on day `hoje`: it results
from an acquisition in repayment of the institution's own credit and the period is not over. -/
def toleradoPor114 (C : Cal) (reembolsoCreditoProprio : Bool) (inicio : Date) (mesesProrrogacao : Nat) (motivoFundado : Bool)
    (hoje : Nat) : Prop :=
  reembolsoCreditoProprio = true ∧ hoje ≤ fimRegularizacao114 C inicio mesesProrrogacao motivoFundado

/-- A date two years later is before the date three years later. -/
theorem dois_antes_tres (t : Date) (hv : t.valid = true) :
    (addMonths t 24).toDays < (addMonths t 36).toDays := by
  obtain ⟨y, m, d⟩ := t
  unfold Date.valid at hv
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    simp at hv; omega
  cases h2 : isLeap (y + 2) <;> cases h3 : isLeap (y + 3) <;>
  rcases this with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
  simp [addMonths, toDays, daysInMonth, h2, h3] at * <;> omega

/-- If the two years start at the acquisition, every day tolerated by art. 114 without extension is already inside the three
years of art. 101 n.º 1. -/
theorem leituraA_114_inutil (C : Cal) (aquisicao : Date) (hv : aquisicao.valid = true) (m hoje : Nat)
    (h : toleradoPor114 C true aquisicao m false hoje) : hoje ≤ fimMeses C aquisicao 36 := by
  have h1 := h.2
  simp only [fimRegularizacao114, Bool.false_eq_true, ↓reduceIte, Nat.add_zero] at h1
  exact Nat.le_trans h1 (Law.Prazos.roll_mono _ (Nat.le_of_lt (dois_antes_tres aquisicao hv)))

/-! ## 115-G — staff with high pay -/

/-- 1 000 000 euros in cents. -/
def milhao : Nat := 100000000

/-- Source: DL 298/1992 [corpo] art. 115-G n.º 2 (vigor 2022-12-10). Band of 1 000 000 euros in which a member of staff with yearly income
`r` (cents, per financial year) is reported to the Banco de Portugal; `none` below 1 000 000. Band `k` goes from `k` to `k + 1` million. -/
def escalao115G (r : Nat) : Option Nat := if milhao ≤ r then some (r / milhao) else none

/-- Source: DL 298/1992 [corpo] art. 115-G n.º 2 (vigor 2022-12-10). Number of staff reported in band `k`. -/
def numero115G (rendimentos : List Nat) (k : Nat) : Nat :=
  (rendimentos.filter (fun r => escalao115G r == some k)).length

/-! ## 115-W — comparison of internal methods -/

/-- Source: DL 298/1992 [corpo] art. 115-W n.ºs 1, 2 (vigor 2014-11-23). Yearly report of the results, with an explanation of the methods, to the
Banco de Portugal and the EBA: institutions authorised to use internal methods, for every risk except operational risk. -/
def deveComunicar115W (autorizadaMetodosInternos riscoOperacional : Bool) : Bool :=
  autorizadaMetodosInternos && !riscoOperacional

/-- Source: DL 298/1992 [corpo] art. 115-W n.ºs 1, 2 (vigor 2014-11-23). The duty was met in year `ano`: `comunicacoes` gives, for each report,
its year and whether it had the explanation and went to the Banco de Portugal and to the EBA. -/
def cumpriu115W (comunicacoes : List (Nat × Bool × Bool × Bool)) (ano : Nat) : Prop :=
  (ano, true, true, true) ∈ comunicacoes

/-- Source: DL 298/1992 [corpo] art. 115-W n.º 3 (vigor 2014-11-23). The Banco de Portugal may specify other reference portfolios: only after
consulting the EBA and with results reported separately for each set. -/
def carteirasProprias115W (consultouABE resultadosSeparados : Bool) : Bool := consultouABE && resultadosSeparados

/-- What the Banco de Portugal must do. -/
inductive Reacao115W | nenhuma | investigar | investigarECorrigir
  deriving DecidableEq

/-- Source: DL 298/1992 [corpo] art. 115-W n.º 6 (vigor 2014-11-23). Investigation if some institutions diverge significantly from most, or
if lack of uniformity leads to wide variation; corrective measures if the method clearly underestimates own funds requirements for reasons
other than differences in the underlying risks. -/
def reacao115W (divergeDaMaioria faltaUniformidadeComAmplaVariacao subestimacaoClara atribuivelAosRiscos : Bool) : Reacao115W :=
  if divergeDaMaioria || faltaUniformidadeComAmplaVariacao then
    (if subestimacaoClara && !atribuivelAosRiscos then .investigarECorrigir else .investigar)
  else .nenhuma

/-- Effects of a corrective measure named in art. 115-W n.º 7. -/
structure Medida115W where
  mantemObjetivos : Bool
  /-- a) leads to standardisation or preferred methods -/
  normaliza : Bool
  /-- b) creates wrong incentives -/
  incentivosErrados : Bool
  /-- c) encourages other institutions to adopt identical methods -/
  incentivaImitacao : Bool

/-- Source: DL 298/1992 [corpo] art. 115-W n.º 7 (vigor 2014-11-23). The measure is admissible. `literal := true` keeps the "ou" between the
three negative conditions; `literal := false` requires all three. -/
def medidaAdmissivel115W (literal : Bool) (m : Medida115W) : Bool :=
  m.mantemObjetivos &&
  (if literal then !m.normaliza || !m.incentivosErrados || !m.incentivaImitacao
   else !m.normaliza && !m.incentivosErrados && !m.incentivaImitacao)

/-- The readings differ exactly when the measure keeps the objectives of the method and has at least one of the three
defects but not all: the literal text then accepts it. -/
theorem leituras_115W (m : Medida115W) :
    (medidaAdmissivel115W true m = true ∧ medidaAdmissivel115W false m = false) ↔
      m.mantemObjetivos = true ∧ (m.normaliza || m.incentivosErrados || m.incentivaImitacao) = true ∧
      (m.normaliza && m.incentivosErrados && m.incentivaImitacao) = false := by
  obtain ⟨a, b, c, d⟩ := m
  cases a <;> cases b <;> cases c <;> cases d <;> decide

/-! ## 115-X — internal reports of irregularities -/

/-- Source: DL 298/1992 [corpo] art. 115-X n.º 3 (vigor 2012-12-10). Duty to report to the supervisory body: a person who learns, through his
functions, of a serious irregularity or signs of an infringement that may put the institution in financial imbalance. -/
def deveParticipar115X (conhecidoPorFuncoes irregularidadeGrave indiciosInfracao podeDesequilibrar : Bool) : Bool :=
  conhecidoPorFuncoes && (irregularidadeGrave || indiciosInfracao) && podeDesequilibrar

/-- Source: DL 298/1992 [corpo] art. 115-X n.º 4 (vigor 2012-12-10). Every report received is analysed and gives rise to a reasoned document
with the measures adopted or the reasons for adopting none. -/
def relatorioRegular115X (analisada fundamentado indicaMedidas justificaNaoAdocao : Bool) : Bool :=
  analisada && fundamentado && (indicaMedidas || justificaNaoAdocao)

/-- Source: DL 298/1992 [corpo] art. 115-X n.º 5 (vigor 2012-12-10). Reports and documents whose period started on `inicio` must still be kept
on day `hoje`: five years. -/
def deveConservar115X (C : Cal) (inicio : Date) (hoje : Nat) : Prop :=
  inicio.toDays ≤ hoje ∧ hoje ≤ fimMeses C inicio 60

/-- Source: DL 298/1992 [corpo] art. 115-X n.º 6 (vigor 2012-12-10). Disciplinary, civil or criminal proceedings of the institution against the author can be
based on the report: not on the report alone, unless it is deliberately and manifestly unfounded. -/
def procedimentoAdmissivel115X (soNaParticipacao deliberadamenteInfundada manifestamenteInfundada : Bool) : Bool :=
  !soNaParticipacao || (deliberadamenteInfundada && manifestamenteInfundada)

/-! ## 116-B — supervisory review -/

/-- Source: DL 298/1992 [corpo] art. 116-B n.º 4 (vigor 2022-12-10). The Banco de Portugal takes measures when the institution gave implicit
support to securitisations more than once. -/
def medidasApoioImplicito116B (vezes : Nat) : Bool := decide (1 < vezes)

/-- Source: DL 298/1992 [corpo] art. 116-B n.º 11 a) (vigor 2022-12-10). In one of the six shock scenarios the economic value of equity falls by more
than 15% of tier 1 own funds (`quedaValor`: fall in each scenario, negative for a gain). -/
def quedaValorRelevante116B (tier1 : Int) (quedaValor : Fin 6 → Int) : Prop := ∃ i, 15 * tier1 < 100 * quedaValor i

/-- Source: DL 298/1992 [corpo] art. 116-B n.ºs 11, 12 (vigor 2022-12-10). The Banco de Portugal must use its supervisory powers (those of n.º 13): fall in
economic value above the threshold, or a large reduction of net interest income in one of the two scenarios; not if it finds both that
the risk is adequately managed and that the institution is not excessively exposed. -/
def exercePoderes116B (tier1 : Int) (quedaValor : Fin 6 → Int) (grandeReducaoJuros : Fin 2 → Bool)
    (gestaoAdequada exposicaoExcessiva : Bool) : Prop :=
  (quedaValorRelevante116B tier1 quedaValor ∨ ∃ j, grandeReducaoJuros j = true) ∧
  ¬ (gestaoAdequada = true ∧ exposicaoExcessiva = false)

/-- Source: DL 298/1992 [corpo] art. 116-B n.º 13 (vigor 2022-12-10). The powers meant by n.ºs 11 and 12. -/
inductive Poder116B
  /-- a) the measures of art. 116-C -/
  | medidas116C
  /-- b) other modelling and parametric assumptions for the economic value of equity -/
  | pressupostosDeModelizacao

/-! ## 116-C — corrective measures -/

/-- Source: DL 298/1992 [corpo] art. 116-C n.º 1 (vigor 2022-12-10). On date `hoje` the Banco de Portugal may require immediate measures: the
institution does not comply, or there is information that it will not comply (`previsto` is the date of the expected breach) within one year. -/
def podeExigirMedidas116C (incumpre : Bool) (previsto : Option Date) (hoje : Date) : Prop :=
  incumpre = true ∨ ∃ p, previsto = some p ∧ p.toDays ≤ (addMonths hoje 12).toDays

/-- Source: DL 298/1992 [corpo] art. 116-C n.º 6 (vigor 2022-12-10). Additional information is redundant: the same or substantially identical information was
already communicated, or the Banco de Portugal can produce it. -/
def redundante116C (identicaJaComunicada podeSerProduzida : Bool) : Bool := identicaJaComunicada || podeSerProduzida

/-- Source: DL 298/1992 [corpo] art. 116-C n.ºs 5, 6, 7 (vigor 2022-12-10). Additional or more frequent reporting can be required: adequate and
proportionate, not redundant, and not already received in another format or level of detail, unless that difference prevents
information of the same quality and reliability. -/
def podeExigirReporte116C (adequadoEProporcional identicaJaComunicada podeSerProduzida recebidaNoutroFormato
    diferencaImpedeQualidade : Bool) : Bool :=
  adequadoEProporcional && !redundante116C identicaJaComunicada podeSerProduzida &&
  !(recebidaNoutroFormato && !diferencaImpedeQualidade)

end Law.Acts.DL_298_1992.P002
