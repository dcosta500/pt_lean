import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Regime jurídico da segurança contra incêndios em edifícios (DL 220/2008): definições, utilizações-tipo,
# locais de risco, categorias, inspeções, autoproteção, sanções, transitório, entrada em vigor, peças desenhadas

## Articles formalized
art. 2 (definitions with a computable content: altura, área útil, carga de incêndio, efetivo de público, edifícios
independentes, plano de referência, categorias), 8 (utilizações-tipo, exclusive/mixed use, spaces absorbed by a host
utilização-tipo), 10 (classification of locais de risco A to F), 11 (restrictions on locais de risco), 13 (choice of
categoria de risco), 19 (inspeções: competence, periods, exceptions), 21 (autoprotection: deadline for the opinion),
26 (sanções acessórias), 28 (split of the coimas), 34 (transitional rule), 38 (entry into force),
anexo IV art. 3 (drawings of the SCIE project).

## Modelling choices and readings
* Lengths are integer centimetres, areas whole m², volumes m³, energy MJ, power kW. Facts the text leaves to judgment
  ("sempre que possível", "mais favorável", "riscos agravados") are named `Bool` inputs or ranks.
* art. 2 e) and h): the coefficients ("grau de perigosidade", "índice de ativação") are fixed by despacho of the
  ANEPC/ANPC (art. 12 n.ºs 4 and 5, outside this batch), so each item carries one combined coefficient in milli-units
  and the modified load is the sum of energy times coefficient (exact, no rounding).
* art. 2 d) and e): the modified fire load in MJ, which arts. 10 n.º 3 n) and 11 n.º 3 use, includes
  the linings. Letter d) leaves them out only «para efeitos de cálculo da densidade de carga de
  incêndio modificada», and names the linings «das paredes, pavimentos e tetos»: those of the
  partitions stay in (`cargaParaDensidadeModificada`).
* art. 2 j): the evacuation condition is read as one only for the parts of a building with a common
  structure. The text puts it in the second half of the sentence, after «bem como as partes de um
  mesmo edifício».
* art. 2 a) iii): "poderá considerar-se" is an option, modelled by the input `usaCotaEntrada`.
* art. 2 q): "plano mais favorável" is a rank given by the caller (lower is better for the firefighters).
* art. 8 n.º 3 a): "10 % da área bruta afeta à utilização-tipo" is tested as `100 * espaço ≤ pct * áreaAfeta`.
* art. 10: a place may satisfy several of the letters (A and B exclude each other, but e.g. C and D can coincide);
  each letter is a separate predicate. Letters D and E need an "estabelecimento". The lists of n.ºs 4 to 6 are
  "designadamente"/"nomeadamente", so they are not encoded; the n.º 3 list is encoded as sufficient conditions.
* art. 10 n.º 1 a) iii) / b) i): "mais de 90 % dos ocupantes não limitados" is tested as
  `100 * limitados < 10 * efetivo`, and holds when nobody is limited, even in a place without
  occupants.
* art. 10 n.º 1 d): the place is D because it is meant for people with limitations («destinado a
  receber»), not because one of the occupants has them: letter a) iii) admits up to 10 % of them in
  a local de risco A.
* art. 11 n.º 2 a): "a diferença de cotas pode corresponder à média ponderada das cotas das saídas" is read as: the
  6 m test of n.º 1 b) is made against the weighted mean level of the exits instead of against one exit.
  Under the other reading (amphitheatres are exempt from the 6 m) the test would simply be dropped.
* art. 13: the quadros of annex III are not in this batch, so the criteria of each category are the parameter `sat`.
  n.º 3 raises the maximum effective by 50 % (tested as `2 * efetivo ≤ 3 * limite`).
* art. 19 n.º 4: the statute gives a maximum period but not what starts it; the start is an input date.
* arts. 19 n.º 4 and 34 n.º 2 b): the end of a period in years, for an act in an administrative
  procedure, passes to the first day on which the service is open (`fimEmServicoAberto`). In 2010
  the rule was that of the CPA of 1991, DL 442/1991 [anexo] art. 72. By the Código Civil, art. 279
  e), alone, 1 January 2010 would pass only to Saturday, the 2nd. The other reading for art. 19 n.º
  4: the regular inspection is a periodic duty and not a step of a procedure, only the Código Civil
  applies, and an end on a Saturday does not pass.
* arts. 21 n.º 3 and 34 n.º 2 a): the 30 days are an advance notice, counted back in consecutive
  days. They do not pass.
* art. 28: shares are in whole percent; the amount is given in hundredths of a cent (`coima * pct`), so no rounding.
* art. 34 n.º 1: a request of 1 January 2009 follows this decree-law. The text sends to «a
  legislação vigente à data da sua apresentação», and on that day this decree-law was already in
  force (art. 38 n.º 1) and the old rules revoked (art. 36), whether or not «até à data da entrada
  em vigor» includes that day.
* art. 38 n.º 2: 180 days are counted nominally from 2009-01-01 (`Date.addDays`).

## Findings
None. The thresholds of art. 11 n.º 3 for liquids, modified load, electrical power and, in the
places of letter g), volume are above those of art. 10 n.º 3; that of gas is the same 70 kW as in
letter j) (`agravado_acima_de_C`). Two of those letters ask for more than the figure: n) for
«materiais facilmente inflamáveis», and j) for «Locais afetos a serviços técnicos». The percentages
of art. 28 add to 100 % in both branches (`art28_soma_cem`), art. 8 n.º 3 a) i) and ii) cover
exactly the types III to XII (`art8_3a_cobre_III_a_XII`), and A and B of art.
10 exclude each other (`A_B_exclusivos`).

## Left out
art. 2 letters b), f) (only the four levels are used), i), k), m), n), o), r), s), t) (descriptive); the encalços of
30 cm in the useful-area measure (c); art. 8 n.º 1 descriptions of each type (the list of examples is not decidable
from the type alone); art. 10 n.ºs 4 to 6 (lists of examples); art. 13 annex III quadros; art. 21 n.º 1 and
n.º 2 (content of the measures is in the technical regulation); art. 19 n.ºs 6, 7; art. 28 base amounts.
-/

namespace Law.Acts.DL_220_2008.P001

open Law.Prazos (addMonths calendario cpaEnd)
open Law (Date Cents)

/-! ## Common vocabulary -/

/-- Source: DL 220/2008 [decreto] art. 2 f) (vigor 2019-10-23). The four levels of categoria de risco. -/
inductive Categoria
  | c1 | c2 | c3 | c4
  deriving DecidableEq, Repr

