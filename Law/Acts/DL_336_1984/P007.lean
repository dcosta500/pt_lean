import Law.Common

/-!
# DL 336/1984 — statutes of PORTLINE and TRANSINSULAR (capital, general meeting, board, fiscal council)

The decree approves two sets of company statutes (PORTLINE - Transportes Marítimos Internacionais, S. A. R. L.,
and TRANSINSULAR - Transportes Marítimos Insulares, S. A. R. L.). The DB files both under the single context
`anexo`, so every article label of this batch occurs twice. The DB order (PORTLINE heading, its arts. 1–26, then
TRANSINSULAR heading, its arts. 1–26) tells which text belongs to which company; the texts differ only in art. 5
n.º 1 (capital) and art. 16 n.º 1 (board size). Everything is therefore parameterised by `Company`.

## Articles formalized (`DL 336/1984 [anexo]`)
5, 11, 12, 14, 15, 16, 19, 22 (both statutes).

## Triage
None.

## Modelling choices and readings
* Art. 5: amounts in escudos (`Nat`), as in the text (`$00`). The 51 % paid immediately is read as "at least 51 %"
  (`100 * paid ≥ 51 * capital`). The one-year limit for the remainder runs from incorporation, which is an input;
  "1 ano" ends on the same calendar day of the following year (`oneYearAfter`; a 29 February start is not adjusted).
* Art. 11: the competences are an enumerated `GAMatter`; only alínea e) carries a decidable threshold (loans of
  duration "superior a 2 anos", encoded in months: strictly more than 24).
* Art. 14: "antecedência mínima de 15 dias" is read as at least 15 calendar days between the notice and the meeting
  date (`meeting.toDays ≥ notice.toDays + 15`); the agenda must be stated expressly (`agendaStated`).
* Art. 15: the State may request an extraordinary meeting only "quando accionista" (input); other shareholders need
  at least 20 % of the capital, alone or together (`5 * held ≥ capital`).
* Arts. 12, 16, 22: three-year renewable terms; `termEnd` gives the same calendar day three years later. Art. 16
  n.º 2 (holdover until effective replacement) is `boardMemberInOffice`.
* Art. 19 n.º 4: «maioria dos votos dos membros presentes» is ambiguous where members abstain. Reading A counts
  votes cast (for > against); reading B requires more than half of the members present. They coincide when every
  present member votes (`art19_readings_agree_without_abstention`) and part with abstentions
  (`art19_readings_differ`). The casting vote («voto de qualidade») breaks a tie only if the president is present
  and votes. Kept as a note: the ambiguity is ordinary drafting, not an inconsistency.

## Notes (not findings)
* The IPE's original subscription is exactly 20 % of the capital in both companies, so the IPE alone meets the
  art. 15 threshold (`ipe_alone_can_request`); the State holds 80 % (`state_share_80`).
* Board sizes are odd (3, 5, 7), so with full attendance and no abstention a tie cannot arise
  (`full_board_no_tie`); the casting vote matters only with absences or abstentions. Without the president a tie
  fails (`tie_without_president_fails`).
* Art. 19 n.º 1: two administrators may force a meeting; on a 3-member board that is a majority, on a 7-member
  board under a third.
* Art. 5 n.º 2 is revoked (DB text «(Revogado)»).

## Findings
None.

## Left out
Art. 11 a)–d), f), g) beyond the enumeration (no decidable condition); art. 19 n.º 2 and 5 (minutes, conditions of
extraordinary meetings); art. 22 n.º 3 beyond the designation duty.
-/

namespace Law.Acts.DL_336_1984.P007

open Law

/-- The two companies whose statutes the decree approves. -/
inductive Company | portline | transinsular
  deriving DecidableEq, Repr

