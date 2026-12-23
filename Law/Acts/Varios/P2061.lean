import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 2061: Aviso 50/2023 art. 6, Decretos 37/2001, 29/2003, 23-A/2004, 22/2009, 6/2011, 19/2012,
# 16/2021, 21/2026, Decreto do Governo 51/1984 art. 9, DLR 21/1985/M arts. 1, 3, DLR 3/1995/A art. 3,
# DLR 26/2001/M art. 3, DLR 2-A/2003/A arts. 10, 11, 13, 16, 18, DLR 22/2008/M art. 6

## Articles formalized
* Aviso 50/2023 [anexo] art. 6: recipient of the posting certificate (n.º 1), employer's request for consent before
  the end of the first 24 months (n.º 3), duty to report an early end of posting (n.º 5).
* Decreto 37/2001 art. 1 and Decreto 23-A/2004 art. 1: national mourning of three days / one day, from the
  effects dates given in their art. 2 (2001-09-12, 2004-09-08), read in this session.
* Decreto 29/2003 art. 2, Decreto 22/2009 art. 2, Decreto 19/2012 art. 2, Decreto 21/2026 art. 3: forest-regime
  exclusions that lapse (the parcel is reintegrated) if the intended use is not carried out within 2 / 5 / 6 / 5
  years; conditions on the removal of timber.
* Decreto 6/2011 [anexo] (Portugal-Qatar visa waiver) arts. 2, 3, 6, 10, 11: valid passport (>= 3 months left at
  exit), 90 days per semester from first entry, specimen-exchange deadlines, denunciation (3 months), entry into
  force (30 days after the last notification).
* Decreto 16/2021 art. 3: entry into force on the 90th day after two thirds of the Parties have deposited.
* Decreto do Governo 51/1984 art. 9: five-year term, tacit one-year renewals, denunciation at least 3 months before.
* DLR 21/1985/M art. 1 (alvará class values +40 % in Madeira), art. 3 (entry into force 30 days after publication).
* DLR 3/1995/A art. 3: 90-day declaration window from entry into force (publication date, art. 5 read in this
  session), dependence on the published list, 60-day request window from that list.
* DLR 26/2001/M art. 3: school year of at least 164 effective days.
* DLR 2-A/2003/A (SPRHI statutes) arts. 10, 13, 18 (composition and three-year terms), art. 11 (general meeting:
  10 % request threshold, 30-day notice, 51 % quorum for elections, simple majority, sole-shareholder written
  deliberation), art. 16 (board: monthly meetings, majority quorum, casting vote, representation).
* DLR 22/2008/M art. 6: entry into force seven days after publication.

## Modelling choices and readings
* Days are `Nat`; "N dias após" a date does not count that date (date + N). A term of N years/months "a contar de"
  a date ends on the corresponding day (inclusive); a day-31 start is clamped to the month's last day.
* "Nonagésimo dia após" (Decreto 16/2021) is date + 90. The date "em que dois terços das Partes tenham depositado"
  is the date of the deposit that first makes the count reach ceil(2n/3).
* Decreto 6/2011 art. 3: the semester is the six months from the first entry; the stay is allowed iff the days of
  presence in that semester are <= 90. Art. 2 a): "pelo menos, três meses" is inclusive.
* Decreto do Governo 51/1984 art. 9: "até 3 meses antes de expirar" is inclusive (counted back from
  the end of the period with `Law.Prazos.mesesAntes`, that day still stops the renewal); a later
  denunciation takes effect at the next period end.
* DLR 21/1985/M art. 1: the national class values are a parameter (not in the batch); the regional value is kept
  exact as national * 140 (hundredths of a cent), with no rounding, since the statute gives none.
* DLR 2-A/2003/A art. 11: capital shares are `Nat` amounts of capital; "pelo menos 10 %" and "pelo menos 51 %" are
  inclusive; "maioria dos votos dos accionistas presentes ou representados" is more than half of those votes.
  Art. 16: the board has three members (art. 13 n.º 1); quorum counts members physically present (n.º 2 says
  "presente"), votes count members present or represented (n.º 3); only the yes/no split is modelled.

## Findings
None.

