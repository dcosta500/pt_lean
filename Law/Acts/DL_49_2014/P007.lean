import Law.Common

/-!
# DL 49/2014 (organização e funcionamento dos tribunais judiciais), batch 007

## Articles formalized
* 20.º: substitution of the administrador judiciário: when it is allowed (absence / impediment expected to last
  more than 60 days, or vacancy), when it ends (titular returns; 90 days after the vacancy unless an appointment
  procedure is under way; at any time by decision of the president or on the substitute's granted request), and
  the counting of the substitution period as service time (n.º 5).
* 21.º: renewal of the comissão de serviço (same length, conditions), communication at least 30 days before the
  end, activity report at least 60 days before the end, gestão corrente by the outgoing administrator for at most
  90 days.
* 22.º: cessation by reasoned decision (with prior opinion and hearing) and at the administrator's request
  (at least 60 days ahead, deemed granted 30 days after submission).
* 25.º: representation allowance of 10 % of the base remuneration.
* 26.º n.º 1: mandate of the representatives of art. 109.º n.º 2 d)-j) of Lei 62/2013: at most three years, one
  renewal for an equal period. (n.º 2, election rules left to the comarca regulation, is organisational.)
* 50.º: delivery of archived files within 48 hours, immediately for prisoners' or urgent files.
* 53.º: days of urgent turn service (Saturdays, holidays falling on a Monday, second day of consecutive holidays);
  organisation after hearing the magistrates and, whenever possible, 60 days in advance.
* 54.º: holiday turn maps approved at least 60 days before the start of the holiday period, after hearing.
* 59.º: two court officials per turn day unless the DGAJ fixes a higher number; rotation groups for at most four
  months a year; substitution by the next in the order of designation; 60-day advance designation when possible.
* 61.º: turn hours on Saturdays / holidays: 9h-13h, or weekday office hours by deliberation of the conselho de
  gestão; weekday office hours always in Lisboa and Porto; ongoing service is completed.
* 62.º: travel expenses when the turn forces a detour of more than 50 km.

## Modelling choices and readings
* Days are day numbers (`Nat`). "Até N dias antes do termo" / "antecedência mínima de N dias" is read as
  `act + N ≤ term`. Months (art. 59 n.º 4) and years (art. 26) are counted as whole units.
* 21 n.º 1: «a qual deve ser comunicada ao interessado até 30 dias antes do seu termo»: grammatically «a qual»
  may refer to the Ministry's concordância or to the renewal; either way it is the renewal decision that must reach
  the administrator 30 days before the end. Modelled as one communication date.
