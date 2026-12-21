import Law.Common

/-!
# DL 191/1998 (anexo, Regulamento dos meios de salvação): lifeboats, liferafts and open reversible liferafts

## Articles formalized
86 (construction of lifeboats: proof loads, impact and drop, headroom), 87 (lifeboat capacity), 90 (freeboard), 91
(propulsion), 92 (fittings: release gear, lights), 93 (lifeboat equipment), 95 and 97 (rigid covers of partially
enclosed lifeboats), 106 (free-fall lifeboats), 107 (self-contained air supply), 110 (liferaft construction), 112
(painter), 113 (davit-launched liferafts), 114 (liferaft equipment, packs A and B), 118 and 128 (boarding ladders), 120
and 130 (painter system strength and lamps), 122, 131 and 139 (markings), 135 (open reversible liferafts: construction
and capacity), 136 (their fittings), 137 (their equipment).

## Modelling choices and readings
* Units are natural numbers: lengths in mm, speeds in tenths of a knot or mm/s, forces in N, times in seconds or
  minutes, volumes in dm³ (litres) or dl, areas in cm², percentages as whole numbers. Ratios ("1,25 vezes", "20%")
  are compared by cross-multiplication, so no rounding is introduced.
* Qualitative requirements ("ampla estabilidade", "adequado", "suficiente") are named `Bool` inputs or are left out;
  what is encoded is the quantitative part of each paragraph, together with the condition that selects it.
* 86 n.º 7 b): the linear interpolation between 1,3 m (9 persons) and 1,7 m (24 persons) is kept exact by scaling the
  minimum by 15. At 9 and at 24 persons two alíneas apply; they give the same value (`peDireito_fronteiras`).
* 87 n.º 2 b): the seating plan of fig. 1 is an image ("ver figura no documento original"); the number of seats it
  gives is a parameter.
* 91 n.º 10: "pelo menos de 6 nós, ou, no mínimo, de 2 nós, quando a rebocar uma jangada" is read as two cases: 6 knots
  when not towing, 2 knots when towing the 25-person liferaft.
* 92 n.º 10 d): "factor de segurança 6 ... supondo que a massa da embarcação está distribuída por igual entre os
  tirantes" is read as: breaking strength of each fall ≥ 6 × (total weight / number of falls).
* 93 j) and 114 t): the desalinator may replace at most 1 l (93) or the difference down to 0,5 l (114) per person.
  114 t) is read as: 1,5 l per person, or 0,5 l per person when a desalinator able to produce the other litre is carried.
* 93 ii) and 114 z'): "10% das pessoas" is rounded up (an aid for a fraction of a person is still needed).
* 106: `envelope106Literal` takes «adornamento não inferior a 20º» as a set of angles to cover; the
  other reading is in Findings.
* 107 n.º 2: "20 m/bar" is read as 20 mbar (DB/print artefact).
* 114 c): "consoante a jangada tenha capacidade para 12 ou para 13 ou mais pessoas" is read as "up to 12" and
  "13 or more"; rafts below 12 are not otherwise addressed and take one bailer.
* 114 n.º 3 (pack B): the equipment kept is a)–f), h), i), n)–q), v)–z') and half of j)–m). Food (s)), water (t)), can
  openers (g)), fishing tackle (r)) and the cup (u)) are not part of pack B; this is what the text says and is
  recorded, not a finding. The halves of j), l), m) (4, 6, 2) are whole numbers (`packB_metades`).
* 136 n.º 5 c): "(12 x N)/l" is read as 12 × N litres, as a minimum (DB/print artefact in the formula).
* 95 n.º 3 and 97 n.º 1 state the same 20% / 20% rule for two chapters (partially enclosed and self-righting partially
  enclosed lifeboats); one definition encodes both.
* 120 n.º 1 / 130 n.º 1 (two classes: < 9, ≥ 9 persons) and 136 n.º 3 (three classes: ≤ 8, 9–30, > 30) apply to
  different raft types; they agree up to 30 persons (`disparo_concorda_ate_30`).

## Findings
* 106: depends on the reading. The free-fall lifeboat must be protected «em situação desfavorável de
  caimento até 10º e com um adornamento não inferior a 20º, a qualquer dos bordos».
  - The two angles are the set of conditions to cover: the list has no maximum
    (`envelope106_sem_maximo`), and the upright boat and every list below 20° are left out
    (`envelope106_exclui_direito`), so the text does not describe a worst case.
  - 20° is the least list that the boat has to be built for, and the smaller ones are covered too.
    No defect. `envelope106Ate20` encodes this with exactly 20°; the two sets agree only there
    (`envelope106_leituras`). Art. 145 n.º 1 has «adornamento até 20º» for the launching devices.

## Left out
Purely qualitative paragraphs (86 n.ºs 1, 3; 91 n.ºs 4, 6–9, 12–15, 17; 92 n.ºs 1–9, 11, 12, 15, 16; 93 n.ºs 1, 2;
95 n.º 4 except its "duas pessoas"; 97 n.ºs 2–5, 7, 8; 110 n.º 4 a), b), d), f), g); 113 n.º 2; 118/128 n.ºs 1, 3;
120/130 n.º 3; 135 n.ºs 4, 7, 9; 136 n.ºs 1, 2, 5 a), d), e)) except as named inputs. The capacity requirements of
chapters 9–12 and articles 82–85 that 93 and 114 refer to.
-/

