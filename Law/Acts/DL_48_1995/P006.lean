import Law.Common
import Law.Penal.Especial

/-!
# Código Penal (DL 48/1995 [corpo]), arts. 287–299, 302, 304–307, 318–323

## Formalized
Transport safety 287 (hijacking, with the n.º 4 time windows), 288, 289, 290, 291, 292-A, 293, 294; public order and
peace 295, 296, 297, 298, 299, 302, 304, 305, 306, 307; State and international protection 318, 319, 320, 321, 322, 323.
Every article of the batch is formalized; none is triaged.

## Modelling choices
* Frames, "agravada de um terço" (`agg3`), special attenuation (`att`, art. 73) and dominance come from
  `Law.Penal.Especial`: prison in ticks (1 month = 60, 1 year = 720), fines in days. "até X" starts at the art. 41 n.º 1
  minimum of 1 month; "pena de multa" without a number is the art. 47 n.º 1 range of 10–360 days.
* `none` means: not punished *by that article*. Facts left to judgment are named `Bool` inputs.
* An element whose mental state the article does not mention is intentional (art. 13); arts. 288–291 distinguish the
  mental state of the conduct from that of the danger (`Culpa`). `nenhuma` for the danger means not attributable.
* "se pena mais grave lhe não couber por força de outra disposição legal" is `subsidiaria`: the caller passes the frame
  of the competing provision. "Mais grave" compares the maximum, then the minimum, then the alternative fine
  (`maisGrave`); `maisGrave_of_dominates` shows that this reading never contradicts limit-by-limit dominance.
* Art. 295 n.º 2 (also applied by arts. 297 n.º 2 and 298 n.º 2) limits the concrete penalty, so it is a predicate on
  `Pena` (`Punicao.admite`). Reading: prison is compared with the prison maximum of the act, a fine with its fine
  maximum; where the act carries prison only, any fine is milder; where it carries a fine only, prison is excluded.

## Findings
* `socorro_remissao_desactualizada`: art. 294 n.º 2 aggravates, for emergency drivers, "os crimes previstos na alínea a)
  do n.º 1 e nos n.os 2 e 3 do artigo 291.º". That wording dates from Lei 77/2001, when art. 291 had only three numbers:
  n.º 2 was the negligent danger and n.º 3 the negligent conduct. Lei 59/2007 inserted the unauthorised racing offence as
  n.º 2 and moved the others to n.ºs 3 and 4 ("4 - (Anterior n.º 3.)") without touching art. 294. Read literally, the
  aggravation now catches racing and no longer catches the negligent conduct of n.º 4.
* `via_ferrea_negligencia_sem_perigo`, `lacuna288_depende_da_leitura`: negligent conduct that creates no concrete danger
  is punished on the road (art. 290 n.º 4 refers to "a conduta referida no n.º 1") but not by air, water or rail
  (art. 288 n.º 4 refers to "a conduta referida no n.º 2", the conduct that creates danger), although art. 288 is the
  more severe article whenever both punish (`art288_mais_grave_que_290`). The gap closes if "conduta referida no n.º 2" is
  read as the bare conduct of n.º 1.
* `familiar_literalmente_excluido`: art. 322 n.º 3 protects accompanying or cohabiting family members, but n.º 1 requires
  "encontrando-se o ofendido em Portugal no desempenho de funções oficiais"; a family member without official functions
  of their own never meets that condition. The branch works only if the functions of the official are enough.

## Other properties (not errors)
* `art290_n3_sem_efeito`: negligent danger on the road (n.º 3) has the same frame as no danger at all (n.º 1).
* `art293_leituras`: the two readings of "ou qualquer outro tipo de veículo" differ exactly for a service vehicle that
  is not moving.
* `agravado_dentro_do_art41`, `sequestro_aeronave_com_morte`: with every aggravation of art. 294 no frame passes
  20 years; aircraft hijacking resulting in death reaches exactly 20.
* `embriaguez_abaixo_do_homicidio`, `chefe_atenuado_acima_do_membro`, `retirada_espontanea_nao_isenta`,
  `proteccao_so_altera_crimes_menores`.

## Left out
The driving and flying ban (art. 69), the Government's participation and reciprocity for arts. 321–323 (art. 324), the
armed riot (art. 303), attempt (arts. 22–23) and concurrence (art. 77). The frame of art. 292 is used only as an input
to art. 294.
-/

namespace Law.Acts.DL_48_1995.P006

open Law.Penal.Especial

/-! ## Shared notions -/

/-- Mental state towards the conduct or towards the danger. -/
inductive Culpa | dolo | negligencia | nenhuma
  deriving DecidableEq, Repr

/-- The danger required by arts. 288–291: "perigo para a vida ou para a integridade física de outrem, ou para bens
patrimoniais alheios de valor elevado" ("valor elevado" is the caller's input). -/
structure Perigo where
  vidaDeOutrem : Bool
  integridadeDeOutrem : Bool
  bensAlheiosDeValorElevado : Bool
  deriving DecidableEq, Repr

def Perigo.criado (p : Perigo) : Bool := p.vidaDeOutrem || p.integridadeDeOutrem || p.bensAlheiosDeValorElevado

/-- A fine alternative is graver if absent, or if its maximum (then its minimum) is higher. -/
def multaMaisGrave : Option (Nat × Nat) → Option (Nat × Nat) → Bool
  | none, some _ => true
  | some p, some q => decide (q.2 < p.2) || (decide (p.2 = q.2) && decide (q.1 < p.1))
  | _, none => false

/-- Reading of "pena mais grave": higher prison maximum; on a tie higher minimum; on a tie graver fine alternative. -/
def maisGrave (q b : Frame) : Bool :=
  decide (b.hi < q.hi) ||
    (decide (b.hi = q.hi) && (decide (b.lo < q.lo) || (decide (b.lo = q.lo) && multaMaisGrave q.fine b.fine)))

/-- "se pena mais grave lhe não couber por força de outra disposição legal": the other provision's frame applies when
it is graver, otherwise the article's own frame. -/
def subsidiaria (propria : Frame) (outra : Option Frame) : Frame :=
  match outra with
  | some o => if maisGrave o propria then o else propria
  | none => propria

/-- If one frame is at least as severe in every limit and differs, `maisGrave` says it is graver. -/
theorem maisGrave_of_dominates (q b : Frame) (h : dominates q b = true) (hne : q ≠ b) : maisGrave q b = true := by
  obtain ⟨ql, qh, qf⟩ := q
  obtain ⟨bl, bh, bf⟩ := b
  rcases qf with _ | ⟨q1, q2⟩ <;> rcases bf with _ | ⟨b1, b2⟩ <;>
    simp [dominates, fineGe, maisGrave, multaMaisGrave] at * <;> omega

/-! ## Art. 287 — hijacking -/

