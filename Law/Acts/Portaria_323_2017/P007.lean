import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 323/2017 (VITIS — vineyard restructuring and conversion aid), batch 007

## Articles formalized
Portaria 323/2017 [decreto] arts. 2 (wine campaign, financial year, «vinha estreme», area unit), 3 (scope: covered
bases and actions, exclusions), 5 (IFAP payment and reporting deadlines), 6 (applicant conditions, Douro origin rule,
group and «agrupada» joint applications), 8 (investment start ≥ 60 days after closing, technical conditions, Anexo I
exemption), 9 (opening window 15 Sept–5 Dec, ≥ 30-day submission period, optional per-beneficiary caps), 12 (changes
to applications: 15 June cut-off, minor changes, transfer of title, agrupada below 20 ha), 13 (execution and
payment-request deadlines, 80 % advance and guarantee, 2023 derogation), 14 (control shares, mismatched parcel rule),
16 (late-filing penalty, refusal, guarantee release on renunciation, area-difference reductions, support-system
reduction, re-scoring), 17 (30-day repayment term, default interest), 18 (guarantee waiver below € 500), 20
(five-year maintenance, organic, agrupada delivery duty and refund), 21 n.º 1 (transferred rights, 30 June 2018).
Nothing triaged.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); percentages of money are kept exact (`scaled`, 10⁻⁵ cent).
  Areas are `Nat` in m², i.e. units of 0,0001 ha — the four-decimal hectare precision of art. 2 b).
* A campaign is named by its starting year `y` (campanha y/y+1, 1 Aug y – 31 Jul y+1, art. 2 c)). «30 de junho
  da campanha a que se refere» (arts. 13, 12 «15 de junho») is read as that date in year `y+1`; the art. 16 n.º 1
  dates «30 de julho», «31 de julho a 30 de setembro» are read in the same year as the 30 June deadline.
* Art. 8 n.º 1 «a partir de 60 dias após o encerramento» read as start day ≥ closing day + 60
  calendar days. Art. 9 n.º 2 a) «não pode ser inferior a 30 dias» read as closing day ≥ opening
  day + 30. Both set the length of a period and do not pass. Other reading for the 30 days:
  working days.
* Arts. 13 n.º 3 b) and 17 n.º 2: the 45 and 30 days are periods of the administrative procedure:
  working days (Código do Procedimento Administrativo, art. 87), since the portaria sets no rule.
  Other reading: calendar days, the end passed from a Sunday or holiday. The end of art. 17 n.º 2
  stays an input.
* Art. 16 n.os 3–4 «após o prazo de três meses»: after the same day three months later (clamped to
  the month's last day), passed from a Sunday or holiday.
* Art. 12 n.º 2: the «casos excecionais» proviso is read as lifting only the 15 June date; «em qualquer caso» before
  the on-site control and no increase of aid bind always.
* Art. 14 n.º 6 a) read as (contiguous OR both in the application) AND same wine region.
* Art. 16 n.º 6: «diferença» is approved − determined area, measured against the approved area; the result of b) is
  clamped at 0. If the determined area exceeds the approved one, the approved area is used (aid cannot increase,
  art. 12 n.º 2). N.º 5's minimum-area proviso is an input.
* Judgment calls (IVV authorisations, «situações excecionais», «circunstâncias especiais», parecer requirements) are
  `Bool` inputs. Unit values and densities of Anexos III–IV are parameters.
* Anexo I minimum areas (0,30 / 0,50 / 2,0 ha) and Anexo III n.º 2.1 iv) / n.º 2.2 are defined locally from the DB.
* Art. 5 n.º 3 g) and j): the dates are for an act of the IFAP, and pass from a Sunday or holiday to
  the next working day (Código Civil, art. 279 e), `passaFim`). The other reading of g): 15 October
  does not pass, because it closes the financial year (`paymentDeadline_closes_finYear`).
* The last days of arts. 9 n.º 2 (5 December), 13 n.º 1 and 16 n.os 1–2 pass in the same way, and
  the days of delay of art. 16 n.º 1 a) are counted from the passed 30 June. The 30 July between
  its two penalties does not move: passing it would charge 31 % on a Monday, 31 July, more than
  the 30 % of b). Other reading: the delay is counted from 30 June itself.
* Art. 12 n.º 2: 15 June passes in the same way. «Não prorrogável» forbids an extension by decision;
  it does not change how the end is counted. The other reading: 15 June never passes.

## Findings
* Art. 20 n.º 5 with n.º 4 (depends on the reading): an agrupada member in breach must «devolver,
  por campanha em incumprimento, um terço do valor acrescido» (read as the joint-application uplift
  of Anexo III/IV n.º 2.2 that he received), while the delivery duty lasts «pelo prazo mínimo de
  cinco anos». No number sets a maximum.
  - If the refund has no limit, three campaigns of breach already return the whole uplift, and four
    or five demand 4/3 or 5/3 of it (`agrupadaRefundThirds`, `art20_refund_exceeds_uplift`).
  - If the amount received is its implicit limit, because one only gives back what one got, nobody
    returns more and the defect disappears; breaches in a fourth and fifth campaign then cost
    nothing more (`art20_capped_no_marginal_cost`).
  - If it is a penalty, going over the amount received is not a defect either. No definition encodes
    this last reading apart from the first.

