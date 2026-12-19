import Law.Common

/-!
# DL 191/1992 — civic service of conscientious objectors, batch 007

## Articles formalized ([corpo])
3 (eligible host entities, private-entity requirements, placement priority), 4 (duration of obligations
and the four situations), 5 (extraordinary call-up, ≤ 2 months of refresher training), 6 (duration:
3-month training + Army period), 7 (15-day letter, 30-day return of the enrolment form), 8 (medical
examination: who may ask, 15-day window, Apto unless totally unfit), 10 (preferred placement year within
ages 18–22), 11 (placement within 6 months, ≥ 30 days' notice, 15-day complaint, 30-day decision, no
suspensive effect, prior protocol), 12 (3-month training, 15-day evaluation report), 14 (5-day
start/stop communication, monthly attendance, prior authorisation to travel abroad), 19 (duties; deferral
proof by 15 November), 21 (CNOC: 3-year renewable term, two ordinary meetings a month).

## Modelling choices and readings
* Dates use `Law.Date`; "anos" are calendar anniversaries (`plusYears`, a 29 February start is not
  normalised). Day-counted deadlines are `Nat` offsets from the trigger the article names.
* Art. 4: the situation on a given day is computed from the date the status was acquired, the placement
  date, the end of effective service and the birth year. Every situation is capped by n.º 1 (31 December
  of the year the objector turns 35).
* Art. 4 n.º 3 "por período não superior a um ano" is a limit on the wait for placement
  (`waitWithinLimit`).
* Art. 5 n.º 2: refresher periods are given in days; the length of "dois meses" in days is a parameter.
* Art. 6: the Army period (Lei 30/87 art. 27) is outside the batch and kept as a parameter in months.
* Art. 7 n.º 2: the 30 days for returning the form are counted from receipt of the letter; postal delay is
  an input. Art. 11 n.º 1: "seis meses" in days is a parameter bounded by 184 (the longest six consecutive
  months).
* Art. 21 n.º 2 "renováveis por período de igual duração": does not say how many times. Both readings
  (one renewal / unlimited) are encoded; `cnoc_readings_differ` gives the first case where they part.
* Judgment inputs ("interesse geral", "capacidade de organizar", absence of "prejuízos", ilegalidade,
  medical findings) are `Bool` inputs.

## Notes (not findings)
* Art. 4 n.º 5 vs n.º 1/n.º 6: the immediate-availability reserve lasts six years, but all obligations
  end at 31 December of the year of the 35th birthday. For an objector whose effective service ends less
  than six years before that, the reserve is truncated and the general reserve is never reached
  (`late_objector_never_general_reserve`). n.º 1 is the general cap, so this is coherent.
* Art. 11 n.º 3/4: the complaint decision (up to 15 + 30 = 45 days after notification) may come after
  the placement starts (notice can be exactly 30 days); n.º 4 says the complaint is not suspensive, so
  the objector serves meanwhile (`complaint_decision_may_postdate_start`).
* Art. 7 + 11 vs art. 4 n.º 3: the chain 15 + postal delay + 30 days + six months fits inside the one-year
  waiting limit whenever postal delay ≤ 136 days (`placement_chain_fits_year`).
* Art. 6 and art. 12 n.º 2 both fix the training period at three months (consistent); art. 3 n.º 2 b)
  and art. 4 n.º 5 cross-references (to arts. 6 and 5) point to the right articles.

## Left out
Art. 8 n.º 3 composition of the medical board and the report contents; art. 12 n.º 1, 3, 4 (grouping
and contents of training); art. 14 n.º 1 (applicable internal rules); art. 21 n.º 1 and 4 (seat,
competence by reference to Lei 7/92, rules of procedure).
-/

namespace Law.Acts.DL_191_1992.P007

open Law

/-- Same month and day, `k` years later (no 29 February normalisation). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 3 — host entities -/

inductive EntityKind | publica | privada
  deriving DecidableEq, Repr

structure Entity where
  kind : EntityKind
  /-- n.º 2 a): non-profit aims of general interest (national or local). -/
  nonProfitGeneralInterest : Bool
  /-- n.º 2 b): able to organise the training period of art. 6. -/
  canOrganiseTraining : Bool
  /-- n.º 2 c): complete years of existence. -/
  yearsOfExistence : Nat
  /-- n.º 3: pessoa colectiva de utilidade pública / utilidade pública administrativa / IPSS. -/
  utilidadePublicaOrIPSS : Bool
  deriving Repr

/-- Source: DL 191/1992 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Public entities, and private ones meeting n.º 2 a)–c) (≥ 3 years), may host civic service. -/
def eligibleHost (e : Entity) : Bool :=
  match e.kind with
  | .publica => true
  | .privada => e.nonProfitGeneralInterest && e.canOrganiseTraining && decide (3 ≤ e.yearsOfExistence)

