import Law.Common

/-!
# DL 86-A/2010, anexo: anti-tampering (cap. VIII) and electromagnetic compatibility (cap. IX) of two- and three-wheelers

## Articles formalized
209, 210, 211 (measures against "transformação abusiva"); 220, 221, 223, 224 (reference limits of radiation);
222, 225 (immunity); 226 (conformity of production); 227 (exceptions); 230, 253 (bandwidth correction);
231, 238, 254, 261 (test site and background noise); 241, 264 (frequency bands); 246, 248 (immunity test of the vehicle);
255, 262, 268 (state of the UT under test). Nothing is triaged.

## Units
Lengths in mm, or hundredths of mm where the name ends in `Cmm`; speed in tenths of km/h; power in W; frequency in kHz;
levels in thousandths of dB(µV/m); field strength in mV/m and injected current in µA; time in ms; percentages in
milli-percent (`Law.Rate`).

## Modelling choices and readings
* Logarithms are exact. `m ≤ lo + (hi - lo)·log(x/x0)/log(x1/x0)` is written as an inequality between integer powers, so no
  value is rounded.
* Between 75 and 400 MHz the text gives both ends ("de 34 a 45 dB") and says the limit is "acrescido da diferença dos
  logaritmos das frequências", referring to a graph of anexo XLVII that is not in the DB. The curve is read as the line in
  log-frequency that joins the two stated ends. Adding the bare difference of logarithms would not reach the stated upper
  end (`acrescimoLiteral_nao_chega_a_45`). For the UT between 30 and 75 MHz the stated ends go down (64 to 54, 54 to 44),
  so there the line descends although the text also says "acrescido".
* At 75 and 400 MHz two rows of the text meet; they give the same value (`subida_nos_extremos`).
* "Limites requeridos" (241, 264) are the reference limits less the 2,0 dB that 220 to 224 demand of the type tested.
* 209 n.º 2, "numa das alíneas a), b) ou c)": at least one of the three. 209 n.º 1, 210 n.º 1 and 211 n.º 1: speed is what
  counts for category A and power for category B (207 b)); the ceilings of the category are parameters.
* 210 n.º 1 and 211 n.º 1: whether a requirement is needed to prevent a given transformation is an input.
* 226 n.º 3 applies when the manufacturer's method does not satisfy the authority. "Consoante o caso" selects band and
  distance among the four limits the paragraph lists.
* 230 and 253: the correction is defined for a bandwidth below 120 kHz ("B deve ser inferior a 120 kHz"), none is needed at
  120 kHz, and the text gives no rule above it (`none`).
* 241 n.º 1 and 264 n.º 1 fix the test at the top frequency of each band; n.º 2 speaks of "a frequência escolhida". Both
  are required here, so the chosen frequency is the top one.
* 268 n.º 3 c): the exception for the TEM cell stands between two commas and can close the rule on the height of the plate
  or open the rule on the 1,0 m distance. Both readings are kept (`Leitura268`).
* Soft wording ("de preferência", "o mais possível", "em geral") is an input or is named in the docstring.

## Findings
Each one rests on the reading stated.
* 226 n.º 3 a) covers "um veículo, componente ou UT" but names only the vehicle limits of 220
  and 221 (n.º 2 a) e b)): `ut_homologada_pode_falhar_226`. Reading: "consoante o caso" does not
  reach 223 and 224. If it does, a UT is held to its own limits and there is no gap.
  226 n.º 3 b) has the same gap, not proved by a theorem: it covers "veículo, componente ou
  UT" but measures immunity against "80 % dos limites de referência previstos na alínea a) do
  n.º 2 do artigo 222.º", the limit of the vehicle, not the limits of the UT in 225 n.º 2 a).
  "Consoante o caso" does not appear in b). Same reading and alternative as a): if the limits
  are meant to follow the case, a UT is held to those of 225 and there is no gap.
* 227 n.º 2 exempts "os veículos ou as UT" from 221 n.º 2 and secção III, which govern vehicles
  only. Read literally a UT is exempt from nothing and stays under 224: `isencao_da_UT_sem_objecto`.
  If it is meant to reach 224 and secção VI, the exemption has an object (not modelled).
* 241 n.º 3 prints "10 B" (bel, 100 dB) where 264 n.º 2 prints "10 dB": `dezBel_inatingivel`.
  "10 B" is also in the raw DRE file, so it is not an artefact of the database, but it may be a
  slip for "dB" (art. 230 prints "Db"). Read as dB the finding falls away and 241 n.º 3 is the
  rule of 264 n.º 2 (`respeita241` with `dezdB`).
* 248 n.º 1 c) cites "alínea c) do n.º 1 do artigo 267.º" and 209 n.º 2 a) iii), b) iv), c) ii) cite
  "n.º 3 do artigo 207.º"; neither exists in the text: `remissoes_sem_destino`. The targets are
  clear from context (246 n.º 1 c); 207 c)), so only the numbering is wrong.
* 220 n.º 2 b) prints "546 (mi)V/m" for 55 dB, which is 562: `valor546_errado`. The dB value is read
  as the limit, as the text states it first; read as 546 µV/m the limit would be 54,7 dB.

## Left out
The figures and graphs of anexos XLVI to LI (not in the DB; where a rule depends on one, meeting it is a `Bool` input);
209 n.º 2 d) (says only that the diameters differ) and e) i) (a task of the administration from 18-08-2001); 226 n.º 1 and
n.º 2 (references to another Regulamento and to the certificate).
-/

namespace Law.Acts.DL_86_A_2010.P004

open Law

/-- `|a - b| ≤ t`. -/
def aMenosDe (a b t : Int) : Prop := b - t ≤ a ∧ a ≤ b + t

instance (a b t : Int) : Decidable (aMenosDe a b t) := inferInstanceAs (Decidable (_ ∧ _))

/-! ## Capítulo VIII: measures against tampering -/

/-- Categories A (mopeds) and B (motorcycles up to 125 cm³ and 11 kW) of 207 c). -/
inductive Categoria
  | A | B
  deriving DecidableEq, Repr

/-- Effect of a modification: speed in tenths of km/h, power in W, before and after, with the ceiling of the category. -/
structure Modificacao where
  categoria : Categoria
  velAntes : Nat
  velDepois : Nat
  velCategoria : Nat
  potAntes : Nat
  potDepois : Nat
  potCategoria : Nat

/-- More than 5 km/h (category A) or more than 10 % of power (category B): the threshold shared by 209, 210 and 211. -/
def aumentoExcessivo (m : Modificacao) : Prop :=
  match m.categoria with
  | .A => m.velDepois > m.velAntes + 50
  | .B => m.potDepois * 100 > m.potAntes * 110

/-- The design speed (A) or the maximum power (B) of the category is exceeded, which is never allowed. -/
def tectoExcedido (m : Modificacao) : Prop :=
  match m.categoria with
  | .A => m.velDepois > m.velCategoria
  | .B => m.potDepois > m.potCategoria

/-- Source: DL 86-A/2010 [anexo] art. 209 n.º 1 (vigor 1900-01-01). The maker's declaration on changes of ignition and
feed is true: none raises power (B) by over 10 % or speed (A) by over 5 km/h, and none passes the category ceiling. -/
def declaracao209Verdadeira (modificacoes : List Modificacao) : Prop :=
  ∀ m ∈ modificacoes, ¬ aumentoExcessivo m ∧ ¬ tectoExcedido m

/-- What an intervention aimed at undoing the restriction causes. -/
structure Intervencao where
  destroiPeca : Bool
  /-- the part that carries the sleeve (only relevant for 209 n.º 2 a)) -/
  destroiSuporte : Bool
  /-- total and permanent malfunction until restored to a conforming state -/
  disfuncaoTotalAteReposicao : Bool

/-- Sleeve in the intake duct. -/
structure Manga where
  inamovivel : Bool
  situadaNoTubo : Bool
  tuboFixadoComPernosDeCorteOuEspeciais : Bool
  durezaHRC : Nat
  espessuraCmm : Nat
  intervencao : Intervencao
  marcacaoLegivel : Bool

/-- Source: DL 86-A/2010 [anexo] art. 209 n.º 2 a) (vigor 1900-01-01). Irremovable sleeve of at least 60 HRC, under 4 mm
thick at the restricted section, marked, and destroyed with its support (or the engine disabled) if tampered with; if it
sits in the intake tube, the tube is fixed to the engine block by shear bolts or bolts needing special tools. -/
def cumpre209a (m : Manga) : Prop :=
  m.inamovivel = true ∧ (m.situadaNoTubo = true → m.tuboFixadoComPernosDeCorteOuEspeciais = true) ∧
  60 ≤ m.durezaHRC ∧ m.espessuraCmm < 400 ∧
  ((m.intervencao.destroiPeca = true ∧ m.intervencao.destroiSuporte = true) ∨
    m.intervencao.disfuncaoTotalAteReposicao = true) ∧
  m.marcacaoLegivel = true

/-- One intake tube. -/
structure TuboAdmissao where
  fixadoComPernosDeCorteOuEspeciais : Bool
  seccaoRestringidaInterior : Bool
  seccaoIndicadaNoExterior : Bool
  materiaFlexivel : Bool
  espessuraParedeCmm : Nat
  intervencao : Intervencao
  marcacaoLegivel : Bool

/-- Source: DL 86-A/2010 [anexo] art. 209 n.º 2 b) (vigor 1900-01-01). Every intake tube is fixed by shear bolts or bolts
needing special tools, has a restricted section inside that is indicated outside, a wall there under 4 mm (5 mm if flexible
material), is destroyed or disables the engine if tampered with, and is marked. -/
def cumpre209b (tubos : List TuboAdmissao) : Prop :=
  tubos ≠ [] ∧ ∀ t ∈ tubos,
    t.fixadoComPernosDeCorteOuEspeciais = true ∧ t.seccaoRestringidaInterior = true ∧
    t.seccaoIndicadaNoExterior = true ∧
    t.espessuraParedeCmm < (if t.materiaFlexivel then 500 else 400) ∧
    (t.intervencao.destroiPeca = true ∨ t.intervencao.disfuncaoTotalAteReposicao = true) ∧
    t.marcacaoLegivel = true

/-- The part of the intake duct in the cylinder head. Sections as areas in hundredths of mm². -/
structure CabecaCilindro where
  seccaoRestringida : Nat
  /-- the other sections along the whole intake passage, valve seats left out -/
  outrasSeccoes : List Nat
  intervencao : Intervencao
  marcacaoLegivel : Bool

/-- Source: DL 86-A/2010 [anexo] art. 209 n.º 2 c) (vigor 1900-01-01). Restricted section in the cylinder head: no section
of the intake passage is smaller, valve seats excepted; tampering destroys the duct or disables the engine; marked. -/
def cumpre209c (c : CabecaCilindro) : Prop :=
  (∀ s ∈ c.outrasSeccoes, c.seccaoRestringida ≤ s) ∧
  (c.intervencao.destroiPeca = true ∨ c.intervencao.disfuncaoTotalAteReposicao = true) ∧ c.marcacaoLegivel = true

