import Law.Common

/-!
# Portaria 1325/2008 (programas operacionais das organizações de produtores de frutas e hortícolas), batch 007

## Articles formalized
2 (who submits, where, by 30 September of the year before execution, required minutes), 6 (environmental actions:
two actions or 10 % of expenditure; 80 % organic/integrated members), 9 (decision by 15 December, after the
on-the-spot control), 10 (mergers of producer organisations: three options, fund change +50 % / -20 %, request by 30
September), 11 (amendments: prior authorisation bands 20-40 % of content, +25 % / -20 % of the fund, duration at most
five years, communication of small changes, next-year requests by 30 September), 14 (reference period: one of the
three preceding years, a single justified change), 16 (national financial assistance = 80 % of contributions),
17 (aid applications by 15 February of the following year, extensible to 30 April; payment by 15 October),
18 (advances requested in January, May, September; partial payments requested in April, July, October, paid within
three months), 19 (communication deadlines 30 September, 31 December, 15 January, 31 December), 22 (transitional
rules for 2008: deadlines end 15 days after publication, one-month rectification, alternative to the minutes,
options for programmes under Reg. 2200/96, 50 % ceiling in 2008).

## Modelling choices and readings
* Rates are milli-percent and money cents (`Law.Common`). Judgment calls ("devidamente justificados", "objectivos
  globais inalteráveis", "condições devidamente justificadas e comprovadas") are `Bool` inputs.
* Recurring annual deadlines are `Date`s built from the relevant year; a submission is timely when on or before it.
  The year of the art. 9 decision and of the art. 17 n.º 3 payment is not stated; we take the year of submission and
  the year of the aid application respectively.
* 6 n.º 2: the commitments "são relevantes como acção ambiental" is read as counting as one environmental action, so
  that n.º 1 still needs a second one unless the 10 % spending test is met. The other reading (n.º 2 alone satisfies
  n.º 1) differs exactly when there is no other action and spending is below 10 % (`art6_readings_differ`).
* 11 n.º 2 a): a change above 40 % of the approved annual value is not admissible in the current year (the text gives
  no path for it); 22 n.º 5 raises the ceiling to 50 % in 2008.
* 22 n.º 1: "15 dias após a publicação" counted as plain calendar days from 2008-11-18 (publication date in the DB
  header), giving 2008-12-03. One month in 22 n.º 2 is the same day of the next month, clamped to its last day.
* 18 n.º 2: "três meses a contar da recepção" is modelled as the same day three months later (clamped).

## Findings
None.

## Notes (not findings)
* The act is revoked: Portaria 295-A/2018, art. 45, «É revogada a Portaria n.º 1325/2008, de 18 de
  novembro». Its art. 44 n.º 1 a) let the programmes already approved run to their end under the old
  act, «A pedido de uma organização de produtores», and was itself revoked by art. 6 of Portaria
  166/2023 (note of the DB on art. 44). So the overlap below is a fact of the old text, not a defect
  of the law in force.
* 11 n.º 2 a) «de 20 % até ao limite máximo de 40 %» (prior authorisation) against n.º 5 «quando não
  ultrapassem o limite de 20 %» (mere communication): if «de 20 %» is inclusive, as the parallel
  «até ao limite máximo de 40 %» is, a content change of exactly 20 % fell in both regimes
  (`art11_twenty_percent_overlap`), and n.º 4 said the two are not cumulable.
* 22 n.º 1 extends the 2008 deadlines of 2 n.º 2, 10 n.º 2 and 19 n.º 1, but not those of 11 n.ºs 5-6 (also 30
  September), which had already passed when the Portaria was published; 22 n.º 4 b) covers the programmes under
  Reg. 2200/96. Spent 2008 rule, recorded only.
* Art. 10 n.º 1 b) allows a merged fund +50 % / -20 %; art. 11 n.º 2 b) allows a fund change +25 % / -20 %
  (`merger_wider_than_amendment`).
* Article 22 is a spent 2008 transitional rule; formalized anyway because it carries dates and a ceiling.

## Left out
The content of the documents required by Reg. (CE) 1580/2007 (arts. 61, 62, 70, 72, 73, 98) and the reports to the
Commission (16 n.º 2, 19 n.º 5): EU-regulation references, not read here.
-/

namespace Law.Acts.Portaria_1325_2008.P007

open Law

/-! ## Date helpers -/

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Publication date of the Portaria (DR n.º 224/2008, Série I de 2008-11-18). -/
def publication : Date := ⟨2008, 11, 18⟩

/-! ## Art. 2 — submission of operational programmes -/

