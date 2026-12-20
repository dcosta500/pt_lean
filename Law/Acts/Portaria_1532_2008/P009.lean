import Law.Common
import Law.Prazos.Counting

/-!
# Fire safety in buildings (Portaria 1532/2008): definitions, and itinerant or provisional enclosures

`anexo` is the technical regulation (RT-SCIE), `anexo2` its Anexo I (definitions), `anexo3` its Anexo II (itinerant or
provisional enclosures).

## Articles formalized
* anexo2 art. 1 (general definitions: those with a computation or a decidable condition), art. 4 (evacuation), art. 7
  (smoke control).
* anexo3 art. 3 (access ways), 5 (water), 14 (width of exits), 19 (emergency power), 25 (signs and cables), 32 (update of
  the self-protection measures).

## Modelling choices and readings
* Lengths are in millimetres, areas in dm² (1 m² = 100), volumes in dm³ (1 m³ = 1000), angles in tenths of a degree,
  slopes in tenths of a percent. Facts left to judgment or to another rule are named `Bool` inputs.
* The tables of the Portaria ("ver documento original") are missing from the DB. Quadro I and quadro II of Anexo II and
  quadros XXXI and XXXII of the RT-SCIE are parameters, and the table of height classes (anexo2 1 n.º 1) is left out.
* anexo2 1 n.ºs 1 and 2: "último piso coberto" is the highest covered floor given, so only that one can be left out as
  technical; any storage floor can be left out, wherever it is. Alínea c) ("poderá") is an option: the entrance level is
  passed only when its condition is met and the option is used. Alínea d): a body that is not independent of the others
  follows the highest body of the building; an independent one follows its own height.
* anexo2 1 n.ºs 33 to 35: the three conditions are tested on each space. A gare is underground when all its spaces meet
  them, mixed when only some do, a surface gare when none does.
* anexo2 1 n.º 45: the half-storey limit is tested on every pair of levels of the same floor.
* anexo2 4 n.º 13: "arredondada por defeito para o número inteiro mais próximo" is read as rounding the number of UP of a
  given width down. Rounding the metres down instead would make 1 UP equal to 0 m (`metros_por_defeito_absurdo`).
* anexo3 3 n.º 1 b): "das saídas do recinto" can mean all the exits or one of them (RT-SCIE 4 n.º 1 says "pelo menos,
  uma das saídas"). Both are encoded (`LeituraSaidas`); `leitura_saidas` compares them.
* anexo3 5 n.º 2: the six months end on the corresponding day (`Law.Prazos.addMonths`).
* anexo3 14: quadros XXXI and XXXII are titled "número mínimo de unidades de passagem"; the number is compared with the
  sum over the exits, each measured in whole UP. RT-SCIE 56 n.º 1 measures the clear width from the floor up to 2 m; the
  widths given here are already that clear width.
* anexo3 14 n.º 1 d) speaks only of "saídas", so the 5 % tolerance is not applied to the evacuation paths.
* anexo3 19 n.º 1: "e caso esteja prevista iluminação do recinto" is read as a further cumulative condition. Anexo3 26
  requires emergency lighting in covered or seated enclosures, so it should normally be met where art. 19 applies. Art. 19
  n.º 2 refers to n.ºs 4 to 7 of RT-SCIE 72 and not to n.º 3 (autonomy of at least one hour); this is recorded, not claimed
  as a finding.
* anexo3 32 n.º 2: "até oito dias antes" requires at least eight days between the communication and the opening.

## Findings
* `altura_edificio_leituras`, `altura_edificio_28m` (anexo2 1 n.º 1 a) and b)): depends on the
  reading. The height of a building is the «diferença de cota entre o piso mais desfavorável
  suscetível de ocupação e o plano de referência»; in that definition, a) and b) say of the
  technical and storage floors that «tal piso não entra no cômputo da altura da utilização-tipo»,
  another defined height (n.º 2).
  - a) and b) leave those floors out only of the height of the utilização-tipo: they still count for
    the height of the building, which can pass a limit such as the 28 m of RT-SCIE 64 n.º 2;
  - they leave them out of the height of the building, the term being defined, as in the 2008 text
    (printed in the DB at the end of anexo 309: «não entra no cômputo da altura do edifício»), or
    such a floor is not «suscetível de ocupação». No defect.
* `patio_ate_7m_impossivel` (anexo2 1 n.º 49 with RT-SCIE 19 n.º 1 a) i)): depends on the reading.
  The «menor dimensão horizontal» of a pátio interior is «inferior à respectiva altura», while up to
  7 m of height the inscribed cylinder must have a diameter of at least H, the «altura do pátio».
  - «respectiva altura» is that same «altura do pátio», measured up to the floor of the last storey
    that gives onto the void: no pátio interior can meet that branch;
  - it is the physical height of the void, which is greater than H: a void can be narrower than its
    own height and still take a cylinder of diameter H. No defect.
* `corredor_conflito`: depends on the reading. Anexo3 3 n.º 2 requires the rescue corridor «Nos
  recintos itinerantes ou provisórios cobertos ou com lugares sentados para o público»; RT-SCIE 4
  n.º 6 requires it in the situations of its n.º 5, «espaços itinerantes ou provisórios e recintos
  ao ar livre». No provision chooses between them.
  - both apply to itinerant or provisional enclosures: they disagree exactly for open-air enclosures
    without seats;
  - Anexo II is the special rule, or n.º 5 is read by the heading of the article and the title of
    quadro I, which mention only permanent enclosures. No defect.

## Left out
anexo2 1 n.ºs 3, 8, 12, 13, 16, 18, 21, 23, 25 to 27, 30 to 32, 36 to 42, 44 (as a definition of its own), 48, 50 to 60 and
62 to 68, anexo2 4 n.ºs 1 to 3, 5, 6, 9, 10, 12, 14 to 16, 18 and 19, and anexo2 7 n.ºs 2 to 7 and 9 (descriptive, with no
number or condition to compute); the content of RT-SCIE 72 n.ºs 4 to 7 and 108 to 111 (inputs).
-/

namespace Law.Acts.Portaria_1532_2008.P009

open Law (Date)
open Law.Prazos (addMonths)

/-! ## Anexo I, art. 1 — height of buildings -/

/-- A floor, as seen by the two height definitions. `suscetivel`: liable to occupation (for n.º 2, by the utilização-tipo
in question). `soTecnico`: only plant and equipment that people enter for maintenance and repair. `arrecadacao`: storage
visited only occasionally. -/
structure Piso where
  cota : Int
  suscetivel : Bool
  coberto : Bool
  acimaDoSolo : Bool
  soTecnico : Bool
  arrecadacao : Bool

