import Law.Common
import Law.Prazos.Counting

/-!
# DL 86-A/2010, anexo (Regulamento de homologação, two- and three-wheel vehicles): batch 006

## Formalized
* Replacement silencers: arts. 323 (what the applicant hands over), 328 and 355 (functional behaviour, ± 5 %),
  361 (marking).
* Noise of three-wheel mopeds and tricycles: arts. 334 (instruments), 335 (conditions), 336 (method, moving vehicle),
  339 (conditions) and 340 (method, stationary vehicle), 342 and 343 (silencers with fibrous materials).
* Test track: arts. 367 (surface requirements and controls), 368 (dimensions), 371 (test methods), 372 (ageing, repair).
* Coupling: art. 379 (articulation). Safety belt anchorages: arts. 386, 387, 390, 391, 394.

## Units (exact integers)
Lengths in micrometres (`mm`, `m` convert); the products `1,8 S` and `0,8 S` of art. 391 in tenths of a micrometre.
Sound levels in tenths of dB (A); angles in tenths of a degree; temperatures in tenths of ºC; void contents in
milli-percent; absorption coefficients in thousandths; road speeds in m/h; engine speeds in r.p.m. Where the statute
takes three quarters or one half, the result is in quarters of the unit, so that nothing is rounded.

## Modelling choices and readings
* Facts left to judgment ("comparável", "adequado", "importante") and conformity with external standards are `Bool` inputs.
* The noise limits (art. 279, table in anexo LIII), the correction graph and the distances and cycles of anexo LIX are
  not in the DB text. They are parameters.
* Art. 323 c): the subparagraphs are misnumbered: i) has a condition and no consequence, and v) (a separate engine) is
  not a prescription on the motorcycle. The parallel art. 350 c) and d) shows the structure. `motocicloServe` follows
  it (ii and iii belong to i; v is a separate item); `motocicloServeLiteral` takes ii) and iii) as applying to every
  motorcycle. `art323_leituras` gives the exact difference.
* Art. 323 c) iv) does not say in which test the limit is checked; the running test is used.
* Art. 340 n.º 2 d) and e): "cujos centros não distem" and "as distâncias" are read of all pairs of outlets.
  Three or more outlets with mixed distances fit neither (`art340_saidas_mistas`); two outlets always fit one.
* Art. 342 n.º 3 b): the test by ISO 2599 is read as part of the requirement. The oven time "durante quatro horas" is
  exactly four hours, and the same for the other durations without "pelo menos".
* Art. 343 n.º 1 b) ix): "completado em quarenta e oito horas" is read as at most 48 hours.
* Art. 371 n.º 2 c): the maxima are "ponderados" but the weights are not given, so they are inputs.
* Art. 379 n.º 2: "oscilação vertical de ± 15º com oscilação lateral de ± 40º" is every pair inside these bounds.
  "Qualquer que seja o ângulo de rotação horizontal" is read over the range that n.º 1 guarantees (90º to each side).
  The positions of n.º 3 a), b), c) are read one at a time, not combined.
* Art. 387 n.º 5: whether the 250 kg limit also qualifies three-wheel mopeds, and whether "quadriciclos" includes light
  ones (n.º 2 names them separately), are left as a `Leitura387`; `art387_leituras` gives the cases that change.
* Art. 390 n.º 2: "cujo ângulo do encosto seja inferior a 20º" may qualify only the adjustable seats or also the rear
  benches; both readings are given (`art390_leituras`).
* Art. 391 n.º 8 c): "caso estejam atrás do plano transversal" conditions only the conformity with n.º 7.
* Broken cross-references, without effect on the result: art. 336 n.º 2 a) sends the approach speed to "o n.º 4" of an
  article with three numbers (n.º 3 is the one that fixes it); art. 328 n.º 2 cites "n.º 1 do artigo 323.º", which has
  no numbers.

## Findings
* Art. 336 n.º 3 b): "se o veículo estiver equipado com uma caixa de duas, três ou quatro relações, deve utilizar-se a
  terceira velocidade". A two-ratio gearbox has no third gear, and gearboxes with five or more ratios have no rule
  (`art336_duas_relacoes`, `art336_cinco_ou_mais`, `art336_so_tres_ou_quatro`). The words "em vez da segunda ou terceira
  velocidades" refer to a second-gear case that the text does not contain. Art. 309 n.º 5 b) has the second gear for
  motorcycles with up to four ratios.
* Art. 342 n.º 3 b) has a wrong unit: «uma dimensão nominal das malhas de 250 mm», while art. 315
  n.º 3 b), the same test for motorcycles, has «250 (mi)m». Art. 289 n.º 3 b) repeats the «mm». It
  is not claimed that the material always fails: `art342_peneira_250mm_impossivel` shows what the
  printed unit gives to the letter, for pieces that all pass through a 25 cm opening.
* Art. 386 z) raises point C to 500 mm when S is "não superior a 280 mm" and the manufacturer uses BR = 260 mm + 0,8 S,
  but art. 391 n.º 4 allows that formula only when S is equal to or greater than 280 mm. The two meet only at
  S = 280 mm (`art386z_so_em_280`).
* Art. 386 o): depends on the reading. The three limits of the «Espaço de protecção» are joined by
  «ou» («ou entre dois planos verticais longitudinais», «ou ainda atrás de um plano vertical
  transversal»).
  - «ou» gives alternatives: the space has no limit to the front, to the side or upwards
    (`art386o_literal_ilimitado`);
  - the limits are taken together and delimit one space, a bounded box
    (`art386o_cumulativo_limitado`). No defect beyond the conjunction.

## Left out
The drawings and tables of the annexes; recommendations ("é conveniente", "recomenda-se", "é aconselhável"); the duty of
effort of art. 367 n.º 4; the definitions of art. 386 with no measurable condition (a, b, c, e, i, j, l, m, p, q, r).
-/

namespace Law.Acts.DL_86_A_2010.P006

open Law Law.Date

/-- Millimetres to micrometres. -/
abbrev mm (n : Nat) : Nat := 1000 * n
/-- Metres to micrometres. -/
abbrev metros (n : Nat) : Nat := 1000000 * n

/-- `x` is within ± `p` % of `ref`. -/
def dentroDe (p x ref : Nat) : Prop := (100 - p) * ref ≤ 100 * x ∧ 100 * x ≤ (100 + p) * ref

/-- `x` is within `tol` of `ref` (same unit). -/
def tol (x ref t : Int) : Prop := ref - t ≤ x ∧ x ≤ ref + t

/-! ## Replacement silencers: arts. 323, 328, 355, 361 -/

/-- The representative motorcycle, fitted with a silencer of the same type as the original. Levels in 0,1 dB (A). -/
structure Motociclo where
  /-- type-approved in conformity with the chapter -/
  homologadoCapitulo : Bool
  ruidoMarcha : Int
  ruidoImobilizado : Int
  /-- limit of art. 279 -/
  limite279 : Int
  /-- value found at type-approval and shown on the manufacturer's plate, if there is one -/
  chapa : Option Int
  /-- limit that applied to this model at its first registration -/
  limitePrimeiraMatricula : Int

/-- The stationary noise exceeds the plate value by at most 3 dB (A); false without a plate value. -/
def imobilizadoOk (v : Motociclo) : Prop := ∃ c, v.chapa = some c ∧ v.ruidoImobilizado ≤ c + 30

/-- Source: DL 86-A/2010 [anexo] art. 323 c) i) a iv) (vigor 1900-01-01). The motorcycle may be used: if its model was
approved under the chapter, at most 1 dB (A) over the limit when moving and 3 dB (A) over the plate when stationary; if
not, at most 1 dB (A) over the limit in force at first registration. -/
def motocicloServe (v : Motociclo) : Prop :=
  if v.homologadoCapitulo then v.ruidoMarcha ≤ v.limite279 + 10 ∧ imobilizadoOk v
  else v.ruidoMarcha ≤ v.limitePrimeiraMatricula + 10

/-- Source: DL 86-A/2010 [anexo] art. 323 c) i) a iv) (vigor 1900-01-01). Same rule as printed: ii) and iii) are separate
prescriptions with no condition, iv) is added for models not approved under the chapter. -/
def motocicloServeLiteral (v : Motociclo) : Prop :=
  v.ruidoMarcha ≤ v.limite279 + 10 ∧ imobilizadoOk v ∧
  (v.homologadoCapitulo = false → v.ruidoMarcha ≤ v.limitePrimeiraMatricula + 10)

/-- The printed numbering only matters for models not approved under the chapter: they would also have to meet the
current limit and a plate value. -/
theorem art323_leituras (v : Motociclo) :
    motocicloServeLiteral v ↔ motocicloServe v ∧
      (v.homologadoCapitulo = false → v.ruidoMarcha ≤ v.limite279 + 10 ∧ imobilizadoOk v) := by
  unfold motocicloServeLiteral motocicloServe
  cases v.homologadoCapitulo <;> simp [and_assoc, and_comm, and_left_comm]

/-- What the applicant hands over. -/
structure Entrega where
  amostras : Nat
  /-- an exhaust device like the one fitted originally when the approval certificate was issued -/
  escapeDeOrigem : Bool
  motociclo : Option Motociclo
  /-- a separate engine identical to the motorcycle's -/
  motorSeparado : Bool

/-- Source: DL 86-A/2010 [anexo] art. 323 (vigor 1900-01-01). If the technical service asks, the applicant hands over two
samples, an original-type exhaust, a suitable motorcycle and, if the authorities find it necessary, a separate engine. -/
def entregaCumprida (pedidoDoServico motorNecessario : Bool) (e : Entrega) : Prop :=
  pedidoDoServico = true →
    2 ≤ e.amostras ∧ e.escapeDeOrigem = true ∧ (∃ v, e.motociclo = some v ∧ motocicloServe v) ∧
    (motorNecessario = true → e.motorSeparado = true)

