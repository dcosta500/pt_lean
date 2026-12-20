import Law.Common

/-!
# Regulamento Técnico de SCIE (Portaria 1532/2008, anexo) — arts. 53–57, 59–68, 70, 72–74, 76, 77, 80, 83, 85

Evacuation of rooms, horizontal and vertical evacuation routes, refuge zones, emergency power and heating plant.

## Formalized
* 53 seats for the public; 54 number of exits; 55 distribution of exits; 56 width of exits and paths; 57 travel
  distances inside rooms; 59, 60 rooms of risk B, E and D.
* 61 horizontal routes; 62 doors; 63 fire lobbies (câmaras corta-fogo); 64 vertical routes; 65 stairs; 66 ramps and
  escalators; 67 guards; 68 refuge zones.
* 70 separation of electrical rooms; 72, 73 central and local emergency sources; 74 generators; 76 switchboards;
  77 safety circuits; 80, 83 boiler rooms (centrais térmicas); 85 stand-alone heaters.

## Units
Lengths and heights in mm, areas in cm² (1 m² = 10 000), power in W or VA, fuel in ml, temperature in tenths of °C,
slopes in per mille, time in the unit named. Heights of floors are relative to the "plano de referência".

## Missing tables (parameters)
The DB text has "(ver documento original)" for quadros XXIX, XXX (54), XXXI, XXXII (56), XXXIII (67) and XXXIV
(77). They enter as function or number parameters; nothing is assumed about their values. The quadros of other
articles that are cited (XIV, XV, XXV) appear only by name.

## Modelling choices and readings
* Unidade de passagem: the definition in the annex gives 1 UP = 0,9 m, 2 UP = 1,4 m, N UP = N × 0,6 m for N > 2,
  rounded down to a whole number of UP (`upMm`, `ups`, `ups_spec`).
* 53 n.º 1: the proviso "desde que não sejam estabelecidos em balcão" is read with the seats in rooms of risk A, not
  with boxes ("camarotes e frisas").
* 53 n.º 6 a): "agravado, até ao máximo de 0,60 m, na proporção de n x 0,02 m" has three readings (`Leitura6`).
  `leituras6_coincidem` shows the first two agree exactly up to 10 extra chairs. The excess is counted from the
  maximum that applies to the place (n.º 5 as changed by n.os 11 and 12).
* 54 n.º 3 a): "não motorizadas" is read with both revolving and sliding doors; motorised ones fall under b).
* 56 n.º 4: the exceptions are exceptions only to the table of n.º 3, as the text says, so the 2 UP of n.º 2 stay.
  In b), "em edifícios com altura superior a 28 m" is read with the floors above the reference plane only. The
  minima of b) and c) are floors: the table still applies when it asks for more.
* 56 n.º 6: "portas com largura superior a 1 UP" compares metres (more than 0,9 m), not whole UP.
* 57 n.º 2: `Limite.tituloVIII` marks the utilizações-tipo that the paragraph sends to title VIII.
* 64 n.º 12: the floors given are those whose occupants pass through the level considered, in order. With a single
  floor the number is the occupancy of that floor.
* 68 n.º 1: "que ocupem pisos com altura superior a 28 m" is read with all utilizações-tipo listed, and not with
  the buildings "de muito grande altura". That class comes from a table missing in the DB and is a `Bool`.
* Judgments ("facilmente", "convenientemente", "sempre que possível", "solidamente") are named `Bool` inputs.

## Findings
* `habitacao_1a_categoria_limite_invertido` (57 n.º 2): depends on the reading. Alínea a) (15 m at a
  dead end) has the exception «dos edifícios da utilização-tipo i, da 1.ª categoria de risco», b)
  (30 m with distinct exits) does not repeat it, and c) confines both to the common circulations
  only «Nas 2.ª, 3.ª ou 4.ª categorias de risco da utilização-tipo i».
  - each alínea is taken alone: inside a dwelling only the lowest risk category has a limit, and
    only at the points with access to distinct exits, not at a dead end;
  - the exception of a) takes the 1st category out of the whole rule, and b) does not bring it back.
    No defect.
* `sem_maximo_de_cadeiras` (53 n.º 6 against n.º 8): depends on the reading. N.º 6 a) lets a row
  have more chairs if the spacing is increased «até ao máximo de 0,60 m, na proporção de n x 0,02
  m».
  - 0,60 m caps only the spacing: n.º 6 has no maximum number of chairs, and the «máximo de 40
    lugares» of n.º 8 can be avoided;
  - it also caps n, at the 10 extra chairs that take the spacing from 0,40 m to 0,60 m. No defect.
* `bateria_central_contra_123` (72 n.º 5 against 123 n.º 3): depends on the reading. Central
  batteries «devem alimentar» the detection and alarm systems and the automatic extinction controls
  (72 n.º 4 i) and l)), while the sources that support detection, alarm and alert «não podem servir
  quaisquer outras instalações».
  - both rules are about the same battery: no central battery can obey both;
  - 123 n.º 3 is about the sources of the detection system itself, which 123 n.º 2 has «incorporadas
    na central»: they are other batteries. No conflict.

## Left out
The protection and smoke-control references of 61 n.º 14 and 64 n.º 8, and the general aims in 57 n.º 1: they only point to
other articles or state purposes.
-/

namespace Law.Acts.Portaria_1532_2008.P002

/-! ## Shared vocabulary -/

/-- Utilizações-tipo I to XII of the fire-safety regime. -/
inductive UT where
  | I | II | III | IV | V | VI | VII | VIII | IX | X | XI | XII
  deriving DecidableEq, Repr

/-- Categorias de risco, 1.ª to 4.ª. -/
inductive Cat where
  | c1 | c2 | c3 | c4
  deriving DecidableEq, Repr

/-- 3.ª or 4.ª categoria de risco. -/
def Cat.alta : Cat → Bool
  | .c3 | .c4 => true
  | _ => false

/-- Locais de risco A to F. -/
inductive Risco where
  | A | B | C | D | E | F
  deriving DecidableEq, Repr

/-- Material implication on `Bool`: "if `p`, then `q` is required". -/
def exige (p q : Bool) : Bool := !p || q

/-- Number of groups of `k` "ou fracção" in `n`. -/
def porFraccao (n k : Nat) : Nat := (n + k - 1) / k

/-- Width in mm of `n` unidades de passagem (annex definition «Unidade de passagem (UP)»). -/
def upMm : Nat → Nat
  | 0 => 0
  | 1 => 900
  | 2 => 1400
  | n => 600 * n

/-- Whole UP contained in a width in mm ("arredondada por defeito"). -/
def ups (w : Nat) : Nat :=
  if w < 900 then 0 else if w < 1400 then 1 else if w < 1800 then 2 else w / 600

/-- `ups` is the right inverse of the table: a width holds `n` UP exactly when it reaches the metres of `n` UP. -/
theorem ups_spec (n w : Nat) : upMm n ≤ w ↔ n ≤ ups w := by
  unfold ups
  match n with
  | 0 => simp [upMm]
  | 1 => simp only [upMm]; split <;> (try split) <;> (try split) <;> omega
  | 2 => simp only [upMm]; split <;> (try split) <;> (try split) <;> omega
  | k + 3 => simp only [upMm]; split <;> (try split) <;> (try split) <;> omega

/-! ## Art. 53 — seats for the public -/

/-- Where the rows are: inside a building, open air, or under a tent or inflatable structure. -/
inductive Ambiente where
  | edificio | arLivre | tendaOuInsuflavel
  deriving DecidableEq, Repr

/-- What bounds the row. -/
inductive Flanco where
  | entreCoxias
  | coxiaEParede
  deriving DecidableEq, Repr

/-- Chairs (n.º 5) or stands (n.º 10). -/
inductive Assento where
  | cadeira | bancada
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 53 n.º 1 (vigor 2020-08-01). Seats for spectators in theatres,
auditoria, amphitheatres, sports grounds and pavilions (`recintoAbrangido`) must be in rows, except seats in boxes
(camarotes, frisas) and seats in rooms of risk A that are not on a balcony. -/
def filasObrigatorias (recintoAbrangido camaroteOuFrisa : Bool) (r : Risco) (emBalcao : Bool) : Bool :=
  recintoAbrangido && !camaroteOuFrisa && !(r == .A && !emBalcao)

/-- Source: Portaria 1532/2008 [anexo] art. 53 n.os 5, 10, 11, 12 (vigor 2020-08-01). Maximum seats per row: chairs 16
between aisles, 8 between an aisle and a wall or fence; stands 40 and 20. Open air: 50 % more. Tents and
inflatables: half. -/
def maxPorFila (s : Assento) (a : Ambiente) (f : Flanco) : Nat :=
  let base := match s, f with
    | .cadeira, .entreCoxias => 16
    | .cadeira, .coxiaEParede => 8
    | .bancada, .entreCoxias => 40
    | .bancada, .coxiaEParede => 20
  match a with
  | .edificio => base
  | .arLivre => base * 3 / 2
  | .tendaOuInsuflavel => base / 2

/-- Readings of n.º 6 a), "agravado, até ao máximo de 0,60 m, na proporção de n x 0,02 m". -/
inductive Leitura6 where
  /-- The spacing grows with `n` and stops at 0,60 m, however many chairs there are. -/
  | tectoDoAfastamento
  /-- The proportion must be kept, so no more chairs are allowed once the spacing would pass 0,60 m. -/
  | limiteDeCadeiras
  /-- 0,60 m is the maximum of the increase, added to the 0,40 m. -/
  | tectoDoAgravamento
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 53 n.º 6 a) (vigor 2020-08-01). Spacing in mm required for `n` chairs above
the maximum, starting from the 0,4 m of n.º 4; `none` when the reading does not allow `n` extra chairs. -/
def espacamento6 (l : Leitura6) (n : Nat) : Option Nat :=
  match l with
  | .tectoDoAfastamento => some (min (400 + 20 * n) 600)
  | .limiteDeCadeiras => if 400 + 20 * n ≤ 600 then some (400 + 20 * n) else none
  | .tectoDoAgravamento => some (400 + min (20 * n) 600)

/-- A row of chairs and the room around it. -/
structure Fila where
  cadeiras : Nat
  /-- Clear spacing between rows as measured by n.º 4, in mm. -/
  espacamento : Nat
  fixasAoPavimento : Bool
  rebativeis : Bool
  contrapesos : Bool
  /-- Width of the aisles serving the row, in mm. -/
  coxias : Nat
  saidasDaSala : Nat
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 53 n.os 2, 3, 4 (vigor 2020-08-01). Conditions of every row: chairs fixed to the
floor, counterweights if the seats fold, and at least 0,4 m of clear spacing in the worst position. -/
def filaBase (r : Fila) : Bool :=
  r.fixasAoPavimento && exige r.rebativeis r.contrapesos && decide (400 ≤ r.espacamento)