/-- Highest of a list of levels. -/
def maxCota : List Int → Option Int
  | [] => none
  | x :: xs => match maxCota xs with
    | none => some x
    | some y => some (max x y)

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.ºs 1 a) and 2 a) (vigor 2020-08-01). "Último piso coberto": no covered floor is higher. -/
def ultimoPisoCoberto (ps : List Piso) (p : Piso) : Bool :=
  p.coberto && ps.all (fun q => !q.coberto || decide (q.cota ≤ p.cota))

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.ºs 1 a) b) and 2 a) b) (vigor 2020-08-01). Floors that "não entra[m] no cômputo": the last covered floor if purely technical, and storage floors. -/
def foraDoComputo (ps : List Piso) (p : Piso) : Bool :=
  (p.soTecnico && ultimoPisoCoberto ps p) || p.arrecadacao

/-- Height above the reference plane `plano` of the highest of the floors `ps`. `duplex` is the level of the entrance when
the last two floors are duplex risk locations and the option of alínea c) is used. -/
def alturaDe (ps : List Piso) (plano : Int) (duplex : Option Int) : Option Int :=
  (match duplex with
    | some entrada => some entrada
    | none => maxCota (ps.map Piso.cota)).map (· - plano)

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 2 (vigor 2020-08-01). Height of the utilização-tipo: last floor above ground that it can occupy, without the floors of a) and b), with the duplex option of c). -/
def alturaUtilizacaoTipo (ps : List Piso) (plano : Int) (duplex : Option Int) : Option Int :=
  alturaDe (ps.filter (fun p => p.suscetivel && p.acimaDoSolo && !foraDoComputo ps p)) plano duplex

/-- The two readings of the exclusions of n.º 1 a) and b): as written they only leave the floors out of the "altura da
utilização-tipo"; as conditions of the definition they leave them out of the height of the building. -/
inductive LeituraAltura
  | literal
  | condicaoDoEdificio
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 1 a), b), c) (vigor 2020-08-01). Height of a building: most unfavourable (highest) floor liable to occupation minus the reference plane, under either reading of a) and b). -/
def alturaEdificio (l : LeituraAltura) (ps : List Piso) (plano : Int) (duplex : Option Int) : Option Int :=
  alturaDe (ps.filter (fun p => p.suscetivel &&
    (decide (l = .literal) || !foraDoComputo ps p))) plano duplex

/-- A body of a building: its height and whether it is independent of the others (n.º 14). -/
structure Corpo where
  altura : Int
  independente : Bool

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.ºs 1 d) and 2 d) (vigor 2020-08-01). Height whose provisions apply to body `c`: that of the highest body, unless `c` is independent of the rest. -/
def alturaAplicavel (todos : List Corpo) (c : Corpo) : Int :=
  if c.independente then c.altura else todos.foldr (fun x m => max x.altura m) c.altura

theorem maxCota_none : ∀ xs : List Int, maxCota xs = none → xs = []
  | [], _ => rfl
  | y :: ys, h => by
    unfold maxCota at h
    split at h <;> simp at h

theorem maxCota_some : ∀ (l : List Int) (m : Int), maxCota l = some m → m ∈ l ∧ ∀ x ∈ l, x ≤ m
  | [], m, h => by simp [maxCota] at h
  | x :: xs, m, h => by
    unfold maxCota at h
    cases hx : maxCota xs with
    | none =>
      rw [hx] at h
      obtain rfl := maxCota_none xs hx
      have : x = m := by simpa using h
      subst this
      simp
    | some y =>
      rw [hx] at h
      have hm : max x y = m := by simpa using h
      obtain ⟨hy, hall⟩ := maxCota_some xs y hx
      refine ⟨?_, ?_⟩
      · by_cases hxy : x ≤ y
        · have : m = y := by omega
          subst this
          exact List.mem_cons_of_mem _ hy
        · have : m = x := by omega
          subst this
          exact List.mem_cons_self ..
      · intro z hz
        rcases List.mem_cons.mp hz with rfl | hz
        · omega
        · have := hall z hz
          omega

/-- Finding that depends on the reading: if n.º 1 a) and b) leave those floors out only of the
height of the utilização-tipo (the literal reading), the height of the building is never lower than
on the other reading, in which they are left out of it too and there is no defect. -/
theorem altura_edificio_leituras (ps : List Piso) (plano a b : Int)
    (ha : alturaEdificio .literal ps plano none = some a)
    (hb : alturaEdificio .condicaoDoEdificio ps plano none = some b) : b ≤ a := by
  unfold alturaEdificio alturaDe at ha hb
  simp only [Option.map_eq_some_iff] at ha hb
  obtain ⟨x, hx, rfl⟩ := ha
  obtain ⟨y, hy, rfl⟩ := hb
  obtain ⟨hy1, -⟩ := maxCota_some _ _ hy
  obtain ⟨-, hx2⟩ := maxCota_some _ _ hx
  have hmem : y ≤ x := by
    apply hx2
    simp only [List.mem_map, List.mem_filter] at hy1 ⊢
    obtain ⟨p, ⟨hp, hc⟩, rfl⟩ := hy1
    refine ⟨p, ⟨hp, ?_⟩, rfl⟩
    simp at hc ⊢
    exact hc.1
  omega

/-- An occupied floor at `cota`. -/
def pisoOcupado (cota : Int) : Piso := ⟨cota, true, true, true, false, false⟩
/-- A covered floor at `cota` with plant only. -/
def pisoTecnico (cota : Int) : Piso := ⟨cota, true, true, true, true, false⟩

/-- The same, with figures: occupied floors at 0 and 27 m and a plant floor at 30 m. On the literal
reading the building is 30 m high; with the floor left out, 27 m, which is also the height of the
utilização-tipo. The two lie on either side of the 28 m above which RT-SCIE 64 n.º 2 requires two
vertical evacuation ways. -/
theorem altura_edificio_28m :
    let ps := [pisoOcupado 0, pisoOcupado 27000, pisoTecnico 30000]
    alturaEdificio .literal ps 0 none = some 30000 ∧
    alturaEdificio .condicaoDoEdificio ps 0 none = some 27000 ∧
    alturaUtilizacaoTipo ps 0 none = some 27000 := by decide

/-- Only the highest covered floor can be left out as technical: with two plant floors on top, the lower one counts. -/
theorem dois_pisos_tecnicos :
    alturaUtilizacaoTipo [pisoOcupado 24000, pisoTecnico 27000, pisoTecnico 30000] 0 none = some 27000 := by decide

/-! ## Anexo I, art. 1 — areas, fire load, occupancy -/

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 5 (vigor 2020-08-01). Footprint area: the largest of the gross floor areas. -/
def areaImplantacao (areasBrutas : List Nat) : Nat := areasBrutas.foldr max 0

