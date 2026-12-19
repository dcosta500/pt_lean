import Law.Common

/-!
# Varios batch 1925 — Portarias 441/2009, 1333/2010, 102/2011, 121/2011, 268-A/2012, 8/2014

## Articles formalized (all 24 entries, 21 distinct article keys; nothing triaged)
* Portaria 441/2009 [decreto] art. 16: payment request by 2010-09-02 on the IFAP model, payment by 2010-09-30.
* Portaria 1333/2010 [corpo] arts. 4, 5, 9, 11, 13, 14: biennial cycle, minimum of one school year and the regime
  when functions are held in only one year of the cycle; who evaluates whom and the delegation limit; final score
  (50/50, rounded to thousandths) and mentions (relevante 4–5, adequado 3–3,999, inadequado 1–2,999), excellence by
  council recognition within a quota; procedure calendar; complaint / appeal periods (10 / 15 / 10 / 10 working
  days); 2009–2011 transitional evaluation (15/35/50 %, deadlines 2011-01-31 … 2012-01-31).
* Portaria 102/2011 [decreto] arts. 10, 15, 16, 18, 19 (Totoloto): 55 % prize pool, 10 % guarantee fund, six-way
  split (sums to 100 %), categories, roll-over (n.os 7–9), equal shares rounded down, merge rule, «Número da Sorte»
  prize and fund flow, 1 000 000 € first-prize minimum; valid draw (5 of 49, 1 of 13), draw days, 2-hour
  interruption rule; control by sampling below 5 000 €; payment channels, payment start, 90-day lapse; claims
  12 / 60 days.
* Portaria 121/2011 [decreto] art. 5: bank-levy rates 0,110 % (liabilities, art. 3 a)) and 0,000 30 % (notional of
  off-balance derivatives, art. 3 b)); art. 3 read from the DB only to name the bases.
* Portaria 268-A/2012 [anexo] arts. 2, 3, 4, 5 of each of the two annexed regulations («4_18@escola.tp»,
  «sub23@superior.tp»): eligibility (ages 4–18 / up to 23 inclusive), proof (under-6 dispensation), card cost
  50 %, free swap, card validity (≤ 4 years and not past the end of the month of the 19th / 24th birthday),
  5-year document retention then destruction, discounts (60 / 25 / 25 %; 60 / 25 %) with rounding to the nearest
  5 cents, where tickets may be bought.
* Portaria 8/2014 [decreto] art. 4 and [anexo] arts. 2, 8, 10: one-year adaptation period, unit typology by
  gestational age, report deadlines, support-service requirements by unit type.

## Modelling choices and readings
* Money in cents; rates in milli-percent (`Rate`), exact (10⁻⁵ cent) unless the text rounds. Portaria 121/2011
  art. 5 needs a finer unit (0,000 30 % is 0,3 milli-percent): `MicroRate` (1 % = 1 000 000).
* Evaluation scores in thousandths of a point (1 = 1000). Portaria 1333/2010 art. 9 n.º 1 "arredondada às
  milésimas" gives no method; a half-thousandth arises when the two scores have odd sum. Half-up is used;
  `rounding_reading_matters` shows a case (3,999 / 4,000) where half-down changes the mention.
* Art. 14 scores are kept exact (×100) since the text does not round there.
* "Dias úteis" are counts of working days (inputs). Year periods are `⟨y+k, m, d⟩` (29 February not treated).
* Portaria 102/2011 art. 10: the jackpot fund (n.º 2, rate "que venha a ser definida legalmente") and the 10 %
  guarantee fund (n.º 3) are both taken on the 55 % pool ("Da importância para prémios"). N.º 8 cascade: an
  unwon category passes down until a won one; unwon 5.º goes to the 1.º; an unwon 1.º carries to the next
  contest (n.º 7). N.º 9 "em qualquer das cinco primeiras categorias" read as "in none of the five" (the
  alternative "in any one" would contradict n.º 8): then each amount carries to its own category.
* Art. 10 n.º 5: a bet takes the highest main category it qualifies for (b) "5 números" read as without the
  «Número da Sorte», given a)); the «Número da Sorte» prize is cumulative (n.º 13).
* Art. 15 n.º 5: interruption "exceder duas horas" = more than 120 minutes.
* Portaria 268-A/2012 art. 3 n.º 2: under-6 children are dispensed, not barred, so either document suffices.
  Rounding "aos 5 cêntimos mais próximos": half-up at 2,5 cents.
* Portaria 8/2014 art. 2: gestational age in days ("mais de 34 semanas" = more than 238 days).
* Judgment / external facts (a valid model, holding a 2.º-grau post, quota rate of Lei 66-B/2007 art. 37 n.º 5,
  entry-into-force dates not in the text) are inputs.

