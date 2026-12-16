import Law.Common

/-!
# DL 129/2002 — Regulamento dos Requisitos Acústicos dos Edifícios (RRAE), batch 007

## Articles formalized
* [decreto] art. 4 (entry into force 60 days after publication on 2002-05-11).
* [anexo] art. 3 (technician qualification n.º 2; responsibility declaration dispensing prior municipal
  appraisal n.º 3-4; LNEC six-month period n.º 7, trigger as input).
* [anexo] art. 5 (housing / mixed buildings and hotels: façade, partition, common-area, commercial-area,
  impact and equipment limits; hotel room = fogo; uncertainty I = 3 dB; rehabilitation regime n.º 8-9).
* [anexo] art. 6 (commerce / services), art. 7 (schools), art. 8 (hospitals): the limits stated in the text;
  values held only in the annex quadros (not in this batch) are parameters.
* [anexo] art. 9 (sports halls), art. 10 (passenger stations > 350 m³), art. 10-A (auditoriums, cinemas).

## Modelling choices
* Sound indices in whole dB (`Int`). Reverberation time `T` in milliseconds (`Nat`), volume `V` in m³ (`Nat`).
* `T ≤ k·V^(1/3)` (k in thousandths of a second) is decided exactly as `T³ ≤ k³·V`.
* `T ≤ 0,32 + 0,17·log₁₀ V` is decided exactly: with `T` in ms, `T − 320 ≤ 170·log₁₀ V ⇔ 10^(T−320) ≤ V^170`
  (truncated subtraction covers `T < 320`, where it holds for every `V ≥ 1`).
* "valor obtido … diminuído do factor I no valor de X % do limite regulamentar, satisfaça o limite" is read as
  `T − X%·L ≤ L`, i.e. `T ≤ (1+X)·L`. For dB: "acrescido de 3 dB" for minima (`D + 3 ≥ limit`), "diminuído de
  3 dB" for maxima (`L − 3 ≤ limit`).
* Façade translucent area "superior a 60 %": `100·translucent > 60·facade` (areas as `Nat`); then the
  adaptation term C/Ctr (an input, usually negative) is added to the measured index.
* Zone categories and "art. 12.º n.º 7 RGR applies" are inputs named after the text; nothing is asserted
  about the RGR itself. Judgment calls ("mais adequados", "fortes condicionantes", "qualificação adequada")
  are `Bool` inputs.
* Art. 5 h): an emergency generator (iii) is treated as lex specialis over intermittent/continuous.

## Notes (not findings)
* Art. 10-A n.º 1 a): the nominal reverberation limit is not monotone in V: at V = 250 it drops from
  0,12·V^(1/3) ≈ 0,756 s to 0,32 + 0,17·log 250 ≈ 0,728 s (`auditorium_nominal_drops_at_250`). Once the
  conformity tolerances of n.º 9 a) (25 % → 35 %) are applied the effective ceiling rises at the same boundary
  (`auditorium_effective_rises_at_250`), so no measured room changes verdict in the unfavourable direction
  there. Recorded as a table discontinuity.
* Art. 8 n.º 1 b) names D(2m,nT,w) (the façade index) for partitions "entre locais do edifício"; n.º 5 a) speaks
  of "D2m,nT,w ou DnT,w". Read as DnT,w; the threshold lives in quadro V anyway (parameter). Drafting slip.
* Art. 8 n.º 1 f) refers to the receiving rooms "indicados no quadro vi" (the reverberation quadro) where a/c
  refer to quadro V; the limits 35/30 dB(A) are encoded independently of which rooms the quadro lists.
* Art. 10-A n.º 3 sets the requirement on L_Aeq ≤ 30 dB(A), but n.º 9 b) states the uncertainty for the
  façade index D(2m,nT,w) "acrescido … 3 dB (A)": there is no direct regulatory limit on D for these rooms,
  so n.º 9 b) has no fixed threshold to bite on. Encoded as stated with the D target as a parameter.