/-- `t` is before the event, or the event has not happened. -/
def antesDe (t : Nat) : Option Nat → Bool
  | none => true
  | some e => decide (t < e)

/-- Source: DL 48/1995 [corpo] art. 287 n.º 4 a) (vigor 1998-09-07). Events that delimit a flight: end of boarding,
closing of all outer doors, opening of one of them for disembarking, forced landing and the moment the competent
authority takes charge of the aircraft, people and goods. Times are on any common clock. -/
structure Voo where
  fimEmbarque : Nat
  portasFechadas : Nat
  portaAbertaParaDesembarque : Option Nat
  aterragemForcada : Bool
  autoridadeResponsabilizada : Option Nat

/-- Source: DL 48/1995 [corpo] art. 287 n.º 4 a) (vigor 1998-09-07). In flight from the closing of all outer doors after
boarding until one is opened for disembarking; after a forced landing, until the competent authority takes charge. -/
def Voo.emVoo (v : Voo) (t : Nat) : Bool :=
  decide (max v.fimEmbarque v.portasFechadas ≤ t) &&
    (if v.aterragemForcada then antesDe t v.autoridadeResponsabilizada else antesDe t v.portaAbertaParaDesembarque)

/-- Source: DL 48/1995 [corpo] art. 287 n.º 4 b) (vigor 1998-09-07). A ship is under way from the start of the
preparatory operations for a given voyage, by ground staff or crew, until arrival at the place of destination. -/
structure ViagemNavio where
  inicioOperacoesPreparatorias : Nat
  chegadaAoDestino : Option Nat

def ViagemNavio.emCurso (v : ViagemNavio) (t : Nat) : Bool :=
  decide (v.inicioOperacoesPreparatorias ≤ t) && antesDe t v.chegadaAoDestino

/-- Source: DL 48/1995 [corpo] art. 287 n.º 4 c) e d) (vigor 1998-09-07). A train is running, and a collective passenger
vehicle in transit, from the moment it sets off once passengers have boarded until the moment at which disembarking is
due ("deva ter lugar"). -/
structure Marcha where
  fimEmbarque : Nat
  inicioMarcha : Nat
  desembarqueDevido : Nat

def Marcha.emCurso (m : Marcha) (t : Nat) : Bool :=
  decide (max m.fimEmbarque m.inicioMarcha ≤ t) && decide (t < m.desembarqueDevido)

/-- What is seized or diverted, with its time window. -/
inductive Alvo287
  | aeronave (v : Voo)
  | navio (v : ViagemNavio)
  | comboio (m : Marcha)
  | transporteColectivoPassageiros (m : Marcha)

def Alvo287.emCurso : Alvo287 → Nat → Bool
  | .aeronave v, t => v.emVoo t
  | .navio v, t => v.emCurso t
  | .comboio m, t => m.emCurso t
  | .transporteColectivoPassageiros m, t => m.emCurso t

/-- Source: DL 48/1995 [corpo] art. 287 n.º 1, n.º 2 e n.º 3 (vigor 1998-09-07). Seizing the means of transport, or
diverting it from its normal route, at time `t`: aircraft in flight or ship under way with people on board 5–15 years;
running train with people on board 2–10 years; collective passenger vehicle in transit 1–8 years (n.º 3 does not
require people on board). -/
def art287 (alvo : Alvo287) (t : Nat) (apossouSe desviouDaRota pessoasABordo : Bool) : Option Frame :=
  if (apossouSe || desviouDaRota) && alvo.emCurso t then
    match alvo with
    | .aeronave _ | .navio _ => if pessoasABordo then some (rng (yr 5) (yr 15)) else none
    | .comboio _ => if pessoasABordo then some (rng (yr 2) (yr 10)) else none
    | .transporteColectivoPassageiros _ => some (rng (yr 1) (yr 8))
  else none

/-- A train full of passengers is outside art. 287 until it sets off (n.º 4 c)); an aircraft, by contrast, is already in
flight once its doors are closed, whether or not it has moved (n.º 4 a)). -/
theorem comboio_parado_nao_coberto (m : Marcha) (t : Nat) (a d p : Bool) (h : t < m.inicioMarcha) :
    art287 (.comboio m) t a d p = none := by
  have : ¬ (max m.fimEmbarque m.inicioMarcha ≤ t) := by omega
  simp [art287, Alvo287.emCurso, Marcha.emCurso, this]

/-- After a forced landing, opening a door does not end the flight: while the authority has not taken charge, seizing
the aircraft with people on board is still the 5–15 year crime. -/
theorem aterragem_forcada_continua_em_voo (v : Voo) (t : Nat) (hf : v.aterragemForcada = true)
    (ha : v.autoridadeResponsabilizada = none) (h : max v.fimEmbarque v.portasFechadas ≤ t) :
    art287 (.aeronave v) t true false true = some (rng (yr 5) (yr 15)) := by
  simp [art287, Alvo287.emCurso, Voo.emVoo, hf, ha, antesDe, h]

/-! ## Arts. 288–290 -/

/-- The four forms of attack listed identically in n.º 1 a)–d) of arts. 288 and 290 (the objects of alínea a) differ:
"instalação, material ou sinalização" in art. 288; "via de comunicação, material circulante, obra de arte, instalação
ou sinalização" in art. 290). -/
structure Atentado where
  destruiuOuInutilizouObjectoDaAlineaA : Bool
  colocouObstaculo : Bool
  deuFalsoAvisoOuSinal : Bool
  praticouActoDeQuePossaResultarDesastre : Bool
  deriving DecidableEq, Repr

def Atentado.praticado (a : Atentado) : Bool :=
  a.destruiuOuInutilizouObjectoDaAlineaA || a.colocouObstaculo || a.deuFalsoAvisoOuSinal ||
    a.praticouActoDeQuePossaResultarDesastre

/-- Readings of "a conduta referida no n.º 2" in art. 288 n.º 4: the conduct that creates danger, or the bare conduct
of n.º 1 to which n.º 2 itself refers. -/
inductive Leitura288 | condutaComPerigo | condutaDoN1
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 288 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 2007-09-15). Attack on the safety of air,
water or rail transport: intentional conduct 1–8 years; with intentional danger 3–10; with negligent danger 2–8;
negligent conduct (creating danger, on the literal reading) up to 5 years. -/
def art288 (l : Leitura288) (a : Atentado) (conduta : Culpa) (p : Perigo) (perigo : Culpa) : Option Frame :=
  if !a.praticado then none else
  match conduta with
  | .nenhuma => none
  | .negligencia =>
    if l = .condutaDoN1 || (p.criado && perigo != .nenhuma) then some (upTo (yr 5)) else none
  | .dolo =>
    if !p.criado then some (rng (yr 1) (yr 8)) else
    match perigo with
    | .dolo => some (rng (yr 3) (yr 10))
    | .negligencia => some (rng (yr 2) (yr 8))
    | .nenhuma => some (rng (yr 1) (yr 8))

