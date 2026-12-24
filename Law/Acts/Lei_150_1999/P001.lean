import Law.Common
import Law.Prazos.Auxiliares
import Law.Civil.GeralObrigacoes
import Law.IRC.Regimes
import Law.Fiscal.Selo

/-!
# Código do Imposto do Selo (Lei 150/1999, anexo): declarations, assessment, limitation, compensation

## Validity
Three articles of this module are revoked, although the DB prints them as in force. For them the
module formalizes the text before the revocation.
* Art. 50: Lei 64-B/2011 [decreto] art. 131, from 2012-01-01 (art. 215).
* Art. 51: Lei 119/2019 art. 25 g). That law is in force since 2019-10-01 and the changes to this
  Code have effect from 2020-01-01 (art. 26). For the periods before the monthly declaration of
  52-A came into force, where the compensation of 51 is not possible («caso não seja possível»),
  art. 24 n.º 1 requires a reclamação graciosa within two years of that date.
* Art. 66: Lei 3-B/2010 [decreto] art. 99 n.º 1, from 2010-04-29 (art. 176).

## Articles formalized
26, 28, 33, 34, 35, 39, 50, 51, 52-A, 53, 55, 57, 62, 63-B, 65, 66, 69, 70, 70-A.
None triaged. Rates, valuation and payment of the tax are in `Law.Fiscal.Selo`.

## Units and dates
Money is integer cents. Periods of months and years end as in `Law.Civil.GeralObrigacoes.addMonths`;
ends of months and "day 20 of the following month" come from `Law.IRC.Regimes`. Periods in days count
from the day after the event (`Date.addDays`). Moving a term that ends on a non-working day is
modelled only in 70 n.º 2.

## Readings chosen
* 26 n.º 5: "os prazos" is applied to any period of the article through `prorrogado`.
* 26 n.º 11 with 28 n.º 1: an exempt donee is "não abrangido" when none of the goods received has to be
  listed under 28 n.º 1.
* 33 n.º 3: the reference to artigo 44.º n.º 2 of the CIMT is read as: the tax is annulled by one eighth
  for each complete year missing to eight, and the rest subsists.
* 35 n.º 2: the January certificate is due in a year if the suspension was requested before that year
  and the case is still pending after 31 January.
* 39: LGT 46 suspensions apply to the eight-year period too, since n.º 1 replaces only its length; days
  that count under both n.º 3 and LGT 46 must be entered once. The LGT 45 period is an input. If a
  delivery to an absentee (n.º 2) and a private document (n.º 4) concur, n.º 4 is followed; if a delivery
  to an absentee and a loss of exemption concur, the delivery (n.º 2) is followed.
* 50 n.º 1: "pago nos últimos quatro anos" is counted back from the reference date given as input,
  because the text does not say whether that is the request or the order.
* 52-A n.º 3 has no rule for a change that leaves the tax equal: the function returns `none`.
* 53 n.º 4: "quando obrigados à liquidação e entrega" qualifies both the entities and the public services.
* 53 n.º 5 and 62 n.º 2 do not say when the period starts: the start is an input (53), or the date the
  inventory is closed (62).
* 70 n.º 2: the end of the period to sue passes from a Sunday, a holiday or the judicial holidays
  (Código Civil, arts. 279 e) and 296). The other reading: the application may be filed during the
  judicial holidays, so they are not equated to Sundays.
* 65 n.º 4: the months from the start of activity to the year end are counted with or without the starting
  month (`mesesComInicio`, `mesesSemInicio`); see `letras_leituras`.

## Notes (not findings)
* `compensacao_fechada_antes_do_prazo`: not a finding, because the law that wrote 52-A n.º 3 also
  revoked 51 (see Validity). 51 n.º 3 gives two years to compensate, but 51 n.º 4 requires
  evidence "nos termos da alínea d) do n.º 3 do artigo 53.º", and that alínea now records only changes
  made by the substitute declaration of 52-A n.º 3, which closes after one year when the tax goes down.
  In the 2003 republication (DL 287/2003 [anexo3] art. 53) alínea d) was "O valor do imposto compensado".
  It depends on reading 51 n.º 4 as requiring exactly the entry of alínea d); if any clear accounting
  entry of the compensation is enough, the two years are fully usable.
* `sem_verba_de_entradas_de_capital`: not a finding, because Lei 3-B/2010 art. 99 revoked both 66
  (n.º 1) and verba 26 of the Tabela (n.º 2; "Entradas de capital" in DL 287/2003 [anexo3]). 66
  defined "entradas de capital" and "constituição de sociedades de capitais" for the Code, and no
  other article of the Code uses these terms.

## Findings
* `isencao_perdida_ja_caducada`: 39 n.º 4, read literally, also replaces the starting point "data em que
  a isenção ficou sem efeito" for acts made by authenticated private document, so the right to assess
  may have lapsed before the exemption is lost. It depends on that reading and on no suspension applying
  (LGT 46 n.º 2 c) suspends the period for benefits subject to a condition). It does not arise for the
  exemption of 7.º-A, lost under CIMT 11 n.º 8 by facts within six years of the acquisition.

## Left out
26 n.º 2 (contents of the form) and the place of delivery in n.º 3; 28 n.º 4's link to the sealing
procedure of 29; 33 n.º 1 (order of the procedure) and the LGT 38 reservation in n.º 2; 52-A n.os 1 and 4
(contents; no extension of complaint periods); 55, final part; 62 contents; 63-B n.os 2 to 5 (exchange of
data, protocol, security); 65 n.os 1, 2, 5 to 9 (form, printers, numbering, register); 69 n.º 3; for 70,
the parts of CIMT 55 on the Ministério Público and on information to municipalities.
-/

namespace Law.Acts.Lei_150_1999.P001
open Law Law.Date Law.Civil.GeralObrigacoes
open Law.IRC.Regimes (lastDayMonthAfter dayOfMonthAfter mIdx)
open Law.Prazos (passaFimEmJuizo)

/-- `n` extra days; no change when `n = 0`. -/
def acrescer (t : Date) (n : Nat) : Date := if n = 0 then t else addDays t n

/-! ## Artigos 26.º and 28.º: participation of gratuitous transfers -/

inductive Origem
  | doacao | sucessao | usucapiao | outroActo
  deriving DecidableEq, Repr

