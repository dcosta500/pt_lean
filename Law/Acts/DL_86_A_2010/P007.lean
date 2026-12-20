import Law.Common

/-!
# Regulation on elements and characteristics of two- and three-wheel motor vehicles (annex to DL 86-A/2010) — batch 007

Seat-belt anchorage tests and seat belts (chapter XII), glazing, wipers, washers, defrosting and demisting
(chapter XIII). Unqualified articles are those of the annex of DL 86-A/2010.

## Formalized
Arts. 395, 396, 408, 411, 412, 415 (letters a), e), m), p)), 416, 417, 418, 419, 420. None is triaged.

## Units
Force in newtons (675 daN = 6750), mass in grams, temperature in tenths of °C, power in watts, speed in m/h, voltage
in millivolts, shares and concentrations in milli-percent (`Rate`), wiping frequency in thousandths of a cycle per
minute, volume in millilitres.

## Modelling choices and readings
* Facts left to judgment or to a measurement with no number are `Bool` fields. Figures and tables of the annexes
  (LXV, LXXII, LXXIII, LXXIII-A) are not in the DB: figures are cited by number, the force table is a parameter `tab`.
* Art. 395 n.º 5 c) ("Quando, porém") replaces the tests of a) and b) when the manufacturer supplies belts with built-in
  retractors. The text gives no load for that test, so its adequacy is a `Bool`.
* Art. 395 n.º 5 a) i): "neste último caso" is read of the nearer alternative, the retractor on the upper anchorage.
  It could also be read of the whole of i).
* Arts. 396 and 408: the limit is 400 kg, and 550 kg only for vehicles intended for goods.
* Art. 408 n.º 2 excepts only from the "prescrições de instalação"; the other M1 rules on belts stay applicable.
* Art. 411 n.º 3 is given in two readings of "quatro dos seguintes elementos": the four letters, or the things they name.
* Art. 412 b): the windscreen follows the rules for the other glazing, without the permission to transmit under 70 %.
* Arts. 416 n.º 6 and 420 n.º 1 a) print "15D" and "3D". The sign is read as the double prime of seconds:
  with six actuations per minute a longer unit does not fit (`art420_unidade`).
* Art. 418 n.º 3 ("porém") puts the rules of Directive 78/317/CEE in the place of n.ºs 1 and 2 above 15 kW.
* Art. 419 n.º 2 b): "30 % (mais ou menos) 10 %" is 20 % to 40 % of the speed of maximum power (percentage points).
  Read as a tenth of 30 % it would be 27 % to 33 %, a narrower band.

## Findings
* Art. 418 n.º 1 exempts from defrosting "ciclomotores de três rodas com carroçaria" up to 4 kW and vehicles without
  long structures behind the windscreen, but requires the device "em qualquer veículo com tejadilho". If the four
  elements of art. 411 n.º 3 are its four letters, every vehicle with bodywork has a roof and no exemption is ever
  available to the vehicles of the section (`art418_isencoes_vazias`). They are available if the elements are counted
  one by one (`art418_isencao_possivel`), or, for the moped only, if the roof clause limits only the second exemption
  (`art418_ciclomotor_segunda`).
* Art. 420 n.º 4 c) limits the driver's force to the one "prevista na alínea a) do n.º 1", but
  letter a) gives no force. The reference is wrong: the force, and so the limit, is in letter b) ("a
  força prescrita é a indicada no quadro"). `art420_remissao_sem_limite` compares the two letters.
* Art. 420 n.º 3 (`art420_altas_temperaturas`): depends on the reading. The «ensaio de exposição a
  altas temperaturas» uses water at «60ºC (mais ou menos) 30ºC».
  - the tolerance is as printed: water at 30 °C to 40 °C passes as high temperature while it is also
    an ordinary ambient temperature of art. 419 n.º 1 a);
  - the tolerance is a slip for 3 °C, the one that n.º 2 a) has for the cold test: the water is at
    57 °C to 63 °C and there is no overlap. No defect beyond the misprint.
* Art. 396 n.º 6 (`art396_bateria_mercadorias`): depends on the reading. It takes the batteries out
  of the «massa de carga», although the threshold is the «massa sem carga», and speaks only of
  vehicles up to 400 kg.
  - n.º 6 is the only rule on batteries for art. 396: electric goods vehicles that keep to 550 kg
    only without batteries fall out of the article;
  - the classification rule of DL 30/2002 [anexo] art. 2 n.º 2 b), «excluindo a massa das baterias
    no caso dos veículos eléctricos», which covers both limits, also holds for art. 396: those
    vehicles are in it. No defect.

## Not a finding
Art. 395 gives no test for a front outer seat without an upper anchorage (`art395_sem_ensaio_iff`); art. 388 n.º 1
requires an upper anchorage there, so the case is a vehicle that already fails.

## Left out
Purely descriptive definitions of art. 415 (letters b), c), d), f) to l), n), o), q), r), s)), which have no test or number.
-/

namespace Law.Acts.DL_86_A_2010.P007

open Law

/-- `x` lies in `n` (mais ou menos) `t`. -/
def dentro (x n t : Int) : Prop := n - t ≤ x ∧ x ≤ n + t

instance (x n t : Int) : Decidable (dentro x n t) := inferInstanceAs (Decidable (_ ∧ _))

/-! ## Arts. 395 and 396: tests of the belt anchorages -/

/-- The test configurations of art. 396, named by the n.º that describes them. -/
inductive Ensaio
  /-- n.º 1: three-point belt, retractor with a guide on the upper anchorage. -/
  | n1
  /-- n.º 2: three-point belt without retractor, or with the retractor on the upper anchorage. -/
  | n2
  /-- n.º 3: lap belt. -/
  | n3
  /-- n.º 5: belt of a special type. -/
  | n5
  deriving DecidableEq, Repr

/-- What art. 395 can require: a test of art. 396, or the test with the geometry of the supplied belts (n.º 5 c)). -/
inductive Prescrito
  | ensaio (e : Ensaio)
  | geometriaDoCintoFornecido
  deriving DecidableEq, Repr

