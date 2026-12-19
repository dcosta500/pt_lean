import Law.Common
import Law.Prazos.Counting

/-!
# DL 94/2015 — municipal put option (decreto art. 39) and statutes of the Lisbon and Tagus Valley
# multimunicipal water company (anexo arts. 6, 7, 8, 11, 13, 14, 16, 17, 19, 24, 25, 29)

## Formalized
* decreto art. 39: put option of municipalities over their category A/B shares — eligibility (fully paid
  up, totality), price = capital value + outstanding shareholder remuneration (n.º 3 b): disclosed amount
  minus dividends paid since), the three 17h00 letter deadlines (n.ºs 4–6), the 75-day ceiling on the sale
  date (n.º 5 e)), lapse (n.ºs 4 and 7), set-off (n.º 8) as a flag.
* anexo art. 6: share capital (163 207 560 A + 4 600 000 B, € 1,00 nominal), the 51 % A+C floor,
  holder eligibility, A↔B conversion (2/3 of votes cast, subject to the floor), nullity of transfers.
* anexo art. 7: admissible capital increases, the 51 % floor after the increase, proportional
  subscription and rateio, ≥ 60-day entry period.
* anexo art. 8: validity, consent, preference, exemptions (n.ºs 15–16), the 60-day consent and 30-day
  preference windows, tacit freedom (n.º 9), acquisition price on refusal (n.ºs 11–12), pro-rata split.
* anexo arts. 11, 13, 14, 16, 17, 19, 24, 25, 29: 30-day communication of shareholder agreements;
  minority directors (10 % / 49 %, board ≥ 5) and the C-majority director; participation cut-off;
  5 % meeting request; quorum and alternative-date gap; majorities; board meetings, quorum and
  definitive absence; 3-year mandates with hold-over.

## Modelling choices
* Days are abstract day numbers (as in `Law.Prazos`). "60.º dia a contar, inclusive, de X" is `X + 59`;
  a period "a contar do termo"/"contados da data de receção" without "inclusive" excludes the start day
  (CC 279 b) as modelled in `Law.Prazos`), so ends at `X + n`. `art39_n5_readings` shows the one-day gap
  if n.º 5 were read inclusively too. The 17h00 limit is a minute-of-day bound (1020).
* Percentages are compared by cross-multiplication on share counts (one share, one vote: art. 19 n.º 2).
* "maioria dos respetivos votos" in art. 25 n.º 1 is read as majority of the votes cast.
* Judgment items (relevant interest of the company, justification accepted, simulation proved,
  "entes públicos" under Lei 71/88) are `Bool` inputs.

## Notes (not findings)
* art. 39 n.º 5 e) caps the sale date at 75 days after the municipality receives the company's letter
  but sets no floor, while n.º 6 leaves the municipality until day 60 (inclusive) to desist or proceed:
  `art39_sale_may_precede_decision` — the company may schedule the sale before the municipality's
  decision window closes. Nothing in the article fixes the consequence of the company missing its own
  n.º 5 deadline (only municipal lapse is regulated, n.ºs 4 and 7).
* anexo art. 13 n.º 3 ("Em qualquer caso") requires one director elected with the favourable vote of the
  majority of category C holders, but art. 6 n.º 2 creates no C shares; read strictly the condition
  cannot be met until C shares are issued (`art13_c_rule_needs_c_holders`). The statutes plainly
  anticipate later C issues (art. 7 n.º 1), so this is recorded as a note.
* anexo art. 8 n.º 1 adds nothing to art. 6 n.º 3 b)/c): the same-category holders and merger successors
  must in any case be eligible ("sempre sem prejuízo do aí disposto"); the rule is encoded once.
* anexo art. 19: a merger/cisão/transformação needs only 2/3 of the votes cast "qualquer que seja o
  número de acionistas presente", while a statutes amendment needs holders of more than half of the
  capital: `art19_merger_easier_than_amendment`. Design choice, not an error.
* anexo art. 14 n.º 1: whether "até 10 dias antes" also governs registered shares is ambiguous; both
  readings are encoded and differ (`art14_readings_differ`).
* Initial structure: A alone is ≈ 97,3 % (`art6_initial_floor`); at most 77 625 704 A shares can be
  converted to B from it (`art6_max_conversion`).

