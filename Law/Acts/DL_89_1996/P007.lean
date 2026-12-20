import Law.Common

/-!
# DL 89/1996 (sistema multimunicipal do Sul do Douro, SULDOURO), batch 007: concession term,
# caução, share transfers, organs, general meeting, board, conselho consultivo

## Articles formalized
* `[decreto]` art. 3 n.º 1 (concession until 31 December 2034; n.ºs 2–3 revoked),
* `[decreto]` art. 9 (caução of 5 % of the previous year's turnover, within 90 days after the company
  ceases to be majority publicly held),
* `[anexo]` art. 9 n.ºs 3–12 (consent to share transfers: 60 days, tacit consent, lawful refusal with
  stated motive, compulsory acquisition at the deal price or real value, preference round of 30 days,
  pro-rata allocation; n.ºs 1–2 revoked),
* `[anexo]` art. 12 (three-year mandates, the election year counting as complete),
* `[anexo]` art. 13 (minority of ≥ 10 % of the capital that voted against appoints one director),
* `[anexo]` art. 14 (registration ≥ 10 days before the first-call date; proxy by letter to anyone),
* `[anexo]` art. 16 (ordinary meeting in the first quarter; extraordinary on request of the board,
  the fiscal único or ≥ 5 % of the capital),
* `[anexo]` art. 17 (registered letter while all shares are nominative; first-call quorum > 2/3 of the
  capital; alternative date more than 15 days later),
* `[anexo]` art. 18 n.º 3 (resolutions need votes of shares representing > 50 % of the capital, unless a
  higher qualified majority applies; n.ºs 1–2 are competences),
* `[anexo]` art. 23 (board convened by the president or two directors; at least monthly; 5 days'
  written notice unless all present/represented or fixed periodicity),
* `[anexo]` art. 24 (board quorum: majority of members present or represented; majority of votes cast;
  proxy letter for one meeting only; postal vote),
* `[anexo]` art. 25-A n.ºs 2–4 (conselho consultivo: opinions by majority of members present;
  composition; quarterly meetings; extraordinary on call of the PCA or ≥ 1/3 of the users).
* Out-of-batch fact read in this session: `[decreto]` art. 1 (the system's original users are
  municipalities); it is not encoded, only used to read "utilizadores" in art. 25-A n.º 4 as a count.

## Modelling choices and readings
* Capital and votes are counted in share units (`Nat`); day deadlines in day numbers, except where
  calendar dates are natural (arts. 3, 14, 17), which use `Law.Date`.
* Decreto art. 9 n.º 2: the caução is kept exact with `Law.scaled` (5 % = 5000 milli-percent). The base
  year is the year before the date the caução is given (`caucaoBaseYear`).
* Anexo art. 9: "relevant interest" for refusal is a `Bool` input; the legal effect of an unlawful
  refusal is not stated in the article and is returned as its own outcome. The real value (CSC art. 105
  n.º 2, not read here) is a parameter. Allocation of n.º 12 is floor-proportional; the article does not
  say how indivisible remainders are handled.
* Anexo art. 12: elected in year `y`, the three years are `y`, `y+1`, `y+2`.
* Anexo art. 16 n.º 1: financial year = calendar year (the statute does not say otherwise here).
* Anexo art. 17 n.º 3: "mediar mais de 15 dias" read as `d2 − d1 > 15` days.
* Anexo art. 24: quorum counts members present or represented (as written); postal votes are counted
  as votes cast but not toward the quorum, which the article does not settle.

## FINDINGS
* `preference_open_forever_without_communication`, `tacit_consent_still_blocked`: depends on the
  reading. When the company stays silent, anexo art. 9 n.º 7 says that «é livre a transmissão das
  ações», «sempre sem prejuízo do direito de preferência dos outros acionistas». N.º 11 has the
  company inform those shareholders, «tendo estes um prazo de 30 dias a contar da sua receção», and
  sets no deadline for the company to do so.
  - only the communication of n.º 11 starts the 30 days: a company that never makes it keeps the
    preference period from starting, and the seller can never complete a transfer free of that
    right;
  - the written information that the seller must give to each shareholder under n.º 4 also starts a
    period, or the general law supplies one: the inaction of the company blocks nothing. No defect.

