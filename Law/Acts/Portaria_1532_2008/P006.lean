import Law.Common

/-!
# Portaria 1532/2008 (fire-safety regulation, RT-SCIE), title VIII: stages, stations, campsites, sports grounds, museums

## Articles formalized (all of the annex)
Performance spaces, use-type VI: 241, 242, 246, 249, 250, 252, 253, 255. Stations and shops, use-type VIII: 258, 261, 262,
263, 264, 265, 267, 271, 272, 274. Campsites and sports grounds, use-type IX: 279, 281, 282, 284, 285. Museums and
galleries, use-type X: 290.

## Units
Lengths in cm, areas in dm² (`m2 n` is n m²), speeds in mm/s, widths of passage in whole UP (unidades de passagem),
fire-resistance times in minutes.

## Modelling choices and readings
* "Classe X ou superior" is tested with `Resistencia.cobre` (at least the same functions, for at least the same time) and
  `Reacao.cobre` (main class, smoke and droplet indices each at least as good). "EI ou REI 90" therefore asks for E and I
  for 90 minutes, and "REI ou R 120" for REI when the element also separates and R when it only bears load.
* Judgments ("tão afastadas quanto possível", "estritamente necessárias", "sensivelmente iguais", "nas condições deste
  regulamento") are `Bool` inputs.
* 241 n.º 8 speaks of "espaços cénicos" in general; it is read with n.ºs 4 to 7 as a rule on isolable ones (those with a
  "caixa de palco"). The "duas saídas" are a minimum.
* 246 has no n.º 2 in the text in force (the DB goes from 1 to 3).
* 252 n.º 1: sprinklers are required in every "subpalco", whatever its area; the text does not repeat "isoláveis" there.
* 255 n.º 2: 25 % more staff is rounded up to whole persons, since the reinforcement must be reached.
* 261 n.º 3: the 200 m are read as the distance from any point of the tunnel to the nearest access (station or stair).
* 262 n.º 4: "triagem ou [...] estacionamento de meios de transporte de mercadorias" may mean the sorting of goods, or only
  of goods vehicles. Only under the second can there be the goods-sorting areas inside the building that 265 n.º 5
  isolates (`triagem_de_mercadorias_so_na_leitura_restrita`). The 15 m of the façade are measured from those areas.
* 263 n.º 1 a): "compreendida entre 9 e 28 m" includes both ends (above 28 m another class applies).
* 264: only available under 18 n.º 5 (reasoned justification, smoke control, 4 m free of smoke). `regimeGeral` means that
  the article gives no area, so the general table of 18 n.º 2 applies. Alínea e) is read as dropping the 400 m² cap of d) and
  asking instead that the commercial areas be no more than 6 m below the exit level. The doubling of 18 n.º 6 for
  voluntary sprinklers is not encoded.
* 271 n.º 3: "uma abertura por cada 100 m2" is read with a started 100 m² counting as one ("pelo menos").
* 272 n.º 4: "da ordem de 400 ºC" is a `Bool` input.

## Findings
* 267 n.º 2 with 57 n.º 2 b) (`distancia_sem_limite_lojas`): depends on the reading. For points with
  access to distinct exits, 57 n.º 2 b) sets 30 m, «com exceção das utilizações-tipo ii, viii, x e
  xii, relativamente aos quais se deve atender ao disposto nas condições específicas do título
  viii». In that title, the chapter on use-type VIII (258 to 278) has only 267 n.º 2, which lifts
  the limit for railway stations.
  - literal: 57 takes the whole use-type VIII out of the 30 m, so shops, bus stations and air
    terminals have no maximum distance and 267 n.º 2 lifts nothing;
  - systematic: the 30 m apply, with the changes that title VIII makes. 267 n.º 2 then has an
    effect, and 293, for use-type X, which 57 excepts in the same words, also starts from the
    distance «definida na alínea b) do n.º 2 do artigo 57.º». No defect.

## Left out
Tables XLIII to XLVI (265) and XLVIII (290) are missing from the DB text ("ver documento original"): the class they require
is a parameter. General requirements of other titles referred to as "nas condições deste regulamento" are inputs.
-/

namespace Law.Acts.Portaria_1532_2008.P006

/-- `n` square metres, in dm². -/
abbrev m2 (n : Nat) : Nat := n * 100

/-- A fire-resistance class: load-bearing (R), integrity (E), insulation (I), self-closing (C), and the time in minutes. -/
structure Resistencia where
  r : Bool := false
  e : Bool := false
  i : Bool := false
  c : Bool := false
  min : Nat
  deriving DecidableEq, Repr

/-- `x` has at least the functions and the time of `y`. -/
def Resistencia.cobre (x y : Resistencia) : Bool :=
  (x.r || !y.r) && (x.e || !y.e) && (x.i || !y.i) && (x.c || !y.c) && decide (y.min ≤ x.min)

abbrev clE (t : Nat) : Resistencia := { e := true, min := t }
abbrev clEI (t : Nat) : Resistencia := { e := true, i := true, min := t }
abbrev clEIC (t : Nat) : Resistencia := { e := true, i := true, c := true, min := t }
abbrev clR (t : Nat) : Resistencia := { r := true, min := t }
abbrev clREI (t : Nat) : Resistencia := { r := true, e := true, i := true, min := t }

/-- A reaction-to-fire class for products other than floorings. `classe`: 0 = A1, 1 = A2, 2 = B, 3 = C, 4 = D, 5 = E, 6 = F.
`s` and `d` are the smoke and droplet indices (0 for A1, which has none). -/
structure Reacao where
  classe : Nat
  s : Nat := 0
  d : Nat := 0
  deriving DecidableEq, Repr

/-- `x` is at least as good as `y` in each component. -/
def Reacao.cobre (x y : Reacao) : Bool := decide (x.classe ≤ y.classe) && decide (x.s ≤ y.s) && decide (x.d ≤ y.d)

abbrev A1 : Reacao := ⟨0, 0, 0⟩
abbrev Bs1d0 : Reacao := ⟨2, 1, 0⟩
abbrev Cs2d0 : Reacao := ⟨3, 2, 0⟩
abbrev Ds1d1 : Reacao := ⟨4, 1, 1⟩

/-- Smallest whole `k` with `n ≤ k * base`: "por cada `base` ou fracção". -/
def porCada (base n : Nat) : Nat := (n + (base - 1)) / base

/-! ## 241, 242 — isolation of the stage and the proscenium curtain -/

/-- An opening between the stage box and the auditorium, other than the proscenium. -/
structure Abertura where
  largura : Nat
  altura : Nat

structure Porta where
  resistencia : Resistencia
  abreNoSentidoDaSaidaDoPalco : Bool
  /-- A key is needed to open it from the stage. -/
  exigeChaveDoPalco : Bool

/-- An exit at stage-floor level. -/
structure SaidaPalco where
  larguraUP : Nat
  /-- It gives access to evacuation paths. -/
  acessoCaminhosEvacuacao : Bool
  /-- Those paths include some stretch through the auditorium. -/
  percursoNaSala : Bool

structure EspacoCenico where
  isolavel : Bool
  /-- Direct communication with the dressing-room block. -/
  comunicaCamarins : Bool
  comunicaRiscoC : Bool
  compartimentoCortaFogo : Bool
  /-- Separation from the other use-type VI spaces, including the proscenium wall. -/
  separacao : Resistencia
  /-- The proscenium has a movable closing device that satisfies 242 (`cortinaConforme`). -/
  obturacaoConforme : Bool
  /-- Communications with other spaces are only those strictly needed (operation, evacuation, rescue access). -/
  comunicacoesEstritamenteNecessarias : Bool
  aberturasParaSala : List Abertura
  portas : List Porta
  saidas : List SaidaPalco
  saidasTaoAfastadasQuantoPossivel : Bool
  /-- The space is so small that only one exit is feasible. -/
  soUmaSaidaViavel : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 241 n.º 6 (vigor 1900-01-01). Besides the proscenium, at most two openings between
stage box and auditorium, each at most 1,00 m wide and 2,10 m high. -/
def aberturasConformes (l : List Abertura) : Bool :=
  decide (l.length ≤ 2) && l.all fun a => decide (a.largura ≤ 100) && decide (a.altura ≤ 210)

