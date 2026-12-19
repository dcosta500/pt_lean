import Law.Common

/-!
# DL 209/2000 (PARPÚBLICA restructuring): capital, derogations, reprivatisation receipts, registrations,
# and the FUNDIESTAMO (anexo V) / SAGESECUR (anexo VI) statutes

## Articles formalized
* [decreto] art. 2 (PARPÚBLICA capital increase, partial realisation in kind), 5 n.º 1 a)-b) (derogations: stakes
  below 10 %, disposal within one year), 9 (allocation of reprivatisation receipts, compensation, 30-day delivery),
  21 (effects of the statutes towards third parties, 90-day registration, later amendments), 22 (exemptions from
  fees and emoluments, 3-year window for capital increases, carve-out of n.º 6).
* [anexo5] art. 10, 14, 21 and [anexo6] art. 11, 15, 22: general meeting notice (21 days), first-call quorum (51 %
  of capital), qualified resolutions (51 % of votes of the capital), board meetings and voting (simple majority of
  those present or represented, casting vote), three-calendar-year terms with holdover.
* [anexo6] art. 5: SAGESECUR capital 2 500 000 EUR = 500 000 shares x 5 EUR.

## Modelling choices and readings
* Money in `Cents`. Percentages of capital are compared exactly as `100 * part ≥ 51 * total`.
* Art. 5 n.º 1: DL 495/88 was not read; its general permission is a `Bool` input (`generalRuleAllows`). The
  derogation adds a permission for PARPÚBLICA in exactly the cases named (stake below 10 % of voting capital; disposal
  less than one year after acquisition). "One year" is checked as acquisition + 1 year (calendar), on `Date.key`.
* Art. 9: which allocation is chosen, and the compensation value, are left to the Minister's despacho (inputs).
  The 30-day delivery period is counted in calendar days from the despacho (`Date.addDays`).
* Art. 21 / 22 n.º 4: the date of entry into force of DL 209/2000 is not stated in the DB text of the batch, so it
  is a parameter `entry`. The 3-year window of art. 22 n.º 4 ends on the same day-month three years later; the
  deed must be executed on or before that day ("até ao termo do prazo").
* Art. 22 n.º 6: the exemptions of n.º 3-5 never cover personal emoluments nor the emolument share of notaries,
  registrars and officials; modelled by charging those components in every case.
* Anexo V art. 21 / anexo VI art. 22 n.º 1: "três anos civis ... contando-se como completo o ano civil da
  designação": the term ends on 31 December of designation year + 2. n.º 2: holdover until the successor is elected.

## Notes (not findings)
* Art. 2: the in-kind contribution (388 128 555 EUR) is below the new capital (2 000 000 000 EUR), consistent with
  "parcialmente realizado" (`art2_partial`); the unrealised remainder is 1 611 871 445 EUR.
* Anexo V art. 10 / anexo VI art. 11 n.º 3: qualified resolutions need 51 % of the votes of the whole capital "tanto
  em primeira como em segunda convocação"; so a second-call meeting with less than 51 % of capital present cannot
  pass them (`qualified_needs_51_present`), and at a first call with exactly the minimum quorum a qualified
  resolution needs every vote present (`qualified_at_min_quorum_unanimous`). This is a design choice, not a defect.
* Anexo V art. 21 / anexo VI art. 22: designation late in a year shortens the effective term to just over two years
  (`late_designation_short_term`).
* The two annexes' meeting, board and term rules are textually identical; one definition serves both.

## Findings
None.

## Left out
Art. 5 n.º 1 c) (technical support to the Minister) and n.º 2 (reference to DL 558/99); art. 22 n.º 1-2
(the diploma as title for registration; documentation by minutes): evidentiary, no decidable condition.
Anexo V art. 14 n.º 2 / anexo VI art. 15 n.º 2 (representation by letter) is reflected only in counting represented
directors as present.
-/

namespace Law.Acts.DL_209_2000.P007

open Law

/-! ## Art. 2: PARPÚBLICA capital -/

/-- Source: DL 209/2000 [decreto] art. 2 (vigor 1900-01-01). PARPÚBLICA share capital after the increase: 2 000 000 000 EUR. -/
def parpublicaCapital : Cents := 2000000000 * 100

/-- Source: DL 209/2000 [decreto] art. 2 (vigor 1900-01-01). Part realised by the State's direct holdings (anexo II): 388 128 555 EUR. -/
def parpublicaInKind : Cents := 388128555 * 100

