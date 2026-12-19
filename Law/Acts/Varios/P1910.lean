import Law.Common

/-!
# Varios batch 1910: Portarias 202/2019, 48/2021, 64/2021; Decreto 2-C/2020; DLR 27/2004/M, 39/2016/M, 12/2021/M

## Articles formalized
* Portaria 202/2019 art. 10: the three pilot-project targets (collection 50 % of potential, recycling 97 %,
  recycled-plastic incorporation 50 %), each as a ratio test.
* Portaria 48/2021 art. 4: completeness of the request (n.º 2 a)-g)), the ceiling of the advance of funds at the 2021
  programming and its exceptional override (n.º 6), the 10-business-day eligibility confirmation (n.º 3), and the
  condition for submission to decision (n.º 4).
* Portaria 64/2021 [anexo] arts. 2, 5, 15: the 10-day window for the câmaras to express interest and the five
  territorial profiles; the minimum of 6 actions in the axes of the territory's profile; the financing ceiling of the
  action plan (net of revenues), the full-time exclusive coordinator and the 15-day CLAS opinion.
* Decreto 2-C/2020 arts. 4, 6, 32, 36, 46: who is under the special duty of protection and when they may circulate
  (purposes, work exception for n.º 1 b) outside sick leave, functional exemptions); the Ovar circulation ban and
  its exceptions, and the 3 m / masks / one-third rules for establishments; the 24-hour consultation of social
  partners; the one-third passenger cap and its air-transport exception; dispersal of gatherings above five persons
  and the one-third aggravation of both penalty limits.
* DLR 27/2004/M art. 14 and [anexo] arts. 4, 6, 7, 10, 12, 15: plans due by 30 November; statutory capital
  (5 000 000 EUR, 50 % paid up, 2 500 000 EUR within two years of registration); board composition (president + 2 or
  4 members), substitution order and the 3-year term counting the appointment year as complete; the 15 October /
  30 November plan calendar; quorum, casting vote and the 8-day veto suspension; the sole auditor's term (3 years,
  renewable once); the 10 % general reserve.
* DLR 39/2016/M arts. 5, 6, 16: the three eligibility profiles (weekly press, digital platforms, daily press with a
  platform), the staff-maintenance conditions (n.os 4-5); the exclusions (including advertising above 30 %); the
  monitoring committee's composition (7), quorum, casting vote, impediment and 30-day opinion.
* DLR 12/2021/M arts. 4, 8, 10, 15: 10-business-day reply to the Provedor; 10 years since graduation; 5-year
  mandate renewable once, 60-day notice of resignation; 30-business-day reply.

## Modelling choices and readings
* Money in integer cents, percentages tested by cross-multiplication on naturals (no rounding needed).
* Business-day deadlines take the number of business days already elapsed as input (holidays are outside the texts).
  Calendar-day deadlines use `Date.addDays`.
* Judgment facts ("devidamente fundamentadas", "necessárias e urgentes", "força maior", "imunodeprimidos ... de
  risco", "predominantemente religioso") are `Bool` inputs. "Nomeadamente" lists are open: an extra `Bool` input.
* Decreto 2-C/2020 art. 4 n.º 1 a) "maiores de 70 anos" is read as age (in completed years) strictly above 70.
* Portaria 202/2019 art. 10 n.º 1 a): the potential of collection is computed by the annex formula (not in this
  batch), so it is an input.
* Portaria 64/2021 [anexo] art. 5 n.º 2: the text does not list which axes correspond to which profile; the mapping
  is a parameter `axesOf`.
* Portaria 64/2021 [anexo] art. 15 n.º 3: "devendo ser consideradas ... as receitas geradas" is read as: the
  financing requested is the budget minus the revenues generated, and that net amount must not exceed the ceiling.
* DLR 27/2004/M [anexo] art. 6 n.º 3: "contando-se como completo o ano civil em que tenham sido nomeados" is read as:
  a 3-year term started in year `y` ends on 31 December of `y + 2`.
* DLR 27/2004/M [anexo] art. 10 n.º 2 "maioria dos membros" is read as more than half of the members in office.
* DLR 27/2004/M [anexo] art. 15 n.º 2: the 10 % applies only to positive results (a loss allocates nothing).
* DLR 39/2016/M art. 16 n.º 3 "quórum mínimo de metade da sua composição": present members `p` with `2p ≥ 7`, so at
  least 4 of the 7 (`quorum_seven_is_four`).
