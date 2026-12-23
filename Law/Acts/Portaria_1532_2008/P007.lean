import Law.Common

/-!
# Portaria 1532/2008 (fire-safety technical regulation), Título VIII: articles 291–308

## Articles formalized
Arts. 291, 292, 297 (utilizações-tipo X and XI), 300, 303, 306, 307, 308 (utilização-tipo XII).

## Modelling choices and readings
Units: distances in cm, volumes and capacities in ml, areas in dm² (1 m² = 100), temperatures in tenths of a
degree Celsius, fire resistance in minutes. Articles 300–308 sit in the chapter on utilização-tipo XII (industry,
workshops, storage); being in that chapter is a precondition of those definitions and is not repeated as an input.

* Reaction to fire: classes are ordered A1 (best) … F. A requirement that names no smoke or droplet index ("classe
  A2") puts no condition on them. An A1 material, which carries no indices, meets every requirement.
* "Sem prejuízo de disposições mais gravosas": the other requirements of the regulation are a list parameter and
  apply cumulatively (the general tables of art. 39 to 41 are missing from the DB text).
* Art. 300: quadro XLIX is missing from the DB text ("ver documento original"). The distance it gives for the case
  at hand is the parameter `dQuadro`; everything else in the article is encoded. The "quando confrontem" clause of
  n.º 1 may qualify the openings only, or the walls as well: both readings are kept (`LeituraParede`).
  N.º 3 is read literally: each of the two limits (the table distance, and its half) grows by 4 m. The article does
  not say which element then bears the resistance requirement when what faces the building is outdoor equipment.
* Art. 303 n.º 5 a) is a permission ("podem"): it regulates storage in the workplace and forbids nothing elsewhere.
* Art. 303 n.º 2 opens "Sem prejuízo da alínea a) do n.º 6", a rule on compressed-gas containers. For paint that is
  not in such a container the reservation does nothing (`ressalva_literal_vazia`). A reference to n.º 5 a) would
  give a different result (`ressalva_leituras_diferem`). This is only noted: pressurised paint cans could give the
  printed reference some content.
* Art. 303 n.º 4 reaches every place where combustible liquids are stored or handled, and n.º 5 is "sem prejuízo" of
  it. Read literally, the workplace tolerance of n.º 5 a) therefore does not dispense with the n.º 4 construction
  (`tolerancia_a_sem_efeito`).
* Art. 307 n.º 2 speaks of "a eficácia dos extintores", so it is read as lowering the portable rating only, never the
  number of 50 kg mobile extinguishers. Tier a) has no tier below it, so nothing changes there.
* Art. 308 n.º 1: "com ponto de inflamação inferior a 55 ºC" may qualify only the solvents or all the products listed
  (`LeituraInflamacao`). "Área superior a 30 m2" is read as the area of the space, not of the building.

## Findings
* `n5_omisso_iff`: for liquids with a flash point below 21 ºC, art. 303 n.º 5 says nothing for a
  total capacity of exactly 20 l or exactly 200 l: a) is for «inferior a 20 l», b) for «superior a
  20 l e inferior a 200 l» and c) for «superior a 200 l». Those capacities are not without a rule.
  N.º 4 still applies to them, because it covers every place «onde sejam armazenados ou manuseados
  líquidos combustíveis» and n.º 5 is «Sem prejuízo do disposto no número anterior». The
  republication by Portaria 135/2020 has the same limits.
* `escaloes_sobrepostos_se_inclusivo`, `escaloes_com_lacuna_se_exclusivo` (art. 307 n.º 1; depends
  on the reading of «entre»). If both ends are included, the volume tiers overlap at 100 l and
  200 l with different requirements; the ratings are minimums («Eficácia mínima»), so whoever meets
  the higher tier meets both. If both ends are excluded, 50, 100, 200 and 750 l are left uncovered.
  If each tier starts at its lower end, there is no overlap and no gap; `escalao` applies this
  reading. Two texts support it: a) stops before 50 l («inferior a 50 l»), which leaves 50 l to b),
  and e) is only for the litres «adicionais», which leaves 750 l to d).

## Left out
How "elsewhere in this regulation" dimensioning rules (water curtains, sprinklers, ventilation)
work; they enter as `Bool` facts.
-/

namespace Law.Acts.Portaria_1532_2008.P007

/-! ## Vocabulary -/

/-- Reaction-to-fire classes, best to worst. -/
inductive Euro | A1 | A2 | B | C | D | E | F
  deriving DecidableEq, Repr

/-- Position in the order, 0 = best. -/
def Euro.grau : Euro → Nat
  | .A1 => 0 | .A2 => 1 | .B => 2 | .C => 3 | .D => 4 | .E => 5 | .F => 6

inductive Fumo | s1 | s2 | s3
  deriving DecidableEq, Repr
def Fumo.grau : Fumo → Nat | .s1 => 1 | .s2 => 2 | .s3 => 3

inductive Gotas | d0 | d1 | d2
  deriving DecidableEq, Repr
def Gotas.grau : Gotas → Nat | .d0 => 0 | .d1 => 1 | .d2 => 2