/-- Source: Portaria 1532/2008 [anexo] art. 53 n.º 6 (vigor 2020-08-01). Exceptional excess over the maximum `m`: the
increased spacing of a), aisles of at least 2 UP, and one exit more than the minimum `saidasMin` of quadros XXIX and
XXX. All three are cumulative. -/
def excesso6 (l : Leitura6) (m saidasMin : Nat) (r : Fila) : Bool :=
  (match espacamento6 l (r.cadeiras - m) with
    | some e => decide (e ≤ r.espacamento)
    | none => false) &&
  decide (upMm 2 ≤ r.coxias) && decide (saidasMin + 1 ≤ r.saidasDaSala)

/-- Facts for the rows of up to 40 seats of n.º 8. -/
structure Filas40 where
  /-- Theatre, auditorium, amphitheatre, sports pavilion or itinerant venue. -/
  recintoAbrangido : Bool
  coxiasLongitudinaisDosDoisLados : Bool
  filas : Nat
  /-- Exits along those aisles, and the width in mm of the narrowest. -/
  saidasNasCoxias : Nat
  larguraSaidas : Nat
  regularmenteDistribuidas : Bool
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 53 n.º 8 (vigor 2020-08-01). Rows of at most 40 seats are admitted in the
listed venues with 0,6 m of spacing, aisles of 2 UP on both sides, and regularly spread exits of 2 UP along them, one for
every five rows. -/
def excepcao8 (r : Fila) (v : Filas40) : Bool :=
  v.recintoAbrangido && decide (r.cadeiras ≤ 40) && decide (600 ≤ r.espacamento) &&
  v.coxiasLongitudinaisDosDoisLados && decide (upMm 2 ≤ r.coxias) &&
  decide (porFraccao v.filas 5 ≤ v.saidasNasCoxias) && decide (upMm 2 ≤ v.larguraSaidas) &&
  v.regularmenteDistribuidas

/-- Source: Portaria 1532/2008 [anexo] art. 53 n.º 7 (vigor 2020-08-01). Chairs not fixed to the floor or to each other are
allowed in itinerant or open-air venues and in "salas de diversão", in groups of at most five rows of 10, each group
surrounded by aisles. -/
def filasSoltas (itineranteArLivreOuDiversao : Bool) (filasNoGrupo cadeirasPorFila : Nat)
    (circundadoPorCoxias : Bool) : Bool :=
  itineranteArLivreOuDiversao && decide (filasNoGrupo ≤ 5) && decide (cadeirasPorFila ≤ 10) && circundadoPorCoxias

/-- Source: Portaria 1532/2008 [anexo] art. 53 n.os 2, 4, 5, 6, 8 (vigor 2020-08-01). A fixed row is lawful when it meets
the base conditions and keeps to the maximum of its place, or uses the excess of n.º 6, or the 40-seat rows of n.º 8. -/
def filaConforme (l : Leitura6) (a : Ambiente) (f : Flanco) (saidasMin : Nat) (r : Fila) (v : Filas40) : Bool :=
  filaBase r &&
  (decide (r.cadeiras ≤ maxPorFila .cadeira a f) || excesso6 l (maxPorFila .cadeira a f) saidasMin r || excepcao8 r v)

/-- Source: Portaria 1532/2008 [anexo] art. 53 n.º 9 (vigor 2020-08-01). Stand seats in the listed venues: visible marks
50 cm apart, at least 40 cm high, 75 cm deep, of which a raised strip of 35 cm for sitting. -/
def bancadaConforme (tracosVisiveis : Bool) (entreTracos altura profundidade faixaElevada : Nat) : Bool :=
  tracosVisiveis && decide (entreTracos = 500) && decide (400 ≤ altura) && decide (profundidade = 750) &&
  decide (faixaElevada = 350)

/-- Source: Portaria 1532/2008 [anexo] art. 53 n.º 13 (vigor 2020-08-01). Minimum number of transverse aisles (each of at
least 2 UP) in the 3rd and 4th risk categories: one per thousand people or fraction. The number and place of the exits
may ask for more. -/
def coxiasTransversais (c : Cat) (pessoas : Nat) : Nat :=
  if c.alta then porFraccao pessoas 1000 else 0

/-- The first two readings of n.º 6 a) give the same answer exactly while there are at most 10 chairs in excess. -/
theorem leituras6_coincidem (n : Nat) :
    espacamento6 .tectoDoAfastamento n = espacamento6 .limiteDeCadeiras n ↔ n ≤ 10 := by
  unfold espacamento6
  simp only
  split
  · simp; omega
  · simp; omega

/-- Finding that depends on the reading: if 0,60 m caps only the spacing, n.º 6 has no maximum, and
a row of any length is lawful with 0,60 m between rows, aisles of 2 UP and one more exit. The exits
along the aisles and the maximum of 40 that n.º 8 asks for the same spacing are then avoided. No
defect if the 0,60 m also caps the number of extra chairs. -/
theorem sem_maximo_de_cadeiras (a : Ambiente) (f : Flanco) (s n : Nat) (v : Filas40) :
    filaConforme .tectoDoAfastamento a f s ⟨n, 600, true, false, false, 1400, s + 1⟩ v = true := by
  have h : min (400 + 20 * (n - maxPorFila .cadeira a f)) 600 ≤ 600 := Nat.min_le_right _ _
  simp [filaConforme, filaBase, exige, excesso6, espacamento6, upMm, h]

/-- Under the reading that limits the number of chairs, n.º 6 stops at 10 chairs above the maximum: 26 inside a
building between aisles. -/
theorem limite_de_26 (s : Nat) (r : Fila) (h : excesso6 .limiteDeCadeiras 16 s r = true) : r.cadeiras ≤ 26 := by
  unfold excesso6 espacamento6 at h
  simp only at h
  split at h
  · next e he =>
    split at he
    · omega
    · simp at he
  · simp at h

/-! ## Art. 54 — number of exits -/

/-- A door or access-control obstacle at an exit. -/
structure Vao where
  giratoria : Bool
  /-- Sideways sliding door ("de deslizamento lateral", "porta de correr"). -/
  deslizante : Bool
  motorizada : Bool
  controloDeAcesso : Bool
  /-- On power or control failure, opens by itself by sliding, retracting or turning and clears the whole width. -/
  abreSozinhaNaFalha : Bool
  /-- Can be pushed open by hand in the direction of evacuation, turning by this many degrees (0 if it cannot). -/
  anguloPorPressao : Nat
  /-- Has a wicket ("porta de homem") that meets the requirements of the regulation. -/
  portaDeHomemConforme : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 54 n.º 3 (vigor 2020-08-01). Doors that do not count as usable exits: a) revolving or
sliding doors without a motor; b) motorised doors and access-control obstacles, unless on failure they open by
themselves over the full width or can be pushed open, turning at least 90°. -/
def excluidoDaContagem (v : Vao) : Bool :=
  ((v.giratoria || v.deslizante) && !v.motorizada) ||
  ((v.motorizada || v.controloDeAcesso) && !(v.abreSozinhaNaFalha || decide (90 ≤ v.anguloPorPressao)))

/-- Source: Portaria 1532/2008 [anexo] art. 54 n.os 3, 4 (vigor 2020-08-01). Whether the opening provides one usable exit. A
sliding door that does not count may still provide one through its compliant wicket. -/
def contaComoSaida (v : Vao) : Bool :=
  !excluidoDaContagem v || (v.deslizante && v.portaDeHomemConforme)

/-- Source: Portaria 1532/2008 [anexo] art. 54 n.os 1, 2 (vigor 2020-08-01). Minimum number of exits of a place with `efectivo`
people: quadro XXIX for buildings and covered venues, except utilizações-tipo I and II (no general criterion, `none`);
quadro XXX in the open air. The tables are missing from the DB text and are parameters. -/
def saidasMinimas (quadroXXIX quadroXXX : Nat → Nat) (arLivre : Bool) (u : UT) (efectivo : Nat) : Option Nat :=
  if arLivre then some (quadroXXX efectivo)
  else if u = .I ∨ u = .II then none
  else some (quadroXXIX efectivo)

/-- Source: Portaria 1532/2008 [anexo] art. 54 (vigor 2020-08-01). A place has enough exits when the openings that count reach the
minimum, if there is one. -/
def saidasSuficientes (quadroXXIX quadroXXX : Nat → Nat) (arLivre : Bool) (u : UT) (efectivo : Nat)
    (vaos : List Vao) : Bool :=
  match saidasMinimas quadroXXIX quadroXXX arLivre u efectivo with
  | none => true
  | some m => decide (m ≤ vaos.countP contaComoSaida)

/-- Source: Portaria 1532/2008 [anexo] art. 54 n.º 5 (vigor 2020-08-01). Exits of itinerant venues, tents and inflatables may be
fitted with light elements if these let people move freely while the public is there. -/
def elementosLevesAdmitidos (itineranteTendaOuInsuflavel circulacaoLivreComPublico : Bool) : Bool :=
  itineranteTendaOuInsuflavel && circulacaoLivreComPublico

/-! ## Art. 55 — distribution of exits -/

/-- Source: Portaria 1532/2008 [anexo] art. 55 n.º 1 (vigor 1900-01-01). The occupancy is shared among the exits in proportion to
their capacities: `quota` is the share of an exit of capacity `cap` out of `total` (exact, without rounding). -/
def quotaProporcional (efectivo cap total quota : Nat) : Prop := quota * total = efectivo * cap

/-- Source: Portaria 1532/2008 [anexo] art. 55 n.º 3 (vigor 1900-01-01). Covered and closed space whose floor is not horizontal, with
more than 12 rows: at least half of the evacuation capacity required must be below the mean level of the floor. -/
def saidasAbaixoDoNivelMedio (cobertoFechado pavimentoHorizontal : Bool) (filas exigida abaixo : Nat) : Bool :=
  exige (cobertoFechado && !pavimentoHorizontal && decide (12 < filas)) (decide (exigida ≤ 2 * abaixo))

/-- Source: Portaria 1532/2008 [anexo] art. 55 n.os 1, 2, 3 (vigor 1900-01-01). Exits must be distinct, placed for rapid evacuation
with few dead ends, apart from each other around the perimeter so that a fire does not block them together, and follow
n.º 3. The first three facts are judgments. -/
def distribuicaoConforme (distintas evacuacaoRapida afastadasNoPerimetro cobertoFechado pavimentoHorizontal : Bool)
    (filas exigida abaixo : Nat) : Bool :=
  distintas && evacuacaoRapida && afastadasNoPerimetro &&
  saidasAbaixoDoNivelMedio cobertoFechado pavimentoHorizontal filas exigida abaixo

/-! ## Art. 56 — width of exits and evacuation paths -/

/-- Exit or evacuation path. -/
inductive Elemento where
  | saida | caminho
  deriving DecidableEq, Repr

