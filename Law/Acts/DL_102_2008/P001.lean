import Law.Common
import Law.Prazos.Counting
import Law.IVA.Rates
import Law.IVA.Regimes

/-!
# Código do IVA (DL 102/2008, anexo IV): incidence, chargeability, waiver, suspensive regimes, declarations, archive

## Articles formalized
CIVA 1 (objective scope, definitions), 2 (taxable persons, reverse charge, public bodies), 3 (supply of goods),
6-A (10 000 € threshold for cross-border B2C supplies), 7 (chargeable event), 12 (waiver of the exemption),
15 (suspensive regimes, vehicles, gifts), 32 and 33 (declarations of changes and of cessation), 34 (when activity
ceases), 35 (processing and effects of the declarations), 49 (base of VAT-inclusive records), 51-A and 52
(conservation periods), 52-A (turnover definitions), 56 (impediments to the small-business exemption).

## Modelling choices and readings
* Money is an integer number of cents and rates are in milli-percent, the units of `Law.Common`, written `Int`. Facts left to judgment or to another act are named
  `Bool` inputs. Periods in months or years end on the corresponding day (`Law.Prazos.addMonths`); periods in days are
  nominal (last day = trigger + n). The general rules on counting (day equivalences, transfer of an end falling on a
  closed day) are in `Law.Prazos.Counting` and are not applied here.
* CIVA 1 n.º 2: the DB text has two versions of alínea d). They differ only in Campione d'Italia and the Italian waters
  of Lake Lugano (`alineaD_versoes`); the wider one is used. It is treated as an artefact of the text, not as a finding.
* CIVA 2 n.º 3: when a listed activity of a public body is carried on to a non-significant extent, we go back to the
  n.º 2 test instead of excluding the body outright.
* CIVA 6-A n.ºs 1 c) and 2 c), "não seja superior, no ano civil anterior ou no ano civil em curso, a 10 000": read as
  "in neither year". `limiar_leituras` gives the exact cases where the literal "in at least one of the two years"
  would differ, once n.º 3 is applied: previous year above, current year still within. n.º 3 ("a partir da data em
  que … seja excedido") is applied by counting the current-year total up to the end of the day of the operation.
* CIVA 7 gives the moment before the invoicing rule of CIVA 8, which often displaces it; CIVA 8 is not in this file.
* CIVA 7 n.º 9: when the payment period is longer than 12 months, tax is due at the end of each 12-month period counted
  from its start, even where that falls after the end of the payment period (`continuado_18_meses`).
* CIVA 2 n.º 1: e) and h) ask for no base here "a partir do qual" the supply is made, g) for no base here at all; the two
  tests are kept apart (`base_alheia_a_operacao`).
* CIVA 12 n.º 3: the lock applies to the option of n.ºs 1 and 2. The waivers of n.ºs 4 and 5 (real estate) follow
  special legislation (n.º 6), so only their opening conditions are encoded.
* CIVA 15 n.º 9: the percentages of DL 143/86, 3.º-A n.º 2, are missing from the DB ("ver quadro no documento
  original"), so the percentage is a parameter.
* CIVA 32 n.º 3: "factos sujeitos a registo … e a entidades inscritas … que não estejam sujeitas a registo" is read as
  two alternative cases; read cumulatively it would never apply (`dispensa32_cumulativa_vazia`).
* CIVA 49: "a unidade mais próxima" does not say whether the unit is the euro or the cent, so the unit is a parameter.
* CIVA 56 n.º 2 a): "nos 12 meses seguintes ao da cessação" is read as the 12 calendar months after the month of
  cessation; `impedimento_leituras` shows a date on which this differs from 12 months counted from the day.

## Findings
* CIVA 49 gives divisors only for a rate "6 %", "13 %" and "23 %", while CIVA 18 n.º 3 allows lower regional rates: 4, 9
  and 16 % in Açores (DLR 2/1999/A, 7.º) and a reduced rate of 4 % in Madeira (DLR 6/2024/M, 21.º). None of these has a
  divisor (`art49_sem_divisor_regional`), and using the mainland divisor of the same category understates the base
  (`art49_exemplo_acores`, `art49_divisor_continental_subavalia`). Depends on reading the three cases as the whole rule;
  the gap is easily filled by analogy (100 + rate), and the final words accept other methods giving "idêntico resultado".
  The other Madeira rates are not used: the DB states them only in DL 347/85, revoked by Lei 12/2022, 329.º n.º 1 a).

## Left out
CIVA 1 n.º 2 a), f), g), h) and o) (descriptive definitions with no condition to decide), CIVA 2 n.º 4 and 3 n.º 5 (powers of the Minister and of the tax authority), the limits of the portarias in CIVA 3
n.ºs 6 and 7, the content of annexes C, D and E, CIVA 15 n.º 2, 52 n.º 3 (references to other legislation), the form
and authentication of the declarations (35 n.ºs 1 and 2).
-/

namespace Law.Acts.DL_102_2008.P001

open Law.Prazos (addMonths)

/-! ## CIVA 1 — objective scope -/

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 1 (vigor 2020-08-29). The three kinds of taxed operation. -/
inductive Operacao
  /-- a) supply of goods or services. -/
  | interna (noTerritorio onerosa porSujeitoPassivoAgindoComoTal : Bool)
  /-- b) importation of goods. -/
  | importacao
  /-- c) intra-Community operation as defined in the RITI. -/
  | intracomunitaria (noTerritorio definidaNoRITI : Bool)

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 1 a), b), c) (vigor 2020-08-29). Whether an operation is within VAT. -/
def sujeitaIVA : Operacao → Bool
  | .interna t o s => t && o && s
  | .importacao => true
  | .intracomunitaria t d => t && d

/-- Territories named in CIVA 1 n.ºs 2 and 4. `estadoMembro` is the ordinary territory of a Member State, `fora`
any country outside the Union. -/
inductive Territorio
  | estadoMembro | fora
  | helgoland | busingen | ceuta | melilha | livigno
  | canarias | francesesTFUE | monteAtos | angloNormandas | aland | campione | aguasLugano
  | monaco | ilhaDeMan | akrotiriDhekelia
  deriving DecidableEq

inductive Zona
  | comunidade | paisTerceiro | territorioTerceiro
  deriving DecidableEq

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 2 d) (vigor 2020-08-29). The longer of the two versions of alínea d). -/
def alineaDLonga (t : Territorio) : Bool :=
  t ∈ [.canarias, .francesesTFUE, .monteAtos, .angloNormandas, .aland, .campione, .aguasLugano]

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 2 d) (vigor 2020-08-29). The shorter version, also in the DB text. -/
def alineaDCurta (t : Territorio) : Bool :=
  t ∈ [.canarias, .francesesTFUE, .monteAtos, .angloNormandas, .aland]

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 2 b), c), d) and n.º 4 (vigor 2020-08-29). Status of each territory for
VAT. Monaco is treated as France, the Isle of Man as the United Kingdom and Akrotiri and Dhekelia as Cyprus;
`reinoUnidoMembro` says whether the United Kingdom is a Member State on the relevant date. -/
def zona (reinoUnidoMembro : Bool) : Territorio → Zona
  | .estadoMembro | .monaco | .akrotiriDhekelia => .comunidade
  | .ilhaDeMan => if reinoUnidoMembro then .comunidade else .paisTerceiro
  | .fora | .helgoland | .busingen | .ceuta | .melilha | .livigno => .paisTerceiro
  | t => if alineaDLonga t then .territorioTerceiro else .comunidade

/-- The two versions of alínea d) differ exactly in Campione d'Italia and the waters of Lake Lugano. -/
theorem alineaD_versoes (t : Territorio) :
    alineaDLonga t ≠ alineaDCurta t ↔ t = .campione ∨ t = .aguasLugano := by
  cases t <;> decide

/-- A place of departure or arrival: the Member State it is in (`none` outside the Community). -/
abbrev Lugar := Option Nat

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 2 e) and n.º 5 (vigor 2020-08-29). Intra-Community transport of goods:
departure and arrival in different Member States, or a transport inside one Member State directly linked to an
intra-Community transport of the same goods (n.º 5). -/
def transporteIntracomunitarioBens (partida chegada : Lugar) (ligadoATransporteIntracom : Bool) : Bool :=
  match partida, chegada with
  | some a, some b => a != b || ligadoATransporteIntracom
  | _, _ => false

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 2 j) (vigor 2020-08-29). Short-term hiring of a means of transport: at
most 30 days, or at most 90 days for a vessel. -/
def locacaoCurtaDuracao (embarcacao : Bool) (dias : Nat) : Bool :=
  decide (dias ≤ if embarcacao then 90 else 30)

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 2 i) (vigor 2020-08-29). Taxable dealer in gas, electricity, heat or
cold: activity of buying them for resale, with non-significant own consumption. -/
def revendedorEnergia (adquireParaRevenda consumoProprioSignificativo : Bool) : Bool :=
  adquireParaRevenda && !consumoProprioSignificativo