## Notes (not findings)
* Art. 16 DLR 2-A/2003/A: with three members, two present form a quorum; if the president is absent the two
  vogais can tie 1-1 and art. 16 n.º 3 gives no casting vote (`tie_without_president_undecided`). Art. 13 n.º 3
  (substitution of the president) may carry the casting vote; this is a reading gap, not a contradiction.
  Also, one member present holding two proxies has three votes but no quorum (`proxies_do_not_make_quorum`).
* Aviso 50/2023 art. 6 n.º 4 "devolve um exemplar à instituição patronal" plainly means the employer
  ("entidade patronal" in n.º 3): a drafting slip with no effect.
* DLR 3/1995/A art. 3 carries vigor 1995-06-30 in the DB while art. 5 puts entry into force on publication
  (1995-03-22): the 90-day window closes on 1995-06-20 (`declaration_deadline`), before that vigor date (DB artefact).
* Decreto 22/2009 art. 2: the DB text runs n.ºs 1 to 3 together; read as three paragraphs.
* Decreto 6/2011 arts. 6 and 11 chain: the specimen exchange is due 60 days after the last notification
  (`specimen_exchange_60_days_after_last_notification`, checked on an example).

## Left out
Aviso 50/2023 art. 6 n.ºs 2, 4 (content and routing of forms); Decreto 19/2012 art. 2 n.ºs 1, 3 and Decreto
22/2009 art. 2 n.º 2 (revenue split "nos termos da lei", fire-defence duties); Decreto 6/2011 art. 2 b) (family
members: no rule in these articles uses it), art. 10 n.ºs 1, 2; DLR 2-A/2003/A art. 13 n.ºs 2, 3, art. 11 n.º 2
(form of the request). Nothing is triaged.
-/

namespace Law.Acts.Varios.P2061

open Law
open Law.Prazos (mesesAntes)

/-! ## Helpers -/

/-- The same calendar day `k` months later (clamped to the last day of the target month). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The same calendar day `k` years later (29 February maps to 28 February in a common year). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-! ## Aviso 50/2023 [anexo] art. 6 -/

/-- Who receives the posting certificate. -/
inductive Recipient where
  | employer | worker
  deriving DecidableEq, Repr

/-- Source: Aviso 50/2023 [anexo] art. 6 n.º 1 (vigor 1900-01-01). The certificate goes to the self-employed worker;
for an employee, to the employer, or to the worker if the worker asks for it. -/
def certificateRecipient (selfEmployed workerRequests : Bool) : Recipient :=
  if selfEmployed then .worker else if workerRequests then .worker else .employer

/-- Source: Aviso 50/2023 [anexo] art. 6 n.º 3 (vigor 1900-01-01). In the case of art. 8 n.º 2 of the Convention the
employer must ask for consent before the first 24-month period ends (strictly before its last day + 1). -/
def consentRequestTimely (postingStart request : Date) : Bool :=
  decide (request < addMonths postingStart 24)

/-- Source: Aviso 50/2023 [anexo] art. 6 n.º 5 (vigor 1900-01-01). The employer must report to the insuring
institution a posting that ends before its planned end date. -/
def mustReportEarlyEnd (plannedEnd actualEnd : Date) : Bool :=
  decide (actualEnd < plannedEnd)

/-! ## National mourning: Decreto 37/2001, Decreto 23-A/2004 -/

/-- Source: Decreto 37/2001 [corpo] art. 2 (vigor 1900-01-01). Effects from 12 September 2001. -/
def mourning2001Start : Date := ⟨2001, 9, 12⟩

/-- Source: Decreto 37/2001 [corpo] art. 1 (vigor 1900-01-01). National mourning for three days. -/
def inMourning2001 (d : Date) : Bool :=
  decide (mourning2001Start ≤ d) && decide (d < mourning2001Start.addDays 3)

/-- Source: Decreto 23-A/2004 [corpo] art. 2 (vigor 1900-01-01). Effects on 8 September 2004. -/
def mourning2004Day : Date := ⟨2004, 9, 8⟩

/-- Source: Decreto 23-A/2004 [corpo] art. 1 (vigor 1900-01-01). National mourning for one day. -/
def inMourning2004 (d : Date) : Bool :=
  decide (mourning2004Day ≤ d) && decide (d < mourning2004Day.addDays 1)

