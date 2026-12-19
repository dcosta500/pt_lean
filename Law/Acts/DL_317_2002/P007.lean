import Law.Common

/-!
# DL 317/2002 [anexo] — Totobola / Totoloto regime (Santa Casa da Misericórdia de Lisboa), batch 007

## Articles formalized (all, [anexo])
10 (appeal against prize award: regulation period ≤ 60 days from the contest),
13 (prize right lapses 90 days after the contest; regulation may suspend/alter for exceptional reasons;
lapsed amounts follow art. 16), 14 (contest revenue; prize pool between 45 % and 55 %),
15 (claims funds 0,5 %, restructuring funds 1 % / 2 %, each up to a ceiling; fund income accrues up to
the ceiling, then becomes operating revenue), 16 (operating result; Totobola and Totoloto distribution tables),
17 (second-level splits: 40/60, 85/10/2,5/2,5, destinations of the other shares),
17-A (football share: 5 × 20 %; per-club split with bingo-concessionaire weights 1/3 and 1/6),
17-B (INDesporto reserves up to 10 % of its share for air travel; unused reserve is general revenue),
22 (coima for foreign pool tickets), 23 (coimas for breach of the exclusive regime; reincidence doubles).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentage shares kept exact with `Law.scaled`
  (units of 10⁻⁵ cent). Per-club shares in art. 17-A use floor division (the text does not round).
* Coima frames "não inferior a X nem superior ao triplo de V, quando mais elevado do que aquele limite":
  maximum = max(X, 3·V), so when 3·V ≤ X the frame collapses to the single value X.
* Art. 10 "não deverão exceder 60 dias": a constraint on the regulation (`appealPeriodValid`); the appeal is
  timely against the regulation's own period. `appeal_within_60` shows that a valid regulation never lets an
  appeal run past day 60.
* Art. 13 n.º 2: the exceptional suspension/alteration is an `Option Nat` override, only used when the
  judgment input `exceptionalReasons` holds.
* Art. 15 n.º 2 / 3: the 1 % and 2 % funds are fed by the revenue of both games ("das receitas dos concursos
  referidos"); the n.º 1 claims funds are fed game by game ("respectivamente"). Permitted uses (n.º 3) are
  not decidable and are left out.
* Art. 17-A n.º 3-4: weights in sixths — non-concessionaire 6, concessionaire 2 (one third),
  high-revenue concessionaire 1 (half of a concessionaire); a concessionaire with revenue below the lower
  threshold counts as non-concessionaire. Revenue exactly at either threshold keeps the ordinary
  concessionaire weight (strict "superiores" / "inferiores").

## Notes (not findings)
* Art. 16 n.º 2 a) cites "a parte final do n.º 3 do artigo 15.º" for fund income; the income rule is in
  art. 15 n.º 4, which itself sends overflow to operating revenue, so the slip changes nothing.
* Amounts as they appear in the DB: art. 15 ceilings 74819550 €, 423977450 €, 748195500 €, 24939850 €;
  art. 17-A n.º 4 thresholds 49879700 € and 24939,85 €. Several look like euro conversions that lost a decimal
  comma (the art. 17-A pair would then be 2:1); we encode the DB values literally. Possible DB artefact.
* Distribution tables add up to exactly 100 % (`totobola_sums_to_100`, `totoloto_sums_to_100`,
  `sport_split_sums_to_100`, `football_split_sums_to_100`, `disability_split_sums_to_100`).
* Art. 22 vs art. 23 n.º 3: selling foreign pool tickets has a floor of 997,59 €, organising an illegal
  domestic pool only 24,94 €, about 40 times less (`foreign_floor_exceeds_illegal_organiser_floor`): a policy choice, noted.
* Art. 23 n.º 4: a participant staking less than 4,99 € still faces a 4,99 € coima (frame collapses).
* Art. 17-B "sem prejuízo do disposto no artigo 17.º-D" and the art. 1 exclusive regime referred to by
  art. 23 are not read here; breach of the exclusive is a Bool input.

## Findings
None.