/-- What the maker states and proves on the restricted section. -/
structure Prova209e where
  diametroIndicado : Bool
  provadaMaisCritica : Bool
  /-- performance gain (milli-percent) that modifying each other section could bring -/
  ganhosOutrasSeccoes : List Rate

/-- Source: DL 86-A/2010 [anexo] art. 209 n.º 2 (vigor 1900-01-01). A category B motorcycle meets at least one of a), b), c)
and also e): the maker indicates the diameter and proves that the section is the most critical one and that no other
section, if modified, could raise performance by more than 10 %. -/
def cumpre209n2 (a : Option Manga) (b : Option (List TuboAdmissao)) (c : Option CabecaCilindro) (e : Prova209e) : Prop :=
  ((∃ m, a = some m ∧ cumpre209a m) ∨ (∃ t, b = some t ∧ cumpre209b t) ∨ (∃ h, c = some h ∧ cumpre209c h)) ∧
  e.diametroIndicado = true ∧ e.provadaMaisCritica = true ∧ ∀ g ∈ e.ganhosOutrasSeccoes, g ≤ 10000

/-- Source: DL 86-A/2010 [anexo] art. 209 n.º 3 (vigor 1900-01-01). Removing the air filter must not raise the design speed
of the moped by more than 10 %. -/
def cumpre209n3 (velComFiltro velSemFiltro : Nat) : Prop := velSemFiltro * 100 ≤ velComFiltro * 110

/-- The 10 % of 209 n.º 3 implies the 5 km/h of n.º 1 exactly while the design speed is under
51 km/h (in tenths: `v < 510`); from 51 km/h the relative test is looser. -/
theorem filtro_mais_estrito_abaixo_de_51 (v : Nat) :
    (∀ w, cumpre209n3 v w → w ≤ v + 50) ↔ v < 510 := by
  unfold cumpre209n3
  constructor
  · intro h
    have := h (v * 110 / 100) (by omega)
    omega
  · intro h w hw; omega

/-- A category B motorcycle that already has 10 kW cannot gain over 10 % without passing the 11 kW of its category: from
there on only the absolute ceiling matters. -/
theorem tecto_absorve_os_dez_por_cento (m : Modificacao) (hB : m.categoria = .B) (hc : m.potCategoria = 11000)
    (hp : 10000 ≤ m.potAntes) (h : aumentoExcessivo m) : tectoExcedido m := by
  simp only [aumentoExcessivo, tectoExcedido, hB, hc] at *
  omega

/-- A transformation, and whether the requirements at stake (alone or together) are what prevents it. -/
structure Transformacao where
  efeito : Modificacao
  /-- possible without the requirements of 210 and 211, prevented by them -/
  impedidaPelasPrescricoes : Bool

/-- Source: DL 86-A/2010 [anexo] art. 210 n.º 1 (vigor 1900-01-01). The requirements of 210 and 211 bind only when they are
needed to prevent a transformation that raises speed (A) by over 5 km/h or power (B) by over 10 %. -/
def prescricoesObrigatorias (ts : List Transformacao) : Prop :=
  ∃ t ∈ ts, t.impedidaPelasPrescricoes = true ∧ aumentoExcessivo t.efeito

/-- Things that may narrow the exhaust system. -/
inductive Obstrucao
  | guiaDeValvulaQuatroTempos
  | outraArtificial
  deriving DecidableEq, Repr

/-- Electric or electronic speed limiter of a category A vehicle. Speeds in tenths of km/h. -/
structure LimitadorVelocidade where
  dadosFornecidosAosServicos : Bool
  velMaxima : Nat
  velComDispositivoModificadoOuDesactivado : Nat

/-- Device that changes the ignition advance. Power in W, advance in tenths of a degree. -/
structure DispositivoAvanco where
  potLigado : Nat
  potDesligado : Nat
  avancoNaMedicao : Int
  avancoDePotenciaMaxima : Int

/-- The engine facts that 210 looks at. -/
structure Motor210 where
  categoria : Categoria
  doisTempos : Bool
  juntaCabecaCmm : Option Nat
  juntaBaseCmm : Option Nat
  /-- at top dead centre the piston covers the inlet port outside the parts that coincide with the transfer duct -/
  emboloCobreAdmissao : Bool
  /-- at top dead centre the piston covers parts of the transfer duct that coincide with the inlet port -/
  emboloCobreParteTransferencia : Bool
  valvulaLaminaVibratoria : Bool
  desempenho : Nat
  desempenhoEmboloRodado180 : Nat
  obstrucoesEscape : List Obstrucao
  partesInternasSilenciosoInamoviveis : Bool
  elementoLimitaPlenaCarga : Bool
  limitadorVelocidade : Option LimitadorVelocidade
  cortaIgnicao : Bool
  corteAumentaConsumoOuHC : Bool
  dispositivoAvanco : Option DispositivoAvanco
  valvulaFixadaComPernosDeCorteOuEspeciais : Bool

/-- Source: DL 86-A/2010 [anexo] art. 210 n.º 2 (vigor 1900-01-01). Maximum thickness of the cylinder-head gasket after
assembly: 1,3 mm in mopeds, 1,6 mm in motorcycles. -/
def juntaCabecaMaxCmm : Categoria → Nat
  | .A => 130
  | .B => 160

/-- Source: DL 86-A/2010 [anexo] art. 210 n.º 11 e 12 (vigor 1900-01-01). With the device working, power stays within 10 % of
the power measured with it off; the advance is then set within 5º of the value specified for maximum power. -/
def avancoConforme (d : DispositivoAvanco) : Prop :=
  aMenosDe d.avancoNaMedicao d.avancoDePotenciaMaxima 50 ∧
  aMenosDe ((d.potLigado : Int) * 100) ((d.potDesligado : Int) * 100) ((d.potDesligado : Int) * 10)

/-- Source: DL 86-A/2010 [anexo] art. 210 n.º 2 a 13 (vigor 1900-01-01). The technical requirements: gaskets, piston, exhaust,
no element limiting full load, speed limiter whose defeat gains at most 10 %, ignition devices, reed valve fixing. -/
def prescricoes210 (m : Motor210) : Prop :=
  (∀ j, m.juntaCabecaCmm = some j → j ≤ juntaCabecaMaxCmm m.categoria) ∧
  (m.doisTempos = true → ∀ j, m.juntaBaseCmm = some j → j ≤ 50) ∧
  (m.doisTempos = true → m.emboloCobreAdmissao = false ∧
    (m.emboloCobreParteTransferencia = true → m.valvulaLaminaVibratoria = true)) ∧
  (m.doisTempos = true → m.desempenhoEmboloRodado180 ≤ m.desempenho) ∧
  Obstrucao.outraArtificial ∉ m.obstrucoesEscape ∧
  m.partesInternasSilenciosoInamoviveis = true ∧
  m.elementoLimitaPlenaCarga = false ∧
  (m.categoria = .A → ∀ l, m.limitadorVelocidade = some l → l.dadosFornecidosAosServicos = true ∧
    l.velComDispositivoModificadoOuDesactivado * 100 ≤ l.velMaxima * 110) ∧
  (m.cortaIgnicao = true → m.corteAumentaConsumoOuHC = false) ∧
  (∀ d, m.dispositivoAvanco = some d → avancoConforme d) ∧
  (m.valvulaLaminaVibratoria = true → m.valvulaFixadaComPernosDeCorteOuEspeciais = true)

/-- Source: DL 86-A/2010 [anexo] art. 210 n.º 1 (vigor 1900-01-01). Whole article: the category ceiling is never passed, and
the technical requirements are met whenever they are mandatory. -/
def cumpre210 (ts : List Transformacao) (m : Motor210) : Prop :=
  (∀ t ∈ ts, ¬ tectoExcedido t.efeito) ∧ (prescricoesObrigatorias ts → prescricoes210 m)

/-- The parts listed in 211 n.º 2 c), i) to xiv). The last item joins the electronic boards and the restricted section. -/
inductive Componente
  | silenciosoAdmissao | filtroAr | carburador | tuboAdmissao | cilindro | cabecaCilindro | carter | tuboEscape
  | catalisador | silencioso | orgaoMotorTransmissao | orgaoMovidoTransmissao | dispositivoElectronicoMotor
  | placaElectronica | seccaoRestringida
  deriving DecidableEq, Repr

/-- How the vehicle is built, where the list of 211 n.º 2 c) depends on it. -/
structure Construcao where
  tuboAdmissaoNumaSoPeca : Bool
  tuboEscapeSeparadoDoSilencioso : Bool
  catalisadorIntegradoNoSilencioso : Bool
  dispositivoElectronicoPodeSerAberto : Bool

/-- Source: DL 86-A/2010 [anexo] art. 211 n.º 2 c) (vigor 1900-01-01). Which original parts must be marked: all those listed,
but the intake tube only if not one piece with carburettor, cylinder or crankcase, the exhaust pipe only if separate from
the silencer, the catalyst only if not integrated in it, the electronic boards only if the device can be opened. -/
def marcacaoExigida (v : Construcao) : Componente → Bool
  | .tuboAdmissao => !v.tuboAdmissaoNumaSoPeca
  | .tuboEscape => v.tuboEscapeSeparadoDoSilencioso
  | .catalisador => !v.catalisadorIntegradoNoSilencioso
  | .placaElectronica => v.dispositivoElectronicoPodeSerAberto
  | _ => true

/-- A label: legible in normal use and not removable without being destroyed. -/
structure Etiqueta where
  legivelEmUsoNormal : Bool
  destacavelSemDestruicao : Bool

def Etiqueta.valida (e : Etiqueta) : Prop := e.legivelEmUsoNormal = true ∧ e.destacavelSemDestruicao = false

/-- A marking on a part. -/
structure Marcacao where
  duravelIndelevel : Bool
  codigoESimbolo : Bool
  etiqueta : Option Etiqueta
  alturaCmm : Nat
  facilmenteLegivel : Bool
  visivelSemDesmontagem : Bool
  localizacaoEInstrucoesIndicadas : Bool

/-- Source: DL 86-A/2010 [anexo] art. 211 n.º 2 b) (vigor 1900-01-01). Minimum height of the characters: 2,5 mm, except on the
exhaust pipe and the silencer, where it is the one fixed by capítulo X (a parameter). -/
def alturaMinimaCmm (alturaCapX : Nat) : Componente → Nat
  | .tuboEscape | .silencioso => alturaCapX
  | _ => 250

