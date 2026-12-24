import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 82-B/2014 (Orçamento do Estado para 2015), ctx `corpo` — batch 004

Arts. 159, 189, 191, 228, 229, 234, 243, 248, 249, 250, 253, 257 and 259-A.

## Formalized
* art. 159: immediate transfer of the compulsory deposits held at the CGD on 2004-01-01 to the IGFEJ, and the 30-day
  deadline after notification for deposits found later.
* art. 189 n.º 2: the 30-day deadline of the Government to amend the portaria on the subsídio social de mobilidade
  (n.º 1 only extends DL 66/2008 to sea transport and states no rule of its own).
* art. 191: the sobretaxa de IRS of 3,5 % (base, collection, the deductions of n.º 2 a) and b),
  refund of c)), the 3,5 % withholding of n.º 6 and the moment of n.º 8. Paragraphs 3, 4, 7, 9 to
  14 only allocate revenue, send to other provisions or state declaration duties; they are not
  modelled. N.º 2 ("apenas") is read as closing the list of deductions. N.º 5 says something else:
  art. 95 of the CIRS does not apply to the sobretaxa.
* art. 228: IVA refund to IPSS and the Santa Casa in 2015 (50 %, or 100 % for the operations of art. 130 n.º 2 of
  Lei 55-A/2010; 50 % for food and drink in n.º 3).
* art. 229: the adicional to the ISP rates, its cap of the earmark (30 000 000 €) and the 3 % retained by the AT.
* art. 234: the 2015-01-31 deadline for the inventory communication.
* art. 243: IRS/IRC exemption of Schuldscheindarlehen interest and the deadline for the IGCP to check non-residence.
* art. 248, 249, 250: limits that the legislative authorizations impose on the decree-laws of the Government
  (penalty frames, coima frame, minimum capital, distribution range, maximum rates of stamp duty).
* art. 253: ceiling of municipal budgeting of property sales for 2016.
* art. 257: extension of Lei 11/2013 to 2015-12-31 and the reading of the references to 2013.
* art. 259-A: ceiling and conditions of the Banif capital increase.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Where a percentage of money is taken, the result is in units of
  10⁻⁵ cent (`scaled`), so that nothing is rounded; the one division in the article 191 credit and the 3 % of art. 229
  n.º 3 are floored, because the statute does not say how to round.
* Art. 191 n.º 1: "por sujeito passivo" means that all amounts are those of one taxpayer. "valor anual da retribuição
  mínima mensal garantida" (n.º 1) and "retribuição mínima mensal garantida" (n.º 2 a), n.º 6) are two parameters
  (`rmmgAnual`, `rmmgMensal`); the article does not say how one is obtained from the other.
* Art. 191 n.º 2 a): the deduction is applied first, "até à respetiva concorrência", so the collection never becomes
  negative; b) is a percentage of the collection after a) and is capped by it, since it also is "até à respetiva
  concorrência". The percentage (RFT − RFTP) / RFS × 100 is "quando positiva", so a non-positive difference gives no
  credit. RFS ≤ 0 (no withholding) is read as no credit (the quotient is undefined).
* Art. 191 n.º 2 c): the amounts withheld are deducted last; the excess over what is due is refunded, a shortfall is
  to be paid.
* Art. 191 n.º 6: the 3,5 % applies to the rendimento minus the art. 99 CIRS withholdings and the compulsory
  contributions, to the extent it exceeds the RMMG (monthly).
* Art. 191 n.º 8: "no momento do pagamento do rendimento ou da sua colocação à disposição" is read as the earlier of
  the two moments.
* Art. 228: "durante o ano de 2015" is the calendar year 2015 of the date of the operation; the operations of art. 130
  n.º 2 keep the full refund whatever the date ("mantém-se em vigor").
* Art. 229 n.º 1 and 3: the retention of 3 % is taken from the product of the adicional before the earmark, so the
  fund receives at most the product net of the retention (`consignacaoFundo`); the other reading, in which the cap is
  applied to the whole product (`consignacaoSemRetencao`), is also defined and the two differ
  (`consignacao_leituras_divergem`).
* Art. 229: the adicional is stored in units of 10⁻⁴ euro per litre (0,005 €/l = 50; 0,0025 €/l = 25).
* Art. 253: "média aritmética simples das receitas arrecadadas ... nos últimos 36 meses" is read
  as the mean of the three years, the sum of the 36 months divided by three (`limiteAnual`),
  because it is compared with the budget of a year. The other reading, the mean of the 36 monthly
  receipts (`limiteMensal`), is also defined (`leituras_253_divergem`). `Lei_83_C_2013/P005` (art.
  253) and `Lei_7_A_2016/P026` (art. 64) follow the same reading.
* Art. 248 to 250: the authorizations bind the Government; they are modelled as predicates that say whether a
  proposed rule is inside the authorized limits.
* Arts. 159 n.º 2, 189 n.º 2 and 243 n.º 2: the days are calendar days, and an end on a Sunday or
  holiday passes to the next working day (DL 47344/1966 [anexo] art. 279 b) and e)). A Saturday
  does not move and counts as a working day: a period that ends on Friday, 1 May 2015, a holiday,
  passes to Saturday, 2 May. Corpo de Deus, 5 October, 1 November and 1 December were not holidays
  from 2013 to 2015 (Lei 23/2012 art. 10 n.º 1), so the periods are counted with `calendario`.
