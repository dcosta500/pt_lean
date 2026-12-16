import Law.Common

/-!
# DL 63/2020 — Banco Português de Fomento (BPF): capital, potestative acquisition, statutes (batch 007)

Articles formalized (all from the DRE text of DL 63/2020):
* [decreto] art. 4 — share capital (214 079 661,00 € split among four public shareholders; increase in
  kind to 255 000 000,00 €; final split in shares and stated percentages).
* [decreto] art. 12 — IAPMEI's potestative acquisition of SPGM: > 90 % public holding, offer within six
  months of publication, 20-day acceptance window, deemed acquisition on the first business day after it.
* [decreto] art. 13 — conselho consultivo size (10–20), business-plan deadline (first quarter of 2021),
  transitional governance until the new office-holders are authorised.
* [decreto] art. 15 — entry into force: 40 business days after publication; art. 12 the day after.
* [anexo] (Estatutos) arts. 4, 7, 11, 13, 14, 15, 17, 18, 19, 22, 25, 26, 28 — capital and holders,
  terms of office, general meeting notice, board composition, caução/insurance, executive committee,
  board quorum/representation/voting, chair substitution and definitive absence, binding signatures,
  audit committee, consultative council, application of profits.

Modelling choices:
* Money in cents, percentages in milli-percent (`Law.Common`). Shares are plain `Nat`.
* Business days are a parameter `isBD : Nat → Bool` on day numbers (`Date.toDays`); the DB carries no
  holiday calendar. Searches for the next business day are bounded by a fuel argument.
* "seis meses contados da data da publicação" is taken as ending on the corresponding day of the sixth
  month (2021-03-07); the 20-day periods are counted as calendar days from the announcement.
* "maioria simples" (board, audit committee, consultative council) is read as more votes for than
  against; a tie is decided by the chair's casting vote where the text gives one.
* Judgement inputs (accepted justification, public-entity status, delegation limits) are `Bool` inputs.

Theorems of interest:
* `initial_split_sums`, `final_shares_sum`, `stated_pct_sum`, `stated_pct_inexact`, `stated_pct_close`:
  the art. 4 tables add up; the stated percentages sum to exactly 100 % but none is exact (the State's
  41,285 % is truncated from 41,2858 %, Turismo's 7,93 % rounded up from 7,9261 %); all are within
  0,01 percentage points. Note only.
* `anexo_shares_eq_decreto`: the Estatutos table repeats the decree's final table.
* `board_bounds_redundant`, `board_with_exec_committee_ge_seven`: under Estatutos art. 13 n.º 2 + art. 15
  n.º 1 the board is 3 + executives (0, or 3–6) + 1–3 non-executives; this alone gives 4–12, so the
  art. 13 n.º 1 bounds add nothing, and with an executive committee the board has at least 7 members.
  Note only (a board of 4–6 is still possible without an executive committee).
* `board_quorum_iff`: since each present director may represent up to two absent ones, the board
  quorum of art. 17 n.º 4 is reachable with p directors physically present iff 6p > n (3 of 12).
* `art12_in_force_before_rest`: whatever the calendar, art. 12 enters into force before the rest.
* `council_terms_statutes_prevail`: art. 7 n.º 2 (three reappointments) vs art. 25 n.º 3 (re-elected
  once) for the conselho consultivo, an órgão social under anexo art. 6 f); art. 7 n.º 2 yields to
  "limitações ... estatutárias", so the council maximum is 2 terms. Note only.
* FINDING `council_designation_conflict`: decree art. 13 n.º 4 has the council designated by "o membro do
  Governo responsáveis pelas áreas da economia e das finanças"; Estatutos art. 25 n.º 2 by "o membro do
  Governo responsável pela área da economia" alone. A designation by the economy member only is valid
  under the Estatutos and not under the decree's words. Depends on reading the decree as requiring the
  finance member too, and not wholly displaced by its own "nos termos dos estatutos aprovados em anexo".

Notes:
* Decree art. 12 n.º 2 counts the six months from publication (2020-09-07), while art. 12 only enters
  into force the next day (art. 15 n.º 2): harmless.
