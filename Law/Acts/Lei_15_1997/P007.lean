import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Lei 15/1997 (contrato individual de trabalho a bordo das embarcações de pesca), batch 007

## Articles formalized
* 5.º: grounds for fixed-term (certo) and uncertain-term (incerto) contracts, admissible causes of substitution,
  3-year cap, duration of the uncertain term, conversion into a permanent contract (n.º 7).
* 6.º: written form and mandatory contents, written extension, nullity imputable to the armador and invocable only
  by the marítimo, three days to analyse the contract before signing.
* 10.º-B: on-board complaint procedure: filing window (during the occurrence or 5 days after its end), 5-day
  decision period extendable by 3, escalation to the master within 5 days, 15 calendar days for the armador,
  exclusion of manifestly unfounded complaints, standing.
* 15.º: one-year prescription of labour credits from the day after cessation (criminal limitation period when
  criminal liability is involved); documentary proof for certain credits matured more than five years ago.
* 20.º-A: 14 h / 24 h and 72 h / 7 days work limits; daily rest of 10 h (at most two periods, one of 6 h) or 12 h
  at sea (8 consecutive); at most 14 h between rest periods.
* 22.º: one weekly rest day, a folga per rest day spent at sea, optional extra half / full day.
* 24.º: 22 working days of leave, vesting, proportional leave with an 11-day floor, 2 days per complete month for
  fixed-term contracts under one year.
* 26.º: suspension for a prolonged impediment (> 1 month), 15 working days to report availability (presumed
  abandonment), expiry of a fixed term despite suspension.
* 31.º: 60-day trial period (unless otherwise agreed), complete after 30 days at sea, free termination, deferral of
  effects until arrival at a national port.
* 33.º: compulsory death / disappearance / absolute permanent incapacity insurance, minimum 10 000 contos,
  minimum to be updated at least every five years.
* 34.º: repatriation grounds, 6-month voyage, costs (30 kg of baggage), recovery from the marítimo, deemed
  repatriation after 60 days.
* 35.º: night work of minors (22 h - 7 h or an IRCT window of at least 9 h covering 0 h - 5 h), training and
  emergency exceptions (at most 5 working days), compensatory rest within three weeks.
* 36.º: minors' daily rest (12 h, reducible to 8 h), compensatory hours, two weekly rest days, folga per day at sea.
* 36.º-A: scope of the conformity document (Portuguese flag, more than three days at sea, length >= 24 m or habitual
  navigation beyond 200 nm / the continental shelf if farther).
* 36.º-D: 4-year validity of the conformity document, one-year extension, lapse on expiry or structural change.
* 38.º: entry into force six months after publication (1997-05-31), twelve months for workers not covered by an IRCT.

## Modelling choices and readings
* Days are day numbers (`Date.toDays`) or `Date`s; periods in months / years use `Law.Prazos.addMonths`
  (corresponding day, or last day of the month). A period of `k` days from day `s` ends on `s + k`. Working days
  (art. 26 n.º 2, art. 35 n.º 2 b)) take a calendar predicate `biz` and `Law.Prazos.addC`.
* 5 n.º 7: the 3-year cap of n.º 5 is stated for termo certo, but n.º 7 converts "a termo certo ou incerto" when it
  is exceeded, so the cap is applied to both terms. "Continuar ao serviço decorridos 15 dias": still serving on a day
  after `event + 15`.
* 10-B n.º 3: the extension needs complexity and information to the crew member on or before the last day of the
  initial period. n.º 4 "nos cinco dias posteriores" is ambiguous when an unsatisfactory answer comes early: reading
  R1 counts the 5 days from the end of the decision period, reading R2 from the answer
  (`escalation_readings_differ`). Not a finding: both readings leave a working remedy.
* 15 n.º 1: the year runs from the day after cessation, so credits are extinct on any day after the
  anniversary of the cessation date (`addMonths cessation 12`), passed from a Sunday or holiday
  (Código Civil arts. 279 e) and 296). The criminal limitation period is an input date and does not
  pass. The other readings: a prescription is a duration, and its end does not pass; or, as the
  credit is claimed in court, the judicial holidays move it too.
* 20-A n.º 2: the "dividido em dois períodos" limit is applied to both regimes; at sea the longest period must be 8 h
  and the total 12 h. Hours are whole hours.
* 24 n.º 3: "seis meses completos de serviço efectivo" is approximated by six calendar months from the start
  (`addMonths start 6`); interruptions of effective service are not modelled. n.º 4 proportion: `22 * m / 12`
  (floor), with the 11-day floor.
