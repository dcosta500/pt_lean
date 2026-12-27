import Law.Common

/-!
# Lei 117/2015, Anexo II (Estatuto da Ordem dos Médicos, regras disciplinares): prescription, sanctions,
# grading, suspended sanctions, fines, preventive suspension, rehabilitation (batch 024)

## Articles formalized
* 6 (prescription of disciplinary proceedings): 5 years from the act, longer criminal period, start by kind of
  infraction, 1 year from knowledge or complaint without proceedings, suspension, interruption, absolute cap of the
  normal period plus one half.
* 13 (sanctions): the four sanctions, suspension up to 10 years, the case description of each sanction, the
  two-thirds majority for suspension over 5 years and for expulsion, interdiction for providers in free provision of
  services, duty not discharged by serving the sanction.
* 14 (grading): attenuating and aggravating circumstances, recidivism (3 years), accumulation, the damage threshold
  (half of the alçada da Relação, a parameter), one sanction per unit, the 15-day default on a fine (n.º 7).
* 17 (suspended sanctions): only sanctions below suspension, for 3 to 5 years, ending on a new conviction.
* 18 (suspension over 2 years and expulsion): optional public hearing, two thirds of the members of the organ.
* 21 (fines): 15 days from the start of effects, suspension of registration on default, lifted only on payment.
* 23 (prescription of sanctions): 2 years (advertência, censura), 5 years (suspensão, expulsão), from the day after the
  decision becomes final.
* 28 (preventive suspension): after hearing (or non-appearance), two thirds of the members, only for infractions
  punishable by suspension or expulsion, at most 6 months, deducted from a suspension.
* 32 (rehabilitation): 10 years after expulsion, on request, four cumulative conditions; public exams when the
  expulsion was based on art. 13 n.º 6 b); possible limitation to certain medical acts.

## Modelling choices and readings
* Year-scale periods are in months, day-scale periods in day indices (`Nat`). Judgment facts (culpa, "incompetência
  notória", "boa conduta", "riscos para a saúde") are `Bool` inputs. The alçada da Relação and the annual quota are
  parameters (cents).
* Exception, art. 14 n.º 2 a): «por um período superior a cinco anos» is five years and one day, so
  the input has the whole months and the days beyond them. The text does not say whether interrupted
  periods add up: the input is the period the caller counts.
* 6 n.º 9: "desde o seu início" is read as the start of the prescription period (n.º 3/4); the normal period is that
  of n.º 1–2 (the criminal period when longer). Time counted is elapsed time less suspension (n.º 6, 7).
* 13 n.º 2–4, 6: the case descriptions are encoded literally (`fitsAdvertencia` … `fitsExpulsao`). Art. 1 n.º 2 b)
  (read in this session) defines a grave infraction as one committed "com dolo ou culpa grave".
* 13 n.º 5 and 18 n.º 2 are both necessary conditions; `deliberationOk` requires both.
* 21 and 14 n.º 7: art. 20 n.º 1 (read in this session) makes effects start the day after the decision becomes final.
  Both 15-day windows are encoded with the same counting convention (end = trigger + 15).

## Notes (not findings)
* 13 n.º 5 is idle: every suspension over 5 years is also over 2 years, so art. 18 n.º 2 already requires two thirds
  of the members (`art18_subsumes_art13_n5`); 13 n.º 7 repeats 18 n.º 2 for expulsion.
* 13 n.º 8 cites "as sanções previstas nos n.os 5 e 6": read literally that is suspension over 5 years (n.º 5) and
  expulsion (n.º 6), so a shorter suspension has no interdiction form (`lps_literal_gap`); presumably alíneas c) and
  d) of n.º 1 are meant. Harmless: n.º 4 already defines suspension as total withdrawal from practising medicine.
* 13 n.º 4 describes suspension as for grave infractions "praticadas com negligência grosseira ou dolo eventual";
  a grave infraction with direct intent fits no description literally unless it is a listed cause
  (`direct_intent_fits_nothing`). The listed causes are "entre outras" and the a fortiori reading is obvious, so this
  is a note. n.º 4 d) (crime > 1 year) and n.º 6 a) (culpa grave, crime > 3 years) overlap
  (`suspension_expulsion_overlap`); the choice is left to grading.
