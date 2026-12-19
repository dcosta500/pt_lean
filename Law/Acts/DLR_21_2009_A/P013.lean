import Law.Common

/-!
# DLR 21/2009/A (Azores): regional sport-support regime, articles 2 to 84 (batch 013)

## Articles formalized
* 2: the age/season definitions (atleta formado nos Açores, formado no clube açoriano, internacional, escalões de
  formação).
* 5: the exemption threshold of five regional minimum wages (with the aggregation exception), the programme
  requirement and its exceptions, the ban for entities in tax/social-security default and the 25 % retention, the
  proportional split of n.º 7, the ban on professional sport.
* 12, 15, 17, 18: contract deadlines (30-day acceptance, 25/5-year servidão and 90-day registration, 60-day reply
  with tacit acceptance, causes of cessation and 60-day resolution notice).
* 20: the cumulative conditions for training support, the minimum annual support (indices 20 / 35) and the
  majoration (25 % + up to 75 %, capped at 100 %).
* 26: the day ceiling per trip (in half days).
* 27, 29, 30, 34: eligibility for regional/national competition support, the majoration table and its access
  thresholds, the Série Açores conditions and the rounding rule for athlete counts.
* 33: arbitragem (national scope: one day of complementary support per trip).
* 36, 37, 38: classification, promotion and maintenance prizes.
* 39, 43: 30-day filing deadlines.
* 42: the 50 % up/down adjustments of the athlete-use support.
* 57, 58: professor acompanhante (≤ 3 pupils, 15 % of index 108) and bolsas académicas.
* 80: school sports facilities (calendar deadlines, notice periods, three-fault cancellation, double fee).
* 82, 84: caps on investment support and on vehicle purchase support.

## Modelling choices and readings
* Money in cents, percentages in milli-percent (`Rate`). External values (regional minimum wage, valor base, index
  108 and index 100 amounts, annex indices) are parameters. Judgments ("treinador qualificado", "excessivamente
  onerosa", faults "injustificadas") are `Bool` inputs. Day counts are computed by the caller.
* Products with a percentage are kept exact (units of 10⁻⁵ cent); the statute sets no rounding of money.
* 26: the duration is counted in half days (n.º 2 "parcelas de 50 % de dia"); `dormidas` is the planned number of
  nights. With 0 or 1 night the ceiling is one day.
* 29 n.º 3 / 30 n.º 5: "no mínimo em 85 % dos jogos" is checked as `qualifyingGames * 100 ≥ 85 * games` (no rounding:
  art. 34 rounds numbers of athletes, not games). The athlete percentage in each game uses art. 34 rounding.
* 30 n.º 4: "pelo menos, duas vezes o número de equipas" is read as: teams active in the Region in that
  modality/sex/escalão ≥ 2 × teams in the Série.
* 36 n.º 2 requires "os requisitos previstos no n.º 3 do artigo 29.º e no n.º 5 do artigo 30.º". We read each
  requirement as applying to its own context (art. 30 n.º 5 to Série Açores clubs only). Read cumulatively for every
  club, a top-division club would need 65 % (not 30 %) of Azorean-trained athletes and exclusively fiscal residents:
  `art36_cumulative_reading_differs`. Not reported as a finding: the cumulative reading would make the graded
  thresholds of 29 n.º 3 b)-d) pointless for prizes.
* 42 n.º 3 and n.º 4 are applied multiplicatively (order-independent).
* 34: rounding half up of `rate × athletes`; as designed, it lets a team meet "80 %" with less than 80 % of its
  athletes (`art34_rounding_admits_below_80`). This is the rule, not a finding.

## Notes (not findings)
* 30 n.º 1 defines Série Açores "nos termos da alínea p) do artigo 2.º"; the definition is now al. q) (al. p) is
  «Recursos humanos do desporto»). A stale cross-reference after renumbering; the term itself is unambiguous.
* 2 b) does not say "seguidas ou interpoladas" while c) does; we read b) as counting any four seasons. Then every
  athlete trained in an Azorean club is trained in the Azores (`formadoClube_implies_formadoAcores`).
* 20 n.º 6: 25 % + 75 % reaches exactly the 100 % cap (`art20_majoration_le_100`).

## Left out
Pure definitions without a decidable test (2 a, e-i, k-s), the content of contracts and protocols, application
lists (39 n.º 1 a-c, 43 a-c, 80 n.º 8), prioritisation criteria (82 n.º 3-4, 84 n.º 5-6), the annex tables
(indices are inputs), and articles 5 n.º 4 / n.º 8 (principles; unseizability), which carry no computation.
-/

