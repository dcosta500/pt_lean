import Law.Common

/-!
# Código da Estrada (Lei 72/2013, anexo), arts. 80 to 112: noise, safety devices, documents, breakdowns, two-wheelers, animals, pedestrians, vehicle classes

## Articles formalized
80 (noise), 82 (belts, helmets, roll-over structure), 85 (documents), 86 (lenses and prostheses), 87 (forced
immobilization), 88 (warning triangle and vest), 89 (identification after an accident), 90 to 94 (motorcycles, mopeds and
cycles: riding, passengers, cargo, lights, light failure), 97 (animals), 99 to 104 (pedestrians), 105 to 107, 110 and 112
(vehicle classes, trailers, cycles).

## Modelling choices and readings
* A coima is a pair (minimum, maximum) in cents. Functions returning `Option Coima` give the frame for one infraction, or
  `none`. Where an article says "se sanção mais grave não for aplicável", the input `maisGrave` switches the frame off.
* Physical quantities are natural numbers in units small enough to be exact in practice: cm for distances, W, m/h (45 km/h =
  45000), mm³ (50 cm³ = 50000), g (550 kg = 550000). Ages are in completed years.
* Vehicle species are taken after the equivalences of the Code: a tratocarro, or a motocultivador with a trailer, is a
  tractor (108 n.ºs 4 and 5); a cycle with motor or an electric scooter within 112 n.º 3 is a velocípede.
* 85 n.º 5: "cinco dias" is computed as the nominal last day (day of the check + 5). The Code has no rule of its own on
  counting; no transfer to a working day is applied. Electronic sending is compliance only for the application of n.º 4 a),
  as the text says, not for the digital licence of n.º 4 b). n.º 8 is read as not punishing who used that alternative.
* 88 n.º 2: "o veículo" may mean any vehicle or only those which n.º 1 obliges to carry the triangle; the reading is an input,
  and `leituras88_diferem` gives the exact cases. Not reported as a finding: the narrow reading is natural.
* 91 n.º 2: whether alíneas a), b) and c) can be combined on one cycle is not said. Both readings are encoded
  (`permitido91Cumulado`, `permitido91Isolado`); see `tandem_com_cadeira`. In a), "o número máximo de pessoas a transportar
  corresponde ao número de pares de pedais" is read as counting the driver too (each person pedals a pair of their own).
* 94 n.º 2 has no condition about when lights are compulsory and is encoded as written; `avaria_de_dia` shows the effect. A
  purposive reading (114 n.º 2 equates a failed component with a missing one, and 93 n.º 3 asks for lights only when 61
  does) removes it.
* 99 n.º 2 b): "na falta dos locais … ou na impossibilidade de os utilizar" is read as no usable pavement and no usable
  berma; likewise the berma of n.º 1 is open when the pavement exists but cannot be used.
* 103: a crossing regulated only by an officer is under neither n.º 1 nor n.º 2. This is not a gap: the officer's orders govern
  (4 n.º 1 and 7 n.º 3).
* 78 n.º 4 and 99 n.º 3 (not a finding): the first says pedestrians "só podem utilizar as pistas especiais quando não existam
  locais que lhes sejam especialmente destinados"; the second lets those carrying bulky objects or in a procession use the
  same lanes even where a pavement exists (`conflito_pistas` shows the cases). 99 n.º 3 is the later and specific rule, so it
  is read as prevailing; `permitido99` follows it.
* 104 c): "até 10 anos" is read as at most 10 completed years.
* 107 n.º 4 is read as an exhaustive classification, so a quadriciclo is a four-wheeled motor vehicle meeting a) or b). Every
  ligeiro also meets the words of b) (`ligeiro_cabe_em_pesado`), so b) is read as residual.
* 112 n.ºs 2 and 3 b): "potência máxima contínua de 1,0 kW / 0,25 kW" and "atingindo a velocidade máxima … de 25 km/h" are read
  as ceilings, the only reading that meets n.ºs 6 and 8 without a hole (`leituras112_diferem`).
* 112 n.º 8 applies n.ºs 6 and 7 to cycles. The decree of n.º 5 does not cover cycles, so the condition "em desrespeito das
  características técnicas" of n.º 6 is not carried over.

## Findings
* `duas_rodas_sobreposicao` (107 n.º 1 and n.º 2 a)): a two-wheeler with a compression-ignition
  engine above 50 cm³, at most 45 km/h and at most 4 kW, is both a motociclo ("cilindrada superior a
  50 cm3, no caso de motor de combustão interna") and a ciclomotor (where the 50 cm³ limit binds
  only "no caso de motor de ignição comandada"). These are the only overlaps, and 107 does not say
  which class prevails.
* 105 and 107 n.º 4 b) (depends on the reading): some four-wheelers for passengers are neither
  quadriciclo nor automóvel (`quatro_rodas_sem_classe`, `exemplo_sem_classe`) and some for goods are
  both (`quatro_rodas_duas_classes`, `exemplo_duas_classes`). The gap needs 107 n.º 4 to be
  exhaustive. If "veículo dotado de quatro rodas" is the definition, and a) and b) only divide the
  class, it disappears (`quatro_rodas_sem_lacuna`), but then every automóvel with exactly four
  wheels is also a quadriciclo. The overlap disappears if 107 n.º 4 prevails
  over 105 as the special rule (`quatro_rodas_sem_sobreposicao`). The Code defines neither "tara"
  nor "massa sem carga"; both cases remain if they are the same quantity
  (`exemplos_com_a_mesma_massa`).

## Other properties
* `duas_rodas_sem_lacuna`: two wheels leave no gap. `tres_rodas_particao`: for three symmetrical
  wheels the split of 107 n.º 2 b) and n.º 3 is exact.

## Left out
Powers to regulate (80 n.º 4, 82 n.º 2, 88 n.º 5, 106 n.º 4), revoked paragraphs (82 n.º 5, 93 n.º 1), the content of art. 62 to which
94 n.º 1 refers, and the classification of these offences as grave or muito grave (arts. 145 and 146).
-/

namespace Law.Acts.Lei_72_2013.P004

open Law (Cents Date)

/-- A coima frame: minimum and maximum, in cents. -/
structure Coima where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- The frame "de (euro) a a (euro) b". -/
def eur (a b : Int) : Coima := ⟨a * 100, b * 100⟩

/-- The frame applies when the rule is infringed. -/
def seViola (viola : Bool) (c : Coima) : Option Coima := if viola then some c else none

/-- "se sanção mais grave não for aplicável": the frame is displaced by a graver sanction. -/
def subsidiaria (maisGrave : Bool) (c : Option Coima) : Option Coima := if maisGrave then none else c

/-- Vehicle species, after the equivalences of the Code (see the header). -/
inductive Especie
  | automovel | motociclo | ciclomotor | triciclo | quadriciclo
  | tratorAgricola | maquinaAgricola | motocultivador | maquinaIndustrial
  | velocipede | tracaoAnimal
  deriving DecidableEq, Repr

/-- Motor vehicles: all species except cycles and animal-drawn vehicles. -/
def Especie.aMotor : Especie → Bool
  | .velocipede | .tracaoAnimal => false
  | _ => true

/-- Motociclos, triciclos, quadriciclos and ciclomotores, the group named in arts. 82, 91, 92, 93 and 94. -/
def Especie.grupoMotociclos : Especie → Bool
  | .motociclo | .triciclo | .quadriciclo | .ciclomotor => true
  | _ => false

/-! ## Art. 80 — noise -/

/-- Source: Lei 72/2013 [anexo] art. 80 n.ºs 1, 5 (vigor 1900-01-01). Driving, loading or unloading not done so as to avoid
annoying noise (`evitaRuidos` is the judgment): coima of 30 to 150 €. -/
def coima80n5 (evitaRuidos : Bool) : Option Coima := seViola (!evitaRuidos) (eur 30 150)

/-- Source: Lei 72/2013 [anexo] art. 80 n.ºs 2, 6 (vigor 1900-01-01). Motor vehicle in traffic with noise above the maximum
(`limite`, fixed in a separate act): 60 to 300 €, unless another act provides a graver sanction. -/
def coima80veiculo (aMotor : Bool) (ruido limite : Nat) (maisGrave : Bool) : Option Coima :=
  subsidiaria maisGrave (seViola (aMotor && decide (limite < ruido)) (eur 60 300))

/-- Source: Lei 72/2013 [anexo] art. 80 n.ºs 3, 6 (vigor 1900-01-01). Radio or sound equipment installed in the vehicle used
above the maximum sound limit (fixed in a separate act): 60 to 300 €, unless another act provides a graver sanction. -/
def coima80aparelho (som limite : Nat) (maisGrave : Bool) : Option Coima :=
  subsidiaria maisGrave (seViola (decide (limite < som)) (eur 60 300))

/-! ## Art. 82 — safety devices -/

/-- Source: Lei 72/2013 [anexo] art. 82 n.ºs 1, 2 a) (vigor 2021-01-08). Driver and passengers of a motor vehicle must use the
belts and other devices the vehicle must by law have, unless exempted by the regulation. -/
def deveUsarCinto (e : Especie) (equipadoPorLei isentoPorRegulamento : Bool) : Bool :=
  e.aMotor && equipadoPorLei && !isentoPorRegulamento

