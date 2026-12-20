import Law.Common
import Law.Estrada.Codigo

/-!
# Código da Estrada (Lei n.º 72/2013, anexo) — batch 002: special speed limits, priority, manoeuvres, stopping and parking

## Formalized
All 24 articles of the batch: 28 (special speed limits), 29 to 32 (giving way), 33 and 34 (vehicles that cannot pass
each other), 35 to 41 (overtaking), 43 and 44 (turning), 45 (U-turns), 46 and 47 (reversing), 48 to 50 (stopping and
parking), 50-A (motorhomes), 52 (stops of public transport).

## Modelling choices
* Money is in cents, speed in km/h, distances in **centimetres** (5 m = `500`), except the visible stretch of road,
  in metres. `Option Nat` for a distance: `none` means there is no such place nearby.
* A function `coimaNN` gives the coima frame of the conduct described by its input (`none`: no coima in that article).
  When two paragraphs have separate frames the result is a list. Frames are never added up or chosen between here.
* Judgments of fact ("com segurança", "o mais próximo possível", "embaraço", "lentamente") are `Bool` inputs.
* "Visibilidade reduzida" and "visibilidade insuficiente" are one notion, by the definition of artigo 19.º of the same
  code: the driver cannot see the whole width of the carriageway for at least 50 m (`visReduzida`).
* Signs and orders of agents prevail over all these rules (artigo 7.º); the model is the situation without them.
* Distances in 49 n.º 1 b) and n.º 2 a) are inputs already measured as artigo 51.º says.

## Readings
* 28 n.º 2: the text does not say what happens to a limit that was not signposted; `divulgado28` is the duty only.
* 30 is the "regra geral": a duty under 31 or 32 in either direction displaces it (`deveCeder`).
* 31 n.º 1 does not say to whom the driver gives way; it is read as owed to every other vehicle.
* 32 n.º 6, "salvo nos casos referidos nas alíneas a) e c)": the cases are those of the motor vehicle.
* 33 n.º 2 c): "qualquer veículo" is any vehicle that is not itself a "conjunto"; for d), a "conjunto" and a single
  vehicle are not "da mesma categoria". On d), when the "salvo" applies the descending driver reverses.
* 38 n.º 3 describes the position for overtaking on the left; it is not applied to overtaking on the right under 37.
* 40 n.º 3: "os condutores dos veículos referidos no n.º 1" takes over the kind of vehicle and the slow speed, not
  the place (outside localities, one lane each way).
* 45 n.º 1 b) and 47 n.º 1 b): "de visibilidade reduzida" qualifies every place listed (curves, roundabouts, crossroads,
  junctions); `mesmos_lugares_45_47` holds only on that reading.
* 40 n.º 1: "que transitem em marcha lenta" qualifies every vehicle listed. 50-A n.º 2: a motorhome that is not approved
  by the IMT is not allowed to stay overnight, and that is a breach of n.º 2.
* 49 n.º 1 c), vehicles on rails (a vehicle at the sign itself counts as behind it): whether the 5 m in front of the sign also apply is a parameter (`carris_leituras_iff`).
* 49 n.º 2 a): whether "de visibilidade reduzida" also qualifies junctions is a parameter (`junção50_leituras_iff`).
* 49 n.º 3: "impedindo a passagem de peões" qualifies both the crossings and the pavements.
* 50-A n.º 2: the exception for authorised places lifts the 48-hour limit, not the need for an approved vehicle.
  The 48 hours are read as time elapsed or as the sum of the hours of "pernoita" (`noites_leituras`): 2 or 5 nights.

## Findings
* **41 n.º 3 and paragraphs e) and f)** (`curva_sempre_proibida`, `curva_residual_livre`): depends
  on the reading. With two or more lanes in the same direction n.º 3 lifts e) («Nas curvas de
  visibilidade reduzida»), but not f) («Em todos os locais de visibilidade insuficiente»), and
  artigo 19.º gives both expressions the same meaning.
  - f) covers every such place, bends included: the bend stays prohibited by f), and the exemption
    of e) has no effect (`curva_sempre_proibida`);
  - f) is residual and covers only the places not named in a) to e): the exemption works
    (`curva_residual_livre`). No defect.
* **31 n.º 2 and 32 n.º 1, who gives way** (`coluna_e_passagem_nivel`): depends on the reading. A
  military column or police escort meets a vehicle leaving a level crossing: 31 n.º 2 binds «Todo o
  condutor», 32 n.º 1 binds «os condutores».
  - there is no precedence between the two rules: both drivers must give way;
  - 32 n.º 1 reserves only «o disposto no n.º 1 do artigo anterior», so, a contrario, it prevails
    over n.º 2 as the special rule for columns and escorts, and only the other driver gives way. No
    defect. (Artigo 65.º n.º 1, on emergency vehicles, does reserve 31 n.º 2.)
* **33 n.º 2 a), b) and c), who reverses** (`recuo_mutuo_iff`): depends on the reading. Equal
  distances, a light vehicle with a trailer against a heavy vehicle without one; or a goods lorry
  with a trailer against a bus.
  - the paragraphs apply together and a "conjunto" keeps the class of its tractor (111 n.º 3: «o
    conjunto de veículos é equiparado a veículo único»): a) or b) sends back the first vehicle and
    c) the second, so both must reverse;
  - c), «De qualquer veículo, perante um conjunto de veículos», is the special rule when one of the
    two is a "conjunto" and excludes a) and b): only the single vehicle reverses. No defect. Nor is
    there one if a) to d) are an order of precedence, which the text does not say.

## Remarks that are not claimed as defects
* 30: with a vehicle on each of the four arms everyone must give way and nobody may go first (`quatro_ramos`).
* 33: on a steep road the descending driver gives way (n.º 1 b)), but at equal distances and in the same category it is
  the ascending one who reverses (n.º 2 d)) (`quem_tem_prioridade_recua`); n.º 2 is the special rule for reversing.
* 29 n.º 3 and 33 n.º 3 have different frames for the same refusal to give way (`cedencia_duas_molduras`); the
  special rule of 33 would normally prevail.
* 48 n.º 3 has no coima in 48, but every breach of it is sanctioned by 49 n.º 2 (`art48_3_coberto_por_49_2`).
* 48 n.º 6 speaks of "áreas de paisagem protegida", 50-A n.º 1 of "áreas protegidas", which is wider (`zona50A_mais_ampla`).

## Left out
* Table of general speed limits of artigo 27.º n.º 1 (not in the DB): the special limit is an input.
* 48 n.º 10 and 50-A n.º 5: who notifies; 48 n.º 11 and 50-A n.º 6: accepted means of payment.
* Classification as grave or muito grave (artigos 145.º and 146.º) and accessory sanctions.
-/

namespace Law.Acts.Lei_72_2013.P002

open Law.Estrada.Codigo (Veh Loc band bandMinC bandMaxC)

/-! ## Shared -/

/-- A coima frame, in cents. -/
structure Coima where
  minC : Cents
  maxC : Cents
  deriving DecidableEq, Repr

def c30 : Coima := ⟨3000, 15000⟩
def c60 : Coima := ⟨6000, 30000⟩
def c120 : Coima := ⟨12000, 60000⟩
def c250 : Coima := ⟨25000, 125000⟩

/-- The frame `c` when the rule is broken. -/
def se (infracao : Bool) (c : Coima) : Option Coima := if infracao then some c else none

/-- Artigo 19.º of the code: visibility is "reduzida ou insuficiente" when the driver cannot see the carriageway, in
its whole width, for at least 50 m. `visivel` is that stretch in metres. -/
def visReduzida (visivel : Nat) : Bool := visivel < 50

/-- The place exists and is at less than `lim` cm. -/
def aMenosDe (lim : Nat) : Option Nat → Bool
  | some d => d < lim
  | none => false

/-! ## 28 — special speed limits -/