/-- Source: DL 191/1992 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Among private entities, priority goes to utilidade pública (administrativa) bodies and IPSS. -/
def hasPlacementPriority (e : Entity) : Bool :=
  e.kind == .privada && eligibleHost e && e.utilidadePublicaOrIPSS

/-- Priority status never makes an ineligible private entity eligible. -/
theorem priority_requires_eligibility (e : Entity) :
    hasPlacementPriority e = true → eligibleHost e = true := by
  unfold hasPlacementPriority; cases eligibleHost e <;> simp

/-! ## Art. 4 — duration and situations -/

inductive Situacao
  | reservaRecrutamento | efetivoNormal | reservaDisponibilidadeImediata | reservaGeral
  deriving DecidableEq, Repr

/-- Source: DL 191/1992 [corpo] art. 4 n.º 1 (vigor 1999-09-02). Obligations end on 31 December of the year the objector turns 35. -/
def obligationsEnd (birthYear : Nat) : Date := ⟨birthYear + 35, 12, 31⟩

/-- Source: DL 191/1992 [corpo] art. 4 n.º 5 (vigor 1999-09-02). The immediate-availability reserve ends six years after the end of effective service. -/
def rdiEnd (endEffective : Date) : Date := plusYears endEffective 6

/-- Source: DL 191/1992 [corpo] art. 4 n.º 3 (vigor 1999-09-02). The wait in the recruitment reserve may not exceed one year. -/
def waitWithinLimit (statusAcquired placement : Date) : Bool :=
  decide (placement ≤ plusYears statusAcquired 1)

structure Timeline where
  birthYear : Nat
  statusAcquired : Date
  placement : Option Date
  endEffective : Option Date
  deriving Repr

/-- Source: DL 191/1992 [corpo] art. 4 n.º 2 (vigor 1999-09-02). Situation on `today` (n.º 3–6), `none` before the status or after the n.º 1 cap. -/
def situation (t : Timeline) (today : Date) : Option Situacao :=
  if today < t.statusAcquired ∨ obligationsEnd t.birthYear < today then none
  else match t.placement with
    | none => some .reservaRecrutamento
    | some p =>
      if today < p then some .reservaRecrutamento
      else match t.endEffective with
        | none => some .efetivoNormal
        | some e =>
          if today < e then some .efetivoNormal
          else if today < rdiEnd e then some .reservaDisponibilidadeImediata
          else some .reservaGeral

/-- If effective service ends less than six years before the year of the 35th birthday ends, the general
reserve is never reached: the n.º 1 cap cuts the immediate-availability reserve short. -/
theorem late_objector_never_general_reserve (t : Timeline) (e : Date) (today : Date)
    (he : t.endEffective = some e) (hlate : t.birthYear + 36 ≤ e.y + 6) :
    situation t today ≠ some .reservaGeral := by
  unfold situation
  by_cases h1 : today < t.statusAcquired ∨ obligationsEnd t.birthYear < today
  · simp [h1]
  · simp only [h1, if_false, he]
    have hcap : ¬ obligationsEnd t.birthYear < today := fun h => h1 (Or.inr h)
    cases t.placement with
    | none => simp
    | some p =>
      simp only
      by_cases h2 : today < p
      · simp [h2]
      · simp only [h2, if_false]
        by_cases h3 : today < e
        · simp [h3]
        · simp only [h3, if_false]
          have h4 : today < rdiEnd e := by
            have hc : ¬ (obligationsEnd t.birthYear).key < today.key := hcap
            simp only [obligationsEnd, Date.key] at hc
            show today.key < (rdiEnd e).key
            simp only [Date.key] at *
            simp only [rdiEnd, plusYears]
            have : (t.birthYear + 36) * 10000 ≤ (e.y + 6) * 10000 := Nat.mul_le_mul_right _ hlate
            omega
          simp [h4]

example : situation ⟨1960, ⟨1993, 1, 10⟩, some ⟨1993, 6, 1⟩, some ⟨1994, 9, 1⟩⟩ ⟨1995, 12, 31⟩
    = some .reservaDisponibilidadeImediata := by decide
example : situation ⟨1960, ⟨1993, 1, 10⟩, some ⟨1993, 6, 1⟩, some ⟨1994, 9, 1⟩⟩ ⟨1996, 1, 1⟩
    = none := by decide

/-! ## Art. 5 — extraordinary call-up -/

inductive CallPurpose | reciclagem | servicoEstadoExcecao
  deriving DecidableEq, Repr

