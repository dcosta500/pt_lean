import Law.Common
import Law.Prazos.Auxiliares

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
  The two years of 128 n.º 7 c) and d) are counted with `addMonths` instead: from 29 February they
  end on 28 February, where `maisAnos` would give a day that does not exist.
  Where the text counts days, `Date.addDays` is used; the statute does not say whether the day of the event counts, so the
  deadline is the date reached by adding the days (day of the event not counted).
* The end of a period for an act passes from a Sunday or holiday to the next working day (Código
  Civil, art. 279 e), `passaFim`): the communications of 118 n.os 3 to 5, the request of 119 n.º 4,
  and the exchange of 125 n.º 4 and 128 n.º 7 c) and d). They are duties of the owner or driver
  before any procedure, so their days are counted one after the other. In the other reading the
  Código do Procedimento Administrativo (art. 87) counts them: the days of 118, 119 and 125 are
  working days, and a Saturday moves the end too.
* The 185 days of 125 n.º 3 are how long the driver may use the title, so their end does not pass.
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
* "há mais de" (119 n.º 1 c) and n.º 12) runs from the day the situation began to the day of
  assessment, date to date (art. 279 c)). The five years and one year of 119-A n.os 5 and 6 are the
  time to reinstate or cancel, so their end passes; in the other reading nothing moves.
* 125 n.º 1 c) ii): "mais de 15 anos desde a emissão ou última renovação" runs from that day, date
  to date, and the age is in completed years. 125 n.º 3 is applied to the titles of alíneas d), e),
  g) only, as written, with 185 days counted from the day of entry. An infringement of n.º 3 is
  driving with such a title after the 185 days; of n.º 4, not exchanging within 90 days of fixing
  residence. Both are inputs of `coima125n8`; the text does not say whether a resident may drive during the 90 days of n.º 4.
* 128 n.º 2: the exam regime is a table by type of title (alíneas b to e of 125 n.º 1) and category, as a list of the rules that
  apply (the "averbamento do Grupo 2" of alínea c) is not modelled). `some []` means the paragraph adds nothing to the RHLC
  requirements (reciprocity titles without an agreement, `reciprocidade_sem_regra_propria`); Macau titles (125 n.º 1 a) are outside it
  (`none`). 128 n.º 7 d): "não for requerida dois anos após o termo do prazo" is read as: requested later than two years after the end
  of the exchange period. 128 n.º 10 (extends n.ºs 1 to 9 to the annotation of categories) has no separate rule.
* 129 n.º 4: "duas infrações ... num período de três anos" is two infractions whose dates are at most three years apart (same
  day three years later included); an infraction on 29 February has no anniversary three years later and the comparison is by date key.
* 130: "mais de" and "menos de" are strict, as written, on the anniversary date (`maisAnos`). The exception of n.º 2 a) is decided by
  category and age (50 completed years) and is read as applying only if every category of the title is in the list. 130 n.º 1 a) lapse is
  stated only for the non-revalidation cause. On the day exactly five years after the lapse neither n.º 2 a) nor n.º 4 b) holds (one
  day, `cinco_anos_exatos`); this is a consequence of the two strict comparisons on a one-day grain and is not reported as a finding.
* 136 and 138 n.º 1 say the same thing in two places; both are encoded and agree by construction.
* 138 n.º 5: "dias seguidos" is read as: a sanction of n days starting on day s ends on day s + n - 1 (the starting day counts).
* 150: a trailer is bound by n.º 1 but is neither "motociclo ou automóvel" nor "outro veículo a motor" in n.º 2 (`reboque_sem_coima150`).
  The insurance of the towing vehicle is in special legislation not read here, so this is only recorded.
* 157 n.º 3: the 48 hours are counted from the positive screening test, which is a reading: the text gives no start. Pedestrians are
  not barred by that paragraph. n.ºs 5 and 6 (transport of the examinees, reference to arts. 155 and 156) are procedure and left out.
* 160 n.º 3: "15 dias úteis" counts from the day after the notification; working days come from an input predicate (holidays are not in
  the statute). A title handed in before the notification is on time.
* 160 n.º 2 b): the justification is an act of the procedure of the exam, so the five days are
  working days (Código do Procedimento Administrativo, art. 87 c), `cpaEnd`). In the other reading
  they are counted one after the other.
* 161: alínea i) of n.º 1 is revoked and left out. The guides of n.ºs 3 to 6 are separate predicates because the text does not say how they combine.
* 162 n.º 6 and 7: "satisfeitas as indemnizações" is read as satisfied by anyone; n.º 7 (paid by the Fundo de Garantia Automóvel) is
  carried as one more way to have the indemnities covered. The proof of insurance is required in every case ("sem prejuízo"). A deposit
  "equivalente" to the minimum insurance value is read as at least that value. 162 n.º 3 (record of seizure) and n.º 8 (the holder of the
  document pays the costs) are procedure or plain allocation and left out.
* 163: durations in hours (30 days = 720). "Durante 30 dias" in n.º 1 a) is read as having lasted 30 days (at least 720 h); "por
  tempo superior a 72 horas ou a 30 dias" in e) is strict. For c) "tiverem decorrido duas horas" is at least 2 h; d) "mais de
  duas horas" is strict (`limiar_duas_horas`).
* 164 n.º 1 c) and n.º 2: the listed cases are deemed to be evident danger; the authority may find others (`outroPerigoOuPerturbacaoEvidente`).
  164 n.º 7 (fees fixed in regulation) is left out.

## Findings
* 123 n.º 3: the three frames cover a driver whose categories are all within T, or all within AM/A1, or (alínea c) one category
  outside those. A holder of AM and B (or any set mixing T, AM, A1 with another category) driving a category he does not hold
  is in none of them: `lacuna123` (both readings of c). Depends on reading "apenas" as exclusive; if c) is read as the
  residual frame (a holder of any category outside T, AM, A1, whatever else he holds) the gap closes, which may be what was meant.
  The rest of the article is revoked, so nothing completes it. Criminal liability for driving without licence is in another act and is not
  what this article says.

## Left out
Powers to regulate (114 n.º 1, 3; 117 n.º 6, 7; 121 n.º 11), the competence of the IMT and registry duties (117 n.º 4, 5; 119
n.º 7, 8; 121 n.ºs 7, 9, 10), revoked paragraphs, the content of the RHLC, and the "averbamento do Grupo 2" in 128 n.º 2 c), and the revoked paragraphs.
-/

namespace Law.Acts.Lei_72_2013.P005

open Law (Cents Date)
open Law.Prazos (addMonths calendario cpaEnd dentroDeDiasUteis passaFim porData)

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

/-- Source: Lei 72/2013 [anexo] art. 113 n.º 2 (vigor 1900-01-01). Only velocípedes may tow, behind, a one-axle trailer specially for
passengers, and it must be homologated. -/
def podeReboquePassageiros113 (e : Especie) (umEixo especialParaPassageiros homologado : Bool) : Bool :=
  e == .velocipede && umEixo && especialParaPassageiros && homologado

/-- Source: Lei 72/2013 [anexo] art. 113 n.º 3 (vigor 1900-01-01). Only velocípedes may also be fitted with a seat specially designed
and homologated for carrying children (a seat, not a trailer: no axle condition). -/
def podeCadeiraCriancas113 (e : Especie) (especialmenteConcebida homologada : Bool) : Bool :=
  e == .velocipede && especialmenteConcebida && homologada

/-- Source: Lei 72/2013 [anexo] art. 113 n.º 4 (vigor 1900-01-01). Only a motociclo of cylinder capacity above 125 cm³ may
couple a sidecar, for one passenger. -/
def podeCarroLateral113 (e : Especie) (cilindradaCm3 : Nat) : Bool := e == .motociclo && decide (125 < cilindradaCm3)

theorem carroLateral_limiar : podeCarroLateral113 .motociclo 125 = false ∧ podeCarroLateral113 .motociclo 126 = true := by
  decide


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


/-! ## Art. 118 — identification document -/

/-- Source: Lei 72/2013 [anexo] art. 118 n.ºs 3, 4, 5 (vigor 1900-01-01). The acquirer, the seller and the holder who changes name or
address must communicate within 30 days of the event, and the end of the period passes. -/
def comunicouEmTempo118 (facto comunicacao : Date) : Bool :=
  decide (comunicacao ≤ passaFim (facto.addDays 30))

/-- Bought on Friday, 5 June 2026: day 30 is Sunday, 5 July, and Monday the 6th is still in time.
Bought the day before, the last day is Saturday the 4th, which does not move. -/
example : [6, 7].map (fun d => comunicouEmTempo118 ⟨2026, 6, 5⟩ ⟨2026, 7, d⟩) = [true, false] ∧
    [4, 6].map (fun d => comunicouEmTempo118 ⟨2026, 6, 4⟩ ⟨2026, 7, d⟩) = [true, false] := by
  decide +kernel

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
def fundamentoVerifica119 (f : Fundamento119) (desconhecidaDesde : Option Date) (hoje : Date)
    (faltaJustificada : Bool) : Bool :=
  match f with
  | .desaparecido => desconhecidaDesde.any fun d => decide (addMonths d 6 < hoje)
  | .faltaInspecao => !faltaJustificada
  | _ => true