/-- Maximum effective power and top speed with each silencer, and how they were obtained. -/
structure Comparacao where
  /-- the original silencer used for comparison is as new as the replacement -/
  origemIgualmenteNovo : Bool
  /-- both silencers were mounted in turn on the same prescribed vehicle, in the same conditions -/
  montadosSucessivamente : Bool
  /-- measured through the engine's power curve -/
  curvaDePotencia : Bool
  potSubst : Nat
  potOrigem : Nat
  velSubst : Nat
  velOrigem : Nat

/-- The comparison is valid and power and top speed deviate by at most ± 5 % from the original. -/
def desvioAte5 (c : Comparacao) : Prop :=
  c.origemIgualmenteNovo = true ∧ c.montadosSucessivamente = true ∧ c.curvaDePotencia = true ∧
  dentroDe 5 c.potSubst c.potOrigem ∧ dentroDe 5 c.velSubst c.velOrigem

/-- Source: DL 86-A/2010 [anexo] art. 328 n.os 1 a 4 (vigor 1900-01-01). Motorcycle silencer: behaviour comparable to the
original, tested on the motorcycle of art. 323 c), power and top speed within ± 5 %. -/
def comportamentoMotociclo (v : Motociclo) (comparavel : Bool) (c : Comparacao) : Prop :=
  comparavel = true ∧ motocicloServe v ∧ desvioAte5 c

/-- Source: DL 86-A/2010 [anexo] art. 355 n.os 1 a 4 (vigor 1900-01-01). Same rule for three-wheel mopeds and tricycles;
`veiculo350c` says that the vehicle is the one described in art. 350 c). -/
def comportamentoVeiculo (veiculo350c comparavel : Bool) (c : Comparacao) : Prop :=
  comparavel = true ∧ veiculo350c = true ∧ desvioAte5 c

inductive Peca | dispositivo | componente | pecaDeFixacao | tubo
  deriving DecidableEq

structure Marca where
  presente : Bool
  indelevel : Bool
  /-- clearly legible even with the device mounted on the vehicle -/
  legivelMontado : Bool

def Marca.ok (x : Marca) : Prop := x.presente = true ∧ x.indelevel = true ∧ x.legivelMontado = true

structure Marcacao where
  /-- a) trade mark or trade name of the manufacturer of the device and its components -/
  fabricante : Marca
  /-- b) trade description given by the manufacturer -/
  denominacao : Marca
  /-- c) approval mark -/
  homologacao : Marca
  /-- made up and affixed according to art. 12 of the Regulation approved by DL 30/2002 -/
  conformeArt12 : Bool
  /-- completed with the additional information of art. 364 -/
  informacoes364 : Bool
  /-- smallest dimension of the letter "a" -/
  letraA : Nat
  numerosHomologacao : Nat

/-- Source: DL 86-A/2010 [anexo] art. 361 n.os 1 a 3 (vigor 1900-01-01). Non-original exhausts and components, except fixing
parts and pipes, carry three indelible marks legible when mounted, letter "a" of at least 3 mm. Several approval numbers
are for a component approved as part of several replacement devices (`deVariosDispositivos`). -/
def marcacaoOk (p : Peca) (deVariosDispositivos : Bool) (x : Marcacao) : Prop :=
  (p = .dispositivo ∨ p = .componente) →
    x.fabricante.ok ∧ x.denominacao.ok ∧ x.homologacao.ok ∧ x.conformeArt12 = true ∧ x.informacoes364 = true ∧
    mm 3 ≤ x.letraA ∧
    (1 < x.numerosHomologacao → p = .componente ∧ deVariosDispositivos = true)

/-! ## Noise of the moving vehicle: arts. 334 to 336 -/

/-- Source: DL 86-A/2010 [anexo] art. 334 n.º 1 (vigor 1900-01-01). The level may not exceed the limit of art. 279 for the
vehicle (parameter: the table is in anexo LIII). -/
def respeitaLimite (nivel limite279 : Int) : Prop := nivel ≤ limite279

structure Sonometro where
  /-- precision sound level meter of the model in CEI publication 179, 2nd edition -/
  cei179 : Bool
  respostaRapida : Bool
  ponderacaoA : Bool
  /-- calibrated with a suitable sound source, following the manufacturer, at the start and at the end of the series -/
  calibradoInicio : Bool
  calibradoFim : Bool

/-- Source: DL 86-A/2010 [anexo] art. 334 n.º 2 a) e b) (vigor 1900-01-01). A series of measurements is taken with a
precision meter, fast response, weighting A, calibrated before and after; engine and vehicle speeds are known to ± 3 %. -/
def aparelhosOk (s : Sonometro) (rotLida rotReal velLida velReal : Nat) : Prop :=
  s.cei179 = true ∧ s.respostaRapida = true ∧ s.ponderacaoA = true ∧
  s.calibradoInicio = true ∧ s.calibradoFim = true ∧
  dentroDe 3 rotLida rotReal ∧ dentroDe 3 velLida velReal

structure EstadoVeiculo where
  /-- running order: coolant, lubricants, fuel, tools, spare wheel and driver -/
  ordemDeMarcha : Bool
  /-- engine brought to normal temperature before the measurements -/
  temperaturaNormal : Bool
  comCarga : Bool
  comReboque : Bool
  /-- the trailer or semi-trailer cannot be separated from the vehicle -/
  indissociavel : Bool

/-- Source: DL 86-A/2010 [anexo] art. 335 n.º 1 (vigor 1900-01-01). Vehicle in running order, warm, unladen, and without
trailer or semi-trailer unless inseparable. -/
def estadoOk (v : EstadoVeiculo) : Prop :=
  v.ordemDeMarcha = true ∧ v.temperaturaNormal = true ∧ v.comCarga = false ∧
  (v.comReboque = true → v.indissociavel = true)

structure Terreno where
  /-- flat central acceleration track in a practically flat test area -/
  plano : Bool
  seca : Bool
  ruidoDeRodagemFraco : Bool
  /-- deviation from free-field conditions between the source at mid-track and the microphone, in 0,1 dB -/
  desvioCampoLivre : Nat
  /-- distances from the centre of the track to the important reflecting objects (hedges, rocks, bridges, buildings) -/
  reflectores : List Nat
  /-- surface complies with section VII -/
  revestimentoSeccaoVII : Bool
  obstaculoJuntoAoMicrofone : Bool
  pessoaEntreMicrofoneEFonte : Bool
  observadorAlteraLeitura : Bool

/-- Source: DL 86-A/2010 [anexo] art. 335 n.º 2 c) (vigor 1900-01-01). Free field within 1 dB; taken as met when no important
reflecting object lies within 50 m of the centre of the track. -/
def campoLivre (t : Terreno) : Prop := t.desvioCampoLivre ≤ 10 ∨ ∀ d ∈ t.reflectores, metros 50 < d

/-- Source: DL 86-A/2010 [anexo] art. 335 n.º 2 (vigor 1900-01-01). All conditions on the test ground. -/
def terrenoOk (t : Terreno) : Prop :=
  t.plano = true ∧ t.seca = true ∧ t.ruidoDeRodagemFraco = true ∧ campoLivre t ∧ t.revestimentoSeccaoVII = true ∧
  t.obstaculoJuntoAoMicrofone = false ∧ t.pessoaEntreMicrofoneEFonte = false ∧ t.observadorAlteraLeitura = false

/-- Source: DL 86-A/2010 [anexo] art. 335 n.º 3 a) e c) (vigor 1900-01-01). No unfavourable weather, no effect of gusts; a
wind shield is allowed if its effect on the microphone is taken into account. -/
def atmosferaOk (desfavoravel afectadoPorRajadas proteccao influenciaConsiderada : Bool) : Prop :=
  desfavoravel = false ∧ afectadoPorRajadas = false ∧ (proteccao = true → influenciaConsiderada = true)

inductive Tratamento | invalida | comCorreccao | semCorreccao
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 335 n.º 3 b) e d) (vigor 1900-01-01). Other sources and wind must be at least 10 dB (A)
below the vehicle; from 10 to 16 dB the reading is corrected; above 16 dB it is used as read. -/
def tratamento (medido ambiente : Int) : Tratamento :=
  if medido - ambiente < 100 then .invalida
  else if medido - ambiente ≤ 160 then .comCorreccao
  else .semCorreccao

/-- Source: DL 86-A/2010 [anexo] art. 335 n.º 3 d) (vigor 1900-01-01). Value used: the reading less the correction of the graph
in anexo LIX n.º 1, given as a function of the difference; `none` if the measurement is not valid. -/
def valorCorrigido (grafico : Int → Int) (medido ambiente : Int) : Option Int :=
  match tratamento medido ambiente with
  | .invalida => none
  | .comCorreccao => some (medido - grafico (medido - ambiente))
  | .semCorreccao => some medido

/-- Source: DL 86-A/2010 [anexo] art. 336 n.º 1 (vigor 1900-01-01). At least two valid measurements on each side; a measurement
with a peak abnormally far from the general level is not valid. Each entry says whether there was such a peak. -/
def medicoesSuficientes (esquerda direita : List Bool) : Prop :=
  2 ≤ (esquerda.filter (· == false)).length ∧ 2 ≤ (direita.filter (· == false)).length

/-- Source: DL 86-A/2010 [anexo] art. 336 n.º 2 (vigor 1900-01-01). Microphone 7,5 m ± 0,2 m from line CC' and 1,2 m ± 0,1 m above
the ground. -/
def microfoneOk (distCC altura : Int) : Prop := tol distCC (mm 7500) (mm 200) ∧ tol altura (mm 1200) (mm 100)

