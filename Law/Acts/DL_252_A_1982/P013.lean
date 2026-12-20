import Law.Common

/-!
# Decreto-Lei n.º 252-A/82 (orgânica da Direcção-Geral das Alfândegas), batch 013

## Articles formalized ([corpo])
* 47: requisition of staff (conditions, fixed period ≤ 1 year, a single extension), both directions (n.º 5).
* 51: general access conditions (3 years in the lower category, rating ≥ Bom) and the extra selection test of n.º 3.
* 84: admission to access tests (3 years, Bom average over the triennium) and to training courses (2 years, Bom
  average over 2 years, selection test only when candidates largely exceed vacancies).
* 85: waiting periods after failure (1 year; 3 years after 3 failures), unjustified absences count as failures.
* 86: validity of tests and courses (1 year for ingresso, 3 years for acesso) from publication of the pass list.
* 87: 15-day appeal window from publication of the list, 15-day decision period.
* 88: merit formula (coefficients 2 and 1, seniority 0,1 per complete year up to 10, participations 0,1 each up to 5
  rated ≥ Muito bom, exclusion below 10 in factor a)).
* 89: internal priority (> 1 year in DGA, at most half of the vacancies), the n.º 4 and n.º 6 preference orders.
* 92: transfers (request order, spouse's absolute preference, convenience transfers ≤ 1 year unless both consent,
  disciplinary exception, exchange, temporary placements > 30 km or between islands).
* 98: transfer allowances (60 / 90 days of ajudas de custo, transport of furniture) and n.º 2 per diems for the
  art. 96 n.º 1 c)/d) displacements.
* 99: border subsidy (≤ 180 days, ≤ 1 year for management; 75 % or 50 % of the ajuda de custo, not cumulative).
* 100: residence subsidy (grounds, exclusions a)-e), amount = rent actually paid up to 6000$00 a month, cap updatable).
* 103: 45 % annual cap on the art. 318 Reforma Aduaneira allowances; no reduction of current pay (n.º 5).
* 121: substitution (vacancy / absence > 30 days, lapse after 6 months unless legal impediment, full pay).
* 128-133, 135, 137-139: the transitional first-filling rules (eligibility thresholds, request windows, the
  transition maps for tesoureiros, secretários aduaneiros and técnicos auxiliares de verificação).

## Modelling choices and readings
* Durations of service are `Dur` (complete years + remaining days). "mínimo de / pelo menos k anos" is
  `years ≥ k`; "mais de k anos" is strictly more (`years > k`, or `= k` with extra days); "menos de" is `years < k`.
* Calendar windows use `Law.Date`; "k anos a contar de t" ends at the same day/month k years later (`addYears`),
  "k dias" uses `Date.addDays`, "6 meses" uses `addMonths` (same day k months later). A period counts as still
  open on its last day.
* Ratings are an ordered enum (`belowBom < bom < muitoBom`); how the statute averages ratings is not stated, so the
  average is an input.
* Scores (art. 88) are in hundredths of a value (0..2000). "média dos factores a) e b)" with coefficients 2 and 1 is
  read as the weighted mean `(2a + b)/3`; the final score is kept multiplied by 3 to stay exact.
* Money in centavos (`Cents`); 6000$00 = `600000`. Percentages via `Law.scaled` (units of 10⁻⁵ centavo).
* Judgment facts ("necessidades do serviço", "devidamente fundamentada", "formação e experiência adequadas",
  "exceda largamente") are `Bool` inputs. Entry-into-force dates are parameters (the DB shows only the
  publication date 1982-06-28 in the header, used for "a contar da publicação").
* Art. 47 n.º 2: the length of the single extension is not stated; read as at most one year again.
* Art. 87 n.º 2: the decision period has no stated trigger; read as running from the filing of the appeal.
* Art. 121 1): whether "por mais de 30 dias" also qualifies the vacancy is ambiguous; both readings are encoded
  and `substitution_readings_differ` gives the exact cases (vacancy expected to last ≤ 30 days).
* Art. 139 n.º 2 a): whether the 3-year minimum also binds chefes de secção is ambiguous; both readings encoded
  (`chefeRepartição_readings_differ`).
* Art. 129 n.º 3: "observados o requisito de habilitações e o período de tempo estabelecido no número anterior" is
  read as the degree list and the 3-year window of n.º 2.

## Findings
* `tesoureiro_gap_exactly_five`, `tesoureiro_gap_other_rank`: depends on the reading. Art. 132 n.º 1
  is a transitional rule of 1982 for the first holders of the posts of tesoureiro. Alínea b) asks
  the fiéis de tesoureiro who are segundos-oficiais to «tenham mais de 5 anos de exercício
  efectivo», c) uses «menos de 5 anos» and «mais de 5 anos», and d) covers the «restantes fiéis de
  tesoureiro que tenham menos de 5 anos».
  - the limits are strict and the alíneas are meant to place every fiel: a segundo- or
    terceiro-oficial with exactly 5 years, or a fiel of another rank with 5 years or more, falls in
    none of them;
  - «mais de 5 anos» is met by five complete years, and n.º 1 only says that the first appointment
    «poderá ser feito» under these rules, so that a fiel of another rank outside them is simply not
    appointed this way. No defect.
* Art. 98 n.º 1 a) (depends on the reading): the subsidy is fixed only for transfers "dentro do
  continente" (60 days) and "entre o continente e as regiões autónomas" (90 days). If the opening
  words ("de uma alfândega para outra") give the right to it, a transfer between the Alfândegas of
  Funchal and Ponta Delgada has no subsidy amount (`transferSubsidy_gap_between_islands`). If a)
  limits the subsidy to its two cases, nothing is missing: between the islands only b) applies
  (transport and insurance), as it does to every transfer.

