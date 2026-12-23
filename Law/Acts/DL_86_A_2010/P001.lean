import Law.Prazos.Counting

/-!
# DL n.º 86-A/2010, Regulation on components of two- and three-wheel vehicles, articles 5 to 79: batch 001

## Formalized (all of ctx `anexo`)
Tyres: 5 (application), 7 (approval mark), 10 (type and structure), 13 (size designation), 15 (speed letters),
16 (snow and multiservice tyres, maximum load), 18 (markings), 21 (measurement), 22 (width), 24 (load/speed test),
26 (tests dispensed with, extension), 30 (speed capacity of fitted tyres).
Lighting: 34 (application), 38, 45 (photometric conformity), 44 (acceptance criteria), 50 (repeated sampling),
53 (marks of direction indicators), 55 (light intensity), 60 (pedal reflectors), 68, 73 (headlamps), 74 (production
checks), 79 (dipped beam).

## Modelling choices
* All arithmetic is exact, on integers; each definition states its unit. Percentages are compared by cross-multiplying.
* The annexes of the Regulation (I, II, III, III-A, VIII to XIX, LXXVII) are not in the DB text. Every table or formula
  that an article takes from them is a parameter, named after the annex.
* Matters of judgment or of laboratory observation are `Bool` inputs.

## Readings
* 10 n.º 1 g): the section profile is compared on every rim ("numa dada jante").
* 16 c): "velocidades" in i) and ii) is the maximum speed of the vehicle, as i) itself says at its end; iii) depends on
  the design speed of the tyre, as it says. The points are applied literally, so i) or ii) can apply together with iii).
* 18: "pelo menos numa das paredes laterais" is applied to each marking separately.
* 22 n.º 2: the sentence is garbled ("para além do indicado [...] para além das percentagens"). It is read like article
  23: the annex I value for the sizes listed there, the percentages for the others. The other reading, in which both
  excesses are ceilings, is `Leitura22.cumulativa`. Where a tyre is marked MST the 25 % of b) is taken as the special rule.
* 30 n.º 1: "compatível" is read as a symbol speed not below the vehicle speed (with the tolerance). The exemption of
  n.º 2 is read as covering the occasional tyres only, not the ordinary tyres of the same vehicle.
* 34 n.º 4 a): the substitution is of exactly six lenses by six samples, as written.
* 50: the two months run from the notification to the corresponding day (`Law.Prazos.addMonths`), as the last day for the
  new sampling.
* 60 n.º 1: the rectangle is the one that encloses the reflector tightly; its sides are inputs.
* 74 n.º 2: the two deviations (20 % and 30 %) are two levels; the text does not say when each is used.
* 74 n.º 3: (Delta)r is taken in absolute value in b) and c), as c) says for the mean.

## Findings
* `art18_l_remissao_vazia`: article 18 l) sends tyres for more than 240 km/h to "terceiro parágrafo da alínea c) do artigo
  16.º", which only concerns tyres up to 240 km/h. The rule meant is article 15 n.º 3.
* `art24_remissoes_trocadas`: article 24 n.º 2 cites "alínea o) do n.º 2 do artigo 5.º" and "alínea n) do artigo 18.º",
  which are the rim coefficient x and the pointer to the annex IV example. The data it needs are in p) and m).
* `art50_amostraD_literal`: article 50 n.º 1 takes sample C from «dois dispositivos» and sample D
  from «duas lâmpadas avisadoras especiais». The words are wrong: such lamps are not what is
  controlled in any other number of these articles, which speak of «dispositivos» (46 to 49, and 50
  n.ºs 2 and 3). Only this is claimed. That sample D holds none of the devices under control is not:
  the control is of the «quatro dispositivos ao acaso» of article 46 n.º 1, and sample D is of the
  controlled type (`Leitura50.doTipoControlado`).

## Observations (not counted as findings)
* `pneuZ_sem_parentesis`: a tyre lettered Z and rated between 241 and 270 km/h has no bracketed marking and no second test.
* `semLimite_iff`: article 16 c) sets no limit for a vehicle above 210 km/h on tyres not designed for 211 to 240 km/h.
  Article 5 n.º 2 p) has the manufacturer state the load at the top speed only.
* `aro100_sem_unidade`: a rim number of exactly 100 is neither a code ("inferior a 100") nor millimetres ("acima de 100").
* `reforco_nao_muda_tipo`: article 10 n.º 1 does not list reinforcement among the differences that make another type.
* `tolerancia_lacuna`: a rim code strictly between 12 and 13 has no percentage (it matters only for fractional codes).
* `art30_igualdade`: below 130 km/h, a snow tyre rated exactly at the vehicle speed fails article 30 n.º 4 ("superior"),
  though under the reading above an ordinary tyre with the same rating passes n.º 1.
* `art60_contido_vazio`: if "inscrever-se" meant only "fit inside", every shape would pass article 60 n.º 1.
* `limite79_sobe_alem_de_H1`: article 79 n.º 2 has the line H1 H4 "inclinada de 1 %", while the parallel article 87
  n.º 2 (other headlamps) puts it 25 cm above hh. The article does not say where H1 is.

## Left out
The content of the annexes; the approval procedure of the Regulation approved by DL 30/2002; the meaning of the Portarias
cited in article 60, which are `Bool` inputs.
-/

namespace Law.Acts.DL_86_A_2010.P001

/-! ## Tyres -/

/-- The structures named in articles 5 n.º 2 d) and 10 n.º 1 d). -/
inductive Estrutura | diagonal | cintada | radial
  deriving DecidableEq, Repr

/-- The categories of use named in article 5 n.º 2 c). -/
inductive Utilizacao | normal | especial | neve | ciclomotor
  deriving DecidableEq, Repr

/-- The letter that can appear in the size designation of a fast tyre. -/
inductive Letra | V | Z
  deriving DecidableEq, Repr

/-- The speed (km/h) above which each letter triggers the special regime, in the words repeated in articles 5 n.º 2 p),
18 m), 24 n.º 2 and 26 n.º 3: 240 for V, 270 for Z. -/
def limiarLetra : Letra → Nat
  | .V => 240
  | .Z => 270

/-- The tyre carries letter `l` and is suited to a speed `v` (km/h) above the threshold of that letter. -/
def altaVelocidade (l : Option Letra) (v : Nat) : Bool :=
  match l with
  | some x => decide (limiarLetra x < v)
  | none => false

/-! ### Article 5 -/

/-- What the points of article 5 n.º 2 ask for. -/
inductive Elemento5
  | designacaoMedidas | marcaFabrica | categoriaUtilizacao | estrutura | simboloVelocidade | indiceCarga
  | comOuSemCamara | normalOuReforcado | plyRating | cotasMaximas | jantesMontagem | jantesMedicaoEEnsaio
  | pressoes | coeficienteX | velocidadeECargaMaximas
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 5 n.º 2 (vigor 1900-01-01). The content of each point, by letter (there is no k)). -/
def alinea5 : Char → Option Elemento5
  | 'a' => some .designacaoMedidas
  | 'b' => some .marcaFabrica
  | 'c' => some .categoriaUtilizacao
  | 'd' => some .estrutura
  | 'e' => some .simboloVelocidade
  | 'f' => some .indiceCarga
  | 'g' => some .comOuSemCamara
  | 'h' => some .normalOuReforcado
  | 'i' => some .plyRating
  | 'j' => some .cotasMaximas
  | 'l' => some .jantesMontagem
  | 'm' => some .jantesMedicaoEEnsaio
  | 'n' => some .pressoes
  | 'o' => some .coeficienteX
  | 'p' => some .velocidadeECargaMaximas
  | _ => none

/-- Source: DL 86-A/2010 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Points the application must cover: ply-rating (i)) only
for "derivados de motociclos"; maximum speed and load (p)) only for V above 240 km/h or Z above 270 km/h. -/
def elementosExigidos (derivadoMotociclo : Bool) (letra : Option Letra) (vmax : Nat) : List Elemento5 :=
  [.designacaoMedidas, .marcaFabrica, .categoriaUtilizacao, .estrutura, .simboloVelocidade, .indiceCarga,
   .comOuSemCamara, .normalOuReforcado, .cotasMaximas, .jantesMontagem, .jantesMedicaoEEnsaio, .pressoes, .coeficienteX]
  ++ (if derivadoMotociclo then [.plyRating] else [])
  ++ (if altaVelocidade letra vmax then [.velocidadeECargaMaximas] else [])

/-- What the authority chooses to receive under article 5 n.º 3 b). -/
inductive Prova5 | relatorioLaboratorioAprovado | amostras
  deriving DecidableEq, Repr

/-- An application for approval of a tyre type. -/
structure Pedido5 where
  /-- n.º 1: the type that will carry the mark is specified. -/
  tipoEspecificado : Bool
  elementos : List Elemento5
  /-- n.º 3 a): copies of the drawings or photographs of the tread and of the inflated tyre, with the dimensions. -/
  exemplaresDesenhos : Nat
  relatorioLaboratorioAprovado : Bool
  amostrasDoTipo : Nat

