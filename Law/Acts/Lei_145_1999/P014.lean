import Law.Common
import Law.Prazos.Counting

/-!
# Lei 145/1999 (Regulamento de Disciplina da GNR, annex): defence, report, decision, appeals, revision

## Articles formalized (source: `Lei 145/1999`, `[anexo]`, consolidated text in `data/dre.sqlite3`)
* art. 99 (period for the defence: 20 days / 45 days if absent in unknown place / extension up to 20 days);
* art. 101 (instructor's evidence-taking: 30 days, grounds for refusal, 5-day appeal with immediate effect, non-autonomous
  challenge of the appeal decision, new evidence ordered ex officio);
* art. 102 (final report within 10 days, content alternative arquivamento / penalty, remittal in 24 hours, forwarding
  by an incompetent entity);
* art. 105 (mandatory mentions of the punitive / arquivamento order, grounds of arquivamento, 30-day decision period
  and its triggers);
* art. 109 (processo de averiguações: start in 24 hours, 15 days + equal extension, 3-day report, the four outcomes);
* art. 115 (inquérito / sindicância report: 10 days extendable to 30, partial report);
* art. 116 (remittal in 48 hours; inquiry absorbed as instruction phase);
* art. 118 (hierarchical appeal: standing, addressee, 15 days, 5 days per level of the chain);
* art. 119 (decision of the comandante-geral within 30 days of receipt);
* art. 120 (optional appeal to the MAI from a comandante-geral decision imposing suspensão agravada, 15 days);
* art. 121 (new evidence with the appeal only if it could not be produced earlier; start of diligências in 5 days);
* art. 129 (decision on admission of revision in 15 days, different instructor, appeals);
* art. 130 (revision at any time, but within one year of the possibility to invoke the grounds);
* art. 131 (revision by apenso, 20-day answer).

## Modelling choices and readings
* Periods are counted as whole days (or hours) elapsed from the trigger; an act is in time when `elapsed ≤ period`.
  The regulation does not say how days are counted (calendar vs business days), so no calendar is applied.
* Art. 99 n.º 3 "pode ser prorrogado ... até ao máximo de 20 dias" is read as an extension of at most 20 days added to
  the base period (n.º 1 or n.º 2). The alternative "total period capped at 20 days" leaves no room for any extension
  under n.º 1 (20 days already) and would shorten the 45 days of n.º 2: `leituraTetoTotal_vazia` / `_encurta`.
  The extension is discretionary ("pode"), so a granted flag is an input besides complexity and the request.
* Art. 115 n.º 1 "no prazo de 10 dias, prorrogável até ao máximo de 30" is read the other way, as a total cap of 30
  days (the phrase qualifies the period, not the extension); `relatorioSindicancia_le_30`.
* Art. 105 n.º 4 lists three dates "contados das seguintes datas"; read as: the period runs from the latest of the
  dates that occur in the case (receipt; end of the art. 103 period; receipt of / end of period for a parecer).
  Ordering complementary diligências or asking a parecer therefore never shortens the period (`prazoDecisao_mono`).
* Art. 109 n.º 3 "prorrogável por igual período" = exactly 15 more days. Art. 109 n.º 4: the report is due 3 days after
  the end of the period or after the earlier confirmation of indícios and author, whichever comes first.
* Art. 109 n.º 5: "suficientemente indiciada" and "identificado o seu autor" are judgment inputs; outcomes b) and c) are
  then mutually exclusive and, once the indícios are confirmed, one of them always applies (`b_c_exclusivas`,
  `b_ou_c_quando_confirmados`). Outcome d) (sindicância) may coexist with c): the text leaves the choice to the entity.
* Art. 118 n.º 1: standing is "decisão que reputem lesiva" (judgment input) for all four persons, plus, for the
  arguido only, the imposition of any sanction. Art. 118 n.º 6: each of the `n` responsáveis in the chain has 5 days;
  together with art. 119 the comandante-geral's decision is due at most `5 n + 30` days after the chain starts,
  ignoring transit time, which the text does not regulate (`decisaoRecurso_limite`).