* 31 n.º 2: "30 dias de mar" are applied whatever the agreed trial length.
* 33: amounts in contos as in the text (no conversion); the current minimum fixed by portaria is a parameter.
* 35 n.º 1: an IRCT window of `len` hours starting at hour `s` covers 0 h - 5 h iff `(24 - s) % 24 + 5 <= len`.
* 36-D: the document is valid while `today` is before `addMonths issued 48` (`+ 12` months if extended).
* 38: "seis meses após a sua publicação" read as the corresponding day under `addMonths`: 1997-11-30 / 1998-05-31.
* Judgement facts ("natureza transitória", "complexidade da matéria", "impedimento ... não imputável", "infracção
  grave", "manifestamente infundadas") are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* `atSea_daily_cap_not_binding`: at sea the 12-hour rest of 20-A n.º 2 leaves at most 12 hours of work in 24, so the
  14-hour cap of n.º 1 a) never binds there; ashore 14 + 10 = 24 exactly (`ashore_limits_tight`).
* `weekly_cap_binds`: with the one weekly rest day of art. 22, six days of 14 h (84 h) exceed the 72 h cap.
* `minor_reduced_below_adult`: the reduced 8-hour rest of art. 36 n.º 1 (1997 text) is below the 10-hour general
  minimum of 20-A n.º 2 (2020). If the two are cumulative (20-A applies to every tripulante) the reduction can never
  lower a minor's rest below the adult floor (`minor_cumulative_at_least_adult`); only a lex-specialis reading lets a
  minor rest less than an adult. Left as a note: the cumulative reading is natural and removes the gap.
* `short_contract_below_floor`: for fixed-term contracts under one year with at most 5 complete months, n.º 5 of
  art. 24 gives fewer than the 11 days of n.º 4; n.º 5 is the special rule, n.º 4 its floor for the annual case.
  `short_le_22`: n.º 5 never exceeds the 22 days of n.º 1.
* 5 n.º 4 lists "gozo de férias, folga" among causes of a "suspensão do contrato por impedimento prolongado"; leave
  and folga do not suspend the contract, and art. 26 n.º 1 requires more than one month. Read literally those items
  are never reached; the cause is modelled as given (the suspension condition is a `Bool` input).
* 34 n.º 11 counts the 60-day forfeiture only "após o período previsto no n.º 2" (6-month voyage); for the n.º 1
  grounds no forfeiture term is stated. Modelled literally.

## Left out
* 6 n.º 1 f) annex items (not in the batch text), 6 n.º 5 (keeping the contract on board), 10-B n.ºs 8-12
  (counselling, assistance, information, record, no reprisals) except as `Bool`s; 34 n.ºs 3-5, 8-9 (destination,
  organisation, State substitution); 36-A n.ºs 1-2 (competence of DGRM).
-/

namespace Law.Acts.Lei_15_1997.P007

open Law Law.Prazos

/-! ## Art. 5.º — duração -/

inductive Term | permanent | certain | uncertain
  deriving DecidableEq, Repr

/-- Source: Lei 15/1997 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Grounds that allow a termo certo. -/
structure CertainGrounds where
  transitoryWork : Bool
  startOfShipowner : Bool
  firstJobSeeker : Bool
  longTermUnemployed : Bool

/-- Source: Lei 15/1997 [decreto] art. 5 n.º 2 (vigor 1900-01-01). A termo certo is lawful only on one of the grounds. -/
def certainTermAllowed (g : CertainGrounds) : Bool :=
  g.transitoryWork || g.startOfShipowner || g.firstJobSeeker || g.longTermUnemployed

inductive UncertainCase | substitution | seasonal | campaign
  deriving DecidableEq, Repr

/-- Source: Lei 15/1997 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Termo incerto only for substitution, seasonal fishing,
or campaign fishing conditioned on quotas / licences not depending on the armador. -/
def uncertainTermAllowed (c : UncertainCase) (campaignConditioned : Bool) : Bool :=
  match c with
  | .substitution => true
  | .seasonal => true
  | .campaign => campaignConditioned

inductive AbsenceCause
  | illness | accident | unpaidLeave | holidays | folga | publicOffice | workerRepresentation | training | other
  deriving DecidableEq, Repr

/-- Source: Lei 15/1997 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Substitution is admissible only for a suspension by
prolonged impediment due to one of the listed causes. -/
def substitutionAdmissible (suspendedByProlongedImpediment : Bool) (c : AbsenceCause) : Bool :=
  suspendedByProlongedImpediment && c != .other