/-- Where the traction device is connected. -/
inductive Ponto
  /-- The anchorages of the belt, through a device with the geometry of the upper-torso strap(s). -/
  | geometriaDoTronco
  /-- The upper anchorage and the opposite lower anchorage of the same belt. -/
  | superiorEInferiorOposta
  /-- The two lower anchorages. -/
  | duasInferiores
  deriving DecidableEq, Repr

/-- One test load: figure of annex LXV n.º 3, connection, nominal force and tolerance (N). -/
structure Carga where
  figura : Nat
  ponto : Ponto
  nominal : Int
  tol : Int
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 396 n.º 1 b) c), n.º 2, n.º 3, n.º 5 (vigor 1900-01-01). Loads applied
simultaneously in each test: 675 ± 20 daN twice, or 1110 ± 20 daN once for the lap belt. -/
def cargas : Ensaio → List Carga
  | .n1 => [⟨2, .geometriaDoTronco, 6750, 200⟩, ⟨1, .duasInferiores, 6750, 200⟩]
  | .n2 => [⟨1, .superiorEInferiorOposta, 6750, 200⟩, ⟨1, .duasInferiores, 6750, 200⟩]
  | .n3 => [⟨1, .duasInferiores, 11100, 200⟩]
  | .n5 => [⟨2, .geometriaDoTronco, 6750, 200⟩, ⟨3, .duasInferiores, 6750, 200⟩]

/-- The measured forces match the prescribed loads one by one. -/
def forcasConformes : List Carga → List Int → Prop
  | [], [] => True
  | c :: cs, f :: fs => dentro f c.nominal c.tol ∧ forcasConformes cs fs
  | _, _ => False

/-- A seat and its anchorages. `exterior = false` is a central seat. -/
structure Lugar where
  exterior : Bool
  frente : Bool
  /-- Upper anchorages are provided for the seat. -/
  superior : Bool
  /-- There are more anchorages than art. 388 prescribes. -/
  excede388 : Bool
  /-- The retractor is mounted on the prescribed lower outer anchorage. -/
  retractorNaInferiorLateral : Bool
  /-- The retractor is mounted on the upper anchorage. -/
  retractorNaSuperior : Bool
  /-- The manufacturer supplies the vehicle with belts with built-in retractors. -/
  cintoComRetractorFornecido : Bool
  /-- Other devices keep the straps from the anchorages without intermediate rollers, or need extra anchorages. -/
  rolosOuFixacoesSuplementares : Bool

/-- Source: DL 86-A/2010 [anexo] art. 395 n.º 5 a) b) c), n.º 6 (vigor 1900-01-01). The tests to which the anchorages
of a seat are submitted. `none`: the article names no test for the case. -/
def ensaiosDevidos (l : Lugar) : Option (List Prescrito) :=
  if l.superior then
    if l.cintoComRetractorFornecido then some [.geometriaDoCintoFornecido]
    else if l.exterior && l.frente then
      some ([.ensaio .n1] ++ (if l.excede388 then [.ensaio .n5] else [])
        ++ (if !l.retractorNaInferiorLateral || l.retractorNaSuperior then [.ensaio .n3] else []))
    else some [.ensaio .n2, .ensaio .n3]
  else if l.exterior && l.frente then none
  else some [.ensaio .n3]

/-- Source: DL 86-A/2010 [anexo] art. 395 n.º 5 a) i), b) (vigor 1900-01-01). The manufacturer may ask for the tests to
be made on two different structures: front outer seats with the retractor on the upper anchorage, rear outer seats and
central seats. -/
def admiteDuasEstruturas (l : Lugar) : Bool :=
  l.superior && !l.cintoComRetractorFornecido && (!(l.exterior && l.frente) || l.retractorNaSuperior)

/-- Where the anchorages of the seat are. -/
inductive Local | veiculo | banco | repartidas
  deriving DecidableEq

/-- A test as it was carried out. -/
structure Realizado where
  tipo : Prescrito
  /-- Number of the structure on which it was made. -/
  estrutura : Nat
  /-- All the anchorages of the group of seats are tested at the same time. -/
  grupoSimultaneo : Bool
  paraAFrente : Bool
  paraleloAoPlanoMedio : Bool
  /-- Angle of the traction above the horizontal, in tenths of a degree. -/
  angulo : Int
  /-- The full load is applied as quickly as possible. -/
  taoRapidoQuantoPossivel : Bool
  /-- Time during which the anchorages withstood the load, in ms. -/
  resistiuMs : Nat
  /-- The traction devices are those of annex LXV n.º 3 and reproduce the belt geometry named for the test. -/
  dispositivoAnexoLXV : Bool
  /-- The belt, or cables and rollers representing it, is connected through the device of art. 395 n.º 7. -/
  ligadoPeloDispositivo : Bool
  /-- A special guide, or the manufacturer's, is mounted on the upper anchorages (art. 396 n.º 1 a)). -/
  guiaMontada : Bool
  /-- The manufacturer supplies a retractor mounted on the upper anchorage (art. 396 n.º 2 a)). -/
  retractorSuperiorFornecido : Bool
  retractorSuperiorUsado : Bool
  /-- Measured forces (N), in the order of `cargas`. -/
  forcas : List Int
  /-- Adequacy of the load when the text gives none (art. 395 n.º 5 c)). -/
  cargaAdequada : Bool
  /-- Longitudinal horizontal force at the centre of gravity of the seat (N). -/
  forcaNoBanco : Int

/-- Source: DL 86-A/2010 [anexo] art. 395 n.ºs 1, 2, 3, 4, 7 (vigor 1900-01-01). How every test is carried out: whole group
of seats at once, traction forward at 10° ± 5° above the horizontal, load withstood for at least 0,2 s. -/
def execucaoConforme (l : Lugar) (r : Realizado) : Prop :=
  r.grupoSimultaneo ∧ r.paraAFrente ∧ r.paraleloAoPlanoMedio ∧ dentro r.angulo 100 50 ∧
  r.taoRapidoQuantoPossivel ∧ 200 ≤ r.resistiuMs ∧ r.dispositivoAnexoLXV ∧
  (l.rolosOuFixacoesSuplementares → r.ligadoPeloDispositivo)

