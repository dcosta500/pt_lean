import Law.Civil.GeralObrigacoes

/-!
# Portaria n.º 1532/2008, technical regulation on fire safety in buildings, articles 175 to 235: batch 005

## Formalized (all of ctx `anexo`)
175, 176 (fixed extinguishing systems with agents other than water), 179 (water curtains), 180 (carbon monoxide),
186, 187, 188 (drainage of extinguishing water), 192 (aviation lights), 195 (changes of use, temporary decoration),
201 (safety records), 206 (training), 209, 210, 211 (storage rooms, condominium rooms and covered parking in housing),
214, 215, 216, 217, 219 (car parks), 229, 230, 231, 234, 235 (hospitals and homes for the elderly).

## Modelling choices
* Each article becomes a predicate `conformeN` on a structure that holds the facts the article looks at. Matters of
  judgment ("local adequado", "posição dominante", "devidamente justificado") are `Bool` fields.
* Integer units: power in W, areas in dm² (1 m² = 100 dm²), lengths in cm unless the field name says mm, flows in
  l/min, volumes in litres (or as the field name says), widths of evacuation paths in whole UP ("unidades de passagem").
* A fire resistance class is `Resist` (letters R, E, I, minutes, self-closing C). "EI ou REI" is the requirement EI,
  which a REI element meets. A reaction-to-fire class is `Reacao`; the family (walls, floors, linear pipes) follows
  from the element that is judged and is not part of the type.
* Provisions that only permit ("podem") are predicates of what is permitted, not duties.
* Requirements that come from other articles and that are not repeated in the text (articles 4, 5, 16, 59, 104, 172,
  173 of the same regulation; article 11 of DL 220/2008) are either `Bool` inputs or written out where short.

## Readings
* 175 n.º 2 compares electrical power with 250 kW and gas power with 70 kW separately, as written; nothing adds them.
  So a kitchen with 250 kW electric and 70 kW gas is below both (`cozinha_mista`). Article 11 n.º 3 of DL 220/2008 uses
  the same two separate figures.
* 176 n.º 8 b), c): where the agent calls for a delay, the delay must be long enough to clear the room ("para garantir a
  prévia evacuação") and at most 60 seconds. A room that takes longer to clear cannot use such an agent
  (`evacuacao_acima_de_60s`).
* 180 n.º 1: "valores médios durante oito horas" is every window of 480 consecutive minutes.
* 186 n.º 3 does not say "ou fracção", unlike 188 n.º 3. The main definition rounds up (no drain serves more than 40
  vehicles); `ralosPorBaixo` counts only complete groups of 40, with one drain in any case because n.º 1 requires drains.
  `ralos_leituras` gives the exact cases in which they differ.
* 188 n.ºs 2 and 3 are both total capacities of the pits that serve the buried floors.
* 201 n.º 2 does not say from when the 10 years run; they are counted from the date of the record, under article 279 c)
  of the Civil Code.
* 206 n.º 3 counts the 60 days from "entrada ao serviço". Residents and users of alíneas d) and f) do not enter any
  service; for them the day of entry is read as the day they start to occupy or use the space.
* 206 n.º 2 says the actions "podem consistir em" three kinds. Only the awareness sessions "devem cobrir o universo dos
  destinatários"; the other two are encoded by the people they are meant for.
* 209 n.º 7: a point in "impasse" has the 15 m limit even if the group has several exits; so does a group with one exit.
* 214 n.º 4 b): "mais de 50 m [...] ou mais de 100 m" is read distributively, each distance for its own group of uses.
  The literal disjunction, which is satisfied by one of the two, is `Leitura214.literal`; `leitura_literal_escola` shows
  why it is not adopted.
* 217 n.º 4: see the finding. The adopted reading is "not worse than A2_L-s1,d0".
* 217 n.º 5: "construídas" (feminine) refers to the pipes, so the pipes are of class A1; in n.º 6 "construídos" refers to
  the ducts. The filling of n.º 5 is of class A1 as well.
* 219 n.º 2: the kerb is raised "0,08 m", taken as exactly 80 mm.
* 231 n.º 2: "com área superior a 200 m2" may qualify only the neonatal spaces or also the places of n.º 1; both are in
  `Leitura231`.
* 234 n.º 2 uses article 16, where the time grade belongs to the classes P or PH; cables embedded or in their own duct
  satisfy article 16 without a grade.

## Findings
* `fossa_area_inerte`: depends on the reading. Art. 188 n.º 2 sizes the pits for the flows of
  art. 186 n.º 2 «durante o período de uma hora», and the fixed «valor mínimo de 500 l/min» alone
  gives 30 m³. N.º 3 asks, «Sem prejuízo do mencionado no número anterior», for «0,5 m3 por cada
  1 000 m2 ou fracção do maior compartimento corta-fogo». No provision says whether the two
  capacities add up.
  - n.º 3 is a separate minimum and the larger one counts: up to 60 000 m² it never asks for more
    than n.º 2. The two minimums are compatible, and n.º 3 has effect above that area;
  - the capacity of n.º 3 is added to that of n.º 2: it always has effect. No defect.
* `classe_nao_superior_exclui_A1`, `classe_nao_superior_n8_impossivel`: depends on the reading. Art.
  217 n.º 4 asks, only for the «condutas de água não permanentemente cheias», for a «classe de
  reação ao fogo não superior a A2(índice L)-s1, d0», and no provision says what «superior» means
  for these classes.
  - «superior» means better, as in the rest of the regulation (art. 43 n.º 1: «não inferior ao da
    classe C-s2, d0»): steel pipes (A1) are forbidden and class F is allowed, and n.º 8, which adds
    the class A1 of n.º 5, cannot be met;
  - «não superior» means not more combustible, so not worse than A2: A1 is allowed, class F is not,
    and n.º 8 can be met. No defect.

## Observations (not counted as findings)
* `formacao_depois_de_sair`: someone who works in the building for 31 to 59 consecutive days must be trained, but the
  60-day limit of article 206 n.º 3 allows a session scheduled after they have left.
* Article 229 n.º 1 a) i) names "óxido de acetileno". The sterilizing gas in common use is ethylene oxide ("óxido de
  etileno"); the words are kept as they are in the text.

## Left out
The table of article 231 n.º 1 (quadro XLII) and the table for risk B used by article 210 n.º 2 (quadro XIII) are "ver
documento original" in the DB: compliance with them is an input. Article 180 n.º 4 gives no limits for other gases; only
the duty to warn and propose limits is encoded. The purposes listed in article 206 n.º 2 a) i) to iv) are not separated.
-/

namespace Law.Acts.Portaria_1532_2008.P005

/-! ## Shared vocabulary -/

/-- Uses ("utilizações-tipo") I to XII. -/
inductive UT | I | II | III | IV | V | VI | VII | VIII | IX | X | XI | XII
  deriving DecidableEq, Repr

/-- Risk classes of rooms ("locais de risco"). -/
inductive Risco | A | B | C | D | E | F
  deriving DecidableEq, Repr

/-- Standard fire resistance: letters, minutes and self-closing suffix C. -/
structure Resist where
  r : Bool := false
  e : Bool := true
  i : Bool := false
  min : Nat
  c : Bool := false
  deriving DecidableEq, Repr

/-- `x` has at least the class `req`. -/
def Resist.atinge (x req : Resist) : Prop :=
  (req.r → x.r) ∧ (req.e → x.e) ∧ (req.i → x.i) ∧ req.min ≤ x.min ∧ (req.c → x.c)

/-- Class EI `m` (met by REI `m` too). -/
def EI (m : Nat) : Resist := { i := true, min := m }
/-- Class EI `m` C. -/
def EIC (m : Nat) : Resist := { i := true, min := m, c := true }
/-- Class E `m` C. -/
def EC (m : Nat) : Resist := { min := m, c := true }

/-- Main letter of a reaction-to-fire class, from best to worst. -/
inductive Euro | A1 | A2 | B | C | D | E | F
  deriving DecidableEq, Repr

/-- Position from best (0) to worst (6). -/
def Euro.ordem : Euro → Nat
  | .A1 => 0 | .A2 => 1 | .B => 2 | .C => 3 | .D => 4 | .E => 5 | .F => 6