/-- A space inside a building, for n.os 2 to 4. -/
structure Espaco where
  efectivo : Nat
  risco : Risco
  habitacao : Bool
  /-- The exit uses a door of standard width below 1 UP. -/
  portaNormalizadaInferior1UP : Bool
  abaixoDoNivelDeSaida : Bool
  acimaDoPlanoDeReferencia : Bool
  /-- Height of the building, mm. -/
  altura : Nat
  /-- People whose evacuation in beds is foreseeable. -/
  pessoasEmCamas : Nat
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 56 n.º 2 (vigor 2020-08-01). Exits need at least 2 UP from 200 people in rooms of
buildings and from 600 people in permanent open-air venues. Result in mm (0: nothing required here). -/
def minimoSaida2 (arLivre : Bool) (efectivo : Nat) : Nat :=
  if (if arLivre then 600 else 200) ≤ efectivo then upMm 2 else 0

/-- Source: Portaria 1532/2008 [anexo] art. 56 n.º 4 a) (vigor 2020-08-01). Exits of rooms of risk A with fewer than 20 people, or
of dwellings, that use standard doors narrower than 1 UP do not follow the table. -/
def foraDoQuadro (el : Elemento) (e : Espaco) : Bool :=
  el == .saida && ((e.risco == .A && decide (e.efectivo < 20)) || e.habitacao) && e.portaNormalizadaInferior1UP

/-- Source: Portaria 1532/2008 [anexo] art. 56 n.º 4 b) (vigor 2020-08-01). More than 50 people on floors below the exit level, or
above the reference plane in buildings higher than 28 m: at least 2 UP. -/
def minimo4b (e : Espaco) : Nat :=
  if 50 < e.efectivo ∧
      (e.abaixoDoNivelDeSaida = true ∨ (e.acimaDoPlanoDeReferencia = true ∧ 28000 < e.altura))
  then upMm 2 else 0

/-- Source: Portaria 1532/2008 [anexo] art. 56 n.º 4 c) (vigor 2020-08-01). Rooms of risk D where people may be evacuated in
beds: at least 2 UP, reducible to 1,1 m if they are fewer than three. -/
def minimo4c (e : Espaco) : Nat :=
  if e.risco = .D ∧ 0 < e.pessoasEmCamas then (if e.pessoasEmCamas < 3 then 1100 else upMm 2) else 0

/-- Source: Portaria 1532/2008 [anexo] art. 56 n.os 2, 3, 4 (vigor 2020-08-01). Minimum width in mm inside buildings: the 2 UP of
n.º 2 for exits, and quadro XXXI (parameter, in UP) with its three exceptions. -/
def larguraMinimaEdificio (quadroXXXI : Nat → Nat) (el : Elemento) (e : Espaco) : Nat :=
  let n2 := if el = .saida then minimoSaida2 false e.efectivo else 0
  let n3 := if foraDoQuadro el e then 0 else max (upMm (quadroXXXI e.efectivo)) (max (minimo4b e) (minimo4c e))
  max n2 n3

/-- Source: Portaria 1532/2008 [anexo] art. 56 n.os 2, 5 (vigor 2020-08-01). Minimum width in mm in permanent open-air venues: the
2 UP of n.º 2 for exits and quadro XXXII (parameter, in UP). -/
def larguraMinimaArLivre (quadroXXXII : Nat → Nat) (el : Elemento) (efectivo : Nat) : Nat :=
  max (if el = .saida then minimoSaida2 true efectivo else 0) (upMm (quadroXXXII efectivo))

/-- Source: Portaria 1532/2008 [anexo] art. 56 n.os 1, 6 (vigor 2020-08-01). Whether a clear width `w` meets the minimum `m`. The
width must be clear up to 2 m above the floor or steps. Where a door wider than 1 UP is crossed, 5 % less is accepted. -/
def larguraAceite (naPorta : Bool) (w m alturaLivre : Nat) : Bool :=
  decide (2000 ≤ alturaLivre) &&
  (if naPorta && decide (upMm 1 < w) then decide (95 * m ≤ 100 * w) else decide (m ≤ w))

/-- A door required to have 2 UP is accepted from 1,33 m. -/
theorem porta_2UP (w : Nat) : larguraAceite true w (upMm 2) 2000 = true ↔ 1330 ≤ w := by
  simp only [larguraAceite, upMm]
  by_cases h : 900 < w <;> simp [h] <;> omega

/-- The 5 % tolerance never helps a door that only needs 1 UP: it starts above that width. -/
theorem tolerancia_sem_efeito_1UP (w h : Nat) :
    larguraAceite true w (upMm 1) h = larguraAceite false w (upMm 1) h := by
  simp only [larguraAceite, upMm]
  by_cases hw : 900 < w
  · have h1 : 900 ≤ w := by omega
    have h2 : 95 * 900 ≤ 100 * w := by omega
    simp [hw, h1, h2]
  · simp [hw]

/-- The reduction to 1,1 m for one or two people in beds does not reach exits of rooms with 200 or more people: n.º 4 is
an exception to the table of n.º 3, not to n.º 2. -/
theorem reducao_camas_nao_afasta_n2 (q : Nat → Nat) (e : Espaco) (h : 200 ≤ e.efectivo) :
    upMm 2 ≤ larguraMinimaEdificio q .saida e := by
  simp only [larguraMinimaEdificio, minimoSaida2]
  simp [h]
  omega

/-! ## Art. 57 — distances inside rooms -/

/-- Outcome of n.º 2 for a point of a room. -/
inductive Limite where
  /-- Maximum distance in mm. -/
  | maximo (mm : Nat)
  /-- The article sets no maximum. -/
  | semLimite
  /-- The article refers to the specific conditions of title VIII. -/
  | tituloVIII
  deriving DecidableEq, Repr

/-- Applies a change to the maximum, if there is one. -/
def Limite.map (f : Nat → Nat) : Limite → Limite
  | .maximo d => .maximo (f d)
  | l => l

/-- Source: Portaria 1532/2008 [anexo] art. 57 n.º 2 (vigor 2020-08-01). Maximum distance to the nearest exit to the outside or to a
protected route. a) 15 m at a dead end, except buildings of utilização-tipo I of the 1st category and what title VIII says for II
and XII; b) 30 m with access to distinct exits, except II, VIII, X and XII (title VIII); c) in utilização-tipo I of the 2nd to 4th categories
those distances count only in the common horizontal circulations. -/
def distancia2 (u : UT) (c : Cat) (impasse circulacaoComum : Bool) : Limite :=
  if u = .I ∧ c ≠ .c1 ∧ circulacaoComum = false then .semLimite
  else if impasse then
    if u = .I ∧ c = .c1 then .semLimite
    else if u = .II ∨ u = .XII then .tituloVIII
    else .maximo 15000
  else if u = .II ∨ u = .VIII ∨ u = .X ∨ u = .XII then .tituloVIII
  else .maximo 30000

/-- Place where the distance is measured. -/
inductive Local57 where
  /-- In a building. Area in cm²; the flag says it is covered, open-plan ("amplo"), on the floor of the reference plane, with
  direct exits to the outside. -/
  | edificio (area : Nat) (amploNoPlanoComSaidasDirectas : Bool)
  | arLivrePermanente
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 57 n.os 2, 3, 4 (vigor 2020-08-01). The distance admitted: large covered rooms of more than
800 m² on the reference floor with direct exits may add 50 % to the distance of b); permanent open-air venues may double those of
n.º 2. -/
def distanciaMaxima (l : Local57) (u : UT) (c : Cat) (impasse circulacaoComum : Bool) : Limite :=
  let d := distancia2 u c impasse circulacaoComum
  match l with
  | .edificio area amplo =>
      if amplo = true ∧ 800 * 10000 < area ∧ impasse = false then d.map (fun x => x * 3 / 2) else d
  | .arLivrePermanente => d.map (fun x => 2 * x)

/-- Finding that depends on the reading. Taking each alínea alone, inside a dwelling (not in common
circulations) the 2nd to 4th categories have no maximum distance at all, and the 1st, the lowest
risk, has none at a dead end but has the 30 m of b) at points with access to distinct exits. No
defect if the exception of a) takes the 1st category out of the whole rule. -/
theorem habitacao_1a_categoria_limite_invertido :
    (∀ c impasse, c ≠ .c1 → distancia2 .I c impasse false = .semLimite) ∧
    distancia2 .I .c1 true false = .semLimite ∧
    distancia2 .I .c1 false false = .maximo 30000 := by
  refine ⟨?_, by decide, by decide⟩
  intro c i h
  cases c <;> cases i <;> first | exact absurd rfl h | decide

/-! ## Art. 59 — rooms of risk B and E -/

/-- Source: Portaria 1532/2008 [anexo] art. 59 n.os 1, 2 (vigor 2020-08-01). Furniture must leave the routes to the exits clearly laid
out, and furniture and equipment near those routes must be fixed to the floor or walls unless heavy or stable enough not to be
dragged or knocked over. -/
def mobiliarioConforme (percursosDelineados estabilidadeSuficiente fixado : Bool) : Bool :=
  percursosDelineados && (estabilidadeSuficiente || fixado)

/-- Source: Portaria 1532/2008 [anexo] art. 59 n.º 3 (vigor 2020-08-01). Large covered spaces where the horizontal paths cannot be bounded by
walls, partitions or fixed furniture (`semDelimitacao`) must mark them clearly: utilização-tipo II with any area; III, VI, VII, VIII, X, XI,
XII above 800 m²; IX above 800 m², except spaces only for sport. Area in cm². -/
def exigeEvidenciar (u : UT) (area : Nat) (soDesporto semDelimitacao : Bool) : Bool :=
  semDelimitacao && match u with
    | .II => true
    | .III | .VI | .VII | .VIII | .X | .XI | .XII => decide (800 * 10000 < area)
    | .IX => decide (800 * 10000 < area) && !soDesporto
    | .I | .IV | .V => false

/-- Source: Portaria 1532/2008 [anexo] art. 59 n.º 3 (vigor 2020-08-01). A marked path must be clearly shown and have a width, counted in
whole UP, adequate to the people it serves (`upNecessarias`). -/
def caminhoEvidenciado (claro : Bool) (largura upNecessarias : Nat) : Bool :=
  claro && decide (upNecessarias ≤ ups largura)

/-- Tables of a room: fixed, with the spacing between them in mm, or loose, with the sum of their areas in cm². -/
inductive Mesas where
  | fixas (espacamento : Nat)
  | soltas (somaDasAreas : Nat)
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 59 n.º 4 (vigor 2020-08-01). Closed and covered rooms of risk B with tables, where the table zone is
larger than 50 m²: fixed tables at least 1,5 m apart; loose tables covering at most 25 % of the zone. -/
def mesasConformes (r : Risco) (fechadoECoberto : Bool) (zona : Nat) (m : Mesas) : Bool :=
  exige (r == .B && fechadoECoberto && decide (50 * 10000 < zona)) <|
    match m with
    | .fixas s => decide (1500 ≤ s)
    | .soltas a => decide (100 * a ≤ 25 * zona)

