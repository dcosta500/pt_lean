import Law.Common
import Law.Urbanismo.RJUE

/-!
# RJUE (DL n.º 555/1999, corpo) — batch 003: arts. 115, 117, 120, 124, 130

## Formalized
* Art. 115: effect of the administrative action against demolition/restoration orders (art. 106): suspensive by
  default, devolutive if the judge so decides under n.º 3; the authority's duty after citação (n.º 2); the effect of
  the appeal against that decision (n.º 4).
* Art. 117: liquidation of taxas (n.º 1), instalments with caução (n.º 2), refund of illegal demands (n.º 4),
  self-assessment (n.º 5), publication of the IBAN (n.º 6), proof of payment within 10 days (n.º 7).
* Art. 120: 20-day duty of mutual information between câmaras and CCDR, and the recourse of n.º 2.
* Art. 124: the Government's six-month deadline to regulate the depósito legal of projects.
* Art. 130: entry into force 120 days after publication.

## Modelling choices and readings
* Dates are `Law.Date`; day counts use `Date.addDays` (calendar days). Neither art. 117 n.º 7 nor art. 120 n.º 1
  says that Saturdays, Sundays and holidays are skipped, and the CPA rule on administrative deadlines (art. 87) is not
  modelled, so a real deadline may end later.
* Art. 130: "120 dias após a data da sua publicação" is read as publication date + 120 calendar days (the day of
  publication is not counted). If the day of publication were counted, the date would be one day earlier.
* Art. 124: "seis meses a contar da data de entrada em vigor" uses the calendar rule of `Law.Urbanismo.RJUE.addMonths`.
* Art. 117 n.º 7: the statute does not say from when the 10 days run; read as from the payment.
* Art. 117 n.º 1 and n.º 5: n.º 5 says "sem prejuízo da liquidação a efetuar pela câmara municipal", so
  self-assessment is an additional route and does not remove the president's duty to liquidate.
* Art. 117 n.º 4: the indemnity "a que houver lugar" is mentioned only for payments in kind; for money the right is
  to get the sums back. Whether an indemnity is due is the input `haLugarIndemnizacao`.
* Art. 115 n.º 2: the duty to stop execution is read as tied to the suspensive effect; once the judge grants the
  devolutive effect the duty no longer follows from this article.
* Judgments the law leaves open ("indícios da ilegalidade da sua propositura ou da sua improcedência", the judge's
  decision itself) are `Bool` inputs.

## Findings
None.

## Left out
* Art. 117 n.º 3 (reclamação graciosa / impugnação judicial under the CPPT): a reference to another code.
* Art. 120 n.º 2: the intimação procedure itself (arts. 104 ff. of Lei 15/2002) is not modelled, only that it becomes
  available.
-/

set_option maxRecDepth 4000

namespace Law.Acts.DL_555_1999.P003

open Law Law.Date

/-! ## Art. 115 — Ação administrativa -/

/-- The effect of the action. -/
inductive Efeito where
  | suspensivo
  | devolutivo
  deriving DecidableEq, Repr

/-- Who asked the judge to grant the devolutive effect (art. 115 n.º 3). -/
inductive Requerente where
  | oficio
  | demandado
  | ministerioPublico
  | outro
  deriving DecidableEq, Repr

/-- A case under art. 115. -/
structure Acao115 where
  /-- the impugned act is one of those provided for in art. 106 -/
  ato106 : Bool
  /-- the defendant has been served (citação) -/
  citado : Bool
  /-- a decision in first instance has already been given -/
  decididaPrimeiraInstancia : Bool
  /-- who prompted the judge to act -/
  requerente : Requerente
  /-- the case shows signs ("indícios") that bringing the action is unlawful or that it will fail (a judgment) -/
  indicios : Bool
  /-- the judge decides to grant the devolutive effect -/
  juizConcede : Bool

