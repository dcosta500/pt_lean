import Law.Common
import Law.Prazos.Auxiliares
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Varios batch 1793: DL 107/2017 (cross-border account opening, ADR), DL 87-A/2025 (State real estate),
# Lei 100/2003 (Código de Justiça Militar: prison, suspension, attenuation, war-time procedure),
# DL 76/2024 (alojamento local transitional), DL 306/2007 (water risk assessment), Portaria 268/2025
# (ESF regulation amendment), DL 406/1974 (right of assembly), Lei 4/2015 (entry into force),
# DL 36/2014 (international students), DLR 46/2008/A (Faial park plan), DL 232/2007 (SEA scope)

## Articles formalized
* DL 107/2017 [decreto] art. 23 (cross-border opening: free list with 13-month history, balance
  transfer only with full identification and no pending obligations, free closure; closure on the
  date specified, at least 6 business days after receipt of the authorisation, unless otherwise
  agreed; blocked by pending obligations, with immediate information), art. 30 (ADR for disputes up
  to the 1.ª instância alçada, at least two entities, 15 days to inform the Banco de Portugal).
* DL 87-A/2025 [corpo] art. 33 (prime-ministerial despacho for disposal/encumbrance/lease/cedência of State real
  estate; exclusions for leases and cedências below 7 500 € per year and up to six years; public domain outside).
* Lei 100/2003 [anexo] art. 15 (military prison), art. 21 (suspension of military functions, prison time not
  counted), art. 23 (special attenuation, or dispensa if the abstract penalty is below 5 years), art. 126 (no
  provisional suspension for strictly military crimes), art. 137 (war time: no instrução in extraordinary tribunals,
  halved periods, 48 h, 7 days, three-officer council).
* DL 76/2024 [decreto] art. 4 (municipal assemblies with more than 1000 AL establishments decide within 12 months).
* DL 306/2007 [decreto] art. 14-A (risk assessment every 5 years at most, 45-day health opinion, 15-day ERSAR
  fallback, entity's proposal applies otherwise, submission by 30 April, annual renewal of reductions).
* Portaria 268/2025 [anexo] art. 1 (amended arts. 25 n.ºs 1 h), 6–8, 26 n.º 1 a) iv), 28 n.º 2, 105 n.º 4, 273 n.º 2).
* DL 406/1974 [corpo] arts. 2, 3, 4, 11, 14 (2 business days' notice signed by 3 promoters, 24-hour objection
  window, parade hours, 0:30 limit, 15-day appeal by promoters only).
* Lei 4/2015 [decreto] art. 4 (30 days after publication on 2015-01-15).
* DL 36/2014 [corpo] art. 3 (who is an international student; persistence of the status; nationality exception),
  art. 7 n.ºs 3–4 (exceptional excess of limits, despacho by 1 October), art. 14 n.º 3 (regulation published at least
  three months before applications open).
* DLR 46/2008/A [decreto] art. 33 (management plan within one year of entry into force).
* DL 232/2007 [decreto] art. 3 (plans subject to environmental assessment, 20 days for observations, late opinions
  disregarded).

## Modelling choices and readings
* Business days of DL 107/2017 art. 23 are indices in a business-day calendar supplied by the
  caller (as in `Varios.P1792`); calendar periods use `Date.addDays` (trigger day not counted);
  month/year periods use `addMonths` (same day number, clamped to the month's length).
* A period or a fixed date for an act passes from a Sunday or a holiday to the next day that is
  neither, and a Saturday stays (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296): DL 76/2024
  art. 4, DLR 46/2008/A art. 33, DL 107/2017 art. 30 n.º 4, DL 306/2007 art. 14-A n.º 9 and DL
  36/2014 art. 7 n.º 4. Entry into force, validities, advance notices and elapsed time do not move.
  For the submission to the ERSAR the other reading is DL 4/2015 [anexo] art. 87 f), by which an end
  on a day the service is closed, a Saturday too, passes.
* DL 406/74 art. 14 n.º 1: the end of the period to sue passes from a Sunday, a holiday or the
  judicial holidays (Código Civil, arts. 279 e) and 296). The «quinze dias» are counted as fifteen
  days; read as two weeks (Código Civil, art. 279 d)), they end one day earlier. The other reading:
  the application may be filed during the judicial holidays, so they are not equated to Sundays.
* DL 232/2007 art. 3 n.º 3: the 20 days are working days. The act has no rule of its own for
  counting, and the Código do Procedimento Administrativo applies: DL 4/2015 [anexo] art. 87 c), and
  before it art. 72 of the code of 1991.
* DL 107/2017 art. 30 n.º 4: «no prazo de 15 dias» is fifteen calendar days. Read as two weeks
  (Código Civil, art. 279 d)) they end one day earlier. Another reading: working days of the
  procedure (DL 4/2015 [anexo] art. 87 c)).
* DL 107/2017 art. 23 n.º 2: the balance too is transferred only without pending obligations, as
  the PSP «dá cumprimento ao disposto no número anterior» when there are none. The other reading:
  n.º 3 speaks only of the closure, so the balance is transferred anyway.
* DL 107/2017 art. 23 n.º 2: the specified date must be at least the 6th business day after receipt of the
  authorisation; a missing or too-early date falls back to that 6th day, by the art. 17 n.º 4 rule that art. 23
  n.º 1 c) cites. Pending obligations block the closure (n.º 3).