inductive Acelerador | velocidadeEstabilizada | plenaCarga | marchaLenta
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 336 n.º 2 a) e c) (vigor 1900-01-01). Throttle by position along the track, with AA' at 0 and
BB' at `bb`: full load from the front reaching AA' until the rear reaches BB', then idle. For two inseparable elements
the rear is that of the first one, the semi-trailer being ignored. -/
def acelerador (bb frente traseira traseiraSemReboque : Int) (articulado : Bool) : Acelerador :=
  let tr := if articulado then traseiraSemReboque else traseira
  if frente < 0 then .velocidadeEstabilizada else if tr < bb then .plenaCarga else .marchaLenta

/-- Source: DL 86-A/2010 [anexo] art. 336 n.º 2 b) (vigor 1900-01-01). The vehicle goes straight, its median plane as close as
possible to line CC'. -/
def trajectoriaOk (linhaRecta maisProximoPossivelDeCC : Bool) : Prop :=
  linhaRecta = true ∧ maisProximoPossivelDeCC = true

/-- Source: DL 86-A/2010 [anexo] art. 336 n.º 3 a) e b) ii) (vigor 1900-01-01). Approach speed with no gearbox or a manual one:
the lowest of the road speeds at 3/4 of the maximum-power engine speed `s` and at 3/4 of the maximum allowed by the
governor `reg` (if any), and 50 km/h. `v` gives the road speed in m/h at an engine speed in quarters of r.p.m. -/
def velocidadeAproximacao (v : Nat → Nat) (s : Nat) (reg : Option Nat) : Nat :=
  let a := min (v (3 * s)) 50000
  match reg with
  | none => a
  | some r => min a (v (3 * r))

/-- Source: DL 86-A/2010 [anexo] art. 336 n.º 3 c) (vigor 1900-01-01). Automatic gearbox: the lower of 50 km/h and 3/4 of the top
speed, in quarters of m/h (`vmax` in m/h). -/
def velocidadeAutomaticaQuartos (vmax : Nat) : Nat := min (4 * 50000) (3 * vmax)

/-- The 3/4 rule decides only for vehicles with a top speed below 66,7 km/h. -/
theorem art336_automatica_limiar (vmax : Nat) :
    velocidadeAutomaticaQuartos vmax < 4 * 50000 ↔ 3 * vmax < 200000 := by
  unfold velocidadeAutomaticaQuartos; omega

structure Posicao where
  /-- mean acceleration of the vehicle between AA' and BB' -/
  aceleracao : Int
  /-- used only for braking, parking or similar slow manoeuvres -/
  soManobras : Bool

/-- Source: DL 86-A/2010 [anexo] art. 336 n.º 3 c) i) e ii) (vigor 1900-01-01). Selector position: the forward position with the
highest mean acceleration, leaving out those used only for slow manoeuvres. -/
def posicaoCorrecta (ps : List Posicao) (p : Posicao) : Prop :=
  p ∈ ps ∧ p.soManobras = false ∧ ∀ q ∈ ps, q.soManobras = false → q.aceleracao ≤ p.aceleracao

inductive Relacao
  | engrenar (g : Nat)
  /-- the text prescribes the third gear and the gearbox has none -/
  | terceiraInexistente
  /-- every gear from the third up exceeds the maximum-power engine speed -/
  | nenhumaPermite
  /-- the text has no rule for this number of ratios -/
  | semRegra
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 336 n.º 3 b) e i) (vigor 1900-01-01). Manual gearbox with `n` ratios, auxiliary overdrives not
counted: with two, three or four ratios the third gear, or the first higher one with which the engine does not exceed its
maximum-power speed before BB' (`excede g`). Taken word for word. -/
def relacaoManual (n : Nat) (excede : Nat → Bool) : Relacao :=
  if n < 2 ∨ 4 < n then .semRegra
  else if n = 2 then .terceiraInexistente
  else if excede 3 = false then .engrenar 3
  else if n = 4 ∧ excede 4 = false then .engrenar 4
  else .nenhumaPermite

/-- Source: DL 86-A/2010 [anexo] art. 336 n.º 3 b) i) (vigor 1900-01-01). With a two-ratio differential, the ratio that gives the
higher vehicle speed is used. -/
def diferencial (velA velB : Nat) : Nat := max velA velB

/-- Finding: a gearbox with two ratios is told to use a third gear. -/
theorem art336_duas_relacoes (excede : Nat → Bool) : relacaoManual 2 excede = .terceiraInexistente := by
  simp [relacaoManual]

/-- Finding: with five ratios or more the text prescribes no gear. -/
theorem art336_cinco_ou_mais (n : Nat) (h : 5 ≤ n) (excede : Nat → Bool) : relacaoManual n excede = .semRegra := by
  unfold relacaoManual; rw [if_pos (by omega)]

/-- Finding: the rule can select a gear only for gearboxes with three or four ratios. -/
theorem art336_so_tres_ou_quatro (n : Nat) :
    (∃ excede g, relacaoManual n excede = .engrenar g) ↔ n = 3 ∨ n = 4 := by
  constructor
  · rintro ⟨e, g, h⟩
    by_cases h1 : n < 2 ∨ 4 < n
    · simp [relacaoManual, h1] at h
    · by_cases h2 : n = 2
      · subst h2; simp [relacaoManual] at h
      · omega
  · rintro (rfl | rfl) <;> exact ⟨fun _ => false, 3, by decide⟩

/-! ## Noise of the stationary vehicle: arts. 339 and 340 -/

structure Imobilizado where
  temperaturaNormal : Bool
  /-- someone interfered with an automatic fan during the measurement -/
  intervencaoNoVentilador : Bool
  pontoMorto : Bool
  /-- zone with important acoustic disturbance -/
  perturbacaoAcustica : Bool
  /-- track of earth compacted by roller -/
  terraCompactada : Bool
  /-- smallest distance from the vehicle's outline (handlebar excluded) to the sides of the rectangular ground -/
  margem : Nat
  /-- important obstacle in the rectangle, including any person other than the observer and the driver -/
  obstaculoNoRectangulo : Bool
  /-- vehicle placed inside the rectangle -/
  dentroDoRectangulo : Bool
  /-- distance from the microphone to the nearest stone kerb, if there is one -/
  distBorda : Option Nat
  /-- level to be measured and level caused by ambient noise and wind -/
  nivel : Int
  ambiente : Int
  painelVento : Bool
  influenciaConsiderada : Bool

/-- Source: DL 86-A/2010 [anexo] art. 339 n.os 1 a 3 (vigor 1900-01-01). Conditions for measuring a stationary vehicle: warm engine,
neutral gear, 3 m clear rectangle, microphone 1 m or more from any kerb, ambient noise and wind at least 10 dB (A) lower. -/
def imobilizadoCondicoes (c : Imobilizado) : Prop :=
  c.temperaturaNormal = true ∧ c.intervencaoNoVentilador = false ∧ c.pontoMorto = true ∧
  c.perturbacaoAcustica = false ∧ c.terraCompactada = false ∧
  metros 3 ≤ c.margem ∧ c.obstaculoNoRectangulo = false ∧ c.dentroDoRectangulo = true ∧
  (∀ d, c.distBorda = some d → metros 1 ≤ d) ∧
  c.ambiente + 100 ≤ c.nivel ∧ (c.painelVento = true → c.influenciaConsiderada = true)

/-- Source: DL 86-A/2010 [anexo] art. 340 n.º 1 e n.º 3 d) (vigor 1900-01-01). At each point at least three measurements; each
list holds the meter's indications from the steady speed to the end of the deceleration. -/
def medicoesPorPonto (ms : List (List Int)) : Prop := 3 ≤ ms.length ∧ ∀ l ∈ ms, l ≠ []

/-- Source: DL 86-A/2010 [anexo] art. 340 n.º 3 d) (vigor 1900-01-01). The result of one measurement is the highest indication. -/
def resultadoMedicao (indicacoes : List Int) : Option Int := indicacoes.max?

/-- Source: DL 86-A/2010 [anexo] art. 340 n.º 2 a) (vigor 1900-01-01). Microphone height: that of the exhaust outlet, never below
0,2 m. -/
def alturaMicrofone (saida : Nat) : Nat := max saida (mm 200)

structure Colocacao where
  orientadoParaSaida : Bool
  /-- distance from the diaphragm to the outlet -/
  distancia : Nat
  eixoParaleloAPista : Bool
  /-- angle with the vertical plane of the gas flow -/
  angulo : Int
  /-- distance from the microphone to the outline (handlebar excluded) on the side chosen, and on the other side -/
  contornoLadoEscolhido : Nat
  contornoOutroLado : Nat

/-- Source: DL 86-A/2010 [anexo] art. 340 n.º 2 b) e c) (vigor 1900-01-01). Microphone facing the outlet at 0,5 m, axis parallel to
the track at 45º ± 10º, on the side that leaves it farther from the vehicle's outline. -/
def colocacaoOk (c : Colocacao) : Prop :=
  c.orientadoParaSaida = true ∧ c.distancia = mm 500 ∧ c.eixoParaleloAPista = true ∧ tol c.angulo 450 100 ∧
  c.contornoOutroLado ≤ c.contornoLadoEscolhido

inductive Saidas
  /-- one microphone position, at the outlet nearest to the outline or at the highest one -/
  | umaMedicao
  /-- separate measurements at each outlet, the highest value counts -/
  | porSaida
  /-- neither d) nor e) applies -/
  | naoPrevisto
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 340 n.º 2 d) e e) (vigor 1900-01-01). Several outlets, given the distances between the centres
of each pair: none above 0,3 m, one measurement; all above 0,3 m, one per outlet. -/
def regraSaidas (dist : List Nat) : Saidas :=
  if ∀ d ∈ dist, d ≤ mm 300 then .umaMedicao
  else if ∀ d ∈ dist, mm 300 < d then .porSaida
  else .naoPrevisto

/-- Source: DL 86-A/2010 [anexo] art. 340 n.º 2 e) (vigor 1900-01-01). With separate measurements only the highest value counts. -/
def resultadoPorSaida (valores : List Int) : Option Int := valores.max?