/-- Ordinal of a category, 1 to 4. -/
def Categoria.n : Categoria → Nat
  | .c1 => 1 | .c2 => 2 | .c3 => 3 | .c4 => 4

/-- Source: DL 220/2008 [decreto] art. 8 n.º 1 (vigor 2015-11-23). The twelve utilizações-tipo. -/
inductive UT
  | I | II | III | IV | V | VI | VII | VIII | IX | X | XI | XII
  deriving DecidableEq, Repr

/-- Ordinal of a utilização-tipo, I = 1 … XII = 12. -/
def UT.n : UT → Nat
  | .I => 1 | .II => 2 | .III => 3 | .IV => 4 | .V => 5 | .VI => 6
  | .VII => 7 | .VIII => 8 | .IX => 9 | .X => 10 | .XI => 11 | .XII => 12

/-- The end `d` of a period, or the first day after it on which the service is open.
Source: DL 442/1991 [anexo] art. 72 (vigor 2015-04-07); DL 4/2015 [anexo] art. 87 f) (vigor
1900-01-01). -/
def fimEmServicoAberto (d : Date) : Date := Date.ofDays (cpaEnd calendario true d.toDays 0)

/-! ## Art. 2 — definitions -/

/-- A floor of a utilização-tipo, for the height of art. 2 a). `cota` is the level of its pavement in cm. -/
structure Piso where
  cota : Int
  /-- above ground and able to be occupied by the utilização-tipo -/
  acimaDoSolo : Bool
  /-- a) i): used only by installations needing people just for maintenance and repair -/
  soManutencao : Bool
  /-- a) ii): used for storage rooms with only occasional visits -/
  soArrecadacaoEpisodica : Bool

/-- A floor counts for the height unless it is excluded by a) i) or ii). -/
def Piso.conta (p : Piso) : Bool :=
  p.acimaDoSolo && !p.soManutencao && !p.soArrecadacaoEpisodica

/-- Source: DL 220/2008 [decreto] art. 2 a) (vigor 2019-10-23). Height of one body of a utilização-tipo, in cm: level
of the pavement of its last counting floor minus the reference plane (conditions i, ii). Condition iii): if the last two
floors are duplex risk spaces and the option is taken, the entrance level is used instead (`cotaEntrada`).
`none` when no floor counts. -/
def alturaCorpo (planoRef : Int) (pisos : List Piso) (duplexUltimosDois usaCotaEntrada : Bool) (cotaEntrada : Int) :
    Option Int :=
  let contam := pisos.filter Piso.conta
  match contam.map Piso.cota with
  | [] => none
  | c :: cs =>
    let topo := cs.foldl max c
    if duplexUltimosDois && usaCotaEntrada then some (cotaEntrada - planoRef) else some (topo - planoRef)

/-- A body of a utilização-tipo in a building: its height (cm) and whether it is independent of all
the others. The bodies that are not are taken as one connected group. -/
structure Corpo where
  altura : Int
  independente : Bool

/-- Source: DL 220/2008 [decreto] art. 2 a) iv) (vigor 2019-10-23). Height whose provisions apply to a body: that of the
tallest body among the connected ones; a body independent of the rest keeps its own height. -/
def alturaAplicavel (todos : List Corpo) (c : Corpo) : Int :=
  if c.independente then c.altura else
    (todos.filter fun x => !x.independente).foldl (fun m x => max m x.altura) c.altura

/-- An independent tower of 50 m does not raise two connected bodies of 9 and 12 m. -/
example :
    let corpos : List Corpo := [⟨5000, true⟩, ⟨900, false⟩, ⟨1200, false⟩]
    corpos.map (alturaAplicavel corpos) = [5000, 1200, 1200] := by decide

/-- Kinds of compartment for the useful area. -/
inductive Compartimento
  | vestibulo | circulacaoInterior | escadaRampaComum | instalacaoSanitaria | roupeiro | arrumo | armario
  | outroSimilar
  /-- any other interior compartment (it counts) -/
  | util

/-- A compartment with its interior area (m²). -/
structure Comp where
  tipo : Compartimento
  area : Nat

/-- Source: DL 220/2008 [decreto] art. 2 c) (vigor 2019-10-23). Useful area: the sum of the interior areas of the
compartments, excluding vestibules, interior circulation, common stairs and ramps, toilets, cloakrooms, storage,
wall cupboards and similar. -/
def areaUtil (cs : List Comp) : Nat :=
  (cs.filter fun c => match c.tipo with | .util => true | _ => false).foldl (fun s c => s + c.area) 0

/-- Something that burns in a space; `revestimento` is a lining of the walls, floors or
ceilings (not of the partitions, which letter d) does not exclude); `coef` is the combined
coefficient (grau de perigosidade, índice de ativação) in milli-units, 1000 = 1. -/
structure Combustivel where
  energia : Nat
  revestimento : Bool
  coef : Nat

/-- Source: DL 220/2008 [decreto] art. 2 d) (vigor 2019-10-23). Fire load (MJ): the energy of everything in the space,
linings included. -/
def cargaIncendio (xs : List Combustivel) : Nat := xs.foldl (fun s x => s + x.energia) 0

/-- Source: DL 220/2008 [decreto] art. 2 e) (vigor 2019-10-23). Modified fire load, in milli-MJ: the
fire load, linings included, with the coefficient of each item. -/
def cargaModificada (xs : List Combustivel) : Nat :=
  xs.foldl (fun s x => s + x.energia * x.coef) 0

/-- Source: DL 220/2008 [decreto] art. 2 d), h) (vigor 2019-10-23). The load, in milli-MJ, for the
modified fire load density: without the linings of the walls, floors and ceilings. -/
def cargaParaDensidadeModificada (xs : List Combustivel) : Nat :=
  cargaModificada (xs.filter fun x => !x.revestimento)

/-- Contents of 9 000 MJ and linings of 2 000 MJ: the modified load is 11 000 MJ, and the density
uses 9 000. -/
example :
    let xs : List Combustivel := [⟨9000, false, 1000⟩, ⟨2000, true, 1000⟩]
    cargaModificada xs = 11000 * 1000 ∧ cargaParaDensidadeModificada xs = 9000 * 1000 := by decide

/-- Source: DL 220/2008 [decreto] art. 2 g) (vigor 2019-10-23). Fire load density per m² of useful area is at most
`lim` MJ/m² (tested without division: `carga ≤ lim * area`). -/
def densidadeNaoExcede (carga area lim : Nat) : Bool := decide (carga ≤ lim * area)

/-- Source: DL 220/2008 [decreto] art. 2 l) (vigor 2019-10-23). Public occupancy: maximum simultaneous occupancy
excluding staff and other persons assigned to the operation. -/
def efetivoPublico (efetivoTotal pessoalAfeto : Nat) : Nat := efetivoTotal - pessoalAfeto