/-- Source: Portaria 1532/2008 [anexo] art. 241 n.º 7 (vigor 1900-01-01). Doors of those communications: EI 60, opening in
the direction of exit from the stage, without a key from the stage side. -/
def portaPalcoConforme (p : Porta) : Bool :=
  p.resistencia.cobre (clEI 60) && p.abreNoSentidoDaSaidaDoPalco && !p.exigeChaveDoPalco

/-- Source: Portaria 1532/2008 [anexo] art. 241 n.º 8 (vigor 1900-01-01). Two exits at stage level, as far apart as possible,
each at least 1 UP wide and leading to evacuation paths that do not cross the auditorium; one is enough only where the
size of the space makes a second unfeasible. -/
def saidasPalcoConformes (e : EspacoCenico) : Bool :=
  let boas := e.saidas.filter fun s => decide (1 ≤ s.larguraUP) && s.acessoCaminhosEvacuacao && !s.percursoNaSala
  if e.soUmaSaidaViavel then decide (1 ≤ boas.length)
  else decide (2 ≤ boas.length) && e.saidasTaoAfastadasQuantoPossivel

/-- Source: Portaria 1532/2008 [anexo] art. 241 n.ºs 1 to 8 (vigor 1900-01-01). Isolation of a stage. One that cannot be
isolated only has to have no direct communication with a risk C room (n.º 2). -/
def isolamentoCenicoConforme (e : EspacoCenico) : Bool :=
  if e.isolavel then
    !e.comunicaCamarins && !e.comunicaRiscoC && e.compartimentoCortaFogo && e.separacao.cobre (clEI 90) &&
    e.obturacaoConforme && e.comunicacoesEstritamenteNecessarias && aberturasConformes e.aberturasParaSala &&
    e.portas.all portaPalcoConforme && saidasPalcoConformes e
  else !e.comunicaRiscoC

structure Cortina where
  /-- Curtain of rigid, flexible or articulated elements sliding in rails, in the proscenium wall. -/
  cortinaEmCalhas : Bool
  resistencia : Resistencia
  /-- Pressure, in either direction, under which the resistance was shown (N/m²). -/
  pressaoEnsaio : Nat
  /-- Comes down by gravity after release by a mechanical or electrical command, safely. -/
  descePorGravidade : Bool
  /-- Speed of descent, mm/s. -/
  velocidade : Nat
  /-- According to EN 12101-1. -/
  conformeEN12101 : Bool
  estanqueAposDescida : Bool
  /-- Structural safety checked for the dynamic action of free fall, in every element loaded by it. -/
  quedaLivreVerificada : Bool
  comandoNoPisoDoPalco : Bool
  /-- Second, independent command outside the stage and out of the public's reach (preferably in the security post). -/
  comandoExteriorNaoPublico : Bool
  comandosSinalizados : Bool
  /-- Emergency release of a jammed curtain, worked from the security post. -/
  desencravamentoDoPosto : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 242 n.ºs 1 to 6 (vigor 2020-08-01). The proscenium closing device: at least E 60
under 100 N/m², descent by gravity at 0,06 to 0,15 m/s, tight once down, two independent signed commands and an emergency
release. -/
def cortinaConforme (c : Cortina) : Bool :=
  c.cortinaEmCalhas && c.resistencia.cobre (clE 60) && decide (100 ≤ c.pressaoEnsaio) && c.descePorGravidade &&
  decide (60 ≤ c.velocidade ∧ c.velocidade ≤ 150) && c.conformeEN12101 && c.estanqueAposDescida && c.quedaLivreVerificada &&
  c.comandoNoPisoDoPalco && c.comandoExteriorNaoPublico && c.comandosSinalizados && c.desencravamentoDoPosto

/-- Source: Portaria 1532/2008 [anexo] art. 242 n.º 7 (vigor 2020-08-01). The device may be open only during shows or
rehearsals. -/
def posicaoCortinaAdmitida (aberta exibicaoOuEnsaio : Bool) : Bool := !aberta || exibicaoOuEnsaio

/-! ## 255, 246 — security team, flames, and materials on stages that cannot be isolated -/

/-- Source: Portaria 1532/2008 [anexo] art. 255 n.º 1 (vigor 1900-01-01). In spaces of the 3rd and 4th risk categories the
security delegate, who coordinates the team, must be present while open to the public. -/
def delegadoDevePermanecer (categoria : Nat) (abertoAoPublico : Bool) : Bool :=
  (categoria == 3 || categoria == 4) && abertoAoPublico

/-- Source: Portaria 1532/2008 [anexo] art. 255 n.º 2 (vigor 1900-01-01). Size of a security team of `n` after the 25 %
reinforcement due in the situations of 246 n.º 6, rounded up to whole persons. -/
def equipaReforcada (n : Nat) : Nat := porCada 100 (125 * n)

/-- Source: Portaria 1532/2008 [anexo] art. 255 n.º 3 (vigor 1900-01-01). A show with any kind of flame production needs the
prior authorization of the competent entity. -/
def espectaculoComChamasAdmitido (producaoDeChamas autorizacaoPrevia : Bool) : Bool := !producaoDeChamas || autorizacaoPrevia

/-- Source: Portaria 1532/2008 [anexo] art. 255 n.º 4 (vigor 1900-01-01). Open-flame candles in places of worship: when no one is
there, only in a suitable structure of class A1 with edge protection that stops dripping outside it even if a candle
falls. -/
def velasAdmitidas (pessoasPresentes estruturaApropriada : Bool) (materialEstrutura : Reacao) (proteccaoPeriferica : Bool) : Bool :=
  pessoasPresentes || (estruturaApropriada && materialEstrutura.cobre A1 && proteccaoPeriferica)

/-- A stage that cannot be isolated, with the facts that 246 tests. -/
structure CenaNaoIsolavel where
  /-- Fixed or movable panels delimiting the stage or changing the use of the room. -/
  paineis : Reacao
  suportesDosCenarios : Reacao
  /-- Class of stage drapes and curtains under EN 13773. -/
  classePanosEN13773 : Nat
  cenarios : Reacao
  emTendaOuInsuflavel : Bool
  pessoasNaSala : Nat
  /-- Width of the exits of the room and of the access ways to them, in UP. -/
  larguraSaidasUP : Nat
  perfeitamenteDefinido : Bool
  /-- Width of the gap between the stage and the public areas (cm). -/
  afastamentoDoPublico : Nat
  producaoDeChamas : Bool
  equipaNormal : Nat
  equipaPresente : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 246 n.º 6 (vigor 2020-08-01). The cumulative conditions under which sets of class
D-s1,d1 are allowed: not in a tent or inflatable; exits at 1 UP per 75 persons or fraction; a well-defined stage at least
2 m from the public; no flames; security team reinforced under 255 n.º 2. -/
def condicoesCenarioD (c : CenaNaoIsolavel) : Bool :=
  !c.emTendaOuInsuflavel && decide (porCada 75 c.pessoasNaSala ≤ c.larguraSaidasUP) && c.perfeitamenteDefinido &&
  decide (200 ≤ c.afastamentoDoPublico) && !c.producaoDeChamas && decide (equipaReforcada c.equipaNormal ≤ c.equipaPresente)

/-- Source: Portaria 1532/2008 [anexo] art. 246 n.ºs 5, 6 (vigor 2020-08-01). Sets: at least B-s1,d0, or at least D-s1,d1 when
all the conditions of n.º 6 hold. -/
def cenarioAdmitido (c : CenaNaoIsolavel) : Bool :=
  c.cenarios.cobre Bs1d0 || (c.cenarios.cobre Ds1d1 && condicoesCenarioD c)

/-- Source: Portaria 1532/2008 [anexo] art. 246 n.ºs 1, 3, 4, 5, 6 (vigor 2020-08-01). Reaction to fire on a stage that cannot
be isolated: panels C-s2,d0; set supports D-s1,d1; drapes of class 1 (EN 13773); sets as in `cenarioAdmitido`. -/
def reaccaoCenaConforme (c : CenaNaoIsolavel) : Bool :=
  c.paineis.cobre Cs2d0 && c.suportesDosCenarios.cobre Ds1d1 && c.classePanosEN13773 == 1 && cenarioAdmitido c

