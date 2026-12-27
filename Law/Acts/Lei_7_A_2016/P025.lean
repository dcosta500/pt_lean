import Law.Common
import Law.Prazos.Suspensos

/-!
# Lei 7-A/2016 (Orçamento do Estado para 2016), budget execution, public employment and local finance

## Articles formalized
* 3 (cativações): captive shares (reserve 100 %, projects 12,5 %, agrupamento 02 15 %), the n.º 2 exemptions,
  the extra 15 % on reinforcements (n.º 4), the n.º 10 exclusion test (average costs < 1 500 000 € over three
  years), and the n.º 13 extra cativação of what exceeds 2 % over the 2015 execution, with the n.º 14/15 exceptions.
  An entity excluded by n.º 10 has no cativação under n.º 1 or n.º 13 and no n.º 4 requirement
  (`excluded_never_captive`).
* 8: Polis allocation, authorization and cap of 6 000 000 €.
* 9 n.º 6: the two fixed transfers (150 000 € to Justice, 246 800 € to AMA).
* 11: retention of transfers (eligible creditors, cap of 5 % of the annual transfer for the regions, municipalities
  only under Lei 73/2013, retention for late information).
* 23: exceptional extension of mobility to 31-12-2016 (agreement, opinion for cedência de interesse público).
* 24 n.º 1: two-year extension of the notaries' licence when requested in 2016.
* 26: hiring rule of public higher-education institutions (remuneration ceiling, project hires, exceptional opinion
  with cumulative requirements, exclusion of military/police institutions, nullity).
* 27: FCT hiring of doctorates (400 contracts, 13 450 000 €, year 2016).
* 31 n.º 2: debt growth of public companies limited to 3 %.
* 32 n.º 3-4: retention of up to 20 % of transfers for failure to inform DGAL, restored the following month.
* 35: service-acquisition contracts (cap at 2015 values, prior opinion and its exemptions, 10 000 € threshold,
  30-day communication, nullity).
* 37 n.º 2: sustainability factor of pending 2013 requests (2013 regime unless 2014 more favourable).
* 38: relevance of pre-retirement periods (contributions, age 55 limit).
* 39: the four grounds for passage to reserve / pre-retirement (incl. 36 years of service and 55 years of age).
* 40: transfers to the autonomous regions (LFRA arts. 48 and 49).
* 41: borrowing of the autonomous regions (no net increase, exempt loans while debt ≤ 50 % of GDP n-1,
  75 000 000 € consolidation debt).
* 44: municipal and parish shares in State taxes (FEF, FSM, IRS, parish general grant and its
  breakdown), and the deadline of n.º 6 d) to request the pay of parish presidents on the permanent
  regime.
* 46 n.º 2: cap on own-revenue forecasts (85 % of the two-year average) for entities with arrears.
* 47: debt-settlement plans of local authorities (60 days, at most five years, FAM exception for
  municipalities). N.º 3 is stated here only: agreements between municipalities and creditors to pay
  debts recognised in a final judgment are excluded from Lei 73/2013 art. 49 n.º 7 c).

## Modelling choices and readings
* Money in cents; percentages in milli-percent; products `Cents × Rate` are kept exact (units of 10⁻⁵ cent).
  Where the statute gives a cap as a percentage of an amount, the comparison is done exactly by cross-multiplying.
* Judgment facts ("razões excecionais", "relevante interesse público", "motivo que lhes seja imputável", authorizations
  and opinions) are `Bool` inputs.
* 3 n.º 10: "custos médios inferiores a 1 500 000 € nos últimos três anos" is read as the arithmetic mean of the three
  annual costs, so the test is `sum < 4 500 000 €` (exact).
* 3 n.º 10: "que não recebam transferências (...), cujas receitas próprias não provenham de um
  direito atribuído pelo Estado, ou que apresentem (...) custos médios inferiores a": the first two
  conditions are read together and the third as an alternative (`excludedFromArt3`). The other
  reading takes each of the three alone (`excludedFromArt3Alt`, `excluded_readings_differ`).
* 3 n.º 2 a): "receitas próprias, nelas se incluindo as transferências da FCT (...), inscritas nos
  orçamentos dos serviços e fundos autónomos das áreas da educação e ciência (...)": "inscritas" is
  read as qualifying the own-revenue expenditure, so only those bodies are exempt (`exempts2`). The
  other reading takes it to qualify the FCT transfers alone, so any own revenue is exempt
  (`captiveAnyOwnRevenue`, `own_revenue_readings_differ`).
* 3 n.º 13: the 02 appropriation left after the 15 % of n.º 1 c) is compared with 102 % of the 2015 execution;
  the excess is captive. `extra13_positive_iff` shows the extra cativação bites exactly when the initial 02
  appropriation exceeds 120 % of the 2015 execution, and `available_after_13` that the usable amount is then
  `min(85 % initial, 102 % execution 2015)`.
* 11 n.º 2 and 32 n.º 3: the percentage caps floor to the cent (the text does not say how to round).
* 23 n.º 2: "situações de mobilidade cujo termo ocorra até à entrada em vigor" has no lower bound. Reading A
  (literal) covers any mobility already ended at 31-03-2016; reading B only those whose end fell in 2016.
  `mobility_readings_differ` gives the exact case (end in 2015). Entry into force: art. 218 (day after publication
  on 2016-03-30).