/-- A reaction-to-fire class. `none` = index not stated. Used both for materials and for minimum requirements. -/
structure Reacao where
  classe : Euro
  fumo : Option Fumo := none
  gotas : Option Gotas := none
  deriving DecidableEq, Repr

/-- `tem` is at least as good as the index `min`; a requirement that states no index is always met. -/
def indiceOk {α : Type} (g : α → Nat) (tem min : Option α) : Bool :=
  match tem, min with
  | _, none => true
  | some a, some b => decide (g a ≤ g b)
  | none, some _ => false

/-- Material `m` guarantees at least the class `min`. -/
def garante (m min : Reacao) : Bool :=
  decide (m.classe.grau ≤ min.classe.grau) &&
    (m.classe == .A1 || (indiceOk Fumo.grau m.fumo min.fumo && indiceOk Gotas.grau m.gotas min.gotas))

/-- Standard fire resistance of a building element: criteria met and for how many minutes. -/
structure Resistencia where
  estanquidade : Bool
  isolamento : Bool
  minutos : Nat
  deriving DecidableEq, Repr

/-- Class `E n` or better. -/
def Resistencia.atingeE (x : Resistencia) (n : Nat) : Bool := x.estanquidade && decide (n ≤ x.minutos)

/-- Class `EI n` or `REI n` or better. Load-bearing (R) is not needed, since both classes are accepted. -/
def Resistencia.atingeEI (x : Resistencia) (n : Nat) : Bool :=
  x.estanquidade && x.isolamento && decide (n ≤ x.minutos)

/-- The element closing an opening (window, door, shutter). -/
structure Vedacao where
  resistencia : Resistencia
  fixo : Bool
  fechoAutomatico : Bool
  deriving DecidableEq, Repr

/-- Risk categories 1.ª to 4.ª. -/
inductive Categoria | primeira | segunda | terceira | quarta
  deriving DecidableEq, Repr

/-! ## Art. 291 and 297: linings in utilizações-tipo X and XI -/

/-- What a lining covers. Walls and ceilings include false ceilings. -/
inductive Superficie | paredeOuTeto | pavimento
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 291 (vigor 2020-08-01). Minimum class in spaces of utilização-tipo X:
walls and ceilings A2-s1,d0, but B-s1,d0 in locais de risco A; floors C(fl)-s2 everywhere. -/
def minimoUTX (localDeRiscoA : Bool) : Superficie → Reacao
  | .paredeOuTeto => if localDeRiscoA then ⟨.B, some .s1, some .d0⟩ else ⟨.A2, some .s1, some .d0⟩
  | .pavimento => ⟨.C, some .s2, none⟩

/-- Source: Portaria 1532/2008 [anexo] art. 297 (vigor 2020-08-01). Minimum class in spaces of utilização-tipo XI:
walls and ceilings A2 (no smoke or droplet index stated); floors C(fl)-s2. -/
def minimoUTXI : Superficie → Reacao
  | .paredeOuTeto => ⟨.A2, none, none⟩
  | .pavimento => ⟨.C, some .s2, none⟩

/-- Source: Portaria 1532/2008 [anexo] art. 291 (vigor 2020-08-01). Compliance: the article's own minimum and every
other (stricter) requirement of the regulation, `outras`, must be met. -/
def revestimentoUTXOk (localDeRiscoA : Bool) (s : Superficie) (outras : List Reacao) (m : Reacao) : Bool :=
  garante m (minimoUTX localDeRiscoA s) && outras.all (garante m)

/-- Source: Portaria 1532/2008 [anexo] art. 297 (vigor 2020-08-01). Compliance: the article's own minimum and every
other (stricter) requirement of the regulation, `outras`, must be met. -/
def revestimentoUTXIOk (s : Superficie) (outras : List Reacao) (m : Reacao) : Bool :=
  garante m (minimoUTXI s) && outras.all (garante m)

/-- Outside locais de risco A, whatever art. 291 accepts for museums art. 297 also accepts for libraries/archives. -/
theorem utx_implica_utxi (s : Superficie) (outras : List Reacao) (m : Reacao)
    (h : revestimentoUTXOk false s outras m = true) : revestimentoUTXIOk s outras m = true := by
  obtain ⟨c, f, g⟩ := m
  simp only [revestimentoUTXOk, revestimentoUTXIOk, Bool.and_eq_true] at h ⊢
  refine ⟨?_, h.2⟩
  have h1 := h.1
  cases s
  · cases c <;> revert h1 <;>
      simp [garante, minimoUTX, minimoUTXI, indiceOk, Euro.grau]
  · exact h1

/-- In locais de risco A neither article is stricter than the other: art. 291 accepts a B-s1,d0 wall lining that
art. 297 refuses, and art. 297 on its own accepts an A2-s3,d2 lining that art. 291 refuses. -/
theorem utx_utxi_incomparaveis_em_risco_A :
    (revestimentoUTXOk true .paredeOuTeto [] ⟨.B, some .s1, some .d0⟩ = true ∧
      revestimentoUTXIOk .paredeOuTeto [] ⟨.B, some .s1, some .d0⟩ = false) ∧
    (revestimentoUTXIOk .paredeOuTeto [] ⟨.A2, some .s3, some .d2⟩ = true ∧
      revestimentoUTXOk true .paredeOuTeto [] ⟨.A2, some .s3, some .d2⟩ = false) := by decide