* Lei 100/2003 art. 21 n.º 1: «não tenha sido aplicada pena acessória ou que não tenha sido
  disciplinarmente separado» is read as neither of the two. To the letter one of them is enough, but
  someone already separated has no military functions left to suspend.
* Lei 100/2003 art. 137 n.º 7: the 48 hours to request the appeal stay in hours; the seven days for
  the grounds are counted in days from the reading. They run through the
  judicial holidays: art. 119 n.º 1 says so of the cases for strictly military crimes, the only
  ones these tribunals try (art. 128). For the rest art. 107 sends to the Código de Processo Penal
  and, by DL 78/1987 [corpo] art. 104 n.º 1, to the processo civil: an end on a Saturday, Sunday or
  holiday passes to the next working day (`cpcEnd`).
* DL 87-A/2025 art. 33 n.º 2: «inferior a 7500 €» strict, «não exceda seis anos» is `≤ 72` months.
* Lei 100/2003 art. 137 n.º 2 is read with art. 136: in war time all procedural periods are halved, except the
  periods the article itself fixes for extraordinary tribunals (48 h, 7 days), which are not halved again.
  Periods are in hours, so halving a whole number of days is exact.
* Lei 100/2003 art. 23: «inferior a 5 anos» compares the abstract maximum, strict, in months.
* DL 406/1974 art. 2 n.º 1: «a antecedência mínima de dois dias úteis» is two whole working days
  between the day of the notice and the day of the event. The other reading counts the event's own
  working day, and gives a Sunday or holiday event that of a neighbouring one: by it a Thursday
  notice for a Sunday event can be in time.
* DL 406/1974 art. 4: «depois das 12 horas» / «depois das 19 horas e 30 minutos» read strictly
  (start after, not at, that minute). Art. 11: the end of the meeting is in minutes from midnight of
  the day it began; the limit is 0:30 of the following night (minute 1470).
* DL 306/2007 art. 14-A n.ºs 5, 6: the 45 and 15 days are working days (DL 4/2015 [anexo] art. 87
  c), f); the act has no counting rule of its own; other reading: calendar days). The ERSAR's 15 run
  from the end of the health authority's 45. A health opinion after the 45 does not count. An ERSAR
  opinion given before the 45 end counts from their end, so that acting early harms no one (other
  reading: it is outside the 15 days). The entity's proposal applies once both periods have passed.
  An opinion dated before the request, or after the day asked about, does not exist.
* DL 306/2007 art. 14-A n.º 9: for the PCQA of year N the last day is 30 April of N − 1, the year
  before the one the plan is for.
* DL 36/2014 art. 3 n.º 2 c), n.º 4: residence is counted in days, uninterrupted, before 1 January
  of the year of entry, so that the two titles can be added; «há mais de dois anos» is more days
  than the two calendar years before that date have (730 or 731), which for a single title is a
  start before 1 January of the year N − 2. Days under a study permit count only while attending
  secondary school. Academic years are indexed by the year in which they start.
* Portaria 268/2025: rates in milli-percent of the IAS (parameter); the art. 26 cap (direção superior de 1.º grau
  base pay) is a parameter.
* Entry-into-force dates read from the DB in this session: DL 76/2024 art. 7 («no primeiro dia do mês seguinte ao
  da sua publicação», published 2024-10-23) and DLR 46/2008/A art. 37 («no dia seguinte ao da sua publicação»,
  published 2008-11-07).
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Notes (not findings)
* DL 107/2017 art. 23 n.º 1 c) borrows the art. 17 n.º 4 fallback date, which counts from the receiving PSP's
  receipt of the art. 19 documents; in a cross-border opening there are none, so it is read by analogy from the
  authorisation (n.º 2). Art. 30 n.º 2 cites Lei 144/2015 «de 8 de setembro», n.º 4 «de 8 de outubro» (date slip).
* DL 87-A/2025: a lease of 7 500 € exactly, or one longer than six years at any rent, needs the despacho
  (`rent_7500_needs_despacho`, `long_cheap_lease_needs_despacho`).
* Lei 100/2003 art. 137: a peace-time period of `d` days becomes `d/2` in war time (`halving_exact_on_days`); the
  extraordinary tribunals' own 48 h and 7-day periods stay as written
  (`tme_request_period_not_halved`, `tmeGroundsDeadline`).
* DL 406/1974: a weekday parade can last less than 5 hours (`weekday_parade_under_5h`).
* DL 76/2024 art. 4 deadline 2025-11-03, DLR 46/2008/A art. 33 deadline 2009-11-09, Lei 4/2015 in
  force 2015-02-14: all past at the snapshot.
* DL 36/2014 art. 3 n.º 9 lists only a)–d): those under e) enter through the special regimes anyway.

## Left out
DL 107/2017 art. 23 n.º 4 (information duty), art. 30 n.ºs 1, 3, 5 (qualitative duties); DL 87-A/2025 art. 33
n.º 4 (non-revocation); DL 306/2007 art. 14-A n.ºs 2–4, 7–8, 10–11, 13–14 (methodology, criteria in annex II part D);
Portaria 268/2025 amended texts without a decidable rule; DL 36/2014 art. 7 n.ºs 1–2, 5–11 and art. 14 n.ºs 1–2
(competences); DL 232/2007 art. 3 n.ºs 2, 5–9. Lei 100/2003 arts. 10 and 17 are triaged.
-/

