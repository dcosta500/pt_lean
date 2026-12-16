import Law.Common

/-!
# DL 84/1985 (apostas mútuas: totobola / totoloto), batch 007

## Articles formalized
* [decreto] 10: appeal against the jury's prize award to the "júri de reclamações", within the period set by the
  regulamento geral, which must not exceed 60 days counted from the date of the contest.
* [decreto] 13: right to prizes lapses 90 days after the contest (n.º 1), unless the regulation suspends or alters
  the period for exceptional reasons (n.º 2); lapsed amounts go to the art. 16 distribution.
* [decreto] 14: contest revenue = admitted bets + annulled bets without restitution (n.º 1); prize share fixed by
  the regulation between 45 % and 65 % (n.º 2).
* [decreto] 15: 0,5 % deductions for the two claims funds, capped at 74 820 € / 423 978 € (n.º 1); 1 % / 2 %
  deductions for the restructuring funds, capped at 748 197 € / 24 939 895 € (n.º 2); fund income accrues up to the
  cap, the excess is exploitation revenue (n.º 4).
* [decreto] 16: exploitation result = revenue (art. 14 n.º 1 + fund income) − expenses, common expenses split by
  tickets moved (n.º 2); totobola and totoloto distribution tables (n.º 3, 4), both proved to sum to 100 %.
* [decreto] 17: second-level splits (40/60 of the disability share; 85/10/2,5/2,5 of the totoloto sport share; IPSS
  and civil-protection destinations), with the resulting shares of the totoloto result.
* [decreto] 17-A: football share to the federation, 5 × 20 % (n.º 2); per-club weights inside a division
  (non-concessionaire 6, bingo concessionaire 2, concessionaire with net bingo revenue > 100 000 contos 1;
  concessionaire under 5 000 contos counts as non-concessionaire) (n.º 3, 4); III Divisão travel costs first (n.º 5).
* [decreto] 17-B: up to 10 % of the INDesporto share reserved for air travel to/from the islands.
* [decreto] 22: coima for foreign mutual-bet tickets: ≥ 200 000$00, ≤ triple of the presumed value when higher.
* [decreto] 23: coima for breaching the exclusive (n.º 1): ≥ 5 000$00, ≤ triple of the presumed global revenue when
  higher, both doubled on recidivism (n.º 3); for participating (n.º 2): ≥ 1 000$00, ≤ the stake when higher (n.º 4);
  accessory forfeiture (n.º 5) and competence / destination of proceeds (n.º 6).

Triaged: none.

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent (`Rate`). Products `Cents × Rate` are kept exact (10⁻⁵ cent units).
  Coimas of arts. 22, 23 are in escudos (`Nat`), as in the text; art. 17-A thresholds in contos.
* "não inferior a X nem superior ao triplo de V, quando mais elevado do que aquele limite" is read as the frame
  `[X, max X (3V)]`: when 3V ≤ X the frame collapses to X.
* Art. 23 n.º 3 "valores estes fixados no dobro em caso de reincidência" doubles both limits.
* Art. 17-A n.º 4: exactly 100 000 contos is not "superiores", exactly 5 000 contos is not "inferiores"; both stay
  ordinary concessionaires. "metade do que couber a cada clube concessionário" = half of the 1/3 share, i.e. 1/6 of a
  non-concessionaire's share (weights 6 / 2 / 1).
* Art. 15 deductions: each contest deducts the rate, but never past the cap (`fundDeduction`); art. 15 n.º 4 split of
  fund income in `fundIncomeSplit`.

## Notes (not findings)
* Art. 16 n.º 2 a) refers to "a parte final do n.º 3 do artigo 15.º" for fund income; in the DB text that rule is in
  art. 15 n.º 4 (n.º 3 is about the use of the funds). The rule (fund income is exploitation revenue) is unaffected.
* Art. 17 n.º 5 and n.º 6 have the same content, differing only in the ministry's name ("Ministério do Trabalho e
  Segurança Social" vs "Ministério da Segurança Social e do Trabalho"); almost certainly a consolidation artefact of a
  renaming, so only one destination is modelled (`ipssDestination`).
