import Law.Common

/-!
# Fire-safety technical regulation (Portaria 1532/2008, annex): smoke control and means of intervention

## Articles formalized
136, 138, 141 to 145 (smoke-control installations: openings, ducts, passive and active smoke extraction),
149 (inner courtyards), 152 to 154 (rooms), 156 to 158 (horizontal escape routes), 160, 161 (stairs),
163 (extinguishers), 164 to 167 (hose reels), 169 (dry and wet risers), 173, 174 (sprinklers).

## Units
Lengths in mm, areas in cm² (1 m² = 10 000 cm²; mm² where said), air flows in ml/s (1 m³/s = 1 000 000 ml/s;
m³/h where said), water flows in ml/s (1 l/s = 1000), air speeds in mm/s, pressures in Pa (water: mbar).
With these units "1 m³/s por cada 100 m²" is exactly 1 ml/s per cm².

## Modelling choices and readings
* Each `conforme...` proposition collects the duties of the article for one installation. Judgments ("o mais baixo
  possível", "facilmente abertos", "devidamente sinalizado") and conformity with other articles or with EN norms are
  named `Bool` inputs.
* "da ordem de" (145.º, 158.º n.º 1) has no tolerance in the text; the tolerance is a parameter.
* "em regra", "em geral" (169.º n.º 4, 167.º n.º 4): a `Bool` input says whether a justified exception applies.
* A required value ("um caudal de", "1 m² de área útil") is read as a minimum, unless the text says "igual".
* 138.º n.º 1: class A1 is always required; protection by elements replaces the duct's own fire resistance.
  138.º n.º 2: "aquelas" are the smoke ducts themselves, not the other pipes in the shaft.
* 141.º a): the height limit belongs to openings in exterior walls; "confinando com locais amplamente arejados" is the
  alternative. 144.º n.º 1: the 1,8 m height qualifies the mouths ("ligadas a ventiladores"), not the fans.
* 165.º a): every point is within the hose length plus 5 m of some reel.
* 167.º n.º 1: half of an odd number of hose reels is rounded up. Flow and pressure are linked by Q = K·√P, which is
  what a coefficient in l/min·bar^0,5 means.
* 173.º n.º 1 a) with 18.º n.º 6: two readings, see section 12.

## Interactions shown
* `patio_alto_exige_detetor_a_meia_altura`: 134.º n.º 4 forbids passive extraction in covered courtyards above 12 m, so
  the mid-height detectors of 149.º n.º 6 a) can only ever concern active installations.
* `proporcao_157_fora_de_145`: the 1,3 ratio of 157.º n.º 4 b) puts supply at 76,9 % of extraction, not "da ordem de
  60 %" (145.º). 157.º is the special rule for horizontal escape routes, so it prevails there.
* `extintores_6L`: for 6-litre extinguishers the number of 163.º n.º 2 b) meets the volume of a) only between 400 and
  500 m² per floor.
* `duplicacao_literal_impossivel`, `duplicacao_util`: two readings of 173.º n.º 1 a).
* 161.º n.º 4 ("Em edifícios de grande altura ... podem ser realizadas por") is read as allowing those two methods only in
  buildings of great height; n.º 1 methods are allowed everywhere.
* 154.º n.º 5 c): the exception is to the stopping of supply in the affected compartment; the supply in adjacent ones (b))
  still applies.

## Findings
None. 174.º n.º 1 accepts five types of sprinkler system but n.º 2 fixes "os sistemas a utilizar referidos no artigo
anterior" as wet (or deluge for large stage boxes). If that covers every system of 173.º, compensatory ones included,
dry, alternate and pre-action systems can never be used (`tipos_aceites_sem_uso`). If it covers only those that 173.º
n.º 1 says "devem ser utilizados", n.º 1 and n.º 2 are consistent (`seco_compensatorio_so_na_leitura_restrita`). The text
supports both, so this is a reading, not a defect; `SistemaSprinklers.conforme` takes the reading as a parameter.

## Left out
* 154.º n.º 4 and n.º 5 d) (other ventilation systems may be used if they meet the same rules: no new condition);
  163.º n.º 3 a), b) (preferred positions); "preferencialmente iguais" in 152.º n.º 1; the final remark of 174.º n.º 1
  on local, partial or total coverage.
* Quadro XXXVII (174.º n.º 3 a)) is missing from the DB text ("ver documento original"); conformity is an input.
-/

namespace Law.Acts.Portaria_1532_2008.P004

/-- The twelve "utilizações-tipo" of DL 220/2008, 8.º. -/
inductive UT where
  | I | II | III | IV | V | VI | VII | VIII | IX | X | XI | XII
  deriving DecidableEq, Repr

/-- The risk classes of premises of DL 220/2008, 10.º. -/
inductive LocalRisco where
  | A | B | C | D | E | F
  deriving DecidableEq, Repr

/-! ## 1. Openings and ducts: 136, 138 -/

/-- A façade opening in a space: edges as heights above the floor. -/
structure VaoFachada where
  anguloAbertura : Nat
  base : Nat
  topo : Nat

/-- The opening lies wholly in the upper third of a space of height `h`. -/
def VaoFachada.noTercoSuperior (v : VaoFachada) (h : Nat) : Prop := 2 * h ≤ 3 * v.base ∧ v.topo ≤ h

/-- Source: Portaria 1532/2008 [anexo] art. 136 n.º 3 (vigor 1900-01-01). Façade openings that may be counted in a
smoke-control installation: they open more than 60º and, when meant for smoke exhaust, lie in the upper third. -/
def vaoConsideravel (v : VaoFachada) (paraEvacuacao : Bool) (alturaEspaco : Nat) : Prop :=
  60 < v.anguloAbertura ∧ (paraEvacuacao → v.noTercoSuperior alturaEspaco)

/-- Source: Portaria 1532/2008 [anexo] art. 136 n.os 1 a 3 (vigor 1900-01-01). Placing of the exterior air intakes
(sheltered from the smoke of the fire) and of the smoke outlets (rules for roof lights or for combustion exhaust
openings, as the case may be), with every façade opening used being one that may be counted. -/
structure Aberturas136 where
  alturaEspaco : Nat
  tomadasResguardadasDoFumo : Bool
  descargasConformesClaraboiasOuEscape : Bool
  /-- façade openings used, with `true` for smoke exhaust -/
  vaos : List (VaoFachada × Bool)

@[inherit_doc Aberturas136]
def Aberturas136.conforme (a : Aberturas136) : Prop :=
  a.tomadasResguardadasDoFumo ∧ a.descargasConformesClaraboiasOuEscape ∧
    ∀ v ∈ a.vaos, vaoConsideravel v.1 v.2 a.alturaEspaco

/-- A duct of a smoke-control installation. Fire resistance is the EI time in minutes. -/
structure Conduta where
  materialA1 : Bool
  ei : Nat
  /-- EI time of the elements that protect the duct (0 = none) -/
  eiProtecao : Nat
  /-- EI times required of the walls and floors it crosses -/
  eiAtravessados : List Nat
  emDuctoComOutrasInstalacoes : Bool
  /-- minutes of stability at the fan's operating conditions -/
  estabilidade : Nat
  /-- minutes required of the fans served, if it is a smoke-control duct with fans -/
  tempoVentiladores : Option Nat

/-- Source: Portaria 1532/2008 [anexo] art. 138 n.º 1 (vigor 2020-08-01). Required EI class of a duct: the greatest
of those required of the walls or floors crossed, never less than EI 15. -/
def eiExigido (atravessados : List Nat) : Nat := atravessados.foldl max 15

/-- Source: Portaria 1532/2008 [anexo] art. 138 n.os 1 a 3 (vigor 2020-08-01). Duct: class A1 material; required EI
class of its own or by protecting elements; it may share a shaft with other pipes or ducts only if it has that class
itself; smoke ducts stay stable for at least the time required of the fans they serve. -/
def Conduta.conforme (c : Conduta) : Prop :=
  c.materialA1 ∧
  (eiExigido c.eiAtravessados ≤ c.ei ∨ eiExigido c.eiAtravessados ≤ c.eiProtecao) ∧
  (c.emDuctoComOutrasInstalacoes → eiExigido c.eiAtravessados ≤ c.ei) ∧
  (∀ t ∈ c.tempoVentiladores, t ≤ c.estabilidade)

/-! ## 2. Passive smoke extraction: 141, 142 -/