## Left out
Art. 15 n.º 3 (permitted uses of the restructuring funds), art. 17 n.º 4 earmarking amount (left to the
regional bodies, Bool), art. 17 n.º 5 / 6 portaria criteria, art. 17-A n.º 5 regulation of the travel costs
(an input amount), art. 17-A n.º 6 and art. 23 n.º 6 (information duty, competence — recorded only).
-/

namespace Law.Acts.DL_317_2002.P007

open Law

/-! ## Art. 10 — appeal against the award of prizes -/

/-- Source: DL 317/2002 [anexo] art. 10 (vigor 1900-01-01). The regulation's appeal period must not exceed 60 days
from the contest date. -/
def appealPeriodValid (regDays : Nat) : Bool := regDays ≤ 60

/-- Source: DL 317/2002 [anexo] art. 10 (vigor 1900-01-01). An appeal to the júri de reclamações by a competitor who
deems himself prejudiced is timely if lodged within the regulation's period counted from the contest date. -/
def appealTimely (prejudiced : Bool) (contest appeal : Date) (regDays : Nat) : Bool :=
  prejudiced && decide (contest ≤ appeal) && decide (appeal.toDays ≤ contest.toDays + regDays)

theorem appeal_within_60 (p : Bool) (c a : Date) (r : Nat)
    (hv : appealPeriodValid r = true) (ht : appealTimely p c a r = true) :
    a.toDays ≤ c.toDays + 60 := by
  simp [appealPeriodValid, appealTimely] at hv ht
  omega

/-! ## Art. 13 — lapse of the right to prizes -/

/-- Source: DL 317/2002 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Days after the contest during which a prize may be
claimed: 90, unless (n.º 2) exceptional reasons justify a suspension/alteration under the general regulation. -/
def prizeClaimDays (exceptionalReasons : Bool) (regOverride : Option Nat) : Nat :=
  if exceptionalReasons then regOverride.getD 90 else 90

/-- Source: DL 317/2002 [anexo] art. 13 n.º 1 (vigor 1900-01-01). The prize right has lapsed on `day`. -/
def prizeLapsed (contest day : Date) (exceptionalReasons : Bool) (regOverride : Option Nat) : Bool :=
  decide (day.toDays > contest.toDays + prizeClaimDays exceptionalReasons regOverride)

theorem no_override_without_exceptional (o : Option Nat) : prizeClaimDays false o = 90 := rfl

/-! ## Art. 14 — revenue and prize pool -/

/-- Source: DL 317/2002 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Contest revenue = admitted stakes + annulled
stakes not refunded. -/
def contestRevenue (admitted annulledNoRefund : Cents) : Cents := admitted + annulledNoRefund

/-- Source: DL 317/2002 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The prize-pool percentage fixed by the regulation
must lie in [45 %, 55 %]. -/
def prizeRateValid (r : Rate) : Bool := 45000 ≤ r && r ≤ 55000

/-- Source: DL 317/2002 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Prize pool (10⁻⁵ cent) for a valid rate. -/
def prizePool (revenue : Cents) (r : Rate) : Option Int :=
  if prizeRateValid r then some (scaled revenue r) else none

theorem prizePool_bounds (rev : Cents) (r : Rate) (h0 : 0 ≤ rev) (p : Int)
    (h : prizePool rev r = some p) : rev * 45000 ≤ p ∧ p ≤ rev * 55000 := by
  unfold prizePool prizeRateValid scaled at h
  split at h
  · rename_i hv
    simp at hv h
    subst h
    exact ⟨Int.mul_le_mul_of_nonneg_left hv.1 h0, Int.mul_le_mul_of_nonneg_left hv.2 h0⟩
  · cases h

/-! ## Art. 15 — funds -/

inductive Fund | claimsTotobola | claimsTotoloto | restructuring1 | restructuring2
  deriving DecidableEq, Repr

/-- Source: DL 317/2002 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Deduction rates: 0,5 % for each claims fund;
(n.º 2) 1 % and 2 % for the two restructuring/investment funds. -/
def fundRate : Fund → Rate
  | .claimsTotobola => 500 | .claimsTotoloto => 500
  | .restructuring1 => 1000 | .restructuring2 => 2000