/-- Reaction-to-fire class: letter, smoke s1 to s3, droplets d0 to d2 (A1 has no suffixes: leave the defaults). -/
structure Reacao where
  euro : Euro
  s : Nat := 1
  d : Nat := 0
  deriving DecidableEq, Repr

/-- `x` is at least as good as `y` in letter, smoke and droplets. -/
def Reacao.naoPior (x y : Reacao) : Prop := x.euro.ordem ≤ y.euro.ordem ∧ x.s ≤ y.s ∧ x.d ≤ y.d

/-- Whole units of size `u` needed to cover `x` ("por cada u ou fracção"). -/
def porFraccao (x u : Nat) : Nat := (x + (u - 1)) / u

/-! ## Fixed systems with agents other than water (175, 176) -/

/-- A fixed system with an agent other than water, with what article 172 n.ºs 2 and 3 look at. -/
structure SistemaNaoAgua where
  homologado : Bool
  adequadoClasseFogo : Bool
  prejudicialInalado : Bool
  espacoConfinado : Bool
  vedadoPublico : Bool
  alarmePrevio : Bool
  /-- the delay allows the evacuation of anyone present -/
  temporizacaoEvacuacao : Bool

/-- Conditions of article 172 n.ºs 2 and 3, to which article 175 n.º 1 refers. -/
def SistemaNaoAgua.conforme172 (s : SistemaNaoAgua) : Prop :=
  s.homologado ∧ s.adequadoClasseFogo ∧
  (s.prejudicialInalado → s.espacoConfinado ∧ s.vedadoPublico ∧ s.alarmePrevio ∧ s.temporizacaoEvacuacao)

/-- Installed power of the cooking appliances of a kitchen block, in W. -/
structure BlocoConfecao where
  eletricaW : Nat
  gasW : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 175 n.º 2 (vigor 2020-08-01). Kitchen blocks that must be protected: total installed
power above 250 kW in electrical and electromechanical equipment, or above 70 kW in gas equipment. -/
def blocoExigeSistema (b : BlocoConfecao) : Prop := b.eletricaW > 250000 ∨ b.gasW > 70000

/-- Source: Portaria 1532/2008 [anexo] art. 175 n.º 1, n.º 2 (vigor 2020-08-01). `justificado`: the fire class and the risk
justify a system (n.º 1). Whenever n.º 1 or n.º 2 applies there must be a system that respects article 172 n.ºs 2 and 3. -/
def conforme175 (justificado : Bool) (bloco : Option BlocoConfecao) (sistema : Option SistemaNaoAgua) : Prop :=
  (justificado ∨ ∃ b, bloco = some b ∧ blocoExigeSistema b) → ∃ s, sistema = some s ∧ s.conforme172

/-- Situations of article 173 n.º 2 a) to f). The list is introduced by "nomeadamente", hence `outro`. -/
inductive CasoCompensatorio
  | postoTransformacao (existente localizacaoNaoConforme dielectricoInflamavel : Bool)
  | aberturaEmElementoResistente
  | produtosNaoReagentesComAgua
  | depositoInflamaveis
  | equipamentoIndustrial
  | localExistente (naoPodeCumprirMedidasPassivas : Bool)
  | outro (aceite : Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 175 n.º 3 (vigor 2020-08-01). When such a system may be proposed as a compensatory
measure: in the conditions of article 173 n.º 2. -/
def podeSerCompensatorio : CasoCompensatorio → Prop
  | .postoTransformacao e l d => e ∧ l ∧ d
  | .localExistente n => n
  | .outro a => a
  | _ => True

/-- A kitchen just under both limits has 320 kW installed and needs no system; 71 kW of gas alone needs one. -/
theorem cozinha_mista :
    ¬ blocoExigeSistema ⟨250000, 70000⟩ ∧ blocoExigeSistema ⟨0, 71000⟩ := by
  simp [blocoExigeSistema]

/-- Systems allowed by article 176 n.º 1. -/
inductive Aplicacao | local | inundacaoTotal
  deriving DecidableEq

/-- How a local application system opens. -/
inductive Abertura | ampola | sondaTermica | fusaoElemento | outra
  deriving DecidableEq

/-- What triggers the release mechanism. -/
inductive Disparo | detectorFumo | fusivel | termometroContacto | termostato | outro
  deriving DecidableEq

/-- A fixed installation with an agent other than water. -/
structure Instalacao where
  aplicacao : Aplicacao
  gasoso : Bool
  -- local application
  orientadosParaElemento : Bool
  cobremTodaExtensao : Bool
  abertura : Abertura
  sinalOptico : Bool
  sinalAcustico : Bool
  -- components of gas systems
  mecanismosDisparo : Bool
  controloSinalizacao : Bool
  recipientesAgente : Bool
  usaPropulsor : Bool
  recipientesPropulsor : Bool
  redeCondutas : Bool
  difusores : Bool
  -- manual release
  manual : Bool
  manualLocalAdequadoAcessivel : Bool
  manualProximoDaArea : Bool
  manualExteriorArea : Bool
  manualSinalizado : Bool
  -- quantity
  quantidadeSuficiente : Bool
  concentracaoJustificadaPeloRisco : Bool
  -- total flooding by gas
  vaosFechamAutomaticamente : Bool
  dotacaoAumentadaEquivalente : Bool
  preAlarme : Bool
  /-- the agent calls for a delay before release -/
  agenteExigeTemporizacao : Bool
  temporizacaoS : Nat
  /-- seconds needed to clear the room -/
  evacuacaoS : Nat
  -- storage of gas agents
  armazemTratadoComoRisco : Bool
  armazemCuidadosEspeciais : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 176 n.º 2, n.º 3 (vigor 2020-08-01). Local application systems: aimed at the element and
covering all of it; opened by bulb, thermal probe or melting element, with an optical and acoustic signal. -/
def conforme176Local (x : Instalacao) : Prop :=
  x.aplicacao = .local →
    x.orientadosParaElemento ∧ x.cobremTodaExtensao ∧ x.abertura ≠ .outra ∧ x.sinalOptico ∧ x.sinalAcustico

/-- Source: Portaria 1532/2008 [anexo] art. 176 n.º 4 a) to e) (vigor 2020-08-01). Components of systems with gas agents; containers
for the propellant only "quando aplicável". -/
def conforme176Componentes (x : Instalacao) : Prop :=
  x.gasoso → x.mecanismosDisparo ∧ x.controloSinalizacao ∧ x.recipientesAgente ∧
    (x.usaPropulsor → x.recipientesPropulsor) ∧ x.redeCondutas ∧ x.difusores

/-- Source: Portaria 1532/2008 [anexo] art. 176 n.º 5 (vigor 2020-08-01). Devices named as able to activate the release. -/
def disparoPrevisto (d : Disparo) : Prop := d ≠ .outro

/-- Source: Portaria 1532/2008 [anexo] art. 176 n.º 6, n.º 7 (vigor 2020-08-01). At least one manual release, in a suitable and
accessible place near the protected area but outside it, with a sign; enough agent, and concentrations set by the total risk. -/
def conforme176Geral (x : Instalacao) : Prop :=
  (x.manual ∧ x.manualLocalAdequadoAcessivel ∧ x.manualProximoDaArea ∧ x.manualExteriorArea ∧ x.manualSinalizado) ∧
  x.quantidadeSuficiente ∧ x.concentracaoJustificadaPeloRisco

/-- Source: Portaria 1532/2008 [anexo] art. 176 n.º 8 a) to c) (vigor 2020-08-01). Total flooding by gas: openings close
automatically or the dose is raised to the same effect; pre-alarm; a delay, where the agent calls for one, long enough to
clear the room; and no delay above 60 seconds. -/
def conforme176Inundacao (x : Instalacao) : Prop :=
  x.aplicacao = .inundacaoTotal → x.gasoso →
    (x.vaosFechamAutomaticamente ∨ x.dotacaoAumentadaEquivalente) ∧ x.preAlarme ∧
    (x.agenteExigeTemporizacao → x.evacuacaoS ≤ x.temporizacaoS) ∧ x.temporizacaoS ≤ 60

/-- Source: Portaria 1532/2008 [anexo] art. 176 n.º 1 to n.º 9 (vigor 2020-08-01). The whole article; n.º 9: stores of gas agents are
treated as places that present a risk to people and given special care. -/
def conforme176 (x : Instalacao) : Prop :=
  conforme176Local x ∧ conforme176Componentes x ∧ conforme176Geral x ∧ conforme176Inundacao x ∧
  (x.gasoso → x.armazemTratadoComoRisco ∧ x.armazemCuidadosEspeciais)