/-- Means of admitting air for smoke extraction. -/
inductive MeioAdmissao where
  | vao (emParedeExterior : Bool) (topo : Nat) (confinaComLocalAmplamenteArejado : Bool)
  | boca (ligadaATomadaExterior : Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 141 (vigor 1900-01-01). Air admission: openings in exterior walls whose
upper edge is at most 1 m above the floor, or openings next to amply ventilated places; or mouths linked to exterior
intakes (through ducts or not). -/
def MeioAdmissao.admitido : MeioAdmissao → Prop
  | .vao ext topo confina => (ext ∧ topo ≤ 1000) ∨ confina
  | .boca ligada => ligada

/-- Means of exhausting smoke in passive installations. -/
inductive MeioEvacuacao where
  | vao (emParedeExterior : Bool) (base : Nat)
  | exutor
  | boca (base : Nat) (ligadaAAberturaExterior : Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 142 n.º 1 (vigor 1900-01-01). Smoke exhaust: exterior wall openings
with the lower edge at least 1,8 m above the floor, roof vents, or mouths at that height linked to exterior openings. -/
def MeioEvacuacao.admitido : MeioEvacuacao → Prop
  | .vao ext base => ext ∧ 1800 ≤ base
  | .exutor => True
  | .boca base ligada => 1800 ≤ base ∧ ligada

/-- A mouth served by a duct: cross dimensions (mm) and free area (cm²). -/
structure BocaServida where
  lado1 : Nat
  lado2 : Nat
  areaLivre : Nat

/-- Ratio between the cross dimensions not above two. -/
def relacaoAteDois (a b : Nat) : Prop := a ≤ 2 * b ∧ b ≤ 2 * a

/-- Calculation of the draught under 142.º n.os 4 and 5. Temperatures in ºC. -/
structure CalculoTiragem where
  tempFumo : Int
  tempExterior : Int
  velocidadeArExterior : Nat
  tiragemAssegurada : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 142 n.º 5 (vigor 1900-01-01). The calculation takes smoke at 70 ºC and the
outside air at 15 ºC and at zero speed. -/
def CalculoTiragem.valido (c : CalculoTiragem) : Prop :=
  c.tempFumo = 70 ∧ c.tempExterior = 15 ∧ c.velocidadeArExterior = 0

/-- Ducts of a passive smoke installation. -/
structure CondutasPassivas where
  seccao : Nat
  lado1 : Nat
  lado2 : Nat
  /-- mouths served, floor by floor -/
  bocasPorPiso : List (List BocaServida)
  /-- angle with the vertical (degrees) of each deviation of the vertical collecting duct -/
  desvios : List Nat
  /-- length of the horizontal branches to the collecting duct, floor by floor -/
  ramais : List Nat
  calculo : Option CalculoTiragem

/-- Source: Portaria 1532/2008 [anexo] art. 142 n.º 2 (vigor 1900-01-01). Section at least the sum of the free areas of
the mouths served on each floor; ratio of cross dimensions at most two, for the ducts and for the mouths. -/
def CondutasPassivas.n2 (c : CondutasPassivas) : Prop :=
  (∀ p ∈ c.bocasPorPiso, (p.map (·.areaLivre)).sum ≤ c.seccao) ∧
  relacaoAteDois c.lado1 c.lado2 ∧ ∀ p ∈ c.bocasPorPiso, ∀ b ∈ p, relacaoAteDois b.lado1 b.lado2

/-- Source: Portaria 1532/2008 [anexo] art. 142 n.º 3 (vigor 1900-01-01). Vertical collecting ducts have at most two
deviations, each at most 20º from the vertical. -/
def CondutasPassivas.n3 (c : CondutasPassivas) : Prop :=
  c.desvios.length ≤ 2 ∧ ∀ a ∈ c.desvios, a ≤ 20

/-- Source: Portaria 1532/2008 [anexo] art. 142 n.º 4 (vigor 1900-01-01). On each floor the horizontal branches do not
exceed 2 m, unless a calculation made under n.º 5 shows that the required draught is assured. -/
def CondutasPassivas.n4 (c : CondutasPassivas) : Prop :=
  (∀ r ∈ c.ramais, r ≤ 2000) ∨ ∃ k, c.calculo = some k ∧ k.valido ∧ k.tiragemAssegurada

/-! ## 3. Active smoke extraction: 143, 144, 145 -/

/-- Air admission for active smoke extraction. -/
inductive AdmissaoAtiva where
  | natural (aberturas : Aberturas136) (condutas : Option CondutasPassivas)
  /-- `topoBoca`: height of the highest part of the supply mouth -/
  | mecanica (topoBoca : Nat)

/-- Source: Portaria 1532/2008 [anexo] art. 143 n.os 1 a 4 (vigor 1900-01-01). Admission by natural means under 136.º,
its ducts (if any) meeting 142.º n.os 2, 3 and 4; or by mechanical supply mouths whose highest part is at most 1 m
above the floor. -/
def AdmissaoAtiva.conforme : AdmissaoAtiva → Prop
  | .natural a c => a.conforme ∧ ∀ d ∈ c, d.n2 ∧ d.n3 ∧ d.n4
  | .mecanica topo => topo ≤ 1000

/-- Source: Portaria 1532/2008 [anexo] art. 144 n.º 3 (vigor 1900-01-01). Minutes during which the extraction fans must
withstand smoke at 400 ºC: 60 in buildings up to 28 m high, 120 above 28 m or on buried floors. -/
def tempoVentilador (alturaEdificio : Nat) (pisoEnterrado : Bool) : Nat :=
  if 28000 < alturaEdificio ∨ pisoEnterrado then 120 else 60

/-- Smoke is extracted directly by a fan, or by mouths linked to fans. -/
inductive MeioExtracao where
  | ventilador
  | boca (base : Nat) (ligadaAVentilador : Bool)

/-- An active extraction installation. Flows in any common unit. -/
structure Extracao where
  meios : List MeioExtracao
  caudalFuga : Nat
  caudalExigidoPisoMaisDesfavoravel : Nat
  alturaEdificio : Nat
  pisoEnterrado : Bool
  /-- minutes the fans run with smoke at 400 ºC without noticeable change -/
  resistencia400 : Nat
  certificadoPorOrganismoAcreditadoSPQ : Bool
  ligacoesA1 : Bool
  existePostoSeguranca : Bool
  comandosSinalizadosNoPosto : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 144 n.º 1 (vigor 1900-01-01). Extraction by fans, or by mouths whose lower
part is at least 1,8 m above the floor, linked to fans through ducts. -/
def MeioExtracao.admitido : MeioExtracao → Prop
  | .ventilador => True
  | .boca base ligada => 1800 ≤ base ∧ ligada

/-- Source: Portaria 1532/2008 [anexo] art. 144 n.os 1 a 6 (vigor 1900-01-01). Extraction means; total leakage of the
supply and extraction ducts below 20 % of the flow required on the most unfavourable floor; fans that withstand 400 ºC
for the time due, certified under the SPQ; class A1 connections; fan controls signalled in the security post if any. -/
def Extracao.conforme (e : Extracao) : Prop :=
  (∀ m ∈ e.meios, m.admitido) ∧
  100 * e.caudalFuga < 20 * e.caudalExigidoPisoMaisDesfavoravel ∧
  tempoVentilador e.alturaEdificio e.pisoEnterrado ≤ e.resistencia400 ∧
  e.certificadoPorOrganismoAcreditadoSPQ ∧ e.ligacoesA1 ∧
  (e.existePostoSeguranca → e.comandosSinalizadosNoPosto)

/-- `ins` is 60 % of `ext` within `tol` percentage points. -/
def daOrdemDe60 (tol ins ext : Nat) : Prop :=
  100 * ins ≤ (60 + tol) * ext ∧ 60 * ext ≤ 100 * ins + tol * ext

/-- Source: Portaria 1532/2008 [anexo] art. 145 (vigor 1900-01-01). Sizing: air speed at the supply mouths below
5 m/s, and supply flow "da ordem de 60 %" of the extraction flow, both flows at 20 ºC. `tol` is the tolerance in
percentage points, which the text leaves open. -/
def dimensionamento145 (tol velocidade caudalInsuflacao20C caudalExtracao20C : Nat) : Prop :=
  velocidade < 5000 ∧ daOrdemDe60 tol caudalInsuflacao20C caudalExtracao20C

/-! ## 4. Inner courtyards: 149 -/

/-- Smoke extraction in a covered inner courtyard. -/
structure Patio where
  altura : Nat
  /-- passive installation (`false` = active) -/
  passiva : Bool
  /-- largest horizontal section, projected on the ground floor (cm²) -/
  maiorSeccao : Nat
  admissaoNaZonaInferiorOMaisBaixoPossivel : Bool
  areaAdmissao : Nat
  areaExutoresCobertura : Nat
  /-- façade openings used for exhaust, with their useful area -/
  vaosFachada : List (VaoFachada × Nat)
  /-- distance of the roof vents to the exterior walls above the roof that have unprotected openings -/
  distParedesComVaosNaoProtegidos : List Nat
  detetoresNaZonaSuperior : Bool
  detetoresAMeiaAltura : Bool
  comandoManualSinalizadoNoPisoPrincipal : Bool
  confinaComViasHorizontaisDeLocaisAouB : Bool
  paineisNoPerimetroDessasVias : Bool
  /-- smoke-free height those panels give in the horizontal routes -/
  alturaLivreDeFumo : Nat
  /-- active installation: results equivalent to those of the passive one -/
  resultadosEquivalentes : Bool
  existemEspacosAbertosComDesenfumagemAtiva : Bool
  paineisEntreEssesEspacosEOPatio : Bool

def Patio.areaFachada (p : Patio) : Nat := (p.vaosFachada.map (·.2)).sum

def Patio.areaEvacuacao (p : Patio) : Nat := p.areaExutoresCobertura + p.areaFachada

/-- Source: Portaria 1532/2008 [anexo] art. 149 n.os 1 a 5 (vigor 2020-08-01). Passive installation: admission in the
lower zone, as low as possible; exhaust by roof vents, at least 4 m from overlooking walls with unprotected openings;
exceptionally also façade openings in the upper third, for at most one third of the total useful exhaust area; useful
exhaust area and useful admission area each at least 5 % of the largest horizontal section. -/
def Patio.regrasPassiva (p : Patio) : Prop :=
  p.admissaoNaZonaInferiorOMaisBaixoPossivel ∧
  (∀ d ∈ p.distParedesComVaosNaoProtegidos, 4000 ≤ d) ∧
  (∀ v ∈ p.vaosFachada, v.1.noTercoSuperior p.altura) ∧
  3 * p.areaFachada ≤ p.areaEvacuacao ∧
  5 * p.maiorSeccao ≤ 100 * p.areaEvacuacao ∧ 5 * p.maiorSeccao ≤ 100 * p.areaAdmissao

/-- Source: Portaria 1532/2008 [anexo] art. 149 n.º 6 (vigor 2020-08-01). Controls: automatic, from linear optical
detectors in the upper zone and, in courtyards higher than 12 m, also at mid-height; and a signalled manual back-up
worked from the main floor. -/
def Patio.comandos (p : Patio) : Prop :=
  p.detetoresNaZonaSuperior ∧ (12000 < p.altura → p.detetoresAMeiaAltura) ∧ p.comandoManualSinalizadoNoPisoPrincipal

/-- Source: Portaria 1532/2008 [anexo] art. 149 n.os 1 a 9 (vigor 2020-08-01). The passive rules, or an active
installation with equivalent results (n.º 8); the controls of n.º 6; panels along horizontal routes serving class A or B
premises leaving at least 2 m free of smoke (n.º 7); panels towards spaces open to the courtyard that have active
extraction (n.º 9). -/
def Patio.conforme (p : Patio) : Prop :=
  (if p.passiva then p.regrasPassiva else p.resultadosEquivalentes) ∧ p.comandos ∧
  (p.confinaComViasHorizontaisDeLocaisAouB → p.paineisNoPerimetroDessasVias ∧ 2000 ≤ p.alturaLivreDeFumo) ∧
  (p.existemEspacosAbertosComDesenfumagemAtiva → p.paineisEntreEssesEspacosEOPatio)

/-- 134.º n.º 4 (outside this batch) forbids passive extraction in covered courtyards higher than 12 m. Hence a lawful
courtyard that needs the mid-height detectors of 149.º n.º 6 a) always has an active installation. -/
theorem patio_alto_exige_detetor_a_meia_altura (p : Patio) (h134 : 12000 < p.altura → p.passiva = false)
    (h : p.conforme) (ha : 12000 < p.altura) :
    p.passiva = false ∧ p.detetoresAMeiaAltura ∧ p.resultadosEquivalentes := by
  have hp := h134 ha
  refine ⟨hp, h.2.1.2.1 ha, ?_⟩
  have h1 := h.1
  rw [hp] at h1
  simpa using h1

/-- In a lawful passive courtyard, the roof vents alone supply at least two thirds of the exhaust area. -/
theorem exutores_dois_tercos (p : Patio) (h : p.regrasPassiva) :
    2 * p.areaEvacuacao ≤ 3 * p.areaExutoresCobertura := by
  have h3 := h.2.2.2.1
  simp only [Patio.areaEvacuacao] at *
  omega

/-! ## 5. Rooms: 152, 153, 154 -/

/-- An undivided place, or a smoke compartment in it: area (cm²) and largest linear dimension (mm). -/
structure Planta where
  area : Nat
  maiorDimensao : Nat

def Planta.dentroDosLimites (c : Planta) : Prop := c.area ≤ 16000000 ∧ c.maiorDimensao ≤ 60000

/-- Source: Portaria 1532/2008 [anexo] art. 152 n.os 1 a 3 (vigor 1900-01-01). Undivided places above 1600 m² or with
a linear dimension above 60 m must be divided into smoke compartments, whether extraction is active or passive; not
required in spaces of utilização-tipo II. -/
def exigeCantoes (ut : UT) (compartimentado : Bool) (l : Planta) : Prop :=
  ut ≠ .II ∧ compartimentado = false ∧ (16000000 < l.area ∨ 60000 < l.maiorDimensao)

/-- Source: Portaria 1532/2008 [anexo] art. 152 n.º 1 (vigor 1900-01-01). The division is lawful when no smoke
compartment exceeds 1600 m² or 60 m. -/
def cantoesConformes (ut : UT) (compartimentado : Bool) (l : Planta) (cantoes : List Planta) : Prop :=
  exigeCantoes ut compartimentado l → (cantoes.map (·.area)).sum = l.area ∧ ∀ c ∈ cantoes, c.dentroDosLimites

/-- `n` lawful smoke compartments cover at most `n` × 1600 m². -/
theorem area_coberta_por_cantoes (cs : List Planta) (h : ∀ c ∈ cs, c.dentroDosLimites) :
    (cs.map (·.area)).sum ≤ 16000000 * cs.length := by
  induction cs with
  | nil => simp
  | cons c cs ih =>
    have h1 := (h c (by simp)).1
    have h2 := ih fun x hx => h x (by simp [hx])
    simp only [List.map_cons, List.sum_cons, List.length_cons]
    omega

/-- Source: Portaria 1532/2008 [anexo] art. 153 n.º 3 (vigor 1900-01-01). Ceiling slope up to 10 %: greatest distance, in
plan, from a point of the place to a smoke outlet: seven times the reference height, with a maximum of 30 m. -/
def distMaxEvacuacao (peDireitoReferencia : Nat) : Nat := min (7 * peDireitoReferencia) 30000

/-- The 30 m ceiling governs from a reference height of 4,286 m upwards. -/
theorem teto_30m (pd : Nat) : distMaxEvacuacao pd = 30000 ↔ 4286 ≤ pd := by
  simp only [distMaxEvacuacao]; omega

/-- An opening as edges above the floor (mm) and free area (cm²). -/
structure Abertura where
  base : Nat
  topo : Nat
  areaLivre : Nat

/-- Smoke extraction of a room. -/
structure DesenfumagemLocal where
  peDireitoReferencia : Nat
  /-- height of the limit between the smoke-free zone and the smoke zone -/
  limiteZonaLivre : Nat
  /-- ceiling slope in tenths of a percent -/
  declivePermil : Nat
  admissao : List Abertura
  evacuacao : List Abertura
  admissaoOMaisBaixoPossivel : Bool
  evacuacaoOMaisAltoPossivel : Bool
  /-- greatest distance in plan from a point of the place to a smoke outlet -/
  distPontoMaisAfastado : Nat
  /-- exhaust ducts: length (mm), section (mm²), perimeter (mm) -/
  condutasVerticais : List (Nat × Nat × Nat)
  existemExutores : Bool
  /-- useful exhaust area of façade openings, and total useful exhaust area -/
  areaUtilVaosFachada : Nat
  areaUtilTotal : Nat
  areaUtilCalculadaComFundamento : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 153 n.º 1 (vigor 1900-01-01). Admission wholly in the smoke-free zone and as
low as possible; exhaust wholly in the smoke zone and as high as possible. -/
def DesenfumagemLocal.n1 (d : DesenfumagemLocal) : Prop :=
  (∀ a ∈ d.admissao, a.topo ≤ d.limiteZonaLivre) ∧ d.admissaoOMaisBaixoPossivel ∧
  (∀ e ∈ d.evacuacao, d.limiteZonaLivre ≤ e.base) ∧ d.evacuacaoOMaisAltoPossivel

/-- Source: Portaria 1532/2008 [anexo] art. 153 n.º 2 (vigor 1900-01-01). The free admission area lies between one half
and the whole of the free exhaust area. -/
def DesenfumagemLocal.n2 (d : DesenfumagemLocal) : Prop :=
  (d.evacuacao.map (·.areaLivre)).sum ≤ 2 * (d.admissao.map (·.areaLivre)).sum ∧
  (d.admissao.map (·.areaLivre)).sum ≤ (d.evacuacao.map (·.areaLivre)).sum

/-- Source: Portaria 1532/2008 [anexo] art. 153 n.os 3 e 4 (vigor 1900-01-01). Ceiling slope up to 10 %: the distance limit
`distMaxEvacuacao`. Above 10 %: outlets wholly above the reference height and as high as possible. -/
def DesenfumagemLocal.n3n4 (d : DesenfumagemLocal) : Prop :=
  if d.declivePermil ≤ 100 then d.distPontoMaisAfastado ≤ distMaxEvacuacao d.peDireitoReferencia
  else (∀ e ∈ d.evacuacao, d.peDireitoReferencia ≤ e.base) ∧ d.evacuacaoOMaisAltoPossivel

/-- Source: Portaria 1532/2008 [anexo] art. 153 n.os 1 a 7 (vigor 1900-01-01). Passive installation in a room: n.os 1 to
4; vertical exhaust ducts shorter than 40 × section / perimeter; where roof vents and façade outlets coexist, the
latter count for at most one third of the total useful exhaust area, which must rest on a reasoned calculation. -/
def DesenfumagemLocal.passivaConforme (d : DesenfumagemLocal) : Prop :=
  d.n1 ∧ d.n2 ∧ d.n3n4 ∧
  (∀ c ∈ d.condutasVerticais, c.1 * c.2.2 < 40 * c.2.1) ∧
  (d.existemExutores → 3 * d.areaUtilVaosFachada ≤ d.areaUtilTotal) ∧
  d.areaUtilCalculadaComFundamento

/-- Places that 153.º n.º 8 may treat as naturally ventilated. -/
inductive LocalVentilado where
  | comFenestracaoDireta (vaosFacilmenteAbertos viasDeAcessoDesenfumadas : Bool)
  | pisoParqueCobertoAberto
  /-- areas of the low (admission, ventilation) and high (smoke outlet) mouths on two opposite façades, in cm² -/
  | pisoParqueSemienterrado (fachadasOpostas : Bool) (lugares areaBaixa areaAlta : Nat) (varrimentoAdequado : Bool)
  | parque (categoria : Nat) (varrimentoAdequado : Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 153 n.º 8 (vigor 1900-01-01). Deemed naturally ventilated and cleared of
smoke: places with direct windows that open easily and whose access routes are cleared of smoke; floors of open covered
car parks; floors of half-buried car parks with low and high mouths on two opposite façades, each of more than
0,06 m² per parking space, and adequate sweeping; car parks of the 1st risk category with adequate sweeping. -/
def LocalVentilado.naturalmenteDesenfumado : LocalVentilado → Prop
  | .comFenestracaoDireta faceis vias => faceis ∧ vias
  | .pisoParqueCobertoAberto => True
  | .pisoParqueSemienterrado opostas lugares baixa alta varr =>
      opostas ∧ 600 * lugares < baixa ∧ 600 * lugares < alta ∧ varr
  | .parque cat varr => cat = 1 ∧ varr

/-- Source: Portaria 1532/2008 [anexo] art. 154 n.º 2 (vigor 1900-01-01). Extraction flow of a place of `area` cm², in
ml/s: 1 m³/s per 100 m², with a minimum of 1,5 m³/s. -/
def caudalLocal (area : Nat) : Nat := max area 1500000

/-- Source: Portaria 1532/2008 [anexo] art. 154 n.º 3 (vigor 1900-01-01). An installation common to several places is
sized for the sum of the flows required for the two largest. -/
def caudalComum (areas : List Nat) : Nat :=
  (((areas.mergeSort fun a b => decide (b ≤ a)).take 2).map caudalLocal).sum

/-- Source: Portaria 1532/2008 [anexo] art. 154 n.os 1 e 2 (vigor 1900-01-01). Active extraction in a room: 153.º n.os 1,
3 and 4, one extraction mouth per 320 m² of area, and the flow `caudalLocal`. -/
def ativaConforme (d : DesenfumagemLocal) (area bocas caudal : Nat) : Prop :=
  d.n1 ∧ d.n3n4 ∧ area ≤ 3200000 * bocas ∧ caudalLocal area ≤ caudal

/-- The 1,5 m³/s minimum governs exactly up to 150 m². -/
theorem minimo_ate_150m2 (a : Nat) : caudalLocal a = 1500000 ↔ a ≤ 1500000 := by
  simp only [caudalLocal]; omega

/-- Dividing a place in two never lowers the total flow: because of the minimum, it can only raise it. -/
theorem divisao_nao_reduz_caudal (a b : Nat) : caudalLocal (a + b) ≤ caudalLocal a + caudalLocal b := by
  simp only [caudalLocal]; omega

/-- A floor of a closed covered car park with fire in one compartment. Flows in m³/h. -/
structure ParqueFechado where
  veiculosNoCompartimento : Nat
  /-- the affected compartment has inside it ramps to other floors -/
  temRampasParaOutrosPisos : Bool
  extracaoNoCompartimento : Nat
  extracaoDoPisoSinistrado : Nat
  insuflacaoNoCompartimento : Nat
  /-- supply in each adjacent compartment that communicates with the affected one -/
  insuflacaoAdjacentes : List Nat

/-- Source: Portaria 1532/2008 [anexo] art. 154 n.º 5 a) a c) (vigor 1900-01-01). Closed covered car parks, in case of
fire. a) Extraction at 600 m³/h per vehicle in the affected fire compartment; b) supply stopped there and started in the
adjacent communicating compartments at 60 % of the extraction of the affected floor. c) Compartment with no ramps to
other floors: the supply need not stop; smoke is cleared in that same compartment by extraction (flow of a)) or by supply
(60 % of it). The supply in adjacent compartments (b)) is not touched by c). -/
def ParqueFechado.conforme (p : ParqueFechado) : Prop :=
  (∀ q ∈ p.insuflacaoAdjacentes, 100 * q = 60 * p.extracaoDoPisoSinistrado) ∧
  (if p.temRampasParaOutrosPisos then
    600 * p.veiculosNoCompartimento ≤ p.extracaoNoCompartimento ∧ p.insuflacaoNoCompartimento = 0
  else
    600 * p.veiculosNoCompartimento ≤ p.extracaoNoCompartimento ∨
      60 * (600 * p.veiculosNoCompartimento) ≤ 100 * p.insuflacaoNoCompartimento)