/-- Source: DL 86-A/2010 [anexo] art. 5 n.º 5 (vigor 1900-01-01). The Regulation does not apply to new tyres designed only
for off-road use and marked NHS, nor to tyres designed for competition. -/
def regulamentoAplicavel (novo soForaDeEstrada marcaNHS competicao : Bool) : Bool :=
  !(novo && ((soForaDeEstrada && marcaNHS) || competicao))

/-- Source: DL 86-A/2010 [anexo] art. 5 n.ºs 1 to 3 (vigor 1900-01-01). The application is complete: type, all the points
of n.º 2, drawings or photographs in triplicate, and the test report or two samples, as the authority chooses. -/
def pedidoPneuCompleto (derivadoMotociclo : Bool) (letra : Option Letra) (vmax : Nat) (escolha : Prova5)
    (p : Pedido5) : Bool :=
  p.tipoEspecificado && (elementosExigidos derivadoMotociclo letra vmax).all (p.elementos.contains ·)
  && decide (3 ≤ p.exemplaresDesenhos)
  && (match escolha with
      | .relatorioLaboratorioAprovado => p.relatorioLaboratorioAprovado
      | .amostras => decide (2 ≤ p.amostrasDoTipo))

/-- Source: DL 86-A/2010 [anexo] art. 5 n.º 4 (vigor 1900-01-01). The manufacturer, and nobody else, may ask for the EC
approval to be extended to other, modified types. -/
def podePedirExtensao (requerenteEFabricante outrosTiposModificados : Bool) : Bool :=
  requerenteEFabricante && outrosTiposModificados

/-! ### Article 7 -/

/-- Source: DL 86-A/2010 [anexo] art. 7 (vigor 1900-01-01). A tyre conforming to an approved type must show the approval
mark of the approval Regulation, with dimension `a` (tenths of a millimetre) of at least 2 mm. -/
def marcaHomologacaoOK (conformeTipoHomologado marcaPresente comoNoRegulamento : Bool) (a : Nat) : Bool :=
  !conformeTipoHomologado || (marcaPresente && comoNoRegulamento && decide (20 ≤ a))

/-! ### Article 10 -/

/-- The features of a tyre that articles 5 and 10 name. The profile gives, for a rim, the section width and height. -/
structure Pneu where
  marca : String
  designacao : String
  utilizacao : Utilizacao
  estrutura : Estrutura
  simbolo : String
  indiceCarga : Nat
  perfil : Nat → Nat × Nat
  reforcado : Bool

/-- Source: DL 86-A/2010 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Two tyres are of the same type when they do not differ in
any of points a) to g). -/
def mesmoTipo (p q : Pneu) : Prop :=
  p.marca = q.marca ∧ p.designacao = q.designacao ∧ p.utilizacao = q.utilizacao ∧ p.estrutura = q.estrutura ∧
  p.simbolo = q.simbolo ∧ p.indiceCarga = q.indiceCarga ∧ ∀ jante, p.perfil jante = q.perfil jante

/-- Reinforcement is not one of the differences of article 10 n.º 1, although n.º 2 d) calls it a structure and article
5 n.º 2 h) asks for it: a reinforced tyre and a normal one that agree on a) to g) are the same type. -/
theorem reforco_nao_muda_tipo (p : Pneu) : mesmoTipo p { p with reforcado := !p.reforcado } :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, fun _ => rfl⟩

/-- The technical facts about a carcass used by article 10 n.º 2. The qualitative ones are judged by the technician. -/
structure Carcaca where
  cordasAteAosTaloes : Bool
  /-- alternate angles with the tread axis "substancialmente inferiores a 90.º" -/
  angulosAlternadosInferiores90 : Bool
  /-- angles "de aproximadamente 90.º" -/
  angulosAproximadamente90 : Bool
  /-- layers of the belt, 0 when there is none -/
  camadasCinta : Nat
  cintaPraticamenteInextensivel : Bool
  angulosCintaAlternadosProximosDaCarcaca : Bool
  /-- the belt runs along the perimeter and stabilises the carcass -/
  cintaEstabilizaPerimetro : Bool
  maisResistenteQueNormal : Bool

/-- Source: DL 86-A/2010 [anexo] art. 10 n.º 2 a) (vigor 1900-01-01). Diagonal structure. -/
def eDiagonal (c : Carcaca) : Bool := c.cordasAteAosTaloes && c.angulosAlternadosInferiores90

/-- Source: DL 86-A/2010 [anexo] art. 10 n.º 2 b) (vigor 1900-01-01). Belted structure: a diagonal one girded by a belt of two
or more layers of practically inextensible cords, at alternate angles close to those of the carcass. -/
def eCintada (c : Carcaca) : Bool :=
  eDiagonal c && decide (2 ≤ c.camadasCinta) && c.cintaPraticamenteInextensivel
  && c.angulosCintaAlternadosProximosDaCarcaca

/-- Source: DL 86-A/2010 [anexo] art. 10 n.º 2 c) (vigor 1900-01-01). Radial structure. -/
def eRadial (c : Carcaca) : Bool :=
  c.cordasAteAosTaloes && c.angulosAproximadamente90 && decide (1 ≤ c.camadasCinta)
  && c.cintaPraticamenteInextensivel && c.cintaEstabilizaPerimetro

/-- Source: DL 86-A/2010 [anexo] art. 10 n.º 2 d) (vigor 1900-01-01). Reinforced: a carcass more resistant than that of the
corresponding normal tyre. It can be added to any of the other three. -/
def eReforcada (c : Carcaca) : Bool := c.maisResistenteQueNormal

/-! ### Article 13 -/

/-- The unit of the rim number `d`. -/
inductive UnidadeAro | codigo | milimetros
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 13 c) (vigor 1900-01-01). The rim number is a code when below 100 and millimetres when
above 100; the text gives no unit to 100 itself. -/
def unidadeAro (d : Nat) : Option UnidadeAro :=
  if d < 100 then some .codigo else if 100 < d then some .milimetros else none

/-- Source: DL 86-A/2010 [anexo] art. 13 c) (vigor 1900-01-01). Nominal rim diameter in millimetres: the number itself, or
for a code the value in the table of n.º 1 of annex III-A (parameter). -/
def diametroAroMm (tabelaAnexoIIIA : Nat → Option Nat) (d : Nat) : Option Nat :=
  match unidadeAro d with
  | some .codigo => tabelaAnexoIIIA d
  | some .milimetros => some d
  | none => none

/-- The number 100 is the only one without a unit. -/
theorem aro100_sem_unidade (d : Nat) : unidadeAro d = none ↔ d = 100 := by
  unfold unidadeAro; repeat' split
  all_goals simp
  all_goals omega

/-- The components of a size designation. -/
structure Designacao where
  larguraNominalMm : Option Nat
  indiceAparencia : Option Nat
  aro : Option Nat

/-- Source: DL 86-A/2010 [anexo] art. 13 (vigor 1900-01-01). The designation includes nominal width in mm, aspect ratio and rim
number; the first two can be missing for the sizes listed in the first column of the tables of n.º 3 of annex I. -/
def designacaoOK (listadaAnexoI : Bool) (x : Designacao) : Bool :=
  (listadaAnexoI || (x.larguraNominalMm.isSome && x.indiceAparencia.isSome))
  && (match x.aro with | some d => (unidadeAro d).isSome | none => false)

/-! ### Article 15 -/

/-- Source: DL 86-A/2010 [anexo] art. 15 n.ºs 1 and 2 (vigor 1900-01-01). The speed category of a symbol is the speed (km/h)
that the table of n.º 2 of annex III-A (parameter) gives for it. -/
def categoriaVelocidade (tabelaAnexoIIIA : String → Option Nat) (simbolo : String) : Option Nat :=
  tabelaAnexoIIIA simbolo

/-- Source: DL 86-A/2010 [anexo] art. 15 n.º 3 (vigor 1900-01-01). A tyre suited to maximum speeds above 240 km/h must have the
letter V or Z in its size designation. -/
def letraOK (vmax : Nat) (letra : Option Letra) : Bool := decide (vmax ≤ 240) || letra.isSome

/-! ### Article 16 -/

/-- Source: DL 86-A/2010 [anexo] art. 16 a) (vigor 1900-01-01). Snow tyre: tread pattern and structure designed essentially to
behave better than a normal tyre in mud and in fresh or melting snow. The wide grooves are only "geralmente" present. -/
def ePneuNeve (pisoConcebido estruturaConcebida : Bool) : Bool := pisoConcebido && estruturaConcebida

/-- Source: DL 86-A/2010 [anexo] art. 16 b) (vigor 1900-01-01). Multiservice tyre: suited to use on the road and off it. -/
def eMST (adequadoEstrada adequadoForaEstrada : Bool) : Bool := adequadoEstrada && adequadoForaEstrada

/-- Source: DL 86-A/2010 [anexo] art. 16 c) iii) (vigor 1900-01-01). The tyres of the third paragraph: designed for more than
210 and not more than 240 km/h. -/
def terceiroParagrafo16c (vPneu : Nat) : Bool := decide (210 < vPneu ∧ vPneu ≤ 240)

