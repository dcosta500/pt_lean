import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 503/99 (acidentes em serviço e doenças profissionais na Administração Pública) — batch 007

## Formalized
Articles formalized (context `decreto`): 6, 7, 8, 9, 14, 16, 17, 19, 20, 21, 22, 24, 27, 30, 36, 37, 38, 39, 40,
41, 46, 48, 50, 52; also art. 29 n.º 2, as the exception to art. 24. Nothing triaged
(`results/triage/DL_503_1999_007.jsonl` is empty).

## Modelling choices and readings
* Periods for an act in "dias consecutivos" or in months run through weekends and holidays, and
  an end on a Saturday, Sunday or holiday passes to the next working day (`passaFimNoServico`):
  "consecutivos" says how the days are counted, and art. 53 applies the CPA (art. 87 f)) to the
  rest. The other reading: "consecutivos" also keeps the last day where it falls. The calendar is
  the national one, without regional and municipal holidays. Durations, the start and end of a
  right and periodicities do not pass.
* Periods in "dias úteis" are `addBusinessDays holiday trigger n`, where a business day is
  Monday–Friday and not a holiday (`holiday : Date → Bool` is a parameter). The trigger day is not
  counted. "N meses" / "N anos" are `addMonths` / `addYears` (same day of the month, clamped to the
  last day of a shorter month). The last day counts (`onTime`).
* Art. 36 n.º 3 says "30 dias", without "consecutivos": working days of the national calendar (art.
  53; CPA art. 87 c)). The other reading: consecutive days, as in the other periods of the act
  (proof on 2 March 2026: 1 April instead of 14 April).
* Art. 9 n.º 3 a) "vinte e quatro horas após a ocorrência" is measured in elapsed hours (`Nat`),
  as the report is urgent. The other reading: CPA art. 87 e) (also Código Civil, art. 279 d))
  treats 24 hours as one day, which the CPA counts in working days: after an accident on a Friday
  evening it would end on Monday.
* Arts. 20 n.º 5 and 30 n.º 10: «mais de 36 meses, seguidos ou interpolados» is 36 months and one
  day. The input has the whole months and the days beyond them, and the caller adds up the periods.
* Art. 8 n.º 3 and art. 19 n.º 3: the period runs from the later of its normal start and the end
  of the proven impediment.
* Art. 21 n.º 5 and art. 38 n.º 2: the victim loses the seat of their doctor only once the last day
  to name one has passed.
* Art. 9 n.º 2 and n.º 3 e) do not say from when the period runs; the trigger is an input date.
* Money in cents (`Cents`); incapacity degrees in milli-percent (100 % = `100000`). RMMG, the domestic-service RMMG,
  the "ajudas de custo" ceiling (art. 14 n.º 3) and the family-benefit amount (art. 17 n.º 3) are parameters.
  Art. 37 and art. 46 n.º 6 amounts are kept exact in scaled units (stated per definition); art. 46 n.º 5 (two thirds)
  is kept in thirds of a cent.
* Judgements ("devidamente comprovada", "devidamente fundamentados", "medicamente fundamentada", "sempre que
  possível") are `Bool` inputs.
* Art. 40: n.º 4 speaks of revision "requerida", so it governs requests by the worker for evolutive occupational
  diseases; revisions on the CGA's own initiative follow n.º 3. A "period" is a semester in the first two years and a
  year afterwards (n.º 3); for n.º 4 the first two years allow one request at the end of each year.
  The last day of the 10 years, and of the first two, counts (Código Civil, arts. 279 c) and 296).
  The 10 years limit the right to revise, so their end does not pass from a weekend or holiday; the
  other reading moves it, for a request, to the next working day (CPA art. 87 f)). The 10 years of
  art. 24 n.º 1 are those in which the relapse occurs, and do not pass either.
* Art. 30 n.º 11 counts the 90 days from the communication of art. 28 n.º 1 a), which is made to
  the employer; art. 28 provides none to the worker, so to the letter the period runs without the
  worker knowing. An act that restricts rights binds its addressee only once notified (CPA art.
  160). `communication` is the date of that communication.
* Art. 30 n.º 9: absences are a list of spells `(gap, length)` in days, the gap being the days since the previous
  spell net of holidays ("excluindo o período de férias"); a gap over 30 days restarts the count for n.º 7.
* Art. 41 n.º 1: the three cases of non-accumulation are decided from inputs; n.º 2 (loss of the periodic
  benefits for the period of activity) zeroes the payable benefit for that period.
* Art. 48 n.º 1: the action is an act in court, so the end of the year passes from a Sunday, a
  holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). The other reading: the
  judicial holidays do not move the end, because the process is urgent (the same n.º 1) or because
  the application may be filed during them.
* Art. 52: the five years run from the later of the due date and the notification of the fixing of
  the benefits. The end passes from a Saturday, Sunday or holiday (`passaFimNoServico`, through art.
  53). The other readings: only a Sunday or holiday moves it (Código Civil, arts. 279 e) and 296);
  or a prescription is a duration, and its end does not pass.

## Findings
* `report_duty_mismatch` (depends on the reading): art. 9 n.º 4 has the employer notify the SST
  services so that a report is drawn up "no caso de acidente com incapacidade superior a três dias",
  while art. 50 n.º 1 d) has those services draw up reports on accidents "que tenham ocasionado
  ausência superior a três dias úteis". If both fix the threshold of the same report, and
  "incapacidade" is any incapacity (temporary partial included) counted in calendar days, an
  accident causing 10 days of temporary partial incapacity (art. 3 i): the worker attends) is in the
  first set and not the second; so is a 4-day absence from Friday to Monday. The duties are not
  incompatible: the list of art. 50 n.º 1 is open ("devem, nomeadamente"), so art. 9 n.º 4 may add
  to it, or only state the purpose of the notice. If "incapacidade" is the one that causes absence,
  only the way of counting the days differs.

## Other properties proved
* `elevada_cliff`: art. 37 jumps from 0 to 8,4 × RMMG at 70 %.
* `evolutive_requests_fewer_early`: art. 40 n.º 4 allows a worker with an evolutive disease 2 requests in the first
  two years, against 4 revisions under n.º 3.
* `qualification_extension_unbounded`: art. 7 n.º 8 sets no limit to the extension of the 30-day period.
* `count18_le_total`: the art. 30 n.º 7 count (with restarts) never exceeds the art. 30 n.º 10 count.
* `deduction_shared_le_full`: the art. 46 n.º 6 deduction never exceeds the n.º 4 deduction.
* `accumulation_thresholds_partition`: art. 41 n.º 1 b) (< 30 %) and n.º 3 a) (≥ 30 %) split all degrees.

