import Law.Common

/-!
# DL 418-B/1998, batch 007: Casa da Música / Porto 2001, S. A. — decree and statutes

## Articles formalized
* [decreto] art. 3 and [anexo] art. 3 (objecto): the Casa da Música building and music activities; works begun by
  Porto 2001, S. A., not concluded by 30 June 2002; ([anexo] n.º 3) holdings in limited-liability companies.
* [decreto] art. 4 and [anexo] art. 4 (capital): 41 814 996 € subscribed 36 344 996 € (State, 86,92 %) and
  5 470 000 € (Porto, 13,08 %); paid-up 9 726 558 € / 249 399 €; [anexo] n.ºs 3–4: the State remainder
  (26 618 438 €) under the yearly maxima 19 177 058 € (2000) and 7 441 375 € (2001); the Porto remainder
  (5 220 601 €) as 2 494 601 € in kind + 1 090 402 € in 2000 and 1 635 598 € in two equal instalments in 2001.
* [decreto] art. 7 (special regime): exemption from DL 59/99 choice-of-contractor procedures (until extinction of
  Porto 2001, S. A., and only under exceptional justified public interest); n.º 2 subjection kept for execution
  and guarantees when the contract so provides; n.º 4 no municipal licensing, Câmara opinion within 30 days;
  n.º 5 exemption from fees for use of the public domain, unless a municipal decision says otherwise.
* [decreto] art. 10 (information to the Ministers): documents at least 30 days before the annual general meeting;
  quarterly report of the fiscal único; yearly full audit by independent auditors.
* [anexo] art. 5 (shares): 41 814 996 shares of 1 € each; only public-law legal persons as shareholders;
  shares nominative and book-entry; non-voting preference shares within legal limits.
* [anexo] art. 10 n.º 2 (general meeting): majority of the votes of shareholders present or represented.
* [anexo] art. 12 (general meeting sessions): at least yearly; on request of the board, the fiscal único or
  shareholders holding at least 10 % of the capital.
* [anexo] art. 15 (board meetings): monthly; quorum of a majority of members present; majority of votes of members
  present or represented, chair's casting vote on a tie; representation by letter, at most one per director.

## Modelling choices and readings
* Money in cents (`Cents`). Dates are `Law.Date`; day periods compared through `Date.toDays`.
* "não estejam concluídas até 30 de Junho de 2002": a work concluded on 30 June 2002 is outside the objecto;
  an unfinished work (`none`) or one concluded later is inside.
* [anexo] art. 12: "pelo menos, 10% do capital social" read as `10 * held ≥ capital` (in shares of 1 €).
* [anexo] art. 10 n.º 2: majority of votes cast by those present or represented, `2 * favour > votesPresent`
  (abstentions count in the denominator). The "sempre que a lei não exija maior número" proviso is an input.
* [anexo] art. 15 n.º 2: quorum counts members physically present ("estiver presente"); the vote counts present
  and represented members. A resolution passes when favour > against, or on a tie when the chair votes in favour.
* [decreto] art. 7 n.º 5: "salvo decisão municipal em contrário" read literally as applying to all public domain
  (State or municipal); the narrower reading (only municipal domain) is also given and the two differ only on State
  domain (`art7_readings_differ`). Neither reading is shown to be wrong.
* Judgment inputs ("condições excepcionais de justificado interesse público", "necessidades da sociedade") are `Bool`s.

## Findings
None.

## Notes (not findings)
* The 86,92 % / 13,08 % shares are rounded: 36 344 996 / 41 814 996 rounds to 86,92 % to two decimals
  (`state_pct_rounded`), so the percentages and the euro amounts agree.
* [anexo] art. 4 n.º 3: the 2000 and 2001 maxima add up to 26 618 433 €, 5 € less than the 26 618 438 € remainder
  (`state_caps_short_by_5_euros`). No maximum is stated for later years, so the 5 € can be realized afterwards; this
  looks like an escudo-to-euro conversion residue and changes no rule.
