import Law.Common

/-!
# Portaria 185/2015 — driving instruction and driving-school operators (EEEC), batch 007

## Articles formalized (all [decreto])
3 (common road-safety module: 7 h minimum, first light licence only), 4 (specific module: 4 h, first heavy
licence), 5 (driving-theory module: 16 / +4 / +12 h, C1→C and D1→D exemption, 4 h/day platform cap),
6 (complementary modules 1+2+1+1 h, after half the practical hours, II after I), 7 (practical table of hours and
km, start conditions, night hours, two candidates at once, halving for C1/D1 holders, tutor exception),
8 (simulator: ≤ 25 % of hours, 1 h = 15 km), 10 (exam only after training, retake 5 h theory or 25 % practice,
4 h/day practical cap), 11 (records updated in 2 working days), 12 (transfer: 2 / 5-day periods, only hours
less than one year old count), 13 (cancellation grounds, written notice), 17 (transport companies: 15-day
prior communication, minimum structure), 18 (EEEC licence: requirements, 60-day tacit approval, 60-day efficacy
condition), 19 (opening of the first school: 10-day inspection request, > 500 m radius, 20-day inspection),
21 (opening hours 7–24 h, closed Sundays and holidays), 27 (provisional premises ≤ 6 months), 29 (transmission
by death: 20 / 10-day periods), 32 (residual 10-day period), 34 (10 % fee reduction online), 35 (180-day
adaptation), 36 (transitional rules), 38 (entry into force 90 days after 2015-06-23, opening rules next day).

## Modelling choices and readings
* Time in minutes, distance in km, so every 25 % / halving in the text is exact.
* Art. 5 n.º 2 b)/c) apply to every licence of those categories, a) only to the first licence; n.º 3 removes c)
  for C (holder of C1) and D (holder of D1).
* Art. 8 n.º 1 "até ao máximo 25 % das horas de formação" read as 25 % of the applicable minimum hours of
  art. 7 n.º 4 (the credit is "para efeitos da formação prática mínima obrigatória"). Km check kept exact
  (60·km + 15·simMinutes ≥ 60·required km).
* Art. 10 n.º 5 retake after a failed practical test: 25 % of the art. 7 n.º 4 amounts, literally (not of the
  halved art. 7 n.º 7 amounts) — see `retake_half_for_c1_holder`.
* Art. 12 n.º 2 "dois dias" / art. 12 n.º 3 / art. 29: no "úteis" in the text, so calendar days; art. 11 n.º 2
  says "dias úteis" — working days = Mon–Fri minus a holiday predicate (input).
* Art. 12 n.º 5 "há menos de um ano": anniversary of the session date strictly after the transfer date.
* Art. 17 n.º 1 "no prazo máximo de 15 dias, antes do início da atividade": two readings encoded — (main) at
  least 15 days in advance; (alt) within the 15 days preceding the start. `prior_comm_readings_differ`.