* 31 n.º 2: n.º 1 excludes the hospitals EPE; whether the exclusion extends to n.º 2 is a flag
  (`hospitalExclusionExtends`).
* 35 n.º 12: "até ao montante anual de 10 000 €" is read as ≤.
* 35 n.º 16: the 30 days run in calendar days from the celebration or renewal (the statute gives no
  other trigger), and an end on a Sunday or holiday passes to the next working day (Código Civil,
  art. 279 e)). The other reading counts working days (CPA art. 87) and ends later. It binds only
  entities within n.º 3 or n.º 5; a narrower reading leaves n.º 12 and 14, which except from the
  n.º 5 opinion, to n.º 5 entities alone.
* 37 n.º 2: "mais favorável" is compared on the resulting pension amounts (inputs).
* 40: the LFRA art. 49 n.º 3 percentage (55/40/25/0 % by GDP per capita brackets) is encoded so the art. 40 amounts can
  be checked: `cohesionFund_is_40pct` shows that both n.º 2 amounts are 40 % of the n.º 1 amounts rounded to the
  euro, i.e. both regions were placed in the 0,90-0,95 bracket.
* 41 n.º 3: "as Regiões Autónomas dos Açores e da Madeira podem contrair dívida fundada ... até ao limite de 75 000 000 €"
  is read either per region or jointly; `consolidation_readings_differ`.
* 44 n.º 1 c): the transfer is the municipality's participation of 5 % (column 5 of map XIX) times
  the deliberated percentage over 5 %. The database does not have the figures of map XIX. The words
  "indicada na coluna 7" can go with "percentagem" or with "participação"; with the second, the
  amount to use is the one in column 7, and the calculation is the same.
* 44 n.º 6 d): «até ao final do 2.º trimestre de 2016» is 30 June, a Thursday, for an act
  (`passaFim`). Which parishes are those of Lei 169/99 art. 27 n.os 1 and 2 is not decided here.
* 46 n.º 2: the extraordinary revenue is deducted from each year's homologous revenue before averaging.
* 47 n.º 1: "no prazo de 60 dias" has no stated trigger; it is counted from the entry into force (2016-03-31),
  in calendar days, the end passing from a Sunday or holiday (`settlementPlanDeadline`; the other
  reading counts working days), and "prazo superior a cinco anos" is measured in months (≤ 60).

## Findings
None.

## Left out
Art. 3 n.º 5-9, 11, 12 (reference base, redistribution, competences), 9 n.º 1-5, 7-9 (authorizations without a
decidable condition), 11 n.º 5 (plan requirement), 24 n.º 2 (remission to Portaria 1448/2001), 26 n.º 4-6, 35 n.º 6-7,
9-11, 15, 17 details beyond the dispensation, 37 n.º 1 (remission to the RGSS regime), 40 n.º 3-4, 44 n.º 2-5, 7-9
(transfers, suspensions and remissions), 46 n.º 1 (six-month horizon, remission to Lei 8/2012).
-/

namespace Law.Acts.Lei_7_A_2016.P025

open Law

/-- Entry into force of Lei 7-A/2016 (art. 218: day after publication on 2016-03-30). -/
def entryIntoForce : Date := ⟨2016, 3, 31⟩

/-! ## Article 3 — cativações -/

/-- Kind of budget line relevant to art. 3 n.º 1. -/
inductive LineKind | reserve | nationalProject | acquisitions02 | other
  deriving DecidableEq, Repr

/-- Grounds of exemption listed in art. 3 n.º 2 a)-f). -/
inductive Exemption2
  /-- a) own revenue, FCT transfers included; `listedBody`: inscribed in the budget of an education
  or science autonomous service or fund, a State laboratory or another public research body. -/
  | ownRevenue (listedBody : Bool)
  | friOwnRevenue     -- b) FRI own revenue transferred to MNE
  | legalAid020220    -- c) 020220 when used for legal aid and public mediation fees
  | passportINCM      -- d) e-passport revenue transferred to INCM
  | health020222_3    -- e) rubrics 020222 and 020223
  | militaryProgramming -- f) LPM and LIM appropriations
  deriving DecidableEq, Repr

/-- Source: Lei 7-A/2016 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Captive share of each line kind, milli-percent:
reserve 100 %, national-financing projects 12,5 %, agrupamento 02 (national financing) 15 %. -/
def captiveRate : LineKind → Rate
  | .reserve => 100000
  | .nationalProject => 12500
  | .acquisitions02 => 15000
  | .other => 0

/-- An entity for the purposes of art. 3 n.º 10. -/
structure Entity where
  isCFP : Bool
  reclassified : Bool
  receivesStateTransfers : Bool
  ownRevenueFromStateRight : Bool
  /-- Sum of the costs of the last three years (INE market-ratio criterion, n.º 11). -/
  costsLast3Sum : Cents
  deriving Repr

/-- Source: Lei 7-A/2016 [corpo] art. 3 n.º 10 (vigor 1900-01-01). Excluded from art. 3: the
Conselho das Finanças Públicas, and reclassified entities that have neither State transfers nor own
revenue from a right granted by the State, or whose average costs are below 1 500 000 €. -/
def excludedFromArt3 (e : Entity) : Bool :=
  e.isCFP || (e.reclassified &&
    ((!e.receivesStateTransfers && !e.ownRevenueFromStateRight) ||
      decide (e.costsLast3Sum < 3 * 150000000)))

