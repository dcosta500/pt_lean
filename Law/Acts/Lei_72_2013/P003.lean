import Law.Common

/-!
# Código da Estrada (Lei n.º 72/2013, anexo) — batch 003: loading, lights, emergency vehicles, level crossings, parking, motorways, reserved lanes

## Formalized
All 24 articles of the batch: 53 to 56 (general rules for entering/leaving, passengers, children, load), 57 and 58
(forbidden traffic, special authorisation), 59 to 63 (lights), 64 and 65 (emergency vehicles and giving way to them),
67 and 68 (level crossings), 70 and 71 (parking), 72 to 74 (motorways), 76 to 78 (reserved roads, lanes and tracks),
79 (pollution).

## Modelling choices
* Money is in cents; `euros lo hi` builds a coima frame from whole euros. A function `coimaNN` gives the frame of the
  conduct described by its inputs (`none`: no coima from that article). Frames are never added up here. Where the
  statute says "por cada pessoa / criança" the function gives the frame for one person and a separate count says how
  many persons.
* Judgments of fact ("com segurança", "devidamente", "perigo ou embaraço") are `Bool` inputs. Limits that the statute
  leaves to a regulation (weights, dimensions, smoke) are inputs.
* Distances are in metres, the height of a load in centimetres (4 m = `400`).
* The rules of the article are modelled as they stand, without signs or orders of agents (which prevail, artigo 7.º).

## Readings
* 53 n.º 2: the exception "salvo se o veículo estiver devidamente estacionado e ... não ocuparem a faixa" lifts only
  the duty to be quick; the duty to cause no danger or hindrance is always there ("sempre").
* 54 n.º 6: a person counts when he/she is above the capacity, when transported so as to compromise safety, or when
  outside the seats without the exception of n.º 4; who is "above the capacity" is a fact per person.
* 55 n.º 1: "desde que tenham altura inferior a 135 cm" is cumulative with "menos de 12 anos". 55 n.º 4 lifts only
  "adaptado ao seu tamanho e peso" (the "parte final"); the restraint must still be approved. n.º 5 lifts n.os 1 to 4
  when the child is not in a front seat.
* 58 n.º 5: the eight days run from the inspection, in plain days.
* 61 n.º 1: "durante a paragem ou o estacionamento" (a) and "durante a paragem ou detenção da marcha" (b) are one fact
  (`parado`). The condition "em locais cuja iluminação permita ... 100 m" of b) is read as qualifying every case
  of b) (`LeituraB.todos`); the other reading, qualifying only the meeting with others, is `LeituraB.soCruzamento`
  and the two differ (`leituras61_diferem`). The fog lights of d) are cumulative with the others.
* 62 n.º 3: "a avaria nas luzes" is read literally (any breakdown) or, as a parameter, only when the lights are
  mandatory under artigo 61.º n.º 1.
* 63: n.º 4 refers back only to n.º 3, so there is no fall-back to the presence lights in n.os 1 and 2.
* 65 n.º 3: on a motorway the driver does not keep right but leaves the verge free; with bus corridors n.º 2 does
  not apply at all.
* 72 n.º 1: "de cilindrada não superior a 50 cm3" qualifies motorcycles and tricycles, not mopeds or quadricycles.
* 74 n.º 1: "cujo comprimento exceda 7 m" qualifies both "veículos pesados de mercadorias" and "conjuntos"
  (`sujeito74` with the parameter `compAmbos`).
* 78 n.º 1 ("preferencialmente"): deviation counts only without an acceptable reason (`motivoAtendivel`).
* 78 n.º 3: the exception for a set not wider than 1 m lifts both the vehicles with more than two wheels not in line
  and those with a trailer.

## Findings
None. Apparent overlaps were checked against the other paragraphs: 59 n.º 4 c) leaves 62 n.º 2 aside, and 62 n.º 4
carries the higher frame where lights are mandatory; 61 n.º 5 ceases in favour of n.º 6; 72 n.º 3 and 4 have disjoint
cases.

