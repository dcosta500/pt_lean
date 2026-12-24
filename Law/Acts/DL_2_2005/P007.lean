import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 2/2005 — Regime jurídico da sociedade anónima europeia (anexo), batch 007

## Articles formalized (all in the annex)
* art. 7  — exit (exoneração) of a member who voted against a merger forming an SE: who may exit, the
  30-day declaration period, the valuation (agreement or independent ROC), the two successive 30-day
  periods, the consequences of non-acquisition by fault of the member / of the company, and the SE's
  duty to acquire (with joint liability of the directors) if the merger is registered anyway.
* art. 8  — prior notification to the Autoridade da Concorrência (and to the sector regulator for
  supervised companies), the 7-working-day notification period, and the opposition procedure
  (30 days to announce, response period ≥ 15 days, 15 days to decide; lapse = non-opposition).
* art. 9  — effects of opposition: any opposition blocks participation; one-month action period, counted
  from the last notification when a single action challenges several oppositions.
* art. 10 — 10-day period to issue the proof of non-opposition, on which the Regulation art. 25 n.º 2
  certificate depends.
* art. 14 — conditions for the seat-transfer certificate (tax / social-security regularity, bank
  guarantee for employees' credits), creditors' right to accelerate their credits within 30 days of the
  publication of the transfer project, notice by registered letter to known creditors, and the
  disclosure duties of n.º 6.
* art. 16 — irregular seat: regularisation routes, dissolution by operation of law after one year,
  judicial dissolution (who may sue) and the suspensive effect of that action.
* art. 17 — counting of majorities: abstentions excluded, legally impeded votes excluded, voluntary vote
  caps disregarded, capital-percentage requirements still checked.
* art. 21 — who may request the convening of the general meeting (organs or holders of ≥ 5 % of the
  capital) and the direct convening after 15 days of inaction by the chair.
* art. 22 — holders of ≥ 5 % of the capital may ask for items on the agenda.

## Modelling choices and readings
* Day periods are counted on absolute day numbers (`Nat`); "nos 30 dias seguintes" = at most 30 days
  after the trigger day. Working days (art. 8 n.º 2) are an input: the number of working days elapsed,
  computed outside. Months/years (arts. 9 and 16) use `Law.Date`; "one month after" keeps the day number,
  clamped to the end of a shorter month, and "one year after" 29 February rolls to 1 March. These
  counting conventions are not in the batch text; they are modelling choices only.
* Art. 9 n.º 4: the end of the period to sue passes from a Sunday, a holiday or the judicial
  holidays (Código Civil, arts. 279 e) and 296). The other reading: the application may be filed
  during the judicial holidays, so they are not equated to Sundays.
* Art. 7 n.º 5: the second 30-day period runs from the actual determination of the value ("após a qual"),
  which itself must come within 30 days of the designation. Art. 7 n.º 6 only covers non-acquisition
  imputable to the member or to the company; non-acquisition imputable to neither is left unresolved
  (`Fault7.none` → `Outcome7.unregulated`). Note only (a gap of doubtful practical weight).
* Art. 7 n.º 4: the valuation method of CC art. 1021 is not formalized (the value is an input).
* Art. 8 n.º 4 sets a minimum (15 days) but no maximum for the response period offered to the company;
  the company can shorten the procedure by answering early (n.º 5 then counts from the answer), so the
  unbounded timetable (`opposition_timetable_unbounded`) is a note, not a finding.
* Art. 10 does not say when the request for the proof of non-opposition may be made; read literally, a
  request made right after the notification would oblige the authority to certify non-opposition while its
  art. 8 n.º 4 opposition window is still open (`certificate_duty_inside_opposition_window`). The natural
  reading is that non-opposition must already exist; recorded as a note, not a finding.
* Art. 9 n.º 4: the joint action extends the period for the earlier oppositions
  (`joint_action_extends_earlier_period`); this is the purpose of the rule, not a defect.
* Art. 17: majorities are expressed as "for > against" (simple), "for/(for+against) ≥ num/den"
  (qualified) and "for/capital ≥ num/den" (n.º 2); `abstention_irrelevant` and `voluntary_caps_irrelevant`
  show the effect of n.os 1 and 3; `naive_base_differs` shows a case where counting abstentions in the
  base would change the result.
* Facts left to judgment or to other law (public-interest ground, "nos termos previstos na lei", fault
  attribution, whether a joint action is admissible under jurisdiction rules) are `Bool` inputs.