inductive Limite28
  /-- n.º 1 a). -/
  | minimo (kmh : Nat)
  /-- n.º 1 b): lower or higher than the general limit. -/
  | maximo (kmh : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 28 n.º 1 (vigor 1900-01-01). When a special limit may be set, for certain roads, stretches or periods: traffic intensity or road features advise it. -/
def podeFixar28 (intensidadeAconselha caracteristicasAconselham : Bool) : Bool :=
  intensidadeAconselha || caracteristicasAconselham

/-- Source: Lei 72/2013 [anexo] art. 28 n.º 2 (vigor 1900-01-01). Publicity duty: signposted or, only if temporary and signs are not possible, announced by media, panels or other adequate means. -/
def divulgado28 (sinalizado temporario sinalizacaoPossivel divulgadoPorOutroMeio : Bool) : Bool :=
  sinalizado || (temporario && !sinalizacaoPossivel && divulgadoPorOutroMeio)

/-- Source: Lei 72/2013 [anexo] art. 28 n.º 3 (vigor 1900-01-01). A motor vehicle may circulate if it has the speed limiter, where a regulation requires one. -/
def podeCircular28 (aMotor regulamentoExigeLimitador temLimitador : Bool) : Bool :=
  !(aMotor && regulamentoExigeLimitador) || temLimitador

/-- Speed that counts against a maximum: the instantaneous one or, if higher, the average over a controlled distance
(artigo 27.º n.º 4, applied by 28 n.º 5). -/
def velocidadeRelevante (instantanea : Nat) (media : Option Nat) : Nat := max instantanea (media.getD 0)

/-- Source: Lei 72/2013 [anexo] art. 28 n.ºs 5 e 6 (vigor 1900-01-01). Coima for breaking a special limit: a maximum uses the bands of the general limits, by excess, vehicle and place; below a minimum, 60 to 300 euros. -/
def coima28 (lim : Limite28) (veiculo : Veh) (loc : Loc) (instantanea : Nat) (media : Option Nat) : Option Coima :=
  match lim with
  | .minimo m => se (instantanea < m) c60
  | .maximo m =>
    let b := band veiculo loc (velocidadeRelevante instantanea media - m)
    se (b != 0) ⟨bandMinC b, bandMaxC b⟩

/-- A special maximum is broken exactly when the relevant speed is above it. -/
theorem coima28_maximo_iff (m : Nat) (veiculo : Veh) (loc : Loc) (v : Nat) (media : Option Nat) :
    (coima28 (.maximo m) veiculo loc v media).isSome ↔ m < velocidadeRelevante v media := by
  have h := Law.Estrada.Codigo.band_zero_iff veiculo loc (velocidadeRelevante v media - m)
  simp only [coima28, se]
  by_cases hb : band veiculo loc (velocidadeRelevante v media - m) = 0
  · have := h.mp hb
    simp [hb]; omega
  · have : velocidadeRelevante v media - m ≠ 0 := fun e => hb (h.mpr e)
    simp [hb]; omega

/-! ## 29 — general duty when giving way -/

/-- Conduct of a driver when meeting another vehicle. -/
structure Conduta29 where
  deveCeder : Bool
  abrandou : Bool
  pararNecessario : Bool
  parou : Bool
  /-- The two vehicles have to pass each other ("cruzamento de veículos"). -/
  cruzamentoDeVeiculos : Bool
  recuou : Bool
  /-- The other vehicle had to change speed or direction. -/
  outroAlterouMarcha : Bool
  temPrioridade : Bool
  observouCautelas : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 29 n.º 1 (vigor 1900-01-01). The driver who must give way slows down, stops if necessary or, when vehicles pass each other, reverses, so that the other passes without changing speed or direction. -/
def cumpre29_1 (c : Conduta29) : Bool :=
  !c.deveCeder ||
    (((c.abrandou && (!c.pararNecessario || c.parou)) || (c.cruzamentoDeVeiculos && c.recuou)) && !c.outroAlterouMarcha)

/-- Source: Lei 72/2013 [anexo] art. 29 n.º 2 e 3 (vigor 1900-01-01). The driver with priority still takes the necessary care; breach of n.º 1 or n.º 2 costs 120 to 600 euros. -/
def coima29 (c : Conduta29) : Option Coima :=
  se (!cumpre29_1 c || (c.temPrioridade && !c.observouCautelas)) c120

/-! ## 30 to 32 — who gives way -/

/-- The cases of 31 n.º 1. -/
inductive Situacao31
  /-- a) leaving a car park, a filling station, a building or a private road. -/
  | saiDeParqueOuPredio
  /-- b) entering a motorway or a road reserved for cars and motorcycles by its slip road. -/
  | entraAutoestrada
  /-- c) entering a roundabout. -/
  | entraRotunda
  deriving DecidableEq, Repr

structure Veiculo where
  aMotor : Bool
  /-- Animal-drawn vehicle, or animals. -/
  animal : Bool
  sobreCarris : Bool
  /-- Military or militarised column, or police escort. -/
  colunaOuEscolta : Bool
  /-- Bicycle crossing the carriageway on a marked crossing. -/
  velocipedeNaPassagem : Bool
  saiPassagemNivel : Bool
  situacao31 : Option Situacao31
  deriving DecidableEq, Repr

/-- Where the other vehicle comes from. -/
inductive Direita | outroPelaDireita | euPelaDireitaDoOutro | nenhum deriving DecidableEq, Repr

def Direita.troca : Direita → Direita
  | .outroPelaDireita => .euPelaDireitaDoOutro
  | .euPelaDireitaDoOutro => .outroPelaDireita
  | .nenhum => .nenhum

/-- Source: Lei 72/2013 [anexo] art. 30 n.º 1 (vigor 1900-01-01). At crossroads and junctions the driver gives way to vehicles coming from the right. -/
def dever30 (intersecao : Bool) (d : Direita) : Bool := intersecao && d == .outroPelaDireita

/-- Source: Lei 72/2013 [anexo] art. 30 n.º 2 (vigor 1900-01-01). Coima for not giving way to the right. -/
def coima30 (intersecao : Bool) (d : Direita) (cedeu : Bool) : Option Coima := se (dever30 intersecao d && !cedeu) c120

/-- Source: Lei 72/2013 [anexo] art. 31 n.º 1 (vigor 1900-01-01). Drivers who always give way. -/
def dever31_1 (eu : Veiculo) : Bool := eu.situacao31.isSome

/-- Source: Lei 72/2013 [anexo] art. 31 n.º 2 (vigor 1900-01-01). Every driver gives way to vehicles leaving a level crossing. -/
def dever31_2 (outro : Veiculo) : Bool := outro.saiPassagemNivel

/-- Source: Lei 72/2013 [anexo] art. 31 n.ºs 3 e 4 (vigor 1900-01-01). Frames for a driver who did not give way: n.º 1, 120 to 600 euros, or 250 to 1250 in case b); n.º 2, 250 to 1250. One entry per paragraph broken. -/
def coimas31 (eu outro : Veiculo) (cedeu : Bool) : List Coima :=
  if cedeu then [] else
    (match eu.situacao31 with
      | none => []
      | some .entraAutoestrada => [c250]
      | some _ => [c120]) ++ (if dever31_2 outro then [c250] else [])

/-- Source: Lei 72/2013 [anexo] art. 32 n.º 1 (vigor 1900-01-01). Drivers give way to columns and escorts, unless the column itself is in a case of 31 n.º 1 ("sem prejuízo"). -/
def dever32_1 (outro : Veiculo) : Bool := outro.colunaOuEscolta && !dever31_1 outro

/-- Source: Lei 72/2013 [anexo] art. 32 n.º 2 (vigor 1900-01-01). At crossroads and junctions drivers give way to vehicles on rails. -/
def dever32_2 (intersecao : Bool) (outro : Veiculo) : Bool := intersecao && outro.sobreCarris

/-- Source: Lei 72/2013 [anexo] art. 32 n.º 3 (vigor 1900-01-01). Drivers give way to bicycles crossing on marked crossings. -/
def dever32_3 (outro : Veiculo) : Bool := outro.velocipedeNaPassagem

/-- Source: Lei 72/2013 [anexo] art. 32 n.º 6 (vigor 1900-01-01). Animal-drawn vehicles and animals give way to motor vehicles, except those leaving a park or property or entering a roundabout (31 n.º 1 a) and c)). -/
def dever32_6 (eu outro : Veiculo) : Bool :=
  eu.animal && outro.aMotor &&
    !(outro.situacao31 == some .saiDeParqueOuPredio || outro.situacao31 == some .entraRotunda)

def dever32 (intersecao : Bool) (eu outro : Veiculo) : Bool :=
  dever32_1 outro || dever32_2 intersecao outro || dever32_3 outro || dever32_6 eu outro

/-- Source: Lei 72/2013 [anexo] art. 32 n.ºs 4, 5 e 7 (vigor 1900-01-01). 120 to 600 euros for not giving way, for a column, escort or rail driver without the precautions of n.º 4, and for a cyclist who crosses without first checking that it is safe given distance and speed of the vehicles (n.º 5). -/
def coima32 (intersecao : Bool) (eu outro : Veiculo) (cedeu tomouPrecaucoes verificouSemPerigo : Bool) : Option Coima :=
  se ((dever32 intersecao eu outro && !cedeu) ||
      ((eu.colunaOuEscolta || eu.sobreCarris) && !tomouPrecaucoes) ||
      (eu.velocipedeNaPassagem && !verificouSemPerigo)) c120