## Left out
* The text of 54 n.º 2 c) (local regulations), 56 n.º 4 and 58 n.os 1 to 4 (regulations, definition of "objeto
  indivisível", guarantees), 59 n.º 1, 60 n.º 2 (descriptions of the signalling lights), 70 n.os 2 and 4, 73's detail of
  lane use beyond the stated duties.
* Accessory sanctions and the classification as grave or muito grave (artigos 145.º and 146.º).
-/

namespace Law.Acts.Lei_72_2013.P003

/-! ## Shared -/

/-- A coima frame, in cents. -/
structure Coima where
  minC : Cents
  maxC : Cents
  deriving DecidableEq, Repr

/-- A frame from whole euros. -/
def euros (lo hi : Nat) : Coima := ⟨lo * 100, hi * 100⟩

/-- The frame `c` when the rule is broken. -/
def se (infracao : Bool) (c : Coima) : Option Coima := if infracao then some c else none

/-- Which side of the carriageway. -/
inductive Lado | direito | esquerdo deriving DecidableEq, Repr

/-! ## 53 — general rules -/

/-- Source: Lei 72/2013 [anexo] art. 53 n.º 1 (vigor 1900-01-01). Entering, leaving, loading, unloading or opening doors is forbidden unless the vehicle is completely immobilised. -/
def infracao53_1 (entraSaiCarregaOuAbre imobilizado : Bool) : Bool :=
  entraSaiCarregaOuAbre && !imobilizado

/-- Source: Lei 72/2013 [anexo] art. 53 n.º 2 (vigor 1900-01-01). Entering/leaving and loading/unloading must be as quick as possible, unless the vehicle is properly parked and persons or load stay off the carriageway; never so as to cause danger or hindrance. -/
def infracao53_2 (operacao rapida estacionadoDevidamente ocupaFaixa causaPerigoOuEmbaraco : Bool) : Bool :=
  operacao && ((!rapida && !(estacionadoDevidamente && !ocupaFaixa)) || causaPerigoOuEmbaraco)

/-- Source: Lei 72/2013 [anexo] art. 53 n.º 3 (vigor 1900-01-01). Breach of n.os 1 or 2: 30 to 150 euros. -/
def coima53 (inf1 inf2 : Bool) : Option Coima := se (inf1 || inf2) (euros 30 150)

/-- Properly parked and clear of the carriageway: no duty of speed, but the danger limit remains. -/
theorem estacionado_livre_so_perigo (rapida : Bool) :
    infracao53_2 true rapida true false false = false ∧ infracao53_2 true rapida true false true = true := by
  cases rapida <;> decide

/-! ## 54 — carriage of persons -/

/-- Role of a person getting in or out. -/
inductive Papel54 | condutor | passageiroBancoFrente | outro deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Exceptions to the side rule: the driver when the wheel is on the side opposite to the stop; front-seat passengers when the wheel is on the stop side; cases of local regulations for public transport. -/
def excecao54_2 (papel : Papel54) (volante ladoParagem : Lado) (regulamentoLocalTransporteColetivo : Bool) : Bool :=
  (papel == .condutor && volante != ladoParagem) ||
  (papel == .passageiroBancoFrente && volante == ladoParagem) ||
  regulamentoLocalTransporteColetivo

/-- Source: Lei 72/2013 [anexo] art. 54 n.º 1 (vigor 1900-01-01). People enter and leave by the side on which the vehicle is stopped or parked, unless an exception of n.º 2 applies. -/
def infracao54_1 (ladoParagem ladoUsado : Lado) (excecao : Bool) : Bool :=
  ladoUsado != ladoParagem && !excecao

/-- A person carried in a vehicle. -/
structure Pessoa54 where
  /-- One of the persons above the capacity of the vehicle. -/
  alemDaLotacao : Bool
  /-- Transported so as to compromise safety of the vehicle or of driving. -/
  comprometeSeguranca : Bool
  foraDosAssentos : Bool
  /-- Special legislation or exceptional conditions fixed in regulation allow it. -/
  excecaoEspecialOuRegulamento : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 54 n.os 3 e 4 (vigor 1900-01-01). A person is improperly transported when above capacity or compromising safety (n.º 3), or outside the seats without exception (n.º 4). -/
def indevida54 (p : Pessoa54) : Bool :=
  p.alemDaLotacao || p.comprometeSeguranca || (p.foraDosAssentos && !p.excecaoEspecialOuRegulamento)

/-- Number of persons improperly transported. -/
def nIndevidas54 (ps : List Pessoa54) : Nat := ps.countP indevida54

/-- Source: Lei 72/2013 [anexo] art. 54 n.º 5 (vigor 1900-01-01). Breach of n.º 1: 30 to 150 euros. -/
def coima54_5 (inf : Bool) : Option Coima := se inf (euros 30 150)

/-- Source: Lei 72/2013 [anexo] art. 54 n.º 6 (vigor 1900-01-01). Breach of n.os 3 and 4: 60 to 300 euros for each person improperly transported. -/
def coima54_6PorPessoa : Coima := euros 60 300

/-- Source: Lei 72/2013 [anexo] art. 54 n.º 6 (vigor 1900-01-01). The vehicle stays immobilised until the situation is regularised: exactly when some person is improperly transported. -/
def imobilizado54_6 (ps : List Pessoa54) : Bool := 0 < nIndevidas54 ps

/-! ## 55 — children in cars -/

inductive Lugar55 | frente | retaguarda deriving DecidableEq, Repr

structure Crianca55 where
  idade : Nat
  alturaCm : Nat
  lugar : Lugar55
  retencaoHomologada : Bool
  retencaoAdaptada : Bool
  retencaoVirada : Bool
  airbagFrontalAtivo : Bool
  deficienciaGrave : Bool
  retencaoTemEmContaNecessidades : Bool
  prescritoPorMedicoEspecialista : Bool
  deriving DecidableEq, Repr

structure Automovel55 where
  comCintos : Bool
  temBancoRetaguarda : Bool
  cintosNaRetaguarda : Bool
  /-- Public transport, TVDE or patient transport (n.º 5). -/
  servicoEspecial : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 55 n.º 1 (vigor 2021-01-08). The rules apply to children under 12 and under 135 cm in cars with seat belts. -/
def abrangida55 (c : Crianca55) (a : Automovel55) : Bool := a.comCintos && c.idade < 12 && c.alturaCm < 135

/-- Source: Lei 72/2013 [anexo] art. 55 n.º 4 (vigor 2021-01-08). Seriously disabled children may use a restraint not adapted to size and weight if it meets their needs and a specialist doctor prescribed it. -/
def dispensaAdaptacao55_4 (c : Crianca55) : Bool :=
  c.deficienciaGrave && c.retencaoTemEmContaNecessidades && c.prescritoPorMedicoEspecialista

/-- Source: Lei 72/2013 [anexo] art. 55 n.º 1 (vigor 2021-01-08). The child must be held by an approved restraint adapted to size and weight (n.º 4 lifts the adaptation). -/
def retencaoOk55 (c : Crianca55) : Bool := c.retencaoHomologada && (c.retencaoAdaptada || dispensaAdaptacao55_4 c)

/-- Source: Lei 72/2013 [anexo] art. 55 n.º 2 (vigor 2021-01-08). Exceptions to the rear seat: under 3 in a rear-facing restraint with the front airbag off; 3 or more when the car has no rear seat belts or no rear seat. -/
def excecaoRetaguarda55 (c : Crianca55) (a : Automovel55) : Bool :=
  (c.idade < 3 && c.retencaoVirada && !c.airbagFrontalAtivo) ||
  (3 ≤ c.idade && (!a.temBancoRetaguarda || !a.cintosNaRetaguarda))

/-- Source: Lei 72/2013 [anexo] art. 55 n.os 1 a 3 (vigor 2021-01-08). Breach of the restraint rule, of the rear-seat rule, or carrying a child under 3 in a car without seat belts. -/
def infracaoRegras55 (c : Crianca55) (a : Automovel55) : Bool :=
  (abrangida55 c a && !retencaoOk55 c) ||
  (abrangida55 c a && c.lugar == .frente && !excecaoRetaguarda55 c a) ||
  (!a.comCintos && c.idade < 3)

/-- Source: Lei 72/2013 [anexo] art. 55 n.os 5 e 6 (vigor 2021-01-08). Special services (public transport, TVDE, patient transport) may carry children without n.os 1 to 4 if not in the front seats; otherwise a breach costs 120 to 600 euros per child. -/
def coima55 (c : Crianca55) (a : Automovel55) : Option Coima :=
  se (!(a.servicoEspecial && c.lugar != .frente) && infracaoRegras55 c a) (euros 120 600)

/-- A child of 135 cm or more, or of 12 or more, is outside n.os 1 and 2 (and with seat belts also outside n.º 3 only from 3 years). -/
theorem crianca_alta_sem_regra (c : Crianca55) (a : Automovel55) (h : 135 ≤ c.alturaCm) :
    infracaoRegras55 c a = (!a.comCintos && c.idade < 3) := by
  have : abrangida55 c a = false := by simp [abrangida55]; intro _ _; omega
  simp [infracaoRegras55, this]

/-- Where the car has a rear seat with belts, the exceptions of n.º 2 are mutually exclusive by age and cut off at 3. -/
theorem excecao55_corte_aos_3 (c : Crianca55) (a : Automovel55) (hb : a.temBancoRetaguarda = true)
    (hc : a.cintosNaRetaguarda = true) :
    excecaoRetaguarda55 c a = (c.idade < 3 && c.retencaoVirada && !c.airbagFrontalAtivo) := by
  simp [excecaoRetaguarda55, hb, hc]

/-! ## 56 — load -/

inductive TipoVeiculo56 | passageiros | mercadorias | outro deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 56 n.º 1 (vigor 1900-01-01). Loading and unloading is done from the rear or from the side of the carriageway next to which the vehicle is stopped or parked. -/
def cumpre56_1 (pelaRetaguarda pelaFaixaJuntoAoLimite : Bool) : Bool := pelaRetaguarda || pelaFaixaJuntoAoLimite

/-- Source: Lei 72/2013 [anexo] art. 56 n.º 2 (vigor 1900-01-01). Traffic of vehicles or animals loaded so as to endanger or hinder others, or damage pavements, installations, works or bordering buildings, is forbidden. -/
def infracao56_2 (perigoOuEmbaracoParaUtentes danificaPavimentosOuBens : Bool) : Bool :=
  perigoOuEmbaracoParaUtentes || danificaPavimentosOuBens

/-- How the load is arranged. -/
structure Carga56 where
  tipo : TipoVeiculo56
  equilibrada : Bool
  /-- b): cannot fall, sway dangerously or throw debris. -/
  segura : Bool
  naoReduzVisibilidade : Bool
  naoArrasta : Bool
  capacidadeAnimaisRespeitada : Bool
  alturaCm : Nat
  /-- g), passenger vehicles: does not impair identification of signals, lights or plate. -/
  naoPrejudicaIdentificacao : Bool
  ultrapassaContornosEnvolventes : Bool
  /-- h), goods vehicles: exceeds the box in length or width. -/
  ultrapassaCaixa : Bool
  /-- Exceptional conditions fixed in regulation (g and h). -/
  excecaoRegulamento : Bool
  granel : Bool
  excedeBordoSuperior : Bool
  indivisivelEmPlataformaAberta : Bool
  usaCintasOuAnalogo : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 56 n.º 3 (vigor 1900-01-01). Items a) to j): balance, security, visibility, no dragging, animals' capacity, at most 4 m high, the rules for passenger and goods vehicles, bulk goods, straps for indivisible loads on open platforms. -/