## Left out
* art. 39 n.º 3 a) exoneration value, n.º 8 (CC 847.º ff.), n.º 9 (DL 92/2013 art. 6 n.ºs 4–5): not read,
  kept as inputs or references. anexo art. 6 n.ºs 5–7 (share form, CSC 285/286), art. 16 n.º 2
  (CSC 376), art. 17 n.º 1 legal notice period, art. 19 n.ºs 6–7 (minutes), art. 25 n.ºs 4–5:
  references or formalities without a decidable condition beyond what is encoded.
-/

namespace Law.Acts.DL_94_2015.P014

/-! ## Common: deadlines with an hour limit -/

/-- 17h00 as minute of the day. -/
def h17 : Nat := 17 * 60

/-- A letter delivered on `day` at `minute` meets a "até às 17h00 do dia `dl`" deadline. -/
def byFivePm (day minute dl : Nat) : Bool := day < dl || (day == dl && minute ≤ h17)

/-! ## decreto art. 39 — put option -/

inductive Cat | A | B | C
  deriving DecidableEq, Repr

/-- Source: DL 94/2015 [decreto] art. 39 n.º 1 (vigor 1900-01-01). The option covers the totality of the
category A and B shares held from the constitution, only if fully paid up. -/
def art39_optionAvailable (cat : Cat) (heldSinceConstitution fullyPaidUp sellsTotality : Bool) : Bool :=
  (cat == .A || cat == .B) && heldSinceConstitution && fullyPaidUp && sellsTotality

/-- Source: DL 94/2015 [decreto] art. 39 n.º 3 b) (vigor 1900-01-01). Outstanding shareholder remuneration:
amount disclosed in the notes to the last approved accounts minus dividends paid since. -/
def art39_outstandingRemuneration (disclosed paidSince : Cents) : Cents := disclosed - paidSince

/-- Source: DL 94/2015 [decreto] art. 39 n.ºs 1 e 3 (vigor 1900-01-01). What the municipality receives: the
value of the shares in the capital (n.º 3 a), an input) plus the outstanding remuneration. -/
def art39_amountDue (capitalValue disclosed paidSince : Cents) : Cents :=
  capitalValue + art39_outstandingRemuneration disclosed paidSince

/-- Source: DL 94/2015 [decreto] art. 39 n.º 4 (vigor 1900-01-01). Last day of the municipality's letter: the
60th day counted inclusively from the first business day after entry into force `eiv`. -/
def art39_n4Deadline (isBiz : Nat → Bool) (eiv : Nat) : Nat := Law.Prazos.next isBiz eiv + 59

/-- Source: DL 94/2015 [decreto] art. 39 n.º 5 (vigor 1900-01-01). Last day of the company's letter: 60th day
counted from the end of the n.º 4 period (start day excluded). -/
def art39_n5Deadline (isBiz : Nat → Bool) (eiv : Nat) : Nat := art39_n4Deadline isBiz eiv + 60

/-- Alternative (inclusive) reading of n.º 5, for comparison only. -/
def art39_n5DeadlineIncl (isBiz : Nat → Bool) (eiv : Nat) : Nat := art39_n4Deadline isBiz eiv + 59

/-- Source: DL 94/2015 [decreto] art. 39 n.º 5 e) (vigor 1900-01-01). The sale date set by the company must
be no more than 75 days after the municipality receives the company's letter. -/
def art39_saleDateOk (reception saleDay : Nat) : Bool := saleDay ≤ reception + 75

/-- Source: DL 94/2015 [decreto] art. 39 n.º 6 (vigor 1900-01-01). Last day of the municipality's answer: 60th
day counted inclusively from reception of the company's letter. -/
def art39_n6Deadline (reception : Nat) : Nat := reception + 59

inductive Choice | desist | proceed
  deriving DecidableEq, Repr

inductive Outcome | lapsed | desisted | sale
  deriving DecidableEq, Repr

/-- A dated letter: day and minute of delivery. -/
structure Letter where
  day : Nat
  minute : Nat