* Art. 189 n.º 2: the 30 days are read as running from the entry into force of the law, 1 January
  2015 (art. 261 n.º 1); the article itself names no start.
* Art. 257 n.º 1: Lei 11/2013 is not in the database. `lei11Vigente` starts on the date of that
  law, 28 January 2013, which the article gives; its entry into force may be later.

## Findings
None.

## Left out
Art. 189 n.º 1, art. 191 n.º 3, 4, 5, 7, 9 to 14, art. 248 n.º 1 and n.º 2 a), b), e) ii) and f)
(liability of legal persons and directors, loss of the goods, optional accessory penalties), art.
249 n.º 2 a) ii) to vii), b) i) to iii), c) and n.º 3 (open-textured content of the regime), art.
250 n.º 2 a) to e), g) to j), art. 259-A n.º 2 (title for registration).
-/

namespace Law.Acts.Lei_82_B_2014.P004

open Law
open Law.Prazos (pt ccEnd)

/-- The holidays that did not count from 2013 to 2015: Corpo de Deus, 5 October, 1 November and 1
December. Source: Lei 23/2012 [corpo] art. 10 n.º 1 (vigor 2013-10-01); they are back in Lei 7/2009
[anexo] art. 234 n.º 1 (vigor 2016-04-02). -/
def feriadoSuspenso (n : Nat) : Bool :=
  let d := Date.ofDays n
  decide (2013 ≤ d.y ∧ d.y ≤ 2015) &&
    (n == Law.Prazos.easter d.y + 60 || (d.m == 10 && d.d == 5) || (d.m == 11 && d.d == 1) ||
      (d.m == 12 && d.d == 1))

/-- The national calendar, without those holidays in 2013 to 2015. -/
def calendario : Law.Prazos.Cal :=
  { pt with hol := fun n => pt.hol n && !feriadoSuspenso n }

/-! ## Art. 159 -/

/-- Source: Lei 82-B/2014 [corpo] art. 159 n.º 1 (vigor 1900-01-01). A compulsory deposit is subject to immediate
transfer to the IGFEJ account if it existed at the CGD on 2004-01-01 and has not yet been transferred; no formality,
and in particular no court order, is needed. -/
def transferenciaImediataDevida (existiaNaCGDEm20040101 jaTransferido : Bool) : Bool :=
  existiaNaCGDEm20040101 && !jaTransferido

/-- Source: Lei 82-B/2014 [corpo] art. 159 n.º 1 (vigor 1900-01-01). Whether the transfer needs an order of the court
having jurisdiction: it never does ("independentemente de qualquer formalidade, designadamente de ordem do tribunal"). -/
def transferenciaExigeOrdemDoTribunal : Bool := false

/-- Source: Lei 82-B/2014 [corpo] art. 159 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
b) and e) (vigor 1900-01-01). Deadline of the CGD, from the date of the notification by the IGFEJ or
by a court, to transfer a deposit found later and not yet transferred: 30 days. -/
def prazoTransferenciaAposNotificacao (notificacao : Date) : Date :=
  Date.ofDays (ccEnd calendario notificacao.toDays 30)

/-- Source: Lei 82-B/2014 [corpo] art. 159 n.º 2 (vigor 1900-01-01). The CGD complied with a notification if the
transfer was made by the deadline. -/
def transferenciaEmPrazo (notificacao transferencia : Date) : Bool :=
  decide (transferencia ≤ prazoTransferenciaAposNotificacao notificacao)

/-! ## Art. 189 -/

/-- Source: Lei 82-B/2014 [corpo] art. 261 n.º 1 (vigor 1900-01-01). Entry into force. -/
def entradaEmVigor : Date := ⟨2015, 1, 1⟩

/-- Source: Lei 82-B/2014 [corpo] art. 189 n.º 2 (vigor 1900-01-01). Last day for the Government to
amend the portaria of art. 4 n.º 2 of DL 66/2008 so as to fix the subsídio social de mobilidade for
sea transport: 30 days, read as running from the entry into force. -/
def prazoAlteracaoPortariaMobilidade : Date :=
  Date.ofDays (ccEnd calendario entradaEmVigor.toDays 30)

/-- The 30th day is a Saturday, which does not move. -/
example : prazoAlteracaoPortariaMobilidade = ⟨2015, 1, 31⟩ := by decide +kernel