/-- A compartment: area within the inner perimeter of its walls, deductions (recesses up to 30 cm, inner walls, partitions,
ducts), and whether it is of an excluded kind (vestibule, inner circulation, common stairs and ramps, toilets, wardrobes,
storage, wall cupboards and the like). -/
structure Compartimento where
  areaInterior : Nat
  deducoes : Nat
  excluido : Bool

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 6 (vigor 2020-08-01). Useful area of a floor or unit: net areas of the compartments that are not of an excluded kind. -/
def areaUtil (cs : List Compartimento) : Nat :=
  ((cs.filter (fun c => !c.excluido)).map (fun c => c.areaInterior - c.deducoes)).sum

/-- Where the combustible elements of a space are. -/
inductive Elemento
  | conteudo | revestimentoParede | divisoria | revestimentoPavimento | revestimentoTeto
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 10 (vigor 2020-08-01). Fire load: energy of all elements; for the modified density the linings of walls, floors and ceilings are left out (partitions are not). -/
def cargaIncendio (paraDensidadeModificada : Bool) (es : List (Elemento × Nat)) : Nat :=
  ((es.filter (fun e => !paraDensidadeModificada ||
    e.1 == .conteudo || e.1 == .divisoria)).map Prod.snd).sum

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 11 (vigor 2020-08-01). Modified fire load: each load multiplied by its hazard and activation coefficients (in thousandths, set under DL 220/2008 12 n.º 5), result in millionths. -/
def cargaIncendioModificada (es : List (Elemento × Nat × Nat × Nat)) : Nat :=
  ((es.filter (fun e => e.1 == .conteudo || e.1 == .divisoria)).map
    (fun e => e.2.1 * e.2.2.1 * e.2.2.2)).sum

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 15 (vigor 2020-08-01). `densidade` is the fire load density of a space: load = density × useful area. -/
def EDensidadeCarga (carga areaUtil densidade : Nat) : Prop := 0 < areaUtil ∧ carga = densidade * areaUtil

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 17 (vigor 2020-08-01). Occupancy of a compartment, in thousandths of a person, from its theoretical density (thousandths of a person per m²) and useful area in m². No rounding rule is given here. -/
def efetivoTeorico (densidadeMil areaUtilM2 : Nat) : Nat := densidadeMil * areaUtilM2

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 22 (vigor 2020-08-01). Public occupancy: the estimated maximum number of people without staff and others attached to the operation. -/
def efetivoPublico (efetivo funcionarios outrosAfetos : Nat) : Nat := efetivo - (funcionarios + outrosAfetos)

/-! ## Anexo I, art. 1 — independence and isolation of buildings -/

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 14 (vigor 2020-08-01). Independent bodies of one building. -/
def corposIndependentes (estruturaIndependente resistenciaFogoCumpre comunicacoesIsoladas : Bool) : Bool :=
  estruturaIndependente && resistenciaFogoCumpre && comunicacoesIsoladas

/-- Inner communication between two buildings or parts. -/
inductive Comunicacao
  | nenhuma | soCamaraCortaFogo | outra
  deriving DecidableEq

/-- Two buildings, or two parts of one building with a common structure. -/
structure Par where
  estruturasIndependentes : Bool
  comunicacao : Comunicacao
  resistenciaFogoCumpre : Bool
  /-- One part depends on the other to meet the evacuation rules. -/
  dependemParaEvacuar : Bool

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 19 (vigor 2020-08-01). Independent buildings; with a common structure, neither part may depend on the other for evacuation. -/
def edificiosIndependentes (p : Par) : Bool :=
  p.comunicacao != .outra && p.resistenciaFogoCumpre && (p.estruturasIndependentes || !p.dependemParaEvacuar)

/-- Evacuation dependence only defeats independence when the structure is common. -/
theorem dependencia_evacuacao (p : Par) (h : edificiosIndependentes p = true) (hd : p.dependemParaEvacuar = true) :
    p.estruturasIndependentes = true := by
  simp [edificiosIndependentes, hd] at h
  exact h.2

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 20 (vigor 2020-08-01). Isolated building: every facing façade at 8 m or more, or compliance with RT-SCIE 7 n.º 8 a). `distancias` are those to the façades of other buildings that face it. -/
def edificioIsolado (distancias : List Nat) (cumpre7n8a : Bool) : Bool :=
  distancias.all (fun d => decide (8000 ≤ d)) || cumpre7n8a

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 24 (vigor 2020-08-01). Isolable stage space; a stage, if it has one ("podendo"), has more than 9 m of headroom. -/
def espacoCenicoIsolavel (fechadoCoberto exibicaoPublica isolavelEmIncendio : Bool) (peDireitoPalco : Option Nat) : Bool :=
  fechadoCoberto && exibicaoPublica && isolavelEmIncendio &&
    (match peDireitoPalco with | none => true | some h => decide (9000 < h))

/-! ## Anexo I, art. 1 — storage, parking, gares, pátios, condominium rooms -/

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 7 (vigor 2020-08-01). Storage room of a condominium unit: confined, ventilated, under 100 m³, only for the belongings of one unit. -/
def arrecadacaoCondominos (confinadoVentilado soArrumosDeUmaFracao : Bool) (volume : Nat) : Bool :=
  confinadoVentilado && soArrumosDeUmaFracao && decide (volume < 100000)

/-- Access to a box. -/
inductive AcessoBox
  | aberto
  /-- `combate`: a fire inside can easily be fought without opening it. -/
  | fechado (combate : Bool)

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 9 (vigor 2020-08-01). Box in a covered car park: one or two vehicles or trailers only, at most 50 m², full-height walls without openings, direct access. -/
def eBox (emParqueCoberto exclusivo paredesAlturaPisoSemAberturas : Bool) (veiculos area : Nat) (a : AcessoBox) : Bool :=
  emParqueCoberto && exclusivo && paredesAlturaPisoSemAberturas &&
  decide (1 ≤ veiculos ∧ veiculos ≤ 2) && decide (area ≤ 5000) &&
  (match a with | .aberto => true | .fechado c => c)

/-- Covered parking by size. -/
inductive EstacionamentoCoberto
  | individual | coletivo
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.ºs 28 and 29 (vigor 2020-08-01). Covered parking is individual up to 50 m² and collective above. -/
def estacionamentoCoberto (area : Nat) : EstacionamentoCoberto :=
  if area ≤ 5000 then .individual else .coletivo

/-- A car park outside the public road. `compartimentos`: for each parking fire compartment, the area of the permanent
openings in the outer walls and the area of those walls. -/
structure Parque where
  coberto : Bool
  temBoxes : Bool
  compartimentos : List (Nat × Nat)