/-- Duty under the special rules 31 and 32. -/
def deverEspecial (intersecao : Bool) (eu outro : Veiculo) : Bool :=
  dever31_1 eu || dever31_2 outro || dever32 intersecao eu outro

/-- Does `eu` have to give way to `outro`? The general rule of the right only acts when no special rule does. -/
def deveCeder (intersecao : Bool) (d : Direita) (eu outro : Veiculo) : Bool :=
  deverEspecial intersecao eu outro || (!deverEspecial intersecao outro eu && dever30 intersecao d)

/-- The rule of the right alone never obliges both of two drivers. -/
theorem regra_geral_nunca_mutua (i : Bool) (d : Direita) (a b : Veiculo)
    (ha : deverEspecial i a b = false) (hb : deverEspecial i b a = false) :
    ¬ (deveCeder i d a b = true ∧ deveCeder i d.troca b a = true) := by
  cases d <;> simp [deveCeder, ha, hb, dever30, Direita.troca]

/-- **Finding** that depends on the reading. With no precedence between 31 n.º 2 and 32 n.º 1, a
column or escort (not itself in a case of 31 n.º 1) and a vehicle leaving a level crossing must each
give way to the other, wherever they meet. No defect if 32 n.º 1, which reserves only 31 n.º 1,
prevails over 31 n.º 2. -/
theorem coluna_e_passagem_nivel (i : Bool) (d d' : Direita) (coluna v : Veiculo)
    (hc : coluna.colunaOuEscolta = true) (h31 : coluna.situacao31 = none) (hv : v.saiPassagemNivel = true) :
    deveCeder i d coluna v = true ∧ deveCeder i d' v coluna = true := by
  simp [deveCeder, deverEspecial, dever31_1, dever31_2, dever32, dever32_1, hc, h31, hv]

/-- Crossroads with arms numbered so that arm `i + 1` (mod 4) is to the right of arm `i`: the driver on arm `i` may go
first when nobody comes from the right. -/
def livre (ocupado : Fin 4 → Bool) (i : Fin 4) : Bool :=
  ocupado i && !dever30 true (if ocupado (i + 1) then .outroPelaDireita else .nenhum)

/-- Somebody may go first unless the crossroads is empty or all four arms are occupied. -/
theorem quatro_ramos : ∀ a b c d : Bool,
    (∃ i, livre (fun j => [a, b, c, d].getD j.val false) i = true) ↔
      ((a || b || c || d) = true ∧ (a && b && c && d) = false) := by decide

/-! ## 33 and 34 — vehicles that cannot pass each other -/

inductive Via33
  /-- a) carriageway partly obstructed. -/
  | obstrucaoParcial
  /-- b) too narrow, or obstructed on both sides; on a steep road or not. -/
  | estreitaOuObstruidaDosDoisLados (forteInclinacao : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Who gives way: a) the driver who has to use the left side to get round the obstacle; b) the one who arrives later or, on a steep road, the one going down. -/
def cede33 (via : Via33) (usaParteEsquerda chegouDepois desce : Bool) : Bool :=
  match via with
  | .obstrucaoParcial => usaParteEsquerda
  | .estreitaOuObstruidaDosDoisLados true => desce
  | .estreitaOuObstruidaDosDoisLados false => chegouDepois

inductive Categoria33 | ligeiro | pesadoMercadorias | pesadoPassageiros | outroPesado | outra
  deriving DecidableEq, Repr

def Categoria33.pesado : Categoria33 → Bool
  | .pesadoMercadorias | .pesadoPassageiros | .outroPesado => true
  | _ => false

/-- `conjunto`: tractor vehicle with trailer or semi-trailer; `cat` is the class of the (tractor) vehicle. -/
structure Veiculo33 where
  cat : Categoria33
  conjunto : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 33 n.º 2 a) a d) (vigor 1900-01-01). At equal distances, who reverses: light before heavy, goods lorry before bus, any vehicle before a combination; in the same category the one going up, or the one going down if that is manifestly easier for him. -/
def recuaEmpate33 (eu outro : Veiculo33) (euSubo outroSobe maisFacilParaQuemDesce : Bool) : Bool :=
  (eu.cat == .ligeiro && outro.cat.pesado) ||
  (eu.cat == .pesadoMercadorias && outro.cat == .pesadoPassageiros) ||
  (!eu.conjunto && outro.conjunto) ||
  (eu == outro && (if maisFacilParaQuemDesce then outroSobe else euSubo))

/-- Source: Lei 72/2013 [anexo] art. 33 n.º 2 (vigor 1900-01-01). When one has to reverse: the vehicle nearer to the place where passing is possible or, at equal distances, the order of a) to d). -/
def recua33 (minhaDist distOutro : Nat) (eu outro : Veiculo33) (euSubo outroSobe maisFacilParaQuemDesce : Bool) : Bool :=
  minhaDist < distOutro ||
    (minhaDist == distOutro && recuaEmpate33 eu outro euSubo outroSobe maisFacilParaQuemDesce)

/-- Source: Lei 72/2013 [anexo] art. 33 n.º 3 (vigor 1900-01-01). 60 to 300 euros for not giving way (n.º 1) or not reversing (n.º 2) when obliged. -/
def coima33 (deviaCeder cedeu deviaRecuar recuou : Bool) : Option Coima :=
  se ((deviaCeder && !cedeu) || (deviaRecuar && !recuou)) c60

/-- A combination whose class ranks below that of a single vehicle under a) or b). -/
def conjuntoInferior (x y : Veiculo33) : Bool :=
  x.conjunto && !y.conjunto &&
    ((x.cat == .ligeiro && y.cat.pesado) || (x.cat == .pesadoMercadorias && y.cat == .pesadoPassageiros))

/-- **Finding** that depends on the reading. With a) to c) applied together, both drivers must
reverse exactly when the distances are equal and one is a light vehicle with a trailer facing a
heavy vehicle without one, or a goods lorry with a trailer facing a bus without one. No defect if c)
is the special rule for a "conjunto". -/
theorem recuo_mutuo_iff (da db : Nat) (a b : Veiculo33) (aSobe bSobe facil : Bool)
    (h : (aSobe && bSobe) = false) :
    (recua33 da db a b aSobe bSobe facil = true ∧ recua33 db da b a bSobe aSobe facil = true) ↔
      (da = db ∧ (conjuntoInferior a b = true ∨ conjuntoInferior b a = true)) := by
  have key : ∀ (c c' : Categoria33) (j j' s s' f : Bool), (s && s') = false →
      ((recuaEmpate33 ⟨c, j⟩ ⟨c', j'⟩ s s' f = true ∧ recuaEmpate33 ⟨c', j'⟩ ⟨c, j⟩ s' s f = true) ↔
        (conjuntoInferior ⟨c, j⟩ ⟨c', j'⟩ = true ∨ conjuntoInferior ⟨c', j'⟩ ⟨c, j⟩ = true)) := by
    intro c c' j j' s s' f
    cases c <;> cases c' <;> cases j <;> cases j' <;> cases s <;> cases s' <;> cases f <;> decide
  have k := key a.cat b.cat a.conjunto b.conjunto aSobe bSobe facil h
  by_cases hd : da = db
  · subst hd
    simpa [recua33] using k
  · simp only [recua33, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, hd, Ne.symm hd, false_and,
      or_false, iff_false]
    omega

/-- On a steep narrow road, same category and equal distances: the descending driver must give way, yet the ascending
one, who has priority, must reverse (unless that is manifestly easier for the other). -/
theorem quem_tem_prioridade_recua (v : Veiculo33) (dist : Nat) (depois depois' esq esq' : Bool) :
    cede33 (.estreitaOuObstruidaDosDoisLados true) esq depois true = true ∧
    cede33 (.estreitaOuObstruidaDosDoisLados true) esq' depois' false = false ∧
    recua33 dist dist v v true false false = true ∧ recua33 dist dist v v false true false = false := by
  obtain ⟨c, j⟩ := v
  cases c <;> cases j <;> simp [cede33, recua33, recuaEmpate33, Categoria33.pesado]