/-- A room that takes more than 60 seconds to clear cannot have total flooding with a gas that calls for a delay. -/
theorem evacuacao_acima_de_60s (x : Instalacao) (ht : x.aplicacao = .inundacaoTotal) (hg : x.gasoso = true)
    (ha : x.agenteExigeTemporizacao = true) (he : 60 < x.evacuacaoS) : ¬ conforme176 x := by
  intro h
  have h1 := h.2.2.2.1 ht hg
  have h2 := h1.2.2.1 ha
  have h3 := h1.2.2.2
  omega

/-! ## Water curtains (179) -/

/-- A water curtain over an opening. -/
structure Cortina where
  vaoDm2 : Nat
  caudalLMin : Nat
  comandoAutomatico : Bool
  comandoManualPostoSeguranca : Bool
  existeDepositoPrivativo : Bool
  alimentadaPeloDeposito : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 179 a), b), c) (vigor 1900-01-01). At least 10 l/min per m² of the opening; automatic
control completed by a manual one at the security post; fed by the private fire-service tank when there is one. -/
def conforme179 (x : Cortina) : Prop :=
  10 * x.vaoDm2 ≤ 100 * x.caudalLMin ∧ x.comandoAutomatico ∧ x.comandoManualPostoSeguranca ∧
  (x.existeDepositoPrivativo → x.alimentadaPeloDeposito)

/-! ## Carbon monoxide (180) -/

/-- Sum of `n` consecutive minute readings from minute `t`. -/
def soma (co : Nat → Nat) (t : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => soma co t n + co (t + n)

/-- Source: Portaria 1532/2008 [anexo] art. 180 n.º 1 (vigor 2020-08-01). `co t` is the CO content in ppm at minute `t`: never above 200,
and the mean of any eight hours (480 minutes) not above 50. -/
def teorCOAdmissivel (co : Nat → Nat) : Prop :=
  (∀ t, co t ≤ 200) ∧ ∀ t, soma co t 480 ≤ 50 * 480

/-- The warning of article 180 n.º 2. -/
structure AlarmeCO where
  optico : Bool
  acustico : Bool
  indicaAtmosferaSaturada : Bool
  juntoEntradasPorCimaPortas : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 180 n.º 2 (vigor 2020-08-01). Once 200 ppm is reached, people are warned by an optical and
acoustic alarm reading «Atmosfera Saturada-CO» at the entrances, above the access doors. -/
def conformeAlarmeCO (ppm : Nat) (ativo : Option AlarmeCO) : Prop :=
  200 ≤ ppm → ∃ a, ativo = some a ∧ a.optico ∧ a.acustico ∧ a.indicaAtmosferaSaturada ∧ a.juntoEntradasPorCimaPortas

/-- A pollution control system. -/
structure ControloPoluicao where
  detectores : Nat
  areaDm2 : Nat
  alturaDetectoresCm : Nat
  distribuicaoUniforme : Bool
  /-- minutes of operation on the local source when the mains fail (0 if there is no local source) -/
  autonomiaMin : Nat
  ventilacaoConforme : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 180 n.º 3 a), b), c) (vigor 2020-08-01). CO detectors 1.5 m above the floor, evenly spread,
each covering less than 400 m²; a local source that keeps detection and alarm running for at least 60 minutes; ventilation,
passive or active, as the regulation requires. -/
def conformeControloPoluicao (x : ControloPoluicao) : Prop :=
  x.areaDm2 < 40000 * x.detectores ∧ x.alturaDetectoresCm = 150 ∧ x.distribuicaoUniforme ∧
  60 ≤ x.autonomiaMin ∧ x.ventilacaoConforme

/-- Source: Portaria 1532/2008 [anexo] art. 180 n.º 4 (vigor 2020-08-01). Where other polluting gases are expected, whoever is responsible
for the design or the operation must say so and propose maximum limits. -/
def conformeOutrosGases (emissaoPrevista alertou propôsLimites : Bool) : Prop :=
  emissaoPrevista → alertou ∧ propôsLimites

/-- The fewest detectors is the number of complete 400 m² plus one: exactly 400 m² already needs two. -/
theorem minimo_detectores (area n : Nat) : area < 40000 * n ↔ area / 40000 + 1 ≤ n := by omega

/-! ## Drainage of extinguishing water (186, 187, 188) -/

/-- Source: Portaria 1532/2008 [anexo] art. 186 n.º 2 (vigor 1900-01-01). Minimum flow to drain, l/min: what the automatic networks and the
water curtains deliver, if there are any, plus 500 l/min for the manual means. -/
def caudalAEscoar (redesAutomaticas cortinas : Nat) : Nat := redesAutomaticas + cortinas + 500

/-- Source: Portaria 1532/2008 [anexo] art. 186 n.º 3 (vigor 1900-01-01). Minimum drains on a buried floor of use II, one per 40 vehicles,
rounded up; never zero, since n.º 1 requires drains. -/
def ralosMin (veiculos : Nat) : Nat := max 1 (porFraccao veiculos 40)

/-- The other reading of article 186 n.º 3: only complete groups of 40 vehicles count. -/
def ralosPorBaixo (veiculos : Nat) : Nat := max 1 (veiculos / 40)

/-- The two readings differ exactly when there are more than 40 vehicles and not a multiple of 40. -/
theorem ralos_leituras (v : Nat) : ralosMin v ≠ ralosPorBaixo v ↔ 40 < v ∧ v % 40 ≠ 0 := by
  unfold ralosMin ralosPorBaixo porFraccao; omega

/-- A buried floor. -/
structure PisoEnterrado where
  ut : UT
  veiculos : Nat
  redeCaleiras : Bool
  ralos : Nat
  ralosLigadosColectoresEdificio : Bool
  redesAutomaticasLMin : Nat
  cortinasLMin : Nat
  /-- flow the drainage can carry -/
  capacidadeEscoamentoLMin : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 186 n.º 1 to n.º 3 (vigor 1900-01-01). Buried floors drain through channels to drains connected
to the waste water collectors of the building, for at least the flow of n.º 2; on floors of use II, with the drains of n.º 3. -/
def conforme186 (p : PisoEnterrado) : Prop :=
  p.redeCaleiras ∧ 1 ≤ p.ralos ∧ p.ralosLigadosColectoresEdificio ∧
  caudalAEscoar p.redesAutomaticasLMin p.cortinasLMin ≤ p.capacidadeEscoamentoLMin ∧
  (p.ut = .II → ralosMin p.veiculos ≤ p.ralos)

/-- Source: Portaria 1532/2008 [anexo] art. 187 (vigor 1900-01-01). A ramp or stair that links buried floors is raised at the transition,
with a slope of at least 2 % (20 per thousand) that drains away from the access. -/
def conforme187 (sobrelevada : Bool) (declivePorMil : Nat) (escoaOpostoAoAcesso : Bool) : Prop :=
  sobrelevada ∧ 20 ≤ declivePorMil ∧ escoaOpostoAoAcesso

/-- Source: Portaria 1532/2008 [anexo] art. 188 n.º 2 (vigor 2020-08-01). Capacity of the retention pits in litres: the flow of article 186
n.º 2 during one hour. -/
def fossaCaudal (redesAutomaticas cortinas : Nat) : Nat := 60 * caudalAEscoar redesAutomaticas cortinas

/-- Source: Portaria 1532/2008 [anexo] art. 188 n.º 3 (vigor 2020-08-01). Capacity in litres on buried floors of use II: 0.5 m³ per 1 000 m²
or fraction of the largest fire compartment (area in dm²). -/
def fossaArea (maiorCompartimentoDm2 : Nat) : Nat := 500 * porFraccao maiorCompartimentoDm2 100000

/-- Retention pits for flammable liquids. -/
structure Fossas where
  capacidadeL : Nat
  recebemAguaDerramada : Bool
  ligadasCaixasVisita : Bool
  caixasLigadasRedePublica : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 188 n.º 1 to n.º 3 (vigor 2020-08-01). The water goes to pits connected to inspection chambers and
