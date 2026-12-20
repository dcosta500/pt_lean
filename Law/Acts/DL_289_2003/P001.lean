import Law.Common

/-!
# Decreto-Lei n.º 289/2003 (air operators, JAR-OPS) — batch 001

## Formalized
* Art. 3 (definitions): only the definitions that contain a decidable condition: approach categories I, II, III-A,
  III-B, III-C (alíneas t-z), reduced-visibility take-off (nn), civil twilight and night (mm, hhhh), elevated heliport
  (hhh), contaminated and dry runway (qqqq, tttt), hostile environment (o, p), local flight (nnnnn), and the three
  declared-distance sums (qq, ss, tt). The other alíneas are pure vocabulary (no condition to decide).
* Art. 7 (validity / revalidation / renewal of the operator certificate), art. 12 (operator checks and 48-hour report),
  art. 31 (performance classes of aeroplanes), art. 32 (performance classes of helicopters and their restrictions),
  art. 44 (seats, belts, signs), art. 45 (cockpit door), art. 46 (passenger-information and crew intercom),
  art. 51 (over-water equipment), art. 52 (over-water distance), art. 55 (oxygen), art. 58 (warning systems),
  art. 59 (weather radar, cosmic radiation, collision avoidance), art. 60 (flight operations manual), art. 67
  (flight-recorder information), art. 70 (crew duties, alcohol, blood donation, diving), art. 81 (cabin-crew minimum),
  art. 82 (crew requirements), art. 83 (cabin chief), art. 88 (helicopter-specific operations).

## Modelling choices and readings
* Technical standards ("nos termos das normas JAR-OPS ...") are not in the articles of this batch
  (the decree reproduces them in its annex); they appear only as a Boolean fact "the equipment
  required by that standard is on board" (`... : Bool`), never decided here.
* "Versão de tipo máxima aprovada" is `passageirosTipo`; "versão aprovada" (art. 52) is a separate input.
* Art. 31: "propulsão por hélice" is read as turboprop or piston engine (not turbojet). "Turbina" is turboprop or turbojet.
* Art. 7: "válido por um ano a partir da data" — the anniversary date is taken as the last day of validity. The window
  for asking for revalidation ("no prazo mínimo de 30 dias imediatamente anteriores à data da respectiva caducidade")
  has two readings, `LeituraPrazo7`; both are kept and compared (theorem `leituras_prazo7_coincidem_sse`).
* Art. 70 n.º 2 b), c): "tenha passado um período de vinte e quatro horas" = at least 24 h elapsed. Alínea e): alcohol
  taken "dentro das oito horas anteriores" is read as strictly less than 8 h before the start of the duty period
  (exactly 8 h is allowed). Times in minutes.
* Art. 81: "um tripulante adicional por cada fracção de 50 lugares" has two readings (`Leitura81`): the literal one
  (one on top of the n.º 1 minimum, plus one per block of 50 or part thereof) and a proportional one (one per block of
  50 or part thereof, with n.º 1 as a floor). The article says nothing for aeroplanes of 19 seats or fewer.
* Art. 82 a): "maior de 18 anos" is read as at least 18 years completed (full age); the strict reading (> 18) differs
  only at exactly 18.
* Art. 88 n.º 2 f): "inferior ou igual a 3175 kg ou ... inferior ou igual a nove passageiros" is the statute's "ou":
  either limit suffices.

## Findings
* `anticolisao_buraco_15000`, `anticolisao_sem_exigencia_sse` (art. 59 n.º 3 and 4): the limits of
  the two numbers are wrong. N.º 3 is about a mass «superior a 15000 kg» or «superior a 30
  passageiros» and n.º 4 about one «inferior a 15000 kg» or «inferior a 30 passageiros», so neither
  covers exactly 15000 kg (with 19 seats or fewer) or exactly 30 seats (with 5700 kg or less). It is
  not claimed that these aeroplanes are free from the duty: both numbers refer to JAR-OPS 1.668,
  which the annex of the decree reproduces, and its a) 2) covers the equality («não ultrapasse os
  15000 kg», «não exceda os 30»).
* `prazo7_leituras_divergem` (art. 7 n.º 2): depends on the reading. The revalidation is requested
  «no prazo mínimo de 30 dias imediatamente anteriores à data da respectiva caducidade». Two
  readings, with opposite answers except at exactly 30 days:
  - a window, the last 30 days before the end («imediatamente anteriores»): then «mínimo» has no
    meaning, and a request made earlier is refused;
  - a minimum notice, at least 30 days before the end («prazo mínimo»). No defect.

## Notes (not findings)
* `classe_sem_atribuicao`: art. 31 assigns no performance class to a single-engine turbojet or to a
  large single-engine turboprop.
* `leitura_adicional_n1_nunca_vinculativo`: art. 81 n.º 1 never binds under the literal reading of
  n.º 2.

## Left out
The technical standards cited by number (JAR-OPS), the regulations "complementar", and organisational sentences
(art. 60 n.º 2, art. 83 n.º 2 and 3 are kept only as Boolean facts).
-/

namespace Law.Acts.DL_289_2003.P001
open Law

/-! ## Shared vocabulary -/

/-- Engine kind of an aeroplane. -/
inductive Propulsao | turboHelice | turboReactor | alternativo
  deriving DecidableEq, Repr

/-- Turbine engine: turboprop or turbojet. -/
def Propulsao.turbina : Propulsao → Bool
  | .turboHelice => true
  | .turboReactor => true
  | .alternativo => false

/-- An aeroplane, with the facts the statute uses: engine kind, multi-engine, approved maximum passenger version of the
type ("versão de tipo máxima aprovada") and maximum take-off mass in kg. -/
structure Aviao where
  propulsao : Propulsao
  multimotor : Bool
  passageirosTipo : Nat
  massaMaxDescolagem : Nat
  deriving DecidableEq, Repr

/-- "Versão de tipo ... superior a nove passageiros ou massa máxima à descolagem superior a 5700 kg". -/
def Aviao.grande (a : Aviao) : Bool := decide (9 < a.passageirosTipo) || decide (5700 < a.massaMaxDescolagem)

/-- Version of the type of at most nine passengers and take-off mass of at most 5700 kg. -/
def Aviao.pequeno (a : Aviao) : Bool := decide (a.passageirosTipo ≤ 9) && decide (a.massaMaxDescolagem ≤ 5700)

/-- Adds one year to a date; 29 February goes to 28 February in a non-leap year. -/
def addAno (t : Date) : Date := ⟨t.y + 1, t.m, min t.d (Date.daysInMonth (t.y + 1) t.m)⟩

/-! ## Art. 3 — definitions with a decidable content -/

/-- An instrument approach: decision height in metres (`none` = "sem altura de decisão"), runway visual range (RVR) in
metres and visibility in metres. -/
structure Aproximacao where
  alturaDecisao : Option Nat
  rvr : Nat
  visibilidade : Nat
  deriving DecidableEq, Repr

/-- Decision height absent or below `n` metres. -/
def Aproximacao.dhAbaixo (a : Aproximacao) (n : Nat) : Bool :=
  match a.alturaDecisao with
  | none => true
  | some d => decide (d < n)

/-- Source: DL 289/2003 [decreto] art. 3 alínea t) (vigor 1900-01-01). Category I: decision height not below 60 m and
visibility not below 800 m or RVR not below 550 m. -/
def categoriaI (a : Aproximacao) : Bool :=
  match a.alturaDecisao with
  | none => false
  | some d => decide (60 ≤ d) && (decide (800 ≤ a.visibilidade) || decide (550 ≤ a.rvr))