def cumpre56_3 (c : Carga56) : Bool :=
  c.equilibrada && c.segura && c.naoReduzVisibilidade && c.naoArrasta && c.capacidadeAnimaisRespeitada &&
  c.alturaCm ≤ 400 &&
  (c.tipo != .passageiros || (c.naoPrejudicaIdentificacao && (!c.ultrapassaContornosEnvolventes || c.excecaoRegulamento))) &&
  (c.tipo != .mercadorias || (!c.ultrapassaCaixa || c.excecaoRegulamento)) &&
  (!c.granel || !c.excedeBordoSuperior) &&
  (!c.indivisivelEmPlataformaAberta || c.usaCintasOuAnalogo)

/-- Source: Lei 72/2013 [anexo] art. 56 n.º 5 (vigor 1900-01-01). Breach of n.os 1 or 2: 60 to 300 euros. -/
def coima56_5 (cumpre1 inf2 : Bool) : Option Coima := se (!cumpre1 || inf2) (euros 60 300)

/-- Source: Lei 72/2013 [anexo] art. 56 n.º 6 (vigor 1900-01-01). Breach of n.º 3: 120 to 600 euros, if no graver sanction applies. -/
def coima56_6 (c : Carga56) (sancaoMaisGraveAplicavel : Bool) : Option Coima :=
  se (!cumpre56_3 c && !sancaoMaisGraveAplicavel) (euros 120 600)

/-- Source: Lei 72/2013 [anexo] art. 56 n.º 6 (vigor 1900-01-01). The vehicle may be immobilised or moved until regularised, when n.º 3 is broken. -/
def podeImobilizar56_6 (c : Carga56) : Bool := !cumpre56_3 c

/-- A load higher than 4 m always breaks n.º 3. -/
theorem carga_alta_infringe (c : Carga56) (h : 400 < c.alturaCm) : cumpre56_3 c = false := by
  simp [cumpre56_3]; intros; omega

/-! ## 57 and 58 — forbidden traffic, special authorisation -/

/-- Source: Lei 72/2013 [anexo] art. 57 n.º 1 (vigor 1900-01-01). Vehicles whose gross weight, weight per axle or dimensions exceed the general limits in regulation may not circulate. `eixos` pairs each axle weight with its limit (kg). -/
def excede57 (pesoBruto limiteBruto : Nat) (eixos : List (Nat × Nat)) (dimensoes : List (Nat × Nat)) : Bool :=
  limiteBruto < pesoBruto || eixos.any (fun p => p.2 < p.1) || dimensoes.any (fun p => p.2 < p.1)

/-- Source: Lei 72/2013 [anexo] art. 57 n.º 2 (vigor 1900-01-01). Breach: 600 to 3000 euros. -/
def coima57 (excede : Bool) : Option Coima := se excede (euros 600 3000)

/-- Result of an inspection regarding a special authorisation. -/
structure Fiscalizacao58 where
  autorizacaoExigivel : Bool
  exibiuNoAto : Bool
  /-- Days from the inspection until the authorisation was shown to the authority named by the agent. -/
  diasAteApresentar : Option Nat
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 58 n.º 5 (vigor 1900-01-01). Not showing a required authorisation: 600 to 3000 euros, but 60 to 300 if it is shown within eight days to the authority indicated. -/
def coima58_5 (f : Fiscalizacao58) : Option Coima :=
  if f.autorizacaoExigivel && !f.exibiuNoAto then
    match f.diasAteApresentar with
    | some d => if d ≤ 8 then some (euros 60 300) else some (euros 600 3000)
    | none => some (euros 600 3000)
  else none

/-- Source: Lei 72/2013 [anexo] art. 58 n.os 6 e 7 (vigor 1900-01-01). Breaking the weight, dimension or route limits of the regulation or authorisation: 600 to 3000 euros; other conditions: 120 to 600 euros. -/
def coima58_6_7 (excedeLimitesOuPercurso outrasCondicoes : Bool) : Option Coima :=
  if excedeLimitesOuPercurso then some (euros 600 3000)
  else se outrasCondicoes (euros 120 600)