/-- Source: DL 555/1999 [corpo] art. 115 n.º 3 (vigor 2026-10-01). The judge may grant the devolutive effect at any time
until the first-instance decision, on his own initiative or at the request of the defendant or the Ministério Público,
only if there are indícios of illegality of the action or that it will fail. -/
def Acao115.juizPodeConceder (a : Acao115) : Bool :=
  !a.decididaPrimeiraInstancia && a.requerente != Requerente.outro && a.indicios

/-- Source: DL 555/1999 [corpo] art. 115 n.º 1 and n.º 3 (vigor 2026-10-01). The action against an art. 106 act has
suspensive effect, unless the judge validly grants the merely devolutive effect. `none` if the act is not an art. 106 act. -/
def Acao115.efeito (a : Acao115) : Option Efeito :=
  if a.ato106 then
    some (if a.juizPodeConceder && a.juizConcede then Efeito.devolutivo else Efeito.suspensivo)
  else none

/-- Source: DL 555/1999 [corpo] art. 115 n.º 2 (vigor 2026-10-01). From the citação the authority must urgently prevent
the start or continuation of execution of the impugned act (read as holding while the effect is suspensive). -/
def Acao115.deverImpedirExecucao (a : Acao115) : Bool :=
  a.citado && a.efeito == some Efeito.suspensivo

/-- Source: DL 555/1999 [corpo] art. 115 n.º 4 (vigor 2026-10-01). The appeal against the n.º 3 decision has merely
devolutive effect, and goes up immediately, in a separate file: (effect, goes up immediately, separate). -/
def recurso115n4 : Efeito × Bool × Bool := (Efeito.devolutivo, true, true)

/-- Without indícios, or after the first-instance decision, or when nobody entitled asked and the judge is not acting
on his own, the effect stays suspensive. -/
theorem suspensivo_sem_condicoes (a : Acao115) (h : a.ato106 = true) (h2 : a.juizPodeConceder = false) :
    a.efeito = some Efeito.suspensivo := by
  simp [Acao115.efeito, h, h2]

/-- A devolutive effect needs all the conditions of n.º 3. -/
theorem devolutivo_exige_condicoes (a : Acao115) (h : a.efeito = some Efeito.devolutivo) :
    a.decididaPrimeiraInstancia = false ∧ a.indicios = true ∧ a.requerente ≠ Requerente.outro ∧
      a.juizConcede = true := by
  unfold Acao115.efeito Acao115.juizPodeConceder at h
  cases h1 : a.ato106 <;> cases h2 : a.decididaPrimeiraInstancia <;> cases h3 : a.indicios <;>
    cases h4 : a.requerente <;> cases h5 : a.juizConcede <;> simp_all

/-- The duty to stop execution and the devolutive effect are mutually exclusive. -/
theorem dever_exclui_devolutivo (a : Acao115) (h : a.efeito = some Efeito.devolutivo) :
    a.deverImpedirExecucao = false := by
  simp [Acao115.deverImpedirExecucao, h]

/-! ## Art. 117 — Liquidação das taxas -/

/-- Source: DL 555/1999 [corpo] art. 117 n.º 1 (vigor 2026-10-01). The president of the câmara liquidates the taxas when
the licensing request is granted or when the favourable prior information requested under art. 14 n.º 2 is issued. -/
def deveLiquidar (deferimentoLicenciamento infoPrevFavoravelArt14n2 : Bool) : Bool :=
  deferimentoLicenciamento || infoPrevFavoravelArt14n2

/-- The cases in which payment by self-assessment may be allowed (art. 117 n.º 5). -/
structure Caso5 where
  comunicacaoPrevia : Bool
  comunicacaoPreviaComPrazo : Bool
  deferimentoTacitoLicenca : Bool
  deferimentoTacitoInfoPrevia : Bool
  isencaoLicencaOuComunicacao : Bool