namespace Law.Acts.DLR_21_2009_A.P013

open Law

/-! ## Article 2 — definitions -/

/-- Federation registration record of an athlete for one sports season. -/
structure SeasonReg where
  ageAtSeason : Nat      -- age of the athlete during the season (completed years)
  azoreanClub : Bool     -- registered representing a club with seat in the Azores
  clubId : Nat
deriving Repr, DecidableEq

/-- Source: DLR 21/2009/A [decreto] art. 2 b) (vigor 2021-08-19). Atleta formado nos Açores: at least four seasons,
before completing 18, registered for a club with seat in the Azores. -/
def formadoAcores (regs : List SeasonReg) : Bool :=
  decide ((regs.filter (fun r => r.ageAtSeason < 18 && r.azoreanClub)).length ≥ 4)

/-- Source: DLR 21/2009/A [decreto] art. 2 c) (vigor 2021-08-19). Atleta formado no clube açoriano: at least four
seasons (consecutive or not), before completing 18, for the same Azorean club `club`. -/
def formadoClube (regs : List SeasonReg) (club : Nat) : Bool :=
  decide ((regs.filter (fun r => r.ageAtSeason < 18 && r.azoreanClub && r.clubId == club)).length ≥ 4)

/-- Source: DLR 21/2009/A [decreto] art. 2 d) (vigor 2021-08-19). Atleta internacional: registered and selected for a
national team before completing 19. -/
def internacional (selectedAges : List Nat) : Bool := selectedAges.any (· < 19)

/-- Source: DLR 21/2009/A [decreto] art. 2 j) (vigor 2021-08-19). Escalões de formação: reference ages 8 to 18. -/
def isFormationAge (age : Nat) : Bool := 8 ≤ age && age ≤ 18

theorem filter_length_mono (l : List SeasonReg) (p q : SeasonReg → Bool)
    (h : ∀ r, p r = true → q r = true) : (l.filter p).length ≤ (l.filter q).length := by
  induction l with
  | nil => simp
  | cons a t ih =>
    by_cases hp : p a = true
    · have hq := h a hp
      simp [hp, hq]; omega
    · by_cases hq : q a = true
      · simp [hp, hq]; omega
      · simp [hp, hq]; omega

/-- Every athlete formed in an Azorean club is formed in the Azores (2 c ⊆ 2 b). -/
theorem formadoClube_implies_formadoAcores (regs : List SeasonReg) (club : Nat)
    (h : formadoClube regs club = true) : formadoAcores regs = true := by
  unfold formadoClube at h; unfold formadoAcores
  simp only [decide_eq_true_eq] at *
  have := filter_length_mono regs (fun r => r.ageAtSeason < 18 && r.azoreanClub && r.clubId == club)
    (fun r => r.ageAtSeason < 18 && r.azoreanClub) (by
      intro r hr; simp only [Bool.and_eq_true] at hr ⊢; exact hr.1)
  omega

/-! ## Article 5 — financial contributions -/

/-- Source: DLR 21/2009/A [decreto] art. 5 n.º 2 (vigor 2012-01-13). The regime applies unless the year's amount is
≤ 5 × regional minimum wage, except that it applies when, together with earlier contributions to the same programme
by the same entity, the annual value is exceeded. -/
def regimeApplies (minWage amountThisYear priorSameProgramme : Cents) : Bool :=
  decide (amountThisYear > 5 * minWage) || decide (amountThisYear + priorSameProgramme > 5 * minWage)

/-- Splitting a contribution does not escape the regime once the cumulated amount exceeds the threshold. -/
theorem art5_no_splitting (w a p : Cents) (h : a + p > 5 * w) :
    regimeApplies w a p = true := by
  simp [regimeApplies, h]

/-- Source: DLR 21/2009/A [decreto] art. 5 n.º 3 (vigor 2012-01-13). A programme is required, except for prizes
(classification, promotion, maintenance) and support for using athletes formed in the Azores / in the club. -/
inductive SupportKind | prize | athleteUse | other
deriving DecidableEq, Repr

/-- Source: DLR 21/2009/A [decreto] art. 5 n.º 3 (vigor 2012-01-13). Whether a development programme must be filed. -/
def programmeRequired : SupportKind → Bool
  | .prize => false
  | .athleteUse => false
  | .other => true