/-- Source: DL 86-A/2010 [anexo] art. 211 n.º 2 a) e b) (vigor 1900-01-01). A valid marking: durable code and symbol (a label
must stay legible and be destroyed if removed), high enough, and visible without dismantling or else the maker tells the
authorities where it is and how to open the bodywork. -/
def marcacaoValida (alturaCapX : Nat) (c : Componente) (m : Marcacao) : Prop :=
  m.duravelIndelevel = true ∧ m.codigoESimbolo = true ∧ (∀ e, m.etiqueta = some e → e.valida) ∧
  alturaMinimaCmm alturaCapX c ≤ m.alturaCmm ∧ m.facilmenteLegivel = true ∧
  (m.visivelSemDesmontagem = true ∨ m.localizacaoEInstrucoesIndicadas = true)

/-- The anti-tampering plate. -/
structure ChapaControlo where
  comprimentoMm : Nat
  larguraMm : Nat
  fixacaoDuravel : Bool
  localFacilmenteAcessivel : Bool
  destacavelSemDano : Bool
  nomeOuMarca : Bool
  letraCategoria : Bool
  dentesOuDiametroDosOrgaos : Bool
  codigosDasPecasMarcadas : Bool
  alturaCaracteresCmm : Nat
  facilmenteLegivel : Bool
  /-- follows the scheme of figure 1 of anexo XLVI -/
  esquemaDaFigura1 : Bool

/-- Source: DL 86-A/2010 [anexo] art. 211 n.º 3 e 4 (vigor 1900-01-01). The plate: at least 60 mm x 40 mm, durably fixed in an
accessible place, not removable intact, with the maker, the category letter, the teeth or diameter of the transmission
parts and the codes of the marked parts, in characters of at least 2,5 mm. -/
def chapaValida (c : ChapaControlo) : Prop :=
  60 ≤ c.comprimentoMm ∧ 40 ≤ c.larguraMm ∧ c.fixacaoDuravel = true ∧ c.localFacilmenteAcessivel = true ∧
  c.destacavelSemDano = false ∧ c.nomeOuMarca = true ∧ c.letraCategoria = true ∧
  c.dentesOuDiametroDosOrgaos = true ∧ c.codigosDasPecasMarcadas = true ∧ 250 ≤ c.alturaCaracteresCmm ∧
  c.facilmenteLegivel = true ∧ c.esquemaDaFigura1 = true

/-- A part that is not original. -/
inductive PecaNaoOrigem
  /-- approved variant of a listed part, sold by the vehicle maker -/
  | varianteDoFabricante
  /-- replacement silencer that is not original -/
  | silenciosoSubstituicao
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 211 n.º 5 (vigor 1900-01-01). Where the code of a non-original part goes: for a variant
sold by the vehicle maker, the plate or a valid sticker supplied with the part; for a replacement silencer, the sticker.
The marking also follows n.º 2 to 4 (`marcacaoValida`, `chapaValida`), given here as `marcacaoN2a4`. -/
def codigoNaoOrigemConforme (p : PecaNaoOrigem) (naChapa : Bool) (etiquetaFornecida : Option Etiqueta)
    (marcacaoN2a4 : Prop) : Prop :=
  marcacaoN2a4 ∧
  match p with
  | .varianteDoFabricante => naChapa = true ∨ ∃ e, etiquetaFornecida = some e ∧ e.valida
  | .silenciosoSubstituicao => ∃ e, etiquetaFornecida = some e ∧ e.valida

/-- Source: DL 86-A/2010 [anexo] art. 211 n.º 1 a 4 (vigor 1900-01-01). Vehicle as made: no transformation passes the category
ceiling and, when the requirements are mandatory, every listed part present is marked and the plate is valid. -/
def cumpre211 (ts : List Transformacao) (v : Construcao) (alturaCapX : Nat) (presentes : List Componente)
    (marca : Componente → Option Marcacao) (chapa : Option ChapaControlo) : Prop :=
  (∀ t ∈ ts, ¬ tectoExcedido t.efeito) ∧
  (prescricoesObrigatorias ts →
    (∀ c ∈ presentes, marcacaoExigida v c = true → ∃ m, marca c = some m ∧ marcacaoValida alturaCapX c m) ∧
    ∃ p, chapa = some p ∧ chapaValida p)

/-! ## Reference limits of radiation

Levels in thousandths of dB(µV/m), frequencies in kHz. -/

/-- `m ≤ lo + (hi - lo)·log(x/x0)/log(x1/x0)` for a line rising from `lo` at `x0` to `hi` at `x1`, in integers. -/
def sobRectaCrescente (x0 x1 : Nat) (lo hi : Int) (x : Nat) (m : Int) : Prop :=
  m ≤ lo ∨ x1 ^ (m - lo).toNat * x0 ^ (hi - lo).toNat ≤ x ^ (hi - lo).toNat * x0 ^ (m - lo).toNat

/-- `m ≤ lo + (hi - lo)·log(x1/x)/log(x1/x0)` for a line falling from `hi` at `x0` to `lo` at `x1`, in integers. -/
def sobRectaDecrescente (x0 x1 : Nat) (hi lo : Int) (x : Nat) (m : Int) : Prop :=
  m ≤ lo ∨ x1 ^ (m - lo).toNat * x ^ (hi - lo).toNat ≤ x1 ^ (hi - lo).toNat * x0 ^ (m - lo).toNat

instance (a b : Nat) (c d : Int) (x : Nat) (m : Int) : Decidable (sobRectaCrescente a b c d x m) :=
  inferInstanceAs (Decidable (_ ∨ _))
instance (a b : Nat) (c d : Int) (x : Nat) (m : Int) : Decidable (sobRectaDecrescente a b c d x m) :=
  inferInstanceAs (Decidable (_ ∨ _))

/-- A reference limit, by its values at 30 MHz, at 75 MHz and from 400 to 1000 MHz. -/
structure Curva where
  a30 : Int
  a75 : Int
  de400 : Int
  deriving DecidableEq, Repr

/-- The frequency is in the regulated range, 30 to 1000 MHz. -/
def naGama (f : Nat) : Prop := 30000 ≤ f ∧ f ≤ 1000000

instance (f : Nat) : Decidable (naGama f) := inferInstanceAs (Decidable (_ ∧ _))

/-- Level `m` does not exceed the reference limit `c` at frequency `f` (meant for `naGama f`). -/
def noLimite (c : Curva) (f : Nat) (m : Int) : Prop :=
  if f ≤ 75000 then
    if c.a75 < c.a30 then sobRectaDecrescente 30000 75000 c.a30 c.a75 f m else m ≤ c.a75
  else if f ≤ 400000 then sobRectaCrescente 75000 400000 c.a75 c.de400 f m
  else m ≤ c.de400

instance (c : Curva) (f : Nat) (m : Int) : Decidable (noLimite c f m) := by unfold noLimite; infer_instance

/-- The two test distances between vehicle and antenna. -/
inductive Distancia
  | dezMetros | tresMetros
  deriving DecidableEq, Repr

/-- Broadband or narrowband radiation. -/
inductive Banda
  | larga | estreita
  deriving DecidableEq, Repr

/-- The distance of the test, with its tolerance: 10,0 ± 0,2 m or 3,0 ± 0,05 m; `none` at any other distance. -/
def distanciaDeEnsaio (mm : Int) : Option Distancia :=
  if aMenosDe mm 10000 200 then some .dezMetros else if aMenosDe mm 3000 50 then some .tresMetros else none

/-- Source: DL 86-A/2010 [anexo] art. 220 n.º 2 a) e b) (vigor 1900-01-01). Broadband reference limit of the vehicle: at 10 m,
34 dB up to 75 MHz, 34 to 45 dB up to 400 MHz, 45 dB up to 1000 MHz; at 3 m, 44, 44 to 55, and 55 dB. -/
def limite220 : Distancia → Curva
  | .dezMetros => ⟨34000, 34000, 45000⟩
  | .tresMetros => ⟨44000, 44000, 55000⟩

/-- Source: DL 86-A/2010 [anexo] art. 221 n.º 2 a) e b) (vigor 1900-01-01). Narrowband reference limit of the vehicle: at 10 m,
24 dB up to 75 MHz, 24 to 35 dB up to 400 MHz, 35 dB up to 1000 MHz; at 3 m, 34, 34 to 45, and 45 dB. -/
def limite221 : Distancia → Curva
  | .dezMetros => ⟨24000, 24000, 35000⟩
  | .tresMetros => ⟨34000, 34000, 45000⟩

/-- Source: DL 86-A/2010 [anexo] art. 223 n.º 2 a) (vigor 1900-01-01). Broadband reference limit of the UT: 64 to 54 dB from 30
to 75 MHz, 54 to 65 dB from 75 to 400 MHz, 65 dB up to 1000 MHz. -/
def limite223 : Curva := ⟨64000, 54000, 65000⟩

/-- Source: DL 86-A/2010 [anexo] art. 224 n.º 2 a) (vigor 1900-01-01). Narrowband reference limit of the UT: 54 to 44 dB from 30
to 75 MHz, 44 to 55 dB from 75 to 400 MHz, 55 dB up to 1000 MHz. -/
def limite224 : Curva := ⟨54000, 44000, 55000⟩

/-- The vehicle limits by band. -/
def limiteVeiculo : Banda → Distancia → Curva
  | .larga => limite220
  | .estreita => limite221

/-- The UT limits by band. -/
def limiteUT : Banda → Curva
  | .larga => limite223
  | .estreita => limite224

/-- A reading: frequency (kHz) and level (thousandths of dB(µV/m)). -/
structure Leitura where
  f : Nat
  nivel : Int

/-- Every reading is at least `margem` below the limit. -/
def abaixoCom (margem : Int) (c : Curva) (ls : List Leitura) : Prop :=
  ∀ l ∈ ls, naGama l.f → noLimite c l.f (l.nivel + margem)

/-- Source: DL 86-A/2010 [anexo] art. 220 n.º 1 e 2 c) (vigor 1900-01-01). Type test of the vehicle, broadband: measured by the
method of secção II at one of the two distances, at least 2,0 dB below the reference limit for that distance. -/
def cumpre220 (metodoSeccaoII : Bool) (distMm : Int) (ls : List Leitura) : Prop :=
  metodoSeccaoII = true ∧ ∃ d, distanciaDeEnsaio distMm = some d ∧ abaixoCom 2000 (limite220 d) ls

/-- Source: DL 86-A/2010 [anexo] art. 221 n.º 1 e 2 c) (vigor 1900-01-01). Type test of the vehicle, narrowband: method of
secção III, at least 2,0 dB below the reference limit for the distance. -/
def cumpre221 (metodoSeccaoIII : Bool) (distMm : Int) (ls : List Leitura) : Prop :=
  metodoSeccaoIII = true ∧ ∃ d, distanciaDeEnsaio distMm = some d ∧ abaixoCom 2000 (limite221 d) ls