/-! ## Art. 191: sobretaxa de IRS -/

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 1 (vigor 1900-01-01). Rate of the sobretaxa: 3,5 %. -/
def taxaSobretaxa : Rate := 3500

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 1 (vigor 1900-01-01). Base of the sobretaxa of one taxpayer resident in
Portugal: the part of the englobed rendimento coletável plus the income at the special rates of art. 72 n.os 3, 6, 11
and 12 CIRS that exceeds the annual RMMG; nothing for a non-resident. -/
def baseSobretaxa (residente : Bool) (rendimentoColetavelEnglobado rendimentosTaxasEspeciais rmmgAnual : Int) :
    Int :=
  if residente then max 0 (rendimentoColetavelEnglobado + rendimentosTaxasEspeciais - rmmgAnual) else 0

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 1 (vigor 1900-01-01). Collection of the sobretaxa (units of 10⁻⁵ cent):
3,5 % of the base. -/
def coletaSobretaxa (base : Cents) : Int := scaled base taxaSobretaxa

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 2 a) (vigor 1900-01-01). Deduction for dependants: 2,5 % of the RMMG
for each dependant or afilhado civil who is not himself a taxpayer of IRS (units of 10⁻⁵ cent). -/
def deducaoDependentes (dependentesNaoSujeitosPassivos : Nat) (rmmg : Cents) : Int :=
  (dependentesNaoSujeitosPassivos : Int) * scaled rmmg 2500

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 2 a) (vigor 1900-01-01). Collection after the deduction for dependants,
which is made "até à respetiva concorrência" (never below zero). -/
def coletaAposDependentes (coleta deducao : Int) : Int := max 0 (coleta - deducao)

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 2 b) (vigor 1900-01-01). Tax credit (units of 10⁻⁵ cent): the percentage
(RFT − RFTP) / RFS × 100, when positive, of the collection after a), capped by that collection; no credit when RFS is
not positive. The division is floored. -/
def creditoFiscal (coletaAposA rft rftp rfs : Int) : Int :=
  if rfs ≤ 0 then 0 else min coletaAposA (coletaAposA * max 0 (rft - rftp) / rfs)

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 2 a) e b) (vigor 1900-01-01). Sobretaxa due before the amounts withheld:
collection less the deduction for dependants less the tax credit. -/
def sobretaxaAntesDeRetencoes (coleta deducao rft rftp rfs : Int) : Int :=
  coletaAposDependentes coleta deducao - creditoFiscal (coletaAposDependentes coleta deducao) rft rftp rfs

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 2 c) (vigor 1900-01-01). Refund: what was withheld under n.os 5 to 9
(here, n.º 6 to 9) that exceeds the sobretaxa due after the deductions of a) and b). -/
def reembolsoSobretaxa (devida retido : Int) : Int := max 0 (retido - devida)

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 2 c) (vigor 1900-01-01). Sobretaxa still to be paid after the amounts
withheld, which are deducted "até à respetiva concorrência". -/
def sobretaxaAPagar (devida retido : Int) : Int := max 0 (devida - retido)

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 6 (vigor 1900-01-01). Withholding of the sobretaxa by the payer of
dependent-work income and pensions (units of 10⁻⁵ cent): 3,5 % of the part of the rendimento that, after deducting the
art. 99 CIRS withholdings and the compulsory social-protection and health-subsystem contributions, exceeds the RMMG. -/
def retencaoSobretaxa (rendimento retencoesArt99 contribuicoesObrigatorias rmmg : Int) : Int :=
  scaled (max 0 (rendimento - retencoesArt99 - contribuicoesObrigatorias - rmmg)) taxaSobretaxa

/-- Source: Lei 82-B/2014 [corpo] art. 191 n.º 8 (vigor 1900-01-01). The withholding is made when the income is paid or
placed at the holder's disposal; read as the earlier of the two dates. -/
def momentoRetencaoSobretaxa (pagamento colocacaoADisposicao : Date) : Date :=
  if colocacaoADisposicao ≤ pagamento then colocacaoADisposicao else pagamento

/-! ## Art. 228 -/

/-- Source: Lei 82-B/2014 [corpo] art. 228 n.º 1 (vigor 1900-01-01). The rules of art. 65 n.º 2 of Lei 16/2001 and
art. 2 n.º 1 a) and b) of DL 20/90 are repristinated during 2015. -/
def repristinado (d : Date) : Bool := d.y == 2015

/-- Source: Lei 82-B/2014 [corpo] art. 228 n.º 2 e 3 (vigor 1900-01-01). Share of the IVA suportado that is refunded:
50 %, except for the operations of art. 130 n.º 2 of Lei 55-A/2010, which keep the right to the whole IVA (100 %). -/
def taxaRestituicaoIVA (operacaoArt130n2 : Bool) : Rate :=
  if operacaoArt130n2 then 100000 else 50000

/-- Source: Lei 82-B/2014 [corpo] art. 228 n.º 1, 2 e 3 (vigor 1900-01-01). Refund (units of 10⁻⁵ cent) of the IVA
suportado by an IPSS or the Santa Casa in an operation on date `d`: the operations of art. 130 n.º 2 keep the full
refund; otherwise 50 % in 2015 if the operation is one of art. 2 n.º 1 a) or b) of DL 20/90 or a purchase of food or
drink for the social activities; `none` means this article gives no refund. -/
def restituicaoIVA (d : Date) (ivaSuportado : Cents) (operacaoArt130n2 operacaoDL20_90 alimentacaoEBebidas : Bool) :
    Option Int :=
  if operacaoArt130n2 then some (scaled ivaSuportado (taxaRestituicaoIVA true))
  else if repristinado d && (operacaoDL20_90 || alimentacaoEBebidas) then
    some (scaled ivaSuportado (taxaRestituicaoIVA false))
  else none

/-! ## Art. 229 -/

/-- Fuels of the adicional to the ISP rates. -/
inductive Combustivel where
  | gasolina
  | gasoleoRodoviario
  | gasoleoColoridoEMarcado
  deriving DecidableEq, Repr

/-- Source: Lei 82-B/2014 [corpo] art. 229 n.º 1 (vigor 1900-01-01). Adicional per litre, in units of 10⁻⁴ euro:
0,005 €/l for gasoline and 0,0025 €/l for road diesel and for coloured and marked diesel. -/
def adicionalISP : Combustivel → Int
  | .gasolina => 50
  | .gasoleoRodoviario => 25
  | .gasoleoColoridoEMarcado => 25