/-- Source: DL 86-A/2010 [anexo] art. 16 c) (vigor 1900-01-01). The load (kg) respects the maximum. `massa`: mass of the load index;
`pctIII`, `pctIIIA`: percentages in annex III and in n.º 3 of annex III-A, by speed symbol and maximum vehicle speed. -/
def cargaConforme (pctIII pctIIIA : String → Nat → Nat) (simbolo : String) (massa vVeiculo vPneu carga : Nat) : Prop :=
  (vVeiculo ≤ 130 → carga * 100 ≤ pctIII simbolo vVeiculo * massa) ∧
  (130 < vVeiculo ∧ vVeiculo ≤ 210 → carga ≤ massa) ∧
  (terceiroParagrafo16c vPneu = true → carga * 100 ≤ pctIIIA simbolo vVeiculo * massa)

/-- Article 16 c) sets no limit at all exactly when the vehicle exceeds 210 km/h and its tyre was not designed for 211 to
240 km/h, for instance a tyre for 270 km/h. -/
theorem semLimite_iff (pctIII pctIIIA : String → Nat → Nat) (s : String) (massa v vPneu : Nat) :
    (∀ carga, cargaConforme pctIII pctIIIA s massa v vPneu carga) ↔ 210 < v ∧ terceiroParagrafo16c vPneu = false := by
  constructor
  · intro h
    have h1 := h (pctIII s v * massa + pctIIIA s v * massa + massa + 1)
    unfold cargaConforme at h1
    obtain ⟨a, b, c⟩ := h1
    refine ⟨?_, ?_⟩
    · rcases Nat.lt_or_ge 210 v with h2 | h2
      · exact h2
      · rcases Nat.lt_or_ge 130 v with h3 | h3
        · have := b ⟨h3, h2⟩; omega
        · have := a h3; omega
    · cases h2 : terceiroParagrafo16c vPneu
      · rfl
      · have := c h2; omega
  · rintro ⟨h1, h2⟩ carga
    refine ⟨fun h => by omega, fun h => by omega, fun h => by simp [h2] at h⟩

/-! ### Article 18 -/

/-- Article 18 l) relies on "terceiro parágrafo da alínea c) do artigo 16.º" to choose the letter of a tyre above 240 km/h. No
tyre is within both provisions. -/
theorem art18_l_remissao_vazia (vPneu : Nat) : ¬ (240 < vPneu ∧ terceiroParagrafo16c vPneu = true) := by
  unfold terceiroParagrafo16c; simp; omega

/-- The markings of article 18. -/
inductive Marca
  | marcaFabrica | designacaoMedidas
  /-- D, B or R before the rim diameter -/
  | letraEstrutura (e : Estrutura)
  /-- the optional words "bias-belted" and "radial" -/
  | termoBiasBelted | termoRadial
  | simboloVelocidade (s : String) | indiceCarga (i : Nat)
  | tubeless | reinforced | reinf
  /-- three digits -/
  | dataFabrico (n : Nat)
  /-- "M+S", "M. S" and "M&S" -/
  | mMaisS | mPontoS | mES
  | mst | moped | ciclomotore | cyclomoteur
  | letraVelocidade (l : Letra)
  /-- load index and speed symbol in brackets -/
  | parentesis (indice : Nat) (simbolo : String)
  deriving DecidableEq, Repr

/-- The facts about a tyre on which its markings depend. `indice210`, `indice240`: load index applicable at those speeds. -/
structure Pneu18 where
  estrutura : Estrutura
  simbolo : String
  indice : Nat
  indice210 : Nat
  indice240 : Nat
  semCamara : Bool
  reforcado : Bool
  neve : Bool
  multiservico : Bool
  ciclomotor : Bool
  letra : Option Letra
  vmax : Nat
  semanaFabrico : Nat
  anoFabrico : Nat

/-- Source: DL 86-A/2010 [anexo] art. 18 h) (vigor 1900-01-01). Date code of three digits: two for the week and the last one for
the (last digit of the) year. -/
def codigoData (semana ano : Nat) : Nat := semana * 10 + ano % 10

/-- Source: DL 86-A/2010 [anexo] art. 18 m) (vigor 1900-01-01). Marking in brackets. V tyre above 240 km/h: load index at 210 km/h
and symbol V. Z tyre above 270 km/h: load index at 240 km/h and symbol W. -/
def marcaParentesis (p : Pneu18) : Option Marca :=
  if altaVelocidade p.letra p.vmax then
    match p.letra with
    | some .V => some (.parentesis p.indice210 "V")
    | some .Z => some (.parentesis p.indice240 "W")
    | none => none
  else none

/-- Source: DL 86-A/2010 [anexo] art. 18 a) to m) (vigor 1900-01-01). The compulsory markings; each inner list holds the accepted
alternatives. A diagonal tyre needs no structure mark. -/
def marcasExigidas (p : Pneu18) : List (List Marca) :=
  [[.marcaFabrica], [.designacaoMedidas], [.simboloVelocidade p.simbolo], [.indiceCarga p.indice],
   [.dataFabrico (codigoData p.semanaFabrico p.anoFabrico)]]
  ++ (if p.estrutura = .diagonal then [] else [[.letraEstrutura p.estrutura]])
  ++ (if p.semCamara then [[.tubeless]] else [])
  ++ (if p.reforcado then [[.reinforced, .reinf]] else [])
  ++ (if p.neve then [[.mMaisS, .mPontoS, .mES]] else [])
  ++ (if p.multiservico then [[.mst]] else [])
  ++ (if p.ciclomotor then [[.moped, .ciclomotore, .cyclomoteur]] else [])
  ++ (if 240 < p.vmax then
        [match p.letra with | some l => [.letraVelocidade l] | none => [.letraVelocidade .V, .letraVelocidade .Z]]
      else [])
  ++ (match marcaParentesis p with | some m => [[m]] | none => [])

/-- Source: DL 86-A/2010 [anexo] art. 18 (vigor 1900-01-01). Every compulsory marking is on at least one of the two sidewalls, and no
structure letter contradicts the structure of the tyre (point c)). -/
def marcacoesOK (p : Pneu18) (parede1 parede2 : List Marca) : Bool :=
  (marcasExigidas p).all (fun alternativas => alternativas.any (fun m => parede1.contains m || parede2.contains m))
  && [Estrutura.diagonal, .cintada, .radial].all
      (fun e => e = p.estrutura || !(parede1.contains (.letraEstrutura e) || parede2.contains (.letraEstrutura e)))

/-- What the points of article 18 that other articles cite contain. -/
inductive Conteudo18 | letraNaDesignacao | parentesis | exemplificacao
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 18 l) to n) (vigor 1900-01-01). Content of the last three points; n) only refers to the example
in annex IV. -/
def alinea18 : Char → Option Conteudo18
  | 'l' => some .letraNaDesignacao
  | 'm' => some .parentesis
  | 'n' => some .exemplificacao
  | _ => none

/-- The date code cannot tell apart years that are a multiple of ten apart, and confuses nothing else. -/
theorem codigoData_ambiguo (s y s' y' : Nat) : codigoData s y = codigoData s' y' ↔ s = s' ∧ y % 10 = y' % 10 := by
  unfold codigoData; omega

/-- A Z tyre rated between 241 and 270 km/h needs the letter in its designation but has no bracketed marking, while a V tyre
with the same rating has one. -/
theorem pneuZ_sem_parentesis (p : Pneu18) (h : 240 < p.vmax ∧ p.vmax ≤ 270) :
    marcaParentesis { p with letra := some .Z } = none ∧
    marcaParentesis { p with letra := some .V } = some (.parentesis p.indice210 "V") := by
  have h1 : ¬ 270 < p.vmax := by omega
  simp [marcaParentesis, altaVelocidade, limiarLetra, h.1, h1]

/-! ### Article 21 -/

/-- A measurement of a tyre. Lengths in any one unit. -/
structure Medicao where
  montadoNaJanteMedicao : Bool
  /-- pressure given by the manufacturer, possibly as in n.º 4 of annex III-A -/
  pressaoEspecificada : Nat
  pressaoInicial : Nat
  /-- hours spent at the room temperature of the laboratory -/
  horasCondicionamento : Nat
  pressaoReajustada : Nat
  /-- the six readings with a calliper, including the protective ribs and bands -/
  larguras : Fin 6 → Nat
  pontosEquidistantes : Bool
  perimetroMaximo : Nat

/-- Source: DL 86-A/2010 [anexo] art. 21 a) to d) (vigor 1900-01-01). The method was followed: measuring rim, pressure, at least 24
hours of conditioning, pressure readjusted, six equidistant points. -/
def metodoSeguido (m : Medicao) : Bool :=
  m.montadoNaJanteMedicao && decide (m.pressaoInicial = m.pressaoEspecificada) && decide (24 ≤ m.horasCondicionamento)
  && decide (m.pressaoReajustada = m.pressaoEspecificada) && m.pontosEquidistantes

/-- Source: DL 86-A/2010 [anexo] art. 21 d) (vigor 1900-01-01). Total width: the highest of the six readings. -/
def larguraTotal (m : Medicao) : Nat :=
  max (m.larguras 0) (max (m.larguras 1) (max (m.larguras 2) (max (m.larguras 3) (max (m.larguras 4) (m.larguras 5)))))