/-- Source: DL 289/2003 [decreto] art. 3 alínea u) (vigor 1900-01-01). Category II: decision height below 60 m but not
below 30 m, and RVR of at least 350 m. -/
def categoriaII (a : Aproximacao) : Bool :=
  match a.alturaDecisao with
  | none => false
  | some d => decide (30 ≤ d) && decide (d < 60) && decide (350 ≤ a.rvr)

/-- Source: DL 289/2003 [decreto] art. 3 alínea v) (vigor 1900-01-01). Category III A: decision height below 30 m or
none, and RVR of at least 200 m. -/
def categoriaIIIA (a : Aproximacao) : Bool := a.dhAbaixo 30 && decide (200 ≤ a.rvr)

/-- Source: DL 289/2003 [decreto] art. 3 alínea x) (vigor 1900-01-01). Category III B: decision height below 15 m or
none, and RVR below 200 m but not below 75 m. -/
def categoriaIIIB (a : Aproximacao) : Bool := a.dhAbaixo 15 && decide (a.rvr < 200) && decide (75 ≤ a.rvr)

/-- Source: DL 289/2003 [decreto] art. 3 alínea z) (vigor 1900-01-01). Category III C: no decision height and no limit on
RVR. -/
def categoriaIIIC (a : Aproximacao) : Bool :=
  match a.alturaDecisao with
  | none => true
  | some _ => false

/-- Source: DL 289/2003 [decreto] art. 3 alínea nn) (vigor 1900-01-01). Reduced-visibility take-off: RVR below 400 m. -/
def descolagemVisibilidadeReduzida (rvr : Nat) : Bool := decide (rvr < 400)

/-- Source: DL 289/2003 [decreto] art. 3 alínea mm) (vigor 1900-01-01). Civil twilight begins or ends when the centre of
the sun is more than 6 degrees below the horizon (`depressaoMilesimos`: depression in thousandths of a degree). -/
def limiteCrepusculoCivilUltrapassado (depressaoMilesimos : Int) : Bool := decide (6000 < depressaoMilesimos)

/-- Source: DL 289/2003 [decreto] art. 3 alínea hhhh) (vigor 1900-01-01). Night: between the end of the evening civil
twilight and the start of the morning one, or another period between sunset and sunrise set by INAC (`periodoINAC`). -/
def noite (depressaoMilesimos : Int) (periodoINAC : Bool) : Bool :=
  limiteCrepusculoCivilUltrapassado depressaoMilesimos || periodoINAC

/-- Source: DL 289/2003 [decreto] art. 3 alínea hhh) (vigor 1900-01-01). Elevated heliport: at least 3 m (300 cm) above the
surrounding surface. -/
def heliportoElevado (alturaCm : Nat) : Bool := decide (300 ≤ alturaCm)

/-- Runway surface state. Areas in square metres within the required length and width; thicknesses in millimetres of
water (or water equivalent). -/
structure PistaEstado where
  areaTotal : Nat
  areaAfetada : Nat
  aguaMm : Nat
  neveOuMistura : Nat
  gelo : Bool
  nevecompactada : Bool
  borracha : Bool
  poeiraOuTerra : Bool
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 3 alínea qqqq) (vigor 1900-01-01). Contaminated runway (the paved-runway requirement is not modelled): more than 25 %
of its area affected by at least one of: water above 3 mm, loose snow or slush above 3 mm water equivalent, ice,
compacted snow, rubber, dust or earth. -/
def pistaContaminada (p : PistaEstado) : Bool :=
  decide (p.areaTotal < 4 * p.areaAfetada) &&
    (decide (3 < p.aguaMm) || decide (3 < p.neveOuMistura) || p.gelo || p.nevecompactada || p.borracha || p.poeiraOuTerra)

/-- Source: DL 289/2003 [decreto] art. 3 alínea tttt) (vigor 1900-01-01). Dry runway: neither wet nor contaminated
(`molhada` is the fact of alínea ssss), special porous or grooved surfaces counted as dry when they brake like dry). -/
def pistaSeca (p : PistaEstado) (molhada : Bool) : Bool := !molhada && !pistaContaminada p

/-- Reasons that make an area hostile (alínea o): any one suffices. -/
structure MotivosHostil where
  terrenoInadequado : Bool
  ocupantesDesprotegidos : Bool
  buscaSalvamentoInconsistente : Bool
  zonaCongestionadaSemLocais : Bool
  riscoInaceitavelSuperficie : Bool
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 3 alínea o) (vigor 1900-01-01). Hostile environment: any of the five reasons; in
addition, for operations over water, open sea north of 45 N or south of 45 S (`latitudeMilesimos` signed, thousandths
of a degree, north positive). -/
def ambienteHostil (m : MotivosHostil) (sobreAguaAltoMar : Bool) (latitudeMilesimos : Int) : Bool :=
  m.terrenoInadequado || m.ocupantesDesprotegidos || m.buscaSalvamentoInconsistente || m.zonaCongestionadaSemLocais ||
    m.riscoInaceitavelSuperficie ||
    (sobreAguaAltoMar && (decide (45000 < latitudeMilesimos) || decide (latitudeMilesimos < -45000)))

/-- Source: DL 289/2003 [decreto] art. 3 alínea p) (vigor 1900-01-01). Non-hostile environment: not hostile per alínea o. -/
def ambienteNaoHostil (m : MotivosHostil) (sobreAguaAltoMar : Bool) (latitudeMilesimos : Int) : Bool :=
  !ambienteHostil m sobreAguaAltoMar latitudeMilesimos

/-- Source: DL 289/2003 [decreto] art. 3 alínea nnnnn) (vigor 1900-01-01). Local flight: starts and ends at the same
aerodrome without intermediate stops and, in controlled airspace, always under a single ATC unit; in uncontrolled
airspace within 50 km (30 NM) of the ARP (`raioKm` the largest distance flown from it). -/
def vooLocal (mesmoAerodromo semEscalas : Bool) (espacoControlado : Bool) (umaSoEntidadeATC : Bool) (raioKm : Nat) : Bool :=
  mesmoAerodromo && semEscalas &&
    (if espacoControlado then umaSoEntidadeATC else decide (raioKm ≤ 50))

/-- Source: DL 289/2003 [decreto] art. 3 alínea qq) (vigor 1900-01-01). Accelerate-stop distance available: take-off run
available plus stopway. -/
def distanciaAceleracaoParagem (corridaDescolagem stopway : Nat) : Nat := corridaDescolagem + stopway

/-- Source: DL 289/2003 [decreto] art. 3 alínea ss) (vigor 1900-01-01). Take-off distance available: take-off run
available plus the obstacle-free length. -/
def distanciaDisponivelDescolagem (corridaDescolagem livreObstaculos : Nat) : Nat := corridaDescolagem + livreObstaculos

/-- Source: DL 289/2003 [decreto] art. 3 alínea tt) (vigor 1900-01-01). Helicopter take-off distance available: length of
the final approach and take-off area plus the obstacle-free length. -/
def distanciaDisponivelDescolagemHeli (fato livreObstaculos : Nat) : Nat := fato + livreObstaculos