inductive TipoVale
  | finalidadeUnica | finalidadeMultipla
  deriving DecidableEq

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 2 l), m), n) (vigor 2020-08-29). Classification of an instrument as a
voucher. It must give the right to obtain determined or determinable goods or services from identified suppliers and to
be used as consideration; mere means of payment and discount vouchers are not vouchers (`none`). It is single-purpose
iff everything needed to determine the tax is known when it is issued or transferred. -/
def classificaVale (direitoABensOuServicos usavelComoContraprestacao meroPagamentoOuDesconto
    elementosImpostoConhecidos : Bool) : Option TipoVale :=
  if direitoABensOuServicos && usavelComoContraprestacao && !meroPagamentoOuDesconto then
    some (if elementosImpostoConhecidos then .finalidadeUnica else .finalidadeMultipla)
  else none

/-- Facts of a sale of goods sent to a customer. `origem` is `none` for a third country or third territory. -/
structure VendaExpedida where
  origem : Lugar
  destino : Lugar
  /-- Dispatched by or on behalf of the supplier, even if it intervenes only indirectly. -/
  expedidaPeloFornecedor : Bool
  /-- The customer is under a regime taxing intra-Community acquisitions in the Member State of arrival. -/
  adquirenteTributadoAquisicoes : Bool
  adquirenteParticular : Bool
  transporteNovo : Bool
  instalarOuMontar : Bool

/-- The two conditions common to alíneas p) and q). -/
def condicoesDistancia (v : VendaExpedida) : Bool :=
  (!v.adquirenteTributadoAquisicoes || v.adquirenteParticular) && !v.transporteNovo && !v.instalarOuMontar

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 2 p) (vigor 2020-08-29). Distance sale of imported goods: dispatched from
a third country or territory to a customer in a Member State. -/
def vendaDistanciaImportados (v : VendaExpedida) : Bool :=
  v.expedidaPeloFornecedor && v.origem.isNone && v.destino.isSome && condicoesDistancia v

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 2 q) (vigor 2020-08-29). Intra-Community distance sale: dispatched from a
Member State other than the one of arrival. -/
def vendaDistanciaIntracom (v : VendaExpedida) : Bool :=
  v.expedidaPeloFornecedor && v.origem.isSome && v.destino.isSome && v.origem != v.destino && condicoesDistancia v

/-- No sale is both a distance sale of imported goods and an intra-Community distance sale. -/
theorem vendasDistancia_disjuntas (v : VendaExpedida) :
    ¬ (vendaDistanciaImportados v = true ∧ vendaDistanciaIntracom v = true) := by
  cases h : v.origem <;> simp [vendaDistanciaImportados, vendaDistanciaIntracom, h]

/-- A stop of a passenger transport. `desembarque` refers to passengers who boarded in the Community. -/
structure Escala where
  naComunidade : Bool
  embarque : Bool
  desembarque : Bool

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 3 b) (vigor 2020-08-29). Place of departure: first place in the Community
where boarding is planned, even after a start or stop outside it (index in the route). -/
def lugarPartida (rota : List Escala) : Option Nat :=
  (List.range rota.length).find? fun i => (rota[i]?).any fun e => e.naComunidade && e.embarque

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 3 c) (vigor 2020-08-29). Place of arrival: last place in the Community
where passengers who boarded in the Community are to leave, even before a stop or destination outside it. -/
def lugarChegada (rota : List Escala) : Option Nat :=
  (List.range rota.length).reverse.find? fun i => (rota[i]?).any fun e => e.naComunidade && e.desembarque

/-- Source: DL 102/2008 [anexo4] art. 1 n.º 3 a) (vigor 2020-08-29). The part of a route from stop `i` to stop `j` is
an intra-Community passenger transport: both ends in the Community and no stop in a third country between them. With
the first and last stops as `i` and `j` this is the first half of the alínea. Outward and return journeys are two
routes (alínea d)), so each is tested separately. -/
def trocoIntracomPassageiros (rota : List Escala) (i j : Nat) : Bool :=
  decide (i < j) && decide (j < rota.length) &&
    (List.range rota.length).all fun k => !(decide (i ≤ k) && decide (k ≤ j)) || (rota[k]?).any (·.naComunidade)

/-! ## CIVA 2 — taxable persons -/

/-- Source: DL 102/2008 [anexo4] art. 2 n.º 1 a) (vigor 2026-11-06). Taxable person by activity: independent, and
either habitual economic activity, or one taxable operation that is connected with such an activity or that falls
within the scope of IRS or IRC. -/
def sujeitoPassivoActividade (independente habitual umaSoOperacao conexaComActividade incideIRSouIRC : Bool) : Bool :=
  independente && (habitual || (umaSoOperacao && (conexaComActividade || incideIRSouIRC)))

/-- Who buys. -/
structure Adquirente where
  /-- Person of n.º 1 a). -/
  alineaA : Bool
  /-- Other legal person that must be registered for the purposes of RITI 25 (n.º 5). -/
  colectivaRITI25 : Bool
  /-- Seat, fixed establishment or domicile in the national territory. -/
  estabelecidoPT : Bool
  /-- Carries on operations that give the right to total or partial deduction. -/
  operacoesComDeducao : Bool
  /-- Dealer in gas, electricity, heat or cold (CIVA 1 n.º 2 i)). -/
  revendedorEnergia : Bool

/-- Who sells. -/
structure Transmitente where
  sujeitoPassivo : Bool
  /-- Seat, fixed establishment or domicile here from which the supply is made (the test of e) and h)). -/
  basePT : Bool
  /-- Seat, fixed establishment or domicile here that plays no part in the supply. It excludes g), which asks for no
  base here at all, but not e) or h). -/
  outraBasePT : Bool
  /-- Has a representative under CIVA 30. -/
  representante : Bool
  /-- Self-consumer who is in the normal regime only because of these electricity supplies. -/
  autoconsumidorSoPorIsto : Bool

/-- What is bought. -/
inductive Compra
  /-- Services within CIVA 6 n.º 6 a). -/
  | servicos6a
  /-- Gas, electricity, heat or cold through networks, in the conditions of CIVA 6 n.º 4. -/
  | energiaRede
  /-- Goods or services of annex E, in the national territory. -/
  | anexoE (servico : Bool)
  /-- Construction services, including repair, upkeep and demolition of immovable property, as a contract or
  subcontract. -/
  | construcaoCivil
  /-- Emission rights, certified emission reductions or emission reduction units. -/
  | direitosEmissao
  /-- Cork, wood, pine cones and pine nuts in shell. -/
  | corticaMadeiraPinhas
  /-- Electricity from self-consumption units, with the installed power in kW. -/
  | electricidadeAutoconsumo (potenciaKW : Nat)
  /-- Other goods in the national territory. -/
  | outrosBens
  /-- Other services in the national territory. -/
  | outrosServicos

def Compra.eServico : Compra → Bool
  | .servicos6a | .construcaoCivil | .direitosEmissao | .outrosServicos => true
  | .anexoE servico => servico
  | _ => false

/-- Source: DL 102/2008 [anexo4] art. 2 n.º 1 e) and n.º 5 (vigor 2026-11-06). Buyer liable for services of CIVA 6
n.º 6 a) supplied by someone without a base here; n.º 5 adds legal persons that must register under RITI 25. -/
def alineaE (a : Adquirente) (t : Transmitente) : Compra → Bool
  | .servicos6a => (a.alineaA || a.colectivaRITI25) && !t.basePT
  | _ => false

/-- Source: DL 102/2008 [anexo4] art. 2 n.º 1 g) and n.º 5 (vigor 2026-11-06). Buyer liable for any supply made here
by a taxable person with neither a base nor a representative here; the extension of n.º 5 covers only services.
`efectuadaNoTerritorio` says whether the supply is made in the national territory. -/
def alineaG (a : Adquirente) (t : Transmitente) (efectuadaNoTerritorio : Bool) (c : Compra) : Bool :=
  (a.alineaA || (a.colectivaRITI25 && c.eServico)) && efectuadaNoTerritorio && t.sujeitoPassivo && !t.basePT &&
    !t.outraBasePT && !t.representante

/-- Source: DL 102/2008 [anexo4] art. 2 n.º 1 h), i), j), l), m), n) (vigor 2026-11-06). Buyer liable because of what
is bought: network energy from a supplier without a base here; annex E goods and services from a taxable person, if
the buyer can deduct; construction services; emission rights; cork, wood and pine products; electricity from
self-consumption units of at most 1 MW sold to a dealer. -/
def adquirentePelaNatureza (a : Adquirente) (t : Transmitente) : Compra → Bool
  | .energiaRede => a.alineaA && !t.basePT
  | .anexoE _ => a.alineaA && a.operacoesComDeducao && t.sujeitoPassivo
  | .construcaoCivil => a.alineaA && a.estabelecidoPT
  | .direitosEmissao => a.alineaA && a.estabelecidoPT && a.operacoesComDeducao
  | .corticaMadeiraPinhas => a.alineaA && a.estabelecidoPT && a.operacoesComDeducao
  | .electricidadeAutoconsumo kw =>
      a.revendedorEnergia && a.estabelecidoPT && decide (kw ≤ 1000) && t.autoconsumidorSoPorIsto
  | _ => false