/-! ## 6. Horizontal escape routes: 156, 157, 158 -/

/-- Openings along a route: air admission, smoke exhaust, or a façade opening that serves as both (156.º n.º 5). -/
inductive TipoAbertura where
  | admissao | evacuacao | vaoFachada
  deriving DecidableEq, Repr

/-- No two consecutive openings are both pure admissions or both pure exhausts. -/
def alternadas : List TipoAbertura → Bool
  | a :: b :: r => (a != b || a == .vaoFachada) && alternadas (b :: r)
  | _ => true

/-- A stretch between two consecutive openings of admission and exhaust, along the axis of the route. -/
structure Troco where
  comprimento : Nat
  linhaReta : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 156 n.º 2 (vigor 1900-01-01). Passive: greatest distance between consecutive
admission and exhaust openings: 10 m in a straight line, 7 m on other routes. -/
def distMaxPassiva (linhaReta : Bool) : Nat := if linhaReta then 10000 else 7000

/-- Source: Portaria 1532/2008 [anexo] art. 157 n.º 2 (vigor 2020-08-01). Active: 15 m in a straight line, 10 m on other
routes. -/
def distMaxAtiva (linhaReta : Bool) : Nat := if linhaReta then 15000 else 10000

/-- An exit of a risk place onto the route. -/
structure SaidaLocal where
  entreAdmissaoEEvacuacao : Bool
  distAdmissao : Nat
  distEvacuacao : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 156 n.º 5 (vigor 1900-01-01). A façade opening taken as both admission and