/-- Categories I, II and III A are mutually exclusive (they differ in decision height or in RVR). -/
theorem categorias_I_II_IIIA_disjuntas (a : Aproximacao) :
    ¬(categoriaI a = true ∧ categoriaII a = true) ∧ ¬(categoriaII a = true ∧ categoriaIIIA a = true) ∧
    ¬(categoriaI a = true ∧ categoriaIIIA a = true) := by
  obtain ⟨dh, rvr, vis⟩ := a
  cases dh <;> simp [categoriaI, categoriaII, categoriaIIIA, Aproximacao.dhAbaixo] <;> omega

/-- Categories III A and III B never overlap: III A needs RVR of at least 200 m, III B less than 200 m. -/
theorem categorias_IIIA_IIIB_disjuntas (a : Aproximacao) : ¬(categoriaIIIA a = true ∧ categoriaIIIB a = true) := by
  obtain ⟨dh, rvr, vis⟩ := a
  cases dh <;> simp [categoriaIIIA, categoriaIIIB, Aproximacao.dhAbaixo] <;> omega

/-- The definitions leave gaps: a precision approach with a decision height of 20 m (between 15 m and 30 m) and RVR of
150 m satisfies none of the five categories. -/
theorem aproximacao_sem_categoria :
    let a : Aproximacao := ⟨some 20, 150, 150⟩
    categoriaI a = false ∧ categoriaII a = false ∧ categoriaIIIA a = false ∧ categoriaIIIB a = false ∧
      categoriaIIIC a = false := by
  decide

/-- Hostile environment over open sea flips exactly at the 45th parallels. -/
theorem hostil_paralelo45 (m : MotivosHostil) (h : m = ⟨false, false, false, false, false⟩) :
    ambienteHostil m true 45000 = false ∧ ambienteHostil m true 45001 = true ∧
      ambienteHostil m true (-45000) = false ∧ ambienteHostil m true (-45001) = true ∧
      ambienteHostil m false 80000 = false := by
  subst h; decide

/-! ## Art. 7 — certificate of operator -/

/-- Readings of "no prazo mínimo de 30 dias imediatamente anteriores à data da respectiva caducidade". -/
inductive LeituraPrazo7
  /-- The application must be made at least 30 days before the expiry. -/
  | antecedenciaMinima
  /-- The application must be made within the 30 days immediately before the expiry. -/
  | ultimosTrintaDias
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The application for revalidation is on time: made
`diasAntes` days before the expiry (0 = on the expiry day), under the chosen reading of the 30-day window. -/
def pedidoRevalidacaoTempestivo (l : LeituraPrazo7) (diasAntes : Nat) : Bool :=
  match l with
  | .antecedenciaMinima => decide (30 ≤ diasAntes)
  | .ultimosTrintaDias => decide (diasAntes ≤ 30)

/-- Source: DL 289/2003 [decreto] art. 7 n.º 1 (vigor 1900-01-01). A certificate is valid for one year from issue or,
if revalidated, from the limit date of its validity; the last valid day is the anniversary. -/
def fimValidade (inicio : Date) : Date := addAno inicio

/-- Source: DL 289/2003 [decreto] art. 7 n.º 2 e 5 (vigor 1900-01-01). Revalidation of a certificate that has not yet
lapsed is admissible when the request is on time and either the INAC inspection shows that the conditions of issue are
maintained, or (n.º 5) it does not but the gravity and number of non-conformities (`naoConformidadesJustificamRecusa`,
a judgment) do not justify refusing. -/
def revalidacaoAdmissivel (l : LeituraPrazo7) (diasAntes : Nat) (condicoesMantem naoConformidadesJustificamRecusa : Bool) : Bool :=
  pedidoRevalidacaoTempestivo l diasAntes && (condicoesMantem || !naoConformidadesJustificamRecusa)

/-- Source: DL 289/2003 [decreto] art. 7 n.º 1 e 2 (vigor 1900-01-01). New last day of validity after a revalidation:
one year from the limit date of the previous validity (the date of the request does not matter). -/
def fimAposRevalidacao (fimAnterior : Date) : Date := fimValidade fimAnterior

/-- Source: DL 289/2003 [decreto] art. 7 n.º 3 e 4 (vigor 1900-01-01). Renewal of a lapsed certificate: possible only if
all requirements of the initial issue are met; then valid for one year from the date they are met. -/
def renovacao (cumpreTodosRequisitosIniciais : Bool) (dataRequisitosCumpridos : Date) : Option Date :=
  if cumpreTodosRequisitosIniciais then some (fimValidade dataRequisitosCumpridos) else none

/-- Source: DL 289/2003 [decreto] art. 7 n.º 6 e 7 (vigor 1900-01-01). The certificate is valid on `hoje` if within its
year, not suspended by INAC, the requirements of the following article (as applicable) are met and the operator has
air means adequate to the kind of operation. -/
def certificadoValido (hoje fim : Date) (suspenso requisitosCumpridos meiosAereosAdequados : Bool) : Bool :=
  decide (hoje ≤ fim) && !suspenso && requisitosCumpridos && meiosAereosAdequados

/-- The two readings of the 30-day window agree exactly when the request is made 30 days before the expiry. -/
theorem leituras_prazo7_coincidem_sse (d : Nat) :
    pedidoRevalidacaoTempestivo .antecedenciaMinima d = pedidoRevalidacaoTempestivo .ultimosTrintaDias d ↔ d = 30 := by
  simp only [pedidoRevalidacaoTempestivo]
  constructor
  · intro h
    by_cases h1 : 30 ≤ d <;> by_cases h2 : d ≤ 30 <;> simp [h1, h2] at h <;> omega
  · intro h; subst h; decide

/-- Finding that depends on the reading (art. 7 n.º 2): for every day other than the 30th, the
window and the minimum notice give opposite answers. No defect if «prazo mínimo» is a minimum
notice. -/
theorem prazo7_leituras_divergem (d : Nat) (h : d ≠ 30) :
    pedidoRevalidacaoTempestivo .antecedenciaMinima d ≠ pedidoRevalidacaoTempestivo .ultimosTrintaDias d := by
  intro e
  exact h ((leituras_prazo7_coincidem_sse d).1 e)

/-- A lapsed certificate cannot be revalidated: renewing it never keeps the old end date, the year restarts at the
date the requirements are met. -/
theorem renovacao_recomeça (d : Date) : renovacao true d = some (addAno d) := rfl

/-! ## Art. 12 -/

/-- Source: DL 289/2003 [decreto] art. 12 n.º 1 (vigor 1900-01-01). A flight may start only if the operator has verified
that the infrastructure and services available are adequate to the kind of operation (a judgment, given as a fact). -/
def vooPodeIniciar (infraestruturasEServicosAdequados : Bool) : Bool := infraestruturasEServicosAdequados

/-- Source: DL 289/2003 [decreto] art. 12 n.º 2 (vigor 1900-01-01). An anomaly or insufficiency in infrastructure or
services detected during operations must be reported to the competent aeronautical authority and to the entity running
the infrastructure within 48 hours of detection (times in hours). -/
def comunicacaoAnomaliaConforme (horasDeteccao horasComunicacaoAutoridade horasComunicacaoEntidade : Nat) : Bool :=
  decide (horasComunicacaoAutoridade ≤ horasDeteccao + 48) && decide (horasComunicacaoEntidade ≤ horasDeteccao + 48)

/-! ## Art. 31 — performance classes of aeroplanes -/