/-- Source: DL 102/2008 [anexo4] art. 2 n.º 1 e) to n) (vigor 2026-11-06). The buyer is the taxable person for the
purchase (reverse charge) under at least one alínea. -/
def adquirenteDevedor (a : Adquirente) (t : Transmitente) (efectuadaNoTerritorio : Bool) (c : Compra) : Bool :=
  alineaE a t c || alineaG a t efectuadaNoTerritorio c || adquirentePelaNatureza a t c

/-- A taxable supplier with an establishment here that takes no part in the supply: the buyer is liable for services of
CIVA 6 n.º 6 a) (alínea e)) but not for other services made here (alínea g)). -/
theorem base_alheia_a_operacao (a : Adquirente) (t : Transmitente) (ha : a.alineaA = true) (hb : t.basePT = false)
    (ho : t.outraBasePT = true) :
    adquirenteDevedor a t true .servicos6a = true ∧ adquirenteDevedor a t true .outrosServicos = false := by
  simp [adquirenteDevedor, alineaE, alineaG, adquirentePelaNatureza, ha, hb, ho]

/-- For purchases from a supplier established here, construction is the only one of the cases i), j), l), m) in which a
business that cannot deduct anything becomes liable for the tax. -/
theorem construcao_sem_deducao (a : Adquirente) (t : Transmitente) (ha : a.alineaA = true)
    (he : a.estabelecidoPT = true) (hd : a.operacoesComDeducao = false) (hb : t.basePT = true) (s : Bool) :
    adquirenteDevedor a t true .construcaoCivil = true ∧ adquirenteDevedor a t true (.anexoE s) = false ∧
      adquirenteDevedor a t true .direitosEmissao = false ∧
      adquirenteDevedor a t true .corticaMadeiraPinhas = false := by
  simp [adquirenteDevedor, alineaE, alineaG, adquirentePelaNatureza, ha, he, hd, hb]

/-- Source: DL 102/2008 [anexo4] art. 2 n.º 1 b), c), d) (vigor 2026-11-06). Other grounds that make a person taxable
whatever its activity: importing goods under customs law, mentioning VAT unduly on an invoice, carrying out
intra-Community operations under the RITI. -/
def sujeitoPassivoPorActo (realizaImportacao mencionaIVAIndevido operacoesRITI : Bool) : Bool :=
  realizaImportacao || mencionaIVAIndevido || operacoesRITI

/-- Source: DL 102/2008 [anexo4] art. 2 n.º 3 a) to l) (vigor 2026-11-06). Activities for which public bodies are in
any case taxable. -/
inductive ActividadePublica
  | telecomunicacoes | aguaGasElectricidade | transporteBens | portosAeroportos | transportePessoas | bensNovosParaVenda
  | organismosAgricolas | feirasExposicoes | armazenagem | cantinas | radioTelevisao
  /-- Any activity not listed. -/
  | outra
  deriving DecidableEq

/-- Source: DL 102/2008 [anexo4] art. 2 n.ºs 2 and 3 (vigor 2026-11-06). Whether the State or another public body is
taxable for an operation that would otherwise make it taxable: always for a listed activity carried on to a
significant extent; otherwise not when it acts under its public powers without distorting competition. -/
def entidadePublicaSujeita (act : ActividadePublica) (significativa poderesAutoridade distorcaoConcorrencia : Bool) :
    Bool :=
  (act != .outra && significativa) || !(poderesAutoridade && !distorcaoConcorrencia)

/-- Public powers protect a public body exactly when there is no distortion of competition and the activity is either
not listed or not significant. -/
theorem entidadePublica_nao_sujeita_iff (act : ActividadePublica) (s p d : Bool) :
    entidadePublicaSujeita act s p d = false ↔ p = true ∧ d = false ∧ (act = .outra ∨ s = false) := by
  cases act <;> cases s <;> cases p <;> cases d <;> decide

/-! ## CIVA 3 — supply of goods -/

/-- Facts that may amount to a supply of goods. -/
inductive Facto3
  /-- n.º 1: transfer for consideration of tangible goods (electricity, gas, heat and cold included, n.º 2) in the
  manner of an owner. -/
  | transferenciaOnerosa
  /-- a) handover under a lease with a transfer-of-ownership clause binding on both parties. -/
  | locacaoComTransferencia (vinculaAmbas : Bool)
  /-- b) handover of movables sold with retention of title until payment. -/
  | reservaPropriedade
  /-- c) transfer between principal and commission agent, or on consignment. -/
  | comissaoOuConsignacao
  /-- d) goods sent on consignment, delivered on `entrega` and perhaps returned on `devolucao`, seen on `hoje`. -/
  | consignacaoNaoDevolvida (entrega : Date) (devolucao : Option Date) (hoje : Date)
  /-- e) movables made or assembled to order; whether all materials came from the maker. -/
  | encomenda (materiaisTodosDoProdutor : Bool)
  /-- f) permanent private use or free transfer of business goods. -/
  | autoconsumoOuGratuita (houveDeducao amostraOuOferta : Bool)
  /-- g) allocation to an exempt sector, or business use of goods of CIVA 21 n.º 1. -/
  | sectorIsentoOuBens21 (houveDeducao : Bool)

/-- Source: DL 102/2008 [anexo4] art. 3 n.º 3 d) (vigor 2021-01-01). Last day for returning goods sent on
consignment: one year from delivery to the recipient. -/
def fimConsignacao (entrega : Date) : Date := addMonths entrega 12

/-- Source: DL 102/2008 [anexo4] art. 3 n.ºs 1, 2, 3 and 7 (vigor 2021-01-01). Whether the fact is a supply of goods.
Alíneas f) and g) require that tax on the goods was deducted, in whole or in part; f) excludes samples and small gifts
(n.º 7, see `ofertasExcluidas`) and leaves aside the immovables governed by CIVA 26. -/
def eTransmissao : Facto3 → Bool
  | .transferenciaOnerosa | .reservaPropriedade | .comissaoOuConsignacao => true
  | .locacaoComTransferencia v => v
  | .consignacaoNaoDevolvida e dev hoje =>
      decide (fimConsignacao e < hoje) && !(dev.any fun d => decide (d ≤ fimConsignacao e))
  | .encomenda todos => todos
  | .autoconsumoOuGratuita ded excl => ded && !excl
  | .sectorIsentoOuBens21 ded => ded

/-- Source: DL 102/2008 [anexo4] art. 3 n.º 3 c) (vigor 2021-01-01). Who is the buyer between principal and agent: the
agent in a commission to sell, the principal in a commission to buy. -/
inductive Comprador | comissario | comitente deriving DecidableEq

/-- Source: DL 102/2008 [anexo4] art. 3 n.º 3 c) (vigor 2021-01-01). -/
def compradorNaComissao (comissaoDeVenda : Bool) : Comprador := if comissaoDeVenda then .comissario else .comitente

/-- Source: DL 102/2008 [anexo4] art. 3 n.º 4 (vigor 2021-01-01). Transfer, for consideration or free, of a business,
of a whole estate or of a part able to form an independent branch of activity, to someone who is or thereby becomes a
taxable person of CIVA 2 n.º 1 a): not a supply. -/
def trespasseExcluido (estabelecimentoOuPatrimonioOuRamo adquirenteSujeitoPassivoA : Bool) : Bool :=
  estabelecimentoOuPatrimonioOuRamo && adquirenteSujeitoPassivoA

/-- Source: DL 102/2008 [anexo4] art. 3 n.º 6 (vigor 2021-01-01). Documented handovers by an agricultural cooperative
to its members of goods from the first processing of what they delivered, not packed for trade and within family
consumption: not supplies. Amounts are in any common unit; the limits are those set by portaria. -/
def cedenciaCooperativaExcluida (documentada aosSocios primeiraTransformacao embaladoParaComercio : Bool)
    (quantidade consumoFamiliar : Nat) : Bool :=
  documentada && aosSocios && primeiraTransformacao && !embaladoParaComercio && decide (quantidade ≤ consumoFamiliar)

/-- Source: DL 102/2008 [anexo4] art. 3 n.º 7 (vigor 2021-01-01). Gifts outside n.º 3 f): each worth at most 50 € and
together at most 5 per thousand of the previous civil year's turnover, in line with commercial usage. (Samples, the
other case of n.º 7, have no amount limit.) -/
def ofertasExcluidas (conformeUsos : Bool) (valoresUnitarios : List Int) (volumeReferencia : Int) : Bool :=
  conformeUsos && valoresUnitarios.all (fun v => decide (v ≤ 5000)) &&
    decide (valoresUnitarios.sum * 1000 ≤ 5 * volumeReferencia)