* Art. 22 (foreign tickets, minimum 200 000$00) has a minimum 40 × that of art. 23 n.º 1 (organising an illegal
  contest, 5 000$00) — `art22_min_exceeds_art23_min`; a policy asymmetry, both frames reach the triple of the value.
* Art. 17-A n.º 4 creates cliffs at 5 000 and 100 000 contos (`bingo_cliff_5000`, `bingo_cliff_100000`).

## Left out
* Composition of the júri de reclamações (DL 43777 art. 10) and the regulations' contents; art. 17-D (cited in
  17-B) is not read here.
-/

namespace Law.Acts.DL_84_1985.P007

open Law

/-! ### Art. 10 — appeal period -/

/-- Source: DL 84/1985 [decreto] art. 10 (vigor 1900-01-01). The regulation's appeal period is lawful only if ≤ 60 days. -/
def appealPeriodLawful (regDays : Nat) : Bool := regDays ≤ 60

/-- Source: DL 84/1985 [decreto] art. 10 (vigor 1900-01-01). An appeal by a contestant who deems himself harmed is timely if filed within the regulation's period counted from the contest date. -/
def appealTimely (harmed : Bool) (contest filed : Date) (regDays : Nat) : Bool :=
  harmed && decide (filed ≤ contest.addDays regDays)

/-! ### Art. 13 — lapse of prizes -/

/-- Source: DL 84/1985 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Default lapse period: 90 days from the contest. -/
def prizeLapseDays : Nat := 90

/-- Source: DL 84/1985 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Effective period: 90 days, unless exceptional reasons justify a suspension/alteration under the regulation (`regAltered` = some new period). -/
def effectiveLapseDays (exceptionalReasons : Bool) (regAltered : Option Nat) : Nat :=
  match exceptionalReasons, regAltered with
  | true, some d => d
  | _, _ => prizeLapseDays

/-- Source: DL 84/1985 [decreto] art. 13 n.º 1 (vigor 1900-01-01). A prize may still be claimed iff the claim date is within the effective period; otherwise its amount goes to the art. 16 distribution. -/
def prizeClaimable (contest claim : Date) (exceptionalReasons : Bool) (regAltered : Option Nat) : Bool :=
  decide (claim ≤ contest.addDays (effectiveLapseDays exceptionalReasons regAltered))

/-- Without exceptional reasons, the regulation's alteration has no effect. -/
theorem lapse_alteration_needs_exceptional_reasons (r : Option Nat) :
    effectiveLapseDays false r = 90 := by
  cases r <;> rfl

/-- The lapse period (90) is longer than the maximum lawful appeal period (60, art. 10): a prize awarded on appeal
at the end of the appeal period can still be claimed for at least 30 days. -/
theorem lapse_exceeds_max_appeal : prizeLapseDays - 60 = 30 := rfl

/-! ### Art. 14 — revenue and prize share -/

/-- Source: DL 84/1985 [decreto] art. 14 n.º 1 (vigor 2021-09-07). Contest revenue: admitted bets plus annulled bets without restitution. -/
def contestRevenue (admitted annulledNoRefund : Cents) : Cents := admitted + annulledNoRefund

/-- Source: DL 84/1985 [decreto] art. 14 n.º 2 (vigor 2021-09-07). The regulation's prize share must be between 45 % and 65 % of the revenue. -/
def prizeShareLawful (r : Rate) : Bool := 45000 ≤ r && r ≤ 65000

/-- Source: DL 84/1985 [decreto] art. 14 n.º 2 (vigor 2021-09-07). Amount allocated to prizes (exact, 10⁻⁵ cent). -/
def prizePool (revenue : Cents) (r : Rate) : Int := scaled revenue r

/-! ### Art. 15 — funds -/

