import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# Varios batch 1893: military orders, ESEC admissions, EuroMillions prizes, animal-health subsidies,
# nature tourism, sports merit prizes

## Articles formalized
* Lei 5/2011 art. 20 (Ordem Militar de Avis: seven years as officer, general and per-grade special conditions,
  campaign exception, when the proposal procedure is dispensed), art. 21 (31 December quota notice, 31 March
  proposal deadline, quota per grade), art. 45 f)-g) (honorary membership on loss of nationality, automatic
  irradiation).
* Portaria 705-D/2000 (ESEC regulation) art. 4 (admission conditions: secondary course, one of six exam pairs with
  ≥ 9,5 in each, "Apto"; exclusions of n.º 2; route of n.º 3), art. 8 (application file, substitute declaration and
  its five-working-day deadline), art. 11 (edital ≥ 30 days before the vocational test), art. 12 (selection
  thresholds 95 / Apto / 100 points).
* Portaria 1267/2004 (EuroMillions) art. 10 (50 % of receipts to prizes, 13 category shares, prize table by hits,
  roll-down/roll-over, equal shares rounded down, jackpot cap of 200 M€ raised by 10 M€ per award up to 250 M€,
  five-draw capped period), art. 18 (payment channel by amount, payment start, 90-day caducidade, incapable winners),
  art. 19 (claim periods of 12 / 60 days, start date, caducidade).
* Portaria 178/2007 art. 12 (31 December intention, 31 January programme, protocol within 30 days), art. 16
  (instalments 40 % / 25 % / final settlement, conditions of the second instalment, deadline of the last request),
  art. 17 (cessation below 75 % execution, force majeure, reductions 50 / 75 / 100 % for late requests).
* Portaria 261/2009 art. 2 (cumulative recognition criteria, extra duties for types a)-d) and g) above 3 ha),
  art. 3 (30-day decision, tacit approval conditional on paid fee).
* Portaria 103/2014 art. 3 (formula, base-value table, 50 % non-level-A reduction, 16-country condition, 90 % / 80 %
  periodicity reduction, records), art. 4 (Youth Olympic Games and youth championship scholarships, team 50 %,
  four-tuition cap, ten-year window), art. 5 (coaches' 50 % prize).

## Triaged
Lei 5/2011 art. 30 and art. 39 (heraldic description of insignia: organisational).

## Modelling choices and readings
* Money in `Cents` (Portaria 1267/2004) or whole euros (`Nat`, Portaria 103/2014, whose formula rounds "à unidade
  inferior"). Percentages as `Rate` (milli-percent).
* Exam marks of Portaria 705-D/2000 on the 0-200 point scale: "9,5 valores" of art. 4 = 95 points, the figure used by
  art. 12 n.º 1 a).
* "Até N dias antes de X" (art. 11, art. 8 n.º 2): the act must happen on or before X − N. Working days are given as
  indices in a working-day calendar (`Nat`), which the regulation does not define.
* Lei 5/2011 art. 20 n.º 2 a) has two readings: (A) Grã-Cruz da MMM, or (MMM 1.ª classe and a gold medal of
  distinguished services); (B) the gold medal is needed in both alternatives (`avisGraCruz_readings_differ`).
  Art. 20 n.º 2 is read literally: each grade names one specific class of the military merit medal; a higher class
  does not stand in for it (see notes).
* Lei 5/2011 art. 45 g) "punido com pena de prisão superior a 3 anos" is read as the penalty imposed (sentence in
  months); the reading as abstract statutory penalty is left as an alternative input (`maxStatutoryMonths`).
* Portaria 1267/2004 art. 10: the share table is transcribed in milli-percent; the split of a) between the 1st
  prize and the reserve fund (annex II) is an input. Roll-over cap and shares follow n.º 7, 10, 11, 12 and 14
  (the amounts revisable under n.º 15 are parameters with the statutory defaults).
* Portaria 1267/2004 art. 19 n.º 5: the 12-day period applies to prizes ≥ 5 000 € and to small prizes accumulated
  with a prize > 5 000 € (strict, as written).
* Portaria 178/2007 art. 17 n.º 3: a) "até 15 de Fevereiro" and b) "entre o dia 15 de Fevereiro e o último dia de
  Fevereiro" can both cover 15 February; the two results are defined (see Findings).
* Portaria 103/2014 art. 3 n.º 7 "Campeonatos do Mundo e da Europa com periodicidade, respetivamente, bienal ou
  anual ... 90 % ou 80 %" is read as: biennial → 90 %, annual → 80 %, for either championship. The n.º 7 reduction
  (with floor) is applied before the n.º 5 halving; on the whole table the order does not matter
  (`art3_reductions_commute`). Art. 5: whether the n.º 5 halving reaches the coaches' prize is a `Bool` input
  (art. 5 mentions only n.º 7).
* Portaria 103/2014 art. 4 n.º 4 "prémios previstos nas alíneas anteriores" is read as the awards of n.º 3 (the
  immediately preceding alíneas); the YOG scholarship of n.º 1-2 is kept outside the four-tuition cap.

## Findings
* `art17_feb15_overlap` (depends on the reading): by Portaria 178/2007 art. 17 n.º 3 the final
  settlement is cut by 50 % if the last request is sent «até 15 de Fevereiro» (a) and by 75 % if
  sent «entre o dia 15 de Fevereiro e o último dia de Fevereiro» (b). If «entre o dia 15» includes
  that day, a request sent on 15 February falls under both, with different cuts. If each step starts
  where the one before ends, a) keeps the 15th, b) starts on the 16th and the defect disappears. No
  paragraph says which. The text is that of Portaria 96/2011, which is not in the DB; by the DB
  note, Portaria 239/2022 art. 14 (also not in the DB) keeps the article only until the end of the
  protocols for the 2022 programme.

## Notes (not findings)
* Portaria 1267/2004 art. 10 as stored in the DB repeats n.º 4 and n.º 5 (old text): one n.º 5 caps the roll-over
  at 190 M€ with reference to annex II, while n.º 7 and n.º 14 use 200 M€ and annex III. This is a consolidation
  artefact; the model follows n.º 7/11/14. The 13 shares sum to exactly 100 % (`art10_shares_sum`).