/-- Performance classes of aeroplanes. -/
inductive ClasseAviao | A | B | C
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Class A: multi-engine turboprops with type version
above nine passengers or take-off mass above 5700 kg, and all multi-engine turbojets. -/
def exigeClasseA (a : Aviao) : Bool :=
  (decide (a.propulsao = .turboHelice) && a.multimotor && a.grande) ||
    (decide (a.propulsao = .turboReactor) && a.multimotor)

/-- Source: DL 289/2003 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Class B: propeller-driven (turboprop or piston)
aeroplanes of at most nine passengers and at most 5700 kg. -/
def exigeClasseB (a : Aviao) : Bool := decide (a.propulsao ≠ .turboReactor) && a.pequeno

/-- Source: DL 289/2003 [decreto] art. 31 n.º 4 (vigor 1900-01-01). Class C: piston aeroplanes with type version above
nine passengers or take-off mass above 5700 kg. -/
def exigeClasseC (a : Aviao) : Bool := decide (a.propulsao = .alternativo) && a.grande

/-- Source: DL 289/2003 [decreto] art. 31 n.º 3 (vigor 1900-01-01). A single-engine aeroplane may not be operated at
night or in instrument meteorological conditions unless the special requirements of the complementary regulation are met. -/
def monomotorPodeOperar (a : Aviao) (noite imc requisitosEspeciais : Bool) : Bool :=
  a.multimotor || !(noite || imc) || requisitosEspeciais

/-- The three classes are mutually exclusive. -/
theorem classes_aviao_exclusivas (a : Aviao) :
    ¬(exigeClasseA a = true ∧ exigeClasseB a = true) ∧ ¬(exigeClasseA a = true ∧ exigeClasseC a = true) ∧
    ¬(exigeClasseB a = true ∧ exigeClasseC a = true) := by
  obtain ⟨p, m, pax, mass⟩ := a
  cases p <;> cases m <;> simp [exigeClasseA, exigeClasseB, exigeClasseC, Aviao.grande, Aviao.pequeno] <;> omega

/-- Observation (not a finding): exactly the single-engine turbojets and the large single-engine turboprops are assigned
no performance class by art. 31. -/
theorem classe_sem_atribuicao (a : Aviao) :
    (exigeClasseA a = false ∧ exigeClasseB a = false ∧ exigeClasseC a = false) ↔
      ((a.propulsao = .turboReactor ∧ a.multimotor = false) ∨
        (a.propulsao = .turboHelice ∧ a.multimotor = false ∧ a.grande = true)) := by
  obtain ⟨p, m, pax, mass⟩ := a
  cases p <;> cases m <;> simp [exigeClasseA, exigeClasseB, exigeClasseC, Aviao.grande, Aviao.pequeno] <;> omega

/-! ## Art. 32 — performance classes of helicopters -/

/-- Helicopter performance classes. -/
inductive ClasseHeli | c1 | c2 | c3
  deriving DecidableEq, Repr

/-- Helicopter certification category (art. 3 alíneas eee, fff). -/
inductive CategoriaHeli | A | B
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 32 n.º 2 a 4 (vigor 1900-01-01). Classes allowed for a helicopter by its approved
type version in passengers: above 19 only class 1; 10 to 19 class 1 or 2; up to 9 class 1, 2 or 3. -/
def classeConsentida (passageirosTipo : Nat) : ClasseHeli → Bool
  | .c1 => true
  | .c2 => decide (passageirosTipo ≤ 19)
  | .c3 => decide (passageirosTipo ≤ 9)

/-- Source: DL 289/2003 [decreto] art. 32 n.º 5 e 6 (vigor 1900-01-01). Categories allowed: class 1 or 2 only category A;
class 3 category A or B. -/
def categoriaConsentida : ClasseHeli → CategoriaHeli → Bool
  | .c3, _ => true
  | _, .A => true
  | _, .B => false

/-- Facts about a helicopter flight relevant to the restrictions of art. 32. -/
structure VooHeli where
  noite : Bool
  deOuParaHeliportoElevado : Bool
  deOuParaHeliportoFlutuante : Bool
  deOuParaHeliportoAmbienteHostil : Bool
  tectoPes : Nat
  visibilidadeMetros : Nat
  sobreAgua : Bool
  excecaoSobreAgua : Bool
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 32 n.º 7 a 9 (vigor 1900-01-01). Operational restrictions by class: no flight over
water except under the JAR-OPS exception (all classes); class 2 not at night to or from elevated or floating heliports or
heliports in a hostile environment; class 3 no night flights, no floating heliports and none with ceiling below 600 ft or
visibility below 800 m. -/
def restricoesCumpridas (c : ClasseHeli) (v : VooHeli) : Bool :=
  (!v.sobreAgua || v.excecaoSobreAgua) &&
  (match c with
    | .c1 => true
    | .c2 => !(v.noite && (v.deOuParaHeliportoElevado || v.deOuParaHeliportoFlutuante || v.deOuParaHeliportoAmbienteHostil))
    | .c3 => !v.noite && !v.deOuParaHeliportoFlutuante && decide (600 ≤ v.tectoPes) && decide (800 ≤ v.visibilidadeMetros))

/-- Source: DL 289/2003 [decreto] art. 32 n.º 1 a 9 (vigor 1900-01-01). A helicopter flight in class `c` and category
`cat` is allowed by this article: class allowed for its passenger version, category allowed for the class, restrictions
of the class respected. -/
def vooHeliPermitido (pax : Nat) (c : ClasseHeli) (cat : CategoriaHeli) (v : VooHeli) : Bool :=
  classeConsentida pax c && categoriaConsentida c cat && restricoesCumpridas c v

/-- Class 1 is allowed for every passenger version; class 3 only up to nine passengers. -/
theorem classe_consentida_monotona (p : Nat) :
    classeConsentida p .c1 = true ∧ (classeConsentida p .c3 = true → classeConsentida p .c2 = true) ∧
      (classeConsentida p .c2 = true → classeConsentida p .c1 = true) := by
  simp [classeConsentida]; omega

/-- Class 3 is never allowed above nine passengers. -/
theorem classe3_so_ate_nove (p : Nat) (h : 9 < p) : classeConsentida p .c3 = false := by
  simp [classeConsentida]; omega

/-- Class 2 helicopters are only certified in category A. -/
theorem classe2_exige_categoria_A : categoriaConsentida .c2 .B = false := rfl

/-- Over-water flights are never allowed by this article without the exception, whatever the class. -/
theorem sobre_agua_exige_excecao (pax : Nat) (c : ClasseHeli) (cat : CategoriaHeli) (v : VooHeli)
    (h1 : v.sobreAgua = true) (h2 : v.excecaoSobreAgua = false) : vooHeliPermitido pax c cat v = false := by
  simp [vooHeliPermitido, restricoesCumpridas, h1, h2]

/-! ## Art. 44, 45, 46 -/

/-- Source: DL 289/2003 [decreto] art. 44 n.º 1 (vigor 1900-01-01). An individual seat and belt is required for every
passenger of two years or more (age in months at least 24). -/
def exigeAssentoIndividual (idadeMeses : Nat) : Bool := decide (24 ≤ idadeMeses)