exhaust: the free area in the zone of 144.º n.º 1 (1,8 m or more above the floor) counts for exhaust. In mm², for a
rectangular opening. -/
def areaExtracaoFachada (largura base topo : Nat) : Nat := largura * (topo - max base 1800)

/-- Source: Portaria 1532/2008 [anexo] art. 156 n.º 5 (vigor 1900-01-01). The free area outside that zone counts for
admission. -/
def areaAdmissaoFachada (largura base topo : Nat) : Nat := largura * (min topo 1800 - base)

/-- The two parts of a façade opening add up to its whole area: nothing is counted twice or lost. -/
theorem fachada_particao (l b t : Nat) (h : b ≤ t) :
    areaExtracaoFachada l b t + areaAdmissaoFachada l b t = l * (t - b) := by
  simp only [areaExtracaoFachada, areaAdmissaoFachada, ← Nat.mul_add]
  congr 1
  omega

/-- Passive smoke control of a horizontal escape route. -/
structure ViaPassiva where
  aberturas : List TipoAbertura
  trocos : List Troco
  saidas : List SaidaLocal
  unidadesPassagem : Nat
  areasLivresEvacuacao : List Nat
  vaosPosicionadosParaVarrimentoPeloVento : Bool
  /-- successive floors linked to the same vertical exhaust duct -/
  pisosNaMesmaConduta : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 156 n.os 1 a 7 (vigor 1900-01-01). Passive: alternate openings within the
distances of n.º 2; every exit of a risk place not between an admission and an exhaust at most 5 m from the exhaust;
admissions not fewer than exhausts; each exhaust at least 0,10 m² per unit of passage of the route; façade openings
placed with regard to the wind; at most five successive floors on the same vertical duct. -/
def ViaPassiva.conforme (v : ViaPassiva) : Prop :=
  alternadas v.aberturas ∧ (∀ t ∈ v.trocos, t.comprimento ≤ distMaxPassiva t.linhaReta) ∧
  (∀ s ∈ v.saidas, s.entreAdmissaoEEvacuacao = false → s.distEvacuacao ≤ 5000) ∧
  (v.aberturas.filter (· != .admissao)).length ≤ (v.aberturas.filter (· != .evacuacao)).length ∧
  (∀ a ∈ v.areasLivresEvacuacao, 1000 * v.unidadesPassagem ≤ a) ∧
  v.vaosPosicionadosParaVarrimentoPeloVento ∧ v.pisosNaMesmaConduta ≤ 5

/-- How air is admitted in an active installation of a route. -/
inductive AdmissaoVia where
  /-- extraction flow (ml/s) sweeping the zones between an admission opening and an extraction mouth -/
  | natural (caudalVarrimento : Nat)
  /-- admission speed (mm/s) and the two flows (common unit) -/
  | mecanica (velocidade caudalAdmissao caudalExtracao : Nat)

/-- Source: Portaria 1532/2008 [anexo] art. 157 n.º 3 a) e n.º 4 (vigor 2020-08-01). Natural admission: the zones between
an admission and an extraction mouth are swept by at least 0,5 m³/s per unit of passage. Mechanical supply: admission
speed between 2 and 5 m/s, and extraction flow equal to 1,3 times the admission flow. -/
def AdmissaoVia.conforme (up : Nat) : AdmissaoVia → Prop
  | .natural q => 500000 * up ≤ q
  | .mecanica v adm ext => 2000 ≤ v ∧ v ≤ 5000 ∧ 10 * ext = 13 * adm

/-- Active smoke control of a horizontal escape route. -/
structure ViaAtiva where
  aberturas : List TipoAbertura
  trocos : List Troco
  saidas : List SaidaLocal
  unidadesPassagem : Nat
  admissao : AdmissaoVia
  peDireitoReferencia : Nat
  /-- upper edge of the free area counted in each wall opening used for admission -/
  topoAreaConsideradaVaosParede : List Nat
  /-- pressure difference (Pa) to the protected vertical routes served, all communicating doors closed -/
  difPressaoViasVerticais : List Nat

/-- Source: Portaria 1532/2008 [anexo] art. 157 n.os 1 a 6 (vigor 2020-08-01). Active: alternate openings within the
distances of n.º 2; every exit of a risk place not between a supply and an extraction mouth at most 5 m from one of
them; the flow rules of n.os 3 and 4; wall openings for admission counted only in the lower half of the reference height
(n.os 3 b) and 5); less than 80 Pa to the protected vertical routes, with the doors closed. -/
def ViaAtiva.conforme (v : ViaAtiva) : Prop :=
  alternadas v.aberturas ∧ (∀ t ∈ v.trocos, t.comprimento ≤ distMaxAtiva t.linhaReta) ∧
  (∀ s ∈ v.saidas, s.entreAdmissaoEEvacuacao = false → s.distAdmissao ≤ 5000 ∨ s.distEvacuacao ≤ 5000) ∧
  v.admissao.conforme v.unidadesPassagem ∧
  (∀ t ∈ v.topoAreaConsideradaVaosParede, 2 * t ≤ v.peDireitoReferencia) ∧
  (∀ p ∈ v.difPressaoViasVerticais, p < 80)

