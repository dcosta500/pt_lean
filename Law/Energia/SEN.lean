import Law.Common

/-!
# Sistema Elétrico Nacional — controlo prévio, reserva de capacidade de injeção, cauções, prazos

## What is formalized
Statutory text from `data/dre.sqlite3`. The in-force consolidated text is that of the base act
`DL 15/2022 [decreto]` (latest vigor per article: 2026-08-28 / 2024-12-18 / 2023-11-18 / 1900-01-01);
`DL 99/2024` is an *amending* act (arts. 3.º–6.º amend arts. 3.º … 304.º and add 81.º-A, 163.º-A–F; its
`[anexo]` is a republication of DL 15/2022 that duplicates the base text and is **not** used, to avoid
double counting). Sanctions: DL 15/2022 art. 273.º n.º 3 refers to a specific diploma, the regime
sancionatório do setor energético `Lei 9/2013 [decreto]`.

* §1 Control regime by installed power (art. 11.º n.ºs 2–5, both readings of n.º 2 b) and of the overlap
  n.º 2 a) / n.ºs 3–4), cumulation within 2 km (art. 56.º), UPAC capacity title (art. 18.º n.º 3 a)) and
  operator consultation (art. 81.º n.º 4).
* §2 Guarantees and payments: art. 13.º n.ºs 3, 7 b) ii), 10, 12–13, 15; art. 18.º n.º 10; art. 19.º
  n.ºs 13, 15 a); art. 21.º n.º 5.
* §3 Licensing deadlines: art. 14.º n.ºs 1–5, 7–8, 13; art. 14.º-A; art. 14.º-B (tacit approval, with
  CC art. 279.º c) month arithmetic); art. 42.º n.ºs 2 b), 3.
* §4 Day-counted chains under the CPA business-day rule (CPA art. 87.º): registration (art. 55.º n.ºs 1 e),
  2, 11, 12), production licence instruction (arts. 25.º, 28.º), general-access title (art. 19.º n.ºs 8–14,
  queue effect of n.º 11), PDIRT/PDIRD procedure and update calendar (arts. 125.º, 126.º, 129.º, 130.º).
* §5 Yearly calendar of the agreement modality (art. 20.º n.ºs 2–17).
* §6 Inspection halving (art. 34.º), certificate deadlines (art. 58.º), renunciation notice (art. 38.º
  n.º 1 d)–e)), re-powering (arts. 35.º, 62.º, 71.º), tests (art. 32.º).
* §7 Proximity radii for self-consumption (art. 83.º). §8 Social-tariff financing (arts. 199.º-A, 199.º-B).
* §9 Sanctions (Lei 9/2013 arts. 6.º, 31.º, 32.º, 36.º, 39.º, 40.º).
* §10 Guarantee life cycle (art. 13.º n.ºs 3, 7–10, 12, 15, 18; art. 14.º; art. 22.º n.º 10; art. 38.º
  n.º 2; art. 55.º n.º 5; art. 58.º n.º 2 b)). §11 RNT window in halved registration (art. 55.º n.ºs 1 e),
  12 a)). §12 Operating-licence chain (arts. 33.º, 34.º, 14.º n.º 3 c)) and LP transfer (art. 36.º).
  §13 Prior communication (art. 59.º n.ºs 5–7). §14 Connection information (art. 54.º n.ºs 8–9) vs art. 14.º
  n.º 1. §15 Social-tariff threshold (art. 196.º n.º 4). §16 Price-crisis caps (art. 101.º-A) and fee revenue
  (art. 275.º n.º 3).

Units: power in W / kVA (ℕ), money in cents, deadlines in months or (business) days as stated.

## FINDINGS
* `regimeL_mono`, `regimeS_mono`, `autoconsumo_renovavel_ladder`: under both readings the control regime
  is a monotone ladder in installed power (isento ≤ 800 W without injection / comunicação ≤ 30 kW /
  registo ≤ 1 MW / licença). `readings_differ_iff`: the "licence prevails" and "special rule prevails"
  readings of art. 11.º differ exactly on non-renewable self-consumption ≤ 1 MW without AIA (given the
  modelling choice that n.º 2 a)–c) never reach R&D projects, see `Kind`).
  `narrow_reading_kills_3a`: the narrow reading of n.º 2 b) makes n.º 3 a) a dead letter, so only the
  distributive reading is coherent (`distributive_reading_3a_live`). `investigacao_never_licenca`: R&D
  projects never need a licence without AIA, whatever their size (under reading L only by that modelling
  choice). `cumulado_ge`, `cumulado_lifts`: the
  2 km cumulation of art. 56.º can lift two registrable parks into the licence regime.
  `trc_implies_consulta`: arts. 18.º and 81.º are coherent.
* `caucaoTRC_cap_iff`, `caucaoTRC_marginal_zero`: the 10 M€ cap binds exactly from 1 GVA.
  `caucao_cliff_1MW`: the guarantee more than doubles across the 1 MW registration/licence boundary.
  `registo_overtakes_cap`: the uncapped registration guarantee exceeds the capped licence-route guarantee
  above 2 GVA. `terco_exact_iff`: the one-third reduction (n.º 15) is a whole number of cents iff the
  capacity in kVA is a multiple of 3. `transmissoes_unbounded`: repeated transfers make the guarantee
  unbounded.
* `cap_onshore_binds_iff_zaer`, `cap_offshore_never_binds_L`, `cap_offshore_T`: with the n.º 7 period
  counted from the licence request (reading L) the onshore cap binds only in ZAER and the offshore cap
  never; counted from the capacity-title request (reading T) the offshore cap binds only for AIA-ZAER
  projects. Phase maxima only (n.º 5 extensions and n.º 10 exclusions aside).
  `hidro_n4_redundant`, `hidro_max_30`: for renewable hydro the 6-year cap of n.º 4 is redundant (≤ 30 months).
  `tacito_iff`, `tacito_zaer_first`, `zaer_ordinary_tacito`: for a renewable project the LP deadline
  reaches a tacit decision exactly without AIA/AIncA (a transcription of art. 14.º-B n.º 2, not a
  derived fact); a ZAER project outside the art. 42.º n.º 3 exceptions and not subject to AIncA reaches it
  (art. 42.º n.º 2 b) exempts from AIA only).
* `registo_halving_needed`, `registo_halved_business_exceeds_month`: the 1-month cap of art. 55.º n.º 11 a)
  needs the halving of n.º 12 a), and even halved, 25 CPA business days always exceed a month.
  `cadeiaLP_fits_zaer`: arts. 25.º/28.º fit the 6-month ZAER deadline. `fila_unbounded`: the queue effect of
  art. 19.º n.º 11 makes the decision deadline of a queued request unbounded (reading reflected
  suspensions as additive). `pdirt_before_next_pdird`.
* `caducidade_reading_A`, `caducidade_reading_B_dead_year`: only reading A of art. 20.º n.º 11 avoids a
  "dead year" for pending agreement requests.
* `odd_halved_deadlines`: halving under arts. 34.º n.º 11 / 58.º n.º 3 needs a rounding rule (5 days, 9
  months). `reequipamento_71_in_35`, `rapido_stricter_than_62`: *if* installed power grows in proportion to
  connection power, every art. 71.º n.º 2 re-powering is in the 3-month track of art. 35.º; but art. 71.º
  bounds connection power and art. 35.º installed power, so in general art. 62.º n.ºs 2–4 stay live
  (`reequipamento_71_not_35`).
* `density_vs_next_level`: low-density doubling of art. 83.º never overtakes the next voltage level.
* `literal_negative`, `peso_zero_iff`, `isento_implies_peso_zero`, `quotas_le_total`: the "− 10 MVA" of
  art. 199.º-B n.º 3 must be truncated; then the exemption of art. 199.º-A n.º 1 b) is redundant for the
  individual allocation; rounding never over-collects.
* `reincidencia_conflict`, `max_combined`: doubling for recidivism (Lei 9/2013 art. 31.º n.º 4) conflicts
  with the turnover caps of art. 32.º unless the cap is read as doubled (arithmetic illustration only). `compulsoria_vs_cap`: the daily periodic penalty reaches the 10 %
  cap after exactly 730 days. `prescricao_structure`, `singular_sancao_shorter`.
* `caucao30_cobre_fases`: the 30-month minimum guarantee of art. 13.º n.º 3 a) equals or exceeds the sum of
  the art. 14.º n.ºs 1–3 maxima exactly for non-AIA or ZAER projects (AIA outside ZAER: 36 months); but
  since it is lodged before the title is issued, once the title phase (> 2 months) is counted it covers
  them only for ZAER projects without AIA (`caucao30_com_fase_TRC`); `caucao24_cobre_fases`: the
  2-year guarantee of n.º 10 equals LP + LE deadlines outside ZAER.
* `renuncia_apos_LE_gratuita`, `renuncia_antes_LE`, `caucaoDetida_antitone`: the "perda da caução" of art.
  38.º n.º 2 is void once the LE is issued (n.º 18 has released it) and ≥ 2/3 of it before.
* `recusa_orcamento_coerente`: art. 13.º n.º 8 e) must be read as returning only the non-reverted half.
* `devolucao_13_mais_estrita`: arts. 13.º n.º 8 b) (5 days) and 22.º n.º 10 (10 days) set two return
  deadlines for the same event; the art. 22.º one is never binding.
* `registo_caucao_libertada_antes`, `nove_meses_ge_273`: the registration guarantee is released (art. 55.º
  n.º 5) ≥ 268 days before any art. 58.º n.º 2 b) caducity, so the imported forfeiture for failing to
  reach operation can never apply (forfeiture before the proof, e.g. art. 58.º n.º 2 a), is not excluded).
* `janelaRNT_zero_iff`: in halved registration the 10-day notice of art. 55.º n.º 1 e) must be halved too,
  otherwise the RNT operator / global manager have a 0-day window.
* `cadeiaLE_business_fits`, `cadeiaLE_calendar`: the LE inspection chain fits the 90-day tacit LE of art.
  14.º n.º 3 c) in business days but, in calendar days, overruns it when there is a complaint and the
  inspection request falls on a business day (always, with a complaint and a second inspection).
* `cedo_ignora_respostas_tempestivas`: under the natural reading of art. 59.º n.º 7, timely ORD replies on
  days 31–60 (n.º 6) are ignored; only the "after the 60 days" reading gives them effect.
* `seis_meses_ge_181`, `infoLigacao_calendar`, `margem_um_dia`, `infoLigacao_business_exceeds`: the
  connection information of art. 54.º n.ºs 8–9 (≤ 180 days) arrives before the 6-month LP request deadline
  with a minimum margin of one day in calendar days, but never in business days.
* `limiar_exato`, `limiar_cliff`, `cliff_um_centimo`, `limiar_flat_above_10`: the social-tariff threshold
  of art. 196.º n.º 4 is always exact in cents, and has a 3 136,32 € cliff when a non-earning member earns
  one cent.

## Deliberately left out
Qualitative duties (arts. 4.º–10.º, 31.º, 88.º–88.º-C, 105.º–122.º, 132.º–179.º, 180.º–195.º,
203.º–272.º), procedures defined only in ERSE regulations or portarias (fee amounts, MPGGS penalties),
art. 3.º definitions, transitional rules (arts. 276.º–305.º) except where used, AIA/AIncA procedures under
other diplomas, holidays (bounds are stated "+ holidays"), and the CPA art. 130.º dispatch day for tacit
approval.
-/

namespace Law.Energia.SEN
open Law

/-! ## 1. Controlo prévio by installed power (art. 11.º) -/

/-- Kinds of activity distinguished by art. 11.º. `producao` = production for total injection in the RESP.
MODELLING CHOICE: `investigacao` (R&D/demonstration, n.ºs 3 d), 4 b), 5 b)) is a self-standing kind that
n.º 2 a)–c) never reach (it is not `isProd` and not `armazenamento`); its `renovavel` flag is ignored. Under
reading L one could instead let n.º 2 a)/b) also catch non-renewable R&D production and renewable R&D
production > 1 MW; `readings_differ_iff` and the reading-L half of `investigacao_never_licenca` depend on
this choice. -/
inductive Kind | producao | autoconsumo | armazenamento | investigacao
  deriving DecidableEq, Repr