## Notes (not findings)
* Portaria 102/2011 art. 19 n.º 4: own prize "igual ou superior a 5000" but accumulation only with prizes "superior
  a 5000"; a small prize accumulated with one of exactly 5 000 € keeps 60 days (`claim_gap_at_exactly_5000`).
  Edge drafting difference (same as Portaria 39/2004 in batch 1924).
* Art. 10: split sums to 100 % (`split_sums_to_100`); roll-over conserves the money (`rollover_conserves`).
* Art. 18: channels partition all values (`tier_partition`); prizes ≥ 5 000 € become payable on day 13
  (`large_prize_window`).
* Portaria 1333/2010 art. 9: mentions partition [1, 5] (`mention_total`); art. 14 weights sum to 100 %
  (`transitional_weights_100`) and the result stays in [1, 5] (`transitional_in_range`). Art. 14 n.º 1 d) is a
  competence rule listed as an alínea of the elements; n.º 2 weights only a)–c). Art. 14 (vigor 2011-10-15)
  keeps the spent 2011-01-31 deadline.
* Art. 13: a full complaint + appeal path takes at most 45 working days (`max_path_45`).
* Portaria 268-A/2012: the card limit (end of the month of the 19th / 24th birthday) lies just past the last
  eligible age (18 / 23), so a card can outlast eligibility by up to a month; yearly proof (n.º 6) handles it.
  Discounted price within 2,5 cents of exact (`price_close`).
* Portaria 8/2014 art. 2: admissibility is nested a ⊂ b ⊂ c (`admission_nested`). Art. 10 n.º 1 (24-hour support
  services) names only types a) and b); type c) is not covered by that paragraph in this article.

## Findings
None.

## Left out
Content of DR 2/2010, ECD, Lei 66-B/2007 (quota rates), DL 299/84, Portaria 272/2011 criteria (inputs), the
annex II multiple-bet table, ticket identification and AML procedures, data-protection rights.
-/

namespace Law.Acts.Varios.P1925
open Law

/-- Same calendar day `k` years later (29 February not treated). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Last day of a month. -/
def endOfMonth (y m : Nat) : Date := ⟨y, m, Date.daysInMonth y m⟩

/-! ## Portaria 441/2009 -/

/-- Source: Portaria 441/2009 [decreto] art. 16 n.º 1 (vigor 2010-08-27). Payment request to IFAP by 2010-09-02,
    on the IFAP model, filled in and signed. -/
def paymentRequestOk (filed : Date) (ownModel filledAndSigned : Bool) : Bool :=
  filed ≤ ⟨2010, 9, 2⟩ && ownModel && filledAndSigned

/-- Source: Portaria 441/2009 [decreto] art. 16 n.º 2 (vigor 2010-08-27). Payment made by 2010-09-30. -/
def paymentTimely (paid : Date) : Bool := paid ≤ ⟨2010, 9, 30⟩

theorem payment_window_28_days : (Date.addDays ⟨2010, 9, 2⟩ 28) = ⟨2010, 9, 30⟩ := by decide

/-! ## Portaria 1333/2010 — evaluation of school directors -/

/-- Source: Portaria 1333/2010 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Biennial cycle: school year `y` belongs to the
    cycle starting in school year `start` iff it is its first or second year. -/
def inCycle (start y : Nat) : Bool := start ≤ y && y < start + 2

/-- Applicable regime given whether the functions of art. 1 were held for a full school year in each year. -/
inductive Regime
  | portaria                      -- both years: this portaria
  | portariaWithFirstYear         -- n.º 4: second year only; first-year elements considered
  | decRegulamentar2_2010         -- n.º 3: first year only; DR 2/2010 with first-year elements weighted
  | notCovered                    -- n.º 2: less than one school year
  deriving DecidableEq, Repr

/-- Source: Portaria 1333/2010 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Minimum one school year of functions;
    n.º 3 first year only ⇒ DR 2/2010; n.º 4 second year only ⇒ this portaria with first-year elements. -/
def regime (firstYear secondYear : Bool) : Regime :=
  match firstYear, secondYear with
  | true, true => .portaria
  | false, true => .portariaWithFirstYear
  | true, false => .decRegulamentar2_2010
  | false, false => .notCovered

/-- Persons evaluated under art. 5. -/
inductive Evaluatee
  | director | presidentCAP | directorCentroFormacao | subdirector | adjunto | vogalCAP
  deriving DecidableEq, Repr