/-- Two outlets (one distance) always fall under d) or e). -/
theorem art340_duas_saidas (d : Nat) : regraSaidas [d] ≠ .naoPrevisto := by
  unfold regraSaidas
  by_cases h : d ≤ mm 300
  · simp [h]
  · have : mm 300 < d := by omega
    simp [h, this]

/-- Three outlets in line, `a` and `b` apart, neither over 0,3 m but over 0,3 m together, fall under neither rule. -/
theorem art340_saidas_mistas (a b : Nat) (ha : a ≤ mm 300) (h : mm 300 < a + b) :
    regraSaidas [a, b, a + b] = .naoPrevisto := by
  unfold regraSaidas
  rw [if_neg (by intro k; have := k (a + b) (by simp); omega),
    if_neg (by intro k; have := k a (by simp); omega)]

/-- Source: DL 86-A/2010 [anexo] art. 340 n.º 3 a) e b) (vigor 1900-01-01). Steady engine speed for the test, in quarters of r.p.m.:
S/2 if S is above 5000 r.p.m., 3S/4 otherwise. Then the throttle goes quickly to idle (n.º 3 c)). -/
def regimeQuartos (s : Nat) : Nat := if 5000 < s then 2 * s else 3 * s

/-- The test speed drops at the threshold: an engine with S between 5000 and 7500 r.p.m. is tested at a lower speed than
one with S = 5000. -/
theorem art340_degrau (s : Nat) (h : 5000 < s) : regimeQuartos s < regimeQuartos 5000 ↔ s < 7500 := by
  simp only [regimeQuartos, h, if_true]; simp; omega

/-! ## Fibrous materials: arts. 342 and 343 -/

/-- A piece of the conditioned material: the smallest square opening it passes through, and its mass. -/
structure Fragmento where
  abertura : Nat
  massa : Nat

def massaTotal (l : List Fragmento) : Nat := (l.map (·.massa)).sum

/-- Mass retained by a sieve with the given mesh: the pieces that need a larger opening. -/
def massaRetida (malha : Nat) (l : List Fragmento) : Nat := massaTotal (l.filter (fun f => malha < f.abertura))

/-- At least 98 % of the material is retained by the sieve. -/
def retencao98 (malha : Nat) (l : List Fragmento) : Prop := 98 * massaTotal l ≤ 100 * massaRetida malha l

structure EnsaioFibras where
  /-- oven: temperature and hours -/
  tempForno : Int
  horasForno : Nat
  /-- mean length, diameter or density of the fibres went down -/
  fibrasDiminuiram : Bool
  fragmentos : List Fragmento
  iso3310 : Bool
  iso2599 : Bool
  massaAntes : Nat
  massaDepois : Nat
  horasImersao : Nat
  tempImersao : Int
  /-- synthetic condensate: ml of HBr 1 N, ml of H2SO4 1 N, final volume after adding distilled water -/
  hbr : Nat
  h2so4 : Nat
  volume : Nat
  /-- washed with distilled water before weighing; drying temperature and hours -/
  lavado : Bool
  tempSecagem : Int
  horasSecagem : Nat
  /-- material placed in parts of the silencer crossed by the exhaust gases -/
  atravessadoPorGases : Bool

/-- Source: DL 86-A/2010 [anexo] art. 342 n.º 3 (vigor 1900-01-01). Tests of the fibres: not in the gas path; 650 ± 5 ºC for 4 hours
without loss of length, diameter or density; 98 % retained by a sieve of `malha`; at most 10,5 % of mass lost after 24 hours
at 90 ± 5 ºC in the condensate; washed and dried at 105 ºC for one hour before weighing. -/
def fibrasOk (malha : Nat) (e : EnsaioFibras) : Prop :=
  e.atravessadoPorGases = false ∧
  tol e.tempForno 6500 50 ∧ e.horasForno = 4 ∧ e.fibrasDiminuiram = false ∧
  retencao98 malha e.fragmentos ∧ e.iso3310 = true ∧ e.iso2599 = true ∧
  895 * e.massaAntes ≤ 1000 * e.massaDepois ∧ e.horasImersao = 24 ∧ tol e.tempImersao 900 50 ∧
  e.hbr = 10 ∧ e.h2so4 = 10 ∧ e.volume = 1000 ∧
  e.lavado = true ∧ e.tempSecagem = 1050 ∧ e.horasSecagem = 1

/-- Source: DL 86-A/2010 [anexo] art. 342 n.º 3 b) (vigor 1900-01-01). Nominal mesh as printed: "250 mm". -/
def malhaImpressa : Nat := mm 250

/-- Source: DL 86-A/2010 [anexo] art. 342 n.os 1 e 2 (vigor 1900-01-01). Fibrous materials may be used only if free of asbestos, held
in place for the life of the silencer, and either the noise limit is met after removing them and the tests of n.º 3 are
passed, or the system was conditioned by art. 343 (`art343`). -/
def materiaisFibrososPermitidos (amianto mantidosNoLugar : Bool) (ruidoSemFibras limite279 : Int) (e : EnsaioFibras)
    (art343 : Prop) : Prop :=
  amianto = false ∧ mantidosNoLugar = true ∧
  ((respeitaLimite ruidoSemFibras limite279 ∧ fibrasOk malhaImpressa e) ∨ art343)

/-- Finding, a wrong unit: with the printed 250 mm, the requirement cannot be met when every piece
passes through a 250 mm opening. With the micrometres of art. 315 the test is an ordinary one. -/
theorem art342_peneira_250mm_impossivel (l : List Fragmento) (h : ∀ f ∈ l, f.abertura ≤ mm 250)
    (hm : 0 < massaTotal l) : ¬ retencao98 malhaImpressa l := by
  have : l.filter (fun f => malhaImpressa < f.abertura) = [] := by
    rw [List.filter_eq_nil_iff]
    intro f hf
    have := h f hf
    simp only [malhaImpressa, decide_eq_true_eq]
    omega
  unfold retencao98 massaRetida
  rw [this]
  simp only [massaTotal, List.map_nil, List.sum_nil] at *
  omega

/-- The same material can pass with the 250 micrometre mesh that art. 315 n.º 3 b) prints for motorcycles. -/
theorem art342_passa_com_250_micrometros :
    retencao98 250 [⟨mm 5, 99⟩, ⟨100, 1⟩] ∧ ¬ retencao98 malhaImpressa [⟨mm 5, 99⟩, ⟨100, 1⟩] := by
  constructor
  · simp [retencao98, massaRetida, massaTotal, mm]
  · exact art342_peneira_250mm_impossivel _ (by simp [mm]) (by simp [massaTotal])

structure Pulsacoes where
  /-- on the vehicle on a roller bench, or on the engine on a test bench -/
  montagemOk : Bool
  /-- equipment of figure 3 at the exhaust outlet, or other equipment with comparable results -/
  equipamentoOk : Bool
  interrupcoes : Nat
  /-- distance downstream of the inlet flange at which back pressure is measured -/
  distFlange : Nat
  /-- back pressures in mbar: maximum before the engine stops, at valve opening, at closing, stabilised with valve open -/
  pMax : Nat
  pAbertura : Nat
  pFecho : Nat
  pEstabilizada : Nat
  /-- timer set for the gas discharge time that follows from the valve rule -/
  releOk : Bool
  /-- engine speed S of maximum power and test engine speed -/
  s : Nat
  regime : Nat
  /-- power shown by the dynamometer and full-throttle power at 75 % of S -/
  potencia : Nat
  potenciaPlena75 : Nat
  drenagensObturadas : Bool
  horas : Nat

/-- Source: DL 86-A/2010 [anexo] art. 343 n.º 1 b) iv) (vigor 1900-01-01). The valve opens at 0,35 to 0,40 bar or, if the engine
cannot reach that, at 90 % of the maximum back pressure; it closes when the pressure is within 10 % of the value stabilised
with the valve open. -/
def valvulaOk (p : Pulsacoes) : Prop :=
  mm 100 ≤ p.distFlange ∧
  (if 350 ≤ p.pMax then 350 ≤ p.pAbertura ∧ p.pAbertura ≤ 400 else 10 * p.pAbertura = 9 * p.pMax) ∧
  dentroDe 10 p.pFecho p.pEstabilizada

/-- Source: DL 86-A/2010 [anexo] art. 343 n.º 1 b) (vigor 1900-01-01). Conditioning by pulsation: 2500 interruptions at 75 % of S and
half of the full-throttle power at that speed, drains closed, finished in 48 hours (cooling periods every hour are allowed). -/
def pulsacoesOk (p : Pulsacoes) : Prop :=
  p.montagemOk = true ∧ p.equipamentoOk = true ∧ p.interrupcoes = 2500 ∧ valvulaOk p ∧ p.releOk = true ∧
  4 * p.regime = 3 * p.s ∧ 2 * p.potencia = p.potenciaPlena75 ∧ p.drenagensObturadas = true ∧ p.horas ≤ 48

/-- Cooling of engine and silencer during bench conditioning. -/
structure Arrefecimento where
  pedidoDoFabricante : Bool
  /-- distance of the measuring point from the gas outlet -/
  distSaida : Nat
  temp : Int
  /-- temperature there at 110 km/h, and at 75 % of S, in the highest gear -/
  temp110 : Int
  temp75S : Int

structure Banco where
  /-- mounted on an engine representative of the type of vehicle, on the test bench -/
  motorRepresentativo : Bool
  /-- hours of pause after each cycle: one entry per cycle -/
  pausas : List Nat
  /-- each cycle has the six phases, with the conditions and durations of anexo LIX n.º 7 -/
  seisFases : Bool
  arrefecimento : Option Arrefecimento
  /-- (read, true) pairs for the vehicle speed and/or the engine speed -/
  determinacoes : List (Nat × Nat)