/-- A project, as seen by art. 11.º. Power in watts. -/
structure Projeto where
  kind : Kind
  renovavel : Bool
  potW : Nat
  aia : Bool
  injecao : Bool
  deriving DecidableEq, Repr

/-- Control regimes, ordered by demandingness (art. 11.º n.º 1 and n.º 7 "mais exigente"). -/
inductive Regime | isento | comunicacao | registo | licenca
  deriving DecidableEq, Repr

def Regime.rank : Regime → Nat
  | .isento => 0 | .comunicacao => 1 | .registo => 2 | .licenca => 3

def MW : Nat := 1000000
def kW30 : Nat := 30000
def W800 : Nat := 800

def isProd (p : Projeto) : Bool := p.kind == .producao || p.kind == .autoconsumo

/-- Source: DL 15/2022 [decreto] art. 11 n.º 2 a)–d) (vigor 2026-08-28), *distributive* reading of b):
"superior a 1 MW" qualifies both "injeção total" and "autoconsumo". -/
def n2 (p : Projeto) : Bool :=
  (isProd p && !p.renovavel) ||
  (isProd p && p.renovavel && decide (p.potW > MW)) ||
  (p.kind == .armazenamento && decide (p.potW > MW)) ||
  p.aia

/-- Source: DL 15/2022 [decreto] art. 11 n.º 2 b) (vigor 2026-08-28), *narrow* reading: "superior a 1 MW"
qualifies only "autoconsumo". -/
def n2narrow (p : Projeto) : Bool :=
  (isProd p && !p.renovavel) ||
  (p.renovavel && (p.kind == .producao || (p.kind == .autoconsumo && decide (p.potW > MW)))) ||
  (p.kind == .armazenamento && decide (p.potW > MW)) ||
  p.aia

/-- Source: DL 15/2022 [decreto] art. 11 n.º 3 a)–d) (vigor 2026-08-28). -/
def n3 (p : Projeto) : Bool :=
  (p.kind == .producao && p.renovavel && decide (p.potW ≤ MW)) ||
  (p.kind == .autoconsumo && decide (kW30 < p.potW) && decide (p.potW ≤ MW)) ||
  (p.kind == .armazenamento && decide (p.potW ≤ MW)) ||
  (p.kind == .investigacao && decide (p.potW > kW30))

/-- Source: DL 15/2022 [decreto] art. 11 n.º 4 a)–b) (vigor 2026-08-28). -/
def n4 (p : Projeto) : Bool :=
  (p.kind == .autoconsumo && decide (p.potW ≤ kW30)) ||
  (p.kind == .investigacao && decide (p.potW ≤ kW30))

/-- Source: DL 15/2022 [decreto] art. 11 n.º 5 a)–b) (vigor 2026-08-28). -/
def n5 (p : Projeto) : Bool :=
  (p.kind == .autoconsumo || p.kind == .investigacao) && decide (p.potW ≤ W800) && !p.injecao

/-- Reading L ("licença prevalece"): any n.º 2 a)–d) ground imposes the licence; otherwise the most
specific of n.ºs 5, 4, 3; otherwise the residual n.º 2 e).
Source: DL 15/2022 [decreto] art. 11 n.ºs 2–5 (vigor 2026-08-28). -/
def regimeL (p : Projeto) : Regime :=
  if n2 p then .licenca else if n5 p then .isento else if n4 p then .comunicacao
  else if n3 p then .registo else .licenca

/-- Reading S ("regra especial prevalece"): only AIA (n.º 2 d)) overrides the specific autoconsumo /
R&D rules of n.ºs 3–5; n.º 2 a)–c) apply to what n.ºs 3–5 do not cover (via n.º 2 e)). -/
def regimeS (p : Projeto) : Regime :=
  if p.aia then .licenca else if n5 p then .isento else if n4 p then .comunicacao
  else if n3 p then .registo else .licenca

/-- Same as `regimeL` with the narrow reading of n.º 2 b). -/
def regimeNarrow (p : Projeto) : Regime :=
  if n2narrow p then .licenca else if n5 p then .isento else if n4 p then .comunicacao
  else if n3 p then .registo else .licenca

theorem regimeL_mono (p : Projeto) (P Q : Nat) (h : P ≤ Q) :
    (regimeL { p with potW := P }).rank ≤ (regimeL { p with potW := Q }).rank := by
  obtain ⟨k, r, _, a, i⟩ := p
  cases k <;> cases r <;> cases a <;> cases i <;>
    simp [regimeL, n2, n3, n4, n5, isProd, MW, kW30, W800] <;>
    (repeat' split) <;> simp_all [Regime.rank] <;> omega

theorem regimeS_mono (p : Projeto) (P Q : Nat) (h : P ≤ Q) :
    (regimeS { p with potW := P }).rank ≤ (regimeS { p with potW := Q }).rank := by
  obtain ⟨k, r, _, a, i⟩ := p
  cases k <;> cases r <;> cases a <;> cases i <;>
    simp [regimeS, n3, n4, n5, MW, kW30, W800] <;>
    (repeat' split) <;> simp_all [Regime.rank] <;> omega

/-- The renewable self-consumption ladder under either reading: exempt / communication / registration /
licence at 800 W (no injection), 30 kW and 1 MW. -/
theorem autoconsumo_renovavel_ladder (P : Nat) (i : Bool) :
    regimeL ⟨.autoconsumo, true, P, false, i⟩ =
      (if P ≤ 800 ∧ i = false then .isento else if P ≤ 30000 then .comunicacao
       else if P ≤ 1000000 then .registo else .licenca) ∧
    regimeS ⟨.autoconsumo, true, P, false, i⟩ =
      (if P ≤ 800 ∧ i = false then .isento else if P ≤ 30000 then .comunicacao
       else if P ≤ 1000000 then .registo else .licenca) := by
  constructor <;>
  cases i <;> simp [regimeL, regimeS, n2, n3, n4, n5, isProd, MW, kW30, W800] <;> (repeat' split) <;> simp_all <;> omega

/-- FINDING (overlap n.º 2 a) / n.ºs 3 b), 4 a)): the two readings disagree exactly on non-renewable
self-consumption up to 1 MW without AIA (e.g. a 500 kW diesel UPAC is "licença" under n.º 2 a) and
"registo" under n.º 3 b), which does not say "renovável"). Nowhere else. -/
theorem readings_differ_iff (p : Projeto) :
    regimeL p ≠ regimeS p ↔
      (p.aia = false ∧ p.kind = .autoconsumo ∧ p.renovavel = false ∧ p.potW ≤ 1000000) := by
  obtain ⟨k, r, P, a, i⟩ := p
  cases k <;> cases r <;> cases a <;> cases i <;>
    simp [regimeL, regimeS, n2, n3, n4, n5, isProd, MW, kW30, W800] <;>
    (repeat' split) <;> simp_all <;> omega

/-- FINDING (ambiguity of n.º 2 b)): under the narrow reading ("superior a 1 MW" qualifies only
autoconsumo) every renewable total-injection plant needs a licence, so n.º 3 a) ("igual ou inferior a
1 MW") would never apply — a dead letter. -/
theorem narrow_reading_kills_3a (P : Nat) (a i : Bool) :
    regimeNarrow ⟨.producao, true, P, a, i⟩ = .licenca := by
  simp [regimeNarrow, n2narrow]

/-- … whereas under the distributive reading n.º 3 a) is live exactly up to 1 MW (absent AIA). -/
theorem distributive_reading_3a_live (P : Nat) (i : Bool) :
    regimeL ⟨.producao, true, P, false, i⟩ = .registo ↔ P ≤ 1000000 := by
  cases i <;> simp [regimeL, n2, n3, n4, n5, isProd, MW] <;> (repeat' split) <;> simp_all <;> omega

/-- FINDING: R&D/demonstration projects (n.º 3 d), "superior a 30 kW", no upper bound) never need a
production licence without AIA, whatever their size — n.º 2 e) excludes what n.º 3 covers. For reading S
this follows from the text; for reading L it rests on the modelling choice (see `Kind`) that n.º 2 a)–c)
do not reach R&D projects — the theorem does not decide that question. -/
theorem investigacao_never_licenca (r : Bool) (P : Nat) (i : Bool) :
    regimeL ⟨.investigacao, r, P, false, i⟩ ≠ .licenca ∧
    regimeS ⟨.investigacao, r, P, false, i⟩ ≠ .licenca := by
  cases r <;> cases i <;> simp [regimeL, regimeS, n2, n3, n4, n5, isProd, kW30, W800] <;>
    (repeat' split) <;> simp_all <;> omega

/-- The n.º 5 exemptions are carved out of n.º 4 (lex specialis), never out of n.º 3. -/
theorem n5_sub_n4 (p : Projeto) (h : n5 p = true) : n4 p = true ∧ n3 p = false := by
  obtain ⟨k, r, P, a, i⟩ := p
  cases k <;> simp_all [n5, n4, n3, kW30, W800, MW] <;> omega

/-- Source: DL 15/2022 [decreto] art. 56 n.º 1 (vigor 1900-01-01): a registration request within 2 km of an
already registered plant follows the regime of the summed installed capacity. -/
def regimeCumulado (p : Projeto) (potExistente distM : Nat) : Regime :=
  if distM < 2000 then regimeL { p with potW := p.potW + potExistente } else regimeL p

/-- Cumulation never lowers the regime (from monotonicity), and can lift two 1 MW-or-less solar parks
into the licence regime. -/
theorem cumulado_ge (p : Projeto) (e d : Nat) :
    (regimeL p).rank ≤ (regimeCumulado p e d).rank := by
  unfold regimeCumulado; split
  · have := regimeL_mono p p.potW (p.potW + e) (by omega); simpa using this
  · exact Nat.le_refl _

theorem cumulado_lifts : regimeL ⟨.producao, true, 600000, false, true⟩ = .registo ∧
    regimeCumulado ⟨.producao, true, 600000, false, true⟩ 600000 1500 = .licenca := by decide

/-- Source: DL 15/2022 [decreto] art. 18 n.º 3 a) (vigor 1900-01-01): a UPAC needs an injection-capacity
title only if its expected surplus injection exceeds 1 MVA. Power in VA. -/
def upacPrecisaTRC (injVA : Nat) : Bool := decide (injVA > 1000000)

/-- Source: DL 15/2022 [decreto] art. 81 n.º 4 (vigor 2026-08-28): consultation of the RESP operator is
dispensed unless injection is possible and exceeds 30 kVA (BT) or 100 kVA (RND/RNT). -/
def upacConsultaOperador (injVA : Nat) (bt : Bool) : Bool :=
  decide (injVA > (if bt then 30000 else 100000))

/-- Coherence of arts. 18.º and 81.º: every UPAC that needs a capacity title also triggers consultation
of the network operator, on any voltage level. -/
theorem trc_implies_consulta (inj : Nat) (bt : Bool) (h : upacPrecisaTRC inj = true) :
    upacConsultaOperador inj bt = true := by
  cases bt <;> simp_all [upacPrecisaTRC, upacConsultaOperador] <;> omega

/-! ## 2. Guarantees and payments for the injection-capacity title (arts. 13.º, 18.º, 19.º, 21.º) -/

/-- Cap of the guarantee: 10 000 000,00 €. -/
def capCaucao : Nat := 1000000000

/-- Guarantee in the general-access and agreement modalities: 10 000 € per MVA = 1 000 cents per kVA,
capped at 10 000 000 €. Capacity in kVA, result in cents.
Source: DL 15/2022 [decreto] art. 13 n.º 3 a)–b) (vigor 2024-12-18); same formula in n.º 10. -/
def caucaoTRC (kva : Nat) : Nat := min (1000 * kva) capCaucao

