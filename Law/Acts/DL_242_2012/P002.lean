import Law.Common

/-!
# Decreto-Lei n.º 242/2012 (regime jurídico dos serviços de pagamento e da moeda eletrónica), batch 002

## Articles formalized
DL 242/2012 [anexo]: art. 79 (scope of the execution-time subsection, agreed longer periods), art. 80 (credit deadline
of one business day, paper extension, the expired cross-border extension, payee duties), art. 91-B (redemption of
electronic money: when a fee is allowed, what is refunded), art. 92 (out-of-court dispute resolution duties), art. 94 and
95 (coima frames), art. 96 (accessory sanctions and their durations, publication channels), art. 98 (attempt and
negligence halve the frames), art. 101 (adaptation of existing contracts), art. 102 (tacit acceptance).

## Modelling choices and readings
* Money in cents (`Law.Cents`).
* "Dias úteis" are counted as business-day numbers (the statute gives no calendar); "dias" in art. 92 n.º 6 as elapsed calendar
  days, with a day number (for instance `Date.toDays`) as the argument, so the deadline day itself is on time.
  Periods in months/years are `addMonths`/`addYears` (same day later; if it does not exist, the last day of the month).
* Art. 80 n.º 2 "até 1 de janeiro de 2012" is read as inclusive and as a bound on the date the order is received. The
  diploma was published on 2012-11-07, so the clause is spent for every order the diploma governs (`art80_n2_spent`).
* Art. 80 n.º 3 adds one business day to "os prazos referidos nos números anteriores"; it is read as adding to whichever
  period applies (1 day, or the agreed 3 days).
* Art. 91-B n.º 3: the three cases are tested from the dates of the request, of the contract term and of any early
  termination by the holder. "Proporcional e baseada nos custos efetivamente suportados" (n.º 4) is read as: the fee is at
  most the actual cost, with proportionality a Bool input. N.º 6 b) returns the funds requested; n.º 5 and the case after
  one year return the amount requested, which cannot exceed the amount held.
* Art. 92: the "alçada dos tribunais de 1.ª instância" is not in the text, so it is a parameter; "pelo menos duas
  entidades" is a count of adhesions.
* Art. 94/95: the frames are encoded; the letters list the conduct and add no number. Art. 94 n.º 2 sends the penalty to
  art. 21 of DL 57/2008, which is outside the batch, so no frame is encoded for it.
* Art. 98: each frame bound is halved once, whether the act is an attempt, negligent, or both (the text says "nesse
  caso" and halves "os limites"; a second halving is not read in).
* Art. 102: acceptance a) is tested on the day after the two months have elapsed with no opposition made within them;
  b) on a request for a new service made at least one month after the communication.

## Findings
None.

## Left out
DL 242/2012: art. 79 n.º 2 only through the euro/non-euro cases; art. 80 n.º 4 (a duty with no decidable timing, kept as
a Bool); art. 92 n.º 3 to 5 (conformity with a Recommendation, optional ombudsman, FIN-NET routing: Bool inputs only);
art. 94 n.º 2; the list of conduct in art. 94 n.º 1 a) to o) and art. 95 a) to v) beyond the frame.
Art. 102 in the database has a stray paragraph about radiation dose limits after its own text; it belongs to
another act and is ignored.
-/

namespace Law.Acts.DL_242_2012.P002

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Same day `n` months later; if that day does not exist, the last day of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The later of two dates. -/
def laterOf (a b : Date) : Date := if a ≤ b then b else a

theorem le_laterOf_left (a b : Date) : a ≤ laterOf a b := by
  unfold laterOf; split
  · assumption
  · exact Nat.le_refl _

theorem le_laterOf_right (a b : Date) : b ≤ laterOf a b := by
  unfold laterOf; split
  · exact Nat.le_refl _
  · rename_i h
    exact Nat.le_of_lt (Nat.not_le.mp h)

/-! ## DL 242/2012 art. 79 -/

/-- Currency of a payment operation. -/
inductive Currency
  | euro
  | nonEuroMemberState
  | other
  deriving DecidableEq, Repr