/-- Source: Lei 72/2013 [anexo] art. 82 n.ºs 3, 4 (vigor 2021-01-08). Helmet duty of drivers and passengers of ciclomotores,
motociclos, triciclos and quadriciclos, except vehicles with a rigid body or with both a rigid protective structure
and seat belts. -/
def deveUsarCapacete (e : Especie) (caixaRigida estruturaRigida cintos : Bool) : Bool :=
  e.grupoMotociclos && !(caixaRigida || (estruturaRigida && cintos))

/-- Source: Lei 72/2013 [anexo] art. 82 n.º 3 (vigor 2021-01-08). Correct use of the helmet. -/
def capaceteCorreto (modeloAprovado ajustado apertado : Bool) : Bool := modeloAprovado && ajustado && apertado

/-- The roll-over protective structure of a tractor or agricultural machine. -/
inductive EstruturaCapotagem
  | amovivel (instalada : Bool)
  | rebativel (erguidaEmServico : Bool)

/-- Source: Lei 72/2013 [anexo] art. 82 n.º 6 (vigor 2021-01-08). What the driver of an agricultural or forestry tractor or
machine must ensure: structure installed if removable, raised in service position if folding. -/
def estruturaEmOrdem : EstruturaCapotagem → Bool
  | .amovivel i => i
  | .rebativel r => r

/-- Source: Lei 72/2013 [anexo] art. 82 n.º 7 (vigor 2021-01-08). Not using, or using incorrectly, a device the person had to
use (belt, helmet, or the structure of n.º 6 for the driver): 120 to 600 €. -/
def coima82 (deveUsar usaCorretamente : Bool) : Option Coima := seViola (deveUsar && !usaCorretamente) (eur 120 600)

/-- Source: Lei 72/2013 [anexo] art. 82 n.ºs 6, 7 (vigor 2021-01-08). The same frame for the driver of a tractor or agricultural
machine whose structure is not in order. -/
def coima82estrutura (e : Especie) (s : EstruturaCapotagem) : Option Coima :=
  coima82 (e == .tratorAgricola || e == .maquinaAgricola) (estruturaEmOrdem s)

/-! ## Art. 85 — documents -/

/-- The vehicle itself or the trailer it tows: n.º 2 asks for the documents of each. -/
inductive Unidade | veiculo | reboque
  deriving DecidableEq, Repr

/-- The documents of 85 n.ºs 1 and 2. -/
inductive Doc
  | identificacaoPessoal | tituloConducao | seguro | identificacaoFiscal
  | registoPropriedade (u : Unidade) | identificacaoVeiculo (u : Unidade) | fichaInspecao (u : Unidade)
  deriving DecidableEq, Repr

structure Conducao85 where
  especie : Especie
  comReboque : Bool
  /-- The tax number appears on the identity document. -/
  nifNoDocIdentificacao : Bool
  residenteEmPortugal : Bool
  /-- Periodic inspection is compulsory for the vehicle / the trailer. -/
  inspecaoVeiculo : Bool
  inspecaoReboque : Bool

/-- Species named in 85 n.º 2 (the trailer is dealt with by `comReboque`). -/
def Especie.em85n2 : Especie → Bool
  | .automovel | .motociclo | .triciclo | .quadriciclo | .ciclomotor | .tratorAgricola => true
  | _ => false

/-- The three documents of 85 n.º 2 for one unit. -/
def docsUnidade (u : Unidade) (inspecao : Bool) : List Doc :=
  [.registoPropriedade u, .identificacaoVeiculo u] ++ (if inspecao then [.fichaInspecao u] else [])

/-- Source: Lei 72/2013 [anexo] art. 85 n.ºs 1, 2, 3 (vigor 2021-01-08). Documents the driver must carry: for a motor vehicle, the
four of n.º 1 (tax document only if the number is not on the identity document and the driver resides in Portugal) plus
those of n.º 2; for a cycle or animal-drawn vehicle, the identity document only. -/
def docs85 (c : Conducao85) : List Doc :=
  if c.especie.aMotor then
    [.identificacaoPessoal, .tituloConducao, .seguro]
      ++ (if !c.nifNoDocIdentificacao && c.residenteEmPortugal then [.identificacaoFiscal] else [])
      ++ (if c.especie.em85n2 then docsUnidade .veiculo c.inspecaoVeiculo else [])
      ++ (if c.comReboque then docsUnidade .reboque c.inspecaoReboque else [])
  else [.identificacaoPessoal]

/-- How a document is carried. -/
inductive Porte
  | fisico
  /-- Mobile application of n.º 4 a), proving the data of the document. -/
  | aplicacao
  /-- Digital driving licence of n.º 4 b). -/
  | cartaDigital
  | nenhum
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 85 n.º 4 (vigor 2021-01-08). Physical document or application for every document; the
digital licence replaces only the driving title. -/
def porteValido (d : Doc) : Porte → Bool
  | .fisico | .aplicacao => true
  | .cartaDigital => d == .tituloConducao
  | .nenhum => false

/-- Source: Lei 72/2013 [anexo] art. 85 n.º 7 (vigor 2021-01-08). Any required document not validly carried: 60 to 300 €. -/
def coima85n7 (c : Conducao85) (porte : Doc → Porte) : Option Coima :=
  seViola ((docs85 c).any fun d => !porteValido d (porte d)) (eur 60 300)

/-- Source: Lei 72/2013 [anexo] art. 85 n.ºs 5, 6 b) (vigor 2021-01-08). Last of the five days, counted from the check. -/
def limite85 (fiscalizacao : Date) : Date := fiscalizacao.addDays 5

/-- What the driver did afterwards. -/
inductive Entrega85
  /-- Physical documents handed to the authority indicated by the officer. -/
  | fisica (quando : Date)
  /-- Document extracted from the application of n.º 4 a), sent electronically. -/
  | eletronica (quando : Date)
  | nenhuma

/-- Source: Lei 72/2013 [anexo] art. 85 n.º 5 (vigor 2021-01-08). When the data could not be verified on the spot in real time:
within five days, physical documents, or the document extracted from the application if that is what was used. -/
def cumpre85n5 (p : Porte) (fiscalizacao : Date) : Entrega85 → Bool
  | .fisica q => decide (q ≤ limite85 fiscalizacao)
  | .eletronica q => p == .aplicacao && decide (q ≤ limite85 fiscalizacao)
  | .nenhuma => false

/-- How a seizure is carried out. -/
inductive Apreensao85
  | entregaImediata
  /-- Electronic record, the physical documents being due by the date given. -/
  | registoEletronico (entregaAte : Date)
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 85 n.º 6 (vigor 2021-01-08). Seizure of the driving title or of the vehicle's
identification document (`none` for other documents, or when nothing valid is carried: n.º 6 does not deal with it). -/
def apreensao85 (d : Doc) (p : Porte) (fiscalizacao : Date) : Option Apreensao85 :=
  let abrangido := match d with
    | .tituloConducao | .identificacaoVeiculo _ => true
    | _ => false
  if !abrangido || !porteValido d p then none
  else if p == .fisico then some .entregaImediata
  else some (.registoEletronico (limite85 fiscalizacao))

/-- Source: Lei 72/2013 [anexo] art. 85 n.ºs 5, 8 (vigor 2021-01-08). Electronic substitute that could not be verified on the spot,
and no compliance with n.º 5 within five days: 60 to 300 €. -/
def coima85n8verificacao (p : Porte) (verificavelNoLocal : Bool) (fiscalizacao : Date) (e : Entrega85) : Option Coima :=
  seViola ((p == .aplicacao || p == .cartaDigital) && !verificavelNoLocal && !cumpre85n5 p fiscalizacao e) (eur 60 300)

/-- Source: Lei 72/2013 [anexo] art. 85 n.ºs 6 b), 8 (vigor 2021-01-08). Seizure recorded electronically and physical documents not
handed over within five days: 60 to 300 €. Electronic sending does not count here. -/
def coima85n8apreensao (d : Doc) (p : Porte) (fiscalizacao : Date) (entregaFisica : Option Date) : Option Coima :=
  match apreensao85 d p fiscalizacao with
  | some (.registoEletronico ate) =>
    seViola (match entregaFisica with | some q => !decide (q ≤ ate) | none => true) (eur 60 300)
  | _ => none

/-! ## Art. 86 — lenses, prostheses and other devices -/

/-- Source: Lei 72/2013 [anexo] art. 86 (vigor 1900-01-01). A driver whose title records the use of lenses, prostheses or other
devices and who drives without them: 60 to 300 €. -/
def coima86 (averbadoNoTitulo usaDuranteConducao : Bool) : Option Coima :=
  seViola (averbadoNoTitulo && !usaDuranteConducao) (eur 60 300)

/-! ## Art. 87 — forced immobilization -/