/-- Source: DL 86-A/2010 [anexo] art. 396 n.º 1 a), n.º 2 a), n.º 4 (vigor 1900-01-01). Loads of a test, with the guide of
n.º 1 and the retractor of n.º 2; if the anchorages are wholly or partly on the seat structure, a force of 10 times the
weight of the complete seat (`pesoBanco`, N) is added at its centre of gravity. -/
def cargaConforme (loc : Local) (pesoBanco : Int) (r : Realizado) : Prop :=
  (match r.tipo with
    | .ensaio e => forcasConformes (cargas e) r.forcas
    | .geometriaDoCintoFornecido => r.cargaAdequada = true) ∧
  (r.tipo = .ensaio .n1 → r.guiaMontada) ∧
  (r.tipo = .ensaio .n2 → r.retractorSuperiorFornecido → r.retractorSuperiorUsado) ∧
  (loc ≠ .veiculo → r.forcaNoBanco = 10 * pesoBanco)

/-- Source: DL 86-A/2010 [anexo] art. 395 n.ºs 5, 6, 8 (vigor 1900-01-01). The anchorages of a seat pass: either every test
due was made properly, on one structure unless two are allowed and requested, or another method of proven equivalence
was used. -/
def fixacoesAprovadas (l : Lugar) (loc : Local) (pesoBanco : Int) (pedidoDuasEstruturas : Bool)
    (feitos : List Realizado) (metodoEquivalenteDemonstrado : Bool) : Prop :=
  metodoEquivalenteDemonstrado = true ∨
  ∃ devidos, ensaiosDevidos l = some devidos ∧
    (∀ p ∈ devidos, ∃ r ∈ feitos, r.tipo = p ∧ execucaoConforme l r ∧ cargaConforme loc pesoBanco r) ∧
    ((admiteDuasEstruturas l = true ∧ pedidoDuasEstruturas = true ∧
        ∃ a b, ∀ r ∈ feitos, r.estrutura = a ∨ r.estrutura = b) ∨
      ∃ a, ∀ r ∈ feitos, r.estrutura = a)

/-- The only seat for which art. 395 names no test is a front outer one without an upper anchorage. -/
theorem art395_sem_ensaio_iff (l : Lugar) :
    ensaiosDevidos l = none ↔ l.superior = false ∧ l.exterior = true ∧ l.frente = true := by
  rcases l with ⟨e, f, s, x, i, u, c, d⟩
  cases e <;> cases f <;> cases s <;> cases c <;> simp [ensaiosDevidos]

/-- With upper anchorages and no supplied belt, the lap-belt test is escaped only by a front outer seat whose
retractor is on the lower outer anchorage and not on the upper one. -/
theorem art395_dispensa_subabdominal (l : Lugar) (hs : l.superior = true)
    (hc : l.cintoComRetractorFornecido = false) :
    (∃ ds, ensaiosDevidos l = some ds ∧ Prescrito.ensaio .n3 ∉ ds) ↔
      l.exterior = true ∧ l.frente = true ∧ l.retractorNaInferiorLateral = true ∧ l.retractorNaSuperior = false := by
  rcases l with ⟨e, f, s, x, i, u, c, d⟩
  simp only at hs hc
  subst hs hc
  cases e <;> cases f <;> cases x <;> cases i <;> cases u <;> simp [ensaiosDevidos]

/-- The lap-belt test is not covered by the others: whatever the tolerances, its load exceeds each single load of any
other test by at least 395 daN. -/
theorem art396_subabdominal_mais_severo (e : Ensaio) (he : e ≠ .n3) :
    ∀ c ∈ cargas e, ∀ d ∈ cargas .n3, ∀ f g : Int,
      dentro f c.nominal c.tol → dentro g d.nominal d.tol → f + 3950 ≤ g := by
  intro c hc d hd f g hf hg
  simp only [cargas, List.mem_singleton] at hd
  subst hd
  unfold dentro at hf hg
  cases e <;> simp_all [cargas] <;> rcases hc with rfl | rfl <;> simp_all <;> omega

/-- A vehicle for the mass thresholds of arts. 396 and 408 (g). `massaSemCarga` includes the propulsion batteries. -/
structure Massas where
  massaSemCarga : Nat
  bateriasPropulsao : Nat
  mercadorias : Bool

/-- Ways of taking the propulsion batteries of electric vehicles into account. -/
inductive Baterias
  /-- n.º 6 as printed: it takes them out of the "massa de carga" only, so the "massa sem carga" keeps them. -/
  | literal
  /-- "massa de carga" read as "massa sem carga", for the limit of 400 kg, the only one n.º 6 names. -/
  | soLimite400
  /-- As in the classification of quadricycles (DL 30/2002, anexo, art. 2 n.º 2 b)): out for both limits. -/
  | ambos
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 396 epígrafe, n.º 6 (vigor 1900-01-01). Whether the tests of art. 396 apply: at most
400 kg unladen, or 550 kg if intended for goods; otherwise art. 397 refers to the rules for M1 cars. -/
def aplica396 (b : Baterias) (v : Massas) : Prop :=
  match b with
  | .literal => v.massaSemCarga ≤ 400000 ∨ (v.mercadorias = true ∧ v.massaSemCarga ≤ 550000)
  | .soLimite400 => v.massaSemCarga - v.bateriasPropulsao ≤ 400000 ∨
      (v.mercadorias = true ∧ v.massaSemCarga ≤ 550000)
  | .ambos => v.massaSemCarga - v.bateriasPropulsao ≤ 400000 ∨
      (v.mercadorias = true ∧ v.massaSemCarga - v.bateriasPropulsao ≤ 550000)