/-- Source: Lei 15/1997 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Three-year cap (renewals included), counted from the
start of work: last lawful day is `addMonths start 36`. -/
def capEnd (start : Date) : Date := addMonths start 36

/-- Source: Lei 15/1997 [decreto] art. 5 n.º 6, n.º 7 (vigor 1900-01-01). Conversion into a permanent contract: a fixed or
uncertain term converts when the 3-year cap is exceeded or the marítimo keeps working more than 15 days after the
substituted worker returns / the seasonal or campaign activity ends (`endEvent`). -/
def convertsToPermanent (t : Term) (start today : Date) (stillServing : Bool) (endEvent : Option Date) : Bool :=
  match t with
  | .permanent => false
  | _ =>
    decide ((capEnd start).toDays < today.toDays) ||
    (stillServing && match endEvent with
      | some e => decide (e.toDays + 15 < today.toDays)
      | none => false)

/-- Once converted, a contract stays converted on every later day (while the marítimo is still serving). -/
theorem conversion_monotone (t : Term) (start d1 d2 : Date) (ev : Option Date)
    (h : d1.toDays ≤ d2.toDays) (hc : convertsToPermanent t start d1 true ev = true) :
    convertsToPermanent t start d2 true ev = true := by
  cases t <;> simp [convertsToPermanent] at * <;>
  (cases ev <;> simp at * <;> omega)

/-- The 3-year cap also ends an uncertain-term contract whose end event has not occurred. -/
theorem uncertain_capped (start today : Date) (s : Bool)
    (h : (capEnd start).toDays < today.toDays) :
    convertsToPermanent .uncertain start today s none = true := by
  simp [convertsToPermanent, h]

/-! ## Art. 6.º — forma -/

/-- Source: Lei 15/1997 [decreto] art. 6 n.º 1 a)-f), n.º 2 (vigor 2020-12-08). Written contract signed by both parties
with the mandatory particulars; d) depends on the term; extensions also in writing. -/
structure ContractDoc where
  written : Bool
  signedByBoth : Bool
  partiesNamesResidence : Bool        -- a)
  categoryAndPay : Bool               -- b)
  datesConclusionAndEffect : Bool     -- c)
  duration : Bool                     -- d) termo certo
  substituteOrActivity : Bool         -- d) termo incerto
  fishingPlace : Bool                 -- d) campaign
  irctIfAny : Bool                    -- e) (true when no IRCT applies)
  annexItemsOrCovered : Bool          -- f)

/-- Source: Lei 15/1997 [decreto] art. 6 n.º 1 (vigor 2020-12-08). Item d) according to the kind of term. -/
def itemDOk (t : Term) (campaign : Bool) (c : ContractDoc) : Bool :=
  match t with
  | .permanent => true
  | .certain => c.duration
  | .uncertain => c.substituteOrActivity && (!campaign || c.fishingPlace)

/-- Source: Lei 15/1997 [decreto] art. 6 n.º 1, n.º 2 (vigor 2020-12-08). Form requirement. -/
def formOk (t : Term) (campaign : Bool) (c : ContractDoc) : Bool :=
  c.written && c.signedByBoth && c.partiesNamesResidence && c.categoryAndPay &&
  c.datesConclusionAndEffect && itemDOk t campaign c && c.irctIfAny && c.annexItemsOrCovered

inductive Party | armador | maritimo
  deriving DecidableEq, Repr

/-- Source: Lei 15/1997 [decreto] art. 6 n.º 3 (vigor 2020-12-08). The form defect is imputed to the armador and its
nullity may be invoked only by the marítimo. -/
def mayInvokeFormNullity (p : Party) (t : Term) (campaign : Bool) (c : ContractDoc) : Bool :=
  !formOk t campaign c && p == .maritimo

theorem armador_never_invokes (t : Term) (cp : Bool) (c : ContractDoc) :
    mayInvokeFormNullity .armador t cp c = false := by
  simp [mayInvokeFormNullity]

/-- Source: Lei 15/1997 [decreto] art. 6 n.º 4 (vigor 2020-12-08). Three days to analyse the contract before signing
(day numbers: draft received on `received`, signed on `signed`). -/
def analysisPeriodRespected (received signed : Nat) : Bool := decide (received + 3 ≤ signed)

/-! ## Art. 10.º-B — procedimento de queixa a bordo -/