/-- Same calendar day `k` years later (no 29 February adjustment). -/
def yearsAfter (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 5 — share capital -/

/-- Source: DL 336/1984 [anexo] art. 5 n.º 1 (vigor 1990-04-08). Share capital in escudos, per company. -/
def capital : Company → Nat
  | .portline => 5000000000
  | .transinsular => 1000000000

/-- Source: DL 336/1984 [anexo] art. 5 n.º 1 (vigor 1990-04-08). Nominal value of each share, in escudos. -/
def shareNominal : Nat := 1000

/-- Source: DL 336/1984 [anexo] art. 5 n.º 1 (vigor 1990-04-08). Capital subscribed by the State. -/
def stateSubscription : Company → Nat
  | .portline => 4000000000
  | .transinsular => 800000000

/-- Source: DL 336/1984 [anexo] art. 5 n.º 1 (vigor 1990-04-08). Capital subscribed by the IPE. -/
def ipeSubscription : Company → Nat
  | .portline => 1000000000
  | .transinsular => 200000000

/-- Number of shares representing the capital. -/
def shareCount (c : Company) : Nat := capital c / shareNominal

/-- Source: DL 336/1984 [anexo] art. 5 n.º 3 (vigor 1990-04-08). At least 51 % of the capital paid up at once. -/
def immediatePaymentOK (c : Company) (paidAtIncorporation : Nat) : Bool :=
  decide (100 * paidAtIncorporation ≥ 51 * capital c)

/-- Source: DL 336/1984 [anexo] art. 5 n.º 3 (vigor 1990-04-08). The remainder within at most 1 year. -/
def remainderOnTime (incorporation fullPayment : Date) : Bool :=
  decide (fullPayment ≤ yearsAfter incorporation 1)

/-- Capital is fully subscribed by the State and the IPE ("integralmente subscrito"). -/
theorem subscription_complete (c : Company) :
    stateSubscription c + ipeSubscription c = capital c := by
  cases c <;> decide

/-- The State holds 80 % and the IPE 20 % in both companies. -/
theorem state_share_80 (c : Company) :
    5 * stateSubscription c = 4 * capital c ∧ 5 * ipeSubscription c = capital c := by
  cases c <;> decide

/-- The capital is a whole number of shares; PORTLINE has five times as many as TRANSINSULAR. -/
theorem share_counts :
    capital .portline % shareNominal = 0 ∧ capital .transinsular % shareNominal = 0 ∧
    shareCount .portline = 5000000 ∧ shareCount .transinsular = 1000000 := by decide

/-- Exactly 51 % meets the immediate-payment rule; one escudo less does not. -/
theorem immediate_payment_threshold (c : Company) :
    immediatePaymentOK c (51 * capital c / 100) = true ∧
    immediatePaymentOK c (51 * capital c / 100 - 1) = false := by
  cases c <;> decide

/-! ## Art. 11 — competence of the general meeting -/

/-- Source: DL 336/1984 [anexo] art. 11 (vigor 1900-01-01). Matters reserved to the general meeting, a) to g). -/
inductive GAMatter
  | accountsAndResults            -- a)
  | generalPolicyPlanBudget       -- b)
  | elections                     -- c)
  | statuteAmendmentOrCapitalIncrease -- d)
  | assetsBondsLongLoansDirectives -- e)
  | remunerationOfBoards          -- f)
  | otherConvenedMatter           -- g)
  deriving DecidableEq, Repr

/-- Source: DL 336/1984 [anexo] art. 11 e) (vigor 1900-01-01). A loan falls under the general meeting's
general directives only if its duration exceeds 2 years (24 months). -/
def loanUnderGADirectives (durationMonths : Nat) : Bool := decide (durationMonths > 24)

/-- Source: DL 336/1984 [anexo] art. 11 f) (vigor 1900-01-01). Remuneration of the boards is fixed by the
general meeting or by a special commission it elected and delegated to. -/
def remunerationFixedValidly (byGA byElectedCommission delegatedByGA : Bool) : Bool :=
  byGA || (byElectedCommission && delegatedByGA)

/-! ## Art. 12 — mesa of the general meeting -/

/-- Source: DL 336/1984 [anexo] art. 12 (vigor 1900-01-01). The mesa has exactly 3 members: a president, a
vice-president and a secretary, each elected for a renewable 3-year term. -/
structure Mesa where
  president : Bool
  vicePresident : Bool
  secretary : Bool
  others : Nat

/-- Source: DL 336/1984 [anexo] art. 12 (vigor 1900-01-01). Composition rule of the mesa. -/
def mesaValid (m : Mesa) : Bool := m.president && m.vicePresident && m.secretary && m.others == 0