namespace Law.Acts.DL_191_1998.P027

/-! ## Shared helpers -/

/-- Larger of two naturals. -/
def maxN (a b : Nat) : Nat := if a ≤ b then b else a

/-- Source: DL 191/1998 [anexo] art. 93 n.º 3 ii) (vigor 1900-01-01). Minimum number of thermal protective aids: two,
or enough for 10% (rounded up) of the persons carried if that is more. -/
def ajudasTermicasMin (pessoas : Nat) : Nat := maxN 2 ((pessoas + 9) / 10)

/-- Source: DL 191/1998 [anexo] art. 93 n.º 3 h) (vigor 1900-01-01). Minimum painter length in mm: twice the height of
the stowage position above the waterline in the lightest seagoing condition, or 15 m if that is more. -/
def caboMinMm (alturaEstivaMm : Nat) : Nat := maxN 15000 (2 * alturaEstivaMm)

/-- Source: DL 191/1998 [anexo] art. 86 n.º 6 (vigor 1900-01-01). Impact against the ship's side at ≥ 3,5 m/s and drop
into the sea from ≥ 3 m, fully loaded and equipped, withstood. -/
def choqueQuedaOk (velImpacteMmS alturaQuedaMm : Nat) (resistiu : Bool) : Bool :=
  resistiu && decide (3500 ≤ velImpacteMmS) && decide (3000 ≤ alturaQuedaMm)

/-- Source: DL 191/1998 [anexo] art. 92 n.º 13 (vigor 1900-01-01). Manually controlled lamp on top of the cover:
visible at ≥ 2 miles (tenths of a mile) for ≥ 12 h; if flashing, ≥ 50 flashes per minute in the first two hours
and working for 12 h. -/
def lampadaExteriorOk (alcanceDecimosMilha horas : Nat) (intermitente : Bool) (relampagosMin horasIntermitente : Nat) :
    Bool :=
  decide (20 ≤ alcanceDecimosMilha) && decide (12 ≤ horas) &&
    (!intermitente || (decide (50 ≤ relampagosMin) && decide (12 ≤ horasIntermitente)))

/-- Source: DL 191/1998 [anexo] art. 92 n.º 14 (vigor 1900-01-01). Interior light lasting ≥ 12 h, sufficient to read
the instructions, not oil-fired. -/
def luzInteriorOk (horas : Nat) (permiteLer aOleo : Bool) : Bool :=
  decide (12 ≤ horas) && permiteLer && !aOleo

/-! ## 86 — Construction of lifeboats -/

/-- Hull material relevant for the proof load of 86 n.º 5. -/
inductive Casco | metalico | outro
  deriving DecidableEq, Repr

/-- Source: DL 191/1998 [anexo] art. 86 n.º 5 (vigor 1900-01-01). Proof load factor ×100: 1,25 for metal hulls, 2 for
the others, applied to the total weight with full complement and equipment. -/
def fatorCarga86 : Casco → Nat
  | .metalico => 125
  | .outro => 200

/-- Source: DL 191/1998 [anexo] art. 86 n.º 5 (vigor 1900-01-01). The load withstood without residual deformation is at
least the factor times the total loaded weight. -/
def cargaOk86 (c : Casco) (pesoTotalKg cargaSemDeformacaoKg : Nat) : Bool :=
  decide (fatorCarga86 c * pesoTotalKg ≤ 100 * cargaSemDeformacaoKg)

/-- Source: DL 191/1998 [anexo] art. 86 n.ºs 2 b) and 4 (vigor 1900-01-01). Towing strength at ≥ 5 knots (tenths) in
calm water, and seating designed for the number of persons at 100 kg each. -/
def rebocoAssentos86 (velReboqueDecimos : Nat) (resistiuReboque : Bool) (pessoas cargaAssentosKg : Nat) : Bool :=
  resistiuReboque && decide (50 ≤ velReboqueDecimos) && decide (100 * pessoas ≤ cargaAssentosKg)

/-- Source: DL 191/1998 [anexo] art. 86 n.º 7 (vigor 1900-01-01). Minimum headroom in mm, scaled by 15: 1,3 m up to 9
persons, linear interpolation between 1,3 m and 1,7 m from 9 to 24, 1,7 m from 24. -/
def peDireitoMin15 (pessoas : Nat) : Nat :=
  if pessoas ≤ 9 then 15 * 1300
  else if 24 ≤ pessoas then 15 * 1700
  else 15 * 1300 + 400 * (pessoas - 9)

/-- Source: DL 191/1998 [anexo] art. 86 n.º 7 (vigor 1900-01-01). `peDireitoMm` is the headroom available over at least
50% of the floor area; it must not be below the minimum. -/
def peDireitoOk (pessoas peDireitoMm : Nat) : Bool :=
  decide (peDireitoMin15 pessoas ≤ 15 * peDireitoMm)