/-- Source: Lei 15/1997 [decreto] art. 10-B n.º 1 (vigor 2020-12-08). Complaint filed during the occurrence or within
five continuous days from its end. -/
def complaintTimely (occStart occEnd filed : Nat) : Bool :=
  decide (occStart ≤ filed ∧ filed ≤ occEnd + 5)

/-- Source: Lei 15/1997 [decreto] art. 10-B n.º 3, n.º 5 (vigor 2020-12-08). Decision due in 5 continuous days, extended
by 3 if the matter is complex and the crew member is informed before the end of the initial period. -/
def decisionDue (filed : Nat) (complex : Bool) (informedOn : Option Nat) : Nat :=
  match informedOn with
  | some i => if complex && decide (i ≤ filed + 5) then filed + 8 else filed + 5
  | none => filed + 5

theorem decisionDue_le (f : Nat) (c : Bool) (i : Option Nat) :
    f + 5 ≤ decisionDue f c i ∧ decisionDue f c i ≤ f + 8 := by
  unfold decisionDue; cases i <;> simp <;> split <;> omega

/-- Source: Lei 15/1997 [decreto] art. 10-B n.º 4 (vigor 2020-12-08). Escalation to the master, reading R1: within the
five days after the end of the decision period, when there is no answer or it is unsatisfactory. -/
def escalationTimelyR1 (due : Nat) (answered : Option Nat) (satisfactory : Bool) (toMaster : Nat) : Bool :=
  let grievance := match answered with
    | none => true
    | some a => decide (due < a) || !satisfactory
  grievance && decide (toMaster ≤ due + 5)

/-- Source: Lei 15/1997 [decreto] art. 10-B n.º 4 (vigor 2020-12-08). Reading R2: after an unsatisfactory answer the five
days run from the answer. -/
def escalationTimelyR2 (due : Nat) (answered : Option Nat) (satisfactory : Bool) (toMaster : Nat) : Bool :=
  match answered with
  | none => decide (toMaster ≤ due + 5)
  | some a =>
    if due < a then decide (toMaster ≤ due + 5)
    else !satisfactory && decide (toMaster ≤ a + 5)

/-- The readings differ for an early unsatisfactory answer: answered on day 1 of a 5-day period, escalation on day 8. -/
theorem escalation_readings_differ :
    escalationTimelyR1 5 (some 1) false 8 = true ∧ escalationTimelyR2 5 (some 1) false 8 = false := by
  decide

/-- R2 is never more generous than R1. -/
theorem escalation_R2_le_R1 (due m : Nat) (a : Option Nat) (s : Bool)
    (h : escalationTimelyR2 due a s m = true) : escalationTimelyR1 due a s m = true := by
  cases a with
  | none => simp [escalationTimelyR1, escalationTimelyR2] at *; exact h
  | some a =>
    simp only [escalationTimelyR2, escalationTimelyR1] at *
    by_cases hd : due < a
    · simp [hd] at *; exact h
    · have ha : a ≤ due := by omega
      simp [hd] at *
      obtain ⟨h1, h2⟩ := h
      exact ⟨h1, by omega⟩

/-- Source: Lei 15/1997 [decreto] art. 10-B n.º 6 (vigor 2020-12-08). The armador has 15 calendar days to decide. -/
def armadorDue (submitted : Nat) : Nat := submitted + 15