/-- Source: DL 191/1992 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Only objectors in the immediate-availability or general reserve may be called up (by PM despacho), for refresher training or for service in a state of siege, emergency or war. -/
def mayBeCalledUp (s : Situacao) (purpose : CallPurpose) (pmDespacho : Bool)
    (stateOfSiegeEmergencyOrWar : Bool) : Bool :=
  pmDespacho &&
  (s == .reservaDisponibilidadeImediata || s == .reservaGeral) &&
  (match purpose with
   | .reciclagem => true
   | .servicoEstadoExcecao => stateOfSiegeEmergencyOrWar)

/-- Source: DL 191/1992 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Refresher periods (in days) total at most two months over the whole obligation. -/
def reciclagemWithinLimit (twoMonthsDays : Nat) (periods : List Nat) : Bool :=
  decide (periods.foldl (· + ·) 0 ≤ twoMonthsDays)

/-- Those in the recruitment reserve or in normal effective service can never be called up under art. 5. -/
theorem no_callup_outside_reserves (p : CallPurpose) (d w : Bool) :
    mayBeCalledUp .reservaRecrutamento p d w = false ∧ mayBeCalledUp .efetivoNormal p d w = false := by
  cases d <;> simp [mayBeCalledUp]

/-! ## Art. 6 / 12 — duration and training -/

/-- Source: DL 191/1992 [corpo] art. 6 (vigor 1900-01-01). Training period of three months. -/
def trainingMonths : Nat := 3

/-- Source: DL 191/1992 [corpo] art. 6 (vigor 1900-01-01). Total civic service = 3-month training + normal effective period equal to the Army's (parameter). -/
def totalServiceMonths (armyMonths : Nat) : Nat := trainingMonths + armyMonths

/-- Source: DL 191/1992 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Training before normal effective service lasts three months (general + specific phases). -/
def art12TrainingMonths : Nat := 3

/-- Art. 6 and art. 12 n.º 2 agree on the training length; civic service always exceeds the Army period by exactly it. -/
theorem training_consistent (army : Nat) :
    art12TrainingMonths = trainingMonths ∧ totalServiceMonths army = army + 3 := by
  simp [art12TrainingMonths, trainingMonths, totalServiceMonths, Nat.add_comm]

/-- Source: DL 191/1992 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Evaluation report due to the GSCOC within 15 days of the end of training. -/
def evaluationReportOnTime (daysAfterTrainingEnd : Nat) : Bool := decide (daysAfterTrainingEnd ≤ 15)

/-! ## Art. 7 — individual file -/

/-- Source: DL 191/1992 [corpo] art. 7 n.º 1 (vigor 1900-01-01). GSCOC sends the registered letter within 15 days of receiving the acta granting the status. -/
def letterOnTime (daysAfterActa : Nat) : Bool := decide (daysAfterActa ≤ 15)

/-- Source: DL 191/1992 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The objector returns the completed enrolment form within 30 days (counted from receipt of the letter). -/
def formReturnedOnTime (daysAfterReceipt : Nat) : Bool := decide (daysAfterReceipt ≤ 30)

/-! ## Art. 8 — medical examination -/

/-- Source: DL 191/1992 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Only objectors with a permanent disability or disease limiting all or some civic-service activities may ask for examination, within 15 days of receiving the enrolment form (n.º 2). -/
def mayRequestExam (permanentLimitingCondition : Bool) (daysAfterFormReceipt : Nat) : Bool :=
  permanentLimitingCondition && decide (daysAfterFormReceipt ≤ 15)