/-- Finding that depends on the reading: the exact cases in which the exclusion of batteries,
limited to 400 kg as n.º 6 writes it, leaves out a vehicle that keeps to the limits without
batteries, namely goods vehicles between 400 and 550 kg without, and over 550 kg with them. No
defect if the rule of DL 30/2002 [anexo] art. 2 n.º 2 b), which excludes them for both limits,
extends to art. 396. -/
theorem art396_bateria_mercadorias (v : Massas) :
    (aplica396 .ambos v ∧ ¬ aplica396 .soLimite400 v) ↔
      v.mercadorias = true ∧ 400000 < v.massaSemCarga - v.bateriasPropulsao ∧
      v.massaSemCarga - v.bateriasPropulsao ≤ 550000 ∧ 550000 < v.massaSemCarga := by
  unfold aplica396
  cases v.mercadorias <;> simp <;> omega

/-- The same limit of 400 kg favours the heavier vehicle: with 500 kg of batteries a goods vehicle of 900 kg is in
art. 396, while one of 570 kg with 150 kg of batteries is out. -/
theorem art396_bateria_inversao :
    aplica396 .soLimite400 ⟨900000, 500000, true⟩ ∧ ¬ aplica396 .soLimite400 ⟨570000, 150000, true⟩ := by
  simp [aplica396]

/-! ## Art. 408: seat belts -/

/-- Belt configuration, with or without retractors (the retractor makes no difference in art. 408 n.º 2). -/
inductive Cinto | tresPontos | subabdominal | outro
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 408 n.º 2 a) b) (vigor 1900-01-01). Configurations open to light vehicles, for belts or
restraint systems with built-in belts: three-point at outer seats, lap or three-point at central seats. -/
def configuracaoLigeira (lugarExterior : Bool) (c : Cinto) : Prop :=
  c = .tresPontos ∨ (lugarExterior = false ∧ c = .subabdominal)

/-- Source: DL 86-A/2010 [anexo] art. 408 n.ºs 1, 2 (vigor 1900-01-01). Belts of a seat conform: the rules for category M1
(DL 225/2001) apply, but vehicles up to 400 kg unladen (550 kg if intended for goods) may, instead of the installation
rules, use the configurations of n.º 2. -/
def cintoConforme (massaSemCarga : Nat) (mercadorias lugarExterior : Bool) (c : Cinto)
    (cumpreInstalacaoM1 cumpreRestantesM1 : Bool) : Prop :=
  cumpreRestantesM1 = true ∧
  (cumpreInstalacaoM1 = true ∨
    ((massaSemCarga ≤ 400000 ∨ (mercadorias = true ∧ massaSemCarga ≤ 550000)) ∧
      configuracaoLigeira lugarExterior c))

/-! ## Arts. 411 and 412: glazing -/

inductive RegulamentoVidros
  /-- Safety glass of cars and trailers (DL 40/2003). -/
  | automoveis
  /-- Type-approval of agricultural and forestry tractors (DL 291/2000). -/
  | tractores
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 411 n.ºs 1, 2 (vigor 1900-01-01). The regulation the glazing may follow, by maximum
design speed (m/h): above 45 km/h only that of cars; up to 45 km/h that of cars or that of tractors. -/
def regulamentoAdmitido (velocidade : Nat) : RegulamentoVidros → Prop
  | .automoveis => True
  | .tractores => velocidade ≤ 45000

/-- Elements that delimit, or can delimit, the passenger compartment. -/
structure Habitaculo where
  paraBrisas : Bool
  piso : Bool
  tecto : Bool
  paredes : Bool
  portasLaterais : Bool
  portasTraseiras : Bool

/-- Number of true entries. -/
def conta (l : List Bool) : Nat := (l.filter id).length

/-- Source: DL 86-A/2010 [anexo] art. 411 n.º 3 (vigor 1900-01-01). "Veículo com carroçaria", the elements being the four
letters: at least four of windscreen; floor; roof and walls; side and rear doors. -/
def comCarrocariaLetras (h : Habitaculo) : Prop :=
  4 ≤ conta [h.paraBrisas, h.piso, h.tecto && h.paredes, h.portasLaterais && h.portasTraseiras]

/-- Source: DL 86-A/2010 [anexo] art. 411 n.º 3 (vigor 1900-01-01). "Veículo com carroçaria", counting one by one the things
the letters name: at least four of windscreen, floor, roof, walls, side doors, rear doors. -/
def comCarrocariaElementos (h : Habitaculo) : Prop :=
  4 ≤ conta [h.paraBrisas, h.piso, h.tecto, h.paredes, h.portasLaterais, h.portasTraseiras]

/-- By letters, "pelo menos quatro dos seguintes" is the whole list: every element is needed, rear doors included. -/
theorem art411_letras_exige_tudo (h : Habitaculo) :
    comCarrocariaLetras h ↔ h.paraBrisas = true ∧ h.piso = true ∧ h.tecto = true ∧ h.paredes = true ∧
      h.portasLaterais = true ∧ h.portasTraseiras = true := by
  rcases h with ⟨a, b, c, d, e, f⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> simp [comCarrocariaLetras, conta]

/-- The readings differ: a vehicle closed on all sides but without doors has bodywork only in the second. -/
theorem art411_leituras_divergem :
    (∀ h, comCarrocariaLetras h → comCarrocariaElementos h) ∧
    comCarrocariaElementos ⟨true, true, true, true, false, false⟩ ∧
    ¬ comCarrocariaLetras ⟨true, true, true, true, false, false⟩ := by
  refine ⟨?_, by simp [comCarrocariaElementos, conta], by simp [comCarrocariaLetras, conta]⟩
  intro h hl
  obtain ⟨a, b, c, d, e, f⟩ := (art411_letras_exige_tudo h).1 hl
  simp [comCarrocariaElementos, conta, a, b, c, d, e, f]