/-- Source: Portaria 1532/2008 [anexo] art. 59 n.º 6 (vigor 2020-08-01). Rooms of risk B with events: space for the equipment and ducts for its
cables; if the event makes the public follow a set route, one-way where possible. -/
def eventosConformes (espacoEquipamentosEDuctos percursoObrigatorio sentidoUnicoPossivel sentidoUnico : Bool) : Bool :=
  espacoEquipamentosEDuctos && exige (percursoObrigatorio && sentidoUnicoPossivel) sentidoUnico

/-! ## Art. 60 — rooms of risk D -/

/-- Where an exit of a room of risk D leads. -/
inductive Destino where
  | viaProtegida
  | exterior
  | outraVia
  /-- To another room of risk D, whose exit leads to `seguinte`. -/
  | outroLocalD (seguinte : Destino)
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 60 n.º 2 (vigor 1900-01-01). Exits of rooms of risk D lead to a protected route or outside, directly or
through one other room of risk D. -/
def saidaDConforme : Destino → Bool
  | .viaProtegida | .exterior => true
  | .outroLocalD .viaProtegida | .outroLocalD .exterior => true
  | _ => false

/-- Source: Portaria 1532/2008 [anexo] art. 60 n.º 3 (vigor 1900-01-01). Spaces of utilizações-tipo VI or IX need places reserved for spectators with
reduced mobility or reaction when the building has more than 1 000 people or the open-air venue more than 15 000. -/
def exigeLugaresReservados (u : UT) (arLivre : Bool) (efectivo : Nat) : Bool :=
  (u == .VI || u == .IX) && decide ((if arLivre then 15000 else 1000) < efectivo)

/-- Source: Portaria 1532/2008 [anexo] art. 60 n.os 1, 3 (vigor 1900-01-01). Those places need paths fit for rooms of risk D, direct access to
them where possible, and a seat for a companion next to each place. -/
def lugaresReservadosConformes (caminhosParaRiscoD acessoDirectoPossivel acessoDirecto : Bool)
    (lugares lugaresComAcompanhante : Nat) : Bool :=
  caminhosParaRiscoD && exige acessoDirectoPossivel acessoDirecto && decide (lugares ≤ lugaresComAcompanhante)

/-! ## Art. 61 — horizontal evacuation routes -/

/-- A point of a horizontal evacuation route. -/
structure PontoVia where
  impasse : Bool
  serveD : Bool
  serveE : Bool
  /-- Height of the floor relative to the reference plane, mm (negative: below). -/
  alturaPiso : Int
  ut : UT
  exterior : Bool
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 61 n.os 2, 3, 4 (vigor 2020-08-01). Maximum distance in mm along the axis of the route to an exit to the
outside or to a protected vertical route. Dead end: 10 m if the route serves rooms of risk D or E, else 15 m. Otherwise 30 m, reduced to 20 m
above 28 m, below the reference plane (not in utilização-tipo II) and where it serves risk D. Outdoor routes: double. -/
def distanciaVia (p : PontoVia) : Nat :=
  let d :=
    if p.impasse then (if p.serveD || p.serveE then 10000 else 15000)
    else if 28000 < p.alturaPiso ∨ (p.alturaPiso < 0 ∧ p.ut ≠ .II) ∨ p.serveD = true then 20000
    else 30000
  if p.exterior then 2 * d else d

/-- Source: Portaria 1532/2008 [anexo] art. 61 n.º 1 (vigor 2020-08-01). A horizontal route must lead, directly or through fire lobbies, to a vertical
route or outside. -/
def viaConduz (aViaVertical aoExterior : Bool) : Bool := aViaVertical || aoExterior

/-- Source: Portaria 1532/2008 [anexo] art. 61 n.º 5 (vigor 2020-08-01). Minimum width in UP of a horizontal route or stretch: quadros XXXI and XXXII
(parameters) applied to the occupancy of the rooms it serves, except in utilizações-tipo I and II (`none`). Occupancy is assigned by
proximity to the exits. -/
def larguraVia (quadroXXXI quadroXXXII : Nat → Nat) (arLivre : Bool) (u : UT) (efectivoServido : Nat) : Option Nat :=
  if u = .I ∨ u = .II then none
  else some (if arLivre then quadroXXXII efectivoServido else quadroXXXI efectivoServido)

/-- Source: Portaria 1532/2008 [anexo] art. 61 n.º 6 (vigor 2020-08-01). Users for the stretch linking vertical routes to the exits to the outside:
the larger of those coming from the exit floor and those counted for the vertical routes it serves. The two are not added. -/
def utilizadoresLigacao (doPisoDeSaida dasViasVerticais : Nat) : Nat := max doPisoDeSaida dasViasVerticais

/-- Source: Portaria 1532/2008 [anexo] art. 61 n.os 7, 8 (vigor 2020-08-01). A route of varying width, given towards the exit: its UP are those of the
narrowest point, and the width may only grow. -/
def upDaVia (larguras : List Nat) : Nat := ups (larguras.min?.getD 0)

/-- Source: Portaria 1532/2008 [anexo] art. 61 n.º 8 (vigor 2020-08-01). Widths listed towards the exit never decrease. -/
def larguraSoAumenta (larguras : List Nat) : Prop := larguras.Pairwise (· ≤ ·)

/-- A route whose width only grows is worth the UP of its first stretch, the farthest from the exit. -/
theorem up_do_primeiro_troco (w : Nat) (ws : List Nat) (h : larguraSoAumenta (w :: ws)) : upDaVia (w :: ws) = ups w := by
  have h1 : ∀ x ∈ ws, w ≤ x := (List.pairwise_cons.mp h).1
  have aux : ∀ (l : List Nat) (a : Nat), (∀ x ∈ l, a ≤ x) → l.foldl min a = a := by
    intro l
    induction l with
    | nil => intros; rfl
    | cons b t ih =>
      intro a ha
      have hb : min a b = a := Nat.min_eq_left (ha b (by simp))
      simp only [List.foldl_cons, hb]
      exact ih a (fun x hx => ha x (by simp [hx]))
  simp [upDaVia, List.min?, aux ws w h1]

/-- Source: Portaria 1532/2008 [anexo] art. 61 n.os 9, 10 (vigor 2020-08-01). Decoration, advertising, equipment and safety signs are allowed in
routes of more than 1 UP if firmly fixed, if they take at most 0,1 m from the minimum width and if nothing can catch clothes or objects. -/
def elementosNaVia (upVia reducao : Nat) (solidamenteFixados salienciasPerigosas : Bool) : Bool :=
  decide (1 < upVia) && solidamenteFixados && decide (reducao ≤ 100) && !salienciasPerigosas

/-- Source: Portaria 1532/2008 [anexo] art. 61 n.º 11 (vigor 2020-08-01). Continuous elements along the whole route, at most 1,1 m high, may
narrow it on each side by 0,05 m (1 UP) or 0,10 m (more than 1 UP). -/
def elementosContinuos (upVia alturaElemento reducaoPorLado : Nat) : Bool :=
  decide (alturaElemento ≤ 1100) && decide (reducaoPorLado ≤ if upVia ≤ 1 then 50 else 100)

/-- How a change of level is overcome: a ramp that meets the regulation, or `n` equal steps with risers of `espelho` mm. -/
inductive Desnivel where
  | rampa (conforme : Bool)
  | degraus (n espelho : Nat)
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 61 n.º 12 (vigor 2020-08-01). Changes of level lie more than 1 m from any exit and are overcome by a
ramp or, exceptionally, if they are at least 0,30 m and the route does not serve risk D, by equal steps with risers of at least 0,15 m. -/
def desnivelConforme (distanciaSaida altura : Nat) (serveD : Bool) : Desnivel → Bool
  | .rampa ok => decide (1000 < distanciaSaida) && ok
  | .degraus n h => decide (1000 < distanciaSaida) && decide (300 ≤ altura) && !serveD && decide (150 ≤ h) &&
      decide (n * h = altura)

/-- Source: Portaria 1532/2008 [anexo] art. 61 n.º 13 (vigor 2020-08-01). Those ramps need a non-slip surface if they serve risk D or have 3 UP or
more. -/
def rampaAntiderrapante (serveD : Bool) (upRampa : Nat) : Bool := serveD || decide (3 ≤ upRampa)

/-- A dead end never allows a longer distance than the same point with two ways out. -/
theorem impasse_nunca_mais_longo (p : PontoVia) :
    distanciaVia { p with impasse := true } ≤ distanciaVia { p with impasse := false } := by
  simp only [distanciaVia]
  repeat' split
  all_goals simp_all

/-- Two lawful steps always reach 0,30 m, and a change of level under 0,45 m leaves room for at most two. That is fewer than the three
steps that a stair flight needs, hence the exception made there for this paragraph. -/
theorem dois_degraus (n h : Nat) (hh : 150 ≤ h) : (2 ≤ n → 300 ≤ n * h) ∧ (n * h < 450 → n ≤ 2) := by
  constructor
  · intro hn; calc 300 = 2 * 150 := rfl
      _ ≤ n * h := Nat.mul_le_mul hn hh
  · intro hl
    apply Classical.byContradiction
    intro hn
    have : 3 * 150 ≤ n * h := Nat.mul_le_mul (by omega) hh
    omega

/-! ## Art. 62 — doors -/

/-- A door on an evacuation path. -/
structure Porta where
  utilizadores : Nat
  ut : UT
  /-- Exit from rooms, utilizações-tipo or buildings. -/
  saida : Bool
  acessoViaVertical : Bool
  acessoDirectoExterior : Bool
  abreFacilmenteNoSentido : Bool
  dispensaDesbloqueamento : Bool
  sinalizacaoDoModo : Bool
  /-- n.º 4 a): psychiatric or controlled-access place, under permanent watch, with immediate opening when needed. -/
  vigiadaComAberturaAssegurada : Bool
  /-- n.º 4 b): use outside emergencies may harm the control of the space, and the door has signed automatic and manual controls
  that open it at once. -/
  controloDeExploracaoComComando : Bool
  barraAntipanico : Bool
  /-- n.º 8 a): kept open during occupation and without automatic closing on fire. -/
  mantidaAberta : Bool
  /-- n.º 8 b): no latch or lock, opens by simple pressure. -/
  semTrinco : Bool
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 62 n.os 1, 3, 4 (vigor 2020-08-01). Doors usable by more than 50 people: a) open easily in the
direction of evacuation, except exit doors of utilização-tipo I; b) need no unlocking during opening hours, except the watched places of
n.º 4 a) and, in utilizações-tipo VI to XI, the controlled doors of n.º 4 b); c) show how they work. -/
def aberturaConforme (p : Porta) : Bool :=
  exige (decide (50 < p.utilizadores)) <|
    ((p.ut == .I && p.saida) || p.abreFacilmenteNoSentido) &&
    (p.dispensaDesbloqueamento || p.vigiadaComAberturaAssegurada ||
      (([UT.VI, .VII, .VIII, .IX, .X, .XI].contains p.ut) && p.controloDeExploracaoComComando)) &&
    p.sinalizacaoDoModo