/-- Equal distances on the level, same category: no paragraph says who reverses. -/
theorem plano_sem_regra (v : Veiculo33) (dist : Nat) (facil : Bool) : recua33 dist dist v v false false facil = false := by
  obtain ⟨c, j⟩ := v
  cases c <;> cases j <;> cases facil <;> simp [recua33, recuaEmpate33, Categoria33.pesado]

/-- A driver who must give way under 33 n.º 1 and does nothing fits two frames: 120 to 600 euros by 29 n.º 3 and 60 to
300 euros by 33 n.º 3. -/
theorem cedencia_duas_molduras (via : Via33) (e c d : Bool) (x : Conduta29)
    (h : cede33 via e c d = true) (hx : x.deveCeder = cede33 via e c d)
    (h1 : x.abrandou = false) (h2 : x.recuou = false) :
    coima29 x = some c120 ∧ coima33 (cede33 via e c d) false false false = some c60 := by
  simp [coima29, cumpre29_1, coima33, se, hx, h, h1, h2]

/-- Source: Lei 72/2013 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Large vehicles: wider than 2 m, or longer than 8 m with the load (widths and lengths in cm). -/
def grandesDimensoes (larguraCm comprimentoComCargaCm : Nat) : Bool := 200 < larguraCm || 800 < comprimentoComCargaCm

/-- Source: Lei 72/2013 [anexo] art. 34 n.ºs 1 e 2 (vigor 1900-01-01). Where free width, cross-section or state of the road do not allow vehicles to pass safely, drivers of large vehicles slow down and stop if necessary; otherwise 60 to 300 euros. -/
def coima34 (larguraCm comprimentoComCargaCm : Nat) (viaPermiteCruzamentoSeguro reduziu pararNecessario parou : Bool) :
    Option Coima :=
  se (grandesDimensoes larguraCm comprimentoComCargaCm && !viaPermiteCruzamentoSeguro &&
      !(reduziu && (!pararNecessario || parou))) c60

/-! ## 35 to 41 — manoeuvres and overtaking -/

inductive Manobra35 | ultrapassagem | mudancaDeDirecao | mudancaDeVia | inversaoDeMarcha | marchaAtras | outra
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 35 (vigor 1900-01-01). Overtaking, turning, changing lane, U-turns and reversing only where and in a way that causes no danger or hindrance to traffic; otherwise 120 to 600 euros. -/
def coima35 (m : Manobra35) (perigo embaraco : Bool) : Option Coima := se (m != .outra && (perigo || embaraco)) c120

/-- The vehicle (or animal) to be overtaken. -/
structure Alvo37 where
  /-- Its driver duly signals the intention below. -/
  assinalou : Bool
  viraEsquerda : Bool
  viaSentidoUnico : Bool
  paraOuEstacionaEsquerda : Bool
  deixouLivreParteDireita : Bool
  sobreCarris : Bool
  /-- The rail vehicle uses the right side of the carriageway. -/
  carrisUsaEsseLado : Bool
  paradoParaPassageiros : Bool
  placaDeRefugio : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Overtaking **must** be on the right when the other driver signals a left turn or, on a one-way road, stopping or parking on the left, and has left the rightmost part free. -/
def direitaObrigatoria (a : Alvo37) : Bool :=
  a.assinalou && (a.viraEsquerda || (a.viaSentidoUnico && a.paraOuEstacionaEsquerda)) && a.deixouLivreParteDireita

/-- Source: Lei 72/2013 [anexo] art. 37 n.º 2 (vigor 1900-01-01). Vehicles on rails **may** be overtaken on the right if they do not use that side and are not stopped for passengers, or are but there is a pedestrian refuge. -/
def direitaPermitida (a : Alvo37) : Bool :=
  a.sobreCarris && !a.carrisUsaEsseLado && (!a.paradoParaPassageiros || a.placaDeRefugio)

/-- Source: Lei 72/2013 [anexo] art. 37 n.º 3 (vigor 1900-01-01). 120 to 600 euros for overtaking on the left when the right is compulsory. -/
def coima37 (a : Alvo37) (pelaDireita : Bool) : Option Coima := se (direitaObrigatoria a && !pelaDireita) c120

/-- Source: Lei 72/2013 [anexo] art. 36 (vigor 1900-01-01). Overtaking is on the left; on the right outside the exceptions of the next article, 250 to 1250 euros. -/
def coima36 (a : Alvo37) (pelaDireita : Bool) : Option Coima :=
  se (pelaDireita && !direitaObrigatoria a && !direitaPermitida a) c250

/-- 37 n.º 3 sanctions only n.º 1, but a tram overtaken on the right against n.º 2 falls back on 36 n.º 2: a rail
vehicle stopped for passengers with no refuge costs the higher frame. -/
theorem carris_sem_refugio (a : Alvo37) (h : direitaObrigatoria a = false) (hp : a.paradoParaPassageiros = true)
    (hr : a.placaDeRefugio = false) : coima37 a true = none ∧ coima36 a true = some c250 := by
  simp [coima37, coima36, direitaPermitida, se, h, hp, hr]

/-- For every vehicle overtaken there is a lawful side, and never two coimas for the side chosen. -/
theorem lado_licito (a : Alvo37) :
    (∃ lado, coima36 a lado = none ∧ coima37 a lado = none) ∧
      ∀ lado, coima36 a lado = none ∨ coima37 a lado = none := by
  constructor
  · exact ⟨direitaObrigatoria a, by cases h : direitaObrigatoria a <;> simp [coima36, coima37, se, h]⟩
  · intro lado
    cases lado <;> simp [coima36, coima37, se]

structure Ultrapassagem38 where
  /-- n.º 1: made sure of no collision with a vehicle in the same or the opposite direction. -/
  certificouSemColisao : Bool
  /-- n.º 2 a). -/
  faixaLivreExtensaoLargura : Bool
  /-- n.º 2 b). -/
  podeRetomarDireitaSemPerigo : Bool
  /-- n.º 2 c): somebody behind, in the same lane or the one immediately to the left, has begun to overtake. -/
  outroJaIniciouUltrapassagem : Bool
  /-- n.º 2 d): the driver ahead in the same lane has signalled overtaking a third vehicle or getting round an obstacle. -/
  antecedenteAssinalou : Bool
  /-- n.º 2 e): overtaking a bicycle, or passing pedestrians who walk or stand on the verge. -/
  velocipedeOuPeoesNaBerma : Bool
  distanciaLateralCm : Nat
  abrandou : Bool
  /-- n.º 3 describes the position for overtaking on the left. -/
  pelaEsquerda : Bool
  /-- More than one lane in the same direction. -/
  variasViasNoSentido : Bool
  ocupouLadoContrario : Bool
  ocupouViaImediatamenteAEsquerda : Bool
  /-- n.º 4: the manoeuvre is over and the driver can go back to the right without danger. -/
  concluidaEPodeRetomar : Bool
  retomouDireita : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 38 n.ºs 1 e 2 (vigor 1900-01-01). Checks before overtaking; for bicycles and for pedestrians on the verge, at least 1.5 m to the side and reduced speed. -/
def podeIniciar38 (u : Ultrapassagem38) : Bool :=
  u.certificouSemColisao && u.faixaLivreExtensaoLargura && u.podeRetomarDireitaSemPerigo &&
    !u.outroJaIniciouUltrapassagem && !u.antecedenteAssinalou &&
    (!u.velocipedeOuPeoesNaBerma || (150 ≤ u.distanciaLateralCm && u.abrandou))

/-- Source: Lei 72/2013 [anexo] art. 38 n.º 3 (vigor 1900-01-01). Position: the side of oncoming traffic or, with several lanes in the same direction, the lane to the left of the overtaken vehicle. -/
def posicao38 (u : Ultrapassagem38) : Bool :=
  !u.pelaEsquerda || (if u.variasViasNoSentido then u.ocupouViaImediatamenteAEsquerda else u.ocupouLadoContrario)

/-- Source: Lei 72/2013 [anexo] art. 38 n.ºs 4 e 5 (vigor 1900-01-01). The driver returns to the right as soon as possible; breach of n.º 1 to n.º 4 costs 120 to 600 euros. -/
def coima38 (u : Ultrapassagem38) : Option Coima :=
  se (!podeIniciar38 u || !posicao38 u || (u.concluidaEPodeRetomar && !u.retomouDireita)) c120

inductive Lado | esquerda | direita deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 39 n.º 1 (vigor 1900-01-01). Side to which the driver being overtaken moves: the right, or the left in the cases of 37 n.º 1. -/
def ladoDesvio39 (eu : Alvo37) : Lado := if direitaObrigatoria eu then .esquerda else .direita

