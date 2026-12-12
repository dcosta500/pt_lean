import Law.Common
import Law.Prazos.Counting
import Law.Fiscal.CPPT

/-!
# CPPT (DL 433/99): competence, deadlines, certificates, notifications, declarations, anti-abuse rule, reclamação

## Articles formalized
DL 433/1999 [decreto] 7 (taxes administered by local authorities). CPPT, DL 433/1999 [anexo]: 11 (conflicts of
competence), 17 and 18 (lack of territorial competence, remittal), 21 and 22 (time limits for judges, MP and Fazenda
Pública), 24 (certificates), 27 (archives), 37 (incomplete notification), 38-A (Portal das Finanças), 39 (when a
notification is perfect), 43 (change of address), 53 (shelving), 56 (database of guidance), 58 (prior valuation),
59 (declarations and their replacement), 62 (assessment that follows a separate procedure), 63 (anti-abuse rule),
64 (rebuttal of presumptions), 73 (instruction of the reclamação graciosa), 77 (surcharge).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). Periods of the tax procedure are counted with `fimProc` / `fimProcMeses`
  (CPPT 20 n.º 1: Código Civil 279, end moved to the next open day); CC 279 d) makes "15 dias" two weeks. Periods of
  the judicial process are counted with `Law.Prazos.cpcEnd` (CPPT 20 n.º 2). Both hold for any calendar `C`. Periods
  that only measure how long something lasts, or that bind the internal work of a service (remittal in 48 hours,
  issue of certificates, cartas precatórias, archives, data from the AT), are nominal: start + n.
* Where the text does not say when a period starts, the start is a parameter and the docstring says so.
* 11: for two different bodies of one regional government or one municipality the article has no rule (`none`).
* 24 n.º 5: "períodos sucessivos de um ano, que não pode ultrapassar três anos" is read either as at most three years
  of extensions or as a total validity of at most three years; `leituras_prorrogacao` gives the only case that differs.
* 38-A n.º 3: "decorra um período mínimo de 10 dias" is read as a difference of at least 10 between the two dates.
* 39 n.º 10: "a contagem só se inicia no primeiro dia útil seguinte" is read as making that business day the first of
  the 15; the other reading (that day is the excluded start day), `notificacaoEletronicaDiaExcluido`, gives one day more.
* 39 n.º 11: "e nos casos em que se comprove …" is read as a second, independent ground of rebuttal.
* 39 n.º 12: the meaning and the date of the act are read as always required, the capacity of the author only when
  acting under delegation.
* 59 n.º 3: tax is one signed number, the net amount payable (negative for a refund), so "imposto superior ou reembolso
  inferior" is one comparison.
* 64 n.º 4: whether the general time limits "já tenham terminado" is an input (the text does not say at which moment).
* 77 n.º 2 is read together with n.º 1: the surcharge still needs a claim without reasonable grounds.

## Findings
* CPPT 59 n.º 3 b): the opening words, "quando desta declaração resultar imposto superior ou reembolso inferior ao
  anteriormente apurado", cover all three sub-items, but II) is for errors "de que resulte imposto de montante inferior
  ao liquidado". Read literally, II) can never apply when the tax previously determined is the tax assessed on the
  declaration (`subalineaII_inalcancavel`), and after the filing period this article admits no declaration that lowers the
  tax (`literal_nunca_favoravel`). `leituras_59_diferem` gives the exact cases that change if the opening words are
  not applied to II). Lei 32-B/2002 art. 44 gave the opening words this text and left II) unchanged ("II) ...").
  The same article worded CPPT 86 n.º 4 a) for a "declaração de substituição de cuja liquidação resulte imposto inferior ao
  inicialmente liquidado" (words no longer in the current 86 n.º 4 a)), and n.º 5 of art. 59 converts some replacements into a reclamação graciosa: both support
  reading II) as still applicable. The finding is a drafting error that only the literal reading turns into a rule. It
  concerns art. 59 alone: special rules admit corrections in the taxpayer's favour on their own terms (CIRC, Lei 2/2014
  [anexo] 122 n.º 2, one year; Imposto do Selo, Lei 150/1999 [anexo] 52-A n.º 3 b)), and an error in a self-assessment
  can be raised by reclamação graciosa within two years (CPPT 131 n.º 1).

## Other results
`deferimento_apos_indeferimento`: for a petition under art. 64 the tacit grant of n.º 3 (6 months) comes at least 58
days after the nominal end of the 4 months at which LGT 57 n.º 5 would presume it refused. It is not listed as a finding because
art. 64 n.º 3 can be read as a special rule that excludes the LGT presumption.

## Left out
[decreto] 7 n.ºs 8 and 9 (content of a portaria); 24 n.º 7 (the extension may be requested from the start); 27 n.º 1 (form of the
register); 37 n.º 3 (proof of the request); 56 n.ºs 1 and 2 (existence of and access to the database); 38-A n.ºs 2, 5, 6 and 7, 39 n.ºs 4 and 13
(form, systems, equivalence to the postal means, regulation, reference); 63 n.ºs 6 and 12 a).
[anexo] 28 was revoked by Lei 64-B/2011 art. 153 and is in the triage file.
-/

namespace Law.Acts.DL_433_1999.P001

open Law Law.Date
open Law.Prazos (Cal roll ccEff cpcEnd addMonths)

/-! ## Counting -/

/-- End of a period of `n` days of the tax procedure that starts on day `s`.
Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27); DL 47344/1966 [anexo] art. 279 b), d) (vigor 1900-01-01). -/
def fimProc (C : Cal) (s n : Nat) : Nat := roll C.opn (s + ccEff n)

/-- End of a period of `k` months of the tax procedure that starts on date `t`.
Source: DL 433/1999 [anexo] art. 20 n.º 1 (vigor 2021-02-27); DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). -/
def fimProcMeses (C : Cal) (t : Date) (k : Nat) : Nat := roll C.opn (addMonths t k).toDays

theorem fimProc_ge (C : Cal) (s n : Nat) : s + ccEff n ≤ fimProc C s n := Law.Prazos.roll_ge _ _

/-! ## [decreto] 7 — taxes administered by local authorities -/

/-- Bodies to which the Code gives powers. -/
inductive OrgaoCodigo
  | perifericoLocal | perifericoRegional | dirigenteMaximo | executivoAT | representanteFazenda
  deriving DecidableEq

/-- Who uses those powers for a tax administered by a local authority. -/
inductive Exercente | autarquia | presidente | juristaDeApoio
  deriving DecidableEq

/-- Source: DL 433/1999 [decreto] art. 7 n.ºs 1, 2, 3 (vigor 2019-11-16). Who uses each power of the Code; the powers of
regional bodies pass to the authority only in tax enforcement, otherwise these paragraphs are silent (`none`). -/
def exerce (execucaoFiscal : Bool) : OrgaoCodigo → Option Exercente
  | .perifericoLocal => some .autarquia
  | .perifericoRegional => if execucaoFiscal then some .autarquia else none
  | .dirigenteMaximo | .executivoAT => some .presidente
  | .representanteFazenda => some .juristaDeApoio

/-- Source: DL 433/1999 [decreto] art. 7 n.º 3 (vigor 2019-11-16). Who can act as representative of the Fazenda Pública:
a graduate in Law or Solicitadoria who performs functions of mere legal support. -/
def podeRepresentarFazenda (licenciadoDireito licenciadoSolicitadoria meroApoioJuridico : Bool) : Bool :=
  (licenciadoDireito || licenciadoSolicitadoria) && meroApoioJuridico

inductive Cobrador | propriaAutarquia | administracaoTributaria | agenteExecucao | municipioDaArea
  deriving DecidableEq

/-- Protocols signed by the local authority. -/
structure Protocolos where
  comAT : Bool
  comOrdemSolicitadoresAgentes : Bool
  comMunicipioDaArea : Bool

