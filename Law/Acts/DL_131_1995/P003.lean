import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 131/95 (Código do Registo Civil, anexo) — batch 003

## Formalized
Arts. 269 (notoriety certificate: content, validity, effect), 274-A (parental responsibilities at the registry: the
Ministério Público step and homologation), 278 n.º 4 (criminal record request), 286 (routes of challenge, periods),
287 to 290 (appeal to court: note of reasons, petition, forwarding, decision), 292 (appeal in marriage matters),
295 (coima for omitted birth or death declaration), 302 n.º 1 (consular records).

## Modelling choices
* Periods in days are counted on day numbers (`Date.toDays`), the day of the event excluded, without moving the end to
  a working day (the statute does not say whether these are procedural periods), except in the
  challenges of arts. 286 n.º 5, 288 n.º 1 and 292 n.º 3. The six months of art. 269 are
  counted with `Law.Prazos.addMonths`.
* Facts left to judgment ("acautelar os interesses dos filhos") are `Bool` inputs.
* Coimas are frames in cents.

## Readings
* Arts. 286 n.º 5, 288 n.º 1 and 292 n.º 3: by art. 228 the periods of the Code's processes run
  during the judicial holidays, Saturdays, Sundays and holidays, so nothing suspends them. The Code
  does not say what happens when the last day is one of these, so the end passes from a Sunday or a
  holiday (Código Civil, arts. 279 e) and 296). The petition is delivered at the conservatória
  (art. 288 n.º 1), so the judicial holidays do not move the end. Two other readings: it is an act
  in court, and they do; or art. 231 brings in the Código de Processo Civil here too, and an end on
  a Saturday also passes (art. 138 n.º 2 of that Code).
* Arts. 288 n.º 1 and 292 n.º 3: "15 dias" and "oito dias" are kept as that number of days. The
  other reading: they are two weeks and one week (Código Civil, art. 279 d)).
* Art. 288 n.º 1: "ou à notificação da decisão" is read as the alternative start of the 15 days when there was no note
  of reasons.
* Art. 292 n.º 3 sets 8 days for appeals in marriage matters, "nos termos dos artigos anteriores" notwithstanding; the
  specific period is read as prevailing over the 15 days of art. 288 n.º 1 (`prazo292_mais_curto_que_288`).
* Art. 295 n.º 4: "antes de instaurado o competente processo" is a Bool input (declaration given before proceedings).

## Findings
None.

## Left out
Art. 269 n.º 1 beyond the existence of the content items (a Bool). Art. 274-A n.ºs 1 and 2 (who files, how), n.º 3
beyond the condition on the agreement, n.º 6 (equivalence to judgments; no computable condition). Art. 278 n.ºs 1 to
3 and 5 (competence, evidence, internal consultation). Art. 286 n.º 3 (revoked), n.º 6. Art. 288 n.ºs 2 (only the
period) and 3. Art. 295 n.ºs 3 and 5 (competence, destination of the coimas). Art. 302 n.º 2 (reference to art. 56).
-/

namespace Law.Acts.DL_131_1995.P003

open Law Law.Date Law.Prazos

/-- `fim` is not later than `n` days after `inicio` (day numbers; the day of `inicio` is excluded). -/
def emDias (inicio fim : Date) (n : Nat) : Bool := decide (fim.toDays ≤ inicio.toDays + n)

/-- `entrega`, at the conservatória, is not later than the end of `n` days after `inicio`, passed
from a Sunday or a holiday to the next day that is neither.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def entregueEmDias (inicio entrega : Date) (n : Nat) : Bool :=
  decide (entrega.toDays ≤ roll (ccOpen calendario) (inicio.toDays + n))

/-! ## Art. 269 — notoriety certificate -/

/-- Source: DL 131/1995 [anexo] art. 269 n.º 1 (vigor 2007-09-29). The certificate is issued by the conservador and
must contain the identification of the interested party, the date of the authorizing order and the validity period. -/
def certificadoCompleto269 (porConservador identificacao dataDespacho prazoValidade : Bool) : Bool :=
  porConservador && identificacao && dataDespacho && prazoValidade

/-- Source: DL 131/1995 [anexo] art. 269 n.º 2 (vigor 2007-09-29). The certificate is valid for six months from the date
it is issued (last valid day). -/
def validadeCertificado269 (passagem : Date) : Date := addMonths passagem 6