## Notes (not findings)
* `caucao_base_year_choice`: if the company ceases to be majority public late in a year, the 90-day
  window of decreto art. 9 n.º 3 crosses 1 January, so the date chosen to give the caução selects which
  year's turnover is the base. A drafting point, not a contradiction.
* `second_call_needs_half_present`: art. 17 n.º 3 provides a second date for lack of quorum, but art. 18
  n.º 3 still needs votes of > 50 % of the whole capital, so a second-call meeting attended by ≤ 50 % of
  the capital can pass nothing. `first_call_min_quorum_needs_three_quarters`: at the minimum first-call
  quorum, a resolution needs about three quarters of the capital present.
* `board_single_vote_carries`, `one_person_quorum`: art. 24 counts only votes cast and allows unlimited
  proxies, so one director holding proxies can form the quorum and one favourable vote with abstentions
  can carry a resolution.
* `board_majority_in_council`: the board sits in the conselho consultivo that follows its own activity
  (art. 25-A n.ºs 1, 3); if the board outnumbers the mayors plus the fiscal único it controls the
  (non-binding) opinions. Noted only.
* Anexo art. 9 n.ºs 4 and 11 both require the shareholders to be informed (by the seller and by the
  company); redundant, not conflicting.
* Art. 13 (vigor 1900-01-01) and art. 17 keep the old spelling "accionistas"; DB artefact.

## Left out
Anexo art. 18 n.ºs 1–2 and art. 25-A n.ºs 1, 5 (competences, logistic support); the content of the
CSC art. 105 n.º 2 valuation.
-/

namespace Law.Acts.DL_89_1996.P007

open Law

/-! ## Decreto art. 3 — concession term -/

/-- Source: DL 89/1996 [decreto] art. 3 n.º 1 (vigor 2014-07-03). End of the exclusive concession to
SULDOURO: 31 December 2034. -/
def concessionEnd : Date := ⟨2034, 12, 31⟩

/-- Source: DL 89/1996 [decreto] art. 3 n.º 1 (vigor 2014-07-03). The exclusive concession is in force
on day `d` ("até" read as inclusive). The start date is outside this article. -/
def concessionInForce (start d : Date) : Bool := decide (start ≤ d) && decide (d ≤ concessionEnd)

/-! ## Decreto art. 9 — caução -/

/-- Source: DL 89/1996 [decreto] art. 9 n.º 2 (vigor 2014-07-03). Caução = 5 % of the turnover of the
year before it is given, exact in 10⁻⁵ cent (`scaled`, 5000 milli-percent). -/
def caucaoScaled (turnoverPrevYear : Cents) : Int := scaled turnoverPrevYear 5000

/-- Source: DL 89/1996 [decreto] art. 9 n.º 2 (vigor 2014-07-03). The base year is the year before the
date the caução is given. -/
def caucaoBaseYear (givenOn : Date) : Nat := givenOn.y - 1

/-- Source: DL 89/1996 [decreto] art. 9 n.º 3 (vigor 2014-07-03). The caução must be given at most 90
days after SULDOURO ceases to be majority held by public entities (`ceased`); before that, none is due. -/
def caucaoOnTime (ceased : Option Date) (givenOn : Date) : Bool :=
  match ceased with
  | none => true
  | some c => decide (givenOn.toDays ≤ c.toDays + 90)

/-- The caução equals one twentieth of the base turnover. -/
theorem caucao_one_twentieth (t : Cents) : caucaoScaled t * 20 = t * 100000 := by
  unfold caucaoScaled scaled; omega

