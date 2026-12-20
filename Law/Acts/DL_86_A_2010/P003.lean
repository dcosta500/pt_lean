/-!
# DL 86-A/2010, technical regulation on two- and three-wheel vehicles: batch 003

## Formalized
[anexo] arts. 125, 126, 128, 130, 133, 135, 141 (rear-view mirrors); 143, 146, 158, 161, 183, 188, 193 (emissions);
196, 197, 201, 202, 203 (fuel tanks); 207, 208 (anti-tampering).

## Modelling choices
* Exact integers; the unit is in the field name (`mm`, `decMm` = 0,1 mm, `centMm` = 0,01 mm, `decGrau` = 0,1º,
  `permil`, `Pa`, `W`, `g`). Percentages are integer inequalities.
* Tolerances "a (mais ou menos) t" are the closed interval [a - t, a + t] (`dentro`).
* Facts the text leaves to judgment or marks as approximate ("cerca de", "aproximadamente") are `Bool` inputs.
* Emission limits are in the tables of anexos XXXIII-A and XXXVII-A, whose content is not in the DB: the limit `L` is an
  input. The formulas of n.os 15 to 17 of anexo LXXVII are also absent, so speeds, mean times and mean lengths of
  combustion are inputs, never computed here.

## Readings
* 126.º n.º 3: "a excepção referida no número anterior" keeps the scope of n.º 2, exterior mirrors. "No interior da
  largura total" includes the limit itself. Only 127.º and 128.º are waived, never 129.º.
* 128.º n.º 6: the interior test n.º 1 refers only to the point of n.º 3, so the displacement of n.º 4 is available for
  exterior mirrors only.
* 130.º n.º 3: both the 1 cm limit and the reference to 122.º n.º 3 depend on "em caso de quebra do suporte".
* 141.º n.º 1: only the listed devices may reduce the view; another obstruction is not covered by the permission.
* 146.º n.º 10 and 161.º n.º 8: one of the three results may be anything up to 1,10 L (so also exactly L); the other two
  stay below L. The test is per pollutant (146.º n.º 11, 161.º n.º 9).
* 161.º n.º 10: "uma velocidade máxima permitida de 110 km/h" is read literally, as equal to 110 km/h.
* 161.º n.º 11 b): "número anterior" means alínea a).
* 197.º n.º 1 a) iv): 20 g per day is not an absolute maximum, because the text goes on to regulate losses above it: the
  tank then needs a second measurement at 296 K of at most 10 g. `permeabilidade_leituras_diferem` compares readings.
* 202.º n.º 12: "caso uma amostra em 10 arda" is exactly one; with two or more 203.º n.º 1 already gives the result.
* 208.º n.º 3: the category limit is 11 kW for category B (207.º c) ii)); for mopeds it is an input, except 25 km/h for
  the low-performance ones.

## Findings
* `art207_B_e_C_sobrepostas`, `art207_B_quase_sempre_C` (art. 207 c)): depends on the reading. The
  vehicles «subdividem-se numa das seguintes categorias», but every category B motorcycle of at
  least 68,75 kg also meets the definition of category C, and only category D excludes the others
  («que não pertençam às categorias B nem C»).
  - the definitions are taken one by one: the same motorcycle is in two categories of a subdivision;
  - B is the special class (up to 125 cm3 and 11 kW) and «numa» asks for a single category, so a
    motorcycle in B is not in C. No defect;
  - the overlap is accepted: art. 209 n.º 2 speaks of the «categoria ou categorias do veículo», and
    arts. 208 to 210 give rules only for A and B. No defect.
* `art202_marca_exacta_sem_resultado`: depends on the reading. N.º 10 gives a length when the
  burning «não atinja a marca dos 100 mm», and n.º 11 a speed when the sample burnt «para além dos
  100 mm».
  - literal: a sample burnt exactly to the mark gets neither, although 202.º n.º 12 («até ou para
    além dos 100 mm») and 203.º n.º 1 («ardido até à marca dos 100 mm») count it as burnt to the
    mark;
  - n.º 11 is read with n.º 12 and includes the mark (`resultadoAmostraCorrigido`, which gives every
    sample a result). No defect. `art202_leitura_corrigida_total` proves only that the two readings
    coincide away from the mark.
* `art135_n4_impossivel_sem_vidros`: depends on the reading. N.º 4 asks that exterior mirrors be
  «visíveis através da janela lateral ou da parte do pára-brisas que é varrida pelo
  limpa-pára-brisas».
  - it applies to every vehicle, as it has no exception and n.º 2 of the same article covers
    «veículos sem carroçaria»: a vehicle with neither glass cannot have a conforming exterior
    mirror;
  - it only addresses vehicles that have such a window or windscreen. No defect.

## Left out
The content of the annexes, figures, ISO and ASTM standards, UNECE RTG n.º 2 and the approval regulation; 193.º n.º 1
(a promise to indicate ISO methods).
-/

namespace Law.Acts.DL_86_A_2010.P003

/-- `x` lies within `a ± t`. -/
def dentro (x a t : Nat) : Prop := a ≤ x + t ∧ x ≤ a + t

/-! ## Rear-view mirrors -/

/-- The two classes of mirror of 121.º e): I (interior) and L (main exterior). -/
inductive Classe | I | L
  deriving DecidableEq, Repr

/-- Measured properties of the reflecting surface. `noite` is the coefficient in the night position, if there is one. -/
structure Superficie where
  esfericaConvexa : Bool
  raioMedioMm : Nat
  reflexaoPermil : Nat
  noitePermil : Option Nat
  diaReconheceCores : Bool

/-- Source: DL 86-A/2010 [anexo] art. 125 n.º 2 (vigor 1900-01-01). Mean radius `r`: at least 1200 mm in class I (no
maximum); from 1000 to 1500 mm in class L. -/
def raioConforme : Classe → Nat → Prop
  | .I, r => 1200 ≤ r
  | .L, r => 1000 ≤ r ∧ r ≤ 1500

/-- Source: DL 86-A/2010 [anexo] art. 125 n.º 3 (vigor 1900-01-01). Reflection of at least 40 %; with day and night
positions, the day position must show the colours of road signals and the night position must reflect at least 4 %. -/
def reflexaoConforme (s : Superficie) : Prop :=
  400 ≤ s.reflexaoPermil ∧ ∀ n, s.noitePermil = some n → s.diaReconheceCores ∧ 40 ≤ n

/-- Source: DL 86-A/2010 [anexo] art. 125 n.os 1 a 4 (vigor 1900-01-01). Whole rule: convex spherical surface, radius,
reflection, and the reflection requirements still met (`exposta`) after long exposure to weather in normal use. -/
def superficieConforme (c : Classe) (nova exposta : Superficie) : Prop :=
  nova.esfericaConvexa ∧ raioConforme c nova.raioMedioMm ∧ reflexaoConforme nova ∧ reflexaoConforme exposta

/-- Mounting facts for 126.º. Heights are above the ground. `alturaMinPartesMm` is the lowest part in any adjustment, with
the vehicle at its technically permissible total weight. `vaoMontagemMm` is the overall width reached by the mounting
elements. -/
structure Montagem where
  classe : Classe
  alturaMinPartesMm : Nat
  alturaMinMontagemMm : Nat
  vaoMontagemMm : Nat
  larguraPlanoFixacaoMm : Nat
  larguraMaxAFrenteMm : Nat

/-- Source: DL 86-A/2010 [anexo] art. 126 n.º 2 (vigor 1900-01-01). Exterior mirror with no part less than 2 m from the
ground. -/
def isencaoAltura (m : Montagem) : Prop := m.classe = .L ∧ 2000 ≤ m.alturaMinPartesMm

/-- Source: DL 86-A/2010 [anexo] art. 126 n.º 3 (vigor 1900-01-01). Overall width used for the second exception: at the
plane of the lower fixings, or at a point in front of it when that is wider. -/
def larguraReferencia (m : Montagem) : Nat := max m.larguraPlanoFixacaoMm m.larguraMaxAFrenteMm

/-- Source: DL 86-A/2010 [anexo] art. 126 n.º 3 (vigor 1900-01-01). Mounting elements at least 2 m high and inside the
overall width of the vehicle. -/
def isencaoMontagem (m : Montagem) : Prop :=
  m.classe = .L ∧ 2000 ≤ m.alturaMinMontagemMm ∧ m.vaoMontagemMm ≤ larguraReferencia m

instance (m : Montagem) : Decidable (isencaoAltura m) := by unfold isencaoAltura; infer_instance
instance (m : Montagem) : Decidable (isencaoMontagem m) := by unfold isencaoMontagem; infer_instance

/-- Source: DL 86-A/2010 [anexo] art. 126 n.os 1 a 3 (vigor 1900-01-01). Articles whose tests the mirror must undergo:
all three, or only 129.º when one of the exceptions applies. -/
def ensaiosExigidos (m : Montagem) : List Nat :=
  if isencaoAltura m ∨ isencaoMontagem m then [129] else [127, 128, 129]

/-- Source: DL 86-A/2010 [anexo] art. 126 n.º 4 (vigor 1900-01-01). Formalities when the exception of n.º 3 is the one
used: a description fixing the mounting position, the indelible symbol 2Δm on the arm, and a mention in the certificate. -/
def formalidadesIsencao (m : Montagem) (descricao simboloIndelevel noCertificado : Bool) : Prop :=
  isencaoMontagem m ∧ ¬ isencaoAltura m → descricao ∧ simboloIndelevel ∧ noCertificado

/-- The bending test of 129.º is always required, and an interior mirror is never exempt from the impact test. -/
theorem art126_limites_da_isencao (m : Montagem) :
    129 ∈ ensaiosExigidos m ∧ (m.classe = .I → ensaiosExigidos m = [127, 128, 129]) := by
  constructor
  · unfold ensaiosExigidos; split <;> simp
  · intro h; simp [ensaiosExigidos, isencaoAltura, isencaoMontagem, h]

/-- Where the hammer strikes: the centre of the reflecting surface (128.º n.º 3), or the edge of the housing at 45º to the
surface, in the horizontal plane through its centre. -/
inductive PontoImpacte | centroSuperficie | bordoCaixa45
  deriving DecidableEq, Repr

inductive Lado | reflectora | oposto
  deriving DecidableEq, Repr

structure Percussao where
  ponto : PontoImpacte
  lado : Lado
  /-- whether the point may be the displaced one of n.º 4 -/
  admiteN4 : Bool
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 128 n.º 6 (vigor 1900-01-01). Tests n.º 1 and n.º 2 for each class. -/
def percussoes : Classe → List Percussao
  | .I => [⟨.centroSuperficie, .reflectora, false⟩, ⟨.bordoCaixa45, .reflectora, false⟩]
  | .L => [⟨.centroSuperficie, .reflectora, true⟩, ⟨.centroSuperficie, .oposto, true⟩]