/-- Source: DL 94/2015 [decreto] art. 39 n.ºs 4, 6 e 7 (vigor 1900-01-01). Outcome of the procedure: no
timely n.º 4 letter → lapse; then no timely n.º 6 answer → lapse (n.º 7); otherwise the municipality's
choice. `reception` is the day the municipality received the company's n.º 5 letter. -/
def art39_outcome (isBiz : Nat → Bool) (eiv : Nat) (intent : Option Letter) (reception : Nat)
    (answer : Option (Letter × Choice)) : Outcome :=
  match intent with
  | none => .lapsed
  | some l =>
    if !byFivePm l.day l.minute (art39_n4Deadline isBiz eiv) then .lapsed else
    match answer with
    | none => .lapsed
    | some (a, c) =>
      if !byFivePm a.day a.minute (art39_n6Deadline reception) then .lapsed
      else match c with
        | .desist => .desisted
        | .proceed => .sale

/-- Source: DL 94/2015 [decreto] art. 39 n.º 2 (vigor 1900-01-01). The sale takes effect retroactively at
entry into force, whatever the sale day. -/
def art39_effectDay (eiv _saleDay : Nat) : Nat := eiv

/-- The n.º 4 window is at least 60 calendar days after entry into force. -/
theorem art39_n4_after (isBiz : Nat → Bool) (eiv : Nat) : eiv + 60 ≤ art39_n4Deadline isBiz eiv := by
  have := Law.Prazos.next_gt isBiz eiv
  unfold art39_n4Deadline; omega

theorem art39_n5_readings (isBiz : Nat → Bool) (eiv : Nat) :
    art39_n5Deadline isBiz eiv = art39_n5DeadlineIncl isBiz eiv + 1 := by
  unfold art39_n5Deadline art39_n5DeadlineIncl; omega

/-- The municipality's answer deadline always falls inside the 75-day sale ceiling, but the company may
fix the sale before that deadline (n.º 5 e) has no floor). -/
theorem art39_sale_may_precede_decision (reception : Nat) :
    art39_n6Deadline reception < reception + 75 ∧
    ∃ saleDay, art39_saleDateOk reception saleDay = true ∧ saleDay < art39_n6Deadline reception := by
  refine ⟨by unfold art39_n6Deadline; omega, reception, ?_, ?_⟩
  · simp [art39_saleDateOk]
  · unfold art39_n6Deadline; omega

/-- Silence after the company's letter always lapses the option (n.º 7), whatever happened before. -/
theorem art39_silence_lapses (isBiz : Nat → Bool) (eiv r : Nat) (i : Option Letter) :
    art39_outcome isBiz eiv i r none = .lapsed := by
  cases i <;> simp [art39_outcome]

/-! ## anexo art. 6 — shares -/

/-- Source: DL 94/2015 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Initial category A shares (€ 1,00 each). -/
def art6_initialA : Nat := 163207560
/-- Source: DL 94/2015 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Initial category B shares (€ 1,00 each). -/
def art6_initialB : Nat := 4600000
/-- Source: DL 94/2015 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Share capital in cents (nominal € 1,00). -/
def art6_initialCapital : Cents := ((art6_initialA + art6_initialB : Nat) : Int) * 100

structure Holdings where
  a : Nat
  b : Nat
  c : Nat

def Holdings.total (h : Holdings) : Nat := h.a + h.b + h.c

/-- Source: DL 94/2015 [anexo] art. 6 n.º 3 a) (vigor 1900-01-01). A and C shares together are at least 51 %
of the voting capital (every share votes, art. 19 n.º 2). -/
def art6_floorOk (h : Holdings) : Bool := 51 * h.total ≤ 100 * (h.a + h.c)

/-- Source: DL 94/2015 [anexo] art. 6 n.º 3 b) e c), n.º 4 (vigor 1900-01-01); art. 8 n.ºs 1–2. A transfer
of A shares is valid only to a public entity / user municipality / intermunicipal entity, of C shares only to
AdP, its public subsidiaries or partnership municipalities; otherwise null. B shares: no category restriction. -/
def art6_transferValid (cat : Cat) (eligibleA eligibleC : Bool) : Bool :=
  match cat with
  | .A => eligibleA
  | .C => eligibleC
  | .B => true

/-- Source: DL 94/2015 [anexo] art. 6 n.º 3 d) (vigor 1900-01-01); art. 19 n.º 5. Two-thirds of the votes cast. -/
def twoThirds (votesFor votesCast : Nat) : Bool := 2 * votesCast ≤ 3 * votesFor