/-- An asset received, by the categories that matter in artigo 28.º n.º 1. -/
structure Bem where
  /-- Assets and rights mentioned in artigo 10.º of the CIRS. -/
  art10CIRS : Bool
  /-- Subject to registo, matrícula or inscrição. -/
  registo : Bool
  /-- Cash, even if deposited in a bank account. -/
  monetario : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 28 n.º 1 (vigor 2007-08-02). Whether the beneficiary must list an asset: every asset when not exempt; when exempt only CIRS-10 assets, registrable assets and cash, the cash being left out for donations to exempt beneficiaries. -/
def Bem.aRelacionar (origem : Origem) (isento : Bool) (b : Bem) : Bool :=
  !isento || b.art10CIRS || b.registo || (b.monetario && origem != .doacao)

structure Transmissao where
  origem : Origem
  /-- The transfer is subject to the tax (exempt transfers are subject). -/
  sujeita : Bool
  /-- The beneficiary is exempt. -/
  isento : Bool
  bens : List Bem
  /-- The cabeça-de-casal had the data and identified this beneficiary (n.º 4). -/
  identificadoPeloCabeca : Bool

inductive Papel
  | cabecaDeCasal | beneficiario
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 26 n.os 1, 4 and 11 (vigor 2012-01-01). Who must file: the cabeça-de-casal of a succession, and each beneficiary unless the cabeça-de-casal identified them or they are exempt donees with nothing to list under 28 n.º 1. -/
def Transmissao.deveParticipar (t : Transmissao) : Papel → Bool
  | .cabecaDeCasal => t.sujeita && t.origem == .sucessao
  | .beneficiario => t.sujeita
      && !(t.origem == .sucessao && t.identificadoPeloCabeca)
      && !(t.origem == .doacao && t.isento && !t.bens.any (Bem.aRelacionar t.origem t.isento))

/-- Source: Lei 150/1999 [anexo] art. 26 n.º 3 (vigor 2012-01-01). Last day to file: end of the third month after the one in which the tax obligation arose (artigo 5.º, e.g. the opening of the succession). -/
def limiteParticipacao (nascimento : Date) : Date := lastDayMonthAfter nascimento 3

/-- Source: Lei 150/1999 [anexo] art. 26 n.º 5 (vigor 2012-01-01). A period is extended only if a justified reason is alleged and proved and the chefe de finanças grants it ("pode"), by the days granted, at most 60. -/
def prorrogado (prazo : Date) (motivoProvado concedido : Bool) (dias : Nat) : Date :=
  if motivoProvado && concedido then acrescer prazo (min dias 60) else prazo

/-- Source: Lei 150/1999 [anexo] art. 26 n.º 9 (vigor 2012-01-01). If at the end of the filing period an heir or legatee holds estate assets that the cabeça-de-casal did not list, the holder must describe them in the following 30 days; otherwise no duty. -/
def limiteDescricaoPeloPossuidor (termo : Date) (naPosse relacionadoPeloCabeca : Bool) : Option Date :=
  if naPosse && !relacionadoPeloCabeca then some (addDays termo 30) else none

/-- Documents of artigo 26.º n.º 6, by alínea. -/
inductive Documento
  /-- a) certificate of the will -/
  | a
  /-- b) certificate of the deed of donation, or of partition if already made -/
  | b
  /-- c) final judgment, or notarial deed, that justified the acquisition -/
  | c
  /-- d) CMVM or IGCP certificate of the quotation, or of the value under artigo 15.º -/
  | d
  /-- e) CMVM certificate that the shares have no official quotation, with nominal value -/
  | e
  /-- f) extract of the last balance sheet and declaration of the company -/
  | f
  /-- g) that declaration and the last or the liquidation balance sheet -/
  | g
  /-- h) declaration of each cooperative with the nominal value -/
  | h
  /-- i) proof that the shares give a right only to profits, with the dividend of two years -/
  | i
  /-- j) balance sheet, company contract or inventory of the establishment (see `alternativasJ`) -/
  | j
  /-- l) proof of the cash; for bank deposits, with the movements of the last 60 days -/
  | l
  /-- m) proof of the liabilities of artigo 20.º -/
  | m
  deriving DecidableEq, Repr

structure Conteudo where
  testamento : Bool
  escrituraDoacaoOuPartilha : Bool
  justificacao : Bool
  titulosCotadosOuComValorCertificado : Bool
  accoesSemCotacao : Bool
  /-- The formula of artigo 15.º n.º 3 a) applies. -/
  formulaArt15 : Bool
  /-- Artigo 15.º n.º 4 a): company liquidated or partitioned. -/
  sociedadeLiquidada : Bool
  /-- Artigo 15.º n.º 4 b). -/
  titulosCooperativas : Bool
  /-- Artigo 15.º n.º 4 c). -/
  accoesSoLucros : Bool
  estabelecimento : Bool
  valoresMonetarios : Bool
  passivo : Bool

/-- Source: Lei 150/1999 [anexo] art. 26 n.º 6 (vigor 2012-01-01). The case in which each document is required. -/
def Conteudo.exige (c : Conteudo) : Documento → Bool
  | .a => c.testamento
  | .b => c.escrituraDoacaoOuPartilha
  | .c => c.justificacao
  | .d => c.titulosCotadosOuComValorCertificado
  | .e => c.accoesSemCotacao
  | .f => c.formulaArt15
  | .g => c.sociedadeLiquidada
  | .h => c.titulosCooperativas
  | .i => c.accoesSoLucros
  | .j => c.estabelecimento
  | .l => c.valoresMonetarios
  | .m => c.passivo

/-- Source: Lei 150/1999 [anexo] art. 26 n.º 6, opening words (vigor 2012-01-01). A document must be attached if its case occurs and its information is not already known to the tax authority through the annual accounting and tax declaration (`conhecidoPelaIES`). -/
def deveJuntar (c : Conteudo) (conhecidoPelaIES : Documento → Bool) (doc : Documento) : Bool :=
  c.exige doc && !conhecidoPelaIES doc

inductive DocumentoJ
  | balanco | contratoSocial | inventario
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 26 n.º 6 j) (vigor 2012-01-01). Documents accepted for an establishment: the last or liquidation balance sheet if there is one, the company contract where relevant (or the Diário da República that published it), and the inventory of artigo 16.º n.º 1 only if there is no balance sheet. -/
def alternativasJ (haBalanco contratoReleva : Bool) : List DocumentoJ :=
  (if haBalanco then [.balanco] else []) ++ (if contratoReleva then [.contratoSocial] else [])
    ++ (if haBalanco then [] else [.inventario])

/-- Source: Lei 150/1999 [anexo] art. 26 n.º 10 (vigor 2012-01-01). Documents that must bear the authenticated signature of whoever represents the company when they are issued. -/
def Documento.assinaturaReconhecida : Documento → Bool
  | .f | .g | .j => true
  | _ => false