inductive ExamResult
  | inapto
  /-- Apto; `limited` = partial limitation to be considered in placement. -/
  | apto (limited : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 191/1992 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Unless the report finds total unfitness, the objector is Apto, with any partial limitation carried into placement. -/
def examOutcome (totalUnfitness partialLimitation : Bool) : ExamResult :=
  if totalUnfitness then .inapto else .apto partialLimitation

/-! ## Art. 10 — preferred year -/

/-- Source: DL 191/1992 [corpo] art. 10 n.º 1 (vigor 1900-01-01). A preferred placement year is admissible only within ages 18 to 22; n.º 2: it is honoured when it does not harm GSCOC's annual needs. -/
def preferenceHonoured (preferredAge : Nat) (harmsAnnualNeeds : Bool) : Bool :=
  decide (18 ≤ preferredAge ∧ preferredAge ≤ 22) && !harmsAnnualNeeds

/-! ## Art. 11 — placement -/

/-- Source: DL 191/1992 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Placement within six months (in days, parameter) of the form's return; n.º 5: after a protocol with the host entity. -/
def placementOnTime (sixMonthsDays daysAfterReturn : Nat) (protocolSigned : Bool) : Bool :=
  decide (daysAfterReturn ≤ sixMonthsDays) && protocolSigned

/-- Source: DL 191/1992 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Notice of placement at least 30 days in advance. -/
def noticeSufficient (daysNoticeBeforeStart : Nat) : Bool := decide (30 ≤ daysNoticeBeforeStart)

/-- Source: DL 191/1992 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Complaint admissible if grounded on illegality and filed within 15 days of notification. -/
def complaintAdmissible (groundedOnIllegality : Bool) (daysAfterNotification : Nat) : Bool :=
  groundedOnIllegality && decide (daysAfterNotification ≤ 15)

/-- Source: DL 191/1992 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Complaint decided within 30 days; no suspensive effect, so the placement starts on its date regardless. -/
def placementStartsDespiteComplaint (_complaintPending : Bool) : Bool := true

/-- Latest decision day (from notification) under n.º 3–4. -/
def latestDecisionDay (filedDay : Nat) : Nat := filedDay + 30

/-- With exactly 30 days' notice and a complaint on day 15, the lawful decision can come 15 days after the
placement started; n.º 4 (no suspensive effect) is what lets the service go ahead. -/
theorem complaint_decision_may_postdate_start :
    noticeSufficient 30 = true ∧ complaintAdmissible true 15 = true ∧ latestDecisionDay 15 > 30 ∧
    placementStartsDespiteComplaint true = true := by decide

/-- The chain art. 7 n.º 1 (15 days) + postal delay + art. 7 n.º 2 (30 days) + art. 11 n.º 1 (six months,
≤ 184 days) stays within the one-year limit of art. 4 n.º 3 whenever postal delay ≤ 136 days. -/
theorem placement_chain_fits_year (sixMonthsDays postal : Nat) (h6 : sixMonthsDays ≤ 184)
    (hp : postal ≤ 136) : 15 + postal + 30 + sixMonthsDays ≤ 365 := by omega

/-! ## Art. 14 — regime -/

/-- Source: DL 191/1992 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Host services report start and end of duties within 5 days of occurrence (attendance is reported monthly). -/
def startStopReportedOnTime (daysAfterEvent : Nat) : Bool := decide (daysAfterEvent ≤ 5)

/-- Source: DL 191/1992 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Travel abroad during service requires prior GSCOC authorisation. -/
def travelAbroadLawful (duringService authorisedBeforehand : Bool) : Bool :=
  !duringService || authorisedBeforehand

/-! ## Art. 19 — duties -/

/-- Source: DL 191/1992 [corpo] art. 19 d) (vigor 1900-01-01). If deferral was requested, proof that its grounds persist must be filed by 15 November of each year. -/
def deferralProofOnTime (year : Nat) (deferralRequested : Bool) (proofFiled : Option Date) : Bool :=
  !deferralRequested ||
    match proofFiled with
    | none => false
    | some d => decide (d.y = year) && decide (d ≤ ⟨year, 11, 15⟩)

/-- Source: DL 191/1992 [corpo] art. 19 a) (vigor 1900-01-01). Duties to the GSCOC while bound: report change of residence, return the enrolment form, appear when called, deferral proof (d)). -/
def dutiesMet (year : Nat) (residenceChangeReported formReturned appeared deferralRequested : Bool)
    (proofFiled : Option Date) : Bool :=
  residenceChangeReported && formReturned && appeared && deferralProofOnTime year deferralRequested proofFiled

/-! ## Art. 21 — CNOC -/

/-- Source: DL 191/1992 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Members serve 3-year terms, renewable for equal periods; `unlimitedRenewal` selects the reading of the renewal clause. -/
def cnocTermAllowed (unlimitedRenewal : Bool) (termNumber : Nat) : Bool :=
  decide (1 ≤ termNumber) && (unlimitedRenewal || decide (termNumber ≤ 2))

/-- Source: DL 191/1992 [corpo] art. 21 n.º 3 (vigor 1900-01-01). Two ordinary meetings a month (extraordinary ones on the president's call are extra). -/
def cnocOrdinaryMeetingsPerMonth : Nat := 2

/-- Total years a member may serve: 3 per term. -/
def cnocYears (terms : Nat) : Nat := 3 * terms

/-- The two readings of "renováveis por período de igual duração" part exactly from the third term (year 7). -/
theorem cnoc_readings_differ (n : Nat) :
    cnocTermAllowed true n ≠ cnocTermAllowed false n ↔ 3 ≤ n := by
  unfold cnocTermAllowed
  by_cases h : 1 ≤ n <;> by_cases h2 : n ≤ 2 <;> simp [h, h2] <;> omega

end Law.Acts.DL_191_1992.P007