/-- Source: DL 289/2003 [decreto] art. 44 n.º 1, 2 e 4 (vigor 1900-01-01). Seating and signs comply: individual seats and
belts at least as many as the passengers of two years or more; a shoulder belt for each crew seat; seat-belt and
no-smoking sign visible from all seats unless the commander sees all passenger seats from his own. -/
def assentosESinaisConformes (idadesMeses : List Nat) (assentosComCinto : Nat) (cintoOmbrosCadaAssentoTripulacao : Bool)
    (sinalVisivelDeTodos comandanteVeTodosOsLugares : Bool) : Bool :=
  decide ((idadesMeses.filter exigeAssentoIndividual).length ≤ assentosComCinto) && cintoOmbrosCadaAssentoTripulacao &&
    (sinalVisivelDeTodos || comandanteVeTodosOsLugares)

/-- Source: DL 289/2003 [decreto] art. 45 n.º 1 (vigor 1900-01-01). A door between passenger cabin and cockpit is required
in an aeroplane whose maximum approved type version exceeds 19 passengers. -/
def portaCabinaPilotagemObrigatoria (a : Aviao) : Bool := decide (19 < a.passageirosTipo)

/-- Aeroplane or helicopter, for the rules that treat them differently. -/
inductive TipoAeronave | aviao | helicoptero
  deriving DecidableEq, Repr

/-- An aircraft: kind, approved maximum passenger version of the type, maximum take-off mass (kg), cabin crew carried. -/
structure Aeronave where
  tipo : TipoAeronave
  passageirosTipo : Nat
  massaMaxDescolagem : Nat
  comTripulacaoCabina : Bool
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 46 n.º 1 (vigor 1900-01-01). Means to give passengers safety information and
instructions: aeroplanes above 19 passengers, helicopters above 9. -/
def exigeMeiosInformacaoPassageiros (a : Aeronave) : Bool :=
  match a.tipo with
  | .aviao => decide (19 < a.passageirosTipo)
  | .helicoptero => decide (9 < a.passageirosTipo)

/-- Source: DL 289/2003 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Crew intercom with headsets and microphones: the
aeroplanes of n.º 1 (above 19 passengers) or above 15000 kg, and all helicopters with cabin crew. -/
def exigeInterfoneTripulacao (a : Aeronave) : Bool :=
  match a.tipo with
  | .aviao => decide (19 < a.passageirosTipo) || decide (15000 < a.massaMaxDescolagem)
  | .helicoptero => a.comTripulacaoCabina

/-- Every aeroplane that needs passenger-information means also needs the crew intercom. -/
theorem aviao_informacao_implica_interfone (a : Aeronave) (h : a.tipo = .aviao)
    (h1 : exigeMeiosInformacaoPassageiros a = true) : exigeInterfoneTripulacao a = true := by
  simp [exigeMeiosInformacaoPassageiros, exigeInterfoneTripulacao, h] at *
  omega

/-! ## Art. 51, 52 — over water -/

/-- Source: DL 289/2003 [decreto] art. 51 n.º 1 a 3 (vigor 1900-01-01). Equipment required for an aeroplane over water:
seaplanes and amphibians the equipment of the seaplane standards; landplanes more than 50 nautical miles from the coast
the equipment of the landplane standard; any aircraft on an extended over-water flight the extended-flight standards.
`equipamentoHidro`, `equipamentoTerrestre`, `normasVooExtenso` say that each is complied with. -/
def aviaoSobreAguaConforme (hidroOuAnfibia : Bool) (distanciaCostaMN : Nat) (vooExtenso : Bool)
    (equipamentoHidro equipamentoTerrestre normasVooExtenso : Bool) : Bool :=
  (!hidroOuAnfibia || equipamentoHidro) && (hidroOuAnfibia || decide (distanciaCostaMN ≤ 50) || equipamentoTerrestre) &&
    (!vooExtenso || normasVooExtenso)

/-- Facts of a helicopter over-water flight relevant to survival suits (n.º 4 and 5). -/
structure VooAguaHeli where
  classe : ClasseHeli
  minutosDeTerra : Nat
  apoioOuExploracaoOffshore : Bool
  temperaturaMarGraus : Int
  tempoSalvamentoExcedeSobrevivencia : Bool
  ambienteHostil : Bool
  alemAutorrotacaoOuAterragemForcada : Bool
  heliportoFlutuanteZonaMaritimaHostil : Bool
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 51 n.º 4 (vigor 1900-01-01). Each crew member needs a survival suit: (a) class 1 or
2 more than ten minutes' flight from land on an offshore support flight when the sea is below 10 degrees or the rescue
time exceeds the computed survival time; (b) class 3 in a hostile environment beyond autorotation or safe forced-landing
distance when the sea is below 10 degrees. -/
def exigeFatoTripulante (v : VooAguaHeli) : Bool :=
  ((decide (v.classe = .c1) || decide (v.classe = .c2)) && decide (10 < v.minutosDeTerra) && v.apoioOuExploracaoOffshore &&
      (decide (v.temperaturaMarGraus < 10) || v.tempoSalvamentoExcedeSobrevivencia)) ||
    (decide (v.classe = .c3) && v.ambienteHostil && v.alemAutorrotacaoOuAterragemForcada &&
      decide (v.temperaturaMarGraus < 10))

/-- Source: DL 289/2003 [decreto] art. 51 n.º 5 (vigor 1900-01-01). In the case of n.º 4 alínea a), a flight to or from a
floating heliport in a hostile maritime zone requires a survival suit for every person on board. -/
def exigeFatoTodosOcupantes (v : VooAguaHeli) : Bool :=
  ((decide (v.classe = .c1) || decide (v.classe = .c2)) && decide (10 < v.minutosDeTerra) && v.apoioOuExploracaoOffshore &&
      (decide (v.temperaturaMarGraus < 10) || v.tempoSalvamentoExcedeSobrevivencia)) &&
    v.heliportoFlutuanteZonaMaritimaHostil

/-- Source: DL 289/2003 [decreto] art. 51 n.º 6 (vigor 1900-01-01). A helicopter over water must be prepared for ditching or
carry emergency flotation equipment. -/
def heliSobreAguaFlutuabilidadeConforme (preparadoParaAmarar equipamentoFlutuabilidade : Bool) : Bool :=
  preparadoParaAmarar || equipamentoFlutuabilidade

/-- Where everyone on board needs a suit, the crew needs one too. -/
theorem fato_todos_implica_tripulante (v : VooAguaHeli) (h : exigeFatoTodosOcupantes v = true) :
    exigeFatoTripulante v = true := by
  simp only [exigeFatoTodosOcupantes, exigeFatoTripulante] at *
  simp_all

/-- Source: DL 289/2003 [decreto] art. 52 n.º 1 (vigor 1900-01-01). Largest distance (nautical miles) from a suitable land
location where an emergency landing can be made: the lesser of 400 NM and 120 minutes at cruise speed (knots), that is
2 x speed NM. -/
def distanciaMaximaTerraMN (velocidadeCruzeiroNos : Nat) : Nat := min 400 (2 * velocidadeCruzeiroNos)

/-- Source: DL 289/2003 [decreto] art. 52 n.º 1 e 2 (vigor 1900-01-01). An aeroplane with an approved version of 30 or more
passengers may fly over water only if along the whole route it stays within the distance above, unless (n.º 2) it meets the
flotation requirements. Smaller aeroplanes are not restricted by this article. -/
def vooSobreAguaAviaoPermitido (versaoAprovada : Nat) (maiorDistanciaTerraMN velocidadeCruzeiroNos : Nat)
    (cumpreFlutuabilidade : Bool) : Bool :=
  decide (versaoAprovada < 30) || decide (maiorDistanciaTerraMN ≤ distanciaMaximaTerraMN velocidadeCruzeiroNos) ||
    cumpreFlutuabilidade