inductive Evaluator
  | directorRegional | directorAgrupamento | presidentCAP
  deriving DecidableEq, Repr

/-- Source: Portaria 1333/2010 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Evaluator: the regional director for
    directors, CAP presidents and training-centre directors; n.º 2 the director for deputies and assistants, the
    CAP president for CAP members. -/
def evaluator : Evaluatee → Evaluator
  | .director | .presidentCAP | .directorCentroFormacao => .directorRegional
  | .subdirector | .adjunto => .directorAgrupamento
  | .vogalCAP => .presidentCAP

/-- Source: Portaria 1333/2010 [corpo] art. 5 n.º 3 (vigor 1900-01-01). The regional director's competence may be
    delegated only to a holder of a 2.º-grau senior management post. -/
def delegationValid (delegateHolds2ndGradePost : Bool) : Bool := delegateHolds2ndGradePost

/-- Source: Portaria 1333/2010 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Final score (thousandths) = 50 % objectives +
    50 % competences (n.º 2), rounded to the thousandth (half-up). -/
def finalScore (objectives competences : Nat) : Nat := (objectives + competences + 1) / 2

inductive Mention | relevante | adequado | inadequado
  deriving DecidableEq, Repr

/-- Source: Portaria 1333/2010 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Relevante 4–5, adequado 3–3,999,
    inadequado 1–2,999 (thousandths). -/
def mention (s : Nat) : Option Mention :=
  if s < 1000 || 5000 < s then none
  else if 4000 ≤ s then some .relevante
  else if 3000 ≤ s then some .adequado
  else some .inadequado

/-- Source: Portaria 1333/2010 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Desempenho excelente: a relevante mention
    recognised by the council on the evaluatee's or evaluator's initiative; n.º 5 relevante and excelente within
    the maximum percentages of Lei 66-B/2007 art. 37 n.º 5 (`quota` in milli-percent, a parameter). -/
def excellent (s : Nat) (initiative councilRecognises : Bool) (awarded total : Nat) (quota : Nat) : Bool :=
  mention s == some .relevante && initiative && councilRecognises && awarded * 100000 ≤ quota * total

theorem mention_total (o c : Nat) (ho : 1000 ≤ o ∧ o ≤ 5000) (hc : 1000 ≤ c ∧ c ≤ 5000) :
    (mention (finalScore o c)).isSome = true := by
  unfold finalScore
  have h : 1000 ≤ (o + c + 1) / 2 ∧ (o + c + 1) / 2 ≤ 5000 := by omega
  generalize (o + c + 1) / 2 = s at h ⊢
  unfold mention
  by_cases a : s < 1000 <;> by_cases b : 5000 < s <;> by_cases e : 4000 ≤ s <;> by_cases f : 3000 ≤ s <;>
    simp [a, b, e, f] <;> omega

/-- Half-down would give 3,999 (adequado) where half-up gives 4,000 (relevante). -/
theorem rounding_reading_matters :
    mention (finalScore 3999 4000) = some .relevante ∧ mention ((3999 + 4000) / 2) = some .adequado := by decide

/-- Calendar of a cycle starting in school year `y` (September of year `y`). -/
structure Calendar where
  proposal : Date
  fixation : Date
  selfEvaluation : Date
  communication : Date
  conclusion : Date

/-- Source: Portaria 1333/2010 [corpo] art. 11 (vigor 1900-01-01). First year: proposal of objectives by 31 Oct,
    fixation by 30 Nov; after the second year: self-evaluation by 30 Sep, proposal communicated by 31 Oct,
    procedure (incl. complaints and appeals) concluded by 31 Dec. -/
def calendar (y : Nat) : Calendar :=
  ⟨⟨y, 10, 31⟩, ⟨y, 11, 30⟩, ⟨y + 2, 9, 30⟩, ⟨y + 2, 10, 31⟩, ⟨y + 2, 12, 31⟩⟩

/-- Source: Portaria 1333/2010 [corpo] art. 11 (vigor 1900-01-01). Self-evaluation report complete: the final
    activity-plan report is annexed in the art. 9 n.º 6 cases (director / CAP president). -/
def selfEvaluationComplete (e : Evaluatee) (activityReportAnnexed : Bool) : Bool :=
  match e with
  | .director | .presidentCAP => activityReportAnnexed
  | _ => true

theorem calendar_ordered (y : Nat) :
    (calendar y).proposal ≤ (calendar y).fixation ∧ (calendar y).fixation ≤ (calendar y).selfEvaluation ∧
    (calendar y).selfEvaluation ≤ (calendar y).communication ∧
    (calendar y).communication ≤ (calendar y).conclusion := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> show Date.key _ ≤ Date.key _ <;> simp only [calendar, Date.key] <;> omega