/-- Source: DL 84/1985 [decreto] art. 15 n.º 1 (vigor 2021-09-07). Claims funds: 0,5 % deduction. -/
def claimsFundRate : Rate := 500
/-- Source: DL 84/1985 [decreto] art. 15 n.º 1 (vigor 2021-09-07). Claims-fund cap, totobola: 74 820 €. -/
def claimsFundCapTotobola : Cents := 7482000
/-- Source: DL 84/1985 [decreto] art. 15 n.º 1 (vigor 2021-09-07). Claims-fund cap, totoloto: 423 978 €. -/
def claimsFundCapTotoloto : Cents := 42397800
/-- Source: DL 84/1985 [decreto] art. 15 n.º 2 (vigor 2021-09-07). Restructuring fund rate: totobola 1 %. -/
def restructRateTotobola : Rate := 1000
/-- Source: DL 84/1985 [decreto] art. 15 n.º 2 (vigor 2021-09-07). Restructuring fund rate: totoloto 2 %. -/
def restructRateTotoloto : Rate := 2000
/-- Source: DL 84/1985 [decreto] art. 15 n.º 2 (vigor 2021-09-07). Restructuring fund cap, totobola: 748 197 €. -/
def restructCapTotobola : Cents := 74819700
/-- Source: DL 84/1985 [decreto] art. 15 n.º 2 (vigor 2021-09-07). Restructuring fund cap, totoloto: 24 939 895 €. -/
def restructCapTotoloto : Cents := 2493989500

/-- Source: DL 84/1985 [decreto] art. 15 n.º 1 (vigor 2021-09-07). Deduction from one contest's revenue for a fund with balance `bal` and cap `cap` ("até perfazer os montantes máximos"), in 10⁻⁵ cent units. -/
def fundDeduction (revenue : Cents) (r : Rate) (bal cap : Cents) : Int :=
  max 0 (min (scaled revenue r) ((cap - bal) * 100000))

/-- Source: DL 84/1985 [decreto] art. 15 n.º 4 (vigor 2021-09-07). Fund income: (part accruing to the fund up to the cap, excess that becomes exploitation revenue). -/
def fundIncomeSplit (income bal cap : Cents) : Cents × Cents :=
  let acc := max 0 (min income (cap - bal))
  (acc, income - acc)

/-- A deduction never takes a fund past its cap. -/
theorem fundDeduction_le_room (revenue : Cents) (r : Rate) (bal cap : Cents) (h : bal ≤ cap) :
    fundDeduction revenue r bal cap ≤ (cap - bal) * 100000 := by
  unfold fundDeduction
  generalize scaled revenue r = x
  simp only [Cents] at *
  simp only [Int.max_def, Int.min_def]
  split <;> split <;> omega

/-- A full fund receives nothing more. -/
theorem fundDeduction_full (revenue : Cents) (r : Rate) (cap : Cents) :
    fundDeduction revenue r cap cap = 0 := by
  unfold fundDeduction
  generalize scaled revenue r = x
  simp only [Cents] at *
  simp only [Int.max_def, Int.min_def]
  split <;> split <;> omega

/-- Income split conserves the total. -/
theorem fundIncomeSplit_sum (income bal cap : Cents) :
    (fundIncomeSplit income bal cap).1 + (fundIncomeSplit income bal cap).2 = income := by
  simp only [fundIncomeSplit, Cents] at *
  simp only [Int.max_def, Int.min_def]
  split <;> split <;> omega

/-- Total deductions on totoloto revenue while no fund is full: 0,5 % + 2 % = 2,5 %; on totobola 1,5 %. -/
theorem totoloto_deductions_rate : claimsFundRate + restructRateTotoloto = 2500 := rfl

/-- With prize share at its maximum (65 %) and both funds still filling, 32,5 % of totoloto revenue remains. -/
theorem totoloto_margin_at_max_prize :
    100000 - 65000 - (claimsFundRate + restructRateTotoloto) = 32500 := rfl

/-! ### Art. 16 — exploitation results -/

/-- Source: DL 84/1985 [decreto] art. 16 n.º 2 b) (vigor 1997-10-01). Share of common expenses imputed to a contest, proportional to the yearly number of tickets moved (exact as a numerator over `totalTickets`). -/
def commonExpenseShareNum (common : Cents) (tickets : Nat) : Int := common * tickets

/-- Source: DL 84/1985 [decreto] art. 16 n.º 2 (vigor 1997-10-01). Exploitation result of a contest: revenue (art. 14 n.º 1) + fund income passing to exploitation − specific expenses − share of common expenses (rounded down). -/
def exploitationResult (revenue fundIncome specific common : Cents) (tickets totalTickets : Nat) : Int :=
  revenue + fundIncome - specific - (if totalTickets = 0 then 0 else commonExpenseShareNum common tickets / totalTickets)