/-- Source: DL 555/1999 [corpo] art. 117 n.º 5 (vigor 2026-10-01). Payment of taxas and charges may be made by
self-assessment in the listed cases, on the terms and conditions of the municipal regulations (art. 3), and without
prejudice to the câmara's own liquidation. -/
def autoliquidacaoPermitida (c : Caso5) (regulamentoPrevê : Bool) : Bool :=
  (c.comunicacaoPrevia || c.comunicacaoPreviaComPrazo || c.deferimentoTacitoLicenca ||
    c.deferimentoTacitoInfoPrevia || c.isencaoLicencaOuComunicacao) && regulamentoPrevê

/-- Self-assessment does not remove the duty of n.º 1 (n.º 5 "sem prejuízo da liquidação a efetuar pela câmara"). -/
theorem autoliquidacao_nao_afasta_liquidacao (d i : Bool) (c : Caso5) (r : Bool) :
    autoliquidacaoPermitida c r = true → deveLiquidar d i = (d || i) := by
  intro _; rfl

/-- Source: DL 555/1999 [corpo] art. 117 n.º 2 (vigor 2026-10-01). Taxas of art. 116 n.ºs 4, 5 and 7 may be paid in
instalments, by deliberation of the câmara, if a caução under art. 54 is given and the last instalment falls no later
than the end of the execution period. -/
def fracionamentoValido (taxaDeArt116n4_5_7 deliberacaoCamara caucaoArt54 : Bool)
    (ultimaPrestacao fimPrazoExecucao : Date) : Bool :=
  taxaDeArt116n4_5_7 && deliberacaoCamara && caucaoArt54 && decide (ultimaPrestacao.toDays ≤ fimPrazoExecucao.toDays)

/-- Form of a payment made to a municipality under art. 117 n.º 4. -/
inductive Prestacao where
  | dinheiro
  | especie
  deriving DecidableEq, Repr

/-- What the holder gets back. -/
structure Direitos117 where
  reaverQuantias : Bool
  devolucaoEmEspecie : Bool
  indemnizacao : Bool
  deriving DecidableEq, Repr

/-- Source: DL 555/1999 [corpo] art. 117 n.º 4 (vigor 2026-10-01). If the câmara or a member demands mais-valias not
provided for in law, or any contrapartidas, compensações or donativos, and the holder of the licence, prior information,
comunicação prévia or comunicação prévia com prazo complies, he may recover the sums (if paid in money) or get the thing
back plus the indemnity "a que houver lugar" (if given in kind). -/
def direitos117n4 (exigidoPelaCamaraOuMembro naoPrevistoNaLei titularCumpriu : Bool) (p : Prestacao)
    (haLugarIndemnizacao : Bool) : Direitos117 :=
  if exigidoPelaCamaraOuMembro && naoPrevistoNaLei && titularCumpriu then
    match p with
    | Prestacao.dinheiro => ⟨true, false, false⟩
    | Prestacao.especie => ⟨false, true, haLugarIndemnizacao⟩
  else ⟨false, false, false⟩

/-- Source: DL 555/1999 [corpo] art. 117 n.º 6 (vigor 2026-10-01). The municipality's website and the treasury notice
board must show the IBAN, the bank and the municipal regulation that provides for the taxas. -/
def divulgacaoCumprida (iban banco regulamento noSitio afixadoTesouraria : Bool) : Bool :=
  iban && banco && regulamento && noSitio && afixadoTesouraria

/-- Source: DL 555/1999 [corpo] art. 117 n.º 7 (vigor 2026-10-01). Last day to send the proof of payment: 10 days
(read as running from the payment). -/
def prazoComprovativo (pagamento : Date) : Date := pagamento.addDays 10

/-- Source: DL 555/1999 [corpo] art. 117 n.º 7 (vigor 2026-10-01). If payment was not made through a platform or bank
reference given by the câmara, the interessado must send the proof within 10 days, naming the urbanistic procedure. -/
def comprovativoCumprido (viaPlataformaOuReferencia : Bool) (pagamento envio : Date) (indicaProcedimento : Bool) : Bool :=
  viaPlataformaOuReferencia ||
    (indicaProcedimento && decide (envio.toDays ≤ pagamento.toDays + 10))

