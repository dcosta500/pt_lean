import Law.Prazos.Counting

/-!
# Lei 41/2013 [anexo] (CPC), batch 005: voluntary jurisdiction (995–1080), inventory (1101–1131), arbitration (1137)

## Formalized
Articles 995, 998, 1002, 1013, 1020, 1021, 1046, 1051, 1057, 1058, 1061, 1062, 1080, 1101, 1102, 1105, 1110, 1126, 1131
and 1137. Nothing in the batch is triaged.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). A procedural period ends at `fim`: it is counted by `Law.Prazos.cpcEnd`
  (CPC article 138: start day excluded, suspended in the judicial holidays unless the case is urgent, end on a closed
  day moved to the next business day) after adding the *dilação* of article 245 (`dil`, an input), because article 142
  counts both as one period. "In time" means by that end; the three extra business days against a multa (article 139
  n.º 5) and justo impedimento (article 140) are not repeated here.
* `urg` is the flag "ato em processo que a lei considere urgente"; the calendar `C` is arbitrary.
* Periods that run outside court (the 8 days of 1061, the second reading of the 15 days of 1058) are counted by
  Código Civil article 279 (`ccEnd`), which article 296 of that code makes the default for legal periods.
* Where an article says "citado para contestar" without a period (1002, 1021, 1058, 1061), the period is the 10 days of
  article 293 n.º 2, through article 986 n.º 1 (`prazoContestarSupletivo`; see the second finding).
* Judgments ("fundado motivo", "fundamento válido", "razões ponderosas", "acordo viável", …) are `Bool` inputs.
* 995 n.º 3: the 30 days are read as the interval between the original and the new date of the conference.
* 1061 n.º 1 ("não averbar … ou não passar … uma cautela"): literal and purposive readings, see
  `leituras1061_diferem_sse`. The purposive one is supported by n.º 3 of the article, so this is not a finding.

## Findings
* `remissoes1102_erradas`, `remissoes1102_corrigidas`: 1102 n.º 1 b) and c) cite paragraph numbers of article 1097 that
  are off by one; "alínea e) do n.º 2" does not exist and "alínea c) do n.º 2" is not the list of assets.
* `capitulo986_literal`: article 986 n.º 1 extends the 10-day opposition to "os processos regulados neste capítulo",
  but its chapter (Título XV, Capítulo I) regulates no process; read literally, the contestação in 1002, 1021, 1058 and
  1061 would have 30 days (articles 549 n.º 1 and 569 n.º 1) instead of 10.

## Left out
Content of the minutes (1020 n.º 2), the precautions fixed by the judgment (1013 n.º 5), proof offered with each
pleading (1105 n.º 2), the rules on caução borrowed for the guarantee (1058 n.º 3), the mention of the object of the
conference in the notification (1110 n.º 4), and the amount of the multa for absence (1110 n.º 5), which the article does
not fix.
-/

namespace Law.Acts.Lei_41_2013.P005
open Law.Prazos

/-! ## Common machinery -/

/-- Last day of a procedural period of `n` days whose trigger falls on day `s`, with a dilação of `dil` days (0 if none).
Counted under CPC article 138, joined to the dilação by article 142. -/
def fim (C : Cal) (urg : Bool) (s dil n : Nat) : Nat := cpcEnd C urg s (dil + n)

/-- A later trigger never makes the period end earlier. -/
theorem fim_mono (C : Cal) (urg : Bool) {s s' : Nat} (h : s ≤ s') (dil n : Nat) :
    fim C urg s dil n ≤ fim C urg s' dil n := by
  unfold fim cpcEnd
  apply roll_mono
  cases urg
  · exact addC_mono_s _ h _
  · simp; exact h

theorem fim_ge (C : Cal) (urg : Bool) (s dil n : Nat) : s + dil + n ≤ fim C urg s dil n := by
  have := cpc_ge C urg s (dil + n); unfold fim; omega

/-- Two readings of "processos regulados neste capítulo" in CPC article 986 n.º 1: the chapter in which the article
stands, or the whole Título XV (voluntary jurisdiction). -/
inductive Leitura986 | capitulo | titulo
  deriving DecidableEq, Repr

/-- Days to contest in a voluntary-jurisdiction process whose own article says only "citado para contestar".
With the Título reading, article 986 n.º 1 sends to article 293 n.º 2 (10 days). With the literal reading, no chapter
after the first is covered and article 549 n.º 1 leads to the 30 days of article 569 n.º 1. -/
def prazoContestarLeitura : Leitura986 → Nat
  | .titulo => 10
  | .capitulo => 30

/-- The default used in this file: the Título reading. -/
def prazoContestarSupletivo : Nat := prazoContestarLeitura .titulo

/-- FINDING (drafting). "São aplicáveis aos processos regulados neste capítulo as disposições dos artigos 292.º a
295.º": articles 986 to 988 are the whole of Capítulo I and regulate no process. If the words are taken literally, every
"citado para contestar" of the later chapters gets a term never earlier, for any service date and calendar, and a
period 20 days longer. -/
theorem capitulo986_literal (C : Cal) (urg : Bool) (cit dil : Nat) :
    prazoContestarLeitura .capitulo = prazoContestarLeitura .titulo + 20 ∧
    fim C urg cit dil (prazoContestarLeitura .titulo) ≤ fim C urg cit dil (prazoContestarLeitura .capitulo) := by
  refine ⟨rfl, ?_⟩
  unfold fim cpcEnd
  apply roll_mono
  cases urg
  · exact addC_mono_k _ _ (by simp [prazoContestarLeitura])
  · simp [prazoContestarLeitura]

/-- The value backed by more than half of the votes cast, if there is one. -/
def maioria {α : Type} [DecidableEq α] (votos : List α) : Option α :=
  votos.find? fun v => decide (2 * votos.count v > votos.length)

theorem maioria_tres {α : Type} [DecidableEq α] (a b c : α) :
    maioria [a, b, c] = if a = b ∨ a = c then some a else if b = c then some b else none := by
  by_cases h1 : a = b <;> by_cases h2 : a = c <;> by_cases h3 : b = c <;>
    simp_all [maioria, List.find?, List.count_cons, eq_comm]

/-! ## Art. 995 — conference in divorce or separation by mutual consent -/

