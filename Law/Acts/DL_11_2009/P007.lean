import Law.Common

/-!
# DL 11/2009 — Polis Litoral - Ria de Aveiro, S. A. (batch P007)

Articles formalized:
* [decreto] art. 6 — initial share capital, State / CIRA split, CIRA paying-in schedule, who may join a capital increase.
* [decreto] art. 9 — first general meeting by the 30.º dia útil after entry into force.
* [anexo] art. 5 — share capital (same figures) and the capital-increase procedure.
* [anexo] art. 7 — shareholders' pre-emption right; ≥ 30-day registered-letter notice.
* [anexo] art. 10 — general-meeting competence threshold for real estate (> 20 % of capital) and simple majority.
* [anexo] art. 11, 13, 17 — composition of mesa / board / fiscal único and three-year mandates, holdover.
* [anexo] art. 15 — board quorum, majority and casting vote.
* [anexo] art. 19 — conselho consultivo: 24 members and the 20-day opinion deadline.

Modelling choices:
* Money in cents; rates in milli-percent (`Law.Common`).
* The entry-into-force date of the decree and the holiday calendar are parameters (not in this batch). Working days
  are Monday–Friday that are not holidays. The 20-day deadline of [anexo] art. 19 n.º 3 does not say how days are
  counted, so the counting rule is a parameter (`Date → Bool`); use `fun _ => true` for calendar days.
* [anexo] art. 15 n.º 2 "maioria de votos dos membros presentes ou representados" is read as more than half of the
  members present or represented; a tie (exactly half) is broken by the president's casting vote.
* "Mandato de três anos" is modelled as ending on the same day-month three years later.

Notes (not findings):
* [decreto] art. 6 n.º 2: CIRA pays its € 13 508 000 in six "prestações semestrais, iguais"; 1 350 800 000 cents is
  not divisible by 6 (`cira_installments_not_equal_to_the_cent`), so the instalments can only be equal up to a
  rounding cent. Harmless drafting slip.
* The 56 % / 44 % percentages match the euro amounts exactly (`capital_split_consistent`); decree and statutes give
  identical figures.
* On a 3-member board a voting tie with quorum is only possible when exactly two members are present or represented
  (`tie_only_with_two_present`), so the casting vote matters only then.

Findings: none.

Left out: the purely organisational lists of competences ([anexo] art. 10 n.º 1 except f)), the identity of the
conselho consultivo's members beyond their count, and art. 19 n.º 2 (subject matter of opinions).
-/

namespace Law.Acts.DL_11_2009.P007

open Law

/-! ## Capital -/

/-- Source: DL 11/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Initial share capital € 30 700 000 (cents). -/
def initialCapital : Cents := 3070000000

/-- Source: DL 11/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). State's share: 56 %, € 17 192 000. -/
def stateShare : Cents := 1719200000
/-- Source: DL 11/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). State's percentage, 56 % in milli-percent. -/
def stateRate : Rate := 56000

/-- Source: DL 11/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). CIRA's share: 44 %, € 13 508 000. -/
def ciraShare : Cents := 1350800000
/-- Source: DL 11/2009 [decreto] art. 6 n.º 1 (vigor 1900-01-01). CIRA's percentage, 44 % in milli-percent. -/
def ciraRate : Rate := 44000

/-- Source: DL 11/2009 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Share capital in the statutes: € 30 700 000. -/
def statutesCapital : Cents := 3070000000
/-- Source: DL 11/2009 [anexo] art. 5 n.º 1 (vigor 1900-01-01). State / CIRA amounts in the statutes. -/
def statutesShares : Cents × Cents := (1719200000, 1350800000)

/-- Percentages, amounts and total agree exactly, and decree and statutes give the same figures. -/
theorem capital_split_consistent :
    stateShare + ciraShare = initialCapital ∧
    scaled initialCapital stateRate = stateShare * 100000 ∧
    scaled initialCapital ciraRate = ciraShare * 100000 ∧
    statutesCapital = initialCapital ∧ statutesShares = (stateShare, ciraShare) := by decide

/-- Source: DL 11/2009 [decreto] art. 6 n.º 2 (vigor 1900-01-01). CIRA pays in six equal semi-annual instalments,
the first at incorporation: instalment `k` (0-based, k < 6) falls `6k` months after incorporation. Returns the
month offset of each instalment. -/
def ciraInstalmentMonthOffsets : List Nat := (List.range 6).map (· * 6)

/-- Source: DL 11/2009 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Cumulative amount CIRA must have paid after the
`n`-th instalment (n ≤ 6), exact in units of 1/6 cent: `n * ciraShare` sixths. -/
def ciraPaidSixths (n : Nat) : Int := (min n 6 : Nat) * ciraShare

theorem cira_last_instalment_30_months : ciraInstalmentMonthOffsets.getLast? = some 30 := by decide

theorem cira_fully_paid_after_six : ciraPaidSixths 6 = 6 * ciraShare := by decide

/-- Note: six equal instalments of € 13 508 000 cannot be equal to the cent. -/
theorem cira_installments_not_equal_to_the_cent : ciraShare % 6 ≠ 0 := by decide