* Portaria 1267/2004 art. 19 n.º 5: a small prize accumulated with a prize of exactly 5 000 € keeps 60 days, though
  the 5 000 € prize has 12 days ("igual ou superior" vs "superior") (`art19_exact5000_accumulation`). Every claim
  period ends before the 90-day caducidade of art. 18 n.º 8.
* Portaria 178/2007 art. 16 n.º 6 c) and d) are identical (duplicated text). Any delay of the last request, even of
  one day, already costs 50 % of the final settlement (`art17_one_day_cliff`).
* Portaria 261/2009 art. 2 n.º 3 makes the extra duties optional for types e)-g), but n.º 2 (to which n.º 3 defers,
  "sem prejuízo") makes them mandatory for type g) above 3 ha (`art2_g_large_mandatory`). Art. 3 names both ICNF and
  ICNB (renaming not carried through).
* Portaria 705-D/2000 art. 4 n.º 3 refers to "habilitações a que se refere o número anterior" (n.º 2, the excluded
  qualifications); read literally. Art. 12 n.º 2 points to DL 296-A/98 art. 25 for the thresholds that n.º 1 already
  states; not read.
* Lei 5/2011 art. 20 n.º 2: read literally, a holder of the MMM 1.ª classe with a distinguished-service medal but no
  MMM 3.ª classe meets no condition for Cavaleiro while meeting one for Grande-Oficial (`avis_higher_class_no_lower`).
  This is how the text is drafted; practice may read "at least" (not decided here).

## Left out
Lei 5/2011 art. 20 n.º 1 b)-c) and 3-5 (judgment and contents of proposals, kept as `Bool`), n.º 6 (points to
art. 55, not read); art. 45 a)-e) (competences). Portaria 1267/2004 annex II/III tables, art. 10 n.º 16-18
(special draws, discretionary), art. 18 n.º 3 a), g), h) and art. 19 n.º 1-4 (procedure). Portaria 178/2007 art. 16
n.º 3-4 (annual modulation table, by despacho). Portaria 261/2009 art. 3 n.º 1 elements (documents).
-/

namespace Law.Acts.Varios.P1893

open Law
open Law.Civil.GeralObrigacoes (addYears)

/-! ## Lei 5/2011: Ordem Militar de Avis -/

/-- Grades of the Ordem Militar de Avis (art. 20 n.º 2). -/
inductive AvisGrade where
  | graCruz | grandeOficial | comendador | oficial | cavaleiro
  deriving DecidableEq, Repr

/-- The candidate officer's record. -/
structure AvisCandidate where
  yearsSinceOfficer : Nat          -- years of service since graduation/promotion to officer
  highMoralAttributes : Bool       -- n.º 1 b) (judgment)
  highlyMeritoriousServices : Bool -- n.º 1 c) (judgment)
  exceptionalCampaignService : Bool -- "serviços excepcionais prestados em campanha ou com risco de vida"
  graCruzMMM : Bool                -- Grã-Cruz da Medalha de Mérito Militar
  mmm1 : Bool                      -- medalha de mérito militar de 1.ª classe
  mmm2 : Bool
  mmm3 : Bool
  goldMSDasGeneral : Bool          -- medalha de ouro de serviços distintos, as general officer
  msdTotal : Nat                   -- medals of distinguished services
  msdInGradePost : Nat             -- ... in the post corresponding to the proposed grade
  msdAsSeniorOfficer : Nat         -- ... as oficial superior
  deriving Repr

/-- Source: Lei 5/2011 [decreto] art. 20 n.º 1 (vigor 1900-01-01). General conditions, cumulative: at least seven
years of service since becoming an officer, plus the two judgment conditions. -/
def avisGeneral (c : AvisCandidate) : Bool :=
  7 ≤ c.yearsSinceOfficer && c.highMoralAttributes && c.highlyMeritoriousServices

/-- Source: Lei 5/2011 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Special condition per grade (reading A for the
Grã-Cruz: the gold medal belongs only to the second alternative). -/
def avisSpecial (c : AvisCandidate) : AvisGrade → Bool
  | .graCruz => c.graCruzMMM || (c.mmm1 && c.goldMSDasGeneral)
  | .grandeOficial => (c.mmm1 && 1 ≤ c.msdInGradePost) || (c.mmm2 && 2 ≤ c.msdTotal && 1 ≤ c.msdInGradePost)
  | .comendador | .oficial => c.mmm2 && 1 ≤ c.msdAsSeniorOfficer
  | .cavaleiro => c.mmm3 && 1 ≤ c.msdTotal

/-- Source: Lei 5/2011 [decreto] art. 20 n.º 2 a) (vigor 1900-01-01). Reading B of the Grã-Cruz condition: the gold
medal of distinguished services is needed in both alternatives. -/
def avisGraCruzB (c : AvisCandidate) : Bool :=
  (c.graCruzMMM || c.mmm1) && c.goldMSDasGeneral

/-- Source: Lei 5/2011 [decreto] art. 20 n.º 1-2 (vigor 1900-01-01). Eligibility for a grade: general conditions
always; special conditions unless the award is for exceptional services in campaign or at risk of life. -/
def avisEligible (c : AvisCandidate) (g : AvisGrade) : Bool :=
  avisGeneral c && (c.exceptionalCampaignService || avisSpecial c g)

/-- Source: Lei 5/2011 [decreto] art. 20 n.º 7 (vigor 1900-01-01). The proposal procedure of n.º 3-4 is not used
when the President of the Republic takes the initiative, nor for the Grã-Cruz to admirals, generals, admirals of
the fleet and marshals. -/
def avisProposalProcedureRequired (presidentInitiative : Bool) (g : AvisGrade) (isFlagOrGeneralOfficer : Bool) :
    Bool :=
  !presidentInitiative && !(g == .graCruz && isFlagOrGeneralOfficer)