/-! ## Art. 292: lower occupancy fixed by the RS -/

/-- A value proposed by the responsável de segurança for one space of utilização-tipo X. The three `Bool`s are the
judgments the article leaves open. -/
structure DecisaoRS where
  valor : Nat
  situacaoEspecial : Bool
  motivosEspecificosDeExploracao : Bool
  manifestamenteInferior : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 292 (vigor 2020-08-01). The RS may fix another maximum only in special
situations, for reasons specific to the operation, and where occupancy is to be manifestly below the art. 51 value. -/
def podeFixar (efetivoArt51 : Nat) (d : DecisaoRS) : Bool :=
  d.situacaoEspecial && d.motivosEspecificosDeExploracao && d.manifestamenteInferior &&
    decide (d.valor < efetivoArt51)

/-- Source: Portaria 1532/2008 [anexo] art. 292 (vigor 2020-08-01). Maximum occupancy of the space: the value
validly fixed by the RS, otherwise the art. 51 value. -/
def lotacaoMaxima (efetivoArt51 : Nat) : Option DecisaoRS → Nat
  | some d => if podeFixar efetivoArt51 d then d.valor else efetivoArt51
  | none => efetivoArt51

/-- Source: Portaria 1532/2008 [anexo] art. 292 (vigor 2020-08-01). "A respeitar permanentemente": the number of
people present may exceed the fixed maximum at no moment `t`. -/
def lotacaoRespeitada (efetivoArt51 : Nat) (d : DecisaoRS) (presentes : Nat → Nat) : Prop :=
  ∀ t, presentes t ≤ lotacaoMaxima efetivoArt51 (some d)

/-- The article can only lower the maximum, never raise it. -/
theorem lotacaoMaxima_le (e : Nat) (d : Option DecisaoRS) : lotacaoMaxima e d ≤ e := by
  cases d with
  | none => exact Nat.le_refl _
  | some d =>
    simp only [lotacaoMaxima]
    split
    · rename_i h
      simp [podeFixar] at h
      omega
    · exact Nat.le_refl _

/-! ## Art. 300: spread of fire through the outside -/

/-- Two readings of n.º 1: the EI 60 wall is always due, or only when another building is too close. -/
inductive LeituraParede | sempre | soEmConfronto
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 300 n.º 3 (vigor 2020-08-01). Increase of the distance limits for
production or storage equipment in the open air: 4 m. -/
def acrescimo (equipamentoArLivre : Bool) : Nat := if equipamentoArLivre then 400 else 0

/-- Source: Portaria 1532/2008 [anexo] art. 300 n.º 1 and 3 (vigor 2020-08-01). The other building stands closer
than the quadro XLIX distance `dQuadro` (increased by 4 m for outdoor equipment). -/
def abaixoDoLimite (dQuadro dist : Nat) (arLivre : Bool) : Bool :=
  decide (dist < dQuadro + acrescimo arLivre)

/-- Source: Portaria 1532/2008 [anexo] art. 300 n.º 2 and 3 (vigor 2020-08-01). 2.ª, 3.ª or 4.ª category and the
distance is below half of the quadro XLIX value (that half increased by 4 m for outdoor equipment). -/
def abaixoDeMetade (cat : Categoria) (dQuadro dist : Nat) (arLivre : Bool) : Bool :=
  cat != .primeira && decide (2 * dist < dQuadro + 2 * acrescimo arLivre)

/-- Source: Portaria 1532/2008 [anexo] art. 300 n.º 1 and 2 (vigor 2020-08-01). Minutes of EI/REI required of the
exterior wall (`none` = no requirement here). `dist = none` means that no other building faces it. -/
def minutosParede (l : LeituraParede) (cat : Categoria) (dQuadro : Nat) (dist : Option Nat) (arLivre : Bool) :
    Option Nat :=
  let base := match l with | .sempre => some 60 | .soEmConfronto => none
  match dist with
  | none => base
  | some x =>
    if abaixoDeMetade cat dQuadro x arLivre then some 90
    else if abaixoDoLimite dQuadro x arLivre then some 60
    else base

/-- Source: Portaria 1532/2008 [anexo] art. 300 n.º 1 and 2 (vigor 2020-08-01). Minutes of E required of whatever
closes the openings in that wall (`none` = no requirement here). -/
def minutosVao (cat : Categoria) (dQuadro : Nat) (dist : Option Nat) (arLivre : Bool) : Option Nat :=
  match dist with
  | none => none
  | some x =>
    if abaixoDeMetade cat dQuadro x arLivre then some 45
    else if abaixoDoLimite dQuadro x arLivre then some 30
    else none