/-- The 2001 mourning covers exactly 12, 13 and 14 September. -/
theorem mourning2001_days :
    inMourning2001 ⟨2001, 9, 11⟩ = false ∧ inMourning2001 ⟨2001, 9, 12⟩ = true ∧
    inMourning2001 ⟨2001, 9, 14⟩ = true ∧ inMourning2001 ⟨2001, 9, 15⟩ = false := by decide

/-! ## Forest-regime exclusions that lapse -/

/-- Generic lapse rule: the excluded parcel returns to the forest regime on any day after the term of `years`
from `start` if the intended use was not carried out by the end of that term. -/
def reintegrated (start : Date) (years : Nat) (useDone : Option Date) (d : Date) : Bool :=
  let deadline := addYears start years
  let inTime := match useDone with
    | some u => decide (u ≤ deadline)
    | none => false
  !inTime && decide (deadline < d)

/-- Source: Decreto 29/2003 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Timber may be removed only after the regional
agriculture directorate has sold it and shared the revenue. -/
def timberRemovalAllowed2003 (soldAndShared : Bool) : Bool := soldAndShared

/-- Source: Decreto 29/2003 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Two years from publication (2003-07-18) to
carry out the road use of art. 1 n.º 3; otherwise the area returns to the three Alvas. -/
def reintegrated2003 (useDone : Option Date) (d : Date) : Bool :=
  reintegrated ⟨2003, 7, 18⟩ 2 useDone d

/-- Source: Decreto 22/2009 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Timber may be removed only after the
Autoridade Florestal Nacional has sold it. -/
def timberRemovalAllowed2009 (sold : Bool) : Bool := sold

/-- Source: Decreto 22/2009 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Five years from publication (2009-09-24) to
carry out the day-centre use; otherwise the area returns to the São Miguel e São Lourenço perimeter. -/
def reintegrated2009 (useDone : Option Date) (d : Date) : Bool :=
  reintegrated ⟨2009, 9, 24⟩ 5 useDone d

/-- Source: Decreto 19/2012 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Removal of timber requires prior
articulation with the Autoridade Florestal Nacional. -/
def timberRemovalAllowed2012 (priorArticulation : Bool) : Bool := priorArticulation

/-- Source: Decreto 19/2012 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Six years from the decree's entry into force
(a parameter: no entry-into-force article in the DB) to carry out the sports/leisure use of art. 1 n.º 2. -/
def reintegrated2012 (entryIntoForce : Date) (useDone : Option Date) (d : Date) : Bool :=
  reintegrated entryIntoForce 6 useDone d

/-- Source: Decreto 21/2026 [decreto] art. 3 n.ºs 1, 2 (vigor 1900-01-01). Five years from entry into force (a
parameter) to build the Serra da Freita interpretation centre; afterwards automatic reintegration, no new decree. -/
def reintegrated2026 (entryIntoForce : Date) (built : Option Date) (d : Date) : Bool :=
  reintegrated entryIntoForce 5 built d

/-- Carrying out the use on the last day of the term prevents reintegration forever. -/
theorem use_on_last_day_saves (start : Date) (n : Nat) (d : Date) :
    reintegrated start n (some (addYears start n)) d = false := by
  have h : addYears start n ≤ addYears start n := Nat.le_refl _
  simp [reintegrated, h]

/-- The 2003 area is reintegrated from 2005-07-19 if the road was never built. -/
theorem reintegrated2003_from :
    reintegrated2003 none ⟨2005, 7, 18⟩ = false ∧ reintegrated2003 none ⟨2005, 7, 19⟩ = true := by decide

/-! ## Decreto 6/2011 [anexo]: Portugal-Qatar visa waiver for diplomatic and special passports -/

/-- Source: Decreto 6/2011 [anexo] art. 2 a) (vigor 1900-01-01). A passport is valid if, on leaving the national
territory of a Party, it still has at least three months of validity. -/
def passportValid (exitDate expiry : Date) : Bool :=
  decide (addMonths exitDate 3 ≤ expiry)

/-- Source: Decreto 6/2011 [anexo] art. 3 n.ºs 1, 2 (vigor 1900-01-01). Visa-free entry for holders of a valid
diplomatic or special passport, staying at most 90 days in the semester counted from the first entry. -/
def visaFreeStayAllowed (diplomaticOrSpecial : Bool) (exitDate expiry : Date) (daysInSemester : Nat) : Bool :=
  diplomaticOrSpecial && passportValid exitDate expiry && decide (daysInSemester ≤ 90)