/-- Who submits. -/
inductive Submitter | producerOrg | assocOfProducerOrgs | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1325/2008 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Deadline: 30 September of the year
before the start of execution (`execStart` = first year of execution). -/
def art2Deadline (execStart : Nat) : Date := ⟨execStart - 1, 9, 30⟩

/-- Facts of a programme submission. -/
structure Submission where
  submitter : Submitter
  recognised : Bool
  /-- lodged with the DRAP / RA service of the area of the registered office -/
  atSeatAuthority : Bool
  date : Date
  execStart : Nat
  /-- documents of art. 62 Reg. 1580/2007 (n.º 2) -/
  docsArt62 : Bool
  /-- elements of art. 61 Reg. 1580/2007 incl. budget sheet and initial-situation sheet (n.º 3) -/
  elementsArt61 : Bool
  /-- minutes of the general meeting: a) submission, b) content, c) financial aspects (n.º 4) -/
  minutesSubmission : Bool
  minutesContent : Bool
  minutesFinance : Bool

/-- Source: Portaria 1325/2008 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Recognised producer organisation or
association thereof, lodged with the DRAP / RA of its seat; with n.ºs 2-4: deadline, documents, elements, minutes.
`deadline` defaults to `art2Deadline` and is replaced in 2008 by art. 22 n.º 1. -/
def art2Admissible (s : Submission) (deadline : Date := art2Deadline s.execStart) : Bool :=
  (s.submitter == .producerOrg || s.submitter == .assocOfProducerOrgs) && s.recognised && s.atSeatAuthority &&
  decide (s.date ≤ deadline) && s.docsArt62 && s.elementsArt61 &&
  s.minutesSubmission && s.minutesContent && s.minutesFinance

/-! ## Art. 6 — environmental actions -/

/-- Source: Portaria 1325/2008 [decreto] art. 6 n.º 2 (vigor 1900-01-01). At least 80 % of member producers under
organic or integrated-production commitments approved under PRODER / PRORURAL / PRODERAM. -/
def art6CommitmentsCount (membersCommitted members : Nat) (approvedScheme : Bool) : Bool :=
  approvedScheme && decide (membersCommitted * 100 ≥ members * 80)

/-- Source: Portaria 1325/2008 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Two or more environmental actions, or at
least 10 % of expenditure on environmental measures; the n.º 2 commitments count as one more action. -/
def art6Compliant (actions : Nat) (envSpend totalSpend : Cents) (n2 : Bool) : Bool :=
  decide (actions + (if n2 then 1 else 0) ≥ 2) || decide (envSpend * 100 ≥ totalSpend * 10)

/-- Alternative reading of art. 6 n.º 2: the commitments satisfy n.º 1 on their own. -/
def art6CompliantAlt (actions : Nat) (envSpend totalSpend : Cents) (n2 : Bool) : Bool :=
  n2 || decide (actions ≥ 2) || decide (envSpend * 100 ≥ totalSpend * 10)

theorem art6_readings_differ (a : Nat) (e t : Cents) :
    art6Compliant a e t true ≠ art6CompliantAlt a e t true ↔ (a = 0 ∧ e * 100 < t * 10) := by
  unfold Cents at *
  unfold art6Compliant art6CompliantAlt
  by_cases h1 : a + 1 ≥ 2 <;> by_cases h2 : e * 100 ≥ t * 10 <;> simp [h1, h2] <;> omega

/-! ## Art. 9 — analysis and decision -/

/-- Source: Portaria 1325/2008 [decreto] art. 9 n.ºs 1-2 (vigor 1900-01-01). The DRAP / RA decides by 15 December
(of the submission year), and only after the on-the-spot control. -/
def art9DecisionValid (submissionYear : Nat) (decision : Date) (onSpotControlDone : Bool) : Bool :=
  onSpotControlDone && decide (decision ≤ ⟨submissionYear, 12, 15⟩)

/-! ## Art. 10 — mergers -/

inductive MergerOption
  /-- a) continue separately until 1 January of the year after the merger, with a request to merge the programmes -/
  | separateUntilJan1
  /-- b) merge the programmes -/
  | mergePrograms
  /-- c) run the programmes in parallel until their natural end -/
  | parallel
  deriving DecidableEq, Repr

/-- Source: Portaria 1325/2008 [decreto] art. 10 n.º 1 a) (vigor 1900-01-01). Last day on which the programmes may
run separately: 1 January of the year following the merger. -/
def art10SeparateUntil (mergerYear : Nat) : Date := ⟨mergerYear + 1, 1, 1⟩