/-- Source: Portaria 1532/2008 [anexo] art. 300 n.º 1 and 2 (vigor 2020-08-01). The wall reaches the EI/REI minutes
due, and each opening is closed by a fixed E element or a self-closing E…C element of the minutes due. -/
def paredeExteriorOk (l : LeituraParede) (cat : Categoria) (dQuadro : Nat) (dist : Option Nat) (arLivre : Bool)
    (parede : Resistencia) (vaos : List Vedacao) : Bool :=
  (match minutosParede l cat dQuadro dist arLivre with
    | none => true
    | some n => parede.atingeEI n) &&
  (match minutosVao cat dQuadro dist arLivre with
    | none => true
    | some n => vaos.all fun v => v.resistencia.atingeE n && (v.fixo || v.fechoAutomatico))

/-- Being under half the distance (n.º 2) always implies being under the distance (n.º 1), also after the 4 m
increase of n.º 3, so the stricter level is never reached without the first. -/
theorem metade_implica_limite (cat : Categoria) (dQ x : Nat) (ar : Bool)
    (h : abaixoDeMetade cat dQ x ar = true) : abaixoDoLimite dQ x ar = true := by
  simp [abaixoDeMetade, abaixoDoLimite] at *
  omega

/-- Moving the other building closer never relaxes the wall requirement, under either reading. -/
theorem minutosParede_antitona (l : LeituraParede) (cat : Categoria) (dQ x y : Nat) (ar : Bool) (h : x ≤ y) :
    (minutosParede l cat dQ (some y) ar).getD 0 ≤ (minutosParede l cat dQ (some x) ar).getD 0 := by
  cases l <;> cases cat <;>
    simp only [minutosParede, abaixoDeMetade, abaixoDoLimite, Bool.and_eq_true, decide_eq_true_eq, bne_iff_ne,
      ne_eq, not_true_eq_false, false_and, if_false, reduceCtorEq, not_false_eq_true, true_and] <;>
    (repeat' split) <;> simp <;> omega

/-- In the 1.ª category the EI 90 / E 45 level is unreachable, however close the other building is. -/
theorem primeira_categoria_nunca_agrava (l : LeituraParede) (dQ : Nat) (d : Option Nat) (ar : Bool) :
    minutosParede l .primeira dQ d ar ≠ some 90 ∧ minutosVao .primeira dQ d ar ≠ some 45 := by
  cases d <;> cases l <;> simp [minutosParede, minutosVao, abaixoDeMetade] <;> (repeat' split) <;> simp

/-- The two readings of n.º 1 differ exactly when no other building stands within the limit. -/
theorem leituras_parede_diferem_iff (cat : Categoria) (dQ : Nat) (d : Option Nat) (ar : Bool) :
    minutosParede .sempre cat dQ d ar ≠ minutosParede .soEmConfronto cat dQ d ar ↔
      ∀ x, d = some x → abaixoDoLimite dQ x ar = false := by
  cases d with
  | none => simp [minutosParede]
  | some x =>
    have := metade_implica_limite cat dQ x ar
    cases h1 : abaixoDeMetade cat dQ x ar <;> cases h2 : abaixoDoLimite dQ x ar <;> simp_all [minutosParede]

/-- A covering material on the roof below, with the distance from the wall at which it begins. -/
structure RevestimentoCobertura where
  distancia : Nat
  classe : Reacao
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 300 n.º 4 (vigor 2020-08-01). Openings in an exterior wall above a roof
of utilização-tipo XII (of another building, or another body of the same one) are allowed only if the roof covering
is class A1 throughout an 8 m strip measured from the wall. -/
def vaoSobranceiroPermitido (coberturaUTXII : Bool) (revestimentos : List RevestimentoCobertura) : Bool :=
  !coberturaUTXII || revestimentos.all fun r => decide (800 ≤ r.distancia) || r.classe.classe == .A1

/-- Source: Portaria 1532/2008 [anexo] art. 300 n.º 5 (vigor 2020-08-01). A glazed element of that roof lying in the
8 m strip must be fixed, at least E 60, and at least 4 m from the façade above; beyond the strip n.º 5 is silent. -/
def envidracadoOk (distanciaFachada : Nat) (v : Vedacao) : Bool :=
  decide (800 < distanciaFachada) ||
    (v.fixo && v.resistencia.atingeE 60 && decide (400 ≤ distanciaFachada))

/-! ## Art. 303: workshops, combustible liquids, compressed gas -/

/-- Where a painting or varnishing zone is set up. -/
inductive Implantacao
  | espacoFechado
  /-- Interior space that cannot be isolated as alínea a) requires. -/
  | interiorNaoIsolavel
  /-- Neither case: n.º 1 a) and b) do not address it. -/
  | outra
  deriving DecidableEq, Repr

structure ZonaPintura where
  implantacao : Implantacao
  portasParaExterior : Nat
  abremParaExterior : Bool
  tantoQuantoPossivelAfastadas : Bool
  emLaboracao : Bool
  /-- Doors free of latches, bolts or any other locking device. -/
  portasLibertas : Bool
  /-- Screens or curtains around the zone. -/
  envolvente : Resistencia
  cortinaDeAguaRegulamentar : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 303 n.º 1 (vigor 1900-01-01). Painting and varnishing zones in workshops.