/-- Who can be notified to supply a missing document. -/
inductive Terceiro
  /-- A third party holding the will. -/
  | detentorDoTestamento
  /-- Directors, managers, liquidators or administrators of the insolvent estate; `impossibilidadeProvada`:
  the parties alleged and proved that they cannot obtain the balance sheet extract or inventory or the
  declarations of alíneas f) to h). -/
  | responsaveisDaEmpresa (impossibilidadeProvada : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 26 n.os 7 and 8 (vigor 2012-01-01). The notified third party has 15 days to supply the will or the company documents; the company is notified only once the impossibility is proved. -/
def limiteTerceiro (notificacao : Date) : Terceiro → Option Date
  | .detentorDoTestamento => some (addDays notificacao 15)
  | .responsaveisDaEmpresa p => if p then some (addDays notificacao 15) else none

/-- Answer to the notification of artigo 28.º n.º 3. -/
inductive Resposta
  | emCurso | supriu | naoSupriu
  deriving DecidableEq, Repr

inductive Passo
  /-- No official assessment under n.º 2. -/
  | nenhum
  /-- The offender must first be notified to file or correct. -/
  | notificar
  /-- The period set is outside 10 to 30 days. -/
  | prazoIlegal
  | aguardar
  /-- Assessment on the participation filed or corrected. -/
  | liquidarComParticipacao
  /-- All the goods are taken as concealed; assessment on the available information. -/
  | sonegadosLiquidarComInformacaoDisponivel
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 28 n.os 2 to 4 (vigor 2007-08-02). Official assessment: if no participation was filed, or it has omissions or errors, and the chefe de finanças learns of the transfer, he notifies first, with a period of 10 to 30 days; if the failure persists the goods are held concealed and the tax is assessed on the information available. `notificacao` is the period set and the answer. -/
def oficioso (faltaOuInexacta conhecimento : Bool) (notificacao : Option (Nat × Resposta)) : Passo :=
  if faltaOuInexacta && conhecimento then
    match notificacao with
    | none => .notificar
    | some (dias, r) =>
      if 10 ≤ dias ∧ dias ≤ 30 then
        match r with
        | .emCurso => .aguardar
        | .supriu => .liquidarComParticipacao
        | .naoSupriu => .sonegadosLiquidarComInformacaoDisponivel
      else .prazoIlegal
  else .nenhum

/-- Cash that is neither a CIRS-10 asset nor registrable. -/
def dinheiro : Bem := ⟨false, false, true⟩

/-- A gift only of cash to an exempt beneficiary (spouse, descendant, ascendant …) never has to be filed,
whatever the number of sums; the same cash inherited by the same person has to be, unless the
cabeça-de-casal identified the heir. -/
theorem dinheiro_doado_vs_herdado (n : Nat) (idt : Bool) :
    (Transmissao.mk .doacao true true (List.replicate n dinheiro) idt).deveParticipar .beneficiario = false ∧
    (Transmissao.mk .sucessao true true (List.replicate n dinheiro) idt).deveParticipar .beneficiario = !idt := by
  constructor
  · have : (List.replicate n dinheiro).any (Bem.aRelacionar .doacao true) = false := by
      rw [List.any_eq_false]
      intro x hx
      rw [(List.mem_replicate.mp hx).2]; decide
    simp [Transmissao.deveParticipar, this]
  · cases idt <;> simp [Transmissao.deveParticipar] <;> decide

/-! ## Artigo 33.º: assessment by the services -/

/-- Source: Lei 150/1999 [anexo] art. 33 n.º 2 (vigor 2007-01-01). Given an act or contract capable of effecting a transfer, the chefe de finanças may refrain from assessing only if a competent court has held it invalid or ineffective; his own opinion that it is invalid is not enough. -/
def podeAbsterSe (actoSusceptivelDeTransmitir julgadoInvalidoOuIneficaz : Bool) : Bool :=
  !actoSusceptivelDeTransmitir || julgadoInvalidoOuIneficaz

/-- Complete years missing to eight when possession taken on `tradicao` is given up on `abandono`. -/
def anosCompletosEmFalta (tradicao abandono : Date) : Nat :=
  ((List.range 8).filter fun k => decide (addYears abandono (k + 1) ≤ addYears tradicao 8)).length

/-- Source: Lei 150/1999 [anexo] art. 33 n.º 3 (vigor 2007-01-01), with DL 287/2003 [anexo2] art. 44 n.º 2. Eight times the tax that subsists on goods delivered or enjoyed although the act was held invalid: the tax less one eighth for each complete year missing to eight. `posse`: dates of delivery and abandonment; `none` if there was no delivery or enjoyment. -/
def subsisteX8 (imposto : Cents) (posse : Option (Date × Date)) : Int :=
  match posse with
  | none => 0
  | some (t, a) => 8 * imposto - imposto * (anosCompletosEmFalta t a : Int)

/-- Source: Lei 150/1999 [anexo] art. 33 n.º 4 (vigor 2007-01-01). On gratuitous transfers assessed by the services, an assessment, additional ones included, is made only if its amount is not below 10 euros. -/
def procedeLiquidacao (quantitativo : Cents) : Bool := decide (1000 ≤ quantitativo)

theorem anosCompletosEmFalta_le (t a : Date) : anosCompletosEmFalta t a ≤ 8 := by
  have := List.length_filter_le (fun k => decide (addYears a (k + 1) ≤ addYears t 8)) (List.range 8)
  simpa [anosCompletosEmFalta] using this

/-- What subsists is never negative nor more than the original tax. -/
theorem subsiste_limites (i : Cents) (hi : 0 ≤ i) (p : Option (Date × Date)) :
    0 ≤ subsisteX8 i p ∧ subsisteX8 i p ≤ 8 * i := by
  cases p with
  | none => simp only [subsisteX8, Cents] at *; omega
  | some q =>
    obtain ⟨t, a⟩ := q
    have h := anosCompletosEmFalta_le t a
    have h1 : i * (anosCompletosEmFalta t a : Int) ≤ i * 8 :=
      Int.mul_le_mul_of_nonneg_left (by omega) hi
    have h2 : 0 ≤ i * (anosCompletosEmFalta t a : Int) := Int.mul_nonneg hi (by omega)
    simp only [subsisteX8, Cents] at *; omega

/-! ## Artigos 34.º and 35.º: suspension of the assessment -/

inductive Requerente
  | cabecaDeCasal | testamenteiro | donatario | outro
  deriving DecidableEq, Repr

inductive Causa
  /-- Litigation about the quality of heir, or the validity or object of the transfer. -/
  | litigio (pendente : Bool)
  /-- Expropriation of goods of the estate or donation. -/
  | expropriacao (pendente : Bool)
  /-- Action to demand debts owed to the estate or donation. -/
  | accaoDividasActivas (pendente : Bool)
  /-- Insolvency or bankruptcy of the debtors, pending or already run. -/
  | insolvenciaDevedores (pendente jaCorreu : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 34 n.º 1 (vigor 2004-01-01). Grounds for suspension in litigation and expropriation: the case must be pending. -/
def Causa.fundamento34 : Causa → Bool
  | .litigio p | .expropriacao p => p
  | _ => false

/-- Source: Lei 150/1999 [anexo] art. 35 n.º 1 (vigor 2004-01-01). Grounds for suspension on debts owed to the estate: pending action, or insolvency of the debtors that is pending or has already run. -/
def Causa.fundamento35 : Causa → Bool
  | .accaoDividasActivas p => p
  | .insolvenciaDevedores p c => p || c
  | _ => false

/-- Source: Lei 150/1999 [anexo] art. 34 n.º 1 and art. 35 n.º 1 (vigor 2004-01-01). The cabeça-de-casal, the testamenteiro or the donees may request the suspension at any time, with a certificate of the state of the case. -/
def podeRequererSuspensao (r : Requerente) (c : Causa) (certidao : Bool) : Bool :=
  r != .outro && (c.fundamento34 || c.fundamento35) && certidao

/-- Source: Lei 150/1999 [anexo] art. 34 n.º 2 (vigor 2004-01-01). Splits the goods: the suspension covers only those in dispute (first list) and the assessment continues for the others. -/
def ambitoSuspensao {α : Type} (emLitigio : α → Bool) (bens : List α) : List α × List α :=
  bens.partition emLitigio

/-- Source: Lei 150/1999 [anexo] art. 34 n.º 3 (vigor 2004-01-01). The parties declare the final judgment, with a certificate, within 30 days of its becoming final; the assessment then proceeds or is reformed. -/
def limiteDeclararTransito (transito : Date) : Date := addDays transito 30

/-- Source: Lei 150/1999 [anexo] art. 35 n.º 2 (vigor 2004-01-01). Last day for the new certificate in year `ano` (31 January), due while the case lasts; `none` if the suspension was not requested before that year or the case ended by 31 January. -/
def certidaoAnual (pedido : Date) (fimDoProcesso : Option Date) (ano : Nat) : Option Date :=
  if pedido < ⟨ano, 1, 1⟩ ∧ (∀ f ∈ fimDoProcesso, (⟨ano, 1, 31⟩ : Date) < f) then some ⟨ano, 1, 31⟩ else none

/-- Source: Lei 150/1999 [anexo] art. 35 n.º 3 (vigor 2004-01-01). Each receipt, total or partial, must be declared within 30 days, and the assessment is made on the amount received: pairs (last day to declare, amount). -/
def declaracoesDeRecebimento (recebimentos : List (Date × Cents)) : List (Date × Cents) :=
  recebimentos.map fun r => (addDays r.1 30, r.2)

/-! ## Artigo 39.º: limitation of the right to assess -/

structure Factos39 where
  /-- Acquisition taxed by verba 1.1, or gratuitous transfer. -/
  oitoAnos : Bool
  /-- Years of artigo 45.º of the LGT that apply to the other cases. -/
  anosLGT : Nat
  /-- Date of the transfer, or starting date under artigo 45.º n.º 4 of the LGT in the other cases. -/
  facto : Date
  /-- Date on which an exemption ceased to have effect. -/
  isencaoSemEfeito : Option Date
  /-- Delivery to an absentee of goods whose acquisition had not yet been assessed. -/
  entregaAoAusente : Option Date
  /-- Authenticated private document or other title, admitted as an alternative to the public deed. -/
  documentoParticular : Bool
  /-- Promotion of the land registration, if it has happened. -/
  promocaoRegisto : Option Date
  /-- Days during which the share of the co-heir was unknown or the assessment suspended (34.º, 35.º). -/
  diasN3 : Nat
  /-- Other days of suspension under artigo 46.º of the LGT. -/
  diasLGT46 : Nat

/-- Source: Lei 150/1999 [anexo] art. 39 n.os 1 and 2 (vigor 2013-01-01). Start of the period apart from n.º 4: for verba 1.1 and gratuitous transfers, the transfer or the date the exemption ceased, or the delivery to the absentee; otherwise the LGT start. -/
def Factos39.inicioGeral (f : Factos39) : Date :=
  if f.oitoAnos then f.entregaAoAusente.getD (f.isencaoSemEfeito.getD f.facto) else f.facto

/-- Source: Lei 150/1999 [anexo] art. 39 n.º 4 (vigor 2013-01-01). Start of the period: for authenticated private documents, the promotion of the land registration (`none`: not yet started); otherwise `inicioGeral`. Literal reading: n.º 4 replaces every starting point of n.º 1. -/
def Factos39.inicio (f : Factos39) : Option Date :=
  if f.documentoParticular then f.promocaoRegisto else some f.inicioGeral

/-- Other reading of n.º 4: the registration replaces only the date of the transfer, and a later loss of
the exemption (or delivery to the absentee) still opens its own period. -/
def Factos39.inicioRestrito (f : Factos39) : Option Date :=
  if f.documentoParticular && !(f.oitoAnos && (f.entregaAoAusente.isSome || f.isencaoSemEfeito.isSome))
  then f.promocaoRegisto else some f.inicioGeral

/-- Source: Lei 150/1999 [anexo] art. 39 n.os 1 and 3 (vigor 2013-01-01). Last day to assess from a given start: eight years, or the LGT years, plus the time of n.º 3 (only on the eight years) and the LGT suspensions. -/
def Factos39.fimDesde (f : Factos39) (inicio : Date) : Date :=
  acrescer (addYears inicio (if f.oitoAnos then 8 else f.anosLGT))
    ((if f.oitoAnos then f.diasN3 else 0) + f.diasLGT46)

/-- Source: Lei 150/1999 [anexo] art. 39 n.os 1 to 4 (vigor 2013-01-01). Whether the tax can still be assessed on a date; while the period has not started it can. In the cases governed by the LGT `data` is the date of valid notification of the assessment (LGT 45 n.º 1). -/
def Factos39.podeLiquidar (f : Factos39) (data : Date) : Bool :=
  match f.inicio with
  | none => true
  | some i => decide (data ≤ f.fimDesde i)

/-- Under the literal reading of n.º 4, while the registration is not promoted the right to assess the
tax on a private document does not lapse. -/
theorem sem_registo_nao_caduca (f : Factos39) (hd : f.documentoParticular = true)
    (hp : f.promocaoRegisto = none) (data : Date) : f.podeLiquidar data = true := by
  simp [Factos39.podeLiquidar, Factos39.inicio, hd, hp]

/-- FINDING (literal reading of n.º 4). For an act by authenticated private document whose exemption is
lost on `i`, more than eight years after the promotion of the registration `p`, the tax can no longer be
assessed on any date from the loss onwards. Under the restricted reading, as with a public deed, the
period runs for eight years from `i`. The hypotheses `h3`, `h46` exclude every suspension: if artigo 46.º
of the LGT applies here, its n.º 2 c) (benefits subject to a condition) and n.º 3 (proceedings for loss of
benefits) can keep the period open and remove the problem. -/
theorem isencao_perdida_ja_caducada (f : Factos39) (p i : Date) (hd : f.documentoParticular = true)
    (h8 : f.oitoAnos = true) (hp : f.promocaoRegisto = some p) (hi : f.isencaoSemEfeito = some i)
    (ha : f.entregaAoAusente = none) (h3 : f.diasN3 = 0) (h46 : f.diasLGT46 = 0)
    (tarde : addYears p 8 < i) :
    (∀ data, i ≤ data → f.podeLiquidar data = false) ∧
    f.inicioRestrito.map f.fimDesde = some (addYears i 8) ∧
    ({ f with documentoParticular := false } : Factos39).inicio.map f.fimDesde = some (addYears i 8) := by
  refine ⟨?_, ?_, ?_⟩
  · intro data hdata
    have : ¬ data ≤ addYears p 8 := fun h =>
      Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (show key _ < key _ from tarde)
        (Nat.le_trans (show key _ ≤ key _ from hdata) h))
    simp [Factos39.podeLiquidar, Factos39.inicio, Factos39.fimDesde, acrescer, hd, h8, hp, h3, h46, this]
  · simp [Factos39.inicioRestrito, Factos39.inicioGeral, Factos39.fimDesde, acrescer, hd, h8, hi, ha, h3, h46]
  · simp [Factos39.inicio, Factos39.inicioGeral, Factos39.fimDesde, acrescer, h8, hi, ha, h3, h46]