/-- Source: DL 48/1995 [corpo] art. 289 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Driving a vehicle for air, water or
rail transport while unfit to do so safely, or in gross breach of the driving rules, and thereby creating danger: 1–8
years; danger by negligence, up to 5 years; conduct by negligence, up to 3 years or a fine. Without danger, nothing. -/
def art289 (semCondicoesDeSeguranca violouGrosseiramenteRegras : Bool) (conduta : Culpa) (p : Perigo)
    (perigo : Culpa) : Option Frame :=
  if (semCondicoesDeSeguranca || violouGrosseiramenteRegras) && p.criado then
    match conduta, perigo with
    | .nenhuma, _ | _, .nenhuma => none
    | .dolo, .dolo => some (rng (yr 1) (yr 8))
    | .dolo, .negligencia => some (upTo (yr 5))
    | .negligencia, _ => some (upToM (yr 3))
  else none

/-- Source: DL 48/1995 [corpo] art. 290 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 2007-09-15). Attack on the safety of road
transport: intentional conduct 1–5 years; with intentional danger 2–8; with negligent danger 1–5; negligent conduct of
n.º 1, whether or not danger results, up to 2 years or a fine. -/
def art290 (a : Atentado) (conduta : Culpa) (p : Perigo) (perigo : Culpa) : Option Frame :=
  if !a.praticado then none else
  match conduta with
  | .nenhuma => none
  | .negligencia => some (upToM (yr 2))
  | .dolo =>
    if !p.criado then some (rng (yr 1) (yr 5)) else
    match perigo with
    | .dolo => some (rng (yr 2) (yr 8))
    | .negligencia => some (rng (yr 1) (yr 5))
    | .nenhuma => some (rng (yr 1) (yr 5))

/-- FINDING. The same negligent attack without concrete danger is punished on the road and, on the literal reading of
"a conduta referida no n.º 2", not punished by air, water or rail. -/
theorem via_ferrea_negligencia_sem_perigo (a : Atentado) (p : Perigo) (c : Culpa) (ha : a.praticado = true)
    (hp : p.criado = false) :
    art288 .condutaComPerigo a .negligencia p c = none ∧ art290 a .negligencia p c = some (upToM (yr 2)) := by
  simp [art288, art290, ha, hp]

/-- The two readings of art. 288 n.º 4 differ exactly for a negligent attack without attributable danger. -/
theorem lacuna288_depende_da_leitura (a : Atentado) (conduta : Culpa) (p : Perigo) (c : Culpa) :
    art288 .condutaComPerigo a conduta p c ≠ art288 .condutaDoN1 a conduta p c ↔
      a.praticado = true ∧ conduta = .negligencia ∧ (p.criado = false ∨ c = .nenhuma) := by
  cases ha : a.praticado <;> cases hp : p.criado <;> cases conduta <;> cases c <;> simp [art288, ha, hp]

/-- Whenever art. 288 punishes, its frame is at least as severe as that of art. 290 in every limit. -/
theorem art288_mais_grave_que_290 (l : Leitura288) (a : Atentado) (conduta : Culpa) (p : Perigo) (c : Culpa)
    (f g : Frame) (hf : art288 l a conduta p c = some f) (hg : art290 a conduta p c = some g) :
    dominates f g = true := by
  cases ha : a.praticado <;> cases hp : p.criado <;> cases conduta <;> cases c <;> cases l <;>
    simp [art288, art290, ha, hp] at hf hg <;> subst hf <;> subst hg <;> decide

/-- Art. 290 n.º 3 changes nothing in the frame: an intentional road attack is punished alike whether the agent
negligently created danger or created none. In art. 288 the same step raises the minimum from 1 to 2 years. -/
theorem art290_n3_sem_efeito (a : Atentado) (p q : Perigo) (c : Culpa) (hq : q.criado = false) :
    art290 a .dolo p .negligencia = art290 a .dolo q c := by
  cases ha : a.praticado <;> cases hp : p.criado <;> simp [art290, ha, hp, hq]

/-! ## Art. 291 — dangerous driving -/

/-- The road rules listed in art. 291 n.º 1 b). -/
inductive RegraCirculacao
  | prioridade | obrigacaoDeParar | ultrapassagem | mudancaDeDireccao | passagemDePeoes
  | inversaoEmAutoEstradaOuForaDePovoacao | marchaAtrasEmAutoEstradaOuForaDePovoacao
  | limiteDeVelocidade | circularNaFaixaDaDireita
  deriving DecidableEq, Repr

/-- The causes of unfitness listed in art. 291 n.º 1 a). -/
inductive CausaIncapacidade
  | embriaguez | alcool | estupefacientes | psicotropicos | produtoAnalogo
  | deficienciaFisica | deficienciaPsiquica | fadigaExcessiva
  deriving DecidableEq, Repr

structure Conducao where
  /-- driving a vehicle, with or without an engine, on a public or equivalent road -/
  viaPublicaOuEquiparada : Bool
  /-- why the driver was not fit to drive safely, if so -/
  semCondicoesPor : Option CausaIncapacidade
  /-- listed rules broken grossly -/
  violacoesGrosseiras : List RegraCirculacao
  conduta : Culpa
  perigo : Perigo
  culpaPerigo : Culpa
  /-- unauthorised activities of a sporting or similar nature carried out on the road -/
  actividadeDesportivaNaoAutorizada : Bool
  /-- listed rules that those activities break, grossly or not -/
  regrasVioladasPelaActividade : List RegraCirculacao

/-- The crimes of arts. 291 and 292, at the level at which art. 294 refers to them. -/
inductive CrimeRodoviario | c291_1a | c291_1b | c291_2 | c291_3 | c291_4 | c292
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 291 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 2007-09-15). Which numbers of art. 291 the
driving fulfils. N.º 1: unfit (a) or gross breach of a listed rule (b), creating danger. N.º 2: unauthorised sporting
activity breaking those rules, with no danger and no gross breach required. N.º 3: the danger of n.º 1 by negligence.
N.º 4: the conduct of n.º 1 by negligence. -/
def preenche291 (c : Conducao) : CrimeRodoviario → Bool
  | .c291_1a => c.viaPublicaOuEquiparada && c.semCondicoesPor.isSome && c.perigo.criado &&
      c.conduta == .dolo && c.culpaPerigo == .dolo
  | .c291_1b => c.viaPublicaOuEquiparada && !c.violacoesGrosseiras.isEmpty && c.perigo.criado &&
      c.conduta == .dolo && c.culpaPerigo == .dolo
  | .c291_2 => c.viaPublicaOuEquiparada && c.actividadeDesportivaNaoAutorizada &&
      !c.regrasVioladasPelaActividade.isEmpty && c.conduta == .dolo
  | .c291_3 => c.viaPublicaOuEquiparada && (c.semCondicoesPor.isSome || !c.violacoesGrosseiras.isEmpty) &&
      c.perigo.criado && c.conduta == .dolo && c.culpaPerigo == .negligencia
  | .c291_4 => c.viaPublicaOuEquiparada && (c.semCondicoesPor.isSome || !c.violacoesGrosseiras.isEmpty) &&
      c.perigo.criado && c.conduta == .negligencia && c.culpaPerigo != .nenhuma
  | .c292 => false