## Notes (not findings)
* Art. 84 n.º 1 refers to "n.º 6 do artigo 51.º" and art. 88 n.º 1 to "alínea d) do n.º 2 do artigo 51.º"; both
  are revoked in the DB text, so the references are dead but change no rule here.
* Art. 103 n.º 3 says "para além dos abonos referidos no número anterior" while n.º 2 is revoked; the 45 % cap is
  unaffected.
* Art. 88: with a = b = 20 and full bonuses the final score is 21,5 (`merit_can_exceed_twenty`); the bonuses are added
  on top of the mean by the text itself.
* Art. 89 n.º 2: with a single vacancy the internal quota is 0 (`internalQuota_single_vacancy`).
* Art. 99 n.º 1: a 181-day placement of non-management staff gives no border subsidy at all
  (`borderSubsidy_cliff`), though art. 92 n.º 5/9 allows placements up to 1 year.

## Left out
* art. 88 n.º 4 (factors b) and c) named, combination not stated); art. 100 n.º 5 and art. 92 n.º 10
  (regulation by despacho); art. 103 n.º 1 (pay table in the annex); art. 137 n.º 4.
-/

namespace Law.Acts.DL_252_A_1982.P013

open Law

/-! ## Shared helpers -/

/-- A length of service: complete years plus remaining days. -/
structure Dur where
  years : Nat
  days : Nat
  deriving DecidableEq, Repr

namespace Dur
/-- "mínimo de / pelo menos k anos". -/
def atLeast (s : Dur) (k : Nat) : Bool := decide (k ≤ s.years)
/-- "mais de k anos". -/
def moreThan (s : Dur) (k : Nat) : Bool := decide (k < s.years ∨ (k = s.years ∧ 0 < s.days))
/-- "menos de k anos". -/
def lessThan (s : Dur) (k : Nat) : Bool := decide (s.years < k)
end Dur

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

theorem Date.le_iff_key (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

theorem addYears_key (t : Date) (k : Nat) : (addYears t k).key = t.key + 10000 * k := by
  simp only [addYears, Date.key]; omega

/-- Same day, `k` months later. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Service rating (classificação de serviço), ordered. -/
inductive Rating | belowBom | bom | muitoBom
  deriving DecidableEq, Repr

def Rating.rank : Rating → Nat
  | .belowBom => 0 | .bom => 1 | .muitoBom => 2

/-- "não inferior a Bom". -/
def Rating.atLeastBom (r : Rating) : Bool := decide (1 ≤ r.rank)

/-- Source: DL 252-A/1982 [corpo] art. 132 n.º 1 (vigor 1900-01-01). Publication date of the decree-law (DR n.º 146,
1.º suplemento, 1982-06-28, as given in the DB header), start of the "a contar da publicação" windows. -/
def publication : Date := ⟨1982, 6, 28⟩

/-! ## Art. 47 — requisition of staff -/

structure Requisition where
  serviceNeedOrSpecialised : Bool   -- "necessidades do serviço o exijam" or specialised tasks
  ministerDespacho : Bool
  directorGeneralProposal : Bool
  workerPriorAgreement : Bool
  originMinisterConsent : Bool
  periodFixedInAdvance : Bool
  initialMonths : Nat
  extensions : List Nat             -- lengths in months of each extension
  deriving Repr

/-- Source: DL 252-A/1982 [corpo] art. 47 n.º 1-2, 5 (vigor 1900-01-01). Lawful requisition (into or out of the DGA):
grounds, despacho on proposal, worker's agreement, consent of the origin minister, pre-fixed period ≤ 1 year,
at most one extension (read as ≤ 1 year). Vacancies are irrelevant (n.º 3). -/
def requisitionLawful (r : Requisition) : Bool :=
  r.serviceNeedOrSpecialised && r.ministerDespacho && r.directorGeneralProposal && r.workerPriorAgreement &&
  r.originMinisterConsent && r.periodFixedInAdvance && decide (r.initialMonths ≤ 12) &&
  decide (r.extensions.length ≤ 1) && r.extensions.all (fun e => decide (e ≤ 12))

def Requisition.totalMonths (r : Requisition) : Nat := r.initialMonths + r.extensions.foldl (· + ·) 0

/-- A lawful requisition never lasts more than two years. -/
theorem requisition_at_most_two_years (r : Requisition) (h : requisitionLawful r = true) :
    r.totalMonths ≤ 24 := by
  unfold requisitionLawful at h
  simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨_, _⟩, _⟩, _⟩, _⟩, _⟩, hi⟩, hl⟩, he⟩ := h
  unfold Requisition.totalMonths
  match hx : r.extensions, hl with
  | [], _ => simp only [List.foldl]; omega
  | [e], _ =>
    have := he e (by simp [hx])
    simp only [List.foldl]; omega
  | _ :: _ :: _, hl => simp at hl

/-! ## Art. 51 — access to the higher category -/

inductive Career | tecSupLaboratorio | tecAnalista | tecAuxAnalista | tesoureiroAlfandega | other
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 51 n.º 1 a)-b), n.º 3 (vigor 1993-09-30). Access to the higher category:
≥ 3 years in the category immediately below and rating ≥ Bom; for the n.º 3 careers, also a passed selection test. -/
def accessEligible (c : Career) (inLower : Dur) (rating : Rating) (passedTest : Bool) : Bool :=
  inLower.atLeast 3 && rating.atLeastBom &&
  (match c with
   | .other => true
   | _ => passedTest)