/-- With any flame in the show the relaxed class is lost, whatever the other precautions: the sets must be B-s1,d0, even when
the show has the authorization of 255 n.º 3. -/
theorem chamas_exigem_cenario_B (c : CenaNaoIsolavel) (h : c.producaoDeChamas = true) :
    cenarioAdmitido c = c.cenarios.cobre Bs1d0 := by
  simp [cenarioAdmitido, condicoesCenarioD, h]

/-- The reinforcement always adds someone to a non-empty team: exactly one person up to four, two from five. -/
theorem reforco_da_equipa (n : Nat) (h : 1 ≤ n) :
    n + 1 ≤ equipaReforcada n ∧ (equipaReforcada n = n + 1 ↔ n ≤ 4) := by
  unfold equipaReforcada porCada; omega

/-! ## 249 — technical and scenic equipment, exhibition stands -/

/-- An evacuation path with the equipment in place: width in UP, height in cm, against the required minimum. -/
structure Caminho where
  larguraUP : Nat
  larguraMinUP : Nat
  altura : Nat
  alturaMin : Nat

structure Disposicao where
  caminhos : List Caminho
  numeroMinimoCaminhos : Nat
  facilmenteDerrubavel : Bool
  ameacaElementosEstruturais : Bool
  /-- Load in use and load at which the equipment was tested, in the same unit. -/
  cargaServico : Nat
  cargaEnsaio : Nat
  /-- Hinders the sight of signs and emergency lighting, or access to safety commands and fire-fighting means. -/
  obstaculo : Bool
  /-- There are elements hung over areas occupied by the public. -/
  suspensoSobrePublico : Bool
  /-- They are held by two systems of different design, to prevent a fall. -/
  doisSistemasDiferentes : Bool
  /-- The hung elements move. -/
  movimento : Bool
  /-- That movement compromises evacuation of the room or access to the means of intervention. -/
  movimentoCompromete : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 249 (vigor 1900-01-01). Layout of equipment and stands: paths keep their required
number, widths and heights (a); stable, harmless to the structure and tested with a 20 % overload (b); no obstruction (c);
two different suspension systems over the public (d); movement of hung elements harmless (e). -/
def disposicaoConforme (x : Disposicao) : Bool :=
  x.caminhos.all (fun c => decide (c.larguraMinUP ≤ c.larguraUP) && decide (c.alturaMin ≤ c.altura)) &&
  decide (x.numeroMinimoCaminhos ≤ x.caminhos.length) &&
  !x.facilmenteDerrubavel && !x.ameacaElementosEstruturais && decide (120 * x.cargaServico ≤ 100 * x.cargaEnsaio) &&
  !x.obstaculo && (!x.suspensoSobrePublico || (x.doisSistemasDiferentes && (!x.movimento || !x.movimentoCompromete)))

/-! ## 250, 252, 253 — smoke control and water systems on stages -/

structure DesenfumagemPalco where
  /-- Useful areas of the smoke vents (dm²). -/
  exutores : List Nat
  areasSensivelmenteIguais : Bool
  comandoManualNoPisoDoPalco : Bool
  comandoManualNoPosto : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 250 n.ºs 1, 2 (vigor 1900-01-01). Passive smoke control of an isolable stage: at
least two vents of about equal useful area, in total at least 5 % of the stage area, worked by hand both from the stage
floor and from the security post. Nothing is required here of a stage that cannot be isolated. -/
def desenfumagemPalcoConforme (isolavel : Bool) (areaPalco : Nat) (d : DesenfumagemPalco) : Bool :=
  !isolavel || (decide (2 ≤ d.exutores.length) && d.areasSensivelmenteIguais &&
    decide (5 * areaPalco ≤ 100 * d.exutores.sum) && d.comandoManualNoPisoDoPalco && d.comandoManualNoPosto)

inductive ZonaPalco
  | caixaDePalco (isolavel : Bool) (area : Nat)
  | subpalco

inductive SistemaAgua
  /-- Normal wet-pipe sprinklers. -/
  | sprinklers
  /-- Deluge system. -/
  | diluvio
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 252 n.ºs 1, 2 (vigor 1900-01-01). Automatic water system required: sprinklers in
isolable stage boxes of up to 50 m² and in every understage whatever its area; deluge in isolable stage boxes above 50 m². -/
def sistemaExigido : ZonaPalco → Option SistemaAgua
  | .subpalco => some .sprinklers
  | .caixaDePalco false _ => none
  | .caixaDePalco true a => if a ≤ m2 50 then some .sprinklers else some .diluvio

inductive LocalValvula
  | caixaDePalcoJuntoASaida | postoDeSeguranca | outro
  deriving DecidableEq

/-- A manual control valve. `percurso`: distance to walk from the control station of the system (cm). -/
structure Valvula where
  lugar : LocalValvula
  sinalizada : Bool
  percurso : Nat

structure ComandoDiluvio where
  valvulas : List Valvula
  /-- The control station is on the stage floor or on a floor next to it. -/
  postoNoPisoDoPalcoOuAdjacente : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 252 n.ºs 3, 4 (vigor 1900-01-01). Manual command of the deluge system: at least two
valves, all signed, one in the stage box near an exit and one in the security post, none more than 20 m of walking from the
control station, which is on the stage floor or an adjacent one. -/
def comandoManualConforme (c : ComandoDiluvio) : Bool :=
  decide (2 ≤ c.valvulas.length) && c.valvulas.any (·.lugar == .caixaDePalcoJuntoASaida) &&
  c.valvulas.any (·.lugar == .postoDeSeguranca) && c.valvulas.all (fun v => v.sinalizada && decide (v.percurso ≤ 2000)) &&
  c.postoNoPisoDoPalcoOuAdjacente

/-- Source: Portaria 1532/2008 [anexo] art. 252 n.ºs 3, 5 (vigor 1900-01-01). Commands of the deluge system: the manual one is
always due; an automatic one is optional and, if present, works by suitable fire detectors with every precaution against
untimely discharge. -/
def comandosDiluvioConformes (c : ComandoDiluvio) (comandoAutomatico detectoresAdequados precaucoesIntempestivos : Bool) : Bool :=
  comandoManualConforme c && (!comandoAutomatico || (detectoresAdequados && precaucoesIntempestivos))

/-- Source: Portaria 1532/2008 [anexo] art. 253 n.º 1 (vigor 1900-01-01). A water curtain at the proscenium is required for
isolable stage boxes above 50 m². -/
def cortinaDeAguaExigida : ZonaPalco → Bool
  | .caixaDePalco true a => decide (m2 50 < a)
  | _ => false

/-- Source: Portaria 1532/2008 [anexo] art. 253 n.ºs 1, 2 (vigor 1900-01-01). The proscenium of a stage zone complies when no
water curtain is required, or there is one that wets the closing device of 242 from the stage side and has the manual command
of 252 n.ºs 3 and 4. -/
def cortinaDeAguaConforme (z : ZonaPalco) (existe irrigaDoLadoDoPalco : Bool) (comando : ComandoDiluvio) : Bool :=
  !cortinaDeAguaExigida z || (existe && irrigaDoLadoDoPalco && comandoManualConforme comando)

/-- The two articles agree on their scope: the water curtain is due exactly where the deluge system is. -/
theorem cortina_iff_diluvio (z : ZonaPalco) : cortinaDeAguaExigida z = true ↔ sistemaExigido z = some .diluvio := by
  cases z with
  | subpalco => simp [cortinaDeAguaExigida, sistemaExigido]
  | caixaDePalco i a =>
    cases i
    · simp [cortinaDeAguaExigida, sistemaExigido]
    · by_cases h : a ≤ m2 50
      · simp [cortinaDeAguaExigida, sistemaExigido, h]
      · simp [cortinaDeAguaExigida, sistemaExigido, h]; simp at h; exact h

/-! ## 258 — specific risk rooms of use-type VIII -/

inductive Gare
  | superficie | subterranea | mista
  deriving DecidableEq, Repr