* 14 n.ºs 4 and 5 are shifted by one letter: n.º 4 defines "alínea d)" (acumulação) with the recidivism test and
  n.º 5 defines "alínea e)" (infraction during a sanction) with the accumulation test, leaving c) (reincidência)
  undefined. All are aggravating circumstances with the same effect; the set of aggravated cases is the same under
  both readings (`aggravated_same_both_readings`). Encoded with the evident intent.
* 14 n.º 7 refers to a "multa" although art. 13 has none; the fine is the accessory sanction of art. 15 n.º 1 a)
  (read in this session). 14 n.º 7 counts 15 days from the final decision, art. 21 n.º 1 from the start of effects
  (the next day), so under one counting convention the windows differ by one day (`fine_windows_differ_by_one`);
  14 n.º 7 is a discretionary request of the conselho superior, 21 n.º 2 a mandatory suspension. Both lead to
  suspension of registration; a note.
* 17 vs 23: a suspended advertência or censura (3–5 years) prescribes 2 years after the decision becomes final, so
  if the suspension is later revoked under 17 n.º 2 the sanction may already have prescribed
  (`suspended_sanction_outlives_prescription`). Art. 12 sends procedural gaps to the LTFP; a note.
* 6 n.º 8 lets the notification of the instauração interrupt the n.º 5 period, which can only run while no
  proceedings were opened; harmless.

## Findings
None.

## Left out
13 n.º 1 a)–d) beyond the list itself (content of each sanction), 14 n.º 1 (general grading factors, pure judgment),
18 n.º 1 details of the regulation, 21 n.º 2 communication, 32 n.º 3 scope of the limited rehabilitation.
-/

namespace Law.Acts.Lei_117_2015.P024

open Law

/-! ## Prescription of disciplinary proceedings (art. 6). Time in months. -/

/-- Kind of infraction (art. 6 n.º 4). -/
inductive InfractionKind | instantaneous | continued | permanent
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo2] art. 6 n.º 1, 3 e 4 (vigor 1900-01-01). Start of the period: the act
(instantaneous), the last act (continued), the day consummation ceases (permanent). -/
def periodStart (k : InfractionKind) (act lastAct cessation : Nat) : Nat :=
  match k with
  | .instantaneous => act
  | .continued => lastAct
  | .permanent => cessation

/-- Source: Lei 117/2015 [anexo2] art. 6 n.º 1 e 2 (vigor 1900-01-01). Normal period: 60 months, or the longer
limitation period of the crime the same facts constitute. -/
def normalPeriod (criminalPeriod : Option Nat) : Nat :=
  match criminalPeriod with
  | some p => max 60 p
  | none => 60

/-- Source: Lei 117/2015 [anexo2] art. 6 n.º 6, 7 e 8 (vigor 1900-01-01). Counted time since the last start or
interruption (notification of the instauração or of the acusação), less the time suspended. -/
def counted (now restart suspended : Nat) : Nat := now - restart - suspended

/-- State of a disciplinary matter for the purpose of art. 6. -/
structure ProcState where
  criminalPeriod : Option Nat
  start : Nat            -- n.º 3/4 start of the period
  lastInterruption : Option Nat  -- n.º 8: last notification of instauração or acusação
  knowledge : Option Nat -- n.º 5: knowledge by the competent organ or complaint under art. 10 n.º 1
  instituted : Bool      -- proceedings opened
  suspended : Nat        -- n.º 6: months the period was suspended
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo2] art. 6 n.º 1, 2, 5, 6, 7, 8 e 9 (vigor 1900-01-01). Proceedings have prescribed:
the normal period ran since the start or last interruption; or 12 months ran since knowledge without proceedings;
or, in any case, the normal period plus one half ran since the start (less suspension). -/
def prescribed (s : ProcState) (now : Nat) : Bool :=
  let p := normalPeriod s.criminalPeriod
  let restart := match s.lastInterruption with | some i => max s.start i | none => s.start
  decide (p ≤ counted now restart s.suspended)
  || (match s.knowledge with
      | some k => !s.instituted && decide (12 ≤ counted now k s.suspended)
      | none => false)
  || decide (3 * p ≤ 2 * counted now s.start s.suspended)

/-- Interruptions cannot keep proceedings alive: without a criminal period, 90 months (plus suspension) after the
start, proceedings have always prescribed. -/
theorem absolute_cap_90 (s : ProcState) (now : Nat) (hc : s.criminalPeriod = none)
    (h : s.start + s.suspended + 90 ≤ now) : prescribed s now = true := by
  unfold prescribed normalPeriod counted
  simp only [hc, Bool.or_eq_true, decide_eq_true_eq]
  right; omega