* Art. 5 n.º 1 e)/f): impact requirement does not apply when the emitter is vertical circulation in a building
  with lifts (`res_impact_lift_exempt`); c) ii) lowers the airborne limit to 40 dB in the same case.
* Art. 3 n.º 7: the six-month period for the LNEC has no stated trigger; days elapsed are an input.

## Findings
None.

## Left out
Art. 3 n.º 1, 5, 6 (references to RGR / RJUE and testing methodology); n.º 3 of arts. 5–8 and similar
(standards to use), tonal-component methodology, art. 5 n.º 7 (reference to RGR art. 24); the content of
quadros I–VI. Art. 14 is triaged (reference-only).
-/

namespace Law.Acts.DL_129_2002.P007

open Law

/-! ## Decree art. 4 — entry into force -/

/-- Publication date of DL 129/2002 (DR n.º 109/2002, Série I-A de 2002-05-11). -/
def publicacao : Date := ⟨2002, 5, 11⟩

/-- Source: DL 129/2002 [decreto] art. 4 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entradaEmVigor : Date := publicacao.addDays 60

theorem entradaEmVigor_eq : entradaEmVigor = ⟨2002, 7, 10⟩ := by decide +kernel

/-! ## Annex art. 3 — responsibility -/

/-- Source: DL 129/2002 [anexo] art. 3 n.º 2 (vigor 2008-07-01). Who may sign the acoustic project:
an engineer with the OE acoustics specialisation, or anyone with recognised adequate qualification. -/
def tecnicoQualificado (engenheiro especializacaoOE qualificacaoReconhecida : Bool) : Bool :=
  (engenheiro && especializacaoOE) || qualificacaoReconhecida

/-- Source: DL 129/2002 [anexo] art. 3 n.º 3-4 (vigor 2008-07-01). Prior municipal appraisal of the acoustic
project is dispensed iff it carries the technician's declaration (termo de responsabilidade) and the
technician is qualified. -/
def apreciacaoMunicipalDispensada (declaracao qualificado : Bool) : Bool :=
  declaracao && qualificado

/-- Source: DL 129/2002 [anexo] art. 3 n.º 7 (vigor 2008-07-01). LNEC must define sampling criteria within six
months; trigger not stated, months elapsed is an input. -/
def lnecEmPrazo (mesesDecorridos : Nat) : Bool := mesesDecorridos ≤ 6

/-! ## Generic conformity with the uncertainty factor -/

/-- A minimum-type index (D) conforms when the measured value plus `I` reaches the limit. -/
def conformeMin (medido limite incerteza : Int) : Bool := decide (limite ≤ medido + incerteza)

/-- A maximum-type index (L', L_Ar, L_Aeq) conforms when the measured value minus `I` is within the limit. -/
def conformeMax (medido limite incerteza : Int) : Bool := decide (medido - incerteza ≤ limite)

/-- Reverberation conforms with tolerance `pct` % of the limit: `T − pct%·L ≤ L ⇔ 100·T ≤ (100+pct)·L`. -/
def conformeT (tMs limiteMs pct : Nat) : Bool := decide (100 * tMs ≤ (100 + pct) * limiteMs)

/-- `T ≤ k·V^(1/3)` with `T` in ms and `k` in thousandths of a second (exact, by cubing). -/
def leCubeRoot (tMs k v : Nat) : Bool := decide (tMs ^ 3 ≤ k ^ 3 * v)

/-- `T ≤ (1+pct/100)·k·V^(1/3)` — the cube-root limit after the tolerance (exact). -/
def leCubeRootTol (tMs k v pct : Nat) : Bool :=
  decide ((100 * tMs) ^ 3 ≤ ((100 + pct) * k) ^ 3 * v)

/-- `a·T ≤ b + c·log₁₀ V` (T in ms), decided exactly as `10^(a·T − b) ≤ V^c`. -/
def leLog (a b c tMs v : Nat) : Bool := decide (10 ^ (a * tMs - b) ≤ v ^ c)

/-! ## Annex art. 5 — housing, mixed buildings, hotels -/

/-- Zone categories named in art. 5 n.º 1 a) (and arts. 7, 8). -/
inductive Zona
  | mistaOuSensivelCDE  -- zonas mistas or sensitive zones of RGR art. 11 n.º 1 c), d), e)
  | sensivelB           -- sensitive zones of RGR art. 11 n.º 1 b)
  deriving DecidableEq, Repr