/-- Source: Portaria 1532/2008 [anexo] art. 62 n.º 2 (vigor 2020-08-01). Outside such a door that opens directly to the exterior, a path at
least as wide as the exit stays free, with no obstacle that can make people fall within 3 m. -/
def percursoExterior (p : Porta) (larguraSaida larguraPercurso distanciaPrimeiroObstaculo : Nat) : Bool :=
  exige (decide (50 < p.utilizadores) && p.acessoDirectoExterior)
    (decide (larguraSaida ≤ larguraPercurso) && decide (3000 < distanciaPrimeiroObstaculo))

/-- Source: Portaria 1532/2008 [anexo] art. 62 n.os 7, 8 (vigor 2020-08-01). Panic bars, duly signed, on exits usable by more than 200 people and on
access to vertical routes usable by more than 50, unless the door is kept open without automatic closing or has no latch. -/
def exigeBarra (p : Porta) : Bool :=
  ((p.saida && decide (200 < p.utilizadores)) || (p.acessoViaVertical && decide (50 < p.utilizadores))) &&
  !(p.mantidaAberta || p.semTrinco)

/-- Source: Portaria 1532/2008 [anexo] art. 62 n.os 5, 6 (vigor 2020-08-01). Doors on routes used to evacuate people in bed need see-through
panels at eye height. Two-leaf swing doors with evacuation both ways need them too, plus edges that do not crush hands and signs on
both sides for the right-hand leaf. -/
def visibilidadeConforme (viaParaCamas vaivemDoisSentidos transparente batentesProtegidos sinalDoisLados : Bool) : Bool :=
  exige viaParaCamas transparente && exige vaivemDoisSentidos (transparente && batentesProtegidos && sinalDoisLados)

/-- Source: Portaria 1532/2008 [anexo] art. 62 n.os 9, 10 (vigor 2020-08-01). Doors opening into evacuation routes are set back so that they do not
block the way. If that is plainly impossible, in no intermediate position may they take more than 10 % of the minimum clear width. -/
def portaSobreVia (abreParaVia recedida manifestaImpossibilidade : Bool) (larguraMinima reducaoMaxima : Nat) : Bool :=
  exige abreParaVia (recedida || (manifestaImpossibilidade && decide (10 * reducaoMaxima ≤ larguraMinima)))

/-- Source: Portaria 1532/2008 [anexo] art. 62 n.os 1, 3, 4, 7, 8, 11 (vigor 2020-08-01). Opening rule, panic bar, and opening outwards for the
aggravated rooms of risk C (`riscoCAgravado`). -/
def portaConforme (p : Porta) (riscoCAgravado abreNoSentidoDaSaida : Bool) : Bool :=
  aberturaConforme p && exige (exigeBarra p) p.barraAntipanico && exige riscoCAgravado abreNoSentidoDaSaida

/-! ## Art. 63 — fire lobbies -/

/-- Source: Portaria 1532/2008 [anexo] art. 63 n.os 1, 2 (vigor 1900-01-01). Minimum area in cm²: 3 m², doubled when the lobby can be used by more
than 50 people. -/
def areaMinimaCCF (utilizadores : Nat) : Nat := if 50 < utilizadores then 60000 else 30000

/-- Source: Portaria 1532/2008 [anexo] art. 63 n.os 1, 2 (vigor 1900-01-01). Fire lobby: minimum area, 1,2 m between doors, 2 m of headroom and 1,40 m
as smallest dimension. -/
def ccfConforme (utilizadores area entrePortas peDireito menorDimensao : Nat) : Bool :=
  decide (areaMinimaCCF utilizadores ≤ area) && decide (1200 ≤ entrePortas) && decide (2000 ≤ peDireito) &&
  decide (1400 ≤ menorDimensao)

/-- Direction in which a lobby door opens. -/
inductive SentidoPorta where
  | sentidoDaSaida | interiorDaCamara
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 63 n.º 3 (vigor 1900-01-01). As a general rule, the doors open towards the exit if the lobby is part of an
evacuation path, and into the lobby otherwise. -/
def sentidoPortasCCF (emCaminhoDeEvacuacao : Bool) : SentidoPorta :=
  if emCaminhoDeEvacuacao then .sentidoDaSaida else .interiorDaCamara

/-! ## Art. 64 — vertical evacuation routes -/

/-- Source: Portaria 1532/2008 [anexo] art. 64 n.os 1, 2 (vigor 2020-08-01). Minimum number of vertical routes: what the travel distances and specific
rules impose (`porDistancias`), and at least two in buildings higher than 28 m. -/
def viasVerticaisMinimas (altura porDistancias : Nat) : Nat :=
  max porDistancias (if 28000 < altura then 2 else 0)

/-- Source: Portaria 1532/2008 [anexo] art. 64 n.º 3 (vigor 2020-08-01). When two or more routes serving the same floors are required, the openings to
the stairs or to their fire lobbies are at least 10 m apart and linked by a common horizontal passage. -/
def acessosAfastados (viasExigidas distancia : Nat) (comunicacaoHorizontalComum : Bool) : Bool :=
  exige (decide (2 ≤ viasExigidas)) (decide (10000 ≤ distancia) && comunicacaoHorizontalComum)

/-- Source: Portaria 1532/2008 [anexo] art. 64 n.os 4, 5 (vigor 2020-08-01). Routes are continuous where possible down or up to the floor nearest the
reference plane. If one exceptionally is not, the horizontal links are simple and clear, shorter than 10 m, and as isolated and protected as the
route. -/
def continuidade (continua possivel tracadoSimples mesmaProteccao : Bool) (ligacao : Nat) : Bool :=
  continua || (!possivel && tracadoSimples && mesmaProteccao && decide (ligacao < 10000))

/-- Source: Portaria 1532/2008 [anexo] art. 64 n.os 6, 7 (vigor 2020-08-01). Routes to floors below the reference plane may not communicate directly with
those to floors above it, except in utilizações-tipo of the 1st or 2nd category on at most three floors. -/
def comunicacaoDirectaPermitida (c : Cat) (pisosOcupados : Nat) : Bool :=
  !c.alta && decide (pisosOcupados ≤ 3)

/-- Source: Portaria 1532/2008 [anexo] art. 64 n.os 8, 9 (vigor 2020-08-01). Vertical routes must be protected. This may be waived in buildings of
"pequena altura" with only one floor below the reference plane, if the route is not the only vertical route of rooms of risk B, D, E or
F. -/
def proteccaoDispensavel (pequenaAltura : Bool) (pisosAbaixo : Nat) (unicaViaDeBDEF : Bool) : Bool :=
  pequenaAltura && decide (pisosAbaixo = 1) && !unicaViaDeBDEF

/-- Source: Portaria 1532/2008 [anexo] art. 64 n.º 10 (vigor 2020-08-01). Where the regime allows a protected route to communicate with a room of risk
C, it must do so through a fire lobby. -/
def comunicacaoComRiscoC (permitida porCamaraCortaFogo : Bool) : Bool := permitida && porCamaraCortaFogo

/-- Source: Portaria 1532/2008 [anexo] art. 64 n.º 12 (vigor 2020-08-01). Users for the width at a level: the largest sum of the occupancies of two
consecutive floors among those served at that level, listed in order. -/
def utilizadoresNivel : List Nat → Nat
  | [] => 0
  | [a] => a
  | a :: b :: t => max (a + b) (utilizadoresNivel (b :: t))

/-- Source: Portaria 1532/2008 [anexo] art. 64 n.º 11 (vigor 2020-08-01). Minimum width in UP of a vertical route: 1 UP per 70 users or fraction, and at
least 2 UP in buildings higher than 28 m. It does not apply (`none`) to routes that serve only utilização-tipo I. -/
def larguraVertical (soTipoI : Bool) (altura utilizadores : Nat) : Option Nat :=
  if soTipoI then none else some (max (porFraccao utilizadores 70) (if 28000 < altura then 2 else 0))

/-- With equal floors, the width does not grow with the number of floors: two floors or two hundred give the same users. -/
theorem pisos_iguais (e n : Nat) : utilizadoresNivel (List.replicate (n + 2) e) = 2 * e := by
  induction n with
  | zero => simp [List.replicate, utilizadoresNivel]; omega
  | succ k ih =>
    have : utilizadoresNivel (List.replicate (k + 3) e) = max (e + e) (utilizadoresNivel (List.replicate (k + 2) e)) := rfl
    rw [this, ih]; omega

/-- The users counted never exceed all the people served. -/
theorem utilizadores_le_total : ∀ l : List Nat, utilizadoresNivel l ≤ l.sum
  | [] => by simp [utilizadoresNivel]
  | [a] => by simp [utilizadoresNivel]
  | a :: b :: t => by
    have ih := utilizadores_le_total (b :: t)
    simp only [utilizadoresNivel, List.sum_cons] at *
    omega

/-- The 28 m minimum of 2 UP only matters up to 70 users: above that, the rule of 1 UP per 70 already gives 2. -/
theorem minimo_2UP_so_ate_70 (h u : Nat) (hh : 28000 < h) :
    larguraVertical false h u = larguraVertical false 0 u ↔ 70 < u := by
  simp [larguraVertical, porFraccao, hh]
  omega

/-! ## Art. 65 — stairs -/

/-- Source: Portaria 1532/2008 [anexo] art. 65 n.º 1 a), b) (vigor 2020-08-01). At most two consecutive flights without a change of direction, and 3 to 25
steps per flight, except the steps allowed on horizontal routes (`desnivelDeViaHorizontal`). -/
def lancosConformes (lancosSemMudanca : Nat) (degrausPorLanco : List Nat) (desnivelDeViaHorizontal : Bool) : Bool :=
  decide (lancosSemMudanca ≤ 2) &&
  (desnivelDeViaHorizontal || degrausPorLanco.all (fun d => decide (3 ≤ d ∧ d ≤ 25)))

/-- Source: Portaria 1532/2008 [anexo] art. 65 n.º 1 (vigor 2020-08-01). Features added to those of the general building regulation (RGEU,
`conformeRGEU`): flights and steps, equal profile of the steps in each flight, and treads overlapping at least 50 mm where there is no riser. -/
def escadaConforme (conformeRGEU : Bool) (lancosSemMudanca : Nat) (degrausPorLanco : List Nat) (desnivelDeViaHorizontal
    perfilIgual temEspelho : Bool) (sobreposicao : Nat) : Bool :=
  conformeRGEU && lancosConformes lancosSemMudanca degrausPorLanco desnivelDeViaHorizontal && perfilIgual &&
  (temEspelho || decide (50 ≤ sobreposicao))