/-- Kinds of car park. -/
inductive TipoParque
  | arLivre | aberto | fechado
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.ºs 43, 46 and 47 (vigor 2020-08-01). Without a roof it is open-air; covered it is open when it has no boxes and permanent openings over 25 % of the walls in every compartment, otherwise closed. -/
def tipoParque (p : Parque) : TipoParque :=
  if p.coberto = false then .arLivre
  else if p.temBoxes = false ∧ p.compartimentos.all (fun c => decide (25 * c.2 < 100 * c.1)) = true then .aberto
  else .fechado

/-- A single box makes a covered car park closed, however large its openings. -/
theorem boxes_fecham (p : Parque) (hc : p.coberto = true) (hb : p.temBoxes = true) : tipoParque p = .fechado := by
  simp [tipoParque, hc, hb]

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 45 (vigor 2020-08-01). Car park with split levels: each floor has two or more communicating levels, differing by at most half the storey height. Each floor is given by its levels and storey height. -/
def pisosDesnivelados (comunicamEntreSi : Bool) (pisos : List (List Nat × Nat)) : Bool :=
  comunicamEntreSi && pisos.all (fun p => decide (2 ≤ p.1.eraseDups.length) &&
    p.1.all (fun a => p.1.all (fun b => decide (2 * (a - b) ≤ p.2))))

/-- A space of a gare. `fachadas`: for each long façade, the surface in contact with open air and the total surface. -/
structure EspacoGare where
  abaixoDoPlano : Bool
  fachadas : List (Nat × Nat)
  totalmenteCoberta : Bool

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 35 (vigor 2020-08-01). The three cumulative conditions of an underground gare. -/
def condicoesSubterranea (e : EspacoGare) : Bool :=
  e.abaixoDoPlano && e.fachadas.all (fun f => decide (2 * f.1 < f.2)) && e.totalmenteCoberta

/-- Kinds of gare. -/
inductive TipoGare
  | superficie | mista | subterranea
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.ºs 33, 34 and 35 (vigor 2020-08-01). Surface gare if no space meets the conditions, mixed if only some do, underground if all do. -/
def tipoGare (es : List EspacoGare) : TipoGare :=
  if es.any condicoesSubterranea = false then .superficie
  else if es.all condicoesSubterranea then .subterranea
  else .mista

/-- A pátio interior: smallest horizontal dimension, height (level of the floor of the last used storey facing the void
minus that of the access atrium), roof, and whether some storey is permanently open to the void. -/
structure Patio where
  menorDimensao : Nat
  altura : Nat
  coberto : Bool
  algumPisoAberto : Bool

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 49 (vigor 2020-08-01). Height of the pátio between the level of the access atrium and the floor of the last used storey facing it. -/
def alturaPatio (cotaAtrio cotaUltimoPiso : Nat) : Nat := cotaUltimoPiso - cotaAtrio

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 49 (vigor 2020-08-01). The void is a pátio interior when its smallest horizontal dimension is less than its height. -/
def EPatioInterior (p : Patio) : Prop := p.menorDimensao < p.altura

/-- What the smallest dimension of a pátio is measured between. -/
inductive MedidaPatio
  /-- a) edges of the gallery slabs. -/
  | toposDasLajes
  /-- b) vertical façade elements. -/
  | elementosFachada
  /-- c) slab edges and vertical elements. -/
  | toposEElementos
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 49 a), b), c) (vigor 2020-08-01). Measuring points of the smallest dimension, from which sides are open and whether the pátio is covered. The text gives none for an uncovered, fully closed one. -/
def medidaPatio (coberto ladoAAberto ladoBAberto : Bool) : Option MedidaPatio :=
  match ladoAAberto, ladoBAberto with
  | true, true => some .toposDasLajes
  | false, false => if coberto then some .elementosFachada else none
  | _, _ => some .toposEElementos

/-- RT-SCIE 19 n.º 1 a) i), for a pátio up to 7 m high: the inscribed cylinder has a diameter of at least the height, and
of at least 4 m. Branch ii) is missing from the DB. -/
def CilindroAte7m (p : Patio) (diametro : Nat) : Prop :=
  p.altura ≤ 7000 ∧ p.altura ≤ diametro ∧ 4000 ≤ diametro

/-- Finding that depends on the reading: if the two heights are the same, a void that is a pátio
interior by n.º 49 never meets RT-SCIE 19 n.º 1 a) i), because an inscribed cylinder is no wider
than the smallest horizontal dimension. No defect if «respectiva altura» is the physical height of
the void. -/
theorem patio_ate_7m_impossivel (p : Patio) (d : Nat) (hp : EPatioInterior p) (inscrito : d ≤ p.menorDimensao) :
    ¬ CilindroAte7m p d := by
  unfold EPatioInterior at hp
  unfold CilindroAte7m
  omega

/-- Source: Portaria 1532/2008 [anexo2] art. 1 n.º 61 (vigor 2020-08-01). A condominium room may occasionally serve for parties if no food is cooked there and its occupancy does not exceed 200. -/
def salaCondominioPodeFestas (reservadaAReunioes esporadico confecaoDeComida : Bool) (efetivo : Nat) : Bool :=
  reservadaAReunioes && esporadico && !confecaoDeComida && decide (efetivo ≤ 200)

/-! ## Anexo I, art. 4 — evacuation -/

/-- Source: Portaria 1532/2008 [anexo2] art. 4 n.º 13 a), b), c) (vigor 1900-01-01). Width of `n` UP: 0,9 m for one, 1,4 m for two, 0,6 m each for more than two. -/
def larguraUP (n : Nat) : Nat :=
  if n = 0 then 0 else if n = 1 then 900 else if n = 2 then 1400 else n * 600

/-- Source: Portaria 1532/2008 [anexo2] art. 4 n.º 13 (vigor 1900-01-01). Number of UP in a clear width, rounded down to a whole number. -/
def up (largura : Nat) : Nat :=
  if largura < 900 then 0 else if largura < 1400 then 1 else if largura < 1800 then 2 else largura / 600

/-- A width counts as at least `n` UP exactly when it reaches the metric width of `n` UP. -/
theorem up_correspondencia (n w : Nat) (hn : 1 ≤ n) : n ≤ up w ↔ larguraUP n ≤ w := by
  unfold up larguraUP
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- The other reading of "arredondada por defeito", applied to the metres, makes one UP 0 m and two UP 1 m. -/
theorem metros_por_defeito_absurdo : larguraUP 1 / 1000 = 0 ∧ larguraUP 2 / 1000 = 1 := by decide