/-- Registration-procedure guarantee: 5 000 € per MVA = 500 cents per kVA, *no cap*.
Source: DL 15/2022 [decreto] art. 13 n.ºs 12–13 (vigor 2024-12-18). -/
def caucaoRegisto (kva : Nat) : Nat := 500 * kva

/-- Compensation to the SEN before issue of the general-access title: 1 500 € per MVA (uncapped).
Source: DL 15/2022 [decreto] art. 19 n.º 13 (vigor 2026-08-28). -/
def compensacaoSEN (kva : Nat) : Nat := 150 * kva

/-- Guarantee left after the issue of the production licence ("reduzido em um terço do seu valor inicial"),
with the third taken in whole cents (floor).
Source: DL 15/2022 [decreto] art. 13 n.º 15 (vigor 2024-12-18). -/
def caucaoAposLP (c : Nat) : Nat := c - c / 3

/-- Reinforcement on transfer of the title: half the art. 13.º value.
Source: DL 15/2022 [decreto] art. 18 n.º 10 (vigor 1900-01-01). -/
def reforcoTransmissao (c : Nat) : Nat := c / 2

/-- Reversion of 50 % when, after DGEG mediation, the applicant refuses the grid-works budget.
Source: DL 15/2022 [decreto] art. 13 n.º 7 b) ii) (vigor 2024-12-18). -/
def reversaoParcial (c : Nat) : Nat := c / 2

/-- Upfront payment of 5 % of the operator's budget on signature of the agreement; the rest is guaranteed.
Source: DL 15/2022 [decreto] art. 21 n.º 5 (vigor 2026-08-28). -/
def pagamentoInicial (orc : Nat) : Nat := orc * 5 / 100
def remanescenteCaucionado (orc : Nat) : Nat := orc - pagamentoInicial orc

theorem caucaoTRC_mono (a b : Nat) (h : a ≤ b) : caucaoTRC a ≤ caucaoTRC b := by
  simp [caucaoTRC, capCaucao]; omega

/-- FINDING: the 10 M€ cap binds exactly from 1 000 MVA (1 GVA) of reserved capacity; above it the
guarantee per MVA decreases strictly (the marginal guarantee is zero). -/
theorem caucaoTRC_cap_iff (k : Nat) : caucaoTRC k = capCaucao ↔ 1000000 ≤ k := by
  simp [caucaoTRC, capCaucao]; omega

theorem caucaoTRC_marginal_zero (k : Nat) (h : 1000000 ≤ k) : caucaoTRC (k + 1) = caucaoTRC k := by
  simp [caucaoTRC, capCaucao]; omega

/-- FINDING (cliff at the 1 MW registration/licence boundary, assuming connection kVA = installed kW):
up to 1 MVA the registration guarantee is at most 5 000 €; just above, the licence-route guarantee is
more than 10 000 € — the guarantee more than doubles across the threshold of art. 11.º. -/
theorem caucao_cliff_1MW (k : Nat) :
    (k ≤ 1000 → caucaoRegisto k ≤ 500000) ∧ (1000 < k → 1000000 < caucaoTRC k) := by
  simp [caucaoRegisto, caucaoTRC, capCaucao]; omega

/-- For the same capacity below the cap, the registration guarantee is exactly half the TRC guarantee. -/
theorem caucaoRegisto_half (k : Nat) (h : k ≤ 1000000) : 2 * caucaoRegisto k = caucaoTRC k := by
  simp [caucaoRegisto, caucaoTRC, capCaucao]; omega

/-- FINDING: the uncapped registration guarantee (n.º 13, RDF of any size) overtakes the capped
licence-route guarantee beyond 2 000 MVA — the "lighter" procedure then requires a larger guarantee.
MODELLING CHOICES: (i) n.ºs 12–13 are read as *not* importing the 10 M€ cap of n.º 3 through "seguindo-se
os demais procedimentos previstos no presente artigo" (if they do, the finding disappears); (ii) only a
registration without upper power bound (RDF under n.º 13, or R&D under art. 11.º n.º 3 d)) can reach
that size — ordinary registrations stop at 1 MW (art. 11.º n.º 3). -/
theorem registo_overtakes_cap (k : Nat) : caucaoTRC k < caucaoRegisto k ↔ 2000000 < k := by
  simp [caucaoRegisto, caucaoTRC, capCaucao]; omega

/-- "Um terço" in cents: the reduced guarantee keeps at least two thirds and less than two thirds + 1 cent;
it is exactly two thirds iff the initial value is a multiple of 3 cents. -/
theorem caucaoAposLP_bounds (c : Nat) :
    2 * c ≤ 3 * caucaoAposLP c ∧ 3 * caucaoAposLP c < 2 * c + 3 ∧
    (3 * caucaoAposLP c = 2 * c ↔ c % 3 = 0) := by
  simp [caucaoAposLP]; omega

/-- FINDING: for the per-MVA guarantee below the cap, the one-third reduction is an exact number of cents
iff the reserved capacity in kVA is a multiple of 3 (1 000 ≡ 1 mod 3); the statute gives no rounding rule. -/
theorem terco_exact_iff (k : Nat) (h : k ≤ 1000000) :
    3 * caucaoAposLP (caucaoTRC k) = 2 * caucaoTRC k ↔ k % 3 = 0 := by
  rw [(caucaoAposLP_bounds _).2.2]; simp [caucaoTRC, capCaucao]; omega

/-- Applicant's cash/guarantee exposure to obtain a general-access title (guarantee + compensation),
monotone and = 11 500 € per MVA below the cap. -/
def exposicaoAcessoGeral (k : Nat) : Nat := caucaoTRC k + compensacaoSEN k

theorem exposicao_linear (k : Nat) (h : k ≤ 1000000) : exposicaoAcessoGeral k = 1150 * k := by
  simp [exposicaoAcessoGeral, caucaoTRC, compensacaoSEN, capCaucao]; omega

/-- After `n` transfers of the title (each reinforcing by half the art. 13.º value, n.º 10), the
guarantee is `c + n·⌊c/2⌋`, so it grows without bound with the number of transfers. -/
def caucaoAposTransmissoes (c n : Nat) : Nat := c + n * reforcoTransmissao c

theorem transmissoes_unbounded (c : Nat) (hc : 2 ≤ c) (M : Nat) :
    M < caucaoAposTransmissoes c (M + 1) := by
  simp only [caucaoAposTransmissoes, reforcoTransmissao]
  have : 1 ≤ c / 2 := by omega
  have : M + 1 ≤ (M + 1) * (c / 2) := Nat.le_mul_of_pos_right _ this
  omega

/-- The 5 % upfront payment plus the guaranteed remainder always add up to the budget. -/
theorem acordo_split (orc : Nat) :
    pagamentoInicial orc + remanescenteCaucionado orc = orc ∧ 20 * pagamentoInicial orc ≤ orc := by
  simp [remanescenteCaucionado, pagamentoInicial]; omega

/-- Source: DL 15/2022 [decreto] art. 19 n.º 15 a) (vigor 2026-08-28): consumption capacity at a
generator's connection point ≤ 50 % of its injection capacity. -/
def consumoAdmissivel (consumo injecao : Nat) : Bool := decide (2 * consumo ≤ injecao)

/-! ## 3. Licensing deadlines (arts. 14.º, 14.º-A, 14.º-B, 42.º) — months -/

/-- Months to request the production licence after the capacity title: 1 year with AIA, else 6 months.
Source: DL 15/2022 [decreto] art. 14 n.º 1 (vigor 2026-08-28). -/
def prazoPedidoLP (aia : Bool) : Nat := if aia then 12 else 6

/-- Months to issue the production licence: 1 year, 6 months in ZAER.
Source: DL 15/2022 [decreto] art. 14 n.º 2 (vigor 2026-08-28). -/
def prazoEmissaoLP (zaer : Bool) : Nat := if zaer then 6 else 12

/-- Months to issue the operating licence, counted from the production licence (general rule).
Source: DL 15/2022 [decreto] art. 14 n.º 3 (vigor 2026-08-28). -/
def prazoEmissaoLE : Nat := 12

/-- Overall cap of the renewable control procedure (months).
Source: DL 15/2022 [decreto] art. 14 n.º 7 a)–b) (vigor 2026-08-28). -/
def capGlobal (offshore zaer : Bool) : Nat :=
  if offshore then (if zaer then 24 else 36) else (if zaer then 12 else 24)

/-- Single extension of the n.º 7 caps: ≤ 6 months, ≤ 3 for re-powering.
Source: DL 15/2022 [decreto] art. 14 n.º 8 (vigor 2026-08-28). -/
def prorrogacaoMax (reequipamento : Bool) : Nat := if reequipamento then 3 else 6

/-- Hydro / non-renewable plants: phase deadlines fixed by DGEG up to 6 years (72 months).
Source: DL 15/2022 [decreto] art. 14 n.º 4 (vigor 2026-08-28). -/
def capHidro : Nat := 72

/-- Projects exempt from AIA (art. 42.º n.º 2 b)): renewables in ZAER outside the n.º 3 exceptions.
Source: DL 15/2022 [decreto] art. 42 n.ºs 2 b), 3 (vigor 2026-08-28). -/
def aiaPossivel (zaer excecaoN3 : Bool) : Bool := !zaer || excecaoN3

/-- Sum of the phase maxima of n.ºs 2–3, optionally including the n.º 1 request window (reading "T":
the n.º 13 start "primeiro pedido apresentado no procedimento" is the capacity-title request; reading
"L": it is the licence request). -/
def somaFases (incluiPedido aia zaer : Bool) : Nat :=
  (if incluiPedido then prazoPedidoLP aia else 0) + prazoEmissaoLP zaer + prazoEmissaoLE

/-- FINDING (reading L, onshore): the n.º 7 a) cap is exactly the sum of the phase deadlines outside ZAER
(redundant there) and binds only in ZAER (6 + 12 = 18 > 12 months). -/
theorem cap_onshore_binds_iff_zaer (aia zaer : Bool) :
    capGlobal false zaer < somaFases false aia zaer ↔ zaer = true := by
  cases aia <;> cases zaer <;> decide

/-- FINDING (reading L, offshore): n.º 7 b) never binds on the phase deadlines (24 / 18 ≤ 36 / 24). -/
theorem cap_offshore_never_binds_L (aia zaer : Bool) :
    somaFases false aia zaer ≤ capGlobal true zaer := by
  cases aia <;> cases zaer <;> decide

/-- FINDING (reading T, offshore): n.º 7 b) binds only for ZAER projects subject to AIA; by art. 42.º
n.º 2 b) such projects must fall in the n.º 3 exceptions — so for ordinary ZAER offshore projects the
3- or 2-year cap never binds under either reading. -/
theorem cap_offshore_T (aia zaer : Bool) :
    capGlobal true zaer < somaFases true aia zaer ↔ (zaer = true ∧ aia = true) := by
  cases aia <;> cases zaer <;> decide

theorem cap_offshore_T_zaer_ordinary (aia : Bool) (h : aia = true → aiaPossivel true false = true) :
    somaFases true aia true ≤ capGlobal true true := by
  cases aia <;> simp_all [aiaPossivel, somaFases, prazoPedidoLP, prazoEmissaoLP, prazoEmissaoLE, capGlobal]

/-- Admissible phase durations (months) for a renewable hydro plant: n.º 4 (each ≤ 72) and n.º 7 a)
(total ≤ cap + one n.º 8 extension). -/
def hidroAdmissivel (zaer : Bool) (tLP tLE ext : Nat) : Prop :=
  tLP ≤ capHidro ∧ tLE ≤ capHidro ∧ ext ≤ prorrogacaoMax false ∧ tLP + tLE ≤ capGlobal false zaer + ext

/-- FINDING: for renewable hydro, n.º 4's "até seis anos" is redundant — n.º 7 a) alone already limits the
whole procedure to ≤ 30 months (24 + 6), so no phase can ever use more than 2,5 of the 6 years. -/
theorem hidro_n4_redundant (zaer : Bool) (tLP tLE ext : Nat) :
    hidroAdmissivel zaer tLP tLE ext ↔
      (ext ≤ 6 ∧ tLP + tLE ≤ capGlobal false zaer + ext) := by
  cases zaer <;> simp [hidroAdmissivel, capHidro, prorrogacaoMax, capGlobal] <;> omega

