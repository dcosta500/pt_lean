import Law.Common

/-!
# Portaria 1532/2008 (fire-safety technical regulation), article 309 of the Regulation

## Formalized
* The article proper: the drainage duty for storage spaces of utilização-tipo XII (`obrigadoDrenagem`,
  `cumpreDrenagem`), with the conditions of Título VI, Capítulo X (artigos 186.º to 189.º) that it imports.
* The DB row of the article also carries the whole ANEXO I (definitions, artigos 1.º to 10.º) as first published in
  2008. Its decidable definitions are encoded below: building height, reference plane, covered parking, boxes,
  stations, inner courtyards, exits and dead ends, unidades de passagem (UP), protected evacuation routes, reference
  ceiling height, smoke vents, fire hoses, dry risers.

## ANEXO I: which text
ANEXO I also exists as separate rows (`anexo2` in the DB), some of them reworded with vigor 2020-08-01. What is encoded
here is the text printed in this row. The definitions of it that the separate row words differently in substance are
building height, height of the utilização-tipo and fire-load density; their docstrings say so.

## Units
Lengths and levels in cm, areas in dm² (50 m² = 5000), volumes and water in litres (100 m³ = 100000), angles in tenths
of a degree, slopes in milli-percent (`Law.Rate`).

## Readings
* Capítulo X speaks of "pisos enterrados". Whether its conditions also bind an article 309 system on a floor that is not
  buried is left as a parameter (`LeituraCapX`); `literal_piso_nao_enterrado` shows what is lost on the literal reading.
* Artigos 186.º n.º 3 and 188.º n.º 3 concern utilização-tipo II only and so do not apply to a type XII space.
* UP: "arredondada por defeito para o número inteiro mais próximo" mixes rounding down with rounding to nearest. It is
  read as rounding the number of UP down; `up_iff_largura` shows that this is the reading under which a width counts as
  N UP exactly when it reaches the metric width of N UP. `leituras_up_diferem` gives a width where nearest differs.
* Height: "o último piso coberto ... tal piso não entra" is applied once, to the topmost covered floor.

## Findings
None.

## Left out
* The table classing buildings by height ("ver documento original") is missing from the DB text.
* Definitions that only describe a thing or a document with no decidable condition beyond the words themselves (most of
  artigos 2.º, 3.º, 6.º, 7.º, 9.º and 10.º, and the corresponding items of 1.º, 4.º, 5.º and 8.º).
-/

namespace Law.Acts.Portaria_1532_2008.P008

/-! ## Article 309: drainage in type XII storage -/

/-- What a stored product can do once water used to fight a fire reaches it. Each is a matter of fact or expertise. -/
structure Produto where
  /-- harm to health through contact with the water -/
  contactoSaude : Bool
  /-- harm to the environment through contact with the water -/
  contactoAmbiente : Bool
  /-- harm to health when carried away by the water -/
  arrastadoSaude : Bool
  /-- harm to the environment when carried away by the water -/
  arrastadoAmbiente : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Product that "por contacto com a água utilizada no
combate a incêndios ou por ela arrastados, possam causar danos à saúde ou ao ambiente". -/
def Produto.perigoso (p : Produto) : Bool :=
  p.contactoSaude || p.contactoAmbiente || p.arrastadoSaude || p.arrastadoAmbiente

/-- A space of a building or enclosure. -/
structure Espaco where
  /-- the space is "afecto à utilização-tipo XII" (industrial, workshops, warehouses) -/
  utilizacaoXII : Bool
  /-- it is on a buried floor -/
  pisoEnterrado : Bool
  /-- products stored there -/
  armazenados : List Produto

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). A drainage system must be installed in a type XII
space where at least one such product is stored. -/
def obrigadoDrenagem (e : Espaco) : Bool := e.utilizacaoXII && e.armazenados.any Produto.perigoso