/-- Source: DL 48/1995 [corpo] art. 291 n.º 1, n.º 2, n.º 3 e n.º 4 (vigor 2007-09-15). Frames: n.ºs 1 and 2 up to 3
years or a fine; n.º 3 up to 2 years or a fine up to 240 days; n.º 4 up to 1 year or a fine up to 120 days. (The last
line is the frame of the neighbouring crime of driving under the influence, needed by art. 294.) -/
def moldura291 : CrimeRodoviario → Frame
  | .c291_1a | .c291_1b | .c291_2 => upToM (yr 3)
  | .c291_3 => upToF (yr 2) 240
  | .c291_4 => upToF (yr 1) 120
  | .c292 => upToF (yr 1) 120

/-- Racing is punished like n.º 1 without any danger: the same driving without the sporting activity and without danger
is outside art. 291. -/
theorem corrida_dispensa_perigo (c : Conducao) (hp : c.perigo.criado = false) (k : CrimeRodoviario) :
    preenche291 c k = true → k = .c291_2 := by
  cases k <;> simp [preenche291, hp]

/-! ## Art. 292-A — aviation safety staff -/

/-- Source: DL 48/1995 [corpo] art. 292-A n.º 3 (vigor 2023-09-05). "Pessoal crítico para a segurança da aviação
civil"; `fora` is anyone else. -/
inductive FuncaoAviacao
  | tripulacao | pilotoRemoto | manutencao | controladorTrafegoAereo | agenteInformacaoTrafegoAerodromo
  | oficialOperacoesVoo | rastreioDeSeguranca | outroQueCirculeNaAreaDeMovimento | fora
  deriving DecidableEq, Repr

def FuncaoAviacao.pessoalCritico (f : FuncaoAviacao) : Bool := f != .fora

/-- Source: DL 48/1995 [corpo] art. 292-A n.º 1, n.º 2 e n.º 3 (vigor 2023-09-05). Critical staff who, at least by
negligence, carry out their functions with 0,9 g/l of alcohol or more (`taxa` in hundredths of g/l), or under the
influence of substances that disturb their fitness: up to 2 years or a fine up to 240 days, unless a graver penalty
applies. -/
def art292A (f : FuncaoAviacao) (exerceuFuncoes peloMenosNegligencia : Bool) (taxa : Nat)
    (influenciaDeSubstanciaPerturbadora : Bool) (outra : Option Frame) : Option Frame :=
  if f.pessoalCritico && exerceuFuncoes && peloMenosNegligencia &&
      (decide (90 ≤ taxa) || influenciaDeSubstanciaPerturbadora) then
    some (subsidiaria (upToF (yr 2) 240) outra)
  else none

/-! ## Art. 293 — throwing a projectile at a vehicle -/

/-- Readings of "ou qualquer outro tipo de veículo" in n.º 2: a vehicle of any kind in any state, or only a moving
vehicle of any other kind. -/
inductive Leitura293 | mesmoParado | soEmMovimento
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 293 n.º 1 e n.º 2 (vigor 2025-04-18). Throwing a projectile at a moving vehicle for
transport by air, water or land: up to 1 year or a fine up to 120 days. If that vehicle, or any other type of vehicle,
is assigned to an agent of the security forces or services, a prison guard, a firefighter or other civil protection
agent: up to 2 years or a fine up to 240 days. Both only if no graver penalty applies. -/
def art293 (l : Leitura293) (arremessouProjectil emMovimento deTransporteArAguaOuTerra afectoAServicoProtegido : Bool)
    (outra : Option Frame) : Option Frame :=
  let n1 := emMovimento && deTransporteArAguaOuTerra
  if !arremessouProjectil then none
  else if afectoAServicoProtegido && (emMovimento || l == .mesmoParado) then
    some (subsidiaria (upToF (yr 2) 240) outra)
  else if n1 then some (subsidiaria (upToF (yr 1) 120) outra)
  else none

/-- The readings differ exactly for a projectile thrown at a protected service vehicle that is not moving, e.g. a
parked patrol car: up to 2 years on one reading, outside the article on the other. -/
theorem art293_leituras (a m t s : Bool) (o : Option Frame) :
    art293 .mesmoParado a m t s o ≠ art293 .soEmMovimento a m t s o ↔ a = true ∧ s = true ∧ m = false := by
  cases a <;> cases m <;> cases t <;> cases s <;> simp [art293]

/-! ## Art. 294 — aggravation, attenuation and exemption -/

/-- The drivers named in art. 294 n.ºs 1 and 2. -/
inductive Condutor
  | transporteEscolar | ligeiroDeAluguerTransportePublico | pesadoDePassageiros | pesadoDeMercadorias
  | mercadoriasPerigosas | socorroOuEmergencia | outro
  deriving DecidableEq, Repr

/-- The crimes named in art. 294 n.º 2 for emergency drivers, with the numbers read against the art. 291 in force. -/
def crimeDoN2 : CrimeRodoviario → Bool
  | .c291_1a | .c291_2 | .c291_3 | .c292 => true
  | .c291_1b | .c291_4 => false

/-- The same list read against the numbering of art. 291 for which it was written (Lei 77/2001): "n.os 2 e 3" were the
negligent danger and the negligent conduct, which Lei 59/2007 moved to n.ºs 3 and 4. -/
def crimeDoN2Em2001 : CrimeRodoviario → Bool
  | .c291_1a | .c291_3 | .c291_4 | .c292 => true
  | .c291_1b | .c291_2 => false

/-- Source: DL 48/1995 [corpo] art. 294 n.º 1 e n.º 2 (vigor 1900-01-01). In the exercise of the activity, drivers of
school transport, public-hire light vehicles, heavy passenger or goods vehicles and dangerous goods are aggravated for
every crime of arts. 291 and 292; drivers of rescue or emergency vehicles only for art. 291 n.º 1 a), n.ºs 2 and 3, and
art. 292. -/
def agrava294 (c : Condutor) (noExercicioDaActividade : Bool) (k : CrimeRodoviario) : Bool :=
  noExercicioDaActividade && match c with
    | .outro => false
    | .socorroOuEmergencia => crimeDoN2 k
    | _ => true