/-- Line along which the distance on landings is measured. -/
inductive LinhaMedicao where
  | eixo
  | meioMetroDaFaceInterior
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 65 n.º 2 (vigor 2020-08-01). On landings the distance is measured on the axis for stairs of 1 UP and 0,5 m from
the inner face for wider ones. -/
def linhaPatamar (upEscada : Nat) : LinhaMedicao := if upEscada ≤ 1 then .eixo else .meioMetroDaFaceInterior

/-- Source: Portaria 1532/2008 [anexo] art. 65 n.º 2 (vigor 2020-08-01). That distance is at least 1 m. -/
def patamarEscada (distancia : Nat) : Bool := decide (1000 ≤ distancia)

/-- Source: Portaria 1532/2008 [anexo] art. 65 n.º 3 (vigor 2020-08-01). Curved stairs: constant slope, treads at least 0,28 m wide measured 0,6 m from the
inner face, and at most 0,42 m at the outer face. -/
def escadaCurva (decliveConstante : Bool) (cobertorA600 cobertorExterior : Nat) : Bool :=
  decliveConstante && decide (280 ≤ cobertorA600) && decide (cobertorExterior ≤ 420)

/-- Source: Portaria 1532/2008 [anexo] art. 65 n.º 4 (vigor 2020-08-01). A curved stair narrower than 2 UP is admitted only if it links exactly two floors, both
above the reference plane, does not serve rooms of risk D or E, and another vertical route that meets the article serves those floors. -/
def curvaEstreitaAdmitida (pisosLigados : Nat) (acimaDoPlano serveDouE outraViaConforme : Bool) : Bool :=
  decide (pisosLigados = 2) && acimaDoPlano && !serveDouE && outraViaConforme

/-- Source: Portaria 1532/2008 [anexo] art. 65 n.os 5, 6, 7 (vigor 2020-08-01). Minimum number of handrails of a stair of `n` UP: one (outer face on curved
stairs), both sides from 3 UP, and above 5 UP enough intermediate ones that two successive handrails are at most 5 UP apart. -/
def corrimaosMinimos (n : Nat) : Nat := if n < 3 then 1 else if n ≤ 5 then 2 else porFraccao n 5 + 1

/-- Source: Portaria 1532/2008 [anexo] art. 65 n.º 6 (vigor 2020-08-01). Steps need a non-slip surface from 3 UP. -/
def degrausAntiderrapantes (n : Nat) : Bool := decide (3 ≤ n)

/-- With the handrails required above 5 UP, the gaps of at most 5 UP cover the whole width, and one handrail fewer would not. -/
theorem corrimaos_exactos (n : Nat) (h : 5 < n) :
    n ≤ 5 * (corrimaosMinimos n - 1) ∧ 5 * (corrimaosMinimos n - 2) < n := by
  unfold corrimaosMinimos porFraccao
  split
  · omega
  · split <;> omega

/-- The two tread limits bound the width of a curved stair by its inner radius. In concentric stairs the tread grows in proportion to the radius
(`hp`); then a stair of width `w` and inner radius `r` (mm) needs `2w ≤ r + 1800`. -/
theorem largura_escada_curva (r w c1 c2 : Nat) (ok : escadaCurva true c1 c2 = true)
    (hp : c1 * (r + w) = c2 * (r + 600)) : 2 * w ≤ r + 1800 := by
  simp [escadaCurva] at ok
  have h1 : 280 * (r + w) ≤ c1 * (r + w) := Nat.mul_le_mul_right _ ok.1
  have h2 : c2 * (r + 600) ≤ 420 * (r + 600) := Nat.mul_le_mul_right _ ok.2
  omega

/-- So a curved stair of 2 UP or more needs an inner radius of at least 1 m, while one of 1 UP fits any radius under this bound. -/
theorem raio_minimo_2UP (r w c1 c2 : Nat) (ok : escadaCurva true c1 c2 = true)
    (hp : c1 * (r + w) = c2 * (r + 600)) (hw : upMm 2 ≤ w) : 1000 ≤ r := by
  have := largura_escada_curva r w c1 c2 ok hp
  simp only [upMm] at hw
  omega

/-! ## Art. 66 — ramps, escalators and moving walkways -/

/-- Source: Portaria 1532/2008 [anexo] art. 66 n.º 1 (vigor 1900-01-01). Ramps of vertical routes: slope at most 10 %, or 6 % if people with reduced mobility may
use them (per mille); at least 2 m on landings, measured on the axis for 1 UP and 0,5 m from the inner face for wider ones; non-slip
floor. -/
def rampaConforme (mobilidadeCondicionada : Bool) (declive patamar : Nat) (antiderrapante : Bool) : Bool :=
  decide (declive ≤ if mobilidadeCondicionada then 60 else 100) && decide (2000 ≤ patamar) && antiderrapante

/-- Escalator or moving walkway on an evacuation route. -/
structure Mecanica where
  /-- Escalator (`true`) or walkway. -/
  escada : Bool
  operaNoSentidoDaSaida : Bool
  paragemNosDoisTopos : Bool
  /-- Distance on landings along the axis, mm. -/
  patamar : Nat
  ups : Nat
  lancosSemMudanca : Nat
  degrausPorLanco : List Nat
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 66 n.os 2, 3, 4, 5 (vigor 1900-01-01). Escalators and walkways are allowed on vertical routes if the floors have other
vertical routes with at least 70 % of the capacity required, they run towards the exit, have signed and easy stop controls at both ends, at least 5 m of
landing (3 m for 1 UP) and, for escalators, the limits on flights and steps set for stairs. -/
def mecanicaPermitida (m : Mecanica) (outrasVias exigida : Nat) : Bool :=
  decide (70 * exigida ≤ 100 * outrasVias) && m.operaNoSentidoDaSaida && m.paragemNosDoisTopos &&
  decide ((if m.ups ≤ 1 then 3000 else 5000) ≤ m.patamar) &&
  exige m.escada (lancosConformes m.lancosSemMudanca m.degrausPorLanco false)

/-! ## Art. 67 — guards -/

/-- Source: Portaria 1532/2008 [anexo] art. 67 n.os 1, 2, 3 (vigor 2020-08-01). Guards of raised evacuation routes and accessible terraces: the height of quadro
XXXIII (missing from the DB text, parameter `alturaMinima`), measured from the floor or the nosing of the steps; on raised stairs, continuous at least
between risers and treads; where not continuous, uprights at most 0,12 m apart. -/
def guardaConforme (alturaMinima altura : Nat) (escada continuaEntreEspelhosECobertores descontinua : Bool)
    (entrePrumos : Nat) : Bool :=
  decide (alturaMinima ≤ altura) && exige escada continuaEntreEspelhosECobertores &&
  exige descontinua (decide (entrePrumos ≤ 120))

/-! ## Art. 68 — refuge zones -/

/-- Source: Portaria 1532/2008 [anexo] art. 68 n.º 1 (vigor 2020-08-01). Refuge zones are required in buildings "de muito grande altura" and in
utilizações-tipo of the 4th category, or III of the 3rd, that occupy floors higher than 28 m (`pisoMaisAlto`, mm). -/
def exigeRefugio (muitoGrandeAltura : Bool) (u : UT) (c : Cat) (pisoMaisAlto : Nat) : Bool :=
  muitoGrandeAltura || ((c == .c4 || (u == .III && c == .c3)) && decide (28000 < pisoMaisAlto))

/-- Number of floors lower than 28 m, in a list of floor heights (mm) from the reference plane up. -/
def pisosAbaixo28 (hs : List Nat) : Nat := (hs.filter (fun h => decide (h < 28000))).length

/-- Source: Portaria 1532/2008 [anexo] art. 68 n.º 1 a) (vigor 2020-08-01). Positions (from 0) of the floors with a refuge zone: the floor immediately below 28 m
and every tenth floor above it. `hs` lists the floor heights from the reference plane up. -/
def pisosComRefugio (hs : List Nat) : List Nat :=
  (List.range hs.length).filter (fun i => decide (pisosAbaixo28 hs ≤ i + 1 ∧ (i + 1 - pisosAbaixo28 hs) % 10 = 0))

/-- Source: Portaria 1532/2008 [anexo] art. 68 n.º 1 b) to e) (vigor 2020-08-01). Equipment of a refuge zone: walls as resistant as those of horizontal
routes; lobby access to a protected vertical route and to a firefighters' lift, both leading straight outside at the reference plane; first and
second intervention means; emergency link to the security post and direct link to the public telephone network. -/
structure MeiosRefugio where
  paredesComoViaHorizontal : Bool
  ccfParaViaProtegidaEElevador : Bool
  primeiraESegundaIntervencao : Bool
  comunicacoes : Bool
  deriving Repr

/-- All the means of n.º 1 b) to e) are present. -/
def MeiosRefugio.completos (m : MeiosRefugio) : Bool :=
  m.paredesComoViaHorizontal && m.ccfParaViaProtegidaEElevador && m.primeiraESegundaIntervencao && m.comunicacoes

/-- Source: Portaria 1532/2008 [anexo] art. 68 n.º 3 (vigor 2020-08-01). Minimum area in cm²: 0,2 m² per person of the places served. -/
def areaRefugio (efectivoServido : Nat) : Nat := 2000 * efectivoServido

/-- Source: Portaria 1532/2008 [anexo] art. 68 n.º 2 (vigor 2020-08-01). An open-air refuge zone must hold its occupants more than 8 m from any open gap in adjoining
walls, or those gaps must be protected with E 30 elements up to 4 m above its floor. -/
def arLivreAdmitido (distanciaVaos alturaProtegidaE30 : Nat) : Bool :=
  decide (8000 < distanciaVaos) || decide (4000 ≤ alturaProtegidaE30)

/-- Source: Portaria 1532/2008 [anexo] art. 68 n.os 1, 2, 3 (vigor 2020-08-01). A refuge zone complies when it has all the means, enough area and, if in the open
air, the distance or protection of n.º 2. -/
def zonaConforme (m : MeiosRefugio) (area efectivoServido : Nat) (arLivre : Bool) (distanciaVaos alturaE30 : Nat) : Bool :=
  m.completos && decide (areaRefugio efectivoServido ≤ area) && exige arLivre (arLivreAdmitido distanciaVaos alturaE30)

/-- Source: Portaria 1532/2008 [anexo] art. 68 n.º 4 (vigor 2020-08-01). Instead of refuge zones, each floor may have two fire compartments joined by a fire
lobby, each with the means of n.º 1 b) to e). -/
def alternativaConforme (doisCompartimentosPorPiso ligadosPorCCF : Bool) (m1 m2 : MeiosRefugio) : Bool :=
  doisCompartimentosPorPiso && ligadosPorCCF && m1.completos && m2.completos