/-- Source: DL 86-A/2010 [anexo] art. 223 n.º 1 e 2 b) (vigor 1900-01-01). Type test of the UT, broadband: method of secção V, at
least 2,0 dB below the reference limit. -/
def cumpre223 (metodoSeccaoV : Bool) (ls : List Leitura) : Prop :=
  metodoSeccaoV = true ∧ abaixoCom 2000 limite223 ls

/-- Source: DL 86-A/2010 [anexo] art. 224 n.º 1 e 2 b) (vigor 1900-01-01). Type test of the UT, narrowband: method of secção VI,
at least 2,0 dB below the reference limit. -/
def cumpre224 (metodoSeccaoVI : Bool) (ls : List Leitura) : Prop :=
  metodoSeccaoVI = true ∧ abaixoCom 2000 limite224 ls

/-! ### The shape of the limits -/

theorem mul_pow_mono {x0 x1 : Nat} (h0 : 0 < x0) (h : x0 ≤ x1) {p q : Nat} {a k : Nat}
    (H : x1 ^ (a + k) * p ≤ q * x0 ^ (a + k)) : x1 ^ a * p ≤ q * x0 ^ a := by
  have hk : x0 ^ k ≤ x1 ^ k := Nat.pow_le_pow_left h k
  have hpos : 0 < x0 ^ k := Nat.pow_pos h0
  refine Nat.le_of_mul_le_mul_right (c := x0 ^ k) ?_ hpos
  calc x1 ^ a * p * x0 ^ k ≤ x1 ^ a * p * x1 ^ k := Nat.mul_le_mul_left _ hk
    _ = x1 ^ (a + k) * p := by rw [Nat.pow_add]; ac_rfl
    _ ≤ q * x0 ^ (a + k) := H
    _ = q * x0 ^ a * x0 ^ k := by rw [Nat.pow_add]; ac_rfl

theorem sobRectaDecrescente_mono {x0 x1 x : Nat} {hi lo m m' : Int} (h0 : 0 < x0) (h01 : x0 ≤ x1)
    (h : m' ≤ m) (H : sobRectaDecrescente x0 x1 hi lo x m) :
    sobRectaDecrescente x0 x1 hi lo x m' := by
  unfold sobRectaDecrescente at *
  by_cases h3 : m' ≤ lo
  · exact Or.inl h3
  · rcases H with H | H
    · omega
    · refine Or.inr ?_
      have e : (m - lo).toNat = (m' - lo).toNat + (m - m').toNat := by omega
      rw [e] at H
      exact mul_pow_mono h0 h01 H

theorem sobRectaCrescente_mono {x0 x1 x : Nat} {lo hi m m' : Int} (h0 : 0 < x0) (h01 : x0 ≤ x1)
    (h : m' ≤ m) (H : sobRectaCrescente x0 x1 lo hi x m) :
    sobRectaCrescente x0 x1 lo hi x m' := by
  unfold sobRectaCrescente at *
  by_cases h3 : m' ≤ lo
  · exact Or.inl h3
  · rcases H with H | H
    · omega
    · refine Or.inr ?_
      have e : (m - lo).toNat = (m' - lo).toNat + (m - m').toNat := by omega
      rw [e] at H
      exact mul_pow_mono h0 h01 H

/-- Being within a limit is inherited by every lower level. -/
theorem noLimite_mono {c : Curva} {f : Nat} {m m' : Int} (h : m' ≤ m) (H : noLimite c f m) : noLimite c f m' := by
  unfold noLimite at *
  split
  · rename_i h1
    rw [if_pos h1] at H
    split
    · rename_i h2
      rw [if_pos h2] at H
      exact sobRectaDecrescente_mono (by decide) (by decide) h H
    · rename_i h2
      rw [if_neg h2] at H; omega
  · rename_i h1
    rw [if_neg h1] at H
    split
    · rename_i h2
      rw [if_pos h2] at H
      exact sobRectaCrescente_mono (by decide) (by decide) h H
    · rename_i h2
      rw [if_neg h2] at H; omega

/-- On the rising line no level above the upper end is ever within the limit. -/
theorem sobRectaCrescente_le {x0 x1 x : Nat} {lo hi m : Int} (h0 : 0 < x0) (h01 : x0 < x1) (hx : x ≤ x1) (hl : lo ≤ hi)
    (H : sobRectaCrescente x0 x1 lo hi x m) : m ≤ hi := by
  apply Decidable.byContradiction
  intro hm
  rcases H with H | H
  · omega
  · have e : (m - lo).toNat = (hi - lo).toNat + ((m - hi).toNat - 1 + 1) := by omega
    rw [e] at H
    generalize (hi - lo).toNat = b at *
    generalize (m - hi).toNat - 1 = k at *
    have h1 : x ^ b ≤ x1 ^ b := Nat.pow_le_pow_left hx b
    have h2 : x0 ^ (k + 1) < x1 ^ (k + 1) := Nat.pow_lt_pow_left h01 (by omega)
    have h3 : 0 < x1 ^ b * x0 ^ b := Nat.mul_pos (Nat.pow_pos (by omega)) (Nat.pow_pos h0)
    have h4 : x1 ^ (b + (k + 1)) * x0 ^ b = x1 ^ b * x0 ^ b * x1 ^ (k + 1) := by rw [Nat.pow_add]; ac_rfl
    have h5 : x ^ b * x0 ^ (b + (k + 1)) ≤ x1 ^ b * x0 ^ b * x0 ^ (k + 1) := by
      rw [Nat.pow_add]
      calc x ^ b * (x0 ^ b * x0 ^ (k + 1)) ≤ x1 ^ b * (x0 ^ b * x0 ^ (k + 1)) := Nat.mul_le_mul_right _ h1
        _ = _ := by ac_rfl
    have h6 := Nat.mul_lt_mul_of_pos_left h2 h3
    omega

/-- At 75 MHz the rising line starts exactly at its lower stated value and at 400 MHz it ends exactly at its upper one, so
the three rows of 220, 221, 223 and 224 join without a step. -/
theorem subida_nos_extremos (lo hi m : Int) (h : lo ≤ hi) :
    (sobRectaCrescente 75000 400000 lo hi 75000 m ↔ m ≤ lo) ∧ (sobRectaCrescente 75000 400000 lo hi 400000 m ↔ m ≤ hi) := by
  refine ⟨⟨fun H => ?_, Or.inl⟩, ⟨sobRectaCrescente_le (by decide) (by decide) (by decide) h, fun H => ?_⟩⟩
  · rcases H with H | H
    · exact H
    · apply Decidable.byContradiction
      intro hm
      rw [Nat.mul_comm] at H
      have hp : 0 < 75000 ^ (hi - lo).toNat := Nat.pow_pos (by decide)
      have := Nat.le_of_mul_le_mul_left H hp
      have := Nat.pow_lt_pow_left (show 75000 < 400000 by decide) (n := (m - lo).toNat) (by omega)
      omega
  · by_cases hm : m ≤ lo
    · exact Or.inl hm
    · refine Or.inr ?_
      have e : (hi - lo).toNat = (m - lo).toNat + (hi - m).toNat := by omega
      rw [e, Nat.pow_add, Nat.pow_add]
      generalize (m - lo).toNat = a
      generalize (hi - m).toNat = k
      have hk : 75000 ^ k ≤ 400000 ^ k := Nat.pow_le_pow_left (by decide) k
      calc 400000 ^ a * (75000 ^ a * 75000 ^ k) = 400000 ^ a * 75000 ^ a * 75000 ^ k := by ac_rfl
        _ ≤ 400000 ^ a * 75000 ^ a * 400000 ^ k := Nat.mul_le_mul_left _ hk
        _ = _ := by ac_rfl

/-- The limit at 3 m is the limit at 10 m plus 10 dB at every frequency, in both bands. -/
theorem tres_metros_mais_10dB (b : Banda) (f : Nat) (m : Int) :
    noLimite (limiteVeiculo b .tresMetros) f (m + 10000) ↔ noLimite (limiteVeiculo b .dezMetros) f m := by
  cases b <;>
  · simp only [noLimite, limiteVeiculo, limite220, limite221, sobRectaCrescente]
    split
    · simp only [Int.lt_irrefl, if_false]; omega
    · split
      · refine or_congr (by omega) ?_
        first
          | rw [show (m + 10000 - 44000 : Int) = m - 34000 by omega]; exact Iff.rfl
          | rw [show (m + 10000 - 34000 : Int) = m - 24000 by omega]; exact Iff.rfl
      · omega

/-- The literal reading of "acrescido da diferença dos logaritmos das frequências": 34 dB plus `log10(f/75 MHz)` dB. -/
def acrescimoLiteral220 (f : Nat) (m : Int) : Prop :=
  m ≤ 34000 ∨ 10 ^ (m - 34000).toNat * 75000 ^ 1000 ≤ f ^ 1000

instance (f : Nat) (m : Int) : Decidable (acrescimoLiteral220 f m) := inferInstanceAs (Decidable (_ ∨ _))

/-- Read literally, the increase at 400 MHz is 0,727 dB (`log10 (400/75)`), not the 11 dB that
"de 34 a 45 dB" states; the joining line gives exactly 45 dB. -/
theorem acrescimoLiteral_nao_chega_a_45 :
    acrescimoLiteral220 400000 34726 ∧ ¬ acrescimoLiteral220 400000 34727 ∧
    noLimite (limite220 .dezMetros) 400000 45000 ∧ ¬ noLimite (limite220 .dezMetros) 400000 45001 := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-- `v` µV/m is within `n`/1000 of the field strength that corresponds to `dB`: `20·log10 v = dB` is `v^20 = 10^dB`. -/
def equivale (n v dB : Nat) : Bool :=
  decide ((1000 * v) ^ 20 ≤ (1000 + n) ^ 20 * 10 ^ dB) && decide ((1000 - n) ^ 20 * 10 ^ dB ≤ (1000 * v) ^ 20)

/-- The µV/m values printed in 220 and 221 match their dB values to 1,5 %, except the "546" that
220 n.º 2 b) twice gives for 55 dB: it is over 2,5 % off, and the nearest whole number is 562. -/
theorem valor546_errado :
    ([(50, 34), (180, 45), (160, 44), (16, 24), (56, 35)].all fun p => equivale 15 p.1 p.2) = true ∧
    equivale 25 546 55 = false ∧ 1123 ^ 20 < 2 ^ 20 * 10 ^ 55 ∧ 2 ^ 20 * 10 ^ 55 < 1125 ^ 20 := by
  decide +kernel

/-! ## Immunity -/

/-- A stretch of the frequency range with one field strength as reference (mV/m). -/
structure Troco where
  larguraKHz : Nat
  campoRef : Nat

def larguraTotal (ts : List Troco) : Nat := (ts.map (·.larguraKHz)).sum

/-- Source: DL 86-A/2010 [anexo] art. 222 n.º 2 a) (vigor 1900-01-01). Reference limit of vehicle immunity over 20 to 1000 MHz:
24 V/m r.m.s. in more than 90 % of the range and 20 V/m in all of it. -/
def perfilReferencia222 (ts : List Troco) : Prop :=
  larguraTotal ts = 980000 ∧ (∀ t ∈ ts, 20000 ≤ t.campoRef) ∧
  9 * larguraTotal ts < 10 * larguraTotal (ts.filter (fun t => decide (24000 ≤ t.campoRef)))

/-- A test level 25 % above the reference limit (222 and 225, n.º 2 b)). -/
def nivelHomologacao (ref : Nat) : Nat := ref * 125 / 100

/-- Source: DL 86-A/2010 [anexo] art. 222 n.º 1 e 2 b) (vigor 1900-01-01). Type test of vehicle immunity: with the method of
secção IV and the vehicle in the prescribed state, a field 25 % above the reference limit causes no degradation of direct
control perceptible to the driver or another road user. `degrada t e`: such degradation in stretch `t` at field `e`. -/
def cumpre222 (metodoSeccaoIV estadoPrescrito : Bool) (ts : List Troco) (degrada : Troco → Nat → Bool) : Prop :=
  metodoSeccaoIV = true ∧ estadoPrescrito = true ∧ perfilReferencia222 ts ∧
  ∀ t ∈ ts, degrada t (nivelHomologacao t.campoRef) = false