/-- Source: DL 48/1995 [corpo] art. 294 n.º 1 e n.º 2 (vigor 1900-01-01). The frame of the crime, raised by one third in
both limits when the driver's activity aggravates it. -/
def moldura294 (c : Condutor) (noExercicioDaActividade : Bool) (k : CrimeRodoviario) : Frame :=
  if agrava294 c noExercicioDaActividade k then agg3 (moldura291 k) else moldura291 k

/-- Frame, and whether the court may dispense with the penalty altogether. -/
structure Consequencia where
  moldura : Frame
  dispensaPossivel : Bool
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 294 n.º 3 (vigor 1900-01-01). For arts. 287 to 291, on top of the aggravations of
n.ºs 1–2 (already in `base`): if death or serious injury of another person results and is attributable to the agent
(art. 18), one third more in both limits (art. 285); if the agent voluntarily removed the danger before substantial or
considerable damage, special attenuation, or exemption from penalty (art. 286) when the art. 74 n.º 1 requirements are
met (art. 74 n.º 3). Death or serious injury is substantial damage, so the first case excludes the second. -/
def art294n3 (artigo : Nat) (base : Frame) (morteOuOfensaGraveImputavel removeuPerigoAntesDoDano requisitosArt74 : Bool) :
    Consequencia :=
  if 287 ≤ artigo ∧ artigo ≤ 291 then
    if morteOuOfensaGraveImputavel then ⟨agg3 base, false⟩
    else if removeuPerigoAntesDoDano then ⟨att base, requisitosArt74⟩
    else ⟨base, false⟩
  else ⟨base, false⟩

/-- FINDING. The reference in art. 294 n.º 2 to "n.os 2 e 3 do artigo 291.º" was not updated in 2007. For an emergency
driver on duty, the literal text and the text it was written for differ exactly for racing (now aggravated) and for the
negligent conduct of n.º 4 (no longer aggravated). -/
theorem socorro_remissao_desactualizada (k : CrimeRodoviario) :
    (agrava294 .socorroOuEmergencia true k ≠ crimeDoN2Em2001 k ↔ k = .c291_2 ∨ k = .c291_4) ∧
    moldura294 .socorroOuEmergencia true .c291_2 = agg3 (upToM (yr 3)) ∧
    moldura294 .socorroOuEmergencia true .c291_4 = upToF (yr 1) 120 ∧
    moldura294 .pesadoDePassageiros true .c291_4 = agg3 (upToF (yr 1) 120) := by
  refine ⟨?_, by decide, by decide, by decide⟩
  cases k <;> decide

/-- The frames that arts. 287–290 can produce (`molduras287a290_completa`). -/
def molduras287a290 : List Frame :=
  [rng (yr 5) (yr 15), rng (yr 2) (yr 10), rng (yr 1) (yr 8), rng (yr 3) (yr 10), rng (yr 2) (yr 8), upTo (yr 5),
   rng (yr 1) (yr 5), upToM (yr 3), upToM (yr 2)]

theorem molduras287a290_completa (f : Frame) :
    ((∃ v t a d p, art287 v t a d p = some f) ∨ (∃ l a c p k, art288 l a c p k = some f) ∨
      (∃ s v c p k, art289 s v c p k = some f) ∨ (∃ a c p k, art290 a c p k = some f)) → f ∈ molduras287a290 := by
  rintro (⟨v, t, a, d, p, h⟩ | ⟨l, a, c, p, k, h⟩ | ⟨s, v, c, p, k, h⟩ | ⟨a, c, p, k, h⟩)
  · unfold art287 at h
    split at h
    · cases v <;> cases p <;> simp at h <;> subst h <;> decide
    · simp at h
  · cases ha : a.praticado <;> cases hp : p.criado <;> cases c <;> cases k <;> cases l <;>
      simp [art288, ha, hp] at h <;> subst h <;> decide
  · cases hp : p.criado <;> cases s <;> cases v <;> cases c <;> cases k <;>
      simp [art289, hp] at h <;> subst h <;> decide
  · cases ha : a.praticado <;> cases hp : p.criado <;> cases c <;> cases k <;>
      simp [art290, ha, hp] at h <;> subst h <;> decide

/-- No frame of arts. 287–291 passes the 20-year rule of art. 41 n.º 1 even with the aggravation by result, and for
art. 291 even with both aggravations (at most 5 years and 4 months). -/
theorem agravado_dentro_do_art41 :
    (∀ f ∈ molduras287a290, ∀ a, (art294n3 287 f true a a).moldura.hi ≤ maxPrisonRule) ∧
    (∀ c e k a, (art294n3 291 (moldura294 c e k) true a a).moldura.hi ≤ yr 5 + mo 4) := by
  constructor
  · decide
  · intro c e k a; cases c <;> cases e <;> cases k <;> cases a <;> decide

/-- Hijacking an aircraft with a resulting death: 6 years 8 months to exactly 20 years. -/
theorem sequestro_aeronave_com_morte :
    (art294n3 287 (rng (yr 5) (yr 15)) true false false).moldura = rng (yr 6 + mo 8) (yr 20) := by decide

/-! ## Art. 295 and the cap it shares with arts. 297 and 298 -/

/-- A concrete penalty: prison in ticks or fine in days. -/
inductive Pena | prisao (t : Nat) | multa (dias : Nat)
  deriving DecidableEq, Repr

/-- Statutory maxima of the act committed, incited or praised: prison (ticks) and fine (days), where provided. -/
structure LimitesDoFacto where
  prisaoMax : Option Nat
  multaMax : Option Nat
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 295 n.º 2 (vigor 1900-01-01). "A pena não pode ser superior à prevista para o facto
ilícito típico praticado." -/
def naoSuperiorAoFacto (l : LimitesDoFacto) : Pena → Bool
  | .prisao t => match l.prisaoMax with
    | some m => decide (t ≤ m)
    | none => false
  | .multa d => match l.multaMax with
    | some m => decide (d ≤ m)
    | none => l.prisaoMax.isSome

/-- A frame with the optional ceiling of art. 295 n.º 2. -/
structure Punicao where
  moldura : Frame
  tecto : Option LimitesDoFacto
  deriving DecidableEq, Repr

/-- A concrete penalty is admissible if it lies in the frame and respects the ceiling. -/
def Punicao.admite (u : Punicao) (p : Pena) : Bool :=
  (match p with
    | .prisao t => decide (u.moldura.lo ≤ t) && decide (t ≤ u.moldura.hi)
    | .multa d => match u.moldura.fine with
      | some (a, b) => decide (a ≤ d) && decide (d ≤ b)
      | none => false) &&
  (match u.tecto with
    | some l => naoSuperiorAoFacto l p
    | none => true)