/-- Source: DL 317/2002 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Ceilings in cents, as in the DB text
(n.º 1: 74819550 € and 423977450 €; n.º 2: 748195500 € and 24939850 €). -/
def fundCap : Fund → Cents
  | .claimsTotobola => 7481955000 | .claimsTotoloto => 42397745000
  | .restructuring1 => 74819550000 | .restructuring2 => 2493985000

/-- Source: DL 317/2002 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Deduction from the relevant revenue
(10⁻⁵ cent): the rate, but never beyond what is missing to reach the ceiling. -/
def fundDeduction (f : Fund) (revenue balance : Cents) : Int :=
  max 0 (min (scaled revenue (fundRate f)) ((fundCap f - balance) * 100000))

theorem fundDeduction_le_rate (f : Fund) (rev bal : Cents) (h : 0 ≤ rev) :
    fundDeduction f rev bal ≤ rev * fundRate f := by
  unfold fundDeduction scaled
  have : 0 ≤ rev * fundRate f := Int.mul_nonneg h (by cases f <;> decide)
  exact Int.max_le.mpr ⟨this, Int.min_le_left _ _⟩

theorem fundDeduction_full_stops (f : Fund) (rev bal : Cents) (h : fundCap f ≤ bal) :
    fundDeduction f rev bal = 0 := by
  unfold fundDeduction
  simp only [Cents] at *
  have : (fundCap f - bal) * 100000 ≤ 0 := Int.mul_nonpos_of_nonpos_of_nonneg (by omega) (by decide)
  exact Int.max_eq_left (Int.le_trans (Int.min_le_right _ _) this)

/-- Source: DL 317/2002 [anexo] art. 15 n.º 4 (vigor 1900-01-01). Fund income accrues to the fund up to its
ceiling; the overflow becomes operating revenue. Returns (new balance, overflow). -/
def accrueIncome (f : Fund) (balance income : Cents) : Cents × Cents :=
  let s := balance + income
  if s ≤ fundCap f then (s, 0) else (fundCap f, s - fundCap f)

theorem accrueIncome_conserves (f : Fund) (b i : Cents) :
    (accrueIncome f b i).1 + (accrueIncome f b i).2 = b + i := by
  simp only [accrueIncome]; split <;> simp; rw [Int.add_comm]; exact Int.sub_add_cancel _ _

/-! ## Art. 16 — operating result and its distribution -/

/-- Source: DL 317/2002 [anexo] art. 16 n.º 2 a) (vigor 1900-01-01). Operating revenue = contest revenue + fund
income passed on (art. 15 n.º 4 overflow). -/
def operatingRevenue (contestRev fundOverflow : Cents) : Cents := contestRev + fundOverflow

/-- Source: DL 317/2002 [anexo] art. 16 n.º 2 b) (vigor 1900-01-01). Operating expenses of one game = its specific
expenses + common expenses pro rata the annual number of betting tickets (floor). -/
def operatingExpenses (specific common : Nat) (tickets totalTickets : Nat) : Nat :=
  specific + common * tickets / totalTickets

theorem common_share_le (sp c t T : Nat) (h : t ≤ T) :
    operatingExpenses sp c t T ≤ sp + c := by
  unfold operatingExpenses
  have : c * t / T ≤ c := by
    rcases Nat.eq_zero_or_pos T with hT | hT
    · simp [hT]
    · exact (Nat.div_le_iff_le_mul_add_pred hT).2
        (Nat.le_trans (Nat.mul_le_mul_left c h) (by rw [Nat.mul_comm c T]; exact Nat.le_add_right _ _))
  omega

/-- Source: DL 317/2002 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Operating result = revenue − expenses. -/
def operatingResult (revenue expenses : Cents) : Cents := revenue - expenses

inductive Recipient
  | football | scml | disability | igfss | ipss | calamity | firefighters
  | sportPromotion | culturalFund | inatel | sportPolicing
  deriving DecidableEq, Repr

inductive Game | totobola | totoloto
  deriving DecidableEq, Repr