/-- Source: DL 433/1999 [decreto] art. 7 n.ºs 1, 4, 5 (vigor 2019-11-16). Who may enforce collection: the authority itself,
and by protocol the AT, enforcement agents or, for a freguesia only, the municipality of its area. -/
def podeCobrar (freguesia : Bool) (p : Protocolos) : Cobrador → Bool
  | .propriaAutarquia => true
  | .administracaoTributaria => p.comAT
  | .agenteExecucao => p.comOrdemSolicitadoresAgentes
  | .municipioDaArea => freguesia && p.comMunicipioDaArea

/-- Information in the databases of the AT that is consulted before a seizure. -/
inductive InformacaoAT | domicilioFiscal | outraIdentificacao | bensDoExecutado
  deriving DecidableEq

/-- Source: DL 433/1999 [decreto] art. 7 n.ºs 6, 7 (vigor 2019-11-16). What the authority may consult, when necessary to
identify or locate assets that can be seized: on the identity of the debtor only the tax address, and only by giving the
tax number; on the assets, their identification and location. -/
def podeConsultar (necessario indicaNIF : Bool) : InformacaoAT → Bool
  | .domicilioFiscal => necessario && indicaNIF
  | .outraIdentificacao => false
  | .bensDoExecutado => necessario

/-- Source: DL 433/1999 [decreto] art. 7 n.º 10 (vigor 2019-11-16). When the municipality has no electronic access, last day
for the AT to supply the data on the assets: 30 days (the start is not stated; taken as the day of the request). -/
def fornecimentoAT (acessoEletronicoPossivel : Bool) (pedido : Nat) : Option Nat :=
  if acessoEletronicoPossivel then none else some (pedido + 30)

/-! ## 11 — conflicts of competence -/

/-- Administration to which a body belongs; the numbers identify the ministry, the region or the local authority. -/
inductive Esfera
  | central (ministerio : Nat) | regional (regiao : Nat) | local (autarquia : Nat)
  deriving DecidableEq

/-- A service: its administration and the body it belongs to within that administration. -/
structure Servico where
  esfera : Esfera
  orgao : Nat
  deriving DecidableEq

inductive Arbitro | dirigenteMaximo | ministro | primeiroMinistro | tribunalTributario
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 11 n.ºs 1, 2, 3, 4 (vigor 1900-01-01). Who resolves a conflict of competence between two
services; `none` when they are in different bodies of the same regional government or local authority. -/
def resolveConflito (a b : Servico) : Option Arbitro :=
  if a = b then some .dirigenteMaximo
  else match a.esfera, b.esfera with
    | .central m, .central n => some (if m = n then .ministro else .primeiroMinistro)
    | x, y => if x = y then none else some .tribunalTributario

/-- Source: DL 433/1999 [anexo] art. 11 n.º 5 (vigor 1900-01-01). Conflicts within one ministry are resolved ex officio. -/
def resolucaoOficiosa (a b : Servico) : Bool :=
  match a.esfera, b.esfera with
  | .central m, .central n => m == n
  | _, _ => false

/-- Source: DL 433/1999 [anexo] art. 11 n.º 5 (vigor 1900-01-01). Last day for the bodies that raise the conflict to ask for its
resolution, a duty that exists for conflicts within one ministry: 8 days (start not stated: the day the conflict arises). -/
def pedidoPelosOrgaos (C : Cal) (a b : Servico) (conflito : Nat) : Option Nat :=
  if resolucaoOficiosa a b then some (fimProc C conflito 8) else none

/-- Source: DL 433/1999 [anexo] art. 11 n.º 6 (vigor 1900-01-01). Last day for the interested party to ask for the resolution:
30 days from the notification of the decision or from knowledge of it, unless another rule (`especial`) applies. -/
def pedidoPeloInteressado (C : Cal) (especial : Option Nat) (conhecimento : Nat) : Nat :=
  especial.getD (fimProc C conhecimento 30)

/-- Conflicts within central government never go to court. -/
theorem conflito_central_sem_tribunal (a b : Servico) (m n : Nat) (ha : a.esfera = .central m)
    (hb : b.esfera = .central n) : resolveConflito a b ≠ some .tribunalTributario := by
  unfold resolveConflito
  rw [ha, hb]
  split
  · simp
  · by_cases h : m = n <;> simp [h]

/-- The only conflicts without a rule are those between different bodies of one regional or local administration. -/
theorem conflito_sem_regra (a b : Servico) :
    resolveConflito a b = none ↔ a ≠ b ∧ a.esfera = b.esfera ∧ ∀ m, a.esfera ≠ .central m := by
  obtain ⟨ea, oa⟩ := a
  obtain ⟨eb, ob⟩ := b
  unfold resolveConflito
  by_cases h : (⟨ea, oa⟩ : Servico) = ⟨eb, ob⟩
  · simp [h]
  · rw [if_neg h]
    cases ea <;> cases eb <;> simp_all

/-! ## 17 and 18 — lack of territorial competence -/

/-- The two situations that art. 17 tells apart. -/
inductive Processo
  /-- Judicial process: whether judgment was already given at first instance. -/
  | judicial (sentenca1aInstancia : Bool)
  /-- Tax enforcement: day of the plea or finding and last day of the period for oposição. -/
  | execucao (dia fimOposicao : Nat)

/-- Source: DL 433/1999 [anexo] art. 17 n.ºs 1, 2, 3 (vigor 2019-11-16). Whether the (relative) lack of territorial competence can
still be pleaded or found ex officio. -/
def incompetenciaConhecivel : Processo → Bool
  | .judicial sentenca => !sentenca
  | .execucao dia fim => decide (dia ≤ fim)

/-- What follows in enforcement when the lack of competence is accepted. -/
structure EfeitoExecucao where
  remessaOficiosaAte : Nat
  notificaExecutado : Bool

/-- Source: DL 433/1999 [anexo] art. 17 n.º 3 (vigor 2019-11-16). In enforcement the file is sent ex officio to the competent service
within 48 hours and the debtor is notified; nothing follows from a plea out of time. -/
def efeitoNaExecucao (dia fimOposicao decisao : Nat) : Option EfeitoExecucao :=
  if incompetenciaConhecivel (.execucao dia fimOposicao) then some ⟨decisao + 2, true⟩ else none

inductive Remessa
  /-- Sent ex officio, electronically, at the latest on the given day. -/
  | oficiosa (ate : Nat)
  /-- Sent because the interested party asked in time and named the competent court. -/
  | aRequerimento
  | nenhuma
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 18 n.ºs 1, 2 (vigor 2019-11-16). Effect of a court decision of lack of competence: if the
competent court is a tax or administrative one, remittal within 48 hours of the decision; if it belongs to another
jurisdiction, remittal only at the request of the party within 15 days of the decision becoming final. -/
def remessa (C : Cal) (urgente competenteAdministrativoOuFiscal : Bool) (decisao transito : Nat)
    (requerimento : Option Nat) (indicaTribunal : Bool) : Remessa :=
  if competenteAdministrativoOuFiscal then .oficiosa (decisao + 2)
  else match requerimento with
    | some r => if r ≤ cpcEnd C urgente transito 15 ∧ indicaTribunal then .aRequerimento else .nenhuma
    | none => .nenhuma

/-! ## 21 and 22 — time limits in the judicial process -/

inductive AtoDoJuiz | despacho | despachoDeMeroExpediente | sentenca

/-- Source: DL 433/1999 [anexo] art. 21 a), b) (vigor 1900-01-01). Days for orders and judgments, unless a special rule applies. -/
def prazoDoJuiz (especial : Option Nat) : AtoDoJuiz → Nat
  | .despacho => especial.getD 10
  | .despachoDeMeroExpediente => especial.getD 5
  | .sentenca => especial.getD 20