/-- Glazing fitted to a vehicle, measured against the tractor regulation. -/
structure Envidracado where
  temParaBrisas : Bool
  temOutrosVidros : Bool
  /-- The glazing other than the windscreen meets the tractor regulation. -/
  outrosVidrosConformes : Bool
  /-- The windscreen meets the rules of that regulation for glazing other than windscreens. -/
  paraBrisasComoOutrosVidros : Bool
  /-- Regular light transmission of the windscreen. -/
  transmissaoParaBrisas : Rate

/-- Source: DL 86-A/2010 [anexo] art. 412 a) b) (vigor 1900-01-01). Glazing of mopeds with bodywork, at the manufacturer's
choice: a) windscreen and other glazing, the other glazing following the tractor regulation; or b) a windscreen that
follows the rules for the other glazing, except the one that allows a transmission under 70 %. -/
def vidrosCiclomotor (v : Envidracado) : Prop :=
  (v.temParaBrisas ∧ v.temOutrosVidros ∧ v.outrosVidrosConformes) ∨
  (v.temParaBrisas ∧ v.paraBrisasComoOutrosVidros ∧ 70000 ≤ v.transmissaoParaBrisas)

/-! ## Art. 415: definitions with a test -/

/-- The characteristics that make a vehicle type for section II; `α` is any description of shapes, sizes and fittings. -/
structure Modelo (α : Type) where
  /-- Outer and inner shapes and arrangements that, in the field of annex LXXII n.º 1, can affect visibility. -/
  formasQueAfectamVisibilidade : α
  /-- Shape, size and characteristics of the windscreen and its fixing. -/
  paraBrisas : α
  /-- Characteristics of the wiper, washer and cabin-heating devices. -/
  dispositivos : α

/-- Source: DL 86-A/2010 [anexo] art. 415 a) (vigor 1900-01-01). Two vehicles are of the same type when they do not differ
in any of the listed characteristics. -/
def mesmoModelo {α : Type} (a b : Modelo α) : Prop :=
  a.formasQueAfectamVisibilidade = b.formasQueAfectamVisibilidade ∧ a.paraBrisas = b.paraBrisas ∧
  a.dispositivos = b.dispositivos

/-- Source: DL 86-A/2010 [anexo] art. 415 e) (vigor 1900-01-01). A part of the windscreen belongs to its transparent surface
when its light transmission, measured perpendicularly, is at least 70 %. -/
def parteTransparente (transmissaoPerpendicular : Rate) : Prop := 70000 ≤ transmissaoPerpendicular

/-- State of a spot of glazing after defrosting. -/
inductive EstadoVidro
  | seco
  | geadaFundida (retiravelPeloLimpaParaBrisas : Bool)
  | geadaParcialmenteFundida (retiravelPeloLimpaParaBrisas : Bool)
  | geadaSeca

/-- Source: DL 86-A/2010 [anexo] art. 415 p) (vigor 1900-01-01). Defrosted zone: dry, or covered by melted or partly melted
frost that the wiper can remove from outside; dry frost is excluded. -/
def degelada : EstadoVidro → Bool
  | .seco => true
  | .geadaFundida r => r
  | .geadaParcialmenteFundida r => r
  | .geadaSeca => false

/-- Source: DL 86-A/2010 [anexo] art. 415 m) (vigor 1900-01-01). The washer works: in normal use it puts the liquid on the
target zone, with no leak and no tube coming apart. -/
def lavaVidrosFunciona (aplicaNaZonaAlvo fuga separacaoDeTubo : Bool) : Prop :=
  aplicaNaZonaAlvo = true ∧ fuga = false ∧ separacaoDeTubo = false

/-! ## Art. 419: test conditions for the wiper -/

/-- Electrical conditions of a test. -/
structure CondicoesElectricas where
  bateriaCarregada : Bool
  /-- Engine speed as a share of the speed of maximum power. -/
  regimeMotor : Rate
  luzesCruzamentoAcesas : Bool
  /-- Electric heating or ventilation exists, and works at its maximum current. -/
  temAquecimentoElectrico : Bool
  aquecimentoNoMaximo : Bool
  /-- Electric defrosting or demisting exists, and works at its maximum current. -/
  temDegeloElectrico : Bool
  degeloNoMaximo : Bool

/-- Source: DL 86-A/2010 [anexo] art. 419 n.º 2 a) a e) (vigor 1900-01-01). Extra conditions for an electric device: battery
fully charged, engine at 30 % ± 10 % of the speed of maximum power, dipped beam on, electric heating, ventilation,
defrosting and demisting (if any) at maximum current. -/
def condicoesElectricas (c : CondicoesElectricas) : Prop :=
  c.bateriaCarregada ∧ dentro c.regimeMotor 30000 10000 ∧ c.luzesCruzamentoAcesas ∧
  (c.temAquecimentoElectrico → c.aquecimentoNoMaximo) ∧ (c.temDegeloElectrico → c.degeloNoMaximo)

/-- Preparation of the outer surface of the windscreen. -/
structure Superficie where
  /-- Thoroughly degreased with denatured alcohol or an equivalent agent, then dried. -/
  desengorduradaESeca : Bool
  /-- Concentration of the ammonia solution then applied. -/
  amoniaco : Rate
  /-- The solution is left to dry and wiped with a dry cotton cloth. -/
  limpaComPanoSeco : Bool
  /-- Uniform layer of the test mixture of annex LXXIII. -/
  misturaDeEnsaio : Bool

/-- Source: DL 86-A/2010 [anexo] art. 419 n.º 1 e) f) (vigor 1900-01-01). Treatment of the windscreen: degreasing, ammonia
solution of 3 % to 10 %, wiping, and a uniform layer of the test mixture. -/
def superficieTratada (s : Superficie) : Prop :=
  s.desengorduradaESeca ∧ 3000 ≤ s.amoniaco ∧ s.amoniaco ≤ 10000 ∧ s.limpaComPanoSeco ∧ s.misturaDeEnsaio

inductive Accionamento | electrico | arComprimidoOuDepressao | outro
  deriving DecidableEq