/-- Source: Lei 72/2013 [anexo] art. 58 n.º 8 (vigor 1900-01-01). In the cases of n.os 6 and 7 the vehicle may be immobilised or moved until regularised. -/
def podeImobilizar58_8 (excedeLimitesOuPercurso outrasCondicoes : Bool) : Bool := excedeLimitesOuPercurso || outrasCondicoes

/-- The eight-day cliff: showing the authorisation on day 8 costs at most 300 euros, on day 9 at least 600. -/
theorem cliff58_5 :
    coima58_5 ⟨true, false, some 8⟩ = some (euros 60 300) ∧
    coima58_5 ⟨true, false, some 9⟩ = some (euros 600 3000) := by decide

/-- Showing it late (within 8 days) is always cheaper than never showing it, even at its maximum. -/
theorem apresentar58_5_sempre_vale (d : Nat) (h : d ≤ 8) :
    (coima58_5 ⟨true, false, some d⟩).map (·.maxC) = some 30000 ∧ (coima58_5 ⟨true, false, none⟩).map (·.minC) = some 60000 := by
  simp [coima58_5, h, euros]

/-! ## 59 to 63 — lights -/

/-- Source: Lei 72/2013 [anexo] art. 59 n.º 2 (vigor 1900-01-01). A red light or reflector facing forward, or a white one facing rearward, is forbidden, except reversing/plate lights (white to the rear), special warning devices, and lighting of vehicles under the special-authorisation article. -/
def infracao59_2 (vermelhaParaFrente brancaParaRetaguarda luzMarchaAtrasOuMatricula avisadorEspecial viaAoAbrigoDeAutorizacaoEspecial : Bool) : Bool :=
  ((vermelhaParaFrente || brancaParaRetaguarda) &&
    !(brancaParaRetaguarda && !vermelhaParaFrente && luzMarchaAtrasOuMatricula) &&
    !avisadorEspecial && !viaAoAbrigoDeAutorizacaoEspecial)

/-- Facts about the lighting equipment of a vehicle. -/
structure Equipamento59 where
  faltaDispositivoLuminoso : Bool
  dispositivoLuminosoNaoPrevistoOuNaoConforme : Bool
  infracao2 : Bool
  faltaRefletor : Bool
  refletorNaoPrevistoOuNaoConforme : Bool
  avariaEmDispositivo : Bool
  /-- Artigo 62.º n.º 2 allows traffic with the breakdown. -/
  permitidoPorEstadoDeAvaria : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 59 n.º 3 (vigor 1900-01-01). Lacking a regulated light, using lights not provided or not conforming, or breaking n.º 2: 60 to 300 euros. -/
def coima59_3 (e : Equipamento59) : Option Coima :=
  se (e.faltaDispositivoLuminoso || e.dispositivoLuminosoNaoPrevistoOuNaoConforme || e.infracao2) (euros 60 300)

/-- Source: Lei 72/2013 [anexo] art. 59 n.º 4 (vigor 1900-01-01). Lacking a reflector, using reflectors not provided or not conforming, or driving with a breakdown in a device (unless the breakdown rule allows it): 30 to 150 euros. -/
def coima59_4 (e : Equipamento59) : Option Coima :=
  se (e.faltaRefletor || e.refletorNaoPrevistoOuNaoConforme || (e.avariaEmDispositivo && !e.permitidoPorEstadoDeAvaria)) (euros 30 150)

/-- Source: Lei 72/2013 [anexo] art. 60 n.º 1 (vigor 1900-01-01). A main-beam light (luz de estrada) must light the road ahead for at least 100 m; a dipped beam (luz de cruzamento) up to 30 m. `alcance` in metres. -/
def luzEstradaConforme60 (alcance : Nat) : Bool := 100 ≤ alcance

/-- Source: Lei 72/2013 [anexo] art. 60 n.º 1 (vigor 1900-01-01). Dipped beam: lights the road ahead up to 30 m. -/
def luzCruzamentoConforme60 (alcance : Nat) : Bool := alcance ≤ 30

/-- No single reach fits both descriptions. -/
theorem estrada_cruzamento_exclusivas (a : Nat) : ¬ (luzEstradaConforme60 a = true ∧ luzCruzamentoConforme60 a = true) := by
  simp [luzEstradaConforme60, luzCruzamentoConforme60]; omega

/-- The lights of artigo 61.º n.º 1. -/
structure Luzes61 where
  presenca : Bool
  cruzamento : Bool
  estrada : Bool
  nevoeiro : Bool
  deriving DecidableEq, Repr

/-- Situation of the driver. -/
structure Situacao61 where
  anoitecerAoAmanhecer : Bool
  visibilidadeInsuficiente : Bool
  aguardaAberturaPassagemNivel : Bool
  /-- Stopped, halted or parked. -/
  parado : Bool
  /-- a): the lighting of the place allows the vehicle to be recognised at 100 m. -/
  veiculoReconhecivel100m : Bool
  /-- b): the lighting of the place gives the driver visibility of 100 m or more. -/
  iluminacaoDa100m : Bool
  cruzaComOutros : Bool
  aMenosDe100mDoPrecedente : Bool
  aproximaPassagemNivelFechada : Bool
  nevoeiroImposto : Bool
  nevoeiroJustificado : Bool
  equipadoComNevoeiro : Bool
  mercadoriasPerigosasPainelLaranja : Bool
  tunelOuViaReversivel : Bool
  deriving DecidableEq, Repr

/-- Which cases of b) the lighting condition qualifies. -/
inductive LeituraB | todos | soCruzamento deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 61 n.os 1, 3 e 4 (vigor 1900-01-01). The lights the driver must use: presence, dipped, main (other cases), fog; plus dipped beam by day for dangerous goods and in signposted tunnels and reversible lanes. -/
def exigidas61 (l : LeituraB) (s : Situacao61) : Luzes61 :=
  let obrig := s.anoitecerAoAmanhecer || s.visibilidadeInsuficiente
  let a := obrig && (s.aguardaAberturaPassagemNivel || (s.parado && !s.veiculoReconhecivel100m))
  let b := obrig && (match l with
    | .todos => s.iluminacaoDa100m && (s.cruzaComOutros || s.aMenosDe100mDoPrecedente || s.aproximaPassagemNivelFechada || s.parado)
    | .soCruzamento => (s.iluminacaoDa100m && s.cruzaComOutros) || s.aMenosDe100mDoPrecedente || s.aproximaPassagemNivelFechada || s.parado)
  let diaComRegraEspecial := !s.anoitecerAoAmanhecer && (s.mercadoriasPerigosasPainelLaranja || s.tunelOuViaReversivel)
  { presenca := a
    cruzamento := b || diaComRegraEspecial
    estrada := obrig && !a && !b
    nevoeiro := obrig && s.nevoeiroImposto && s.equipadoComNevoeiro }