/-- Source: DL 131/1995 [anexo] art. 269 n.º 2 (vigor 2007-09-29). The certificate is valid on `dia` when it is not
before the issue and not after the end of the six months. -/
def certificadoValido269 (passagem dia : Date) : Bool :=
  decide (passagem ≤ dia) && decide (dia ≤ validadeCertificado269 passagem)

/-- Source: DL 131/1995 [anexo] art. 269 n.º 3 (vigor 2007-09-29). The certificate replaces the birth certificate only
for the marriage for which it was issued. -/
def substituiCertidaoNascimento269 (casamentoEmVista casamentoEmQuestao : Nat) : Bool :=
  casamentoEmVista == casamentoEmQuestao

/-- The certificate is valid on the day it is issued (for any real calendar date). -/
theorem certificado269_valido_na_passagem (p : Date) (h : p.valid = true) :
    certificadoValido269 p p = true := by
  have hm : 1 ≤ p.m ∧ p.m ≤ 12 := by simp [Date.valid] at h; omega
  have hd : p.d ≤ daysInMonth p.y p.m := by simp [Date.valid] at h; omega
  have h1 : daysInMonth p.y p.m ≤ 31 := by unfold daysInMonth; split <;> (try split) <;> omega
  simp only [certificadoValido269, validadeCertificado269, addMonths, Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨Nat.le_refl _, ?_⟩
  show Date.key _ ≤ Date.key _
  unfold Date.key
  dsimp only
  omega

/-! ## Art. 274-A — parental responsibilities at the registry -/

/-- Source: DL 131/1995 [anexo] art. 274-A n.º 2 (vigor 2017-04-01). The request is signed by the parents themselves or
by their attorneys and comes with the agreement on parental responsibilities and on maintenance. -/
def requerimentoCompleto274A (assinadoPelosProgenitoresOuProcuradores acordoResponsabilidades acordoAlimentos : Bool) :
    Bool :=
  assinadoPelosProgenitoresOuProcuradores && acordoResponsabilidades && acordoAlimentos

/-- Source: DL 131/1995 [anexo] art. 274-A n.ºs 3 and 4 (vigor 2017-04-01). After the conservador's appraisal the file goes
to the Ministério Público only if the agreement safeguards the children's interests (otherwise the parents are invited
to change it; read as: the file does not go on until then). -/
def enviaAoMinisterioPublico274A (acordoAcautelaInteresses : Bool) : Bool := acordoAcautelaInteresses

/-- Source: DL 131/1995 [anexo] art. 274-A n.º 4 (vigor 2017-04-01). The Ministério Público pronounces within 30 days
(counted from the day the file is sent to it, which the text implies but does not say). -/
def parecerMP274AEmPrazo (envio parecer : Date) : Bool := emDias envio parecer 30

/-- Source: DL 131/1995 [anexo] art. 274-A n.º 5 (vigor 2017-04-01). Without opposition of the Ministério Público the file
returns to the conservador for homologation; with opposition it does not (what then happens is not said). -/
def remeteParaHomologacao274A (acordoAcautelaInteresses oposicaoMP : Bool) : Bool :=
  enviaAoMinisterioPublico274A acordoAcautelaInteresses && !oposicaoMP

/-! ## Art. 278 n.º 4 — name change -/

/-- Source: DL 131/1995 [anexo] art. 278 n.º 4 (vigor 2007-09-29). An applicant over 16 years old must request a criminal
record certificate (age in completed years). -/
def exigeRegistoCriminal278 (idade : Nat) : Bool := decide (16 < idade)

theorem registoCriminal278_so_apos_16 (i : Nat) :
    exigeRegistoCriminal278 i = true ↔ 17 ≤ i := by
  simp [exigeRegistoCriminal278]; omega

/-! ## Art. 286 — admissibility of challenge -/

/-- The decisions an interested party may challenge under art. 286. -/
inductive Decisao286
  | recusaDeRegisto      -- n.º 1: refusal to perform a registration as requested
  | artigo254            -- n.º 2: decisions under art. 254
  | artigo257            -- n.º 2: decisions under art. 257
  | artigo268            -- n.º 2: decisions under art. 268
  deriving DecidableEq, Repr

/-- The ways of challenging. -/
inductive Via286
  | recursoHierarquico   -- to the president of the IRN, I. P.
  | impugnacaoJudicial   -- to the court of the registry's area
  deriving DecidableEq, Repr