## Left out
Art. 9 n.º 2 (judicial review "nos termos previstos na legislação respectiva"), art. 14 n.º 2's
cross-reference to Lei 35/2004 art. 296 n.os 4–7 (content not read; only the guarantee duty is modelled),
art. 16 n.º 3 (CSC art. 141 n.º 2, not read) and n.º 6 (general liability).

## Findings
None.
-/

namespace Law.Acts.DL_2_2005.P007
open Law
open Law.Prazos (ateFimEmJuizo)

/-! ## Art. 7 — exit of a dissenting member -/

/-- Source: DL 2/2005 [anexo] art. 7 n.º 1 (vigor 2006-06-30). Any member may exit when the merger
forming an SE was resolved against his express vote. -/
def mayExit7 (mergerFormsSE votedAgainstExpressly : Bool) : Bool :=
  mergerFormsSE && votedAgainstExpressly

/-- Source: DL 2/2005 [anexo] art. 7 n.º 2 (vigor 2006-06-30). The written declaration of exit is timely
if made within the 30 days following the merger resolution. -/
def exitDeclarationTimely7 (resolutionDay declDay : Nat) (inWriting : Bool) : Bool :=
  inWriting && resolutionDay ≤ declDay && declDay ≤ resolutionDay + 30

/-- Source: DL 2/2005 [anexo] art. 7 n.º 3 (vigor 2006-06-30). The company must acquire (or have a third
party acquire) the holding once a valid declaration is received. -/
def companyMustAcquire7 (mergerFormsSE votedAgainstExpressly : Bool)
    (resolutionDay declDay : Nat) (inWriting : Bool) : Bool :=
  mayExit7 mergerFormsSE votedAgainstExpressly && exitDeclarationTimely7 resolutionDay declDay inWriting

/-- Source: DL 2/2005 [anexo] art. 7 n.º 4 (vigor 2006-06-30). Price: the agreed price if the parties
agree; otherwise the value fixed by the independent ROC (CC art. 1021, at the resolution date — input). -/
def price7 (agreed : Option Cents) (rocValue : Cents) : Cents :=
  agreed.getD rocValue

/-- Source: DL 2/2005 [anexo] art. 7 n.º 5 (vigor 2006-06-30). The ROC has 30 days from designation to
determine the value. -/
def valuationTimely7 (designationDay valuationDay : Nat) : Bool :=
  designationDay ≤ valuationDay && valuationDay ≤ designationDay + 30

/-- Source: DL 2/2005 [anexo] art. 7 n.º 5 (vigor 2006-06-30). Last day for the acquisition: a new
30-day period runs from the determination of the value. -/
def acquisitionDeadline7 (valuationDay : Nat) : Nat := valuationDay + 30

/-- With a timely valuation, the acquisition is due at most 60 days after the ROC's designation. -/
theorem acquisition_within_60_of_designation (des val : Nat)
    (h : valuationTimely7 des val = true) : acquisitionDeadline7 val ≤ des + 60 := by
  simp [valuationTimely7, acquisitionDeadline7] at *; omega

inductive Fault7 | member | company | none
  deriving DecidableEq, Repr

inductive Outcome7
  | acquired             -- acquisition made in time
  | exitRightLost        -- n.º 6, first part
  | mergerBlocked        -- n.º 6, final part
  | seMustAcquire        -- n.º 7: merger registered despite the bar
  | unregulated          -- non-acquisition imputable to neither party: not covered
  deriving DecidableEq, Repr

/-- Source: DL 2/2005 [anexo] art. 7 n.º 6 (vigor 2006-06-30). Source: DL 2/2005 [anexo] art. 7 n.º 7
(vigor 2006-06-30). Consequence of the acquisition (not) being made by the deadline: fault of the member
→ loss of the exit right; fault of the company → the merger is barred, and if it is registered anyway
the SE must acquire at the n.º 4 price and compensate the member. -/
def outcome7 (acquiredByDeadline : Bool) (fault : Fault7) (registeredAnyway : Bool) : Outcome7 :=
  if acquiredByDeadline then .acquired
  else match fault with
    | .member => .exitRightLost
    | .company => if registeredAnyway then .seMustAcquire else .mergerBlocked
    | .none => .unregulated