/-- Source: DL 102/2008 [anexo4] art. 3 n.º 8 (vigor 2021-01-01). Turnover used in the first year of activity: the
expected one, corrected in the last periodic return of the year if the final figure is lower. -/
def volumeInicioActividade (esperado definitivo : Int) : Int :=
  if definitivo < esperado then definitivo else esperado

/-- In the first year the correction only goes down: gifts accepted on the final reference are also within 5 per
thousand of both the expected and the real turnover. A business that grows more than expected gains no extra room. -/
theorem ofertas_inicio (u : Bool) (vs : List Int) (esp defi : Int)
    (h : ofertasExcluidas u vs (volumeInicioActividade esp defi) = true) :
    vs.sum * 1000 ≤ 5 * esp ∧ vs.sum * 1000 ≤ 5 * defi := by
  simp only [ofertasExcluidas, volumeInicioActividade, Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 := h.2
  split at h2 <;> omega

/-- Source: DL 102/2008 [anexo4] art. 3 n.º 9 (vigor 2021-01-01). A taxable person that facilitates sales through
an electronic interface is treated as having bought and sold the goods: distance sales of imported goods in consignments of intrinsic value up to 150 €. -/
def interfaceImportados (facilita vendaDistanciaImportados : Bool) (valorIntrinseco : Int) : Bool :=
  facilita && vendaDistanciaImportados && decide (valorIntrinseco ≤ 15000)

/-- Source: DL 102/2008 [anexo4] art. 3 n.º 10 (vigor 2021-01-01). The same for supplies inside the Union by a taxable
person not established in it to someone who is not a taxable person, with no value limit. -/
def interfaceIntraUniao (facilita transmissaoNaUniao fornecedorEstabelecidoUE adquirenteSujeitoPassivo : Bool) :
    Bool :=
  facilita && transmissaoNaUniao && !fornecedorEstabelecidoUE && !adquirenteSujeitoPassivo

/-- The two supplies of a sale through an interface. -/
inductive Transmissao | aInterface | daInterface deriving DecidableEq

/-- Source: DL 102/2008 [anexo4] art. 3 n.º 11 (vigor 2021-01-01). When n.º 9 or 10 applies, the transport belongs to
the supply made by the interface (`none`: no deemed supplies). -/
def transporteAtribuidoA (importados intraUniao : Bool) : Option Transmissao :=
  if importados || intraUniao then some .daInterface else none

/-! ## CIVA 6-A — place of supply below the 10 000 € threshold -/

inductive Estado
  | pt
  | outro (n : Nat)
  deriving DecidableEq

/-- A B2C supply of telecommunications, broadcasting or electronic services, or an intra-Community distance sale of
goods, with a customer or arrival in a Member State. -/
structure OpB2C where
  /-- Member State of the supplier's seat, fixed establishment or domicile (`none`: none in the Union). -/
  base : Option Estado
  /-- The supplier has no seat, establishment or domicile in another Member State. -/
  baseUnica : Bool
  destino : Estado
  /-- Total net of VAT, in the previous civil year, of these operations directed to Member States other than `base`. -/
  totalAnoAnterior : Int
  /-- The same for the current civil year, up to the end of the day of this operation. -/
  totalAnoCorrente : Int
  /-- The supplier opted for taxation at destination (n.ºs 4 and 5). -/
  opcaoDestino : Bool

/-- Source: DL 102/2008 [anexo4] art. 6-A n.º 1 c), n.º 2 c) and n.º 3 (vigor 2021-01-01). The threshold test: total
not above 10 000 € in the previous nor in the current civil year; it fails from the day the threshold is exceeded. -/
def dentroLimiar (anterior corrente : Int) : Bool := decide (anterior ≤ 1000000) && decide (corrente ≤ 1000000)

/-- Source: DL 102/2008 [anexo4] art. 6-A n.ºs 1, 3 and 4 (vigor 2021-01-01). Supplier based only in Portugal, customer
or arrival in another Member State, threshold respected and no option: taxed in Portugal. -/
def derrogacaoPT (o : OpB2C) : Bool :=
  o.base == some .pt && o.baseUnica && o.destino != .pt && dentroLimiar o.totalAnoAnterior o.totalAnoCorrente &&
    !o.opcaoDestino

/-- Source: DL 102/2008 [anexo4] art. 6-A n.ºs 2, 3 and 5 (vigor 2021-01-01). Supplier based only in another Member
State, customer or arrival outside that State, threshold respected and no option: not taxed in Portugal. -/
def derrogacaoOutroEstado (o : OpB2C) : Bool :=
  o.base.any (· != .pt) && o.baseUnica && some o.destino != o.base &&
    dentroLimiar o.totalAnoAnterior o.totalAnoCorrente && !o.opcaoDestino

/-- Source: DL 102/2008 [anexo4] art. 6-A n.ºs 1 to 5 (vigor 2021-01-01). Whether the operation is taxable in Portugal:
the two derogations, and otherwise the general rule of destination (CIVA 6 n.ºs 9 h) and 10 h); RITI 10 a), 11 a)). -/
def tributavelPT (o : OpB2C) : Bool :=
  if derrogacaoPT o then true else if derrogacaoOutroEstado o then false else o.destino == .pt

/-- For a supplier based only in Portugal, a sale to another Member State is taxed in Portugal exactly while both
yearly totals are at most 10 000 € and there is no option. One cent more moves the tax to the other State. -/
theorem tributavelPT_fornecedor_nacional (o : OpB2C) (hb : o.base = some .pt) (hu : o.baseUnica = true)
    (hd : o.destino ≠ .pt) :
    tributavelPT o = true ↔
      o.totalAnoAnterior ≤ 1000000 ∧ o.totalAnoCorrente ≤ 1000000 ∧ o.opcaoDestino = false := by
  have h2 : derrogacaoOutroEstado o = false := by simp [derrogacaoOutroEstado, hb]
  have hd' : (o.destino == .pt) = false := by simpa using hd
  have hd'' : (o.destino != .pt) = true := by simpa using hd
  simp only [tributavelPT, h2, hd']
  simp [derrogacaoPT, hb, hu, hd'', dentroLimiar, and_assoc]

/-- For a supplier based only in another Member State, a sale to a customer in Portugal is the mirror image: taxed here
exactly when one of the totals is above 10 000 € or the supplier opted. -/
theorem tributavelPT_fornecedor_outro_estado (o : OpB2C) (n : Nat) (hb : o.base = some (.outro n))
    (hu : o.baseUnica = true) (hd : o.destino = .pt) :
    tributavelPT o = true ↔
      1000000 < o.totalAnoAnterior ∨ 1000000 < o.totalAnoCorrente ∨ o.opcaoDestino = true := by
  have h1 : derrogacaoPT o = false := by simp [derrogacaoPT, hb]
  have h2 : derrogacaoOutroEstado o =
      (dentroLimiar o.totalAnoAnterior o.totalAnoCorrente && !o.opcaoDestino) := by
    have e1 : (Estado.outro n != Estado.pt) = true := by simp
    have e2 : (some Estado.pt != some (Estado.outro n)) = true := by simp
    simp [derrogacaoOutroEstado, hb, hu, hd, e1, e2]
  unfold tributavelPT
  rw [h1, h2, hd]
  by_cases a : o.totalAnoAnterior ≤ 1000000 <;> by_cases c : o.totalAnoCorrente ≤ 1000000 <;>
    cases ho : o.opcaoDestino <;> simp [dentroLimiar, a, c] <;> omega

/-- The literal alternative for alínea c): within the limit in at least one of the two years, with n.º 3 still ending
the derogation when the current year passes the limit. -/
def dentroLimiarOu (anterior corrente : Int) : Bool :=
  (decide (anterior ≤ 1000000) || decide (corrente ≤ 1000000)) && decide (corrente ≤ 1000000)

/-- The two readings of "no ano civil anterior ou no ano civil em curso" differ exactly when the previous year was
above 10 000 € and the current one is still within it. -/
theorem limiar_leituras (a c : Int) :
    dentroLimiarOu a c ≠ dentroLimiar a c ↔ 1000000 < a ∧ c ≤ 1000000 := by
  by_cases ha : a ≤ 1000000 <;> by_cases hc : c ≤ 1000000 <;> simp [dentroLimiarOu, dentroLimiar, ha, hc] <;> omega

/-- Source: DL 102/2008 [anexo4] art. 6-A n.º 4 (vigor 2021-01-01). First year in which the option may be left: the
regime is kept for at least two civil years. `contaAnoDaOpcao` says whether the year in which the option took effect
counts as one of the two even if incomplete; the text does not decide it. -/
def primeiroAnoSemOpcao (efeito : Date) (contaAnoDaOpcao : Bool) : Nat :=
  if contaAnoDaOpcao || (efeito.m == 1 && efeito.d == 1) then efeito.y + 2 else efeito.y + 3