/-- The distance limit never exceeds 400 NM, and for cruise speeds below 200 knots it is the time limit that binds. -/
theorem distancia_maxima_limites (v : Nat) :
    distanciaMaximaTerraMN v ≤ 400 ∧ (v < 200 → distanciaMaximaTerraMN v = 2 * v) := by
  unfold distanciaMaximaTerraMN; omega

/-! ## Art. 55 — oxygen -/

/-- Source: DL 289/2003 [decreto] art. 55 n.º 1 (vigor 1900-01-01). Supplemental oxygen equipment is required above 10000 ft,
pressurised or not. -/
def exigeOxigenioSuplementar (altitudePes : Nat) : Bool := decide (10000 < altitudePes)

/-- Source: DL 289/2003 [decreto] art. 55 n.º 2 (vigor 1900-01-01). Pressurised aeroplanes above 25000 ft that must carry at
least one cabin crew member need undiluted oxygen for passengers who may need it after depressurisation. -/
def exigeOxigenioNaoDiluido (pressurizado : Bool) (altitudePes : Nat) (comTripulanteCabina : Bool) : Bool :=
  pressurizado && decide (25000 < altitudePes) && comTripulanteCabina

/-- Source: DL 289/2003 [decreto] art. 55 n.º 3 (vigor 1900-01-01). Aeroplanes of certified maximum take-off mass above 5700 kg
or type version above 19 passengers need, besides the n.º 1 equipment, that of the further standard. -/
def exigeEquipamentoOxigenioAdicional (a : Aviao) : Bool := decide (5700 < a.massaMaxDescolagem) || decide (19 < a.passageirosTipo)

/-! ## Art. 58, 59 — warning, radar, radiation, collision avoidance -/

/-- Source: DL 289/2003 [decreto] art. 58 n.º 1 (vigor 1900-01-01). Altitude-alerting system: turboprops above nine
passengers or 5700 kg, and every turbojet. -/
def exigeAvisoAltitude (a : Aviao) : Bool :=
  (decide (a.propulsao = .turboHelice) && a.grande) || decide (a.propulsao = .turboReactor)

/-- Source: DL 289/2003 [decreto] art. 58 n.º 2 (vigor 1900-01-01). Automatic ground-proximity warning: turbine aeroplanes
above 5700 kg or above nine passengers. -/
def exigeAvisoProximidadeSolo (a : Aviao) : Bool := a.propulsao.turbina && a.grande

/-- Source: DL 289/2003 [decreto] art. 59 n.º 1 (vigor 1900-01-01). Weather radar for an aircraft above 5700 kg or above nine
passengers operated at night or in instrument conditions in areas where thunderstorms or other detectable hazardous
weather may be expected. -/
def exigeRadarTempo (a : Aviao) (noite imc areaTrovoadasEsperadas : Bool) : Bool :=
  (decide (5700 < a.massaMaxDescolagem) || decide (9 < a.passageirosTipo)) && (noite || imc) && areaTrovoadasEsperadas

/-- Source: DL 289/2003 [decreto] art. 59 n.º 2 (vigor 1900-01-01). Equipment to assess the total cosmic radiation dose for
aeroplanes operated above 15000 m. -/
def exigeDosimetroRadiacaoCosmica (altitudeMetros : Nat) : Bool := decide (15000 < altitudeMetros)

/-- Source: DL 289/2003 [decreto] art. 59 n.º 3 (vigor 1900-01-01). Collision-avoidance system: turbine aeroplanes above
15000 kg or above 30 passengers. -/
def anticolisaoN3 (a : Aviao) : Bool :=
  a.propulsao.turbina && (decide (15000 < a.massaMaxDescolagem) || decide (30 < a.passageirosTipo))

/-- Source: DL 289/2003 [decreto] art. 59 n.º 4 (vigor 1900-01-01). Collision-avoidance system: turbine aeroplanes above
5700 kg and below 15000 kg, or above 19 and below 30 passengers. -/
def anticolisaoN4 (a : Aviao) : Bool :=
  a.propulsao.turbina &&
    ((decide (5700 < a.massaMaxDescolagem) && decide (a.massaMaxDescolagem < 15000)) ||
      (decide (19 < a.passageirosTipo) && decide (a.passageirosTipo < 30)))

/-- Collision-avoidance system required by n.º 3 or n.º 4. -/
def exigeAnticolisao (a : Aviao) : Bool := anticolisaoN3 a || anticolisaoN4 a

/-- Weather radar is only required when the aircraft flies at night or in IMC (a daytime VMC flight never needs it). -/
theorem radar_so_noite_ou_imc (a : Aviao) (t : Bool) : exigeRadarTempo a false false t = false := by
  simp [exigeRadarTempo]

/-- A turboprop that needs the altitude alert (n.º 1, art. 58) and is a turbine above nine passengers or 5700 kg also
needs the ground-proximity warning; a small turbojet needs the altitude alert only. -/
theorem aviso_altitude_vs_solo (a : Aviao) (h : exigeAvisoAltitude a = true) :
    exigeAvisoProximidadeSolo a = true ∨ (a.propulsao = .turboReactor ∧ a.pequeno = true) := by
  obtain ⟨p, m, pax, mass⟩ := a
  cases p <;> simp_all [exigeAvisoAltitude, exigeAvisoProximidadeSolo, Aviao.grande, Aviao.pequeno, Propulsao.turbina]
  omega

/-- Finding (art. 59 n.º 3 e 4), wrong limits: with 10 passengers, the two numbers cover a turbine
aeroplane of 14999 kg and one of 15001 kg but not one of exactly 15000 kg. JAR-OPS 1.668 a) 2), in
the annex, covers it. -/
theorem anticolisao_buraco_15000 :
    exigeAnticolisao ⟨.turboReactor, true, 10, 14999⟩ = true ∧ exigeAnticolisao ⟨.turboReactor, true, 10, 15000⟩ = false ∧
      exigeAnticolisao ⟨.turboReactor, true, 10, 15001⟩ = true := by
  decide

/-- Finding (art. 59 n.º 3 e 4), complete description of the wrong limits: a turbine aeroplane is
outside both numbers exactly when its mass is at most 5700 kg or exactly 15000 kg, and its passenger
version is at most 19 or exactly 30. -/
theorem anticolisao_sem_exigencia_sse (a : Aviao) (h : a.propulsao.turbina = true) :
    exigeAnticolisao a = false ↔
      ((a.massaMaxDescolagem ≤ 5700 ∨ a.massaMaxDescolagem = 15000) ∧ (a.passageirosTipo ≤ 19 ∨ a.passageirosTipo = 30)) := by
  obtain ⟨p, m, pax, mass⟩ := a
  cases p <;> simp_all [exigeAnticolisao, anticolisaoN3, anticolisaoN4, Propulsao.turbina] <;> omega

/-! ## Art. 60 — flight operations manual -/

/-- Languages of the manual. -/
inductive Lingua | portugues | ingles
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 60 n.º 5 (vigor 1900-01-01). The manual is presented in Portuguese and, when the
operator flies outside national airspace, in Portuguese and English. -/
def linguasMOV (operaForaEspacoAereoNacional : Bool) : List Lingua :=
  if operaForaEspacoAereoNacional then [.portugues, .ingles] else [.portugues]

