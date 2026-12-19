import Law.Common

/-!
# Varios batch 1881: Lei 6/2015 (entry into force), Lei 93/2017 (anti-discrimination: liability, coimas,
# procedure), Portaria 72/2001 anexo (AIBT Pinhal Interior forestry aid), Portaria 229-A/2008 anexo
# (compensatory allowances in less-favoured areas), Portaria 91/2020 (COVID-19 rent support)

## Articles formalized
* Lei 6/2015 art. 11 (entry into force the day after publication, 2015-01-16; art. 3 effective 90 days later).
* Lei 93/2017 art. 15 n.º 3-4 (nullity of discriminatory clauses, 5-year publication of judgments), art. 16
  (coima frames in IAS multiples, halving for attempt / negligence, admonition, accessory sanctions), art. 17
  (10-day forwarding duties), art. 19 (10-day hearing of the complainant), art. 20 (instruction deadlines),
  art. 21 (90 + 60 days of instruction, 15 + 15 days to decision), art. 22 (60 % / 40 % split of the coimas).
* Portaria 72/2001 anexo art. 4 (eligibility and ranking of silviculture projects), art. 10 n.º 3 (UTC meetings),
  art. 12 (where and when to apply), art. 15 (refusal, three budget periods, 31 July decision), art. 16 (30-day
  contract), art. 18 (60-day reformulation of QCA II applications), art. 19 (expenses since 1999-11-19).
* Portaria 229-A/2008 anexo art. 7 (eligibility), art. 8 (obligations, 5-year period), art. 10 n.º 2-5 (eligible
  forage and fallow areas, zone of the largest area), art. 12 (priority order, 15 October), art. 14 (force majeure),
  art. 15 (refusal, refunds, reductions), art. 16 (2007 applications, withdrawal).
* Portaria 91/2020 art. 2 (who is covered: income drop > 20 %, rent share >= 30 %, distance > 50 km).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent (`Rate`). Areas in m², livestock in milli-CN, economic size in milli-UDE.
  A density "x CN por hectare" is compared exactly: `cnMilli * 10 <= x * areaM2`.
* Day counts (Lei 93/2017 arts. 17-21, Portaria 229-A/2008 "dias úteis") are inputs counted by the caller under the
  applicable rule (Lei 93/2017 art. 26 sends to the CPA and DL 433/82 subsidiarily); we compare them to the limit.
* Calendar-day periods counted from a date (Lei 6/2015, Portaria 72/2001 arts. 16, 18, 19) exclude the start day:
  last day = start + n.
* Lei 93/2017 art. 16: IAS is a parameter; the frames are exact multiples. "reduzidos para metade" halves both
  limits; for an odd IAS in cents the half is kept exact by doubling the scale (`FrameX2`, units of half-cent).
* Portaria 72/2001 art. 4 n.º 1 is read as: fast-growing species, rotations < 20 years, AND (ecologically ill-adapted
  OR productivity < 50 % of the site estimate), with reconversion to other species. The list could also be read as
  three alternative conditions; we follow the comma/"ou" structure.
* Portaria 72/2001 art. 10 n.º 3 "periodicidade mínima de 30 dias" is read as "at least once every 30 days" (gaps
  between meetings <= 30 days). Read literally (minimum gap of 30 days) it would clash with "sempre que o coordenador
  considerar necessário"; recorded as a note.
* Portaria 229-A/2008 art. 7 n.º 2 derogates from n.º 1 c); art. 15 n.º 1 ("critérios ... do n.º 1 do artigo 7.º")
  is read with that derogation applied.
* Portaria 229-A/2008 art. 15 n.os 4-5: the reductions are added (5 % + 2,5 % per commitment) and applied to the base
  computed after n.os 6-7; exact result in units of 10⁻⁵ cent.
* Portaria 229-A/2008 art. 12 n.º 1 b)-d): "pelo menos 50 % da SAU" compared as `2 * area >= sau`.
* Portaria 91/2020 art. 2: "superior a 20 %" is strict, "igual ou superior a 30 %" inclusive, "superior a 50 km"
  strict. Which month's income enters the rent share is left to the caller.

## Findings
None.

## Notes (not findings)
* Portaria 72/2001 art. 15 n.º 5 and art. 12 n.º 1 a) refer to subactions c) and d) of art. 3 n.º 1, which the DB
  shows as revoked; only e) remains for n.º 5. Harmless dead reference.
