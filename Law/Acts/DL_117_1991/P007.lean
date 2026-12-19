import Law.Common

/-!
# DL 117/91 — transformation of Tabaqueira E. P. into Tabaqueira, S. A., batch 007

Decreto-Lei n.º 117/91 (DR I-A n.º 67/1991, 1991-03-21): transitional rules of the diploma and the annexed
company statutes (estatutos da Tabaqueira - Empresa Industrial de Tabacos, S. A.).

## Articles formalized
* [decreto] 5 (statutes approved; effects towards third parties without registration; ex officio, fee-free
  registration within 30 days of entry into force; later amendments under commercial law),
  6 (interim boards; convocation of the general meeting within 30 days of publication; presidency and secretary),
  7 (accounts sent to the Ministry of Finance at least 30 days before the annual meeting; quarterly reports of the
  conselho fiscal).
* [anexo] 5 (registered shares, no conversion to bearer; book-entry form allowed; admissible title denominations;
  non-voting preference shares), 6 (corporate bodies, 3-year renewable terms, office from election until the
  successor's election), 7 (general meeting membership, 1 vote per 100 shares, 8-day transfer freeze),
  9 (proxy-filing deadline of at most 8 days), 13 (board quorum, limit on representation),
  14 (remuneration fixed for 3-year periods; profit share capped at 1 % of profits net of the legal reserve).

## Modelling choices and readings
* Days are counted as calendar days on `Date.toDays`. "Nos 30 dias seguintes" a date `t` = on or before
  `t + 30`; "pelo menos 30 dias antes" = `sent + 30 ≤ meeting`.
* [decreto] art. 5 n.º 2: the entry-into-force date is not in the batch text; it is a parameter.
  [decreto] art. 6 n.º 2: publication date 1991-03-21 (DR header); the "prazo mínimo permitido por lei" for the
  meeting is a parameter (`minNotice`), taken from the commercial law, not read here.
* [anexo] art. 7 n.º 3: a transfer is counted only if made before the 8 days preceding the first-call meeting
  (`transfer + 8 < meeting`); transfers on the meeting day or later are not counted either.
* [anexo] art. 13 n.º 2 "Não é permitida a representação de mais de um administrador em cada reunião": main
  reading = at most one director represented per meeting in total (`represented ≤ 1`). The alternative reading
  (each director may act for at most one colleague) is encoded as `repOkPerProxy`; `rep_readings_differ` shows
  they part as soon as two directors are represented by different colleagues.
* [anexo] art. 14 n.º 2: rates in milli-percent (1 % = 1000). The cap is on the global profit share for all
  directors; with a loss or zero net base no profit share is allowed.
* [anexo] art. 6 n.º 3: a term runs three calendar years from the election date (anniversary).

## Notes (not findings)
* [anexo] art. 7 n.º 1-2: membership of the general meeting requires a vote and a vote needs 100 shares, so a
  holder of fewer than 100 shares (or of non-voting preference shares, art. 5 n.º 4) may not even attend
  (`small_holder_excluded`). Intended design of the statutes; no grouping rule is stated in this text.
* [anexo] art. 9 and art. 7 n.º 3 both use 8 days; the maximal proxy deadline coincides with the start of the
  transfer freeze (`proxy_deadline_within_freeze`). Consistent, noted only.
* [anexo] art. 6 n.º 4 holdover: an officer stays in office after the three years until a successor is elected
  (`holdover_beyond_term`), so the 3-year limit has no automatic effect.
* [decreto] art. 5 n.º 3 and [anexo] art. 5 n.º 4 only refer to the commercial law / CSC art. 341 (not modelled).

## Findings
None.

## Left out
Content of the management report, what counts as "elementos adequados" ([decreto] art. 7 n.º 1 b), Bool input),
the CSC regime of preference shares.
-/

namespace Law.Acts.DL_117_1991.P007

open Law

/-! ## [decreto] art. 5 — registration -/

/-- Source: DL 117/1991 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Last day for the ex officio registration:
30 days after the diploma's entry into force (parameter). -/
def registrationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: DL 117/1991 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Registration is on time iff made by the
deadline; it is ex officio and fees/emoluments are zero. -/
def registrationOnTime (entryIntoForce registered : Date) : Bool :=
  registered.toDays ≤ entryIntoForce.toDays + 30

/-- Source: DL 117/1991 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Fees and emoluments due for the registration. -/
def registrationFees : Cents := 0

/-- Source: DL 117/1991 [decreto] art. 5 n.º 2 (vigor 1900-01-01). The transformation and the statutes are
opposable to third parties whether or not registration has been made (or made late). -/
def opposableToThirdParties (_registered : Bool) : Bool := true

/-- Source: DL 117/1991 [decreto] art. 5 n.º 1, n.º 3 (vigor 1900-01-01). Statute amendments: the annexed
statutes are approved by the diploma; future amendments follow the commercial law (an input). -/
def amendmentValid (followsCommercialLaw : Bool) : Bool := followsCommercialLaw