## Notes (not findings)
* Art. 16 n.º 6 b): «superfície determinada … diminuída do dobro da diferença» reaches 0 once the difference is a
  third of the approved area, so the 50 % threshold of c) never changes the outcome (`art16_b_zero_from_one_third`).
  Also a cliff at 20 % (`art16_cliff_at_20pct`). Harmless: in (1/3, 1/2] both b) and c) give no aid.
* Art. 16 n.º 11 (−40 % without support system) has the same trigger as Anexo III n.º 2.1 iv) (−40 %); applied
  cumulatively the aid falls to 36 % instead of 60 % (`art16_n11_two_readings`). Read here as one reduction.
* Art. 13 n.º 1 b) fixes final-execution dates only for campaigns 2020/21–2022/23 (`art13_advance_no_deadline_after`);
  consistent with art. 1 n.º 1 (period 2019-2023), so not a gap in practice.
* Art. 12 n.º 4 a) refers to «alínea d) do número anterior», which is revoked; n.º 3 c) says «número anterior» for
  alínea b). Drafting slips with no effect.
* Art. 3 n.º 3 l) (second-hand materials excluded) is read as given effect by the forfait reduction of Anexo III
  2.1 iii) (−30 % for second-hand support materials); not modelled separately.

## Left out
Art. 2 definitions without a decidable condition (a, e–p, r, s); art. 5 competences other than the two dated
duties; art. 6 n.º 4 b) ii) recognition of consolidation projects; art. 9 n.os 3–5 (publication, platform);
art. 13 n.º 4 (extension by IFAP); art. 14 n.os 1–2, 5; art. 16 n.º 9 (refers to Portaria 101/2015); art. 17 n.º 3
(methods of recovery); art. 20 n.os 2, 3, 7 (general duties); art. 21 n.os 2–3 (n.º 2 extends art. 16 n.os 1–2 to
older campaigns; n.º 3 conditions decisions on EU funding).
-/

namespace Law.Acts.Portaria_323_2017.P007

open Law
open Law.Prazos (passaFim calendario cpaEnd ccOpen roll roll_ge)

/-- Area in m² (= 0,0001 ha, the four-decimal hectare of art. 2 b)). -/
abbrev Area := Nat

/-- `r` milli-percent of `x`, exact in 10⁻⁵ cent. -/
def pct (x : Cents) (r : Rate) : Int := scaled x r

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-! ## Art. 2 — Definitions -/

/-- Source: Portaria 323/2017 [decreto] art. 2 c) (vigor 2020-12-03). Starting year of the wine campaign containing
`t` (campaign y/y+1 runs 1 August y – 31 July y+1). -/
def campaignOf (t : Date) : Nat := if 8 ≤ t.m then t.y else t.y - 1

/-- Source: Portaria 323/2017 [decreto] art. 2 c) (vigor 2020-12-03). `t` lies in campaign y/y+1. -/
def inCampaign (y : Nat) (t : Date) : Bool := decide ((⟨y, 8, 1⟩ : Date) ≤ t ∧ t ≤ ⟨y + 1, 7, 31⟩)

/-- Source: Portaria 323/2017 [decreto] art. 2 d) (vigor 2020-12-03). Starting year of the financial year containing
`t` (16 October y – 15 October y+1). -/
def finYearOf (t : Date) : Nat :=
  if 10 < t.m ∨ (t.m = 10 ∧ 16 ≤ t.d) then t.y else t.y - 1

/-- Source: Portaria 323/2017 [decreto] art. 2 q) (vigor 2020-12-03). «Vinha estreme»: at most 20 scattered trees
per hectare (`area` in m², so trees/ha ≤ 20 ⇔ trees·10000 ≤ 20·area). -/
def vinhaEstreme (trees : Nat) (area : Area) : Bool := decide (trees * 10000 ≤ 20 * area)

/-! ## Art. 3 — Scope -/

/-- Source: Portaria 323/2017 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Basis on which the vineyard is restructured. -/
inductive Basis
  | parcel            -- n.º 1 a): existing vineyard parcel (wine grapes, DO/IG after the operation)
  | replantAuth       -- n.º 1 b)
  | replantRight      -- n.º 1 c)
  | newPlantAuth      -- n.º 3 a): excluded
  | transferredRight  -- n.º 3 b): rights by transfer (Portaria 700/2008) and their conversions
  | reserveRight      -- n.º 3 c): excluded
  deriving DecidableEq, Repr

/-- Source: Portaria 323/2017 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Kinds of operation. -/
inductive Action
  | varietalReplant                 -- n.º 2 a) i)
  | varietalGraft (estreme : Bool)  -- n.º 2 a) ii): only if parcels/talhões estremes
  | relocation                      -- n.º 2 b)
  | viticultureSystem               -- n.º 2 c) i)
  | landInfrastructure              -- n.º 2 c) ii): drainage, retaining walls
  | normalRenewal                   -- n.º 3 d)
  | currentManagement               -- n.º 3 e)
  | damageProtection                -- n.º 3 f)
  | windbreaks                      -- n.º 3 g)
  | accessRoadsLifts                -- n.º 3 h)
  | irrigation                      -- n.º 3 j)
  deriving DecidableEq, Repr

/-- Source: Portaria 323/2017 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Covered bases; transferred rights only
through the transitional rule of art. 21 (n.º 3 b)). The `parcel` case requires the n.º 1 a) conditions. -/
def basisCovered (b : Basis) (parcelConditions art21Covered : Bool) : Bool :=
  match b with
  | .parcel => parcelConditions
  | .replantAuth | .replantRight => true
  | .transferredRight => art21Covered
  | .newPlantAuth | .reserveRight => false