/-- Source: Lei 15/1997 [decreto] art. 10-B n.º 13, n.º 14 (vigor 2020-12-08). Standing (crew member, professional
organisation, association, union or any person interested in the vessel's safety) and exclusion of complaints the
authorities consider manifestly unfounded. -/
def procedureApplies (hasStanding manifestlyUnfounded : Bool) : Bool := hasStanding && !manifestlyUnfounded

/-- On-board worst case (reading R1, all deadlines used): the master's decision is due at most 26 days after the end
of the occurrence. -/
theorem onboard_worst_case (occEnd filed toMaster : Nat) (c1 c2 : Bool) (i1 i2 : Option Nat)
    (hf : filed ≤ occEnd + 5) (hm : toMaster ≤ decisionDue filed c1 i1 + 5) :
    decisionDue toMaster c2 i2 ≤ occEnd + 26 := by
  have := (decisionDue_le filed c1 i1).2
  have := (decisionDue_le toMaster c2 i2).2
  omega

/-! ## Art. 15.º — prescrição -/

/-- Source: Lei 15/1997 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Credits of either party are extinct one year after the
day following cessation, the end passed from a Sunday or holiday; with criminal liability, the
criminal limitation date (input) applies. -/
def creditExtinct (cessation today : Date) (criminal : Option Date) : Bool :=
  match criminal with
  | some lim => decide (lim.toDays < today.toDays)
  | none => decide ((passaFim (addMonths cessation 12)).toDays < today.toDays)

/-- The year ends on Sunday, 8 March 2026: Monday the 9th is still in time. -/
example : creditExtinct ⟨2025, 3, 8⟩ ⟨2026, 3, 9⟩ none = false ∧
    creditExtinct ⟨2025, 3, 8⟩ ⟨2026, 3, 10⟩ none = true ∧
    creditExtinct ⟨2025, 3, 8⟩ ⟨2026, 3, 9⟩ (some ⟨2026, 3, 8⟩) = true := by
  decide +kernel

inductive CreditKind | missedHolidays | abusiveSanction | overtime | other
  deriving DecidableEq, Repr

/-- Source: Lei 15/1997 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Holiday, abusive-sanction and overtime credits matured
more than five years ago can be proved only by a suitable document. -/
def documentaryProofRequired (k : CreditKind) (matured today : Date) : Bool :=
  k != .other && decide ((addMonths matured 60).toDays < today.toDays)

/-! ## Art. 20.º-A — limites de tempo de trabalho e de descanso -/

/-- Source: Lei 15/1997 [decreto] art. 20-A n.º 1 (vigor 2020-12-08). Work incl. overtime: at most 14 h in 24 h and 72 h in
seven days. -/
def workWithinLimits (h24 h7d : Nat) : Bool := decide (h24 ≤ 14 ∧ h7d ≤ 72)

/-- Source: Lei 15/1997 [decreto] art. 20-A n.º 2 (vigor 2020-12-08). Daily rest: one or two periods; ashore at least 10 h
with one period of 6 h; navigating at least 12 h with 8 consecutive. -/
def restOk (atSea : Bool) (p : List Nat) : Bool :=
  let total := p.foldr (· + ·) 0
  let longest := p.foldr max 0
  decide (1 ≤ p.length ∧ p.length ≤ 2) &&
  (if atSea then decide (12 ≤ total ∧ 8 ≤ longest) else decide (10 ≤ total ∧ 6 ≤ longest))

/-- Source: Lei 15/1997 [decreto] art. 20-A n.º 3 (vigor 2020-12-08). At most 14 h between two rest periods. -/
def intervalOk (gap : Nat) : Bool := decide (gap ≤ 14)

/-- At sea the 14-hour cap never binds: 12 h of rest leaves at most 12 h of work in a 24-hour period. -/
theorem atSea_daily_cap_not_binding (p : List Nat) (work : Nat)
    (hr : restOk true p = true) (h24 : work + p.foldr (· + ·) 0 ≤ 24) : work ≤ 12 := by
  simp [restOk] at hr; omega

/-- Ashore the limits are tight: 14 h of work and a 10 h rest split 6 + 4 fill the 24 hours exactly. -/
theorem ashore_limits_tight : restOk false [6, 4] = true ∧ workWithinLimits 14 14 = true ∧ 14 + 6 + 4 = 24 := by
  decide

/-- With one weekly rest day (art. 22 n.º 1), six days at the daily maximum exceed the weekly cap. -/
theorem weekly_cap_binds : workWithinLimits 14 (6 * 14) = false ∧ workWithinLimits 14 (5 * 14) = true := by
  decide

/-! ## Art. 22.º — descanso semanal -/

/-- Source: Lei 15/1997 [decreto] art. 22 n.º 1, n.º 3 (vigor 1900-01-01). Weekly rest in half-days: at least 2 (one day),
plus an agreed complementary half or full day (0, 1 or 2 half-days). -/
def weeklyRestOk (restHalfDays agreedExtraHalfDays : Nat) : Bool :=
  decide (agreedExtraHalfDays ≤ 2 ∧ 2 + agreedExtraHalfDays ≤ restHalfDays)

/-- Source: Lei 15/1997 [decreto] art. 22 n.º 2 (vigor 1900-01-01). One folga per rest day spent at sea, taken after arrival
at the home port or added to the leave. -/
def folgasOwed (restDaysAtSea : Nat) : Nat := restDaysAtSea

/-! ## Art. 24.º — férias -/

/-- Source: Lei 15/1997 [decreto] art. 24 n.º 1 (vigor 1900-01-01). 22 working days of paid leave per calendar year. -/
def annualLeave : Nat := 22

/-- Source: Lei 15/1997 [decreto] art. 24 n.º 2, n.º 3 (vigor 1900-01-01). First vesting date: 1 January of the next year,
or, for a start in the second half of the year, after six complete months (approximated by calendar months). -/
def firstVesting (start : Date) : Date :=
  if 7 ≤ start.m then addMonths start 6 else ⟨start.y + 1, 1, 1⟩

/-- Source: Lei 15/1997 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Leave proportional to service in the year
(`months` of 12), never below 11 working days. -/
def proportionalLeave (months : Nat) : Nat := max 11 (annualLeave * min months 12 / 12)

/-- Source: Lei 15/1997 [decreto] art. 24 n.º 5 (vigor 1900-01-01). Fixed-term contract shorter than one year: 2 working days
per complete month of service. -/
def shortContractLeave (completeMonths : Nat) : Nat := 2 * completeMonths

/-- Source: Lei 15/1997 [decreto] art. 24 n.º 5, n.º 4 (vigor 1900-01-01). Applicable entitlement. -/
def leaveEntitlement (fixedTermUnderOneYear : Bool) (months : Nat) : Nat :=
  if fixedTermUnderOneYear then shortContractLeave months else proportionalLeave months

theorem short_le_22 (m : Nat) (h : m < 12) : shortContractLeave m ≤ annualLeave := by
  simp [shortContractLeave, annualLeave]; omega

theorem short_contract_below_floor (m : Nat) (h : m ≤ 5) : shortContractLeave m < 11 := by
  simp [shortContractLeave]; omega

theorem proportional_bounds (m : Nat) : 11 ≤ proportionalLeave m ∧ proportionalLeave m ≤ 22 := by
  simp only [proportionalLeave, annualLeave]; omega

/-- Source: Lei 15/1997 [decreto] art. 24 n.º 6, n.º 7 (vigor 1900-01-01). Leave cannot be exchanged for compensation
(outside the general regime's cases), but vested and untaken leave is paid on cessation. -/
def leavePaidOut (cessation : Bool) (generalRegimeCase : Bool) : Bool := cessation || generalRegimeCase

/-! ## Art. 26.º — suspensão por impedimento prolongado -/

/-- Source: Lei 15/1997 [decreto] art. 26 n.º 1 (vigor 1900-01-01). The contract is suspended when the marítimo, ashore, is
prevented from embarking for a reason not imputable to him and the impediment lasts more than a month or is
foreseen to last longer. -/
def suspended (notImputable : Bool) (impStart today : Date) (foreseenLonger : Bool) : Bool :=
  notImputable && (decide ((addMonths impStart 1).toDays < today.toDays) || foreseenLonger)

/-- Source: Lei 15/1997 [decreto] art. 26 n.º 2 (vigor 1900-01-01). After the impediment ends (day `e`), failure to report
availability within 15 consecutive working days raises the presumption of abandonment. -/
def presumedAbandonment (biz : Nat → Bool) (e : Nat) (reported : Option Nat) : Nat → Bool := fun today =>
  let last := addC biz e 15
  match reported with
  | some r => decide (last < r) && decide (last < today)
  | none => decide (last < today)

/-- Source: Lei 15/1997 [decreto] art. 26 n.º 4 (vigor 1900-01-01). A fixed-term contract still expires at its end,
suspended or not. -/
def termExpired (termEnd today : Date) (_suspended : Bool) : Bool := decide (termEnd.toDays < today.toDays)

/-! ## Art. 31.º — período experimental -/

/-- Source: Lei 15/1997 [decreto] art. 31 n.º 1, n.º 2 (vigor 1900-01-01). Trial of 60 days unless otherwise agreed; deemed
completed after 30 days at sea. -/
def trialCompleted (agreed : Option Nat) (calendarDays seaDays : Nat) : Bool :=
  decide (agreed.getD 60 ≤ calendarDays) || decide (30 ≤ seaDays)

/-- Source: Lei 15/1997 [decreto] art. 31 n.º 3 (vigor 1900-01-01). During the trial either party may terminate without
notice, cause or compensation. -/
def freeTermination (agreed : Option Nat) (calendarDays seaDays : Nat) : Bool :=
  !trialCompleted agreed calendarDays seaDays

/-- Source: Lei 15/1997 [decreto] art. 31 n.º 4 (vigor 1900-01-01). A termination given at sea takes effect when the ship
reaches a national port. -/
def terminationEffective (noticeDay : Nat) (atSea : Bool) (arrivalNationalPort : Nat) : Nat :=
  if atSea then max noticeDay arrivalNationalPort else noticeDay

/-- 30 days at sea close the trial whatever trial length was agreed. -/
theorem sea_days_close_trial (a : Option Nat) (c s : Nat) (h : 30 ≤ s) : freeTermination a c s = false := by
  simp [freeTermination, trialCompleted, h]

/-! ## Art. 33.º — seguro -/

/-- Source: Lei 15/1997 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Original minimum insured amount, in contos. -/
def originalMinContos : Nat := 10000

/-- Source: Lei 15/1997 [decreto] art. 33 n.º 1, n.º 2 (vigor 1900-01-01). The armador must insure death, disappearance at
sea and absolute permanent incapacity for at least the minimum in force (original or updated by portaria). -/
def insuranceCompliant (hasPolicy : Bool) (insured currentMin : Nat) : Bool :=
  hasPolicy && decide (max originalMinContos currentMin ≤ insured)

/-- Source: Lei 15/1997 [decreto] art. 33 n.º 2 (vigor 1900-01-01). The minimum must be updated at least every five years. -/
def updateOverdue (lastUpdateYear year : Nat) : Bool := decide (lastUpdateYear + 5 < year)

/-! ## Art. 34.º — repatriamento -/

inductive RepatGround
  | foreignEndOfTerm | noticeEnded | medical | shipwreck | armadorDefault | warZone | employmentEnded
  deriving DecidableEq, Repr

/-- Source: Lei 15/1997 [decreto] art. 34 n.º 1 a)-g), n.º 2 (vigor 1900-01-01). Right to repatriation: c) requires medical
clearance to travel, f) requires refusal to go to the war zone; also after six months of voyage. -/
def repatriationRight (g : Option RepatGround) (medicalClearance refusesWarZone : Bool) (voyageMonths : Nat) : Bool :=
  decide (6 ≤ voyageMonths) ||
  match g with
  | some .medical => medicalClearance
  | some .warZone => refusesWarZone
  | some _ => true
  | none => false