/-! ## Art. 84 — admission to access tests and training courses -/

/-- Source: DL 252-A/1982 [corpo] art. 84 n.º 1 (vigor 1900-01-01). Admission to theoretical/practical access tests:
≥ 3 years in the category and average rating over the last triennium ≥ Bom. -/
def accessTestAdmissible (inCat : Dur) (avg3 : Rating) : Bool := inCat.atLeast 3 && avg3.atLeastBom

/-- Source: DL 252-A/1982 [corpo] art. 84 n.º 2-3 (vigor 1900-01-01). Admission to access training courses: ≥ 2 years,
average rating over the last 2 years ≥ Bom, and a passed selection test only where candidates largely exceed the
expected vacancies (then a maximum number of participants is fixed, n.º 3). -/
def courseAdmissible (inCat : Dur) (avg2 : Rating) (largelyExceeds passedSelection : Bool) : Bool :=
  inCat.atLeast 2 && avg2.atLeastBom && (!largelyExceeds || passedSelection)

/-- The course route opens a year earlier than the test route. -/
theorem course_opens_before_test :
    courseAdmissible ⟨2, 0⟩ .bom false false = true ∧ accessTestAdmissible ⟨2, 0⟩ .bom = false := by decide

/-! ## Art. 85 — effects of failure -/

/-- Source: DL 252-A/1982 [corpo] art. 85 n.º 3 (vigor 1900-01-01). Failures counted for n.º 1-2: actual failures
plus unjustified absences. -/
def failuresCounted (failed unjustifiedAbsences : Nat) : Nat := failed + unjustifiedAbsences

/-- Source: DL 252-A/1982 [corpo] art. 85 n.º 1-2 (vigor 1900-01-01). Earliest admission to a new selection test:
1 year after the last test; 3 years once 3 failures for the same post have been counted. -/
def retestAllowed (lastTest now : Date) (failures : Nat) : Bool :=
  if 3 ≤ failures then decide (addYears lastTest 3 ≤ now) else decide (addYears lastTest 1 ≤ now)

/-- The 3-year wait is never shorter than the 1-year wait: more failures never shorten the wait. -/
theorem retest_monotone (last now : Date) (f g : Nat) (hfg : f ≤ g)
    (h : retestAllowed last now g = true) : retestAllowed last now f = true := by
  unfold retestAllowed at *
  split at h <;> split <;> simp only [decide_eq_true_eq, Date.le_iff_key, addYears_key] at * <;> omega

/-! ## Art. 86 — validity -/

inductive Purpose | ingresso | acesso
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 86 (vigor 1900-01-01). Last day of validity of a course or selection test:
1 year (ingresso) or 3 years (acesso) after publication of the pass list in the Diário da República. -/
def validUntil (p : Purpose) (listPublished : Date) : Date :=
  addYears listPublished (match p with | .ingresso => 1 | .acesso => 3)

def stillValid (p : Purpose) (listPublished d : Date) : Bool := decide (d ≤ validUntil p listPublished)

/-! ## Art. 87 — appeal -/

/-- Source: DL 252-A/1982 [corpo] art. 87 n.º 1 (vigor 1900-01-01). Appeal to the Minister by non-admitted or failed
candidates: within 15 days of publication of the list. -/
def appealTimely (listPublished filed : Date) : Bool := decide (filed ≤ listPublished.addDays 15)

/-- Source: DL 252-A/1982 [corpo] art. 87 n.º 2 (vigor 1900-01-01). The decision is due within 15 days (read as from
the filing). -/
def decisionDue (filed : Date) : Date := filed.addDays 15

/-! ## Art. 88 — merit -/

/-- Inputs in hundredths of a value (0..2000). -/
structure MeritInput where
  testScore : Nat           -- factor a)
  rating3y : Nat            -- factor b)
  yearsInCategory : Nat     -- factor c), complete years
  participationsMB : Nat    -- factor d), participations rated ≥ Muito bom
  deriving Repr

/-- Source: DL 252-A/1982 [corpo] art. 88 n.º 2 (vigor 1900-01-01). Bonus for c) and d): 0,1 per complete year up to 10,
0,1 per participation rated ≥ Muito bom up to 5 (in hundredths). -/
def meritBonus (i : MeritInput) : Nat := 10 * min i.yearsInCategory 10 + 10 * min i.participationsMB 5

/-- Source: DL 252-A/1982 [corpo] art. 88 n.º 1-3 (vigor 1900-01-01). Final score × 3 (hundredths): weighted mean
`(2a + b)/3` plus bonuses; `none` = excluded for less than 10 values in factor a). -/
def meritTimes3 (i : MeritInput) : Option Nat :=
  if i.testScore < 1000 then none else some (2 * i.testScore + i.rating3y + 3 * meritBonus i)

theorem meritBonus_le (i : MeritInput) : meritBonus i ≤ 150 := by
  unfold meritBonus; omega

/-- Full marks plus full bonuses give 21,5 values. -/
theorem merit_can_exceed_twenty :
    meritTimes3 ⟨2000, 2000, 10, 5⟩ = some (3 * 2150) := by decide

/-- Seniority beyond 10 years adds nothing. -/
theorem merit_seniority_capped (i : MeritInput) (h : 10 ≤ i.yearsInCategory) :
    meritTimes3 i = meritTimes3 { i with yearsInCategory := 10 } := by
  unfold meritTimes3 meritBonus
  simp [Nat.min_eq_right h]

/-! ## Art. 89 — preference -/