/-! ## CIVA 7 — when the tax is due -/

/-- Last day of the month of `t`. -/
def fimDoMes (t : Date) : Date := ⟨t.y, t.m, Date.daysInMonth t.y t.m⟩

/-- Cases of CIVA 7, with the dates each one depends on. -/
inductive Caso7
  /-- n.º 1 a): goods made available. -/
  | bens (disposicao : Date)
  /-- n.º 1 b): service performed. -/
  | servico (realizacao : Date)
  /-- n.º 1 c): importation, at the moment fixed by the customs rules. -/
  | importacao (momentoAduaneiro : Date)
  /-- n.º 2: the supplier must install or assemble. -/
  | comInstalacao (conclusao : Date)
  /-- n.ºs 3 and 9: continuous supply with successive payments. `inicio` and `fimPeriodo` bound the payment period
  (`none`: no periodicity fixed, `inicio` is then the start of the supply); `k` is the number of 12-month periods since
  `inicio` already taxed, used only under n.º 9. -/
  | continuado (inicio : Date) (fimPeriodo : Option Date) (k : Nat)
  /-- n.º 4: self-supplies of CIVA 3 n.º 3 f), g) and CIVA 4 n.º 2 a), b). -/
  | afectacao (momento : Date)
  /-- n.º 5: principal and agent; when the agent makes the goods available to the buyer. -/
  | comissao (disposicaoPeloComissario : Date)
  /-- n.º 6: consignment goods not returned within the year. -/
  | consignacaoNaoDevolvida (entrega : Date)
  /-- n.º 7: goods made available before the contract transfers ownership. -/
  | antesDosEfeitos (disposicao efeitos : Date) (locacaoOuReservaPropriedade : Bool)
  /-- n.º 8: goods under a regime of CIVA 5 n.º 2. -/
  | regimeSuspensivo (saida : Date)
  /-- n.º 10: vehicle tax due because of a later transformation or change of engine size or chassis. -/
  | transformacaoVeiculo (momento : Date)
  /-- n.º 11: fuel on consignment from a distributor. -/
  | combustivelConsignacao (leituraContadores : Date)
  /-- n.º 12: exempt intra-Community supply (RITI 14) made continuously, with the same dates as `continuado`. -/
  | intracomContinuada (inicio : Date) (fimPeriodo : Option Date) (k : Nat) (maisDeUmMes : Bool)
  /-- n.º 13: each transfer of a single-purpose voucher. -/
  | valeUnicoCessao (cessao : Date)
  /-- n.º 14: multi-purpose voucher, when the goods or services are supplied. -/
  | valeMultiploUso (transmissaoOuPrestacao : Date)
  /-- n.º 15 a): distinct taxable operation by the transferor of a multi-purpose voucher, such as promotion. -/
  | valeMultiploOutraOperacao (realizacao : Date)
  /-- n.º 15 b): the right given by a multi-purpose voucher lapses. -/
  | valeMultiploCaducidade (caducidade : Date) (contraprestacaoRestituida : Bool)
  /-- n.º 16: supplies to and by an electronic interface under CIVA 3 n.ºs 9 and 10. -/
  | viaInterface (pagamentoAceite : Date)

/-- Source: DL 102/2008 [anexo4] art. 7 n.ºs 3 and 9 (vigor 2021-01-01). Continuous supplies: due at the end of each
payment period, for the corresponding amount; if no periodicity is fixed or it is longer than 12 months, at the end of
each 12-month period, including the second and later ones, whose ends need not match the end of the payment period. -/
def fimContinuado (inicio : Date) (k : Nat) : Option Date → Date
  | some f => if f ≤ addMonths inicio 12 then f else addMonths inicio (12 * (k + 1))
  | none => addMonths inicio (12 * (k + 1))

/-- Source: DL 102/2008 [anexo4] art. 7 n.ºs 1 to 16 (vigor 2021-01-01). Date on which the tax is due and chargeable,
before the invoicing rule of CIVA 8. Continuous exempt intra-Community supplies lasting more than one month are due at
the end of each month (n.º 12). `none` only when a lapsed multi-purpose voucher was refunded. -/
def exigivel : Caso7 → Option Date
  | .bens d | .servico d | .importacao d | .comInstalacao d | .afectacao d | .comissao d | .regimeSuspensivo d
  | .transformacaoVeiculo d | .combustivelConsignacao d | .valeUnicoCessao d | .valeMultiploUso d
  | .valeMultiploOutraOperacao d | .viaInterface d => some d
  | .continuado i f k => some (fimContinuado i k f)
  | .consignacaoNaoDevolvida e => some (fimConsignacao e)
  | .antesDosEfeitos disp ef loc => some (if loc then disp else ef)
  | .intracomContinuada i f k longa => some (if longa then fimDoMes i else fimContinuado i k f)
  | .valeMultiploCaducidade c rest => if rest then none else some c

/-- Source: DL 102/2008 [anexo4] art. 7 n.º 11 (vigor 2021-01-01). The consignee reads the pump meters at least once a
week: at most 7 days between readings. -/
def leituraTempestiva (anterior seguinte : Date) : Bool :=
  decide (anterior ≤ seguinte) && decide (seguinte.toDays ≤ anterior.toDays + 7)

/-- However long the agreed payment period, the first tax on a continuous supply is due at most 12 months after the
start. -/
theorem continuado_ate_12_meses (i : Date) (f : Option Date) : fimContinuado i 0 f ≤ addMonths i 12 := by
  cases f with
  | none => exact Nat.le_refl _
  | some f =>
    by_cases h : f ≤ addMonths i 12
    · simp [fimContinuado, h]
    · simp only [fimContinuado, h, if_false]; exact Nat.le_refl _

/-- With an 18-month payment period the second date is 24 months after the start, six months after the payment period
itself has ended: n.º 9 counts 12-month periods and replaces the rule of n.º 3. -/
theorem continuado_18_meses :
    exigivel (.continuado ⟨2026, 1, 1⟩ (some ⟨2027, 7, 1⟩) 0) = some ⟨2027, 1, 1⟩ ∧
      exigivel (.continuado ⟨2026, 1, 1⟩ (some ⟨2027, 7, 1⟩) 1) = some ⟨2028, 1, 1⟩ := by decide

/-! ## CIVA 12 — waiver of the exemption -/

/-- Exempt activities that CIVA 12 mentions, by number of CIVA 9. -/
inductive Isencao9
  /-- 9.º 10): vocational training. -/
  | formacaoProfissional
  /-- 9.º 36): meals supplied by employers to employees. -/
  | alimentacaoPatronal
  /-- 9.º 2): medical and health services of hospitals, clinics and the like. -/
  | saude (pessoaColectivaDireitoPublico decorreDeAcordoComEstado : Bool)
  /-- 9.º 34): services of cooperatives to farmers. -/
  | cooperativaAgricultores
  /-- 9.º 29): letting of urban buildings or units to a taxable person. -/
  | locacaoPredioUrbano (locatarioSujeitoPassivo usoPredominanteComDeducao : Bool)
  /-- 9.º 30): transfer of ownership of urban buildings, units or building land to a taxable person. -/
  | transmissaoImovel (adquirenteSujeitoPassivo usoPredominanteComDeducao : Bool)
  /-- Any other exemption. -/
  | outra

/-- Source: DL 102/2008 [anexo4] art. 12 n.º 1, n.º 4 and n.º 5 (vigor 2016-03-31). Who may waive the exemption. Health
providers may do so only if they are not public bodies and only for services not arising from agreements with the State;
in letting and sale of real estate the other party must be a taxable person using the property wholly or mainly in
activities that give the right to deduct (further conditions in special legislation, n.º 6). -/
def podeRenunciar : Isencao9 → Bool
  | .formacaoProfissional | .alimentacaoPatronal | .cooperativaAgricultores => true
  | .saude publico acordo => !publico && !acordo
  | .locacaoPredioUrbano sp uso | .transmissaoImovel sp uso => sp && uso
  | .outra => false

/-- Source: DL 102/2008 [anexo4] art. 12 n.º 3 (vigor 2016-03-31). End of the minimum stay of five years after the
option of n.º 1, which takes effect on the day the declaration is filed (n.º 2). -/
def fimPermanencia (opcao : Date) : Date := addMonths opcao 60

/-- Source: DL 102/2008 [anexo4] art. 12 n.º 3 a) (vigor 2016-03-31). Return to the exemption: the declaration of CIVA 32
must be filed in January of a year after the one in which the five years were completed, and takes effect on 1 January
of the year of filing. `none`: the declaration does not restore the exemption. On return, remaining stock is taxed and
the deduction on fixed assets is adjusted (n.º 3 b)). -/
def regressoIsencao (opcao apresentacao : Date) : Option Date :=
  if apresentacao.m = 1 ∧ (fimPermanencia opcao).y < apresentacao.y then some ⟨apresentacao.y, 1, 1⟩ else none

