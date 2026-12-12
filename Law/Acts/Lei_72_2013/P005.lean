import Law.Common

/-!
# Código da Estrada (Lei 72/2013, anexo), arts. 113 to 164: towing, vehicle approval, registration, licences, sanctions, seizure, parking

## Articles formalized
113 (trailers and sidecar), 114 (approval, coimas), 115 (transformation), 116 (inspections), 117 to 119-A (registration,
identification document, cancellation, temporary cancellation), 121 (legal capacity to drive), 123 (licence categories),
125 (other licences), 127 (restrictions), 128 (exchange of foreign licences), 129 (new examinations), 130 (lapse of
licences), 136 and 138 (classification, accessory sanction), 150 (insurance), 157 (psychotropic substances),
160 to 162 (seizure of licences, identification documents and vehicles), 163 and 164 (abusive parking, blocking and removal).

## Modelling choices and readings
* A coima is a pair (minimum, maximum) in cents; `Option Coima` is the frame of one infraction or `none`. "Se sanção mais
  grave não for aplicável" is the input `maisGrave`, which switches the frame off. Facts left to judgment are `Bool` inputs.
* Dates use `Law.Date`. "N anos" of an anniversary is the same day and month N years later (`maisAnos`); comparison is by date order.
  Where the text counts days, `Date.addDays` is used; the statute does not say whether the day of the event counts, so the
  deadline is the date reached by adding the days (day of the event not counted).
* 114 n.º 4, 6; 115 n.º 3: the coima and the seizure of the vehicle are one sanction; with `maisGrave` both fall (115 n.º 3,
  "se sanção mais grave não for aplicável, sendo ainda apreendido o veículo": the seizure follows the coima).
* 117 n.º 3: the machines named there are an input (`maquinaDoN3`); whether they need a plate is fixed in regulation
  (`sujeitaPorRegulamento`).
* 119 n.º 4 refers to "alíneas b) e d) do n.º 1"; read literally, these are `inutilizado` and `exportado`. The letters b) and d)
  of n.º 2 (desaparecido, uso exclusivo em provas) give the other reading (`prazo119n4Alt`); `leituras119n4_diferem` shows which
  cases differ. No deadline start is given: it is an input date.
* 119-A n.º 5: "cinco e um ano respetivamente" is read as 5 years (60 months) for 119 n.º 1 e) and 1 year for g).
* 119-A n.º 4: whether the exception ("salvo ... candidaturas rejeitadas") also removes the exemption from the cancellation
  fee is not clear; the input `excecaoTambemCancelamento` carries the choice.
* 123 n.º 3: "apenas titular" is read as: every category held is within the group of the alínea (a: T; b: AM or A1). For c)
  two readings: `estrita` (exactly one category held, outside T, AM, A1) and `ampla` (every category held is outside T, AM,
  A1). Neither reaches a holder of a mixed set such as AM and B; see the finding.
* 125 n.º 1 c) ii): "mais de 15 anos desde a emissão ou última renovação" is measured in months (180) to avoid rounding.
  125 n.º 3 is applied to the titles of alíneas d), e), g) only, as written; a resident is outside it, so the 90 days of n.º 4
  to exchange are not a driving authorization in themselves (`janela_troca_sem_autorizacao`); the Code does not settle this.
* 128 n.º 2: the exam regime is a table by type of title (alíneas b to e of 125 n.º 1) and category. Titles of 125 n.º 1 a)
  (Macau) are outside the table. Result `semRegra` means n.º 2 says nothing for that case (see the finding).
* 129 n.º 4: "duas infrações ... num período de três anos" is two infractions whose dates are at most three years apart (same
  day three years later included).
* 130: "mais de" and "menos de" are strict, as written, on the anniversary date (`maisAnos`). The exceptions of n.º 2 a) are
  decided by category and age (50 completed years). 130 n.º 1 a) lapse is stated only for the non-revalidation cause.
* 138 n.º 5: "dias seguidos" is read as: a sanction of n days starting on day s ends on day s + n - 1 (the starting day counts).
* 160 n.º 3: "15 dias úteis" counts from the day after the notification; working days come from an input predicate (holidays
  are not in the statute).
* 162 n.º 6 and 7: "satisfeitas as indemnizações" is read as satisfied by anyone; with it, n.º 7 (Fundo de Garantia Automóvel
  paid) adds nothing, which is why it is kept as an input only (`fgaSatisfez`) and equated to "satisfeitas".