/-- Note: ceasing on 1 December 2025, a caução given on 15 December uses 2024's turnover; one given
on 15 January 2026 (still on time) uses 2025's. -/
theorem caucao_base_year_choice :
    caucaoOnTime (some ⟨2025, 12, 1⟩) ⟨2025, 12, 15⟩ = true ∧
    caucaoOnTime (some ⟨2025, 12, 1⟩) ⟨2026, 1, 15⟩ = true ∧
    caucaoBaseYear ⟨2025, 12, 15⟩ = 2024 ∧ caucaoBaseYear ⟨2026, 1, 15⟩ = 2025 := by decide

/-! ## Anexo art. 9 — transfer of shares -/

/-- The company's reaction to a consent request, with the day it was taken. -/
inductive Reply
  | accept
  /-- refusal: `relevantInterest` = grounded on a relevant interest of the company;
  `motiveStated` = motive indicated in the deliberation -/
  | refuse (relevantInterest motiveStated : Bool)

/-- Possible outcomes of the consent procedure. -/
inductive ConsentOutcome
  /-- free transfer, subject to the shareholders' preference right (n.ºs 7, 11) -/
  | freeSubjectToPreference
  /-- lawful refusal: the company must have the shares acquired by another person (n.º 9) -/
  | companyMustAcquire
  /-- refusal without relevant interest or stated motive: effect not stated in the article -/
  | unlawfulRefusal
  deriving DecidableEq, Repr

/-- Source: DL 89/1996 [anexo] art. 9 n.º 6 (vigor 2014-07-03). The company must reply within 60 days
of receipt of the registered letter (day number). -/
def replyDeadline (receipt : Nat) : Nat := receipt + 60

/-- Source: DL 89/1996 [anexo] art. 9 n.ºs 3, 6, 7, 8, 9 (vigor 2014-07-03). Outcome of a consent
request received on day `receipt`, given the company's reply (if any) and its day. A reply after 60 days
counts as no reply (tacit consent). Refusal is lawful only on a relevant interest with stated motive. -/
def consentOutcome (receipt : Nat) : Option (Nat × Reply) → ConsentOutcome
  | some (t, r) =>
    if t ≤ replyDeadline receipt then
      match r with
      | .accept => .freeSubjectToPreference
      | .refuse ri ms => if ri && ms then .companyMustAcquire else .unlawfulRefusal
    else .freeSubjectToPreference
  | none => .freeSubjectToPreference

/-- Source: DL 89/1996 [anexo] art. 9 n.ºs 9, 10 (vigor 2014-07-03). Price of the compulsory acquisition
after a lawful refusal: the deal price, or the real value (CSC art. 105 n.º 2, a parameter) when the
transfer is gratuitous or the company proves a simulated price. -/
def acquisitionPrice (dealPrice realValue : Cents) (gratuitous simulated : Bool) : Cents :=
  if gratuitous || simulated then realValue else dealPrice

/-- Source: DL 89/1996 [anexo] art. 9 n.º 11 (vigor 2014-07-03). After acceptance or silence, the
preference period runs 30 days from each holder's receipt of the company's communication (`none` =
not yet communicated; no deadline is set for it). Still open on day `t`? -/
def preferenceOpen (commReceipt : Option Nat) (t : Nat) : Bool :=
  match commReceipt with
  | none => true
  | some c => decide (t ≤ c + 30)

/-- Finding that depends on the reading: if only the communication of art. 9 n.º 11 starts the 30
days, without it the preference period never closes. No defect if the seller's information (n.º 4)
starts a period too. -/
theorem preference_open_forever_without_communication (t : Nat) : preferenceOpen none t = true := rfl

/-- Under that same reading: a request met with silence yields a "free" transfer, yet on every later
day the preference period may still be open. -/
theorem tacit_consent_still_blocked (receipt t : Nat) :
    consentOutcome receipt none = .freeSubjectToPreference ∧ preferenceOpen none t = true := ⟨rfl, rfl⟩

/-- Once communicated, the whole procedure ends at most 90 days after receipt of the request plus the
delay of the company's communication. -/
theorem preference_closed_after (receipt delay c t : Nat) (h : receipt + 60 + delay + 30 < t)
    (hc : c ≤ receipt + 60 + delay) : preferenceOpen (some c) t = false := by
  simp [preferenceOpen]; omega