/-- Source: DL 48/1995 [corpo] art. 295 n.º 1 e n.º 2 (vigor 1900-01-01). Whoever, at least by negligence, puts
themselves in a state of non-imputability through alcohol or a toxic substance and commits an unlawful typical act in
that state: up to 5 years or a fine up to 600 days, never above the penalty of the act. -/
def art295 (peloMenosNegligencia inimputavelPorAlcoolOuToxico : Bool) (facto : Option LimitesDoFacto) :
    Option Punicao :=
  if peloMenosNegligencia && inimputavelPorAlcoolOuToxico then
    facto.map fun l => ⟨upToF (yr 5) 600, some l⟩
  else none

/-- How criminal proceedings start. -/
inductive Procedimento | publico | queixa | acusacaoParticular
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 295 n.º 3 (vigor 1900-01-01). Proceedings depend on a complaint or private
prosecution exactly when proceedings for the act itself would. -/
def procedimento295 (doFacto : Procedimento) : Procedimento :=
  match doFacto with
  | .queixa => .queixa
  | .acusacaoParticular => .acusacaoParticular
  | .publico => .publico

/-- A killing that fits art. 131 (8–16 years), committed in such a state, is punished below the homicide
minimum: no admissible prison term reaches it. -/
theorem embriaguez_abaixo_do_homicidio (u : Punicao) (t : Nat)
    (hu : art295 true true (some ⟨some p131.f.hi, none⟩) = some u) (h : u.admite (.prisao t) = true) :
    t < p131.f.lo := by
  simp [art295] at hu
  subst hu
  simp [Punicao.admite, upToF, yr, p131, rng] at *
  omega

/-! ## Arts. 296–299 -/

/-- Source: DL 48/1995 [corpo] art. 296 (vigor 2007-09-15). Using a minor or a mentally incapable person in begging:
up to 3 years of prison, with no alternative fine. -/
def art296 (utilizouNaMendicidade menor pessoaPsiquicamenteIncapaz : Bool) : Option Frame :=
  if utilizouNaMendicidade && (menor || pessoaPsiquicamenteIncapaz) then some (upTo (yr 3)) else none

/-- The public means common to arts. 297 and 298. -/
structure MeioPublico where
  reuniaoPublica : Bool
  meioDeComunicacaoSocial : Bool
  divulgacaoDeEscritoOuReproducaoTecnica : Bool
  deriving DecidableEq, Repr

def MeioPublico.usado (m : MeioPublico) : Bool :=
  m.reuniaoPublica || m.meioDeComunicacaoSocial || m.divulgacaoDeEscritoOuReproducaoTecnica

/-- Own frame with the art. 295 n.º 2 ceiling, unless another provision carries a graver penalty. -/
def comTectoSubsidiaria (propria : Frame) (crime : LimitesDoFacto) (outra : Option Frame) : Punicao :=
  match outra with
  | some o => if maisGrave o propria then ⟨o, none⟩ else ⟨propria, some crime⟩
  | none => ⟨propria, some crime⟩

/-- Source: DL 48/1995 [corpo] art. 297 n.º 1 e n.º 2 (vigor 1900-01-01). Publicly provoking or inciting a specific
crime: up to 3 years or a fine, if no graver penalty applies, and never above the penalty of the crime incited. -/
def art297 (m : MeioPublico) (provocouOuIncitou crimeDeterminado : Bool) (crime : LimitesDoFacto)
    (outra : Option Frame) : Option Punicao :=
  if m.usado && provocouOuIncitou && crimeDeterminado then
    some (comTectoSubsidiaria (upToM (yr 3)) crime outra)
  else none

/-- Source: DL 48/1995 [corpo] art. 298 n.º 1 e n.º 2 (vigor 1900-01-01). Publicly rewarding or praising someone for
having committed a crime, in a way apt to create the danger of another crime of the same kind: up to 6 months or a fine
up to 60 days, if no graver penalty applies, and never above the penalty of the crime praised. -/
def art298 (m : MeioPublico) (recompensouOuLouvouPorCrimePraticado adequadoACriarPerigoDeCrimeDaMesmaEspecie : Bool)
    (crime : LimitesDoFacto) (outra : Option Frame) : Option Punicao :=
  if m.usado && recompensouOuLouvouPorCrimePraticado && adequadoACriarPerigoDeCrimeDaMesmaEspecie then
    some (comTectoSubsidiaria (upToF (mo 6) 60) crime outra)
  else none

/-- The ceiling shortens the prison frame of incitement exactly when the crime incited has a maximum below 3 years:
some term inside the art. 297 frame is then inadmissible. -/
theorem tecto297_actua_iff (m : MeioPublico) (hm : m.usado = true) (x : Nat) (f : Option Nat) :
    (∃ u, art297 m true true ⟨some x, f⟩ none = some u ∧
      ∃ t, minPrison ≤ t ∧ t ≤ yr 3 ∧ u.admite (.prisao t) = false) ↔ x < yr 3 := by
  simp [art297, hm, comTectoSubsidiaria, Punicao.admite, naoSuperiorAoFacto, upToM, upToF]
  constructor
  · rintro ⟨t, h1, h2, h3⟩
    have := h3 h1 h2
    omega
  · intro h
    exact ⟨yr 3, by decide, Nat.le_refl _, fun _ _ => h⟩

/-- Source: DL 48/1995 [corpo] art. 299 n.º 5 (vigor 2007-09-15). A group, organisation or association exists with at
least three people acting in concert over a certain period of time. -/
def existeAssociacao (pessoas : Nat) (actuacaoConcertada duranteCertoPeriodo : Bool) : Bool :=
  decide (3 ≤ pessoas) && actuacaoConcertada && duranteCertoPeriodo

structure Associacao where
  pessoas : Nat
  actuacaoConcertada : Bool
  duranteCertoPeriodo : Bool
  /-- purpose or activity directed at committing one or more crimes -/
  dirigidaAPraticaDeCrimes : Bool

structure Papel where
  promoveuOuFundou : Bool
  fazParte : Bool
  apoiou : Bool
  chefiaOuDirige : Bool

/-- Source: DL 48/1995 [corpo] art. 299 n.º 1, n.º 2, n.º 3 e n.º 5 (vigor 2007-09-15). Leading or directing a criminal
association: 2–8 years; promoting, founding, belonging to or supporting it: 1–5 years. -/
def art299 (a : Associacao) (p : Papel) : Option Frame :=
  if existeAssociacao a.pessoas a.actuacaoConcertada a.duranteCertoPeriodo && a.dirigidaAPraticaDeCrimes then
    if p.chefiaOuDirige then some (rng (yr 2) (yr 8))
    else if p.promoveuOuFundou || p.fazParte || p.apoiou then some (rng (yr 1) (yr 5))
    else none
  else none

/-- Source: DL 48/1995 [corpo] art. 299 n.º 4 (vigor 2007-09-15). What the court may apply (`none` = no punishment). If
the agent prevents, or seriously tries to prevent, the continuation of the association, or reports its existence so that
the authority can avoid the crimes, the penalty "pode" be specially attenuated or not imposed; otherwise only the frame. -/
def opcoes299 (base : Frame) (impediuContinuacao esforcouSeSeriamente comunicouATempoDeEvitarCrimes : Bool) :
    List (Option Frame) :=
  if impediuContinuacao || esforcouSeSeriamente || comunicouATempoDeEvitarCrimes then
    [some base, some (att base), none]
  else [some base]

