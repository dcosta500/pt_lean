import Law.Common
import Law.Majorias.Votes
import Law.Prazos.Auxiliares
import Law.Prazos.Counting

/-!
# Varios batch 1786: Lei 118/2019 art. 14, DL 11/2023 art. 34, DLR 19/2008/A (Parque Natural de São Miguel
# bodies), DL 135/1999 (modernização administrativa), Lei 2/2013 (associações públicas profissionais)

## Articles formalized
* Lei 118/2019 art. 14 (entry into force 60 days after publication 2019-09-17).
* DL 11/2023 art. 34 (n.os 2-3: execution deadlines per alínea of n.º 1 — a), f), g) by 2023-07-01; b)-e) by
  2024-01-01).
* DLR 19/2008/A arts. 38 (management board: 3 members, substitution of the director, designation chain for the
  municipal vogal, 3-year renewable mandate, meetings, director's casting vote), 40 (advisory council of 15 members,
  extraordinary meeting on request of at least one third), 44 (planning process starts within one year of entry into
  force; entry into force from art. 48, read in the DB).
* DL 135/1999 arts. 15 (convocations: no vague subject, ≥ 8 business days' notice, day/hour/place), 22 (n.º 2
  electronic means unless excused; n.º 9 duty to inform of the expected response time beyond one month), 28-B
  (certificate of tacit approval: conditions, 3- and 8-business-day periods, sufficient grounds, unpaid fees, free),
  32 (simple copy suffices; original only by special law or founded doubts, with ≥ 5 business days), 38 (n.º 5 a)
  reply within 15 days), 39 (identified correspondence; 15-day reply of type a), b) or c)).
* Lei 2/2013 arts. 3 (cumulative conditions, prior procedures, ≥ 60-day consultation, one association per
  profession), 43 (State financing conditions; fee deliberation by absolute majority on executive proposal and study;
  tax-execution collection for quotas and fees), 45 (n.os 5-7 tacit homologation after 90 days, 45-day request,
  10-day answer), 48 (report by 31 March, committee appraisal by 30 June), 50 (installing commissions ≤ 1 year),
  53 (n.os 3, 5, 7-9: 30- and 90-day deadlines from the first business day after publication, one-year cessation,
  compulsory sanction €500-€100 000/day, ≤ €3 000 000, ≤ 30 days), 55 (entry into force 30 days after publication
  2013-01-10, except art. 53 n.os 3 and 5).

Triaged: DL 11/2023 art. 1 (object), Lei 35/1994 art. 2 (sense of a legislative authorisation).

## Modelling choices and readings
* Counting rules. No act of the batch has a general rule of its own on periods, so each article
  follows the rule for its subject. In every one the day of the event is not counted.
  * DL 135/1999 arts. 38 n.º 5 a) and 39 n.º 2 (15 days) regulate how the Administration answers the
    citizens, and the CPA applies to that conduct (DL 4/2015 [anexo] art. 2 n.º 1): the period is
    suspended on Saturdays, Sundays and holidays, and an end on a day on which the service is closed
    moves to the next working day (art. 87 b), c) and f)). They are the same days as the "dias
    úteis" of arts. 15, 28-B and 32.
  * Lei 2/2013 art. 4 n.º 2 a) (vigor 1900-01-01) sends what it does not regulate on the
    associations' «atribuições» and «exercício dos poderes públicos» to the «Código do Procedimento
    Administrativo, com as necessárias adaptações». So the days of art. 45 n.os 5 to 7 and of art.
    53 n.º 3 are days of the CPA, and the 31 March of art. 48 n.º 1 moves if the service is closed.
    The homologation is itself an administrative act, so the CPA also applies to it directly (art. 2
    n.º 1). In 2013 the code was that of DL 442/1991 [anexo], whose art. 72 has the same rules.
  * Lei 2/2013 art. 53 n.º 5 is the Government's initiative before the Assembleia da República,
    which is not administrative activity: the Código Civil applies (DL 47344/1966 [anexo] arts. 279
    b) and e) and 296), with consecutive days and a transfer if the end is a Sunday or a holiday.
  * DL 11/2023 art. 34 has fixed dates to carry out measures, not for an act before a service: no
    transfer. The rule «contam-se nos termos previstos no CPA» of [anexo12] art. 46 is that of the
    DL 151-B/2013 republished there, and does not reach the articles of the decree.
  * The other times are not periods for an act before a service either, so their end is not
    transferred and may be a Sunday or a holiday: one year to start the plan (DLR 19/2008/A art.
    44), to install the bodies and to cease activities (Lei 2/2013 arts. 50 and 53 n.º 7), the
    mandates, and the appraisal in the parliamentary committee by 30 June (art. 48 n.º 2). The 60
    days of public consultation of art. 3 n.º 2 c) and the 30 of the sanction of art. 53 n.º 9 are
    consecutive.
  * "N dias após a publicação" (entry into force) is publication + N calendar days, without
    transfer.