* Decreto 2-C/2020 art. 46 n.º 7: penalty limits are aggravated by one third, encoded as `x + x/3` on whole days
  (floor); the base frame comes from the penal law and is an input.

## Notes (not findings)
* Decreto 2-C/2020 art. 4 n.º 3 lets only persons under n.º 1 b) (chronically ill) circulate for work; a healthy
  person over 70 has no such exception unless n.º 4 or n.º 2 f) applies (`over70_cannot_commute_chronic_can`). This is
  the text's choice.
* DLR 27/2004/M art. 14 n.º 2 and [anexo] art. 7 n.º 2 c) both fix 30 November for sending the plans with the
  auditor's opinion (`plan_deadlines_agree`); art. 7 adds the internal 15 October step.
* DLR 27/2004/M [anexo] art. 4 n.º 2: the remaining 2 500 000 EUR is exactly the unpaid 50 % (`capital_consistent`).
* DLR 39/2016/M art. 5: a daily paper owning a platform qualifies under n.º 3 with 3 000 copies, while n.º 1 demands
  5 000 from any paper at least weekly (`daily_with_platform_needs_fewer_copies`); n.º 3 is a distinct track, not an
  inconsistency. n.º 5 expressly relaxes n.º 4 (75 % of staff, reduced incentive).
* Portaria 48/2021 art. 4 n.º 6 makes the ceiling of n.º 2 e) ("não pode exceder") overridable in exceptional cases;
  the exception is explicit, so not a finding.

## Findings
None.

## Left out
Purely organisational content: Portaria 64/2021 art. 2 n.os 1, 2, 4, art. 5 n.os 3, 5, 6, art. 15 n.os 1, 2, 4, 5
(contents and authorship of the plan, kept partly as `Bool`s); Decreto 2-C/2020 art. 6 n.os 3-4, art. 36 n.º 1 a)-d),
f), g), art. 46 n.os 1 a)-d), f), 2-6; DLR 27/2004/M art. 14 n.º 1, [anexo] art. 4 n.os 3-5, art. 7 n.os 1, 2 a)-b),
d)-r), 3, art. 10 n.º 3, art. 12 n.os 1, 4, 5, art. 15 n.os 3-4; DLR 39/2016/M art. 5 n.º 6, art. 16 n.º 2 b)-d), 5;
DLR 12/2021/M art. 4 n.os 1, 3, art. 8 n.os 2, 3, art. 15 n.os 1, 2. The reduction of n.º 5 of DLR 39/2016/M art. 5 is
left to a portaria.
-/

namespace Law.Acts.Varios.P1910

open Law

/-- `num / den ≥ pct %`, by cross-multiplication; false when `den = 0`. -/
def ratioAtLeast (num den pct : Nat) : Bool := den > 0 && pct * den ≤ 100 * num

/-! ## Portaria 202/2019 art. 10 -/

/-- Source: Portaria 202/2019 [decreto] art. 10 n.º 1 a) (vigor 1900-01-01). Collection target: packaging collected
reaches 50 % of the collection potential (the potential computed by the annex formula, an input). -/
def collectionTargetMet (collected potential : Nat) : Bool := ratioAtLeast collected potential 50

/-- Source: Portaria 202/2019 [decreto] art. 10 n.º 1 b) (vigor 1900-01-01). Recycling target 97 %: weight entering
the recycler (baling material excluded) over total weight collected under the incentive system. -/
def recyclingTargetMet (enteringRecyclerNetOfBaling totalCollected : Nat) : Bool :=
  ratioAtLeast enteringRecyclerNetOfBaling totalCollected 97

/-- Source: Portaria 202/2019 [decreto] art. 10 n.º 1 c) (vigor 1900-01-01). Incorporation target 50 %: recycled plastic
used in new beverage bottles over all plastic recycled under the incentive system. -/
def incorporationTargetMet (usedInNewBottles totalRecycled : Nat) : Bool :=
  ratioAtLeast usedInNewBottles totalRecycled 50

/-- Source: Portaria 202/2019 [decreto] art. 10 n.º 1 (vigor 1900-01-01). All three targets, assessed at the end of the
pilot project (n.º 2: revisable after a half-yearly evaluation, so the percentages are those currently in force). -/
def allTargetsMet (collected potential entering totalCollected used totalRecycled : Nat) : Bool :=
  collectionTargetMet collected potential && recyclingTargetMet entering totalCollected &&
    incorporationTargetMet used totalRecycled