/-- Source: DL 252-A/1982 [corpo] art. 89 n.º 1 (vigor 1982-09-20). Priority competition: DGA staff with more than
1 year of service there and the required literary qualifications. -/
def internalPriorityEligible (inDGA : Dur) (qualified : Bool) : Bool := inDGA.moreThan 1 && qualified

/-- Source: DL 252-A/1982 [corpo] art. 89 n.º 2 (vigor 1982-09-20). At most half the vacancies go to the internal
priority competition. -/
def internalQuota (vacancies : Nat) : Nat := vacancies / 2

theorem internalQuota_single_vacancy : internalQuota 1 = 0 := by decide

/-- Strict lexicographic "better" on keys where higher is better. -/
def lexBetter : List Nat → List Nat → Bool
  | a :: as, b :: bs => if a = b then lexBetter as bs else decide (b < a)
  | _, _ => false

structure Opponent where
  categoryRank : Nat
  rating3y : Nat
  daysInCategory : Nat
  daysInDGA : Nat
  daysInPublicService : Nat
  ageDays : Nat
  deriving Repr

/-- Source: DL 252-A/1982 [corpo] art. 89 n.º 4 (vigor 1982-09-20). Documentary competitions for DGA staff, after the
curriculum level: higher category, better 3-year rating, more seniority in the category, more seniority in DGA. -/
def betterN4 (x y : Opponent) : Bool :=
  lexBetter [x.categoryRank, x.rating3y, x.daysInCategory, x.daysInDGA]
            [y.categoryRank, y.rating3y, y.daysInCategory, y.daysInDGA]

/-- Source: DL 252-A/1982 [corpo] art. 89 n.º 6 (vigor 1982-09-20). Ties in the art. 88 final score or graduation:
more seniority in DGA, then in the public service, then older. -/
def betterN6 (x y : Opponent) : Bool :=
  lexBetter [x.daysInDGA, x.daysInPublicService, x.ageDays] [y.daysInDGA, y.daysInPublicService, y.ageDays]

/-- Under n.º 4 a higher category wins whatever the other criteria. -/
theorem n4_category_dominates (x y : Opponent) (h : y.categoryRank < x.categoryRank) : betterN4 x y = true := by
  unfold betterN4 lexBetter
  have : x.categoryRank ≠ y.categoryRank := by omega
  simp [this, h]

/-! ## Art. 92 — transfers -/

structure TransferRequest where
  filed : Date
  daysInCategory : Nat
  ratingPrevYear : Nat
  spouseLocalPublicService : Dur    -- spouse's permanent public functions in the concelho / limítrofes
  deriving Repr

/-- Source: DL 252-A/1982 [corpo] art. 92 n.º 4 (vigor 1982-09-20). Absolute preference: spouse in permanent public
functions for more than 1 year in the concelho of the vacancy or a neighbouring one. -/
def spousePreference (r : TransferRequest) : Bool := r.spouseLocalPublicService.moreThan 1

/-- Source: DL 252-A/1982 [corpo] art. 92 n.º 3-4 (vigor 1982-09-20). Request `a` goes before `b`: spouse preference
first; then earlier filing; ties broken by seniority in the category, then rating of the previous year. -/
def requestPrecedes (a b : TransferRequest) : Bool :=
  if spousePreference a ≠ spousePreference b then spousePreference a
  else if a.filed.key ≠ b.filed.key then decide (a.filed.key < b.filed.key)
  else lexBetter [a.daysInCategory, a.ratingPrevYear] [b.daysInCategory, b.ratingPrevYear]

theorem spouse_beats_earlier_filing (a b : TransferRequest)
    (ha : spousePreference a = true) (hb : spousePreference b = false) : requestPrecedes a b = true := by
  simp [requestPrecedes, ha, hb]

/-- Source: DL 252-A/1982 [corpo] art. 92 n.º 5, 7 (vigor 1982-09-20). A convenience transfer: duly reasoned and at
most 1 year (months) unless both services and official expressly agree; disciplinary transfers are exempt. -/
def convenienceTransferLawful (disciplinary reasoned : Bool) (months : Nat) (bothConsent : Bool) : Bool :=
  disciplinary || (reasoned && (decide (months ≤ 12) || bothConsent))

/-- Source: DL 252-A/1982 [corpo] art. 92 n.º 5 (vigor 1982-09-20). Among candidates for a convenience transfer the
most junior in the category (last published seniority list) goes first. -/
def convenienceChoosesFirst (daysInCatA daysInCatB : Nat) : Bool := decide (daysInCatA < daysInCatB)

/-- Source: DL 252-A/1982 [corpo] art. 92 n.º 6 (vigor 1982-09-20). Exchange: same category and no (reasoned)
inconvenience for the services. -/
def exchangeGrantable (sameCategory inconvenience : Bool) : Bool := sameCategory && !inconvenience

/-- Source: DL 252-A/1982 [corpo] art. 92 n.º 8-9 (vigor 1982-09-20). A temporary placement inside a customs house is
not a transfer, except (for n.º 2, 3, 6 and the n.º 5 time limit) a post more than 30 km from the seat or, for
Funchal and Ponta Delgada, one requiring a change of residence between islands. -/
def placementUnderTransferRules (kmFromSeat : Nat) (interIslandMove : Bool) : Bool :=
  decide (30 < kmFromSeat) || interIslandMove

theorem disciplinary_transfer_unbounded (m : Nat) :
    convenienceTransferLawful true false m false = true := by simp [convenienceTransferLawful]

/-! ## Art. 98 — transfer allowances -/