/-- Source: DL 220/2008 [decreto] art. 2 j) (vigor 2019-10-23). Independent buildings, or parts of
one building with a common structure: no interior communication (or only through a fire-lock
chamber) and the SCIE fire-resistance of the separating elements met. The parts with a common
structure must also not depend on each other for evacuation. -/
def edificiosIndependentes (estruturasIndependentes semComunicacaoOuSoCamaraCortaFogo cumpreResistenciaFogo
    nenhumaDependeParaEvacuacao : Bool) : Bool :=
  semComunicacaoOuSoCamaraCortaFogo && cumpreResistenciaFogo &&
    (estruturasIndependentes || nenhumaDependeParaEvacuacao)

/-- The evacuation condition only decides for the parts with a common structure. -/
theorem evacuacao_so_com_estrutura_comum (comunicacao resistencia evacuacao : Bool) :
    edificiosIndependentes true comunicacao resistencia evacuacao =
        (comunicacao && resistencia) ∧
      edificiosIndependentes false comunicacao resistencia evacuacao =
        (comunicacao && resistencia && evacuacao) := by
  simp [edificiosIndependentes]

/-- Source: DL 220/2008 [decreto] art. 2 q) (vigor 2019-10-23). Reference plane: among the candidate planes (level of
the pavement of the access for rescue vehicles, with a rank where lower is more favourable to firefighting
operations) the most favourable. `none` if there are none. -/
def planoReferencia (candidatos : List (Int × Nat)) : Option Int :=
  match candidatos with
  | [] => none
  | c :: cs => some (cs.foldl (fun m x => if x.2 < m.2 then x else m) c).1

/-! ## Art. 8 — utilizações-tipo -/

/-- Source: DL 220/2008 [decreto] art. 8 n.º 2 (vigor 2015-11-23). Exclusive use when a single utilização-tipo is
present; mixed use when several are. `true` for exclusive use. -/
def utilizacaoExclusiva (uts : List UT) : Bool :=
  match uts with
  | [] => false
  | u :: us => us.all (· == u)

/-- Source: DL 220/2008 [decreto] art. 8 n.º 3 a) i) and ii) (vigor 2015-11-23). Maximum percentage of the gross area of
the host utilização-tipo that an ancillary administrative/archive/storage space may have: 10 % for III to VII, IX and
XI, 20 % for VIII, X and XII. `none` for I and II, which are not covered. -/
def pctMaxApoio : UT → Option Nat
  | .III | .IV | .V | .VI | .VII | .IX | .XI => some 10
  | .VIII | .X | .XII => some 20
  | .I | .II => none

/-- Kinds of ancillary space of art. 8 n.º 3. -/
inductive Apoio
  /-- a) administrative, archive or storage space; `areaBruta` of the space and `areaAfeta` of the host use (m²);
  `acessivelAoPublico` is "normalmente acessíveis ao público" -/
  | administrativo (areaBruta areaAfeta : Nat) (acessivelAoPublico : Bool)
  /-- b) meeting, worship, training, sport/leisure or food-and-drink space; `efetivo` of the space, `aoArLivre` -/
  | reuniao (efetivo : Nat) (aoArLivre : Bool)
  /-- c) shop, workshop, library, exhibition or medical/first-aid post; gross area in m² -/
  | comercial (areaBruta : Nat)

/-- Source: DL 220/2008 [decreto] art. 8 n.º 3 a), b), c) (vigor 2015-11-23). Whether a space inside the utilização-tipo
`hospedeira` follows only the rules of that utilização-tipo. It must be managed under the responsibility of the entity
running the host (III to XII only) and meet the limit of its kind: a) not normally open to the public and gross area
within the percentage; b) occupancy at most 200 persons in buildings or 1000 outdoors; c) gross area at most 200 m². -/
def espacoIntegrado (hospedeira : UT) (geridoPelaEntidade : Bool) : Apoio → Bool
  | .administrativo bruta afeta publico =>
    geridoPelaEntidade && !publico &&
      (match pctMaxApoio hospedeira with | some p => decide (100 * bruta ≤ p * afeta) | none => false)
  | .reuniao ef arLivre =>
    geridoPelaEntidade && (pctMaxApoio hospedeira).isSome && decide (ef ≤ if arLivre then 1000 else 200)
  | .comercial bruta =>
    geridoPelaEntidade && (pctMaxApoio hospedeira).isSome && decide (bruta ≤ 200)

/-- Types III to XII, to which art. 8 n.º 3 applies. -/
def tiposIIIaXII : List UT := [.III, .IV, .V, .VI, .VII, .VIII, .IX, .X, .XI, .XII]

/-- Types listed in art. 8 n.º 3 a) i) and ii) together. -/
theorem art8_3a_cobre_III_a_XII :
    ∀ u ∈ tiposIIIaXII, (pctMaxApoio u).isSome = true := by decide

/-- Types I and II are never hosts of art. 8 n.º 3 spaces. -/
theorem art8_3_nao_para_I_II (g : Bool) (a : Apoio) :
    espacoIntegrado .I g a = false ∧ espacoIntegrado .II g a = false := by
  cases a <;> simp [espacoIntegrado, pctMaxApoio]

/-- The 20 % host limit accepts what the 10 % limit accepts, and exactly 10 % is accepted (not "superior"). -/
theorem art8_3a_limite_inclusivo :
    espacoIntegrado .III true (.administrativo 10 100 false) = true ∧
    espacoIntegrado .III true (.administrativo 11 100 false) = false ∧
    espacoIntegrado .VIII true (.administrativo 20 100 false) = true := by decide

/-- Occupancy 200 inside a building is accepted, 201 is not; outdoors the limit is 1000. -/
theorem art8_3b_limites :
    espacoIntegrado .VI true (.reuniao 200 false) = true ∧
    espacoIntegrado .VI true (.reuniao 201 false) = false ∧
    espacoIntegrado .VI true (.reuniao 1000 true) = true ∧
    espacoIntegrado .VI true (.reuniao 1001 true) = false := by decide

/-! ## Art. 10 — locais de risco -/

