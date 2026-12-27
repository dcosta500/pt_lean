import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1871: DL 145/2019, DN 61-A/95, Lei 92/95, Lei 74/98, Lei 66/2015, Lei 90/2019, Lei 119/2019,
Portaria 199/2010

## Articles formalized
* DL 145/2019 art. 4 (trainee conservadores: 50 % of the first pay level), art. 5 (supplements paid 12 months a year,
  only while in effective service), art. 6 (Azores insularity subsidy: eligibility, duration, replacement of the
  Madeira subsidies; abono para falhas), art. 7 (travel and baggage at start/return; yearly holiday flights after one
  year in the Azores; request at least 15 days / two months before boarding).
* DN 61-A/95 art. 7 (continuous applications except regimes e) and g); bank remits within 10 working days;
  formalization date), art. 10 (completion by 30 June 2001; autonomous parts; completion = last payment), art. 11
  (10 working-day reply; silence = withdrawal unless not imputable; analysis period suspended, partial replies
  ignored), art. 12 (unfavourable opinion notified within 10 working days; allegations within 20 working days),
  art. 13 (decision notified within 10 working days), art. 15 n.º 2 (no disposal without authorisation until three
  years after completion).
* Lei 92/95 art. 3 (prior authorisation; touros de morte only under the 50-year uninterrupted tradition exception, on
  the day of the historic event, IGAC authorisation, request at least 15 days before), art. 12 (coima frames,
  negligence halved, attempt, coima should exceed the benefit), art. 15 (10/60/30 split), art. 16 n.º 2 (regional
  revenue).
* Lei 74/98 art. 5 (rectifications: admissible errors, 60-day deadline, nullity, retroactive effect), art. 6
  (republication duties and the State Budget exception).
* Lei 66/2015 art. 8 (entry into force 90 days after publication on 2015-07-06).
* Lei 90/2019 art. 8 (gender-impact evaluation two years after entry into force), art. 9 (two entry-into-force
  groups: next State Budget / 30 days after publication on 2019-09-04).
* Lei 119/2019 art. 24 (2-year gracious claim from the DMIS start; CIRS art. 74 extended to pensions of 2017-2018).
* Portaria 199/2010 art. 3 (vintage: 85 %; January/February harvest counts for the previous year), art. 4 (varieties:
  one 85 %, two or more 100 % in decreasing order and equal size, four or more in two fields with 85 % in one,
  annex II exclusions), art. 8 (control costs, +25 % for imputable traceability failures, due whatever the
  decision), art. 11 (control bodies: IVDP; certifiers accredited NP EN 45011 or, for one year, with proof of a
  complete application; other bodies designated by the minister).

## Modelling choices and readings
* Money in cents; percentages applied exactly with `Law.scaled` (units of 10⁻⁵ cent) where the statute does not round.
* Day periods: `Date.addDays` (trigger day + n). Working days skip Saturdays, Sundays and a `holiday` predicate given
  as input. Year periods keep the day number (`addYears`); the statutes do not say how
  end-of-month days roll. Dates are compared through `Date.key`.
* Entry-into-force dates not given in the batch (Lei 92/95, Portaria 199/2010, the next State Budget, the DMIS) are
  parameters.
* Judgment facts («tradições locais ... como expressão de cultura popular», «não imputável ao promotor», «sempre que
  possível», «modifiquem substancialmente o pensamento legislativo») are `Bool` inputs.
* DL 145/2019 art. 6 n.º 2 "tenham residência há mais de um ano" is counted from the day that
  residence began to the day the post is taken, from date to date (DL 47344/1966 [anexo] art. 279
  c)): from the day after the one on which the year ends.
* Lei 92/95 art. 3 n.º 4 lifts the ban only for «espectáculo com touros de morte»; the «sorte de varas» of n.º 3 is
  kept prohibited without exception.
* Lei 92/95 art. 12 n.º 3: the attempt uses the consummated frame; the special mitigation is not computed.
* Lei 74/98 art. 6 n.º 3 b) «mais de 20 % do articulado» is `5 · amended > total` articles.
* Portaria 199/2010: volumes are natural numbers in any common unit; «pelo menos 85 %» is `100 · v ≥ 85 · total`.
* A notice of some months before an act is counted back from the act (`Law.Prazos.mesesAntes`): the
  last day is the corresponding one, or the end of a shorter month.