namespace Law.Acts.Varios.P1793

open Law
open Law.Prazos (addMonths ateFimEmJuizo calendario cpaEnd cpcEnd mesesAntes passaFim
  uteisEntre)

/-! ## DL 107/2017 — cross-border account opening, ADR -/

/-- Source: DL 107/2017 [decreto] art. 23 n.º 1 a) (vigor 2021-07-01). Months of history of executed recurring transfers and creditor direct debits in the free list. -/
def crossBorderHistoryMonths : Nat := 13

/-- Source: DL 107/2017 [decreto] art. 23 n.ºs 1 b), 2 (vigor 2021-07-01). The positive balance is
transferred only without pending obligations and if the request identifies the new PSP and the
consumer's account there. -/
def transfersBalance (pendingObligations identifiesNewPSP identifiesNewAccount : Bool)
    (balance : Cents) : Bool :=
  !pendingObligations && identifiesNewPSP && identifiesNewAccount && decide (balance > 0)

example : transfersBalance true true true 100 = false ∧
    transfersBalance false true true 100 = true := by decide

/-- Source: DL 107/2017 [decreto] art. 23 n.ºs 1 c), 2 (vigor 2021-07-01). Business day of execution: the date specified, at least 6 business days after receipt of the authorisation, unless the parties agreed otherwise; else (art. 17 n.º 4 rule) the 6th business day. -/
def crossBorderExecutionDay (authReceivedBD : Nat) (specified : Option Nat) (agreedOtherwise : Bool) : Nat :=
  match specified with
  | none => authReceivedBD + 6
  | some d => if agreedOtherwise || authReceivedBD + 6 ≤ d then d else authReceivedBD + 6

/-- Outcome of the closure step. -/
inductive ClosureOutcome | closedFree (bd : Nat) | informImmediately
  deriving DecidableEq, Repr

/-- Source: DL 107/2017 [decreto] art. 23 n.ºs 1 c), 2, 3 (vigor 2021-07-01). Closure free of charge on the execution day if there are no pending obligations; otherwise the PSP informs the consumer immediately. -/
def crossBorderClosure (pendingObligations : Bool) (authReceivedBD : Nat) (specified : Option Nat)
    (agreedOtherwise : Bool) : ClosureOutcome :=
  if pendingObligations then .informImmediately
  else .closedFree (crossBorderExecutionDay authReceivedBD specified agreedOtherwise)

theorem execution_at_least_six_unless_agreed (r : Nat) (s : Option Nat) :
    r + 6 ≤ crossBorderExecutionDay r s false := by
  cases s <;> simp [crossBorderExecutionDay] <;> split <;> omega

theorem pending_blocks_closure (r : Nat) (s : Option Nat) (a : Bool) :
    crossBorderClosure true r s a = .informImmediately := rfl

/-- Source: DL 107/2017 [decreto] art. 30 n.ºs 1, 2 (vigor 1900-01-01). ADR must be offered for disputes up to the 1.ª instância alçada (parameter) and the PSP joins at least two ADR entities. -/
def adrCompliant (entitiesJoined : Nat) : Bool := 2 ≤ entitiesJoined

/-- Source: DL 107/2017 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Dispute value within the ADR scope. -/
def adrCovers (alcada1Inst value : Cents) : Bool := decide (value ≤ alcada1Inst)

/-- Source: DL 107/2017 [decreto] art. 30 n.º 4 (vigor 1900-01-01). Last day to tell the Banco de
Portugal which entities were joined. -/
def adrNotifyDeadline (joined : Date) : Date := passaFim (joined.addDays 15)

/-- Joined on 2 January 2027: the fifteenth day is Sunday the 17th. -/
example : adrNotifyDeadline ⟨2027, 1, 2⟩ = ⟨2027, 1, 18⟩ := by decide +kernel

/-! ## DL 87-A/2025 — State real estate -/

inductive RealEstateAct | alienacao | permuta | oneracao | arrendamento | cedencia
  deriving DecidableEq, Repr

/-- Source: DL 87-A/2025 [corpo] art. 33 n.ºs 1–3 (vigor 2026-07-11). Whether the act needs a despacho of the Prime Minister (delegable): not for public-domain property; leases (annual rent) and cedências (annual compensation) below 7 500 € lasting at most six years are excluded. -/
def needsPMDespacho (publicDomain : Bool) (a : RealEstateAct) (annualAmount : Cents) (months : Nat) : Bool :=
  if publicDomain then false
  else match a with
    | .arrendamento | .cedencia => !(decide (annualAmount < 750000) && decide (months ≤ 72))
    | _ => true

theorem rent_7500_needs_despacho (m : Nat) :
    needsPMDespacho false .arrendamento 750000 m = true := by
  simp [needsPMDespacho]

theorem long_cheap_lease_needs_despacho (x : Cents) :
    needsPMDespacho false .arrendamento x 73 = true := by
  simp [needsPMDespacho]

/-- Source: DL 87-A/2025 [corpo] art. 33 n.º 5 (vigor 2026-07-11). The despacho, when required, precedes the RJPIP authorisations in the same procedure. -/
def despachoOrderOk (required : Bool) (despachoStep rjpipStep : Nat) : Bool :=
  !required || decide (despachoStep < rjpipStep)