* Portaria 72/2001 art. 18 n.º 2: "data da apresentação da candidatura" may be the original (QCA II) application or
  the reformulated one; the date is an input.
* Portaria 229-A/2008 art. 10 n.º 5: a tie between zones with equal largest area is not resolved by the text; we
  take the first listed (`largestZone`).
* Portaria 229-A/2008 art. 15 n.º 7 makes an over-declaration of CN cost twice the excess (`cn_overdeclared_double`).
* Lei 93/2017 art. 21: with the extension, opening of instruction to decision takes at most 180 days
  (`max_instruction_to_decision`).
* Lei 6/2015 art. 11 n.º 2: art. 3 takes effect on 2015-04-17 (`art3_effective_date`).

## Left out
Lei 93/2017 art. 15 n.os 1-2 (damages "nos termos gerais", judicial criteria: judgment), art. 20 n.º 2 (powers),
art. 17 n.º 4 (duty to report, no condition). Portaria 72/2001 art. 4 n.º 2 (analysis criteria: judgment).
Portaria 229-A/2008 art. 10 n.º 1 (amounts in anexo II, not in this batch's text) and n.º 3 (species details: input).
Triaged: Portaria 46/2015 art. 6 (spent transitional regime, applicable until 2020-03-16).
-/

namespace Law.Acts.Varios.P1881

open Law

/-! ## Lei 6/2015 -/

/-- Source: Lei 6/2015 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Publication date in DR n.º 11/2015 (header of the DB row). -/
def lei6Publication : Date := ⟨2015, 1, 16⟩

/-- Source: Lei 6/2015 [corpo] art. 11 n.º 1 (vigor 1900-01-01). The law enters into force the day after publication. -/
def lei6EntryIntoForce : Date := lei6Publication.addDays 1

/-- Source: Lei 6/2015 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Art. 3 takes effect 90 days after the entry into force. -/
def lei6Art3Effective : Date := lei6EntryIntoForce.addDays 90

theorem art3_effective_date : lei6Art3Effective = ⟨2015, 4, 17⟩ := by decide +kernel

/-- Source: Lei 6/2015 [corpo] art. 11 (vigor 1900-01-01). Whether art. 3 (resp. the rest of the law) applies on date `d`. -/
def lei6Applies (isArt3 : Bool) (d : Date) : Bool :=
  if isArt3 then decide (lei6Art3Effective ≤ d) else decide (lei6EntryIntoForce ≤ d)

/-! ## Lei 93/2017 -/

/-- Source: Lei 93/2017 [corpo] art. 15 n.º 3 (vigor 1900-01-01). A discriminatory contract clause is void; the injured party may demand amendment and keeps the right to damages. -/
structure ClauseEffect where
  clauseValid : Bool
  rightToAmendment : Bool
  damagesPreserved : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 93/2017 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Effect of a clause, discriminatory or not. -/
def clauseEffect (discriminatory : Bool) : ClauseEffect :=
  if discriminatory then ⟨false, true, true⟩ else ⟨true, false, false⟩

/-- Source: Lei 93/2017 [corpo] art. 15 n.º 4 (vigor 1900-01-01). A civil judgment against the discriminator, once final, stays published on the ACM site for five years from its publication `pub`. -/
def judgmentPublished (final : Bool) (pub d : Date) : Bool :=
  final && decide (pub ≤ d) && decide (d < ({ pub with y := pub.y + 5 } : Date))

/-- Offender type in Lei 93/2017 art. 16. -/
inductive Offender | natural | legal
  deriving DecidableEq, Repr

/-- A coima frame in units of half-cent (so that halving stays exact). -/
structure FrameX2 where
  lo : Int
  hi : Int
  deriving DecidableEq, Repr

/-- Source: Lei 93/2017 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Natural person: 1 to 10 times the IAS; n.º 2: legal person (public or private): 4 to 20 times. n.º 4: attempt and negligence halve both limits. Result in half-cents. -/
def coimaFrame (ias : Cents) (who : Offender) (attemptOrNegligence : Bool) : FrameX2 :=
  let (a, b) : Int × Int := match who with
    | .natural => (1, 10)
    | .legal => (4, 20)
  if attemptOrNegligence then ⟨a * ias, b * ias⟩ else ⟨2 * a * ias, 2 * b * ias⟩

/-- Source: Lei 93/2017 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Concrete coima `x` (half-cents) lies within the frame; n.º 3: recidivism is a factor in the concrete amount (not a frame change). -/
def coimaInFrame (ias : Cents) (who : Offender) (attemptOrNegligence : Bool) (x : Int) : Bool :=
  let f := coimaFrame ias who attemptOrNegligence
  decide (f.lo ≤ x) && decide (x ≤ f.hi)

/-- Source: Lei 93/2017 [corpo] art. 16 n.º 6 (vigor 1900-01-01). The coima may be replaced by an admonition when gravity is reduced and guilt justifies it; accessory sanctions (n.º 7) remain possible. -/
def admonitionAllowed (reducedGravity guiltJustifies : Bool) : Bool := reducedGravity && guiltJustifies

/-- Source: Lei 93/2017 [corpo] art. 16 n.º 5 (vigor 1900-01-01). For an omitted duty, paying the coima does not dispense performance if still possible. -/
def dutyStillOwed (omissionOffence stillPossible : Bool) : Bool := omissionOffence && stillPossible

/-- Source: Lei 93/2017 [corpo] art. 16 n.º 7 (vigor 1900-01-01). Accessory sanctions (DL 433/82) may be added to a coima, depending on gravity and guilt (judgment inputs). -/
def accessorySanctionPossible (coimaApplied graveEnough : Bool) : Bool := coimaApplied && graveEnough

theorem coima_frames_ordered (ias : Cents) (h : 0 ≤ ias) (w : Offender) (r : Bool) :
    (coimaFrame ias w r).lo ≤ (coimaFrame ias w r).hi := by
  unfold Cents at *
  cases w <;> cases r <;> simp [coimaFrame] <;> omega

/-- A negligent legal person faces the same maximum (10 IAS) as an intentional natural person, but a higher minimum. -/
theorem negligent_legal_vs_intentional_natural (ias : Cents) (h : 0 < ias) :
    (coimaFrame ias .legal true).hi = (coimaFrame ias .natural false).hi ∧
    (coimaFrame ias .legal true).lo > (coimaFrame ias .natural false).lo := by
  unfold Cents at *
  simp [coimaFrame]; omega

/-- Source: Lei 93/2017 [corpo] art. 17 n.º 2 (vigor 1900-01-01). A complaint lodged with another entity must be forwarded to the Comissão within at most 10 days. -/
def forwardToComissaoOnTime (daysElapsed : Nat) : Bool := daysElapsed ≤ 10

/-- Source: Lei 93/2017 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Complaints in labour, employment and self-employment matters go from the Comissão to the ACT within at most 10 days. -/
def mustForwardToACT (labourArea : Bool) : Bool := labourArea

/-- Source: Lei 93/2017 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Forwarding to the ACT is on time when done within 10 days. -/
def forwardToACTOnTime (daysElapsed : Nat) : Bool := daysElapsed ≤ 10

/-- Source: Lei 93/2017 [corpo] art. 19 n.º 2 (vigor 1900-01-01). When the president finds no sufficient grounds, the complainant has 10 days to respond; a decision may be taken only after that period. -/
def complaintDecisionAllowed (insufficientGrounds : Bool) (daysSinceNotice : Nat) (responded : Bool) : Bool :=
  !insufficientGrounds || responded || daysSinceNotice > 10

/-- Source: Lei 93/2017 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Within 5 days of opening, the ACM may request information/opinions (answer within 10 days, a) or inspections (within 20 days, b). Returns the answer period, if the request is timely. -/
def instructionRequestPeriod (inspection : Bool) (daysSinceOpening : Nat) : Option Nat :=
  if daysSinceOpening ≤ 5 then some (if inspection then 20 else 10) else none

/-- Source: Lei 93/2017 [corpo] art. 20 n.º 3 (vigor 1900-01-01). The defendant has 10 days to respond to the charges; n.º 4: 10 days on complementary evidence; n.º 5: the complainant 10 days when no conviction is reasonably possible. -/
def hearingPeriod : Nat := 10

/-- Source: Lei 93/2017 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Instruction lasts at most 90 days, extendable by at most 60 days in reasoned complex cases. -/
def instructionMaxDays (complexExtension : Bool) : Nat := if complexExtension then 90 + 60 else 90

/-- Source: Lei 93/2017 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Final report within 15 days of the end of instruction; n.º 3: decision by the comissão permanente within 15 days. Latest day (from opening) for the decision. -/
def latestDecisionDay (complexExtension : Bool) : Nat := instructionMaxDays complexExtension + 15 + 15

theorem max_instruction_to_decision : ∀ e, latestDecisionDay e ≤ 180 := by decide

/-- Source: Lei 93/2017 [corpo] art. 22 (vigor 1900-01-01). Share of the coimas: a) 60 % to the State, b) 40 % to the ACM (milli-percent). -/
def coimaShare (toState : Bool) : Rate := if toState then 60000 else 40000