* Years are added on the calendar (`addYears`, clamping 29 February).
* Publication dates are those in the DB headers: Lei 118/2019 2019-09-17, DLR 19/2008/A 2008-07-08, Lei 2/2013
  2013-01-10.
* In DL 135/1999 arts. 15 and 28-B the business days are an input `isBD : Date → Bool`, and in
  art. 32 n.º 2 a number (holidays are not in the text). Arts. 38 and 39, and Lei 2/2013 arts. 45,
  48 and 53, take a calendar `C : Cal`, which has the holidays. "Antecedência mínima de oito dias
  úteis" (DL 135/1999 art. 15 n.º 3) counts business days strictly between the convocation and the
  appearance day.
* Lei 2/2013 art. 43 n.º 3 «maioria absoluta»: the base (members in office or members present) is not stated;
  both readings are given (`feeDeliberationOk` takes the base as a parameter).
* Lei 2/2013 art. 45 n.º 7 «não se suspendendo o prazo previsto no n.º 5, salvo se este prazo for ultrapassado»:
  «este prazo» is read as the association's 10-day answer period (the 90-day period cannot be suspended after it is
  exceeded); the 90-day period is suspended for the days of delay (of the CPA) beyond the 10th.
* Judgement facts ("dúvidas fundadas", "interesse público de especial relevo", "adequada, necessária e
  proporcional", consensus of the municipalities) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* DL 135/1999 art. 28-B n.º 6 a) (period for tacit approval not elapsed) can never be decisive: n.º 5 a) already
  requires the requirements for tacit approval to be met, which includes the elapsed period
  (`art28B_ground_a_redundant`). Whether a timely express refusal blocks the certificate when the competent body is
  silent (n.º 5 b) ii)) depends on whether «requisitos para a formação de deferimento tácito» in n.º 5 a) includes the
  absence of a timely express act; the two readings differ exactly in that case (`art28B_readings_differ`). N.º 12
  keeps annulment open, so this is recorded as a note.
* Lei 2/2013 art. 53 n.º 9: the cumulative cap of €3 000 000 equals 30 days × €100 000, so it never binds once the
  30-day and daily limits hold (`art53_cumulative_cap_redundant`). Harmless redundancy.
* Lei 2/2013 art. 53 n.º 3 starts counting before entry into force (art. 55 exempts it), and its
  30-day period ends on 22 February 2013, after the entry into force (`art53_windows_example`).
* DLR 19/2008/A art. 40: with 15 members, one third is 5 (`art40_extraordinary_threshold`).

## Left out
DLR 19/2008/A art. 38 n.º 9 (regime of DLR 13/2007/A art. 20, not read), n.os 12-15 (equivalence and
accumulation of the director's post, logistics); DL 135/1999 art. 22 n.os 1, 3-8 (best-practice duties without
a decidable condition); Lei 2/2013 art. 45 n.os 1-4, 8 and art. 48 n.os 3-4 (nature of the tutelage, duties to
inform).
-/

namespace Law.Acts.Varios.P1786

open Law
open Law.Prazos (Cal addC cpaEnd ccEnd dentroDeDiasUteis porData roll pt)

/-! ## Shared helpers -/

/-- Add `k` calendar years, clamping 29 February to 28 February in non-leap years. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Number of business days strictly between `a` and `b`. -/
def bdStrictlyBetween (isBD : Date → Bool) (a b : Date) : Nat :=
  ((List.range (b.toDays - a.toDays - 1)).filter (fun i => isBD (Date.ofDays (a.toDays + 1 + i)))).length