/-- Source: DL 317/2002 [anexo] art. 16 n.º 3 (vigor 1900-01-01). Totobola distribution: 50 / 21,5 / 7 / 9,5 / 8 / 2 / 2 %. -/
def totobolaPct : Recipient → Rate
  | .football => 50000 | .scml => 21500 | .disability => 7000 | .igfss => 9500
  | .ipss => 8000 | .calamity => 2000 | .firefighters => 2000
  | _ => 0

/-- Source: DL 317/2002 [anexo] art. 16 n.º 4 (vigor 1900-01-01). Totoloto distribution:
21,5 / 12,5 / 8 / 30 / 16 / 4,5 / 2,5 / 1,5 / 2 / 1,5 %. -/
def totolotoPct : Recipient → Rate
  | .scml => 21500 | .disability => 12500 | .ipss => 8000 | .igfss => 30000
  | .sportPromotion => 16000 | .culturalFund => 4500 | .inatel => 2500
  | .calamity => 1500 | .firefighters => 2000 | .sportPolicing => 1500
  | .football => 0

def allRecipients : List Recipient :=
  [.football, .scml, .disability, .igfss, .ipss, .calamity, .firefighters,
   .sportPromotion, .culturalFund, .inatel, .sportPolicing]

def pct : Game → Recipient → Rate
  | .totobola => totobolaPct | .totoloto => totolotoPct

/-- Source: DL 317/2002 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Share of the operating result of a game going to a
recipient (10⁻⁵ cent). Also used for lapsed prizes (art. 13 n.º 1). -/
def distribute (g : Game) (result : Cents) (r : Recipient) : Int := scaled result (pct g r)

theorem totobola_sums_to_100 : (allRecipients.map totobolaPct).foldl (· + ·) 0 = 100000 := by decide
theorem totoloto_sums_to_100 : (allRecipients.map totolotoPct).foldl (· + ·) 0 = 100000 := by decide

/-- The disability share is larger in the Totoloto than in the Totobola, while the SCML share is equal. -/
theorem disability_and_scml : totolotoPct .disability > totobolaPct .disability ∧
    totolotoPct .scml = totobolaPct .scml := by decide

/-! ## Art. 17 — second-level splits and destinations -/

inductive Body
  | ministrySocialSecurity | ministryHealth | igfss | ind | ministryEducation | idram | frfd
  | ministryInternalAdmin | civilProtection
  deriving DecidableEq, Repr

/-- Source: DL 317/2002 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Disability share (art. 16 n.º 3 c), n.º 4 b)):
40 % Social Security and Labour, 60 % Health. -/
def disabilitySplit : Body → Rate
  | .ministrySocialSecurity => 40000 | .ministryHealth => 60000 | _ => 0

/-- Source: DL 317/2002 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Totoloto sport-promotion share (art. 16 n.º 4 e)):
IND 85 %, Education 10 %, IDRAM 2,5 %, FRFD 2,5 %. -/
def sportSplit : Body → Rate
  | .ind => 85000 | .ministryEducation => 10000 | .idram => 2500 | .frfd => 2500 | _ => 0

/-- Source: DL 317/2002 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Single-body destinations: IGFSS share to IGFSS (social
action), (n.º 5) firefighters to Internal Administration, (n.º 6) IPSS to Social Security and Labour, (n.º 7)
calamity to the Civil Protection service. -/
def singleDestination : Recipient → Option Body
  | .igfss => some .igfss
  | .firefighters => some .ministryInternalAdmin
  | .ipss => some .ministrySocialSecurity
  | .calamity => some .civilProtection
  | _ => none

/-- Source: DL 317/2002 [anexo] art. 17 n.º 4 (vigor 1900-01-01). IDRAM / FRFD amounts are paid directly and must
earmark an amount for school sport (the amount is left to them: Bool input). -/
def regionalAllocationCompliant (b : Body) (earmarksSchoolSport : Bool) : Bool :=
  match b with
  | .idram | .frfd => earmarksSchoolSport
  | _ => true

def allBodies : List Body :=
  [.ministrySocialSecurity, .ministryHealth, .igfss, .ind, .ministryEducation, .idram, .frfd,
   .ministryInternalAdmin, .civilProtection]

