/-!
# Portaria n.º 1532/2008 (technical fire-safety regulation, RT-SCIE), articles 86 to 135: batch 003

## Formalized (all of ctx `anexo`)
86, 87 (heating appliances), 88, 90, 91 (kitchens and cold stores), 93, 94, 98, 99 (flues, rooftop units, filters,
grilles), 100 (inflatable structures), 101, 104 (lift machine rooms, firefighters' lift), 106, 107 (combustible liquids
and gases), 109, 111, 112 (signs), 114 (emergency lighting), 121, 123, 130, 131 (alarm), 134, 135 (smoke control).
Paragraphs of articles 72, 74, 80, 112 and 126 to 129 outside the batch are encoded only where a batch article needs them.

## Modelling choices
* Lengths are `Nat` millimetres, plate and opening areas mm², floor areas cm², powers W, volumes ml, times seconds
  (minutes or hours where the name says so). All comparisons are exact.
* Each rule is a `Bool` test; `p ==> q` is Boolean implication. Matters of judgment or proof ("adequado",
  "devidamente sinalizado", "facilmente acessível") and compliance with rules located elsewhere are `Bool` inputs.
* A distance to "any combustible element" is an `Option Nat`: the nearest such element, `none` when there is none.
* Reaction-to-fire classes are ordered componentwise (class, smoke, droplets); fire resistance by criteria and minutes.
* An alarm configuration is a number: 0 = exempt, 1 to 3 = configuration; `none` = no rule fixes one.

## Readings
* 86 n.º 3: alíneas a), b), c) are alternatives; the paragraph covers risk places A and B (< 500), not dwellings.
* 86 n.º 10 lifts only the 5 m limit: the generator must still stand outside.
* 88 n.º 6 names any kitchen of at most 20 kW, but sits between rules on tents and mentions tent linings. Both scopes
  are kept (`Leitura88`); see `art88_n2_sem_objecto`.
* 104 n.º 5 d): "elevadores de 630 kg" are lifts whose rated load is exactly 630 kg.
* 106 n.º 5 a): "quatro garrafas [...] ou em cartuchos" are alternatives. 106 n.º 6 b): the total volume is taken
  separately for each flash-point band.
* 107 n.º 3: alíneas a) and b) are alternatives.
* 109: the minimum of 6 m and the maximum of 50 m bound the distance d. A shorter distance counts as 6 m; a sign cannot be
  sized for more than 50 m.
* 112 n.º 8: the proviso "desde que a colagem [...]" belongs to alínea b) only.
* 130: with common interior communications n.º 2 covers only the 2.ª category or above and n.º 3 only buildings with
  utilização-tipo I; otherwise articles 126 to 129 apply by their own terms. "Exclusiva" in article 127 n.º 1 is the term
  defined in article 8 n.º 2 of DL 220/2008 (a building with a single utilização-tipo).
* 135 n.º 5: "sendo mais do que um piso abaixo do plano de referência" is read as a building with more than one buried
  floor; the reading by depth of the floor is `Leitura135.porProfundidade`.

## Findings
* `estacionamento_sem_configuracao`, `lacuna_so_estacionamento`: depends on the reading. The case is
  the car park (utilização-tipo II) of a mixed building with common interior communications, without
  dwellings and not exempt (for example offices over a car park). Article 130 n.º 2 has the «exceção
  das utilizações-tipo i e ii», and n.º 3 needs utilização-tipo I.
  - article 127 applies only to its own cases, n.º 1 «quando exclusiva» and n.º 2 in an exempt
    building: no rule fixes the alarm configuration, and it is the only utilização-tipo left out;
  - the exception of 130 n.º 2 sends the car park to article 127, whose n.º 2 («pode garantir
    somente a configuração 2» in an exempt building) supposes configuration 3 in the others. No gap.

## Observations (not counted as findings)
* `art88_n2_sem_objecto`: if article 88 n.º 6 covers every small kitchen, the exemption of n.º 2 for movable appliances
  below 4 kW in bars never operates, which supports the narrower scope.
* `cobertura_40_200`: rooftop combustion units above 40 and up to 200 kW need a boiler room under the general article 80
  n.º 1 but not under article 94 b); the special rule is taken to prevail. `cobertura_sem_quadro`: above 2 000 kW
  article 80 n.º 3, to which article 94 refers, gives no resistance class (n.º 4 deals with that range).
* `bateria_central_conflito`: article 72 n.º 5 makes central batteries feed both detection and extinguishing controls,
  while article 123 n.º 3 forbids a source that supports detection to serve anything else. They agree only if n.º 3 is
  confined to the sources built into the alarm panel (n.º 2).
* `ascensor_ip`: IP X3 is enough under article 104 n.º 7 a), yet article 72 n.º 7 asks IP X5 of safety equipment fed by
  central sources. Both are minima, so the stricter one governs where both apply.
* `gasoleo_500`: article 74 n.º 5 allows 500 l of diesel at a generator, article 106 n.º 8 only less than 500 l under a
  building.
* `gas_nao_GPL_XII`: article 106 n.º 5 b) stops at utilização-tipo XI, so it gives no basis for non-LPG bottles in
  places of use in industrial premises.

## Left out
* 106 n.º 2 and n.º 3 (classification by quantity): quadro XXXV is missing from the DB ("ver documento original").
* The classes of quadros XIV and XV (articles 88, 91, 94), for the same reason: compliance is an input.
* 106 n.º 1 and 107 n.º 1, which only refer to other rules. 112 n.ºs 9 and 10 and 135 n.º 7 are revoked.
-/

namespace Law.Acts.Portaria_1532_2008.P003

/-- Boolean implication. -/
def imp (a b : Bool) : Bool := !a || b
infixr:25 " ==> " => imp

@[simp] theorem imp_iff (a b : Bool) : (a ==> b) = true ↔ (a = true → b = true) := by
  cases a <;> cases b <;> simp [imp]

/-- The nearest element, if there is one, is at least `min` away. -/
def afastado (d : Option Nat) (min : Nat) : Bool := d.all (min ≤ ·)

/-- Classification of risk places (DL 220/2008, article 10). `outro`: not classified, such as an escape route. -/
inductive Risco | A | B | C | D | E | F | outro
  deriving DecidableEq, Repr

/-- The twelve utilizações-tipo (DL 220/2008, article 8). -/
inductive UT | I | II | III | IV | V | VI | VII | VIII | IX | X | XI | XII
  deriving DecidableEq, Repr

def UT.num : UT → Nat
  | .I => 1 | .II => 2 | .III => 3 | .IV => 4 | .V => 5 | .VI => 6
  | .VII => 7 | .VIII => 8 | .IX => 9 | .X => 10 | .XI => 11 | .XII => 12

/-- Where an installation stands. -/
inductive Sitio | edificio | insuflavel | tenda | arLivre
  deriving DecidableEq, Repr

inductive Combustivel | solido | liquido | gasoso
  deriving DecidableEq, Repr

/-- Reaction to fire: `classe` 0 = A1, 1 = A2, 2 = B, 3 = C, 4 = D, 5 = E, 6 = F, with smoke `s` and droplets `d`.
A1 has no smoke or droplet index (use 0). -/
structure Reaccao where
  classe : Nat
  s : Nat := 0
  d : Nat := 0

/-- `x` is at least as good as `y`. -/
def Reaccao.satisfaz (x y : Reaccao) : Bool := x.classe ≤ y.classe && x.s ≤ y.s && x.d ≤ y.d

/-- Fire resistance: criteria R, E, I, self-closing C, and minutes. -/
structure Resistencia where
  R : Bool
  E : Bool
  I : Bool
  C : Bool
  min : Nat

def Resistencia.satisfaz (x y : Resistencia) : Bool :=
  (y.R ==> x.R) && (y.E ==> x.E) && (y.I ==> x.I) && (y.C ==> x.C) && y.min ≤ x.min

def EI (m : Nat) : Resistencia := ⟨false, true, true, false, m⟩
def REI (m : Nat) : Resistencia := ⟨true, true, true, false, m⟩
def E_C (m : Nat) : Resistencia := ⟨false, true, false, true, m⟩

/-! ## Article 86: autonomous combustion heaters -/

/-- A heater's data for n.ºs 1, 2, 4, 5, 6 and 7. -/
structure Aparelho86 where
  combustivel : Combustivel
  /-- glowing or burning parts shielded against contact and flying particles -/
  protegido : Bool
  corteAutomaticoChama : Bool
  fixadoEmA1 : Bool
  sobrePavimento : Bool
  /-- width of the surrounding strip built of, or covered with, class A1FL -/
  faixaA1FL : Nat
  regulamentacaoEspecifica : Bool
  /-- distance from burners to the nearest flammable element not protected by A1 insulation -/
  distNaoProtegidos : Option Nat
  /-- distance from burners to the nearest flammable element effectively protected by A1 insulation -/
  distProtegidos : Option Nat
  queimaEstanque : Bool
  ventilacaoRegulamentar : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 86 n.ºs 1, 2 e 4 a 7 (vigor 1900-01-01). Shielding, flame-failure cut-off for liquid or gas, A1 fixing, 0,3 m A1FL strip on floors, 0,5 m (0,25 m if protected) to flammables absent specific rules, ventilation if not sealed. -/
