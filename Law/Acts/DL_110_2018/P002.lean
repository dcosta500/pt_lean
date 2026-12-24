import Law.Common
import Law.Prazos.Counting

/-!
# DL 110/2018 (Código da Propriedade Industrial, `anexo`), batch 002: procedure for nullity, annulment, renunciation,
# refusal grounds, licences and caducidade (designs and marks, logotipos)

## Formalized (articles of the CPI, ctx `anexo`)
204, 205 (designs: nullity/annulment procedure, renunciation); 229, 230, 232 (mark examination, proof of use in answer to
a provisional refusal, refusal grounds); 239 (conversion of an EU mark); 252, 258 (infringement action, licences);
262, 263, 264, 266, 269 (marks: nullity/annulment procedure, proof of use, renunciation, counterclaim, caducidade);
289, 298 (logotipos: refusal grounds, caducidade).

## Modelling choices and readings
* General rule, art. 27 (vigor 1900-01-01): «Os prazos estabelecidos no presente Código são
  contínuos.» It does not say whether the day of the event counts, nor what happens when the end
  falls on a closed day. Both are read as filled by the CPA, which applies to the special
  administrative procedures (DL 4/2015 [anexo] art. 2 n.ºs 1 and 5): the day of the event is not
  counted (art. 87 b)) and an end on a day on which the service is closed moves to the next working
  day (87 f)). Other reading: the Código Civil fills them (arts. 279 b) and e) and 296). The day of
  the event is not counted either, but an end on a Saturday does not move.
* So a period is not suspended on any day, and `transfere` moves its end for the acts before the
  INPI and for the INPI's own despachos: arts. 204, 205, 229, 230, 239, 262, 263, 264, 266 n.º 5,
  269 and 298.
* Art. 258 n.º 3 is a period to bring an action in court, not an act before the INPI. Its end moves
  by the Código Civil (DL 47344/1966 [anexo] art. 279 e), through art. 296): not a Sunday, a holiday
  or a day of the férias judiciais (`transfereJuizo`).
* The five years of arts. 230, 252, 263 and 298 (registration, use) are durations, not periods for
  an act: their end is not transferred and may be a Sunday or a holiday. The months of arts. 204
  n.ºs 8 and 9 and 262 n.ºs 8 and 9 are only given as numbers; they too are calendar months.
* Deadlines are dates. A deadline "de N meses" is `addMonths` (same day N months later, or the last
  day of the month when that day does not exist); the day of the notification is the starting point,
  which is a parameter. An extension "por mais um mês" runs from the last day of the original
  months, before any transfer, because it is still one period, whose end is transferred once
  (`fimComProrrogacao`). `exemplo_prorrogacao_encadeada` shows the two ways of counting (2 months +
  1 month, or 3 months) differ for a 31 December notification.
* The answer to the notification of arts. 205, 229 n.º 5 and 264, or a request to extend a period
  opened by a notification, does not count when it is earlier than the notification. Where the
  article only asks that something be done, what was done before still counts: by the applicant,
  before the notification (art. 239 n.º 3); by the holder of the earlier mark, before the
  notification (art. 263 n.º 4); by the defendant, before the invitation of the court (art. 266 n.ºs
  5 and 6). The article does not say whether that invitation is a notification; this module reads it
  as not being one.
* An extension must be requested before the deadline ends (art. 269 n.º 4 says "em devido tempo"; arts. 204 n.º 7,
  229 n.º 5 and 230 n.º 1 do not say it, and the same reading is applied to them).
* "Decorrido o prazo" (arts. 205 n.º 2-3, 264 n.º 2-3): the renunciation produces its effects only once the one-month
  period has ended; a late answer counts as no answer. While the period runs the renunciation is suspended.
* Judgments the text leaves open (similar or identical goods, risk of confusion, unfair competition, justo motivo, serious
  use) are `Bool`/`Relacao` inputs. Earlier rights are `EstadoAnterior` (registered, pending application, no effect):
  n.º 5 of art. 232 and n.º 5 of art. 289 let pending applications ground a refusal, "sob reserva do seu registo posterior".
* Art. 232 n.º 1 b), art. 289 n.º 1 b) and d): the qualifier "que possa induzir em erro ou confusão" is read with both
  the reproduction (for similar goods) and the imitation (`qualificada`). `qualificada_leituras_iff` gives the exact case
  where the reading "only imitation" differs.
* Art. 205 n.º 4-5: if the registration is declared null for no product, the text does not say what happens to the
  renunciation; it is read as producing its effects for every product (the request was not obstructed).
* Art. 263 n.º 2: "já tiver terminado o prazo de cinco anos" is read as: five years counted from the registration date
  (art. 268 n.º 5) have been completed (`≤`) on the application or priority date of the later mark.
* Art. 230 n.º 2: "o despacho proferido no prazo de um mês" is counted from the end of the holder's period (the text
  gives no starting point). Arts. 232 n.º 1 a) to d) and 289 n.º 1 a) to d) require the earlier mark or logo to be
  "registado por outrem" (`marcaDeOutrem`, `logoDeOutrem`); art. 289 n.º 1 i) says "já registado", so a pending
  application does not count there.
* Unspecified consequences (art. 239 n.º 2 if the requirements are not met in two months) are not invented.

## Findings
* `art266_n5_pedido_e_art262_n4`: depends on the reading. Art. 266 n.º 5 lets the court suspend
  the case, «a pedido do requerente» and after hearing the other parties, and invite the defendant
  to file at the INPI, «no prazo de 10 dias, um pedido de declaração de nulidade ou de anulação».
  Art. 262 n.º 4 has the INPI reject «desde logo» such a request «sempre que se encontre pendente
  no tribunal um pedido reconvencional […] deduzido em momento anterior, com o mesmo objeto e
  entre as mesmas partes». If a suspended counterclaim is still «pendente», the request filed on
  the court's invitation must be rejected and art. 266 n.º 5 has no effect; n.º 1 only protects a
  request filed before the counterclaim. If the invitation is a special rule, or a suspended
  counterclaim does not count as «pendente», the request is admitted and there is no conflict;
  art. 266 n.º 6 supports this, since it takes the counterclaim as withdrawn only when the request
  is not filed. Art. 204 n.º 4 has the same wording for designs.

## Left out
Arts. 204 n.º 10 / 262 n.º 10 (application of art. 18), 229 n.º 1 and n.º 9, 230 n.º 7, 269 n.º 1 and n.º 9
(competence, publication, notification formalities).
-/

namespace Law.Acts.DL_110_2018.P002

open Law
open Law.Prazos (Cal roll ccJuizoOpen pt)

/-! ## Shared helpers (no article is cited on these) -/

/-- Same day `k` months later, or the last day of that month if it has no such day. -/
def addMonths (d : Date) (k : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + k
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- Same day `k` years earlier, clamped to the end of the month (29 February). -/
def subYears (d : Date) (k : Nat) : Date :=
  let y := d.y - k
  ⟨y, d.m, min d.d (Date.daysInMonth y d.m)⟩

/-- Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). The end `fim` of a period for an act
before the INPI, moved to the next working day if the service is closed on it. -/
def transfere (C : Cal) (fim : Date) : Date := Date.ofDays (roll C.opn fim.toDays)

/-- Source: DL 47344/1966 [anexo] art. 279 e) (vigor 1900-01-01). The end `fim` of a period for an
act in court, moved past Sundays, holidays and férias judiciais. -/
def transfereJuizo (C : Cal) (fim : Date) : Date := Date.ofDays (roll (ccJuizoOpen C) fim.toDays)

/-- Source: DL 110/2018 [anexo] art. 27 (vigor 1900-01-01). Deadline of `base` consecutive months
from the notification, extended once by `ext` months when the extension was requested from the
notification to that deadline; the end is transferred. -/
def fimComProrrogacao (C : Cal) (notif : Date) (base ext : Nat) (pedido : Option Date) : Date :=
  let fim := addMonths notif base
  match pedido with
  | some p =>
    if notif ≤ p ∧ p ≤ transfere C fim then transfere C (addMonths fim ext) else transfere C fim
  | none => transfere C fim

/-- An act done on `quando` is in time if it is not after `fim`. -/
def noPrazo (quando fim : Date) : Bool := quando ≤ fim