/-- Source: Lei 72/2013 [anexo] art. 87 n.º 1 (vigor 1900-01-01). After a breakdown or accident the driver must at once park the
vehicle properly or, only if that is not viable, take it off the carriageway (or as close as possible to its right edge)
and arrange its quick removal from the public road. -/
def viola87n1 (estacionouRegularmente estacionarViavel retirouOuEncostou promoveuRemocao : Bool) : Bool :=
  !(estacionouRegularmente || (!estacionarViavel && retirouOuEncostou && promoveuRemocao))

/-- Source: Lei 72/2013 [anexo] art. 87 n.º 2 (vigor 1900-01-01). People not involved in removing or repairing the vehicle must
not stay on the carriageway. -/
def viola87n2 (envolvidaNasOperacoes permaneceNaFaixa : Bool) : Bool := !envolvidaNasOperacoes && permaneceNaFaixa

/-- Source: Lei 72/2013 [anexo] art. 87 n.º 3 (vigor 1900-01-01). Until the vehicle is parked or removed the driver must make it
noticeable, using the signalling devices and the hazard lights. -/
def viola87n3 (estacionadoOuRemovido usaSinalizacao usaLuzesPerigo : Bool) : Bool :=
  !estacionadoOuRemovido && !(usaSinalizacao && usaLuzesPerigo)

/-- Source: Lei 72/2013 [anexo] art. 87 n.º 4 (vigor 1900-01-01). Repairs on the public road are forbidden unless indispensable to
remove the vehicle or, for easily repaired breakdowns, to continue the journey. -/
def viola87n4 (reparaNaVia indispensavelRemocao facilReparacao indispensavelProsseguir : Bool) : Bool :=
  reparaNaVia && !(indispensavelRemocao || (facilReparacao && indispensavelProsseguir))

/-- Source: Lei 72/2013 [anexo] art. 87 n.º 5 (vigor 1900-01-01). Frame for an infraction of n.ºs 1 to 4: 60 to 300 €, or 120 to 600 €
on a motorway or a road reserved to automobiles and motorcycles, unless a graver sanction applies. -/
def coima87 (viola autoestradaOuReservada maisGrave : Bool) : Option Coima :=
  subsidiaria maisGrave (seViola viola (if autoestradaOuReservada then eur 120 600 else eur 60 300))

/-! ## Art. 88 — warning triangle and vest -/

structure Veiculo88 where
  aMotor : Bool
  rodas : Nat
  motocultivador : Bool
  quadricicloSemCaixa : Bool

/-- Source: Lei 72/2013 [anexo] art. 88 n.º 1 (vigor 1900-01-01). Vehicles that must carry the triangle and the vest: motor
vehicles in circulation, except those with only two or three wheels, motocultivadores and quadriciclos without a body. -/
def deveTerEquipamento (v : Veiculo88) : Bool :=
  v.aMotor && !(v.rodas == 2 || v.rodas == 3 || v.motocultivador || v.quadricicloSemCaixa)

/-- Source: Lei 72/2013 [anexo] art. 88 n.ºs 1, 6 (vigor 1900-01-01). One coima of 60 to 300 € for each missing item (an item not
retro-reflective or not of an approved model counts as missing). -/
def coimas88n6 (v : Veiculo88) (temSinal temColete : Bool) : List Coima :=
  if deveTerEquipamento v then
    (if temSinal then [] else [eur 60 300]) ++ (if temColete then [] else [eur 60 300])
  else []

/-- The two readings of "o veículo" in 88 n.º 2. -/
inductive Leitura88 | qualquerVeiculo | soEquipados
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 88 n.º 2 (vigor 1900-01-01). When the triangle must be used: vehicle immobilized on the
carriageway or berma, or load dropped there. -/
def deveUsarSinal (l : Leitura88) (v : Veiculo88) (imobilizadoFaixaOuBerma cargaCaida : Bool) : Bool :=
  (imobilizadoFaixaOuBerma || cargaCaida) && (l == .qualquerVeiculo || deveTerEquipamento v)

structure Colocacao88 where
  perpendicularAoPavimentoEEixo : Bool
  /-- Distance in cm from the rear of the vehicle or from the load. -/
  distanciaCm : Nat
  /-- Distance in cm at which the triangle is clearly visible. -/
  visivelACm : Nat
  /-- Places of reduced visibility: special care was taken (true if the place is not one). -/
  atencaoVisibilidadeReduzida : Bool

/-- Source: Lei 72/2013 [anexo] art. 88 n.º 3 (vigor 1900-01-01). Correct placing: perpendicular to the ground and to the axis, never
less than 30 m from the rear, clearly visible from at least 100 m, with special care where visibility is reduced. -/
def colocacaoCorreta (c : Colocacao88) : Bool :=
  c.perpendicularAoPavimentoEEixo && decide (3000 ≤ c.distanciaCm) && decide (10000 ≤ c.visivelACm)
    && c.atencaoVisibilidadeReduzida

/-- Source: Lei 72/2013 [anexo] art. 88 n.ºs 2, 3, 7 (vigor 1900-01-01). Triangle not used (`none`) or badly placed when it had to be
used: 120 to 600 €. -/
def coima88sinal (deveUsar : Bool) (colocado : Option Colocacao88) : Option Coima :=
  seViola (deveUsar && !(match colocado with | some c => colocacaoCorreta c | none => false)) (eur 120 600)

/-- Source: Lei 72/2013 [anexo] art. 88 n.º 4 (vigor 1900-01-01). In the situations of n.º 2, whoever places the triangle, repairs or
removes the vehicle, or removes the load must wear the vest. -/
def viola88n4 (situacaoN2 colocaSinalReparaOuRemove usaColete : Bool) : Bool :=
  situacaoN2 && colocaSinalReparaOuRemove && !usaColete

/-- Source: Lei 72/2013 [anexo] art. 88 n.ºs 4, 6, 7, 8 (vigor 1900-01-01). The autos for n.ºs 1 and 4: one auto for the equipment
(with one coima per missing item) and a separate one, with the 120 to 600 € frame, for not wearing the vest. -/
def autos88n8 (v : Veiculo88) (temSinal temColete violaN4 : Bool) : List (List Coima) :=
  (if (coimas88n6 v temSinal temColete).isEmpty then [] else [coimas88n6 v temSinal temColete])
    ++ (if violaN4 then [[eur 120 600]] else [])

/-- The readings of 88 n.º 2 differ exactly for vehicles which n.º 1 does not oblige to carry the triangle. -/
theorem leituras88_diferem (v : Veiculo88) (i c : Bool) :
    deveUsarSinal .qualquerVeiculo v i c ≠ deveUsarSinal .soEquipados v i c ↔
      (i || c) = true ∧ deveTerEquipamento v = false := by
  cases h : deveTerEquipamento v <;> cases i <;> cases c <;> simp [deveUsarSinal, h]

/-! ## Art. 89 — identification after an accident -/

/-- What the driver gave the other people involved. -/
structure Identificacao89 where
  propria : Bool
  proprietario : Bool
  seguradora : Bool
  numeroApolice : Bool
  /-- Supporting documents (or their digital data) were asked for / were shown. -/
  comprovativosPedidos : Bool
  comprovativosExibidos : Bool

/-- Source: Lei 72/2013 [anexo] art. 89 n.ºs 1, 3 (vigor 2021-01-08). A driver involved in an accident who does not give the others
their identity, that of the owner and the insurer, and the policy number, or does not show proof on request: 120 to 600 €. -/
def coima89n3 (i : Identificacao89) : Option Coima :=
  seViola (!(i.propria && i.proprietario && i.seguradora && i.numeroApolice
    && (!i.comprovativosPedidos || i.comprovativosExibidos))) (eur 120 600)

/-- Source: Lei 72/2013 [anexo] art. 89 n.ºs 2, 4 (vigor 2021-01-08). With dead or injured, the driver must wait on the spot for an
officer: 500 to 2500 €, unless a graver sanction applies. -/
def coima89n4 (mortosOuFeridos aguardouAgente maisGrave : Bool) : Option Coima :=
  subsidiaria maisGrave (seViola (mortosOuFeridos && !aguardouAgente) (eur 500 2500))

/-! ## Arts. 90 to 94 — motorcycles, mopeds and cycles -/

/-- The species covered by art. 90. -/
inductive Tipo90 | motociclo | ciclomotor | velocipede
  deriving DecidableEq, Repr

/-- Traffic conditions relevant to riding side by side. -/
structure Condicoes90 where
  pistaEspecial : Bool
  perigoOuEmbaraco : Bool
  visibilidadeReduzida : Bool
  intensidadeTransito : Bool

/-- Source: Lei 72/2013 [anexo] art. 90 n.ºs 1 e), 2 (vigor 1900-01-01). Whether `n` vehicles may ride side by side: on a special
lane without danger or hindrance; cycles also on an ordinary lane, at most two, without reduced visibility, intense
traffic, danger or hindrance. -/
def podeSeguirAPar (t : Tipo90) (n : Nat) (c : Condicoes90) : Bool :=
  decide (n ≤ 1) || (c.pistaEspecial && !c.perigoOuEmbaraco)
    || (t == .velocipede && decide (n ≤ 2) && !c.visibilidadeReduzida && !c.intensidadeTransito && !c.perigoOuEmbaraco)