/-- Source: Lei 41/2013 [anexo] art. 995 n.º 1 (vigor 1900-01-01). The judge fixes the day of the conference unless there
is ground for rejecting the request in limine. -/
def marcaConferencia (fundamentoIndeferimentoLiminar : Bool) : Bool := !fundamentoIndeferimentoLiminar

/-- Source: Lei 41/2013 [anexo] art. 995 n.º 1 (vigor 1900-01-01). Persons the judge may also summon to the conference:
relatives or relatives by marriage of the spouses, or anyone whose presence the judge finds useful. -/
def podeConvocar (parenteOuAfim presencaUtil : Bool) : Bool := parenteOuAfim || presencaUtil

/-- Source: Lei 41/2013 [anexo] art. 995 n.º 2 (vigor 1900-01-01). A spouse may be represented only if absent from the
mainland or the island where the conference takes place, or unable to appear, and only by an attorney with special
powers. -/
def representacaoAdmitida (ausenteContinenteOuIlha impossibilitado procuradorPoderesEspeciais : Bool) : Bool :=
  (ausenteContinenteOuIlha || impossibilitado) && procuradorPoderesEspeciais

/-- Source: Lei 41/2013 [anexo] art. 995 n.º 3 (vigor 1900-01-01). The conference of day `dia` may be postponed to day
`novo`, at most 30 days later, when there is good reason to presume that the inability to appear ceases within that
time. Mere absence from the mainland or island (the other case of n.º 2) is not an "impossibilidade de comparência". -/
def adiamentoAdmitido (impossibilitado motivoParaPresumirCessacaoNoPrazo : Bool) (dia novo : Nat) : Bool :=
  impossibilitado && motivoParaPresumirCessacaoNoPrazo && decide (dia < novo ∧ novo ≤ dia + 30)

/-! ## Art. 998 — renewal of the contentious divorce action -/

/-- Why the divorce or separation by mutual consent was not decreed. -/
inductive MotivoNaoDecretado | reconciliacao | outro
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 998 n.ºs 1–2 (vigor 2023-01-17). Either party of the original action may ask for its
renewal when the consensual process came from the conversion of a contentious one (article 931 n.º 5), the divorce or
separation was not decreed (`motivo` is `some _`) for a reason other than reconciliation, and the request is made within
30 days after the conference in which that reason was found. -/
def renovacaoAdmitida (C : Cal) (urg convertidoDeLitigioso parteDaAcaoPrimitiva : Bool)
    (motivo : Option MotivoNaoDecretado) (conferencia pedido : Nat) : Bool :=
  convertidoDeLitigioso && parteDaAcaoPrimitiva && decide (motivo = some .outro) &&
    decide (conferencia ≤ pedido ∧ pedido ≤ fim C urg conferencia 0 30)

/-! ## Art. 1002 — court decision in place of the majority of co-owners -/

/-- Source: DL 47344/1966 [anexo] art. 985 n.º 4 and art. 1407 n.º 1 (vigor 1900-01-01). Legal majority of co-owners for
acts of administration: more than half of the co-owners, who also represent at least half of the total value of the
shares. -/
def maioriaLegal (aFavor consortes valorAFavor valorTotal : Nat) : Bool :=
  decide (consortes < 2 * aFavor) && decide (valorTotal ≤ 2 * valorAFavor)

/-- How a co-owner stands towards the proposed act. -/
inductive Posicao | aFavor | opos | naoSePronunciou
  deriving DecidableEq, Repr

/-- Next step after the service period. -/
inductive Tramite1000 | audienciaFinalAposDiligencias | juizResolveAposInformacoes
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1002 n.º 1 (vigor 1900-01-01). The court may replace the deliberation when the act is
one of administration and the legal majority cannot be formed. -/
def suprimentoMaioriaAdmitido (atoDeAdministracao maioriaPossivel : Bool) : Bool :=
  atoDeAdministracao && !maioriaPossivel

/-- Source: Lei 41/2013 [anexo] art. 1002 n.º 2 (vigor 1900-01-01). Only the co-owners who opposed the act are served to
contest it. -/
def citado1002 (p : Posicao) : Bool := decide (p = .opos)

/-- Source: Lei 41/2013 [anexo] art. 1002 n.º 1 (vigor 1900-01-01). Procedure borrowed from article 1000: if any of those
served contests in time (`contestacoes` are the days of the pleadings, `cit` the day of service, the last one if there are
several, as in article 569 n.º 2), a final hearing
follows the prior inquiries; otherwise the judge decides after obtaining the necessary information. -/
def tramite1002 (C : Cal) (urg : Bool) (cit dil : Nat) (contestacoes : List Nat) : Tramite1000 :=
  if contestacoes.any (fun d => decide (d ≤ fim C urg cit dil prazoContestarSupletivo))
  then .audienciaFinalAposDiligencias else .juizResolveAposInformacoes

/-- With two co-owners the legal majority is unanimity, whatever the shares: the owner of 99 % must also go to court
under article 1002 if the other does not agree. -/
theorem dois_consortes_unanimidade (aFavor valorAFavor valorTotal : Nat) (h : aFavor ≤ 2)
    (hm : maioriaLegal aFavor 2 valorAFavor valorTotal = true) : aFavor = 2 := by
  simp [maioriaLegal] at hm; omega

/-! ## Art. 1013 — leave to sell or encumber assets subject to fideicomisso -/

inductive ParteFideicomisso | fiduciario | fideicomissario
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1013 n.ºs 1 and 3 (vigor 1900-01-01). Either of the two may apply, and the other one
is served. -/
def citado1013 : ParteFideicomisso → ParteFideicomisso
  | .fideicomissario => .fiduciario
  | .fiduciario => .fideicomissario

/-- Source: Lei 41/2013 [anexo] art. 1013 n.º 3 (vigor 1900-01-01). The person served may contest within 10 days of
service. -/
def contestacao1013EmTempo (C : Cal) (urg : Bool) (cit dil contestacao : Nat) : Bool :=
  decide (contestacao ≤ fim C urg cit dil 10)