/-- Source: DL 129/2002 [anexo] art. 5 n.º 1 a) i)-iii) (vigor 2019-11-15). Façade limit D2m,nT,w:
33 / 28 dB, plus 3 dB when RGR art. 12 n.º 7 applies. -/
def resFachadaLimite (z : Zona) (rgr12n7 : Bool) : Int :=
  (match z with | .mistaOuSensivelCDE => 33 | .sensivelB => 28) + (if rgr12n7 then 3 else 0)

/-- Source: DL 129/2002 [anexo] art. 5 n.º 1 a) iv) (vigor 2019-11-15). Measured façade index corrected by the
adaptation term C/Ctr when the translucent area exceeds 60 % of the façade element; limits unchanged. -/
def fachadaCorrigida (medido c : Int) (areaTranslucida areaFachada : Nat) : Int :=
  if 100 * areaTranslucida > 60 * areaFachada then medido + c else medido

/-- Emitters in common areas (art. 5 n.º 1 c)). -/
inductive EmissorComum
  | geral
  | circulacaoVertical
  | garagem
  deriving DecidableEq, Repr

/-- Source: DL 129/2002 [anexo] art. 5 n.º 1 b) (vigor 2019-11-15). Between dwellings: DnT,w ≥ 50 dB. -/
def resEntreFogos : Int := 50

/-- Source: DL 129/2002 [anexo] art. 5 n.º 1 c) (vigor 2019-11-15). Common areas → rooms: 48 dB; 40 dB from
vertical circulation when the building has lifts; 50 dB from a car park. -/
def resComumLimite (e : EmissorComum) (ascensores : Bool) : Int :=
  match e with
  | .garagem => 50
  | .circulacaoVertical => if ascensores then 40 else 48
  | .geral => 48

/-- Source: DL 129/2002 [anexo] art. 5 n.º 1 d) (vigor 2019-11-15). Commerce / industry / services / leisure →
rooms: DnT,w ≥ 58 dB. -/
def resComercioLimite : Int := 58

/-- Source: DL 129/2002 [anexo] art. 5 n.º 1 e)-f) (vigor 2019-11-15). Impact from other dwellings or common
areas: L'nT,w ≤ 60 dB, no requirement (`none`) from vertical circulation in a building with lifts. -/
def resPercussaoLimite (e : EmissorComum) (ascensores : Bool) : Option Int :=
  match e with
  | .circulacaoVertical => if ascensores then none else some 60
  | _ => some 60

/-- Source: DL 129/2002 [anexo] art. 5 n.º 1 g) (vigor 2019-11-15). Impact from commerce etc.: L'nT,w ≤ 50 dB. -/
def resPercussaoComercio : Int := 50

/-- Operating mode of collective equipment (art. 5 n.º 1 h)). -/
inductive Funcionamento
  | intermitente
  | continuo
  deriving DecidableEq, Repr

/-- Source: DL 129/2002 [anexo] art. 5 n.º 1 h) (vigor 2019-11-15). Collective equipment L_Ar,nT: 32 dB(A)
intermittent, 27 continuous, 40 for the emergency generator (lex specialis). -/
def resEquipamentoLimite (f : Funcionamento) (geradorEmergencia : Bool) : Int :=
  if geradorEmergencia then 40 else match f with | .intermitente => 32 | .continuo => 27