/-- Kinds of entity relevant to [decreto] art. 6 n.º 3. -/
inductive Entity where
  | publicLegalPerson
  /-- a company; `publicStake` is the stake (milli-percent) held by the State or territorial public legal persons -/
  | company (publicStake : Rate)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 11/2009 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Who may enter the capital by a capital increase:
public legal persons, and companies exclusively or majority-held by the State or other territorial public legal
persons ("maioritariamente" read as more than 50 %). -/
def mayJoinCapitalIncrease : Entity → Bool
  | .publicLegalPerson => true
  | .company s => decide (s > 50000)
  | .other => false

/-- Source: DL 11/2009 [anexo] art. 5 n.º 2 (vigor 1900-01-01). A capital increase (cash or in kind, one or more
times) is valid when resolved by the shareholders in a general meeting convened for that purpose; the precise
terms may be set by the board only if the general meeting delegated them. -/
def capitalIncreaseValid (gaResolution convenedForPurpose termsByBoard delegatedToBoard : Bool) : Bool :=
  gaResolution && convenedForPurpose && (!termsByBoard || delegatedToBoard)

/-! ## Day counting -/

/-- Business day: Monday–Friday and not a holiday (holiday calendar is a parameter). -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !holiday t

/-- The `n`-th day after `start` (exclusive) satisfying `counts`, searching at most `fuel` days. -/
def nthCountedDay (counts : Date → Bool) : (fuel : Nat) → (cur : Date) → (n : Nat) → Option Date
  | _, cur, 0 => some cur
  | 0, _, _ + 1 => none
  | fuel + 1, cur, n + 1 =>
    let nxt := cur.addDays 1
    if counts nxt then nthCountedDay counts fuel nxt n else nthCountedDay counts fuel nxt (n + 1)

/-- Source: DL 11/2009 [decreto] art. 9 (vigor 1900-01-01). Last day for the first general meeting (at the
registered office, to elect the corporate officers): the 30.º dia útil after the decree's entry into force. -/
def firstGAdeadline (holiday : Date → Bool) (entryIntoForce : Date) : Option Date :=
  nthCountedDay (isWorkingDay holiday) 400 entryIntoForce 30

/-- Source: DL 11/2009 [decreto] art. 9 (vigor 1900-01-01). The first general meeting complies when held at the
registered office no later than the deadline. -/
def firstGAcompliant (holiday : Date → Bool) (entryIntoForce meeting : Date) (atSeat : Bool) : Bool :=
  atSeat && match firstGAdeadline holiday entryIntoForce with
    | some d => decide (meeting ≤ d)
    | none => false

/-- Without holidays, 30 working days after a Monday is the Monday six weeks later
(example with 2026-01-05, a Monday). -/
example : firstGAdeadline (fun _ => false) ⟨2026, 1, 5⟩ = some ⟨2026, 2, 16⟩ := by decide +kernel

/-! ## Pre-emption ([anexo] art. 7) -/

/-- Source: DL 11/2009 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Shareholders have pre-emption on onerous
transfers of shares only. -/
def preemptionApplies (onerous : Bool) : Bool := onerous

/-- Source: DL 11/2009 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Notice to shareholders is regular when the
transferor first communicated in writing to the board (object, price, payment terms, other relevant
circumstances), and the board then notified the shareholders by registered letter at least 30 days in advance. -/
def preemptionNoticeValid (writtenCommunicationFirst communicationComplete registeredLetter : Bool)
    (daysNotice : Nat) : Bool :=
  writtenCommunicationFirst && communicationComplete && registeredLetter && decide (daysNotice ≥ 30)

/-- Source: DL 11/2009 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Allocation among pre-emptors: by agreement, or
failing agreement by bidding (licitação). -/
inductive Allocation where | byAgreement | byBidding deriving DecidableEq, Repr

/-- Source: DL 11/2009 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Which allocation method applies. -/
def allocationMethod (preemptorsAgree : Bool) : Allocation :=
  if preemptorsAgree then .byAgreement else .byBidding

/-! ## General meeting ([anexo] art. 10) -/

/-- Source: DL 11/2009 [anexo] art. 10 n.º 1 f) (vigor 1900-01-01). Acquiring, disposing of or encumbering real
estate is a general-meeting matter when its value exceeds 20 % of the share capital. -/
def realEstateNeedsGA (capital value : Cents) : Bool := decide (value * 100 > capital * 20)

/-- At the initial capital the threshold is € 6 140 000: exactly that amount stays with the board, one cent more
goes to the general meeting. -/
theorem realEstate_threshold_initial :
    realEstateNeedsGA initialCapital 614000000 = false ∧
    realEstateNeedsGA initialCapital 614000001 = true := by decide

/-- A capital increase can only shrink the set of transactions reserved to the general meeting. -/
theorem realEstate_monotone_capital (c₁ c₂ v : Cents) (h : c₁ ≤ c₂) :
    realEstateNeedsGA c₂ v = true → realEstateNeedsGA c₁ v = true := by
  simp only [realEstateNeedsGA, decide_eq_true_eq]; unfold Cents at *; omega