/-- Source: DL 86-A/2010 [anexo] art. 128 n.os 1 e 2 (vigor 1900-01-01). Set-up: fixing method of the maker, alignment as
installed, and the least favourable adjustments (each asked only of a mirror that has the adjustment). -/
structure Preparacao where
  fixacaoPreconizadaPeloFabricante : Bool
  eixosComoNoVeiculo : Bool
  regulavelEmRelacaoABase : Bool
  rebatimentoMaisDesfavoravel : Bool
  distanciaABaseRegulavel : Bool
  distanciaCaixaBaseMinima : Bool
  superficieMovelNaCaixa : Bool
  cantoSuperiorMaisSaliente : Bool

/-- Source: DL 86-A/2010 [anexo] art. 128 n.os 1 e 2 (vigor 1900-01-01). Set-up accepted. -/
def preparacaoConforme (p : Preparacao) : Prop :=
  p.fixacaoPreconizadaPeloFabricante ∧ p.eixosComoNoVeiculo ∧
  (p.regulavelEmRelacaoABase → p.rebatimentoMaisDesfavoravel) ∧
  (p.distanciaABaseRegulavel → p.distanciaCaixaBaseMinima) ∧
  (p.superficieMovelNaCaixa → p.cantoSuperiorMaisSaliente)

/-- How one strike was carried out. -/
structure Golpe where
  anguloQuedaGrau : Nat
  impacteComPenduloVertical : Bool
  /-- n.º 3: pendulum vertical, planes through the hammer centre also through the centre of the surface, swing parallel to
  the median longitudinal plane -/
  alinhamentoN3 : Bool
  elementosLimitamRetorno : Bool
  deslocado : Bool
  deslocamentoPerpendicularEMinimo : Bool
  esferaPeloMenosTangenteAoCilindro : Bool
  distanciaAoContornoMm : Nat
  pontoELadoDoEnsaio : Bool

/-- Source: DL 86-A/2010 [anexo] art. 128 n.º 4 (vigor 1900-01-01). Displacement of the impact point: perpendicular to the
axis of rotation, no more than needed, and either the hammer sphere still touches the cylinder of 122.º n.º 5 or the
contact is at least 10 mm from the outline of the reflecting surface. -/
def deslocamentoConforme (g : Golpe) : Prop :=
  g.deslocamentoPerpendicularEMinimo ∧ (g.esferaPeloMenosTangenteAoCilindro ∨ 10 ≤ g.distanciaAoContornoMm)

/-- Source: DL 86-A/2010 [anexo] art. 128 n.os 3 a 6 (vigor 1900-01-01). A strike is valid when the hammer falls from 60º,
hits at the vertical position, at the point and side of its test. The alignment of n.º 3 is not asked of interior test
n.º 2. Where n.º 4 is available, the point is displaced if, and only if, the mirror limits the return of the hammer. -/
def golpeConforme (e : Percussao) (g : Golpe) : Prop :=
  g.anguloQuedaGrau = 60 ∧ g.impacteComPenduloVertical ∧ g.pontoELadoDoEnsaio ∧
  (if e.ponto = .bordoCaixa45 then g.deslocado = false
   else if e.admiteN4 ∧ g.elementosLimitamRetorno then g.deslocado ∧ deslocamentoConforme g
   else g.deslocado = false ∧ g.alinhamentoN3)

/-- Result of one impact test as regards the pendulum and the support. -/
structure ResultadoChoque where
  coladoAoParaBrisas : Bool
  anguloDecGrau : Nat
  erroMedicaoDecGrau : Nat
  suporteQuebrou : Bool
  salienciaRestanteMm : Nat
  cumpre122n3 : Bool

/-- Source: DL 86-A/2010 [anexo] art. 130 n.os 1 a 3 (vigor 1900-01-01). After the strike the arm must reach at least 20º
from the vertical (measured to ±1º). Mirrors glued to the windscreen are exempt from that; if their support breaks, the
rest may not project more than 1 cm from the base and must satisfy 122.º n.º 3. -/
def choqueSuperado (r : ResultadoChoque) : Prop :=
  if r.coladoAoParaBrisas then r.suporteQuebrou → r.salienciaRestanteMm ≤ 10 ∧ r.cumpre122n3
  else 200 ≤ r.anguloDecGrau ∧ r.erroMedicaoDecGrau ≤ 10

/-- State of the reflecting surface after a test of 127.º to 129.º. -/
structure EstadoVidro where
  quebrou : Bool
  fragmentosAderentes : Bool
  descolamentoPorLadoDecMm : Nat
  estilhacosDestacados : Bool
  estilhacosPequenosNoPontoDeImpacte : Bool
  vidroDeSeguranca : Bool

/-- Source: DL 86-A/2010 [anexo] art. 130 n.º 4 (vigor 1900-01-01). The surface may not break, unless it is safety glass or
the fragments stay attached to the housing: detachment up to 2,4 mm on each side of the cracks is accepted, and so are
small splinters at the point of impact. -/
def vidroConforme (v : EstadoVidro) : Prop :=
  v.quebrou → v.vidroDeSeguranca ∨
    (v.fragmentosAderentes ∧ v.descolamentoPorLadoDecMm ≤ 24 ∧
      (v.estilhacosDestacados → v.estilhacosPequenosNoPontoDeImpacte))

/-- Marking of an approved mirror. -/
structure MarcaEspelho where
  aMm : Nat
  simbolo : Classe
  simboloJuntoAoRectangulo : Bool
  emParteEssencial : Bool
  indelevelELegivelInstalado : Bool

/-- Source: DL 86-A/2010 [anexo] art. 133 n.os 1 a 3 (vigor 1900-01-01). Mark with `a` of at least 6 mm, the symbol I or L
of the mirror's class close to the rectangle, on an essential part, indelible and legible once installed. -/
def marcaEspelhoConforme (c : Classe) (m : MarcaEspelho) : Prop :=
  6 ≤ m.aMm ∧ m.simbolo = c ∧ m.simboloJuntoAoRectangulo ∧ m.emParteEssencial ∧ m.indelevelELegivelInstalado

/-- Facts on the vehicle and on one installed mirror, for 135.º. `bordoInferiorMm` is taken at the maximum permissible gross
weight; `salienciaMm` is beyond the maximum width of the vehicle without mirrors; `centroAoPlanoMedioMm` is taken with the
handlebar straight and the mirror in its normal position. -/
structure Instalacao where
  classe : Classe
  comCarrocaria : Bool
  ladoDoCondutor : Bool
  temJanelaLateral : Bool
  temParaBrisasComLimpaVidros : Bool
  visivelPelaJanela : Bool
  visivelPelaParteVarrida : Bool
  estavel : Bool
  permiteVerRetaguarda : Bool
  centroAoPlanoMedioMm : Nat
  anguloDecGrau : Nat
  saliencaSoNecessariaAoCampo : Bool
  bordoInferiorMm : Nat
  salienciaMm : Nat

/-- Source: DL 86-A/2010 [anexo] art. 135 n.º 2 (vigor 1900-01-01). Vehicles without bodywork: centre of the mirror at least
280 mm from the median plane. -/
def distanciaCentro (i : Instalacao) : Prop := i.comCarrocaria = false → 280 ≤ i.centroAoPlanoMedioMm

/-- Source: DL 86-A/2010 [anexo] art. 135 n.º 4 (vigor 1900-01-01). Exterior mirrors must be visible through the side window
or the swept part of the windscreen. Literal text: no exception for a vehicle without them. -/
def visivelAtravesDoVidro (i : Instalacao) : Prop :=
  i.classe = .L → (i.temJanelaLateral ∧ i.visivelPelaJanela) ∨
    (i.temParaBrisasComLimpaVidros ∧ i.visivelPelaParteVarrida)

/-- Source: DL 86-A/2010 [anexo] art. 135 n.º 7 (vigor 1900-01-01). Exterior mirror on the driver's side: the angle between
the median plane and the plane through the mirror and the middle of the eye points is at most 55º. -/
def anguloCondutor (i : Instalacao) : Prop := i.classe = .L ∧ i.ladoDoCondutor → i.anguloDecGrau ≤ 550

/-- Source: DL 86-A/2010 [anexo] art. 135 n.os 8 e 9 (vigor 1900-01-01). Projection: no more than the field of view needs
and, for an exterior mirror whose lower edge is less than 2 m high, at most 0,20 m beyond the width of the vehicle. -/
def salienciaConforme (i : Instalacao) : Prop :=
  i.saliencaSoNecessariaAoCampo ∧ (i.classe = .L ∧ i.bordoInferiorMm < 2000 → i.salienciaMm ≤ 200)

/-- Source: DL 86-A/2010 [anexo] art. 135 n.º 10 (vigor 1900-01-01). A mirror may go beyond the maximum *permissible* width
of vehicles exactly when n.os 8 and 9 are met: the permissible width is no further limit. `excesso` says whether it does. -/
def larguraAdmissivelRespeitada (i : Instalacao) (excesso : Bool) : Prop := excesso → salienciaConforme i

/-- Source: DL 86-A/2010 [anexo] art. 135 n.os 1 a 4 e 7 a 9 (vigor 1900-01-01). Installation of one mirror. -/
def localizacaoConforme (i : Instalacao) : Prop :=
  i.estavel ∧ distanciaCentro i ∧ i.permiteVerRetaguarda ∧ visivelAtravesDoVidro i ∧ anguloCondutor i ∧
  salienciaConforme i

/-- Source: DL 86-A/2010 [anexo] art. 135 n.os 5 e 6 (vigor 1900-01-01). File of the field-of-view test: a chassis/cab needs
the maximum and minimum body widths stated by the maker and, if necessary, simulated by panels; every vehicle and mirror
configuration considered must be in the EC certificate. -/
def processoCampoVisao (chassisCabina largurasIndicadas simulacaoNecessaria simulada configuracoesNoCertificado : Bool) :
    Prop :=
  (chassisCabina → largurasIndicadas ∧ (simulacaoNecessaria → simulada)) ∧ configuracoesNoCertificado