/-- The recycling target tolerates a loss of at most 3 %: 100 t collected need at least 97 t at the recycler. -/
theorem recycling_96_of_100_fails : recyclingTargetMet 96 100 = false := by decide
theorem recycling_97_of_100_ok : recyclingTargetMet 97 100 = true := by decide

/-! ## Portaria 48/2021 art. 4 -/

/-- Source: Portaria 48/2021 [corpo] art. 4 n.º 2 (vigor 2021-07-02). Elements of the request. -/
structure Request48 where
  fullFundingByArt2Instruments : Bool
  description : Bool          -- a)
  programmeReference : Bool   -- b)
  cost : Bool                 -- c)
  programming2021AndMultiannual : Bool -- d)
  advanceRequested : Nat      -- e) cents (0 = none)
  programming2021 : Nat       -- d) cents, programming for 2021
  multiannualChargeStated : Bool -- f) (if applicable)
  sectoralMinisterApproval : Bool -- g)

/-- Source: Portaria 48/2021 [corpo] art. 4 n.º 2 e), n.º 6 (vigor 2021-07-02). The advance may not exceed the 2021
programming, unless in exceptional, duly substantiated situations. -/
def advanceWithinCeiling (r : Request48) (exceptionalJustified : Bool) : Bool :=
  decide (r.advanceRequested ≤ r.programming2021) || exceptionalJustified

/-- Source: Portaria 48/2021 [corpo] art. 4 n.º 2 (vigor 2021-07-02). The request is complete. -/
def requestComplete (r : Request48) (exceptionalJustified : Bool) : Bool :=
  r.fullFundingByArt2Instruments && r.description && r.programmeReference && r.cost &&
    r.programming2021AndMultiannual && r.multiannualChargeStated && r.sectoralMinisterApproval &&
    advanceWithinCeiling r exceptionalJustified

/-- Source: Portaria 48/2021 [corpo] art. 4 n.º 3 (vigor 2021-07-02). The managing entity or the Agência confirms
potential eligibility within 10 business days (input: business days elapsed since the request). -/
def eligibilityConfirmationOnTime (businessDaysElapsed : Nat) : Bool := businessDaysElapsed ≤ 10

/-- Source: Portaria 48/2021 [corpo] art. 4 n.º 4 (vigor 2021-07-02). Submitted for decision by the finance and
planning members of Government only when instructed under n.os 2 and 3. -/
def submittedForDecision (r : Request48) (exceptionalJustified eligibilityConfirmed : Bool) : Bool :=
  requestComplete r exceptionalJustified && eligibilityConfirmed

/-- Without the n.º 6 exception, an advance above the 2021 programming makes the request incomplete. -/
theorem advance_above_programming_blocks (r : Request48) (h : r.programming2021 < r.advanceRequested) :
    requestComplete r false = false := by
  have : decide (r.advanceRequested ≤ r.programming2021) = false := by simp; omega
  simp [requestComplete, advanceWithinCeiling, this]

/-! ## Portaria 64/2021 [anexo] arts. 2, 5, 15 -/

/-- Source: Portaria 64/2021 [anexo] art. 2 n.º 5 (vigor 2023-12-13). The five territorial profiles of the CLDS. -/
inductive Profile
  | unemployment | povertyExclusion | ageing | sociodemographicChange | socialEmergency
  deriving DecidableEq, Repr

/-- Source: Portaria 64/2021 [anexo] art. 2 n.º 3 (vigor 2023-12-13). The câmara expresses interest within 10 days
of being invited (and of knowing the indicators and criteria). -/
def interestOnTime (invited expressed : Date) : Bool := decide (expressed ≤ invited.addDays 10)

/-- Source: Portaria 64/2021 [anexo] art. 5 n.º 1 (vigor 2023-12-13). The four intervention axes. -/
inductive Axis | employment | childPoverty | ageingAutonomy | communityEmergency
  deriving DecidableEq, Repr

/-- Source: Portaria 64/2021 [anexo] art. 5 n.os 2, 4 (vigor 2023-12-13). At least 6 actions must belong to the axes
corresponding to the territory's profiles (`axesOf` maps a profile to its axes; the text does not fix it). Unfunded
actions (n.º 5) do not count. -/
def minActionsMet (axesOf : Profile → List Axis) (profiles : List Profile) (fundedActions : List Axis) : Bool :=
  (fundedActions.filter (fun a => profiles.any (fun p => (axesOf p).contains a))).length ≥ 6