/-- Facts about a place in a building, for the classification of art. 10. -/
structure Local where
  efetivo : Nat
  efetivoPublico : Nat
  /-- occupants limited in mobility or in perceiving and reacting to an alarm -/
  limitados : Nat
  /-- activities, products, materials or equipment involve aggravated fire risk (judgment) -/
  riscoAgravado : Bool
  /-- accessible to the public or to the staff of the establishment -/
  acessivelPublicoOuPessoal : Bool
  /-- belongs to an "estabelecimento" -/
  emEstabelecimento : Bool
  /-- people lying in bed stay there, or it is meant to receive children aged 3 or less -/
  acamadosOuCriancasAte3 : Bool
  /-- meant to receive people limited in mobility or in perceiving and reacting to an alarm -/
  destinadoALimitados : Bool
  /-- intended for sleeping -/
  destinadoADormida : Bool
  /-- has means and systems essential to the continuity of relevant social activities -/
  essencialContinuidade : Bool

/-- More than 90 % of the occupants are not limited, or nobody is. -/
def maisDe90NaoLimitados (l : Local) : Bool :=
  decide (l.limitados = 0) || decide (100 * l.limitados < 10 * l.efetivo)

/-- Source: DL 220/2008 [decreto] art. 10 n.º 1 a) (vigor 2019-10-23). Local de risco A: effective at most 100, public
effective at most 50, more than 90 % of occupants not limited, no aggravated risk. -/
def riscoA (l : Local) : Bool :=
  decide (l.efetivo ≤ 100) && decide (l.efetivoPublico ≤ 50) && maisDe90NaoLimitados l && !l.riscoAgravado

/-- Source: DL 220/2008 [decreto] art. 10 n.º 1 b) (vigor 2019-10-23). Local de risco B: accessible to the public or staff,
effective above 100 or public effective above 50, more than 90 % of occupants not limited, no aggravated risk. -/
def riscoB (l : Local) : Bool :=
  l.acessivelPublicoOuPessoal && (decide (100 < l.efetivo) || decide (50 < l.efetivoPublico)) &&
    maisDe90NaoLimitados l && !l.riscoAgravado

/-- Source: DL 220/2008 [decreto] art. 10 n.º 1 d) (vigor 2019-10-23). Local de risco D: in an establishment, with bedridden
people, or meant to receive children aged 3 or less or people limited in mobility or perception. -/
def riscoD (l : Local) : Bool :=
  l.emEstabelecimento && (l.acamadosOuCriancasAte3 || l.destinadoALimitados)

/-- Source: DL 220/2008 [decreto] art. 10 n.º 1 e) (vigor 2019-10-23). Local de risco E: in an establishment, for sleeping,
where the occupants lack the limitations of D. -/
def riscoE (l : Local) : Bool :=
  l.emEstabelecimento && l.destinadoADormida && !riscoD l

/-- Source: DL 220/2008 [decreto] art. 10 n.º 1 f) (vigor 2019-10-23). Local de risco F: essential means and systems. -/
def riscoF (l : Local) : Bool := l.essencialContinuidade

/-- Source: DL 220/2008 [decreto] art. 10 n.º 1 (vigor 2019-10-23). Places that are not classified: the interior of each
dwelling, horizontal and vertical evacuation routes, and open-air spaces. -/
def classificavel (interiorDeFogo viaDeEvacuacao aoArLivre : Bool) : Bool :=
  !(interiorDeFogo || viaDeEvacuacao || aoArLivre)

/-- An activity or equipment listed in art. 10 n.º 3 as making a place a local de risco C. Units: litres, kW, m³, m², MJ. -/
inductive AtividadeC
  /-- a) workshop: carpentry, or open flames/sparks/incandescent parts together with easily flammable materials -/
  | oficina (carpintaria chamasComInflamaveis : Bool)
  /-- b) pharmacy, laboratory, workshop… with flammable liquids (litres) -/
  | liquidosInflamaveis (litros : Nat)
  /-- c) kitchen: total useful power (kW), and whether it is inside a dwelling -/
  | cozinha (kW : Nat) (dentroDeHabitacao : Bool)
  /-- d) food preparation using solid fuels -/
  | combustivelSolido
  /-- e) laundry or ironing: total useful power (kW) -/
  | lavandaria (kW : Nat)
  /-- f) cold storage: total useful power (kW) -/
  | frio (kW : Nat)
  /-- g) archive, depot, warehouse or storeroom: compartment volume (m³) -/
  | armazem (m3 : Nat)
  /-- h) reprography: area (m²) -/
  | reprografia (m2 : Nat)
  /-- i) refuse containers or compactors: total capacity (m³) -/
  | lixo (m3 : Nat)
  /-- j) technical services with electrical, electromechanical or thermal equipment: total useful power (kW) -/
  | tecnicos (kW : Nat)
  /-- k) painting and varnishing with flammable products -/
  | pintura
  /-- l) incineration plants -/
  | incineracao
  /-- m) covered parking: gross area (m²), and whether it is an individual space in a UT I building -/
  | estacionamento (m2 : Nat) (individualEmUTI : Bool)
  /-- n) others: modified fire load (MJ) with easily flammable materials, or explosion risk -/
  | outros (cargaModificadaMJ : Nat) (comInflamaveis comRiscoExplosao : Bool)

/-- Source: DL 220/2008 [decreto] art. 10 n.º 3 a) to n) (vigor 2019-10-23). The listed cases of local de risco C
(the list is "designadamente", so these are sufficient conditions). -/
def listadoComoC : AtividadeC → Bool
  | .oficina carp chamas => carp || chamas
  | .liquidosInflamaveis l => decide (10 < l)
  | .cozinha kw dentro => decide (20 < kw) && !dentro
  | .combustivelSolido => true
  | .lavandaria kw => decide (20 < kw)
  | .frio kw => decide (70 < kw)
  | .armazem v => decide (100 < v)
  | .reprografia a => decide (50 < a)
  | .lixo v => decide (10 < v)
  | .tecnicos kw => decide (70 < kw)
  | .pintura => true
  | .incineracao => true
  | .estacionamento a indiv => decide (50 ≤ a) && decide (a ≤ 200) && !indiv
  | .outros mj inflam expl => (decide (10000 < mj) && inflam) || expl

/-- Source: DL 220/2008 [decreto] art. 10 n.º 2 (vigor 2019-10-23). Several local de risco A in the same fire
compartment whose total effective (or total public effective) exceeds the limits of n.º 1 b) are together a
local de risco B. Arguments: (effective, public effective) of each A. -/
def conjuntoAComoB (as : List (Nat × Nat)) : Bool :=
  decide (100 < (as.map Prod.fst).foldl (· + ·) 0) || decide (50 < (as.map Prod.snd).foldl (· + ·) 0)