/-- Finding that depends on the reading. If 135.º n.º 4 applies to every vehicle, one with neither
side window nor windscreen, such as an ordinary motorcycle, cannot have a conforming exterior
mirror, whatever its position; n.º 2 of the same article shows that vehicles without bodywork are
covered by the article. No defect if n.º 4 only addresses vehicles that have such a window or
windscreen. -/
theorem art135_n4_impossivel_sem_vidros (i : Instalacao) (hL : i.classe = .L) (hj : i.temJanelaLateral = false)
    (hp : i.temParaBrisasComLimpaVidros = false) : ¬ localizacaoConforme i := by
  rintro ⟨_, _, _, h, _⟩
  simp [visivelAtravesDoVidro, hL, hj, hp] at h

/-- Source: DL 86-A/2010 [anexo] art. 141 n.º 1 (vigor 1900-01-01). Interior mirror: head restraints, sun visors, rear wipers
and heating elements may together obstruct up to 15 % of the field of view, measured with the head restraints at their
lowest and the visors fully raised. `outrasPermil` is obstruction by anything else. -/
def obstrucaoInteriorAdmissivel (dispositivosPermil outrasPermil : Nat) (apoiosNoMinimo palasLevantadas : Bool) : Prop :=
  apoiosNoMinimo ∧ palasLevantadas ∧ outrasPermil = 0 ∧ dispositivosPermil ≤ 150

/-- Source: DL 86-A/2010 [anexo] art. 141 n.º 2 (vigor 1900-01-01). Exterior mirrors (classes L and III): obstruction that
counts against the field of view of 140.º. That caused by the body, its components and the cleaning elements of the mirror
is ignored only if it totals less than 10 %; from 10 % all of it counts. -/
def obstrucaoExteriorContada (carrocariaELimpezaPermil outrasPermil : Nat) : Nat :=
  (if carrocariaELimpezaPermil < 100 then 0 else carrocariaELimpezaPermil) + outrasPermil

/-! ## Emissions -/

/-- Source: DL 86-A/2010 [anexo] art. 143 b) (vigor 1900-01-01). Reference mass of a moped, in kg: mass in running order
plus 75 kg. Defined only if the unladen mass was taken with every tank filled to at least 90 %. -/
def massaReferencia (emOrdemDeMarchaKg enchimentoDepositosPct : Nat) : Option Nat :=
  if 90 ≤ enchimentoDepositosPct then some (emOrdemDeMarchaKg + 75) else none

/-- Source: DL 86-A/2010 [anexo] art. 158 b) (vigor 1900-01-01). Same rule for motorcycles and tricycles. -/
def massaReferenciaMotociclo : Nat → Nat → Option Nat := massaReferencia

/-- Source: DL 86-A/2010 [anexo] art. 143 c), art. 158 d) (vigor 1900-01-01). The three gaseous pollutants. -/
inductive Gas | CO | HC | NOx
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 143 c), art. 158 d) (vigor 1900-01-01). Only the nitrogen oxides are expressed as an
equivalent of another gas, NO2. -/
def expressoEmEquivalenteNO2 : Gas → Bool
  | .NOx => true
  | _ => false

inductive Combustivel | gasolina | diesel
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 158 d) i) e ii) (vigor 1900-01-01). Assumed hydrogen atoms per 100 carbon atoms in the
hydrocarbons: C1H1,85 for petrol and C1H1,86 for diesel. -/
def hidrogenioPorCemCarbono : Combustivel → Nat
  | .gasolina => 185
  | .diesel => 186

/-- What defines the vehicle model for emissions: equivalent inertia and engine/vehicle characteristics. -/
structure ElementosModelo (Caract : Type) where
  inerciaEquivalente : Nat
  caracteristicas : Caract

/-- Source: DL 86-A/2010 [anexo] art. 143 a) (vigor 1900-01-01). Mopeds are of the same model when both elements are the
same. -/
def mesmoModeloCiclomotor {C : Type} (a b : ElementosModelo C) : Prop :=
  a.inerciaEquivalente = b.inerciaEquivalente ∧ a.caracteristicas = b.caracteristicas

/-- Source: DL 86-A/2010 [anexo] art. 158 a) (vigor 1900-01-01). Motorcycles and tricycles are of the same model when they
have no *essential* difference in those elements or, as the list is open ("nomeadamente"), in others: judgments. -/
def mesmoModeloMotociclo (difEssencialInercia difEssencialCaracteristicas outraDifEssencial : Bool) : Prop :=
  difEssencialInercia = false ∧ difEssencialCaracteristicas = false ∧ outraDifEssencial = false

structure Catalisador where
  abrangidoPelaHomologacaoDoVeiculo : Bool
  destinadoASubstituirOriginal : Bool
  veiculoHomologadoNesteCapitulo : Bool
  tipoIndicadoNoAnexoXLIV : Bool
  vendidoPeloTitularComoUnidadeTecnica : Bool

/-- Source: DL 86-A/2010 [anexo] art. 143 d), art. 158 i) (vigor 1900-01-01). «Catalisador de origem». -/
def deOrigem (c : Catalisador) : Prop := c.abrangidoPelaHomologacaoDoVeiculo

/-- Source: DL 86-A/2010 [anexo] art. 143 e), art. 158 j) (vigor 1900-01-01). «Catalisador de substituição», which can be
approved as a technical unit. -/
def deSubstituicao (c : Catalisador) : Prop := c.destinadoASubstituirOriginal ∧ c.veiculoHomologadoNesteCapitulo

/-- Source: DL 86-A/2010 [anexo] art. 143 f), art. 158 l) (vigor 1900-01-01). «Catalisador de substituição de origem»: type
listed in n.º 4-A of anexo XLIV and marketed as a technical unit by the holder of the vehicle approval. -/
def deSubstituicaoDeOrigem (c : Catalisador) : Prop :=
  c.tipoIndicadoNoAnexoXLIV ∧ c.vendidoPeloTitularComoUnidadeTecnica

/-- Source: DL 86-A/2010 [anexo] art. 158 c) (vigor 1900-01-01). «Cárter do motor»: a space inside or outside the engine
joined to the oil sump by passages through which gases and vapours can escape. -/
def carterDoMotor (ligadoAoCarterDeOleo passagemDeGases : Bool) : Prop := ligadoAoCarterDeOleo ∧ passagemDeGases

/-- Source: DL 86-A/2010 [anexo] art. 158 e) (vigor 1900-01-01). «Dispositivo manipulador»: responds to operating variables
to change the emission control and make it less effective in normal use, unless its use is substantially included in the
certification test. -/
def dispositivoManipulador (respondeAVariaveis alteraControloEmissoes reduzEficaciaEmUsoNormal
    participacaoSubstancialNoEnsaio : Bool) : Prop :=
  respondeAVariaveis ∧ alteraControloEmissoes ∧ reduzEficaciaEmUsoNormal ∧ participacaoSubstancialNoEnsaio = false

/-- Source: DL 86-A/2010 [anexo] art. 158 f) (vigor 1900-01-01). «Estratégia irrazoável»: in normal operation, effectiveness
of the emission control below the level expected in the certification test. -/
def estrategiaIrrazoavel (condicoesNormais : Bool) (eficacia eficaciaEsperadaNoEnsaio : Nat) : Prop :=
  condicoesNormais ∧ eficacia < eficaciaEsperadaNoEnsaio

/-- Source: DL 86-A/2010 [anexo] art. 158 m) (vigor 1900-01-01). «Veículo híbrido eléctrico»: motorcycle, tricycle or
quadricycle driven from two on-board sources, a fuel and an electric storage device. -/
def hibridoElectrico (motocicloTricicloOuQuadriciclo combustivelABordo armazenagemElectricaABordo : Bool) : Prop :=
  motocicloTricicloOuQuadriciclo ∧ combustivelABordo ∧ armazenagemElectricaABordo

/-- Off-road characteristics. `relacaoCent` is the overall gear ratio in the highest gear, times 100. -/
structure ForaDeEstrada where
  assentoMm : Nat
  distanciaSoloMm : Nat
  depositoMl : Nat
  relacaoCent : Nat

/-- Source: DL 86-A/2010 [anexo] art. 158 g) (vigor 1900-01-01). «Motociclos de trial»: seat up to 700 mm, ground clearance
of at least 280 mm, tank up to 4 litres, overall ratio of at least 7,5. -/
def trial (m : ForaDeEstrada) : Prop :=
  m.assentoMm ≤ 700 ∧ 280 ≤ m.distanciaSoloMm ∧ m.depositoMl ≤ 4000 ∧ 750 ≤ m.relacaoCent

/-- Source: DL 86-A/2010 [anexo] art. 158 h) (vigor 1900-01-01). «Motociclos de enduro»: seat of at least 900 mm, ground
clearance of at least 310 mm, overall ratio of at least 6,0. -/
def enduro (m : ForaDeEstrada) : Prop :=
  900 ≤ m.assentoMm ∧ 310 ≤ m.distanciaSoloMm ∧ 600 ≤ m.relacaoCent

/-- No motorcycle is both trial and enduro; a seat between 701 and 899 mm makes it neither. -/
theorem art158_trial_enduro (m : ForaDeEstrada) :
    ¬ (trial m ∧ enduro m) ∧ (700 < m.assentoMm ∧ m.assentoMm < 900 → ¬ trial m ∧ ¬ enduro m) := by
  unfold trial enduro; omega

/-- Results of up to three type I tests for one pollutant (or one combination limited together), with its limit `L`.
`v2` and `v3` matter only if those tests are carried out. -/
structure Medida where
  L : Nat
  v1 : Nat
  v2 : Nat
  v3 : Nat

/-- Number of the three results that are not below the limit. -/
def naoInferiores (m : Medida) : Nat :=
  (if m.v1 < m.L then 0 else 1) + (if m.v2 < m.L then 0 else 1) + (if m.v3 < m.L then 0 else 1)

/-- Source: DL 86-A/2010 [anexo] art. 146 n.os 9 a 11 (vigor 2014-09-16). Three tests, one pollutant: every result below L,
except that one may be up to 10 % above it if the mean of the three is below L. -/
def tresEnsaiosOk (m : Medida) : Prop :=
  naoInferiores m ≤ 1 ∧ 10 * m.v1 ≤ 11 * m.L ∧ 10 * m.v2 ≤ 11 * m.L ∧ 10 * m.v3 ≤ 11 * m.L ∧
  m.v1 + m.v2 + m.v3 < 3 * m.L

/-- Source: DL 86-A/2010 [anexo] art. 161 n.os 7 a 9 (vigor 2014-09-16). Same rule for motorcycles and tricycles, also for
combinations of pollutants. -/
def tresEnsaiosOkMotociclo : Medida → Prop := tresEnsaiosOk

