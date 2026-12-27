import Law.Common

/-!
# Varios batch 1831: DL 163/2006 (entry into force), DL 310/2009 (OTOC reform and Estatuto), DL 57/2016
# (hiring of PhD researchers), DL 35/2020 (carcinogens: transitional limits, risk assessment, records),
# Lei 17/2014 (maritime spatial planning) and Lei 102/2015 (crowdfunding: CMVM / Banco de Portugal)

## Articles formalized
* DL 163/2006 [decreto] art. 26 (entry into force six months after publication, 2006-08-08).
* DL 310/2009 [decreto] art. 7 (elections within 180 days of publication, 2009-10-26; mandate counted from the
  following year), art. 8 (120 days / 180 days / one year from entry into force; registrations kept);
  [anexo2] art. 16 (return of books within 60 days; release from information duty), art. 17 (substitution of a
  TOC: no acceptance while liquid and exigible credits are unpaid; 30-day answer; conciliation before arbitration).
* DL 57/2016 art. 5 (five-year window, extension, interview weight at most 10 %), art. 7 (exclusive dedication and
  permitted income, teaching cap 4 h/week and annual average 3 h/week), art. 13 (jury of 3 to 5, majority from the
  area, no abstentions, 90 days), art. 15 (reference level, two thirds for full time, one-year permanence), art. 18
  and art. 19 (upward revision after three years by agreement), art. 23 (transitional competitions, FCT charges).
* DL 35/2020 [decreto] art. 5 (transitional limit values by agent and date); [anexo3] art. 4 (risk assessment and
  its repetition), art. 4-A (exceeding the limit value), art. 17 (records kept 40 years; destination on closure).
* Lei 17/2014 art. 11-A (deep-sea mining moratorium), art. 19 (concession: uninterrupted use over 12 months, at
  most 50 years), art. 20 (licence: temporary, intermittent or seasonal use, at most 25 years), art. 30 (six months
  for complementary legislation from publication 2014-04-10), art. 31 (three-yearly report), art. 31-A (regional
  development up to 200 nautical miles; binding central opinion on integrity and sovereignty).
* Lei 102/2015 art. 16-A (prior opinion of the Banco de Portugal, 15 days), art. 16-B (revocation: transfer of
  contracts, change of corporate object within 3 months).

## Modelling choices and readings
* Publication dates are taken from the DB header of each act. "seis meses" / "um ano" / "3 meses" are calendar
  months (`addMonths`, the day clamped to the end of a shorter month); "N dias" are calendar days added to the
  trigger date (the day of the trigger not counted).
* DL 310/2009 art. 8: the entry into force of DL 310/2009 is not in this batch and is a parameter. The art. 9
  ceiling of the Estatuto (points) is a parameter.
* DL 57/2016 art. 7 n.º 4 e): "máximo de quatro horas por semana" is checked week by week and "valor médio anual de
  três horas semanais" on the average over the weeks given (compared as `sum ≤ 3 * weeks`).
* DL 57/2016 art. 13 n.º 3 b) "maioritariamente" is a strict majority (`2 * inArea > size`).
* DL 57/2016 art. 23 n.º 1 «há mais de três anos, seguidos ou interpolados» is three years and one
  day: each of the two times has its whole months and the days beyond them, and the caller adds up
  the periods. n.º 5 refers to "o período
  referido no n.º 2 do artigo 6.º", which (read from the DB) is three years automatically renewable up to six; both
  readings are given (`fctPeriodMonthsInitial`, `fctPeriodMonthsMax`).
* DL 35/2020 art. 5: "Até <data>" is inclusive; "a partir de <data>" is inclusive. The limit values themselves are in
  anexo I (not in this batch): the model only says which regime (transitional or definitive) applies.
* DL 35/2020 anexo3 art. 4 n.º 2: the repetition "de três em três meses" is tied to the triggers a) to c).
* Lei 17/2014 art. 11-A "até 1 de janeiro de 2050": the moratorium covers dates strictly before 2050-01-01.
* Lei 17/2014 arts. 19-20: a use is "prolongado" when uninterrupted and longer than 12 months (12
  months and one day already is: the input has the days beyond the whole months); every other
  private use (temporary, intermittent, seasonal) is under licence.

## Findings
None.