/-- Source: Lei 41/2013 [anexo] art. 1013 n.ºs 2 and 4 (vigor 1900-01-01). The judge can decide once the evidence and
information are collected and a contestação was lodged or its period is over; silence is not consent, because the need or
usefulness of the act must still be shown (`none` = not yet decidable, `some b` = leave granted or refused). -/
def decisao1013 (C : Cal) (urg : Bool) (cit dil : Nat) (contestacao : Option Nat) (hoje : Nat)
    (provasColhidas necessidadeOuUtilidade : Bool) : Option Bool :=
  if provasColhidas && (contestacao.any (· ≤ hoje) || decide (fim C urg cit dil 10 < hoje))
  then some necessidadeOuUtilidade else none

/-! ## Art. 1020 — vote in the family council -/

/-- Source: Lei 41/2013 [anexo] art. 1020 n.º 1 (vigor 1900-01-01). The council (two members and the Ministério Público,
Código Civil article 1951) decides by majority of votes; if no majority can be formed, the vote of the Ministério
Público prevails. The case of an absent member is governed by Código Civil article 1957 n.º 3, not by this rule. -/
def deliberacaoConselho {α : Type} [DecidableEq α] (vogal1 vogal2 mp : α) : α :=
  (maioria [vogal1, vogal2, mp]).getD mp

/-- The Ministério Público is outvoted exactly when the two members agree with each other and not with it. -/
theorem mp_vencido_sse {α : Type} [DecidableEq α] (v1 v2 mp : α) :
    deliberacaoConselho v1 v2 mp ≠ mp ↔ v1 = v2 ∧ v1 ≠ mp := by
  unfold deliberacaoConselho; rw [maioria_tres]
  by_cases h1 : v1 = v2 <;> by_cases h2 : v1 = mp <;> by_cases h3 : v2 = mp <;> simp_all

/-! ## Art. 1021 — provisional curatorship of the absentee's assets -/

inductive Interveniente1021
  | detentorOuPossuidor | conjuge | herdeiroPresumido | conhecidoInteressadoNaConservacao
  | ministerioPublico | ausente | outroInteressado
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1021 n.º 1 (vigor 1900-01-01). The application must give reasons and name the holders
or possessors of the assets, the spouse, the presumed heirs and the known persons interested in preserving them. -/
def indicadoNoRequerimento : Interveniente1021 → Bool
  | .detentorOuPossuidor | .conjuge | .herdeiroPresumido | .conhecidoInteressadoNaConservacao => true
  | .ministerioPublico | .ausente | .outroInteressado => false

/-- Form of service. -/
inductive FormaCitacao | normal | editos30Dias
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1021 n.º 2 (vigor 1900-01-01). Who is served to contest, and how: the persons named in
the application, the Ministério Público unless it is the applicant, and, by éditos of 30 days, the absentee and any
other interested persons. `none` = not served. -/
def citacao1021 (mpRequerente : Bool) : Interveniente1021 → Option FormaCitacao
  | .ministerioPublico => if mpRequerente then none else some .normal
  | .ausente | .outroInteressado => some .editos30Dias
  | _ => some .normal

/-- Source: Lei 41/2013 [anexo] art. 1021 n.º 2 (vigor 1900-01-01). Last day to contest, from the day `cit` on which the
service counts as made: the 30 days of the éditos are the dilação, followed by the subsidiary period to contest; with
ordinary service `dil` is whatever dilação applies. -/
def fimContestar1021 (C : Cal) (urg : Bool) (cit dil : Nat) : FormaCitacao → Nat
  | .normal => fim C urg cit dil prazoContestarSupletivo
  | .editos30Dias => fim C urg cit 30 prazoContestarSupletivo

/-- Source: Lei 41/2013 [anexo] art. 1021 n.º 3 (vigor 1900-01-01). Judgment is given once the admitted evidence is
produced and the necessary information obtained. -/
def lavraSentenca1021 (provasProduzidas informacoesObtidas : Bool) : Bool := provasProduzidas && informacoesObtidas

/-! ## Art. 1046 — production of things or documents -/

/-- Source: Lei 41/2013 [anexo] art. 1046 n.º 1 (vigor 1900-01-01). A contestação is admitted within 15 days of the service
of the holder, from the holder or, if the holder has the things or documents on behalf of somebody else, also from that
person, even if the holder does not contest. -/
def contestacao1046Admitida (C : Cal) (urg : Bool) (citDetentor dil : Nat)
    (porDetentor detemEmNomeDeOutrem porEsseOutrem : Bool) (contestacao : Nat) : Bool :=
  (porDetentor || (detemEmNomeDeOutrem && porEsseOutrem)) && decide (contestacao ≤ fim C urg citDetentor dil 15)

/-- Source: Lei 41/2013 [anexo] art. 1046 n.º 2 (vigor 1900-01-01). The judge fixes day, time and place for the production
if nobody contested, or if the contestação was held unfounded. `none` = no contestação, `some p` = contestação judged,
`p` saying whether it was upheld. -/
def designaApresentacao (contestacaoProcedente : Option Bool) : Bool := contestacaoProcedente != some true

inductive Objeto1046
  | coisaMovelOuDocumento (transportavelEmMao : Bool)
  | imovel
  deriving DecidableEq, Repr

inductive Local1046 | tribunal | ondeSeEncontre
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1046 n.º 3 (vigor 1900-01-01). Things or documents that can be carried by hand are
produced in court; other movables and immovables where they are. -/
def localApresentacao : Objeto1046 → Local1046
  | .coisaMovelOuDocumento true => .tribunal
  | .coisaMovelOuDocumento false | .imovel => .ondeSeEncontre

/-! ## Art. 1051 — decision after a judicial inquiry into a company -/

/-- What the parties ask for. -/
inductive Pretensao1051
  /-- measures of voluntary jurisdiction, such as removal of those responsible or appointment of an administrator -/
  | providenciaJurisdicaoVoluntaria
  | dissolucao
  /-- claim that can be joined to the inquiry but goes beyond voluntary jurisdiction -/
  | cumulavelForaDaJurisdicaoVoluntaria
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1051 n.º 1 (vigor 1900-01-01). The judge decides on the facts after the report is
notified to the parties and the other necessary evidence is taken. -/
def decide1051 (inqueritoConcluido relatorioNotificado demaisDiligencias : Bool) : Bool :=
  inqueritoConcluido && relatorioNotificado && demaisDiligencias