/-- An answer given on `quando` to the notification of `notif` is in time if it is not before it nor
after `fim`. -/
def respostaNoPrazo (notif quando fim : Date) : Bool :=
  decide (notif ≤ quando) && noPrazo quando fim

/-- Kind of request against a registration. -/
inductive Pedido | nulidade | anulacao
  deriving DecidableEq, Repr

/-- Relation between two goods/services or activities. -/
inductive Relacao | identicos | afins | diferentes
  deriving DecidableEq, Repr

/-- State of an earlier right invoked as a ground of refusal. -/
inductive EstadoAnterior | registado | pedidoPendente | semEfeito
  deriving DecidableEq, Repr

/-- An earlier right counts if registered or still an application (which is "sob reserva do seu registo posterior"). -/
def anteriorConta (e : EstadoAnterior) : Bool := e != .semEfeito

/-- Kind of earlier mark. -/
inductive TipoMarca | nacional | uniaoEuropeia | internacional
  deriving DecidableEq, Repr

/-- Where the "uso sério" of an earlier mark is measured: arts. 267 n.os 1 a 3 for national and international
marks, the EU legislation for EU marks. -/
inductive CriterioUso | art267 | legislacaoUE
  deriving DecidableEq, Repr

/-- Products (numbered) of an earlier mark for which use or a justo motivo is proved. -/
def produtosProvados (registados : List Nat) (usoSerio justoMotivo : Nat → Bool) : List Nat :=
  registados.filter (fun p => usoSerio p || justoMotivo p)

/-- "Reproduction for similar goods, or imitation for identical or similar goods, which may cause confusion": reading in
which the qualifier covers both. -/
def qualificada (repro imit : Bool) (rel : Relacao) (q : Bool) : Bool :=
  ((repro && rel == .afins) || (imit && (rel == .identicos || rel == .afins))) && q

/-- The other reading: the qualifier only covers the imitation. -/
def qualificadaSoImitacao (repro imit : Bool) (rel : Relacao) (q : Bool) : Bool :=
  (repro && rel == .afins) || (imit && (rel == .identicos || rel == .afins) && q)

/-- The two readings of the qualifier differ exactly when there is a reproduction for similar goods without the risk
of confusion and no imitation that is itself qualified. -/
theorem qualificada_leituras_iff (repro imit : Bool) (rel : Relacao) (q : Bool) :
    qualificada repro imit rel q ≠ qualificadaSoImitacao repro imit rel q ↔
      (repro = true ∧ rel = .afins ∧ q = false ∧ ¬(imit = true ∧ q = true)) := by
  cases repro <;> cases imit <;> cases rel <;> cases q <;> simp [qualificada, qualificadaSoImitacao]

/-- Counting "2 months, then 1 more" from the end of the first deadline differs from counting 3
months from the notification: for a notification on 31 December the first gives 28 March, a Saturday
that moves to Monday 30 March, and the second 31 March, a Tuesday. -/
theorem exemplo_prorrogacao_encadeada :
    fimComProrrogacao pt ⟨2025, 12, 31⟩ 2 1 (some ⟨2026, 2, 1⟩) = ⟨2026, 3, 30⟩ ∧
      transfere pt (addMonths ⟨2025, 12, 31⟩ 3) = ⟨2026, 3, 31⟩ := by
  decide +kernel

/-! ## Arts. 204 and 262: nullity and annulment procedure -/

/-- Source: DL 110/2018 [anexo] art. 204 n.º 1 (vigor 1900-01-01). The request to the INPI must be a written
requerimento, in Portuguese, stating its grounds. -/
def art204_n1_requerimentoValido (requerimento emPortugues comFundamentos : Bool) : Bool :=
  requerimento && emPortugues && comFundamentos

/-- Source: DL 110/2018 [anexo] art. 204 n.º 2 (vigor 1900-01-01). Standing (respectively for nullity, art. 34 n.º 3, and
annulment, art. 34 n.º 4): any person or representative association with judicial capacity (a), or the holder of one of
the rights of art. 192 n.º 4 (b). -/
def art204_n2_legitimidade (p : Pedido) (capacidadeJudiciaria titularDireitoArt192n4 : Bool) : Bool :=
  match p with
  | .nulidade => capacidadeJudiciaria
  | .anulacao => titularDireitoArt192n4

/-- Source: DL 110/2018 [anexo] art. 204 n.º 3 (vigor 1900-01-01). Inadmissible if a request with the same object and cause
between the same parties has already had a final decision on the merits (administrative or judicial). -/
def art204_n3_inadmissivel (mesmoObjeto mesmaCausa mesmasPartes decisaoMeritoDefinitiva : Bool) : Bool :=
  mesmoObjeto && mesmaCausa && mesmasPartes && decisaoMeritoDefinitiva

/-- Source: DL 110/2018 [anexo] art. 204 n.º 4 (vigor 1900-01-01). The INPI rejects at once if an earlier counterclaim with
the same object between the same parties is pending in court. -/
def art204_n4_indeferidoDeImediato (reconvencaoPendente anteriorAoPedido mesmoObjeto mesmasPartes : Bool) : Bool :=
  reconvencaoPendente && anteriorAoPedido && mesmoObjeto && mesmasPartes

/-- Source: DL 110/2018 [anexo] art. 204 n.º 5 (vigor 1900-01-01). Besides arts. 32 and 33, the grounds are those of art.
202 and of the previous article (203). -/
def art204_n5_fundamentoAdmitido (artigo32 artigo33 artigo202 artigo203 : Bool) : Bool :=
  artigo32 || artigo33 || artigo202 || artigo203

/-- Source: DL 110/2018 [anexo] art. 204 n.º 6-7 and art. 27 (vigor 1900-01-01). The holder
answers within two months of the notification; on request (before the end) the deadline is extended
once by one month. -/
def art204n6FimPrazoResposta (C : Cal) (notif : Date) (pedidoProrrogacao : Option Date) : Date :=
  fimComProrrogacao C notif 2 1 pedidoProrrogacao

/-- Source: DL 110/2018 [anexo] art. 204 n.º 8 (vigor 1900-01-01). Ex officio or on a party's request, each party may
be given a non-extendable period of two months for statements (months, `none` if not granted). -/
def art204_n8_prazoExposicoes (concedido : Bool) : Option Nat := if concedido then some 2 else none

/-- Source: DL 110/2018 [anexo] art. 204 n.º 9 (vigor 1900-01-01). Only when the n.º 8 statements were granted: one more
non-extendable month for additional statements. -/
def art204_n9_prazoExposicoesAdicionais (concedidoNoN8 : Bool) : Option Nat :=
  if concedidoNoN8 then some 1 else none

/-- Source: DL 110/2018 [anexo] art. 262 n.º 1 (vigor 1900-01-01). Written requerimento, in Portuguese, with grounds. -/
def art262_n1_requerimentoValido (requerimento emPortugues comFundamentos : Bool) : Bool :=
  requerimento && emPortugues && comFundamentos

/-- Source: DL 110/2018 [anexo] art. 262 n.º 2 (vigor 1900-01-01). Standing for nullity (any person or association with
judicial capacity) and annulment (holder of a right of arts. 232 to 235). -/
def art262_n2_legitimidade (p : Pedido) (capacidadeJudiciaria titularDireitoArt232a235 : Bool) : Bool :=
  match p with
  | .nulidade => capacidadeJudiciaria
  | .anulacao => titularDireitoArt232a235

/-- Source: DL 110/2018 [anexo] art. 262 n.º 3 (vigor 1900-01-01). Inadmissible after a final merits decision between the
same parties on the same object and cause. -/
def art262_n3_inadmissivel (mesmoObjeto mesmaCausa mesmasPartes decisaoMeritoDefinitiva : Bool) : Bool :=
  mesmoObjeto && mesmaCausa && mesmasPartes && decisaoMeritoDefinitiva

/-- Source: DL 110/2018 [anexo] art. 262 n.º 4 (vigor 1900-01-01). The INPI rejects at once if an earlier counterclaim with
the same object between the same parties is pending in court. -/
def art262_n4_indeferidoDeImediato (reconvencaoPendente anteriorAoPedido mesmoObjeto mesmasPartes : Bool) : Bool :=
  reconvencaoPendente && anteriorAoPedido && mesmoObjeto && mesmasPartes