## Left out
Art. 6 n.º 1 and n.º 3 budget-entry duties beyond who bears the cost; art. 7 n.º 1 and n.º 6 refer to the "regime
geral" (its circumstances and grounds of "descaracterização" are inputs); art. 9 n.º 3 c) has no deadline of its own;
art. 21 n.º 3, 6, 7, art. 38 n.º 3, 5, 7 and art. 50 n.º 1 a)–c), n.º 2, 3 are organisational; art. 46 n.º 1–3 are
encoded only as the scope of the right of recourse.
-/

namespace Law.Acts.DL_503_1999.P007

open Law
open Law.Prazos (addMonths calendario roll emFalta fimDiasUteis)

/-! ## Calendar helpers -/

/-- Monday–Friday and not a holiday. -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- First business day strictly after `t` (searching the next 31 days; no run of non-business days is longer). -/
def nextBusinessDay (holiday : Date → Bool) (t : Date) : Date :=
  ((List.range 31).map (fun k => t.addDays (k + 1))).find? (isBusinessDay holiday) |>.getD (t.addDays 31)

/-- The `n`-th business day after `t` (the day `t` itself not counted). -/
def addBusinessDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextBusinessDay holiday (addBusinessDays holiday t n)

/-- Same day `n` years later, clamped to the last day of the month. -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- An act done on `act` is on time for `deadline` (the deadline day counts). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-- The end of a period in consecutive days or in months: from a Saturday, Sunday or holiday it
passes to the next working day. Art. 53 of the act applies the CPA.

Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def passaFimNoServico (fim : Date) : Date := Date.ofDays (roll calendario.opn fim.toDays)

/-- No holidays: plain Monday–Friday calendar. -/
def noHolidays : Date → Bool := fun _ => false

-- 2026-12-11 is a Friday: two business days later is Tuesday 2026-12-15.
example : addBusinessDays noHolidays ⟨2026, 12, 11⟩ 2 = ⟨2026, 12, 15⟩ := by decide +kernel

/-! ## Art. 6 — Pagamento de despesas -/

/-- Which budget bears an expense. -/
inductive Budget
  | ownService    -- the service's own budget (n.º 1, n.º 3)
  | ministry      -- the ministry's Secretaria-Geral / HR service, then transferred (n.º 2)
  deriving DecidableEq, Repr

/-- Source: DL 503/1999 [decreto] art. 6 n.º 1 (vigor 2018-05-16). Bodies with autonomy or own revenue that can be
assigned bear the expenses in their own budget; others through the ministry (n.º 2); first aid and urgent expenses
always from the service's own budget (n.º 3). -/
def payingBudget (autonomousOrOwnRevenue firstAidOrUrgent : Bool) : Budget :=
  if autonomousOrOwnRevenue || firstAidOrUrgent then .ownService else .ministry

/-- Source: DL 503/1999 [decreto] art. 6 n.º 2 (vigor 2018-05-16). The ministry must transfer the documented
expenses to the service within 90 consecutive days of the request. -/
def ministryTransferDeadline (request : Date) : Date := passaFimNoServico (request.addDays 90)

/-- Source: DL 503/1999 [decreto] art. 6 n.º 4 (vigor 2018-05-16). Public health establishments must invoice the
service within six months of the assistance. -/
def invoicingDeadline (assistance : Date) : Date := passaFimNoServico (addMonths assistance 6)

/-- Who advanced an expense. -/
inductive Advancer
  | worker        -- "o próprio"
  | otherEntity   -- other entities, ADSE included (n.º 5)
  deriving DecidableEq, Repr

/-- Source: DL 503/1999 [decreto] art. 6 n.º 6 (vigor 2018-05-16). Reimbursement by the liable entity: 30
consecutive days if advanced by the worker, 90 if by another entity (ADSE included, n.º 5), from the presentation of
the documents. -/
def reimbursementDeadline (who : Advancer) (documents : Date) : Date :=
  passaFimNoServico <| match who with
  | .worker => documents.addDays 30
  | .otherEntity => documents.addDays 90

/-- 90 days from 2 March 2026 end on a Sunday, six months from 20 March on a Sunday, and 30 days
from 5 March on Saturday, 4 April, before Easter. -/
example : ministryTransferDeadline ⟨2026, 3, 2⟩ = ⟨2026, 6, 1⟩ ∧
    invoicingDeadline ⟨2026, 3, 20⟩ = ⟨2026, 9, 21⟩ ∧
    reimbursementDeadline .worker ⟨2026, 3, 5⟩ = ⟨2026, 4, 6⟩ := by decide +kernel

/-- Source: DL 503/1999 [decreto] art. 6 n.º 5 (vigor 2018-05-16). Health expenses from accidents in service and
occupational diseases are outside the ADSE benefits; what the ADSE paid is reimbursed under n.º 6. -/
def adseCovers (fromServiceAccidentOrDisease : Bool) : Bool := !fromServiceAccidentOrDisease

/-- Source: DL 503/1999 [decreto] art. 6 n.º 7 (vigor 2018-05-16). Prescriptions and invoices must state the
accident-in-service / occupational-disease situation. -/
def documentCompliant (statesSituation : Bool) : Bool := statesSituation

/-! ## Art. 7 — Qualificação do acidente em serviço -/

/-- Source: DL 503/1999 [decreto] art. 7 n.º 1 (vigor 1900-01-01). An accident in service: the general-regime
circumstances or the commute; n.º 4 an incident or dangerous event with proven causal link to an injury; n.º 6 not if
a general-regime ground of "descaracterização" applies; n.º 5 prior predisposition/incapacity descharacterizes only
if concealed. -/
def isAccidentInService (generalRegimeCircumstances onCommute : Bool)
    (incidentWithProvenLink : Bool) (generalRegimeExclusion : Bool)
    (priorConditionConcealed : Bool) : Bool :=
  (generalRegimeCircumstances || onCommute || incidentWithProvenLink) &&
    !generalRegimeExclusion && !priorConditionConcealed

/-- Burden as to the causal link. -/
inductive Burden
  | presumed         -- n.º 2
  | victimMustProve  -- n.º 3
  deriving DecidableEq, Repr

/-- Source: DL 503/1999 [decreto] art. 7 n.º 2 (vigor 1900-01-01). An injury recognised right after the accident
is presumed to result from it; otherwise (n.º 3) the victim or beneficiaries must prove it. -/
def causalBurden (recognisedRightAfter : Bool) : Burden :=
  if recognisedRightAfter then .presumed else .victimMustProve

/-- Source: DL 503/1999 [decreto] art. 7 n.º 7 (vigor 1900-01-01). The employer qualifies the accident within 30
consecutive days from knowledge, or for the n.º 4 case from proof of the causal link; n.º 8 an extension in duly
justified cases (no limit stated). -/
def qualificationDeadline (knowledge : Date) (causalLinkProved : Option Date)
    (extension : Option Date) (justified : Bool) : Date :=
  let base := passaFimNoServico ((causalLinkProved.getD knowledge).addDays 30)
  match extension with
  | some e => if justified && decide (base ≤ e) then passaFimNoServico e else base
  | none => base