/-- The five years are in fact between five and six: the earliest possible return is 1 January of the sixth year after
the option, the same date as in the lock of the small-business regime (`Law.IVA.Regimes.returnDate`, with the bounds
`lock_ge_five_years` and `lock_le_six_years` proved there). -/
theorem regresso_minimo (opcao apresentacao r : Date) (hm : 1 ≤ opcao.m) (hm' : opcao.m ≤ 12)
    (h : regressoIsencao opcao apresentacao = some r) : Law.IVA.Regimes.returnDate opcao ≤ r := by
  unfold regressoIsencao at h
  split at h
  · rename_i hc
    have hy : (fimPermanencia opcao).y = opcao.y + 5 := by
      simp only [fimPermanencia, addMonths]; omega
    rw [hy] at hc
    cases h
    show Date.key _ ≤ Date.key _
    simp only [Date.key, Law.IVA.Regimes.returnDate]
    omega
  · cases h

/-! ## CIVA 15 — suspensive regimes, vehicles and gifts -/

/-- Source: DL 102/2008 [anexo4] art. 15 n.º 1 b) i) to v) (vigor 2026-01-01). -/
inductive Situacao15
  | depositoProvisorio | zonaFranca | entrepostoAduaneiroOuAperfeicoamento | plataforma | entrepostoNaoAduaneiro
  deriving DecidableEq

inductive Op15
  /-- a) importation of goods to be placed in situation `s`. -/
  | importacao (s : Situacao15)
  /-- b) supply of goods to be placed in situation `s`. -/
  | transmissaoDestinadaA (s : Situacao15)
  /-- c) services connected with the supplies of b). -/
  | servicosConexos (s : Situacao15)
  /-- d) supplies of goods and directly linked services in the places or under the regimes of b). -/
  | dentroDe (s : Situacao15)
  /-- e) supplies, and connected services, under temporary importation with total relief, external transit or the
  internal Community transit procedure. -/
  | importacaoTemporariaOuTransito
  /-- n.º 7: intra-Community acquisition of goods to be placed in situation `s`. -/
  | aquisicaoIntracom (s : Situacao15)

/-- Source: DL 102/2008 [anexo4] art. 15 n.º 1 and n.º 7 (vigor 2026-01-01). Exemption while the goods stay in the
regime and are not meant for definitive use or final consumption. Importations are covered only when destined for a
non-customs warehouse. -/
def isentaSuspensivo (usoDefinitivoOuConsumoFinal mantemSeNaSituacao : Bool) (op : Op15) : Bool :=
  !usoDefinitivoOuConsumoFinal && mantemSeNaSituacao &&
    match op with
    | .importacao s => s == .entrepostoNaoAduaneiro
    | _ => true

/-- Source: DL 102/2008 [anexo4] art. 15 n.º 3 (vigor 2026-01-01). Non-customs warehouse: a place authorised under
21.º of the excise code for excise goods, or under the applicable legislation for other goods. -/
def entrepostoNaoAduaneiroValido (bemSujeitoIEC autorizadoCIEC21 autorizadoOutraLei : Bool) : Bool :=
  if bemSujeitoIEC then autorizadoCIEC21 else autorizadoOutraLei

/-- Source: DL 102/2008 [anexo4] art. 15 n.ºs 4 and 5 (vigor 2026-01-01). Whether non-excise goods may be placed in a
non-customs warehouse: annex C goods not meant for the retail stage whose type already has customs warehousing; or,
regardless of that, goods to be sold at airport or port shops to travellers leaving for another Member State or a third
country, on board a flight or crossing ending abroad, or under CIVA 14 n.º 1 l), m), n). -/
def colocavelNaoIEC (anexoC comercioRetalho tipoComEntrepostoAduaneiro lojaAViajantes aBordo
    diplomaticasOuOrganizacoesOuNATO : Bool) : Bool :=
  (anexoC && !comercioRetalho && tipoComEntrepostoAduaneiro) || lojaAViajantes || aBordo ||
    diplomaticasOuOrganizacoesOuNATO

/-- Source: DL 102/2008 [anexo4] art. 15 n.º 6 (vigor 2026-01-01). Tax due on leaving the non-customs warehouse, by the
person who takes the goods out, in units of 10⁻⁵ cent: the taxable amount includes the value of the exempt operations
carried out while the goods were there. -/
def impostoNaSaida (valorSemIsentas : Int) (operacoesIsentas : List Int) (taxa : Int) : Int :=
  scaled (valorSemIsentas + operacoesIsentas.sum) taxa

/-- Source: DL 102/2008 [anexo4] art. 15 n.º 8 (vigor 2026-01-01). Exempt vehicles: tricycles, wheelchairs and light
passenger or mixed cars for the own use of disabled persons, or for public-utility bodies, non-profit sports
associations, IPSS and cooperatives or associations of and for disabled persons, in the conditions of the vehicle tax
code and on request. -/
def veiculoIsento (veiculoAbrangido pessoaComDeficienciaUsoProprio entidadeListada condicoesCISV requerido : Bool) :
    Bool :=
  veiculoAbrangido && (pessoaComDeficienciaUsoProprio || entidadeListada) && condicoesCISV && requerido

/-- Source: DL 102/2008 [anexo4] art. 15 n.º 9 (vigor 2026-01-01). VAT to pay when an exempt vehicle is sold less than
five years after purchase or importation, in units of 10⁻¹⁰ cent: the rate applied to the sale price, which cannot be
taken below `percentagem` of the price of the new vehicle on the day of sale, VAT excluded. The percentage comes from
DL 143/86, 3.º-A n.º 2, whose table is missing from the DB. -/
def ivaAlienacaoVeiculo (aquisicao alienacao : Date) (preco precoNovoSemIVA : Int) (percentagem taxa : Int) : Int :=
  if alienacao < addMonths aquisicao 60 then max (preco * 100000) (precoNovoSemIVA * percentagem) * taxa else 0

/-- A low declared price does not lower the tax: below the floor, all prices pay the same. -/
theorem alienacao_preco_minimo (aq al : Date) (p p' novo : Int) (pct t : Int)
    (h : p * 100000 ≤ novo * pct) (h' : p' * 100000 ≤ novo * pct) :
    ivaAlienacaoVeiculo aq al p novo pct t = ivaAlienacaoVeiculo aq al p' novo pct t := by
  simp only [ivaAlienacaoVeiculo, Int.max_eq_right h, Int.max_eq_right h']

/-- Free supplies that may be exempt. -/
inductive Doacao15
  /-- a) goods to the State, an IPSS or a non-profit NGO, for later distribution to people in need or to abandoned or
  endangered animals. -/
  | bensParaDistribuicao (destinatarioListado distribuicaoPosterior : Bool)
  /-- b) books to culture or education departments, cultural and educational institutions, re-education centres or
  prisons. -/
  | livros (destinatarioListado : Bool)
  /-- c) goods to members of the Rede Portuguesa de Museus, to join their collections. -/
  | museus (entidadeRPM paraColeccao : Bool)

/-- Source: DL 102/2008 [anexo4] art. 15 n.º 10 (vigor 2026-01-01). Exempt free supplies. -/
def doacaoIsenta (gratuita : Bool) : Doacao15 → Bool
  | .bensParaDistribuicao d p => gratuita && d && p
  | .livros d => gratuita && d
  | .museus r c => gratuita && r && c

/-! ## CIVA 32 to 35 — declarations of changes and of cessation -/

/-- Source: DL 102/2008 [anexo4] art. 32 n.º 3 (vigor 1900-01-01). No declaration is needed when the change concerns
facts subject to commercial registration, or entities in the central file of legal persons that are not subject to
it. -/
def dispensa32 (factoSujeitoRegistoComercial entidadeNoFCPC entidadeSujeitaRegistoComercial : Bool) : Bool :=
  factoSujeitoRegistoComercial || (entidadeNoFCPC && !entidadeSujeitaRegistoComercial)

/-- Source: DL 102/2008 [anexo4] art. 32 n.ºs 1, 2 and 3 (vigor 1900-01-01). Last day (day number) to file the
declaration of changes: 15 days from the change, unless the Code sets another period (`outroTermo`, its last day);
`none` if nothing changed in the declared elements or the person is exempt from filing. -/
def prazoAlteracoes (alteraElementosDeclarados dispensado : Bool) (alteracao : Date) (outroTermo : Option Nat) :
    Option Nat :=
  if alteraElementosDeclarados && !dispensado then some (outroTermo.getD (alteracao.toDays + 15)) else none