## Notes (not findings)
* DL 57/2016 arts. 18 n.º 3 and 19 n.º 3 refer to "os parâmetros a que se refere o n.º 2 do artigo 15.º", but art.
  15 n.º 2 (DB text) only says the call notice states the research career category; n.ºs 3 and 4 are revoked. The
  revision rule (upward, after three years, by agreement, considering the work done) still works; the stale
  reference changes nothing decisive.
* DL 35/2020 anexo3: whether the limit is exceeded or not, the measurement frequency is three months (art. 4 n.º 2 b)
  vs art. 4-A n.º 4; `three_month_cycle_both_sides`); exceeding additionally triggers an immediate new determination
  (art. 4-A n.º 1 b)), so this is not a gap.
* DL 310/2009 anexo2 art. 16 n.º 1 «descriminem» (for «discriminem»): a slip that changes nothing.
* DL 57/2016 art. 23 n.ºs 1 dates (2017, 2018) and DL 35/2020 art. 5 dates are mostly spent; formalized as stated.

## Left out
Content of the assessment criteria (DL 57/2016 art. 5 n.º 4), the anexo I limit values, the substance of the
complementary diplomas (Lei 17/2014 art. 30), the CMVM-fixed transfer period (art. 16-B n.º 4: an input).
-/

namespace Law.Acts.Varios.P1831

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, Nat.min t.d (Date.daysInMonth y m)⟩

/-- Last day of a period of `k` months that starts on `t` (same day number `k` months later). -/
def deadlineMonths (t : Date) (k : Nat) : Date := addMonths t k

/-- Last day of a period of `k` days counted from `t` (the day `t` not counted). -/
def deadlineDays (t : Date) (k : Nat) : Date := t.addDays k

/-- A date is within the deadline when it is not after the last day. -/
def withinDeadline (last act : Date) : Bool := decide (act ≤ last)

/-! ## DL 163/2006 -/

/-- Source: DL 163/2006 [decreto] art. 26 (vigor 1900-01-01). Publication date (DR n.º 152/2006, 2006-08-08). -/
def dl163_publication : Date := ⟨2006, 8, 8⟩

/-- Source: DL 163/2006 [decreto] art. 26 (vigor 1900-01-01). Enters into force six months after publication. -/
def dl163_entryIntoForce : Date := addMonths dl163_publication 6

theorem dl163_entry_date : dl163_entryIntoForce = ⟨2007, 2, 8⟩ := by decide

/-! ## DL 310/2009 [decreto] -/

/-- Source: DL 310/2009 [decreto] art. 7 (vigor 1900-01-01). Publication date (DR n.º 207/2009, 2009-10-26). -/
def dl310_publication : Date := ⟨2009, 10, 26⟩

/-- Source: DL 310/2009 [decreto] art. 7 (vigor 1900-01-01). Last day for the OTOC elections: 180 days after
publication. -/
def dl310_electionDeadline : Date := deadlineDays dl310_publication 180

/-- Source: DL 310/2009 [decreto] art. 7 (vigor 1900-01-01). The elections are timely when held by the deadline;
the mandate is counted from the year after the elections. -/
structure ElectionOutcome where
  timely : Bool
  mandateStartYear : Nat
  deriving Repr, DecidableEq

/-- Source: DL 310/2009 [decreto] art. 7 (vigor 1900-01-01). Outcome of elections held on `d`. -/
def dl310_elections (d : Date) : ElectionOutcome :=
  { timely := withinDeadline dl310_electionDeadline d, mandateStartYear := d.y + 1 }

theorem dl310_election_deadline_date : dl310_electionDeadline = ⟨2010, 4, 24⟩ := by decide +kernel

/-- Elections held late in the year still start the mandate on the next calendar year, so the counted mandate
never starts in the year of the vote. -/
theorem dl310_mandate_after_vote (d : Date) : (dl310_elections d).mandateStartYear > d.y := by
  simp [dl310_elections]

/-- Source: DL 310/2009 [decreto] art. 8 (vigor 1900-01-01). Transitional duties, counted from the entry into force. -/
inductive TransitionalDuty
  | communicateTechResponsible   -- n.º 1: accounting companies, 120 days
  | adaptProfessionalCompany     -- n.º 2: professional companies of TOC, 180 days
  | regularisePoints             -- n.º 3: TOC above the art. 9 ceiling, one year
  deriving Repr, DecidableEq