/-- Source: Lei 7-A/2016 [corpo] art. 3 n.º 10 (vigor 1900-01-01). The other reading: each of the
three conditions alone excludes a reclassified entity. -/
def excludedFromArt3Alt (e : Entity) : Bool :=
  e.isCFP || (e.reclassified &&
    (!e.receivesStateTransfers || !e.ownRevenueFromStateRight ||
      decide (e.costsLast3Sum < 3 * 150000000)))

theorem excluded_implies_alt (e : Entity) (h : excludedFromArt3 e = true) :
    excludedFromArt3Alt e = true := by
  simp only [excludedFromArt3, excludedFromArt3Alt, Bool.or_eq_true, Bool.and_eq_true] at h ⊢
  rcases h with h | ⟨hr, h | h⟩
  · exact Or.inl h
  · exact Or.inr ⟨hr, Or.inl (Or.inl h.1)⟩
  · exact Or.inr ⟨hr, Or.inr h⟩

/-- A reclassified entity without State transfers, with own revenue from a State right and average
costs of 2 000 000 €, is excluded only under the other reading. -/
theorem excluded_readings_differ :
    excludedFromArt3 ⟨false, true, false, true, 600000000⟩ = false ∧
    excludedFromArt3Alt ⟨false, true, false, true, 600000000⟩ = true := by decide

/-- Source: Lei 7-A/2016 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Whether a ground takes the line
out of the n.º 1 cativação: a) only in the listed bodies, b) to f) as they stand. -/
def exempts2 : Exemption2 → Bool
  | .ownRevenue listedBody => listedBody
  | _ => true

/-- Source: Lei 7-A/2016 [corpo] art. 3 n.º 1 e 2 (vigor 1900-01-01). Captive amount of a line
(units of 10⁻⁵ cent): zero for excluded entities (n.º 10) and exempt lines (n.º 2), else the n.º 1
share. -/
def captive (e : Entity) (k : LineKind) (exemption : Option Exemption2) (amount : Cents) : Int :=
  if excludedFromArt3 e || exemption.any exempts2 then 0 else scaled amount (captiveRate k)

/-- Source: Lei 7-A/2016 [corpo] art. 3 n.º 1 e 2 (vigor 1900-01-01). The captive amount under the
other reading of n.º 2 a): own revenue of any body is exempt. -/
def captiveAnyOwnRevenue (e : Entity) (k : LineKind) (exemption : Option Exemption2)
    (amount : Cents) : Int :=
  if excludedFromArt3 e || exemption.isSome then 0 else scaled amount (captiveRate k)

/-- On 100 € of agrupamento 02 paid by the own revenue of a body not listed in a), 15 € are captive
under the reading followed and nothing under the other. -/
theorem own_revenue_readings_differ :
    captive ⟨false, false, true, true, 0⟩ .acquisitions02 (some (.ownRevenue false)) 10000 =
      scaled 1500 100000 ∧
    captiveAnyOwnRevenue ⟨false, false, true, true, 0⟩ .acquisitions02
      (some (.ownRevenue false)) 10000 = 0 := by decide

/-- Source: Lei 7-A/2016 [corpo] art. 3 n.º 4 e 10 (vigor 1900-01-01). Exceptional reinforcement of
agrupamento 02: authorized by the sectoral member, with an extra 15 % captive if it goes to captive
rubrics. `none`: not authorized; an excluded entity needs nothing. In 10⁻⁵ cent. -/
def reinforcementCaptive (e : Entity) (authorized toCaptiveRubrics : Bool)
    (reinforcement : Cents) : Option Int :=
  if excludedFromArt3 e then some 0
  else if !authorized then none
  else some (if toCaptiveRubrics then scaled reinforcement (captiveRate .acquisitions02) else 0)

/-- Source: Lei 7-A/2016 [corpo] art. 3 n.º 14 e 15 (vigor 1900-01-01). Exceptions to n.º 13: SNS entities,
rubrics 020222/020223, EU-cofinanced projects with approved application, or an exception authorized in advance by the
finance and sectoral members in a duly reasoned exceptional case. -/
def exceptedFrom13 (snsEntity healthRubric cofinancedApproved authorizedException : Bool) : Bool :=
  snsEntity || healthRubric || cofinancedApproved || authorizedException

/-- Source: Lei 7-A/2016 [corpo] art. 3 n.º 10 e 13 (vigor 1900-01-01). Extra cativação of central
administration entities: what remains of agrupamento 02 after the 15 % of n.º 1 c) and exceeds
102 % of the 2015 execution (units of 10⁻⁵ cent); zero for excluded and excepted cases. -/
def extraCaptive13 (e : Entity) (excepted : Bool) (initial02 exec2015 : Int) : Int :=
  if excludedFromArt3 e || excepted then 0
  else if initial02 * 85000 > exec2015 * 102000 then initial02 * 85000 - exec2015 * 102000 else 0