/-- Source: Lei 41/2013 [anexo] art. 1051 n.º 2 (vigor 1900-01-01). Measures may be requested within 15 days of the
notification of the report, or of the decision on the facts (`none` = not yet notified): each notification is read as
opening its own period. -/
def pedidoProvidencias1051 (C : Cal) (urg : Bool) (notifRelatorio notifDecisao : Option Nat) (pedido : Nat) : Bool :=
  let aberta := fun n => decide (n ≤ pedido ∧ pedido ≤ fim C urg n 0 15)
  notifRelatorio.any aberta || notifDecisao.any aberta

/-- Source: Lei 41/2013 [anexo] art. 1051 n.º 3 (vigor 1900-01-01). Dissolution, or a claim beyond voluntary jurisdiction
that can be joined to the inquiry, moves the case to the common declaratory procedure. -/
def segueProcessoComum : Pretensao1051 → Bool
  | .providenciaJurisdicaoVoluntaria => false
  | .dissolucao | .cumulavelForaDaJurisdicaoVoluntaria => true

/-- Source: Lei 41/2013 [anexo] art. 1051 n.º 4 (vigor 1900-01-01). The respondents may demand publication of the decision,
in the newspaper they name, if it does not confirm the facts alleged as ground of the inquiry. -/
def podeExigirPublicacao (factosConfirmados : Bool) : Bool := !factosConfirmados

/-- The two periods need not meet: a request after the period opened by the report and before the decision is notified
is out of time, although a new period opens with the decision. -/
theorem intervalo1051 (C : Cal) (urg : Bool) (rel dec pedido : Nat)
    (h1 : fim C urg rel 0 15 < pedido) (h2 : pedido < dec) :
    pedidoProvidencias1051 C urg (some rel) (some dec) pedido = false ∧
    pedidoProvidencias1051 C urg (some rel) (some dec) dec = true := by
  have := fim_ge C urg dec 0 15
  simp [pedidoProvidencias1051]; omega

/-! ## Art. 1057 — court-ordered general meeting -/

/-- Source: Lei 41/2013 [anexo] art. 1057 n.º 1 (vigor 1900-01-01). A person with an interest may ask the judge to convene
the meeting when the law allows a judicial convocation or when its holding or functioning is unlawfully prevented. -/
def podeRequererConvocacao (interessado convocavelJudicialmente impedidaIlicitamente : Bool) : Bool :=
  interessado && (convocavelJudicialmente || impedidaIlicitamente)

/-- Source: Lei 41/2013 [anexo] art. 1057 n.º 2 (vigor 1900-01-01). Last day for the judge to make the inquiries (hearing
the administration only if he finds it convenient) and decide: 10 days after the articles of association are filed. -/
def fimDecisao1057 (C : Cal) (urg : Bool) (juncaoTitulo : Nat) : Nat := fim C urg juncaoTitulo 0 10

/-- Source: Lei 41/2013 [anexo] art. 1057 n.ºs 3–4 (vigor 1900-01-01). Valid choice of the chair named by the judge when
the request is granted: a member of the company, or an outsider of recognised standing when the law so determines or
weighty reasons advise it. "Neste caso, é escolhida pessoa de reconhecida idoneidade" is read as covering every choice of
an outsider; it could also be confined to the case of weighty reasons. -/
def presidenteValido (socio leiDetermina razoesPonderosas reconhecidaIdoneidade : Bool) : Bool :=
  if socio then !leiDetermina else (leiDetermina || razoesPonderosas) && reconhecidaIdoneidade

/-! ## Art. 1058 — creditor's opposition to a distribution of reserves or profits -/

/-- Source: Lei 41/2013 [anexo] art. 1058 n.º 1 (vigor 1900-01-01). The creditor must prove the credit and that payment or
an adequate guarantee was requested from the company (day `solicitacao`) at least 15 days before the application. -/
def oposicaoDistribuicao (provaCredito : Bool) (solicitacao : Option Nat) (requerimento : Nat) : Bool :=
  provaCredito && solicitacao.any fun s => decide (s + 15 ≤ requerimento)

/-- What the company may do once served. -/
inductive Resposta1058 | contestar | satisfazer | garantir
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1058 n.º 2 (vigor 1900-01-01). Answers open to the company within the period to
contest: contest, pay the credit if it is already due, or guarantee it adequately. -/
def resposta1058Eficaz (C : Cal) (urg : Bool) (cit dil : Nat) (creditoExigivel garantiaAdequada : Bool)
    (r : Resposta1058) (dia : Nat) : Bool :=
  decide (dia ≤ fim C urg cit dil prazoContestarSupletivo) &&
    match r with
    | .contestar => true
    | .satisfazer => creditoExigivel
    | .garantir => garantiaAdequada

/-- The "15 dias" of 1058 n.º 1 can be read as 15 elapsed days (definition above) or as a period of two weeks under Código
Civil article 279 d) and e) that must be over (`ccEnd … < requerimento`). The second is never laxer, and both give the
same answer unless the 14th day is a Sunday or holiday. -/
theorem quinzeDias1058 (C : Cal) (s r : Nat) :
    (ccEnd C s 15 < r → s + 15 ≤ r) ∧ (ccOpen C (s + 14) = true → (ccEnd C s 15 < r ↔ s + 15 ≤ r)) := by
  have h := ccEnd_ge C s 15
  have e : ccEff 15 = 14 := rfl
  rw [e] at h
  refine ⟨fun _ => by omega, fun ho => ?_⟩
  have : ccEnd C s 15 = s + 14 := by unfold ccEnd; rw [e]; exact roll_self _ _ ho
  omega

/-! ## Arts. 1061–1062 — registration of shares or bonds -/

/-- Done within the 8 days of 1061 n.º 1 counted from the presentation of the titles. -/
def feitoEmOitoDias (C : Cal) (apresentacao : Nat) (dia : Option Nat) : Bool :=
  dia.any fun d => decide (d ≤ ccEnd C apresentacao 8)

/-- Source: Lei 41/2013 [anexo] art. 1061 n.º 1 (vigor 1900-01-01), read with its n.º 3 (the cautela has the same value as
the registration). The holder may ask the court to order the registration when, 8 days after presenting the titles, the
company has, without valid ground, neither registered them nor issued a cautela declaring them fit for registration. -/
def direitoAverbamento (C : Cal) (apresentacao hoje : Nat) (averbou cautela : Option Nat)
    (fundamentoValido : Bool) : Bool :=
  decide (ccEnd C apresentacao 8 < hoje) && !fundamentoValido &&
    !feitoEmOitoDias C apresentacao averbou && !feitoEmOitoDias C apresentacao cautela

