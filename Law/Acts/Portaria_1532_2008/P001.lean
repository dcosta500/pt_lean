import Law.Common

/-!
# Portaria 1532/2008 (technical regulation on fire safety in buildings), part 1

## Articles formalized (all of the annexed regulation, `[anexo]`)
4 and 5 (access roads), 6 (access to façades), 7 (traditional outer walls), 8 (non-traditional outer walls), 9 (gable
walls), 10 (roofs), 12 (water), 15 (structural elements), 18 (fire compartments), 19 (inner courtyards), 21 and 22
(risk rooms C and D), 25 (horizontal escape routes), 28 (lift shafts), 31 and 32 (pipes and ducts), 43 to 47 (reaction to
fire of ceilings, furniture, hanging elements, tents, platforms), 51 (number of occupants).

## Units
Lengths in cm, pipe diameters in mm, areas in dm² (1 m² = 100), forces in kN, slopes in `Law.Rate` (1 % = 1000), each said
at the field.

## Modelling choices and readings
* The tables ("quadros") are images in the DRE text ("ver documento original"). Each one is a parameter, never a guessed
  value: I (4 n.º 5), II to V (7), VI (10 n.º 11), VIII (12 n.º 6), IX (15), XII (18), XIV and XV (21), XVI (22), XIX (25),
  XXII (28, through 27 n.º 1), XXVI to XXVIII (51). The formula of 19 n.º 1 a) ii) is missing in the same way. So is the
  table that says which heights are "pequena", "média" or "grande" altura; `ClasseAltura` is an input.
* A fire-resistance class is a set of criteria (R, E, I, C) and a duration; one class satisfies another when it has every
  criterion required and at least the duration. A reaction class is a letter with a smoke and a droplet index, ordered
  A1 > A2 > B > C > D > E > F, s1 > s2 > s3, d0 > d1 > d2. The portaria uses these orders ("pelo menos", "ou superior")
  without stating them.
* "Sem prejuízo de disposições mais gravosas" is not repeated in each definition: what is encoded is the minimum set here.
* Clauses for old town centres (4 n.º 7, 5 n.º 4, 6 n.º 8) are the input "reasoned, and rescue remains operational".
* 7 n.º 8 a): "sempre que a distância [...] for inferior" is read as governing both the wall and the openings in it.
* 12 n.º 3 and n.º 5: "a uma distância não superior a 30 m de qualquer das saídas" is encoded as "each exit has a hydrant
  within 30 m"; the stricter reading (each hydrant near every exit) is compared in `hidrantes_leituras`.
* 18 n.º 6: the doubling is applied to the maximum area of the compartment, not to the 800 m² per floor of n.º 4, which is
  a condition for joining floors.
* 25 n.º 1 a): the 30 m test is read as an alternative to the risk category, both for routes in the common circulation.
* 28 n.º 1 a) is written for a lift whose lowest stop is the floor just below the reference plane. For a lift with no stop
  below that plane, 27 n.º 1 applies by itself, with the same table, so the same class is required here.
* 15 n.º 6 b): "apenas com um piso ao nível do plano de referência" is read as a building with
  no floor below it either (`pisosAbaixo = 0`). Under n.ºs 2 and 4 similar wording lets floors
  below exist, so the other reading would also exempt a 1.ª categoria building with basements.
* 51: sums are kept per space, each rounded up, as n.ºs 2 to 4 say; the 1,3 factor of n.º 5 is left unrounded, because the
  text does not say how to round it.

## Findings
* 10 n.º 8 (`art10_n8_omite_pequena_altura`): the alternative for roofs that are not terraces
  ("nos restantes casos, em edifícios de média altura") names only média altura. Artigo 10 gives
  no rule for the other heights (n.º 7 is for terraces; over 28 m the roof must be a terrace), so
  such a roof falls back on artigo 15: quadro IX (an image, a parameter) or, for one-storey
  buildings of utilizações-tipo II to XII, 2.ª to 4.ª categoria, R 60 in text (15 n.º 2, in
  `exigenciaEstrutural`). The lower building then faces a stricter rule than the taller one. Two
  readings undo this: the silence means no requirement, or the relief extends a fortiori to
  lower buildings. The theorem takes the same `exigida`. Depends on reading "média altura" a
  contrario, on artigo 15 reaching roof structures, and (for quadro IX) on it asking more than
  A1 or timber, which the DB text cannot show.
* 18 n.º 9 (`art18_n9_remissao_literal`): it refers to "situações previstas no n.º 5 do artigo 15.º", but that paragraph
  only says which standards are used to verify resistance. It describes no situation. Taken literally it covers every
  building and cancels the 60 minutes of 18 n.º 7. The only paragraph of artigo 15 that lists
  situations is n.º 6 (the exemptions); if that is the target, 30 minutes hold for those only.
* 19 n.º 1 a) i) (`patio_ate_7m_impossivel`): for a height H up to 7 m the courtyard must hold a cylinder of diameter at least
  H, but Anexo I, 1, n.º 49 defines a "pátio interior" as a void whose smaller horizontal side is less than its height.
  Nothing meets both.
* 19 n.º 2 (`art19_n2_so_com_D_e_E`): it relaxes "a proteção referida na alínea e)" for routes serving rooms E, but e) only
  protects routes serving rooms D. It can only operate for a route serving both, where it removes the protection of D.
  This reads e) literally: routes serving E are not named there.
* 25 n.ºs 2 and 5 (`via_com_C_ou_F_sem_classe`): an interior protected route giving direct access to a room C or F, and to
  no D or E, is excluded from n.º 2 and not reached by n.º 5, so neither sets a class, although n.º 5 cites the tables of C
  and F.
* 32 n.º 4 (`art32_n4_remissao_desatualizada`): it reserves "o n.º 7 do artigo 14.º", which in the DRE text of artigo 14.º (vigor 2020-08-01) is n.º 8.
  The text of n.º 7 is about other materials. If the reservation is lost, the door class can fall below half the wall's.
  Portaria 135/2020, art. 2, inserted that n.º 7 and renumbered the old n.º 7 as n.º 8
  ("Anterior n.º 7"), and does not list artigo 32.º among the articles it amends.

## Left out
Purely descriptive or procedural sentences: 6 n.º 1, 7 n.º 16 (content of a Nota Técnica), 8 n.º 7 (content of the
specifications), and the list of Eurocodes in 15 n.º 5.
-/

namespace Law.Acts.Portaria_1532_2008.P001

/-! ## Shared vocabulary -/

/-- The twelve "utilizações-tipo" (defined in DL 220/2008, artigo 8). -/
inductive UT
  | I | II | III | IV | V | VI | VII | VIII | IX | X | XI | XII
  deriving DecidableEq, Repr

/-- Height class of a building; the table that fixes the limits is missing from the DB text. -/
inductive ClasseAltura
  | pequena | media | grande | muitoGrande
  deriving DecidableEq, Repr

/-- Risk category, 1.ª to 4.ª. -/
abbrev Categoria := Fin 4

def cat1 : Categoria := 0
def cat3 : Categoria := 2

/-- Standard fire resistance: criteria and duration in minutes. -/
structure Resistencia where
  r : Bool
  e : Bool
  i : Bool
  c : Bool
  min : Nat
  deriving DecidableEq, Repr

def R (m : Nat) : Resistencia := ⟨true, false, false, false, m⟩
def E (m : Nat) : Resistencia := ⟨false, true, false, false, m⟩
def EC (m : Nat) : Resistencia := ⟨false, true, false, true, m⟩
def EI (m : Nat) : Resistencia := ⟨false, true, true, false, m⟩
def REI (m : Nat) : Resistencia := ⟨true, true, true, false, m⟩

/-- `x` is at least as good as the required class `q`. -/
def Resistencia.satisfaz (x q : Resistencia) : Prop :=
  (q.r = true → x.r = true) ∧ (q.e = true → x.e = true) ∧ (q.i = true → x.i = true) ∧ (q.c = true → x.c = true) ∧
    q.min ≤ x.min

/-- "EI ou REI" with a duration: a wall without or with load-bearing function. -/
def eiOuRei (suporte : Bool) (m : Nat) : Resistencia := if suporte then REI m else EI m

/-- Protection of an opening: "elementos fixos E m ou de fecho automático E m C". -/
def vaoProtegido (fixo : Bool) (m : Nat) : Resistencia := if fixo then E m else EC m

/-- Letter of the reaction-to-fire class. -/
inductive Letra
  | A1 | A2 | B | C | D | E | F
  deriving DecidableEq, Repr

def Letra.ordem : Letra → Nat
  | .A1 => 0 | .A2 => 1 | .B => 2 | .C => 3 | .D => 4 | .E => 5 | .F => 6

/-- Reaction to fire: letter, smoke index (1 to 3), droplet index (0 to 2), and whether it is a floor class ("fl"). -/
structure Reacao where
  letra : Letra
  s : Nat
  d : Nat
  piso : Bool := false
  deriving DecidableEq, Repr

/-- `x` is at least as good as the required class `q`. A1 carries no indices. -/
def Reacao.satisfaz (x q : Reacao) : Prop :=
  x.piso = q.piso ∧ (x.letra = .A1 ∨ (x.letra.ordem ≤ q.letra.ordem ∧ x.s ≤ q.s ∧ x.d ≤ q.d))

def A1 : Reacao := ⟨.A1, 1, 0, false⟩
def A2s1d0 : Reacao := ⟨.A2, 1, 0, false⟩
def Bs1d0 : Reacao := ⟨.B, 1, 0, false⟩
def Cs1d0 : Reacao := ⟨.C, 1, 0, false⟩
def Cs2d0 : Reacao := ⟨.C, 2, 0, false⟩
def Ds2d0 : Reacao := ⟨.D, 2, 0, false⟩
def Ds3d0 : Reacao := ⟨.D, 3, 0, false⟩
/-- Class E has no smoke index, and allows the worst droplets. -/
def classeE : Reacao := ⟨.E, 3, 2, false⟩
/-- "D-s1", with no droplet index in the text: any is accepted. -/
def Ds1 : Reacao := ⟨.D, 1, 2, false⟩
/-- "C(índice fl)-s2", a floor class. -/
def Cfls2 : Reacao := ⟨.C, 2, 2, true⟩

theorem Resistencia.satisfaz_trans {x y z : Resistencia} (h : x.satisfaz y) (k : y.satisfaz z) : x.satisfaz z := by
  obtain ⟨a, b, c, d, e⟩ := h
  obtain ⟨a', b', c', d', e'⟩ := k
  exact ⟨fun q => a (a' q), fun q => b (b' q), fun q => c (c' q), fun q => d (d' q), Nat.le_trans e' e⟩

/-! ## Access roads and façades -/

/-- Geometry and strength of an access road. Lengths in cm, forces in kN. -/
structure Via where
  larguraUtil : Nat
  alturaUtil : Nat
  raioCurvaturaEixo : Nat
  inclinacao : Law.Rate
  pesoSuportado : Nat
  eixoDianteiro : Nat
  eixoTraseiro : Nat
  impasse : Bool
  /-- Dead-end road with a roundabout or junction where vehicles can turn. -/
  rotundaOuEntroncamento : Bool
  /-- Longest stretch driven in reverse to turn around. -/
  marchaAtras : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 4 n.º 1 (vigor 2020-08-01). Vehicles can park within 30 m of at least one exit on the escape routes (distances in cm). -/
def estacionamentoAte9m (distanciasSaidas : List Nat) : Prop :=
  ∃ d ∈ distanciasSaidas, d ≤ 3000