/-- The five test methods for the UT. -/
inductive MetodoUT
  | stripline150 | stripline800 | celulaTEM | injeccaoCorrente | campoLivre
  deriving DecidableEq, Repr

/-- Unit of the limit. -/
inductive Grandeza
  | campo_mVm | corrente_uA
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 225 n.º 2 a) (vigor 1900-01-01). Reference limit of UT immunity by method: 48 V/m (150 mm
stripline), 12 V/m (800 mm stripline), 60 V/m (TEM cell), 48 mA (current injection), 24 V/m (free field). -/
def limite225 : MetodoUT → Nat × Grandeza
  | .stripline150 => (48000, .campo_mVm)
  | .stripline800 => (12000, .campo_mVm)
  | .celulaTEM => (60000, .campo_mVm)
  | .injeccaoCorrente => (48000, .corrente_uA)
  | .campoLivre => (24000, .campo_mVm)

/-- Source: DL 86-A/2010 [anexo] art. 225 n.º 1 e 2 b) (vigor 1900-01-01). Type test of UT immunity by a method of secção VII: at
25 % above the limit of the method, no malfunction that could perceptibly affect direct control of the vehicle. -/
def cumpre225 (metodoSeccaoVII estadoPrescrito : Bool) (metodo : MetodoUT) (anomalia : Nat → Bool) : Prop :=
  metodoSeccaoVII = true ∧ estadoPrescrito = true ∧ anomalia (nivelHomologacao (limite225 metodo).1) = false

/-! ## Conformity of production -/

/-- Source: DL 86-A/2010 [anexo] art. 226 n.º 3 a) (vigor 1900-01-01). Radiation of a vehicle, component or UT taken from the
series: it conforms if no level is more than 2 dB above the reference limits of 220 n.º 2 a) and b) and 221 n.º 2 a) and b),
"consoante o caso". The article names no other limits. -/
def conformeRadiacao226 (b : Banda) (d : Distancia) (ls : List Leitura) : Prop :=
  abaixoCom (-2000) (limiteVeiculo b d) ls

/-- Source: DL 86-A/2010 [anexo] art. 226 n.º 3 b) (vigor 1900-01-01). Immunity of a vehicle, component or UT taken from the
series: no observable deterioration of direct control at any field up to 80 % of the limits of 222 n.º 2 a). -/
def conformeImunidade226 (estadoPrescrito : Bool) (ts : List Troco) (degrada : Troco → Nat → Bool) : Prop :=
  estadoPrescrito = true ∧ perfilReferencia222 ts ∧ ∀ t ∈ ts, ∀ e, e * 100 ≤ 80 * t.campoRef → degrada t e = false

/-- Source: DL 86-A/2010 [anexo] art. 226 n.º 3 (vigor 1900-01-01). The tests of a) and b) (with the rules of the other
Regulamento, `outroRegulamento`) apply only when the maker's own method does not satisfy the authority. -/
def conformidadeProducao (metodoFabricanteSatisfaz : Bool) (outroRegulamento radiacaoA imunidadeB : Prop) : Prop :=
  metodoFabricanteSatisfaz = false → outroRegulamento ∧ radiacaoA ∧ imunidadeB

/-- A vehicle that passes the type test also passes the production test at the same readings. -/
theorem veiculo_homologado_conforme (b : Banda) (d : Distancia) (ls : List Leitura)
    (h : abaixoCom 2000 (limiteVeiculo b d) ls) : conformeRadiacao226 b d ls :=
  fun l hl hg => noLimite_mono (by omega) (h l hl hg)

/-- The same holds for immunity when degradation, once it appears, persists at stronger fields: 80 % is under 125 %. -/
theorem imunidade_homologada_conforme (ts : List Troco) (degrada : Troco → Nat → Bool)
    (mono : ∀ t e e', e ≤ e' → degrada t e = true → degrada t e' = true)
    (h : cumpre222 true true ts degrada) : conformeImunidade226 true ts degrada := by
  refine ⟨rfl, h.2.2.1, fun t ht e he => ?_⟩
  have h1 := h.2.2.2 t ht
  cases hd : degrada t e with
  | false => rfl
  | true =>
    rw [mono t e _ (by unfold nivelHomologacao; omega) hd] at h1
    exact h1

/-- If a property holds at 0 and fails at `n`, it holds at some `k` and fails at `k + 1`. -/
theorem ultimo_verdadeiro {p : Nat → Prop} (h0 : p 0) : ∀ n, ¬ p n → ∃ k, p k ∧ ¬ p (k + 1)
  | 0, h => absurd h0 h
  | n + 1, h => by
    by_cases hn : p n
    · exact ⟨n, hn, h⟩
    · exact ultimo_verdadeiro h0 n hn

/-- Every level 10 dB or less above the 3 m vehicle limit is within the UT limit, at every frequency. -/
theorem limiteUT_acima (b : Banda) (f : Nat) (m : Int) (h : noLimite (limiteVeiculo b .tresMetros) f m) :
    noLimite (limiteUT b) f (m + 10000) := by
  cases b <;>
  · simp only [noLimite, limiteVeiculo, limiteUT, limite220, limite221, limite223, limite224, sobRectaCrescente,
      sobRectaDecrescente] at *
    split
    · rename_i h1
      simp only [h1, if_true, Int.lt_irrefl, if_false] at h
      rw [if_pos (by decide)]
      left; omega
    · rename_i h1
      rw [if_neg h1] at h
      split
      · rename_i h2
        rw [if_pos h2] at h
        rcases h with h | h
        · left; omega
        · right
          first
            | rw [show (m + 10000 - 54000 : Int) = m - 44000 by omega]; exact h
            | rw [show (m + 10000 - 44000 : Int) = m - 34000 by omega]; exact h
      · rename_i h2
        rw [if_neg h2] at h; omega

/-- 11,001 dB above its value at 75 MHz, the 3 m vehicle limit is exceeded at every frequency. -/
theorem limiteVeiculo_excedido (b : Banda) (f : Nat) :
    ¬ noLimite (limiteVeiculo b .tresMetros) f
      ((limiteVeiculo b .tresMetros).a75 + (11001 : Nat)) := by
  cases b <;>
  · simp only [noLimite, limiteVeiculo, limite220, limite221]
    split
    · simp only [Int.lt_irrefl, if_false]; omega
    · split
      · intro H
        have := sobRectaCrescente_le (by decide) (by decide) (by omega) (by decide) H
        omega
      · omega

/-- Finding on 226 n.º 3 a), "um veículo, componente ou UT pertencentes a uma série (...) nas alíneas a) e b) do n.º 2 do
artigo 220.º e a) e b) do n.º 2 do artigo 221.º". At every frequency and in both bands there is a level that a UT may have
when it passes the type test (2 dB under its own limit, 223 or 224) and that fails the production test at either distance,
since that test uses the vehicle limits, at least 10 dB lower. -/
theorem ut_homologada_pode_falhar_226 (b : Banda) (f : Nat) (hf : naGama f) :
    ∃ m, abaixoCom 2000 (limiteUT b) [⟨f, m⟩] ∧ ∀ d, ¬ conformeRadiacao226 b d [⟨f, m⟩] := by
  let c := limiteVeiculo b .tresMetros
  have h0 : noLimite c f (c.a75 + (0 : Nat)) := by
    cases b <;>
    · simp only [c, noLimite, limiteVeiculo, limite220, limite221, sobRectaCrescente]
      split
      · simp
      · split
        · left; simp
        · decide
  obtain ⟨k, hk, hk'⟩ := ultimo_verdadeiro (p := fun k => noLimite c f (c.a75 + (k : Nat))) h0 11001
    (limiteVeiculo_excedido b f)
  have e : (c.a75 + ((k + 1 : Nat) : Int)) = c.a75 + k + 1 := by omega
  rw [e] at hk'
  refine ⟨c.a75 + k + 2001, ?_, ?_⟩
  · intro l hl _
    simp only [List.mem_singleton] at hl
    subst hl
    exact noLimite_mono (by simp only; omega) (limiteUT_acima b f _ hk)
  · intro d H
    have H := H ⟨f, c.a75 + k + 2001⟩ (by simp) hf
    simp only at H
    cases d with
    | tresMetros => exact hk' (noLimite_mono (by omega) H)
    | dezMetros => exact hk' (noLimite_mono (by omega) ((tres_metros_mais_10dB b f _).mpr H))

/-- 226 n.º 3 a) writes the tolerance as "2 dB (25 %)". In field strength (µV/m), 25 % implies 2 dB but not the reverse: 2 dB
is 25,9 %, so a level 25,5 % over the limit passes one and fails the other. -/
theorem tolerancia_2dB_e_25_por_cento (v L : Nat) :
    (v * 100 ≤ 125 * L → v ^ 10 ≤ 10 * L ^ 10) ∧ (1255 ^ 10 ≤ 10 * 1000 ^ 10 ∧ ¬ 1255 * 100 ≤ 125 * 1000) := by
  refine ⟨fun h => ?_, by decide⟩
  have h1 := Nat.pow_le_pow_left h 10
  rw [Nat.mul_pow, Nat.mul_pow] at h1
  have h2 : 125 ^ 10 * L ^ 10 ≤ 10 * 100 ^ 10 * L ^ 10 := Nat.mul_le_mul_right _ (by decide)
  refine Nat.le_of_mul_le_mul_right (c := 100 ^ 10) ?_ (by decide)
  calc v ^ 10 * 100 ^ 10 ≤ 10 * 100 ^ 10 * L ^ 10 := Nat.le_trans h1 h2
    _ = _ := by ac_rfl