/-- Late or missing registration never affects opposability. -/
theorem opposable_regardless (eif reg : Date) :
    opposableToThirdParties (registrationOnTime eif reg) = true := rfl

/-! ## [decreto] art. 6 — interim boards and first general meeting -/

/-- Bodies of the former public enterprise and of the new company. -/
inductive OldBody | conselhoGerencia | comissaoFiscalizacao
  deriving DecidableEq, Repr

inductive NewBody | conselhoAdministracao | conselhoFiscal
  deriving DecidableEq, Repr

/-- Source: DL 117/1991 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Until the corporate bodies are elected, the
members of each old body form the corresponding new body; after election, the old members no longer do. -/
def interimBody (organsElected : Bool) : OldBody → Option NewBody
  | .conselhoGerencia => if organsElected then none else some .conselhoAdministracao
  | .comissaoFiscalizacao => if organsElected then none else some .conselhoFiscal

/-- Publication date of DL 117/91 (DR I-A n.º 67/1991 header). -/
def publication : Date := ⟨1991, 3, 21⟩

/-- Source: DL 117/1991 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The board must issue the convocation within
the 30 days following publication. -/
def convocationOnTime (convocation : Date) : Bool :=
  convocation.toDays ≤ publication.toDays + 30

/-- Source: DL 117/1991 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The meeting is set for the minimum notice
period allowed by law (`minNotice`, parameter): meeting day = convocation + minNotice. -/
def firstMeetingDay (convocation : Date) (minNotice : Nat) : Nat := convocation.toDays + minNotice

/-- Source: DL 117/1991 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The first meeting is chaired by the board
chairman; the secretary must be a shareholder chosen by him. -/
def firstMeetingDeskOk (chairIsBoardChairman secretaryIsShareholder secretaryChosenByChair : Bool) : Bool :=
  chairIsBoardChairman && secretaryIsShareholder && secretaryChosenByChair

theorem convocation_last_day : convocationOnTime ⟨1991, 4, 20⟩ = true ∧
    convocationOnTime ⟨1991, 4, 21⟩ = false := by decide

/-! ## [decreto] art. 7 — information to the Ministry of Finance -/

/-- Source: DL 117/1991 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The board complies iff it sends both the
management report and accounts (a) and the other adequate elements (b, judgment input) at least 30 days
before the annual general meeting. -/
def annualInfoOk (sent agm : Date) (reportAndAccounts adequateElements : Bool) : Bool :=
  reportAndAccounts && adequateElements && sent.toDays + 30 ≤ agm.toDays

/-- Source: DL 117/1991 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The conselho fiscal must send a report each
quarter (on controls, anomalies and deviations); compliance in a year = a report for every quarter. -/
def quarterlyReportsOk (reportSent : Fin 4 → Bool) : Bool :=
  reportSent 0 && reportSent 1 && reportSent 2 && reportSent 3

/-! ## [anexo] art. 5 — shares -/

/-- Source: DL 117/1991 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Shares are registered; conversion to bearer
shares is never allowed (book-entry form, n.º 2, is allowed). -/
def conversionToBearerAllowed : Bool := false

/-- Source: DL 117/1991 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Admissible share-title denominations: 1, 5, 10,
50, 100 shares and multiples of 100 up to 100 000 shares. -/
def validTitle (n : Nat) : Bool :=
  n == 1 || n == 5 || n == 10 || n == 50 || (n % 100 == 0 && 100 ≤ n && n ≤ 100000)

/-- No single title may exceed 100 000 shares; between 1 and 100 only five sizes exist. -/
theorem validTitle_bounds (n : Nat) (h : validTitle n = true) : 1 ≤ n ∧ n ≤ 100000 := by
  simp [validTitle] at h; omega

theorem small_titles : (List.range 101).filter validTitle = [1, 5, 10, 50, 100] := by decide

/-! ## [anexo] art. 6 — corporate bodies -/

/-- Source: DL 117/1991 [anexo] art. 6 n.º 3 (vigor 1900-01-01). End of a three-year (renewable) term. -/
def termEnd (elected : Date) : Date := ⟨elected.y + 3, elected.m, elected.d⟩

/-- Source: DL 117/1991 [anexo] art. 6 n.º 4 (vigor 1900-01-01). A member is in office from the day of election
(no separate investiture) until a successor is elected, whether or not the term has expired. -/
def inOffice (elected today : Date) (successorElected : Bool) : Bool :=
  elected.toDays ≤ today.toDays && !successorElected

/-- Source: DL 117/1991 [anexo] art. 6 n.º 2 (vigor 1900-01-01). The board chairman is chosen by the general
meeting among the directors. -/
def chairmanOk (chosenByGeneralMeeting isDirector : Bool) : Bool := chosenByGeneralMeeting && isDirector

theorem holdover_beyond_term (e t : Date) (h : e.toDays ≤ t.toDays) :
    inOffice e t false = true := by simp [inOffice, h]

/-! ## [anexo] art. 7 — general meeting -/

/-- Source: DL 117/1991 [anexo] art. 7 n.º 2 (vigor 1900-01-01). One vote per 100 voting shares. -/
def votes (votingShares : Nat) : Nat := votingShares / 100