def art86Aparelho (a : Aparelho86) : Bool :=
  a.protegido &&
  ((a.combustivel != .solido) ==> a.corteAutomaticoChama) &&
  a.fixadoEmA1 &&
  (a.sobrePavimento ==> decide (300 ≤ a.faixaA1FL)) &&
  ((!a.regulamentacaoEspecifica) ==> (afastado a.distNaoProtegidos 500 && afastado a.distProtegidos 250)) &&
  ((!a.queimaEstanque) ==> a.ventilacaoRegulamentar)

/-- Kinds of gas heater distinguished by article 86 n.º 3. Power is the total installed, area is the useful area served
(cm²); distances are to unprotected combustible material (tubes) or combustible linings and decoration (panels). -/
inductive Aquecedor
  | tipoC
  | tuboRadiante (potW areaCm2 : Nat) (valvulaManual : Bool)
      (abaixoDoEixo acimaDoQueimador acimaDoReflector lateral : Option Nat)
  | painelRadiante (potW areaCm2 peDireito : Nat) (revestimentos : Option Nat)
  | outro

/-- At most 400 W per m² of useful area. -/
def ate400WporM2 (potW areaCm2 : Nat) : Bool := potW * 10000 ≤ 400 * areaCm2

/-- The three permitted kinds. -/
def aquecedorGasAdmitido : Aquecedor → Bool
  | .tipoC => true
  | .tuboRadiante p a v baixo queim refl lat =>
      ate400WporM2 p a && v && afastado baixo 1250 && afastado queim 500 && afastado refl 150 && afastado lat 600
  | .painelRadiante p a pd rev => 7000 < pd && ate400WporM2 p a && afastado rev 1000
  | .outro => false

/-- Source: Portaria 1532/2008 [anexo] art. 86 n.º 3 (vigor 1900-01-01). In risk places A, and B with fewer than 500 people, a gas heater must be type C, or a radiant tube or radiant panel within the power and distance limits. -/
def art86Gas (r : Risco) (efectivo : Nat) (c : Combustivel) (q : Aquecedor) : Bool :=
  ((r == .A || (r == .B && efectivo < 500)) && c == .gasoso) ==> aquecedorGasAdmitido q

/-- Source: Portaria 1532/2008 [anexo] art. 86 n.º 8 (vigor 1900-01-01). Inside inflatable structures and tents only heaters without combustion are allowed. -/
def art86Interior (s : Sitio) (combustao : Bool) : Bool :=
  (s == .insuflavel || s == .tenda) ==> !combustao

/-- A combustion heat generator serving a tent or inflatable structure. -/
structure Gerador86 where
  noExterior : Bool
  distEnvolvente : Nat
  potW : Nat
  /-- protective panel of class A1 between generator and envelope -/
  painelA1 : Bool
  condutasA1 : Bool
  obturacao : Resistencia

/-- Source: Portaria 1532/2008 [anexo] art. 86 n.ºs 9 e 10 (vigor 1900-01-01). Generator outside, at least 5 m from the envelope unless below 70 kW behind an A1 panel, with A1 ducts and an EI 30 shutter at the origin. -/
def art86Gerador (g : Gerador86) : Bool :=
  g.noExterior && (5000 ≤ g.distEnvolvente || (g.potW < 70000 && g.painelA1)) &&
  g.condutasA1 && g.obturacao.satisfaz (EI 30)

/-! ## Article 87: solid-fuel appliances -/

inductive Local87
  | habitacao (quarto : Bool)
  | risco (r : Risco) (efectivo : Nat)

/-- Source: Portaria 1532/2008 [anexo] art. 87 n.º 1 (vigor 1900-01-01). Solid-fuel appliances are allowed only in dwellings (not bedrooms), risk places A, and risk places B with at most 200 people. -/
def solidoPermitido : Local87 → Bool
  | .habitacao quarto => !quarto
  | .risco .A _ => true
  | .risco .B n => n ≤ 200
  | .risco _ _ => false

/-- Source: Portaria 1532/2008 [anexo] art. 87 n.ºs 2 a 5 (vigor 1900-01-01). Combustibles at 1 m (0,5 m if protected by A1 insulation), spark guard and good ventilation for open fires, self-protection measures. -/
def art87Condicoes (distNaoProtegidos distProtegidos : Option Nat)
    (fogoAberto guardaParticulas bemVentilado autoproteccao : Bool) : Bool :=
  afastado distNaoProtegidos 1000 && afastado distProtegidos 500 &&
  (fogoAberto ==> (guardaParticulas && bemVentilado)) && autoproteccao

/-- Between 201 and 499 people, a risk place B may have a type C gas heater but no solid-fuel appliance. -/
theorem solido_mais_restrito (n : Nat) (h : 200 < n) :
    solidoPermitido (.risco .B n) = false ∧ art86Gas .B n .gasoso .tipoC = true := by
  constructor
  · simp [solidoPermitido]; omega
  · simp [art86Gas, aquecedorGasAdmitido]

/-! ## Articles 88, 90 and 91: kitchens and cold stores -/

/-- Scope of article 88 n.º 6: every kitchen of at most 20 kW, or only those of tents and open-air enclosures. -/
inductive Leitura88 | geral | recintos
  deriving DecidableEq

structure Confeccao where
  habitacao : Bool
  sitio : Sitio
  /-- total useful power of the appliance or group of appliances -/
  potW : Nat
  /-- in a space open to users, such as a bar (n.º 2) -/
  acessivelUtentes : Bool
  fixo : Bool
  /-- article 86 complied with, where applicable (n.º 3) -/
  cumpre86 : Bool
  /-- in a kitchen isolated under article 21 n.ºs 1 and 2 -/
  cozinhaIsolada : Bool
  /-- grouped and arranged under the kitchen rules (n.º 5) -/
  agrupadosComoCozinha : Bool
  gasOuElectricidade : Bool
  /-- distance to spaces open to the public, 0 if inside one -/
  distPublico : Nat
  blocoPainelA1 : Bool
  /-- gas pipes fixed, protected, visible throughout and away from flames and combustion products -/
  tubagemGasConforme : Bool
  /-- flexible tubes: length, and whether it connects bottles to a single appliance -/
  flexiveis : List (Nat × Bool)
  /-- accessible and signed manual cut-off of fuel and energy -/
  dispositivoCorte : Bool
  ventilacao89 : Bool
  precaucoesTenda : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 88 n.º 1 (vigor 1900-01-01). Outside dwellings, cooking appliances above 20 kW in total must be in an isolated kitchen. -/
def exigeCozinhaIsolada (c : Confeccao) : Bool := !c.habitacao && 20000 < c.potW

/-- Source: Portaria 1532/2008 [anexo] art. 88 n.º 2 (vigor 1900-01-01). In spaces open to users, appliances must be fixed unless below 4 kW. -/
def art88n2 (c : Confeccao) : Bool := c.acessivelUtentes ==> (c.fixo || decide (c.potW < 4000))

/-- Source: Portaria 1532/2008 [anexo] art. 88 n.º 6 (vigor 1900-01-01). Conditions for kitchens, fixed or mobile, of at most 20 kW: gas or electricity, 2 m from the public, A1 panels, fixed gas pipes (flexible up to 1,5 m from bottles to one appliance), cut-off, ventilation. -/
def art88n6 (c : Confeccao) : Bool :=
  decide (c.potW ≤ 20000) ==>
    (c.gasOuElectricidade && 2000 ≤ c.distPublico && c.blocoPainelA1 && c.tubagemGasConforme &&
     c.flexiveis.all (fun t => t.1 ≤ 1500 && t.2) && c.dispositivoCorte && c.ventilacao89 &&
     ((c.sitio == .tenda) ==> c.precaucoesTenda))

/-- Source: Portaria 1532/2008 [anexo] art. 88 n.ºs 1 a 6 (vigor 1900-01-01). All requirements on cooking appliances, including the ban in inflatable structures (n.º 4) and the kitchen arrangement in tents (n.º 5). -/
def art88 (l : Leitura88) (c : Confeccao) : Bool :=
  (exigeCozinhaIsolada c ==> c.cozinhaIsolada) && art88n2 c && c.cumpre86 && c.sitio != .insuflavel &&
  ((c.sitio == .tenda) ==> c.agrupadosComoCozinha) &&
  ((l == .geral || c.sitio != .edificio) ==> art88n6 c)

