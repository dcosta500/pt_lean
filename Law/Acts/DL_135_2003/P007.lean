import Law.Common
import Law.Coimas.Frames

/-!
# DL 135/2003 — protection of pigs (welfare standards), batch 007

## Articles formalized
* [decreto] art. 3 (definitions: production stages by age / weaning / parity; intensive system),
* [decreto] art. 10 (≥ 5 % of pig farms inspected; annual report by the end of February),
* [decreto] art. 11 (coima 25 € – 3 740 €, legal persons up to 44 890 €; attempt and negligence punishable),
* [decreto] art. 12 (accessory sanctions; b)–f) last at most two years from the final decision),
* [decreto] art. 14 (split of coima proceeds 10/10/20/60),
* [anexo] art. 1 (space allowances by weight band, gilts/sows 1,64 / 2,25 m², ±10 % by group size,
  concrete slat widths, group housing period, pen side lengths, derogations n.ºs 4–5),
* [anexo] art. 3 (daily inspection of equipment, standby ventilation + alarm, ≥ 40 lux for ≥ 8 h/day),
* [anexo] art. 5 (daily inspection of pigs, noise < 85 dB, permanent access to rooting material),
* [anexo] art. 6 (fed at least once a day, simultaneous access, water for pigs older than 2 weeks),
* [anexo] art. 7 (mutilations: ban, exceptions, the 7th-day limit, who may perform them).

## Modelling choices and readings
* Areas in cm² (1 m² = 10 000 cm²), weights in grams, slat widths in mm, light in lux, noise in dB,
  ages in days. "o 7.º dia de vida" is `dayOfLife ≤ 7`, the birth day being day 1.
* Anexo art. 1 n.º 2 a): the bands "entre 10 kg e 20 kg", "entre 20 kg e 30 kg", … do not say to which band
  a boundary weight belongs. Both readings are encoded (`areaLow`: boundary goes to the lower band;
  `areaHigh`: to the upper band); `area_readings_differ_iff` shows they differ exactly at 20, 30, 50 and 85 kg
  (10 kg and 110 kg are settled by "igual ou inferior" / "ou superior"). Note, not a finding (boundary cases).
* Anexo art. 1 n.º 2 e) "pode ser diminuída em 10 %" is a permission, so the legal floor for groups of 40+
  is 90 % of the base. `sow_total_cliff` / `gilt_total_cliff`: a group of 40 may have less total free area
  than a group of 39 (a deliberate step in the rule; note).
* Anexo art. 1 n.º 2 applies only to group housing that is "recém-construídos, reconstruídos ou utilizados pela
  primeira vez" (input `newHousing`).
* Anexo art. 1 n.º 3: the group period runs from the end of the 4th week after service (day 28 after service)
  until 7 days before the expected farrowing date; days counted from service.
* Art. 11: art. 11 does not distinguish dolo and negligence for the maximum, so the negligent maximum is half
  (DL 433/1982 art. 17 n.º 4, read from the DB, reused as `Law.Coimas.n4Allows`). The 25 € minimum also
  applies to legal persons (n.º 3 raises only the maximum). `art11_within_rgco`: the frame stays inside the
  RGCO art. 17 n.ºs 1–2 defaults.
* Art. 12 n.º 2: "dois anos contados a partir do trânsito em julgado" encoded as the same calendar day two years
  later (no normalisation of 29 February). Gravity/culpa is a judgment input.
* Art. 10 n.º 2: the report is due by the last day of February "de cada ano"; which year's inspections it covers is
  not said — the year of the deadline is an input.
* Judgment terms ("adequada", "suficiente", "não prejudiciais", "particularmente agressivos", "dados objectivos")
  are Bool inputs.

## Notes (not findings)
* Art. 3 e) is garbled in the DB: "entre o período perinatal e o desmame dos leitões e o período perinatal".
* Art. 3 h)/i): "entre o desmame e a idade de 10 semanas" and "entre a idade de 10 semanas e o abate" both
  touch the 10-week point; we classify a pig of exactly 70 days as "porco de criação".
* Art. 11 n.º 1 a)–d) refer to arts. 4–7 of the decreto (not in this batch); only the frame is encoded.