/-- The third UP costs 0,4 m and not 0,6 m, less than any other. -/
theorem terceira_up_mais_barata (n : Nat) : 400 ≤ larguraUP (n + 1) - larguraUP n ∧
    (larguraUP (n + 1) - larguraUP n = 400 ↔ n = 2) := by
  unfold larguraUP
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;> omega

/-- Source: Portaria 1532/2008 [anexo2] art. 4 n.º 11 (vigor 1900-01-01). Two exits are distinct from a point when the paths to them diverge by more than 45º in plan. -/
def saidasDistintas (angulo : Nat) : Bool := decide (450 < angulo)

/-- Source: Portaria 1532/2008 [anexo2] art. 4 n.º 7 (vigor 1900-01-01). A point is in impasse when it has a single exit, or only exits of which no two are distinct. `ang` is the divergence of the paths (0 for the same exit). -/
def impassePonto {α : Type} (ang : α → α → Nat) (saidas : List α) : Bool :=
  !saidas.isEmpty && saidas.all (fun a => saidas.all (fun b => !saidasDistintas (ang a b)))

/-- How the impasse distance is measured. -/
inductive MedicaoImpasse
  | eixoDosCaminhosEvidenciados | contornandoMobiliarioFixo | emLinha
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo2] art. 4 n.º 7 (vigor 1900-01-01). Along the axis of the marked paths when required, else taking fixed equipment and furniture into account, else in a straight line. -/
def medicaoImpasse (caminhosEvidenciadosExigidos haMobiliarioFixo : Bool) : MedicaoImpasse :=
  if caminhosEvidenciadosExigidos then .eixoDosCaminhosEvidenciados
  else if haMobiliarioFixo then .contornandoMobiliarioFixo else .emLinha

/-- Source: Portaria 1532/2008 [anexo2] art. 4 n.º 7 (vigor 1900-01-01). Impasse distance: to the only exit, or to the nearest of the non-distinct ones; `none` when the point is not in impasse. -/
def distanciaImpassePonto {α : Type} (ang : α → α → Nat) (dist : α → Nat) : List α → Option Nat
  | [] => none
  | s :: ss => if impassePonto ang (s :: ss) then some (ss.foldr (fun x m => min (dist x) m) (dist s)) else none

/-- Opening a further exit never creates an impasse at a point that had an exit and was not in one. -/
theorem nova_saida_nao_cria_impasse {α : Type} (ang : α → α → Nat) (s : α) (ss : List α) (hne : ss ≠ [])
    (h : impassePonto ang ss = false) : impassePonto ang (s :: ss) = false := by
  cases hc : impassePonto ang (s :: ss) with
  | false => rfl
  | true =>
    exfalso
    have : impassePonto ang ss = true := by
      simp only [impassePonto, Bool.and_eq_true, List.all_eq_true] at hc ⊢
      refine ⟨by cases ss <;> simp_all, ?_⟩
      intro a ha b hb
      exact hc.2 a (List.mem_cons_of_mem _ ha) b (List.mem_cons_of_mem _ hb)
    rw [h] at this
    exact Bool.noConfusion this

/-- Not being distinct does not carry over from pair to pair: exits at 0º, 30º and 60º are not distinct from their
neighbours, yet the outer two are distinct and the point is not in impasse. -/
theorem nao_distintas_nao_transitiva :
    let ang : Nat → Nat → Nat := fun a b => (a - b) + (b - a)
    impassePonto ang [0, 300] = true ∧ impassePonto ang [300, 600] = true ∧ impassePonto ang [0, 300, 600] = false := by
  decide

/-- Impasse of a horizontal way. -/
inductive ImpasseVia
  | total | parcial
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo2] art. 4 n.º 8 (vigor 1900-01-01). Kind and length of the impasse of a horizontal way from a point with a single direction of escape. Each stretch has its length along the axis and the number of alternatives where it ends; the last one ends at the exit. Partial when a junction offers two or more alternatives, total when none does before the exit. -/
def impasseVia : List (Nat × Nat) → ImpasseVia × Nat
  | [] => (.total, 0)
  | (c, alternativas) :: r =>
    if 2 ≤ alternativas then (.parcial, c) else ((impasseVia r).1, c + (impasseVia r).2)

/-- Source: Portaria 1532/2008 [anexo2] art. 4 n.º 4 (vigor 1900-01-01). Evacuation distance: length of the path up to the first protected way, safety zone or refuge zone; `none` if it never reaches one. -/
def distanciaEvacuacao : List (Nat × Bool) → Option Nat
  | [] => none
  | (c, chega) :: r => if chega then some c else (distanciaEvacuacao r).map (c + ·)

/-- Purpose of an electrical installation in a protected way. -/
inductive FimEletrico
  | iluminacaoDaVia | detecaoDeIncendios | comandoDeSeguranca | comunicacoesTensaoReduzida | outro
  deriving DecidableEq

/-- What may run through a protected evacuation way. -/
inductive Conteudo
  | ducto (protegido : Bool)
  | acessoADucto
  | gasCombustivelOuComburente
  | liquidoCombustivel
  | instalacaoEletrica (fim : FimEletrico)
  | aguaDeCombateAIncendios
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo2] art. 4 n.º 17 (vigor 1900-01-01). What a protected way may contain: no unprotected ducts, no access to ducts, no fuel or oxidiser pipes, no electrical installations except the listed ones; firefighting water pipes are allowed. -/
def admitidoEmViaProtegida : Conteudo → Bool
  | .ducto protegido => protegido
  | .acessoADucto => false
  | .gasCombustivelOuComburente => false
  | .liquidoCombustivel => false
  | .instalacaoEletrica fim => fim != .outro
  | .aguaDeCombateAIncendios => true

/-- Source: Portaria 1532/2008 [anexo2] art. 4 n.º 17 (vigor 1900-01-01). Protected way: protects its users from gas, smoke and fire for as long as needed, linings of the required reaction to fire, and no forbidden content. -/
def viaProtegida (protegeDuranteEvacuacao revestimentosConformes : Bool) (conteudo : List Conteudo) : Bool :=
  protegeDuranteEvacuacao && revestimentosConformes && conteudo.all admitidoEmViaProtegida

/-! ## Anexo I, art. 7 — smoke control -/

/-- Source: Portaria 1532/2008 [anexo2] art. 7 n.º 1 (vigor 1900-01-01). Useful area of a vent (in thousandths of the unit): geometric area times a construction factor, in thousandths, found by testing and below one; `none` if the factor is not below one. -/
def areaUtilExutor (areaGeometrica fatorMil : Nat) : Option Nat :=
  if fatorMil < 1000 then some (areaGeometrica * fatorMil) else none