/-- Source: DL 117/1991 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Only shareholders with a vote make up and may
attend the general meeting. -/
def mayAttend (votingShares : Nat) : Bool := votes votingShares > 0

/-- Source: DL 117/1991 [anexo] art. 7 n.º 3 (vigor 1900-01-01). A share transfer counts for the meeting only if
made before the eight days preceding the first-call meeting. -/
def transferCounts (transfer meeting1 : Date) : Bool := transfer.toDays + 8 < meeting1.toDays

theorem small_holder_excluded (s : Nat) (h : s < 100) : mayAttend s = false := by
  simp [mayAttend, votes]; omega

theorem transfer_freeze_example :
    transferCounts ⟨2024, 5, 1⟩ ⟨2024, 5, 10⟩ = true ∧
    transferCounts ⟨2024, 5, 2⟩ ⟨2024, 5, 10⟩ = false := by decide

/-! ## [anexo] art. 9 — proxy deadline -/

/-- Source: DL 117/1991 [anexo] art. 9 (vigor 1900-01-01). A deadline of `k` days before the meeting for
receiving proxies may be set in the notice only if `k ≤ 8`. -/
def proxyDeadlineOk (k : Nat) : Bool := k ≤ 8

/-- Source: DL 117/1991 [anexo] art. 9 (vigor 1900-01-01). With a valid deadline of `k` days fixed (none = 0),
a proxy instrument is received in time iff it arrives at least `k` days before the meeting. -/
def proxyInTime (k : Nat) (received meeting : Date) : Bool :=
  proxyDeadlineOk k && received.toDays + k ≤ meeting.toDays

/-- Any lawful proxy deadline falls no earlier than the start of the 8-day transfer freeze. -/
theorem proxy_deadline_within_freeze (k : Nat) (h : proxyDeadlineOk k = true) (m : Nat) :
    m - 8 ≤ m - k := by simp [proxyDeadlineOk] at h; omega

/-! ## [anexo] art. 13 — board quorum -/

/-- Source: DL 117/1991 [anexo] art. 13 n.º 1 (vigor 1900-01-01). The board may deliberate only if a majority of
its members is present or represented. -/
def quorum (members present represented : Nat) : Bool := members < 2 * (present + represented)

/-- Source: DL 117/1991 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Main reading: at most one director may be
represented in each meeting. -/
def repOk (represented : Nat) : Bool := represented ≤ 1

/-- Source: DL 117/1991 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Alternative reading: each present director may
represent at most one colleague (`perProxy` = number represented by each proxy). -/
def repOkPerProxy (perProxy : List Nat) : Bool := perProxy.all (· ≤ 1)

/-- Source: DL 117/1991 [anexo] art. 13 (vigor 1900-01-01). The board may validly deliberate (main reading). -/
def mayDeliberate (members present represented : Nat) : Bool :=
  repOk represented && quorum members present represented

/-- Under the main reading, physical presence must reach a majority once one representation is added. -/
theorem quorum_needs_presence (n p r : Nat) (h : mayDeliberate n p r = true) : n < 2 * (p + 1) := by
  simp [mayDeliberate, repOk, quorum] at h; omega

/-- Two directors each represented by a different colleague: allowed on the per-proxy reading, not on the main. -/
theorem rep_readings_differ : repOkPerProxy [1, 1] = true ∧ repOk 2 = false := by decide

/-! ## [anexo] art. 14 — remuneration -/

/-- Source: DL 117/1991 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Remuneration is fixed by the general meeting,
or by a shareholders' committee it appoints, for periods of three years. -/
def remunerationFixingOk (byGeneralMeeting byAppointedCommittee : Bool) (periodYears : Nat) : Bool :=
  (byGeneralMeeting || byAppointedCommittee) && periodYears == 3

/-- Source: DL 117/1991 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Cap on the profit share: 1 % (1000 m%). -/
def profitShareCap : Rate := 1000

/-- Source: DL 117/1991 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The global profit share paid to directors is
lawful iff non-negative and at most 1 % of the year's profits less the legal reserve (exact comparison in
10⁻⁵ cent). -/
def profitShareOk (globalShare profits legalReserve : Cents) : Bool :=
  0 ≤ globalShare && globalShare * 100000 ≤ scaled (profits - legalReserve) profitShareCap

/-- With no positive net base (loss, or reserve absorbing the profit) the only lawful profit share is zero. -/
theorem no_share_without_net_profit (s p r : Cents) (hb : p - r ≤ 0) (h : profitShareOk s p r = true) :
    s = 0 := by
  simp only [profitShareOk, scaled, profitShareCap, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents at *; omega

/-- The cap grows with profits. -/
theorem profitShare_monotone (s p p' r : Cents) (hp : p ≤ p') (h : profitShareOk s p r = true) :
    profitShareOk s p' r = true := by
  simp only [profitShareOk, scaled, profitShareCap, Bool.and_eq_true, decide_eq_true_eq] at *
  unfold Cents at *; omega

end Law.Acts.DL_117_1991.P007