## Findings
* Anexo art. 7 n.º 5: depends on the reading. It keeps for «um médico veterinário ou […] uma
  pessoa treinada», with proper means and hygiene, «Os procedimentos descritos no n.º 3». If
  «n.º 3» is taken to the letter, these are only the two that n.º 3 names, tail docking and tooth
  clipping, and art. 7 has no such requirement for castration up to the 7th day (n.º 2 f); n.º 6
  only covers it after that day), tusk reduction (d)) and nose rings (g)):
  `procPermitted_castration_untrained_literal`, `procPermitted_tuskReduction_untrained_literal`.
  If it means the list of procedures, which is in n.º 2, they are covered and there is no gap. In
  neither reading are they free of any requirement on who performs them: decreto art. 5 applies
  «Sem prejuízo do disposto no Decreto-Lei n.º 64/2000», whose anexo A n.º 1 asks for staff with
  «as capacidades, conhecimentos e competência profissional adequados», and decreto art. 8 n.º 1
  asks for staff to be instructed.

## Left out
* Anexo art. 3 n.ºs 1–2, art. 5 n.ºs 2–4, art. 6 n.ºs 1, 3, 4, 6: purely qualitative duties, carried only as
  Bool inputs of the compliance predicates where they attach to a number.
-/

namespace Law.Acts.DL_135_2003.P007

/-! ## [decreto] art. 3 — definitions -/

/-- Production stages of art. 3 g)–i) and c)–d). -/
inductive Stage
  | leitao            -- g) birth to weaning
  | leitaoDesmamado   -- h) weaning to 10 weeks
  | porcoCriacao      -- i) 10 weeks to slaughter or service
  | marra             -- c) female before first farrowing (once in reproduction)
  | porca             -- d) female after first farrowing
  deriving DecidableEq, Repr

/-- Source: DL 135/2003 [decreto] art. 3 g) h) i) c) d) (vigor 2006-03-02). Stage from age in days, weaning,
parity and whether the animal has been served (cobrição ends "porco de criação"). Exactly 70 days → i). -/
def stage (ageDays : Nat) (weaned : Bool) (female : Bool) (served : Bool) (farrowings : Nat) : Stage :=
  if female && farrowings ≥ 1 then .porca
  else if female && served then .marra
  else if !weaned then .leitao
  else if ageDays < 70 then .leitaoDesmamado
  else .porcoCriacao

/-- Source: DL 135/2003 [decreto] art. 3 o) (vigor 2006-03-02). Intensive system: no grazing in any phase
of production (covered or open-air). `grazingPerPhase` lists, per phase, whether grazing is used. -/
def intensive (grazingPerPhase : List Bool) : Bool := grazingPerPhase.all (· = false)

/-! ## [decreto] art. 10 — controls -/

/-- Source: DL 135/2003 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The DRA's periodic inspections cover at
least 5 % of the pig farms in its area: `100·inspected ≥ 5·farms`. -/
def inspectionQuotaMet (inspected farms : Nat) : Prop := 5 * farms ≤ 100 * inspected

instance (i f : Nat) : Decidable (inspectionQuotaMet i f) := by unfold inspectionQuotaMet; infer_instance

/-- With any farm at all, the 5 % quota requires at least one inspection (it rounds up). -/
theorem quota_needs_one (i f : Nat) (hf : 0 < f) (h : inspectionQuotaMet i f) : 1 ≤ i := by
  unfold inspectionQuotaMet at h; omega

/-- Source: DL 135/2003 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Annual report to the DGV due by the end of
February of year `y` (29 February in leap years). -/
def reportDeadline (y : Nat) : Date := ⟨y, 2, Date.daysInMonth y 2⟩

/-- Source: DL 135/2003 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Report sent on `d` is on time for year `y`. -/
def reportOnTime (y : Nat) (d : Date) : Bool := decide (d ≤ reportDeadline y)

/-! ## [decreto] art. 11 — contra-ordenações (cents) -/

/-- Source: DL 135/2003 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Minimum coima 25 €. -/
def coimaMin : Nat := 2500
/-- Source: DL 135/2003 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Maximum coima 3 740 €. -/
def coimaMaxNat : Nat := 374000
/-- Source: DL 135/2003 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Legal persons: up to 44 890 €. -/
def coimaMaxLeg : Nat := 4489000