/-- Source: DL 110/2018 [anexo] art. 262 n.º 5 (vigor 1900-01-01). Besides arts. 32 and 33, the grounds of arts. 259 and 260. -/
def art262_n5_fundamentoAdmitido (artigo32 artigo33 artigo259 artigo260 : Bool) : Bool :=
  artigo32 || artigo33 || artigo259 || artigo260

/-- Source: DL 110/2018 [anexo] art. 262 n.º 6-7 and art. 27 (vigor 1900-01-01). Two months to
answer, extendable once by one month. -/
def art262n6FimPrazoResposta (C : Cal) (notif : Date) (pedidoProrrogacao : Option Date) : Date :=
  fimComProrrogacao C notif 2 1 pedidoProrrogacao

/-- Source: DL 110/2018 [anexo] art. 262 n.º 8 (vigor 1900-01-01). Statements: two non-extendable months for each party. -/
def art262_n8_prazoExposicoes (concedido : Bool) : Option Nat := if concedido then some 2 else none

/-- Source: DL 110/2018 [anexo] art. 262 n.º 9 (vigor 1900-01-01). Additional statements: one non-extendable month. -/
def art262_n9_prazoExposicoesAdicionais (concedidoNoN8 : Bool) : Option Nat :=
  if concedidoNoN8 then some 1 else none

/-! ## Arts. 205 and 264: renunciation during the nullity or annulment procedure -/

/-- The nullity/annulment applicant's answer to the notification on a renunciation. -/
inductive RespostaRequerente | encerrar | continuar
  deriving DecidableEq, Repr

/-- Result of a renunciation filed during the procedure. -/
inductive DesfechoRenuncia
  | suspensa              -- decision on the renunciation suspended, one-month period running
  | efetivaPedidoRetirado -- renunciation takes effect, the request is deemed withdrawn
  | decideSePeloArtigoSeguinte -- the procedure continues and is decided under art. 206 (205) / 265 (264)
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 27 (vigor 1900-01-01). Shared mechanism of the one-month answer
of arts. 205 and 264 (the period is `improrrogável`).

«notificado para, no prazo improrrogável de um mês, indicar se pretende continuar o processo» has
two readings. Here the answer is to the notification: one given before it does not count, and the
request is withdrawn if no other follows. In the other, an applicant who has already said that it
wants to continue does not have to repeat it. -/
def desfechoRenuncia (C : Cal) (notif hoje : Date)
    (resposta : Option (RespostaRequerente × Date)) : DesfechoRenuncia :=
  let fim := transfere C (addMonths notif 1)
  if hoje ≤ fim then .suspensa
  else
    match resposta with
    | some (.continuar, d) =>
      if respostaNoPrazo notif d fim then .decideSePeloArtigoSeguinte else .efetivaPedidoRetirado
    | _ => .efetivaPedidoRetirado

/-- Source: DL 110/2018 [anexo] art. 205 n.º 1-3 and art. 27 (vigor 1900-01-01). The holder's
renunciation suspends the decision; the applicant has one non-extendable month to say if it wants to
continue; after it, no answer or an answer to close the procedure gives effect to the renunciation
and the request is withdrawn; an answer to continue sends the case to the decision of the next
article. -/
def art205n1Desfecho (C : Cal) (notif hoje : Date)
    (resposta : Option (RespostaRequerente × Date)) : DesfechoRenuncia :=
  desfechoRenuncia C notif hoje resposta

/-- Source: DL 110/2018 [anexo] art. 205 n.º 4-5 (vigor 1900-01-01). After the decision: the renunciation has effect for a
product only if the registration was not declared null or annulled for it (for all products: no effect, n.º 4; for
some: effect on the others, n.º 5; for none: read as effect on all). -/
def art205_n4_renunciaProduz (declaradoNulo : Nat → Bool) (produtos : List Nat) : List Nat :=
  produtos.filter (fun p => !declaradoNulo p)

/-- Source: DL 110/2018 [anexo] art. 264 n.º 1-3 and art. 27 (vigor 1900-01-01). Same mechanism for
mark registrations: one non-extendable month to say if the applicant continues; otherwise the
renunciation takes effect and the request is withdrawn; if it continues, the decision follows the
next article. -/
def art264n1Desfecho (C : Cal) (notif hoje : Date)
    (resposta : Option (RespostaRequerente × Date)) : DesfechoRenuncia :=
  desfechoRenuncia C notif hoje resposta

/-- Source: DL 110/2018 [anexo] art. 264 n.º 4-5 (vigor 1900-01-01). Effect of the renunciation after the decision,
product by product: only on those the registration was not declared null or annulled for. -/
def art264_n4_renunciaProduz (declaradoNulo : Nat → Bool) (produtos : List Nat) : List Nat :=
  produtos.filter (fun p => !declaradoNulo p)

/-- When the registration is declared null for every product, the renunciation produces effects for none (n.º 4); the
rule for some products (n.º 5) already says so, so n.º 4 is its special case. -/
theorem art205_n4_caso_especial_do_n5 (declaradoNulo : Nat → Bool) (produtos : List Nat)
    (h : ∀ p ∈ produtos, declaradoNulo p = true) : art205_n4_renunciaProduz declaradoNulo produtos = [] := by
  unfold art205_n4_renunciaProduz
  apply List.filter_eq_nil_iff.mpr
  intro p hp
  simp [h p hp]

/-- While the one-month period runs nothing is decided, whatever the applicant answered. -/
theorem desfecho_suspensa_no_prazo (C : Cal) (notif hoje : Date)
    (r : Option (RespostaRequerente × Date)) (h : hoje ≤ transfere C (addMonths notif 1)) :
    art205n1Desfecho C notif hoje r = .suspensa := by
  simp [art205n1Desfecho, desfechoRenuncia, h]

/-- A late answer to continue is the same as no answer: the renunciation takes effect. -/
theorem resposta_tardia_equivale_a_silencio (C : Cal) (notif hoje d : Date)
    (hh : ¬ hoje ≤ transfere C (addMonths notif 1)) (hd : ¬ d ≤ transfere C (addMonths notif 1)) :
    art205n1Desfecho C notif hoje (some (.continuar, d)) =
      art205n1Desfecho C notif hoje none := by
  simp [art205n1Desfecho, desfechoRenuncia, hh, respostaNoPrazo, noPrazo, hd]

/-! ## Art. 229: examination of a mark application -/

/-- Outcome of the examination. -/
inductive DecisaoExame | concedido | recusadoDefinitivo | recusadoProvisorio
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 229 n.º 2-4 (vigor 1900-01-01). Registration is granted if no ground of refusal was
detected and any complaint or third-party observation was not upheld (n.º 2); it is refused at once if one was upheld
(n.º 3); it is provisionally refused if the examination found a ground and none was upheld (n.º 4). -/
def art229_n2_decisaoExame (fundamentoDetetado reclamacaoProcedente : Bool) : DecisaoExame :=
  if reclamacaoProcedente then .recusadoDefinitivo
  else if fundamentoDetetado then .recusadoProvisorio
  else .concedido

/-- The conditions of n.os 2, 3 and 4 are exclusive and exhaustive: exactly one applies. -/
theorem art229_condicoes_particao (fundamentoDetetado reclamacaoProcedente : Bool) :
    (art229_n2_decisaoExame fundamentoDetetado reclamacaoProcedente = .concedido ↔
        (fundamentoDetetado = false ∧ reclamacaoProcedente = false)) ∧
    (art229_n2_decisaoExame fundamentoDetetado reclamacaoProcedente = .recusadoDefinitivo ↔
        reclamacaoProcedente = true) ∧
    (art229_n2_decisaoExame fundamentoDetetado reclamacaoProcedente = .recusadoProvisorio ↔
        (fundamentoDetetado = true ∧ reclamacaoProcedente = false)) := by
  cases fundamentoDetetado <;> cases reclamacaoProcedente <;> simp [art229_n2_decisaoExame]