/-- Source: Portaria 1532/2008 [anexo] art. 88 n.º 7 (vigor 1900-01-01). Cooking vehicles or containers: inside buildings under the regulation; in tents, at least 5 m from structural or partition elements; in the open, more than 5 m from inflatables or tents. -/
def veiculoConfeccao (s : Sitio) (cumpreRegulamento : Bool) (distElementosTenda distInsuflaveisOuTendas : Option Nat) :
    Bool :=
  match s with
  | .edificio => cumpreRegulamento
  | .tenda => afastado distElementosTenda 5000
  | .arLivre => distInsuflaveisOuTendas.all (5000 < ·)
  | .insuflavel => false

/-- If n.º 6 covered every small kitchen, an appliance standing in a space open to the public could only comply by
exceeding 20 kW (and, outside dwellings, by being in an isolated kitchen): the exemption below 4 kW in n.º 2 would be
empty. -/
theorem art88_n2_sem_objecto (c : Confeccao) (hp : c.distPublico = 0) (h : art88 .geral c = true) :
    20000 < c.potW := by
  simp [art88, art88n6, hp] at h
  omega

/-- Under the narrower scope the exemption does operate: a movable 3 kW appliance in a bar is lawful. -/
theorem art88_n2_com_objecto : ∃ c : Confeccao,
    c.acessivelUtentes = true ∧ c.fixo = false ∧ c.distPublico = 0 ∧ art88 .recintos c = true :=
  ⟨{ habitacao := false, sitio := .edificio, potW := 3000, acessivelUtentes := true, fixo := false, cumpre86 := true,
     cozinhaIsolada := false, agrupadosComoCozinha := false, gasOuElectricidade := true, distPublico := 0,
     blocoPainelA1 := false, tubagemGasConforme := true, flexiveis := [], dispositivoCorte := false,
     ventilacao89 := false, precaucoesTenda := false }, by decide⟩

/-- Source: Portaria 1532/2008 [anexo] art. 90 (vigor 1900-01-01). Kitchens above 20 kW installed need signed manual devices by the main access that cut fuel and energy, whatever the type, and command the smoke control system. -/
def art90 (potW : Nat) (sinalizado juntoAcessoPrincipal cortaCombustivelEEnergia comandaControloFumo : Bool) : Bool :=
  decide (20000 < potW) ==> (sinalizado && juntoAcessoPrincipal && cortaCombustivelEEnergia && comandaControloFumo)

/-- What must meet the isolation classes of quadro XIV. -/
inductive Isolamento91
  | nenhum
  | compartimento
  /-- only floors, walls and doors around the cold store and kitchen taken together -/
  | envolventeConjunto
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 91 (vigor 1900-01-01). Cold stores above 70 kW go in an isolated compartment; next to a kitchen above 20 kW, unless it is the kitchen and dining-room case of article 21 n.º 2, only the envelope of the set must comply. -/
def art91 (potFrioW : Nat) (contiguoCozinha : Bool) (potCozinhaW : Nat) (caso21n2 : Bool) : Isolamento91 :=
  if potFrioW ≤ 70000 then .nenhum
  else if contiguoCozinha && 20000 < potCozinhaW && !caso21n2 then .envolventeConjunto
  else .compartimento

/-! ## Articles 93, 94, 98 and 99 -/

/-- An obstacle near a flue opening: how much higher than the opening it stands (0 if not higher), and its horizontal
distance. -/
structure Obstaculo where
  diferencaAltura : Nat
  distHorizontal : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 93 (vigor 1900-01-01). Flue openings: 0,5 m above the roof, horizontal distance to each higher obstacle at least the height difference (never more than 10 m required), access guaranteed. -/
def art93 (elevacao : Nat) (obstaculos : List Obstaculo) (acessoGarantido : Bool) : Bool :=
  500 ≤ elevacao && obstaculos.all (fun o => min o.diferencaAltura 10000 ≤ o.distHorizontal) && acessoGarantido

/-- Source: Portaria 1532/2008 [anexo] art. 80 n.º 1 (vigor 1900-01-01). General rule: combustion heating above 40 kW, except for a single dwelling, must be in a boiler room. -/
def exigeCentral80 (potW : Nat) (unicaHabitacao : Bool) : Bool := 40000 < potW && !unicaHabitacao

inductive Quadro | XIV | XV
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 80 n.º 3 (vigor 1900-01-01). Table giving the fire resistance of the boiler room: XIV up to 70 kW, XV above 70 and up to 2 000 kW. -/
def quadro80n3 (potW : Nat) : Option Quadro :=
  if potW ≤ 70000 then some .XIV else if potW ≤ 2000000 then some .XV else none

/-- Source: Portaria 1532/2008 [anexo] art. 94 b) (vigor 1900-01-01). Rooftop units with combustion appliances above 200 kW must be in a boiler room. -/
def exigeCentral94 (potCombustaoW : Nat) : Bool := 200000 < potCombustaoW

/-- Source: Portaria 1532/2008 [anexo] art. 94 (vigor 1900-01-01). Rooftop heating, cooling or air-conditioning units: occupied-area limits on accessible terraces, and boiler room under article 80 n.ºs 2 and 3 above 200 kW of combustion. -/
def art94 (terracoAcessivel respeitaAreaOcupada : Bool) (potCombustaoW : Nat)
    (emCentralTermica cumpre80n2 cumpre80n3 : Bool) : Bool :=
  (terracoAcessivel ==> respeitaAreaOcupada) &&
  (exigeCentral94 potCombustaoW ==> (emCentralTermica && cumpre80n2 && cumpre80n3))

/-- The two thresholds disagree exactly for units above 40 and up to 200 kW that serve more than one dwelling. -/
theorem cobertura_40_200 (p : Nat) (u : Bool) :
    (exigeCentral80 p u = true ∧ exigeCentral94 p = false) ↔ (40000 < p ∧ p ≤ 200000 ∧ u = false) := by
  cases u <;> simp [exigeCentral80, exigeCentral94]

/-- When article 94 sends a unit to article 80 n.º 3, table XV applies up to 2 000 kW and no table above. -/
theorem cobertura_sem_quadro (p : Nat) (h : exigeCentral94 p = true) :
    quadro80n3 p = if p ≤ 2000000 then some .XV else none := by
  simp [exigeCentral94] at h
  have : ¬ p ≤ 70000 := by omega
  simp [quadro80n3, this]

structure Filtro where
  /-- filter boxes of class A1, apart from glues and gaskets -/
  caixaA1 : Bool
  /-- distance from the box to the nearest combustible material -/
  distCombustiveis : Option Nat
  painelEquivalente : Bool
  reaccao : Reaccao
  /-- regenerable by washing with water in its box -/
  regeneravelPorAgua : Bool
  massaG : Nat
  /-- flow of the installation, m³ per hour -/
  caudal : Nat
  /-- smoke detectors immediately downstream, cutting power to fans and heating batteries and closing the duct -/
  detectoresComCorte : Bool
  colmatacaoControlada : Bool
  filtroOleo : Bool
  medidasDerrame : Bool
  sinalAfixado : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 98 n.º 3 (vigor 2020-08-01). Filter material at least D-s1, d2, or class F if washable in its box and at most 0,5 g per m³/h of flow. -/
def materialFiltro (f : Filtro) : Bool :=
  f.reaccao.satisfaz ⟨4, 1, 2⟩ || (f.regeneravelPorAgua && 2 * f.massaG ≤ f.caudal)

/-- Source: Portaria 1532/2008 [anexo] art. 98 (vigor 2020-08-01). Air filters in units above 10 000 m³/h: A1 box 0,2 m from combustibles or behind equivalent panels, material, smoke detectors with cut-off, clogging control, oil spill measures, warning sign. -/
def art98 (capacidadeM3h : Nat) (f : Filtro) : Bool :=
  decide (10000 < capacidadeM3h) ==>
    (f.caixaA1 && (afastado f.distCombustiveis 200 || f.painelEquivalente) && materialFiltro f &&
     f.detectoresComCorte && f.colmatacaoControlada && (f.filtroOleo ==> f.medidasDerrame) && f.sinalAfixado)

/-- Source: Portaria 1532/2008 [anexo] art. 99 (vigor 1900-01-01). Air inlets and outlets accessible to the public need a grille with mesh of at most 10 mm, or an equally effective element. -/
def art99 (acessivelPublico : Bool) (malha : Option Nat) (elementoEquivalente : Bool) : Bool :=
  acessivelPublico ==> (malha.any (· ≤ 10) || elementoEquivalente)

/-! ## Article 100: inflatable structures -/

/-- Source: Portaria 1532/2008 [anexo] art. 100 n.º 3 (vigor 2020-08-01). Evacuation is ordered when the normal unit is blocked for more than ten minutes, unless the emergency unit starts within them. Times in seconds from the failure. -/
def ordemEvacuacao (bloqueio : Nat) (arranqueEmergencia : Option Nat) : Bool :=
  600 < bloqueio && !arranqueEmergencia.any (· ≤ 600)