* Judgement facts ("ponderando ... os resultados obtidos", "sempre que possível", "volume ou complexidade do
  serviço o justifique") are `Bool` inputs.
* 25: 10 % is `Rate` 10000 (milli-percent); amounts in `Cents`, floor division.
* 59 n.º 3 counts officials "por cada dia de turno organizado nos termos do n.º 2 do artigo anterior"; whether a
  day is such a day is an input (art. 58 not read).
* 61: hours are minutes from midnight; the weekday office hours of the secretarias are a parameter.
* 62: the expense amount follows the Regulamento das Custas Processuais (not read): only entitlement is modelled.

## Findings
None.

## Notes (not findings)
* `vacancy_substitution_unbounded_while_procedure`: art. 20 n.º 3 caps a vacancy substitution at 90 days only when
  no appointment procedure is under way; while one is, the substitution has no time limit (n.º 4 still allows ending
  it at any time). A policy choice.
* `gestao_corrente_gap`: art. 21 n.º 3-4 give gestão corrente "até à nomeação de novo titular" but for at most 90
  days; if no one is appointed by then, art. 21 says nothing. The resulting vacancy falls under art. 20 n.º 1
  (substitution "em caso de vacatura do lugar"), so this is not a gap in the act.
* `request_deemed_granted_before_cessation`: under art. 22 n.º 2 the tacit grant (day 30) always comes at least 30
  days before the earliest cessation date (day 60).
* `max_mandate_six_years`: art. 26 n.º 1 caps total tenure at six years.
* `lisbon_porto_ignores_council`: in Lisboa and Porto (art. 61 n.º 3) the council deliberation of n.º 2 is
  irrelevant; the 9h-13h default never applies there.
* `exactly_fifty_km_no_refund`: art. 62 requires a detour "superior a 50 km"; exactly 50 km gives nothing.

## Left out
Art. 17 (remuneration referred to in art. 20 n.º 5), Lei 62/2013 arts. 36, 104, 107 and 109 (only referred to),
art. 55 (turn rules referred to in art. 54 n.º 4), art. 58 and the Regulamento das Custas Processuais.
-/

namespace Law.Acts.DL_49_2014.P007

open Law

/-! ## Article 20.º — substitution of the administrador judiciário -/

/-- Why the post is not held by its titular. -/
inductive SubstGround where
  | absenceOrImpediment (expectedDays : Nat)
  | vacancy
  deriving DecidableEq, Repr

/-- Source: DL 49/2014 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Substitution is allowed for an absence or
impediment expected to last more than 60 days, or for a vacancy. -/
def substitutionAllowed : SubstGround → Bool
  | .absenceOrImpediment d => d > 60
  | .vacancy => true

/-- State of a running substitution on a given day `t`. -/
structure SubstState where
  ground : SubstGround
  /-- Day the vacancy occurred (only relevant for `.vacancy`). -/
  vacancyDay : Nat
  /-- The titular has resumed functions by day `t`. -/
  titularResumed : Bool
  /-- A procedure for appointing a new titular is under way on day `t`. -/
  appointmentProcedureOngoing : Bool
  /-- The president of the court has decided to end the substitution. -/
  presidentEnds : Bool
  /-- The substitute asked to end it and the request was granted. -/
  substituteRequestGranted : Bool

/-- Source: DL 49/2014 [decreto] art. 20 n.º 3, n.º 4 (vigor 1900-01-01). The substitution has ended by day `t`:
the titular resumed, or 90 days have passed since the vacancy and no appointment procedure is under way, or the
president ended it, or the substitute's request was granted. -/
def substitutionEnded (s : SubstState) (t : Nat) : Bool :=
  s.titularResumed
  || (s.ground == .vacancy && decide (s.vacancyDay + 90 ≤ t) && !s.appointmentProcedureOngoing)
  || s.presidentEnds || s.substituteRequestGranted

/-- Service time credited to the substitute (in days), counted both in the post previously held and in the post of
origin. -/
structure ServiceCredit where
  previousPost : Nat
  postOfOrigin : Nat
  deriving DecidableEq, Repr

/-- Source: DL 49/2014 [decreto] art. 20 n.º 5 (vigor 1900-01-01). The substitution period counts, for all legal
purposes, as service in the post previously held and in the post of origin. -/
def creditSubstitution (c : ServiceCredit) (substDays : Nat) : ServiceCredit :=
  { previousPost := c.previousPost + substDays, postOfOrigin := c.postOfOrigin + substDays }

/-- An absence expected to last exactly 60 days does not allow a substitution. -/
theorem sixty_days_not_enough : substitutionAllowed (.absenceOrImpediment 60) = false := by decide

/-- A vacancy substitution never ends by lapse of time while an appointment procedure is under way. -/
theorem vacancy_substitution_unbounded_while_procedure (s : SubstState) (t : Nat)
    (hv : s.ground = .vacancy) (hr : s.titularResumed = false) (hp : s.appointmentProcedureOngoing = true)
    (hpe : s.presidentEnds = false) (hsr : s.substituteRequestGranted = false) :
    substitutionEnded s t = false := by
  simp [substitutionEnded, hv, hr, hp, hpe, hsr]

/-- Without a procedure, a vacancy substitution has ended once 90 days have passed. -/
theorem vacancy_substitution_ends_at_90 (s : SubstState) (t : Nat)
    (hv : s.ground = .vacancy) (hp : s.appointmentProcedureOngoing = false) (ht : s.vacancyDay + 90 ≤ t) :
    substitutionEnded s t = true := by
  simp [substitutionEnded, hv, hp, ht]

/-! ## Article 21.º — renewal and gestão corrente -/

/-- Facts about a proposed renewal of the comissão de serviço. -/
structure RenewalCase where
  /-- Last day of the current comissão. -/
  term : Nat
  /-- Length of the current comissão (days). -/
  length : Nat
  /-- The president decides to renew, weighing the powers exercised and the results in the comarca. -/
  presidentDecides : Bool
  /-- The coordinating Ministério Público magistrate was heard. -/
  mpHeard : Bool
  /-- The competent Ministry of Justice service agreed. -/
  ministryAgrees : Bool
  /-- Day the renewal / agreement was communicated to the administrator. -/
  communicatedOn : Nat

/-- Source: DL 49/2014 [decreto] art. 21 n.º 1 (vigor 1900-01-01). The renewal is valid when decided by the
president, after hearing the MP coordinator, with the Ministry's agreement, communicated to the administrator at
least 30 days before the end of the comissão. -/
def renewalValid (r : RenewalCase) : Bool :=
  r.presidentDecides && r.mpHeard && r.ministryAgrees && decide (r.communicatedOn + 30 ≤ r.term)

/-- Source: DL 49/2014 [decreto] art. 21 n.º 1 (vigor 1900-01-01). A renewal is "por igual período": the new
comissão has the same length and ends that many days after the current one. -/
def renewedTerm (r : RenewalCase) : Nat := r.term + r.length

/-- Source: DL 49/2014 [decreto] art. 21 n.º 2 (vigor 1900-01-01). The activity report must be sent to the
president, the MP coordinator and the Ministry at least 60 days before the end of the comissão. -/
def reportTimely (term sentOn : Nat) : Bool := decide (sentOn + 60 ≤ term)

/-- Source: DL 49/2014 [decreto] art. 21 n.º 3, n.º 4 (vigor 1900-01-01). After a non-renewal ending on day
`term`, the outgoing administrator holds gestão corrente on day `t` until a new titular is appointed, for at most
90 days. -/
def inGestaoCorrente (term : Nat) (appointedOn : Option Nat) (t : Nat) : Bool :=
  decide (term < t) && decide (t ≤ term + 90) &&
    (match appointedOn with
     | none => true
     | some a => decide (t < a))

/-- Without any appointment, gestão corrente ends after 90 days; art. 20 n.º 1 (vacancy) then applies. -/
theorem gestao_corrente_gap (term : Nat) : inGestaoCorrente term none (term + 91) = false := by
  simp [inGestaoCorrente]

/-- The report deadline (60 days) is stricter than the communication deadline (30 days). -/
theorem report_deadline_before_communication (term d : Nat) (h : reportTimely term d = true) :
    d + 30 ≤ term := by
  simp [reportTimely] at h; omega

/-! ## Article 22.º — cessation of the comissão de serviço -/

/-- Source: DL 49/2014 [decreto] art. 22 n.º 1 (vigor 1900-01-01). The president may end the comissão at any time
by a reasoned decision, after the MP coordinator's opinion and without prejudice to the administrator's prior
hearing. -/
def terminationByPresidentValid (reasoned mpOpinion priorHearing : Bool) : Bool :=
  reasoned && mpOpinion && priorHearing

/-- Source: DL 49/2014 [decreto] art. 22 n.º 2 (vigor 1900-01-01). A request to end the comissão must be lodged at
least 60 days before the requested cessation date. -/
def requestTimely (submittedOn cessationOn : Nat) : Bool := decide (submittedOn + 60 ≤ cessationOn)

/-- Source: DL 49/2014 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Without an express decision, the request is
deemed granted 30 days after submission. -/
def requestGranted (submittedOn : Nat) (expressDecision : Option Bool) (t : Nat) : Bool :=
  match expressDecision with
  | some b => b
  | none => decide (submittedOn + 30 ≤ t)

/-- The tacit grant always comes at least 30 days before the earliest admissible cessation date. -/
theorem request_deemed_granted_before_cessation (s c : Nat) (h : requestTimely s c = true) :
    requestGranted s none (c - 30) = true := by
  simp [requestTimely, requestGranted] at *; omega

/-! ## Article 25.º — representation allowance -/

/-- Source: DL 49/2014 [decreto] art. 25 (vigor 1900-01-01). 10 % (milli-percent). -/
def representationRate : Rate := 10000

/-- Source: DL 49/2014 [decreto] art. 25 (vigor 1900-01-01). The court president and the MP coordinator receive,
for their management functions, an allowance of 10 % of their base remuneration. -/
def representationAllowance (isPresidentOrMpCoordinator : Bool) (base : Cents) : Cents :=
  if isPresidentOrMpCoordinator then scaled base representationRate / 100000 else 0

theorem allowance_le_tenth (base : Cents) (h : 0 ≤ base) (b : Bool) :
    representationAllowance b base * 10 ≤ base := by
  unfold representationAllowance scaled representationRate
  cases b
  · simpa using h
  · show base * 10000 / 100000 * 10 ≤ base
    unfold Cents at *
    omega

/-! ## Article 26.º — mandate of the representatives -/

/-- Source: DL 49/2014 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Representatives of art. 109.º n.º 2 d) to j)
of Lei 62/2013 covered by the mandate limit. -/
def coveredAlinea (c : Char) : Bool := 'd' ≤ c && c ≤ 'j'