theorem hidro_max_30 (zaer : Bool) (tLP tLE ext : Nat) (h : hidroAdmissivel zaer tLP tLE ext) :
    tLP + tLE ≤ 30 := by
  cases zaer <;> simp [hidroAdmissivel, capHidro, prorrogacaoMax, capGlobal] at h <;> omega

/-- n.º 5 allows unlimited extensions of the *phase* deadlines "sem prejuízo do disposto no n.º 7": the
effective deadline after any extension `e` of a phase is bounded by the n.º 7 cap plus the single n.º 8
extension. -/
def prazoEfetivo (offshore zaer reeq : Bool) (fase e : Nat) : Nat :=
  min (fase + e) (capGlobal offshore zaer + prorrogacaoMax reeq)

theorem prazoEfetivo_bounded (o z r : Bool) (f e : Nat) : prazoEfetivo o z r f e ≤ 42 := by
  cases o <;> cases z <;> cases r <;> simp [prazoEfetivo, capGlobal, prorrogacaoMax] <;> omega

/-- Days for the authority to acknowledge completeness of the first request: 45, 30 in ZAER.
Source: DL 15/2022 [decreto] art. 14-A n.ºs 2–3 (vigor 2026-08-28). -/
def prazoCompletude (zaer : Bool) : Nat := if zaer then 30 else 45

/-! ### Calendar months (CC art. 279.º c)) and the tacit approval of art. 14.º-B -/

/-- CC 279 c): a period in months ends on the corresponding day of the last month, or on its last day.
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

theorem dim_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- `addMonths` is monotone in the number of months. -/
theorem addMonths_mono_k (t : Date) (k l : Nat) (h : k ≤ l) :
    (addMonths t k).key ≤ (addMonths t l).key := by
  have h1 := dim_le (t.y + (t.m - 1 + k) / 12) ((t.m - 1 + k) % 12 + 1)
  have h2 := dim_le (t.y + (t.m - 1 + l) / 12) ((t.m - 1 + l) % 12 + 1)
  simp only [addMonths, Date.key]
  rcases Nat.eq_or_lt_of_le h with rfl | hlt
  · omega
  · have : (t.y + (t.m - 1 + k) / 12) * 12 + (t.m - 1 + k) % 12 <
        (t.y + (t.m - 1 + l) / 12) * 12 + (t.m - 1 + l) % 12 := by omega
    omega

/-- Date on which the absence of notification of the licence decision becomes a tacit approval
(CPA art. 130.º n.º 2 adds one business day for dispatch; not modelled), or `none` when excluded.
Presupposes a *renewable* project (art. 14.º-B n.º 1); `aia` stands for AIA *or* AIncA (n.º 2).
Source: DL 15/2022 [decreto] art. 14-B n.ºs 1–2 (vigor 2026-08-28), art. 14 n.º 2 (vigor 2026-08-28). -/
def deferimentoTacitoLP (pedido : Date) (zaer aia : Bool) : Option Date :=
  if aia then none else some (addMonths pedido (prazoEmissaoLP zaer))

/-- The deadline chain reaches a tacit decision exactly for projects not subject to AIA / AIncA.
(Definitional: this restates art. 14.º-B n.º 2 as encoded in `deferimentoTacitoLP`.) -/
theorem tacito_iff (t : Date) (z a : Bool) : (deferimentoTacitoLP t z a).isSome ↔ a = false := by
  cases a <;> simp [deferimentoTacitoLP]

/-- ZAER projects reach tacit approval no later than non-ZAER ones filed on the same day. -/
theorem tacito_zaer_first (t : Date) :
    match deferimentoTacitoLP t true false, deferimentoTacitoLP t false false with
    | some a, some b => a.key ≤ b.key
    | _, _ => False := by
  simp only [deferimentoTacitoLP]
  exact addMonths_mono_k t 6 12 (by decide)

/-- Because of art. 42.º n.º 2 b), a ZAER project outside the n.º 3 exceptions is exempt from AIA; if it is
also not subject to AIncA (which art. 42.º n.º 2 b) does *not* exempt, and which `aia` also encodes), it
reaches tacit approval. The hypothesis `h` forces `a = false`, so this is `tacito_iff` specialised; it
does not show that ZAER projects escape AIncA. -/
theorem zaer_ordinary_tacito (t : Date) (a : Bool) (h : a = true → aiaPossivel true false = true) :
    (deferimentoTacitoLP t true a).isSome := by
  cases a <;> simp_all [deferimentoTacitoLP, aiaPossivel]

example : deferimentoTacitoLP ⟨2025, 8, 31⟩ true false = some ⟨2026, 2, 28⟩ := by decide
example : deferimentoTacitoLP ⟨2027, 8, 31⟩ true false = some ⟨2028, 2, 29⟩ := by decide

/-! ## 4. Day-counted procedures under the CPA counting rule -/

/-- Calendar days from a weekday `w` (0 = Monday) to the next business day (holidays ignored).
CPA art. 87.º c): "O prazo fixado suspende-se nos sábados, domingos e feriados".
Source: DL 4/2015 [anexo] art. 87 b)–d) (vigor 1900-01-01). -/
def nextBiz (w : Nat) : Nat := if w = 4 then 3 else if w = 5 then 2 else 1

/-- Calendar span of a period of `n` business days counted from an event on weekday `w`
(event day excluded, CPA art. 87.º b)). Holidays ignored: they only lengthen the span, so every
lower bound below also holds with holidays, and upper bounds hold up to `+ holidays`.
Source: DL 4/2015 [anexo] art. 87 b)–c) (vigor 1900-01-01). -/
def span : Nat → Nat → Nat
  | _, 0 => 0
  | w, n + 1 => nextBiz w + span ((w + nextBiz w) % 7) n

/-- Shortest and longest calendar month. -/
def minMes : Nat := 28
def maxMes : Nat := 31

/-- Registration procedure, days: ORD opinion within 20 days of validation (n.º 1 e)), DGEG may refuse
within 30 days after it (n.º 2). Halved for solar ≤ 100 kW (n.º 12 a)).
Source: DL 15/2022 [decreto] art. 55 n.ºs 1 e), 2, 11 a)–b), 12 a) (vigor 2026-08-28). -/
def cadeiaRegisto (metade : Bool) : Nat := if metade then 20 / 2 + 30 / 2 else 20 + 30

/-- Global limit of the registration procedure in months: 1 month for solar ≤ 100 kW, 3 months for
other solar and storage. Source: DL 15/2022 [decreto] art. 55 n.º 11 a)–b) (vigor 2026-08-28). -/
def capRegistoMeses (potW : Nat) : Nat := if potW ≤ 100000 then 1 else 3

/-- FINDING: without the n.º 12 a) halving, the registration chain (50 days) exceeds one month even in
calendar days — the halving is necessary for n.º 11 a). -/
theorem registo_halving_needed : maxMes < cadeiaRegisto false ∧ cadeiaRegisto true ≤ minMes := by decide

/-- FINDING: counted in business days as the CPA prescribes, the *halved* chain (25 days) spans at least
33 calendar days from any starting weekday — longer than any month. So art. 55.º n.º 11 a) (one month)
and n.º 12 a) are only compatible if those days are calendar days (or if the global cap prevails). -/
theorem registo_halved_business_exceeds_month :
    ∀ w, w < 7 → maxMes < span w (cadeiaRegisto true) := by decide

/-- … whereas the unhalved chain (50 business days, ≤ 70 calendar days + holidays) fits the 3-month
cap (≥ 89 days) whenever there are at most 18 holidays in between. -/
theorem registo_3m_fits : ∀ w, w < 7 → span w (cadeiaRegisto false) ≤ 70 := by decide

/-- Production-licence instruction chain in business days: formal check 10 (art. 25 n.º 1), correction
≤ 30 (n.º 2) when ordered, 5 to launch consultations (n.º 5), opinions 20 (n.º 6) + suspension ≤ 15
(n.º 7), decision 30 (art. 28 n.º 1).
Source: DL 15/2022 [decreto] arts. 25 n.ºs 1, 2, 5–7 (vigor 2026-08-28), 28 n.º 1 (vigor 1900-01-01). -/
def cadeiaLP (aperfeicoamento suspensao : Nat) : Nat :=
  10 + aperfeicoamento + 5 + 20 + suspensao + 30

/-- FINDING: the longest instruction path (110 business days) fits the 6-month ZAER deadline of art.
14.º n.º 2 (≥ 181 calendar days) from any starting weekday unless there are more than 26 holidays —
the art. 25.º/28.º deadlines are consistent with the art. 14.º caps (the unbounded art. 26.º n.º 3
suspension aside). -/
theorem cadeiaLP_fits_zaer (a s : Nat) (ha : a ≤ 30) (hs : s ≤ 15) :
    ∀ w, w < 7 → span w (cadeiaLP a s) ≤ 154 := by
  have key : ∀ n, n ≤ 110 → ∀ w, w < 7 → span w n ≤ 154 := by decide
  intro w hw; exact key _ (by simp [cadeiaLP]; omega) w hw

/-- General-access title, business days: notification 5, guarantee 20, remission 5, decision 45 (+ ≤ 30
suspension), issue 10. Source: DL 15/2022 [decreto] art. 19 n.ºs 8, 10, 11, 14 (vigor 2026-08-28). -/
def cadeiaTRC (suspensao : Nat) : Nat := 5 + 20 + 5 + 45 + suspensao + 10

/-- Decision deadline of the k-th queued request: every earlier suspension is "refletido no prazo
aplicável a todos os pedidos subsequentes". MODELLING CHOICE: reflected suspensions are *added* (they are
not merged when they overlap in time); the list holds the suspensions of the earlier requests. Source: DL 15/2022 [decreto] art. 19 n.º 11 (vigor 2026-08-28). -/
def prazoDecisaoFila : List Nat → Nat
  | [] => 45
  | s :: rest => min s 30 + prazoDecisaoFila rest

/-- FINDING: the per-request 30-day cap does not bound the delay of a queued request: with `k` earlier
requests each using its full suspension, the decision deadline is 45 + 30·k days, unbounded in `k`. -/
theorem fila_unbounded (k : Nat) : prazoDecisaoFila (List.replicate k 30) = 45 + 30 * k := by
  induction k with
  | zero => rfl
  | succ k ih => rw [List.replicate_succ, prazoDecisaoFila, ih]; omega

theorem fila_bound (l : List Nat) : prazoDecisaoFila l ≤ 45 + 30 * l.length := by
  induction l with
  | nil => simp [prazoDecisaoFila]
  | cons s r ih => simp [prazoDecisaoFila]; omega

/-- PDIRT/PDIRD elaboration chain, business days, from the operator's proposal to the minister:
consultation launched within 22 days (`antecedencia` = 0) or announced within 22 days with 5 days'
notice (`antecedencia` = 5), 30 days of consultation, 22 for the report, 30 for the opinions (from the
next day, +1), 60 for the final proposal, 15 for DGEG to forward it.
Source: DL 15/2022 [decreto] arts. 125 n.ºs 4, 5, 7, 11, 12 and 129 n.ºs 4, 5, 7, 11, 12
(vigor 1900-01-01). -/
def cadeiaPDIR (antecedencia : Nat) : Nat := 22 + antecedencia + 30 + 22 + 1 + 30 + 60 + 15

/-- Update years: PDIRT in odd years, PDIRD in even years, both proposals by 15 October.
Source: DL 15/2022 [decreto] art. 126 n.º 4 and art. 130 (vigor 1900-01-01). -/
def anoAtualizacaoPDIRT (y : Nat) : Bool := y % 2 == 1
def anoAtualizacaoPDIRD (y : Nat) : Bool := y % 2 == 0

theorem pdir_alternate (y : Nat) : anoAtualizacaoPDIRT y ≠ anoAtualizacaoPDIRD y := by
  rcases Nat.mod_two_eq_zero_or_one y with h | h <;> simp [anoAtualizacaoPDIRT, anoAtualizacaoPDIRD, h]