/-- A drainage system, described by the facts that the article and Título VI, Capítulo X look at. -/
structure Sistema where
  /-- "adequado aos riscos em questão": judgment -/
  adequadoAosRiscos : Bool
  /-- network of channels leading to floor drains connected to the building's waste-water collectors (186.º n.º 1) -/
  caleirasERalosLigados : Bool
  /-- flow, in l/min, that the system can drain -/
  caudalEscoado : Nat
  /-- the floor has ramps or stairs linking it to another buried floor -/
  temRampasOuEscadas : Bool
  /-- those ramps and stairs are raised at the transition, sloping away from the access (187.º) -/
  sobrelevadasSentidoOposto : Bool
  /-- slope at the transition -/
  decliveTransicao : Rate
  /-- water is led to retention pits for flammable liquids linked to inspection chambers, and these to the public
  waste-water collector (188.º n.º 1) -/
  fossasLigadas : Bool
  /-- capacity of the pits, in litres -/
  capacidadeFossas : Nat
  /-- sludge and flammable liquids removed as often as needed and properly treated (189.º): judgment -/
  limpezaETratamento : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Imported condition (artigo 186.º n.º 2): minimum flow
in l/min = output of the automatic extinguishing networks or water curtains, if any, plus 500 l/min for manual means. -/
def caudalMinimo (redesAutomaticasECortinas : Nat) : Nat := redesAutomaticasECortinas + 500

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Imported condition (artigo 188.º n.º 2): the pits must
hold, in litres, one hour of the minimum flow. -/
def capacidadeMinimaFossas (redesAutomaticasECortinas : Nat) : Nat := caudalMinimo redesAutomaticasECortinas * 60

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). "respeitando as condições do capítulo X do título VI":
artigos 186.º n.os 1 and 2, 187.º (slope of at least 2 %), 188.º n.os 1 and 2, and 189.º. -/
def condicoesCapX (redes : Nat) (s : Sistema) : Bool :=
  s.caleirasERalosLigados && decide (caudalMinimo redes ≤ s.caudalEscoado)
  && (!s.temRampasOuEscadas || (s.sobrelevadasSentidoOposto && decide (2000 ≤ s.decliveTransicao)))
  && s.fossasLigadas && decide (capacidadeMinimaFossas redes ≤ s.capacidadeFossas) && s.limpezaETratamento

/-- Do the conditions of Capítulo X, worded for "pisos enterrados", bind an article 309 system on any floor? -/
inductive LeituraCapX where
  /-- they apply by their own terms: only on buried floors -/
  | literal
  /-- article 309 extends them to every system it requires -/
  | extensiva
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Compliance: where the duty exists, a system is installed
(`some s`), it is adequate to the risks, and it respects the conditions of Capítulo X that apply to it. -/
def cumpreDrenagem (l : LeituraCapX) (e : Espaco) (redes : Nat) (sistema : Option Sistema) : Bool :=
  !obrigadoDrenagem e ||
    match sistema with
    | none => false
    | some s => s.adequadoAosRiscos && (!(e.pisoEnterrado || l == .extensiva) || condicoesCapX redes s)

/-- The extensive reading is the stricter one. -/
theorem extensiva_implica_literal (e : Espaco) (redes : Nat) (s : Option Sistema)
    (h : cumpreDrenagem .extensiva e redes s = true) : cumpreDrenagem .literal e redes s = true := by
  cases s <;> simp_all [cumpreDrenagem]
  rcases h with h | h <;> simp [h]

/-- On the literal reading, a warehouse that is not on a buried floor meets the article with any system judged adequate:
no flow, slope or retention figure applies. -/
theorem literal_piso_nao_enterrado (e : Espaco) (redes : Nat) (s : Sistema)
    (ho : obrigadoDrenagem e = true) (hp : e.pisoEnterrado = false) :
    cumpreDrenagem .literal e redes (some s) = s.adequadoAosRiscos := by
  simp [cumpreDrenagem, ho, hp]

/-- On a buried floor every compliant system retains at least 30 m³ (one hour of 500 l/min), even with no automatic
extinguishing at all. -/
theorem retencao_minima_30m3 (l : LeituraCapX) (e : Espaco) (redes : Nat) (s : Sistema)
    (ho : obrigadoDrenagem e = true) (hp : e.pisoEnterrado = true)
    (h : cumpreDrenagem l e redes (some s) = true) : 30000 ≤ s.capacidadeFossas := by
  simp [cumpreDrenagem, ho, hp, condicoesCapX, capacidadeMinimaFossas, caudalMinimo] at h
  omega