structure Conduta90 where
  maosForaDoGuiador : Bool
  assinalaManobra : Bool
  pesForaDosPedais : Bool
  fazSeRebocar : Bool
  levantaRoda : Bool
  /-- Vehicles abreast, the rider's included. -/
  aPar : Nat
  /-- Rides on the right-hand side of the lane, at a sufficient distance from bermas or pavements (n.º 3, cycles). -/
  ladoDireitoComDistancia : Bool

/-- Source: Lei 72/2013 [anexo] art. 90 n.ºs 1, 2, 3 (vigor 1900-01-01). Infraction by the rider of a motociclo, ciclomotor or
velocípede. Hands may leave the handlebar only to signal a manoeuvre; n.º 3 binds cycles only. -/
def viola90 (t : Tipo90) (x : Conduta90) (c : Condicoes90) : Bool :=
  (x.maosForaDoGuiador && !x.assinalaManobra) || x.pesForaDosPedais || x.fazSeRebocar || x.levantaRoda
    || !podeSeguirAPar t x.aPar c || (t == .velocipede && !x.ladoDireitoComDistancia)

/-- Source: Lei 72/2013 [anexo] art. 90 n.º 4 (vigor 1900-01-01). 60 to 300 €, or 30 to 150 € for the rider of a cycle. -/
def coima90 (t : Tipo90) (x : Conduta90) (c : Condicoes90) : Option Coima :=
  seViola (viola90 t x c) (if t = .velocipede then eur 30 150 else eur 60 300)

/-- Source: Lei 72/2013 [anexo] art. 91 n.º 1 (vigor 1900-01-01). Passenger under 7 on a motociclo, triciclo, quadriciclo or
ciclomotor is forbidden, except in vehicles with a rigid body not meant only for cargo. -/
def viola91n1 (e : Especie) (idadePassageiro : Nat) (caixaRigidaNaoSoCarga : Bool) : Bool :=
  e.grupoMotociclos && decide (idadePassageiro < 7) && !caixaRigidaNaoSoCarga

/-- Where a passenger of a cycle is. -/
inductive Lugar91
  /-- With a pair of pedals of their own. -/
  | pedais
  /-- On a passenger seat that is part of the cycle's design. -/
  | assento
  /-- In a device specially adapted for carrying children. -/
  | dispositivoCrianca
  | outro
  deriving DecidableEq, Repr

structure Velocipede91 where
  paresPedais : Nat
  /-- The pairs of pedals can drive the cycle simultaneously. -/
  acionamentoSimultaneo : Bool
  /-- Passenger seats provided by construction. -/
  assentosPassageiro : Nat

/-- A passenger: place and age. -/
abbrev Passageiro91 := Lugar91 × Nat

/-- Number of passengers in a given place. -/
def noLugar (l : Lugar91) (ps : List Passageiro91) : Nat := ps.countP fun p => p.1 == l

/-- Each passenger fits the alínea of their place: never `outro`, and a child device only for children under 7. -/
def lugarAdmitido (p : Passageiro91) : Bool :=
  match p.1 with
  | .pedais | .assento => true
  | .dispositivoCrianca => decide (p.2 < 7)
  | .outro => false

/-- Source: Lei 72/2013 [anexo] art. 91 n.º 2 (vigor 1900-01-01). Passengers allowed on a cycle, reading a), b) and c) as
combinable: the driver and those pedalling are at most the pairs of pedals (more than one, usable together), those on
seats at most the seats and at most two, and children under 7 in adapted devices. -/
def permitido91Cumulado (v : Velocipede91) (ps : List Passageiro91) : Bool :=
  ps.all lugarAdmitido
    && (noLugar .pedais ps == 0 || (v.acionamentoSimultaneo && decide (1 + noLugar .pedais ps ≤ v.paresPedais)))
    && decide (noLugar .assento ps ≤ min v.assentosPassageiro 2)

/-- Source: Lei 72/2013 [anexo] art. 91 n.º 2 (vigor 1900-01-01). The same, reading a), b) and c) as alternatives: all passengers must
come under a single alínea. -/
def permitido91Isolado (v : Velocipede91) (ps : List Passageiro91) : Bool :=
  permitido91Cumulado v ps
    && (ps.all (·.1 == .pedais) || ps.all (·.1 == .assento) || ps.all (·.1 == .dispositivoCrianca))

/-- Source: Lei 72/2013 [anexo] art. 91 n.ºs 2 b), 3 (vigor 1900-01-01). On a cycle with passenger seats, hands, feet and backs of the
passengers must be effectively protected. -/
def viola91n3 (v : Velocipede91) (protecaoMaosPesCostas : Bool) : Bool :=
  decide (0 < v.assentosPassageiro) && !protecaoMaosPesCostas

/-- Source: Lei 72/2013 [anexo] art. 91 n.º 4 (vigor 1900-01-01). Frame for an infraction of n.ºs 1 to 3: 60 to 300 €, with no lower frame
for cycles (contrast art. 90 n.º 4). -/
def coima91 (viola : Bool) : Option Coima := seViola viola (eur 60 300)

/-- Where they differ: a tandem with both riders pedalling and a 3-year-old in an adapted child seat. -/
theorem tandem_com_cadeira :
    permitido91Cumulado ⟨2, true, 0⟩ [(.pedais, 30), (.dispositivoCrianca, 3)] = true ∧
      permitido91Isolado ⟨2, true, 0⟩ [(.pedais, 30), (.dispositivoCrianca, 3)] = false := by decide

/-- Source: Lei 72/2013 [anexo] art. 92 (vigor 1900-01-01). On a motociclo, triciclo, quadriciclo, ciclomotor or velocípede: cargo
outside a trailer or cargo box, or an object carried by driver or passenger that may impair driving, endanger people or
things, or hinder traffic: 60 to 300 €. -/
def coima92 (e : Especie) (transportaCarga emReboqueOuCaixa objetoPerigosoOuEmbaracoso : Bool) : Option Coima :=
  seViola ((e.grupoMotociclos || e == .velocipede)
    && ((transportaCarga && !emReboqueOuCaixa) || objetoPerigosoOuEmbaracoso)) (eur 60 300)

/-- Source: Lei 72/2013 [anexo] art. 93 n.º 2 (vigor 1900-01-01). Motociclos, triciclos, quadriciclos and ciclomotores must always run
with dipped headlights and rear position lights on. `outrasLuzesArts59a61` covers the reservation for arts. 59, 60 and 61
n.º 1: the vehicle is using the other lights that those articles require at that moment. -/
def viola93n2 (e : Especie) (cruzamentoFrente presencaRetaguarda outrasLuzesArts59a61 : Bool) : Bool :=
  e.grupoMotociclos && !(cruzamentoFrente && presencaRetaguarda) && !outrasLuzesArts59a61

/-- Source: Lei 72/2013 [anexo] art. 93 n.º 3 (vigor 1900-01-01). When art. 61 makes lighting compulsory, cycles may circulate only with
the devices fixed by regulation. -/
def viola93n3 (e : Especie) (iluminacaoObrigatoria usaDispositivosRegulamentares : Bool) : Bool :=
  e == .velocipede && iluminacaoObrigatoria && !usaDispositivosRegulamentares

/-- Source: Lei 72/2013 [anexo] art. 93 n.º 4 (vigor 1900-01-01). 60 to 300 €, or 30 to 150 € for the rider of a cycle. -/
def coima93 (e : Especie) (viola : Bool) : Option Coima :=
  seViola viola (if e = .velocipede then eur 30 150 else eur 60 300)

/-- What art. 94 orders when the lights fail. -/
inductive Regime94
  /-- Art. 62.º applies with the necessary adaptations, sanction included. -/
  | artigo62
  | conduzirAMao
  | semRegra
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 94 n.ºs 1, 2 (vigor 1900-01-01). Failure of the lights: art. 62.º for the motorcycle group, pushing by
hand for cycles. -/
def regime94 (e : Especie) : Regime94 :=
  if e.grupoMotociclos then .artigo62 else if e = .velocipede then .conduzirAMao else .semRegra

/-- Source: Lei 72/2013 [anexo] art. 94 n.ºs 2, 3 (vigor 1900-01-01). Cycle with failed lights not pushed by hand: 30 to 150 €. The text
does not ask whether lights were compulsory at the time. -/
def coima94 (e : Especie) (avariaNasLuzes levadoAMao : Bool) : Option Coima :=
  seViola (regime94 e == .conduzirAMao && avariaNasLuzes && !levadoAMao) (eur 30 150)

/-- Taken literally, 94 n.º 2 punishes riding in full daylight with a failed lamp, where 93 n.º 3 asks for no lamp at all. -/
theorem avaria_de_dia (usaDispositivos : Bool) :
    coima94 .velocipede true false = some (eur 30 150) ∧
      coima93 .velocipede (viola93n3 .velocipede false usaDispositivos) = none := by
  cases usaDispositivos <;> decide

/-! ## Art. 97 — animals and animal-drawn vehicles -/