/-- Source: DL 86-A/2010 [anexo] art. 146 n.º 12 a) (vigor 2014-09-16). One test is enough: V1 ≤ 0,70 L for every pollutant.
Also used for 161.º n.º 11 a), which is the same. -/
def bastaUm (ms : List Medida) : Prop := ∀ m ∈ ms, 100 * m.v1 ≤ 70 * m.L

/-- Source: DL 86-A/2010 [anexo] art. 146 n.º 12 b) (vigor 2014-09-16). Two tests are enough: V1 ≤ 0,85 L for all, V1 > 0,70 L
for at least one, and for each V1 + V2 < 1,70 L and V2 < L. -/
def bastamDoisCiclomotor (ms : List Medida) : Prop :=
  (∀ m ∈ ms, 100 * m.v1 ≤ 85 * m.L) ∧ (∃ m ∈ ms, 70 * m.L < 100 * m.v1) ∧
  ∀ m ∈ ms, 100 * (m.v1 + m.v2) < 170 * m.L ∧ m.v2 < m.L

/-- Source: DL 86-A/2010 [anexo] art. 161 n.º 11 b) (vigor 2014-09-16). Two tests are enough: alínea a) not met and, for each
pollutant, V1 ≤ 0,85 L, V1 + V2 ≤ 1,70 L and V2 ≤ L (not strict, unlike 146.º). -/
def bastamDoisMotociclo (ms : List Medida) : Prop :=
  ¬ bastaUm ms ∧ ∀ m ∈ ms, 100 * m.v1 ≤ 85 * m.L ∧ 100 * (m.v1 + m.v2) ≤ 170 * m.L ∧ m.v2 ≤ m.L

instance (ms : List Medida) : Decidable (bastaUm ms) := by unfold bastaUm; infer_instance
instance (ms : List Medida) : Decidable (bastamDoisCiclomotor ms) := by unfold bastamDoisCiclomotor; infer_instance
instance (ms : List Medida) : Decidable (bastamDoisMotociclo ms) := by unfold bastamDoisMotociclo; infer_instance

/-- Source: DL 86-A/2010 [anexo] art. 146 n.os 9 e 12 (vigor 2014-09-16). Number of type I tests for a moped. -/
def numeroEnsaiosCiclomotor (ms : List Medida) : Nat :=
  if bastaUm ms then 1 else if bastamDoisCiclomotor ms then 2 else 3

/-- Source: DL 86-A/2010 [anexo] art. 161 n.os 7 e 11 (vigor 2014-09-16). Number of type I tests for a motorcycle or
tricycle. -/
def numeroEnsaiosMotociclo (ms : List Medida) : Nat :=
  if bastaUm ms then 1 else if bastamDoisMotociclo ms then 2 else 3

/-- Source: DL 86-A/2010 [anexo] art. 146 n.os 9 a 12 (vigor 2014-09-16). Emission limits met: by one or two tests when the
reduced number is enough, otherwise by the three-test rule for each pollutant. -/
def limitesCumpridosCiclomotor (ms : List Medida) : Prop :=
  bastaUm ms ∨ bastamDoisCiclomotor ms ∨ ∀ m ∈ ms, tresEnsaiosOk m

/-- Source: DL 86-A/2010 [anexo] art. 161 n.os 7 a 11 (vigor 2014-09-16). The same for motorcycles and tricycles. -/
def limitesCumpridosMotociclo (ms : List Medida) : Prop :=
  bastaUm ms ∨ bastamDoisMotociclo ms ∨ ∀ m ∈ ms, tresEnsaiosOkMotociclo m

/-- The two-test condition for mopeds is strictly harder: it implies that for motorcycles, and a second result exactly at the
limit passes only for motorcycles. -/
theorem dois_ensaios_146_mais_exigente :
    (∀ ms, bastamDoisCiclomotor ms → bastamDoisMotociclo ms) ∧
    bastamDoisMotociclo [⟨100, 60, 100, 0⟩, ⟨100, 80, 80, 0⟩] ∧
    ¬ bastamDoisCiclomotor [⟨100, 60, 100, 0⟩, ⟨100, 80, 80, 0⟩] := by
  refine ⟨?_, by decide, by decide⟩
  rintro ms ⟨h1, ⟨m, hm, hgt⟩, h3⟩
  refine ⟨fun h => ?_, fun x hx => ?_⟩
  · have := h m hm; omega
  · have := h1 x hx; have := h3 x hx; omega

/-- A first result more than 10 % above the limit is final: no second and third results can save the vehicle. -/
theorem primeiro_acima_de_110_reprova (ms : List Medida) (m : Medida) (hm : m ∈ ms) (h : 11 * m.L < 10 * m.v1) :
    ¬ limitesCumpridosCiclomotor ms ∧ ¬ limitesCumpridosMotociclo ms := by
  constructor
  · rintro (h1 | ⟨h1, _⟩ | h1)
    · have := h1 m hm; omega
    · have := h1 m hm; omega
    · have := (h1 m hm).2.1; omega
  · rintro (h1 | ⟨_, h1⟩ | h1)
    · have := h1 m hm; omega
    · have := (h1 m hm).1; omega
    · have := (h1 m hm).2.1; omega

/-- The mean is a separate requirement: one result 10 % above the limit and two 1 % below it fail. -/
theorem media_nao_redundante :
    ¬ tresEnsaiosOk ⟨100, 110, 99, 99⟩ ∧ naoInferiores ⟨100, 110, 99, 99⟩ = 1 := by
  refine ⟨?_, by decide⟩
  simp [tresEnsaiosOk]

/-- Source: DL 86-A/2010 [anexo] art. 146 n.º 3 (vigor 2014-09-16). The seven modes of an elementary cycle, in order. -/
inductive Modo | marchaLenta | aceleracao | velocidadeEstabilizada | desaceleracao | regimeEstabilizado
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 146 n.º 3 (vigor 2014-09-16). Sequence of modes of one elementary cycle. -/
def cicloElementar : List Modo :=
  [.marchaLenta, .aceleracao, .velocidadeEstabilizada, .desaceleracao, .regimeEstabilizado, .desaceleracao, .marchaLenta]

/-- One phase of the moped test as carried out. `saco` is the number of the sampling bag. -/
structure Fase where
  duracaoS : Nat
  ciclos : List (List Modo)
  semInterrupcao : Bool
  saco : Nat
  concentracoesDeterminadasEmSeparado : Bool
  distanciaRegistada : Bool

/-- Source: DL 86-A/2010 [anexo] art. 146 n.os 2, 3, 5 e 7 (vigor 2014-09-16). A phase: 448 s, four elementary cycles,
uninterrupted, gases sampled in its own bag and analysed separately, distance recorded at the end. -/
def faseConforme (saco : Nat) (f : Fase) : Prop :=
  f.duracaoS = 448 ∧ f.ciclos = List.replicate 4 cicloElementar ∧ f.semInterrupcao ∧ f.saco = saco ∧
  f.concentracoesDeterminadasEmSeparado ∧ f.distanciaRegistada

/-- Source: DL 86-A/2010 [anexo] art. 146 n.os 2 a 8 (vigor 2014-09-16). Type I test of a moped: cold phase (bag 1) followed
without delay by the hot phase (bag 2), on a roller bench with brake and flywheel, constant flow of diluted gas, volumes
measured and added, anexo XXXIII followed. -/
def ensaioIConforme (fria quente : Fase) (bancoDeRolos seguidasSemDemora caudalConstante volumesSomados
    anexoXXXIII : Bool) : Prop :=
  bancoDeRolos ∧ faseConforme 1 fria ∧ seguidasSemDemora ∧ faseConforme 2 quente ∧ caudalConstante ∧ volumesSomados ∧
  anexoXXXIII

inductive CategoriaL | L1e | L2e | L3e | L4e | L5e | L6e | L7e
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 146 n.º 13 (vigor 2014-09-16). Vehicles that must be approved as Euro 3 under this
article: L1e, L2e and L6e meeting the Euro 3 limits (`ms` built with those limits) and the type I requirements. -/
def homologarEuro3 (c : CategoriaL) (ms : List Medida) (requisitosEnsaio : Bool) : Prop :=
  (c = .L1e ∨ c = .L2e ∨ c = .L6e) ∧ limitesCumpridosCiclomotor ms ∧ requisitosEnsaio

/-- Lines of the limits table of anexo XXXVII-A. -/
inductive Linha | A | B | C
  deriving DecidableEq, Repr

inductive InicioRecolha | aposPreCondicionamento | ateAoArranque
  deriving DecidableEq, Repr

/-- Cycles of the type I test of motorcycles and tricycles. Sampling ends with the final idling period of the last cycle. -/
structure Ciclos where
  preCondicionamento : Nat
  urbanos : Nat
  extraUrbanos : Nat
  inicio : InicioRecolha
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 161 n.º 1 (vigor 2014-09-16). Line A: two urban cycles to precondition and four sampled.
Line B: six urban cycles sampled from engine start or before, plus one extra-urban cycle from 150 cm3. Line C belongs to
the alternative procedure (n.os 13 and 14), so n.º 1 gives no cycles for it. -/
def ciclosEnsaioI : Linha → (cilindradaCm3 : Nat) → Option Ciclos
  | .A, _ => some ⟨2, 4, 0, .aposPreCondicionamento⟩
  | .B, c => some ⟨0, 6, if c < 150 then 0 else 1, .ateAoArranque⟩
  | .C, _ => none

/-- Lines A and B both run six urban cycles; what changes is that line B also samples the first two (cold start). -/
theorem seis_ciclos_urbanos (l : Linha) (c : Nat) (k : Ciclos) (h : ciclosEnsaioI l c = some k) :
    k.preCondicionamento + k.urbanos = 6 := by
  cases l <;> simp [ciclosEnsaioI] at h <;> subst h <;> rfl

/-- Source: DL 86-A/2010 [anexo] art. 161 n.º 7 (vigor 2014-09-16). Line of limits by year: A for 2003, B for 2006. -/
def linhaDoAno : Nat → Option Linha
  | 2003 => some .A
  | 2006 => some .B
  | _ => none

/-- Source: DL 86-A/2010 [anexo] art. 161 n.º 10 (vigor 2014-09-16). Line B: maximum speed of the extra-urban cycle limited to
90 km/h for motorcycles with a maximum permitted speed of 110 km/h. `none`: this paragraph sets no limit. -/
def limiteExtraUrbanoKmh (l : Linha) (motociclo : Bool) (velocidadeMaximaKmh : Nat) : Option Nat :=
  if l = .B ∧ motociclo ∧ velocidadeMaximaKmh = 110 then some 90 else none