/-- Source: Lei 82-B/2014 [corpo] art. 229 n.º 2 (vigor 1900-01-01). The adicional is part of the unit rate of art. 92
n.º 1 CIEC: the unit rate is the rate without it plus it (units of 10⁻⁴ euro per litre). -/
def taxaUnitariaComAdicional (taxaSemAdicional : Int) (c : Combustivel) : Int := taxaSemAdicional + adicionalISP c

/-- Source: Lei 82-B/2014 [corpo] art. 229 n.º 1 (vigor 1900-01-01). Product of the adicional for a quantity of litres
(units of 10⁻⁴ euro). -/
def produtoAdicional (c : Combustivel) (litros : Nat) : Int := (litros : Int) * adicionalISP c

/-- Source: Lei 82-B/2014 [corpo] art. 229 n.º 1 (vigor 1900-01-01). Annual cap of the earmark to the fund of DL 63/2004:
EUR 30 000 000, in units of 10⁻⁴ euro. -/
def limiteConsignacao : Int := 30000000 * 10000

/-- Source: Lei 82-B/2014 [corpo] art. 229 n.º 3 (vigor 1900-01-01). Retention by the AT of 3 % of the product of the
adicional, its own revenue (units of 10⁻⁴ euro; floored). -/
def retencaoAT (produto : Int) : Int := produto * 3 / 100

/-- Source: Lei 82-B/2014 [corpo] art. 229 n.º 1 e 3 (vigor 1900-01-01). Amount earmarked to the fund (and transferred
from the State budget): the product net of the AT retention, up to the annual cap. -/
def consignacaoFundo (produto : Int) : Int := min limiteConsignacao (produto - retencaoAT produto)

/-- Source: Lei 82-B/2014 [corpo] art. 229 n.º 1 (vigor 1900-01-01). Other reading: the cap applies to the whole
product, the retention of n.º 3 being taken from elsewhere. -/
def consignacaoSemRetencao (produto : Int) : Int := min limiteConsignacao produto

/-! ## Art. 234 -/

/-- Source: Lei 82-B/2014 [corpo] art. 234 (vigor 1900-01-01). Last day of the communication to the AT of the inventory
of the last day of the previous financial year: 2015-01-31. -/
def prazoComunicacaoInventario : Date := ⟨2015, 1, 31⟩

/-- Source: Lei 82-B/2014 [corpo] art. 234 (vigor 1900-01-01). A person must communicate the inventory (art. 3-A of
DL 198/2012) if it has its seat, a permanent establishment or its tax domicile in Portugal, has organized accounts and
is bound to draw up an inventory. -/
def obrigadoComunicarInventario (sedeEstabelecimentoOuDomicilioEmPortugal contabilidadeOrganizada obrigadoAInventario :
    Bool) : Bool :=
  sedeEstabelecimentoOuDomicilioEmPortugal && contabilidadeOrganizada && obrigadoAInventario

/-- Source: Lei 82-B/2014 [corpo] art. 234 (vigor 1900-01-01). The duty is fulfilled when the inventory was sent by
electronic data transmission on or before 2015-01-31 (`comunicacao = none` if it was not sent). -/
def cumpriuComunicacaoInventario (obrigado : Bool) (comunicacao : Option Date) (eletronica : Bool) : Bool :=
  !obrigado ||
    (match comunicacao with
     | some d => eletronica && decide (d ≤ prazoComunicacaoInventario)
     | none => false)

/-! ## Art. 243 -/

/-- Source: Lei 82-B/2014 [corpo] art. 243 n.º 1 (vigor 1900-01-01). Interest of Schuldscheindarlehen loans of the IGCP
is exempt from IRS/IRC if the creditor is a non-resident with no permanent establishment in Portugal to which the loan
is attributed. -/
def isencaoJurosSchuldschein (credorNaoResidente imputadoAEstabelecimentoEmPortugal : Bool) : Bool :=
  credorNaoResidente && !imputadoAEstabelecimentoEmPortugal

/-- Source: Lei 82-B/2014 [corpo] art. 243 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
b) and e) (vigor 1900-01-01). Deadline for the IGCP to check non-residence and absence of a
permanent establishment: the payment date, or, if the beneficial owner was not known to it on that
date, 60 days after it learns who it is. -/
def prazoVerificacaoIGCP (pagamento : Date) (beneficiarioConhecidoNaData : Bool)
    (conhecimento : Date) : Date :=
  if beneficiarioConhecidoNaData then pagamento
  else Date.ofDays (ccEnd calendario conhecimento.toDays 60)

/-- Learnt on 4 February 2015: the 60th day is Easter Sunday, and the check of 6 April is in time.
-/
example : prazoVerificacaoIGCP ⟨2015, 2, 1⟩ false ⟨2015, 2, 4⟩ = ⟨2015, 4, 6⟩ := by decide +kernel

/-- Source: Lei 82-B/2014 [corpo] art. 243 n.º 1 e 2 (vigor 1900-01-01). The exemption holds if the n.º 1 conditions
hold and the IGCP made the check within the n.º 2 deadline. -/
def isencaoSchuldscheinEfetiva (credorNaoResidente imputado : Bool) (verificacaoFeitaEm prazo : Date) : Bool :=
  isencaoJurosSchuldschein credorNaoResidente imputado && decide (verificacaoFeitaEm ≤ prazo)