* Art. 18 n.º 9: the 60-day period has no stated trigger; read as from licence issuance.
* Art. 36 n.º 6: the 30-day period has no stated trigger; read as from entry into force (art. 38 n.º 1).
* Judgment facts (irregular behaviour, "sempre que possível", "consoante o motivo", "sem prejuízo de legislação
  especial") are Bool inputs.

## Notes (not findings)
* Art. 19 n.º 2 cites the licence "nos termos do n.º 6 do artigo anterior"; the licence is issued under art. 18
  n.º 7 (n.º 6 is about the prior transmission agreement). Wrong cross-reference, no change to the rule.
* Art. 18 n.º 9 / art. 19: a timely request (≤ 10 days) plus IMT's 20 days from payment of the fee fits inside the
  60-day efficacy window when the fee is paid at once (`inspection_fits_efficacy_window`); a late fee payment
  could push it out — the text does not fix when the inspection fee is paid.
* Getting C through C1 costs more practice than direct C (12+8 h vs 16 h; 220 vs 200 km) — `c_via_c1_costlier`.
* Arts. 35, 36 n.º 1 and n.º 6 are spent transitional periods (deadlines in 2015/2016, computed below).
* Art. 6 n.º 3 ("metade das horas de formação prática obrigatória") is satisfied at once under tutor-accompanied
  training, which has no minimum hours (art. 7 n.º 12).

## Findings
None.

## Left out
Contents of Annexes I–III, V, VI, IX (fee amounts), RHLC test contents, Lei 14/2014 requirements cited in
arts. 17–19 (encoded as Bool inputs only), IMT deliberations, record-keeping fields (art. 5 n.º 6, art. 7 n.º 8).
-/

namespace Law.Acts.Portaria_185_2015.P007

open Law

/-- Driving-licence categories named in the batch. -/
inductive Cat | A1 | A2 | A | B1 | B | C1 | C | D1 | D | C1E | D1E | CE | DE
  deriving DecidableEq, Repr

def Cat.all : List Cat := [.A1, .A2, .A, .B1, .B, .C1, .C, .D1, .D, .C1E, .D1E, .CE, .DE]

/-- Source: Portaria 185/2015 [decreto] art. 3 n.º 1 (vigor 2020-05-17). Categories whose theory starts with the common road-safety module. -/
def Cat.light : Cat → Bool
  | .A1 | .A2 | .A | .B1 | .B => true
  | _ => false

/-- Source: Portaria 185/2015 [decreto] art. 4 n.º 1 (vigor 2020-05-17). Categories whose theory starts with the specific (heavy) module. -/
def Cat.heavy : Cat → Bool
  | .C1 | .C | .D1 | .D => true
  | _ => false

def Cat.moto : Cat → Bool
  | .A1 | .A2 | .A => true
  | _ => false

/-! ### Art. 3 / 4 — road-safety modules -/

/-- Source: Portaria 185/2015 [decreto] art. 3 n.º 2 (vigor 2020-05-17). Minimum duration of the common module (minutes). -/
def commonModuleMin : Nat := 7 * 60

/-- Source: Portaria 185/2015 [decreto] art. 3 n.º 1, 5 (vigor 2020-05-17). Common module compulsory only for the first licence of A1/A2/A/B1/B; otherwise dispensed. -/
def commonModuleRequired (c : Cat) (firstLightLicence : Bool) : Bool := c.light && firstLightLicence

/-- Source: Portaria 185/2015 [decreto] art. 3 n.º 2 (vigor 2020-05-17). The module is complete when its minimum duration has been attended. -/
def commonModuleDone (attendedMin : Nat) : Bool := decide (commonModuleMin ≤ attendedMin)

/-- Source: Portaria 185/2015 [decreto] art. 4 n.º 2 (vigor 2020-05-17). Minimum duration of the specific module (minutes). -/
def specificModuleMin : Nat := 4 * 60

/-- Source: Portaria 185/2015 [decreto] art. 4 n.º 1, 4 (vigor 2020-05-17). Specific module compulsory for the first heavy-vehicle licence. -/
def specificModuleRequired (c : Cat) (firstHeavyLicence : Bool) : Bool := c.heavy && firstHeavyLicence

theorem modules_disjoint (c : Cat) (f g : Bool) :
    ¬ (commonModuleRequired c f = true ∧ specificModuleRequired c g = true) := by
  cases c <;> cases f <;> cases g <;> decide

/-! ### Art. 5 — driving-theory module -/

/-- Source: Portaria 185/2015 [decreto] art. 5 n.º 2-3 (vigor 1900-01-01). Minimum theory minutes: 16 h on the first licence, +4 h for A1/A2/A, +12 h for C1/C/D1/D unless C after C1 or D after D1. -/
def theoryMin (c : Cat) (firstLicence holdsC1 holdsD1 : Bool) : Nat :=
  (if firstLicence then 16 * 60 else 0)
  + (if c.moto then 4 * 60 else 0)
  + (if c.heavy && !(c == .C && holdsC1) && !(c == .D && holdsD1) then 12 * 60 else 0)

/-- Source: Portaria 185/2015 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Distance-learning platform: at most 4 hours a day per candidate. -/
def platformDailyOk (minutesToday : Nat) : Bool := decide (minutesToday ≤ 4 * 60)

/-- Source: Portaria 185/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Theory module only after the road-safety module(s) required of the candidate. -/
def theoryMayStart (c : Cat) (firstLight firstHeavy commonDone specificDone : Bool) : Bool :=
  (!commonModuleRequired c firstLight || commonDone) && (!specificModuleRequired c firstHeavy || specificDone)

theorem theory_c_after_c1_zero : theoryMin .C false true false = 0 := by decide
theorem theory_first_moto : theoryMin .A true false false = 20 * 60 := by decide

/-! ### Art. 6 — complementary modules -/

inductive Compl | risk1 | risk2 | distraction | eco
  deriving DecidableEq, Repr

/-- Source: Portaria 185/2015 [decreto] art. 6 n.º 1-2 (vigor 1900-01-01). Duration of each complementary module (minutes): 1 h each, Risk perception II 2 h. -/
def complMin : Compl → Nat
  | .risk2 => 120
  | _ => 60

/-- Source: Portaria 185/2015 [decreto] art. 6 n.º 3-4 (vigor 1900-01-01). A complementary module may be given once half the compulsory practical minutes are done; Risk II only after Risk I. -/
def complMayAttend (m : Compl) (practicalDoneMin practicalRequiredMin : Nat) (risk1Done : Bool) : Bool :=
  decide (practicalRequiredMin ≤ 2 * practicalDoneMin) && (m != .risk2 || risk1Done)

theorem compl_total : complMin .risk1 + complMin .risk2 + complMin .distraction + complMin .eco = 300 := by decide

/-! ### Art. 7 — practical training -/

/-- Source: Portaria 185/2015 [decreto] art. 7 n.º 4 (vigor 2026-07-21). Minimum driving (hours, km), cumulative, per category. -/
def practiceTable : Cat → Nat × Nat
  | .A1 => (12, 120) | .A2 => (12, 120) | .A => (12, 200) | .B1 => (12, 120) | .B => (32, 500)
  | .C1 => (12, 120) | .C => (16, 200) | .D1 => (14, 180) | .D => (18, 240)
  | .C1E => (8, 100) | .D1E => (8, 100) | .CE => (10, 120) | .DE => (10, 120)

/-- Source: Portaria 185/2015 [decreto] art. 7 n.º 4, 7, 12 (vigor 2026-07-21). Required (minutes, km): none under tutor; halved for C (holder of C1) and D (holder of D1). -/
def practiceReq (c : Cat) (tutor holdsC1 holdsD1 : Bool) : Nat × Nat :=
  if tutor then (0, 0)
  else
    let (h, km) := practiceTable c
    if (c == .C && holdsC1) || (c == .D && holdsD1) then (h * 60 / 2, km / 2) else (h * 60, km)

/-- Source: Portaria 185/2015 [decreto] art. 7 n.º 1, 3 (vigor 2026-07-21). Practice may start after the common module (light) / specific module (heavy); simultaneously with theory when dispensed from the common module. -/
def practiceMayStart (c : Cat) (dispensedCommon commonDone specificDone : Bool) : Bool :=
  if c.light then dispensedCommon || commonDone
  else if c.heavy then specificDone
  else true

/-- Source: Portaria 185/2015 [decreto] art. 7 n.º 5 (vigor 2026-07-21). Night driving to be included where possible (minutes): 2 h for B, 1 h for every other category. -/
def nightMin (c : Cat) (possible : Bool) : Nat :=
  if !possible then 0 else if c == .B then 120 else 60

/-- Source: Portaria 185/2015 [decreto] art. 7 n.º 6 (vigor 2026-07-21). Two A1/A2/A candidates at once only if each has done half the hours and half the km of n.º 4. -/
def twoCandidatesOk (c : Cat) (doneMin doneKm : Nat) : Bool :=
  c.moto && decide ((practiceTable c).1 * 60 ≤ 2 * doneMin) && decide ((practiceTable c).2 ≤ 2 * doneKm)

/-- Source: Portaria 185/2015 [decreto] art. 7 n.º 11 (vigor 2026-07-21). Lessons start at the school's premises, except on the day of the practical test. -/
def lessonStartOk (atSchool testDay : Bool) : Bool := atSchool || testDay

theorem table_halving_exact (c : Cat) :
    (practiceTable c).1 * 60 % 2 = 0 ∧ (practiceTable c).2 % 4 = 0 := by cases c <;> decide

/-- Path dependence: C1 then C needs more practice than C directly. -/
theorem c_via_c1_costlier :
    (practiceReq .C1 false false false).1 + (practiceReq .C false true false).1 > (practiceReq .C false false false).1 ∧
    (practiceReq .C1 false false false).2 + (practiceReq .C false true false).2 > (practiceReq .C false false false).2 := by
  decide

theorem trailer_less_than_base :
    (practiceTable .C1E).1 < (practiceTable .C1).1 ∧ (practiceTable .CE).1 < (practiceTable .C).1 ∧
    (practiceTable .DE).1 < (practiceTable .D).1 := by decide

/-! ### Art. 8 — simulators -/

/-- Source: Portaria 185/2015 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Simulator minutes credited: at most 25 % of the required minutes. -/
def simCredit (reqMin simMin : Nat) : Nat := min simMin (reqMin / 4)

/-- Source: Portaria 185/2015 [decreto] art. 8 n.º 1, 3 (vigor 1900-01-01). Minimum practice met (art. 7 n.º 4) counting supervised simulator time, each simulator hour worth 15 km. -/
def practiceMet (c : Cat) (tutor holdsC1 holdsD1 : Bool) (roadMin roadKm simMin : Nat) (supervised : Bool) : Bool :=
  let r := practiceReq c tutor holdsC1 holdsD1
  let s := if supervised then simCredit r.1 simMin else 0
  decide (r.1 ≤ roadMin + s) && decide (60 * r.2 ≤ 60 * roadKm + 15 * s)

/-- Even with the full simulator credit, a B candidate must still drive 24 h and 380 km on the road. -/
theorem b_sim_max :
    practiceMet .B false false false (24 * 60) 380 (8 * 60) true = true ∧
    practiceMet .B false false false (24 * 60) 379 (100 * 60) true = false ∧
    practiceMet .B false false false (24 * 60 - 1) 500 (100 * 60) true = false := by decide

/-! ### Art. 10 — exam access, retake, daily cap -/

/-- Source: Portaria 185/2015 [decreto] art. 10 n.º 4 (vigor 2026-07-21). Exam tests only after successful completion of training, except under tutor. -/
def examAllowed (tutor trainingPassed : Bool) : Bool := tutor || trainingPassed

/-- Source: Portaria 185/2015 [decreto] art. 10 n.º 5 (vigor 2026-07-21). After failing the theory test: 5 more theory hours (minutes). -/
def retakeTheoryMin : Nat := 5 * 60

/-- Source: Portaria 185/2015 [decreto] art. 10 n.º 5 (vigor 2026-07-21). After failing the practical test: 25 % of the art. 7 n.º 4 hours (minutes) and km. -/
def retakePractice (c : Cat) : Nat × Nat :=
  ((practiceTable c).1 * 60 / 4, (practiceTable c).2 / 4)

/-- Source: Portaria 185/2015 [decreto] art. 10 n.º 6 (vigor 2026-07-21). Practical training at most 4 hours a day. -/
def practicalDailyOk (minutesToday : Nat) : Bool := decide (minutesToday ≤ 4 * 60)

theorem retake_exact (c : Cat) :
    4 * (retakePractice c).1 = (practiceTable c).1 * 60 ∧ 4 * (retakePractice c).2 = (practiceTable c).2 := by
  cases c <;> decide

/-- For a C1 holder taking C, the retake (25 % of the full C row) is half of that candidate's own requirement. -/
theorem retake_half_for_c1_holder :
    2 * (retakePractice .C).1 = (practiceReq .C false true false).1 ∧
    2 * (retakePractice .C).2 = (practiceReq .C false true false).2 := by decide

/-- With the 4 h daily cap, B practice needs at least 8 days of road driving (with no simulator). -/
theorem b_min_days (days : Nat) (perDay : Nat → Nat) (hcap : ∀ i, perDay i ≤ 240)
    (hmet : (practiceReq .B false false false).1 ≤ (List.range days).foldr (fun i acc => perDay i + acc) 0) :
    8 ≤ days := by
  have hb : ∀ n, (List.range n).foldr (fun i acc => perDay i + acc) 0 ≤ 240 * n := by
    intro n
    induction n with
    | zero => simp
    | succ k ih =>
      rw [List.range_succ, List.foldr_append]
      have h1 : ∀ (l : List Nat) (a : Nat),
          l.foldr (fun i acc => perDay i + acc) a = l.foldr (fun i acc => perDay i + acc) 0 + a := by
        intro l; induction l with
        | nil => simp
        | cons x xs ihl => intro a; simp only [List.foldr_cons]; rw [ihl]; omega
      simp only [List.foldr_cons, List.foldr_nil]
      rw [h1]; have := hcap k; omega
  have := hb days
  have hr : (practiceReq .B false false false).1 = 1920 := by decide
  omega

/-! ### Art. 11 — record update -/

/-- Next working day strictly after `t` (Mon–Fri, not a holiday); bounded search. -/
def nextWorkingDay (hol : Date → Bool) (t : Date) : Date :=
  go 10 (t.addDays 1)
where
  go : Nat → Date → Date
  | 0, d => d
  | n + 1, d => if d.weekday < 5 && !hol d then d else go n (d.addDays 1)

def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingDay hol (addWorkingDays hol t k)

/-- Source: Portaria 185/2015 [decreto] art. 11 n.º 1-2 (vigor 2026-07-21). Records updated at most 2 working days after the event (not required in the school's app under tutor). -/
def recordOnTime (hol : Date → Bool) (tutor : Bool) (event updated : Date) : Bool :=
  tutor || decide (updated ≤ addWorkingDays hol event 2)

def noHolidays : Date → Bool := fun _ => false

/-- An event on Friday 2026-12-11 must be recorded by Tuesday 2026-12-15. -/
example : addWorkingDays noHolidays ⟨2026, 12, 11⟩ 2 = ⟨2026, 12, 15⟩ := by decide +kernel

/-! ### Art. 12 / 13 — transfer and cancellation -/

/-- Source: Portaria 185/2015 [decreto] art. 12 n.º 2 (vigor 1900-01-01). New school's director informs IMT and origin school within 2 days of the transfer. -/
def transferNoticeOnTime (transfer notice : Date) : Bool := decide (notice ≤ transfer.addDays 2)

/-- Source: Portaria 185/2015 [decreto] art. 12 n.º 3-4 (vigor 1900-01-01). Origin director sends medical certificate and record within 5 days of that notice; otherwise the destination director reports to IMT. -/
def originDefaultReportable (notice : Date) (sent : Option Date) (today : Date) : Bool :=
  match sent with
  | some s => decide (notice.addDays 5 < s)
  | none => decide (notice.addDays 5 < today)

def addYear (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Source: Portaria 185/2015 [decreto] art. 12 n.º 5 (vigor 1900-01-01). On transfer only hours given less than one year ago count. -/
def hourCountsOnTransfer (session transfer : Date) : Bool := decide (transfer < addYear session)

/-- Source: Portaria 185/2015 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Same one-year rule on cancellation of enrolment. -/
def hourCountsOnCancellation (session cancellation : Date) : Bool := hourCountsOnTransfer session cancellation

/-- Source: Portaria 185/2015 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Director may cancel: irregular behaviour harming teaching, > 30 days away without notice, or 5 scheduled lessons missed without notice. -/
def cancellationGround (irregular : Bool) (daysAwayNoNotice missedScheduledNoNotice : Nat) : Bool :=
  irregular || decide (30 < daysAwayNoNotice) || decide (5 ≤ missedScheduledNoNotice)

/-- Source: Portaria 185/2015 [decreto] art. 13 n.º 1-3 (vigor 1900-01-01). Cancellation is effective by the candidate's own initiative, or on a director ground once notified in writing. -/
def cancellationEffective (candidateInitiative : Bool) (irregular : Bool) (daysAway missed : Nat)
    (writtenNotice : Bool) : Bool :=
  candidateInitiative || (cancellationGround irregular daysAway missed && writtenNotice)

theorem thirty_days_not_enough : cancellationGround false 30 4 = false ∧ cancellationGround false 31 0 = true := by
  decide

/-! ### Art. 17 — transport companies -/

/-- Source: Portaria 185/2015 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Main reading: prior communication at least 15 days before the start of activity. -/
def priorCommOnTime (comm start : Date) : Bool := decide (comm.toDays + 15 ≤ start.toDays)

/-- Source: Portaria 185/2015 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Alternative reading: communication within the 15 days preceding the start. -/
def priorCommOnTimeAlt (comm start : Date) : Bool :=
  decide (comm.toDays < start.toDays) && decide (start.toDays ≤ comm.toDays + 15)

theorem prior_comm_readings_differ :
    priorCommOnTime ⟨2025, 1, 1⟩ ⟨2025, 3, 1⟩ = true ∧ priorCommOnTimeAlt ⟨2025, 1, 1⟩ ⟨2025, 3, 1⟩ = false ∧
    priorCommOnTime ⟨2025, 2, 25⟩ ⟨2025, 3, 1⟩ = false ∧ priorCommOnTimeAlt ⟨2025, 2, 25⟩ ⟨2025, 3, 1⟩ = true := by
  decide

/-- Source: Portaria 185/2015 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Minimum structure: ≥ 1 training centre, a coordinator certified as school director, trainers certified as category D instructors. -/
def transportCompanyStructureOk (centres : Nat) (coordinatorCertified : Bool) (trainers certifiedD : Nat) : Bool :=
  decide (1 ≤ centres) && coordinatorCertified && decide (1 ≤ trainers) && decide (certifiedD = trainers)

/-! ### Art. 18 / 19 — EEEC licence and first school -/

/-- Source: Portaria 185/2015 [decreto] art. 18 n.º 2 e), 3, 4, 6 (vigor 1900-01-01). Licensing requirements: ≥ 1 school indicated, constituted, idoneity, tax/social security, no incompatibility, technical capacity; an acquired school needs the seller's regularised tax status. -/
def licenceRequirementsMet (schools : Nat) (constituted idoneous taxOk notIncompatible capacity : Bool)
    (acquired priorAgreement sellerTaxOk : Bool) : Bool :=
  decide (1 ≤ schools) && constituted && idoneous && taxOk && notIncompatible && capacity &&
    (!acquired || (priorAgreement && sellerTaxOk))

/-- Source: Portaria 185/2015 [decreto] art. 18 n.º 7 (vigor 1900-01-01). Tacit approval 60 days after payment of the fee if IMT has not decided. -/
def tacitlyApproved (feePaid today : Date) (expressDecision : Bool) : Bool :=
  !expressDecision && decide (feePaid.addDays 60 ≤ today)

/-- Source: Portaria 185/2015 [decreto] art. 18 n.º 9 (vigor 1900-01-01). Licence effective only if a school opens and operates within 60 days (from issuance, our reading). -/
def licenceEffective (issued : Date) (opened : Option Date) : Bool :=
  match opened with
  | some o => decide (o.toDays ≤ issued.toDays + 60)
  | none => false

/-- Source: Portaria 185/2015 [decreto] art. 19 n.º 2 (vigor 1900-01-01). For a new first school, inspection requested within 10 days of the licence. -/
def inspectionRequestOnTime (issued request : Date) : Bool := decide (request.toDays ≤ issued.toDays + 10)

/-- Source: Portaria 185/2015 [decreto] art. 19 n.º 2 c) (vigor 1900-01-01). New school more than 500 m from every existing school. -/
def locationOk (distancesM : List Nat) : Bool := distancesM.all (fun d => decide (500 < d))

/-- Source: Portaria 185/2015 [decreto] art. 19 n.º 4 (vigor 1900-01-01). IMT inspects within 20 days of payment of the fee (day number). -/
def inspectionDueDay (feePaid : Date) : Nat := feePaid.toDays + 20

theorem exactly_500_refused : locationOk [500] = false ∧ locationOk [501, 2000] = true := by decide

/-- A timely request with the fee paid on the request day gives an inspection due by licence + 30 days,
inside the 60-day efficacy window of art. 18 n.º 9. -/
theorem inspection_fits_efficacy_window (issued request : Date)
    (h : inspectionRequestOnTime issued request = true) :
    inspectionDueDay request ≤ issued.toDays + 30 ∧ inspectionDueDay request < issued.toDays + 60 := by
  simp only [inspectionRequestOnTime, decide_eq_true_eq] at h
  unfold inspectionDueDay
  omega

/-! ### Art. 21 — opening hours -/

/-- Source: Portaria 185/2015 [decreto] art. 21 (vigor 1900-01-01). Opening not before 07:00, closing not after 24:00 (minutes from midnight), closed Sundays and holidays, save special legislation. -/
def openingOk (specialLaw : Bool) (hol : Date → Bool) (day : Date) (openMin closeMin : Nat) : Bool :=
  specialLaw ||
    (decide (7 * 60 ≤ openMin) && decide (closeMin ≤ 24 * 60) && decide (openMin ≤ closeMin) &&
      decide (day.weekday ≠ 6) && !hol day)

/-- 2026-12-13 is a Sunday: closed even within hours. -/
example : openingOk false noHolidays ⟨2026, 12, 13⟩ (9 * 60) (18 * 60) = false := by decide

/-! ### Art. 27 — provisional premises -/

/-- Source: Portaria 185/2015 [decreto] art. 27 n.º 2-3 (vigor 1900-01-01). Temporary operation in provisional premises needs authorisation and lasts at most 6 months. -/
def provisionalOk (authorised : Bool) (months : Nat) : Bool := authorised && decide (months ≤ 6)

/-! ### Art. 29 — transmission on death -/

/-- Source: Portaria 185/2015 [decreto] art. 29 n.º 1 b) (vigor 1900-01-01). The heir meets the EEEC requirements or appoints a business manager who does. -/
def deathSuccessionOk (heirQualified managerQualified : Bool) : Bool := heirQualified || managerQualified