* Estatutos art. 17 n.º 1 lets two directors convene the board; art. 18 n.º 1 d) has the chair convene at
  the request of two directors. Overlapping, not conflicting.
* Estatutos art. 14 n.º 3 compares an insurance cost with "o valor mínimo legalmente previsto" (a caução
  amount); modelled as BPF paying the premium in excess of the premium for the minimum coverage.

Left out: references to other acts' provisions (CSC, RJSPE, RGICSF, EGP) are not encoded; preferential
shares (anexo art. 4 n.º 6) and the list of chair competences (art. 18 n.º 1, 3) are permissions only.
-/

namespace Law.Acts.DL_63_2020.P007

open Law

/-! ## Decree art. 4 — share capital -/

/-- Source: DL 63/2020 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Initial share capital, 214 079 661,00 €. -/
def initialCapital : Cents := 21407966100

/-- Source: DL 63/2020 [decreto] art. 4 n.º 1 a)–d) (vigor 1900-01-01). Initial stakes: State (DGTF),
IAPMEI, Turismo de Portugal, AICEP, in cents. -/
def initialStakes : List Cents := [10047656502, 10223808776, 1076919238, 59581584]

/-- Source: DL 63/2020 [decreto] art. 4 n.º 2 e n.º 3 (vigor 1900-01-01). Capital after the increase in kind, 255 000 000,00 €. -/
def finalCapital : Cents := 25500000000

/-- Source: DL 63/2020 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Nominal value per share, 1,00 €. -/
def nominalValue : Cents := 100

/-- Source: DL 63/2020 [decreto] art. 4 n.º 3 a)–d) (vigor 1900-01-01). Shares held after the increase:
State, IAPMEI, Turismo de Portugal, AICEP. -/
def finalShares : List Nat := [105278919, 119890110, 20211564, 9619407]

/-- Source: DL 63/2020 [decreto] art. 4 n.º 3 a)–d) (vigor 1900-01-01). Stated percentages, milli-percent. -/
def statedPct : List Nat := [41285, 47015, 7930, 3770]

/-- Source: DL 63/2020 [decreto] art. 4 n.º 2 a) (vigor 1900-01-01). Percentages of Portugal Capital
Ventures transferred in kind by State, IAPMEI, Turismo, AICEP (milli-percent); n.º 2 b): 53,20 % of TF
Turismo Fundos by Turismo de Portugal. -/
def pcvTransferredPct : List Nat := [10330, 37970, 7620, 19410]
def tfTransferredPct : Nat := 53200

/-- Total number of shares (capital / nominal value). -/
def totalShares : Nat := 255000000

theorem initial_split_sums : initialStakes.foldl (· + ·) 0 = initialCapital := by decide

theorem final_shares_sum :
    ((finalShares.foldl (· + ·) 0 : Nat) : Int) * nominalValue = finalCapital ∧
    finalShares.foldl (· + ·) 0 = totalShares := by decide

/-- The increase is 40 920 339,00 €, and every shareholder's holding grows. -/
theorem increase_and_each_grows :
    finalCapital - initialCapital = 4092033900 ∧
    (List.zip finalShares initialStakes).all (fun p => (p.1 : Int) * nominalValue > p.2) := by decide

theorem stated_pct_sum : statedPct.foldl (· + ·) 0 = 100000 := by decide

/-- No stated percentage equals the exact share ratio. -/
theorem stated_pct_inexact :
    (List.zip finalShares statedPct).all (fun p => p.1 * 100000 ≠ p.2 * totalShares) := by decide

/-- Each stated percentage is within 0,01 percentage points (10 milli-percent) of the exact ratio. -/
theorem stated_pct_close :
    (List.zip finalShares statedPct).all (fun p =>
      ((p.1 : Int) * 100000 - (p.2 : Int) * totalShares).natAbs ≤ 10 * totalShares) := by decide

/-! ## Estatutos art. 4 — capital, holders -/

/-- Source: DL 63/2020 [anexo] art. 4 n.º 1 e n.º 4 (vigor 1900-01-01). Capital 255 000 000 € in
255 000 000 shares of 1,00 €; shareholders' shares (State, IAPMEI, Turismo, AICEP). -/
def anexoCapital : Cents := 25500000000
def anexoShares : List Nat := [105278919, 119890110, 20211564, 9619407]
def anexoPct : List Nat := [41285, 47015, 7930, 3770]