/-- Source: DL 2/2005 [anexo] art. 7 n.º 7 (vigor 2006-06-30). Price owed by the SE under n.º 7: the same
as fixed under n.º 4, plus compensation for the losses suffered (input). -/
def seAmountOwed7 (n4Price damages : Cents) : Cents := n4Price + damages

/-- Source: DL 2/2005 [anexo] art. 7 n.º 8 (vigor 2006-06-30). Parties jointly and severally liable for
the n.º 7 obligation: the SE, the directors of the merged company and those of the SE. -/
inductive Liable7 | se | directorsMergedCompany | directorsSE
  deriving DecidableEq, Repr

def liable7 (o : Outcome7) : List Liable7 :=
  if o = .seMustAcquire then [.se, .directorsMergedCompany, .directorsSE] else []

/-- The member's fault never leads to registration-based protection: the n.º 7 duty only arises from the
company's fault. -/
theorem se_duty_only_on_company_fault (a : Bool) (f : Fault7) (r : Bool)
    (h : outcome7 a f r = .seMustAcquire) : a = false ∧ f = .company ∧ r = true := by
  cases a <;> cases f <;> cases r <;> simp_all [outcome7]

/-! ## Art. 8 — notification and opposition by regulators -/

inductive Authority | concorrencia | sectorRegulator
  deriving DecidableEq, Repr

/-- Source: DL 2/2005 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Authorities to notify: always the
Autoridade da Concorrência; also the competent sector regulator if the company is supervised/regulated. -/
def mustNotify8 (supervised : Bool) : List Authority :=
  if supervised then [.concorrencia, .sectorRegulator] else [.concorrencia]

/-- Source: DL 2/2005 [anexo] art. 8 n.º 2 (vigor 1900-01-01). The merger project must be notified within
7 working days of its approval by the general meeting (working days elapsed: input). -/
def notificationTimely8 (workingDaysAfterApproval : Nat) : Bool :=
  workingDaysAfterApproval ≤ 7

/-- An opposition procedure as conducted by one authority (day numbers). -/
structure Opp8 where
  notifReceived : Nat
  intentDay : Nat          -- day the intention to oppose is communicated
  responsePeriod : Nat     -- period offered to the company
  answerDay : Option Nat   -- day the company answered, if it did
  decisionDay : Nat
  publicInterest : Bool    -- n.º 3 ground (judgment)
  deriving Repr

/-- Source: DL 2/2005 [anexo] art. 8 n.º 5 (vigor 1900-01-01). The 15 days to decide run from the answer
or, failing it, from the end of the period granted. -/
def decisionBase8 (o : Opp8) : Nat :=
  match o.answerDay with
  | some a => a
  | none => o.intentDay + o.responsePeriod