/-- The n.º 13 cativação of an entity within the article bites exactly when the initial 02
appropriation exceeds 120 % of the 2015 execution. -/
theorem extra13_positive_iff (e : Entity) (he : excludedFromArt3 e = false) (i x : Int) :
    extraCaptive13 e false i x > 0 ↔ i * 10 > x * 12 := by
  simp only [extraCaptive13, he, Bool.or_false, Bool.false_eq_true, if_false]
  by_cases h : i * 85000 > x * 102000
  · simp only [if_pos h]
    omega
  · simp only [if_neg h]
    omega

/-- After n.º 1 c) and n.º 13 the usable 02 amount of an entity within the article is
`min(85 % initial, 102 % of 2015 execution)`. -/
theorem available_after_13 (e : Entity) (he : excludedFromArt3 e = false) (i x : Int) :
    i * 85000 - extraCaptive13 e false i x = min (i * 85000) (x * 102000) := by
  simp only [extraCaptive13, he, Bool.or_false, Bool.false_eq_true, if_false]
  by_cases h : i * 85000 > x * 102000
  · simp only [if_pos h]
    rw [Int.min_def]
    split <;> omega
  · simp only [if_neg h]
    rw [Int.min_def]
    split <;> omega

/-- Nothing of art. 3 is captive for an excluded entity, under n.º 1, n.º 4 or n.º 13. -/
theorem excluded_never_captive (e : Entity) (he : excludedFromArt3 e = true) (k : LineKind)
    (x : Option Exemption2) (a : Cents) (authorized rubrics excepted : Bool) (i y : Int) :
    captive e k x a = 0 ∧ reinforcementCaptive e authorized rubrics a = some 0 ∧
    extraCaptive13 e excepted i y = 0 := by
  simp [captive, reinforcementCaptive, extraCaptive13, he]

/-! ## Article 8 -/

/-- Source: Lei 7-A/2016 [corpo] art. 8 (vigor 1900-01-01). Allocation by the Ministry of Environment of funds from
the share capital of the Polis companies: requires the finance member's authorization, up to 6 000 000 €. -/
def polisAllocationAllowed (authorized : Bool) (amount : Cents) : Bool :=
  authorized && decide (amount ≤ 600000000)

/-! ## Article 9 n.º 6 -/

/-- Destinations of the art. 9 n.º 6 transfer from the Ministry of Economy. -/
inductive Dest9 | justice | ama
  deriving DecidableEq, Repr

/-- Source: Lei 7-A/2016 [corpo] art. 9 n.º 6 (vigor 1900-01-01). Amounts the Government may
transfer from the Ministry of Economy for adapting IT systems (DL 8/2007):
150 000 € to Justice and 246 800 € to AMA, I. P. -/
def authorizedTransfer9 : Dest9 → Cents
  | .justice => 15000000
  | .ama => 24680000

/-! ## Article 11 -/

/-- Recipient of State Budget transfers (art. 11 n.º 1). -/
inductive Recipient | autonomousBody | region | municipality
  deriving DecidableEq, Repr

/-- Creditors whose claims allow retention (art. 11 n.º 1). -/
inductive Creditor | cga | adse | sns | socialSecurity | dgtf | taxes | feeiMisuse | other
  deriving DecidableEq, Repr

/-- Source: Lei 7-A/2016 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Claims (due and payable) that justify retention:
CGA, ADSE, SNS, Social Security, DGTF, contributions and taxes, misuse or non-use of FEEI. -/
def retentionCreditor : Creditor → Bool
  | .other => false
  | _ => true

/-- Source: Lei 7-A/2016 [corpo] art. 11 n.º 1 a 3 (vigor 1900-01-01). Maximum retention for due and payable debts
to eligible creditors: the debts, capped at 5 % of the annual transfer for the regions (floored to the cent), and,
for municipalities, at the amount allowed by Lei 73/2013 (parameter `lei73Cap`). -/
def maxRetention11 (r : Recipient) (eligibleDebts annualTransfer lei73Cap : Int) : Int :=
  match r with
  | .autonomousBody => min eligibleDebts annualTransfer
  | .region => min eligibleDebts (annualTransfer * 5 / 100)
  | .municipality => min eligibleDebts lei73Cap

/-- Source: Lei 7-A/2016 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Transfers may be retained and advances refused
while the legally required information has not been provided in time, for a reason imputable to the bodies. -/
def mayRetainForInformation (informationLate imputable regularized : Bool) : Bool :=
  informationLate && imputable && !regularized

/-- For the regions, retention never exceeds 5 % of the annual transfer, whatever the debts. -/
theorem region_retention_le (d t c : Int) : maxRetention11 .region d t c * 100 ≤ t * 5 := by
  simp only [maxRetention11]
  have h1 := Int.ediv_mul_le (t * 5) (by decide : (100 : Int) ≠ 0)
  have h2 : min d (t * 5 / 100) ≤ t * 5 / 100 := Int.min_le_right _ _
  have h3 := Int.mul_le_mul_of_nonneg_right h2 (by decide : (0 : Int) ≤ 100)
  omega

/-! ## Article 23 -/