/-- Source: Lei 15/1997 [decreto] art. 34 n.º 6 d) (vigor 1900-01-01). Baggage carried at the armador's cost: up to 30 kg. -/
def baggageCoveredKg (kg : Nat) : Nat := min kg 30

/-- Source: Lei 15/1997 [decreto] art. 34 n.º 7 (vigor 1900-01-01). Cost recoverable (by court action) only for a
repatriation caused by a serious breach by the marítimo. -/
def costRecoverable (seriousBreachByMaritimo : Bool) : Bool := seriousBreachByMaritimo

/-- Source: Lei 15/1997 [decreto] art. 34 n.º 11 (vigor 1900-01-01). Repatriation deemed effected on arrival, or when not
claimed within 60 days (or the longer collective-agreement period) after the six-month period of n.º 2 (`sixMonthEnd`). -/
def deemedEffected (arrived : Bool) (sixMonthEnd : Option Nat) (irctDays : Nat) (today : Nat) : Bool :=
  arrived || match sixMonthEnd with
    | some e => decide (e + max 60 irctDays < today)
    | none => false

/-! ## Art. 35.º — trabalho noturno de menores -/

/-- Source: Lei 15/1997 [decreto] art. 35 n.º 1 (vigor 2020-12-08). An IRCT night window of `len` (>= 9) hours from hour `s`
must cover 0 h - 5 h. -/
def irctWindowValid (s len : Nat) : Bool := decide (s < 24 ∧ 9 ≤ len ∧ (24 - s) % 24 + 5 ≤ len)