/-- A reply with a refusal after the 60 days is ineffective: the transfer is free. -/
theorem late_refusal_ineffective (receipt t : Nat) (ri ms : Bool) (h : receipt + 60 < t) :
    consentOutcome receipt (some (t, .refuse ri ms)) = .freeSubjectToPreference := by
  simp [consentOutcome, replyDeadline]; omega

/-- Floor-proportional share of `A` alienated shares for a holding `h` out of total `T`. -/
def proRata (A T h : Nat) : Nat := A * h / T

/-- Source: DL 89/1996 [anexo] art. 9 n.º 12 (vigor 2014-07-03). Allocation among the shareholders who
prefer (holdings `pref`), plus the original buyer if already a shareholder (`buyerHolding`), in
proportion to their holdings. If nobody prefers, the buyer takes all. Returns (buyer's share, list for
the preferring holders). -/
def allocate (A : Nat) (pref : List Nat) (buyerHolding : Option Nat) : Nat × List Nat :=
  if pref.isEmpty then (A, [])
  else
    let b := buyerHolding.getD 0
    let T := pref.sum + b
    (proRata A T b, pref.map (proRata A T))

theorem proRata_sum_mul_le (A T : Nat) :
    ∀ l : List Nat, (l.map (proRata A T)).sum * T ≤ A * l.sum
  | [] => by simp
  | h :: t => by
    have ih := proRata_sum_mul_le A T t
    have : proRata A T h * T ≤ A * h := Nat.div_mul_le_self _ _
    simp only [List.map_cons, List.sum_cons, Nat.add_mul, Nat.mul_add]; omega

/-- The allocation never distributes more shares than were alienated. -/
theorem allocate_le (A : Nat) (pref : List Nat) (b : Option Nat) :
    (allocate A pref b).1 + ((allocate A pref b).2).sum ≤ A := by
  unfold allocate
  split
  · simp
  · rename_i hne
    simp only
    generalize hb : b.getD 0 = bb
    by_cases hT : pref.sum + bb = 0
    · have h1 := proRata_sum_mul_le A (pref.sum + bb) (bb :: pref)
      simp only [hT]
      have : ∀ l : List Nat, (l.map (proRata A 0)).sum = 0 := by
        intro l; induction l with
        | nil => rfl
        | cons x t ih => simp [proRata, ih]
      simp [this, proRata]
    · have h1 := proRata_sum_mul_le A (pref.sum + bb) (bb :: pref)
      simp only [List.map_cons, List.sum_cons] at h1
      have h2 : (proRata A (pref.sum + bb) bb + (pref.map (proRata A (pref.sum + bb))).sum)
          * (pref.sum + bb) ≤ A * (pref.sum + bb) := by
        have : bb + pref.sum = pref.sum + bb := Nat.add_comm _ _
        rw [this] at h1; exact h1
      exact Nat.le_of_mul_le_mul_right h2 (Nat.pos_of_ne_zero hT)

/-- A buyer who is not yet a shareholder gets nothing as soon as one shareholder prefers. -/
theorem outsider_buyer_excluded (A x : Nat) (rest : List Nat) :
    (allocate A (x :: rest) none).1 = 0 := by
  simp [allocate, proRata]

/-! ## Anexo arts. 12, 13 — mandates and minority director -/

/-- Source: DL 89/1996 [anexo] art. 12 n.º 2 (vigor 2014-07-03). Last calendar year of a three-year
mandate begun in year `y`, the election year counting as complete. -/
def mandateLastYear (electionYear : Nat) : Nat := electionYear + 2

/-- A member elected on 31 December serves a mandate of only two years (730 days). -/
theorem december_election_short :
    (Date.toDays ⟨mandateLastYear 2025, 12, 31⟩) - Date.toDays ⟨2025, 12, 31⟩ = 730 := by decide