/-- Source: DL 310/2009 [decreto] art. 8 n.º 1-3 (vigor 1900-01-01). Last day for each transitional duty. -/
def dl310_transitionalDeadline (entry : Date) : TransitionalDuty → Date
  | .communicateTechResponsible => deadlineDays entry 120
  | .adaptProfessionalCompany => deadlineDays entry 180
  | .regularisePoints => deadlineMonths entry 12

/-- Source: DL 310/2009 [decreto] art. 8 n.º 1-3 (vigor 1900-01-01). Which duty binds a given subject: only subjects
existing (or above the ceiling) at the publication date. `ceiling` is the art. 9 limit of the Estatuto. -/
def dl310_dutyApplies (existedAtPublication : Bool) (pointsAtPublication ceiling : Nat) :
    TransitionalDuty → Bool
  | .communicateTechResponsible => existedAtPublication
  | .adaptProfessionalCompany => existedAtPublication
  | .regularisePoints => decide (pointsAtPublication > ceiling)

/-- Source: DL 310/2009 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Registration of members recognised at the entry
into force is kept, whatever the rule under which they registered. -/
def dl310_registrationKept (recognisedAtEntry : Bool) (_formerLegalBasis : Nat) : Bool := recognisedAtEntry

/-! ## DL 310/2009 anexo II (Estatuto / Código deontológico) -/

/-- Source: DL 310/2009 [anexo2] art. 16 n.º 1 (vigor 1900-01-01). Return of books within 60 days of the rescission. -/
def returnDeadline (rescission : Date) : Date := deadlineDays rescission 60

/-- Source: DL 310/2009 [anexo2] art. 16 n.º 1 (vigor 1900-01-01). A return complies when made by the deadline to the
client or to whom the client indicated in writing, with a signed receipt listing the items. -/
def returnCompliant (rescission returned : Date) (toClientOrNominee signedReceipt : Bool) : Bool :=
  withinDeadline (returnDeadline rescission) returned && toClientOrNominee && signedReceipt

/-- Source: DL 310/2009 [anexo2] art. 16 n.º 2 (vigor 1900-01-01). After compliance the TOC owes no information on the
returned books, unless consultation is granted again. -/
def mustInform (returnedCompliantly consultationGrantedAgain : Bool) : Bool :=
  !returnedCompliantly || consultationGrantedAgain

/-- Source: DL 310/2009 [anexo2] art. 17 n.º 2-3 (vigor 1900-01-01). The successor TOC may accept only after asking
the predecessor (or informing the conselho directivo if contact is impossible) and while no liquid and exigible
credit of the predecessor is unpaid. -/
def mayAcceptSubstitution (askedPredecessor contactImpossible informedBoard : Bool)
    (unpaidCredit liquid exigible : Bool) : Bool :=
  (askedPredecessor || (contactImpossible && informedBoard)) && !(unpaidCredit && liquid && exigible)

/-- Source: DL 310/2009 [anexo2] art. 17 n.º 4 a) (vigor 1900-01-01). The predecessor answers within 30 days of the
request of n.º 2. -/
def predecessorAnswerDeadline (request : Date) : Date := deadlineDays request 30

/-- Source: DL 310/2009 [anexo2] art. 17 n.º 5-7 (vigor 1900-01-01). Public comment on a colleague's work needs prior
consent; arbitration by the conselho directivo only after conciliation was attempted. -/
def mayCommentPublicly (priorConsent : Bool) : Bool := priorConsent

/-- Source: DL 310/2009 [anexo2] art. 17 n.º 7 (vigor 1900-01-01). Arbitration only as last resort. -/
def mayResortToArbitration (conciliationAttemptedAndFailed : Bool) : Bool := conciliationAttemptedAndFailed

/-- An unpaid but illiquid or not yet exigible credit never blocks the substitution. -/
theorem illiquid_credit_does_not_block (a c i u e : Bool) :
    mayAcceptSubstitution a c i u false e = (a || (c && i)) ∧
    mayAcceptSubstitution a c i u true false = (a || (c && i)) := by
  cases a <;> cases c <;> cases i <;> cases u <;> cases e <;> decide

/-- A liquid, exigible, unpaid credit always blocks, whatever the contact situation. -/
theorem liquid_credit_blocks (a c i : Bool) : mayAcceptSubstitution a c i true true true = false := by
  cases a <;> cases c <;> cases i <;> decide