/-- Source: Portaria 323/2017 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Actions covered (n.º 2) versus excluded
(n.º 3 d)–h), j)). -/
def actionCovered : Action → Bool
  | .varietalReplant | .relocation | .viticultureSystem | .landInfrastructure => true
  | .varietalGraft e => e
  | _ => false

/-- Source: Portaria 323/2017 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Whole scope test: covered basis and action,
not a vineyard under 15 years (n.º 3 i), unless IVV authorises), applicant without illegal plantings (n.º 3 k)).
`vineAge = none` when there is no existing vineyard (planting on a right/authorisation). -/
def supportCovered (b : Basis) (a : Action) (parcelConditions art21Covered : Bool)
    (vineAge : Option Nat) (ivvAgeException hasIllegalPlantings : Bool) : Bool :=
  basisCovered b parcelConditions art21Covered && actionCovered a && !hasIllegalPlantings &&
    (match vineAge with
     | some n => decide (15 ≤ n) || ivvAgeException
     | none => true)

/-! ## Art. 5 — IFAP deadlines -/

/-- Source: Portaria 323/2017 [decreto] art. 5 n.º 3 g) (vigor 1900-01-01). Aid paid in year `y` is on time if paid
by 15 October of that year. -/
def ifapPaymentOnTime (y : Nat) (paid : Date) : Bool := decide (paid ≤ passaFim ⟨y, 10, 15⟩)

/-- 15 October 2023 is a Sunday. -/
example : [⟨2023, 10, 16⟩, ⟨2023, 10, 17⟩].map (ifapPaymentOnTime 2023) = [true, false] := by
  decide +kernel

/-- Source: Portaria 323/2017 [decreto] art. 5 n.º 3 j) (vigor 1900-01-01). IFAP sends IVV the Reg. 2016/1150 art. 19
n.º 2 data by 31 December of each year. -/
def ifapReportOnTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ passaFim ⟨y, 12, 31⟩)

/-- The 15 October payment deadline is the last day of a financial year (art. 2 d)): it closes the financial year
begun the previous 16 October, and the next day opens a new one. -/
theorem paymentDeadline_closes_finYear (y : Nat) :
    finYearOf ⟨y, 10, 15⟩ = y - 1 ∧ finYearOf ⟨y, 10, 16⟩ = y := by
  simp [finYearOf]

/-! ## Art. 6 — Applicants -/

/-- Source: Portaria 323/2017 [decreto] art. 6 n.º 1 (vigor 2020-12-03). Applicant conditions a)–i); the
«quando aplicável» items are required only when `…Needed`. -/
structure Applicant where
  ownerOrTitle : Bool          -- a) until the end of the art. 20 n.º 1 period, proved in iSIP before applying
  sivvUpdated : Bool           -- b)
  validReplantRights : Bool    -- c)
  ifapRegistered : Bool        -- d)
  isipUpdated : Bool           -- e)
  opinionsNeeded : Bool        -- f)
  opinionsPresented : Bool
  environmentalDeclaration : Bool  -- g)
  organicNeeded : Bool         -- h)
  organicDocs : Bool
  familyFarmNeeded : Bool      -- i)
  familyFarmTitle : Bool

/-- Source: Portaria 323/2017 [decreto] art. 6 n.º 1 (vigor 2020-12-03). All conditions met. -/
def Applicant.eligible (a : Applicant) : Bool :=
  a.ownerOrTitle && a.sivvUpdated && a.validReplantRights && a.ifapRegistered && a.isipUpdated &&
    (!a.opinionsNeeded || a.opinionsPresented) && a.environmentalDeclaration &&
    (!a.organicNeeded || a.organicDocs) && (!a.familyFarmNeeded || a.familyFarmTitle)

/-- Source: Portaria 323/2017 [decreto] art. 6 n.º 3 (vigor 2020-12-03). Any eligible authorisation may be used
whatever its origin (n.º 2), except that plantings in the Douro Demarcated Region need an authorisation originating
in that Region. -/
def authorisationUsable (destinationDouro originDouro : Bool) : Bool := !destinationDouro || originDouro

/-- Source: Portaria 323/2017 [decreto] art. 6 n.º 4 (vigor 2020-12-03). Kinds of application. -/
inductive AppKind
  | individual     -- a)
  | group          -- b) i)
  | consolidation  -- b) ii)
  | agrupada       -- b) iii)
  deriving DecidableEq, Repr

/-- Source: Portaria 323/2017 [decreto] art. 6 n.º 4 b) i) (vigor 2020-12-03). Group application: three or more
growers, contiguous parcels, each grower's parcels meeting Anexo I, and no grower above 50 % of the total area
(`areas` per grower, m²). -/
def groupValid (areas : List Area) (contiguous annexIOk : Bool) : Bool :=
  decide (3 ≤ areas.length) && contiguous && annexIOk && areas.all (fun a => decide (2 * a ≤ areas.sum))

/-- Source: Portaria 323/2017 [decreto] art. 6 n.º 4 b) iii) (vigor 2020-12-03). Minimum total area of an agrupada:
20 ha (m²). -/
def agrupadaMinArea : Area := 200000

/-- Source: Portaria 323/2017 [decreto] art. 6 n.º 4 b) iii) (vigor 2020-12-03). Agrupada: five or more growers,
contiguous or not, any individual area, total ≥ 20 ha, production delivered to a winemaking association or company
that represents them. -/
def agrupadaValid (areas : List Area) (deliversToRepresentative : Bool) : Bool :=
  decide (5 ≤ areas.length) && decide (agrupadaMinArea ≤ areas.sum) && deliversToRepresentative

