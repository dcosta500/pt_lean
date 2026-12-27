import Law.Common

/-!
# DL 248/1995 — Polícia Marítima: transitional rules and Estatuto do Pessoal da PM, batch 007

## Articles formalized
[decreto] 4 (90-day window to return from licença ilimitada, then LSVLD rules with time counted),
[decreto] 6 (transitional promotion conditions: halved minimum time for chefe during 5 years, phased schooling
for subchefe until 2000, old course equivalent);
[anexo] 14 (promotion ladder and conditions), 15 (admission of agentes estagiários, one-year probation, pay
index 100 of the Navy), 24 (temporary inactivity for health: > 12 months, 30-day gap chaining),
29 (pré-aposentação grounds), 31 (age limits), 33 (aposentação grounds), 49 (15 % service-time increase,
probation excluded), 59 (licença de prémio ≤ 15 days/year, usable within 12 months), 60 (up to 5 days for
installation on change of residence), 61 (LSVLD: 5 years after entry, return request after one year,
privation of weapons/uniform/ID).

## Modelling choices and readings
* Entry into force of the diploma: 1 March 1996 ([decreto] art. 9, read from the DB), the trigger of art. 4 and 6.
* Periods in years/months are calendar anniversaries (`addYears`); a 90-day period uses `Date.addDays`
  (start day not counted). "No prazo de 12 meses a contar" (art. 59) includes the anniversary day.
* Art. 14: minimum time in category in months (5 years = 60, 4 = 48, 3 = 36). Judgment conditions (boa
  informação, qualidades de chefia, aptidão) are Bool inputs. Art. 14 n.º 5: an estagiário who passed course and
  stage is appointed iff fewer than `vacancies` eligible candidates have a strictly higher final classification;
  the text does not settle ties.
* Art. 6 n.º 1 (halving, only for promotion to chefe) needs a despacho for operational reasons (Bool) and only
  applies while `d < 2001-03-01`. Art. 6 n.º 2: before the year 2000 the subchefe schooling requirement is the
  value fixed by annual despacho (input); from 2000 on it is the 12.º ano of art. 14 n.º 3 b).
  Art. 6 n.º 3: the old subchefe course counts as the course of art. 14 n.º 3 c).
* Art. 24 n.º 2-3: "impedido há mais de 12 meses" read as the summed impediment days of the current chain of
  periods, where a gap (days without impediment between two periods) of more than 30 days restarts the chain;
  12 months taken as 365 days (a calendar-month count would differ by one day across 29 February).
* Art. 31: the agente estagiário is counted among "agentes" (60 years).
* Art. 33: the minimum service time of the Estatuto da Aposentação is a parameter (not read here).
  The "mais de cinco anos, seguidos ou interpolados" of d) is five years and one day: the input
  has the whole months and the days beyond them, and the caller adds up the periods.
* Art. 49: exact, in units of 10⁻⁵ day (rounding is not stated); applies only while in efectividade de serviço.
* Art. 4 + 61: for staff on licença ilimitada at entry into force who do not return within 90 days, the
  one-year waiting period of art. 61 n.º 2 is counted from the start of the licença ilimitada.

## Notes (not findings)
* Art. 4 and 6 n.º 1-2 are spent transitional rules (windows closed on 1996-05-30, 2001-03-01 and in 2000);
  encoded for completeness (`art6_halving_spent`).
* Art. 15 admits with the 9.º ano while art. 14 n.º 3 b) requires the 12.º ano for subchefe: an intended career
  barrier (`subchefe_needs_more_schooling`), not a conflict.
* Chefes/subchefes have a 56-year limit (art. 31 b)), so the voluntary route of art. 29 n.º 1 b) (55 + 36)
  adds anything for them only at age 55 (`chefe_voluntary_only_at_55`).
* Inspectors, subinspectors and agents reach the art. 31 limit at 60, the same age that opens voluntary
  aposentação under art. 33 a) (`agent_at_60_both_routes`): overlapping routes, not a conflict.
* Art. 4 does not say whether the 5-year condition of art. 61 n.º 1 applies to the forced transition; not modelled.

## Findings
None.

## Left out
Art. 29 n.º 2, 59 n.º 2 (competence), art. 61 n.º 2 placement in vacancies, art. 24 n.º 4 (disciplinary effects
are in the disciplinary regime), art. 59 n.º 4 interruption (Bool only).
-/

namespace Law.Acts.DL_248_1995.P007

open Law

/-- Calendar anniversary `k` years later (no 29 February normalisation). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DL 248/1995 [decreto] art. 9 (vigor 1900-01-01). Entry into force of the diploma: 1 March 1996. -/
def entryIntoForce : Date := ⟨1996, 3, 1⟩

/-! ## Categories (Estatuto, art. 14) -/

