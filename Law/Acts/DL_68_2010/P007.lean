import Law.Common

/-!
# DL 68/2010 (VALORSUL concession, Lisboa e Oeste), decree arts. 9, 10-B and annex (statutes) arts. 8, 11, 12, 13,
# 15, 16, 17, 22, 23, 24-A

## Articles formalized
* Decree art. 9 n.º 1: exclusive concession to VALORSUL until 31 December 2034 (n.ºs 2–4 revoked).
* Decree art. 10-B: caução of 5 % of the turnover of the year before the date it is provided, due within 90 days
  after VALORSUL stops being majority-held by public entities.
* Annex art. 8 (share transfers): consent (n.ºs 3, 6–7), tacit freedom after 60 days of silence (n.º 8), lawful
  refusal (n.º 9), compulsory acquisition and its price (n.ºs 10–11), preference within 30 days (n.ºs 4, 12),
  pro-rata allocation (n.º 13), and the EGF exemption up to 233 338 shares to four municipalities (n.º 14).
* Annex art. 11: three-year terms with the election year counted as complete; renewable.
* Annex art. 12: minority (voted against the winning slate) of ≥ 10 % → one director, ≥ 43 % → two.
* Annex art. 13: shares registered at the latest 10 days before the first-call date; proxy by letter.
* Annex art. 15 n.ºs 2–3: extraordinary meeting on request of the board, the conselho fiscal or ≥ 5 % of capital.
* Annex art. 16: registered-letter convocation while all shares are nominative; first-call quorum of more than half
  the capital; alternative date more than 15 days after the first.
* Annex art. 17 n.º 2 d): multi-year plans must cover at least five years.
* Annex art. 22: minimum meeting frequency (quarterly with executive committee, monthly without) and five days'
  written notice unless all directors are present/represented or the meeting is a fixed periodic one.
* Annex art. 23: quorum of a majority of the members; proxy only to another director, valid for one meeting.
* Annex art. 24-A n.ºs 2, 4: opinions by majority of members present; quarterly meetings, extraordinary on call of
  the board chair or of at least 1/3 of the system's users.

## Modelling choices and readings
* Capital shares are natural numbers of shares (or any common unit); percentages are compared by cross-multiplying,
  so "pelo menos 10 %" is `100 * m ≥ 10 * total`.
* Periods counted in calendar days with `Date.toDays`; "no prazo de N dias contados da recepção" = decision on a day
  `d` with `toDays d ≤ toDays receipt + N`. Art. 13 n.º 1 "até 10 dias antes": registration date
  `r` with `toDays r + 10 ≤ toDays meeting`.
* Art. 22 n.º 2 "uma vez por trimestre ou por mês, consoante haja ou não comissão executiva" is read respectively:
  quarterly if there is an executive committee, monthly if not.
* Art. 11 n.º 2: a term of three years beginning in the election year (counted whole) ends on 31 December of
  election year + 2.
* Judgment facts ("interesse relevante", whether a price was simulated, whether the refusal stated its motive) are
  `Bool` inputs; the "valor real" of CSC art. 105 n.º 2 (not read) is a parameter.

## Notes (not findings)
* `caucao_base_depends_on_timing`: the caução base is the turnover of the year before the date of *provision*, and
  VALORSUL picks that date within the 90-day window; when the window spans 1 January, the company can choose the
  base year (and so the lower turnover). The text allows it; no rule fixes the date.
* Art. 8 does not say what follows an *unlawful* refusal (no relevant interest, or no motive stated): the model only
  records that the n.º 10 purchase duty arises from a lawful refusal (`purchase_duty_needs_lawful_refusal`).
* Art. 8 n.º 13 pro-rata allocation is exact only up to integer division; the remainder of indivisible shares is not
  regulated (`allocation_le_total`).
* Art. 8 n.ºs 4 and 12 both impose an information duty about the preference (on the seller and on VALORSUL): a
  duplication, harmless.