/-- Source: Decreto 6/2011 [anexo] art. 3 n.ºs 1, 2 (vigor 1900-01-01). The semester runs six months from the first
entry (into Qatar, or into the Schengen external border for Qatari holders). -/
def semesterEnd (firstEntry : Date) : Date := addMonths firstEntry 6

/-- Source: Decreto 6/2011 [anexo] art. 11 (vigor 1900-01-01). Entry into force 30 days after receipt of the last
notification. -/
def agreementEntryIntoForce (lastNotification : Date) : Date := lastNotification.addDays 30

/-- Source: Decreto 6/2011 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Specimens are exchanged up to 30 days after the
entry into force. -/
def specimenExchangeDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: Decreto 6/2011 [anexo] art. 6 n.º 2 (vigor 1900-01-01). A new or modified passport must be notified
at least 30 days before it enters circulation. -/
def newPassportNoticeTimely (notice circulation : Date) : Bool :=
  decide (notice.addDays 30 ≤ circulation)

/-- Source: Decreto 6/2011 [anexo] art. 10 n.º 3 (vigor 1900-01-01). After denunciation the Agreement ceases three
months after receipt of the notification. -/
def agreementCessation (receipt : Date) : Date := addMonths receipt 3

/-- Arts. 6 and 11 chained: the exchange deadline falls 60 days after the last notification (example across a
month and year boundary). -/
theorem specimen_exchange_60_days_after_last_notification :
    specimenExchangeDeadline (agreementEntryIntoForce ⟨2011, 12, 15⟩) = Date.addDays ⟨2011, 12, 15⟩ 60 ∧
    Date.addDays ⟨2011, 12, 15⟩ 60 = ⟨2012, 2, 13⟩ := by decide

/-! ## Decreto 16/2021 art. 3 -/

/-- Number of deposits equal to two thirds of `parties`, rounded up. -/
def twoThirds (parties : Nat) : Nat := (2 * parties + 2) / 3

/-- Source: Decreto 16/2021 [decreto] art. 3 (vigor 1900-01-01). The amendment enters into force on the 90th day
after the date on which two thirds of the Parties have deposited; `deposits` are the deposit dates in order. -/
def amendmentEntryIntoForce (parties : Nat) (deposits : List Date) : Option Date :=
  if twoThirds parties = 0 then none
  else (deposits[twoThirds parties - 1]?).map (·.addDays 90)

/-- `twoThirds` is the least count reaching two thirds. -/
theorem twoThirds_least (n : Nat) : 2 * n ≤ 3 * twoThirds n ∧ 3 * (twoThirds n - 1) < 2 * n ∨ n = 0 := by
  unfold twoThirds; omega

/-! ## Decreto do Governo 51/1984 art. 9 -/

/-- Source: Decreto do Governo 51/1984 [decreto] art. 9 (vigor 1900-01-01). End of the `k`-th period: five years,
then successive one-year renewals. -/
def periodEnd (start : Date) (k : Nat) : Date := addYears start (5 + k)