/-- Source: DL 433/1999 [anexo] art. 21 (vigor 1900-01-01). Last day for the order or judgment (start not stated: `inicio`). -/
def fimPrazoDoJuiz (C : Cal) (urgente : Bool) (especial : Option Nat) (inicio : Nat) (a : AtoDoJuiz) : Nat :=
  cpcEnd C urgente inicio (prazoDoJuiz especial a)

/-- Source: DL 433/1999 [anexo] art. 22 n.º 2 (vigor 2019-11-16). Days for acts of the MP and of the representative of the Fazenda
Pública in the judicial tax process, unless a special rule applies. -/
def prazoMPeFazenda (especial : Option Nat) (tribunalSuperior : Bool) : Nat :=
  especial.getD (if tribunalSuperior then 30 else 20)

/-- Source: DL 433/1999 [anexo] art. 22 n.ºs 1, 2 (vigor 2019-11-16). These periods are peremptory: after the last day the act can no
longer be done (the general exceptions of the CPC are not modelled). -/
def atoMPeFazendaAdmissivel (C : Cal) (urgente : Bool) (especial : Option Nat) (tribunalSuperior : Bool)
    (inicio dia : Nat) : Bool :=
  decide (dia ≤ cpcEnd C urgente inicio (prazoMPeFazenda especial tribunalSuperior))

/-! ## 24 — certificates and cartas precatórias -/

/-- Source: DL 433/1999 [anexo] art. 24 n.ºs 1, 2 (vigor 2025-07-01). Maximum days to issue a certificate: 3 when the procedure or
process is computerised (electronically or printed at the services), 5 on a written or oral request when it is not. -/
def prazoCertidao (informatizado : Bool) : Nat := if informatizado then 3 else 5

/-- Source: DL 433/1999 [anexo] art. 24 n.º 3 (vigor 2025-07-01). A certificate may ("poderão") be issued within 48 hours if the AT has
the necessary data and the taxpayer gives reasons for the urgency. -/
def podeEmitirEm48Horas (dispoeDosElementos urgenciaFundamentada : Bool) : Bool :=
  dispoeDosElementos && urgenciaFundamentada

inductive Certidao | situacaoRegularizada | outra
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 24 n.º 4 (vigor 2025-07-01). Validity in months, unless a special law says otherwise: one year, but
four months for the certificate of regularised tax situation. -/
def validadeMeses (especial : Option Nat) : Certidao → Nat
  | .situacaoRegularizada => especial.getD 4
  | .outra => especial.getD 12

/-- The two readings of "por períodos sucessivos de um ano, que não pode ultrapassar três anos". -/
inductive LeituraProrrogacao
  /-- The extensions together do not exceed three years. -/
  | prorrogacoes
  /-- The whole validity, first year included, does not exceed three years. -/
  | validadeTotal

/-- Source: DL 433/1999 [anexo] art. 24 n.º 5 (vigor 2025-07-01). Whether `n` successive one-year extensions can be granted to a
certificate subject to expiry: on request, if the certified data have not changed, up to three years, and never for the
certificate of regularised tax situation. `semAlteracao` is checked by the services at the moment of the extension (n.º 7). -/
def prorrogacaoAdmitida (l : LeituraProrrogacao) (especial : Option Nat) (c : Certidao) (sujeitaACaducidade pedido semAlteracao : Bool)
    (n : Nat) : Bool :=
  sujeitaACaducidade && pedido && semAlteracao && decide (c = .outra) &&
    match l with
    | .prorrogacoes => decide (12 * n ≤ 36)
    | .validadeTotal => decide (validadeMeses especial c + 12 * n ≤ 36)

/-- Source: DL 433/1999 [anexo] art. 24 n.ºs 4, 5 (vigor 2025-07-01). Last day of validity after `n` extensions were granted. -/
def validadeAte (especial : Option Nat) (c : Certidao) (emissao : Date) (n : Nat) : Date :=
  addMonths emissao (validadeMeses especial c + 12 * n)

/-- For a certificate with the general validity of one year, the two readings differ only for a third extension, that is,
for a validity of four years instead of three. -/
theorem leituras_prorrogacao (c : Certidao) (s p a : Bool) (n : Nat) :
    prorrogacaoAdmitida .prorrogacoes none c s p a n ≠ prorrogacaoAdmitida .validadeTotal none c s p a n ↔
      c = .outra ∧ s = true ∧ p = true ∧ a = true ∧ n = 3 := by
  cases c <;> cases s <;> cases p <;> cases a <;>
    simp [prorrogacaoAdmitida, validadeMeses, Option.getD] <;> omega

/-- Source: DL 433/1999 [anexo] art. 24 n.º 6 (vigor 2025-07-01). Whether the paragraph denies the certificate the value of a receipt: it
does for the one of regularised tax situation and is silent on the others (`false`). -/
def excluidaComoQuitacao : Certidao → Bool
  | .situacaoRegularizada => true
  | .outra => false

/-- Source: DL 433/1999 [anexo] art. 24 n.º 8 (vigor 2025-07-01). Last day to carry out a carta precatória: 60 days after it enters the
requested services. -/
def cumprimentoPrecatoria (entrada : Nat) : Nat := entrada + 60

/-- Source: DL 433/1999 [anexo] art. 24 n.º 9 (vigor 2025-07-01). A document issued under n.º 1 counts as non-existent until its paper
content is confirmed against the electronic original. -/
def documentoExiste (emitidoNosTermosDoN1 conformidadeConfirmada : Bool) : Bool :=
  !emitidoNosTermosDoN1 || conformidadeConfirmada

/-! ## 27 — archives -/

/-- Source: DL 433/1999 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Whether the archive must still be kept on day `dia`: during the 10 years
after the decision of the procedure or after the court decision became final (`fim`). -/
def arquivoObrigatorio (fim dia : Date) : Bool := decide (dia ≤ addMonths fim 120)

/-! ## 37 — incomplete notification -/

/-- Source: DL 433/1999 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Whether the request for the omitted elements (or for a certificate with
them, free of charge) is in time: within 30 days, or within the period of the available remedy if it ends earlier.
`fimMeio` is the last day of that remedy counted from the notification. -/
def pedidoElementosTempestivo (C : Cal) (notificacao fimMeio pedido : Nat) : Bool :=
  decide (pedido ≤ min (fimProc C notificacao 30) fimMeio)

/-- A request under art. 37 n.º 1: its day and the day the elements were notified or the certificate delivered. -/
structure PedidoElementos where
  dia : Nat
  resposta : Nat

/-- Source: DL 433/1999 [anexo] art. 37 n.ºs 1, 2 (vigor 1900-01-01). Last day of the remedy, `fimDoMeio` being its rule of counting from a
start day: counted from the notification of the missing elements if the notification lacked a required element
(`omissao`) and they were requested in time, otherwise from the first notification. -/
def fimDoMeioDeReacao (C : Cal) (fimDoMeio : Nat → Nat) (notificacao : Nat) (omissao : Bool)
    (pedido : Option PedidoElementos) : Nat :=
  match pedido with
  | some p =>
    if omissao && pedidoElementosTempestivo C notificacao (fimDoMeio notificacao) p.dia then fimDoMeio p.resposta
    else fimDoMeio notificacao
  | none => fimDoMeio notificacao

/-- For every remedy whose last day does not go back when its start moves forward, asking for the missing elements
never shortens the period. -/
theorem pedido37_nunca_encurta (C : Cal) (f : Nat → Nat) (hf : ∀ a b, a ≤ b → f a ≤ f b) (n : Nat) (o : Bool)
    (p : PedidoElementos) (h : n ≤ p.resposta) : f n ≤ fimDoMeioDeReacao C f n o (some p) := by
  unfold fimDoMeioDeReacao
  dsimp only
  split
  · exact hf _ _ h
  · exact Nat.le_refl _