/-- Source: DL 135/2003 [decreto] art. 11 n.ºs 1–3 (vigor 1900-01-01). A coima `c` (cents) is admissible for
breach of arts. 4–7 / the art. 5 technical norms; attempt and negligence punishable (n.º 2); the maximum does not
distinguish negligence, so the negligent maximum is half (RGCO art. 17 n.º 4, `Law.Coimas.n4Allows`). -/
def coimaAllowed (legalPerson negligent : Bool) (c : Nat) : Prop :=
  let mx := if legalPerson then coimaMaxLeg else coimaMaxNat
  coimaMin ≤ c ∧ (if negligent then Law.Coimas.n4Allows mx c else c ≤ mx)

/-- The frame stays inside the RGCO art. 17 n.ºs 1–2 default limits. -/
theorem art11_within_rgco :
    Law.Coimas.rgcoMinNat ≤ coimaMin ∧ coimaMaxNat ≤ Law.Coimas.rgcoMaxNat ∧
    coimaMaxLeg ≤ Law.Coimas.rgcoMaxLeg := by decide

/-- Even halved for negligence, every frame is non-empty, and the negligent natural-person
maximum (1 870 €) never exceeds the RGCO negligence default. -/
theorem art11_neg_frames_nonempty :
    (∀ lp, coimaAllowed lp true coimaMin) ∧ 2 * Law.Coimas.rgcoNegMaxNat ≥ coimaMaxNat := by
  refine ⟨?_, by decide⟩
  intro lp; cases lp <;> simp [coimaAllowed, Law.Coimas.n4Allows, coimaMin, coimaMaxNat, coimaMaxLeg]

/-! ## [decreto] art. 12 — accessory sanctions -/

inductive Accessory
  | perda          -- a) forfeiture of objects/animals
  | interdicao     -- b)
  | privSubsidio   -- c)
  | privFeiras     -- d)
  | encerramento   -- e)
  | suspensao      -- f)
  deriving DecidableEq, Repr

/-- Source: DL 135/2003 [decreto] art. 12 n.ºs 1–2 (vigor 1900-01-01). An accessory sanction imposed together
with a coima (gravity/culpa justify it: `justified`) is lawful; b)–f) must end no later than two years after the
decision becomes final (`final`); a) has no duration. -/
def accessoryOk (s : Accessory) (justified : Bool) (final ending : Date) : Bool :=
  justified && (s == .perda || decide (ending ≤ ⟨final.y + 2, final.m, final.d⟩))

/-! ## [decreto] art. 14 — proceeds of coimas (percent) -/

inductive Recipient | autuante | instrutor | aplicador | estado
  deriving DecidableEq, Repr

/-- Source: DL 135/2003 [decreto] art. 14 a)–d) (vigor 1900-01-01). Share of the proceeds, in percent. -/
def proceedsShare : Recipient → Nat
  | .autuante => 10 | .instrutor => 10 | .aplicador => 20 | .estado => 60

theorem proceeds_total :
    proceedsShare .autuante + proceedsShare .instrutor + proceedsShare .aplicador
      + proceedsShare .estado = 100 := by decide

/-! ## [anexo] art. 1 — housing -/

/-- Source: DL 135/2003 [anexo] art. 1 n.º 2 a) (vigor 1900-01-01). Minimum free area (cm²) per weaner/rearing
pig by average weight `w` (grams); reading L: a boundary weight (20, 30, 50, 85 kg) belongs to the lower band. -/
def areaLow (w : Nat) : Nat :=
  if w ≤ 10000 then 1500 else if w ≤ 20000 then 2000 else if w ≤ 30000 then 3000
  else if w ≤ 50000 then 4000 else if w ≤ 85000 then 5500 else if w < 110000 then 6500 else 10000

/-- Source: DL 135/2003 [anexo] art. 1 n.º 2 a) (vigor 1900-01-01). Same table, reading H: a boundary weight
belongs to the upper band. -/
def areaHigh (w : Nat) : Nat :=
  if w ≤ 10000 then 1500 else if w < 20000 then 2000 else if w < 30000 then 3000
  else if w < 50000 then 4000 else if w < 85000 then 5500 else if w < 110000 then 6500 else 10000

/-- The two readings of the weight bands differ exactly at 20, 30, 50 and 85 kg. -/
theorem area_readings_differ_iff (w : Nat) :
    areaLow w ≠ areaHigh w ↔ (w = 20000 ∨ w = 30000 ∨ w = 50000 ∨ w = 85000) := by
  unfold areaLow areaHigh
  repeat' split
  all_goals omega