inductive Route
  | withinContinent
  | continentRegion          -- between the continent and an autonomous region
  | betweenIslands           -- Funchal ↔ Ponta Delgada
  deriving DecidableEq, Repr

inductive TransferKind | alfToAlf | circToCentral (fromLisbon : Bool) | centralToCirc (toLisbon : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 98 n.º 1 (vigor 1900-01-01). Entitlement to the transfer allowances: not
disciplinary, not at own request, between customs houses or between a circunscrição other than Lisbon and the
central services (either way). -/
def transferAllowanceEligible (disciplinary ownRequest : Bool) (k : TransferKind) : Bool :=
  !disciplinary && !ownRequest &&
  (match k with
   | .alfToAlf => true
   | .circToCentral fromLisbon => !fromLisbon
   | .centralToCirc toLisbon => !toLisbon)

/-- Source: DL 252-A/1982 [corpo] art. 98 n.º 1 a) (vigor 1900-01-01). Days of ajudas de custo paid as subsidy:
60 within the continent, 90 between continent and autonomous regions; no amount for other routes. -/
def transferSubsidyDays : Route → Option Nat
  | .withinContinent => some 60
  | .continentRegion => some 90
  | .betweenIslands => none

def transferSubsidy (dailyAjuda : Cents) (r : Route) : Option Cents :=
  (transferSubsidyDays r).map (fun n => n * dailyAjuda)

/-- Finding (depends on the reading): a Funchal ↔ Ponta Delgada transfer is eligible under the
opening words of art. 98 n.º 1 but a) gives no subsidy amount for it. -/
theorem transferSubsidy_gap_between_islands (a : Cents) :
    transferAllowanceEligible false false .alfToAlf = true ∧ transferSubsidy a .betweenIslands = none := by
  simp [transferAllowanceEligible, transferSubsidy, transferSubsidyDays]

/-- Source: DL 252-A/1982 [corpo] art. 96 n.º 1 c)-d) (vigor 1982-09-20). Grounds of temporary displacement referred
to by art. 98 n.º 2: service, or training courses / traineeship / selection tests. -/
inductive Displacement | service | trainingOrTests | other
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 98 n.º 2 (vigor 1900-01-01). Temporary displacements on the art. 96 n.º 1 c)/d)
grounds give ajudas de custo under the general law. -/
def perDiemDue : Displacement → Bool
  | .service | .trainingOrTests => true
  | .other => false

/-! ## Art. 99 — border subsidy -/

/-- Source: DL 252-A/1982 [corpo] art. 99 n.º 1 (vigor 1900-01-01). Entitlement: an art. 92 n.º 9 placement lasting no
more than 180 days, or 1 year for management staff. -/
def borderSubsidyEligible (qualifyingPlacement management : Bool) (start stop : Date) : Bool :=
  qualifyingPlacement &&
  (if management then decide (stop ≤ addYears start 1) else decide (stop.toDays ≤ start.toDays + 180))

/-- Source: DL 252-A/1982 [corpo] art. 99 n.º 2-3 (vigor 1900-01-01). Daily subsidy (10⁻⁵ centavo): 75 % of the
general-law ajuda de custo, 50 % if the State provides housing; nothing if ajudas de custo are paid instead. -/
def borderSubsidyDaily (ajuda : Cents) (stateHousing receivesAjudas : Bool) : Int :=
  if receivesAjudas then 0 else scaled ajuda (if stateHousing then 50000 else 75000)

/-- Non-management placement one day beyond 180 days: no border subsidy at all. -/
theorem borderSubsidy_cliff :
    borderSubsidyEligible true false ⟨2025, 1, 1⟩ ⟨2025, 6, 30⟩ = true ∧
    borderSubsidyEligible true false ⟨2025, 1, 1⟩ ⟨2025, 7, 1⟩ = false := by decide

/-! ## Art. 100 — residence subsidy -/

inductive MoveReason | convenience | careerProgression | appointmentManagement | other
  deriving DecidableEq, Repr

structure ResidenceCase where
  stateHousingAvailable : Bool
  reason : MoveReason
  otherHousingAllowance : Bool      -- ajudas de custo or other lodging compensation
  disciplinary : Bool
  art98OrBorderSubsidy : Bool
  ownOrSpouseHomeKm : Option Nat    -- distance of own / spouse's home to the new post
  spouseSubsidyNotWaivedWithin30 : Bool
  displacementKm : Nat
  deriving Repr

/-- Source: DL 252-A/1982 [corpo] art. 100 n.º 1-2 (vigor 1900-01-01). Entitlement to the residence subsidy: no State
housing, move for convenience/progression/appointment, and none of the exclusions a)-e) nor a cumulating allowance. -/
def residenceEligible (c : ResidenceCase) : Bool :=
  !c.stateHousingAvailable && c.reason != .other && !c.otherHousingAllowance && !c.disciplinary &&
  !c.art98OrBorderSubsidy &&
  (match c.ownOrSpouseHomeKm with | some k => decide (30 ≤ k) | none => true) &&
  !c.spouseSubsidyNotWaivedWithin30 && decide (30 < c.displacementKm)

/-- Source: DL 252-A/1982 [corpo] art. 100 n.º 3 (vigor 1900-01-01). Initial monthly ceiling 6000$00 (in centavos);
updatable by despacho at least every 2 years (n.º 4), hence a parameter of `residenceSubsidy`. -/
def residenceCapInitial : Cents := 600000