/-- Source: DL 336/1984 [anexo] art. 12 (vigor 1900-01-01). Same 3-year term as arts. 16 and 22. -/
def termEnd (elected : Date) : Date := yearsAfter elected 3

/-! ## Art. 14 — notice of the general meeting -/

/-- Source: DL 336/1984 [anexo] art. 14 (vigor 1900-01-01). Notice at least 15 days before, agenda stated. -/
def noticeValid (notice meeting : Date) (agendaStated : Bool) : Bool :=
  agendaStated && decide (meeting.toDays ≥ notice.toDays + 15)

/-- Counting across February: 2024-02-20 → 2024-03-06 is 15 days (leap year), but the same calendar dates in 2023
give 14, so a notice must go out a day earlier. -/
theorem notice_across_february :
    noticeValid ⟨2024, 2, 20⟩ ⟨2024, 3, 6⟩ true = true ∧
    noticeValid ⟨2023, 2, 20⟩ ⟨2023, 3, 6⟩ true = false ∧
    noticeValid ⟨2024, 2, 20⟩ ⟨2024, 3, 6⟩ false = false := by decide

/-! ## Art. 15 — meetings of the general meeting -/

/-- Who asks for an extraordinary general meeting. -/
inductive Requester
  | board
  | fiscalCouncil
  | state (isShareholder : Bool)
  | shareholders (capitalHeld : Nat)

/-- Source: DL 336/1984 [anexo] art. 15 (vigor 1900-01-01). Valid requesters of an extraordinary meeting:
board, fiscal council, the State when shareholder, shareholders with at least 20 % of the capital. -/
def extraordinaryRequestValid (c : Company) : Requester → Bool
  | .board => true
  | .fiscalCouncil => true
  | .state sh => sh
  | .shareholders held => decide (5 * held ≥ capital c)

/-- Source: DL 336/1984 [anexo] art. 15 (vigor 1900-01-01). At least one ordinary meeting a year. -/
def ordinaryMeetingsOK (meetingsInYear : Nat) : Bool := decide (meetingsInYear ≥ 1)

/-- With its original subscription (art. 5), the IPE alone reaches the 20 % threshold. -/
theorem ipe_alone_can_request (c : Company) :
    extraordinaryRequestValid c (.shareholders (ipeSubscription c)) = true := by
  cases c <;> decide

/-- One escudo below 20 % of the capital is not enough. -/
theorem request_threshold_cliff (c : Company) :
    extraordinaryRequestValid c (.shareholders (capital c / 5 - 1)) = false := by
  cases c <;> decide

/-! ## Art. 16 — board of directors -/

/-- Source: DL 336/1984 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Admissible board sizes: PORTLINE 3, 5 or 7;
TRANSINSULAR 3 or 5. -/
def boardSizeValid : Company → Nat → Bool
  | .portline, n => n == 3 || n == 5 || n == 7
  | .transinsular, n => n == 3 || n == 5

/-- Source: DL 336/1984 [anexo] art. 16 n.º 2 (vigor 1900-01-01). An elected director stays in office from
election until effective replacement, even after the 3-year term (n.º 1) has run out. -/
def boardMemberInOffice (elected : Date) (replacedOn : Option Date) (t : Date) : Bool :=
  decide (elected ≤ t) &&
    match replacedOn with
    | none => true
    | some r => decide (t < r)

/-- Every TRANSINSULAR size is a PORTLINE size, not conversely (7). -/
theorem board_sizes_nested (n : Nat) :
    boardSizeValid .transinsular n = true → boardSizeValid .portline n = true := by
  simp [boardSizeValid]; omega

/-- Holdover: past the term end and not replaced, the director is still in office. -/
theorem holdover (e t : Date) (_h : termEnd e < t) (he : e ≤ t) :
    boardMemberInOffice e none t = true := by
  simp [boardMemberInOffice, he]

/-! ## Art. 19 — board meetings and votes -/

/-- Source: DL 336/1984 [anexo] art. 19 n.º 1 (vigor 1900-01-01). A meeting is held at least monthly and
whenever the president convenes it of his own motion or at the request of 2 directors. -/
def mustConvene (presidentInitiative : Bool) (directorsRequesting : Nat) : Bool :=
  presidentInitiative || decide (directorsRequesting ≥ 2)