/-! ## Lei 100/2003 — Código de Justiça Militar -/

inductive PrisonKind | militar | comum
  deriving DecidableEq, Repr

/-- Source: Lei 100/2003 [anexo] art. 15 n.º 1 (vigor 1900-01-01). A prison sentence imposed on a member of the military is served in a military prison establishment. -/
def establishmentForMilitary : PrisonKind := .militar

/-- Source: Lei 100/2003 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Suspension of military functions (temporary inactivity while serving the sentence): definitive prison conviction, no accessory penalty, not disciplinarily separated. -/
def suspendedFromFunctions (definitivePrison accessoryPenalty separated servingSentence : Bool) : Bool :=
  definitivePrison && !accessoryPenalty && !separated && servingSentence

/-- Source: Lei 100/2003 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Months of military service counted: prison months are deducted. -/
def serviceMonthsCounted (elapsed prisonMonths : Nat) : Nat := elapsed - prisonMonths

/-- Effects art. 23 allows. -/
inductive MeritEffect | none | atenuacaoEspecial | atenuacaoOuDispensa
  deriving DecidableEq, Repr

/-- Source: Lei 100/2003 [anexo] art. 23 (vigor 1900-01-01). Relevant war-time service or act of signal valour, officially qualified with individual reference and performed after the crime: special attenuation, or dispensa if the abstract maximum is below 5 years (60 months). -/
def meritEffect (warServiceOrValour qualifiedIndividually afterCrime : Bool) (abstractMaxMonths : Nat) : MeritEffect :=
  if warServiceOrValour && qualifiedIndividually && afterCrime then
    (if abstractMaxMonths < 60 then .atenuacaoOuDispensa else .atenuacaoEspecial)
  else .none

theorem dispensa_cliff_at_5_years :
    meritEffect true true true 59 = .atenuacaoOuDispensa ∧
    meritEffect true true true 60 = .atenuacaoEspecial := by decide

theorem merit_before_crime_irrelevant (a b : Bool) (m : Nat) : meritEffect a b false m = .none := by
  simp [meritEffect]

/-- Source: Lei 100/2003 [anexo] art. 126 (vigor 1900-01-01). Provisional suspension with injunctions is unavailable for strictly military crimes, whatever the penalty; otherwise the general law decides. -/
def provisionalSuspensionAvailable (strictlyMilitary generalLawAllows : Bool) : Bool :=
  !strictlyMilitary && generalLawAllows

theorem no_suspension_strictly_military (g : Bool) : provisionalSuspensionAvailable true g = false := by
  simp [provisionalSuspensionAvailable]

inductive MilTribunal | ordinario | extraordinario
  deriving DecidableEq, Repr

/-- Source: Lei 100/2003 [anexo] art. 137 n.º 1 (vigor 1900-01-01). No instrução phase in extraordinary military tribunals. -/
def hasInstrucao : MilTribunal → Bool
  | .ordinario => true
  | .extraordinario => false

/-- Source: Lei 100/2003 [anexo] art. 137 n.º 2 (vigor 1900-01-01); art. 136 (vigor 1900-01-01). Procedural period (hours) in war time: halved, except the periods fixed for extraordinary tribunals. -/
def warTimePeriodHours (fixedForTME : Bool) (peaceHours : Nat) : Nat :=
  if fixedForTME then peaceHours else peaceHours / 2

/-- Source: Lei 100/2003 [anexo] art. 137 n.º 5 (vigor 1900-01-01). The accusation is delivered at least 48 hours before the tribunal meets. -/
def accusationInTime (deliveredHour meetingHour : Nat) : Bool := decide (deliveredHour + 48 ≤ meetingHour)

/-- Source: Lei 100/2003 [anexo] art. 137 n.º 7 (vigor 1900-01-01). Hours after the reading of the
decision to request the appeal. -/
def tmeAppealRequestHours : Nat := 48

/-- Source: Lei 100/2003 [anexo] art. 137 n.º 7 (vigor 1900-01-01); Lei 100/2003 [anexo] art. 119
n.º 1 (vigor 1900-01-01); Lei 41/2013 [anexo] art. 138 n.º 2 (vigor 1900-01-01), through art. 107.
Last day for the grounds in the tribunal below; the judicial holidays do not suspend the period. -/
def tmeGroundsDeadline (reading : Date) : Date :=
  Date.ofDays (cpcEnd calendario true reading.toDays 7)

/-- Read on 15 March 2027, the seventh day is the 22nd, in the Easter judicial holidays, and it
stays. Read on the 20th, it is Saturday the 27th, and passes to the 29th. -/
example : tmeGroundsDeadline ⟨2027, 3, 15⟩ = ⟨2027, 3, 22⟩ ∧
    tmeGroundsDeadline ⟨2027, 3, 20⟩ = ⟨2027, 3, 29⟩ := by decide +kernel

/-- Source: Lei 100/2003 [anexo] art. 137 n.º 6 (vigor 1900-01-01). Investigation council: three officers, each senior in rank or seniority to the accused. -/
def councilOk (seniorOfficers : List Bool) : Bool := seniorOfficers.length == 3 && seniorOfficers.all id

