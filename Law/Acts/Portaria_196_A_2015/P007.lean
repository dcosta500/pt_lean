import Law.Common

/-!
# Portaria 196-A/2015 (cooperation between the ISS and social-sector institutions): duration, notice,
# frequency variation, suspension, resolution, regularisation, transitional adequacy

## Articles formalized
Portaria 196-A/2015 [decreto] art. 15 (cooperation agreement: start on the first of the next month, other start at
most three months out if justified, 90-day written notice), 18 (frequency variation: transitory absences up to six
months, no deduction if the vacancy is filled by the end of the next month, 50 % deduction for works / start-up /
no eligible candidates with 24-month and 4-or-12-month limits, then cessation), 26 (management agreement: 20-year
minimum for comodato, 180-day notice), 30 (protocols: renewal subject to evaluation, 90 days before term, mutual
cessation without harm to users, 90-day notice), 31 (evaluation by ISS; activity report 90 days before term),
36 (suspension: at most 180 days unless a justified extension, cumulative preconditions, resumption on
normalisation), 37 (resolution on repeated breach: 90-day written notice, cumulative conditions), 38 (regularisation:
10 days to respond, agreed rectification, fallback to the licensing/sanctions regime), 44 (old agreements revised
within 3 years; installations keep the rules at the initial agreement; justified agreed alteration).

## Modelling choices and readings
* Dates use `Law.Date`; "antecedência mínima de N dias" = the effective date is at least N calendar days after the
  written notice (`noticeOk`). "Prazo de 10 dias" (art. 38) is counted as consecutive days from the communication;
  the article does not state the counting rule, and the caller may substitute its own count.
* Month and year arithmetic (`addMonths`, `addYears`) keeps the day and clamps it to the length of the target month.
* Art. 15 n.º 2: a convened start date is honoured only if justified and not later than three months after the
  celebration; otherwise the default (first day of the following month) applies. A convened date earlier than the
  celebration is not treated as valid.
* Art. 18: the outcome is per vacancy. `monthsUnfilled` counts the months of deduction already run (the article does
  not fix the starting point of the 24/4/12-month periods). Works only qualify with prior communication (n.º 6 a));
  otherwise the ordinary (full) deduction applies. Cessation of the comparticipation for the vacancy is kept as a
  separate outcome from the ordinary full deduction, although both remove the whole per-user amount.
* Art. 26: n.º 3 (180-day notice) is read together with n.º 2: a comodato management agreement cannot be denounced
  with effect before its 20-year minimum. This is a reading; the text does not say so expressly.
* Art. 36 n.º 3 applies "sem prejuízo" of n.º 4, so both are required cumulatively; the "circunstâncias que
  inviabilizem" (n.º 1), "devidamente fundamentadas" (n.º 2) and the protections of n.º 4 are `Bool` inputs.
* Art. 44: the start of the 3-year period is the portaria's own entry into force, taken as a parameter.

## Notes (not findings)
* Art. 30 n.º 2 (renewal 90 days before term) and art. 31 n.º 2 (activity report 90 days before term) fall on the
  same day (`report_deadline_eq_renewal_deadline`), so the report cannot precede the renewal decision; the
  evaluation of art. 31 n.º 1 is not stated to rest on the report ("designadamente"), so this is a timing tension,
  not claimed as a finding.
* Art. 18 n.º 3 says "Sem prejuízo do disposto nos n.os 7 e 8", which concern unfilled vacancies, not transitory
  absences; the evident limit is the six-month cap of n.º 4. Drafting slip; the cap of n.º 4 is encoded.
* Art. 18 special cases are never harsher than the ordinary rule (`special_never_worse`), and a transitory absence
  switches from "not counted" to counted between six and seven months (`transitory_cliff`).
* Art. 15 n.º 3 is revoked. Art. 38 n.º 3 (reference values set in the Comissão Nacional de Cooperação) is
  organisational and not encoded. Art. 37 b) refers to art. 38 of the Estatuto das IPSS, kept as a `Bool` input.
-/

namespace Law.Acts.Portaria_196_A_2015.P007

open Law

/-! ## Calendar helpers -/