/-- The campaign exception waives only n.º 2: under seven years of service nobody is eligible. -/
theorem avis_seven_years_always (c : AvisCandidate) (g : AvisGrade) (h : c.yearsSinceOfficer < 7) :
    avisEligible c g = false := by
  have : (7 ≤ c.yearsSinceOfficer) = False := by simp; omega
  simp [avisEligible, avisGeneral, this]

private def graCruzOnly : AvisCandidate :=
  { yearsSinceOfficer := 30, highMoralAttributes := true, highlyMeritoriousServices := true,
    exceptionalCampaignService := false, graCruzMMM := true, mmm1 := false, mmm2 := false, mmm3 := false,
    goldMSDasGeneral := false, msdTotal := 0, msdInGradePost := 0, msdAsSeniorOfficer := 0 }

/-- The two readings of art. 20 n.º 2 a) differ for a holder of the Grã-Cruz da MMM without the gold medal. -/
theorem avisGraCruz_readings_differ :
    avisSpecial graCruzOnly .graCruz = true ∧ avisGraCruzB graCruzOnly = false := by decide

private def mmm1Holder : AvisCandidate :=
  { graCruzOnly with graCruzMMM := false, mmm1 := true, msdTotal := 1, msdInGradePost := 1 }

/-- Read literally, the MMM 1.ª classe with one distinguished-service medal (in the grade's post) meets the
Grande-Oficial condition but not the Cavaleiro one (which names the 3.ª classe). -/
theorem avis_higher_class_no_lower :
    avisSpecial mmm1Holder .grandeOficial = true ∧ avisSpecial mmm1Holder .cavaleiro = false := by decide

/-- Source: Lei 5/2011 [decreto] art. 21 n.º 1 (vigor 1900-01-01). The Chancellor's annual notice of the maximum
number of proposals per grade is due by 31 December. -/
def quotaNoticeOnTime (year : Nat) (d : Date) : Bool := decide (d ≤ ⟨year, 12, 31⟩)

/-- Source: Lei 5/2011 [decreto] art. 21 n.º 1-2 (vigor 1900-01-01). A branch's proposals for a grade are admissible
when they enter the Chancelaria by 31 March and do not exceed the quota notified for that grade. -/
def proposalsAdmissible (year : Nat) (entry : Date) (proposals quota : Nat) : Bool :=
  decide (entry ≤ ⟨year, 3, 31⟩) && proposals ≤ quota

/-- Source: Lei 5/2011 [decreto] art. 45 f) (vigor 1900-01-01). A member who ceases to be Portuguese passes to
honorary member. -/
def becomesHonorary (lostPortugueseNationality : Bool) : Bool := lostPortugueseNationality

/-- Source: Lei 5/2011 [decreto] art. 45 g) (vigor 1900-01-01). Automatic irradiation: irradiated from any Order
(under e)), or convicted with final judgment of an intentional crime punished with prison over 3 years (36
months; `months` is the sentence or, on the other reading, the statutory maximum). -/
def automaticIrradiation (irradiatedFromAnyOrder finalJudgment intentional : Bool) (months : Nat) : Bool :=
  irradiatedFromAnyOrder || (finalJudgment && intentional && 36 < months)

/-- Exactly three years of prison does not trigger automatic irradiation. -/
theorem irradiation_three_years_exactly :
    automaticIrradiation false true true 36 = false ∧ automaticIrradiation false true true 37 = true := by decide

/-! ## Portaria 705-D/2000: ESEC local admission -/

/-- The six admissible pairs of entrance exams (art. 4 n.º 1 b)). -/
inductive ExamPair where
  | histCulturaArtes_port | historia_port | desenho_port | matematica_port | filosofia_port | gd_literatura
  deriving DecidableEq, Repr

/-- A candidate to the ESEC local admission. Marks on the 0-200 scale. -/
structure EsecCandidate where
  secondaryCourse : Bool
  pair : Option ExamPair          -- the pair of exams taken, if any of the six
  mark1 : Nat
  mark2 : Nat
  vocationalApto : Bool
  heldExcludedQualification : Bool -- other higher course, M23, DET, TeSP, double certification (n.º 2)
  previouslyEnrolledHE : Bool       -- n.º 3
  deriving Repr

/-- Source: Portaria 705-D/2000 [anexo] art. 4 n.º 1-3 (vigor 2025-03-26). Admission: secondary course, one of the
six exam pairs with at least 9,5 (95 points) in each, and "Apto" in the vocational test; holders of the
qualifications of n.º 2 follow their own regime; n.º 3 opens the competition to those who are or were enrolled in
higher education without holding a qualification of n.º 2. -/
def esecMayApply (c : EsecCandidate) : Bool :=
  !c.heldExcludedQualification &&
    ((c.secondaryCourse && c.pair.isSome && 95 ≤ c.mark1 && 95 ≤ c.mark2 && c.vocationalApto)
      || c.previouslyEnrolledHE)

/-- Source: Portaria 705-D/2000 [anexo] art. 12 n.º 1 (vigor 2025-03-26). Selection thresholds: entrance exams at
least 95 points, vocational test "Apto", final classification of the vocational test at least 100 points. -/
def esecSelectable (examMark : Nat) (apto : Bool) (vocationalFinal : Nat) : Bool :=
  95 ≤ examMark && apto && 100 ≤ vocationalFinal

/-- Source: Portaria 705-D/2000 [anexo] art. 8 n.º 1 (vigor 2022-06-04). The application file: online request,
certificate of access qualification (ENES) or substitute declaration, identification, documents of the edital. -/
def esecFileComplete (request certificateOrDeclaration identification editalDocs : Bool) : Bool :=
  request && certificateOrDeclaration && identification && editalDocs

/-- Source: Portaria 705-D/2000 [anexo] art. 8 n.º 2 (vigor 2022-06-04). When the certificate was replaced by a
declaration, it must be delivered at least five working days before the publication of the final results (working
day indices); otherwise the application is rejected liminarly. -/
def esecCertificateOnTime (deliveryWD resultsWD : Nat) : Bool := deliveryWD + 5 ≤ resultsWD