/-- Source: DL 433/1999 [anexo] art. 37 n.º 4 (vigor 1900-01-01). If the court finds that the notification named the wrong remedy, the right
one can still be used until 30 days after that decision became final. `judicial` says which counting rule of art. 20
governs the right remedy. -/
def fimAposMeioErrado (C : Cal) (meioIndicadoErrado judicial : Bool) (transito : Nat) : Option Nat :=
  if meioIndicadoErrado then some (if judicial then cpcEnd C false transito 30 else fimProc C transito 30) else none

/-! ## 38-A — notifications in the Portal das Finanças -/

inductive Residencia | nacional | ueOuEEE | foraUeEEE
  deriving DecidableEq

structure SujeitoPassivo where
  /-- Obliged to have an electronic mailbox under LGT 19 n.º 12. -/
  obrigadoCaixaPostal : Bool
  /-- Has an electronic mailbox and communicated it to the AT. -/
  possuiCaixaEComunicou : Bool
  /-- The legal period to communicate it ended without communication. -/
  naoComunicouNoPrazo : Bool
  residencia : Residencia
  /-- Resident who leaves for a State of the Union or of the EEA. -/
  ausentaSeParaUeEEE : Bool
  representanteEmTerritorioNacional : Bool
  designacaoMeramenteFacultativa : Bool
  optouPeloPortal : Bool

/-- Source: DL 433/1999 [anexo] art. 38-A n.º 1 a), b), c), d), e) (vigor 2019-01-01). Whether notifications and citações are made in the
reserved area of the Portal das Finanças. -/
def notificadoNoPortal (s : SujeitoPassivo) : Bool :=
  (s.obrigadoCaixaPostal && s.naoComunicouNoPrazo) ||
  (decide (s.residencia = .foraUeEEE) && !s.representanteEmTerritorioNacional) ||
  (!s.obrigadoCaixaPostal && s.optouPeloPortal) ||
  (s.possuiCaixaEComunicou && s.optouPeloPortal) ||
  ((decide (s.residencia = .ueOuEEE) || s.ausentaSeParaUeEEE) && s.designacaoMeramenteFacultativa &&
    s.optouPeloPortal)

/-- Source: DL 433/1999 [anexo] art. 38-A n.º 3 (vigor 2019-01-01). Day on which the option takes effect: the 1st of the next month if at
least 10 days pass until then, otherwise the 1st of the second next month. -/
def efeitoDaOpcao (opcao : Date) : Date :=
  let seguinte := addMonths ⟨opcao.y, opcao.m, 1⟩ 1
  if opcao.toDays + 10 ≤ seguinte.toDays then seguinte else addMonths ⟨opcao.y, opcao.m, 1⟩ 2

/-- Source: DL 433/1999 [anexo] art. 38-A n.º 4 (vigor 2019-01-01). Day on which a notification in the Portal is deemed made: the 5th after
its availability was registered. -/
def notificacaoPortal (registo : Nat) : Nat := registo + 5

theorem toDays_dia (y m d : Nat) : toDays ⟨y, m, d⟩ = toDays ⟨y, m, 1⟩ + (d - 1) := by
  simp [toDays]

theorem primeiro_seguinte (y m : Nat) (hy : 1 ≤ y) (hm1 : 1 ≤ m) (hm : m ≤ 12) :
    (addMonths ⟨y, m, 1⟩ 1).toDays = toDays ⟨y, m, 1⟩ + daysInMonth y m := by
  obtain ⟨Y, rfl⟩ : ∃ Y, y = Y + 1 := ⟨y - 1, by omega⟩
  have s1 := Law.Fiscal.CPPT.leap_step Y
  have h12 : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨
      m = 11 ∨ m = 12 := by omega
  cases hb1 : isLeap (Y + 1) <;> rw [hb1] at s1 <;>
  rcases h12 with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
  simp [addMonths, Law.Fiscal.CPPT.toDays_eq, daysInMonth, hb1] at s1 ⊢ <;> omega

theorem segundo_seguinte (y m : Nat) (hm1 : 1 ≤ m) :
    addMonths ⟨y, m, 1⟩ 2 = addMonths ⟨(addMonths ⟨y, m, 1⟩ 1).y, (addMonths ⟨y, m, 1⟩ 1).m, 1⟩ 1 := by
  have a : ∀ a b, min 1 (daysInMonth a b) = 1 := fun a b => by
    have := (Law.Fiscal.CPPT.dim_bounds a b).1; omega
  simp only [addMonths, a, Date.mk.injEq, and_true]
  constructor <;> omega