/-- Source: Portaria 185/2015 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Partition communicated to IMT within 20 days of it. -/
def partitionCommOnTime (partition comm : Date) : Bool := decide (comm.toDays ≤ partition.toDays + 20)

/-- Source: Portaria 185/2015 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Heirs register the school within 10 days of IMT's notification. -/
def heirRegistrationOnTime (notified registered : Date) : Bool :=
  decide (registered.toDays ≤ notified.toDays + 10)

/-! ### Art. 32 — residual period -/

/-- Source: Portaria 185/2015 [decreto] art. 32 (vigor 1900-01-01). EEEC communications without a specific period: 10 days. -/
def commPeriod (specific : Option Nat) : Nat := specific.getD 10

/-! ### Art. 34 — fees -/

/-- Source: Portaria 185/2015 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Requests through the electronic platform pay 90 % of the Annex IX fee (exact, units of 10⁻⁵ cent). -/
def feeDue (annexFee : Cents) (online : Bool) : Int :=
  if online then scaled annexFee (100000 - 10000) else scaled annexFee 100000

theorem online_cheaper (f : Cents) (hf : 0 < f) : feeDue f true < feeDue f false := by
  simp only [feeDue, scaled]
  unfold Cents at *
  simp
  omega

/-! ### Art. 38 / 35 / 36 — entry into force and transitional periods -/