/-- Weekdays only (no holidays), used for examples. -/
def weekdayBD (t : Date) : Bool := decide (t.weekday < 5)

/-! ## Lei 118/2019 -/

/-- Publication date of Lei 118/2019 (DR n.º 178/2019, 2019-09-17), from the DB header. -/
def lei118Publication : Date := ⟨2019, 9, 17⟩

/-- Source: Lei 118/2019 [decreto] art. 14 (vigor 1900-01-01). The law enters into force 60 days after publication. -/
def lei118EntryIntoForce : Date := lei118Publication.addDays 60

example : lei118EntryIntoForce = ⟨2019, 11, 16⟩ := by decide +kernel

/-! ## DL 11/2023 -/

/-- The administrative measures of DL 11/2023 art. 34 n.º 1. -/
inductive Measure | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- Source: DL 11/2023 [decreto] art. 34 n.os 2 e 3 (vigor 1900-01-01). Execution deadline of each measure of n.º 1: a), f), g) by 2023-07-01; b), c), d), e) by 2024-01-01. -/
def art34Deadline : Measure → Date
  | .a | .f | .g => ⟨2023, 7, 1⟩
  | .b | .c | .d | .e => ⟨2024, 1, 1⟩

/-- Source: DL 11/2023 [decreto] art. 34 n.os 2 e 3 (vigor 1900-01-01). A measure is executed in time iff executed on or before its deadline. -/
def art34Timely (m : Measure) (executed : Date) : Bool := decide (executed ≤ art34Deadline m)

/-! ## DLR 19/2008/A — Parque Natural (São Miguel) -/

/-- Publication date of DLR 19/2008/A (DR n.º 130/2008, 2008-07-08), from the DB header. -/
def dlr19Publication : Date := ⟨2008, 7, 8⟩

/-- Source: DLR 19/2008/A [decreto] art. 48 (vigor 1900-01-01). Entry into force the day after publication. -/
def dlr19EntryIntoForce : Date := dlr19Publication.addDays 1

/-- Source: DLR 19/2008/A [decreto] art. 44 (vigor 1900-01-01). The elaboration of the protected-area management plan must start within one year of entry into force. -/
def art44StartTimely (started : Date) : Bool := decide (started ≤ addYears dlr19EntryIntoForce 1)

example : addYears dlr19EntryIntoForce 1 = ⟨2009, 7, 9⟩ := by decide +kernel

/-- Source: DLR 19/2008/A [decreto] art. 38 n.º 1 (vigor 1900-01-01). The management board has a director, who presides, and two vogais. -/
def art38BoardSize : Nat := 1 + 2

/-- A vogal of the management board, with seniority (`seniority` larger = older in office). -/
structure Vogal where
  id : Nat
  seniority : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 19/2008/A [decreto] art. 38 n.º 2 (vigor 1900-01-01). The director's substitute: the vogal the director indicated, failing that the most senior vogal. -/
def art38Substitute (indicated : Option Vogal) (v1 v2 : Vogal) : Vogal :=
  match indicated with
  | some v => v
  | none => if v2.seniority > v1.seniority then v2 else v1

/-- Who ends up indicating the municipal vogal. -/
inductive Designator | sixMunicipalities | amism | localAdminMember
  deriving DecidableEq, Repr

/-- Source: DLR 19/2008/A [decreto] art. 38 n.os 4, 6 e 7 (vigor 1900-01-01). The municipal vogal is indicated jointly by the six municipalities of São Miguel; without consensus or indication, by AMISM; if AMISM does not indicate within the period fixed, by the member of the Regional Government for local administration. -/
def art38MunicipalVogalDesignator (municipalitiesAgreedAndIndicated amismIndicatedInTime : Bool) : Designator :=
  if municipalitiesAgreedAndIndicated then .sixMunicipalities
  else if amismIndicatedInTime then .amism
  else .localAdminMember

/-- Source: DLR 19/2008/A [decreto] art. 38 n.º 8 (vigor 1900-01-01). Mandates last three years, renewable for equal periods: end of the `k`-th renewal of a mandate starting at `start`. -/
def art38MandateEnd (start : Date) (renewals : Nat) : Date := addYears start (3 * (renewals + 1))