these to the public sewer; capacity of n.º 2 and, on floors of use II, also of n.º 3 ("sem prejuízo"). -/
def conforme188 (p : PisoEnterrado) (maiorCompartimentoDm2 : Nat) (f : Fossas) : Prop :=
  f.recebemAguaDerramada ∧ f.ligadasCaixasVisita ∧ f.caixasLigadasRedePublica ∧
  fossaCaudal p.redesAutomaticasLMin p.cortinasLMin ≤ f.capacidadeL ∧
  (p.ut = .II → fossaArea maiorCompartimentoDm2 ≤ f.capacidadeL)

/-- Finding that depends on the reading: if art. 188 n.º 3 is a separate minimum, it never asks for
more than n.º 2 while the compartment has at most 60 000 m², whatever the other flows; with no
automatic network or curtain it asks for more as soon as that area is passed. No defect if the two
capacities add up. -/
theorem fossa_area_inerte (a : Nat) :
    (a ≤ 6000000 → ∀ r c, fossaArea a ≤ fossaCaudal r c) ∧ (6000000 < a ↔ fossaCaudal 0 0 < fossaArea a) := by
  constructor
  · intro h r c
    unfold fossaArea fossaCaudal porFraccao caudalAEscoar; omega
  · unfold fossaArea fossaCaudal porFraccao caudalAEscoar; omega

/-! ## Aviation lights (192) -/

/-- Source: Portaria 1532/2008 [anexo] art. 192 (vigor 1900-01-01). Buildings above 28 m in a dominant position over the surrounding built or
natural volumes need optical signs for aviation that follow the applicable technical criteria. -/
def conforme192 (alturaCm : Nat) (posicaoDominante sinalizacao criteriosTecnicos : Bool) : Prop :=
  2800 < alturaCm ∧ posicaoDominante → sinalizacao ∧ criteriosTecnicos

/-! ## Changes of use, temporary decoration (195) -/

/-- Source: Portaria 1532/2008 [anexo] art. 195 n.º 1, n.º 2 (vigor 2020-08-01). Use and occupancy match what the places were designed for; a
change of use or occupancy that changes the security team and the set-up of the self-protection measures obliges those
responsible to update the prevention plan and the internal emergency plan (articles 203 n.º 2 and 205 n.º 8). -/
def conformeAlteracao (usoLotacaoCompativeis alteraUsoOuLotacao alteraEquipa alteraMedidas
    planoPrevencaoAtualizado planoEmergenciaAtualizado : Bool) : Prop :=
  usoLotacaoCompativeis ∧
  (alteraUsoOuLotacao ∧ alteraEquipa ∧ alteraMedidas → planoPrevencaoAtualizado ∧ planoEmergenciaAtualizado)

/-- Source: Portaria 1532/2008 [anexo] art. 195 n.º 3 (vigor 2020-08-01). Temporary assignment to third parties: occasional users may enter a
place only if strictly necessary; the others are closed off by signs; the evacuation paths are kept. -/
def conformeCedencia (locais : List (Bool × Bool × Bool)) (caminhosEvacuacaoMantidos : Bool) : Prop :=
  -- each place: (strictly necessary, access allowed, closed off by adequate signs)
  (∀ l ∈ locais, (l.2.1 → l.1) ∧ (¬ l.1 → l.2.2)) ∧ caminhosEvacuacaoMantidos

/-- Temporary decoration under article 49 n.º 2, which allows materials of unspecified class. -/
structure DecoracaoTemporaria where
  /-- respects the limits on reaction to fire of the regulation -/
  respeitaLimites : Bool
  /-- meets the conditions of article 49 n.º 2 on occasion and supports -/
  condicoesArt49 : Bool
  afastadaFontesCalor : Bool
  meiosPrimeiraIntervencaoSuplementares : Bool
  interditaChamaNua : Bool
  interditosIncandescentesNaoProtegidos : Bool
  interditosAparelhosComFaiscas : Bool
  /-- hours from the end of the event to the dismantling -/
  horasAteDesmontagem : Nat

/-- Source: Portaria 1532/2008 [anexo] art. 195 n.º 4, n.º 5, n.º 6 (vigor 2020-08-01). Materials respect the limits on reaction to fire, except
temporary decoration under article 49 n.º 2, which needs the three measures of n.º 5 and must be taken down within 48 hours
after the event. -/
def conformeDecoracao (x : DecoracaoTemporaria) : Prop :=
  x.respeitaLimites ∨
  (x.condicoesArt49 ∧ x.afastadaFontesCalor ∧ x.meiosPrimeiraIntervencaoSuplementares ∧
   x.interditaChamaNua ∧ x.interditosIncandescentesNaoProtegidos ∧ x.interditosAparelhosComFaiscas ∧
   x.horasAteDesmontagem ≤ 48)

/-! ## Safety records (201) -/

/-- Records of article 201 n.º 1, with the contents the text asks for. -/
inductive Registo
  | vistoriaInspecao
  | anomalia (descricao impacte datasDetecao duracaoReparacao : Bool)
  | manutencao (elemento tipo motivo data responsavel : Bool)
  | modificacaoOuTrabalhoPerigoso (descricao dataInicio dataFim : Bool)
  | relatorioOcorrencia
  | copiaIntervencaoBombeiros
  | formacaoOuSimulacro (aspectosRelevantes : Bool)

/-- Source: Portaria 1532/2008 [anexo] art. 201 n.º 1 a) to g) (vigor 2020-08-01). Contents each kind of record must have. The list is
introduced by "designadamente", so other relevant events may be recorded too. -/
def Registo.completo : Registo → Prop
  | .vistoriaInspecao | .relatorioOcorrencia | .copiaIntervencaoBombeiros => True
  | .anomalia a b c d => a ∧ b ∧ c ∧ d
  | .manutencao a b c d e => a ∧ b ∧ c ∧ d ∧ e
  | .modificacaoOuTrabalhoPerigoso a b c => a ∧ b ∧ c
  | .formacaoOuSimulacro a => a

/-- Source: Portaria 1532/2008 [anexo] art. 201 n.º 2 (vigor 2020-08-01). Last day on which a record of date `t` must still be kept: ten years,
on paper or digital. -/
def arquivoAte (t : Date) : Date := Law.Civil.GeralObrigacoes.addYears t 10

/-- Source: Portaria 1532/2008 [anexo] art. 201 n.º 1, n.º 2 (vigor 2020-08-01). Duty of the RS on day `hoje`: for each event (what must be recorded,
its date, and the record on file, if any) there is a complete record on file until the ten years have passed. -/
def conforme201 (hoje : Date) (eventos : List (Registo × Date × Bool)) : Prop :=
  ∀ x ∈ eventos, hoje ≤ arquivoAte x.2.1 → x.2.2 ∧ x.1.completo

/-! ## Training (206) -/

/-- Links of a person with the space, as in article 206 n.º 1 a) to f). -/
inductive Vinculo
  | pessoalEntidadeExploradora
  | actividadeProfissional (diasPorAno : Nat)
  | atribuicoesAutoproteccao
  | ocupanteHabitacao (categoriaRisco : Nat)
  | alunoUT4 (dias : Nat)
  | frequentadorUT9 (dias : Nat)
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 206 n.º 1 a) to f) (vigor 2020-08-01). Who must have fire safety training: staff of the operating
entity; professionals for more than 30 days a year; people with self-protection duties; residents of use I of the 3rd or 4th risk
category; students of use IV and users of use IX who stay more than 30 days. -/
def deveTerFormacao : Vinculo → Prop
  | .pessoalEntidadeExploradora | .atribuicoesAutoproteccao => True
  | .actividadeProfissional d | .alunoUT4 d | .frequentadorUT9 d => 30 < d
  | .ocupanteHabitacao k => k = 3 ∨ k = 4

/-- Kinds of training action. -/
inductive Accao | sensibilizacao | especificaRiscoElevado | especificaEmergencia
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 206 n.º 2 a), b), c) (vigor 2020-08-01). Who each kind of action is meant for: awareness sessions for
everyone in n.º 1; specific training for those whose normal work has a higher fire risk (`maiorRisco`, namely in places of
risk C, D or F) and for those with special duties in an emergency. -/
def destinatario (v : Vinculo) (maiorRisco atribuicoesEmergencia : Bool) : Accao → Prop
  | .sensibilizacao => deveTerFormacao v
  | .especificaRiscoElevado => maiorRisco
  | .especificaEmergencia => atribuicoesEmergencia