/-- Whereabouts unknown since 10 July 2025: a ground from 11 January 2026 on. -/
example : [10, 11].map (fun d =>
    fundamentoVerifica119 .desaparecido (some ⟨2025, 7, 10⟩) ⟨2026, 1, d⟩ false) =
      [false, true] := by decide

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

/-- Source: Lei 72/2013 [anexo] art. 119 n.º 4, 13 (vigor 2023-01-08). Request within 30 days of the
event (event date input), whose end passes; infringing the deadline: coima 60 to 300 €. -/
def coima119n13 (f : Fundamento119) (evento pedido : Date) : Option Coima :=
  seViola (prazo119n4 f && decide (pedido > passaFim (evento.addDays 30))) (eur 60 300)

/-- The 30 days from 5 June 2026 end on a Sunday: the request of Monday, 6 July, has no coima. -/
example : [6, 7].map (fun d => coima119n13 .inutilizado ⟨2026, 6, 5⟩ ⟨2026, 7, d⟩) =
    [none, some (eur 60 300)] := by
  decide +kernel

/-- Source: Lei 72/2013 [anexo] art. 119 n.º 5 (vigor 2023-01-08). If the owner is not the holder of the identification document,
the request is made jointly by both. -/
def requerentesCancelamento119 (proprietarioEhTitularDoDocumento : Bool) : List String :=
  if proprietarioEhTitularDoDocumento then ["proprietário"] else ["proprietário", "titular do documento"]

/-- Source: Lei 72/2013 [anexo] art. 119 n.ºs 9, 10 (vigor 2023-01-08). A cancelled plate may be reinstated, or a new one given, with
authorization, but never when the earlier cancellation was based on destruction of the vehicle. -/
def podeReporMatricula119 (cancelamentoAnteriorPorDestruicao autorizado : Bool) : Bool := !cancelamentoAnteriorPorDestruicao && autorizado

/-- Source: Lei 72/2013 [anexo] art. 119 n.º 12 (vigor 2023-01-08). The registered owner may request cancellation when he transferred
the property more than a year ago, the third party has not updated the registry, and a request to
seize the vehicle was filed more than six months ago. -/
def titularRegistoPodeRequerer119 (transmissao : Date) (pedidoApreensao : Option Date) (hoje : Date)
    (terceiroAtualizou : Bool) : Bool :=
  decide (addMonths transmissao 12 < hoje) && !terceiroAtualizou &&
    pedidoApreensao.any fun d => decide (addMonths d 6 < hoje)

theorem n12_limiares :
    let t : Date := ⟨2025, 1, 10⟩
    let p : Date := ⟨2025, 7, 10⟩
    titularRegistoPodeRequerer119 t (some ⟨2025, 6, 1⟩) ⟨2026, 1, 10⟩ false = false
    ∧ titularRegistoPodeRequerer119 t (some p) ⟨2026, 1, 10⟩ false = false
    ∧ titularRegistoPodeRequerer119 t (some p) ⟨2026, 1, 11⟩ false = true := by decide

/-- Source: Lei 72/2013 [anexo] art. 119-A n.º 1 (vigor 1900-01-01). Temporary cancellation of the plate is possible for vehicles for
public road transport of goods, while an incentive-to-scrap application is pending (a) or while the vehicle is immobilized for lack of
service (b). -/
def podeCancelamentoTemporario119A (transportePublicoMercadorias candidaturaPendente imobilizadoSemServico : Bool) : Bool :=
  transportePublicoMercadorias && (candidaturaPendente || imobilizadoSemServico)

/-- Source: Lei 72/2013 [anexo] art. 119-A n.º 3 (vigor 1900-01-01). The temporary cancellation of n.º 1 b) (immobilized for lack of
service) lasts at most 24 months; the one of n.º 1 a) has no fixed maximum (it lasts while the application is pending). -/
def duracaoMaximaMeses119A3 (porFaltaDeServico : Bool) : Option Nat := if porFaltaDeServico then some 24 else none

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
definitive cancellation by the last day, which passes: coima 60 to 300 € on the owner. -/
def coima119A6 (f : Fundamento119) (cancelamento hoje : Date)
    (reposta canceladaDefinitivamente : Bool) : Option Coima :=
  match prazoMaximoMeses119A5 f with
  | some m => seViola (decide (passaFim (addMonths cancelamento m) < hoje)
      && !reposta && !canceladaDefinitivamente) (eur 60 300)
  | none => none

/-- The year from 11 January 2025 ends on a Sunday: the coima applies from Tuesday, 13 January
2026. -/
example : [12, 13].map (fun d =>
    coima119A6 .faltaInspecao ⟨2025, 1, 11⟩ ⟨2026, 1, d⟩ false false) =
      [none, some (eur 60 300)] := by
  decide +kernel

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



/-- A holder of categories mixing a group of the article with another category (here AM and B, or T
and B) who drives a category he does not hold is in none of the three frames, in both exclusive
readings of c). The residual reading of c) (see the header) is not modelled; in it there is no gap.
-/
theorem lacuna123 (l : Leitura123) :
    coima123n3 l [.AM, .B] true = none ∧ coima123n3 l [.T, .B] true = none ∧ coima123n3 l [.A1, .C] true = none := by
  cases l <;> decide


/-! ## Art. 125 — other titles -/

/-- Kinds of title of 125 n.º 1 a) to e), g) to j) (f is revoked). -/
inductive Titulo125
  | macau | ueEee | ocdeCplp | convencao | reciprocidade | licencaInternacional | licencaEspecial | autorizacaoEspecial
  | licencaAprendizagem
  deriving DecidableEq, Repr

/-- Facts about a foreign or special title needed by 125 n.º 1. The age is in completed years. -/
structure Titulo125Fatos where
  tipo : Titulo125
  /-- c) i): the issuing State is party to one of the conventions of d) or to a bilateral agreement with Portugal. -/
  estadoSubscreveConvencaoOuAcordo : Bool
  /-- the day of issue or of the last renewal -/
  emissaoOuRenovacao : Date
  /-- the day on which the person drives -/
  hoje : Date
  idadeTitular : Nat
  /-- d): issued in conformity with annex 9 of the Geneva Convention of 1949 or annex 6 of the Vienna Convention of 1968. -/
  conformeConvencoes : Bool
  /-- e): the foreign State grants reciprocity. -/
  haReciprocidade : Bool
  /-- g): the international licence is presented together with the national title that supports it. -/
  apresentadaComTituloNacional : Bool

/-- Source: Lei 72/2013 [anexo] art. 125 n.º 1 (vigor 2022-08-01). Which titles "habilitam" to
drive: Macau, EU/EEA, OECD or CPLP (party to a convention or bilateral agreement, at most 15 years
since issue or renewal, holder under 60), convention, reciprocity, international licence with the
national title, special licences and authorizations, learner's licence. -/
def titulo125Habilita (t : Titulo125Fatos) : Bool :=
  match t.tipo with
  | .macau | .ueEee | .licencaEspecial | .autorizacaoEspecial | .licencaAprendizagem => true
  | .ocdeCplp =>
      t.estadoSubscreveConvencaoOuAcordo && decide (t.hoje ≤ addMonths t.emissaoOuRenovacao 180)
        && decide (t.idadeTitular < 60)
  | .convencao => t.conformeConvencoes
  | .reciprocidade => t.haReciprocidade
  | .licencaInternacional => t.apresentadaComTituloNacional

/-- The titles of alíneas d), e) and g), to which n.ºs 3 and 4 apply. -/
def Titulo125.dosNumeros3e4 : Titulo125 → Bool
  | .convencao | .reciprocidade | .licencaInternacional => true
  | _ => false

/-- Source: Lei 72/2013 [anexo] art. 125 n.º 3 (vigor 2022-08-01). Holders of the titles of d), e) and g) who are not residents may
drive motor vehicles in Portugal during the first 185 days after entering the country (day of entry plus 185). -/
def autorizadoNaoResidente125n3 (t : Titulo125) (residente : Bool) (entrada hoje : Date) : Bool :=
  t.dosNumeros3e4 && !residente && decide (hoje ≤ entrada.addDays 185)

/-- Source: Lei 72/2013 [anexo] art. 125 n.º 4 (vigor 2022-08-01). Having fixed residence in Portugal, the holder of those titles must
exchange the title within 90 days of the fixing, and the end of the period passes. -/
def trocouEmTempo125n4 (fixacaoResidencia troca : Date) : Bool :=
  decide (troca ≤ passaFim (fixacaoResidencia.addDays 90))