/-- A room or covered evacuation way: largest and smallest headroom to the real ceiling and, if there is one, to the false
ceiling with its openings and the filling of the space above it. -/
structure TetoFalso where
  maior : Nat
  menor : Nat
  areaAberturas : Nat
  areaTotal : Nat
  volumePreenchido : Nat
  volumeEntreTetos : Nat

/-- Source: Portaria 1532/2008 [anexo2] art. 7 n.º 8 (vigor 1900-01-01). A false ceiling counts only if its openings are under 40 % of its area, or the space above it is filled in more than 50 % of its volume. -/
def tetoFalsoConta (t : TetoFalso) : Bool :=
  decide (100 * t.areaAberturas < 40 * t.areaTotal) || decide (50 * t.volumeEntreTetos < 100 * t.volumePreenchido)

/-- Source: Portaria 1532/2008 [anexo2] art. 7 n.º 8 (vigor 1900-01-01). Twice the reference headroom (the mean of the largest and the smallest), measured to the false ceiling when that counts. -/
def dobroPeDireitoReferencia (maiorReal menorReal : Nat) (falso : Option TetoFalso) : Nat :=
  match falso with
  | some t => if tetoFalsoConta t then t.maior + t.menor else maiorReal + menorReal
  | none => maiorReal + menorReal

/-- A false ceiling hung below the real one can only lower the reference headroom. -/
theorem teto_falso_nunca_sobe (a b : Nat) (t : TetoFalso) (h1 : t.maior ≤ a) (h2 : t.menor ≤ b) :
    dobroPeDireitoReferencia a b (some t) ≤ dobroPeDireitoReferencia a b none := by
  simp only [dobroPeDireitoReferencia]
  split <;> omega

/-- Source: Portaria 1532/2008 [anexo2] art. 7 n.º 11 (vigor 1900-01-01). Height of the smoke-free zone: up to the underside of the smoke curtains hung from the ceiling or, without them, of the lintels of the wall openings. -/
def alturaLivreDeFumo (faceInferiorPaineis : Option Nat) (faceInferiorLinteis : Nat) : Nat :=
  faceInferiorPaineis.getD faceInferiorLinteis

/-- Source: Portaria 1532/2008 [anexo2] art. 7 n.º 10 (vigor 1900-01-01). Depth of the smoke zone: from the smoke-free zone to the roof or ceiling. -/
def alturaZonaEnfumada (teto : Nat) (paineis : Option Nat) (linteis : Nat) : Nat :=
  teto - alturaLivreDeFumo paineis linteis

/-! ## Anexo II — itinerant or provisional enclosures -/

/-- Risk categories. -/
inductive Categoria
  | primeira | segunda | terceira | quarta
  deriving DecidableEq

/-- An itinerant or provisional enclosure: covered or open-air, with or without seats for the public (anexo3 2 n.º 2). -/
structure Recinto where
  coberto : Bool
  lugaresSentados : Bool
  categoria : Categoria

/-- The class "cobertos ou com lugares sentados para o público"; its complement is "ao ar livre sem lugares sentados para
o público". -/
def Recinto.cobertoOuSentado (r : Recinto) : Bool := r.coberto || r.lugaresSentados

/-! ### Art. 3 — access ways -/

/-- An access way. Curvature is measured at the axis; axle loads are those it can bear, in kN. `distSaidas`: distance from
where rescue vehicles can park on it to each exit of the enclosure. -/
structure Via where
  larguraUtil : Nat
  alturaUtil : Nat
  raioCurvatura : Nat
  inclinacao : Nat
  cargaDianteira : Nat
  cargaTraseira : Nat
  distSaidas : List Nat

/-- Source: Portaria 1532/2008 [anexo3] art. 3 n.º 1 a) (vigor 2020-08-01). Characteristics of RT-SCIE 4 n.º 3: 3,5 m wide, 4 m high, 11 m radius, at most 15 % slope, bearing 130 kN (40 front, 90 rear). -/
def viaConforme (v : Via) : Bool :=
  decide (3500 ≤ v.larguraUtil) && decide (4000 ≤ v.alturaUtil) && decide (11000 ≤ v.raioCurvatura) &&
  decide (v.inclinacao ≤ 150) && decide (40 ≤ v.cargaDianteira) && decide (90 ≤ v.cargaTraseira)

/-- Two readings of "a uma distância não superior a 30 m das saídas do recinto". -/
inductive LeituraSaidas
  | todas | peloMenosUma
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo3] art. 3 n.º 1 b) (vigor 2020-08-01). The way lets rescue vehicles park no more than 30 m from the exits. -/
def estacionaA30m (l : LeituraSaidas) (v : Via) : Bool :=
  match l with
  | .todas => v.distSaidas.all (fun d => decide (d ≤ 30000))
  | .peloMenosUma => v.distSaidas.any (fun d => decide (d ≤ 30000))

/-- Source: Portaria 1532/2008 [anexo3] art. 3 n.º 1 (vigor 2020-08-01). Access: every way has the characteristics of a); at least `numero` ways reach the width `largura` of quadro I (values missing from the DB); and at least `numero` ways allow parking within 30 m. -/
def viasDeAcessoConformes (l : LeituraSaidas) (numero largura : Nat) (vias : List Via) : Bool :=
  vias.all viaConforme &&
  decide (numero ≤ (vias.filter (fun v => decide (largura ≤ v.larguraUtil))).length) &&
  decide (numero ≤ (vias.filter (estacionaA30m l)).length)

/-- With at least one exit, reading "das saídas" as all of them is the stricter reading. -/
theorem leitura_saidas (v : Via) (h : v.distSaidas ≠ []) (ht : estacionaA30m .todas v = true) :
    estacionaA30m .peloMenosUma v = true := by
  simp only [estacionaA30m, List.all_eq_true, List.any_eq_true] at ht ⊢
  cases hd : v.distSaidas with
  | nil => exact absurd hd h
  | cons d ds => exact ⟨d, by simp, ht d (by simp [hd])⟩

/-- A rescue corridor. -/
structure Corredor where
  comprimento : Nat
  larguraUtil : Nat
  alturaUtil : Nat
  permanentementeLivre : Bool
  /-- The space needed by support equipment and the fixing of structural elements is kept apart from it. -/
  espacoEquipamentosSalvaguardado : Bool

/-- Source: Portaria 1532/2008 [anexo3] art. 3 n.º 2 (vigor 2020-08-01). Corridor of RT-SCIE 4 n.º 6: at least half the perimeter long, 3,5 m wide and 4 m high, permanently clear. -/
def corredorConforme (perimetro : Nat) (c : Corredor) : Bool :=
  decide (perimetro ≤ 2 * c.comprimento) && decide (3500 ≤ c.larguraUtil) && decide (4000 ≤ c.alturaUtil) &&
  c.permanentementeLivre && c.espacoEquipamentosSalvaguardado