/-- Source: DL 242/2012 [anexo] art. 79 n.º 1 and 2 (vigor 1900-01-01). Whether the subsection (arts. 79 to 84) applies:
always in euro; in the currency of a non-euro Member State unless the parties agreed otherwise; never otherwise. -/
def subsectionApplies : Currency → (agreedOtherwise : Bool) → Bool
  | .euro, _ => true
  | .nonEuroMemberState, agreedOtherwise => !agreedOtherwise
  | .other, _ => false

/-- Source: DL 242/2012 [anexo] art. 79 n.º 2 (vigor 1900-01-01). Art. 84 applies to euro and non-euro Member State
operations whatever the parties agreed ("não podem, no entanto, afastar"). -/
def art84Applies : Currency → Bool
  | .euro => true
  | .nonEuroMemberState => true
  | .other => false

/-- Source: DL 242/2012 [anexo] art. 79 n.º 3 (vigor 1900-01-01). An agreed period longer than art. 80's, for an intra-Community
operation, is valid only up to four business days from receipt under art. 75. -/
def agreedLongerPeriodValid (agreedBusinessDays : Nat) : Prop := agreedBusinessDays ≤ 4

instance (n : Nat) : Decidable (agreedLongerPeriodValid n) := inferInstanceAs (Decidable (n ≤ 4))

theorem art84_never_excluded (c : Currency) (a : Bool) (h : subsectionApplies c a = true) :
    art84Applies c = true := by
  cases c <;> simp_all [art84Applies, subsectionApplies]

/-! ## DL 242/2012 art. 80 -/

/-- Source: DL 242/2012 [anexo] art. 80 n.º 1, 2 and 3 (vigor 1900-01-01). Latest business day (counted from the business
day of receipt, which is day 0) by which the payer's provider must credit the payee's provider: 1; or, for a
cross-border operation received on or before 2012-01-01, the agreed period up to 3; plus one for a paper order. -/
def maxCreditBusinessDays (crossBorder : Bool) (received : Date) (agreedBusinessDays : Option Nat)
    (paper : Bool) : Nat :=
  let base :=
    match agreedBusinessDays with
    | some k => if crossBorder && received ≤ ⟨2012, 1, 1⟩ then max 1 (min k 3) else 1
    | none => 1
  base + (if paper then 1 else 0)

/-- Source: DL 242/2012 [anexo] art. 80 n.º 1 (vigor 1900-01-01). The credit is in time if made by the end of the
permitted business day. -/
def creditOnTime (maxDays creditedBusinessDay : Nat) : Prop := creditedBusinessDay ≤ maxDays

/-- Source: DL 242/2012 [anexo] art. 80 n.º 4 (vigor 1900-01-01). The payee's provider must set the value date and make the
amount available once it has received the funds under art. 84; compliant when both are done. -/
def payeeProviderCompliant (fundsReceived valueDateSet madeAvailable : Bool) : Bool :=
  !fundsReceived || (valueDateSet && madeAvailable)

/-- Source: DL 242/2012 [anexo] art. 80 n.º 5 (vigor 1900-01-01). The payee's provider transmits the orders within the agreed
deadline; for direct debits the deadline must also allow settlement on the agreed execution date. -/
def transmissionCompliant (directDebit : Bool) (transmittedOn agreedDeadline : Nat)
    (allowsSettlementOnAgreedDate : Bool) : Prop :=
  transmittedOn ≤ agreedDeadline ∧ (directDebit = true → allowsSettlementOnAgreedDate = true)

/-- Never more than 4 business days, so art. 79 n.º 3's ceiling is never exceeded by art. 80 itself. -/
theorem maxCredit_le_art79_cap (c : Bool) (r : Date) (a : Option Nat) (p : Bool) :
    agreedLongerPeriodValid (maxCreditBusinessDays c r a p) := by
  unfold agreedLongerPeriodValid maxCreditBusinessDays
  cases a <;> cases p <;> cases c <;> simp <;> split <;> omega