/-- Source: DLR 19/2008/A [decreto] art. 38 n.º 10 (vigor 1900-01-01). Extraordinary meetings: convened by the director, on own initiative or at the request of one vogal. -/
def art38ExtraordinaryMeeting (directorInitiative vogalRequests : Nat) : Bool :=
  decide (0 < directorInitiative) || decide (1 ≤ vogalRequests)

/-- Source: DLR 19/2008/A [decreto] art. 38 n.º 11 (vigor 1900-01-01). Deliberation of the board: passes on more votes for than against; on a tie the director's casting vote decides. -/
def art38Passes (votesFor votesAgainst : Nat) (directorVotesFor : Bool) : Bool :=
  if votesFor > votesAgainst then true
  else if votesFor = votesAgainst then directorVotesFor
  else false

/-- With three members all voting, a tie is impossible; the casting vote matters only with an abstention or absence. -/
theorem art38_casting_vote_needs_abstention (f a : Nat) (h : f + a = art38BoardSize) (d : Bool) :
    art38Passes f a d = decide (f > a) := by
  unfold art38BoardSize at h
  unfold art38Passes
  by_cases h1 : f > a
  · simp [h1]
  · have : f ≠ a := by omega
    simp [h1, this]

/-- Source: DLR 19/2008/A [decreto] art. 40 n.º 1 (vigor 1900-01-01). The advisory council has 15 members (alíneas a) to p), no k)); the ONGA and farmers' representatives rotate with one-year mandates. -/
def art40CouncilSize : Nat := 15

/-- Source: DLR 19/2008/A [decreto] art. 40 n.º 2 (vigor 1900-01-01). Ordinary meetings twice a year; extraordinary when convened by the president on own initiative or at the request of at least one third of the members. -/
def art40ExtraordinaryMeeting (presidentInitiative : Bool) (requesting : Nat) : Bool :=
  presidentInitiative || decide (3 * requesting ≥ art40CouncilSize)

/-- Source: DLR 19/2008/A [decreto] art. 40 n.º 2 (vigor 1900-01-01). Two ordinary meetings per year. -/
def art40OrdinaryMeetingsPerYear : Nat := 2

/-- Five members suffice, four do not. -/
theorem art40_extraordinary_threshold (n : Nat) : art40ExtraordinaryMeeting false n = true ↔ 5 ≤ n := by
  simp [art40ExtraordinaryMeeting, art40CouncilSize]; omega

/-! ## DL 135/1999 -/

/-- A convocation or notice to a citizen. -/
structure Convocation where
  issued : Date
  appearance : Date
  vagueSubject : Bool       -- «assunto do seu interesse», «processo pendente» or similar
  statesDayHourPlace : Bool
  otherMeansExhausted : Bool
  deriving Repr

/-- Source: DL 135/1999 [decreto] art. 15 n.º 2 (vigor 1900-01-01). A convocation with a vague subject is deemed nonexistent. -/
def art15Exists (c : Convocation) : Bool := !c.vagueSubject

/-- Source: DL 135/1999 [decreto] art. 15 n.os 1 e 3 (vigor 1900-01-01). A convocation is regular iff other means were exhausted, it exists (n.º 2), it gives at least eight business days' notice and states the day, hour and exact place. -/
def art15Regular (isBD : Date → Bool) (c : Convocation) : Bool :=
  c.otherMeansExhausted && art15Exists c && decide (8 ≤ bdStrictlyBetween isBD c.issued c.appearance) &&
    c.statesDayHourPlace

/-- On weekdays, a convocation issued on a Monday for the Wednesday of the second week after is too short (7 business days in between), one for the Thursday suffices. -/
example : bdStrictlyBetween weekdayBD ⟨2026, 12, 7⟩ ⟨2026, 12, 17⟩ = 7 ∧
    bdStrictlyBetween weekdayBD ⟨2026, 12, 7⟩ ⟨2026, 12, 18⟩ = 8 := by decide +kernel