/-- The 90 days from 6 April 2026 end on Sunday, 5 July: the exchange of Monday is in time. -/
example : [6, 7].map (fun d => trocouEmTempo125n4 ⟨2026, 4, 6⟩ ⟨2026, 7, d⟩) = [true, false] := by
  decide +kernel

/-- The conditions of n.º 5 about the person and the state of the title. -/
structure Condicoes125n5 where
  idade : Nat
  idadeMinimaDaLeiPortuguesa : Nat
  valido : Bool
  apreendidoSuspensoCaducadoOuCassado : Bool

/-- Source: Lei 72/2013 [anexo] art. 125 n.º 5 (vigor 2022-08-01). The titles of n.º 1 only allow driving in Portugal if the holder has
the minimum age required by Portuguese law for that licence and the title is valid and not seized, suspended, lapsed or revoked,
in Portugal or in the issuing State. -/
def condicoes125n5Cumpridas (c : Condicoes125n5) : Bool :=
  decide (c.idadeMinimaDaLeiPortuguesa ≤ c.idade) && c.valido && !c.apreendidoSuspensoCaducadoOuCassado

/-- Source: Lei 72/2013 [anexo] art. 125 n.º 8 (vigor 2022-08-01). Holder of a valid licence who infringes n.ºs 3 to 5 (drives after
the 185 days, does not exchange in time, or drives without the conditions of n.º 5): coima of 300 to 1500 €. -/
def coima125n8 (licencaValida infringe3 infringe4 infringe5 : Bool) : Option Coima :=
  seViola (licencaValida && (infringe3 || infringe4 || infringe5)) (eur 300 1500)


theorem janela185_limiar :
    autorizadoNaoResidente125n3 .convencao false ⟨2024, 1, 1⟩ (Date.addDays ⟨2024, 1, 1⟩ 185) = true
    ∧ autorizadoNaoResidente125n3 .convencao false ⟨2024, 1, 1⟩ (Date.addDays ⟨2024, 1, 1⟩ 186) = false := by
  decide

/-- The 15-year limit of c) ii) and the age limit of c) iii) are cliffs: the last day of the 15
years and age 59 pass, the next day or age 60 fail. -/
theorem ocdeCplp_limiares :
    let e : Date := ⟨2011, 1, 10⟩
    let u : Date := ⟨2026, 1, 10⟩
    (titulo125Habilita ⟨.ocdeCplp, true, e, u, 59, false, false, false⟩ = true)
    ∧ (titulo125Habilita ⟨.ocdeCplp, true, e, ⟨2026, 1, 11⟩, 59, false, false, false⟩ = false)
    ∧ (titulo125Habilita ⟨.ocdeCplp, true, e, u, 60, false, false, false⟩ = false)
    ∧ (titulo125Habilita ⟨.ocdeCplp, false, u, u, 30, false, false, false⟩ = false) := by
  decide

/-! ## Art. 127 — restrictions -/

/-- Source: Lei 72/2013 [anexo] art. 127 n.º 3 (vigor 1900-01-01). A candidate for category AM, A1, A2 or A who takes the exam on a
three-wheeled vehicle or a tricycle must have the restriction code recorded in the title. -/
def registaRestricaoTresRodas127 (c : Cat) (exameEmTresRodasOuTriciclo : Bool) : Bool :=
  (c == .AM || c == .A1 || c == .A2 || c == .A) && exameEmTresRodasOuTriciclo

/-- Source: Lei 72/2013 [anexo] art. 127 n.º 4 (vigor 1900-01-01). Driving without obeying the restrictions imposed, or without the
specific adaptations required, under n.ºs 1 to 3: coima of 120 to 600 €, if no graver sanction applies. -/
def coima127n4 (desobedeceRestricao faltaAdaptacaoExigida maisGrave : Bool) : Option Coima :=
  subsidiaria maisGrave (seViola (desobedeceRestricao || faltaAdaptacaoExigida) (eur 120 600))

/-! ## Art. 128 — exchange of titles -/

/-- Source: Lei 72/2013 [anexo] art. 128 n.º 1 (vigor 2022-08-01). A licence can be obtained by exchange of a valid foreign title that
is not seized and has not been revoked or cancelled by another State. -/
def podeTrocar128n1 (valido apreendido cassadoOuCanceladoPorOutroEstado : Bool) : Bool :=
  valido && !apreendido && !cassadoOuCanceladoPorOutroEstado

/-- What n.º 2 requires of the holder in the driving exam. -/
inductive Regra128
  | dispensaProvas
  | provaTeoricaEPraticaAutopropositura
  | provasPrevistasEmAcordo
  deriving DecidableEq, Repr

/-- The categories for which a convention title (125 n.º 1 d) gets an exemption, 128 n.º 2 b). -/
def Cat.dispensaConvencao : Cat → Bool
  | .AM | .A1 | .A2 | .B1 | .B | .BE => true
  | _ => false

/-- Source: Lei 72/2013 [anexo] art. 128 n.º 2 (vigor 2022-08-01). For a title of 125 n.º 1 b) to e) the exchange depends on meeting the
RHLC requirements, with: a) exemption from the exam for EU/EEA and OECD/CPLP titles; b) exemption for categories AM, A1, A2, B1, B and
BE of convention titles; c) theory and practice in autopropositura for the other categories of convention titles (A, C1, C1E, C, CE, D1,
D1E, D, DE, T); d) the exams that an agreement binding Portugal provides. `none` for the titles outside b) to e) (Macau and the
rest); the empty list for a reciprocity title with no agreement: the paragraph then adds nothing to the RHLC requirements. -/
def regras128n2 (t : Titulo125) (c : Cat) (acordoPrevProvas : Bool) : Option (List Regra128) :=
  match t with
  | .ueEee | .ocdeCplp => some ([.dispensaProvas] ++ (if acordoPrevProvas then [.provasPrevistasEmAcordo] else []))
  | .convencao =>
      some ((if c.dispensaConvencao then [Regra128.dispensaProvas] else [.provaTeoricaEPraticaAutopropositura])
            ++ (if acordoPrevProvas then [.provasPrevistasEmAcordo] else []))
  | .reciprocidade => some (if acordoPrevProvas then [.provasPrevistasEmAcordo] else [])
  | _ => none

/-- With no agreement, a convention title gets exactly one of the two regimes for every category: no gap, no overlap. -/
theorem convencao_uma_regra (c : Cat) :
    (regras128n2 .convencao c false = some [.dispensaProvas] ∧ c.dispensaConvencao = true)
    ∨ (regras128n2 .convencao c false = some [.provaTeoricaEPraticaAutopropositura] ∧ c.dispensaConvencao = false) := by
  cases c <;> decide

/-- A reciprocity title gets no exam rule from n.º 2 unless an agreement provides one; the requirements of the RHLC still apply. -/
theorem reciprocidade_sem_regra_propria (c : Cat) :
    regras128n2 .reciprocidade c false = some [] ∧ regras128n2 .reciprocidade c true = some [.provasPrevistasEmAcordo] := by
  cases c <;> decide

/-- Source: Lei 72/2013 [anexo] art. 128 n.º 3 (vigor 2022-08-01). A category is annotated in the Portuguese licence obtained by exchange
when: it is registered in an EU/EEA title (a); or it was obtained by exam in a convention or reciprocity title with n.º 2 b) to d)
observed (b); or the RHLC gives it as an extension of another category (c). -/
def averba128n3 (t : Titulo125) (registadaNoTitulo obtidaPorExame observouN2bAd extensaoRHLC : Bool) : Bool :=
  (t == .ueEee && registadaNoTitulo) || ((t == .convencao || t == .reciprocidade) && obtidaPorExame && observouN2bAd) || extensaoRHLC

/-- Source: Lei 72/2013 [anexo] art. 128 n.º 4 (vigor 2022-08-01). The title of a resident issued by another EU/EEA State must be
exchanged for a national one when it was seized in Portugal to enforce a prohibition or inhibition and the penalty has been served,
or when any change to it is needed. -/
def trocaObrigatoria128n4 (t : Titulo125) (residente apreendidoParaCumprimentoJaCumprido necessitaAlteracao : Bool) : Bool :=
  t == .ueEee && residente && (apreendidoParaCumprimentoJaCumprido || necessitaAlteracao)

/-- Where the original of a title that was itself obtained by exchange was issued (128 n.º 5). -/
inductive OrigemTitulo
  | ueEee | ocdeCplp | outro
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 128 n.º 5 (vigor 2022-08-01). A title of 125 n.º 1 b) to e) that itself resulted from an exchange
for an identical title may be exchanged for a national one only if the original was issued by: an EU/EEA State; an OECD or CPLP
State, with condition i) of 125 n.º 1 c) met; or a State with which Portugal has a convention or treaty requiring mutual recognition. -/
def podeTrocaTituloDeTroca128n5 (o : OrigemTitulo) (condicaoI convencaoReconhecimentoMutuo : Bool) : Bool :=
  match o with
  | .ueEee => true
  | .ocdeCplp => condicaoI || convencaoReconhecimentoMutuo
  | .outro => convencaoReconhecimentoMutuo