/-- For orders received after 2012-01-01 the cross-border extension of n.º 2 is gone: the period is 1 business day, or 2
for paper. -/
theorem art80_n2_spent (c : Bool) (r : Date) (a : Option Nat) (p : Bool) (h : ⟨2012, 1, 1⟩ < r) :
    maxCreditBusinessDays c r a p = if p then 2 else 1 := by
  have h' : ¬ (r ≤ ⟨2012, 1, 1⟩) := by
    intro hle; exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hle)
  unfold maxCreditBusinessDays
  cases a <;> cases p <;> simp [h']

/-- The cross-border agreement of n.º 2 is possible at all only for an order received by 2012-01-01. -/
theorem art80_n2_only_until (r : Date) (k : Nat)
    (h : 1 < maxCreditBusinessDays true r (some k) false) : r ≤ ⟨2012, 1, 1⟩ := by
  refine Classical.byContradiction fun hr => ?_
  unfold maxCreditBusinessDays at h
  simp [hr] at h

/-! ## DL 242/2012 art. 91-B -/

/-- Source: DL 242/2012 [anexo] art. 91.º-B n.º 7 (vigor 1900-01-01). The statutory redemption regime (n.os 3 to 6) governs
unless the holder is a non-consumer who merely accepts e-money in payments, whose right follows its contract. -/
def statutoryRedemptionRegime (acceptingNonConsumer : Bool) : Bool := !acceptingNonConsumer

/-- Source: DL 242/2012 [anexo] art. 91.º-B n.º 3 (vigor 1900-01-01). The three cases in which a fee may be charged: a) request
before the fixed term; b) the holder ends a fixed-term contract before the term; c) request more than a year after the
term. -/
def feeCase (term : Option Date) (request : Date) (holderTerminatedOn : Option Date) : Bool :=
  match term with
  | none => false
  | some t =>
    decide (request < t) ||
    (match holderTerminatedOn with | some d => decide (d < t) | none => false) ||
    decide (addYears t 1 < request)

/-- Source: DL 242/2012 [anexo] art. 91.º-B n.º 2, 3 and 4 (vigor 1900-01-01). A fee is allowed only if declared in the
contract, one of the cases of n.º 3 applies, it is proportional, and it does not exceed the costs actually borne. -/
def feeAllowed (declaredInContract : Bool) (term : Option Date) (request : Date)
    (holderTerminatedOn : Option Date) (proportional : Bool) (fee actualCost : Cents) : Prop :=
  declaredInContract = true ∧ feeCase term request holderTerminatedOn = true ∧
  proportional = true ∧ fee ≤ actualCost

/-- Source: DL 242/2012 [anexo] art. 91.º-B n.º 1, 5 and 6 (vigor 1900-01-01). Amount the issuer must refund, at nominal
value. Request at the term or within a year after it: all the held value (n.º 6 a), or all the funds the holder asked for
when the issuer does n.º 6 b) activities and the share is not known beforehand. Otherwise the amount requested (part or
all when before the term, n.º 5). -/
def redemptionAmount (term : Option Date) (request : Date) (held requested : Cents)
    (art8A2eAndShareUnknown : Bool) : Cents :=
  match term with
  | some t =>
    if t ≤ request ∧ request ≤ addYears t 1 then
      (if art8A2eAndShareUnknown then requested else held)
    else requested
  | none => requested

/-- A request is valid when it is positive and not above the value held. -/
def requestValid (held requested : Cents) : Prop := 0 < requested ∧ requested ≤ held

/-- In the window from the term to one year after it, no fee case applies unless the holder ended the contract before the
term. -/
theorem no_fee_in_window (t request : Date) (h1 : t ≤ request) (h2 : request ≤ addYears t 1)
    (term : Option Date) (ht : term = some t) (declared proportional : Bool) (fee cost : Cents) :
    feeAllowed declared term request none proportional fee cost → False := by
  intro ⟨_, hc, _, _⟩
  subst ht
  simp only [feeCase, Bool.or_false] at hc
  have a : ¬ request < t := Nat.not_lt.mpr h1
  have b : ¬ addYears t 1 < request := Nat.not_lt.mpr h2
  simp [a, b] at hc