inductive EspacoVIII
  /-- Boarding, alighting or parking of heavy passenger road vehicles. -/
  | veiculosPesadosPassageiros (cobertoEFechado : Bool)
  /-- Sorting or manual storage of luggage in a station or terminal. -/
  | bagagemManual (area : Nat)
  /-- Automated luggage storage in a station or terminal. -/
  | bagagemAutomatizada (area : Nat)
  /-- Sorting and storage of goods in a station or terminal. -/
  | triagemDepositoMercadorias
  /-- Parking, in a station or terminal, of means of transport carrying goods. -/
  | estacionamentoComMercadorias
  /-- Boarding platform of a railway station. -/
  | plataformaFerroviaria (coberta : Bool) (gare : Gare) (locomotivasDiesel : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 1532/2008 [anexo] art. 258 n.º 1 (vigor 2020-08-01). Spaces of use-type VIII that are specific risk rooms,
in addition to those of the general classification (DL 220/2008, 10). -/
def localDeRiscoEspecifico : EspacoVIII → Bool
  | .veiculosPesadosPassageiros fechado => fechado
  | .bagagemManual a => decide (m2 150 < a)
  | .bagagemAutomatizada _ => true
  | .triagemDepositoMercadorias | .estacionamentoComMercadorias => true
  | .plataformaFerroviaria coberta g diesel => coberta && (g == .subterranea || g == .mista) && diesel
  | .outro => false

/-- Source: Portaria 1532/2008 [anexo] art. 258 n.º 2 (vigor 2020-08-01). Hangars for parking or maintaining aircraft belong to
use-type XII; passengers may board there only if the public does not exceed 50 persons. Gives the use-type and whether
boarding is allowed. -/
def hangar (publico : Nat) : Nat × Bool := (12, decide (publico ≤ 50))

/-- Source: Portaria 1532/2008 [anexo] art. 258 n.º 3 (vigor 2020-08-01). Inside a road passenger station no heavy goods vehicle
may be parked. -/
def estacionamentoAdmitidoEmGareRodoviaria (noInterior pesadoDeMercadorias : Bool) : Bool := !(noInterior && pesadoDeMercadorias)

/-! ## 261 — access for rescue services -/

structure EscadaEnclausurada where
  larguraUP : Nat
  corrimao : Bool
  /-- Fire-break lobby on every landing giving access to a floor, with the intervention and communication means due. -/
  camaraEmTodosOsPatamares : Bool
  /-- Meets the provisions of the regulation on such stairs. -/
  disposicoesGerais : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 261 n.º 1 a) b) (vigor 2020-08-01). Features of an enclosed stair: at least 2 UP wide
with a handrail, and a fire-break lobby on every landing. -/
def escadaConforme (e : EscadaEnclausurada) : Bool :=
  decide (2 ≤ e.larguraUP) && e.corrimao && e.camaraEmTodosOsPatamares && e.disposicoesGerais

/-- Source: Portaria 1532/2008 [anexo] art. 261 n.º 1 (vigor 2020-08-01). Underground stations, and the underground floors of mixed
ones, need one or more such stairs, which together link the reference level with all the levels. -/
def acessoSocorroConforme (g : Gare) (escadas : List EscadaEnclausurada) (ligamReferenciaETodosOsNiveis : Bool) : Bool :=
  g == .superficie || (decide (1 ≤ escadas.length) && escadas.all escadaConforme && ligamReferenciaETodosOsNiveis)

/-- Source: Portaria 1532/2008 [anexo] art. 261 n.º 2 (vigor 2020-08-01). An access tunnel has a pedestrian platform beside the
track, at least 0,8 m wide, that leads to the boarding platform. -/
def plataformaPedonalConforme (existeTunel : Bool) (largura : Nat) (daAcessoAPlataforma : Bool) : Bool :=
  !existeTunel || (decide (80 ≤ largura) && daAcessoAPlataforma)

/-- Every point of a tunnel of length `l` is within 200 m of an access. Lengths in cm from one end; points are counted in
half centimetres, so that the middle of the tunnel is one of them. -/
def coberto (l : Nat) (acessos : List Nat) : Prop :=
  ∀ x, x ≤ 2 * l → ∃ a ∈ acessos, x ≤ 2 * a + 40000 ∧ 2 * a ≤ x + 40000

/-- Source: Portaria 1532/2008 [anexo] art. 261 n.º 3 (vigor 2020-08-01). In a tunnel longer than 400 m: one or more stairs with
the features of n.º 1, linking an outside road open to the fire brigade with refuge areas connected to the pedestrian
platforms, placed so that firefighters walk no more than 200 m on those platforms. `gares`: positions of the stations along
the tunnel, which are accesses too. `escadas`: position and features of each stair. -/
def acessoTunelConforme (l : Nat) (gares : List Nat) (escadas : List (Nat × EscadaEnclausurada))
    (ligamViaExteriorEResguardo : Bool) : Prop :=
  40000 < l → 1 ≤ escadas.length ∧ (∀ e ∈ escadas, escadaConforme e.2 = true) ∧ ligamViaExteriorEResguardo = true ∧
    coberto l (gares ++ escadas.map (·.1))

/-- The 400 m threshold fits the 200 m limit for a tunnel between two stations: without stairs, every point is within
200 m of a station exactly up to 400 m. -/
theorem tunel_entre_duas_gares (l : Nat) : coberto l [0, l] ↔ l ≤ 40000 := by
  constructor
  · intro h
    obtain ⟨a, ha, h1, h2⟩ := h l (by omega)
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ha
    rcases ha with rfl | rfl <;> omega
  · intro hl x hx
    by_cases h : x ≤ 40000
    · exact ⟨0, by simp, by omega, by omega⟩
    · exact ⟨l, by simp, by omega, by omega⟩

/-- If only one end can be reached, coverage already fails above 200 m, but between 200 and 400 m no stair is required. -/
theorem tunel_com_um_so_acesso (l : Nat) : coberto l [0] ↔ l ≤ 20000 := by
  constructor
  · intro h
    obtain ⟨a, ha, h1, h2⟩ := h (2 * l) (by omega)
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ha
    subst ha; omega
  · intro hl x hx
    exact ⟨0, by simp, by omega, by omega⟩

/-! ## 262 — spread of fire from outside -/

/-- Source: Portaria 1532/2008 [anexo] art. 262 n.ºs 1, 2 (vigor 1900-01-01). Façade of an air terminal at `distancia` from an
aircraft apron: below 30 m the building elements are at least E 60 (or RE 60); glazed openings may be E 30 if protected by a
water curtain. Without prejudice to stricter rules. -/
def fachadaAerogareConforme (distancia : Nat) (res : Resistencia) (vaoEnvidracado cortinaDeAgua : Bool) : Bool :=
  decide (3000 ≤ distancia) || res.cobre (clE 60) || (vaoEnvidracado && cortinaDeAgua && res.cobre (clE 30))

/-- Source: Portaria 1532/2008 [anexo] art. 262 n.º 3 (vigor 1900-01-01). Drainage slope (per mille, away from the neighbouring
buildings) that must be exceeded at `distancia` from the building: 1 % up to 15 m, 0,5 % beyond. -/
def decliveASuperar (distancia : Nat) : Nat := if distancia ≤ 1500 then 10 else 5

/-- Source: Portaria 1532/2008 [anexo] art. 262 n.º 3 (vigor 1900-01-01). Aircraft refuelling places: outdoors, more than 15 m from
any building open to the public, on paving whose slope away from the buildings exceeds `decliveASuperar` everywhere.
`declive` gives the slope, per mille, at each distance from the building. -/
def trasfegaConforme (noExterior : Bool) (distanciaEdificioPublico : Nat) (declive : Nat → Nat) : Prop :=
  noExterior = true ∧ 1500 < distanciaEdificioPublico ∧
    ∀ d, d ≤ distanciaEdificioPublico → decliveASuperar d < declive d

/-- How far "triagem" reaches in 262 n.º 4. -/
inductive LeituraTriagem
  /-- Sorting in general, so also of goods. -/
  | ampla
  /-- Only sorting of "meios de transporte de mercadorias". -/
  | soVeiculos
  deriving DecidableEq