/-- Conditions of a wiper test. -/
structure CondicoesLimpa where
  accionamento : Accionamento
  temperaturaAmbiente : Int
  molhadoConstantemente : Bool
  /-- A compressed-air or vacuum device works continuously at the prescribed frequencies at any engine speed and load. -/
  continuoEmQualquerRegime : Bool
  /-- Minutes of preliminary operation on a wet surface. -/
  minutosPreliminares : Nat
  superficie : Superficie
  electricas : CondicoesElectricas

/-- Source: DL 86-A/2010 [anexo] art. 419 n.º 1 a) (vigor 1900-01-01). Ambient temperature of the tests: 10 °C to 40 °C. -/
def ambienteEnsaio (t : Int) : Prop := 100 ≤ t ∧ t ≤ 400

/-- Source: DL 86-A/2010 [anexo] art. 419 n.º 1 a) a f), n.º 2 (vigor 1900-01-01). Conditions in which the wiping frequencies
are measured (art. 416 n.º 3): ambient temperature, wet windscreen, 20 minutes of preliminary operation, treated
surface, and the extra conditions of n.º 2 for an electric device. -/
def condicoesFrequencia (c : CondicoesLimpa) : Prop :=
  ambienteEnsaio c.temperaturaAmbiente ∧ c.molhadoConstantemente ∧
  (c.accionamento = .arComprimidoOuDepressao → c.continuoEmQualquerRegime) ∧
  20 ≤ c.minutosPreliminares ∧ superficieTratada c.superficie ∧
  (c.accionamento = .electrico → condicoesElectricas c.electricas)

/-- Source: DL 86-A/2010 [anexo] art. 419 n.º 1 g) (vigor 1900-01-01). Conditions of the two minutes on a dry windscreen: those
of n.º 2, which the text states only for electric devices. -/
def condicoesSeco (c : CondicoesLimpa) : Prop :=
  c.accionamento = .electrico → condicoesElectricas c.electricas

/-! ## Art. 416: wiper -/

/-- A wiper device with its test results. -/
structure LimpaParaBrisas where
  automatico : Bool
  /-- Works when the engine runs, with no action of the driver except to start and stop it. -/
  funcionaComMotorSemIntervencao : Bool
  /-- Share of vision zone A (annex LXXII n.º 2.2) that it covers. -/
  zonaA : Rate
  /-- Wiping frequencies, in complete to-and-fro cycles, measured under `condFreq`. -/
  frequencias : List Nat
  condFreq : CondicoesLimpa
  /-- The arm can be moved away from the windscreen for cleaning by hand. -/
  bracoAfastavel : Bool
  /-- Seconds it can work on a dry windscreen under `condSeco`. -/
  segundosEmSeco : Nat
  condSeco : CondicoesLimpa
  /-- Uninterrupted seconds of blocking it resists, arms vertical and control at the highest frequency. -/
  segundosBloqueado : Nat

/-- Source: DL 86-A/2010 [anexo] art. 416 n.ºs 1 a 6 (vigor 1900-01-01). Requirements of the wiper: automatic, at least 90 % of
zone A, every frequency above 40 cycles per minute, arm that can be moved away, two minutes dry, and 15 seconds (printed
"15D") of blocking. -/
def limpaConforme (d : LimpaParaBrisas) : Prop :=
  d.automatico ∧ d.funcionaComMotorSemIntervencao ∧ 90000 ≤ d.zonaA ∧
  d.frequencias ≠ [] ∧ (∀ f ∈ d.frequencias, 40000 < f) ∧ condicoesFrequencia d.condFreq ∧
  d.bracoAfastavel ∧ 120 ≤ d.segundosEmSeco ∧ condicoesSeco d.condSeco ∧ 15 ≤ d.segundosBloqueado

/-- Source: DL 86-A/2010 [anexo] art. 416 n.º 1 (vigor 1900-01-01). Every vehicle has at least one such device. -/
def veiculoTemLimpa (ds : List LimpaParaBrisas) : Prop := ∃ d ∈ ds, limpaConforme d

/-! ## Art. 420: test conditions for the washer -/

/-- How the washer is driven: by the driver's muscles with a force, or by an electric pump with a test voltage. -/
inductive Energia
  | muscular (forca : Int)
  | bombaElectrica (nominal ensaio : Int)

/-- Source: DL 86-A/2010 [anexo] art. 420 n.º 1 b) c) (vigor 1900-01-01). Driving force equal to that of the table of annex
LXXIII-A (`tab`), or a voltage from the nominal one up to 2 V more. -/
def energiaConforme (tab : Int) : Energia → Prop
  | .muscular f => f = tab
  | .bombaElectrica n u => n ≤ u ∧ u ≤ n + 2000

/-- Actuation of the washer. -/
structure Comando where
  accionamentosPorMinuto : Nat
  /-- Shortest period of operation, in seconds. -/
  duracao : Nat
  energia : Energia

/-- Source: DL 86-A/2010 [anexo] art. 420 n.º 1 a) b) c) (vigor 1900-01-01). Actuation in tests 1 to 3: six times per minute,
each for at least 3 seconds (printed "3D"), with the force or voltage prescribed. -/
def comandoConforme (tab : Int) (c : Comando) : Prop :=
  c.accionamentosPorMinuto = 6 ∧ 3 ≤ c.duracao ∧ energiaConforme tab c.energia

/-- Data of tests 1 to 3 on one washer. Times in minutes, temperatures in tenths of °C. `funciona` fields are the check of
art. 415 m) after each test. -/
structure EnsaiosLava where
  /-- The device tested in each of the three tests. -/
  dispositivo1 : Nat
  dispositivo2 : Nat
  dispositivo3 : Nat
  cheioEFerrado1 : Bool
  temp1 : Int
  minutos1 : Nat
  pulverizadoresObstruidos : Bool
  comando1 : Comando
  funciona1 : Bool
  cheioEFerrado2 : Bool
  tempFrio : Int
  minutosFrio : Nat
  todaAguaCongelada : Bool
  tempDescongelacao : Int
  geloTodoDerretido : Bool
  comando2 : Comando
  funciona2 : Bool
  cheio3 : Bool
  tempAgua3 : Int
  comando3 : Comando
  funciona3 : Bool