## Findings
* DL 145/2019 art. 6 n.º 4 (depends on the reading): «O subsídio previsto no n.º 2 substitui os
  subsídios de compensação e de fixação a abonar ... aos trabalhadores que ocupam posto de trabalho
  nos serviços de registo da Região Autónoma da Madeira», but n.º 2 grants that subsidy only to
  staff «em exercício de funções na Região Autónoma dos Açores», and n.º 3 repeats «na referida
  região autónoma».
  - If n.º 2 stays limited to the Azores and n.º 4 removes the Madeira subsidies, a Madeira worker
    loses the compensation and fixation subsidies and cannot obtain the one that replaces them
    (`madeira_replacement_unreachable`). `insularitySubsidy` and `madeiraCompensationSubsidiesDue`
    encode this reading.
  - If n.º 4 extends the subsidy of n.º 2 to Madeira, the defect disappears. No definition encodes
    this reading.
  - If n.º 4 has no object, because nobody in Madeira gets the subsidy of n.º 2, nothing is
    replaced, the compensation and fixation subsidies stay due, and there is no gap either. No
    definition encodes this reading.
  - DLR 2/2025/M art. 57 has words for more than one reading.
    N.º 1: the conservadores who took office in Madeira «após a vigência do Decreto-Lei n.º
    247/2003, de 8 de outubro, e até 31 de dezembro de 2024» «têm direito a um incentivo mensal de
    insularidade idêntico» to the subsidy of art. 6. The Region grants it, which supposes that they
    do not get that subsidy by art. 6 itself: this does not support the extension. In the first
    reading it fills the gap only for them, except those that n.º 3 a) leaves out.
    N.º 2: while the amount of that subsidy is not fixed, they get «incentivos de compensação e de
    fixação» identical to the subsidies «abonados aos conservadores a que se refere o artigo 10.º do
    Decreto-Lei n.º 247/2003», which treats the old subsidies as still paid.
    N.º 3 c) excludes those «que já beneficiam diretamente dos subsídios nos termos do n.º 4 do
    artigo 6.º do Decreto-Lei n.º 145/2019, de 23 de setembro, ou nos termos do artigo 10.º do
    Decreto-Lei n.º 247/2003, de 8 de outubro»: the first part fits the extension, and the second
    treats the old subsidies as still paid.
  - DL 247/2003, whose art. 10 set the replaced subsidies, is not in the DB. N.ºs 2-4 are unchanged
    by DL 206/2026, which redrafted only n.º 5.

## Notes (not findings)
* DN 61-A/95 art. 7 n.º 1 cites «alíneas e) e g) do n.º 1 do artigo 2.º», but art. 2 is a single unnumbered list;
  the regimes e) and g) are unambiguous. Art. 15 n.º 1 d) cites «n.º 4 do artigo 8.º» for the banks, but art. 8 has
  three numbers; the banks are in art. 7 n.º 4. Both slips change nothing.
* DN 61-A/95 art. 10: the 30 June 2001 cut-off is long spent; formalized as written.
* DL 145/2019 art. 7 n.º 1: return trips are paid «quando ocuparem efetivamente posto de trabalho no Continente», so
  a return to Madeira is not covered although the outward trip from Madeira is (asymmetry, not decided here).
* Lei 74/98 art. 6 n.º 2 and n.º 5 both say «independentemente da sua natureza ou extensão»: an amendment to a lei
  quadro made in the State Budget law falls under both; n.º 5 is read as the special rule and wins
  (`oe_overrides_mandatory_republication` shows the overlap).
* Lei 90/2019 art. 8 counts two years from «a sua entrada em vigor», but art. 9 gives two entry dates; the readings
  differ whenever the State Budget does not enter into force on 2019-10-04 (`gender_review_readings_differ`).
* Lei 92/95 art. 16 n.º 2 makes coimas applied in the autonomous regions regional revenue, displacing the art. 15
  split there.