/-- The ratio of 157.º n.º 4 b) and the "60 %" of 145.º meet only with a tolerance of at least 17 percentage points. -/
theorem proporcao_157_fora_de_145 (tol v adm ext up : Nat) (h0 : 0 < adm)
    (h : (AdmissaoVia.mecanica v adm ext).conforme up) (h145 : daOrdemDe60 tol adm ext) : 17 ≤ tol := by
  have h1 : 10 * ext = 13 * adm := h.2.2
  have h2 := h145.1
  rcases Nat.lt_or_ge tol 17 with ht | ht
  · have h3 : (60 + tol) * ext ≤ 76 * ext := Nat.mul_le_mul_right ext (by omega)
    omega
  · exact ht

/-- Smoke control of a closed horizontal route by overpressure. Pressures in Pa. -/
structure ViaSobrepressao where
  locaisComEscapeProprio : Bool
  comunicaPorCamara : Bool
  /-- pressure of the route, or of the fire lobby if there is one, above the affected places -/
  difPressao : Int
  viaComDesenfumagemPropria : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 158 n.os 1 e 2 (vigor 1900-01-01). Overpressure of closed horizontal routes
is allowed only if the affected places have their own smoke outlet; a difference "da ordem de 20 Pa" (tolerance `tol`)
between route and places or, where a fire lobby links them, created in the lobby, the route then having its own smoke
extraction. -/
def ViaSobrepressao.permitida (tol : Int) (v : ViaSobrepressao) : Prop :=
  v.locaisComEscapeProprio ∧ 20 - tol ≤ v.difPressao ∧ v.difPressao ≤ 20 + tol ∧
  (v.comunicaPorCamara → v.viaComDesenfumagemPropria)

/-- Source: Portaria 1532/2008 [anexo] art. 158 n.º 3 (vigor 1900-01-01). A fire lobby between two places that cannot be
cleared of smoke passively is kept between 20 and 80 Pa above both, with air passing at 0,5 m/s or more through one
open door. -/
def camaraEntreLocais (desenfumavelPorMeiosPassivos : Bool) (dif1 dif2 : Int) (velocidadeUmaPortaAberta : Nat) :
    Prop :=
  desenfumavelPorMeiosPassivos = false →
    20 ≤ dif1 ∧ dif1 ≤ 80 ∧ 20 ≤ dif2 ∧ dif2 ≤ 80 ∧ 500 ≤ velocidadeUmaPortaAberta

/-- Source: Portaria 1532/2008 [anexo] art. 158 n.º 4 (vigor 1900-01-01). Closed galleries between independent buildings
or between bodies of the same building are pressurized, and the routes leading to them have their own smoke extraction. -/
def galeriaFechadaConforme (pressurizada viasDeAcessoComDesenfumagemPropria : Bool) : Prop :=
  pressurizada ∧ viasDeAcessoComDesenfumagemPropria

/-! ## 7. Vertical escape routes: 160, 161 -/

/-- A roof vent of a stair. -/
structure ExutorEscada where
  comandoManualNoInteriorDaEscada : Bool
  /-- at least at the level of the access from the reference plane -/
  comandoAoNivelDoPlanoDeReferencia : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 160 n.º 3 (vigor 2020-08-01). The vent may stay normally closed, with a manual
opening control inside the stair, at least at the level of the access from the reference plane. -/
def ExutorEscada.conforme (e : ExutorEscada) : Prop :=
  e.comandoManualNoInteriorDaEscada ∧ e.comandoAoNivelDoPlanoDeReferencia

/-- The ways of clearing a stair of smoke passively. -/
inductive EscadaPassiva where
  /-- openings at top and bottom (n.os 1 to 4); `exutor = none`: the upper opening is permanent -/
  | topoEBase (areaSuperior : Nat) (exutor : Option ExutorEscada) (areasInferiores : List Nat)
  /-- stair of buried floors with direct exit outside (n.º 5); areas in cm², flow in ml/s -/
  | pisosEnterrados (saidaDiretaNoExterior : Bool) (areaUtilGrelhaPermanente : Nat)
      (caudalCompensacaoNoPisoMaisBaixo : Nat) (admissaoPassivaDimensionada : Bool)
  /-- openings on every intermediate landing (n.os 7 and 8) -/
  | vaosNosPatamares (areasUteisPorPatamar : List Nat) (permanentementeAbertos aberturaSimultaneaAutomatica
      aberturaSimultaneaPorComandoSinalizadoNoPlanoDeReferencia : Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 160 n.os 1 a 5, 7 e 8 (vigor 2020-08-01). Passive clearing of stairs.
Top and base: upper opening of at least 1 m², permanent or with a vent meeting n.º 3, lower openings adding up to at
least as much. Stairs of buried floors with direct exit outside: permanent grille of 1 m² at the exit and, at the foot
of the lowest floor, at least 0,8 m³/s of compensation air or a sized passive admission. Openings alone on all
intermediate landings: more than 0,25 m² on each, always open or opening together in case of fire, automatically or by a
signalled control at least at the reference plane. -/
def EscadaPassiva.conforme : EscadaPassiva → Prop
  | .topoEBase sup ex infs => 10000 ≤ sup ∧ (∀ e ∈ ex, e.conforme) ∧ sup ≤ infs.sum
  | .pisosEnterrados direta grelha caudal passiva =>
      direta ∧ 10000 ≤ grelha ∧ (800000 ≤ caudal ∨ passiva)
  | .vaosNosPatamares areas abertos auto comando => (∀ a ∈ areas, 2500 < a) ∧ (abertos ∨ auto ∨ comando)

/-- Source: Portaria 1532/2008 [anexo] art. 160 n.º 6 (vigor 2020-08-01). A required fire lobby below the reference level,
with a single buried floor, may be deemed ventilated and cleared of smoke if its air inlet and outlet ducts measure
0,1 m² or more. -/
def camaraConsideradaVentilada (camaraExigida abaixoDoNivelDeReferencia : Bool)
    (pisosEnterrados condutaEntrada condutaSaida : Nat) : Prop :=
  camaraExigida ∧ abaixoDoNivelDeReferencia ∧ pisosEnterrados = 1 ∧ 1000 ≤ condutaEntrada ∧ 1000 ≤ condutaSaida

/-- The methods of controlling smoke in stairs by overpressure. -/
inductive MetodoSobrepressao where
  /-- n.º 1 a): supply in the stair -/
  | insuflacao
  /-- n.º 1 b): supply in the stair and smoke control in the adjacent space -/
  | insuflacaoEControloAdjacente
  /-- n.º 4 a): supply in the stair, independent supply in the lobbies, smoke control in the adjacent space -/
  | camarasIndependentes
  /-- n.º 4 b): as before, with air passing to the corridors through a grille with a guillotine fire damper set at the
  given temperature (ºC), and extraction in the adjacent space -/
  | camarasComGrelha (calibracaoRegisto : Nat)

/-- Source: Portaria 1532/2008 [anexo] art. 161 n.os 1 e 4 (vigor 2020-08-01). Methods allowed: a) and b) of n.º 1 in any
building; those of n.º 4 in buildings of great height, with the damper of b) set at 70 ºC. -/
def MetodoSobrepressao.permitido (grandeAltura : Bool) : MetodoSobrepressao → Prop
  | .insuflacao | .insuflacaoEControloAdjacente => True
  | .camarasIndependentes => grandeAltura
  | .camarasComGrelha t => grandeAltura ∧ t = 70

/-- A pressurized stair. Pressures in Pa, measured with all the stair doors closed. -/
structure EscadaPressurizada where
  grandeAltura : Bool
  metodo : MetodoSobrepressao
  pVia : Int
  /-- pressure of the fire lobby, if there is one -/
  pCamara : Option Int
  /-- pressure of the adjacent spaces on the affected floor -/
  pEspacos : Int
  /-- air speed at the stair door when open (no lobby), or between lobby and spaces with both doors open -/
  velocidade : Nat
  areaUtilExutorSocorro : Nat
  exutor : ExutorEscada
  aberturaReservadaADelegadosEBombeiros : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 161 n.os 1 a 3 (vigor 2020-08-01). With all stair doors closed, the stair is 20
to 80 Pa above the adjacent spaces of the affected floor; a fire lobby has a pressure in between. -/
def EscadaPressurizada.pressoes (e : EscadaPressurizada) : Prop :=
  20 ≤ e.pVia - e.pEspacos ∧ e.pVia - e.pEspacos ≤ 80 ∧ ∀ c ∈ e.pCamara, e.pEspacos < c ∧ c < e.pVia

/-- Source: Portaria 1532/2008 [anexo] art. 161 n.º 5 (vigor 2020-08-01). Minimum air speed (mm/s): 0,50 m/s at the open
stair door without a lobby; 1 m/s between the lobby and the adjacent spaces with both doors open. -/
def velocidadeMinima (temCamara : Bool) : Nat := if temCamara then 1000 else 500

/-- Source: Portaria 1532/2008 [anexo] art. 161 n.os 1 a 6 (vigor 2020-08-01). Overpressure in stairs: an allowed method,
the pressures and the air speed above and, at the top, an emergency vent of 1 m² useful area meeting 160.º n.º 3, whose
opening is reserved to the safety delegates and the fire brigade. -/
def EscadaPressurizada.conforme (e : EscadaPressurizada) : Prop :=
  e.metodo.permitido e.grandeAltura ∧ e.pressoes ∧ velocidadeMinima e.pCamara.isSome ≤ e.velocidade ∧
  10000 ≤ e.areaUtilExutorSocorro ∧ e.exutor.conforme ∧ e.aberturaReservadaADelegadosEBombeiros

/-- Source: Portaria 1532/2008 [anexo] art. 161 n.º 7 (vigor 2020-08-01). Required lobbies of pressurized stairs that serve
buried floors: pressurized under the preceding numbers or, when serving spaces of utilização-tipo II, at least five
volumes renewed per hour and at most 80 Pa between lobby and adjacent places. -/
def camaraPisosEnterrados (ut : UT) (pressurizadaNosTermosDosN1a6 : Bool) (renovacoesPorHora : Nat)
    (difPressao : Int) : Prop :=
  pressurizadaNosTermosDosN1a6 ∨ (ut = .II ∧ 5 ≤ renovacoesPorHora ∧ difPressao ≤ 80)