/-- Source: DL 63/2020 [anexo] art. 4 n.º 2 e n.º 3 (vigor 1900-01-01). Shares may only be held by public
entities: a transfer to a non-public entity is null. -/
def transferValid (acquirerIsPublicEntity : Bool) : Bool := acquirerIsPublicEntity

theorem anexo_shares_eq_decreto :
    anexoShares = finalShares ∧ anexoPct = statedPct ∧ anexoCapital = finalCapital := by decide

/-! ## Decree art. 12 — potestative acquisition of SPGM -/

/-- Source: DL 63/2020 [decreto] art. 12 n.º 1 (vigor 1900-01-01). IAPMEI is authorised to exercise the
potestative acquisition because public entities hold more than 90 % of SPGM (milli-percent input). -/
def acquisitionAuthorised (publicHoldingPct : Nat) : Bool := publicHoldingPct > 90000

/-- Publication date of DL 63/2020 (Diário da República n.º 174/2020, 2020-09-07). -/
def publication : Date := ⟨2020, 9, 7⟩

/-- Source: DL 63/2020 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Last day to present the offer: six
months from publication (corresponding day, 2021-03-07). -/
def offerDeadline : Date := ⟨2021, 3, 7⟩

/-- Source: DL 63/2020 [decreto] art. 12 n.º 2 (vigor 1900-01-01). The offer announcement is timely if
published from the publication date up to the six-month deadline. -/
def offerTimely (announcement : Date) : Bool :=
  decide (publication ≤ announcement) && decide (announcement ≤ offerDeadline)

/-- Source: DL 63/2020 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Acceptance window: 20 days from the
announcement (calendar days, as day numbers). An acceptance on day `a` is within it iff `a ≤ ann + 20`. -/
def acceptanceEnd (announcementDay : Nat) : Nat := announcementDay + 20
def acceptanceTimely (announcementDay acceptanceDay : Nat) : Bool :=
  announcementDay ≤ acceptanceDay && acceptanceDay ≤ acceptanceEnd announcementDay

/-- First business day strictly after day `d`, searching at most `fuel` days ahead. -/
def nextBD (isBD : Nat → Bool) (d : Nat) : Nat → Nat
  | 0 => d + 1
  | f + 1 => if isBD (d + 1) then d + 1 else nextBD isBD (d + 1) f

theorem nextBD_gt (isBD : Nat → Bool) : ∀ (f d : Nat), d < nextBD isBD d f
  | 0, d => by simp [nextBD]
  | f + 1, d => by
      unfold nextBD
      split
      · omega
      · have := nextBD_gt isBD f (d + 1); omega

/-- Source: DL 63/2020 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Shares not transferred voluntarily
are deemed acquired by IAPMEI on the first business day after the 20-day term (day number). -/
def deemedAcquisitionDay (isBD : Nat → Bool) (announcementDay : Nat) : Nat :=
  nextBD isBD (acceptanceEnd announcementDay) 14

/-- Source: DL 63/2020 [decreto] art. 12 n.º 3 (vigor 1900-01-01). Whether a holder's shares pass by
operation of law: not transferred voluntarily within the acceptance window. -/
def passesByOperationOfLaw (transferredVoluntarilyInTime : Bool) : Bool := !transferredVoluntarilyInTime

/-- The deemed acquisition always falls after the whole acceptance window. -/
theorem deemed_acquisition_after_window (isBD : Nat → Bool) (ann : Nat) :
    acceptanceEnd ann < deemedAcquisitionDay isBD ann := nextBD_gt isBD 14 _

/-! ## Decree art. 15 — entry into force -/

/-- The `n`-th business day after day `d`. -/
def nthBD (isBD : Nat → Bool) (d : Nat) : Nat → Nat
  | 0 => d
  | n + 1 => nextBD isBD (nthBD isBD d n) 14