## Left out
DL 145/2019 art. 5 n.º 1 and art. 6 n.º 1 (pure references), amounts fixed by despacho/portaria; DN 61-A/95 art. 7
n.º 2-3 (documents), art. 11 n.º 1 (competence), art. 15 n.º 1 (list of duties); Lei 92/95 art. 3 n.º 5 (IGAC
competence after consulting the municipality), art. 16 n.º 1; Portaria 199/2010 art. 11 n.º 1 a) (IVDP competence).
-/

namespace Law.Acts.Varios.P1871

open Law
open Law.Prazos (mesesAntes)

/-! ## Date helpers -/

/-- Same day and month `k` years later (no normalisation of 29 February). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Walk forward day by day with `fuel` steps, counting `k` working days. -/
def workingDaysAux (holiday : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | _, t, 0 => t
  | fuel + 1, t, k + 1 =>
    let next := t.addDays 1
    if decide (next.weekday ≥ 5) || holiday next then workingDaysAux holiday fuel next (k + 1)
    else workingDaysAux holiday fuel next k

/-- `k` working days after `t`, skipping Saturdays, Sundays and `holiday` days. -/
def addWorkingDays (holiday : Date → Bool) (t : Date) (k : Nat) : Date :=
  workingDaysAux holiday (2 * k + 366) t k

/-! ## DL 145/2019 -/

/-- Source: DL 145/2019 [decreto] art. 4 (vigor 1900-01-01). Monthly pay of a candidate attending the initial training
course: 50 % of the first pay level of the career (exact, in units of 10⁻⁵ cent). -/
def candidatePay (firstLevel : Cents) : Int := scaled firstLevel 50000

theorem candidatePay_half (x : Cents) : candidatePay x * 2 = x * 100000 := by
  simp [candidatePay, scaled]; omega

/-- Source: DL 145/2019 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Supplements paid in a year: paid in 12 months a
year, and only for the months of effective service (or service treated as such by law); `effective` lists the 12
months of the year. -/
def supplementsInYear (monthly : Cents) (effective : List Bool) : Cents :=
  monthly * ((effective.take 12).filter id).length

/-- No 13th or 14th supplement payment: at most 12 monthly amounts a year. -/
theorem supplements_at_most_12 (m : Cents) (h : 0 ≤ m) (e : List Bool) :
    supplementsInYear m e ≤ m * 12 := by
  unfold supplementsInYear
  have h1 : ((e.take 12).filter id).length ≤ (e.take 12).length := List.length_filter_le _ _
  have h2 : (e.take 12).length ≤ 12 := by simp [List.length_take]; omega
  have : (((e.take 12).filter id).length : Int) ≤ 12 := by omega
  exact Int.mul_le_mul_of_nonneg_left this h

inductive Region | continente | acores | madeira
  deriving DecidableEq, Repr

/-- Source: DL 145/2019 [decreto] art. 6 n.º 2, 3 (vigor 2026-10-28). Insularity subsidy: due to a
conservador or oficial serving in the Azores who, when taking the post, had lived for more than one
year outside the region or on another island; kept while the post remains in the Azores registry
services. Read as limited to the Azores (see the finding). -/
def insularitySubsidy (serviceRegion : Region) (residentOutsideSince : Option Date)
    (postTaken : Date) : Bool :=
  serviceRegion == .acores &&
    residentOutsideSince.any fun d => decide (Law.Prazos.addMonths d 12 < postTaken)

/-- On another island since 10 January 2025: due for a post taken on 11 January 2026. -/
example : [10, 11].map (fun d =>
    insularitySubsidy .acores (some ⟨2025, 1, 10⟩) ⟨2026, 1, d⟩) = [false, true] := by decide

/-- Source: DL 145/2019 [decreto] art. 6 n.º 4 (vigor 2026-10-28). The compensation and fixation subsidies of DL
247/2003 art. 10 for Madeira registry staff are replaced by the subsidy of n.º 2: they are no longer due. -/
def madeiraCompensationSubsidiesDue (_serviceRegion : Region) : Bool := false

/-- Finding (depends on the reading): if n.º 2 stays limited to the Azores, in Madeira the old
subsidies are gone and the replacing subsidy is never due. If n.º 4 extends it to Madeira, there is
no such gap. -/
theorem madeira_replacement_unreachable (since : Option Date) (postTaken : Date) :
    madeiraCompensationSubsidiesDue .madeira = false ∧
    insularitySubsidy .madeira since postTaken = false := by
  simp [madeiraCompensationSubsidiesDue, insularitySubsidy]

inductive Career | conservador | oficial
  deriving DecidableEq, Repr

/-- Source: DL 145/2019 [decreto] art. 6 n.º 5 (vigor 2026-10-28). Abono para falhas: an oficial de registos who
handles or keeps values or cash and is responsible for them (amount set by the portaria of DL 4/89). -/
def abonoFalhas (c : Career) (handlesValues responsible : Bool) : Bool :=
  c == .oficial && handlesValues && responsible

/-- Source: DL 145/2019 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Travel and baggage between the mainland or
Madeira and the Azores for the worker and household: at the start of service in the Azores, and on return when
effectively taking a post on the mainland. -/
def startTravelPaid (origin : Region) (startingInAzores : Bool) : Bool :=
  startingInAzores && (origin == .continente || origin == .madeira)

/-- Source: DL 145/2019 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Return trip is paid when the new post is on the
mainland. -/
def returnTravelPaid (newPost : Region) : Bool := newPost == .continente

/-- Source: DL 145/2019 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Holiday flights to the mainland, once a year,
after one year of service in the Azores and while it lasts. -/
def holidayFlightsDue (monthsInAzores flightsThisYear : Nat) (stillInAzores : Bool) : Bool :=
  stillInAzores && decide (12 ≤ monthsInAzores) && flightsThisYear == 0

/-- Source: DL 145/2019 [decreto] art. 7 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Request deadline: at least 15 days before boarding for n.º 1
trips, at least two months before boarding for n.º 2 holiday flights. -/
def travelRequestOnTime (holidayFlight : Bool) (request boarding : Date) : Bool :=
  if holidayFlight then decide (request ≤ mesesAntes boarding 2)
  else decide (request.toDays + 15 ≤ boarding.toDays)

/-- Boarding on 28 February 2026: the last day for the request is 28 December. -/
example :
    travelRequestOnTime true ⟨2025, 12, 28⟩ ⟨2026, 2, 28⟩ = true ∧
    travelRequestOnTime true ⟨2025, 12, 29⟩ ⟨2026, 2, 28⟩ = false := by decide

example : travelRequestOnTime true ⟨2026, 11, 15⟩ ⟨2027, 1, 15⟩ = true := by decide
example : travelRequestOnTime true ⟨2026, 11, 16⟩ ⟨2027, 1, 15⟩ = false := by decide

/-! ## DN 61-A/95 (SIMIT) -/

inductive Regime | diagnosticos | modernizacao | factores | certificacao | demonstracao | moda | animacao
  deriving DecidableEq, Repr

/-- Source: DN 61-A/1995 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Applications are continuous except for the
regimes of art. 2 e) (demonstration actions) and g) (animation teams). -/
def continuousApplication (r : Regime) : Bool := !(r == .demonstracao || r == .animacao)