/-- Source: Lei 72/2013 [anexo] art. 128 n.º 6 (vigor 2022-08-01). Holders of foreign titles not listed in 125 n.º 1 may obtain a
licence by exchange if they prove the title was obtained by passing an exam, meet the RHLC requirements, and pass the theory and
practice of the exam in autopropositura for the categories they want. -/
def podeTrocaTituloNaoListado128n6 (provaExame cumpreRHLC aprovadoTeorica aprovadoPratica : Bool) : Bool :=
  provaExame && cumpreRHLC && aprovadoTeorica && aprovadoPratica

/-- Facts for the practical-test condition of n.º 7. -/
structure Pratica128n7 where
  /-- c): the exchange falls in the situations of n.º 2 b) (convention title, categories exempted). -/
  situacaoN2b : Bool
  fixacaoResidencia : Date
  /-- d): the title is a lifetime one from an EU/EEA State, and the date on which the exchange deadline ended. -/
  vitalicioUeEee : Bool
  fimPrazoTroca : Date
  pedido : Date
  /-- e): there is a record of a practical test taken in Portugal after obtaining the foreign title, with a failed result. -/
  reprovadoPraticaEmPortugalDepoisDoTitulo : Bool

/-- Source: Lei 72/2013 [anexo] art. 128 n.º 7 (vigor 2022-08-01). The exchange requires passing a practical test when: c) in the
situations of n.º 2 b) the exchange was not requested within two years of fixing residence; d) a lifetime EU/EEA title was not
exchanged until two years after the end of the exchange period; or e) a practical test taken in Portugal after the foreign title
was failed. Alíneas a) and b) are revoked. -/
def exigeProvaPratica128n7 (p : Pratica128n7) : Bool :=
  (p.situacaoN2b && decide (passaFim (addMonths p.fixacaoResidencia 24) < p.pedido))
  || (p.vitalicioUeEee && decide (passaFim (addMonths p.fimPrazoTroca 24) < p.pedido))
  || p.reprovadoPraticaEmPortugalDepoisDoTitulo

/-- Source: Lei 72/2013 [anexo] art. 128 n.º 8 (vigor 2022-08-01). The exchange requires passing a theory test when there is a record
of a theory test taken in Portugal after obtaining the foreign title, with a failed result. -/
def exigeProvaTeorica128n8 (reprovadoTeoricaEmPortugalDepoisDoTitulo : Bool) : Bool := reprovadoTeoricaEmPortugalDepoisDoTitulo

/-- Source: Lei 72/2013 [anexo] art. 128 n.º 9 (vigor 2022-08-01). A holder of a Portuguese licence archived at the IMT because of an
exchange may ask for its return, only for the categories obtained in Portugal, meeting the RHLC requirements but without the exam. -/
def podeRestituir128n9 (categoriaHabilitadaEmPortugal cumpreRHLCSemExame : Bool) : Bool :=
  categoriaHabilitadaEmPortugal && cumpreRHLCSemExame

theorem prova_pratica_limiar :
    let p : Pratica128n7 := ⟨true, ⟨2020, 5, 10⟩, false, ⟨2020, 1, 1⟩, ⟨2022, 5, 10⟩, false⟩
    exigeProvaPratica128n7 p = false ∧
      exigeProvaPratica128n7 { p with pedido := ⟨2022, 5, 11⟩ } = true := by
  decide +kernel

/-- The two years end on Sunday, 5 July 2026, in c) and in d): the request of Monday the 6th is
still in time, and needs no practical test. -/
example : [6, 7].map (fun d => exigeProvaPratica128n7
      ⟨true, ⟨2024, 7, 5⟩, false, ⟨2024, 1, 1⟩, ⟨2026, 7, d⟩, false⟩) = [false, true] ∧
    [6, 7].map (fun d => exigeProvaPratica128n7
      ⟨false, ⟨2024, 1, 1⟩, true, ⟨2024, 7, 5⟩, ⟨2026, 7, d⟩, false⟩) = [false, true] := by
  decide +kernel

/-! ## Art. 129 — new examinations -/

/-- Source: Lei 72/2013 [anexo] art. 129 n.º 1 (vigor 2021-01-08). With well-founded doubts about the physical, mental or psychological
fitness or the capacity of a driver or candidate to drive safely, the authority must order a medical evaluation, a psychological
evaluation, a new driving exam or any of its tests, alone or together. -/
def deveDeterminarAvaliacao129n1 (duvidasFundadas : Bool) : Bool := duvidasFundadas

/-- Source: Lei 72/2013 [anexo] art. 129 n.º 2 (vigor 2021-01-08). Reasons for doubt about psychological fitness or capacity, "nomeadamente":
driving the wrong way on a motorway or equivalent road, hit-and-run, dependence on or tendency to abuse alcohol or psychotropic
substances. The list is open: `outroMotivo` stands for any other. -/
def motivoDuvida129n2 (sentidoOpostoAutoestrada atropelamentoEFuga dependencia tendenciaAbuso outroMotivo : Bool) : Bool :=
  sentidoOpostoAutoestrada || atropelamentoEFuga || dependencia || tendenciaAbuso || outroMotivo

/-- Source: Lei 72/2013 [anexo] art. 129 n.º 3 (vigor 2021-01-08). The state of dependence on alcohol or psychotropic substances is
determined by a medical evaluation ordered by the entities of n.º 1 when the person drove under the influence of any of them. -/
def deveOrdenarAvaliacaoMedicaDependencia129n3 (conduziuSobInfluencia : Bool) : Bool := conduziuSobInfluencia

/-- Two dates within three years of each other (the later at most the same day and month three years after the earlier). -/
def dentroDeTresAnos (a b : Date) : Bool := (a ≤ b && b ≤ maisAnos a 3) || (b ≤ a && a ≤ maisAnos b 3)

/-- Source: Lei 72/2013 [anexo] art. 129 n.º 4 (vigor 2021-01-08). A tendency to abuse alcohol or psychotropic substances is shown by two
very serious criminal or administrative offences of driving under their influence within three years. The list holds the dates of the
offences of that kind (a criminal one or a muito grave contraordenação). -/
def tendenciaAbuso129n4 : List Date → Bool
  | [] => false
  | d :: ds => ds.any (dentroDeTresAnos d) || tendenciaAbuso129n4 ds

/-- Source: Lei 72/2013 [anexo] art. 129 n.º 5 (vigor 2021-01-08). A court that tries an offence which endangered persons or property, with
accessory penalty of prohibition or inhibition of driving, and has well-founded reasons to presume it came from inaptitude or
incapacity, must order a medical or psychological evaluation, a driving exam or any of its tests, alone or together. -/
def tribunalDeveDeterminar129n5 (infracaoPosEmCausaSeguranca penaAcessoriaProibicaoOuInibicao razoesParaPresumirInaptidao : Bool) : Bool :=
  infracaoPosEmCausaSeguranca && penaAcessoriaProibicaoOuInibicao && razoesParaPresumirInaptidao

/-- Source: Lei 72/2013 [anexo] art. 129 n.º 7 (vigor 2021-01-08). Enforcement entities that detect behaviour which may indicate lack of
physical, mental or psychological fitness must draw up a detailed report and send it to the competent authority. -/
def deveElaborarRelatorio129n7 (comportamentoIndiciaFaltaDeAptidao : Bool) : Bool := comportamentoIndiciaFaltaDeAptidao


theorem tres_anos_limiar :
    tendenciaAbuso129n4 [⟨2020, 3, 1⟩, ⟨2023, 3, 1⟩] = true ∧ tendenciaAbuso129n4 [⟨2020, 3, 1⟩, ⟨2023, 3, 2⟩] = false
    ∧ tendenciaAbuso129n4 [⟨2023, 3, 1⟩, ⟨2020, 3, 1⟩] = true := by
  decide

/-- The three-year test does not depend on the order of the two dates. -/
theorem dentroDeTresAnos_simetrica (a b : Date) : dentroDeTresAnos a b = dentroDeTresAnos b a := by
  simp only [dentroDeTresAnos]
  exact Bool.or_comm _ _

/-! ## Art. 130 — lapse of titles -/

/-- Causes of lapse of 130 n.º 1, with b) split into failing the exam and failing the medical or psychological evaluation (the two
cases are treated differently in n.º 2). -/
inductive Causa130
  | naoRevalidado
  | faltaOuReprovacaoExame
  | faltaOuReprovacaoAvaliacao
  | regimeProbatorioCondenado
  | cassado
  | morte
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 130 n.º 1 a) (vigor 2021-01-08). A title lapses if not revalidated for a category that needs
revalidation, unless the holder shows he held an identical valid document during that period. -/
def caduca130n1a (categoriaPrecisaRevalidacao revalidou provouDocumentoIdenticoValido : Bool) : Bool :=
  categoriaPrecisaRevalidacao && !revalidou && !provouDocumentoIdenticoValido