structure GrupoPressurizacao where
  /-- duct material class -/
  condutas : Reaccao
  antiRetorno : Bool
  obturacao : Resistencia
  /-- setting of the thermal fuse, °C -/
  fusivel : Nat
  /-- fed by the central emergency sources of article 72 -/
  fonteCentral : Bool
  motorTermico : Bool
  noExterior : Bool
  distEnvolvente : Nat
  /-- distance from the engine's outdoor fuel tank to the nearest inflatable or tent, if there is a tank -/
  distDeposito : Option Nat
  /-- the remaining conditions of article 74 -/
  cumpre74 : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 74 n.º 6 (vigor 1900-01-01). Outdoor generator fuel tanks must be more than 10 m from any inflatable structure or tent (the 5 m to buildings is among the other conditions). -/
def deposito74 (d : Option Nat) : Bool := d.all (10000 < ·)

/-- Source: Portaria 1532/2008 [anexo] art. 100 n.ºs 2, 4 e 5 (vigor 2020-08-01). Each unit: ducts at least A2-s1, d0, non-return device, EI 30 shutter with a 70 ºC fuse, central emergency supply; if engine-driven, outside at 5 m or more and under article 74. -/
def grupo100 (g : GrupoPressurizacao) : Bool :=
  g.condutas.satisfaz ⟨1, 1, 0⟩ && g.antiRetorno && g.obturacao.satisfaz (EI 30) && g.fusivel == 70 &&
  g.fonteCentral &&
  (g.motorTermico ==> (g.noExterior && 5000 ≤ g.distEnvolvente && deposito74 g.distDeposito && g.cumpre74))

/-- Source: Portaria 1532/2008 [anexo] art. 100 n.ºs 1 e 6 (vigor 2020-08-01). A normal and an emergency unit, both compliant, and automatic detection of a pressure drop that triggers n.º 3. -/
def art100 (normal emergencia : Option GrupoPressurizacao) (deteccaoAbaixamento : Bool) : Bool :=
  normal.any grupo100 && emergencia.any grupo100 && deteccaoAbaixamento

/-- The 5 m of article 100 n.º 5 does not help an engine carrying its own tank: article 74 n.º 6 pushes it beyond 10 m. -/
theorem grupo_com_deposito_10m (g : GrupoPressurizacao) (hm : g.motorTermico = true)
    (ht : g.distDeposito = some g.distEnvolvente) (h : grupo100 g = true) : 10000 < g.distEnvolvente := by
  simp [grupo100, deposito74, hm, ht] at h
  omega

/-! ## Articles 101 and 104: lifts -/

inductive Elemento101 | paredeNaoPortante | paredePortante | pavimento | porta
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 101 a) a c) (vigor 2020-08-01). Minimum resistance of the machine-room envelope. -/
def resistencia101 : Elemento101 → Resistencia
  | .paredeNaoPortante => EI 60
  | .paredePortante | .pavimento => REI 60
  | .porta => E_C 30

/-- Source: Portaria 1532/2008 [anexo] art. 101 (vigor 2020-08-01). Machine rooms, if any, of lifts above 100 kg: own room, reserved to specialised staff, isolated from all other spaces except the lift shaft. Each element carries whether it only faces the shaft. -/
def art101 (cargaKg : Nat) (localProprio reservado : Bool) (elementos : List (Elemento101 × Resistencia × Bool)) :
    Bool :=
  decide (100 < cargaKg) ==>
    (localProprio && reservado && elementos.all (fun e => e.2.2 || e.2.1.satisfaz (resistencia101 e.1)))

/-- Source: Portaria 1532/2008 [anexo] art. 104 n.º 1 (vigor 1900-01-01). A firefighters' lift is required in buildings higher than 28 m or with more than two floors below the reference plane. -/
def exigeAscensorBombeiros (altura pisosAbaixo : Nat) : Bool := 28000 < altura || 2 < pisosAbaixo

structure Ascensor where
  servePisosECompartimentos : Bool
  serveZonasRefugio : Bool
  /-- key switch at the reference floor giving exclusive service to firefighters -/
  interruptorChave : Bool
  /-- key and copy kept as in article 103 n.º 2 -/
  chaveLocalizada : Bool
  /-- meant to support evacuation on stretchers or beds -/
  macas : Bool
  acessoDuplo : Bool
  cargaKg : Nat
  /-- cabin, first and second dimension as listed in the article -/
  cabina : Nat × Nat
  portasDeslizantesAutomaticas : Bool
  larguraPorta : Nat
  /-- ceiling hatch, first and second dimension as listed -/
  alcapao : Nat × Nat
  alcapaoIdentificadoDesobstruido : Bool
  /-- means in the cabin to open the hatch fully from inside -/
  acessoAlcapao : Bool
  /-- if retractable steps are used: pitch, and load in newton -/
  degraus : Option (Nat × Nat)
  escadaAutoSocorro : Bool
  /-- travel between the reference floor and the farthest floor, seconds after the doors close -/
  percurso : Nat
  intercomunicacao : Bool
  energiaEmergencia72 : Bool
  caixaIndependente28 : Bool
  sinalPatamar : Bool
  pocoProtegidoAgua : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 104 n.º 5 a) (vigor 1900-01-01). Minimum rated load: 630 kg, or 1000 kg for stretcher evacuation or double access. -/
def cargaMin (macas acessoDuplo : Bool) : Nat := if macas || acessoDuplo then 1000 else 630

/-- Source: Portaria 1532/2008 [anexo] art. 104 n.º 5 b) (vigor 1900-01-01). Minimum cabin: 1,1 m x 1,4 m, or 1,1 m x 2,1 m for stretcher evacuation. -/
def cabinaMin (macas : Bool) : Nat × Nat := if macas then (1100, 2100) else (1100, 1400)

/-- Source: Portaria 1532/2008 [anexo] art. 104 n.º 5 c) (vigor 1900-01-01). Minimum door width: 0,8 m, or 1,1 m for stretcher evacuation. -/
def portaMin (macas : Bool) : Nat := if macas then 1100 else 800

/-- Source: Portaria 1532/2008 [anexo] art. 104 n.º 5 d) (vigor 1900-01-01). Hatch: at least 0,5 m x 0,7 m; for 630 kg lifts, 0,4 m x 0,5 m. -/
def alcapaoMin (cargaKg : Nat) : Nat × Nat := if cargaKg = 630 then (400, 500) else (500, 700)

/-- Source: Portaria 1532/2008 [anexo] art. 104 n.ºs 2 a 6, 8 e 9 (vigor 1900-01-01). Requirements on each firefighters' lift; the 0,4 m pitch and 1 200 N bind only if steps are the means chosen. -/
def art104 (a : Ascensor) : Bool :=
  a.servePisosECompartimentos && a.serveZonasRefugio && a.interruptorChave && a.chaveLocalizada &&
  cargaMin a.macas a.acessoDuplo ≤ a.cargaKg &&
  (cabinaMin a.macas).1 ≤ a.cabina.1 && (cabinaMin a.macas).2 ≤ a.cabina.2 &&
  a.portasDeslizantesAutomaticas && portaMin a.macas ≤ a.larguraPorta &&
  (alcapaoMin a.cargaKg).1 ≤ a.alcapao.1 && (alcapaoMin a.cargaKg).2 ≤ a.alcapao.2 &&
  a.alcapaoIdentificadoDesobstruido && a.acessoAlcapao && a.degraus.all (fun d => d.1 ≤ 400 && 1200 ≤ d.2) &&
  a.escadaAutoSocorro && a.percurso ≤ 60 && a.intercomunicacao && a.energiaEmergencia72 &&
  a.caixaIndependente28 && a.sinalPatamar && a.pocoProtegidoAgua

/-- The smaller hatch is available only to lifts at the bare minimum load, so never to a lift for stretchers or with
double access. -/
theorem alcapao_reduzido (a : Ascensor) (h : art104 a = true) (hr : alcapaoMin a.cargaKg = (400, 500)) :
    a.macas = false ∧ a.acessoDuplo = false := by
  have h630 : a.cargaKg = 630 := by
    unfold alcapaoMin at hr; split at hr <;> simp_all
  have hc : cargaMin a.macas a.acessoDuplo ≤ a.cargaKg := by
    simp [art104] at h; simp [h]
  rw [h630] at hc
  revert hc
  cases a.macas <;> cases a.acessoDuplo <;> simp [cargaMin]

/-- An electrical item of the lift. `ipSolido` is `none` for the code "X". -/
structure EquipEletrico where
  /-- in the shaft or on the cabin, within 1 m of a shaft wall holding landing doors -/
  juntoParedePortas : Bool
  /-- distance to the bottom of the pit -/
  distFundoPoco : Nat
  protegidoGotas : Bool
  ipSolido : Option Nat
  ipAgua : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 104 n.º 7 (vigor 1900-01-01). Within 1 m of a wall with landing doors: drip and splash protection or at least IP X3; less than 1 m from the pit bottom: IP 67. -/
def art104n7 (e : EquipEletrico) : Bool :=
  (e.juntoParedePortas ==> (e.protegidoGotas || decide (3 ≤ e.ipAgua))) &&
  (decide (e.distFundoPoco < 1000) ==> (e.ipSolido.any (6 ≤ ·) && 7 ≤ e.ipAgua))