/-- The attenuated ceiling of a cooperating leader (5 years 4 months) is still above the ordinary ceiling of a member
who does not cooperate (5 years), while the attenuated minimum falls to 1 month for both. -/
theorem chefe_atenuado_acima_do_membro :
    att (rng (yr 2) (yr 8)) = upTo (yr 5 + mo 4) ∧ (rng (yr 1) (yr 5)).hi < (att (rng (yr 2) (yr 8))).hi ∧
      (att (rng (yr 1) (yr 5))).lo = (att (rng (yr 2) (yr 8))).lo := by decide

/-! ## Arts. 302–307 -/

structure Motim where
  tomouParte : Bool
  /-- violence against people or property was committed collectively during the riot -/
  violenciasColectivas : Bool
  provocouOuDirigiuMotim : Bool
  /-- withdrew by order or admonition of the authority -/
  retirouSePorOrdemOuAdmoestacao : Bool
  cometeuOuProvocouViolencia : Bool
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 302 n.º 1, n.º 2 e n.º 3 (vigor 1900-01-01). Taking part in a riot with collective
violence: up to 1 year or a fine up to 120 days, if no graver penalty applies; having provoked or directed the riot: up
to 3 years or a fine; no punishment for whoever withdrew by order or admonition of the authority without having
committed or provoked violence. -/
def art302 (m : Motim) (outra : Option Frame) : Option Frame :=
  if !(m.tomouParte && m.violenciasColectivas) then none
  else if m.retirouSePorOrdemOuAdmoestacao && !m.cometeuOuProvocouViolencia then none
  else if m.provocouOuDirigiuMotim then some (upToM (yr 3))
  else some (subsidiaria (upToF (yr 1) 120) outra)

/-- N.º 3 exempts only a withdrawal "por ordem ou admoestação da autoridade": a peaceful participant who left the riot
without being told to is, on the letter of the article, punished like one who stayed. -/
theorem retirada_espontanea_nao_isenta (m : Motim) (o : Option Frame) (ht : m.tomouParte = true)
    (hv : m.violenciasColectivas = true) (hr : m.retirouSePorOrdemOuAdmoestacao = false) :
    (art302 m o).isSome = true := by
  cases hp : m.provocouOuDirigiuMotim <;> simp [art302, ht, hv, hr, hp]

/-- Source: DL 48/1995 [corpo] art. 304 n.º 1 e n.º 2 (vigor 1900-01-01). Not obeying a lawful order to leave a public
gathering, given by a competent authority with the warning that disobedience is a crime: up to 1 year or a fine up to
120 days; for a promoter of the gathering, up to 2 years or a fine up to 240 days. -/
def art304 (desobedeceu ordemLegitima autoridadeCompetente advertenciaDeCrime promotor : Bool) : Option Frame :=
  if desobedeceu && ordemLegitima && autoridadeCompetente && advertenciaDeCrime then
    some (if promotor then upToF (yr 2) 240 else upToF (yr 1) 120)
  else none

/-- Source: DL 48/1995 [corpo] art. 305 (vigor 1900-01-01). Causing alarm or unrest among the population by threatening
a crime or by falsely making people believe that one will be committed: up to 2 years or a fine up to 240 days. -/
def art305 (ameacouComCrime fezCrerSimuladamenteCrime causouAlarmeNaPopulacao : Bool) : Option Frame :=
  if (ameacouComCrime || fezCrerSimuladamenteCrime) && causouAlarmeNaPopulacao then some (upToF (yr 2) 240) else none

/-- Source: DL 48/1995 [corpo] art. 306 (vigor 1995-10-01). Abusive use of an alarm or rescue signal or call, or falsely
making people believe that help is needed because of a disaster, danger or collective need: up to 1 year (printed "l
ano") or a fine up to 120 days. -/
def art306 (usoAbusivoDeSinalOuChamada simulouNecessidadeDeAuxilio : Bool) : Option Frame :=
  if usoAbusivoDeSinalOuChamada || simulouNecessidadeDeAuxilio then some (upToF (yr 1) 120) else none

/-- Source: DL 48/1995 [corpo] art. 307 n.º 1 e n.º 2 (vigor 1900-01-01). Unlawfully using, with intent to make others
believe that it belongs to the agent, a designation, sign, uniform or dress of a public-service function, national or
foreign: up to 6 months or a fine up to 60 days; if it is exclusive to someone who exercises public authority, up to 1
year or a fine up to 120 days. -/
def art307 (utilizou ilegitimamente intencaoDeFazerCrerQueLhePertence proprioDeFuncaoPublica
    privativoDeAutoridadePublica : Bool) : Option Frame :=
  if utilizou && ilegitimamente && intencaoDeFazerCrerQueLhePertence && proprioDeFuncaoPublica then
    some (if privativoDeAutoridadePublica then upToF (yr 1) 120 else upToF (mo 6) 60)
  else none

/-! ## Arts. 318–323 -/

/-- Source: DL 48/1995 [corpo] art. 318 n.º 1 e n.º 2 (vigor 1900-01-01). Falsifying, taking, destroying, disabling,
making disappear or concealing evidence of a fact on relations between Portugal and a foreign State or international
organisation, apt to endanger national rights or interests: 1–8 years. If "a acção" takes the form of removing,
moving, falsely placing, making unrecognisable or suppressing boundary marks of Portuguese territory: up to 3 years
(read as a milder form of the n.º 1 action, whose elements it keeps). -/
def art318 (falsificouOuSuprimiuMeioDeProva factoDeRelacoesExternas adequadoAPorEmPerigoInteressesNacionais
    accaoSobreMarcosDoTerritorio : Bool) : Option Frame :=
  if falsificouOuSuprimiuMeioDeProva && factoDeRelacoesExternas && adequadoAPorEmPerigoInteressesNacionais then
    some (if accaoSobreMarcosDoTerritorio then upTo (yr 3) else rng (yr 1) (yr 8))
  else none

/-- Source: DL 48/1995 [corpo] art. 319 n.º 1 (vigor 1900-01-01). An official representative of the Portuguese State
who, with intent to harm national rights or interests, (a) conducts State business with a foreign government or
international organisation, or (b) makes commitments to them without due authorisation: 1–8 years. The lack of
authorisation is an element of b) only. -/
def art319 (representaOficialmente intencaoDePrejuizo conduziuNegocioDeEstado assumiuCompromissos
    devidamenteAutorizado : Bool) : Option Frame :=
  if representaOficialmente && intencaoDePrejuizo &&
      (conduziuNegocioDeEstado || (assumiuCompromissos && !devidamenteAutorizado)) then
    some (rng (yr 1) (yr 8))
  else none