/-- The minimum headroom never decreases with the number of persons. -/
theorem peDireito_mono (a b : Nat) (h : a ≤ b) : peDireitoMin15 a ≤ peDireitoMin15 b := by
  unfold peDireitoMin15
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- Where two alíneas of 86 n.º 7 overlap (9 persons: a) and b); 24 persons: b) and c)) the interpolation agrees with
the fixed value. -/
theorem peDireito_fronteiras :
    15 * 1300 + 400 * (9 - 9) = 15 * 1300 ∧ 15 * 1300 + 400 * (24 - 9) = 15 * 1700 := by decide

/-- The minimum lies between 1,3 m and 1,7 m. -/
theorem peDireito_limites (n : Nat) : 15 * 1300 ≤ peDireitoMin15 n ∧ peDireitoMin15 n ≤ 15 * 1700 := by
  unfold peDireitoMin15
  split
  · omega
  · split <;> omega

/-! ## 87 — Lifeboat capacity -/

/-- Source: DL 191/1998 [anexo] art. 87 n.ºs 1 and 2 (vigor 1900-01-01). Capacity ≤ 150, ≤ persons of 75 kg seated with
lifejackets without hindering propulsion, ≤ seats given by fig. 1 (image, parameter), and each seat marked. -/
def lotacaoOk87 (lotacao sentados75kg lugaresFig1 : Nat) (assentosIndicados : Bool) : Bool :=
  decide (lotacao ≤ 150) && decide (lotacao ≤ sentados75kg) && decide (lotacao ≤ lugaresFig1) && assentosIndicados

/-! ## 90 — Freeboard -/

/-- Source: DL 191/1998 [anexo] art. 90 n.º 1 (vigor 1900-01-01). With 50% of capacity seated on one side, freeboard
(mm) ≥ max(1,5% of length, 100 mm). -/
def bordoLivreOk90 (comprimentoMm bordoLivreMm : Nat) : Bool :=
  decide (15 * comprimentoMm ≤ 1000 * bordoLivreMm) && decide (100 ≤ bordoLivreMm)

/-- The 100 mm floor governs exactly for lifeboats up to 6666 mm long; above that the 1,5% term does. -/
theorem bordoLivre_cruzamento (L : Nat) : 15 * L ≤ 1000 * 100 ↔ L ≤ 6666 := by omega

/-! ## 91 — Propulsion -/

/-- Engine and propulsion data of a lifeboat. -/
structure Motor91 where
  diesel : Bool
  pontoInflamacaoC : Int
  arranqueAutomatico : Bool
  fontesIndependentes : Nat
  segundosArranqueMenos15 : Nat
  minutosForaDeAgua : Nat
  velocidadeDecimos : Nat
  velocidadeRebocandoDecimos : Nat
  horasAutonomia6Nos : Nat
  tensaoCargaV : Nat

/-- Source: DL 191/1998 [anexo] art. 91 n.º 10 (vigor 1900-01-01). Minimum ahead speed in calm water (tenths of a knot):
6 knots fully loaded, 2 knots when towing a fully loaded 25-person liferaft. -/
def velocidadeMin91 (rebocando : Bool) : Nat := if rebocando then 20 else 60

/-- Source: DL 191/1998 [anexo] art. 91 n.ºs 1, 2, 3, 5, 10, 11 and 16 (vigor 1900-01-01). Diesel engine, flash point
above 43 ºC; automatic starting needs two independent sources and must start at -15 ºC within two minutes; ≥ 5 min
running out of water; speeds of n.º 10; fuel for ≥ 24 h at 6 knots; batteries chargeable from the ship at up to 55 V. -/
def motorOk91 (m : Motor91) : Bool :=
  m.diesel && decide (43 < m.pontoInflamacaoC) &&
    (!m.arranqueAutomatico || (decide (2 ≤ m.fontesIndependentes) && decide (m.segundosArranqueMenos15 ≤ 120))) &&
    decide (5 ≤ m.minutosForaDeAgua) &&
    decide (velocidadeMin91 false ≤ m.velocidadeDecimos) &&
    decide (velocidadeMin91 true ≤ m.velocidadeRebocandoDecimos) &&
    decide (24 ≤ m.horasAutonomia6Nos) && decide (m.tensaoCargaV ≤ 55)

/-! ## 92 — Lifeboat fittings -/

/-- Source: DL 191/1998 [anexo] art. 92 n.º 10 b) ii) (vigor 1900-01-01). The on-load release works over the whole range
from zero load up to 1,1 times the total weight with full complement and equipment. -/
def escapeEmCargaOk (pesoTotalKg cargaMaxLibertacaoKg : Nat) (libertaDesdeZero : Bool) : Bool :=
  libertaDesdeZero && decide (11 * pesoTotalKg ≤ 10 * cargaMaxLibertacaoKg)

/-- Source: DL 191/1998 [anexo] art. 92 n.º 10 d) (vigor 1900-01-01). Safety factor 6 on material strength, the boat's
mass shared equally between the falls: falls × breaking load of each ≥ 6 × total weight. -/
def fatorSegurancaOk (pesoTotalKg tirantes roturaPorTiranteKg : Nat) : Bool :=
  decide (0 < tirantes) && decide (6 * pesoTotalKg ≤ tirantes * roturaPorTiranteKg)