/-- Art. 7 n.º 8: with justification the extension can reach any later date. -/
theorem qualification_extension_unbounded (k e : Date)
    (h : passaFimNoServico (k.addDays 30) ≤ e) :
    qualificationDeadline k none (some e) true = passaFimNoServico e := by
  simp [qualificationDeadline, h]

/-- Knowledge on 5 March 2026: the 30 days end on a Saturday. -/
example : qualificationDeadline ⟨2026, 3, 5⟩ none none false = ⟨2026, 4, 6⟩ := by decide +kernel

/-! ## Art. 8 — Participação pelo trabalhador -/

/-- Kinds of event. -/
inductive Event
  | accident
  | incident
  | dangerous
  deriving DecidableEq, Repr

/-- Addressee of a participation. -/
inductive Addressee
  | superior
  | employer
  deriving DecidableEq, Repr

/-- Source: DL 503/1999 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The worker must report an accident unless the
superior witnessed it; incidents (n.º 4) and dangerous events (n.º 5) are always reported. -/
def workerMustReport (e : Event) (superiorWitnessed : Bool) : Bool :=
  match e with
  | .accident => !superiorWitnessed
  | _ => true

/-- Source: DL 503/1999 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Accidents and incidents go to the superior;
dangerous events to the employer (n.º 5). -/
def workerReportAddressee : Event → Addressee
  | .dangerous => .employer
  | _ => .superior

/-- Source: DL 503/1999 [decreto] art. 8 n.º 1 (vigor 1900-01-01). An accident may be reported orally or in
writing; incidents and dangerous events only in writing (n.º 4, n.º 5). -/
def oralAllowed : Event → Bool
  | .accident => true
  | _ => false

/-- The start of a period that a duly proven impediment pushes back: the later of the normal
start and the end of the impediment.

Source: DL 503/1999 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Also art. 19 n.º 3 (vigor
1900-01-01). -/
def afterImpediment (start : Date) (impedimentEnd : Option Date) (impedimentProven : Bool) :
    Date :=
  match impedimentEnd with
  | some i => if impedimentProven && decide (start < i) then i else start
  | none => start

/-- Source: DL 503/1999 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Two business days from the
occurrence, or for an art. 7 n.º 4 accident from clinical confirmation (n.º 6); for an accident,
never from before the end of a duly proven impediment (n.º 3). -/
def workerReportDeadline (holiday : Date → Bool) (e : Event) (occurrence : Date)
    (impedimentEnd : Option Date) (impedimentProven : Bool) (clinicalConfirmation : Option Date) : Date :=
  let start :=
    match e with
    | .accident =>
      afterImpediment (clinicalConfirmation.getD occurrence) impedimentEnd impedimentProven
    | _ => occurrence
  addBusinessDays holiday start 2

/-- Confirmed on 2 March 2026, impeded until the 20th: the two days end on the 24th. -/
example : workerReportDeadline noHolidays .accident ⟨2026, 3, 1⟩ (some ⟨2026, 3, 20⟩) true
    (some ⟨2026, 3, 2⟩) = ⟨2026, 3, 24⟩ := by decide +kernel

/-! ## Art. 9 — Participação institucional -/

/-- Source: DL 503/1999 [decreto] art. 9 n.º 1 (vigor 1900-01-01). The superior reports accidents, incidents and
dangerous events to the head of service within one business day of knowledge. -/
def superiorReportDeadline (holiday : Date → Bool) (knowledge : Date) : Date :=
  addBusinessDays holiday knowledge 1

/-- Source: DL 503/1999 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Health services that assisted the victim report
to the employer within one business day (trigger not stated: an input). -/
def healthServiceReportDeadline (holiday : Date → Bool) (trigger : Date) : Date :=
  addBusinessDays holiday trigger 1

/-- Source: DL 503/1999 [decreto] art. 9 n.º 3 a) (vigor 1900-01-01). Report to IDICT within 24
hours of the occurrence, only for a fatal or particularly serious accident. `false` once it was made
late or, not yet made, the 24 hours have passed; `hoursNow` is the time elapsed so far. -/
def idictReportOnTime (fatalOrParticularlySerious : Bool) (hoursAfterOccurrence : Option Nat)
    (hoursNow : Nat) : Bool :=
  !fatalOrParticularlySerious ||
    match hoursAfterOccurrence.filter fun h => decide (h ≤ hoursNow) with
    | some h => decide (h ≤ 24)
    | none => decide (hoursNow ≤ 24)

/-- Not yet reported: nothing is late at the 24th hour, and it is at the 25th. -/
example : [24, 25].map (idictReportOnTime true none) = [true, false] := by decide

/-- Source: DL 503/1999 [decreto] art. 9 n.º 3 b) (vigor 1900-01-01). Report to the delegado de saúde and (d) to the
ADSE within six business days of knowledge. -/
def healthDelegateAdseDeadline (holiday : Date → Bool) (knowledge : Date) : Date :=
  addBusinessDays holiday knowledge 6

/-- Source: DL 503/1999 [decreto] art. 9 n.º 3 e) (vigor 1900-01-01). Report to the CGA within six business days in
the art. 20 n.º 5 cases (trigger not stated: an input); `none` when not required. -/
def cgaReportDeadline (holiday : Date → Bool) (art20n5Case : Bool) (trigger : Date) : Option Date :=
  if art20n5Case then some (addBusinessDays holiday trigger 6) else none

/-- Source: DL 503/1999 [decreto] art. 9 n.º 4 (vigor 1900-01-01). The SST services are notified at once of every
accident, incident and dangerous event; for an accident with incapacity over three days, so as to draw up a report. -/
def art9ReportContemplated (e : Event) (incapacityDays : Nat) : Bool :=
  e == .accident && decide (3 < incapacityDays)

/-! ## Art. 14 — Transportes e estada -/

/-- Source: DL 503/1999 [decreto] art. 14 n.º 1 (vigor 1900-01-01). The employer provides transport for medical
care, juntas médicas and court acts; among adequate means, the cheapest (n.º 2). Returns the chosen cost. -/
def transportChoice (adequateCosts : List Cents) : Option Cents :=
  adequateCosts.foldl (fun acc c => match acc with
    | none => some c
    | some a => some (min a c)) none

/-- Source: DL 503/1999 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Stay expenses are paid up to the "ajudas de
custo" ceiling for pay above index 405, unless a medically grounded condition justifies more; n.º 5 the same for a
companion when the doctor or junta declares it needed. -/
def stayReimbursement (expense ceiling : Cents) (medicallyJustifiedHigher : Bool) : Cents :=
  if medicallyJustifiedHigher then expense else min expense ceiling

/-- Source: DL 503/1999 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Companion's expenses are paid only when the
attending doctor or junta declares the worker's health requires it, on the same terms. -/
def companionReimbursement (declaredNeeded : Bool) (expense ceiling : Cents) (medicallyJustifiedHigher : Bool) :
    Cents :=
  if declaredNeeded then stayReimbursement expense ceiling medicallyJustifiedHigher else 0