theorem disability_split_sums_to_100 : (allBodies.map disabilitySplit).foldl (· + ·) 0 = 100000 := by decide
theorem sport_split_sums_to_100 : (allBodies.map sportSplit).foldl (· + ·) 0 = 100000 := by decide

/-- IND's effective share of Totoloto operating results: 85 % of 16 % = 13,6 % (in 10⁻⁸ units). -/
theorem ind_effective_share : totolotoPct .sportPromotion * sportSplit .ind = 13600 * 100000 := by decide

/-! ## Art. 17-A — football share -/

inductive Division | first | secondHonour | secondB | third
  deriving DecidableEq, Repr

/-- Source: DL 317/2002 [anexo] art. 17-A n.º 2 (vigor 1900-01-01). 20 % to each of the four national divisions and
20 % to the football federation (`none`). -/
def footballSplit : Option Division → Rate := fun _ => 20000

theorem football_split_sums_to_100 :
    ([none, some .first, some .secondHonour, some .secondB, some .third].map footballSplit).foldl (· + ·) 0
      = 100000 := by decide

inductive ClubClass | nonConcessionaire | concessionaire | highRevenueConcessionaire
  deriving DecidableEq, Repr

/-- Source: DL 317/2002 [anexo] art. 17-A n.º 4 (vigor 1900-01-01). Class of a club from its bingo concession and the
previous year's net bingo revenue: > 49879700 € halves the concessionaire share; < 24939,85 € counts as
non-concessionaire. -/
def classify (isConcessionaire : Bool) (netBingoRevenue : Cents) : ClubClass :=
  if !isConcessionaire then .nonConcessionaire
  else if netBingoRevenue > 4987970000 then .highRevenueConcessionaire
  else if netBingoRevenue < 2493985 then .nonConcessionaire
  else .concessionaire

/-- Source: DL 317/2002 [anexo] art. 17-A n.º 3 (vigor 1900-01-01). Weights in sixths: a concessionaire receives one
third of a non-concessionaire; (n.º 4) a high-revenue concessionaire half of a concessionaire. -/
def weight : ClubClass → Nat
  | .nonConcessionaire => 6 | .concessionaire => 2 | .highRevenueConcessionaire => 1

/-- Source: DL 317/2002 [anexo] art. 17-A n.º 5 (vigor 1900-01-01). Amount of a division to be shared among its clubs:
for the III division, after the extra travel costs of the series with the autonomous regions. -/
def divisionPot (d : Division) (divisionAmount travelCosts : Nat) : Nat :=
  if d = .third then divisionAmount - travelCosts else divisionAmount

/-- Source: DL 317/2002 [anexo] art. 17-A n.º 3 (vigor 1900-01-01). Share of one club (floor) given the classes of all
clubs in the division. -/
def clubShare (pot : Nat) (clubs : List ClubClass) (c : ClubClass) : Nat :=
  pot * weight c / (clubs.map weight).foldl (· + ·) 0

theorem weights_ratio : weight .concessionaire * 3 = weight .nonConcessionaire ∧
    weight .highRevenueConcessionaire * 2 = weight .concessionaire := by decide

theorem share_monotone (pot : Nat) (cl : List ClubClass) :
    clubShare pot cl .highRevenueConcessionaire ≤ clubShare pot cl .concessionaire ∧
    clubShare pot cl .concessionaire ≤ clubShare pot cl .nonConcessionaire := by
  unfold clubShare weight
  exact ⟨Nat.div_le_div_right (Nat.mul_le_mul_left pot (by decide)),
         Nat.div_le_div_right (Nat.mul_le_mul_left pot (by decide))⟩

/-- Revenue exactly at a threshold keeps the ordinary concessionaire class. -/
theorem thresholds_inclusive :
    classify true 4987970000 = .concessionaire ∧ classify true 2493985 = .concessionaire := by decide

/-- A concessionaire just below the lower threshold receives three times what one just above it receives. -/
theorem low_threshold_cliff :
    weight (classify true 2493984) = 3 * weight (classify true 2493985) := by decide

/-! ## Art. 17-B — air-travel reserve of INDesporto -/