/-- Source: DL 336/1984 [anexo] art. 19 n.º 1 (vigor 1900-01-01). At least one meeting each month. -/
def monthlyMeetingOK (meetingsInMonth : Nat) : Bool := decide (meetingsInMonth ≥ 1)

/-- Source: DL 336/1984 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Quorum: a majority of the members. -/
def boardQuorum (members present : Nat) : Bool := decide (2 * present > members)

/-- Votes at a board meeting. `presidentVote`: `none` if absent or abstaining. -/
structure BoardVote where
  present : Nat
  forV : Nat
  against : Nat
  presidentVote : Option Bool

/-- Source: DL 336/1984 [anexo] art. 19 n.º 4 (vigor 1900-01-01). Reading A: majority of votes cast, the
president's vote deciding a tie. -/
def passesCast (v : BoardVote) : Bool :=
  decide (v.forV > v.against) || (decide (v.forV = v.against) && v.presidentVote == some true)

/-- Source: DL 336/1984 [anexo] art. 19 n.º 4 (vigor 1900-01-01). Reading B: more than half of the members
present, the president's vote deciding an exact half. -/
def passesPresent (v : BoardVote) : Bool :=
  decide (2 * v.forV > v.present) || (decide (2 * v.forV = v.present) && v.presidentVote == some true)

/-- Source: DL 336/1984 [anexo] art. 19 n.º 3 (vigor 1900-01-01). A resolution is valid only with quorum. -/
def resolutionValid (members : Nat) (v : BoardVote) (readingA : Bool) : Bool :=
  boardQuorum members v.present && (if readingA then passesCast v else passesPresent v)

theorem art19_readings_agree_without_abstention (v : BoardVote) (h : v.forV + v.against = v.present) :
    passesCast v = passesPresent v := by
  rcases v with ⟨p, f, a, pv⟩
  simp only at h
  have e1 : decide (f > a) = decide (2 * f > p) := decide_eq_decide.mpr (by omega)
  have e2 : decide (f = a) = decide (2 * f = p) := decide_eq_decide.mpr (by omega)
  simp only [passesCast, passesPresent, e1, e2]

/-- With abstentions the readings part: 1 for, 0 against, 2 abstaining among 3 present. -/
theorem art19_readings_differ :
    passesCast ⟨3, 1, 0, none⟩ = true ∧ passesPresent ⟨3, 1, 0, none⟩ = false := by decide

/-- With the whole (odd-sized) board present and nobody abstaining, a tie cannot arise. -/
theorem full_board_no_tie (c : Company) (n f a : Nat) (hn : boardSizeValid c n = true)
    (hv : f + a = n) : f ≠ a := by
  cases c <;> simp [boardSizeValid] at hn <;> omega

/-- Without the president's vote a tie fails under both readings. -/
theorem tie_without_president_fails (p f : Nat) (h : 2 * f = p) :
    passesCast ⟨p, f, f, none⟩ = false ∧ passesPresent ⟨p, f, f, none⟩ = false := by
  simp [passesCast, passesPresent]; omega

/-! ## Art. 22 — fiscal council -/

/-- The supervisory body: a fiscal council or, instead, a statutory audit firm (n.º 2). -/
inductive FiscalBody
  | council (vogais rocMembers legalPersonsWithoutDesignation : Nat)
  | auditFirm

/-- Source: DL 336/1984 [anexo] art. 22 (vigor 1900-01-01). Council of 1 president and 2 or 4 vogais, at least
one a statutory auditor (n.º 1); or an audit firm elected instead (n.º 2); legal-person members must designate
their representatives (n.º 3). -/
def fiscalBodyValid : FiscalBody → Bool
  | .council vogais roc undesignated =>
      (vogais == 2 || vogais == 4) && decide (roc ≥ 1) && undesignated == 0
  | .auditFirm => true

/-- The fiscal council has 3 or 5 members, never an even number. -/
theorem fiscal_council_size (v r u : Nat) (h : fiscalBodyValid (.council v r u) = true) :
    1 + v = 3 ∨ 1 + v = 5 := by
  simp [fiscalBodyValid] at h; omega

end Law.Acts.DL_336_1984.P007