/-- Source: Portaria 1532/2008 [anexo] art. 4 n.º 3 (vigor 2020-08-01). Minimum features of the road up to 9 m: 3,5 m wide, 4 m high, 11 m radius, slope at most 15 %, vehicle of 130 kN (40 front, 90 rear). -/
def viaAte9m (v : Via) : Prop :=
  350 ≤ v.larguraUtil ∧ 400 ≤ v.alturaUtil ∧ 1100 ≤ v.raioCurvaturaEixo ∧ v.inclinacao ≤ 15000 ∧
    130 ≤ v.pesoSuportado ∧ 40 ≤ v.eixoDianteiro ∧ 90 ≤ v.eixoTraseiro

/-- Source: Portaria 1532/2008 [anexo] art. 4 n.º 4 (vigor 2020-08-01). Dead-end roads: 7 m wide, or a turning place needing at most 30 m in reverse. Exempt: "utilizações-tipo da 1.ª categoria de risco sem locais de risco D". -/
def impasseAte9m (categoria : Categoria) (temLocaisD : Bool) (v : Via) : Prop :=
  v.impasse = true → ¬ (categoria = cat1 ∧ temLocaisD = false) →
    (700 ≤ v.larguraUtil ∨ (v.rotundaOuEntroncamento = true ∧ v.marchaAtras ≤ 3000))

/-- Source: Portaria 1532/2008 [anexo] art. 4 n.º 5 (vigor 2020-08-01). Travelling, temporary and open-air venues: number and width of the roads from the public road at least those of quadro I (missing from the DB text, so parameters). -/
def viasRecintoArLivre (numeroQuadroI larguraQuadroI : Nat) (larguras : List Nat) : Prop :=
  numeroQuadroI ≤ (larguras.filter (fun l => decide (larguraQuadroI ≤ l))).length

/-- Source: Portaria 1532/2008 [anexo] art. 4 n.º 6 (vigor 2020-08-01). In the venues of n.º 5, a corridor kept permanently clear: length at least half the perimeter, 3,5 m wide, 4 m high, besides the space for support equipment. -/
def corredorOperacoes (perimetro comprimento largura altura : Nat) (permanentementeLivre espacoEquipamentosSalvaguardado : Bool) : Prop :=
  espacoEquipamentosSalvaguardado = true ∧ permanentementeLivre = true ∧ perimetro ≤ 2 * comprimento ∧ 350 ≤ largura ∧ 400 ≤ altura

/-- Source: Portaria 1532/2008 [anexo] art. 4 n.º 7, art. 5 n.º 4, art. 6 n.º 8 (vigor 2020-08-01). In old town centres, and built-up areas whose roads cannot be corrected to comply, other features "podem ser aceites" if reasoned and rescue stays operational. -/
def outrasCaracteristicasAceitaveis (centroUrbanoAntigo zonaEdificada redeViariaNaoCorrigivel fundamentadas operacionalidadeGarantida : Bool) : Prop :=
  (centroUrbanoAntigo = true ∨ zonaEdificada = true) ∧ redeViariaNaoCorrigivel = true ∧ fundamentadas = true ∧
    operacionalidadeGarantida = true

/-- Source: Portaria 1532/2008 [anexo] art. 5 n.º 1 (vigor 2020-08-01). Buildings over 9 m: parking next to the façades that must be accessible; road 6 m wide (10 m if a dead end), 5 m high, 13 m radius, slope at most 10 %, vehicle of 260 kN (90 front, 170 rear). -/
def viaAcima9m (estacionamentoJuntoFachadasAcessiveis : Bool) (v : Via) : Prop :=
  estacionamentoJuntoFachadasAcessiveis = true ∧ (if v.impasse then 1000 else 600) ≤ v.larguraUtil ∧ 500 ≤ v.alturaUtil ∧
    1300 ≤ v.raioCurvaturaEixo ∧ v.inclinacao ≤ 10000 ∧ 260 ≤ v.pesoSuportado ∧ 90 ≤ v.eixoDianteiro ∧ 170 ≤ v.eixoTraseiro

/-- Source: Portaria 1532/2008 [anexo] art. 5 n.º 2 (vigor 2020-08-01). A dead-end road over 9 m must not require more than 20 m in reverse. -/
def impasseAcima9m (v : Via) : Prop := v.impasse = true → v.marchaAtras ≤ 2000

/-- The "faixa de operação" beside an accessible façade. Lengths in cm. -/
structure FaixaOperacao where
  /-- In plan, from the most projecting point of the façade to the nearest edge of the strip. -/
  distanciaFachada : Nat
  largura : Nat
  comprimento : Nat
  /-- Positions, along the axis of the strip, of the entry points of the façade; the strip runs from 0 to `comprimento`. -/
  pontosPenetracao : List Int
  /-- Punching force resisted everywhere on a circle 20 cm in diameter, in kN. -/
  puncoamento : Nat
  alinhadaComAtrio : Bool
  livreDeObstaculos : Bool
  estacionamentoProibidoAOutros : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 5 n.º 3 (vigor 2020-08-01). Operation strip: between 3 and 10 m from the façade, 7 m wide, 15 m long, every entry point between its end planes, 170 kN punching resistance, always free of obstacles and of other vehicles, on the axis of the entrance hall. -/
def faixaConforme (f : FaixaOperacao) : Prop :=
  f.alinhadaComAtrio = true ∧ 300 ≤ f.distanciaFachada ∧ f.distanciaFachada ≤ 1000 ∧ 700 ≤ f.largura ∧
    (∀ p ∈ f.pontosPenetracao, 0 ≤ p ∧ p ≤ (f.comprimento : Int)) ∧ 1500 ≤ f.comprimento ∧ 170 ≤ f.puncoamento ∧
    f.livreDeObstaculos = true ∧ f.estacionamentoProibidoAOutros = true

/-- A road good enough for a building over 9 m is good enough for a lower one, dead ends included (10 m ≥ 7 m). -/
theorem via_acima9m_serve_ate9m (b : Bool) (cat : Categoria) (d : Bool) (v : Via) (h : viaAcima9m b v) :
    viaAte9m v ∧ impasseAte9m cat d v := by
  obtain ⟨_, h1, h2, h3, h4, h5, h6, h7⟩ := h
  have hl : 600 ≤ v.larguraUtil := by
    by_cases hi : v.impasse = true
    · rw [if_pos hi] at h1; omega
    · rw [if_neg hi] at h1; omega
  refine ⟨⟨by omega, by omega, by omega, Int.le_trans h4 (by decide), by omega, by omega, by omega⟩, ?_⟩
  intro hi _
  rw [if_pos hi] at h1
  exact Or.inl (by omega)

/-- Source: Portaria 1532/2008 [anexo] art. 6 n.º 2 (vigor 2020-08-01). Minimum number of entry points of a floor: one per 800 m² of floor area "ou fracção" (area in dm²). -/
def pontosPenetracaoMinimos (areaPiso : Nat) : Nat := (areaPiso + 79999) / 80000

/-- An entry point of the façade: an opening of a door or window. Lengths in cm. -/
structure PontoPenetracao where
  aberturaFacilExterior : Bool
  facilmenteDestrutivel : Bool
  atingeCaminhosHorizontais : Bool
  lado1 : Nat
  lado2 : Nat
  janela : Bool
  /-- Largest thickness of the breast wall within 0,5 m below the sill. -/
  espessuraPeito : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 6 n.º 2, n.º 3, n.º 5 (vigor 2020-08-01). Valid entry point: easily opened from outside or easily broken by firefighters, leads directly or not to the horizontal escape routes, at least 1,2 x 0,6 m; in buildings up to 9 m, a window's breast wall is at most 0,3 m thick for 0,5 m below the sill. -/
def pontoValido (alturaEdificio : Nat) (p : PontoPenetracao) : Prop :=
  (p.aberturaFacilExterior = true ∨ p.facilmenteDestrutivel = true) ∧ p.atingeCaminhosHorizontais = true ∧
    ((120 ≤ p.lado1 ∧ 60 ≤ p.lado2) ∨ (60 ≤ p.lado1 ∧ 120 ≤ p.lado2)) ∧
    (alturaEdificio ≤ 900 → p.janela = true → p.espessuraPeito ≤ 30)

/-- Source: Portaria 1532/2008 [anexo] art. 6 n.º 2 (vigor 2020-08-01). Every floor at a height of up to 50 m is served by the minimum number of valid entry points. -/
def pisoServido (alturaEdificio alturaPiso areaPiso : Nat) (pontos : List PontoPenetracao) : Prop :=
  alturaPiso ≤ 5000 → (∀ p ∈ pontos, pontoValido alturaEdificio p) ∧ pontosPenetracaoMinimos areaPiso ≤ pontos.length

/-- Source: Portaria 1532/2008 [anexo] art. 6 n.º 4 (vigor 2020-08-01). In vertically continuous façades (curtain walls), openings made only to serve as entry points are marked either by an automatic light signal on all of them or by an indelible mark at ground level showing a vertical line where all are accessible. -/
def vaosExclusivosSinalizados (fachadaContinua vaosExclusivos sinalizacaoOpticaAutomatica marcacaoIndelevelPrumada : Bool) : Prop :=
  fachadaContinua = true → vaosExclusivos = true → (sinalizacaoOpticaAutomatica = true ∨ marcacaoIndelevelPrumada = true)

/-- Source: Portaria 1532/2008 [anexo] art. 6 n.º 6 and n.º 7 (vigor 2020-08-01). Number of accessible façades required: one if the building exceeds 9 m; two for a floor over 800 m² (any building), with the entry points spread evenly, unless the urban setting justifiably prevents it. Areas in dm². -/
def fachadasAcessiveisExigidas (alturaEdificio areaPiso : Nat) (impossibilidadeJustificada : Bool) : Nat :=
  if 80000 < areaPiso ∧ impossibilidadeJustificada = false then 2 else if 900 < alturaEdificio then 1 else 0

/-- n.º 7 can always be carried out: a floor that needs two accessible façades already needs two entry points or more under n.º 2. -/
theorem dois_pontos_para_duas_fachadas (h a : Nat) (j : Bool) (hf : fachadasAcessiveisExigidas h a j = 2) :
    2 ≤ pontosPenetracaoMinimos a := by
  unfold fachadasAcessiveisExigidas at hf
  unfold pontosPenetracaoMinimos
  split at hf
  · omega
  · split at hf <;> omega

/-! ## Outer walls -/

/-- Two openings one above the other, on successive floors. Lengths in cm. -/
structure VaosSobrepostos where
  compartimentosDistintos : Bool
  /-- Height of wall between the two openings. -/
  distancia : Nat
  /-- Projecting elements exist between them (canopies, balconies, galleries). -/
  elementosSalientes : Bool
  prolongamentoEsquerdo : Nat
  prolongamentoDireito : Nat
  delimitadosLateralmente : Bool
  balanco : Nat
  classeSaliente : Resistencia

/-- The projecting elements count under 7 n.º 2: over 1 m beyond the openings on each side, or closed laterally, and EI 60. -/
def salienteConta (v : VaosSobrepostos) (classeExigida : Resistencia) : Prop :=
  v.elementosSalientes = true ∧ ((100 < v.prolongamentoEsquerdo ∧ 100 < v.prolongamentoDireito) ∨ v.delimitadosLateralmente = true) ∧
    v.classeSaliente.satisfaz classeExigida