/-- Source: DLR 21/2009/A [decreto] art. 5 n.º 5 (vigor 2012-01-13). New support is barred, and ongoing benefits are
suspended, while the entity is in tax or social-security default, unless it asked for the retention of n.º 6. -/
def mayReceiveNewSupport (inDefault requestedRetention : Bool) : Bool :=
  !inDefault || requestedRetention

/-- Source: DLR 21/2009/A [decreto] art. 5 n.º 6 (vigor 2012-01-13). Retention requested by a debtor beneficiary:
the debt, up to 25 % of the payment (result in 10⁻⁵ cent). -/
def retention (debt payment : Cents) : Int :=
  min (debt * 100000) (scaled payment 25000)

theorem retention_le_quarter (d p : Cents) : retention d p ≤ scaled p 25000 := by
  unfold retention; omega

/-- Source: DLR 21/2009/A [decreto] art. 5 n.º 7 (vigor 2012-01-13). Retained amount split between tax and
social-security creditors in proportion to their claims (tax share, exact rational as numerator/denominator). -/
def taxShare (retained taxDebt ssDebt : Int) : Int × Int :=
  (retained * taxDebt, taxDebt + ssDebt)

/-- Source: DLR 21/2009/A [decreto] art. 5 n.º 9 (vigor 2012-01-13). Professional sport cannot be supported, except
under DLR 8/99/A. -/
def professionalSupportAllowed (underDLR8_99 : Bool) : Bool := underDLR8_99

/-! ## Articles 12, 15, 17, 18 — contracts -/

/-- Source: DLR 21/2009/A [decreto] art. 12 n.º 1 (vigor 2014-02-19). The parties must decide on the draft within 30
days, failing which its effects lapse (caducidade). -/
def draftLapsed (daysElapsed : Nat) (decided : Bool) : Bool := !decided && daysElapsed > 30

/-- Source: DLR 21/2009/A [decreto] art. 15 n.º 2 (vigor 1900-01-01). Minimum duration (years) of the servidão
desportiva: 25 for infrastructures, 5 for vehicles and equipment. -/
def servidaoMinYears (infrastructure : Bool) : Nat := if infrastructure then 25 else 5

/-- Source: DLR 21/2009/A [decreto] art. 15 n.º 3 (vigor 1900-01-01). The acquirer must register the servidão within
90 days of acquisition/construction; after that the public entity may register it (n.º 4). -/
def publicEntityMayRegister (daysSinceAcquisition : Nat) (registered : Bool) : Bool :=
  !registered && daysSinceAcquisition > 90

/-- Source: DLR 21/2009/A [decreto] art. 17 n.º 5 (vigor 1900-01-01). A revision proposal is accepted if expressly
accepted or if no reply was given within 60 days of receipt (tacit acceptance). -/
def revisionAccepted (daysSinceReceipt : Nat) (reply : Option Bool) : Bool :=
  match reply with
  | some b => b
  | none => daysSinceReceipt > 60

/-- Source: DLR 21/2009/A [decreto] art. 17 n.º 2 (vigor 1900-01-01). Right to revision for supervening unforeseen
change making execution excessively onerous or manifestly inadequate; price-level changes alone do not trigger an
automatic revision unless the contract provides it (n.º 3). -/
def revisionRight (unforeseenChange excessivelyOnerous inadequate priceLevelOnly contractProvides : Bool) : Bool :=
  (unforeseenChange && (excessivelyOnerous || inadequate) && !priceLevelOnly) || (priceLevelOnly && contractProvides)

/-- Source: DLR 21/2009/A [decreto] art. 18 n.º 1 (vigor 1900-01-01). Causes of cessation of a contrato-programa. -/
def contractCeases (completed impossibleNotImputable resolved : Bool) : Bool :=
  completed || impossibleNotImputable || resolved

/-- Source: DLR 21/2009/A [decreto] art. 18 n.º 2 (vigor 1900-01-01). Resolution must be notified by registered letter
within 60 days from knowledge of the ground. -/
def resolutionTimely (daysSinceKnowledge : Nat) (registeredLetter : Bool) : Bool :=
  registeredLetter && daysSinceKnowledge ≤ 60

/-! ## Article 20 — formation teams -/

/-- Source: DLR 21/2009/A [decreto] art. 20 n.º 2 (vigor 2023-08-10). Cumulative conditions: qualified coach, ≥ 8
months of activity, weekly training ≥ 2 h (up to infantis) or ≥ 3 h, in ≥ 2 sessions on different days, all local
competitions, minimum number of athletes (from the guidance document). -/
def trainingEligible (qualifiedCoach : Bool) (months : Nat) (upToInfantis : Bool) (weeklyMinutes sessionsDays : Nat)
    (allLocalComps : Bool) (athletes minAthletes : Nat) : Bool :=
  qualifiedCoach && decide (months ≥ 8) &&
  decide (weeklyMinutes ≥ (if upToInfantis then 120 else 180)) && decide (sessionsDays ≥ 2) &&
  allLocalComps && decide (athletes ≥ minAthletes)