* Art. 130 n.º 2 "um ano" is computed with `Law.Prazos.addMonths` (12 months, CC 279 c) style end date).

## Notes (not findings)
* Art. 119 gives the deadline only for the comandante-geral; appeals under art. 118 n.º 3 a) (acts of the
  comandante-geral) go to the Minister, for whom these articles set no decision period.
* Art. 120 (appeal to the MAI only from comandante-geral decisions imposing suspensão agravada, "facultativo") and
  art. 118 n.º 3 a) (appeal to the MAI from any act of the comandante-geral) overlap; art. 120 is read as the second-tier
  appeal from a comandante-geral decision on a hierarchical appeal (it follows art. 119). Art. 129 n.º 3 makes the appeal
  from the comandante-geral "necessário" in revision. Not claimed as a defect: the scope of each provision turns on
  context the text does not make explicit.
* Art. 101 n.º 4 (5 days) is the specific period that art. 101 n.º 3 announces ("com as especificidades"), not a clash with
  the 15 days of art. 118 n.º 4.
* Art. 130 n.º 1 "a todo o tempo" is expressly "sem prejuízo" of the one-year period of n.º 2.

## Findings
None.

## Left out
Art. 102 n.º 1 a)-d) and art. 105 n.º 2 b)/d) content requirements are kept as tags, not their substance; art. 118 n.º 2
(form of the request); art. 121 n.º 1-2 (powers, written record); art. 131 n.º 2's onward reference to arts. 101 ff.
-/

namespace Law.Acts.Lei_145_1999.P014

open Law

/-! ## Art. 99 — Prazo de apresentação da defesa -/

/-- How the accusation reached the arguido (art. 98 n.ºs 3-4 as referred to by art. 99). -/
inductive Notificacao
  | notificado          -- notified personally or by registered letter
  | ausenteParteIncerta -- absent in unknown place: aviso published in the DR
  deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 99 n.º 1 (vigor 1900-01-01). Base period: 20 days from notification, or
(art. 99 n.º 2) 45 days from publication of the aviso when the arguido is absent in unknown place. -/
def prazoDefesaBase : Notificacao → Nat
  | .notificado => 20
  | .ausenteParteIncerta => 45

/-- Request to extend the defence period (art. 99 n.º 3). -/
structure Prorrogacao where
  excepcionalComplexidade : Bool
  requeridaPeloArguido : Bool
  deferida : Bool   -- "pode ser prorrogado": discretionary grant
  dias : Nat

/-- Source: Lei 145/1999 [anexo] art. 99 n.º 3 (vigor 1900-01-01). Extension only in exceptionally complex cases, on
the arguido's request, when granted, and by at most 20 days. -/
def prorrogacaoValida (p : Prorrogacao) : Bool :=
  p.excepcionalComplexidade && p.requeridaPeloArguido && p.deferida && p.dias ≤ 20

/-- Source: Lei 145/1999 [anexo] art. 99 n.º 2 (vigor 1900-01-01). Period for the defence in days, counted from the
notification (n.º 1) or from the aviso (n.º 2), plus a valid extension (n.º 3). -/
def prazoDefesa (n : Notificacao) (p : Option Prorrogacao) : Nat :=
  prazoDefesaBase n + match p with
    | some q => if prorrogacaoValida q then q.dias else 0
    | none => 0

def defesaTempestiva (n : Notificacao) (p : Option Prorrogacao) (decorridos : Nat) : Bool :=
  decorridos ≤ prazoDefesa n p

theorem prazoDefesa_le (n : Notificacao) (p : Option Prorrogacao) :
    prazoDefesaBase n ≤ prazoDefesa n p ∧ prazoDefesa n p ≤ prazoDefesaBase n + 20 := by
  unfold prazoDefesa
  cases p with
  | none => simp
  | some q =>
    simp only
    by_cases h : prorrogacaoValida q = true
    · simp only [prorrogacaoValida, Bool.and_eq_true, decide_eq_true_eq] at h
      simp [prorrogacaoValida, h]
    · simp [h]