/-- Source: Portaria 1532/2008 [anexo3] art. 3 n.º 2 (vigor 2020-08-01). Anexo II requires the corridor only in covered or seated enclosures. -/
def corredorExigidoAnexoII (r : Recinto) : Bool := r.cobertoOuSentado

/-- RT-SCIE 4 n.º 6 requires the corridor "nas situações a que se refere o número anterior", and n.º 5 covers "espaços
itinerantes ou provisórios e recintos ao ar livre": every itinerant or provisional enclosure. -/
def corredorExigidoRT (_ : Recinto) : Bool := true

/-- Finding that depends on the reading: if RT-SCIE 4 n.º 6 also applies to itinerant or provisional
enclosures, the two rules on the corridor disagree exactly for open-air enclosures without seats. No
defect if Anexo II is the special rule, or if n.º 5 covers only permanent enclosures. -/
theorem corredor_conflito (r : Recinto) :
    corredorExigidoRT r ≠ corredorExigidoAnexoII r ↔ r.coberto = false ∧ r.lugaresSentados = false := by
  rcases r with ⟨c, l, k⟩
  cases c <;> cases l <;> simp [corredorExigidoRT, corredorExigidoAnexoII, Recinto.cobertoOuSentado]

/-! ### Art. 5 — water -/

/-- Water supply of an enclosure. `hidrantes`: distances of the outdoor hydrants installed next to the access ways. -/
structure Agua where
  hidrantes : List Nat
  /-- Installing conforming hydrants in time is possible. -/
  instalacaoAtempadaPossivel : Bool
  outroTipoDeHidrante : Bool
  /-- A fire engine of the local fire brigade stays, with its crew, for the whole time the enclosure is open to the public. -/
  viaturaComGuarnicaoTodoOPeriodo : Bool

/-- Source: Portaria 1532/2008 [anexo3] art. 5 n.º 1 (vigor 2020-08-01). An outdoor hydrant next to the access ways, no further than quadro II allows (`distMax`, missing from the DB). -/
def hidranteNasCondicoes (distMax : Nat) (a : Agua) : Bool := a.hidrantes.any (fun d => decide (d ≤ distMax))

/-- Source: Portaria 1532/2008 [anexo3] art. 5 n.º 2 (vigor 2020-08-01). Alternatives are admissible in an enclosure set up in one place for no more than six months, when there are no such hydrants or they cannot be installed in time. -/
def alternativaAdmissivel (inicio fim : Date) (distMax : Nat) (a : Agua) : Bool :=
  decide (fim ≤ addMonths inicio 6) && (!hidranteNasCondicoes distMax a || !a.instalacaoAtempadaPossivel)

/-- Source: Portaria 1532/2008 [anexo3] art. 5 n.ºs 1 and 2 (vigor 2020-08-01). Water rule: none for the 1st risk category; otherwise a conforming hydrant or, where admissible, another type of hydrant or a crewed fire engine. -/
def aguaConforme (r : Recinto) (inicio fim : Date) (distMax : Nat) (a : Agua) : Bool :=
  decide (r.categoria = .primeira) || hidranteNasCondicoes distMax a ||
  (alternativaAdmissivel inicio fim distMax a && (a.outroTipoDeHidrante || a.viaturaComGuarnicaoTodoOPeriodo))

/-- Up to six months, the second ground of n.º 2 ("ou não for possível a sua instalação atempada") is never needed: the mere
lack of conforming hydrants opens the alternatives, even where they could have been installed. -/
theorem alternativa_basta_nao_existirem (r : Recinto) (inicio fim : Date) (distMax : Nat) (a : Agua)
    (hr : r.categoria ≠ .primeira) (hp : fim ≤ addMonths inicio 6) :
    aguaConforme r inicio fim distMax a =
      (hidranteNasCondicoes distMax a || a.outroTipoDeHidrante || a.viaturaComGuarnicaoTodoOPeriodo) := by
  unfold aguaConforme alternativaAdmissivel
  cases hidranteNasCondicoes distMax a <;> simp [hr, hp]

/-! ### Art. 14 — width of exits and evacuation paths -/

/-- Source: Portaria 1532/2008 [anexo3] art. 14 n.º 1 b) and c) (vigor 2020-08-01). Minimum UP of each exit and evacuation path: two from 200 people when covered or seated, from 600 when open-air without seats; below that these alíneas set no minimum. -/
def minimoUP (r : Recinto) (efetivo : Nat) : Nat :=
  if r.cobertoOuSentado then (if 200 ≤ efetivo then 2 else 0)
  else (if 600 ≤ efetivo then 2 else 0)

/-- Source: Portaria 1532/2008 [anexo3] art. 14 n.º 1 d) (vigor 2020-08-01). UP credited to an exit: where there is a door wider than 1 UP, a 5 % tolerance on the minimum widths (RT-SCIE 56 n.º 6) applies. -/
def upDaSaida (comPorta : Bool) (largura : Nat) : Nat :=
  if comPorta ∧ larguraUP 1 < largura then up (largura * 100 / 95) else up largura

/-- Source: Portaria 1532/2008 [anexo3] art. 14 n.ºs 2 and 3 (vigor 2020-08-01). Total UP required for the occupancy: quadro XXXI when covered or seated, quadro XXXII when open-air without seats. -/
def upExigidas (quadroXXXI quadroXXXII : Nat → Nat) (r : Recinto) (efetivo : Nat) : Nat :=
  if r.cobertoOuSentado then quadroXXXI efetivo else quadroXXXII efetivo

/-- Source: Portaria 1532/2008 [anexo3] art. 14 (vigor 2020-08-01). Widths of exits (door or not, width) and evacuation paths: each reaches the minimum of n.º 1, and both sets reach the total of the applicable quadro. -/
def largurasConformes (quadroXXXI quadroXXXII : Nat → Nat) (r : Recinto) (efetivo : Nat)
    (saidas : List (Bool × Nat)) (caminhos : List Nat) : Bool :=
  saidas.all (fun s => decide (minimoUP r efetivo ≤ upDaSaida s.1 s.2)) &&
  caminhos.all (fun c => decide (minimoUP r efetivo ≤ up c)) &&
  decide (upExigidas quadroXXXI quadroXXXII r efetivo ≤ (saidas.map (fun s => upDaSaida s.1 s.2)).sum) &&
  decide (upExigidas quadroXXXI quadroXXXII r efetivo ≤ (caminhos.map up).sum)