* `minority_two_seats_needs_43`: the two-seat case is reachable only for a minority between 43 % and just under
  50 % (otherwise it would have won the vote) — not enforced in the model, since a slate may win by a relative
  majority.

## Left out
Art. 15 n.º 1 (sends to CSC art. 376 n.º 1, not read), art. 16 n.º 1 "antecedência … prevista na lei" (CSC, not
read), art. 11 n.º 1 and art. 17 n.ºs 1, 2 a)–c), e)–h) (list of organs and competences, organisational), art. 23
n.ºs 3–4 and art. 24-A n.ºs 1, 3, 5 (organisational).
-/

namespace Law.Acts.DL_68_2010.P007

open Law

/-! ## Decree art. 9 — concession term -/

/-- Source: DL 68/2010 [decreto] art. 9 n.º 1 (vigor 2014-07-03). End of the exclusive concession to VALORSUL. -/
def concessionEnd : Date := ⟨2034, 12, 31⟩

/-- Source: DL 68/2010 [decreto] art. 9 n.º 1 (vigor 2014-07-03). The concession is in force on day `t` iff
`t` is not after 31 December 2034. -/
def concessionActive (t : Date) : Bool := decide (t ≤ concessionEnd)

theorem concession_over_2035 : concessionActive ⟨2035, 1, 1⟩ = false := by decide

/-! ## Decree art. 10-B — caução -/

/-- Source: DL 68/2010 [decreto] art. 10-B n.º 2 (vigor 2014-07-03). The caução is 5 % of the turnover of the year
before the year of provision (`turnoverOf y` = turnover in year `y`), in units of 10⁻⁵ cent (5 % = 5000). -/
def caucao (turnoverOf : Nat → Cents) (provision : Date) : Int :=
  scaled (turnoverOf (provision.y - 1)) 5000

/-- Source: DL 68/2010 [decreto] art. 10-B n.º 3 (vigor 2014-07-03). The caução is timely iff provided within 90
days after VALORSUL ceases to be majority-held by public entities (`loss` = that date). -/
def caucaoTimely (loss provision : Date) : Bool :=
  decide (loss.toDays ≤ provision.toDays ∧ provision.toDays ≤ loss.toDays + 90)

/-- A loss of public majority on 2030-12-01: providing on 2030-12-20 or on 2031-01-10 are both timely, yet the base
year differs (2029 vs 2030); with a lower 2029 turnover the earlier date gives the smaller caução. -/
theorem caucao_base_depends_on_timing :
    caucaoTimely ⟨2030, 12, 1⟩ ⟨2030, 12, 20⟩ = true ∧ caucaoTimely ⟨2030, 12, 1⟩ ⟨2031, 1, 10⟩ = true ∧
    caucao (fun y => if y = 2029 then 100 else 200) ⟨2030, 12, 20⟩ <
      caucao (fun y => if y = 2029 then 100 else 200) ⟨2031, 1, 10⟩ := by
  refine ⟨by decide, by decide, ?_⟩
  simp [caucao, scaled]

/-! ## Annex art. 8 — share transfers -/