/-- Source: Lei 72/2013 [anexo] art. 97 n.º 1 (vigor 1900-01-01). Driver of an animal-drawn vehicle or of animals: must keep control and
avoid hindrance or danger to traffic. -/
def viola97n1 (mantemDominio impedimentoOuPerigo : Bool) : Bool := !mantemDominio || impedimentoOuPerigo

/-- Source: Lei 72/2013 [anexo] art. 97 n.º 2 (vigor 1900-01-01). On bridges, in tunnels and on level crossings, animals, harnessed or
not, must go at walking pace. -/
def viola97n2 (ponteTunelOuPassagemNivel aPasso : Bool) : Bool := ponteTunelOuPassagemNivel && !aPasso

/-- Source: Lei 72/2013 [anexo] art. 97 n.º 3 (vigor 1900-01-01). Cattle entering the public road must be signalled by the driver and come
in by paths or accesses meant for it. -/
def viola97n3 (entradaDeGado assinalada porCaminhoProprio : Bool) : Bool :=
  entradaDeGado && !(assinalada && porCaminhoProprio)

/-- Source: Lei 72/2013 [anexo] art. 97 n.º 4 (vigor 1900-01-01). When art. 61 makes light signalling compulsory, animal-drawn vehicles and
animals in a group need a white lantern visible in both directions of traffic. -/
def viola97n4 (sinalizacaoObrigatoria tracaoAnimalOuGrupo lanternaBranca visivelAmbosSentidos : Bool) : Bool :=
  sinalizacaoObrigatoria && tracaoAnimalOuGrupo && !(lanternaBranca && visivelAmbosSentidos)

/-- Source: Lei 72/2013 [anexo] art. 97 n.º 5 (vigor 1900-01-01). Infraction of n.ºs 1 to 4: 30 to 150 €. -/
def coima97n5 (viola : Bool) : Option Coima := seViola viola (eur 30 150)

/-- Source: Lei 72/2013 [anexo] art. 97 n.º 6 (vigor 1900-01-01). Owner who lets an animal stray on the public road so as to block or
endanger traffic: 30 to 150 €. -/
def coima97n6 (deixaVaguear impedeOuPerigaTransito : Bool) : Option Coima :=
  seViola (deixaVaguear && impedeOuPerigaTransito) (eur 30 150)

/-! ## Arts. 99 to 104 — pedestrians -/

/-- Place and circumstances of a pedestrian. -/
structure Peao where
  /-- Pavements, lanes or crossings meant for pedestrians exist / can be used. -/
  existeLocal : Bool
  localUtilizavel : Bool
  existeBerma : Bool
  bermaUtilizavel : Bool
  atravessa : Bool
  /-- Carries objects that by size or nature may endanger other pedestrians. -/
  objetosPerigosos : Bool
  /-- Vehicles are banned from the road. -/
  viaProibidaAVeiculos : Bool
  /-- In organized formation led by a monitor, or in a procession. -/
  formacaoOuCortejo : Bool

/-- The alíneas of 99 n.º 2. -/
inductive Caso99 | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 99 n.º 2 a), b), c), d), e) (vigor 1900-01-01). The cases in which pedestrians may walk on the
carriageway. -/
def caso99 (p : Peao) : Caso99 → Bool
  | .a => p.atravessa
  | .b => !(p.existeLocal && p.localUtilizavel) && !(p.existeBerma && p.bermaUtilizavel)
  | .c => p.objetosPerigosos
  | .d => p.viaProibidaAVeiculos
  | .e => p.formacaoOuCortejo

/-- Where the pedestrian walks. -/
inductive Onde
  | localProprio | berma | faixa
  /-- The special lanes of art. 78.º, meant for animals or some kinds of vehicle. -/
  | pistaEspecial
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 99 n.ºs 1, 2, 3 (vigor 1900-01-01). Whether the pedestrian may walk there: their own places; the berma
failing those; the carriageway in the cases of n.º 2, with prudence and without harming traffic; the special lanes in
cases b), c) and e), if traffic intensity allows and their users are not harmed. -/
def permitido99 (p : Peao) (prudenteSemPrejuizo intensidadePermite naoPrejudicaPista : Bool) : Onde → Bool
  | .localProprio => p.existeLocal
  | .berma => p.existeBerma && !(p.existeLocal && p.localUtilizavel)
  | .faixa => (caso99 p .a || caso99 p .b || caso99 p .c || caso99 p .d || caso99 p .e) && prudenteSemPrejuizo
  | .pistaEspecial => (caso99 p .b || caso99 p .c || caso99 p .e) && intensidadePermite && naoPrejudicaPista

/-- Source: Lei 72/2013 [anexo] art. 99 n.º 4 (vigor 1900-01-01). Single file on the carriageway from dusk to dawn and whenever visibility
or traffic intensity advise it, except in a procession or formation organized as art. 102.º requires. -/
def viola99n4 (naFaixa noite visibilidadeAconselha intensidadeAconselha cortejoNosTermosDo102 filaUnica : Bool) : Bool :=
  naFaixa && (noite || visibilidadeAconselha || intensidadeAconselha) && !cortejoNosTermosDo102 && !filaUnica

/-- Source: Lei 72/2013 [anexo] art. 99 n.º 5 (vigor 1900-01-01). Infraction of n.ºs 1 to 4: 10 to 50 €. -/
def coima99n5 (viola : Bool) : Option Coima := seViola viola (eur 10 50)

/-- Source: Lei 72/2013 [anexo] art. 99 n.º 6 (vigor 1900-01-01). Whoever, in breach of duties of care and protection, does not prevent a
minor under 16 in their charge from playing on the carriageway of a public road: 30 to 150 €. -/
def coima99n6 (idade : Nat) (aSeuCargo brincaNaFaixa violaDeverDeCuidado impediu : Bool) : Option Coima :=
  seViola (decide (idade < 16) && aSeuCargo && brincaNaFaixa && violaDeverDeCuidado && !impediu) (eur 30 150)

/-- Art. 78.º n.º 4 (not in this batch): pedestrians may use the special lanes only when there are no places specially meant
for them. -/
def permitido78n4 (p : Peao) : Bool := !p.existeLocal

/-- Arts. 78 n.º 4 and 99 n.º 3 conflict exactly when pedestrian places exist and 99 n.º 3 opens the special lane all the same:
bulky objects, a procession, or no pavement or berma that can be used. -/
theorem conflito_pistas (p : Peao) :
    (permitido99 p true true true .pistaEspecial = true ∧ permitido78n4 p = false) ↔
      p.existeLocal = true ∧ (p.objetosPerigosos = true ∨ p.formacaoOuCortejo = true ∨
        (p.localUtilizavel = false ∧ (p.existeBerma && p.bermaUtilizavel) = false)) := by
  rcases p with ⟨a, b, c, d, e, f, g, h⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases f <;> cases h <;>
    simp [permitido99, permitido78n4, caso99]

inductive Lado | direita | esquerda
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 100 n.º 1 (vigor 1900-01-01). On the places meant for them pedestrians keep right, except where
vehicles are banned (99 n.º 2 d)). -/
def viola100n1 (p : Peao) (onde : Onde) (lado : Lado) : Bool :=
  onde == .localProprio && !caso99 p .d && lado == .esquerda

/-- Source: Lei 72/2013 [anexo] art. 100 n.º 2 (vigor 1900-01-01). In cases b) and c) of 99 n.º 2, pedestrians walking along the
carriageway keep to its left side unless that compromises their safety. -/
def viola100n2 (p : Peao) (onde : Onde) (lado : Lado) (esquerdaInsegura : Bool) : Bool :=
  onde == .faixa && !p.atravessa && (caso99 p .b || caso99 p .c) && lado == .direita && !esquerdaInsegura

/-- Source: Lei 72/2013 [anexo] art. 100 n.º 3 (vigor 1900-01-01). In cases b), c) and e) of 99 n.º 2, as close as possible to the edge of
the carriageway. -/
def viola100n3 (p : Peao) (onde : Onde) (maisProximoPossivelDoLimite : Bool) : Bool :=
  onde == .faixa && !p.atravessa && (caso99 p .b || caso99 p .c || caso99 p .e) && !maisProximoPossivelDoLimite

/-- Source: Lei 72/2013 [anexo] art. 100 n.º 4 (vigor 1900-01-01). Infraction of n.ºs 1 to 3: 10 to 50 €. -/
def coima100 (viola : Bool) : Option Coima := seViola viola (eur 10 50)

/-- Source: Lei 72/2013 [anexo] art. 101 n.º 3 (vigor 1900-01-01). Where a pedestrian may cross: on a signposted crossing or, when there is
none at less than 50 m (`maisProximaCm`, `none` if there is none at all), perpendicularly to the axis of the road. -/
def localTravessiaPermitido (naPassagem : Bool) (maisProximaCm : Option Nat) (perpendicular : Bool) : Bool :=
  naPassagem || ((match maisProximaCm with | some d => decide (5000 ≤ d) | none => true) && perpendicular)

structure Travessia101 where
  /-- Made sure beforehand, given distance and speed of vehicles, that crossing was safe (n.º 1). -/
  certificouSe : Bool
  /-- Crossed as quickly as possible (n.º 2). -/
  maisRapidoPossivel : Bool
  naPassagem : Bool
  maisProximaCm : Option Nat
  perpendicular : Bool