/-- Source: Portaria 1325/2008 [decreto] art. 10 n.º 1 b) (vigor 1900-01-01). The merged fund may not exceed the
original total by more than 50 % nor fall below it by more than 20 %. -/
def art10FundChangeOk (original merged : Cents) : Bool :=
  decide (merged * 100 ≤ original * 150) && decide (merged * 100 ≥ original * 80)

/-- Source: Portaria 1325/2008 [decreto] art. 10 n.ºs 1-2 (vigor 1900-01-01). Every option needs a request, lodged
with the DRAP / RA by 30 September, justified and documented; option b) also needs the fund bounds. -/
def art10RequestOk (opt : MergerOption) (requestDate : Date) (year : Nat) (justified : Bool)
    (original merged : Cents) : Bool :=
  justified && decide (requestDate ≤ ⟨year, 9, 30⟩) &&
  (match opt with
   | .mergePrograms => art10FundChangeOk original merged
   | _ => true)

/-! ## Art. 11 — amendments -/

/-- How an amendment of the current year is handled. -/
inductive AmendRegime | communicate | priorAuthorisation | notAdmissible
  deriving DecidableEq, Repr

/-- Source: Portaria 1325/2008 [decreto] art. 11 n.º 2 a) (vigor 1900-01-01). Ceiling of a current-year content
change, in milli-percent of the approved annual value: 40 % (50 % in 2008 by art. 22 n.º 5). -/
def art11ContentCeiling (year : Nat) : Rate := if year = 2008 then 50000 else 40000

/-- Source: Portaria 1325/2008 [decreto] art. 22 n.º 5 (vigor 1900-01-01). In 2008 the ceiling of art. 11 n.º 2 a)
is 50 %. -/
theorem art22_ceiling_2008 : art11ContentCeiling 2008 = 50000 := rfl

/-- Source: Portaria 1325/2008 [decreto] art. 11 n.º 2 a) (vigor 1900-01-01). Prior authorisation band for content
changes: from 20 % up to the ceiling, objectives unchanged. `share` is the change as a share of the approved value. -/
def art11NeedsAuthorisation (year : Nat) (share : Rate) (objectivesUnchanged : Bool) : Bool :=
  objectivesUnchanged && decide (20000 ≤ share) && decide (share ≤ art11ContentCeiling year)

/-- Source: Portaria 1325/2008 [decreto] art. 11 n.º 5 (vigor 1900-01-01). Content changes not exceeding 20 % are
communicated at once, at the latest by 30 September. -/
def art11CommunicationOnly (share : Rate) : Bool := decide (share ≤ 20000)

/-- Source: Portaria 1325/2008 [decreto] art. 11 n.º 5 (vigor 1900-01-01). Communication deadline. -/
def art11CommunicationDeadline (year : Nat) : Date := ⟨year, 9, 30⟩

/-- The regime of a current-year content change (n.ºs 2 a), 5); at exactly 20 % we follow n.º 2 a), the stricter. -/
def art11ContentRegime (year : Nat) (share : Rate) (objectivesUnchanged : Bool) : AmendRegime :=
  if art11NeedsAuthorisation year share objectivesUnchanged then .priorAuthorisation
  else if share < 20000 then .communicate
  else .notAdmissible

/-- At exactly 20 % both n.º 2 a) and n.º 5 applied. Not a finding: Portaria 295-A/2018, art. 45,
revoked the act. -/
theorem art11_twenty_percent_overlap (y : Nat) :
    art11NeedsAuthorisation y 20000 true = true ∧ art11CommunicationOnly 20000 = true := by
  unfold art11NeedsAuthorisation art11CommunicationOnly art11ContentCeiling
  split <;> decide

/-- The overlap is a single point. -/
theorem art11_overlap_only_at_20 (y : Nat) (s : Rate) (o : Bool) :
    art11NeedsAuthorisation y s o = true → art11CommunicationOnly s = true → s = 20000 := by
  unfold Rate at *
  unfold art11NeedsAuthorisation art11CommunicationOnly art11ContentCeiling
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  intro h1 h2
  obtain ⟨⟨_, ha⟩, _⟩ := h1
  simp only [Rate] at *
  omega

/-- Source: Portaria 1325/2008 [decreto] art. 11 n.º 2 b) (vigor 1900-01-01). Fund change in the current year:
increase of at most 25 % or reduction of at most 20 % of the initially approved amount, objectives unchanged
(prior authorisation). -/
def art11FundChangeOk (initial changed : Cents) (objectivesUnchanged : Bool) : Bool :=
  objectivesUnchanged && decide (changed * 100 ≤ initial * 125) && decide (changed * 100 ≥ initial * 80)