/-- Source: DL 135/1999 [decreto] art. 22 n.º 2 (vigor 2014-05-18). Internal written communications use electronic means unless impossible, inefficient, or justified by well-founded public interest. -/
def art22ElectronicRequired (impossible inefficient publicInterest : Bool) : Bool :=
  !(impossible || inefficient || publicInterest)

/-- Source: DL 135/1999 [decreto] art. 22 n.º 9 (vigor 2014-05-18). Services must inform the user in writing of the expected response time whenever the expected resolution period exceeds one month. -/
def art22MustInformResponseTime (submitted expectedResolution : Date) : Bool :=
  decide (addMonths submitted 1 < expectedResolution)

/-- Answer of the competent body to the art. 28-B n.º 3 information request. -/
inductive BodyAnswer
  | confirmsNoExpressAct
  | silent                    -- no answer within 3 business days
  | groundsNotElapsed         -- n.º 6 a)
  | groundsExpressRefusal     -- n.º 6 b)
  | insufficientGrounds       -- other grounds, not sufficient under n.º 6
  deriving DecidableEq, Repr

/-- Source: DL 135/1999 [decreto] art. 28-B n.º 3 e n.º 5 b) ii) (vigor 1900-01-01). The body is
silent if it does not answer within three business days of receiving the request. A statement from
before the request is not an answer to it («após a receção do pedido de informação»). -/
def art28BSilent (isBD : Date → Bool) (requestReceived : Date) (answered : Option Date) : Bool :=
  match answered with
  | none => true
  | some d => decide (d < requestReceived) ||
      !dentroDeDiasUteis (porData isBD) requestReceived 3 d

/-- Request received on Wednesday 9 December 2026: a statement of the day before leaves the body
silent, and an answer on the same day does not. -/
example : art28BSilent weekdayBD ⟨2026, 12, 9⟩ (some ⟨2026, 12, 8⟩) = true ∧
    art28BSilent weekdayBD ⟨2026, 12, 9⟩ (some ⟨2026, 12, 9⟩) = false := by decide +kernel

/-- Request received on Tuesday, 6 January 2026: the last day to answer is Friday the 9th. -/
example : [9, 10].map (fun d => art28BSilent weekdayBD ⟨2026, 1, 6⟩ (some ⟨2026, 1, d⟩)) =
    [false, true] := by decide +kernel

/-- Source: DL 135/1999 [decreto] art. 28-B n.os 2, 5, 6 e 7 (vigor 1900-01-01). The certificate is issued iff the scanned initial application was delivered, the requirements for tacit approval are met (n.º 5 a)), and the body confirms no express act, stays silent, or gives no sufficient ground (n.º 6). Unpaid fees are irrelevant (n.º 7: not an input). -/
def art28BIssue (scannedCopy requirementsMet : Bool) (ans : BodyAnswer) : Bool :=
  scannedCopy && requirementsMet &&
    match ans with
    | .confirmsNoExpressAct | .silent | .insufficientGrounds => true
    | .groundsNotElapsed | .groundsExpressRefusal => false

/-- Source: DL 135/1999 [decreto] art. 28-B n.º 5 (vigor 1900-01-01). The certificate is issued
within eight business days after receipt of the request, and not before it. -/
def art28BIssueTimely (isBD : Date → Bool) (received issued : Date) : Bool :=
  decide (received ≤ issued) &&
    dentroDeDiasUteis (porData isBD) received 8 issued

/-- Request received on Tuesday, 6 January 2026: the last day to issue is Friday the 16th. -/
example : [16, 17].map (fun d => art28BIssueTimely weekdayBD ⟨2026, 1, 6⟩ ⟨2026, 1, d⟩) =
    [true, false] := by decide +kernel

/-- Source: DL 135/1999 [decreto] art. 28-B n.º 10 (vigor 1900-01-01). The certificate is free. -/
def art28BFee : Cents := 0

/-- Ground n.º 6 a) is never decisive: the requirements of n.º 5 a) include the elapsed period, so when the ground
is true (`elapsed = false`) the certificate is refused whatever the body answers. -/
theorem art28B_ground_a_redundant (copy elapsed other : Bool) (h : elapsed = false) (ans : BodyAnswer) :
    art28BIssue copy (elapsed && other) ans = false := by
  subst h; cases copy <;> cases ans <;> rfl