/-- Source: Lei 72/2013 [anexo] art. 39 (vigor 1900-01-01). Unless an obstacle prevents it, the driver moves as far as possible to that side and does not speed up until overtaken; otherwise 120 to 600 euros. `desviou` is the side to which he moved as far as possible. -/
def coima39 (eu : Alvo37) (obstaculo : Bool) (desviou : Option Lado) (aumentouVelocidade : Bool) : Option Coima :=
  se (!obstaculo && (desviou != some (ladoDesvio39 eu) || aumentouVelocidade)) c120

structure MarchaLenta40 where
  foraDasLocalidades : Bool
  umaViaPorSentido : Bool
  /-- Lorry, farm vehicle, industrial machine, animal-drawn or any other vehicle except bicycles. -/
  velocipede : Bool
  emMarchaLenta : Bool
  /-- Distance to the vehicle ahead, in cm; `none` if there is none. -/
  distanciaPrecedenteCm : Option Nat
  distanciaPermiteUltrapassagemSegura : Bool
  preparaUltrapassagemEAssinalou : Bool
  /-- n.º 3: free width, profile and state of the road allow normal and safe overtaking. -/
  viaPermiteUltrapassagemNormal : Bool
  reduziu : Bool
  pararNecessario : Bool
  parou : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 40 n.ºs 1 e 2 (vigor 1900-01-01). Outside localities, one lane each way: a slow vehicle other than a bicycle keeps at least 50 m, enough for safe overtaking, from the vehicle ahead, unless about to overtake with due signal. -/
def infringe40_1 (m : MarchaLenta40) : Bool :=
  m.foraDasLocalidades && m.umaViaPorSentido && !m.velocipede && m.emMarchaLenta &&
    !m.preparaUltrapassagemEAssinalou &&
    (match m.distanciaPrecedenteCm with
      | none => false
      | some d => d < 5000 || !m.distanciaPermiteUltrapassagemSegura)

/-- Source: Lei 72/2013 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Where the road does not allow normal safe overtaking, the same vehicles slow down and stop if necessary; n.º 2 gives no exemption here. -/
def infringe40_3 (m : MarchaLenta40) : Bool :=
  !m.velocipede && m.emMarchaLenta && !m.viaPermiteUltrapassagemNormal && !(m.reduziu && (!m.pararNecessario || m.parou))

/-- Source: Lei 72/2013 [anexo] art. 40 n.º 4 (vigor 1900-01-01). 60 to 300 euros for breach of n.º 1 or n.º 3. -/
def coima40 (m : MarchaLenta40) : Option Coima := se (infringe40_1 m || infringe40_3 m) c60

structure Ultrapassagem41 where
  /-- a). -/
  lomba : Bool
  /-- b) immediately before or on a level crossing. -/
  passagemNivel : Bool
  /-- c) immediately before or at crossroads and junctions. -/
  intersecao : Bool
  /-- d) immediately before or on a marked crossing for pedestrians and bicycles. -/
  passagemPeoesVelocipedes : Bool
  curva : Bool
  /-- Stretch of carriageway seen in its whole width, in metres. -/
  visivel : Nat
  /-- g). -/
  larguraInsuficiente : Bool
  /-- n.º 2: the vehicle to be overtaken is overtaking a third. -/
  alvoUltrapassaTerceiro : Bool
  /-- n.º 3: two or more lines of traffic are possible in the same direction. -/
  duasFilasMesmoSentido : Bool
  usaParteSentidoOposto : Bool
  /-- n.º 4: overtaking on the right under 37 n.º 1. -/
  pelaDireita37 : Bool
  deriving DecidableEq, Repr

/-- e) bend with reduced visibility. -/
def alineaE (u : Ultrapassagem41) : Bool := u.curva && visReduzida u.visivel

/-- f) place with insufficient visibility. With `residual`, only places that e) does not name. -/
def alineaF (residual : Bool) (u : Ultrapassagem41) : Bool := visReduzida u.visivel && !(residual && u.curva)

/-- Source: Lei 72/2013 [anexo] art. 41 n.º 3 (vigor 1900-01-01). Exemption from n.º 1 a), b), c), e) and n.º 2: several lines in the same direction and no use of the part for oncoming traffic. -/
def isento41_3 (u : Ultrapassagem41) : Bool := u.duasFilasMesmoSentido && !u.usaParteSentidoOposto

/-- Source: Lei 72/2013 [anexo] art. 41 n.ºs 1 a 4 (vigor 1900-01-01). Prohibited overtaking, with the exemptions of n.º 3 and, for crossroads and junctions, of n.º 4. `residual` chooses the reading of f). -/
def proibida41 (residual : Bool) (u : Ultrapassagem41) : Bool :=
  (!isento41_3 u && (u.lomba || u.passagemNivel || (u.intersecao && !u.pelaDireita37) || alineaE u || u.alvoUltrapassaTerceiro)) ||
    u.passagemPeoesVelocipedes || alineaF residual u || u.larguraInsuficiente

/-- Source: Lei 72/2013 [anexo] art. 41 n.º 5 (vigor 1900-01-01). 120 to 600 euros for prohibited overtaking. -/
def coima41 (residual : Bool) (u : Ultrapassagem41) : Option Coima := se (proibida41 residual u) c120

/-- **Finding** that depends on the reading. With f) read literally, overtaking in a bend of reduced
visibility is prohibited even when n.º 3 lifts e): the mention of e) in n.º 3 has no effect. No
defect if f) is residual: see `curva_residual_livre`. -/
theorem curva_sempre_proibida (u : Ultrapassagem41) (h : alineaE u = true) : proibida41 false u = true := by
  simp only [alineaE, Bool.and_eq_true] at h
  simp [proibida41, alineaF, h.2]

/-- If f) only covers places that e) does not name, the exemption of e) works: the bend is then prohibited exactly for
another reason. -/
theorem curva_residual_livre (u : Ultrapassagem41) (h : alineaE u = true) (hi : isento41_3 u = true) :
    proibida41 true u = (u.passagemPeoesVelocipedes || u.larguraInsuficiente) := by
  simp only [alineaE, Bool.and_eq_true] at h
  simp [proibida41, alineaF, hi, h.1]

/-! ## 43 to 47 — turning, U-turns, reversing -/

/-- Source: Lei 72/2013 [anexo] art. 43 (vigor 1900-01-01). Right turn: approach the right edge in good time and as close as possible, and take the shortest path; otherwise 60 to 300 euros. -/
def coima43 (aproximouComAntecedencia quantoPossivelLimiteDireito trajetoMaisCurto : Bool) : Option Coima :=
  se (!(aproximouComAntecedencia && quantoPossivelLimiteDireito && trajetoMaisCurto)) c60

inductive Referencia44 | limiteEsquerdo | eixo deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 44 n.º 1 (vigor 1900-01-01). What the driver approaches before a left turn: the left edge on a one-way road, the centre line on a two-way road. -/
def referencia44 (viaComDoisSentidos : Bool) : Referencia44 := if viaComDoisSentidos then .eixo else .limiteEsquerdo

/-- Source: Lei 72/2013 [anexo] art. 44 n.ºs 1 a 3 (vigor 1900-01-01). Left turn: approach that line in good time and as close as possible, enter the new road on the side of one's own direction and, if both roads are two-way, keep the centre of the intersection on the left; otherwise 60 to 300 euros. -/
def coima44 (viaAtualDoisSentidos viaNovaDoisSentidos : Bool) (aproximouDe : Option Referencia44)
    (comAntecedenciaEOMaisPossivel entrouPeloLadoDoSeuSentido deuEsquerdaAoCentro : Bool) : Option Coima :=
  se (!(aproximouDe == some (referencia44 viaAtualDoisSentidos) && comAntecedenciaEOMaisPossivel &&
        entrouPeloLadoDoSeuSentido && (!(viaAtualDoisSentidos && viaNovaDoisSentidos) || deuEsquerdaAoCentro))) c60

structure Lugar where
  lomba : Bool
  curva : Bool
  cruzamentoOuEntroncamento : Bool
  rotunda : Bool
  pontePassagemNivelOuTunel : Bool
  /-- Stretch of carriageway seen in its whole width, in metres. -/
  visivel : Nat
  /-- Width or other features make the road unsuitable for the manoeuvre. -/
  viaInapropriada : Bool
  grandeIntensidadeTransito : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 45 n.º 1 (vigor 1900-01-01). Places and times where a U-turn is prohibited. -/