/-- Source: Portaria 705-D/2000 [anexo] art. 11 n.º 1 (vigor 2022-06-04). The edital is published at least 30 days
before the vocational test. -/
def esecEditalOnTime (edital test : Date) : Bool := decide (edital.addDays 30 ≤ test)

/-- Art. 4 and art. 12 agree on the exam threshold: every mark admitted under art. 4 n.º 1 passes art. 12 a). -/
theorem esec_threshold_consistent (c : EsecCandidate) (h : esecMayApply c = true)
    (hroute : c.previouslyEnrolledHE = false) : 95 ≤ c.mark1 ∧ 95 ≤ c.mark2 := by
  simp [esecMayApply, hroute] at h
  omega

/-! ## Portaria 1267/2004: EuroMillions -/

/-- Source: Portaria 1267/2004 [decreto] art. 10 n.º 1 (vigor 2019-12-03). 50 % of the receipts of each draw
(admitted bets plus bets annulled without refund) go to prizes (exact, in units of 10⁻⁵ cent). -/
def prizePool (admitted annulledNoRefund : Cents) : Int := scaled (admitted + annulledNoRefund) 50000

/-- Source: Portaria 1267/2004 [decreto] art. 10 n.º 2 (vigor 2019-12-03). Share of the prize pool for each category
1-13 in milli-percent (category 1 includes the reserve fund). -/
def categoryShare : Nat → Rate
  | 1 => 60000 | 2 => 2610 | 3 => 610 | 4 => 190 | 5 => 350 | 6 => 370 | 7 => 260
  | 8 => 1300 | 9 => 1450 | 10 => 2700 | 11 => 3270 | 12 => 10300 | 13 => 16590
  | _ => 0

/-- The 13 shares exhaust the prize pool exactly. -/
theorem art10_shares_sum :
    ((List.range 13).map (fun i => categoryShare (i + 1))).foldl (· + ·) 0 = 100000 := by decide

/-- Source: Portaria 1267/2004 [decreto] art. 10 n.º 5 (vigor 2019-12-03). Prize category from the number of main
numbers (of 5) and stars (of 2) predicted. -/
def prizeCategory : Nat → Nat → Option Nat
  | 5, 2 => some 1 | 5, 1 => some 2 | 5, 0 => some 3
  | 4, 2 => some 4 | 4, 1 => some 5 | 3, 2 => some 6 | 4, 0 => some 7
  | 2, 2 => some 8 | 3, 1 => some 9 | 3, 0 => some 10 | 1, 2 => some 11
  | 2, 1 => some 12 | 2, 0 => some 13
  | _, _ => none

/-- Every category 1-13 is reached by exactly one combination; the losing combinations are 0 hits and one hit with
fewer than two stars. -/
theorem prizeCategory_bijective :
    (∀ k, 1 ≤ k → k ≤ 13 →
      ((List.range 6).flatMap (fun n => (List.range 3).map (fun s => (n, s)))).countP
        (fun p => prizeCategory p.1 p.2 == some k) = 1) ∧
    (∀ n s, n ≤ 5 → s ≤ 2 → (prizeCategory n s = none ↔ (n = 0 ∨ (n = 1 ∧ s < 2)))) := by
  constructor
  · intro k h1 h2
    have : k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 ∨ k = 6 ∨ k = 7 ∨ k = 8 ∨ k = 9 ∨ k = 10 ∨ k = 11 ∨
      k = 12 ∨ k = 13 := by omega
    rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
  · intro n s hn hs
    have hn' : n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 ∨ n = 5 := by omega
    have hs' : s = 0 ∨ s = 1 ∨ s = 2 := by omega
    rcases hn' with rfl | rfl | rfl | rfl | rfl | rfl <;>
      rcases hs' with rfl | rfl | rfl <;> decide