inductive Cat
  | inspector | subinspector | chefe | subchefe | agente1 | agente2 | agente3 | estagiario
  deriving DecidableEq, Repr

/-- Source: DL 248/1995 [anexo] art. 14 n.º 1-5 (vigor 1900-01-01). Category from which each post is filled. -/
def feeder : Cat → Option Cat
  | .inspector => some .subinspector
  | .subinspector => some .chefe
  | .chefe => some .subchefe
  | .subchefe => some .agente1
  | .agente1 => some .agente2
  | .agente2 => some .agente3
  | .agente3 => some .estagiario
  | .estagiario => none

/-- Source: DL 248/1995 [anexo] art. 14 n.º 1 a), 2 a), 3 a), 4 a) (vigor 1900-01-01). Minimum months in the
feeder category (none for agente de 3.ª classe, filled by ranking). -/
def baseMinMonths : Cat → Nat
  | .inspector | .subinspector | .chefe => 60
  | .subchefe => 48
  | .agente1 | .agente2 => 36
  | _ => 0

/-- Source: DL 248/1995 [decreto] art. 6 n.º 1 (vigor 1900-01-01). During the first five years from entry into
force the minimum time for promotion to chefe may be halved by despacho for operational reasons. -/
def minMonths (target : Cat) (d : Date) (halvingDespacho : Bool) : Nat :=
  if target = .chefe ∧ halvingDespacho = true ∧ d < addYears entryIntoForce 5 then
    baseMinMonths target / 2
  else baseMinMonths target

/-- Source: DL 248/1995 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Schooling required for subchefe: phased value
fixed by despacho before 2000, 12.º ano from 2000 (art. 14 n.º 3 b)). -/
def subchefeSchooling (year : Nat) (phasedDespacho : Nat) : Nat :=
  if year < 2000 then phasedDespacho else 12

structure Candidate where
  cat : Cat
  monthsInCat : Nat
  goodPerformance : Bool      -- boa informação de desempenho
  leadership : Bool           -- qualidades de chefia
  fit : Bool                  -- aptidão física e psíquica
  schoolYears : Nat
  promotionCourse : Bool      -- curso de promoção a subchefe (art. 14 n.º 3 c))
  oldPromotionCourse : Bool   -- current course passed before the diploma (art. 6 n.º 3)
  deriving Repr

/-- Source: DL 248/1995 [anexo] art. 14 n.º 1-4 (vigor 1900-01-01). Eligibility for promotion to `target`,
with the transitional adjustments of [decreto] art. 6 n.º 1-3. -/
def eligible (target : Cat) (c : Candidate) (d : Date)
    (halvingDespacho : Bool := false) (phasedDespacho : Nat := 12) : Bool :=
  feeder target == some c.cat && c.monthsInCat ≥ minMonths target d halvingDespacho && c.goodPerformance &&
  match target with
  | .inspector | .subinspector | .chefe => c.leadership
  | .subchefe =>
      c.schoolYears ≥ subchefeSchooling d.y phasedDespacho &&
      (c.promotionCourse || c.oldPromotionCourse) && c.fit
  | .agente1 | .agente2 => c.fit
  | _ => false

/-- Source: DL 248/1995 [anexo] art. 14 n.º 5 (vigor 1900-01-01). An estagiário who passed the course and the
stage is appointed agente de 3.ª classe iff fewer than `vacancies` passed candidates rank strictly higher. -/
def appointedAgente3 (vacancies : Nat) (others : List Nat) (score : Nat)
    (passedCourse passedStage : Bool) : Bool :=
  passedCourse && passedStage && decide ((others.filter (· > score)).length < vacancies)

/-! ## Admission (art. 15) -/

/-- Source: DL 248/1995 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Admission as agente estagiário. -/
def admittedEstagiario (schoolYears : Nat) (passedExam withinVacancies : Bool) : Bool :=
  schoolYears ≥ 9 && passedExam && withinVacancies

/-- Source: DL 248/1995 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Probation ends one year after admission. -/
def probationEnd (admission : Date) : Date := addYears admission 1

/-- Source: DL 248/1995 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Pay of an estagiário = Navy index 100. -/
def estagiarioPay (navyIndex100 : Cents) : Cents := navyIndex100

/-! ## Temporary inactivity for health (art. 24) -/

/-- Summed impediment days of the current chain; periods are `(start, end)` day numbers, inclusive, sorted. -/
def chainDays : List (Nat × Nat) → Nat
  | [] => 0
  | p :: ps => go p.2 (p.2 + 1 - p.1) ps
where
  go (lastEnd acc : Nat) : List (Nat × Nat) → Nat
    | [] => acc
    | (s, e) :: rest =>
        let len := e + 1 - s
        if s - lastEnd - 1 > 30 then go e len rest else go e (acc + len) rest