/-- Source: Portaria 1532/2008 [anexo] art. 72 n.º 7 (vigor 2020-08-01). Safety equipment fed by central sources, outside technical fire compartments, needs at least IP X5. -/
def art72n7 (fonteCentral compartimentoTecnico : Bool) (ipAgua : Nat) : Bool :=
  (fonteCentral && !compartimentoTecnico) ==> decide (5 ≤ ipAgua)

/-- For an item by the landing doors, away from the pit and without other drip protection, article 104 n.º 7 alone admits
exactly two water ratings that article 72 n.º 7 refuses: 3 and 4. -/
theorem ascensor_ip (e : EquipEletrico) (hj : e.juntoParedePortas = true) (hf : 1000 ≤ e.distFundoPoco)
    (hg : e.protegidoGotas = false) :
    (art104n7 e = true ∧ art72n7 true false e.ipAgua = false) ↔ (e.ipAgua = 3 ∨ e.ipAgua = 4) := by
  have : ¬ e.distFundoPoco < 1000 := by omega
  simp [art104n7, art72n7, imp, hj, hg, this]
  omega

/-! ## Articles 106 and 107: combustible liquids and gases -/

inductive Local106 | viaEvacuacao | risco (r : Risco)
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 106 n.º 4 (vigor 1900-01-01). Whether combustible liquids or gases are banned in any quantity: escape routes, risk places D (except flammable liquids within one day's need), E and F. Volumes in ml. -/
def interdito106 (l : Local106) (liquidoInflamavel : Bool) (volume necessidadeDiaria : Nat) : Bool :=
  match l with
  | .viaEvacuacao | .risco .E | .risco .F => true
  | .risco .D => !(liquidoInflamavel && volume ≤ necessidadeDiaria)
  | _ => false

/-- Gas held in one dwelling, or in one fire compartment of a utilização-tipo. -/
structure GasInterior where
  GPL : Bool
  /-- `none`: inside a dwelling -/
  ut : Option UT
  /-- bottles, full or empty -/
  garrafas : Nat
  cartuchos : Nat
  /-- total capacity, ml (= cm³) -/
  capacidade : Nat
  /-- the applicable legislation, and for other gases the need for and permission of the appliances -/
  condicoesLegais : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 106 n.º 5 (vigor 1900-01-01). Gas in places of use: LPG in dwellings or UT III to XII, up to four bottles or in cartridges; other gases in UT III to XI, up to two bottles; 106 dm³ in total either way. -/
def art106n5 (g : GasInterior) : Bool :=
  g.capacidade ≤ 106000 && g.condicoesLegais &&
  (if g.GPL then
    g.ut.all (fun u => 3 ≤ u.num) && g.garrafas ≤ 4 && (g.garrafas == 0 || g.cartuchos == 0)
  else
    g.ut.any (fun u => 3 ≤ u.num && u.num ≤ 11) && g.garrafas ≤ 2 && g.cartuchos == 0)

/-- Non-LPG bottles never fit article 106 n.º 5 in industrial premises (UT XII), whatever the quantity. -/
theorem gas_nao_GPL_XII (g : GasInterior) (hg : g.GPL = false) (hu : g.ut = some .XII) : art106n5 g = false := by
  simp [art106n5, hg, hu, UT.num]

/-- Combustible contents of a space: gases present, and liquid volume (ml) by flash point: below 21 ºC, from 21 and below
55 ºC, 55 ºC or above. -/
structure Conteudo where
  gases : Bool
  liqAte21 : Nat
  liq21a55 : Nat
  liq55 : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 106 n.º 6 b) (vigor 1900-01-01). Volume in ml above which liquids of a given flash point (tenths of ºC) require a sign: 10 l, 50 l, 250 l. -/
def limiarSinal (inflamacaoDecimos : Nat) : Nat :=
  if inflamacaoDecimos < 210 then 10000 else if inflamacaoDecimos < 550 then 50000 else 250000

/-- Source: Portaria 1532/2008 [anexo] art. 106 n.º 6 (vigor 1900-01-01). Except inside dwellings, a danger and no-smoking sign is due for any combustible gas and for liquids above 10, 50 or 250 l by flash point. -/
def exigeSinal106 (interiorHabitacao : Bool) (c : Conteudo) : Bool :=
  !interiorHabitacao && (c.gases || 10000 < c.liqAte21 || 50000 < c.liq21a55 || 250000 < c.liq55)

/-- Source: Portaria 1532/2008 [anexo] art. 106 n.º 7 (vigor 1900-01-01). Permanent natural ventilation, with openings low and high, is due in the spaces of n.º 6 in UT III to XI, and in UT XII if they are warehouses of these products. -/
def exigeVentilacao106 (interiorHabitacao : Bool) (c : Conteudo) (u : UT) (armazem : Bool) : Bool :=
  exigeSinal106 interiorHabitacao c && ((3 ≤ u.num && u.num ≤ 11) || (u == .XII && armazem))

/-- Source: Portaria 1532/2008 [anexo] art. 106 n.º 7 (vigor 1900-01-01). Total opening section at least 1 % of the floor area and at least 0,1 m², distributed low and high; warehouses in UT XII also follow title VIII, chapter X. Areas in cm². -/
def ventilacao106 (u : UT) (areaCm2 seccaoCm2 : Nat) (inferioresESuperiores cumpreCapituloX : Bool) : Bool :=
  areaCm2 ≤ 100 * seccaoCm2 && 1000 ≤ seccaoCm2 && inferioresESuperiores && ((u == .XII) ==> cumpreCapituloX)

/-- The 0,1 m² floor is what binds exactly up to 10 m² of floor area. -/
theorem ventilacao_minimo (a : Nat) : (∀ s, 1000 ≤ s → a ≤ 100 * s) ↔ a ≤ 100000 := by
  constructor
  · intro h; have := h 1000 (Nat.le_refl _); omega
  · intro h s hs; omega

/-- Source: Portaria 1532/2008 [anexo] art. 106 n.º 8 (vigor 1900-01-01). Fuel tanks under buildings or enclosures are banned, except diesel tanks below 500 l installed under the regulation and needed for generators. -/
def depositoSobEdificio (gasoleo : Bool) (volume : Nat) (instalacaoConforme paraGrupoGerador : Bool) : Bool :=
  gasoleo && volume < 500000 && instalacaoConforme && paraGrupoGerador

/-- Source: Portaria 1532/2008 [anexo] art. 74 n.º 5 (vigor 1900-01-01). Fuel with flash point of 55 ºC or more at the generator: fixed tanks, at most 500 l. -/
def deposito74n5 (reservatorioFixo : Bool) (volume : Nat) : Bool := reservatorioFixo && volume ≤ 500000

/-- For a compliant diesel generator tank, the two limits disagree only at exactly 500 l. -/
theorem gasoleo_500 (v : Nat) :
    (deposito74n5 true v = true ∧ depositoSobEdificio true v true true = false) ↔ v = 500000 := by
  simp [deposito74n5, depositoSobEdificio]; omega

/-- Source: Portaria 1532/2008 [anexo] art. 107 n.º 2 (vigor 1900-01-01). Within one utilização-tipo, gas installations fed by networks or central sources must all use the same gas family. -/
def familiaUnica (familias : List Nat) : Bool := familias.all (fun f => familias.all (· == f))

/-- Source: Portaria 1532/2008 [anexo] art. 107 n.º 3 (vigor 1900-01-01). A place using combustible fluids is risk place C if it holds liquid-fuel tanks or gas equipment above 40 kW in total. -/
def riscoC107 (reservatorioLiquidos : Bool) (potGasW : Nat) : Bool := reservatorioLiquidos || 40000 < potGasW

/-- Source: Portaria 1532/2008 [anexo] art. 107 n.ºs 4 e 5 (vigor 1900-01-01). Emergency cut-off valve, signed and always accessible, outside the compartment unless the place of use also contains its own exclusive tank. -/
def valvula107 (existe sinalizada acessivel noExterior localComReservatorioExclusivo : Bool) : Bool :=
  existe && sinalizada && acessivel && (noExterior || localComReservatorioExclusivo)

/-- Source: Portaria 1532/2008 [anexo] art. 107 n.º 6 (vigor 1900-01-01). Boiler rooms may not burn flammable liquids with flash point below 55 ºC (tenths of ºC; `none` if the fuel is not a liquid) nor store flammable matter. -/
def centralTermica107 (inflamacaoDecimos : Option Nat) (armazenaInflamaveis : Bool) : Bool :=
  inflamacaoDecimos.all (550 ≤ ·) && !armazenaInflamaveis

/-! ## Articles 109, 111 and 112: signs -/

/-- Source: Portaria 1532/2008 [anexo] art. 109 (vigor 1900-01-01). Sign area A (mm²) for viewing distance d (mm): A ≥ d²/2000, with d counted as at least 6 m and not above 50 m. -/
def placa109 (area d : Nat) : Bool := d ≤ 50000 && max d 6000 * max d 6000 ≤ 2000 * area