/-- Source: Decreto do Governo 51/1984 [decreto] art. 9 (vigor 1900-01-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. A written denunciation stops the renewal at the first
period end that is at least three months after it. Search over `fuel` periods. -/
def terminationDate (start denunciation : Date) (fuel : Nat) : Option Date :=
  ((List.range fuel).find? (fun k => decide (denunciation ≤ mesesAntes (periodEnd start k) 3))).map
    (periodEnd start)

/-- For a period that ends on 28 February 1990, the last day is 28 November: 30 November is late. -/
example : terminationDate ⟨1985, 2, 28⟩ ⟨1989, 11, 30⟩ 10 = some ⟨1991, 2, 28⟩ := by decide +kernel

/-- A denunciation exactly three months before the first end stops the renewal; one day later costs a year. -/
theorem denunciation_cliff :
    terminationDate ⟨1984, 8, 21⟩ ⟨1989, 5, 21⟩ 10 = some ⟨1989, 8, 21⟩ ∧
    terminationDate ⟨1984, 8, 21⟩ ⟨1989, 5, 22⟩ 10 = some ⟨1990, 8, 21⟩ := by decide +kernel

/-! ## DLR 21/1985/M -/

/-- Source: DLR 21/1985/M [corpo] art. 1 (vigor 1900-01-01). In Madeira the alvará class values are 40 % above the
national ones; the value is returned in hundredths of a cent (exact: national * 140). -/
def madeiraClassValueX100 (national : Cents) : Int := national * 140

/-- The regional value is never below the national value for non-negative amounts, and strictly above when positive. -/
theorem madeira_value_above (x : Cents) (h : 0 < x) : 100 * x < madeiraClassValueX100 x := by
  unfold madeiraClassValueX100 Cents at *; omega

/-- Source: DLR 21/1985/M [corpo] art. 3 (vigor 1900-01-01). In force 30 days after publication (1985-10-19). -/
def dlr21_1985EntryIntoForce : Date := Date.addDays ⟨1985, 10, 19⟩ 30

theorem dlr21_1985_in_force : dlr21_1985EntryIntoForce = ⟨1985, 11, 18⟩ := by decide

/-! ## DLR 3/1995/A art. 3 -/

/-- Source: DLR 3/1995/A [corpo] art. 5 (vigor 1900-01-01). In force on publication (1995-03-22). -/
def dlr3_1995EntryIntoForce : Date := ⟨1995, 3, 22⟩

/-- Source: DLR 3/1995/A [corpo] art. 3 n.ºs 1 to 3 (vigor 1995-06-30). Voluntary retirement requires a written
declaration within 90 days of entry into force, publication of the nominal list including the worker, and the
request within 60 days of that publication. -/
def voluntaryRetirementOk (declaration : Date) (listPublished : Option Date) (inList : Bool) (request : Date) : Bool :=
  decide (declaration ≤ dlr3_1995EntryIntoForce.addDays 90) &&
  match listPublished with
  | some p => inList && decide (p ≤ request) && decide (request ≤ p.addDays 60)
  | none => false

theorem declaration_deadline : dlr3_1995EntryIntoForce.addDays 90 = ⟨1995, 6, 20⟩ := by decide +kernel

/-! ## DLR 26/2001/M art. 3 -/

/-- Source: DLR 26/2001/M [decreto] art. 3 (vigor 1900-01-01). A Madeira school year has at least 164 effective days. -/
def schoolYearCompliant (effectiveDays : Nat) : Bool := decide (164 ≤ effectiveDays)

/-! ## DLR 2-A/2003/A [anexo]: SPRHI statutes -/

/-- Source: DLR 2-A/2003/A [anexo] art. 10 (vigor 1900-01-01). The general-meeting board (president and secretary)
is elected for three years. -/
def mesaMembers : Nat := 2

/-- Source: DLR 2-A/2003/A [anexo] art. 10 (vigor 1900-01-01). End of the three-year term of the general-meeting board. -/
def mesaTermEnd (election : Date) : Date := addYears election 3

/-- Source: DLR 2-A/2003/A [anexo] art. 13 n.º 1 (vigor 1900-01-01). Board of directors: president and two vogais,
three-year term, re-election allowed. -/
def boardMembers : Nat := 3

/-- Source: DLR 2-A/2003/A [anexo] art. 13 n.º 1 (vigor 1900-01-01). End of the board's three-year term. -/
def boardTermEnd (election : Date) : Date := addYears election 3

/-- Source: DLR 2-A/2003/A [anexo] art. 18 n.ºs 1, 2 (vigor 1900-01-01). The sole auditor and the alternate must be an
ROC or an ROC firm, elected for three years. -/
def auditorEligible (isRocOrSroc : Bool) : Bool := isRocOrSroc

/-- Source: DLR 2-A/2003/A [anexo] art. 18 n.ºs 1, 2 (vigor 1900-01-01). End of the auditor's three-year term. -/
def auditorTermEnd (election : Date) : Date := addYears election 3

/-- Source: DLR 2-A/2003/A [anexo] art. 11 n.º 1 (vigor 1900-01-01). Shareholders holding at least 10 % of the
capital may require a meeting. -/
def canRequireMeeting (requestersCapital totalCapital : Nat) : Bool :=
  decide (totalCapital ≤ 10 * requestersCapital)

/-- Source: DLR 2-A/2003/A [anexo] art. 11 n.º 1 (vigor 1900-01-01). One of the two yearly meetings is held within
three months after the close of the financial year. -/
def annualMeetingTimely (yearClose meeting : Date) : Bool :=
  decide (yearClose < meeting) && decide (meeting ≤ addMonths yearClose 3)

/-- Source: DLR 2-A/2003/A [anexo] art. 11 n.º 3 (vigor 1900-01-01). Notice by registered letter at least 30 days
ahead, stating the agenda. -/
def noticeValid (sent meeting : Date) (registeredLetterWithAgenda : Bool) : Bool :=
  registeredLetterWithAgenda && decide (sent.addDays 30 ≤ meeting)

/-- Source: DLR 2-A/2003/A [anexo] art. 11 n.º 4 (vigor 1900-01-01). Elections need shareholders with at least 51 %
of the capital present or represented. -/
def electionQuorum (presentCapital totalCapital : Nat) : Bool :=
  decide (51 * totalCapital ≤ 100 * presentCapital)

/-- Source: DLR 2-A/2003/A [anexo] art. 11 n.ºs 5, 6 (vigor 1900-01-01). A resolution passes by majority of the votes
present or represented (absent a qualified majority in the law); while the Region holds all shares, the Region's
representative writing it in the minutes suffices. -/
def gmResolutionPasses (regionSoleShareholder recordedByRegion : Bool) (votesFor votesPresent : Nat) : Bool :=
  (regionSoleShareholder && recordedByRegion) || decide (votesPresent < 2 * votesFor)

/-- A shareholder able to require a meeting alone (10 %) is far from the election quorum (51 %). -/
theorem request_threshold_below_quorum :
    canRequireMeeting 10 100 = true ∧ electionQuorum 50 100 = false ∧ electionQuorum 51 100 = true := by decide

/-- Outcome of a board vote. -/
inductive BoardOutcome where
  | approved | rejected | noQuorum | undecided
  deriving DecidableEq, Repr

/-- Source: DLR 2-A/2003/A [anexo] art. 16 n.ºs 2 to 4 (vigor 1900-01-01). Quorum: a majority of the three members
physically present; resolution by majority of votes of members present or represented (proxy by another director);
on a tie the president has the casting vote. -/
def boardVote (present : Nat) (presidentPresent presidentVotesYes : Bool) (yes no : Nat) : BoardOutcome :=
  if 2 * present ≤ boardMembers then .noQuorum
  else if no < yes then .approved
  else if yes < no then .rejected
  else if presidentPresent then (if presidentVotesYes then .approved else .rejected)
  else .undecided

/-- Source: DLR 2-A/2003/A [anexo] art. 16 n.º 1 (vigor 1900-01-01). The board meets at least once a month. -/
def monthlyMeetingRequirementMet (meetingsInMonth : Nat) : Bool := decide (1 ≤ meetingsInMonth)

/-- With the president present and a quorum, a board vote is always decided. -/
theorem president_present_always_decides (p y n : Nat) (pv : Bool) (hq : 2 ≤ p) :
    boardVote p true pv y n ≠ .undecided ∧ boardVote p true pv y n ≠ .noQuorum := by
  have hq' : ¬ 2 * p ≤ boardMembers := by unfold boardMembers; omega
  unfold boardVote
  simp only [hq', if_false, if_true]
  constructor <;> (repeat' split) <;> simp

/-- Two vogais present without the president can tie with no casting vote. -/
theorem tie_without_president_undecided : boardVote 2 false false 1 1 = .undecided := by decide

/-- One director holding two proxies has all three votes but no quorum. -/
theorem proxies_do_not_make_quorum : boardVote 1 true true 3 0 = .noQuorum := by decide

/-! ## DLR 22/2008/M art. 6 -/

/-- Source: DLR 22/2008/M [decreto] art. 6 (vigor 1900-01-01). In force seven days after publication (2008-06-23). -/
def dlr22_2008EntryIntoForce : Date := Date.addDays ⟨2008, 6, 23⟩ 7

theorem dlr22_2008_in_force : dlr22_2008EntryIntoForce = ⟨2008, 6, 30⟩ := by decide

end Law.Acts.Varios.P2061