/-- Uses of a space in a station or terminal, as 262 n.º 4 and 265 n.º 5 distinguish them. -/
inductive UsoMercadorias
  | triagemDeMercadorias | depositoDeMercadorias | triagemDeVeiculos | estacionamentoDeVeiculos
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 262 n.º 4 (vigor 1900-01-01). Spaces "destinados à triagem ou ao estacionamento de
meios de transporte de mercadorias" are allowed only outside stations and terminals. Whether the use is allowed inside. -/
def admitidoNoInterior (l : LeituraTriagem) : UsoMercadorias → Bool
  | .triagemDeVeiculos | .estacionamentoDeVeiculos => false
  | .triagemDeMercadorias => l == .soVeiculos
  | .depositoDeMercadorias => true

/-- Source: Portaria 1532/2008 [anexo] art. 262 n.º 4 (vigor 1900-01-01). Station façades less than 15 m from those outside spaces:
at least E 60 or RE 60. -/
def fachadaJuntoATriagemConforme (distancia : Nat) (res : Resistencia) : Bool :=
  decide (1500 ≤ distancia) || res.cobre (clE 60)

/-! ## 263 — structure of underground stations -/

inductive ElementoEstrutural
  /-- Transition slab. `alturaEdificio`: height (cm) of the building above it, if there is one. -/
  | lajeDeTransicao (alturaEdificio : Option Nat)
  /-- Intermediate slab carrying the tracks. -/
  | lajeIntermediaComVias
  /-- The structure corresponding to that slab. -/
  | estruturaDaLajeIntermedia
  /-- Any other element; `compartimenta`: it also separates. -/
  | outro (compartimenta : Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 263 n.ºs 1, 2 (vigor 1900-01-01). Minimum fire resistance of a structural element in
an underground space (an underground station, or the underground spaces of a mixed one): REI or R 120; transition slab under a
building REI 180 for a height of 9 to 28 m and REI 240 above 28 m; in stations with more than one level, REI 180 for the
intermediate slab with tracks and R 180 for its structure. `none` outside underground spaces. -/
def resistenciaEstrutural (g : Gare) (espacoSubterraneo : Bool) (niveis : Nat) (x : ElementoEstrutural) : Option Resistencia :=
  if g == .subterranea || (g == .mista && espacoSubterraneo) then
    some <| match x with
      | .lajeDeTransicao none => clREI 120
      | .lajeDeTransicao (some h) => if 2800 < h then clREI 240 else if 900 ≤ h then clREI 180 else clREI 120
      | .lajeIntermediaComVias => if 1 < niveis then clREI 180 else clREI 120
      | .estruturaDaLajeIntermedia => if 1 < niveis then clR 180 else clR 120
      | .outro true => clREI 120
      | .outro false => clR 120
  else none

/-- A slab that satisfies the rule for a building satisfies it for any lower one. -/
theorem laje_monotona (n h h' : Nat) (hh : h ≤ h') (x a b : Resistencia)
    (ha : resistenciaEstrutural .subterranea true n (.lajeDeTransicao (some h)) = some a)
    (hb : resistenciaEstrutural .subterranea true n (.lajeDeTransicao (some h')) = some b)
    (hx : x.cobre b = true) : x.cobre a = true := by
  simp [resistenciaEstrutural] at ha hb
  subst ha hb
  revert hx
  simp only [Resistencia.cobre]
  repeat' split
  all_goals simp
  all_goals intros
  all_goals simp_all
  all_goals omega

/-! ## 264 — maximum fire compartments of use-type VIII -/

inductive Limite
  /-- At most this area (dm²). -/
  | ate (area : Nat)
  | semLimite
  /-- 264 gives no area: the general table of 18 n.º 2 applies. -/
  | regimeGeral
  deriving DecidableEq, Repr

/-- Public circulation corridors of 264 b). -/
structure Corredores where
  larguraUP : Nat
  desobstruidos : Bool
  /-- Largest of the areas they delimit (dm²). -/
  maiorAreaDelimitada : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 264 b) (vigor 2020-08-01). Corridors at least 10 UP wide, wholly clear, delimiting areas
of up to 3 200 m². -/
def corredoresConformes : Option Corredores → Bool
  | none => false
  | some c => decide (10 ≤ c.larguraUP) && c.desobstruidos && decide (c.maiorAreaDelimitada ≤ m2 3200)

inductive EspacoAmplo
  /-- Large space open to the public, with its number of floors; `lojaOuEstabelecimentoUnico`: a single shop or a single
  commercial establishment. -/
  | comercial (pisos : Nat) (lojaOuEstabelecimentoUnico : Bool) (corredores : Option Corredores)
  /-- Boarding platform for land transport. -/
  | plataformaTransporteTerrestre
  /-- Large, covered, closed space in a station. `areaComercial`: total of the commercial, restaurant and bar areas it contains;
  `abaixoDaSaida`: how far (cm) the lowest of them is below the exit level (0 if none is). -/
  | emGare (contemSalaDeEsperaOuEmbarque : Bool) (areaComercial abaixoDaSaida : Nat) (corredores : Option Corredores)

/-- Source: Portaria 1532/2008 [anexo] art. 264 a) to e) (vigor 2020-08-01). Maximum area of a fire compartment of use-type VIII, when
the extension of 18 n.º 5 a) is available (`ampliacao`: reasoned justification, smoke control, at least 4 m free of smoke). -/
def areaMaximaCompartimento (ampliacao : Bool) : EspacoAmplo → Limite
  | .comercial pisos unico cor =>
    if ampliacao && pisos == 1 && unico then (if corredoresConformes cor then .ate (m2 16000) else .ate (m2 8000))
    else .regimeGeral
  | .plataformaTransporteTerrestre => if ampliacao then .semLimite else .regimeGeral
  | .emGare espera com prof cor =>
    if ampliacao && !espera then
      if corredoresConformes cor && decide (prof ≤ 600) then .ate (m2 16000)
      else if com ≤ m2 400 then .ate (m2 3200) else .regimeGeral
    else .regimeGeral

/-- In a station hall without the corridors of b), passing 400 m² of shops loses the special limit altogether. With them, and no shop more
than 6 m below the exit level, the limit is 16 000 m² however large the shops are. -/
theorem lojas_em_gare (com prof : Nat) (c : Corredores) (hc : corredoresConformes (some c) = true) (hp : prof ≤ 600) :
    (areaMaximaCompartimento true (.emGare false com prof none) = .regimeGeral ↔ m2 400 < com) ∧
    areaMaximaCompartimento true (.emGare false com prof (some c)) = .ate (m2 16000) := by
  constructor
  · by_cases h : com ≤ m2 400
    · simp [areaMaximaCompartimento, corredoresConformes, h]
    · simp [areaMaximaCompartimento, corredoresConformes, h]; simp at h; exact h
  · simp [areaMaximaCompartimento, hc, hp]

/-! ## 265 — isolation in stations

Tables XLIII to XLVI are not in the DB text; the class each requires is the parameter `quadro`. -/

/-- Source: Portaria 1532/2008 [anexo] art. 265 n.ºs 1, 2 (vigor 2020-08-01). Covered, closed spaces where heavy passenger road
vehicles load, unload or park: isolated from the rest of the building with the class of table XLIII, and openings to risk B
rooms protected by fire-break lobbies. -/
def isolamentoVeiculosConforme (quadroXLIII res : Resistencia) (comunicaRiscoB camaraCortaFogo : Bool) : Bool :=
  res.cobre quadroXLIII && (!comunicaRiscoB || camaraCortaFogo)

/-- Source: Portaria 1532/2008 [anexo] art. 265 n.º 4 (vigor 2020-08-01). Doors of the commercial spaces of n.º 3 onto circulations
shared with platforms or boarding rooms: EI 45 underground, E 30 elsewhere. -/
def portaEspacoComercial (g : Gare) (pisoSubterraneo : Bool) : Resistencia :=
  if g == .subterranea || (g == .mista && pisoSubterraneo) then clEI 45 else clE 30