/-- Source: DL 252-A/1982 [corpo] art. 100 n.º 3 (vigor 1900-01-01). Monthly subsidy: rent (or hotel/pension cost when
no housing can be found) actually paid, up to the ceiling. -/
def residenceSubsidy (cap : Cents := residenceCapInitial) (c : ResidenceCase) (paid : Cents) : Cents :=
  if residenceEligible c then max 0 (min paid cap) else 0

theorem residenceSubsidy_le_cap (cap : Cents) (hc : 0 ≤ cap) (c : ResidenceCase) (p : Cents) :
    residenceSubsidy cap c p ≤ cap ∧ residenceSubsidy cap c p ≤ max 0 p := by
  unfold residenceSubsidy
  unfold Cents at *
  split <;> omega

/-! ## Art. 103 — pay -/

/-- Source: DL 252-A/1982 [corpo] art. 103 n.º 3 (vigor 2020-01-01). Payable art. 318 Reforma Aduaneira allowances in a
year (10⁻⁵ centavo): the amount earned, capped at 45 % of the year's salaries. -/
def art318Payable (earned annualSalary : Cents) : Int := min (earned * 100000) (scaled annualSalary 45000)

/-- Source: DL 252-A/1982 [corpo] art. 103 n.º 5 (vigor 2020-01-01). No official's current pay may decrease. -/
def guaranteedPay (newPay currentPay : Cents) : Cents := max newPay currentPay

theorem art318_capped (e s : Cents) : art318Payable e s ≤ s * 45000 := by
  unfold art318Payable scaled; omega

/-! ## Art. 121 — substitution -/

/-- Source: DL 252-A/1982 [corpo] art. 121 1) (vigor 2020-01-01). Substitution may be authorised (reading A: the
"mais de 30 dias" condition qualifies vacancy, absence and impediment alike). -/
def substitutionAllowedA (vacancy absenceOrImpediment : Bool) (expectedDays : Nat) : Bool :=
  (vacancy || absenceOrImpediment) && decide (30 < expectedDays)

/-- Source: DL 252-A/1982 [corpo] art. 121 1) (vigor 2020-01-01). Reading B: the 30-day condition qualifies only
absence and impediment. -/
def substitutionAllowedB (vacancy absenceOrImpediment : Bool) (expectedDays : Nat) : Bool :=
  vacancy || (absenceOrImpediment && decide (30 < expectedDays))

/-- The readings differ exactly for a vacancy expected to last at most 30 days. -/
theorem substitution_readings_differ (v a : Bool) (n : Nat) :
    substitutionAllowedA v a n ≠ substitutionAllowedB v a n ↔ (v = true ∧ n ≤ 30) := by
  cases v <;> cases a <;> simp [substitutionAllowedA, substitutionAllowedB] <;> omega

/-- Source: DL 252-A/1982 [corpo] art. 121 2) (vigor 2020-01-01). Substitution still in force on `d`: not ended by the
administration or the substitute, and not past 6 months from its start unless a legal impediment blocks filling. -/
def substitutionInForce (start d : Date) (ended legalImpediment : Bool) : Bool :=
  !ended && (legalImpediment || decide (d < addMonths start 6))

/-- Source: DL 252-A/1982 [corpo] art. 121 3) (vigor 2020-01-01). The substitute receives the full pay of the post. -/
def substitutePay (postPay _ownPay : Cents) : Cents := postPay

/-! ## Arts. 128-139 — transitional first filling -/

/-- Source: DL 252-A/1982 [corpo] art. 128 n.º 1 (vigor 1900-01-01). First filling of director de serviços / chefe de
divisão when no official of the art. 59/60 categories with adequate training exists: documentary competition among
técnico superior customs staff with ≥ 6 years in that career (CV published with the appointment, n.º 2). -/
def firstFillingEligible (noQualifiedOfficial isTecSuperior : Bool) (inCareer : Dur) : Bool :=
  noQualifiedOfficial && isTecSuperior && inCareer.atLeast 6

/-- Source: DL 252-A/1982 [corpo] art. 129 n.º 2, 4 (vigor 1900-01-01). Within 3 years of entry into force, on request:
técnicos verificadores licensed in Economia, Finanças, Organização e Gestão de Empresas or Direito with more than
6 years of effective service in the same functional area may fill segundo-verificador superior vacancies. -/
def segundoVerifSupEligible (entryIntoForce d : Date) (isTecVerificador requested listedDegree : Bool)
    (inArea : Dur) : Bool :=
  decide (d ≤ addYears entryIntoForce 3) && isTecVerificador && requested && listedDegree && inArea.moreThan 6

/-- Source: DL 252-A/1982 [corpo] art. 129 n.º 3 (vigor 1900-01-01). Verificador superior estagiário: same degree and
3-year window, customs officials with more than 6 years of effective service in the customs houses, on request. -/
def verifSupEstagiarioEligible (entryIntoForce d : Date) (requested listedDegree : Bool) (inCustoms : Dur) : Bool :=
  decide (d ≤ addYears entryIntoForce 3) && requested && listedDegree && inCustoms.moreThan 6

/-- Source: DL 252-A/1982 [corpo] art. 130 (vigor 1900-01-01). The Laboratory director may be appointed técnico superior
assessor de laboratório if he requests it and has more than 10 years of effective service in that post in DGA. -/
def labDirectorEligible (requested : Bool) (inPost : Dur) : Bool := requested && inPost.moreThan 10

/-- Source: DL 252-A/1982 [corpo] art. 131 (vigor 1900-01-01). Técnico verificador de 2.ª classe within 1 year of entry
into force, on request: current técnicos auxiliares de verificação or oficiais administrativos with a recognised
degree, the DL 48916 requirements, ≥ 6 years in the customs houses and a passed selection test. -/
def tecVerificador2Eligible (entryIntoForce d : Date) (eligibleCategory requested degree dl48916 passed : Bool)
    (inCustoms : Dur) : Bool :=
  decide (d ≤ addYears entryIntoForce 1) && eligibleCategory && requested && degree && dl48916 &&
  inCustoms.atLeast 6 && passed