/-- A and B never hold together for the same place. -/
theorem A_B_exclusivos (l : Local) : ¬ (riscoA l = true ∧ riscoB l = true) := by
  intro ⟨ha, hb⟩
  simp only [riscoA, riscoB, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at ha hb
  omega

/-- For a place accessible to the public or staff, with no aggravated risk and mostly mobile occupants, exactly
one of A and B applies: n.º 1 a) and b) split on the thresholds 100 and 50 without gap or overlap. -/
theorem A_ou_B (l : Local) (h1 : l.acessivelPublicoOuPessoal = true) (h2 : l.riscoAgravado = false)
    (h3 : maisDe90NaoLimitados l = true) : riscoA l = !riscoB l := by
  simp only [riscoA, riscoB, h1, h2, h3]
  by_cases a : l.efetivo ≤ 100 <;> by_cases b : l.efetivoPublico ≤ 50 <;> simp [a, b] <;> omega

/-- A place of 100 people and 50 public is A; one more of either is B (cliff of art. 10 n.º 1). -/
theorem A_B_limite :
    let l : Local := ⟨100, 50, 0, false, true, false, false, false, false, false⟩
    riscoA l = true ∧ riscoB { l with efetivo := 101 } = true ∧ riscoB { l with efetivoPublico := 51 } = true := by
  decide

/-- An office with 50 people, one of them limited, is A and not D. A storeroom without occupants is
A too. -/
example :
    let escritorio : Local := ⟨50, 0, 1, false, true, true, false, false, false, false⟩
    riscoA escritorio = true ∧ riscoD escritorio = false ∧
      riscoD { escritorio with destinadoALimitados := true } = true ∧
      riscoA { escritorio with efetivo := 0, limitados := 0 } = true := by decide

/-- Art. 10 n.º 2 turns three A places of 40 persons into a B. -/
theorem art10_2_exemplo : conjuntoAComoB [(40, 10), (40, 10), (40, 10)] = true := by decide

/-! ## Art. 11 — restrictions on use of locais de risco -/

/-- Source: DL 220/2008 [decreto] art. 11 n.º 1 (vigor 2019-10-23). Rules for a local de risco B open to the public:
a) near the exit level or with a direct exit "sempre que possível" (`possivelPertoSaida`: if it is possible it must be so),
b) if below the exits, the level difference is at most 6 m (600 cm). `cotaLocal` and `cotaSaida` in cm. -/
def b_ok_geral (possivelPertoSaida pertoDaSaida : Bool) (cotaLocal cotaSaida : Int) : Bool :=
  (!possivelPertoSaida || pertoDaSaida) && decide (cotaSaida - cotaLocal ≤ 600)

/-- An exit of an amphitheatre: level (cm) and number of units of passage. -/
structure Saida where
  cota : Int
  unidades : Nat

/-- Source: DL 220/2008 [decreto] art. 11 n.º 2 a) (vigor 2019-10-23). Amphitheatre: the 6 m depth
is measured against the weighted mean level of the exits, weights being the units of passage. Tested
without division: `(Σ u) * (cotaLocal) + 600 * (Σ u) ≥ Σ u*cota`. Without exits there is no mean,
and the test fails. -/
def anfiteatroDentroDe6m (cotaLocal : Int) (saidas : List Saida) : Bool :=
  let u : Int := (saidas.map fun s => (s.unidades : Int)).foldl (· + ·) 0
  let soma : Int := (saidas.map fun s => (s.unidades : Int) * s.cota).foldl (· + ·) 0
  decide (0 < u) && decide (soma - u * cotaLocal ≤ 600 * u)

/-- Source: DL 220/2008 [decreto] art. 11 n.º 2 b) (vigor 2019-10-23). Boarding platforms of UT VIII are exempt from n.º 1. -/
def plataformaEmbarqueIsenta (ut : UT) (plataformaEmbarque : Bool) : Bool := plataformaEmbarque && ut == .VIII

/-- Kinds of local de risco B for the depth rule of art. 11. -/
inductive TipoLocalB
  | geral
  /-- n.º 2 a) amphitheatre, with its exits -/
  | anfiteatro (saidas : List Saida)
  /-- n.º 2 b) boarding platform -/
  | plataformaEmbarque

/-- Source: DL 220/2008 [decreto] art. 11 n.os 1, 2 (vigor 2019-10-23). Placement of a local de
risco B open to the public. The amphitheatre changes only the depth of n.º 1 b); the boarding
platforms of UT VIII are out of n.º 1. -/
def localBBemSituado (ut : UT) (tipo : TipoLocalB) (possivelPertoSaida pertoDaSaida : Bool)
    (cotaLocal cotaSaida : Int) : Bool :=
  match tipo with
  | .geral => b_ok_geral possivelPertoSaida pertoDaSaida cotaLocal cotaSaida
  | .anfiteatro saidas =>
      (!possivelPertoSaida || pertoDaSaida) && anfiteatroDentroDe6m cotaLocal saidas
  | .plataformaEmbarque =>
      plataformaEmbarqueIsenta ut true ||
        b_ok_geral possivelPertoSaida pertoDaSaida cotaLocal cotaSaida

/-- A boarding platform 10 m below the exits is allowed in UT VIII and not in UT VI. -/
example : localBBemSituado .VIII .plataformaEmbarque false false 0 1000 = true ∧
    localBBemSituado .VI .plataformaEmbarque false false 0 1000 = false ∧
    localBBemSituado .VI (.anfiteatro []) false false 0 0 = false := by decide

/-- Source: DL 220/2008 [decreto] art. 11 n.º 3 (vigor 2019-10-23). A local de risco C (`riscoC`)
becomes "agravado" if its volume exceeds 600 m³, or its modified fire load 20 000 MJ, or its
installed electrical/electromechanical power 250 kW, or its gas-fired power 70 kW, or it holds,
produces or handles flammable liquids above 100 l. -/
def agravado (riscoC : Bool)
    (volumeM3 cargaModMJ potenciaKW potenciaGasKW liquidosL : Nat) : Bool :=
  riscoC && (decide (600 < volumeM3) || decide (20000 < cargaModMJ) || decide (250 < potenciaKW) ||
    decide (70 < potenciaGasKW) || decide (100 < liquidosL))

/-- A lobby of 700 m³ that is not a local de risco C is not agravado. -/
example : agravado false 700 0 0 0 0 = false ∧ agravado true 700 0 0 0 0 = true := by decide

/-- Source: DL 220/2008 [decreto] art. 11 n.º 3 a) and b) (vigor 2019-10-23). Placement rules for local de risco C agravado:
a) at the reference plane level and on the periphery "sempre que possível" (`possivel` = it is possible),
b) no direct communication with local de risco D, E or F, nor with vertical routes serving other spaces. -/
def agravadoColocacaoOk (possivel aoNivelENaPeriferia comunicaDEF comunicaViaVerticalDeOutros : Bool) : Bool :=
  (!possivel || aoNivelENaPeriferia) && !comunicaDEF && !comunicaViaVerticalDeOutros