/-- Procedure chosen by the manufacturer. -/
inductive Procedimento | numeroUm | rtg2
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 161 n.º 13 (vigor 2014-09-16). RTG n.º 2 of the UNECE is an option for motorcycles
only; the procedure of n.º 1 is always open. -/
def procedimentoAdmitido (p : Procedimento) (motociclo : Bool) : Prop := p = .rtg2 → motociclo

/-- Source: DL 86-A/2010 [anexo] art. 161 n.os 7, 13 e 14 (vigor 2014-09-16). Limits to meet: line C with RTG n.º 2,
otherwise the line of the year. -/
def linhaAplicavel (p : Procedimento) (ano : Nat) : Option Linha :=
  match p with
  | .rtg2 => some .C
  | .numeroUm => linhaDoAno ano

/-- Source: DL 86-A/2010 [anexo] art. 161 n.os 13 e 14 (vigor 2014-09-16). Which paragraphs of the article govern the test:
RTG n.º 2 replaces n.º 1 and sets aside n.os 2 to 6. -/
def numeroAplicavel (p : Procedimento) (n : Nat) : Bool :=
  decide (1 ≤ n ∧ n ≤ 14) && (match p with | .numeroUm => true | .rtg2 => decide (7 ≤ n))

/-- Source: DL 86-A/2010 [anexo] art. 161 n.os 2 a 6 (vigor 2014-09-16). Conduct of the test under n.º 1: anexo XXXVI,
roller bench with load and inertia simulation, exhaust diluted, proportional sample in bags, total volume measured. Not
asked under RTG n.º 2. -/
def execucaoConforme (p : Procedimento) (anexoXXXVI bancoDeRolos diluidos amostraProporcional volumeMedido : Bool) : Prop :=
  p = .numeroUm → anexoXXXVI ∧ bancoDeRolos ∧ diluidos ∧ amostraProporcional ∧ volumeMedido

/-- Source: DL 86-A/2010 [anexo] art. 161 n.º 12 (vigor 2014-09-16). Records: results in the document of anexo VI-A and the
Euro standard number at point 46.2 of anexo IV of the approval regulation. -/
def registoConforme (dadosNoAnexoVIA numeroEuroNoPonto46_2 : Bool) : Prop := dadosNoAnexoVIA ∧ numeroEuroNoPonto46_2

/-- Marking of a part of a replacement catalyst system. -/
structure MarcaCatalisador where
  pecaDeFixacaoOuTubo : Bool
  marcaConformeArt12 : Bool
  informacoesArt184 : Bool
  legivelEIndelevel : Bool
  visivelMontadoPossivel : Bool
  visivelMontado : Bool
  aMm : Nat

/-- Source: DL 86-A/2010 [anexo] art. 183 n.os 1 a 3 (vigor 1900-01-01). Approved replacement catalysts, except fixings and
pipes, carry the approval mark with the details of 184.º, legible, indelible, visible when mounted if possible, with `a` of
at least 3 mm. -/
def marcaCatalisadorConforme (m : MarcaCatalisador) : Prop :=
  m.pecaDeFixacaoOuTubo = false →
    m.marcaConformeArt12 ∧ m.informacoesArt184 ∧ m.legivelEIndelevel ∧ (m.visivelMontadoPossivel → m.visivelMontado) ∧
    3 ≤ m.aMm

/-- Source: DL 86-A/2010 [anexo] art. 188 n.º 3 (vigor 1900-01-01). `medido` deviates from `origem` by at most 5 %, up or
down. -/
def desvioAte5 (origem medido : Nat) : Prop := 95 * origem ≤ 100 * medido ∧ 100 * medido ≤ 105 * origem

/-- Source: DL 86-A/2010 [anexo] art. 188 n.os 1 a 3 (vigor 1900-01-01). Performance with the replacement catalyst is
comparable when both catalysts are new, mounted in turn on the vehicle of 181.º n.º 4 a) and measured under the same
conditions, and both maximum power and maximum speed stay within 5 % of those with the original. -/
def desempenhoComparavel (ambosNovos mesmoVeiculo181 mesmasCondicoes : Bool)
    (potOrigem potSubst velOrigem velSubst : Nat) : Prop :=
  ambosNovos ∧ mesmoVeiculo181 ∧ mesmasCondicoes ∧ desvioAte5 potOrigem potSubst ∧ desvioAte5 velOrigem velSubst

/-- Limits stated for one property of the diesel reference fuel (any unit), and the reproducibility `R` of its method. -/
inductive Especificacao
  | soMaximo (maximo R : Nat)
  | minimoEMaximo (minimo maximo R : Nat)

/-- Source: DL 86-A/2010 [anexo] art. 193 n.º 4 (vigor 1900-01-01). How limits are set: a lone maximum is at least 2R above
zero; a minimum and a maximum are at least 4R apart. -/
def especificacaoValida : Especificacao → Prop
  | .soMaximo M R => 2 * R ≤ M
  | .minimoEMaximo m M R => m + 4 * R ≤ M

/-- Source: DL 86-A/2010 [anexo] art. 193 n.º 5 (vigor 1900-01-01). Twice the value the fuel maker must aim at: zero when the
maximum is 2R, the mean when there are a minimum and a maximum; for a lone maximum other than 2R the text gives none. -/
def dobroDoAlvo : Especificacao → Option Nat
  | .soMaximo M R => if M = 2 * R then some 0 else none
  | .minimoEMaximo m M _ => some (m + M)

/-- Aiming at the value of n.º 5 always leaves a margin of at least 2R to each limit (all quantities doubled). -/
theorem art193_margem_2R (m M R t : Nat) :
    (especificacaoValida (.soMaximo M R) → dobroDoAlvo (.soMaximo M R) = some t → t + 2 * (2 * R) ≤ 2 * M) ∧
    (especificacaoValida (.minimoEMaximo m M R) → dobroDoAlvo (.minimoEMaximo m M R) = some t →
      2 * m + 2 * (2 * R) ≤ t ∧ t + 2 * (2 * R) ≤ 2 * M) := by
  simp only [especificacaoValida, dobroDoAlvo, Option.some.injEq]
  constructor
  · intro _ h
    split at h
    · simp at h; omega
    · simp at h
  · omega

/-- Source: DL 86-A/2010 [anexo] art. 193 n.º 2 (vigor 1900-01-01). The «destilação» percentage is the total evaporated,
losses included. -/
def percentagemDestilacao (recuperado perdas : Nat) : Nat := recuperado + perdas

/-- Source: DL 86-A/2010 [anexo] art. 193 n.os 3 e 6 (vigor 1900-01-01). Composition: only straight-run and cracked
distillates (desulphurisation is allowed, so it is not a condition), no metallic additives; compliance with the
specifications is checked under ASTM D 3244. -/
def gasoleoAdmitido (soDestiladosDirectosOuCracking aditivosMetalicos cumpreEspecificacoesD3244 : Bool) : Prop :=
  soDestiladosDirectosOuCracking ∧ aditivosMetalicos = false ∧ cumpreEspecificacoesD3244

/-- Source: DL 86-A/2010 [anexo] art. 193 n.º 7 (vigor 1900-01-01). If thermal efficiency is needed, the calorific value *may*
be computed with the formula of n.º 15 of anexo LXXVII (input `formula`, absent from the DB) instead of being measured. -/
def poderCalorificoAceite (valor medido formula : Nat) : Prop := valor = medido ∨ valor = formula

/-! ## Fuel tanks -/

/-- Source: DL 86-A/2010 [anexo] art. 196 n.º 1 (vigor 1900-01-01). Same type of tank: same maker and no essential difference
in design, construction or materials. -/
def mesmoTipoReservatorio (mesmoFabricante diferencasEssenciais : Bool) : Prop :=
  mesmoFabricante ∧ diferencasEssenciais = false

/-- Source: DL 86-A/2010 [anexo] art. 196 n.º 4 (vigor 1900-01-01). Absolute pressure of the leak test, in Pa: double the
relative service pressure (`2 * servico` above atmospheric pressure `atm`), and never less than 130 kPa absolute. -/
def pressaoEstanquidadeAbs (atm servico : Nat) : Nat := max (atm + 2 * servico) 130000

/-- General facts on a tank. -/
structure Reservatorio where
  materiaisApropriados : Bool
  semCargaElectrostaticaPerigosa : Bool
  resisteACorrosao : Bool
  pressaoServicoPa : Nat
  /-- highest absolute pressure at which the leak test was passed -/
  estanqueAtePaAbs : Nat
  compensaSobrepressaoAutomaticamente : Bool
  ventilacaoSemRiscoDeInflamacao : Bool
  /-- worst loss through the cap or the pressure devices, also with the tank overturned -/
  gotejarGMin : Nat

/-- Source: DL 86-A/2010 [anexo] art. 196 n.os 2 a 6 (vigor 1900-01-01). General requirements: suitable materials, no
dangerous static charge, corrosion resistance, leak test at the pressure above, automatic pressure relief, safe vents, and
no escape of fuel beyond a drip of 30 g/min, even overturned. -/
def reservatorioConforme (atm : Nat) (r : Reservatorio) : Prop :=
  r.materiaisApropriados ∧ r.semCargaElectrostaticaPerigosa ∧ r.resisteACorrosao ∧
  pressaoEstanquidadeAbs atm r.pressaoServicoPa ≤ r.estanqueAtePaAbs ∧ r.compensaSobrepressaoAutomaticamente ∧
  r.ventilacaoSemRiscoDeInflamacao ∧ r.gotejarGMin ≤ 30

inductive EnsaioReservatorio | permeabilidade | choque | mecanica | combustivel | fogo | temperaturaElevada
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 197 n.º 1 (vigor 1900-01-01). Tests of a tank, in the order they must be done. Only
tanks of non-metallic material undergo them. -/
def sequenciaEnsaios (materialMetalico : Bool) : List EnsaioReservatorio :=
  if materialMetalico then [] else [.permeabilidade, .choque, .mecanica, .combustivel, .fogo, .temperaturaElevada]

/-- Permeability test. Losses are daily averages in mg, already taking account of loss by pressure compensation. -/
structure Permeabilidade where
  combustivelReferencia : Bool
  temperaturaK : Nat
  enchimentoPct : Nat
  preRepousoDias : Nat
  perdaDePesoConstante : Bool
  esvaziadoEReenchidoA50 : Bool
  fechadoATemperaturaDeEnsaio : Bool
  ensaioDias : Nat
  perda313MgDia : Nat
  /-- second measurement, at the stated ambient temperature (K) and with the resulting loss -/
  segunda : Option (Nat × Nat)
  compensacaoDePressao : Bool
  compensacaoNoRelatorioENaPerda : Bool