/-- 30-day request window counted from publication (arts. 132, 133, 135). -/
def requestInTime (filed : Date) : Bool := decide (filed ≤ publication.addDays 30)

inductive OfficerRank | primeiro | segundo | terceiro | other
  deriving DecidableEq, Repr

inductive TesoureiroCat | tesoureiroAlfandega | principal | primeira | segunda
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 132 n.º 1-2 (vigor 1900-01-01). Transition of fiéis de tesoureiro (or, failing
them, oficiais administrativos continuously performing the function) by rank and years of exercise; current
tesoureiros of Lisboa, Porto, Funchal, Ponta Delgada keep the tesoureiro category of those houses (a)). -/
def tesoureiroTransition (filed : Date) (currentTesoureiro : Bool) (rank : OfficerRank) (exercise : Dur) :
    Option TesoureiroCat :=
  if !requestInTime filed then none
  else if currentTesoureiro then some .tesoureiroAlfandega
  else if rank = .segundo && exercise.moreThan 5 then some .principal
  else if (rank = .segundo && exercise.lessThan 5) || (rank = .terceiro && exercise.moreThan 5) then some .primeira
  else if exercise.lessThan 5 then some .segunda
  else none

/-- Finding that depends on the reading: if «mais de» and «menos de» are strict, a segundo- or
terceiro-oficial with exactly 5 years of exercise has no category. No defect if five complete years
meet «mais de 5 anos». -/
theorem tesoureiro_gap_exactly_five (r : OfficerRank) (hr : r = .segundo ∨ r = .terceiro) :
    tesoureiroTransition publication false r ⟨5, 0⟩ = none := by
  rcases hr with rfl | rfl <;> decide

/-- Finding that depends on the reading: if art. 132 n.º 1 is meant to place every fiel, one of
another rank with 5 or more years of exercise has no category. No defect if the rule only allows
(«poderá ser feito») the appointments it lists. -/
theorem tesoureiro_gap_other_rank (r : OfficerRank) (hr : r = .primeiro ∨ r = .other) (e : Dur) (he : 5 ≤ e.years) :
    tesoureiroTransition publication false r e = none := by
  have hpub : requestInTime publication = true := by decide
  obtain ⟨y, d⟩ := e
  simp only at he
  have h1 : decide (y < 5) = false := by simp; omega
  rcases hr with rfl | rfl <;>
    simp [tesoureiroTransition, hpub, Dur.lessThan, h1]

inductive SecretarioCat | principal | primeira | segunda | estagiario
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 133 n.º 1-2 (vigor 1982-09-20). Oficiais administrativos requesting within
30 days of publication, with ≥ 6 years in the customs houses and ≥ 3 in the category, become secretário aduaneiro
principal / 1.ª / 2.ª classe (primeiros / segundos / terceiros-oficiais). -/
def secretarioTransition (filed : Date) (rank : OfficerRank) (inCustoms inCategory : Dur) : Option SecretarioCat :=
  if requestInTime filed && inCustoms.atLeast 6 && inCategory.atLeast 3 then
    match rank with
    | .primeiro => some .principal
    | .segundo => some .primeira
    | .terceiro => some .segunda
    | .other => none
  else none

/-- Source: DL 252-A/1982 [corpo] art. 133 n.º 3 (vigor 1982-09-20). Escriturários-dactilógrafos may become secretário
aduaneiro estagiário with the secondary general course (held or obtained within the next 4 school years), ≥ 6 years
in the customs houses and a passed selection test. -/
def secretarioEstagiarioEligible (courseInTime : Bool) (inCustoms : Dur) (passed : Bool) : Bool :=
  courseInTime && inCustoms.atLeast 6 && passed

inductive FluvialPost | patrao | motorista | marinheiro | ajudanteMotorista | other
  deriving DecidableEq, Repr

inductive TAVCat | principal | primeira | segunda
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 135 n.º 1 (vigor 1900-01-01). River and maritime staff performing TAV functions
and requesting within 30 days: patrões and motoristas → 1.ª classe; marinheiros and ajudantes de motorista → 2.ª. -/
def tavTransition (filed : Date) (performsFunctions : Bool) : FluvialPost → Option TAVCat
  | .patrao | .motorista => if requestInTime filed && performsFunctions then some .primeira else none
  | .marinheiro | .ajudanteMotorista => if requestInTime filed && performsFunctions then some .segunda else none
  | .other => none

/-- Source: DL 252-A/1982 [corpo] art. 135 n.º 2 (vigor 1900-01-01). TAV 1.ª classe → principal, on request within
30 days: ≥ 3 years cumulatively in the category and as fiel de balança de 1.ª classe, ≥ 20 years in DGA, and no
benefit from DL 206/77. -/
def tavPrincipalEligible (filed : Date) (cumulative inDGA : Dur) (benefitedDL206 : Bool) : Bool :=
  requestInTime filed && cumulative.atLeast 3 && inDGA.atLeast 20 && !benefitedDL206

/-- Source: DL 252-A/1982 [corpo] art. 135 n.º 3 (vigor 1900-01-01). Quadro paralelo staff formerly auxiliar de
verificação de 1.ª classe → TAV 1.ª classe, on request within 30 days. -/
def tavParallelEligible (filed : Date) (formerAux1 : Bool) : Bool := requestInTime filed && formerAux1