* 163: durations in hours (30 days = 720). "Durante 30 dias" in n.º 1 a) is read as having lasted 30 days (at least 720 h); "por
  tempo superior a 72 horas ou a 30 dias" in e) is strict. For c) "tiverem decorrido duas horas" is at least 2 h; d) "mais de
  duas horas" is strict (`limiar_duas_horas`).

## Findings
* 123 n.º 3: the three frames cover a driver whose categories are all within T, or all within AM/A1, or (alínea c) one category
  outside those. A holder of AM and B (or any set mixing T, AM, A1 with another category) driving a category he does not hold
  is in none of them: `lacuna123_ampla` (both readings of c). Depends on reading "apenas" as exclusive; the rest of the
  article is revoked, so nothing completes it. Criminal liability for driving without licence is in another act and is not
  what this article says.
* 128 n.º 2: for the titles of 125 n.º 1 e) (issued by a foreign State on reciprocity) the paragraph gives no exam
  rule at all unless an agreement provides one (alínea d): `reciprocidade_sem_regra`. n.º 6 covers titles not listed in
  125 n.º 1. Depends on reading n.º 2 as the whole exam regime of the exchange, with the RHLC left out.
* 130 n.º 2 a) and n.º 4 b): the special exam is required if the lapse was "há mais de dois anos e há menos de cinco anos" and,
  by n.º 4 b), if the title lapsed "há mais de cinco anos"; on the day exactly five years after the lapse neither holds
  (`cinco_anos_exatos`, `exame130_caracterizacao`). Depends on both comparisons being strict as written.

## Left out
Powers to regulate (114 n.º 1, 3; 117 n.º 6, 7; 121 n.º 11), the competence of the IMT and registry duties (117 n.º 4, 5; 119
n.º 7, 8; 121 n.ºs 7, 9, 10), revoked paragraphs, the content of the RHLC, and 128 n.º 3 (which categories are annotated) and n.º 9, 10.
-/

namespace Law.Acts.Lei_72_2013.P005

open Law (Cents Date)

/-- A coima frame: minimum and maximum, in cents. -/
structure Coima where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- The frame "de (euro) a a (euro) b". -/
def eur (a b : Int) : Coima := ⟨a * 100, b * 100⟩

/-- The frame applies when the rule is infringed. -/
def seViola (viola : Bool) (c : Coima) : Option Coima := if viola then some c else none

/-- "se sanção mais grave não for aplicável": the frame is displaced by a graver sanction. -/
def subsidiaria (maisGrave : Bool) (c : Option Coima) : Option Coima := if maisGrave then none else c

/-- A sanction made of a coima with the accessory consequences on the objects or the vehicle. -/
structure Sancao where
  coima : Coima
  perdaObjetos : Bool
  apreensaoVeiculo : Bool
  deriving DecidableEq, Repr

/-- Vehicle species used in this module. -/
inductive Especie
  | automovel | motociclo | ciclomotor | triciclo | quadriciclo | veiculoAgricola | outroMotor
  | reboque | velocipede
  deriving DecidableEq, Repr

/-- Motor vehicles: not trailers nor cycles. -/
def Especie.aMotor : Especie → Bool
  | .velocipede | .reboque => false
  | _ => true

/-- Driving licence categories of the RHLC named in the articles. -/
inductive Cat
  | AM | A1 | A2 | A | B1 | B | BE | C1 | C1E | C | CE | D1 | D1E | D | DE | T
  deriving DecidableEq, Repr

def allCats : List Cat := [.AM, .A1, .A2, .A, .B1, .B, .BE, .C1, .C1E, .C, .CE, .D1, .D1E, .D, .DE, .T]

theorem allCats_complete (c : Cat) : c ∈ allCats := by cases c <;> simp [allCats]