/-- Source: DL 86-A/2010 [anexo] art. 21 e) (vigor 1900-01-01). Outer diameter, the maximum perimeter divided by 3,1416, as an exact
fraction (numerator, denominator). -/
def diametroExterior (perimetro : Nat) : Nat × Nat := (perimetro * 10000, 31416)

/-! ### Article 22 -/

inductive VeiculoPneu | ciclomotor | motociclo
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Percentage by which the width may exceed S. MST tyre for limited road
use: 25. Moped tyre, or motorcycle tyre for normal road use or snow: 10 for a rim code of 13 or more, 8 for 12 or less.
`codigo10` is the rim code in tenths. `none`: no percentage is given. -/
def toleranciaLargura (marcadoMST usoLimitadoEstrada : Bool) (v : VeiculoPneu) (u : Utilizacao) (codigo10 : Nat) :
    Option Nat :=
  if marcadoMST && usoLimitadoEstrada then some 25
  else if v = .ciclomotor ∨ u = .normal ∨ u = .neve then
    if 130 ≤ codigo10 then some 10 else if codigo10 ≤ 120 then some 8 else none
  else none

/-- The two readings of article 22 n.º 2 (see the module header). -/
inductive Leitura22
  /-- annex I for the sizes it lists, the percentages for the others -/
  | alternativa
  /-- both are ceilings whenever both exist -/
  | cumulativa

/-- Source: DL 86-A/2010 [anexo] art. 22 (vigor 1900-01-01). The width may be below the width S of article 20 (n.º 1) and may exceed it
only up to the annex I value or the percentage (n.º 2). `anexoI`: maximum width in n.º 3 of annex I, if the size is listed. -/
def larguraOK (leitura : Leitura22) (S : Nat) (anexoI tolerancia : Option Nat) (largura : Nat) : Prop :=
  let porPct := fun p => largura * 100 ≤ S * (100 + p)
  largura ≤ S ∨
  match leitura, anexoI, tolerancia with
  | .alternativa, some m, _ => largura ≤ m
  | .alternativa, none, some p => porPct p
  | .cumulativa, some m, some p => largura ≤ m ∧ porPct p
  | .cumulativa, some m, none => largura ≤ m
  | .cumulativa, none, some p => porPct p
  | _, none, none => False

/-- For tyres that n.º 2 a) covers and that are not MST, the only rim codes without a percentage are strictly between 12 and 13. -/
theorem tolerancia_lacuna (v : VeiculoPneu) (u : Utilizacao) (c : Nat) (h : v = .ciclomotor ∨ u = .normal ∨ u = .neve) :
    toleranciaLargura false false v u c = none ↔ 120 < c ∧ c < 130 := by
  unfold toleranciaLargura; simp only [Bool.and_self, Bool.false_eq_true, if_false, if_pos h]
  repeat' split
  all_goals simp
  all_goals omega

/-- The cumulative reading is never laxer. The two readings part only for a listed size with a percentage, at a width that annex I
allows and the percentage does not. -/
theorem leituras22_divergem (S : Nat) (a t : Option Nat) (w : Nat) :
    (larguraOK .cumulativa S a t w → larguraOK .alternativa S a t w) ∧
    (larguraOK .alternativa S a t w ∧ ¬ larguraOK .cumulativa S a t w ↔
      ∃ m p, a = some m ∧ t = some p ∧ w ≤ m ∧ S < w ∧ S * (100 + p) < w * 100) := by
  cases a <;> cases t <;> simp [larguraOK] <;> omega

/-! ### Article 24 -/

/-- Load (kg) and speed (km/h) of a test. -/
structure CondicaoEnsaio where
  carga : Nat
  velocidade : Nat
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 24 n.ºs 1 and 2 (vigor 1900-01-01). The load/speed tests to carry out. Ordinary tyre: the annex V
test. V above 240 km/h or Z above 270 km/h: one tyre in the conditions marked in brackets and a second one of the same type
in the maximum conditions the manufacturer specified, if any. -/
def ensaiosCargaVelocidade (letra : Option Letra) (vmax : Nat) (anexoV parentesis : CondicaoEnsaio)
    (maximoFabricante : Option CondicaoEnsaio) : List CondicaoEnsaio :=
  if altaVelocidade letra vmax then parentesis :: maximoFabricante.toList else [anexoV]

/-- Defects after the test, listed in article 24 n.º 3. -/
structure Defeitos where
  separacaoPiso : Bool
  separacaoTelas : Bool
  separacaoCordas : Bool
  arrancamento : Bool
  cordasPartidas : Bool

/-- Source: DL 86-A/2010 [anexo] art. 24 n.º 3 (vigor 1900-01-01). The tyre passes the test when it shows none of the defects. -/
def aprovadoNoEnsaio (d : Defeitos) : Bool :=
  !(d.separacaoPiso || d.separacaoTelas || d.separacaoCordas || d.arrancamento || d.cordasPartidas)

/-- Source: DL 86-A/2010 [anexo] art. 24 n.º 4 (vigor 1900-01-01). The outer diameter after the test differs by no more than 3,5 % from the one
before (cross-multiplied). -/
def variacaoDiametroOK (antes depois : Nat) : Prop :=
  depois * 1000 ≤ antes * 1035 ∧ antes * 965 ≤ depois * 1000

/-- Source: DL 86-A/2010 [anexo] art. 24 n.ºs 3 to 5 (vigor 1900-01-01). All the conditions after the test: no defects, diameter measured at
least 6 hours later and within 3,5 %, total width within article 22 n.º 2. -/
def conformeAposEnsaio (d : Defeitos) (horasAposEnsaio antes depois : Nat) (leitura : Leitura22) (S : Nat)
    (anexoI tolerancia : Option Nat) (largura : Nat) : Prop :=
  aprovadoNoEnsaio d = true ∧ 6 ≤ horasAposEnsaio ∧ variacaoDiametroOK antes depois ∧
  larguraOK leitura S anexoI tolerancia largura

/-- The 3,5 % test gives the same answer on diameters and on the measured perimeters, so the value 3,1416 prescribed for pi in
article 21 e) has no effect on it. -/
theorem variacao_independente_de_pi (antes depois : Nat) :
    variacaoDiametroOK (diametroExterior antes).1 (diametroExterior depois).1 ↔ variacaoDiametroOK antes depois := by
  simp only [variacaoDiametroOK, diametroExterior]; omega

/-- Article 24 n.º 2 cites point o) of article 5 n.º 2 for the fast tyres and point n) of article 18 for the bracketed marking.
Those points hold the coefficient x and the example; what it describes is in p) and m). -/
theorem art24_remissoes_trocadas :
    alinea5 'o' = some .coeficienteX ∧ (∀ c, alinea5 c = some .velocidadeECargaMaximas ↔ c = 'p') ∧
    alinea18 'n' = some .exemplificacao ∧ (∀ c, alinea18 c = some .parentesis ↔ c = 'm') := by
  refine ⟨rfl, fun c => ⟨fun h => ?_, fun h => h ▸ rfl⟩, rfl, fun c => ⟨fun h => ?_, fun h => h ▸ rfl⟩⟩
  · unfold alinea5 at h; split at h <;> simp_all
  · unfold alinea18 at h; split at h <;> simp_all

/-! ### Article 26 -/

/-- Source: DL 86-A/2010 [anexo] art. 26 n.ºs 1, 2 and 5 (vigor 1900-01-01). Whether the load/speed and dynamic growth tests must be done on a
type: not if only the tread pattern of a tested tyre changed, and within a range only on the worst case, which the authority picks. -/
def ensaiosNecessarios (soAlteracaoEscultura pertenceAGama casoMaisDesfavoravelEscolhido : Bool) : Bool :=
  !soAlteracaoEscultura && (!pertenceAGama || casoMaisDesfavoravelEscolhido)

/-- Source: DL 86-A/2010 [anexo] art. 26 n.ºs 3 and 4 (vigor 1900-01-01). An approval can be extended to other maximum speeds or loads for V
tyres above 240 km/h and Z tyres above 270 km/h, if the technical service supplies a new test report on them; the new
characteristics must be specified in the approval certificate. -/
def extensaoValida (letra : Option Letra) (vmax : Nat) (novoRelatorioServicoTecnico especificadasNoCertificado : Bool) :
    Bool :=
  altaVelocidade letra vmax && novoRelatorioServicoTecnico && especificadasNoCertificado

/-! ### Article 30 -/

/-- Source: DL 86-A/2010 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Tyre normally fitted: its symbol speed covers the maximum design speed
declared by the manufacturer, with the production tolerance, or suits the load/speed combination of article 14 l). -/
def simboloCompativel (vSimbolo vProjecto tolerancia : Nat) (combinacaoCargaVelocidadeOK : Bool) : Bool :=
  decide (vProjecto + tolerancia ≤ vSimbolo) || combinacaoCargaVelocidadeOK

/-- Source: DL 86-A/2010 [anexo] art. 30 n.ºs 2 and 4 (vigor 1900-01-01). Snow or multiservice tyre fitted occasionally to a vehicle with
ordinary tyres: n.º 1 does not apply; the symbol speed must be above the design speed, or at least 130 km/h, or both. -/
def simboloOcasionalOK (vSimbolo vProjecto : Nat) : Bool := decide (vProjecto < vSimbolo ∨ 130 ≤ vSimbolo)