a) closed space: two doors to the outside, opening outwards, as far apart as possible, and unlocked while the workshop
is operating; b) interior space not isolable that way: EI 60 screens swept by a water curtain. -/
def zonaPinturaOk (z : ZonaPintura) : Bool :=
  match z.implantacao with
  | .espacoFechado =>
    decide (2 ≤ z.portasParaExterior) && z.abremParaExterior && z.tantoQuantoPossivelAfastadas &&
      (!z.emLaboracao || z.portasLibertas)
  | .interiorNaoIsolavel => z.envolvente.atingeEI 60 && z.cortinaDeAguaRegulamentar
  | .outra => true

/-- A place where combustible liquids are stored or handled. -/
structure LocalLiquidos where
  /-- Reaction class of the retention basin, `none` if there is no basin. -/
  baciaRetencao : Option Reacao
  esgotosProprios : Bool
  facilRemocaoDerrames : Bool
  parteDeEdificio : Bool
  paredes : Resistencia
  pavimentos : Resistencia
  portas : List Vedacao
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 303 n.º 4 (vigor 1900-01-01). a) retention basin of class A1 materials;
b) its own drainage allowing easy removal of spills; c) separation from the rest of the building it is part of by
walls and floors EI/REI 120 and doors EI 60 C, or better. -/
def caracteristicasN4 (l : LocalLiquidos) : Bool :=
  (match l.baciaRetencao with | some m => m.classe == .A1 | none => false) &&
  (l.esgotosProprios && l.facilRemocaoDerrames) &&
  (!l.parteDeEdificio ||
    (l.paredes.atingeEI 120 && l.pavimentos.atingeEI 120 &&
      l.portas.all fun p => p.resistencia.atingeEI 60 && p.fechoAutomatico))

/-- Storage of a combustible liquid. -/
structure Armazenagem where
  /-- Flash point, tenths of ºC. -/
  pontoInflamacao : Int
  /-- Total capacity of the containers, ml. -/
  capacidade : Nat
  recipientesPropriosFechados : Bool
  localDeTrabalho : Bool
  edificioAfastado : Bool
  depositoEnterrado : Bool
  sitio : LocalLiquidos
  deriving DecidableEq, Repr

/-- Outcome of n.º 5. `semRegra`: no alínea covers the case. -/
inductive Resultado | conforme | desconforme | semRegra
  deriving DecidableEq, Repr

def Resultado.deBool (b : Bool) : Resultado := if b then .conforme else .desconforme

/-- Source: Portaria 1532/2008 [anexo] art. 303 n.º 5 (vigor 1900-01-01). Liquids with flash point below 21 ºC.
a) total capacity < 20 l: may be kept in the workplace, in proper closed containers; b) > 20 l and < 200 l: only in a
place with the n.º 4 characteristics, in proper closed containers; c) > 200 l: only in a detached building or a buried
tank. The inequalities are the statute's. -/
def n5 (a : Armazenagem) : Resultado :=
  if a.pontoInflamacao < 210 then
    if a.capacidade < 20000 then
      .deBool (!a.localDeTrabalho || a.recipientesPropriosFechados)
    else if 20000 < a.capacidade ∧ a.capacidade < 200000 then
      .deBool (caracteristicasN4 a.sitio && a.recipientesPropriosFechados)
    else if 200000 < a.capacidade then
      .deBool (a.edificioAfastado || a.depositoEnterrado)
    else .semRegra
  else .semRegra

/-- Source: Portaria 1532/2008 [anexo] art. 303 n.º 4 and 5 (vigor 1900-01-01). Both paragraphs together: n.º 5
applies "sem prejuízo do disposto no número anterior", so the n.º 4 characteristics are always due as well. -/
def armazenagemOk (a : Armazenagem) : Bool := caracteristicasN4 a.sitio && n5 a != .desconforme