/-- In that window the refund is the whole held value (unless the n.º 6 b) case), i.e. never less than a partial request
of the holder: full redemption is available. -/
theorem full_redemption_in_window (t request : Date) (h1 : t ≤ request) (h2 : request ≤ addYears t 1)
    (held requested : Cents) :
    redemptionAmount (some t) request held requested false = held := by
  simp [redemptionAmount, h1, h2]

/-! ## DL 242/2012 art. 92 -/

/-- Providers excluded by n.º 7 (art. 7 n.º 1 h) and i), art. 7.º-A n.º 1 f) and g)). -/
inductive Art92Provider
  | art7_1_h | art7_1_i | art7A_1_f | art7A_1_g | other
  deriving DecidableEq, Repr

/-- Source: DL 242/2012 [anexo] art. 92 n.º 7 (vigor 1900-01-01). The four listed provider types are outside the article. -/
def art92Applies : Art92Provider → Bool
  | .other => true
  | _ => false

/-- Source: DL 242/2012 [anexo] art. 92 n.º 1 (vigor 1900-01-01). The duty covers disputes of value at most the alçada of the
first-instance courts. -/
def disputeCovered (value alcada : Cents) : Prop := value ≤ alcada

/-- Source: DL 242/2012 [anexo] art. 92 n.º 2 (vigor 1900-01-01). The offer is made by adhering to at least two qualifying
entities. -/
def adhesionsSufficient (qualifyingEntities : Nat) : Prop := 2 ≤ qualifyingEntities

/-- Source: DL 242/2012 [anexo] art. 92 n.º 6 (vigor 1900-01-01). Communication to Banco de Portugal within 15 days after
adhesion (day numbers). -/
def adhesionCommunicatedOnTime (adhesionDay communicatedDay : Nat) : Prop :=
  communicatedDay ≤ adhesionDay + 15

/-- Source: DL 242/2012 [anexo] art. 92 n.º 1, 2, 5 and 7 (vigor 1900-01-01). A provider meets art. 92 if it is exempt, or
it adheres to at least two entities (each observing Recommendation 98/257/CE, n.º 3) and routes cross-border disputes to
a FIN-NET entity. -/
def art92Compliant (p : Art92Provider) (qualifyingEntities : Nat) (observeRecommendation routesCrossBorderToFinNet : Bool) :
    Prop :=
  art92Applies p = false ∨
  (adhesionsSufficient qualifyingEntities ∧ observeRecommendation = true ∧ routesCrossBorderToFinNet = true)

/-! ## DL 242/2012 arts. 94, 95, 98 -/

/-- Who is sanctioned. -/
inductive Offender
  | collective
  | natural
  deriving DecidableEq, Repr

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Conduct of art. 94 n.º 1 (letters a to o) or n.º 2. -/
inductive Art94Conduct
  | n1 (letter : Fin 15)
  | n2
  deriving DecidableEq, Repr

/-- Source: DL 242/2012 [anexo] art. 94 n.º 1 (vigor 1900-01-01). Frame: 3 000 to 1 500 000 € (ente coletivo), 1 000 to
500 000 € (pessoa singular). -/
def art94Frame : Offender → Frame
  | .collective => ⟨300000, 150000000⟩
  | .natural => ⟨100000, 50000000⟩

/-- Source: DL 242/2012 [anexo] art. 94 n.º 1 and 2 (vigor 1900-01-01). The frame for a conduct: the one above for n.º 1;
none here for n.º 2, which sends the penalty to art. 21 of DL 57/2008 (ASAE). -/
def art94FrameOf : Art94Conduct → Offender → Option Frame
  | .n1 _, o => some (art94Frame o)
  | .n2, _ => none