/-- Source: DL 94/2015 [anexo] art. 6 n.º 3 d) (vigor 1900-01-01). Converting `x` A shares into B: holder's
request, general-meeting approval by 2/3 of votes cast, and the 51 % floor must still hold. -/
def art6_convertAtoB (h : Holdings) (x : Nat) (requested : Bool) (votesFor votesCast : Nat) : Bool :=
  requested && x ≤ h.a && twoThirds votesFor votesCast && art6_floorOk ⟨h.a - x, h.b + x, h.c⟩

def initial : Holdings := ⟨art6_initialA, art6_initialB, 0⟩

theorem art6_initial_floor : art6_floorOk initial = true := by decide

theorem art6_max_conversion (x : Nat) :
    art6_floorOk ⟨initial.a - x, initial.b + x, initial.c⟩ = true ↔ x ≤ 77625704 := by
  simp only [art6_floorOk, Holdings.total, initial, art6_initialA, art6_initialB, decide_eq_true_eq]
  omega

/-! ## anexo art. 7 — capital increases -/

/-- Source: DL 94/2015 [anexo] art. 7 n.º 1 (vigor 1900-01-01). An increase issues A shares (alone or with
others) or C shares alone, and the 51 % floor must hold afterwards. -/
def art7_increaseOk (before issue : Holdings) : Bool :=
  (issue.a > 0 || (issue.c > 0 && issue.a == 0 && issue.b == 0)) &&
  art6_floorOk ⟨before.a + issue.a, before.b + issue.b, before.c + issue.c⟩

theorem art7_no_B_only (before : Holdings) (nb : Nat) : art7_increaseOk before ⟨0, nb, 0⟩ = false := by
  simp [art7_increaseOk]

/-- Source: DL 94/2015 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Preferential entitlement of a holder of
`held` shares of a category with `total` shares to `issued` new shares of that category (rounded down). -/
def art7_entitlement (issued held total : Nat) : Nat := if total = 0 then 0 else issued * held / total

/-- Source: DL 94/2015 [anexo] art. 7 n.º 7 (vigor 1900-01-01). Unsubscribed shares are split among the
several interested holders pro rata to their holdings (rounded down). -/
def art7_rateio (unsubscribed held totalInterested : Nat) : Nat :=
  if totalInterested = 0 then 0 else unsubscribed * held / totalInterested

/-- Source: DL 94/2015 [anexo] art. 7 n.º 5 (vigor 1900-01-01). Entry period for preferred holders ≥ 60 days. -/
def art7_entryPeriodOk (days : Nat) : Bool := 60 ≤ days

/-- Source: DL 94/2015 [anexo] art. 7 n.º 4 (vigor 1900-01-01). If the floor would be broken, an increase by
A (or A and C) shares is immediately due. -/
def art7_increaseDue (projected : Holdings) : Bool := !art6_floorOk projected

theorem art7_entitlement_le (issued held total : Nat) (h : held ≤ total) :
    art7_entitlement issued held total ≤ issued := by
  unfold art7_entitlement
  split
  · omega
  · exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm total]; exact Nat.mul_le_mul_left _ h)

/-! ## anexo art. 8 — transfer of shares -/

structure Transfer where
  cat : Cat
  /-- B share is nominative (bearer B shares need no consent, n.º 3). -/
  nominativeB : Bool
  eligibleA : Bool
  eligibleC : Bool
  byMunicipality : Bool
  /-- transferee is an intermunicipal entity / municipal company held exclusively by user municipalities -/
  toIntermunicipal : Bool
  byAdP : Bool
  toAdPGroup : Bool
  toMunicipality : Bool
  /-- transferee municipality joins the system of art. 3 n.º 1 b) -/
  toJoiningMunicipality : Bool

/-- Source: DL 94/2015 [anexo] art. 8 n.ºs 15 e 16 (vigor 1900-01-01). Transfers exempt from consent and
preference. -/
def art8_exempt (t : Transfer) : Bool :=
  ((t.cat == .A || t.cat == .B) && t.byMunicipality && t.toIntermunicipal) ||
  (t.byAdP && t.toAdPGroup) ||
  (t.cat == .C && (t.toJoiningMunicipality || t.toAdPGroup))