/-! ## Art. 248: dual-use goods -/

/-- The crimes of art. 248 n.º 2 c) i) to v). -/
inductive CrimeDuplaUtilizacao where
  | declaracaoAduaneiraFalsa
  | exportacaoSemLicenca
  | detencaoEmCirculacaoSemLicenca
  | corretagemOuAssistenciaTecnicaSemLicenca
  | transferenciaSemLicenca
  deriving DecidableEq, Repr

open CrimeDuplaUtilizacao in
/-- Source: Lei 82-B/2014 [corpo] art. 248 n.º 2 c) (vigor 1900-01-01). Maximum prison in years (0 where only a fine is
authorised): 3, 5, none, 2, 2. -/
def maxPrisaoAnos : CrimeDuplaUtilizacao → Nat
  | declaracaoAduaneiraFalsa => 3
  | exportacaoSemLicenca => 5
  | detencaoEmCirculacaoSemLicenca => 0
  | corretagemOuAssistenciaTecnicaSemLicenca => 2
  | transferenciaSemLicenca => 2

open CrimeDuplaUtilizacao in
/-- Source: Lei 82-B/2014 [corpo] art. 248 n.º 2 c) (vigor 1900-01-01). Maximum fine in days (alternative to prison where
both exist): 600, 1200, 1200, 600, 600. -/
def maxMultaDias : CrimeDuplaUtilizacao → Nat
  | declaracaoAduaneiraFalsa => 600
  | exportacaoSemLicenca => 1200
  | detencaoEmCirculacaoSemLicenca => 1200
  | corretagemOuAssistenciaTecnicaSemLicenca => 600
  | transferenciaSemLicenca => 600

/-- Source: Lei 82-B/2014 [corpo] art. 248 n.º 2 d) (vigor 1900-01-01). Negligence may be punished only for the crimes
of subalíneas ii) to v), with a fine of up to 360 days. -/
def maxMultaNegligenciaDias (c : CrimeDuplaUtilizacao) : Option Nat :=
  if c = .declaracaoAduaneiraFalsa then none else some 360

/-- Source: Lei 82-B/2014 [corpo] art. 248 n.º 2 c) e d) (vigor 1900-01-01). Whether a penalty (prison in years, fine in
days; prison is an alternative to the fine) is within what the authorisation allows the Government to enact. -/
def penaDentroDaAutorizacao (c : CrimeDuplaUtilizacao) (negligente : Bool) (prisaoAnos multaDias : Nat) : Bool :=
  if negligente then
    match maxMultaNegligenciaDias c with
    | none => false
    | some m => prisaoAnos == 0 && decide (multaDias ≤ m)
  else
    decide (prisaoAnos ≤ maxPrisaoAnos c) && decide (multaDias ≤ maxMultaDias c)

/-- Source: Lei 82-B/2014 [corpo] art. 248 n.º 2 e) i) (vigor 1900-01-01). The compulsory ban from applying for licences
or certificates lasts at least 2 years, counted from the end of the sentence or, if suspended, from the final judgment. -/
def proibicaoRequererLicencasDentroDaAutorizacao (anos : Nat) : Bool := decide (2 ≤ anos)

/-- Source: Lei 82-B/2014 [corpo] art. 248 n.º 2 i) (vigor 1900-01-01). The compulsory accessory sanction of non-grant of
a new global licence lasts 2 years, for the offences of g) x) and xi). -/
def naoConcessaoLicencaGlobalAnos : Nat := 2

/-- Source: Lei 82-B/2014 [corpo] art. 248 n.º 2 j) (vigor 1900-01-01). The optional suspension of authorisations,
licences and alvarás lasts up to 2 years, when the gravity of the offence justifies it. -/
def suspensaoAutorizacoesDentroDaAutorizacao (gravidadeJustifica : Bool) (anos : Nat) : Bool :=
  gravidadeJustifica && decide (anos ≤ 2)

/-- Source: Lei 82-B/2014 [corpo] art. 248 n.º 2 g) e h) (vigor 1900-01-01). Frame of the coima, in cents, as (minimum,
maximum): EUR 100 to EUR 15 000, doubled for legal persons, and both limits halved for negligent conduct. -/
def quadroCoima (pessoaColetiva negligente : Bool) : Cents × Cents :=
  let f : Cents → Cents := fun x => (if pessoaColetiva then x * 2 else x) / (if negligente then 2 else 1)
  (f 10000, f 1500000)

/-! ## Art. 249: SIPI -/

/-- Source: Lei 82-B/2014 [corpo] art. 249 n.º 2 a) i) (vigor 1900-01-01). The minimum capital must be EUR 5 000 000,
represented by registered shares of a single class. -/
def capitalMinimoSIPIAutorizado (capitalMinimo : Cents) (acoesNominativasDeUmaCategoria : Bool) : Bool :=
  capitalMinimo == 500000000 && acoesNominativasDeUmaCategoria

/-- Source: Lei 82-B/2014 [corpo] art. 249 n.º 2 b) iv) (vigor 1900-01-01). The compulsory distribution of profits is
fixed in a range between 75 % and 90 % (milli-percent). -/
def distribuicaoObrigatoriaAutorizada (percentagem : Rate) : Bool := decide (75000 ≤ percentagem ∧ percentagem ≤ 90000)