/-- Source: Portaria 64/2021 [anexo] art. 15 n.º 3 (vigor 2023-12-13). Financing requested (budget minus revenues
generated by the CLDS) does not exceed the territory's maximum. Cents. -/
def financingWithinLimit (budget revenues maxForTerritory : Nat) : Bool := budget - revenues ≤ maxForTerritory

/-- Source: Portaria 64/2021 [anexo] art. 15 n.º 1 h) (vigor 2023-12-13). The technical coordinator is identified,
with CV and a declaration of full-time exclusive allocation. -/
def coordinatorOk (identified cv fullTime exclusive : Bool) : Bool := identified && cv && fullTime && exclusive

/-- Source: Portaria 64/2021 [anexo] art. 15 n.º 6 (vigor 2023-12-13). The CLAS opinion is issued within 15 days of
submission. -/
def clasOpinionOnTime (submitted issued : Date) : Bool := decide (issued ≤ submitted.addDays 15)

/-- Revenues can only help: more revenues never turn a compliant plan into a non-compliant one. -/
theorem revenues_monotone (b r r' m : Nat) (h : r ≤ r') (hok : financingWithinLimit b r m = true) :
    financingWithinLimit b r' m = true := by
  simp [financingWithinLimit] at *; omega

/-! ## Decreto 2-C/2020 art. 4 -/

/-- Source: Decreto 2-C/2020 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Purposes for which protected persons may
circulate; f) covers analogous activities and duly justified force majeure / necessity. -/
inductive Purpose
  | goodsServices | health | postBankInsurance | shortExercise | petWalk | analogousJustified
  | work | other
  deriving DecidableEq, Repr

/-- Source: Decreto 2-C/2020 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Functional exemptions (in the exercise of
functions). -/
inductive Role | healthSocialCivilProtection | securityMilitaryASAE | politicalMagistrateSocialPartner | none
  deriving DecidableEq, Repr

/-- Source: Decreto 2-C/2020 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Subject to the special duty of protection:
over 70, or immunodepressed / chronically ill considered at risk by the health authority. -/
def speciallyProtected (age : Nat) (chronicAtRisk : Bool) : Bool := age > 70 || chronicAtRisk

/-- Source: Decreto 2-C/2020 [decreto] art. 4 n.os 2-4 (vigor 1900-01-01). May the person circulate in public (or
equivalent private) ways for `p`? Collective physical activity is always prohibited under d). -/
def mayCirculate (age : Nat) (chronicAtRisk sickLeave : Bool) (role : Role) (inFunctions : Bool)
    (p : Purpose) (collectiveExercise : Bool) : Bool :=
  if !speciallyProtected age chronicAtRisk then true
  else if inFunctions && role != .none then true                -- n.º 4
  else match p with
    | .goodsServices | .health | .postBankInsurance | .petWalk | .analogousJustified => true
    | .shortExercise => !collectiveExercise
    | .work => chronicAtRisk && !sickLeave                       -- n.º 3
    | .other => false

/-- n.º 3 covers only n.º 1 b): a healthy 75-year-old may not circulate to work, a chronically ill one may. -/
theorem over70_cannot_commute_chronic_can :
    mayCirculate 75 false false .none false .work false = false ∧
    mayCirculate 75 true false .none false .work false = true := by decide

/-- On sick leave, a chronically ill person loses the work exception. -/
theorem sick_leave_blocks_work (age : Nat) :
    mayCirculate age true true .none false .work false = false := by
  simp [mayCirculate, speciallyProtected]

/-! ## Decreto 2-C/2020 art. 6 -/

/-- Source: Decreto 2-C/2020 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Reasons excepting from the Ovar ban
(a)-g)); `otherNecessaryUrgent` covers the open "nomeadamente" list. -/
inductive OvarReason
  | essentialGoods | healthCare | work | careDependants | emergencyShelter | judicialActs | postBankInsurance
  | otherNecessaryUrgent | none
  deriving DecidableEq, Repr

/-- Source: Decreto 2-C/2020 [decreto] art. 6 n.º 1 c) (vigor 1900-01-01). Circulation in, from or to Ovar is allowed
only for a necessary and urgent reason; commuting workers must carry the employer's declaration. -/
def ovarMayCirculate (r : OvarReason) (employerDeclaration : Bool) : Bool :=
  match r with
  | .none => false
  | .work => employerDeclaration
  | _ => true