/-- Source: Lei 72/2013 [anexo] art. 61 n.os 1 a 4 (vigor 1900-01-01). Breach: a required light is off, or fog lights are on when the conditions do not justify them. -/
def infracao61_1a4 (l : LeituraB) (s : Situacao61) (u : Luzes61) : Bool :=
  let e := exigidas61 l s
  (e.presenca && !u.presenca) || (e.cruzamento && !u.cruzamento) || (e.estrada && !u.estrada) ||
  (e.nevoeiro && !u.nevoeiro) || (u.nevoeiro && !s.nevoeiroJustificado)

/-- Source: Lei 72/2013 [anexo] art. 61 n.º 6 (vigor 1900-01-01). Main beams used when meeting others, less than 100 m behind the vehicle ahead, or stopped. -/
def maximosIndevidos61_6 (s : Situacao61) (u : Luzes61) : Bool :=
  u.estrada && (s.cruzaComOutros || s.aMenosDe100mDoPrecedente || s.parado)

/-- Source: Lei 72/2013 [anexo] art. 61 n.os 5 e 6 (vigor 1900-01-01). Main beams misused: 60 to 300 euros; any other breach of n.os 1 to 4: 30 to 150 euros. -/
def coima61 (l : LeituraB) (s : Situacao61) (u : Luzes61) : Option Coima :=
  if maximosIndevidos61_6 s u then some (euros 60 300)
  else se (infracao61_1a4 l s u) (euros 30 150)

/-- The two readings of 61 n.º 1 b) differ: at night, stopped in a poorly lit place, a) asks for presence lights and
b) (only if the condition qualifies the meeting alone) also for dipped beams. -/
theorem leituras61_diferem :
    ∃ s : Situacao61,
      (exigidas61 .todos s).presenca = true ∧ (exigidas61 .todos s).cruzamento = false ∧
      (exigidas61 .soCruzamento s).presenca = true ∧ (exigidas61 .soCruzamento s).cruzamento = true :=
  ⟨⟨true, false, false, true, false, false, false, false, false, false, false, false, false, false⟩, by decide⟩

/-- Using main beams while stopped is always the n.º 6 frame, never the lower n.º 5 one. -/
theorem maximos_parado_n6 (l : LeituraB) (s : Situacao61) (u : Luzes61) (hp : s.parado = true) (hu : u.estrada = true) :
    coima61 l s u = some (euros 60 300) := by
  simp [coima61, maximosIndevidos61_6, hp, hu]

/-- Source: Lei 72/2013 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Lights that survive a breakdown. -/
structure Luzes62 where
  doisMedios : Bool
  medioEsquerdo : Bool
  doisMinimos : Bool
  presencaEsquerdaRetaguarda : Bool
  luzTravagem : Bool
  travagemObrigatoria : Bool
  perigoFunciona : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 62 n.º 2 (vigor 1900-01-01). Alínea a): two dipped beams, or the left one with two presence lights, plus the rear left presence light and one brake light when mandatory. -/
def condicaoA62_2 (l : Luzes62) : Bool :=
  (l.doisMedios || (l.medioEsquerdo && l.doisMinimos)) && l.presencaEsquerdaRetaguarda &&
  (l.luzTravagem || !l.travagemObrigatoria)

/-- Source: Lei 72/2013 [anexo] art. 62 n.º 2 (vigor 1900-01-01). Traffic with a light breakdown is allowed with the lights of a), or with hazard lights only as long as strictly necessary to reach a place to stop. -/
def permitido62_2 (l : Luzes62) (tempoEstritamenteNecessario : Bool) : Bool :=
  condicaoA62_2 l || (l.perigoFunciona && tempoEstritamenteNecessario)

/-- Source: Lei 72/2013 [anexo] art. 62 n.º 1 (vigor 1900-01-01). When lights are mandatory under artigo 61.º n.º 1, traffic with a breakdown of the dipped or signalling lights is forbidden unless n.º 2 allows it. -/
def proibido62_1 (luzesObrigatorias avariaMediosOuSinalizacao : Bool) (l : Luzes62) (tempo : Bool) : Bool :=
  luzesObrigatorias && avariaMediosOuSinalizacao && !permitido62_2 l tempo

/-- Source: Lei 72/2013 [anexo] art. 62 n.º 3 (vigor 1900-01-01). On a motorway or road reserved for cars and motorcycles a breakdown of the lights forces immediate stopping off the carriageway, unless the vehicle has the lights of a); `soSeObrigatorias` reads "avaria nas luzes" as only when lights are mandatory. -/
def imobilizacaoImediata62_3 (soSeObrigatorias : Bool) (autoestradaOuViaReservada avaria luzesObrigatorias : Bool) (l : Luzes62) : Bool :=
  autoestradaOuViaReservada && avaria && (!soSeObrigatorias || luzesObrigatorias) && !condicaoA62_2 l

/-- Source: Lei 72/2013 [anexo] art. 62 n.º 4 (vigor 1900-01-01). Breach of n.os 1 to 3: 60 to 300 euros, and the vehicle's identification document is seized. -/
def coima62_4 (infracao : Bool) : Option Coima := se infracao (euros 60 300)

/-- On a motorway, with only the hazard lights working, n.º 2 b) lets the vehicle travel but n.º 3 requires immediate stopping. -/
theorem so_perigo_na_autoestrada (l : Luzes62) (hp : l.perigoFunciona = true) (ha : condicaoA62_2 l = false) :
    permitido62_2 l true = true ∧ imobilizacaoImediata62_3 false true true true l = true := by
  simp [permitido62_2, imobilizacaoImediata62_3, hp, ha]

/-- Luz required by artigo 63.º. -/
inductive Luz63 | perigo | presenca | nenhuma deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 63 n.os 1 a 4 (vigor 1900-01-01). Hazard lights where the vehicle is a special danger, after a sudden slowdown, when forced to stop by accident or breakdown and a danger, or when towed; in the last two cases, if they do not work, the presence lights. -/
def luzObrigatoria63 (perigoEspecial reducaoSubita imobForcadaComPerigo rebocado perigoFunciona presencaFunciona : Bool) : Luz63 :=
  if imobForcadaComPerigo || rebocado then
    (if perigoFunciona then .perigo else if presencaFunciona then .presenca else .nenhuma)
  else if perigoEspecial || reducaoSubita then .perigo
  else .nenhuma

/-- Source: Lei 72/2013 [anexo] art. 63 n.º 5 (vigor 1900-01-01). Failing to use the required light: 60 to 300 euros. -/
def coima63 (obrigatoria usada : Luz63) : Option Coima :=
  se (obrigatoria != .nenhuma && usada != obrigatoria) (euros 60 300)