/-! ## 93 — Lifeboat equipment -/

/-- Equipment carried by a lifeboat (counts; water in dl, food in kJ, painter lengths in mm). -/
structure Equip93 where
  croques : Nat
  baldes : Nat
  machadinhas : Nat
  boca1Mm : Nat
  boca2Mm : Nat
  aguaRecipientesDl : Nat
  dessalinizador2DiasDl : Nat
  racoesKJ : Nat
  sinaisParaquedas : Nat
  fachosMao : Nat
  sinaisFumigenos : Nat
  dosesEnjoo : Nat
  sacosVomito : Nat
  abreLatas : Nat
  aneis : Nat
  retenidaAnelMm : Nat
  reflectorRadar : Bool
  ferramentasMotor : Bool
  ajudasTermicas : Nat

/-- Source: DL 191/1998 [anexo] art. 93 n.º 3 j) (vigor 1900-01-01). 3 l of fresh water per person, of which at most 1 l
per person may come from a desalinator producing it in two days. -/
def aguaOk93 (pessoas recipientesDl dessalDl : Nat) : Bool :=
  decide (30 * pessoas ≤ recipientesDl + min dessalDl (10 * pessoas))

/-- Source: DL 191/1998 [anexo] art. 93 n.º 3 c), d), h), i), j), n)–q), x), aa), bb), ee), hh), ii) and jj)
(vigor 1900-01-01). Quantitative equipment of a lifeboat for `pessoas` persons: rations (n)) and engine tools (ee)) may
be dispensed for the nature and length of voyages; radar reflector only if no SART. -/
def equipOk93 (pessoas alturaEstivaMm : Nat) (temSART dispensaViagem : Bool) (e : Equip93) : Bool :=
  decide (2 ≤ e.croques) && decide (2 ≤ e.baldes) && decide (2 ≤ e.machadinhas) &&
    decide (caboMinMm alturaEstivaMm ≤ e.boca1Mm) && decide (caboMinMm alturaEstivaMm ≤ e.boca2Mm) &&
    aguaOk93 pessoas e.aguaRecipientesDl e.dessalinizador2DiasDl &&
    (dispensaViagem || (decide (10000 * pessoas ≤ e.racoesKJ) && e.ferramentasMotor)) &&
    decide (4 ≤ e.sinaisParaquedas) && decide (6 ≤ e.fachosMao) && decide (2 ≤ e.sinaisFumigenos) &&
    decide (6 * pessoas ≤ e.dosesEnjoo) && decide (pessoas ≤ e.sacosVomito) &&
    decide (3 ≤ e.abreLatas) && decide (2 ≤ e.aneis) && decide (30000 ≤ e.retenidaAnelMm) &&
    (temSART || e.reflectorRadar) && decide (ajudasTermicasMin pessoas ≤ e.ajudasTermicas)

/-- The fixed minimum of two thermal aids governs exactly up to 20 persons. -/
theorem ajudasTermicas_dois (n : Nat) : ajudasTermicasMin n = 2 ↔ n ≤ 20 := by
  unfold ajudasTermicasMin maxN
  split <;> omega

/-- The painter minimum of 15 m governs exactly up to a stowage height of 7,5 m. -/
theorem cabo_15m (h : Nat) : caboMinMm h = 15000 ↔ h ≤ 7500 := by
  unfold caboMinMm maxN
  split <;> omega

/-! ## 95 and 97 — Rigid covers of partially enclosed lifeboats -/

/-- Source: DL 191/1998 [anexo] art. 95 n.º 3 (vigor 1900-01-01). Permanently attached rigid covers over at least 20% of
the length from the bow and 20% from the aftermost part. The same rule is stated in art. 97 n.º 1. -/
def coberturasOk95 (comprimentoMm coberturaProaMm coberturaReMm : Nat) : Bool :=
  decide (20 * comprimentoMm ≤ 100 * coberturaProaMm) && decide (20 * comprimentoMm ≤ 100 * coberturaReMm)

/-- Source: DL 191/1998 [anexo] art. 95 n.º 4 b) (vigor 1900-01-01). The foldable canopy can be rigged by two persons. -/
def capotaOk95 (pessoasParaArmar : Nat) (isolanteDuasCamadas : Bool) : Bool :=
  decide (pessoasParaArmar ≤ 2) && isolanteDuasCamadas

/-- Source: DL 191/1998 [anexo] art. 97 n.ºs 1, 2 and 6 (vigor 1900-01-01). Self-righting partially enclosed lifeboat:
covers of 20% fore and aft forming two shelters; canopy rigged by not more than two persons in less than two minutes,
insulated with two layers. -/
def coberturasOk97 (comprimentoMm proaMm reMm abrigos pessoasParaArmar segundosParaArmar : Nat)
    (isolanteDuasCamadas : Bool) : Bool :=
  coberturasOk95 comprimentoMm proaMm reMm && decide (abrigos = 2) &&
    decide (pessoasParaArmar ≤ 2) && decide (segundosParaArmar < 120) && isolanteDuasCamadas