/-- Source: Lei 72/2013 [anexo] art. 101 n.ºs 1, 2, 3 (vigor 1900-01-01). Infraction when crossing. -/
def viola101travessia (t : Travessia101) : Bool :=
  !t.certificouSe || !t.maisRapidoPossivel || !localTravessiaPermitido t.naPassagem t.maisProximaCm t.perpendicular

/-- Source: Lei 72/2013 [anexo] art. 101 n.º 4 (vigor 1900-01-01). Stopping on the carriageway, or using pavements and bermas, so as to harm or
disturb traffic. -/
def viola101n4 (paraNaFaixa usaPasseioOuBerma prejudicaTransito : Bool) : Bool :=
  (paraNaFaixa || usaPasseioOuBerma) && prejudicaTransito

/-- Source: Lei 72/2013 [anexo] art. 101 n.º 5 (vigor 1900-01-01). Infraction of n.ºs 1 to 4: 10 to 50 €. -/
def coima101 (viola : Bool) : Option Coima := seViola viola (eur 10 50)

/-- Lights and vests of a procession or organized formation. -/
structure Cortejo102 where
  /-- White lights to the front / red lights to the rear, on the left side. -/
  brancasFrenteEsquerda : Nat
  vermelhasTrasEsquerda : Nat
  /-- Retro-reflective vests worn at the beginning / at the end. -/
  coletesInicio : Nat
  coletesFim : Nat

/-- Source: Lei 72/2013 [anexo] art. 102 (vigor 1900-01-01). On the carriageway from dusk to dawn, or whenever visibility advises it:
at least one white light to the front and one red to the rear, both on the left, and at least two vests, one at each
end; otherwise 30 to 150 €. -/
def coima102 (naFaixa noite visibilidadeAconselha : Bool) (c : Cortejo102) : Option Coima :=
  seViola (naFaixa && (noite || visibilidadeAconselha)
    && !(decide (1 ≤ c.brancasFrenteEsquerda) && decide (1 ≤ c.vermelhasTrasEsquerda)
      && decide (1 ≤ c.coletesInicio) && decide (1 ≤ c.coletesFim))) (eur 30 150)

/-- A crossing for pedestrians or cycles which the driver approaches. -/
structure Passagem103 where
  assinalada : Bool
  reguladaPorLuzes : Bool
  reguladaPorAgente : Bool

/-- Source: Lei 72/2013 [anexo] art. 103 n.º 1 (vigor 1900-01-01). Signposted crossing with traffic lights: the duty of n.º 1 applies, even
if the light lets the driver go. -/
def aplica103n1 (p : Passagem103) : Bool := p.assinalada && p.reguladaPorLuzes

/-- Source: Lei 72/2013 [anexo] art. 103 n.º 2 (vigor 1900-01-01). Crossing regulated neither by lights nor by an officer. -/
def aplica103n2 (p : Passagem103) : Bool := !p.reguladaPorLuzes && !p.reguladaPorAgente

/-- Source: Lei 72/2013 [anexo] art. 103 n.ºs 1, 2 (vigor 1900-01-01). Infraction on approaching a crossing. n.º 1: not letting pass those
who have already begun to cross. n.º 2: not slowing down, or not letting them pass (stopping if necessary). -/
def viola103passagem (p : Passagem103) (jaIniciaramTravessia reduziu deixouPassar : Bool) : Bool :=
  (aplica103n1 p && jaIniciaramTravessia && !deixouPassar)
    || (aplica103n2 p && (!reduziu || (jaIniciaramTravessia && !deixouPassar)))

/-- Source: Lei 72/2013 [anexo] art. 103 n.º 3 (vigor 1900-01-01). Changing direction, even without a crossing: the driver must slow down and
let pass (stopping if necessary) those crossing the carriageway of the road being entered. -/
def viola103n3 (mudaDeDirecao aAtravessarViaDeEntrada reduziu deixouPassar : Bool) : Bool :=
  mudaDeDirecao && (!reduziu || (aAtravessarViaDeEntrada && !deixouPassar))

/-- Source: Lei 72/2013 [anexo] art. 103 n.º 4 (vigor 1900-01-01). Infraction of n.ºs 1 to 3: 120 to 600 €. -/
def coima103 (viola : Bool) : Option Coima := seViola viola (eur 120 600)

/-- Ways of moving considered in art. 104. -/
inductive Modo104
  | carroDeMao
  /-- Cycle pushed by hand. -/
  | velocipedeAMao (rodas : Nat) (carroAtrelado : Bool)
  /-- Pram or carriage of a person with a disability, pushed by hand. -/
  | carroCriancaOuDeficienteAMao
  /-- Cycle ridden by a child; 17 n.º 3 allows it on the pavement if pedestrians are not endangered or disturbed. -/
  | velocipedePorCrianca (idade : Nat) (noPasseio perigaOuPerturbaPeoes : Bool)
  /-- Scooter, skates or similar. -/
  | trotinetaPatinsOuAnalogo (comMotor : Bool)
  | cadeiraRodasMotorEletrico
  /-- Motocultivador driven by hand. -/
  | motocultivadorAMao (comReboqueOuRetrotrem : Bool)

/-- Source: Lei 72/2013 [anexo] art. 104 (vigor 1900-01-01). What is equated to pedestrian traffic, alíneas a) to f). -/
def equiparadoPeao : Modo104 → Bool
  | .carroDeMao => true
  | .velocipedeAMao rodas atrelado => rodas == 2 && !atrelado
  | .carroCriancaOuDeficienteAMao => true
  | .velocipedePorCrianca idade passeio periga => decide (idade ≤ 10) && passeio && !periga
  | .trotinetaPatinsOuAnalogo motor => !motor
  | .cadeiraRodasMotorEletrico => true
  | .motocultivadorAMao reboque => !reboque

/-! ## Arts. 105 to 107 — classes of motor vehicle -/

/-- Engine type. Positive and compression ignition are the two kinds of internal combustion engine. -/
inductive Motor | ignicaoComandada | ignicaoCompressao | eletrico
  deriving DecidableEq, Repr

def Motor.combustaoInterna : Motor → Bool
  | .eletrico => false
  | _ => true

inductive Uso | passageiros | mercadorias
  deriving DecidableEq, Repr

/-- A motor vehicle. Units: mm³, W, m/h, g. -/
structure Veiculo where
  /-- Wheels, a side-car not counted. -/
  rodas : Nat
  rodasSimetricas : Bool
  motor : Motor
  /-- Irrelevant for electric motors. -/
  cilindrada : Nat
  potencia : Nat
  /-- Maximum speed on the level, by construction. -/
  velMax : Nat
  /-- Unladen mass, batteries of an electric vehicle excluded. -/
  massaSemCarga : Nat
  tara : Nat
  uso : Uso
  /-- Meant by its function for the public road, and not bound to rails. -/
  viaPublicaSemCarris : Bool

/-- Source: Lei 72/2013 [anexo] art. 105 (vigor 1900-01-01). Automóvel: motor vehicle with at least four wheels, tara above 550 kg, maximum
speed by construction above 25 km/h, meant for the public road and not on rails. -/
def automovel (v : Veiculo) : Bool :=
  decide (4 ≤ v.rodas) && decide (550000 < v.tara) && decide (25000 < v.velMax) && v.viaPublicaSemCarris

/-- Source: Lei 72/2013 [anexo] art. 107 n.º 1 (vigor 2021-01-08). Motociclo: two wheels and more than 50 cm³ (internal combustion), or more
than 45 km/h, or more than 4 kW. -/
def motociclo (v : Veiculo) : Bool :=
  v.rodas == 2 && ((v.motor.combustaoInterna && decide (50000 < v.cilindrada))
    || decide (45000 < v.velMax) || decide (4000 < v.potencia))

/-- Source: Lei 72/2013 [anexo] art. 107 n.º 2 (vigor 2021-01-08). Ciclomotor: two or three wheels, at most 45 km/h and 4 kW; at most 50 cm³
with positive ignition and, only for three wheels, at most 500 cm³ with compression ignition. -/
def ciclomotor (v : Veiculo) : Bool :=
  decide (v.velMax ≤ 45000) && decide (v.potencia ≤ 4000) &&
    ((v.rodas == 2 && (v.motor != .ignicaoComandada || decide (v.cilindrada ≤ 50000)))
      || (v.rodas == 3 && (match v.motor with
        | .ignicaoComandada => decide (v.cilindrada ≤ 50000)
        | .ignicaoCompressao => decide (v.cilindrada ≤ 500000)
        | .eletrico => true)))

/-- Source: Lei 72/2013 [anexo] art. 107 n.º 3 (vigor 2021-01-08). Triciclo: three symmetrical wheels and more than 45 km/h, or more than 4 kW,
or more than 50 cm³ (positive ignition) or 500 cm³ (compression ignition). -/
def triciclo (v : Veiculo) : Bool :=
  v.rodas == 3 && v.rodasSimetricas && (decide (45000 < v.velMax) || decide (4000 < v.potencia)
    || (match v.motor with
      | .ignicaoComandada => decide (50000 < v.cilindrada)
      | .ignicaoCompressao => decide (500000 < v.cilindrada)
      | .eletrico => false))

