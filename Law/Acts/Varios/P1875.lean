import Law.Common

/-!
# Varios batch 1875 — residential care (DL 164/2019), Escola Portuguesa de São Paulo (DL 73/2019),
# Tribunal de Contas careers (DL 121/2023), distance driving-school training (DL 114-B/2023),
# advertising/electoral propaganda (Lei 97/88), interprofessional organisations (Lei 158/99)

All texts read from `data/dre.sqlite3` in this session.

## Articles formalized
* `DL 164/2019 [corpo]` art. 9 (60-day deadline for the promotion and protection project, who draws
  it up, family participation unless a court decides otherwise), art. 12 (15 per residential unit
  "preferencialmente", justified exception, 7 in the autonomy unit), art. 19 (participation of the
  family save LPCJP art. 35 n.º 1 g); follow-up availability "em regra" ≥ 6 months), art. 34
  (portaria within 90 days of publication).
* `DL 73/2019 [corpo]` art. 9 (council of patrons: meetings, mandate, homologation/suspension,
  quorum, majority of votes cast, weighted votes), art. 10 (direction: 1 + 2, 4-year commission,
  remuneration equivalence), art. 12 (pedagogical council ≤ 17 members, director presides),
  art. 18 (2-year minimum stay; consequences of breach and force-majeure exception), art. 20
  (keeping the place of origin up to 4 years, apoios, cap of 3 annual trips for teachers,
  permanence prize after 4 years), art. 21 (35 %/65 % insurance split with cap on worker share).
* `DL 121/2023 [decreto]` art. 10 (subsisting careers, 60-day option for consultores, keeping
  evaluation points).
* `DL 114-B/2023 [corpo]` art. 5 (authorization requirements, 5-year archive, invalidity), art. 11
  (coima frames), art. 12 (40/60 split), art. 13 (administrative measures and their maximum
  durations), art. 16 (48-month procedural conference), art. 17 (90-day transitional period),
  art. 18 (effects 30 days after publication, art. 16 from entry into force).
* `Lei 97/1988 [corpo]` art. 7 (≥ 2 m² per force per site, editais ≥ 30 days before campaign,
  minimum number of sites), art. 10 (which violations are contraordenações, joint liability,
  competence, revenue), art. 10-A (accessory sanctions: conditions and 2-year maximum).
* `Lei 158/1999 [corpo]` art. 7 (approvable agreements, 20-day complaint period), art. 13 (15/15/10/60
  split of coimas), art. 15 (90-day regulation deadline).

## Modelling choices and readings
* Day periods are counted from the day after the triggering event (CC art. 279 b) style):
  `addDays trigger n`. Month/year periods use `addMonths` (corresponding day, else the last day of
  the month). Durations stated in years/months are compared in months.
* Dates from the DB headers / articles: DL 164/2019 published 2019-10-25; DL 121/2023 published
  2023-12-26, in force the next day (art. 15), effects 2024-01-01 (art. 14); DL 114-B/2023
  published 2023-12-05, in force the next day (art. 19). Lei 158/1999 has no entry-into-force
  article in the DB, so its entry into force is a parameter of art. 15.
* DL 73/2019 art. 9 n.º 5: "maioria dos votos expressos" = favour > against (abstentions not
  expressed); quorum "não ... se representada menos de metade dos votos" = 2·represented ≥ total.
  The weighted votes use art. 7 (read locally, `Source:` line): 3 ex officio members (n.º 1) and up to
  4 others (n.º 2).
* DL 73/2019 art. 21 n.º 2: the text caps the worker's 35 % but does not say who bears the excess;
  the reading encoded (`schoolShare`) is that the School bears the remainder.
* Lei 97/88 art. 7 n.º 3 "não podem ser inferiores a um local por 5000 eleitores ou por freguesia":
  two readings, cumulative (`sitesOkCumulative`, ≥ both counts) and alternative
  (`sitesOkAlternative`, ≥ either). "Um local por 5000 eleitores" is taken as one per full 5000.
* DL 114-B/2023 art. 17 does not say from when the 90 days run: start date is a parameter;
  `transitionDeadline_readings_differ` shows the two natural starts (entry into force vs effects)
  give dates 29 days apart.