/-! ## 106 — Free-fall lifeboats -/

/-- Source: DL 191/1998 [anexo] art. 106 (vigor 1900-01-01). Conditions (trim, list, in degrees) for which protection
against harmful accelerations is required on the literal text: trim up to 10º and list not less than 20º. -/
def envelope106Literal (caimento adornamento : Nat) : Bool :=
  decide (caimento ≤ 10) && decide (20 ≤ adornamento)

/-- Second reading of 106: the boat is built for a list of 20º, and every smaller one is covered. -/
def envelope106Ate20 (caimento adornamento : Nat) : Bool :=
  decide (caimento ≤ 10) && decide (adornamento ≤ 20)

/-- Finding that depends on the reading: if the two angles are the set of conditions to cover, the
list has no maximum. It is no defect if 20º is the least list that the boat has to be built for
(`envelope106Ate20`). -/
theorem envelope106_sem_maximo (b : Nat) : ∃ a, b < a ∧ envelope106Literal 0 a = true :=
  ⟨b + 20, by omega, by simp [envelope106Literal]⟩

/-- The same finding, under the same reading: the upright boat, and every list below 20º, is outside
the set. -/
theorem envelope106_exclui_direito (t a : Nat) (h : a < 20) : envelope106Literal t a = false := by
  simp [envelope106Literal]; omega

/-- The two readings coincide only at a list of exactly 20º. -/
theorem envelope106_leituras (t a : Nat) (ht : t ≤ 10) :
    envelope106Literal t a = envelope106Ate20 t a ↔ a = 20 := by
  simp [envelope106Literal, envelope106Ate20, ht]; omega

/-! ## 107 — Self-contained air supply -/

/-- Source: DL 191/1998 [anexo] art. 107 n.ºs 1 to 3 (vigor 1900-01-01). With all openings closed and the engine running
for ≥ 10 min the air stays breathable, the internal pressure is never below the outside pressure nor more than 20 mbar
above it, and a pressure gauge is fitted. -/
def arAutonomoOk (minutosRespiravel : Nat) (pressaoExtMbar pressaoIntMinMbar pressaoIntMaxMbar : Nat)
    (indicadorPressao : Bool) : Bool :=
  decide (10 ≤ minutosRespiravel) && decide (pressaoExtMbar ≤ pressaoIntMinMbar) &&
    decide (pressaoIntMaxMbar ≤ pressaoExtMbar + 20) && indicadorPressao

/-! ## 110, 112 and 113 — Liferafts -/

/-- Source: DL 191/1998 [anexo] art. 110 n.ºs 1 to 3 and 4 c), e) (vigor 1900-01-01). 30 days afloat in any sea, still
operating after a drop from 18 m, jumps from ≥ 4,5 m, tow at 3 knots; at least one window; rafts for more than eight
persons need at least two diametrically opposite entrances. -/
def jangadaOk110 (diasExposta alturaQuedaMm alturaSaltosMm velReboqueDecimos capacidade entradas janelas : Nat)
    (entradasOpostas : Bool) : Bool :=
  decide (30 ≤ diasExposta) && decide (18000 ≤ alturaQuedaMm) && decide (4500 ≤ alturaSaltosMm) &&
    decide (30 ≤ velReboqueDecimos) && decide (1 ≤ janelas) &&
    (decide (capacidade ≤ 8) || (decide (2 ≤ entradas) && entradasOpostas))

/-- Source: DL 191/1998 [anexo] art. 112 n.º 2 (vigor 1900-01-01). Liferaft painter of at least 15 m, or twice the
height of the stowage position above the waterline at minimum draught if that is longer (same formula as 93 h)). -/
def retenidaOk112 (alturaEstivaMm comprimentoMm : Nat) : Bool := decide (caboMinMm alturaEstivaMm ≤ comprimentoMm)

/-- Ship type for 113 n.ºs 2 and 3. -/
inductive Navio | passageiros | carga
  deriving DecidableEq, Repr

/-- Source: DL 191/1998 [anexo] art. 113 n.ºs 1 a) and 3 (vigor 1900-01-01). Davit-launched liferaft: side impact at
≥ 3,5 m/s and drop from ≥ 3 m without being put out of service; on cargo ships the whole crew disembarks within three
minutes of the order (for passenger ships only "rápido", a named input). -/
def lancamentoOk113 (n : Navio) (velImpacteMmS alturaQuedaMm segundosDesembarque : Nat) (resistiu rapido : Bool) :
    Bool :=
  choqueQuedaOk velImpacteMmS alturaQuedaMm resistiu &&
    match n with
    | .carga => decide (segundosDesembarque ≤ 180)
    | .passageiros => rapido

/-! ## 114 — Liferaft equipment -/

/-- Emergency pack. -/
inductive Pack | A | B
  deriving DecidableEq, Repr