* [anexo] art. 4 n.º 4 adds up exactly (`porto_schedule_exact`) and the two 2001 instalments are 817 799 € each.
* With the voting capital as subscribed, the State alone holds a majority (`state_alone_majority`) and either
  shareholder alone can require a general meeting (`porto_can_request_meeting`).
* [decreto] arts. 3 and 4 repeat [anexo] arts. 3 n.ºs 1–2 and 4 n.ºs 1–2 (DB keeps both texts); [decreto] art. 4
  n.ºs 3–4 (Direcção-Geral do Tesouro, representative by joint order) are organisational and carried as notes.
* Left out: [anexo] art. 10 n.º 1 list of competences (organisational); art. 7 n.º 3 prerogatives (no decidable
  condition beyond the indemnity right, kept as a note).
-/

namespace Law.Acts.DL_418_B_1998.P007

open Law

/-! ## Objecto -/

/-- Source: DL 418-B/1998 [decreto] art. 3 n.º 2 (vigor 2002-06-30). Cut-off date for works begun by Porto 2001, S. A. -/
def worksCutoff : Date := ⟨2002, 6, 30⟩

/-- Source: DL 418-B/1998 [anexo] art. 3 n.º 2 (vigor 2002-06-30). A work begun by Porto 2001, S. A., falls in the objecto
iff it was not concluded by 30 June 2002 (`none` = still unfinished). -/
def portoWorkInObject (startedByPorto2001 : Bool) (concludedOn : Option Date) : Bool :=
  startedByPorto2001 &&
    match concludedOn with
    | none => true
    | some d => decide (worksCutoff < d)

/-- Source: DL 418-B/1998 [anexo] art. 3 n.º 1 (vigor 2002-06-30). Activities of the objecto. -/
inductive Activity
  | casaDaMusicaWorks        -- empreitadas for the construction of the building
  | buildingUseAndManagement -- use, maintenance and management of the building
  | musicCulture             -- cultural activities in the field of music
  | porto2001Work (started : Bool) (concludedOn : Option Date)  -- n.º 2
  | holdingInLtdCompany      -- n.º 3 (anexo only)
  | other

/-- Source: DL 418-B/1998 [anexo] art. 3 n.ºs 1–3 (vigor 2002-06-30). Whether an activity is within the statutory objecto. -/
def inObject : Activity → Bool
  | .casaDaMusicaWorks | .buildingUseAndManagement | .musicCulture | .holdingInLtdCompany => true
  | .porto2001Work s c => portoWorkInObject s c
  | .other => false

/-- Source: DL 418-B/1998 [decreto] art. 3 n.ºs 1–2 (vigor 2002-06-30). The decree's own objecto (no n.º 3 holdings). -/
def inObjectDecree : Activity → Bool
  | .holdingInLtdCompany => false
  | a => inObject a

theorem concluded_on_cutoff_excluded : portoWorkInObject true (some worksCutoff) = false := by decide

theorem concluded_next_day_included : portoWorkInObject true (some ⟨2002, 7, 1⟩) = true := by decide

/-! ## Capital -/

/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 1 (vigor 2001-02-09). Share capital, in cents. -/
def capital : Cents := 4181499600
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 1 (vigor 2001-02-09). Capital subscribed by the State (86,92 %), in cents. -/
def stateSubscribed : Cents := 3634499600
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 1 (vigor 2001-02-09). Capital subscribed by the municipality of Porto (13,08 %). -/
def portoSubscribed : Cents := 547000000
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 1 (vigor 2001-02-09). Stated percentages, in milli-percent. -/
def statePct : Rate := 86920
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 1 (vigor 2001-02-09). Porto's stated percentage, in milli-percent. -/
def portoPct : Rate := 13080
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 2 (vigor 2001-02-09). Paid-up capital of the State. -/
def statePaid : Cents := 972655800
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 2 (vigor 2001-02-09). Paid-up capital of Porto. -/
def portoPaid : Cents := 24939900