/-- Two readings of n.º 5 a): "requirements" with or without the absence of a timely express refusal. They differ exactly when the body is silent but a timely refusal exists. -/
def art28BIssueBroad (copy procedural timelyRefusal : Bool) (ans : BodyAnswer) : Bool :=
  art28BIssue copy (procedural && !timelyRefusal) ans

theorem art28B_readings_differ :
    art28BIssue true true .silent = true ∧ art28BIssueBroad true true true .silent = false := by decide

/-- Source: DL 135/1999 [decreto] art. 32 n.os 1 e 2 (vigor 1900-01-01). A simple copy suffices; the original or an authenticated document may be required only by special law or, for checking, on founded doubts. -/
def art32MayRequireOriginal (specialLaw foundedDoubts : Bool) : Bool := specialLaw || foundedDoubts

/-- Source: DL 135/1999 [decreto] art. 32 n.º 2 (vigor 1900-01-01). The period fixed for showing the original must be at least five business days. -/
def art32PeriodValid (businessDays : Nat) : Bool := decide (5 ≤ businessDays)

/-- Source: DL 135/1999 [decreto] art. 38 n.º 5 a) (vigor 2017-06-22); DL 4/2015 [anexo] art. 87
(vigor 1900-01-01). The service replies to a complaint, with justification and measures, within at
most 15 days. -/
def art38ReplyTimely (C : Cal) (received replied : Nat) (justified : Bool) : Bool :=
  justified && decide (received ≤ replied) && decide (replied ≤ cpaEnd C false received 15)

/-- Content of the 15-day reply of art. 39 n.º 2. -/
inductive ReplyKind | finalDecision | interimInformation | liminalRejection
  deriving DecidableEq, Repr

/-- Source: DL 135/1999 [decreto] art. 39 n.os 1 e 2 (vigor 2014-05-18); DL 4/2015 [anexo] art. 87
(vigor 1900-01-01). Correspondence from identified authors must get, within 15 days, a final
decision (when complexity and workload allow), interim information, or a liminal rejection (when the
law so provides); anonymous correspondence is outside the duty. -/
def art39Compliant (C : Cal) (authorIdentified : Bool) (received : Nat)
    (reply : Option (Nat × ReplyKind)) (decisionFeasible rejectionByLaw : Bool) : Bool :=
  !authorIdentified ||
    match reply with
    | none => false
    | some (day, k) =>
      decide (received ≤ day) && decide (day ≤ cpaEnd C false received 15) &&
        match k with
        | .finalDecision => decisionFeasible
        | .interimInformation => true
        | .liminalRejection => rejectionByLaw

/-! ## Lei 2/2013 — associações públicas profissionais -/

/-- Source: Lei 2/2013 [corpo] art. 3 n.º 1 (vigor 2023-04-27). A public professional association may be constituted only if a), b) and c) all hold. -/
def art3MayConstitute (specialPublicInterest proportionate professionMeetsArt2 : Bool) : Bool :=
  specialPublicInterest && proportionate && professionMeetsArt2

/-- Source: Lei 2/2013 [corpo] art. 3 n.º 2 (vigor 2023-04-27). Prior procedures: independent study, hearing of representative associations and opinions, and public consultation of at least 60 days with the study. -/
def art3ProceduresDone (study hearing : Bool) (consultationDays : Nat) : Bool :=
  study && hearing && decide (60 ≤ consultationDays)

/-- Source: Lei 2/2013 [corpo] art. 3 n.º 3 (vigor 2023-04-27). Each regulated profession has exactly one association; one association may cover several professions with a common technical or scientific base. -/
def art3OneAssociationPerProfession (associationsOf : List Nat) : Bool := decide (associationsOf.length = 1)

/-- Source: Lei 2/2013 [corpo] art. 43 n.º 2 (vigor 1900-01-01). The State may finance an association only as consideration for determined services, set by protocol and outside its legal duties. -/
def art43StateMayFinance (determinedServices protocol outsideLegalDuties : Bool) : Bool :=
  determinedServices && protocol && outsideLegalDuties

/-- Base of the absolute majority in art. 43 n.º 3 (not stated by the text). -/
inductive MajorityBase | membersInOffice | membersPresent
  deriving DecidableEq, Repr