/-! ## ANEXO I, artigo 1.º: height and reference plane -/

/-- A floor of a building. Lists of floors below go from the top floor down. -/
structure Piso where
  /-- level of the floor, cm -/
  cota : Int
  /-- "susceptível de ocupação" -/
  ocupavel : Bool
  coberto : Bool
  /-- used only for installations and equipment that need people only for maintenance and repair -/
  soInstalacoes : Bool
  /-- used for storage rooms that involve only occasional visits -/
  soArrecadacoes : Bool
  /-- occupied by duplex dwellings -/
  duplex : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 1: the last covered floor does
not count when used only for installations needing maintenance visits, or for storage with only occasional visits. -/
def semUltimoPisoExcluido : List Piso → List Piso
  | [] => []
  | p :: ps =>
    if p.coberto then (if p.soInstalacoes || p.soArrecadacoes then ps else p :: ps)
    else p :: semUltimoPisoExcluido ps

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 1: "piso mais desfavorável" of the
floors listed top down. If the two last floors are duplex dwellings whose longest evacuation path is under 10 m, the lower
one may be taken instead (`opta`: "poderá considerar-se"). Separate Anexo I row (vigor 2020-08-01): no 10 m condition. -/
def pisoMaisDesfavoravel (opta : Bool) (percursoDuplex : Nat) (pisos : List Piso) : Option Piso :=
  match (semUltimoPisoExcluido pisos).filter (·.ocupavel) with
  | [] => none
  | [p] => some p
  | p :: q :: _ => if opta && p.duplex && q.duplex && decide (percursoDuplex < 1000) then some q else some p

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 1: height of a building (or of one
of its bodies), the difference in level between the most unfavourable occupiable floor and the reference plane. -/
def alturaEdificio (opta : Bool) (percursoDuplex : Nat) (planoReferencia : Int) (pisos : List Piso) : Option Int :=
  (pisoMaisDesfavoravel opta percursoDuplex pisos).map (·.cota - planoReferencia)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 1: height whose provisions apply to
a body of a building with bodies of different heights: the tallest body's, unless this body is independent of the rest. -/
def alturaAplicavelAoCorpo (altura : Int) (independente : Bool) (outrosCorpos : List Int) : Int :=
  if independente then altura else outrosCorpos.foldl max altura

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 2: height of a utilização-tipo, from
the reference plane to the last floor above ground that it can occupy. `pisos` are (level, above ground, occupiable by this
use), in any order. The separate Anexo I row (vigor 2020-08-01) adds exclusions and the duplex option here too. -/
def alturaUtilizacaoTipo (planoReferencia : Int) (pisos : List (Int × Bool × Bool)) : Option Int :=
  match pisos.filter (fun p => p.2.1 && p.2.2) with
  | [] => none
  | p :: ps => some ((ps.map (·.1)).foldl max p.1 - planoReferencia)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 51: with two reference planes (main
and rear), the lower one is used for floors wholly or partly buried and the higher one for the others. -/
def planoDeReferencia (principal tardoz : Int) (pisoTotalOuParcialmenteEnterrado : Bool) : Int :=
  if pisoTotalOuParcialmenteEnterrado then min principal tardoz else max principal tardoz

/-- The two-plane rule never makes a building look taller, nor a buried floor deeper, than either plane alone would. -/
theorem plano_mais_favoravel (principal tardoz cota : Int) :
    (cota - planoDeReferencia principal tardoz false ≤ cota - principal ∧
      cota - planoDeReferencia principal tardoz false ≤ cota - tardoz) ∧
    (planoDeReferencia principal tardoz true - cota ≤ principal - cota ∧
      planoDeReferencia principal tardoz true - cota ≤ tardoz - cota) := by
  simp [planoDeReferencia]; omega