/-- Source: Portaria 1325/2008 [decreto] art. 11 n.º 3 (vigor 1900-01-01). A change of the execution period (prior
authorisation) cannot bring it above five years. -/
def art11DurationOk (years : Nat) : Bool := decide (years ≤ 5)

/-- Source: Portaria 1325/2008 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Changes of n.º 2 cannot be combined with
those of n.º 5. -/
def art11NotCumulative (usesN2 usesN5 : Bool) : Bool := !(usesN2 && usesN5)

/-- Source: Portaria 1325/2008 [decreto] art. 11 n.º 6 (vigor 1900-01-01). Next-year amendment requests: by 30
September, justified, documented, objectives shown unchanged. -/
def art11NextYearRequestOk (year : Nat) (d : Date) (justified objectivesShown : Bool) : Bool :=
  justified && objectivesShown && decide (d ≤ ⟨year, 9, 30⟩)

/-- Art. 10 allows a wider fund increase on a merger than art. 11 on an amendment, with the same reduction floor. -/
theorem merger_wider_than_amendment (i c : Cents) (o : Bool) :
    art11FundChangeOk i c o = true → art10FundChangeOk i c = true := by
  unfold Cents at *
  unfold art11FundChangeOk art10FundChangeOk
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  intro h
  obtain ⟨⟨_, h1⟩, h2⟩ := h
  simp only [Cents] at *
  exact ⟨by omega, by omega⟩

/-! ## Art. 14 — reference period -/

/-- Source: Portaria 1325/2008 [decreto] art. 14 n.º 1 (vigor 1900-01-01). The reference year is one of the three
years preceding the year of application. -/
def art14ReferenceYearOk (applicationYear refYear : Nat) : Bool :=
  decide (refYear < applicationYear) && decide (applicationYear ≤ refYear + 3)

/-- Source: Portaria 1325/2008 [decreto] art. 14 n.º 2 (vigor 1900-01-01). During the programme the reference
period may be changed only with justified and proven conditions, and only once. -/
def art14ChangeAllowed (justifiedProven : Bool) (previousRequests : Nat) : Bool :=
  justifiedProven && previousRequests == 0

/-! ## Art. 16 — national financial assistance -/

/-- Source: Portaria 1325/2008 [decreto] art. 16 n.º 1 (vigor 1900-01-01). National financial assistance = 80 % of
the members' or organisation's contributions to the operational fund (exact, in 10⁻⁵ cent). -/
def art16NationalAid (contributions : Cents) : Int := scaled contributions 80000

theorem art16_below_contributions (c : Cents) (h : 0 < c) :
    art16NationalAid c < c * 100000 := by
  unfold art16NationalAid scaled; unfold Cents at *; omega

/-! ## Art. 17 — aid applications -/

/-- Source: Portaria 1325/2008 [decreto] art. 17 n.ºs 1, 4 (vigor 1900-01-01). Application with the IFAP by 15
February of the year after execution, extensible to 30 April. -/
def art17ApplicationDeadline (execYear : Nat) (extended : Bool) : Date :=
  if extended then ⟨execYear + 1, 4, 30⟩ else ⟨execYear + 1, 2, 15⟩

/-- Source: Portaria 1325/2008 [decreto] art. 17 n.ºs 1-2 (vigor 1900-01-01). Timely application accompanied by the
annual report. -/
def art17ApplicationOk (execYear : Nat) (extended : Bool) (d : Date) (annualReport : Bool) : Bool :=
  annualReport && decide (d ≤ art17ApplicationDeadline execYear extended)

/-- Source: Portaria 1325/2008 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Payment by the IFAP by 15 October (of the
application year). -/
def art17PaymentDeadline (execYear : Nat) : Date := ⟨execYear + 1, 10, 15⟩

/-- Even an extended application leaves time before the payment deadline. -/
theorem art17_extension_before_payment (y : Nat) :
    art17ApplicationDeadline y true < art17PaymentDeadline y := by
  unfold art17ApplicationDeadline art17PaymentDeadline
  show Date.key _ < Date.key _
  simp [Date.key]

/-! ## Art. 18 — advances and partial payments -/

/-- Source: Portaria 1325/2008 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Advances (four-month periods) are
requested in January, May or September. -/
def art18AdvanceMonthOk (d : Date) : Bool := d.m == 1 || d.m == 5 || d.m == 9

/-- Source: Portaria 1325/2008 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Partial payments (expenditure of the three
preceding months) are requested in April, July or October. -/
def art18PartialMonthOk (d : Date) : Bool := d.m == 4 || d.m == 7 || d.m == 10