/-- Beneficiaries named in art. 16 n.º 3, 4. -/
inductive Beneficiary
  | futebol | scml | deficientes | igfss | ipss | calamidade | bombeiros
  | fomentoDesporto | fundoCultural | inatel | policiamento
  deriving DecidableEq, Repr

open Beneficiary

/-- Source: DL 84/1985 [decreto] art. 16 n.º 3 (vigor 1997-10-01). Totobola distribution table (milli-percent). -/
def totobolaTable : List (Beneficiary × Rate) :=
  [(futebol, 50000), (scml, 21500), (deficientes, 7000), (igfss, 9500), (ipss, 8000),
   (calamidade, 2000), (bombeiros, 2000)]

/-- Source: DL 84/1985 [decreto] art. 16 n.º 4 (vigor 1997-10-01). Totoloto distribution table (milli-percent). -/
def totolotoTable : List (Beneficiary × Rate) :=
  [(scml, 21500), (deficientes, 12500), (ipss, 8000), (igfss, 30000), (fomentoDesporto, 16000),
   (fundoCultural, 4500), (inatel, 2500), (calamidade, 1500), (bombeiros, 2000), (policiamento, 1500)]

/-- Rate of a beneficiary in a table (0 if absent). -/
def rateOf (t : List (Beneficiary × Rate)) (b : Beneficiary) : Rate :=
  (t.find? (·.1 == b)).elim 0 (·.2)

/-- Source: DL 84/1985 [decreto] art. 16 n.º 1 (vigor 1997-10-01). Amount distributed to a beneficiary (exact, 10⁻⁵ cent). -/
def distribute (t : List (Beneficiary × Rate)) (result : Cents) (b : Beneficiary) : Int :=
  scaled result (rateOf t b)

/-- Both tables distribute exactly 100 % of the result. -/
theorem totobola_sums_100 : (totobolaTable.map (·.2)).foldl (· + ·) 0 = 100000 := by decide
theorem totoloto_sums_100 : (totolotoTable.map (·.2)).foldl (· + ·) 0 = 100000 := by decide

/-- Each table names each beneficiary at most once. -/
theorem tables_nodup :
    (totobolaTable.map (·.1)).Nodup ∧ (totolotoTable.map (·.1)).Nodup := by decide

/-! ### Art. 17 — second-level distribution -/

/-- Source: DL 84/1985 [decreto] art. 17 n.º 1 (vigor 2002-12-28). Disability share split: 40 % Segurança Social e Trabalho, 60 % Saúde. -/
def disabilitySplit : Rate × Rate := (40000, 60000)

/-- Source: DL 84/1985 [decreto] art. 17 n.º 3 (vigor 2002-12-28). Totoloto sport share split: INDesporto 85 %, Ministério da Educação 10 %, IDRAM 2,5 %, FRFD Açores 2,5 %. -/
def sportSplit : List (String × Rate) :=
  [("INDesporto", 85000), ("MinEducacao", 10000), ("IDRAM", 2500), ("FRFD", 2500)]

/-- Source: DL 84/1985 [decreto] art. 17 n.º 2 (vigor 2002-12-28). IGFSS shares (16 n.º 3 d), 4 d)) cover part of social-action expenses; art. 17 n.º 5 (vigor 2002-12-28) IPSS shares (16 n.º 3 e), 4 c)) go to the social-security ministry for misericórdias and IPSS; art. 17 n.º 7 (vigor 2002-12-28) calamity shares (16 n.º 3 f), 4 h)) go to the Serviço Nacional de Protecção Civil. -/
def ipssDestination : Beneficiary → Option String
  | igfss => some "IGFSS: acção social"
  | ipss => some "Ministério (segurança social): misericórdias e IPSS"
  | calamidade => some "Serviço Nacional de Protecção Civil"
  | _ => none

theorem disabilitySplit_100 : disabilitySplit.1 + disabilitySplit.2 = 100000 := rfl
theorem sportSplit_100 : (sportSplit.map (·.2)).foldl (· + ·) 0 = 100000 := by decide