/-- Where an unwon category's amount goes. -/
inductive Unwon where
  | nextDrawFirstPrize
  | lowerCategorySameDraw (k : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 1267/2004 [decreto] art. 10 n.º 7-9 (vigor 2019-12-03). Unwon 1st prize rolls over to the next
draw's 1st prize (subject to the cap); unwon categories 2-12 go to the next lower category of the same draw; unwon
13th prize goes to the next draw's 1st prize. -/
def unwonDestination (k : Nat) : Unwon :=
  if k = 1 ∨ 13 ≤ k then .nextDrawFirstPrize else .lowerCategorySameDraw (k + 1)

/-- Source: Portaria 1267/2004 [decreto] art. 10 n.º 10 (vigor 2019-12-03). Equal shares per winning bet, rounded down
to the cent. -/
def sharePerWinner (amount : Cents) (winners : Int) : Cents := amount / winners

/-- Rounding down never pays out more than the category amount, and loses less than one cent per winner. -/
theorem share_bounds (amount w : Int) (hw' : 0 < w) :
    w * sharePerWinner amount w ≤ amount ∧ amount - w * sharePerWinner amount w < w := by
  unfold sharePerWinner
  have h1 := Int.emod_add_ediv amount w
  have h2 := Int.emod_nonneg amount (Int.ne_of_gt hw')
  have h3 := Int.emod_lt_of_pos amount hw'
  generalize amount / w = q at *
  generalize amount % w = r at *
  constructor <;> omega

/-- Source: Portaria 1267/2004 [decreto] art. 10 n.º 14-15 (vigor 2019-12-03). Jackpot cap in euros after `awards`
awards: 200 M€, raised by 10 M€ at each award, up to 250 M€ (the amounts are revisable under n.º 15, hence
parameters with these defaults). -/
def jackpotCap (awards : Nat) (initial : Nat := 200000000) (step : Nat := 10000000) (max : Nat := 250000000) : Nat :=
  min (initial + step * awards) max

/-- With the statutory amounts the cap is maximal from the fifth award on, and never decreases. -/
theorem jackpotCap_props :
    jackpotCap 5 = 250000000 ∧ (∀ n, 5 ≤ n → jackpotCap n = 250000000) ∧
    (∀ n, jackpotCap n ≤ jackpotCap (n + 1)) := by
  refine ⟨by decide, ?_, ?_⟩
  · intro n h; simp only [jackpotCap]; omega
  · intro n; simp only [jackpotCap]; omega

/-- Source: Portaria 1267/2004 [decreto] art. 10 n.º 7, 11, 12 (vigor 2019-12-03). The 1st prize of a draw (euros):
the accumulated amount is limited to the cap; the excess goes to the next lower category with a winner. In the
`cappedRun`-th consecutive capped draw without a 1st-prize winner (the 5th), the whole 1st prize goes down
(n.º 12). Returns (1st-prize amount, amount passed down). -/
def firstPrizeSplit (accumulated cap cappedRun : Nat) (firstWon : Bool) : Nat × Nat :=
  if accumulated < cap then (accumulated, 0)
  else if cappedRun ≥ 5 ∧ !firstWon then (0, accumulated)
  else (cap, accumulated - cap)

/-- Nothing is lost in the split, and the 1st prize never exceeds the cap. -/
theorem firstPrizeSplit_conserves (a c r : Nat) (w : Bool) :
    (firstPrizeSplit a c r w).1 + (firstPrizeSplit a c r w).2 = a ∧ (firstPrizeSplit a c r w).1 ≤ max a c ∧
    (c ≤ a → (firstPrizeSplit a c r w).1 ≤ c) := by
  unfold firstPrizeSplit
  split
  · simp; omega
  · split
    · simp
    · simp; omega

/-- Payment modes of art. 18 n.º 3 (terminal) by amount. -/
inductive PayMode where
  | paidAtTerminal            -- ≤ 150 €: printed "PAGO", paid by the mediator or the Department
  | transfer                  -- 150 € < x < 2 000 €
  | transferAfterId           -- 2 000 € ≤ x < 5 000 €, identification at any mediator or the Department
  | departmentTransferAfterId -- ≥ 5 000 €, at the Department of Games
  deriving DecidableEq, Repr

/-- Source: Portaria 1267/2004 [decreto] art. 18 n.º 3 b), c), e), f) (vigor 2019-12-03). Payment mode by prize
amount in cents (the same thresholds govern online bets, n.º 6 a)-d)). -/
def payMode (x : Cents) : PayMode :=
  if x ≤ 15000 then .paidAtTerminal
  else if x < 200000 then .transfer
  else if x < 500000 then .transferAfterId
  else .departmentTransferAfterId

/-- Source: Portaria 1267/2004 [decreto] art. 18 n.º 1-2 (vigor 2019-12-03). Prizes under 5 000 € may be paid at any
mediator or at the Department of Games; from 5 000 € only at the Department. -/
def anyMediatorAllowed (x : Cents) : Bool := decide (x < 500000)

/-- The place rule of n.º 1-2 matches the mode table of n.º 3: only the ≥ 5 000 € mode is Department-only. -/
theorem art18_place_consistent (x : Int) :
    anyMediatorAllowed x = false ↔ payMode x = .departmentTransferAfterId := by
  by_cases h3 : x < 500000
  · have : payMode x ≠ .departmentTransferAfterId := by
      unfold payMode
      repeat' split
      all_goals first | simp | omega
    simp [anyMediatorAllowed, h3, this]
  · have : payMode x = .departmentTransferAfterId := by
      unfold payMode; rw [if_neg (show ¬ x ≤ 15000 by omega), if_neg (show ¬ x < 200000 by omega), if_neg h3]
    simp [anyMediatorAllowed, h3, this]

/-- Source: Portaria 1267/2004 [decreto] art. 18 n.º 4-5 (vigor 2019-12-03). First day of payment: the day after the
draw for prizes under 5 000 €; for larger prizes, after the claim period of art. 19 (`claimDays`) has run. -/
def paymentStart (x : Cents) (draw : Date) (claimDays : Nat) : Date :=
  if x < 500000 then draw.addDays 1 else draw.addDays (claimDays + 1)

/-- Source: Portaria 1267/2004 [decreto] art. 18 n.º 7-9 (vigor 2019-12-03). The prize can be paid on `day` if the
90 days from the draw (or from the additional draw, when there is one) have not elapsed, and, for an incapable
winner, only to the legal representative. -/
def prizePayable (draw : Date) (additionalDraw : Option Date) (day : Date) (incapable toRepresentative : Bool) :
    Bool :=
  decide (day ≤ (additionalDraw.getD draw).addDays 90) && (!incapable || toRepresentative)

/-- Source: Portaria 1267/2004 [decreto] art. 19 n.º 5 (vigor 2019-12-03). Claim period in days: 12 for prizes of
5 000 € or more and for prizes accumulated with a prize over 5 000 €; 60 otherwise. -/
def claimDays (x : Cents) (accumulatedWithOver5000 : Bool) : Nat :=
  if 500000 ≤ x ∨ accumulatedWithOver5000 then 12 else 60

/-- Source: Portaria 1267/2004 [decreto] art. 19 n.º 5-7 (vigor 2019-12-03). A claim is considered only if it enters
the Department within the period counted from the draw (or the additional draw); the period is of caducidade. -/
def claimAdmissible (x : Cents) (acc : Bool) (draw : Date) (additionalDraw : Option Date) (arrival : Date) : Bool :=
  decide (arrival ≤ (additionalDraw.getD draw).addDays (claimDays x acc))

/-- A small prize accumulated with a prize of exactly 5 000 € keeps the 60-day period (the accumulation clause says
"superior"), although the 5 000 € prize itself has 12 days. -/
theorem art19_exact5000_accumulation :
    claimDays 500000 false = 12 ∧ claimDays 10000 false = 60 := by decide

/-- Every claim period ends before the 90-day caducidade of the prize. -/
theorem claim_before_caducidade (x : Cents) (a : Bool) : claimDays x a < 90 := by
  unfold claimDays; split <;> omega

/-! ## Portaria 178/2007: animal-health programmes of the OPP -/