theorem nthBD_ge (isBD : Nat → Bool) (d : Nat) : ∀ n, d + n ≤ nthBD isBD d n
  | 0 => by simp [nthBD]
  | n + 1 => by
      have h1 := nthBD_ge isBD d n
      have h2 := nextBD_gt isBD 14 (nthBD isBD d n)
      simp only [nthBD]; omega

/-- Source: DL 63/2020 [decreto] art. 15 n.º 1 (vigor 1900-01-01). The decree (except art. 12) enters into
force 40 business days after publication (day number). -/
def entryIntoForceDay (isBD : Nat → Bool) : Nat := nthBD isBD publication.toDays 40

/-- Source: DL 63/2020 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Art. 12 enters into force the day after
publication. -/
def art12EntryIntoForce : Date := publication.addDays 1

theorem art12_entry_date : art12EntryIntoForce = ⟨2020, 9, 8⟩ := by
  unfold art12EntryIntoForce publication; decide

/-- For every business-day calendar, art. 12 is in force before the rest of the decree (at least 39 days). -/
theorem art12_in_force_before_rest (isBD : Nat → Bool) :
    publication.toDays + 1 + 39 ≤ entryIntoForceDay isBD := by
  have := nthBD_ge isBD publication.toDays 40
  unfold entryIntoForceDay; omega

/-! ## Decree art. 13 — consultative council, business plan, transition -/

/-- Source: DL 63/2020 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Council created with 10 to 20
stakeholder representatives. -/
def councilSizeOkDecreto (n : Nat) : Bool := 10 ≤ n && n ≤ 20

/-- Source: DL 63/2020 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Designation by the Government member(s)
responsible for economy and finance (read as both). -/
def designationValidDecreto (byEconomy byFinance : Bool) : Bool := byEconomy && byFinance

/-- Source: DL 63/2020 [decreto] art. 13 n.º 5 (vigor 1900-01-01). The first-year business plan must be
presented to the general meeting by the end of the first quarter of 2021. -/
def businessPlanTimely (presented : Date) : Bool := decide (presented ≤ ⟨2021, 3, 31⟩)

/-- Source: DL 63/2020 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Until the authorisation procedure for
the new office-holders concludes, the former SPGM governance model and office-holders remain. -/
def formerGovernanceApplies (authorisationConcluded : Bool) : Bool := !authorisationConcluded

/-! ## Estatutos art. 7 — terms of office -/

/-- Source: DL 63/2020 [anexo] art. 7 n.º 1 e n.º 2 (vigor 1900-01-01). Terms of three years; successive
reappointment allowed at most three times, subject to other legal or statutory limits. -/
def termYears : Nat := 3
def mayReappoint (priorReappointments : Nat) (otherLimitBars : Bool) : Bool :=
  priorReappointments < 3 && !otherLimitBars

/-- Source: DL 63/2020 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Members stay in office until replaced,
unless they ceased earlier by resignation or dismissal. -/
def stillInOffice (replaced resigned dismissed : Bool) : Bool := !replaced && !resigned && !dismissed

/-- Maximum number of consecutive terms under art. 7 alone (1 + reappointments). -/
def maxTermsArt7 : Nat := (List.range 10).filter (fun k => mayReappoint k false) |>.length |> (· + 1)

theorem art7_max_twelve_years : maxTermsArt7 = 4 ∧ maxTermsArt7 * termYears = 12 := by decide

/-! ## Estatutos art. 11 — general meeting -/

inductive NoticeMethod | registeredLetter | email
  deriving DecidableEq, Repr

/-- Source: DL 63/2020 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Notice by registered letter, or by email
with read receipt if the shareholder consented beforehand; at least 21 days between dispatch and meeting. -/
def gmNoticeValid (m : NoticeMethod) (consentedEmail readReceipt : Bool) (dispatch meeting : Date) : Bool :=
  (match m with
   | .registeredLetter => true
   | .email => consentedEmail && readReceipt) &&
  decide (dispatch.toDays + 21 ≤ meeting.toDays)

/-- Source: DL 63/2020 [anexo] art. 11 n.º 1 e n.º 3 (vigor 1900-01-01). At least one general meeting a
year; postal voting is not admitted. -/
def gmYearOk (meetingsInYear : Nat) : Bool := meetingsInYear ≥ 1
def voteAdmissible (byCorrespondence : Bool) : Bool := !byCorrespondence