/-- The option takes effect on the 1st of the next month exactly when at least 9 days of the month remain after the
day of the option. -/
theorem efeito_mes_seguinte (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    efeitoDaOpcao t = addMonths ⟨t.y, t.m, 1⟩ 1 ↔ t.d + 9 ≤ daysInMonth t.y t.m := by
  obtain ⟨y, m, d⟩ := t
  change 1 ≤ y at hy
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := hv
  have h := primeiro_seguinte y m hy h1 h2
  have hd := toDays_dia y m d
  have b := Law.Fiscal.CPPT.dim_bounds y m
  unfold efeitoDaOpcao
  dsimp only
  split
  · simp only [true_iff]; omega
  · constructor
    · intro e
      have e' := congrArg Date.m e
      simp only [addMonths] at e'
      omega
    · intro; omega

/-- The wait until the option takes effect is always between 10 and 40 days. -/
theorem efeito_entre_10_e_40_dias (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    t.toDays + 10 ≤ (efeitoDaOpcao t).toDays ∧ (efeitoDaOpcao t).toDays ≤ t.toDays + 40 := by
  obtain ⟨y, m, d⟩ := t
  change 1 ≤ y at hy
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := hv
  have h := primeiro_seguinte y m hy h1 h2
  have hd := toDays_dia y m d
  have b := Law.Fiscal.CPPT.dim_bounds y m
  unfold efeitoDaOpcao
  dsimp only
  split
  · omega
  · have hy' : 1 ≤ (addMonths ⟨y, m, 1⟩ 1).y := by simp only [addMonths]; omega
    have hm' : 1 ≤ (addMonths ⟨y, m, 1⟩ 1).m ∧ (addMonths ⟨y, m, 1⟩ 1).m ≤ 12 := by
      simp only [addMonths]; omega
    have k := primeiro_seguinte _ _ hy' hm'.1 hm'.2
    have b' := Law.Fiscal.CPPT.dim_bounds (addMonths ⟨y, m, 1⟩ 1).y (addMonths ⟨y, m, 1⟩ 1).m
    have e : addMonths ⟨y, m, 1⟩ 1 = ⟨(addMonths ⟨y, m, 1⟩ 1).y, (addMonths ⟨y, m, 1⟩ 1).m, 1⟩ := by
      have := (Law.Fiscal.CPPT.dim_bounds (addMonths ⟨y, m, 1⟩ 1).y (addMonths ⟨y, m, 1⟩ 1).m).1
      simp only [addMonths] at this ⊢
      simp only [Date.mk.injEq, true_and]
      omega
    rw [← e] at k
    rw [segundo_seguinte y m h1, ← e]
    omega

example : efeitoDaOpcao ⟨2026, 12, 22⟩ = ⟨2027, 1, 1⟩ ∧ efeitoDaOpcao ⟨2026, 12, 23⟩ = ⟨2027, 2, 1⟩ := by decide

/-! ## 39 — when a notification is perfect -/

/-- Source: DL 433/1999 [anexo] art. 39 n.ºs 1, 6 (vigor 2019-10-01). Presumed day of a registered letter: the 3rd day after registration, or
the next business day if that day is not one. -/
def presuncaoRegisto (C : Cal) (registo : Nat) : Nat := roll C.biz (registo + 3)

/-- Source: DL 433/1999 [anexo] art. 39 n.ºs 1, 2 (vigor 2019-10-01). Day of the notification by registered letter (art. 38 n.º 3). The
presumption yields only to a later real date (`recebida`, from the information of the postal service) for which the
person notified is not responsible. -/
def notificacaoRegistada (C : Cal) (registo : Nat) (recebida : Option Nat) (imputavel : Bool) : Nat :=
  match recebida with
  | some r => if presuncaoRegisto C registo < r ∧ imputavel = false then r else presuncaoRegisto C registo
  | none => presuncaoRegisto C registo

/-- What came back from a registered letter with aviso de receção. -/
inductive Aviso
  /-- Signed on the day given, by the addressee or by a third party present at the address. -/
  | assinado (dia : Nat) (porTerceiroNoDomicilio : Bool)
  /-- The aviso was returned. -/
  | devolvido
  /-- Not signed because the addressee refused the letter or did not collect it in time. -/
  | recusadoOuNaoLevantado
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 39 n.º 5 (vigor 2019-10-01). Whether a second registered letter with aviso must be sent: the first was
returned, refused or not collected, and it is not proved that the taxpayer had communicated a change of tax address. -/
def exigeSegundaCarta (a : Aviso) (comunicouMudancaDomicilio : Bool) : Bool :=
  match a with
  | .assinado _ _ => false
  | .devolvido | .recusadoOuNaoLevantado => !comunicouMudancaDomicilio

/-- Source: DL 433/1999 [anexo] art. 39 n.º 5 (vigor 2019-10-01). Last day to send the second letter: 15 days after the return. -/
def prazoSegundaCarta (C : Cal) (devolucao : Nat) : Nat := fimProc C devolucao 15

/-- Source: DL 433/1999 [anexo] art. 39 n.ºs 3, 5, 6 (vigor 2019-10-01). Day of a notification by letter with aviso, from the first letter and, when
required, the second one (its registration day and its aviso). A signature fixes the day, even that of a third party at the address. If the
second letter is not received or collected, the notification is presumed under n.º 6 unless the person proves justo
impedimento or that it was impossible to communicate the change of address in time. `none`: not yet notified, which
includes a returned first letter when the change of address had been communicated (the article gives no date). -/
def notificacaoComAviso (C : Cal) (primeira : Aviso) (comunicouMudancaDomicilio : Bool)
    (segunda : Option (Nat × Aviso)) (justoImpedimentoOuImpossibilidade : Bool) : Option Nat :=
  match primeira with
  | .assinado dia _ => some dia
  | _ =>
    if exigeSegundaCarta primeira comunicouMudancaDomicilio then
      match segunda with
      | none => none
      | some (_, .assinado dia _) => some dia
      | some (registo, _) => if justoImpedimentoOuImpossibilidade then none else some (presuncaoRegisto C registo)
    else none

/-- Source: DL 433/1999 [anexo] art. 39 n.ºs 7, 8 (vigor 2019-10-01). A notification by fax or Internet is presumed made on the day it was sent,
unless information of the operator on the content and date of the transmission shows otherwise. -/
def notificacaoTelefaxOuInternet (emissao : Nat) (ilididaPeloOperador : Bool) : Option Nat :=
  if ilididaPeloOperador then none else some emissao

/-- Source: DL 433/1999 [anexo] art. 39 n.º 10 (vigor 2019-10-01). Day of a notification sent to the electronic tax address: the 15th day after
its availability was registered, the first day counted being the next business day. -/
def notificacaoEletronica (C : Cal) (registo : Nat) : Nat := roll C.biz (registo + 1) + 14

/-- Source: DL 433/1999 [anexo] art. 39 n.º 10 (vigor 2019-10-01). Other reading: that business day is the start day, which CC 279 b) does
not count. -/
def notificacaoEletronicaDiaExcluido (C : Cal) (registo : Nat) : Nat := roll C.biz (registo + 1) + 15

/-- Source: DL 433/1999 [anexo] art. 39 n.º 11 (vigor 2019-10-01). Whether the person notified electronically can rebut the presumption: the
notification came later for a reason not attributable to him, or he proves that he communicated the change of the
electronic address under art. 43. -/
def ilidivelEletronica (ocorreuDepoisDaPresumida imputavelAoNotificado comunicouAlteracao : Bool) : Bool :=
  (ocorreuDepoisDaPresumida && !imputavelAoNotificado) || comunicouAlteracao

/-- What the notification says about the act. -/
structure ConteudoNotificacao where
  autor : Bool
  qualidadeEmQueDecidiu : Bool
  sentido : Bool
  data : Bool

/-- Source: DL 433/1999 [anexo] art. 39 n.º 12 (vigor 2019-10-01). The notification is void if it does not state the author, the meaning and the
date of the act and, when the author acted under delegation or subdelegation, the capacity in which he decided. -/
def notificacaoNula (c : ConteudoNotificacao) (porDelegacao : Bool) : Bool :=
  !c.autor || (porDelegacao && !c.qualidadeEmQueDecidiu) || !c.sentido || !c.data

/-- Whatever the calendar, the same act is deemed notified at least 10 days earlier in the Portal das Finanças (38-A
n.º 4) than at the electronic tax address (39 n.º 10). -/
theorem portal_10_dias_antes (C : Cal) (r : Nat) : notificacaoPortal r + 10 ≤ notificacaoEletronica C r := by
  have := Law.Prazos.roll_ge C.biz (r + 1)
  unfold notificacaoPortal notificacaoEletronica
  omega

/-! ## 43 — change of address -/

/-- Source: DL 433/1999 [anexo] art. 43 n.º 1 (vigor 1900-01-01). Last day to communicate a change of address, seat or electronic mailbox, for
anyone who intervenes or may intervene in a procedure or process: 15 days (start: the day of the change). -/
def comunicarAlteracaoAte (C : Cal) (alteracao : Nat) : Nat := fimProc C alteracao 15

/-- Source: DL 433/1999 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Whether the failure to receive a notice can be invoked against the AT: not if
it is due to the breach of n.º 1, provided the legal rules on citação and notification were followed. -/
def faltaDeRecebimentoOponivel (devidaAoIncumprimentoDoN1 regrasLegaisObservadas : Bool) : Bool :=
  !(devidaAoIncumprimentoDoN1 && regrasLegaisObservadas)

/-- Source: DL 433/1999 [anexo] art. 43 n.º 3 (vigor 1900-01-01). Whether the new address has effect: the communication needs proof that the
tax record was updated or its update requested; the AT may also correct the address ex officio. -/
def alteracaoProduzEfeitos (comunicada provaActualizacaoFiscal rectificadaOficiosamente : Bool) : Bool :=
  (comunicada && provaActualizacaoFiscal) || rectificadaOficiosamente

/-! ## 53 — shelving -/

/-- Source: DL 433/1999 [anexo] art. 53 n.º 1 (vigor 1900-01-01). Whether the procedure must be shelved: started by the taxpayer and stopped for
more than 90 days for a reason attributable to him. -/
def arquivamentoObrigatorio (iniciativaDoContribuinte imputavel : Bool) (inicioParagem dia : Nat) : Bool :=
  iniciativaDoContribuinte && imputavel && decide (inicioParagem + 90 < dia)

/-- Source: DL 433/1999 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Last day for the AT to warn the taxpayer by registered letter: 15 days before the
end of the 90. The text does not say that shelving is barred if the warning is missing. -/
def avisoArquivamentoAte (inicioParagem : Nat) : Nat := inicioParagem + 90 - 15

/-! ## 56 — database of guidance -/

/-- Documents whose communication can be requested. -/
inductive DocumentoAT
  /-- Order with general guidance on the questions discussed. -/
  | orientacaoGenerica (sobreQuestoesDiscutidas : Bool)
  /-- Information or opinion, invoked or not by the AT to support its position in the procedure. -/
  | informacaoOuParecer (invocadoPelaAT : Bool)

/-- Source: DL 433/1999 [anexo] art. 56 n.ºs 3, 5 (vigor 1900-01-01). Whether a party to a procedure or process under the Code can ask the head of the
service for the document. -/
def podeRequererComunicacao (interessadoNoProcedimento : Bool) : DocumentoAT → Bool
  | .orientacaoGenerica s => interessadoNoProcedimento && s
  | .informacaoOuParecer i => interessadoNoProcedimento && i

/-- Source: DL 433/1999 [anexo] art. 56 n.ºs 4, 5 (vigor 1900-01-01). Last day for the AT to send the content, without personal data, and to add it to
the database: 90 days (start not stated: the request). Read as covering both the reply and the inclusion. -/
def comunicacaoEInclusaoAte (C : Cal) (requerimento : Nat) : Nat := fimProc C requerimento 90

/-! ## 58 — prior valuation -/

/-- Source: DL 433/1999 [anexo] art. 58 n.º 1 (vigor 1900-01-01). Whether a taxpayer can obtain the prior valuation of goods or rights that are part of
a tax base: proven legitimate interest, not yet valued by the AT, and payment of a fee fixed between the yearly limits. -/
def avaliacaoPreviaAdmitida (interesseLegitimoProvado integramBaseDeIncidencia jaAvaliados : Bool)
    (taxaPaga taxaMin taxaMax : Cents) : Bool :=
  interesseLegitimoProvado && integramBaseDeIncidencia && !jaAvaliados &&
    decide (taxaMin ≤ taxaPaga) && decide (taxaPaga ≤ taxaMax)

/-- Source: DL 433/1999 [anexo] art. 58 n.ºs 2, 3 (vigor 1900-01-01). Whether the valuation binds the AT on day `dia`: for three years after it became
final (`definitiva`), but not while a reclamação or impugnação of it is undecided. -/
def avaliacaoVincula (definitiva : Option Date) (contestacaoPorDecidir : Bool) (dia : Date) : Bool :=
  match definitiva with
  | some t => !contestacaoPorDecidir && decide (t ≤ dia) && decide (dia ≤ addMonths t 36)
  | none => false

/-! ## 59 — declarations and their replacement -/

inductive InicioLiquidacao | comAsDeclaracoes | comOsElementosDisponiveis | oficioso
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 59 n.ºs 1, 7 (vigor 2017-01-01). How the assessment procedure starts: ex officio when the body learns of undeclared
taxable facts with the necessary evidence, otherwise with the declarations or, if missing or defective, with all the
data available. -/
def inicioLiquidacao (declaracaoEntregue declaracaoViciada factosNaoDeclarados suporteProbatorio : Bool) :
    InicioLiquidacao :=
  if factosNaoDeclarados && suporteProbatorio then .oficioso
  else if declaracaoEntregue && !declaracaoViciada then .comAsDeclaracoes
  else .comOsElementosDisponiveis

/-- Source: DL 433/1999 [anexo] art. 59 n.º 2 (vigor 2017-01-01). Whether the taxable amount is determined from the declarations. -/
def materiaPelasDeclaracoes (apresentadasNosTermosDaLei forneceElementosIndispensaveis : Bool) : Bool :=
  apresentadasNosTermosDaLei && forneceElementosIndispensaveis

/-- A replacement declaration. Amounts are the net tax payable in cents, negative for a refund. -/
structure Substituicao where
  dia : Nat
  /-- There was an error of fact or of law in the declaration replaced. -/
  erro : Bool
  erroImputavelAoSujeitoPassivo : Bool
  /-- Result of the replacement declaration. -/
  novo : Int
  /-- "anteriormente apurado" -/
  apurado : Int
  /-- "liquidado com base na declaração apresentada" / "anteriormente liquidado" -/
  liquidado : Int

/-- Last days of the periods to which art. 59 n.º 3 refers. -/
structure Prazos59 where
  /-- Legal period to file the declaration. -/
  entrega : Nat
  /-- Legal period of reclamação graciosa or impugnação judicial, whichever ends later. -/
  reclamacaoOuImpugnacao : Nat
  /-- Caducidade do direito à liquidação (LGT 45). -/
  caducidade : Nat

/-- Source: DL 433/1999 [anexo] art. 59 n.º 3 a) (vigor 2017-01-01). Filing period still open. -/
def alineaA (p : Prazos59) (s : Substituicao) : Bool := decide (s.dia ≤ p.entrega)