/-- An interruption does extend the period below the cap: an act at month 0 with the instauração notified at
month 50 has not prescribed at month 70, though more than 60 months have passed. -/
theorem interruption_extends :
    prescribed ⟨none, 0, some 50, none, true, 0⟩ 70 = false ∧
    prescribed ⟨none, 0, none, none, true, 0⟩ 70 = true := by decide

/-! ## Sanctions (art. 13) -/

/-- The sanctions of art. 13 n.º 1 (suspension in months). -/
inductive Sanction | advertencia | censura | suspensao (months : Nat) | expulsao
  deriving DecidableEq, Repr

/-- Severity order of art. 13 n.º 1. -/
def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .censura => 1 | .suspensao _ => 2 | .expulsao => 3

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 1 (vigor 1900-01-01). Valid sanction: suspension of at most
10 years (120 months). -/
def Sanction.valid : Sanction → Bool
  | .suspensao m => 1 ≤ m && m ≤ 120
  | _ => true

/-- Degree of fault. -/
inductive Fault | negligenciaLeve | negligencia | negligenciaGrosseira | doloEventual | doloDireto
  deriving DecidableEq, Repr

/-- Facts relevant to the choice of sanction (art. 13 n.º 2–6). -/
structure Facts where
  fault : Fault
  culpaLeve : Bool
  culpaGrave : Bool
  grave : Bool                 -- infraction is grave (art. 1 n.º 2 b))
  disobedienceBoundPowers : Bool       -- n.º 4 a)
  protectiveDutyViolated : Bool        -- n.º 4 b)
  higherSanctionDue : Bool             -- n.º 4 b) "quando não lhe deva corresponder sanção superior"
  concealsIllegalPractice : Bool       -- n.º 4 c)
  crimeMaxPrisonMonths : Option Nat    -- n.º 4 d), n.º 6 a): maximum prison term of the crime
  notoriousIncompetenceDanger : Bool   -- n.º 6 b)
  personalityRightsViolation : Bool    -- n.º 6 c)
  gravelyAffectsDignity : Bool         -- n.º 6 d)
  deriving DecidableEq, Repr

/-- Crime punishable with prison over `m` months. -/
def crimeOver (f : Facts) (m : Nat) : Bool :=
  match f.crimeMaxPrisonMonths with
  | some p => m < p
  | none => false

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 2 (vigor 1900-01-01). Advertência: infraction with culpa leve. -/
def fitsAdvertencia (f : Facts) : Bool := f.culpaLeve

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 3 (vigor 1900-01-01). Censura: light infractions committed with
negligence. -/
def fitsCensura (f : Facts) : Bool :=
  !f.grave && (f.fault == .negligencia || f.fault == .negligenciaLeve)

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 4 a)–d) (vigor 1900-01-01). The listed causes of suspension. -/
def suspensionCause (f : Facts) : Bool :=
  f.disobedienceBoundPowers || (f.protectiveDutyViolated && !f.higherSanctionDue) ||
  f.concealsIllegalPractice || crimeOver f 12

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 4 (vigor 1900-01-01). Suspension: grave infractions committed with
gross negligence or eventual intent, or one of the listed causes ("entre outras"). -/
def fitsSuspensao (f : Facts) : Bool :=
  (f.grave && (f.fault == .negligenciaGrosseira || f.fault == .doloEventual)) || suspensionCause f

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 6 a)–d) (vigor 1900-01-01). Expulsion: culpa grave and a crime
punishable over 3 years; notorious incompetence with grave danger; concealment of or participation in violation of
patients' personality rights; infraction gravely affecting dignity that removes fitness to practise. -/
def fitsExpulsao (f : Facts) : Bool :=
  (f.culpaGrave && crimeOver f 36) || f.notoriousIncompetenceDanger ||
  f.personalityRightsViolation || f.gravelyAffectsDignity

/-- Whether the facts fit the case description of a sanction. -/
def fits (f : Facts) : Sanction → Bool
  | .advertencia => fitsAdvertencia f
  | .censura => fitsCensura f
  | .suspensao _ => fitsSuspensao f
  | .expulsao => fitsExpulsao f