/-- Source: Lei 72/2013 [anexo] art. 107 n.º 4 a) (vigor 2021-01-08). Light quadriciclo: four wheels, at most 45 km/h, at most 425 kg unladen, and
at most 50 cm³ (positive ignition) or 500 cm³ (compression ignition). No power limit. -/
def quadricicloLigeiro (v : Veiculo) : Bool :=
  v.rodas == 4 && decide (v.velMax ≤ 45000) && decide (v.massaSemCarga ≤ 425000) &&
    (match v.motor with
      | .ignicaoComandada => decide (v.cilindrada ≤ 50000)
      | .ignicaoCompressao => decide (v.cilindrada ≤ 500000)
      | .eletrico => true)

/-- Mass limit of the heavy quadriciclo: 450 kg for passengers, 600 kg for goods. -/
def limiteMassaPesado : Uso → Nat
  | .passageiros => 450000
  | .mercadorias => 600000

/-- Source: Lei 72/2013 [anexo] art. 107 n.º 4 b) (vigor 2021-01-08). The words of alínea b): four wheels and unladen mass of at most 450 kg
(passengers) or 600 kg (goods). -/
def cabeEmPesado (v : Veiculo) : Bool := v.rodas == 4 && decide (v.massaSemCarga ≤ limiteMassaPesado v.uso)

inductive ClasseQuad | ligeiro | pesado
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 107 n.º 4 (vigor 2021-01-08). Class of a quadriciclo, pesado being residual; `none` if it is not one. -/
def quadriciclo (v : Veiculo) : Option ClasseQuad :=
  if quadricicloLigeiro v then some .ligeiro else if cabeEmPesado v then some .pesado else none

/-- Every light quadriciclo also meets the words of alínea b). -/
theorem ligeiro_cabe_em_pesado (v : Veiculo) : quadricicloLigeiro v = true → cabeEmPesado v = true := by
  intro h
  simp only [quadricicloLigeiro, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨hr, _⟩, hm⟩, _⟩ := h
  simp only [cabeEmPesado, Bool.and_eq_true, decide_eq_true_eq]
  refine ⟨hr, ?_⟩
  cases v.uso <;> simp only [limiteMassaPesado] <;> omega

/-- Two wheels: no gap between motociclo and ciclomotor. -/
theorem duas_rodas_sem_lacuna (v : Veiculo) (h : v.rodas = 2) : motociclo v = true ∨ ciclomotor v = true := by
  cases hm : v.motor <;> simp [motociclo, ciclomotor, Motor.combustaoInterna, h, hm] <;> omega

/-- FINDING. Two wheels: a vehicle is both motociclo and ciclomotor exactly when it has a compression-ignition engine above
50 cm³ and does not exceed 45 km/h or 4 kW. -/
theorem duas_rodas_sobreposicao (v : Veiculo) (h : v.rodas = 2) :
    (motociclo v = true ∧ ciclomotor v = true) ↔
      v.motor = .ignicaoCompressao ∧ 50000 < v.cilindrada ∧ v.velMax ≤ 45000 ∧ v.potencia ≤ 4000 := by
  cases hm : v.motor <;> simp [motociclo, ciclomotor, Motor.combustaoInterna, h, hm] <;> omega

/-- Three symmetrical wheels: exactly one of triciclo and ciclomotor. -/
theorem tres_rodas_particao (v : Veiculo) (h : v.rodas = 3) (s : v.rodasSimetricas = true) :
    triciclo v = !ciclomotor v := by
  rw [Bool.eq_iff_iff]
  cases hm : v.motor <;> simp [triciclo, ciclomotor, h, s, hm] <;> omega

/-- FINDING (gap; depends on reading 107 n.º 4 as exhaustive). A four-wheeler for the public road
that is not a light quadriciclo is neither quadriciclo nor automóvel exactly when it is above the
mass limit of 107 n.º 4 b) and yet has tara of at most 550 kg or speed of at most 25 km/h. -/
theorem quatro_rodas_sem_classe (v : Veiculo) (h : v.rodas = 4) (p : v.viaPublicaSemCarris = true)
    (nl : quadricicloLigeiro v = false) :
    (quadriciclo v = none ∧ automovel v = false) ↔
      limiteMassaPesado v.uso < v.massaSemCarga ∧ (v.tara ≤ 550000 ∨ v.velMax ≤ 25000) := by
  simp [quadriciclo, nl, cabeEmPesado, automovel, h, p]
  omega

/-- FINDING (overlap; depends on 107 n.º 4 not prevailing over 105). A four-wheeler for the public
road is both heavy-quadriciclo material and automóvel exactly when it is within the mass limit and
has tara above 550 kg and speed above 25 km/h. -/
theorem quatro_rodas_duas_classes (v : Veiculo) (h : v.rodas = 4) (p : v.viaPublicaSemCarris = true) :
    (cabeEmPesado v = true ∧ automovel v = true) ↔
      v.massaSemCarga ≤ limiteMassaPesado v.uso ∧ 550000 < v.tara ∧ 25000 < v.velMax := by
  simp [cabeEmPesado, automovel, h, p]

/-- A passenger four-wheeler of 455 kg unladen and tara of 540 kg is in no class. The gap does not
need the two masses to differ: see `exemplos_com_a_mesma_massa`. -/
theorem exemplo_sem_classe :
    let v : Veiculo := ⟨4, true, .ignicaoComandada, 400000, 15000, 80000, 455000, 540000, .passageiros, true⟩
    quadriciclo v = none ∧ automovel v = false := by decide

/-- A goods four-wheeler of 580 kg unladen and tara of 590 kg (no driver counted) is a heavy quadriciclo and an automóvel. -/
theorem exemplo_duas_classes :
    let v : Veiculo := ⟨4, true, .ignicaoComandada, 400000, 15000, 80000, 580000, 590000, .mercadorias, true⟩
    quadriciclo v = some .pesado ∧ automovel v = true := by decide

/-- The gap (passengers, 500 kg) and the overlap (goods, 580 kg) are still there if "tara" and
"massa sem carga" are the same quantity. -/
theorem exemplos_com_a_mesma_massa :
    let p : Veiculo :=
      ⟨4, true, .ignicaoComandada, 400000, 15000, 80000, 500000, 500000, .passageiros, true⟩
    let m : Veiculo :=
      ⟨4, true, .ignicaoComandada, 400000, 15000, 80000, 580000, 580000, .mercadorias, true⟩
    (quadriciclo p = none ∧ automovel p = false) ∧
      quadriciclo m = some .pesado ∧ automovel m = true := by decide

/-- Source: Lei 72/2013 [anexo] art. 107 n.º 4 (vigor 2021-01-08). The reading in which four wheels
are enough for a quadriciclo and a) and b) only divide the class. -/
def quadricicloSoPelasRodas (v : Veiculo) : Bool := v.rodas == 4

/-- In that reading no four-wheeler is without a class. This holds by construction: the definition
asks only for the four wheels. -/
theorem quatro_rodas_sem_lacuna (v : Veiculo) (h : v.rodas = 4) :
    quadricicloSoPelasRodas v = true ∨ automovel v = true := by
  simp [quadricicloSoPelasRodas, h]

/-- Source: Lei 72/2013 [anexo] art. 105 and art. 107 n.º 4 (vigor 2021-01-08). Automóvel in the
reading in which 107 n.º 4 prevails as the special rule. -/
def automovelSalvoQuadriciclo (v : Veiculo) : Bool := automovel v && (quadriciclo v).isNone

/-- In that reading no vehicle is both. This holds by construction: the definition leaves out every
quadriciclo. -/
theorem quatro_rodas_sem_sobreposicao (v : Veiculo) (h : (quadriciclo v).isSome = true) :
    automovelSalvoQuadriciclo v = false := by
  cases hq : quadriciclo v <;> simp_all [automovelSalvoQuadriciclo]

inductive ClasseAuto | ligeiro | pesado
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 106 n.º 1 a) (vigor 1900-01-01). Light automóvel: gross weight of at most 3500 kg and at most nine seats,
the driver's included. Weight in g. -/
def autoLigeiro (pesoBruto lotacao : Nat) : Bool := decide (pesoBruto ≤ 3500000) && decide (lotacao ≤ 9)

/-- Source: Lei 72/2013 [anexo] art. 106 n.º 1 b) (vigor 1900-01-01). Heavy automóvel: gross weight above 3500 kg or more than nine seats. -/
def autoPesado (pesoBruto lotacao : Nat) : Bool := decide (3500000 < pesoBruto) || decide (9 < lotacao)

/-- Type of an automóvel by use. -/
inductive Tipo106
  | normal (u : Uso)
  /-- Special vehicle, named by regulation according to its purpose. -/
  | especial (u : Uso)
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 106 n.ºs 2, 3 (vigor 1900-01-01). Passenger or goods vehicle by the use it is meant for; special when meant
for a function other than normal transport. -/
def tipo106 (u : Uso) (funcaoDiferenteDoTransporteNormal : Bool) : Tipo106 :=
  if funcaoDiferenteDoTransporteNormal then .especial u else .normal u