/-! ## Art. 250: tax on financial transactions -/

/-- Source: Lei 82-B/2014 [corpo] art. 250 n.º 2 f) (vigor 1900-01-01). Maximum rates of the authorised tax on financial
transactions, in milli-percent: 0,3 % in general (i), 0,1 % for high-frequency operations (ii), 0,3 % for derivatives
(iii). Returns (general, high frequency, derivatives). -/
def taxasMaximasTransacoesFinanceiras : Rate × Rate × Rate := (300, 100, 300)

/-- Source: Lei 82-B/2014 [corpo] art. 250 n.º 2 f) (vigor 1900-01-01). Whether a rate is within the authorisation, for
the kind of operation: `0` general, `1` high frequency, `2` derivatives (any other value is not an authorised kind). -/
def taxaTransacaoAutorizada (tipo : Nat) (taxa : Rate) : Bool :=
  let (g, h, d) := taxasMaximasTransacoesFinanceiras
  match tipo with
  | 0 => decide (0 ≤ taxa ∧ taxa ≤ g)
  | 1 => decide (0 ≤ taxa ∧ taxa ≤ h)
  | 2 => decide (0 ≤ taxa ∧ taxa ≤ d)
  | _ => false

/-! ## Art. 253 -/

/-- Source: Lei 82-B/2014 [corpo] art. 253 (vigor 1900-01-01). Mean of the receipts from property
sales in the 36 months before the month of preparation, per year: their sum over three. -/
def limiteAnual (receitasUltimos36Meses : List Cents) : Cents := receitasUltimos36Meses.sum / 3

/-- Source: Lei 82-B/2014 [corpo] art. 253 (vigor 1900-01-01). The other reading: the mean of the 36
monthly receipts. -/
def limiteMensal (receitasUltimos36Meses : List Cents) : Cents := receitasUltimos36Meses.sum / 36

/-- Source: Lei 82-B/2014 [corpo] art. 253 (vigor 1900-01-01). The municipality may not budget (for
2016) receipts from property sales above the mean of the last 36 months, per year. -/
def orcamentacaoPermitida (orcamentado : Cents) (receitasUltimos36Meses : List Cents) : Bool :=
  receitasUltimos36Meses.length == 36 && decide (orcamentado ≤ limiteAnual receitasUltimos36Meses)

/-! ## Art. 257 -/

/-- Source: Lei 82-B/2014 [corpo] art. 257 n.º 1 (vigor 1900-01-01). Lei 11/2013, of 28 January, is
in force until 2015-12-31, and not before its own date. -/
def lei11Vigente (d : Date) : Bool :=
  decide ((⟨2013, 1, 28⟩ : Date) ≤ d) && decide (d ≤ (⟨2015, 12, 31⟩ : Date))

/-- Source: Lei 82-B/2014 [corpo] art. 257 n.º 2 (vigor 1900-01-01). In 2015, references to 2013 in the other deadlines
of Lei 11/2013 are read as 2015. -/
def anoReferenciaLei11_2013 (anoNoTexto : Nat) : Nat := if anoNoTexto = 2013 then 2015 else anoNoTexto

/-! ## Art. 259-A -/

/-- Source: Lei 82-B/2014 [corpo] art. 259-A n.º 1 (vigor 2015-12-31). Ceiling of the capital increase in Banif:
EUR 1 766 000 000, in cents. -/
def limiteAumentoCapitalBanif : Cents := 176600000000

/-- Source: Lei 82-B/2014 [corpo] art. 259-A n.º 1 (vigor 2015-12-31). The State may subscribe and pay up a capital
increase in Banif, within the resolution process, by despacho of the finance minister, up to the ceiling. -/
def aumentoCapitalBanifAutorizado (valor : Cents) (emProcessoDeResolucao despachoDoMinistroDasFinancas : Bool) : Bool :=
  emProcessoDeResolucao && despachoDoMinistroDasFinancas && decide (0 ≤ valor ∧ valor ≤ limiteAumentoCapitalBanif)

/-! ## Theorems -/

/-- Nothing is taxed up to the annual RMMG: the base of the sobretaxa, hence its collection, is zero. -/
theorem sobretaxa_zero_ate_rmmg (r e rmmg : Int) (h : e + r ≤ rmmg) :
    coletaSobretaxa (baseSobretaxa true e r rmmg) = 0 := by
  unfold coletaSobretaxa baseSobretaxa scaled
  have : max 0 (e + r - rmmg) = 0 := by rw [Int.max_def]; split <;> omega
  rw [if_pos rfl, this]; simp