/-- Under the alternative reading of art. 99 n.º 3 (total period capped at 20 days), no extension is possible for a
notified arguido. -/
theorem leituraTetoTotal_vazia (total : Nat) (h : total ≤ 20) :
    total ≤ prazoDefesaBase .notificado := by simp [prazoDefesaBase]; omega

/-- ... and an "extended" period would be shorter than the 45 days of art. 99 n.º 2. -/
theorem leituraTetoTotal_encurta (total : Nat) (h : total ≤ 20) :
    total < prazoDefesaBase .ausenteParteIncerta := by simp [prazoDefesaBase]; omega

/-! ## Art. 101 — Diligências de prova -/

/-- Source: Lei 145/1999 [anexo] art. 101 n.º 1 (vigor 1900-01-01). The instructor carries out the evidence requested
by the arguido within 30 days. -/
def prazoDiligencias : Nat := 30

/-- Grounds for refusal (art. 101 n.º 2), all judgment inputs. -/
structure FundamentoRecusa where
  dilatorias : Bool
  impertinentes : Bool
  desnecessarias : Bool
  factosSuficientementeProvados : Bool

/-- Source: Lei 145/1999 [anexo] art. 101 n.º 2 (vigor 1900-01-01). Refusal needs a reasoned order and one of the
listed grounds. -/
def podeRecusar (f : FundamentoRecusa) (despachoFundamentado : Bool) : Bool :=
  despachoFundamentado &&
    (f.dilatorias || f.impertinentes || f.desnecessarias || f.factosSuficientementeProvados)

/-- Source: Lei 145/1999 [anexo] art. 101 n.º 4 (vigor 1900-01-01). Appeal against refusal of diligências the arguido
considers indispensable (n.º 3): within 5 days; it goes up immediately, in the case file. -/
def prazoRecursoIndeferimento : Nat := 5

/-- Source: Lei 145/1999 [anexo] art. 101 n.º 3 (vigor 1900-01-01). Admissibility of the interlocutory appeal. -/
def recursoIndeferimentoAdmissivel (indeferimento consideradasIndispensaveis : Bool) (decorridos : Nat) : Bool :=
  indeferimento && consideradasIndispensaveis && decorridos ≤ prazoRecursoIndeferimento

/-- Moment at which a decision can be challenged. -/
inductive MomentoImpugnacao | autonomo | soNoRecursoDaDecisaoFinal deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 101 n.º 5 (vigor 1900-01-01). A decision dismissing the interlocutory appeal
can only be challenged in the appeal from the final decision; granting it is not restricted by n.º 5. -/
def impugnacaoDecisaoRecurso (negaProvimento : Bool) : MomentoImpugnacao :=
  if negaProvimento then .soNoRecursoDaDecisaoFinal else .autonomo

/-- Source: Lei 145/1999 [anexo] art. 101 n.º 6 (vigor 1900-01-01). After the arguido's evidence, new diligências
may be ordered by reasoned order if convenient for the truth; the arguido is informed. -/
def novasDiligenciasPermitidas (provaArguidoFinda despachoFundamentado convenientes : Bool) : Bool :=
  provaArguidoFinda && despachoFundamentado && convenientes

/-! ## Art. 102 — Relatório final do instrutor -/

/-- Source: Lei 145/1999 [anexo] art. 102 n.º 1 (vigor 2014-09-27). Final report due within 10 days of the end of the
defence phase. -/
def prazoRelatorioFinal : Nat := 10

/-- What the report proposes. -/
inductive Proposta | arquivamento | sancao deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 102 n.º 1 e) (vigor 2014-09-27). Proposal of arquivamento if the accusation is
considered insubsistente; otherwise opinion on guilt and the just penalty (d). -/
def propostaRelatorio (acusacaoInsubsistente : Bool) : Proposta :=
  if acusacaoInsubsistente then .arquivamento else .sancao

/-- Who receives the reported case. -/
inductive Destino | entidadeInstauradora | entidadeCompetente deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 102 n.º 2 (vigor 2014-09-27). Remitted within 24 hours to the entity that ordered
the proceedings, which forwards it (by reasoned order) to the competent entity if it considers itself incompetent. -/
def prazoRemessaHoras : Nat := 24