/-! ## Artigo 50.º: refund ordered by the Minister -/

/-- Source: Lei 150/1999 [anexo] art. 50 n.os 1 to 3 (vigor 1900-01-01). The Minister may order the refund of tax paid in the last four years before `referencia` if he considers it unduly collected, with proof of assessment and payment, and only if the proper means of the CPPT were not used in time. -/
def podeOrdenarReembolso (pagamento referencia : Date)
    (consideradoIndevido documentosComprovativos usouMeiosDoCPPTEmTempo : Bool) : Bool :=
  decide (pagamento ≤ referencia) && decide (referencia ≤ addYears pagamento 4)
    && consideradoIndevido && documentosComprovativos && !usouMeiosDoCPPTEmTempo

/-! ## Artigos 51.º, 52.º-A and 53.º: compensation, monthly declaration, records -/

inductive CausaCompensacao
  /-- n.º 1: the operation was annulled, or its taxable value reduced, through error or invalidity. -/
  | anulacaoOuReducao (porErroOuInvalidade : Bool)
  /-- n.º 2: material or calculation error in the tax assessed and delivered. -/
  | erroMaterialOuDeCalculo
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 51 n.º 3 (vigor 1900-01-01). Last day to compensate: two years from the date the tax becomes due. -/
def limiteCompensacao (devido : Date) : Date := addYears devido 2