inductive EntryCategory | tecSupLaboratorio | tecSupBAD2 | tecVerificador2 | tecAnalista2 | tecAuxBAD | other
  deriving DecidableEq, Repr

inductive Qualification | engineeringDegree | degreeInNotice | higherCourseInNotice | cursoGeralLiceus | perDecree
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 137 n.º 2 (vigor 1900-01-01). Additional qualifications accepted for the first
reserved competitions. -/
def firstCompetitionQualification : EntryCategory → Qualification
  | .tecSupLaboratorio => .engineeringDegree
  | .tecSupBAD2 => .degreeInNotice
  | .tecVerificador2 | .tecAnalista2 => .higherCourseInNotice
  | .tecAuxBAD => .cursoGeralLiceus
  | .other => .perDecree

/-- Source: DL 252-A/1982 [corpo] art. 137 n.º 1 (vigor 1900-01-01). Entry vacancies may be reserved to a selection
competition opened within 90 days of publication, open only to DGA officials and agents with the legal qualifications. -/
def reservedCompetitionValid (opened : Date) (candidateIsDGA qualified : Bool) : Bool :=
  decide (opened ≤ publication.addDays 90) && candidateIsDGA && qualified

/-- Source: DL 252-A/1982 [corpo] art. 137 n.º 3 (vigor 1900-01-01). Appointees under n.º 2 b) and d) are appointed
definitively if they complete the complementary courses, otherwise they return to their post of origin. -/
def appointedDefinitively (c : EntryCategory) (completedCourses : Bool) : Bool :=
  match c with
  | .tecSupBAD2 | .tecAuxBAD => completedCourses
  | _ => true

/-- Source: DL 252-A/1982 [corpo] art. 138 n.º 1 (vigor 1900-01-01). First reverificador / primeiro-verificador
superior competition (if none held before entry into force): opened within 30 days of publication; candidates of the
category immediately below with ≥ 3 years, on request; written work within 30 days of the notice; selection done
within 90 days of the notice. -/
def firstTechCompetitionOk (opened workFiled selectionDone : Date) (lowerCategory requested : Bool) (inCat : Dur) :
    Bool :=
  decide (opened ≤ publication.addDays 30) && lowerCategory && requested && inCat.atLeast 3 &&
  decide (workFiled ≤ opened.addDays 30) && decide (selectionDone ≤ opened.addDays 90)

/-- Source: DL 252-A/1982 [corpo] art. 138 n.º 2-3 (vigor 1900-01-01). Extra candidates for the first verificador
superior estagiário competition: officially recognised licenciatura and ≥ 3 years of good and effective service in
the functional area; the art. 68 n.º 3 vacancy limit does not apply to this first competition. -/
def firstEstagiarioExtraCandidate (licenciatura : Bool) (inArea : Dur) : Bool := licenciatura && inArea.atLeast 3

def art68LimitApplies (firstCompetition : Bool) : Bool := !firstCompetition

inductive Target | reverificador | primeiroVerifSup | tecVerifPrincipal | secretarioPrincipal | tavPrincipal
  deriving DecidableEq, Repr

/-- Source: DL 252-A/1982 [corpo] art. 139 n.º 1 a)-d) (vigor 1982-09-20). Minimum (cumulative) years of effective
service for the first tests/courses after art. 138. -/
def widenedMinYears : Target → Nat
  | .reverificador | .primeiroVerifSup | .tecVerifPrincipal => 6
  | .secretarioPrincipal | .tavPrincipal => 9

/-- Source: DL 252-A/1982 [corpo] art. 139 n.º 1 (vigor 1982-09-20). Widened recruitment: category immediately below
with ≥ 1 year there, plus the alínea's minimum of (cumulative) effective service. -/
def widenedEligible (t : Target) (lowerCategory : Bool) (inCat cumulative : Dur) : Bool :=
  lowerCategory && inCat.atLeast 1 && cumulative.atLeast (widenedMinYears t)

/-- Source: DL 252-A/1982 [corpo] art. 139 n.º 2 a) (vigor 1982-09-20). First chefe de repartição: reading A — chefes
de secção (any service) or graduates with ≥ 3 years in the customs houses. -/
def chefeRepartiçãoA (chefeSecção graduate : Bool) (inCustoms : Dur) : Bool :=
  chefeSecção || (graduate && inCustoms.atLeast 3)

/-- Source: DL 252-A/1982 [corpo] art. 139 n.º 2 a) (vigor 1982-09-20). Reading B — the 3-year minimum binds both. -/
def chefeRepartiçãoB (chefeSecção graduate : Bool) (inCustoms : Dur) : Bool :=
  (chefeSecção || graduate) && inCustoms.atLeast 3

theorem chefeRepartição_readings_differ (c g : Bool) (s : Dur) :
    chefeRepartiçãoA c g s ≠ chefeRepartiçãoB c g s ↔ (c = true ∧ s.years < 3) := by
  cases c <;> cases g <;> simp [chefeRepartiçãoA, chefeRepartiçãoB, Dur.atLeast] <;> omega

/-- Source: DL 252-A/1982 [corpo] art. 139 n.º 2 b) (vigor 1982-09-20). First chefe de secção: secretários aduaneiros
principais with ≥ 10 years of good and effective service in the customs houses. -/
def chefeSecçãoEligible (isSecretarioPrincipal : Bool) (inCustoms : Dur) : Bool :=
  isSecretarioPrincipal && inCustoms.atLeast 10

end Law.Acts.DL_252_A_1982.P013