/-- Under either reading the required area never decreases with weight. -/
theorem areaLow_mono (a b : Nat) (h : a ≤ b) : areaLow a ≤ areaLow b := by
  unfold areaLow; repeat' split
  all_goals omega

theorem areaHigh_mono (a b : Nat) (h : a ≤ b) : areaHigh a ≤ areaHigh b := by
  unfold areaHigh; repeat' split
  all_goals omega

/-- Gilt after service or sow (art. 1 n.º 2 b)–c)). -/
inductive Breeder | marraAposCobricao | porca
  deriving DecidableEq, Repr

/-- Source: DL 135/2003 [anexo] art. 1 n.º 2 b) c) (vigor 1900-01-01). Base free area (cm²): 1,64 m² / 2,25 m². -/
def breederBase : Breeder → Nat
  | .marraAposCobricao => 16400 | .porca => 22500

/-- Source: DL 135/2003 [anexo] art. 1 n.º 2 b) c) (vigor 1900-01-01). Part of that area that must be continuous
solid floor (cm²): 0,95 m² / 1,30 m². -/
def breederSolid : Breeder → Nat
  | .marraAposCobricao => 9500 | .porca => 13000

/-- Source: DL 135/2003 [anexo] art. 1 n.º 2 d) e) (vigor 1900-01-01). Minimum free area per animal (cm²) in a
group of `n`: +10 % if fewer than six (mandatory), −10 % allowed if 40 or more. -/
def breederMinArea (b : Breeder) (n : Nat) : Nat :=
  if n < 6 then breederBase b * 11 / 10
  else if 40 ≤ n then breederBase b * 9 / 10
  else breederBase b

/-- Source: DL 135/2003 [anexo] art. 1 n.º 2 b) c) (vigor 1900-01-01). Breeder pen compliance for new/rebuilt/
first-use group housing: free area per animal, solid floor per animal, drainage openings ≤ 15 % of solid floor. -/
def breederPenOk (newHousing : Bool) (b : Breeder) (n areaPerAnimal solidPerAnimal drainPct : Nat) : Bool :=
  !newHousing ||
    (decide (breederMinArea b n ≤ areaPerAnimal) && decide (breederSolid b ≤ solidPerAnimal)
      && decide (drainPct ≤ 15))

/-- The multipliers are exact (no rounding is hidden in the `/ 10`). -/
theorem breederMinArea_exact :
    breederMinArea .porca 5 = 24750 ∧ breederMinArea .porca 40 = 20250 ∧
    breederMinArea .marraAposCobricao 5 = 18040 ∧ breederMinArea .marraAposCobricao 40 = 14760 := by decide

/-- Step at 40: a group of 40 sows may lawfully have less total free area than a group of 39. -/
theorem sow_total_cliff : 40 * breederMinArea .porca 40 < 39 * breederMinArea .porca 39 := by decide
theorem gilt_total_cliff :
    40 * breederMinArea .marraAposCobricao 40 < 39 * breederMinArea .marraAposCobricao 39 := by decide

/-- No step at 6: adding a sixth animal never lowers the total floor. -/
theorem sow_total_no_cliff_six (b : Breeder) :
    5 * breederMinArea b 5 ≤ 6 * breederMinArea b 6 := by cases b <;> decide

/-- Concrete-slat categories of art. 1 n.º 2 f). -/
inductive SlatCat | leitao | leitaoDesmamado | criacao | marraPorca
  deriving DecidableEq, Repr

/-- Source: DL 135/2003 [anexo] art. 1 n.º 2 f) i) (vigor 1900-01-01). Maximum opening width (mm). -/
def maxOpening : SlatCat → Nat
  | .leitao => 11 | .leitaoDesmamado => 14 | .criacao => 18 | .marraPorca => 20

/-- Source: DL 135/2003 [anexo] art. 1 n.º 2 f) ii) (vigor 1900-01-01). Minimum slat width (mm). -/
def minSlat : SlatCat → Nat
  | .leitao => 50 | .leitaoDesmamado => 50 | .criacao => 80 | .marraPorca => 80

/-- Source: DL 135/2003 [anexo] art. 1 n.º 2 f) (vigor 1900-01-01). Concrete slatted floor compliance. -/
def slatsOk (c : SlatCat) (opening slat : Nat) : Bool :=
  decide (opening ≤ maxOpening c) && decide (minSlat c ≤ slat)