/-- No sign may be smaller than 180 cm². -/
theorem placa_minima (a d : Nat) (h : placa109 a d = true) : 18000 ≤ a := by
  simp [placa109] at h
  have := Nat.mul_le_mul (Nat.le_max_right d 6000) (Nat.le_max_right d 6000)
  omega

/-- A sign large enough for one distance is large enough for every shorter one. -/
theorem placa_monotona (a d e : Nat) (hed : e ≤ d) (h : placa109 a d = true) : placa109 a e = true := by
  simp [placa109] at h ⊢
  have hm : max e 6000 ≤ max d 6000 := by omega
  have := Nat.mul_le_mul hm hm
  omega

/-- 1,25 m² is enough for every permitted distance. -/
theorem placa_maxima (d : Nat) (h : d ≤ 50000) : placa109 1250000 d = true := by
  apply placa_monotona 1250000 50000 d h
  decide

/-- How a sign is mounted (article 111 n.º 1; the list is of permitted options). -/
inductive Montagem | paralela | perpendicularOuSuspensa | angulo45
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 111 n.º 1 (vigor 1900-01-01). Number of faces carrying information: one if parallel to the wall, two if perpendicular, hung from the ceiling, or at 45º. -/
def faces111 : Montagem → Nat
  | .paralela => 1
  | .perpendicularOuSuspensa | .angulo45 => 2

/-- Source: Portaria 1532/2008 [anexo] art. 111 (vigor 1900-01-01). The sign is visible wherever its information is needed; if it projects from its support, it is fixed between 2,1 m and 3 m high, except in large spaces with a reasoned justification. -/
def art111 (visivelOndeNecessario : Bool) (m : Montagem) (facesComInformacao : Nat) (saliente : Bool) (altura : Nat)
    (espacoAmplo justificacao : Bool) : Bool :=
  visivelOndeNecessario && facesComInformacao == faces111 m &&
  (saliente ==> ((2100 ≤ altura && altura ≤ 3000) || (espacoAmplo && justificacao)))

/-- Source: Portaria 1532/2008 [anexo] art. 112 n.º 1 (vigor 2020-08-01). From each point whose line of sight makes more than 45º with the wall, the sign must be clearly distinguishable. Points: (angle in degrees, distinguishable). -/
def art112n1 (pontos : List (Nat × Bool)) : Bool := pontos.all (fun p => decide (45 < p.1) ==> p.2)

/-- Where a sign stands. -/
inductive Local112 | viaHorizontal | viaVertical | localPermanencia
  deriving DecidableEq

structure Placa112 where
  lugar : Local112
  /-- about evacuation, or about means of intervention, alarm and alert -/
  evacuacaoOuMeios : Bool
  /-- angle with the possible directions of escape, degrees -/
  angulo : Nat
  distancia : Nat
  /-- glued directly on a one- or two-faced diffuser -/
  coladaNoDifusor : Bool
  /-- horizontal distance to the nearest light source -/
  distLuz : Nat
  categoria : Nat
  ut : UT
  /-- gluing harms neither the minimum light levels nor the minimum sign size -/
  colagemSemPrejuizo : Bool

def Placa112.emVia (p : Placa112) : Bool := p.lugar != .localPermanencia

/-- Source: Portaria 1532/2008 [anexo] art. 112 n.º 8 (vigor 2020-08-01). Signs may be glued on diffusers in escape routes, and in places of the 1.ª categoria of UT III to XI if light levels and sign sizes do not suffer. -/
def colagemPermitida (p : Placa112) : Bool :=
  p.emVia || (p.categoria == 1 && 3 ≤ p.ut.num && p.ut.num ≤ 11 && p.colagemSemPrejuizo)

/-- Source: Portaria 1532/2008 [anexo] art. 112 n.ºs 2, 4, 7 e 8 (vigor 2020-08-01). In escape routes, evacuation and equipment signs are perpendicular or at 45º to the escape; distance from 6 to 30 m; less than 2 m from a light source and not glued on it, save n.º 8. -/
def art112Placa (p : Placa112) : Bool :=
  ((p.emVia && p.evacuacaoOuMeios) ==> (p.angulo == 90 || p.angulo == 45)) &&
  6000 ≤ p.distancia && p.distancia ≤ 30000 &&
  (if p.coladaNoDifusor then colagemPermitida p else p.distLuz < 2000)

/-- Source: Portaria 1532/2008 [anexo] art. 112 n.ºs 3, 5 e 6 (vigor 2020-08-01). Signs at changes of direction; an exit or direction sign visible from every occupiable point of places of stay and public horizontal routes; on vertical routes, floor number or exit at the access landing and direction at the intermediate one. -/
def art112Conjunto (l : Local112) (acessivelPublico : Bool) (mudancasDireccaoSinalizadas : Bool)
    (visivelDeTodosOsPontos patamarAcesso patamarIntermedio : Bool) : Bool :=
  ((l != .localPermanencia) ==> mudancasDireccaoSinalizadas) &&
  ((l == .localPermanencia || (l == .viaHorizontal && acessivelPublico)) ==> visivelDeTodosOsPontos) &&
  ((l == .viaVertical) ==> (patamarAcesso && patamarIntermedio))

/-- If the distance of article 112 n.º 4 is the viewing distance of article 109, 0,45 m² is enough for every sign in
escape routes and places of stay. -/
theorem placa_450000 (p : Placa112) (h : art112Placa p = true) : placa109 450000 p.distancia = true := by
  have hd : p.distancia ≤ 30000 := by
    simp only [art112Placa, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.1.2
  exact placa_monotona 450000 30000 _ hd (by decide)

/-! ## Article 114: emergency lighting -/

/-- Source: Portaria 1532/2008 [anexo] art. 114 n.º 1 (vigor 1900-01-01). Discharge lamps reach 50 % of intensity within 5 s and 100 % within 60 s. -/
def arranqueLampada (ate50 ate100 : Nat) : Bool := ate50 ≤ 5 && ate100 ≤ 60

/-- Source: Portaria 1532/2008 [anexo] art. 114 n.º 2 (vigor 1900-01-01). Minimum autonomy in minutes: the evacuation time of the spaces served, never below 15. -/
def autonomiaMin (tempoEvacuacaoMin : Nat) : Nat := max tempoEvacuacaoMin 15

/-- Places for article 114 n.º 3. -/
inductive Local114
  | risco (r : Risco) (quarto : Bool)
  /-- public changing rooms or toilets -/
  | vestiarioOuSanitario (areaCm2 : Nat) (mobilidadeCondicionada : Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 114 n.º 3 (vigor 1900-01-01). Ambient lighting is due in risk places B, C, D, F, and E except bedrooms, and in public changing rooms or toilets above 10 m² or meant for users with reduced mobility. -/
def exigeAmbiente : Local114 → Bool
  | .risco r quarto => r == .B || r == .C || r == .D || r == .F || (r == .E && !quarto)
  | .vestiarioOuSanitario a mob => 100000 < a || mob

/-- Source: Portaria 1532/2008 [anexo] art. 114 n.º 4 (vigor 1900-01-01). Ambient lighting gives at least 1 lux at the floor, as uniform as possible. Readings in millilux. -/
def iluminanciaAmbiente (pavimento : List Nat) (uniforme : Bool) : Bool := pavimento.all (1000 ≤ ·) && uniforme

/-- The points listed in article 114 n.º 5. -/
inductive Ponto114
  | interseccaoCorredores | mudancaDireccao | patamar | camaraCortaFogo | botaoAlarme | comandoSeguranca
  | primeiraIntervencao | saida
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 114 n.º 5 (vigor 1900-01-01). Route lighting gives 5 lux at 1 m from the floor or obstacle, and each listed point has a device less than 2 m away in horizontal projection. Data: lux in millilux; points with the distance to the nearest device. -/
def balizagem (luxA1m : List Nat) (pontos : List (Ponto114 × Nat)) : Bool :=
  luxA1m.all (5000 ≤ ·) && pontos.all (fun p => p.2 < 2000)

/-! ## Articles 121 and 123: alarm sounders and power -/

/-- Transmission technology of the detection installation. -/
inductive Tecnologia | cabo | radio
  deriving DecidableEq

structure Difusor where
  /-- placing it out of reach is possible -/
  possivelForaAlcance : Bool
  foraAlcance : Bool
  altura : Nat
  protegido : Bool
  inconfundivel : Bool
  audivelEmTodos : Bool
  tecnologia : Tecnologia
  /-- fed on mains failure under articles 72 and 73 -/
  alimentacaoFalhaRede : Bool
  /-- alarm can be stopped by hand or automatically after a set time -/
  interrupcao : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 121 n.ºs 1 a 3 (vigor 2020-08-01). Sounders out of reach where possible, shielded if below 2,25 m, unmistakable and audible everywhere; with cable transmission, supply on mains failure and a way to stop the signal. -/
def art121 (d : Difusor) : Bool :=
  (d.possivelForaAlcance ==> d.foraAlcance) && (decide (d.altura < 2250) ==> d.protegido) &&
  d.inconfundivel && d.audivelEmTodos && ((d.tecnologia == .cabo) ==> (d.alimentacaoFalhaRede && d.interrupcao))

/-- Source: Portaria 1532/2008 [anexo] art. 121 n.º 4 (vigor 2020-08-01). Whether the general alarm may be a recorded message: space with a sound system, not UT I, V or VII, played after the programme stops, launched from the security post, described in the internal emergency plan. -/
def mensagemGravadaPermitida (sonorizacao : Bool) (u : UT) (aposInterrupcaoPrograma doPostoSeguranca noPlano : Bool) :
    Bool :=
  sonorizacao && u != .I && u != .V && u != .VII && aposInterrupcaoPrograma && doPostoSeguranca && noPlano

/-- Source: Portaria 1532/2008 [anexo] art. 121 n.º 5 (vigor 2020-08-01). In the places of n.º 4 with more than 200 people, while the public is there, the alarm must be designed not to cause panic. -/
def exigeNaoCausarPanico (sonorizacao : Bool) (u : UT) (efectivo : Nat) (publicoPresente : Bool) : Bool :=
  sonorizacao && u != .I && u != .V && u != .VII && 200 < efectivo && publicoPresente

/-- Source: Portaria 1532/2008 [anexo] art. 121 n.º 6 (vigor 2020-08-01). Emergency lighting comes on before the message is broadcast. Instants in seconds. -/
def ordemMensagem (ligacaoIluminacao inicioMensagem : Nat) : Bool := ligacaoIluminacao < inicioMensagem

/-- Source: Portaria 1532/2008 [anexo] art. 123 n.º 2 a) e b) (vigor 2020-08-01). Minimum standby hours, then minutes of general alarm: 72 h and 30 min if not permanently watched, 12 h and 5 min if watched. -/
def autonomia123 (vigiadaEmPermanencia : Bool) : Nat × Nat := if vigiadaEmPermanencia then (12, 5) else (72, 30)