/-- Source: DL 129/2002 [anexo] art. 5 n.º 2 (vigor 2019-11-15). In hotels each room counts as one fogo: the
receiving unit for the art. 5 limits. -/
def unidadesReceptoras (hotel : Bool) (fogos quartos : Nat) : Nat := if hotel then quartos else fogos

/-- Source: DL 129/2002 [anexo] art. 5 n.º 5-6 (vigor 2019-11-15). Uncertainty factor I = 3 dB / 3 dB(A). -/
def incertezaDB : Int := 3

/-- Source: DL 129/2002 [anexo] art. 5 n.º 6 a)-c) (vigor 2019-11-15). A dwelling conforms iff every applicable
airborne minimum is met with +I and every applicable maximum with −I. Requirements given as lists of
(measured, limit). -/
def resConforme (minimos maximos : List (Int × Int)) : Bool :=
  minimos.all (fun p => conformeMin p.1 p.2 incertezaDB) &&
  maximos.all (fun p => conformeMax p.1 p.2 incertezaDB)

/-- Rehabilitation works (art. 5 n.º 8). -/
inductive ObraReab
  | alteracao
  | ampliacaoPreexistente
  | ampliacaoAmpliada
  | reconstrucao
  deriving DecidableEq, Repr

inductive RegimeTecnico
  | artigo5
  | portaria
  deriving DecidableEq, Repr

/-- Source: DL 129/2002 [anexo] art. 5 n.º 8 a)-b) (vigor 2019-11-15). Regime for rehabilitation of mainly
residential buildings: alteration / pre-existing part of an extension → portaria norms when more adequate;
extended part / reconstruction → art. 5, unless strong constraints of coherence → portaria. -/
def regimeReabilitacao (o : ObraReab) (portariaMaisAdequada fortesCondicionantes : Bool) : RegimeTecnico :=
  match o with
  | .alteracao | .ampliacaoPreexistente => if portariaMaisAdequada then .portaria else .artigo5
  | .ampliacaoAmpliada | .reconstrucao => if fortesCondicionantes then .portaria else .artigo5

/-- Source: DL 129/2002 [anexo] art. 5 n.º 9 (vigor 2019-11-15). Applying the portaria norms always requires
justification in the memória descritiva. -/
def exigeFundamentacao (r : RegimeTecnico) : Bool := r == .portaria

/-! ## Annex art. 6 — commerce and services -/

/-- Source: DL 129/2002 [anexo] art. 6 n.º 1 a) (vigor 2008-07-01). Façade: 30 dB offices, 25 dB other rooms
(with the C/Ctr correction of iii), `fachadaCorrigida`). -/
def comFachadaLimite (escritorio : Bool) : Int := if escritorio then 30 else 25

/-- Source: DL 129/2002 [anexo] art. 6 n.º 1 b) (vigor 2008-07-01). Impact inside offices: L'nT,w ≤ 60 dB. -/
def comPercussaoEscritorio : Int := 60

/-- Source: DL 129/2002 [anexo] art. 6 n.º 1 d) (vigor 2008-07-01). Equipment noise where concentration is
required: 42 dB(A) intermittent, 37 continuous. -/
def comEquipamentoLimite (f : Funcionamento) : Int :=
  match f with | .intermitente => 42 | .continuo => 37

/-- Source: DL 129/2002 [anexo] art. 6 n.º 5 a)-d) (vigor 2008-07-01). Conformity: dB minima +3, maxima −3,
reverberation (measured, quadro I limit, both ms) with 25 % tolerance. -/
def comConforme (minimos maximos : List (Int × Int)) (reverb : List (Nat × Nat)) : Bool :=
  minimos.all (fun p => conformeMin p.1 p.2 3) && maximos.all (fun p => conformeMax p.1 p.2 3) &&
  reverb.all (fun p => conformeT p.1 p.2 25)

/-! ## Annex art. 7 — schools -/

/-- Source: DL 129/2002 [anexo] art. 7 n.º 1 a) i)-ii) (vigor 2008-07-01). Façade 33 / 28 dB by zone (no +3 dB
clause here). -/
def escFachadaLimite (z : Zona) : Int := match z with | .mistaOuSensivelCDE => 33 | .sensivelB => 28