def decisorFinal (instauradoraCompetente : Bool) : Destino :=
  if instauradoraCompetente then .entidadeInstauradora else .entidadeCompetente

/-! ## Art. 105 — Decisão final -/

/-- Mentions of art. 105 n.º 2 a)-f). -/
inductive Mencao
  | identificacao | factosProvados | disposicoesLegais | fundamentosSancao | classeComportamento | dataAssinatura
  deriving DecidableEq, Repr

inductive TipoDespacho | punitivo | arquivamento deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 105 n.º 2 (vigor 2014-09-27). Mandatory mentions: all six for a punitive order;
(n.º 3) only a), b), c) and f) for arquivamento. -/
def mencoesObrigatorias : TipoDespacho → List Mencao
  | .punitivo => [.identificacao, .factosProvados, .disposicoesLegais, .fundamentosSancao,
                  .classeComportamento, .dataAssinatura]
  | .arquivamento => [.identificacao, .factosProvados, .disposicoesLegais, .dataAssinatura]

/-- Source: Lei 145/1999 [anexo] art. 105 n.º 3 (vigor 2014-09-27). The arquivamento order must state one of these grounds. -/
inductive MotivoArquivamento | faltaProvaCulpabilidade | inocencia | extincaoProcedimento | naoIlicitoDisciplinar
  deriving DecidableEq, Repr

def despachoCompleto (t : TipoDespacho) (ms : List Mencao) (motivo : Option MotivoArquivamento) : Bool :=
  (mencoesObrigatorias t).all (fun m => ms.contains m) &&
    (match t with | .arquivamento => motivo.isSome | .punitivo => true)

theorem arquivamento_sub_punitivo (m : Mencao) :
    m ∈ mencoesObrigatorias .arquivamento → m ∈ mencoesObrigatorias .punitivo := by
  cases m <;> simp [mencoesObrigatorias]

/-- Source: Lei 145/1999 [anexo] art. 105 n.º 4 (vigor 2014-09-27). The final decision is due 30 days after the latest
applicable trigger: receipt of the case (a), end of the art. 103 period (b), receipt of / end of the period for the
parecer (c). Days are absolute day numbers. -/
def prazoDecisao (rececao : Nat) (fimDiligencias parecer : Option Nat) : Nat :=
  max rececao (max (fimDiligencias.getD 0) (parecer.getD 0)) + 30

theorem prazoDecisao_mono (r d p : Nat) (fd fp : Option Nat) :
    prazoDecisao r none none ≤ prazoDecisao r (some d) fp ∧
    prazoDecisao r fd none ≤ prazoDecisao r fd (some p) := by
  unfold prazoDecisao; cases fd <;> cases fp <;> simp <;> omega

/-! ## Art. 109 — Processo de averiguações -/

/-- Source: Lei 145/1999 [anexo] art. 109 n.º 1 (vigor 1900-01-01). Start within 24 hours of the communication of the
order to the instructor. -/
def prazoInicioAveriguacoesHoras : Nat := 24

/-- Source: Lei 145/1999 [anexo] art. 109 n.º 3 (vigor 1900-01-01). 15 days from the start, extendable once by an equal
period by the ordering entity on the instructor's proposal. -/
def prazoConclusaoAveriguacoes (propostaInstrutor deferida : Bool) : Nat :=
  if propostaInstrutor && deferida then 30 else 15

/-- Source: Lei 145/1999 [anexo] art. 109 n.º 4 (vigor 1900-01-01). Report due 3 days after the end of the period or
after the earlier confirmation of indícios and identification of the possible author (day numbers from the start). -/
def prazoRelatorioAveriguacoes (prorrogado : Bool) (confirmacao : Option Nat) : Nat :=
  let fim := if prorrogado then 30 else 15
  (match confirmacao with | some c => min c fim | none => fim) + 3