/-- Source: Portaria 1333/2010 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Complaint within 10 working days of
    notification; n.º 2 decided within 15; n.º 3 appeal within 10 of notification; n.º 4 decided within 10. -/
structure ReviewPath where
  complaint : Nat
  complaintDecision : Nat
  appeal : Nat
  appealDecision : Nat

/-- Source: Portaria 1333/2010 [corpo] art. 13 n.º 1 (vigor 1900-01-01). All steps within their periods. -/
def pathTimely (p : ReviewPath) : Bool :=
  p.complaint ≤ 10 && p.complaintDecision ≤ 15 && p.appeal ≤ 10 && p.appealDecision ≤ 10

theorem max_path_45 (p : ReviewPath) (h : pathTimely p = true) :
    p.complaint + p.complaintDecision + p.appeal + p.appealDecision ≤ 45 := by
  simp [pathTimely] at h; omega

/-- Source: Portaria 1333/2010 [corpo] art. 14 n.º 2 (vigor 2011-10-15). 2009–2011 transitional score ×100 (exact):
    15 % qualifications, 35 % career path, 50 % self-evaluation; each element scored 1–5 (thousandths). -/
def transitionalScoreX100 (qualifications career selfEval : Nat) : Nat :=
  15 * qualifications + 35 * career + 50 * selfEval

theorem transitional_weights_100 : transitionalScoreX100 1 1 1 = 100 := by decide

theorem transitional_in_range (a b c : Nat) (ha : 1000 ≤ a ∧ a ≤ 5000) (hb : 1000 ≤ b ∧ b ≤ 5000)
    (hc : 1000 ≤ c ∧ c ≤ 5000) :
    100 * 1000 ≤ transitionalScoreX100 a b c ∧ transitionalScoreX100 a b c ≤ 100 * 5000 := by
  unfold transitionalScoreX100; omega

/-- Source: Portaria 1333/2010 [corpo] art. 14 n.º 5 (vigor 2011-10-15). Maximum dates: a) class observation request
    2011-01-31; b) elements 2011-10-30; c) evaluation 2011-11-30; d) conclusion incl. challenges 2012-01-31. -/
def transitionalDeadlines : List Date := [⟨2011, 1, 31⟩, ⟨2011, 10, 30⟩, ⟨2011, 11, 30⟩, ⟨2012, 1, 31⟩]

/-- Source: Portaria 1333/2010 [corpo] art. 14 n.º 5 (vigor 2011-10-15). Step `i` (0 = a … 3 = d) done in time. -/
def transitionalStepTimely (i : Nat) (done : Date) : Bool :=
  match transitionalDeadlines[i]? with
  | some d => done ≤ d
  | none => false

theorem transitional_deadlines_ordered :
    transitionalDeadlines.Pairwise (fun a b => a ≤ b) := by decide

/-! ## Portaria 102/2011 — Totoloto -/

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 1 (vigor 2021-10-16). 55 % of receipts (admitted bets plus
    cancelled non-refundable ones) go to prizes; 10⁻⁵ cent. -/
def prizePool (admitted cancelledNoRefund : Cents) : Int := scaled (admitted + cancelledNoRefund) 55000

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 3 (vigor 2021-10-16). 10 % of the pool to the guarantee fund;
    n.º 2 a legally defined jackpot rate `j`; the remainder is split (n.º 4). Pool in cents, result 10⁻⁵ cent. -/
def distributable (pool : Cents) (j : Rate) : Int := scaled pool (100000 - 10000 - j)

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 4 (vigor 2021-10-16). Split: 1.º 40,46 %, 2.º 4 %, 3.º 5 %,
    4.º 5 %, 5.º 30 %, «Número da Sorte» 15,54 %. -/
def split : List Rate := [40460, 4000, 5000, 5000, 30000, 15540]

theorem split_sums_to_100 : split.foldl (· + ·) 0 = 100000 := by decide

inductive Category | first | second | third | fourth | fifth
  deriving DecidableEq, Repr

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 5 (vigor 2021-10-16). Main category of a bet with `hits` of the
    5 numbers and the «Número da Sorte» hit or not (highest category qualifying). -/
def mainCategory (hits : Nat) (lucky : Bool) : Option Category :=
  if hits = 5 then some (if lucky then .first else .second)
  else if hits = 4 then some .third
  else if hits = 3 then some .fourth
  else if hits = 2 then some .fifth
  else none

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 5 f) (vigor 2021-10-16). «Número da Sorte» prize won on a
    lucky hit, cumulative with the main category (n.º 13). -/