/-- Source: DL 86-A/2010 [anexo] art. 30 n.º 3 (vigor 1900-01-01). The vehicle needs the warning label when its design speed is above the
symbol speed of the snow or multiservice tyres. -/
def rotuloExigido (vSimbolo vProjecto : Nat) : Bool := decide (vSimbolo < vProjecto)

/-- Source: DL 86-A/2010 [anexo] art. 30 n.º 3 (vigor 1900-01-01). The label is inside the vehicle, prominent and easily visible to the
driver, warns of the maximum speed and states the maximum speed capacity of the snow tyres. -/
def rotuloOK (dentroDoVeiculo destaqueVisivelCondutor previneVelocidade : Bool) (velocidadeIndicada vSimbolo : Nat) : Bool :=
  dentroDoVeiculo && destaqueVisivelCondutor && previneVelocidade && decide (velocidadeIndicada = vSimbolo)

/-- Whenever the label is required for lawful occasional tyres, they are rated at least 130 km/h and the vehicle is faster than
that: a vehicle of up to 130 km/h never needs one. -/
theorem rotulo_implica_130 (s v : Nat) (h : simboloOcasionalOK s v = true) (r : rotuloExigido s v = true) :
    130 ≤ s ∧ 130 < v := by
  simp [simboloOcasionalOK, rotuloExigido] at h r; omega

/-- At a symbol speed equal to the design speed, an ordinary tyre passes n.º 1 (no tolerance), no label is required, and the
occasional tyre passes n.º 4 only from 130 km/h up. -/
theorem art30_igualdade (v : Nat) (c : Bool) :
    simboloCompativel v v 0 c = true ∧ rotuloExigido v v = false ∧ (simboloOcasionalOK v v = true ↔ 130 ≤ v) := by
  simp [simboloCompativel, rotuloExigido, simboloOcasionalOK]

/-! ## Lighting devices -/

/-! ### Article 34 -/

inductive Circulacao | direita | esquerda
  deriving DecidableEq, Repr

/-- A sample of lens material; lengths in millimetres. -/
structure AmostraVidro where
  lado1 : Nat
  lado2 : Nat
  superficieExteriorPlanaOuConvexa : Bool
  /-- `none` for a flat middle area -/
  raioCurvatura : Option Nat
  zonaPlana1 : Nat
  zonaPlana2 : Nat

/-- Source: DL 86-A/2010 [anexo] art. 34 n.º 4 a) (vigor 1900-01-01). Size and shape of a sample that replaces a lens: at least 60 x 80 mm,
outer surface flat or convex, and in the middle an area of at least 15 x 15 mm, flat or with a radius of 300 mm or more. -/
def amostraOK (a : AmostraVidro) : Bool :=
  ((60 ≤ a.lado1 && 80 ≤ a.lado2) || (80 ≤ a.lado1 && 60 ≤ a.lado2)) && a.superficieExteriorPlanaOuConvexa
  && (match a.raioCurvatura with | some r => decide (300 ≤ r) | none => true)
  && 15 ≤ a.zonaPlana1 && 15 ≤ a.zonaPlana2

/-- Source: DL 86-A/2010 [anexo] art. 34 n.º 4 (vigor 1900-01-01). Material for testing plastic lenses: 13 lenses, or 7 lenses and 6 samples, all
made by the series production method, and a reflector on which the lens can be mounted. -/
def materialVidrosOK (vidros : Nat) (amostras : List AmostraVidro) (metodoProducaoSerie reflector : Bool) : Bool :=
  ((vidros == 13 && amostras.isEmpty) || (vidros == 7 && amostras.length == 6 && amostras.all amostraOK))
  && metodoProducaoSerie && reflector

/-- An application for approval of a lighting or light-signalling device. -/
structure Pedido34 where
  conformeRegulamentoHomologacao : Bool
  eFarol : Bool
  eIndicadorMudancaDireccao : Bool
  fonteLuminosaNaoSubstituivel : Bool
  /-- headlamp of subsections II to IV of section III, or front fog lamp, with plastic lenses -/
  vidroPlasticoAEnsaiar : Bool
  /-- the lens materials and coatings were already tested -/
  materiaisJaEnsaiados : Bool
  funcoesIndicadas : Bool
  circulacaoIndicada : Bool
  categoriaIndicadorIndicada : Bool
  exemplaresDesenhos : Nat
  /-- enough detail to identify the type, mounting geometry, reference axis and reference centre -/
  desenhosSuficientes : Bool
  /-- axial section, front view, and place for the approval mark and additional symbols -/
  desenhosDeFarolCompletos : Bool
  descricaoTecnicaSucinta : Bool
  categoriasLampadasIndicadas : Bool
  exemplaresDispositivo : Nat
  vidros : Nat
  amostrasVidro : List AmostraVidro
  vidrosMetodoProducaoSerie : Bool
  reflector : Bool
  relatorioMateriais : Bool

/-- Source: DL 86-A/2010 [anexo] art. 34 n.ºs 1 to 5 (vigor 1900-01-01). The application is complete. Headlamps add the side of the road and
special drawings, direction indicators their category, plastic lenses the material of n.º 4, tested materials their report;
the lamp categories are not needed for a light source that cannot be replaced. -/
def pedidoDispositivoCompleto (p : Pedido34) : Bool :=
  p.conformeRegulamentoHomologacao && p.funcoesIndicadas
  && (!p.eFarol || (p.circulacaoIndicada && p.desenhosDeFarolCompletos))
  && (!p.eIndicadorMudancaDireccao || p.categoriaIndicadorIndicada)
  && 3 ≤ p.exemplaresDesenhos && p.desenhosSuficientes
  && p.descricaoTecnicaSucinta && (p.fonteLuminosaNaoSubstituivel || p.categoriasLampadasIndicadas)
  && 2 ≤ p.exemplaresDispositivo
  && (!p.vidroPlasticoAEnsaiar || materialVidrosOK p.vidros p.amostrasVidro p.vidrosMetodoProducaoSerie p.reflector)
  && (!p.materiaisJaEnsaiados || p.relatorioMateriais)

/-- Source: DL 86-A/2010 [anexo] art. 34 n.º 6 (vigor 1900-01-01). Approval can be granted only once the authority is satisfied that production
conformity will be effectively controlled. -/
def podeHomologar (pedidoCompleto satisfazEnsaios controloProducaoAssegurado : Bool) : Bool :=
  pedidoCompleto && satisfazEnsaios && controloProducaoAssegurado

/-! ### Articles 38 and 45 -/

/-- Source: DL 86-A/2010 [anexo] art. 38 n.º 1 (vigor 1900-01-01). Mechanical and geometrical conformity: no difference exceeds the inevitable
manufacturing deviations. Article 45 n.º 1 has the same text. -/
def conformeMecanico (diferencasDentroDosDesviosInevitaveis : Bool) : Bool := diferencasDentroDosDesviosInevitaveis

/-- Source: DL 86-A/2010 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Photometric conformity of one device, with a standard filament lamp: no
measured value is more than 20 % below its prescribed minimum. Each pair is (measured, minimum). -/
def fotometriaOK (valores : List (Nat × Nat)) : Bool := valores.all (fun (m, minimo) => decide (minimo * 80 ≤ m * 100))

inductive Resultado38
  /-- a device with evident defects is disregarded -/
  | desconsiderado
  | naoContestada
  /-- the tests must be repeated with another standard lamp -/
  | repetirComOutraLampada
  | contestavel
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 38 n.ºs 2 to 4 (vigor 1900-01-01). Outcome in the manufacturer's control. `segunda`: values measured with
another standard filament lamp, once the first ones failed. -/
def resultado38 (defeitoEvidente : Bool) (primeira : List (Nat × Nat)) (segunda : Option (List (Nat × Nat))) : Resultado38 :=
  if defeitoEvidente then .desconsiderado
  else if fotometriaOK primeira then .naoContestada
  else match segunda with
    | none => .repetirComOutraLampada
    | some s => if fotometriaOK s then .naoContestada else .contestavel

/-- Source: DL 86-A/2010 [anexo] art. 38 n.º 5 (vigor 1900-01-01). The colour coordinates must be met when the device has filament lamps set to the
colour temperature of standard A; measured with other lamps they decide nothing. Article 45 n.º 3 has the same rule. -/
def corOK (lampadaPadraoA coordenadasRespeitadas : Bool) : Bool := !lampadaPadraoA || coordenadasRespeitadas

/-- Source: DL 86-A/2010 [anexo] art. 45 (vigor 1900-01-01). Minimum requirements in sampling by subsection II: mechanical conformity, the 20 %
margin on every minimum and the colour coordinates with lamps of standard A. It has no second test with another lamp. -/
def conforme45 (diferencasDentroDosDesviosInevitaveis : Bool) (valores : List (Nat × Nat))
    (lampadaPadraoA coordenadasRespeitadas : Bool) : Bool :=
  conformeMecanico diferencasDentroDosDesviosInevitaveis && fotometriaOK valores
  && corOK lampadaPadraoA coordenadasRespeitadas