/-- With a special danger or sudden slowdown there is no fall-back: broken hazard lights are still required. -/
theorem sem_alternativa63_1_2 (pf : Bool) :
    luzObrigatoria63 true false false false pf true = .perigo ∧ luzObrigatoria63 false true false false pf true = .perigo := by
  decide +revert

/-! ## 64 and 65 — emergency vehicles -/

/-- Source: Lei 72/2013 [anexo] art. 64 n.º 1 (vigor 1900-01-01). A driver on a police, rescue, prison-security or urgent public-interest mission, signalling properly, may disregard traffic rules and signs when the mission requires it, but must obey traffic agents. -/
def conduta64_1_ok (emMissao missaoExige sinalizaAdequadamente violouRegraOuSinal desrespeitouAgente : Bool) : Bool :=
  !desrespeitouAgente && (!violouRegraOuSinal || (emMissao && missaoExige && sinalizaAdequadamente))

/-- Source: Lei 72/2013 [anexo] art. 64 n.º 2 (vigor 1900-01-01). Never endanger others; must stop at the red light (may go on after precautions, without waiting for the change) and at a mandatory stop sign at a crossing. -/
def conduta64_2_ok (poeEmPerigo sinalVermelho suspendeuNoVermelho paragemObrigatoria suspendeuNaParagem : Bool) : Bool :=
  !poeEmPerigo && (!sinalVermelho || suspendeuNoVermelho) && (!paragemObrigatoria || suspendeuNaParagem)

/-- Source: Lei 72/2013 [anexo] art. 64 n.º 2 (vigor 1900-01-01). After stopping at the red light the driver may go on once precautions are taken, without waiting for the signal to change. -/
def podeSeguirNoVermelho64_2a (suspendeu precaucoesTomadas : Bool) : Bool := suspendeu && precaucoesTomadas

/-- How the march is signalled. -/
structure Sinalizacao64 where
  /-- Has the special sound and light warning devices. -/
  equipado : Bool
  usouSonoroELuminoso : Bool
  alternouMaximosComMedios : Bool
  dia : Bool
  usouRepetidamenteSinaisSonoros : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 64 n.os 3 e 4 (vigor 1900-01-01). The march is signalled with the special sound and light devices; without them, by alternating main and dipped beams or, by day, repeated sound signals. -/
def sinalizaAdequadamente64 (s : Sinalizacao64) : Bool :=
  if s.equipado then s.usouSonoroELuminoso
  else s.alternouMaximosComMedios || (s.dia && s.usouRepetidamenteSinaisSonoros)

/-- Source: Lei 72/2013 [anexo] art. 64 n.º 5 (vigor 1900-01-01). Using the signals of such vehicles when not travelling under those conditions is forbidden. -/
def infracao64_5 (usouSinais emCondicoesDoN1 : Bool) : Bool := usouSinais && !emCondicoesDoN1

/-- Source: Lei 72/2013 [anexo] art. 64 n.º 6 (vigor 1900-01-01). In regulated cases, police on a mission that so requires may be exempt from sound and light signals; they must still respect n.º 2. -/
def dispensaSinais64_6 (missaoPolicia missaoExige casoRegulamentado : Bool) : Bool := missaoPolicia && missaoExige && casoRegulamentado

/-- Source: Lei 72/2013 [anexo] art. 64 n.º 7 (vigor 1900-01-01). Breach of n.os 1 to 6: 120 to 600 euros. -/
def coima64 (infracao : Bool) : Option Coima := se infracao (euros 120 600)

/-- Duty of other drivers when the roads used are congested. -/
inductive Dever65 | nenhum | encostarDireita | deixarBermaLivre deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 65 n.º 1 (vigor 1900-01-01). Every driver gives way to emergency vehicles under the previous article, without prejudice to the rules of artigo 31.º n.º 1 b) and n.º 2, which prevail where they apply. -/
def deveCeder65_1 (emergenciaNasCondicoes64 casoReservadoPor31 : Bool) : Bool := emergenciaNasCondicoes64 && !casoReservadoPor31

/-- Source: Lei 72/2013 [anexo] art. 65 n.os 2 e 3 (vigor 1900-01-01). When the roads are congested the others keep as far right as possible, using the verge if needed; not on roads with bus corridors; on motorways and roads reserved for cars and motorcycles they leave the verge free. -/
def dever65_2e3 (congestionadas corredores autoestradaOuReservada : Bool) : Dever65 :=
  if !congestionadas || corredores then .nenhum
  else if autoestradaOuReservada then .deixarBermaLivre
  else .encostarDireita

/-- Source: Lei 72/2013 [anexo] art. 65 n.º 4 (vigor 1900-01-01). Breach of n.os 1 to 3: 120 to 600 euros. -/
def coima65 (infracao : Bool) : Option Coima := se infracao (euros 120 600)

/-! ## 67 and 68 — level crossings -/

structure Atravessamento67 where
  /-- n.º 1: the driver made sure traffic will not force him to stop on the crossing. -/
  certificouTransito : Bool
  protecaoAtravessadaOuEmMovimento : Bool
  agenteOuSinalizacaoProibe : Bool
  semProtecaoNemSinalizacao : Bool
  certificouNaoAproximaVeiculoFerroviario : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 67 n.os 1 a 3 (vigor 1900-01-01). May start crossing only after making sure traffic will not force a stop on it, never while the protection is across or moving or when agents or signs forbid, and, without protection or signs, only after making sure no rail vehicle approaches. -/
def podeAtravessar67 (a : Atravessamento67) : Bool :=
  a.certificouTransito && !a.protecaoAtravessadaOuEmMovimento && !a.agenteOuSinalizacaoProibe &&
  (!a.semProtecaoNemSinalizacao || a.certificouNaoAproximaVeiculoFerroviario)

/-- Source: Lei 72/2013 [anexo] art. 67 n.º 4 (vigor 1900-01-01). Breach: 120 to 600 euros. -/
def coima67 (a : Atravessamento67) (atravessou : Bool) : Option Coima := se (atravessou && !podeAtravessar67 a) (euros 120 600)

/-- Source: Lei 72/2013 [anexo] art. 68 n.º 1 (vigor 1900-01-01). When vehicle, animal or load is forced to stop on a level crossing the driver removes it at once or, if that is not possible, takes measures so that rail drivers notice the obstacle. -/
def cumpre68_1 (imobilizacaoForcada removeuDeImediato remocaoPossivel tomouMedidas : Bool) : Bool :=
  !imobilizacaoForcada || removeuDeImediato || (!remocaoPossivel && tomouMedidas)