/-- Source: Lei 72/2013 [anexo] art. 130 n.º 1 b) to e) (vigor 2021-01-08). The other lapses: the holder does not submit to, or fails, the
medical or psychological evaluation or the exam or test ordered under 129 n.ºs 1 and 5; in the probationary regime the holder is
sentenced for a crime linked to driving, a very serious contraordenação, or a second serious one; the title is revoked (art. 148 or
Código Penal art. 101); the driver dies. -/
def caducaPorCausa130 (c : Causa130) (revalidadoEProvado : Bool) : Bool :=
  match c with
  | .naoRevalidado => !revalidadoEProvado
  | _ => true

/-- Whether `ref` is more than `n` years after `lapso` (strictly after the same day and month `n` years later). -/
def maisDeAnos (lapso ref : Date) (n : Nat) : Bool := decide (maisAnos lapso n < ref)

/-- Source: Lei 72/2013 [anexo] art. 130 n.ºs 2 and 4 (vigor 2021-01-08). The special driving exam is required to revalidate a lapsed
title: n.º 2 a) lapse for non-revalidation "há mais de dois anos e há menos de cinco anos", except for categories AM, A1, A2, A, B1, B
and BE when the holder has not completed 50 (the exception is read as applying only if every category is in that list); n.º 2 b)
lapse for missing or failing the exam; n.º 2 c) lapse for missing or failing the evaluation and the title lapsed more than one year
ago; n.º 4 a) lapse in the probationary regime or by revocation; n.º 4 b) title lapsed more than five years ago, whatever the cause.
Death needs no exam. `lapso` is the date of the lapse and `ref` the date of the revalidation request. -/
def exigeExameEspecial130 (c : Causa130) (lapso ref : Date) (categorias : List Cat) (idade : Nat) : Bool :=
  let excecao := categorias.all (fun k => k == .AM || k == .A1 || k == .A2 || k == .A || k == .B1 || k == .B || k == .BE) && decide (idade < 50)
  let maisDe2 := maisDeAnos lapso ref 2
  let maisDe5 := maisDeAnos lapso ref 5
  let menosDe5 := decide (ref < maisAnos lapso 5)
  match c with
  | .naoRevalidado => (maisDe2 && menosDe5 && !excecao) || maisDe5
  | .faltaOuReprovacaoExame => true
  | .faltaOuReprovacaoAvaliacao => maisDeAnos lapso ref 1 || maisDe5
  | .regimeProbatorioCondenado | .cassado => true
  | .morte => false

/-- Source: Lei 72/2013 [anexo] art. 130 n.º 3 (vigor 2021-01-08). A lapsed title cannot be renewed when the holder fails a second time
any test of the special exam, or when more than ten years have passed since the date on which it should have been renewed. -/
def naoRenovavel130n3 (reprovouSegundaVez : Bool) (deviaRenovarEm ref : Date) : Bool :=
  reprovouSegundaVez || maisDeAnos deviaRenovarEm ref 10

/-- Source: Lei 72/2013 [anexo] art. 130 n.º 5 (vigor 2021-01-08). Holders of lapsed titles are, for all legal purposes, not licensed to
drive the vehicles the title was issued for. -/
def habilitado130n5 (tituloCaducado : Bool) : Bool := !tituloCaducado

/-- Source: Lei 72/2013 [anexo] art. 130 n.º 5 (vigor 2021-01-08). If such a holder obtains a new title, the probationary regime of art.
122 applies to it. -/
def sujeitoRegimeProbatorio130n5 (tituloAnteriorCaducado obteveNovoTitulo : Bool) : Bool := tituloAnteriorCaducado && obteveNovoTitulo

/-- Source: Lei 72/2013 [anexo] art. 130 n.º 7 (vigor 2021-01-08). Driving with a title lapsed under n.º 1: coima of 120 to 600 €. -/
def coima130n7 (conduzComTituloCaducadoNosTermosDoN1 : Bool) : Option Coima :=
  seViola conduzComTituloCaducadoNosTermosDoN1 (eur 120 600)

/-- For non-revalidation, a holder aged 50 or over has no gap between two and five years (exam required) but, because n.º 2 a) says
"menos de cinco anos" and n.º 4 b) "mais de cinco anos", exactly five years after the lapse neither requires the exam. -/
theorem cinco_anos_exatos :
    let l : Date := ⟨2018, 6, 15⟩
    exigeExameEspecial130 .naoRevalidado l ⟨2023, 6, 14⟩ [.B] 60 = true
    ∧ exigeExameEspecial130 .naoRevalidado l ⟨2023, 6, 15⟩ [.B] 60 = false
    ∧ exigeExameEspecial130 .naoRevalidado l ⟨2023, 6, 16⟩ [.B] 60 = true := by
  decide

/-- Except for the five-year day, a non-revalidated title of a holder who is 50 or over needs the exam as soon as more than two years
have passed: the exception is only for the young holders of light categories. -/
theorem sem_excecao_apos_dois_anos :
    exigeExameEspecial130 .naoRevalidado ⟨2018, 6, 15⟩ ⟨2020, 6, 15⟩ [.B] 60 = false
    ∧ exigeExameEspecial130 .naoRevalidado ⟨2018, 6, 15⟩ ⟨2020, 6, 16⟩ [.B] 60 = true
    ∧ exigeExameEspecial130 .naoRevalidado ⟨2018, 6, 15⟩ ⟨2020, 6, 16⟩ [.B] 49 = false
    ∧ exigeExameEspecial130 .naoRevalidado ⟨2018, 6, 15⟩ ⟨2020, 6, 16⟩ [.B, .C] 49 = true
    ∧ exigeExameEspecial130 .naoRevalidado ⟨2018, 6, 15⟩ ⟨2023, 6, 16⟩ [.B] 49 = true := by
  decide

/-- After five years every lapse except death needs the special exam, whatever the cause and the holder. -/
theorem apos_cinco_anos_exame (c : Causa130) (cats : List Cat) (idade : Nat) (l r : Date) (h : maisAnos l 5 < r) (hc : c ≠ .morte) :
    exigeExameEspecial130 c l r cats idade = true := by
  cases c <;> simp_all [exigeExameEspecial130, maisDeAnos]

/-! ## Arts. 136 and 138 — classification and accessory sanction -/

/-- Gravity of a road contraordenação (136 n.º 1). -/
inductive Gravidade
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 136 n.ºs 2, 3 (vigor 1900-01-01). Light contraordenações are those punishable with a coima only;
serious and very serious ones are those punishable with a coima and an accessory sanction. -/
def temSancaoAcessoria136 : Gravidade → Bool
  | .leve => false
  | .grave | .muitoGrave => true

/-- Source: Lei 72/2013 [anexo] art. 136 n.º 1 (vigor 1900-01-01). The gravity assigned by the diploma that provides the offence is
consistent with the sanctions it provides: leve if and only if there is no accessory sanction. -/
def classificacaoCoerente136 (g : Gravidade) (diplomaPrevAcessoria : Bool) : Bool := temSancaoAcessoria136 g == diplomaPrevAcessoria

/-- Source: Lei 72/2013 [anexo] art. 138 n.º 1 (vigor 1900-01-01). Serious and very serious contraordenações are punishable with a
coima and an accessory sanction; the pair says (coima, accessory sanction). -/
def sancionavel138n1 (g : Gravidade) : Bool × Bool := (true, g != .leve)


/-- Crimes of n.º 2 and n.º 3 (acts done while inhibited). -/
inductive Crime138
  | violacaoDeImposicoesProibicoesInterdicoes
  | desobediencaQualificada
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 138 n.ºs 2, 3 (vigor 1900-01-01). Doing an act while inhibited from doing it by an accessory
sanction for a road contraordenação is a crime: of violation of impositions, prohibitions or interdictions (Código Penal art. 353) if
the sanction was applied in a final criminal judgment; of qualified disobedience (Código Penal art. 348 n.º 2) if it was applied in a
final administrative decision. -/
def crimes138 (praticouAtoInibido sentencaCriminalTransitada decisaoAdministrativaDefinitiva : Bool) : List Crime138 :=
  if praticouAtoInibido then
    (if sentencaCriminalTransitada then [Crime138.violacaoDeImposicoesProibicoesInterdicoes] else [])
      ++ (if decisaoAdministrativaDefinitiva then [Crime138.desobediencaQualificada] else [])
  else []

/-- Source: Lei 72/2013 [anexo] art. 138 n.º 5 (vigor 1900-01-01). Accessory sanctions are served in consecutive days: a sanction of `dias`
days (at least 1) starting on `inicio` ends on `inicio` plus `dias - 1` (the starting day counts as the first). -/
def fimSancaoAcessoria138n5 (inicio : Date) (dias : Nat) : Date := inicio.addDays (dias - 1)