/-- Source: DLR 21/2009/A [decreto] art. 20 n.º 5 (vigor 2023-08-10). Minimum annual support per team: valor base
unitário × 20 (up to infantis) or × 35 (iniciados to juniores). -/
def minAnnualSupport (baseUnit : Cents) (upToInfantis : Bool) : Cents :=
  baseUnit * (if upToInfantis then 20 else 35)

/-- Source: DLR 21/2009/A [decreto] art. 20 n.º 6 (vigor 2023-08-10). Majoration (milli-percent): 25 % for five years
of uninterrupted contracted activity (or the first two female seasons), plus up to 75 % by guidance-document criteria. -/
def majoration (continuity : Bool) (discretionary : Rate) : Rate :=
  (if continuity then 25000 else 0) + max 0 (min discretionary 75000)

theorem art20_majoration_le_100 (c : Bool) (d : Rate) : majoration c d ≤ 100000 := by
  cases c <;> simp only [majoration, Rate, Bool.false_eq_true, if_true, if_false] <;> omega

/-- Source: DLR 21/2009/A [decreto] art. 20 n.º 6 (vigor 2023-08-10). Annual support with majoration (10⁻⁵ cent). -/
def supportWithMajoration (baseUnit : Cents) (upToInfantis continuity : Bool) (disc : Rate) : Int :=
  scaled (minAnnualSupport baseUnit upToInfantis) (100000 + majoration continuity disc)

/-- Source: DLR 21/2009/A [decreto] art. 20 n.º 7 (vigor 2023-08-10). Paid in at least two instalments. -/
def instalmentsOk (n : Nat) : Bool := decide (n ≥ 2)

/-! ## Article 26 — day ceiling per trip -/

/-- Source: DLR 21/2009/A [decreto] art. 26 n.º 1 (vigor 2014-02-19). Maximum financed duration in half days: one day
plus one per night beyond the first, up to 3 days (simple) or 4 (double jornada); not applicable to concentrated
phases (n.º 3, `none` = no ceiling). -/
def maxHalfDays (nights : Nat) (double concentrated : Bool) : Option Nat :=
  if concentrated then none
  else some (min (2 * (1 + (nights - 1))) (if double then 8 else 6))

/-- Source: DLR 21/2009/A [decreto] art. 26 n.º 2 (vigor 2014-02-19). Financed half days: the planned half days,
capped by the ceiling. -/
def financedHalfDays (planned nights : Nat) (double concentrated : Bool) : Nat :=
  match maxHalfDays nights double concentrated with
  | none => planned
  | some c => min planned c

theorem art26_cap (p n : Nat) (d : Bool) : financedHalfDays p n d false ≤ 8 := by
  unfold financedHalfDays maxHalfDays; cases d <;> simp <;> omega

/-! ## Article 34 — rounding of athlete counts -/

/-- Source: DLR 21/2009/A [decreto] art. 34 (vigor 1900-01-01). Number of athletes for a percentage `r` of `n`
athletes, rounded up when the fraction is ≥ 0,50 and down otherwise. -/
def roundAthletes (r : Nat) (n : Nat) : Nat := (2 * r * n + 100000) / 200000

/-- Whether `k` of `n` athletes meet a minimum percentage `r` (art. 34 rounding). -/
def meetsShare (r k n : Nat) : Bool := decide (k ≥ roundAthletes r n)

/-- With rounding, 10 of 13 athletes (76,9 %) satisfy "pelo menos 80 %". -/
theorem art34_rounding_admits_below_80 : meetsShare 80000 10 13 = true ∧ 10 * 100 < 80 * 13 := by decide

/-! ## Article 27 — regional competition -/

/-- Source: DLR 21/2009/A [decreto] art. 27 n.º 1 (vigor 2021-08-19). Support may go directly to clubs in team-sport
competitions with six or more teams (otherwise to the top association of the modality). -/
def directToClubs (teamSport : Bool) (teams : Nat) : Bool := teamSport && decide (teams ≥ 6)