/-- Source: DL 503/1999 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Transport and stay for court acts must be repaid
if the victim's claim is held wholly unfounded. -/
def mustRepayCourtExpenses (forCourtAct claimWhollyUnfounded : Bool) : Bool :=
  forCourtAct && claimWhollyUnfounded

/-! ## Art. 16 and 17 — Subsídio por assistência de terceira pessoa -/

/-- Source: DL 503/1999 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Assistance is permanent when it amounts to at
least six hours a day (possibly by several persons in succession). -/
def permanentAssistance (dailyHours : Nat) : Bool := decide (6 ≤ dailyHours)

/-- Source: DL 503/1999 [decreto] art. 16 n.º 6 (vigor 1900-01-01). A third person may be a relative or cohabitant
(n.º 5), but not someone who also lacks autonomy for basic daily acts. -/
def qualifiesAsThirdPerson (alsoLacksAutonomy : Bool) : Bool := !alsoLacksAutonomy

/-- Who certifies the dependence. -/
inductive Certifier
  | attendingDoctor
  | juntaMedica
  deriving DecidableEq, Repr

/-- Source: DL 503/1999 [decreto] art. 16 n.º 3 (vigor 1900-01-01). The attending doctor certifies in temporary
absolute incapacity, the junta médica in permanent incapacity. -/
def certifier (permanentIncapacity : Bool) : Certifier :=
  if permanentIncapacity then .juntaMedica else .attendingDoctor

/-- Source: DL 503/1999 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Right to the subsidy: due to the accident the
worker cannot perform without permanent assistance the basic acts (food, mobility, hygiene: n.º 2), assisted by a
qualifying third person. -/
def thirdPersonSubsidyRight (cannotFeed cannotMove cannotHygiene : Bool) (dailyHours : Nat)
    (helperAlsoLacksAutonomy : Bool) : Bool :=
  (cannotFeed || cannotMove || cannotHygiene) && permanentAssistance dailyHours &&
    qualifiesAsThirdPerson helperAlsoLacksAutonomy

/-- Source: DL 503/1999 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Monthly amount: the pay of the helper capped at
the domestic-service RMMG; with no proof of payment (n.º 3) the family-benefit amount for the same purpose. -/
def thirdPersonMonthly (paidToHelper : Option Cents) (rmmgDomestic familyBenefit : Cents) : Cents :=
  match paidToHelper with
  | some p => min p rmmgDomestic
  | none => familyBenefit

/-- Source: DL 503/1999 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Payment starts in the month after the request
(year, month), with effects from the start of the assistance. -/
def thirdPersonFirstPaymentMonth (request : Date) : Nat × Nat :=
  if request.m = 12 then (request.y + 1, 1) else (request.y, request.m + 1)

/-- Source: DL 503/1999 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Payment ceases at the end of
the month of the fact that extinguishes the right: the last day covered. -/
def thirdPersonPaymentEnd (extinguishingFact : Date) : Date :=
  ⟨extinguishingFact.y, extinguishingFact.m,
    Date.daysInMonth extinguishingFact.y extinguishingFact.m⟩

/-- Source: DL 503/1999 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Suspended during hospital stays over 30
consecutive days that cost the worker nothing; n.º 1 requires a request with certificate and helper declaration. -/
def thirdPersonPayable (requestWithDocuments : Bool) (hospitalDays : Nat) (stayCostsWorker : Bool) : Bool :=
  requestWithDocuments && !(decide (30 < hospitalDays) && !stayCostsWorker)

/-! ## Art. 19 — Faltas ao serviço (acidente) -/

/-- Source: DL 503/1999 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Absences are justified within five business
days of the first day of absence, or from the end of a duly proven impediment (n.º 3). -/
def accidentAbsenceJustificationDeadline (holiday : Date → Bool) (firstAbsence : Date)
    (impedimentEnd : Option Date) (impedimentProven : Bool) : Date :=
  addBusinessDays holiday (afterImpediment firstAbsence impedimentEnd impedimentProven) 5

/-- Required document for justifying accident absences. -/
inductive JustDoc
  | doctorDeclaration    -- a)
  | followUpBulletin     -- b) art. 12
  deriving DecidableEq, Repr

/-- Source: DL 503/1999 [decreto] art. 19 n.º 2 a) (vigor 1900-01-01). A doctor's declaration suffices when the care
does not cause incapacity over three days; otherwise the follow-up bulletin (b). -/
def accidentJustificationDocument (incapacityDays : Nat) : JustDoc :=
  if incapacityDays ≤ 3 then .doctorDeclaration else .followUpBulletin

/-- Source: DL 503/1999 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Absence over 90 consecutive days: the employer
must refer the victim to a junta médica. -/
def juntaReferralRequired (consecutiveAbsenceDays : Nat) : Bool := decide (90 < consecutiveAbsenceDays)

/-- The text calls the n.º 6 court-act absences "justificadas", without loss of rights, and not
"exercício efectivo de funções"; the effect counted here is the same.

Source: DL 503/1999 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Absences from temporary absolute
incapacity count as effective service with no loss of rights; n.º 5 also exams, treatment,
prostheses, the time until qualification and between request and recognition of a relapse; n.º 6
court acts, if proven. -/
def countsAsEffectiveService (fromAbsoluteTemporaryIncapacity examsOrTreatment beforeQualification
    pendingRelapse courtAct proven : Bool) : Bool :=
  fromAbsoluteTemporaryIncapacity || beforeQualification || pendingRelapse ||
    ((examsOrTreatment || courtAct) && proven)

/-! ## Art. 20 — Alta -/

/-- Source: DL 503/1999 [decreto] art. 20 n.º 1 (vigor 1900-01-01). After discharge the worker returns on the next
business day, unless an absolute permanent incapacity was recognised (absences justified until the CGA junta). -/
def returnDate (holiday : Date → Bool) (discharge : Date) (absolutePermanent : Bool) : Option Date :=
  if absolutePermanent then none else some (addBusinessDays holiday discharge 1)

/-- Source: DL 503/1999 [decreto] art. 20 n.º 2 (vigor 1900-01-01). On request after the attending doctor's
discharge, the art. 21 junta must meet within 15 business days; n.º 3 the decision is notified to the employer
within two business days. -/
def juntaAfterDischargeDeadline (holiday : Date → Bool) (request : Date) : Date :=
  addBusinessDays holiday request 15

/-- Source: DL 503/1999 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Notification of the junta decision to the
employer within two business days (to the worker on the same day). -/
def juntaDecisionEmployerNotice (holiday : Date → Bool) (decision : Date) : Date :=
  addBusinessDays holiday decision 2