/-- Source: Decreto 2-C/2020 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Establishment rules in Ovar: 3 m between
workstations, masks for all workers, common spaces at most 1/3 of capacity, limitation of work by persons over 60
or protected (d), unquantified, a `Bool`) and DGS norms. -/
def ovarEstablishmentCompliant (minDistanceCm : Nat) (allMasked : Bool) (commonOccupancy commonCapacity : Nat)
    (over60Limited dgsNorms : Bool) : Bool :=
  minDistanceCm ≥ 300 && allMasked && decide (3 * commonOccupancy ≤ commonCapacity) && over60Limited && dgsNorms

/-! ## Decreto 2-C/2020 art. 32 -/

/-- Source: Decreto 2-C/2020 [decreto] art. 32 n.º 1 (vigor 1900-01-01). BTE publication is suspended only for
Government labour acts whose publication could delay urgent COVID-19 measures. -/
def bteSuspended (laborActByGovernment publicationWouldDelay covidUrgent : Bool) : Bool :=
  laborActByGovernment && publicationWouldDelay && covidUrgent

/-- Source: Decreto 2-C/2020 [decreto] art. 32 n.º 2 (vigor 1900-01-01). When suspended, social partners are consulted
electronically with 24 hours to respond (input: hours since the consultation was sent). -/
def partnerResponseOnTime (hoursElapsed : Nat) : Bool := hoursElapsed ≤ 24

/-! ## Decreto 2-C/2020 art. 36 -/

/-- Source: Decreto 2-C/2020 [decreto] art. 36 n.º 1 e), n.º 2 (vigor 1900-01-01). Maximum passengers once the
one-third cap is determined: a third of the seats (floor); air transport is exempt in the cases set by despacho. -/
def maxPassengers (seats : Nat) (capDetermined isAir airExceptedByDespacho : Bool) : Nat :=
  if capDetermined && !(isAir && airExceptedByDespacho) then seats / 3 else seats

theorem bus_of_50_carries_16 : maxPassengers 50 true false false = 16 := by decide

/-! ## Decreto 2-C/2020 art. 46 -/

/-- Source: Decreto 2-C/2020 [decreto] art. 46 n.º 1 e) (vigor 2020-04-20). Gatherings above five persons are
dispersed, unless they are one household or fall under the exception of art. 5 n.º 1 t) (an input). -/
def gatheringToDisperse (persons : Nat) (sameHousehold art5tException : Bool) : Bool :=
  persons > 5 && !sameHousehold && !art5tException

/-- Source: Decreto 2-C/2020 [decreto] art. 46 n.º 7 (vigor 2020-04-20). Disobedience/resistance in violation of the
decree: both penalty limits aggravated by one third (input frame in days, floored). -/
def aggravatedFrame (minDays maxDays : Nat) : Nat × Nat := (minDays + minDays / 3, maxDays + maxDays / 3)

/-- The aggravation preserves the order of the limits. -/
theorem aggravated_frame_ordered (a b : Nat) (h : a ≤ b) :
    (aggravatedFrame a b).1 ≤ (aggravatedFrame a b).2 := by
  simp [aggravatedFrame]; have := Nat.div_le_div_right (c := 3) h; omega

/-- Exactly five persons is never dispersed. -/
theorem five_is_fine (h t : Bool) : gatheringToDisperse 5 h t = false := by simp [gatheringToDisperse]

/-! ## DLR 27/2004/M -/

/-- Source: DLR 27/2004/M [decreto] art. 14 n.º 2 (vigor 1900-01-01). Financial plans, with the auditor's opinion, go to
the Government members for finance and housing by 30 November of each year. -/
def plansDeadline (y : Nat) : Date := ⟨y, 11, 30⟩

/-- Source: DLR 27/2004/M [anexo] art. 7 n.º 2 c) (vigor 2015-08-14). Board sends draft plans to the auditor by
15 October and, with the auditor's opinion, to the Government members by 30 November. -/
def draftToAuditorDeadline (y : Nat) : Date := ⟨y, 10, 15⟩
/-- Source: DLR 27/2004/M [anexo] art. 7 n.º 2 c) (vigor 2015-08-14). Second step: to the tutelage by 30 November. -/
def draftToTutelageDeadline (y : Nat) : Date := ⟨y, 11, 30⟩

theorem plan_deadlines_agree (y : Nat) : plansDeadline y = draftToTutelageDeadline y := rfl

/-- The auditor gets 46 days between the two steps. -/
theorem auditor_window : (draftToAuditorDeadline 2025).addDays 46 = draftToTutelageDeadline 2025 := by decide +kernel