/-- Source: DL 49/2014 [decreto] art. 26 n.º 1 (vigor 1900-01-01). A mandate of at most three years from the
election or designation, renewable once for an equal period. -/
def mandateValid (yearsPerMandate renewals : Nat) : Bool :=
  decide (yearsPerMandate ≤ 3) && decide (renewals ≤ 1)

/-- Source: DL 49/2014 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Total tenure (renewal "por igual período"). -/
def totalTenure (yearsPerMandate renewals : Nat) : Nat := yearsPerMandate * (renewals + 1)

theorem max_mandate_six_years (y r : Nat) (h : mandateValid y r = true) : totalTenure y r ≤ 6 := by
  simp [mandateValid, totalTenure] at *
  have : y * (r + 1) ≤ 3 * 2 := Nat.mul_le_mul h.1 (by omega)
  omega

/-! ## Article 50.º — archived files -/

/-- Source: DL 49/2014 [decreto] art. 50 n.º 1, n.º 2 (vigor 1900-01-01). Hours allowed to deliver a requested
archived file: 48 hours, or immediately (0) when it is to join a file on prisoners or any urgent file. -/
def archiveDeliveryHours (forPrisonersOrUrgent : Bool) : Nat :=
  if forPrisonersOrUrgent then 0 else 48

/-! ## Articles 53.º, 54.º — turns -/