def proibido45 (l : Lugar) : Bool :=
  l.lomba || ((l.curva || l.cruzamentoOuEntroncamento) && visReduzida l.visivel) || l.pontePassagemNivelOuTunel ||
    (visReduzida l.visivel || l.viaInapropriada) || l.grandeIntensidadeTransito

/-- Source: Lei 72/2013 [anexo] art. 45 n.º 2 (vigor 1900-01-01). 120 to 600 euros for a prohibited U-turn. -/
def coima45 (l : Lugar) : Option Coima := se (proibido45 l) c120

/-- Source: Lei 72/2013 [anexo] art. 46 (vigor 1900-01-01). Reversing only as an auxiliary or last-resort manoeuvre, slowly and over the shortest possible path; otherwise 30 to 150 euros. -/
def coima46 (auxiliarOuRecurso lentamente menorTrajeto : Bool) : Option Coima :=
  se (!(auxiliarOuRecurso && lentamente && menorTrajeto)) c30

/-- Source: Lei 72/2013 [anexo] art. 47 n.º 1 (vigor 1900-01-01). Places and times where reversing is prohibited, except the reversing that 33 n.º 2 imposes for vehicles to pass each other. -/
def proibido47 (recuoDo33_2 : Bool) (l : Lugar) : Bool :=
  !recuoDo33_2 &&
    (l.lomba || ((l.curva || l.rotunda || l.cruzamentoOuEntroncamento) && visReduzida l.visivel) ||
      l.pontePassagemNivelOuTunel || (visReduzida l.visivel || l.viaInapropriada) || l.grandeIntensidadeTransito)

/-- Source: Lei 72/2013 [anexo] art. 47 n.º 2 (vigor 1900-01-01). 120 to 600 euros for reversing where it is prohibited. -/
def coima47 (recuoDo33_2 : Bool) (l : Lugar) : Option Coima := se (proibido47 recuoDo33_2 l) c120

/-- On the reading that "de visibilidade reduzida" qualifies every place listed in b), paragraph d) ("onde quer que a
visibilidade seja insuficiente") already contains b), so naming roundabouts only in 47 makes no difference: U-turns
and reversing are prohibited in the same places. If roundabouts were not qualified, 47 would be wider. -/
theorem mesmos_lugares_45_47 (l : Lugar) : proibido47 false l = proibido45 l := by
  simp only [proibido47, proibido45]
  cases l.lomba <;> cases l.curva <;> cases l.cruzamentoOuEntroncamento <;> cases l.rotunda <;>
    cases visReduzida l.visivel <;> simp

/-! ## 48 — stopping and parking -/

inductive Imobilizacao | paragem | estacionamento | circulacao deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 48 n.ºs 1 e 2 (vigor 2021-08-25). "Paragem": only the time strictly needed for passengers or brief loading, with the driver ready to move and moving whenever in the way; "estacionamento": any other standstill not caused by traffic itself. -/
def classificar48 (soPassageirosOuCargaBreve condutorPronto retomaSempreQueImpede causadaPelaCirculacao : Bool) : Imobilizacao :=
  if soPassageirosOuCargaBreve && condutorPronto && retomaSempreQueImpede then .paragem
  else if causadaPelaCirculacao then .circulacao else .estacionamento

/-- Where and how the vehicle stands. -/
structure Posicao48 where
  naFaixaDeRodagem : Bool
  /-- Stopping off the carriageway is impossible. -/
  foraDaFaixaImpossivel : Bool
  /-- As close as possible to the right edge, parallel to it and in the direction of travel. -/
  juntoDireitaParaleloNoSentido : Bool
  /-- In a place specially intended for it, in the way indicated there. -/
  localDestinadoEFormaIndicada : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 48 n.º 3 (vigor 2021-08-25). Outside localities: off the carriageway or, if impossible and only for a "paragem", close to the right edge, parallel and in the direction of travel. -/
def cumpre48_3 (i : Imobilizacao) (p : Posicao48) : Bool :=
  i == .circulacao || !p.naFaixaDeRodagem ||
    (p.foraDaFaixaImpossivel && i == .paragem && p.juntoDireitaParaleloNoSentido)

/-- Source: Lei 72/2013 [anexo] art. 48 n.º 4 (vigor 2021-08-25). Inside localities: in the places intended for it and as indicated, or on the carriageway close to the right edge, parallel and in the direction of travel. -/
def cumpre48_4 (i : Imobilizacao) (p : Posicao48) : Bool :=
  i == .circulacao || p.localDestinadoEFormaIndicada || (p.naFaixaDeRodagem && p.juntoDireitaParaleloNoSentido)

/-- Source: Lei 72/2013 [anexo] art. 48 n.º 5 (vigor 2021-08-25). When parking: leave the gaps needed for other vehicles to leave, for free spaces to be used and for access to buildings, and prevent the vehicle from moving off. -/
def cumpre48_5 (i : Imobilizacao) (deixouIntervalos precaucoesContraMovimento : Bool) : Bool :=
  i != .estacionamento || (deixouIntervalos && precaucoesContraMovimento)

/-- Protected status of a place. "Áreas protegidas" (50-A) are `paisagemProtegida` or `outraAreaProtegida`. -/
structure Zona where
  natura2000 : Bool
  paisagemProtegida : Bool
  outraAreaProtegida : Bool
  /-- Covered by a Plano de Ordenamento da Orla Costeira. -/
  orlaCosteira : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 48 n.º 6 (vigor 2021-08-25). Motorhomes and similar may not park in Natura 2000, protected landscape and coastal plan areas, outside places authorised for parking. -/
def proibido48_6 (autocaravana : Bool) (i : Imobilizacao) (z : Zona) (localAutorizado : Bool) : Bool :=
  autocaravana && i == .estacionamento && (z.natura2000 || z.paisagemProtegida || z.orlaCosteira) && !localAutorizado

/-- Conduct of a parked motorhome under n.º 7. -/
structure Uso48_7 where
  cumpreRegulamentoMunicipal : Bool
  /-- a) camping or related activities on the public road or space. -/
  campismo : Bool
  /-- b) dumping organic waste or water outside the proper disposal systems. -/
  despejo : Bool
  /-- c) taking up more than the perimeter of the vehicle. -/
  ocupaMaisQuePerimetro : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 48 n.º 7 (vigor 2021-08-25). Parked motorhomes respect the municipal regulations and, cumulatively, the prohibitions a) to c). -/
def cumpre48_7 (u : Uso48_7) : Bool :=
  u.cumpreRegulamentoMunicipal && !u.campismo && !u.despejo && !u.ocupaMaisQuePerimetro

/-- Source: Lei 72/2013 [anexo] art. 48 n.º 8 (vigor 2021-08-25). 30 to 150 euros for breach of n.º 4 (inside localities), of n.º 5 and of n.º 7 a), b) or c). A breach of the municipal regulation alone, or of n.º 3, is not in this list. -/
def coima48_8 (dentroDaLocalidade autocaravana : Bool) (i : Imobilizacao) (p : Posicao48)
    (deixouIntervalos precaucoes : Bool) (u : Uso48_7) : Option Coima :=
  se ((dentroDaLocalidade && !cumpre48_4 i p) || !cumpre48_5 i deixouIntervalos precaucoes ||
      (autocaravana && i == .estacionamento && (u.campismo || u.despejo || u.ocupaMaisQuePerimetro))) c30

/-- Source: Lei 72/2013 [anexo] art. 48 n.º 9 (vigor 2021-08-25). 60 to 300 euros for breach of n.º 6. -/
def coima48_9 (autocaravana : Bool) (i : Imobilizacao) (z : Zona) (localAutorizado : Bool) : Option Coima :=
  se (proibido48_6 autocaravana i z localAutorizado) c60

/-- Source: Lei 72/2013 [anexo] art. 48 n.ºs 10 e 11 (vigor 2021-08-25). After notification of an offence of n.º 8 or n.º 9 the offender may pay at once, and then pays the minimum. `none`: not yet notified. -/
def pagamentoImediato48 (notificado : Bool) (c : Coima) : Option Cents := if notificado then some c.minC else none

/-! ## 49 — where stopping or parking is prohibited -/