/-- Source: Lei 15/1997 [decreto] art. 35 n.º 1 (vigor 2020-12-08). Hour `h` falls in the prohibited night period: 22 h - 7 h,
or the IRCT window. -/
def inNight (irct : Option (Nat × Nat)) (h : Nat) : Bool :=
  match irct with
  | none => decide (22 ≤ h ∨ h < 7)
  | some (s, len) => decide ((h + 24 - s) % 24 < len)

/-- Source: Lei 15/1997 [decreto] art. 35 n.º 1, n.º 2 (vigor 2020-12-08). A minor may work at hour `h` outside the night
period, for training outside 0 h - 5 h, or in an emergency with no other crew available for at most 5 working days. -/
def minorMayWork (irct : Option (Nat × Nat)) (h : Nat) (training emergency noOtherCrew : Bool) (emergencyDays : Nat) : Bool :=
  !inNight irct h || (training && decide (5 ≤ h)) || (emergency && noOtherCrew && decide (emergencyDays ≤ 5))

/-- Source: Lei 15/1997 [decreto] art. 35 n.º 3 (vigor 2020-12-08). Equivalent compensatory rest within the following three
weeks (21 days). -/
def compensatoryRestDue (emergencyEnd : Nat) : Nat := emergencyEnd + 21

/-- Outside emergencies a minor never works between 0 h and 5 h under the default window. -/
theorem minor_core_night_protected (h : Nat) (t : Bool) (hh : h < 5) :
    minorMayWork none h t false false 0 = false := by
  simp [minorMayWork, inNight]; omega