/-! ## Estatutos arts. 13 and 15 — board and executive committee -/

/-- Source: DL 63/2020 [anexo] art. 15 n.º 1 (vigor 2024-12-18). Executive committee of 3 to 6 directors. -/
def execCommitteeSizeOk (k : Nat) : Bool := 3 ≤ k && k ≤ 6

/-- Source: DL 63/2020 [anexo] art. 13 n.º 1 (vigor 2024-12-18). Board of 4 to 12 members. -/
def boardSizeOk (n : Nat) : Bool := 4 ≤ n && n ≤ 12

/-- Source: DL 63/2020 [anexo] art. 13 n.º 2 e n.º 3 (vigor 2024-12-18). Board = 3 audit-committee members
+ executive directors (forming the executive committee: none, or 3–6) + 1 to 3 non-executives. -/
def boardStructureOk (execs nonExecs : Nat) : Bool :=
  (execs == 0 || execCommitteeSizeOk execs) && 1 ≤ nonExecs && nonExecs ≤ 3

def boardCompositionOk (execs nonExecs : Nat) : Bool :=
  boardSizeOk (3 + execs + nonExecs) && boardStructureOk execs nonExecs

/-- Source: DL 63/2020 [anexo] art. 13 n.º 4 (vigor 2024-12-18). The chair, elected by shareholders, may
not hold executive functions. -/
def chairOk (chairIsExecutive : Bool) : Bool := !chairIsExecutive

/-- The size bounds of art. 13 n.º 1 are implied by the structure of n.º 2 (with art. 15 n.º 1). -/
theorem board_bounds_redundant (e x : Nat) :
    boardCompositionOk e x = boardStructureOk e x := by
  apply Bool.eq_iff_iff.mpr
  unfold boardCompositionOk boardStructureOk boardSizeOk execCommitteeSizeOk
  simp; omega

/-- With an executive committee the board has at least 7 members; 4 is reached only without one. -/
theorem board_with_exec_committee_ge_seven (e x : Nat) (h : boardCompositionOk e x = true) (he : e ≠ 0) :
    7 ≤ 3 + e + x := by
  unfold boardCompositionOk boardStructureOk boardSizeOk execCommitteeSizeOk at h
  simp at h; omega

/-- Source: DL 63/2020 [anexo] art. 15 n.º 5 (vigor 2024-12-18). Delegation to the executive committee
ends by board resolution or automatically on replacement of its chair or of a majority of its members, or
at the end of the delegating board's term. -/
def delegationCeases (boardRevokes chairReplaced boardTermEnded : Bool) (replacedMembers committeeSize : Nat) :
    Bool :=
  boardRevokes || chairReplaced || decide (2 * replacedMembers > committeeSize) || boardTermEnded

/-- Source: DL 63/2020 [anexo] art. 15 n.º 2 (vigor 2024-12-18). Executive-committee vote: the chair has a
casting vote on a tie. -/
def execDecision (forV against : Nat) (chairFor : Bool) : Bool :=
  forV > against || (forV == against && chairFor)

/-! ## Estatutos art. 14 — caução and insurance -/

/-- Source: DL 63/2020 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Caução deadline: 30 days after
designation; compliance if dispensed or provided by then. -/
def cautionCompliant (dispensed : Bool) (designationDay : Nat) (providedDay : Option Nat) : Bool :=
  dispensed || match providedDay with
    | some p => decide (p ≤ designationDay + 30)
    | none => false

/-- Source: DL 63/2020 [anexo] art. 14 n.º 2 e n.º 3 (vigor 1900-01-01). Insurance premium borne by BPF:
the whole premium when the caução is dispensed; otherwise only the part above the premium for the legal
minimum. -/
def bpfInsuranceShare (dispensed : Bool) (premium premiumForLegalMinimum : Cents) : Cents :=
  if dispensed then premium else max 0 (premium - premiumForLegalMinimum)

theorem bpf_share_le_premium (d : Bool) (p m : Cents) (hp : 0 ≤ p) (hm : 0 ≤ m) :
    bpfInsuranceShare d p m ≤ p := by
  unfold bpfInsuranceShare Cents at *; cases d <;> simp <;> omega