/-- From the first refuge floor up, every floor has a refuge zone at its own level or at most nine floors below. -/
theorem refugio_a_nove_pisos (hs : List Nat) (j : Nat) (h0 : 0 < pisosAbaixo28 hs) (h1 : pisosAbaixo28 hs ≤ j + 1)
    (h2 : j < hs.length) : ∃ k ∈ pisosComRefugio hs, k ≤ j ∧ j ≤ k + 9 := by
  refine ⟨j - (j + 1 - pisosAbaixo28 hs) % 10, ?_, by omega, by omega⟩
  simp only [pisosComRefugio, List.mem_filter, List.mem_range, decide_eq_true_eq]
  omega

/-! ## Art. 70 — rooms for electrical services -/

/-- Electrical equipment, with capacity in VAh or apparent power in VA. -/
inductive EquipEletrico where
  | transformador
  | grupoGerador
  | bateria (vah : Nat)
  | ups (va : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 70 n.º 1 (vigor 1900-01-01). Power transformers, generators, batteries above 1 000 VAh and UPS units above 40 kVA must be in
rooms separated from the rest of the building with the fire classes set for rooms of risk C. -/
def exigeLocalSeparado : EquipEletrico → Bool
  | .transformador | .grupoGerador => true
  | .bateria c => decide (1000 < c)
  | .ups p => decide (40000 < p)

/-- Source: Portaria 1532/2008 [anexo] art. 70 n.º 2 (vigor 1900-01-01). Only transformers and generators may instead stand in the open air, behind physical barriers that keep
out everyone but specialised staff. -/
def arLivrePermitido (e : EquipEletrico) (barreirasFisicas : Bool) : Bool :=
  (e == .transformador || e == .grupoGerador) && barreirasFisicas

/-- Source: Portaria 1532/2008 [anexo] art. 70 n.os 1, 2, 3 (vigor 1900-01-01). Lawful installation: a separate room with the classes of risk C, or the open air where allowed;
in both cases access only for specialised technical staff and signs. -/
def instalacaoEletricaConforme (e : EquipEletrico) (localComClassesDeRiscoC aoArLivre barreirasFisicas
    acessoReservado sinalizado : Bool) : Bool :=
  exige (exigeLocalSeparado e)
    ((localComClassesDeRiscoC || (aoArLivre && arLivrePermitido e barreirasFisicas)) && acessoReservado && sinalizado)

/-! ## Art. 72 — central emergency sources -/

/-- Installations of n.º 4, by letter. -/
inductive Instalacao where
  /-- a) -/ | iluminacaoESinalizacao
  /-- b) -/ | controloDeFumo
  /-- c) -/ | retencaoDePortas
  /-- d) -/ | obturacaoDeVaos
  /-- e) -/ | pressurizacaoDeAgua
  /-- f) -/ | ascensoresDeBombeiros
  /-- g) -/ | bloqueadoresDeEscadas
  /-- h) -/ | ventilacaoLocaisEletricos
  /-- i) -/ | deteccaoEAlarme
  /-- j) -/ | comunicacoes
  /-- l) -/ | comandosExtincaoAutomatica
  /-- m) -/ | cortinasObturadoras
  /-- n) -/ | pressurizacaoInsuflaveis
  /-- o) -/ | bombagemAguasResiduais
  deriving DecidableEq, Repr

/-- Kind of central source. -/
inductive Fonte where
  | grupoGerador | baterias
  deriving DecidableEq, Repr

/-- What a source feeds: an installation of n.º 4, or something not directly involved in fire safety. -/
inductive Carga where
  | seguranca (i : Instalacao)
  | outra
  deriving DecidableEq, Repr

/-- Conditions of n.º 6 for feeding other installations. -/
structure Condicoes6 where
  fontesCentrais : Nat
  /-- b) If one fails, the others can feed the fire-safety installations as n.º 3 requires. -/
  restantesChegam : Bool
  /-- c) Any source can feed them. -/
  alimentacaoIndistinta : Bool
  /-- d) The failure of one does not affect the others. -/
  avariaNaoSePropaga : Bool
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 72 n.º 6 (vigor 2020-08-01). All four conditions together, starting with more than one central source. -/
def condicoes6 (c : Condicoes6) : Bool :=
  decide (1 < c.fontesCentrais) && c.restantesChegam && c.alimentacaoIndistinta && c.avariaNaoSePropaga

/-- Source: Portaria 1532/2008 [anexo] art. 72 n.os 1, 2 (vigor 2020-08-01). Central sources are required in buildings and permanent venues of the 3rd or 4th category, and in the
1st or 2nd when installations that must work in a fire are not fed by local emergency sources. -/
def exigeFonteCentral (c : Cat) (instalacoesAGarantir alimentadasPorFontesLocais : Bool) : Bool :=
  c.alta || (instalacoesAGarantir && !alimentadasPorFontesLocais)

/-- Source: Portaria 1532/2008 [anexo] art. 72 n.º 1 (vigor 2020-08-01). In the 3rd and 4th categories the sources start by themselves within 15 seconds of a failure of the
public supply. n.º 2 sets no starting time for the 1st and 2nd. -/
def arranqueConforme (c : Cat) (automatico : Bool) (segundos : Nat) : Bool :=
  exige c.alta (automatico && decide (segundos ≤ 15))

/-- Source: Portaria 1532/2008 [anexo] art. 72 n.º 3 (vigor 2020-08-01). Minimum autonomy in minutes in the worst conditions: the time of the highest fire resistance required of
the building elements, and at least one hour. -/
def autonomiaMinima (maiorResistenciaExigida : Nat) : Nat := max 60 maiorResistenciaExigida

/-- Source: Portaria 1532/2008 [anexo] art. 72 n.º 5 (vigor 2020-08-01). Installations that a central battery must feed: detection and alarm (i) and the controls of automatic
extinction (l). -/
def bateriaDeve : Instalacao → Bool
  | .deteccaoEAlarme | .comandosExtincaoAutomatica => true
  | _ => false

/-- Source: Portaria 1532/2008 [anexo] art. 72 n.os 4, 5, 6 (vigor 2020-08-01). What a central source may feed. Generators: the fourteen installations of n.º 4 and nothing
else. Batteries: those of i) and l), and those of a), b), c), d), g) if their power fits the capacity (`potenciaCompativel`). Either may feed other
installations only under n.º 6. -/
def podeAlimentar (f : Fonte) (potenciaCompativel : Bool) (c : Condicoes6) : Carga → Bool
  | .outra => condicoes6 c
  | .seguranca i => match f with
    | .grupoGerador => true
    | .baterias => bateriaDeve i || (potenciaCompativel && match i with
        | .iluminacaoESinalizacao | .controloDeFumo | .retencaoDePortas | .obturacaoDeVaos
        | .bloqueadoresDeEscadas => true
        | _ => false)

/-- Source: Portaria 1532/2008 [anexo] art. 72 n.º 7 (vigor 2020-08-01). Safety devices inside buildings fed by central sources need at least IP X5 (second digit 5 or more), except
in technical rooms that are fire compartments. -/
def ipConforme (noInterior emCompartimentoTecnicoCortaFogo : Bool) (segundoAlgarismo : Nat) : Bool :=
  exige (noInterior && !emCompartimentoTecnicoCortaFogo) (decide (5 ≤ segundoAlgarismo))

/-- Central batteries can never feed the fire pumps, the firefighters' lifts, the ventilation of electrical rooms, communications, curtains, inflatables or the
drainage pumps, whatever their capacity and even under n.º 6: where a central source must feed one of these, it has to be a generator. -/
theorem baterias_nunca (c : Condicoes6) (i : Instalacao) :
    podeAlimentar .baterias true c (.seguranca i) = false ↔
      i ∈ [.pressurizacaoDeAgua, .ascensoresDeBombeiros, .ventilacaoLocaisEletricos, .comunicacoes,
        .cortinasObturadoras, .pressurizacaoInsuflaveis, .bombagemAguasResiduais] := by
  cases i <;> simp [podeAlimentar, bateriaDeve]

/-- Art. 123 n.º 3 of the same regulation (outside this batch): "As fontes de energia de emergência que apoiam as instalações de detecção, alarme e alerta não podem servir
quaisquer outras instalações". -/
def regra123 (alimenta : Instalacao → Bool) : Prop :=
  alimenta .deteccaoEAlarme = true → ∀ i, i ≠ .deteccaoEAlarme → alimenta i = false

/-- Finding that depends on the reading: no central battery can obey both rules, since 72 n.º 5
obliges it to feed the detection and alarm system and the automatic extinction controls, and 123 n.º
3 forbids the source of the first to serve the second. No conflict if 123 n.º 3 is only about the
sources built into the alarm panel (123 n.º 2), which are other batteries. -/
theorem bateria_central_contra_123 (alimenta : Instalacao → Bool)
    (h72 : ∀ i, bateriaDeve i = true → alimenta i = true) : ¬ regra123 alimenta := by
  intro h
  have h1 := h (h72 .deteccaoEAlarme rfl) .comandosExtincaoAutomatica (by decide)
  rw [h72 .comandosExtincaoAutomatica rfl] at h1
  exact Bool.noConfusion h1

/-! ## Art. 73 — local emergency sources -/

/-- Source: Portaria 1532/2008 [anexo] art. 73 n.os 1, 2, 3 (vigor 1900-01-01). Local sources for low-power installations: sealed nickel-cadmium batteries or equivalent, with automatic
charging and regulation that keeps the charge optimal while there is mains power and, after a discharge, recharges within thirty hours, during which the installations
stay able to work; the autonomy fits the installation. -/
def fonteLocalConforme (estanqueNiCdOuEquivalente cargaERegulacaoAutomaticas cargaOptima : Bool) (horasRecarga : Nat)
    (aptasDuranteRecarga autonomiaAdequada : Bool) : Bool :=
  estanqueNiCdOuEquivalente && cargaERegulacaoAutomaticas && cargaOptima && decide (horasRecarga ≤ 30) &&
  aptasDuranteRecarga && autonomiaAdequada

/-! ## Art. 74 — generators with combustion engines -/

/-- Source: Portaria 1532/2008 [anexo] art. 74 n.os 1, 2 (vigor 1900-01-01). Inside a building the generator is not lower than the floor immediately below the reference plane (level
`cotaPisoAbaixo`) nor more than 28 m above that plane; exhaust goes outside through sealed ducts of class A1 that meet the rules on flues. Levels in mm relative to the plane. -/
def localizacaoGerador (cota cotaPisoAbaixo : Int) (escapeEstanqueA1Conforme : Bool) : Bool :=
  decide (cotaPisoAbaixo ≤ cota) && decide (cota ≤ 28000) && escapeEstanqueA1Conforme

/-- How the engine is fed, as n.º 3 distinguishes. -/
inductive Alimentacao where
  | gravidade
  | bombagemDeReservatorioNaoElevado
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 74 n.os 3, 5 (vigor 1900-01-01). Maximum fuel at the generator, in ml. Flash point below 55 °C: 15 l fed by gravity, 50 l pumped from a
tank that is not raised. From 55 °C: 500 l. Flash point in tenths of °C. -/
def combustivelMaximo (inflamacao : Int) (a : Alimentacao) : Nat :=
  if inflamacao < 550 then (match a with
    | .gravidade => 15000
    | .bombagemDeReservatorioNaoElevado => 50000)
  else 500000