/-- A device without evident defects that fails with one standard lamp and passes with another is not open to challenge under article 38, but with
the first values it does not meet article 45. -/
theorem segunda_lampada_so_no_38 (p s : List (Nat × Nat)) (a b c : Bool) (hp : fotometriaOK p = false)
    (hs : fotometriaOK s = true) : resultado38 false p (some s) = .naoContestada ∧ conforme45 a p b c = false := by
  simp [resultado38, conforme45, hp, hs]

/-! ### Article 44 -/

/-- Source: DL 86-A/2010 [anexo] art. 44 (vigor 1900-01-01). Acceptance criteria: the manufacturer analyses the results statistically and agrees the
criteria with the authority; they must ensure, with 95 % confidence, a probability of at least 0,95 of passing the checks of articles 45 to
51 in the first sampling. `limiteInferior`: lower bound of that probability at confidence `confianca`, both in thousandths. -/
def criteriosAceitaveis (analiseEstatistica acordoAutoridade : Bool) (confianca limiteInferior : Nat) : Bool :=
  analiseEstatistica && acordoAutoridade && decide (950 ≤ confianca) && decide (950 ≤ limiteInferior)

/-- `n` checks without a failure establish a probability of 0,95 with 95 % confidence under the binomial model: if the true
probability were 0,95, such a run would have a probability of at most 5 % (0,95^n ≤ 1/20). The law does not name a model. -/
def semFalhasBasta (n : Nat) : Prop := 20 * 19 ^ n ≤ 20 ^ n