/-- Source: DL 418-B/1998 [decreto] art. 4 n.ºs 1–2 (vigor 2001-02-09). The decree's capital figures, identical to the statutes. -/
def decreeCapital : Cents × Cents × Cents × Cents × Cents :=
  (capital, stateSubscribed, portoSubscribed, statePaid, portoPaid)

theorem subscriptions_add_up : stateSubscribed + portoSubscribed = capital := by decide
theorem pcts_add_up : statePct + portoPct = 100000 := by decide
/-- 36 344 996 / 41 814 996 rounds to 86,92 % (to 0,01 %): it lies in [86,915 %, 86,925 %). -/
theorem state_pct_rounded :
    capital * 86915 ≤ stateSubscribed * 100000 ∧ stateSubscribed * 100000 < capital * 86925 := by decide

/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 3 (vigor 2001-02-09). Remainder of the State subscription. -/
def stateRemainder : Cents := 2661843800
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 3 a)–b) (vigor 2001-02-09). Maximum State payment in a year (none stated
for other years). -/
def stateYearCap : Nat → Option Cents
  | 2000 => some 1917705800
  | 2001 => some 744137500
  | _ => none

/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 3 (vigor 2001-02-09). A State payment in `year` is lawful iff it does not
exceed that year's maximum (if any), keeps the cumulative total within the remainder, and answers the needs of the
company as defined by the board (`boardDefinedNeed`). -/
def statePaymentOk (year : Nat) (paidBefore amount : Cents) (boardDefinedNeed : Bool) : Bool :=
  boardDefinedNeed && decide (0 ≤ amount) && decide (paidBefore + amount ≤ stateRemainder) &&
    match stateYearCap year with
    | some cap => decide (amount ≤ cap)
    | none => true

theorem state_remainder_correct : stateSubscribed - statePaid = stateRemainder := by decide

/-- The 2000 and 2001 maxima leave 5 € of the State remainder that cannot be paid in those years. -/
theorem state_caps_short_by_5_euros : stateRemainder - (1917705800 + 744137500) = 500 := by decide

/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 4 (vigor 2001-02-09). Remainder of Porto's subscription. -/
def portoRemainder : Cents := 522060100
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 4 a) (vigor 2001-02-09). In kind in 2000: transfer of the Casa da Música land. -/
def portoInKind2000 : Cents := 249460100
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 4 a) (vigor 2001-02-09). Cash payment in 2000. -/
def portoCash2000 : Cents := 109040200
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 4 b) (vigor 2001-02-09). 2001 amount, in two equal instalments. -/
def porto2001 : Cents := 163559800
/-- Source: DL 418-B/1998 [anexo] art. 4 n.º 4 b) (vigor 2001-02-09). Each of the two 2001 instalments. -/
def porto2001Instalment : Cents := porto2001 / 2

theorem porto_remainder_correct : portoSubscribed - portoPaid = portoRemainder := by decide
theorem porto_schedule_exact : portoInKind2000 + portoCash2000 + porto2001 = portoRemainder := by decide
theorem porto_instalments_equal : 2 * porto2001Instalment = porto2001 ∧ porto2001Instalment = 81779900 := by decide

/-! ## Shares -/

/-- Source: DL 418-B/1998 [anexo] art. 5 n.º 1 (vigor 2001-02-09). Number of shares (nominal value 1 € = 100 cents). -/
def shareCount : Nat := 41814996
/-- Source: DL 418-B/1998 [anexo] art. 5 n.º 1 (vigor 2001-02-09). Nominal value per share, in cents. -/
def nominal : Cents := 100

theorem shares_match_capital : (shareCount : Int) * nominal = capital := by decide

/-- Source: DL 418-B/1998 [anexo] art. 5 n.ºs 2–4 (vigor 2001-02-09). Admission of a shareholder holding a share:
only public-law legal persons; shares must be nominative and book-entry. -/
def shareholdingValid (holderIsPublicLawLegalPerson nominative bookEntry : Bool) : Bool :=
  holderIsPublicLawLegalPerson && nominative && bookEntry

