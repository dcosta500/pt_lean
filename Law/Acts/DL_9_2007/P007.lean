import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Counting

/-!
# DL 9/2007 (Regulamento Geral do Ruído): limits, licensing of noisy activities, sanctions

## Articles formalized (source: `DL 9/2007`, text in `data/dre.sqlite3`)
* `[decreto]` art. 4 (adaptation of existing noise maps by 2007-12-31), art. 7 (entry into force: 1st business
  day of the month after publication; transport infrastructures 180 days after publication).
* `[anexo]` (the Regulamento) art. 3 (numeric definitions: large transport infrastructures, reference periods,
  weights of L(den)), art. 7 (noise maps / acoustic data reports per plan type, 4 m height, strategic maps),
  art. 8 (municipal noise-reduction plans, 2-year deadline, priority above +5 dB, agglomerations), art. 10
  (biennial report), art. 11 (exposure limits, transitional limits, isolated receptors, measurement points,
  −5 dB municipal option), art. 12 (licensing interdiction and its exception), art. 13 (permanent noisy
  activities: limits + incomodidade criterion 5/4/3 dB, exemption ≤ 45 / ≤ 27 dB(A), who reinforces insulation),
  art. 14 (temporary noisy activities: forbidden times), art. 15 (licença especial de ruído: 15 business days,
  tacit grant, 60/55 dB(A) limits above one month, exemptions, dispensations), art. 16 (works inside buildings),
  art. 19 (transport infrastructures: 2008-03-31 deadline, receptor-side measures, who pays, 43 000 movements),
  art. 20 (night ban 0–6 h at airports), art. 21 (other sources), art. 22 (vehicles: livrete + 5 dB(A)),
  art. 24 (neighbourhood noise orders by time of day), art. 25 (caução: return and order of use), art. 27
  (precautionary measures: hearing ≥ 3 days), art. 28 (classification of offences, negligence/tentativa,
  publicity), art. 34 (accredited entities, 4-year transition).

## Modelling choices and readings
* Sound levels in **tenths of dB(A)** (`Nat`/`Int`), so 65 dB(A) = `650`; distances/heights in **cm**; time of
  day in **minutes** since 0:00 (`< 1440`); days are `Law.Date.toDays` numbers; calendars are
  `Law.Prazos.Cal` (any calendar; `pt` for the national one).
* Every "não superior a"/"não … exceder" limit is `≤`; "superior a" thresholds are strict `>`.
  "Entre as 20 e as 8 horas" / "entre as 8 e as 20 horas" are read as the half-open windows `[20 h, 8 h)` and
  `[8 h, 20 h)`, so 20:00 belongs to the night side in both arts. 14 and 16 (the text does not settle the
  boundary minute).
* Art. 3 j) (L(den)) is a logarithmic sum; core Lean has no reals, so only its weights (13 / 3 / 8 hours)
  and penalties (0 / +5 / +10 dB) are encoded and checked against the periods of art. 3 p). The DB text of
  the formula has unbalanced parentheses in the evening term ("10(elevado a (L(índice e) + 5)/10)"): a DB
  artefact, read as 10^((Le+5)/10).
* Art. 3 e): "a média dos três últimos anos" > 50 000 is tested as `a + b + c > 150 000` (exact).
  Density "> 2500 habitantes/km²" (arts. 7 n.º 6, 8 n.º 4) is tested with the area in hectares:
  `pop × 100 > 2500 × ha`.
* Art. 11 n.º 1: where a zone fits several of c)–e), the text does not rank them; the class is an input.
* "Superiores em 3 dB aos valores" of the RRAE (arts. 12 n.º 7 b), 19 n.º 4) is read as `≥ ref + 3 dB`;
  the RRAE reference value (DL 129/2002, not in this batch) is a parameter.
* Art. 13 n.º 3 / 19 n.º 5 ("titular da autorização ou licença mais recente"): ties are not settled by the
  text; a tie is assigned to the receptor here (marked in the docstring).
* Art. 15 n.º 2 "antecedência mínima de 15 dias úteis": read as at least 15 business days strictly between
  the request day and the start day (`addC biz r 15 < s`). "Período superior a um mês": end later than the
  same day of the next month (`Law.Prazos.addMonths`).
* Art. 15 n.º 3 cites "alíneas a) e b) do artigo 2.º do presente decreto-lei"; decreto art. 2 (amendment of
  DL 310/2002) has no such operations, while Regulamento art. 2 n.º 1 a)–b) lists construction works and
  "obras de construção civil". Since the Regulamento "faz parte integrante" of the decreto-lei (decreto art. 1),
  we read the citation as Regulamento art. 2 n.º 1 a)–b) (input flag `urbanOp`). Note, not a finding.
* Art. 34 n.º 3 does not say from when the four years run; read from the Regulamento's entry into force
  (decreto art. 7 n.º 1: 2007-02-01).
* Art. 28 classes refer to the frames of Lei 50/2006 art. 22 (`Law.Coimas.Ambiente.t15`, not redefined).