/-- VALORSUL's answer to a consent request. -/
inductive Answer where
  | granted
  | refused (relevantInterest motiveStated : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 68/2010 [anexo] art. 8 n.º 9 (vigor 2014-07-03). A refusal is lawful iff based on a relevant interest
of VALORSUL and the deliberation states the motive. -/
def lawfulRefusal : Answer → Bool
  | .granted => false
  | .refused i m => i && m

/-- Source: DL 68/2010 [anexo] art. 8 n.º 14 (vigor 2014-07-03). Transfers by Empresa Geral do Fomento to the
municipalities of Amadora, Lisboa, Loures or Vila Franca de Xira need neither consent nor preference, up to a
cumulative total of 233 338 shares (`already` = shares already so transferred). -/
def egfExempt (byEGF toListedMunicipality : Bool) (already shares : Nat) : Bool :=
  byEGF && toListedMunicipality && decide (already + shares ≤ 233338)

/-- An answer given on a date (or none at all). -/
structure Reply where
  answer : Answer
  date : Date

/-- Source: DL 68/2010 [anexo] art. 8 n.ºs 7–8 (vigor 2014-07-03). The answer counts iff given within 60 days of
receipt of the registered letter of n.º 6; otherwise silence. -/
def timelyAnswer (receipt : Date) : Option Reply → Option Answer
  | some r => if r.date.toDays ≤ receipt.toDays + 60 then some r.answer else none
  | none => none

/-- Source: DL 68/2010 [anexo] art. 8 n.ºs 3, 7, 8, 12, 14 (vigor 2014-07-03). The consent hurdle is cleared
(transfer free, subject to preference) iff exempt, consent granted in time, or no timely answer. -/
def consentCleared (exempt : Bool) (receipt : Date) (reply : Option Reply) : Bool :=
  exempt ||
    match timelyAnswer receipt reply with
    | some .granted => true
    | some (.refused _ _) => false
    | none => true

/-- Source: DL 68/2010 [anexo] art. 8 n.º 10 (vigor 2014-07-03). After a timely lawful refusal VALORSUL must have the
shares acquired by another person. -/
def purchaseDuty (exempt : Bool) (receipt : Date) (reply : Option Reply) : Bool :=
  !exempt &&
    match timelyAnswer receipt reply with
    | some a => lawfulRefusal a
    | none => false

/-- Source: DL 68/2010 [anexo] art. 8 n.ºs 10–11 (vigor 2014-07-03). Price of the compulsory acquisition: the price
of the intended deal, or the real value (CSC art. 105 n.º 2, parameter) if the transfer was gratuitous or VALORSUL
proves a simulated price. -/
def acquisitionPrice (dealPrice realValue : Cents) (gratuitous simulationProven : Bool) : Cents :=
  if gratuitous || simulationProven then realValue else dealPrice

/-- Source: DL 68/2010 [anexo] art. 8 n.ºs 4, 12, 14 (vigor 2014-07-03). Preference applies unless exempt; it is
exercised in time iff declared within 30 days of receipt of VALORSUL's communication. -/
def preferenceInTime (exempt : Bool) (communicationReceived declared : Date) : Bool :=
  !exempt && decide (communicationReceived.toDays ≤ declared.toDays ∧
    declared.toDays ≤ communicationReceived.toDays + 30)

/-- Source: DL 68/2010 [anexo] art. 8 n.º 13 (vigor 2014-07-03). Shares allocated to one preferring shareholder
(holding `h`, out of `sumHoldings` held by all preferring shareholders, including the original acquirer if already a
shareholder) when `total` shares are sold. -/
def allocation (total h sumHoldings : Nat) : Nat := total * h / sumHoldings

theorem silence_clears (exempt : Bool) (receipt : Date) : consentCleared exempt receipt none = true := by
  simp [consentCleared, timelyAnswer]

/-- A late refusal (day 61) is silence: the transfer is free. -/
theorem late_refusal_is_silence (receipt d : Date) (i m : Bool) (h : receipt.toDays + 60 < d.toDays) :
    consentCleared false receipt (some ⟨.refused i m, d⟩) = true := by
  have : ¬ d.toDays ≤ receipt.toDays + 60 := by omega
  simp [consentCleared, timelyAnswer, this]

theorem purchase_duty_needs_lawful_refusal (receipt d : Date) (i m : Bool)
    (h : purchaseDuty false receipt (some ⟨.refused i m, d⟩) = true) : i = true ∧ m = true := by
  simp only [purchaseDuty, timelyAnswer] at h
  split at h
  · rename_i heq
    split at heq
    · simp only [Option.some.injEq] at heq; subst heq; simpa [lawfulRefusal] using h
    · simp at heq
  · simp at h

/-- Clearing consent and a purchase duty never coexist. -/
theorem cleared_xor_duty (e : Bool) (r : Date) (x : Option Reply) :
    ¬ (consentCleared e r x = true ∧ purchaseDuty e r x = true) := by
  cases e <;> simp only [consentCleared, purchaseDuty] <;> cases timelyAnswer r x <;>
    simp_all <;> rename_i a <;> cases a <;> simp [lawfulRefusal]

theorem allocation_le_total (total h s : Nat) (hs : h ≤ s) : allocation total h s ≤ total := by
  unfold allocation
  rcases Nat.eq_zero_or_pos s with rfl | hpos
  · simp
  · exact Nat.div_le_of_le_mul (Nat.le_trans (Nat.mul_le_mul_left total hs) (Nat.le_of_eq (Nat.mul_comm _ _)))

theorem egf_cap (b t : Bool) (a s : Nat) (h : egfExempt b t a s = true) : a + s ≤ 233338 := by
  simp [egfExempt] at h; omega

/-! ## Annex art. 11 — terms of office -/

/-- Source: DL 68/2010 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Last calendar year of a three-year term, the
election year counting as complete. -/
def termLastYear (electionYear : Nat) : Nat := electionYear + 2

/-- Source: DL 68/2010 [anexo] art. 11 n.º 2 (vigor 1900-01-01). The term covers year `y`. Re-election is unlimited
("uma ou mais vezes"). -/
def termCovers (electionYear y : Nat) : Bool := decide (electionYear ≤ y ∧ y ≤ termLastYear electionYear)

/-- Election late in the year shortens the effective term: elected in December 2025, the term ends 2027-12-31. -/
theorem term_counts_three_calendar_years (e : Nat) :
    (List.range 10).filter (fun k => termCovers e (e + k)) = [0, 1, 2] := by
  simp [termCovers, termLastYear, List.range, List.range.loop, List.filter]

/-! ## Annex art. 12 — minority directors -/

/-- Source: DL 68/2010 [anexo] art. 12 n.ºs 1–2 (vigor 1900-01-01). Directors the dissenting minority (`m` of `total`
capital, having voted against the winning proposal) may appoint: 2 if ≥ 43 %, 1 if ≥ 10 %, else 0. -/
def minorityDirectors (votedAgainst : Bool) (m total : Nat) : Nat :=
  if !votedAgainst then 0
  else if 100 * m ≥ 43 * total then 2
  else if 100 * m ≥ 10 * total then 1
  else 0

theorem minority_monotone (v : Bool) (m m' t : Nat) (h : m ≤ m') :
    minorityDirectors v m t ≤ minorityDirectors v m' t := by
  unfold minorityDirectors; cases v <;> simp <;> split <;> split <;> (try split) <;> (try split) <;> omega

theorem minority_two_seats_needs_43 (m t : Nat) (h : minorityDirectors true m t = 2) : 100 * m ≥ 43 * t := by
  unfold minorityDirectors at h; simp at h; split at h <;> (try split at h) <;> omega

/-! ## Annex art. 13 — participation -/

/-- Source: DL 68/2010 [anexo] art. 13 n.º 1 (vigor 2014-07-03). A shareholder with voting rights may attend iff its
shares were registered in its name at the latest 10 days before the first-call date. Proxy (n.º 2): any person,
by letter to the chair. -/
def mayAttend (hasVote : Bool) (registered firstCall : Date) : Bool :=
  hasVote && decide (registered.toDays + 10 ≤ firstCall.toDays)

/-! ## Annex arts. 15–17 — general meeting -/

/-- Who requested an extraordinary general meeting. -/
inductive Requester where
  | board
  | fiscalCouncil
  | shareholders (capital total : Nat)

/-- Source: DL 68/2010 [anexo] art. 15 n.ºs 2–3 (vigor 1900-01-01). The meeting must be held on request of the board,
the conselho fiscal or shareholders with at least 5 % of capital, by a written request to the chair stating the
items and the need. -/
def mustConvene (r : Requester) (writtenWithItemsAndReasons : Bool) : Bool :=
  writtenWithItemsAndReasons &&
    match r with
    | .board | .fiscalCouncil => true
    | .shareholders c t => decide (100 * c ≥ 5 * t)

/-- Source: DL 68/2010 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Registered letter may replace publication of the
notice while all shares are nominative. -/
def letterMayReplacePublication (allNominative : Bool) : Bool := allNominative

/-- Source: DL 68/2010 [anexo] art. 16 n.º 2 (vigor 1900-01-01). First-call quorum: shareholders present or
represented hold more than half the capital. -/
def firstCallQuorum (present total : Nat) : Bool := decide (2 * present > total)

/-- Source: DL 68/2010 [anexo] art. 16 n.º 3 (vigor 1900-01-01). An alternative date fixed in the notice is valid iff
more than 15 days separate it from the first date. -/
def alternativeDateValid (first alt : Date) : Bool := decide (first.toDays + 15 < alt.toDays)

/-- Exactly half the capital is never a first-call quorum. -/
theorem half_not_quorum (t : Nat) : firstCallQuorum t (2 * t) = false := by simp [firstCallQuorum]

/-- Source: DL 68/2010 [anexo] art. 17 n.º 2 d) (vigor 1900-01-01). Multi-year activity and financial plans submitted
to the general meeting must cover at least five years. -/
def planHorizonValid (years : Nat) : Bool := decide (years ≥ 5)