/-- Source: Lei 150/1999 [anexo] art. 51 n.os 1 to 4 (vigor 1900-01-01). Compensation allowed: entity of artigo 2.º n.º 1, tax assessed and paid, one of the two causes, within two years, and evidenced in the accounts under artigo 53.º n.º 3 d). -/
def podeCompensar (entidadeArt2n1 liquidadoEPago : Bool) (causa : CausaCompensacao)
    (devido data : Date) (evidenciada53n3d : Bool) : Bool :=
  entidadeArt2n1 && liquidadoEPago
    && (match causa with
        | .anulacaoOuReducao e => e
        | .erroMaterialOuDeCalculo => true)
    && decide (data ≤ limiteCompensacao devido) && evidenciada53n3d

/-- Source: Lei 150/1999 [anexo] art. 51 n.os 1 to 3 (vigor 1900-01-01). Sets a credit against the following deliveries (date, amount), each up to its own amount and only until `limite`: amounts still to deliver, and credit left. -/
def compensar (limite : Date) : Nat → List (Date × Nat) → List Nat × Nat
  | credito, [] => ([], credito)
  | credito, (d, v) :: resto =>
    let usado := if d ≤ limite then min credito v else 0
    let r := compensar limite (credito - usado) resto
    ((v - usado) :: r.1, r.2)

/-- No tax is created or lost: deliveries made plus credit used equal the deliveries due. -/
theorem compensar_conserva (l : Date) (es : List (Date × Nat)) : ∀ c : Nat,
    (compensar l c es).1.sum + c = (es.map Prod.snd).sum + (compensar l c es).2 := by
  induction es with
  | nil => intro c; simp [compensar]
  | cons e es ih =>
    intro c
    obtain ⟨d, v⟩ := e
    simp only [compensar, List.sum_cons, List.map_cons]
    have := ih (c - (if d ≤ l then min c v else 0))
    generalize compensar l (c - (if d ≤ l then min c v else 0)) es = r at *
    by_cases h : d ≤ l <;> simp only [h, if_true, if_false] at * <;> omega

/-- Source: Lei 150/1999 [anexo] art. 52-A n.º 2 (vigor 1900-01-01), with art. 44 n.º 1. The monthly declaration of the entities of artigo 2.º n.º 1 is filed electronically until day 20 of the month after the one in which the tax obligation arose. -/
def limiteDeclaracao (constituicao : Date) : Date := dayOfMonthAfter constituicao 1 20