/-- Source: DLR 27/2004/M [anexo] art. 4 n.º 1 (vigor 1900-01-01). Statutory capital: 5 000 000 EUR (cents). -/
def statutoryCapital : Cents := 500000000
/-- Source: DLR 27/2004/M [anexo] art. 4 n.º 2 (vigor 1900-01-01). 50 % paid up; the remaining 2 500 000 EUR in cash
within two years of the definitive registration. -/
def paidUpRate : Rate := 50000
/-- Source: DLR 27/2004/M [anexo] art. 4 n.º 2 (vigor 1900-01-01). Remaining capital stated in the text (cents). -/
def remainingCapital : Cents := 250000000
/-- Source: DLR 27/2004/M [anexo] art. 4 n.º 2 (vigor 1900-01-01). Deadline: two years from definitive registration. -/
def remainingCapitalDeadline (registration : Date) : Date := ⟨registration.y + 2, registration.m, registration.d⟩

theorem capital_consistent :
    statutoryCapital * (100000 - paidUpRate) = remainingCapital * 100000 := by decide

/-- Source: DLR 27/2004/M [anexo] art. 6 n.º 1 (vigor 1900-01-01). Board: a president and two or four members. -/
def boardSizeValid (vogais : Nat) : Bool := vogais == 2 || vogais == 4

/-- Source: DLR 27/2004/M [anexo] art. 6 n.º 3 (vigor 1900-01-01). A 3-year term starting in year `y` (the appointment
year counting as complete) ends on 31 December of `y + 2`; renewable without limit; the member stays until
replacement or written cessation. -/
def termEnd (appointmentYear : Nat) : Date := ⟨appointmentYear + 2, 12, 31⟩

/-- Source: DLR 27/2004/M [anexo] art. 6 n.º 2 (vigor 1900-01-01). President's substitute: the designated member if
available, else the most senior available member, ties broken by greater age. Members as (id, seniority start day,
birth day): earlier = more senior / older. -/
def presidentSubstitute (designated : Option Nat) (available : Nat → Bool) (members : List (Nat × Nat × Nat)) :
    Option Nat :=
  match designated with
  | some d => if available d then some d else pick
  | none => pick
where
  pick : Option Nat :=
    let cands := members.filter (fun m => available m.1)
    (cands.foldl (fun acc m => match acc with
      | none => some m
      | some b => if m.2.1 < b.2.1 || (m.2.1 == b.2.1 && m.2.2 < b.2.2) then some m else some b) none).map (·.1)

/-- Equal seniority: the older member substitutes. -/
example : presidentSubstitute none (fun _ => true) [(1, 100, 50), (2, 100, 40)] = some 2 := by decide

/-- Source: DLR 27/2004/M [anexo] art. 10 n.º 2 (vigor 1900-01-01). Deliberations valid only with a majority of the
board present. -/
def boardQuorum (members present : Nat) : Bool := 2 * present > members

/-- Source: DLR 27/2004/M [anexo] art. 10 n.º 4 (vigor 1900-01-01). Outcome of a vote: the president (or substitute)
has the casting vote. -/
def boardVoteCarries (forV against : Nat) (presidentFor : Bool) : Bool :=
  forV > against || (forV == against && presidentFor)

/-- Source: DLR 27/2004/M [anexo] art. 10 n.os 4-6 (vigor 1900-01-01). A vetoed deliberation is suspended until the
regional secretary confirms the veto (deliberation ineffective) or 8 days elapse from knowledge without a ruling
(suspension ends). `daysSinceKnowledge`, `confirmed`: is the deliberation executory? `none` = still suspended,
`some false` = ineffective, `some true` = executory again. -/
def vetoStatus (daysSinceKnowledge : Nat) (ruling : Option Bool) : Option Bool :=
  match ruling with
  | some true => some false            -- veto confirmed: ineffective (n.º 6)
  | some false => some true            -- veto not upheld
  | none => if daysSinceKnowledge > 8 then some true else none

/-- With a 3-member board, two present suffice; with 5, three. -/
theorem quorum_sizes : boardQuorum 3 2 = true ∧ boardQuorum 3 1 = false ∧
    boardQuorum 5 3 = true ∧ boardQuorum 5 2 = false := by decide

/-- Source: DLR 27/2004/M [anexo] art. 12 n.os 2-3 (vigor 2013-07-30). The sole auditor (ROC or SROC, with a ROC/SROC
alternate) serves 3 years, renewable only once: total service at most 6 years. -/
def auditorAppointmentValid (isRoc alternateIsRoc : Bool) (priorTerms : Nat) : Bool :=
  isRoc && alternateIsRoc && priorTerms ≤ 1