/-! ## Annex arts. 22–23 — board of directors -/

/-- Source: DL 68/2010 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Maximum gap in months between board meetings: three
(quarterly) with an executive committee, one (monthly) without. -/
def maxMonthsBetweenMeetings (executiveCommittee : Bool) : Nat := if executiveCommittee then 3 else 1

/-- Source: DL 68/2010 [anexo] art. 22 n.ºs 1, 3 (vigor 1900-01-01). A board meeting is validly convened iff called by
the chair or by two directors, and either written notice was given at least five days before or notice is waived
(all directors present/represented, or a fixed periodic meeting known to all). -/
def boardMeetingConvened (byChair : Bool) (callingDirectors : Nat) (noticeSent meeting : Date)
    (allPresentOrRepresented fixedPeriodic : Bool) : Bool :=
  (byChair || decide (callingDirectors ≥ 2)) &&
    (allPresentOrRepresented || fixedPeriodic || decide (noticeSent.toDays + 5 ≤ meeting.toDays))

/-- Source: DL 68/2010 [anexo] art. 23 n.ºs 1–2 (vigor 1900-01-01). The board may deliberate iff a majority of its
`members` are present or represented (by proxy to another director, by letter to the chair valid for one meeting). -/
def boardQuorum (members presentOrRepresented : Nat) : Bool := decide (2 * presentOrRepresented > members)

/-- Source: DL 68/2010 [anexo] art. 23 n.º 2 (vigor 1900-01-01). A proxy is valid iff given to another director, by
letter to the chair, and used for the single meeting it was given for. -/
def proxyValid (toDirector byLetterToChair sameMeeting : Bool) : Bool := toDirector && byLetterToChair && sameMeeting

/-! ## Annex art. 24-A — conselho consultivo -/

/-- Source: DL 68/2010 [anexo] art. 24-A n.º 2 (vigor 2014-07-03). A non-binding opinion is approved by a majority of
members present. -/
def opinionApproved (inFavour present : Nat) : Bool := decide (2 * inFavour > present)

/-- Source: DL 68/2010 [anexo] art. 24-A n.º 4 (vigor 2014-07-03). An extraordinary meeting is validly called by the
board chair or by at least one third of the system's users. Ordinary meetings are quarterly. -/
def extraordinaryCall (byBoardChair : Bool) (users totalUsers : Nat) : Bool :=
  byBoardChair || decide (3 * users ≥ totalUsers)

end Law.Acts.DL_68_2010.P007