/-- Source: Portaria 1532/2008 [anexo] art. 206 n.º 3 (vigor 2020-08-01). Whether an awareness session on day `sessao` is in time for someone who
entered on day `entrada`: at most 60 days later; for students, within the first period of the school year (`inicio1P` to
`fim1P`). -/
def sensibilizacaoEmPrazo (v : Vinculo) (entrada sessao inicio1P fim1P : Nat) : Prop :=
  match v with
  | .alunoUT4 _ => inicio1P ≤ sessao ∧ sessao ≤ fim1P
  | _ => sessao ≤ entrada + 60

/-- Source: Portaria 1532/2008 [anexo] art. 206 n.º 4 (vigor 2020-08-01). The sessions may leave out how to use first-intervention means
(n.º 2 a) v), extinguishers) only for students and for users of use IX. -/
def podeOmitirMeiosPrimeiraIntervencao : Vinculo → Bool
  | .alunoUT4 _ | .frequentadorUT9 _ => true
  | _ => false

/-- Source: Portaria 1532/2008 [anexo] art. 206 n.º 1 to n.º 4 (vigor 2020-08-01). Programme of the RS for one person: an awareness session in time,
with the use of extinguishers unless n.º 4 allows leaving it out. -/
def conforme206 (v : Vinculo) (entrada inicio1P fim1P : Nat) (sessao : Option Nat) (incluiExtintores : Bool) : Prop :=
  deveTerFormacao v → ∃ s, sessao = some s ∧ sensibilizacaoEmPrazo v entrada s inicio1P fim1P ∧
    (incluiExtintores ∨ podeOmitirMeiosPrimeiraIntervencao v)

/-- Someone who works there for `d` consecutive days, 30 < d < 60, must be trained, yet a programme complies with a session on a
day when they are already gone (their last day is `entrada + d - 1`). -/
theorem formacao_depois_de_sair (d entrada a b : Nat) (h1 : 30 < d) (h2 : d < 60) :
    deveTerFormacao (.actividadeProfissional d) ∧
    ∃ s, entrada + d - 1 < s ∧ conforme206 (.actividadeProfissional d) entrada a b (some s) true := by
  refine ⟨h1, entrada + 60, by omega, fun _ => ⟨_, rfl, Nat.le_refl _, Or.inl rfl⟩⟩

/-! ## Storage rooms of housing blocks (209) -/

/-- A combustible liquid kept in a storage room: flash point in tenths of °C, quantity in ml. -/
structure Liquido where
  inflamacaoDC : Int
  ml : Nat

/-- Total quantity of the liquids whose flash point satisfies `p`. -/
def totalMl (p : Int → Bool) (ls : List Liquido) : Nat :=
  ((ls.filter fun l => p l.inflamacaoDC).map (·.ml)).sum

/-- Source: Portaria 1532/2008 [anexo] art. 209 n.º 1 a) to d) (vigor 2020-08-01). What a storage room may hold: no liquid with a flash point below
21 °C; at most 10 l with a flash point from 21 to 55 °C; at most 20 l above 55 °C; no combustible or toxic gas. -/
def armazenamentoPermitido (ls : List Liquido) (gasesCombustiveisOuToxicos : Bool) : Prop :=
  (∀ l ∈ ls, ¬ l.inflamacaoDC < 210) ∧
  totalMl (fun t => decide (210 ≤ t ∧ t ≤ 550)) ls ≤ 10000 ∧
  totalMl (fun t => decide (550 < t)) ls ≤ 20000 ∧
  ¬ gasesCombustiveisOuToxicos

/-- Source: Portaria 1532/2008 [anexo] art. 209 n.º 2, n.º 15 (vigor 2020-08-01). Storage rooms are grouped; an isolated one is accepted only
exceptionally, duly justified, and is then protected as a place of risk C. -/
def localizacaoArrecadacao (agrupada excepcionalJustificada protegidaComoRiscoC : Bool) : Prop :=
  agrupada ∨ (excepcionalJustificada ∧ protegidaComoRiscoC)

/-- Source: Portaria 1532/2008 [anexo] art. 209 n.º 7 (vigor 2020-08-01). Longest horizontal distance inside the group, in cm: 30 m when there is
more than one exit, 15 m in a dead end. -/
def distanciaMaxCm (saidas : Nat) (impasse : Bool) : Nat := if 1 < saidas ∧ impasse = false then 3000 else 1500

/-- How an opening to a vertical evacuation path is protected. -/
inductive ProteccaoVia
  | porta (p : Resist)
  | camaraCortaFogo (portas : Resist)

/-- Source: Portaria 1532/2008 [anexo] art. 209 n.º 9 a), b) (vigor 2020-08-01). Floor wholly occupied by storage rooms: EI 60 C doors on the top floor;
on the others, a fire lobby with EI 30 C doors. -/
def viaVerticalProtegida (ultimoPiso : Bool) : ProteccaoVia → Prop
  | .porta p => ultimoPiso ∧ p.atinge (EIC 60)
  | .camaraCortaFogo p => ¬ ultimoPiso ∧ p.atinge (EIC 30)

/-- A group of storage rooms. -/
structure Agrupamento where
  envolvente : Resist
  vaosAcesso : Resist
  areaCompartimentoDm2 : Nat
  saidas : Nat
  /-- points of the group: (distance to the exit in cm, in a dead end) -/
  percursos : List (Nat × Bool)
  larguraCaminhoUP : Nat
  ocupaTodoOPiso : Bool
  ultimoPiso : Bool
  viasVerticais : List ProteccaoVia
  integradoEmUT2 : Bool
  acessoPeloEspacoUT2 : Bool
  vaosPassagemUT2 : Resist
  acessoDirectoCamarasOuEscadasUT2 : Bool
  paredesArrecadacoes : Resist
  revestimentoParedesTectos : Reacao
  revestimentoPiso : Reacao
  iluminacaoEmergenciaCirculacoes : Bool
  sinalizacaoCirculacoes : Bool
  /-- configuration of the alarm system (0 if none) -/
  configuracaoAlarme : Nat
  alarmeCobreTudo : Bool
  extintoresCirculacoes : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 209 n.º 3, n.º 4, n.º 5, n.º 11, n.º 12 (vigor 2020-08-01). The group is a fire compartment of at most
400 m², with an EI 60 envelope and EI 30 C access doors; walls between rooms EI or REI 30 (nothing is asked of the doors);
linings A2-s1,d0 on walls and ceilings and B_fl-s2 on the floor. -/
def construcao209 (g : Agrupamento) : Prop :=
  g.envolvente.atinge (EI 60) ∧ g.vaosAcesso.atinge (EIC 30) ∧ g.areaCompartimentoDm2 ≤ 40000 ∧
  g.paredesArrecadacoes.atinge (EI 30) ∧
  g.revestimentoParedesTectos.naoPior ⟨.A2, 1, 0⟩ ∧
  (g.revestimentoPiso.euro.ordem ≤ Euro.B.ordem ∧ g.revestimentoPiso.s ≤ 2)

/-- Source: Portaria 1532/2008 [anexo] art. 209 n.º 7 to n.º 10 (vigor 2020-08-01). Distances, width of 1 UP, protection of the vertical paths when
the whole floor is storage; and, inside a space mainly of use II: access through that space, EI 60 C doors, and no direct access to
the fire lobbies or stairs that serve use II. -/
def evacuacao209 (g : Agrupamento) : Prop :=
  (∀ p ∈ g.percursos, p.1 ≤ distanciaMaxCm g.saidas p.2) ∧ 1 ≤ g.larguraCaminhoUP ∧
  (g.ocupaTodoOPiso → ∀ v ∈ g.viasVerticais, viaVerticalProtegida g.ultimoPiso v) ∧
  (g.integradoEmUT2 →
    g.acessoPeloEspacoUT2 ∧ g.vaosPassagemUT2.atinge (EIC 60) ∧ ¬ g.acessoDirectoCamarasOuEscadasUT2)