/-- Source: Lei 41/2013 [anexo] art. 1061 n.º 1 (vigor 1900-01-01), word by word: "não averbar … ou não passar, no mesmo
prazo, uma cautela", so that either omission is enough. -/
def direitoAverbamentoLiteral (C : Cal) (apresentacao hoje : Nat) (averbou cautela : Option Nat)
    (fundamentoValido : Bool) : Bool :=
  decide (ccEnd C apresentacao 8 < hoje) && !fundamentoValido &&
    (!feitoEmOitoDias C apresentacao averbou || !feitoEmOitoDias C apresentacao cautela)

/-- The literal reading differs exactly when the company did one of the two things in time and not the other; it would let
a holder whose titles were registered in time sue for want of a cautela. -/
theorem leituras1061_diferem_sse (C : Cal) (a h : Nat) (av ca : Option Nat) (f : Bool) :
    direitoAverbamento C a h av ca f ≠ direitoAverbamentoLiteral C a h av ca f ↔
      ccEnd C a 8 < h ∧ f = false ∧ feitoEmOitoDias C a av ≠ feitoEmOitoDias C a ca := by
  unfold direitoAverbamento direitoAverbamentoLiteral
  by_cases hh : ccEnd C a 8 < h <;> cases f <;> cases feitoEmOitoDias C a av <;>
    cases feitoEmOitoDias C a ca <;> simp [hh]

/-- Source: Lei 41/2013 [anexo] art. 1061 n.º 2 (vigor 1900-01-01). The registration is ordered at once if the company,
served to contest, does not do so in time (`contestacao` = day of the pleading, if any). -/
def averbamentoOrdenadoLogo (C : Cal) (urg : Bool) (cit dil : Nat) (contestacao : Option Nat) (hoje : Nat) : Bool :=
  let f := fim C urg cit dil prazoContestarSupletivo
  decide (f < hoje) && !contestacao.any fun d => decide (d ≤ f)

/-- Source: Lei 41/2013 [anexo] art. 1061 n.º 3 (vigor 1900-01-01). The holder has the position of a registered holder with
either the registration or the cautela. -/
def valeComoAverbado (averbado temCautela : Bool) : Bool := averbado || temCautela

inductive Estado1062 | semExecucao | aguardaCumprimento | averbadoPelaSociedade | pertenceJudicial
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1062 n.ºs 1–2 (vigor 1900-01-01). Once the registration is finally ordered, the holder
has the company notified (day `notificacao`) to comply within 5 days; if it does not, the judicial endorsement is
entered on the titles. -/
def estado1062 (C : Cal) (urg ordemDefinitiva : Bool) (notificacao cumprimento : Option Nat) (hoje : Nat) :
    Estado1062 :=
  match ordemDefinitiva, notificacao with
  | true, some n =>
    let f := fim C urg n 0 5
    if cumprimento.any (fun d => decide (d ≤ f ∧ d ≤ hoje)) then .averbadoPelaSociedade
    else if hoje ≤ f then .aguardaCumprimento else .pertenceJudicial
  | _, _ => .semExecucao

/-- Source: Lei 41/2013 [anexo] art. 1062 n.º 2 (vigor 1900-01-01). The judicial endorsement counts for all purposes as
registration. -/
def Estado1062.averbado : Estado1062 → Bool
  | .averbadoPelaSociedade | .pertenceJudicial => true
  | .semExecucao | .aguardaCumprimento => false

/-- The company cannot hold up a final order beyond the 5 days: whatever it does, the titles count as registered on any
later day. -/
theorem averbado_apos_cinco_dias (C : Cal) (urg : Bool) (n hoje : Nat) (cumprimento : Option Nat)
    (h : fim C urg n 0 5 < hoje) : (estado1062 C urg true (some n) cumprimento hoje).averbado = true := by
  simp only [estado1062]
  split
  · rfl
  · rw [if_neg (by omega)]; rfl

/-! ## Art. 1080 — assets of an extinct legal person: who is served, and until when -/

/-- The facts that decide who is served. -/
structure Caso1080 where
  mpRequerente : Bool
  propoeAtribuicaoAoEstado : Bool
  haLiquidatarios : Bool
  liquidatariosRequerentes : Bool
  testamenteiroExisteEConhecido : Bool

inductive Citando1080 | ministerioPublico | representantesDoBeneficiario | liquidatarios | testamenteiros
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1080 n.ºs 1–2 (vigor 1900-01-01). Who is served: the Ministério Público unless it is
the applicant; the representatives of the legal person proposed to receive the assets, except when the applicant is the
Ministério Público and proposes the State; the liquidators, if any, unless they are the applicants; the executors, if
they exist and are known. -/
def citado1080 (x : Caso1080) : Citando1080 → Bool
  | .ministerioPublico => !x.mpRequerente
  | .representantesDoBeneficiario => !(x.mpRequerente && x.propoeAtribuicaoAoEstado)
  | .liquidatarios => x.haLiquidatarios && !x.liquidatariosRequerentes
  | .testamenteiros => x.testamenteiroExisteEConhecido

/-- Day of the last of several services. -/
def ultimaCitacao (cits : List Nat) : Nat := cits.foldr max 0

/-- Source: Lei 41/2013 [anexo] art. 1080 n.º 1 (vigor 1900-01-01). Single last day for all those served to pronounce
themselves: 20 days from the last service (`dil` = dilação of that service). -/
def fim1080 (C : Cal) (urg : Bool) (cits : List Nat) (dil : Nat) : Nat := fim C urg (ultimaCitacao cits) dil 20

theorem le_ultimaCitacao {s : Nat} {cits : List Nat} (h : s ∈ cits) : s ≤ ultimaCitacao cits := by
  induction cits with
  | nil => simp at h
  | cons a l ih =>
    simp only [ultimaCitacao, List.foldr_cons, List.mem_cons] at *
    rcases h with h | h
    · subst h; exact Nat.le_max_left _ _
    · exact Nat.le_trans (ih h) (Nat.le_max_right _ _)