/-- Source: DL 433/1999 [anexo] art. 59 n.º 3 b), opening words (vigor 2017-01-01). Higher tax or lower refund than before. -/
def proemioB (s : Substituicao) : Bool := decide (s.apurado < s.novo)

/-- Source: DL 433/1999 [anexo] art. 59 n.º 3 b) I) (vigor 2017-01-01). The 30 days after the filing period. -/
def subI (C : Cal) (p : Prazos59) (s : Substituicao) : Bool :=
  decide (p.entrega < s.dia) && decide (s.dia ≤ fimProc C p.entrega 30)

/-- Source: DL 433/1999 [anexo] art. 59 n.º 3 b) II) (vigor 2017-01-01). Until the end of the period of reclamação or impugnação, to correct errors
attributable to the taxpayer that give a lower tax than the one assessed on the declaration filed. -/
def subII (p : Prazos59) (s : Substituicao) : Bool :=
  decide (s.dia ≤ p.reclamacaoOuImpugnacao) && s.erroImputavelAoSujeitoPassivo && decide (s.novo < s.liquidado)

/-- Source: DL 433/1999 [anexo] art. 59 n.º 3 b) III) (vigor 2017-01-01). Until 60 days before the caducidade, to correct errors attributable to the
taxpayer that give a higher tax than the one assessed. -/
def subIII (p : Prazos59) (s : Substituicao) : Bool :=
  decide (s.dia + 60 ≤ p.caducidade) && s.erroImputavelAoSujeitoPassivo && decide (s.liquidado < s.novo)

/-- Source: DL 433/1999 [anexo] art. 59 n.º 3 (vigor 2017-01-01). Whether the declaration can be replaced, as the text is written: the opening words of b)
apply to I), II) and III). -/
def substituicaoLiteral (C : Cal) (p : Prazos59) (s : Substituicao) : Bool :=
  s.erro && (alineaA p s || (proemioB s && (subI C p s || subII p s || subIII p s)))

/-- Source: DL 433/1999 [anexo] art. 59 n.º 3 (vigor 2017-01-01). The reading that keeps II) useful: the opening words of b) are not applied to it. -/
def substituicaoUtil (C : Cal) (p : Prazos59) (s : Substituicao) : Bool :=
  s.erro && (alineaA p s || (proemioB s && (subI C p s || subIII p s)) || subII p s)

/-- **Finding.** When the tax previously determined is the tax assessed on the declaration, no replacement meets both the
opening words of b) and II). -/
theorem subalineaII_inalcancavel (p : Prazos59) (s : Substituicao) (h : s.apurado = s.liquidado) :
    (proemioB s && subII p s) = false := by
  cases hi : s.erroImputavelAoSujeitoPassivo <;> simp [proemioB, subII, hi]
  omega

/-- **Finding.** As written, once the filing period is over this article admits no declaration that does not raise the tax. -/
theorem literal_nunca_favoravel (C : Cal) (p : Prazos59) (s : Substituicao) (hd : p.entrega < s.dia)
    (hn : s.novo ≤ s.apurado) : substituicaoLiteral C p s = false := by
  have h1 : alineaA p s = false := by simp [alineaA]; omega
  have h2 : proemioB s = false := by simp [proemioB]; omega
  simp [substituicaoLiteral, h1, h2]