/-- Effective shares of the totoloto result: Saúde gets 7,5 % (60 % of 12,5 %), INDesporto 13,6 % (85 % of 16 %)
(in 10⁻⁵ percent units). -/
theorem totoloto_effective_shares :
    rateOf totolotoTable deficientes * disabilitySplit.2 = 7500 * 100000 ∧
    rateOf totolotoTable fomentoDesporto * 85000 = 13600 * 100000 := by decide

/-! ### Art. 17-A — football share -/

/-- Source: DL 84/1985 [decreto] art. 17-A n.º 2 (vigor 1990-12-02). Split of the football share: four national divisions and the federation, 20 % each. -/
def footballSplit : List (String × Rate) :=
  [("I Divisão", 20000), ("II Divisão de Honra", 20000), ("II Divisão B", 20000),
   ("III Divisão", 20000), ("Federação", 20000)]

theorem footballSplit_100 : (footballSplit.map (·.2)).foldl (· + ·) 0 = 100000 := by decide

/-- Club status for the in-division split. -/
inductive ClubStatus | nonConcessionaire | concessionaire | bigConcessionaire
  deriving DecidableEq, Repr

/-- Source: DL 84/1985 [decreto] art. 17-A n.º 4 (vigor 1990-12-02). Classification by bingo concession and net bingo revenue of the previous year (contos): > 100 000 → big; < 5 000 → treated as non-concessionaire. -/
def classify (bingoConcessionaire : Bool) (netBingoContos : Nat) : ClubStatus :=
  if !bingoConcessionaire then .nonConcessionaire
  else if netBingoContos > 100000 then .bigConcessionaire
  else if netBingoContos < 5000 then .nonConcessionaire
  else .concessionaire

/-- Source: DL 84/1985 [decreto] art. 17-A n.º 3 (vigor 1990-12-02). Relative weights: concessionaire gets 1/3 of a non-concessionaire; big concessionaire (n.º 4) half of a concessionaire. -/
def weight : ClubStatus → Nat
  | .nonConcessionaire => 6
  | .concessionaire => 2
  | .bigConcessionaire => 1

/-- Source: DL 84/1985 [decreto] art. 17-A n.º 5 (vigor 1990-12-02). For the III Divisão, travel costs of the island series are paid first; only the remainder is split among clubs. -/
def divisionDistributable (divisionAmount travelCosts : Cents) (isIIIDivisao : Bool) : Cents :=
  if isIIIDivisao then max 0 (divisionAmount - travelCosts) else divisionAmount

/-- Source: DL 84/1985 [decreto] art. 17-A n.º 3 (vigor 1990-12-02). A club's share of the distributable amount, rounded down, given the statuses of all clubs of the division. -/
def clubShare (distributable : Cents) (clubs : List ClubStatus) (c : ClubStatus) : Int :=
  let tw := (clubs.map weight).foldl (· + ·) (0 : Nat)
  if tw = 0 then 0 else distributable * (weight c : Int) / (tw : Int)

/-- A big concessionaire gets exactly 1/6 of a non-concessionaire's share (weights). -/
theorem big_is_sixth : weight .nonConcessionaire = 6 * weight .bigConcessionaire := rfl

/-- Cliff at 5 000 contos: a concessionaire with 4 999 contos weighs 3 × one with 5 000. -/
theorem bingo_cliff_5000 :
    weight (classify true 4999) = 3 * weight (classify true 5000) := by decide

/-- Cliff at 100 000 contos: 1 conto more halves the weight. -/
theorem bingo_cliff_100000 :
    weight (classify true 100000) = 2 * weight (classify true 100001) := by decide

/-- Non-monotonicity in bingo revenue: earning more never increases the weight, and crossing a threshold strictly
decreases it. -/
theorem weight_antitone (a b : Nat) (h : a ≤ b) :
    weight (classify true b) ≤ weight (classify true a) := by
  unfold classify weight
  by_cases h1 : b > 100000 <;> by_cases h2 : a > 100000 <;> by_cases h3 : b < 5000 <;>
    by_cases h4 : a < 5000 <;> simp [h1, h2, h3, h4] <;> omega