/-- A calendar day, as relevant for the turn rules. -/
structure TurnDay where
  isSaturday : Bool
  isMonday : Bool
  isHoliday : Bool
  /-- Second day of two consecutive holidays. -/
  isSecondConsecutiveHoliday : Bool

/-- Source: DL 49/2014 [decreto] art. 53 n.º 1 (vigor 1900-01-01). Days on which urgent service is done in turn:
Saturdays, holidays falling on a Monday, and the second day of consecutive holidays. -/
def isTurnDay (d : TurnDay) : Bool :=
  d.isSaturday || (d.isHoliday && d.isMonday) || d.isSecondConsecutiveHoliday

/-- Source: DL 49/2014 [decreto] art. 53 n.º 4 (vigor 1900-01-01). The turn organisation is valid when the
magistrates were heard and, whenever possible, it was made 60 days in advance. -/
def turnOrganisationValid (heard possible : Bool) (organisedOn firstTurnDay : Nat) : Bool :=
  heard && (!possible || decide (organisedOn + 60 ≤ firstTurnDay))

/-- Source: DL 49/2014 [decreto] art. 54 n.º 3 (vigor 1900-01-01). Holiday turn maps are approved at least 60 days
before the start of the holiday period, after hearing the judges / MP magistrates. -/
def holidayMapValid (heard : Bool) (approvedOn holidayStart : Nat) : Bool :=
  heard && decide (approvedOn + 60 ≤ holidayStart)