/-- Source: DL 209/2000 [decreto] art. 2 (vigor 1900-01-01). Capital still to be realised after the in-kind contribution. -/
def parpublicaUnrealised : Cents := parpublicaCapital - parpublicaInKind

theorem art2_partial : 0 < parpublicaInKind ∧ parpublicaInKind < parpublicaCapital ∧
    parpublicaUnrealised = 1611871445 * 100 := by decide

/-! ## Art. 5 n.º 1: derogations from DL 495/88 -/

/-- Source: DL 209/2000 [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). PARPÚBLICA may hold a stake below 10 % of the
voting capital regardless of the exceptions of DL 495/88; otherwise the general rule (input) decides. -/
def mayHoldStake (stakeVotes totalVotes : Nat) (generalRuleAllows : Bool) : Bool :=
  generalRuleAllows || decide (stakeVotes * 100 < totalVotes * 10)

/-- Source: DL 209/2000 [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). PARPÚBLICA may dispose of or encumber a stake
before one year from its acquisition, regardless of the exceptions of DL 495/88; otherwise the general rule decides. -/
def mayDispose (acquired act : Date) (generalRuleAllows : Bool) : Bool :=
  generalRuleAllows || decide (act < ⟨acquired.y + 1, acquired.m, acquired.d⟩)

/-- The derogation never removes a permission the general regime gives. -/
theorem derogations_only_widen (s t : Nat) (a d : Date) :
    mayHoldStake s t true = true ∧ mayDispose a d true = true := by
  simp [mayHoldStake, mayDispose]

/-! ## Art. 9: reprivatisation receipts -/

/-- Destinations allowed by art. 9 n.º 1. -/
inductive Destination | deliveredToState | debtAmortisation | newProductiveInvestment
  deriving DecidableEq, Repr

/-- Source: DL 209/2000 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Receipts from reprivatising holdings nationalised
after 25 April 1974 go to one of the listed destinations; the despacho (n.º 2) chooses among them. -/
def coveredReceipt (nationalisedAfter25Apr1974 : Bool) : Bool := nationalisedAfter25Apr1974

/-- Source: DL 209/2000 [decreto] art. 9 n.º 3 (vigor 1900-01-01). PARPÚBLICA is owed compensation (value fixed by
the despacho) exactly when the proceeds are delivered to the State. -/
def compensationOwed (d : Destination) (despachoValue : Cents) : Cents :=
  if d = .deliveredToState then despachoValue else 0

/-- Source: DL 209/2000 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Deliveries to the State are due within 30 days
after the despacho. -/
def deliveryDeadline (despacho : Date) : Date := despacho.addDays 30

/-- Source: DL 209/2000 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Timeliness of a delivery to the State (no deadline
applies to the other destinations). -/
def deliveryOnTime (d : Destination) (despacho delivery : Date) : Bool :=
  d ≠ .deliveredToState || decide (delivery ≤ deliveryDeadline despacho)

theorem compensation_only_for_state (d : Destination) (v : Cents) (h : d ≠ .deliveredToState) :
    compensationOwed d v = 0 := by simp [compensationOwed, h]

/-! ## Art. 21: effects of the statutes and amendments -/

/-- Source: DL 209/2000 [decreto] art. 21 n.º 1 (vigor 1900-01-01). The new statutes bind third parties from entry
into force, whether or not registered. -/
def statutesEffectiveVsThirdParties (entry today : Date) (_registered : Bool) : Bool := decide (entry ≤ today)

/-- Source: DL 209/2000 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Registration must be requested within the 90 days
following entry into force. -/
def registrationRequestOnTime (entry request : Date) : Bool := decide (request ≤ entry.addDays 90)

/-- Source: DL 209/2000 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Later amendments take full effect when resolved
under the statutes and commercial law, reduced to public deed, registered and published. -/
def amendmentEffective (validResolution publicDeed registered published : Bool) : Bool :=
  validResolution && publicDeed && registered && published

theorem effect_independent_of_registration (e t : Date) :
    statutesEffectiveVsThirdParties e t true = statutesEffectiveVsThirdParties e t false := rfl

/-! ## Art. 22: exemptions from fees and emoluments -/