/-- Source: DL 86-A/2010 [anexo] art. 343 n.º 1 c) (vigor 1900-01-01). Bench conditioning: the number of cycles of anexo LIX n.º 6
(`ciclos`), each followed by at least six hours of pause; cooling only at the maker's request and no cooler reference than
110 km/h or 75 % of S; speeds known to ± 3 %. -/
def bancoOk (ciclos : Nat) (b : Banco) : Prop :=
  b.motorRepresentativo = true ∧ b.pausas.length = ciclos ∧ (∀ h ∈ b.pausas, 6 ≤ h) ∧ b.seisFases = true ∧
  (∀ a, b.arrefecimento = some a →
    a.pedidoDoFabricante = true ∧ a.distSaida ≤ mm 100 ∧ (a.temp ≤ a.temp110 ∨ a.temp ≤ a.temp75S)) ∧
  (∀ d ∈ b.determinacoes, dentroDe 3 d.1 d.2)

inductive Condicionamento
  /-- a) continuous driving on the road, distance covered -/
  | estrada (distancia : Nat)
  | pulsacoes (p : Pulsacoes)
  | banco (b : Banco)

/-- Source: DL 86-A/2010 [anexo] art. 343 n.º 1 a), b) e c) (vigor 1900-01-01). Before testing, the system is brought to normal running
condition by one of three methods. `distMinima` and `ciclos` depend on the vehicle category (anexo LIX n.os 5 and 6). -/
def marchaNormal (distMinima ciclos : Nat) : Condicionamento → Prop
  | .estrada d => distMinima ≤ d
  | .pulsacoes p => pulsacoesOk p
  | .banco b => bancoOk ciclos b

/-! ## Test track: arts. 367, 368, 371, 372 -/

inductive LocalTarolo
  | pertoDasMarcas
  /-- about halfway between the wheel marks and the given microphone position -/
  | meioCaminho (microfone : Nat)
  | nasMarcas
  | outro
  deriving DecidableEq

structure Tarolo where
  /-- identifies the place on the surface -/
  posicao : Nat
  sitio : LocalTarolo
  /-- between lines AA and BB -/
  entreLinhas : Bool
  /-- residual voids, in milli-percent -/
  vazios : Nat

/-- Source: DL 86-A/2010 [anexo] art. 371 n.º 1 a) e b) (vigor 1900-01-01). Cores: between AA and BB, none in the wheel marks, at
least four different positions (more if lack of homogeneity is suspected), two near the wheel marks and one halfway to each
microphone position. The samples for absorption follow the same rules (n.º 2 b)). -/
def amostragemOk (suspeita : Bool) (microfones : List Nat) (ts : List Tarolo) : Prop :=
  (∀ t ∈ ts, t.entreLinhas = true ∧ t.sitio ≠ .nasMarcas) ∧
  (if suspeita then 4 < (ts.map (·.posicao)).eraseDups.length else 4 ≤ (ts.map (·.posicao)).eraseDups.length) ∧
  2 ≤ (ts.filter (fun t => t.sitio = .pertoDasMarcas)).length ∧
  ∀ k ∈ microfones, ∃ t ∈ ts, t.sitio = .meioCaminho k

/-- The mean of the values is at most `x`. -/
def mediaAte (x : Nat) (l : List Nat) : Prop := l ≠ [] ∧ l.sum ≤ x * l.length

/-- Source: DL 86-A/2010 [anexo] art. 371 n.º 1 c) (vigor 1900-01-01). Void content: the mean of the cores is compared with the 8 % of
art. 367 n.º 1, and no core may exceed 10 %. -/
def vaziosOk (ts : List Tarolo) : Prop :=
  mediaAte 8000 (ts.map (·.vazios)) ∧ ∀ t ∈ ts, t.vazios ≤ 10000

/-- The two limits are independent: a mean within 8 % can hide a core above 10 %. -/
theorem art371_media_nao_basta :
    ∃ ts : List Tarolo, amostragemOk false [1] ts ∧ mediaAte 8000 (ts.map (·.vazios)) ∧ ¬ vaziosOk ts := by
  refine ⟨[⟨1, .pertoDasMarcas, true, 11000⟩, ⟨2, .pertoDasMarcas, true, 6000⟩, ⟨3, .meioCaminho 1, true, 6000⟩,
    ⟨4, .outro, true, 6000⟩], ?_, ?_, ?_⟩
  · simp [amostragemOk]; decide
  · simp [mediaAte]
  · simp [vaziosOk]

/-- Absorption of one core: the maximum in 400-800 Hz and in 800-1600 Hz, in thousandths, each with its weight. -/
structure Absorcao where
  max400a800 : Nat
  peso1 : Nat
  max800a1600 : Nat
  peso2 : Nat

/-- Source: DL 86-A/2010 [anexo] art. 371 n.º 2 a) e c) (vigor 1900-01-01). Final absorption result at most `limite`: weighted mean of the
maxima of all cores in both frequency ranges. `tubo` says that they were measured by the impedance tube method of ISO/DIS
10534, at normal incidence, at least at the central frequencies of the third-octave bands. -/
def absorcaoAte (limite : Nat) (tubo : Bool) (l : List Absorcao) : Prop :=
  tubo = true ∧ 0 < (l.map (fun a => a.peso1 + a.peso2)).sum ∧
  (l.map (fun a => a.peso1 * a.max400a800 + a.peso2 * a.max800a1600)).sum ≤
    limite * (l.map (fun a => a.peso1 + a.peso2)).sum

/-- Whatever the weights, if no maximum exceeds the limit the final result does not either. -/
theorem art371_pesos_irrelevantes (limite : Nat) (l : List Absorcao)
    (hp : 0 < (l.map (fun a => a.peso1 + a.peso2)).sum)
    (h : ∀ a ∈ l, a.max400a800 ≤ limite ∧ a.max800a1600 ≤ limite) : absorcaoAte limite true l := by
  refine ⟨rfl, hp, ?_⟩
  clear hp
  induction l with
  | nil => simp
  | cons a t ih =>
    have h1 := h a (by simp)
    have h2 := ih (fun b hb => h b (by simp [hb]))
    simp only [List.map_cons, List.sum_cons]
    have e1 := Nat.mul_le_mul_left a.peso1 h1.1
    have e2 := Nat.mul_le_mul_left a.peso2 h1.2
    rw [Nat.mul_add, Nat.mul_add, Nat.mul_comm limite a.peso1, Nat.mul_comm limite a.peso2]
    omega

/-- Source: DL 86-A/2010 [anexo] art. 371 n.º 3 (vigor 1900-01-01). Texture depth: at least 10 evenly spaced positions along the wheel
marks; the mean is compared with the minimum depth (`minimo`). -/
def texturaPeloMenos (minimo : Nat) (espacadas : Bool) (l : List Nat) : Prop :=
  10 ≤ l.length ∧ espacadas = true ∧ minimo * l.length ≤ l.sum

structure Superficie where
  /-- cores, if void content was measured -/
  tarolos : Option (List Tarolo)
  /-- absorption, if measured: method followed and values per core -/
  absorcao : Option (Bool × List Absorcao)
  /-- texture: evenly spaced, and depths -/
  texturaEspacada : Bool
  textura : List Nat

/-- Source: DL 86-A/2010 [anexo] art. 367 n.º 1 (vigor 1900-01-01). Residual voids of at most 8 %, by the process of art. 371 n.º 1. -/
def requisitoVazios (s : Superficie) : Prop := ∃ ts, s.tarolos = some ts ∧ vaziosOk ts

/-- Source: DL 86-A/2010 [anexo] art. 367 n.º 2 (vigor 1900-01-01). Absorption coefficient of at most 0,10, by art. 371 n.º 2. -/
def requisitoAbsorcao (s : Superficie) : Prop := ∃ a, s.absorcao = some a ∧ absorcaoAte 100 a.1 a.2

/-- Source: DL 86-A/2010 [anexo] art. 367 n.os 1 a 3 (vigor 1900-01-01). The surface is accepted with voids of at most 8 % or, failing
that or measured alone, absorption of at most 0,10; in both cases with a texture depth of at least 0,4 mm. -/
def superficieAceite (s : Superficie) : Prop :=
  (requisitoVazios s ∨ requisitoAbsorcao s) ∧ texturaPeloMenos 400 s.texturaEspacada s.textura

/-- Source: DL 86-A/2010 [anexo] art. 367 n.º 5 a) (vigor 1900-01-01). Voids or absorption are checked when the surface is new; if it
complies then, no later check is needed. If not, it may come to comply later, so a later check decides. -/
def novoControloVazios (cumpriaQuandoNova : Bool) : Bool := !cumpriaQuandoNova

/-- Source: DL 86-A/2010 [anexo] art. 367 n.º 5 b) ii) (vigor 1900-01-01). The noise tests, and the second texture check, start at
least four weeks after construction. -/
def inicioEnsaiosPermitido (construcao inicio : Date) : Prop := construcao.toDays + 28 ≤ inicio.toDays

/-- Source: DL 86-A/2010 [anexo] art. 367 n.º 5 b) (vigor 1900-01-01). Dates of the texture checks: when new, at the start of the noise
tests, and then every 12 months (first `k` yearly checks). -/
def controlosTextura (construcao inicio : Date) (k : Nat) : List Date :=
  construcao :: inicio :: (List.range k).map (fun i => Law.Prazos.addMonths inicio (12 * (i + 1)))

/-- Track along the direction of travel: ends of the track and lines AA and BB, on one axis. -/
structure Pista where
  largura : Nat
  inicio : Int
  aa : Int
  bb : Int
  fim : Int
  /-- the zone used by the vehicles on the test section has the specified layer -/
  camadaEspecificada : Bool
  /-- margins adequate for safe and practical driving -/
  margensAdequadas : Bool