/-! ## DL 57/2016 -/

/-- Source: DL 57/2016 [corpo] art. 5 n.º 2-3 (vigor 2017-07-24). Look-back window in years: five, which the jury may
extend on request for socially protected suspensions (`extensionYears` is the jury's grant). -/
def lookbackYears (requested protectedSuspension juryGrants : Bool) (extensionYears : Nat) : Nat :=
  if requested && protectedSuspension && juryGrants then 5 + extensionYears else 5

/-- Source: DL 57/2016 [corpo] art. 5 n.º 5 (vigor 2017-07-24). Weight of interview / presentation in milli-percent:
at most 10 % of the total assessment. -/
def interviewWeightOk (w : Rate) : Bool := decide (0 ≤ w ∧ w ≤ 10000)

theorem lookback_never_shorter (r p j : Bool) (e : Nat) : lookbackYears r p j e ≥ 5 := by
  unfold lookbackYears; split <;> omega

/-- Source: DL 57/2016 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Regime: exclusive dedication by default, full time
by the doctorate holder's option. -/
inductive Regime | exclusive | fullTime
  deriving Repr, DecidableEq

/-- Source: DL 57/2016 [corpo] art. 7 n.º 1 (vigor 1900-01-01). -/
def regimeOf (optsFullTime : Bool) : Regime := if optsFullTime then .fullTime else .exclusive

/-- Source: DL 57/2016 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Remunerated activities compatible with exclusive
dedication. -/
inductive Income
  | authorRights | scientificEditing | industrialProperty | seminars
  | teaching (weeklyHours : List Nat) (consent priorAuthorisation unitAuthorisationIfAny exclusiveCourseResp : Bool)
  | studiesForGovernmentOrEntities | juries
  | other

/-- Source: DL 57/2016 [corpo] art. 7 n.º 4 e) (vigor 1900-01-01). Teaching: consent and authorisations, at most 4 h in
any week, annual average at most 3 h per week, no exclusive responsibility for a course or unit. -/
def teachingOk (weeks : List Nat) (consent auth unitAuth exclusiveResp : Bool) : Bool :=
  consent && auth && unitAuth && !exclusiveResp &&
  weeks.all (· ≤ 4) && decide (weeks.foldl (· + ·) 0 ≤ 3 * weeks.length)

/-- Source: DL 57/2016 [corpo] art. 7 n.º 3-4 (vigor 1900-01-01). Whether a remunerated activity is compatible with
exclusive dedication (any other remunerated activity, including liberal profession, is not). -/
def compatibleWithExclusive : Income → Bool
  | .teaching w c a u r => teachingOk w c a u r
  | .other => false
  | _ => true

/-- The 4 h weekly cap is only a peak: teaching 4 h every week of a term breaks the 3 h annual average. -/
theorem four_hours_every_week_fails (n : Nat) (h : 0 < n) :
    teachingOk (List.replicate n 4) true true true false = false := by
  have hs : ∀ k a, (List.replicate k 4).foldl (· + ·) a = a + 4 * k := by
    intro k; induction k with
    | zero => intro a; simp
    | succ k ih => intro a; simp [List.replicate_succ, List.foldl_cons, ih]; omega
  simp [teachingOk, hs]; omega

/-- Source: DL 57/2016 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Jury composition: 3 to 5 members, a strict majority
from the scientific area of the competition (or relevant related areas). -/
def juryValid (size inArea : Nat) : Bool :=
  decide (3 ≤ size ∧ size ≤ 5 ∧ inArea ≤ size ∧ 2 * inArea > size)

/-- Source: DL 57/2016 [corpo] art. 13 n.º 5 (vigor 1900-01-01). Nominal reasoned vote, no abstentions. -/
inductive Vote | favour | against | abstain
  deriving Repr, DecidableEq

/-- Source: DL 57/2016 [corpo] art. 13 n.º 5 (vigor 1900-01-01). A vote record is valid only if nobody abstains. -/
def votesValid (vs : List Vote) : Bool := vs.all (· != .abstain)

/-- Source: DL 57/2016 [corpo] art. 13 n.º 9 (vigor 1900-01-01). Final decisions within 90 days of the closing date for
applications. -/
def juryDecisionDeadline (applicationsClose : Date) : Date := deadlineDays applicationsClose 90