structure Local49 where
  /-- n.º 1 a): roundabout, bridge, tunnel, level crossing, underpass or overpass. -/
  rotundaPonteTunelOuPassagem : Bool
  /-- Stretch of carriageway seen in its whole width, in metres. -/
  visivel : Nat
  /-- Distance to the nearest crossroads, junction or roundabout, either side, in cm. -/
  intersecaoCm : Option Nat
  /-- The intersection above has reduced visibility. -/
  intersecaoVisReduzida : Bool
  /-- Distance to the nearest bend or hump of reduced visibility, either side, in cm. -/
  curvaOuLombaVisReduzidaCm : Option Nat
  /-- Position relative to a public transport stop sign, in cm: positive in front of it, negative behind it. -/
  sinalTransporteColetivoCm : Option Int
  transporteSobreCarris : Bool
  /-- Distance before a marked crossing for pedestrians or bicycles, in cm (`some 0` at its edge). -/
  antesDePassagemCm : Option Nat
  naPassagemPeoesOuVelocipedes : Bool
  /-- Distance before a vertical sign or traffic light, in cm. -/
  antesDeSinalCm : Option Nat
  /-- The height of the vehicle, load included, hides that sign. -/
  encobreSinal : Bool
  noPasseio : Bool
  /-- n.º 1 f), other places: bicycle tracks, traffic islands, centres of roundabouts, other places for pedestrians. -/
  pistaIlheuPlacaOuLocalDePeoes : Bool
  naFaixaDeRodagem : Bool
  /-- Distance from the vehicle to a continuous longitudinal line, in cm; `none` without such a line. -/
  linhaContinuaCm : Option Nat
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 49 n.º 1 c) (vigor 1900-01-01). Less than 5 m in front and 25 m behind a public transport stop sign; for vehicles on rails, less than 6 m behind (the sign itself included). `carrisTambemFrente`: the 5 m in front also apply to rails. -/
def proibido49c (carrisTambemFrente sobreCarris : Bool) (pos : Int) : Bool :=
  if sobreCarris then (-600 < pos && pos ≤ 0) || (carrisTambemFrente && 0 < pos && pos < 500)
  else -2500 < pos && pos < 500

/-- Source: Lei 72/2013 [anexo] art. 49 n.º 1 (vigor 1900-01-01). Places where stopping and parking are always prohibited, a) to g). -/
def proibido49_1 (carrisTambemFrente : Bool) (l : Local49) : Bool :=
  l.rotundaPonteTunelOuPassagem || visReduzida l.visivel ||
  aMenosDe 500 l.intersecaoCm ||
  (match l.sinalTransporteColetivoCm with
    | some p => proibido49c carrisTambemFrente l.transporteSobreCarris p
    | none => false) ||
  (aMenosDe 500 l.antesDePassagemCm || l.naPassagemPeoesOuVelocipedes) ||
  (aMenosDe 2000 l.antesDeSinalCm && l.encobreSinal) ||
  (l.noPasseio || l.pistaIlheuPlacaOuLocalDePeoes) ||
  (l.naFaixaDeRodagem && aMenosDe 300 l.linhaContinuaCm)

/-- n.º 2 a). `qualificaIntersecoes`: "de visibilidade reduzida" also qualifies crossroads, junctions and roundabouts. -/
def proibido49_2a (qualificaIntersecoes : Bool) (l : Local49) : Bool :=
  (aMenosDe 5000 l.intersecaoCm && (!qualificaIntersecoes || l.intersecaoVisReduzida)) ||
    aMenosDe 5000 l.curvaOuLombaVisReduzidaCm

/-- Source: Lei 72/2013 [anexo] art. 49 n.º 2 (vigor 1900-01-01). Also prohibited outside localities: a) less than 50 m from those places; b) parking on the carriageway; c) a "paragem" on the carriageway outside the conditions of 48 n.º 3. `p` and `l` describe the same spot. -/
def proibido49_2 (qualificaIntersecoes : Bool) (i : Imobilizacao) (p : Posicao48) (l : Local49) : Bool :=
  i != .circulacao &&
    (proibido49_2a qualificaIntersecoes l || (i == .estacionamento && p.naFaixaDeRodagem) ||
      (i == .paragem && p.naFaixaDeRodagem && !cumpre48_3 i p))

/-- Source: Lei 72/2013 [anexo] art. 49 n.º 3 (vigor 1900-01-01). Breach of n.º 1: 30 to 150 euros; 60 to 300 on a crossing for pedestrians or bicycles or on a pavement when pedestrians cannot pass. -/
def coima49_1 (carrisTambemFrente : Bool) (i : Imobilizacao) (l : Local49) (impedePeoes : Bool) : Option Coima :=
  if i != .circulacao && proibido49_1 carrisTambemFrente l then
    some (if (l.naPassagemPeoesOuVelocipedes || l.noPasseio) && impedePeoes then c60 else c30)
  else none

/-- Source: Lei 72/2013 [anexo] art. 49 n.º 4 (vigor 1900-01-01). Breach of n.º 2 (outside localities): 60 to 300 euros; 250 to 1250 for parking at night on the carriageway. -/
def coima49_2 (qualificaIntersecoes foraDasLocalidades : Bool) (i : Imobilizacao) (p : Posicao48) (l : Local49) (deNoite : Bool) :
    Option Coima :=
  if foraDasLocalidades && proibido49_2 qualificaIntersecoes i p l then
    some (if i == .estacionamento && p.naFaixaDeRodagem && deNoite then c250 else c60)
  else none

/-- 48 n.º 3 carries no coima of its own, but each breach of it outside localities is sanctioned by 49 n.º 4, with at
least 60 euros. -/
theorem art48_3_coberto_por_49_2 (q : Bool) (i : Imobilizacao) (p : Posicao48) (l : Local49) (noite : Bool)
    (h : cumpre48_3 i p = false) :
    ∃ c, coima49_2 q true i p l noite = some c ∧ 6000 ≤ c.minC := by
  obtain ⟨f, im, j, d⟩ := p
  cases i <;> cases f <;> cases im <;> cases j <;> cases noite <;>
    simp_all [cumpre48_3, coima49_2, proibido49_2, c60, c250]

/-- The two readings of c) for rails differ exactly in the 5 m in front of the sign. -/
theorem carris_leituras_iff (sobreCarris : Bool) (pos : Int) :
    proibido49c true sobreCarris pos ≠ proibido49c false sobreCarris pos ↔ (sobreCarris = true ∧ 0 < pos ∧ pos < 500) := by
  cases sobreCarris
  · simp [proibido49c]
  · by_cases h1 : pos ≤ 0
    · have : ¬ 0 < pos := by omega
      simp [proibido49c, this]
    · have h0 : 0 < pos := by omega
      simp [proibido49c, h1, h0]

/-- The two readings of n.º 2 a) differ exactly near an intersection with good visibility and no such bend or hump. -/
theorem junção50_leituras_iff (l : Local49) :
    proibido49_2a false l ≠ proibido49_2a true l ↔
      (aMenosDe 5000 l.intersecaoCm = true ∧ l.intersecaoVisReduzida = false ∧
        aMenosDe 5000 l.curvaOuLombaVisReduzidaCm = false) := by
  simp only [proibido49_2a]
  cases aMenosDe 5000 l.intersecaoCm <;> cases l.intersecaoVisReduzida <;>
    cases aMenosDe 5000 l.curvaOuLombaVisReduzidaCm <;> simp

/-! ## 50 — where parking is prohibited -/

structure Estacionamento50 where
  /-- a) one-way road: blocks traffic; two-way road: forces others onto the opposite side. -/
  viaDoisSentidos : Bool
  impedeTransito : Bool
  obrigaSentidoContrario : Bool
  /-- b) on the carriageway in double parking, or wherever it blocks access to or exit of duly parked vehicles or the
  use of free places. -/
  segundaFilaNaFaixa : Bool
  impedeAcessoSaidaOuLugaresVagos : Bool
  /-- c) access of people or vehicles to properties, car parks or parking places. -/
  acessoPropriedadesOuParques : Bool
  /-- d) distance to a level crossing, either side, in cm. -/
  passagemNivelCm : Option Nat
  /-- e) distance to a filling station, either side, in cm. -/
  postoCombustivelCm : Option Nat
  /-- f) place reserved by signs for certain vehicles, and this is not one of them. -/
  reservadoAOutros : Bool
  /-- g) farm vehicle, industrial machine, or trailer not hitched to its tractor. -/
  agricolaIndustrialOuReboqueSolto : Bool
  parqueDestinadoAEsseFim : Bool
  /-- h) limited-time zone without complying with its regulation. -/
  zonaLimitadaIncumprida : Bool
  /-- i) showing information aimed at its sale, in a car park. -/
  informacaoParaTransacao : Bool
  emParqueDeEstacionamento : Bool
  deriving DecidableEq, Repr