/-- Source: Portaria 1532/2008 [anexo] art. 7 n.º 1 and n.º 2 (vigor 2020-08-01). Between openings of different fire compartments on successive floors: at least 1,1 m of wall, or 1,1 m adding the overhang of projecting elements that count (EI 60). -/
def alturaEntreVaos (v : VaosSobrepostos) : Prop :=
  v.compartimentosDistintos = true →
    (110 ≤ v.distancia ∨ (salienteConta v (EI 60) ∧ 110 ≤ v.distancia + v.balanco))

/-- A dihedral angle between two façades. Angle in degrees, lengths in cm. -/
structure Diedro where
  angulo : Nat
  algumaFachadaUTXII : Bool
  /-- Façade zone set forward or back at least 1 m from the general plane. -/
  avancoOuRecuo : Nat
  mesmoCompartimento : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 7 n.º 3 and n.º 7 (vigor 2020-08-01). A protective vertical strip on each side of the edge is required when the angle is under 135º, except in zones set forward or back at least 1 m and in zones of the same fire compartment. -/
def faixaDiedroExigida (g : Diedro) : Prop := g.angulo < 135 ∧ ¬ 100 ≤ g.avancoOuRecuo ∧ g.mesmoCompartimento = false

/-- Source: Portaria 1532/2008 [anexo] art. 7 n.º 3 (vigor 2020-08-01). Class of the strip: EI 30 up to 28 m of building height, EI 60 above. -/
def classeFaixaDiedro (alturaEdificio : Nat) : Resistencia := if alturaEdificio ≤ 2800 then EI 30 else EI 60

/-- Source: Portaria 1532/2008 [anexo] art. 7 n.º 4 and n.º 5 (vigor 2020-08-01). Width of the strip: 1,5 m up to 100º, 1 m above; doubled when at least one façade belongs to UT XII. -/
def larguraFaixaDiedro (g : Diedro) : Nat :=
  (if g.angulo ≤ 100 then 150 else 100) * (if g.algumaFachadaUTXII then 2 else 1)

/-- Source: Portaria 1532/2008 [anexo] art. 7 n.º 6 (vigor 2020-08-01). Between bodies of different heights, how far above the lower roof the strip on the taller body goes: the whole height, at most 8 m. -/
def prolongamentoFaixa (alturaAcimaCoberturaBaixa : Nat) : Nat := min alturaAcimaCoberturaBaixa 800

/-- Source: Portaria 1532/2008 [anexo] art. 7 n.º 8 a) (vigor 2020-08-01). Facing walls of different buildings, or of different compartments of one building, closer than quadro II (parameter): wall EI 60 or REI 60, openings with fixed E 30 or self-closing E 30 C. Buildings of UT XII are outside this rule. -/
def paredesEmConfronto (distanciaQuadroII distancia : Nat) (afetoUTXII paredeSuporte : Bool) (parede : Resistencia)
    (vaos : List (Bool × Resistencia)) : Prop :=
  afetoUTXII = false → distancia < distanciaQuadroII →
    parede.satisfaz (eiOuRei paredeSuporte 60) ∧ ∀ v ∈ vaos, v.2.satisfaz (vaoProtegido v.1 30)

/-- Source: Portaria 1532/2008 [anexo] art. 7 n.º 8 b) (vigor 2020-08-01). When one of the buildings has UT XII spaces with no common inner communication with another UT, at least one of the two meets the specific conditions of artigo 300. -/
def confrontoComUTXII (umTemUTXII semComunicacaoComum : Bool) (edificio1Cumpre300 edificio2Cumpre300 : Prop) : Prop :=
  umTemUTXII = true → semComunicacaoComum = true → (edificio1Cumpre300 ∨ edificio2Cumpre300)

/-- Source: Portaria 1532/2008 [anexo] art. 7 n.º 9 and n.º 10 (vigor 2020-08-01). Reaction class required of coverings applied directly on the façade, glazing, frames and blinds: class E for a detached single-family house; otherwise quadro III by height (parameter) if there is more than one floor above ground; otherwise none here. -/
def reacaoFachada (quadroIII : Nat → Reacao) (alturaEdificio pisosEmElevacao : Nat) (unifamiliarIsolada : Bool) : Option Reacao :=
  if unifamiliarIsolada then some classeE else if 1 < pisosEmElevacao then some (quadroIII alturaEdificio) else none

/-- Source: Portaria 1532/2008 [anexo] art. 7 n.º 11 and n.º 12 (vigor 2020-08-01). Buildings with more than one floor above ground: discontinuous claddings with an air gap follow quadro IV; ETICS systems, and their insulation product, follow quadro V (parameter `quadro` in both cases). -/
def reacaoRevestimentoOuEtics (quadro : Reacao) (pisosEmElevacao : Nat) (produto : Reacao) : Prop :=
  1 < pisosEmElevacao → produto.satisfaz quadro

/-- Source: Portaria 1532/2008 [anexo] art. 7 n.º 13 and n.º 14 (vigor 2020-08-01). Project technical specifications are needed for non-traditional outer covering systems, save in duly justified cases, and for CE-marked curtain walls based on a European standard, with no such exception. -/
def especificacoesTecnicasExigidas (revestimentoNaoTradicional casoJustificado fachadaCortinaCE : Bool) : Bool :=
  (revestimentoNaoTradicional && !casoJustificado) || fachadaCortinaCE

/-- Kind of façade, for which rules of artigo 7 reach it. -/
inductive Fachada
  | tradicional
  | naoTradicional
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 8 n.º 1 (vigor 2020-08-01). Which paragraphs of 7 reach a façade: for non-traditional ones, n.ºs 3 to 8 are extended to them; n.ºs 1 and 2 are written for "construção tradicional" (a glass curtain wall may meet them by 8 n.º 2). The other paragraphs depend on the covering, not on this. -/
def numeroDoArt7Aplicavel : Fachada → Nat → Bool
  | .tradicional, n => decide (1 ≤ n ∧ n ≤ 8)
  | .naoTradicional, n => decide (3 ≤ n ∧ n ≤ 8)

/-- Inner building elements (for example a slab with a continuous inner guard and an upper seal) used behind a façade. -/
structure ProtecaoInterior where
  existe : Bool
  /-- Gap between the façade and the elements, in cm. -/
  distanciaFachada : Nat
  /-- Water-curtain systems that respect the regulation. -/
  cortinaAgua : Bool
  /-- In a ventilated double façade: fitted to the skin in contact with the inside of the building. -/
  naPeleInterior : Bool

/-- Façades for which inner elements may replace n.ºs 1 and 2 of 7. -/
inductive FachadaEnvidracada
  | cortinaVidro
  | duplaVentilada
  | cortinaCE
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 8 n.º 2, n.º 3, n.º 4; art. 7 n.º 15 (vigor 2020-08-01). Glass curtain walls, CE curtain walls and ventilated double glass façades may meet 7 n.ºs 1 and 2 with inner elements at most 0,2 m from the façade; in a double façade they must be on the inner skin. -/
def protecaoInteriorAdmitida (f : FachadaEnvidracada) (p : ProtecaoInterior) : Prop :=
  p.existe = true ∧ p.distanciaFachada ≤ 20 ∧ (f = .duplaVentilada → p.naPeleInterior = true)

/-- Source: Portaria 1532/2008 [anexo] art. 8 n.º 5 (vigor 2020-08-01). Class required of the elements of 7 n.º 2: EI 30 instead of EI 60 if n.ºs 2 and 3 are met with a compliant water curtain. -/
def classeElementosSalientes (cumpreN2eN3 cortinaAgua : Bool) : Resistencia :=
  if cumpreN2eN3 && cortinaAgua then EI 30 else EI 60

/-- Source: Portaria 1532/2008 [anexo] art. 8 n.º 6 (vigor 2020-08-01). Every non-traditional outer wall system, opaque or glazed, needs project technical specifications. Unlike 7 n.º 13, no exception for justified cases. -/
def especificacoesParedeNaoTradicional (f : Fachada) : Bool := decide (f = .naoTradicional)

/-- The angle limit: n.º 4 b) sets a width up to and including 135º, but n.º 3 requires the strip only under 135º; at 135º no strip is due. -/
theorem diedro_135_sem_faixa (g : Diedro) (h : g.angulo = 135) : ¬ faixaDiedroExigida g := by
  intro k
  have := k.1
  omega

/-- A wider angle never needs a wider strip. -/
theorem largura_faixa_antitona (g k : Diedro) (hx : g.algumaFachadaUTXII = k.algumaFachadaUTXII) (h : g.angulo ≤ k.angulo) :
    larguraFaixaDiedro k ≤ larguraFaixaDiedro g := by
  unfold larguraFaixaDiedro
  rw [hx]
  apply Nat.mul_le_mul_right
  split <;> split <;> omega

/-- Source: Portaria 1532/2008 [anexo] art. 9 n.º 1 (vigor 2020-08-01). Minutes of EI for a gable wall: 60 up to 28 m of height, 90 above, or more if the utilizações-tipo require it (`minutosUT`, 0 if nothing). -/
def minutosEmpena (alturaEdificio minutosUT : Nat) : Nat := max (if alturaEdificio ≤ 2800 then 60 else 90) minutosUT

/-- What is built where a gable wall meets two roofs. Lengths in cm. -/
structure RemateEmpena where
  desnivelCoberturas : Nat
  classeCoberturas : Resistencia
  /-- Height of the wall above the roofs (the "guarda-fogo"). -/
  alturaGuardaFogo : Nat
  /-- Protective strips in horizontal projection, one on each side, and their class. -/
  faixaLado1 : Nat
  faixaLado2 : Nat
  classeFaixa : Resistencia

/-- Source: Portaria 1532/2008 [anexo] art. 9 n.º 2 (vigor 2020-08-01). Roofs level or less than 1 m apart and without the resistance of the gable wall: a fire guard at least 1 m high, or a strip of that resistance of 1 m on each side, or double on one side. -/
def remateConforme (alturaEdificio minutosUT : Nat) (c : RemateEmpena) : Prop :=
  c.desnivelCoberturas < 100 → ¬ c.classeCoberturas.satisfaz (EI (minutosEmpena alturaEdificio minutosUT)) →
    100 ≤ c.alturaGuardaFogo ∨
      (c.classeFaixa.satisfaz (EI (minutosEmpena alturaEdificio minutosUT)) ∧
        ((100 ≤ c.faixaLado1 ∧ 100 ≤ c.faixaLado2) ∨ 200 ≤ c.faixaLado1 ∨ 200 ≤ c.faixaLado2))

/-! ## Roofs -/

/-- A building seen from its roof. Lengths in cm, areas in dm². -/
structure Cobertura where
  alturaEdificio : Nat
  classeAltura : ClasseAltura
  pisosAcimaDoPisoDeReferencia : Nat
  unifamiliar : Bool
  terracoAcessivel : Bool
  terraco : Bool
  utxii : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 10 n.º 1 (vigor 2020-08-01). Roof access, except for buildings with only one floor above the reference floor or single-family houses: over 28 m, through every protected stair linked directly to the reference plane; otherwise from the common vertical circulation or horizontal circulation joined to it (a hatch is enough). -/
def acessoCobertura (b : Cobertura) (todasEscadasProtegidasLigadas acessoPorCirculacoesComuns : Bool) : Prop :=
  ¬ (b.pisosAcimaDoPisoDeReferencia = 1 ∨ b.unifamiliar = true) →
    if 2800 < b.alturaEdificio then todasEscadasProtegidasLigadas = true else acessoPorCirculacoesComuns = true