/-- Source: DL 86-A/2010 [anexo] art. 368 n.os 1 e 2 (vigor 1900-01-01). The track is at least 3 m wide and goes at least 10 m beyond
lines AA and BB at each end, with the specified layer and adequate margins. -/
def pistaOk (p : Pista) : Prop :=
  p.camadaEspecificada = true ∧ p.margensAdequadas = true ∧ metros 3 ≤ p.largura ∧
  p.inicio + metros 10 ≤ p.aa ∧ p.aa < p.bb ∧ p.bb + metros 10 ≤ p.fim

/-- Source: DL 86-A/2010 [anexo] art. 372 n.º 1 (vigor 1900-01-01). The surface reaches the required characteristics at least four weeks
after construction: before that date it cannot be counted on. -/
def caracteristicasAtingidas (construcao t : Date) : Prop := construcao.toDays + 28 ≤ t.toDays

/-- Source: DL 86-A/2010 [anexo] art. 372 n.º 1 (vigor 1900-01-01). Period in which tyre noise is expected to rise slightly: from 6 to
12 months after construction. An expectation, not a limit. -/
def janelaAumentoRuido (construcao t : Date) : Prop :=
  Law.Prazos.addMonths construcao 6 ≤ t ∧ t ≤ Law.Prazos.addMonths construcao 12

/-- Source: DL 86-A/2010 [anexo] art. 372 n.º 2 (vigor 1900-01-01). Debris or dust that could significantly reduce texture depth must be
removed. -/
def manutencaoOk (detritosSusceptiveis retirados : Bool) : Prop := detritosSusceptiveis = true → retirados = true

/-- Source: DL 86-A/2010 [anexo] art. 372 n.º 3 (vigor 1900-01-01). Repair: repaving the 3 m test strip is enough (the text says
"geralmente") if the zone outside it meets the voids or the absorption requirement. `none`: the strip alone is not enough. -/
def larguraReparacao (foraVazios foraAbsorcao : Bool) : Option Nat :=
  if foraVazios || foraAbsorcao then some (metros 3) else none

/-! ## Coupling: art. 379 -/

inductive Veiculo
  /-- `soUmaRodaInclina`: used with single-wheel trailers that lean with the vehicle -/
  | duasRodas (soUmaRodaInclina : Bool)
  | tresRodas
  | quadriciclo

/-- Symmetric range. -/
def ate (x lim : Int) : Prop := -lim ≤ x ∧ x ≤ lim

/-- Free articulation: `livre h v l` says that the position with horizontal rotation `h`, vertical `v` and lateral `l` is
reachable. Every position with `v` and `l` in the given ranges is free, for any rotation up to 90º to each side. -/
def combinacao (livre : Int → Int → Int → Prop) (vMax lMax : Int) : Prop :=
  ∀ h v l, ate h 900 → ate v vMax → ate l lMax → livre h v l

/-- Source: DL 86-A/2010 [anexo] art. 379 n.º 1 a) (vigor 1900-01-01). Device not mounted on the vehicle: 20º free up and down, at any
horizontal rotation up to 90º. -/
def oscilacaoVertical (livre : Int → Int → Int → Prop) : Prop := combinacao livre 200 0

/-- Source: DL 86-A/2010 [anexo] art. 379 n.º 1 b) (vigor 1900-01-01). Lateral movement to each side: 25º for three-wheel vehicles, 40º
for two-wheel vehicles; the text gives no value for quadricycles. -/
def oscilacaoLateral (livre : Int → Int → Int → Prop) : Veiculo → Prop
  | .duasRodas _ => combinacao livre 0 400
  | .tresRodas => combinacao livre 0 250
  | .quadriciclo => True

/-- Source: DL 86-A/2010 [anexo] art. 379 n.º 2 (vigor 1900-01-01). Combined movements: two wheels, 15º with 40º and 20º with 30º (except
with leaning single-wheel trailers); three wheels and quadricycles, 15º with 25º and 20º with 10º (vertical with lateral). -/
def combinacoes (livre : Int → Int → Int → Prop) : Veiculo → Prop
  | .duasRodas true => True
  | .duasRodas false => combinacao livre 150 400 ∧ combinacao livre 200 300
  | _ => combinacao livre 150 250 ∧ combinacao livre 200 100

/-- Source: DL 86-A/2010 [anexo] art. 379 n.º 3 (vigor 1900-01-01). Ball couplings can be engaged and released with the longitudinal axis
at 60º left or right, 10º up or down, or turned 10º about the axis. -/
def engateEsfera (engata : Int → Int → Int → Prop) : Prop :=
  (engata 600 0 0 ∧ engata (-600) 0 0) ∧ (engata 0 100 0 ∧ engata 0 (-100) 0) ∧ (engata 0 0 100 ∧ engata 0 0 (-100))

/-- N.º 1 adds nothing to n.º 2, except for two-wheel vehicles with leaning single-wheel trailers, which n.º 2 leaves out. -/
theorem art379_n2_implica_n1 (livre : Int → Int → Int → Prop) (v : Veiculo) (hv : v ≠ .duasRodas true)
    (h : combinacoes livre v) : oscilacaoVertical livre ∧ oscilacaoLateral livre v := by
  have mono : ∀ {a b c d : Int}, a ≤ c → b ≤ d → combinacao livre c d → combinacao livre a b := by
    intro a b c d h1 h2 hc x y z hx hy hz
    exact hc x y z hx (by unfold ate at *; omega) (by unfold ate at *; omega)
  match v, hv, h with
  | .duasRodas false, _, h => exact ⟨mono (by decide) (by decide) h.2, mono (by decide) (by decide) h.1⟩
  | .tresRodas, _, h => exact ⟨mono (by decide) (by decide) h.2, mono (by decide) (by decide) h.1⟩
  | .quadriciclo, _, h => exact ⟨mono (by decide) (by decide) h.2, trivial⟩

/-! ## Safety belt anchorages: arts. 386, 387, 390, 391, 394 -/

/-- A point in the vehicle: `x` forward, `y` lateral, `z` upwards. -/
structure Ponto where
  x : Int
  y : Int
  z : Int
  deriving DecidableEq

/-- How the strap reaches the structure. -/
inductive LigacaoPrecinta
  /-- the belt has a rigid part fixed to the lower anchorage; `p` is where the strap is fixed to that part -/
  | pecaRigida (p : Ponto)
  /-- strap guide on the structure; `p` is the middle of the guide where the strap leaves it towards the user -/
  | guia (p : Ponto)
  /-- straight to a retractor without a guide; `p` is where the reel axis meets the plane of the strap's centre line -/
  | retractor (p : Ponto)
  /-- none of these: the real anchorage -/
  | directa (p : Ponto)

/-- Source: DL 86-A/2010 [anexo] art. 386 d) i) a iii) (vigor 1900-01-01). Effective anchorage, the point used for the angles. -/
def fixacaoEfectiva : LigacaoPrecinta → Ponto
  | .pecaRigida p | .guia p | .retractor p | .directa p => p

/-- Source: DL 86-A/2010 [anexo] art. 386 f) e h) (vigor 1900-01-01). A seat offers one adult place, a bench at least two; a saddle is not
a seat for art. 387. -/
def numeroDeBancos (selim : Bool) (lugaresAdultos : Nat) : Nat := if selim then 0 else lugaresAdultos

/-- Source: DL 86-A/2010 [anexo] art. 386 f) e h) (vigor 1900-01-01). Bench seat: at least two adult places. -/
def bancoCorrido (selim : Bool) (lugaresAdultos : Nat) : Prop := selim = false ∧ 2 ≤ lugaresAdultos

/-- Source: DL 86-A/2010 [anexo] art. 386 g) (vigor 1900-01-01). Separate seats side by side form a group if the front anchorages of one
(`f1`) are level with or ahead of the rear ones of the other (`t2`) and level with or behind its front ones (`f2`). -/
def grupoDeBanco (ladoALado : Bool) (f1 t1 f2 t2 : Int) : Prop :=
  ladoALado = true ∧ ((t2 ≤ f1 ∧ f1 ≤ f2) ∨ (t1 ≤ f2 ∧ f2 ≤ f1))

/-- Source: DL 86-A/2010 [anexo] art. 386 n) (vigor 1900-01-01). Protected place: protection zones in the protection space with a total
area of at least 800 cm2 (areas in cm2). -/
def lugarProtegido (areas : List Nat) : Prop := 800 ≤ areas.sum

/-- Source: DL 86-A/2010 [anexo] art. 386 o) i) (vigor 1900-01-01). Protection zone in a transverse vertical plane: a continuous surface
such that a 165 mm sphere moved horizontally lengthwise through any of its points finds no opening in the protection space
to pass through. `passa q d`: a sphere of diameter `d` along the line through `q` passes. -/
def zonaDeProteccao (continua : Bool) (zona : Ponto → Prop) (passa : Ponto → Nat → Prop) : Prop :=
  continua = true ∧ ∀ q, zona q → ¬ passa q (mm 165)

/-- Source: DL 86-A/2010 [anexo] art. 386 o) (vigor 1900-01-01). Protection space as printed, the three limits joined by "ou":
coordinates from point H, in front of the seat. -/
def espacoLiteral (p : Ponto) : Prop :=
  0 ≤ p.x ∧ ((0 ≤ p.z ∧ p.z ≤ mm 400) ∨ ate p.y (mm 200) ∨ p.x ≤ mm 1300)

/-- Source: DL 86-A/2010 [anexo] art. 386 o) (vigor 1900-01-01). Protection space with the limits taken together: up to 400 mm above H,
400 mm wide centred on H, and behind the plane 1,30 m ahead of H. -/
def espacoCumulativo (p : Ponto) : Prop :=
  0 ≤ p.x ∧ (0 ≤ p.z ∧ p.z ≤ mm 400) ∧ ate p.y (mm 200) ∧ p.x ≤ mm 1300