/-- Procedure for a change of the manual. -/
inductive RegimeAlteracaoMOV
  /-- Presented and communicated to INAC for prior approval. -/
  | aprovacaoPrevia
  /-- Communicated to INAC at once, for homologation. -/
  | comunicacaoImediataEHomologacao
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 60 n.º 4 (vigor 1900-01-01). Changes need INAC's prior approval, except urgent changes
imposed by flight-safety reasons, which are communicated at once for homologation. -/
def regimeAlteracaoMOV (urgentePorSegurancaDeVoo : Bool) : RegimeAlteracaoMOV :=
  if urgentePorSegurancaDeVoo then .comunicacaoImediataEHomologacao else .aprovacaoPrevia

/-- Source: DL 289/2003 [decreto] art. 60 n.º 3 (vigor 1900-01-01). The content of the manual, and every change, must be
approved by INAC and must not contradict the air operator certificate or the decree-law and its complementary regulation. -/
def conteudoMOVValido (aprovadoINAC contradizCOA contradizDiplomaOuRegulamentacao : Bool) : Bool :=
  aprovadoINAC && !contradizCOA && !contradizDiplomaOuRegulamentacao

/-- Source: DL 289/2003 [decreto] art. 60 n.º 6 (vigor 1900-01-01). An operator whose manual was approved only in English
on the entry into force of the decree-law must present the Portuguese version for approval within one year of it; this is
the last day. -/
def prazoMOVPortugues (entradaEmVigor : Date) : Date := addAno entradaEmVigor

/-- Source: DL 289/2003 [decreto] art. 60 n.º 2 (vigor 1900-01-01). The operator must give personnel the parts of the
manual relevant to their duties and every change and revision (a fact). -/
def operadorDisponibilizaMOV (partesRelevantesEntregues alteracoesEntregues : Bool) : Bool :=
  partesRelevantesEntregues && alteracoesEntregues

/-- An urgent change never needs prior approval, a non-urgent one always does. -/
theorem regime_alteracao_urgente (u : Bool) :
    regimeAlteracaoMOV u = .aprovacaoPrevia ↔ u = false := by
  cases u <;> simp [regimeAlteracaoMOV]

/-! ## Art. 67 — flight-recorder information -/

/-- Source: DL 289/2003 [decreto] art. 67 n.º 1 (vigor 1900-01-01). After an accident or reportable incident the operator
preserves the recorded information for 60 days, unless INAC or GPIAA indicate otherwise (`indicacaoDias`: the period they
indicate, whether shorter or longer). -/
def diasConservacaoAposAcidente (indicacaoDias : Option Nat) : Nat := indicacaoDias.getD 60

/-- Source: DL 289/2003 [decreto] art. 67 n.º 1 (vigor 1900-01-01). The information may be discarded once the preservation
period has elapsed. -/
def podeDescartarRegisto (diasDecorridos : Nat) (indicacaoDias : Option Nat) : Bool :=
  decide (diasConservacaoAposAcidente indicacaoDias ≤ diasDecorridos)

/-- Source: DL 289/2003 [decreto] art. 67 n.º 3 e 4 (vigor 1900-01-01). Copies must be given when the competent authority asks;
records may only be used for the purposes and conditions of the cited standard (a fact). -/
def tratamentoRegistosConforme (autoridadePediu copiasFornecidas usoDentroDasFinalidades : Bool) : Bool :=
  (!autoridadePediu || copiasFornecidas) && usoDentroDasFinalidades

/-- Without an indication, the information is kept for exactly 60 days. -/
theorem conservacao_sem_indicacao (d : Nat) : podeDescartarRegisto d none = true ↔ 60 ≤ d := by
  simp [podeDescartarRegisto, diasConservacaoAposAcidente]

/-! ## Art. 70 — crew duties -/

/-- Facts about a crew member at the start of the duty (times in minutes). -/
structure EstadoTripulante where
  substanciaAfetaFaculdades : Bool
  minutosDesdeMergulhoProfundidade : Option Nat
  minutosDesdeDadivaSangue : Option Nat
  fadigaOuIncapacidade : Bool
  minutosDesdeAlcoolAteInicioServico : Option Nat
  alcoolemiaMiligramasPorLitro : Nat
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 70 n.º 2 (vigor 1900-01-01). A crew member may not perform duties: (a) under the
influence of a substance affecting faculties; (b) after a deep dive or (c) a blood donation unless 24 hours have passed;
(d) knowing or suspecting fatigue or incapacity; (e) having taken alcohol within eight hours before the flight duty or
standby period; (f) with blood alcohol above 0,2 g/l (200 mg/l). -/
def proibidoExercerFuncoes (e : EstadoTripulante) : Bool :=
  e.substanciaAfetaFaculdades ||
  (match e.minutosDesdeMergulhoProfundidade with | none => false | some m => decide (m < 24 * 60)) ||
  (match e.minutosDesdeDadivaSangue with | none => false | some m => decide (m < 24 * 60)) ||
  e.fadigaOuIncapacidade ||
  (match e.minutosDesdeAlcoolAteInicioServico with | none => false | some m => decide (m < 8 * 60)) ||
  decide (200 < e.alcoolemiaMiligramasPorLitro)

/-- Source: DL 289/2003 [decreto] art. 70 n.º 3 (vigor 1900-01-01). In an emergency requiring immediate decision and action,
the commander (or the pilot to whom the flight was delegated) may take the action he considers necessary, even deviating
from approved operating procedures, provided it is taken in the interest of flight safety. -/
def desvioEmEmergenciaPermitido (emergenciaExigeAccaoImediata comandanteOuDelegado consideraNecessaria interesseSegurancaDeVoo : Bool) : Bool :=
  emergenciaExigeAccaoImediata && comandanteOuDelegado && consideraNecessaria && interesseSegurancaDeVoo

/-- Source: DL 289/2003 [decreto] art. 70 n.º 1 (vigor 1900-01-01). The crew member must perform properly the duties on the
safety of the aircraft and its occupants specified in the manual (the manual's content is a fact). -/
def cumpreDeveresDeSeguranca (executaFuncoesDoMOV : Bool) : Bool := executaFuncoesDoMOV

/-- Alcohol within eight hours bans duty whatever the blood level (alínea e) is independent of f)). -/
theorem alcool_8h_proibe (e : EstadoTripulante) (m : Nat) (h : e.minutosDesdeAlcoolAteInicioServico = some m) (hm : m < 480) :
    proibidoExercerFuncoes e = true := by
  simp [proibidoExercerFuncoes, h, hm]

/-- Alínea f) is not redundant: a crew member who drank 9 hours ago and has 300 mg/l is still banned. -/
theorem alcoolemia_independente :
    proibidoExercerFuncoes ⟨false, none, none, false, some (9 * 60), 300⟩ = true ∧
      proibidoExercerFuncoes ⟨false, none, none, false, some (9 * 60), 200⟩ = false := by
  decide

/-- A dive or a donation exactly 24 hours before no longer bans, 23 h 59 min before still does. -/
theorem vinte_e_quatro_horas :
    proibidoExercerFuncoes ⟨false, some (24 * 60), none, false, none, 0⟩ = false ∧
      proibidoExercerFuncoes ⟨false, some (24 * 60 - 1), none, false, none, 0⟩ = true := by
  decide

/-! ## Art. 81, 82, 83 — cabin crew -/