/-- Source: Lei 150/1999 [anexo] art. 52-A n.º 3 (vigor 1900-01-01). Whether a substitute declaration may be filed on `data`: (a) more tax than declared, always (without prejudice to penalties); (b) less tax, within one year of the date of n.º 2 or until the end of an inspection, whichever is first. `none`: same tax, not regulated. -/
def substituicaoAdmissivel (constituicao : Date) (fimInspecao : Option Date)
    (declarado novo : Cents) (data : Date) : Option Bool :=
  if declarado < novo then some true
  else if novo < declarado then
    some (decide (data ≤ addYears (limiteDeclaracao constituicao) 1) &&
      match fimInspecao with
      | none => true
      | some i => decide (data ≤ i))
  else none

/-- Source: Lei 150/1999 [anexo] art. 52-A n.º 5 (vigor 1900-01-01). Last day for the refund: end of the second month after the substitute declaration, if the tax went down and the declaration was filed in time and without errors; `none` if this paragraph sets no date. -/
def limiteReembolso52A (constituicao : Date) (fimInspecao : Option Date) (declarado novo : Cents)
    (data : Date) (errosDePreenchimento : Bool) : Option Date :=
  if novo < declarado ∧ substituicaoAdmissivel constituicao fimInspecao declarado novo data = some true
    ∧ errosDePreenchimento = false
  then some (lastDayMonthAfter data 2) else none

structure OperacaoRegistada where
  verba : String
  valor : Cents
  isenta : Bool
  impostoLiquidado : Cents

/-- What the records must show for one verba. -/
structure Evidencia where
  valorSujeito : Cents
  valorIsento : Cents
  imposto : Cents
  /-- Changes (signed) made through the substitute declaration of artigo 52.º-A n.º 3. -/
  alteracoesPorSubstituicao : List Cents
  deriving DecidableEq

/-- Source: Lei 150/1999 [anexo] art. 53 n.os 2 and 3 (vigor 2020-04-01). Contents of the records for a verba of the Tabela: value of taxed operations, value of exempt operations, tax assessed, and the changes (`alteracoes`, those of this verba) made through the substitute declaration of artigo 52.º-A n.º 3 (the only item of alínea d)). -/
def evidencia (ops : List OperacaoRegistada) (alteracoes : List Cents) (verba : String) : Evidencia :=
  let da := ops.filter (·.verba == verba)
  { valorSujeito := ((da.filter (!·.isenta)).map (·.valor)).sum
    valorIsento := ((da.filter (·.isenta)).map (·.valor)).sum
    imposto := (da.map (·.impostoLiquidado)).sum
    alteracoesPorSubstituicao := alteracoes }

inductive DeverRegisto
  | contabilidadeOrganizada | registosAdequados | nenhum
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 53 n.os 1 and 4 (vigor 2020-04-01). Where the contents of n.º 3 are kept: in the accounts of entities obliged to organized accounting; in adequate records for the other entities, public services included, when they must assess and deliver the tax. A public service obliged to organized accounting is under n.º 1, which has no exception for it. -/
def deverRegisto (obrigadaContabilidadeOrganizada liquidaEEntrega : Bool) : DeverRegisto :=
  if obrigadaContabilidadeOrganizada then .contabilidadeOrganizada
  else if liquidaEEntrega then .registosAdequados else .nenhum

/-- Source: Lei 150/1999 [anexo] art. 53 n.º 5 (vigor 2020-04-01). Supporting documents and proofs of payment are kept for 10 years; the text does not say from when, so the start is an input. -/
def limiteConservacao (inicio : Date) : Date := addYears inicio 10

/-- Literal reading of 51 n.º 4 with 53 n.º 3 d): a correction that lowers the tax is evidenced only by a
substitute declaration admitted by 52-A n.º 3, filed on `data`. -/
def evidenciada53d (constituicao : Date) (fimInspecao : Option Date) (declarado novo : Cents)
    (substituicao : Option Date) : Bool :=
  match substituicao with
  | none => false
  | some s => substituicaoAdmissivel constituicao fimInspecao declarado novo s == some true

/-- The window to lower the declared tax always closes before the window to compensate, whether the tax
is taken as due on the day the obligation arose or on the last day to pay it. -/
theorem janelas (t : Date) (ht : Valid t) (devido : Date)
    (hd : devido = t ∨ devido = limiteDeclaracao t) :
    addYears (limiteDeclaracao t) 1 < limiteCompensacao devido := by
  have e : (1 : Nat) ≤ 2 := by decide
  rcases hd with rfl | rfl
  · show key _ < key _
    unfold Valid at ht
    have a := (wf_addMonths (limiteDeclaracao devido) (12 * 1)).2.2
    simp only [limiteCompensacao, addYears, addMonths_eq, key, monthIndex, limiteDeclaracao,
      dayOfMonthAfter, mIdx] at a ⊢
    generalize min 20 _ = x at a ⊢
    generalize min devido.d _ = z
    omega
  · exact addMonths_strict _ (by decide)

/-- Note, not a finding (51 is revoked, see Validity). When the error is discovered after the
year of 52-A n.º 3 b), every substitute declaration
that lowers the tax (filed on or after the discovery `desc`) is refused, so under the literal reading of
51 n.º 4 and 53 n.º 3 d) no compensation is possible, although the two years of 51 n.º 3 are
still running: part (2) shows there are always such dates. -/
theorem compensacao_fechada_antes_do_prazo (t : Date) (ht : Valid t) (devido : Date)
    (hd : devido = t ∨ devido = limiteDeclaracao t) :
    (∀ (desc s data : Date) (insp : Option Date) (decl novo : Cents) (a b : Bool) (c : CausaCompensacao),
      addYears (limiteDeclaracao t) 1 < desc → desc ≤ s → novo < decl →
      podeCompensar a b c devido data (evidenciada53d t insp decl novo (some s)) = false) ∧
    (∃ desc, addYears (limiteDeclaracao t) 1 < desc ∧ desc ≤ limiteCompensacao devido ∧
      podeCompensar true true .erroMaterialOuDeCalculo devido desc true = true) := by
  constructor
  · intro desc s data insp decl novo a b c h1 h2 h3
    have hs : ¬ s ≤ addYears (limiteDeclaracao t) 1 := fun h =>
      Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (show key _ < key _ from h1)
        (Nat.le_trans (show key _ ≤ key _ from h2) h))
    have h4 : ¬ decl < novo := by simp only [Cents] at *; omega
    simp [podeCompensar, evidenciada53d, substituicaoAdmissivel, h3, h4, hs]
  · refine ⟨limiteCompensacao devido, janelas t ht devido hd, Nat.le_refl _, ?_⟩
    have : limiteCompensacao devido ≤ limiteCompensacao devido := Nat.le_refl _
    simp [podeCompensar, this]