/-- Source: DLR 27/2004/M [anexo] art. 12 n.º 2 (vigor 2013-07-30). Term length in years. -/
def auditorTermYears : Nat := 3

theorem auditor_max_six (k : Nat) (h : auditorAppointmentValid true true k = true) :
    (k + 1) * auditorTermYears ≤ 6 := by
  simp [auditorAppointmentValid, auditorTermYears] at *; omega

/-- Source: DLR 27/2004/M [anexo] art. 15 n.º 2 (vigor 1900-01-01). Minimum allocation to the general reserve: 10 % of
the year's results (when positive), in cents rounded up so the allocation is never below 10 %. -/
def minGeneralReserve (results : Int) : Int := if results > 0 then (results + 9) / 10 else 0

theorem reserve_at_least_tenth (r : Int) (h : r > 0) : 10 * minGeneralReserve r ≥ r := by
  simp [minGeneralReserve, h]; omega

/-! ## DLR 39/2016/M -/

/-- Source: DLR 39/2016/M [corpo] art. 5 (vigor 2024-12-20). Facts about a candidate publication/platform (last 12
months before the candidacy). -/
structure Media where
  seatedInMadeira : Bool
  regionalOrLocal : Bool
  generalInformation : Bool
  periodicityDays : Nat         -- interval between editions (1 = daily, 7 = weekly); press only
  ercYears : Nat                -- years of ERC registration (and uninterrupted edition for press)
  journalists : Nat
  fullTimeJournalists : Nat
  avgCirculation : Nat
  ownDailyContent : Bool        -- platforms
  ownsPlatform : Bool

/-- Source: DLR 39/2016/M [corpo] art. 5 n.º 1 (vigor 2024-12-20). Press track: at least weekly, 1 year ERC, 8
journalists (6 full-time), average circulation 5 000. -/
def eligiblePress (m : Media) : Bool :=
  m.seatedInMadeira && m.regionalOrLocal && m.generalInformation && decide (1 ≤ m.periodicityDays) &&
    decide (m.periodicityDays ≤ 7) && decide (m.ercYears ≥ 1) && decide (m.journalists ≥ 8) &&
    decide (m.fullTimeJournalists ≥ 6) && decide (m.avgCirculation ≥ 5000)

/-- Source: DLR 39/2016/M [corpo] art. 5 n.º 2 (vigor 2024-12-20). Digital-platform track: 1 year ERC, own daily
content, 4 journalists (2 full-time). -/
def eligiblePlatform (m : Media) : Bool :=
  m.seatedInMadeira && m.regionalOrLocal && m.generalInformation && decide (m.ercYears ≥ 1) && m.ownDailyContent &&
    decide (m.journalists ≥ 4) && decide (m.fullTimeJournalists ≥ 2)

/-- Source: DLR 39/2016/M [corpo] art. 5 n.º 3 (vigor 2024-12-20). Daily press that also owns a platform: daily, 1 year
ERC, 12 journalists (8 full-time), average circulation 3 000. -/
def eligibleDailyWithPlatform (m : Media) : Bool :=
  m.seatedInMadeira && m.ownsPlatform && m.regionalOrLocal && m.generalInformation && m.periodicityDays == 1 &&
    decide (m.ercYears ≥ 1) && decide (m.journalists ≥ 12) && decide (m.fullTimeJournalists ≥ 8) &&
    decide (m.avgCirculation ≥ 3000)

/-- Source: DLR 39/2016/M [corpo] art. 5 n.os 4-5 (vigor 2024-12-20). Staff condition: full support if the entity
commits to keep its staff; reduced support if it keeps at least 75 % for two years; otherwise none. -/
inductive Support | full | reduced | none deriving DecidableEq, Repr

/-- Source: DLR 39/2016/M [corpo] art. 5 n.os 4-5 (vigor 2024-12-20). Support level by staff retention. -/
def supportLevel (commitsToKeepAll : Bool) (staffBefore staffKeptTwoYears : Nat) : Support :=
  if commitsToKeepAll then .full
  else if 4 * staffKeptTwoYears ≥ 3 * staffBefore then .reduced else .none

/-- Source: DLR 39/2016/M [corpo] art. 6 (vigor 1900-01-01). Exclusion grounds a)-j); i) advertising above 30 % of the
edition space (average of the last 12 months, supplements included). -/
structure Exclusions where
  politicalOwner : Bool
  unionOrProfessionalOwner : Bool
  religious : Bool
  publicOwnerOrCapital : Bool
  concessionaire : Bool
  pornographicOrHate : Bool
  discriminatory : Bool
  notMainlyInMadeira : Bool
  advertisingSpace : Nat
  totalSpace : Nat
  notPress : Bool