/-- Minimum quantities of liferaft equipment (Bool items as 0/1; food in kJ, water in dl). -/
structure Req114 where
  aneis : Nat
  navalhas : Nat
  vertedouros : Nat
  esponjas : Nat
  ancoras : Nat
  remos : Nat
  abreLatas : Nat
  primeirosSocorros : Nat
  apitos : Nat
  paraquedas : Nat
  fachos : Nat
  fumo : Nat
  lanternas : Nat
  reflectores : Nat
  espelhos : Nat
  codigos : Nat
  pesca : Nat
  racaoKJ : Nat
  aguaDl : Nat
  copos : Nat
  enjoo : Nat
  sacos : Nat
  instrucoes : Nat
  ajudas : Nat
  deriving DecidableEq, Repr

/-- Source: DL 191/1998 [anexo] art. 114 n.ºs 1 to 3 (vigor 1900-01-01). Minimum equipment of a liferaft for `cap`
persons: pack A as in n.º 1; pack B (n.º 3) keeps a)–f), h), i), n)–q), v)–z') and half of j)–m). Second knife for
inflatable rafts of 13 or more; two bailers from 13; radar reflector unless a SART is carried; water 1,5 l per person or
0,5 l with a desalinator. -/
def req114 (p : Pack) (cap : Nat) (pneumatica sart dessal : Bool) : Req114 :=
  let a : Req114 :=
    { aneis := 1, navalhas := if pneumatica && decide (13 ≤ cap) then 2 else 1,
      vertedouros := if 13 ≤ cap then 2 else 1, esponjas := 2, ancoras := 2, remos := 2, abreLatas := 3,
      primeirosSocorros := 1, apitos := 1, paraquedas := 4, fachos := 6, fumo := 2, lanternas := 1,
      reflectores := if sart then 0 else 1, espelhos := 1, codigos := 1, pesca := 1, racaoKJ := 10000 * cap,
      aguaDl := (if dessal then 5 else 15) * cap, copos := 1, enjoo := 6 * cap, sacos := cap, instrucoes := 2,
      ajudas := ajudasTermicasMin cap }
  match p with
  | .A => a
  | .B =>
    { a with
      abreLatas := 0, pesca := 0, racaoKJ := 0, aguaDl := 0, copos := 0
      paraquedas := a.paraquedas / 2, fachos := a.fachos / 2, fumo := a.fumo / 2 }

/-- Source: DL 191/1998 [anexo] art. 114 n.ºs 2, 4 and 5 (vigor 1900-01-01). Marking "Pack A" for full equipment and
"Pack B" for the reduced one; the equipment container must float for at least 30 minutes without damage. -/
def marcacao114 : Pack → String
  | .A => "Pack A"
  | .B => "Pack B"

/-- Source: DL 191/1998 [anexo] art. 114 n.º 5 (vigor 1900-01-01). Equipment container floats ≥ 30 minutes. -/
def contentorOk114 (minutosAFlutuar : Nat) (soltoNaJangada : Bool) : Bool :=
  !soltoNaJangada && decide (30 ≤ minutosAFlutuar)

/-- The halves of j), l) and m) in pack B are exact: 2 parachute signals, 3 hand flares, 1 smoke signal. -/
theorem packB_metades (cap : Nat) (pn s d : Bool) :
    (req114 .B cap pn s d).paraquedas * 2 = 4 ∧ (req114 .B cap pn s d).fachos * 2 = 6 ∧
      (req114 .B cap pn s d).fumo * 2 = 2 := by
  simp [req114]

/-- Pack B carries no food and no water, whatever the capacity. -/
theorem packB_sem_racao_agua (cap : Nat) (pn s d : Bool) :
    (req114 .B cap pn s d).racaoKJ = 0 ∧ (req114 .B cap pn s d).aguaDl = 0 := by
  simp [req114]

/-! ## 118 and 128 — Boarding ladders -/

/-- Source: DL 191/1998 [anexo] art. 118 n.ºs 1 and 2 (vigor 1900-01-01). Inflatable liferaft: at least one entrance with
a boarding ramp; every entrance without a ramp has a ladder whose lowest step is ≥ 0,4 m below the waterline. -/
def acessoOk118 (entradasComRampa : Nat) (degrausSemRampaMm : List Nat) : Bool :=
  decide (1 ≤ entradasComRampa) && degrausSemRampaMm.all (fun d => decide (400 ≤ d))

/-- Source: DL 191/1998 [anexo] art. 128 n.ºs 1 and 2 (vigor 1900-01-01). Rigid liferaft: same rule (rigid ramp at one
entrance; ladders elsewhere with lowest step ≥ 0,4 m below the waterline). -/
def acessoOk128 (entradasComRampa : Nat) (degrausSemRampaMm : List Nat) : Bool :=
  acessoOk118 entradasComRampa degrausSemRampaMm

/-! ## 120 and 130 — Painter system and lamps -/

/-- Source: DL 191/1998 [anexo] art. 120 n.º 1 (vigor 1900-01-01). Minimum strength (N) of the painter system of an
inflatable liferaft, weak link excluded: 10,0 kN for nine or more persons, 7,5 kN otherwise. Art. 130 n.º 1 states the
same for the towing line of rigid liferafts. -/
def resistenciaDisparo120 (cap : Nat) : Nat := if 9 ≤ cap then 10000 else 7500

/-- Source: DL 191/1998 [anexo] art. 130 n.º 1 (vigor 1900-01-01). Rigid liferaft towing line and attachment: same
classes as 120 n.º 1. -/
def resistenciaReboque130 (cap : Nat) : Nat := resistenciaDisparo120 cap