/-- Source: Lei 2/2013 [corpo] art. 43 n.º 3 (vigor 1900-01-01). Fees and charges are approved by the representative assembly by absolute majority, on proposal of the executive body and on the basis of a supporting study. `members` = members in office, `present`, `votesFor`. -/
def art43FeeDeliberationOk (base : MajorityBase) (members present votesFor : Nat)
    (executiveProposal study : Bool) : Prop :=
  executiveProposal = true ∧ study = true ∧
    match base with
    | .membersInOffice => Law.Majorias.Votes.absEff members votesFor
    | .membersPresent => Law.Majorias.Votes.absPresent present votesFor

/-- The two readings of the base differ: 30 of 50 present in an assembly of 100 suffice on one, not the other. -/
theorem art43_majority_readings_differ :
    art43FeeDeliberationOk .membersPresent 100 50 30 true true ∧
      ¬ art43FeeDeliberationOk .membersInOffice 100 50 30 true true := by
  simp [art43FeeDeliberationOk, Law.Majorias.Votes.absEff, Law.Majorias.Votes.absPresent]

/-- Revenues of art. 43 n.º 1. -/
inductive Revenue | quotas | fees | assetIncome | inheritances | other
  deriving DecidableEq, Repr

/-- Source: Lei 2/2013 [corpo] art. 43 n.º 4 (vigor 1900-01-01). Credits from quotas and fees (n.º 1 a) and b)) are collected through tax execution proceedings. -/
def art43TaxExecution : Revenue → Bool
  | .quotas | .fees => true
  | _ => false

/-- Source: Lei 2/2013 [corpo] art. 45 n.º 7 (vigor 1900-01-01). Days (of the CPA, like
`answerDays`) by which the 90-day period of n.º 5 is suspended: the association's delay beyond its
10-day answer period (reading of «este prazo» as the 10-day period). -/
def art45Suspension (answerDays : Nat) : Nat := answerDays - 10

/-- Source: Lei 2/2013 [corpo] art. 45 n.os 5 e 7 and art. 4 n.º 2 a) (vigor 1900-01-01).
Regulations on traineeships, access exams and specialties take effect after homologation, deemed
given absent a contrary decision within 90 days of receipt (plus any suspension from a late answer).
Returns the last day for a contrary decision. -/
def art45TacitHomologationDay (C : Cal) (received : Date) (answerDays : Option Nat) : Nat :=
  cpaEnd C false received.toDays
    (90 + match answerDays with | some n => art45Suspension n | none => 0)

/-- Source: Lei 2/2013 [corpo] art. 45 n.º 6 and art. 4 n.º 2 a) (vigor 1900-01-01). The Government
member must request clarifications within 45 days of receipt, and not before it. -/
def art45RequestTimely (C : Cal) (received request : Date) : Bool :=
  decide (received.toDays ≤ request.toDays) &&
    decide (request.toDays ≤ cpaEnd C false received.toDays 45)

/-- An answer within the 10 days leaves the 90-day period untouched. -/
theorem art45_timely_answer_no_suspension (C : Cal) (r : Date) (n : Nat) (h : n ≤ 10) :
    art45TacitHomologationDay C r (some n) = cpaEnd C false r.toDays 90 := by
  simp [art45TacitHomologationDay, art45Suspension, Nat.sub_eq_zero_of_le h]

/-- Source: Lei 2/2013 [corpo] art. 48 n.º 1 (vigor 2023-04-27) and art. 4 n.º 2 a) (vigor
1900-01-01). The annual report is presented to the Assembleia da República and the Government by 31
March of each year, or the next working day if the service is closed then. -/
def art48ReportTimely (C : Cal) (year : Nat) (presented : Date) : Bool :=
  decide (presented.toDays ≤ roll C.opn (Date.toDays ⟨year, 3, 31⟩))

/-- Source: Lei 2/2013 [corpo] art. 48 n.º 2 (vigor 2023-04-27). The competent parliamentary committee appraises the reports by 30 June of each year. -/
def art48AppraisalTimely (year : Nat) (appraised : Date) : Bool := decide (appraised ≤ ⟨year, 6, 30⟩)