/-- An emergency source supporting the alarm installation. -/
structure Fonte123 where
  alimentaInstalacaoAlarme : Bool
  alimentaCentral : Bool
  incorporadaNaCentral : Bool
  incorporadaNasUnidadesAutonomas : Bool
  vigiliaHoras : Nat
  alarmeMinutos : Nat
  alimentaOutrasInstalacoes : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 123 n.ºs 1 a 3 (vigor 2020-08-01). Supply of the alarm installation on mains failure (with radio transmission, at least the panel), source built into the panel and, with cable, into the stand-alone alarm units if any, autonomy, exclusive use. -/
def art123 (t : Tecnologia) (existemUnidadesAutonomas vigiada : Bool) (f : Fonte123) : Bool :=
  (match t with | .cabo => f.alimentaInstalacaoAlarme | .radio => f.alimentaCentral) &&
  f.incorporadaNaCentral && ((t == .cabo && existemUnidadesAutonomas) ==> f.incorporadaNasUnidadesAutonomas) &&
  (autonomia123 vigiada).1 ≤ f.vigiliaHoras && (autonomia123 vigiada).2 ≤ f.alarmeMinutos &&
  !f.alimentaOutrasInstalacoes

/-- What a central battery feeds, among the installations present. -/
structure BateriaCentral where
  deteccao : Bool
  comandosExtincao : Bool
  outras : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 72 n.º 5 (vigor 2020-08-01). Central batteries must feed detection and alarm (n.º 4 i)) and the controls of automatic extinguishing (n.º 4 l)), where these exist. -/
def art72n5 (existeDeteccao existeExtincao : Bool) (b : BateriaCentral) : Bool :=
  (existeDeteccao ==> b.deteccao) && (existeExtincao ==> b.comandosExtincao)

/-- Source: Portaria 1532/2008 [anexo] art. 123 n.º 3 (vigor 2020-08-01). Exclusivity read as reaching central batteries too: one that supports detection may serve nothing else. -/
def art123n3Central (b : BateriaCentral) : Bool := b.deteccao ==> !(b.comandosExtincao || b.outras)

/-- Under that reading no central battery complies in a building with both detection and automatic extinguishing. -/
theorem bateria_central_conflito (b : BateriaCentral) : ¬ (art72n5 true true b = true ∧ art123n3Central b = true) := by
  cases b with | mk d e o => cases d <;> cases e <;> cases o <;> decide

/-! ## Articles 130 and 131: alarm configuration in mixed buildings -/

/-- A utilização-tipo in a building. `cat` is its risk category, 1 to 4. -/
structure Uso where
  ut : UT
  cat : Nat
  exclusivamenteAcimaSolo : Bool
  /-- UT II only: covered and closed -/
  cobertoFechado : Bool
  /-- UT VII rural, nature or homestay tourism -/
  turismoRural : Bool
  /-- people in risk places E -/
  efectivoE : Nat

/-- The stricter of two requirements; `none` requires nothing. -/
def maisExigente : Option Nat → Option Nat → Option Nat
  | none, b => b
  | a, none => a
  | some a, some b => some (max a b)

/-- Source: Portaria 1532/2008 [anexo] art. 126 (vigor 1900-01-01). UT I: exempt in the 1.ª and 2.ª categories, configuration 2 in the others (dwellings themselves always exempt; automatic alert in the 4.ª). -/
def config126 (cat : Nat) : Nat := if cat ≤ 2 then 0 else 2

/-- Source: Portaria 1532/2008 [anexo] art. 128 (vigor 1900-01-01). UT III, VIII, IX and X: configuration 1 in the 1.ª category, 3 otherwise. -/
def config128 (cat : Nat) : Nat := if cat = 1 then 1 else 3

/-- Source: Portaria 1532/2008 [anexo] art. 129 (vigor 2020-08-01). UT IV, V, VI, VII, XI and XII: configuration 3; in the 1.ª category, 1 for UT VII and small rural tourism above ground, 2 for the others if wholly above ground. -/
def config129 (u : Uso) : Nat :=
  if u.cat = 1 then
    if u.ut = .VII || (u.turismoRural && u.exclusivamenteAcimaSolo && u.efectivoE ≤ 20) then 1
    else if u.exclusivamenteAcimaSolo then 2
    else 3
  else 3

/-- Source: Portaria 1532/2008 [anexo] art. 127 n.ºs 1 e 2 (vigor 1900-01-01). UT II: configuration 3 if covered, closed and in exclusive use; 2 if the building is exempt from alarm; otherwise the article is silent. -/
def config127 (exclusiva cobertoFechado edificioIsento : Bool) : Option Nat :=
  if edificioIsento then some 2 else if exclusiva && cobertoFechado then some 3 else none

/-- Configuration that articles 126 to 129 give, in an exclusive or a mixed building. -/
def configPropria (exclusiva edificioIsento : Bool) (u : Uso) : Option Nat :=
  match u.ut with
  | .I => some (config126 u.cat)
  | .II => config127 exclusiva u.cobertoFechado edificioIsento
  | .III | .VIII | .IX | .X => some (config128 u.cat)
  | .IV | .V | .VI | .VII | .XI | .XII => some (config129 u)

/-- A mixed building. -/
structure Misto where
  comunicacoesComuns : Bool
  incluiI : Bool
  /-- exempt from alarm (relevant to article 127 n.º 2) -/
  isento : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 130 n.ºs 1 a 3 (vigor 2020-08-01). Minimum configuration in a mixed building. No common communications: as if in exclusive use. With them: 3 from the 2.ª category up except UT I and II; at least 2 for the others if the building includes UT I; otherwise the own rule of the type. -/
def config130 (m : Misto) (u : Uso) : Option Nat :=
  if !m.comunicacoesComuns then configPropria true false u
  else
    maisExigente (configPropria false m.isento u)
      (maisExigente
        (if 2 ≤ u.cat && u.ut != .I && u.ut != .II then some 3 else none)
        (if m.incluiI && u.ut != .I then some 2 else none))

/-- Source: Portaria 1532/2008 [anexo] art. 130 n.º 2 (vigor 2020-08-01). A signalling panel gathering all information, at the security post, is due when common communications exist and some UT other than I and II is of the 2.ª category or above. -/
def exigeQuadroSinalizacao (m : Misto) (usos : List Uso) : Bool :=
  m.comunicacoesComuns && usos.any (fun u => 2 ≤ u.cat && u.ut != .I && u.ut != .II)

/-- Source: Portaria 1532/2008 [anexo] art. 130 n.ºs 3 e 4 (vigor 2020-08-01). Sounders required at the staircase when UT I shares communications with other types: one, or one per landing giving access to dwellings if the stair is enclosed. -/
def difusoresEscada (m : Misto) (enclausurada : Bool) (patamaresFogos : Nat) : Nat :=
  if m.comunicacoesComuns && m.incluiI then (if enclausurada then patamaresFogos else 1) else 0