/-- Source: DL 135/2003 [anexo] art. 1 n.º 3 (vigor 1900-01-01). Sows/gilts must be in groups from the end of
the 4th week after service until one week before expected farrowing (days since service). -/
def groupPeriod (daysSinceService expectedFarrowingDay : Nat) : Bool :=
  decide (28 ≤ daysSinceService) && decide (daysSinceService + 7 ≤ expectedFarrowingDay)

/-- Source: DL 135/2003 [anexo] art. 1 n.º 3 a) b) (vigor 1900-01-01). Pen sides (cm) must exceed 2,8 m, or
2,4 m for groups of fewer than six. -/
def penSideOk (groupSize sideCm : Nat) : Bool :=
  if groupSize < 6 then decide (240 < sideCm) else decide (280 < sideCm)

/-- Source: DL 135/2003 [anexo] art. 1 n.ºs 3–5 (vigor 1900-01-01). Housing of a sow/gilt on a given day:
in the group period she must be in a group with compliant pen sides, unless (n.º 4) the farm has fewer than
10 sows and she can turn easily in the stall, or (n.º 5) she is temporarily isolated for aggression/attack/
illness/injury in a stall where she can turn (unless a specific veterinary opinion says otherwise). -/
def sowHousingOk (daysSinceService expectedFarrowingDay farmSows groupSize sideCm : Nat)
    (inGroup canTurn n5Ground vetAdvisesAgainstTurning : Bool) : Bool :=
  !groupPeriod daysSinceService expectedFarrowingDay ||
    (inGroup && penSideOk groupSize sideCm) ||
    (!inGroup && decide (farmSows < 10) && canTurn) ||
    (!inGroup && n5Ground && (canTurn || vetAdvisesAgainstTurning))

/-- Source: DL 135/2003 [anexo] art. 1 n.º 1 (vigor 1900-01-01). Every pig has a comfortable resting area where
all can lie simultaneously, and can see other pigs. -/
def housingBasicOk (restingAreaAdequate allCanLieAtOnce seesOthers : Bool) : Bool :=
  restingAreaAdequate && allCanLieAtOnce && seesOthers

/-! ## [anexo] art. 3 — equipment -/

/-- Source: DL 135/2003 [anexo] art. 3 n.ºs 3–5 (vigor 1900-01-01). Equipment inspected at least daily (defects
repaired or mitigated), artificial ventilation backed up by a standby system and a regularly tested alarm,
light of at least 40 lux for at least 8 hours a day. -/
def equipmentOk (inspectionsPerDay : Nat) (defectHandled artificialVent standby alarmTested : Bool)
    (lux lightHours : Nat) : Bool :=
  decide (1 ≤ inspectionsPerDay) && defectHandled &&
    (!artificialVent || (standby && alarmTested)) &&
    decide (40 ≤ lux) && decide (8 ≤ lightHours)

/-! ## [anexo] art. 5 — management -/

/-- Source: DL 135/2003 [anexo] art. 5 n.ºs 1, 5, 6 (vigor 1900-01-01). Pigs inspected at least once a day with
sick/injured ones treated, continuous noise below 85 dB with no constant/sudden noise, permanent access to
enough rooting/manipulation material. -/
def managementOk (inspectionsPerDay : Nat) (sickTreated : Bool) (noiseDb : Nat) (noConstantOrSudden : Bool)
    (rootingMaterial : Bool) : Bool :=
  decide (1 ≤ inspectionsPerDay) && sickTreated && decide (noiseDb < 85) && noConstantOrSudden && rootingMaterial

/-! ## [anexo] art. 6 — feeding and water -/

/-- Source: DL 135/2003 [anexo] art. 6 n.ºs 2, 5 (vigor 1900-01-01). Fed at least once a day; group-fed pigs not
fed ad libitum nor by an individual automatic system must have simultaneous access; pigs older than 2 weeks
must have permanent access to fresh water. -/
def feedingOk (mealsPerDay : Nat) (groupFed adLib autoIndividual simultaneous : Bool)
    (ageDays : Nat) (permanentWater : Bool) : Bool :=
  decide (1 ≤ mealsPerDay) &&
    (!(groupFed && !adLib && !autoIndividual) || simultaneous) &&
    (decide (ageDays ≤ 14) || permanentWater)

/-! ## [anexo] art. 7 — mutilations -/

inductive Proc
  | therapeutic | identification | teethClip | tuskReduction | tailDock | castration | noseRing | other
  deriving DecidableEq, Repr