/-- Minimum number of members from the area for each admissible size: 2 of 3, 3 of 4, 3 of 5. -/
theorem jury_min_in_area :
    (juryValid 3 2 ∧ ¬ juryValid 3 1) ∧ (juryValid 4 3 ∧ ¬ juryValid 4 2) ∧ (juryValid 5 3 ∧ ¬ juryValid 5 2) := by
  decide

/-- Source: DL 57/2016 [corpo] art. 15 n.º 5 (vigor 2017-07-24). Full-time holders earn two thirds of the reference
level (`refLevel` is the amount of the level of n.º 1, a parameter; exact in units of 1/3 cent: returns 3 × pay). -/
def payTimesThree (refLevel : Cents) (r : Regime) : Int :=
  match r with
  | .exclusive => 3 * refLevel
  | .fullTime => 2 * refLevel

/-- Source: DL 57/2016 [corpo] art. 15 n.º 6 (vigor 2017-07-24). After a change of regime during the contract, the new
regime must be kept for at least one year (12 months). -/
def mayChangeRegimeAgain (monthsInCurrentRegimeSinceChange : Nat) (changedBefore : Bool) : Bool :=
  !changedBefore || decide (monthsInCurrentRegimeSinceChange ≥ 12)

theorem fullTime_pays_less (x : Cents) (h : 0 < x) :
    payTimesThree x .fullTime < payTimesThree x .exclusive := by
  simp only [payTimesThree]; unfold Cents at *; omega

/-- Source: DL 57/2016 [corpo] art. 18 n.º 3 (vigor 1900-01-01). Revision of the pay level in foundational public
higher-education institutions: only upward, after three years (36 months) of contract, by mutual agreement. -/
def revisionAllowed (monthsOfContract : Nat) (mutualAgreement : Bool) (oldLevel newLevel : Cents) : Bool :=
  decide (monthsOfContract ≥ 36) && mutualAgreement && decide (newLevel > oldLevel)

/-- Source: DL 57/2016 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Same revision rule in private SCTN institutions. -/
def revisionAllowedPrivate (monthsOfContract : Nat) (mutualAgreement : Bool) (oldLevel newLevel : Cents) : Bool :=
  revisionAllowed monthsOfContract mutualAgreement oldLevel newLevel

/-- Source: DL 57/2016 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Contract type in foundational institutions and, by
art. 19 n.º 2, in private institutions: contrato de trabalho a termo incerto (Código do Trabalho). -/
def contractIsUncertainTerm (foundationalOrPrivate : Bool) : Bool := foundationalOrPrivate