def wonLuckyPrize (lucky : Bool) : Bool := lucky

/-- Result of the roll-over: amounts to share now (1.º–5.º), carry to next 1.º, carry per category. -/
structure Allocation where
  now : List Int
  carryFirst : Int
  carrySame : List Int
  deriving Repr

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 8 (vigor 2021-10-16). Unwon 2.º–5.º pass down to the next
    category, unwon 5.º to the 1.º; n.º 7 unwon 1.º to the next contest's 1.º; n.º 9 none of the five won ⇒ each
    amount to its own category in the next contest. -/
def rollover (a1 a2 a3 a4 a5 : Int) (w1 w2 w3 w4 w5 : Bool) : Allocation :=
  if !(w1 || w2 || w3 || w4 || w5) then ⟨[0, 0, 0, 0, 0], 0, [a1, a2, a3, a4, a5]⟩
  else
    let c3 := a3 + (if w2 then 0 else a2)
    let c4 := a4 + (if w3 then 0 else c3)
    let c5 := a5 + (if w4 then 0 else c4)
    let f := a1 + (if w5 then 0 else c5)
    ⟨[if w1 then f else 0, if w2 then a2 else 0, if w3 then c3 else 0, if w4 then c4 else 0,
      if w5 then c5 else 0], if w1 then 0 else f, [0, 0, 0, 0, 0]⟩

theorem rollover_conserves (a1 a2 a3 a4 a5 : Int) (w1 w2 w3 w4 w5 : Bool) :
    let r := rollover a1 a2 a3 a4 a5 w1 w2 w3 w4 w5
    r.now.foldl (· + ·) 0 + r.carryFirst + r.carrySame.foldl (· + ·) 0 = a1 + a2 + a3 + a4 + a5 := by
  cases w1 <;> cases w2 <;> cases w3 <;> cases w4 <;> cases w5 <;> simp [rollover] <;> omega

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 10 (vigor 2021-10-16). Equal shares per winning bet, rounded
    down to the cent. -/
def share (amount : Cents) (winners : Nat) : Cents := amount / (winners : Int)

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 11 (vigor 2021-10-16). If a category's share is below the next
    lower category's, both amounts are pooled and shared equally between both sets of winners. -/
def mergedShares (aHi : Cents) (nHi : Nat) (aLo : Cents) (nLo : Nat) : Cents × Cents :=
  if share aHi nHi < share aLo nLo then
    let s := share (aHi + aLo) (nHi + nLo); (s, s)
  else (share aHi nHi, share aLo nLo)

theorem merged_not_inverted (aHi aLo : Cents) (nHi nLo : Nat) :
    (mergedShares aHi nHi aLo nLo).2 ≤ (mergedShares aHi nHi aLo nLo).1 := by
  unfold mergedShares
  split
  · exact Int.le_refl _
  · rename_i h; unfold Cents at *; omega

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 12 (vigor 2021-10-16). «Número da Sorte» prize = the player's
    spend on Totoloto bets in the contest, excluding JOKER. -/
def luckyPrize (spentTotoloto spentJoker : Cents) : Cents := spentTotoloto - spentJoker

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 15 (vigor 2021-10-16). Flow into the n.º 3 fund from the
    «Número da Sorte» allocation: the unused remainder goes in; a shortfall is drawn from it (n.º 3). -/
def luckyFundFlow (allocation paid : Int) : Int := allocation - paid

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 3 (vigor 2021-10-16). Top-up from the fund guaranteeing a
    first prize of at least 1 000 000 €. -/
def firstPrizeTopUp (first : Cents) : Cents := max 0 (100000000 - first)

/-- Source: Portaria 102/2011 [decreto] art. 10 n.º 14 (vigor 2021-10-16). At most one 1.º prize per ticket via the
    «Número da Sorte»: number of 1.º prizes credited for `k` qualifying bets on one ticket. -/
def firstPrizesPerTicket (k : Nat) : Nat := min k 1

/-- Source: Portaria 102/2011 [decreto] art. 15 n.º 1 (vigor 1900-01-01). A valid draw: 5 distinct balls of 1–49
    and 1 ball of 1–13. -/
def drawValid (main : List Nat) (lucky : Nat) : Bool :=
  main.length == 5 && main.eraseDups.length == 5 && main.all (fun n => 1 ≤ n && n ≤ 49) &&
    1 ≤ lucky && lucky ≤ 13

/-- Source: Portaria 102/2011 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Draws on Wednesday or Saturday; n.º 3 other
    days if the Departamento de Jogos so decides with prior publicity. -/