/-- Source: DL 418-B/1998 [anexo] art. 5 n.º 5 (vigor 2001-02-09). Non-voting preference shares may be issued only by a
general-meeting resolution and within the legal limits. -/
def preferenceIssueOk (gmResolution withinLegalLimits : Bool) : Bool := gmResolution && withinLegalLimits

/-! ## General meeting -/

/-- Source: DL 418-B/1998 [anexo] art. 12 (vigor 1900-01-01). Shareholders may require a meeting iff they hold at least
10 % of the capital (in shares). -/
def shareholdersMayRequest (sharesHeld : Nat) : Bool := decide (shareCount ≤ 10 * sharesHeld)

/-- Source: DL 418-B/1998 [anexo] art. 12 (vigor 1900-01-01). Who may require a general meeting. -/
def meetingRequestValid (byBoard byFiscalUnico : Bool) (sharesHeldByRequesters : Nat) : Bool :=
  byBoard || byFiscalUnico || shareholdersMayRequest sharesHeldByRequesters

/-- Source: DL 418-B/1998 [anexo] art. 12 (vigor 1900-01-01). The yearly minimum of meetings is met. -/
def yearlyMeetingsOk (meetingsInYear : Nat) : Bool := decide (1 ≤ meetingsInYear)

theorem threshold_exact : shareholdersMayRequest 4181500 = true ∧ shareholdersMayRequest 4181499 = false := by decide

theorem porto_can_request_meeting : shareholdersMayRequest 5470000 = true := by decide

/-- Source: DL 418-B/1998 [anexo] art. 10 n.º 2 (vigor 2002-06-30). A general-meeting resolution passes by a majority of
the votes of shareholders present or represented, unless the law requires more (`lawQuorumMet`). -/
def gmResolutionPasses (votesFavour votesPresent : Nat) (lawQuorumMet : Bool) : Bool :=
  decide (2 * votesFavour > votesPresent) && lawQuorumMet

/-- The State's 36 344 996 votes carry any ordinary resolution even if every share is present. -/
theorem state_alone_majority (present : Nat) (h : present ≤ shareCount) :
    gmResolutionPasses 36344996 present true = true := by
  simp [gmResolutionPasses, shareCount] at *; omega

/-! ## Board of directors -/

/-- Source: DL 418-B/1998 [anexo] art. 15 n.º 1 (vigor 2002-06-30). At least one ordinary meeting each month. -/
def monthlyMeetingOk (meetingsInMonth : Nat) : Bool := decide (1 ≤ meetingsInMonth)

/-- Source: DL 418-B/1998 [anexo] art. 15 n.ºs 3–4 (vigor 2002-06-30). Representation is valid iff by letter to the chair,
by another director who represents no other director. -/
def representationValid (byLetterToChair : Bool) (alreadyRepresenting : Nat) : Bool :=
  byLetterToChair && alreadyRepresenting == 0

/-- Source: DL 418-B/1998 [anexo] art. 15 n.º 2 (vigor 2002-06-30). A board resolution is valid iff a majority of the
members is present and favour exceeds against, or on a tie the chair votes in favour (casting vote). -/
def boardResolutionPasses (members present favour against : Nat) (chairFavours : Bool) : Bool :=
  decide (2 * present > members) &&
    (decide (favour > against) || (decide (favour = against) && chairFavours))

/-- Each present director casts their own vote and at most one by proxy (n.º 4), so votes ≤ 2 × present. -/
theorem board_votes_bound (present represented : Nat) (h : represented ≤ present) :
    present + represented ≤ 2 * present := by omega

/-- Without quorum nothing passes, whatever the votes. -/
theorem no_quorum_no_resolution (members present f a : Nat) (c : Bool) (h : 2 * present ≤ members) :
    boardResolutionPasses members present f a c = false := by
  simp [boardResolutionPasses]; omega

/-! ## Special regime (decree art. 7) -/