* Judgment-laden conditions ("devidamente fundamentadas", "superior interesse", "gravidade",
  "força maior", "sempre que possível") are `Bool` inputs.

## Theorems
* `exOfficio_alone_quorum_and_majority`: the three art. 7 n.º 1 members (2 votes each) always form a
  quorum on their own and, voting together, outvote all other members (≤ 4 votes).
* `prize_month_after_origin_place_limit`: the 4-year permanence prize falls due exactly when the
  right to keep the place of origin (up to 4 years) runs out.
* `trip_cap_only_teachers`: the cap of 3 annual trips binds teachers but not direction members.
* `schoolShare_ge_65`: under the encoded reading the School pays at least 65 %.
* `sites_readings_differ`, `cumulative_imp_alternative`.
* `invalid_readings`, `invalid_readings_differ`: DL 114-B/2023 art. 5 n.º 5 "não autorizadas *e*
  que não observem": since authorization is itself a requirement of the chapter (n.º 1), the
  conjunctive reading reduces to "not authorized"; the enumerative reading (both classes invalid)
  also strikes authorized actions breaching other rules. See notes.
* `coima_frames_wellformed`, `split_114B_total`, `split_158_total`.
* `option_window_starts_before_effects`: DL 121/2023 art. 10 n.º 2 window (from entry into force)
  opens before the act produces effects (art. 14) — a note, the transitions themselves take
  effect from entry into force (art. 12 n.º 1, read).
* `portaria_164_deadline_value`, `effects_114B_value`, `option_deadline_value`.

## Notes (not findings)
* DL 114-B/2023 art. 5 n.º 5: on the conjunctive reading an authorized but non-compliant action
  stays valid; this is covered by the discretionary measure of art. 13 n.º 1 a) (non-recognition of
  the action), and the "e" is commonly enumerative, so it is recorded as a drafting ambiguity.
* DL 114-B/2023 art. 11 leaves art. 7 a) (trainers) and art. 8 a), b) (trainees) without a coima;
  a legislative choice, recorded in `trainerDutySanctioned` / `traineeDutySanctioned`.
* DL 73/2019 art. 21 n.º 2 speaks only of "o docente" while n.º 1 covers teaching and non-teaching
  staff; the encoded split applies to whoever is insured.
* DL 73/2019 art. 18 n.º 10 lists force-majeure cases with "designadamente": the list is open, so
  the exception is a `Bool` input with the listed cases sufficient.
* DL 164/2019 art. 34's deadline (2020-01-23) and Lei 158/1999 art. 15 are spent regulatory
  deadlines; kept since they carry a trigger.

## Findings
None.

## Left out
Qualitative content of the project (DL 164/2019 art. 9 n.º 3), the list of approvable subjects
beyond a Bool (Lei 158/1999 art. 7 n.º 2), amounts of the apoios (left to a despacho), coima amounts
under Lei 97/88 (DL 433/82, not read).
-/

namespace Law.Acts.Varios.P1875

open Law

/-! ## Date helpers -/

/-- Add `k` months: corresponding day, or the last day of the target month if it does not exist. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `a` is on or before `b` in day count. -/
def onOrBefore (a b : Date) : Prop := a.toDays ≤ b.toDays

instance (a b : Date) : Decidable (onOrBefore a b) := inferInstanceAs (Decidable (_ ≤ _))

/-! ## DL 164/2019 — residential care -/

/-- Source: DL 164/2019 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The promotion and protection
project must be drawn up within at most 60 days of the measure's application by the CPCJ or court. -/
def projectDeadline (application : Date) : Date := application.addDays 60

/-- Source: DL 164/2019 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Timeliness of the project. -/
def projectTimely (application done : Date) : Prop := onOrBefore done (projectDeadline application)

/-- Source: DL 164/2019 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The family of origin takes part in
drawing up the project, unless a court decides otherwise; the child takes part always (according to
capacity and maturity). -/
def familyParticipatesInProject (courtDecidedOtherwise : Bool) : Bool := !courtDecidedOtherwise