/-- Source: DL 86-A/2010 [anexo] art. 420 n.º 1 (vigor 1900-01-01). Test 1: filled and primed, at least four hours at
20 ± 5 °C, all nozzles blocked, actuated as prescribed; afterwards the device still works. -/
def ensaio1 (tab : Int) (e : EnsaiosLava) : Prop :=
  e.cheioEFerrado1 ∧ dentro e.temp1 200 50 ∧ 240 ≤ e.minutos1 ∧ e.pulverizadoresObstruidos ∧
  comandoConforme tab e.comando1 ∧ e.funciona1

/-- Source: DL 86-A/2010 [anexo] art. 420 n.º 2 (vigor 1900-01-01). Test 2, low temperatures: at least four hours at -18 ± 3 °C
and until all the water is frozen, then 20 ± 2 °C until all the ice has melted; then the device works. -/
def ensaio2 (tab : Int) (e : EnsaiosLava) : Prop :=
  e.cheioEFerrado2 ∧ dentro e.tempFrio (-180) 30 ∧ 240 ≤ e.minutosFrio ∧ e.todaAguaCongelada ∧
  dentro e.tempDescongelacao 200 20 ∧ e.geloTodoDerretido ∧ comandoConforme tab e.comando2 ∧ e.funciona2

/-- Source: DL 86-A/2010 [anexo] art. 420 n.º 3 (vigor 1900-01-01). Water temperature of test 3, high temperatures:
60 ± 30 °C, as printed. -/
def aguaEnsaio3 (t : Int) : Prop := dentro t 600 300

/-- Source: DL 86-A/2010 [anexo] art. 420 n.º 3 (vigor 1900-01-01). Test 3: the device is filled with that water and works. -/
def ensaio3 (tab : Int) (e : EnsaiosLava) : Prop :=
  e.cheio3 ∧ aguaEnsaio3 e.tempAgua3 ∧ comandoConforme tab e.comando3 ∧ e.funciona3

/-- Source: DL 86-A/2010 [anexo] art. 420 n.º 5 (vigor 1900-01-01). Tests 1 to 3 are made on one and the same device. -/
def mesmoDispositivo (e : EnsaiosLava) : Prop :=
  e.dispositivo1 = e.dispositivo2 ∧ e.dispositivo2 = e.dispositivo3

/-- Letters of art. 420 n.º 1. -/
inductive LetraN1 | a | b | c | d
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 420 n.º 1 a) a d) (vigor 1900-01-01). The driver's force that each letter of n.º 1
prescribes: only b) does, by reference to the table. -/
def forcaPrevista (tab : Int) : LetraN1 → Option Int
  | .b => some tab
  | _ => none

/-- Data of test 4, efficiency. -/
structure EnsaioEficiencia where
  cheioEFerrado : Bool
  veiculoParado : Bool
  ventoNotavel : Bool
  pulverizadoresParaZonaAlvo : Bool
  /-- `some f` when the driver's muscles drive the device with force `f`. -/
  forcaMuscular : Option Int
  bombaElectrica : Bool
  electricas : CondicoesElectricas
  superficie : Superficie
  /-- The washer is actuated as the manufacturer indicates. -/
  comoIndicaFabricante : Bool
  ciclosAutomaticos : Nat
  aFrequenciaMaisAlta : Bool
  /-- Share of the vision zone of annex LXXII n.º 2.2 that is cleaned. -/
  zonaLimpa : Rate

/-- Source: DL 86-A/2010 [anexo] art. 420 n.º 4 a) a e) (vigor 1900-01-01). Conditions of test 4: filled and primed, vehicle
stopped, no notable wind, nozzles set to the target zone, force not above the one of the letter of n.º 1 referred to
(`ref`; the text says a)), electric pump under art. 419 n.º 2, treated windscreen, 10 wiper cycles at top frequency. -/
def condicoesEnsaio4 (ref : LetraN1) (tab : Int) (e : EnsaioEficiencia) : Prop :=
  e.cheioEFerrado ∧ e.veiculoParado ∧ e.ventoNotavel = false ∧ e.pulverizadoresParaZonaAlvo ∧
  (∀ f ∈ e.forcaMuscular, ∀ m ∈ forcaPrevista tab ref, f ≤ m) ∧
  (e.bombaElectrica → condicoesElectricas e.electricas) ∧ superficieTratada e.superficie ∧
  e.comoIndicaFabricante ∧ e.ciclosAutomaticos = 10 ∧ e.aFrequenciaMaisAlta

/-- The two letters compared. Letter a), the one cited, gives no force: under it, conditions that
hold with some force hold with any other. Under letter b), which gives the force, the table is the
limit. -/
theorem art420_remissao_sem_limite (tab : Int) (e : EnsaioEficiencia) :
    (condicoesEnsaio4 .a tab e → ∀ f, condicoesEnsaio4 .a tab { e with forcaMuscular := some f }) ∧
    (∀ f, condicoesEnsaio4 .b tab { e with forcaMuscular := some f } → f ≤ tab) := by
  constructor
  · rintro ⟨h1, h2, h3, h4, _, h⟩ f
    exact ⟨h1, h2, h3, h4, by simp [forcaPrevista], h⟩
  · rintro f ⟨_, _, _, _, h, _⟩
    exact h f rfl tab rfl

/-- Finding that depends on the reading: the printed tolerance (30 °C) makes the high-temperature
test overlap the ordinary ambient temperatures, and the water temperatures in both ranges are
exactly those from 30 °C to 40 °C. No overlap if the tolerance is a slip for 3 °C. -/
theorem art420_altas_temperaturas (t : Int) :
    (aguaEnsaio3 t ∧ ambienteEnsaio t) ↔ 300 ≤ t ∧ t ≤ 400 := by
  unfold aguaEnsaio3 ambienteEnsaio dentro
  omega