theorem pdir_every_year (y : Nat) :
    anoAtualizacaoPDIRT y = true ∨ anoAtualizacaoPDIRT (y + 1) = true := by
  simp [anoAtualizacaoPDIRT]; omega

-- `decide` counts the business days one by one; without the option: maximum recursion
-- depth reached.
set_option maxRecDepth 20000 in
/-- FINDING: under both readings of the 22-day/5-day clause, a PDIRT update proposed on 15 October of an
odd year reaches the minister within ≤ 262 calendar days + holidays — before the PDIRD proposal of
15 October of the next (even) year (≥ 365 days later) unless there are > 100 holidays; so the PDIRD
compatibility check with the PDIRT (art. 129.º n.º 9) can rely on the updated PDIRT. -/
theorem pdirt_before_next_pdird (a : Nat) (ha : a = 0 ∨ a = 5) :
    ∀ w, w < 7 → span w (cadeiaPDIR a) ≤ 262 := by
  rcases ha with rfl | rfl <;> decide

/-- Revision periods: PDIRT 10 years, PDIRD 5 years. Source: DL 15/2022 [decreto] art. 126 n.º 1,
art. 130 (vigor 1900-01-01). -/
def revisaoPDIRT : Nat := 10
def revisaoPDIRD : Nat := 5

/-- With a common starting year, every PDIRT revision year is a PDIRD revision year. -/
theorem revisao_alinhada (y0 n : Nat) :
    ∃ m, y0 + n * revisaoPDIRT = y0 + m * revisaoPDIRD := ⟨2 * n, by simp [revisaoPDIRT, revisaoPDIRD]; omega⟩

/-! ## 5. The yearly calendar of the agreement modality (art. 20.º) -/

/-- Fixed dates of the agreement cycle that starts in year `y`.
Source: DL 15/2022 [decreto] art. 20 n.ºs 2 (15 Jan), 3 (15 Apr), 7 (10 Aug), 15 (30 Apr of the next
year), 17 (30 Nov of that year) (vigor 2026-08-28). -/
def quota (y : Nat) : Date := ⟨y, 1, 15⟩
def pedidos (y : Nat) : Date := ⟨y, 4, 15⟩
def listaProvisoria (y : Nat) : Date := ⟨y, 8, 10⟩
def estudos (y : Nat) : Date := ⟨y + 1, 4, 30⟩
def limiteAcordo (y : Nat) : Date := ⟨y + 1, 11, 30⟩

/-- Business days from the provisional list to the budget information: 5 (n.º 8) + 5 (n.º 8) + 10 hearing
(n.º 8) + 10 validation (n.º 9) + 5 notification (n.º 9) + 10 budget (n.º 13).
Source: DL 15/2022 [decreto] art. 20 n.ºs 8, 9, 13 (vigor 2026-08-28). -/
def cadeiaValidacao : Nat := 5 + 5 + 10 + 10 + 5 + 10

/-- Expiry of unsuccessful requests "a 31 de dezembro do segundo ano, contado após a data de início":
reading A = 31 Dec of year y+1 (the start year is the first), reading B = 31 Dec of year y+2.
Source: DL 15/2022 [decreto] art. 20 n.º 11 (vigor 2026-08-28). -/
def caducidadeA (y : Nat) : Date := ⟨y + 1, 12, 31⟩
def caducidadeB (y : Nat) : Date := ⟨y + 2, 12, 31⟩

/-- Last day on which an excluded request may still replace a failed one ("no decurso do ano de
apresentação e no ano seguinte"). Source: DL 15/2022 [decreto] art. 20 n.º 10 (vigor 2026-08-28). -/
def fimSubstituicao (y : Nat) : Date := ⟨y + 1, 12, 31⟩

/-- The fixed dates are in strictly increasing order, in every year. -/
theorem acordo_calendar_ordered (y : Nat) :
    (quota y).key < (pedidos y).key ∧ (pedidos y).key < (listaProvisoria y).key ∧
    (listaProvisoria y).key < (estudos y).key ∧ (estudos y).key < (limiteAcordo y).key := by
  simp [quota, pedidos, listaProvisoria, estudos, limiteAcordo, Date.key]; omega

/-- The validation/budget phase (45 business days ≤ 63 calendar days + holidays from 10 August) ends well
inside year `y` (10 Aug + 63 = 12 Oct), before the studies due on 30 April of `y+1`. -/
theorem validacao_same_year : ∀ w, w < 7 → span w cadeiaValidacao ≤ 63 := by decide

/-- FINDING (n.º 11): under both readings the agreement deadline (30 Nov of y+1) precedes the expiry; but
reading A makes the expiry coincide with the end of the n.º 10 substitution window, while under reading B
there is a whole year (y+2) in which a pending request can neither be agreed (n.º 17), substituted
(n.º 10) nor re-filed as new (it has not yet expired) — reading A is the coherent one. -/
theorem caducidade_reading_A (y : Nat) :
    (limiteAcordo y).key < (caducidadeA y).key ∧ caducidadeA y = fimSubstituicao y := by
  simp [limiteAcordo, caducidadeA, fimSubstituicao, Date.key]

theorem caducidade_reading_B_dead_year (y : Nat) (t : Date) (ht : t.y = y + 2) :
    (limiteAcordo y).key < t.key ∧ (fimSubstituicao y).key < t.key ∧ t.key ≤ (caducidadeB y).key ∨
    ¬ (t.m ≤ 12 ∧ 1 ≤ t.m ∧ t.d ≤ 31) := by
  by_cases h : t.m ≤ 12 ∧ 1 ≤ t.m ∧ t.d ≤ 31
  · left; simp [limiteAcordo, fimSubstituicao, caducidadeB, Date.key, ht]; omega
  · right; exact h

/-! ## 6. Halved deadlines, renunciation, re-powering, tests (arts. 32.º, 34.º, 35.º, 38.º, 58.º, 62.º, 71.º) -/

/-- Inspection deadlines (days): carry out within 30, notify 8 days ahead, report within 5,
complaint decided within 20. A second inspection halves "todos os prazos".
Source: DL 15/2022 [decreto] art. 34 n.ºs 2, 7, 9, 11 (vigor 1900-01-01). -/
def prazosVistoria : List Nat := [30, 8, 5, 20]

/-- Certificate-request deadlines after registration (months): 9, hydro 18; extension by half.
Source: DL 15/2022 [decreto] art. 58 n.ºs 2 b), 3 (vigor 2024-12-18). -/
def prazosRegistoCertificado : List Nat := [9, 18]

/-- Halving in half-units (exact), and the two integer readings. -/
def metadeFloor (n : Nat) : Nat := n / 2
def metadeCeil (n : Nat) : Nat := (n + 1) / 2

theorem halving_readings_differ_iff (n : Nat) : metadeFloor n ≠ metadeCeil n ↔ n % 2 = 1 := by
  simp [metadeFloor, metadeCeil]; omega

/-- FINDING: "reduzindo-se todos os prazos a metade" (art. 34.º n.º 11) leaves the 5-day report deadline at
2,5 days, and "metade do prazo" (art. 58.º n.º 3) the 9-month deadline at 4,5 months: the statute needs
a rounding rule it does not give (floor and ceiling readings differ). The other halved values are exact. -/
theorem odd_halved_deadlines :
    prazosVistoria.filter (fun n => n % 2 == 1) = [5] ∧
    prazosRegistoCertificado.filter (fun n => n % 2 == 1) = [9] := by decide

/-- Notice (months) for renunciation of the production licence by connection power (kVA): ≤ 10 MVA
6 months; > 10 MVA 2 years and authorisation.
Source: DL 15/2022 [decreto] art. 38 n.º 1 d)–e) (vigor 1900-01-01). -/
def avisoRenuncia (kva : Nat) : Nat := if kva ≤ 10000 then 6 else 24
def renunciaPrecisaAutorizacao (kva : Nat) : Bool := decide (kva > 10000)

theorem avisoRenuncia_mono (a b : Nat) (h : a ≤ b) : avisoRenuncia a ≤ avisoRenuncia b := by
  simp [avisoRenuncia]; split <;> split <;> omega

/-- Re-powering increase of connection power: once, up to 20 % (excluding hydro > 10 MVA).
Source: DL 15/2022 [decreto] art. 71 n.º 2 (vigor 1900-01-01). -/
def reequipamentoAdmissivel (p0 p1 : Nat) (hidro : Bool) : Bool :=
  !(hidro && decide (p0 > 10000)) && decide (100 * p1 ≤ 120 * p0)

/-- Fast track: a re-powering procedure not increasing *installed* power ("potência instalada") by more
than 20 % may not exceed 3 months (n.º 9 exceptions — safety reservations, AIA — not modelled).
Arguments are installed powers. Source: DL 15/2022 [decreto] art. 35 n.ºs 8–9 (vigor 2024-12-18). -/
def reequipamentoRapido (i0 i1 : Nat) : Bool := decide (100 * i1 ≤ 120 * i0)

/-- Duration caps for re-powering under art. 62.º (months): 12, 6 in ZAER, + ≤ 3 extension.
Source: DL 15/2022 [decreto] art. 62 n.ºs 2–4 (vigor 2026-08-28). -/
def capReequipamento62 (zaer : Bool) : Nat := (if zaer then 6 else 12) + 3

/-- Arts. 71.º × 35.º, ASSUMING installed power grows in the same proportion as connection power (the
theorem feeds the connection powers of art. 71.º n.º 2 to the installed-power test of art. 35.º n.º 8):
then every re-powering admissible under art. 71.º n.º 2 falls in the 3-month track of art. 35.º n.º 8,
which is stricter than the 6- or 12-month (+3) caps of art. 62.º. Under that assumption this is
definitional (same 20 % test). -/
theorem reequipamento_71_in_35 (p0 p1 : Nat) (h : Bool) (hok : reequipamentoAdmissivel p0 p1 h = true) :
    reequipamentoRapido p0 p1 = true := by
  cases h <;> simp_all [reequipamentoAdmissivel, reequipamentoRapido]

/-- … but the two articles measure different powers: art. 71.º n.º 2 bounds the *connection* power,
art. 35.º n.º 8 the *installed* power. A re-powering that raises connection power by 20 % while raising
installed power by 50 % (over-equipment behind the same connection) is admissible under art. 71.º n.º 2 yet
outside the 3-month track, so art. 62.º n.ºs 2–4 remain live for it. -/
theorem reequipamento_71_not_35 :
    reequipamentoAdmissivel 100 120 false = true ∧ reequipamentoRapido 100 150 = false := by decide

theorem rapido_stricter_than_62 (z : Bool) : 3 < capReequipamento62 z := by cases z <;> decide

/-- Tests ≤ 3 months (n.º 5); experimental operation ≤ 12 months including the tests (n.º 6).
Source: DL 15/2022 [decreto] art. 32 n.ºs 5–6 (vigor 1900-01-01). -/
def experimentalAdmissivel (testes experimental : Nat) : Bool :=
  decide (testes ≤ 3) && decide (testes + experimental ≤ 12)

theorem experimental_at_least_9 (e : Nat) : (∃ t, experimentalAdmissivel t e = true) ↔ e ≤ 12 := by
  constructor
  · rintro ⟨t, h⟩; simp [experimentalAdmissivel] at h; omega
  · intro h; exact ⟨0, by simp [experimentalAdmissivel]; omega⟩

/-! ## 7. Proximity for self-consumption (art. 83.º) -/

inductive Tensao | BT | MT | AT | MAT
  deriving DecidableEq, Repr

def Tensao.rank : Tensao → Nat | .BT => 0 | .MT => 1 | .AT => 2 | .MAT => 3

/-- Maximum distance (m) to the main UPAC when not on the same substation: BT 2 km, MT 4, AT 10, MAT 20;
doubled in low-density territories.
Source: DL 15/2022 [decreto] art. 83 n.º 2 a), c) and n.º 4 (vigor 2026-08-28). -/
def distMax (t : Tensao) (baixaDensidade : Bool) : Nat :=
  (match t with | .BT => 2000 | .MT => 4000 | .AT => 10000 | .MAT => 20000) *
  (if baixaDensidade then 2 else 1)