/-- Cliff at 10 m: with two top duplex floors, a path of 9.99 m lets the height drop by a whole storey, 10 m does not. -/
theorem duplex_dez_metros (p q : Piso) (ps : List Piso) (r : Int) (d : Nat)
    (hp : p.ocupavel = true ∧ p.coberto = true ∧ p.soInstalacoes = false ∧ p.soArrecadacoes = false ∧ p.duplex = true)
    (hq : q.ocupavel = true ∧ q.duplex = true) :
    alturaEdificio true d r (p :: q :: ps) = some (if d < 1000 then q.cota - r else p.cota - r) := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := hp
  obtain ⟨h6, h7⟩ := hq
  by_cases h : d < 1000 <;>
    simp [alturaEdificio, pisoMaisDesfavoravel, semUltimoPisoExcluido, h1, h2, h3, h4, h5, h6, h7, h]

/-! ## ANEXO I, artigo 1.º: areas, fire load, occupancy -/

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 5: "área de implantação" is the
largest gross floor area of the building. -/
def areaImplantacao (areasBrutas : List Nat) : Nat := areasBrutas.foldl max 0

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 6: useful area of a floor or unit: sum
of the useful areas of its inner compartments, leaving out (`true`) vestibules, inner circulation, common stairs and ramps,
toilets, wardrobes, storage, wall cupboards and compartments of similar function. Areas are measured on the inner perimeter,
less wall recesses up to 30 cm, inner walls, partitions and ducts. -/
def areaUtil (compartimentos : List (Nat × Bool)) : Nat :=
  ((compartimentos.filter (fun c => !c.2)).map (·.1)).sum

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 14: fire-load density as the pair
(fire load, divisor): per unit of useful area or, for storage, per unit of volume. The separate Anexo I row (vigor
2020-08-01) keeps only the useful area. -/
def densidadeCargaIncendio (armazenamento : Bool) (carga areaUtil volume : Nat) : Nat × Nat :=
  (carga, if armazenamento then volume else areaUtil)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 20: "efectivo de público" is the maximum
number of simultaneous occupants without staff and others assigned to the operation. `none` if it does not receive public. -/
def efectivoPublico (recebePublico : Bool) (efectivo afectosAoFuncionamento : Nat) : Option Nat :=
  if recebePublico then some (efectivo - afectosAoFuncionamento) else none

/-! ## ANEXO I, artigo 1.º: storage rooms, parking, condominium room -/

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 7: "arrecadação de condóminos": confined
and ventilated, under 100 m³, only for the storage of one unit. -/
def arrecadacaoDeCondominos (confinado ventilado soArrumosDeUmaFraccao : Bool) (volume : Nat) : Bool :=
  confinado && ventilado && soArrumosDeUmaFraccao && decide (volume < 100000)

/-- The kinds of covered space for parking cars distinguished by area. -/
inductive EstacionamentoCoberto where
  | individual
  | colectivo
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.os 26 and 27: a covered space for car
parking is "individual" up to and including 50 m² and "colectivo" above. -/
def estacionamentoCoberto (area : Nat) : EstacionamentoCoberto :=
  if area ≤ 5000 then .individual else .colectivo

/-- Facts about a bay inside a covered car park. -/
structure Compartimento where
  emParqueCoberto : Bool
  /-- only for one or two vehicles or their trailers -/
  soUmOuDoisVeiculos : Bool
  area : Nat
  /-- walls as high as the floor and without openings -/
  paredesAlturaPisoSemAberturas : Bool
  acessoDirecto : Bool
  /-- the direct access has a door -/
  acessoFechado : Bool
  /-- a fire inside can be fought with ease without opening that door -/
  combateSemAbrir : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 9: "box", a bay of at most 50 m²; its
direct access may be closed only if a fire inside can easily be fought without opening it. -/
def ehBox (c : Compartimento) : Bool :=
  c.emParqueCoberto && c.soUmOuDoisVeiculos && decide (c.area ≤ 5000) && c.paredesAlturaPisoSemAberturas
  && c.acessoDirecto && (!c.acessoFechado || c.combateSemAbrir)