/-! ## Estatutos art. 17 — board meetings -/

/-- Source: DL 63/2020 [anexo] art. 17 n.º 1 (vigor 1900-01-01). The board meets when convened by the
chair or two directors, and at least once every two months. -/
def boardConvened (byChair : Bool) (directorsConvening : Nat) : Bool := byChair || directorsConvening ≥ 2
def boardFrequencyOk (meetingsInBimester : Nat) : Bool := meetingsInBimester ≥ 1

/-- Source: DL 63/2020 [anexo] art. 17 n.º 4 e n.º 5 (vigor 1900-01-01). Quorum: a majority of members
present or represented; each director represents at most two absent ones. -/
def boardQuorum (members present represented : Nat) : Bool :=
  represented ≤ 2 * present && present + represented ≤ members && 2 * (present + represented) > members

/-- Source: DL 63/2020 [anexo] art. 17 n.º 6 (vigor 1900-01-01). Simple majority of those present or
represented; the chair's casting vote breaks a tie. -/
def boardDecision (forV against : Nat) (chairFor : Bool) : Bool :=
  forV > against || (forV == against && chairFor)

/-- A board quorum can be formed with `p` directors physically present iff `6p > n`. -/
theorem board_quorum_iff (n p : Nat) (hp : p ≤ n) :
    (∃ r, boardQuorum n p r = true) ↔ 6 * p > n := by
  unfold boardQuorum
  constructor
  · rintro ⟨r, h⟩; simp at h; omega
  · intro h; exact ⟨min (2 * p) (n - p), by simp; omega⟩

/-- On a 12-member board, 3 directors present suffice for a quorum. -/
example : boardQuorum 12 3 4 = true := by decide

/-! ## Estatutos art. 18 — chair substitution, definitive absence -/

inductive ChairSubstitute | vicePresident | execChair | designatedMember | longestServing
  deriving DecidableEq, Repr

/-- Source: DL 63/2020 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Order of substitution of the board chair:
vice-president, executive-committee chair, member designated on appointment, longest-serving (then oldest). -/
def chairSubstitute (vpAvailable execChairAvailable designatedAvailable : Bool) : ChairSubstitute :=
  if vpAvailable then .vicePresident
  else if execChairAvailable then .execChair
  else if designatedAvailable then .designatedMember
  else .longestServing

/-- Source: DL 63/2020 [anexo] art. 18 n.º 4 (vigor 1900-01-01). An executive-committee member is
definitively absent after unjustified absence from more than one fifth of its meetings in a financial year. -/
def execDefinitivelyAbsent (unjustifiedAbsences meetingsInYear : Nat) : Bool :=
  5 * unjustifiedAbsences > meetingsInYear

/-! ## Estatutos art. 19 — binding BPF -/

/-- Source: DL 63/2020 [anexo] art. 19 n.º 1 e n.º 2 (vigor 1900-01-01). BPF is bound by a majority of the
board, two executive-committee members, one executive director within delegated powers, or an attorney
within the mandate; mere routine acts by any board member. -/
def bpfBound (boardSigners boardSize execSigners : Nat) (singleExecWithinDelegation attorneyWithinMandate
    routineActByBoardMember : Bool) : Bool :=
  decide (2 * boardSigners > boardSize) || execSigners ≥ 2 || singleExecWithinDelegation ||
    attorneyWithinMandate || routineActByBoardMember

/-! ## Estatutos art. 22 — audit committee -/

/-- Source: DL 63/2020 [anexo] art. 22 n.º 3 e n.º 4 (vigor 1900-01-01). Meetings convened at least five
days in advance; quorum is a majority of members. -/
def auditNoticeOk (convocationDay meetingDay : Nat) : Bool := convocationDay + 5 ≤ meetingDay
def auditQuorum (members present : Nat) : Bool := 2 * present > members

/-- Source: DL 63/2020 [anexo] art. 22 n.º 1 e n.º 5 (vigor 1900-01-01). Simple majority of votes cast,
chair's casting vote. -/
def auditDecision (forV against : Nat) (chairFor : Bool) : Bool :=
  forV > against || (forV == against && chairFor)