/-- Source: DL 110/2018 [anexo] art. 229 n.º 5 and art. 27 (vigor 1900-01-01). The applicant answers
a provisional refusal within one month, extendable once by the same period on request; if it does
not and the objections remain, the refusal becomes definitive. -/
def art229n5FimPrazoResposta (C : Cal) (notif : Date) (pedidoProrrogacao : Option Date) : Date :=
  fimComProrrogacao C notif 1 1 pedidoProrrogacao

/-- Source: DL 110/2018 [anexo] art. 229 n.º 5 and art. 27 (vigor 1900-01-01). The refusal becomes
definitive when the applicant did not answer in time and the objections remain. -/
def art229n5RecusaTornaSeDefinitiva (C : Cal) (notif : Date) (pedidoProrrogacao : Option Date)
    (resposta : Option Date) (objecoesMantidas : Bool) : Bool :=
  let fim := art229n5FimPrazoResposta C notif pedidoProrrogacao
  let emTempo := match resposta with | some d => respostaNoPrazo notif d fim | none => false
  !emTempo && objecoesMantidas

/-- What follows the applicant's answer. -/
inductive SeguimentoResposta
  | notificaTitularDaMarcaInvocada       -- art. 230 procedure
  | despachoAte (limite : Date)          -- decision at the latest on this date
  | despachoDefinitivo
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 229 n.º 6-8 and art. 27 (vigor 1900-01-01). If the answer leads
to notifying the holder of the invoked mark (art. 230 n.º 1), the procedure of art. 230 follows (n.º
6); if the refusal is unfounded or the objections cured, the decision is within one month of the
answer (n.º 7); if the assessment does not change, a definitive despacho (n.º 8). -/
def art229n6Seguimento (C : Cal) (haLugarAoArt230 recusaSemFundamentoOuSanada : Bool)
    (resposta : Date) : SeguimentoResposta :=
  if haLugarAoArt230 then .notificaTitularDaMarcaInvocada
  else if recusaSemFundamentoOuSanada then .despachoAte (transfere C (addMonths resposta 1))
  else .despachoDefinitivo

/-! ## Art. 230: lack of serious use invoked in the answer to a provisional refusal -/

/-- Reference date for the five years: the application date or, if claimed, the priority date. -/
def dataReferencia (pedido : Date) (prioridade : Option Date) : Date := prioridade.getD pedido

/-- Source: DL 110/2018 [anexo] art. 230 n.º 1 (vigor 1900-01-01). The applicant may ask that the holder of the earlier mark
that grounds the provisional refusal prove serious use, when that mark was registered at least five years before the
reference date; the applicable period is the five consecutive years before it. -/
def art230_n1_pode (recusaFundadaNaMarca : Bool) (registoAnterior pedido : Date) (prioridade : Option Date) : Bool :=
  recusaFundadaNaMarca && addMonths registoAnterior 60 ≤ dataReferencia pedido prioridade

/-- Source: DL 110/2018 [anexo] art. 230 n.º 1 (vigor 1900-01-01). The five consecutive years before the reference date. -/
def art230_n1_periodoDeUso (pedido : Date) (prioridade : Option Date) : Date × Date :=
  (subYears (dataReferencia pedido prioridade) 5, dataReferencia pedido prioridade)

/-- Source: DL 110/2018 [anexo] art. 230 n.º 1 and art. 27 (vigor 1900-01-01). The holder has one
month, extendable by one more, to present the evidence. -/
def art230n1FimPrazoProva (C : Cal) (notif : Date) (pedidoProrrogacao : Option Date) : Date :=
  fimComProrrogacao C notif 1 1 pedidoProrrogacao

/-- Source: DL 110/2018 [anexo] art. 230 n.º 2-3 (vigor 1900-01-01). The products of the earlier mark considered in the
appreciation of the refusal are those for which serious use or a justo motivo was shown; if there are none, the
objections are cured (n.º 2) and the decision follows within a month. -/
def art230_n3_produtosConsiderados (registados : List Nat) (usoSerio justoMotivo : Nat → Bool) : List Nat :=
  produtosProvados registados usoSerio justoMotivo

/-- Source: DL 110/2018 [anexo] art. 230 n.º 2 (vigor 1900-01-01). After the notification and its period, if the holder
proved neither serious use nor justo motivo, the objections are cured and the decision is within one month. -/
def art230_n2_objecoesSanadas (registados : List Nat) (usoSerio justoMotivo : Nat → Bool) : Bool :=
  (produtosProvados registados usoSerio justoMotivo).isEmpty

/-- The cure of n.º 2 (no proof) is the case in which no product is left for the appreciation of n.º 3. -/
theorem art230_n2_iff_nenhum_produto (registados : List Nat) (u j : Nat → Bool) :
    art230_n2_objecoesSanadas registados u j = true ↔ art230_n3_produtosConsiderados registados u j = [] := by
  simp [art230_n2_objecoesSanadas, art230_n3_produtosConsiderados]

/-- Source: DL 110/2018 [anexo] art. 230 n.º 2 and art. 27 (vigor 1900-01-01). Latest date of the
despacho after the objections are cured: one month. -/
def art230n2LimiteDespacho (C : Cal) (fimPrazo : Date) : Date :=
  transfere C (addMonths fimPrazo 1)

/-- Source: DL 110/2018 [anexo] art. 230 n.º 4 (vigor 1900-01-01). If proof was given and the assessment is unchanged, the
provisional refusal gets a definitive despacho. -/
def art230_n4_despachoDefinitivo (provaApresentada avaliacaoAlterada : Bool) : Bool :=
  provaApresentada && !avaliacaoAlterada

/-- Source: DL 110/2018 [anexo] art. 230 n.º 5 (vigor 1900-01-01). The article applies to EU marks too, with serious use
determined under the EU legislation. -/
def art230_n5_criterioDeUso (t : TipoMarca) : CriterioUso :=
  match t with
  | .uniaoEuropeia => .legislacaoUE
  | _ => .art267

/-- Source: DL 110/2018 [anexo] art. 230 n.º 6 (vigor 1900-01-01). The procedure does not assess caducidade of the invoked
mark; that is assessed only if the art. 269 procedure is started. -/
def art230_n6_caducidadeApreciada (procedimentoArt269 : Bool) : Bool := procedimentoArt269

/-! ## Art. 232: other grounds of refusal of a mark -/

/-- Facts for art. 232 (on goods and services of the application). -/
structure Fatos232 where
  marcaAnterior : EstadoAnterior
  marcaDeOutrem : Bool      -- "registada por outrem": the earlier mark belongs to someone other than the applicant
  reproduzMarca : Bool
  imitaMarca : Bool
  relProdutosMarca : Relacao
  logoAnterior : EstadoAnterior
  logoDeOutrem : Bool       -- "registado por outrem"
  reproduzLogo : Bool
  imitaLogo : Bool
  relAtividadeLogo : Relacao
  confusaoMarca : Bool
  associacaoMarca : Bool
  confusaoLogo : Bool
  doigReproduzOuImita : Bool
  doigMerecProtecao : Bool
  doigEstado : EstadoAnterior
  doigPedidoEm : Date
  pedidoMarcaEm : Date                -- application date of the mark
  prioridadeReivindicada : Option Date -- claimed priority date, if any
  infracaoOutrosDireitosPI : Bool
  empregaNomeOuRetrato : Bool
  falecido : Bool
  autorizacaoPessoa : Bool
  autorizacaoHerdeirosOuParentesAte4Grau : Bool
  desrespeitoOuDesprestigio : Bool
  concorrenciaDesleal : Bool
  deriving Repr

/-- Source: DL 110/2018 [anexo] art. 232 n.º 1 a) (vigor 1900-01-01). Reproduction of an earlier mark of another for
identical goods or services. -/
def art232_n1_a (f : Fatos232) : Bool :=
  anteriorConta f.marcaAnterior && f.marcaDeOutrem && f.reproduzMarca && f.relProdutosMarca == .identicos

/-- Source: DL 110/2018 [anexo] art. 232 n.º 1 b) (vigor 1900-01-01). Reproduction for similar goods, or imitation for identical
or similar goods, that may cause error or confusion or involves a risk of association. -/
def art232_n1_b (f : Fatos232) : Bool :=
  anteriorConta f.marcaAnterior && f.marcaDeOutrem &&
    qualificada f.reproduzMarca f.imitaMarca f.relProdutosMarca (f.confusaoMarca || f.associacaoMarca)