/-- Literal gap (note): a grave infraction committed with direct intent, without a listed cause, fits no description
of art. 13 n.º 2–6. -/
theorem direct_intent_fits_nothing :
    ∃ f : Facts, f.grave = true ∧ f.fault = .doloDireto ∧
      ∀ s : Sanction, fits f s = false :=
  ⟨⟨.doloDireto, false, false, true, false, false, false, false, none, false, false, false⟩,
    rfl, rfl, by intro s; cases s <;> rfl⟩

/-- Overlap (note): culpa grave with a crime punishable over 3 years fits both suspension (n.º 4 d)) and expulsion
(n.º 6 a)). -/
theorem suspension_expulsion_overlap (f : Facts) (hg : f.culpaGrave = true) (hc : crimeOver f 36 = true) :
    fitsSuspensao f = true ∧ fitsExpulsao f = true := by
  have h12 : crimeOver f 12 = true := by
    unfold crimeOver at *; split at hc
    · simp_all; omega
    · simp at hc
  simp [fitsSuspensao, fitsExpulsao, suspensionCause, hg, hc, h12]

/-- Two thirds of all (effective) members of the organ voted in favour. -/
def twoThirdsOfMembers (favor members : Nat) : Bool := decide (2 * members ≤ 3 * favor)

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 5 e 7 (vigor 1900-01-01). Suspension over 5 years (60 months) and
expulsion need two thirds of the votes of all effective members of the competent conselho disciplinar. -/
def req13 (s : Sanction) (favor members : Nat) : Bool :=
  match s with
  | .suspensao m => !(60 < m) || twoThirdsOfMembers favor members
  | .expulsao => twoThirdsOfMembers favor members
  | _ => true

/-- Source: Lei 117/2015 [anexo2] art. 18 n.º 2 (vigor 1900-01-01). Suspension over 2 years (24 months) and expulsion
need a qualified majority of two thirds of the members of the competent organ. -/
def req18 (s : Sanction) (favor members : Nat) : Bool :=
  match s with
  | .suspensao m => !(24 < m) || twoThirdsOfMembers favor members
  | .expulsao => twoThirdsOfMembers favor members
  | _ => true

/-- Source: Lei 117/2015 [anexo2] art. 18 n.º 1 (vigor 1900-01-01). The procedure for suspension over 2 years or
expulsion may be held in a public hearing, as the disciplinary regulation provides. -/
def publicHearingAllowed : Sanction → Bool
  | .suspensao m => 24 < m
  | .expulsao => true
  | _ => false

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 1, 5, 7 e art. 18 n.º 2 (vigor 1900-01-01). A deliberation imposing
`s` is valid when the sanction is within its frame and both majority rules are met. -/
def deliberationOk (s : Sanction) (favor members : Nat) : Bool :=
  s.valid && req13 s favor members && req18 s favor members

/-- Art. 13 n.º 5 is idle: whatever meets art. 18 n.º 2 meets art. 13 n.º 5 and 7. -/
theorem art18_subsumes_art13_n5 (s : Sanction) (f m : Nat) (h : req18 s f m = true) : req13 s f m = true := by
  cases s with
  | suspensao k =>
    simp only [req18, req13, Bool.or_eq_true, Bool.not_eq_true', decide_eq_false_iff_not] at *
    by_cases hk : 60 < k
    · rcases h with h | h
      · omega
      · exact Or.inr h
    · exact Or.inl hk
  | _ => simp_all [req18, req13]

/-- Form of a sanction for providers in free provision of services (art. 13 n.º 8). -/
inductive Interdiction | none | temporary | definitive
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 8 (vigor 1900-01-01). Literal reading: "as sanções previstas nos n.os 5
e 6" (suspension over 5 years, expulsion) become temporary or definitive interdiction of practice in Portugal. -/
def lpsInterdictionLiteral : Sanction → Interdiction
  | .suspensao m => if 60 < m then .temporary else .none
  | .expulsao => .definitive
  | _ => .none

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 8 (vigor 1900-01-01). Intended reading: suspension and expulsion
(alíneas c) and d) of n.º 1). -/
def lpsInterdictionIntended : Sanction → Interdiction
  | .suspensao _ => .temporary
  | .expulsao => .definitive
  | _ => .none