/-- Source: Portaria 178/2007 [decreto] art. 12 n.º 3-4 (vigor 2007-10-02). For the programme of year `y`: the
intention is filed by 31 December of `y - 1` and the annual programme by 31 January of `y`. -/
def opp_applicationOnTime (y : Nat) (intention programme : Date) : Bool :=
  decide (intention ≤ ⟨y - 1, 12, 31⟩) && decide (programme ≤ ⟨y, 1, 31⟩)

/-- Source: Portaria 178/2007 [decreto] art. 12 n.º 5 (vigor 2007-10-02). The protocol is concluded within 30 days of
the publication of the despacho of art. 16 n.º 4. -/
def opp_protocolDeadline (despachoPublication : Date) : Date := despachoPublication.addDays 30

/-- Source: Portaria 178/2007 [decreto] art. 16 n.º 6 a) (vigor 2011-03-13). First instalment: 40 % of the programme
value after approval (exact, units of 10⁻⁵ cent). -/
def opp_firstInstalment (programmeValue : Cents) : Int := scaled programmeValue 40000

/-- Source: Portaria 178/2007 [decreto] art. 16 n.º 6 b), n.º 8 (vigor 2011-03-13). The second instalment (25 %) is
due only if the value of animals already controlled is at least the instalments issued and the OPP proves at least
60 % execution in each disease by 30 November; otherwise only the final settlement follows. `execPerDisease` in
milli-percent. -/
def opp_secondInstalmentDue (controlledValue issued : Cents) (execPerDisease : List Rate) (proofDate : Date)
    (y : Nat) : Bool :=
  decide (issued ≤ controlledValue) && execPerDisease.all (fun r => decide (60000 ≤ r)) &&
    decide (proofDate ≤ ⟨y, 11, 30⟩)

/-- Source: Portaria 178/2007 [decreto] art. 16 n.º 6 b) (vigor 2011-03-13). Second instalment amount. -/
def opp_secondInstalment (programmeValue : Cents) (due : Bool) : Int :=
  if due then scaled programmeValue 25000 else 0

/-- Source: Portaria 178/2007 [decreto] art. 16 n.º 9 (vigor 2011-03-13). Last day for the final payment request:
30 days after the programme's conclusion, but not beyond 31 January of the following year (`y` = programme year). -/
def opp_lastRequestDeadline (y : Nat) (conclusion : Date) : Date :=
  let a := conclusion.addDays 30
  if a ≤ (⟨y + 1, 1, 31⟩ : Date) then a else ⟨y + 1, 1, 31⟩

/-- Source: Portaria 178/2007 [decreto] art. 17 n.º 1-2 (vigor 2011-03-13). Recognition ceases on breach of the
programme or protocol, or an annual execution rate under 75 % in any plan, unless due to justified force majeure. -/
def opp_recognitionCeases (breach : Bool) (execPerPlan : List Rate) (forceMajeure : Bool) : Bool :=
  (breach || execPerPlan.any (fun r => decide (r < 75000))) && !forceMajeure

/-- Source: Portaria 178/2007 [decreto] art. 17 n.º 3 (vigor 2011-03-13). Reduction of the final settlement
(milli-percent) for a last request sent after the art. 16 n.º 9 deadline: 50 % up to 15 February, 75 % from 15
February to the end of February, 100 % after. `feb15ToA` resolves the overlap on 15 February (true: a), false: b)). -/
def opp_lateReduction (y : Nat) (deadline sent : Date) (feb15ToA : Bool := true) : Rate :=
  if sent ≤ deadline then 0
  else if sent < (⟨y + 1, 2, 15⟩ : Date) then 50000
  else if sent = ⟨y + 1, 2, 15⟩ then (if feb15ToA then 50000 else 75000)
  else if sent ≤ (⟨y + 1, 2, Date.daysInMonth (y + 1) 2⟩ : Date) then 75000
  else 100000

/-- Finding (depends on the reading): if «entre o dia 15 de Fevereiro» includes that day, a request
sent on it falls under both a) (50 %) and b) (75 %). There is no defect if b) starts where a)
ends. -/
theorem art17_feb15_overlap (y : Nat) (deadline : Date) (h : deadline < (⟨y + 1, 2, 15⟩ : Date)) :
    let s : Date := ⟨y + 1, 2, 15⟩
    (s ≤ ⟨y + 1, 2, 15⟩) ∧ (⟨y + 1, 2, 15⟩ ≤ s ∧ s ≤ (⟨y + 1, 2, Date.daysInMonth (y + 1) 2⟩ : Date)) ∧
    opp_lateReduction y deadline s true = 50000 ∧ opp_lateReduction y deadline s false = 75000 := by
  have hd : ¬ ((⟨y + 1, 2, 15⟩ : Date) ≤ deadline) := by
    have h' : Date.key deadline < Date.key ⟨y + 1, 2, 15⟩ := h
    show ¬ (Date.key _ ≤ Date.key deadline); omega
  have hm : 15 ≤ Date.daysInMonth (y + 1) 2 := by
    cases hl : Date.isLeap (y + 1) <;> simp [Date.daysInMonth, hl]
  refine ⟨?_, ⟨?_, ?_⟩, ?_, ?_⟩
  · show Date.key _ ≤ Date.key _; simp [Date.key]
  · show Date.key _ ≤ Date.key _; simp [Date.key]
  · show Date.key _ ≤ Date.key _; simp [Date.key]; omega
  all_goals
    unfold opp_lateReduction
    have hlt : ¬ ((⟨y + 1, 2, 15⟩ : Date) < ⟨y + 1, 2, 15⟩) := Nat.lt_irrefl _
    rw [if_neg hd, if_neg hlt, if_pos rfl]
    rfl

/-- One day late already costs half of the final settlement (programme 2025 concluded on 31 Dec, deadline
30 Jan 2026). -/
theorem art17_one_day_cliff :
    opp_lastRequestDeadline 2025 ⟨2025, 12, 31⟩ = ⟨2026, 1, 30⟩ ∧
    opp_lateReduction 2025 ⟨2026, 1, 30⟩ ⟨2026, 1, 30⟩ = 0 ∧
    opp_lateReduction 2025 ⟨2026, 1, 30⟩ ⟨2026, 1, 31⟩ = 50000 := by decide