/-! ## Exceptions -/

/-- What is being approved. -/
inductive Objecto
  | veiculo | ut
  deriving DecidableEq, Repr

/-- Facts that 227 looks at. -/
structure Ficha227 where
  objecto : Objecto
  ignicaoPorCompressao : Bool
  /-- operating frequencies (Hz) of its electronic oscillators -/
  osciladoresHz : List Nat
  /-- has some sensitive electronic device -/
  dispositivoElectronicoSensivel : Bool
  /-- (UT) its functions are considered essential to direct control of the vehicle -/
  essencialAoControloDirecto : Bool

/-- The requirements of secção I, with the sections that carry out the tests. -/
inductive Exigencia
  | bandaLargaVeiculo220 | bandaEstreitaVeiculo221 | seccaoIII | imunidadeVeiculoSeccaoIV
  | bandaLargaUT223 | bandaEstreitaUT224 | imunidadeUT225
  deriving DecidableEq, Repr

/-- To which object each requirement is addressed by its own article or section. -/
def destinatario : Exigencia → Objecto
  | .bandaLargaVeiculo220 | .bandaEstreitaVeiculo221 | .seccaoIII | .imunidadeVeiculoSeccaoIV => .veiculo
  | .bandaLargaUT223 | .bandaEstreitaUT224 | .imunidadeUT225 => .ut

/-- No electronic oscillator operates above 9 kHz. -/
def semOsciladorAcimaDe9kHz (x : Ficha227) : Bool := x.osciladoresHz.all (fun h => decide (h ≤ 9000))

/-- Source: DL 86-A/2010 [anexo] art. 227 (vigor 1900-01-01). What is deemed met or waived: compression-ignition vehicles, 220
n.º 2; vehicles or UT without an oscillator above 9 kHz, 221 n.º 2 and secção III; vehicles without sensitive electronics,
the tests of secção IV; for UT not essential to direct control the immunity test is optional. -/
def dispensada (x : Ficha227) : Exigencia → Bool
  | .bandaLargaVeiculo220 => x.objecto == .veiculo && x.ignicaoPorCompressao
  | .bandaEstreitaVeiculo221 | .seccaoIII => semOsciladorAcimaDe9kHz x
  | .imunidadeVeiculoSeccaoIV => x.objecto == .veiculo && !x.dispositivoElectronicoSensivel
  | .imunidadeUT225 => x.objecto == .ut && !x.essencialAoControloDirecto
  | .bandaLargaUT223 | .bandaEstreitaUT224 => false

/-- Finding on 227 n.º 2, "os veículos ou as UT (...) são considerados como respeitando as disposições do n.º 2 do artigo
221.º e da secção III". Those rules address vehicles; the UT answers to 224 and secção VI. So for a UT the exception waives
nothing that applies to it, while the narrowband limit of 224 stays. -/
theorem isencao_da_UT_sem_objecto (x : Ficha227) (hu : x.objecto = .ut) :
    (∀ e, destinatario e = .ut → dispensada x e = true → e = .imunidadeUT225) ∧
    destinatario .bandaEstreitaUT224 = .ut ∧ dispensada x .bandaEstreitaUT224 = false ∧
    (∀ v : Ficha227, v.objecto = .veiculo → semOsciladorAcimaDe9kHz v = true →
      dispensada v .bandaEstreitaVeiculo221 = true) := by
  refine ⟨fun e h1 h2 => ?_, rfl, rfl, fun v _ h => h⟩
  cases e <;> simp_all [destinatario, dispensada]

/-! ## Presentation of results -/

/-- `leitura + 20·log10(120 kHz / B) ≤ x` (thousandths of dB; `B` in Hz), for `B ≤ 120 kHz`, in integers. -/
def corrigidaAteX (leitura : Int) (bHz : Nat) (x : Int) : Prop :=
  leitura ≤ x ∧ 120000 ^ 20000 ≤ 10 ^ (x - leitura).toNat * bHz ^ 20000

/-- Source: DL 86-A/2010 [anexo] art. 230 (vigor 1900-01-01). Broadband results of the vehicle in dB(µV/m) for 120 kHz. If the
real bandwidth `B` is slightly different, `20 log(120/B)` is added, with `B` below 120 kHz. `some P`: `P x` says that the
normalised result is at most `x`; `none`: the article gives no rule (above 120 kHz, or not "ligeiramente" different). -/
def resultado230 (leitura : Int) (bHz : Nat) (ligeiramenteDiferente : Bool) : Option (Int → Prop) :=
  if bHz = 120000 then some (fun x => leitura ≤ x)
  else if bHz < 120000 ∧ ligeiramenteDiferente = true then some (corrigidaAteX leitura bHz)
  else none

/-- Source: DL 86-A/2010 [anexo] art. 253 (vigor 1900-01-01). The same normalisation to 120 kHz for the broadband results of the
UT. -/
def resultado253 (leitura : Int) (bHz : Nat) (ligeiramenteDiferente : Bool) : Option (Int → Prop) :=
  resultado230 leitura bHz ligeiramenteDiferente

/-- The correction always raises the result: with a narrower band, a reading exactly at `x` is over `x` once normalised. -/
theorem correccao_agrava (leitura x : Int) (bHz : Nat) (h : bHz < 120000) (H : corrigidaAteX leitura bHz x) :
    leitura < x := by
  unfold corrigidaAteX at H
  generalize hn : 20000 = n at H
  have hlt := Nat.pow_lt_pow_left h (n := n) (by omega)
  apply Decidable.byContradiction
  intro hx
  rw [show (x - leitura).toNat = 0 by omega, Nat.pow_zero, Nat.one_mul] at H
  omega

/-! ## Test site and background noise -/

/-- An outdoor site for the vehicle tests. -/
structure ZonaVeiculo where
  horizontalEDesimpedida : Bool
  /-- radius free of reflecting surfaces, centred half-way between vehicle and antenna (mm) -/
  raioLivreMm : Nat
  /-- meets the conditions of figure 2 of anexo XLVIII -/
  cumpreFigura2 : Bool
  /-- equipment in the part shown in figure 1 (first kind of site) -/
  aparelhagemNaParteDaFigura1 : Bool
  /-- equipment outside the part shown in figure 2 (second kind of site) -/
  aparelhagemForaDaParteDaFigura2 : Bool

/-- Where the test takes place. `α` is the kind of outdoor site. -/
inductive Local (α : Type)
  | exterior (z : α)
  | fechado (correlacaoDemonstrada : Bool)

/-- A background reading taken with the source of interest removed. -/
structure Ruido where
  leitura : Leitura
  /-- intentional narrowband ambient emission, which the rule leaves out -/
  emissaoIntencionalBandaEstreita : Bool

/-- Background measured before and after the test. -/
structure RadiacaoFundo where
  antes : List Ruido
  depois : List Ruido
  /-- key removed or batteries disconnected after taking the vehicle away, or an equivalent measure -/
  semContributoDoVeiculo : Bool

/-- In both measurements every noise or foreign signal is at least 10 dB under the limit, intentional ones excepted. -/
def ruidoAbaixo (c : Curva) (r : RadiacaoFundo) : Prop :=
  r.antes ≠ [] ∧ r.depois ≠ [] ∧
  abaixoCom 10000 c ((r.antes.filter (!·.emissaoIntencionalBandaEstreita)).map (·.leitura)) ∧
  abaixoCom 10000 c ((r.depois.filter (!·.emissaoIntencionalBandaEstreita)).map (·.leitura))

/-- The site rules of 231 and 238, n.º 1 to 3: a clear horizontal circle of at least 30 m radius or the site of figure 2, with
the equipment placed accordingly; or a closed installation with proven correlation. Distance and height of the antenna
bind in every case. -/
def zonaVeiculoConforme (l : Local ZonaVeiculo) (distanciaEAlturaDaAntena : Bool) : Prop :=
  distanciaEAlturaDaAntena = true ∧
  match l with
  | .exterior z =>
      (z.horizontalEDesimpedida = true ∧ 30000 ≤ z.raioLivreMm ∧ z.aparelhagemNaParteDaFigura1 = true) ∨
      (z.cumpreFigura2 = true ∧ z.aparelhagemForaDaParteDaFigura2 = true)
  | .fechado correlacao => correlacao = true

/-- Source: DL 86-A/2010 [anexo] art. 231 (vigor 1900-01-01). Broadband test of the vehicle: valid site, and background noise
before and after at least 10 dB under the limits of 220 n.º 2 a) or b), intentional narrowband emissions excepted. -/
def condicoes231 (l : Local ZonaVeiculo) (distanciaEAlturaDaAntena : Bool) (d : Distancia) (r : RadiacaoFundo) : Prop :=
  zonaVeiculoConforme l distanciaEAlturaDaAntena ∧ r.semContributoDoVeiculo = true ∧ ruidoAbaixo (limite220 d) r

/-- Source: DL 86-A/2010 [anexo] art. 238 (vigor 1900-01-01). Narrowband test of the vehicle: valid site, and background noise
before and after at least 10 dB under the limits of 221 n.º 2 a) or b), intentional narrowband emissions excepted. -/
def condicoes238 (l : Local ZonaVeiculo) (distanciaEAlturaDaAntena : Bool) (d : Distancia) (r : RadiacaoFundo) : Prop :=
  zonaVeiculoConforme l distanciaEAlturaDaAntena ∧ r.semContributoDoVeiculo = true ∧ ruidoAbaixo (limite221 d) r

/-- An outdoor site for the UT tests. -/
structure ZonaUT where
  /-- conditions of CISPR publication 16, 2nd edition, as in figure 1 of anexo L -/
  cumpreCISPR16 : Bool
  aparelhagemForaDaZona : Bool

/-- The site rules of 254 n.º 1 to 3 and 261 n.º 1 to 4. -/
def zonaUTConforme (l : Local ZonaUT) (distanciaEAlturaDaAntena : Bool) : Prop :=
  distanciaEAlturaDaAntena = true ∧
  match l with
  | .exterior z => z.cumpreCISPR16 = true ∧ z.aparelhagemForaDaZona = true
  | .fechado correlacao => correlacao = true

/-- Source: DL 86-A/2010 [anexo] art. 254 (vigor 1900-01-01). Broadband test of the UT: CISPR site with the equipment outside it,
or closed installation with proven correlation; background noise before and after at least 10 dB under the limits of 223
n.º 2 a), intentional narrowband emissions excepted. -/
def condicoes254 (l : Local ZonaUT) (distanciaEAlturaDaAntena : Bool) (r : RadiacaoFundo) : Prop :=
  zonaUTConforme l distanciaEAlturaDaAntena ∧ ruidoAbaixo limite223 r