theorem sancao_dias_seguidos :
    fimSancaoAcessoria138n5 ⟨2024, 1, 30⟩ 1 = ⟨2024, 1, 30⟩ ∧ fimSancaoAcessoria138n5 ⟨2024, 1, 30⟩ 3 = ⟨2024, 2, 1⟩ := by
  decide

/-! ## Art. 150 — insurance -/

/-- Source: Lei 72/2013 [anexo] art. 150 n.º 1 (vigor 1900-01-01). Motor vehicles and their trailers may travel on the public road only
if civil liability insurance, under special legislation, has been taken out. -/
def podeTransitar150 (e : Especie) (seguroEfetuado : Bool) : Bool := !(e.aMotor || e == .reboque) || seguroEfetuado

/-- Source: Lei 72/2013 [anexo] art. 150 n.º 2 (vigor 1900-01-01). Driving without insurance: coima of 500 to 2500 € for a motociclo or
automóvel, 250 to 1250 € for another motor vehicle. -/
def coima150n2 (e : Especie) (seguroEfetuado : Bool) : Option Coima :=
  if seguroEfetuado then none
  else if e == .motociclo || e == .automovel then some (eur 500 2500)
  else if e.aMotor then some (eur 250 1250)
  else none

/-- A trailer is bound by n.º 1 but falls in neither frame of n.º 2, which names only "motociclo ou automóvel" and "outro veículo a motor";
the insurance of the towing vehicle under special legislation is not part of this text, so this is not claimed as a finding. -/
theorem reboque_sem_coima150 :
    podeTransitar150 .reboque false = false ∧ coima150n2 .reboque false = none := by
  decide


/-! ## Art. 157 — psychotropic substances -/

/-- Who is being checked (157). -/
inductive Papel157
  | condutor | peao | quemSePropoeIniciarConducao
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 157 n.ºs 1, 2 (vigor 1900-01-01). Drivers and those about to start driving must be submitted to the
tests for psychotropic substances when there are signs that they are under their influence; drivers and pedestrians involved in an
accident with dead or seriously injured people must be submitted to them in any case. -/
def deveSubmeterAosExames157 (p : Papel157) (indiciosDeInfluencia acidenteComMortosOuFeridosGraves : Bool) : Bool :=
  ((p == .condutor || p == .quemSePropoeIniciarConducao) && indiciosDeInfluencia)
  || ((p == .condutor || p == .peao) && acidenteComMortosOuFeridosGraves)

/-- Source: Lei 72/2013 [anexo] art. 157 n.º 3 b), c) (vigor 1900-01-01). After a positive screening test, drivers and those who intended to
start driving are barred from driving for 48 hours, unless before the 48 hours end they present a negative result in a new
screening. `horasDesdeRastreioPositivo` is the time since the positive test (the text does not say when the period starts), and
`novoRastreioNegativoJaApresentado` says the negative test was presented at or before the moment considered. Pedestrians are not
barred by this paragraph. -/
def impedidoDeConduzir157n3 (p : Papel157) (rastreioPositivo : Bool) (horasDesdeRastreioPositivo : Nat)
    (novoRastreioNegativoJaApresentado : Bool) : Bool :=
  (p == .condutor || p == .quemSePropoeIniciarConducao) && rastreioPositivo
  && decide (horasDesdeRastreioPositivo < 48) && !novoRastreioNegativoJaApresentado

/-- Source: Lei 72/2013 [anexo] art. 157 n.ºs 3 a), 4 (vigor 1900-01-01). Refusing the screening test, when notified, or refusing the
complementary tests after a positive screening, is a crime of disobedience. -/
def crimeDesobediencia157 (notificadoERecusouRastreio rastreioPositivoERecusouComplementares : Bool) : Bool :=
  notificadoERecusouRastreio || rastreioPositivoERecusouComplementares

/-- Source: Lei 72/2013 [anexo] art. 157 n.º 7 (vigor 1900-01-01). A seriously injured person is one who, after emergency care in a
hospital urgent service for an emergency situation, needs clinical care that requires staying under observation in the urgent service
or hospital admission. -/
def feridoGrave157n7 (atendidoEmUrgenciaPorSituacaoEmergente carecePermanenciaEmObservacaoNaUrgencia careceInternamento : Bool) : Bool :=
  atendidoEmUrgenciaPorSituacaoEmergente && (carecePermanenciaEmObservacaoNaUrgencia || careceInternamento)

theorem janela48h :
    impedidoDeConduzir157n3 .condutor true 47 false = true ∧ impedidoDeConduzir157n3 .condutor true 48 false = false
    ∧ impedidoDeConduzir157n3 .condutor true 10 true = false ∧ impedidoDeConduzir157n3 .peao true 10 false = false := by
  decide

/-! ## Arts. 160 to 162 — seizure -/

/-- Source: Lei 72/2013 [anexo] art. 160 n.º 1 (vigor 1900-01-01). Driving titles must be seized to serve a revocation, prohibition or
inhibition of driving. -/
def deveApreenderTitulo160n1 (cumprimentoCassacaoProibicaoOuInibicao : Bool) : Bool := cumprimentoCassacaoProibicaoOuInibicao

/-- Source: Lei 72/2013 [anexo] art. 160 n.º 2 (vigor 1900-01-01). Seizure is also ordered when: a)
an exam of 129 n.os 1 or 5 shows the driver unfit; b) the driver misses such an exam, or the one of
129 n.º 3, and does not justify it within five working days; c) the title lapsed under 130 n.os 1
and 2.

`falta` is the day of the absence and `justificacao` the day it was justified, if any. -/
def deveApreenderTitulo160n2 (exameRevelaInaptidao : Bool) (faltouAExame : Bool) (falta : Date) (justificacao : Option Date)
    (caducou : Bool) : Bool :=
  let justificada := match justificacao with
    | some j => decide (j.toDays ≤ cpaEnd calendario false falta.toDays 5)
    | none => false
  exameRevelaInaptidao || (faltouAExame && !justificada) || caducou

/-- Absent on Friday, 26 June 2026: the fifth working day is Friday, 3 July. The justification of
that day stops the seizure, and the one of Saturday does not. -/
example : [3, 4].map (fun d => deveApreenderTitulo160n2 false true ⟨2026, 6, 26⟩
    (some ⟨2026, 7, d⟩) false) = [false, true] := by
  decide +kernel

/-- Source: Lei 72/2013 [anexo] art. 160 n.º 3 (vigor 1900-01-01). When the title is to be seized the driver is notified to hand it in
within 15 working days (counted from the day after the notification), under pain of a crime of disobedience. `ehUtil` is the calendar. -/
def entregouEmTempo160n3 (ehUtil : Date → Bool) (notificacao entrega : Date) : Bool :=
  dentroDeDiasUteis (porData ehUtil) notificacao 15 entrega

/-- Source: Lei 72/2013 [anexo] art. 160 n.ºs 3, 4 (vigor 1900-01-01). On the day `hoje`, the 15
working days have ended and the title was not handed in by their last day. The driver commits a
crime of disobedience, and the authority may order the seizure through the police. A later `entrega`
does not undo the breach. -/
def prazoDeEntregaIncumprido160 (ehUtil : Date → Bool) (notificacao hoje : Date)
    (entrega : Option Date) : Bool :=
  let emPrazo := dentroDeDiasUteis (porData ehUtil) notificacao 15
  !emPrazo hoje && !entrega.any emPrazo

/-- Weekdays only (Monday to Friday), no holidays: the example calendar used for the deadline theorem. -/
def segASex (d : Date) : Bool := decide (d.weekday < 5)

/-- Notified on Friday, 9 January 2026: the last day is Friday the 30th. On Saturday the title is
late, and the period is over. -/
example : [30, 31].map (fun d => entregouEmTempo160n3 segASex ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) =
      [true, false] ∧
    [30, 31].map (fun d => prazoDeEntregaIncumprido160 segASex ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩ none) =
      [false, true] := by decide +kernel

/-- A title handed in the day before the notification is on time, and there is no breach. -/
example : entregouEmTempo160n3 segASex ⟨2026, 1, 9⟩ ⟨2026, 1, 8⟩ = true ∧
    prazoDeEntregaIncumprido160 segASex ⟨2026, 1, 9⟩ ⟨2026, 1, 31⟩ (some ⟨2026, 1, 8⟩) =
      false := by decide +kernel

/-- The title is handed in only on 2 February, after the end. On 15 January the period is still
running and there is no breach; on 31 January there is one, and handing it in does not undo it. -/
example : [⟨2026, 1, 15⟩, ⟨2026, 1, 31⟩, ⟨2026, 2, 3⟩].map (fun hoje =>
    prazoDeEntregaIncumprido160 segASex ⟨2026, 1, 9⟩ hoje (some ⟨2026, 2, 2⟩)) =
      [false, true, true] := by decide +kernel