/-- The readings differ exactly on suspensions of at most 5 years. -/
theorem lps_literal_gap (m : Nat) :
    lpsInterdictionLiteral (.suspensao m) ≠ lpsInterdictionIntended (.suspensao m) ↔ m ≤ 60 := by
  unfold lpsInterdictionLiteral lpsInterdictionIntended
  by_cases h : 60 < m <;> simp [h] <;> omega

/-- Source: Lei 117/2015 [anexo2] art. 13 n.º 9 (vigor 1900-01-01). When the infraction is an omission, serving the
sanction does not discharge the duty, if it can still be performed. -/
def dutyStillOwed (byOmission stillPossible : Bool) : Bool := byOmission && stillPossible

/-! ## Grading (art. 14) -/

/-- Source: Lei 117/2015 [anexo2] art. 14 n.º 2 (vigor 1900-01-01). Attenuating circumstances: more than 5 years
of effective practice without any sanction; confession; collaboration; spontaneous reparation.

`daysPracticeNoSanction`: days beyond the whole months. -/
def attenuatingCount (monthsPracticeNoSanction daysPracticeNoSanction : Nat)
    (confession collaboration reparation : Bool) : Nat :=
  (if 60 < monthsPracticeNoSanction ∨
      (monthsPracticeNoSanction = 60 ∧ 0 < daysPracticeNoSanction) then 1 else 0) +
  (if confession then 1 else 0) +
  (if collaboration then 1 else 0) + (if reparation then 1 else 0)

/-- Five years and twenty days are more than five years; five years to the day are not. -/
example : attenuatingCount 60 20 false false false = 1 ∧
    attenuatingCount 60 0 false false false = 0 := by decide

/-- Source: Lei 117/2015 [anexo2] art. 14 n.º 4 (vigor 1900-01-01) (intended for n.º 3 c)). Recidivism: a similar
infraction committed before 3 years (36 months) have passed since the last conviction. -/
def recidivism (similar : Bool) (lastConviction newInfraction : Nat) : Bool :=
  similar && decide (lastConviction ≤ newInfraction) && decide (newInfraction < lastConviction + 36)

/-- Source: Lei 117/2015 [anexo2] art. 14 n.º 5 (vigor 1900-01-01) (intended for n.º 3 d)). Accumulation: two or
more infractions committed simultaneously or before the punishment of an earlier one. -/
def accumulation (simultaneous : Bool) (earlierPunishedAt : Option Nat) (newInfraction : Nat) : Bool :=
  simultaneous || match earlierPunishedAt with
    | none => true
    | some p => decide (newInfraction < p)

/-- Source: Lei 117/2015 [anexo2] art. 14 n.º 3 f) (vigor 1900-01-01). Damage equal to or above half the alçada of
the Tribunais da Relação (a parameter). -/
def damageAggravates (alcadaRelacao damage : Cents) : Bool := decide (alcadaRelacao ≤ 2 * damage)

/-- Facts of art. 14 n.º 3. -/
structure AggrFacts where
  premeditation : Bool            -- a)
  collusion : Bool                -- b)
  recidivismTest : Bool           -- the test of n.º 4
  accumulationTest : Bool         -- the test of n.º 5
  duringSanction : Bool           -- e) infraction while serving a sanction or during its suspension
  damageTest : Bool               -- f)
  undueProfit : Bool              -- g)
  considerableHarm : Bool         -- h)
  deriving DecidableEq, Repr

/-- Source: Lei 117/2015 [anexo2] art. 14 n.º 3, 4 e 5 (vigor 1900-01-01). Intended reading: n.º 4 defines c),
n.º 5 defines d). True when any aggravating circumstance is present. -/
def aggravatedIntended (a : AggrFacts) : Bool :=
  a.premeditation || a.collusion || a.recidivismTest || a.accumulationTest || a.duringSanction ||
  a.damageTest || a.undueProfit || a.considerableHarm

/-- Source: Lei 117/2015 [anexo2] art. 14 n.º 3, 4 e 5 (vigor 1900-01-01). Literal reading: c) takes its ordinary
meaning (`recidivismOrdinary`), d) is verified by the test of n.º 4, e) also by the test of n.º 5. -/
def aggravatedLiteral (a : AggrFacts) (recidivismOrdinary : Bool) : Bool :=
  let c := recidivismOrdinary
  let d := a.recidivismTest
  let e := a.duringSanction || a.accumulationTest
  a.premeditation || a.collusion || c || d || e || a.damageTest || a.undueProfit || a.considerableHarm