/-- With the same dilação for all, nobody loses by the common term: it is never earlier than 20 days counted from one's
own service. -/
theorem fim1080_ge_proprio (C : Cal) (urg : Bool) (cits : List Nat) (dil s : Nat) (h : s ∈ cits) :
    fim C urg s dil 20 ≤ fim1080 C urg cits dil := fim_mono C urg (le_ultimaCitacao h) _ _

/-- Source: Lei 41/2013 [anexo] art. 1080 n.º 3 (vigor 1900-01-01). Besides those served, anyone who proves a legitimate
interest in the case may intervene, even if the interest is only moral. -/
def podeIntervir1080 (provaInteresseLegitimoPatrimonial provaInteresseLegitimoMoral : Bool) : Bool :=
  provaInteresseLegitimoPatrimonial || provaInteresseLegitimoMoral

/-! ## Art. 1101 — inventory: assets held by somebody else -/

/-- Conduct of the holder notified to give access to the assets within the period set by the judge. -/
inductive Notificado1101 | facultaAcessoEElementos | alegaInexistenciaOuExclusao | naoColabora
  deriving DecidableEq, Repr

inductive Passo1101 | relacionarBens | ouvirRestantesInteressadosEDecidir | juizPodeOrdenarDiligenciasEApreensao
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1101 n.ºs 1–3 (vigor 2020-01-01). When the applicant declares that he cannot list some
assets because another person holds them, that person is notified; the next step depends on the answer. `none` = no such
declaration. The seizure under n.º 3 lasts only as long as is indispensable for listing the assets. -/
def passo1101 (declaraImpossibilidade : Bool) (n : Notificado1101) : Option Passo1101 :=
  if declaraImpossibilidade then
    some (match n with
      | .facultaAcessoEElementos => .relacionarBens
      | .alegaInexistenciaOuExclusao => .ouvirRestantesInteressadosEDecidir
      | .naoColabora => .juizPodeOrdenarDiligenciasEApreensao)
  else none

/-- Source: Lei 41/2013 [anexo] art. 1101 n.º 2 (vigor 2020-01-01). The other interested persons have 20 days from their
notification to pronounce themselves. -/
def fimPronuncia1101 (C : Cal) (urg : Bool) (notificacao : Nat) : Nat := fim C urg notificacao 0 20

/-- Source: Lei 41/2013 [anexo] art. 1101 n.º 2 (vigor 2020-01-01). The judge decides on listing the assets only after that
period has ended. -/
def juizDecideInclusao (C : Cal) (urg : Bool) (notificacao hoje : Nat) : Bool :=
  decide (fimPronuncia1101 C urg notificacao < hoje)

/-! ## Art. 1102 — inventory: service of the cabeça de casal -/

inductive Dever1102
  | confirmarCorrigirCompletarRequerimento | apresentarOuCompletarRelacaoDeBens | apresentarCompromissoDeHonra
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1102 n.º 1 (vigor 2020-01-01). What the cabeça de casal is warned, on service, to do:
all three duties if the initial application was not lodged by him, none otherwise. -/
def deveres1102 (requerimentoDoCabecaDeCasal : Bool) : List Dever1102 :=
  if requerimentoDoCabecaDeCasal then []
  else [.confirmarCorrigirCompletarRequerimento, .apresentarOuCompletarRelacaoDeBens, .apresentarCompromissoDeHonra]

/-- Source: Lei 41/2013 [anexo] art. 1102 n.º 2 (vigor 2020-01-01). An extension can be granted if he cannot present all the
required elements, justifies the failure and asks for the extension with reasons. -/
def prorrogacao1102Admitida (faltamElementos justificaFalta pedidoFundamentado : Bool) : Bool :=
  faltamElementos && justificaFalta && pedidoFundamentado

/-- Source: Lei 41/2013 [anexo] art. 1102 n.ºs 1–2 (vigor 2020-01-01). Last day for those duties: 30 days from service,
plus the extension granted by the judge (`prorrogacao` days, 0 if none; the article sets no maximum). -/
def fim1102 (C : Cal) (urg : Bool) (cit dil prorrogacao : Nat) : Nat := fim C urg cit dil (30 + prorrogacao)

/-- Contents of article 1097 of the CPC (text in force since 2020-01-01). -/
inductive Conteudo1097
  | identificarAutorDaHeranca | justificarQualidadeDeCabecaDeCasal | identificarInteressados
  | certidaoDeObitoELegitimidade | testamentosConvencoesDoacoes | relacaoDeBens | relacaoDeCreditosEDividas
  | compromissoDeHonra
  deriving DecidableEq, Repr

/-- Where each alínea of article 1097 n.ºs 2 and 3 stands (number of the paragraph, letter); `none` = no such alínea.
Only a helper for the cross-references of article 1102. -/
def alinea1097 : Nat → Char → Option Conteudo1097
  | 2, 'a' => some .identificarAutorDaHeranca
  | 2, 'b' => some .justificarQualidadeDeCabecaDeCasal
  | 2, 'c' => some .identificarInteressados
  | 3, 'a' => some .certidaoDeObitoELegitimidade
  | 3, 'b' => some .testamentosConvencoesDoacoes
  | 3, 'c' => some .relacaoDeBens
  | 3, 'd' => some .relacaoDeCreditosEDividas
  | 3, 'e' => some .compromissoDeHonra
  | _, _ => none

/-- What article 1102 n.º 1 says the cited alínea contains. -/
def conteudoPressuposto : Dever1102 → Option Conteudo1097
  | .apresentarOuCompletarRelacaoDeBens => some .relacaoDeBens
  | .apresentarCompromissoDeHonra => some .compromissoDeHonra
  | .confirmarCorrigirCompletarRequerimento => none

/-- Source: Lei 41/2013 [anexo] art. 1102 n.º 1 b) and c) (vigor 2020-01-01). The alínea of article 1097 cited for each
duty: "alínea c) do n.º 2 artigo 1097.º" and "alínea e) do n.º 2 e do n.º 3 do artigo 1097.º". -/
def remissao1102 : Dever1102 → Option (Nat × Char)
  | .apresentarOuCompletarRelacaoDeBens => some (2, 'c')
  | .apresentarCompromissoDeHonra => some (2, 'e')
  | .confirmarCorrigirCompletarRequerimento => none