/-- Source: DL 220/2008 [decreto] art. 11 n.º 4 (vigor 2019-10-23). Locais de risco D and E must be at or above the exit
level to a safe place outside (`cotaLocal ≥ cotaSaidaExterior`, in cm). -/
def DE_ok (cotaLocal cotaSaidaExterior : Int) : Bool := decide (cotaSaidaExterior ≤ cotaLocal)

/-- What is agravado by liquids, modified load or installed power is already listed as C in art. 10
n.º 3 b), n) and j). The volume is so only for the places of letter g), and the 70 kW of gas are the
same limit as in letter j). Letter n) also asks for «materiais facilmente inflamáveis» (the `true`
of `.outros`), and letter j) is only for the places of technical services. -/
theorem agravado_acima_de_C :
    (∀ l, 100 < l → listadoComoC (.liquidosInflamaveis l) = true) ∧
    (∀ kw, 250 < kw → listadoComoC (.tecnicos kw) = true) ∧
    (∀ mj, 20000 < mj → listadoComoC (.outros mj true false) = true) ∧
    (∀ v, 600 < v → listadoComoC (.armazem v) = true) ∧
    (∀ kw, 70 < kw → listadoComoC (.tecnicos kw) = true) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> intro x hx <;> simp [listadoComoC] <;> omega

/-- Exactly 6 m below the exit is allowed, 601 cm is not. -/
theorem art11_1_limite_6m :
    b_ok_geral false false 0 600 = true ∧ b_ok_geral false false 0 601 = false := by decide

/-- An amphitheatre whose exits are at 0 and 1200 cm with equal weights has mean exit level 600 cm: a pavement at 0 is
exactly at the 6 m limit, one at -1 is not. -/
theorem art11_2a_media :
    anfiteatroDentroDe6m 0 [⟨0, 1⟩, ⟨1200, 1⟩] = true ∧ anfiteatroDentroDe6m (-1) [⟨0, 1⟩, ⟨1200, 1⟩] = false := by
  decide

/-- Where the two readings differ: a pavement at level 0 with exits at 0 and 1200 cm. Against the highest exit
(the strict n.º 1 b) reading) the difference is 1200 cm and fails, while against the weighted mean it passes. -/
theorem art11_2a_diferenca_de_leitura :
    b_ok_geral false false 0 1200 = false ∧ anfiteatroDentroDe6m 0 [⟨0, 1⟩, ⟨1200, 1⟩] = true := by decide

/-! ## Art. 13 — categoria de risco -/

/-- Source: DL 220/2008 [decreto] art. 13 n.º 1 and 2 (vigor 2015-11-23). Category of a utilização-tipo: the lowest
category that satisfies all the criteria of annex III (`sat c`, parameter); if one value of a category is exceeded the
next is used. `none` if not even the 4.ª is satisfied. -/
def categoria (sat : Categoria → Bool) : Option Categoria :=
  if sat .c1 then some .c1 else if sat .c2 then some .c2 else if sat .c3 then some .c3
  else if sat .c4 then some .c4 else none

/-- Source: DL 220/2008 [decreto] art. 13 n.º 3 (vigor 2015-11-23). Maximum-effective test of one category: in UT IV with
no local de risco D or E, the limits of the 2.ª and 3.ª categories are raised by 50 % (`2 * efetivo ≤ 3 * limite`). -/
def efetivoDentroDoLimite (ut : UT) (haLocaisDE : Bool) (c : Categoria) (efetivo limite : Nat) : Bool :=
  if ut == .IV && !haLocaisDE && (c == .c2 || c == .c3) then decide (2 * efetivo ≤ 3 * limite)
  else decide (efetivo ≤ limite)

/-- Source: DL 220/2008 [decreto] art. 13 n.º 4 (vigor 2015-11-23). For an establishment spread over several independent
buildings, the category is that of each building, not of the whole: each building keeps its own result. -/
def categoriaPorEdificio (sats : List (Categoria → Bool)) : List (Option Categoria) := sats.map categoria

/-- Source: DL 220/2008 [decreto] art. 13 n.º 5 (vigor 2015-11-23). In mixed use the common spaces take the most
demanding requirement among the utilizações-tipo; each requirement is a level (a larger number is more demanding). -/
def exigenciaMista (exigencias : List Nat) : Nat := exigencias.foldl max 0

/-- If a category satisfies the criteria, the result is no higher than it, and satisfies them. -/
theorem categoria_minima (sat : Categoria → Bool) (c : Categoria) (h : sat c = true) :
    ∃ r, categoria sat = some r ∧ r.n ≤ c.n ∧ sat r = true := by
  cases c <;> simp [categoria, Categoria.n] at * <;> grind

/-- The 50 % rise in art. 13 n.º 3 never lowers a limit: what meets the limit of the annex
passes. -/
theorem art13_3_nunca_reduz (ut : UT) (de : Bool) (c : Categoria) (e l : Nat) (h : e ≤ l) :
    efetivoDentroDoLimite ut de c e l = true := by
  unfold efetivoDentroDoLimite
  split <;> simp <;> omega

/-- Above the limit of the annex, only UT IV without D or E, in the 2.ª and 3.ª categories,
passes. -/
theorem art13_3_so_IV_sem_DE (ut : UT) (de : Bool) (c : Categoria) (e l : Nat) :
    efetivoDentroDoLimite ut de c e l = true →
      e ≤ l ∨ (ut = .IV ∧ de = false ∧ (c = .c2 ∨ c = .c3)) := by
  intro h
  by_cases hc : (ut == .IV && !de && (c == .c2 || c == .c3)) = true
  · right
    simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq, Bool.not_eq_true'] at hc
    exact ⟨hc.1.1, hc.1.2, hc.2⟩
  · left
    simp only [efetivoDentroDoLimite, hc] at h
    simpa using h

/-- A limit of 100 persons becomes 150 for UT IV without D or E in 2.ª category; 151 is over. -/
theorem art13_3_exemplo :
    efetivoDentroDoLimite .IV false .c2 150 100 = true ∧ efetivoDentroDoLimite .IV false .c2 151 100 = false ∧
    efetivoDentroDoLimite .IV true .c2 150 100 = false ∧ efetivoDentroDoLimite .IV false .c4 150 100 = false := by
  decide

/-! ## Art. 19 — inspeções -/

/-- Source: DL 220/2008 [decreto] art. 19 n.º 4 (vigor 2019-10-23). Maximum period between regular inspections, in
years: 6 for the 1.ª category, 5 for the 2.ª, 4 for the 3.ª and 3 for the 4.ª. -/
def periodoInspecaoAnos : Categoria → Nat
  | .c1 => 6 | .c2 => 5 | .c3 => 4 | .c4 => 3