/-- Source: DL 503/1999 [decreto] art. 20 n.º 4 (vigor 1900-01-01). After discharge, an absence over 30 consecutive
days requires examination by the occupational doctor. -/
def occupationalDoctorExamRequired (absenceDays : Nat) : Bool := decide (30 < absenceDays)

/-- More than `limit` months, for a time given as whole months and the days beyond them. -/
def moreThanMonths (limit months days : Nat) : Bool :=
  decide (limit < months) || (months == limit && decide (0 < days))

/-- Source: DL 503/1999 [decreto] art. 20 n.º 5 (vigor 1900-01-01). The employer must inform the CGA
when a permanent incapacity is recognised or the temporary incapacity lasted over 36 months,
continuous or not (`temporaryDays`: days beyond the whole months). -/
def mustInformCga (permanentRecognised : Bool) (temporaryMonths temporaryDays : Nat) : Bool :=
  permanentRecognised || moreThanMonths 36 temporaryMonths temporaryDays

/-- Thirty-six months to the day do not count; twenty days more do. -/
example : mustInformCga false 36 0 = false ∧ mustInformCga false 36 20 = true := by
  decide +kernel

/-- Source: DL 503/1999 [decreto] art. 20 n.º 6 (vigor 1900-01-01). Without a recognised permanent incapacity the
worker may ask the CGA for a junta within 90 consecutive days of discharge. -/
def cgaJuntaRequestDeadline (permanentRecognised : Bool) (discharge : Date) : Option Date :=
  if permanentRecognised then none else some (passaFimNoServico (discharge.addDays 90))

/-- Discharged on 2 March 2026: the 90th day is Sunday, 31 May. -/
example : cgaJuntaRequestDeadline false ⟨2026, 3, 2⟩ = some ⟨2026, 6, 1⟩ := by decide +kernel

/-! ## Art. 21 and 22 — Junta médica (ADSE) and junta de recurso -/

/-- Source: DL 503/1999 [decreto] art. 21 n.º 1 (vigor 2019-06-29). Two ADSE doctors and the
victim's one, whose seat is lost if none was named within 10 business days of notice of the date
(n.º 5). Size of the panel on the day `hoje`, the seat open while the days run. -/
def adseJuntaSize (holiday : Date → Bool) (notice : Date) (victimNamed : Option Date)
    (hoje : Date) : Nat :=
  if emFalta (addBusinessDays holiday notice 10) hoje victimNamed then 2 else 3

/-- Notice on 2 March 2026: the tenth business day is the 16th. -/
example : [16, 17].map (fun d => adseJuntaSize noHolidays ⟨2026, 3, 2⟩ none ⟨2026, 3, d⟩) =
    [3, 2] := by decide +kernel

/-- Source: DL 503/1999 [decreto] art. 21 n.º 8 (vigor 2019-06-29). The absence of the victim's doctor does not
postpone the junta, save in duly proven exceptional cases. -/
def juntaPostponed (victimDoctorAbsent exceptionalProven : Bool) : Bool :=
  victimDoctorAbsent && exceptionalProven

/-- Source: DL 503/1999 [decreto] art. 22 n.º 1 (vigor 2018-05-16). Appeal junta: grounded request with a medical
opinion within 10 business days of notice of the junta decision. -/
def adseAppealOnTime (holiday : Date → Bool) (notice request : Date) (withMedicalOpinion : Bool) : Bool :=
  withMedicalOpinion && onTime (addBusinessDays holiday notice 10) request

/-- Source: DL 503/1999 [decreto] art. 22 n.º 2 (vigor 2018-05-16). The appeal panel has different doctors, except
the victim's doctor (doctors as ids; ADSE members first). -/
def appealPanelValid (initialAdse appealAdse : List Nat) : Bool :=
  appealAdse.length == 2 && decide appealAdse.Nodup &&
    appealAdse.all (fun d => !initialAdse.contains d)

/-- The same doctor twice is not two doctors. -/
example : appealPanelValid [1, 2] [5, 5] = false ∧ appealPanelValid [1, 2] [5, 6] = true := by
  decide

/-- Source: DL 503/1999 [decreto] art. 22 n.º 4 (vigor 2018-05-16). The junta whose decision is appealed gives the
file information within two business days of the request; n.º 5 absences until notice of a return decision are
justified. -/
def appealInfoDeadline (holiday : Date → Bool) (request : Date) : Date :=
  addBusinessDays holiday request 2

/-- Source: DL 503/1999 [decreto] art. 22 n.º 5 (vigor 2018-05-16). If the appeal junta declares
the victim fit to return, absences up to the notification of that decision are justified (`none`:
not yet notified). `false` says only that this n.º does not justify the absence. -/
def appealReturnAbsenceJustified (declaredFit : Bool) (absence : Date)
    (notification : Option Date) : Bool :=
  declaredFit && notification.all fun n => decide (absence ≤ n)

/-! ## Art. 24 — Recidiva, agravamento e recaída -/

/-- Source: DL 503/1999 [decreto] art. 24 n.º 1 (vigor 1900-01-01). A relapse after discharge and
within 10 years of it allows a request, with medical opinion, for the art. 21 junta.

Source: DL 503/1999 [decreto] art. 29 n.º 2 (vigor 1900-01-01). No 10-year limit for an evolutive
occupational disease. -/
def relapseRequestAdmissible (evolutiveDisease : Bool) (discharge relapse : Date)
    (withMedicalOpinion : Bool) : Bool :=
  withMedicalOpinion && decide (discharge ≤ relapse) &&
    (evolutiveDisease || onTime (addYears discharge 10) relapse)

/-- Discharge on 10 March 2016: the day before is no relapse, the tenth anniversary still is in
time, and the next day only for an evolutive disease. -/
example : relapseRequestAdmissible false ⟨2016, 3, 10⟩ ⟨2016, 3, 9⟩ true = false ∧
    relapseRequestAdmissible false ⟨2016, 3, 10⟩ ⟨2026, 3, 10⟩ true = true ∧
    relapseRequestAdmissible false ⟨2016, 3, 10⟩ ⟨2026, 3, 11⟩ true = false ∧
    relapseRequestAdmissible true ⟨2016, 3, 10⟩ ⟨2026, 3, 11⟩ true = true := by decide +kernel

/-! ## Art. 27 — Participação da doença profissional -/

/-- Source: DL 503/1999 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Doctors report presumed occupational diseases
to the Centro Nacional within eight business days of the diagnosis. -/
def doctorDiseaseReportDeadline (holiday : Date → Bool) (diagnosis : Date) : Date :=
  addBusinessDays holiday diagnosis 8

/-- Source: DL 503/1999 [decreto] art. 27 n.º 2 (vigor 1900-01-01). The worker hands a copy (or medical
certificate) to the superior within two business days of the report or document. -/
def workerDiseaseCopyDeadline (holiday : Date → Bool) (document : Date) : Date :=
  addBusinessDays holiday document 2