/-! ## Artigos 55.º, 57.º, 62.º and 63.º-B: questionnaires, courts, registries -/

/-- Working days after `envio` up to and including `limite`, for a given calendar. -/
def diasUteisEntre (util : Date → Bool) (envio limite : Date) : Nat :=
  ((List.range (limite.toDays - envio.toDays)).filter fun k => util (addDays envio (k + 1))).length

/-- Source: Lei 150/1999 [anexo] art. 55 (vigor 1900-01-01). A questionnaire may be sent to persons and public services about specific data relevant to the control of the tax, and the period set to return it, filled in and signed, may not be less than 10 working days. -/
def questionarioRegular (util : Date → Bool) (relevanteParaControlo : Bool) (envio limite : Date) : Bool :=
  relevanteParaControlo && decide (10 ≤ diasUteisEntre util envio limite)

/-- Source: Lei 150/1999 [anexo] art. 57 (vigor 1900-01-01). When a judicial case shows that obligations of this Code, directly or indirectly related to the cause, were not met, the judicial secretary reports it to the tax office of the place of the taxable fact within 10 days. -/
def limiteComunicacaoTribunal (constatacao : Date) (incumprimento relacionadaComACausa : Bool) : Option Date :=
  if incumprimento && relacionadaComACausa then some (addDays constatacao 10) else none

inductive FimInventario
  /-- Date of the judgment that definitively decided the partition. -/
  | sentencaPartilhas (data : Date)
  /-- Closed before completion. -/
  | arquivado (data : Date)
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 62 n.os 1 and 2 (vigor 1900-01-01). Last day for the court to inform the tax office: 30 days from the judgment on the partition (participation in duplicate), or eight days if the inventory is closed before completion. -/
def FimInventario.limite : FimInventario → Date
  | .sentencaPartilhas d => addDays d 30
  | .arquivado d => addDays d 8

/-- Source: Lei 150/1999 [anexo] art. 63-B n.º 1 (vigor 2025-01-01). The IRN sends the IGCP the date of death and the identity of the deceased within 30 days of the death ("a contar daquele facto"), not of its registration. -/
def limiteComunicacaoObito (obito : Date) : Date := addDays obito 30

/-! ## Artigo 65.º: bills of exchange and promissory notes -/

inductive Editor
  | oficial
  | empresaPublica
  | sociedadeRegularmenteConstituida
  | instituicaoCreditoOuSociedadeFinanceira
  | outro
  deriving DecidableEq, Repr

/-- Calendar months from the start of activity in month `m` to the year end, starting month included. -/
def mesesComInicio (m : Nat) : Nat := 13 - m
/-- The same without the starting month. -/
def mesesSemInicio (m : Nat) : Nat := 12 - m

/-- Source: Lei 150/1999 [anexo] art. 65 n.os 3 and 4 (vigor 1900-01-01). Minimum number of bills in the year: 600, or, in the year activity starts (`some meses`), 50 for each calendar month from the start to the year end, against the number expected. -/
def minimoLetras (mesesNoAnoDeInicio : Option Nat) : Nat :=
  match mesesNoAnoDeInicio with
  | none => 600
  | some k => 50 * k

/-- Source: Lei 150/1999 [anexo] art. 65 n.os 3 and 4 (vigor 1900-01-01). Who may publish bills of exchange: the State, and public companies and regularly constituted companies (credit institutions are such companies) that reach the minimum of the year with the bills issued, or expected in the first year. -/
def podeEditarLetras (e : Editor) (mesesNoAnoDeInicio : Option Nat) (letras : Nat) : Bool :=
  match e with
  | .oficial => true
  | .empresaPublica | .sociedadeRegularmenteConstituida | .instituicaoCreditoOuSociedadeFinanceira =>
      decide (minimoLetras mesesNoAnoDeInicio ≤ letras)
  | .outro => false

/-- Source: Lei 150/1999 [anexo] art. 65 n.º 10 (vigor 1900-01-01). Promissory notes are published only by credit institutions and financial companies, not even officially. -/
def podeEditarLivrancas : Editor → Bool
  | .instituicaoCreditoOuSociedadeFinanceira => true
  | _ => false

/-- The two ways of counting months differ by exactly 50 bills for every starting month. Counting the
starting month, a start in January gives the general 600; not counting it, a start in December gives a
minimum of zero, so only the first reading fits n.º 3. -/
theorem letras_leituras :
    (∀ m, 1 ≤ m → m ≤ 12 → minimoLetras (some (mesesComInicio m)) = minimoLetras (some (mesesSemInicio m)) + 50) ∧
    minimoLetras (some (mesesComInicio 1)) = minimoLetras none ∧
    minimoLetras (some (mesesSemInicio 12)) = 0 := by
  refine ⟨fun m h1 h2 => ?_, rfl, rfl⟩
  simp only [minimoLetras, mesesComInicio, mesesSemInicio]; omega

/-! ## Artigo 66.º: companies of capital -/

inductive TipoSociedade
  | anonima | porQuotas | comanditaPorAccoes | outra
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 66 n.º 1 (vigor 1900-01-01). Companies of capital: sociedades anónimas, por quotas and em comandita por acções. -/
def TipoSociedade.deCapitais : TipoSociedade → Bool
  | .anonima | .porQuotas | .comanditaPorAccoes => true
  | .outra => false

inductive ActoSocietario
  | constituicao (s : TipoSociedade)
  /-- Any change of the founding act or articles of an existing company: transformation into another type
  of company of capital, transfer of the seat or effective management between Member States, change of
  object, extension of duration (n.º 2 a) to d), "designadamente"). -/
  | alteracao (de para : TipoSociedade)
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 66 n.º 2 (vigor 1900-01-01). Acts that count as formation of a company of capital: no change of an existing company of capital does. A company of another type that becomes one is not covered by n.º 2 and gives `none`. -/
def ActoSocietario.constituiSociedadeDeCapitais : ActoSocietario → Option Bool
  | .constituicao s => some s.deCapitais
  | .alteracao de para => if de.deCapitais then some false else if para.deCapitais then none else some false

/-- Source: Lei 150/1999 [anexo] art. 66 n.º 3 a) (vigor 1900-01-01). Restructuring, not a contribution of capital: companies of capital deliver all their assets or one or more branches of activity to companies of capital, existing or being formed. -/
def entregaPatrimonioReestrutura (transmitentesDeCapitais beneficiariasDeCapitais
    totalidadeDoPatrimonioOuRamos : Bool) : Bool :=
  transmitentesDeCapitais && beneficiariasDeCapitais && totalidadeDoPatrimonioOuRamos