theorem coima_shares_total : coimaShare true + coimaShare false = 100000 := by decide

/-! ## Portaria 72/2001 (anexo) -/

/-- Inputs for a substitution project under subactions a)/b) of art. 3. -/
structure Stand where
  fastGrowing : Bool
  rotationYears : Nat
  ecologicallyIllAdapted : Bool
  productionPermille : Nat  -- production as ‰ of the estimate for the site
  reconversionToOtherSpecies : Bool

/-- Source: Portaria 72/2001 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Eligible operations: substitution of fast-growing stands in rotations under 20 years that are ill-adapted or produce less than 50 % of the site estimate, aiming at reconversion to other species. -/
def standEligible (s : Stand) : Bool :=
  s.fastGrowing && s.rotationYears < 20 &&
  (s.ecologicallyIllAdapted || s.productionPermille < 500) && s.reconversionToOtherSpecies

/-- Area class of art. 4 n.º 3 a), in decreasing priority. -/
inductive AreaClass
  | regimeFlorestalParcial | agrupadaContinuaAssoc | agrupadaNaoContinuaAssoc | agrupadaViaAssoc
  | agrupadaOutra | restantes
  deriving DecidableEq, Repr

/-- Source: Portaria 72/2001 [anexo] art. 4 n.º 3 a) (vigor 1900-01-01). Priority rank (1 = highest) of the area class. -/
def AreaClass.rank : AreaClass → Nat
  | .regimeFlorestalParcial => 1 | .agrupadaContinuaAssoc => 2 | .agrupadaNaoContinuaAssoc => 3
  | .agrupadaViaAssoc => 4 | .agrupadaOutra => 5 | .restantes => 6