/-- Source: DLR 21/2009/A [decreto] art. 27 n.º 2 (vigor 2021-08-19). Seniors/juniors travel support: no professional
athlete, and in every game (team sports) or every event delegation (individual) ≥ 80 % of athletes formed in the
Azores or fiscal residents with > 5 years of federated practice in the Region (art. 34 rounding). Each pair is
(qualified athletes, athletes used). -/
def art27Eligible (seniorOrJunior anyProfessional : Bool) (perGame : List (Nat × Nat)) : Bool :=
  !seniorOrJunior || (!anyProfessional && perGame.all (fun g => meetsShare 80000 g.1 g.2))

/-- Source: DLR 21/2009/A [decreto] art. 27 n.º 3 (vigor 2021-08-19). Extra support for regional team-sport
competitions with more than 30 teams (same escalão and sex) in the previous season; at most 10 teams supported
(n.º 4). Complementary support is majorated by 20 % (al. b). -/
def art27ExtraSupportTeams (teamsPrevSeason applicants : Nat) : Nat :=
  if teamsPrevSeason > 30 then min applicants 10 else 0

/-- Source: DLR 21/2009/A [decreto] art. 27 n.º 3 b) (vigor 2021-08-19). Complementary support majorated by 20 %
(10⁻⁵ cent). -/
def art27Complementary (base : Cents) : Int := scaled base 120000

/-! ## Article 29 — national competition majorations -/

/-- Competitive level for art. 29 n.º 1 / n.º 3. -/
inductive Level
  | last                 -- última divisão
  | lastIntermediate     -- último dos níveis intermédios
  | firstIntermediate    -- primeiro (ou único) nível intermédio
  | topOneOrTwo          -- superior, único ou com duas divisões
  | topThreePlus         -- superior, com três ou mais divisões
deriving DecidableEq, Repr

/-- Source: DLR 21/2009/A [decreto] art. 29 n.º 1 (vigor 2014-02-19). Majoration of complementary support by level. -/
def art29Majoration : Level → Rate
  | .last => 20000
  | .lastIntermediate => 30000
  | .firstIntermediate => 40000
  | .topOneOrTwo => 60000
  | .topThreePlus => 100000

/-- Source: DLR 21/2009/A [decreto] art. 29 n.º 3 (vigor 2014-02-19). Minimum share of Azorean-trained athletes by
level (65 / 55 / 40 / 30 %). -/
def art29MinShare : Level → Nat
  | .last => 65000
  | .lastIntermediate => 55000
  | .firstIntermediate => 55000
  | .topOneOrTwo => 40000
  | .topThreePlus => 30000

/-- Source: DLR 21/2009/A [decreto] art. 29 n.º 3 (vigor 2014-02-19). Access: the share is met in at least 85 % of the
games. Each pair is (Azorean-trained athletes used, athletes used). -/
def art29Access (lvl : Level) (games : List (Nat × Nat)) : Bool :=
  decide ((games.filter (fun g => meetsShare (art29MinShare lvl) g.1 g.2)).length * 100 ≥ 85 * games.length)

/-- Source: DLR 21/2009/A [decreto] art. 29 n.º 4 (vigor 2014-02-19). Majoration applied (none in compulsory Taças
de Portugal and similar events; Série Açores final phases keep the earlier majoration, n.º 5). -/
def art29Applied (lvl : Level) (games : List (Nat × Nat)) (compulsoryCup : Bool) : Rate :=
  if compulsoryCup then 0 else if art29Access lvl games then art29Majoration lvl else 0

/-- Higher levels earn higher majorations while demanding a smaller share. -/
theorem art29_monotone :
    art29Majoration .last < art29Majoration .lastIntermediate ∧
    art29Majoration .lastIntermediate < art29Majoration .firstIntermediate ∧
    art29Majoration .firstIntermediate < art29Majoration .topOneOrTwo ∧
    art29Majoration .topOneOrTwo < art29Majoration .topThreePlus ∧
    art29MinShare .last > art29MinShare .lastIntermediate ∧
    art29MinShare .firstIntermediate > art29MinShare .topOneOrTwo ∧
    art29MinShare .topOneOrTwo > art29MinShare .topThreePlus := by decide

/-! ## Article 30 — Série Açores -/

/-- Source: DLR 21/2009/A [decreto] art. 30 n.º 3 (vigor 2014-02-19). A Série Açores has ≥ 6 teams, and support needs
≥ 2 × that number of teams active in the Region in the same modality, sex and escalão (n.º 4). -/
def serieAcoresSupported (serieTeams regionTeams : Nat) : Bool :=
  decide (serieTeams ≥ 6) && decide (regionTeams ≥ 2 * serieTeams)