/-- Source: DL 164/2019 [corpo] art. 12 n.º 1 (vigor 2025-03-30). Preferential ceiling of children
or young people per residential unit. -/
def preferredUnitCap : Nat := 15

/-- Source: DL 164/2019 [corpo] art. 12 n.º 3 (vigor 2025-03-30). Ceiling of the autonomy support
and promotion unit. -/
def autonomyUnitCap : Nat := 7

/-- Source: DL 164/2019 [corpo] art. 12 n.º 1 a 3 (vigor 2025-03-30). Whether a placement count
is allowed: in an ordinary unit, up to 15, or more in duly justified exceptional situations in the
child's superior interest (n.º 2); in the autonomy unit, up to 7 (n.º 3, no exception stated). -/
def occupancyAllowed (autonomyUnit : Bool) (n : Nat)
    (exceptionJustified superiorInterest : Bool) : Bool :=
  if autonomyUnit then decide (n ≤ autonomyUnitCap)
  else decide (n ≤ preferredUnitCap) || (exceptionJustified && superiorInterest)

/-- Source: DL 164/2019 [corpo] art. 19 n.º 1 e 2 (vigor 1900-01-01). The family of origin takes
part in preparing the end of residential care, except in the situation of LPCJP art. 35 n.º 1 g);
preparation is also due on transition to an adoptive family. -/
def familyParticipatesInCessation (measure35g : Bool) : Bool := !measure35g

/-- Source: DL 164/2019 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Follow-up availability after
the measure ends: as a rule not less than six months (in months), unless the case departs from the
rule ("em regra"). -/
def followUpOk (months : Nat) (departureFromRule : Bool) : Bool :=
  departureFromRule || decide (6 ≤ months)

/-- DL 164/2019 publication date (DB header, DR n.º 206/2019 de 2019-10-25). -/
def pub164 : Date := ⟨2019, 10, 25⟩

/-- Source: DL 164/2019 [corpo] art. 34 (vigor 1900-01-01). The installation/organisation portaria
is due within 90 days of publication. -/
def portaria164Deadline : Date := pub164.addDays 90

theorem portaria_164_deadline_value : portaria164Deadline = ⟨2020, 1, 23⟩ := by decide +kernel

theorem autonomy_no_exception (n : Nat) (e s : Bool) (h : 7 < n) :
    occupancyAllowed true n e s = false := by
  simp [occupancyAllowed, autonomyUnitCap]; omega

/-! ## DL 73/2019 — Escola Portuguesa de São Paulo -/

/-- Source: DL 73/2019 [corpo] art. 7 n.º 1 e 2 (vigor 1900-01-01). Council of patrons: 3 ex officio
members (consul-general, Ministry of Education, parents' association) plus up to 4 others. -/
structure Patrons where
  others : Nat
  othersCap : others ≤ 4

/-- Source: DL 73/2019 [corpo] art. 9 n.º 6 (vigor 1900-01-01). One vote per member, plus one
additional vote for each art. 7 n.º 1 member: total weighted votes. -/
def totalVotes (p : Patrons) : Nat := 3 * 2 + p.others

/-- Source: DL 73/2019 [corpo] art. 9 n.º 5 (vigor 1900-01-01). The council cannot meet if less
than half of the votes are represented. -/
def quorum (total represented : Nat) : Bool := decide (total ≤ 2 * represented)

/-- Source: DL 73/2019 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Deliberations by majority of votes
cast (abstentions are not cast). -/
def adopted (favour against : Nat) : Bool := decide (against < favour)

/-- Source: DL 73/2019 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Ordinary meetings: two per year;
an extraordinary meeting needs the president's initiative or that of a majority of the members
(by head count). -/
def ordinaryMeetingsPerYear : Nat := 2

/-- Source: DL 73/2019 [corpo] art. 9 n.º 2 b) (vigor 1900-01-01). Valid initiative for an
extraordinary meeting. -/
def extraordinaryCalled (byPresident : Bool) (members requesters : Nat) : Bool :=
  byPresident || decide (members < 2 * requesters)