/-! ## Art. 8 — Eligibility of investments (with Anexo I) -/

/-- Source: Portaria 323/2017 [anexo] art. Anexo I n.º 1.2 (vigor 2020-12-03). Minimum restructured parcel (or set of
contiguous parcels): 0,30 ha, except applications made only of historic vineyards. -/
def minAreaParcel : Area := 3000
/-- Source: Portaria 323/2017 [anexo] art. Anexo I n.º 1.3 (vigor 2020-12-03). Regrafted / overgrafted parcels: 0,50 ha. -/
def minAreaGrafted : Area := 5000
/-- Source: Portaria 323/2017 [anexo] art. Anexo I n.º 1.4 (vigor 2020-12-03). Restructured parcels in joint
applications: 2,0 ha. -/
def minAreaJoint : Area := 20000

/-- Source: Portaria 323/2017 [decreto] art. 8 n.º 1 (vigor 2020-12-03). An investment is eligible if begun at least
60 days after the closing of the application period, unless IVV authorises an earlier start. -/
def startEligible (closing start : Date) (ivvAuthorised : Bool) : Bool :=
  ivvAuthorised || decide (closing.toDays + 60 ≤ start.toDays)

/-- Source: Portaria 323/2017 [decreto] art. 8 n.º 4 (vigor 2020-12-03). Anexo I parcel limits do not apply to
consolidation-project and agrupada applications. -/
def annexIApplies : AppKind → Bool
  | .consolidation | .agrupada => false
  | _ => true

/-- Source: Portaria 323/2017 [decreto] art. 8 n.º 2 (vigor 2020-12-03). Technical conditions: Anexo I minimum areas
(unless exempt by n.º 4), estreme parcels after restructuring, minimum densities of Anexos III/IV, take rates of the
complementary rules, and certified material (n.º 2 b)) or, exceptionally with IVV authorisation, unclassified
material of autochthonous varieties (n.º 3). -/
def applicationConditions (k : AppKind) (meetsAnnexI estreme meetsMinDensity takeRatesOk materialOk : Bool) :
    Bool :=
  (!annexIApplies k || meetsAnnexI) && estreme && meetsMinDensity && takeRatesOk && materialOk

/-- Source: Portaria 323/2017 [decreto] art. 8 n.º 3 (vigor 2020-12-03). Propagation material admissible. -/
def materialOk (certified ivvException autochthonous : Bool) : Bool :=
  certified || (ivvException && autochthonous)

/-! ## Art. 9 — Calls for applications -/

/-- Source: Portaria 323/2017 [decreto] art. 9 n.º 2 (vigor 2021-01-15). The yearly call opens between 15 September
and 5 December. -/
def openingOk (y : Nat) (opening : Date) : Bool :=
  decide ((⟨y, 9, 15⟩ : Date) ≤ opening ∧ opening ≤ passaFim ⟨y, 12, 5⟩)

/-- 5 December 2021 is a Sunday. -/
example : [⟨2021, 12, 6⟩, ⟨2021, 12, 7⟩].map (openingOk 2021) = [true, false] := by
  decide +kernel

/-- Source: Portaria 323/2017 [decreto] art. 9 n.º 2 a) (vigor 2021-01-15). Submission period of at least 30 days
(extensions under n.º 4 only lengthen it). -/
def submissionPeriodOk (opening closing : Date) : Bool := decide (opening.toDays + 30 ≤ closing.toDays)

/-- Source: Portaria 323/2017 [decreto] art. 9 n.º 6 (vigor 2021-01-15). Optional caps per beneficiary and campaign
(area eligible; loss-of-revenue amount); `none` = no cap set in the call. -/
def withinCap (cap : Option Nat) (x : Nat) : Bool :=
  match cap with
  | some c => decide (x ≤ c)
  | none => true

/-- Arts. 8 n.º 1 + 9 n.º 2: without IVV authorisation, no investment of a call opened in year `y` can start before
14 December of that year (15 Sept + 30 days + 60 days). -/
theorem earliest_investment_start (y : Nat) (opening closing start : Date)
    (ho : (⟨y, 9, 15⟩ : Date).toDays ≤ opening.toDays)
    (hp : submissionPeriodOk opening closing = true) (hs : startEligible closing start false = true) :
    (⟨y, 12, 14⟩ : Date).toDays ≤ start.toDays := by
  simp [submissionPeriodOk, startEligible, Date.toDays] at *
  omega

/-! ## Art. 12 — Changes to applications -/

/-- Source: Portaria 323/2017 [decreto] art. 12 n.º 2 (vigor 2020-12-03). A change to an approved application of
campaign y/y+1 is admissible only by 15 June y+1 (non-extendable, save exceptional cases accepted by IVV and IFAP),
always before the on-site control, and never increasing the aid. -/
def changeAdmissible (y : Nat) (submitted : Date)
    (exceptional beforeOnSiteControl increasesAid : Bool) : Bool :=
  (exceptional || decide (submitted ≤ passaFim ⟨y + 1, 6, 15⟩)) && beforeOnSiteControl &&
    !increasesAid

/-- 15 June 2025 is a Sunday. -/
example : [⟨2025, 6, 16⟩, ⟨2025, 6, 17⟩].map (changeAdmissible 2024 · false true false) =
    [true, false] := by
  decide +kernel