structure ProcCase where
  proc : Proc
  dayOfLife : Nat            -- birth day = 1
  byVet : Bool
  byTrained : Bool           -- n.º 5: trained, experienced, adequate means and hygiene
  anaesthesiaAnalgesia : Bool
  tissueTearing : Bool       -- f) castration by tearing tissue
  outdoor : Bool
  nationalLawOk : Bool       -- b), g)
  safetyNeed : Bool          -- d)
  smoothResult : Bool        -- c) uniform, intact smooth surface
  objectiveEvidence : Bool   -- n.º 3
  otherMeasuresFirst : Bool  -- n.º 4
  deriving Repr

/-- Source: DL 135/2003 [anexo] art. 7 n.ºs 1–6 (vigor 1900-01-01). Whether a procedure passes
art. 7: the ban of n.º 1 with the exceptions of n.º 2, n.ºs 3–5 applied only to the two procedures
that n.º 3 names (tail docking, tooth clipping), and n.º 6. DL 64/2000 is not modelled. -/
def procPermitted (c : ProcCase) : Bool :=
  let late := decide (7 < c.dayOfLife)
  let qualified := c.byVet || c.byTrained
  match c.proc with
  | .therapeutic => true
  | .identification => c.nationalLawOk
  | .teethClip => !late && c.smoothResult && c.objectiveEvidence && c.otherMeasuresFirst && qualified
  | .tuskReduction => c.safetyNeed
  | .tailDock => c.objectiveEvidence && c.otherMeasuresFirst && qualified &&
      (!late || (c.byVet && c.anaesthesiaAnalgesia))
  | .castration => !c.tissueTearing && (!late || (c.byVet && c.anaesthesiaAnalgesia))
  | .noseRing => c.outdoor && c.nationalLawOk
  | .other => false

/-- Tooth clipping after the 7th day is never lawful, whoever performs it. -/
theorem teethClip_late_never (c : ProcCase) (hp : c.proc = .teethClip) (h : 7 < c.dayOfLife) :
    procPermitted c = false := by
  unfold procPermitted; rw [hp]; simp [h]

/-- **Finding (depends on the reading).** With «n.º 3» in n.º 5 taken to the letter, art. 7 lets
someone who is neither a vet nor trained castrate in the first 7 days. Read as the list of n.º 2,
it does not. DL 64/2000, anexo A n.º 1, which is not modelled, asks for competent staff in
both. -/
theorem procPermitted_castration_untrained_literal :
    ∃ c : ProcCase, c.proc = .castration ∧ c.byVet = false ∧ c.byTrained = false ∧
      c.anaesthesiaAnalgesia = false ∧ procPermitted c = true :=
  ⟨{ proc := .castration, dayOfLife := 3, byVet := false, byTrained := false,
     anaesthesiaAnalgesia := false, tissueTearing := false, outdoor := false, nationalLawOk := false,
     safetyNeed := false, smoothResult := false, objectiveEvidence := false, otherMeasuresFirst := false },
   rfl, rfl, rfl, rfl, rfl⟩

/-- **Finding (depends on the reading).** The same for the tusk reduction of boars, at any age: no
vet or trained person is required by art. 7 with «n.º 3» taken to the letter. DL 64/2000 still
asks for competent staff. -/
theorem procPermitted_tuskReduction_untrained_literal (d : Nat) :
    ∃ c : ProcCase, c.proc = .tuskReduction ∧ c.dayOfLife = d ∧ c.byVet = false ∧ c.byTrained = false ∧
      procPermitted c = true :=
  ⟨{ proc := .tuskReduction, dayOfLife := d, byVet := false, byTrained := false,
     anaesthesiaAnalgesia := false, tissueTearing := false, outdoor := false, nationalLawOk := false,
     safetyNeed := true, smoothResult := false, objectiveEvidence := false, otherMeasuresFirst := false },
   rfl, rfl, rfl, rfl, rfl⟩

/-- By contrast, tail docking by an unqualified person is never lawful, at any age. -/
theorem tailDock_needs_qualified (c : ProcCase) (hp : c.proc = .tailDock)
    (hv : c.byVet = false) (ht : c.byTrained = false) : procPermitted c = false := by
  unfold procPermitted; rw [hp]; simp [hv, ht]

end Law.Acts.DL_135_2003.P007