/-- Source: DLR 21/2009/A [decreto] art. 30 n.º 5 (vigor 2014-02-19). Access to the last-division majoration in the
Série Açores: ≥ 65 % Azorean-trained athletes in ≥ 85 % of games, and only fiscal residents. -/
def art30Access (games : List (Nat × Nat)) (onlyResidents : Bool) : Bool :=
  onlyResidents && art29Access .last games

/-- The Série Açores test is the art. 29 n.º 3 a) test plus residence. -/
theorem art30_stricter (g : List (Nat × Nat)) (r : Bool) (h : art30Access g r = true) :
    art29Access .last g = true := by
  unfold art30Access at h; simp only [Bool.and_eq_true] at h; exact h.2

/-! ## Article 33 — arbitragem -/

/-- Scope of a referee's trip. -/
inductive Scope | regional | national | international
deriving DecidableEq, Repr

/-- Source: DLR 21/2009/A [decreto] art. 33 n.º 1 (vigor 1900-01-01). Complementary support days granted per referee
trip: regional by art. 25 (`regionalDays`), national one day, international none (travel only, Lisbon as
destination). -/
def refereeComplementaryDays (s : Scope) (regionalDays : Nat) : Nat :=
  match s with
  | .regional => regionalDays
  | .national => 1
  | .international => 0

/-! ## Articles 36-39 — prizes -/

/-- Formation escalões of art. 36 n.º 5. -/
inductive Youth | iniciados | juvenis | juniores
deriving DecidableEq, Repr

/-- Source: DLR 21/2009/A [decreto] art. 36 n.º 5 (vigor 2023-08-10). Youth prizes as a share of the senior prize. -/
def youthShare : Youth → Rate
  | .iniciados => 20000
  | .juvenis => 30000
  | .juniores => 40000

/-- Source: DLR 21/2009/A [decreto] art. 36 n.º 3 (vigor 2023-08-10). Senior prize: annex I index × valor base; in
modalities with two intermediate levels, the lower intermediate uses the last-level index + 10 % (n.º 4). Index in
milli-units; result in 10⁻⁵ cent. -/
def seniorPrize (base : Cents) (index : Int) (lowerOfTwoIntermediate : Bool) : Int :=
  scaled (base * index) (if lowerOfTwoIntermediate then 110000 else 100000)

/-- Source: DLR 21/2009/A [decreto] art. 36 n.º 2 (vigor 2023-08-10). Senior team prizes require the art. 29 n.º 3
access test (and, for Série Açores clubs, art. 30 n.º 5); places 1 to 3 only (n.º 1). -/
def art36Eligible (place : Nat) (senior serieAcores : Bool) (lvl : Level) (games : List (Nat × Nat))
    (onlyResidents : Bool) : Bool :=
  decide (1 ≤ place ∧ place ≤ 3) &&
  (!senior || (if serieAcores then art30Access games onlyResidents else art29Access lvl games))

/-- The alternative, cumulative reading of 36 n.º 2 (both tests for every senior club). -/
def art36EligibleCumulative (place : Nat) (senior : Bool) (lvl : Level) (games : List (Nat × Nat))
    (onlyResidents : Bool) : Bool :=
  decide (1 ≤ place ∧ place ≤ 3) &&
  (!senior || (art29Access lvl games && art30Access games onlyResidents))

/-- A top-division club fielding 4 of 10 Azorean-trained athletes in every game wins under our reading, not under the
cumulative one. -/
theorem art36_cumulative_reading_differs :
    art36Eligible 1 true false .topThreePlus [(4, 10)] true = true ∧
    art36EligibleCumulative 1 true .topThreePlus [(4, 10)] true = false := by decide

/-- Source: DLR 21/2009/A [decreto] art. 37 n.º 4 (vigor 1900-01-01). Individual prizes only for athletes formed in
the Azores or with fiscal residence and federated practice in the Region for ≥ 5 years at season start. -/
def art37Eligible (place : Nat) (formadoAcores : Bool) (yearsResidentPractice : Nat) : Bool :=
  decide (1 ≤ place ∧ place ≤ 3) && (formadoAcores || decide (yearsResidentPractice ≥ 5))

/-- Source: DLR 21/2009/A [decreto] art. 37 n.º 5 (vigor 1900-01-01). Senior individual prize (annex II index ×
valor base of art. 35), +50 % when the athlete was formed in the club; paid to the athlete if not registered for a
club (n.º 2). -/
def art37Prize (base : Cents) (index : Int) (formadoNoClube : Bool) : Int :=
  scaled (base * index) (if formadoNoClube then 150000 else 100000)