/-- Finding that depends on the reading: with the printed «ou» as alternatives, the space has no
limit forwards, sideways or upwards. Taken together, the limits do bound it
(`art386o_cumulativo_limitado`). -/
theorem art386o_literal_ilimitado (d : Int) (h : 0 ≤ d) :
    espacoLiteral ⟨d, 0, 0⟩ ∧ espacoLiteral ⟨0, d, 0⟩ ∧ espacoLiteral ⟨0, 0, d⟩ := by
  refine ⟨⟨h, .inl ⟨by simp, by simp⟩⟩, ⟨by simp, .inl ⟨by simp, by simp⟩⟩, ⟨by simp, .inr (.inr (by simp))⟩⟩

/-- With the limits taken together it is a box 1,30 m long and 400 mm high, 200 mm to each side of H. -/
theorem art386o_cumulativo_limitado (p : Ponto) (h : espacoCumulativo p) :
    (0 ≤ p.x ∧ p.x ≤ mm 1300) ∧ (-(mm 200 : Int) ≤ p.y ∧ p.y ≤ mm 200) ∧ (0 ≤ p.z ∧ p.z ≤ mm 400) :=
  ⟨⟨h.1, h.2.2.2⟩, h.2.2.1, h.2.1⟩

/-- Source: DL 86-A/2010 [anexo] art. 391 n.º 4 (vigor 1900-01-01). The formula BR = 260 mm + 0,8 S is open to the manufacturer only when
S is 280 mm or more. -/
def formulaAlternativaPermitida (s : Nat) : Prop := mm 280 ≤ s

instance (s : Nat) : Decidable (formulaAlternativaPermitida s) := inferInstanceAs (Decidable (mm 280 ≤ s))

/-- Source: DL 86-A/2010 [anexo] art. 386 z) (vigor 1900-01-01). Height of point C above R: 450 mm, or 500 mm if S is not above 280 mm
and the manufacturer uses the other formula for BR. -/
def alturaC (s : Nat) (usaAlternativa : Bool) : Nat :=
  if s ≤ mm 280 ∧ usaAlternativa = true then mm 500 else mm 450

/-- Finding: when the other formula is allowed by art. 391 n.º 4, point C is at 500 mm only if S is exactly 280 mm. -/
theorem art386z_so_em_280 (s : Nat) (h : formulaAlternativaPermitida s) : alturaC s true = mm 500 ↔ s = mm 280 := by
  unfold formulaAlternativaPermitida at h
  unfold alturaC
  by_cases h' : s ≤ mm 280
  · simp only [mm] at *; simp [h']; omega
  · simp only [mm] at *; simp [h']; omega

/-- Which place the reference plane P belongs to; lateral coordinates from the vehicle's median plane. -/
inductive LugarP
  /-- place well defined by the seat's shape: median plane of the seat -/
  | definido (planoMedio : Int)
  /-- driver: centre of the steering wheel or handlebar, in its mean position if adjustable -/
  | condutor (volante : Int)
  /-- outer front passenger: mirror image of the driver's plane -/
  | passageiroFrente (volante : Int)
  /-- outer rear place: given by the manufacturer -/
  | lateralTras (indicado : Int) (passageirosBanco : Nat)

/-- Source: DL 86-A/2010 [anexo] art. 386 bb) i) e ii) (vigor 1900-01-01). Lateral position of reference plane P. -/
def planoP : LugarP → Int
  | .definido y => y
  | .condutor y => y
  | .passageiroFrente y => -y
  | .lateralTras y _ => y

/-- Source: DL 86-A/2010 [anexo] art. 386 bb) ii) (vigor 1900-01-01). The manufacturer's plane for an outer rear place is at least 200 mm
from the vehicle's median plane on a bench for two, 300 mm on a bench for more. -/
def planoPOk : LugarP → Prop
  | .lateralTras y n => (if n ≤ 2 then mm 200 else mm 300) ≤ y.natAbs
  | _ => True

/-- Source: DL 86-A/2010 [anexo] art. 386 bb) (vigor 1900-01-01). S: distance from an effective upper anchorage to plane P. -/
def distanciaS (fixacao : Ponto) (l : LugarP) : Nat := (fixacao.y - planoP l).natAbs

inductive Categoria | ciclomotorTresRodas | triciclo | quadricicloLigeiro | quadriciclo | outra
  deriving DecidableEq

/-- Two doubts about the exemption of art. 387 n.º 5. -/
structure Leitura387 where
  /-- the 250 kg limit also applies to three-wheel mopeds -/
  massaNosCiclomotores : Bool
  /-- "quadriciclos" includes light quadricycles -/
  incluiLigeiros : Bool

/-- Source: DL 86-A/2010 [anexo] art. 387 n.º 5 (vigor 1900-01-01). Exemption for three-wheel mopeds or quadricycles with an unladen mass of
at most 250 kg (mass in kg). -/
def isento (r : Leitura387) (massa : Nat) : Categoria → Prop
  | .ciclomotorTresRodas => r.massaNosCiclomotores = true → massa ≤ 250
  | .quadricicloLigeiro => r.incluiLigeiros = true ∧ massa ≤ 250
  | .quadriciclo => massa ≤ 250
  | _ => False

/-- Source: DL 86-A/2010 [anexo] art. 387 n.os 2 e 5 (vigor 1900-01-01). Belt anchorages are compulsory on all seats of three-wheel mopeds,
tricycles, light quadricycles and quadricycles, unless exempt. -/
def fixacoesObrigatorias (r : Leitura387) (c : Categoria) (massa : Nat) : Prop := c ≠ .outra ∧ ¬ isento r massa c

/-- The doubts matter exactly for three-wheel mopeds above 250 kg and light quadricycles up to 250 kg. -/
theorem art387_leituras (c : Categoria) (massa : Nat) :
    (∃ r r', fixacoesObrigatorias r c massa ∧ ¬ fixacoesObrigatorias r' c massa) ↔
      (c = .ciclomotorTresRodas ∧ 250 < massa) ∨ (c = .quadricicloLigeiro ∧ massa ≤ 250) := by
  constructor
  · rintro ⟨r, r', h, h'⟩
    cases c <;> simp_all [fixacoesObrigatorias, isento]
  · rintro (⟨rfl, h⟩ | ⟨rfl, h⟩)
    · exact ⟨⟨true, true⟩, ⟨false, true⟩, by simp [fixacoesObrigatorias, isento]; omega,
        by simp [fixacoesObrigatorias, isento]⟩
    · exact ⟨⟨true, false⟩, ⟨true, true⟩, by simp [fixacoesObrigatorias, isento],
        by simp [fixacoesObrigatorias, isento]; omega⟩

structure Assento where
  encosto : Bool
  /-- a support that helps to set the manikin's angle and can be taken as a backrest -/
  suporteComoEncosto : Bool
  /-- height above H, in H's vertical plane, of a side or transverse structural element behind H, if there is one -/
  elementoEstrutural : Option Nat

/-- Source: DL 86-A/2010 [anexo] art. 387 n.º 3 (vigor 1900-01-01). Three-point anchorages are required if the seat has a backrest (or
equivalent support) and a structural element behind H more than 450 mm high. -/
def exigeTresPontos (a : Assento) : Prop :=
  (a.encosto = true ∨ a.suporteComoEncosto = true) ∧ ∃ h, a.elementoEstrutural = some h ∧ mm 450 < h

inductive Fixacoes | nenhumas | subabdominal | tresPontos
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 387 n.os 1 a 5 (vigor 1900-01-01). What is installed on a seat is lawful: where anchorages are
compulsory, three points if n.º 3 applies and at least lap anchorages otherwise; whatever is installed, compulsory or not,
complies with the chapter (`cumpreCapitulo`). -/
def instalacaoLicita (r : Leitura387) (c : Categoria) (massa : Nat) (a : Assento) (f : Fixacoes)
    (cumpreCapitulo : Bool) : Prop :=
  (fixacoesObrigatorias r c massa → f ≠ .nenhumas ∧ (exigeTresPontos a → f = .tresPontos)) ∧
  (f ≠ .nenhumas → cumpreCapitulo = true)

/-- Seat data for art. 390; the angles α1 and α2 are listed for each normal position of use. -/
structure BancoCinto where
  corridoDeTras : Bool
  /-- adjustable by the system of art. 386 m) -/
  regulavel : Bool
  anguloEncosto : Int
  angulos : List (Int × Int)

/-- Source: DL 86-A/2010 [anexo] art. 390 n.º 2 (vigor 1900-01-01). Seats whose minimum angle is relaxed: rear benches and adjustable seats,
with a backrest angle below 20º. `encostoEmAmbos`: that condition also applies to the rear benches. -/
def minimoReduzido (encostoEmAmbos : Bool) (b : BancoCinto) : Prop :=
  (b.corridoDeTras = true ∧ (encostoEmAmbos = true → b.anguloEncosto < 200)) ∨
  (b.regulavel = true ∧ b.anguloEncosto < 200)

/-- Source: DL 86-A/2010 [anexo] art. 390 n.os 1 e 2 (vigor 1900-01-01). Both angles are between 30º and 80º in every normal position of use;
for the seats of n.º 2 the minimum is 20º and the maximum stays. -/
def angulosOk (encostoEmAmbos : Bool) (b : BancoCinto) : Prop :=
  ∀ a ∈ b.angulos, ∀ x, (x = a.1 ∨ x = a.2) →
    x ≤ 800 ∧ (300 ≤ x ∨ (minimoReduzido encostoEmAmbos b ∧ 200 ≤ x))

/-- The two readings of n.º 2 differ exactly for rear benches with a backrest angle of 20º or more that are not covered as
adjustable seats. -/
theorem art390_leituras (b : BancoCinto) :
    (minimoReduzido false b ∧ ¬ minimoReduzido true b) ↔ b.corridoDeTras = true ∧ 200 ≤ b.anguloEncosto := by
  unfold minimoReduzido
  by_cases h : b.anguloEncosto < 200
  · have : ¬ 200 ≤ b.anguloEncosto := by omega
    simp [h, this]
    intro h1 h2
    rcases h1 with h1 | h1
    · simp_all
    · exact h1
  · have : 200 ≤ b.anguloEncosto := by omega
    simp [h, this]