/-- **Finding.** The two readings differ exactly for the corrections of II) made after the filing period. -/
theorem leituras_59_diferem (C : Cal) (p : Prazos59) (s : Substituicao) (h : s.apurado = s.liquidado) :
    substituicaoLiteral C p s ≠ substituicaoUtil C p s ↔
      s.erro = true ∧ p.entrega < s.dia ∧ s.dia ≤ p.reclamacaoOuImpugnacao ∧
        s.erroImputavelAoSujeitoPassivo = true ∧ s.novo < s.liquidado := by
  by_cases h1 : s.dia ≤ p.entrega
  · have hA : alineaA p s = true := by simp [alineaA, h1]
    simp [substituicaoLiteral, substituicaoUtil, hA]
    omega
  · have hA : alineaA p s = false := by simp [alineaA]; omega
    by_cases h2 : s.novo < s.liquidado
    · have hP : proemioB s = false := by simp [proemioB]; omega
      cases he : s.erro <;> cases hi : s.erroImputavelAoSujeitoPassivo <;>
        simp [substituicaoLiteral, substituicaoUtil, hA, hP, subII, he, hi, h2]
      omega
    · have hII : subII p s = false := by simp [subII]; omega
      simp [substituicaoLiteral, substituicaoUtil, hA, hII, h2]

/-- Source: DL 433/1999 [anexo] art. 59 n.º 5 (vigor 2017-01-01). Whether a replacement declaration is converted into a reclamação graciosa (the
taxpayer being notified): filed within the period of the reclamação and not assessed by the AT. -/
def convolaEmReclamacao (dia fimReclamacaoGraciosa : Nat) (liquidadaPelaAT : Bool) : Bool :=
  decide (dia ≤ fimReclamacaoGraciosa) && !liquidadaPelaAT

/-- Source: DL 433/1999 [anexo] art. 59 n.º 6 (vigor 2017-01-01). Last day of reclamação, impugnação or revisão after a replacement declaration:
`semSubstituicao` is the last day without it and `recontado` the one any recount would give; a later one is ignored. -/
def fimAposSubstituicao (semSubstituicao recontado : Nat) : Nat := min semSubstituicao recontado

/-! ## 62 — assessment that follows a separate procedure -/

/-- Source: DL 433/1999 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Whether the assessment must follow the decision of the procedure that fixed or revised the
taxable amount: yes, unless it manifestly violates legal powers. -/
def liquidacaoSegueDecisao (procedimentoProprio violaManifestamenteCompetencias : Bool) : Bool :=
  procedimentoProprio && !violaManifestamenteCompetencias

/-- Who raises the violation of legal powers. -/
inductive IniciativaViolacao | contribuinte | administracao

/-- Source: DL 433/1999 [anexo] art. 62 n.º 2 (vigor 1900-01-01). Last day to notify the taxpayer of the declaration of the violation: 15 days after the end
of the procedure when the AT makes it; no period when the taxpayer asks for it. -/
def notificarViolacaoAte (C : Cal) (fimDoProcedimento : Nat) : IniciativaViolacao → Option Nat
  | .administracao => some (fimProc C fimDoProcedimento 15)
  | .contribuinte => none

/-! ## 63 — anti-abuse rule -/

/-- What the reasons of the draft and of the decision contain. -/
structure Fundamentacao63 where
  descricaoDaConstrucao : Bool
  demonstracaoDaFinalidadeFiscal : Bool
  negociosDaSubstanciaENormas : Bool
  conhecimentoDoSubstituto : Bool

/-- Source: DL 433/1999 [anexo] art. 63 n.º 3 a), b), c), d) (vigor 2019-05-04). Whether the reasons are complete; d) is needed only when there is a withholding
agent to whom it applies. -/
def fundamentacaoCompleta (f : Fundamentacao63) (alineaDAplicavel : Bool) : Bool :=
  f.descricaoDaConstrucao && f.demonstracaoDaFinalidadeFiscal && f.negociosDaSubstanciaENormas &&
    (!alineaDAplicavel || f.conhecimentoDoSubstituto)

/-- Source: DL 433/1999 [anexo] art. 63 n.º 5 (vigor 2019-05-04). Last day of the prior hearing, and to present evidence: 30 days from the notification of the
draft. -/
def fimAudicao63 (C : Cal) (notificacaoDoProjecto : Nat) : Nat := fimProc C notificacaoDoProjecto 30

/-- Source: DL 433/1999 [anexo] art. 63 n.ºs 4 a), 5, 7 (vigor 2019-05-04). Whether the prior hearing is over on day `dia`: the taxpayer was heard in time, or the
period ended. -/
def audicaoConcluida (C : Cal) (notificacaoDoProjecto : Nat) (exercida : Option Nat) (dia : Nat) : Bool :=
  (match exercida with
    | some e => decide (e ≤ fimAudicao63 C notificacaoDoProjecto) && decide (e ≤ dia)
    | none => false) || decide (fimAudicao63 C notificacaoDoProjecto < dia)

/-- A request for binding information on the same facts: its day and the day of the reply. -/
structure PedidoInformacao where
  dia : Nat
  resposta : Option Nat

/-- Source: DL 433/1999 [anexo] art. 63 n.º 8 (vigor 2019-05-04). The anti-abuse rule is excluded if the taxpayer asked for binding information on the facts that
support it and the AT did not reply within 150 days (looked at on day `dia`, that of the assessment). -/
def bloqueioPorSilencio (C : Cal) (pedido : Option PedidoInformacao) (dia : Nat) : Bool :=
  match pedido with
  | none => false
  | some p =>
    match p.resposta with
    | some r => decide (fimProc C p.dia 150 < r) && decide (fimProc C p.dia 150 < dia)
    | none => decide (fimProc C p.dia 150 < dia)

/-- Facts of an application of the anti-abuse rule of LGT 38 n.º 2. -/
structure Aplicacao63 where
  fundamentacao : Fundamentacao63
  alineaDAplicavel : Bool
  notificacaoDoProjecto : Nat
  audicaoExercida : Option Nat
  /-- Use of the general rules of liability in tax substitution (LGT 38 n.º 5). -/
  responsabilidadeDoSubstituto : Bool
  /-- Inspection directed at the beneficiary of the income and at the withholding agent. -/
  inspeccaoAoBeneficiarioEAoSubstituto : Bool
  /-- Day of the authorisation by the head of the service or by the official with delegated powers. -/
  autorizacao : Option Nat
  informacaoVinculativa : Option PedidoInformacao
  liquidacao : Nat

/-- Source: DL 433/1999 [anexo] art. 63 n.ºs 1, 3, 4, 7, 8 (vigor 2019-05-04). Whether the assessment based on the anti-abuse rule respects the procedure: complete
reasons, hearing, inspection when the withholding agent is held liable, authorisation after the hearing and before the
assessment, and no unanswered request for binding information. -/
def aplicacaoRegular (C : Cal) (a : Aplicacao63) : Bool :=
  fundamentacaoCompleta a.fundamentacao a.alineaDAplicavel &&
  (!a.responsabilidadeDoSubstituto || a.inspeccaoAoBeneficiarioEAoSubstituto) &&
  (match a.autorizacao with
    | some d => audicaoConcluida C a.notificacaoDoProjecto a.audicaoExercida d && decide (d ≤ a.liquidacao)
    | none => false) &&
  !bloqueioPorSilencio C a.informacaoVinculativa a.liquidacao

/-- Source: DL 433/1999 [anexo] art. 63 n.º 11 (vigor 2019-05-04). Whether a reclamação graciosa is a condition of the impugnação: always when the
assessment is based on the anti-abuse rule; other rules may also require it. -/
def reclamacaoNecessaria (baseadaNaAntiabuso exigidaPorOutraNorma : Bool) : Bool :=
  baseadaNaAntiabuso || exigidaPorOutraNorma

/-- Source: DL 433/1999 [anexo] art. 63 n.º 11 (vigor 2019-05-04). Whether the requirement of a prior reclamação is met. -/
def reclamacaoPreviaCumprida (necessaria reclamou : Bool) : Bool := !necessaria || reclamou