/-- Source: Portaria 1532/2008 [anexo] art. 209 n.º 14 a) to d) (vigor 2020-08-01). Equipment: emergency lighting, signs and extinguishers in the common
horizontal circulation, and an alarm of configuration 2 that covers every space. -/
def equipamento209 (g : Agrupamento) : Prop :=
  g.iluminacaoEmergenciaCirculacoes ∧ g.sinalizacaoCirculacoes ∧ g.configuracaoAlarme = 2 ∧ g.alarmeCobreTudo ∧
  g.extintoresCirculacoes

/-! ## Condominium rooms (210) -/

/-- A condominium room. -/
structure SalaCondominio where
  /-- separation meets the classes of quadro XIII for risk B (table not in the DB) -/
  separacaoComoRiscoB : Bool
  larguraSaidasUP : Nat
  vaosInteriores : List Resist
  iluminacaoEmergencia : Bool
  sinalizacao : Bool
  alarmeExigidoNoEdificio : Bool
  /-- configuration of the alarm system (0 if none) -/
  configuracaoAlarme : Nat
  extintores : Bool
  areaBrutaDm2 : Nat
  redeArmadaCarretel : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 210 n.º 2, n.º 3, n.º 6 a) to e) (vigor 2020-08-01). Separated like a place of risk B; exits of at least
1 UP, interior ones with self-closing EI 30 doors; lighting, signs, extinguishers; alarm of configuration 1 when the building
needs an alarm too; hose reels when the gross area is above 200 m². -/
def conforme210 (s : SalaCondominio) : Prop :=
  s.separacaoComoRiscoB ∧ 1 ≤ s.larguraSaidasUP ∧ (∀ v ∈ s.vaosInteriores, v.atinge (EIC 30)) ∧
  s.iluminacaoEmergencia ∧ s.sinalizacao ∧ (s.alarmeExigidoNoEdificio → s.configuracaoAlarme = 1) ∧ s.extintores ∧
  (20000 < s.areaBrutaDm2 → s.redeArmadaCarretel)

/-! ## Car lifts and covered parking (211, 214) -/

/-- Car lifts that replace ramps. -/
structure MontaCarros where
  pisosServidos : Nat
  capacidadeParque : Nat
  /-- parking places served by each lift -/
  lugaresPorMontaCarros : List Nat

/-- The limits common to articles 211 n.º 5 and 214 n.º 3 b): three floors, 50 vehicles, 25 places per lift. -/
def MontaCarros.dentroDosLimites (m : MontaCarros) : Prop :=
  m.pisosServidos ≤ 3 ∧ m.capacidadeParque ≤ 50 ∧ ∀ l ∈ m.lugaresPorMontaCarros, l ≤ 25

/-- An individual covered parking space in a housing building. -/
structure EstacionamentoIndividual where
  separacao : Resist
  unifamiliar : Bool
  /-- doors to other spaces of use I -/
  portasLigacao : List Resist
  extintoresConformes : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 211 n.º 1, n.º 2, n.º 4 (vigor 2020-08-01). Individual covered parking: separated by EI or REI 30; doors to the
rest of use I of class E 15 C in single-family houses and E 30 C otherwise; portable extinguishers. -/
def conforme211Individual (x : EstacionamentoIndividual) : Prop :=
  x.separacao.atinge (EI 30) ∧ (∀ p ∈ x.portasLigacao, p.atinge (EC (if x.unifamiliar then 15 else 30))) ∧
  x.extintoresConformes

/-- Source: Portaria 1532/2008 [anexo] art. 211 n.º 4, n.º 5 a) to c) (vigor 2020-08-01). Collective covered parking: portable extinguishers; car lifts may
replace the ramps only within three floors, 50 vehicles and 25 places per lift. -/
def conforme211Colectivo (extintoresConformes : Bool) (montaCarrosEmVezDeRampas : Option MontaCarros) : Prop :=
  extintoresConformes ∧ ∀ m, montaCarrosEmVezDeRampas = some m → m.dentroDosLimites

/-- Activities that article 214 n.ºs 1 and 2 deal with. -/
inductive ActividadeParque
  | garagem
  | abastecimentoCombustiveis
  /-- workshop exclusively for car washing -/
  | oficinaLavagem
  /-- workshop exclusively for oil changes or tyre repair and change; volumes in dm³ of the compartments inside the park where its
  products are stored, and whether they are treated as places of risk C -/
  | oficinaOleoPneus (compartimentosDm3 : List Nat) (tratadosComoRiscoC : Bool)
  | outraOficina

/-- Source: Portaria 1532/2008 [anexo] art. 214 n.º 1, n.º 2 (vigor 1900-01-01). What may exist in a covered car park: no garages, no fuel stations and no
repair workshops, except washing, and oil or tyre workshops whose products, when stored inside the park, are in compartments
below 50 m³ that count as places of risk C. -/
def permitidaNoParqueCoberto : ActividadeParque → Prop
  | .garagem | .abastecimentoCombustiveis | .outraOficina => False
  | .oficinaLavagem => True
  | .oficinaOleoPneus vs c => (∀ v ∈ vs, v < 50000) ∧ (vs ≠ [] → c)

/-- Source: Portaria 1532/2008 [anexo] art. 214 n.º 3 (vigor 1900-01-01). Car lifts are allowed in automatic parks, without limits, and in covered parks
that complement use I, only in place of ramps and within the three limits. -/
def montaCarrosPermitido (parqueAutomatico cobertoComplementarUT1 emVezDeRampas : Bool) (m : MontaCarros) : Prop :=
  parqueAutomatico ∨ (cobertoComplementarUT1 ∧ emVezDeRampas ∧ m.dentroDosLimites)

/-- Vehicles that article 214 n.º 4 distinguishes. -/
inductive Veiculo | materiasExplosivas | materiasPerigosas | outro
  deriving DecidableEq

/-- Uses with the 50 m distance: I, III, VI to XI. -/
def grupo50 : UT → Bool
  | .I | .III | .VI | .VII | .VIII | .IX | .X | .XI => true
  | _ => false

/-- Uses with the 100 m distance: IV and V. -/
def grupo100 : UT → Bool
  | .IV | .V => true
  | _ => false

/-- The "ou" of article 214 n.º 4 b): each distance for its own uses, or one of the two conditions is enough. -/
inductive Leitura214 | distributiva | literal

/-- Source: Portaria 1532/2008 [anexo] art. 214 n.º 4 a), b) (vigor 1900-01-01). Parking in a car park: never vehicles that carry explosives; vehicles that
carry dangerous goods only in open-air parks more than 50 m from any space of uses I, III or VI to XI and more than 100 m from
any of uses IV and V. `vizinhos`: uses around, with their distance in cm. -/
def estacionamentoPermitido (l : Leitura214) (arLivre : Bool) (vizinhos : List (UT × Nat)) : Veiculo → Prop
  | .outro => True
  | .materiasExplosivas => False
  | .materiasPerigosas =>
    let a := ∀ v ∈ vizinhos, grupo50 v.1 → 5000 < v.2
    let b := ∀ v ∈ vizinhos, grupo100 v.1 → 10000 < v.2
    arLivre ∧ match l with
      | .distributiva => a ∧ b
      | .literal => a ∨ b

/-- With the literal "ou", dangerous goods could park at any distance from a school or hospital that has no neighbour of the other
group; the distributive reading forbids it up to 100 m. -/
theorem leitura_literal_escola (u : UT) (hu : grupo100 u = true) (d : Nat) (hd : d ≤ 10000) :
    estacionamentoPermitido .literal true [(u, d)] .materiasPerigosas ∧
    ¬ estacionamentoPermitido .distributiva true [(u, d)] .materiasPerigosas := by
  constructor
  · cases u <;> simp_all [estacionamentoPermitido, grupo50, grupo100]
  · intro h
    have := h.2.2 (u, d) (by simp) hu
    simp at this
    omega

/-! ## Access, water, isolation and evacuation of car parks (215, 216, 217, 219) -/

/-- An access road, judged by the conditions of articles 4 and 5. -/
structure ViaAcesso where
  respeitaArtigo4 : Bool
  respeitaArtigo5 : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 215 (vigor 2020-08-01). An exterior car park has at least one access road that respects article 4 if the park is
at a height up to 9 m, or article 5 if it is higher. -/
def conforme215 (alturaCm : Nat) (vias : List ViaAcesso) : Prop :=
  ∃ v ∈ vias, if alturaCm ≤ 900 then v.respeitaArtigo4 = true else v.respeitaArtigo5 = true