/-- Source: Portaria 1532/2008 [anexo] art. 10 n.º 2 and n.º 3 (vigor 2020-08-01). Over 28 m the roof must be an accessible terrace, with nothing built on it but what the technical installations need, up to 50 % of its usable area. -/
def terracoAcima28m (b : Cobertura) (areaTerraco areaInstalacoes : Nat) (outrasConstrucoes : Bool) : Prop :=
  2800 < b.alturaEdificio → b.terracoAcessivel = true ∧ outrasConstrucoes = false ∧ 2 * areaInstalacoes ≤ areaTerraco

/-- Source: Portaria 1532/2008 [anexo] art. 10 n.º 4 and n.º 5 (vigor 2020-08-01). Buildings over 9 m and up to 28 m with a roof that is not a terrace: an outer guard at least 0,60 m high on the whole perimeter; if it has fixing elements, the openings are spaced at most 0,12 m. -/
def guardaCobertura (b : Cobertura) (emTodaPeriferia : Bool) (alturaGuarda : Nat) (elementosFixacao : Bool) (espacamento : Nat) : Prop :=
  900 < b.alturaEdificio → b.alturaEdificio ≤ 2800 → b.terraco = false →
    emTodaPeriferia = true ∧ 60 ≤ alturaGuarda ∧ (elementosFixacao = true → espacamento ≤ 12)

/-- Source: Portaria 1532/2008 [anexo] art. 10 n.º 6 and n.º 10 (vigor 2020-08-01). An opening in an outer wall overlooking the roof of another building or body is allowed only if the roof covering is A1 for 4 m from the wall (`larguraFaixaA1` in cm); not applied to roofs of UT XII, which follow their own conditions. -/
def vaoSobranceiroPermitido (b : Cobertura) (larguraFaixaA1 : Nat) : Prop := b.utxii = false → 400 ≤ larguraFaixaA1

/-- Source: Portaria 1532/2008 [anexo] art. 10 n.º 7 and n.º 10 (vigor 2020-08-01). Roof structure of a terrace: REI with the minutes required of the structural elements of the utilização-tipo served (parameter, from quadro IX); not for UT XII. -/
def estruturaTerraco (b : Cobertura) (minutosEstruturaUT : Nat) (elemento : Resistencia) : Prop :=
  b.terraco = true → b.utxii = false → elemento.satisfaz (REI minutosEstruturaUT)

/-- Source: Portaria 1532/2008 [anexo] art. 10 n.º 8 and n.º 10 (vigor 2020-08-01). For roofs that are not terraces, "em edifícios de média altura, considera-se suficiente" a structure of A1 materials or wood; not for UT XII. This says when that alternative is open. -/
def alternativaA1OuMadeira (b : Cobertura) : Prop := b.terraco = false ∧ b.utxii = false ∧ b.classeAltura = .media

/-- The structure of the roof complies: either the alternative of n.º 8 is open and used, or the resistance otherwise due (parameter, artigo 15) is met. -/
def estruturaNaoTerraco (b : Cobertura) (materiaisA1OuMadeira : Bool) (exigida elemento : Resistencia) : Prop :=
  (alternativaA1OuMadeira b ∧ materiaisA1OuMadeira = true) ∨ elemento.satisfaz exigida

/-- Source: Portaria 1532/2008 [anexo] art. 10 n.º 9 (vigor 2020-08-01). Glazed elements of the roof within the 4 m strip must be fixed and EI 60 or better. n.º 10 does not exclude UT XII from this one. -/
def envidracadoCobertura (distanciaParede : Nat) (fixo : Bool) (c : Resistencia) : Prop :=
  distanciaParede ≤ 400 → fixo = true ∧ c.satisfaz (EI 60)

/-- Source: Portaria 1532/2008 [anexo] art. 10 n.º 11, n.º 12, n.º 13 (vigor 2020-08-01). Reaction to fire: terrace coverings as quadro VI (parameter), without prejudice to the A1 strip of n.º 6; outer covering of pitched roofs C-s2, d0; closures of roof openings outside the 4 m strip B-s1, d0. -/
def reacaoCobertura (quadroVI : Reacao) (terraco : Bool) (revestimento : Reacao) (vaosForaDaFaixa : List Reacao) : Prop :=
  revestimento.satisfaz (if terraco then quadroVI else Cs2d0) ∧ ∀ v ∈ vaosForaDaFaixa, v.satisfaz Bs1d0

/-- Finding: two roofs that differ only in the height class, both of wood and neither a terrace.
n.º 8 accepts the one of "média altura" and not the one of "pequena altura", when the timber
does not reach the class otherwise due (`exigida`, from artigo 15, taken equal for both). It
depends on reading "em edifícios de média altura" a contrario, and on artigo 15 reaching the roof
structure. -/
theorem art10_n8_omite_pequena_altura (b : Cobertura) (exigida elemento : Resistencia) (ht : b.terraco = false)
    (hx : b.utxii = false) (hf : ¬ elemento.satisfaz exigida) :
    estruturaNaoTerraco { b with classeAltura := .media } true exigida elemento ∧
      ¬ estruturaNaoTerraco { b with classeAltura := .pequena } true exigida elemento := by
  constructor
  · exact Or.inl ⟨⟨ht, hx, rfl⟩, rfl⟩
  · rintro (⟨⟨_, _, h⟩, _⟩ | h)
    · exact absurd h (by simp)
    · exact hf h

/-! ## Water -/

inductive TipoHidrante
  | marco
  | bocaDN70
  | bocaDN50
  deriving DecidableEq

/-- Every point to be served (exits on the accessible façades that are part of the escape routes, and supply inlets of the dry or wet risers) has a hydrant within 30 m. `dist h p` in cm. -/
def cobertura30m {H P : Type} (hidrantes : List H) (pontos : List P) (dist : H → P → Nat) : Prop :=
  ∀ p ∈ pontos, ∃ h ∈ hidrantes, dist h p ≤ 3000

/-- The stricter reading: every hydrant is within 30 m of every such point. -/
def cobertura30mLiteral {H P : Type} (hidrantes : List H) (pontos : List P) (dist : H → P → Nat) : Prop :=
  ∀ h ∈ hidrantes, ∀ p ∈ pontos, dist h p ≤ 3000

/-- Source: Portaria 1532/2008 [anexo] art. 12 n.º 1, n.º 2, n.º 3 (vigor 2020-08-01). Outdoor hydrants on the public network (a private one only if the public is not adequate), to EN 14384, pillar hydrants preferred where the pipe's diameter and pressure allow; pillars by the kerb of the pavements along the access roads, within 30 m of the exits and riser inlets. -/
def marcosConformes {H P : Type} (marcos : List H) (pontos : List P) (dist : H → P → Nat)
    (redePublicaAdequada redePrivada normaEN14384 juntoAoLancil canalizacaoPermiteMarco usaBocasEmVezDeMarcos : Bool) : Prop :=
  (redePrivada = true → redePublicaAdequada = false) ∧ normaEN14384 = true ∧
    (canalizacaoPermiteMarco = true → usaBocasEmVezDeMarcos = false) ∧ juntoAoLancil = true ∧ cobertura30m marcos pontos dist

/-- Source: Portaria 1532/2008 [anexo] art. 12 n.º 4 and n.º 5 (vigor 2020-08-01). Hydrant outlets ("bocas-de-incêndio"), boxed, protected and signed; those on the outer walls or boundary walls are 0,4 to 0,8 m above the pavement (`cotas`, in cm) and within 30 m of the exits and riser inlets; in some urban areas at most 40 m apart may be required (`maiorIntervalo`). -/
def bocasConformes {H P : Type} (bocas : List H) (pontos : List P) (dist : H → P → Nat) (cotas : List Nat)
    (encastradasProtegidasSinalizadas exigidoIntervalo40m : Bool) (maiorIntervalo : Nat) : Prop :=
  encastradasProtegidasSinalizadas = true ∧ (∀ c ∈ cotas, 40 ≤ c ∧ c ≤ 80) ∧ cobertura30m bocas pontos dist ∧
    (exigidoIntervalo40m = true → maiorIntervalo ≤ 4000)

/-- Source: Portaria 1532/2008 [anexo] art. 12 n.º 6 (vigor 2020-08-01). Permanent open-air venues: hydrants by the access roads, within the distance of quadro VIII (missing from the DB text, a parameter). -/
def hidrantesRecintoArLivre (distanciaQuadroVIII : Nat) (distancias : List Nat) : Prop :=
  ∃ d ∈ distancias, d ≤ distanciaQuadroVIII

/-- Source: Portaria 1532/2008 [anexo] art. 12 n.º 7 (vigor 2020-08-01). Minimum flow per hydrant, in l/s, when there is no public network: pillar 20, DN 70 outlet 8, DN 50 outlet 4. -/
def caudalMinimo : TipoHidrante → Nat
  | .marco => 20
  | .bocaDN70 => 8
  | .bocaDN50 => 4

/-- A hydrant with its flow (l/s) and dynamic pressure (kPa). -/
structure Hidrante where
  tipo : TipoHidrante
  caudal : Nat
  pressao : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 12 n.º 7 (vigor 2020-08-01). No public network: a fire tank of at least 60 m³ (`capacidade` in litres), by gravity or pumped, giving each hydrant, for a maximum of two, its minimum flow at 150 kPa or more. `emUso` are the hydrants counted. -/
def depositoConforme (capacidade : Nat) (graviticoOuBombado : Bool) (emUso : List Hidrante) : Prop :=
  60000 ≤ capacidade ∧ graviticoOuBombado = true ∧ emUso.length ≤ 2 ∧
    ∀ h ∈ emUso, 150 ≤ h.pressao ∧ caudalMinimo h.tipo ≤ h.caudal

/-- Source: Portaria 1532/2008 [anexo] art. 12 n.º 8 (vigor 2020-08-01). No public network, 1.ª categoria de risco, and n.º 7 not achievable: the building's own water reserves (wells, tanks, cisterns) may feed the hydrants. -/
def reservasDoEdificioAdmitidas (redePublica : Bool) (categoria : Categoria) (n7Possivel : Bool) : Prop :=
  redePublica = false ∧ categoria = cat1 ∧ n7Possivel = false

/-- The stricter reading of "qualquer das saídas" implies the coverage reading as soon as there is a hydrant. -/
theorem hidrantes_leituras {H P : Type} (h : H) (hs : List H) (ps : List P) (dist : H → P → Nat)
    (k : cobertura30mLiteral (h :: hs) ps dist) : cobertura30m (h :: hs) ps dist :=
  fun p hp => ⟨h, List.mem_cons_self, k h List.mem_cons_self p hp⟩

/-- The converse fails: exits 100 m apart, each with its own hydrant at the door, pass the first reading only. -/
theorem hidrantes_leituras_diferem :
    ∃ (dist : Bool → Bool → Nat), cobertura30m [true, false] [true, false] dist ∧
      ¬ cobertura30mLiteral [true, false] [true, false] dist := by
  refine ⟨fun h p => if h = p then 0 else 10000, ?_, ?_⟩
  · intro p _
    exact ⟨p, by cases p <;> simp, by simp⟩
  · intro k
    have := k true (by simp) false (by simp)
    simp at this

/-- What the 60 m³ of n.º 7 buy: with two pillar hydrants at the minimum flow the smallest tank lasts exactly 1500 s (25 minutes). -/
theorem autonomia_minima_dois_marcos (t : Nat) : 2 * caudalMinimo .marco * t ≤ 60000 ↔ t ≤ 1500 := by
  simp only [caudalMinimo]
  omega

/-! ## Structure -/