/-- Under that model at least 59 checks without a failure are needed, and 59 are enough. -/
theorem semFalhas_59 (n : Nat) : semFalhasBasta n ↔ 59 ≤ n := by
  unfold semFalhasBasta
  have step : ∀ k, 20 * 19 ^ k ≤ 20 ^ k → 20 * 19 ^ (k + 1) ≤ 20 ^ (k + 1) := by
    intro k hk; rw [Nat.pow_succ, Nat.pow_succ]; omega
  have up : ∀ j, 20 * 19 ^ (59 + j) ≤ 20 ^ (59 + j) := by
    intro j
    induction j with
    | zero => decide
    | succ j ih => exact step _ ih
  have baixo : ∀ k, k < 59 → ¬ 20 * 19 ^ k ≤ 20 ^ k := by decide
  constructor
  · intro h
    rcases Nat.lt_or_ge n 59 with h1 | h1
    · exact absurd h (baixo n h1)
    · exact h1
  · intro h
    have := up (n - 59)
    rwa [Nat.add_sub_cancel' h] at this

/-! ### Article 50 -/

/-- The outcomes of figure 1 of annex VIII that article 50 names; the figure is not in the DB text. -/
inductive CasoFigura1 | A3 | B2 | B3 | outro
  deriving DecidableEq, Repr

inductive TipoDispositivo
  | lampadaAvisadoraEspecial
  /-- any other type of device -/
  | outro (n : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 50 n.º 1 (vigor 1900-01-01). The cases that call for samples C and D. -/
def novaAmostragemExigida (c : CasoFigura1) : Bool := c = .A3 || c = .B2 || c = .B3

/-- The two readings of sample D. -/
inductive Leitura50
  /-- "duas lâmpadas avisadoras especiais" -/
  | literal
  /-- two devices of the type under control, as in samples A, B and C -/
  | doTipoControlado

/-- Source: DL 86-A/2010 [anexo] art. 50 n.º 1 (vigor 1900-01-01). Valid new sampling: sample C of two devices of the controlled type and sample D of two,
all from stock made after the alignment, within two months from the notification. -/
def novaAmostragemOK (l : Leitura50) (tipo : TipoDispositivo) (amostraC amostraD : List TipoDispositivo)
    (stockPosAlinhamento : Bool) (notificacao colheita : Date) : Prop :=
  amostraC.length = 2 ∧ (∀ d ∈ amostraC, d = tipo) ∧
  amostraD.length = 2 ∧ (∀ d ∈ amostraD, d = match l with | .literal => .lampadaAvisadoraEspecial | .doTipoControlado => tipo) ∧
  stockPosAlinhamento = true ∧ notificacao ≤ colheita ∧ colheita ≤ Law.Prazos.addMonths notificacao 2

inductive Conformidade | naoContestada | contestadaComAlinhamento | semRegraNoArtigo
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 50 n.ºs 2 and 3 (vigor 1900-01-01). After the new sampling: not challenged if the deviations are those of n.º 7.1 of
annex LXXVII; challenged, with the manufacturer asked to align production, if they are those of n.º 7.2. -/
def resultado50 (desviosDoN71 desviosDoN72 : Bool) : Conformidade :=
  if desviosDoN71 then .naoContestada else if desviosDoN72 then .contestadaComAlinhamento else .semRegraNoArtigo

/-- Finding, in the words only. Read as printed, when the controlled type is anything but a special
warning lamp, sample D holds no device of that type. It shows that «lâmpadas avisadoras especiais»
is a slip for «dispositivos», the word of articles 46 to 49, and not what is sampled. -/
theorem art50_amostraD_literal (n : Nat) (C D : List TipoDispositivo) (s : Bool) (t u : Date)
    (h : novaAmostragemOK .literal (.outro n) C D s t u) : D.length = 2 ∧ ∀ d ∈ D, d ≠ .outro n := by
  obtain ⟨_, _, h1, h2, _⟩ := h
  refine ⟨h1, fun d hd e => ?_⟩
  have := h2 d hd
  simp [e] at this

/-! ### Article 53 -/

inductive Posicao | dianteiro | traseiro
  deriving DecidableEq, Repr

inductive Lado | esquerdo | direito
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 53 n.º 1 (vigor 1900-01-01). Category number placed next to the rectangle of the approval mark, on the side opposite
to the approval number: 11 for a front indicator, 12 for a rear one. -/
def numeroCategoria : Posicao → Nat
  | .dianteiro => 11
  | .traseiro => 12

/-- Outcome of article 53 n.º 2. -/
inductive Seta
  | nenhuma
  /-- horizontal arrow below the rectangle, pointing to that side -/
  | para (l : Lado)
  /-- neither side reaches 80º: the text has no arrow for it -/
  | semRegra
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 53 n.º 2 (vigor 1900-01-01). `alcanceE`, `alcanceD`: angle H (degrees) up to which the minimum of article 55 n.º 4 (0,3 cd)
is kept on each side. If one side falls short of 80º, an arrow points to the side that reaches at least 80º. -/
def seta (alcanceE alcanceD : Nat) : Seta :=
  if 80 ≤ alcanceE then (if 80 ≤ alcanceD then .nenhuma else .para .esquerdo)
  else if 80 ≤ alcanceD then .para .direito else .semRegra

/-! ### Article 55 -/

/-- The lamps of article 55 n.º 4. -/
inductive Luz | presenca | travagem | mudancaDireccao
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 55 n.º 4 (vigor 1900-01-01). Floor over the whole field of annex IX, in hundredths of a candela: 0,05 cd for position
lamps, 0,3 cd for stop lamps and direction indicators. -/
def pisoIntensidade : Luz → Nat
  | .presenca => 5
  | .travagem => 30
  | .mudancaDireccao => 30

/-- A device and its measured light. Angles in degrees (V negative downwards), intensities in hundredths of a candela.
`eixo` is the direction of the reference axis, (0, 0). -/
structure Emissao where
  luz : Luz
  /-- rear position lamp reciprocally incorporated with a stop lamp -/
  presencaRetaguardaIncorporadaComTravagem : Bool
  intensidade : Int → Int → Nat

/-- Source: DL 86-A/2010 [anexo] art. 55 n.ºs 1 and 3 (vigor 1900-01-01). Maximum in a direction of elevation `v`: that of the table of annex IX, but 60 cd for a rear
position lamp reciprocally incorporated with a stop lamp, below the plane 5º under the horizontal. -/
def maximoNaDireccao (maxAnexoIX : Nat) (e : Emissao) (v : Int) : Nat :=
  if e.presencaRetaguardaIncorporadaComTravagem && decide (v < -5) then 6000 else maxAnexoIX

/-- Source: DL 86-A/2010 [anexo] art. 55 n.ºs 1 to 4 (vigor 1900-01-01). Intensity of one device: minimum on the axis; maximum in every direction; at each point (H, V, %) of
the annex X table, that percentage of the minimum; over the field of annex IX, the floor of n.º 4. -/
def intensidadeOK (minAnexoIX maxAnexoIX : Nat) (pontosAnexoX : List (Int × Int × Nat)) (campoAnexoIX : Int → Int → Prop)
    (e : Emissao) : Prop :=
  minAnexoIX ≤ e.intensidade 0 0 ∧
  (∀ h v, e.intensidade h v ≤ maximoNaDireccao maxAnexoIX e v) ∧
  (∀ p ∈ pontosAnexoX, minAnexoIX * p.2.2 ≤ e.intensidade p.1 p.2.1 * 100) ∧
  (∀ h v, campoAnexoIX h v → pisoIntensidade e.luz ≤ e.intensidade h v)

/-- Source: DL 86-A/2010 [anexo] art. 55 n.º 5 (vigor 1900-01-01). Position lamp grouped or reciprocally incorporated with a stop lamp: at each of the 11 points of annex X
(between 10º left and right and 5º up and down), both lamps lit together give at least 5 times the rear position lamp alone. -/
def relacaoTravagemOK (agrupadaOuIncorporada : Bool) (simultaneas presencaIsolada : Fin 11 → Nat) : Prop :=
  agrupadaOuIncorporada = true → ∀ k, 5 * presencaIsolada k ≤ simultaneas k

/-- Source: DL 86-A/2010 [anexo] art. 55 n.ºs 1 and 5 to 10 (vigor 1900-01-01). Both devices of the sample meet the intensity rules, and also: 5:1 ratio, local variations
of annex X n.º 2.2, intermittent lamps measured permanently lit, the measuring methods of annex X (also for lamps with several light
sources), and annex XI for the rear number plate lamp. -/
def conforme55 (intensidade1 intensidade2 relacao5 : Prop) (variacoesLocaisOK intermitente medidaComLampadaAcesa
    metodosAnexoX iluminaChapaMatricula condicoesAnexoXI : Bool) : Prop :=
  intensidade1 ∧ intensidade2 ∧ relacao5 ∧ variacoesLocaisOK = true ∧ (intermitente = true → medidaComLampadaAcesa = true) ∧
  metodosAnexoX = true ∧ (iluminaChapaMatricula = true → condicoesAnexoXI = true)

/-! ### Article 60 -/

/-- The ratio of the longer side to the shorter one is at most 8. -/
def relacaoLadosOK (a b : Nat) : Prop := a ≤ 8 * b ∧ b ≤ 8 * a

/-- A pedal reflector: sides (mm) of the rectangle that encloses it, useful reflecting area (mm²). -/
structure RetrorreflectorPedal where
  lado1 : Nat
  lado2 : Nat
  areaUtilMm2 : Nat
  ambar : Bool
  conformePortaria427_87 : Bool

/-- Source: DL 86-A/2010 [anexo] art. 60 n.ºs 1 to 3 (vigor 1900-01-01). The four pedal reflectors: rectangle with sides in a ratio of at most 8, amber, Portaria
427/87, and a useful area of at least 8 cm² each. -/
def retrorreflectoresPedaisOK (r : Fin 4 → RetrorreflectorPedal) : Prop :=
  ∀ i, relacaoLadosOK (r i).lado1 (r i).lado2 ∧ (r i).ambar = true ∧ (r i).conformePortaria427_87 = true ∧
    800 ≤ (r i).areaUtilMm2

/-- Source: DL 86-A/2010 [anexo] art. 60 n.º 4 (vigor 1900-01-01). Reflectors other than those of the pedals follow Portaria 517-A/96. -/
def outroRetrorreflectorOK (conformePortaria517A_96 : Bool) : Bool := conformePortaria517A_96

/-- If n.º 1 only asked for a rectangle of that kind that contains the reflector, any shape would pass: a large enough square will do. -/
theorem art60_contido_vazio (w h : Nat) : ∃ a b, w ≤ a ∧ h ≤ b ∧ relacaoLadosOK a b :=
  ⟨max w h, max w h, Nat.le_max_left _ _, Nat.le_max_right _ _, by unfold relacaoLadosOK; omega⟩

/-! ### Articles 68 and 73 -/

/-- Source: DL 86-A/2010 [anexo] art. 68 n.º 6 (vigor 1900-01-01). The useful surface of the photoreceptor fits inside a square with sides of 65 mm. -/
def receptor68OK (larguraMm alturaMm : Nat) : Bool := decide (larguraMm ≤ 65 ∧ alturaMm ≤ 65)

/-- Source: DL 86-A/2010 [anexo] art. 68 n.º 4 (vigor 1900-01-01). Horizontal length of the cut-off (mm, to the left and to the right): at least 900 on each side at 10 m
and, for halogen lamps, at least 2250 on each side at 25 m. -/
def recorte68OK (halogeneo : Bool) (esq10 dir10 esq25 dir25 : Nat) : Prop :=
  900 ≤ esq10 ∧ 900 ≤ dir10 ∧ (halogeneo = true → 2250 ≤ esq25 ∧ 2250 ≤ dir25)

/-- Source: DL 86-A/2010 [anexo] art. 68 (vigor 1900-01-01). Moped headlamp: lens position marked and locked; measured with the screen of annexes XIII and XIV and a smooth
colourless standard lamp of a category of article 64, set to its reference flux; sharp cut-off, as straight and horizontal as possible, of
the required length; conditions of annex XIII; no harmful lateral variations; photoreceptor of n.º 6. -/
def farol68OK (lenteMarcadaEBloqueada painelAnexos lampadaPadraoLisaIncolor categoriaArt64 fluxoReferencia
    recorteNitidoEHorizontal condicoesAnexoXIII variacoesLateraisPrejudiciais halogeneo : Bool)
    (esq10 dir10 esq25 dir25 recL recA : Nat) : Prop :=
  lenteMarcadaEBloqueada = true ∧ painelAnexos = true ∧ lampadaPadraoLisaIncolor = true ∧ categoriaArt64 = true ∧
  fluxoReferencia = true ∧ recorteNitidoEHorizontal = true ∧ recorte68OK halogeneo esq10 dir10 esq25 dir25 ∧
  condicoesAnexoXIII = true ∧ variacoesLateraisPrejudiciais = false ∧ receptor68OK recL recA = true

/-- The two lengths of article 68 n.º 4 are the same angle: for a cut-off that spreads in a straight line from the headlamp (`w10` at 10 m,
`w25` at 25 m), one is met exactly when the other is, so halogen lamps face no stricter rule. -/
theorem recorte68_mesmo_angulo (w10 w25 : Nat) (h : w25 * 10 = w10 * 25) : 900 ≤ w10 ↔ 2250 ≤ w25 := by omega

/-- Source: DL 86-A/2010 [anexo] art. 73 (vigor 1900-01-01). Headlamp for symmetrical dipped beam and main beam: as article 68, with a standard lamp S1 and/or S2, the screen and
conditions of annex XVII, and a cut-off of at least 5º on each side (angles in hundredths of a degree). -/
def farol73OK (lenteAssinaladaEBloqueada painelAnexoXVII lampadaS1OuS2LisaIncolor fluxoReferencia recorteNitidoEHorizontal
    condicoesAnexoXVII variacoesLateraisPrejudiciais : Bool) (anguloEsq anguloDir sensorL sensorA : Nat) : Prop :=
  lenteAssinaladaEBloqueada = true ∧ painelAnexoXVII = true ∧ lampadaS1OuS2LisaIncolor = true ∧ fluxoReferencia = true ∧
  recorteNitidoEHorizontal = true ∧ 500 ≤ anguloEsq ∧ 500 ≤ anguloDir ∧ condicoesAnexoXVII = true ∧
  variacoesLateraisPrejudiciais = false ∧ sensorL ≤ 65 ∧ sensorA ≤ 65

/-! ### Article 74 -/

/-- The two levels of deviation of article 74 n.º 2. -/
inductive Grau | vinte | trinta
  deriving DecidableEq, Repr

/-- The percentage of the level. -/
def Grau.pct : Grau → Nat
  | .vinte => 20
  | .trinta => 30

/-- Source: DL 86-A/2010 [anexo] art. 74 n.º 2 (vigor 1900-01-01). Deviation in zone III, in hundredths of a lux: 0,3 lux (20 %) and 0,45 lux (30 %). -/
def desvioZonaIII : Grau → Nat
  | .vinte => 30
  | .trinta => 45

/-- Source: DL 86-A/2010 [anexo] art. 74 n.º 2 (vigor 1900-01-01). Condition on the main beam: HV inside the isolux 0,75 Emax, and at each point of annex XVII n.ºs 4.3 and 4.4
the maxima are exceeded by at most 20 % and the minima missed by at most 20 %. Pairs are (measured, limit). -/
def feixeEstradaOK (eHV eMax : Nat) (maximos minimos : List (Nat × Nat)) : Bool :=
  decide (eMax * 75 ≤ eHV * 100) && maximos.all (fun (m, l) => decide (m * 100 ≤ l * 120))
  && minimos.all (fun (m, l) => decide (l * 80 ≤ m * 100))

/-- Source: DL 86-A/2010 [anexo] art. 74 n.º 2 (vigor 1900-01-01). The unfavourable deviation in zone III (hundredths of a lux) is accepted up to the level, if the main beam
meets its condition; otherwise this tolerance is not available. -/
def zonaIIIOK (g : Grau) (feixeOK : Bool) (desvioDesfavoravel : Nat) : Bool :=
  decide (desvioDesfavoravel ≤ if feixeOK then desvioZonaIII g else 0)

/-- Both pairs of article 74 n.º 2 are consistent: 0,3 lux is 20 % and 0,45 lux is 30 % of the same base, and that base is 1,5 lux. -/
theorem zonaIII_base (base : Nat) :
    (∀ g, desvioZonaIII g * 100 = g.pct * base) ↔ base = 150 := by
  constructor
  · intro h; have := h .vinte; simp [desvioZonaIII, Grau.pct] at this; omega
  · rintro rfl g; cases g <;> rfl

inductive DecisaoRecorte | aceite | segundoEnsaio | recusado
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 74 n.º 3 (vigor 1900-01-01). Vertical shift of the cut-off with heat, in hundredths of a mrad, measured after three cycles (annex XVI): up to
1,5 accepted; above 1,5 and up to 2,0 a second lamp is tested and the mean of the absolute values must not exceed 1,5; above 2,0 refused. -/
def decisaoRecorte (r1 : Int) (r2 : Option Int) : DecisaoRecorte :=
  if r1.natAbs ≤ 150 then .aceite
  else if r1.natAbs ≤ 200 then
    match r2 with
    | none => .segundoEnsaio
    | some r => if r1.natAbs + r.natAbs ≤ 300 then .aceite else .recusado
  else .recusado

/-- A second test saves the sample only if the second lamp would itself have passed the first test, with a margin: below 1,5 mrad always, and at
most 1,0 mrad when the first lamp was at 2,0. -/
theorem segundoEnsaio_exige_margem (r1 r2 : Int) (h : 150 < r1.natAbs) (a : decisaoRecorte r1 (some r2) = .aceite) :
    r2.natAbs < 150 ∧ (r1.natAbs = 200 → r2.natAbs ≤ 100) := by
  unfold decisaoRecorte at a
  rw [if_neg (by omega)] at a
  by_cases h1 : r1.natAbs ≤ 200
  · rw [if_pos h1] at a
    by_cases h2 : r1.natAbs + r2.natAbs ≤ 300
    · omega
    · simp [h2] at a
  · simp [h1] at a

/-! ### Article 79

Lengths in millimetres on the screen. `x` is the distance from the line vv, on the side of the traffic for which the headlamp is designed; heights
are measured from the line hh, positive upwards. HV is the origin. -/

/-- Source: DL 86-A/2010 [anexo] art. 79 n.º 2 (vigor 1900-01-01). Broken line HV H1 H4: 45º up to H1, then a slope of 1 %. `xH1` is the distance of H1 from vv, which
the article leaves to annex XIX. The value is in hundredths of a millimetre. -/
def linhaH1H4 (xH1 x : Nat) : Nat := if x ≤ xH1 then 100 * x else 100 * xH1 + (x - xH1)

/-- The cut-off `h` nowhere goes above the broken line. -/
def abaixoH1H4 (xH1 : Nat) (h : Nat → Int) (x : Nat) : Prop := 100 * h x ≤ linhaH1H4 xH1 x

/-- Source: DL 86-A/2010 [anexo] art. 79 n.º 2 (vigor 1900-01-01). At `x` the cut-off is not above the line HV H3, at 15º. Since tan 15º = 2 - √3, `y ≤ x tan 15º` is
`√3 x ≤ 2x - y`, written without the root. -/
def abaixoH3 (h : Nat → Int) (x : Nat) : Prop := h x ≤ 2 * (x : Int) ∧ 3 * ((x : Int) * x) ≤ (2 * x - h x) * (2 * x - h x)

/-- Source: DL 86-A/2010 [anexo] art. 79 n.º 2 (vigor 1900-01-01). Shape of the cut-off: horizontal on the side opposite to the traffic (`oposto`), and on the other side entirely
below one of the two lines, the same one throughout. -/
def recorte79OK (xH1 : Nat) (oposto h : Nat → Int) : Prop :=
  (∀ x, oposto x = oposto 0) ∧ ((∀ x, abaixoH1H4 xH1 h x) ∨ (∀ x, abaixoH3 h x))

/-- Source: DL 86-A/2010 [anexo] art. 79 n.º 3 (vigor 1900-01-01). The forbidden combination: the cut-off goes above one line in one place and above the other line in another. -/
def combinacaoProibida (xH1 : Nat) (h : Nat → Int) : Prop := (∃ x, ¬ abaixoH3 h x) ∧ (∃ x, ¬ abaixoH1H4 xH1 h x)

/-- N.º 3 is what separates n.º 2 from the weaker rule "at each point, below at least one of the lines": the two together are equivalent to the
choice of a single line in n.º 2, and n.º 2 alone already excludes the combination. -/
theorem n2_iff_pontual_e_n3 (xH1 : Nat) (h : Nat → Int) :
    ((∀ x, abaixoH1H4 xH1 h x) ∨ (∀ x, abaixoH3 h x)) ↔
      (∀ x, abaixoH1H4 xH1 h x ∨ abaixoH3 h x) ∧ ¬ combinacaoProibida xH1 h := by
  constructor
  · rintro (a | a)
    · exact ⟨fun x => .inl (a x), fun ⟨_, x, b⟩ => b (a x)⟩
    · exact ⟨fun x => .inr (a x), fun ⟨⟨x, b⟩, _⟩ => b (a x)⟩
  · rintro ⟨_, n⟩
    by_cases a : ∀ x, abaixoH1H4 xH1 h x
    · exact .inl a
    · refine .inr fun x => Classical.byContradiction fun b => n ⟨⟨x, b⟩, ?_⟩
      exact Classical.not_forall.mp a

/-- Beyond H1 the line of article 79 keeps rising: at `x` it is above a level line at the height of H1 (the form article 87 n.º 2 uses, 25 cm above hh)
by 1 % of the distance from H1. -/
theorem limite79_sobe_alem_de_H1 (xH1 x : Nat) (h : xH1 < x) : linhaH1H4 xH1 x = 100 * xH1 + (x - xH1) ∧
    100 * xH1 < linhaH1H4 xH1 x := by
  unfold linhaH1H4; rw [if_neg (by omega)]; omega

/-- Source: DL 86-A/2010 [anexo] art. 79 n.º 4 a) (vigor 1900-01-01). Half of the screen on which the cut-off must be horizontal: the left one for traffic on the right, the
right one for traffic on the left. -/
def metadeHorizontal : Circulacao → Lado
  | .direita => .esquerdo
  | .esquerda => .direito

/-- Source: DL 86-A/2010 [anexo] art. 79 n.º 4 d) (vigor 1900-01-01). Points that guide the lateral adjustment when the cut-off has no well-defined elbow. -/
def pontosRegulacao : Circulacao → String × String
  | .direita => ("75R", "50R")
  | .esquerda => ("75L", "50L")