/-- Source: DL 48/1995 [corpo] art. 319 n.º 2 (vigor 1900-01-01). Proceedings depend on a report ("participação") by the
Portuguese Government. -/
def podeProceder319 (crime : Option Frame) (participacaoDoGoverno : Bool) : Bool := crime.isSome && participacaoDoGoverno

/-- Source: DL 48/1995 [corpo] art. 320 (vigor 1998-09-07). In Portuguese territory, usurping functions and performing,
in favour of a foreign State or its agent, an act reserved to Portuguese authority: up to 5 years, if no graver penalty
applies. -/
def art320 (emTerritorioPortugues comUsurpacaoDeFuncoes aFavorDeEstadoEstrangeiroOuAgente
    actoPrivativoDeAutoridadePortuguesa : Bool) (outra : Option Frame) : Option Frame :=
  if emTerritorioPortugues && comUsurpacaoDeFuncoes && aFavorDeEstadoEstrangeiroOuAgente &&
      actoPrivativoDeAutoridadePortuguesa then some (subsidiaria (upTo (yr 5)) outra)
  else none

/-- Source: DL 48/1995 [corpo] art. 321 (vigor 1998-09-07). In Portuguese territory, acts leading to the unlawful
handing over of a person, national or foreign, to a foreign State, its agent or any public or private entity in that
State, using violence or fraud: up to 5 years, if no graver penalty applies. -/
def art321 (emTerritorioPortugues factosConducentesAEntregaIlicita aEstadoAgenteOuEntidadeDesseEstado violencia fraude :
    Bool) (outra : Option Frame) : Option Frame :=
  if emTerritorioPortugues && factosConducentesAEntregaIlicita && aEstadoAgenteOuEntidadeDesseEstado &&
      (violencia || fraude) then some (subsidiaria (upTo (yr 5)) outra)
  else none

/-- Source: DL 48/1995 [corpo] art. 322 n.º 3 a) e b) (vigor 1900-01-01). The victims: (a) Head of State (including a
member of a collegiate body with those functions), Head of Government or Foreign Minister, and the family members who
accompany them; (b) representative or official of a foreign State or agent of an international organisation with special
protection under international law at the time of the crime, and the family members who live with them. -/
inductive Ofendido
  | chefeDeEstadoGovernoOuMNE
  | familiarDeChefe (acompanhaO : Bool)
  | representanteOuAgente (proteccaoEspecialNoMomento : Bool)
  | familiarDeRepresentante (proteccaoEspecialDoRepresentante viveComEle : Bool)
  | outro
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 322 n.º 3 a) e b) (vigor 1900-01-01). Who enjoys international protection. -/
def Ofendido.protegido : Ofendido → Bool
  | .chefeDeEstadoGovernoOuMNE => true
  | .familiarDeChefe acompanha => acompanha
  | .representanteOuAgente p => p
  | .familiarDeRepresentante p vive => p && vive
  | .outro => false

def Ofendido.familiar : Ofendido → Bool
  | .familiarDeChefe _ | .familiarDeRepresentante _ _ => true
  | _ => false

/-- Readings of "encontrando-se o ofendido em Portugal no desempenho de funções oficiais" for a family member: the
victim personally, or also through the functions of the official whose relative the victim is. -/
inductive Leitura322 | literal | atravesDoTitular
  deriving DecidableEq, Repr

def condicaoFuncional (l : Leitura322) (o : Ofendido) (ofendidoEmFuncoes titularEmFuncoes : Bool) : Bool :=
  ofendidoEmFuncoes || (l == .atravesDoTitular && o.familiar && titularEmFuncoes)

inductive Ofensa322 | vidaIntegridadeOuLiberdade | honra
  deriving DecidableEq, Repr

/-- Source: DL 48/1995 [corpo] art. 322 n.º 1 e n.º 2 (vigor 1900-01-01). Against a protected person who is in Portugal in
the performance of official functions: attack on life, physical integrity or freedom 1–8 years; offence to honour up to
2 years or a fine. Both only if no graver penalty applies. -/
def art322 (l : Leitura322) (o : Ofendido) (emPortugal ofendidoEmFuncoes titularEmFuncoes : Bool) (x : Ofensa322)
    (outra : Option Frame) : Option Frame :=
  if o.protegido && emPortugal && condicaoFuncional l o ofendidoEmFuncoes titularEmFuncoes then
    match x with
    | .vidaIntegridadeOuLiberdade => some (subsidiaria (rng (yr 1) (yr 8)) outra)
    | .honra => some (subsidiaria (upToM (yr 2)) outra)
  else none

/-- FINDING. On the literal reading, a family member with no official functions of their own is never covered by art. 322
n.ºs 1–2, although n.º 3 lists them as protected; they are covered if the official's functions are enough. -/
theorem familiar_literalmente_excluido (o : Ofendido) (x : Ofensa322) (outra : Option Frame) (p t : Bool) :
    art322 .literal o p false t x outra = none ∧
    (o.familiar = true → o.protegido = true →
      (art322 .atravesDoTitular o true false true x outra).isSome = true) := by
  constructor
  · simp [art322, condicaoFuncional]
  · intro h1 h2
    cases x <;> simp [art322, condicaoFuncional, h1, h2]

/-- The special protection only changes the penalty of the lesser crimes: for simple assault (art. 143 n.º 1) the frame
becomes 1–8 years, but homicide (131), serious assault (144) and aggravated deprivation of liberty (158 n.º 2) are
graver and keep their ordinary frame. -/
theorem proteccao_so_altera_crimes_menores :
    let r := fun f => art322 .literal .chefeDeEstadoGovernoOuMNE true true true .vidaIntegridadeOuLiberdade (some f)
    r p143_1.f = some (rng (yr 1) (yr 8)) ∧ r p131.f = some p131.f ∧ r p144.f = some p144.f ∧
      r p158_2.f = some p158_2.f := by decide

/-- Source: DL 48/1995 [corpo] art. 323 (vigor 1900-01-01). Publicly insulting, by words, gestures, dissemination of
writing or another means of communication with the public, the official flag or another symbol of sovereignty of a
foreign State, or of an international organisation of which Portugal is a member: up to 1 year or a fine up to 120 days. -/
def art323 (publicamentePorMeioPrevisto injuriouBandeiraOuSimbolo deEstadoEstrangeiro deOrganizacaoInternacional
    portugalMembroDaOrganizacao : Bool) : Option Frame :=
  if publicamentePorMeioPrevisto && injuriouBandeiraOuSimbolo &&
      (deEstadoEstrangeiro || (deOrganizacaoInternacional && portugalMembroDaOrganizacao)) then
    some (upToF (yr 1) 120)
  else none

end Law.Acts.DL_48_1995.P006