theorem distMax_mono (t u : Tensao) (b : Bool) (h : t.rank ≤ u.rank) : distMax t b ≤ distMax u b := by
  cases t <;> cases u <;> cases b <;> simp_all [distMax, Tensao.rank]

theorem distMax_density (t : Tensao) : distMax t false ≤ distMax t true := by
  cases t <;> simp [distMax]

/-- The low-density doubling moves each level onto (BT→MT, AT→MAT) or just below (MT: 8 km < 10 km) the
ordinary radius of the next level; it never overtakes it. -/
theorem density_vs_next_level :
    distMax .BT true = distMax .MT false ∧ distMax .MT true < distMax .AT false ∧
    distMax .AT true = distMax .MAT false := by decide

/-! ## 8. Financing of the social tariff by producers (arts. 199.º-A, 199.º-B) -/

/-- Allocation weight of a producer: connection power (kVA) minus 10 MVA, times the months with an
operating licence in the year. `literal` = the subtraction read in ℤ; `truncated` = in ℕ (floored at 0).
Source: DL 15/2022 [decreto] art. 199-B n.º 3 (vigor 2023-11-18). -/
def pesoLiteral (kva meses : Nat) : Int := ((kva : Int) - 10000) * meses
def peso (kva meses : Nat) : Nat := (kva - 10000) * meses

/-- Exemption of renewable and hydro producers with connection power ≤ 10 MVA from the producers' block.
Source: DL 15/2022 [decreto] art. 199-A n.º 1 b) (vigor 2023-11-18). -/
def isento199A (renovavel : Bool) (kva : Nat) : Bool := renovavel && decide (kva ≤ 10000)

/-- FINDING: read literally in ℤ, the deduction of 10 MVA gives every non-exempt producer below 10 MVA
(e.g. a 5 MVA non-renewable plant) a *negative* weight, i.e. a credit paid by the others; only
the truncated reading is coherent with "suportados individualmente". -/
theorem literal_negative (kva meses : Nat) (h1 : kva < 10000) (h2 : 0 < meses) :
    pesoLiteral kva meses < 0 := by
  simp only [pesoLiteral]
  have : (kva : Int) - 10000 < 0 := by omega
  exact Int.mul_neg_of_neg_of_pos this (by omega)

/-- FINDING (redundancy): under the truncated reading every plant ≤ 10 MVA already has weight 0, so the
exemption of art. 199.º-A n.º 1 b) has no effect on the *individual* allocation of n.º 3; it only matters
for the size of the producers' block (n.º 2 a)), from which the exempt plants' injections are removed. -/
theorem peso_zero_iff (kva meses : Nat) : peso kva meses = 0 ↔ (kva ≤ 10000 ∨ meses = 0) := by
  simp [peso, Nat.mul_eq_zero]; omega

theorem isento_implies_peso_zero (r : Bool) (kva meses : Nat) (h : isento199A r kva = true) :
    peso kva meses = 0 := by
  rw [peso_zero_iff]; left; simp [isento199A] at h; exact h.2

theorem peso_mono (a b m n : Nat) (h1 : a ≤ b) (h2 : m ≤ n) : peso a m ≤ peso b n :=
  Nat.mul_le_mul (by omega) h2

/-- Individual share (cents, floored) of a producers' block `total` among weights `ws`. -/
def quota199B (total : Nat) (ws : List Nat) (w : Nat) : Nat := total * w / ws.sum

theorem div_add_div_le (a b c : Nat) : a / c + b / c ≤ (a + b) / c := by
  rcases Nat.eq_zero_or_pos c with rfl | hc
  · simp
  · rw [Nat.le_div_iff_mul_le hc, Nat.add_mul]
    exact Nat.add_le_add (Nat.div_mul_le_self a c) (Nat.div_mul_le_self b c)

theorem sum_div_le (l : List Nat) (c : Nat) : (l.map (· / c)).sum ≤ l.sum / c := by
  induction l with
  | nil => simp
  | cons x r ih =>
    simp only [List.map_cons, List.sum_cons]
    exact Nat.le_trans (Nat.add_le_add_left ih _) (div_add_div_le _ _ _)

theorem sum_map_mul (t : Nat) (l : List Nat) : (l.map (t * ·)).sum = t * l.sum := by
  induction l with
  | nil => simp
  | cons x r ih => simp only [List.map_cons, List.sum_cons, ih, Nat.mul_add]

/-- Rounding never over-collects: the floored shares sum to at most the block total. -/
theorem quotas_le_total (total : Nat) (ws : List Nat) :
    (ws.map (quota199B total ws)).sum ≤ total := by
  have h := sum_div_le (ws.map (total * ·)) ws.sum
  rw [List.map_map, sum_map_mul] at h
  have e : ws.map (quota199B total ws) = ws.map ((· / ws.sum) ∘ (total * ·)) := by
    rfl
  rw [e]
  rcases Nat.eq_zero_or_pos ws.sum with h0 | hp
  · simp only [h0, Nat.div_zero]
    have : ∀ l : List Nat, (l.map ((fun _ => 0) ∘ fun x => total * x)).sum = 0 := by
      intro l; induction l with
      | nil => rfl
      | cons a r ih => simp only [List.map_cons, List.sum_cons, ih, Function.comp]
    rw [this]; exact Nat.zero_le _
  · rw [Nat.mul_div_cancel _ hp] at h; exact h

/-! ## 9. Sanctions: regime sancionatório do setor energético (Lei 9/2013), for which DL 15/2022 art. 273.º
n.º 3 refers to a specific diploma -/

inductive Gravidade | leve | grave | muitoGrave
  deriving DecidableEq, Repr

def Gravidade.rank : Gravidade → Nat | .leve => 0 | .grave => 1 | .muitoGrave => 2

/-- Cap as a share of the previous year's turnover (milli-percent): 2 %, 5 %, 10 %.
Source: Lei 9/2013 [decreto] art. 32 n.ºs 2–4 (vigor 2013-01-28). -/
def capPctVolume : Gravidade → Nat | .leve => 2000 | .grave => 5000 | .muitoGrave => 10000

/-- Absolute caps in the first year of activity (cents): 150 000 €, 500 000 €, 1 000 000 €.
Source: Lei 9/2013 [decreto] art. 32 n.º 5 (vigor 2013-01-28). -/
def capPrimeiroAno : Gravidade → Nat | .leve => 15000000 | .grave => 50000000 | .muitoGrave => 100000000

/-- Caps for natural persons as a share of annual remuneration (milli-percent): 5 %, 20 %, 30 %.
Source: Lei 9/2013 [decreto] art. 32 n.º 6 (vigor 2013-01-28). -/
def capPctSingular : Gravidade → Nat | .leve => 5000 | .grave => 20000 | .muitoGrave => 30000

/-- Maximum fine (in units of 10⁻⁵ cent: base × milli-percent) for a legal person with turnover `v`
cents. Source: Lei 9/2013 [decreto] art. 32 n.ºs 2–4 (vigor 2013-01-28). -/
def coimaMax (g : Gravidade) (v : Nat) : Nat := v * capPctVolume g

theorem coimaMax_mono_gravity (g h : Gravidade) (v : Nat) (hg : g.rank ≤ h.rank) :
    coimaMax g v ≤ coimaMax h v ∧ capPrimeiroAno g ≤ capPrimeiroAno h ∧
    capPctSingular g ≤ capPctSingular h := by
  cases g <;> cases h <;> simp_all [coimaMax, capPctVolume, capPrimeiroAno, capPctSingular, Gravidade.rank] <;>
    exact Nat.mul_le_mul_left _ (by decide)

/-- Elevation up to the economic benefit, but by no more than one third of the maximum.
Source: Lei 9/2013 [decreto] art. 32 n.º 8 (vigor 2013-01-28). -/
def coimaMaxBeneficio (cap beneficio : Nat) : Nat := max cap (min beneficio (cap + cap / 3))

/-- Recidivism: "o montante das coimas a aplicar é elevado para o dobro".
Source: Lei 9/2013 [decreto] art. 31 n.º 4 (vigor 2013-01-28). -/
def reincidente (coima : Nat) : Nat := 2 * coima

/-- (Arithmetic illustration; the statement is close to definitional and the legal "conflict" is the
docstring's reading, not something the theorem decides.)
FINDING (art. 31.º n.º 4 vs art. 32.º n.ºs 2–4): read as doubling the concrete fine, recidivism breaks
the "não pode exceder" turnover cap whenever the base fine exceeds half the cap; read as capped, the
doubling is void for every base fine ≥ cap/2. The two provisions conflict unless the cap is read as
doubled too. -/
theorem reincidencia_conflict (cap c : Nat) :
    (cap < reincidente c ↔ cap < 2 * c) ∧ (2 * c ≥ cap → min (reincidente c) cap = cap) := by
  simp [reincidente]; omega

/-- Combined maximum for a recidivist with a large benefit: 2 × 4/3 of the cap (≈ 26,7 % of turnover for
"muito graves"). -/
theorem max_combined (cap b : Nat) : reincidente (coimaMaxBeneficio cap b) ≤ 2 * (cap + cap / 3) := by
  simp [reincidente, coimaMaxBeneficio]; omega

/-- Periodic penalty: ≤ 5 % of the average daily turnover per day of delay.
Source: Lei 9/2013 [decreto] art. 36 (vigor 2013-01-28). -/
def compulsoriaMax (v dias : Nat) : Nat := dias * (v * 5000)  -- in units of 10⁻⁵ cent × 365

/-- FINDING: accumulated over `d` days, the periodic penalty reaches the "muito grave" cap of 10 % of the
annual turnover exactly after 730 days (two years), whatever the turnover. ASSUMES the same turnover
`v` for both (art. 36.º uses the year before the ERSE decision imposing the penalty, art. 32.º n.º 2 the
year before the final conviction) and a 365-day year for "média diária". -/
theorem compulsoria_vs_cap (v d : Nat) (hv : 0 < v) :
    compulsoriaMax v d < 365 * coimaMax .muitoGrave v ↔ d < 730 := by
  simp only [compulsoriaMax, coimaMax, capPctVolume]
  constructor
  · intro h; apply Nat.lt_of_not_le; intro hd
    have : 730 * (v * 5000) ≤ d * (v * 5000) := Nat.mul_le_mul_right _ hd
    omega
  · intro h
    have : d * (v * 5000) < 730 * (v * 5000) := Nat.mul_lt_mul_of_pos_right h (by omega)
    omega

/-- Leniency reduction up to 50 %. Source: Lei 9/2013 [decreto] art. 40 n.º 1 (vigor 2013-01-28). -/
def coimaReduzida (c reducaoPct : Nat) (_h : reducaoPct ≤ 50) : Nat := c - c * reducaoPct / 100

theorem reduzida_ge_half (c r : Nat) (h : r ≤ 50) : c ≤ 2 * coimaReduzida c r h := by
  simp only [coimaReduzida]
  have : c * r / 100 ≤ c * 50 / 100 := Nat.div_le_div_right (Nat.mul_le_mul_left _ h)
  omega

/-- Limitation (months): procedure 3 years for "leves" (n.º 3 of art. 28.º), 5 otherwise; absolute
limit 5 / 7,5 years "ressalvado o tempo de suspensão", suspension ≤ 3 years; sanctions 5 years, 3 for
the cases of art. 32.º n.ºs 4 and 6 (leves and natural persons).
Source: Lei 9/2013 [decreto] art. 39 n.ºs 1, 2, 5, 6 (vigor 2013-01-28). -/
def prescProcedimento (g : Gravidade) : Nat := if g = .leve then 36 else 60
def prescAbsoluta (g : Gravidade) : Nat := if g = .leve then 60 else 90
def suspensaoMax : Nat := 36
def prescSancao (g : Gravidade) (singular : Bool) : Nat := if g = .leve || singular then 36 else 60

/-- FINDING: the absolute limit of art. 39.º n.º 6 follows the "ordinary + one half" pattern only for
graves / muito graves (5 → 7,5 years); for leves it is ordinary + two thirds (3 → 5 years). With the
maximum suspension the procedure can last up to 8 / 10,5 years. -/
theorem prescricao_structure (g : Gravidade) :
    (2 * prescAbsoluta g = 3 * prescProcedimento g ↔ g ≠ .leve) ∧
    prescAbsoluta g + suspensaoMax = (if g = .leve then 96 else 126) := by
  cases g <;> decide

/-- FINDING: for natural persons the *sanction* of a "muito grave" or "grave" infringement prescribes in
3 years, while the *procedure* for it prescribes in 5 — the prescription period of the sanction is shorter
than that of the procedure that imposes it, unlike for legal persons (the two periods run from different
events: the facts, art. 39.º n.º 1, vs the final decision, n.º 2). -/
theorem singular_sancao_shorter (g : Gravidade) :
    prescSancao g true < prescProcedimento g ↔ g ≠ .leve := by
  cases g <;> decide

/-- Default procedural deadline: 10 business days, extensible once by an equal period.
Source: Lei 9/2013 [decreto] art. 6 n.ºs 1, 3 (vigor 2013-01-28). -/
def prazoSupletivo (prorrogado : Bool) : Nat := if prorrogado then 20 else 10

/-! ## 10. Life cycle of the injection-capacity guarantee (art. 13.º × arts. 14.º, 22.º, 38.º, 55.º, 58.º) -/

/-- Minimum duration (months) of the guarantee: 30 months in the general-access modality (n.º 3 a)),
2 years for the guarantee lodged with the licence request in the agreement modality (n.º 10).
Source: DL 15/2022 [decreto] art. 13 n.ºs 3 a), 10 (vigor 2024-12-18). -/
def prazoMinCaucaoAcessoGeral : Nat := 30
def prazoMinCaucaoAcordoLP : Nat := 24