/-- Source: Lei 72/2013 [anexo] art. 68 n.º 2 (vigor 1900-01-01). Breach: 120 to 600 euros. -/
def coima68 (cumpre : Bool) : Option Coima := se (!cumpre) (euros 120 600)

/-- Even with a green signal, no certification of traffic means no crossing. -/
theorem sem_certificar_nao_atravessa (a : Atravessamento67) (h : a.certificouTransito = false) : podeAtravessar67 a = false := by
  simp [podeAtravessar67, h]

/-! ## 70 and 71 — parking -/

/-- Source: Lei 72/2013 [anexo] art. 70 n.º 1 (vigor 2025-04-11). In signposted parking places, crossing the marking lines for anything but parking is forbidden. -/
def infracao70_1 (assinalado atravessaLinhasParaOutroFim : Bool) : Bool := assinalado && atravessaLinhasParaOutroFim

/-- Source: Lei 72/2013 [anexo] art. 70 n.º 3 (vigor 2025-04-11). Parks and zones in urban roads set aside at least 5 % of the parking area, and at least one place, for motorcycles and motorised tricycles. Areas in any common unit. -/
def cumpre70_3 (viaUrbana : Bool) (areaTotal areaReservada lugaresReservados : Nat) : Bool :=
  !viaUrbana || (5 * areaTotal ≤ 100 * areaReservada && 1 ≤ lugaresReservados)

/-- Source: Lei 72/2013 [anexo] art. 70 n.º 5 (vigor 2025-04-11). Breach of n.º 1: 30 to 150 euros. -/
def coima70 (infracao : Bool) : Option Coima := se infracao (euros 30 150)

/-- Reserving more area never turns a compliant zone non-compliant. -/
theorem cumpre70_3_mono (u : Bool) (t r r' l : Nat) (h : r ≤ r') (hc : cumpre70_3 u t r l = true) : cumpre70_3 u t r' l = true := by
  simp only [cumpre70_3, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at *
  rcases hc with hc | ⟨h1, h2⟩
  · exact Or.inl hc
  · exact Or.inr ⟨by omega, h2⟩

/-- The paragraphs of n.º 1 of artigo 71.º. -/
inductive Alinea71 | a | b | c | d deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 71 n.º 1 (vigor 2025-04-11). In parks and zones it is forbidden to park: a) vehicles for sale or advertising; b) heavy public-transport automobiles out of service, unless local regulations say otherwise; c) vehicles of a category other than the exclusive one; d) beyond the time limit or without paying the fee. -/
def proibido71 (al : Alinea71) (vendaOuPublicidade pesadoTransPublicoForaServico excecaoRegulamentoLocal categoriaDiferenteDaExclusiva alemDoTempoOuSemTaxa : Bool) : Bool :=
  match al with
  | .a => vendaOuPublicidade
  | .b => pesadoTransPublicoForaServico && !excecaoRegulamentoLocal
  | .c => categoriaDiferenteDaExclusiva
  | .d => alemDoTempoOuSemTaxa

/-- Source: Lei 72/2013 [anexo] art. 71 n.º 2 (vigor 2025-04-11). Breach of b) or d): 30 to 150 euros; of a) or c): 60 to 300 euros. -/
def coima71 : Alinea71 → Coima
  | .b | .d => euros 30 150
  | .a | .c => euros 60 300

/-! ## 72 to 74 — motorways -/

/-- Kind of road user. -/
inductive Utente72 | peao | animal | tracaoAnimal | velocipede | ciclomotor | motociclo | triciclo | quadriciclo
  | agricola | comboioTuristico | outro deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 72 n.º 1 (vigor 1900-01-01). On signposted motorways and accesses the traffic of pedestrians, animals, animal-drawn vehicles, bicycles, mopeds, motorcycles and tricycles up to 50 cm3, quadricycles, agricultural vehicles, tourist trains, and vehicles unable to exceed 60 km/h on level ground or limited to 60 km/h or less is forbidden. -/
def proibido72_1 (u : Utente72) (cilindradaCm3 : Nat) (velMaxPatamar : Nat) (velLimitada : Option Nat) : Bool :=
  (match u with
   | .peao | .animal | .tracaoAnimal | .velocipede | .ciclomotor | .quadriciclo | .agricola | .comboioTuristico => true
   | .motociclo | .triciclo => cilindradaCm3 ≤ 50
   | .outro => false) ||
  velMaxPatamar ≤ 60 || (match velLimitada with | some v => v ≤ 60 | none => false)

/-- Conducts of artigo 72.º. -/
inductive Conduta72
  | categoriaProibida
  | semLuzes
  | pararOuEstacionar (naFaixaDeRodagem : Bool)
  | inverterMarcha
  | marchaAtras
  | transporSeparadores
  | sentidoOposto
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 72 n.os 3 e 4 (vigor 1900-01-01). Category forbidden, no lights, stopping or parking: 120 to 600 euros (250 to 1250 on the carriageway); wrong-way, U-turn, reversing, crossing dividers: 500 to 2500 euros if no graver sanction applies. -/
def coima72 : Conduta72 → Coima
  | .categoriaProibida | .semLuzes | .pararOuEstacionar false => euros 120 600
  | .pararOuEstacionar true => euros 250 1250
  | .inverterMarcha | .marchaAtras | .transporSeparadores | .sentidoOposto => euros 500 2500

/-- Stopping on the carriageway of a motorway costs strictly more than stopping on the verge, and strictly less than
the wrong-way frame at both ends. -/
theorem faixa72_escala :
    (coima72 (.pararOuEstacionar false)).maxC < (coima72 (.pararOuEstacionar true)).maxC ∧
    (coima72 (.pararOuEstacionar true)).minC < (coima72 .sentidoOposto).minC ∧
    (coima72 (.pararOuEstacionar true)).maxC < (coima72 .sentidoOposto).maxC := by decide

/-- Source: Lei 72/2013 [anexo] art. 73 n.os 1 a 3 (vigor 1900-01-01). Enter and leave motorways only by the accesses; use the acceleration lane when there is one, merging without danger; leave by taking the right-most lane in advance and the deceleration lane as soon as possible. -/
structure Manobra73 where
  porAcessoProprio : Bool
  existeViaAceleracao : Bool
  usouViaAceleracao : Bool
  entrouSemPerigoOuEmbaraco : Bool
  ocupouViaDireitaComAntecedencia : Bool
  existeViaAbrandamento : Bool
  entrouNaViaAbrandamentoLogoQuePossivel : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 73 n.os 1 a 4 (vigor 1900-01-01). Breach of the entering/leaving rules (for the manoeuvre in question): 250 to 1250 euros. -/