/-- Source: DL 11/2009 [anexo] art. 10 n.º 2 (vigor 1900-01-01). A resolution passes by a majority of votes cast,
unless the law requires a qualified majority (`qualified = some (num, den)`: favour ≥ num/den of votes cast). -/
def gaResolutionPasses (favour against : Nat) (qualified : Option (Nat × Nat)) : Bool :=
  match qualified with
  | none => decide (favour > against)
  | some (num, den) => decide (favour * den ≥ num * (favour + against)) && decide (favour > 0)

/-! ## Organs and mandates ([anexo] art. 11, 13, 17) -/

/-- Source: DL 11/2009 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Mesa: a chair and a secretary (2 members). -/
def mesaSize : Nat := 2
/-- Source: DL 11/2009 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Board: a chair and two members (3). -/
def boardSize : Nat := 3

/-- Source: DL 11/2009 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Mandate of the mesa: three years. -/
def mesaMandateYears : Nat := 3
/-- Source: DL 11/2009 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Mandate of the board: three years, renewable. -/
def boardMandateYears : Nat := 3
/-- Source: DL 11/2009 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Mandate of the fiscal único: three years. -/
def fiscalMandateYears : Nat := 3

/-- Nominal end of a mandate of `years` starting on `start`. -/
def mandateEnd (start : Date) (years : Nat) : Date := ⟨start.y + years, start.m, start.d⟩

/-- Source: DL 11/2009 [anexo] art. 11 n.º 2 (vigor 1900-01-01). A mesa member remains in office after the
nominal end until the successor takes office (posse). -/
def mesaInOffice (start today : Date) (successorPosse : Option Date) : Bool :=
  match successorPosse with
  | some p => decide (start ≤ today) && decide (today < p)
  | none => decide (start ≤ today)

/-- Source: DL 11/2009 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Fiscal único and alternate, elected by the general
meeting; n.º 3: both must be ROC or ROC firms. -/
def fiscalEligible (electedByGA isROCorFirm : Bool) : Bool := electedByGA && isROCorFirm

/-! ## Board meetings ([anexo] art. 15) -/

/-- Source: DL 11/2009 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Quorum: a majority of the members present or
represented (n.º 3: representation by another director by letter to the chair). -/
def boardQuorum (presentOrRepresented : Nat) : Bool := decide (2 * presentOrRepresented > boardSize)

/-- Source: DL 11/2009 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Outcome: needs quorum; passes with more than half
of those present or represented in favour; on an exact tie the chair's casting vote decides. -/
def boardPasses (present favour : Nat) (chairInFavour : Bool) : Bool :=
  boardQuorum present &&
    (decide (2 * favour > present) || (decide (2 * favour = present) && chairInFavour))

/-- On the 3-member board, a tie with quorum is only possible with exactly two present or represented. -/
theorem tie_only_with_two_present (present favour : Nat) (hp : present ≤ boardSize) :
    boardQuorum present = true → 2 * favour = present → present = 2 := by
  simp only [boardQuorum, boardSize, decide_eq_true_eq] at *; omega

/-- With quorum, one vote in favour never suffices unless it is the chair's on a two-member sitting. -/
theorem single_vote_needs_chair (chair : Bool) :
    boardPasses 2 1 chair = chair ∧ boardPasses 3 1 chair = false := by
  cases chair <;> decide

/-! ## Conselho consultivo ([anexo] art. 19) -/

/-- Source: DL 11/2009 [anexo] art. 19 n.º 1 (vigor 1900-01-01). One representative from each entity in a)–aa):
11 public bodies / companies, the University of Aveiro and 12 municipalities — 24 members. -/
def consultiveMembers : Nat := 24

/-- Source: DL 11/2009 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Municipalities n)–aa). -/
def consultiveMunicipalities : List String :=
  ["Espinho", "Águeda", "Albergaria-a-Velha", "Aveiro", "Estarreja", "Ílhavo", "Murtosa",
   "Oliveira do Bairro", "Ovar", "Sever do Vouga", "Vagos", "Mira"]

theorem municipalities_are_half : 2 * consultiveMunicipalities.length = consultiveMembers := by decide

/-- Source: DL 11/2009 [anexo] art. 19 n.º 3 (vigor 1900-01-01). The opinion (in a meeting or as individual
opinions) is due within 20 days of the chair's request; `counts` is the day-counting rule. -/
def opinionDeadline (counts : Date → Bool) (request : Date) : Option Date :=
  nthCountedDay counts 400 request 20

/-- Source: DL 11/2009 [anexo] art. 19 n.º 3 (vigor 1900-01-01). An opinion is timely if issued by the deadline. -/
def opinionTimely (counts : Date → Bool) (request issued : Date) : Bool :=
  match opinionDeadline counts request with
  | some d => decide (issued ≤ d)
  | none => false

/-- Calendar-day reading: a request on 2026-03-01 is due by 2026-03-21. -/
example : opinionDeadline (fun _ => true) ⟨2026, 3, 1⟩ = some ⟨2026, 3, 21⟩ := by decide +kernel

end Law.Acts.DL_11_2009.P007