/-- Finding. What art. 303 n.º 5 does not mention: for a liquid with flash point below 21 ºC, no
alínea applies exactly when the total capacity is 20 l or 200 l ("inferior a 20 l", "superior a 20
l e inferior a 200 l", "superior a 200 l"). N.º 4 still applies there. -/
theorem n5_omisso_iff (a : Armazenagem) (h : a.pontoInflamacao < 210) :
    n5 a = .semRegra ↔ a.capacidade = 20000 ∨ a.capacidade = 200000 := by
  have hb : ∀ b, Resultado.deBool b ≠ .semRegra := by intro b; cases b <;> decide
  simp only [n5, h, if_true]
  split
  · simp [hb]; omega
  · split
    · simp [hb]; omega
    · split
      · simp [hb]; omega
      · simp; omega

/-- With n.º 4 applied literally to every place of storage, the workplace tolerance of n.º 5 a) changes nothing: in
the workplace, in proper closed containers, 19 l and 199 l are lawful in exactly the same places. -/
theorem tolerancia_a_sem_efeito (a : Armazenagem) (c₁ c₂ : Nat) (hf : a.pontoInflamacao < 210)
    (hr : a.recipientesPropriosFechados = true) (h₁ : c₁ < 20000) (h₂ : 20000 < c₂) (h₂' : c₂ < 200000) :
    armazenagemOk { a with capacidade := c₁ } = armazenagemOk { a with capacidade := c₂ } := by
  have hn : ¬ c₂ < 20000 := by omega
  cases hc : caracteristicasN4 a.sitio <;> simp [armazenagemOk, n5, hf, hr, h₁, h₂, h₂', hn, hc, Resultado.deBool]

/-- An enclosure for compressed-gas containers (bottles, cartridges), full or empty. `coberturaLigeira = none` in the
open-air cases means no roof. -/
inductive RecintoGas
  | edificioExclusivo (paredes : Resistencia) (coberturaLigeira : Bool)
  | arLivreVedacaoDescontinua (coberturaLigeira : Option Bool)
  | arLivreVedacaoContinua (ventilacaoRegulamentar : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 303 n.º 6 (vigor 1900-01-01). Compressed-gas containers may be stored only
in restricted-access enclosures that are: a) an exclusive-use building with EI/REI 120 walls and a light roof; b) in
the open, with a discontinuous fence and at most a light roof; c) in the open, with a continuous fence or wall, if the
ventilation conditions are met. No fire resistance is asked of the light roof or of the fence. -/
def gasOk (acessoRestrito : Bool) (r : RecintoGas) : Bool :=
  acessoRestrito &&
    match r with
    | .edificioExclusivo p cob => p.atingeEI 120 && cob
    | .arLivreVedacaoDescontinua cob => cob.getD true
    | .arLivreVedacaoContinua v => v
    | .outro => false

/-- The reservation that opens n.º 2: as printed (alínea a) of n.º 6), or as if it pointed to alínea a) of n.º 5. -/
inductive LeituraRessalva | impressaN6a | comoN5a
  deriving DecidableEq, Repr

/-- Paint or varnish kept in a painting zone. `gas` is given only if it is in compressed-gas containers: whether
access is restricted, and the enclosure. -/
structure TintaNaZona where
  armazenagem : Armazenagem
  quantidade : Nat
  gas : Option (Bool × RecintoGas)
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 303 n.º 2 (vigor 1900-01-01). The reserved case of n.º 2: storage that
satisfies the alínea referred to. -/
def ressalva : LeituraRessalva → TintaNaZona → Bool
  | .impressaN6a, t =>
    match t.gas with
    | some (acesso, .edificioExclusivo p c) => gasOk acesso (.edificioExclusivo p c)
    | _ => false
  | .comoN5a, t =>
    decide (t.armazenagem.pontoInflamacao < 210) && decide (t.armazenagem.capacidade < 20000) &&
      t.armazenagem.localDeTrabalho && t.armazenagem.recipientesPropriosFechados

/-- Source: Portaria 1532/2008 [anexo] art. 303 n.º 2 (vigor 1900-01-01). Paint or varnish may be stored in the
painting zone only up to the quantity needed for one working day, save for the reserved case. -/
def tintaNaZonaPermitida (l : LeituraRessalva) (umDiaDeLaboracao : Nat) (t : TintaNaZona) : Bool :=
  decide (t.quantidade ≤ umDiaDeLaboracao) || ressalva l t

/-- Source: Portaria 1532/2008 [anexo] art. 303 n.º 3 (vigor 1900-01-01). Paint or varnish beyond one working day's
needs must be stored in a fire compartment that satisfies the conditions referred to in n.º 5. -/
def tintaExcedenteOk (umDiaDeLaboracao quantidade : Nat) (compartimentoCortaFogo : Bool) (a : Armazenagem) : Bool :=
  decide (quantidade ≤ umDiaDeLaboracao) || (compartimentoCortaFogo && n5 a != .desconforme)

/-- The reservation as printed never matters for paint that is not in compressed-gas containers. -/
theorem ressalva_literal_vazia (dia : Nat) (t : TintaNaZona) (h : t.gas = none) :
    tintaNaZonaPermitida .impressaN6a dia t = decide (t.quantidade ≤ dia) := by
  simp [tintaNaZonaPermitida, ressalva, h]

/-- If the reservation pointed to n.º 5 a) instead, the result would change for every non-pressurised paint with flash
point below 21 ºC kept in the workplace in proper closed containers of less than 20 l in all, above a day's needs. -/
theorem ressalva_leituras_diferem (dia : Nat) (t : TintaNaZona) (hg : t.gas = none) (hq : dia < t.quantidade)
    (hf : t.armazenagem.pontoInflamacao < 210) (hc : t.armazenagem.capacidade < 20000)
    (hl : t.armazenagem.localDeTrabalho = true) (hr : t.armazenagem.recipientesPropriosFechados = true) :
    tintaNaZonaPermitida .impressaN6a dia t = false ∧ tintaNaZonaPermitida .comoN5a dia t = true := by
  simp [tintaNaZonaPermitida, ressalva, hg, hf, hc, hl, hr]
  omega