/-- Source: Portaria 1532/2008 [anexo] art. 216 (vigor 1900-01-01). Open-air car parks: there are fire hydrants by the access roads, and every point of the park
(`distancias`: for each point, the distances in cm to the hydrants) has one within 100 m, with more elsewhere if needed. -/
def conforme216 (marcosJuntoAsVias : Bool) (distancias : List (List Nat)) : Prop :=
  marcosJuntoAsVias ∧ ∀ p ∈ distancias, ∃ d ∈ p, d ≤ 10000

/-- Closing devices of vehicle openings. -/
inductive Fecho | portaoDeCorrer | painel | tela | outro
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 217 n.º 1 (vigor 2020-08-01). Openings in the fire compartment walls that vehicles need in normal operation: sliding
gates, panels or screens of class A1, opened by hand and closed automatically by the fire detection system. -/
def conforme217Vao (f : Fecho) (classe : Reacao) (aberturaManual fechoPelaDeteccao : Bool) : Prop :=
  f ≠ .outro ∧ classe.euro = .A1 ∧ aberturaManual ∧ fechoPelaDeteccao

/-- Source: Portaria 1532/2008 [anexo] art. 217 n.º 2 (vigor 2020-08-01). Silos and automatic parks: on each floor and for each protected stair, a hinged door of
at least E 30 C that opens in the direction of evacuation. -/
def conforme217Escada (siloOuAutomatico portaBatente : Bool) (porta : Resist) (abreSentidoEvacuacao : Bool) : Prop :=
  siloOuAutomatico → portaBatente ∧ porta.atinge (EC 30) ∧ abreSentidoEvacuacao

/-- Source: Portaria 1532/2008 [anexo] art. 217 n.º 3 (vigor 2020-08-01). Car lift shafts: walls of the class required for the floors they serve
(`pavimentos`), and, on each floor, a door of at least EI 30 C. -/
def conforme217MontaCarros (paredes : Resist) (pavimentos portas : List Resist) : Prop :=
  (∀ p ∈ pavimentos, paredes.atinge p) ∧ ∀ p ∈ portas, p.atinge (EIC 30)

/-- "Classe [...] não superior a A2": not worse than A2, or, if "superior" means a better class, not better than A2. -/
inductive Leitura217 | naoPior | naoMelhor

/-- Source: Portaria 1532/2008 [anexo] art. 217 n.º 4 (vigor 2020-08-01). Class of the material of water pipes not permanently full that are visible inside the
park: "não superior a A2(índice L)-s1, d0". -/
def classe217n4 (l : Leitura217) (c : Reacao) : Prop :=
  match l with
  | .naoPior => c.naoPior ⟨.A2, 1, 0⟩
  | .naoMelhor => Reacao.naoPior ⟨.A2, 1, 0⟩ c

/-- What runs in a pipe inside the car park. -/
inductive Fluido
  | agua (permanentementeCheia : Bool) (temperaturaDC : Int)
  | liquidoInflamavel
  | gasCombustivel
  | vapor (pressaoKPa : Nat)

/-- A pipe inside the car park and its duct, if any. -/
structure Conduta where
  fluido : Fluido
  aVista : Bool
  classe : Reacao
  ducto : Option Resist
  classeDucto : Reacao
  enchimentoGranel : Option Reacao
  ductoVentilado : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 217 n.º 5 (vigor 2020-08-01). Pipes for flammable liquids: of class A1, inside ducts of at least EI 120 filled with
loose material of class A1. -/
def regime217n5 (c : Conduta) : Prop :=
  (∃ d, c.ducto = some d ∧ d.atinge (EI 120)) ∧ c.classe.euro = .A1 ∧
  ∃ m, c.enchimentoGranel = some m ∧ m.euro = .A1

/-- Source: Portaria 1532/2008 [anexo] art. 217 n.º 4 to n.º 8 (vigor 2020-08-01). Pipes inside a car park of gross area `areaDm2`. Gas: up to 6 000 m², inside
well ventilated ducts of at least EI 120 and class A1; above 6 000 m², forbidden even in ducts. Water above 110 °C and steam above
500 kPa: the conditions of both n.º 4 and n.º 5. -/
def conforme217Conduta (l : Leitura217) (areaDm2 : Nat) (c : Conduta) : Prop :=
  match c.fluido with
  | .agua cheia t =>
      (cheia = false ∧ c.aVista = true → classe217n4 l c.classe) ∧
      (1100 < t → classe217n4 l c.classe ∧ regime217n5 c)
  | .liquidoInflamavel => regime217n5 c
  | .gasCombustivel =>
      areaDm2 ≤ 600000 ∧ (∃ d, c.ducto = some d ∧ d.atinge (EI 120)) ∧ c.classeDucto.euro = .A1 ∧ c.ductoVentilado
  | .vapor p => 500 < p → classe217n4 l c.classe ∧ regime217n5 c

/-- Finding that depends on the reading: if «não superior a A2» means not better than A2, class A1
(steel) is forbidden and class F is allowed. No defect if it means not worse: then it is the
opposite. -/
theorem classe_nao_superior_exclui_A1 :
    (¬ classe217n4 .naoMelhor ⟨.A1, 1, 0⟩ ∧ classe217n4 .naoMelhor ⟨.F, 3, 2⟩) ∧
    (classe217n4 .naoPior ⟨.A1, 1, 0⟩ ∧ ¬ classe217n4 .naoPior ⟨.F, 3, 2⟩) := by
  simp [classe217n4, Reacao.naoPior, Euro.ordem]

/-- On the same reading (not better than A2), n.º 8 cannot be met: n.º 4 would exclude class A1 and
n.º 5 requires it, so no pipe with water above 110 °C or steam above 500 kPa complies. -/
theorem classe_nao_superior_n8_impossivel (area : Nat) (c : Conduta)
    (h : (∃ b t, c.fluido = .agua b t ∧ 1100 < t) ∨ ∃ p, c.fluido = .vapor p ∧ 500 < p) :
    ¬ conforme217Conduta .naoMelhor area c := by
  have key : ¬ (classe217n4 .naoMelhor c.classe ∧ regime217n5 c) := by
    rintro ⟨h4, h5⟩
    have hA := h5.2.1
    have h1 := h4.1
    rw [hA] at h1
    simp [Euro.ordem] at h1
  intro hc
  rcases h with ⟨b, t, hf, ht⟩ | ⟨p, hf, hp⟩
  · simp only [conforme217Conduta, hf] at hc; exact key (hc.2 ht)
  · simp only [conforme217Conduta, hf] at hc; exact key (hc hp)

/-- Evacuation by a pavement along the vehicle ramp. -/
structure PasseioRampa where
  ligacaoDirectaExteriorPorRampa : Bool
  larguraUP : Nat
  sobrelevacaoMm : Nat
  /-- exit by a separate door or by a wicket door in the vehicle gate -/
  saidaPermanente : Bool
  portaAbreSentidoEvacuacao : Bool
  trincoInterior : Bool
  chaveExterior : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 219 n.º 1 (vigor 1900-01-01). Evacuation paths of covered parks: clearly marked as article 59 n.º 3 requires, with the
width in whole UP that the number of people needs (`upNecessarias`) and never less than 1 UP. -/
def conforme219Caminho (evidenciado : Bool) (larguraUP upNecessarias : Nat) : Prop :=
  evidenciado ∧ upNecessarias ≤ larguraUP ∧ 1 ≤ larguraUP

/-- Source: Portaria 1532/2008 [anexo] art. 219 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). When evacuation may use the vehicle ramp: the floor has direct access to the
outside by it, along a pavement of at least 1 UP raised 0.08 m, with a permanent exit whose door opens in the direction of evacuation
and has a lock worked by a latch inside and a key outside. -/
def evacuacaoPelaRampa (x : PasseioRampa) : Prop :=
  x.ligacaoDirectaExteriorPorRampa ∧ 1 ≤ x.larguraUP ∧ x.sobrelevacaoMm = 80 ∧ x.saidaPermanente ∧
  x.portaAbreSentidoEvacuacao ∧ x.trincoInterior ∧ x.chaveExterior

/-! ## Hospitals and homes for the elderly (229, 230, 231, 234, 235) -/