/-- Source: Lei 7-A/2016 [corpo] art. 23 n.º 1 a 4 (vigor 1900-01-01). Exceptional extension of mobility to
31-12-2016. n.º 1: mobility existing at entry into force whose maximum term falls in 2016; n.º 2: mobility whose term
occurred up to entry into force (`literalN2` = reading A, no lower bound; otherwise only terms in 2016); always by
agreement; for cedência de interesse público a favourable opinion (finance and AP members, or the executive president
in municipalities, n.º 3-4). Returns the new end date. -/
def mobilityExtension (literalN2 : Bool) (existingAtEntry : Bool) (term : Date)
    (agreement cedencia favourableOpinion : Bool) : Option Date :=
  let n1 := existingAtEntry && term.y == 2016 && decide (entryIntoForce < term)
  let n2 := decide (term ≤ entryIntoForce) && (literalN2 || term.y == 2016)
  if (n1 || n2) && agreement && (!cedencia || favourableOpinion) then some ⟨2016, 12, 31⟩ else none

/-- The two readings of n.º 2 differ exactly on mobility that ended before 2016. -/
theorem mobility_readings_differ :
    mobilityExtension true false ⟨2015, 6, 30⟩ true false false = some ⟨2016, 12, 31⟩ ∧
    mobilityExtension false false ⟨2015, 6, 30⟩ true false false = none := by decide

/-! ## Article 24 -/

/-- Source: Lei 7-A/2016 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Maximum licence duration of notaries and notary
officers (years): extended by two years for those who request it in 2016. -/
def notaryLicenceMax (baseYears : Nat) (requestYear : Option Nat) : Nat :=
  if requestYear = some 2016 then baseYears + 2 else baseYears

/-! ## Article 26 -/

/-- Outcome of a hiring under art. 26. -/
inductive HiringOutcome | notApplicable | allowed | null
  deriving DecidableEq, Repr

/-- Source: Lei 7-A/2016 [corpo] art. 26 n.º 1 a 3, 7 e 8 (vigor 1900-01-01). Hiring by a public higher-education
institution: the article does not apply to military and police institutions (n.º 7); a hiring is allowed if total
remuneration does not exceed the highest of the last three years plus the pay changes of Lei 75/2014 art. 2 and
Lei 159-A/2015 art. 2 (n.º 1), or it is a fixed-term hire of teachers/researchers paid exclusively from FCT or the
project's own revenue (n.º 2), or there is a prior favourable opinion of the finance and higher-education members
with both requirements of n.º 3 a) and b); otherwise it is null (n.º 8). -/
def hiring26 (militaryOrPolice : Bool) (newTotal y1 y2 y3 adjustments : Cents)
    (fixedTermProjectFunded : Bool) (opinion publicInterest noInternalAlternative : Bool) : HiringOutcome :=
  if militaryOrPolice then .notApplicable
  else if newTotal ≤ max y1 (max y2 y3) + adjustments then .allowed
  else if fixedTermProjectFunded then .allowed
  else if opinion && publicInterest && noInternalAlternative then .allowed
  else .null

/-- An opinion without both n.º 3 requirements cannot save a hiring above the ceiling. -/
theorem opinion_needs_requirements (t y1 y2 y3 a : Cents) (o : Bool)
    (h : t > max y1 (max y2 y3) + a) :
    hiring26 false t y1 y2 y3 a false o false true = .null ∧
    hiring26 false t y1 y2 y3 a false o true false = .null := by
  simp [hiring26, Int.not_le.mpr h]

/-! ## Article 27 -/

/-- Source: Lei 7-A/2016 [corpo] art. 27 n.º 1 (vigor 1900-01-01). FCT funding of new hires of doctorates: during
2016, at most 400 contracts and 13 450 000 € of total public expenditure. -/
def fctDoctoratesAllowed (year hires : Nat) (spend : Cents) : Bool :=
  year == 2016 && hires ≤ 400 && decide (spend ≤ 1345000000)

/-! ## Article 31 -/

/-- Source: Lei 7-A/2016 [corpo] art. 31 n.º 1 e 2 (vigor 1900-01-01). Debt growth of a public company (remunerated
financing corrected by paid-up capital) limited to 3 %. Hospitals EPE are excluded by n.º 1; whether the exclusion
reaches n.º 2 is the flag `hospitalExclusionExtends`. -/
def debtGrowthOK (hospitalEPE hospitalExclusionExtends : Bool) (prevAdjusted newAdjusted : Cents) : Bool :=
  (hospitalEPE && hospitalExclusionExtends) || decide (newAdjusted * 100 ≤ prevAdjusted * 103)

/-! ## Article 32 -/

/-- Source: Lei 7-A/2016 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Failure to send the quarterly information to DGAL
leads to retention of State transfers up to 20 % of their total (floored to the cent). -/
def maxRetention32 (failedToInform : Bool) (totalTransfers : Cents) : Cents :=
  if failedToInform then totalTransfers * 20 / 100 else 0

/-- Source: Lei 7-A/2016 [corpo] art. 32 n.º 4 (vigor 1900-01-01). The retained amount is restored in the month after
the one in which the municipality complies (months as a running index). -/
def restorationMonth (complianceMonth : Nat) : Nat := complianceMonth + 1

/-! ## Article 35 -/