/-- Why n.º 3 must be read as two alternatives: if only entities subject to commercial registration have facts subject
to it, the cumulative reading exempts nobody. -/
theorem dispensa32_cumulativa_vazia (facto fcpc entidade : Bool) (h : facto = true → entidade = true) :
    (facto && (fcpc && !entidade)) = false := by
  cases facto <;> cases fcpc <;> cases entidade <;> simp_all

/-- Source: DL 102/2008 [anexo4] art. 33 (vigor 1900-01-01). Last day (day number) to file the declaration of
cessation: 30 days from the date of cessation. -/
def prazoCessacao (cessacao : Date) : Nat := cessacao.toDays + 30

/-- Source: DL 102/2008 [anexo4] art. 34 n.º 1 (vigor 1900-01-01). Facts that end the activity. -/
inductive FactoCessacao
  /-- a) no acts related to the taxed activity for two consecutive years; `ultimoActo` is the last one. -/
  | semActos (ultimoActo : Date)
  /-- b) the assets run out, by sale, private use or free transfer. -/
  | activoEsgotado (d : Date)
  /-- c) the undivided estate that includes the business is shared out. -/
  | herancaPartilhada (d : Date)
  /-- d) ownership of the business passes on any other ground. -/
  | transferenciaEstabelecimento (d : Date)

/-- Source: DL 102/2008 [anexo4] art. 34 n.º 1 a) to d) (vigor 1900-01-01). Date on which each fact ends the activity:
when the two years are complete, or when the event occurs. -/
def FactoCessacao.data : FactoCessacao → Date
  | .semActos u => addMonths u 24
  | .activoEsgotado d | .herancaPartilhada d | .transferenciaEstabelecimento d => d

/-- Source: DL 102/2008 [anexo4] art. 34 n.º 1 (vigor 1900-01-01). Activity has ceased by `hoje` if any one of the facts
has occurred. -/
def cessou (hoje : Date) (fs : List FactoCessacao) : Bool := fs.any fun f => decide (f.data ≤ hoje)

/-- Source: DL 102/2008 [anexo4] art. 34 n.º 1 a) (vigor 1900-01-01). Only in case a) are the goods left in the assets
presumed supplied under CIVA 3 n.º 3 f). -/
def presumeTransmissao : FactoCessacao → Bool
  | .semActos _ => true
  | _ => false

/-- Source: DL 102/2008 [anexo4] art. 34 n.º 2 (vigor 1900-01-01). The tax authority may declare the cessation when the
activity is manifestly neither carried on nor meant to be, or when an activity was declared without an adequate
business structure. -/
def cessacaoOficiosaPossivel (manifestoNaoExercida intencaoDeContinuar semEstruturaAdequada : Bool) : Bool :=
  (manifestoNaoExercida && !intencaoDeContinuar) || semEstruturaAdequada

/-- Source: DL 102/2008 [anexo4] art. 34 n.º 3 (vigor 1900-01-01). Cessation must be declared by the authority after
the court's notice under CIRE 65 n.º 3; tax duties still apply in periods with taxable operations, adjustments or
deductions. First component: cessation declared; second: duties kept for the period. -/
def cessacaoInsolvencia (comunicacaoTribunal operacoesTributaveis regularizacoes deducao : Bool) : Bool × Bool :=
  (comunicacaoTribunal, operacoesTributaveis || regularizacoes || deducao)

/-- Source: DL 102/2008 [anexo4] art. 35 n.º 3 (vigor 1900-01-01). Last day (day number) for the tax authority to give
its opinion on a declaration filed on `apresentacao`: 30 days. If it disagrees it fixes the elements itself and
notifies the taxable person (n.º 4). -/
def prazoInformacaoAT (apresentacao : Date) : Nat := apresentacao.toDays + 30

/-- Source: DL 102/2008 [anexo4] art. 35 n.º 5 (vigor 1900-01-01). Declarations of changes and of cessation take effect
from filing for operations of CIVA 2 n.º 1 d) and e) and for those that belong in the recapitulative statement. For the
other operations the article is silent (`none`). -/
def efeitoDeclaracao (alineaDouE2 declaracaoRecapitulativa : Bool) (apresentacao : Date) : Option Date :=
  if alineaDouE2 || declaracaoRecapitulativa then some apresentacao else none

/-- Source: DL 102/2008 [anexo4] art. 35 n.º 6 a) to d) (vigor 1900-01-01). Grounds for the authority to change the
declared elements of its own motion. -/
inductive Fundamento35
  | facto34n2 | falsidade | indiciosFraude | semDeclaracoesOuActividade
  deriving DecidableEq

/-- Source: DL 102/2008 [anexo4] art. 35 n.º 6 d) (vigor 1900-01-01). Ground d): periodic returns and recapitulative
statements not filed for at least one year, or filed for that long without showing any activity. -/
def fundamentoD (mesesSemDeclaracoes mesesSemActividade : Nat) : Bool :=
  decide (12 ≤ mesesSemDeclaracoes) || decide (12 ≤ mesesSemActividade)

/-- Source: DL 102/2008 [anexo4] art. 35 n.º 7 (vigor 1900-01-01). Changes under a), b) or c) take effect at once and
are notified afterwards, within 10 days; returns the last day (day number) of that notification, `none` for d). -/
def efeitoImediatoNotificacaoAte (decisao : Date) : Fundamento35 → Option Nat
  | .facto34n2 | .falsidade | .indiciosFraude => some (decisao.toDays + 10)
  | .semDeclaracoesOuActividade => none

/-! ## CIVA 49 — base of records kept with VAT included -/

/-- Source: DL 102/2008 [anexo4] art. 49 (vigor 1900-01-01). Divisor for each rate: 106, 113 or 123. No divisor is given
for any other rate. -/
def divisor49 (taxa : Int) : Option Int :=
  if taxa = 6000 then some 106 else if taxa = 13000 then some 113 else if taxa = 23000 then some 123 else none

/-- Nearest multiple of `unidade` to `valor * 100 / divisor`, halves up. -/
def baseArredondada (valor divisor unidade : Int) : Int :=
  (200 * valor + divisor * unidade) / (2 * divisor * unidade) * unidade

/-- Source: DL 102/2008 [anexo4] art. 49 (vigor 1900-01-01). Taxable amount from a VAT-inclusive value: divide by the
divisor, multiply by 100 and round, down or up, to the nearest unit. `unidade` is the unit in cents (1 for the cent, 100
for the euro). -/
def baseTributavel49 (valor : Int) (taxa : Int) (unidade : Int) : Option Int :=
  (divisor49 taxa).map fun d => baseArredondada valor d unidade

/-- With rounding to the cent, the method gives the same base as the general extraction of VAT from a price
(`Law.IVA.baseOf`) at the three mainland rates. -/
theorem base49_igual_baseOf (v : Int) :
    baseTributavel49 v 6000 1 = some (Law.IVA.baseOf v 6000) ∧
      baseTributavel49 v 13000 1 = some (Law.IVA.baseOf v 13000) ∧
      baseTributavel49 v 23000 1 = some (Law.IVA.baseOf v 23000) := by
  refine ⟨?_, ?_, ?_⟩ <;>
    simp only [baseTributavel49, divisor49, baseArredondada, Law.IVA.baseOf] <;> simp <;> omega

/-- With the cent as unit the result is never halfway between two units, so "a mais próxima" is always well defined. -/
theorem base49_sem_empate_centimo (v k : Int) :
    200 * v ≠ (2 * k + 1) * 106 ∧ 200 * v ≠ (2 * k + 1) * 113 ∧ 200 * v ≠ (2 * k + 1) * 123 := by
  omega

/-- With the euro as unit there are ties at 6 %: 0,53 € gives exactly 0,50 €. The text does not say which way to round. -/
theorem base49_empate_euro : (53 : Int) * 100 = 50 * 106 ∧ baseTributavel49 53 6000 100 = some 100 := by decide

/-- Source: DLR 2/1999/A [corpo] art. 7 (vigor 2021-06-05). VAT rate in Açores: the national rate reduced by 30 %, rounded
to the nearest whole percent, halves up. -/
def taxaAcores (nacional : Int) : Int := (7 * nacional + 5000) / 10000 * 1000

/-- The Açores rates are 4, 9 and 16 %. -/
theorem taxaAcores_valores : [6000, 13000, 23000].map taxaAcores = [4000, 9000, 16000] := by decide

/-- Source: DLR 6/2024/M [decreto] art. 21 (vigor 1900-01-01). Reduced VAT rate in Madeira: 4 %. -/
def taxaReduzidaMadeira : Int := 4000

/-- FINDING: the article has no divisor for any Açores rate, nor for the reduced rate of Madeira. -/
theorem art49_sem_divisor_regional :
    (∀ t ∈ [6000, 13000, 23000], divisor49 (taxaAcores t) = none) ∧ divisor49 taxaReduzidaMadeira = none := by decide