/-- Kind of act for art. 22. -/
inductive ActKind
  | execution             -- n.º 3: other acts executing the diploma (incl. registering the new statutes, appointments)
  | capitalIncrease       -- n.º 4: capital increase of PARPÚBLICA, SAGESTAMO or companies they control
  | propertyFromPublic    -- n.º 5: acquisition/registration of real estate from the State or other public entities
  | other
  deriving DecidableEq, Repr

/-- Source: DL 209/2000 [decreto] art. 22 n.º 4 (vigor 2000-09-07). End of the three-year window from entry into force. -/
def capitalIncreaseWindowEnd (entry : Date) : Date := ⟨entry.y + 3, entry.m, entry.d⟩

/-- Source: DL 209/2000 [decreto] art. 22 n.º 3-5 (vigor 2000-09-07). Whether the act is exempt from fees and
emoluments (capital increases only if the deed is executed by the end of the 3-year window). -/
def exempt (entry : Date) (k : ActKind) (deedDate : Date) : Bool :=
  match k with
  | .execution => true
  | .capitalIncrease => decide (deedDate ≤ capitalIncreaseWindowEnd entry)
  | .propertyFromPublic => true
  | .other => false

/-- Charges on an act: fees/general emoluments, personal emoluments, emolument share of officials. -/
structure Charges where
  general : Cents
  personal : Cents
  officialShare : Cents

/-- Source: DL 209/2000 [decreto] art. 22 n.º 6 (vigor 2000-09-07). Amount due: an exemption removes only the general
fees and emoluments, never the personal emoluments nor the officials' emolument share. -/
def amountDue (entry : Date) (k : ActKind) (deedDate : Date) (c : Charges) : Cents :=
  (if exempt entry k deedDate then 0 else c.general) + c.personal + c.officialShare

theorem exemption_keeps_personal (e d : Date) (k : ActKind) (c : Charges) (hg : 0 ≤ c.general) :
    c.personal + c.officialShare ≤ amountDue e k d c := by
  unfold amountDue
  split <;> (unfold Cents at *; omega)

/-- A capital-increase deed one day after the window end loses the exemption (cliff). -/
theorem capital_increase_cliff (c : Charges) :
    amountDue ⟨2000, 9, 7⟩ .capitalIncrease ⟨2003, 9, 7⟩ c = c.personal + c.officialShare ∧
    amountDue ⟨2000, 9, 7⟩ .capitalIncrease ⟨2003, 9, 8⟩ c = c.general + c.personal + c.officialShare := by
  have h1 : (⟨2003, 9, 7⟩ : Date) ≤ ⟨2003, 9, 7⟩ := by decide
  have h2 : ¬ (⟨2003, 9, 8⟩ : Date) ≤ ⟨2003, 9, 7⟩ := by decide
  constructor
  · simp [amountDue, exempt, capitalIncreaseWindowEnd, h1]
  · simp [amountDue, exempt, capitalIncreaseWindowEnd, h2]

/-! ## Anexo V (FUNDIESTAMO) / anexo VI (SAGESECUR): general meeting -/

/-- Source: DL 209/2000 [anexo5] art. 10 n.º 1 (vigor 1900-01-01). Also DL 209/2000 [anexo6] art. 11 n.º 1 (vigor 1900-01-01).
Registered letter sent at least 21 days before the meeting. -/
def noticeValid (sent meeting : Date) : Bool := decide (sent.addDays 21 ≤ meeting)

/-- Source: DL 209/2000 [anexo5] art. 10 n.º 2 (vigor 1900-01-01). Also DL 209/2000 [anexo6] art. 11 n.º 2 (vigor 1900-01-01).
First-call quorum: shareholders present or represented hold at least 51 % of the capital. -/
def firstCallQuorum (presentCapital totalCapital : Nat) : Bool := decide (51 * totalCapital ≤ 100 * presentCapital)

/-- Resolution subjects of art. 10 n.º 3 / art. 11 n.º 3. -/
inductive Subject | statutesAmendment | merger | demerger | transformation | dissolution | ownShares | ordinary
  deriving DecidableEq, Repr

/-- Source: DL 209/2000 [anexo5] art. 10 n.º 2-3 (vigor 1900-01-01). Also DL 209/2000 [anexo6] art. 11 n.º 2-3 (vigor 1900-01-01).
Qualified subjects pass only with votes for of at least 51 % of the votes of the whole capital, at first or second
call; ordinary subjects are left to general law (input). A first-call meeting needs the quorum. -/
def resolutionPasses (s : Subject) (firstCall : Bool) (presentCapital votesFor totalCapital : Nat)
    (ordinaryPasses : Bool) : Bool :=
  (!firstCall || firstCallQuorum presentCapital totalCapital) &&
  (if s = .ordinary then ordinaryPasses else decide (51 * totalCapital ≤ 100 * votesFor))