/-! ## Portaria 261/2009: nature tourism -/

/-- Typologies a)-g) of DL 39/2008 art. 4 n.º 1 (as named by the article only by letter). -/
inductive TourismType where
  | a | b | c | d | e | f | g
  deriving DecidableEq, Repr

/-- The six cumulative information/flora criteria of art. 2 n.º 1 a)-f). -/
structure NatureCriteria where
  faunaFloraGeology : Bool
  staffTraining : Bool
  goodPracticesInfo : Bool
  foodOrigin : Bool
  localFlora : Bool
  complementaryServices : Bool
  deriving Repr

/-- Source: Portaria 261/2009 [decreto] art. 2 n.º 2-3 (vigor 1900-01-01). The extra duties (good environmental
practices and one ICNB-approved conservation project) are mandatory for types a)-d) and for type g) above 3 ha
(area in m²); otherwise optional. -/
def extraDutiesMandatory (t : TourismType) (areaM2 : Nat) : Bool :=
  match t with
  | .a | .b | .c | .d => true
  | .g => 30000 < areaM2
  | _ => false

/-- Source: Portaria 261/2009 [decreto] art. 2 n.º 1-2 (vigor 1900-01-01). Recognition as nature tourism: all six
criteria and, where mandatory, the extra duties. -/
def natureRecognised (t : TourismType) (areaM2 : Nat) (c : NatureCriteria) (goodPractices project : Bool) : Bool :=
  c.faunaFloraGeology && c.staffTraining && c.goodPracticesInfo && c.foodOrigin && c.localFlora &&
    c.complementaryServices && (!extraDutiesMandatory t areaM2 || (goodPractices && project))

/-- Type g) is listed as "optional" in n.º 3, but above 3 ha the n.º 2 duties prevail ("sem prejuízo"). -/
theorem art2_g_large_mandatory :
    extraDutiesMandatory .g 30001 = true ∧ extraDutiesMandatory .g 30000 = false := by decide

/-- Outcome of a recognition request. -/
inductive Outcome where
  | pending | express | tacitApproval | noTacitApproval
  deriving DecidableEq, Repr

/-- Source: Portaria 261/2009 [decreto] art. 3 n.º 3-4 (vigor 2012-02-25). Decision within 30 days of receipt of the
complete request; without decision by then, the request is tacitly approved if the art. 4 fee is paid. -/
def recognitionOutcome (receipt today : Date) (decided feePaid : Bool) : Outcome :=
  if decided then .express
  else if today ≤ receipt.addDays 30 then .pending
  else if feePaid then .tacitApproval else .noTacitApproval

/-! ## Portaria 103/2014: sports merit prizes -/

/-- Competitions of art. 3 n.º 4. -/
inductive Competition where
  | olympicParalympicGames | olympicWorldChamp | olympicEuropeanChamp | europeanGames | universiade
  | deaflympics | worldGamesGAISF | nonOlympicWorldChamp
  deriving DecidableEq, Repr

/-- Source: Portaria 103/2014 [corpo] art. 3 n.º 4 (vigor 2018-12-28). Base value in euros by competition and place
(1-3). -/
def baseValue : Competition → Nat → Nat
  | .olympicParalympicGames, 1 => 50000 | .olympicParalympicGames, 2 => 30000 | .olympicParalympicGames, 3 => 20000
  | .olympicWorldChamp, 1 => 25000 | .olympicWorldChamp, 2 => 15000 | .olympicWorldChamp, 3 => 7500
  | .olympicEuropeanChamp, 1 => 15000 | .olympicEuropeanChamp, 2 => 7500 | .olympicEuropeanChamp, 3 => 3500
  | .europeanGames, 1 => 10000 | .europeanGames, 2 => 5000 | .europeanGames, 3 => 2500
  | .universiade, 1 => 10000 | .universiade, 2 => 4000 | .universiade, 3 => 2000
  | .deaflympics, 1 => 10000 | .deaflympics, 2 => 4000 | .deaflympics, 3 => 2000
  | .worldGamesGAISF, 1 => 10000 | .worldGamesGAISF, 2 => 4000 | .worldGamesGAISF, 3 => 2000
  | .nonOlympicWorldChamp, 1 => 5000 | .nonOlympicWorldChamp, 2 => 2000 | .nonOlympicWorldChamp, 3 => 1000
  | _, _ => 0

/-- Periodicity of a world or European championship (n.º 7). -/
inductive Periodicity where
  | other | biennial | annual
  deriving DecidableEq, Repr

/-- Source: Portaria 103/2014 [corpo] art. 3 n.º 7 (vigor 2018-12-28). World/European championships held every two
years: 90 % of the base; every year: 80 %; rounded down to the euro. -/
def periodicityAdjust (comp : Competition) (p : Periodicity) (v : Nat) : Nat :=
  let champ := comp == .olympicWorldChamp || comp == .olympicEuropeanChamp || comp == .nonOlympicWorldChamp
  match champ, p with
  | true, .biennial => v * 90 / 100
  | true, .annual => v * 80 / 100
  | _, _ => v

/-- Source: Portaria 103/2014 [corpo] art. 3 n.º 4-7 (vigor 2018-12-28). Adjusted base value: table, periodicity
reduction (n.º 7), halving when the result does not give level A of the high-performance register (n.º 5); for
non-Olympic world championships, only events with athletes from at least 16 countries count (n.º 6). -/
def adjustedBase (comp : Competition) (place : Nat) (p : Periodicity) (levelA : Bool) (countries : Nat) : Nat :=
  if comp == .nonOlympicWorldChamp && countries < 16 then 0
  else
    let v := periodicityAdjust comp p (baseValue comp place)
    if levelA then v else v / 2

/-- Source: Portaria 103/2014 [corpo] art. 3 n.º 3 (vigor 2018-12-28). Prize per eligible athlete:
(3 × Pbase + Pbase × Nprat) / (4 × Nprat), rounded down to the euro. -/
def athletePrize (pbase nprat : Nat) : Nat := (3 * pbase + pbase * nprat) / (4 * nprat)