/-- Source: Portaria 1532/2008 [anexo] art. 74 n.os 3, 4, 5, 7 (vigor 1900-01-01). Fuel store: within the maximum; below 55 °C and pumped, no automatic refilling; from 55 °C, only in fixed tanks;
always a retention basin at least as large as the tank and its pipes. -/
def combustivelConforme (inflamacao : Int) (a : Alimentacao) (quantidade : Nat) (abastecimentoAutomatico reservatorioFixo : Bool)
    (bacia depositoETubagens : Nat) : Bool :=
  decide (quantidade ≤ combustivelMaximo inflamacao a) &&
  exige (decide (inflamacao < 550) && a == .bombagemDeReservatorioNaoElevado) (!abastecimentoAutomatico) &&
  exige (decide (550 ≤ inflamacao)) reservatorioFixo && decide (depositoETubagens ≤ bacia)

/-- Source: Portaria 1532/2008 [anexo] art. 74 n.º 6 (vigor 1900-01-01). Tanks in the open air: more than 5 m from any building, more than 10 m from any tent or inflatable, and protected
from the weather together with the pipes. -/
def depositoArLivre (aEdificio aTendaOuInsuflavel : Nat) (protegido : Bool) : Bool :=
  decide (5000 < aEdificio) && decide (10000 < aTendaOuInsuflavel) && protegido

/-! ## Art. 76 — switchboards and emergency cut-off -/

/-- Source: Portaria 1532/2008 [anexo] art. 76 n.º 3 (vigor 1900-01-01). Rated power of a switchboard in VA: the sum of the rated powers of the protection devices of the feeders that can
supply it at the same time. Each inner list is one group of feeders that can act together; the largest sum counts. -/
def potenciaEstipulada (grupos : List (List Nat)) : Nat := (grupos.map List.sum).foldl max 0

/-- Protection of a switchboard. -/
structure Quadro where
  involucroMetalico : Bool
  /-- Equipment and enclosure pass the glow-wire test at 750 °C / 5 s. -/
  ensaioFioIncandescente : Bool
  embebidoComPortasE30 : Bool
  armarioResistenciaEquivalente : Bool
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 76 n.º 2 (vigor 1900-01-01). Switchboards in rooms of risk B, D, E or F (`some r`) and on evacuation routes (`none`). Above 45 kVA: metal enclosure, unless
equipment and enclosure pass the glow-wire test. Above 115 kVA: also set in masonry with E 30 doors, or in a cabinet of equivalent resistance. -/
def quadroConforme (localizacao : Option Risco) (va : Nat) (q : Quadro) : Bool :=
  let abrangido := match localizacao with
    | none => true
    | some r => r == .B || r == .D || r == .E || r == .F
  exige (abrangido && decide (45000 < va)) (q.involucroMetalico || q.ensaioFioIncandescente) &&
  exige (abrangido && decide (115000 < va)) (q.embebidoComPortasE30 || q.armarioResistenciaEquivalente)

/-- Source: Portaria 1532/2008 [anexo] art. 76 n.º 1 (vigor 1900-01-01). Every switchboard is in view or in a cabinet used for nothing else, with access free of obstacles, and signed when not easy to
identify. -/
def quadroAcessivel (aVistaOuArmarioProprio acessoLivre identificacaoFacil sinalizado : Bool) : Bool :=
  aVistaOuArmarioProprio && acessoLivre && (identificacaoFacil || sinalizado)

/-- Source: Portaria 1532/2008 [anexo] art. 76 n.º 4 (vigor 1900-01-01). The security post of utilizações-tipo II to XII of the 3rd and 4th categories has signed push-buttons that cut the mains and all central
emergency sources. -/
def exigeBotoneiras (u : UT) (c : Cat) : Bool := u != .I && c.alta

/-! ## Art. 77 — safety circuits -/

/-- Source: Portaria 1532/2008 [anexo] art. 77 n.os 1, 2 (vigor 2020-08-01). Circuits of the safety installations and those that rooms of risk F depend on are independent and protected so that a fault in one does not
disturb the others. Those of fire pumps and smoke-control fans (`bombaOuVentilador`) are also sized for the largest overload of the motors and protected only against short circuits. -/
def circuitoConforme (independente falhaNaoPerturbaOutros bombaOuVentilador dimensionadoParaSobrecarga
    protegidoSoContraCurtoCircuito : Bool) : Bool :=
  independente && falhaNaoPerturbaOutros &&
  exige bombaOuVentilador (dimensionadoParaSobrecarga && protegidoSoContraCurtoCircuito)

/-- Source: Portaria 1532/2008 [anexo] art. 77 n.º 4 (vigor 2020-08-01). The fire-integrity rule of n.º 3 does not apply to circuits feeding local emergency sources whose autonomy reaches the
time step of the installation, and at least one hour. Minutes. -/
def dispensaIntegridade (alimentaFonteLocal : Bool) (autonomia escalao : Nat) : Bool :=
  alimentaFonteLocal && decide (max 60 escalao ≤ autonomia)

/-- Source: Portaria 1532/2008 [anexo] art. 77 n.os 3, 4 (vigor 2020-08-01). Power and signal circuits of safety installations keep their integrity in a fire for the time needed, at least the time step of
quadro XXXIV (missing from the DB text, parameter `escalao`), unless n.º 4 applies. Minutes. -/
def integridadeConforme (escalao tempoNecessario integridade : Nat) (alimentaFonteLocal : Bool) (autonomia : Nat) : Bool :=
  dispensaIntegridade alimentaFonteLocal autonomia escalao || decide (max escalao tempoNecessario ≤ integridade)

/-! ## Arts. 80 and 83 — boiler rooms -/

/-- Source: Portaria 1532/2008 [anexo] art. 80 n.º 1 (vigor 1900-01-01). Appliances or groups of appliances burning fuel to heat rooms, water or other fluids, with total useful power above 40 kW, must be in a
central térmica, unless they serve only one dwelling. Power in W. -/
def exigeCentralTermica (fluidoCombustivel : Bool) (potencia : Nat) (soUmaHabitacao : Bool) : Bool :=
  fluidoCombustivel && decide (40000 < potencia) && !soUmaHabitacao

/-- Regime of a central térmica inside a building. -/
inductive Isolamento where
  /-- Fire-resistance classes of quadro XIV. -/
  | quadroXIV
  /-- Fire-resistance classes of quadro XV. -/
  | quadroXV
  | proibida
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 80 n.os 3, 4 (vigor 1900-01-01). Isolation from the rest of the building by total installed useful power (W): quadro XIV up to 70 kW, quadro XV up to 2 000 kW.
Above that the plant is not allowed inside buildings, except those used only for utilização-tipo XII, with quadro XV. -/
def isolamentoCentral (potencia : Nat) (edificioSoTipoXII : Bool) : Isolamento :=
  if potencia ≤ 70000 then .quadroXIV
  else if potencia ≤ 2000000 ∨ edificioSoTipoXII = true then .quadroXV
  else .proibida

/-- Source: Portaria 1532/2008 [anexo] art. 80 n.os 2, 3, 4, 5 (vigor 1900-01-01). A boiler room inside a building complies when its elements have the reaction-to-fire classes of quadro XXV for risk C, it is isolated with the classes
of the quadro that applies, it is not prohibited, access is only for specialised staff and it is signed. -/
def centralConforme (potencia : Nat) (edificioSoTipoXII reaccaoQuadroXXV cumpreQuadroXIV cumpreQuadroXV acessoReservado
    sinalizada : Bool) : Bool :=
  reaccaoQuadroXXV && acessoReservado && sinalizada &&
  match isolamentoCentral potencia edificioSoTipoXII with
  | .quadroXIV => cumpreQuadroXIV
  | .quadroXV => cumpreQuadroXV
  | .proibida => false

/-- Where the controls of the cut-off devices are. -/
structure Comandos where
  exteriorJuntoDosAcessos : Bool
  visiveisESinalizados : Bool
  noPostoDeSeguranca : Bool
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 83 n.os 1, 2, 3 (vigor 1900-01-01). Boiler rooms above 40 kW need hand-operated devices that cut electricity and fuel and stop the appliances at once, with controls outside
the room next to its entrances, visible and signed, and also in the security post if there is one. -/
def corteConforme (potencia : Nat) (corteManualElectricidadeECombustivel : Bool) (existePosto : Bool) (c : Comandos) : Bool :=
  exige (decide (40000 < potencia)) <|
    corteManualElectricidadeECombustivel && c.exteriorJuntoDosAcessos && c.visiveisESinalizados &&
    exige existePosto c.noPostoDeSeguranca

/-! ## Art. 85 — stand-alone heaters -/

/-- Where the heater is. -/
inductive LocalAparelho where
  | habitacao
  | localDeRisco (r : Risco) (efectivo : Nat)
  | viaDeEvacuacao
  deriving DecidableEq, Repr

/-- A stand-alone heater; `potencia` is the total installed power in W. -/
structure Aparelho where
  soEletrico : Bool
  resistenciasEmContactoComOAr : Bool
  potencia : Nat
  fixado : Bool
  deriving Repr

/-- Source: Portaria 1532/2008 [anexo] art. 85 n.º 1 (vigor 1900-01-01). Places where any stand-alone heater may be installed: dwellings, rooms of risk A, and rooms of risk B with fewer than 500 people. -/
def qualquerAparelho : LocalAparelho → Bool
  | .habitacao => true
  | .localDeRisco .A _ => true
  | .localDeRisco .B e => decide (e < 500)
  | _ => false

/-- Source: Portaria 1532/2008 [anexo] art. 85 n.os 1, 2, 3 (vigor 1900-01-01). Elsewhere and on evacuation routes, only electric heaters whose elements do not touch the air directly, up to 25 kW. In rooms of risk B and on
evacuation routes heaters are fixed to the wall or floor. -/
def aparelhoPermitido (l : LocalAparelho) (a : Aparelho) : Bool :=
  (qualquerAparelho l || (a.soEletrico && !a.resistenciasEmContactoComOAr && decide (a.potencia ≤ 25000))) &&
  exige (match l with
    | .localDeRisco .B _ | .viaDeEvacuacao => true
    | _ => false) a.fixado

/-- Cliff at 500 people in rooms of risk B: with one person fewer, any fixed heater is allowed, gas ones included; from 500, no heater that is not electric is. -/
theorem salto_500 (a : Aparelho) (e : Nat) (hf : a.fixado = true) (hg : a.soEletrico = false) :
    aparelhoPermitido (.localDeRisco .B e) a = true ↔ e < 500 := by
  simp [aparelhoPermitido, qualquerAparelho, exige, hf, hg]

end Law.Acts.Portaria_1532_2008.P002