## Findings
* `art28_n3_readingDolo_iff_sing`, `art28_n3_readingNeg_never`: depends on the reading. DL 9/2007
  [anexo] art. 28 n.º 3: «A negligência e a tentativa são puníveis, sendo nesse caso reduzido para
  metade os limites mínimos e máximos das coimas referidos no presente Regulamento». The Regulamento
  fixes no amounts: the frames are in Lei 50/2006 art. 22, which already has a separate, lower one
  for negligence. The act does not say what is halved. Four readings:
  - D, the dolo frame: it equals the art. 22 negligence frame for natural persons; for legal persons
    it gives 3 000–18 000 € (leve) and 18 000–108 000 € (grave) instead of 2 000–18 000 € and
    12 000–72 000 €;
  - N, the negligence frame: a double reduction, different from art. 22 in every cell;
  - «nesse caso» covers only the tentativa, as in Lei 50/2006 art. 10: negligence keeps the art. 22
    frame;
  - the reduction has no object, because the Regulamento sets no limits: art. 22 alone applies.
  The theorems compare D and N. In the last two readings negligence has the art. 22 frame.

## Notes (not findings)
* `art28_tentativa_leve_extends`: art. 28 n.º 3 makes tentativa punishable also for the leves of n.º 1, which
  Lei 50/2006 art. 10 limits to graves/muito graves (special rule extending the general one).
* `art19_n4_only_plain_sensitive`: art. 19 n.º 4's receptor-side exception requires residual noise not above
  the art. 11 n.º 1 **b)** limits + 5 dB(A); in zones classed a), c), d) or e) any violation of the applicable
  limit already exceeds that bound, so the exception can only ever be used in plain sensitive zones (b).
* `art14a_iff_not_art16`: the forbidden times of art. 14 a) near dwellings are exactly the complement of the
  window in which art. 16 allows works inside buildings.
* `art24_split_eq_nocturno`: art. 24's 23–7 h split coincides with the período nocturno of art. 3 p).
* `art15_municipal_stricter`: a one-day municipal event (n.º 7 a)) is bound by the 60/55 dB(A) limits while a
  licensed private event of up to one month is not (n.º 5 binds only above one month). Policy, not a defect.
* `art12_exception_a_uncapped`: the art. 12 n.º 7 a) exception (zone under a noise-reduction plan) has no cap
  on the excess, unlike b). Policy, not a defect.

## Left out
Annex I (incomodidade corrections) and Annex II (two/three-wheel vehicle limits) are not in this batch: the
incomodidade difference and the Annex II limit are inputs. Organisational parts (art. 7 n.º 4 information,
art. 8 n.ºs 3 and 5 approval/consultation, art. 13 n.ºs 6–9 and art. 19 n.ºs 7–9 verification procedure,
art. 20 n.ºs 3–4 content of the portaria / ICAO certification, art. 22 n.º 3, art. 34 n.º 2 notification)
are named only where they gate a decision.
-/

namespace Law.Acts.DL_9_2007.P007

open Law
open Law.Prazos (Cal addC roll addMonths wd D)
open Law.Coimas.Ambiente (Grav Who Cul Frame t15)

/-! ## Decreto, art. 7 — entry into force; art. 4 — transitional regime -/

/-- Publication date of DL 9/2007 (Diário da República n.º 12/2007, Série I de 2007-01-17, header of every
article shown by the DB). -/
def publicacao : Date := ⟨2007, 1, 17⟩