/-- Interventions scored in art. 4 n.º 3 b). -/
inductive Intervention
  | beneficiacaoDescontinuidade | rearborizacaoArdida | reconversao | arborizacaoDescontinuidade
  | freguesiaDesertificacao | outraBeneficiacao | outraArborizacao
  deriving DecidableEq, Repr

/-- Source: Portaria 72/2001 [anexo] art. 4 n.º 3 b) (vigor 1900-01-01). Points per intervention: 6, 5, 4, 3, 3, 2, 1. -/
def Intervention.points : Intervention → Nat
  | .beneficiacaoDescontinuidade => 6 | .rearborizacaoArdida => 5 | .reconversao => 4
  | .arborizacaoDescontinuidade => 3 | .freguesiaDesertificacao => 3 | .outraBeneficiacao => 2
  | .outraArborizacao => 1

/-- Source: Portaria 72/2001 [anexo] art. 4 n.º 3 b) (vigor 1900-01-01). Score: sum of points weighted by the area (m²) of each intervention. -/
def projectScore (items : List (Intervention × Nat)) : Nat :=
  items.foldl (fun acc p => acc + p.1.points * p.2) 0

/-- A project for ranking. -/
structure ForestProject where
  areaClass : AreaClass
  totalAreaM2 : Nat
  items : List (Intervention × Nat)

/-- Source: Portaria 72/2001 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Ranking key: area class; within class vi, areas over 10 ha first; then decreasing score. -/
def rankKey (p : ForestProject) : Nat × Nat × Int :=
  (p.areaClass.rank,
   (if p.areaClass = .restantes && p.totalAreaM2 > 100000 then 0 else 1),
   -(projectScore p.items : Int))

/-- Source: Portaria 72/2001 [anexo] art. 4 n.º 3 (vigor 1900-01-01). `p` is ranked strictly before `q`. -/
def ranksBefore (p q : ForestProject) : Bool :=
  let (a1, b1, c1) := rankKey p
  let (a2, b2, c2) := rankKey q
  a1 < a2 || (a1 == a2 && (b1 < b2 || (b1 == b2 && c1 < c2)))