/-! ## Art. 110 — trailers -/

/-- What tows the trailer. -/
inductive Trator110 | tratorAgricola | motocultivador | outroVeiculoMotor
  deriving DecidableEq

structure Reboque110 where
  /-- The front rests on the towing vehicle, which carries part of the weight. -/
  frenteAssentaNoTrator : Bool
  destinadoA : Trator110

/-- Names of art. 110 n.ºs 1 to 3. -/
inductive Nome110 | reboque | semirreboque | reboqueAgricola | semirreboqueAgricola
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 110 n.ºs 1, 2, 3 (vigor 1900-01-01). Name of a vehicle meant to be towed by a motor vehicle. -/
def nome110 (r : Reboque110) : Nome110 :=
  let agricola := r.destinadoA == .tratorAgricola || r.destinadoA == .motocultivador
  match r.frenteAssentaNoTrator, agricola with
  | false, false => .reboque
  | true, false => .semirreboque
  | false, true => .reboqueAgricola
  | true, true => .semirreboqueAgricola

inductive Trabalhos110 | agricolasOuFlorestais | industriais
  deriving DecidableEq

inductive Maquina110 | agricolaRebocavel | industrialRebocavel
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 110 n.ºs 4, 5 (vigor 1900-01-01). A machine that is on the public road only when towed is a towable
agricultural (or forestry) or industrial machine, according to its work. -/
def maquina110 (t : Trabalhos110) (soTransitaRebocada : Bool) : Option Maquina110 :=
  if soTransitaRebocada then
    some (match t with | .agricolasOuFlorestais => .agricolaRebocavel | .industriais => .industrialRebocavel)
  else none

/-- Use of trailers by one motor vehicle. -/
structure Uso110 where
  reboques : Nat
  transportePublicoPassageiros : Bool
  /-- Trailer for luggage, on a taxi or a heavy vehicle used to carry passengers. -/
  bagagemEmTaxiOuPesado : Bool
  comboioTuristico : Bool
  /-- Agricultural or forestry tractor, within what the local regulation allows. -/
  tratorPorRegulamentoLocal : Bool

/-- Source: Lei 72/2013 [anexo] art. 110 n.º 8 (vigor 1900-01-01). Exceptions to n.ºs 6 and 7: one luggage trailer on taxis and heavy passenger
vehicles, tourist trains, and tractors as the local regulation provides. -/
def excetuado110 (u : Uso110) : Bool :=
  (u.bagagemEmTaxiOuPesado && u.reboques == 1) || u.comboioTuristico || u.tratorPorRegulamentoLocal

/-- Source: Lei 72/2013 [anexo] art. 110 n.ºs 6, 7, 9 (vigor 1900-01-01). More than one trailer, or any trailer in public passenger transport,
outside the exceptions: 120 to 600 €. -/
def coima110 (u : Uso110) : Option Coima :=
  seViola ((decide (1 < u.reboques) || (u.transportePublicoPassageiros && decide (0 < u.reboques)))
    && !excetuado110 u) (eur 120 600)

/-! ## Art. 112 — cycles -/

/-- Source: Lei 72/2013 [anexo] art. 112 n.º 1 (vigor 2021-01-08). Velocípede: two or more wheels, driven by the rider's own effort through pedals
or similar devices. -/
def velocipede (rodas : Nat) (esforcoPorPedaisOuAnalogos : Bool) : Bool := decide (2 ≤ rodas) && esforcoPorPedaisOuAnalogos

/-- Auxiliary motor of a cycle. Units: W and m/h. -/
structure Auxiliar where
  potenciaContinua : Nat
  /-- Power falls progressively as speed rises. -/
  reducaoProgressiva : Bool
  /-- Highest speed at which the motor still gives power. -/
  velMaxAssistida : Nat
  /-- Power is cut when the rider stops pedalling. -/
  cortaSemPedalar : Bool

/-- Source: Lei 72/2013 [anexo] art. 112 n.º 2 (vigor 2021-01-08). Cycle with motor (the vehicle being a velocípede under n.º 1): continuous power
of at most 1,0 kW, progressively reduced, cut at 25 km/h or earlier if the rider stops pedalling. Equated to a velocípede
by n.º 3 a). -/
def velocipedeComMotor (a : Auxiliar) : Bool :=
  decide (a.potenciaContinua ≤ 1000) && a.reducaoProgressiva && decide (a.velMaxAssistida ≤ 25000) && a.cortaSemPedalar

/-- Source: Lei 72/2013 [anexo] art. 112 n.ºs 6, 7, 8 (vigor 2021-01-08). Cycle whose auxiliary motor exceeds 1,0 kW, or is not cut when pedalling
stops, or whose maximum speed exceeds 25 km/h: coima of 60 to 300 € and immediate seizure. -/
def irregular112n8 (a : Auxiliar) : Bool :=
  decide (1000 < a.potenciaContinua) || !a.cortaSemPedalar || decide (25000 < a.velMaxAssistida)

/-- Kinds of motorized device of 112 n.º 3 b). -/
inductive Dispositivo112
  | trotinetaEletrica
  /-- Self-balancing, self-propelled device with an electric motor. -/
  | autoequilibradoEletrico
  /-- Other similar means of circulation with a motor. -/
  | analogoComMotor
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 72/2013 [anexo] art. 112 n.º 4 (vigor 2021-01-08). Trotineta: two wheels in line holding a base for the feet, ridden standing and
steered by a handlebar reaching waist height. -/
def trotineta (rodas : Nat) (emSerie baseParaOsPes conduzidaEmPe guiadorAteACintura : Bool) : Bool :=
  rodas == 2 && emSerie && baseParaOsPes && conduzidaEmPe && guiadorAteACintura

/-- Source: Lei 72/2013 [anexo] art. 112 n.º 3 b) (vigor 2021-01-08). Electric scooters and similar devices equated to velocípedes: continuous power
of at most 0,25 kW and at most 25 km/h on the level. -/
def equiparado112 (d : Dispositivo112) (potencia velMax : Nat) : Bool :=
  d != .outro && decide (potencia ≤ 250) && decide (velMax ≤ 25000)

/-- 112 n.º 3 b) with "de 0,25 kW" and "atingindo … 25 km/h" taken as exact values. -/
def equiparado112Exato (d : Dispositivo112) (potencia velMax : Nat) : Bool :=
  d != .outro && potencia == 250 && velMax == 25000

/-- Source: Lei 72/2013 [anexo] art. 112 n.ºs 5, 6 (vigor 2021-01-08). Scooters and similar devices above 0,25 kW or 25 km/h: their technical features
and circulation are left to a decreto regulamentar. -/
def foraDosLimites112 (d : Dispositivo112) (potencia velMax : Nat) : Bool :=
  d != .outro && (decide (250 < potencia) || decide (25000 < velMax))

/-- Outcome of n.ºs 6 and 7. -/
structure Sancao112 where
  coima : Coima
  apreensaoImediata : Bool
  deriving DecidableEq

/-- Source: Lei 72/2013 [anexo] art. 112 n.ºs 6, 7 (vigor 2021-01-08). Riding a device above the limits in breach of the technical features and
circulation rules of that decree: 60 to 300 € and immediate seizure. -/
def sancao112dispositivo (d : Dispositivo112) (potencia velMax : Nat) (desrespeitaRegimeN5 : Bool) : Option Sancao112 :=
  if foraDosLimites112 d potencia velMax && desrespeitaRegimeN5 then some ⟨eur 60 300, true⟩ else none

/-- Source: Lei 72/2013 [anexo] art. 112 n.ºs 6, 7, 8 (vigor 2021-01-08). The same sanction for a cycle with an irregular auxiliary motor. -/
def sancao112velocipede (a : Auxiliar) : Option Sancao112 :=
  if irregular112n8 a then some ⟨eur 60 300, true⟩ else none

/-- Read as exact values, n.º 3 b) would leave every weaker or slower device neither equated to a cycle nor within n.º 6. -/
theorem leituras112_diferem (d : Dispositivo112) (h : d ≠ .outro) (p s : Nat) :
    (equiparado112Exato d p s = false ∧ foraDosLimites112 d p s = false) ↔
      (p ≤ 250 ∧ s ≤ 25000 ∧ ¬(p = 250 ∧ s = 25000)) := by
  simp [foraDosLimites112, equiparado112Exato, h]
  omega

/-- A cycle that fails n.º 2 escapes n.º 8 exactly when its only defect is that power is not progressively reduced. -/
theorem velocipede_sem_reducao_progressiva (a : Auxiliar) :
    (velocipedeComMotor a = false ∧ irregular112n8 a = false) ↔
      a.reducaoProgressiva = false ∧ a.potenciaContinua ≤ 1000 ∧ a.velMaxAssistida ≤ 25000 ∧ a.cortaSemPedalar = true := by
  rcases a with ⟨p, r, s, c⟩
  cases r <;> cases c <;> simp [velocipedeComMotor, irregular112n8] <;> omega

end Law.Acts.Lei_72_2013.P004