/-- Source: DLR 39/2016/M [corpo] art. 6 (vigor 1900-01-01). Is the publication excluded? -/
def excluded (e : Exclusions) : Bool :=
  e.politicalOwner || e.unionOrProfessionalOwner || e.religious || e.publicOwnerOrCapital || e.concessionaire ||
    e.pornographicOrHate || e.discriminatory || e.notMainlyInMadeira ||
    decide (10 * e.advertisingSpace > 3 * e.totalSpace) || e.notPress

/-- Eligibility overall: some track of art. 5 and no exclusion of art. 6. -/
def supported (m : Media) (e : Exclusions) : Bool :=
  (eligiblePress m || eligiblePlatform m || eligibleDailyWithPlatform m) && !excluded e

/-- A daily paper with a platform, 12 journalists (8 full-time) and 4 000 copies qualifies under n.º 3, not n.º 1. -/
theorem daily_with_platform_needs_fewer_copies :
    let m : Media := ⟨true, true, true, 1, 1, 12, 8, 4000, false, true⟩
    eligibleDailyWithPlatform m = true ∧ eligiblePress m = false := by decide

/-- Source: DLR 39/2016/M [corpo] art. 16 n.º 1 (vigor 1900-01-01). Committee composition: 1 + 1 + 2 + 1 + 1 + 1. -/
def committeeSize : Nat := 1 + 1 + 2 + 1 + 1 + 1

/-- Source: DLR 39/2016/M [corpo] art. 16 n.º 3 (vigor 1900-01-01). Quorum: at least half of the composition. -/
def committeeQuorum (present : Nat) : Bool := 2 * present ≥ committeeSize

theorem quorum_seven_is_four : committeeQuorum 4 = true ∧ committeeQuorum 3 = false := by decide

/-- Source: DLR 39/2016/M [corpo] art. 16 n.os 1 a), 4 (vigor 1900-01-01). Opinion vote: members belonging to the entity
concerned do not vote; the president (communication-social representative) has the casting vote. -/
def opinionCarries (forV against : Nat) (presidentFor : Bool) : Bool :=
  forV > against || (forV == against && presidentFor)

/-- Source: DLR 39/2016/M [corpo] art. 16 n.º 2 a) (vigor 1900-01-01). Prior opinion within 30 days. -/
def committeeOpinionOnTime (received issued : Date) : Bool := decide (issued ≤ received.addDays 30)

/-! ## DLR 12/2021/M -/

/-- Source: DLR 12/2021/M [corpo] art. 4 n.º 2 (vigor 1900-01-01). Entities reply truthfully, in writing, within 10
business days of the Provedor's request. -/
def replyToProvedorOnTime (inWriting : Bool) (businessDaysElapsed : Nat) : Bool := inWriting && businessDaysElapsed ≤ 10

/-- Source: DLR 12/2021/M [corpo] art. 8 n.º 1 (vigor 2024-08-01). The Provedor must have graduated at least 10 years
before designation (preferably in veterinary medicine), with competence, experience and reputation (`Bool`s). -/
def provedorEligible (graduation designation : Date) (competent reputed : Bool) : Bool :=
  decide (⟨graduation.y + 10, graduation.m, graduation.d⟩ ≤ designation) && competent && reputed

/-- Source: DLR 12/2021/M [corpo] art. 10 n.os 1-2 (vigor 1900-01-01). Five-year mandate, renewable only once. -/
def mayBeReappointed (termsServed : Nat) : Bool := termsServed == 1

/-- Source: DLR 12/2021/M [corpo] art. 10 n.º 3 (vigor 1900-01-01). Resignation must be announced at least 60 days
before the effective date. -/
def resignationValid (announced effective : Date) : Bool := decide (announced.addDays 60 ≤ effective)

theorem provedor_max_ten (k : Nat) (h : k = 0 ∨ mayBeReappointed k = true) : (k + 1) * 5 ≤ 10 := by
  simp [mayBeReappointed] at h; omega

/-- Source: DLR 12/2021/M [corpo] art. 15 n.º 3 (vigor 1900-01-01). The Provedor answers a complaint within at most 30
business days. -/
def provedorAnswerOnTime (businessDaysElapsed : Nat) : Bool := businessDaysElapsed ≤ 30

end Law.Acts.Varios.P1910