/-- The area class dominates: a better class wins whatever the scores. -/
theorem area_class_dominates (p q : ForestProject) (h : p.areaClass.rank < q.areaClass.rank) :
    ranksBefore p q = true := by
  simp [ranksBefore, rankKey, h]

/-- Source: Portaria 72/2001 [anexo] art. 10 n.º 3 (vigor 1900-01-01). The UTC meets at least every 30 days (gaps in days between consecutive meetings), plus whenever the coordinator deems necessary. -/
def utcMeetingsCompliant (gaps : List Nat) : Bool := gaps.all (· ≤ 30)

/-- Subactions of art. 3 n.º 1 (letters a-k). -/
inductive Subaction | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

/-- Where to apply. -/
inductive Channel | ifadap | dra
  deriving DecidableEq, Repr

/-- Source: Portaria 72/2001 [anexo] art. 12 n.º 1 (vigor 2001-11-26). Applications for subactions a)-f) go to IFADAP, g)-k) to the competent DRA. -/
def applicationChannel : Subaction → Channel
  | .a | .b | .c | .d | .e | .f => .ifadap
  | _ => .dra

/-- Source: Portaria 72/2001 [anexo] art. 12 n.º 2 (vigor 2001-11-26). Subaction e) applications are due by 31 May of each year; others may be filed all year. -/
def applicationTimely (s : Subaction) (d : Date) : Bool :=
  if s = .e then decide (d ≤ ⟨d.y, 5, 31⟩) else true

/-- Source: Portaria 72/2001 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Applications not meeting the conditions are refused; n.º 4: also those not approved for lack of budget in three consecutive decision periods. -/
def applicationRefused (meetsConditions : Bool) (consecutiveBudgetRejections : Nat) : Bool :=
  !meetsConditions || consecutiveBudgetRejections ≥ 3

/-- Source: Portaria 72/2001 [anexo] art. 15 n.º 5 (vigor 1900-01-01). Decisions on subactions c), d), e) are due by 31 July of each year. -/
def decisionTimely (s : Subaction) (d : Date) : Bool :=
  if s = .c || s = .d || s = .e then decide (d ≤ ⟨d.y, 7, 31⟩) else true

/-- Source: Portaria 72/2001 [anexo] art. 16 n.º 1 (vigor 1900-01-01). The aid contract with IFADAP is concluded within 30 days of the approval decision. -/
def contractOnTime (approval signing : Date) : Bool :=
  decide (approval ≤ signing) && decide (signing ≤ approval.addDays 30)

/-- Source: Portaria 72/2001 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Undecided QCA II applications benefit if they meet the conditions and are reformulated within 60 days of the Regulation's entry into force. -/
def qca2Admissible (entry reformulated : Date) (meetsConditions undecided : Bool) : Bool :=
  undecided && meetsConditions && decide (reformulated ≤ entry.addDays 60)

/-- Source: Portaria 72/2001 [anexo] art. 18 n.º 2 (vigor 1900-01-01). For those applications, expenses from the application date are eligible. -/
def qca2ExpenseEligible (applicationDate expense : Date) : Bool := decide (applicationDate ≤ expense)

/-- Source: Portaria 72/2001 [anexo] art. 19 (vigor 1900-01-01). Expenses since 1999-11-19 on projects not yet filed may be eligible if the application is filed within 60 days of the entry into force. -/
def earlyExpenseEligible (entry application expense : Date) : Bool :=
  decide ((⟨1999, 11, 19⟩ : Date) ≤ expense) && decide (application ≤ entry.addDays 60)

/-! ## Portaria 229-A/2008 (anexo) -/

/-- Farm data for art. 7. -/
structure Farm where
  udeMilli : Nat            -- economic size, milli-UDE
  inLfa : Bool              -- wholly or partly in a less-favoured area
  sauM2 : Nat               -- total SAU
  sauLfaM2 : Nat            -- SAU in less-favoured area
  mountain : Bool           -- in a mountain zone
  cnMilli : Nat             -- grazing livestock, milli-CN
  agriAgroForestM2 : Nat    -- agricultural and agro-forestry surface
  forageM2 : Nat            -- forage surface
  withinFiveYears : Bool    -- within the 5-year period of art. 8 n.º 3
  rurisFirstPayment2003_05 : Bool