/-- Source: Portaria 323/2017 [decreto] art. 12 n.º 4 (vigor 2020-12-03). Minor changes (no change request needed). -/
inductive MinorChange
  | varieties (purelyVarietal : Bool)  -- a): only for an exclusively varietal reconversion
  | rootstocks                        -- b)
  | spacing (reducesAid : Bool)       -- c): only if it does not reduce the aid

/-- Source: Portaria 323/2017 [decreto] art. 12 n.º 4 (vigor 2020-12-03). Whether the change is minor. -/
def MinorChange.isMinor : MinorChange → Bool
  | .varieties v => v
  | .rootstocks => true
  | .spacing r => !r

/-- Source: Portaria 323/2017 [decreto] art. 12 n.º 3 a) (vigor 2020-12-03). Transfer of title: the transferee must
qualify, keep the approval conditions and take over the obligations, and land in a score class at or above the
pro-rata class. Returns `none` if refused, else whether the approved aid is recomputed (only if the new score is
lower than the initial one). -/
def transferOutcome (qualifies keepsConditions assumesObligations : Bool) (newClass proRataClass : Nat)
    (newScore initialScore : Nat) : Option Bool :=
  -- classes numbered with higher = better
  if qualifies && keepsConditions && assumesObligations && decide (proRataClass ≤ newClass) then
    some (decide (newScore < initialScore))
  else none

/-- Source: Portaria 323/2017 [decreto] art. 12 n.º 3 b) (vigor 2020-12-03). An agrupada fallen below 20 ha may be
reformulated by members who have not yet filed a payment request restoring the missing area; otherwise (n.º 3 c))
it loses eligibility. -/
def agrupadaAfterChange (areaAfter restoredArea : Area) : Bool :=
  decide (agrupadaMinArea ≤ areaAfter + restoredArea)

/-! ## Art. 13 — Execution and payment requests -/

/-- Source: Portaria 323/2017 [decreto] art. 13 n.º 1 a) (vigor 2023-08-30). Full execution and payment request by
30 June of the campaign (y+1). -/
def executionDeadline (y : Nat) : Date := passaFim ⟨y + 1, 6, 30⟩

/-- 30 June 2024 is a Sunday. -/
example : executionDeadline 2023 = ⟨2024, 7, 1⟩ := by decide +kernel

/-- Source: Portaria 323/2017 [decreto] art. 13 n.º 1 b) (vigor 2023-08-30). Advance: 80 % of the approved aid. -/
def advanceRate : Rate := 80000

/-- Source: Portaria 323/2017 [decreto] art. 13 n.º 1 b) (vigor 2023-08-30). Advance amount (exact, 10⁻⁵ cent); the
guarantee in favour of IFAP is of the same amount. -/
def advanceAmount (approved : Cents) : Int := pct approved advanceRate

/-- Source: Portaria 323/2017 [decreto] art. 13 n.º 1 b) (vigor 2023-08-30). Final execution and final payment
request deadline for an advanced operation, by campaign: 2020/21 and 2021/22 → 30 June 2023; 2022/23 → 15 October
2023; other campaigns: none stated. -/
def advanceFinalDeadline (y : Nat) : Option Date :=
  if y = 2020 ∨ y = 2021 then some (passaFim ⟨2023, 6, 30⟩)
  else if y = 2022 then some (passaFim ⟨2023, 10, 15⟩)
  else none

/-- 15 October 2023 is a Sunday. -/
example : advanceFinalDeadline 2022 = some ⟨2023, 10, 16⟩ := by decide +kernel

/-- Source: Portaria 323/2017 [decreto] art. 13 n.º 1 c) (vigor 2023-08-30). Derogation: if the deadlines cannot be
met, at least 3 % of the investment is executed by 15 October 2023 and an extension is requested, full execution (and
payment request, or final payment request after an advance) may run to 30 June 2024.

`executedPct` is in milli-percent, by the end of 15 October 2023, which passes to the 16th. -/
def derogationDeadline (executedPct : Rate) (extensionRequested : Bool) : Option Date :=
  if 3000 ≤ executedPct && extensionRequested then some (passaFim ⟨2024, 6, 30⟩) else none

/-- 30 June 2024 is a Sunday. -/
example : derogationDeadline 3000 true = some ⟨2024, 7, 1⟩ := by decide +kernel

/-- Source: Portaria 323/2017 [decreto] art. 13 n.º 2 (vigor 2023-08-30). A payment request may be filed only after
the planting declarations are filed in SIvv. -/
def paymentRequestAdmissible (plantingDeclared : Bool) : Bool := plantingDeclared

/-- Source: Portaria 323/2017 [decreto] art. 13 n.º 3 b) (vigor 2023-08-30). The advance guarantee is released within
45 days of the on-site control showing full execution; `none` while not fully executed. -/
def guaranteeReleaseBy (control : Date) (fullyExecuted : Bool) : Option Date :=
  if fullyExecuted then some (Date.ofDays (cpaEnd calendario false control.toDays 45)) else none

/-- 45 calendar days from 2 October 2026 would end on 16 November. -/
example : guaranteeReleaseBy ⟨2026, 10, 2⟩ true = some ⟨2026, 12, 9⟩ := by decide +kernel

/-- Art. 13 n.º 1 b) sets no final-execution date for advanced operations of campaigns from 2023/24 on (or before
2020/21); consistent with the 2019-2023 period of art. 1. -/
theorem art13_advance_no_deadline_after (y : Nat) (h : 2023 ≤ y ∨ y < 2020) : advanceFinalDeadline y = none := by
  unfold advanceFinalDeadline
  split
  · omega
  · split
    · omega
    · rfl