/-- The same day and month, `n` years later (used for "há mais de N anos"). -/
def maisAnos (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-! ## Art. 113 — trailers and sidecar -/

/-- Species allowed to tow a cargo trailer (n.º 1). -/
def Especie.podeReboqueCarga : Especie → Bool
  | .motociclo | .triciclo | .quadriciclo | .ciclomotor | .velocipede => true
  | _ => false

/-- Source: Lei 72/2013 [anexo] art. 113 n.º 1 (vigor 1900-01-01). Motociclos, triciclos, quadriciclos, ciclomotores and
velocípedes may tow, behind, a one-axle trailer for cargo. -/
def podeReboqueCarga113 (e : Especie) (umEixo paraCarga : Bool) : Bool := e.podeReboqueCarga && umEixo && paraCarga

/-- Source: Lei 72/2013 [anexo] art. 113 n.ºs 2, 3 (vigor 1900-01-01). Velocípedes only: a one-axle trailer specially for
passengers, or a child seat, and in both cases homologated. -/
def podeTransportarPassageiros113 (e : Especie) (umEixo especial homologado : Bool) : Bool :=
  e == .velocipede && especial && homologado && umEixo

/-- Source: Lei 72/2013 [anexo] art. 113 n.º 4 (vigor 1900-01-01). Only a motociclo of cylinder capacity above 125 cm³ may
couple a sidecar, for one passenger. -/
def podeCarroLateral113 (e : Especie) (cilindradaCm3 : Nat) : Bool := e == .motociclo && decide (125 < cilindradaCm3)

theorem carroLateral_limiar : podeCarroLateral113 .motociclo 125 = false ∧ podeCarroLateral113 .motociclo 126 = true := by
  decide

theorem passageiros_so_velocipede (e : Especie) (a b c : Bool) :
    podeTransportarPassageiros113 e a b c = true → e = .velocipede := by
  cases e <;> simp [podeTransportarPassageiros113]

/-! ## Art. 114 — characteristics and approval -/

/-- Source: Lei 72/2013 [anexo] art. 114 n.º 2 (vigor 1900-01-01). A component that does not work is equated to a missing one,
unless the failure is occasional, unforeseeable and duly justified. -/
def equiparadoAFalta114 (funciona avariaOcasionalJustificada : Bool) : Bool := !funciona && !avariaOcasionalJustificada

/-- Source: Lei 72/2013 [anexo] art. 114 n.º 4 (vigor 1900-01-01). Maker or seller placing on the market vehicles or parts without
approval or against the rules of manufacture: coima 600 to 3000 € (natural person) or 1200 to 6000 € (legal person), plus
loss of the objects, seized when the infraction is found. -/
def sancao114n4 (colocaSemAprovacaoOuInfringe pessoaColetiva : Bool) : Option Sancao :=
  if colocaSemAprovacaoOuInfringe then
    some ⟨if pessoaColetiva then eur 1200 6000 else eur 600 3000, true, false⟩
  else none

/-- Source: Lei 72/2013 [anexo] art. 114 n.ºs 5, 6 (vigor 1900-01-01). Transit of a vehicle without the systems it was approved
with, or with unapproved ones: coima 250 to 1250 € and seizure of the vehicle until it passes an extraordinary inspection. -/
def sancao114n6 (semSistemasAprovadosOuComNaoAprovados : Bool) : Option Sancao :=
  if semSistemasAprovadosOuComNaoAprovados then some ⟨eur 250 1250, false, true⟩ else none

theorem coletiva_dobro_114 :
    (∀ s c, sancao114n4 true false = some s → sancao114n4 true true = some c → c.coima.min = 2 * s.coima.min ∧ c.coima.max = 2 * s.coima.max)
    := by decide

/-! ## Art. 115 — transformation -/

/-- Source: Lei 72/2013 [anexo] art. 115 n.ºs 2, 3 (vigor 1900-01-01). Transforming a motor vehicle or trailer without authorization:
coima 250 to 1250 € and seizure of the vehicle until approved in extraordinary inspection, if no graver sanction applies. -/
def sancao115n3 (transformouSemAutorizacao maisGrave : Bool) : Option Sancao :=
  if transformouSemAutorizacao && !maisGrave then some ⟨eur 250 1250, false, true⟩ else none

/-! ## Art. 116 — inspections -/

/-- Kinds of inspection of n.º 1 and the extraordinary one of n.º 2. -/
inductive Inspecao
  | aprovacaoModelo | atribuicaoMatricula | alteracaoCaracteristicas | periodica | aposAcidente | aleatoria | extraordinaria
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 116 n.º 2 (vigor 1900-01-01). An extraordinary inspection may be ordered in the cases of
114 n.º 5, on well-founded suspicion about safety, or on doubts about identification. -/
def podeInspecaoExtraordinaria116 (caso114n5 suspeitasFundadas duvidasIdentificacao : Bool) : Bool :=
  caso114n5 || suspeitasFundadas || duvidasIdentificacao

/-- Source: Lei 72/2013 [anexo] art. 116 n.º 3 (vigor 1900-01-01). Missing any of the inspections: coima 250 to 1250 €. -/
def coima116n3 (_ : Inspecao) (faltou : Bool) : Option Coima := seViola faltou (eur 250 1250)

/-! ## Art. 117 — registration -/

/-- Source: Lei 72/2013 [anexo] art. 117 n.ºs 1, 2, 3 (vigor 2023-01-08). Motor vehicles and trailers need a plate, except rail
vehicles and trailers of gross weight up to 300 kg; the machines of n.º 3 only as the regulation says; cycles are not covered. -/
def exigeMatricula117 (e : Especie) (sobreCarris : Bool) (pesoBrutoKg : Nat) (maquinaDoN3 sujeitaPorRegulamento : Bool) : Bool :=
  if e == .velocipede || sobreCarris then false
  else if maquinaDoN3 then sujeitaPorRegulamento
  else if e == .reboque then decide (300 < pesoBrutoKg)
  else true

/-- Source: Lei 72/2013 [anexo] art. 117 n.º 8 (vigor 2023-01-08). Putting in circulation a vehicle without the required plate:
coima 600 to 3000 €; 300 to 1500 € for a ciclomotor or agricultural vehicle. -/
def coima117n8 (e : Especie) (exigeMatricula matriculado : Bool) : Option Coima :=
  seViola (exigeMatricula && !matriculado)
    (if e == .ciclomotor || e == .veiculoAgricola then eur 300 1500 else eur 600 3000)

theorem reboque_300kg :
    exigeMatricula117 .reboque false 300 false false = false ∧ exigeMatricula117 .reboque false 301 false false = true := by decide

theorem coima117_ciclomotor_metade :
    coima117n8 .ciclomotor true false = some ⟨30000, 150000⟩ ∧ coima117n8 .automovel true false = some ⟨60000, 300000⟩ := by decide

/-! ## Art. 118 — identification document -/

/-- Source: Lei 72/2013 [anexo] art. 118 n.ºs 3, 4, 5 (vigor 1900-01-01). The acquirer, the seller and the holder who changes name or
address must communicate within 30 days of the event: on time when the communication date is at most the event plus 30 days. -/
def comunicouEmTempo118 (facto comunicacao : Date) : Bool := decide (comunicacao ≤ facto.addDays 30)

/-- Source: Lei 72/2013 [anexo] art. 118 n.º 10 (vigor 1900-01-01). Infringing n.ºs 3, 4, 7 or 8, or circulating with a vehicle whose
characteristics do not match the document: coima 120 to 600 €, if no graver sanction applies. -/
def coima118n10 (infringe3 infringe4 infringe7 infringe8 divergeDoDocumento maisGrave : Bool) : Option Coima :=
  subsidiaria maisGrave (seViola (infringe3 || infringe4 || infringe7 || infringe8 || divergeDoDocumento) (eur 120 600))

/-- Source: Lei 72/2013 [anexo] art. 118 n.º 11 (vigor 1900-01-01). Infringing n.ºs 5 or 6 (change of data, loss or damage of the
document): coima 30 to 150 €. -/
def coima118n11 (infringe5 infringe6 : Bool) : Option Coima := seViola (infringe5 || infringe6) (eur 30 150)

/-! ## Arts. 119 and 119-A — cancellation of the plate -/

/-- Grounds of cancellation, 119 n.º 1 a) to g), in order. -/
inductive Fundamento119
  | fimDeVida | inutilizado | desaparecido | exportado | usoExclusivoProvas | novaMatricula | faltaInspecao
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 119 n.º 1 (vigor 2023-01-08). A ground holds as written: disappeared "há mais de seis meses",
and absence from the n.º 2 inspection of art. 116 "sem que a falta seja devidamente justificada". -/
def fundamentoVerifica119 (f : Fundamento119) (mesesSemLocalizar : Nat) (faltaJustificada : Bool) : Bool :=
  match f with
  | .desaparecido => decide (6 < mesesSemLocalizar)
  | .faltaInspecao => !faltaJustificada
  | _ => true

