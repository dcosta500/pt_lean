import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Varios batch 1798 — IPSS transition (DL 172-A/2014), PEDIP II (DL 177/94), essential public
services (Lei 23/96), Escola Portuguesa de Moçambique (DL 241/99), e-commerce (DL 7/2004),
market surveillance (DL 23/2011), IFAP (DL 195/2012)

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 172-A/2014 [decreto] art. 5`: which mandates count for the limit of Estatuto IPSS
  art. 21.º-C n.º 6 (n.º 1–2), one-year deadline to adapt statutes on pain of losing the IPSS
  qualification (n.º 4), simple majority without abstentions / plurality among proposals (n.º 5),
  prevalence of the Estatuto (n.º 6).
* `DL 177/1994 [corpo]` arts. 12 (2/3 cap, ministerial override), 15 (rescission, 40-day
  restitution, application ban), 19 (75 % gross-grant-equivalent cumulation cap, FSE excluded from the
  base), 21 (projects begun in 1993 / after 1994-01-01), 22 (transferred projects, 100 000 contos,
  120 days, deemed withdrawal).
* `Lei 23/1996 [corpo]` arts. 2 (consultation period ≥ 15 days; hearing on strategy only under
  monopoly), 5 (suspension: notice, 20-day written warning, no cross-service suspension),
  10 (6-month prescription / caducidade / action, 10 working days' notice, high-voltage exclusion).
* `DL 241/1999 [corpo]` arts. 8 (council of patrons meetings, 3-year mandate, suspension pending
  homologation), 9-A (direction 1+2, 4-year commission, appointing authority, pay equivalence),
  9-C (≤ 17 members; pole councils by school level), 13 (2-year minimum stay and consequences),
  15 (origin post ≤ 4 years, trips, cap of 3, 4-year premium), 15-A (insurance 35/65 split with cap).
* `DL 7/2004 [corpo]` arts. 19-B (48-hour blocking duty), 37 (coima frames, negligence, +1/3 for
  legal persons), 38 (accessory sanctions: ≤ 6 years, > 2 years judicial), 40 (60/40 split).
* `DL 23/2011 [decreto]` arts. 5 (customs suspension: 4 / 30 / 45 / 15 working days, tacit release),
  6 (grave economic offence; concurrence → higher coima).
* `DL 195/2012 [corpo]` arts. 9 (80 % / 70 % of the vogal's pay), 12 (n.º 6 €10 de minimis payment,
  n.º 7 €100 de minimis recovery; n.º 1–5 are competence rules, cited only where encoded).

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). Shares that the statute does not round
  (DL 7/2004 art. 40, the +1/3 aggravation) are kept exact by cross-multiplying.
* Dates of entry into force of the acts / regulations that start periods are parameters. That of DL
  172-A/2014 is known: by its art. 8 it is "no primeiro dia útil seguinte ao da sua publicação",
  Monday, 17 November 2014. The year of art. 5 n.º 4 ended on 17 November 2015, a Tuesday, so there
  is no end to pass from a Sunday or holiday.
* Months/years are counted as the corresponding day, clamped to the month's last day (`addMonths`).
* Lei 23/96 art. 10 n.ºs 1 and 2: the end of the six months passes from a Sunday or holiday (Código
  Civil, arts. 279 e) and 296). The other reading: a prescription or caducidade is a duration, and
  its end does not pass. N.º 4 is an action or injunction in court: the judicial holidays count as
  Sundays too (`ateFimEmJuizo`); in the other reading they do not.
* Working-day counts (Lei 23/96 art. 10 n.º 3, DL 23/2011 art. 5) are plain `Nat` counts; the
  calendar of working days is outside the text.
* Judgments ("pré-aviso adequado", "força maior", "funcionalmente indissociáveis", "casos
  justificados") are `Bool` inputs.
* DL 241/99 art. 15-A n.º 3: the article caps the worker's 35 % share but does not say who bears
  the excess; we assign it to the School (`schoolInsuranceShare`) — a reading, flagged here.

## Theorems (selection)
* `dl7_n4b_eq_n5`, `dl7_negligence_le_n1`, `dl7_n4a_eq_n2`: the n.º 4 frames coincide with the
  n.º 2 / n.º 5 frames; negligence never exceeds the n.º 1 frame.
* `dl7_legalPerson_min_n1`: a legal person's minimum for n.º 1 is above €3 333,33.
* `dl7_art38_interdiction_only_n2`: literally, interdiction is unavailable with n.º 4 coimas.
* `dl23_max_total`: the longest possible suspension chain is 4 + 45 + 15 = 64 working days.
* `dl177_n6_stricter_same_base`: on a common base the 2/3 cap of art. 12 n.º 6 is stricter than
  the 75 % cap of art. 19 n.º 2; `dl177_readings_differ`: whether a ministerial despacho
  (art. 12 n.º 5) also lifts n.º 6 changes the outcome.
* `dl177_21_gap_jan1`: a project begun on 1994-01-01 is covered by neither n.º of art. 21.
* `eps_trips_cap_binds`: the cap of 3 extra trips (art. 15 n.º 15) binds only when more than
  5 calendar years are spanned.
* `eps_council_dichotomy`: art. 9-C n.º 4 and n.º 5 split pole offers exhaustively and exclusively.
* `ifap_asymmetry`: amounts in (€10, €100] must be paid but an undue payment of that size may be
  left unrecovered.
* `ipss_majority_tie_no_winner`: n.º 5 gives no winner on a tie of the leading proposals.

## Notes (not findings)
* DL 172-A/2014 art. 5 n.º 1 excludes mandates "em curso" and n.º 2 subjects mandates begun "após
  a entrada em vigor"; a mandate beginning on the very day is not literally placed by either
  (`mandateCounts` treats it as not counting). n.º 6 applies to IPSS that did not adapt after the
  deadline, although n.º 4 makes them lose the qualification; harmonised by "se necessário"
  (statutes needing no change) and by loss requiring a cancellation act — no claim of conflict.
* DL 177/94 art. 22 n.º 2 omits PEDIP and SIURE, which appear in n.º 1 (`transfers`); art. 21 is a
  spent 1993–1994 transitional rule, encoded for completeness.
* DL 7/2004 art. 37 n.º 4 b) repeats the n.º 5 frame (redundant). Art. 38 n.º 2 ties interdiction
  to "coimas previstas no n.º 2 do artigo anterior"; n.º 4 a) has the same amounts but is not n.º 2.
  This may be a deliberate choice, so it is not claimed as a finding.
* DL 7/2004 art. 19-B n.º 1 is garbled; read as: blocking within 48 h for listed child-pornography
  sites, and for intimate-image ("devassa") sites when the victim or a third party has asked.
* Lei 23/96 art. 5 n.º 5 sends electronic communications to Lei 5/2004 art. 52.º-A (not read; such
  services are excluded from `suspensionLawful`'s scope by an input flag).
* DL 241/99 art. 15 n.º 3 (origin post ≤ 4 years) and n.º 16 (premium at 4 years) share the
  4-year mark; art. 13 n.º 11 lists force-majeure causes non-exhaustively ("designadamente").

## Left out
* DL 172-A/2014 art. 5 n.º 2, last part (for new mandates art. 21.º-C prevails at once over the
  statutes), n.º 3 (art. 45.º of the Estatuto stays in force until the legislation on the Registo de
  Pessoas Jurídicas Canónicas) and n.º 7 (the associations of volunteers become associações de
  solidariedade social).
* RAR 20/2004 art. 31 (organisational, triaged).
* DL 23/2011 art. 6 n.º 6 and DL 195/2012 art. 12 n.º 1–5 (competence), DL 7/2004 art. 19-B
  n.º 2–4 (who compiles the lists, judicial challenge).

## Findings
None.
-/

namespace Law.Acts.Varios.P1798

open Law
open Law.Prazos (addMonths ateFimEmJuizo passaFim)

/-! ## DL 172-A/2014 art. 5 — IPSS transition -/

/-- Source: DL 172-A/2014 [decreto] art. 5 n.º 1 (vigor 1900-01-01). A mandate counts for the
limit of Estatuto IPSS art. 21.º-C n.º 6 only if it began after entry into force (mandates already
exercised or in progress at that date are excluded); n.º 2 subjects such mandates to art. 21.º-C. -/
def mandateCounts (mandateStart entryIntoForce : Date) : Bool :=
  decide (entryIntoForce < mandateStart)

/-- Source: DL 172-A/2014 [decreto] art. 5 n.º 4 (vigor 1900-01-01). One-year deadline (from entry
into force) for IPSS to adapt their statutes. -/
def adaptationDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 12

/-- Source: DL 172-A/2014 [decreto] art. 5 n.º 4 (vigor 1900-01-01). An IPSS that did not adapt its
statutes by the deadline loses the IPSS qualification and its registration is cancelled. While the
year runs, nothing is lost. -/
def losesQualification (entryIntoForce today : Date) (adaptedOn : Option Date) : Bool :=
  decide (adaptationDeadline entryIntoForce < today) &&
    match adaptedOn with
    | some d => decide (adaptationDeadline entryIntoForce < d)
    | none => true

/-- In force on 17 November 2014. Without adaptation, nothing is lost in January 2015 nor on the
last day, 17 November 2015; the qualification is lost the day after. -/
example : losesQualification ⟨2014, 11, 17⟩ ⟨2015, 1, 15⟩ none = false ∧
    losesQualification ⟨2014, 11, 17⟩ ⟨2015, 11, 17⟩ none = false ∧
    losesQualification ⟨2014, 11, 17⟩ ⟨2015, 11, 18⟩ none = true := by decide

/-- An adaptation in time keeps the qualification on any later day. -/
theorem adaptation_in_time_keeps_qualification (e today d : Date) (h : d ≤ adaptationDeadline e) :
    losesQualification e today (some d) = false := by
  have h' : ¬ adaptationDeadline e < d := Nat.not_lt.mpr h
  simp [losesQualification, h']

/-- Source: DL 172-A/2014 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Single proposal: simple
majority of the votes cast, abstentions not counted. -/
def adaptationApproved (votesFor votesAgainst _abstentions : Nat) : Bool :=
  decide (votesAgainst < votesFor)

/-- Source: DL 172-A/2014 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Several proposals: the one
with the most votes in favour wins. -/
def pluralityWinner (votes : List Nat) (i : Nat) : Prop :=
  i < votes.length ∧ ∀ j, j < votes.length → j ≠ i → votes.getD j 0 < votes.getD i 0

/-- Source: DL 172-A/2014 [decreto] art. 5 n.º 6 (vigor 1900-01-01). After the deadline, the
Estatuto prevails over IPSS statutes not revised and adapted (where needed). -/
def estatutoPrevails (entryIntoForce today : Date) (adapted : Bool) : Bool :=
  !adapted && decide (adaptationDeadline entryIntoForce < today)

theorem ipss_majority_tie_no_winner (a b : Nat) :
    ¬ pluralityWinner [a, a, b] 0 ∧ ¬ pluralityWinner [a, a, b] 1 := by
  refine ⟨fun ⟨_, h⟩ => ?_, fun ⟨_, h⟩ => ?_⟩
  · have := h 1 (by simp) (by decide); simp at this
  · have := h 0 (by simp) (by decide); simp at this

theorem ipss_abstentions_irrelevant (f a x y : Nat) :
    adaptationApproved f a x = adaptationApproved f a y := rfl

/-! ## DL 177/1994 — PEDIP II -/

/-- Source: DL 177/1994 [corpo] art. 12 n.º 6 (vigor 1900-01-01). For profit-making entities the
total incentive (excluding FSE incentives) may not exceed two thirds of the total investment cost. -/
def withinTwoThirds (forProfit : Bool) (incentiveNonFSE totalCost : Cents) : Bool :=
  !forProfit || decide (3 * incentiveNonFSE ≤ 2 * totalCost)

/-- Source: DL 177/1994 [corpo] art. 19 n.º 2 (vigor 1900-01-01). With n.º 4–5: for profit-making
entities the gross grant equivalent of all incentives and supports may not exceed 75 % of the
relevant applications, the FSE-subsidised component being excluded from that base. -/
def withinCumulationCap (forProfit : Bool) (grossGrantEquivalent applications fseComponent : Cents) :
    Bool :=
  !forProfit || decide (100 * grossGrantEquivalent ≤ 75 * (applications - fseComponent))

/-- Source: DL 177/1994 [corpo] art. 19 n.º 1 (vigor 1900-01-01). No cumulation, for the same
relevant applications, with other incentives of the same nature or purpose. -/
def cumulationAllowed (sameApplications sameNatureOrPurpose : Bool) : Bool :=
  !(sameApplications && sameNatureOrPurpose)

/-- Source: DL 177/1994 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Reading R1: a ministerial
despacho may exceed the regulated amounts, but art. 12 n.º 6 and art. 19 n.º 2 still bind. -/
def allowedR1 (forProfit : Bool) (incentive totalCost esb applications fse : Cents) : Bool :=
  withinTwoThirds forProfit incentive totalCost && withinCumulationCap forProfit esb applications fse

/-- Source: DL 177/1994 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Reading R2: with a despacho only
the reserved limit ("sem prejuízo do n.º 2 do artigo 19.º") binds. -/
def allowedR2 (forProfit : Bool) (esb applications fse : Cents) : Bool :=
  withinCumulationCap forProfit esb applications fse

theorem dl177_n6_stricter_same_base (x base : Cents) (h : 3 * x ≤ 2 * base) (hb : 0 ≤ base) :
    100 * x ≤ 75 * base := by unfold Cents at *; omega

theorem dl177_readings_differ :
    allowedR2 true 70 100 0 = true ∧ allowedR1 true 70 100 70 100 0 = false := by decide

/-- Grounds for unilateral rescission (DL 177/94 art. 15 n.º 1, non-exhaustive "designadamente"). -/
inductive RescissionGround
  | breachImputable   -- a)
  | falseInformation  -- b)
  | other             -- other grounds admitted by "designadamente"
  deriving DecidableEq, Repr

/-- Source: DL 177/1994 [corpo] art. 15 n.º 1 (vigor 1900-01-01). IAPMEI may rescind only with the
minister's (or delegate's) authorisation, on the proposal of the responsible entity. -/
def rescissionValid (authorised proposed : Bool) (_g : RescissionGround) : Bool :=
  authorised && proposed

/-- Source: DL 177/1994 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Incentives received must be
returned within 40 days of notification of the rescission (with interest at the agreed rate). -/
def restitutionDeadline (notified : Date) : Date := notified.addDays 40

/-- Source: DL 177/1994 [corpo] art. 15 n.º 4 (vigor 1900-01-01). With n.º 5: a promoter rescinded
on ground b), or whose application was refused expressly for false information or falsified
documents, may not apply to PEDIP II, save justified cases accepted by the minister (after the
manager's opinion). -/
def barredFromApplying (ground : Option RescissionGround) (refusedForFalseInfo ministerialException : Bool) :
    Bool :=
  (ground == some .falseInformation || refusedForFalseInfo) && !ministerialException

/-- Source: DL 177/1994 [corpo] art. 15 n.º 2 (vigor 1900-01-01). In a special recovery process
IAPMEI may suspend the contract until the final decision, still being able to rescind under n.º 1 a). -/
def maySuspend (inRecoveryProcess : Bool) : Bool := inRecoveryProcess

/-- Source: DL 177/1994 [corpo] art. 21 n.º 1 (vigor 1994-07-02). Projects of great industrial
relevance begun in 1993, applying by the 60th day after the regulation's entry into force and so
recognised by despacho, are co-financed for expenses made from 1993-07-09. -/
def eligible21n1 (greatRelevance recognised : Bool) (projectStart regEntry application expense : Date) :
    Bool :=
  greatRelevance && recognised && projectStart.y == 1993 &&
    decide (application ≤ regEntry.addDays 60) && decide ((⟨1993, 7, 9⟩ : Date) ≤ expense)

/-- Source: DL 177/1994 [corpo] art. 21 n.º 2 (vigor 1994-07-02). Expenses after 1994-01-01 in
projects begun after that date may be co-financed if applications are filed by 1994-12-31. -/
def eligible21n2 (projectStart application expense : Date) : Bool :=
  decide ((⟨1994, 1, 1⟩ : Date) < projectStart) && decide ((⟨1994, 1, 1⟩ : Date) < expense) &&
    decide (application ≤ ⟨1994, 12, 31⟩)

theorem dl177_21_gap_jan1 (g r : Bool) (reg app exp : Date) :
    eligible21n1 g r ⟨1994, 1, 1⟩ reg app exp = false ∧
    eligible21n2 ⟨1994, 1, 1⟩ app exp = false := by
  simp [eligible21n1, eligible21n2]
  intro h; exact absurd h (by decide)

/-- Prior incentive scheme of a project (DL 177/94 art. 22). -/
inductive Scheme
  | SIBR | SINDAVE | PEDIP | SIURE | PRISMA
  deriving DecidableEq, Repr

/-- Source: DL 177/1994 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Projects decided by 1993-12-31
(SIBR only with total investment ≥ 100 000 contos) and on the minister's list get PEDIP II budget
cover on the terms granted. -/
def budgetCover (s : Scheme) (investmentContos : Nat) (decided : Option Date) (onList : Bool) : Bool :=
  match decided with
  | some d => decide (d ≤ ⟨1993, 12, 31⟩) && onList && (s != .SIBR || decide (100000 ≤ investmentContos))
  | none => false

/-- Source: DL 177/1994 [corpo] art. 22 n.º 2 (vigor 1900-01-01). SIBR (≥ 100 000 contos),
SINDAVE and PRISMA projects not decided by 1993-12-31 transfer to the PEDIP II schemes. -/
def transfers (s : Scheme) (investmentContos : Nat) (decided : Option Date) : Bool :=
  let undecided := match decided with
    | some d => decide (⟨1993, 12, 31⟩ < d)
    | none => true
  undecided && match s with
    | .SIBR => decide (100000 ≤ investmentContos)
    | .SINDAVE | .PRISMA => true
    | .PEDIP | .SIURE => false

/-- Source: DL 177/1994 [corpo] art. 22 n.º 3 (vigor 1900-01-01). With n.º 4: promoters have 120
days from the specific regulation's entry into force to adapt; otherwise the application is deemed
withdrawn. -/
def deemedWithdrawn (regEntry : Date) (adaptedOn : Option Date) : Bool :=
  match adaptedOn with
  | some d => decide (regEntry.addDays 120 < d)
  | none => true

/-! ## Lei 23/1996 — essential public services -/

/-- Source: Lei 23/1996 [corpo] art. 2 n.º 2 (vigor 1900-01-01). The period fixed for user
organisations to comment may not be shorter than 15 days. -/
def consultationPeriodValid (days : Nat) : Bool := decide (15 ≤ days)

/-- Source: Lei 23/1996 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Right to be heard on the
concessionaire's strategic options only where the service is provided as a monopoly. -/
def heardOnStrategy (monopoly : Bool) : Bool := monopoly

/-- A planned suspension of a public service (Lei 23/96 art. 5). -/
structure Suspension where
  forceMajeure : Bool
  adequateNotice : Bool
  dueToDefault : Bool
  writtenWarningDaysBefore : Option Nat
  warningStatesReasonAndMeans : Bool
  /-- the unpaid amount relates to another service -/
  forOtherService : Bool
  functionallyInseparable : Bool

/-- Source: Lei 23/1996 [corpo] art. 5 n.º 1-4 (vigor 2013-04-28). Notice save force majeure;
for user default, a written warning ≥ 20 days ahead stating reason and remedies; no suspension for
non-payment of another service unless functionally inseparable. (n.º 5: electronic communications
follow another regime and are outside this predicate.) -/
def suspensionLawful (s : Suspension) : Bool :=
  (s.forceMajeure || s.adequateNotice) &&
  (!s.dueToDefault ||
    (match s.writtenWarningDaysBefore with
     | some k => decide (20 ≤ k)
     | none => false) && s.warningStatesReasonAndMeans) &&
  (!s.forOtherService || s.functionallyInseparable)

/-- Price claim prescribes six months after the service, the end passed from a Sunday or holiday;
true if still enforceable on `today`. (n.º 5: not for high-voltage electricity.)

Source: Lei 23/1996 [corpo] art. 10 n.º 1 (vigor 2008-06-07);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def priceClaimAlive (highVoltage : Bool) (service today : Date) : Bool :=
  highVoltage || decide (today ≤ passaFim (addMonths service 6))

/-- A service of 8 September 2025: the six months end on Sunday, 8 March 2026. -/
example : [9, 10].map (fun d => priceClaimAlive false ⟨2025, 9, 8⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-- Right to the difference after an underpayment lapses six months after that payment, the end
passed from a Sunday or holiday.

Source: Lei 23/1996 [corpo] art. 10 n.º 2 (vigor 2008-06-07);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def differenceClaimAlive (highVoltage : Bool) (payment today : Date) : Bool :=
  highVoltage || decide (today ≤ passaFim (addMonths payment 6))

/-- Source: Lei 23/1996 [corpo] art. 10 n.º 3 (vigor 2008-06-07). Payment demand communicated in
writing at least 10 working days before the payment deadline. -/
def demandTimely (highVoltage : Bool) (workingDaysBeforeDeadline : Nat) : Bool :=
  highVoltage || decide (10 ≤ workingDaysBeforeDeadline)

/-- Action or injunction within six months from the service or the initial payment, as the case may
be. It is filed in court: the end passes from a Sunday, a holiday or the judicial holidays.

Source: Lei 23/1996 [corpo] art. 10 n.º 4 (vigor 2008-06-07);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def actionInTime (highVoltage : Bool) (start filed : Date) : Bool :=
  highVoltage || ateFimEmJuizo (addMonths start 6) filed

/-- From 3 February 2025 the six months end on Sunday, 3 August, in the judicial holidays: the last
day to sue is 1 September. -/
example : [1, 2].map (fun d => actionInTime false ⟨2025, 2, 3⟩ ⟨2025, 9, d⟩) = [true, false] := by
  decide +kernel

/-! ## DL 241/1999 — Escola Portuguesa de Moçambique -/

/-- Source: DL 241/1999 [corpo] art. 8 n.º 3 (vigor 2015-09-30). Ordinary meetings twice a year;
an extraordinary meeting on the president's initiative or that of a majority of members. -/
def extraordinaryMeetingConvened (presidentInitiative : Bool) (supporters members : Nat) : Bool :=
  presidentInitiative || decide (members < 2 * supporters)

/-- Source: DL 241/1999 [corpo] art. 8 n.º 4 (vigor 2015-09-30). With n.º 2: three-year renewable
mandate for every member except the president (vice-president elected triennially). -/
def patronMandateYears (isPresident : Bool) : Option Nat := if isPresident then none else some 3

/-- Source: DL 241/1999 [corpo] art. 8 n.º 5 (vigor 2015-09-30). A deliberation the president
considers threatening to the public interest must go to ministerial homologation and its execution
is suspended until then. -/
def deliberationExecutable (flaggedByPresident homologated : Bool) : Bool :=
  !flaggedByPresident || homologated

/-- Direction posts (DL 241/99 art. 9-A). -/
inductive DirPost | director | subdirector
  deriving DecidableEq, Repr

/-- Appointing ministers. -/
inductive Minister | primeMinister | foreignAffairs | education
  deriving DecidableEq, Repr

/-- Source: DL 241/1999 [corpo] art. 9-A n.º 4 (vigor 2015-09-30). Joint despacho appointing each
post (four-year commission). -/
def appointingMinisters : DirPost → List Minister
  | .director => [.primeMinister, .foreignAffairs, .education]
  | .subdirector => [.foreignAffairs, .education]

/-- Source: DL 241/1999 [corpo] art. 9-A n.º 4 (vigor 2015-09-30). Commission of four years. -/
def commissionYears : Nat := 4

/-- Source: DL 241/1999 [corpo] art. 9-A n.º 5 (vigor 2015-09-30). With n.º 1: one director and
two subdirectors, paid as top managers of 1st and 2nd degree respectively. -/
def payDegree : DirPost → Nat
  | .director => 1
  | .subdirector => 2

/-- School levels, in order. -/
inductive Level | preEscolar | ciclo1 | ciclo2 | ciclo3 | secundario
  deriving DecidableEq, Repr

def Level.rank : Level → Nat
  | .preEscolar => 0 | .ciclo1 => 1 | .ciclo2 => 2 | .ciclo3 => 3 | .secundario => 4

/-- Source: DL 241/1999 [corpo] art. 9-C n.º 2 (vigor 2015-09-30). At most 17 members. -/
def councilSizeValid (n : Nat) : Bool := decide (n ≤ 17)

/-- Source: DL 241/1999 [corpo] art. 9-C n.º 4 (vigor 2015-09-30). A pole has its own pedagogical
council when its offer includes levels from the 2nd basic cycle up. -/
def poleHasCouncil (highest : Level) : Bool := decide (2 ≤ highest.rank)

/-- Source: DL 241/1999 [corpo] art. 9-C n.º 5 (vigor 2015-09-30). If the offer goes only up to the
1st cycle, a pole subdirector sits on the seat school's council. -/
def subdirectorJoinsSeat (highest : Level) : Bool := decide (highest.rank ≤ 1)

theorem eps_council_dichotomy (l : Level) :
    poleHasCouncil l = !subdirectorJoinsSeat l := by cases l <;> rfl

/-- Source: DL 241/1999 [corpo] art. 13 n.º 9 (vigor 2025-05-13). A teacher placed by competition
must stay at least two years from the start of duties. -/
def leftEarly (start leave : Date) : Bool := decide (leave < addMonths start 24)

/-- Consequences of early departure. -/
structure EarlyDepartureEffect where
  repayInstallationSupport : Bool
  loseReturnSupports : Bool
  deriving DecidableEq, Repr

/-- Source: DL 241/1999 [corpo] art. 13 n.º 10 (vigor 2025-05-13). With n.º 11: early departure
obliges repayment of the installation support and forfeits the return supports (art. 15 n.º 14 a)
and c)), unless due to force majeure or a cause not imputable to the teacher. -/
def earlyDepartureEffect (start leave : Date) (forceMajeureOrNotImputable : Bool) :
    EarlyDepartureEffect :=
  let b := leftEarly start leave && !forceMajeureOrNotImputable
  ⟨b, b⟩

/-- Source: DL 241/1999 [corpo] art. 15 n.º 3 (vigor 2025-05-13). Right to keep the origin post
for up to four years of service at the School. -/
def keepsOriginPost (yearsAtSchool : Nat) : Bool := decide (yearsAtSchool ≤ 4)

/-- Source: DL 241/1999 [corpo] art. 15 n.º 15 (vigor 2025-05-13). With n.º 14 d): one return trip
per calendar year other than the first and last, at most three times. -/
def homeTrips (startYear endYear : Nat) : Nat := min 3 (endYear - startYear - 1)

theorem eps_trips_cap_binds (s e : Nat) :
    homeTrips s e < e - s - 1 ↔ s + 4 < e := by
  unfold homeTrips; omega

/-- Source: DL 241/1999 [corpo] art. 15 n.º 16 (vigor 2025-05-13). After four continuous years, a
one-off premium equal to the monthly base pay, paid in the following month. -/
def permanencePremium (continuousYears : Nat) (monthlyBase : Cents) : Cents :=
  if 4 ≤ continuousYears then monthlyBase else 0

/-- Source: DL 241/1999 [corpo] art. 15-A n.º 3 (vigor 2015-09-30). Complementary insurance: the
teacher bears 35 %, capped at what the Portuguese general regime would cost for the same risks. -/
def teacherInsuranceShareX100 (premium portugueseCost : Cents) : Int :=
  min (35 * premium) (100 * portugueseCost)

/-- Source: DL 241/1999 [corpo] art. 15-A n.º 3 (vigor 2015-09-30). School share (65 %, plus the
excess over the teacher's cap — a reading), in hundredths of a cent. -/
def schoolInsuranceShareX100 (premium portugueseCost : Cents) : Int :=
  100 * premium - teacherInsuranceShareX100 premium portugueseCost

theorem eps_school_at_least_65 (p c : Cents) :
    65 * p ≤ schoolInsuranceShareX100 p c := by
  unfold schoolInsuranceShareX100 teacherInsuranceShareX100 Cents at *; omega

/-! ## DL 7/2004 — electronic commerce -/

/-- Source: DL 7/2004 [corpo] art. 19-B n.º 1 (vigor 2026-04-20). Blocking duty: within 48 hours,
for listed child-pornography sites, and for intimate-image ("devassa") sites when requested by the
victim or a third party. Returns whether the provider complied. -/
def blockingCompliant (childPornListed devassaListed requested : Bool) (hoursToBlock : Option Nat) :
    Bool :=
  let due := childPornListed || (devassaListed && requested)
  !due || match hoursToBlock with
    | some h => decide (h ≤ 48)
    | none => false

/-- A coima frame in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Offence classes of DL 7/2004 art. 37. -/
inductive Offence
  | n1        -- n.º 1 a), c)-f)
  | n2        -- n.º 2 f) reincidence, g), h)
  | n4        -- n.º 4 omission of art. 19.º-A information or art. 19.º-B blocking
  deriving DecidableEq, Repr

/-- Source: DL 7/2004 [corpo] art. 37 n.º 1 (vigor 2026-04-20). €2 500 – €50 000. -/
def frameN1 : Frame := ⟨250000, 5000000⟩

/-- Source: DL 7/2004 [corpo] art. 37 n.º 2 (vigor 2026-04-20). €5 000 – €100 000. -/
def frameN2 : Frame := ⟨500000, 10000000⟩

/-- Source: DL 7/2004 [corpo] art. 37 n.º 4 (vigor 2026-04-20). With n.º 5: frame by offence and
culpability — n.º 4 a) dolo €5 000–€100 000, b) negligence €2 500–€50 000; other negligent
offences within the n.º 1 limits. -/
def baseFrame : Offence → (dolo : Bool) → Frame
  | .n1, _ => frameN1
  | .n2, true => frameN2
  | .n2, false => frameN1
  | .n4, true => ⟨500000, 10000000⟩
  | .n4, false => ⟨250000, 5000000⟩

/-- Source: DL 7/2004 [corpo] art. 37 n.º 6 (vigor 2026-04-20). A legal person's limits are raised
by one third; membership tested exactly as `3·amount` within `4·limits`. -/
def coimaInFrame (o : Offence) (dolo legalPerson : Bool) (amount : Cents) : Bool :=
  let f := baseFrame o dolo
  if legalPerson then decide (4 * f.lo ≤ 3 * amount ∧ 3 * amount ≤ 4 * f.hi)
  else decide (f.lo ≤ amount ∧ amount ≤ f.hi)

theorem dl7_n4b_eq_n5 : baseFrame .n4 false = baseFrame .n2 false := rfl
theorem dl7_n4a_eq_n2 : baseFrame .n4 true = baseFrame .n2 true := rfl

theorem dl7_negligence_le_n1 (o : Offence) : (baseFrame o false) = frameN1 := by cases o <;> rfl

theorem dl7_legalPerson_min_n1 (d : Bool) (a : Cents) :
    coimaInFrame .n1 d true a = true → 333334 ≤ a := by
  intro h
  unfold Cents at *
  cases d <;> simp [coimaInFrame, baseFrame, frameN1] at h <;>
    (have h1 : (1000000 : Int) ≤ 3 * a := h.1; omega)

/-- Source: DL 7/2004 [corpo] art. 38 n.º 2 (vigor 1900-01-01). With n.º 3: interdiction of activity
(and, for individuals, of company offices) may accompany only the n.º 2 coimas, for at most six years
(72 months); more than two years must be decided by a court. Returns (allowed, court needed). -/
def interdiction (o : Offence) (dolo : Bool) (months : Nat) : Bool × Bool :=
  (o == .n2 && dolo && decide (months ≤ 72), decide (24 < months))

/-- Source: DL 7/2004 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Forfeiture of the goods used may
accompany any of the offences. -/
def forfeitureAvailable (_o : Offence) : Bool := true

theorem dl7_art38_interdiction_only_n2 (m : Nat) :
    (interdiction .n4 true m).1 = false ∧ baseFrame .n4 true = baseFrame .n2 true := ⟨rfl, rfl⟩

/-- Source: DL 7/2004 [corpo] art. 40 (vigor 1900-01-01). 60 % to the State, 40 % to the applying
entity; returns the two shares exactly, in units of 10⁻⁵ cent. -/
def coimaSplit (collected : Cents) : Int × Int := (scaled collected 60000, scaled collected 40000)

theorem dl7_split_total (c : Cents) :
    (coimaSplit c).1 + (coimaSplit c).2 = scaled c 100000 := by
  simp [coimaSplit, scaled]; omega

/-! ## DL 23/2011 — external-border control -/

/-- Market-surveillance authority's handling of a suspended product (DL 23/2011 art. 5). -/
structure SurvResponse where
  /-- working days until reply to AT, with its content -/
  reply : Option (Nat × Bool)        -- (day, requestsMaintenance)
  approvedOrRefused : Option Bool    -- direct approval (true) / refusal (false) in the reply
  extended : Bool                    -- written extension for technical complexity
  infoSuspensionDays : Nat           -- days the clock stood still waiting for operator info
  opinion : Option (Nat × Bool)      -- (working days after maintenance request, approve?)

/-- Source: DL 23/2011 [decreto] art. 5 n.º 4 (vigor 2026-06-27). With n.º 5: opinion within 30
working days, extendable to 45 in total; the clock stops while awaiting operator information, at
most 15 working days. -/
def opinionDeadline (extended : Bool) (infoSuspension : Nat) : Nat :=
  (if extended then 45 else 30) + min infoSuspension 15

/-- Outcome at the border. -/
inductive BorderOutcome | release | refuse
  deriving DecidableEq, Repr

/-- Source: DL 23/2011 [decreto] art. 5 n.º 3 (vigor 2026-06-27). With n.º 6–7: reply within four
working days; refusal notified → AT refuses; no maintenance request or no opinion in time → AT
releases (if the other requirements are met). -/
def borderOutcome (r : SurvResponse) (otherRequirementsMet : Bool) : BorderOutcome :=
  let tacit := if otherRequirementsMet then BorderOutcome.release else BorderOutcome.refuse
  match r.reply with
  | some (d, maint) =>
    if 4 < d then tacit
    else if maint then
      match r.opinion with
      | some (k, ok) =>
        if k ≤ opinionDeadline r.extended r.infoSuspensionDays then
          (if ok && otherRequirementsMet then .release else .refuse)
        else tacit
      | none => tacit
    else match r.approvedOrRefused with
      | some false => .refuse
      | _ => tacit
  | none => tacit

theorem dl23_max_total (e : Bool) (s : Nat) : 4 + opinionDeadline e s ≤ 64 := by
  unfold opinionDeadline; cases e <;> simp <;> omega

/-- Source: DL 23/2011 [decreto] art. 6 n.º 5 (vigor 2026-06-27). With n.º 1 and n.º 3 (grave
economic offence under the RJCE): where the conduct is also an offence under product-specific
legislation, the agent is punished for the one with the higher coima. -/
def applicableCoima (rjceGrave : Cents) (specific : Option Cents) : Cents :=
  match specific with
  | some s => max rjceGrave s
  | none => rjceGrave

/-! ## DL 195/2012 — IFAP -/

/-- Source: DL 195/2012 [corpo] art. 9 n.º 3 (vigor 1900-01-01). With n.º 1, 2, 4: base pay (and
representation expenses) of intermediate managers as a share of the vogal's: 1st degree 80 %,
2nd degree 70 %. Returns milli-percent. -/
def managerRate (degree : Nat) : Rate := if degree = 1 then 80000 else 70000

/-- Source: DL 195/2012 [corpo] art. 12 n.º 6 (vigor 1900-01-01). IFAP may decide not to pay an
aid of ≤ €10 per beneficiary and application. -/
def mayWithholdPayment (amount : Cents) : Bool := decide (amount ≤ 1000)

/-- Source: DL 195/2012 [corpo] art. 12 n.º 7 (vigor 1900-01-01). IFAP may decide not to recover
undue payments of ≤ €100 per beneficiary and application. -/
def mayWaiveRecovery (amount : Cents) : Bool := decide (amount ≤ 10000)

theorem ifap_asymmetry (a : Cents) (h1 : 1000 < a) (h2 : a ≤ 10000) :
    mayWithholdPayment a = false ∧ mayWaiveRecovery a = true := by
  unfold mayWithholdPayment mayWaiveRecovery
  exact ⟨decide_eq_false (by unfold Cents at *; omega), decide_eq_true (by unfold Cents at *; omega)⟩

end Law.Acts.Varios.P1798