/-! ## Art. 14 — Control -/

/-- Source: Portaria 323/2017 [decreto] art. 14 n.º 3 (vigor 1900-01-01). On-site control before the operations may
be limited to 5 % of the requests. -/
def controlShareBefore : Rate := 5000
/-- Source: Portaria 323/2017 [decreto] art. 14 n.º 4 (vigor 1900-01-01). After execution, 100 % of applications. -/
def controlShareAfter : Rate := 100000

/-- Source: Portaria 323/2017 [decreto] art. 14 n.º 6 (vigor 1900-01-01). Vineyard planted on a reference parcel
other than the applied one is supportable only if, cumulatively: the parcels are contiguous or both in the
application, in the same wine region; the beneficiary farms both; and, inside a protected area, an opinion of the
competent bodies is filed. -/
def mismatchSupportable (contiguous bothInApplication sameRegion beneficiaryFarmsBoth inProtectedArea
    opinionFiled : Bool) : Bool :=
  (contiguous || bothInApplication) && sameRegion && beneficiaryFarmsBoth && (!inProtectedArea || opinionFiled)

/-! ## Art. 16 — Non-compliance -/

/-- Source: Portaria 323/2017 [decreto] art. 16 n.º 1 (vigor 2023-08-30). Penalty on a payment request of campaign
y/y+1 filed after the 30 June deadline of art. 13 n.º 1 a): 1 % per day of delay up to 30 July, 30 % from 31 July to
30 September; `none` = refused (n.º 2, after 30 September). N.º 13: n.º 1 does not apply to requests filed between
1 July and 30 September 2023. -/
def latePenalty (y : Nat) (filed : Date) : Option Rate :=
  let Y := y + 1
  if filed ≤ executionDeadline y then some 0
  else if roll (ccOpen calendario) (⟨Y, 9, 30⟩ : Date).toDays < filed.toDays then none
  else if Y = 2023 then some 0
  else if filed ≤ ⟨Y, 7, 30⟩ then
    some (1000 * ((filed.toDays - (executionDeadline y).toDays : Nat) : Int))
  else some 30000

/-- Thirty days of delay end on 31 July when 30 June is a Sunday: 30 July 2024 costs 29 %. -/
example : [⟨2024, 7, 1⟩, ⟨2024, 7, 2⟩, ⟨2024, 7, 30⟩, ⟨2024, 7, 31⟩].map (latePenalty 2023) =
    [some 0, some 1000, some 29000, some 30000] := by
  decide +kernel

/-- 30 September 2029 is a Sunday: a request of 1 October is not yet refused. -/
example : [⟨2029, 10, 1⟩, ⟨2029, 10, 2⟩].map (latePenalty 2028) = [some 30000, none] := by
  decide +kernel

/-- A day up to 31 July of year `y+1` is not after the passed 30 September. -/
theorem before_refusal (y m d : Nat)
    (h : (⟨y + 1, m, d⟩ : Date).toDays ≤ (⟨y + 1, 9, 30⟩ : Date).toDays) :
    ¬ roll (ccOpen calendario) (⟨y + 1, 9, 30⟩ : Date).toDays < (⟨y + 1, m, d⟩ : Date).toDays :=
  Nat.not_lt.mpr (Nat.le_trans h (roll_ge _ _))

/-- When 30 June does not move, the per-day scale meets the flat rate: filing on 30 July costs
exactly 30 %, the same as 31 July (no cliff). -/
theorem latePenalty_continuous_if_june30_stands (y : Nat) (hy : y + 1 ≠ 2023)
    (h : executionDeadline y = ⟨y + 1, 6, 30⟩) :
    latePenalty y ⟨y + 1, 7, 30⟩ = some 30000 ∧ latePenalty y ⟨y + 1, 7, 31⟩ = some 30000 := by
  have n30 := before_refusal y 7 30 (by simp [Date.toDays])
  have n31 := before_refusal y 7 31 (by simp [Date.toDays])
  have h30 : (⟨y + 1, 7, 30⟩ : Date).toDays - (⟨y + 1, 6, 30⟩ : Date).toDays = 30 := by
    simp [Date.toDays]
  simp only [latePenalty, h, n30, n31, hy, h30, le_iff, Date.key, if_false]
  repeat' split
  all_goals first | omega | exact ⟨rfl, rfl⟩

/-- When 30 June does not move, filing one day late (1 July) costs 1 %. -/
theorem latePenalty_july1_if_june30_stands (y : Nat) (hy : y + 1 ≠ 2023)
    (h : executionDeadline y = ⟨y + 1, 6, 30⟩) :
    latePenalty y ⟨y + 1, 7, 1⟩ = some 1000 := by
  have n1 := before_refusal y 7 1 (by simp [Date.toDays])
  have h1 : (⟨y + 1, 7, 1⟩ : Date).toDays - (⟨y + 1, 6, 30⟩ : Date).toDays = 1 := by
    simp [Date.toDays]
  simp only [latePenalty, h, n1, hy, h1, le_iff, Date.key, if_false]
  repeat' split
  all_goals first | omega | rfl

/-- Source: Portaria 323/2017 [decreto] art. 16 n.º 3 (vigor 2023-08-30). Renouncing the advance: the financial
compensation is returned and the guarantee released at 95 %, or 85 % if renouncing after three months from the
request. -/
def releaseOnRenouncingAdvance (afterThreeMonths : Bool) : Rate := if afterThreeMonths then 85000 else 95000