/-- Source: Portaria 1532/2008 [anexo] art. 265 n.ºs 3, 4 (vigor 2020-08-01). Commercial spaces in stations, of the 2nd risk category or
above: no direct communication with platforms or boarding rooms, envelope of the class of table XLIV, and doors to shared
circulations as in n.º 4. -/
def espacoComercialConforme (categoria : Nat) (quadroXLIV envolvente : Resistencia) (comunicaPlataformaOuEmbarque : Bool)
    (g : Gare) (pisoSubterraneo : Bool) (portasParaCirculacaoComum : List Resistencia) : Bool :=
  decide (categoria < 2) || (!comunicaPlataformaOuEmbarque && envolvente.cobre quadroXLIV &&
    portasParaCirculacaoComum.all (·.cobre (portaEspacoComercial g pisoSubterraneo)))

/-- Source: Portaria 1532/2008 [anexo] art. 265 n.º 5 (vigor 2020-08-01). Spaces for sorting and storing goods in stations or
terminals: no direct communication with risk B rooms, and isolated from the rest of the building with the class of table XLV. -/
def triagemMercadoriasConforme (quadroXLV res : Resistencia) (comunicaRiscoB : Bool) : Bool :=
  !comunicaRiscoB && res.cobre quadroXLV

/-- Source: Portaria 1532/2008 [anexo] art. 265 n.º 6 (vigor 2020-08-01). Openings crossed by belts or other luggage conveyors, in
luggage sorting or storage spaces above 150 m², must be protected, for example by sprinklers or by screens wetted by a water
curtain. -/
def vaoDeBagagemConforme (area : Nat) (atravessadoPorTransportador protegido : Bool) : Bool :=
  decide (area ≤ m2 150) || !atravessadoPorTransportador || protegido

/-- Source: Portaria 1532/2008 [anexo] art. 265 n.º 7 (vigor 2020-08-01). A hangar where passengers may board (258 n.º 2) is isolated
from the waiting rooms with the class of table XLVI. -/
def hangarIsolado (publico : Nat) (embarque : Bool) (quadroXLVI res : Resistencia) : Bool :=
  !embarque || ((hangar publico).2 && res.cobre quadroXLVI)

/-- Source: Portaria 1532/2008 [anexo] art. 265 n.º 8 (vigor 2020-08-01). Envelope of aircraft boarding bridges: E 30 or better. -/
def mangaConforme (envolvente : Resistencia) : Bool := envolvente.cobre (clE 30)

/-- Source: Portaria 1532/2008 [anexo] art. 265 n.º 9 (vigor 2020-08-01). Stairs, escalators or moving walks that cross underground
levels without serving them directly: enclosure of at least EI 120 or REI 120 along the crossing. -/
def atravessamentoConforme (nivelSubterraneo serveDirectamente : Bool) (envolvente : Resistencia) : Bool :=
  !nivelSubterraneo || serveDirectamente || envolvente.cobre (clEI 120)

/-- If 262 n.º 4 bars all sorting from the interior, 265 n.º 5 can only isolate storage of goods; sorting of goods inside the
building, which it also mentions, is possible only if 262 n.º 4 is confined to goods vehicles. -/
theorem triagem_de_mercadorias_so_na_leitura_restrita (l : LeituraTriagem) :
    admitidoNoInterior l .triagemDeMercadorias = true ↔ l = .soVeiculos := by
  cases l <;> decide

/-- Automated luggage storage is a specific risk room at any size, but below 150 m² its conveyor openings need no protection
under 265 n.º 6. For sorting and manual storage the two thresholds coincide. -/
theorem bagagem_limiares (a : Nat) :
    localDeRiscoEspecifico (.bagagemAutomatizada a) = true ∧
    (vaoDeBagagemConforme a true false = true ↔ localDeRiscoEspecifico (.bagagemManual a) = false) := by
  simp [localDeRiscoEspecifico, vaoDeBagagemConforme]

/-! ## 267 — evacuation of shops and stations -/

/-- Source: Portaria 1532/2008 [anexo] art. 267 n.º 1 (vigor 1900-01-01). In large retail premises, the exits of a shop of more than
700 persons are sized so that at least two thirds of them leave directly to the outside or to protected routes that reach it.
`directo`: number of persons so evacuated. -/
def saidasLojaConformes (grandeSuperficie : Bool) (efectivo directo : Nat) : Bool :=
  !grandeSuperficie || decide (efectivo ≤ 700) || decide (2 * efectivo ≤ 3 * directo)

inductive TipoVIII
  | comercial | gareRodoviaria | gareFerroviaria | gareMaritimaOuFluvial | aerogare
  deriving DecidableEq

inductive LeituraDistancia
  /-- As Article 57 n.º 2 b) is written: its 30 m do not apply to use-type VIII at all. -/
  | literal
  /-- 267 n.º 2 a contrario: only railway stations escape the 30 m. -/
  | aContrario
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 267 n.º 2 (vigor 1900-01-01). Basic maximum distance (cm) to the nearest exit, for points with
access to distinct exits, in use-type VIII: none in railway stations. For the others it depends on how the exclusion of
use-type VIII in Article 57 n.º 2 b) is read. The increases of Article 57 n.ºs 3 and 4 are not included. -/
def distanciaMaximaSaidasDistintas (l : LeituraDistancia) (t : TipoVIII) : Option Nat :=
  if t == .gareFerroviaria then none else
    match l with
    | .literal => none
    | .aContrario => some 3000

/-- Finding that depends on the reading of 57 n.º 2 b). Literal: no space of use-type VIII has a
maximum distance, so 267 n.º 2 exempts railway stations from nothing. Systematic: the 30 m apply to
every kind of space but railway stations, and there is no defect. -/
theorem distancia_sem_limite_lojas (t : TipoVIII) :
    distanciaMaximaSaidasDistintas .literal t = none ∧
    (distanciaMaximaSaidasDistintas .aContrario t ≠ distanciaMaximaSaidasDistintas .literal t ↔ t ≠ .gareFerroviaria) := by
  cases t <;> decide

/-- Source: Portaria 1532/2008 [anexo] art. 267 n.ºs 3, 4, 5 (vigor 1900-01-01). Air terminals: exits placed so that jet or propeller blast
does not reach the persons leaving; bridge doors to the terminal can open towards it; where the bridge is also an evacuation exit
of a boarding room, the doors to that room can open towards the bridge. -/
def saidasAerogareConformes (afectadasPorReactoresOuHelices temMangas portaAbreParaAerogare mangaServeDeSaida
    portaDaSalaAbreParaManga : Bool) : Bool :=
  !afectadasPorReactoresOuHelices &&
  (!temMangas || (portaAbreParaAerogare && (!mangaServeDeSaida || portaDaSalaAbreParaManga)))

/-! ## 271, 272 — smoke control in underground stations and their tunnels -/