/-- Source: DL 248/1995 [anexo] art. 24 n.º 2-3 (vigor 1900-01-01). Temporary inactivity for health: impeded
for more than 12 months (chained periods, gaps ≤ 30 days) and the Navy medical board not yet able to decide. -/
def inactivityHealth (periods : List (Nat × Nat)) (boardNotYetAble : Bool) : Bool :=
  decide (chainDays periods > 365) && boardNotYetAble

/-! ## Pré-aposentação and aposentação (art. 29, 31, 33) -/

/-- Source: DL 248/1995 [anexo] art. 31 (vigor 1900-01-01). Age limits for pré-aposentação. -/
def ageLimit : Cat → Nat
  | .inspector | .subinspector => 60
  | .chefe | .subchefe => 56
  | _ => 60

/-- Source: DL 248/1995 [anexo] art. 29 n.º 1 (vigor 2006-01-01). Grounds for pré-aposentação. -/
def preAposentacao (cat : Cat) (age service : Nat) (requests incapableActiveButPartial : Bool) : Bool :=
  decide (age ≥ ageLimit cat) || (decide (age ≥ 55 ∧ service ≥ 36) && requests) || incapableActiveButPartial

/-- Source: DL 248/1995 [anexo] art. 33 (vigor 2006-01-01). Grounds for aposentação, given the minimum service
time of the Estatuto da Aposentação (`minService`). `daysOutOfService`: days beyond the whole
months out of service. -/
def aposentacao (age service minService : Nat) (requests incapableAllHomologated disciplinary : Bool)
    (inPreAposentacao : Bool) (monthsOutOfService daysOutOfService : Nat) : Bool :=
  decide (service ≥ minService) &&
  ((decide (age ≥ 60) && requests) || incapableAllHomologated || disciplinary ||
   (inPreAposentacao && (decide (60 < monthsOutOfService) ||
      (monthsOutOfService == 60 && decide (0 < daysOutOfService)))))

/-- In pre-retirement: five years out of service to the day are not enough; twenty days more are. -/
example : aposentacao 58 36 36 false false false true 60 0 = false ∧
    aposentacao 58 36 36 false false false true 60 20 = true := by
  decide +kernel

/-! ## Service-time increase (art. 49) -/

/-- Source: DL 248/1995 [anexo] art. 49 (vigor 2006-01-01). Service time counted, in 10⁻⁵ day: effective time
plus 15 % of it, excluding the probation period, while in efectividade de serviço. -/
def countedService (effectiveDays probationDays : Nat) (inEffectiveService : Bool) : Int :=
  (effectiveDays : Int) * 100000 +
  (if inEffectiveService then scaled ((effectiveDays : Int) - min probationDays effectiveDays) 15000 else 0)

/-! ## Leaves (art. 59, 60, 61) and transitional art. 4 -/

/-- Source: DL 248/1995 [anexo] art. 59 n.º 1-3 (vigor 1900-01-01). A licença de prémio grant is valid if
deserved and the year's total stays ≤ 15 days; it may be enjoyed up to 12 months after the grant. -/
def premioGrantValid (deserved : Bool) (alreadyThisYear newDays : Nat) : Bool :=
  deserved && decide (alreadyThisYear + newDays ≤ 15)

/-- Source: DL 248/1995 [anexo] art. 59 n.º 3 (vigor 1900-01-01). Enjoyment window of a licença de prémio. -/
def premioEnjoyable (granted d : Date) : Bool := decide (granted ≤ d) && decide (d ≤ addYears granted 1)

/-- Source: DL 248/1995 [anexo] art. 60 (vigor 1900-01-01). Installation leave: up to 5 days, only on an effective
change of residence, at the comandante-geral's discretion. -/
def installationLeaveOk (days : Nat) (changeOfResidence granted : Bool) : Bool :=
  changeOfResidence && granted && decide (days ≤ 5)

/-- Source: DL 248/1995 [anexo] art. 61 n.º 1 (vigor 1900-01-01). LSVLD may be granted 5 years after entry. -/
def lsvldGrantable (ingresso d : Date) : Bool := decide (addYears ingresso 5 ≤ d)

/-- Source: DL 248/1995 [anexo] art. 61 n.º 2 (vigor 1900-01-01). Return may be requested after one year on LSVLD. -/
def lsvldReturnRequestable (licenceStart d : Date) : Bool := decide (addYears licenceStart 1 ≤ d)

/-- Source: DL 248/1995 [anexo] art. 61 n.º 3-4 (vigor 1900-01-01). While on LSVLD (incl. awaiting a vacancy) the
person may not use weapons, uniform or police ID. -/
def mayUseWeaponUniformId (onLsvld : Bool) : Bool := !onLsvld