def drawDayOk (d : Date) (otherDayDecidedAndPublicised : Bool) : Bool :=
  d.weekday == 2 || d.weekday == 5 || otherDayDecidedAndPublicised

inductive Resumption | asSoonAsPossible | nextDay
  deriving DecidableEq, Repr

/-- Source: Portaria 102/2011 [decreto] art. 15 n.º 5 (vigor 1900-01-01). After breakdown / force majeure the draw
    resumes as soon as possible, or the next day if the interruption exceeds two hours; balls drawn stay valid. -/
def resumption (interruptionMinutes : Nat) : Resumption :=
  if 120 < interruptionMinutes then .nextDay else .asSoonAsPossible

inductive Control | sampling | jury
  deriving DecidableEq, Repr

/-- Source: Portaria 102/2011 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Winning bets below 5 000 € checked by
    sampling, from 5 000 € directly by the jury; n.º 4 backup copy prevails in case of doubt. -/
def controlMode (v : Cents) : Control := if v < 500000 then .sampling else .jury

inductive Channel
  | mediator        -- paid at mediator (receipt) / credited to player card (online)
  | transfer        -- bank transfer
  | transferWithId  -- bank transfer after identification
  | departamento    -- Departamento de Jogos, transfer after personal identification
  deriving DecidableEq, Repr

/-- Source: Portaria 102/2011 [decreto] art. 18 n.º 3 (vigor 2017-07-28). Channel by prize value: ≤ 150 € mediator
    (b); 150–2 000 € transfer (c); 2 000–5 000 € transfer after identification (e); ≥ 5 000 € Departamento (f, n.º 2).
    N.º 6 a)–d) uses the same thresholds online. -/
def channel (v : Cents) : Channel :=
  if v ≤ 15000 then .mediator
  else if v < 200000 then .transfer
  else if v < 500000 then .transferWithId
  else .departamento

theorem tier_partition (v : Cents) :
    (channel v = .mediator ↔ v ≤ 15000) ∧
    (channel v = .transfer ↔ 15000 < v ∧ v < 200000) ∧
    (channel v = .transferWithId ↔ 200000 ≤ v ∧ v < 500000) ∧
    (channel v = .departamento ↔ 500000 ≤ v) := by
  unfold channel
  unfold Cents at *
  by_cases h1 : v ≤ 15000 <;> by_cases h2 : v < 200000 <;> by_cases h3 : v < 500000 <;> simp [h1, h2, h3] <;> omega

/-- Source: Portaria 102/2011 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Claim period from the contest date: 12 days
    for prizes ≥ 5 000 €, 60 for others, but 12 when accumulated with prizes > 5 000 €. -/
def claimDays (v otherAccumulated : Cents) : Nat :=
  if 500000 ≤ v then 12 else if otherAccumulated > 500000 then 12 else 60

/-- Source: Portaria 102/2011 [decreto] art. 19 n.º 5 (vigor 1900-01-01). Claims arriving after the period are not
    considered; n.º 1 the receipt must have been refused at a mediator; n.º 3 a letter etc. must give name and address,
    week and date, terminal, ticket numbers and ground (n.º 2 the official form otherwise). -/
def claimAdmissible (refused onForm hasAllElements : Bool) (contest filed : Date) (v other : Cents) : Bool :=
  refused && (onForm || hasAllElements) && filed ≤ contest.addDays (claimDays v other)

/-- Source: Portaria 102/2011 [decreto] art. 18 n.º 4 (vigor 2017-07-28). Day (from the draw) payment may start:
    next day below 5 000 €; n.º 5 after the art. 19 claim period from 5 000 €. -/
def paymentStartDay (v other : Cents) : Nat :=
  if v < 500000 then 1 else claimDays v other + 1

/-- Source: Portaria 102/2011 [decreto] art. 18 n.º 8 (vigor 2017-07-28). The right lapses 90 days after the contest;
    n.º 7 prizes of incapable persons only to legal representatives. -/
def payable (daysSinceContest : Nat) (v other : Cents) (incapable paidToRep : Bool) : Bool :=
  paymentStartDay v other ≤ daysSinceContest && daysSinceContest ≤ 90 && (!incapable || paidToRep)

theorem claim_gap_at_exactly_5000 : claimDays 100000 500000 = 60 ∧ claimDays 500000 0 = 12 := by decide