/-- Source: DL 73/2019 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Mandate of 3 years, renewable, for
every member except the president (ex officio). `none` = no fixed mandate. -/
def mandateYears (isPresident : Bool) : Option Nat := if isPresident then none else some 3

/-- Source: DL 73/2019 [corpo] art. 9 n.º 4 (vigor 1900-01-01). A deliberation the president
considers may harm the public interest or the School's aims is submitted to homologation and its
execution is suspended until homologated. -/
def executable (presidentObjects homologated : Bool) : Bool := !presidentObjects || homologated

/-- The three ex officio members alone always form a quorum, and voting together beat all others. -/
theorem exOfficio_alone_quorum_and_majority (p : Patrons) :
    quorum (totalVotes p) 6 = true ∧ adopted 6 p.others = true := by
  have := p.othersCap
  simp [quorum, adopted, totalVotes]; omega

/-- Source: DL 73/2019 [corpo] art. 10 n.º 1 e 3 (vigor 1900-01-01). Direction: one director and two
deputy directors, appointed in comissão de serviço for four years (in months). -/
def directionSize : Nat := 1 + 2
/-- Source: DL 73/2019 [corpo] art. 10 n.º 3 (vigor 1900-01-01). Length of the comissão de serviço
in months. -/
def directionTermMonths : Nat := 4 * 12

inductive DirRole | director | subdirector
  deriving DecidableEq, Repr

/-- Source: DL 73/2019 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Remuneration equivalence: the
director to a 1.º grau senior manager, the deputies to 2.º grau. -/
def dirigenteGrau : DirRole → Nat
  | .director => 1
  | .subdirector => 2

/-- Source: DL 73/2019 [corpo] art. 12 n.º 2 e 3 (vigor 1900-01-01). Valid composition of the
pedagogical council: at most 17 members, department coordinators included, the other structures
represented, and the director presiding ex officio. -/
def pedCouncilValid (members : Nat) (coordinatorsIn otherStructuresIn presidedByDirector : Bool) :
    Bool :=
  decide (members ≤ 17) && coordinatorsIn && otherStructuresIn && presidedByDirector

/-- Source: DL 73/2019 [corpo] art. 18 n.º 8 (vigor 2025-05-13). Minimum stay after accepting a
placement by competition: two years from the start of functions (in months). -/
def minStayMonths : Nat := 24

/-- Consequences of leaving the School. -/
structure LeaveConsequence where
  repayInstallationSupport : Bool
  loseReturnSupport : Bool       -- art. 20 n.º 4 a), return part
  loseReturnTrip : Bool          -- art. 20 n.º 4 c), return trip, self and household
  deriving DecidableEq, Repr

/-- Source: DL 73/2019 [corpo] art. 18 n.º 9 e 10 (vigor 2025-05-13). Leaving before 24 months
obliges the teacher to repay the installation support and loses the return support and return trip,
unless due to force majeure or a fact not imputable to the teacher (n.º 10 lists, non-exhaustively,
work accident, occupational disease, hospitalisation, incapacitating illness, recognised
political/social instability). -/
def leaveConsequence (monthsServed : Nat) (forceMajeure : Bool) : LeaveConsequence :=
  let breach := decide (monthsServed < minStayMonths) && !forceMajeure
  ⟨breach, breach, breach⟩

/-- Source: DL 73/2019 [corpo] art. 20 n.º 3 (vigor 2025-05-13). A career teacher keeps the place
of origin for up to four years (in months) of service in the School. -/
def keepsOriginPlace (monthsInSchool : Nat) : Bool := decide (monthsInSchool ≤ 48)

/-- Source: DL 73/2019 [corpo] art. 20 n.º 4 d) e n.º 5 (vigor 2025-05-13). Number of annual
round trips to Portugal: one per civil year that is neither the start nor the end year; capped at 3
for teachers (n.º 5), uncapped for direction members and adjuntos. -/
def annualTrips (isTeacher : Bool) (startYear endYear : Nat) : Nat :=
  let middle := endYear - startYear - 1
  if isTeacher then min 3 middle else middle