/-- A car park. -/
structure Parque where
  /-- enclosed by an envelope with a roof (artigo 1.º n.º 41) -/
  coberto : Bool
  temBoxes : Bool
  /-- for each fire compartment used for parking: (permanent openings in outer walls, area of those walls) -/
  compartimentos : List (Nat × Nat)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 40: covered car park that is "aberto": no
boxes, and in every parking fire compartment permanent openings above 25 % of the area of the outer walls. -/
def parqueAberto (p : Parque) : Bool :=
  p.coberto && !p.temBoxes && p.compartimentos.all (fun c => decide (c.2 < 4 * c.1))

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 43: "fechado" is every covered car park
that does not meet the condition to be "aberto". -/
def parqueFechado (p : Parque) : Bool := p.coberto && !parqueAberto p

/-- A single box, or a single compartment at exactly 25 % or less, makes the whole covered car park "fechado". -/
theorem um_compartimento_fecha_o_parque (p : Parque) (hc : p.coberto = true)
    (h : p.temBoxes = true ∨ ∃ c ∈ p.compartimentos, 4 * c.1 ≤ c.2) : parqueFechado p = true := by
  rcases h with h | ⟨c, hm, hle⟩
  · simp [parqueFechado, parqueAberto, hc, h]
  · simp only [parqueFechado, parqueAberto, hc, Bool.true_and, Bool.not_eq_true', Bool.and_eq_false_iff]
    right
    simp only [List.all_eq_false]
    exact ⟨c, hm, by simp; omega⟩

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 42: car park "com pisos desnivelados":
each floor on two or more communicating levels whose difference does not exceed half the floor-to-floor height. Each floor
is (number of levels, levels communicate, largest difference, floor-to-floor height). -/
def parquePisosDesnivelados (pisos : List (Nat × Bool × Nat × Nat)) : Bool :=
  pisos.all (fun p => decide (2 ≤ p.1) && p.2.1 && decide (2 * p.2.2.1 ≤ p.2.2.2))

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 62: "silo para estacionamento": a building
used only as a car park; other spaces (listed: is it necessary to the operation of the silo?) only if necessary to it, such
as technical rooms or rooms for the security and control of vehicles. -/
def siloParaEstacionamento (destinadoSoAParque : Bool) (outrosEspacosNecessarios : List Bool) : Bool :=
  destinadoSoAParque && outrosEspacosNecessarios.all id

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 58: the "sala de condomínio", reserved for
meetings of the owners, may be used sporadically for parties if no food is prepared there and its occupancy is at most 200. -/
def salaCondominioPodeTerFestas (usoEsporadico confeccaoDeComida : Bool) (efectivo : Nat) : Bool :=
  usoEsporadico && !confeccaoDeComida && decide (efectivo ≤ 200)

/-! ## ANEXO I, artigo 1.º: stations -/

/-- A station, or one of its spaces, seen through the three conditions for being underground. -/
structure ZonaGare where
  abaixoPlanoReferencia : Bool
  /-- each longitudinal façade: (surface in contact with open air, total surface) -/
  fachadasLongitudinais : List (Nat × Nat)
  totalmenteCoberta : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 33: "gare subterrânea", all at once: a) below
the reference plane; b) less than half of each longitudinal façade in contact with open air; c) wholly covered. -/
def gareSubterranea (g : ZonaGare) : Bool :=
  g.abaixoPlanoReferencia && g.fachadasLongitudinais.all (fun f => decide (2 * f.1 < f.2)) && g.totalmenteCoberta

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 31: "gare de superfície": none of its spaces
meets the conditions of an underground station. -/
def gareDeSuperficie (espacos : List ZonaGare) : Bool := espacos.all (fun e => !gareSubterranea e)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 32: "gare mista": only some of its spaces meet
the conditions of an underground station. -/
def gareMista (espacos : List ZonaGare) : Bool :=
  espacos.any gareSubterranea && !espacos.all gareSubterranea

/-! ## ANEXO I, artigo 1.º: inner courtyards -/

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 46: "pátio interior": a roughly box-shaped
void whose smallest horizontal dimension is less than its height, the height running from the access hall of the void to
the floor of the last used storey facing it. -/
def patioInterior (aproxParalelepipedico : Bool) (menorDimensao : Nat) (cotaAtrio cotaUltimoPiso : Int) : Bool :=
  aproxParalelepipedico && decide ((menorDimensao : Int) < cotaUltimoPiso - cotaAtrio)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 46: the courtyard is "aberto" when one or more