/-- Same day `k` months later, clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day `k` years later (29 February clamps to 28 February). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- The first day of the month following `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- A written notice given on `notice` respects a minimum notice of `days` days for an effect on `effective`. -/
def noticeOk (notice effective : Date) (days : Nat) : Bool :=
  notice.toDays + days ≤ effective.toDays

/-! ## Art. 15 — cooperation agreement -/

/-- Source: Portaria 196-A/2015 [decreto] art. 15 n.º 2 (vigor 2019-07-16). Start date of a cooperation agreement:
first day of the following month, unless a justified convened start at most three months after celebration. -/
def cooperationStart (celebration : Date) (convened : Option Date) (justified : Bool) : Date :=
  match convened with
  | some c =>
      if justified && decide (celebration ≤ c) && decide (c ≤ addMonths celebration 3) then c
      else firstOfNextMonth celebration
  | none => firstOfNextMonth celebration

/-- Source: Portaria 196-A/2015 [decreto] art. 15 n.º 4 (vigor 2019-07-16). Denunciation of a cooperation agreement:
in writing, with at least 90 days' notice (n.º 1: otherwise it runs for the convened period). -/
def cooperationDenunciationOk (written : Bool) (notice effective : Date) : Bool :=
  written && noticeOk notice effective 90

/-- An unjustified convened start is ignored. -/
theorem unjustified_start_is_default (cel c : Date) :
    cooperationStart cel (some c) false = firstOfNextMonth cel := by
  simp [cooperationStart]

/-- A convened start beyond three months is ignored even if justified. -/
example : cooperationStart ⟨2024, 1, 15⟩ (some ⟨2024, 4, 16⟩) true = ⟨2024, 2, 1⟩ := by decide
example : cooperationStart ⟨2024, 1, 15⟩ (some ⟨2024, 4, 15⟩) true = ⟨2024, 4, 15⟩ := by decide

/-! ## Art. 18 — frequency variation -/

/-- Why a vacancy remains unfilled (art. 18 n.º 6). -/
inductive VacancyCause
  | works (priorCommunication : Bool)  -- a) obras de beneficiação
  | startup                            -- b) resposta social em início de atividade
  | noEligibleCandidates               -- c) ausência de pessoas que preencham as condições de admissão
  | other
  deriving DecidableEq, Repr

/-- Facts about one user leaving and the resulting vacancy. -/
structure Exit where
  transitoryReason : Bool      -- n.º 4: doença, acidente, férias, acompanhamento de familiares, integração…, justified
  absenceMonths : Nat          -- n.º 4: duration of the absence
  opensVacancy : Bool          -- n.º 1: the exit opens a vacancy
  filledByEndOfNextMonth : Bool -- n.º 5
  cause : VacancyCause
  monthsUnfilled : Nat         -- months of deduction already run
  exceptionalExtension : Bool  -- n.º 8: extension approved after evaluation
  deriving Repr

/-- Outcome for the comparticipation attached to the vacancy. Deductions in milli-percent. -/
inductive FreqOutcome
  | noDeduction
  | deduction (r : Rate)
  | cessation
  deriving DecidableEq, Repr

/-- Source: Portaria 196-A/2015 [decreto] art. 18 n.º 4 (vigor 2019-07-16). Transitory reasons count only if the
absence does not exceed six months. -/
def isTransitory (e : Exit) : Bool := e.transitoryReason && decide (e.absenceMonths ≤ 6)

/-- Source: Portaria 196-A/2015 [decreto] art. 18 n.º 1 (vigor 2019-07-16). Frequency variation: deduction (with
revision of the agreement) when a non-transitory exit opens a vacancy; n.º 3 transitory absences not counted;
n.º 5 no deduction if filled by end of next month; n.º 6-8 50 % deduction for works (24 months), start-up or no
eligible candidates (4 months, exceptionally 12), then cessation for the unfilled vacancy. -/
def frequencyOutcome (e : Exit) : FreqOutcome :=
  if isTransitory e then .noDeduction
  else if !e.opensVacancy then .noDeduction
  else if e.filledByEndOfNextMonth then .noDeduction
  else match e.cause with
    | .works true =>
        if e.monthsUnfilled ≤ 24 then .deduction 50000 else .cessation
    | .startup | .noEligibleCandidates =>
        if e.monthsUnfilled ≤ 4 then .deduction 50000
        else if e.exceptionalExtension && e.monthsUnfilled ≤ 12 then .deduction 50000
        else .cessation
    | _ => .deduction 100000

/-- Share of the per-user comparticipation lost (milli-percent); cessation loses all of it. -/
def lostShare : FreqOutcome → Rate
  | .noDeduction => 0
  | .deduction r => r
  | .cessation => 100000

/-- The special situations of n.º 6 never lose more than the ordinary full deduction. -/
theorem special_never_worse (e : Exit) : lostShare (frequencyOutcome e) ≤ 100000 := by
  unfold frequencyOutcome
  repeat' split
  all_goals simp [lostShare]

/-- Cliff at the six-month cap of n.º 4: the same justified absence is ignored at six months and counted at seven. -/
theorem transitory_cliff (e : Exit) (h : e.transitoryReason = true) :
    (isTransitory { e with absenceMonths := 6 } = true) ∧
    (isTransitory { e with absenceMonths := 7 } = false) := by
  simp [isTransitory, h]

/-- Works: 50 % at month 24, cessation at month 25. -/
example : frequencyOutcome ⟨false, 0, true, false, .works true, 24, false⟩ = .deduction 50000 := by decide
example : frequencyOutcome ⟨false, 0, true, false, .works true, 25, false⟩ = .cessation := by decide
/-- Works without prior communication fall back to the ordinary deduction. -/
example : frequencyOutcome ⟨false, 0, true, false, .works false, 1, false⟩ = .deduction 100000 := by decide

/-! ## Art. 26 — management agreement -/

/-- Source: Portaria 196-A/2015 [decreto] art. 26 n.º 2 (vigor 1900-01-01). Convened duration (years) of a
management agreement; for cession of buildings in comodato it must be at least 20 years. -/
def managementDurationOk (comodato : Bool) (years : Nat) : Bool := !comodato || decide (20 ≤ years)

/-- Source: Portaria 196-A/2015 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Denunciation of a management agreement:
in writing with at least 180 days' notice; for comodato (reading with n.º 2) not effective before 20 years. -/
def managementDenunciationOk (written comodato : Bool) (start notice effective : Date) : Bool :=
  written && noticeOk notice effective 180 && (!comodato || decide (addYears start 20 ≤ effective))

/-! ## Art. 30 and 31 — protocols -/

/-- Source: Portaria 196-A/2015 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Renewal of a protocol: depends on the
evaluation (n.º 1, art. 31) and must occur 90 days before the term. -/
def protocolRenewalOk (evaluationFavourable : Bool) (renewal term : Date) : Bool :=
  evaluationFavourable && renewal.toDays + 90 ≤ term.toDays

/-- Source: Portaria 196-A/2015 [decreto] art. 30 n.º 3 (vigor 1900-01-01). Cessation at any time by mutual
agreement, provided users are not harmed. -/
def protocolMutualCessationOk (mutualAgreement harmToUsers : Bool) : Bool := mutualAgreement && !harmToUsers

/-- Source: Portaria 196-A/2015 [decreto] art. 30 n.º 4 (vigor 1900-01-01). Denunciation by either party with at
least 90 days' notice. -/
def protocolDenunciationOk (notice effective : Date) : Bool := noticeOk notice effective 90

/-- Source: Portaria 196-A/2015 [decreto] art. 31 n.º 2 (vigor 1900-01-01). The institution must send its activity
report 90 days before the term of the protocol (n.º 1: ISS evaluation for renewal). -/
def reportOnTime (sent term : Date) : Bool := sent.toDays + 90 ≤ term.toDays

/-- Art. 30 n.º 2 and art. 31 n.º 2 impose the same latest day: a report sent on the last allowed day arrives on
the last day on which renewal may occur. -/
theorem report_deadline_eq_renewal_deadline (d term : Date) (ev : Bool) :
    reportOnTime d term = true → (protocolRenewalOk ev d term = ev) := by
  intro h
  simp [reportOnTime, protocolRenewalOk] at *
  cases ev <;> simp [h]

/-! ## Art. 36 — suspension -/

/-- Inputs for a suspension decision. -/
structure Suspension where
  circumstancesInviabilize : Bool  -- n.º 1
  priorWrittenWarning : Bool       -- n.º 3 (proposed by the ISS supervision services)
  breachPersistsAfterDeadline : Bool -- n.º 3, deadline of art. 35 n.º 2
  otherMeasuresExhausted : Bool    -- n.º 3
  protectsUsersAndContinuity : Bool -- n.º 4
  days : Nat                       -- requested duration
  justifiedExtension : Bool        -- n.º 2

/-- Source: Portaria 196-A/2015 [decreto] art. 36 n.º 1 (vigor 2019-07-16). Suspension of agreements and protocols:
at most 180 days unless extended on justified grounds (n.º 2); cumulative preconditions of n.º 3 and n.º 4. -/
def suspensionOk (s : Suspension) : Bool :=
  s.circumstancesInviabilize && s.priorWrittenWarning && s.breachPersistsAfterDeadline &&
  s.otherMeasuresExhausted && s.protectsUsersAndContinuity &&
  (decide (s.days ≤ 180) || s.justifiedExtension)

/-- Source: Portaria 196-A/2015 [decreto] art. 36 n.º 5 (vigor 2019-07-16). After regularisation the agreement and
payment resume from the date the situation is normalised. -/
def paymentResumes (normalised today : Date) : Bool := decide (normalised ≤ today)

/-- Beyond 180 days only a justified extension allows suspension. -/
theorem long_suspension_needs_extension (s : Suspension) (h : 180 < s.days) :
    suspensionOk s = true → s.justifiedExtension = true := by
  intro hs
  have h' : decide (s.days ≤ 180) = false := by simp; omega
  simp only [suspensionOk, h', Bool.false_or, Bool.and_eq_true] at hs
  exact hs.2

/-! ## Art. 37 — resolution -/

/-- Source: Portaria 196-A/2015 [decreto] art. 37 (vigor 1900-01-01). Resolution by the ISS on repeated breach:
written communication with 90 days' notice, provided continuity of service and observance of art. 38 of the
Estatuto das IPSS (requisition of assets). -/
def resolutionOk (repeatedBreach written continuity ipssArt38 : Bool) (notice effective : Date) : Bool :=
  repeatedBreach && written && noticeOk notice effective 90 && continuity && ipssArt38

/-! ## Art. 38 — regularisation -/

/-- Source: Portaria 196-A/2015 [decreto] art. 38 n.º 1 (vigor 2019-07-16). The institution may respond within 10
days of the ISS communication. -/
def responseInTime (communication response : Date) : Bool :=
  decide (communication ≤ response) && response.toDays ≤ communication.toDays + 10

/-- Source: Portaria 196-A/2015 [decreto] art. 38 n.º 4 (vigor 2019-07-16). The licensing / sanctions regime applies
when no rectification agreement (n.º 2) is reached, or the agreed deadline lapses without the breach remedied. -/
def sanctionRegimeApplies (agreedDeadline : Option Date) (today : Date) (remedied : Bool) : Bool :=
  match agreedDeadline with
  | none => true
  | some d => decide (d < today) && !remedied

/-! ## Art. 44 — transitional adequacy -/

/-- What aspect of an old agreement is at stake. -/
inductive Aspect | installations | other
  deriving DecidableEq, Repr

/-- Source: Portaria 196-A/2015 [decreto] art. 44 n.º 1 (vigor 1900-01-01). Old cooperation agreements: the portaria's
rules apply once revised or once the 3-year period from `portariaStart` ends (n.º 2), or the alternative date agreed
in justified exceptional cases (n.º 4); never to installations, which keep the rules at the initial agreement (n.º 3). -/
def newRulesApply (aspect : Aspect) (portariaStart today : Date) (revised : Bool)
    (agreedAlteration : Option Date) : Bool :=
  match aspect with
  | .installations => false
  | .other =>
      let deadline := (agreedAlteration.getD (addYears portariaStart 3))
      revised || decide (deadline < today)

theorem installations_never_adapted (s t : Date) (r : Bool) (a : Option Date) :
    newRulesApply .installations s t r a = false := rfl

end Law.Acts.Portaria_196_A_2015.P007