/-- Emitters for school impact noise (art. 7 n.º 1 c)). -/
inductive EmissorEscola
  | corredorGinasioRefeitorioOficina
  | aulaBercarioPolivalente
  deriving DecidableEq, Repr

/-- Source: DL 129/2002 [anexo] art. 7 n.º 1 c) (vigor 2008-07-01). Impact: 60 dB from heavy-traffic corridor,
gym, canteen, workshop; 65 dB from classrooms, nursery, multipurpose rooms. -/
def escPercussaoLimite (e : EmissorEscola) : Int :=
  match e with | .corredorGinasioRefeitorioOficina => 60 | .aulaBercarioPolivalente => 65

/-- Source: DL 129/2002 [anexo] art. 7 n.º 1 e) (vigor 2008-07-01). Absorption area A (m²) in atria and
heavy-traffic corridors ≥ 25 % of the floor area. Also art. 8 n.º 1 e) for hospital corridors. -/
def absorcaoSuficiente (aM2 pavimentoM2 : Nat) : Bool := decide (pavimentoM2 ≤ 4 * aM2)

/-- Source: DL 129/2002 [anexo] art. 7 n.º 5 a)-d) (vigor 2008-07-01). Same conformity scheme as art. 6 n.º 5
(quadro II-IV limits as inputs). -/
def escConforme (minimos maximos : List (Int × Int)) (reverb : List (Nat × Nat)) : Bool :=
  comConforme minimos maximos reverb

/-! ## Annex art. 8 — hospitals -/

/-- Source: DL 129/2002 [anexo] art. 8 n.º 1 a) i)-ii) (vigor 2008-07-01). Façade 33 / 28 dB by zone. -/
def hospFachadaLimite (z : Zona) : Int := escFachadaLimite z

/-- Source: DL 129/2002 [anexo] art. 8 n.º 1 c) (vigor 2008-07-01). Impact: 60 dB from kitchen, canteen,
workshop; 65 dB from other emitters. -/
def hospPercussaoLimite (cozinhaRefeitorioOficina : Bool) : Int :=
  if cozinhaRefeitorioOficina then 60 else 65

/-- Source: DL 129/2002 [anexo] art. 8 n.º 1 f) (vigor 2008-07-01). Equipment noise: 35 dB(A) intermittent,
30 continuous. -/
def hospEquipamentoLimite (f : Funcionamento) : Int :=
  match f with | .intermitente => 35 | .continuo => 30

/-- Source: DL 129/2002 [anexo] art. 8 n.º 5 a)-d) (vigor 2008-07-01). Same conformity scheme (quadro V-VI
limits as inputs). -/
def hospConforme (minimos maximos : List (Int × Int)) (reverb : List (Nat × Nat)) : Bool :=
  comConforme minimos maximos reverb

/-! ## Annex arts. 9 and 10 — sports halls and passenger stations -/

/-- Coefficient k (thousandths of a second): 0,15 without, 0,12 with a public-address system. -/
def kDesporto (difusao : Bool) : Nat := if difusao then 120 else 150

/-- Source: DL 129/2002 [anexo] art. 9 n.º 1 (vigor 2008-07-01). Nominal requirement T ≤ 0,15·V^(1/3), or
0,12·V^(1/3) with a public-address system. -/
def desportoNominal (tMs v : Nat) (difusao : Bool) : Bool := leCubeRoot tMs (kDesporto difusao) v

/-- Source: DL 129/2002 [anexo] art. 9 n.º 4 (vigor 2008-07-01). Conformity: T minus 25 % of the limit within
the limit. -/
def desportoConforme (tMs v : Nat) (difusao : Bool) : Bool := leCubeRootTol tMs (kDesporto difusao) v 25