/-- Source: DL 86-A/2010 [anexo] art. 390 n.º 3 (vigor 1900-01-01). The longitudinal vertical planes through L1 and L2 are at least 350 mm
apart, and the seat's median plane passes between them, at least 120 mm from each (lateral coordinates). -/
def fixacoesInferioresOk (l1 l2 medio : Int) : Prop :=
  mm 350 ≤ (l1 - l2).natAbs ∧
  ((l1 + mm 120 ≤ medio ∧ medio + mm 120 ≤ l2) ∨ (l2 + mm 120 ≤ medio ∧ medio + mm 120 ≤ l1))

/-- Coordinates from R in the axes of art. 391 n.º 1: `u` up the reference line, `l` sideways towards the anchorage, `f`
perpendicular to both, forwards. -/
structure PontoJ where
  u : Int
  l : Int
  f : Int
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 391 n.º 1 a) a c) (vigor 1900-01-01). With a strap guide, the anchorage position is the one for which
the strap's centre line passes through J1: from R, 530 mm up the reference line, 120 mm towards the anchorage, 60 mm forwards. -/
def pontoJ1 : PontoJ := ⟨mm 530, mm 120, mm 60⟩

/-- Source: DL 86-A/2010 [anexo] art. 391 n.º 2 (vigor 1900-01-01). J2 is the mirror image of J1 in the longitudinal plane through the
manikin's reference line. -/
def pontoJ2 : PontoJ := { pontoJ1 with l := -pontoJ1.l }

/-- Source: DL 86-A/2010 [anexo] art. 391 n.º 3 (vigor 1900-01-01). Distance DR in tenths of a micrometre: 315 mm + 1,8 S, and 675 mm if S is
200 mm or less. -/
def dr (s : Nat) : Nat := if s ≤ mm 200 then 10 * mm 675 else 10 * mm 315 + 18 * s

/-- Source: DL 86-A/2010 [anexo] art. 391 n.º 4 (vigor 1900-01-01). Distance BR in tenths of a micrometre: 260 mm + S, or 260 mm + 0,8 S if the
manufacturer so chooses and S is 280 mm or more. -/
def br (s : Nat) (escolheAlternativa : Bool) : Nat :=
  if escolheAlternativa = true ∧ formulaAlternativaPermitida s then 10 * mm 260 + 8 * s else 10 * mm 260 + 10 * s

/-- The 675 mm of n.º 3 is a floor: the two branches meet at S = 200 mm, so there is no step. -/
theorem art391_dr_minimo (s : Nat) : dr s = max (10 * mm 675) (10 * mm 315 + 18 * s) := by
  unfold dr; simp only [mm]; split <;> omega

/-- D is always higher on the reference line than B, whichever formula is used, so the two planes cross it in order. -/
theorem art391_d_acima_de_b (s : Nat) (alt : Bool) : br s alt < dr s := by
  unfold dr br; simp only [mm]; split <;> split <;> omega

/-- Position of an upper effective anchorage relative to the planes of art. 391. Planes FN and FK are given by their angle with
the reference line and by the distance from R (0,1 micrometre) at which they cross it. -/
structure PosicaoSuperior where
  abaixoDeFN : (angulo : Int) → (distR : Nat) → Prop
  atrasDeFK : (angulo : Int) → (distR : Nat) → Prop
  /-- behind the transverse vertical plane through R -/
  atrasDeR : Prop
  /-- above the horizontal plane at the given height over R -/
  acimaDe : Nat → Prop

/-- Source: DL 86-A/2010 [anexo] art. 391 n.º 3 (vigor 1900-01-01). Below plane FN, at 65º to the reference line, or 60º on rear seats, that
crosses the line at D. -/
def condicaoFN (p : PosicaoSuperior) (s : Nat) (bancoDeTras : Bool) : Prop :=
  p.abaixoDeFN 650 (dr s) ∨ (bancoDeTras = true ∧ p.abaixoDeFN 600 (dr s))

/-- Source: DL 86-A/2010 [anexo] art. 391 n.º 4 (vigor 1900-01-01). Behind plane FK, at 120º to the reference line, that crosses it at B. -/
def condicaoFK (p : PosicaoSuperior) (s : Nat) (alternativa : Bool) : Prop := p.atrasDeFK 1200 (br s alternativa)

/-- Source: DL 86-A/2010 [anexo] art. 391 n.º 7 (vigor 1900-01-01). Above the horizontal plane through point C (art. 386 z)). -/
def condicaoC (p : PosicaoSuperior) (s : Nat) (alternativa : Bool) : Prop := p.acimaDe (alturaC s alternativa)

/-- Source: DL 86-A/2010 [anexo] art. 391 n.os 1 a 7 (vigor 1900-01-01). Upper effective anchorage: below FN, behind FK, S of at least
140 mm, behind R's transverse plane and above C. A strap guide places it by J1 (`guiaPorJ1`). The other formula for BR is used
only where allowed. -/
def fixacaoSuperiorOk (p : PosicaoSuperior) (s : Nat) (bancoDeTras alternativa usaGuia guiaPorJ1 : Bool) : Prop :=
  (usaGuia = true → guiaPorJ1 = true) ∧ (alternativa = true → formulaAlternativaPermitida s) ∧
  condicaoFN p s bancoDeTras ∧ condicaoFK p s alternativa ∧ mm 140 ≤ s ∧ p.atrasDeR ∧ condicaoC p s alternativa

/-- Squared distance from `b` to the mirror image of `a` in plane P (at lateral position `yP`). -/
def dist2Simetrico (yP : Int) (a b : Ponto) : Int :=
  (a.x - b.x) ^ 2 + (2 * yP - a.y - b.y) ^ 2 + (a.z - b.z) ^ 2

inductive LocalArnes
  /-- one anchorage; `zonaComum`: in the zone common to the two dihedra with edges through J1 and J2 (figure 2) -/
  | uma (zonaComum : Bool)
  /-- two anchorages, each in its proper dihedron or not -/
  | duas (f1 f2 : Ponto) (noDiedro1 noDiedro2 : Bool)

/-- Source: DL 86-A/2010 [anexo] art. 391 n.º 8 c) i) e ii) (vigor 1900-01-01). Harness belt: one anchorage in the zone common to both
dihedra, or two in their dihedra, each within 50 mm of the mirror image of the other in plane P. -/
def localArnesOk (yP : Int) : LocalArnes → Prop
  | .uma z => z = true
  | .duas a b d1 d2 => d1 = true ∧ d2 = true ∧ dist2Simetrico yP a b ≤ (mm 50 : Int) ^ 2

/-- Checking one anchorage against the mirror image of the other is the same as the reverse. -/
theorem art391_simetria (yP : Int) (a b : Ponto) : dist2Simetrico yP a b = dist2Simetrico yP b a := by
  unfold dist2Simetrico
  have e1 : b.x - a.x = -(a.x - b.x) := by omega
  have e2 : 2 * yP - b.y - a.y = 2 * yP - a.y - b.y := by omega
  have e3 : b.z - a.z = -(a.z - b.z) := by omega
  rw [e1, e2, e3]
  simp [Int.pow_succ, Int.neg_mul_neg]

/-- Source: DL 86-A/2010 [anexo] art. 391 n.º 8 (vigor 1900-01-01). Further upper anchorages are allowed if one of these holds: a) they meet
n.os 1 to 7; b) usable without tools, they meet n.os 6 and 7 and lie in the zone of figure 1 shifted 80 mm up or down
(`naZonaDeslocada` of that distance); c) for a harness belt, they meet n.º 7 if behind the transverse plane of the reference
line, and are placed as in c) i) or ii). -/
def suplementarOk (p : PosicaoSuperior) (s : Nat) (bancoDeTras alternativa usaGuia guiaPorJ1 : Bool)
    (semFerramentas : Bool) (naZonaDeslocada : Nat → Prop)
    (arnes atrasDaLinhaDeReferencia : Bool) (yP : Int) (l : LocalArnes) : Prop :=
  fixacaoSuperiorOk p s bancoDeTras alternativa usaGuia guiaPorJ1 ∨
  (semFerramentas = true ∧ p.atrasDeR ∧ condicaoC p s alternativa ∧ naZonaDeslocada (mm 80)) ∨
  (arnes = true ∧ (atrasDaLinhaDeReferencia = true → condicaoC p s alternativa) ∧ localArnesOk yP l)

structure Imobilizacao where
  /-- the method strengthens the anchorages or their zones -/
  reforcaFixacoes : Bool
  /-- the method lessens the normal deformation of the structure -/
  atenuaDeformacao : Bool
  /-- the device acts on a zone that extends over the whole width of the structure -/
  actuaNaZonaTransversal : Bool
  /-- distances from the anchorage under test to where the structure is held, ahead and behind -/
  distFrente : Nat
  distTras : Nat

/-- Source: DL 86-A/2010 [anexo] art. 394 n.º 2 (vigor 1900-01-01). The device is satisfactory if it does not act on a zone extending over the
whole width of the structure and holds the vehicle at least 500 mm ahead of and 300 mm behind the anchorage. -/
def dispositivoSatisfatorio (i : Imobilizacao) : Prop :=
  i.actuaNaZonaTransversal = false ∧ mm 500 ≤ i.distFrente ∧ mm 300 ≤ i.distTras

/-- Source: DL 86-A/2010 [anexo] art. 394 n.º 1 (vigor 1900-01-01). Holding the vehicle may not strengthen the anchorages or lessen the normal
deformation of the structure. -/
def metodoImobilizacaoOk (i : Imobilizacao) : Prop := i.reforcaFixacoes = false ∧ i.atenuaDeformacao = false

end Law.Acts.DL_86_A_2010.P006