/-- Publication date of the Portaria (DR n.º 120/2015, Série I, 2015-06-23). -/
def publication : Date := ⟨2015, 6, 23⟩

/-- Source: Portaria 185/2015 [decreto] art. 38 n.º 1 (vigor 1900-01-01). General entry into force: 90 days after publication. -/
def entryIntoForce : Date := publication.addDays 90

/-- Source: Portaria 185/2015 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Rules on opening, alteration and relocation of schools: day after publication. -/
def entryIntoForceOpening : Date := publication.addDays 1

/-- Source: Portaria 185/2015 [decreto] art. 38 n.º 3 (vigor 1900-01-01). Monitoring device compulsory only once the IMT deliberation of art. 7 n.º 10 is published. -/
def monitoringDeviceCompulsory (deliberationPublished : Option Date) (today : Date) : Bool :=
  match deliberationPublished with
  | some d => decide (d < today)
  | none => false

/-- Source: Portaria 185/2015 [decreto] art. 35 (vigor 1900-01-01). Schools inform IMT of the training-app password within 180 days of entry into force. -/
def passwordDeadline : Date := entryIntoForce.addDays 180

/-- Source: Portaria 185/2015 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Simulator / virtual-room approvals lapse unless adapted and specified within 30 days of entry into force. -/
def simulatorApprovalLapses (adaptedOn : Option Date) : Bool :=
  match adaptedOn with
  | some d => decide (entryIntoForce.addDays 30 < d)
  | none => true

/-- Source: Portaria 185/2015 [decreto] art. 36 n.º 5 (vigor 1900-01-01). Old instruction-vehicle badges stay usable if the municipality shown is the school's. -/
def oldBadgeUsable (badgeMunicipality schoolMunicipality : Nat) : Bool := badgeMunicipality == schoolMunicipality

/-- Source: Portaria 185/2015 [decreto] art. 36 n.º 6 (vigor 1900-01-01). 30 days to comply with art. 25 n.º 7 (from entry into force, our reading). -/
def art25n7Deadline : Date := entryIntoForce.addDays 30

theorem entry_dates :
    entryIntoForce = ⟨2015, 9, 21⟩ ∧ entryIntoForceOpening = ⟨2015, 6, 24⟩ ∧
    passwordDeadline = ⟨2016, 3, 19⟩ ∧ art25n7Deadline = ⟨2015, 10, 21⟩ := by
  decide +kernel

end Law.Acts.Portaria_185_2015.P007