/-- Source: DL 63/2020 [anexo] art. 22 n.º 2 e n.º 6 (vigor 1900-01-01). Meets at least once every two
months; a member loses office after, without accepted justification in a financial year, missing two
committee meetings, or a general meeting, or two board meetings to which convened. -/
def auditFrequencyOk (meetingsInBimester : Nat) : Bool := meetingsInBimester ≥ 1
def auditLosesOffice (missedCommittee missedGM missedBoard : Nat) : Bool :=
  missedCommittee ≥ 2 || missedGM ≥ 1 || missedBoard ≥ 2

/-- The three-member audit committee can deliberate with two present. -/
example : auditQuorum 3 2 = true ∧ auditQuorum 3 1 = false := by decide

/-! ## Estatutos arts. 25–26 — consultative council -/

/-- Source: DL 63/2020 [anexo] art. 25 n.º 1 (vigor 1900-01-01). Council of 10 to 20 members. -/
def councilSizeOkStatutes (n : Nat) : Bool := 10 ≤ n && n ≤ 20

/-- Source: DL 63/2020 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Members and chair designated by the
Government member responsible for economy (own initiative or on board proposal). -/
def designationValidStatutes (byEconomy _byFinance : Bool) : Bool := byEconomy

/-- Source: DL 63/2020 [anexo] art. 25 n.º 3 (vigor 1900-01-01). Three-calendar-year terms; re-election
only once (so at most two terms). -/
def councilMayBeReelected (priorReelections : Nat) : Bool := priorReelections < 1

/-- Council members' maximum terms: art. 7 n.º 2 yields to the stricter statutory limit of art. 25 n.º 3. -/
def councilMaxTerms : Nat := 1 + ((List.range 10).filter (fun k =>
  mayReappoint k (!councilMayBeReelected k))).length

theorem council_terms_statutes_prevail : councilMaxTerms = 2 ∧ maxTermsArt7 = 4 := by decide

theorem council_size_same (n : Nat) : councilSizeOkDecreto n = councilSizeOkStatutes n := rfl

/-- FINDING: a designation by the economy member alone satisfies the Estatutos but not the decree. -/
theorem council_designation_conflict :
    designationValidStatutes true false = true ∧ designationValidDecreto true false = false := by decide

/-- Source: DL 63/2020 [anexo] art. 26 n.º 3, n.º 4, n.º 6 e n.º 7 (vigor 1900-01-01). At least two
meetings a year; at least three days' notice; no quorum; simple majority, chair's casting vote. -/
def councilYearOk (meetingsInYear : Nat) : Bool := meetingsInYear ≥ 2
def councilNoticeOk (sentDay meetingDay : Nat) : Bool := sentDay + 3 ≤ meetingDay
def councilQuorum (_members _present : Nat) : Bool := true
def councilDecision (forV against : Nat) (chairFor : Bool) : Bool :=
  forV > against || (forV == against && chairFor)

/-! ## Estatutos art. 28 — application of profits -/

/-- Source: DL 63/2020 [anexo] art. 28 n.º 1 e n.º 3 (vigor 1900-01-01). Net profit first goes to the
legal reserve/own-funds requirement; of the distributable rest, the general meeting may (simple majority)
retain any part; the remainder is shared pro rata to shareholdings. Returns the holder's dividend times
`totalShares` (exact, no rounding stated). -/
def distributablePool (netProfit legalReserveAllocation retainedByGM : Cents) : Cents :=
  max 0 (netProfit - legalReserveAllocation - retainedByGM)

def dividendScaled (pool : Cents) (holderShares : Nat) : Int := pool * holderShares

/-- Pro-rata shares of the four shareholders exhaust the pool exactly. -/
theorem dividends_exhaust_pool (pool : Cents) :
    (anexoShares.map (dividendScaled pool)).foldl (· + ·) 0 = pool * totalShares := by
  simp only [anexoShares, dividendScaled, totalShares, List.map_cons, List.map_nil, List.foldl_cons,
    List.foldl_nil]
  unfold Cents at *; omega

end Law.Acts.DL_63_2020.P007