theorem halving_exact_on_days (d : Nat) : warTimePeriodHours false (24 * d) = 12 * d := by
  simp [warTimePeriodHours]; omega

theorem tme_request_period_not_halved :
    warTimePeriodHours true tmeAppealRequestHours = 48 := by decide

/-! ## DL 76/2024 — alojamento local, transitional -/

/-- Source: DL 76/2024 [decreto] art. 7 (vigor 1900-01-01). Entry into force: first day of the month after publication (2024-10-23). -/
def dl76_2024_inForce : Date := ⟨2024, 11, 1⟩

/-- Source: DL 76/2024 [decreto] art. 4 (vigor 1900-01-01). Municipal assemblies with more than
1000 registered AL establishments at entry into force must decide within 12 months whether to use
the art. 4 n.º 5 DL 128/2014 power; returns the deadline if bound. -/
def alDecisionDeadline (registeredAL : Nat) : Option Date :=
  if registeredAL > 1000 then some (passaFim (addMonths dl76_2024_inForce 12)) else none

/-- The twelve months end on Saturday, 1 November 2025, a holiday. -/
theorem al_deadline_passes_holiday :
    alDecisionDeadline 1001 = some ⟨2025, 11, 3⟩ ∧ alDecisionDeadline 1000 = none := by
  decide +kernel

/-! ## DL 306/2007 — risk assessment for drinking water -/

/-- Source: DL 306/2007 [decreto] art. 14-A n.º 2 (vigor 2022-01-01). The assessment is up to date
on `now` if it was last updated within the five years before. -/
def assessmentCurrent (lastUpdate now : Date) : Bool :=
  decide (lastUpdate ≤ now ∧ now ≤ addMonths lastUpdate 60)

example : assessmentCurrent ⟨2027, 1, 1⟩ ⟨2026, 1, 1⟩ = false := by decide

/-- Whose position governs the severity matrix; `pendente` while the periods run. -/
inductive SeverityOpinion | pendente | autoridadeSaude | ersar | propostaEntidade
  deriving DecidableEq, Repr

/-- Source: DL 306/2007 [decreto] art. 14-A n.º 5 (vigor 2022-01-01). Last day of the health
authority's 45 days from the receipt of the request, as a day number. -/
def healthOpinionDeadline (requested : Date) : Nat :=
  cpaEnd calendario false requested.toDays 45

/-- Source: DL 306/2007 [decreto] art. 14-A n.º 6 (vigor 2022-01-01). Last day of the ERSAR's 15
days, which run from the end of the health authority's period. -/
def ersarOpinionDeadline (requested : Date) : Nat :=
  cpaEnd calendario false (healthOpinionDeadline requested) 15

/-- An opinion that exists on `hoje`, given from the request up to the day number `last`. -/
def opinionGivenBy (requested hoje : Date) (last : Nat) (given : Option Date) : Bool :=
  given.any fun d =>
    decide (requested.toDays ≤ d.toDays ∧ d.toDays ≤ hoje.toDays ∧ d.toDays ≤ last)

/-- Source: DL 306/2007 [decreto] art. 14-A n.ºs 5, 6 (vigor 2022-01-01). On the day `hoje`: the
health authority's opinion given in time; after its period, the ERSAR's; after both periods, the
entity's proposal. -/
def severityOpinion (requested : Date) (health ersar : Option Date) (hoje : Date) :
    SeverityOpinion :=
  if opinionGivenBy requested hoje (healthOpinionDeadline requested) health then .autoridadeSaude
  else if hoje.toDays ≤ healthOpinionDeadline requested then .pendente
  else if opinionGivenBy requested hoje (ersarOpinionDeadline requested) ersar then .ersar
  else if hoje.toDays ≤ ersarOpinionDeadline requested then .pendente
  else .propostaEntidade

/-- Source: DL 306/2007 [decreto] art. 14-A n.º 9 (vigor 2022-01-01). Submission to the ERSAR of
the assessment behind the PCQA of the year `anoPCQA`, by 30 April of the year before. -/
def submittedInTime (anoPCQA : Nat) (submission : Date) : Bool :=
  decide (submission ≤ passaFim ⟨anoPCQA - 1, 4, 30⟩)

/-- 30 April 2028 is a Sunday and 1 May a holiday. -/
example : submittedInTime 2028 ⟨2026, 12, 10⟩ = true ∧
    submittedInTime 2028 ⟨2028, 3, 1⟩ = false ∧
    submittedInTime 2029 ⟨2028, 5, 2⟩ = true ∧ submittedInTime 2029 ⟨2028, 5, 3⟩ = false := by
  decide +kernel

/-- Source: DL 306/2007 [decreto] art. 14-A n.º 12 (vigor 2022-01-01). A suppression or reduced frequency lapses unless renewed in each year after the grant. -/
def reductionValid (grantYear lastRenewalYear year : Nat) : Bool :=
  decide (year = grantYear) || decide (lastRenewalYear = year ∧ grantYear < year)

theorem late_health_opinion_ignored (pedido hoje parecer : Date) (ersar : Option Date)
    (tarde : healthOpinionDeadline pedido < parecer.toDays) :
    severityOpinion pedido (some parecer) ersar hoje =
      severityOpinion pedido none ersar hoje := by
  have fora : opinionGivenBy pedido hoje (healthOpinionDeadline pedido) (some parecer) = false := by
    simp [opinionGivenBy]
    omega
  have vazio : ∀ ultimo, opinionGivenBy pedido hoje ultimo none = false := fun _ => rfl
  simp [severityOpinion, fora, vazio]