/-- Source: DL 191/1998 [anexo] art. 120 n.ºs 2 and 4 (vigor 1900-01-01). Outer lamp as 92 n.º 13 and interior lamp
working ≥ 12 h, both lighting automatically on inflation. Art. 130 n.ºs 2 and 4 repeat this for rigid liferafts. -/
def lampadasOk120 (alcance horas : Nat) (intermitente : Bool) (relamp horasInt horasInterior : Nat)
    (acendeAuto permiteLer : Bool) : Bool :=
  lampadaExteriorOk alcance horas intermitente relamp horasInt && acendeAuto &&
    luzInteriorOk horasInterior permiteLer false

/-- Source: DL 191/1998 [anexo] art. 130 n.ºs 2 and 4 (vigor 1900-01-01). Lamps of the rigid liferaft. -/
def lampadasOk130 := lampadasOk120

/-! ## 122, 131 and 139 — Markings -/

/-- Source: DL 191/1998 [anexo] art. 122 (vigor 1900-01-01). Inflatable liferaft: maker and trade mark, serial number,
date of manufacture, approving body, last service station, and the capacity over each opening in characters ≥ 100 mm
of contrasting colour. -/
def inscricoesOk122 (itens : List Bool) (alturaCaracteresMm : Nat) (corContrastante : Bool) : Bool :=
  itens.length = 5 && itens.all id && decide (100 ≤ alturaCaracteresMm) && corContrastante

/-- Source: DL 191/1998 [anexo] art. 131 (vigor 1900-01-01). Rigid liferaft: the nine markings a)–d), f)–j), and (e)) the capacity over
each opening in characters ≥ 100 mm of contrasting colour. -/
def inscricoesOk131 (itens : List Bool) (alturaCaracteresMm : Nat) (corContrastante : Bool) : Bool :=
  itens.length = 9 && itens.all id && decide (100 ≤ alturaCaracteresMm) && corContrastante

/-- Source: DL 191/1998 [anexo] art. 139 (vigor 1900-01-01). Open reversible liferaft: same five items as 122 and the
capacity on top of each buoyancy tube in characters ≥ 100 mm of contrasting colour. -/
def inscricoesOk139 (itens : List Bool) (alturaCaracteresMm : Nat) (corContrastante : Bool) : Bool :=
  inscricoesOk122 itens alturaCaracteresMm corContrastante

/-! ## 135 — Open reversible liferafts: construction and capacity -/

/-- Source: DL 191/1998 [anexo] art. 135 n.º 12 (vigor 1900-01-01). Capacity: the least of ⌊volume of main tubes
(m³)/0,075⌋, ⌊internal horizontal area (m²)/0,304⌋ and the number of 75 kg persons with lifejackets who can sit
inside the tubes. Volume in dm³, area in cm². -/
def lotacao135 (volumeDm3 areaCm2 sentados : Nat) : Nat :=
  min (min (volumeDm3 / 75) (areaCm2 / 3040)) sentados

/-- Source: DL 191/1998 [anexo] art. 135 n.º 13 (vigor 1900-01-01). The capacity so computed must be between 4 and 65. -/
def lotacaoAdmissivel135 (volumeDm3 areaCm2 sentados : Nat) : Bool :=
  let l := lotacao135 volumeDm3 areaCm2 sentados
  decide (4 ≤ l) && decide (l ≤ 65)

/-- Source: DL 191/1998 [anexo] art. 135 n.ºs 1, 2, 3, 5, 8, 10 and 11 (vigor 1900-01-01). Drop from 10 m (or the type
drop-tested from at least the stowage height, if above 10 m); jumps from ≥ 4,5 m; tow at 3 knots; ≥ 2 compartments;
full inflation within 60 s at 18–20 ºC and 180 s at -18 ºC; tubes withstand 3 × working pressure and relief keeps the
pressure below twice it; ≥ 25% of the tube surface highly visible. -/
def construcaoOk135 (alturaEstivaMm alturaQuedaEnsaioMm alturaSaltosMm velReboqueDecimos compartimentos
    segInsuflacao18a20 segInsuflacaoMenos18 pressaoServico pressaoResistida pressaoMaxAlcancada pctCorVisivel : Nat) :
    Bool :=
  decide (maxN 10000 alturaEstivaMm ≤ alturaQuedaEnsaioMm) && decide (4500 ≤ alturaSaltosMm) &&
    decide (30 ≤ velReboqueDecimos) && decide (2 ≤ compartimentos) &&
    decide (segInsuflacao18a20 ≤ 60) && decide (segInsuflacaoMenos18 ≤ 180) &&
    decide (3 * pressaoServico ≤ pressaoResistida) && decide (pressaoMaxAlcancada < 2 * pressaoServico) &&
    decide (25 ≤ pctCorVisivel)