/-! ## 8. Extinguishers: 163 -/

/-- Where the use is housed. -/
inductive Recinto where
  | edificio | tendaOuInsuflavel | arLivre
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 163 n.os 1 e 8 (vigor 2020-08-01). Uses that must have extinguishers, in
buildings and in tents or inflatable structures: all but utilização-tipo I of the 1st and 2nd risk categories. In the
open air there is no such general duty. -/
def exigeExtintoresUT (ut : UT) (categoria : Nat) (r : Recinto) : Prop :=
  r ≠ .arLivre ∧ ¬ (ut = .I ∧ categoria ≤ 2)

/-- Source: Portaria 1532/2008 [anexo] art. 163 n.os 4 e 8 (vigor 2020-08-01). Risk places that must have extinguishers
whatever the use: C and F; in the open air only C, unless title VIII asks for more. -/
def exigeExtintoresLocal (r : Recinto) (l : LocalRisco) (exigenciaTituloVIII : Bool) : Prop :=
  l = .C ∨ (l = .F ∧ r ≠ .arLivre) ∨ (r = .arLivre ∧ exigenciaTituloVIII)

/-- `a / b` rounded up ("ou fração"). -/
def porFracao (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: Portaria 1532/2008 [anexo] art. 163 n.º 2 a) (vigor 2020-08-01). Litres of standard agent (water) per floor:
18 for each 500 m² of floor area or fraction. -/
def litrosExigidos (areaPiso : Nat) : Nat := 18 * porFracao areaPiso 5000000

/-- Source: Portaria 1532/2008 [anexo] art. 163 n.º 2 b) (vigor 2020-08-01). Number of extinguishers per floor: one for
each 200 m² or fraction, at least two. -/
def extintoresExigidos (areaPiso : Nat) : Nat := max 2 (porFracao areaPiso 2000000)

/-- Extinguishers of one floor. -/
structure ExtintoresPiso where
  areaPiso : Nat
  /-- capacity of each, in litres of standard agent -/
  capacidades : List Nat
  outroCriterioJustificado : Bool
  /-- greatest walking distance from the exit of a risk place onto the escape routes to the nearest extinguisher -/
  distMaxima : Nat
  alturasManipulo : List Nat
  sinalizadosAcessiveisEmSuporteProprio : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 163 n.os 1 a 3 (vigor 2020-08-01). On a floor that must have extinguishers: at
most 15 m from any exit of a risk place; both criteria of n.º 2, unless another is duly justified; signalled, in clear
and easily reached places on their own support, with the handle at most 1,2 m above the floor. -/
def ExtintoresPiso.conforme (p : ExtintoresPiso) : Prop :=
  p.distMaxima ≤ 15000 ∧
  (p.outroCriterioJustificado ∨
    (litrosExigidos p.areaPiso ≤ p.capacidades.sum ∧ extintoresExigidos p.areaPiso ≤ p.capacidades.length)) ∧
  (∀ h ∈ p.alturasManipulo, h ≤ 1200) ∧ p.sinalizadosAcessiveisEmSuporteProprio

/-- 6-litre extinguishers in the number of n.º 2 b) reach the volume of n.º 2 a) exactly on floors above 400 m² and up
to 500 m²; on any other floor more extinguishers, or larger ones, are needed. -/
theorem extintores_6L (a : Nat) (h : 0 < a) :
    litrosExigidos a ≤ 6 * extintoresExigidos a ↔ 4000000 < a ∧ a ≤ 5000000 := by
  simp only [litrosExigidos, extintoresExigidos, porFracao]; omega

/-- Source: Portaria 1532/2008 [anexo] art. 163 n.º 5 (vigor 2020-08-01). Kitchens and laboratories that are class C risk
places: fire blankets besides the extinguishers and, if vegetable or animal oils or fats are used, an extinguisher rated
at least 25F. -/
def cozinhaOuLaboratorioC (mantasIgnifugas usaOleosOuGorduras : Bool) (eficaciaF : Nat) : Prop :=
  mantasIgnifugas ∧ (usaOleosOuGorduras → 25 ≤ eficaciaF)

/-- Equipment of a boiler room. -/
structure CentralTermica where
  potenciaUtilW : Nat
  /-- `true` gas, `false` solid or liquid fuel -/
  combustivelGasoso : Bool
  queimadores : Nat
  litrosAreia : Nat
  pa : Bool
  /-- extinguishers rated 34 B or more -/
  extintores34B : Nat
  /-- ABC powder extinguishers rated 5 A/34 B or more -/
  extintoresABC5A34B : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 163 n.º 6 a) ii) (vigor 2020-08-01). Extinguishers rated 34 B in boiler rooms
with solid or liquid fuel: two per burner, no more than four being required. -/
def extintoresPorQueimadores (queimadores : Nat) : Nat := min (2 * queimadores) 4

/-- Source: Portaria 1532/2008 [anexo] art. 163 n.º 6 (vigor 2020-08-01). Boiler rooms above 70 kW, as additional means.
Solid or liquid fuel: 100 l of sand and a shovel, and the 34 B extinguishers above. Gas: one ABC powder
extinguisher rated at least 5 A/34 B. -/
def CentralTermica.conforme (c : CentralTermica) : Prop :=
  70000 < c.potenciaUtilW →
    if c.combustivelGasoso then 1 ≤ c.extintoresABC5A34B
    else 100 ≤ c.litrosAreia ∧ c.pa ∧ extintoresPorQueimadores c.queimadores ≤ c.extintores34B

/-- Source: Portaria 1532/2008 [anexo] art. 163 n.º 7 (vigor 2020-08-01). Tents and inflatable structures: besides the
portable ones, mobile ABC powder extinguishers of at least 50 kg, one for each 8 portable extinguishers or fraction.
`capacidadesKg`: those of the mobile ones. -/
def moveisEmTendas (portateis : Nat) (capacidadesKg : List Nat) : Prop :=
  porFracao portateis 8 ≤ (capacidadesKg.filter (50 ≤ ·)).length

/-! ## 9. Hose reels: 164, 165, 166 -/

/-- A space, for the duty to have hose reels. -/
structure Espaco where
  ut : UT
  categoria : Nat
  coberto : Bool
  area : Nat
  /-- number of people the place can receive -/
  lotacao : Nat
  /-- a specific provision of title VIII exempts it (only for uses VII and VIII, e.g. 257.º) -/
  excecaoTituloVIII : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 164 (vigor 2020-08-01). Hose reels required: a) uses II to VIII, XI and XII of
the 2nd category or above, save the specific provisions of title VIII for VII and VIII; b) use II of the 1st category in
covered spaces above 500 m²; c) uses I, IX and X of the 3rd category or above; d) any place for more than 200 people. -/
def Espaco.exigeCarretel (e : Espaco) : Prop :=
  (e.ut ∈ [UT.II, .III, .IV, .V, .VI, .VII, .VIII, .XI, .XII] ∧ 2 ≤ e.categoria ∧
    ¬ (e.ut ∈ [UT.VII, .VIII] ∧ e.excecaoTituloVIII)) ∨
  (e.ut = .II ∧ e.categoria = 1 ∧ e.coberto ∧ 5000000 < e.area) ∨
  (e.ut ∈ [UT.I, .IX, .X] ∧ 3 ≤ e.categoria) ∨
  200 < e.lotacao

/-- With the same exemption, raising the risk category never removes the duty. -/
theorem exigeCarretel_mono (e : Espaco) (c : Nat) (h : e.categoria ≤ c) (he : e.exigeCarretel) :
    ({ e with categoria := c } : Espaco).exigeCarretel := by
  rcases he with ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩ | ⟨h1, h2⟩ | h1
  · exact .inl ⟨h1, Nat.le_trans h2 h, h3⟩
  · rcases Nat.lt_or_ge c 2 with hc | hc
    · exact .inr (.inl ⟨h1, by show c = 1; omega, h3⟩)
    · exact .inl ⟨by simp [h1], hc, by simp [h1]⟩
  · exact .inr (.inr (.inl ⟨h1, Nat.le_trans h2 h⟩))
  · exact .inr (.inr (.inr h1))

/-- Placing of the hose reels of a space. -/
structure Carreteis where
  comprimentoMangueira : Nat
  /-- for each point of the space, the length of hose path from the nearest reel -/
  distPontos : List Nat
  /-- distances between neighbouring reels -/
  distEntreBocas : List Nat
  /-- for each exit from a horizontal to a vertical escape route, the distance of the nearest reel in the horizontal
  route to the opening between them -/
  distSaidasParaVerticais : List Nat
  /-- for each place: number of people it can receive, and whether there is a reel by its exit -/
  locais : List (Nat × Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 165 (vigor 2020-08-01). a) With the hose, a nozzle comes within 5 m of every
point of the space; b) reels at most twice the hose length apart; c) a reel less than 3 m from each opening to the
vertical routes; d) a reel by the exit of each place for more than 200 people. -/
def Carreteis.conforme (c : Carreteis) : Prop :=
  (∀ d ∈ c.distPontos, d ≤ c.comprimentoMangueira + 5000) ∧
  (∀ d ∈ c.distEntreBocas, d ≤ 2 * c.comprimentoMangueira) ∧
  (∀ d ∈ c.distSaidasParaVerticais, d < 3000) ∧
  (∀ l ∈ c.locais, 200 < l.1 → l.2)

/-- Along a straight corridor, b) is the stricter rule between two reels: at `x` and `y` up to 2L apart, every point
between them is within L of one, whereas a) alone would allow reels 2L + 10 m apart. -/
theorem corredor_entre_bocas (L x y p : Nat) (hx : x ≤ p) (hy : p ≤ y) (hb : y - x ≤ 2 * L) :
    p - x ≤ L ∨ y - p ≤ L := by omega