/-! ## Art. 306: smoke control -/

/-- Source: Portaria 1532/2008 [anexo] art. 306 (vigor 2020-08-01). Spaces of utilização-tipo XII of the 2.ª risk
category or higher, used for storage, with more than 800 m2, must have a smoke-control system. Where the space lies in
the building is irrelevant, so it is not an input. Other articles may require smoke control independently. -/
def exigeControloDeFumo (cat : Categoria) (armazenagem : Bool) (area : Nat) : Bool :=
  cat != .primeira && armazenagem && decide (80000 < area)

/-! ## Art. 307: extinguishers where combustible liquids are stored -/

/-- The five alíneas of art. 307 n.º 1. -/
inductive Escalao | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Whether "entre x e y" includes its end points. -/
inductive LeituraEntre | inclusiva | exclusiva
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 307 n.º 1 (vigor 1900-01-01). Which volumes (ml) each alínea covers as
worded: "inferior a 50 l", "entre 50 l e 100 l", "entre 100 l e 200 l", "entre 200 e 750 l", litres beyond 750. -/
def cobre (l : LeituraEntre) (x : Escalao) (v : Nat) : Bool :=
  let entre (lo hi : Nat) : Bool := match l with
    | .inclusiva => decide (lo ≤ v ∧ v ≤ hi)
    | .exclusiva => decide (lo < v ∧ v < hi)
  match x with
  | .a => decide (v < 50000)
  | .b => entre 50000 100000
  | .c => entre 100000 200000
  | .d => entre 200000 750000
  | .e => decide (750000 < v)

/-- The tier of a volume in the reading where each tier starts at its lower end (see the finding).
At 100 l and 200 l, where the tiers overlap if both ends are included, this is the higher tier. -/
def escalao (v : Nat) : Escalao :=
  if v < 50000 then .a else if v < 100000 then .b else if v < 200000 then .c else if v ≤ 750000 then .d else .e

/-- Source: Portaria 1532/2008 [anexo] art. 307 n.º 1 (vigor 1900-01-01). Minimum B/C rating of each tier: 113, 144,
233, 233. Alínea e) adds only mobile extinguishers, so the 233 of alínea d) remains. -/
def eficaciaBC : Escalao → Nat
  | .a => 113 | .b => 144 | .c => 233 | .d => 233 | .e => 233

/-- Source: Portaria 1532/2008 [anexo] art. 307 n.º 1 d) and e) (vigor 1900-01-01). Number of mobile extinguishers:
one from alínea d), plus one for each additional 1 000 l, or fraction, beyond 750 l. -/
def moveis (v : Nat) : Escalao → Nat
  | .a | .b | .c => 0
  | .d => 1
  | .e => 1 + (v - 750000 + 999999) / 1000000

/-- Source: Portaria 1532/2008 [anexo] art. 307 n.º 1 d) and e) (vigor 1900-01-01). What counts as a mobile
extinguisher: 50 kg of BC or ABC powder, or another agent of equivalent effectiveness. -/
def movelValido (poBCouABC : Bool) (kg : Nat) (outroAgenteEquivalente : Bool) : Bool :=
  (poBCouABC && decide (50 ≤ kg)) || outroAgenteEquivalente

/-- The tier immediately below; alínea a) has none. -/
def Escalao.inferior : Escalao → Escalao
  | .a => .a | .b => .a | .c => .b | .d => .c | .e => .d

/-- Source: Portaria 1532/2008 [anexo] art. 307 n.º 2 (vigor 1900-01-01). Minimum B/C rating when `vMetal` of the `v`
ml are in sealed metal containers: if that is more than 50%, the rating of the tier immediately below suffices. -/
def eficaciaExigida (v vMetal : Nat) : Nat :=
  if v < 2 * vMetal then eficaciaBC (escalao v).inferior else eficaciaBC (escalao v)

/-- Source: Portaria 1532/2008 [anexo] art. 307 n.º 1 and 2 (vigor 1900-01-01). Provision of a fire compartment where
`v` ml of combustible liquid are stored: a rating of at least the minimum, and the mobile extinguishers due. -/
def dotacaoOk (v vMetal eficaciaInstalada moveisInstalados : Nat) : Bool :=
  decide (eficaciaExigida v vMetal ≤ eficaciaInstalada) && decide (moveis v (escalao v) ≤ moveisInstalados)

/-- Finding, with "entre" read inclusively: exactly 100 l falls in both b) and c) (144 B or 233 B),
and exactly 200 l in both c) and d) (no mobile extinguisher, or one). Meeting the higher of the two
satisfies both. -/
theorem escaloes_sobrepostos_se_inclusivo :
    (cobre .inclusiva .b 100000 = true ∧ cobre .inclusiva .c 100000 = true ∧ eficaciaBC .b ≠ eficaciaBC .c) ∧
    (cobre .inclusiva .c 200000 = true ∧ cobre .inclusiva .d 200000 = true ∧
      moveis 200000 .c ≠ moveis 200000 .d) := by decide