/-- What is known about a building, or part of one, for the resistance of its structure. Areas in dm². -/
structure Estrutura where
  ut : UT
  categoria : Categoria
  habitacaoUnifamiliar : Bool
  /-- A single floor at the reference plane (there may be floors below it). -/
  umSoPisoNoPlanoReferencia : Bool
  pisosAbaixo : Nat
  areaPisoReferencia : Nat
  areaGalerias : Nat
  alojamentoParqueCampismo : Bool

/-- Outcome of artigo 15 for one element. -/
inductive ExigenciaEstrutural
  | nenhuma
  | classe (c : Resistencia)
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 15 n.º 6 (vigor 2020-08-01). No resistance required: single-family housing of UT I, 1.ª categoria; UT II to XII, 1.ª categoria, with only one floor, at the reference plane; lodging buildings in camping sites. -/
def isentoResistencia (b : Estrutura) : Bool :=
  (decide (b.ut = .I) && decide (b.categoria = cat1) && b.habitacaoUnifamiliar) ||
  (decide (b.ut ≠ .I) && decide (b.categoria = cat1) && b.umSoPisoNoPlanoReferencia && decide (b.pisosAbaixo = 0)) ||
  b.alojamentoParqueCampismo

/-- Source: Portaria 1532/2008 [anexo] art. 15 n.º 2 and n.º 3 (vigor 2020-08-01). The single-floor regime: UT II to XII of the 2.ª to 4.ª categories with one floor at the reference plane; raised galleries are allowed while under 20 % of the floor's area. -/
def regimePisoUnico (b : Estrutura) : Bool :=
  decide (b.ut ≠ .I) && decide (b.categoria ≠ cat1) && b.umSoPisoNoPlanoReferencia &&
    decide (5 * b.areaGalerias < b.areaPisoReferencia)

/-- Source: Portaria 1532/2008 [anexo] art. 15 n.º 1, n.º 2, n.º 4, n.º 6 (vigor 2020-08-01). Minimum standard resistance of an element: none if exempt; R 60 or REI 60 (if it also separates compartments) in the single-floor regime, except floors below the reference plane; otherwise quadro IX (parameter). n.º 1 also allows, instead, a resistance that lasts through all phases of the fire-fighting; n.º 5 leaves the verification to the Eurocodes. -/
def exigenciaEstrutural (quadroIX : UT → Categoria → Bool → Resistencia) (b : Estrutura) (compartimenta emPisoAbaixo : Bool) :
    ExigenciaEstrutural :=
  if isentoResistencia b then .nenhuma
  else if regimePisoUnico b && !emPisoAbaixo then .classe (if compartimenta then REI 60 else R 60)
  else .classe (quadroIX b.ut b.categoria compartimenta)

/-- Source: Portaria 1532/2008 [anexo] art. 15 n.º 1 (vigor 2020-08-01). An element complies if its functions hold through every phase of the fire-fighting, including the aftermath, or if it has the standard resistance required. -/
def elementoEstruturalConforme (exigencia : ExigenciaEstrutural) (garanteTodasAsFases : Bool) (c : Resistencia) : Prop :=
  match exigencia with
  | .nenhuma => True
  | .classe q => garanteTodasAsFases = true ∨ c.satisfaz q

/-- The exemption of n.º 6 and the regime of n.º 2 never meet, camping lodging aside. -/
theorem isencao_e_piso_unico_disjuntos (b : Estrutura) (hc : b.alojamentoParqueCampismo = false) :
    ¬ (isentoResistencia b = true ∧ regimePisoUnico b = true) := by
  simp only [isentoResistencia, regimePisoUnico, hc]
  by_cases h : b.categoria = cat1 <;> simp [h]

/-- Housing of UT I never gets the single-floor regime: outside the exemption it always goes to quadro IX, even on one floor. -/
theorem habitacao_piso_unico_vai_ao_quadro (q : UT → Categoria → Bool → Resistencia) (b : Estrutura) (c p : Bool) (hu : b.ut = .I)
    (hi : isentoResistencia b = false) : exigenciaEstrutural q b c p = .classe (q .I b.categoria c) := by
  simp [exigenciaEstrutural, hi, regimePisoUnico, hu]

/-! ## Fire compartments -/

/-- A floor that would be joined with others: level relative to the reference plane (0) and usable area in dm². -/
structure Piso where
  nivel : Int
  area : Nat

/-- A group of floors in one fire compartment. -/
structure Compartimento where
  ut : UT
  categoria : Categoria
  classeAltura : ClasseAltura
  pisos : List Piso
  /-- Levels where there are rooms of risk D. -/
  niveisComD : List Int

def Compartimento.areaTotal (k : Compartimento) : Nat := (k.pisos.map Piso.area).sum

/-- Source: Portaria 1532/2008 [anexo] art. 18 n.º 4 (vigor 2020-08-01). Up to three floors may form one compartment in buildings of "pequena altura", for UT III, VII and VIII, and for IV and V if rooms D are only on the reference floor; none over 800 m² or more than one floor below the reference plane. The total is limited by `areaConforme`. -/
def juncaoTresPisos (k : Compartimento) : Prop :=
  k.classeAltura = .pequena ∧
    ((k.ut = .III ∨ k.ut = .VII ∨ k.ut = .VIII) ∨ ((k.ut = .IV ∨ k.ut = .V) ∧ ∀ n ∈ k.niveisComD, n = 0)) ∧
    k.pisos.length ≤ 3 ∧ ∀ p ∈ k.pisos, p.area ≤ 80000 ∧ -1 ≤ p.nivel

/-- Source: Portaria 1532/2008 [anexo] art. 18 n.º 1, n.º 3, n.º 4 (vigor 2020-08-01). Covered floors form separate compartments "em regra"; not so for UT I of the 1.ª categoria, nor for the groups of n.º 4. -/
def pisosPodemPartilhar (k : Compartimento) : Prop :=
  k.pisos.length ≤ 1 ∨ (k.ut = .I ∧ k.categoria = cat1) ∨ juncaoTresPisos k

/-- Circumstances that enlarge the maximum area. -/
structure Ampliacao where
  /-- Smoke control that complies, with a reasoned justification. -/
  controloFumoJustificado : Bool
  /-- Free height kept clear of smoke above the highest occupied point, in cm. -/
  alturaLivreFumo : Nat
  espacoAmploCoberto : Bool
  /-- Automatic water sprinklers with full cover. -/
  extincaoAutomaticaTotal : Bool
  /-- The regulation itself requires those sprinklers. -/
  extincaoExigida : Bool
  locaisD : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 18 n.º 5 (vigor 2020-08-01). The maximum areas may be enlarged, with reasons, in large covered spaces of UT VIII (as chapter VI of title VIII provides), VI, IX and X, with smoke control keeping 4 m free of smoke. The text sets no new maximum. -/
def ampliacaoAdmissivel (ut : UT) (a : Ampliacao) : Prop :=
  (ut = .VIII ∨ ut = .VI ∨ ut = .IX ∨ ut = .X) ∧ a.controloFumoJustificado = true ∧ a.espacoAmploCoberto = true ∧
    400 ≤ a.alturaLivreFumo

/-- Source: Portaria 1532/2008 [anexo] art. 18 n.º 2 and n.º 6 (vigor 2020-08-01). Maximum usable area of a compartment: quadro XII (parameter, in dm²), doubled with full automatic water sprinklers not required by the regulation; never doubled for UT I or rooms D. -/
def areaMaxima (quadroXII : UT → Nat) (ut : UT) (a : Ampliacao) : Nat :=
  if a.extincaoAutomaticaTotal = true ∧ a.extincaoExigida = false ∧ ut ≠ .I ∧ a.locaisD = false then 2 * quadroXII ut
  else quadroXII ut

/-- Source: Portaria 1532/2008 [anexo] art. 18 n.º 2, n.º 4, n.º 5 (vigor 2020-08-01). The area of the compartment, all its floors together, is within the maximum, or the enlargement of n.º 5 is admitted. -/
def areaConforme (quadroXII : UT → Nat) (k : Compartimento) (a : Ampliacao) : Prop :=
  k.areaTotal ≤ areaMaxima quadroXII k.ut a ∨ ampliacaoAdmissivel k.ut a

/-- Source: Portaria 1532/2008 [anexo] art. 18 n.º 7 (vigor 2020-08-01). Minimum minutes of EI or REI around a compartment: 30 for UT I and III to X, 60 for the others (II, XI, XII). -/
def minutosCompartimento : UT → Nat
  | .II | .XI | .XII => 60
  | _ => 30

/-- Source: Portaria 1532/2008 [anexo] art. 18 n.º 7 and n.º 9 (vigor 2020-08-01). The same, where `n9` says whether the building is in one of the "situações previstas no n.º 5 do artigo 15.º", for which EI 30 or REI 30 is enough. -/
def minutosCompartimentoComN9 (ut : UT) (n9 : Bool) : Nat := if n9 then 30 else minutosCompartimento ut

/-- Source: Portaria 1532/2008 [anexo] art. 18 n.º 7 (vigor 2020-08-01). Elements and openings of the compartment's envelope: EI or REI for the minutes above, openings E 30 if fixed and E 30 C if not. -/
def envolventeCompartimento (ut : UT) (n9 suporte : Bool) (elemento : Resistencia) (vaos : List (Bool × Resistencia)) : Prop :=
  elemento.satisfaz (eiOuRei suporte (minutosCompartimentoComN9 ut n9)) ∧ ∀ v ∈ vaos, v.2.satisfaz (vaoProtegido v.1 30)

/-- Source: Portaria 1532/2008 [anexo] art. 18 n.º 8 (vigor 2020-08-01). Links between floors by ramps, escalators, an open covered courtyard or other access that is not an escape route need no fixed fire-resisting elements if, together: each floor's compartment is within the maximum area, there are no dwellings nor rooms D or E on those floors, and smoke is controlled by a pressure hierarchy. -/
def dispensaProtecaoInterligacao (viaDeEvacuacao : Bool) (maximo : Nat) (areasPorPiso : List Nat) (fogosHabitacao locaisDouE
    controloFumoPorPressoes : Bool) : Prop :=
  viaDeEvacuacao = false ∧ (∀ a ∈ areasPorPiso, a ≤ maximo) ∧ fogosHabitacao = false ∧ locaisDouE = false ∧
    controloFumoPorPressoes = true

/-- Finding: 15 n.º 5 ("A verificação do disposto nos números anteriores deve ser feita de acordo com [...] os Eurocódigos") singles out no situation, so a literal reading of the reference in 18 n.º 9 covers every building. Then 30 minutes suffice for every UT, against the 60 that n.º 7 sets exactly for II, XI and XII. -/
theorem art18_n9_remissao_literal (ut : UT) :
    minutosCompartimentoComN9 ut true = 30 ∧
      (minutosCompartimentoComN9 ut true < minutosCompartimentoComN9 ut false ↔ ut = .II ∨ ut = .XI ∨ ut = .XII) := by
  cases ut <;> decide

/-- Three floors of the greatest area still total at most 2400 m², so the table limit only matters under n.º 4 when it is lower. -/
theorem tres_pisos_max_2400 (k : Compartimento) (h : juncaoTresPisos k) : k.areaTotal ≤ 240000 := by
  obtain ⟨_, _, hl, hp⟩ := h
  unfold Compartimento.areaTotal
  have key : ∀ l : List Piso, (∀ p ∈ l, p.area ≤ 80000) → (l.map Piso.area).sum ≤ 80000 * l.length := by
    intro l
    induction l with
    | nil => intro _; simp
    | cons x xs ih =>
      intro hx
      have h1 := hx x List.mem_cons_self
      have h2 := ih (fun p hp => hx p (List.mem_cons_of_mem _ hp))
      simp only [List.map_cons, List.sum_cons, List.length_cons]
      omega
  have := key k.pisos (fun p hp' => (hp p hp').1)
  omega