storeys are permanently open onto the central void. -/
def patioAberto (pisosAbertosEmPermanencia : Nat) : Bool := decide (1 ≤ pisosAbertosEmPermanencia)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 46: it is "fechado" when its inner façades (listed:
fully protected by construction elements, whether at the face of the void or set back?) are all fully protected. -/
def patioFechado (fachadasProtegidas : List Bool) : Bool := fachadasProtegidas.all id

/-- What the smallest dimension of a courtyard is measured between. -/
inductive Extremos where
  /-- tops of the gallery slabs -/
  | toposDasLajes
  /-- vertical façade elements -/
  | elementosVerticais
  /-- slab tops on one side, vertical elements on the other -/
  | toposEElementosVerticais
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 1.º n.º 46 a) to c): between which elements the smallest
dimension is measured, given whether each of the two facing sides is open. Item b) speaks only of covered closed courtyards,
so a closed one in the open air gets no rule (`none`). -/
def extremosMenorDimensao (coberto ladoAberto1 ladoAberto2 : Bool) : Option Extremos :=
  match ladoAberto1, ladoAberto2 with
  | true, true => some .toposDasLajes
  | false, false => if coberto then some .elementosVerticais else none
  | _, _ => some .toposEElementosVerticais

/-! ## ANEXO I, artigo 4.º: exits, dead ends, evacuation distance -/

/-- Angle in plan between two directions given in tenths of a degree (0 to 3599). -/
def divergencia (a b : Nat) : Nat :=
  let d := if a ≤ b then b - a else a - b
  min d (3600 - d)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 4.º n.º 11: two exits are distinct seen from a point if
the paths from it to each (allowing for fixed furniture and equipment or marked paths) diverge by more than 45º in plan. -/
def saidasDistintas (a b : Nat) : Bool := decide (450 < divergencia a b)

/-- An exit seen from a point: direction of the path to it and distance along it. The distance runs along the axis of the marked
paths when the Regulation requires them, else around the fixed equipment and furniture, else in a straight line. -/
structure SaidaVista where
  direccao : Nat
  distancia : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 4.º n.º 7: a point of a space is in "impasse" when it can be
evacuated only through a single exit (to the outside or to a protected route) or through exits that are not distinct. The
result is the dead-end distance, to that exit or to the nearest of them; `none` when there is no dead end (or no exit). -/
def impassePonto (saidas : List SaidaVista) : Option Nat :=
  match saidas with
  | [] => none
  | s :: ss =>
    if (s :: ss).any (fun a => (s :: ss).any (fun b => saidasDistintas a.direccao b.direccao)) then none
    else some ((ss.map (·.distancia)).foldl min s.distancia)

/-- "Not distinct" does not chain: three exits at 0º, 30º and 60º are pairwise non-distinct neighbours, but the outer two are
distinct, so the point is not in a dead end. Closing one of the outer exits creates the dead end. -/
theorem nao_distintas_nao_transitiva :
    saidasDistintas 0 300 = false ∧ saidasDistintas 300 600 = false ∧ saidasDistintas 0 600 = true ∧
    impassePonto [⟨0, 10⟩, ⟨300, 20⟩, ⟨600, 30⟩] = none ∧ impassePonto [⟨0, 10⟩, ⟨300, 20⟩] = some 10 := by
  decide

/-- Dead end on a horizontal evacuation route. -/
inductive ImpasseVia where
  | total (distancia : Nat)
  | parcial (distancia : Nat)
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 4.º n.º 8: from a point of a horizontal route evacuable in one
direction only, the dead end is partial if the route joins another with at least two escape alternatives, measured along the
axis of the stretch to the axis of that route (`entroncamento`); otherwise total, measured along the axis to the exit to a
protected vertical route, safety zone or refuge zone (`saida`). -/
def impasseVia (umSoSentido : Bool) (entroncamento : Option Nat) (saida : Nat) : Option ImpasseVia :=
  if !umSoSentido then none
  else match entroncamento with
    | some d => some (.parcial d)
    | none => some (.total saida)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 4.º n.º 4: "distância de evacuação": length along an evacuation