/-- Source: Portaria 229-A/2008 [anexo] art. 7 n.º 1 d) (vigor 2010-08-28). Stocking cap: 3 CN/ha of agricultural surface up to 2 ha SAU; above, 2 CN/ha of agricultural surface in mountain zones, 2 CN/ha of forage surface elsewhere. -/
def stockingOk (f : Farm) : Bool :=
  if f.sauM2 ≤ 20000 then f.cnMilli * 10 ≤ 3 * f.agriAgroForestM2
  else if f.mountain then f.cnMilli * 10 ≤ 2 * f.agriAgroForestM2
  else f.cnMilli * 10 ≤ 2 * f.forageM2

/-- Source: Portaria 229-A/2008 [anexo] art. 7 n.º 2 (vigor 2010-08-28). SAU condition: >= 1 ha in LFA (n.º 1 c), or, only within the 5-year period, >= 0,5 ha for RURIS 2003-2005 beneficiaries. -/
def sauOk (f : Farm) : Bool :=
  f.sauLfaM2 ≥ 10000 || (f.withinFiveYears && f.rurisFirstPayment2003_05 && f.sauLfaM2 ≥ 5000)

/-- Source: Portaria 229-A/2008 [anexo] art. 7 n.º 1 (vigor 2010-08-28). Cumulative eligibility: at most 40 UDE, in LFA, SAU condition, stocking cap. -/
def farmEligible (f : Farm) : Bool :=
  f.udeMilli ≤ 40000 && f.inLfa && sauOk f && stockingOk f

/-- Outside the 5-year period the derogation of n.º 2 plays no role. -/
theorem derogation_only_in_period (f : Farm) (h : f.withinFiveYears = false) :
    sauOk f = decide (f.sauLfaM2 ≥ 10000) := by
  simp [sauOk, h]

/-- Cliff at 2 ha SAU (mountain zone): the stocking cap drops from 3 to 2 CN/ha. -/
theorem stocking_cliff_at_2ha :
    let f : Farm := ⟨1000, true, 20000, 20000, true, 5000, 20000, 0, false, false⟩
    stockingOk f = true ∧ stockingOk { f with sauM2 := 20001 } = false := by decide

/-- Source: Portaria 229-A/2008 [anexo] art. 8 n.º 3 (vigor 2010-08-28). The duty to farm the LFA SAU (n.º 1 a) binds for five years counted from the year of the first compensatory payment. -/
def inFiveYearPeriod (firstPaymentYear year : Nat) : Bool :=
  firstPaymentYear ≤ year && year < firstPaymentYear + 5

/-- Source: Portaria 229-A/2008 [anexo] art. 8 n.º 4 (vigor 2010-08-28). After the period, eligible beneficiaries may apply yearly (consecutive or not). -/
def mayApplyAfterPeriod (firstPaymentYear year : Nat) (eligible : Bool) : Bool :=
  year ≥ firstPaymentYear + 5 && eligible

/-- Source: Portaria 229-A/2008 [anexo] art. 8 n.º 2 a) (vigor 2010-08-28). Natura 2000 (action 2.1.2): shrub weeds must not exceed 5 % of each parcel. -/
def weedsOk (weedM2 parcelM2 : Nat) : Bool := weedM2 * 100 ≤ 5 * parcelM2

/-- Source: Portaria 229-A/2008 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Forage areas are paid in proportion to own livestock using them, up to 1 ha per CN. -/
def eligibleForageM2 (forageM2 cnMilli : Nat) : Nat := min forageM2 (10 * cnMilli)

/-- Source: Portaria 229-A/2008 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Fallow is eligible up to three times the area sown with annual crops. -/
def eligibleFallowM2 (fallowM2 annualCropsM2 : Nat) : Nat := min fallowM2 (3 * annualCropsM2)

/-- Source: Portaria 229-A/2008 [anexo] art. 10 n.º 5 (vigor 1900-01-01). With several zones, the unit values are those of the zone with the largest eligible area (first such zone on ties). Input: (zone id, area). -/
def largestZone (zones : List (Nat × Nat)) : Option Nat :=
  (zones.foldl (fun (acc : Option (Nat × Nat)) z =>
    match acc with
    | none => some z
    | some b => if z.2 > b.2 then some z else some b) none).map (·.1)

/-- Inputs for art. 12 ranking. -/
structure Request where
  withinFiveYears : Bool
  sauM2 : Nat
  mountainNaturaM2 : Nat
  mountainM2 : Nat
  otherLfaNaturaM2 : Nat