/-- Source: DL 131/1995 [anexo] art. 286 n.ºs 1 and 2 (vigor 2007-09-29). A refusal may be challenged by hierarchical
appeal or in court; decisions under arts. 254, 257 and 268 only in court. -/
def viaPermitida286 : Decisao286 → Via286 → Bool
  | .recusaDeRegisto, _ => true
  | _, .impugnacaoJudicial => true
  | _, .recursoHierarquico => false

/-- Source: DL 131/1995 [anexo] art. 286 n.º 4 (vigor 2007-09-29). The hierarchical appeal is decided within 90 days
(counted from the appeal, the text not saying from when). -/
def decisaoHierarquica286EmPrazo (recurso decisao : Date) : Bool := emDias recurso decisao 90

/-- Source: DL 131/1995 [anexo] art. 286 n.º 5 (vigor 2007-09-29). After a hierarchical appeal dismissed, a party who has
not yet gone to court may challenge the conservador's order in court within 10 days of notification of the decision. -/
def impugnacaoAposHierarquico286 (improcedente jaImpugnou : Bool) (notificacao impugnacao : Date) : Bool :=
  improcedente && !jaImpugnou && entregueEmDias notificacao impugnacao 10

/-- The ten days end on Sunday, 27 July 2025: the last day is Monday the 28th. -/
example : [⟨2025, 7, 28⟩, ⟨2025, 7, 29⟩].map
    (impugnacaoAposHierarquico286 true false ⟨2025, 7, 17⟩) = [true, false] := by decide +kernel

/-! ## Arts. 287 to 290 — appeal to court -/

/-- Source: DL 131/1995 [anexo] art. 287 (vigor 1900-01-01). If the interested party declares (orally or in writing) that
he wants to appeal, the conservador hands over a specified note of the reasons for refusal within two days. -/
def notaMotivosEmPrazo287 (declaraRecorrer : Bool) (declaracao entrega : Date) : Bool :=
  !declaraRecorrer || emDias declaracao entrega 2

/-- Source: DL 131/1995 [anexo] art. 288 n.º 1 (vigor 1900-01-01). The petition is filed within 15 days of the delivery
of the note of reasons or, when there is none, of the notification of the decision (`inicio`). -/
def peticaoRecurso288EmPrazo (inicio peticao : Date) : Bool := entregueEmDias inicio peticao 15

/-- The 15 days end on Sunday, 27 July 2025: the last day is Monday the 28th. -/
example : [⟨2025, 7, 28⟩, ⟨2025, 7, 29⟩].map (peticaoRecurso288EmPrazo ⟨2025, 7, 12⟩) =
    [true, false] := by decide +kernel

/-- Source: DL 131/1995 [anexo] art. 288 n.º 2 (vigor 1900-01-01). The conservador sustains or repairs the refusal by an
order within five days of the petition being filed and registered. -/
def despachoSustentacao288EmPrazo (autuacao despacho : Date) : Bool := emDias autuacao despacho 5

/-- Source: DL 131/1995 [anexo] art. 289 (vigor 1900-01-01). If the conservador sustained the refusal he orders within five
days (read: of the sustaining order) the whole file to be sent to court; if he repaired it there is nothing to send. -/
def remessaEmPrazo289 (sustentou : Bool) (despacho remessa : Date) : Bool :=
  !sustentou || emDias despacho remessa 5

/-- Source: DL 131/1995 [anexo] art. 290 (vigor 1900-01-01). On receipt in court the file goes to the Ministério Público for
an opinion regardless of any order, and the judgment is given within eight days of the file being submitted to the judge
("conclusão"). -/
def sentencaRecurso290EmPrazo (conclusao sentenca : Date) (comVistaMP : Bool) : Bool :=
  comVistaMP && emDias conclusao sentenca 8

/-! ## Art. 292 — appeal in marriage matters -/

/-- Source: DL 131/1995 [anexo] art. 292 n.ºs 1 and 2 (vigor 2007-09-29). Orders against the celebration, homologation or
transcription of the marriage, and orders refusing (or only partly granting) probative value to a foreign document, can
be challenged in court. -/
def impugnavel292 (contrarioACasamento recusaValorProbatorio valorProbatorioParcial : Bool) : Bool :=
  contrarioACasamento || recusaValorProbatorio || valorProbatorioParcial