/-- Source: Portaria 323/2017 [decreto] art. 16 n.º 4 (vigor 2023-08-30). Renouncing execution after payment: the
compensation and the advance are repaid and the guarantee released at 90 %, or 80 % after three months from payment. -/
def releaseOnRenouncingExecution (afterThreeMonths : Bool) : Rate := if afterThreeMonths then 80000 else 90000

/-- The same day `k` months later, clamped to the last day of the month (reading of «prazo de três meses»). -/
def plusMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 323/2017 [decreto] art. 16 n.º 3 (vigor 2023-08-30). Whether a renunciation on `r` is after the
three-month term counted from `start` (request date for n.º 3, payment date for n.º 4). -/
def afterThreeMonths (start r : Date) : Bool := decide (passaFim (plusMonths start 3) < r)

/-- Three months from 15 August 2026 end on Sunday, 15 November. -/
example : [⟨2026, 11, 16⟩, ⟨2026, 11, 17⟩].map (afterThreeMonths ⟨2026, 8, 15⟩) =
    [false, true] := by
  decide +kernel

/-- Source: Portaria 323/2017 [decreto] art. 16 n.º 6 (vigor 2023-08-30). Area on which aid is computed, from the
approved and the controlled (determined) area: difference ≤ 20 % → determined area; > 20 % and ≤ 50 % → determined
area minus twice the difference (floored at 0); > 50 % → no aid. N.º 5: 0 if the minimum areas are not met. -/
def aidArea (approved determined : Area) (meetsMinimum : Bool) : Nat :=
  let det := min approved determined
  let diff := approved - det
  if !meetsMinimum then 0
  else if diff * 100 ≤ 20 * approved then det
  else if diff * 100 ≤ 50 * approved then det - 2 * diff
  else 0

/-- Cliff at the 20 % boundary: on 1 ha approved, 0,8000 ha determined is paid on 0,8000 ha, but 0,7999 ha on
0,3997 ha. -/
theorem art16_cliff_at_20pct : aidArea 10000 8000 true = 8000 ∧ aidArea 10000 7999 true = 3997 := by decide

/-- Rule b) already yields nothing once the difference reaches a third of the approved area, so the 50 % threshold
of c) never changes the result. -/
theorem art16_b_zero_from_one_third (A D : Nat) (hD : D ≤ A) (h : A ≤ 3 * (A - D)) (m : Bool) :
    aidArea A D m = 0 := by
  simp only [aidArea, Nat.min_eq_right hD]
  unfold Area at *
  split
  · rfl
  · split
    · omega
    · split
      · omega
      · rfl

/-- Source: Portaria 323/2017 [decreto] art. 16 n.º 10 (vigor 2023-08-30). An investment started before the art. 8
n.º 1 date excludes the parcel from aid. -/
def parcelExcluded (closing start : Date) (ivvAuthorised : Bool) : Bool := !startEligible closing start ivvAuthorised

/-- Source: Portaria 323/2017 [decreto] art. 16 n.º 11 (vigor 2023-08-30). Support system not installed where the
training system needs one: −40 % of the parcel's aid. -/
def noSupportReduction : Rate := 40000

/-- Source: Portaria 323/2017 [anexo3] art. Anexo III n.º 2.1 iv) (vigor 2020-12-03). «Instalação da vinha» values
reduced by 40 % if the support system was not installed where it applies. -/
def annexNoSupportReduction : Rate := 40000

/-- Source: Portaria 323/2017 [decreto] art. 16 n.º 11 (vigor 2023-08-30). Parcel aid after n.º 11 (exact, 10⁻⁵
cent); `cumulative` applies the Anexo III 2.1 iv) reduction as well. -/
def aidAfterSupportRule (aid : Cents) (supportApplies installed cumulative : Bool) : Int :=
  if supportApplies && !installed then
    if cumulative then aid * (100000 - noSupportReduction) * (100000 - annexNoSupportReduction) / 100000
    else pct aid (100000 - noSupportReduction)
  else pct aid 100000

/-- Same trigger, two readings: one 40 % cut leaves 60 % of the aid; art. 16 n.º 11 on top of Anexo III 2.1 iv)
leaves 36 %. -/
theorem art16_n11_two_readings (aid : Cents) :
    aidAfterSupportRule aid true false false = pct aid 60000 ∧
    aidAfterSupportRule aid true false true = pct aid 36000 := by
  simp only [aidAfterSupportRule, noSupportReduction, annexNoSupportReduction, pct, scaled]
  simp
  omega

/-- Source: Portaria 323/2017 [decreto] art. 16 n.º 12 (vigor 2023-08-30). Score class after re-scoring for unmet
priority criteria. -/
inductive ScoreClass | approved | proRata | unfunded
  deriving DecidableEq, Repr

/-- Source: Portaria 323/2017 [decreto] art. 16 n.º 12 (vigor 2023-08-30). Aid after re-scoring: full, at the
pro-rata rate, or none (`proRataRate` in milli-percent). -/
def aidAfterRescoring (aid : Cents) (c : ScoreClass) (proRataRate : Rate) : Int :=
  match c with
  | .approved => pct aid 100000
  | .proRata => pct aid proRataRate
  | .unfunded => 0

/-! ## Art. 17 — Recovery -/

/-- Source: Portaria 323/2017 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Undue amounts are repaid within 30 days of
notification. -/
def repaymentDays : Nat := 30