theorem revision_never_lowers (m : Nat) (a : Bool) (o n : Cents) (h : revisionAllowed m a o n = true) : n > o := by
  simp only [revisionAllowed, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.2

/-- Source: DL 57/2016 [corpo] art. 23 n.º 1 (vigor 2017-07-24). Deadlines of the two transitional competitions. -/
def transitionalCompetitionDeadlines : Date × Date := (⟨2017, 12, 31⟩, ⟨2018, 8, 31⟩)

/-- More than `limit` months: `days` are the days beyond the whole `months`. -/
def moreThanMonths (limit months days : Nat) : Bool :=
  decide (limit < months) || (months == limit && decide (0 < days))

/-- Source: DL 57/2016 [corpo] art. 23 n.º 1 (vigor 2017-07-24). A post held by a doctoral grant
holder is covered if the holder has worked in public institutions, or been publicly funded, for more
than three years (consecutive or not).

`daysInPublicInstitutions`, `daysPubliclyFunded`: days beyond the whole months. -/
def postCovered (monthsInPublicInstitutions daysInPublicInstitutions
    monthsPubliclyFunded daysPubliclyFunded : Nat) : Bool :=
  moreThanMonths 36 monthsInPublicInstitutions daysInPublicInstitutions ||
  moreThanMonths 36 monthsPubliclyFunded daysPubliclyFunded

/-- Either time alone counts once it passes three years by some days. -/
example : postCovered 36 20 0 0 = true ∧ postCovered 0 0 36 1 = true ∧
    postCovered 36 0 36 0 = false := by decide

/-- Source: DL 57/2016 [corpo] art. 6 n.º 2 (vigor 2017-07-24). Initial term of the contracts: three years (36 months). -/
def fctPeriodMonthsInitial : Nat := 36

/-- Source: DL 57/2016 [corpo] art. 6 n.º 2 (vigor 2017-07-24). Maximum duration with one-year renewals: six years. -/
def fctPeriodMonthsMax : Nat := 72

/-- Source: DL 57/2016 [corpo] art. 23 n.º 4-5 (vigor 2017-07-24). Months of FCT funding: the whole contract (with
renewals) when the post was held by an FCT-funded grant holder for over three years (n.º 4); otherwise, when such a
grant holder applied and lost, the art. 6 n.º 2 period minus the grant time the loser still had (n.º 5); else none.
Returns `none` for "whole contract". -/
def fctFundedMonths (postHeldByFctHolderOver3y fctHolderOver3yLost : Bool) (art6Period remainingGrantMonths : Nat) :
    Option Nat :=
  if postHeldByFctHolderOver3y then none
  else if fctHolderOver3yLost then some (art6Period - remainingGrantMonths)
  else some 0

/-- Source: DL 57/2016 [corpo] art. 23 n.º 6 (vigor 2017-07-24). The duty can be met by career-entry competitions in
the same scientific area as the grant holder. -/
def dutyMet (openedByDeadline : Bool) (careerCompetition sameArea : Bool) : Bool :=
  openedByDeadline && (!careerCompetition || sameArea)

/-- The two readings of "período referido no n.º 2 do artigo 6.º" differ by exactly three years of FCT funding. -/
theorem fct_readings_differ (r : Nat) (h : r ≤ 36) :
    (fctFundedMonths false true fctPeriodMonthsMax r).getD 0 -
      (fctFundedMonths false true fctPeriodMonthsInitial r).getD 0 = 36 := by
  simp only [fctFundedMonths, fctPeriodMonthsMax, fctPeriodMonthsInitial, Bool.false_eq_true, if_false, if_true, Option.getD_some]; omega

/-! ## DL 35/2020 -/

/-- Source: DL 35/2020 [decreto] art. 5 (vigor 2021-01-04). Agents with transitional measures in anexo I. -/
inductive Agent
  | hardwoodDust | chromiumVI | diesel (undergroundMiningOrTunnels : Bool) | cadmium | beryllium
  | arsenicIronFoundry | formaldehydeHealthFuneral | silica
  deriving Repr, DecidableEq

/-- Regime applicable to an agent on a date. -/
inductive LimitRegime | transitional | definitive | notYetApplicable
  deriving Repr, DecidableEq

/-- Source: DL 35/2020 [decreto] art. 5 n.º 1-8 (vigor 2021-01-04). Which limit value applies on `d`. -/
def limitRegime (a : Agent) (d : Date) : LimitRegime :=
  let upTo (last : Date) := if d ≤ last then LimitRegime.transitional else .definitive
  let from_ (first : Date) := if first ≤ d then LimitRegime.definitive else .notYetApplicable
  match a with
  | .hardwoodDust => upTo ⟨2023, 1, 17⟩
  | .chromiumVI => upTo ⟨2025, 1, 17⟩
  | .diesel false => from_ ⟨2023, 2, 21⟩
  | .diesel true => from_ ⟨2026, 2, 21⟩
  | .cadmium => upTo ⟨2027, 7, 11⟩
  | .beryllium => upTo ⟨2026, 7, 11⟩
  | .arsenicIronFoundry => from_ ⟨2023, 6, 25⟩
  | .formaldehydeHealthFuneral => upTo ⟨2024, 7, 11⟩
  | .silica => upTo ⟨2022, 12, 31⟩

/-- At the DB snapshot only cadmium remains under transitional values; diesel applies in tunnels and mines too. -/
theorem regimes_at_snapshot :
    limitRegime .cadmium snapshot = .transitional ∧ limitRegime .beryllium snapshot = .definitive ∧
    limitRegime (.diesel true) snapshot = .definitive := by decide

/-- Underground mining and tunnelling had three more years without the diesel limit value. -/
theorem diesel_tunnel_gap :
    limitRegime (.diesel false) ⟨2024, 1, 1⟩ = .definitive ∧
    limitRegime (.diesel true) ⟨2024, 1, 1⟩ = .notYetApplicable := by decide

/-- Source: DL 35/2020 [anexo3] art. 4 n.º 2 (vigor 1900-01-01). The risk assessment is repeated every three months
when working conditions change, the limit value is exceeded, or health surveillance so justifies. -/
def assessmentRepeatMonths (conditionsChanged limitExceeded healthSurveillance : Bool) : Option Nat :=
  if conditionsChanged || limitExceeded || healthSurveillance then some 3 else none

/-- Source: DL 35/2020 [anexo3] art. 4-A n.º 1-2 (vigor 1900-01-01). When the limit is exceeded and measures cannot be
taken within one month, or the new assessment still exceeds, work in the zone continues only with specific protective
measures and after hearing the doctor. -/
def workMayContinue (exceeded measuresWithinMonth stillExceeds specificMeasures doctorHeard : Bool) : Bool :=
  !exceeded || ((measuresWithinMonth && !stillExceeds) || (specificMeasures && doctorHeard))

/-- Source: DL 35/2020 [anexo3] art. 4-A n.º 4 (vigor 1900-01-01). Below the limit and with no important change, control
is quarterly (every 3 months). -/
def controlMonthsBelow (below importantChange : Bool) : Option Nat :=
  if below && !importantChange then some 3 else none

/-- Source: DL 35/2020 [anexo3] art. 4-A n.º 3 (vigor 1900-01-01). Foreseeable exceedance with no technical measure:
workers' representatives (or the workers) are consulted before work starts. -/
def mayStartForeseeableExceedance (protectiveMeasures consulted : Bool) : Bool := protectiveMeasures && consulted

theorem three_month_cycle_both_sides :
    assessmentRepeatMonths false true false = controlMonthsBelow true false := by decide

theorem exceeded_no_measures_blocks (w : Bool) : workMayContinue true false w false true = false := by
  cases w <;> decide

/-- Source: DL 35/2020 [anexo3] art. 17 n.º 1 (vigor 1900-01-01). Records kept at least 40 years after exposure ended. -/
def recordsKeptUntil (exposureEnd : Date) : Date := addMonths exposureEnd (40 * 12)

/-- Source: DL 35/2020 [anexo3] art. 17 n.º 2 (vigor 1900-01-01). Destination on closure of the company. -/
inductive RecordKind | general | clinical
  deriving Repr, DecidableEq

/-- Source: DL 35/2020 [anexo3] art. 17 n.º 2 (vigor 1900-01-01). Records go to ISS, clinical files to the health body. -/
def destinationOnClosure : RecordKind → String
  | .general => "ISS, I. P."
  | .clinical => "organismo competente da área governativa da saúde"

/-! ## Lei 17/2014 -/

/-- Source: Lei 17/2014 [corpo] art. 11-A (vigor 2025-04-01). Prospection and exploitation of deep-sea mining are
barred before 2050-01-01. -/
def miningBarred (d : Date) : Bool := decide (d < ⟨2050, 1, 1⟩)

/-- Source: Lei 17/2014 [corpo] art. 19-20 (vigor 1900-01-01). Title needed for private use of the maritime space. -/
inductive Title | concession | licence
  deriving Repr, DecidableEq

/-- Source: Lei 17/2014 [corpo] art. 19 n.º 1-2 (vigor 1900-01-01). Prolonged use: uninterrupted and
over 12 months.

`days`: days beyond the whole months. -/
def prolongedUse (uninterrupted : Bool) (months days : Nat) : Bool :=
  uninterrupted && moreThanMonths 12 months days

/-- Source: Lei 17/2014 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Title required: concession for prolonged use,
licence for temporary, intermittent or seasonal use. -/
def titleRequired (uninterrupted : Bool) (months days : Nat) : Title :=
  if prolongedUse uninterrupted months days then .concession else .licence

/-- Source: Lei 17/2014 [corpo] art. 19 n.º 3 (vigor 1900-01-01) and art. 20 n.º 2: maximum duration in years. -/
def maxDurationYears : Title → Nat
  | .concession => 50
  | .licence => 25

/-- Source: Lei 17/2014 [corpo] art. 19 n.º 3 (vigor 1900-01-01). A title duration is admissible up to its maximum. -/
def durationOk (t : Title) (years : Nat) : Bool := decide (years ≤ maxDurationYears t)

/-- Exactly 12 months of uninterrupted use, to the day, is still under licence; one more month needs
a concession. -/
theorem twelve_month_cliff :
    titleRequired true 12 0 = .licence ∧ titleRequired true 13 0 = .concession := by decide

/-- So does a use of 12 months and ten days. -/
example : titleRequired true 12 10 = .concession := by decide

/-- An intermittent use needs only a licence, however long it lasts. -/
theorem intermittent_always_licence (m d : Nat) : titleRequired false m d = .licence := by
  simp [titleRequired, prolongedUse]

/-- Source: Lei 17/2014 [corpo] art. 30 (vigor 1900-01-01). Complementary diplomas due within six months of
publication (DR n.º 71/2014, 2014-04-10). -/
def complementaryDeadline : Date := addMonths ⟨2014, 4, 10⟩ 6

theorem complementary_deadline_date : complementaryDeadline = ⟨2014, 10, 10⟩ := by decide

/-- Source: Lei 17/2014 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Reports to the Assembleia da República every three
years: consecutive report years are at most three apart. -/
def reportsOnSchedule : List Nat → Bool
  | a :: b :: rest => decide (b ≤ a + 3) && reportsOnSchedule (b :: rest)
  | _ => true

/-- Source: Lei 17/2014 [corpo] art. 31-A n.º 1 (vigor 1900-01-01). Matters developed by regional legislative decree
when the area is adjacent to the archipelago within 200 nautical miles. -/
def regionalDecreeApplies (adjacentToArchipelago : Bool) (distanceNm : Nat) (matterArticle : Nat) : Bool :=
  adjacentToArchipelago && decide (distanceNm ≤ 200) &&
  decide ((8 ≤ matterArticle ∧ matterArticle ≤ 11) ∨ (13 ≤ matterArticle ∧ matterArticle ≤ 25) ∨
          (27 ≤ matterArticle ∧ matterArticle ≤ 29) ∨ matterArticle = 31)

/-- Source: Lei 17/2014 [corpo] art. 31-A n.º 1 (vigor 1900-01-01). The central administration's opinion is mandatory;
it binds only on integrity and sovereignty of the State. -/
def centralOpinionBinding (integritySovereignty : Bool) : Bool := integritySovereignty

/-- Source: Lei 17/2014 [corpo] art. 31-A n.º 3 d) (vigor 1900-01-01). Exclusive regional competence to license within
the public maritime domain, except where integrity and sovereignty are at stake. -/
def regionLicensesExclusively (adjacentWithin200 integritySovereignty : Bool) : Bool :=
  adjacentWithin200 && !integritySovereignty