/-- Source: DL 86-A/2010 [anexo] art. 79 n.º 4 (vigor 1900-01-01). The headlamp is aligned: horizontal cut-off on the right half of the screen, which shows at least 5º on each
side of vv (hundredths of a degree); horizontal part 25 cm below hh; end of the cut-off on vv or, without a clear elbow, best lateral
adjustment for `pontosRegulacao`. -/
def alinhado (c : Circulacao) (horizontalNaMetade : Lado → Bool) (painelEsq painelDir : Nat) (alturaParteHorizontal : Int)
    (cotoveloDefinido extremidadeEmVV melhorAjusteNosPontos : Bool) : Prop :=
  horizontalNaMetade (metadeHorizontal c) = true ∧ 500 ≤ painelEsq ∧ 500 ≤ painelDir ∧ alturaParteHorizontal = -250 ∧
  (if cotoveloDefinido then extremidadeEmVV else melhorAjusteNosPontos) = true

/-- Source: DL 86-A/2010 [anexo] art. 79 n.º 6 (vigor 1900-01-01). New adjustment allowed from the alignment of n.º 4: at most 1º (44 cm) to either side; up or down without a limit
of its own, but the horizontal part of the cut-off, which starts 25 cm below hh, must not pass hh. -/
def ajusteAdmissivel (lateral vertical : Int) : Prop := lateral.natAbs ≤ 440 ∧ -250 + vertical ≤ 0

/-- Source: DL 86-A/2010 [anexo] art. 79 n.ºs 5, 6 and 8 to 10 (vigor 1900-01-01). The headlamp passes if, for every traffic regime for which it was designed, it meets the
requirements (n.ºs 8 to 10 and article 80 n.ºs 1 and 2) as aligned or after an allowed adjustment. `cumpre c l v`: they are met for regime `c` after
moving the beam by `l` and `v`. -/
def farol79OK (regimes : List Circulacao) (cumpre : Circulacao → Int → Int → Prop) : Prop :=
  ∀ c ∈ regimes, cumpre c 0 0 ∨ ∃ l v, ajusteAdmissivel l v ∧ cumpre c l v

/-- Source: DL 86-A/2010 [anexo] art. 79 n.ºs 1, 7, 8 and 9 (vigor 1900-01-01). Requirements on the dipped beam: a cut-off sharp enough for a good adjustment (the headlamp may be partly covered
for that, only while it is being adjusted), the values of annex XIX n.º 3.2, and no harmful lateral variations in zones I to IV. -/
def feixeCruzamento79OK (recorteNitido valoresAnexoXIX tapadoNaMedicao : Bool) (variacoesPrejudiciais : Fin 4 → Bool) : Prop :=
  recorteNitido = true ∧ valoresAnexoXIX = true ∧ tapadoNaMedicao = false ∧ ∀ z, variacoesPrejudiciais z = false

end Law.Acts.DL_86_A_2010.P001