/-- Readings of "um tripulante adicional por cada fracção de 50 lugares de passageiros". -/
inductive Leitura81
  /-- Literal: one on top of the n.º 1 minimum, plus one per block of 50 seats or part of it. -/
  | adicionalAoMinimo
  /-- One per block of 50 seats or part of it, the n.º 1 minimum being a floor. -/
  | proporcionalComPiso
  deriving DecidableEq, Repr

/-- Blocks of 50 seats, counting a partial block as one. -/
def blocos50 (lugares : Nat) : Nat := (lugares + 49) / 50

/-- Source: DL 289/2003 [decreto] art. 81 n.º 1 e 2 (vigor 1900-01-01). Minimum cabin crew for an aeroplane of the given
maximum approved passenger version: for 20 or more seats (above 19), at least one, and further crew per block of 50 seats
according to the reading; the article is silent for 19 seats or fewer (0 here). -/
def tripulantesCabinaMinimos (l : Leitura81) (lugares : Nat) : Nat :=
  if 19 < lugares then
    match l with
    | .adicionalAoMinimo => 1 + blocos50 lugares
    | .proporcionalComPiso => max 1 (blocos50 lugares)
  else 0

/-- The readings differ by exactly one cabin crew member for every aeroplane above 19 seats. -/
theorem leituras81_diferem (n : Nat) (h : 19 < n) :
    tripulantesCabinaMinimos .adicionalAoMinimo n = tripulantesCabinaMinimos .proporcionalComPiso n + 1 := by
  simp only [tripulantesCabinaMinimos, h, if_true, blocos50]
  omega

/-- Under the literal reading an aeroplane of 20 to 49 seats needs two cabin crew, so the "mínimo ... um tripulante" of
n.º 1 is never the binding requirement. -/
theorem leitura_adicional_n1_nunca_vinculativo (n : Nat) (h1 : 19 < n) (h2 : n < 50) :
    tripulantesCabinaMinimos .adicionalAoMinimo n = 2 := by
  simp only [tripulantesCabinaMinimos, h1, if_true, blocos50]
  omega

/-- Under the proportional reading the requirement never decreases when seats are added. -/
theorem proporcional_monotona (m n : Nat) (h : m ≤ n) :
    tripulantesCabinaMinimos .proporcionalComPiso m ≤ tripulantesCabinaMinimos .proporcionalComPiso n := by
  unfold tripulantesCabinaMinimos blocos50
  by_cases h1 : 19 < m <;> by_cases h2 : 19 < n <;> simp [h1, h2] <;> omega

/-- Source: DL 289/2003 [decreto] art. 81 n.º 3 (vigor 1900-01-01). Helicopter cabin crew, where required, is composed
according to the cited standard (given as a fact). -/
def tripulacaoCabinaHeliConforme (necessaria : Bool) (composta : Bool) : Bool := !necessaria || composta

/-- Source: DL 289/2003 [decreto] art. 82 (vigor 1900-01-01). A crew member must be of age (at least 18 years), have passed
and keep a medical examination of fitness for the duties in the manual, and have shown the qualifications required by law
and by the manual's procedures. -/
def tripulanteCumpreRequisitos (idadeAnos : Nat) (aptoExameMedico permaneceApto habilitado : Bool) : Bool :=
  decide (18 ≤ idadeAnos) && aptoExameMedico && permaneceApto && habilitado

/-- Source: DL 289/2003 [decreto] art. 83 n.º 1 (vigor 1900-01-01). When more than one cabin crew member is designated the
operator must appoint a cabin chief with at least one year (12 months) as cabin crew and a course approved by INAC. -/
def exigeChefeCabina (tripulantesCabinaDesignados : Nat) : Bool := decide (1 < tripulantesCabinaDesignados)

/-- Source: DL 289/2003 [decreto] art. 83 n.º 1 (vigor 1900-01-01). A person qualifies as cabin chief. -/
def chefeCabinaQualificado (mesesExperienciaComoTripulante : Nat) (cursoAprovadoINAC : Bool) : Bool :=
  decide (12 ≤ mesesExperienciaComoTripulante) && cursoAprovadoINAC

/-- Source: DL 289/2003 [decreto] art. 83 n.º 1 a 3 (vigor 1900-01-01). Designation complies: a qualified chief if more than
one cabin crew member; substitution procedures set; the chief answers to the commander (a fact). -/
def designacaoChefeConforme (tripulantesCabinaDesignados : Nat) (chefeNomeado : Option (Nat × Bool))
    (procedimentosSubstituicao responsavelPeranteComandante : Bool) : Bool :=
  (!exigeChefeCabina tripulantesCabinaDesignados ||
      (match chefeNomeado with
        | none => false
        | some (meses, curso) => chefeCabinaQualificado meses curso)) &&
    procedimentosSubstituicao && responsavelPeranteComandante

/-! ## Art. 88 — helicopter-specific operations -/

/-- Facts of a helicopter operation, for n.º 2 of art. 88. -/
structure OperacaoHeliEspecifica where
  servicoHEMS : Bool
  vooAmbulancia : Bool
  vooSobreAgua : Bool
  vooHeliportoFlutuanteAmbienteMaritimoHostil : Bool
  vooAmbienteHostilForaZonaCongestionada : Bool
  diurnoVFR : Bool
  massaMaxDescolagemKg : Nat
  passageirosTipo : Nat
  vooLocalDiurnoVFR : Bool
  operacaoComGuincho : Bool
  vooLocalInteressePublico : Bool
  deriving DecidableEq, Repr

/-- Source: DL 289/2003 [decreto] art. 88 n.º 2 (vigor 1900-01-01). The helicopter-specific operations: HEMS, ambulance, over
water, to or from floating heliports in hostile maritime environments, hostile environments outside congested areas, day VFR
flights of helicopters of at most 3175 kg or type version of at most nine passengers, local day VFR flights, hoist
operations, flights to places of public interest. -/
def operacaoEspecifica (o : OperacaoHeliEspecifica) : Bool :=
  o.servicoHEMS || o.vooAmbulancia || o.vooSobreAgua || o.vooHeliportoFlutuanteAmbienteMaritimoHostil ||
    o.vooAmbienteHostilForaZonaCongestionada ||
    (o.diurnoVFR && (decide (o.massaMaxDescolagemKg ≤ 3175) || decide (o.passageirosTipo ≤ 9))) ||
    o.vooLocalDiurnoVFR || o.operacaoComGuincho || o.vooLocalInteressePublico

/-- Source: DL 289/2003 [decreto] art. 88 n.º 1 e 3 (vigor 1900-01-01). A specific operation may be carried out only if the
helicopter meets the additional requirements and INAC's approval for it appears in the operator's COA. Operations that are
not specific are not subject to this article. -/
def operacaoPermitida (o : OperacaoHeliEspecifica) (requisitosAdicionais aprovacaoNoCOA : Bool) : Bool :=
  !operacaoEspecifica o || (requisitosAdicionais && aprovacaoNoCOA)

/-- With the statute's "ou", any day VFR flight of a helicopter of at most 3175 kg is a specific operation, whatever its
number of passengers; likewise any day VFR flight of at most nine passengers whatever its mass. -/
theorem diurno_vfr_e_especifico (o : OperacaoHeliEspecifica) (h : o.diurnoVFR = true)
    (h2 : o.massaMaxDescolagemKg ≤ 3175 ∨ o.passageirosTipo ≤ 9) : operacaoEspecifica o = true := by
  simp [operacaoEspecifica, h]
  omega

end Law.Acts.DL_289_2003.P001