theorem proposal_only_after_both_periods (pedido hoje : Date) (saude ersar : Option Date)
    (h : severityOpinion pedido saude ersar hoje = .propostaEntidade) :
    ersarOpinionDeadline pedido < hoje.toDays := by
  unfold severityOpinion at h
  repeat' split at h
  all_goals first | omega | cases h

/-- Requested on Monday, 4 January 2027: the 45 working days end on 8 March and the ERSAR's 15 on
30 March. -/
example : [⟨2027, 1, 5⟩, ⟨2027, 3, 30⟩, ⟨2027, 3, 31⟩].map
    (severityOpinion ⟨2027, 1, 4⟩ none none) = [.pendente, .pendente, .propostaEntidade] := by
  decide +kernel

/-- An early ERSAR opinion counts once the 45 days have passed. A health opinion of 1 March, the
56th calendar day, is in time. -/
example : [⟨2027, 3, 8⟩, ⟨2027, 3, 9⟩].map
      (severityOpinion ⟨2027, 1, 4⟩ none (some ⟨2027, 2, 1⟩)) = [.pendente, .ersar] ∧
    severityOpinion ⟨2027, 1, 4⟩ (some ⟨2027, 3, 1⟩) none ⟨2027, 3, 2⟩ = .autoridadeSaude := by
  decide +kernel

/-! ## Portaria 268/2025 — ESF regulation amendments -/

/-- Source: Portaria 268/2025 [anexo] art. 1 (vigor 1900-01-01). Amended art. 25 n.º 1 h): monthly dependant-care charges eligible up to 50 % of the IAS, if justified by attending training. -/
def careChargeEligible (ias charge : Cents) (justified : Bool) : Bool :=
  justified && decide (charge * 100000 ≤ scaled ias 50000)

/-- Source: Portaria 268/2025 [anexo] art. 1 (vigor 1900-01-01). Amended art. 25 n.ºs 7–8: monthly support up to 70 % of the IAS for fishing/aquaculture professionals without (or with suspended) contract and for non-entrepreneur farmers, family and casual farm labour, in training specifically aimed at them. -/
def sectorSupportOk (ias support : Cents) (eligibleGroup specificTraining : Bool) : Bool :=
  eligibleGroup && specificTraining && decide (support * 100000 ≤ scaled ias 70000)

inductive AllowanceBracket | lowestEscalao | levels18to9
  deriving DecidableEq, Repr

/-- Source: Portaria 268/2025 [anexo] art. 1 (vigor 1900-01-01). Amended art. 25 n.º 6: ajudas de custo for qualification levels 1–4 follow the lowest public-service escalão, levels 5–6 the value for pay levels 18 to 9. -/
def allowanceBracket (level : Nat) : Option AllowanceBracket :=
  if 1 ≤ level ∧ level ≤ 4 then some .lowestEscalao
  else if level = 5 ∨ level = 6 then some .levels18to9 else none

/-- Source: Portaria 268/2025 [anexo] art. 1 (vigor 1900-01-01). Amended art. 26 n.º 1 a) iv): internal trainer pay (base + regular + overtime) capped at the base pay of direção superior 1.º grau, unless fixed by law or collective agreement. -/
def trainerPayEligible (cap pay : Cents) (fixedByLawOrIRCT : Bool) : Bool :=
  fixedByLawOrIRCT || decide (pay ≤ cap)

/-- Source: Portaria 268/2025 [anexo] art. 1 (vigor 1900-01-01). Amended art. 28 n.º 2: maximum cost per hour per trainee: the notice value, else 3 €. -/
def maxCHF (noticeValue : Option Cents) : Cents := noticeValue.getD 300

/-- Source: Portaria 268/2025 [anexo] art. 1 (vigor 1900-01-01). Amended art. 105 n.º 4: CEFJAM recipients have completed the 6.º ano. -/
def cefjamEligible (completedYear : Nat) : Bool := decide (6 ≤ completedYear)

/-- Source: Portaria 268/2025 [anexo] art. 1 (vigor 1900-01-01). Amended art. 273 n.º 2: the rule applies to applications under notices open or published until 2025-12-31. -/
def art273Applies (noticeDate : Date) : Bool := decide (noticeDate ≤ ⟨2025, 12, 31⟩)

/-! ## DL 406/1974 — right of assembly -/