/-- Source: DL 129/2002 [anexo] art. 10 n.º 1 (vigor 2008-07-01). Only atria / boarding halls above 350 m³ are
subject to the requirement. -/
def estacaoAbrangida (v : Nat) : Bool := decide (350 < v)

/-- Source: DL 129/2002 [anexo] art. 10 n.º 1 e 4 (vigor 2008-07-01). Station halls conform iff out of scope or
T ≤ 1,25 × (0,15 | 0,12)·V^(1/3). -/
def estacaoConforme (tMs v : Nat) (difusao : Bool) : Bool :=
  !estacaoAbrangida v || leCubeRootTol tMs (kDesporto difusao) v 25

/-! ## Annex art. 10-A — auditoriums and cinemas -/

/-- Volume bands of art. 10-A n.º 1 a). -/
inductive Banda
  | pequena  -- V < 250
  | media    -- 250 ≤ V < 9000
  | grande   -- V ≥ 9000
  deriving DecidableEq, Repr

def banda (v : Nat) : Banda := if v < 250 then .pequena else if v < 9000 then .media else .grande

/-- Source: DL 129/2002 [anexo] art. 10-A n.º 1 a) (vigor 2008-07-01). Nominal reverberation limit:
0,12·V^(1/3) (V < 250), 0,32 + 0,17·log V (250 ≤ V < 9000), 0,05·V^(1/3) (V ≥ 9000). -/
def auditorioNominal (tMs v : Nat) : Bool :=
  match banda v with
  | .pequena => leCubeRoot tMs 120 v
  | .media => leLog 1 320 170 tMs v
  | .grande => leCubeRoot tMs 50 v

/-- Source: DL 129/2002 [anexo] art. 10-A n.º 9 a) (vigor 2008-07-01). Tolerance on T: 25 %, 35 %, 40 % by band. -/
def auditorioTolerancia (v : Nat) : Nat :=
  match banda v with | .pequena => 25 | .media => 35 | .grande => 40

/-- Source: DL 129/2002 [anexo] art. 10-A n.º 9 a) (vigor 2008-07-01). Reverberation conformity with the band
tolerance. Middle band: `100·T ≤ 135·(320 + 170·log V)` ⇔ `2·T − 864 ≤ 459·log V`. -/
def auditorioConformeT (tMs v : Nat) : Bool :=
  match banda v with
  | .pequena => leCubeRootTol tMs 120 v 25
  | .media => leLog 2 864 459 tMs v
  | .grande => leCubeRootTol tMs 50 v 40

/-- Source: DL 129/2002 [anexo] art. 10-A n.º 3 (vigor 2008-07-01). Ambient L_Aeq inside the room (façade
requirement) ≤ 30 dB(A). -/
def auditorioRuidoAmbienteLimite : Int := 30

/-- Source: DL 129/2002 [anexo] art. 10-A n.º 4 (vigor 2008-07-01). Between cinema rooms: DnT,w ≥ 65 dB and
DnT,oct63 ≥ 45 dB, cumulatively (nominal). -/
def cinemaEntreSalasNominal (dntw d63 : Int) : Bool := decide (65 ≤ dntw) && decide (45 ≤ d63)

/-- Source: DL 129/2002 [anexo] art. 10-A n.º 9 c) (vigor 2008-07-01). Conformity between cinema rooms: +3 dB on
DnT,w and +5 dB on DnT,oct63. -/
def cinemaEntreSalasConforme (dntw d63 : Int) : Bool := conformeMin dntw 65 3 && conformeMin d63 45 5

/-- Source: DL 129/2002 [anexo] art. 10-A n.º 5 (vigor 2008-07-01). Equipment L_Aeq with the room empty:
38 dB(A) cinemas, 30 other rooms. -/
def auditorioEquipamentoLimite (cinema : Bool) : Int := if cinema then 38 else 30