/-- Source: DL 220/2008 [decreto] art. 19 n.º 4 and 5 (vigor 2019-10-23). Whether regular inspection is mandatory: not
for UT I, II, III, VI, VII, VIII, IX, X, XI and XII in the 1.ª category, nor for buildings of exclusive UT I in the
2.ª category. (Under this wording UT IV and V of the 1.ª category are inspected.) -/
def inspecaoRegularObrigatoria (ut : UT) (c : Categoria) (edificioDeUtilizacaoExclusivaI : Bool) : Bool :=
  !((c == .c1 && ut != .IV && ut != .V) || (c == .c2 && ut == .I && edificioDeUtilizacaoExclusivaI))

/-- Source: DL 220/2008 [decreto] art. 19 n.º 4 (vigor 2019-10-23). Last date of the next regular
inspection, counting the period in years (as months) from `inicio` (the statute does not say what
starts it), or the next working day. -/
def prazoMaximoInspecao (inicio : Date) (c : Categoria) : Date :=
  fimEmServicoAberto (addMonths inicio (12 * periodoInspecaoAnos c))

/-- Three years from 15 March 2023 end on Sunday, 15 March 2026: the inspection may still take place
on Monday. -/
example : prazoMaximoInspecao ⟨2023, 3, 15⟩ .c4 = ⟨2026, 3, 16⟩ := by decide +kernel

/-- Who carries out the inspection. -/
inductive EntidadeInspetora
  | municipio
  | anepcOuCredenciada

/-- Source: DL 220/2008 [decreto] art. 19 n.º 1 and 2 (vigor 2019-10-23). Competence: the municipality for the 1.ª
category, the ANPC (or an entity it accredits) otherwise. -/
def competenciaInspecao : Categoria → EntidadeInspetora
  | .c1 => .municipio
  | _ => .anepcOuCredenciada

/-- The period strictly shortens as the category rises. -/
theorem periodo_decrescente (a b : Categoria) (h : a.n < b.n) : periodoInspecaoAnos b < periodoInspecaoAnos a := by
  cases a <;> cases b <;> simp [Categoria.n, periodoInspecaoAnos] at *

/-- The only utilizações-tipo of the 1.ª category that still need regular inspection are IV and V. -/
theorem inspecao_c1_so_IV_V (ut : UT) :
    inspecaoRegularObrigatoria ut .c1 false = true ↔ ut = .IV ∨ ut = .V := by
  cases ut <;> simp [inspecaoRegularObrigatoria]

/-- From the 3.ª category up, regular inspection is always mandatory. -/
theorem inspecao_c3_c4_sempre (ut : UT) (x : Bool) (c : Categoria) (h : 3 ≤ c.n) :
    inspecaoRegularObrigatoria ut c x = true := by
  cases c <;> simp [Categoria.n, inspecaoRegularObrigatoria] at *

/-! ## Art. 21 — autoprotection -/

/-- Source: DL 220/2008 [decreto] art. 21 n.º 2 (vigor 2019-10-23). The authority that must give the opinion on the
autoprotection measures: the municipality for the 1.ª category, the ANEPC otherwise. -/
def autoridadeParecer : Categoria → EntidadeInspetora := competenciaInspecao

/-- Source: DL 220/2008 [decreto] art. 21 n.º 3 (vigor 2019-10-23). Last day to deliver the file for the opinion: 30 days
before the building enters operation, for new construction, alteration, enlargement or change of use. -/
def prazoEntregaParecer (entradaEmFuncionamento : Date) : Date :=
  Date.ofDays (entradaEmFuncionamento.toDays - 30)

/-- Source: DL 220/2008 [decreto] art. 21 n.º 3 (vigor 2019-10-23). The file is on time iff delivered on or before that day. -/
def parecerEmTempo (entrega entradaEmFuncionamento : Date) : Bool :=
  decide (entrega ≤ prazoEntregaParecer entradaEmFuncionamento)

/-! ## Art. 26 — sanções acessórias -/

/-- Source: DL 220/2008 [decreto] art. 26 n.º 1 (vigor 2019-10-23). The four accessory sanctions, which may be applied
together with the coima. -/
inductive SancaoAcessoria
  /-- a) ban on use of the building, enclosure or parts -/
  | interdicaoUso
  /-- b) ban on professional activity under the certification of art. 15.º-A -/
  | interdicaoCertificacao
  /-- c) ban on activities under the accreditation of art. 5.º n.º 2 and art. 30.º -/
  | interdicaoCredenciacao
  /-- d) ban on the activities of the entities of art. 23.º -/
  | interdicaoEntidades

/-- Source: DL 220/2008 [decreto] art. 26 n.º 2 (vigor 2019-10-23). A sanction may last at most two years. -/
def duracaoSancaoValida (meses : Nat) : Bool := decide (meses ≤ 24)

/-- Source: DL 220/2008 [decreto] art. 26 n.º 2 (vigor 2019-10-23). The period counts from the final conviction
(`decisaoDefinitiva`); returns the last day, `none` if the duration exceeds two years. -/
def fimSancao (decisaoDefinitiva : Date) (meses : Nat) : Option Date :=
  if duracaoSancaoValida meses then some (addMonths decisaoDefinitiva meses) else none

/-! ## Art. 28 — destination of the coimas -/

/-- Recipients of the coimas. -/
inductive Destinatario
  | entidadeFiscalizadora | anepc | municipio | estado
  deriving DecidableEq

/-- Source: DL 220/2008 [decreto] art. 28 a) to d) (vigor 2019-10-23). Percentage of the coima for each recipient:
10 % the inspecting entity; for the 2.ª to 4.ª categories 30 % ANEPC and 60 % the State; for the 1.ª category 90 % the
municipality. -/
def percentagem : Categoria → Destinatario → Nat
  | _, .entidadeFiscalizadora => 10
  | .c1, .municipio => 90
  | .c1, _ => 0
  | _, .anepc => 30
  | _, .estado => 60
  | _, .municipio => 0

/-- Source: DL 220/2008 [decreto] art. 28 (vigor 2019-10-23). Share of a coima of `coima` cents, in hundredths of a cent
(`coima * pct`, to avoid inventing a rounding rule). -/
def parte (c : Categoria) (d : Destinatario) (coima : Cents) : Int := coima * percentagem c d

/-- In every category the four shares add to 100 %. -/
theorem art28_soma_cem (c : Categoria) :
    percentagem c .entidadeFiscalizadora + percentagem c .anepc + percentagem c .municipio + percentagem c .estado = 100 := by
  cases c <;> decide