/-- Source: DL 317/2002 [anexo] art. 17-B (vigor 1900-01-01). INDesporto may reserve up to 10 % of its art. 17 n.º 3 a)
amount for air travel between the mainland and the autonomous regions. -/
def reserveValid (indAmount reserve : Nat) : Bool := reserve * 100 ≤ indAmount * 10

/-- Source: DL 317/2002 [anexo] art. 17-B (vigor 1900-01-01). The unused part of the reserve becomes general revenue
of INDesporto. -/
def reserveRemainder (reserve spent : Nat) : Nat := reserve - spent

/-! ## Art. 22 / 23 — coimas -/

structure Frame where
  min : Cents
  max : Cents
  deriving Repr, DecidableEq

/-- Source: DL 317/2002 [anexo] art. 22 (vigor 1900-01-01). Introduction, sale, distribution or advertising of foreign
pool tickets: from 997,59 € to three times the presumed value of the operations, when higher. -/
def foreignTicketsFrame (presumedValue : Cents) : Frame :=
  ⟨99759, max 99759 (3 * presumedValue)⟩

/-- Source: DL 317/2002 [anexo] art. 23 n.º 3 (vigor 1900-01-01). Promotion/organisation/exploitation (n.º 1) in breach
of the exclusive: from 24,94 € to three times the presumed global revenue, when higher; doubled on reincidence. -/
def illegalOrganiserFrame (presumedRevenue : Cents) (reincidence : Bool) : Frame :=
  let f : Int := if reincidence then 2 else 1
  ⟨f * 2494, f * max 2494 (3 * presumedRevenue)⟩

/-- Source: DL 317/2002 [anexo] art. 23 n.º 4 (vigor 1900-01-01). Participation (n.º 2) in an illegal pool: from
4,99 € to the value of the stake, when higher. -/
def participantFrame (stake : Cents) : Frame := ⟨499, max 499 stake⟩

/-- Source: DL 317/2002 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Which frame applies, if any: breach of the art. 1
exclusive is an input; organisers (n.º 1) and participants (n.º 2). (n.º 5) Forfeiture of goods is an optional
accessory sanction for both; (n.º 6) the SCML mesa applies the sanctions. -/
def applicableFrame (breachesExclusive isOrganiser isParticipant reincidence : Bool)
    (presumedRevenue stake : Cents) : Option Frame :=
  if !breachesExclusive then none
  else if isOrganiser then some (illegalOrganiserFrame presumedRevenue reincidence)
  else if isParticipant then some (participantFrame stake)
  else none

def Frame.wellFormed (f : Frame) : Prop := f.min ≤ f.max

theorem frames_wellFormed (v r s : Cents) (b : Bool) :
    (foreignTicketsFrame v).wellFormed ∧ (illegalOrganiserFrame r b).wellFormed ∧
    (participantFrame s).wellFormed := by
  unfold foreignTicketsFrame illegalOrganiserFrame participantFrame Frame.wellFormed
  refine ⟨Int.le_max_left _ _, ?_, Int.le_max_left _ _⟩
  cases b
  · simp only [Bool.false_eq_true, if_false]
    exact Int.mul_le_mul_of_nonneg_left (Int.le_max_left _ _) (by decide)
  · simp only [if_true]
    exact Int.mul_le_mul_of_nonneg_left (Int.le_max_left _ _) (by decide)

theorem reincidence_doubles (r : Cents) :
    (illegalOrganiserFrame r true).min = 2 * (illegalOrganiserFrame r false).min ∧
    (illegalOrganiserFrame r true).max = 2 * (illegalOrganiserFrame r false).max := by
  simp [illegalOrganiserFrame]

/-- A small stake (below 4,99 €) collapses the participant frame to the floor. -/
theorem participant_floor_collapse (s : Cents) (h : s ≤ 499) : participantFrame s = ⟨499, 499⟩ := by
  simp only [Cents] at *
  simp only [participantFrame, Int.max_eq_left h]

theorem foreign_floor_exceeds_illegal_organiser_floor (r : Cents) :
    (foreignTicketsFrame 0).min > 39 * (illegalOrganiserFrame r false).min := by
  simp [foreignTicketsFrame, illegalOrganiserFrame]

end Law.Acts.DL_317_2002.P007