/-- Source: DL 73/2019 [corpo] art. 20 n.º 4 b) (vigor 2025-05-13). The residence support is paid
monthly, 12 times a year. -/
def residenceSupportPaymentsPerYear : Nat := 12

/-- Source: DL 73/2019 [corpo] art. 20 n.º 6 (vigor 2025-05-13). Permanence prize: one monthly base
salary, paid once, in the month after completing four continuous years. Returns (amount, month of
payment) or `none` if not yet due. -/
def permanencePrize (baseMonthly : Cents) (start : Date) (continuousMonths : Nat) :
    Option (Cents × Date) :=
  if 48 ≤ continuousMonths then some (baseMonthly, addMonths (addMonths start 48) 1) else none

theorem trip_cap_only_teachers :
    annualTrips true 2020 2027 = 3 ∧ annualTrips false 2020 2027 = 6 := by decide

/-- At exactly 4 years the prize falls due while the place of origin is still kept; one more
month and the place-of-origin guarantee has run out. -/
theorem prize_month_after_origin_place_limit (b : Cents) (s : Date) :
    (permanencePrize b s 48).isSome ∧ keepsOriginPlace 48 = true ∧ keepsOriginPlace 49 = false := by
  simp [permanencePrize, keepsOriginPlace]

theorem force_majeure_shields (m : Nat) :
    leaveConsequence m true = ⟨false, false, false⟩ := by
  simp [leaveConsequence]

/-- Source: DL 73/2019 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Worker's share of the complementary
insurance premium, in units of 10⁻⁵ cent: 35 % of the premium, but not more than what the worker
would pay in the Portuguese general social security scheme for the same risks (`ptCap`). -/
def workerShare (premium ptCap : Cents) : Int := min (premium * 35000) (ptCap * 100000)

/-- Source: DL 73/2019 [corpo] art. 21 n.º 2 (vigor 1900-01-01). School's share (65 %, plus — on the
encoded reading — any excess over the worker's cap), in units of 10⁻⁵ cent. -/
def schoolShare (premium ptCap : Cents) : Int := premium * 100000 - workerShare premium ptCap

theorem schoolShare_ge_65 (premium ptCap : Cents) :
    premium * 65000 ≤ schoolShare premium ptCap := by
  unfold schoolShare workerShare; unfold Cents at *; omega

/-! ## DL 121/2023 — Tribunal de Contas careers -/

/-- Source: DL 121/2023 [decreto] art. 15 (vigor 1900-01-01). Entry into force: the day after
publication (2023-12-26, DB header). -/
def entry121 : Date := (⟨2023, 12, 26⟩ : Date).addDays 1

/-- Source: DL 121/2023 [decreto] art. 14 (vigor 1900-01-01). Effects from 1 January 2024. -/
def effects121 : Date := ⟨2024, 1, 1⟩

/-- Source: DL 121/2023 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Last day of the 60-day option
window, counted from entry into force. -/
def optionDeadline : Date := entry121.addDays 60

/-- Source: DL 121/2023 [decreto] art. 10 n.º 1 e 2 (vigor 1900-01-01). A worker may opt to move to
the auditor category if in the subsisting consultor career (integrated at entry into force) and the
option is made within the 60 days; positioning follows art. 4 n.º 1 b). -/
def optionValid (inConsultorAtEntry : Bool) (optedOn : Date) : Prop :=
  inConsultorAtEntry = true ∧ onOrBefore entry121 optedOn ∧ onOrBefore optedOn optionDeadline

/-- Source: DL 121/2023 [decreto] art. 10 n.º 1 e 3 (vigor 1900-01-01). Careers that subsist
(consultor, técnico verificador), for those integrated at entry into force; they keep their
evaluation points and mentions. -/
inductive SubsistingCareer | consultor | tecnicoVerificador
  deriving DecidableEq, Repr

/-- Source: DL 121/2023 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Evaluation points held at entry
into force are kept (for LTFP art. 156). -/
def keptPoints (pointsAtEntry : Nat) : Nat := pointsAtEntry

theorem option_deadline_value : optionDeadline = ⟨2024, 2, 25⟩ := by decide +kernel