/-- Source: DL 94/2015 [anexo] art. 8 n.ºs 3 e 4 (vigor 1900-01-01). Consent of the company is needed for
transfers (and charges) of A and C shares and transfers of nominative B shares, save the exemptions. -/
def art8_consentNeeded (t : Transfer) : Bool :=
  (t.cat == .A || t.cat == .C || (t.cat == .B && t.nominativeB)) && !art8_exempt t

/-- Source: DL 94/2015 [anexo] art. 8 n.ºs 5 e 6 (vigor 1900-01-01). Who holds a pre-emption right: for A/C,
holders of the same category unless the transferee is a municipality; for nominative B, holders of A. -/
inductive Preferents | none | sameCategory | holdersOfA
  deriving DecidableEq, Repr

def art8_preference (t : Transfer) : Preferents :=
  if art8_exempt t then .none else
  match t.cat with
  | .A | .C => if t.toMunicipality then .none else .sameCategory
  | .B => if t.nominativeB then .holdersOfA else .none

/-- Source: DL 94/2015 [anexo] art. 8 n.º 8 (vigor 1900-01-01). The company decides within 60 days of
receipt of the request letter. -/
def art8_consentDeadline (receipt : Nat) : Nat := receipt + 60

/-- Source: DL 94/2015 [anexo] art. 8 n.º 13 (vigor 1900-01-01). Preferents declare within 30 days of
receipt of the company's communication. -/
def art8_preferenceDeadline (receipt : Nat) : Nat := receipt + 30

inductive Reply | consent | refuseLawful | refuseUnlawful
  deriving DecidableEq, Repr

/-- Source: DL 94/2015 [anexo] art. 8 n.ºs 2, 9, 10, 11 e 13 (vigor 1900-01-01). Status of a proposed
transfer: null if it breaches n.º 1; otherwise, if consent is needed, a timely lawful refusal (with a stated
relevant interest) obliges the company to procure another acquirer; consent or silence beyond the 60 days
frees the transfer, subject to the preference round. -/
inductive Status | null | free | companyMustProcureBuyer | refusedUnlawfully
  deriving DecidableEq, Repr

def art8_status (t : Transfer) (receipt : Nat) (reply : Option (Nat × Reply)) (motiveStated : Bool) :
    Status :=
  if !art6_transferValid t.cat t.eligibleA t.eligibleC then .null
  else if !art8_consentNeeded t then .free
  else match reply with
    | none => .free
    | some (d, r) =>
      if d > art8_consentDeadline receipt then .free
      else match r with
        | .consent => .free
        | .refuseLawful => if motiveStated then .companyMustProcureBuyer else .refusedUnlawfully
        | .refuseUnlawful => .refusedUnlawfully

/-- Source: DL 94/2015 [anexo] art. 8 n.ºs 11 e 12 (vigor 1900-01-01). Price the company's substitute
acquirer pays: the agreed price, or the real value (CSC 105 n.º 2, an input) if gratuitous or simulated. -/
def art8_acquisitionPrice (agreed realValue : Cents) (gratuitous simulationProved : Bool) : Cents :=
  if gratuitous || simulationProved then realValue else agreed

/-- Source: DL 94/2015 [anexo] art. 8 n.º 14 (vigor 1900-01-01). Several preferents (incl. the intended
acquirer if a shareholder) share the shares pro rata to their holdings (rounded down). -/
def art8_split (shares held totalHeld : Nat) : Nat := if totalHeld = 0 then 0 else shares * held / totalHeld

/-- Silence never blocks a valid transfer, but a null transfer stays null whatever the company does. -/
theorem art8_null_dominates (t : Transfer) (r : Nat) (rep : Option (Nat × Reply)) (m : Bool)
    (h : art6_transferValid t.cat t.eligibleA t.eligibleC = false) : art8_status t r rep m = .null := by
  simp [art8_status, h]

theorem art8_silence_frees (t : Transfer) (r : Nat) (m : Bool)
    (h : art6_transferValid t.cat t.eligibleA t.eligibleC = true) : art8_status t r none m = .free := by
  simp [art8_status, h]

/-! ## anexo art. 11 — shareholder agreements -/