/-- Source: DL 418-B/1998 [decreto] art. 7 n.º 1 (vigor 2001-02-09). Exempt from DL 59/99 choice-of-contractor procedures
iff Porto 2001, S. A., is not yet extinct and exceptional justified public interest exists. -/
def procurementExempt (porto2001Extinct exceptionalPublicInterest : Bool) : Bool :=
  !porto2001Extinct && exceptionalPublicInterest

/-- Source: DL 418-B/1998 [decreto] art. 7 n.º 2 (vigor 2001-02-09). DL 59/99 still governs execution and guarantees of
works and supplies when the contract provides for its subsidiary application or the contractor's subordination to timely
completion. -/
def executionRegimeApplies (exempt contractProvidesSubsidiary contractSubordination : Bool) : Bool :=
  !exempt || contractProvidesSubsidiary || contractSubordination

/-- Source: DL 418-B/1998 [decreto] art. 7 n.º 4 (vigor 2001-02-09). Câmara opinion period on projects, in days. -/
def opinionDays : Nat := 30

/-- Source: DL 418-B/1998 [decreto] art. 7 n.º 4 (vigor 2001-02-09). Works need no municipal licence; the Câmara opinion
is timely iff given within 30 days of submission. -/
def cmOpinionTimely (submitted opinion : Date) : Bool :=
  decide (submitted.toDays ≤ opinion.toDays ∧ opinion.toDays ≤ submitted.toDays + opinionDays)

/-- Public domain owner. -/
inductive Domain | state | municipal
  deriving DecidableEq

/-- Source: DL 418-B/1998 [decreto] art. 7 n.º 5 (vigor 2001-02-09). Fee exemption for use of public domain, literal
reading: any contrary municipal decision lifts it. -/
def feeExemptLiteral (_d : Domain) (inPursuitOfObject municipalDecisionContrary : Bool) : Bool :=
  inPursuitOfObject && !municipalDecisionContrary

/-- Source: DL 418-B/1998 [decreto] art. 7 n.º 5 (vigor 2001-02-09). Narrower reading: a municipal decision can lift the
exemption only for municipal domain. -/
def feeExemptNarrow (d : Domain) (inPursuitOfObject municipalDecisionContrary : Bool) : Bool :=
  inPursuitOfObject && (d == .state || !municipalDecisionContrary)

theorem art7_readings_differ :
    (∀ p m, feeExemptLiteral .municipal p m = feeExemptNarrow .municipal p m) ∧
    feeExemptLiteral .state true true ≠ feeExemptNarrow .state true true := by decide

/-! ## Information to the Ministers (decree art. 10) -/

/-- Source: DL 418-B/1998 [decreto] art. 10 n.º 1 (vigor 2001-02-09). Minimum advance, in days, before the annual GM. -/
def advanceDays : Nat := 30

/-- Source: DL 418-B/1998 [decreto] art. 10 n.º 1 (vigor 2001-02-09). The activity plan, management report and accounts
(and other elements the board deems adequate) are sent in time iff at least 30 days before the annual GM. -/
def docsSentInTime (sent agm : Date) (planSent reportAndAccountsSent : Bool) : Bool :=
  planSent && reportAndAccountsSent && decide (sent.toDays + advanceDays ≤ agm.toDays)

/-- Source: DL 418-B/1998 [decreto] art. 10 n.ºs 2–3 (vigor 2001-02-09). Yearly compliance: four quarterly fiscal-único
reports and one full audit by a reputed independent firm, copy sent to the Ministers. -/
def yearlyReportingOk (quarterlyReports : Nat) (auditDone auditorIndependentReputed copySent : Bool) : Bool :=
  decide (4 ≤ quarterlyReports) && auditDone && auditorIndependentReputed && copySent

theorem docs_deadline_example :
    docsSentInTime ⟨2001, 2, 28⟩ ⟨2001, 3, 30⟩ true true = true ∧
    docsSentInTime ⟨2001, 3, 1⟩ ⟨2001, 3, 30⟩ true true = false := by decide

end Law.Acts.DL_418_B_1998.P007