/-- Source: Portaria 229-A/2008 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Priority class a)-e) (1 = highest). -/
def priorityClass (r : Request) : Nat :=
  if r.withinFiveYears then 1
  else if 2 * r.mountainNaturaM2 ≥ r.sauM2 then 2
  else if 2 * r.mountainM2 ≥ r.sauM2 then 3
  else if 2 * r.otherLfaNaturaM2 ≥ r.sauM2 then 4
  else 5

/-- Source: Portaria 229-A/2008 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Within a class, increasing SAU. `p` is ranked strictly before `q`. -/
def requestBefore (p q : Request) : Bool :=
  priorityClass p < priorityClass q || (priorityClass p == priorityClass q && p.sauM2 < q.sauM2)

/-- Source: Portaria 229-A/2008 [anexo] art. 12 n.º 4 (vigor 1900-01-01). The decision is communicated by 15 October of the year of the request. -/
def decisionCommunicatedOnTime (requestYear : Nat) (d : Date) : Bool :=
  decide (d ≤ ⟨requestYear, 10, 15⟩)

theorem period_requests_first (p q : Request) (hp : p.withinFiveYears = true)
    (hq : q.withinFiveYears = false) : requestBefore p q = true := by
  have h1 : priorityClass p = 1 := by simp [priorityClass, hp]
  have h2 : 2 ≤ priorityClass q := by
    simp only [priorityClass, hq, Bool.false_eq_true, if_false]
    split
    · omega
    split
    · omega
    split <;> omega
  simp [requestBefore, h1]; omega

/-- Force-majeure cases of art. 14 n.º 1 (each case's qualifying conditions are inputs). -/
inductive ForceMajeure
  | deathOrIncapacityBeneficiary | deathOrIncapacityFamily | expropriation | naturalDisaster
  | destructionOfAnimalBuildings | epizootic
  deriving DecidableEq, Repr

/-- Source: Portaria 229-A/2008 [anexo] art. 14 n.º 1 a) (vigor 1900-01-01). Incapacity qualifies only when longer than three months (also in b). -/
def incapacityQualifies (dead : Bool) (incapacityMonthsOver3 : Bool) : Bool := dead || incapacityMonthsOver3

/-- Source: Portaria 229-A/2008 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Communication within 10 working days of the event, or later if justified and accepted by IFAP. -/
def forceMajeureNotified (workingDays : Nat) (justifiedAndAccepted : Bool) : Bool :=
  workingDays ≤ 10 || justifiedAndAccepted

/-- Source: Portaria 229-A/2008 [anexo] art. 14 n.º 1 (vigor 1900-01-01). A notified force-majeure case releases from the art. 8 obligations without refund; n.º 3: full support for that year. -/
def releasedWithoutRefund (fm : Option ForceMajeure) (notified : Bool) : Bool := fm.isSome && notified

/-- Source: Portaria 229-A/2008 [anexo] art. 15 n.º 1 (vigor 2012-10-13). Failure of the art. 7 n.º 1 criteria (with the n.º 2 derogation) means refusal. -/
def requestRefused (f : Farm) : Bool := !farmEligible f

/-- Source: Portaria 229-A/2008 [anexo] art. 16 n.º 4 (vigor 2010-08-28). Beneficiaries in the 5-year period who stop applying because they no longer meet the stocking cap from 2011 may withdraw without refund. -/
def stockingWithdrawal (inPeriod lostStockingFrom2011 notifiedInTime : Bool) : Bool :=
  inPeriod && lostStockingFrom2011 && notifiedInTime

/-- Source: Portaria 229-A/2008 [anexo] art. 15 n.º 2 (vigor 2012-10-13). Breach of art. 8 n.º 1 a): within the 5-year period refund everything received since the first payment; n.º 3: after it, refund that year's support. Art. 14 and art. 16 n.º 4 release without refund. -/
def refundForFarmingBreach (inPeriod : Bool) (sinceFirst thisYear : Cents)
    (forceMajeureRelease withdrawal : Bool) : Cents :=
  if forceMajeureRelease || withdrawal then 0
  else if inPeriod then sinceFirst else thisYear

/-- Source: Portaria 229-A/2008 [anexo] art. 15 n.º 4 (vigor 2012-10-13). Breach of art. 8 n.º 1 b): 5 % reduction; n.º 5: 2,5 % per breached Natura 2000 commitment (a-c). -/
def reductionRate (waterPointsBreach : Bool) (naturaBreaches : Fin 4) : Rate :=
  (if waterPointsBreach then 5000 else 0) + 2500 * (naturaBreaches.val : Int)