/-- Source: DL 242/2012 [anexo] art. 95 (vigor 1900-01-01). Frame for the especially serious infractions: 10 000 to
5 000 000 € (ente coletivo), 4 000 to 2 000 000 € (pessoa singular). -/
def art95Frame : Offender → Frame
  | .collective => ⟨1000000, 500000000⟩
  | .natural => ⟨400000, 200000000⟩

/-- Source: DL 242/2012 [anexo] art. 98 (vigor 1900-01-01). Attempt and negligence: minimum and maximum of the frame halved. -/
def halved (f : Frame) : Frame := ⟨f.min / 2, f.max / 2⟩

/-- Source: DL 242/2012 [anexo] art. 98 (vigor 1900-01-01). The frame actually applicable to an infraction of art. 94 or 95:
the frame itself, or the halved one if attempt or negligence. -/
def applicableFrame (base : Frame) (attemptOrNegligence : Bool) : Frame :=
  if attemptOrNegligence then halved base else base

/-- A coima is within a frame. -/
def inFrame (f : Frame) (amount : Cents) : Prop := f.min ≤ amount ∧ amount ≤ f.max

instance (f : Frame) (a : Cents) : Decidable (inFrame f a) := inferInstanceAs (Decidable (_ ∧ _))

theorem frames_wellformed (o : Offender) :
    (art94Frame o).min ≤ (art94Frame o).max ∧ (art95Frame o).min ≤ (art95Frame o).max := by
  cases o <;> decide

theorem halved_inside (a b : Int) (h0 : 0 ≤ a) (h : a ≤ b) :
    (halved ⟨a, b⟩).min ≤ (halved ⟨a, b⟩).max ∧ (halved ⟨a, b⟩).min ≤ a ∧ (halved ⟨a, b⟩).max ≤ b := by
  show a / 2 ≤ b / 2 ∧ a / 2 ≤ a ∧ b / 2 ≤ b
  omega

/-- A negligent art. 95 infraction still has a higher minimum and maximum than an ordinary art. 94 infraction, for both
kinds of offender. -/
theorem negligent_95_above_94 (o : Offender) :
    (art94Frame o).min < (halved (art95Frame o)).min ∧ (art94Frame o).max < (halved (art95Frame o)).max := by
  cases o <;> decide

theorem art94_n2_has_no_local_frame (o : Offender) : art94FrameOf .n2 o = none := rfl

/-! ## DL 242/2012 art. 96 -/

/-- Accessory sanctions of n.º 1 a) to e). -/
inductive Accessory
  | publication | seizure | voteSuspension | disqualification | activityBan
  deriving DecidableEq, Repr

/-- Which article the infraction is under. -/
inductive Gravity
  | art94 | art95
  deriving DecidableEq, Repr

/-- Source: DL 242/2012 [anexo] art. 96 n.º 1 c), d) and e) (vigor 1900-01-01). A duration in months is valid: vote suspension
1 to 10 years; disqualification 6 months to 3 years (art. 94) or 1 to 10 years (art. 95); activity ban up to 3 years
(positive). Publication and seizure carry no duration. -/
def durationValid : Accessory → Gravity → Option Nat → Prop
  | .publication, _, d => d = none
  | .seizure, _, d => d = none
  | .voteSuspension, _, some m => 12 ≤ m ∧ m ≤ 120
  | .voteSuspension, _, none => False
  | .disqualification, .art94, some m => 6 ≤ m ∧ m ≤ 36
  | .disqualification, .art95, some m => 12 ≤ m ∧ m ≤ 120
  | .disqualification, _, none => False
  | .activityBan, _, some m => 0 < m ∧ m ≤ 36
  | .activityBan, _, none => False

/-- The channels required for the publication of n.º 2. -/
structure PublicationChannels where
  bancoDePortugalSite : Bool
  newspaperAtInfractorExpense : Bool
  nonFinalNotice : Bool
  deriving DecidableEq, Repr

/-- Source: DL 242/2012 [anexo] art. 96 n.º 2 (vigor 1900-01-01). What a publication of a Banco de Portugal decision must
use: if final, the BdP site and a newspaper at the infractor's expense; if challenged in court, the BdP site with an express
notice that it is not final. -/
def requiredChannels (final : Bool) : PublicationChannels :=
  if final then ⟨true, true, false⟩ else ⟨true, false, true⟩