/-- Source: DL 86-A/2010 [anexo] art. 261 (vigor 1900-01-01). Narrowband test of the UT: the same site rules; background noise
before and after at least 10 dB under the limits of 224 n.º 2 a), intentional narrowband emissions excepted. -/
def condicoes261 (l : Local ZonaUT) (distanciaEAlturaDaAntena : Bool) (r : RadiacaoFundo) : Prop :=
  zonaUTConforme l distanciaEAlturaDaAntena ∧ ruidoAbaixo limite224 r

/-! ## Frequency bands of the narrowband tests -/

/-- The 11 bands (kHz) listed, with the same limits, in 241 n.º 2 and 264 n.º 1. -/
def bandas : List (Nat × Nat) :=
  [(30000, 45000), (45000, 80000), (80000, 130000), (130000, 170000), (170000, 225000), (225000, 300000),
   (300000, 400000), (400000, 525000), (525000, 700000), (700000, 850000), (850000, 1000000)]

/-- Narrowband campaign: the first sweep, and per band the frequency of the full test with its level. -/
structure Campanha where
  /-- levels found in the first test; those in a band are the readings with frequency in it -/
  primeiroEnsaio : List Leitura
  ensaio : Nat × Nat → Option Leitura

/-- The band is settled by the first test: it was swept there and every reading is `margem` or more under the limit. -/
def dispensaEnsaioCompleto (margem : Int) (c : Curva) (k : Campanha) (b : Nat × Nat) : Prop :=
  (∃ l ∈ k.primeiroEnsaio, b.1 ≤ l.f ∧ l.f ≤ b.2) ∧
  abaixoCom margem c (k.primeiroEnsaio.filter fun l => decide (b.1 ≤ l.f) && decide (l.f ≤ b.2))

/-- The full test of the band: at its highest frequency, 2,0 dB or more under the limit. -/
def ensaioDaBandaConforme (c : Curva) (k : Campanha) (b : Nat × Nat) : Prop :=
  ∃ l, k.ensaio b = some l ∧ l.f = b.2 ∧ noLimite c l.f (l.nivel + 2000)

/-- Meets the required limits over the whole range if it does so in each of the 11 bands. -/
def respeitaGamaCompleta (margemPrimeiroEnsaio : Int) (c : Curva) (k : Campanha) : Prop :=
  ∀ b ∈ bandas, ensaioDaBandaConforme c k b ∨ dispensaEnsaioCompleto margemPrimeiroEnsaio c k b

/-- 10 bel, as 241 n.º 3 is printed. -/
def dezB : Int := 100000

/-- 10 decibel, as in 264 n.º 2. -/
def dezdB : Int := 10000

/-- Source: DL 86-A/2010 [anexo] art. 241 (vigor 1900-01-01). Narrowband test of the vehicle: the required limit is met in each of
the 11 bands at the highest frequency; a band needs no full test if the first one is at least "10 B" under the reference
limit (`margem`: `dezB` as printed, `dezdB` if read as decibel). -/
def respeita241 (margem : Int) (d : Distancia) (k : Campanha) : Prop := respeitaGamaCompleta margem (limite221 d) k

/-- Source: DL 86-A/2010 [anexo] art. 264 (vigor 1900-01-01). Narrowband test of the UT: the same 11 bands; a band needs no full
test if the first one is at least 10 dB under the reference limit. -/
def respeita264 (k : Campanha) : Prop := respeitaGamaCompleta dezdB limite224 k

/-- The bands leave no gap between 30 and 1000 MHz, and share only their end points. -/
theorem bandas_cobrem_a_gama (f : Nat) (hf : naGama f) :
    (∃ b ∈ bandas, b.1 ≤ f ∧ f ≤ b.2) ∧
    ∀ b ∈ bandas, ∀ b' ∈ bandas, b.1 < f → f < b.2 → b'.1 ≤ f → f ≤ b'.2 → b = b' := by
  unfold naGama at hf
  constructor
  · simp only [bandas, List.mem_cons, List.not_mem_nil, or_false, exists_eq_or_imp, exists_eq_left]
    omega
  · intro b hb b' hb' h1 h2 h3 h4
    simp only [bandas, List.mem_cons, List.not_mem_nil, or_false] at hb hb'
    rcases hb with h | h | h | h | h | h | h | h | h | h | h <;>
    rcases hb' with h' | h' | h' | h' | h' | h' | h' | h' | h' | h' | h' <;>
    subst h <;> subst h' <;> first | rfl | (exfalso; simp only at *; omega)

/-- Because only the top frequency of each band is tested, a vehicle over the limit elsewhere in the band still "respeita os
limites requeridos na gama completa": the verdict does not depend on the first sweep. -/
theorem pico_dentro_da_banda_nao_conta (margem : Int) (c : Curva) (k : Campanha) (pico : Leitura)
    (h : ∀ b ∈ bandas, ensaioDaBandaConforme c k b) :
    respeitaGamaCompleta margem c { k with primeiroEnsaio := pico :: k.primeiroEnsaio } :=
  fun b hb => Or.inl (h b hb)

/-- No reading within a vehicle narrowband limit exceeds 45 dB. -/
theorem limite221_maximo (d : Distancia) (f : Nat) (m : Int) (h : noLimite (limite221 d) f m) : m ≤ 45000 := by
  cases d <;>
  · simp only [noLimite, limite221] at h
    split at h
    · simp only [Int.lt_irrefl, if_false] at h; omega
    · split at h
      · have := sobRectaCrescente_le (by decide) (by decide) (by omega) (by decide) h
        omega
      · omega

/-- Finding on 241 n.º 3, "inferior em, pelo menos, 10 B ao limite de referência". Taken as printed (10 bel = 100 dB), the first
test would have to read -55 dB(µV/m) or less at every frequency and distance, while 238 n.º 4 accepts background noise of
14 dB(µV/m) at all of them: the shortcut could not be used. 264 n.º 2, the same rule for the UT, says 10 dB. -/
theorem dezBel_inatingivel (d : Distancia) (f : Nat) :
    (∀ m, noLimite (limite221 d) f (m + dezB) → m ≤ -55000) ∧ noLimite (limite221 d) f (14000 + 10000) := by
  refine ⟨fun m h => ?_, ?_⟩
  · have := limite221_maximo d f _ h
    unfold dezB at this; omega
  · cases d <;>
    · unfold noLimite limite221 sobRectaCrescente sobRectaDecrescente
      dsimp only
      split <;> (try split) <;> (try split) <;> first | omega | (left; omega)

/-! ## Immunity test of the vehicle -/

/-- The two kinds of field generator. -/
inductive TipoGerador
  | antenas
  /-- transmission line system -/
  | slt
  deriving DecidableEq, Repr

/-- Closed installation forming an electromagnetic barrier. Distances in mm from the radiating elements. -/
structure Blindagem where
  distMaterialAbsorventeMm : Nat
  distParedeMm : Nat

/-- Field generator and its position. Lengths in mm. -/
structure Gerador where
  tipo : TipoGerador
  atingeCampoNoPontoDeReferencia : Bool
  polarizaHorizontal : Bool
  polarizaVertical : Bool
  alturaCentroDeFaseMm : Nat
  elementoRadianteAoPlanoMm : Nat
  distanciaAoVeiculoMm : Nat
  blindagem : Option Blindagem
  absorventeEntreGeradorEVeiculo : Bool
  noPlanoLongitudinalMedio : Bool
  /-- smallest distance from a part of the SLT to a part of the vehicle, the supporting plane left out -/
  distMinimaSLTMm : Nat
  acimaDoVeiculo : Bool
  comprimentoCobertoMm : Nat
  comprimentoVeiculoMm : Nat

/-- Source: DL 86-A/2010 [anexo] art. 246 (vigor 1900-01-01). Field generator: reaches the field at the reference point; can be
polarised both ways from 20 to 1000 MHz; antenna phase centre at 1,5 m or more and radiating elements at 0,25 m or more over
the plane; 1 to 5 m from the vehicle; in a closed installation, 0,5 m from absorbers and 1,5 m from the wall; no absorber in
between; on the median plane; SLT at 0,5 m or more from the vehicle; if above it, covering at least 75 % of its length. -/
def cumpre246 (g : Gerador) : Prop :=
  g.atingeCampoNoPontoDeReferencia = true ∧ g.polarizaHorizontal = true ∧ g.polarizaVertical = true ∧
  (g.tipo = .antenas → 1500 ≤ g.alturaCentroDeFaseMm ∧ 250 ≤ g.elementoRadianteAoPlanoMm) ∧
  (1000 ≤ g.distanciaAoVeiculoMm ∧ g.distanciaAoVeiculoMm ≤ 5000) ∧
  (∀ b, g.blindagem = some b → 500 ≤ b.distMaterialAbsorventeMm ∧ 1500 ≤ b.distParedeMm ∧
    g.absorventeEntreGeradorEVeiculo = false) ∧
  g.noPlanoLongitudinalMedio = true ∧
  (g.tipo = .slt → 500 ≤ g.distMinimaSLTMm) ∧
  (g.acimaDoVeiculo = true → 75 * g.comprimentoVeiculoMm ≤ 100 * g.comprimentoCobertoMm)

/-- The 12 frequencies of 248 n.º 1 b), in kHz. -/
def frequencias248 : List Nat :=
  [27000, 45000, 65000, 90000, 150000, 180000, 220000, 300000, 450000, 600000, 750000, 900000]

/-- Polarisation modes of 246 n.º 1 c). -/
inductive Polarizacao
  | horizontal | vertical
  deriving DecidableEq, Repr

/-- One exposure. -/
structure Exposicao where
  f : Nat
  duracaoMs : Nat
  polarizacao : Polarizacao

/-- Source: DL 86-A/2010 [anexo] art. 248 n.º 1 (vigor 1900-01-01). The programme is complete: each of the 12 frequencies (± 10 %)
is applied for 2 s (± 10 %) in the one polarisation mode the maker and the technical service agreed for it. -/
def programa248 (acordada : Nat → Polarizacao) (es : List Exposicao) : Prop :=
  ∀ f0 ∈ frequencias248, ∃ e ∈ es, aMenosDe ((e.f : Int) * 10) ((f0 : Int) * 10) f0 ∧
    1800 ≤ e.duracaoMs ∧ e.duracaoMs ≤ 2200 ∧ e.polarizacao = acordada f0

/-- What is observed during the test, and the check of any failure. -/
structure Observacao where
  soAparelhosPrevistos : Bool
  velocidadeRodasAnormal : Bool
  sinaisQueInduzemEmErro : Bool
  outraDegradacaoDoControlo : Bool

/-- Outcome of the immunity test. -/
inductive Resultado248
  | cumpre
  /-- not met: it must be verified that the failures arose in normal conditions and not from stray fields -/
  | verificarAvarias
  /-- observed with equipment other than that allowed by n.º 2 b) -/
  | observacaoInvalida
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 248 n.º 2 e 3 (vigor 1900-01-01). The vehicle passes if the driving wheels show no abnormal
change of speed, there is no sign that could mislead other road users and nothing else degrades direct control; otherwise
the origin of the failures must be verified. Only the observation equipment the article refers to may be used. -/
def resultado248 (o : Observacao) : Resultado248 :=
  if !o.soAparelhosPrevistos then .observacaoInvalida
  else if !o.velocidadeRodasAnormal && !o.sinaisQueInduzemEmErro && !o.outraDegradacaoDoControlo then .cumpre
  else .verificarAvarias