/-- Source: DL 86-A/2010 [anexo] art. 197 n.º 1 a) i) a iii) e v) (vigor 1900-01-01). Procedure: 313 ± 2 K, reference fuel,
tank half full and vented for at least four weeks and until the weight loss is constant, refilled to 50 %, closed at test
temperature, loss measured over eight weeks; pressure compensation, if used, is reported and taken into account. -/
def permeabilidadeProcedimento (p : Permeabilidade) : Prop :=
  p.combustivelReferencia ∧ dentro p.temperaturaK 313 2 ∧ p.enchimentoPct = 50 ∧ 28 ≤ p.preRepousoDias ∧
  p.perdaDePesoConstante ∧ p.esvaziadoEReenchidoA50 ∧ p.fechadoATemperaturaDeEnsaio ∧ p.ensaioDias = 56 ∧
  (p.compensacaoDePressao → p.compensacaoNoRelatorioENaPerda)

/-- Source: DL 86-A/2010 [anexo] art. 197 n.º 1 a) iv) (vigor 1900-01-01). Result: at most 20 g per 24 hours on average; above
that, a second measurement at 296 ± 2 K must be made and may not exceed 10 g per 24 hours. -/
def permeabilidadeResultado (p : Permeabilidade) : Prop :=
  p.perda313MgDia ≤ 20000 ∨ ∃ t q, p.segunda = some (t, q) ∧ dentro t 296 2 ∧ q ≤ 10000

/-- The other reading of iv): 20 g is an absolute maximum and the second measurement cannot save the tank. -/
def permeabilidadeLeituraEstrita (p : Permeabilidade) : Prop := p.perda313MgDia ≤ 20000

/-- The two readings differ exactly for tanks that lose more than 20 g at 313 K and at most 10 g at 296 K. -/
theorem permeabilidade_leituras_diferem (p : Permeabilidade) :
    (permeabilidadeResultado p ∧ ¬ permeabilidadeLeituraEstrita p) ↔
    (20000 < p.perda313MgDia ∧ ∃ t q, p.segunda = some (t, q) ∧ dentro t 296 2 ∧ q ≤ 10000) := by
  unfold permeabilidadeResultado permeabilidadeLeituraEstrita
  constructor
  · rintro ⟨h | h, hn⟩
    · exact absurd h hn
    · exact ⟨by omega, h⟩
  · rintro ⟨h, h2⟩
    exact ⟨.inr h2, by omega⟩

/-- Impact test. `congelaK` is the freezing point of the coolant. -/
structure ChoqueReservatorio where
  cheioCapacidadeNominal : Bool
  aguaEtilenoGlicol50 : Bool
  liquidoNaoAtacaMaterial : Bool
  congelaK : Nat
  temperaturaConteudoK : Nat
  arrefecidoPreviamente : Bool
  minutosATemperaturaDeEnsaio : Nat
  piramideTriangularEquilatera : Bool
  raioArestasMm : Nat
  massaKg : Nat
  energiaJ : Nat
  pontosDeRiscoEnsaiados : Bool
  fugaAposChoqueIsolado : Bool

/-- Source: DL 86-A/2010 [anexo] art. 197 n.º 1 b) (vigor 1900-01-01). Impact test: full tank, half water and ethylene glycol
or another harmless coolant freezing below 243 ± 2 K, contents at 253 ± 5 K (kept there at least one hour if filled with
pre-cooled liquid), pyramid of 15 kg and 3 mm radius, at least 30 J, on the points at risk, and no leak after one blow. -/
def choqueReservatorioConforme (c : ChoqueReservatorio) : Prop :=
  c.cheioCapacidadeNominal ∧ (c.aguaEtilenoGlicol50 ∨ (c.liquidoNaoAtacaMaterial ∧ c.congelaK < 245)) ∧
  dentro c.temperaturaConteudoK 253 5 ∧ (c.arrefecidoPreviamente → 60 ≤ c.minutosATemperaturaDeEnsaio) ∧
  c.piramideTriangularEquilatera ∧ c.raioArestasMm = 3 ∧ c.massaKg = 15 ∧ 30 ≤ c.energiaJ ∧
  c.pontosDeRiscoEnsaiados ∧ c.fugaAposChoqueIsolado = false

/-- Source: DL 86-A/2010 [anexo] art. 197 n.º 1 c) i) (vigor 1900-01-01). Relative test pressure `q`, in Pa, for a tank designed
for relative pressure `p`: at least 30 kPa and, if `p` exceeds 15 kPa, double `p`. -/
def pressaoMecanicaConforme (p q : Nat) : Prop := 30000 ≤ q ∧ (15000 < p → q = 2 * p)

/-- Source: DL 86-A/2010 [anexo] art. 197 n.º 1 c) (vigor 1900-01-01). Mechanical resistance: tank full of water at 326 ± 2 K,
at that pressure, closed for five hours, not pierced and still fit for use (judged with regard to its mounting). -/
def mecanicaConforme (cheioAgua : Bool) (temperaturaK p q horasFechado : Nat) (perfurado aptoAUso : Bool) : Prop :=
  cheioAgua ∧ dentro temperaturaK 326 2 ∧ pressaoMecanicaConforme p q ∧ horasFechado = 5 ∧ perfurado = false ∧ aptoAUso

/-- Any pressure accepted by 197.º c) also reaches the level of 196.º n.º 4, provided that atmospheric pressure is at least
100 kPa. For a low-pressure tank tested at just 30 kPa the condition is also necessary. -/
theorem art197_cobre_art196 (atm p q : Nat) (h : pressaoMecanicaConforme p q) :
    (100000 ≤ atm → pressaoEstanquidadeAbs atm p ≤ atm + q) ∧
    (p ≤ 15000 → q = 30000 → (pressaoEstanquidadeAbs atm p ≤ atm + q ↔ 100000 ≤ atm)) := by
  unfold pressaoMecanicaConforme at h
  unfold pressaoEstanquidadeAbs
  omega

/-- Source: DL 86-A/2010 [anexo] art. 197 n.º 1 d) (vigor 1900-01-01). Fuel resistance: six samples of about equal thickness
from flat faces, pulled at 296 ± 2 K and 50 mm/min, before and at the end of the pre-rest period. The yield limit is also
measured, but the material is accepted on the tensile strength alone: a difference of at most 25 % of the initial value. -/
def resistenciaCombustivelConforme (amostras : Nat) (facesPlanasMesmaEspessura : Bool) (temperaturaK velocidadeMmMin : Nat)
    (limiteElasticoDeterminado : Bool) (roturaInicial roturaFinal : Nat) : Prop :=
  amostras = 6 ∧ facesPlanasMesmaEspessura ∧ dentro temperaturaK 296 2 ∧ velocidadeMmMin = 50 ∧
  limiteElasticoDeterminado ∧ 75 * roturaInicial ≤ 100 * roturaFinal ∧ 100 * roturaFinal ≤ 125 * roturaInicial

/-- Source: DL 86-A/2010 [anexo] art. 197 n.º 1 e) (vigor 1900-01-01). Fire resistance: flame speed of at most 0,64 mm/s in the
test of section II (unit: 0,01 mm/s). -/
def fogoConforme (velocidadeCentMmS : Nat) : Prop := velocidadeCentMmS ≤ 64

/-- Source: DL 86-A/2010 [anexo] art. 197 n.º 1 f) (vigor 1900-01-01). High temperature: tank half full of water at 293 ± 2 K,
one hour at 343 ± 2 K ambient in a device that reproduces the mounting; no permanent deformation, no leak, fit for use. -/
def temperaturaElevadaConforme (enchimentoPct aguaK ambienteK minutos : Nat) (montagemConsiderada deformacaoPermanente fuga
    aptoAUso : Bool) : Prop :=
  enchimentoPct = 50 ∧ dentro aguaK 293 2 ∧ dentro ambienteK 343 2 ∧ minutos = 60 ∧ montagemConsiderada ∧
  deformacaoPermanente = false ∧ fuga = false ∧ aptoAUso

/-- One flammability sample. -/
structure Amostra where
  comprimentoDecMm : Nat
  larguraDecMm : Nat
  /-- cut directly from a representative tank; otherwise from a moulded plate of the given thickness -/
  retiradaDoReservatorio : Bool
  espessuraPlacaDecMm : Nat
  marcasMm : List Nat
  estadoDeRecepcaoOuIndicacaoContraria : Bool
  bordosDefinidosELimados : Bool

/-- Source: DL 86-A/2010 [anexo] art. 201 n.os 1 a 4 (vigor 1900-01-01). Sample of 125 ± 5 mm by 12,5 ± 0,2 mm, from the tank
or, only if its shape does not allow it, from a plate 3 mm thick; marks at 25 mm and 100 mm from one end; tested as received
unless otherwise stated; clean edges. -/
def amostraConforme (formaPermiteRetirar : Bool) (a : Amostra) : Prop :=
  dentro a.comprimentoDecMm 1250 50 ∧ dentro a.larguraDecMm 125 2 ∧
  (a.retiradaDoReservatorio ∨ (formaPermiteRetirar = false ∧ a.espessuraPlacaDecMm = 30)) ∧
  a.marcasMm = [25, 100] ∧ a.estadoDeRecepcaoOuIndicacaoContraria ∧ a.bordosDefinidosELimados

/-- Source: DL 86-A/2010 [anexo] art. 201 n.º 1 (vigor 1900-01-01). At least ten conforming samples. -/
def amostragemConforme (formaPermiteRetirar : Bool) (as : List Amostra) : Prop :=
  10 ≤ as.length ∧ ∀ a ∈ as, amostraConforme formaPermiteRetirar a

/-- Source: DL 86-A/2010 [anexo] art. 202 n.os 1 a 5 (vigor 1900-01-01). Set-up of one burn. -/
structure PreparacaoCombustao where
  presaPelaExtremidadeDaMarca100 : Bool
  eixoLongitudinalHorizontal : Bool
  inclinacaoTransversalGrau : Nat
  redeCercaDe100x100Horizontal : Bool
  redeAbaixoDaArestaMm : Nat
  salienciaCercaDe13mm : Bool
  redeSemResiduosOuSubstituida : Bool
  recipienteComAgua : Bool
  chamaAzulCercaDe25mm : Bool
  chamaNaExtremidadeECronometroSimultaneo : Bool
  chamaAcompanhaDeformacao : Bool