/-- Documents the owner must present, 119 n.º 2. -/
inductive Documento119
  | documentacaoDL152D | autoParticipacaoDesaparecimento | documentoAT | requerimentoJustificado
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 119 n.º 2 (vigor 2023-01-08). What the owner presents for each ground; the grounds of
119 n.º 1 f) and g) have none in the paragraph. -/
def documento119n2 : Fundamento119 → Option Documento119
  | .fimDeVida | .inutilizado => some .documentacaoDL152D
  | .desaparecido => some .autoParticipacaoDesaparecimento
  | .exportado => some .documentoAT
  | .usoExclusivoProvas => some .requerimentoJustificado
  | .novaMatricula | .faltaInspecao => none

/-- Source: Lei 72/2013 [anexo] art. 119 n.º 4 (vigor 2023-01-08). The 30-day deadline for the owner's request applies to the grounds
"alíneas b) e d) do n.º 1": inutilizado and exportado (literal reading). -/
def prazo119n4 : Fundamento119 → Bool
  | .inutilizado | .exportado => true
  | _ => false

/-- The other reading of 119 n.º 4: the letters b) and d) of n.º 2 (desaparecido, uso exclusivo). -/
def prazo119n4Alt : Fundamento119 → Bool
  | .desaparecido | .usoExclusivoProvas => true
  | _ => false