/-! ## Art. 30 — Faltas por doença profissional -/

/-- Source: DL 503/1999 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Proof within five business days of the first
day of absence; n.º 1 applies art. 19 n.º 3 (impediment). -/
def diseaseAbsenceProofDeadline (holiday : Date → Bool) (firstAbsence : Date)
    (impedimentEnd : Option Date) (impedimentProven : Bool) : Date :=
  accidentAbsenceJustificationDeadline holiday firstAbsence impedimentEnd impedimentProven

/-- A spell of absence: days since the previous spell (net of holidays) and its length in days. -/
structure Spell where
  gap : Nat
  len : Nat
  deriving Repr

/-- Source: DL 503/1999 [decreto] art. 30 n.º 9 (vigor 1900-01-01). Running count for the n.º 7 limit: a gap over
30 days (holidays excluded) restarts the count. -/
def count18 (spells : List Spell) : Nat :=
  spells.foldl (fun acc s => if 30 < s.gap then s.len else acc + s.len) 0

/-- Total days of temporary incapacity, continuous or not (n.º 10). -/
def totalDays (spells : List Spell) : Nat := spells.foldl (fun acc s => acc + s.len) 0

/-- Source: DL 503/1999 [decreto] art. 30 n.º 7 (vigor 1900-01-01). Over 18 months of counted absence (from the
start of the current chain) the employer refers the worker to the art. 21 junta. -/
def diseaseJuntaRequired (chainStart : Date) (spells : List Spell) : Bool :=
  decide ((addMonths chainStart 18).toDays - chainStart.toDays < count18 spells)

/-- Source: DL 503/1999 [decreto] art. 30 n.º 10 (vigor 1900-01-01). Over 36 months of temporary
incapacity, continuous or not, the employer informs the CGA (`days`: days beyond the whole
months). -/
def diseaseCgaRequired (months days : Nat) : Bool := moreThanMonths 36 months days

/-- Thirty-six months to the day do not count; twenty days more do. -/
example : diseaseCgaRequired 36 0 = false ∧ diseaseCgaRequired 36 20 = true := by
  decide +kernel

/-- Source: DL 503/1999 [decreto] art. 30 n.º 11 (vigor 1900-01-01). If the Centro Nacional
proposes no permanent incapacity, the worker may ask the CGA for a junta within 90 consecutive days
of the art. 28 n.º 1 a) communication; `none` when one was proposed. -/
def diseaseCgaJuntaDeadline (permanentProposed : Bool) (communication : Date) : Option Date :=
  if permanentProposed then none else some (passaFimNoServico (communication.addDays 90))

/-- Communication on 2 March 2026: the 90th day is Sunday, 31 May. -/
example : diseaseCgaJuntaDeadline false ⟨2026, 3, 2⟩ = some ⟨2026, 6, 1⟩ := by decide +kernel

theorem count18_le_total_aux (spells : List Spell) (a b : Nat) (h : a ≤ b) :
    spells.foldl (fun acc s => if 30 < s.gap then s.len else acc + s.len) a ≤
      spells.foldl (fun acc s => acc + s.len) b := by
  induction spells generalizing a b with
  | nil => simpa using h
  | cons s t ih =>
    simp only [List.foldl]
    apply ih
    split <;> omega

/-- The n.º 7 count, with restarts, never exceeds the n.º 10 total. -/
theorem count18_le_total (spells : List Spell) : count18 spells ≤ totalDays spells :=
  count18_le_total_aux spells 0 0 (Nat.le_refl 0)

/-- A gap of exactly 30 days keeps the count; 31 restarts it. -/
example : count18 [⟨0, 100⟩, ⟨30, 100⟩] = 200 ∧ count18 [⟨0, 100⟩, ⟨31, 100⟩] = 100 := by decide

/-! ## Art. 36 and 37 — Subsídios -/

/-- Source: DL 503/1999 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Housing adaptation subsidy, if the CGA junta
fixed an absolute permanent incapacity and recognised the need: the expenses up to 12 × the highest RMMG (n.º 2). -/
def housingSubsidy (absolutePermanent needRecognised : Bool) (expenses rmmgHighest : Cents) : Cents :=
  if absolutePermanent && needRecognised then min expenses (12 * rmmgHighest) else 0

/-- Source: DL 503/1999 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Paid by the CGA within 30 days
of the proof; not said to be consecutive, so working days (art. 53; CPA art. 87 c)). -/
def housingSubsidyPaymentDeadline (proof : Date) : Date := fimDiasUteis proof 30

/-- Proof on 2 March 2026: 30 working days, Good Friday left out, end on 14 April. -/
example : housingSubsidyPaymentDeadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 14⟩ := by decide +kernel

/-- Source: DL 503/1999 [decreto] art. 37 (vigor 1900-01-01). High permanent incapacity subsidy, lump sum: IPA, or
IPP with degree ≥ 70 %, gives 12 × RMMG × degree. Result in cents × 10⁵ (degree in milli-percent). -/
def highIncapacitySubsidy (absolute : Bool) (degree : Int) (rmmg : Cents) : Int :=
  if absolute || 70000 ≤ degree then 12 * rmmg * degree else 0

/-- Cliff at 70 %: just below, nothing; at 70 %, 8,4 × RMMG. -/
theorem elevada_cliff (rmmg : Cents) :
    highIncapacitySubsidy false 69999 rmmg = 0 ∧
      highIncapacitySubsidy false 70000 rmmg = 84 * rmmg * 10000 := by
  simp [highIncapacitySubsidy]
  omega

/-- The subsidy grows with the degree. -/
theorem elevada_mono (rmmg : Int) (hr : 0 ≤ rmmg) (d g : Int) (hg : 0 ≤ g) (h : g ≤ d) (b : Bool) :
    highIncapacitySubsidy b g rmmg ≤ highIncapacitySubsidy b d rmmg := by
  have h12 : (0 : Int) ≤ 12 * rmmg := Int.mul_nonneg (by decide) hr
  have hm : 12 * rmmg * g ≤ 12 * rmmg * d := Int.mul_le_mul_of_nonneg_left h h12
  have h0 : 0 ≤ 12 * rmmg * g := Int.mul_nonneg h12 hg
  unfold highIncapacitySubsidy
  by_cases hb : b = true
  · simp [hb, hm]
  · by_cases h1 : (70000 : Int) ≤ g
    · have h2 : (70000 : Int) ≤ d := by omega
      simp [hb, h1, h2, hm]
    · by_cases h2 : (70000 : Int) ≤ d
      · simp [hb, h1, h2]; omega
      · simp [hb, h1, h2]

/-! ## Art. 38 and 39 — Juntas médicas da CGA -/

/-- Members of a CGA junta. -/
inductive Member
  | cgaDoctor        -- presides
  | forensicExpert   -- perito médico-legal
  | militaryDoctor   -- n.º 6
  | centroNacional   -- doctor of the Centro Nacional
  | victimsDoctor
  | cgaSubstitute    -- n.º 2
  deriving DecidableEq, Repr