/-- The disqualification bands of art. 94 (6 to 36 months) and art. 95 (12 to 120 months) overlap, e.g. at 24 months. -/
theorem disqualification_bands_overlap : ∃ m, durationValid .disqualification .art94 (some m) ∧
    durationValid .disqualification .art95 (some m) :=
  ⟨24, by simp [durationValid]⟩

/-! ## DL 242/2012 art. 101 -/

/-- Source: DL 242/2012 [anexo] art. 101 n.º 2 (vigor 1900-01-01). Deadline for adapting pre-existing contracts: six months
from entry into force of the regime (a parameter: the consolidated text does not fix the date). -/
def adaptationDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 6

/-- Source: DL 242/2012 [anexo] art. 101 n.º 2 (vigor 1900-01-01). Adaptation is on time if done by the deadline. -/
def adaptationOnTime (entryIntoForce adaptedOn : Date) : Prop := adaptedOn ≤ adaptationDeadline entryIntoForce

instance (a b : Date) : Decidable (adaptationOnTime a b) := inferInstanceAs (Decidable (_ ≤ _))

/-- Source: DL 242/2012 [anexo] art. 101 n.º 1 (vigor 1900-01-01). Pre-existing contracts stay valid; a provision of the new
regime applies at once if it is more favourable to the user. -/
def newProvisionAppliesToOldContract (moreFavourableToUser : Bool) : Bool := moreFavourableToUser

/-- Source: DL 242/2012 [anexo] art. 101 n.º 3 (vigor 1900-01-01). The notice of the adapted terms is valid if it contains a full
copy and goes by the agreed means or, absent agreement, by letter that highlights the essential adaptations, the conditions
of tacit acceptance (art. 102) and how to refuse. -/
def adaptationNoticeValid (fullCopy : Bool) (agreedMeans : Option Bool)
    (letterHighlightsAdaptations letterStatesAcceptanceTerms letterStatesHowToRefuse : Bool) : Bool :=
  fullCopy &&
  (match agreedMeans with
   | some usedAgreed => usedAgreed
   | none => letterHighlightsAdaptations && letterStatesAcceptanceTerms && letterStatesHowToRefuse)

/-! ## DL 242/2012 art. 102 -/

/-- Source: DL 242/2012 [anexo] art. 102 a) (vigor 1900-01-01). Accepted by silence: today is after the two months from
receipt and no opposition was made within them. -/
def silentAcceptance (received today : Date) (oppositionOn : Option Date) : Prop :=
  addMonths received 2 < today ∧
  (match oppositionOn with | some d => addMonths received 2 < d | none => True)

/-- Source: DL 242/2012 [anexo] art. 102 b) (vigor 1900-01-01). Accepted by conduct: a new service is requested under the
adapted contract at least one month after the communication (and not after today). -/
def conductAcceptance (communicated today : Date) (newServiceRequestOn : Option Date) : Prop :=
  match newServiceRequestOn with
  | some r => addMonths communicated 1 ≤ r ∧ r ≤ today
  | none => False

/-- Source: DL 242/2012 [anexo] art. 102 (vigor 1900-01-01). The conditions are accepted if a) or b) holds. -/
def tacitlyAccepted (received today : Date) (oppositionOn newServiceRequestOn : Option Date) : Prop :=
  silentAcceptance received today oppositionOn ∨ conductAcceptance received today newServiceRequestOn

/-- Reading, not a finding: a request for a new service one month after the communication counts as acceptance even if
the user already opposed within the two months (b) does not look at opposition). -/
theorem conduct_overrides_opposition :
    tacitlyAccepted ⟨2020, 1, 10⟩ ⟨2020, 2, 20⟩ (some ⟨2020, 2, 1⟩) (some ⟨2020, 2, 15⟩) := by
  right; simp [conductAcceptance, addMonths, Date.daysInMonth]; decide

end Law.Acts.DL_242_2012.P002