/-- A holiday on a Tuesday that is not the second of consecutive holidays is not a turn day. -/
theorem lone_tuesday_holiday_not_turn :
    isTurnDay ⟨false, false, true, false⟩ = false := by decide

/-! ## Article 59.º — court officials on turn -/

/-- Source: DL 49/2014 [decreto] art. 59 n.º 3 (vigor 1900-01-01). Number of court officials designated per turn
day organised under art. 58 n.º 2: two, unless the DGAJ, at the administrator's request, fixes a higher number. -/
def officialsPerTurnDay (dgajNumber : Option Nat) : Nat :=
  match dgajNumber with
  | some n => if n > 2 then n else 2
  | none => 2

/-- Source: DL 49/2014 [decreto] art. 59 n.º 4 (vigor 1900-01-01). Rotation groups (by DGAJ decision, when volume
or complexity justify it) serve for no more than four months in each year. -/
def rotationGroupValid (justified dgajDecision : Bool) (monthsInYear : Nat) : Bool :=
  justified && dgajDecision && decide (monthsInYear ≤ 4)

/-- Source: DL 49/2014 [decreto] art. 59 n.º 5 (vigor 1900-01-01). An absent official is replaced by the first
official following him in the order of designation who is not himself absent. -/
def substituteOf {α : Type} (order : List α) (absent : α → Bool) (i : Nat) : Option α :=
  (order.drop (i + 1)).find? (fun a => !absent a)

/-- Source: DL 49/2014 [decreto] art. 59 n.º 1, n.º 2 (vigor 1900-01-01). Designation by the administrator after
hearing the officials, whenever possible at least 60 days in advance. -/
def designationValid (byAdministrator heard possible : Bool) (designatedOn turnDay : Nat) : Bool :=
  byAdministrator && heard && (!possible || decide (designatedOn + 60 ≤ turnDay))

theorem at_least_two_officials (o : Option Nat) : 2 ≤ officialsPerTurnDay o := by
  unfold officialsPerTurnDay; split
  · split <;> omega
  · omega

/-! ## Article 61.º — turn hours -/

/-- Opening hours in minutes from midnight. -/
structure Hours where
  opens : Nat
  closes : Nat
  deriving DecidableEq, Repr

/-- Source: DL 49/2014 [decreto] art. 61 n.º 1 (vigor 1900-01-01). Default turn hours: 9h to 13h. -/
def defaultTurnHours : Hours := ⟨9 * 60, 13 * 60⟩

/-- Source: DL 49/2014 [decreto] art. 61 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Turn hours on Saturdays and
holiday turn days: weekday office hours in Lisboa and Porto or when the conselho de gestão so deliberates,
otherwise 9h-13h. Ongoing service is always completed (not a time limit). -/
def turnHours (lisbonOrPorto councilDeliberation : Bool) (weekdayOffice : Hours) : Hours :=
  if lisbonOrPorto || councilDeliberation then weekdayOffice else defaultTurnHours

theorem lisbon_porto_ignores_council (c : Bool) (w : Hours) : turnHours true c w = w := by
  simp [turnHours]

/-! ## Article 62.º — travel expenses -/

/-- Source: DL 49/2014 [decreto] art. 62 (vigor 1900-01-01). A procedural participant who must travel to the turn
section has a right to expenses (per the Regulamento das Custas Processuais) when the distance exceeds by more than
50 km the distance to the normally competent section. -/
def travelExpensesDue (kmToTurnSection kmToNormalSection : Nat) : Bool :=
  decide (kmToTurnSection > kmToNormalSection + 50)

theorem exactly_fifty_km_no_refund (n : Nat) : travelExpensesDue (n + 50) n = false := by
  simp [travelExpensesDue]

end Law.Acts.DL_49_2014.P007