theorem option_window_starts_before_effects : entry121.key < effects121.key := by decide +kernel

/-! ## DL 114-B/2023 — distance training of driving schools -/

/-- Source: DL 114-B/2023 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Requirements a) to j) for the
IMT authorization to use distance-learning platforms. -/
structure Requirements where
  platformArt3 : Bool        -- a)
  portaria851 : Bool         -- b)
  tutoring : Bool            -- c)
  pedagogicalModel : Bool    -- d)
  assessmentStrategy : Bool  -- e)
  digitalDossier : Bool      -- f)
  practiceInCentre : Bool    -- g)
  digitalSignatureWhenPossible : Bool  -- h) ("sempre que possível": judgment)
  rulesInContracts : Bool    -- i)
  gdpr : Bool                -- j)

/-- Source: DL 114-B/2023 [corpo] art. 5 n.º 1 e 2 (vigor 1900-01-01). Authorization can be granted
only if every requirement holds. -/
def authorizable (r : Requirements) : Bool :=
  r.platformArt3 && r.portaria851 && r.tutoring && r.pedagogicalModel && r.assessmentStrategy &&
  r.digitalDossier && r.practiceInCentre && r.digitalSignatureWhenPossible && r.rulesInContracts &&
  r.gdpr

/-- Source: DL 114-B/2023 [corpo] art. 5 n.º 3 (vigor 1900-01-01). The dossier must be kept for
five years from the end of each action (end date of the archive duty). -/
def dossierKeepUntil (actionEnd : Date) : Date := addMonths actionEnd (5 * 12)

/-- Source: DL 114-B/2023 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Literal reading: actions are
invalid when "não autorizadas e que não observem o disposto no presente capítulo". -/
def invalidLiteral (authorized observesChapter : Bool) : Bool := !authorized && !observesChapter

/-- Source: DL 114-B/2023 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Disjunctive reading. -/
def invalidDisjunctive (authorized observesChapter : Bool) : Bool := !authorized || !observesChapter

/-- Observing the chapter includes holding the n.º 1 authorization (`observes = authorized && rest`).
Then the literal (conjunctive) reading reduces to "not authorized", while the disjunctive reading
also invalidates authorized actions that breach the rest of the chapter. -/
theorem invalid_readings (authorized rest : Bool) :
    invalidLiteral authorized (authorized && rest) = !authorized ∧
    invalidDisjunctive authorized (authorized && rest) = (!authorized || !rest) := by
  cases authorized <;> cases rest <;> decide

theorem invalid_readings_differ :
    invalidLiteral true (true && false) = false ∧ invalidDisjunctive true (true && false) = true := by
  decide

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

inductive Offence114
  | platformNotAuthorized   -- n.º 1 a)
  | noHumanResources        -- n.º 1 b)
  | trainerDuty (k : Nat)   -- art. 7, alínea index a=1 … e=5
  | traineeDuty (k : Nat)   -- art. 8, alínea index a=1 … j=10
  deriving DecidableEq, Repr

/-- Source: DL 114-B/2023 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Trainer duties sanctioned:
art. 7 b) to e). -/
def trainerDutySanctioned (k : Nat) : Bool := 2 ≤ k && k ≤ 5

/-- Source: DL 114-B/2023 [corpo] art. 11 n.º 3 e 4 (vigor 1900-01-01). Trainee duties sanctioned:
art. 8 c) to j). -/
def traineeDutySanctioned (k : Nat) : Bool := 3 ≤ k && k ≤ 10

/-- Source: DL 114-B/2023 [corpo] art. 11 n.º 1 a 4 (vigor 1900-01-01). Coima frame by offence and,
for n.º 1, natural (750–3500 €) or legal person (2000–6000 €); n.º 2 500–3500 €; n.º 3 (art. 8 c)–g))
250–2500 €; n.º 4 (art. 8 h)–j)) 100–1000 €. `none` = not a contraordenação under art. 11. -/
def coimaFrame (o : Offence114) (legalPerson : Bool) : Option Frame :=
  match o with
  | .platformNotAuthorized | .noHumanResources =>
      if legalPerson then some ⟨200000, 600000⟩ else some ⟨75000, 350000⟩
  | .trainerDuty k => if trainerDutySanctioned k then some ⟨50000, 350000⟩ else none
  | .traineeDuty k =>
      if 3 ≤ k ∧ k ≤ 7 then some ⟨25000, 250000⟩
      else if 8 ≤ k ∧ k ≤ 10 then some ⟨10000, 100000⟩ else none