/-- Source: DL 248/1995 [decreto] art. 4 (vigor 1900-01-01). Deadline for staff on licença ilimitada at entry
into force to return to service. -/
def ilimitadaReturnDeadline : Date := entryIntoForce.addDays 90

inductive IlimitadaOutcome | backInService | underLsvldRules
  deriving DecidableEq, Repr

/-- Source: DL 248/1995 [decreto] art. 4 (vigor 1900-01-01). Return within 90 days restores service; otherwise
LSVLD rules apply. -/
def ilimitadaOutcome (returned : Option Date) : IlimitadaOutcome :=
  match returned with
  | some r => if r ≤ ilimitadaReturnDeadline then .backInService else .underLsvldRules
  | none => .underLsvldRules

/-- Source: DL 248/1995 [decreto] art. 4 (vigor 1900-01-01). Under LSVLD rules the time already spent on licença
ilimitada counts: the one-year wait of art. 61 n.º 2 runs from the start of the licença ilimitada. -/
def transitionedReturnRequestable (ilimitadaStart d : Date) : Bool :=
  decide (ilimitadaReturnDeadline < d) && lsvldReturnRequestable ilimitadaStart d

/-! ## Theorems -/

/-- The 90-day window of art. 4 closed on 30 May 1996. -/
theorem ilimitada_deadline : ilimitadaReturnDeadline = ⟨1996, 5, 30⟩ := by decide +kernel

/-- The halving of art. 6 n.º 1 is spent: on or after 1 March 2001 the minimum for chefe is 60 months. -/
theorem art6_halving_spent (d : Date) (h : Date.mk 2001 3 1 ≤ d) (b : Bool) :
    minMonths .chefe d b = 60 := by
  unfold minMonths
  have h' : (Date.mk 2001 3 1).key ≤ d.key := h
  have : ¬ d < addYears entryIntoForce 5 := fun hl => by
    have hl' : d.key < (Date.mk 2001 3 1).key := hl
    simp only [Date.key] at h' hl'; omega
  simp [this, baseMinMonths]

/-- The halving only ever affects promotion to chefe. -/
theorem halving_only_chefe (t : Cat) (d : Date) (b : Bool) (h : t ≠ .chefe) :
    minMonths t d b = baseMinMonths t := by
  simp [minMonths, h]

/-- Minimum career from agente de 3.ª classe to inspector: 36+36+48+60+60+60 = 300 months (25 years). -/
theorem ladder_minimum :
    baseMinMonths .agente2 + baseMinMonths .agente1 + baseMinMonths .subchefe + baseMinMonths .chefe +
      baseMinMonths .subinspector + baseMinMonths .inspector = 300 := by decide

/-- From 2000, a candidate with the admission minimum (9.º ano) can never be promoted to subchefe. -/
theorem subchefe_needs_more_schooling (c : Candidate) (d : Date) (b : Bool) (p : Nat)
    (hy : 2000 ≤ d.y) (hs : c.schoolYears < 12) : eligible .subchefe c d b p = false := by
  have : ¬ (2000 > d.y) := by omega
  simp [eligible, subchefeSchooling, Nat.not_lt.mpr hy]
  intros; omega

/-- For chefes and subchefes the voluntary route (55 + 36) adds anything only at age 55. -/
theorem chefe_voluntary_only_at_55 (cat : Cat) (hc : cat = .chefe ∨ cat = .subchefe) (age service : Nat)
    (h : preAposentacao cat age service true false = true)
    (hn : preAposentacao cat age service false false = false) : age = 55 := by
  rcases hc with rfl | rfl <;> simp [preAposentacao, ageLimit] at h hn <;> omega

/-- At 60 an agent is forced into pré-aposentação and, with the minimum service, may request aposentação. -/
theorem agent_at_60_both_routes (service minService : Nat) (hs : service ≥ minService) :
    preAposentacao .agente1 60 service false false = true ∧
    aposentacao 60 service minService true false false false 0 0 = true := by
  simp [preAposentacao, ageLimit, aposentacao, hs]

/-- Art. 24 n.º 3: two 200-day impediments separated by 30 free days chain (400 > 365); with 31 free days the
chain restarts and inactivity is not reached. -/
theorem gap_cliff :
    inactivityHealth [(0, 199), (230, 429)] true = true ∧
    inactivityHealth [(0, 199), (231, 430)] true = false := by decide

/-- Art. 49 n.º 2: the probation period never earns the 15 % increase. -/
theorem probation_no_bonus (p : Nat) :
    countedService p p true = (p : Int) * 100000 := by
  simp [countedService, scaled]

/-- Art. 59: one cannot exceed 15 days of licença de prémio in a year. -/
theorem premio_cap (a n : Nat) (h : premioGrantValid true a n = true) : a + n ≤ 15 := by
  simpa [premioGrantValid] using h

end Law.Acts.DL_248_1995.P007