/-- What the tolerance means: a door wider than 0,9 m counts as `n` UP from 95 % of their width. -/
theorem tolerancia_porta (n w : Nat) (hn : 1 ≤ n) (hw : 900 < w) :
    n ≤ upDaSaida true w ↔ 95 * larguraUP n ≤ 100 * w := by
  have h1 : upDaSaida true w = up (w * 100 / 95) := by
    unfold upDaSaida
    rw [if_pos ⟨rfl, hw⟩]
  rw [h1, up_correspondencia n _ hn, Nat.le_div_iff_mul_le (by decide)]
  omega

/-- A door 1,33 m wide meets a minimum of 2 UP, although an evacuation path of the same width counts as 1 UP. -/
theorem porta_1330 : upDaSaida true 1330 = 2 ∧ upDaSaida true 1329 = 1 ∧ up 1330 = 1 := by decide

/-- The minimum of 2 UP differs between the two kinds of enclosure exactly from 200 to 599 people. -/
theorem minimo_difere (r s : Recinto) (e : Nat) (hr : r.cobertoOuSentado = true) (hs : s.cobertoOuSentado = false) :
    minimoUP r e ≠ minimoUP s e ↔ 200 ≤ e ∧ e < 600 := by
  simp only [minimoUP, hr, hs]
  by_cases h1 : 200 ≤ e <;> by_cases h2 : 600 ≤ e <;> simp [h1, h2] <;> omega

/-! ### Art. 19 — central sources of emergency power -/

/-- Source: Portaria 1532/2008 [anexo3] art. 19 n.º 1 (vigor 2020-08-01). Central emergency power is required in covered or seated enclosures of the 3rd or 4th category, or with pressurised inflatable structures in any category, if they have installations that must work in a fire and lighting of the enclosure is planned. -/
def fonteCentralExigida (r : Recinto) (insuflavelPressurizado instalacoesAGarantirEmIncendio iluminacaoPrevista : Bool) : Bool :=
  r.cobertoOuSentado && (decide (r.categoria = .terceira) || decide (r.categoria = .quarta) || insuflavelPressurizado) &&
  instalacoesAGarantirEmIncendio && iluminacaoPrevista

/-- A central emergency power source: automatic start, its time in seconds after the public supply fails, and compliance
with RT-SCIE 72 n.ºs 4 to 7. -/
structure FonteCentral where
  arranqueAutomatico : Bool
  segundosArranque : Nat
  cumpre72n4a7 : Bool

/-- Source: Portaria 1532/2008 [anexo3] art. 19 n.ºs 1 and 2 (vigor 2020-08-01). Where required, there are central sources, all starting automatically within 15 seconds and meeting RT-SCIE 72 n.ºs 4 to 7. -/
def energiaConforme (r : Recinto) (insuflavel instalacoes iluminacao : Bool) (fontes : List FonteCentral) : Bool :=
  !fonteCentralExigida r insuflavel instalacoes iluminacao ||
  (!fontes.isEmpty && fontes.all (fun f => f.arranqueAutomatico && decide (f.segundosArranque ≤ 15) && f.cumpre72n4a7))

/-- The category only matters without pressurised inflatable structures. -/
theorem insuflavel_qualquer_categoria (r : Recinto) (k : Categoria) (i l : Bool) :
    fonteCentralExigida { r with categoria := k } true i l = fonteCentralExigida r true i l := by
  simp [fonteCentralExigida, Recinto.cobertoOuSentado]

/-! ### Art. 25 — signs -/

/-- A fixing or bracing cable: height, whether signalled, whether protected by a covering. -/
structure Cabo where
  altura : Nat
  sinalizado : Bool
  protegido : Bool

/-- Source: Portaria 1532/2008 [anexo3] art. 25 n.º 2 (vigor 2020-08-01). Cables lower than 2 m are signalled or covered so as not to hinder evacuation. -/
def caboConforme (c : Cabo) : Bool := decide (2000 ≤ c.altura) || c.sinalizado || c.protegido

/-- A strip marking an exit on one side of it. -/
structure Faixa where
  contrastante : Bool
  largura : Nat

/-- Source: Portaria 1532/2008 [anexo3] art. 25 n.º 3 (vigor 2020-08-01). Each exit is marked inside and outside with strips contrasting with the background and at least 0,2 m wide. -/
def saidaAssinalada (interior exterior : Option Faixa) : Bool :=
  let ok := fun (f : Option Faixa) => match f with
    | some f => f.contrastante && decide (200 ≤ f.largura)
    | none => false
  ok interior && ok exterior

/-- Source: Portaria 1532/2008 [anexo3] art. 25 (vigor 2020-08-01). Signs: RT-SCIE 108 to 111 only in covered or seated enclosures; the rules on cables and exits in all. -/
def sinalizacaoConforme (r : Recinto) (cumpre108a111 : Bool) (cabos : List Cabo)
    (saidas : List (Option Faixa × Option Faixa)) : Bool :=
  (!r.cobertoOuSentado || cumpre108a111) && cabos.all caboConforme && saidas.all (fun s => saidaAssinalada s.1 s.2)

/-! ### Art. 32 — update of the self-protection measures -/

/-- Who receives the update. -/
inductive Entidade
  | municipio | anepc
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo3] art. 32 n.º 2 (vigor 2020-08-01). The municipality for the 1st category, ANEPC for the others. -/
def destinatario : Categoria → Entidade
  | .primeira => .municipio
  | _ => .anepc

/-- An update after a change of place. -/
structure Atualizacao where
  contactosDeEmergencia : Bool
  /-- Location and layout plans, in the conditions of anexo3 31 n.º 9. -/
  plantasLocalizacaoEImplantacao : Bool
  outrasInformacoesRelevantes : Bool
  comunicadaA : Entidade
  comunicadaEm : Date

/-- Source: Portaria 1532/2008 [anexo3] art. 32 n.ºs 1 and 2 (vigor 2020-08-01). Whenever the location of an itinerant enclosure changes, those responsible update contacts, plans and other relevant information and communicate it to the competent body at least eight days before it opens. -/
def atualizacaoConforme (itinerante localizacaoAlterada : Bool) (k : Categoria) (abertura : Date)
    (a : Option Atualizacao) : Bool :=
  !(itinerante && localizacaoAlterada) ||
  match a with
  | none => false
  | some a => a.contactosDeEmergencia && a.plantasLocalizacaoEImplantacao && a.outrasInformacoesRelevantes &&
      decide (a.comunicadaA = destinatario k) && decide (a.comunicadaEm.toDays + 8 ≤ abertura.toDays)

/-- Source: Portaria 1532/2008 [anexo3] art. 32 n.º 2 (vigor 2020-08-01). Fee due for the communication, given the fee `_taxa` of the original process: none. -/
def taxaAtualizacao (_taxa : Law.Cents) : Law.Cents := 0

end Law.Acts.Portaria_1532_2008.P009