theorem relatorioAveriguacoes_le (p : Bool) (c : Option Nat) : prazoRelatorioAveriguacoes p c ≤ 33 := by
  unfold prazoRelatorioAveriguacoes; cases p <;> cases c <;> simp <;> omega

/-- Facts found, all judgment inputs (art. 109 n.º 5). -/
structure Apuramento where
  haLugarProcedimento : Bool
  indiciosConfirmados : Bool
  autorConhecido : Bool
  suficientementeIndiciada : Bool
  amplitudeGravidade : Bool

inductive Desfecho | arquivamento | inquerito | disciplinar | sindicancia deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 109 n.º 5 (vigor 1900-01-01). Outcomes a)-d) open on the facts found. -/
def desfechoAdmissivel (a : Apuramento) : Desfecho → Bool
  | .arquivamento => !a.haLugarProcedimento
  | .inquerito => a.indiciosConfirmados && (!a.autorConhecido || !a.suficientementeIndiciada)
  | .disciplinar => a.suficientementeIndiciada && a.autorConhecido
  | .sindicancia => a.amplitudeGravidade

theorem b_c_exclusivas (a : Apuramento) :
    ¬ (desfechoAdmissivel a .inquerito = true ∧ desfechoAdmissivel a .disciplinar = true) := by
  cases a; simp [desfechoAdmissivel]; decide +revert

theorem b_ou_c_quando_confirmados (a : Apuramento) (h : a.indiciosConfirmados = true) :
    desfechoAdmissivel a .inquerito = true ∨ desfechoAdmissivel a .disciplinar = true := by
  cases a; simp_all [desfechoAdmissivel]; decide +revert

/-- Source: Lei 145/1999 [anexo] art. 109 n.º 6 (vigor 1900-01-01). When inquérito or disciplinary proceedings follow,
the averiguações become their instruction phase (rights of hearing and defence preserved). -/
def integraInstrucao : Desfecho → Bool
  | .inquerito | .disciplinar => true
  | _ => false

/-! ## Arts. 115-116 — Inquérito e sindicância -/

/-- Source: Lei 145/1999 [anexo] art. 115 n.º 1 (vigor 1900-01-01). Final report within 10 days, extendable up to a
total of 30. -/
def prazoRelatorioSindicancia (prorrogacao : Nat) : Nat := min (10 + prorrogacao) 30

theorem relatorioSindicancia_le_30 (p : Nat) :
    10 ≤ prazoRelatorioSindicancia p ∧ prazoRelatorioSindicancia p ≤ 30 := by
  unfold prazoRelatorioSindicancia; omega

/-- Source: Lei 145/1999 [anexo] art. 115 n.º 2 (vigor 1900-01-01). A partial report is due when facts constituting a
disciplinary offence and their authors are found during the inquiry. -/
def relatorioParcelarDevido (factosInfracao autoresConhecidos : Bool) : Bool :=
  factosInfracao && autoresConhecidos

/-- Source: Lei 145/1999 [anexo] art. 116 n.º 1 (vigor 1900-01-01). The instructor remits the case within 48 hours;
(n.º 2) a subsequent disciplinary process absorbs the inquiry as its instruction phase. -/
def prazoRemessaSindicanciaHoras : Nat := 48

/-! ## Arts. 118-121 — Recurso hierárquico -/

inductive Recorrente | arguido | queixoso | participante | denunciante deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 118 n.º 1 (vigor 2014-09-27). Standing: a decision considered harmful to rights
or protected interests; the arguido may also appeal whenever any sanction is imposed. -/
def legitimidade (r : Recorrente) (reputaLesiva sancaoImposta : Bool) : Bool :=
  reputaLesiva || (r == .arguido && sancaoImposta)

inductive Autor | comandanteGeral | dependenteDoComandanteGeral deriving DecidableEq, Repr
inductive Destinatario | ministroAdministracaoInterna | comandanteGeral deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 118 n.º 3 (vigor 2014-09-27). Addressee of the appeal. -/
def destinatario : Autor → Destinatario
  | .comandanteGeral => .ministroAdministracaoInterna
  | .dependenteDoComandanteGeral => .comandanteGeral