/-- Source: DL 89/1996 [anexo] art. 13 (vigor 1900-01-01). A minority that voted against the winning
proposal in the election of directors may appoint one director if it holds ≥ 10 % of the capital. -/
def minorityAppoints (capital againstWinner : Nat) : Bool := decide (10 * againstWinner ≥ capital)

/-! ## Anexo arts. 14, 16, 17, 18 — general meeting -/

/-- Source: DL 89/1996 [anexo] art. 14 n.º 1 (vigor 2014-07-03). A shareholder with voting rights may
attend if the shares are registered in their name at least 10 days before the first-call date. -/
def mayAttend (hasVote : Bool) (registeredOn firstCall : Date) : Bool :=
  hasVote && decide (registeredOn.toDays + 10 ≤ firstCall.toDays)

/-- Source: DL 89/1996 [anexo] art. 14 n.º 2 (vigor 2014-07-03). Representation by any person; a letter
to the president of the mesa is a sufficient instrument. -/
def proxyValid (letterToPresident : Bool) : Bool := letterToPresident

/-- Source: DL 89/1996 [anexo] art. 16 n.º 1 (vigor 2014-07-03). Ordinary meeting in the first quarter
after the close of the financial year (calendar financial year assumed). -/
def ordinaryMeetingOk (financialYear : Nat) (d : Date) : Bool :=
  d.y == financialYear + 1 && decide (1 ≤ d.m ∧ d.m ≤ 3)

inductive AGRequester
  | board | fiscalUnico | shareholders (shares : Nat)

/-- Source: DL 89/1996 [anexo] art. 16 n.º 2 (vigor 2014-07-03). Extraordinary meeting on request of
the board, the fiscal único or shareholders with ≥ 5 % of the capital. -/
def extraordinaryRequestOk (capital : Nat) : AGRequester → Bool
  | .board => true
  | .fiscalUnico => true
  | .shareholders s => decide (20 * s ≥ capital)

/-- Source: DL 89/1996 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Convocation by registered letter instead
of publication is allowed while all shares are nominative. -/
def registeredLetterAllowed (allNominative : Bool) : Bool := allNominative

/-- Source: DL 89/1996 [anexo] art. 17 n.º 2 (vigor 1900-01-01). First-call quorum: shareholders present
or represented holding more than two thirds of the capital. -/
def firstCallQuorum (capital present : Nat) : Bool := decide (3 * present > 2 * capital)

/-- Source: DL 89/1996 [anexo] art. 17 n.º 3 (vigor 1900-01-01). The alternative date fixed in the notice
must be more than 15 days after the first date. -/
def alternativeDateOk (first second : Date) : Bool := decide (first.toDays + 15 < second.toDays)

/-- Source: DL 89/1996 [anexo] art. 18 n.º 3 (vigor 2014-07-03). A resolution passes with votes of
shares representing more than 50 % of the capital, and any higher qualified majority required by law or
the statutes (`qualifiedOk`, `true` if none applies). -/
def agApproved (capital yes : Nat) (qualifiedOk : Bool) : Bool := decide (2 * yes > capital) && qualifiedOk

/-- At a second call attended by at most half of the capital, nothing can pass. -/
theorem second_call_needs_half_present (capital present yes : Nat) (q : Bool)
    (hp : 2 * present ≤ capital) (hy : yes ≤ present) : agApproved capital yes q = false := by
  simp [agApproved]; omega

/-- With the minimum first-call quorum (2/3 of the capital plus a little), a resolution needs the votes
of about three quarters of those present: on capital 300 with 201 present, 151 votes are needed. -/
theorem first_call_min_quorum_needs_three_quarters :
    firstCallQuorum 300 201 = true ∧ agApproved 300 150 true = false ∧ agApproved 300 151 true = true := by
  decide

/-- The minority right of art. 13 coexists with the art. 18 majority: e.g. 60 % elect, 40 % against. -/
theorem minority_with_majority :
    agApproved 100 60 true = true ∧ minorityAppoints 100 40 = true := by decide

/-! ## Anexo arts. 23, 24 — board of directors -/