/-- The letter shift of n.ºs 4–5 changes no outcome when ordinary "reincidência" implies the n.º 4 test. -/
theorem aggravated_same_both_readings (a : AggrFacts) (r : Bool) (hr : r = true → a.recidivismTest = true) :
    aggravatedLiteral a r = aggravatedIntended a := by
  cases r <;> simp_all [aggravatedLiteral, aggravatedIntended, Bool.or_comm, Bool.or_left_comm]

/-- Source: Lei 117/2015 [anexo2] art. 14 n.º 6 (vigor 1900-01-01). Accessory sanctions aside, at most one
disciplinary sanction per infraction, per single proceeding with accumulated infractions, or per joined
proceedings. -/
def sanctionCountOk (sanctionsInUnit : Nat) : Bool := sanctionsInUnit ≤ 1

/-! ## Fines: default (arts. 14 n.º 7 and 21). Day indices. -/

/-- Start of effects of a sanction: the day after the decision becomes final (art. 20 n.º 1). -/
def effectsStart (finalDay : Nat) : Nat := finalDay + 1

/-- Source: Lei 117/2015 [anexo2] art. 21 n.º 1 e 2 (vigor 1900-01-01). A fine (art. 15 n.º 1 a)) must be paid
within 15 days from the start of effects; otherwise the registration is suspended (mandatory, by decision of the
competent disciplinary organ). `paidOn = none` means not paid. -/
def suspendForUnpaidFine21 (finalDay : Nat) (paidOn : Option Nat) (today : Nat) : Bool :=
  decide (effectsStart finalDay + 15 < today) &&
  match paidOn with
  | some p => decide (effectsStart finalDay + 15 < p)
  | none => true

/-- Source: Lei 117/2015 [anexo2] art. 21 n.º 3 (vigor 1900-01-01). The suspension can only be lifted after payment
of the amount due. -/
def mayLiftFineSuspension (paidInFull : Bool) : Bool := paidInFull

/-- Source: Lei 117/2015 [anexo2] art. 14 n.º 7 (vigor 1900-01-01). The conselho superior that confirmed the
conviction on appeal may ask the regional council to suspend the registration if the fine is not paid within 15 days
of the final decision (also demanding the cédula within the same period). -/
def mayRequestSuspension14 (confirmedOnAppeal : Bool) (finalDay : Nat) (paidOn : Option Nat) (today : Nat) : Bool :=
  confirmedOnAppeal && decide (finalDay + 15 < today) &&
  match paidOn with
  | some p => decide (finalDay + 15 < p)
  | none => true

/-- Under one counting convention, a payment made on the last day of the art. 21 window is late for art. 14 n.º 7. -/
theorem fine_windows_differ_by_one (d t : Nat) (ht : d + 16 < t) :
    mayRequestSuspension14 true d (some (d + 16)) t = true ∧
    suspendForUnpaidFine21 d (some (d + 16)) t = false := by
  simp [mayRequestSuspension14, suspendForUnpaidFine21, effectsStart]; omega

/-! ## Suspended sanctions (art. 17) and prescription of sanctions (art. 23). Months. -/

/-- Source: Lei 117/2015 [anexo2] art. 17 n.º 1 (vigor 1900-01-01). Sanctions below suspension may be suspended for
3 to 5 years (36 to 60 months), on the grounds stated (`justified`). -/
def maySuspendSanction (s : Sanction) (months : Nat) (justified : Bool) : Bool :=
  justified && decide (s.rank < 2) && decide (36 ≤ months) && decide (months ≤ 60)

/-- Source: Lei 117/2015 [anexo2] art. 17 n.º 2 (vigor 1900-01-01). The suspension of the sanction ceases when a
conviction is handed down in new disciplinary proceedings against the member. -/
def suspensionRevoked (newConviction : Bool) : Bool := newConviction

/-- Source: Lei 117/2015 [anexo2] art. 23 n.º 1 (vigor 1900-01-01). Prescription of sanctions, in months:
24 (advertência, censura), 60 (suspensão, expulsão). -/
def sanctionPrescription : Sanction → Nat
  | .advertencia | .censura => 24
  | .suspensao _ | .expulsao => 60