/-- Source: DL 94/2015 [anexo] art. 11 (vigor 1900-01-01). Shareholder agreements are communicated in full
to the board within 30 days of signature. -/
def art11_timely (signed communicated : Nat) : Bool := communicated ≤ signed + 30

/-! ## anexo art. 13 — election of directors -/

/-- Source: DL 94/2015 [anexo] art. 13 n.ºs 1 e 2 (vigor 1900-01-01). Directors designated by the minority
that voted against the winning proposal: one if it holds ≥ 10 % of the capital, one more if the board has
≥ 5 members and it holds ≥ 49 %. -/
def art13_minorityDirectors (minorityShares capital boardSize : Nat) : Nat :=
  (if 10 * capital ≤ 100 * minorityShares then 1 else 0) +
  (if 5 ≤ boardSize && 49 * capital ≤ 100 * minorityShares then 1 else 0)

/-- Source: DL 94/2015 [anexo] art. 13 n.º 3 (vigor 1900-01-01). At least one director elected with the
favourable vote of the majority of the category C holders (strict reading: needs C holders). -/
def art13_cDirectorOk (cHolders cHoldersInFavour : Nat) : Bool := cHolders < 2 * cHoldersInFavour

theorem art13_le_two (m c n : Nat) : art13_minorityDirectors m c n ≤ 2 := by
  unfold art13_minorityDirectors; split <;> split <;> omega

theorem art13_mono (m m' c n : Nat) (h : m ≤ m') :
    art13_minorityDirectors m c n ≤ art13_minorityDirectors m' c n := by
  unfold art13_minorityDirectors
  have h1 : 100 * m ≤ 100 * m' := Nat.mul_le_mul_left _ h
  split <;> split <;> split <;> split <;> simp_all <;> try omega

theorem art13_c_rule_needs_c_holders (f : Nat) : art13_cDirectorOk 0 f = true → 0 < f := by
  simp [art13_cDirectorOk]

/-- With the initial structure (no C shares), no group of C holders exists to elect the n.º 3 director. -/
theorem art6_no_initial_c : initial.c = 0 := rfl

/-! ## anexo art. 14 — participation -/

/-- Source: DL 94/2015 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Reading 1: registered shares qualify
outright; unregistered bearer shares must be deposited at least 10 days before the first-call day. -/
def art14_mayAttend (hasVote registered : Bool) (depositDay : Option Nat) (firstCall : Nat) : Bool :=
  hasVote && (registered || (match depositDay with | some d => d + 10 ≤ firstCall | none => false))

/-- Source: DL 94/2015 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Reading 2: the 10-day cut-off also applies
to the registration date. -/
def art14_mayAttendR2 (hasVote : Bool) (registeredDay depositDay : Option Nat) (firstCall : Nat) : Bool :=
  hasVote && ((match registeredDay with | some d => d + 10 ≤ firstCall | none => false) ||
              (match depositDay with | some d => d + 10 ≤ firstCall | none => false))

theorem art14_readings_differ :
    art14_mayAttend true true none 100 = true ∧ art14_mayAttendR2 true (some 95) none 100 = false := by
  decide

/-! ## anexo art. 16 — meetings -/

/-- Source: DL 94/2015 [anexo] art. 16 n.ºs 3 e 4 (vigor 1900-01-01). A meeting must be convened when the
board, the fiscal council or holders of ≥ 5 % of the capital request it in writing, with precise agenda and
justification. -/
def art16_mustConvene (byBoard byFiscal : Bool) (requesterShares capital : Nat)
    (inWriting agendaAndReasons : Bool) : Bool :=
  (byBoard || byFiscal || 5 * capital ≤ 100 * requesterShares) && inWriting && agendaAndReasons

/-! ## anexo art. 17 — convening -/

/-- Source: DL 94/2015 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Registered letter may replace publication
only while every share is nominative. -/
def art17_letterAllowed (allNominative : Bool) : Bool := allNominative

/-- Source: DL 94/2015 [anexo] art. 17 n.º 2 (vigor 1900-01-01). First-call quorum: more than half of the
capital present or represented. -/
def art17_firstCallQuorum (present capital : Nat) : Bool := capital < 2 * present

/-- Source: DL 94/2015 [anexo] art. 17 n.º 3 (vigor 1900-01-01). The alternative date must be more than 15
days after the first date. -/
def art17_altDateOk (first alt : Nat) : Bool := first + 15 < alt