/-- Ways of controlling smoke that 271 describes. -/
inductive MetodoFumo
  /-- Air blown into the access stairs, natural outlet through openings in the roof slab (useful areas in dm²), with the air speed
  (mm/s) and pressure (Pa) reached. -/
  | insuflacaoEAberturas (aberturas : List Nat) (velocidade pressao : Nat)
  /-- Natural inlet through the vertical evacuation routes and mechanical extraction at the roof slab. `renovacao`: station volumes
  per hour. -/
  | entradaNaturalEExtraccao (viasAtingemExterior : Bool) (renovacao : Nat)
  /-- Exclusively mechanical, keeping the level on fire at lower pressure than the others and the evacuation routes; a design study
  with all its elements is in the safety study. -/
  | mecanico (nivelSinistradoEmDepressao estudoApresentado : Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 271 n.º 4 (vigor 1900-01-01). Air blown into the access stairs: at most 1 m/s and 50 Pa. -/
def insuflacaoConforme (velocidade pressao : Nat) : Bool := decide (velocidade ≤ 1000) && decide (pressao ≤ 50)

/-- Source: Portaria 1532/2008 [anexo] art. 271 n.º 3 (vigor 1900-01-01). Roof openings: at least one per 100 m² of useful station area
(evacuation routes excluded), and total useful area at least 1/50 of it. -/
def aberturasFumoConformes (areaUtil : Nat) (aberturas : List Nat) : Bool :=
  decide (porCada (m2 100) areaUtil ≤ aberturas.length) && decide (areaUtil ≤ 50 * aberturas.sum)

/-- Source: Portaria 1532/2008 [anexo] art. 271 n.ºs 2, 3, 4, 6, 7, 8 (vigor 1900-01-01). Whether the method is one the article provides for, given
the number of underground floors: with one floor, natural outlet or mechanical extraction at 15 volumes per hour; with several,
only mechanical control, always with a design study. -/
def metodoPrevisto (pisos areaUtil : Nat) : MetodoFumo → Bool
  | .insuflacaoEAberturas ab v p => pisos == 1 && aberturasFumoConformes areaUtil ab && insuflacaoConforme v p
  | .entradaNaturalEExtraccao ext ren => pisos == 1 && ext && decide (15 ≤ ren)
  | .mecanico dep est => decide (1 < pisos) && dep && est

/-- Source: Portaria 1532/2008 [anexo] art. 271 n.º 5 (vigor 1900-01-01). In circulations next to the commercial spaces of 265 n.º 3, the smoke
flow (litres per second) is 1 m³/s per 100 m² of useful circulation area. -/
def caudalCirculacaoConforme (areaCirculacao caudal : Nat) : Bool := decide (1000 * areaCirculacao ≤ caudal * m2 100)

/-- Source: Portaria 1532/2008 [anexo] art. 271 n.º 9 (vigor 1900-01-01). With an access tunnel, the lower edge of the lintels or smoke
barriers over the exits from the platforms to the vertical routes is at least 1,10 m, measured vertically, from the highest part of
the tunnel's inner surface. Returns the condition on that distance. -/
def desnivelLintelConforme (existeTunel : Bool) (distanciaVertical : Nat) : Bool :=
  !existeTunel || decide (110 ≤ distanciaVertical)

/-- Source: Portaria 1532/2008 [anexo] art. 271 n.º 1 (vigor 1900-01-01). Underground stations and the underground floors of mixed ones must
have smoke control under this article, and keep 4 m free of smoke when 18 n.º 5 is used (extended compartments). -/
def controloFumoGareConforme (g : Gare) (pisos areaUtil : Nat) (sistema : Option MetodoFumo) (usaArt18n5 : Bool)
    (alturaLivreDeFumo : Nat) : Bool :=
  g == .superficie || ((match sistema with | some m => metodoPrevisto pisos areaUtil m | none => false) &&
    (!usaArt18n5 || decide (400 ≤ alturaLivreDeFumo)))

/-- What 272 demands of the smoke control of the tunnel. -/
inductive ExigenciaTunel
  /-- Extraction fans ensuring this speed (mm/s). -/
  | ventiladoresDeExtraccao (velocidade : Nat)
  /-- A design study of the system of tunnel and station, in the safety study. -/
  | estudo
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 272 n.ºs 2, 3 (vigor 1900-01-01). Tunnel smoke control according to the system of the station:
extraction fans at 1 m/s if the station relies on natural smoke outlet; a study of tunnel and station if it has mechanical
extraction. -/
def exigenciaTunel : MetodoFumo → ExigenciaTunel
  | .insuflacaoEAberturas .. => .ventiladoresDeExtraccao 1000
  | .entradaNaturalEExtraccao .. | .mecanico .. => .estudo

structure VentilacaoTunel where
  exclusivamenteMecanica : Bool
  velocidadeExtraccao : Nat
  estudoApresentado : Bool
  /-- Time the fans can run with smoke at about 400 ºC (minutes). -/
  minutosA400 : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 272 n.ºs 1 to 4 (vigor 1900-01-01). Where trains or other vehicles reach underground platforms through a
tunnel, its smoke control is exclusively mechanical, meets `exigenciaTunel`, and its fans can run for two hours with smoke at about
400 ºC. -/
def controloFumoTunelConforme (g : Gare) (existeTunel : Bool) (sistemaGare : MetodoFumo) (t : VentilacaoTunel) : Bool :=
  g == .superficie || !existeTunel || (t.exclusivamenteMecanica && decide (120 ≤ t.minutosA400) &&
    match exigenciaTunel sistemaGare with
    | .ventiladoresDeExtraccao v => decide (v ≤ t.velocidadeExtraccao)
    | .estudo => t.estudoApresentado)

/-- The fixed 1 m/s for the tunnel only ever concerns stations with a single underground floor: with more, 271 n.º 7 excludes natural
outlet and 272 n.º 3 always asks for a study. -/
theorem tunel_varios_niveis_exige_estudo (pisos area : Nat) (m : MetodoFumo) (hp : 1 < pisos)
    (h : metodoPrevisto pisos area m = true) : exigenciaTunel m = .estudo := by
  cases m with
  | insuflacaoEAberturas ab v p => simp [metodoPrevisto] at h; omega
  | entradaNaturalEExtraccao => rfl
  | mecanico => rfl

/-! ## 274 — fire mains in stations -/

/-- Source: Portaria 1532/2008 [anexo] art. 274 n.º 1 (vigor 1900-01-01). Hydrants on wet mains are forbidden on platforms served by rail
transport with electric traction. -/
def redeHumidaAdmitida (ferroviario traccaoElectrica : Bool) : Bool := !(ferroviario && traccaoElectrica)

/-- A dry main serving platforms and adjoining tunnel sections. Lengths in cm. -/
structure RedeSeca where
  diametroMm : Nat
  caracteristicasRegulamentares : Bool
  /-- Distances between consecutive outlets on platforms and tunnel sections. -/
  afastamentos : List Nat
  /-- One of the outlets is in each fire-break lobby, in its own recess. -/
  bocaNaCamaraCortaFogo : Bool
  /-- Horizontal length from the inlet to the farthest outlet. -/
  trocoHorizontal : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 274 n.ºs 2, 3, 4 (vigor 1900-01-01). Underground platforms and any adjoining tunnel sections are served
by dry mains of 100 mm, with outlets at most 100 m apart (one of them in the fire-break lobbies) and horizontal runs of at most
500 m. -/
def redeSecaConforme (g : Gare) (plataformaSubterranea : Bool) (r : RedeSeca) : Bool :=
  !(g == .subterranea || (g == .mista && plataformaSubterranea)) ||
  (r.diametroMm == 100 && r.caracteristicasRegulamentares && r.afastamentos.all (fun d => decide (d ≤ 10000)) &&
    r.bocaNaCamaraCortaFogo && decide (r.trocoHorizontal ≤ 50000))

/-! ## 279, 281, 282 — campsites -/

/-- Source: Portaria 1532/2008 [anexo] art. 279 (vigor 2020-08-01). Fixed lodging installations in campsites: no higher than the 1st risk
category, no installations fed by combustible fluids, and cooking appliances of at most 10 kW in total (power in W). -/
def alojamentoFixoConforme (categoria : Nat) (fluidosCombustiveis : Bool) (potenciaConfeccao : Nat) : Bool :=
  decide (categoria ≤ 1) && !fluidosCombustiveis && decide (potenciaConfeccao ≤ 10000)

/-- A campsite sector: number of tents, of caravans and motor caravans, and of lodging buildings. -/
structure Sector where
  tendas : Nat
  caravanas : Nat
  edificios : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 281 n.º 1 (vigor 1900-01-01). Each sector is for one kind of equipment only, with at most 20
tents, or 20 caravans and motor caravans, or 20 lodging buildings. -/
def sectorConforme (s : Sector) : Bool :=
  (s.caravanas == 0 && s.edificios == 0 && decide (s.tendas ≤ 20)) ||
  (s.tendas == 0 && s.edificios == 0 && decide (s.caravanas ≤ 20)) ||
  (s.tendas == 0 && s.caravanas == 0 && decide (s.edificios ≤ 20))

inductive VizinhoDoSector
  | outroSector
  /-- Support building; sanitary and bathing facilities are excepted. -/
  | edificioDeApoio (sanitarioOuBalneario : Bool)
  | estacionamento

/-- Source: Portaria 1532/2008 [anexo] art. 281 n.º 2 (vigor 1900-01-01). Minimum distance (cm) that the access and internal roads must ensure
between a sector and its neighbour: 3,5 m, 5 m or 8 m. No minimum to sanitary and bathing buildings. -/
def distanciaMinimaSector : VizinhoDoSector → Nat
  | .outroSector => 350
  | .edificioDeApoio excluido => if excluido then 0 else 500
  | .estacionamento => 800

/-- Source: Portaria 1532/2008 [anexo] art. 281 n.º 2 (vigor 1900-01-01). Internal roads: the features required for rescue access, and the minimum
distances between each sector and its neighbours. -/
def viasInternasConformes (acessibilidadeSocorro : Bool) (vizinhos : List (VizinhoDoSector × Nat)) : Bool :=
  acessibilidadeSocorro && vizinhos.all fun (v, d) => decide (distanciaMinimaSector v ≤ d)

/-- Source: Portaria 1532/2008 [anexo] art. 282 (vigor 2020-08-01). Covers are allowed only over tents, caravans or motor caravans, and only when
made of at least C-s2,d0, separate from one another, with structural elements of class A1 fixed to the ground immovably. -/
def coberturaPermitida (sobreTendaOuCaravana : Bool) (material : Reacao) (separadaDasOutras : Bool)
    (estrutura : Reacao) (fixaInamovivel : Bool) : Bool :=
  sobreTendaOuCaravana && material.cobre Cs2d0 && separadaDasOutras && estrutura.cobre A1 && fixaInamovivel

/-! ## 284, 285 — sports grounds -/

/-- Categories 3 and 4. -/
def categoriaAlta (categoria : Nat) : Bool := categoria == 3 || categoria == 4

structure Bancada where
  categoria : Nat
  /-- The aisles lead directly to a vomitory or exit. -/
  coxiasConduzemDirectamente : Bool
  /-- Seats in the sector. -/
  lotacaoSector : Nat
  /-- Rows in each flight of seating, between transverse aisles. -/
  filasPorLanco : List Nat
  larguraCoxiasTransversaisUP : List Nat
  /-- Guard rails solidly fixed, at least on the side next to the descending flight. -/
  guardasNasCoxias : Bool
  /-- Also sized under the general rules of the regulation. -/
  dimensionamentoGeral : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 284 n.º 1 (vigor 1900-01-01). Transverse aisles are required in the 3rd and 4th risk categories, or where the
aisles do not lead directly to a vomitory or exit. -/
def coxiasTransversaisExigidas (b : Bancada) : Bool := categoriaAlta b.categoria || !b.coxiasConduzemDirectamente

/-- Source: Portaria 1532/2008 [anexo] art. 284 n.º 1 (vigor 1900-01-01). Minimum width of a transverse aisle: 2 UP, or 1 UP in sectors of fewer than
4 000 seats. -/
def larguraMinimaCoxiaUP (lotacaoSector : Nat) : Nat := if lotacaoSector < 4000 then 1 else 2

/-- Source: Portaria 1532/2008 [anexo] art. 284 n.ºs 1, 2 (vigor 1900-01-01). Seating: where transverse aisles are required, they exist, break the
flights at no more than 15 rows, have the minimum width (without prejudice to the general sizing), and have guard rails. -/
def bancadaConforme (b : Bancada) : Bool :=
  !coxiasTransversaisExigidas b ||
  (decide (1 ≤ b.larguraCoxiasTransversaisUP.length) && b.filasPorLanco.all (fun f => decide (f ≤ 15)) &&
    b.larguraCoxiasTransversaisUP.all (fun w => decide (larguraMinimaCoxiaUP b.lotacaoSector ≤ w)) &&
    b.guardasNasCoxias && b.dimensionamentoGeral)

/-- Source: Portaria 1532/2008 [anexo] art. 284 n.º 4 a) (vigor 1900-01-01). Total width of the passages from a sector to the pitch: 1 UP per 500
spectators or fraction. -/
def larguraVaosCampoUP (espectadores : Nat) : Nat := porCada 500 espectadores