/-- Source: Portaria 103/2014 [corpo] art. 3 n.º 9 (vigor 2018-12-28). Base value of a record prize (absolute class,
Olympic/Paralympic events), cumulable with the n.º 4 prize and paid through the n.º 3 formula. -/
def recordBase (worldOlympicOrParalympic : Bool) : Nat := if worldOlympicOrParalympic then 15000 else 10000

/-- Source: Portaria 103/2014 [corpo] art. 3 n.º 8 (vigor 2018-12-28). In an individual sport with a team ranking,
the athlete receives the individual or the team prize, not both (read: the larger one). -/
def individualOrTeam (individual team : Nat) : Nat := max individual team

/-- A single athlete receives the whole base value. -/
theorem athletePrize_one (p : Nat) : athletePrize p 1 = p := by
  unfold athletePrize; omega

/-- The total paid to a team, before rounding, is Pbase × (3 + N) / 4: it grows with the team, but each member
receives at most the base value and more than a quarter of it. -/
theorem athletePrize_bounds (p n : Nat) (hn : 0 < n) :
    athletePrize p n ≤ p ∧ n * athletePrize p n ≤ p * (3 + n) / 4 ∧ p / 4 ≤ athletePrize p n := by
  unfold athletePrize
  have h4 : 0 < 4 * n := by omega
  refine ⟨?_, ?_, ?_⟩
  · apply Nat.div_le_of_le_mul
    have : 3 * p + p * n ≤ 4 * n * p := by
      have : 3 * p ≤ 3 * (n * p) := Nat.mul_le_mul_left 3 (Nat.le_mul_of_pos_left p hn)
      rw [Nat.mul_comm p n]; rw [Nat.mul_assoc]; omega
    rw [Nat.mul_comm (4 * n) p] at this ⊢; exact this
  · apply Nat.le_div_iff_mul_le (by omega) |>.mpr
    have h := Nat.div_mul_le_self (3 * p + p * n) (4 * n)
    have : n * ((3 * p + p * n) / (4 * n)) * 4 = (3 * p + p * n) / (4 * n) * (4 * n) := by
      rw [Nat.mul_comm n, Nat.mul_assoc, Nat.mul_comm n 4]
    rw [this]
    have e : p * (3 + n) = 3 * p + p * n := by rw [Nat.mul_add, Nat.mul_comm p 3]
    rw [e]; exact h
  · apply (Nat.le_div_iff_mul_le h4).mpr
    have : p / 4 * (4 * n) = (p / 4 * 4) * n := by rw [Nat.mul_comm 4 n, ← Nat.mul_assoc, Nat.mul_right_comm]
    rw [this]
    have h1 : p / 4 * 4 ≤ p := Nat.div_mul_le_self p 4
    have h2 : p / 4 * 4 * n ≤ p * n := Nat.mul_le_mul_right n h1
    omega

/-- On the whole table, applying the n.º 7 reduction before or after the n.º 5 halving gives the same base. -/
theorem art3_reductions_commute :
    ∀ c ∈ [Competition.olympicParalympicGames, .olympicWorldChamp, .olympicEuropeanChamp, .europeanGames,
      .universiade, .deaflympics, .worldGamesGAISF, .nonOlympicWorldChamp],
    ∀ pl ∈ [1, 2, 3], ∀ p ∈ [Periodicity.other, .biennial, .annual],
      periodicityAdjust c p (baseValue c pl) / 2 = periodicityAdjust c p (baseValue c pl / 2) := by decide

/-- Source: Portaria 103/2014 [corpo] art. 5 (vigor 2018-12-28). Global prize for the coaches / technical team: 50 %
of the base value of the classification, with the n.º 7 periodicity reduction; `withLevelAHalving` chooses whether
the n.º 5 reduction also applies. -/
def coachPrize (comp : Competition) (place : Nat) (p : Periodicity) (levelA withLevelAHalving : Bool)
    (countries : Nat) : Nat :=
  let v := if withLevelAHalving then adjustedBase comp place p levelA countries
    else adjustedBase comp place p true countries
  v / 2

/-- Source: Portaria 103/2014 [corpo] art. 4 n.º 1-2 (vigor 2018-12-28). Youth Olympic Games scholarship, in
milli-percent of the maximum tuition for the legal period of the 1st or 2nd cycle: 100 / 75 / 50 % by place,
halved for a team result. -/
def yogScholarship (place : Nat) (team : Bool) : Rate :=
  let r : Rate := match place with | 1 => 100000 | 2 => 75000 | 3 => 50000 | _ => 0
  if team then r / 2 else r

/-- Source: Portaria 103/2014 [corpo] art. 4 n.º 3 (vigor 2018-12-28). Youth world/European championship podium:
100 / 75 / 50 % of the maximum annual tuition of the year of the result (milli-percent of one annual tuition). -/
def youthPodiumScholarship : Nat → Rate
  | 1 => 100000 | 2 => 75000 | 3 => 50000 | _ => 0

/-- Source: Portaria 103/2014 [corpo] art. 4 n.º 4 (vigor 2018-12-28). Cumulated youth-podium scholarships, capped at
four annual tuitions. -/
def youthScholarshipTotal (places : List Nat) : Rate :=
  min ((places.map youthPodiumScholarship).foldl (· + ·) 0) 400000

/-- Source: Portaria 103/2014 [corpo] art. 4 n.º 5 (vigor 2018-12-28). The rights may be exercised within ten years
of the result. -/
def scholarshipExercisable (result day : Date) : Bool := decide (day ≤ addYears result 10)

/-- The cap binds from five gold medals on: five wins give four tuitions, not five. -/
theorem youth_cap_binds : youthScholarshipTotal [1, 1, 1, 1, 1] = 400000 ∧
    youthScholarshipTotal [1, 1, 1, 1] = 400000 ∧ youthScholarshipTotal [1, 2, 3] = 225000 := by decide

end Law.Acts.Varios.P1893