/-- Source: Portaria 1325/2008 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Partial payment within three months of
receipt of the request. -/
def art18PaymentDeadline (received : Date) : Date := addMonths received 3

/-- The advance and partial-payment request months never coincide. -/
theorem art18_months_disjoint (d : Date) : ¬ (art18AdvanceMonthOk d = true ∧ art18PartialMonthOk d = true) := by
  unfold art18AdvanceMonthOk art18PartialMonthOk
  cases d with | mk y m dd =>
  simp only [Bool.or_eq_true, beq_iff_eq]
  omega

/-! ## Art. 19 — communications -/

/-- Source: Portaria 1325/2008 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Producer organisations communicate the
forecast aid and contributions for the following year (crisis measures separated) by 30 September. -/
def art19ForecastDeadline (year : Nat) : Date := ⟨year, 9, 30⟩

/-- Source: Portaria 1325/2008 [decreto] art. 19 n.ºs 2-4 (vigor 1900-01-01). DRAP / RA deadlines: to the IFAP by 31
December (n.º 2), to the GPP by 15 January (n.º 3), to the PRODER/PRORURAL/PRODERAM authorities by 31 December
(n.º 4). -/
inductive Recipient | ifap | gpp | ruralDevAuthorities
  deriving DecidableEq, Repr

/-- Source: Portaria 1325/2008 [decreto] art. 19 n.ºs 2-4 (vigor 1900-01-01). The deadline per recipient, for the
transmissions of year `year` (the GPP one falls in January of the next year). -/
def art19TransmissionDeadline (year : Nat) : Recipient → Date
  | .ifap => ⟨year, 12, 31⟩
  | .gpp => ⟨year + 1, 1, 15⟩
  | .ruralDevAuthorities => ⟨year, 12, 31⟩

/-- The art. 9 decision deadline precedes every art. 19 transmission deadline of the same year. -/
theorem art9_before_art19 (y : Nat) (r : Recipient) :
    (⟨y, 12, 15⟩ : Date) < art19TransmissionDeadline y r := by
  cases r <;> show Date.key _ < Date.key _ <;> simp [art19TransmissionDeadline, Date.key] <;> omega

/-! ## Art. 22 — transitional rules (2008) -/

/-- Source: Portaria 1325/2008 [decreto] art. 22 n.º 1 (vigor 1900-01-01). In 2008 the deadlines of art. 2 n.º 2,
art. 10 n.º 2 and art. 19 n.º 1 end 15 days after publication. -/
def art22Deadline2008 : Date := publication.addDays 15

theorem art22_deadline_value : art22Deadline2008 = ⟨2008, 12, 3⟩ := by decide +kernel

/-- The 2008 deadline replaces one that had already passed at publication. -/
theorem art22_ordinary_deadline_passed : art2Deadline 2009 < publication ∧ publication < art22Deadline2008 := by
  decide +kernel

/-- Source: Portaria 1325/2008 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Programmes submitted in 2008 may be
rectified within one month of the Commission's approval of the «Estratégia Nacional». -/
def art22RectificationDeadline (strategyApproval : Date) : Date := addMonths strategyApproval 1

/-- Source: Portaria 1325/2008 [decreto] art. 22 n.º 3 (vigor 1900-01-01). In 2008, if the minutes of art. 2 n.º 4
cannot be delivered by the 22 n.º 1 deadline, a copy of the notice of meeting and agenda suffices, with the minutes
delivered by the deadline the DRAP / RA fixes. -/
def art22MinutesRequirementMet (minutesByDeadline noticeAndAgenda minutesByFixedDeadline : Bool) : Bool :=
  minutesByDeadline || (noticeAndAgenda && minutesByFixedDeadline)

/-- Options of a producer organisation with a programme approved under Reg. (CE) 2200/96. -/
inductive LegacyOption | continueToEnd | modify | replace
  deriving DecidableEq, Repr

/-- Source: Portaria 1325/2008 [decreto] art. 22 n.º 4 (vigor 1900-01-01). a) continuing to the end only if no
change subject to prior authorisation is intended; b) modification needs a request for amendments; c) replacement
needs a request for a new programme. -/
def art22LegacyOptionOk (o : LegacyOption) (wantsAuthorisedChanges requestFiled : Bool) : Bool :=
  match o with
  | .continueToEnd => !wantsAuthorisedChanges
  | .modify => requestFiled
  | .replace => requestFiled

end Law.Acts.Portaria_1325_2008.P007