path until the first protected route, safety zone or refuge zone met (`none`: the path meets no such place). -/
def distanciaEvacuacao (viaProtegida zonaSeguranca zonaRefugio : Option Nat) : Option Nat :=
  match [viaProtegida, zonaSeguranca, zonaRefugio].filterMap id with
  | [] => none
  | d :: ds => some (ds.foldl min d)

/-! ## ANEXO I, artigo 4.º n.º 13: unidades de passagem -/

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 4.º n.º 13 a) to c): metric width, in cm, of N UP: 0.9 m for
one, 1.4 m for two, N × 0.6 m above two. -/
def larguraDeUP : Nat → Nat
  | 1 => 90
  | 2 => 140
  | n => 60 * n

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 4.º n.º 13: whole number of UP of a width in cm, "arredondada por
defeito". -/
def upDeLargura (w : Nat) : Nat :=
  if w < 90 then 0 else if w < 140 then 1 else if w < 180 then 2 else w / 60

/-- The other half of the phrase, "para o número inteiro mais próximo", taken alone: the UP count whose metric width is nearest
(below 1.8 m; the lower count on a tie). Only used to compare the readings. -/
def upMaisProximaAte180 (w : Nat) : Nat :=
  if w ≤ 45 then 0 else if w ≤ 115 then 1 else if w ≤ 160 then 2 else 3

/-- Rounding down is coherent with the table: a width counts as at least N UP exactly when it reaches the metric width of N UP. -/
theorem up_iff_largura (n w : Nat) : n ≤ upDeLargura w ↔ larguraDeUP n ≤ w := by
  unfold upDeLargura
  match n with
  | 0 => simp [larguraDeUP]
  | 1 => simp only [larguraDeUP]; split <;> (try split) <;> (try split) <;> omega
  | 2 => simp only [larguraDeUP]; split <;> (try split) <;> (try split) <;> omega
  | n + 3 => simp only [larguraDeUP]; split <;> (try split) <;> (try split) <;> omega

/-- The readings differ: an exit 1.2 m wide is 1 UP rounding down and 2 UP rounding to nearest. -/
theorem leituras_up_diferem : upDeLargura 120 = 1 ∧ upMaisProximaAte180 120 = 2 := by decide

/-- Extending N × 0.6 m down to one and two UP would over-count exactly the widths from 0.6 m to under 0.9 m and from 1.2 m to
under 1.4 m. -/
theorem formula_geral_difere (w : Nat) :
    upDeLargura w ≠ w / 60 ↔ (60 ≤ w ∧ w < 90) ∨ (120 ≤ w ∧ w < 140) := by
  unfold upDeLargura; split <;> (try split) <;> (try split) <;> omega

/-- Splitting a given total width between two openings never yields more UP than one opening of that width. -/
theorem dividir_largura_nao_ganha (a b : Nat) : upDeLargura a + upDeLargura b ≤ upDeLargura (a + b) := by
  unfold upDeLargura; repeat' split
  all_goals omega

/-- And it can lose one: two exits of 0.9 m make 2 UP, one of 1.8 m makes 3. -/
theorem dividir_largura_perde : upDeLargura 90 + upDeLargura 90 = 2 ∧ upDeLargura (90 + 90) = 3 := by decide

/-! ## ANEXO I, artigo 4.º n.º 17: what a protected evacuation route may contain -/

/-- Uses of an electrical installation that matter to the exception. -/
inductive UsoElectrico where
  | iluminacaoDaVia
  | deteccaoIncendios
  | comandoSistemasSeguranca
  | comunicacoesTensaoReduzida
  | outro
  deriving DecidableEq