/-- Hose reel types. -/
inductive TipoCarretel where
  | tamborFixo (instaladoAFaceDaParede guiaRoletesOmnidirecional : Bool)
  | encastrado (deRodarOuPivotar : Bool)

/-- A hose reel as installed. -/
structure Carretel where
  alturaManipulo : Nat
  tipo : TipoCarretel
  emArmario : Bool
  armarioHomologadoEmConjunto : Bool
  portaAFaceOuSalienteDaParede : Bool
  /-- degrees the cabinet door turns -/
  rotacaoPorta : Nat
  cumpreEN671_1 : Bool
  /-- clear space centred on the reel: radius in plan and height -/
  raioLivre : Nat
  alturaLivre : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 166 n.º 1 b) e c) (vigor 2020-08-01). Fixed-drum reels only on the face of the
wall and with an omnidirectional roller guide; recessed reels, in a cabinet or not, of the swinging or pivoting type. -/
def TipoCarretel.conforme : TipoCarretel → Prop
  | .tamborFixo face guia => face ∧ guia
  | .encastrado rodar => rodar

/-- Source: Portaria 1532/2008 [anexo] art. 166 n.os 1 e 2 (vigor 2020-08-01). Handle at most 1,50 m above the floor; type rules of
b) and c); cabinet approved together with the reel and its door, which is flush with or proud of the wall and turns
170º; EN 671-1; a clear space of 1 m radius and 2 m height centred on the reel. -/
def Carretel.conforme (c : Carretel) : Prop :=
  c.alturaManipulo ≤ 1500 ∧ c.tipo.conforme ∧
  (c.emArmario → c.armarioHomologadoEmConjunto ∧ c.portaAFaceOuSalienteDaParede ∧ 170 ≤ c.rotacaoPorta) ∧
  c.cumpreEN671_1 ∧ 1000 ≤ c.raioLivre ∧ 2000 ≤ c.alturaLivre

/-! ## 10. Water supply of the hose reels: 167 -/

/-- Source: Portaria 1532/2008 [anexo] art. 167 n.º 1 (vigor 2020-08-01). Reels taken as working at the same time: half of
them (rounded up), no more than four being required. -/
def bocasEmFuncionamento (total : Nat) : Nat := min ((total + 1) / 2) 4

/-- Source: Portaria 1532/2008 [anexo] art. 167 n.º 5 (vigor 2020-08-01). The public network may feed the reels of uses of
the 1st or 2nd risk category, where it offers guarantees of continuous pressure and flow. -/
def redePublicaAdmitida (categoria : Nat) (garantiasPressaoECaudal : Bool) : Prop :=
  categoria ≤ 2 ∧ garantiasPressaoECaudal

/-- Source: Portaria 1532/2008 [anexo] art. 167 n.os 1 e 3 (vigor 2020-08-01). Least flow at each working reel (ml/s):
1,5 l/s; it may go down to 1 l/s in installations under 14.º-A of DL 220/2008 (existing buildings) or n.º 5 of this
article (public network). -/
def caudalMinimoBoca (abrangida14A abrangidaN5 : Bool) : Nat := if abrangida14A ∨ abrangidaN5 then 1000 else 1500

/-- A reel with discharge coefficient `k` (l/min·bar^0,5) under dynamic pressure `p` (mbar) delivers at least `q` ml/s:
(0,06 q)² ≤ k² · p/1000, that is Q ≤ K·√P. -/
def assegura (k p q : Nat) : Prop := 18 * (q * q) ≤ 5 * (k * k) * p

/-- How the reels are fed. -/
inductive Alimentacao where
  | redePublica
  /-- private tank with booster pumps -/
  | depositoComSobrepressores (soEnergiaEletrica fontesDeEmergencia72 : Bool)

/-- The supply of a network of hose reels. -/
structure RedeCarreteis where
  categoria : Nat
  garantiasRedePublica : Bool
  abrangida14A : Bool
  alimentacao : Alimentacao
  /-- independent pipes from the building's branch to the public network, from an exclusive branch, or from the
  building's own water source -/
  canalizacaoIndependente : Bool
  /-- justified departure from that rule, which holds "em geral" -/
  excecaoCanalizacao : Bool
  coeficienteK : Nat
  /-- number of hose reels of the network, and how many are open when the flow and pressure below are measured -/
  totalBocas : Nat
  bocasAbertas : Nat
  /-- dynamic pressure (mbar) upstream of the most unfavourable reel, with `bocasEmFuncionamento` reels open -/
  pressaoDinamica : Nat
  /-- flow (ml/s) at that reel in the same conditions -/
  caudal : Nat
  manometrosNosPontosDesfavoraveis : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 167 n.os 1 a 3 (vigor 2020-08-01). Flow and pressure at the most unfavourable
reel with half the reels open (at most four required): 1,5 l/s with K at least 42; or, where 14.º-A of DL 220/2008 or n.º 5 applies, from
1 l/s but then with K equal to 64. The upstream dynamic pressure must assure the flow. -/
def RedeCarreteis.caudalEPressao (r : RedeCarreteis) : Prop :=
  let reduzivel := r.abrangida14A ∨
    (r.alimentacao = .redePublica ∧ redePublicaAdmitida r.categoria r.garantiasRedePublica)
  bocasEmFuncionamento r.totalBocas ≤ r.bocasAbertas ∧
  ((1500 ≤ r.caudal ∧ 42 ≤ r.coeficienteK) ∨ (reduzivel ∧ 1000 ≤ r.caudal ∧ r.coeficienteK = 64)) ∧
  assegura r.coeficienteK r.pressaoDinamica r.caudal

/-- Source: Portaria 1532/2008 [anexo] art. 167 n.os 1 a 7 (vigor 2020-08-01). Flow and pressure; independent pipes as a
rule; feed from the public network only under n.º 5, in all other cases from a private tank with booster pumps which,
if worked only by electricity, are backed by the emergency sources of 72.º; pressure gauges at the most unfavourable
points. -/
def RedeCarreteis.conforme (r : RedeCarreteis) : Prop :=
  r.caudalEPressao ∧ (r.canalizacaoIndependente ∨ r.excecaoCanalizacao) ∧
  (match r.alimentacao with
    | .redePublica => redePublicaAdmitida r.categoria r.garantiasRedePublica
    | .depositoComSobrepressores soEletrica emergencia => soEletrica → emergencia) ∧
  r.manometrosNosPontosDesfavoraveis

/-- The four-reel ceiling governs from seven reels on, so the whole network never has to supply more than 6 l/s. -/
theorem quatro_bocas (n : Nat) : bocasEmFuncionamento n = 4 ↔ 7 ≤ n := by
  simp only [bocasEmFuncionamento]; omega

/-- What the reduced regime of n.º 3 is worth: 1,5 l/s through the least K of 42 needs 4,592 bar at the reel; 1 l/s
through K = 64 needs 0,879 bar. -/
theorem pressao_necessaria (p : Nat) :
    (assegura 42 p 1500 ↔ 4592 ≤ p) ∧ (assegura 64 p 1000 ↔ 879 ≤ p) := by
  simp only [assegura]; omega

/-! ## 11. Dry and wet risers: 169 -/

/-- Hydrant outlets of one floor. -/
structure BocaPiso where
  pisoDoPlanoDeReferencia : Bool
  noPatamarDeAcessoOuCamara : Bool
  sinalizada : Bool
  duplaStorzDN50 : Bool
  /-- height of the axis above the floor -/
  cotaEixo : Nat
  /-- distance from the axis to the bottom of the niche or cabinet, if it is in one -/
  eixoABaseDoNicho : Option Nat

/-- Source: Portaria 1532/2008 [anexo] art. 169 n.os 1 a 3 (vigor 2020-08-01). On every floor, outlets on the access
landings of the vertical routes or in the fire lobbies, save on the floor of the reference plane, where they may be
elsewhere if signalled; double, storz coupling, DN 50, axis between 0,8 and 1,2 m; in view or in a niche or cabinet, if
this is signalled and leaves at least 0,5 m between the axis and its bottom. -/
def BocaPiso.conforme (b : BocaPiso) : Prop :=
  (b.noPatamarDeAcessoOuCamara ∨ (b.pisoDoPlanoDeReferencia ∧ b.sinalizada)) ∧
  b.duplaStorzDN50 ∧ 800 ≤ b.cotaEixo ∧ b.cotaEixo ≤ 1200 ∧
  (∀ d ∈ b.eixoABaseDoNicho, b.sinalizada ∧ 500 ≤ d)

/-- Source: Portaria 1532/2008 [anexo] art. 169 n.º 4 (vigor 2020-08-01). Siamese feeding inlet: signalled, outside the
building, by an access point of the fire brigade on the reference plane and, as a rule, at most 14 m from the riser. -/
def bocaSiamesaConforme (sinalizada noExterior juntoAcessoBombeirosNoPlanoReferencia excecaoARegra : Bool)
    (distColuna : Nat) : Prop :=
  sinalizada ∧ noExterior ∧ juntoAcessoBombeirosNoPlanoReferencia ∧ (distColuna ≤ 14000 ∨ excecaoARegra)

/-! ## 12. Sprinklers: 173, 174 -/

/-- A space, for the duty to have sprinklers. -/
structure EspacoSprinklers where
  ut : UT
  categoria : Nat
  emEdificio : Bool
  pisosAbaixoDoPlanoDeReferencia : Nat
  /-- specific provision of title VIII, chapter VI, for use VIII -/
  excecaoTituloVIII : Bool
  localDeRiscoD : Bool
  /-- height of the inner courtyard it adjoins, if any -/
  patioAdjacente : Option Nat
  dificilAcessoEElevadaCargaDeIncendio : Bool
  /-- the designer wants to double the maximum fire-compartment area (18.º n.º 6) -/
  pretendeDuplicarArea : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 173 n.º 1 a) (vigor 2020-08-01). Sprinklers in the uses of 18.º n.º 6 (all but
utilização-tipo I and class D places), for the purpose of doubling the fire-compartment area. -/
def EspacoSprinklers.alineaA (e : EspacoSprinklers) : Prop :=
  e.ut ≠ .I ∧ e.localDeRiscoD = false ∧ e.pretendeDuplicarArea