/-- Source: DL 86-A/2010 [anexo] art. 202 n.os 1 a 5 (vigor 1900-01-01). Set-up accepted: held at the end near the 100 mm
mark, tilted 45º, gauze 10 mm below the edge, clean gauze, water vessel, blue flame applied as the timer starts and moved
to keep contact if the sample deforms. -/
def preparacaoCombustaoConforme (p : PreparacaoCombustao) : Prop :=
  p.presaPelaExtremidadeDaMarca100 ∧ p.eixoLongitudinalHorizontal ∧ p.inclinacaoTransversalGrau = 45 ∧
  p.redeCercaDe100x100Horizontal ∧ p.redeAbaixoDaArestaMm = 10 ∧ p.salienciaCercaDe13mm ∧
  p.redeSemResiduosOuSubstituida ∧ p.recipienteComAgua ∧ p.chamaAzulCercaDe25mm ∧
  p.chamaNaExtremidadeECronometroSimultaneo ∧ p.chamaAcompanhaDeformacao

/-- Source: DL 86-A/2010 [anexo] art. 202 n.os 5 a 7 (vigor 1900-01-01). Second at which the burner is withdrawn: 30 s, or
`t1` when the flame front reaches the 25 mm mark earlier (`none`: it never does). -/
def retiradaQueimadorS : Option Nat → Nat
  | some t1 => min 30 t1
  | none => 30

/-- Source: DL 86-A/2010 [anexo] art. 202 n.º 6 (vigor 1900-01-01). If the 25 mm mark is reached before 30 s, the burner is
moved at least 450 mm away and the fume chamber closed. -/
def afastamentoConforme (t1 : Option Nat) (distanciaMm : Nat) (camaraFechada : Bool) : Prop :=
  ∀ t, t1 = some t → t < 30 → 450 ≤ distanciaMm ∧ camaraFechada

/-- Source: DL 86-A/2010 [anexo] art. 202 n.º 6 (vigor 1900-01-01). A test *may* be invalidated only for a major deformation
of the sample. -/
def podeInvalidar (deformacaoImportante : Bool) : Prop := deformacaoImportante

/-- Source: DL 86-A/2010 [anexo] art. 202 n.os 8 e 9 (vigor 1900-01-01). Time `t` noted, in seconds: when combustion ends or
when it reaches the 100 mm mark, whichever comes first (`none`: never reached). -/
def tempoTS (fimCombustao : Nat) : (marca100 : Option Nat) → Nat
  | some m => min fimCombustao m
  | none => fimCombustao

/-- Source: DL 86-A/2010 [anexo] art. 202 n.º 10 (vigor 1900-01-01). Burnt length, in mm: 100 less the unburnt length rounded to
the nearest mm (input in 0,01 mm; the text does not say how to round a half, here upwards). -/
def comprimentoQueimadoMm (naoQueimadoCentMm : Nat) : Nat := 100 - (naoQueimadoCentMm + 50) / 100

/-- What is reported for one sample. -/
inductive ResultadoAmostra
  | comprimento (mm : Nat)
  | velocidade (v : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 202 n.os 10 e 11 (vigor 1900-01-01). Result of one sample burnt to `frente` (0,01 mm from
the free end): the length if it does not reach the 100 mm mark, the speed `v` of the formula of anexo LXXVII (input) if it
burnt *beyond* ("para além dos") 100 mm. Literal text: nothing for exactly 100 mm. -/
def resultadoAmostra (frente v : Nat) : Option ResultadoAmostra :=
  if frente < 10000 then some (.comprimento (comprimentoQueimadoMm (10000 - frente)))
  else if 10000 < frente then some (.velocidade v) else none

/-- Source: DL 86-A/2010 [anexo] art. 202 n.º 12 (vigor 1900-01-01). Sample counted as burnt: "até ou para além dos 100 mm". -/
def ardeuAteMarca (frente : Nat) : Bool := decide (10000 ≤ frente)

/-- Reading of n.º 11 in line with n.º 12: the speed is given from 100 mm, the mark included. -/
def resultadoAmostraCorrigido (frente v : Nat) : ResultadoAmostra :=
  if ardeuAteMarca frente then .velocidade v else .comprimento (comprimentoQueimadoMm (10000 - frente))

/-- Finding that depends on the reading. If 202.º n.º 11 is taken to the letter, exactly one case
has no result, the sample burnt just to the 100 mm mark, and it is one that n.º 12 counts as burnt
and whose speed 203.º n.º 1 averages. No defect if n.º 11, read with n.º 12, includes the mark. -/
theorem art202_marca_exacta_sem_resultado (frente v : Nat) :
    (resultadoAmostra frente v = none ↔ frente = 10000) ∧ ardeuAteMarca 10000 = true := by
  refine ⟨?_, by decide⟩
  unfold resultadoAmostra
  split
  · simp; omega
  · split
    · simp; omega
    · simp; omega

/-- Away from the 100 mm mark the corrected reading gives the same result as the literal one. At the
mark the theorem says nothing; there `resultadoAmostraCorrigido` gives a speed, by its definition.
-/
theorem art202_leitura_corrigida_total (frente v : Nat) (h : frente ≠ 10000) :
    resultadoAmostra frente v = some (resultadoAmostraCorrigido frente v) := by
  unfold resultadoAmostra resultadoAmostraCorrigido ardeuAteMarca
  by_cases h1 : frente < 10000
  · have : ¬ 10000 ≤ frente := by omega
    simp [h1, this]
  · have h2 : 10000 < frente := by omega
    have h3 : 10000 ≤ frente := by omega
    simp [h1, h2, h3]

/-- A campaign: first series (`b1` samples burnt to the mark out of `n1`) and, when required, `b2` out of 10 new ones. -/
structure Campanha where
  b1 : Nat
  n1 : Nat
  b2 : Nat

/-- Source: DL 86-A/2010 [anexo] art. 202 n.º 12 (vigor 1900-01-01). The first series ends once at least three samples have
burnt to the mark or ten have been tested. -/
def primeiraSerieTermina (b n : Nat) : Prop := 3 ≤ b ∨ n = 10

/-- Source: DL 86-A/2010 [anexo] art. 202 n.º 12 (vigor 1900-01-01). Ten new samples are tested when one in ten burnt to the
mark. -/
def exigeSegundaSerie (c : Campanha) : Prop := c.n1 = 10 ∧ c.b1 = 1

instance (c : Campanha) : Decidable (exigeSegundaSerie c) := by unfold exigeSegundaSerie; infer_instance

/-- A campaign carried out as 202.º n.º 12 says. -/
def Campanha.completa (c : Campanha) : Prop :=
  c.b1 ≤ c.n1 ∧ c.n1 ≤ 10 ∧ primeiraSerieTermina c.b1 c.n1 ∧ c.b2 ≤ 10

/-- Samples burnt to the mark in the whole campaign. -/
def Campanha.ardidas (c : Campanha) : Nat := if exigeSegundaSerie c then c.b1 + c.b2 else c.b1

/-- Samples tested in the whole campaign. -/
def Campanha.ensaiadas (c : Campanha) : Nat := if exigeSegundaSerie c then 20 else c.n1

/-- Source: DL 86-A/2010 [anexo] art. 203 n.º 1 (vigor 1900-01-01). The mean speed is reported when two or more samples burnt
to the 100 mm mark. -/
def indicaVelocidadeMedia (c : Campanha) : Prop := 2 ≤ c.ardidas

/-- Source: DL 86-A/2010 [anexo] art. 203 n.º 2 (vigor 1900-01-01). Mean time and length are reported when none in 10, or no
more than one in 20, burnt to the mark. -/
def indicaTempoEComprimento (c : Campanha) : Prop :=
  (c.ensaiadas = 10 ∧ c.ardidas = 0) ∨ (c.ensaiadas = 20 ∧ c.ardidas ≤ 1)

/-- The stopping rule of 202.º n.º 12 and the two cases of 203.º fit together: every complete campaign falls in one of them,
and never in both. -/
theorem art203_casos_exaustivos_e_exclusivos (c : Campanha) (h : c.completa) :
    (indicaVelocidadeMedia c ∨ indicaTempoEComprimento c) ∧ ¬ (indicaVelocidadeMedia c ∧ indicaTempoEComprimento c) := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  unfold primeiraSerieTermina at h3
  unfold indicaVelocidadeMedia indicaTempoEComprimento
  by_cases hs : exigeSegundaSerie c
  · have h5 := hs; unfold exigeSegundaSerie at h5
    rw [Campanha.ardidas, Campanha.ensaiadas, if_pos hs, if_pos hs]; omega
  · have h5 := hs; unfold exigeSegundaSerie at h5
    rw [Campanha.ardidas, Campanha.ensaiadas, if_neg hs, if_neg hs]; omega

/-- Source: DL 86-A/2010 [anexo] art. 203 n.º 1 (vigor 1900-01-01). Mean speed, as (sum, number), over all samples that burnt
to the mark; only with two or more. Each sample is (front in 0,01 mm, speed). -/
def velocidadeMedia (amostras : List (Nat × Nat)) : Option (Nat × Nat) :=
  let vs := (amostras.filter fun a => ardeuAteMarca a.1).map (·.2)
  if 2 ≤ vs.length then some (vs.sum, vs.length) else none

/-- Source: DL 86-A/2010 [anexo] art. 203 n.º 3 (vigor 1900-01-01). Mean time and length reported are those of the formulas of
n.º 17 of anexo LXXVII (inputs `formulaTempo`, `formulaComprimento`), and only in the case of n.º 2. -/
def mediasConformes (c : Campanha) (tempo comprimento formulaTempo formulaComprimento : Nat) : Prop :=
  indicaTempoEComprimento c → tempo = formulaTempo ∧ comprimento = formulaComprimento

/-- Source: DL 86-A/2010 [anexo] art. 203 n.º 4 (vigor 1900-01-01). Content of the complete results, alíneas a) to g). -/
structure Relatorio where
  identificacaoPreparacaoECondicionamento : Bool
  espessuraMediaIndicada : Bool
  erroEspessuraPermil : Nat
  numeroAmostras : Bool
  dispersaoTempos : Bool
  dispersaoComprimentos : Bool
  houveGotejamentoFusaoOuQueda : Bool
  gotejamentoIndicado : Bool
  houveReacendimentoNaRede : Bool
  reacendimentoIndicado : Bool