/-- Source: Lei 117/2015 [anexo2] art. 23 n.º 1 e 2 (vigor 1900-01-01). The sanction has prescribed: the period,
counted from the day after the decision became final, has run (`monthsSinceFinal`). -/
def sanctionPrescribed (s : Sanction) (monthsSinceFinal : Nat) : Bool :=
  decide (sanctionPrescription s ≤ monthsSinceFinal)

/-- The prescription period never decreases with severity. -/
theorem sanctionPrescription_monotone (s t : Sanction) (h : s.rank ≤ t.rank) :
    sanctionPrescription s ≤ sanctionPrescription t := by
  cases s <;> cases t <;> simp [Sanction.rank, sanctionPrescription] at * <;> omega

/-- Note: every admissible suspension of a sanction (art. 17) lasts longer than the 2-year prescription of that
sanction (art. 23), so a revocation in the third year meets a sanction that has prescribed. -/
theorem suspended_sanction_outlives_prescription (s : Sanction) (m : Nat) (j : Bool)
    (h : maySuspendSanction s m j = true) : sanctionPrescription s < m ∧ sanctionPrescribed s 36 = true := by
  cases s <;> simp [maySuspendSanction, Sanction.rank, sanctionPrescription, sanctionPrescribed] at * <;> omega

/-! ## Preventive suspension (art. 28). Months. -/

/-- Source: Lei 117/2015 [anexo2] art. 28 n.º 1 e 2 (vigor 1900-01-01). Preventive suspension may be ordered after
hearing the accused (or if, notified, he did not appear), by two thirds of the members of the competent organ, only
with indications of an infraction punishable by suspension or expulsion, for at most 6 months (n.º 3). -/
def preventiveOk (heardOrAbsentAfterNotice : Bool) (favor members : Nat) (indicatedSanction : Sanction)
    (months : Nat) : Bool :=
  heardOrAbsentAfterNotice && twoThirdsOfMembers favor members && decide (2 ≤ indicatedSanction.rank) &&
  decide (months ≤ 6)

/-- Source: Lei 117/2015 [anexo2] art. 28 n.º 3 (vigor 1900-01-01). The preventive suspension is always deducted from
a suspension sanction; it is not deducted from any other sanction. Remaining months to serve. -/
def remainingSuspension (s : Sanction) (preventiveMonths : Nat) : Nat :=
  match s with
  | .suspensao m => m - preventiveMonths
  | _ => 0

/-- A 6-month preventive suspension ending in a lighter sanction (advertência, censura) or a suspension shorter than
6 months is served beyond what the final sanction requires; the excess is not compensated. -/
theorem preventive_may_exceed_sanction :
    preventiveOk true 2 3 (.suspensao 12) 6 = true ∧ remainingSuspension (.suspensao 3) 6 = 0 := by decide

/-! ## Rehabilitation (art. 32). Months. -/

/-- Source: Lei 117/2015 [anexo2] art. 32 n.º 1 e 2 (vigor 1900-01-01). An expelled member may be rehabilitated on
request after 10 years (120 months), if: judicial rehabilitation occurred where applicable; no risk to patients and
the community; the dignity of medicine is safeguarded; good conduct is shown; and, where the expulsion was based on
art. 13 n.º 6 b), public exams were passed. -/
def rehabilitationOk (monthsSinceExpulsion : Nat) (requested judicialRehabNeeded judicialRehabDone noRisk
    dignitySafe goodConduct basedOn13n6b publicExamsPassed : Bool) : Bool :=
  decide (120 ≤ monthsSinceExpulsion) && requested && (!judicialRehabNeeded || judicialRehabDone) &&
  noRisk && dignitySafe && goodConduct && (!basedOn13n6b || publicExamsPassed)

/-- Source: Lei 117/2015 [anexo2] art. 32 n.º 3 (vigor 1900-01-01). In special cases the rehabilitation may be
limited to certain medical acts. -/
def rehabilitationScopeLimited (specialCase decidedLimited : Bool) : Bool := specialCase && decidedLimited

/-- Expulsion is never shorter than the longest suspension: rehabilitation needs at least 120 months, the maximum
suspension of art. 13 n.º 1 c). -/
theorem expulsion_at_least_max_suspension (t : Nat) (r n d a b c e g : Bool)
    (h : rehabilitationOk t r n d a b c e g = true) (m : Nat) (hm : (Sanction.suspensao m).valid = true) :
    m ≤ t := by
  simp [rehabilitationOk, Sanction.valid] at h hm; omega

end Law.Acts.Lei_117_2015.P024