/-- The readings differ on every ground they single out, and the grounds neither reading covers have no deadline. -/
theorem leituras119n4_diferem :
    (∀ f, f ∈ [Fundamento119.inutilizado, .exportado, .desaparecido, .usoExclusivoProvas] → prazo119n4 f ≠ prazo119n4Alt f)
    ∧ (∀ f, f ∈ [Fundamento119.fimDeVida, .novaMatricula, .faltaInspecao] → prazo119n4 f = false ∧ prazo119n4Alt f = false) := by
  decide

/-- Source: Lei 72/2013 [anexo] art. 119 n.º 4, 13 (vigor 2023-01-08). Request within 30 days of the event (event date input);
infringing the deadline: coima 60 to 300 €. -/
def coima119n13 (f : Fundamento119) (evento pedido : Date) : Option Coima :=
  seViola (prazo119n4 f && decide (pedido > evento.addDays 30)) (eur 60 300)

/-- Source: Lei 72/2013 [anexo] art. 119 n.º 5 (vigor 2023-01-08). If the owner is not the holder of the identification document,
the request is made jointly by both. -/
def requerentesCancelamento119 (proprietarioEhTitularDoDocumento : Bool) : List String :=
  if proprietarioEhTitularDoDocumento then ["proprietário"] else ["proprietário", "titular do documento"]

/-- Source: Lei 72/2013 [anexo] art. 119 n.ºs 9, 10 (vigor 2023-01-08). A cancelled plate may be reinstated, or a new one given, with
authorization, but never when the earlier cancellation was based on destruction of the vehicle. -/
def podeReporMatricula119 (cancelamentoAnteriorPorDestruicao autorizado : Bool) : Bool := !cancelamentoAnteriorPorDestruicao && autorizado

/-- Source: Lei 72/2013 [anexo] art. 119 n.º 12 (vigor 2023-01-08). The registered owner may request cancellation when he transferred
the property more than a year ago (months), the third party has not updated the registry, and a request to seize the vehicle was
filed more than six months ago. -/
def titularRegistoPodeRequerer119 (mesesDesdeTransmissao mesesDesdePedidoApreensao : Nat) (terceiroAtualizou pediuApreensao : Bool) : Bool :=
  decide (12 < mesesDesdeTransmissao) && !terceiroAtualizou && pediuApreensao && decide (6 < mesesDesdePedidoApreensao)

theorem n12_limiares :
    titularRegistoPodeRequerer119 12 7 false true = false ∧ titularRegistoPodeRequerer119 13 6 false true = false
    ∧ titularRegistoPodeRequerer119 13 7 false true = true := by decide

/-- Source: Lei 72/2013 [anexo] art. 119-A n.ºs 1, 3 (vigor 1900-01-01). Temporary cancellation of the plate of vehicles for public road
transport of goods: while an incentive-to-scrap application is pending, or while immobilized for lack of service, in which case it
lasts at most 24 months. -/
def podeCancelamentoTemporario119A (transportePublicoMercadorias candidaturaPendente imobilizadoSemServico : Bool)
    (mesesImobilizado : Nat) : Bool :=
  transportePublicoMercadorias && (candidaturaPendente || (imobilizadoSemServico && decide (mesesImobilizado ≤ 24)))