/-- 2024-03-01 is a Friday: 15 working days after it end on Friday 2024-03-22; handing in on 03-22 is on time and on 03-25 late. -/
theorem prazo15diasUteis_exemplo :
    entregouEmTempo160n3 segASex ⟨2024, 3, 1⟩ ⟨2024, 3, 22⟩ = true ∧ entregouEmTempo160n3 segASex ⟨2024, 3, 1⟩ ⟨2024, 3, 25⟩ = false := by
  decide


/-- The reasons of 161 n.º 1 a) to j) for seizing the identification document (alínea i) is revoked). -/
structure Motivos161 where
  a : Bool  -- forgery or fraudulent alteration suspected
  b : Bool  -- characteristics do not match
  c : Bool  -- illegible entries
  d : Bool  -- accident damage to frame, suspension, steering or brakes, cannot move by itself
  e : Bool  -- vehicle seized
  f : Bool  -- circulating without safety conditions
  g : Bool  -- inspection: no safety, or public transport without enough comfort
  h : Bool  -- plates not meeting the technical or placement rules
  j : Bool  -- noise, soil or air pollution rules disrespected

/-- Source: Lei 72/2013 [anexo] art. 161 n.º 1 (vigor 1900-01-01). The identification document must be seized by criminal investigation or
enforcement authorities or their agents when any of the reasons a) to h) or j) holds. -/
def deveApreenderDocumento161 (m : Motivos161) : Bool := m.a || m.b || m.c || m.d || m.e || m.f || m.g || m.h || m.j

/-- Source: Lei 72/2013 [anexo] art. 161 n.º 3 (vigor 1900-01-01). In the cases a), c), g) and h) a guide is issued in place of the
document, valid for the term and under the conditions it states (alínea i) is revoked). -/
def guiaSubstituicaoComPrazo161n3 (m : Motivos161) : Bool := m.a || m.c || m.g || m.h

/-- Source: Lei 72/2013 [anexo] art. 161 n.º 4 (vigor 1900-01-01). In the cases b) and e) the guide issued is valid only for the route to
the vehicle's destination. -/
def guiaApenasPercursoDestino161n4 (m : Motivos161) : Bool := m.b || m.e

/-- Source: Lei 72/2013 [anexo] art. 161 n.º 5 (vigor 1900-01-01). When the identification document was seized, a substitute guide must
also be issued, valid for the routes needed for the repairs that regularize the vehicle and for presenting it at inspection. -/
def guiaReparacoesEInspecao161n5 (documentoApreendido precisaReparacoesParaRegularizar : Bool) : Bool :=
  documentoApreendido && precisaReparacoesParaRegularizar

/-- Source: Lei 72/2013 [anexo] art. 161 n.º 6 (vigor 1900-01-01). In the cases f) and h), for easily repaired faults in lights, tyres or
the plate, a guide may be issued to present the repaired vehicle at a police post within eight days. -/
def podeGuiaOitoDias161n6 (m : Motivos161) (avariaFacilDeLuzesPneusOuChapa : Bool) : Bool :=
  (m.f || m.h) && avariaFacilDeLuzesPneusOuChapa

/-- Source: Lei 72/2013 [anexo] art. 161 n.º 6 (vigor 1900-01-01). If such a guide is issued, the coimas applicable are reduced to half in
both their minimum and maximum limits. -/
def coimaReduzida161n6 (c : Coima) : Coima := ⟨c.min / 2, c.max / 2⟩

/-- Halving keeps minimum at most maximum. -/
theorem coimaReduzida_ordem (c : Coima) (h : c.min ≤ c.max) : (coimaReduzida161n6 c).min ≤ (coimaReduzida161n6 c).max := by
  exact Int.ediv_le_ediv (by decide) h

/-- Source: Lei 72/2013 [anexo] art. 161 n.º 8 (vigor 1900-01-01). Driving a vehicle whose identification document was seized, unless a
guide under n.ºs 3 to 6 was issued: coima of 300 to 1500 €. -/
def coima161n8 (conduz documentoApreendido temGuiaValida : Bool) : Option Coima :=
  seViola (conduz && documentoApreendido && !temGuiaValida) (eur 300 1500)

/-- The reasons of 162 n.º 1 a) to j) and l) for seizing the vehicle. -/
structure Motivos162 where
  a : Bool  -- plate numbers that do not correspond or were not legally assigned
  b : Bool  -- no plates, or not registered (save as the law provides)
  c : Bool  -- plate numbers not valid for traffic in Portugal
  d : Bool  -- document seized, not replaced by a guide
  e : Bool  -- property registry or document title not regularized in time
  f : Bool  -- no civil liability insurance
  g : Bool  -- did not show up for the 116 n.º 2 inspection, unjustified
  h : Bool  -- travelling without the re-inspection after a failed inspection, in the time set
  i : Bool  -- seizure ordered under 147 n.º 3
  j : Bool  -- seizure ordered under 114 n.º 6 or 115 n.º 3
  l : Bool  -- seizure ordered under 174 n.ºs 5 and 6

/-- Source: Lei 72/2013 [anexo] art. 162 n.º 1 (vigor 1900-01-01). The vehicle must be seized when any reason a) to j) or l) holds. -/
def deveApreenderVeiculo162 (m : Motivos162) : Bool :=
  m.a || m.b || m.c || m.d || m.e || m.f || m.g || m.h || m.i || m.j || m.l

/-- Source: Lei 72/2013 [anexo] art. 162 n.º 2 (vigor 1900-01-01). The seized vehicle may not stay seized for more than 90 days because of
the negligence of the holder of the identification document in regularizing its situation, under pain of forfeiture to the State. -/
def perdidoAFavorDoEstado162n2 (diasApreendido : Nat) (negligenciaDoTitular : Bool) : Bool :=
  decide (90 < diasApreendido) && negligenciaDoTitular

/-- Source: Lei 72/2013 [anexo] art. 162 n.º 4 (vigor 1900-01-01). In cases a) and b), if criminal proceedings were opened, the vehicle is
placed at the disposal of the competent judicial authority. -/
def aDisposicaoDaAutoridadeJudicial162n4 (m : Motivos162) (procedimentoCriminalInstaurado : Bool) : Bool :=
  (m.a || m.b) && procedimentoCriminalInstaurado

/-- Source: Lei 72/2013 [anexo] art. 162 n.º 5 (vigor 1900-01-01). In the cases c) to j) the holder of the identification document may be
appointed depositary of the vehicle. -/
def podeSerFielDepositario162n5 (m : Motivos162) : Bool := m.c || m.d || m.e || m.f || m.g || m.h || m.i || m.j

/-- Source: Lei 72/2013 [anexo] art. 162 n.ºs 6, 7 (vigor 1900-01-01). After an accident, seizure for lack of insurance (alínea f) lasts until
the indemnities derived from it are satisfied (by anyone, including the Fundo de Garantia Automóvel) or, if the amount is not yet
determined, until a deposit at least equal to the minimum value of the compulsory insurance is given; always without prejudice to
proof that insurance was taken out. -/
def mantemApreensao162n6 (apreendidoPorFaltaDeSeguro houveAcidente indemnizacoesSatisfeitas fgaSatisfez montanteIndeterminado : Bool)
    (caucao valorMinimoSeguroObrigatorio : Cents) (provouSeguro : Bool) : Bool :=
  apreendidoPorFaltaDeSeguro && houveAcidente
    && (!(indemnizacoesSatisfeitas || fgaSatisfez || (montanteIndeterminado && decide (valorMinimoSeguroObrigatorio ≤ caucao)))
        || !provouSeguro)

theorem deposito_igual_ao_minimo :
    mantemApreensao162n6 true true false false true 500000 500000 true = false
    ∧ mantemApreensao162n6 true true false false true 499999 500000 true = true
    ∧ mantemApreensao162n6 true true false false false 500000 500000 true = true := by
  decide

theorem noventa_dias_limiar :
    perdidoAFavorDoEstado162n2 90 true = false ∧ perdidoAFavorDoEstado162n2 91 true = true
    ∧ perdidoAFavorDoEstado162n2 200 false = false := by
  decide

/-! ## Arts. 163 and 164 — parking, blocking, removal -/

/-- The facts about one parking situation (163 n.º 1). Durations are in hours; 30 days is 720 hours. -/
structure Estacionamento163 where
  /-- a): in a place of the public road, a park or a zone free of any fee. -/
  semTaxa : Bool
  horasInterruptas : Nat
  /-- b): in a park, the number of days of use whose fee was not paid. -/
  emParque : Bool
  diasDeTaxaPorPagar : Nat
  /-- c): in a zone with a payment condition: the fee was not paid, and hours beyond the paid period. -/
  zonaPaga : Bool
  taxaPaga : Bool
  horasAlemDoPago : Nat
  /-- d): in a limited-time place: hours beyond the permitted time. -/
  localLimitado : Bool
  horasAlemDoPermitido : Nat
  /-- e): agricultural vehicle, industrial machine, unhitched trailer or semi-trailer, or advertising vehicle; whether in a park
  intended for it; hours in the same place. -/
  veiculoDeAlineaE : Bool
  emParqueDestinado : Bool
  horasNoMesmoLocal : Nat
  /-- f): obvious signs of abandonment, destruction or inability to move safely by its own means; hours. -/
  sinaisDeAbandono : Bool
  horasComSinais : Nat
  /-- g): displaying information to sell it, in a park. -/
  anunciaVendaEmParque : Bool
  /-- h): no plate, or a plate that does not allow reading the number. -/
  semMatriculaLegivel : Bool