/-- Source: DL 191/1998 [anexo] art. 135 n.º 6 (vigor 1900-01-01). With any one compartment failed, the intact ones keep
positive freeboard all round with the full capacity of 75 kg persons seated: buoyancy (kg) of the weakest remaining set
≥ 75 × capacity plus the raft's own weight. -/
def flutuabilidadeAvariaOk (lotacao pesoJangadaKg : Nat) (impulsoSemCadaCompartimentoKg : List Nat) : Bool :=
  impulsoSemCadaCompartimentoKg.all (fun i => decide (75 * lotacao + pesoJangadaKg < i))

/-- The capacity never exceeds any of the three limits. -/
theorem lotacao135_minimo (v a s : Nat) :
    lotacao135 v a s ≤ v / 75 ∧ lotacao135 v a s ≤ a / 3040 ∧ lotacao135 v a s ≤ s := by
  unfold lotacao135; omega

/-- More tube volume never lowers the capacity. -/
theorem lotacao135_mono_volume (v v' a s : Nat) (h : v ≤ v') : lotacao135 v a s ≤ lotacao135 v' a s := by
  unfold lotacao135
  have : v / 75 ≤ v' / 75 := Nat.div_le_div_right h
  omega

/-- The relief limit (below 2 × working pressure) leaves a margin under the proof pressure (3 ×) for any positive
working pressure. -/
theorem margem_pressao (p : Nat) (h : 0 < p) : 2 * p < 3 * p := by omega

/-! ## 136 — Fittings of open reversible liferafts -/

/-- Source: DL 191/1998 [anexo] art. 136 n.º 3 (vigor 1900-01-01). Minimum strength (N) of the painter system, weak link
excluded: 7,5 kN up to 8 persons, 10,0 kN for 9 to 30, 15,0 kN above 30. -/
def resistenciaDisparo136 (cap : Nat) : Nat :=
  if cap ≤ 8 then 7500 else if cap ≤ 30 then 10000 else 15000

/-- Source: DL 191/1998 [anexo] art. 136 n.ºs 4 and 6 (vigor 1900-01-01). Boarding ramps, and automatic drain valves on
each side: one up to 30 persons, two above. -/
def rampasValvulas136 (cap : Nat) : Nat := if cap ≤ 30 then 1 else 2

/-- Source: DL 191/1998 [anexo] art. 136 n.º 5 b), c) (vigor 1900-01-01). Water pockets: combined capacity 125–150 l up
to 10 persons, at least 12 × N l above 10; filling to about 60% within 15 to 25 seconds of launch. -/
def bolsasAguaOk136 (cap litros segundos60pct : Nat) : Bool :=
  (if cap ≤ 10 then decide (125 ≤ litros) && decide (litros ≤ 150) else decide (12 * cap ≤ litros)) &&
    decide (15 ≤ segundos60pct) && decide (segundos60pct ≤ 25)

/-- The two- and three-class painter strength rules (120/130 and 136) agree up to 30 persons. -/
theorem disparo_concorda_ate_30 (cap : Nat) (h : cap ≤ 30) : resistenciaDisparo120 cap = resistenciaDisparo136 cap := by
  unfold resistenciaDisparo120 resistenciaDisparo136
  split <;> split <;> (try split) <;> omega

/-- The painter strength of 136 never decreases with capacity. -/
theorem disparo136_mono (a b : Nat) (h : a ≤ b) : resistenciaDisparo136 a ≤ resistenciaDisparo136 b := by
  unfold resistenciaDisparo136
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- At the 10/11 boundary the water pocket rule moves from ≥ 125 l to ≥ 132 l, still inside the 150 l ceiling of the
smaller class: no contradiction between the two classes. -/
theorem bolsas_fronteira : 125 ≤ 12 * 11 ∧ 12 * 11 ≤ 150 := by decide

/-! ## 137 — Equipment of open reversible liferafts -/

/-- Source: DL 191/1998 [anexo] art. 137 n.º 1 (vigor 1900-01-01). Counts: second knife and second bailer for rafts
authorised for more than 12 persons; two sponges, one sea anchor, two paddles, two hand flares; ring with ≥ 30 m line
of ≥ 1,0 kN. Returns (knives, bailers, sponges, anchors, paddles, hand flares). -/
def contagens137 (cap : Nat) : Nat × Nat × Nat × Nat × Nat × Nat :=
  let k := if 12 < cap then 2 else 1
  (k, k, 2, 1, 2, 2)

/-- Source: DL 191/1998 [anexo] art. 137 n.ºs 1 a) and 2 (vigor 1900-01-01). Rescue ring line ≥ 30 m with ≥ 1,0 kN
breaking load; the equipment pack floats for at least 30 minutes. -/
def anelPacoteOk137 (retenidaMm cargaN minutosAFlutuar : Nat) : Bool :=
  decide (30000 ≤ retenidaMm) && decide (1000 ≤ cargaN) && decide (30 ≤ minutosAFlutuar)

/-- The "second knife" threshold of 137 (more than 12) and of 114 for inflatable rafts (13 or more) coincide. -/
theorem navalha_limiares (cap : Nat) :
    (contagens137 cap).1 = (req114 .A cap true false false).navalhas := by
  unfold contagens137 req114
  by_cases h : 13 ≤ cap
  · simp [h]; omega
  · simp [h]; omega

end Law.Acts.DL_191_1998.P027