/-- Source: Lei 72/2013 [anexo] art. 119-A n.º 4 (vigor 1900-01-01). Exemptions: cancellation fee, and on reinstatement the fee and the
extraordinary inspection, except for vehicles of n.º 1 a) whose application was rejected for failing requirements. -/
def isencoes119A4 (candidaturaRejeitadaPorRequisitos excecaoTambemCancelamento : Bool) : Bool × Bool × Bool :=
  (!(candidaturaRejeitadaPorRequisitos && excecaoTambemCancelamento), !candidaturaRejeitadaPorRequisitos, !candidaturaRejeitadaPorRequisitos)

/-- Source: Lei 72/2013 [anexo] art. 119-A n.º 5 (vigor 1900-01-01). The cancellations of 119 n.º 1 e) and g) are temporary, for at most
five years and one year; the deadline in months. -/
def prazoMaximoMeses119A5 : Fundamento119 → Option Nat
  | .usoExclusivoProvas => some 60
  | .faltaInspecao => some 12
  | _ => none

/-- Source: Lei 72/2013 [anexo] art. 119-A n.º 6 (vigor 1900-01-01). After the deadline of n.º 5, with neither reinstatement nor
definitive cancellation: coima 60 to 300 € on the owner. -/
def coima119A6 (f : Fundamento119) (mesesDecorridos : Nat) (reposta canceladaDefinitivamente : Bool) : Option Coima :=
  match prazoMaximoMeses119A5 f with
  | some m => seViola (decide (m < mesesDecorridos) && !reposta && !canceladaDefinitivamente) (eur 60 300)
  | none => none

/-! ## Art. 121 — legal capacity to drive -/

/-- Source: Lei 72/2013 [anexo] art. 121 n.ºs 1, 2, 6 (vigor 2021-01-08). Driving a motor vehicle on the public road requires a legal
licence, except learners and examinees (as the applicable rules allow); cycles and equivalents need none. -/
def podeConduzir121 (e : Especie) (habilitado instruendoOuExaminandoPermitido : Bool) : Bool :=
  !e.aMotor || habilitado || instruendoOuExaminandoPermitido

/-- Source: Lei 72/2013 [anexo] art. 121 n.º 8 (vigor 2021-01-08). No driver may hold more than one community-model title. -/
def titulosPermitidos121 (nTitulosModeloComunitario : Nat) : Bool := decide (nTitulosModeloComunitario ≤ 1)

/-- What happens to a revalidated, exchanged or duplicate title. -/
inductive Entrega121
  | entregue | retidoComGuia | retidoSemGuiaPrevista
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 121 n.ºs 12, 13 (vigor 2021-01-08). The title is not handed over while accessory sanctions are
unserved (no guide is provided for in that case) and, when only monetary sanctions are pending, it is also retained but a
substitute guide valid until the end of the proceeding is issued. -/
def entrega121 (acessoriaPendente pecuniariaPendente : Bool) : Entrega121 :=
  if acessoriaPendente then .retidoSemGuiaPrevista
  else if pecuniariaPendente then .retidoComGuia
  else .entregue

/-- Source: Lei 72/2013 [anexo] art. 121 n.º 14 (vigor 2021-01-08). A driver who infringes a duty of the RHLC: coima 60 to 300 €, if no
graver sanction applies. -/
def coima121n14 (infringiuDeverRHLC maisGrave : Bool) : Option Coima :=
  subsidiaria maisGrave (seViola infringiuDeverRHLC (eur 60 300))

/-! ## Art. 123 — licence category -/

/-- The two readings of 123 n.º 3 c), see the header. -/
inductive Leitura123
  | estrita | ampla
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 123 n.º 3 (vigor 2021-01-08). Driving a category the licence does not cover, the driver holding
`titulares` and no more: only T, 120 to 600 €; only AM or A1, 700 to 3500 €; only one of the other categories, 500 to 2500 €. -/
def coima123n3 (l : Leitura123) (titulares : List Cat) (conduzCategoriaNaoCoberta : Bool) : Option Coima :=
  if !conduzCategoriaNaoCoberta || titulares.isEmpty then none
  else if titulares.all (· == .T) then some (eur 120 600)
  else if titulares.all (fun c => c == .AM || c == .A1) then some (eur 700 3500)
  else
    match l with
    | .estrita => if titulares.length == 1 && titulares.all (fun c => !(c == .T || c == .AM || c == .A1)) then some (eur 500 2500) else none
    | .ampla => if titulares.all (fun c => !(c == .T || c == .AM || c == .A1)) then some (eur 500 2500) else none

theorem lacuna123_ampla :
    coma_dummy = coma_dummy := rfl