/-- Source: DL 2/2005 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Source: DL 2/2005 [anexo] art. 8 n.º 4
(vigor 1900-01-01). Source: DL 2/2005 [anexo] art. 8 n.º 6 (vigor 1900-01-01). An opposition is
effective only if grounded on a contrary public interest and every step is taken in time (intent within
30 days of the notification, response period ≥ 15 days, decision within 15 days of n.º 5's base);
otherwise the lapse counts as non-opposition. -/
def oppositionEffective8 (o : Opp8) : Bool :=
  o.publicInterest &&
  o.notifReceived ≤ o.intentDay && o.intentDay ≤ o.notifReceived + 30 &&
  15 ≤ o.responsePeriod &&
  decisionBase8 o ≤ o.decisionDay && o.decisionDay ≤ decisionBase8 o + 15

/-- Art. 8 sets no maximum to the response period, so the latest possible effective decision has no
statutory bound when the company does not answer. -/
theorem opposition_timetable_unbounded (N : Nat) :
    ∃ o : Opp8, oppositionEffective8 o = true ∧ o.decisionDay > N := by
  refine ⟨⟨0, 0, N + 15, none, N + 15, true⟩, ?_, ?_⟩
  · simp [oppositionEffective8, decisionBase8]
  · show N + 15 > N; omega

/-- But if the company answers, the decision must come within 15 days of the answer. -/
theorem answer_bounds_decision (o : Opp8) (a : Nat) (ha : o.answerDay = some a)
    (h : oppositionEffective8 o = true) : o.decisionDay ≤ a + 15 := by
  simp [oppositionEffective8, decisionBase8, ha] at h; omega

/-! ## Art. 9 — effects of opposition -/

/-- Source: DL 2/2005 [anexo] art. 9 n.º 1 (vigor 1900-01-01). An opposition by any competent authority
bars the company's participation in the merger. -/
def participationBarred9 (opps : List Opp8) : Bool :=
  opps.any oppositionEffective8

/-- One month after a date: same day number, clamped to the end of a shorter month (modelling choice). -/
def oneMonthAfter (t : Date) : Date :=
  let (y, m) := if t.m = 12 then (t.y + 1, 1) else (t.y, t.m + 1)
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Latest of a list of notification dates (by key). -/
def lastDate : List Date → Option Date
  | [] => none
  | d :: ds => match lastDate ds with
    | none => some d
    | some e => if e.key ≤ d.key then some d else some e

/-- Source: DL 2/2005 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Source: DL 2/2005 [anexo] art. 9 n.º 4
(vigor 1900-01-01). The action is timely if filed within one month of the notification of the opposition;
for a single action against several oppositions (admissible under the jurisdiction rules: input), the
month runs from the last notification received. -/
def actionTimely9 (notifications : List Date) (jointAdmissible : Bool) (filed : Date) : Bool :=
  match notifications with
  | [n] => ateFimEmJuizo (oneMonthAfter n) filed
  | _ =>
    jointAdmissible &&
    match lastDate notifications with
    | some l => ateFimEmJuizo (oneMonthAfter l) filed
    | none => false

/-- The month ends on 7 August 2025, in the judicial holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (actionTimely9 [⟨2025, 7, 7⟩] false) = [true, false] ∧
    [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (actionTimely9 [⟨2025, 6, 2⟩, ⟨2025, 7, 7⟩] true) =
      [true, false] := by decide +kernel

/-- The joint action keeps alive the challenge to an earlier opposition whose own month has passed. -/
theorem joint_action_extends_earlier_period :
    actionTimely9 [⟨2025, 1, 10⟩] true ⟨2025, 3, 20⟩ = false ∧
    actionTimely9 [⟨2025, 1, 10⟩, ⟨2025, 3, 1⟩] true ⟨2025, 3, 20⟩ = true := by
  decide +kernel

/-! ## Art. 10 — proof of non-opposition -/

/-- Source: DL 2/2005 [anexo] art. 10 (vigor 2006-06-30). The proof of non-opposition must be issued within
10 days of the request. -/
def proofDeadline10 (requestDay : Nat) : Nat := requestDay + 10

/-- Source: DL 2/2005 [anexo] art. 10 (vigor 2006-06-30). The Regulation art. 25 n.º 2 certificate may be
issued only on presentation of the proof of non-opposition from every authority of art. 8. -/
def certificateIssuable10 (supervised : Bool) (proofs : List Authority) : Bool :=
  (mustNotify8 supervised).all (fun a => proofs.contains a)

/-- Read literally, a request filed the day after notification makes the proof of non-opposition due
(day 11) while the authority may still announce an opposition (until day 30). -/
theorem certificate_duty_inside_opposition_window (notif : Nat) :
    proofDeadline10 (notif + 1) < notif + 30 := by
  simp [proofDeadline10]

/-! ## Art. 14 — seat transfer: protection measures -/

/-- Source: DL 2/2005 [anexo] art. 14 n.º 1 (vigor 2006-06-30). Source: DL 2/2005 [anexo] art. 14 n.º 2
(vigor 2006-06-30). Source: DL 2/2005 [anexo] art. 14 n.º 6 (vigor 2006-06-30). Conditions for the
Regulation art. 8 n.º 8 certificate: certified tax and social-security regularity, proof of the bank
guarantee for employees' credits, the creditors' right mentioned in the transfer project, and proof of
compliance towards the creditors who accelerated their credits. -/
def transferCertificateIssuable14 (taxRegular ssRegular bankGuaranteeProved
    projectMentionsRight creditorsIdentifiedAndPaidProved : Bool) : Bool :=
  taxRegular && ssRegular && bankGuaranteeProved && projectMentionsRight &&
  creditorsIdentifiedAndPaidProved

/-- Source: DL 2/2005 [anexo] art. 14 n.º 3 (vigor 2006-06-30). A creditor may declare his credit due in
advance within 30 days of the publication of the transfer project, before the certificate is issued. -/
def accelerationTimely14 (publicationDay declDay : Nat) (certificateIssued : Bool) : Bool :=
  !certificateIssued && publicationDay ≤ declDay && declDay ≤ publicationDay + 30

/-- Source: DL 2/2005 [anexo] art. 14 n.º 4 (vigor 2006-06-30). Creditors whose credits appear in the
company's books or are otherwise known must be warned by registered letter with acknowledgment. -/
def mustWarnByLetter14 (inBooks otherwiseKnown : Bool) : Bool := inBooks || otherwiseKnown

/-- Source: DL 2/2005 [anexo] art. 14 n.º 5 (vigor 2006-06-30). Once paid, the creditor must issue a
discharge acknowledging the extinction of all accelerated credits. -/
def mustIssueDischarge14 (accelerated paid : Bool) : Bool := accelerated && paid

/-! ## Art. 16 — irregular seat -/

/-- One year after a date; 29 February rolls to 1 March (modelling choice). -/
def oneYearAfter (t : Date) : Date :=
  if t.m = 2 ∧ t.d = 29 then ⟨t.y + 1, 3, 1⟩ else ⟨t.y + 1, t.m, t.d⟩

inductive Route16 | restoreSeatInPortugal | transferSeat
  deriving DecidableEq, Repr

/-- Source: DL 2/2005 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Source: DL 2/2005 [anexo] art. 16 n.º 5
(vigor 1900-01-01). The SE is dissolved by operation of law once one year has elapsed since the breach of
Regulation art. 7 began without regularisation, unless a judicial dissolution action is pending
(suspensive effect). -/
def dissolvedByLaw16 (breachStart today : Date) (regularized actionPending : Bool) : Bool :=
  !regularized && !actionPending && (oneYearAfter breachStart).key ≤ today.key

inductive Claimant16 | member | creditor | ministerioPublico | other
  deriving DecidableEq, Repr

/-- Source: DL 2/2005 [anexo] art. 16 n.º 4 (vigor 1900-01-01). Judicial dissolution may be requested by a
member, a company creditor or the Ministério Público while the situation is not regularised. -/
def mayRequestJudicialDissolution16 (c : Claimant16) (regularized : Bool) : Bool :=
  !regularized && c != .other

/-- Source: DL 2/2005 [anexo] art. 16 n.º 1 (vigor 1900-01-01). The board must act on its own initiative
or at the request of any shareholder, by one of the two routes. -/
def boardMustAct16 (breach : Bool) : Bool := breach

theorem pending_action_prevents_automatic_dissolution (s t : Date) (r : Bool) :
    dissolvedByLaw16 s t r true = false := by
  simp [dissolvedByLaw16]

/-! ## Art. 17 — counting of majorities -/

inductive Ballot | yes | no | abstain | absent
  deriving DecidableEq, Repr

structure Voter where
  votes : Nat
  impeded : Bool          -- legally barred from voting (in general or in the case)
  ballot : Ballot
  voluntaryCap : Option Nat  -- statutory/voluntary voting cap: disregarded (n.º 3)
  deriving Repr

/-- Source: DL 2/2005 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Votes counted for a ballot: impeded holders
excluded, voluntary caps not applied. -/
def tally (b : Ballot) : List Voter → Nat
  | [] => 0
  | v :: vs => (if !v.impeded && v.ballot = b then v.votes else 0) + tally b vs

inductive Req17
  | simple                       -- yes > no
  | ofCast (num den : Nat)       -- yes / (yes + no) ≥ num / den
  | ofCapital (num den : Nat)    -- yes / capital ≥ num / den (n.º 2)
  deriving Repr

/-- Source: DL 2/2005 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Source: DL 2/2005 [anexo] art. 17 n.º 2
(vigor 1900-01-01). A requirement is met with abstentions left out of the base; a capital-based
percentage is still checked against the capital. -/
def meets17 (capital : Nat) (vs : List Voter) : Req17 → Bool
  | .simple => tally .yes vs > tally .no vs
  | .ofCast num den => tally .yes vs * den ≥ num * (tally .yes vs + tally .no vs)
  | .ofCapital num den => tally .yes vs * den ≥ num * capital

/-- Source: DL 2/2005 [anexo] art. 17 n.º 2 (vigor 1900-01-01). A resolution passes when all applicable
requirements are met. -/
def passes17 (capital : Nat) (vs : List Voter) (reqs : List Req17) : Bool :=
  reqs.all (meets17 capital vs)

theorem tally_abstain_to_absent (b : Ballot) (hb : b = .yes ∨ b = .no) (vs : List Voter) :
    tally b (vs.map fun v => if v.ballot = .abstain then { v with ballot := .absent } else v)
      = tally b vs := by
  induction vs with
  | nil => rfl
  | cons v vs ih =>
    simp only [List.map, tally, ih]
    by_cases h : v.ballot = .abstain
    · rcases hb with rfl | rfl <;> simp [h]
    · simp [h]

/-- n.º 1: abstaining is the same as not voting. -/
theorem abstention_irrelevant (c : Nat) (vs : List Voter) (r : Req17) :
    meets17 c (vs.map fun v => if v.ballot = .abstain then { v with ballot := .absent } else v) r
      = meets17 c vs r := by
  cases r <;>
    simp only [meets17, tally_abstain_to_absent .yes (.inl rfl), tally_abstain_to_absent .no (.inr rfl)]

theorem tally_caps (b : Ballot) (f : Voter → Option Nat) (vs : List Voter) :
    tally b (vs.map fun v => { v with voluntaryCap := f v }) = tally b vs := by
  induction vs with
  | nil => rfl
  | cons v vs ih => simp only [List.map, tally, ih]

/-- n.º 3: voluntary voting caps have no effect on the result. -/
theorem voluntary_caps_irrelevant (c : Nat) (vs : List Voter) (r : Req17) (f : Voter → Option Nat) :
    meets17 c (vs.map fun v => { v with voluntaryCap := f v }) r = meets17 c vs r := by
  cases r <;> simp only [meets17, tally_caps]

/-- Counting abstentions in the base (the reading n.º 1 excludes) would defeat a two-thirds resolution
that passes under art. 17: 60 yes, 30 no, 20 abstentions. -/
theorem naive_base_differs :
    let vs : List Voter := [⟨60, false, .yes, none⟩, ⟨30, false, .no, none⟩, ⟨20, false, .abstain, none⟩]
    meets17 1000 vs (.ofCast 2 3) = true ∧
    ¬ (tally .yes vs * 3 ≥ 2 * (tally .yes vs + tally .no vs + tally .abstain vs)) := by
  decide

/-! ## Arts. 21–22 — general meeting: convening and agenda -/

/-- Source: DL 2/2005 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Source: DL 2/2005 [anexo] art. 22
(vigor 1900-01-01). Shareholders (alone or together) holding shares of at least 5 % of the capital. -/
def holdsFivePercent (shares capital : Nat) : Bool := 100 * shares ≥ 5 * capital

inductive Requester21 | boardOfDirectors | direccao | conselhoGeral | shareholders (shares : Nat) | other
  deriving DecidableEq, Repr

/-- Source: DL 2/2005 [anexo] art. 21 n.º 1 (vigor 1900-01-01). The chair must convene when the law so
requires or on request of the board, the direcção, the conselho geral or holders of ≥ 5 % of capital. -/
def chairMustConvene21 (capital : Nat) (lawRequires : Bool) (r : Option Requester21) : Bool :=
  lawRequires ||
  match r with
  | some .boardOfDirectors | some .direccao | some .conselhoGeral => true
  | some (.shareholders s) => holdsFivePercent s capital
  | _ => false

inductive DirectConvener | supervisoryBody | conselhoGeral | court
  deriving DecidableEq, Repr

/-- Source: DL 2/2005 [anexo] art. 21 n.º 2 (vigor 1900-01-01). The supervisory body, the conselho geral or
the court may convene directly (as the law provides: input) when the chair has not convened within 15
days of the request. -/
def mayConveneDirectly21 (_who : DirectConvener) (lawProvides : Bool)
    (requestDay today : Nat) (chairConvened : Bool) : Bool :=
  lawProvides && !chairConvened && today > requestDay + 15

/-- Source: DL 2/2005 [anexo] art. 22 (vigor 1900-01-01). Holders of ≥ 5 % may ask for items to be added to
the agenda of a meeting already convened or to be convened. -/
def mayAddAgendaItems22 (shares capital : Nat) : Bool := holdsFivePercent shares capital

/-- The 5 % threshold is reached by aggregation: two holders below 5 % each may jointly qualify. -/
theorem aggregation_matters :
    holdsFivePercent 3 100 = false ∧ holdsFivePercent (3 + 3) 100 = true := by decide

theorem fivePercent_monotone (s t c : Nat) (h : s ≤ t) (hs : holdsFivePercent s c = true) :
    holdsFivePercent t c = true := by
  simp [holdsFivePercent] at *; omega

end Law.Acts.DL_2_2005.P007