/-- Source: Portaria 1532/2008 [anexo] art. 173 n.º 1 b), c), e) e f) (vigor 2020-08-01). Sprinklers required: b) use II of
the 3rd category or above with a floor below the reference plane; c) uses III, VI, VII, VIII and XII of the 3rd category
or above, in buildings, save the exceptions of title VIII for use VIII; e) places next to inner courtyards higher than
20 m; f) places deemed hard to reach and with a high fire load. -/
def EspacoSprinklers.exigenciaPropria (e : EspacoSprinklers) : Prop :=
  (e.ut = .II ∧ 3 ≤ e.categoria ∧ 1 ≤ e.pisosAbaixoDoPlanoDeReferencia) ∨
  (e.ut ∈ [UT.III, .VI, .VII, .VIII, .XII] ∧ 3 ≤ e.categoria ∧ e.emEdificio ∧
    ¬ (e.ut = .VIII ∧ e.excecaoTituloVIII)) ∨
  (∃ h, e.patioAdjacente = some h ∧ 20000 < h) ∨
  e.dificilAcessoEElevadaCargaDeIncendio

/-- Source: Portaria 1532/2008 [anexo] art. 173 n.º 1 (vigor 2020-08-01). All the cases in which sprinklers "devem ser
utilizados". -/
def EspacoSprinklers.exigeSprinklers (e : EspacoSprinklers) : Prop := e.alineaA ∨ e.exigenciaPropria

/-- Doubling of the area under 18.º n.º 6 (outside this batch): full sprinkler cover, "sem que tal corresponda a uma
exigência explícita do presente regulamento". `exigido` is what counts as such a requirement. -/
def duplicacaoPermitida (e : EspacoSprinklers) (coberturaTotal : Bool) (exigido : Prop) : Prop :=
  e.alineaA ∧ coberturaTotal ∧ ¬ exigido

/-- Literal reading: 173.º n.º 1 a) is itself an explicit requirement. Then the doubling it serves is never allowed. -/
theorem duplicacao_literal_impossivel (e : EspacoSprinklers) (t : Bool) :
    ¬ duplicacaoPermitida e t e.exigeSprinklers := fun h => h.2.2 (.inl h.1)

/-- Useful reading: a) only states the condition of the option. The doubling is then open exactly to the spaces not
caught by b) to f); in particular never to uses III, VI, VII and XII of the 3rd category or above in buildings. -/
theorem duplicacao_util (e : EspacoSprinklers) :
    (duplicacaoPermitida e true e.exigenciaPropria ↔ e.alineaA ∧ ¬ e.exigenciaPropria) ∧
    (e.ut ∈ [UT.III, .VI, .VII, .XII] → 3 ≤ e.categoria → e.emEdificio →
      ¬ duplicacaoPermitida e true e.exigenciaPropria) := by
  refine ⟨by simp [duplicacaoPermitida], fun hu hc hed h => h.2.2 (.inr (.inl ⟨?_, hc, hed, ?_⟩))⟩
  · simp only [List.mem_cons, List.not_mem_nil, or_false] at hu ⊢
    rcases hu with h | h | h | h <;> simp [h]
  · rintro ⟨h8, -⟩
    rw [h8] at hu
    simp at hu

/-- Cases in which 173.º n.º 2 offers sprinklers as a compensatory measure. -/
inductive CasoCompensatorio where
  | postoTransformacaoExistente (localizacaoNaoConforme dieletricoLiquidoInflamavel : Bool)
  | aberturaEmElementoResistenteAoFogo
  | produtos (reagemPerigosamenteComAgua : Bool)
  | depositoLiquidosOuGasesInflamaveis
  | equipamentoIndustrial
  | localExistente (podeCumprirIntegralmenteMedidasPassivas : Bool)
  /-- the list is introduced by "nomeadamente" -/
  | outro (justificado : Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 173 n.º 2 (vigor 2020-08-01). Sprinklers may be used as a compensatory measure:
existing transformer stations badly placed and with inflammable liquid dielectric; openings in fire-resisting walls or
floors; products that do not react dangerously with water; stores of inflammable liquids or gases; industrial equipment;
existing places that cannot fully meet the passive measures; and similar cases. -/
def CasoCompensatorio.admitido : CasoCompensatorio → Prop
  | .postoTransformacaoExistente mal liq => mal ∧ liq
  | .aberturaEmElementoResistenteAoFogo | .depositoLiquidosOuGasesInflamaveis | .equipamentoIndustrial => True
  | .produtos reagem => reagem = false
  | .localExistente pode => pode = false
  | .outro j => j

/-- Types of sprinkler system. -/
inductive TipoSistema where
  | humido | seco | alternado | preAcao | diluvio
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 174 n.º 1 (vigor 2020-08-01). Types accepted, according to the risks and the
construction of the spaces: wet, dry, alternate, pre-action and deluge. -/
def tiposAceites : List TipoSistema := [.humido, .seco, .alternado, .preAcao, .diluvio]

/-- Source: Portaria 1532/2008 [anexo] art. 174 n.º 2 (vigor 2020-08-01). Type of the systems of 173.º: wet, except deluge in
stage boxes above 50 m² of stage spaces that can be isolated. -/
def tipoDevido (caixaDePalcoIsolavel : Bool) (area : Nat) : TipoSistema :=
  if caixaDePalcoIsolavel ∧ 500000 < area then .diluvio else .humido

/-- Broad reading (n.º 2 binds every system of 173.º, compensatory ones included): three of the five types accepted by
n.º 1 are never the type that n.º 2 imposes, whatever the space. -/
theorem tipos_aceites_sem_uso (t : TipoSistema) :
    (t ∈ tiposAceites ∧ ∀ palco area, tipoDevido palco area ≠ t) ↔ t = .seco ∨ t = .alternado ∨ t = .preAcao := by
  constructor
  · rintro ⟨-, h⟩
    cases t
    · exact absurd rfl (h false 0)
    · simp
    · simp
    · simp
    · exact absurd (by decide) (h true 500001)
  · intro h
    refine ⟨by rcases h with h | h | h <;> subst h <;> decide, fun p a => ?_⟩
    unfold tipoDevido
    split <;> rcases h with h | h | h <;> subst h <;> decide

/-- A sprinkler system as designed. -/
structure SistemaSprinklers where
  caixaDePalcoIsolavel : Bool
  area : Nat
  tipo : TipoSistema
  /-- values of quadro XXXVII (missing from the DB text) -/
  respeitaQuadroXXXVII : Bool
  /-- other parameters and norms of the technical specification of 172.º n.º 4 -/
  parametrosDaEspecificacao172 : Bool
  /-- calibration of the sprinklers, ºC ("usualmente para 68 ºC") -/
  calibracao : Nat
  aspersoresConformesEspecificacao172 : Bool
  depositoPrivativoECentralDeBombagem : Bool
  aguaConformeEspecificacao171 : Bool
  postosComandoAcessiveisESinalizados : Bool
  /-- the system is one of those that 173.º n.º 1 says "devem ser utilizados" (not a compensatory one of n.º 2) -/
  exigidoPor173N1 : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 174 n.os 1 a 3 e 5 (vigor 2020-08-01). Type among those accepted (n.º 1); the
type due (n.º 2) when `tipoSoDosObrigatorios` is false (broad reading: n.º 2 binds every system of 173.º) or the system is
one required by 173.º n.º 1 (narrow reading: "os sistemas a utilizar" are those that "devem ser utilizados"); quadro
XXXVII or the technical specification of 172.º n.º 4; sprinklers set (usually) at 68 ºC or under that specification; water from a
private tank with a pumping station, or under the specification of 171.º n.º 2; control posts accessible to the fire
brigade and signalled. -/
def SistemaSprinklers.conforme (tipoSoDosObrigatorios : Bool) (s : SistemaSprinklers) : Prop :=
  s.tipo ∈ tiposAceites ∧
  ((tipoSoDosObrigatorios = false ∨ s.exigidoPor173N1 = true) → s.tipo = tipoDevido s.caixaDePalcoIsolavel s.area) ∧
  (s.respeitaQuadroXXXVII ∨ s.parametrosDaEspecificacao172) ∧
  (s.calibracao = 68 ∨ s.aspersoresConformesEspecificacao172) ∧
  (s.depositoPrivativoECentralDeBombagem ∨ s.aguaConformeEspecificacao171) ∧
  s.postosComandoAcessiveisESinalizados

/-- Narrow reading: a dry, alternate or pre-action system is lawful as a compensatory measure (173.º n.º 2), provided its
other conditions hold; the broad reading rules it out. -/
theorem seco_compensatorio_so_na_leitura_restrita (s : SistemaSprinklers) (h : s.tipo = .seco)
    (hc : s.exigidoPor173N1 = false) (hs : s.respeitaQuadroXXXVII ∨ s.parametrosDaEspecificacao172)
    (h1 : s.calibracao = 68 ∨ s.aspersoresConformesEspecificacao172)
    (h2 : s.depositoPrivativoECentralDeBombagem ∨ s.aguaConformeEspecificacao171)
    (h3 : s.postosComandoAcessiveisESinalizados) :
    s.conforme true ∧ ¬ s.conforme false := by
  have hn : s.tipo ≠ tipoDevido s.caixaDePalcoIsolavel s.area := by
    rw [h]; unfold tipoDevido; split <;> decide
  refine ⟨⟨by rw [h]; decide, fun hh => ?_, hs, h1, h2, h3⟩, fun hh => hn (hh.2.1 (Or.inl rfl))⟩
  rcases hh with hh | hh <;> simp_all

end Law.Acts.Portaria_1532_2008.P004