/-- Source: Portaria 1532/2008 [anexo] art. 131 (vigor 1900-01-01). Risk places C and F must have, or be within, an alarm system of at least configuration 2, wherever they are. -/
def config131 (r : Risco) (doEdificio : Option Nat) : Option Nat :=
  if r = .C || r = .F then maisExigente doEdificio (some 2) else doEdificio

/-- Finding that depends on the reading: a car park (UT II) in a mixed building with common
communications, without UT I and not exempt, has no configuration fixed by the letter of any of
articles 126 to 130, whatever its category and whether or not it is covered. No gap if article 127
n.º 2 supposes configuration 3 in the buildings that are not exempt. -/
theorem estacionamento_sem_configuracao (m : Misto) (u : Uso) (hu : u.ut = .II) (hc : m.comunicacoesComuns = true)
    (hi : m.incluiI = false) (hs : m.isento = false) : config130 m u = none := by
  simp [config130, configPropria, config127, maisExigente, hu, hc, hi, hs]

/-- In the same reading, with common communications, that is the only case left without a
configuration. -/
theorem lacuna_so_estacionamento (m : Misto) (u : Uso) (hc : m.comunicacoesComuns = true) :
    config130 m u = none ↔ (u.ut = .II ∧ m.incluiI = false ∧ m.isento = false) := by
  obtain ⟨c, i, s⟩ := m
  obtain ⟨t, cat, a, f, r, e⟩ := u
  simp only at hc
  subst hc
  by_cases h2 : 2 ≤ cat <;> cases i <;> cases s <;> cases t <;>
    simp [config130, configPropria, config127, maisExigente, h2]

/-- The same car park without common communications, if covered and closed, needs configuration 3. -/
theorem estacionamento_sem_comunicacoes (m : Misto) (u : Uso) (hu : u.ut = .II) (hf : u.cobertoFechado = true)
    (hc : m.comunicacoesComuns = false) : config130 m u = some 3 := by
  simp [config130, configPropria, config127, hu, hf, hc]

/-- Article 131 overrides the exemption of article 126: a risk place C in an exempt residential building still needs
configuration 2. -/
theorem risco_C_em_edificio_isento (cat : Nat) (h : cat ≤ 2) :
    config131 .C (some (config126 cat)) = some 2 := by
  simp [config126, config131, maisExigente, h]

/-! ## Articles 134 and 135: smoke control -/

inductive Desenfumagem | passiva | activa
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 134 n.ºs 2, 3 e 5 (vigor 2020-08-01). Passive: natural draught, with air-inlet and smoke openings to the outside, direct or ducted. Active: mechanical extraction, with natural or mechanical air supply. -/
def classificar (extraccaoMecanica admissaoMecanica aberturasAdmissao aberturasSaida : Bool) : Option Desenfumagem :=
  if extraccaoMecanica then (if admissaoMecanica || aberturasAdmissao then some .activa else none)
  else if !admissaoMecanica && aberturasAdmissao && aberturasSaida then some .passiva
  else none

/-- Source: Portaria 1532/2008 [anexo] art. 134 n.º 4 (vigor 2020-08-01). Passive smoke extraction is not allowed in large covered places, including courtyards and atria, higher than 12 m. -/
def desenfumagemPermitida (amploCoberto : Bool) (altura : Nat) (d : Desenfumagem) : Bool :=
  !(amploCoberto && 12000 < altura && d == .passiva)

/-- Methods of article 134 n.º 1. -/
inductive Metodo | varrimento | hierarquiaPressoes
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 134 n.ºs 1 e 6 (vigor 2020-08-01). Smoke is controlled by sweeping, or by pressure hierarchy with the fire place below the adjacent ones (pressures in Pa); building ventilation may take part if it meets the chapter. -/
def art134Metodo (m : Metodo) (pressaoLocal : Int) (pressaoAdjacentes : List Int) (usaVentilacao cumpreCapitulo : Bool) :
    Bool :=
  (match m with
   | .varrimento => true
   | .hierarquiaPressoes => pressaoAdjacentes.all (pressaoLocal < ·)) && (usaVentilacao ==> cumpreCapitulo)

/-- Spaces of article 135 n.º 1. -/
inductive Espaco135
  | viaVertical (enclausurada : Bool)
  | camaraCortaFogo
  /-- `art25`: one of those of article 25 n.º 1 -/
  | viaHorizontal (art25 : Bool)
  | pisoSubsolo (efectivo areaCm2 : Nat)
  | riscoB (efectivo : Nat)
  /-- `agravado`: those of article 11 n.º 3 of DL 220/2008 -/
  | riscoC (agravado : Bool)
  /-- `ligadaSala`: the case of article 21 n.º 2 -/
  | cozinha (ligadaSala : Bool)
  /-- atrium or corridor next to an inner courtyard meeting article 19 n.º 1 a) -/
  | juntoPatio (condicoes19 coberto : Bool)
  | utII (coberto : Bool)
  | utXII
  | cenico (isolavel : Bool)
  | outro

/-- Source: Portaria 1532/2008 [anexo] art. 135 n.º 1 (vigor 2020-08-01). Spaces that must have smoke control, among them buried floors with more than 200 people or more than 400 m², and risk places B with more than 500 people. -/
def exigeControloFumo : Espaco135 → Bool
  | .viaVertical enc => enc
  | .camaraCortaFogo => true
  | .viaHorizontal a => a
  | .pisoSubsolo n a => 200 < n || 4000000 < a
  | .riscoB n => 500 < n
  | .riscoC ag => ag
  | .cozinha lig => lig
  | .juntoPatio c cob => c && cob
  | .utII cob => cob
  | .utXII => true
  | .cenico iso => iso
  | .outro => false

/-- A smoke control installation. -/
structure Controlo where
  sobrepressao : Bool
  activo : Bool
  arranqueAutomatico : Bool
  /-- backed by emergency passive extraction operated only by firefighters -/
  passivaEmergenciaBombeiros : Bool
  /-- screens between kitchen and dining rooms -/
  paineisCantonamento : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 135 n.º 2 (vigor 2020-08-01). Enclosed vertical routes in buildings above 28 m: overpressure, duplicated by emergency passive extraction reserved to firefighters. -/
def art135n2 (enclausurada : Bool) (altura : Nat) (c : Controlo) : Bool :=
  (enclausurada && 28000 < altura) ==> (c.sobrepressao && c.passivaEmergenciaBombeiros)

/-- Source: Portaria 1532/2008 [anexo] art. 135 n.º 3 (vigor 2020-08-01). Enclosed horizontal routes in buildings above 28 m: active systems with automatic start (air may come from outside or from the fire lobby). -/
def art135n3 (enclausurada : Bool) (altura : Nat) (c : Controlo) : Bool :=
  (enclausurada && 28000 < altura) ==> (c.activo && c.arranqueAutomatico)

/-- Source: Portaria 1532/2008 [anexo] art. 135 n.º 4 (vigor 2020-08-01). Kitchens linked to dining rooms: active extraction and screens between them. -/
def art135n4 (ligadaSala : Bool) (c : Controlo) : Bool := ligadaSala ==> (c.activo && c.paineisCantonamento)

/-- "Mais do que um piso abaixo do plano de referência": the building has several buried floors, or the floor itself lies
deeper than the first. -/
inductive Leitura135 | porEdificio | porProfundidade
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 135 n.º 5 (vigor 2020-08-01). Whether a buried floor must use active means: more than one floor below the reference plane. `nivel` is 1 for the first buried floor. -/
def exigeActivo135 (l : Leitura135) (pisosEnterrados nivel : Nat) : Bool :=
  match l with
  | .porEdificio => 1 ≤ nivel && nivel ≤ pisosEnterrados && 1 < pisosEnterrados
  | .porProfundidade => nivel ≤ pisosEnterrados && 1 < nivel

/-- Source: Portaria 1532/2008 [anexo] art. 135 n.º 6 (vigor 2020-08-01). Stairs serving buried floors must be pressurised unless they exit directly outside. -/
def escadaPressurizada (serveSubsolo saidaDirectaExterior : Bool) : Bool := serveSubsolo && !saidaDirectaExterior

/-- The two readings of n.º 5 differ only for the first buried floor of a building with two or more. -/
theorem leituras_135 (p n : Nat) :
    exigeActivo135 .porEdificio p n ≠ exigeActivo135 .porProfundidade p n ↔ (n = 1 ∧ 2 ≤ p) := by
  unfold exigeActivo135
  by_cases h1 : n = 1 <;> by_cases h2 : 2 ≤ p <;> by_cases h3 : 1 ≤ n <;> by_cases h4 : n ≤ p <;> by_cases h5 : 1 < p <;>
    by_cases h6 : 1 < n <;> simp [h1, h2, h3, h4, h5, h6] <;> omega

end Law.Acts.Portaria_1532_2008.P003