/-- Source: DN 61-A/1995 [decreto] art. 7 n.º 5 a) (vigor 1900-01-01). The bank forwards the investment dossier to the
managing body within at most 10 working days of receiving it. -/
def bankForwardDeadline (holiday : Date → Bool) (receivedByBank : Date) : Date :=
  addWorkingDays holiday receivedByBank 10

/-- Source: DN 61-A/1995 [decreto] art. 7 n.º 2, 4, 6 (vigor 1900-01-01). Formalization date: for modernization
projects filed through a protocol bank, the date the managing body receives the bank's decision; otherwise the date
the form and project are filed with the managing body. -/
def formalizationDate (viaProtocolBank : Bool) (filedWithBody bankDecisionReceived : Date) : Date :=
  if viaProtocolBank then bankDecisionReceived else filedWithBody

/-- Source: DN 61-A/1995 [decreto] art. 10 (vigor 1999-11-28). Cut-off for completion of supported projects. -/
def completionCutoff : Date := ⟨2001, 6, 30⟩

/-- Source: DN 61-A/1995 [decreto] art. 10 n.º 1-3 (vigor 1999-11-28). A project may be supported if it is completed
(date of the beneficiaries' last payment) by 30 June 2001, or, if later, it has autonomous parts completed by then;
`specificRule` stands for a different date set by specific regulation. -/
def projectSupportable (lastPayment : Date) (autonomousPartsByCutoff : Bool) (specificRule : Option Date) : Bool :=
  let cutoff := specificRule.getD completionCutoff
  decide (lastPayment.key ≤ cutoff.key) || autonomousPartsByCutoff

/-- Source: DN 61-A/1995 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Clarifications are due within 10 working days of
the request. -/
def clarificationDeadline (holiday : Date → Bool) (requested : Date) : Date :=
  addWorkingDays holiday requested 10

/-- Source: DN 61-A/1995 [decreto] art. 11 n.º 2, 3 (vigor 1900-01-01). The application is deemed withdrawn when no
complete reply arrives by the deadline, unless the failure is not imputable to the promoter (partial or incomplete
replies do not count). -/
def deemedWithdrawn (holiday : Date → Bool) (requested : Date) (completeReply : Option Date)
    (notImputable : Bool) (today : Date) : Bool :=
  let dl := clarificationDeadline holiday requested
  let late := match completeReply with
    | some r => decide (dl.key < r.key)
    | none => decide (dl.key < today.key)
  late && !notImputable

/-- Source: DN 61-A/1995 [decreto] art. 11 n.º 1, 3 (vigor 1900-01-01). Analysis deadline: the period of the specific
regulation (`analysisDays`) runs from `start`, suspended from the request until the complete reply or, failing it,
the end of the reply period. -/
def analysisDeadline (holiday : Date → Bool) (start : Date) (analysisDays : Nat) (requested : Option Date)
    (completeReply : Option Date) : Date :=
  match requested with
  | none => start.addDays analysisDays
  | some q =>
    let dl := clarificationDeadline holiday q
    let resume := match completeReply with
      | some r => if r.key ≤ dl.key then r else dl
      | none => dl
    start.addDays (analysisDays + (resume.toDays - q.toDays))

/-- Source: DN 61-A/1995 [decreto] art. 12 n.º 1 (vigor 1900-01-01). An unfavourable opinion is notified by registered
letter with acknowledgement of receipt within 10 working days. -/
def unfavourableNoticeDeadline (holiday : Date → Bool) (opinion : Date) : Date :=
  addWorkingDays holiday opinion 10

/-- Source: DN 61-A/1995 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Contrary allegations within 20 working days of
the notification. -/
def allegationsDeadline (holiday : Date → Bool) (notified : Date) : Date :=
  addWorkingDays holiday notified 20

/-- Source: DN 61-A/1995 [decreto] art. 13 (vigor 1900-01-01). The decision is communicated to the promoter within 10
working days of its issue. -/
def decisionNoticeDeadline (holiday : Date → Bool) (issued : Date) : Date :=
  addWorkingDays holiday issued 10

-- Opinion on Friday 4 December 2026, 8 December as holiday: notice due Monday 21 December 2026.
example : unfavourableNoticeDeadline (fun d => d == ⟨2026, 12, 8⟩) ⟨2026, 12, 4⟩ = ⟨2026, 12, 21⟩ := by
  decide +kernel

/-- Source: DN 61-A/1995 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Ceding, leasing, selling or encumbering the
management or the assets of the project is allowed only with prior ministerial authorisation until three years after
completion. -/
def disposalAllowed (completion act : Date) (authorised : Bool) : Bool :=
  authorised || decide ((addYears completion 3).key < act.key)

/-! ## Lei 92/95 -/

/-- Source: Lei 92/1995 [corpo] art. 3 n.º 4, 6 (vigor 2002-08-05). The exceptional request is filed with IGAC at
least 15 days before the event. -/
def bullRequestOnTime (request event : Date) : Bool := decide (request.toDays + 15 ≤ event.toDays)

/-- Source: Lei 92/1995 [corpo] art. 3 n.º 3-6 (vigor 2002-08-05). A show with touros de morte is lawful only with
IGAC's exceptional authorisation (timely request), for a local tradition kept uninterrupted for at least the 50 years
before the law's entry into force, as popular culture, on the day of the historic event. -/
def touroDeMorteLawful (uninterruptedYearsBeforeEntry : Nat) (popularCulture onHistoricDay igacAuthorised : Bool)
    (request event : Date) : Bool :=
  decide (50 ≤ uninterruptedYearsBeforeEntry) && popularCulture && onHistoricDay && igacAuthorised &&
    bullRequestOnTime request event

/-- Source: Lei 92/1995 [corpo] art. 3 n.º 1-3 (vigor 2002-08-05). Use of animals in a commercial show, or a
bullfight, requires prior authorisation; the sorte de varas is prohibited (n.º 4 lifts only touros de morte). -/
def animalShowLawful (priorAuthorisation sorteDeVaras : Bool) : Bool := priorAuthorisation && !sorteDeVaras

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: Lei 92/1995 [corpo] art. 12 n.º 1-3 (vigor 2022-03-01). Coima frame in cents (min, max): 200-3 740 € for
natural persons, 500-44 800 € for legal persons; negligence halves both limits; attempt uses the consummated frame
(specially mitigated, not computed). -/
def coimaFrame (p : Person) (negligent : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match p with
    | .singular => (20000, 374000)
    | .coletiva => (50000, 4480000)
  if negligent then (lo / 2, hi / 2) else (lo, hi)

/-- Source: Lei 92/1995 [corpo] art. 12 n.º 1, 4 (vigor 2022-03-01). A coima is admissible if within the frame and,
where possible (the maximum allows it), above the economic benefit of the offence. -/
def coimaOk (p : Person) (negligent : Bool) (benefit coima : Cents) : Bool :=
  let f := coimaFrame p negligent
  decide (f.1 ≤ coima ∧ coima ≤ f.2) && (decide (f.2 ≤ benefit) || decide (benefit < coima))

theorem negligent_halves_exactly (p : Person) :
    (coimaFrame p true).1 * 2 = (coimaFrame p false).1 ∧ (coimaFrame p true).2 * 2 = (coimaFrame p false).2 := by
  cases p <;> decide

/-- The cap prevails over n.º 4: with a benefit at or above the maximum, no admissible coima exceeds it. -/
theorem cap_beats_benefit (p : Person) (n : Bool) (b c : Cents) (hb : (coimaFrame p n).2 ≤ b)
    (h : coimaOk p n b c = true) : c ≤ b := by
  unfold coimaOk at h
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  unfold Cents at *
  omega

/-- Source: Lei 92/1995 [corpo] art. 15, 16 n.º 2 (vigor 2022-03-01). Distribution of the coima (milli-percent
shares): autuante 10 %, instructing entity 60 %, State 30 %; in the autonomous regions the whole product is regional
revenue. Returns (autuante, instructing, State, region). -/
def coimaShares (inAutonomousRegion : Bool) : Rate × Rate × Rate × Rate :=
  if inAutonomousRegion then (0, 0, 0, 100000) else (10000, 60000, 30000, 0)

theorem coimaShares_total (r : Bool) :
    let s := coimaShares r; s.1 + s.2.1 + s.2.2.1 + s.2.2.2 = 100000 := by
  cases r <;> decide

/-! ## Lei 74/98 -/

inductive ErrorKind | grammatical | spelling | calculation | analogous | textDivergence | substantive
  deriving DecidableEq, Repr

/-- Source: Lei 74/1998 [corpo] art. 5 n.º 1-3 (vigor 2006-07-01). A rectification is valid only for grammatical,
spelling, calculation or analogous slips, or divergences from the original text, made by the approving body and
published in the 1st series within 60 days of the rectified text; outside the deadline it is null. -/
def rectificationValid (k : ErrorKind) (byApprovingBody : Bool) (published rectification : Date) : Bool :=
  k != .substantive && byApprovingBody && decide (rectification.toDays ≤ published.toDays + 60)

/-- Source: Lei 74/1998 [corpo] art. 5 n.º 4 (vigor 2006-07-01). A valid rectification takes effect from the entry
into force of the rectified text. -/
def rectificationEffect (rectifiedEntry : Date) (valid : Bool) : Option Date :=
  if valid then some rectifiedEntry else none

inductive ActKind | constituicao | estatutoRA | leiOrganica | leiBases | leiQuadro | leiPublicacao
  | otherLawForm | codeLawForm | otherForm
  deriving DecidableEq, Repr

/-- Source: Lei 74/1998 [corpo] art. 6 n.º 2-5 (vigor 2008-01-01). Full republication is due (n.º 2) for any
amendment to the Constitution, autonomy statutes, organic, basic, framework and publication laws; (n.º 3) for acts in
law form with more than three amendments (not codes) or amendments over 20 % of the articles; (n.º 4) on substantial
change or legislator's choice; never (n.º 5) for amendments made in the State Budget law. -/
def republicationDue (k : ActKind) (inBudgetLaw : Bool) (amendments amendedArticles totalArticles : Nat)
    (substantialChange legislatorChooses : Bool) : Bool :=
  if inBudgetLaw then false
  else
    let n2 := match k with
      | .constituicao | .estatutoRA | .leiOrganica | .leiBases | .leiQuadro | .leiPublicacao => true
      | _ => false
    let lawForm := k != .otherForm
    let n3a := lawForm && k != .codeLawForm && decide (3 < amendments)
    let n3b := lawForm && decide (totalArticles < 5 * amendedArticles)
    n2 || n3a || n3b || substantialChange || legislatorChooses

/-- Overlap of n.º 2 and n.º 5: a framework law amended by the budget law is not republished. -/
theorem oe_overrides_mandatory_republication (a m t : Nat) (s l : Bool) :
    republicationDue .leiQuadro true a m t s l = false ∧ republicationDue .leiQuadro false a m t s l = true := by
  simp [republicationDue]

/-- Codes escape the "more than three amendments" trigger but not the 20 % one. -/
theorem code_many_amendments_only_by_share :
    republicationDue .codeLawForm false 10 1 100 false false = false ∧
    republicationDue .codeLawForm false 10 21 100 false false = true := by decide

/-! ## Lei 66/2015, Lei 90/2019, Lei 119/2019 -/

/-- Source: Lei 66/2015 [corpo] art. 8 (vigor 1900-01-01). Entry into force 90 days after publication (DR of
2015-07-06). -/
def lei66EntryIntoForce : Date := Date.addDays ⟨2015, 7, 6⟩ 90

example : lei66EntryIntoForce = ⟨2015, 10, 4⟩ := by decide

/-- Source: Lei 90/2019 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The provisions of n.º 2 enter into force 30 days
after publication (DR of 2019-09-04). -/
def lei90EarlyEntry : Date := Date.addDays ⟨2019, 9, 4⟩ 30

example : lei90EarlyEntry = ⟨2019, 10, 4⟩ := by decide

/-- Source: Lei 90/2019 [corpo] art. 9 n.º 1-2 (vigor 1900-01-01). Entry into force of a provision: with the first
State Budget after publication (`budgetEntry`) for the group of n.º 1, 30 days after publication for n.º 2. -/
def lei90Entry (budgetGroup : Bool) (budgetEntry : Date) : Date :=
  if budgetGroup then budgetEntry else lei90EarlyEntry

/-- Source: Lei 90/2019 [corpo] art. 8 (vigor 1900-01-01). Gender-impact evaluation two years after entry into force. -/
def genderReviewDate (entry : Date) : Date := addYears entry 2

theorem addYears_injective (a b : Date) (k : Nat) (h : addYears a k = addYears b k) : a = b := by
  cases a; cases b; simp only [addYears, Date.mk.injEq] at h ⊢; omega

theorem gender_review_readings_differ (b : Date) (h : b ≠ lei90EarlyEntry) :
    genderReviewDate (lei90Entry true b) ≠ genderReviewDate (lei90Entry false b) := by
  intro heq
  exact h (addYears_injective _ _ 2 (by simpa [genderReviewDate, lei90Entry] using heq))

/-- Source: Lei 119/2019 [corpo] art. 24 n.º 1 (vigor 2020-09-23). When stamp-duty compensation (CIS art. 51) is not
possible for periods before the monthly stamp-duty return (art. 52-A), the taxpayer must claim within 2 years of its
start date; returns the claim deadline, if the regime applies. -/
def stampDutyClaimDeadline (compensationImpossible : Bool) (dmisStart : Date) : Option Date :=
  if compensationImpossible then some (addYears dmisStart 2) else none

/-- Source: Lei 119/2019 [corpo] art. 24 n.º 2 (vigor 2020-09-23). CIRS art. 74 also applies to pension income paid or
made available in 2017 and 2018. -/
def cirs74ExtendedToPensions (pension : Bool) (paidYear : Nat) : Bool :=
  pension && (paidYear == 2017 || paidYear == 2018)

/-! ## Portaria 199/2010 -/

/-- Source: Portaria 199/2010 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Harvest year: grapes picked in January or
February count for the previous calendar year. -/
def harvestYear (picked : Date) : Nat := if picked.m ≤ 2 then picked.y - 1 else picked.y

/-- Source: Portaria 199/2010 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The vintage may be labelled when at least
85 % of the volume comes from grapes of that harvest year. -/
def vintageLabelAllowed (volumeOfYear total : Nat) : Bool := decide (85 * total ≤ 100 * volumeOfYear)

/-- Nonincreasing list. -/
def nonincreasing : List Nat → Bool
  | a :: b :: t => decide (b ≤ a) && nonincreasing (b :: t)
  | _ => true

/-- Source: Portaria 199/2010 [decreto] art. 4 n.º 2-5 (vigor 1900-01-01). Variety labelling. `field1` and `field2`
are the volumes of the varieties named in each visual field (in label order; `field2 = []` for a single field),
`total` the product volume, `allListed` that every name is in the national list and not in annex II. One variety:
at least 85 %; two or more: 100 %, decreasing order, equal type size; four or more may be split over two fields if
one of them holds at least 85 %. -/
def varietyLabelOk (field1 field2 : List Nat) (total : Nat) (equalSize allListed : Bool) : Bool :=
  let all := field1 ++ field2
  allListed &&
  match all with
  | [] => true
  | [v] => decide (85 * total ≤ 100 * v)
  | _ =>
    decide (all.sum = total) && equalSize &&
    (if field2.isEmpty then nonincreasing field1
     else decide (4 ≤ all.length) && nonincreasing field1 && nonincreasing field2 &&
       (decide (85 * total ≤ 100 * field1.sum) || decide (85 * total ≤ 100 * field2.sum)))

/-- Cliff: 90 % of variety A may be labelled as "A", but naming A and a second variety B present at 5 % is not
allowed while 5 % stays unnamed. -/
theorem naming_second_variety_cliff :
    varietyLabelOk [90] [] 100 true true = true ∧ varietyLabelOk [90, 5] [] 100 true true = false := by decide

/-- Source: Portaria 199/2010 [decreto] art. 8 n.º 1-3 (vigor 1900-01-01). Control cost borne by the applicant, in
hundredths of a cent: the base cost, increased by 25 % when traceability fails for reasons imputable to the operator;
due whatever the decision. -/
def controlCost (base : Cents) (imputableFailure : Bool) (_decisionFavourable : Bool) : Int :=
  if imputableFailure then base * 125 else base * 100

/-- Source: Portaria 199/2010 [decreto] art. 11 n.º 1 b), 2 (vigor 1900-01-01). A certifier designated under DL
212/2004 art. 10 n.º 1 is a control body if accredited (NP EN 45011, IPAC), or, within one year of the portaria's
entry into force, holding IPAC proof of a complete application; other bodies meeting the same requirement may be
designated by ministerial despacho. -/
def controlBodyEligible (designatedDL212 ministerialDesignation accredited applicationProof : Bool)
    (portariaEntry today : Date) : Bool :=
  (designatedDL212 || ministerialDesignation) &&
    (accredited || (applicationProof && decide (today.key < (addYears portariaEntry 1).key)))

end Law.Acts.Varios.P1871