/-- Source: DL 433/1999 [anexo] art. 63 n.º 12 b) (vigor 2019-05-04). When LGT 38 n.º 5 was applied, the regional body competent for the reclamação of the withholding
agent (art. 75 n.º 1) also decides that of the beneficiary, and may join the two. -/
def orgaoDaReclamacaoDoBeneficiario {Orgao : Type} (aplicadaLGT38n5 : Bool) (doSubstituto doBeneficiario : Orgao) :
    Orgao := if aplicadaLGT38n5 then doSubstituto else doBeneficiario

/-- Source: DL 433/1999 [anexo] art. 63 n.º 13 (vigor 2019-05-04). Whether the beneficiary can opt for englobamento: LGT 38 n.º 5 was applied, a replacement
declaration with a request to the Director-General, within 120 days of knowing, or of being able to know, that the
decision on the corrections became final (the earlier of the two days). -/
def opcaoEnglobamentoAdmitida (C : Cal) (aplicadaLGT38n5 declaracaoSubstituicao requerimentoAoDiretorGeral : Bool)
    (conhecimento conhecimentoPossivel dia : Nat) : Bool :=
  aplicadaLGT38n5 && declaracaoSubstituicao && requerimentoAoDiretorGeral &&
    decide (dia ≤ fimProc C (min conhecimento conhecimentoPossivel) 120)

/-! ## 64 — rebuttal of presumptions -/

inductive ViaIlisao | reclamacaoGraciosa | impugnacaoJudicial | procedimentoContraditorio
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 64 n.ºs 1, 2 (vigor 1900-01-01). Ways to rebut a presumption of a rule of tax incidence: reclamação or impugnação of the act
based on it, or the special adversarial procedure opened by a petition with evidence to the local body. -/
def viaDisponivel (existeActoBaseadoNaPresuncao peticaoComProvaNoOrgaoLocal : Bool) : ViaIlisao → Bool
  | .reclamacaoGraciosa | .impugnacaoJudicial => existeActoBaseadoNaPresuncao
  | .procedimentoContraditorio => peticaoComProvaNoOrgaoLocal

/-- Source: DL 433/1999 [anexo] art. 64 n.º 3 (vigor 1900-01-01). Whether the petition is tacitly granted on day `dia`: no reply within six months, unless the
silence is attributable to the taxpayer. `resposta` is the day of the reply, if any. -/
def deferimentoTacito (C : Cal) (peticao : Date) (resposta : Option Nat) (imputavelAoContribuinte : Bool)
    (dia : Nat) : Bool :=
  !imputavelAoContribuinte && decide (fimProcMeses C peticao 6 < dia) &&
    match resposta with
    | some r => decide (fimProcMeses C peticao 6 < r)
    | none => true

/-- Source: DL 433/1999 [anexo] art. 64 n.º 4 (vigor 1900-01-01). Whether the decision of the procedure also has effects for the past: not if the general time
limits of reclamação or impugnação of the tax act have ended. -/
def efeitosParaOPassado (prazosGeraisTerminados : Bool) : Bool := !prazosGeraisTerminados

/-- The tacit grant of art. 64 n.º 3 comes at least 58 days after the nominal end (before any move to an open day) of the
four months of LGT 57 n.ºs 1 and 5 (DL 398/1998 [anexo]), which, if it applied to the petition, would first presume it refused for appeal purposes. -/
theorem deferimento_apos_indeferimento (C : Cal) (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    (addMonths t 4).toDays + 58 ≤ fimProcMeses C t 6 := by
  have h6 := (Law.Prazos.six_months_span t hv hy).1
  have hv' := hv
  simp only [valid, Bool.and_eq_true, decide_eq_true_eq] at hv'
  have h4 := (Law.Fiscal.CPPT.months4 t ⟨hy, hv'.1.1.1, hv'.1.1.2, hv'.1.2, hv'.2⟩).2
  have e : Law.Fiscal.CPPT.addMonths t 4 = addMonths t 4 := rfl
  rw [e] at h4
  have := Law.Prazos.roll_ge C.opn (addMonths t 6).toDays
  unfold fimProcMeses
  omega

/-! ## 73 — instruction of the reclamação graciosa -/

/-- Source: DL 433/1999 [anexo] art. 73 n.º 7 (vigor 2016-03-31). Whether art. 73 applies to the claim: not if it is based on the
tariff classification, the origin or the customs value of goods. -/
def regime73Aplicavel (classificacaoOrigemOuValorAduaneiro : Bool) : Bool := !classificacaoOrigemOuValorAduaneiro

inductive OrgaoReclamacao | perifericoRegional | perifericoLocal
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 73 n.ºs 1, 7 (vigor 2016-03-31). Body to which the claim is addressed: the regional one, unless
the law says otherwise (`leiDiversa`); `none` when the article does not apply. -/
def destinatarioReclamacao (aduaneira : Bool) (leiDiversa : Option OrgaoReclamacao) : Option OrgaoReclamacao :=
  if regime73Aplicavel aduaneira then some (leiDiversa.getD .perifericoRegional) else none

/-- Source: DL 433/1999 [anexo] art. 73 n.ºs 2, 3, 7 (vigor 2016-03-31). Last day for the local body (of the domicile or seat, of the
location of the goods or of the assessment) to instruct the claim, before it drafts a reasoned proposal of decision: 90
days (start not stated: the opening of the file); `none` when there is no instruction because it already has all the
necessary data, or when the article does not apply. -/
def instrucaoAte (C : Cal) (aduaneira dispoeDeTodosOsElementos : Bool) (instauracao : Nat) : Option Nat :=
  if regime73Aplicavel aduaneira && !dispoeDeTodosOsElementos then some (fimProc C instauracao 90) else none

/-! ## 77 — surcharge -/

/-- Outcome of the impugnação brought by the claimant. -/
inductive Impugnacao | naoDeduzida | pendente | improcedente | procedente
  deriving DecidableEq

/-- Source: DL 433/1999 [anexo] art. 77 n.º 1 (vigor 1900-01-01). Whether a surcharge at rate `r` can be applied: no reasonable grounds for the claim, and a rate of at
most 5 % of the coleta claimed against. -/
def agravamentoAdmissivel (motivosRazoaveis : Bool) (r : Rate) : Bool :=
  !motivosRazoaveis && decide (0 ≤ r) && decide (r ≤ 5000)

/-- Source: DL 433/1999 [anexo] art. 77 n.ºs 1, 2 (vigor 1900-01-01). Whether the surcharge can be demanded: at once if the reclamação is not a condition of the
impugnação; if it is, only after the impugnação brought by the claimant was dismissed. -/
def agravamentoExigivel (reclamacaoCondicao motivosRazoaveis : Bool) (r : Rate) (i : Impugnacao) : Bool :=
  agravamentoAdmissivel motivosRazoaveis r && (!reclamacaoCondicao || decide (i = .improcedente))

/-- Source: DL 433/1999 [anexo] art. 77 n.º 1 (vigor 1900-01-01). Amount of the surcharge, exact, in units of 10⁻⁵ cent. -/
def agravamento (coletaObjetoDoPedido : Cents) (r : Rate) : Int := scaled coletaObjetoDoPedido r

/-- Source: DL 433/1999 [anexo] art. 77 n.º 3 (vigor 1900-01-01). The surcharge can be challenged on its own, on the ground that the decision is unjust. -/
def impugnacaoAutonomaDoAgravamento (injusticaDaDecisao : Bool) : Bool := injusticaDaDecisao

/-- Together with art. 63 n.º 11: whoever claims against an assessment based on the anti-abuse rule cannot be made to pay the
surcharge unless he also goes to court and loses. -/
theorem antiabuso_sem_agravamento (outraNorma motivos : Bool) (r : Rate) (i : Impugnacao) (hi : i ≠ .improcedente) :
    agravamentoExigivel (reclamacaoNecessaria true outraNorma) motivos r i = false := by
  simp [agravamentoExigivel, reclamacaoNecessaria, hi]

end Law.Acts.DL_433_1999.P001