theorem coima_frames_wellformed (o : Offence114) (lp : Bool) (f : Frame)
    (h : coimaFrame o lp = some f) : 0 < f.min ∧ f.min < f.max := by
  unfold coimaFrame at h
  repeat' split at h
  all_goals first
    | (cases h; exact ⟨by decide, by decide⟩)
    | cases h

theorem trainee_ab_unsanctioned (lp : Bool) :
    coimaFrame (.traineeDuty 1) lp = none ∧ coimaFrame (.traineeDuty 2) lp = none ∧
    coimaFrame (.trainerDuty 1) lp = none := by
  cases lp <;> decide

/-- Source: DL 114-B/2023 [corpo] art. 12 (vigor 1900-01-01). Split of coima proceeds (milli-percent):
40 % IMT, 60 % State. -/
def split114B : Rate × Rate := (40000, 60000)

theorem split_114B_total : split114B.1 + split114B.2 = 100000 := by decide

inductive Measure | notRecogniseAction | notRecogniseAssessment | suspend | cancel | revokeCert
  deriving DecidableEq, Repr

/-- Source: DL 114-B/2023 [corpo] art. 13 n.º 1 c) (vigor 1900-01-01). Suspension of the authorization
for at most one year (months). -/
def suspensionOk (months : Nat) : Bool := decide (months ≤ 12)

/-- Source: DL 114-B/2023 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Publicity of applied measures on
the IMT site for at most two years (months). -/
def publicityOk (months : Nat) : Bool := decide (months ≤ 24)

/-- Source: DL 114-B/2023 [corpo] art. 13 n.º 3 (vigor 1900-01-01). After cancellation, a new
authorization cannot be requested for two years. -/
def mayReapply (cancelledOn requestOn : Date) : Prop :=
  onOrBefore (addMonths cancelledOn 24) requestOn

/-- Source: DL 114-B/2023 [corpo] art. 16 n.º 2 (vigor 1900-01-01). The mandatory deliberative
procedural conference must be concluded within 48 months of its constitution. -/
def conferenceDeadline (constituted : Date) : Date := addMonths constituted 48

/-- DL 114-B/2023 publication date (DB header, DR n.º 234/2023, 2.º Suplemento, 2023-12-05). -/
def pub114B : Date := ⟨2023, 12, 5⟩

/-- Source: DL 114-B/2023 [corpo] art. 19 (vigor 1900-01-01). Entry into force the next day. -/
def entry114B : Date := pub114B.addDays 1

/-- Source: DL 114-B/2023 [corpo] art. 18 (vigor 1900-01-01). Effects 30 days after publication,
except art. 16, effective at entry into force. -/
def effects114B (art16 : Bool) : Date := if art16 then entry114B else pub114B.addDays 30

/-- Source: DL 114-B/2023 [corpo] art. 17 (vigor 1900-01-01). Entities already authorized have 90
days to apply under chapter II; the start of the period is not stated (parameter). -/
def transitionDeadline (start : Date) : Date := start.addDays 90

theorem effects_114B_value : effects114B false = ⟨2024, 1, 4⟩ ∧ effects114B true = ⟨2023, 12, 6⟩ := by
  decide +kernel

theorem transitionDeadline_readings_differ :
    (transitionDeadline (effects114B false)).toDays - (transitionDeadline entry114B).toDays = 29 := by
  decide +kernel

/-! ## Lei 97/1988 — advertising and propaganda -/

/-- Source: Lei 97/1988 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Each party/force must have at least
2 m² per propaganda site (in dm²). -/
def areaOk (dm2 : Nat) : Bool := decide (200 ≤ dm2)