/-- Source: DL 131/1995 [anexo] art. 292 n.º 3 (vigor 2007-09-29). The appeal is filed within eight days of the
notification of the order appealed. -/
def recurso292EmPrazo (notificacao recurso : Date) : Bool :=
  entregueEmDias notificacao recurso 8

/-- The eight days end on Sunday, 27 July 2025: the last day is Monday the 28th. -/
example : [⟨2025, 7, 28⟩, ⟨2025, 7, 29⟩].map (recurso292EmPrazo ⟨2025, 7, 19⟩) =
    [true, false] := by decide +kernel

/-- A petition within the eight days of art. 292 n.º 3 is also within the 15 days of art. 288 n.º 1; the two differ for a
petition filed on the 9th to 15th day. Art. 292 n.º 1 refers to the earlier articles, but n.º 3 is specific. -/
theorem prazo292_mais_curto_que_288 :
    ∃ n p : Date, peticaoRecurso288EmPrazo n p = true ∧ recurso292EmPrazo n p = false := by
  refine ⟨⟨2024, 3, 1⟩, ⟨2024, 3, 11⟩, ?_, ?_⟩ <;> decide +kernel

theorem prazo292_implica_288 (n p : Date) (h : recurso292EmPrazo n p = true) :
    peticaoRecurso288EmPrazo n p = true := by
  simp only [recurso292EmPrazo, peticaoRecurso288EmPrazo, entregueEmDias, decide_eq_true_eq] at *
  exact Nat.le_trans h (roll_mono _ (by omega))

/-- Art. 286 n.º 5 gives 10 days but "observando-se o disposto no n.º 1 do artigo 288", which gives 15. -/
theorem prazo286_5_mais_curto_que_288 :
    ∃ n p : Date, peticaoRecurso288EmPrazo n p = true ∧
      impugnacaoAposHierarquico286 true false n p = false := by
  refine ⟨⟨2024, 3, 1⟩, ⟨2024, 3, 13⟩, ?_, ?_⟩ <;> decide +kernel

/-! ## Art. 295 — omitted declaration of birth or death -/

/-- Source: DL 131/1995 [anexo] art. 295 n.ºs 1 and 2 (vigor 2007-09-29). Coima frame in cents: natural persons 50 to 150
euros, legal persons 150 to 400 euros. -/
def quadroCoima295 (pessoaColectiva : Bool) : Cents × Cents :=
  if pessoaColectiva then (15000, 40000) else (5000, 15000)

/-- Source: DL 131/1995 [anexo] art. 295 n.ºs 1, 2 and 4 (vigor 2007-09-29). The coima is punishable when the person was
obliged to declare, did not declare within the legal period, and did not declare voluntarily before proceedings were
begun. -/
def coimaPunivel295 (obrigado foraDoPrazo declaradoVoluntariamenteAntesDoProcesso : Bool) : Bool :=
  obrigado && foraDoPrazo && !declaradoVoluntariamenteAntesDoProcesso

/-- Source: DL 131/1995 [anexo] art. 295 n.ºs 1 and 2 (vigor 2007-09-29). A coima of `v` cents is within the frame. -/
def coimaDentroDoQuadro295 (pessoaColectiva : Bool) (v : Cents) : Bool :=
  decide ((quadroCoima295 pessoaColectiva).1 ≤ v) && decide (v ≤ (quadroCoima295 pessoaColectiva).2)

theorem coima295_colectiva_nunca_menor :
    (quadroCoima295 false).1 ≤ (quadroCoima295 true).1 ∧ (quadroCoima295 false).2 ≤ (quadroCoima295 true).2 := by
  decide

/-- A coima of 150 euros is valid for both kinds of person (the frames touch at that figure). -/
theorem coima295_150_para_ambos :
    coimaDentroDoQuadro295 false 15000 = true ∧ coimaDentroDoQuadro295 true 15000 = true := by decide

/-! ## Art. 302 n.º 1 — consular records -/

/-- Source: DL 131/1995 [anexo] art. 302 n.º 1 (vigor 1900-01-01). Records made abroad by Portuguese diplomatic and
consular agents up to and including 1 January 1968 are transcribed in the books of the Conservatória dos Registos
Centrais. -/
def transcricaoRegistosCentrais302 (lavradoPorAgenteNoEstrangeiro : Bool) (dataDoActo : Date) : Bool :=
  lavradoPorAgenteNoEstrangeiro && decide (dataDoActo ≤ ⟨1968, 1, 1⟩)

end Law.Acts.DL_131_1995.P003