/-- Source: DL 110/2018 [anexo] art. 232 n.º 1 c) (vigor 1900-01-01). Reproduction of an earlier logo for an entity whose
activity is identical to the goods or services of the mark. -/
def art232_n1_c (f : Fatos232) : Bool :=
  anteriorConta f.logoAnterior && f.logoDeOutrem && f.reproduzLogo && f.relAtividadeLogo == .identicos

/-- Source: DL 110/2018 [anexo] art. 232 n.º 1 d) (vigor 1900-01-01). Reproduction of a logo for a similar activity, or imitation
for an identical or similar one, if it may mislead or confuse the consumer. -/
def art232_n1_d (f : Fatos232) : Bool :=
  anteriorConta f.logoAnterior && f.logoDeOutrem &&
    qualificada f.reproduzLogo f.imitaLogo f.relAtividadeLogo f.confusaoLogo

/-- Source: DL 110/2018 [anexo] art. 232 n.º 1 e) (vigor 1900-01-01). Reproduction or imitation of a protected denomination of
origin or geographical indication whose application was filed before the application date (or priority date). -/
def art232_n1_e (f : Fatos232) : Bool :=
  f.doigReproduzOuImita && f.doigMerecProtecao && anteriorConta f.doigEstado &&
    f.doigPedidoEm < dataReferencia f.pedidoMarcaEm f.prioridadeReivindicada

/-- Source: DL 110/2018 [anexo] art. 232 n.º 1 f) (vigor 1900-01-01). Infringement of other industrial property rights. -/
def art232_n1_f (f : Fatos232) : Bool := f.infracaoOutrosDireitosPI

/-- Source: DL 110/2018 [anexo] art. 232 n.º 1 g) (vigor 1900-01-01). Use of names, portraits or expressions without the
authorisation of the person (or, if deceased, of heirs or relatives up to the 4th degree), or, even with it, if it
disrespects or discredits them. -/
def art232_n1_g (f : Fatos232) : Bool :=
  let autorizado := if f.falecido then f.autorizacaoHerdeirosOuParentesAte4Grau else f.autorizacaoPessoa
  f.empregaNomeOuRetrato && (!autorizado || f.desrespeitoOuDesprestigio)

/-- Source: DL 110/2018 [anexo] art. 232 n.º 1 h) (vigor 1900-01-01). Recognition that the applicant intends unfair competition,
or that it is possible whatever the intention. -/
def art232_n1_h (f : Fatos232) : Bool := f.concorrenciaDesleal

/-- Source: DL 110/2018 [anexo] art. 232 n.º 1 (vigor 1900-01-01). Some ground of n.º 1 a) to h) exists. -/
def art232_n1 (f : Fatos232) : Bool :=
  art232_n1_a f || art232_n1_b f || art232_n1_c f || art232_n1_d f || art232_n1_e f || art232_n1_f f ||
    art232_n1_g f || art232_n1_h f

/-- Source: DL 110/2018 [anexo] art. 232 n.º 2 (vigor 1900-01-01). Grounds that count only if invoked by an interested party:
firm or company name of another likely to confuse (a), copyright infringement (b), infringement of art. 212 (c). -/
def art232_n2 (invocadoPorInteressado firmaDeOutremSuscetivelConfundir infracaoDireitoAutor infracaoArt212 : Bool) : Bool :=
  invocadoPorInteressado && (firmaDeOutremSuscetivelConfundir || infracaoDireitoAutor || infracaoArt212)

/-- Source: DL 110/2018 [anexo] art. 232 n.º 3 (vigor 1900-01-01). In the case of n.º 2 c), the transfer of the registration
(total or partial) may be granted instead of a refusal if the holder asked for it. -/
def art232_n3_transmissaoEmVezDeRecusa (infracaoArt212 titularPediuTransmissao : Bool) : Bool :=
  infracaoArt212 && titularPediuTransmissao

/-- Source: DL 110/2018 [anexo] art. 232 n.º 4 (vigor 1900-01-01). "Marca anteriormente registada" is any national, EU or
international registration that has effect in Portugal. -/
def art232_n4_marcaAnteriorRegistada (t : TipoMarca) (produzEfeitosEmPortugal : Bool) : Bool :=
  match t with
  | .nacional | .uniaoEuropeia | .internacional => produzEfeitosEmPortugal

/-- Source: DL 110/2018 [anexo] art. 232 n.º 5 (vigor 1900-01-01). Grounds a) to d) also cover applications, subject to their
later registration: the refusal is final only once the earlier right is registered. -/
def art232_n5_recusaDefinitiva (e : EstadoAnterior) : Bool := e == .registado

/-- A pending application is enough to start the ground of n.º 1 a) but not for a final refusal. -/
theorem art232_pedido_pendente_so_provisorio (f : Fatos232)
    (hp : f.marcaAnterior = .pedidoPendente) : art232_n5_recusaDefinitiva f.marcaAnterior = false := by
  simp [art232_n5_recusaDefinitiva, hp]

/-! ## Art. 239: transformation of an EU mark -/

/-- Situation of the EU mark. -/
inductive EstadoMUE | recusado | retirado | consideradoRetirado | registoSemEfeitos | emVigor
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 239 n.º 1 (vigor 1900-01-01). The applicant or holder may ask to transform the EU
application or registration into a national application when the application was refused, withdrawn or deemed
withdrawn, or the registration ceases to have effect. -/
def art239_n1_podeRequererTransformacao (e : EstadoMUE) : Bool := e != .emVigor

/-- Source: DL 110/2018 [anexo] art. 239 n.º 2 (vigor 1900-01-01). After deciding admissibility, the INPI notifies the
applicant to complete, within two months of the notification, the form in Portuguese, the representation, the address
(if art. 10 n.º 1 b) applies) and the fee. -/
def art239_n2_requisitosCumpridos (formularioPT representacao moradaOuContacto taxaPaga moradaExigida : Bool) : Bool :=
  formularioPT && representacao && (moradaOuContacto || !moradaExigida) && taxaPaga

/-- Source: DL 110/2018 [anexo] art. 239 n.º 2 and art. 27 (vigor 1900-01-01). Two months from the
notification. -/
def art239n2FimPrazo (C : Cal) (notif : Date) : Date := transfere C (addMonths notif 2)

/-- Source: DL 110/2018 [anexo] art. 239 n.ºs 2 and 3 and art. 27 (vigor 1900-01-01). A national
process number is assigned once the requirements were fulfilled in time and the request was found
admissible.

n.º 3 only asks for «Cumpridos os requisitos», so one fulfilled before the notification counts. In
the other reading only what is done in the two months «a contar dessa notificação» counts. -/
def art239n3AtribuiNumeroDeProcesso (C : Cal) (admissivel requisitosCumpridos : Bool)
    (notif dataCumprimento : Date) : Bool :=
  admissivel && requisitosCumpridos && noPrazo dataCumprimento (art239n2FimPrazo C notif)

/-- Source: DL 110/2018 [anexo] art. 239 n.º 4 (vigor 1900-01-01). Seniority claimed for an EU mark ends when it is later
found that the national or international registration it was based on was extinguished or renounced, provided the
extinction could have happened or been declared when the mark was extinguished or renounced. -/
def art239_n4_antiguidadeCessa (baseExtintaOuRenunciada extincaoPodiaOcorrerNaData : Bool) : Bool :=
  baseExtintaOuRenunciada && extincaoPodiaOcorrerNaData

/-! ## Art. 252: infringement action -/

/-- Source: DL 110/2018 [anexo] art. 252 n.º 1 (vigor 1900-01-01). The holder can prevent use of a sign only if, when the
action is brought, the right is not liable to lapse under art. 268 n.º 1. -/
def art252_n1_podeImpedir (suscetivelDeCaducidadeNaDataDaAcao : Bool) : Bool := !suscetivelDeCaducidadeNaDataDaAcao

/-- Source: DL 110/2018 [anexo] art. 252 n.º 2 (vigor 1900-01-01). If the registration had completed five years on the date of
the action, the alleged infringer may ask in the defence that the holder prove serious use or a justo motivo. -/
def art252_n2_podeExigirProva (registo dataAcao : Date) (requeridoNaContestacao : Bool) : Bool :=
  addMonths registo 60 ≤ dataAcao && requeridoNaContestacao