/-- Source: DLR 21/2009/A [decreto] art. 38 n.º 2 (vigor 1900-01-01). Senior prize + 25 % on promotion; none when the
promotion/maintenance results from administrative measures (n.º 5). -/
def prizeWithPromotion (prize : Cents) (promoted administrative : Bool) : Int :=
  scaled prize (if promoted && !administrative then 125000 else 100000)

/-- Promotion step of art. 38 n.º 3. -/
inductive Step | lastToIntermediate | lastIntermediateToUpperIntermediate | intermediateToTop
deriving DecidableEq, Repr

/-- Source: DLR 21/2009/A [decreto] art. 38 n.º 3 (vigor 1900-01-01). Promotion prize without classification prize:
10 / 15 / 20 % of the 1st-place prize; none for administrative promotions (n.º 5) or individual sports without
annual-travel club participation (n.º 1). -/
def promotionPrize (firstPrize : Cents) (s : Step) (administrative eligibleSport : Bool) : Int :=
  if administrative || !eligibleSport then 0 else
  scaled firstPrize (match s with
    | .lastToIntermediate => 10000
    | .lastIntermediateToUpperIntermediate => 15000
    | .intermediateToTop => 20000)

/-- Source: DLR 21/2009/A [decreto] art. 38 n.º 4 (vigor 1900-01-01). Maintenance prize in the top level: 25 % of the
top-level 1st-place prize (not for administrative maintenance, n.º 5). -/
def maintenancePrize (topFirstPrize : Cents) (administrative : Bool) : Int :=
  if administrative then 0 else scaled topFirstPrize 25000

/-- Source: DLR 21/2009/A [decreto] art. 39 n.º 1 (vigor 1900-01-01). Prize application filed within 30 days after the
end of the championship. -/
def prizeFilingTimely (daysAfterEnd : Nat) : Bool := decide (daysAfterEnd ≤ 30)

/-! ## Articles 42-43 — athlete-use support -/

/-- Source: DLR 21/2009/A [decreto] art. 42 n.º 3 (vigor 2021-08-19). Amount ×1,5 when more than 80 % of athletes are
formed in the club; ×0,5 on relegation (n.º 4). Result in 10⁻⁵ cent. -/
def athleteUseSupport (amount : Cents) (formedInClub used : Nat) (relegated : Bool) : Int :=
  let up : Rate := if formedInClub * 100 > 80 * used then 150000 else 100000
  let down : Rate := if relegated then 50000 else 100000
  amount * up * down / 100000

/-- Source: DLR 21/2009/A [decreto] art. 43 (vigor 1900-01-01). Athlete-use application filed within 30 days after
the end of the national championship. -/
def athleteUseFilingTimely (daysAfterEnd : Nat) : Bool := decide (daysAfterEnd ≤ 30)

/-! ## Articles 57-58 — school support -/

/-- Source: DLR 21/2009/A [decreto] art. 57 n.º 1 (vigor 2014-02-19). A professor acompanhante follows at most 3
pupils; monthly bonus of 15 % of index 108 during the school period (n.º 2, 10⁻⁵ cent). -/
def tutorBonus (index108 : Cents) (pupils : Nat) (schoolPeriod : Bool) : Option Int :=
  if pupils > 3 then none else if schoolPeriod then some (scaled index108 15000) else some 0

/-- Source: DLR 21/2009/A [decreto] art. 58 n.º 1 (vigor 1900-01-01). Bolsa académica eligibility: jovem talento who
must study on another island or > 30 km away for lack of conditions, or wants an out-of-Region school with
compatible schedules; exceptionally, high-performance athletes refused national support for non-imputable reasons
(n.º 4). -/
def bolsaEligible (jovemTalento otherIsland : Bool) (km : Nat) (noConditions outOfRegionCompatible
    altoRendimentoRefusedNotImputable : Bool) : Bool :=
  (jovemTalento && ((noConditions && (otherIsland || decide (km > 30))) || outOfRegionCompatible)) ||
  altoRendimentoRefusedNotImputable

/-- Source: DLR 21/2009/A [decreto] art. 58 n.º 3 (vigor 1900-01-01). Annual bolsa: 10 monthly payments of 75 % of the
regional minimum wage (10⁻⁵ cent), plus two round trips (not valued here). -/
def bolsaAnnual (minWage : Cents) : Int := 10 * scaled minWage 75000