/-- Source: Lei 72/2013 [anexo] art. 163 n.º 1 (vigor 1900-01-01). Improper or abusive parking: a) 30 uninterrupted days (at least 720 h)
in a fee-free place; b) in a park, the fee for five days unpaid; c) in a fee-paying zone, the fee unpaid, or two hours (at least) beyond
the paid period; d) more than two hours beyond the permitted time in a limited place; e) agricultural vehicles, machines, unhitched
trailers and advertising vehicles more than 72 hours in the same place, or more than 30 days in a park meant for them; f) more than 48
hours with signs of abandonment; g) a vehicle displaying a sale notice in a park; h) no plate or an unreadable one. -/
def estacionamentoAbusivo163 (e : Estacionamento163) : Bool :=
  (e.semTaxa && decide (720 ≤ e.horasInterruptas))
  || (e.emParque && decide (5 ≤ e.diasDeTaxaPorPagar))
  || (e.zonaPaga && (!e.taxaPaga || decide (2 ≤ e.horasAlemDoPago)))
  || (e.localLimitado && decide (2 < e.horasAlemDoPermitido))
  || (e.veiculoDeAlineaE && decide ((if e.emParqueDestinado then 720 else 72) < e.horasNoMesmoLocal))
  || (e.sinaisDeAbandono && decide (48 < e.horasComSinais))
  || e.anunciaVendaEmParque
  || e.semMatriculaLegivel

/-- Source: Lei 72/2013 [anexo] art. 163 n.º 2 (vigor 1900-01-01). The periods of n.º 1 a) and e) are not interrupted if the vehicles are
only moved from one parking place to another, or stay in the same park or zone. `estadias` lists the hours of each consecutive stay;
if every move was of that kind they add up, otherwise only the last stay counts. -/
def horasContadas163n2 (estadias : List Nat) (soDeslocadosNoMesmoParqueOuZona : Bool) : Nat :=
  if soDeslocadosNoMesmoParqueOuZona then estadias.sum else estadias.getLastD 0

/-- Alínea c) bites at two hours beyond the paid period and alínea d) only after more than two hours beyond the permitted one: the same
duration of two hours is abusive in a paid zone and not abusive in a limited-time place. -/
theorem limiar_duas_horas :
    let base : Estacionamento163 := ⟨false, 0, false, 0, false, true, 0, false, 0, false, false, 0, false, 0, false, false⟩
    estacionamentoAbusivo163 { base with zonaPaga := true, horasAlemDoPago := 2 } = true
    ∧ estacionamentoAbusivo163 { base with localLimitado := true, horasAlemDoPermitido := 2 } = false
    ∧ estacionamentoAbusivo163 { base with localLimitado := true, horasAlemDoPermitido := 3 } = true := by
  decide

/-- Source: Lei 72/2013 [anexo] art. 164 n.º 2 (vigor 1900-01-01). The cases of parking or stopping that are evident danger or serious
disturbance of traffic, alíneas a) to n) (there is no alínea k). -/
inductive Perigo164
  | viaReservadaTransportesPublicos | paragemTransporteColetivo | passagemPeoesOuVelocipedes | passeioOuZonaUtilizadoresVulneraveis
  | faixaSemSerJuntoBermaOuPasseio | acessoAPropriedades | lugarReservadoCategoriaOuDeficientes | cargaDescargaOuPassageiros
  | impedindoTransito | segundaFila | impedeAcessoOuSaidaOutrosVeiculos | noiteFaixaForaDeLocalidade | faixaAutoestrada
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 164 n.º 2 (vigor 1900-01-01). Each listed case is deemed evident danger or serious disturbance; the
case of night parking on the roadway outside a locality does not count when the stop is a duly signalled breakdown. -/
def constituiPerigo164n2 (s : Perigo164) (imobilizacaoPorAvariaSinalizada : Bool) : Bool :=
  match s with
  | .noiteFaixaForaDeLocalidade => !imobilizacaoPorAvariaSinalizada
  | _ => true

/-- Facts for n.º 1: the 163 abusive parking, the motorway berm, the evident danger or serious disturbance (the listed cases of n.º 2,
and any other the authority judges to be so), and places that justify removal for safety, public order, emergency or rescue. -/
structure Remocao164 where
  estacionamentoAbusivo : Bool
  bermaDeAutoestradaOuEquiparada : Bool
  casosDoN2 : List Perigo164
  imobilizacaoPorAvariaSinalizada : Bool
  outroPerigoOuPerturbacaoEvidente : Bool
  localQueJustificaRemocao : Bool

/-- Evident danger or serious disturbance (alínea c)): a case of n.º 2 or another one found by the authority. -/
def perigoEvidente164 (r : Remocao164) : Bool :=
  r.outroPerigoOuPerturbacaoEvidente || r.casosDoN2.any (constituiPerigo164n2 · r.imobilizacaoPorAvariaSinalizada)

/-- Source: Lei 72/2013 [anexo] art. 164 n.º 1 (vigor 1900-01-01). A vehicle may be removed when it is: a) improperly or abusively
parked under art. 163; b) parked or stopped on the berm of a motorway or equivalent road; c) parked or stopped so as to be an evident danger
or serious disturbance; d) in places that justify removal for safety, public order, emergency or rescue reasons. -/
def podeRemover164n1 (r : Remocao164) : Bool :=
  r.estacionamentoAbusivo || r.bermaDeAutoestradaOuEquiparada || perigoEvidente164 r || r.localQueJustificaRemocao

/-- Source: Lei 72/2013 [anexo] art. 164 n.º 3 (vigor 1900-01-01). In the situations a), b) and c) of n.º 1 the enforcement authorities may
block the vehicle with a suitable device until it can be removed. -/
def podeBloquear164n3 (r : Remocao164) : Bool := r.estacionamentoAbusivo || r.bermaDeAutoestradaOuEquiparada || perigoEvidente164 r

/-- Source: Lei 72/2013 [anexo] art. 164 n.º 4 (vigor 1900-01-01). In situation c), if immediate removal is not possible, the authorities
must also move the vehicle provisionally to another place, to be blocked there until removal. -/
def deveDeslocarProvisoriamente164n4 (r : Remocao164) (remocaoImediataImpossivel : Bool) : Bool :=
  perigoEvidente164 r && remocaoImediataImpossivel

/-- Source: Lei 72/2013 [anexo] art. 164 n.º 5 (vigor 1900-01-01). Only the competent authorities may unblock the vehicle; anyone else who
does is sanctioned with a coima of 300 to 1500 €. -/
def coima164n5 (desbloqueouPessoaNaoAutoridade : Bool) : Option Coima := seViola desbloqueouPessoaNaoAutoridade (eur 300 1500)

/-- Who bears the removal costs (164 n.º 6). -/
inductive Pessoa164
  | titularDoDocumento | condutor
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 164 n.º 6 (vigor 1900-01-01). The holder of the identification document is liable for all the costs of
the removal, with a right of recourse against the driver; the pair is (who is liable towards the authority, against whom recourse lies). -/
def responsavelPelasDespesas164n6 : Pessoa164 × Pessoa164 := (.titularDoDocumento, .condutor)

/-- Source: Lei 72/2013 [anexo] art. 164 n.º 8 (vigor 1900-01-01). The fees are returned if there is no conviction. -/
def taxasDevolvidas164n8 (houveCondenacao : Bool) : Bool := !houveCondenacao


/-- Whatever allows blocking (n.º 3) allows removal (n.º 1): blocking is never available for a vehicle that could not be removed. -/
theorem bloqueio_implica_remocao (r : Remocao164) : podeBloquear164n3 r = true → podeRemover164n1 r = true := by
  simp only [podeBloquear164n3, podeRemover164n1]
  intro h
  simp_all

/-- Blocking is not allowed for place-based removals of alínea d) alone. -/
theorem alinea_d_so_remove (r : Remocao164) (h : r.estacionamentoAbusivo = false) (h2 : r.bermaDeAutoestradaOuEquiparada = false)
    (h3 : perigoEvidente164 r = false) (hd : r.localQueJustificaRemocao = true) :
    podeRemover164n1 r = true ∧ podeBloquear164n3 r = false := by
  simp [podeRemover164n1, podeBloquear164n3, h, h2, h3, hd]

end Law.Acts.Lei_72_2013.P005