/-- Source: DL 406/1974 [corpo] art. 2 n.ºs 1, 2 (vigor 2011-12-01). Notice in writing to the
mayor with two working days between it and the event, signed by three identified promoters (or the
association's board). -/
def noticeValid (written : Bool) (noticeDate eventDate : Date) (identifiedSigners : Nat)
    (byBoard : Bool) : Bool :=
  written
    && decide (2 ≤ uteisEntre calendario.biz noticeDate.toDays (eventDate.toDays - 1))
    && (byBoard || decide (3 ≤ identifiedSigners))

/-- For Sunday, 14 March 2027, a notice on Thursday the 11th leaves only Friday. -/
example : [⟨2027, 3, 10⟩, ⟨2027, 3, 11⟩].map
    (fun d => noticeValid true d ⟨2027, 3, 14⟩ 3 false) = [true, false] := by decide +kernel

/-- Source: DL 406/1974 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Objections count only if delivered
in writing at the promoters' address within 24 hours of the notice; otherwise none are deemed
raised. -/
def objectionRaised (deliveredInWritingHour : Option Nat) (noticeHour : Nat) : Bool :=
  match deliveredInWritingHour with
  | some h => decide (noticeHour ≤ h ∧ h ≤ noticeHour + 24)
  | none => false

example : objectionRaised (some 5) 100 = false ∧ objectionRaised (some 124) 100 = true := by
  decide

inductive DayKind | domingoOuFeriado | sabado | outro
  deriving DecidableEq, Repr

/-- Source: DL 406/1974 [corpo] art. 4 (vigor 1900-01-01). Parades only on Sundays/holidays, on Saturdays after 12:00 and on other days after 19:30 (start in minutes from midnight). -/
def paradeStartAllowed : DayKind → Nat → Bool
  | .domingoOuFeriado, _ => true
  | .sabado, t => decide (12 * 60 < t)
  | .outro, t => decide (19 * 60 + 30 < t)

/-- Source: DL 406/1974 [corpo] art. 11 (vigor 1900-01-01). Meetings may not go beyond 0:30 (minute 1470 counted from midnight of the starting day) unless in a closed venue, theatre, building without residents, or the residents promote or consent in writing. -/
def endAllowed (exempt : Bool) (endMin : Nat) : Bool := exempt || decide (endMin ≤ 24 * 60 + 30)

theorem weekday_parade_under_5h (s e : Nat) (h1 : paradeStartAllowed .outro s = true)
    (h2 : endAllowed false e = true) (h3 : s ≤ e) : e - s < 300 := by
  simp [paradeStartAllowed, endAllowed] at h1 h2; omega

theorem saturday_noon_too_early : paradeStartAllowed .sabado 720 = false := by decide

/-- Appeal to the ordinary courts within 15 days of the decision, by the promoters only.
Source: DL 406/1974 [corpo] art. 14 (vigor 1900-01-01). -/
def appealAdmissible (byPromoters : Bool) (decision filed : Date) : Bool :=
  byPromoters && ateFimEmJuizo (decision.addDays 15) filed

/-- The fifteen days end on 22 July 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (appealAdmissible true ⟨2025, 7, 7⟩) =
    [true, false] := by decide +kernel

/-! ## Lei 4/2015 -/

/-- Source: Lei 4/2015 [decreto] art. 4 (vigor 1900-01-01). Entry into force 30 days after publication (2015-01-15, DB header). -/
def lei4_2015_inForce : Date := Date.addDays ⟨2015, 1, 15⟩ 30

theorem lei4_2015_date : lei4_2015_inForce = ⟨2015, 2, 14⟩ := by decide

/-! ## DL 36/2014 — international students -/

structure Applicant where
  portuguese : Bool
  euEeaNational : Bool
  familyOfPtEuEea : Bool
  /-- the year in which the applicant means to enter higher education -/
  entryYear : Nat
  /-- days of uninterrupted legal residence before 1 January of that year, other than under a
  study permit -/
  daysOtherPermit : Nat
  /-- days under a study permit while attending secondary school in Portugal -/
  daysStudySecondary : Nat
  /-- days under a study permit otherwise -/
  daysStudyOther : Nat
  uninterrupted : Bool
  childOfQualifyingResidentLivingWith : Bool
  equalRightsStatus : Bool
  specialAccessRegime : Bool
  mobilityProgramme : Bool
  deriving DecidableEq, Repr

/-- The calendar days in the two years before 1 January of `entryYear`. -/
def twoYearsDays (entryYear : Nat) : Nat :=
  Date.toDays ⟨entryYear, 1, 1⟩ - Date.toDays ⟨entryYear - 2, 1, 1⟩

/-- Source: DL 36/2014 [corpo] art. 3 n.º 2 c), n.º 4 (vigor 2025-03-19). Residence counted:
study-permit days only during secondary school; more than two years, uninterrupted. -/
def residenceQualifies (a : Applicant) : Bool :=
  a.uninterrupted &&
    decide (twoYearsDays a.entryYear < a.daysOtherPermit + a.daysStudySecondary)

/-- Resident since 15 December 2023: two years and 17 days on 1 January 2026. -/
example : residenceQualifies
    { portuguese := false, euEeaNational := false, familyOfPtEuEea := false, entryYear := 2026,
      daysOtherPermit := Date.toDays ⟨2026, 1, 1⟩ - Date.toDays ⟨2023, 12, 15⟩,
      daysStudySecondary := 0, daysStudyOther := 0, uninterrupted := true,
      childOfQualifyingResidentLivingWith := false, equalRightsStatus := false,
      specialAccessRegime := false, mobilityProgramme := false } = true := by
  decide

/-- Source: DL 36/2014 [corpo] art. 3 n.ºs 1–3 (vigor 2025-03-19). International student: not Portuguese, and none of the exclusions a)–e) of n.º 2 nor the mobility exclusion of n.º 3. -/
def isInternational (a : Applicant) : Bool :=
  !a.portuguese && !a.euEeaNational && !a.familyOfPtEuEea
    && !(residenceQualifies a || a.childOfQualifyingResidentLivingWith)
    && !a.equalRightsStatus && !a.specialAccessRegime && !a.mobilityProgramme