/-- Finding, with "entre" read exclusively: the volumes that no alínea covers are exactly 50, 100,
200 and 750 l. -/
theorem escaloes_com_lacuna_se_exclusivo (v : Nat) :
    (∀ x, cobre .exclusiva x v = false) ↔ v = 50000 ∨ v = 100000 ∨ v = 200000 ∨ v = 750000 := by
  constructor
  · intro h
    have ha := h .a; have hb := h .b; have hc := h .c; have hd := h .d; have he := h .e
    simp [cobre] at ha hb hc hd he
    omega
  · intro h x
    rcases h with h | h | h | h <;> subst h <;> cases x <;> decide

/-- `escalao` always picks a tier that covers the volume as worded (inclusive reading). -/
theorem escalao_cobre (v : Nat) : cobre .inclusiva (escalao v) v = true := by
  unfold escalao
  (repeat' split) <;> simp [cobre] <;> omega

/-- More liquid never means a weaker provision (without the metal-container relief). -/
theorem dotacao_monotona (v w : Nat) (h : v ≤ w) :
    eficaciaBC (escalao v) ≤ eficaciaBC (escalao w) ∧ moveis v (escalao v) ≤ moveis w (escalao w) := by
  unfold escalao
  constructor <;> (repeat' split) <;> simp [eficaciaBC, moveis] <;> omega

/-- The relief of n.º 2 lowers the required rating only from 50 l up to (but not including) 200 l. From 200 l on, the
tier below has the same 233 B/C rating, so sealed metal containers bring no reduction. -/
theorem reducao_util_iff (v vMetal : Nat) (h : v < 2 * vMetal) :
    eficaciaExigida v vMetal < eficaciaBC (escalao v) ↔ 50000 ≤ v ∧ v < 200000 := by
  simp only [eficaciaExigida, h, if_true, escalao]
  (repeat' split) <;> simp [eficaciaBC, Escalao.inferior] <;> omega

/-! ## Art. 308: fixed extinguishing systems -/

/-- What is applied in a painting/application zone. -/
inductive Produto | tintaOuVerniz | cola | solventeOrganico
  deriving DecidableEq, Repr

/-- Whether the 55 ºC flash-point condition qualifies every listed product or only the organic solvents. -/
inductive LeituraInflamacao | todosOsProdutos | soSolventes
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 308 n.º 1 (vigor 1900-01-01). Zones for painting or for applying
varnishes, glues or organic solvents with flash point below 55 ºC, in spaces of more than 30 m2, need an automatic
water extinguishing system. `pontoInflamacao` in tenths of ºC, `area` in dm². -/
def exigeExtincaoPorAgua (l : LeituraInflamacao) (p : Produto) (pontoInflamacao : Int) (area : Nat) : Bool :=
  decide (3000 < area) &&
    (decide (pontoInflamacao < 550) || (l == .soSolventes && p != .solventeOrganico))

/-- Source: Portaria 1532/2008 [anexo] art. 308 n.º 2 (vigor 1900-01-01). Places where more than 750 l of combustible
products are stored, or more than 50 l handled, need an automatic system with a suitable agent other than water
(total or local protection). Quantities in ml. -/
def exigeExtincaoOutroAgente (armazenado manuseado : Nat) : Bool :=
  decide (750000 < armazenado) || decide (50000 < manuseado)

/-- The two readings of n.º 1 differ exactly for paints, varnishes and glues with flash point of 55 ºC or more
applied in spaces of more than 30 m2. -/
theorem leituras_inflamacao_diferem_iff (p : Produto) (t : Int) (area : Nat) :
    exigeExtincaoPorAgua .todosOsProdutos p t area ≠ exigeExtincaoPorAgua .soSolventes p t area ↔
      3000 < area ∧ 550 ≤ t ∧ p ≠ .solventeOrganico := by
  cases p <;> by_cases h1 : 3000 < area <;> by_cases h2 : t < 550 <;> simp [exigeExtincaoPorAgua, h1, h2] <;> omega

/-- N.º 1 and n.º 2 are cumulative: a zone over 30 m2 where more than 50 l of a product with flash point below 55 ºC
are handled needs both a water system and a system with an agent other than water. -/
theorem dois_sistemas (l : LeituraInflamacao) (p : Produto) (t : Int) (area arm man : Nat)
    (ha : 3000 < area) (ht : t < 550) (hm : 50000 < man) :
    exigeExtincaoPorAgua l p t area = true ∧ exigeExtincaoOutroAgente arm man = true := by
  simp [exigeExtincaoPorAgua, exigeExtincaoOutroAgente, ha, ht, hm]

/-- Art. 307 n.º 1 e) and art. 308 n.º 2 share their threshold: stored liquid reaches the tier of additional mobile
extinguishers exactly when storage alone triggers the fixed system. -/
theorem escalao_e_iff_sistema_fixo (v : Nat) : escalao v = .e ↔ exigeExtincaoOutroAgente v 0 = true := by
  unfold escalao exigeExtincaoOutroAgente
  (repeat' split) <;> simp <;> omega

end Law.Acts.Portaria_1532_2008.P007