/-- Source: Lei 97/1988 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Editais listing the sites must be
published at least 30 days before the campaign starts. -/
def editaisTimely (published campaignStart : Date) : Prop :=
  published.toDays + 30 ≤ campaignStart.toDays

/-- Source: Lei 97/1988 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Cumulative reading: sites ≥ one per
full 5000 voters and ≥ one per freguesia. -/
def sitesOkCumulative (sites voters freguesias : Nat) : Bool :=
  decide (voters / 5000 ≤ sites) && decide (freguesias ≤ sites)

/-- Source: Lei 97/1988 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Alternative reading: either count
suffices. -/
def sitesOkAlternative (sites voters freguesias : Nat) : Bool :=
  decide (voters / 5000 ≤ sites) || decide (freguesias ≤ sites)

theorem cumulative_imp_alternative (s v f : Nat) :
    sitesOkCumulative s v f = true → sitesOkAlternative s v f = true := by
  simp [sitesOkCumulative, sitesOkAlternative]; omega

theorem sites_readings_differ :
    sitesOkAlternative 10 50000 24 = true ∧ sitesOkCumulative 10 50000 24 = false := by decide

/-- Provisions of Lei 97/88 whose violation art. 10 n.º 1 makes a contraordenação. -/
inductive Provision97 | art1 | art3n2 | art4 | art6 | other
  deriving DecidableEq, Repr

/-- Source: Lei 97/1988 [corpo] art. 10 n.º 1 e 4 (vigor 1900-01-01). Violation of arts. 1, 3 n.º 2,
4 and 6 is a contraordenação, applied by the mayor of the place, proceeds to the municipality;
amounts follow DL 433/82 (n.º 3). -/
def isContraordenacao97 : Provision97 → Bool
  | .other => false
  | _ => true

/-- Source: Lei 97/1988 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Whoever caused the offence and
its agents are jointly (solidariamente) liable for damage to third parties. -/
def jointlyLiable (causedOffence isAgent : Bool) : Bool := causedOffence || isAgent

inductive Accessory | closure | interdiction
  deriving DecidableEq, Repr

/-- Source: Lei 97/1988 [corpo] art. 10-A n.º 1 e 2 (vigor 2011-05-02). An accessory sanction is
admissible (beyond the gravity/culpability judgment) if: interdiction — flagrant and serious abuse
of function or manifest and serious breach of its duties; closure — offence committed because of
the establishment's operation; and in both cases duration ≤ 2 years (months). -/
def accessoryAdmissible (s : Accessory) (graveEnough abuseOfFunction becauseOfEstablishment : Bool)
    (months : Nat) : Bool :=
  graveEnough && decide (months ≤ 24) &&
    match s with
    | .interdiction => abuseOfFunction
    | .closure => becauseOfEstablishment

/-! ## Lei 158/1999 — interprofessional organisations -/

/-- Source: Lei 158/1999 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The minister may approve, at the
OIF's request, agreements in the form of model contracts or common actions on the listed subjects
(quality, standardisation and packaging, environment, information on production and markets,
promotion). -/
def approvable (requestedByOIF modelContractOrCommonAction listedSubject : Bool) : Bool :=
  requestedByOIF && modelContractOrCommonAction && listedSubject

/-- Source: Lei 158/1999 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Complaint to the minister within
20 days of publication of the approved agreement in the 2.ª série. -/
def complaintDeadline (published : Date) : Date := published.addDays 20

/-- Source: Lei 158/1999 [corpo] art. 13 (vigor 1900-01-01). Split of coima proceeds (milli-percent):
15 % to the entity drawing up the auto, 15 % to the instructing entity, 10 % to the applying
entity, 60 % to the State. -/
def split158 : List Rate := [15000, 15000, 10000, 60000]

theorem split_158_total : split158.foldl (· + ·) 0 = 100000 := by decide

/-- Source: Lei 158/1999 [corpo] art. 15 (vigor 1900-01-01). Government regulation due within 90
days of the law's entry into force (no entry-into-force date in the DB: parameter). -/
def regulationDeadline158 (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

end Law.Acts.Varios.P1875