/-- The unit printed "D" cannot exceed 3,33 seconds: six periods of 3 units must fit in a minute of 60 seconds
(`u` in hundredths of a second). Seconds fit, minutes do not. -/
theorem art420_unidade (u : Nat) : 6 * (3 * u) ≤ 6000 ↔ u ≤ 333 := by omega

/-! ## Art. 417: washer -/

/-- Source: DL 86-A/2010 [anexo] art. 417 n.ºs 1 a 4 (vigor 1900-01-01). Requirements of the washer: it resists test 1, the
temperature cycles of tests 2 and 3 disturb neither washer nor wiper, it clears at least 60 % of the zone in test 4,
and its tank holds at least 1 l. `ref` is the letter of art. 420 n.º 1 that limits the force in test 4. -/
def lavaConforme (ref : LetraN1) (tab : Int) (e : EnsaiosLava) (limpaFuncionaAposCiclos : Bool)
    (ef : EnsaioEficiencia) (capacidade : Nat) : Prop :=
  mesmoDispositivo e ∧ ensaio1 tab e ∧ ensaio2 tab e ∧ ensaio3 tab e ∧ limpaFuncionaAposCiclos = true ∧
  condicoesEnsaio4 ref tab ef ∧ 60000 ≤ ef.zonaLimpa ∧ 1000 ≤ capacidade

/-! ## Art. 418: defrosting and demisting -/

/-- A vehicle for art. 418. -/
structure VeiculoDegelo where
  ciclomotorTresRodas : Bool
  comCarrocaria : Bool
  potencia : Nat
  /-- Largest rearward extension (mm) of a structure or panel fixed to the windscreen; 0 if there is none. -/
  prolongamento : Nat
  /-- Roof, whether permanent, removable or retractable. -/
  tejadilho : Bool

/-- Source: DL 86-A/2010 [anexo] art. 418 n.º 1 (vigor 1900-01-01). First exemption: three-wheel moped with bodywork and an
engine of at most 4 kW. -/
def isencaoCiclomotor (v : VeiculoDegelo) : Prop :=
  v.ciclomotorTresRodas = true ∧ v.comCarrocaria = true ∧ v.potencia ≤ 4000

/-- Source: DL 86-A/2010 [anexo] art. 418 n.º 1 (vigor 1900-01-01). Second exemption: nothing fixed to the windscreen extends
rearwards more than 100 mm. -/
def isencaoParaBrisas (v : VeiculoDegelo) : Prop := v.prolongamento ≤ 100

/-- Source: DL 86-A/2010 [anexo] art. 418 n.º 1 (vigor 1900-01-01). The device is required unless an exemption applies, "sendo-o,
no entanto, em qualquer veículo com tejadilho": the roof clause overrides both exemptions (literal reading). -/
def exigeDegelo (v : VeiculoDegelo) : Prop :=
  v.tejadilho = true ∨ ¬ (isencaoCiclomotor v ∨ isencaoParaBrisas v)

/-- Source: DL 86-A/2010 [anexo] art. 418 n.º 1 (vigor 1900-01-01). Other reading: the roof clause limits only the second
exemption, to which it is attached. -/
def exigeDegeloSegunda (v : VeiculoDegelo) : Prop :=
  ¬ (isencaoCiclomotor v ∨ (isencaoParaBrisas v ∧ v.tejadilho = false))

/-- Source: DL 86-A/2010 [anexo] art. 418 n.ºs 1, 2, 3 (vigor 1900-01-01). Compliance: above 15 kW the rules of Directive
78/317/CEE; otherwise, where the device is required, a device that removes frost and ice from the glass and moisture from
the inside of the windscreen, or an adequate heating system that meets DL 311/2003. -/
def degeloConforme (v : VeiculoDegelo) (cumpreDirectiva78_317 dispositivoEficaz aquecimentoAdequado
    cumpreDL311_2003 : Bool) : Prop :=
  if 15000 < v.potencia then cumpreDirectiva78_317 = true
  else exigeDegelo v → dispositivoEficaz = true ∨ (aquecimentoAdequado = true ∧ cumpreDL311_2003 = true)

/-- The vehicle `v` has the passenger compartment `h`, with bodywork in the sense `carr` of art. 411 n.º 3. -/
def descreve (carr : Habitaculo → Prop) (h : Habitaculo) (v : VeiculoDegelo) : Prop :=
  (v.comCarrocaria = true ↔ carr h) ∧ v.tejadilho = h.tecto

/-- Section II covers vehicles with bodywork. If the elements of art. 411 n.º 3 are its four letters, each of them has a
roof, so the device is always required and both exemptions of art. 418 n.º 1 are empty. -/
theorem art418_isencoes_vazias (h : Habitaculo) (v : VeiculoDegelo) (hd : descreve comCarrocariaLetras h v)
    (hc : v.comCarrocaria = true) : exigeDegelo v :=
  Or.inl (hd.2.trans ((art411_letras_exige_tudo h).1 (hd.1.1 hc)).2.2.1)

/-- Counting the elements one by one, a moped with bodywork but no roof can use the exemption. -/
theorem art418_isencao_possivel :
    ∃ h v, descreve comCarrocariaElementos h v ∧ v.comCarrocaria = true ∧ isencaoCiclomotor v ∧ ¬ exigeDegelo v :=
  ⟨⟨true, true, false, true, true, false⟩, ⟨true, true, 4000, 500, false⟩, by
    simp [descreve, comCarrocariaElementos, conta, isencaoCiclomotor, exigeDegelo]⟩

/-- The two readings of the roof clause differ exactly for the exempt moped with a roof. -/
theorem art418_ciclomotor_segunda (v : VeiculoDegelo) :
    (exigeDegelo v ∧ ¬ exigeDegeloSegunda v) ↔ isencaoCiclomotor v ∧ v.tejadilho = true := by
  unfold exigeDegelo exigeDegeloSegunda
  cases v.tejadilho <;> simp

end Law.Acts.DL_86_A_2010.P007