/-- Source: Portaria 323/2017 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Days of default interest for repayment on
`paid`, the term ending on `termEnd` (default: 30 working days after notification). -/
def defaultInterestDays (notified paid : Date)
    (termEnd : Date := Date.ofDays (cpaEnd calendario false notified.toDays repaymentDays)) : Nat :=
  paid.toDays - termEnd.toDays

/-- 30 calendar days from 2 October 2026 would end on 1 November. -/
example : defaultInterestDays ⟨2026, 10, 2⟩ ⟨2026, 11, 16⟩ = 0 := by decide +kernel

/-! ## Art. 18 — Guarantee waiver -/

/-- Source: Portaria 323/2017 [decreto] art. 18 n.º 1 (vigor 1900-01-01). No guarantee (Portaria 348/2015 art. 9
n.º 6) is required when it would be below € 500; n.º 2: the applicant then gives a written undertaking to pay the
equivalent amount. Returns whether a guarantee must be lodged. -/
def guaranteeRequired (amount : Cents) : Bool := decide (50000 ≤ amount)

/-- Source: Portaria 323/2017 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Formal cover is in place: a guarantee, or
below € 500 the written undertaking. -/
def coverInPlace (amount : Cents) (guaranteeLodged writtenUndertaking : Bool) : Bool :=
  if guaranteeRequired amount then guaranteeLodged else writtenUndertaking

/-! ## Art. 20 — Obligations -/

/-- Source: Portaria 323/2017 [decreto] art. 20 n.º 1 (vigor 2020-12-03). Minimum maintenance: five years after the
planting campaign; for planting campaign y/y+1 the duty runs to the end of campaign y+5/y+6 (31 July y+6). -/
def maintenanceEnd (plantingCampaign : Nat) : Date := ⟨plantingCampaign + 6, 7, 31⟩

/-- Source: Portaria 323/2017 [decreto] art. 20 n.º 1 (vigor 2020-12-03). Ceasing normal exploitation on `ceased`
breaches the duty unless due to expropriation or officially confirmed sanitary uprooting. N.º 6 applies the same to
organic parcels leaving the organic mode. -/
def maintenanceBreached (plantingCampaign : Nat) (ceased : Date) (expropriation sanitaryUprooting : Bool) : Bool :=
  decide (ceased ≤ maintenanceEnd plantingCampaign) && !expropriation && !sanitaryUprooting

/-- Source: Portaria 323/2017 [anexo3] art. Anexo III n.º 2.2 (vigor 2020-12-03). Joint applications: «Instalação da
vinha» values increased by 10 %. -/
def jointUplift : Rate := 10000

/-- Source: Portaria 323/2017 [decreto] art. 20 n.º 4 (vigor 2020-12-03). Agrupada members must deliver their
production to the representative for at least five campaigns after planting. -/
def agrupadaDeliveryCampaigns : Nat := 5

/-- Source: Portaria 323/2017 [decreto] art. 20 n.º 5 (vigor 2020-12-03). Refund owed by an agrupada member, in
thirds of a cent: one third of the uplift received per campaign of non-delivery (at most five campaigns). -/
def agrupadaRefundThirds (uplift : Cents) (campaignsInBreach : Nat) : Int :=
  uplift * (min campaignsInBreach agrupadaDeliveryCampaigns : Nat)

/-- Finding (depends on the reading): with no limit to the refund of art. 20 n.º 5, three campaigns
of breach return the whole uplift and five demand 5/3 of it. If the amount received is the implicit
limit, or the refund is a penalty, the defect disappears. -/
theorem art20_refund_exceeds_uplift (u : Cents) (hu : 0 < u) :
    agrupadaRefundThirds u 3 = 3 * u ∧ agrupadaRefundThirds u 5 > 3 * u := by
  unfold agrupadaRefundThirds agrupadaDeliveryCampaigns Cents at *
  have e3 : ((min 3 5 : Nat) : Int) = 3 := rfl
  have e5 : ((min 5 5 : Nat) : Int) = 5 := rfl
  rw [e3, e5]
  constructor <;> omega

/-- If the refund is capped at the uplift received, campaigns of breach beyond the third cost nothing. -/
theorem art20_capped_no_marginal_cost (u : Cents) (hu : 0 ≤ u) (k : Nat) (hk : 3 ≤ k) :
    min (agrupadaRefundThirds u k) (3 * u) = min (agrupadaRefundThirds u 3) (3 * u) := by
  unfold agrupadaRefundThirds agrupadaDeliveryCampaigns Cents at *
  have e3 : ((min 3 5 : Nat) : Int) = 3 := rfl
  have h1 : (3 : Int) ≤ ((min k 5 : Nat) : Int) := by omega
  have h2 : u * 3 ≤ u * ((min k 5 : Nat) : Int) := Int.mul_le_mul_of_nonneg_left h1 hu
  rw [e3, Int.min_eq_right (by omega), Int.min_eq_right (by omega)]

/-! ## Art. 21 — Transitional rule -/

/-- Source: Portaria 323/2017 [decreto] art. 21 n.º 1 (vigor 2019-07-17). Replanting rights obtained by transfer
(Portaria 700/2008) and their conversions are covered if a payment or advance request is filed by 30 June 2018. -/
def transferredRightCovered (requestFiled : Option Date) : Bool :=
  match requestFiled with
  | some d => decide (d ≤ ⟨2018, 6, 30⟩)
  | none => false

end Law.Acts.Portaria_323_2017.P007