/-- FINDING. Neither alínea cited by 1102 n.º 1 is the right one: n.º 2 c) of article 1097 is the identification of the
interested persons, not the list of assets, and n.º 2 e) does not exist. -/
theorem remissoes1102_erradas :
    (remissao1102 .apresentarOuCompletarRelacaoDeBens).bind (fun r => alinea1097 r.1 r.2)
      = some .identificarInteressados ∧
    (remissao1102 .apresentarCompromissoDeHonra).bind (fun r => alinea1097 r.1 r.2) = none := by decide

/-- Adding one to the paragraph number repairs both references, for every duty that cites an alínea. (The same shift turns
"do n.º 3" in alínea c) into n.º 4, which is indeed the rule on the signature of the compromisso de honra.) -/
theorem remissoes1102_corrigidas (d : Dever1102) :
    (remissao1102 d).bind (fun r => alinea1097 (r.1 + 1) r.2) = conteudoPressuposto d := by
  cases d <;> decide

/-! ## Art. 1105 — inventory: answer to oppositions, challenges and claims -/

/-- Source: Lei 41/2013 [anexo] art. 1105 n.º 1 (vigor 2020-01-01). When an opposition, challenge or claim is lodged, the
interested persons are notified and those with standing on the question raised may answer within 30 days. -/
def resposta1105Admitida (C : Cal) (urg legitimidadeSobreAQuestao : Bool) (notificacao resposta : Nat) : Bool :=
  legitimidadeSobreAQuestao && decide (resposta ≤ fim C urg notificacao 0 30)

/-- Source: Lei 41/2013 [anexo] art. 1105 n.º 3 (vigor 2020-01-01). The question is decided after the necessary evidence is
taken, unless the judge suspends the case or refers the parties to the ordinary courts (articles 1092 and 1093). -/
def questaoDecidida1105 (diligenciasEfetuadas remetidaOuSuspensa : Bool) : Bool :=
  diligenciasEfetuadas && !remetidaOuSuspensa

/-- Source: Lei 41/2013 [anexo] art. 1105 n.º 4 (vigor 2020-01-01). Concealment of assets is judged together with the
accusation of missing assets; if proved, the heir keeps nothing of the share `quota` he had in the concealed assets
(sanction of Código Civil article 2096 n.º 1; "sonegação" requires intentional concealment). -/
def quotaNosBensSonegados (sonegacaoProvada : Bool) (quota : Cents) : Cents := if sonegacaoProvada then 0 else quota

/-- Source: Lei 41/2013 [anexo] art. 1105 n.º 5 (vigor 2020-01-01). The inventory goes on for the remaining assets when the
dispute is a claim against the list of assets, or a claim by a third party to own listed assets, and the interested
persons were referred to the ordinary courts. -/
def prossegueQuantoAosDemaisBens (reclamacaoContraRelacao terceiroArrogaTitularidade remetidosMeiosComuns : Bool) :
    Bool :=
  (reclamacaoContraRelacao || terceiroArrogaTitularidade) && remetidosMeiosComuns

inductive EstadoCredito | litigioso | eliminadoComDireitoRessalvado
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1105 n.ºs 6–7 (vigor 2020-01-01). Credit listed by the cabeça de casal and denied by the
alleged debtor: if kept on the list it is deemed disputed; if removed, the interested persons keep the right to claim
payment by the proper means. -/
def creditoNegado (mantidoNaRelacao : Bool) : EstadoCredito :=
  if mantidoNaRelacao then .litigioso else .eliminadoComDireitoRessalvado

/-! ## Art. 1110 — inventory: case management and conference of interested persons -/

/-- Source: Lei 41/2013 [anexo] art. 1110 n.º 1 a) (vigor 2020-01-01). Must the judge settle a given question in the
"despacho de saneamento"? Once the necessary inquiries are made, yes, for every question that can influence the partition
and the determination of the assets to be divided. -/
def resolveNoSaneamento (diligenciasNecessariasRealizadas influiNaPartilhaOuNosBens : Bool) : Bool :=
  diligenciasNecessariasRealizadas && influiNaPartilhaOuNosBens

/-- Source: Lei 41/2013 [anexo] art. 1110 n.º 1 b) (vigor 2020-01-01). Who is notified to propose the form of the partition:
the interested persons, and the Ministério Público when it intervenes as a principal party. -/
def notificadoParaPropor (interessado mpIntervencaoPrincipal : Bool) : Bool := interessado || mpIntervencaoPrincipal

/-- Source: Lei 41/2013 [anexo] art. 1110 n.º 1 b) (vigor 2020-01-01). Last day to propose the form of the partition: 20
days from the notification. -/
def fimProposta1110 (C : Cal) (urg : Bool) (notificacao : Nat) : Nat := fim C urg notificacao 0 20

/-- Source: Lei 41/2013 [anexo] art. 1110 n.º 2 (vigor 2020-01-01). Only after that period does the judge rule on how the
partition is to be organised (fixing the ideal shares) and fix the day of the conference. -/
def despachoEMarcacao1110 (C : Cal) (urg : Bool) (notificacao hoje : Nat) : Bool :=
  decide (fimProposta1110 C urg notificacao < hoje)

inductive RegimeBens | separacao | outro
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1110 n.º 3 (vigor 2020-01-01). Is the spouse of a directly interested person summoned to
the conference? Yes unless married under separation of property; and even then if the family home of that interested
person is among the assets to be divided. -/
def conjugeConvocado (regime : RegimeBens) (casaMoradaNosBens : Bool) : Bool :=
  decide (regime ≠ .separacao) || casaMoradaNosBens

/-- Source: Lei 41/2013 [anexo] art. 1110 n.º 6 (vigor 2020-01-01). Valid representative at the conference: a mandatário with
special powers, or any other interested person. -/
def representanteValido (mandatarioPoderesEspeciais outroInteressado : Bool) : Bool :=
  mandatarioPoderesEspeciais || outroInteressado

/-- Source: Lei 41/2013 [anexo] art. 1110 n.º 5 (vigor 2020-01-01). Multa for a directly interested person or summoned spouse
who, duly notified, neither appears in person nor is represented. The article fixes no amount. -/
def sujeitoAMulta1110 (notificado compareceu representado : Bool) : Bool :=
  notificado && !compareceu && !representado