/-! ### Art. 17-B — island travel reserve -/

/-- Source: DL 84/1985 [decreto] art. 17-B (vigor 1997-10-01). The INDesporto may reserve at most 10 % of its art. 17 n.º 3 a) amount for air travel between mainland and islands; the unused part is its general revenue. -/
def travelReserveLawful (indesportoAmount reserve : Cents) : Bool :=
  0 ≤ reserve && reserve * 10 ≤ indesportoAmount

/-- Maximum island-travel reserve as a share of the totoloto result: 10 % × 85 % × 16 % = 1,36 % (10⁻¹⁰ percent units). -/
theorem travel_reserve_max_share :
    10000 * 85000 * rateOf totolotoTable fomentoDesporto = 1360 * 100000 * 100000 := by decide

/-! ### Art. 22, 23 — coimas (escudos) -/

/-- A coima frame (min, max) in escudos. -/
structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DL 84/1985 [decreto] art. 22 (vigor 1900-01-01). Foreign mutual-bet tickets: ≥ 200 000$00, ≤ triple of the presumed value of the operations when higher. -/
def frame22 (presumedValue : Nat) : Frame := ⟨200000, max 200000 (3 * presumedValue)⟩

/-- Source: DL 84/1985 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Breach of the exclusive (n.º 1): ≥ 5 000$00, ≤ triple of the presumed global revenue when higher; both doubled on recidivism. -/
def frame23_1 (presumedRevenue : Nat) (recidivist : Bool) : Frame :=
  let f : Nat := if recidivist then 2 else 1
  ⟨f * 5000, f * max 5000 (3 * presumedRevenue)⟩

/-- Source: DL 84/1985 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Participation (n.º 2): ≥ 1 000$00, ≤ the stake when higher. -/
def frame23_2 (stake : Nat) : Frame := ⟨1000, max 1000 stake⟩

/-- Source: DL 84/1985 [decreto] art. 23 n.º 5 (vigor 1900-01-01). Accessory forfeiture (in whole or part) of goods/values used, including prize money, available only for the n.º 1 and n.º 2 offences and at the authority's discretion. -/
def forfeitureAvailable (offence : Nat) (authorityDecides : Bool) : Bool :=
  (offence == 1 || offence == 2) && authorityDecides

/-- Source: DL 84/1985 [decreto] art. 23 n.º 6 (vigor 1900-01-01). Competent authority: the SCML board for mutual bets; proceeds of coimas and forfeited goods go to the net exploitation product. -/
def competentAuthority : String := "Mesa da SCML para a gerência das apostas mútuas"

/-- All frames are well-formed (lo ≤ hi). -/
theorem frames_wellformed (v : Nat) (r : Bool) :
    (frame22 v).lo ≤ (frame22 v).hi ∧ (frame23_1 v r).lo ≤ (frame23_1 v r).hi ∧
    (frame23_2 v).lo ≤ (frame23_2 v).hi := by
  refine ⟨?_, ?_, ?_⟩
  · show 200000 ≤ max 200000 (3 * v); omega
  · cases r
    · show 1 * 5000 ≤ 1 * max 5000 (3 * v); omega
    · show 2 * 5000 ≤ 2 * max 5000 (3 * v); omega
  · show 1000 ≤ max 1000 v; omega

/-- Selling foreign tickets carries a minimum 40 × that of running an illegal domestic contest. -/
theorem art22_min_exceeds_art23_min (v w : Nat) : (frame22 v).lo = 40 * (frame23_1 w false).lo := by
  simp [frame22, frame23_1]

/-- For stakes up to 1 000$00 the participation coima is fixed at exactly 1 000$00. -/
theorem small_stake_fixed (s : Nat) (h : s ≤ 1000) : frame23_2 s = ⟨1000, 1000⟩ := by
  unfold frame23_2
  simp [h]

/-- Recidivism doubles the maximum as well as the minimum. -/
theorem recidivism_doubles (v : Nat) :
    (frame23_1 v true).hi = 2 * (frame23_1 v false).hi ∧
    (frame23_1 v true).lo = 2 * (frame23_1 v false).lo := by
  simp [frame23_1]

end Law.Acts.DL_84_1985.P007
