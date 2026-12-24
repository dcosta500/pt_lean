import Law.Common
import Law.Prazos.Counting
import Law.LGT.Deadlines
import Law.Fiscal.CPPT

/-!
# CPPT (DL 433/1999, anexo): arts. 77-A to 95-C (graciosa in customs matters, collection) and 96 to 134 (impugnação)

## Articles formalized
77-A, 80, 81, 82, 83, 84, 85, 90-A, 95, 95-B, 95-C, 96, 103, 110, 111, 112, 115, 116, 120, 126, 127, 131, 132, 134.
Nothing is triaged.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`); money is in cents (`Nat`). `uc` (unidade de conta) is a parameter.
* Ends of periods are nominal (last day = trigger + n; months by `Law.Fiscal.CPPT.addMonths`, years by
  `Law.LGT.Deadlines.addYears`). The transfer of an end falling on a closed
  day (art. 20 n.º 1) is `CPPT.shiftService`, and
  the suspension in judicial holidays (art. 20 n.º 2) is `CPPT.cpcEnd`; neither is applied here,
  except to the impugnação (arts. 102 and 134 n.ºs 1 and 3).
* The impugnação is an act in court: its end passes from a Saturday, a Sunday, a holiday or the
  judicial holidays (art. 20 n.º 1, which refers to Código Civil, art. 279; `CPPT.shiftCourt`). The
  other reading: the petition may also be presented at the serviço periférico local (art. 103 n.º
  1), which is open during the judicial holidays, so they do not move the end (`CPPT.shiftService`).
* Where an article gives a period without saying what starts it, the trigger chosen is: art. 77-A n.º 3, the end of the
  instruction; art. 90-A n.º 3, the request, and n.º 4, the enquiry of the tax authority; art. 95-C n.º 3, the filing;
  art. 110 n.ºs 1 and 3, the notification of the representative of the Fazenda; art. 126, the judgment; art. 127 n.º 2,
  the notification of the incident.
* Art. 83 n.ºs 1 and 2 a): each trigger is read as two consecutive years of the same kind (two years declared without
  activity, or two years without a declaration).
* Art. 112 n.ºs 1 and 2: "prazo referido no n.º 1 do artigo anterior" is the 30 days of art. 111 n.º 1, counted from
  the request of the representative of the Fazenda.
* Art. 132 n.º 3: "termo do prazo nele referido" is 31 December of the year of the undue payment.
* Art. 132 n.º 3: the correction is "not possible" for whatever part of the excess the later deliveries of the year do
  not absorb.
* Art. 134 n.ºs 3 and 6: the main definition lets a refusal open the 30 days only when it is notified within the
  90 days; `leituras134` gives the cases where the other reading (a late refusal opens a new period) differs.
* Art. 134 n.º 5: "nos termos do número anterior" is read as n.º 3, the paragraph that requires the request; n.º 4 does not.
* Rules of other articles used for comparison (arts. 68, 90, 102) are restated as auxiliary definitions, not counted as
  formalizations of those articles.

## Findings
* `cabimento_contornavel`: art. 90 n.º 4 allows compensation with non-tax credits on the State only if the debt "tiver
  cabimento orçamental"; art. 90-A n.º 1 allows it, for credits on the direct administration of the State, on the other
  conditions alone. Every case admitted by the former is admitted by the latter, so the budget condition excludes
  nothing. Depends on reading "Estado" in art. 90 n.º 4 as the direct administration, and compares the substantive
  conditions only (art. 90-A n.ºs 3 and 4 add a recognition of the credit by the debtor entity, which is procedure).
* `dispensa_so_com_escritura`: the certificate of no tax debts waives the prior communication of a trespasse made by
  deed (art. 82 n.º 2, "antes da escritura", "o disposto no número anterior") but not of one made in another form
  (n.º 3), so the same debt-free transferor must give 30 to 60 days' notice only in the second case. Depends on the
  literal reading of n.º 2, without analogy.

## Properties (not defects)
* `parciais_limitados`: art. 84 n.º 3 bounds the number of partial payments.
* `contestacao_parcial_mais_curta`: after a partial revocation, if every step is on time, the new 30-day period to
  contest (art. 112 n.º 5) ends before the original three months (art. 110 n.º 1).
* `apensacao_completa`: arts. 111 n.ºs 3 and 4 and 68 n.º 2 together leave no admissible graciosa unjoined.
* `alternancia_nao_comunicada`: years of omission alternating with years declared inactive trigger neither art. 83
  n.º 1 nor n.º 2 a); only an official declaration of cessation (n.º 2 b)) does.
* `dispensa131_encurta_571_dias`: when the prior graciosa is not necessary (art. 131 n.º 3), the
  direct impugnação must be filed in
  the three months of art. 102, long before the two years of the necessary graciosa end. The theorem does not cover an
  optional graciosa, which n.º 3 does not exclude.

## Left out
Powers of the portaria (90-A n.º 7), delegation (95-C n.º 1, 112 n.º 6), purely descriptive statements (96 n.º 1,
110 n.º 7, 115 n.º 1), the reference to the CPC for expert evidence (116 n.º 4), the order of imputation of arts. 261
and 262 (90-A n.º 5), and the periods the judge fixes freely (110 n.º 2).
-/

namespace Law.Acts.DL_433_1999.P002

open Law Law.Date
open Law.Fiscal.CPPT (addMonths ValidDate months3 alcada1 shiftCourt shiftCourt_le)
open Law.LGT.Deadlines (addYears)

/-! ## Art. 77-A — graciosa on tariff classification, origin or customs value -/

/-- The bodies named in arts. 77-A, 80, 103 and 112. -/
inductive Orgao
  | perifericoLocal | perifericoRegional | dirigenteMaximo | servicoCentral
  deriving DecidableEq, Repr

/-- Ground of the reclamação graciosa, as far as art. 77-A distinguishes. -/
inductive Fundamento77A
  | classificacaoPautal | origem | valorAduaneiro | outro
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 77-A n.º 1 (vigor 2014-01-01). The special regime applies to the three customs grounds. -/
def regimeAduaneiro : Fundamento77A → Bool
  | .outro => false
  | _ => true

/-- Source: DL 433/1999 [anexo] art. 77-A n.ºs 1, 3 (vigor 2014-01-01). Path of the claim when the regime applies (`none` otherwise):
filed with the local body that made the assessment, completed and proposed by the central service, decided by the head. -/
def percurso77A (f : Fundamento77A) : Option (Orgao × Orgao × Orgao) :=
  if regimeAduaneiro f then some (.perifericoLocal, .servicoCentral, .dirigenteMaximo) else none

/-- Source: DL 433/1999 [anexo] art. 77-A n.º 2 (vigor 2014-01-01). The file is complete when samples and inspection reports that served as basis of
the assessment, where there are any, are included. -/
def instrucaoCompleta77A (haAmostras haRelatorios incluiAmostras incluiRelatorios : Bool) : Bool :=
  (!haAmostras || incluiAmostras) && (!haRelatorios || incluiRelatorios)

/-- Source: DL 433/1999 [anexo] art. 77-A n.º 3 (vigor 2014-01-01). Last day to send the file to the central service: 15 days after the instruction. -/
def remessa77A (fimInstrucao : Nat) : Nat := fimInstrucao + 15

/-! ## Art. 80 — summons of the tax administration in non-tax enforcement -/

/-- Source: DL 433/1999 [anexo] art. 80 n.º 1 (vigor 2018-01-01). The head of the regional body of the area of the debtor's tax domicile or seat
must be summoned in every enforcement that is not of a tax nature, unless the law expressly provides otherwise. -/
def citacaoObrigatoria (naturezaTributaria excecaoExpressa : Bool) : Bool :=
  !naturezaTributaria && !excecaoExpressa

/-- Answer to the summons. -/
inductive Resposta80
  | certidao | oficio
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 80 n.ºs 1, 2 (vigor 2018-01-01). A certificate if the debtor has claimable tax debts, otherwise a simple
letter; due within 15 days of the summons. -/
def resposta80 (temDividasReclamaveis : Bool) (citacao : Nat) : Resposta80 × Nat :=
  (if temDividasReclamaveis then .certidao else .oficio, citacao + 15)

/-- Source: DL 433/1999 [anexo] art. 80 n.º 1 (vigor 2018-01-01). An act of day `ato` is void when a mandatory summons, due on day `devida`,
was omitted and the act is later than `devida`. -/
def atoNulo80 (naturezaTributaria excecaoExpressa citado : Bool) (devida ato : Nat) : Bool :=
  citacaoObrigatoria naturezaTributaria excecaoExpressa && !citado && decide (devida < ato)

/-- Contents of the certificate of art. 80 n.º 3. -/
structure Certidao80 where
  natureza : Bool
  montante : Bool
  periodo : Bool
  materiaTributavelOuCausa : Bool
  artigosMatriciais : Bool
  custas : Bool
  dataJurosMora : Bool

/-- Source: DL 433/1999 [anexo] art. 80 n.º 3 (vigor 2018-01-01). Mandatory contents of the certificate (sent to the Ministério Público against
receipt): the land register articles are needed when the tax falls on real estate, the costs when there is an enforcement. -/
def certidaoCompleta80 (c : Certidao80) (recaiSobrePredios haExecucao : Bool) : Bool :=
  c.natureza && c.montante && c.periodo && c.materiaTributavelOuCausa && (!recaiSobrePredios || c.artigosMatriciais)
    && (!haExecucao || c.custas) && c.dataJurosMora

/-! ## Art. 81 — balance left after enforcement -/

/-- Source: DL 433/1999 [anexo] art. 81 n.º 1 (vigor 1900-01-01). The balance may be applied on day `d` to a tax debt to the Fazenda Nacional
that was neither claimed nor challenged, within 30 days after the end of the proceedings. -/
def aplicavel81 (conclusao d : Nat) (dividaTributariaFazenda reclamada impugnada : Bool) : Bool :=
  dividaTributariaFazenda && !reclamada && !impugnada && decide (conclusao ≤ d) && decide (d ≤ conclusao + 30)

/-- Source: DL 433/1999 [anexo] art. 81 n.ºs 2, 3 (vigor 1900-01-01). Amount to return on day `d`: nothing until the 30 days are over, then the
balance not applied; if the right to it was transferred, only once the tax on the transfer is shown to be paid or secured. -/
def restituir81 (conclusao d remanescente aplicado : Nat) (direitoTransmitido tributoPagoOuAssegurado : Bool) : Nat :=
  if conclusao + 30 < d ∧ (direitoTransmitido = false ∨ tributoPagoOuAssegurado = true) then remanescente - aplicado else 0

/-! ## Art. 82 — trespasse -/

/-- Form of the transfer of the establishment. -/
inductive Forma82
  | escrituraPublica | outraForma
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 82 n.ºs 1, 3 (vigor 2005-01-01). The communication to the local tax service must precede the deed (or the
transfer, in another form) by at least 30 and at most 60 days. -/
def comunicacaoTempestiva (comunicacao transmissao : Nat) : Bool :=
  decide (comunicacao + 30 ≤ transmissao) && decide (transmissao ≤ comunicacao + 60)

/-- Source: DL 433/1999 [anexo] art. 82 n.ºs 1, 2, 3 (vigor 2005-01-01). Whether the transferor has complied: a timely communication or, only for
a deed, a certificate of no tax debts handed to the notary before it. `comunicacao = none`: no communication. -/
def cumpre82 (f : Forma82) (comunicacao : Option Nat) (transmissao : Nat) (certidaoSemDividas : Bool) : Bool :=
  (match comunicacao with
   | some c => comunicacaoTempestiva c transmissao
   | none => false) ||
  (match f with
   | .escrituraPublica => certidaoSemDividas
   | .outraForma => false)

/-- Source: DL 433/1999 [anexo] art. 82 n.º 2 (vigor 2005-01-01). Last day for the local service to issue the certificate: 5 working days after
the request, in calendar `C`. -/
def emissaoCertidao82 (C : Law.Prazos.Cal) (pedido : Nat) : Nat := Law.Prazos.addC C.biz pedido 5

/-- **Finding.** With a certificate of no debts and no communication, a transfer by deed complies and the same transfer in
another form does not, whatever its date. -/
theorem dispensa_so_com_escritura (t : Nat) :
    cumpre82 .escrituraPublica none t true = true ∧ cumpre82 .outraForma none t true = false := by
  simp [cumpre82]

/-! ## Art. 83 — inactive taxable persons -/

/-- Entities covered by art. 83. -/
inductive Entidade83
  | sociedade | cooperativa | eirl | outra
  deriving DecidableEq, Repr

/-- What is known of one year of the entity. -/
structure Ano83 where
  /-- the income tax return of the year was filed -/
  entregouDeclaracao : Bool
  /-- activity other than the mere issue of invoices for others -/
  outraAtividade : Bool
  /-- direct or indirect issue of invoices to be used by third parties -/
  emiteFaturasParaTerceiros : Bool
  /-- the invoices were caused by a proven economic operation -/
  operacaoComprovada : Bool

/-- Source: DL 433/1999 [anexo] art. 83 n.º 3 (vigor 2006-06-30). Issuing invoices for others counts as activity only if a proven economic
operation caused them. -/
def atividadeEfetiva (a : Ano83) : Bool :=
  a.outraAtividade || (a.emiteFaturasParaTerceiros && a.operacaoComprovada)

/-- A filed return that shows no effective activity. -/
def declaradoInativo (a : Ano83) : Bool := a.entregouDeclaracao && !atividadeEfetiva a

def abrangida83 (e : Entidade83) : Bool := e != .outra

/-- Source: DL 433/1999 [anexo] art. 83 n.º 1 (vigor 2006-06-30). Communication to the registry for dissolution: two consecutive years (`a1`, then
`a2`) declared without activity; the result is the last day, 30 days after the filing of the return. Independent of any contra-ordenação. -/
def comunicacao83_1 (e : Entidade83) (a1 a2 : Ano83) (apresentacao : Nat) : Option Nat :=
  if abrangida83 e && declaradoInativo a1 && declaradoInativo a2 then some (apresentacao + 30) else none

/-- Source: DL 433/1999 [anexo] art. 83 n.º 2 (vigor 2006-06-30). The same communication, without a period, for a) two consecutive years without a
return, or b) an official declaration of cessation of activity. -/
def comunicacao83_2 (e : Entidade83) (a1 a2 : Ano83) (cessacaoOficiosa : Bool) : Bool :=
  abrangida83 e && ((!a1.entregouDeclaracao && !a2.entregouDeclaracao) || cessacaoOficiosa)

/-- A year without a return next to a year declared inactive, in either order, triggers neither n.º 1 nor n.º 2 a): only
the official declaration of cessation leads to the communication. -/
theorem alternancia_nao_comunicada (e : Entidade83) (a1 a2 : Ano83) (ap : Nat) (cess : Bool)
    (h : a1.entregouDeclaracao ≠ a2.entregouDeclaracao) :
    comunicacao83_1 e a1 a2 ap = none ∧ comunicacao83_2 e a1 a2 cess = (abrangida83 e && cess) := by
  unfold comunicacao83_1 comunicacao83_2 declaradoInativo
  cases h1 : a1.entregouDeclaracao <;> cases h2 : a2.entregouDeclaracao <;> simp_all

/-! ## Arts. 84 and 85 — voluntary payment -/

/-- Source: DL 433/1999 [anexo] art. 84 n.ºs 1, 2, 3 (vigor 2019-01-01). A partial payment `p` on a debt with `divida` outstanding is accepted
during the voluntary period if it is at least half a UC or settles the balance. -/
def aceitaParcial (uc divida p dia fimPrazo : Nat) : Prop :=
  dia ≤ fimPrazo ∧ 0 < p ∧ p ≤ divida ∧ (uc ≤ 2 * p ∨ p = divida)

instance (uc divida p dia fimPrazo : Nat) : Decidable (aceitaParcial uc divida p dia fimPrazo) := by
  unfold aceitaParcial; infer_instance

/-- Source: DL 433/1999 [anexo] art. 84 n.º 4 (vigor 2019-01-01). Amount for which the debt certificate of art. 88 is drawn on day `dia`: none
during the period, then what was not paid in it. -/
def certidaoDivida84 (divida pagoNoPrazo dia fimPrazo : Nat) : Nat :=
  if fimPrazo < dia then divida - pagoNoPrazo else 0

/-- A history of partial payments (amount, day), each accepted on the balance left by the previous ones. -/
def sequenciaAceite (uc fimPrazo : Nat) : Nat → List (Nat × Nat) → Prop
  | _, [] => True
  | divida, (p, dia) :: l => aceitaParcial uc divida p dia fimPrazo ∧ sequenciaAceite uc fimPrazo (divida - p) l

/-- A debt `D` takes at most `2·D/UC + 1` partial payments. -/
theorem parciais_limitados (uc fim D : Nat) (l : List (Nat × Nat)) (h : sequenciaAceite uc fim D l) :
    l.length * uc ≤ 2 * D + uc := by
  induction l generalizing D with
  | nil => simp
  | cons x l ih =>
    obtain ⟨p, dia⟩ := x
    obtain ⟨⟨_, hp, hpD, hm⟩, hs⟩ := h
    rw [List.length_cons, Nat.succ_mul]
    rcases hm with hm | hm
    · have := ih _ hs; omega
    · cases l with
      | nil => simp
      | cons y l =>
        obtain ⟨q, e⟩ := y
        obtain ⟨⟨_, hq, hqD, _⟩, _⟩ := hs
        omega

/-- Source: DL 433/1999 [anexo] art. 85 n.ºs 1, 2 (vigor 1900-01-01). Last day of the voluntary period: the one set by tax law or, if it sets none,
30 days after the notification for payment. -/
def fimPagamentoVoluntario (fixadoNaLei : Option Nat) (notificacao : Nat) : Nat :=
  fixadoNaLei.getD (notificacao + 30)

/-- Source: DL 433/1999 [anexo] art. 85 n.ºs 3, 4 (vigor 1900-01-01). Subsidiary liability of whoever grants a moratorium or suspends the
enforcement outside the cases in the law: requires intent and a disciplinary or criminal conviction. -/
def responsabilidade85 (concedeMoratoriaOuSuspende previstoNaLei doloso condenacaoDisciplinar condenacaoCriminal : Bool) : Bool :=
  concedeMoratoriaOuSuspende && !previstoNaLei && doloso && (condenacaoDisciplinar || condenacaoCriminal)

/-! ## Art. 90-A — compensation with non-tax credits -/

/-- A non-tax credit of the taxpayer offered against a tax debt. -/
structure Credito90A where
  sobreAdministracaoDireta : Bool
  certaLiquidaExigivel : Bool
  cabimentoOrcamental : Bool

/-- Source: DL 433/1999 [anexo] art. 90-A n.º 1 (vigor 2010-04-29). Cumulative conditions: the taxpayer holds a credit on the direct administration
of the State, the tax debt is in coercive collection and the State's debt is certain, liquid and due. -/
def compensavel90A (cobrancaCoerciva : Bool) (c : Credito90A) : Bool :=
  c.sobreAdministracaoDireta && cobrancaCoerciva && c.certaLiquidaExigivel

/-- Source: DL 433/1999 [anexo] art. 90-A n.º 2 (vigor 2010-04-29). The request: made by the debtor in enforcement to the head of the tax
administration, with proof of the existence and origin of the credit, its value and its due date. -/
def requerimento90A (peloExecutado aoDirigenteMaximo provaExistenciaOrigem provaValor provaVencimento : Bool) : Bool :=
  peloExecutado && aoDirigenteMaximo && provaExistenciaOrigem && provaValor && provaVencimento

/-- Source: DL 433/1999 [anexo] art. 90-A n.º 3 (vigor 2010-04-29). Last day for the tax authority to ask the debtor entity to recognise the credit. -/
def pedidoReconhecimento90A (requerimento : Nat) : Nat := requerimento + 10

/-- Source: DL 433/1999 [anexo] art. 90-A n.º 4 (vigor 2010-04-29). Last day for the debtor entity to answer: "prazo igual ao do número anterior". -/
def resposta90A (solicitacao : Nat) : Nat := solicitacao + 10

/-- Source: DL 433/1999 [anexo] art. 90-A n.º 6 (vigor 2010-04-29). When the compensation takes place, the legal additions are due for month
`(y, m)` only up to the month after that of the request. -/
def acrescimosDevidos90A (requerimento : Date) (y m : Nat) : Bool :=
  decide (12 * y + m ≤ 12 * requerimento.y + requerimento.m + 1)

/-- Auxiliary: art. 90 n.º 4 of the CPPT (vigor 2010-04-29), compensation in tax enforcement with non-tax credits on the
State, if the debt is certain, liquid, due "e tiver cabimento orçamental". "Estado" is read as its direct administration. -/
def compensavel90_4 (execucaoFiscal : Bool) (c : Credito90A) : Bool :=
  c.sobreAdministracaoDireta && execucaoFiscal && c.certaLiquidaExigivel && c.cabimentoOrcamental

/-- **Finding.** Whatever art. 90 n.º 4 admits, art. 90-A n.º 1 admits; and art. 90-A also admits exactly the credits that
art. 90 n.º 4 excludes only for lack of budget coverage. -/
theorem cabimento_contornavel (ex : Bool) (c : Credito90A) :
    (compensavel90_4 ex c = true → compensavel90A ex c = true) ∧
    ((compensavel90A ex c = true ∧ compensavel90_4 ex c = false) ↔
      (compensavel90A ex c = true ∧ c.cabimentoOrcamental = false)) := by
  unfold compensavel90_4 compensavel90A
  cases ex <;> cases c.sobreAdministracaoDireta <;> cases c.certaLiquidaExigivel <;> cases c.cabimentoOrcamental <;> simp

/-! ## Art. 95 — receipts not assessed by the tax administration -/

/-- Source: DL 433/1999 [anexo] art. 95 n.º 1 (vigor 1900-01-01). The payment slip goes to the enforcement body of the debtor's domicile or seat when
the tax services must by law collect coercively a receipt they are not competent to assess. -/
def remessa95 (liquidacaoDaCompetenciaDaAT cobrancaCoercivaPelaATNosTermosDaLei : Bool) : Bool :=
  !liquidacaoDaCompetenciaDaAT && cobrancaCoercivaPelaATNosTermosDaLei

/-- Source: DL 433/1999 [anexo] art. 95 n.ºs 2, 3 (vigor 1900-01-01). On day `d`, the debt certificate for coercive collection is drawn if more than
30 days have passed since the notification (registered letter with acknowledgement) and payment was not made in them. -/
def extraiCertidao95 (notificacao d : Nat) (pagamento : Option Nat) : Bool :=
  decide (notificacao + 30 < d) &&
    (match pagamento with
     | some p => decide (notificacao + 30 < p)
     | none => true)

/-! ## Arts. 95-B and 95-C — correction of errors -/

/-- Source: DL 433/1999 [anexo] art. 95-B n.ºs 1, 2 (vigor 1900-01-01). Who may ask, and until when: a taxable person or holder of a legitimate
interest harmed by the error, within 10 days of effective knowledge of the harmful act. -/
def pedidoAdmissivel95B (sujeitoPassivo interesseLegitimo prejudicado : Bool) (conhecimentoEfetivo pedido : Nat) : Bool :=
  (sujeitoPassivo || interesseLegitimo) && prejudicado && decide (pedido ≤ conhecimentoEfetivo + 10)

/-- Form of the request. -/
inductive Forma95B
  | verbal | escrita
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 95-B n.ºs 3, 4 (vigor 1900-01-01). Both forms are valid, in any tax service; a verbal request must be put in
writing by the service that receives it. -/
def reduzirAEscrito95B : Forma95B → Bool
  | .verbal => true
  | .escrita => false

/-- Ground of the request, as far as art. 95-C n.º 5 distinguishes. -/
inductive Fundamento95C
  | erroMaterialOuManifesto | ilegalidadeLiquidacao | inexigibilidadeDivida | outroComMeioProprio
  deriving DecidableEq, Repr

inductive Seguimento95C
  | decide | convidaASubstituirPeloMeioAdequado
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 95-C n.º 5 (vigor 1900-01-01). If the ground has its own procedural means, the taxpayer is invited to use it
instead of this procedure. -/
def seguimento95C : Fundamento95C → Seguimento95C
  | .erroMaterialOuManifesto => .decide
  | _ => .convidaASubstituirPeloMeioAdequado

/-- Source: DL 433/1999 [anexo] art. 95-C n.º 3 (vigor 1900-01-01). Last day to decide the request: 15 days. -/
def decisao95C (pedido : Nat) : Nat := pedido + 15

/-- Means of notification. -/
inductive Notificacao
  | presencial | postalSimples | postalRegistada
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 95-C n.º 6 (vigor 1900-01-01). The decision is notified in person or by ordinary post. -/
def notificacaoPrevista95C : Notificacao → Bool
  | .presencial | .postalSimples => true
  | .postalRegistada => false

/-- Source: DL 433/1999 [anexo] art. 95-C n.º 7 (vigor 1900-01-01). A prior hearing is never required before refusing the request, even if the
general rule (`regraGeralExige`) would require one. -/
def audicaoPrevia95C (indeferimento regraGeralExige : Bool) : Bool := !indeferimento && regraGeralExige

/-! ## Art. 96 — duration of the judicial process -/

/-- The alíneas of art. 97 n.º 1 (there is no alínea k). -/
inductive Alinea97
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 96 n.º 3 (vigor 2001-07-05). Proceedings with the 90-day target: alíneas g), i), j), l) and m) of art. 97 n.º 1. -/
def prazoReduzido96 : Alinea97 → Bool
  | .g | .i | .j | .l | .m => true
  | _ => false

/-- Source: DL 433/1999 [anexo] art. 96 n.ºs 2, 3 (vigor 2001-07-05). Day by which the first-instance decision ending the process should be given:
two years from its start, 90 days for the alíneas of `prazoReduzido96`. The text ("não deve") sets no consequence. -/
def decisaoPrimeiraInstancia96 (x : Alinea97) (instauracao : Date) : Nat :=
  if prazoReduzido96 x then toDays instauracao + 90 else toDays (addYears instauracao 2)

/-! ## Art. 103 — filing of the impugnação and suspensive effect -/

/-- Where the petition is filed. -/
inductive Local103
  | tribunalTributario | servicoPerifericoLocal
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 103 n.ºs 1, 2 (vigor 2019-01-01). Valid place of filing: the competent court, or the local service of the area
where the act counts as done, i.e. of the domicile or seat, of the location of the goods or of the assessment. -/
def localValido103 (l : Local103) (tribunalCompetente areaDomicilioOuSede areaSituacaoBens areaLiquidacao : Bool) : Bool :=
  match l with
  | .tribunalTributario => tribunalCompetente
  | .servicoPerifericoLocal => areaDomicilioOuSede || areaSituacaoBens || areaLiquidacao

/-- Source: DL 433/1999 [anexo] art. 103 n.º 3 (vigor 2019-01-01). Last day for the local service to send the petition to the court: five days after
payment of the initial court fee; nothing to send if it was filed in court. -/
def envioTribunal103 (l : Local103) (pagamentoTaxaJustica : Nat) : Option Nat :=
  match l with
  | .tribunalTributario => none
  | .servicoPerifericoLocal => some (pagamentoTaxaJustica + 5)

/-- How the petition reaches the court or service. -/
inductive Entrega103
  | direta (recebida : Nat)
  | correioRegistado (registo recebida : Nat)

/-- Source: DL 433/1999 [anexo] art. 103 n.º 6 (vigor 2019-01-01). Date of the procedural act: for registered post, the date of registration, not of
reception. -/
def dataAto103 : Entrega103 → Nat
  | .direta r => r
  | .correioRegistado reg _ => reg

/-- Source: DL 433/1999 [anexo] art. 103 n.ºs 4, 5 (vigor 2019-01-01). The impugnação suspends when adequate security is given; security given in the
reclamação graciosa (art. 69 f)) carries over without request or order, subject to a later notification to reinforce it. -/
def efeitoSuspensivo103 (garantiaAdequada garantiaDaReclamacao : Bool) : Bool :=
  garantiaAdequada || garantiaDaReclamacao

/-! ## Arts. 110 to 112 — contestação, administrative file, revocation -/

/-- Source: DL 433/1999 [anexo] art. 110 n.º 1 (vigor 2019-11-16). Last day for the representative of the Fazenda to contest and ask for further
evidence: three months from the notification, unless the final part of art. 112 n.º 5 applies (`revogacaoParcial = some n`, notified on day `n`). -/
def fimContestacao (notificacao : Date) (revogacaoParcial : Option Nat) : Nat :=
  match revogacaoParcial with
  | none => toDays (addMonths notificacao 3)
  | some n => n + 30

/-- Source: DL 433/1999 [anexo] art. 110 n.º 3 (vigor 2019-11-16). Last day to ask the local body for the administrative file: three days. The
request does not affect `fimContestacao`, which does not take it as an input. -/
def pedidoProcesso110 (notificacao : Nat) : Nat := notificacao + 3

/-- Source: DL 433/1999 [anexo] art. 110 n.º 6 (vigor 2019-11-16). Facts taken as confessed because there is no contestação: never. -/
def confissaoPorFaltaDeContestacao (_contestou : Bool) : Bool := false

/-- Source: DL 433/1999 [anexo] art. 110 n.ºs 4, 5 (vigor 2019-11-16). The administrative file goes to the court electronically: with the
contestação, if the services sent it to the representative, or at any time if the judge orders it, even without a contestação. -/
def processoRemetido110 (contestou recebidoDosServicos ordemDoJuiz : Bool) : Bool :=
  (contestou && recebidoDosServicos) || ordemDoJuiz

/-- Source: DL 433/1999 [anexo] art. 111 n.º 1 (vigor 2013-01-01). Last day for the local body to organise the file and send it to the representative:
30 days from the latter's request. -/
def remessaProcesso111 (pedido : Nat) : Nat := pedido + 30

/-- Source: DL 433/1999 [anexo] art. 111 n.º 2 (vigor 2013-01-01). Elements to include: a) the inspection report on the facts, b) the services'
information on the official elements and the rest of the request, c) other documents held and thought useful, which include the file of a
reclamação graciosa on the same act already decided. -/
def processoInstruido111 (informacaoInspecao informacaoServicos outrosDocumentosUteis reclamacaoResolvida
    incluiReclamacao : Bool) : Bool :=
  informacaoInspecao && informacaoServicos && outrosDocumentosUteis && (!reclamacaoResolvida || incluiReclamacao)

/-- Source: DL 433/1999 [anexo] art. 111 n.ºs 3, 4, 5 (vigor 2013-01-01). A reclamação graciosa on the same act (or, n.º 5, the recurso hierárquico of
art. 76 from its decision) is joined to the impugnação if filed before the petition is received, or after it on a different ground. -/
def apensa111 (mesmoActo : Bool) (entrada recepcaoPeticao : Nat) (diversoFundamento : Bool) : Bool :=
  mesmoActo && (decide (entrada < recepcaoPeticao) || (decide (recepcaoPeticao < entrada) && diversoFundamento))

/-- Auxiliary: art. 68 n.º 2 of the CPPT (vigor 2001-07-05), no graciosa once an impugnação with the same ground was filed. -/
def graciosaAdmissivel68 (entrada apresentacaoImpugnacao : Nat) (mesmoFundamento : Bool) : Bool :=
  !(decide (apresentacaoImpugnacao < entrada) && mesmoFundamento)

/-- Every admissible reclamação graciosa on the same act is joined, whichever comes first: the case art. 111 n.º 4 omits
(later, same ground) is the one art. 68 n.º 2 forbids. Moments are assumed distinct. -/
theorem apensacao_completa (entrada apres recep : Nat) (mesmo : Bool) (h1 : apres ≤ recep) (h2 : entrada ≠ recep)
    (h3 : graciosaAdmissivel68 entrada apres mesmo = true) : apensa111 true entrada recep (!mesmo) = true := by
  unfold graciosaAdmissivel68 at h3
  unfold apensa111
  cases mesmo
  · simp; omega
  · simp at h3 ⊢; omega

/-- Source: DL 433/1999 [anexo] art. 112 n.ºs 1, 2 (vigor 2015-01-01). Who may revoke the challenged act, by the value of the case against the alçada
of the first-instance tax court (`CPPT.alcada1` today): regional head up to it, head of the service above it. -/
def competenciaRevogar112 (valor alcada : Nat) : Orgao :=
  if valor ≤ alcada then .perifericoRegional else .dirigenteMaximo

example : competenciaRevogar112 500000 alcada1 = .perifericoRegional := by decide
example : competenciaRevogar112 500001 alcada1 = .dirigenteMaximo := by decide

/-- Source: DL 433/1999 [anexo] art. 112 n.ºs 1, 2 (vigor 2015-01-01). Last day to revoke: the period of art. 111 n.º 1. -/
def fimRevogacao112 (pedidoProcesso : Nat) : Nat := remessaProcesso111 pedidoProcesso

/-- What the impugnante does after being notified of a partial revocation. -/
inductive Reacao112
  | nadaDiz | declaraQueMantem | declaraQueNaoMantem
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 112 n.º 3 (vigor 2015-01-01). After a partial revocation the process goes on if the impugnante is silent or
maintains the impugnação. -/
def prossegue112 : Reacao112 → Bool
  | .nadaDiz | .declaraQueMantem => true
  | .declaraQueNaoMantem => false

/-- Source: DL 433/1999 [anexo] art. 112 n.º 4 (vigor 2015-01-01). Total revocation: last day to notify the representative of the Fazenda, who then
has the process closed. -/
def notificacaoRevogacaoTotal112 (revogacao : Nat) : Nat := revogacao + 3

/-- Source: DL 433/1999 [anexo] art. 112 n.º 3 (vigor 2015-01-01). Partial revocation: last day to notify the impugnante (3 days). -/
def notificacaoImpugnante112 (revogacao : Nat) : Nat := revogacao + 3

/-- Source: DL 433/1999 [anexo] art. 112 n.º 3 (vigor 2015-01-01). Last day for the impugnante to answer (10 days). -/
def fimPronuncia112 (notificacaoImpugnante : Nat) : Nat := notificacaoImpugnante + 10

/-- Source: DL 433/1999 [anexo] art. 112 n.º 5 (vigor 2015-01-01). Last day to notify the representative and send the file: three days after the
declaration is received (`declaracao = some d`) or after the period to answer ends. The period to contest is then 30 days (`fimContestacao`). -/
def notificacaoRevogacaoParcial112 (notificacaoImpugnante : Nat) (declaracao : Option Nat) : Nat :=
  declaracao.getD (fimPronuncia112 notificacaoImpugnante) + 3

/-- If each step of a partial revocation is taken within its period (request for the file `q`, revocation `r`, notice to
the impugnante `i`, declaration or silence, notice to the representative `n`), the 30-day period to contest ends at least
10 days before the three months it replaces: the special rule shortens the period. Nominal counting. -/
theorem contestacao_parcial_mais_curta (t : Date) (ht : ValidDate t) (q r i n : Nat) (decl : Option Nat)
    (hq : q ≤ pedidoProcesso110 (toDays t)) (hr : r ≤ fimRevogacao112 q) (hi : i ≤ notificacaoImpugnante112 r)
    (hd : ∀ d, decl = some d → d ≤ fimPronuncia112 i) (hn : n ≤ notificacaoRevogacaoParcial112 i decl) :
    fimContestacao t (some n) + 10 ≤ fimContestacao t none := by
  have h3 := months3 t ht
  simp only [pedidoProcesso110, fimRevogacao112, remessaProcesso111, notificacaoImpugnante112, fimPronuncia112,
    notificacaoRevogacaoParcial112, fimContestacao] at *
  cases decl with
  | none => simp only [Option.getD_none] at hn; omega
  | some d => have := hd d rfl; simp only [Option.getD_some] at hn; omega

/-! ## Arts. 115, 116, 120 — evidence and final arguments -/

/-- Source: DL 433/1999 [anexo] art. 115 n.ºs 2, 3 (vigor 1900-01-01). Official information has probative force only if duly reasoned on objective
criteria; its content is always notified to the impugnante once joined (first component: force; second: duty to notify). -/
def informacaoOficial115 (fundamentada criteriosObjetivos junta : Bool) : Bool × Bool :=
  (fundamentada && criteriosObjetivos, junta)

/-- Source: DL 433/1999 [anexo] art. 115 n.º 4 (vigor 1900-01-01). Challenging the genuineness of a document, or asking to compare the copy or
certificate with its source, on day `d`: within 10 days of its presentation or joining to the file. -/
def genuinidadeTempestiva115 (apresentacaoOuJuncao d : Nat) : Bool := decide (d ≤ apresentacaoOuJuncao + 10)

/-- How expert evidence comes to be ordered. -/
inductive Iniciativa116
  | oficiosa
  | impugnanteNaPeticao
  | fazendaNaContestacao
  /-- request of a party on day `d`, the official information having been notified on day `notif` -/
  | aposInformacoesOficiais (peloImpugnante : Bool) (notif d : Nat)

/-- Source: DL 433/1999 [anexo] art. 116 n.ºs 2, 3 (vigor 2001-07-05). Timely initiative: of the court, in the petition, in the contestação, or
within 20 days of the notification of the official information. -/
def iniciativaTempestiva116 : Iniciativa116 → Bool
  | .aposInformacoesOficiais _ notif d => decide (d ≤ notif + 20)
  | _ => true

/-- Source: DL 433/1999 [anexo] art. 116 n.ºs 1, 2, 3 (vigor 2001-07-05). Expert evidence is taken if the judge finds the opinion of specialists
necessary and the initiative is timely. -/
def periciaOrdenada116 (juizEntendeNecessaria : Bool) (i : Iniciativa116) : Bool :=
  juizEntendeNecessaria && iniciativaTempestiva116 i

/-- Who bears the expense in advance. -/
inductive Adianta116
  | tribunal | impugnante
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 116 n.ºs 5, 6 (vigor 2001-07-05). The impugnante pays in advance (amount fixed by the judge) what it asked for;
the court advances the rest. Both enter the final costs. -/
def adiantamento116 : Iniciativa116 → Adianta116
  | .impugnanteNaPeticao => .impugnante
  | .aposInformacoesOficiais true _ _ => .impugnante
  | _ => .tribunal

/-- Source: DL 433/1999 [anexo] art. 120 n.º 1 (vigor 2019-11-16). The parties are notified for written arguments when evidence outside the
administrative file was produced, or when the court finds it necessary. -/
def haAlegacoes120 (provaForaDoProcessoAdministrativo tribunalEntendeNecessario : Bool) : Bool :=
  provaForaDoProcessoAdministrativo || tribunalEntendeNecessario

/-- Source: DL 433/1999 [anexo] art. 120 n.ºs 1, 2 (vigor 2019-11-16). End of the period for arguments, the same for both parties: `dias`, fixed by the
court, must be between 10 and 30 (`none` if not); if the parties waive the period there is nothing to wait for. -/
def fimAlegacoes120 (notificacao dias : Nat) (partesPrescindem : Bool) : Option Nat :=
  if 10 ≤ dias ∧ dias ≤ 30 then some (if partesPrescindem then notificacao else notificacao + dias) else none

/-! ## Arts. 126 and 127 — judgment and incidents -/

/-- Those to whom the judgment is notified. -/
inductive Destinatario126
  | ministerioPublico | impugnante | representanteFazenda
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 126 (vigor 1900-01-01). The judgment is notified within 10 days to all three recipients: `notificado x` is the
day of each notification. -/
def sentencaBemNotificada126 (sentenca : Nat) (notificado : Destinatario126 → Option Nat) : Bool :=
  [Destinatario126.ministerioPublico, .impugnante, .representanteFazenda].all fun x =>
    match notificado x with
    | some d => decide (d ≤ sentenca + 10)
    | none => false

/-- Incidents, as far as art. 127 distinguishes. -/
inductive Incidente127
  | assistencia | habilitacao | apoioJudiciario | outro
  deriving DecidableEq, Repr

/-- Source: DL 433/1999 [anexo] art. 127 n.º 1 (vigor 1900-01-01). Incidents admitted in the impugnação. -/
def incidenteAdmitido127 : Incidente127 → Bool
  | .outro => false
  | _ => true

/-- Source: DL 433/1999 [anexo] art. 127 n.º 2 (vigor 1900-01-01). Last day to answer the incident: 15 days. -/
def respostaIncidente127 (notificacao : Nat) : Nat := notificacao + 15

/-- Source: DL 433/1999 [anexo] art. 127 n.º 3 (vigor 1900-01-01). The incident may be decided only after the Ministério Público has given its view. -/
def podeDecidirIncidente127 (i : Incidente127) (mpPronunciouSe : Bool) : Bool := incidenteAdmitido127 i && mpPronunciouSe

/-! ## Arts. 131 and 132 — self-assessment and withholding -/

/-- Source: DL 433/1999 [anexo] art. 131 n.ºs 1, 3 (vigor 2015-01-01). An impugnação for error in the self-assessment needs a prior reclamação graciosa,
except when only law is at issue and the self-assessment followed generic guidance of the tax administration. -/
def reclamacaoNecessaria131 (exclusivamenteDireito segundoOrientacoesGenericas : Bool) : Bool :=
  !(exclusivamenteDireito && segundoOrientacoesGenericas)

/-- Source: DL 433/1999 [anexo] art. 131 n.º 1 (vigor 2015-01-01). Last day of that reclamação, to the regional head: 2 years after the filing of the
return. -/
def fimReclamacao131 (apresentacaoDeclaracao : Date) : Nat := toDays (addYears apresentacaoDeclaracao 2)

/-- Auxiliary: art. 102 n.º 1 of the CPPT (vigor 2015-01-01), three months to file the impugnação directly. -/
def fimImpugnacaoDireta (facto : Date) : Nat := shiftCourt (toDays (addMonths facto 3))

/-- The three months end on a holiday, 25 April 2025: the last day is Monday the 28th. -/
example : fimImpugnacaoDireta ⟨2025, 1, 25⟩ = toDays ⟨2025, 4, 28⟩ := by decide +kernel

/-- Last day of the first step of the route to court against a self-assessment: the necessary reclamação, or the direct
impugnação when art. 131 n.º 3 applies. `facto` is the event of art. 102 n.º 1. An optional reclamação is not modelled. -/
def primeiroPasso131 (direito orientacoes : Bool) (apresentacao facto : Date) : Nat :=
  if reclamacaoNecessaria131 direito orientacoes then fimReclamacao131 apresentacao else fimImpugnacaoDireta facto

/-- With the period of art. 102 starting no later than `k` days after the return is filed, the direct impugnação of
the exempt taxpayer must be filed at least `571 - k` days before the necessary reclamação of the
other one ends. The figure counts a shift of the first end by up to 64 days, more than the judicial
holidays give. -/
theorem dispensa131_encurta_571_dias (ap facto : Date) (hf : ValidDate facto)
    (ha : ValidDate ap) (k : Nat)
    (hk : toDays facto ≤ toDays ap + k) (b : Bool) :
    primeiroPasso131 true true ap facto + 571 ≤ primeiroPasso131 false b ap facto + k := by
  have h3 := months3 facto hf
  have hs := shiftCourt_le (toDays (addMonths facto 3))
  have hg : toDays ap + 727 ≤ toDays (addYears ap 2) := by
    have hy := Law.LGT.Deadlines.toDays_addYears_gap ap 0 2 ha.1
    have h0 : addYears ap 0 = ap := by
      have hd := ha.2.2.2.2
      simp [addYears, Nat.min_eq_left hd]
    rw [h0] at hy
    simp only [Nat.zero_add] at hy
    omega
  simp [primeiroPasso131, reclamacaoNecessaria131, fimReclamacao131, fimImpugnacaoDireta]
  omega

/-- Source: DL 433/1999 [anexo] art. 132 n.º 2 (vigor 2015-01-01). Excess delivered is deducted from the following deliveries of the same kind due in the
year of the undue payment. Result: what is still to be delivered each time, and the excess left uncorrected. -/
def descontar132 : Nat → List Nat → List Nat × Nat
  | excesso, [] => ([], excesso)
  | excesso, e :: l =>
    let r := descontar132 (excesso - e) l
    ((e - excesso) :: r.1, r.2)

/-- The correction within the year fails, and the reclamação of n.º 3 is needed, exactly for the part of the excess above
the sum of the later deliveries of that year; an excess in the last delivery of the year is never corrected by n.º 2. -/
theorem excesso_por_corrigir132 (x : Nat) (l : List Nat) : (descontar132 x l).2 = x - l.sum := by
  induction l generalizing x with
  | nil => simp [descontar132]
  | cons e l ih => simp [descontar132, ih]; omega

/-- Who challenges the withholding. -/
inductive Impugnante132
  /-- the withholding agent; `entregue`, `retido`: tax delivered and withheld; `entregasSeguintes`: later ones of the year -/
  | substituto (entregue retido : Nat) (entregasSeguintes : List Nat)
  /-- the person who suffered the withholding; `porConta`: mere payment on account of the final tax -/
  | substituido (porConta : Bool)

/-- Source: DL 433/1999 [anexo] art. 132 n.ºs 1, 2, 3, 4 (vigor 2015-01-01). Whether the reclamação graciosa that precedes the impugnação is open to the
person: to the agent for tax delivered above the tax withheld that could not be corrected in the year; to the person taxed unless the
withholding is a mere payment on account. -/
def podeReclamar132 : Impugnante132 → Bool
  | .substituto entregue retido seg => decide (0 < (descontar132 (entregue - retido) seg).2)
  | .substituido porConta => !porConta

/-- Source: DL 433/1999 [anexo] art. 132 n.ºs 3, 4 (vigor 2015-01-01). Last day of that reclamação, for agent and person taxed alike: 2 years from the end
of the year of the undue payment. -/
def fimReclamacao132 (pagamentoIndevido : Date) : Date := addYears ⟨pagamentoIndevido.y, 12, 31⟩ 2

/-- Source: DL 433/1999 [anexo] art. 132 n.ºs 3, 6 (vigor 2015-01-01). The reclamação is a condition of the impugnação, with the exception of art. 131
n.º 3 (only law at issue, withholding according to generic guidance). -/
def reclamacaoNecessaria132 (exclusivamenteDireito segundoOrientacoesGenericas : Bool) : Bool :=
  reclamacaoNecessaria131 exclusivamenteDireito segundoOrientacoesGenericas

/-! ## Art. 134 — patrimonial values -/

/-- Source: DL 433/1999 [anexo] art. 134 n.ºs 1, 2, 7 (vigor 2019-11-16). Impugnação, on day `d`, of an act fixing a patrimonial value: any illegality
(breach of legal formalities, or error of fact or law in the fixing), within three months of the notification, the administrative means of the
valuation procedure being exhausted. -/
def podeImpugnarValor134 (notificacao : Date) (d : Nat)
    (pretericaoFormalidades erroFactoOuDireito outraIlegalidade meiosGraciososEsgotados : Bool) :
    Bool :=
  (pretericaoFormalidades || erroFactoOuDireito || outraIlegalidade) && meiosGraciososEsgotados
    && decide (d ≤ shiftCourt (toDays (addMonths notificacao 3)))

/-- The three months end on a holiday, 25 April 2025: the last day is Monday the 28th. -/
example : [⟨2025, 4, 28⟩, ⟨2025, 4, 29⟩].map (fun d : Date =>
    podeImpugnarValor134 ⟨2025, 1, 25⟩ d.toDays true false false true) = [true, false] := by
  decide +kernel

/-- Source: DL 433/1999 [anexo] art. 134 n.ºs 3, 6 (vigor 2019-11-16). Day from which the 30 days run for an incorrect entry in the matriz: the
notified refusal of the correction, if within 90 days of the request, or else the end of those 90 days. -/
def inicio134_3 (pedido : Nat) (recusa : Option Nat) : Nat :=
  match recusa with
  | some r => if r ≤ pedido + 90 then r else pedido + 90
  | none => pedido + 90

/-- Second reading of the same: a refusal always starts the 30 days, even one notified after the 90 days. -/
def inicio134_3R2 (pedido : Nat) (recusa : Option Nat) : Nat := recusa.getD (pedido + 90)

/-- Source: DL 433/1999 [anexo] art. 134 n.ºs 3, 5, 6, 7 (vigor 2019-11-16). Impugnação, on day `d`, of an incorrect entry: only after a request for
correction (`pedido = none`: none made; it may be made at any time), refused or unanswered for 90 days, within 30 days of that. -/
def podeImpugnarInscricao134 (pedido : Option Nat) (recusa : Option Nat) (d : Nat)
    (meiosGraciososEsgotados : Bool) : Bool :=
  match pedido with
  | none => false
  | some p =>
    let i := inicio134_3 p recusa
    let aberto := match recusa with
      | some r => decide (r ≤ d) || decide (p + 90 < d)
      | none => decide (p + 90 < d)
    meiosGraciososEsgotados && aberto && decide (d ≤ shiftCourt (i + 30))

/-- The 30 days from a refusal end on a holiday, 25 April 2025: the last day is Monday the 28th. -/
example : [⟨2025, 4, 28⟩, ⟨2025, 4, 29⟩].map (fun d : Date =>
    podeImpugnarInscricao134 (some (toDays ⟨2025, 3, 3⟩)) (some (toDays ⟨2025, 3, 26⟩))
      d.toDays true) = [true, false] := by
  decide +kernel

/-- The two readings differ exactly when the refusal is notified after the 90 days; the second then always ends later. -/
theorem leituras134 (p : Nat) (recusa : Option Nat) :
    inicio134_3 p recusa ≤ inicio134_3R2 p recusa ∧
    (inicio134_3 p recusa ≠ inicio134_3R2 p recusa ↔ ∃ r, recusa = some r ∧ p + 90 < r) := by
  cases recusa with
  | none => simp [inicio134_3, inicio134_3R2]
  | some r =>
    simp only [inicio134_3, inicio134_3R2, Option.getD_some, Option.some.injEq, exists_eq_left']
    split <;> omega

/-- Source: DL 433/1999 [anexo] art. 134 n.º 4 (vigor 2019-11-16). To the impugnação of n.º 3 applies art. 111 n.º 3: a graciosa on the same act filed
before the petition is received is joined to it. -/
def apensa134 (mesmoActo : Bool) (entrada recepcaoPeticao : Nat) : Bool :=
  mesmoActo && decide (entrada < recepcaoPeticao)

/-- Source: DL 433/1999 [anexo] art. 134 n.º 7 (vigor 2019-11-16). Suspensive effect of an impugnação: that of art. 103, but never for those of art. 134,
even with security. -/
def efeitoSuspensivo (doArtigo134 garantiaAdequada garantiaDaReclamacao : Bool) : Bool :=
  !doArtigo134 && efeitoSuspensivo103 garantiaAdequada garantiaDaReclamacao

end Law.Acts.DL_433_1999.P002