/-- FINDING: using the mainland divisor of the same category for an Açores price never gives a higher base than the
divisor that matches the regional rate (104, 109, 116), rounding to the cent. The first case is also that of the reduced
rate in Madeira. -/
theorem art49_divisor_continental_subavalia (v : Int) (h : 0 ≤ v) :
    baseArredondada v 106 1 ≤ baseArredondada v 104 1 ∧ baseArredondada v 113 1 ≤ baseArredondada v 109 1 ∧
      baseArredondada v 123 1 ≤ baseArredondada v 116 1 := by
  simp only [baseArredondada]
  omega

/-- For example, 116 € received in Açores at 16 % contain a base of 100 €; the divisor 123 gives 94,31 €. -/
theorem art49_exemplo_acores : baseArredondada 11600 116 1 = 10000 ∧ baseArredondada 11600 123 1 = 9431 := by decide

/-! ## CIVA 51-A and 52 — conservation periods -/

/-- Source: DL 102/2008 [anexo4] art. 51-A n.º 1 (vigor 1900-01-01). An interface that facilitates supplies to
non-taxable persons in the Union must keep detailed records, unless it is itself deemed supplier under CIVA 3 n.ºs 9 and
10 or CIVA 4 n.º 4. The records are given to the tax authority electronically on request (n.º 2). -/
def interfaceDeveRegistar (facilita clienteNaoSujeitoPassivoUE abrangida3ou4 : Bool) : Bool :=
  facilita && clienteNaoSujeitoPassivoUE && !abrangida3ou4

/-- Source: DL 102/2008 [anexo4] art. 51-A n.º 3 (vigor 1900-01-01). Last day of conservation: 10 years from the end of
the year of the operation. -/
def conservacaoInterface (operacao : Date) : Date := addMonths ⟨operacao.y, 12, 31⟩ 120

/-- Source: DL 102/2008 [anexo4] art. 52 n.ºs 1 and 2 (vigor 2025-07-01). Last day for keeping records and supporting
documents: the end of the 10 civil years after the year of the record; for the register of investment goods (CIVA 51)
and its documents, 10 years from the date of the last adjustment under CIVA 24 and 25 (`ultimaRegularizacao`). -/
def conservacaoGeral (registo : Date) (ultimaRegularizacao : Option Date) : Date :=
  match ultimaRegularizacao with
  | none => ⟨registo.y + 10, 12, 31⟩
  | some r => addMonths r 120

/-- The two wordings, "10 anos a contar do final do ano" and "10 anos civis subsequentes", end on the same day. -/
theorem conservacao_iguais (d : Date) : conservacaoInterface d = conservacaoGeral d none := by
  simp [conservacaoInterface, conservacaoGeral, addMonths, Date.daysInMonth]

/-- When the last adjustment falls in the year of the record, the special rule for investment goods does not extend the
general period: it ends on or before 31 December of the tenth following year. -/
theorem regularizacao_mesmo_ano_nao_prolonga (d r : Date) (hy : r.y = d.y) (hm : 1 ≤ r.m) (hm' : r.m ≤ 12)
    (hd : r.d ≤ 31) : conservacaoGeral d (some r) ≤ conservacaoGeral d none := by
  show Date.key _ ≤ Date.key _
  have h1 : (r.m - 1 + 120) / 12 = 10 := by omega
  have h2 : (r.m - 1 + 120) % 12 + 1 = r.m := by omega
  simp only [conservacaoGeral, addMonths, Date.key, h1, h2, hy]
  have := Nat.min_le_left r.d (Date.daysInMonth (d.y + 10) r.m)
  omega

/-! ## CIVA 52-A and 56 — small-business exemption -/

/-- Source: DL 102/2008 [anexo4] art. 52-A a), b) (vigor 2025-03-29). One supply by a taxable person: value net of VAT,
civil year and place. -/
structure Transaccao where
  valor : Int
  ano : Nat
  /-- Made in the national territory. -/
  emPortugal : Bool
  /-- Made in another Member State. -/
  noutroEstadoMembro : Bool

/-- Source: DL 102/2008 [anexo4] art. 52-A a) (vigor 2025-03-29). Annual turnover in the national territory. -/
def volumeNacional (ano : Nat) (ts : List Transaccao) : Int :=
  ((ts.filter fun t => t.ano == ano && t.emPortugal).map (·.valor)).sum

/-- Source: DL 102/2008 [anexo4] art. 52-A b) (vigor 2025-03-29). Annual turnover in the Union, Portugal included. -/
def volumeUniao (ano : Nat) (ts : List Transaccao) : Int :=
  ((ts.filter fun t => t.ano == ano && (t.emPortugal || t.noutroEstadoMembro)).map (·.valor)).sum

/-- National turnover counts towards the Union total: it is never above it. -/
theorem volumeNacional_le_uniao (ano : Nat) (ts : List Transaccao) (h : ∀ t ∈ ts, 0 ≤ t.valor) :
    volumeNacional ano ts ≤ volumeUniao ano ts := by
  induction ts with
  | nil => exact Int.le_refl _
  | cons t ts ih =>
    have ih' := ih fun x hx => h x (by simp [hx])
    have h0 := h t (by simp)
    unfold volumeNacional volumeUniao at *
    cases ha : t.ano == ano <;> cases hp : t.emPortugal <;> cases he : t.noutroEstadoMembro <;>
      simp [ha, hp, he] at ih' ⊢ <;> omega

/-- Source: DL 102/2008 [anexo4] art. 52-A c) (vigor 2025-03-29). Established in the national territory, for this
regime: seat or domicile here. A mere fixed establishment is not enough. -/
def estabelecidoNacional (sede domicilio _estabelecimentoEstavel : Bool) : Bool := sede || domicilio

/-- Month count, to compare calendar months. -/
def mesIndice (t : Date) : Nat := t.y * 12 + t.m

/-- Source: DL 102/2008 [anexo4] art. 56 n.º 2 a) (vigor 2025-03-29). A person established here who was in a taxation
regime when the activity ceased cannot use the exemption on restarting this or another activity in the 12 months after
that of the cessation. -/
def impedimentoA (estabelecido tributadoNaCessacao : Bool) (cessacao reinicio : Date) : Bool :=
  estabelecido && tributadoNaCessacao && decide (mesIndice cessacao < mesIndice reinicio) &&
    decide (mesIndice reinicio ≤ mesIndice cessacao + 12)

/-- Source: DL 102/2008 [anexo4] art. 56 n.º 2 b) (vigor 2025-03-29). Nor on restarting in the year after that of the
cessation, if without it the person would have passed to the normal regime under CIVA 58 n.º 2 a), that is, if national
turnover in the year of cessation exceeded 15 000 €. -/
def impedimentoB (estabelecido : Bool) (volumeAnoCessacao : Int) (cessacao reinicio : Date) : Bool :=
  estabelecido && decide (reinicio.y = cessacao.y + 1) && Law.IVA.Regimes.sai58a volumeAnoCessacao

/-- Source: DL 102/2008 [anexo4] art. 56 n.º 2 (vigor 2025-03-29). Either impediment excludes the exemption. -/
def impedido56 (estabelecido tributadoNaCessacao : Bool) (volumeAnoCessacao : Int) (cessacao reinicio : Date) :
    Bool :=
  impedimentoA estabelecido tributadoNaCessacao cessacao reinicio ||
    impedimentoB estabelecido volumeAnoCessacao cessacao reinicio

/-- For someone who was exempt, alínea a) never applies and the turnover above 15 000 € blocks only the next calendar
year; a restart in the second year after the cessation is free. -/
theorem isento_impedido_iff (v : Int) (c r : Date) :
    impedido56 true false v c r = true ↔ r.y = c.y + 1 ∧ 1500000 < v := by
  simp [impedido56, impedimentoA, impedimentoB, Law.IVA.Regimes.sai58a, Law.IVA.Regimes.limiar53]

/-- Alternative reading of alínea a): 12 months counted from the day of the cessation. -/
def impedimentoADeData (estabelecido tributadoNaCessacao : Bool) (cessacao reinicio : Date) : Bool :=
  estabelecido && tributadoNaCessacao && decide (cessacao < reinicio) && decide (reinicio ≤ addMonths cessacao 12)

/-- The readings differ at both ends: after a cessation on 5 March 2026, a restart on 20 March 2026 is blocked only
when counting from the day, and one on 20 March 2027 only when counting calendar months. -/
theorem impedimento_leituras :
    impedimentoA true true ⟨2026, 3, 5⟩ ⟨2026, 3, 20⟩ = false ∧
      impedimentoADeData true true ⟨2026, 3, 5⟩ ⟨2026, 3, 20⟩ = true ∧
      impedimentoA true true ⟨2026, 3, 5⟩ ⟨2027, 3, 20⟩ = true ∧
      impedimentoADeData true true ⟨2026, 3, 5⟩ ⟨2027, 3, 20⟩ = false := by decide

end Law.Acts.DL_102_2008.P001