/-- The base is monotone in the rendimento. -/
theorem baseSobretaxa_mono (res : Bool) (e e' r rmmg : Int) (h : e ≤ e') :
    baseSobretaxa res e r rmmg ≤ baseSobretaxa res e' r rmmg := by
  unfold baseSobretaxa
  simp only [Int.max_def]
  split <;> (repeat' split) <;> omega

/-- A non-resident pays no sobretaxa. -/
theorem sobretaxa_nao_residente (e r rmmg : Int) : baseSobretaxa false e r rmmg = 0 := by
  simp [baseSobretaxa]

/-- The tax credit is never negative and never exceeds the collection it is applied to. -/
theorem creditoFiscal_limites {c : Int} (h : 0 ≤ c) (a b d : Int) :
    0 ≤ creditoFiscal c a b d ∧ creditoFiscal c a b d ≤ c := by
  unfold creditoFiscal
  split
  · exact ⟨Int.le_refl _, h⟩
  · rename_i hd
    refine ⟨?_, Int.min_le_left _ _⟩
    apply Int.le_min.2
    refine ⟨h, Int.ediv_nonneg (Int.mul_nonneg h (Int.le_max_left _ _)) (by omega)⟩

/-- The deductions of n.º 2 a) and b) never make the sobretaxa negative nor larger than the collection. -/
theorem sobretaxaAntesDeRetencoes_limites (coleta ded a b d : Int) (h : 0 ≤ coleta) (hd : 0 ≤ ded) :
    0 ≤ sobretaxaAntesDeRetencoes coleta ded a b d ∧ sobretaxaAntesDeRetencoes coleta ded a b d ≤ coleta := by
  unfold sobretaxaAntesDeRetencoes
  have h0 : 0 ≤ coletaAposDependentes coleta ded := Int.le_max_left _ _
  have h1 := creditoFiscal_limites h0 a b d
  have h2 : coletaAposDependentes coleta ded ≤ coleta := by
    unfold coletaAposDependentes; simp only [Int.max_def]; split <;> omega
  omega

/-- A refund and an amount still to pay are never both positive, and exactly one of the three situations holds:
refund, payment, or an exact match (n.º 2 c)). -/
theorem reembolso_ou_pagamento (devida retido : Int) :
    (0 < reembolsoSobretaxa devida retido → sobretaxaAPagar devida retido = 0) ∧
    (0 < sobretaxaAPagar devida retido → reembolsoSobretaxa devida retido = 0) ∧
    (reembolsoSobretaxa devida retido = 0 → sobretaxaAPagar devida retido = 0 → devida = retido) := by
  unfold reembolsoSobretaxa sobretaxaAPagar
  omega

/-- The refund is positive exactly when more was withheld than is due. -/
theorem reembolso_pos_iff (devida retido : Int) : 0 < reembolsoSobretaxa devida retido ↔ devida < retido := by
  unfold reembolsoSobretaxa; omega

/-- Income that does not exceed the RMMG (after the deductions) is never withheld upon. -/
theorem retencao_zero_ate_rmmg (r a c m : Int) (h : r ≤ a + c + m) : retencaoSobretaxa r a c m = 0 := by
  unfold retencaoSobretaxa scaled
  have : max 0 (r - a - c - m) = 0 := by rw [Int.max_def]; split <;> omega
  rw [this]; simp