/-! ## anexo art. 19 — resolutions -/

/-- Source: DL 94/2015 [anexo] art. 19 n.ºs 1 e 2 (vigor 1900-01-01). Default rule: majority of votes cast,
one vote per share, whatever the capital represented. -/
def art19_ordinary (votesFor votesCast : Nat) : Bool := votesCast < 2 * votesFor

/-- Source: DL 94/2015 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Statutes amendments: approved by holders of
more than half of the capital, at either call. -/
def art19_amendment (votesFor capital : Nat) : Bool := capital < 2 * votesFor

/-- Source: DL 94/2015 [anexo] art. 19 n.ºs 4 e 5 (vigor 1900-01-01). Merger, demerger, transformation and
A↔B conversion: two-thirds of the votes cast, at either call. -/
def art19_qualified (votesFor votesCast : Nat) : Bool := twoThirds votesFor votesCast

theorem art19_amendment_implies_ordinary (f cast cap : Nat) (h1 : cast ≤ cap)
    (h : art19_amendment f cap = true) : art19_ordinary f cast = true := by
  simp [art19_amendment, art19_ordinary] at *; omega

theorem art19_qualified_implies_ordinary (f cast : Nat) (h0 : 0 < f)
    (h : art19_qualified f cast = true) : art19_ordinary f cast = true := by
  simp [art19_qualified, art19_ordinary, twoThirds] at *; omega

theorem art19_merger_easier_than_amendment :
    art19_qualified 1 1 = true ∧ art19_amendment 1 (art6_initialA + art6_initialB) = false := by
  decide

/-! ## anexo art. 24 — board meetings -/

/-- Source: DL 94/2015 [anexo] art. 24 n.ºs 1 e 3 (vigor 1900-01-01). A board meeting is validly called by
the chair or two directors, in writing ≥ 5 days ahead, unless all are present/represented or the meeting
is a known fixed-periodicity one. -/
def art24_validCall (byChair : Bool) (convokingDirectors noticeDays : Nat)
    (allPresent fixedPeriodic : Bool) : Bool :=
  (allPresent || fixedPeriodic) || ((byChair || 2 ≤ convokingDirectors) && 5 ≤ noticeDays)

/-- Source: DL 94/2015 [anexo] art. 24 n.º 2 (vigor 1900-01-01). At least one meeting in every quarter. -/
def art24_quarterlyOk (meetings : Fin 4 → Nat) : Prop := ∀ q, 1 ≤ meetings q

/-! ## anexo art. 25 — board resolutions and absences -/

/-- Source: DL 94/2015 [anexo] art. 25 n.º 1 (vigor 1900-01-01). Quorum: majority of members present or
represented; resolution: majority of votes cast. -/
def art25_passes (members present votesFor votesCast : Nat) : Bool :=
  members < 2 * present && votesCast < 2 * votesFor

/-- Source: DL 94/2015 [anexo] art. 25 n.ºs 6 e 7 (vigor 1900-01-01). Unjustified (or unaccepted)
absences from more than half of the ordinary meetings held in a calendar year cause definitive absence. -/
def art25_definitiveAbsence (unjustifiedAbsences ordinaryMeetings : Nat) : Bool :=
  ordinaryMeetings < 2 * unjustifiedAbsences

/-- Combined with art. 24 n.º 2 (≥ 4 ordinary meetings a year), three unjustified absences out of four
already trigger definitive absence, two do not. -/
theorem art25_four_meetings : art25_definitiveAbsence 3 4 = true ∧ art25_definitiveAbsence 2 4 = false := by
  decide

/-! ## anexo art. 29 — mandates -/

/-- Source: DL 94/2015 [anexo] art. 29 n.º 1 (vigor 1900-01-01). Members are elected every three years;
re-election allowed (legal limits are external). -/
def art29_nextElectionYear (electedYear : Nat) : Nat := electedYear + 3

/-- Source: DL 94/2015 [anexo] art. 29 n.º 2 (vigor 1900-01-01). A member stays in office until the newly
elected members take office, save renunciation or impediment. -/
def art29_inOffice (successorsStarted renounced impeded : Bool) : Bool :=
  !successorsStarted && !renounced && !impeded

end Law.Acts.DL_94_2015.P014