/-- Paragraphs c), f) and i), with the higher coima. -/
def agravado50 (e : Estacionamento50) : Bool :=
  e.acessoPropriedadesOuParques || e.reservadoAOutros || (e.informacaoParaTransacao && e.emParqueDeEstacionamento)

/-- Source: Lei 72/2013 [anexo] art. 50 n.º 1 (vigor 1900-01-01). Parking prohibited in a) to i); d) is less than 10 m from a level crossing, e) less than 5 m from a filling station. -/
def proibido50 (e : Estacionamento50) : Bool :=
  (if e.viaDoisSentidos then e.obrigaSentidoContrario else e.impedeTransito) ||
  e.segundaFilaNaFaixa || e.impedeAcessoSaidaOuLugaresVagos ||
  aMenosDe 1000 e.passagemNivelCm || aMenosDe 500 e.postoCombustivelCm ||
  (e.agricolaIndustrialOuReboqueSolto && !e.parqueDestinadoAEsseFim) ||
  e.zonaLimitadaIncumprida || agravado50 e

/-- Source: Lei 72/2013 [anexo] art. 50 n.º 2 (vigor 1900-01-01). 30 to 150 euros; 60 to 300 in cases c), f) and i). Only a vehicle that is parked is covered. -/
def coima50 (i : Imobilizacao) (e : Estacionamento50) : Option Coima :=
  if i == .estacionamento && proibido50 e then some (if agravado50 e then c60 else c30) else none

/-! ## 50-A — motorhomes -/

/-- Source: Lei 72/2013 [anexo] art. 50-A n.º 3 b) (vigor 2021-08-25). "Autocaravana ou similar": living space, or adapted to use one, and classified by the IMT as "autocaravana", "especial dormitório" or "caravana". -/
def autocaravanaOuSimilar (espacoHabitacionalOuAdaptado classificadaPeloIMT : Bool) : Bool :=
  espacoHabitacionalOuAdaptado && classificadaPeloIMT

/-- Source: Lei 72/2013 [anexo] art. 50-A n.º 3 c) (vigor 2021-08-25). "Pernoita": staying with occupants between 22:00 and 7:00. `hora` counts hours from a midnight. -/
def ePernoita (comOcupantes : Bool) (hora : Nat) : Bool := comOcupantes && (22 ≤ hora % 24 || hora % 24 < 7)

/-- A motorhome that stays somewhere. -/
structure Estadia where
  zona : Zona
  /-- The place is expressly authorised for overnight stays (and for "aparcamento"). -/
  localAutorizado : Bool
  regulamentoMunicipal : Bool
  /-- Type-approved by the IMT. -/
  homologada : Bool
  pernoita : Bool
  /-- n.º 3 a): parked taking up more space than its perimeter. -/
  aparcamento : Bool
  /-- Hours that count for the 48-hour limit in the same municipality. -/
  horasNoMunicipio : Nat
  /-- n.º 7 and n.º 8: the electronic platform exists and the daily registration or the discharge record was not made. -/
  incumpriuPlataforma : Bool
  deriving DecidableEq, Repr

/-- Areas of 50-A n.º 1. -/
def zona50A (z : Zona) : Bool := z.natura2000 || z.paisagemProtegida || z.outraAreaProtegida || z.orlaCosteira

/-- Source: Lei 72/2013 [anexo] art. 50-A n.º 1 (vigor 2021-08-25). Staying overnight and "aparcamento" prohibited in Natura 2000, protected and coastal plan areas, outside expressly authorised places. -/
def proibido50A_1 (e : Estadia) : Bool := zona50A e.zona && (e.pernoita || e.aparcamento) && !e.localAutorizado

/-- Source: Lei 72/2013 [anexo] art. 50-A n.º 2 (vigor 2021-08-25). Elsewhere and without a municipal regulation, approved motorhomes may stay overnight up to 48 hours in the same municipality, with no limit in expressly authorised places. This is the breach. -/
def incumpre50A_2 (e : Estadia) : Bool :=
  !zona50A e.zona && !e.regulamentoMunicipal && e.pernoita &&
    (!e.homologada || (48 < e.horasNoMunicipio && !e.localAutorizado))

/-- Source: Lei 72/2013 [anexo] art. 50-A n.º 9 (vigor 2021-08-25). Sanction of n.º 4 raised by 50 %, both limits. -/
def agravar (c : Coima) : Coima := ⟨c.minC * 3 / 2, c.maxC * 3 / 2⟩

/-- Source: Lei 72/2013 [anexo] art. 50-A n.ºs 4 e 9 (vigor 2021-08-25). 60 to 300 euros for breach of n.º 2, 120 to 600 in the areas of n.º 1; raised by half if the platform of n.ºs 7 and 8 was not used. -/
def coima50A (e : Estadia) : Option Coima :=
  let base := if proibido50A_1 e then some c120 else if incumpre50A_2 e then some c60 else none
  if e.incumpriuPlataforma then base.map agravar else base

/-- Source: Lei 72/2013 [anexo] art. 50-A n.ºs 5 e 6 (vigor 2021-08-25). Once notified, the offender may pay at once, and then pays the minimum. -/
def pagamentoImediato50A (notificado : Bool) (c : Coima) : Option Cents := if notificado then some c.minC else none

/-- Source: Lei 72/2013 [anexo] art. 50-A n.º 7 (vigor 2021-08-25). The platform may keep a daily registration for at most 60 days. -/
def registoConservavel (diasDesdeRegisto : Nat) : Bool := diasDesdeRegisto ≤ 60

/-- Hours from the first 22:00 to the last 7:00 of `k` consecutive full nights. -/
def horasDecorridas (k : Nat) : Nat := if k = 0 then 0 else 24 * (k - 1) + 9

/-- Hours of "pernoita" (22:00 to 7:00) in `k` full nights. -/
def horasDePernoita (k : Nat) : Nat := 9 * k

/-- The 48 hours of n.º 2 allow 2 consecutive full nights if time elapsed counts, 5 if only the hours of "pernoita"
do. -/
theorem noites_leituras (k : Nat) :
    (horasDecorridas k ≤ 48 ↔ k ≤ 2) ∧ (horasDePernoita k ≤ 48 ↔ k ≤ 5) := by
  unfold horasDecorridas horasDePernoita
  constructor
  · split <;> omega
  · omega

/-- Outside the areas of n.º 1, "aparcamento" without staying overnight has no coima in 50-A, but taking up more than
the perimeter is sanctioned by 48 n.º 8, with 30 to 150 euros. -/
theorem aparcamento_fora_das_zonas (e : Estadia) (u : Uso48_7) (p : Posicao48) (dentro a b : Bool)
    (hz : zona50A e.zona = false) (hp : e.pernoita = false) (hu : u.ocupaMaisQuePerimetro = true) :
    coima50A e = none ∧ coima48_8 dentro true .estacionamento p a b u = some c30 := by
  constructor
  · cases h : e.incumpriuPlataforma <;> simp [coima50A, proibido50A_1, incumpre50A_2, hz, hp, h]
  · simp [coima48_8, se, hu]

/-- The areas of 50-A n.º 1 contain those of 48 n.º 6 and differ only in protected areas other than protected
landscapes: there the motorhome may park by day but not stay overnight. -/
theorem zona50A_mais_ampla (z : Zona) (aut : Bool) :
    (proibido48_6 true .estacionamento z aut = true → zona50A z = true) ∧
    (zona50A z = true ∧ proibido48_6 true .estacionamento z false = false ↔
      z.outraAreaProtegida = true ∧ z.natura2000 = false ∧ z.paisagemProtegida = false ∧ z.orlaCosteira = false) := by
  obtain ⟨a, b, c, d⟩ := z
  cases a <;> cases b <;> cases c <;> cases d <;> cases aut <;> decide

/-! ## 52 — stops of public transport -/

/-- Source: Lei 72/2013 [anexo] art. 52 (vigor 1900-01-01). On the carriageway, a public transport vehicle stops for passengers only at the places intended for it or, if there are none, as close as possible to the right edge; otherwise 30 to 150 euros. -/
def coima52 (transporteColetivo naFaixaDeRodagem paraPassageiros existeLocalDestinado noLocalDestinado juntoLimiteDireito : Bool) :
    Option Coima :=
  se (transporteColetivo && naFaixaDeRodagem && paraPassageiros &&
      !(if existeLocalDestinado then noLocalDestinado else juntoLimiteDireito)) c30

end Law.Acts.Lei_72_2013.P002