/-- Source: DL 129/2002 [anexo] art. 10-A n.º 9 b), d) (vigor 2008-07-01). Façade D (target as parameter) +3 dB
and equipment L_Aeq −3 dB(A). -/
def auditorioConformeDB (dFachada dAlvo lEquip : Int) (cinema : Bool) : Bool :=
  conformeMin dFachada dAlvo 3 && conformeMax lEquip (auditorioEquipamentoLimite cinema) 3

/-- Source: DL 129/2002 [anexo] art. 10-A n.º 1 b), n.º 2 e n.º 6 (vigor 2008-07-01). A specific acoustic study
is always required for these rooms (oratory: reverberation over the rest of the spectrum and intelligibility;
other: functional conformation), whether or not the room is the building's main use. -/
def exigeEstudoEspecifico (_oratoria _usoPrincipal : Bool) : Bool := true

/-! ## Theorems -/

/-- With I = 3 dB, a façade measured 3 dB below the nominal limit still conforms, and no lower. -/
theorem res_facade_slack (z : Zona) (r : Bool) (d : Int) :
    resConforme [(d, resFachadaLimite z r)] [] = true ↔ resFachadaLimite z r - 3 ≤ d := by
  simp [resConforme, conformeMin, incertezaDB]; omega

/-- Vertical circulation with lifts: impact requirement removed and airborne limit lowered 48 → 40 dB. -/
theorem res_impact_lift_exempt :
    resPercussaoLimite .circulacaoVertical true = none ∧
    resComumLimite .circulacaoVertical true + 8 = resComumLimite .circulacaoVertical false := by decide

/-- Rehabilitation: reconstruction without strong constraints stays under art. 5, even if the portaria norms
would be "more adequate"; alteration with more adequate portaria norms always moves to the portaria. -/
theorem reab_split (p f : Bool) :
    regimeReabilitacao .reconstrucao p false = .artigo5 ∧
    regimeReabilitacao .alteracao true f = .portaria := by
  cases p <;> cases f <;> exact ⟨rfl, rfl⟩

/-- The public-address coefficient is stricter: conformity with it implies conformity without it. -/
theorem desporto_difusao_stricter (t v : Nat) :
    desportoConforme t v true = true → desportoConforme t v false = true := by
  simp only [desportoConforme, leCubeRootTol, kDesporto, decide_eq_true_eq]
  intro h
  exact Nat.le_trans h (Nat.mul_le_mul_right v (by decide))

/-- Small station halls (≤ 350 m³) are outside art. 10: any reverberation conforms. -/
theorem estacao_pequena_livre (t v : Nat) (d : Bool) (h : v ≤ 350) : estacaoConforme t v d = true := by
  simp [estacaoConforme, estacaoAbrangida]; omega

/-- Art. 10-A nominal limit is not monotone in V: a 740 ms room passes at 249 m³ but fails at 250 m³. -/
theorem auditorium_nominal_drops_at_250 :
    auditorioNominal 740 249 = true ∧ auditorioNominal 740 250 = false := by decide +kernel

/-- After the band tolerances (25 % → 35 %), the effective ceiling rises at 250 m³: 970 ms fails at 249 m³
(ceiling ≈ 944 ms) but passes at 250 m³ (ceiling ≈ 982 ms). -/
theorem auditorium_effective_rises_at_250 :
    auditorioConformeT 970 249 = false ∧ auditorioConformeT 970 250 = true := by decide +kernel

/-- At 9000 m³ the nominal limit jumps up (≈ 0,992 s → 1,040 s): 1000 ms fails at 8999 m³, passes at 9000 m³. -/
theorem auditorium_nominal_rises_at_9000 :
    auditorioNominal 1000 8999 = false ∧ auditorioNominal 1000 9000 = true := by decide +kernel

/-- Cinema rooms: with the tolerances, 62 dB / 40 dB conforms although both are below the nominal 65 / 45. -/
theorem cinema_tolerance_gap :
    cinemaEntreSalasNominal 62 40 = false ∧ cinemaEntreSalasConforme 62 40 = true := by decide

end Law.Acts.DL_129_2002.P007