/-- Source: Lei 145/1999 [anexo] art. 118 n.º 4 (vigor 2014-09-27). Filed with the deciding entity within 15 days of
notification of the decision. -/
def prazoRecursoHierarquico : Nat := 15

def recursoTempestivo (decorridos : Nat) : Bool := decorridos ≤ prazoRecursoHierarquico

/-- Source: Lei 145/1999 [anexo] art. 118 n.º 6 (vigor 2014-09-27). Each of the `n` responsáveis in the chain up to the
comandante-geral (n.º 5) has 5 days to comment. -/
def prazoPronunciaCadeia (n : Nat) : Nat := 5 * n

/-- Source: Lei 145/1999 [anexo] art. 119 (vigor 1900-01-01). The comandante-geral decides within 30 days of receiving
the case. -/
def prazoDecisaoRecurso : Nat := 30

/-- Upper bound from the start of the chain to the comandante-geral's decision, ignoring transit (arts. 118 n.º 6 + 119). -/
theorem decisaoRecurso_limite (n : Nat) : prazoPronunciaCadeia n + prazoDecisaoRecurso = 5 * n + 30 := rfl

/-- Source: Lei 145/1999 [anexo] art. 120 (vigor 2014-09-27). Optional appeal to the MAI from a comandante-geral
decision imposing suspensão agravada, within 15 days of notification. -/
def recursoMAIAdmissivel (decisaoComandanteGeral suspensaoAgravada : Bool) (decorridos : Nat) : Bool :=
  decisaoComandanteGeral && suspensaoAgravada && decorridos ≤ 15

/-- Source: Lei 145/1999 [anexo] art. 121 n.º 3 (vigor 1900-01-01). New evidence with the appeal only if it could not
have been produced before; the competent entity orders the start of the diligências within 5 days. -/
def novaProvaAdmissivel (naoPodiaAntes : Bool) : Bool := naoPodiaAntes

def prazoInicioDiligenciasRecurso : Nat := 5

/-! ## Arts. 129-131 — Revisão -/

/-- Source: Lei 145/1999 [anexo] art. 129 n.º 1 (vigor 1900-01-01). Decision on admission of revision within 15 days of
receiving the request; if admitted, the instructor must differ from the first. -/
def prazoAdmissaoRevisao : Nat := 15

def instrutorRevisaoValido (primeiro novo : Nat) : Bool := primeiro != novo

inductive RecursoRevisao | recursoNos117Seguintes | recursoNecessarioMAI | nenhum deriving DecidableEq, Repr

/-- Source: Lei 145/1999 [anexo] art. 129 n.º 2 (vigor 1900-01-01). Appeal from non-admission under arts. 117 ff.;
(n.º 3) from a comandante-geral decision, necessary appeal to the MAI. -/
def recursoDaDecisaoRevisao (admitida decididaPeloComandanteGeral : Bool) : RecursoRevisao :=
  if decididaPeloComandanteGeral then .recursoNecessarioMAI
  else if admitida then .nenhum else .recursoNos117Seguintes

/-- Source: Lei 145/1999 [anexo] art. 130 n.º 2 (vigor 1900-01-01). Revision is admitted at any time (n.º 1), but the
request must come within one year of the date the interested party could invoke the grounds. -/
def revisaoTempestiva (possibilidade pedido : Date) : Bool :=
  decide (pedido ≤ Law.Prazos.addMonths possibilidade 12)

/-- Source: Lei 145/1999 [anexo] art. 131 n.º 2 (vigor 1900-01-01). The requester answers the articles of the
accusation within 20 days (the revision runs by apenso, n.º 1). -/
def prazoRespostaRevisao : Nat := 20

/-- With the CC 279 c) end-of-month rule, a year counted from 29 February ends on 28 February. -/
theorem revisao_ano_bissexto :
    revisaoTempestiva ⟨2024, 2, 29⟩ ⟨2025, 2, 28⟩ = true ∧
    revisaoTempestiva ⟨2024, 2, 29⟩ ⟨2025, 3, 1⟩ = false := by decide

end Law.Acts.Lei_145_1999.P014