/-! ## Inner courtyards -/

/-- A courtyard. Lengths in cm. -/
structure Patio where
  altura : Nat
  /-- Diameter of the largest vertical cylinder that fits in plan. -/
  diametroInscrito : Nat
  /-- Smaller horizontal side (distance between slab edges or façade elements). -/
  menorDimensao : Nat
  /-- The cylinder cannot be wider than the smaller side. -/
  cabe : diametroInscrito ≤ menorDimensao
  coberto : Bool
  fechado : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 19 n.º 1 a) (vigor 2020-08-01). Minimum diameter of the inscribed cylinder: H up to 7 m, never under 4 m. Above 7 m the formula ii) is missing from the DB text (parameter). -/
def diametroMinimo (formulaII : Nat → Nat) (altura : Nat) : Nat := if altura ≤ 700 then max altura 400 else formulaII altura

/-- What the envelope of a covered, closed courtyard separates it from. -/
inductive Confinante
  | localD
  | localE
  /-- A horizontal escape route, and whether it serves rooms D and rooms E. -/
  | caminho (serveD serveE : Bool)
  | outro
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 19 n.º 1 e) (vigor 2020-08-01). The envelope of covered closed courtyards must be EI 30 where it separates them from rooms D or E, or from horizontal escape routes "que sirvam locais de risco D". -/
def envolventeExigeEI30 (p : Patio) (c : Confinante) : Prop :=
  p.coberto = true ∧ p.fechado = true ∧ (c = .localD ∨ c = .localE ∨ ∃ e, c = .caminho true e)

/-- Source: Portaria 1532/2008 [anexo] art. 19 n.º 2 (vigor 2020-08-01). For escape routes that serve rooms E and overlook courtyards, the protection of e) may be given only by active smoke control with smoke panels or screens released by automatic detection. This says which neighbours qualify. -/
def alternativaAtivaAberta (c : Confinante) : Prop := ∃ d, c = .caminho d true

/-- Source: Portaria 1532/2008 [anexo] art. 19 n.º 1 and n.º 2 (vigor 2020-08-01). A courtyard is allowed if: the cylinder fits; its walls meet artigo 7 (input); if covered, ceilings and walls are A2-s1, d0 and floors Cfl-s2; closures of ceiling openings are B-s1, d0; and each stretch of the envelope that needs it is EI 30 or uses the alternative of n.º 2. -/
def patioPermitido (formulaII : Nat → Nat) (p : Patio) (paredesCumpremArt7 : Prop) (tetosEParedes pisos vaosTetos : List Reacao)
    (envolvente : List (Confinante × Resistencia × Bool)) : Prop :=
  diametroMinimo formulaII p.altura ≤ p.diametroInscrito ∧ paredesCumpremArt7 ∧
    (p.coberto = true → (∀ r ∈ tetosEParedes, r.satisfaz A2s1d0) ∧ ∀ r ∈ pisos, r.satisfaz Cfls2) ∧
    (∀ r ∈ vaosTetos, r.satisfaz Bs1d0) ∧
    ∀ t ∈ envolvente, envolventeExigeEI30 p t.1 → t.2.1.satisfaz (EI 30) ∨ (alternativaAtivaAberta t.1 ∧ t.2.2 = true)

/-- "Pátio interior" in Anexo I, 1, n.º 49: "vazio interior [...] cuja menor dimensão horizontal é inferior à respectiva altura". The same number fixes how the height and the smaller side are measured. -/
def ePatioInterior (p : Patio) : Prop := p.menorDimensao < p.altura

/-- Finding: up to 7 m of height, no void is both a "pátio interior" by definition and wide enough for a) i). It depends on "respectiva altura" being the height of the courtyard that the same definition describes. -/
theorem patio_ate_7m_impossivel (f : Nat → Nat) (p : Patio) (h : p.altura ≤ 700) :
    ¬ (ePatioInterior p ∧ diametroMinimo f p.altura ≤ p.diametroInscrito) := by
  rintro ⟨h1, h2⟩
  have := p.cabe
  simp only [diametroMinimo, if_pos h] at h2
  unfold ePatioInterior at h1
  omega

/-- Finding: the relaxation of n.º 2 meets a requirement of e) only for a route that serves rooms D and rooms E at once. For a route serving only E there is nothing to relax; for a mixed one, the EI 30 due because of D gives way. -/
theorem art19_n2_so_com_D_e_E (p : Patio) (c : Confinante) (hc : p.coberto = true) (hf : p.fechado = true) :
    (envolventeExigeEI30 p c ∧ alternativaAtivaAberta c) ↔ c = .caminho true true := by
  constructor
  · rintro ⟨⟨_, _, h⟩, d, hd⟩
    subst hd
    rcases h with h | h | ⟨e, h⟩
    · cases h
    · cases h
    · cases h; rfl
  · rintro rfl
    exact ⟨⟨hc, hf, Or.inr (Or.inr ⟨true, rfl⟩)⟩, true, rfl⟩

/-! ## Risk rooms C and D -/

/-- Elements of the envelope of a room, for the tables that give a class for each. -/
inductive Elemento
  | paredeNaoResistente
  | pavimentoOuParedeResistente
  | porta
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 21 n.º 1 and n.º 3 (vigor 2020-08-01). Class of the envelope of a room C: quadro XIV, or quadro XV for technical rooms and rooms of aggravated risk under n.º 3 of artigo 11 of DL 220/2008 (both tables are parameters). -/
def classeLocalC (quadroXIV quadroXV : Elemento → Resistencia) (agravado : Bool) : Elemento → Resistencia :=
  if agravado then quadroXV else quadroXIV

/-- Source: Portaria 1532/2008 [anexo] art. 21 n.º 2 (vigor 2020-08-01). Where the class is due for a boundary: a kitchen joined to a dining room may be treated as one set, with the class only on the set's outer boundary, if the smoke-control rules are respected. -/
def fronteiraExigeClasse (cozinhaLigadaASala controloFumoCumprido fronteiraInternaDoConjunto : Bool) : Bool :=
  !(cozinhaLigadaASala && controloFumoCumprido && fronteiraInternaDoConjunto)

/-- Source: Portaria 1532/2008 [anexo] art. 21 n.º 4 (vigor 2020-08-01). Tents and inflatable structures: rooms C are "em geral" forbidden inside, and go outside at least 5 m from the envelope (`distancia` in cm). -/
def localCEmTenda (noExterior : Bool) (distancia : Nat) : Prop := noExterior = true ∧ 500 ≤ distancia

/-- Source: Portaria 1532/2008 [anexo] art. 21 n.º 5 and n.º 6 (vigor 2020-08-01). Door class for the outside rooms C of n.º 4 and those of open-air venues: the table's, or only E 30 C when more than 5 m from places open to the public and from escape routes (distances in cm). -/
def portaLocalCExterior (classeDoQuadro : Resistencia) (distanciaPublico distanciaEvacuacao : Nat) : Resistencia :=
  if 500 < distanciaPublico ∧ 500 < distanciaEvacuacao then EC 30 else classeDoQuadro

/-- Source: Portaria 1532/2008 [anexo] art. 22 n.º 1 and n.º 2 (vigor 2020-08-01). Rooms D: every element of the envelope has the class of quadro XVI (parameter); over 400 m² of usable area (dm²) they are divided, by elements of the same classes, into subcompartments between which occupants can be moved on the level. -/
def localDConforme (quadroXVI : Elemento → Resistencia) (envolvente divisorias : List (Elemento × Resistencia)) (areaUtil
    subcompartimentos : Nat) (evacuacaoHorizontalEntreEles : Bool) : Prop :=
  (∀ x ∈ envolvente, x.2.satisfaz (quadroXVI x.1)) ∧
    (40000 < areaUtil → 2 ≤ subcompartimentos ∧ evacuacaoHorizontalEntreEles = true ∧
      ∀ x ∈ divisorias, x.2.satisfaz (quadroXVI x.1))

/-! ## Horizontal escape routes and lifts -/

/-- A horizontal escape route. Lengths in cm. -/
structure ViaHorizontal where
  comunicacaoComum : Bool
  categoria : Categoria
  comprimento : Nat
  /-- The floor is more than 28 m above the reference plane. -/
  alturaPiso : Int
  serveB : Bool
  /-- The rooms B served have alternative routes. -/
  alternativasB : Bool
  serveD : Bool
  galeriaFechadaDeLigacao : Bool
  interior : Bool
  /-- Rooms opening directly on the route. -/
  acessoC : Bool
  acessoD : Bool
  acessoE : Bool
  acessoF : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 25 n.º 1 (vigor 2020-08-01). Routes that need protection: common ones in the 3.ª and 4.ª categories or over 30 m long; those over 10 m on floors more than 28 m above, or below, the reference plane (`alturaPiso` in cm, negative if below); those serving rooms B without alternative routes; those serving rooms D; closed link galleries. -/
def viaExigeProtecao (v : ViaHorizontal) : Prop :=
  (v.comunicacaoComum = true ∧ (cat3 ≤ v.categoria ∨ 3000 < v.comprimento)) ∨
  (1000 < v.comprimento ∧ (2800 < v.alturaPiso ∨ v.alturaPiso < 0)) ∨
  (v.serveB = true ∧ v.alternativasB = false) ∨ v.serveD = true ∨ v.galeriaFechadaDeLigacao = true

/-- Which tables give the class of the walls and doors of an interior protected route. -/
inductive FonteClasse
  /-- Quadro XIX, by the height of the building (n.º 2). -/
  | quadroXIX
  /-- The strictest of quadros XIV to XIX for the rooms concerned (n.º 5). -/
  | maisGravosaXIVaXIX
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 25 n.º 2 and n.º 5 (vigor 2020-08-01). n.º 2: protected interior routes "que não dêem acesso directo a locais de risco C, D, E ou F" follow quadro XIX. n.º 5: interior routes giving direct access to rooms D or E take the strictest of quadros XIV to XIX. `none` when neither applies. -/
def fonteClasseVia (v : ViaHorizontal) (protecaoExigida : Bool) : Option FonteClasse :=
  if v.interior && (v.acessoD || v.acessoE) then some .maisGravosaXIVaXIX
  else if v.interior && protecaoExigida && !(v.acessoC || v.acessoF) then some .quadroXIX
  else none

/-- Source: Portaria 1532/2008 [anexo] art. 25 n.º 5 (vigor 2020-08-01). The minutes due under n.º 5: the greatest among quadro XIX and the tables of the rooms concerned (parameters). -/
def minutosMaisGravosos (minutosXIX : Nat) (minutosDosLocais : List Nat) : Nat := minutosDosLocais.foldl max minutosXIX

/-- Source: Portaria 1532/2008 [anexo] art. 25 n.º 3 and n.º 4 (vigor 2020-08-01). An outer route within 2 m to either side of an opening and 8 m in front of it (cm): the opening or the route needs E 30, unless the opening is more than 6 m above the route. Where the route has no dead ends, openings of the façade itself need none. -/
def vaoJuntoViaExteriorExigeE30 (afastamentoLateral distanciaFrente alturaVaoAcimaDaVia : Nat) (viaComImpasse vaoDaPropriaFachada : Bool) : Prop :=
  afastamentoLateral ≤ 200 ∧ distanciaFrente ≤ 800 ∧ ¬ 600 < alturaVaoAcimaDaVia ∧
    ¬ (viaComImpasse = false ∧ vaoDaPropriaFachada = true)