/-- Source: DL 503/1999 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Composition: accident a) CGA doctor, forensic
expert (replaced where possible by a military doctor for military victims, n.º 6), victim's doctor; disease b) CGA
doctor, Centro Nacional doctor, patient's doctor; a doctor not named within 10 business days of notice (n.º 2) is
replaced by one designated by the CGA. -/
def cgaJunta (isAccident military militaryDoctorPossible victimDoctorReplaced : Bool) :
    List Member :=
  let second := if isAccident then
      (if military && militaryDoctorPossible then Member.militaryDoctor else Member.forensicExpert)
    else Member.centroNacional
  [.cgaDoctor, second, if victimDoctorReplaced then .cgaSubstitute else .victimsDoctor]

/-- Source: DL 503/1999 [decreto] art. 38 n.º 2 (vigor 1900-01-01). The CGA replaces the victim's
doctor if, on the day `hoje`, the 10 business days from notice of the junta date have passed and
none was named within them. -/
def victimDoctorReplaced (holiday : Date → Bool) (notice : Date) (named : Option Date)
    (hoje : Date) : Bool :=
  emFalta (addBusinessDays holiday notice 10) hoje named

/-- Notice on 2 March 2026: no replacement on the tenth business day, the 16th. -/
example : [16, 17].map (fun d => victimDoctorReplaced noHolidays ⟨2026, 3, 2⟩ none ⟨2026, 3, d⟩) =
    [false, true] := by decide +kernel

/-- Source: DL 503/1999 [decreto] art. 38 n.º 4 (vigor 1900-01-01). The fee of the victim's doctor borne by the CGA
is capped at a quarter of the highest RMMG (kept exact: 4 × payable ≤ RMMG, truncated to the cent). -/
def victimDoctorFee (claimed rmmgHighest : Cents) : Cents := min claimed (rmmgHighest / 4)

/-- Source: DL 503/1999 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Appeal to the CGA within 60 consecutive days of
notice of the junta decision, by grounded request. -/
def cgaAppealOnTime (notice request : Date) (grounded : Bool) : Bool :=
  grounded && onTime (passaFimNoServico (notice.addDays 60)) request

/-- Notice on 6 January 2026: the 60th day is Saturday, 7 March. -/
example : cgaAppealOnTime ⟨2026, 1, 6⟩ ⟨2026, 3, 9⟩ true = true ∧
    cgaAppealOnTime ⟨2026, 1, 6⟩ ⟨2026, 3, 10⟩ true = false := by decide +kernel

/-- Source: DL 503/1999 [decreto] art. 39 n.º 2 (vigor 1900-01-01). The appeal panel uses doctors different from the
initial one, except the victim's (ids of the non-victim members). -/
def cgaAppealPanelValid (initialOthers appealOthers : List Nat) : Bool :=
  appealOthers.length == 2 && decide appealOthers.Nodup &&
    appealOthers.all (fun d => !initialOthers.contains d)

example : cgaAppealPanelValid [1, 2] [5, 5] = false ∧
    cgaAppealPanelValid [1, 2] [5, 6] = true := by decide

/-! ## Art. 40 — Revisão -/

/-- Source: DL 503/1999 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Within 10 years of fixing, the
last day included: once per semester in the first two years, once a year afterwards. `already` =
revisions already made in the current period. -/
def revisionAllowed (fixing day : Date) (already : Nat) : Bool :=
  decide (fixing ≤ day) && decide (day ≤ addYears fixing 10) && already == 0

/-- Source: DL 503/1999 [decreto] art. 40 n.º 4 (vigor 1900-01-01). Evolutive occupational disease, worker request:
any time, except in the first two years only once at the end of each year. -/
def evolutiveRequestAllowed (fixing day : Date) (alreadyThisYear : Nat) (atYearEnd : Bool) : Bool :=
  decide (fixing ≤ day) &&
    (if day ≤ addYears fixing 2 then atYearEnd && alreadyThisYear == 0 else true)

/-- Fixed on 10 March 2016: the tenth anniversary is still within the 10 years. -/
example : revisionAllowed ⟨2016, 3, 10⟩ ⟨2026, 3, 10⟩ 0 = true ∧
    revisionAllowed ⟨2016, 3, 10⟩ ⟨2026, 3, 11⟩ 0 = false := by decide +kernel

/-- No revision before the benefits are fixed. -/
example : revisionAllowed ⟨2026, 3, 10⟩ ⟨2026, 3, 9⟩ 0 = false ∧
    evolutiveRequestAllowed ⟨2026, 3, 10⟩ ⟨2026, 3, 9⟩ 0 true = false := by decide +kernel

/-- The second anniversary is still within the first two years. -/
example : evolutiveRequestAllowed ⟨2024, 3, 11⟩ ⟨2026, 3, 11⟩ 1 true = false ∧
    evolutiveRequestAllowed ⟨2024, 3, 11⟩ ⟨2026, 3, 12⟩ 1 false = true := by decide +kernel

/-- Source: DL 503/1999 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Maximum revisions under n.º 3 in the first `y`
years (y ≤ 10): two a year for the first two years, one a year after. -/
def maxRevisions (y : Nat) : Nat := 2 * min y 2 + (min y 10 - min y 2)

/-- Source: DL 503/1999 [decreto] art. 40 n.º 4 (vigor 1900-01-01). Maximum worker requests for an evolutive disease
in the first two years: one per year. -/
def maxEvolutiveEarly (y : Nat) : Nat := min y 2

/-- In the first two years the evolutive-disease worker has half the n.º 3 revisions. -/
theorem evolutive_requests_fewer_early :
    maxEvolutiveEarly 2 = 2 ∧ maxRevisions 2 = 4 ∧ maxRevisions 10 = 12 := by decide

/-- Source: DL 503/1999 [decreto] art. 40 n.º 6 (vigor 1900-01-01). Unjustified absence from the junta suspends the
benefits from the 1st of the month after the first absence; the new exam is held within 30 consecutive days. -/
def suspensionStart (absence : Date) (unjustified : Bool) : Option (Nat × Nat) :=
  if unjustified then some (if absence.m = 12 then (absence.y + 1, 1) else (absence.y, absence.m + 1)) else none

/-- Source: DL 503/1999 [decreto] art. 40 n.º 6 (vigor 1900-01-01). Deadline for the new exam after a missed one. -/
def newExamDeadline (absence : Date) : Date := passaFimNoServico (absence.addDays 30)

/-- Missed on 5 March 2026: the 30th day is a Saturday. -/
example : newExamDeadline ⟨2026, 3, 5⟩ = ⟨2026, 4, 6⟩ := by decide +kernel

/-! ## Art. 41 — Acumulação -/