/-- Source: DL 110/2018 [anexo] art. 252 n.º 2 (vigor 1900-01-01). The holder satisfies the requirement when proof was not
demanded, or serious use or justo motivo is shown. -/
def art252_n2_titularSatisfaz (provaExigida usoSerio justoMotivo : Bool) : Bool :=
  !provaExigida || usoSerio || justoMotivo

/-- Source: DL 110/2018 [anexo] art. 252 n.º 3 (vigor 1900-01-01). The holder cannot prevent use of a later mark registered in
Portugal (or an EU mark) that can no longer be declared null or annulled under the provisions cited. -/
def art252_n3_naoPodeImpedirMarcaPosterior (posteriorRegistada posteriorInatacavel : Bool) : Bool :=
  posteriorRegistada && posteriorInatacavel

/-- Source: DL 110/2018 [anexo] art. 252 n.º 4 (vigor 1900-01-01). In the cases of n.º 3, the holder of the later mark cannot
oppose the use of the earlier mark either. -/
def art252_n4_posteriorNaoPodeOporSe (posteriorRegistada posteriorInatacavel : Bool) : Bool :=
  art252_n3_naoPodeImpedirMarcaPosterior posteriorRegistada posteriorInatacavel

/-! ## Art. 258: licences -/

/-- Matter of a licence clause. -/
inductive MateriaClausula | prazo | identidadeDaMarca | naturezaProdutos | territorio | qualidade | outra
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 258 n.º 1 (vigor 1900-01-01). The holder can invoke the registration's rights against a
licensee who breaches a clause on term, identity of the mark, nature of the goods or services, territory or quality. -/
def art258_n1_podeInvocarDireitos (clausulasViolada : List MateriaClausula) : Bool :=
  clausulasViolada.any (fun m => m != .outra)

/-- Source: DL 110/2018 [anexo] art. 258 n.º 2 (vigor 1900-01-01). Unless the contract provides otherwise, a licensee may bring
an infringement action only with the holder's consent. -/
def art258_n2_licenciadoPodeAgirComConsentimento (estipulacaoContraria consentimentoDoTitular : Bool) : Bool :=
  estipulacaoContraria || consentimentoDoTitular

/-- Source: DL 110/2018 [anexo] art. 258 n.º 3 and art. 27; DL 47344/1966 [anexo] art. 279 e) (vigor
1900-01-01). The exclusive licensee may sue if, after notifying the holder, the holder does not sue
within a period that cannot exceed six months. -/
def art258n3LicenciadoExclusivoPodeAgir (C : Cal) (exclusiva : Bool) (notif hoje : Date)
    (prazoFixadoMeses : Nat) (titularInstaurou : Bool) : Bool :=
  exclusiva && !titularInstaurou &&
    transfereJuizo C (addMonths notif (min prazoFixadoMeses 6)) < hoje

/-- Source: DL 110/2018 [anexo] art. 258 n.º 4 (vigor 1900-01-01). Any licensee may intervene in the infringement action, within
the terms and deadlines of civil procedure, to obtain reparation. -/
def art258_n4_podeIntervir (acaoPendente licenciado nosTermosEPrazosProcessuais : Bool) : Bool :=
  acaoPendente && licenciado && nosTermosEPrazosProcessuais

/-- The licensee's overall standing to bring the action: n.º 2 or n.º 3. -/
def licenciadoPodeInstaurar (C : Cal) (estip consent exclusiva : Bool) (notif hoje : Date)
    (prazo : Nat) (titularInstaurou : Bool) : Bool :=
  art258_n2_licenciadoPodeAgirComConsentimento estip consent ||
    art258n3LicenciadoExclusivoPodeAgir C exclusiva notif hoje prazo titularInstaurou

/-- However long the period the notification fixes, an exclusive licensee whose holder did not sue
can act after six months, once the end is transferred (exact bound of n.º 3). -/
theorem art258_n3_limite_seis_meses (C : Cal) (notif hoje : Date) (p : Nat)
    (h : transfereJuizo C (addMonths notif 6) < hoje) :
    art258n3LicenciadoExclusivoPodeAgir C true notif hoje p false = true ∨ p < 6 := by
  by_cases hp : p < 6
  · exact Or.inr hp
  · left
    have : min p 6 = 6 := by omega
    simp [art258n3LicenciadoExclusivoPodeAgir, this, h]

/-! ## Art. 263: lack of serious use invoked in annulment proceedings -/

/-- Source: DL 110/2018 [anexo] art. 263 n.º 1 (vigor 1900-01-01). When the annulment is based on an earlier mark registered at
least five years on the date of the request, the holder of the challenged registration may demand proof of serious
use in the five consecutive years before that date, or of justo motivo. -/
def art263_n1_podeExigirProva (anulacaoFundadaEmMarcaAnterior : Bool) (registoAnterior pedidoAnulacao : Date) : Bool :=
  anulacaoFundadaEmMarcaAnterior && addMonths registoAnterior 60 ≤ pedidoAnulacao

/-- Source: DL 110/2018 [anexo] art. 263 n.º 1-2 (vigor 1900-01-01). Periods of five years for which use must be proved: the
one before the request and, if the five-year non-use period (art. 268 n.º 1, counted from registration) had ended on
the application or priority date of the later mark, also the one before that date. -/
def art263_n2_periodosDeProva (registoAnterior pedidoAnulacao pedidoPosterior : Date) (prioridadePosterior : Option Date) :
    List (Date × Date) :=
  let ref := dataReferencia pedidoPosterior prioridadePosterior
  (subYears pedidoAnulacao 5, pedidoAnulacao) ::
    (if addMonths registoAnterior 60 ≤ ref then [(subYears ref 5, ref)] else [])

/-- Source: DL 110/2018 [anexo] art. 263 n.º 3 (vigor 1900-01-01). The proof may be demanded in the answer to the annulment
request or in the statements of art. 262 n.º 8-9. -/
def art263_n3_momentoValido (naResposta nasExposicoes : Bool) : Bool := naResposta || nasExposicoes

/-- Source: DL 110/2018 [anexo] art. 263 n.º 4 and art. 27 (vigor 1900-01-01). The holder of the
earlier mark has one month from the notification, extendable by one more, to prove use or a justo
motivo. -/
def art263n4FimPrazoProva (C : Cal) (notif : Date) (pedidoProrrogacao : Option Date) : Date :=
  fimComProrrogacao C notif 1 1 pedidoProrrogacao

/-- Source: DL 110/2018 [anexo] art. 263 n.º 4 and art. 27 (vigor 1900-01-01). If, after
notification, the holder does not prove serious use (n.os 1-2) or a justo motivo in time, the
annulment request is dismissed.

The request fails if the proof is missing («não prove»), and proof already in the file is not. In
the other reading only what is proved «depois de notificado para fazê-lo» counts. -/
def art263n4PedidoImprocedente (C : Cal) (notif : Date) (pedidoProrrogacao : Option Date)
    (provaEm : Option Date) (provaSuficiente : Bool) : Bool :=
  let fim := art263n4FimPrazoProva C notif pedidoProrrogacao
  let emTempo := match provaEm with | some d => noPrazo d fim | none => false
  !(emTempo && provaSuficiente)

/-- Source: DL 110/2018 [anexo] art. 263 n.º 5 (vigor 1900-01-01). If proof is made for all or only some products or services,
the request is appreciated with regard to those. -/
def art263_n5_produtosConsiderados (registados : List Nat) (usoSerio justoMotivo : Nat → Bool) : List Nat :=
  produtosProvados registados usoSerio justoMotivo

/-- Source: DL 110/2018 [anexo] art. 263 n.º 6 (vigor 1900-01-01). For EU marks serious use is determined under the EU law. -/
def art263_n6_criterioDeUso (t : TipoMarca) : CriterioUso :=
  match t with
  | .uniaoEuropeia => .legislacaoUE
  | _ => .art267