/-- FINDING: the 30-month minimum duration of the general-access guarantee (lodged before the title is
issued) covers the whole art. 14.º chain request-LP / issue-LP / issue-LE (n.ºs 1–3) exactly when the
project is not subject to AIA, or is in a ZAER (6+12+12 = 30, 12+6+12 = 30); an AIA project outside ZAER
(12+12+12 = 36) needs at least 6 months of extension of the guarantee. This ignores the title phase
between lodging and issue; see `caucao30_com_fase_TRC`. -/
theorem caucao30_cobre_fases (aia zaer : Bool) :
    somaFases true aia zaer ≤ prazoMinCaucaoAcessoGeral ↔ (aia = false ∨ zaer = true) := by
  cases aia <;> cases zaer <;> decide

/-- Correction to `caucao30_cobre_fases`: the 30 months run from the lodging of the guarantee (art. 13.º
n.º 4, before the title), while art. 14.º n.º 1 counts from the *issue* of the title. The title phase after
lodging takes at least 5 + 45 + 10 = 60 business days (art. 19.º n.ºs 10, 14), i.e. more than 2 months.
For any title phase `t` of 1–6 whole months, the 30-month minimum covers the phase maxima only for a
ZAER project without AIA. -/
theorem caucao30_com_fase_TRC (aia zaer : Bool) (t : Nat) (ht : 1 ≤ t) (ht2 : t ≤ 6) :
    somaFases true aia zaer + t ≤ prazoMinCaucaoAcessoGeral ↔ (aia = false ∧ zaer = true) := by
  cases aia <;> cases zaer <;>
    simp [somaFases, prazoPedidoLP, prazoEmissaoLP, prazoEmissaoLE, prazoMinCaucaoAcessoGeral] <;> omega

/-- FINDING: the 2-year guarantee of n.º 10 (lodged with the LP request) is exactly the LP + LE issue
deadlines outside ZAER (12 + 12), with 6 months to spare in ZAER — n.º 10 was sized on art. 14.º n.ºs 2–3. -/
theorem caucao24_cobre_fases (zaer : Bool) :
    somaFases false false zaer ≤ prazoMinCaucaoAcordoLP ∧
    (somaFases false false zaer = prazoMinCaucaoAcordoLP ↔ zaer = false) := by
  cases zaer <;> decide

/-- Stages of a licensed project relevant to the guarantee. -/
inductive Fase | pedidoTRC | comTRC | comLP | comLE
  deriving DecidableEq, Repr

def Fase.rank : Fase → Nat | .pedidoTRC => 0 | .comTRC => 1 | .comLP => 2 | .comLE => 3

/-- Amount of the guarantee still held at each stage: the initial value `c` until the LP (n.º 9), reduced
by one third with the LP (n.º 15), fully released with the LE (n.º 18).
Source: DL 15/2022 [decreto] art. 13 n.ºs 9, 15, 18 (vigor 2024-12-18). -/
def caucaoDetida (c : Nat) : Fase → Nat
  | .pedidoTRC => c | .comTRC => c | .comLP => caucaoAposLP c | .comLE => 0

/-- Amount lost when the production licence expires under art. 38.º n.º 1 a), d) or e) ("implica a perda da
caução prestada"): whatever is still held. Source: DL 15/2022 [decreto] art. 38 n.º 2 (vigor 1900-01-01). -/
def perdaCaducidade (c : Nat) (f : Fase) : Nat := caucaoDetida c f

/-- The guarantee held never increases along the procedure. -/
theorem caucaoDetida_antitone (c : Nat) (f g : Fase) (h : f.rank ≤ g.rank) :
    caucaoDetida c g ≤ caucaoDetida c f := by
  cases f <;> cases g <;> simp_all [Fase.rank, caucaoDetida, caucaoAposLP] <;> omega

/-- FINDING (arts. 38.º n.º 2 × 13.º n.º 18): the "perda da caução" on renunciation of the licence (38.º
n.º 1 d)–e)) only bites before the operating licence: once the LE is issued the guarantee has already been
fully released, so renouncing an operating plant costs nothing, whatever its size. Before the LE the loss is
at least two thirds of the initial guarantee. -/
theorem renuncia_apos_LE_gratuita (c : Nat) : perdaCaducidade c .comLE = 0 := rfl

theorem renuncia_antes_LE (c : Nat) (f : Fase) (h : f ≠ .comLE) :
    2 * c ≤ 3 * perdaCaducidade c f := by
  cases f <;> simp_all [perdaCaducidade, caucaoDetida, caucaoAposLP] <;> omega

/-- Outcome of a guarantee when the applicant refuses the grid-works budget after DGEG mediation:
n.º 7 b) ii) makes 50 % revert to the CIEG; n.º 8 e) orders "o valor, total ou parcial, da caução" to be
returned. Reading `total`: the whole guarantee is returned; reading `parcial`: only the non-reverted part.
Source: DL 15/2022 [decreto] art. 13 n.ºs 7 b) ii), 8 e) (vigor 2024-12-18). -/
def destinoRecusaOrcamento (total : Bool) (c : Nat) : Nat × Nat :=
  (reversaoParcial c, if total then c else c - reversaoParcial c)

/-- FINDING: only the "parcial" reading of n.º 8 e) is coherent with n.º 7 b) ii): under the "total"
reading the reverted + returned amounts exceed the guarantee for every guarantee of at least 2 cents;
under the "parcial" reading they always add up to it exactly. -/
theorem recusa_orcamento_coerente (c : Nat) :
    ((destinoRecusaOrcamento false c).1 + (destinoRecusaOrcamento false c).2 = c) ∧
    (2 ≤ c → c < (destinoRecusaOrcamento true c).1 + (destinoRecusaOrcamento true c).2) := by
  simp [destinoRecusaOrcamento, reversaoParcial]; omega

/-- Day on which the guarantee must be returned when a competitive procedure covering the injection point
is decided: art. 13.º n.º 8 b), 5 days after the caducity (which art. 22.º n.º 10 makes immediate on the
decision `d`); art. 22.º n.º 10, 10 days after the opening `o` of the procedure. Days as ordinals.
Source: DL 15/2022 [decreto] art. 13 n.º 8 b) (vigor 2024-12-18), art. 22 n.º 10 (vigor 1900-01-01). -/
def devolucao13 (d : Nat) : Nat := d + 5
def devolucao22 (o : Nat) : Nat := o + 10

/-- FINDING (conflicting return deadlines for the same event): since the decision precedes (or coincides
with) the opening, complying with art. 13.º n.º 8 b) always complies with art. 22.º n.º 10, which is never
binding; conversely, a return on the last day allowed by art. 22.º n.º 10 always violates art. 13.º when
the opening is less than 5 days after the decision. -/
theorem devolucao_13_mais_estrita (d o r : Nat) (h : d ≤ o) :
    (r ≤ devolucao13 d → r ≤ devolucao22 o) ∧
    (o < d + 5 → devolucao13 d < devolucao22 o) := by
  simp [devolucao13, devolucao22]; omega

/-- Registration guarantee: lodged 5 days after validation (art. 13.º n.º 12), released 5 days after the
registration proof (art. 55.º n.º 5); the registration expires if the certificate is not requested within
9 months (18 for hydro) of the proof (art. 58.º n.º 2 b)). Days counted from the proof (`0`).
Source: DL 15/2022 [decreto] art. 55 n.º 5 (vigor 2026-08-28), art. 58 n.º 2 b) (vigor 2024-12-18). -/
def libertacaoCaucaoRegisto : Nat := 5
def caducidadeRegistoMesesMin (hidro : Bool) : Nat := if hidro then 18 else 9

/-- FINDING (narrow): "aplicando-se o procedimento previsto no presente artigo para a licença de produção"
(13.º n.º 12) cannot usefully import the forfeiture of n.ºs 11 a) / 16 (failure to obtain the operating
title / start operating in time): the registration guarantee is released 5 days after the proof, while
the caducity of art. 58.º n.º 2 b) (no certificate request) comes ≥ 9 calendar months, i.e. ≥ 273 days,
after the proof (`nove_meses_ge_273`, every proof date in 2025–2028, CC art. 279.º c) month arithmetic).
NOT covered: caducity under art. 58.º n.º 2 a) (unpaid fees) or forfeiture analogous to n.º 7 a) can
arise *before* the proof, while the guarantee is still held — so the imported forfeiture rules are not
void across the board. The theorem itself only compares the constants. -/
theorem registo_caucao_libertada_antes (hidro : Bool) :
    libertacaoCaucaoRegisto < 273 ∧ 9 ≤ caducidadeRegistoMesesMin hidro := by
  cases hidro <;> decide

-- `decide` goes through 1461 days; without the option: maximum recursion depth reached.
set_option maxRecDepth 200000 in
theorem nove_meses_ge_273 :
    ∀ n, n < 1461 →
      273 ≤ (addMonths (Date.ofDays (Date.toDays ⟨2025, 1, 1⟩ + n)) 9).toDays -
              (Date.ofDays (Date.toDays ⟨2025, 1, 1⟩ + n)).toDays := by
  decide

/-! ## 11. Registration: the RNT/global-manager window and halving (art. 55.º n.ºs 1 e), 12 a)) -/

/-- Window (days) left to the RNT operator and the global manager: they must answer "com a antecedência
mínima de 10 dias do termo do prazo para a pronúncia do ORD" (20 days). For solar ≤ 100 kW n.º 12 a) halves
"os prazos referidos nos n.ºs 1, …"; `halveAntecedencia` says whether the 10-day notice is one of them.
Source: DL 15/2022 [decreto] art. 55 n.ºs 1 e), 12 a) (vigor 2026-08-28). -/
def janelaRNT (halved halveAntecedencia : Bool) : Nat :=
  let prazoORD := if halved then 20 / 2 else 20
  let antecedencia := if halved && halveAntecedencia then 10 / 2 else 10
  prazoORD - antecedencia