theorem large_prize_window (v o : Cents) (h : 500000 ≤ v) :
    payable 13 v o false false = true ∧ payable 12 v o false false = false := by
  have h' : ¬ v < 500000 := by unfold Cents at *; omega
  simp [payable, paymentStartDay, claimDays, h', h]

/-! ## Portaria 121/2011 — bank levy -/

/-- Micro-percent: 1 % = 1 000 000. -/
abbrev MicroRate := Int

/-- Source: Portaria 121/2011 [decreto] art. 5 n.º 1 (vigor 2016-07-15). 0,110 % on the art. 3 a) base (liabilities
    net of own funds and guaranteed deposits); n.º 2 0,000 30 % on the art. 3 b) base (notional of off-balance
    derivatives). -/
def rateLiabilities : MicroRate := 110000

/-- Source: Portaria 121/2011 [decreto] art. 5 n.º 2 (vigor 2016-07-15). 0,000 30 % on derivatives' notional. -/
def rateDerivatives : MicroRate := 300

/-- Source: Portaria 121/2011 [decreto] art. 5 n.º 1 (vigor 2016-07-15). Contribution in units of 10⁻⁸ cent. -/
def contribution (liabilities notional : Cents) : Int :=
  liabilities * rateLiabilities + notional * rateDerivatives

/-! ## Portaria 268-A/2012 — student passes -/

/-- Source: Portaria 268-A/2012 [anexo] art. 2 n.º 1 (vigor 1900-01-01). «4_18@escola.tp»: non-higher-education
    students aged 4–18 inclusive, outside the DL 299/84 school transport, with ASE escalão A or B or meeting the
    Portaria 272/2011 art. 3.º-A n.º 2 c) family criterion. -/
def eligible418 (age : Nat) (nonHigher schoolTransport escA escB familyCriterion : Bool) : Bool :=
  nonHigher && 4 ≤ age && age ≤ 18 && !schoolTransport && (escA || escB || familyCriterion)

/-- Source: Portaria 268-A/2012 [anexo] art. 2 n.º 2 (vigor 1900-01-01). Monthly pass usable for 12 months from the
    first month of the school year (month index 0 = first month). -/
def passMonthUsable (monthIndex : Nat) : Bool := monthIndex < 12

/-- Source: Portaria 268-A/2012 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Proof by the annual school declaration;
    n.º 2 children under 6 on 31 December are dispensed, age and residence documents replacing it. -/
def proof418Ok (ageOn31Dec : Nat) (schoolDeclaration ageResidenceDocs : Bool) : Bool :=
  if ageOn31Dec < 6 then schoolDeclaration || ageResidenceDocs else schoolDeclaration

/-- Source: Portaria 268-A/2012 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Card cost: 50 % of the normal card price
    (10⁻⁵ cent); n.º 4 free swap for holders of a valid card of that operator. -/
def cardCost (normalPrice : Cents) (holdsValidCard : Bool) : Int :=
  if holdsValidCard then 0 else scaled normalPrice 50000

/-- Source: Portaria 268-A/2012 [anexo] art. 4 n.º 5 (vigor 1900-01-01). Card valid at most 4 years and not past
    the last day of the month in which the holder turns `limitAge` (19 for «4_18», 24 for «sub23»). -/
def cardExpiryOk (limitAge : Nat) (birth issue expiry : Date) : Bool :=
  expiry ≤ addYears issue 4 && expiry ≤ endOfMonth (birth.y + limitAge) birth.m

/-- Source: Portaria 268-A/2012 [anexo] art. 4 n.º 5 (vigor 1900-01-01). «4_18» card limit age 19. -/
def card418ExpiryOk (birth issue expiry : Date) : Bool := cardExpiryOk 19 birth issue expiry

/-- Source: Portaria 268-A/2012 [anexo] art. 4 n.º 9 (vigor 1900-01-01). Supporting documents kept for five years
    (`true` = must still be kept); n.º 10 destroyed once five years have elapsed. -/
def docsMustBeKept (collected today : Date) : Bool := today < addYears collected 5

/-- Source: Portaria 268-A/2012 [anexo] art. 5 n.º 3 (vigor 1900-01-01). «4_18» discount: 60 % escalão A, 25 %
    escalão B or family criterion. -/
def discount418 (escA escB familyCriterion : Bool) : Rate :=
  if escA then 60000 else if escB || familyCriterion then 25000 else 0

/-- Source: Portaria 268-A/2012 [anexo] art. 5 n.º 4 (vigor 1900-01-01). Final price: discount on the full monthly
    fare, rounded to the nearest 5 cents (half up). Result in cents. -/
def finalPrice (fullFare : Cents) (d : Rate) : Cents :=
  ((fullFare * (100000 - d) + 250000) / 500000) * 5

theorem price_close (f : Cents) (d : Rate) :
    (finalPrice f d) % 5 = 0 ∧
    finalPrice f d * 100000 ≤ f * (100000 - d) + 250000 ∧
    f * (100000 - d) - 250000 < finalPrice f d * 100000 := by
  unfold finalPrice
  unfold Cents Rate at *
  generalize f * (100000 - d) = x
  omega