/-- Source: DL 110/2018 [anexo] art. 263 n.º 7 (vigor 1900-01-01). Caducidade of the earlier mark is assessed only if the art. 269
procedure was started. -/
def art263_n7_caducidadeApreciada (procedimentoArt269 : Bool) : Bool := procedimentoArt269

/-- Exactly two periods of proof are required when the five-year period of art. 268 n.º 1 had already ended on the later
mark's application (or priority) date, and one otherwise. -/
theorem art263_numero_de_periodos (r p q : Date) (pr : Option Date) :
    (art263_n2_periodosDeProva r p q pr).length =
      if addMonths r 60 ≤ dataReferencia q pr then 2 else 1 := by
  unfold art263_n2_periodosDeProva
  split <;> simp_all

/-! ## Art. 266: counterclaim -/

/-- Who decides a counterclaim for nullity or annulment of a mark. -/
inductive CompetenciaReconvencao | tribunal | suspensaAteDecisaoINPI
  deriving DecidableEq, Repr

/-- Source: DL 110/2018 [anexo] art. 266 n.º 1 (vigor 1900-01-01). The court decides counterclaims, unless a request had been filed at
the INPI before the counterclaim, in which case the case is suspended until the INPI's decision is final or the request
is withdrawn. -/
def art266_n1_competencia (pedidoINPI : Option Date) (reconvencao : Date) (decisaoINPIDefinitivaOuDesistencia : Bool) :
    CompetenciaReconvencao :=
  match pedidoINPI with
  | some d => if d < reconvencao && !decisaoINPIDefinitivaOuDesistencia then .suspensaAteDecisaoINPI else .tribunal
  | none => .tribunal

/-- Source: DL 110/2018 [anexo] art. 266 n.º 2 (vigor 1900-01-01). The court rejects the counterclaim if the INPI has already given
a final merits decision between the same parties on the same object and cause. -/
def art266_n2_tribunalIndefere (decisaoMeritoDefinitivaINPI mesmasPartes mesmoObjeto mesmaCausa : Bool) : Bool :=
  decisaoMeritoDefinitivaINPI && mesmasPartes && mesmoObjeto && mesmaCausa

/-- Source: DL 110/2018 [anexo] art. 266 n.º 3-4 (vigor 1900-01-01). When a counterclaim is filed the court tells the INPI (for the
annotation and for art. 262 n.º 4); if an earlier request is pending at the INPI, the INPI tells the court. Result:
(the court must communicate, the INPI must inform the court). -/
def art266_n3_comunicacoes (reconvencaoDeduzida pedidoAnteriorPendenteNoINPI : Bool) : Bool × Bool :=
  (reconvencaoDeduzida, reconvencaoDeduzida && pedidoAnteriorPendenteNoINPI)

/-- Source: DL 110/2018 [anexo] art. 266 n.º 5 (vigor 1900-01-01). After a counterclaim the court may suspend the case at the
claimant's request, after hearing the other parties, inviting the defendant to file at the INPI within 10 days. -/
def art266_n5_podeSuspender (reconvencaoDeduzida requerenteRequereu partesOuvidas : Bool) : Bool :=
  reconvencaoDeduzida && requerenteRequereu && partesOuvidas

/-- Source: DL 110/2018 [anexo] art. 266 n.º 5-6 and art. 27 (vigor 1900-01-01). The end of the
10-day period to file at the INPI, counted from the invitation. -/
def art266n5FimPrazo (C : Cal) (convite : Date) : Date := transfere C (Date.addDays convite 10)

/-- Source: DL 110/2018 [anexo] art. 266 n.º 6 and art. 27 (vigor 1900-01-01). If the defendant does
not file at the INPI in time, the counterclaim is deemed withdrawn.

A request filed before the invitation is not missing («Caso não seja apresentado o pedido»); one
filed before the counterclaim suspends the case (n.º 1). -/
def art266n6ReconvencaoRetirada (C : Cal) (convite : Date) (apresentouEm : Option Date) : Bool :=
  match apresentouEm with
  | some d => !noPrazo d (art266n5FimPrazo C convite)
  | none => true

/-- Reading of "pendente no tribunal" in art. 262 n.º 4 / art. 204 n.º 4: whether a counterclaim whose proceedings are
suspended (art. 266 n.º 1 and 5) still counts as pending. -/
def pendenteNoTribunal (suspensaContaComoPendente suspensa : Bool) : Bool := !suspensa || suspensaContaComoPendente

/-- **Finding (depends on the reading).** The request filed on the invitation of art. 266 n.º 5 is
later than the counterclaim, between the same parties and on the same object. If a suspended
counterclaim is still «pendente» (art. 262 n.º 4), the INPI rejects it at once; if it is not, the
INPI admits it. Of art. 266 n.os 5 and 6, only n.º 6 says what follows, and only when the request
is not filed. -/
theorem art266_n5_pedido_e_art262_n4 (C : Cal) (convite apresentouEm : Date)
    (h : apresentouEm ≤ art266n5FimPrazo C convite) :
    art266n6ReconvencaoRetirada C convite (some apresentouEm) = false ∧
    art266_n5_podeSuspender true true true = true ∧
    art262_n4_indeferidoDeImediato (pendenteNoTribunal true true) true true true = true ∧
    art262_n4_indeferidoDeImediato (pendenteNoTribunal false true) true true true = false := by
  refine ⟨?_, rfl, rfl, rfl⟩
  simp [art266n6ReconvencaoRetirada, noPrazo, h]

/-! ## Art. 269: declaration of caducidade -/

/-- Source: DL 110/2018 [anexo] art. 269 n.º 2 (vigor 1900-01-01). Grounds: any of those of art. 268 n.os 1 to 3. -/
def art269_n2_fundamento (n1 n2 n3 : Bool) : Bool := n1 || n2 || n3

/-- Source: DL 110/2018 [anexo] art. 269 n.º 3-4 and art. 27 (vigor 1900-01-01). The holder is
always notified and answers within one month; on request in due time the deadline is extended once
by one month. -/
def art269n3FimPrazoResposta (C : Cal) (notif : Date) (pedidoProrrogacao : Option Date) : Date :=
  fimComProrrogacao C notif 1 1 pedidoProrrogacao

/-- Source: DL 110/2018 [anexo] art. 269 n.º 5 (vigor 1900-01-01). The holder or licensee must prove use; without proof the mark is
presumed not used. -/
def art269_n5_presumeNaoUsada (usoProvadoPeloTitularOuLicenciado : Bool) : Bool := !usoProvadoPeloTitularOuLicenciado

/-- Source: DL 110/2018 [anexo] art. 269 n.º 6 and art. 27 (vigor 1900-01-01). After the answer
period the INPI decides within one month. -/
def art269n6LimiteDecisao (C : Cal) (fimPrazoResposta : Date) : Date :=
  transfere C (addMonths fimPrazoResposta 1)

/-- Source: DL 110/2018 [anexo] art. 269 n.º 7 (vigor 1900-01-01). The procedure ends if the request is withdrawn before the decision. -/
def art269_n7_extingue (desistenciaEm decisaoEm : Date) : Bool := desistenciaEm < decisaoEm

/-- Source: DL 110/2018 [anexo] art. 269 n.º 8 (vigor 1900-01-01). Caducidade takes effect from the date of the request, unless,
on a party's request, an earlier date on which a ground occurred is fixed. -/
def art269_n8_dataDeEfeitos (pedido : Date) (dataMotivo : Option Date) (partePediuDataAnterior : Bool) : Date :=
  match dataMotivo with
  | some d => if partePediuDataAnterior && d < pedido then d else pedido
  | none => pedido

/-- The effects of caducidade never start after the request. -/
theorem art269_n8_nunca_depois_do_pedido (pedido : Date) (m : Option Date) (b : Bool) :
    art269_n8_dataDeEfeitos pedido m b = pedido ∨ ∃ d, art269_n8_dataDeEfeitos pedido m b = d ∧ d < pedido := by
  unfold art269_n8_dataDeEfeitos
  cases m with
  | none => simp
  | some d =>
    by_cases h : (b && decide (d < pedido)) = true
    · right; exact ⟨d, by simp_all, by simp_all⟩
    · left; simp [h]

/-! ## Art. 289: other grounds of refusal of a logotipo -/