/-- A service-acquisition contract as seen by art. 35. -/
structure ServiceContract where
  /-- Entity within n.º 3 (LTFP art. 1, DL 47/2013, public companies, foundations, cabinets). -/
  entityInScope3 : Bool
  /-- Entity within the LTFP / DL 47/2013 scope used by n.º 5. -/
  entityInScope5 : Bool
  higherEdOrCamoes : Bool
  /-- Renewal or new contract with identical object and/or counterparty of a contract in force in 2015. -/
  sameAs2015 : Bool
  /-- Amount considered (aggregated per counterparty, n.º 2; monthly for avenças, n.º 4). -/
  value2016 : Cents
  value2015 : Cents
  tarefaOuAvenca : Bool
  annualAmount : Cents
  /-- n.º 8 a)-e): essential services, framework agreements, between covered bodies, lowest-price renewals, G19. -/
  exempt8 : Bool
  /-- n.º 13: external services of MNE (incl. AICEP, Turismo de Portugal) under the heads of mission. -/
  exempt13 : Bool
  /-- n.º 14 a)-h). -/
  exempt14 : Bool
  /-- n.º 17: compliance with DL 107/2012. -/
  compliesDL107 : Bool
  /-- n.º 17: a tarefa/avença case where the requalification check of n.º 6 a) is required. -/
  requalificationCheckNeeded : Bool
  deriving Repr

/-- Source: Lei 7-A/2016 [corpo] art. 35 n.º 1 a 4, 8 e 13 (vigor 1900-01-01). The 2015 cap: values paid in 2016 for
contracts with identical object and/or counterparty may not exceed those of 2015 (unless exempt under n.º 8 or 13). -/
def capRespected (c : ServiceContract) : Bool :=
  !c.entityInScope3 || !c.sameAs2015 || c.exempt8 || c.exempt13 || decide (c.value2016 ≤ c.value2015)

/-- Source: Lei 7-A/2016 [corpo] art. 35 n.º 12 (vigor 1900-01-01). Except tarefa and avença, contracts up to an
annual amount of 10 000 € are excepted from the prior opinion. -/
def smallContractExempt (c : ServiceContract) : Bool :=
  !c.tarefaOuAvenca && decide (c.annualAmount ≤ 1000000)

/-- Source: Lei 7-A/2016 [corpo] art. 35 n.º 5, 8, 12, 13, 14 e 17 (vigor 1900-01-01). Binding prior opinion of the
finance member required: bodies in the LTFP / DL 47/2013 scope other than higher-education institutions and Camões,
unless exempt (n.º 8, 12, 13, 14) or dispensed by compliance with DL 107/2012 (n.º 17, not where the n.º 6 a)
requalification check is required in a tarefa/avença case). -/
def opinionRequired (c : ServiceContract) : Bool :=
  c.entityInScope5 && !c.higherEdOrCamoes && !c.exempt8 && !smallContractExempt c && !c.exempt13 && !c.exempt14 &&
    !(c.compliesDL107 && !(c.tarefaOuAvenca && c.requalificationCheckNeeded))

/-- Source: Lei 7-A/2016 [corpo] art. 35 n.º 16 (vigor 1900-01-01). Last day to communicate to the
finance member a contract under n.º 8, 12 or 14 of an entity within n.º 3 or n.º 5: 30 days from
celebration or renewal, passed from a Sunday or holiday. `none`: nothing to communicate. -/
def communicationDeadline (c : ServiceContract) (signed : Date) : Option Date :=
  if (c.entityInScope3 || c.entityInScope5) &&
      (c.exempt8 || smallContractExempt c || c.exempt14) then
    some (Law.Prazos.passaFim (signed.addDays 30))
  else none

/-- A 5 000 € contract of 1 April 2016: the 30th day is Sunday, 1 May, also a holiday, and passes
to the 2nd. Outside n.º 3 and n.º 5 nothing is due. -/
example :
    let c : ServiceContract := ⟨true, true, false, false, 500000, 0, false, 500000,
      false, false, false, false, false⟩
    communicationDeadline c ⟨2016, 4, 1⟩ = some ⟨2016, 5, 2⟩ ∧
      communicationDeadline { c with entityInScope3 := false, entityInScope5 := false }
        ⟨2016, 4, 1⟩ = none := by
  decide +kernel

/-- Source: Lei 7-A/2016 [corpo] art. 35 n.º 18 (vigor 1900-01-01). A contract is null if it breaches the cap or was
concluded without a required favourable opinion. -/
def contractNull (c : ServiceContract) (favourableOpinion : Bool) : Bool :=
  !capRespected c || (opinionRequired c && !favourableOpinion)

/-- The 10 000 € threshold never exempts a tarefa or avença, however small. -/
theorem small_threshold_not_for_avenca (c : ServiceContract) (h : c.tarefaOuAvenca = true) :
    smallContractExempt c = false := by
  simp [smallContractExempt, h]

/-! ## Article 37 -/

/-- Source: Lei 7-A/2016 [corpo] art. 37 n.º 2 (vigor 1900-01-01). Voluntary retirement not depending on incapacity,
request received by the CGA up to 31-12-2013 and decided afterwards: the 2013 sustainability factor applies unless the
2014 regime is more favourable (compared on the resulting pensions). `none` when n.º 2 does not apply. -/
def pension37 (incapacity : Bool) (received decided : Date) (pension2013 pension2014 : Cents) : Option Cents :=
  if !incapacity && decide (received ≤ ⟨2013, 12, 31⟩) && decide (⟨2013, 12, 31⟩ < decided) then
    some (max pension2013 pension2014)
  else none