/-- Source: Lei 2/2013 [corpo] art. 50 n.º 1 (vigor 1900-01-01). Installing commissions may exist until the bodies take office, for at most one year. -/
def art50CommissionLawful (installed today : Date) (bodiesTookOffice : Bool) : Bool :=
  !bodiesTookOffice && decide (today ≤ addYears installed 1)

/-- Publication date of Lei 2/2013 (DR n.º 7/2013, 2013-01-10), from the DB header. -/
def lei2Publication : Date := ⟨2013, 1, 10⟩

/-- Source: Lei 2/2013 [corpo] art. 55 (vigor 1900-01-01). Entry into force 30 days after publication, except art. 53 n.os 3 and 5. -/
def lei2EntryIntoForce : Date := lei2Publication.addDays 30

example : lei2EntryIntoForce = ⟨2013, 2, 9⟩ := by decide +kernel

/-- Source: Lei 2/2013 [corpo] art. 53 n.os 3 e 5 (vigor 1900-01-01). The «primeiro dia útil
seguinte ao da publicação», from which both periods run. -/
def art53Start (C : Cal) : Nat := addC C.biz lei2Publication.toDays 1

/-- Source: Lei 2/2013 [corpo] art. 53 n.º 3 and art. 4 n.º 2 a) (vigor 1900-01-01). Each existing
association presents its draft statute amendment to the Government within 30 days from the first
business day after publication: last day. -/
def art53n3Deadline (C : Cal) : Nat := cpaEnd C false (art53Start C) 30

/-- Source: Lei 2/2013 [corpo] art. 53 n.º 5; DL 47344/1966 [anexo] art. 279 (vigor 1900-01-01). The
Government presents the amendment proposals to the Assembleia within 90 days from the first business
day after publication: last day. -/
def art53n5Deadline (C : Cal) : Nat := ccEnd C (art53Start C) 90

/-- Both windows run from 11 January 2013: the one of n.º 3 ends on 22 February, after the entry
into force, and the one of n.º 5 on 11 April. -/
theorem art53_windows_example :
    art53n3Deadline pt = Date.toDays ⟨2013, 2, 22⟩ ∧
      art53n5Deadline pt = Date.toDays ⟨2013, 4, 11⟩ ∧
      lei2EntryIntoForce.toDays < art53n3Deadline pt := by
  decide +kernel

/-- Source: Lei 2/2013 [corpo] art. 53 n.º 7 (vigor 1900-01-01). Commercial activities beyond the association's purposes cease within one year of entry into force. -/
def art53n7Deadline : Date := addYears lei2EntryIntoForce 1

/-- Source: Lei 2/2013 [corpo] art. 53 n.os 8 e 9 (vigor 1900-01-01). A compulsory pecuniary sanction (daily amounts in cents, one per day) is lawful iff each daily amount is between €500 and €100 000, the total does not exceed €3 000 000 and it lasts at most 30 days. -/
def art53SanctionLawful (daily : List Cents) : Bool :=
  daily.all (fun x => decide (50000 ≤ x ∧ x ≤ 10000000)) && decide (daily.length ≤ 30) &&
    decide (daily.foldr (· + ·) 0 ≤ 300000000)

/-- Sum bound used for the redundancy of the cumulative cap. -/
theorem sum_le_of_all_le (l : List Int) (h : ∀ x ∈ l, x ≤ 10000000) :
    l.foldr (· + ·) 0 ≤ 10000000 * (l.length : Int) := by
  induction l with
  | nil => simp
  | cons x t ih =>
    have hx : x ≤ 10000000 := h x (by simp)
    have ht := ih (fun y hy => h y (by simp [hy]))
    simp only [List.foldr_cons, List.length_cons]
    omega

/-- The €3 000 000 cap never binds given the daily maximum and the 30-day maximum (note, not a finding). -/
theorem art53_cumulative_cap_redundant (daily : List Cents)
    (h1 : ∀ x ∈ daily, x ≤ 10000000) (h2 : daily.length ≤ 30) :
    daily.foldr (· + ·) 0 ≤ 300000000 := by
  have := sum_le_of_all_le daily h1
  have h3 : (daily.length : Int) ≤ 30 := by omega
  unfold Cents at *
  omega

end Law.Acts.Varios.P1786