/-- Elements that may be found in the route. -/
inductive Elemento where
  /-- duct for pipes, rubbish or any other purpose -/
  | ducto (protegido : Bool)
  | acessoADucto
  | canalizacaoGasCombustivelOuComburente
  | canalizacaoLiquidoCombustivel
  | instalacaoElectrica (uso : UsoElectrico)
  | canalizacaoAguaCombateIncendio
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 4.º n.º 17: in a protected route there can be no unprotected ducts,
no access to any duct, no pipes of combustible or oxidising gases or combustible liquids, and no electrical installations, save those
needed for its lighting, fire detection, control of safety systems or reduced-voltage communications; fire-fighting water pipes are
allowed. -/
def admitidoEmViaProtegida : Elemento → Bool
  | .ducto protegido => protegido
  | .acessoADucto => false
  | .canalizacaoGasCombustivelOuComburente => false
  | .canalizacaoLiquidoCombustivel => false
  | .instalacaoElectrica uso => uso != .outro
  | .canalizacaoAguaCombateIncendio => true

/-! ## ANEXO I, artigo 7.º: smoke control -/

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 7.º n.º 8: the false ceiling counts only if its openings total less
than 40 % of its area, or the space above it is filled to more than 50 % of its volume. -/
def tectoFalsoConta (aberturas areaTecto volumeOcupado volumeTotal : Nat) : Bool :=
  decide (100 * aberturas < 40 * areaTecto) || decide (volumeTotal < 2 * volumeOcupado)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 7.º n.º 8: twice the "pé-direito de referência" (the mean of the
largest and smallest ceiling heights), doubled to stay exact. `real` and `falso` are (largest, smallest) heights measured to the true
ceiling and to the false one, if any; `conta` is `tectoFalsoConta`. -/
def dobroPeDireitoReferencia (real : Nat × Nat) (falso : Option (Nat × Nat)) (conta : Bool) : Nat :=
  match falso, conta with
  | some f, true => f.1 + f.2
  | _, _ => real.1 + real.2

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 7.º n.º 1: useful area of a smoke vent: geometric area times a
construction factor found by tests and below one. The factor is in thousandths and the result in thousandths of the unit of area;
`none` if the factor is not below one. -/
def areaUtilExutor (areaGeometrica factorMilesimas : Nat) : Option Nat :=
  if factorMilesimas < 1000 then some (areaGeometrica * factorMilesimas) else none

/-! ## ANEXO I, artigo 8.º: hoses and dry risers -/

/-- Hose of an equipped hydrant. -/
inductive Mangueira where
  | flexivel
  /-- semi-rigid and rolled on a reel-type support -/
  | semiRigidaEmCarretel
  deriving DecidableEq

/-- Intervention in a fire: first by the occupants, second by fire brigade or specialised teams. -/
inductive Intervencao where
  | primeira
  | segunda
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 8.º n.os 5 and 6: the "tipo teatro" hydrant (flexible hose) follows
NP EN 671-2 and is a means of second intervention; the "carretel" (semi-rigid) follows NP EN 671-1 and is one of first intervention. The
result is (part of NP EN 671, intervention). -/
def bocaArmada : Mangueira → Nat × Intervencao
  | .flexivel => (2, .segunda)
  | .semiRigidaEmCarretel => (1, .primeira)

/-- A fixed dry network. Diameters of the storz couplings in mm. -/
structure RedeSeca where
  entradaBocas : Nat
  entradaStorz : Nat
  entradaExteriorAcessivelBombeiros : Bool
  /-- inner hydrants: (equipped with hose?, number of outlets, storz diameter) -/
  bocasInteriores : List (Bool × Nat × Nat)

/-- Source: Portaria 1532/2008 [anexo] art. 309 (vigor 1900-01-01). Anexo I, artigo 8.º n.º 15: a "rede seca" has a double feed inlet with 75 mm storz
couplings, outside and accessible to firefighters, and inner hydrants without hose, each with two outlets with 52 mm storz couplings. -/
def redeSecaConforme (r : RedeSeca) : Bool :=
  r.entradaBocas == 2 && r.entradaStorz == 75 && r.entradaExteriorAcessivelBombeiros
  && !r.bocasInteriores.isEmpty && r.bocasInteriores.all (fun b => !b.1 && b.2.1 == 2 && b.2.2 == 52)

end Law.Acts.Portaria_1532_2008.P008