def coima73 (entrando : Bool) (m : Manobra73) : Option Coima :=
  se (!m.porAcessoProprio ||
      (entrando && ((m.existeViaAceleracao && !m.usouViaAceleracao) || !m.entrouSemPerigoOuEmbaraco)) ||
      (!entrando && (!m.ocupouViaDireitaComAntecedencia ||
        (m.existeViaAbrandamento && !m.entrouNaViaAbrandamentoLogoQuePossivel))))
    (euros 250 1250)

/-- Source: Lei 72/2013 [anexo] art. 74 n.º 1 (vigor 1900-01-01). Heavy goods vehicles or combinations longer than 7 m may use only the two right-most lanes on motorway stretches with three or more lanes in their direction. `posicao` is counted from the right (1 is right-most); `compAmbos` reads the length as qualifying both. -/
def infracao74 (compAmbos : Bool) (viasNoSentido posicao : Nat) (pesadoMercadorias conjunto : Bool) (compM : Nat) : Bool :=
  let sujeito := if compAmbos then (pesadoMercadorias || conjunto) && 7 < compM else pesadoMercadorias || (conjunto && 7 < compM)
  3 ≤ viasNoSentido && sujeito && 2 < posicao

/-- Source: Lei 72/2013 [anexo] art. 74 n.º 2 (vigor 1900-01-01). Breach: 120 to 600 euros. -/
def coima74 (infracao : Bool) : Option Coima := se infracao (euros 120 600)

/-- The readings differ for a 6 m heavy goods vehicle in the third lane of three. -/
theorem leituras74_diferem :
    infracao74 true 3 3 true false 6 = false ∧ infracao74 false 3 3 true false 6 = true := by decide

/-! ## 76 to 78 — reserved roads, lanes, tracks -/

/-- Source: Lei 72/2013 [anexo] art. 76 n.os 1 e 2 (vigor 1900-01-01). Where carriageways are reserved by signs for vehicles of certain kinds or transports, any other driver using it commits a breach: 120 to 600 euros. -/
def coima76 (reservadaPorSinal veiculoAutorizado : Bool) : Option Coima := se (reservadaPorSinal && !veiculoAutorizado) (euros 120 600)

/-- Source: Lei 72/2013 [anexo] art. 77 n.os 1 a 3 (vigor 2025-04-11). Use of a reserved lane by others is forbidden, except to the extent strictly necessary for access to garages, properties and parking, or, when signs permit, to turn at the nearest junction; motorcycles and motorised tricycles may use it. -/
def infracao77 (viaReservada veiculoDaCategoria motociclo triciclo motorizado acesso extensaoEstritamenteNecessaria sinalPermiteMudancaDirecao cruzamentoMaisProximo : Bool) : Bool :=
  viaReservada && !veiculoDaCategoria && !(motociclo || (triciclo && motorizado)) &&
  !(acesso && extensaoEstritamenteNecessaria) && !(sinalPermiteMudancaDirecao && cruzamentoMaisProximo)

/-- Source: Lei 72/2013 [anexo] art. 77 n.º 5 (vigor 2025-04-11). Breach of n.º 1: 120 to 600 euros. -/
def coima77 (infracao : Bool) : Option Coima := se infracao (euros 120 600)

/-- A motorcycle never breaks artigo 77.º. -/
theorem motociclo_livre77 (a b c d e f g h : Bool) : infracao77 a b true c d e f g h = false := by
  simp [infracao77]

/-- Conducts of artigo 78.º. -/
inductive Conduta78
  | desvioPista
  | outroVeiculoNaPista
  | velocipedeProibidoNaPista
  | peaoComLocalProprio
  | patinsForaDaPista
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 78 n.º 1 (vigor 1900-01-01). Where tracks exist for animals or vehicles of certain kinds, they use them preferentially: failing to use an existing track without acceptable reason. -/
def desvio78_1 (existePista usouPista motivoAtendivel : Bool) : Bool := existePista && !usouPista && !motivoAtendivel

/-- Source: Lei 72/2013 [anexo] art. 78 n.º 3 (vigor 1900-01-01). On bicycle tracks, bicycles with more than two wheels not in line or with a trailer are forbidden unless the set is no wider than 1 m (width in cm). -/
def velocipedeProibido78_3 (maisDeDuasRodasNaoEmLinha comReboque : Bool) (larguraCm : Nat) : Bool :=
  (maisDeDuasRodasNaoEmLinha || comReboque) && 100 < larguraCm

/-- Source: Lei 72/2013 [anexo] art. 78 n.º 6 (vigor 1900-01-01). Breach: 30 to 150 euros, but 10 to 50 euros for pedestrians using special tracks when places meant for them exist (n.º 4). -/
def coima78 : Conduta78 → Coima
  | .peaoComLocalProprio => euros 10 50
  | _ => euros 30 150

/-- Source: Lei 72/2013 [anexo] art. 78 n.º 2 (vigor 1900-01-01). Other vehicles may not use special tracks, except for access to garages, properties and parking or, when signs allow, to turn at the nearest junction. -/
def infracao78_2 (outroVeiculo acesso sinalPermiteMudancaDirecaoNoMaisProximo : Bool) : Bool :=
  outroVeiculo && !acesso && !sinalPermiteMudancaDirecaoNoMaisProximo

/-- Source: Lei 72/2013 [anexo] art. 78 n.os 4 e 5 (vigor 1900-01-01). Pedestrians use special tracks only when there are no places meant for them; people on skates, scooters and the like must use the tracks of n.º 3 whenever they exist. -/
def infracao78_4e5 (peao usaPista existeLocalProprio patins existePistaN3 : Bool) : Bool :=
  (peao && usaPista && existeLocalProprio) || (patins && existePistaN3 && !usaPista)

/-! ## 79 — pollution -/

/-- Source: Lei 72/2013 [anexo] art. 79 n.os 1 e 3 (vigor 1900-01-01). Motor vehicles may not emit fumes or gases above the regulated amount, or spill oil or other substances: 120 to 600 euros. -/
def coima79_1 (emissao limiteRegulamento : Nat) (derrama : Bool) : Option Coima :=
  se (limiteRegulamento < emissao || derrama) (euros 120 600)

/-- Source: Lei 72/2013 [anexo] art. 79 n.os 2 e 4 (vigor 1900-01-01). The driver and passengers may not throw objects out of the vehicle: 60 to 300 euros. -/
def coima79_2 (atiraObjetos : Bool) : Option Coima := se atiraObjetos (euros 60 300)

end Law.Acts.Lei_72_2013.P003