/-- Source: DL 86-A/2010 [anexo] art. 203 n.º 4 (vigor 1900-01-01). Complete report: the mean thickness is given to ±1 %; failure
to reach the mark through dripping, melting or falling, and re-ignition from the gauze, are stated when they occur. -/
def relatorioCompleto (r : Relatorio) : Prop :=
  r.identificacaoPreparacaoECondicionamento ∧ r.espessuraMediaIndicada ∧ r.erroEspessuraPermil ≤ 10 ∧ r.numeroAmostras ∧
  r.dispersaoTempos ∧ r.dispersaoComprimentos ∧ (r.houveGotejamentoFusaoOuQueda → r.gotejamentoIndicado) ∧
  (r.houveReacendimentoNaRede → r.reacendimentoIndicado)

/-! ## Anti-tampering -/

/-- A two-wheel vehicle: a moped, or a motorcycle with its displacement, power and mass in running order. -/
inductive Veiculo
  | ciclomotor
  | motociclo (cilindradaCm3 potenciaW massaG : Nat)

/-- Source: DL 86-A/2010 [anexo] art. 207 c) i) (vigor 1900-01-01). Category A: mopeds. -/
def catA : Veiculo → Prop
  | .ciclomotor => True
  | .motociclo .. => False

/-- Source: DL 86-A/2010 [anexo] art. 207 c) ii) (vigor 1900-01-01). Category B: motorcycles up to 125 cm3 and 11 kW. -/
def catB : Veiculo → Prop
  | .ciclomotor => False
  | .motociclo c p _ => c ≤ 125 ∧ p ≤ 11000

/-- Source: DL 86-A/2010 [anexo] art. 207 c) iii) (vigor 1900-01-01). Category C: motorcycles up to 25 kW and 0,16 kW/kg
(P / m ≤ 0,16 kW/kg is 1000 P[W] ≤ 160 m[g]). -/
def catC : Veiculo → Prop
  | .ciclomotor => False
  | .motociclo _ p m => p ≤ 25000 ∧ 1000 * p ≤ 160 * m

/-- Source: DL 86-A/2010 [anexo] art. 207 c) iv) (vigor 1900-01-01). Category D: motorcycles in neither B nor C. -/
def catD : Veiculo → Prop
  | .ciclomotor => False
  | .motociclo c p m => ¬ catB (.motociclo c p m) ∧ ¬ catC (.motociclo c p m)

/-- Every vehicle has a category, and the only possible overlap is between B and C. -/
theorem art207_cobertura (v : Veiculo) :
    (catA v ∨ catB v ∨ catC v ∨ catD v) ∧ ¬ (catA v ∧ (catB v ∨ catC v ∨ catD v)) ∧ ¬ (catD v ∧ (catB v ∨ catC v)) := by
  cases v with
  | ciclomotor => simp [catA, catB, catC, catD]
  | motociclo c p m =>
    simp only [catA, catB, catC, catD]
    by_cases hb : (c ≤ 125 ∧ p ≤ 11000) <;> by_cases hc : (p ≤ 25000 ∧ 1000 * p ≤ 160 * m) <;> simp [hb, hc]

/-- FINDING that depends on the reading: with the definitions taken one by one, a 125 cm3, 11 kW
motorcycle of 100 kg is in both B and C. No defect if B, the special class, excludes C, or if a
vehicle may have more than one category (art. 209 n.º 2). -/
theorem art207_B_e_C_sobrepostas : catB (.motociclo 125 11000 100000) ∧ catC (.motociclo 125 11000 100000) := by
  simp [catB, catC]

/-- Extent of the same overlap: a category B motorcycle also meets the definition of C whenever it
weighs at least 68,75 kg in running order, and no smaller mass gives this for every power allowed in
B. -/
theorem art207_B_quase_sempre_C (m : Nat) :
    (∀ c p, catB (.motociclo c p m) → catC (.motociclo c p m)) ↔ 68750 ≤ m := by
  simp only [catB, catC]
  constructor
  · intro h; have := h 125 11000 ⟨by omega, by omega⟩; omega
  · intro h c p hb; omega

/-- Source: DL 86-A/2010 [anexo] art. 207 b) (vigor 1900-01-01). What «desempenho do veículo» means. -/
inductive Desempenho | velocidadeMaxima | potenciaMotor
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 207 b) (vigor 1900-01-01). Maximum speed for mopeds, engine power for motorcycles. -/
def desempenho : Veiculo → Desempenho
  | .ciclomotor => .velocidadeMaxima
  | .motociclo .. => .potenciaMotor

/-- Source: DL 86-A/2010 [anexo] art. 207 d) (vigor 1900-01-01). Unauthorised modification: one this chapter does not allow. -/
def modificacaoNaoAutorizada (permitidaPeloCapitulo : Bool) : Prop := permitidaPeloCapitulo = false

/-- Source: DL 86-A/2010 [anexo] art. 207 e) (vigor 1900-01-01). «Intermutabilidade» concerns parts that are not identical. -/
def intermutabilidadeRelevante (pecasIdenticas intermutaveis : Bool) : Prop := intermutaveis ∧ pecasIdenticas = false

/-- Source: DL 86-A/2010 [anexo] art. 207 l) (vigor 1900-01-01). «Ferramentas especiais»: supplied only to distributors
authorised by the vehicle maker and not available to the public. -/
def ferramentaEspecial (soDistribuidoresAutorizados disponivelAoPublico : Bool) : Prop :=
  soDistribuidoresAutorizados ∧ disponivelAoPublico = false

inductive Parte
  | passagemAdmissao | tuboAdmissao | silenciosoAdmissao | tuboEscape | panelaExpansao | silencioso | catalisador
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 207 f) a h) (vigor 1900-01-01). «Conduta de admissão»: intake passage (in the cylinder,
its head or the crankcase) and intake pipe (joining these to the carburettor or air control). -/
def condutaAdmissao : List Parte := [.passagemAdmissao, .tuboAdmissao]

/-- Source: DL 86-A/2010 [anexo] art. 207 i) (vigor 1900-01-01). «Dispositivo de admissão»: intake conduit and silencer. -/
def dispositivoAdmissao : List Parte := condutaAdmissao ++ [.silenciosoAdmissao]

/-- Source: DL 86-A/2010 [anexo] art. 207 j) (vigor 1900-01-01). «Sistema de escape»; the catalyst only if there is one. -/
def sistemaEscape (temCatalisador : Bool) : List Parte :=
  [.tuboEscape, .panelaExpansao, .silencioso] ++ if temCatalisador then [.catalisador] else []

inductive Motor | doisTempos | quatroTempos
  deriving DecidableEq, Repr

inductive Componente
  | cabecaCilindro | arvoreCames | cilindroEmbolo | carburador | tuboAdmissao | sistemaEscape | outro
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 208 n.º 1 (vigor 1900-01-01). Components whose interchange is controlled in categories A
and B. The cylinder head is listed for four-stroke engines only. -/
def componenteControlado : Motor → Componente → Bool
  | _, .cilindroEmbolo | _, .carburador | _, .tuboAdmissao | _, .sistemaEscape => true
  | .quatroTempos, .cabecaCilindro | .quatroTempos, .arvoreCames => true
  | _, _ => false

/-- Effect of an interchange on a vehicle of category A (maximum design speed) or B (power), before and after. -/
inductive Efeito
  | A (capacidadeReduzida : Bool) (antesKmh depoisKmh : Nat)
  | B (versoesRestritas : Bool) (antesW depoisW : Nat)

/-- Source: DL 86-A/2010 [anexo] art. 208 n.os 2 e 4 (vigor 1900-01-01). Increase within the tolerance: at most 5 km/h for A, at
most 10 % for B. For B vehicles that exist in versions restricted under 3.º n.º 5 of Directive 91/439/CEE the tolerance
does not apply, as long as the power does not exceed 11 kW; beyond that the general rule returns. -/
def aumentoTolerado : Efeito → Prop
  | .A _ v0 v1 => v1 ≤ v0 + 5
  | .B restritas p0 p1 => 10 * p1 ≤ 11 * p0 ∨ (restritas ∧ p1 ≤ 11000)

/-- Source: DL 86-A/2010 [anexo] art. 208 n.º 3 (vigor 1900-01-01). Limit of the category, never to be exceeded: for A the
maximum design speed of mopeds (input `vmaxA`), or 25 km/h for those of reduced performance; for B, 11 kW. -/
def dentroDaCategoria (vmaxA : Nat) : Efeito → Prop
  | .A reduzida _ v1 => v1 ≤ if reduzida then 25 else vmaxA
  | .B _ _ p1 => p1 ≤ 11000

/-- Source: DL 86-A/2010 [anexo] art. 208 n.os 1 a 4 (vigor 1900-01-01). Interchange allowed: the limit of the category always
holds; the tolerance holds for listed components shared with another vehicle of the same maker. -/
def intermutabilidadePermitida (vmaxA : Nat) (m : Motor) (c : Componente) (mesmoFabricante : Bool) (e : Efeito) : Prop :=
  dentroDaCategoria vmaxA e ∧ (componenteControlado m c ∧ mesmoFabricante → aumentoTolerado e)

/-- Source: DL 86-A/2010 [anexo] art. 208 n.º 5 (vigor 1900-01-01). When interchange is at stake the maker must see that the
authorities receive the information and, if needed, the vehicles to check compliance. -/
def deverInformacao (emCausaIntermutabilidade informacoes veiculosNecessarios veiculosEntregues : Bool) : Prop :=
  emCausaIntermutabilidade → informacoes ∧ (veiculosNecessarios → veiculosEntregues)

/-- Category B without restricted versions: the 10 % tolerance is fully usable only up to 10 kW. Above that n.º 3 cuts it,
and at 11 kW no increase at all is allowed. -/
theorem art208_tolerancia_B (vmaxA p0 : Nat) :
    (∀ p1, aumentoTolerado (.B false p0 p1) → dentroDaCategoria vmaxA (.B false p0 p1)) ↔ p0 < 10001 := by
  simp only [aumentoTolerado, dentroDaCategoria]
  constructor
  · intro h
    by_cases hp : p0 < 10001
    · exact hp
    · have := h 11001 (.inl (by omega)); omega
  · rintro h p1 (h1 | ⟨h1, _⟩)
    · omega
    · simp at h1

/-- Category B with restricted versions: the only limit left is 11 kW, whatever the initial power. -/
theorem art208_versoes_restritas (vmaxA p0 p1 : Nat) (m : Motor) (c : Componente) (f : Bool) :
    intermutabilidadePermitida vmaxA m c f (.B true p0 p1) ↔ p1 ≤ 11000 := by
  simp only [intermutabilidadePermitida, dentroDaCategoria, aumentoTolerado]
  constructor
  · exact And.left
  · intro h; exact ⟨h, fun _ => .inr ⟨trivial, h⟩⟩

end Law.Acts.DL_86_A_2010.P003