/-- Every valid IRCT window places 0 h - 5 h in the prohibited period. -/
theorem irct_window_covers_core (s len h : Nat) (hv : irctWindowValid s len = true) (hh : h < 5) :
    inNight (some (s, len)) h = true := by
  simp [irctWindowValid, inNight] at *; omega

/-! ## Art. 36.º — descanso de menores -/

/-- Source: Lei 15/1997 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Minors: 12 consecutive hours of rest per 24 h, reducible
to 8 consecutive hours during fishing, unloading, arrival in port or for safety reasons. -/
def minorRestOk (consecutive : Nat) (reducibleCircumstance : Bool) : Bool :=
  decide (12 ≤ consecutive) || (reducibleCircumstance && decide (8 ≤ consecutive))

/-- Source: Lei 15/1997 [decreto] art. 36 n.º 2 (vigor 1900-01-01). Compensatory hours for a reduced rest. -/
def minorCompensatoryHours (consecutive : Nat) : Nat := 12 - consecutive

/-- Source: Lei 15/1997 [decreto] art. 36 n.º 3, n.º 4 (vigor 1900-01-01). Two weekly rest days per seven days, and a folga
for each such day spent at sea. -/
def minorWeeklyRestOk (restDays : Nat) : Bool := decide (2 ≤ restDays)

/-- Lex-specialis reading: the reduced minors' rest (8 h) is below the general ashore minimum of 20-A n.º 2. -/
theorem minor_reduced_below_adult : minorRestOk 8 true = true ∧ restOk false [8] = false := by decide

/-- Cumulative reading: when 20-A also applies, a minor's daily rest is never below the adult floor. -/
theorem minor_cumulative_at_least_adult (sea r : Bool) (p : List Nat)
    (h : restOk sea p = true ∧ minorRestOk (p.foldr max 0) r = true) : 10 ≤ p.foldr (· + ·) 0 := by
  obtain ⟨h1, _⟩ := h
  cases sea <;> simp [restOk] at h1 <;> omega

/-! ## Art. 36.º-A, 36.º-D — documento de conformidade -/

/-- Source: Lei 15/1997 [decreto] art. 36-A n.º 3 (vigor 2020-12-08). Vessels needing the conformity document: Portuguese
flag, more than three days at sea, and length >= 24 m (in cm) or habitual navigation beyond 200 nm or beyond the outer
edge of the continental shelf if farther. -/
def conformityDocRequired (ptFlag : Bool) (daysAtSea lengthCm habitualNm shelfNm : Nat) : Bool :=
  ptFlag && decide (3 < daysAtSea) && (decide (2400 ≤ lengthCm) || decide (max 200 shelfNm < habitualNm))

/-- Source: Lei 15/1997 [decreto] art. 36-D n.º 1, n.º 2 (vigor 2020-12-08). Valid four years, extendable once by one year on
a reasoned request after prior inspection; lapses on expiry or on any structural alteration. -/
def conformityDocValid (issued today : Date) (extended structuralChange : Bool) : Bool :=
  !structuralChange && decide (today.toDays < (addMonths issued (if extended then 60 else 48)).toDays)

/-! ## Art. 38.º — entrada em vigor -/

/-- Source: Lei 15/1997 [decreto] art. 38 (vigor 1900-01-01). Publication date (DR n.º 125/1997 of 1997-05-31). -/
def publication : Date := ⟨1997, 5, 31⟩

/-- Source: Lei 15/1997 [decreto] art. 38 (vigor 1900-01-01). Entry into force six months after publication; twelve months for
workers not covered by an IRCT. -/
def entryIntoForce (coveredByIRCT : Bool) : Date :=
  addMonths publication (if coveredByIRCT then 6 else 12)

/-- The six-month date falls on 30 November (November has no 31st); the twelve-month one on 1998-05-31. -/
theorem entry_dates : entryIntoForce true = ⟨1997, 11, 30⟩ ∧ entryIntoForce false = ⟨1998, 5, 31⟩ := by
  decide

end Law.Acts.Lei_15_1997.P007