structure AquisicaoPartes where
  votos : Nat
  /-- Paid, at least in part, with securities representing the capital of the acquirer. -/
  remuneradaComTitulos : Bool

/-- Source: Lei 150/1999 [anexo] art. 66 n.os 3 b) and 4 (vigor 1900-01-01). For successive acquisitions of shares of a company of capital with `total` votes by another, starting from `detidos` votes, which are restructuring operations: the one by which the majority of the votes is reached and the later ones, if paid at least in part with securities of the acquirer. -/
def aquisicoesReestruturacao (total : Nat) : Nat → List AquisicaoPartes → List Bool
  | _, [] => []
  | detidos, a :: resto =>
    (decide (total < 2 * (detidos + a.votos)) && a.remuneradaComTitulos)
      :: aquisicoesReestruturacao total (detidos + a.votos) resto

/-- Splitting matters: a majority bought in one operation is wholly a restructuring, while in two steps
that cross the majority the first step is not. -/
theorem maioria_em_duas_operacoes (total a b : Nat) (h1 : 2 * a ≤ total) (h2 : total < 2 * (a + b)) :
    aquisicoesReestruturacao total 0 [⟨a + b, true⟩] = [true] ∧
    aquisicoesReestruturacao total 0 [⟨a, true⟩, ⟨b, true⟩] = [false, true] := by
  have h3 : ¬ total < 2 * a := by omega
  simp [aquisicoesReestruturacao, h2, h3]

/-- Note, not a finding (66 is revoked, see Validity). The table of rates transcribed in
`Law.Fiscal.Selo` has no verba 26 (the DB text of the
Tabela reads "26 – (Revogado.)"; in DL 287/2003 [anexo3] it was "Entradas de capital", with 26.1 on the
formation of a "sociedade de capitais"). No other article of the Code uses the concepts of artigo 66.º (checked
by text search, not by this theorem), so its definitions have no effect. -/
theorem sem_verba_de_entradas_de_capital :
    ∀ v ∈ Law.Fiscal.Selo.tgis2023, v.1 ≠ "26" ∧ v.1 ≠ "26.1" := by decide

/-! ## Artigo 69.º: sending by post -/

/-- Source: Lei 150/1999 [anexo] art. 69 n.os 1 and 2 (vigor 1900-01-01). A declaration sent by post is in time if received within the period, or if it is proved to have been sent at least five days before the end of the period, whenever (or even if never) received. -/
def cumpridoPorCorreio (termo : Date) (rececao : Option Date) (remessaProvada : Option Date) : Bool :=
  (match rececao with
    | some r => decide (r ≤ termo)
    | none => false)
  || (match remessaProvada with
    | some s => decide (s.toDays + 5 ≤ termo.toDays)
    | none => false)

/-! ## Artigo 70.º: right of pre-emption -/

/-- Source: Lei 150/1999 [anexo] art. 70 n.º 1 (vigor 1900-01-01). On the trespass of a commercial, industrial or agricultural establishment, the State, municipalities and other public bodies may take the buyer's place if, through a wrong or simulated price, the tax was assessed on less than due, and they ask the common courts and prove that the due value exceeds the value taxed by at least 30 % or at least 5000 euros. -/
def preferencia (entidadePublica precoInexactoOuSimulado pedidaEmTribunal : Bool)
    (valorDevido valorTributado : Cents) : Bool :=
  entidadePublica && precoInexactoOuSimulado && pedidaEmTribunal && decide (valorTributado < valorDevido)
    && (decide (30 * valorTributado ≤ 100 * (valorDevido - valorTributado))
        || decide (500000 ≤ valorDevido - valorTributado))

/-- Source: Lei 150/1999 [anexo] art. 70 n.º 2 (vigor 1900-01-01), with DL 287/2003 [anexo2] art. 55 n.º 2. The action is brought within six months of the act or contract if the assessment came before the transfer, otherwise of the assessment. -/
def limiteAccaoPreferencia (acto liquidacao : Date) (liquidacaoPrecedeuTransmissao : Bool) : Date :=
  passaFimEmJuizo (addMonths (if liquidacaoPrecedeuTransmissao then acto else liquidacao) 6)

/-- The six months end on 10 August 2025, in the judicial holidays: the last day is 1 September. -/
example : limiteAccaoPreferencia ⟨2025, 2, 10⟩ ⟨2025, 1, 6⟩ true = ⟨2025, 9, 1⟩ := by
  decide +kernel

/-- Source: Lei 150/1999 [anexo] art. 70 n.º 2 (vigor 1900-01-01), with DL 287/2003 [anexo2] art. 55 n.º 4. Deposit that gives the public body the establishment: the wrong or simulated price and the tax assessed to the buyer displaced. -/
def depositoPreferente (precoDeclarado impostoLiquidado : Cents) : Cents := precoDeclarado + impostoLiquidado

/-- Which limb decides: from 16 666,67 euros taxed upwards the 30 % limb adds nothing to the 5000 euros;
up to 16 666,66 euros the 5000 euros add nothing to the 30 %. -/
theorem limiar_operativo (d l : Cents) (h : l < d) :
    (1666667 ≤ l → (preferencia true true true d l = true ↔ 500000 ≤ d - l)) ∧
    (l ≤ 1666666 → (preferencia true true true d l = true ↔ 30 * l ≤ 100 * (d - l))) := by
  simp only [preferencia, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, true_and]
  simp only [Cents] at *
  constructor <;> intro hl <;> omega

/-! ## Artigo 70.º-A: consumer credit -/

inductive VerbaConsumo
  | v17_2_1 | v17_2_2 | v17_2_3 | v17_2_4
  | outra
  deriving DecidableEq, Repr

/-- Source: Lei 150/1999 [anexo] art. 70-A (vigor 1900-01-01). Twice the applicable rate: the rates of verbas 17.2.1 to 17.2.4 are raised by 50 % for taxable facts until 31 December 2022, except contracts already concluded and in execution. The factor 2 keeps 1.5 × 0,141 % whole in milli-percent. -/
def taxaX2 (v : VerbaConsumo) (taxa : Rate) (facto : Date) (contratoAnteriorEmExecucao : Bool) : Int :=
  if v ≠ .outra ∧ facto ≤ ⟨2022, 12, 31⟩ ∧ contratoAnteriorEmExecucao = false then 3 * taxa else 2 * taxa

end Law.Acts.Lei_150_1999.P001