/-- Source: Portaria 1532/2008 [anexo] art. 284 n.ºs 3, 4 (vigor 1900-01-01). When guard rails separate spectators from the pitch: rails of class A1;
passages to the pitch (a refuge area) with doors of simple fastening that can be worked from the pitch side, sized as in
`larguraVaosCampoUP`; in the 3rd and 4th categories at least two per sector, each at least 2 UP. `vaos`: widths in UP. -/
def guardasCampoConformes (separadoPorGuardas : Bool) (categoria espectadores : Nat) (guardas : Reacao) (vaos : List Nat)
    (fechoSimplesManobravelDoTerreno : Bool) : Bool :=
  !separadoPorGuardas || (guardas.cobre A1 && decide (1 ≤ vaos.length) && fechoSimplesManobravelDoTerreno &&
    decide (larguraVaosCampoUP espectadores ≤ vaos.sum) &&
    (!categoriaAlta categoria || (decide (2 ≤ vaos.length) && vaos.all (fun w => decide (2 ≤ w)))))

/-- Source: Portaria 1532/2008 [anexo] art. 284 n.º 4 c) (vigor 1900-01-01). Evacuation capacity of a sector, in UP: the passages to the pitch do not
count. -/
def capacidadeEvacuacaoUP (saidasUP _vaosParaCampoUP : List Nat) : Nat := saidasUP.sum

/-- In the 3rd and 4th categories the two passages of 2 UP already satisfy the rule of 1 UP per 500 spectators up to 2 000
spectators in the sector; only above that does the latter add anything. -/
theorem dois_vaos_bastam_ate_2000 (c n : Nat) (hc : categoriaAlta c = true) :
    guardasCampoConformes true c n A1 [2, 2] true = true ↔ n ≤ 2000 := by
  simp [guardasCampoConformes, hc, larguraVaosCampoUP, porCada, Reacao.cobre]
  omega

/-- Source: Portaria 1532/2008 [anexo] art. 285 n.º 1 (vigor 1900-01-01). Use-type IX spaces of more than 15 000 persons: minimum area (dm²) of the outside
transition zone, reserved for pedestrians, at 0,50 m² per person. `none` up to 15 000. -/
def zonaDeTransicao (efectivo : Nat) : Option Nat := if 15000 < efectivo then some (50 * efectivo) else none

/-- Source: Portaria 1532/2008 [anexo] art. 285 n.º 1 (vigor 1900-01-01). Whether the zone round the exits complies. -/
def zonaDeTransicaoConforme (efectivo area : Nat) (reservadaAPeoes : Bool) : Bool :=
  match zonaDeTransicao efectivo with
  | none => true
  | some a => reservadaAPeoes && decide (a ≤ area)

/-- Source: Portaria 1532/2008 [anexo] art. 285 n.º 2 (vigor 1900-01-01). In sports halls and grounds of more than 40 000 persons, routes from the vomitories to
the exits are at least 4 UP wide. `none`: no minimum set here. -/
def larguraMinimaVomitorioSaida (efectivo : Nat) : Option Nat := if 40000 < efectivo then some 4 else none

/-! ## 290 — stores of museums and galleries -/

/-- Source: Portaria 1532/2008 [anexo] art. 290 n.º 1 (vigor 2020-08-01). Stores of reserve or replacement items are risk C rooms, but may communicate
directly with risk B rooms when indispensable to the operation and the openings are at least EI 60 C. -/
def comunicacaoArmazemRiscoB (imprescindivel : Bool) (vaos : List Resistencia) : Bool :=
  imprescindivel && vaos.all (·.cobre (clEIC 60))

/-- Source: Portaria 1532/2008 [anexo] art. 290 n.ºs 2, 3 (vigor 2020-08-01). Stores holding works of manifest interest for the historical or cultural heritage are
split into fire sub-compartments of at most 200 m², whose elements have the class of table XLVIII (missing from the DB text, so a
parameter). `subcompartimentos`: area and class of each. -/
def armazemPatrimonioConforme (interessePatrimonial : Bool) (quadroXLVIII : Resistencia)
    (subcompartimentos : List (Nat × Resistencia)) : Bool :=
  !interessePatrimonial || (decide (1 ≤ subcompartimentos.length) &&
    subcompartimentos.all fun (a, r) => decide (a ≤ m2 200) && r.cobre quadroXLVIII)

end Law.Acts.Portaria_1532_2008.P006