/-- Source: Lei 41/2013 [anexo] art. 1110 n.º 7 (vigor 2020-01-01). The judge may postpone the conference when one of those
summoned is missing, only once, and only if there is reason to think that an agreement on the composition of the shares
is viable with everybody present. -/
def podeAdiarConferencia (faltaConvocado : Bool) (adiamentosAnteriores : Nat) (acordoViavelComTodos : Bool) : Bool :=
  faltaConvocado && adiamentosAnteriores == 0 && acordoViavelComTodos

/-! ## Art. 1126 — correction of a partition -/

/-- Source: Lei 41/2013 [anexo] art. 1126 n.º 1 (vigor 2020-01-01). Errors that allow a correction: error of fact in the
description or classification of the assets, or any other error capable of vitiating the will of the parties. -/
def erroRelevante (erroDeFactoNosBens outroErroQueViciaVontade : Bool) : Bool :=
  erroDeFactoNosBens || outroErroQueViciaVontade

/-- Source: Lei 41/2013 [anexo] art. 1126 n.º 2 (vigor 2020-01-01). Last day of the request without agreement: one year from
the day on which the error could be known. One year is not "inferior a seis meses", so it runs through the judicial
holidays (article 138 n.º 1), and an end on a closed day moves to the next business day. -/
def fim1126 (C : Cal) (cognoscibilidade : Date) : Nat := roll C.opn (addMonths cognoscibilidade 12).toDays

/-- Source: Lei 41/2013 [anexo] art. 1126 n.ºs 1–2 (vigor 2020-01-01). Can the partition be corrected in the same inventory,
even after the approving decision is final? By agreement of all interested persons, at any time; without it, only on a
reasoned request made within the year, for an error that could be known only after the decision (day `decisao`). -/
def emendaAdmitida (C : Cal) (erro acordoDeTodos pedidoFundamentado : Bool) (decisao cognoscibilidade : Date)
    (pedido : Nat) : Bool :=
  erro && (acordoDeTodos || (pedidoFundamentado && decide (decisao.toDays < cognoscibilidade.toDays) &&
    decide (pedido ≤ fim1126 C cognoscibilidade)))

/-- An error that could already be known on the day of the decision is corrected under this article only by agreement of
everybody, however quickly the request is made. -/
theorem erro_cognoscivel_na_decisao (C : Cal) (erro acordo fund : Bool) (dec cog : Date) (pedido : Nat)
    (h : cog.toDays ≤ dec.toDays) :
    emendaAdmitida C erro acordo fund dec cog pedido = (erro && acordo) := by
  have : ¬ dec.toDays < cog.toDays := by omega
  simp [emendaAdmitida, this]

/-! ## Art. 1131 — inventory of an absentee's estate -/

inductive Pessoa1131
  | conjugeNaoSeparado | conjugeSeparadoJudicialmente | herdeiro | titularDireitoDependenteDaMorte | outra
  deriving DecidableEq, Repr

/-- Source: Lei 41/2013 [anexo] art. 1131 n.º 1 (vigor 2020-01-01). Persons who must be served and may intervene: those of
Código Civil article 100, i.e. the spouse not judicially separated, the heirs, and those with a right over the assets
that depends on the absentee's death. -/
def citado1131 : Pessoa1131 → Bool
  | .conjugeNaoSeparado | .herdeiro | .titularDireitoDependenteDaMorte => true
  | .conjugeSeparadoJudicialmente | .outra => false

/-- Source: Lei 41/2013 [anexo] art. 1131 n.º 2 (vigor 2020-01-01). Any person served may, within 30 days of service, oppose
the date of the absence or of the last news given in the case, and must state the date considered exact. -/
def oposicaoData1131 (C : Cal) (urg citado : Bool) (cit dil oposicao : Nat) (dataIndicada : Option Date) : Bool :=
  citado && dataIndicada.isSome && decide (oposicao ≤ fim C urg cit dil 30)

/-- Source: Lei 41/2013 [anexo] art. 1131 n.º 3 (vigor 2020-01-01). Immediate delivery may be requested by whoever claims a
right to certain assets that does not depend on the partition. -/
def podePedirEntregaImediata (direitoInvocado independenteDaPartilha : Bool) : Bool :=
  direitoInvocado && independenteDaPartilha

/-- Source: Lei 41/2013 [anexo] art. 1131 n.ºs 4–6 (vigor 2020-01-01). Definitive curator of one asset: the person to whom
its immediate delivery was ordered (`entregaImediata`); otherwise the one to whom the inventory decision gives it; but
another curator receives it if security was required from that person and not given. -/
def curadorDefinitivo {Pessoa : Type} (entregaImediata : Option Pessoa) (deferidoNoInventario outro : Pessoa)
    (caucaoExigida caucaoPrestada : Bool) : Pessoa :=
  if caucaoExigida && !caucaoPrestada then outro else entregaImediata.getD deferidoNoInventario

/-! ## Art. 1137 — compulsory arbitration: the third arbitrator -/

/-- Source: Lei 41/2013 [anexo] art. 1137 n.º 1 (vigor 2020-01-01). Either party may have the other notified to appoint
arbitrators; the rest follows the Lei da Arbitragem Voluntária. -/
def podeRequererNomeacao (parte : Bool) : Bool := parte

/-- Source: Lei 41/2013 [anexo] art. 1137 n.º 2 (vigor 2020-01-01). Vote `c` that the third arbitrator, who always votes, may
cast on one point on which the other two voted `a` and `b`: where they diverge he must side with one of them. -/
def votoTerceiroValido {α : Type} [DecidableEq α] (a b c : α) : Bool :=
  decide (a = b) || decide (c = a) || decide (c = b)

/-- The duty is exactly what is needed: a vote respects it if and only if there is a majority on the point, and then the
majority position is always that of one of the first two arbitrators. The family council of 1020 solves the same deadlock
the other way, letting the vote of the Ministério Público prevail even if nobody else shares it. -/
theorem terceiro_arbitro_maioria {α : Type} [DecidableEq α] (a b c : α) :
    (votoTerceiroValido a b c = true ↔ (maioria [a, b, c]).isSome = true) ∧
    (∀ r, maioria [a, b, c] = some r → r = a ∨ r = b) := by
  rw [maioria_tres]
  by_cases h1 : a = b <;> by_cases h2 : a = c <;> by_cases h3 : b = c <;>
    simp_all [votoTerceiroValido, eq_comm]

end Law.Acts.Lei_41_2013.P005