/-! ## Article 38 -/

/-- Source: Lei 7-A/2016 [corpo] art. 38 n.º 1 a 3 (vigor 1900-01-01). A period of reduction/suspension under a
pre-retirement agreement counts for CGA retirement if: the subscriber has no public-functions employment contract,
the period is after entry into force, both parties keep paying contributions at the normal rate (n.º 2), and, for
periods before age 55, the CGA does not bear the corresponding pension share (n.º 3). -/
def preRetirementCounts (hasCTFP afterEntry contributionsPaid : Bool) (ageAtPeriod : Nat) (cgaBearsShare : Bool) :
    Bool :=
  !hasCTFP && afterEntry && contributionsPaid && (decide (55 ≤ ageAtPeriod) || !cgaBearsShare)

/-! ## Article 39 -/

/-- Source: Lei 7-A/2016 [corpo] art. 39 (vigor 1900-01-01). Passage of GNR, PSP, SEF, PJ, Polícia Marítima, other
militarized and prison-guard staff to reserve, pre-retirement or availability only: a) certified health reasons;
b) age or time-in-post limit reached, or reserve conditions after 36 years of service and 55 of age in restructuring;
c) exclusion from promotion under the statutes; d) conditions already met at entry into force under transitional
regimes. -/
def reservePassageAllowed (health limitReached : Bool) (serviceYears age : Nat)
    (legalReserveConditions restructuring promotionExclusion conditionsMetAtEntry : Bool) : Bool :=
  health || limitReached ||
    (decide (36 ≤ serviceYears) && decide (55 ≤ age) && legalReserveConditions && restructuring) ||
    promotionExclusion || conditionsMetAtEntry

/-! ## Article 40 -/

/-- Autonomous regions. -/
inductive Region | azores | madeira
  deriving DecidableEq, Repr

/-- Source: Lei 7-A/2016 [corpo] art. 40 n.º 1 (vigor 1900-01-01). Transfers under LFRA art. 48 (euros). -/
def transfer48 : Region → Int
  | .azores => 179914733
  | .madeira => 174581712

/-- Source: Lei 7-A/2016 [corpo] art. 40 n.º 2 (vigor 1900-01-01). Transfers under LFRA art. 49 (cohesion fund,
euros). -/
def transfer49 : Region → Int
  | .azores => 71965893
  | .madeira => 69832685

/-- Source: LO 2/2013 [corpo] art. 49 n.º 3 (vigor 1900-01-01). Cohesion-fund percentage (milli-percent) by the ratio
regional/national GDP per capita in t-4, given in thousandths: 55 % below 0,90, 40 % in [0,90; 0,95), 25 % in
[0,95; 1), 0 % from 1. -/
def cohesionPct (ratioMille : Nat) : Rate :=
  if ratioMille < 900 then 55000 else if ratioMille < 950 then 40000 else if ratioMille < 1000 then 25000 else 0

/-- Both art. 40 n.º 2 amounts are 40 % of the n.º 1 amounts, rounded to the nearest euro (bracket 0,90-0,95). -/
theorem cohesionFund_is_40pct (r : Region) :
    (transfer49 r * 10 - transfer48 r * 4).natAbs ≤ 5 := by
  cases r <;> decide

/-- No other LFRA percentage matches: 55 % and 25 % are each off by millions of euros. -/
theorem cohesionFund_not_other_bracket (r : Region) :
    (transfer49 r * 100 - transfer48 r * 55).natAbs > 100000000 ∧
    (transfer49 r * 100 - transfer48 r * 25).natAbs > 100000000 := by
  cases r <;> decide

/-! ## Article 41 -/

/-- Source: Lei 7-A/2016 [corpo] art. 41 n.º 1 e 2 (vigor 1900-01-01). New borrowing by an autonomous region is
allowed only if it does not raise net indebtedness; loans exclusively for the regional counterpart of FEEI/EU
projects and the DL 159/2014 instruments are not counted provided total debt does not exceed 50 % of the region's
GDP of year n-1. -/
def regionBorrowingAllowed (netIncreaseOther exemptLoans totalDebt gdpPrev : Cents) : Bool :=
  let exemptApplies := decide (totalDebt * 100 ≤ gdpPrev * 50)
  decide (netIncreaseOther + (if exemptApplies then 0 else exemptLoans) ≤ 0)

/-- Source: Lei 7-A/2016 [corpo] art. 41 n.º 3 (vigor 1900-01-01). Funded debt for consolidation and arrears in 2016,
with the finance member's authorization, up to 75 000 000 €. `perRegion`: the limit applies to each region;
otherwise to both together. -/
def consolidationDebtAllowed (perRegion authorized : Bool) (year : Nat) (azores madeira : Cents) : Bool :=
  authorized && year == 2016 &&
    (if perRegion then decide (azores ≤ 7500000000) && decide (madeira ≤ 7500000000)
     else decide (azores + madeira ≤ 7500000000))

/-- The two readings of the 75 000 000 € limit differ (e.g. 50 M€ each). -/
theorem consolidation_readings_differ :
    consolidationDebtAllowed true true 2016 5000000000 5000000000 = true ∧
    consolidationDebtAllowed false true 2016 5000000000 5000000000 = false := by decide