/-- Hence nothing is left over or created: the four parts add to the whole coima (times 100). -/
theorem art28_conserva (c : Categoria) (coima : Cents) :
    parte c .entidadeFiscalizadora coima + parte c .anepc coima + parte c .municipio coima + parte c .estado coima
      = coima * 100 := by
  have := art28_soma_cem c
  simp only [parte]
  rw [← Int.mul_add, ← Int.mul_add, ← Int.mul_add]
  have h : ((percentagem c .entidadeFiscalizadora : Int) + percentagem c .anepc + percentagem c .municipio
      + percentagem c .estado) = 100 := by exact_mod_cast this
  rw [h, Int.mul_comm]

/-! ## Art. 38 — entry into force -/

/-- Source: DL 220/2008 [decreto] art. 38 n.º 1 (vigor 1900-01-01). The decree-law enters into force on 1 January 2009. -/
def entradaEmVigor : Date := ⟨2009, 1, 1⟩

/-- Source: DL 220/2008 [decreto] art. 38 n.º 2 (vigor 1900-01-01). For the issuing of regulations, art. 32 enters into force
180 days after the entry into force. -/
def vigorArt32 : Date := entradaEmVigor.addDays 180

/-- Art. 32 starts on 30 June 2009. -/
theorem vigorArt32_data : vigorArt32 = ⟨2009, 6, 30⟩ := by
  unfold vigorArt32 entradaEmVigor
  decide +kernel

/-! ## Art. 34 — transitional rule -/

/-- Which law applies to a project. -/
inductive Regime
  | anterior
  | presente
  deriving DecidableEq

/-- Source: DL 220/2008 [decreto] art. 34 n.º 1 (vigor 2019-10-23). Projects whose licensing or
prior communication was requested up to the entry into force are decided under the law in force when
presented: the old one before 1 January 2009, this decree-law from that day on. -/
def regimeDoProjeto (pedido : Date) : Regime :=
  if pedido < entradaEmVigor then .anterior else .presente

/-- Source: DL 220/2008 [decreto] art. 34 n.º 2 a) (vigor 2019-10-23). New works, alteration, enlargement or change of use:
the file for the opinion on autoprotection is sent (electronically) at the latest 30 days before entering into use. -/
def prazoEnvioNovas (entradaEmUtilizacao : Date) : Date := Date.ofDays (entradaEmUtilizacao.toDays - 30)

/-- Source: DL 220/2008 [decreto] art. 34 n.º 2 b) (vigor 2019-10-23). Buildings and enclosures
existing at the entry into force: at the latest one year after it, or the first day after it on
which the service is open. -/
def prazoEnvioExistentes : Date := fimEmServicoAberto (addMonths entradaEmVigor 12)

/-- The request on the very day of entry into force already follows this decree-law. -/
theorem art34_1_fronteira :
    regimeDoProjeto ⟨2008, 12, 31⟩ = .anterior ∧
      regimeDoProjeto ⟨2009, 1, 1⟩ = .presente := by decide

/-- 1 January 2010 was a holiday and a Friday: existing buildings had until Monday, the 4th. -/
theorem prazoExistentes_data : prazoEnvioExistentes = ⟨2010, 1, 4⟩ := by decide +kernel

/-- The 30-day deadline of art. 34 n.º 2 a) is the same as that of art. 21 n.º 3 (the transitional text repeats the rule). -/
theorem art34_igual_art21 (d : Date) : prazoEnvioNovas d = prazoEntregaParecer d := rfl

/-! ## Annex IV, art. 3 — drawings of the SCIE project -/

/-- The four drawings required. -/
inductive Peca
  | localizacao | cortesEAlcados | implantacao | plantasDePisos
  deriving DecidableEq

/-- Elements that a drawing must show. -/
inductive Elemento
  | acessibilidadeSocorro | hidrantesExteriores | posicaoRelativaVizinhos
  | classificacaoLocaisRisco | efetivosTotaisParciais | resistenciaFogoElementos | viasEvacuacaoSaidas
  | dispositivosEquipamentosSistemas
  deriving DecidableEq

/-- Source: DL 220/2008 [anexo4] art. 3 a) to d) (vigor 1900-01-01). Admitted scales (denominators) of each drawing:
a) 1:2000 or 1:5000; b) 1:100 or 1:200; c) 1:200 or 1:500; d) 1:100 or 1:200. -/
def escalasAdmitidas : Peca → List Nat
  | .localizacao => [2000, 5000]
  | .cortesEAlcados => [100, 200]
  | .implantacao => [200, 500]
  | .plantasDePisos => [100, 200]

/-- Source: DL 220/2008 [anexo4] art. 3 c) and d) (vigor 1900-01-01). Elements that the drawing must show: c) access for
rescue vehicles, exterior hydrants, position relative to neighbouring buildings; d) risk classification of places,
total and partial effective, fire resistance of construction elements, evacuation routes and exits, and the position
of all safety devices, equipment and systems. Drawings a) and b) have no list of elements (b) has a distance, below). -/
def elementosExigidos : Peca → List Elemento
  | .implantacao => [.acessibilidadeSocorro, .hidrantesExteriores, .posicaoRelativaVizinhos]
  | .plantasDePisos => [.classificacaoLocaisRisco, .efetivosTotaisParciais, .resistenciaFogoElementos,
      .viasEvacuacaoSaidas, .dispositivosEquipamentosSistemas]
  | _ => []

/-- Source: DL 220/2008 [anexo4] art. 3 (vigor 1900-01-01). A drawing is in conformity if its scale is admitted, it shows
all the required elements, and, for the cortes e alçados, the surroundings are shown up to 5 m (`envolventeM`, m,
read as at least 5). -/
def pecaConforme (p : Peca) (escala : Nat) (mostra : List Elemento) (envolventeM : Nat) : Bool :=
  decide (escala ∈ escalasAdmitidas p) && (elementosExigidos p).all (fun e => decide (e ∈ mostra)) &&
    (p != .cortesEAlcados || decide (5 ≤ envolventeM))

/-- Scale 1:500 is fine for the site plan but not for floor plans, and 1:100 is not allowed for the site plan. -/
theorem escalas_exemplo :
    pecaConforme .implantacao 500 [.acessibilidadeSocorro, .hidrantesExteriores, .posicaoRelativaVizinhos] 0 = true ∧
    pecaConforme .plantasDePisos 500 (elementosExigidos .plantasDePisos) 0 = false ∧
    pecaConforme .implantacao 100 (elementosExigidos .implantacao) 0 = false := by decide

end Law.Acts.DL_220_2008.P001