/-- Source: Portaria 229-A/2008 [anexo] art. 15 n.º 4 (vigor 2012-10-13). Support after reductions, applied to the base computed after n.os 6-7; exact, in units of 10⁻⁵ cent. -/
def supportAfterReductions (base : Cents) (waterPointsBreach : Bool) (naturaBreaches : Fin 4) : Int :=
  scaled base 100000 - scaled base (reductionRate waterPointsBreach naturaBreaches)

theorem reduction_at_most_12_5 (b : Bool) (n : Fin 4) : reductionRate b n ≤ 12500 := by
  revert b n; decide

/-- Source: Portaria 229-A/2008 [anexo] art. 15 n.º 7 (vigor 2012-10-13). CN determined at control are further reduced by the excess of declared over determined CN. -/
def cnForPayment (declared determined : Nat) : Nat :=
  if declared > determined then determined - (declared - determined) else determined

theorem cn_overdeclared_double (declared determined : Nat) (h1 : determined < declared)
    (h2 : declared - determined ≤ determined) :
    declared - cnForPayment declared determined = 2 * (declared - determined) := by
  simp [cnForPayment, h1]; omega

/-- Source: Portaria 229-A/2008 [anexo] art. 16 n.º 1 (vigor 2010-08-28). The Regulation applies to 2007 requests; n.º 3: those use the CN table of anexo III instead of anexo I. -/
def cnTableAnnex (requestYear : Nat) : Nat := if requestYear = 2007 then 3 else 1

/-- Source: Portaria 229-A/2008 [anexo] art. 16 n.º 2 (vigor 2010-08-28). 2007 applicants may withdraw within 10 working days of the Regulation's publication (working days counted by the caller). -/
def withdrawal2007OnTime (workingDaysSincePublication : Nat) : Bool := workingDaysSincePublication ≤ 10

/-- Source: Portaria 229-A/2008 [anexo] art. 16 n.º 5 (vigor 2010-08-28). The art. 16 n.º 4 withdrawal is notified in writing within 10 working days after the application period, extendable on justification accepted by IFAP. -/
def stockingWithdrawalNotified (workingDaysAfterPeriod : Nat) (extensionAccepted : Bool) : Bool :=
  workingDaysAfterPeriod ≤ 10 || extensionAccepted

/-! ## Portaria 91/2020 -/

/-- Covered situations of art. 2 n.º 1 (d) revoked). -/
inductive RentCase | tenant | student | guarantor
  deriving DecidableEq, Repr

/-- Inputs for art. 2. -/
structure RentSituation where
  case : RentCase
  incomeBefore : Cents
  incomeAfter : Cents
  householdMonthlyIncome : Cents
  monthlyRent : Cents
  permanentResidence : Bool    -- a)
  distanceMetres : Nat         -- b): from the household's permanent residence
  forStudies : Bool            -- b)
  studentHasLabourIncome : Bool -- c)

/-- Source: Portaria 91/2020 [corpo] art. 2 n.º 1 (vigor 2021-02-03). Income drop strictly above 20 %. -/
def incomeDropOver20 (before after : Cents) : Bool := decide (5 * (before - after) > before)

/-- Source: Portaria 91/2020 [corpo] art. 2 n.º 1 a) (vigor 2021-02-03). Rent takes 30 % or more of the household's monthly income. -/
def rentShareAtLeast30 (rent household : Cents) : Bool := decide (10 * rent ≥ 3 * household)

/-- Source: Portaria 91/2020 [corpo] art. 2 n.º 1 (vigor 2021-02-03). The situation is covered: income drop > 20 % and rent share >= 30 %, plus a) permanent residence, b) studies more than 50 km from the household residence, c) guarantor of a student without labour income. -/
def covered (s : RentSituation) : Bool :=
  incomeDropOver20 s.incomeBefore s.incomeAfter &&
  rentShareAtLeast30 s.monthlyRent s.householdMonthlyIncome &&
  match s.case with
  | .tenant => s.permanentResidence
  | .student => s.forStudies && s.distanceMetres > 50000
  | .guarantor => !s.studentHasLabourIncome

/-- Exactly 20 % drop is not enough (strict threshold). -/
theorem exact_20_drop_not_covered : incomeDropOver20 100000 80000 = false := by decide

end Law.Acts.Varios.P1881