inductive Convener
  | president | directors (n : Nat)

/-- Source: DL 89/1996 [anexo] art. 23 n.ºs 1, 3 (vigor 1900-01-01). A board meeting is validly called by
the president or two directors, with written notice of at least five days, unless all directors are
present or represented or the meeting has a fixed periodicity approved in earlier minutes. -/
def boardMeetingValid (c : Convener) (noticeDay meetingDay : Nat) (writtenNotice allPresent fixedPeriod : Bool) :
    Bool :=
  (match c with | .president => true | .directors n => decide (n ≥ 2)) &&
    (allPresent || fixedPeriod || (writtenNotice && decide (noticeDay + 5 ≤ meetingDay)))

/-- Source: DL 89/1996 [anexo] art. 23 n.º 2 (vigor 1900-01-01). The board meets at least once in each
month: given the (year, month) of meetings held, is month `(y, m)` covered? -/
def monthCovered (meetings : List (Nat × Nat)) (y m : Nat) : Bool := meetings.contains (y, m)

/-- Source: DL 89/1996 [anexo] art. 24 n.ºs 1, 3 (vigor 1900-01-01). Quorum: a majority of the members
present or represented (each proxy by letter to the president, for one meeting, in favour of another
director; number of proxies per director not limited). -/
def boardQuorum (members present represented : Nat) : Bool := decide (2 * (present + represented) > members)

/-- Source: DL 89/1996 [anexo] art. 24 n.ºs 2, 4 (vigor 1900-01-01). Resolutions by majority of the votes
cast (postal votes included; abstentions not cast). -/
def boardApproved (fav against : Nat) : Bool := decide (fav > against)

/-- Source: DL 89/1996 [anexo] art. 24 n.º 3 (vigor 1900-01-01). A proxy letter is valid only for the
meeting it was issued for. -/
def proxyLetterValidFor (issuedFor meeting : Nat) : Bool := issuedFor == meeting

/-- One director holding three proxies forms the quorum of a seven-member board. -/
theorem one_person_quorum : boardQuorum 7 1 3 = true := by decide

/-- With a minimal quorum, one favourable vote and three abstentions carry a resolution. -/
theorem board_single_vote_carries : boardQuorum 7 4 0 = true ∧ boardApproved 1 0 = true := by decide

/-! ## Anexo art. 25-A — conselho consultivo -/

/-- Source: DL 89/1996 [anexo] art. 25-A n.º 3 (vigor 2014-07-03). Members ex officio: the mayors of the
municipalities served, the board members and the fiscal único. -/
def councilSize (municipalities boardSize : Nat) : Nat := municipalities + boardSize + 1

/-- Source: DL 89/1996 [anexo] art. 25-A n.º 2 (vigor 2014-07-03). Non-binding opinions approved by a
majority of the members present. -/
def opinionApproved (present fav : Nat) : Bool := decide (2 * fav > present)

inductive CouncilConvener
  | pca | users (n : Nat)

/-- Source: DL 89/1996 [anexo] art. 25-A n.º 4 (vigor 2014-07-03). Ordinary meetings quarterly, convened
by the PCA; extraordinary ones convened by the PCA or by at least 1/3 of the system's users. -/
def extraordinaryCouncilOk (totalUsers : Nat) : CouncilConvener → Bool
  | .pca => true
  | .users n => decide (3 * n ≥ totalUsers)

/-- Source: DL 89/1996 [anexo] art. 25-A n.º 4 (vigor 2014-07-03). Ordinary meetings are quarterly: the
quarter (1–4) of a given month. -/
def quarterOf (m : Nat) : Nat := (m + 2) / 3

/-- If the board outnumbers the mayors plus the fiscal único, the board alone carries any opinion when
all members attend. -/
theorem board_majority_in_council (mun board fav : Nat) (h : board > mun + 1) (hf : fav = board) :
    opinionApproved (councilSize mun board) fav = true := by
  simp [opinionApproved, councilSize]; omega

end Law.Acts.DL_89_1996.P007