/-- Source: DL 503/1999 [decreto] art. 41 n.º 1 (vigor 2021-04-09). Periodic permanent-incapacity benefits cannot be
combined: a) IPA with pay for the same activity; b) partial incapacity under 30 % with the pay share matching the
degree; c) pay for an activity with exposure to the same risk that may increase the incapacity. -/
def accumulationForbidden (absolute : Bool) (degree : Int) (paySameActivity paySharePaid : Bool)
    (sameRiskActivityMayWorsen : Bool) : Bool :=
  (absolute && paySameActivity) || (!absolute && decide (degree < 30000) && paySharePaid) ||
    sameRiskActivityMayWorsen

/-- Source: DL 503/1999 [decreto] art. 41 n.º 2 (vigor 2021-04-09). Breach forfeits the periodic benefits for the
period of the activity. -/
def periodicPayable (benefit : Cents) (forbidden : Bool) : Cents := if forbidden then 0 else benefit

/-- Source: DL 503/1999 [decreto] art. 41 n.º 3 a) (vigor 2021-04-09). Life pensions for permanent incapacity of 30 %
or more may be combined with invalidity or old-age pensions (terms by portaria); b) death with survivor pension. -/
def combinableWithOldAgeOrInvalidity (degree : Int) : Bool := decide (30000 ≤ degree)

/-- Source: DL 503/1999 [decreto] art. 41 n.º 4 (vigor 2021-04-09). Capital indemnities are limited to the share of
the periodic benefit that would be payable under the accumulation rules. -/
def cappedCapital (capital payableShareCapital : Cents) : Cents := min capital payableShareCapital

/-- n.º 1 b) and n.º 3 a) split all partial degrees. -/
theorem accumulation_thresholds_partition (g : Int) :
    (decide (g < 30000) = true) ≠ (combinableWithOldAgeOrInvalidity g = true) := by
  simp [combinableWithOldAgeOrInvalidity]
  omega

/-! ## Art. 46 — Responsabilidade de terceiros -/

/-- Source: DL 503/1999 [decreto] art. 46 n.º 2 (vigor 2015-01-01). The right of recourse covers the amounts paid
(medical care, pay, pension, other pay-like benefits for the incapacity period) up to the amounts actually paid. -/
def recourseAmount (medical pay pension other : Cents) : Cents := medical + pay + pension + other

/-- Source: DL 503/1999 [decreto] art. 46 n.º 5 (vigor 2015-01-01). Future patrimonial damages in a third-party
indemnity: the stated value, or two thirds of the indemnity if not stated. In thirds of a cent. -/
def futureDamages3 (indemnity : Cents) (stated : Option Cents) : Int :=
  match stated with
  | some v => 3 * v
  | none => 2 * indemnity

/-- Source: DL 503/1999 [decreto] art. 46 n.º 6 (vigor 2015-01-01). When both CGA and general social security paid,
the CGA deducts the share of future damages in proportion of its benefits to the total. Result as a fraction
(numerator, denominator) in thirds of a cent. -/
def sharedDeduction (fd3 cga ss : Int) : Int × Int := (fd3 * cga, cga + ss)

/-- Source: DL 503/1999 [decreto] art. 46 n.º 4 (vigor 2015-01-01). Benefits are withheld until they exhaust the
deductible amount: the amount payable for an instalment given what is still to exhaust (in thirds of a cent). -/
def payableAfterIndemnity (instalment3 remaining3 : Int) : Int :=
  if instalment3 ≤ remaining3 then 0 else instalment3 - max remaining3 0

/-- The n.º 6 share never exceeds the full n.º 4 deduction. -/
theorem deduction_shared_le_full (fd3 cga ss : Int) (hf : 0 ≤ fd3) (hs : 0 ≤ ss) :
    (sharedDeduction fd3 cga ss).1 ≤ fd3 * (sharedDeduction fd3 cga ss).2 := by
  simp only [sharedDeduction]
  exact Int.mul_le_mul_of_nonneg_left (by omega) hf

/-! ## Art. 48 — Acção para reconhecimento do direito -/

/-- Source: DL 503/1999 [decreto] art. 48 n.º 1 (vigor 1900-01-01). One year to sue, counted from notification of an
express act or from the formation of a tacit refusal (n.º 3). -/
def actionDeadline (trigger : Date) : Date := Prazos.passaFimEmJuizo (addYears trigger 1)

/-- The year ends on 5 August 2025, in the judicial holidays, or on 25 April 2025, a holiday. -/
example : actionDeadline ⟨2024, 8, 5⟩ = ⟨2025, 9, 1⟩ ∧
    actionDeadline ⟨2024, 4, 25⟩ = ⟨2025, 4, 26⟩ := by decide +kernel

/-- Source: DL 503/1999 [decreto] art. 48 n.º 2 (vigor 1900-01-01). The claimant is exempt from costs and gets an
official defender unless they have their own lawyer. -/
def officialDefender (hasOwnLawyer : Bool) : Bool := !hasOwnLawyer

/-! ## Art. 50 — Serviços de segurança e saúde no trabalho -/

/-- Source: DL 503/1999 [decreto] art. 50 n.º 1 d) (vigor 1900-01-01). The SST services must report on accidents in
service that caused an absence of more than three business days. -/
def sstReportRequired (absenceBusinessDays : Nat) : Bool := decide (3 < absenceBusinessDays)

/-- Finding (depends on the reading): with "incapacidade" as any incapacity in calendar days, an
accident with 10 days of temporary partial incapacity (no absence), or a 4-calendar-day absence over
a weekend (2 business days), falls under art. 9 n.º 4 but not art. 50 n.º 1 d). -/
theorem report_duty_mismatch :
    (art9ReportContemplated .accident 10 = true ∧ sstReportRequired 0 = false) ∧
      (art9ReportContemplated .accident 4 = true ∧ sstReportRequired 2 = false) := by decide

/-! ## Art. 52 — Prescrição -/

/-- Source: DL 503/1999 [decreto] art. 52 n.º 1 (vigor 1900-01-01). CGA benefits prescribe five
years after falling due; n.º 2 the period does not run before the beneficiary is notified of the
fixing. The end passes as in `passaFimNoServico`. -/
def prescribed (due : Date) (notified : Option Date) (today : Date) : Bool :=
  match notified with
  | none => false
  | some n => decide (passaFimNoServico (addYears (if due ≤ n then n else due) 5) < today)

/-- Without notification nothing prescribes. -/
theorem not_prescribed_without_notice (due today : Date) : prescribed due none today = false := rfl

/-- The five years end on Saturday, 7 March 2026, or on Sunday, 8 March: Monday is still in time. -/
example : [7, 8].map (fun d => [9, 10].map (fun h =>
    prescribed ⟨2021, 3, d⟩ (some ⟨2021, 3, d⟩) ⟨2026, 3, h⟩)) =
      [[false, true], [false, true]] := by
  decide +kernel

end Law.Acts.DL_503_1999.P007