/-- Places of use V named in article 229. -/
inductive LocalV
  /-- disinfection and sterilization centre; `oxidoAcetileno`: it uses "óxido de acetileno" -/
  | centralEsterilizacao (oxidoAcetileno : Bool)
  /-- centre or store of portable, fixed or mobile containers of medical gases, total capacity in litres -/
  | gasesMedicinais (litros : Nat)
  | internamento | cuidadosIntensivos | cuidadosEspeciais | blocoOperatorio | blocoPartos | hemodialise
  | cirurgiaAmbulatoria | hospitalDia | examesEspeciais | imagiologia | radioterapia | fisioterapia | urgencias
  | neonatologia
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 229 n.º 1 a), b) (vigor 1900-01-01). Risk class added for use V: C for sterilization with "óxido de acetileno" and for
medical gases above 100 l; D for the fourteen care units listed. `none`: this article adds nothing, and the general classes of
article 10 of DL 220/2008 decide. -/
def riscoEspecifico : LocalV → Option Risco
  | .centralEsterilizacao x => if x then some .C else none
  | .gasesMedicinais l => if 100 < l then some .C else none
  | _ => some .D

/-- A place of use V and where it is. -/
structure SituacaoV where
  risco : Risco
  /-- ward or housing for people with reduced mobility, perception or reaction -/
  internamentoOuAlojamentoLimitados : Bool
  /-- occupied by children up to 3 years old -/
  criancasAte3 : Bool
  /-- operating block, delivery block or intensive care unit -/
  blocoOuCuidadosIntensivos : Bool
  proximoPisoSaida : Bool
  contiguoRiscoC : Bool
  /-- floor relative to the exit floor to a safe place outside (negative: below) -/
  piso : Int
  /-- diagnosis or treatment service with equipment that has to be installed in a basement -/
  equipamentoExigeCave : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 230 n.º 1 a), b), n.º 2 (vigor 2020-08-01). On top of article 11 of DL 220/2008: wards and housing for people with limitations
and places with children up to 3 are on floors near the exit floor; operating and delivery blocks and intensive care are not next to
places of risk C; and places of risk D or E are at or above the exit floor (article 11 n.º 4 of DL 220/2008), except diagnosis or
treatment services whose equipment has to be in a basement. -/
def conforme230 (x : SituacaoV) : Prop :=
  (x.internamentoOuAlojamentoLimitados ∨ x.criancasAte3 → x.proximoPisoSaida) ∧
  (x.blocoOuCuidadosIntensivos → ¬ x.contiguoRiscoC) ∧
  ((x.risco = .D ∨ x.risco = .E) ∧ ¬ x.equipamentoExigeCave → 0 ≤ x.piso)

/-- Spaces that article 231 n.º 2 covers. -/
inductive Espaco231 | blocoOuCuidadosIntensivos | neonatologia | outro
  deriving DecidableEq

/-- Whether "com área superior a 200 m2" qualifies only the neonatal spaces or every place. -/
inductive Leitura231 | soNeonatologia | todos
  deriving DecidableEq

/-- Source: Portaria 1532/2008 [anexo] art. 231 n.º 2 (vigor 2020-08-01). Which spaces must be divided in fire compartments. -/
def exigeSubdivisao (l : Leitura231) (e : Espaco231) (areaDm2 : Nat) : Prop :=
  match e with
  | .blocoOuCuidadosIntensivos => l = .todos → 20000 < areaDm2
  | .neonatologia => 20000 < areaDm2
  | .outro => False

/-- Source: Portaria 1532/2008 [anexo] art. 231 n.º 1, n.º 2 (vigor 2020-08-01). Operating blocks, delivery blocks and intensive care are separated with the classes of quadro
XLII (an input: the table is not in the DB); the spaces of n.º 2 have at least two fire compartments that allow horizontal evacuation
from one to the other. -/
def conforme231 (l : Leitura231) (e : Espaco231) (areaDm2 : Nat) (separacaoQuadroXLII : Bool) (compartimentos : Nat)
    (evacuacaoHorizontalEntreEles : Bool) : Prop :=
  (e = .blocoOuCuidadosIntensivos → separacaoQuadroXLII) ∧
  (exigeSubdivisao l e areaDm2 → 2 ≤ compartimentos ∧ evacuacaoHorizontalEntreEles)

/-- A supply circuit of the installations that operating blocks, delivery blocks and intensive care units cannot do without. -/
structure Circuito where
  independente : Bool
  /-- a break, overload or insulation fault in one circuit does not disturb the others -/
  defeitoNaoPerturbaOutros : Bool
  integridadeTempoNecessario : Bool
  embebidoOuDuctoProprio : Bool
  /-- run inside fire lobbies or protected evacuation paths (article 16 n.º 2) -/
  percursoProtegido : Bool
  /-- time grade of class P or PH, if it has one -/
  classePouPH : Option Nat
  /-- autonomy in minutes of the local emergency source that the circuit feeds, if it feeds one -/
  alimentaFonteEmergencia : Option Nat

/-- Source: Portaria 1532/2008 [anexo] art. 234 n.º 3 (vigor 1900-01-01). The minimum grade does not apply to circuits that feed local emergency sources with an autonomy
of at least 90 minutes. -/
def dispensaEscalao (c : Circuito) : Prop := ∃ a, c.alimentaFonteEmergencia = some a ∧ 90 ≤ a

/-- Source: Portaria 1532/2008 [anexo] art. 234 n.º 1, n.º 2 (vigor 1900-01-01). Circuits independent of any other and protected from faults in others; fire integrity for the
time the installations must work, with article 16: embedded, in their own duct, or of class P or PH with at least 90 minutes
unless n.º 3 applies. -/
def conforme234 (c : Circuito) : Prop :=
  c.independente ∧ c.defeitoNaoPerturbaOutros ∧ c.integridadeTempoNecessario ∧
  (c.percursoProtegido ∨ c.embebidoOuDuctoProprio ∨ ∃ t, c.classePouPH = some t ∧ (90 ≤ t ∨ dispensaEscalao c))

/-- Access to the lift on one floor. -/
structure PatamarAscensor where
  camaraCortaFogo : Bool
  atrioComAcessoDirectoExterior : Bool
  /-- the hall connects to interior spaces other than protected stair shafts -/
  ligaOutrosEspacosInteriores : Bool

/-- A lift for the evacuation of people in beds. -/
structure AscensorCamas where
  cumpreCondicoesGerais : Bool
  patamares : List PatamarAscensor
  cargaKg : Nat
  cabinaLarguraCm : Nat
  cabinaProfundidadeCm : Nat
  portasDeslizantesAutomaticas : Bool
  larguraPortasCm : Nat
  /-- key switch that puts the lift at the exclusive service of the firefighters (article 104 n.º 3) -/
  interruptorBombeiros : Bool
  /-- key and its copy placed as article 104 n.º 4 requires -/
  chavesLocalizadas : Bool
  intercomunicacaoPisoReferencia : Bool
  existePostoSeguranca : Bool
  intercomunicacaoPostoSeguranca : Bool
  energiaEmergencia : Bool

/-- Source: Portaria 1532/2008 [anexo] art. 235 a) to e) (vigor 2020-08-01). Lifts to evacuate people in beds with medical care: a fire lobby on every floor, except halls with direct access to
the outside and no link to interior spaces other than protected stairs; at least 1 600 kg; cabin of at least 1.3 m x 2.4 m; automatic sliding
doors of at least 1.3 m; and the firefighter switch, keys, intercom and emergency power of article 104 n.ºs 3, 4 and 5 h), i). -/
def conforme235 (x : AscensorCamas) : Prop :=
  x.cumpreCondicoesGerais ∧
  (∀ p ∈ x.patamares, p.camaraCortaFogo ∨ (p.atrioComAcessoDirectoExterior ∧ ¬ p.ligaOutrosEspacosInteriores)) ∧
  1600 ≤ x.cargaKg ∧ 130 ≤ x.cabinaLarguraCm ∧ 240 ≤ x.cabinaProfundidadeCm ∧
  x.portasDeslizantesAutomaticas ∧ 130 ≤ x.larguraPortasCm ∧
  x.interruptorBombeiros ∧ x.chavesLocalizadas ∧
  x.intercomunicacaoPisoReferencia ∧ (x.existePostoSeguranca → x.intercomunicacaoPostoSeguranca) ∧ x.energiaEmergencia

end Law.Acts.Portaria_1532_2008.P005