/-- Numbered paragraphs of some cited articles, each with how many alíneas it has, as printed in the DB: 207 has no numbered
paragraph (its categories are in alínea c)); 246 n.º 1 has a) to c), the polarisation being in c); 267 has two paragraphs
without alíneas. Not a citation of their content. -/
def paragrafos : Nat → List (Nat × Nat)
  | 246 => [(1, 3), (2, 2), (3, 2), (4, 3)]
  | 267 => [(1, 0), (2, 0)]
  | _ => []

/-- Paragraph `n` of article `a` exists and, if `al > 0`, has an `al`-th alínea. -/
def existe (a n al : Nat) : Bool := (paragrafos a).any fun p => p.1 == n && decide (al ≤ p.2)

/-- Finding on 209 n.º 2 ("tal como definidas no n.º 3 do artigo 207.º") and 248 n.º 1 c)
("definidos na alínea c) do n.º 1 do artigo 267.º"): neither numbering exists in the text. The
categories are in 207 c) and the polarisation modes in 246 n.º 1 c). -/
theorem remissoes_sem_destino : existe 207 3 0 = false ∧ existe 267 1 3 = false ∧ existe 246 1 3 = true := by decide

/-! ## State of the UT under test -/

/-- Supply of the UT, in mV. -/
structure Alimentacao where
  nominal : Nat
  tensao : Nat
  ondulacao : Nat
  mantidaConstante : Bool

/-- Constant voltage within ± 10 % of the nominal one, ripple at most 1,5 % of it. -/
def alimentacaoConforme (a : Alimentacao) : Prop :=
  a.mantidaConstante = true ∧ aMenosDe ((a.tensao : Int) * 10) ((a.nominal : Int) * 10) a.nominal ∧
  a.ondulacao * 1000 ≤ 15 * a.nominal

/-- A part of the UT or of its cabling on the bench. -/
structure Parte where
  /-- meant to be electrically connected to the metal bodywork -/
  destinadaACarrocaria : Bool
  sobreAPlacaELigada : Bool
  apoioIsolante : Bool
  alturaSobrePlacaMm : Nat

/-- Parts meant for the bodywork lie on the ground plate, connected to it; the others on insulating supports between `lo`
and `hi` mm above it. -/
def parteConforme (lo hi : Nat) (p : Parte) : Prop :=
  if p.destinadaACarrocaria then p.sobreAPlacaELigada = true
  else p.apoioIsolante = true ∧ lo ≤ p.alturaSobrePlacaMm ∧ p.alturaSobrePlacaMm ≤ hi

/-- The ground plate. -/
structure PlacaMassa where
  metalica : Bool
  espessuraCmm : Nat
  dimensaoSuficiente : Bool
  ligadaATerra : Bool
  alturaSoloMm : Nat
  paralelaAoSolo : Bool

/-- Bench set-up of the radiation tests (255, 262). -/
structure BancadaRadiacao where
  funcionamentoNormal : Bool
  achover : Bool
  /-- minutes since the rain stopped; `none` if there was none -/
  minutosDesdeChuva : Option Nat
  partes : List Parte
  placa : PlacaMassa
  prontaELigada : Bool
  cabosParalelosAoBordo : Bool
  distCabosAoBordoMm : Nat
  terraConformeFabricante : Bool
  outraLigacaoATerra : Bool
  distOutrosCondutoresMm : Nat
  /-- substitute on-board supply with 5 mm² conductors and insulation y -/
  redeSubstituicao5mm2 : Bool
  alimentacao : Alimentacao
  variosElementos : Bool
  feixeDoVeiculo : Bool
  feixesProximosDaPratica : Bool
  /-- equipment needed for operation but not to be included in the measurement -/
  equipamentoAuxiliar : Bool
  parteDoAuxiliarTidaEmConta : Bool

/-- What 255 and 262 have in common. -/
def bancadaComum (b : BancadaRadiacao) : Prop :=
  b.funcionamentoNormal = true ∧ b.achover = false ∧ (∀ t, b.minutosDesdeChuva = some t → 10 ≤ t) ∧
  (∀ p ∈ b.partes, parteConforme 50 60 p) ∧
  (b.placa.metalica = true ∧ 25 ≤ b.placa.espessuraCmm ∧ b.placa.dimensaoSuficiente = true ∧
    b.placa.ligadaATerra = true ∧ aMenosDe b.placa.alturaSoloMm 1000 100 ∧ b.placa.paralelaAoSolo = true) ∧
  b.prontaELigada = true ∧ b.cabosParalelosAoBordo = true ∧ b.distCabosAoBordoMm ≤ 100 ∧
  b.terraConformeFabricante = true ∧ b.outraLigacaoATerra = false ∧ 1000 ≤ b.distOutrosCondutoresMm ∧
  b.redeSubstituicao5mm2 = true ∧ alimentacaoConforme b.alimentacao ∧
  (b.equipamentoAuxiliar = true → b.parteDoAuxiliarTidaEmConta = true)

/-- Source: DL 86-A/2010 [anexo] art. 255 (vigor 1900-01-01). Broadband test of the UT: normal operation; no rain nor the first ten
minutes after it; supports 50 to 60 mm over a plate of at least 0,25 mm at 1,0 ± 0,1 m; supply cables within 100 mm of the
edge; 1,0 m from other conductors; voltage ± 10 %, ripple 1,5 %; several elements must be joined by the vehicle's harness,
as close to practice as possible. Real loads are only a preference. -/
def cumpre255 (b : BancadaRadiacao) : Prop :=
  bancadaComum b ∧ (b.variosElementos = true → b.feixeDoVeiculo = true ∧ b.feixesProximosDaPratica = true)

/-- Source: DL 86-A/2010 [anexo] art. 262 (vigor 1900-01-01). Narrowband test of the UT: the same set-up, but the vehicle's harness
is only a preference ("preferencialmente"); the harness used must still be as close to practice as possible. -/
def cumpre262 (b : BancadaRadiacao) : Prop :=
  bancadaComum b ∧ (b.variosElementos = true → b.feixesProximosDaPratica = true)

/-- A bench valid for the broadband test is valid for the narrowband one. -/
theorem bancada255_serve_para_262 (b : BancadaRadiacao) (h : cumpre255 b) : cumpre262 b :=
  ⟨h.1, fun hv => (h.2 hv).2⟩

/-- The two readings of the TEM exception of 268 n.º 3 c). -/
inductive Leitura268
  /-- the exception closes the rule on the plate: in a TEM cell its height over the floor is free -/
  | dispensaAlturaDaPlaca
  /-- the exception opens the rule on the UT: in a TEM cell the 1,0 m to other structures is not required -/
  | dispensaDistancia
  deriving DecidableEq, Repr

/-- Bench set-up of the immunity tests (268). -/
structure BancadaImunidade where
  celulaTEM : Bool
  funcionamentoNormal : Bool
  partes : List Parte
  placa : PlacaMassa
  distOutrasEstruturasMm : Nat
  /-- line impedance stabilisation network: inductance in µH, connected to the plate -/
  reilMicroH : Nat
  reilLigadaAPlaca : Bool
  alimentacao : Alimentacao
  /-- distances (mm) from the reference point, during calibration, of the other equipment needed -/
  distOutrosAparelhosMm : List Nat
  mesmoGeradorEDisposicaoDaCalibracao : Bool

/-- The separate rules of 268. -/
inductive Regra268
  | estado | apoios | placa | alturaDaPlaca | distancia | alimentacao | outrosAparelhos | reprodutibilidade
  deriving DecidableEq, Repr

/-- Source: DL 86-A/2010 [anexo] art. 268 n.º 1 a 7 (vigor 1900-01-01). Each rule: normal operation; supports 50 ± 10 mm over the
plate; plate of at least 0,25 mm (not in a TEM cell), large enough and earthed; plate at 1,0 ± 0,1 m; 1,0 m from other
conducting structures; REIL of 50 µH, voltage ± 10 %, ripple 1,5 %; other equipment 1 m from the reference point in
calibration; same generator and layout as in calibration. -/
def satisfaz268 (l : Leitura268) (b : BancadaImunidade) : Regra268 → Prop
  | .estado => b.funcionamentoNormal = true
  | .apoios => ∀ p ∈ b.partes, parteConforme 40 60 p
  | .placa => b.placa.metalica = true ∧ (b.celulaTEM = false → 25 ≤ b.placa.espessuraCmm) ∧
      b.placa.dimensaoSuficiente = true ∧ b.placa.ligadaATerra = true
  | .alturaDaPlaca => (b.celulaTEM = true ∧ l = .dispensaAlturaDaPlaca) ∨
      (aMenosDe b.placa.alturaSoloMm 1000 100 ∧ b.placa.paralelaAoSolo = true)
  | .distancia => (b.celulaTEM = true ∧ l = .dispensaDistancia) ∨ 1000 ≤ b.distOutrasEstruturasMm
  | .alimentacao => b.reilMicroH = 50 ∧ b.reilLigadaAPlaca = true ∧ alimentacaoConforme b.alimentacao
  | .outrosAparelhos => ∀ x ∈ b.distOutrosAparelhosMm, 1000 ≤ x
  | .reprodutibilidade => b.mesmoGeradorEDisposicaoDaCalibracao = true

/-- Source: DL 86-A/2010 [anexo] art. 268 n.º 1 (vigor 1900-01-01). All the rules of the article are met, save those for which the
specific test method provides otherwise. -/
def cumpre268 (l : Leitura268) (metodoPreveOContrario : Regra268 → Bool) (b : BancadaImunidade) : Prop :=
  ∀ r, metodoPreveOContrario r = false → satisfaz268 l b r

/-- The two readings of the TEM exception part only inside a TEM cell; there, a UT under 1,0 m from the cell walls fails one
reading whatever the height of the plate. -/
theorem leituras268 (b : BancadaImunidade) :
    (b.celulaTEM = false → ∀ r, satisfaz268 .dispensaAlturaDaPlaca b r ↔ satisfaz268 .dispensaDistancia b r) ∧
    (b.celulaTEM = true → b.distOutrasEstruturasMm < 1000 →
      satisfaz268 .dispensaDistancia b .distancia ∧ ¬ satisfaz268 .dispensaAlturaDaPlaca b .distancia) := by
  refine ⟨fun h r => ?_, fun h hd => ?_⟩
  · cases r <;> simp [satisfaz268, h]
  · simp [satisfaz268, h]; omega

end Law.Acts.DL_86_A_2010.P004