/-- Source: Portaria 268-A/2012 [anexo] art. 5 n.º 2 (vigor 1900-01-01). The first purchase each school year
    (n.º 1) and any change of pass type must be at an assisted sales point; otherwise any sales point. -/
def salePointOk (firstOfYear changesType atAssisted : Bool) : Bool :=
  if firstOfYear || changesType then atAssisted else true

/-- Source: Portaria 268-A/2012 [anexo] art. 2 n.º 1 (vigor 1900-01-01). «sub23@superior.tp»: higher-education
    students up to 23 inclusive with ASES or the family criterion; n.º 3 monthly, 12 months. -/
def eligibleSub23 (age : Nat) (higher ases familyCriterion : Bool) : Bool :=
  higher && age ≤ 23 && (ases || familyCriterion)

/-- Source: Portaria 268-A/2012 [anexo] art. 4 n.º 5 (vigor 1900-01-01). «sub23» card limit age 24 (n.º 3 card cost
    50 %, n.º 4 free swap, n.os 9–10 retention as for «4_18»). -/
def cardSub23ExpiryOk (birth issue expiry : Date) : Bool := cardExpiryOk 24 birth issue expiry

/-- Source: Portaria 268-A/2012 [anexo] art. 5 n.º 3 (vigor 1900-01-01). «sub23» discount: 60 % ASES, 25 % family
    criterion; n.º 4 same rounding (`finalPrice`). -/
def discountSub23 (ases familyCriterion : Bool) : Rate :=
  if ases then 60000 else if familyCriterion then 25000 else 0

/-! ## Portaria 8/2014 — obstetrics and neonatology units -/

/-- Source: Portaria 8/2014 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Units licensed under Portaria 615/2010 adapt
    within 1 year of entry into force (date an input); n.º 2 by declaring compliance online. -/
def adaptationTimely (inForce declared : Date) : Bool := declared ≤ addYears inForce 1

inductive UnitType | noOpenER | openNuclear | openExtended
  deriving DecidableEq, Repr

/-- Source: Portaria 8/2014 [anexo] art. 2 (vigor 1900-01-01). Admission: a) only referred by a private obstetrician,
    low risk, more than 34 weeks; b) more than 32 weeks; c) any gestational age (days). -/
def admits : UnitType → Nat → Bool → Bool → Bool
  | .noOpenER, days, referredLowRisk, _ => referredLowRisk && 34 * 7 < days
  | .openNuclear, days, _, _ => 32 * 7 < days
  | .openExtended, _, _, _ => true

theorem admission_nested (d : Nat) (r x : Bool) :
    (admits .noOpenER d r x = true → admits .openNuclear d r x = true) ∧
    (admits .openNuclear d r x = true → admits .openExtended d r x = true) := by
  simp [admits]; omega

/-- Source: Portaria 8/2014 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Report deadlines for year `y`: types a)/b) one
    annual report by 31 March of y+1; n.º 2 type c) by 31 July (1st half) and by 31 March of y+1. -/
def reportDeadlines : UnitType → Nat → List Date
  | .openExtended, y => [⟨y, 7, 31⟩, ⟨y + 1, 3, 31⟩]
  | _, y => [⟨y + 1, 3, 31⟩]

/-- Facilities a unit has. -/
structure Facilities where
  support24h : Bool          -- labs, imaging, emergency, immunohaemotherapy 24 h (own or by protocol)
  intermediateCare : Bool
  neonatalICU : Bool
  maternalICU : Bool
  multidisciplinary : Bool
  psychSupportDirect : Bool
  psychSupportProtocol : Bool

/-- Source: Portaria 8/2014 [anexo] art. 10 n.º 1 (vigor 1900-01-01). a)/b) 24 h support services; n.º 2 b)/c)
    intermediate care unit; n.º 3 c) multidisciplinary care, neonatal ICU and ICU for mothers; n.º 4 psychological
    support direct, or by protocol for a)/b). -/
def supportCompliant (t : UnitType) (f : Facilities) : Bool :=
  match t with
  | .noOpenER => f.support24h && (f.psychSupportDirect || f.psychSupportProtocol)
  | .openNuclear => f.support24h && f.intermediateCare && (f.psychSupportDirect || f.psychSupportProtocol)
  | .openExtended => f.intermediateCare && f.multidisciplinary && f.neonatalICU && f.maternalICU &&
      f.psychSupportDirect

end Law.Acts.Varios.P1925