theorem eu_never_international (a : Applicant) (h : a.euEeaNational = true) : isInternational a = false := by
  simp [isInternational, h]

theorem exactly_two_years_not_enough (a : Applicant)
    (h : a.daysOtherPermit + a.daysStudySecondary = twoYearsDays a.entryYear) :
    residenceQualifies a = false := by
  simp [residenceQualifies, h]

theorem study_permit_outside_secondary_irrelevant (a : Applicant) (k : Nat) :
    residenceQualifies { a with daysStudyOther := k } = residenceQualifies a := rfl

/-- Source: DL 36/2014 [corpo] art. 3 n.ºs 5–7 (vigor 2025-03-19). An international student keeps the status until the end of the cycle (even if granted equal-rights status); acquiring Portuguese/EU/EEA nationality ends it from the next academic year. -/
def stillInternational (inCycle : Bool) (nationalityAcquiredYear : Option Nat) (year : Nat) : Bool :=
  inCycle && match nationalityAcquiredYear with
    | some y => decide (year ≤ y)
    | none => true

theorem nationality_effect_next_year (y : Nat) :
    stillInternational true (some y) y = true ∧ stillInternational true (some y) (y + 1) = false := by
  simp [stillInternational]

/-- Source: DL 36/2014 [corpo] art. 7 n.º 3 (vigor 2021-08-28). Exceptional excess of the ministerial limits: the despacho allows it and the institution proves, cumulatively, more candidates than places, resources without new recruitment, and compliance with accreditation limits. -/
def excessAllowed (despachoAllows : Bool) (candidates places : Nat) (resourcesNoRecruitment accreditationOk : Bool) : Bool :=
  despachoAllows && decide (candidates > places) && resourcesNoRecruitment && accreditationOk

/-- Source: DL 36/2014 [corpo] art. 7 n.º 4 (vigor 2021-08-28). The limits despacho is issued by
1 October of the year before the academic year starting in `startYear`. -/
def limitsDespachoInTime (startYear : Nat) (issued : Date) : Bool :=
  decide (issued ≤ passaFim ⟨startYear - 1, 10, 1⟩)

/-- 1 October 2023 is a Sunday. -/
example : limitsDespachoInTime 2024 ⟨2023, 10, 2⟩ = true ∧
    limitsDespachoInTime 2024 ⟨2023, 10, 3⟩ = false := by decide +kernel

/-- Source: DL 36/2014 [corpo] art. 14 n.º 3 (vigor 2018-08-07); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. The regulation (and amendments) is published at least three months
before applications open. -/
def regulationInTime (published applicationsOpen : Date) : Bool :=
  decide (published ≤ mesesAntes applicationsOpen 3)

/-- Published on 30 November for applications from 28 February: the last day was 28 November. -/
example : regulationInTime ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-! ## DLR 46/2008/A -/

/-- Source: DLR 46/2008/A [decreto] art. 37 (vigor 1900-01-01). Entry into force the day after publication (2008-11-07). -/
def dlr46_2008_inForce : Date := Date.addDays ⟨2008, 11, 7⟩ 1

/-- Source: DLR 46/2008/A [decreto] art. 33 (vigor 2019-03-28). The Faial Natural Park management
plan is due within one year of entry into force. -/
def parkPlanDeadline : Date := passaFim (addMonths dlr46_2008_inForce 12)

/-- The year ends on Sunday, 8 November 2009. -/
theorem park_plan_deadline_passes_sunday : parkPlanDeadline = ⟨2009, 11, 9⟩ := by decide +kernel

/-! ## DL 232/2007 — strategic environmental assessment -/

/-- Source: DL 232/2007 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Subject to environmental assessment: a) listed sector and framework for annex I/II DL 69/2000 projects; b) needing an art. 10 DL 140/99 assessment; c) other framework plans qualified as having significant effects. -/
def subjectToSEA (listedSector frameworkAnnexProjects natura framework qualifiedSignificant : Bool) : Bool :=
  (listedSector && frameworkAnnexProjects) || natura || (framework && qualifiedSignificant)

/-- Source: DL 232/2007 [decreto] art. 3 n.ºs 3, 4 (vigor 1900-01-01). Observations from consulted
entities count only if given within 20 working days of the request (DL 4/2015 [anexo] art. 87). -/
def opinionConsidered (requested given : Date) : Bool :=
  decide (requested.toDays ≤ given.toDays ∧
    given.toDays ≤ cpaEnd calendario false requested.toDays 20)

/-- An observation dated before the consultation is not one given in it. -/
example : opinionConsidered ⟨2027, 3, 1⟩ ⟨2027, 2, 26⟩ = false := by decide +kernel

/-- Requested on Monday, 1 March 2027, with Good Friday on the 26th: the last day is Tuesday, the
30th. -/
theorem opinion_after_the_20th_working_day_ignored :
    opinionConsidered ⟨2027, 3, 1⟩ ⟨2027, 3, 30⟩ = true ∧
      opinionConsidered ⟨2027, 3, 1⟩ ⟨2027, 3, 31⟩ = false := by decide +kernel

end Law.Acts.Varios.P1793