/-- Finding: an interior route that needs protection gets no class from n.ºs 2 and 5 exactly when it opens on a room C or F and on no room D or E. The same route without that door to a riskier room would fall under quadro XIX. The general minimum of 18 n.º 7 may still apply through 14 n.º 10. -/
theorem via_com_C_ou_F_sem_classe (v : ViaHorizontal) (hi : v.interior = true) :
    fonteClasseVia v true = none ↔ (v.acessoC = true ∨ v.acessoF = true) ∧ v.acessoD = false ∧ v.acessoE = false := by
  simp only [fonteClasseVia, hi]
  cases v.acessoC <;> cases v.acessoD <;> cases v.acessoE <;> cases v.acessoF <;> simp

/-- A lift or bank of lifts. Lengths in cm. -/
structure Elevador where
  alturaEdificio : Nat
  /-- Floors served below the reference plane. -/
  pisosAbaixoServidos : Nat
  /-- Serves, below the reference plane, spaces of UT II (parking). -/
  serveUTIIAbaixo : Bool
  prioritarioBombeiros : Bool

/-- Which class the shaft walls and landing doors need. -/
inductive ClasseCaixa
  /-- Quadro XXII, through 27 n.º 1. -/
  | quadroXXII
  /-- Walls EI 60 or REI 60, doors E 30 C. -/
  | parede60porta30C
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 28 n.º 1 (vigor 2020-08-01). Walls EI or REI 60 and doors E 30 C if the lift serves more than one floor below the reference plane or the building exceeds 28 m; otherwise the class of 27 n.º 1. -/
def classeCaixaElevador (l : Elevador) : ClasseCaixa :=
  if 1 < l.pisosAbaixoServidos ∨ 2800 < l.alturaEdificio then .parede60porta30C else .quadroXXII

/-- Source: Portaria 1532/2008 [anexo] art. 28 n.º 1 (vigor 2020-08-01). The shaft meets its class; `quadroXXII` gives the walls and the doors of 27 n.º 1 (parameter). -/
def caixaConforme (quadroXXII : Resistencia × Resistencia) (l : Elevador) (suporte : Bool) (parede porta : Resistencia) : Prop :=
  match classeCaixaElevador l with
  | .quadroXXII => parede.satisfaz quadroXXII.1 ∧ porta.satisfaz quadroXXII.2
  | .parede60porta30C => parede.satisfaz (eiOuRei suporte 60) ∧ porta.satisfaz (EC 30)

/-- Source: Portaria 1532/2008 [anexo] art. 28 n.º 2 and n.º 4 (vigor 2020-08-01). A fire lobby is needed on the floors below the reference plane for lifts serving UT II there, and for the firefighters' priority lifts of buildings over 28 m; it may be shared with the stair's. Other lifts over 28 m may open directly on the common corridors if n.º 1 is met. -/
def exigeCamaraCortaFogo (l : Elevador) (pisoAbaixoDoPlano : Bool) : Prop :=
  (pisoAbaixoDoPlano = true ∧ l.serveUTIIAbaixo = true) ∨ (2800 < l.alturaEdificio ∧ l.prioritarioBombeiros = true)

/-- Source: Portaria 1532/2008 [anexo] art. 28 n.º 3 (vigor 2020-08-01). Landing doors must be automatic, in every lift. -/
def portasPatamarConformes (automaticas : List Bool) : Prop := ∀ a ∈ automaticas, a = true

/-! ## Pipes and ducts -/

/-- Material of a pipe, for the waivers of 31 n.º 4. -/
inductive Material
  /-- Metal with its melting point in ºC. -/
  | metal (fusao : Nat)
  /-- Class B PVC, and whether it has sealing rings at the crossings giving the class of the element crossed. -/
  | pvcB (aneisSelagem : Bool)
  | outro
  deriving DecidableEq

/-- A pipe or duct ("canalização ou conduta"). Diameter in mm ("ou secção equivalente"). -/
structure Conduta where
  ventilacaoOuTratamentoAr : Bool
  diametro : Nat
  classeAltura : ClasseAltura
  /-- Crosses floors or walls of fire compartments. -/
  atravessaCompartimentacao : Bool
  /-- Crosses walls or floors between spaces occupied by different entities. -/
  atravessaEntidadesDistintas : Bool
  /-- Carries combustion fumes from generators, boiler rooms, kitchens or stand-alone heaters. -/
  efluentesCombustao : Bool
  percursoEmLocalC : Bool
  material : Material

/-- Source: Portaria 1532/2008 [anexo] art. 31 n.º 1 (vigor 2020-08-01). Must be housed in a duct ("ducto"): pipes over 315 mm, and those of buildings of "grande altura" that cross compartment floors or walls; never ventilation or air-treatment ducts. A building taller than "grande altura" is taken as included. -/
def exigeDucto (c : Conduta) : Prop :=
  c.ventilacaoOuTratamentoAr = false ∧
    (((c.classeAltura = .grande ∨ c.classeAltura = .muitoGrande) ∧ c.atravessaCompartimentacao = true) ∨ 315 < c.diametro)

/-- Source: Portaria 1532/2008 [anexo] art. 31 n.º 4 (vigor 2020-08-01). Waivers of n.º 3 a): metal melting above 850 ºC; class B PVC up to 125 mm with sealing rings giving the class of the element crossed. -/
def dispensaIsolamento (c : Conduta) : Prop :=
  match c.material with
  | .metal t => 850 < t
  | .pvcB aneis => c.diametro ≤ 125 ∧ aneis = true
  | .outro => False

/-- Source: Portaria 1532/2008 [anexo] art. 31 n.º 2, n.º 3, n.º 4, n.º 5 (vigor 2020-08-01). Pipes not housed under n.º 1 need insulation with the class of the elements crossed if: over 75 mm crossing compartments or separations between entities, unless waived; or carrying combustion fumes; or over 125 mm running inside a room C (on that stretch). The waiver reaches only the first case. -/
def exigeIsolamento (c : Conduta) : Prop :=
  ¬ exigeDucto c ∧
    ((75 < c.diametro ∧ (c.atravessaCompartimentacao = true ∨ c.atravessaEntidadesDistintas = true) ∧ ¬ dispensaIsolamento c) ∨
      c.efluentesCombustao = true ∨ (125 < c.diametro ∧ c.percursoEmLocalC = true))

/-- Source: Portaria 1532/2008 [anexo] art. 31 n.º 6 (vigor 2020-08-01). Refuse chutes (hoppers, branches and drop pipes): airtight, of A1 materials, and EI 60 both ways ("i-o"). -/
def condutaLixoConforme (estanque : Bool) (material : Reacao) (deDentroParaFora deForaParaDentro : Resistencia) : Prop :=
  estanque = true ∧ material.satisfaz A1 ∧ deDentroParaFora.satisfaz (EI 60) ∧ deForaParaDentro.satisfaz (EI 60)

/-- Source: Portaria 1532/2008 [anexo] art. 31 n.º 7 and n.º 8 (vigor 2020-08-01). Where the resistance must hold: only at the crossings for ducts that can be shut by automatic dampers; otherwise along the whole length. Smoke-control ducts follow title VI instead (`none`). -/
def extensaoDaResistencia (controloFumo obturacaoAutomatica : Bool) : Option Bool :=
  if controloFumo then none else some (!obturacaoAutomatica)

/-- Source: Portaria 1532/2008 [anexo] art. 32 n.º 1 and n.º 3 (vigor 1900-01-01). Ducts over 0,2 m² in section (dm²) are of A1 materials. Ducts housing pipes of combustible liquids or gases have no partitions, and their vertical stretches have two permanent openings to the outside of at least 0,1 m² each, one at the base above the surrounding ground and one at roof level. -/
def ductoConforme (seccao : Nat) (material : Reacao) (combustiveis seccionado trocoVertical : Bool) (aberturaBase aberturaTopo : Nat)
    (baseAcimaDoTerreno : Bool) : Prop :=
  (20 < seccao → material.satisfaz A1) ∧
    (combustiveis = true → seccionado = false ∧
      (trocoVertical = true → 10 ≤ aberturaBase ∧ baseAcimaDoTerreno = true ∧ 10 ≤ aberturaTopo))

/-- Source: Portaria 1532/2008 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Other ducts are to be partitioned by A1 septa where they cross compartment walls or floors or separations between entities, "sempre que possível" (input `possivel`). -/
def septoExigido (combustiveis atravessaSeparacao possivel : Bool) : Bool := !combustiveis && atravessaSeparacao && possivel

/-- Source: Portaria 1532/2008 [anexo] art. 32 n.º 4 (vigor 1900-01-01). Access doors of ducts: E 30 C up to 28 m of building height, E 60 C above. -/
def portaDucto (alturaEdificio : Nat) : Resistencia := if alturaEdificio ≤ 2800 then EC 30 else EC 60

/-- The door class if the paragraph reserved by 32 n.º 4 is the one that now has number 8 in artigo 14 (the access door gives at least half the time of the element crossed). -/
def minutosPortaDuctoComReserva (alturaEdificio minutosElemento : Nat) : Nat :=
  max (portaDucto alturaEdificio).min ((minutosElemento + 1) / 2)

/-- The waiver of n.º 4 b) never reaches n.º 5: PVC that qualifies is at most 125 mm, and n.º 5 starts above 125 mm. Metal that qualifies can still need insulation inside a room C. -/
theorem pvc_dispensado_fora_do_n5 (c : Conduta) (a : Bool) (hm : c.material = .pvcB a) (h : dispensaIsolamento c) :
    ¬ 125 < c.diametro := by
  unfold dispensaIsolamento at h
  rw [hm] at h
  have := h.1
  omega

/-- Finding: 32 n.º 4 says "Sem prejuízo do disposto no n.º 7 do artigo 14.º", but in the DRE text of artigo 14 the half-time rule for ducts is n.º 8 (n.º 7 is about other materials). The reservation matters exactly when half the time of the element crossed exceeds the 30 or 60 minutes of n.º 4: for up to 28 m, elements above 60 minutes; above 28 m, elements above 120. -/
theorem art32_n4_remissao_desatualizada (h m : Nat) :
    (portaDucto h).min < minutosPortaDuctoComReserva h m ↔ (if h ≤ 2800 then 60 < m else 120 < m) := by
  unfold minutosPortaDuctoComReserva portaDucto
  by_cases k : h ≤ 2800 <;> simp only [k, if_true, if_false, EC] <;> omega

/-! ## Reaction to fire of fittings -/

/-- Source: Portaria 1532/2008 [anexo] art. 43 n.º 1, n.º 2, n.º 3 (vigor 2020-08-01). Suspended ceilings C-s2, d0; light-diffusing equipment set in them at most 25 % of the area of the space to light, and D-s2, d0; fixing and hanging devices A1. Areas in dm². -/
def tetoFalsoConforme (material : Reacao) (areaEspaco areaDifusores : Nat) (difusores : List Reacao) (fixacoes : List Reacao) : Prop :=
  material.satisfaz Cs2d0 ∧ 4 * areaDifusores ≤ areaEspaco ∧ (∀ r ∈ difusores, r.satisfaz Ds2d0) ∧ ∀ r ∈ fixacoes, r.satisfaz A1

/-- An upholstered or filled piece: structure, filling, and cover. -/
structure Estofo where
  estrutura : Reacao
  enchimento : Reacao
  involucro : Reacao
  involucroBemAderente : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 44 n.º 1 and n.º 2 (vigor 2020-08-01). Fixed furniture in rooms B or D: C-s2, d0; its filling may be D-s3, d0 if the lining adheres well and is C-s1, d0. -/