/-- Paying through the câmara's own platform or reference needs no proof, whenever it is sent. -/
theorem comprovativo_dispensado (p e : Date) (i : Bool) : comprovativoCumprido true p e i = true := by
  simp [comprovativoCumprido]

/-- Sending the proof earlier never makes it late. -/
theorem comprovativo_mono (v : Bool) (p e e' : Date) (i : Bool) (h : e'.toDays ≤ e.toDays)
    (hok : comprovativoCumprido v p e i = true) : comprovativoCumprido v p e' i = true := by
  unfold comprovativoCumprido at *
  cases v
  · simp at hok ⊢
    exact ⟨hok.1, by omega⟩
  · simp

/-! ## Art. 120 — Dever de informação -/

/-- Source: DL 555/1999 [corpo] art. 120 n.º 1 (vigor 2015-01-07). Last day for the reply: 20 days from receipt of the
request. -/
def prazoInformacao (rececao : Date) : Date := rececao.addDays 20

/-- Source: DL 555/1999 [corpo] art. 120 n.º 1 (vigor 2015-01-07). The duty binds câmaras municipais and CCDR towards
each other; `true` when requester and requested are one of each. -/
def entidadesVinculadas (requerenteEhCamara requeridaEhCamara : Bool) : Bool :=
  requerenteEhCamara != requeridaEhCamara

/-- Source: DL 555/1999 [corpo] art. 120 n.º 1 (vigor 2015-01-07). The information was not given in time: either it
was given after the 20 days, or it was not given and the 20 days are over on `hoje`. -/
def informacaoEmFalta (rececao : Date) (resposta : Option Date) (hoje : Date) : Bool :=
  match resposta with
  | some r => decide ((prazoInformacao rececao).toDays < r.toDays)
  | none => decide ((prazoInformacao rececao).toDays < hoje.toDays)

/-- Source: DL 555/1999 [corpo] art. 120 n.º 2 (vigor 2015-01-07). If the information is not given, the requesting entity
may use the intimação procedure of arts. 104 ff. of Lei 15/2002. -/
def podeRecorrerIntimacao (rececao : Date) (resposta : Option Date) (hoje : Date) : Bool :=
  informacaoEmFalta rececao resposta hoje

/-! ## Arts. 130 and 124 — Entry into force and the Government's regulation -/

/-- Source: DL 555/1999 [corpo] art. 130 (vigor 1900-01-01). The diploma enters into force 120 days after publication
(read as publication date + 120 calendar days). -/
def entradaEmVigor (publicacao : Date) : Date := publicacao.addDays 120

/-- Source: DL 555/1999 [corpo] art. 124 (vigor 1900-01-01). The Government must regulate the depósito legal of the
projects within six months from the entry into force of the diploma. -/
def prazoRegulamentacao (entrada : Date) : Date := Law.Urbanismo.RJUE.addMonths entrada 6

/-- Source: DL 555/1999 [corpo] art. 124 (vigor 1900-01-01). The duty was met if the regulation was made on or before
the last day. -/
def regulamentacaoCumprida (entrada : Date) (regulamentacao : Date) : Bool :=
  decide (regulamentacao.toDays ≤ (prazoRegulamentacao entrada).toDays)

/-- The diploma was published in the Diário da República on 1999-12-16 (header of the DB row). -/
def publicacaoOriginal : Date := ⟨1999, 12, 16⟩

/-- Entry into force of the diploma: 2000-04-14; the regulation was due by 2000-10-14. -/
theorem datas_originais :
    entradaEmVigor publicacaoOriginal = ⟨2000, 4, 14⟩ ∧
    prazoRegulamentacao (entradaEmVigor publicacaoOriginal) = ⟨2000, 10, 14⟩ := by
  decide +kernel

end Law.Acts.DL_555_1999.P003