/-! ## Article 44 -/

/-- Source: Lei 7-A/2016 [corpo] art. 44 n.º 1 a) (vigor 1900-01-01). FEF general grant (euros). -/
def fef2016 : Int := 1748520958
/-- Source: Lei 7-A/2016 [corpo] art. 44 n.º 1 b) (vigor 1900-01-01). FSM specific grant (euros). -/
def fsm2016 : Int := 163325967
/-- Source: Lei 7-A/2016 [corpo] art. 44 n.º 1 c) (vigor 1900-01-01). Total IRS participation (euros, column 5 of
map XIX). -/
def irsParticipation2016 : Int := 474475058

/-- Source: Lei 7-A/2016 [corpo] art. 44 n.º 1 c) (vigor 1900-01-01). Transfer to a municipality:
its 5 % participation in the IRS (column 5 of map XIX) times the deliberated percentage
(milli-percent, at most 5 %) over 5 %, floored to the cent. -/
def municipalIRS (col5 : Int) (pctDeliberated : Int) : Int := col5 * pctDeliberated / 5000

/-- Source: Lei 7-A/2016 [corpo] art. 44 n.º 6 (vigor 1900-01-01). Parish general grant (euros) and its components:
Fundo de Financiamento de Freguesias, majoração (Lei 11-A/2013 art. 8 n.º 2), Lisbon transfers (Lei 56/2012 art. 17
n.º 2), permanent-regime parish presidents. -/
def parishTotal : Int := 266822891
/-- Source: Lei 7-A/2016 [corpo] art. 44 n.º 6 a) a d) (vigor 1900-01-01). Components of the parish general grant. -/
def parishComponents : List Int := [186296969, 3105577, 69650361, 7769984]

/-- Source: Lei 7-A/2016 [corpo] art. 44 n.º 6 d) (vigor 1900-01-01). The pay of a president who
opted for the permanent regime is requested from DGAL, by the electronic form, by the end of the
second quarter of 2016. -/
def pedidoPermanenciaValido (optouPermanencia : Bool) (pedido : Option Date) : Bool :=
  optouPermanencia && pedido.any fun d => decide (d ≤ Law.Prazos.passaFim ⟨2016, 6, 30⟩)

/-- A request of 30 June is in time, one of 1 July is not. -/
example : [⟨2016, 6, 30⟩, ⟨2016, 7, 1⟩].map (fun d => pedidoPermanenciaValido true (some d)) =
    [true, false] := by
  decide +kernel

/-- The four components of n.º 6 add up exactly to the global parish grant. -/
theorem parish_components_sum : parishComponents.foldl (· + ·) 0 = parishTotal := by decide

/-- A municipality never receives more than its column-5 participation (reached at the full 5 %). -/
theorem municipalIRS_le (col5 : Int) (p : Int) (h0 : 0 ≤ col5) (hp : p ≤ 5000) :
    municipalIRS col5 p ≤ col5 := by
  unfold municipalIRS
  have h1 : col5 * p ≤ col5 * 5000 := Int.mul_le_mul_of_nonneg_left hp h0
  have h2 := Int.ediv_mul_le (col5 * p) (by decide : (5000 : Int) ≠ 0)
  have h3 : col5 * p / 5000 * 5000 ≤ col5 * 5000 := by omega
  exact Int.le_of_mul_le_mul_right h3 (by decide)

/-! ## Article 46 -/

/-- Source: Lei 7-A/2016 [corpo] art. 46 n.º 2 (vigor 1900-01-01). For local entities with arrears on 31-12-2015,
the forecast of own effective revenue for the next six months may not exceed 85 % of the average effective revenue
collected in the homologous periods of the last two years, net of one-off/extraordinary revenue. -/
def revenueForecastOK (arrearsAt2015 : Bool) (forecast r1 r2 extra1 extra2 : Cents) : Bool :=
  !arrearsAt2015 || decide (forecast * 2 * 100000 ≤ (r1 + r2 - extra1 - extra2) * 85000)

/-! ## Article 47 -/

/-- Source: Lei 7-A/2016 [corpo] art. 47 n.º 1 (vigor 1900-01-01). Last day to present the
settlement plan: 60 days, read as running from the entry into force, passed from a Sunday or
holiday. -/
def settlementPlanDeadline : Date := Law.Prazos.passaFim (entryIntoForce.addDays 60)

/-- The 60th day is a Monday. -/
example : settlementPlanDeadline = ⟨2016, 5, 30⟩ := by decide +kernel

/-- Source: Lei 7-A/2016 [corpo] art. 47 n.º 1 e 2 (vigor 1900-01-01). A local authority with
overdue debts to the entities described presents a plan by the deadline, for an agreement of at most
five years. `famPlan`: a municipality with a FAM debt restructuring plan, which need not. -/
def settlementPlanOK (overdueDebts famPlan : Bool) (presented : Option Date)
    (termMonths : Nat) : Bool :=
  !overdueDebts || famPlan ||
    match presented with
    | none => false
    | some d => decide (d ≤ settlementPlanDeadline) && decide (termMonths ≤ 60)

end Law.Acts.Lei_7_A_2016.P025