def mobiliarioFixoConforme (m : Estofo) : Prop :=
  m.estrutura.satisfaz Cs2d0 ∧
    (m.enchimento.satisfaz Cs2d0 ∨ (m.enchimento.satisfaz Ds3d0 ∧ m.involucroBemAderente = true ∧ m.involucro.satisfaz Cs1d0))

/-- Padding of seats and cushions (n.ºs 4 and 5): filling D-s3, d0 in a well-fitting cover C-s1, d0. -/
def almofadadoConforme (m : Estofo) : Prop :=
  m.enchimento.satisfaz Ds3d0 ∧ m.involucroBemAderente = true ∧ m.involucro.satisfaz Cs1d0

/-- Source: Portaria 1532/2008 [anexo] art. 44 n.º 3, n.º 4, n.º 5 (vigor 2020-08-01). Chairs, armchairs and benches for the public: "em geral" C-s2, d0; upholstered ones may have a D-s2, d0 structure with padding D-s3, d0 in a well-fitting C-s1, d0 cover. Cushions for spectators on stands follow the same padding rule (`almofadadoConforme`). -/
def assentoPublicoConforme (estofado : Bool) (m : Estofo) : Prop :=
  if estofado then m.estrutura.satisfaz Ds2d0 ∧ almofadadoConforme m else m.estrutura.satisfaz Cs2d0

/-- Where a sign or decoration hangs. -/
inductive Lugar
  | viaEvacuacao
  | localB
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 45 n.º 1, n.º 2, n.º 3 (vigor 2020-08-01). Information, signs, decoration or advertising in relief or hanging: in escape routes, at most 20 % of the wall or ceiling and B-s1, d0; in rooms B, C-s1, d0 is enough. Pictures, tapestries and works of art on walls may be excused from the reaction class if the wall's covering is A1. Areas in dm². -/
def elementoSuspensoConforme (l : Lugar) (areaSuporte areaElementos : Nat) (r : Reacao) (obraDeArteEmParede : Bool)
    (revestimentoParede : Reacao) : Prop :=
  (l = .viaEvacuacao → 5 * areaElementos ≤ areaSuporte) ∧
    (r.satisfaz (match l with | .viaEvacuacao => Bs1d0 | .localB => Cs1d0) ∨
      (obraDeArteEmParede = true ∧ revestimentoParede.satisfaz A1))

/-- Source: Portaria 1532/2008 [anexo] art. 45 n.º 4 (vigor 2020-08-01). No curtains or other elements hung across the direction of escape in escape routes or at the exits of rooms B, C, D, E or F. -/
def suspensoTransversalProibido (transversal emViaDeEvacuacao emSaidaDeLocalBaF : Bool) : Bool :=
  transversal && (emViaDeEvacuacao || emSaidaDeLocalBaF)

/-- A transparent panel of a tent or inflatable structure. -/
structure PainelTransparente where
  rigido : Bool
  /-- Thickness in mm. -/
  espessura : Nat
  reacao : Reacao

/-- Source: Portaria 1532/2008 [anexo] art. 46 n.º 1 and n.º 2 (vigor 2020-08-01). Tents and inflatable structures: covers and walls C-s2, d0. Skylights and side strips with transparent elements may be D-s2, d0 if rigid, or D-s3, d0 if flexible and at most 5 mm thick, when in all they are at most 20 % of the tent's area and more than 3,5 m apart (cm). -/
def tendaConforme (cobertura : Reacao) (areaTenda areaTransparente menorAfastamento : Nat) (paineis : List PainelTransparente) : Prop :=
  cobertura.satisfaz Cs2d0 ∧
    ((∀ p ∈ paineis, p.reacao.satisfaz Cs2d0) ∨
      (5 * areaTransparente ≤ areaTenda ∧ 350 < menorAfastamento ∧
        ∀ p ∈ paineis, p.reacao.satisfaz Cs2d0 ∨ (p.rigido = true ∧ p.reacao.satisfaz Ds2d0) ∨
          (p.rigido = false ∧ p.espessura ≤ 5 ∧ p.reacao.satisfaz Ds3d0)))

/-- Source: Portaria 1532/2008 [anexo] art. 46 n.º 3 (vigor 2020-08-01). Furniture and hanging elements in an inflatable structure follow the rules of artigos 44 and 45 as well. -/
def insuflavelConforme (moveis : List Estofo) (elementosSuspensos : Prop) : Prop :=
  (∀ m ∈ moveis, mobiliarioFixoConforme m) ∧ elementosSuspensos

/-- Source: Portaria 1532/2008 [anexo] art. 47 n.º 1 and n.º 2 (vigor 2020-08-01). Stages, platforms, stands and raised floors: C-s2, d0 on a structure (if any) of A1; continuous floors and steps with risers; the space beneath closed at the sides by elements of class D-s1 at least. -/
def bancadaConforme (material : Reacao) (estrutura : Option Reacao) (pavimentoContinuo degrausComEspelho : Bool) (fechoLateral : Reacao) : Prop :=
  material.satisfaz Cs2d0 ∧ (∀ e, estrutura = some e → e.satisfaz A1) ∧ pavimentoContinuo = true ∧ degrausComEspelho = true ∧
    fechoLateral.satisfaz Ds1

/-- A seat that meets the general class of 44 n.º 3 in all its parts does not pass n.º 4 by that alone: the cover must be C-s1, so a C-s2, d0 cover fails although the structure may then be worse. -/
theorem estofado_invólucro_mais_exigente :
    assentoPublicoConforme false ⟨Cs2d0, Cs2d0, Cs2d0, true⟩ ∧ ¬ assentoPublicoConforme true ⟨Cs2d0, Cs2d0, Cs2d0, true⟩ := by
  constructor
  · exact ⟨rfl, Or.inr ⟨Nat.le_refl _, Nat.le_refl _, Nat.le_refl _⟩⟩
  · rintro ⟨_, _, _, _, h | ⟨_, h, _⟩⟩
    · cases h
    · exact absurd h (by decide)

/-! ## Number of occupants -/

/-- Round `n / d` up. -/
def teto (n d : Nat) : Nat := (n + d - 1) / d

/-- A space counted by its installed capacity (51 n.º 2). -/
inductive Espaco
  /-- Sleeping places of UT IV, V and VII: occupants in beds. -/
  | dormida (ocupantesEmCamas : Nat)
  /-- Places for bedridden patients, UT V. -/
  | acamados (lugares : Nat)
  /-- Tourist apartments and houses: the number of quadro XXVI for their type. -/
  | apartamentoTuristico (quadroXXVI : Nat)
  /-- Fixed seats: conference, teaching, reading and show rooms, sports venues, places of worship. -/
  | lugaresFixos (lugares : Nat)
  /-- Archives and spaces of UT XII closed to the public: number declared by the operator, and usable area in dm². -/
  | arquivoOuUTXII (declarado areaUtil : Nat)
  /-- By density: index of quadro XXVII in hundredths of a person per m², and usable area in dm². -/
  | porArea (centesimosPorM2 areaUtil : Nat)
  /-- By length: index of quadro XXVIII in hundredths of a person per metre, and length in cm. -/
  | porComprimento (centesimosPorMetro comprimento : Nat)
  /-- Not covered by n.ºs 2 to 4: reasoned by the author of the project (n.º 8). -/
  | fundamentado (valor : Nat)

/-- Source: Portaria 1532/2008 [anexo] art. 51 n.º 2, n.º 3, n.º 4, n.º 8 (vigor 2020-08-01). Occupants of a space, rounded up: beds; 3,2 per place for bedridden patients; quadro XXVI; fixed seats; the number declared, at least 0,03 per m²; area or length times the index of quadros XXVII and XXVIII; the designer's reasoned figure elsewhere. -/
def efetivoEspaco : Espaco → Nat
  | .dormida n => n
  | .acamados n => teto (32 * n) 10
  | .apartamentoTuristico n => n
  | .lugaresFixos n => n
  | .arquivoOuUTXII declarado area => max declarado (teto (3 * area) 10000)
  | .porArea i area => teto (i * area) 10000
  | .porComprimento i l => teto (i * l) 10000
  | .fundamentado n => n

/-- Source: Portaria 1532/2008 [anexo] art. 51 n.º 1 (vigor 2020-08-01). The number of occupants of a building or venue is the sum over all the spaces that can be occupied. -/
def efetivoEdificio (espacos : List Espaco) : Nat := (espacos.map efetivoEspaco).sum

/-- Source: Portaria 1532/2008 [anexo] art. 51 n.º 5 (vigor 2020-08-01). To size escape routes and exits, children up to 3 and people limited in mobility, perception or reaction count 1,3 times. Result in tenths of a person. -/
def efetivoParaEvacuacaoDecimos (total limitados : Nat) : Nat := 10 * (total - limitados) + 13 * limitados

/-- Source: Portaria 1532/2008 [anexo] art. 51 n.º 6 and n.º 7 (vigor 2020-08-01). Density to use for a space: the highest of its possible uses, and the foreseeable one if that is higher (`previsivel`, 0 if none is foreseen). -/
def indiceAplicavel (indicesDosUsos : List Nat) (previsivel : Nat) : Nat := indicesDosUsos.foldl max previsivel

/-- Source: Portaria 1532/2008 [anexo] art. 51 n.º 9 (vigor 2020-08-01). Spaces of one utilização-tipo used by the same people at different times: the total "pode ter em conta" that they do not coexist, so it may go down to the busiest period. `porHorario` is the total of each period. -/
def efetivoMinimoHorarios (porHorario : List Nat) : Nat := porHorario.foldl max 0

theorem teto_spec (n d : Nat) (hd : 0 < d) : n ≤ d * teto n d ∧ d * teto n d < n + d := by
  unfold teto
  have h1 := Nat.div_add_mod (n + d - 1) d
  have h2 := Nat.mod_lt (n + d - 1) hd
  omega

/-- Rounding each space up never gives less than rounding the sum, and can give more: two rooms of 0,5 persons each count 2, not 1. Splitting a space by area can only raise the number of occupants. -/
theorem dividir_espaco_nao_reduz (i a b : Nat) :
    efetivoEspaco (.porArea i (a + b)) ≤ efetivoEdificio [.porArea i a, .porArea i b] := by
  simp only [efetivoEdificio, List.map, List.sum_cons, List.sum_nil, efetivoEspaco]
  have h := teto_spec (i * (a + b)) 10000 (by omega)
  have h1 := teto_spec (i * a) 10000 (by omega)
  have h2 := teto_spec (i * b) 10000 (by omega)
  have e : i * (a + b) = i * a + i * b := Nat.mul_add i a b
  omega

theorem dividir_espaco_pode_aumentar :
    efetivoEspaco (.porArea 50 200) = 1 ∧ efetivoEdificio [.porArea 50 100, .porArea 50 100] = 2 := by decide

/-- For bedridden patients the two factors multiply: a place counts 3,2 persons, and for exits
3,2 x 1,3 = 4,16, so more than four persons each. (For UT V, artigo 232 repeats the factor 1,3;
it is taken as the same correction, not a second one.) -/
theorem acamado_vale_mais_de_quatro (n : Nat) (h : 0 < n) :
    40 * n < efetivoParaEvacuacaoDecimos (efetivoEspaco (.acamados n)) (efetivoEspaco (.acamados n)) := by
  have h1 := teto_spec (32 * n) 10 (by omega)
  simp only [efetivoParaEvacuacaoDecimos, efetivoEspaco]
  omega

end Law.Acts.Portaria_1532_2008.P001