/-- FINDING: if the 10-day notice is not itself halved, the halved procedure leaves the RNT operator and the
global manager a window of 0 days (10 − 10) — they would have to answer on the day the request is
validated; the notice must be read as halved too (window 5). Unhalved, the window is 10 days. -/
theorem janelaRNT_zero_iff (h a : Bool) : janelaRNT h a = 0 ↔ (h = true ∧ a = false) := by
  cases h <;> cases a <;> decide

/-! ## 12. Operating licence and transfer chains (arts. 33.º, 34.º, 36.º, 14.º n.º 3 c)) -/

/-- Business days from the request for inspection to the LE decision: inspection within 30 (34.º n.º 2),
report within 5 (n.º 7), optionally a complaint decided in 20 (n.º 9) and/or a second inspection with
"todos os prazos" halved (n.º 11: 15 + ⌈5/2⌉), decision 10 days after the report (33.º n.º 5). The time
given to carry out corrective measures (fixed in the report) is excluded.
Source: DL 15/2022 [decreto] art. 33 n.º 5 (vigor 2026-08-28), art. 34 n.ºs 2, 7, 9, 11 (vigor 1900-01-01). -/
def cadeiaLE (reclamacao segunda : Bool) : Nat :=
  30 + 5 + (if reclamacao then 20 else 0) + (if segunda then 15 + metadeCeil 5 else 0) + 10

/-- LE deadline for renewable self-consumption, with tacit approval: 90 days.
Source: DL 15/2022 [decreto] art. 14 n.º 3 c) (vigor 2026-08-28). -/
def prazoLEAutoconsumo : Nat := 90

/-- FINDING: counted in business days the whole LE chain (≤ 83 days, with complaint and second inspection)
fits the 90-day tacit-approval deadline of art. 14.º n.º 3 c). If those 90 days are calendar days, the paths
without a complaint fit (≤ 89 calendar days without holidays), but with a complaint (assumed lodged on the
day the report is notified) and an inspection request made on a business day (`w < 5`) the chain overruns
them (≥ 91), and with complaint and second inspection it always does (≥ 115) — so the tacit LE can then
arise while the inspection procedure is still running. MODELLING CHOICES: the 90 days are counted from the
inspection request (n.º 3 c) counts from the grant of the production licence, which is earlier, so this
understates the overrun); complaint filing time and the corrective-measures period are excluded; the
second inspection's 5-day report is rounded up (`metadeCeil`). -/
theorem cadeiaLE_business_fits (r s : Bool) : cadeiaLE r s ≤ prazoLEAutoconsumo := by
  cases r <;> cases s <;> decide

theorem cadeiaLE_calendar :
    (∀ s, ∀ w, w < 7 → span w (cadeiaLE false s) ≤ 89) ∧
    (∀ w, w < 5 → prazoLEAutoconsumo < span w (cadeiaLE true false)) ∧
    (∀ w, w < 7 → 115 ≤ span w (cadeiaLE true true)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro s; cases s <;> decide
  · decide
  · decide

/-- Transfer of the production licence: decision in 15 days, one request for elements suspending it for at
most 30. Source: DL 15/2022 [decreto] art. 36 n.º 4 (vigor 1900-01-01). -/
def prazoTransmissaoLP (suspensao : Nat) : Nat := 15 + min suspensao 30

theorem transmissaoLP_bounds (s : Nat) : 15 ≤ prazoTransmissaoLP s ∧ prazoTransmissaoLP s ≤ 45 := by
  simp [prazoTransmissaoLP]; omega

/-! ## 13. Prior communication: tacit attribution of injection capacity (art. 59.º n.ºs 5–7) -/

/-- Day (from DGEG's request to the ORD) on which capacity is attributed, given the day `r` of the ORD's
reply (if any). The ORD has 60 days to reply (n.º 6); DGEG attributes "decorridos 30 dias sem que tenha
havido pronúncia" (n.º 7). Reading `cedo`: the 30 days run from the request; reading `tarde`: they run
after the 60-day deadline of n.º 6.
Source: DL 15/2022 [decreto] art. 59 n.ºs 5–7 (vigor 2026-08-28). -/
def silencio (cedo : Bool) : Nat := if cedo then 30 else 60 + 30

def atribuicao59 (cedo : Bool) (r : Option Nat) : Nat :=
  match r with
  | some d => if d ≤ silencio cedo then d else silencio cedo
  | none => silencio cedo

/-- The ORD reply is taken into account iff it arrives before the silence period expires. -/
def respostaRelevante (cedo : Bool) (d : Nat) : Bool := decide (d ≤ silencio cedo)

/-- FINDING: under the "cedo" reading every reply the ORD gives on days 31–60 — on time under n.º 6 — is
ignored (capacity has already been attributed by silence); only the "tarde" reading gives effect to every
timely reply. -/
theorem cedo_ignora_respostas_tempestivas (d : Nat) (h : d ≤ 60) :
    (respostaRelevante true d = false ↔ 30 < d) ∧ respostaRelevante false d = true := by
  simp [respostaRelevante, silencio]; omega

/-- From the proof of communication, the DGEG request comes within 30 days (n.º 5); attribution therefore
comes at most 60 (cedo) or 120 (tarde) days after the proof, and is monotone in the reply day. -/
theorem atribuicao59_bound (cedo : Bool) (pedido : Nat) (h : pedido ≤ 30) (r : Option Nat) :
    pedido + atribuicao59 cedo r ≤ (if cedo then 60 else 120) := by
  cases cedo <;> cases r <;> simp [atribuicao59, silencio] <;> (try split) <;> omega

/-! ## 14. Connection information vs the licence-request deadline (art. 54.º n.ºs 8–9 × art. 14.º n.º 1) -/

/-- Worst case (days after the title) for the connection information: request within 60 days of the title
(n.º 8), answer within 90 or 120 days (n.º 9 a)–b)).
Source: DL 15/2022 [decreto] art. 54 n.ºs 8, 9 a)–b) (vigor 1900-01-01). -/
def infoLigacaoMax (reforco : Bool) : Nat := 60 + (if reforco then 120 else 90)

-- `decide` goes through 1461 days; without the option: maximum recursion depth reached.
set_option maxRecDepth 200000 in
/-- FINDING: in calendar days the connection information always arrives before the 6-month deadline to
request the production licence (art. 14.º n.º 1, no AIA): 6 calendar months are ≥ 181 days for every title
issued in 2025–2028 and the worst case is 180 days — a margin of one day, reached for titles issued on
31 August (`margem_um_dia`). Read as CPA business days (they are deadlines in an administrative procedure),
180 days always exceed six months, so a diligent applicant may have to request the licence blind. -/
theorem seis_meses_ge_181 :
    ∀ n, n < 1461 →
      181 ≤ (addMonths (Date.ofDays (Date.toDays ⟨2025, 1, 1⟩ + n)) 6).toDays -
              (Date.ofDays (Date.toDays ⟨2025, 1, 1⟩ + n)).toDays := by
  decide

theorem infoLigacao_calendar (r : Bool) : infoLigacaoMax r < 181 := by cases r <;> decide

theorem margem_um_dia :
    (addMonths ⟨2025, 8, 31⟩ 6).toDays - (Date.toDays ⟨2025, 8, 31⟩) = infoLigacaoMax true + 1 := by
  simp [addMonths, Date.toDays, Date.daysInMonth, Date.isLeap, infoLigacaoMax]

-- `decide` counts 180 business days one by one; without the option: maximum recursion
-- depth reached.
set_option maxRecDepth 20000 in
theorem infoLigacao_business_exceeds : ∀ w, w < 7 → 184 < span w (infoLigacaoMax true) := by decide

/-! ## 15. Social tariff: income threshold (art. 196.º n.º 4) -/

/-- Base annual income threshold: 6 272,64 €. Source: DL 15/2022 [decreto] art. 196 n.º 4 (vigor 2023-01-01). -/
def baseTarifaSocial : Nat := 627264

/-- Threshold for a household with `k` members without income (including the client): + 50 % per member,
"até um máximo de 10". Source: DL 15/2022 [decreto] art. 196 n.º 4 (vigor 2023-01-01). -/
def limiarTarifaSocial (k : Nat) : Nat := baseTarifaSocial + baseTarifaSocial * min k 10 / 2

def vulneravel (rendimento k : Nat) : Bool := decide (rendimento ≤ limiarTarifaSocial k)

/-- The 50 % increments are always whole cents (the base is even): the statute needs no rounding rule. -/
theorem limiar_exato (k : Nat) : 2 * limiarTarifaSocial k = baseTarifaSocial * (2 + min k 10) := by
  simp only [limiarTarifaSocial, baseTarifaSocial]
  have : (627264 * min k 10) % 2 = 0 := by omega
  omega

theorem limiar_mono (k l : Nat) (h : k ≤ l) : limiarTarifaSocial k ≤ limiarTarifaSocial l := by
  simp only [limiarTarifaSocial, baseTarifaSocial]; omega

theorem limiar_max (k : Nat) : limiarTarifaSocial k ≤ 6 * baseTarifaSocial := by
  simp only [limiarTarifaSocial, baseTarifaSocial]; omega

/-- FINDING (cliff): when one of `k ≥ 1` (≤ 10) non-earning members starts earning `e > 0` cents, the
threshold falls by exactly 3 136,32 € while household income rises by `e`; eligibility is lost iff the new
income exceeds the lower threshold — so a single cent of income can remove the social tariff from a
household that was up to 3 136,32 € below the limit. Above 10 non-earning members the drop is 0. -/
theorem limiar_cliff (k : Nat) (hk : 1 ≤ k) (hk2 : k ≤ 10) :
    limiarTarifaSocial k = limiarTarifaSocial (k - 1) + 313632 := by
  simp only [limiarTarifaSocial, baseTarifaSocial]; omega

theorem cliff_um_centimo (k : Nat) (hk : 1 ≤ k) (hk2 : k ≤ 10) :
    vulneravel (limiarTarifaSocial (k - 1)) k = true ∧
    vulneravel (limiarTarifaSocial (k - 1) + 1) (k - 1) = false := by
  have := limiar_cliff k hk hk2
  simp [vulneravel]; omega

theorem limiar_flat_above_10 (k : Nat) (hk : 10 ≤ k) : limiarTarifaSocial (k + 1) = limiarTarifaSocial k := by
  simp only [limiarTarifaSocial, baseTarifaSocial]; omega

/-! ## 16. Price-crisis measures and revenue of fees (arts. 101.º-A, 275.º) -/

/-- Consumption covered by crisis prices: SMEs at most 70 % of the homologous consumption (n.º 2 b)),
households at most 80 % of the median BTN consumption (n.º 3 a)) when below cost. Quantities in kWh.
Source: DL 15/2022 [decreto] art. 101-A n.ºs 2 b), 3 a) (vigor 2026-08-28). -/
def coberturaPME (consumo homologo : Nat) : Nat := min consumo (homologo * 70 / 100)
def coberturaDomestico (consumo mediana : Nat) : Nat := min consumo (mediana * 80 / 100)

/-- An SME whose consumption does not drop keeps at least 30 % of it at market price; the cover is monotone
in both arguments, so reducing consumption never increases the price-protected quantity. -/
theorem coberturaPME_props (c c' h : Nat) (hc : c ≤ c') :
    coberturaPME c h ≤ coberturaPME c' h ∧ (h ≤ c → 30 * c ≤ 100 * (c - coberturaPME c h)) := by
  simp only [coberturaPME]; constructor <;> omega

/-- Fees other than registration: 60 % to the State, 40 % to the licensing entity (floor of the State
share; the entity gets the rest). Source: DL 15/2022 [decreto] art. 275 n.º 3 (vigor 2026-08-28). -/
def receitaEstado (t : Nat) : Nat := t * 60 / 100
def receitaEntidade (t : Nat) : Nat := t - receitaEstado t

theorem receitas_split (t : Nat) :
    receitaEstado t + receitaEntidade t = t ∧ 40 * t ≤ 100 * receitaEntidade t ∧
    100 * receitaEntidade t < 40 * t + 100 := by
  simp only [receitaEntidade, receitaEstado]; omega

end Law.Energia.SEN