/-! ## Article 80 — school sports facilities -/

/-- Source: DLR 21/2009/A [decreto] art. 80 n.º 2 (vigor 1900-01-01). The protocol for school year starting in `y`
must be signed by 30 September; schools send occupancy schedules by 10 September (n.º 3). -/
def protocolDeadline (y : Nat) : Date := ⟨y, 9, 30⟩

/-- Source: DLR 21/2009/A [decreto] art. 80 n.º 3 (vigor 1900-01-01). Deadline for schools' occupancy schedules. -/
def scheduleDeadline (y : Nat) : Date := ⟨y, 9, 10⟩

theorem schedules_before_protocol (y : Nat) : (scheduleDeadline y).key < (protocolDeadline y).key := by
  simp [scheduleDeadline, protocolDeadline, Date.key]

/-- Source: DLR 21/2009/A [decreto] art. 80 n.º 7 (vigor 1900-01-01). The school must give 10 days' notice to use
ceded periods; competitions always prevail. -/
def schoolMayReclaim (noticeDays : Nat) (competitionScheduled : Bool) : Bool :=
  decide (noticeDays ≥ 10) && !competitionScheduled

/-- Source: DLR 21/2009/A [decreto] art. 80 n.º 9 (vigor 1900-01-01). Non-regular requests: ≥ 5 working days ahead. -/
def irregularRequestTimely (workingDaysAhead : Nat) : Bool := decide (workingDaysAhead ≥ 5)

/-- Source: DLR 21/2009/A [decreto] art. 80 n.º 10 (vigor 1900-01-01). Non-use fee due unless notice was given ≥ 3
working days ahead; lateness beyond 15 minutes or too few players / no responsible also count as faults (n.º 11). -/
def isFault (cancelNoticeWD : Option Nat) (lateMinutes : Nat) (insufficient : Bool) : Bool :=
  match cancelNoticeWD with
  | some n => decide (n < 3)
  | none => decide (lateMinutes > 15) || insufficient

/-- Source: DLR 21/2009/A [decreto] art. 80 n.º 12 (vigor 1900-01-01). Authorisation cancelled after 3 unjustified
faults. -/
def authorisationCancelled (unjustifiedFaults : Nat) : Bool := decide (unjustifiedFaults ≥ 3)

/-- Source: DLR 21/2009/A [decreto] art. 80 n.º 13 (vigor 1900-01-01). Non-use fee: double the table fee; the table
fee is a percentage of index 100 (n.º 5). -/
def nonUseFee (index100 : Cents) (tableRate : Rate) : Int := 2 * scaled index100 tableRate

/-! ## Articles 82, 84 — investment caps -/

/-- Source: DLR 21/2009/A [decreto] art. 82 n.º 2 (vigor 1900-01-01). Cap on total support: 60 % of investment for
sports-practice facilities, 40 % for others (10⁻⁵ cent). -/
def facilityCap (cost : Cents) (sportsPractice : Bool) : Int :=
  scaled cost (if sportsPractice then 60000 else 40000)

/-- Source: DLR 21/2009/A [decreto] art. 84 n.º 2 (vigor 2020-01-01). Vehicle support conditions: formation teams,
≥ 9 seats, legal child-transport features, private service. -/
def vehicleEligible (formation : Bool) (seats : Nat) (childTransport privateUse : Bool) : Bool :=
  formation && decide (seats ≥ 9) && childTransport && privateUse

/-- Source: DLR 21/2009/A [decreto] art. 84 n.º 3 (vigor 2020-01-01). Maximum rate: 9-21 seats 60 % (combustion) or
70 % (electric); > 21 seats 40 % / 50 % (n.º 4); none if ineligible. -/
def vehicleMaxRate (eligible : Bool) (seats : Nat) (electric : Bool) : Rate :=
  if !eligible then 0
  else if seats ≤ 21 then (if electric then 70000 else 60000)
  else (if electric then 50000 else 40000)

/-- Electric vehicles always get 10 points more; larger vehicles get 20 points less. -/
theorem art84_shape (s : Nat) :
    vehicleMaxRate true s true = vehicleMaxRate true s false + 10000 ∧
    vehicleMaxRate true (s + 22) false + 20000 = vehicleMaxRate true 9 false := by
  unfold vehicleMaxRate; constructor
  · by_cases h : s ≤ 21 <;> simp [h]
  · have : ¬ (s + 22 ≤ 21) := by omega
    simp [this]

end Law.Acts.DLR_21_2009_A.P013