theorem qualified_needs_51_present (s : Subject) (fc : Bool) (p v t : Nat) (o : Bool)
    (hs : s ≠ .ordinary) (hv : v ≤ p) (hp : 100 * p < 51 * t) :
    resolutionPasses s fc p v t o = false := by
  simp only [resolutionPasses, hs, if_false]
  cases fc <;> simp <;> omega

theorem qualified_at_min_quorum_unanimous :
    resolutionPasses .merger true 51 51 100 false = true ∧
    resolutionPasses .merger true 51 50 100 false = false := by decide

/-! ## Board of directors -/

/-- Source: DL 209/2000 [anexo5] art. 14 n.º 1 (vigor 1900-01-01). Also DL 209/2000 [anexo6] art. 15 n.º 1 (vigor 1900-01-01).
An extraordinary meeting is validly convened by the chair or by (at least) two directors; ordinary meetings are quarterly. -/
def validConvener (byChair : Bool) (directorsConvening : Nat) : Bool := byChair || decide (2 ≤ directorsConvening)

/-- Source: DL 209/2000 [anexo5] art. 14 n.º 1 (vigor 1900-01-01). Also DL 209/2000 [anexo6] art. 15 n.º 1 (vigor 1900-01-01).
Minimum number of ordinary meetings in a year (one per quarter). -/
def minOrdinaryMeetingsPerYear : Nat := 4

/-- Source: DL 209/2000 [anexo5] art. 14 n.º 2-3 (vigor 1900-01-01). Also DL 209/2000 [anexo6] art. 15 n.º 2-3 (vigor 1900-01-01).
Simple majority of directors present or represented (by letter); on a tie the chair's vote decides. -/
def boardPasses (forVotes againstVotes : Nat) (chairFor : Bool) : Bool :=
  decide (forVotes > againstVotes) || (decide (forVotes = againstVotes) && chairFor)

theorem board_tie_follows_chair (n : Nat) (c : Bool) : boardPasses n n c = c := by
  cases c <;> simp [boardPasses]

/-! ## Term of office -/

/-- Source: DL 209/2000 [anexo5] art. 21 n.º 1 (vigor 1900-01-01). Also DL 209/2000 [anexo6] art. 22 n.º 1 (vigor 1900-01-01).
Three calendar years, the designation year counted as complete: the term ends on 31 December of year + 2. -/
def termEnd (designation : Date) : Date := ⟨designation.y + 2, 12, 31⟩

/-- Source: DL 209/2000 [anexo5] art. 21 n.º 2 (vigor 1900-01-01). Also DL 209/2000 [anexo6] art. 22 n.º 2 (vigor 1900-01-01).
In office from election until the successor is elected (holdover past the term end). -/
def inOffice (elected today : Date) (successorElected : Option Date) : Bool :=
  decide (elected ≤ today) && match successorElected with
    | none => true
    | some s => decide (today < s)

theorem late_designation_short_term :
    (termEnd ⟨2000, 12, 20⟩).toDays - (Date.toDays ⟨2000, 12, 20⟩) < 2 * 366 + 12 := by decide

theorem holdover_after_term (e t : Date) (h : e ≤ t) : inOffice e t none = true := by
  simp [inOffice, h]

/-! ## Anexo VI art. 5: SAGESECUR capital -/

/-- Source: DL 209/2000 [anexo6] art. 5 (vigor 1900-01-01). SAGESECUR capital 2 500 000 EUR, fully paid,
500 000 shares of nominal value 5 EUR. -/
def sagesecurCapital : Cents := 2500000 * 100
/-- Source: DL 209/2000 [anexo6] art. 5 (vigor 1900-01-01). Number of shares and nominal value. -/
def sagesecurShares : Nat := 500000
/-- Source: DL 209/2000 [anexo6] art. 5 (vigor 1900-01-01). Nominal value per share (5 EUR). -/
def sagesecurNominal : Cents := 5 * 100

theorem sagesecur_consistent : (sagesecurShares : Int) * sagesecurNominal = sagesecurCapital := by decide

end Law.Acts.DL_209_2000.P007