/-- First day of the month following the month of `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: DL 9/2007 [decreto] art. 7 n.º 1 (vigor 1900-01-01). "entra em vigor no 1.º dia útil do mês
seguinte ao da sua publicação": first business day (calendar `C`) from the 1st of the next month. -/
def entradaVigor (C : Cal) (pub : Date) : Nat := roll C.biz (firstOfNextMonth pub).toDays

/-- Source: DL 9/2007 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Applicable to transport infrastructures
"a partir do prazo de 180 dias após a data da sua publicação" (calendar days, start day excluded). -/
def aplicacaoTransportes (pub : Date) : Nat := pub.toDays + 180

/-- In the national calendar the Regulamento entered into force on 2007-02-01 (a Thursday). -/
theorem entradaVigor_pt : entradaVigor Law.Prazos.pt publicacao = D 2007 2 1 := by decide

/-- Transport infrastructures: 2007-07-16, five and a half months after general entry into force. -/
theorem aplicacaoTransportes_date : aplicacaoTransportes publicacao = D 2007 7 16 := by decide

/-- Source: DL 9/2007 [decreto] art. 4 (vigor 2007-08-06). Municipalities that had noise maps at the date of
publication must adapt them (Regulamento art. 7) "até 31 de Dezembro de 2007". `adaptedOn = none`: not adapted. -/
def art4Prazo : Date := ⟨2007, 12, 31⟩

def art4Cumpre (hadMapAtPublication : Bool) (adaptedOn : Option Date) : Bool :=
  !hadMapAtPublication ||
    match adaptedOn with
    | some t => decide (t ≤ art4Prazo)
    | none => false

/-! ## Anexo, art. 3 — definitions with numbers -/

/-- Source: DL 9/2007 [anexo] art. 3 e) (vigor 1900-01-01). Large air-transport infrastructure: civil airport
identified by INAC with traffic "superior a 50000 movimentos por ano" of subsonic jet aircraft, on the
average of the three preceding years (movement = landing or take-off). -/
def grandeAerea (identifiedByINAC : Bool) (y1 y2 y3 : Nat) : Bool :=
  identifiedByINAC && decide (y1 + y2 + y3 > 3 * 50000)

/-- Source: DL 9/2007 [anexo] art. 3 f) (vigor 1900-01-01). Large rail infrastructure: "mais de 30000
passagens de comboios por ano", identified by the rail institute. -/
def grandeFerroviaria (identified : Bool) (passagens : Nat) : Bool := identified && decide (passagens > 30000)

/-- Source: DL 9/2007 [anexo] art. 3 g) (vigor 1900-01-01). Large road infrastructure: "mais de três milhões
de passagens de veículos por ano", identified by Estradas de Portugal. -/
def grandeRodoviaria (identified : Bool) (passagens : Nat) : Bool := identified && decide (passagens > 3000000)

/-- Reference periods. -/
inductive Periodo | diurno | entardecer | nocturno deriving DecidableEq, Repr

/-- Source: DL 9/2007 [anexo] art. 3 p) (vigor 1900-01-01). «i) Período diurno - das 7 às 20
horas; ii) Período do entardecer - das 20 às 23 horas; iii) Período nocturno - das 23 às 7 horas»
(minute of day `m < 1440`). -/
def periodo (m : Nat) : Periodo :=
  if 420 ≤ m ∧ m < 1200 then .diurno else if 1200 ≤ m ∧ m < 1380 then .entardecer else .nocturno

/-- Length of each period in hours, per art. 3 p). -/
def horasPeriodo : Periodo → Nat | .diurno => 13 | .entardecer => 3 | .nocturno => 8

/-- Source: DL 9/2007 [anexo] art. 3 j) (vigor 1900-01-01). Weights and penalties (dB) of L(den):
"(1/24) [13 x 10^(Ld/10) + 3 x 10^((Le + 5)/10) + 8 x 10^((Ln + 10)/10)]". -/
def ldenPeso : Periodo → Nat | .diurno => 13 | .entardecer => 3 | .nocturno => 8
def ldenPenalidade : Periodo → Nat | .diurno => 0 | .entardecer => 5 | .nocturno => 10

/-- The L(den) weights are exactly the period lengths of art. 3 p) and add up to the 1/24 normaliser
(the Portuguese 13/3/8 split, not the 12/4/8 default of the directive). -/
theorem lden_weights_match_periods :
    (∀ p, ldenPeso p = horasPeriodo p) ∧ ldenPeso .diurno + ldenPeso .entardecer + ldenPeso .nocturno = 24 ∧
    (List.range 1440).countP (fun m => periodo m == .diurno) = 13 * 60 ∧
    (List.range 1440).countP (fun m => periodo m == .entardecer) = 3 * 60 ∧
    (List.range 1440).countP (fun m => periodo m == .nocturno) = 8 * 60 := by
  refine ⟨fun p => by cases p <;> rfl, rfl, ?_, ?_, ?_⟩ <;> decide +kernel

/-! ## Anexo, art. 7 — noise maps -/

inductive Plano | pdm | pu | pp deriving DecidableEq, Repr

/-- What art. 7 requires for a plan. -/
inductive Exig | mapa | relatorioOuMapa | nada deriving DecidableEq, Repr

/-- Source: DL 9/2007 [anexo] art. 7 n.ºs 1–3 (vigor 1900-01-01). PDM and PU need a noise map (n.º 1); PP
an acoustic data report, maps optional (n.º 2); PU and PP of exclusively industrial zones are excepted (n.º 3). -/
def art7Exig (p : Plano) (exclusivamenteIndustrial : Bool) : Exig :=
  match p with
  | .pdm => .mapa
  | .pu => if exclusivamenteIndustrial then .nada else .mapa
  | .pp => if exclusivamenteIndustrial then .nada else .relatorioOuMapa

/-- Source: DL 9/2007 [anexo] art. 7 n.º 5 (vigor 1900-01-01). Maps for L(den) and L(n) "reportados a uma
altura de 4 m acima do solo" (cm). -/
def alturaMapaCm : Nat := 400

/-- Source: DL 9/2007 [anexo] art. 7 n.º 6 (vigor 1900-01-01) and art. 8 n.º 4 (vigor 1900-01-01).
Agglomeration: "população residente superior a 100000 habitantes e uma densidade populacional superior a
2500 habitantes/km2" (area in hectares: density > 2500/km² ⇔ pop × 100 > 2500 × ha). Such municipalities
make strategic maps (art. 7 n.º 6) and action plans (art. 8 n.º 4) under DL 146/2006. -/
def aglomeracao (pop areaHa : Nat) : Bool := decide (pop > 100000) && decide (pop * 100 > 2500 * areaHa)

/-- The PDM exception of n.º 3 does not exist: a PDM always needs a map, even for industrial zones. -/
theorem art7_pdm_always (i : Bool) : art7Exig .pdm i = .mapa := rfl

/-! ## Anexo, art. 11 — exposure limits -/

/-- Zone classes of art. 11 n.º 1 a)–e). -/
inductive Zona
  | mista          -- a)
  | sensivel       -- b)
  | sensGITexist   -- c) large transport infrastructure in operation at entry into force
  | sensAereaProj  -- d) large air infrastructure projected at the plan date
  | sensOutraProj  -- e) other large transport infrastructure projected at the plan date
  deriving DecidableEq, Repr

/-- Limit pair (L(den), L(n)) in tenths of dB(A). -/
structure Lim where
  den : Nat
  n : Nat
  deriving DecidableEq, Repr

/-- Source: DL 9/2007 [anexo] art. 11 n.º 1 (vigor 1900-01-01). a) 65/55; b) 55/45; c) 65/55; d) 65/55;
e) 60/50 dB(A) (L(den)/L(n)). -/
def limite : Zona → Lim
  | .mista => ⟨650, 550⟩
  | .sensivel => ⟨550, 450⟩
  | .sensGITexist => ⟨650, 550⟩
  | .sensAereaProj => ⟨650, 550⟩
  | .sensOutraProj => ⟨600, 500⟩

/-- Source: DL 9/2007 [anexo] art. 11 n.º 5 (vigor 1900-01-01). Municipalities may fix, in delimited areas,
values "inferiores em 5 dB(A) aos fixados nas alíneas a) e b) do n.º 1" (only a) and b)). -/
def limiteMunicipal (z : Zona) (reduzido : Bool) : Lim :=
  let l := limite z
  if reduzido && (z == .mista || z == .sensivel) then ⟨l.den - 50, l.n - 50⟩ else l

/-- Source: DL 9/2007 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Until zones are classified, receptors must
have "L(den) igual ou inferior a 63 dB(A) e L(n) igual ou inferior a 53 dB(A)". -/
def limiteTransitorio : Lim := ⟨630, 530⟩

/-- Situation of a receptor: in a classified zone (n.º 1; isolated receptors outside urban perimeters are
equated by n.º 2 to sensível/mista, so the caller supplies that class), or before classification (n.º 3). -/
inductive Situacao
  | classificada (z : Zona) (reduzido : Bool)
  | porClassificar

/-- Source: DL 9/2007 [anexo] art. 11 n.ºs 1–3, 5 (vigor 1900-01-01). Applicable limit. -/
def limiteAplicavel : Situacao → Lim
  | .classificada z r => limiteMunicipal z r
  | .porClassificar => limiteTransitorio

/-- Compliance with a limit (both indicators). -/
def cumpre (l : Lim) (den n : Nat) : Bool := decide (den ≤ l.den) && decide (n ≤ l.n)

/-- Within `slack` tenths of dB(A) above a limit on both indicators ("não exceda em mais de"). -/
def dentroDe (l : Lim) (slack den n : Nat) : Bool := decide (den ≤ l.den + slack) && decide (n ≤ l.n + slack)

/-- Source: DL 9/2007 [anexo] art. 11 n.º 4 a) (vigor 1900-01-01). Measurement point: at least 3,5 m from any
reflecting structure other than the ground "sempre que tecnicamente possível", height 3,8–4,2 m "quando
aplicável", otherwise 1,2–1,5 m above the ground or floor (cm). -/
def pontoMedicaoValido (tecnicamentePossivel alturaQuatroMetros : Bool) (distReflectorCm alturaCm : Nat) : Bool :=
  (!tecnicamentePossivel || decide (350 ≤ distReflectorCm)) &&
  (if alturaQuatroMetros then decide (380 ≤ alturaCm ∧ alturaCm ≤ 420) else decide (120 ≤ alturaCm ∧ alturaCm ≤ 150))

/-- Every class has L(den) − L(n) = 10 dB; the sensitive limits are the strictest, and c)/d) zones get the
mixed-zone limits. The transitional 63/53 lies strictly between sensitive and mixed; the −5 dB mixed option
equals the e) limits. -/
theorem art11_structure :
    (∀ z, (limite z).den = (limite z).n + 100) ∧
    (∀ z, (limite .sensivel).den ≤ (limite z).den ∧ (limite z).den ≤ (limite .mista).den) ∧
    limite .sensGITexist = limite .mista ∧ limite .sensAereaProj = limite .mista ∧
    (limite .sensivel).den < limiteTransitorio.den ∧ limiteTransitorio.den < (limite .mista).den ∧
    limiteMunicipal .mista true = limite .sensOutraProj := by
  refine ⟨fun z => by cases z <;> rfl, fun z => by cases z <;> decide, rfl, rfl, by decide, by decide, rfl⟩

/-! ## Anexo, art. 8 — municipal noise-reduction plans; art. 10 — biennial report -/

/-- Source: DL 9/2007 [anexo] art. 8 n.ºs 1, 4 (vigor 1900-01-01). Sensitive or mixed zones "com ocupação"
exposed above the art. 11 limits need a municipal plan (by the câmara); in agglomerations (> 100 000
inhabitants and > 2500/km²) the matter is handled by DL 146/2006 action plans instead. -/
def art8PlanoExigido (s : Situacao) (comOcupacao : Bool) (den n pop areaHa : Nat) : Bool :=
  let zonaSM := match s with | .classificada _ _ => true | .porClassificar => false
  zonaSM && comOcupacao && !cumpre (limiteAplicavel s) den n && !aglomeracao pop areaHa

/-- Source: DL 9/2007 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Priority: zones exceeding the art. 11 limits
"em mais de 5 dB(A)" (on either indicator). -/
def art8Prioritaria (s : Situacao) (den n : Nat) : Bool := !dentroDe (limiteAplicavel s) 50 den n

/-- Source: DL 9/2007 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Plans executed "num prazo máximo de dois anos
contados a partir da data de entrada em vigor do presente Regulamento" (entry into force 2007-02-01,
decreto art. 7 n.º 1; CC 279 c) month counting). -/
def art8Prazo : Date := addMonths ⟨2007, 2, 1⟩ 24

theorem art8Prazo_date : art8Prazo = ⟨2009, 2, 1⟩ := by decide

/-- Source: DL 9/2007 [anexo] art. 10 (vigor 1900-01-01). The câmara presents a report on the municipal
acoustic environment "de dois em dois anos", unless the matter is part of the municipal environment report.
`ultimo` = year of the last report. -/
def art10Devido (integradoNoRelatorioAmbiente : Bool) (ultimo ano : Nat) : Bool :=
  !integradoNoRelatorioAmbiente && decide (ultimo + 2 ≤ ano)

/-! ## Anexo, art. 12 — prior control of urban operations -/

/-- Who verifies compliance with art. 11. -/
inductive Verificador | aia | ccdr | camaraRJUE deriving DecidableEq, Repr

/-- Source: DL 9/2007 [anexo] art. 12 n.ºs 1, 2, 4 (vigor 1900-01-01). Inside the AIA procedure when the
operation is subject to it; otherwise in the RJUE procedure; for operations promoted by the public
administration (RJUE art. 7) the competent CCDR verifies. -/
def art12Verificador (sujeitaAIA promovidaAdmPublica : Bool) : Verificador :=
  if sujeitaAIA then .aia else if promovidaAdmPublica then .ccdr else .camaraRJUE

inductive Uso | habitacao | escola | hospital | lazer | outro deriving DecidableEq, Repr

/-- Source: DL 9/2007 [anexo] art. 12 n.ºs 6–7 (vigor 1900-01-01). Licensing of new dwellings, schools,
hospitals or similar and leisure spaces is forbidden while art. 11 limits are violated (n.º 6), except new
dwellings in a zona urbana consolidada (n.º 7) that is a) covered by a noise-reduction plan, or b) not more
than 5 dB(A) above the limits, with an acoustic project giving D2m,n,w at least 3 dB above the RRAE art. 5
n.º 1 a) value (`refD2m`, tenths of dB, parameter). -/
def art12Licenciavel (u : Uso) (s : Situacao) (den n : Nat) (consolidada abrangidaPMRR : Bool)
    (d2mnw refD2m : Nat) : Bool :=
  let viol := !cumpre (limiteAplicavel s) den n
  let interdito := viol && u != .outro
  let excecao := u == .habitacao && consolidada &&
    (abrangidaPMRR || (dentroDe (limiteAplicavel s) 50 den n && decide (refD2m + 30 ≤ d2mnw)))
  !interdito || excecao

/-- The n.º 7 a) exception has no cap on the excess: any level is licensable under a plan. -/
theorem art12_exception_a_uncapped (s : Situacao) (den n d r : Nat) :
    art12Licenciavel .habitacao s den n true true d r = true := by
  simp [art12Licenciavel]

/-- Schools, hospitals and leisure spaces never benefit from n.º 7. -/
theorem art12_no_exception_nonresidential (u : Uso) (hu : u ≠ .habitacao) (hu' : u ≠ .outro) (s : Situacao)
    (den n d r : Nat) (c p : Bool) (hv : cumpre (limiteAplicavel s) den n = false) :
    art12Licenciavel u s den n c p d r = false := by
  cases u <;> simp_all [art12Licenciavel]

/-! ## Anexo, art. 13 — permanent noisy activities; art. 21 — other sources -/

/-- Source: DL 9/2007 [anexo] art. 13 n.º 1 b) (vigor 1900-01-01). Maximum incomodidade difference
(ambient with the activity − residual, L(Aeq)): 5 / 4 / 3 dB(A) in the diurnal / evening / night period. -/
def incomodidadeMax : Periodo → Int | .diurno => 50 | .entardecer => 40 | .nocturno => 30

/-- Source: DL 9/2007 [anexo] art. 13 n.º 5 (vigor 1900-01-01). Criterion b) does not apply when ambient
L(Aeq) outside is "igual ou inferior a 45 dB(A)" or inside the receiving room "igual ou inferior a 27 dB(A)". -/
def incomodidadeIsenta (ambExt ambInt : Int) : Bool := decide (ambExt ≤ 450) || decide (ambInt ≤ 270)

/-- Source: DL 9/2007 [anexo] art. 13 n.ºs 1 b), 5 (vigor 1900-01-01). Incomodidade criterion satisfied
(`dif` = corrected difference of Annex I, an input). -/
def incomodidadeOk (p : Periodo) (dif ambExt ambInt : Int) : Bool :=
  incomodidadeIsenta ambExt ambInt || decide (dif ≤ incomodidadeMax p)

/-- Where the permanent activity is located (art. 13 n.ºs 1, 4). -/
inductive Local | mistaOuEnvolvente | sensivel | outro deriving DecidableEq, Repr

/-- Source: DL 9/2007 [anexo] art. 13 n.ºs 1, 4 (vigor 1900-01-01). In mixed zones, around sensitive/mixed
zones or near isolated sensitive receptors: art. 11 limits and incomodidade (n.º 1). In sensitive zones:
forbidden, except activities permitted there that meet a) and b) (n.º 4). -/
def art13Permitida (loc : Local) (permitidaEmSensivel limitesOk incomodOk : Bool) : Bool :=
  match loc with
  | .mistaOuEnvolvente => limitesOk && incomodOk
  | .sensivel => permitidaEmSensivel && limitesOk && incomodOk
  | .outro => true

/-- Who must reinforce the receptor's insulation. -/
inductive Responsavel | actividade | receptor deriving DecidableEq, Repr

/-- Source: DL 9/2007 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The activity or the receptor, "conforme quem
seja titular da autorização ou licença mais recente" (tie: receptor — the text is silent). -/
def art13Responsavel (licActividade licReceptor : Date) : Responsavel :=
  if licReceptor < licActividade then .actividade else .receptor

/-- Source: DL 9/2007 [anexo] art. 21 (vigor 1900-01-01). Other noise sources: art. 11 limits and art. 13
n.º 1 b) with the n.º 5 exemption. -/
def art21Cumpre (s : Situacao) (den n : Nat) (p : Periodo) (dif ambExt ambInt : Int) : Bool :=
  cumpre (limiteAplicavel s) den n && incomodidadeOk p dif ambExt ambInt

/-- The incomodidade margin is strictly decreasing over the day, and in quiet surroundings (≤ 45 dB(A)
outside) any difference is tolerated. -/
theorem art13_margins (dif ambInt : Int) (p : Periodo) :
    incomodidadeMax .nocturno < incomodidadeMax .entardecer ∧
    incomodidadeMax .entardecer < incomodidadeMax .diurno ∧
    incomodidadeOk p dif 450 ambInt = true := by
  refine ⟨by decide, by decide, ?_⟩
  simp [incomodidadeOk, incomodidadeIsenta]

/-! ## Anexo, arts. 14, 16 — temporary noisy activities and works inside buildings -/

/-- Source: DL 9/2007 [anexo] art. 14 (vigor 1900-01-01). Temporary noisy activities forbidden near
a) dwellings on Saturdays, Sundays and holidays and on business days between 20 h and 8 h; b) schools
during their opening hours; c) hospitals or similar (always). Day `d` (day number), minute `m`. -/
def art14Proibida (C : Cal) (nearHab nearEscola escolaAberta nearHospital : Bool) (d m : Nat) : Bool :=
  (nearHab && !(C.biz d && decide (480 ≤ m ∧ m < 1200))) || (nearEscola && escolaAberta) || nearHospital

/-- Source: DL 9/2007 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Works of recovery, remodelling or
conservation inside buildings for housing, commerce or services only "em dias úteis, entre as 8 e as 20
horas", without licença especial de ruído. -/
def art16Permitida (C : Cal) (d m : Nat) : Bool := C.biz d && decide (480 ≤ m ∧ m < 1200)

/-- Near dwellings only, art. 14 a) forbids exactly what art. 16 does not allow: the two windows are
complementary for every calendar. -/
theorem art14a_iff_not_art16 (C : Cal) (d m : Nat) :
    art14Proibida C true false false false d m = !art16Permitida C d m := by
  simp [art14Proibida, art16Permitida]

/-! ## Anexo, art. 15 — licença especial de ruído -/

/-- Source: DL 9/2007 [anexo] art. 15 n.º 2 (vigor 2007-08-06). Requested "com a antecedência mínima de 15
dias úteis relativamente à data de início" (reading: 15 business days strictly between request and start). -/
def art15Tempestivo (C : Cal) (pedido inicio : Nat) : Bool := decide (addC C.biz pedido 15 < inicio)

/-- Source: DL 9/2007 [anexo] art. 15 n.ºs 3–4 (vigor 2007-08-06). If requested before or together with the
alvará of an urban operation (Regulamento art. 2 n.º 1 a)–b), see header) and not issued on the alvará's
date, the licence "considera-se tacitamente deferida". -/
def art15Deferida (urbanOp pedidoAteAlvara emitida emitidaNaDataAlvara : Bool) : Bool :=
  emitida || (urbanOp && pedidoAteAlvara && !emitidaNaDataAlvara)

/-- Source: DL 9/2007 [anexo] art. 15 n.º 7 (vigor 2007-08-06). No licence needed for a) activities promoted
by the municipality; b) railway conservation/maintenance unless carried out "durante mais de 10 dias na
proximidade do mesmo receptor". -/
def art15CareceLicenca (municipal ferroviaria : Bool) (diasMesmoReceptor : Nat) : Bool :=
  !municipal && (!ferroviaria || decide (diasMesmoReceptor > 10))

/-- Source: DL 9/2007 [anexo] art. 15 n.ºs 5, 6, 7 a), 8, 9 (vigor 2007-08-06). The 60 dB(A) (evening) /
55 dB(A) (night) L(Aeq) limits at sensitive receptors bind a licence "emitida por um período superior a um mês"
and municipal activities (n.º 7 a)), unless dispensed by the municipality for transport-infrastructure works
(n.º 8) or by ministerial despacho (n.º 9). -/
def art15LimitesAplicam (inicio fim : Date) (municipal dispensa : Bool) : Bool :=
  (municipal || decide (addMonths inicio 1 < fim)) && !dispensa

/-- Source: DL 9/2007 [anexo] art. 15 n.ºs 5–6 (vigor 2007-08-06). Daily L(Aeq) at the receptor: ≤ 60 dB(A)
in the evening, ≤ 55 dB(A) at night (no limit in the diurnal period). -/
def art15LimitePeriodo : Periodo → Option Nat | .diurno => none | .entardecer => some 600 | .nocturno => some 550

def art15Cumpre (aplicam : Bool) (p : Periodo) (laeq : Nat) : Bool :=
  !aplicam || match art15LimitePeriodo p with | none => true | some l => decide (laeq ≤ l)

/-- A one-day municipal event is bound by the limits; a licensed private event of exactly one month is not. -/
theorem art15_municipal_stricter :
    art15LimitesAplicam ⟨2024, 6, 1⟩ ⟨2024, 6, 2⟩ true false = true ∧
    art15LimitesAplicam ⟨2024, 6, 1⟩ ⟨2024, 7, 1⟩ false false = false := by
  constructor <;> decide

/-! ## Anexo, art. 19 — transport infrastructures -/

/-- Source: DL 9/2007 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Large air infrastructures in operation and
covered by DL 293/2003 adopt measures "até 31 de Março de 2008". -/
def art19Prazo : Date := ⟨2008, 3, 31⟩

/-- Source: DL 9/2007 [anexo] art. 19 n.º 4 (vigor 1900-01-01). Receptor-side measures exceptionally allowed
when source/path measures are exhausted and the exterior noise does not exceed "em mais de 5 dB(A) os valores
limite fixados na alínea b) do n.º 1 do artigo 11.º", with D2m,n,w at least 3 dB above the RRAE values. -/
def art19ReceptorPermitido (esgotadas : Bool) (den n d2mnw refD2m : Nat) : Bool :=
  esgotadas && dentroDe (limite .sensivel) 50 den n && decide (refD2m + 30 ≤ d2mnw)

/-- In every zone class other than b), a violation of the applicable art. 11 limit already rules out the
n.º 4 exception. -/
theorem art19_n4_only_plain_sensitive (z : Zona) (hz : z ≠ .sensivel) (e : Bool) (den n d r : Nat)
    (hv : cumpre (limite z) den n = false) : art19ReceptorPermitido e den n d r = false := by
  cases z <;> simp_all [art19ReceptorPermitido, cumpre, dentroDe, limite] <;> omega

/-- Source: DL 9/2007 [anexo] art. 19 n.º 5 (vigor 1900-01-01). Insulation measures fall on the operator or
the receptor, whoever installed/started most recently or holds the most recent licence (tie: receptor). -/
def art19Responsavel (inicioInfra inicioReceptor : Date) : Responsavel := art13Responsavel inicioInfra inicioReceptor

/-- Source: DL 9/2007 [anexo] art. 19 n.º 6 (vigor 1900-01-01). By joint despacho, civil airports with
traffic "superior a 43000 movimentos por ano" that cannot comply may be equated to large infrastructures. -/
def art19Equiparavel (movimentos : Nat) (naoCumpre despacho : Bool) : Bool :=
  decide (movimentos > 43000) && naoCumpre && despacho

/-- Every large air infrastructure (art. 3 e)) is above the art. 19 n.º 6 threshold. -/
theorem art19_threshold_below_art3 (i : Bool) (a b c : Nat) (h : grandeAerea i a b c = true) :
    a + b + c > 3 * 43000 := by
  simp [grandeAerea] at h; omega

/-! ## Anexo, art. 20 — night ban at airports -/

/-- Source: DL 9/2007 [anexo] art. 20 n.ºs 1–3 (vigor 1900-01-01). At airports/aerodromes not covered by
DL 293/2003, landings and take-offs of civil aircraft "entre as 0 e as 6 horas" are forbidden, save force
majeure, unless a joint portaria allows them up to a maximum number (`cap`) for that infrastructure. -/
def art20Permitido (abrangido293 forcaMaior : Bool) (cap : Option Nat) (jaRealizados m : Nat) : Bool :=
  abrangido293 || decide (360 ≤ m) || forcaMaior ||
    match cap with | some k => decide (jaRealizados < k) | none => false

/-! ## Anexo, art. 22 — motor vehicles -/

/-- Source: DL 9/2007 [anexo] art. 22 n.ºs 1–2 (vigor 1900-01-01). Running noise must not exceed the livrete
value with a tolerance of 5 dB(A); for two/three-wheel vehicles whose livrete has no value, the Annex II limit
(input) measured per NP 2067. Other vehicles without a livrete value: no rule here (`true`). -/
def art22Cumpre (livrete : Option Nat) (duasTresRodas : Bool) (limiteAnexoII medido : Nat) : Bool :=
  match livrete with
  | some v => decide (medido ≤ v + 50)
  | none => !duasTresRodas || decide (medido ≤ limiteAnexoII)

/-! ## Anexo, art. 24 — neighbourhood noise -/

inductive OrdemPolicial | cessacaoImediata | prazoParaCessar deriving DecidableEq, Repr

/-- Source: DL 9/2007 [anexo] art. 24 n.ºs 1–2 (vigor 1900-01-01). Between 23 h and 7 h the police may order
immediate cessation; between 7 h and 23 h they may fix a deadline. -/
def art24Ordem (m : Nat) : OrdemPolicial :=
  if 420 ≤ m ∧ m < 1380 then .prazoParaCessar else .cessacaoImediata

theorem art24_split_eq_nocturno (m : Nat) :
    (art24Ordem m = .cessacaoImediata) ↔ periodo m = .nocturno := by
  unfold art24Ordem periodo
  by_cases a : 420 ≤ m <;> by_cases b : m < 1200 <;> by_cases c : m < 1380 <;>
    by_cases d : 1200 ≤ m <;> simp [a, b, c, d] <;> omega

/-! ## Anexo, art. 25 — caução -/

/-- Source: DL 9/2007 [anexo] art. 25 n.º 1 (vigor 1900-01-01). The caução is returned if no complaints arise
within the period/conditions, or if those that arise are found unfounded. -/
def art25Devolvida (reclamacoes todasImprocedentes : Bool) : Bool := !reclamacoes || todasImprocedentes

/-- Source: DL 9/2007 [anexo] art. 25 n.º 2 (vigor 1900-01-01). On violation, use "por ordem decrescente de
preferência": a) damages to third parties, b) coimas under art. 28 (cents). Returns (damages, coimas). -/
def art25Afectacao (caucao danos coimas : Nat) : Nat × Nat :=
  let a := min caucao danos
  (a, min (caucao - a) coimas)

theorem art25_order (c dn co : Nat) :
    (art25Afectacao c dn co).1 + (art25Afectacao c dn co).2 ≤ c ∧
    ((art25Afectacao c dn co).2 > 0 → (art25Afectacao c dn co).1 = dn) := by
  simp only [art25Afectacao]; constructor <;> omega

/-! ## Anexo, art. 27 — precautionary measures -/

inductive Medida | suspensao | encerramento | apreensao deriving DecidableEq, Repr

/-- Source: DL 9/2007 [anexo] art. 27 n.ºs 2–3 (vigor 1900-01-01). Measures: suspension, preventive closure,
seizure; presumed urgent, the interested party is heard "sempre que possível", with a period "não inferior a
três dias". -/
def art27AudienciaOk (possivel ouvido : Bool) (prazoDias : Nat) : Bool :=
  !possivel || (ouvido && decide (3 ≤ prazoDias))

/-! ## Anexo, art. 28 — sanctions -/

/-- Source: DL 9/2007 [anexo] art. 28 n.ºs 1–2 (vigor 1900-01-01). Class of the offence in n.º `num`,
alínea `al` (a–i in both): n.º 1 leve, n.º 2 grave. -/
def art28Classe (num : Nat) (al : Char) : Option Grav :=
  if 'a' ≤ al ∧ al ≤ 'i' then
    if num = 1 then some .leve else if num = 2 then some .grave else none
  else none

def halve (f : Frame) : Frame := ⟨f.lo / 2, f.hi / 2⟩

/-- Source: DL 9/2007 [anexo] art. 28 n.º 3 (vigor 1900-01-01). "A negligência e a tentativa são puníveis,
sendo nesse caso reduzido para metade os limites mínimos e máximos das coimas". Reading D: halve the Lei
50/2006 dolo frame. Reading N: halve the Lei 50/2006 negligence frame. -/
def negReadingD (g : Grav) (w : Who) : Frame := halve (t15 g w .dolo)
def negReadingN (g : Grav) (w : Who) : Frame := halve (t15 g w .neg)

/-- Source: DL 9/2007 [anexo] art. 28 n.º 3 (vigor 1900-01-01). Tentativa punishable for every class of the
Regulamento (leve and grave), frame halved (of the dolo frame). -/
def tentativaFrame (g : Grav) (w : Who) : Option Frame :=
  match g with | .leve | .grave => some (halve (t15 g w .dolo)) | .mg => none

/-- Source: Lei 50/2006 [corpo] art. 10 (vigor 1900-01-01). "A tentativa é punível nas contra-ordenações
classificadas de graves e muito graves" (halved). Local restatement for the comparison. -/
def tentativaPunivelLei50 : Grav → Bool | .leve => false | _ => true

/-- **Finding that depends on the reading** (art. 28 n.º 3, reading D). Halving the dolo frame
matches the Lei 50/2006 negligence frame exactly for natural persons and never for legal persons, in
both classes used by the Regulamento. -/
theorem art28_n3_readingDolo_iff_sing (g : Grav) (hg : g ≠ .mg) (w : Who) :
    negReadingD g w = t15 g w .neg ↔ w = .sing := by
  cases g <;> cases w <;> simp_all <;> decide

/-- **Finding that depends on the reading** (art. 28 n.º 3, reading N). Halving the Lei 50/2006
negligence frame never yields that frame (double reduction). -/
theorem art28_n3_readingNeg_never (g : Grav) (w : Who) : negReadingN g w ≠ t15 g w .neg := by
  cases g <;> cases w <;> decide

/-- Concretely, for legal persons: leve 3 000–18 000 € vs 2 000–18 000 €; grave 18 000–108 000 € vs
12 000–72 000 € (cents). -/
theorem art28_n3_col_values :
    negReadingD .leve .col = ⟨300000, 1800000⟩ ∧ t15 .leve .col .neg = ⟨200000, 1800000⟩ ∧
    negReadingD .grave .col = ⟨1800000, 10800000⟩ ∧ t15 .grave .col .neg = ⟨1200000, 7200000⟩ := by decide

/-- Art. 28 n.º 3 makes tentativa of a leve offence punishable, which Lei 50/2006 art. 10 does not. -/
theorem art28_tentativa_leve_extends (w : Who) :
    (tentativaFrame .leve w).isSome = true ∧ tentativaPunivelLei50 .leve = false := by
  cases w <;> decide

/-- Source: DL 9/2007 [anexo] art. 28 n.º 4 (vigor 1900-01-01). Grave offences may be published (Lei
50/2006 art. 38) when the concrete coima "ultrapasse metade do montante máximo da coima abstracta
aplicável" (frame `f`, cents). -/
def art28Publicidade (g : Grav) (f : Frame) (coima : Nat) : Bool :=
  g == .grave && decide (f.hi < 2 * coima)

/-- In every grave cell of Lei 50/2006 the publicity threshold lies strictly inside the frame. -/
theorem art28_publicity_inside (w : Who) (c : Cul) :
    (t15 .grave w c).lo < (t15 .grave w c).hi / 2 ∧
    art28Publicidade .grave (t15 .grave w c) (t15 .grave w c).hi = true := by
  cases w <;> cases c <;> decide

/-! ## Anexo, art. 34 — accredited entities -/

/-- Source: DL 9/2007 [anexo] art. 34 n.ºs 1, 3 (vigor 2007-02-01). Tests and measurements are made by
accredited entities; entities "dispõem de um prazo de quatro anos para se acreditarem" (counted from the
entry into force, 2007-02-01). Accreditation in another member state counts if notified (n.º 2). -/
def art34Fim : Date := addMonths ⟨2007, 2, 1⟩ 48

def art34Valida (acreditada acreditadaOutroEM notificou : Bool) (data : Date) : Bool :=
  acreditada || (acreditadaOutroEM && notificou) || decide (data < art34Fim)

theorem art34Fim_date : art34Fim = ⟨2011, 2, 1⟩ := by decide

end Law.Acts.DL_9_2007.P007