/-! ## Lei 102/2015 -/

/-- Source: Lei 102/2015 [corpo] art. 16-A n.º 1 (vigor 1900-01-01). The CMVM asks the Banco de Portugal for an
opinion before authorising entities of art. 4 n.º 2 a), c), d) or any other BdP-supervised entity. -/
def bdpOpinionRequired (art4n2 : Char) (bdpSupervised : Bool) : Bool :=
  art4n2 = 'a' || art4n2 = 'c' || art4n2 = 'd' || bdpSupervised

/-- Source: Lei 102/2015 [corpo] art. 16-A n.º 2 (vigor 1900-01-01). The BdP shares relevant information within 15 days. -/
def bdpAnswerDeadline (request : Date) : Date := deadlineDays request 15

/-- Source: Lei 102/2015 [corpo] art. 16-B n.º 6 (vigor 1900-01-01). The CMVM may order the transfer of contracts when
clients did not transfer them within the period fixed. -/
def cmvmMayOrderTransfer (clientsTransferredInTime : Bool) : Bool := !clientsTransferredInTime

/-- Source: Lei 102/2015 [corpo] art. 16-B n.º 5 (vigor 1900-01-01). During the transfer period the provider may do
only operations strictly necessary to protect clients. -/
def operationAllowed (inTransferPeriod strictlyNecessary : Bool) : Bool := !inTransferPeriod || strictlyNecessary

/-- Source: Lei 102/2015 [corpo] art. 16-B n.º 7-8 (vigor 1900-01-01). Revocation does not dissolve the entity;
companies of art. 4 n.º 2 e) change their object within 3 months of the revocation. -/
def objectChangeDeadline (revocation : Date) : Date := deadlineMonths revocation 3

/-- Source: Lei 102/2015 [corpo] art. 16-B n.º 7 (vigor 1900-01-01). Revocation never implies dissolution. -/
def revocationDissolves (_revoked : Bool) : Bool := false

end Law.Acts.Varios.P1831