/-- The withholding is monotone in the rendimento. -/
theorem retencaoSobretaxa_mono (r r' a c m : Int) (h : r ≤ r') :
    retencaoSobretaxa r a c m ≤ retencaoSobretaxa r' a c m := by
  unfold retencaoSobretaxa scaled taxaSobretaxa
  have : max 0 (r - a - c - m) ≤ max 0 (r' - a - c - m) := by
    simp only [Int.max_def]; split <;> split <;> omega
  exact Int.mul_le_mul_of_nonneg_right this (by decide)

/-- The refund of IVA outside 2015 exists only for the operations of art. 130 n.º 2. -/
theorem restituicaoIVA_fora_de_2015 (d : Date) (iva : Int) (hd : d.y ≠ 2015) (a b _c : Bool) :
    restituicaoIVA d iva false a b = none := by
  unfold restituicaoIVA repristinado
  have : (d.y == 2015) = false := by simpa using hd
  simp [this]

/-- The refund is never more than the IVA suportado (100 % is the maximum). -/
theorem restituicaoIVA_le (d : Date) (iva : Int) (h : 0 ≤ iva) (a b c : Bool) (x : Int)
    (hx : restituicaoIVA d iva a b c = some x) : x ≤ scaled iva 100000 := by
  unfold restituicaoIVA at hx
  unfold scaled taxaRestituicaoIVA at *
  split at hx
  · have := Option.some.inj hx
    simp at this; omega
  · split at hx
    · have := Option.some.inj hx
      simp at this; omega
    · simp at hx

/-- The AT retention is at most 3 % of the product and is never negative for a non-negative product. -/
theorem retencaoAT_limites (p : Int) (h : 0 ≤ p) : 0 ≤ retencaoAT p ∧ retencaoAT p * 100 ≤ p * 3 := by
  unfold retencaoAT
  omega

/-- The earmark never exceeds the cap of EUR 30 000 000, under either reading. -/
theorem consignacao_le_limite (p : Int) :
    consignacaoFundo p ≤ limiteConsignacao ∧ consignacaoSemRetencao p ≤ limiteConsignacao := by
  unfold consignacaoFundo consignacaoSemRetencao
  exact ⟨Int.min_le_left _ _, Int.min_le_left _ _⟩

/-- The readings of art. 229 differ: with a product of EUR 30 500 000 the fund gets less than the cap if the 3 %
is taken first, but exactly the cap if it is not. -/
theorem consignacao_leituras_divergem :
    consignacaoFundo (30500000 * 10000) < consignacaoSemRetencao (30500000 * 10000) := by decide

/-- The reading without retention never gives the fund less. -/
theorem consignacaoFundo_le_semRetencao (p : Int) (h : 0 ≤ p) :
    consignacaoFundo p ≤ consignacaoSemRetencao p := by
  unfold consignacaoFundo consignacaoSemRetencao retencaoAT
  omega

/-- Gasoline bears exactly twice the adicional of either kind of diesel. -/
theorem adicional_gasolina_dobro (c : Combustivel) (h : c ≠ .gasolina) : adicionalISP .gasolina = 2 * adicionalISP c := by
  cases c <;> simp_all [adicionalISP]

/-- The deadline of art. 234 is a valid calendar date and falls in 2015. -/
theorem prazoInventario_valido : Date.valid prazoComunicacaoInventario = true ∧ prazoComunicacaoInventario.y = 2015 := by
  decide

/-- A person who is not bound to communicate the inventory is always compliant. -/
theorem inventario_nao_obrigado (c : Option Date) (e : Bool) : cumpriuComunicacaoInventario false c e = true := by
  simp [cumpriuComunicacaoInventario]

/-- The exemption of art. 243 is lost if the creditor is resident or the loan is attributed to a Portuguese
establishment. -/
theorem schuldschein_sem_isencao (a b : Bool) (h : a = false ∨ b = true) : isencaoJurosSchuldschein a b = false := by
  cases a <;> cases b <;> simp_all [isencaoJurosSchuldschein]

/-- The negligent frame of a legal person equals the frame of the ordinary conduct of a natural person (doubling and
halving cancel), and the minimum never exceeds the maximum. -/
theorem quadroCoima_pessoaColetiva_negligente : quadroCoima true true = quadroCoima false false := by decide

theorem quadroCoima_min_le_max (c n : Bool) : (quadroCoima c n).1 ≤ (quadroCoima c n).2 := by
  cases c <;> cases n <;> decide

/-- Negligence is authorised for every crime but the false customs declaration, and never with prison. -/
theorem negligencia_so_com_multa (c : CrimeDuplaUtilizacao) (p m : Nat) (h : penaDentroDaAutorizacao c true p m = true) :
    c ≠ .declaracaoAduaneiraFalsa ∧ p = 0 ∧ m ≤ 360 := by
  cases c <;> simp [penaDentroDaAutorizacao, maxMultaNegligenciaDias] at h ⊢ <;> omega

/-- The only crime that cannot be punished with prison is the possession in circulation of non-European goods. -/
theorem sem_prisao_so_detencao (c : CrimeDuplaUtilizacao) : maxPrisaoAnos c = 0 ↔ c = .detencaoEmCirculacaoSemLicenca := by
  cases c <;> simp [maxPrisaoAnos]

/-- For every crime for which negligence is punishable, the intentional maximum fine is at least the negligent one. -/
theorem negligencia_menos_que_dolo (c : CrimeDuplaUtilizacao) (h : c ≠ .declaracaoAduaneiraFalsa) :
    360 ≤ maxMultaDias c := by
  cases c <;> simp_all [maxMultaDias]

/-- The SIPI minimum capital is a single value, not a floor: any other amount is outside the authorisation. -/
theorem capitalSIPI_unico (c : Int) (h : capitalMinimoSIPIAutorizado c true = true) : c = 500000000 := by
  simpa [capitalMinimoSIPIAutorizado] using h

/-- No kind of operation of the authorised tax on financial transactions can be taxed above 0,3 %. -/
theorem taxaTransacao_max (t : Nat) (x : Int) (h : taxaTransacaoAutorizada t x = true) : x ≤ 300 := by
  unfold taxaTransacaoAutorizada taxasMaximasTransacoesFinanceiras at h
  rcases t with _ | _ | _ | t
  · simp at h; exact Int.le_trans h.2 (by decide)
  · simp at h; exact Int.le_trans h.2 (by decide)
  · simp at h; exact Int.le_trans h.2 (by decide)
  · simp at h

/-- The two readings of art. 253 are not equivalent: with sales of 1 200 € a year (100 € a month), a
budget of 1 200 € is allowed by the yearly mean and not by the monthly one. -/
theorem leituras_253_divergem :
    orcamentacaoPermitida 120000 (List.replicate 36 10000) = true ∧
    ¬ 120000 ≤ limiteMensal (List.replicate 36 10000) := by decide

/-- Lei 11/2013 is in force on 2015-12-31, and neither on 2016-01-01 nor before 2013. -/
theorem lei11_2013_fronteira :
    lei11Vigente ⟨2015, 12, 31⟩ = true ∧ lei11Vigente ⟨2016, 1, 1⟩ = false ∧
    lei11Vigente ⟨2012, 12, 31⟩ = false := by decide

/-- The Banif ceiling is exactly 1 766 000 000 euros; a bigger increase, or one without despacho, is not
authorised. -/
theorem banif_limite :
    aumentoCapitalBanifAutorizado limiteAumentoCapitalBanif true true = true ∧
    aumentoCapitalBanifAutorizado (limiteAumentoCapitalBanif + 1) true true = false ∧
    aumentoCapitalBanifAutorizado 0 true false = false := by decide

/-- 30 days after a notification of 15 January 2015 is a Saturday, 14 February. After one of 16
January it is a Sunday, and the deadline is Monday, 16 February. -/
theorem prazo159_exemplo :
    prazoTransferenciaAposNotificacao ⟨2015, 1, 15⟩ = ⟨2015, 2, 14⟩ ∧
    prazoTransferenciaAposNotificacao ⟨2015, 1, 16⟩ = ⟨2015, 2, 16⟩ := by
  decide +kernel

end Law.Acts.Lei_82_B_2014.P004