/-- Facts for art. 289. -/
structure Fatos289 where
  logoAnterior : EstadoAnterior
  logoDeOutrem : Bool       -- "registado por outrem"
  reproduzLogo : Bool
  imitaLogo : Bool
  relAtividadeLogo : Relacao
  marcaAnterior : EstadoAnterior
  marcaDeOutrem : Bool      -- "registada por outrem"
  reproduzMarca : Bool
  imitaMarca : Bool
  relProdutosAtividade : Relacao
  confusaoLogo : Bool
  confusaoMarca : Bool
  associacaoMarca : Bool
  doigReproduzOuImita : Bool
  doigMerecProtecao : Bool
  doigEstado : EstadoAnterior
  doigPedidoEm : Date
  dataPedidoLogotipo : Date
  infracaoOutrosDireitosPI : Bool
  empregaNomeOuRetrato : Bool
  falecido : Bool
  autorizacaoPessoa : Bool
  autorizacaoHerdeirosOuParentesAte4Grau : Bool
  desrespeitoOuDesprestigio : Bool
  concorrenciaDesleal : Bool
  empregaElementosDeLogotipoAnterior : Bool
  patronimicosIguais : Bool
  distinguemPerfeitamente : Bool
  deriving Repr

/-- Source: DL 110/2018 [anexo] art. 289 n.º 1 a) (vigor 1900-01-01). Reproduction of an earlier logo for an entity of identical
activity. -/
def art289_n1_a (f : Fatos289) : Bool :=
  anteriorConta f.logoAnterior && f.logoDeOutrem && f.reproduzLogo && f.relAtividadeLogo == .identicos

/-- Source: DL 110/2018 [anexo] art. 289 n.º 1 b) (vigor 1900-01-01). Reproduction of a logo for a similar activity, or imitation
for an identical or similar one, if likely to mislead or confuse. -/
def art289_n1_b (f : Fatos289) : Bool :=
  anteriorConta f.logoAnterior && f.logoDeOutrem &&
    qualificada f.reproduzLogo f.imitaLogo f.relAtividadeLogo f.confusaoLogo

/-- Source: DL 110/2018 [anexo] art. 289 n.º 1 c) (vigor 1900-01-01). Reproduction of an earlier mark for goods or services
identical to those of the activity of the entity. -/
def art289_n1_c (f : Fatos289) : Bool :=
  anteriorConta f.marcaAnterior && f.marcaDeOutrem && f.reproduzMarca && f.relProdutosAtividade == .identicos

/-- Source: DL 110/2018 [anexo] art. 289 n.º 1 d) (vigor 1900-01-01). Reproduction of an earlier mark for similar goods or
services, or imitation for identical or similar ones, if likely to mislead or if there is a risk of association. -/
def art289_n1_d (f : Fatos289) : Bool :=
  anteriorConta f.marcaAnterior && f.marcaDeOutrem &&
    qualificada f.reproduzMarca f.imitaMarca f.relProdutosAtividade (f.confusaoMarca || f.associacaoMarca)

/-- Source: DL 110/2018 [anexo] art. 289 n.º 1 e) (vigor 1900-01-01). Reproduction or imitation of a protected denomination of origin
or geographical indication whose application predates the logo's application. -/
def art289_n1_e (f : Fatos289) : Bool :=
  f.doigReproduzOuImita && f.doigMerecProtecao && anteriorConta f.doigEstado && f.doigPedidoEm < f.dataPedidoLogotipo

/-- Source: DL 110/2018 [anexo] art. 289 n.º 1 f) (vigor 1900-01-01). Infringement of other industrial property rights. -/
def art289_n1_f (f : Fatos289) : Bool := f.infracaoOutrosDireitosPI

/-- Source: DL 110/2018 [anexo] art. 289 n.º 1 g) (vigor 1900-01-01). Names or portraits without authorisation (of the person or, if
deceased, heirs or relatives up to the 4th degree), or with it if it disrespects or discredits them. -/
def art289_n1_g (f : Fatos289) : Bool :=
  let autorizado := if f.falecido then f.autorizacaoHerdeirosOuParentesAte4Grau else f.autorizacaoPessoa
  f.empregaNomeOuRetrato && (!autorizado || f.desrespeitoOuDesprestigio)

/-- Source: DL 110/2018 [anexo] art. 289 n.º 1 h) (vigor 1900-01-01). Unfair competition intended or possible whatever the intention. -/
def art289_n1_h (f : Fatos289) : Bool := f.concorrenciaDesleal

/-- Source: DL 110/2018 [anexo] art. 289 n.º 1 i) (vigor 1900-01-01). Names, designations, figures or drawings reproducing or
imitating a logo already registered by another (a registration, not a pending application: n.º 5 extends only a) to d)), except that persons with equal patronymic names may include them if
they are perfectly distinguishable. -/
def art289_n1_i (f : Fatos289) : Bool :=
  f.logoAnterior == .registado && f.logoDeOutrem && f.empregaElementosDeLogotipoAnterior &&
    !(f.patronimicosIguais && f.distinguemPerfeitamente)

/-- Source: DL 110/2018 [anexo] art. 289 n.º 1 (vigor 1900-01-01). Some ground of n.º 1 a) to i) exists. -/
def art289_n1 (f : Fatos289) : Bool :=
  art289_n1_a f || art289_n1_b f || art289_n1_c f || art289_n1_d f || art289_n1_e f || art289_n1_f f ||
    art289_n1_g f || art289_n1_h f || art289_n1_i f

/-- Source: DL 110/2018 [anexo] art. 289 n.º 2 (vigor 1900-01-01). The refusal grounds of arts. 233 to 235 also apply to logos,
with the necessary adaptations (here: `outroFundamento233a235`). -/
def art289_n2 (n1 : Bool) (outroFundamento233a235 : Bool) : Bool := n1 || outroFundamento233a235

/-- Source: DL 110/2018 [anexo] art. 289 n.º 3 (vigor 1900-01-01). When invoked by an interested party: firm or company name of
another likely to confuse (a), or copyright infringement (b). -/
def art289_n3 (invocadoPorInteressado firmaDeOutremSuscetivelConfundir infracaoDireitoAutor : Bool) : Bool :=
  invocadoPorInteressado && (firmaDeOutremSuscetivelConfundir || infracaoDireitoAutor)

/-- Source: DL 110/2018 [anexo] art. 289 n.º 4 (vigor 1900-01-01). For n.º 1 c) and d), "marca anteriormente registada" is any
national, EU or international registration with effect in Portugal. -/
def art289_n4_marcaAnteriorRegistada (t : TipoMarca) (produzEfeitosEmPortugal : Bool) : Bool :=
  match t with
  | .nacional | .uniaoEuropeia | .internacional => produzEfeitosEmPortugal

/-- Source: DL 110/2018 [anexo] art. 289 n.º 5 (vigor 1900-01-01). Grounds a) to d) also cover applications, subject to later
registration: refusal is final only once the earlier right is registered. -/
def art289_n5_recusaDefinitiva (e : EstadoAnterior) : Bool := e == .registado

/-! ## Art. 298: lapse of a logotipo -/

/-- Source: DL 110/2018 [anexo] art. 298 n.º 1 (vigor 1900-01-01). Besides art. 36, the registration lapses on a ground of art. 36 (input), on closure and
liquidation of the establishment or extinction of the entity (a), or on non-use for five consecutive years, unless
there is justo motivo (b). -/
def art298_n1_caduca (fundamentoArt36 encerramentoELiquidacao extincaoDaEntidade : Bool)
    (mesesSemUsoConsecutivos : Nat) (justoMotivo : Bool) : Bool :=
  fundamentoArt36 || (encerramentoELiquidacao || extincaoDaEntidade) || (60 ≤ mesesSemUsoConsecutivos && !justoMotivo)

/-- Source: DL 110/2018 [anexo] art. 298 n.º 2 and art. 27 (vigor 1900-01-01). The caducidade
procedure follows arts. 267 to 269 with adaptations: the holder's answer period is that of art. 269
n.º 3-4. -/
def art298n2FimPrazoResposta (C : Cal) (notif : Date) (pedidoProrrogacao : Option Date) : Date :=
  art269n3FimPrazoResposta C notif pedidoProrrogacao

end Law.Acts.DL_110_2018.P002
