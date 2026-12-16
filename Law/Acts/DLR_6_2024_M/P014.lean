import Law.Common

/-!
# DLR n.º 6/2024/M (Orçamento da Região Autónoma da Madeira para 2024), batch 014

Published in the Diário da República n.º 145/2024, Série I, of 2024-07-29 (header of every article in the DB).

## Articles formalized
* 66: service-acquisition ceilings (n.º 1: global 2023 charges + 2 %; n.º 2: renewals with the same object and/or
  counterparty), n.º 3 dispensation, n.º 4 approval of new contracts with different object and counterparty, n.º 5
  sector member's options, n.º 6 communication in the first 10 working days of the next month, scope (n.º 7),
  exclusions (n.º 8 from n.º 1-6, n.º 9 from n.º 2, 4, 5), n.º 12 studies and consultancy, n.º 13 nullity.
* 68: eligibility for the extraordinary price update and the 30-day portaria deadline.
* 69: 30-day payment target.
* 71: integration of workers of restructured/extinct public entities (conditions n.º 1-2, 5), placement (n.º 3-4),
  credited service time (n.º 6: one point per complete year, at most 2 positions).
* 73: Tesoureiro-Chefe: eligibility (n.º 3: 10 years' experience, categories, indefinite bond), three-year renewable
  commission, pay at TRU level 28 (n.º 4).
* 74 and 111: 10 % freeze/retention for failing the information duties; 74 n.º 3 quarterly upload.
* 79: 2024 update brackets of the Porto Santo insularity subsidy.
* 92: 1 % of amounts collected for third parties.
* 108: proceedings after more than 90 days of non-payment without an agreement; quarterly report.
* 110: use of consigned treasury balances, repaid by the end of 2024.
* 115: 2024 collections deposited by 2025-01-31.
* 117: exceptional extension of public-works deadlines (until 2024-12-31, 20-day decision).
* 119: caution regime of DLR 30/2013/M extended to 2024-12-31; release period two years for requests from entry
  into force; compared with DLR 30/2013/M art. 2 n.º 4 and art. 3 n.º 1, 4, 5 (text read from the DB).
* 121: entry into force and the special dates.

## Modelling choices and readings
* Money in cents, rates in milli-percent, percentages compared by cross-multiplication (exact). Judgment facts,
  approvals and despachos are `Bool` inputs. Calendar days via `Date.addDays`; working days are inputs.
* Entry into force (121 n.º 1): "no dia seguinte ao da sua publicação" = 2024-07-30; effects from 2024-01-01.
  Art. 101 "primeiro dia do mês seguinte à publicação" = 2024-08-01.
* 66 n.º 2 a): «sempre que a mesma contraparte preste mais do que um serviço» is read as qualifying only the
  aggregation ("considerando o valor total agregado"), so the 2023 + 2 % ceiling binds every n.º 2 contract
  (`n2CapMain`). Read literally as a condition of the whole of a), a single-service contract without a determinable
  unit price would have no n.º 2 ceiling at all (`n2CapLiteral`, `n2_readings_differ`). The natural reading is
  coherent; noted, not a finding. n.º 2 b) caps the unit price at the 2023 price without the 2 %.
* 66: n.º 2 covers "idêntico objeto e/ou contraparte", n.º 4 "diferente objeto e contraparte": together they cover
  every contract exactly once (`n2_n4_partition`). The n.º 3 dispensation covers n.º 1-2 ("números anteriores"), not
  the n.º 4 approval (`dispensation_keeps_n4_approval`). n.º 9 contracts stay under the n.º 1 global ceiling
  (`n9_still_under_global_cap`). n.º 1 excludes co-financed contracts but n.º 2 does not (noted). n.º 12 is applied
  to every contract (n.º 7 defines the scope of "números anteriores"; n.º 8 only exempts n.º 1-6). n.º 10 (who
  authorizes in regional companies) does not change the conditions. n.º 9 a) still refers to "Portugal 2020"
  (noted). n.º 9 b) cites art. 27 n.º 2 i), which in the DB lists the tourist-animation events: consistent.
* 68 n.º 2: the portaria is due 30 days after entry into force (2024-08-29). The update is capped by the amount
  "estritamente necessário" (input).
* 69: «não deverá exceder» states a target; the starting event is not stated, so it is an input.
* 71 n.º 6: the points-per-position rule of the general regime is not in this article: a parameter.
* 73 n.º 2 e) «Validar, conjuntamente com o dirigente ...» has no object (drafting slip, noted).
* 74 n.º 4 / 111 n.º 4: each failure is a 10 % freeze of appropriations or 10 % retention of transfers,
  "consoante a situação". Whether failing both duties gives 20 % is not said (`cumulative_reading_doubles`), noted.
* 79: "remuneração" is an input; the rate updates the subsidy value attributed in 2016-2023 (a parameter). Above
  2 800 € there is no update. The rate falls with pay (`insularityRate_antitone`), so with a large enough base subsidy
  one cent more pay can mean less total income (`insularity_cliff`): ordinary bracket design, noted.
* 117 n.º 6: «executadas ao abrigo do PRR, e financiadas ou cofinanciadas por fundos europeus» can be read
  conjunctively (only PRR works that are EU-funded are excluded) or disjunctively (also any EU-funded work);
  `exclusion_readings_differ`. Noted. The 20 days are counted as calendar days (the article does not say); silence of
  the owner after 20 days is not regulated (no acceptance is formed in our model).
* 119: years added to a date keep month and day. Before 2024-07-30 the period stays one year (DB text of DLR
  30/2013/M art. 3 n.º 1, 4, 5: "prazo de um ano"); a contractor whose year elapsed before entry into force but who
  files afterwards must wait two (`late_requester_must_wait`), as n.º 3 says.

## Findings
None.

## Left out
66 n.º 11 (AR application by despacho), 68 n.º 2 procedure (portaria), 73 n.º 1-2 (creation and competences),
74 n.º 1-2, 5-7, 108 n.º 1 and 111 n.º 1-3 (duties without a decidable condition beyond what is encoded),
71 n.º 7 (contract concluded after the despacho). Art. 90 is triaged (2024 diligences).
-/

namespace Law.Acts.DLR_6_2024_M.P014

open Law

/-! ## Article 121 — entry into force -/

/-- Source: DLR 6/2024/M [decreto] art. 121 n.º 1 (vigor 1900-01-01). Publication date (DR Série I of
2024-07-29). -/
def publication : Date := ⟨2024, 7, 29⟩

/-- Source: DLR 6/2024/M [decreto] art. 121 n.º 1 (vigor 1900-01-01). In force the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

/-- Source: DLR 6/2024/M [decreto] art. 121 n.º 1 (vigor 1900-01-01). Effects reported to 1 January 2024. -/
def generalEffects : Date := ⟨2024, 1, 1⟩

def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

inductive Provision
  | art21
  /-- Arts. 18 and 19, the part on the 30 % differential on IRS/IRC liberatory rates. -/
  | art18_19LiberatoryDifferential
  | art81n2
  | art101
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/M [decreto] art. 121 n.º 1 a 5 (vigor 1900-01-01). Date from which each provision applies:
art. 21 on 2024-10-01, the liberatory-rate differential on 2025-01-01, art. 81 n.º 2 from 2023-01-01, art. 101 on
the first day of the month after publication, the rest from 2024-01-01. -/
def appliesFrom : Provision → Date
  | .art21 => ⟨2024, 10, 1⟩
  | .art18_19LiberatoryDifferential => ⟨2025, 1, 1⟩
  | .art81n2 => ⟨2023, 1, 1⟩
  | .art101 => firstOfNextMonth publication
  | .other => generalEffects

/-- The decree enters into force on 2024-07-30 with effects seven months earlier; art. 101 starts on 2024-08-01. -/
theorem entry_dates :
    entryIntoForce = ⟨2024, 7, 30⟩ ∧ generalEffects < entryIntoForce ∧
    appliesFrom .art101 = ⟨2024, 8, 1⟩ := by decide +kernel

/-! ## Article 66 — service acquisition contracts -/

structure SvcScope where
  /-- n.º 7 a)-e): the contracting entity is in scope. -/
  inScope : Bool
  /-- n.º 8 a)-k). -/
  excludedN8 : Bool
  /-- n.º 9 a)-b). -/
  excludedN9 : Bool
  deriving Repr

/-- Source: DLR 6/2024/M [decreto] art. 66 n.º 7 e 8 (vigor 1900-01-01). n.º 1-6 apply to in-scope entities unless
excluded by n.º 8. -/
def appliesN1to6 (s : SvcScope) : Bool := s.inScope && !s.excludedN8

/-- Source: DLR 6/2024/M [decreto] art. 66 n.º 9 (vigor 1900-01-01). n.º 2, 4 and 5 also do not apply to n.º 9
contracts. -/
def appliesN245 (s : SvcScope) : Bool := appliesN1to6 s && !s.excludedN9

structure SvcAct where
  /-- Global service-acquisition charges in 2024 and paid in 2023, co-financed contracts excluded (n.º 1). -/
  global2024 : Cents
  global2023 : Cents
  /-- Relation with a contract in force in 2023. -/
  sameObject : Bool
  sameCounterparty : Bool
  /-- Values paid (aggregated over the counterparty's services when it provides more than one). -/
  value2024 : Cents
  value2023 : Cents
  multipleServices : Bool
  /-- Unit prices (2024, 2023) when arithmetically determinable or used as basis in 2023. -/
  unitPrices : Option (Cents × Cents)
  /-- n.º 3: prior justification by the top manager, sector member's approval, finance member's authorization. -/
  justified : Bool
  sectorApproved : Bool
  financeAuthorized : Bool
  /-- n.º 4: prior approval of the sector member, with the compensation for n.º 1 indicated. -/
  n4Approval : Bool
  compensationIndicated : Bool
  /-- n.º 12: studies, opinions, projects, consultancy or other specialised work, contracted to the private sector. -/
  studyOrConsultancy : Bool
  decidedByTopManager : Bool
  exceptionalJustified : Bool
  deriving Repr

/-- Source: DLR 6/2024/M [decreto] art. 66 n.º 3 (vigor 1900-01-01). Dispensation of n.º 1-2. -/
def dispensation (a : SvcAct) : Bool := a.justified && a.sectorApproved && a.financeAuthorized

/-- Source: DLR 6/2024/M [decreto] art. 66 n.º 1 (vigor 1900-01-01). Global charges ≤ 2023 + 2 %. -/
def globalCapOk (a : SvcAct) : Bool := decide (a.global2024 * 100 ≤ a.global2023 * 102)

def unitPriceOk (a : SvcAct) : Bool :=
  match a.unitPrices with
  | some (p24, p23) => decide (p24 ≤ p23)
  | none => true

/-- Source: DLR 6/2024/M [decreto] art. 66 n.º 2 (vigor 1900-01-01). Main reading: values ≤ 2023 + 2 % (aggregated
when the counterparty provides several services) and unit price ≤ the 2023 unit price when determinable. -/
def n2CapMain (a : SvcAct) : Bool :=
  decide (a.value2024 * 100 ≤ a.value2023 * 102) && unitPriceOk a

/-- Source: DLR 6/2024/M [decreto] art. 66 n.º 2 a) (vigor 1900-01-01). Literal reading: a) binds only when the
counterparty provides more than one service. -/
def n2CapLiteral (a : SvcAct) : Bool :=
  (!a.multipleServices || decide (a.value2024 * 100 ≤ a.value2023 * 102)) && unitPriceOk a

/-- n.º 2 class (same object and/or counterparty) vs n.º 4 class (different object and counterparty). -/
def inN2 (a : SvcAct) : Bool := a.sameObject || a.sameCounterparty
def inN4 (a : SvcAct) : Bool := !a.sameObject && !a.sameCounterparty

/-- Source: DLR 6/2024/M [decreto] art. 66 n.º 1 a 4, 12 e 13 (vigor 1900-01-01). Valid (not null) act, main
reading of n.º 2. -/
def svcActValid (s : SvcScope) (a : SvcAct) : Bool :=
  (!appliesN1to6 s || dispensation a || globalCapOk a) &&
  (!appliesN245 s || !inN2 a || dispensation a || n2CapMain a) &&
  (!appliesN245 s || !inN4 a || (a.n4Approval && a.compensationIndicated)) &&
  (!a.studyOrConsultancy || (a.decidedByTopManager && a.exceptionalJustified))

/-- Every contract falls in exactly one of n.º 2 and n.º 4: no gap, no overlap. -/
theorem n2_n4_partition (a : SvcAct) : (inN2 a || inN4 a) = true ∧ (inN2 a && inN4 a) = false := by
  cases h1 : a.sameObject <;> cases h2 : a.sameCounterparty <;> simp [inN2, inN4, h1, h2]

/-- The n.º 3 dispensation does not replace the n.º 4 approval. -/
theorem dispensation_keeps_n4_approval (s : SvcScope) (a : SvcAct) (hs : appliesN245 s = true)
    (h4 : inN4 a = true) (hn : a.n4Approval = false) : svcActValid s a = false := by
  simp [svcActValid, hs, h4, hn]

/-- An n.º 9 contract escapes n.º 2, 4, 5 but is still null if the global ceiling is broken without dispensation. -/
theorem n9_still_under_global_cap (s : SvcScope) (a : SvcAct) (h : appliesN1to6 s = true)
    (hd : dispensation a = false) (hg : globalCapOk a = false) : svcActValid s a = false := by
  simp [svcActValid, h, hd, hg]

/-- The two readings of n.º 2 a) differ exactly for single-service contracts: a 50 % increase with no determinable
unit price passes the literal reading only. -/
theorem n2_readings_differ :
    let a : SvcAct := ⟨0, 0, true, true, 15000, 10000, false, none,
      false, false, false, false, false, false, false, false⟩
    n2CapLiteral a = true ∧ n2CapMain a = false := by decide

theorem n2_readings_agree_multiple (a : SvcAct) (h : a.multipleServices = true) :
    n2CapLiteral a = n2CapMain a := by
  simp [n2CapLiteral, n2CapMain, h]

inductive SectorDecision | approve | unfavourable | forwardToFinance
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/M [decreto] art. 66 n.º 5 (vigor 1900-01-01). When n.º 1 is not assured the sector member
must issue an unfavourable despacho or forward the case to the finance member for the n.º 3 dispensation. -/
def sectorDecisionAllowed (n1Assured : Bool) : SectorDecision → Bool
  | .approve => n1Assured
  | _ => true

/-- Source: DLR 6/2024/M [decreto] art. 66 n.º 6 (vigor 1900-01-01). Communication in the first 10 working days of
the month after the acquisition (months as absolute indices, working day of the month as input). -/
def communicationTimely (acqMonth commMonth workingDayOfMonth : Nat) : Bool :=
  commMonth == acqMonth + 1 && 1 ≤ workingDayOfMonth && workingDayOfMonth ≤ 10

/-! ## Article 68 — extraordinary price update -/

inductive ServiceKind | cleaning | securityHuman | maintenance | canteen | other
  deriving DecidableEq, Repr

structure PriceUpdateCase where
  kind : ServiceKind
  multiannual : Bool
  concluded : Date
  proposal : Date
  /-- Labour component indexed to the RMMG proven to be the determining factor of the price. -/
  rmmgLabourDetermining : Bool
  /-- Impacted by the regional decree updating the RMMG. -/
  impactedByRmmgUpdate : Bool
  deriving Repr

/-- Source: DLR 6/2024/M [decreto] art. 68 n.º 1 (vigor 1900-01-01). Eligibility: covered multiannual service,
concluded before 2024-01-01 or based on a proposal submitted before that date, RMMG labour determining and
impacted. -/
def priceUpdateEligible (c : PriceUpdateCase) : Bool :=
  c.kind != .other && c.multiannual &&
  (decide (c.concluded < (⟨2024, 1, 1⟩ : Date)) || decide (c.proposal < (⟨2024, 1, 1⟩ : Date))) &&
  c.rmmgLabourDetermining && c.impactedByRmmgUpdate

/-- Source: DLR 6/2024/M [decreto] art. 68 n.º 1 (vigor 1900-01-01). The update is admitted only to the extent
strictly necessary to restore the value of the contracted services. -/
def priceUpdateOk (c : PriceUpdateCase) (oldPrice newPrice strictlyNecessary : Cents) : Bool :=
  priceUpdateEligible c && decide (newPrice - oldPrice ≤ strictlyNecessary)

/-- Source: DLR 6/2024/M [decreto] art. 68 n.º 2 (vigor 1900-01-01). Portaria due within 30 days of entry into
force. -/
def priceUpdatePortariaDeadline : Date := entryIntoForce.addDays 30

theorem priceUpdatePortariaDeadline_eq : priceUpdatePortariaDeadline = ⟨2024, 8, 29⟩ := by decide +kernel

/-! ## Article 69 — payment to suppliers -/

/-- Source: DLR 6/2024/M [decreto] art. 69 (vigor 1900-01-01). Target: pay suppliers within 30 days (start event
not stated: input). -/
def paymentWithinTarget (start paid : Date) : Bool := decide (paid ≤ start.addDays 30)

/-! ## Article 71 — integration of workers of restructured public entities -/

structure IntegrationFacts where
  restructuringOrExtinction : Bool
  /-- Already in the regional public administration universe on 2011-12-31. -/
  inRegionalAPOn20111231 : Bool
  jointDespacho : Bool
  workerAcceptsExpressly : Bool
  /-- n.º 5: despacho fully grounded and published in the JORAM. -/
  despachoGroundedAndPublished : Bool
  deriving Repr

/-- Source: DLR 6/2024/M [decreto] art. 71 n.º 1, 2 e 5 (vigor 1900-01-01). Conditions of integration. -/
def integrationAllowed (f : IntegrationFacts) : Bool :=
  f.restructuringOrExtinction && f.inRegionalAPOn20111231 && f.jointDespacho && f.workerAcceptsExpressly &&
  f.despachoGroundedAndPublished

inductive Placement
  | equivalentLevel (level : Nat)
  | virtualLevel
  | concursalMinimum
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/M [decreto] art. 71 n.º 3 e 4 (vigor 1900-01-01). TRU level equivalent to the base pay;
failing that, a virtual level, unless the origin pay is below the minimum concursal placement, which then applies. -/
def placement (equivalent : Option Nat) (originPay concursalMinimumPay : Cents) : Placement :=
  match equivalent with
  | some l => .equivalentLevel l
  | none => if originPay < concursalMinimumPay then .concursalMinimum else .virtualLevel

/-- Source: DLR 6/2024/M [decreto] art. 71 n.º 6 (vigor 1900-01-01). One point per complete year of service in the
entity; credited towards mandatory changes up to 2 positions (`pointsPerPosition` is a parameter). -/
def creditedPositions (completeYears pointsPerPosition : Nat) : Nat :=
  min (completeYears / pointsPerPosition) 2

theorem creditedPositions_le_two (y p : Nat) : creditedPositions y p ≤ 2 := Nat.min_le_right _ _

/-! ## Article 73 — Tesoureiro-Chefe -/

inductive Category | coordenadorTecnico | assistenteTecnico | other
  deriving DecidableEq, Repr

structure TreasurerCandidate where
  indefinitePublicBond : Bool
  category : Category
  yearsTreasuryExperience : Nat
  /-- Competence, aptitude. -/
  competent : Bool
  deriving Repr

/-- Source: DLR 6/2024/M [decreto] art. 73 n.º 3 (vigor 1900-01-01). Eligibility: indefinite public employment bond,
coordenador técnico or assistente técnico, at least 10 years' experience in the Treasury. -/
def treasurerEligible (c : TreasurerCandidate) : Bool :=
  c.indefinitePublicBond && c.category != .other && decide (10 ≤ c.yearsTreasuryExperience) && c.competent

/-- Source: DLR 6/2024/M [decreto] art. 73 n.º 3 (vigor 1900-01-01). Commission of three years, renewable for equal
periods: end of the commission after `renewals` renewals. -/
def commissionEnd (start : Date) (renewals : Nat) : Date := ⟨start.y + 3 * (renewals + 1), start.m, start.d⟩

/-- Source: DLR 6/2024/M [decreto] art. 73 n.º 4 (vigor 1900-01-01). Paid at level 28 of the TRU (plus other
supplements due). -/
def treasurerTruLevel : Nat := 28

/-! ## Articles 74 and 111 — information duties -/

inductive FundingSituation | ownAppropriations | transfersFromBudget
  deriving DecidableEq, Repr

structure Sanction where
  /-- 10 % frozen (own appropriations) or retained (transfers), in 10⁻⁵ cent. -/
  frozenScaled : Int
  retainedScaled : Int
  /-- 74 n.º 4 b): HR and procurement files not processed by the finance department. -/
  filesBlocked : Bool
  deriving DecidableEq, Repr

def tenPercent (situation : FundingSituation) (base : Cents) : Int × Int :=
  match situation with
  | .ownAppropriations => (scaled base 10000, 0)
  | .transfersFromBudget => (0, scaled base 10000)

/-- Source: DLR 6/2024/M [decreto] art. 74 n.º 3 e 4 (vigor 1900-01-01). Quarterly SITEPR upload; failure freezes
10 % of appropriations or retains 10 % of transfers in the following month(s), and blocks HR/procurement files. -/
def sitepSanction (uploadedThisQuarter : Bool) (situation : FundingSituation) (base : Cents) : Sanction :=
  if uploadedThisQuarter then ⟨0, 0, false⟩
  else ⟨(tenPercent situation base).1, (tenPercent situation base).2, true⟩

/-- Source: DLR 6/2024/M [decreto] art. 111 n.º 3 e 4 (vigor 1900-01-01). Failure to submit the financial
statements in the S3CP freezes 10 % of appropriations or retains 10 % of transfers. -/
def s3cpSanction (submitted : Bool) (situation : FundingSituation) (base : Cents) : Sanction :=
  if submitted then ⟨0, 0, false⟩
  else ⟨(tenPercent situation base).1, (tenPercent situation base).2, false⟩

/-- If the two 10 % sanctions are cumulated, an entity failing both duties loses 20 % of its appropriations. -/
theorem cumulative_reading_doubles (base : Cents) :
    (sitepSanction false .ownAppropriations base).frozenScaled +
      (s3cpSanction false .ownAppropriations base).frozenScaled = scaled base 20000 := by
  simp [sitepSanction, s3cpSanction, tenPercent, scaled]; omega

/-! ## Article 79 — Porto Santo insularity subsidy -/

/-- Source: DLR 6/2024/M [decreto] art. 79 n.º 1 (vigor 1900-01-01). 2024 update rate by remuneration: 15 % up to
850 €, 12,5 % up to 970 €, 10 % up to 1 400 €, 7,5 % up to 1 900 €, 5 % up to 2 800 €, none above. -/
def insularityRate (rem : Cents) : Rate :=
  if rem ≤ 85000 then 15000
  else if rem ≤ 97000 then 12500
  else if rem ≤ 140000 then 10000
  else if rem ≤ 190000 then 7500
  else if rem ≤ 280000 then 5000
  else 0

/-- Source: DLR 6/2024/M [decreto] art. 79 n.º 1 e 2 (vigor 1900-01-01). Updated 2024 subsidy (10⁻⁵ cent) for a
covered worker (including those in mobility or cedência in general/special careers): the 2016-2023 value
increased by the bracket rate. -/
def insularitySubsidy2024 (covered : Bool) (base rem : Cents) : Int :=
  if covered then base * (100000 + insularityRate rem) else 0

theorem insularityRate_antitone (a b : Cents) (h : a ≤ b) : insularityRate b ≤ insularityRate a := by
  unfold insularityRate
  unfold Cents Rate at *
  repeat' split
  all_goals omega

/-- With a 100 € subsidy, a worker earning 850,01 € ends with less (pay + subsidy) than one earning 850 €. -/
theorem insularity_cliff :
    85001 * 100000 + insularitySubsidy2024 true 10000 85001 <
      85000 * 100000 + insularitySubsidy2024 true 10000 85000 := by decide

/-! ## Article 92 — enforcement for third parties -/

/-- Source: DLR 6/2024/M [decreto] art. 92 (vigor 1900-01-01). 1 % of the amounts collected by the AT-RAM for third
parties is regional own revenue (10⁻⁵ cent). -/
def atRamShare (collected : Cents) : Int := scaled collected 1000

/-! ## Article 108 — rents of regional leases and concessions -/

/-- Source: DLR 6/2024/M [decreto] art. 108 n.º 2 (vigor 1900-01-01). Proceedings must be started when payment is
more than 90 days overdue without a voluntary settlement agreement. -/
def mustStartRecovery (daysOverdue : Nat) (settlementAgreement : Bool) : Bool :=
  decide (90 < daysOverdue) && !settlementAgreement

/-- Source: DLR 6/2024/M [decreto] art. 108 n.º 3 (vigor 1900-01-01). Quarterly report to the Património
department. -/
def rentReportsPerYear : Nat := 4

/-! ## Article 110 — treasury balances -/

/-- Source: DLR 6/2024/M [decreto] art. 110 (vigor 1900-01-01). Consigned balances may be used for public interest,
without delaying funds owed to third parties, if repaid by the end of 2024. -/
def consignedBalanceUseOk (publicInterest noDelayToThirdParties : Bool) (repaid : Option Date) : Bool :=
  publicInterest && noDelayToThirdParties &&
  match repaid with
  | some d => decide (d ≤ (⟨2024, 12, 31⟩ : Date))
  | none => false

/-! ## Article 115 — collections -/

/-- Source: DLR 6/2024/M [decreto] art. 115 (vigor 1900-01-01). Revenue from 2024 collections deposited by
2025-01-31 may be counted as of 2024-12-31. -/
def mayCountAs2024 (collected deposited : Date) : Bool :=
  collected.y == 2024 && decide (deposited ≤ (⟨2025, 1, 31⟩ : Date))

/-! ## Article 117 — extension of public-works deadlines -/

/-- Source: DLR 6/2024/M [decreto] art. 117 n.º 1 (vigor 1900-01-01). The regime lasts until 2024-12-31. -/
def worksRegimeEnd : Date := ⟨2024, 12, 31⟩

structure WorksRequest where
  inExecution : Bool
  delayed : Bool
  /-- Impossibility of obtaining materials or labour, justified, proven, not imputable to the contractor. -/
  materialsOrLabourNotImputable : Bool
  /-- n.º 3 evidence and n.º 4 new work and payment plans submitted. -/
  evidenceAndPlans : Bool
  prr : Bool
  euFunded : Bool
  received : Date
  extensionDays : Nat
  strictlyNecessaryDays : Nat
  deriving Repr

/-- Source: DLR 6/2024/M [decreto] art. 117 n.º 6 (vigor 1900-01-01). Conjunctive reading of the exclusion. -/
def excludedConj (r : WorksRequest) : Bool := r.prr && r.euFunded

/-- Source: DLR 6/2024/M [decreto] art. 117 n.º 6 (vigor 1900-01-01). Disjunctive reading of the exclusion. -/
def excludedDisj (r : WorksRequest) : Bool := r.prr || r.euFunded

/-- Source: DLR 6/2024/M [decreto] art. 117 n.º 1 a 4 (vigor 1900-01-01). The owner may accept, within 20 days of
receipt and while the regime lasts, an extension for the strictly necessary time, without penalty or extra
payment; `excluded` is one of the two readings of n.º 6. -/
def extensionAcceptable (excluded : WorksRequest → Bool) (r : WorksRequest) (decision : Date) : Bool :=
  r.inExecution && r.delayed && r.materialsOrLabourNotImputable && r.evidenceAndPlans && !excluded r &&
  decide (decision ≤ r.received.addDays 20) && decide (decision ≤ worksRegimeEnd) &&
  decide (r.extensionDays ≤ r.strictlyNecessaryDays)

/-- Source: DLR 6/2024/M [decreto] art. 117 n.º 5 (vigor 1900-01-01). Price revision of the remaining works uses
the payment plan in force on the date of the request. -/
def priceRevisionPlanDate (r : WorksRequest) : Date := r.received

/-- An EU-cofinanced work outside the PRR can be extended under the conjunctive reading only. -/
theorem exclusion_readings_differ :
    let r : WorksRequest := ⟨true, true, true, true, false, true, ⟨2024, 9, 2⟩, 30, 30⟩
    extensionAcceptable excludedConj r ⟨2024, 9, 10⟩ = true ∧
    extensionAcceptable excludedDisj r ⟨2024, 9, 10⟩ = false := by decide +kernel

/-! ## Article 119 — caution regime of DLR 30/2013/M -/

/-- Source: DLR 30/2013/M [decreto] art. 2 n.º 4 (vigor 2013-12-10). Original regime: contracts concluded by
2016-12-31. -/
def cautionRegimeEnd2013 : Date := ⟨2016, 12, 31⟩

/-- Source: DLR 6/2024/M [decreto] art. 119 n.º 1 (vigor 1900-01-01). Regime extended to 2024-12-31. -/
def cautionRegimeEnd2024 : Date := ⟨2024, 12, 31⟩

def cautionContractCovered (concluded : Date) : Bool := decide (concluded ≤ cautionRegimeEnd2024)

/-- Source: DLR 30/2013/M [decreto] art. 3 n.º 1, 4 e 5 (vigor 2013-12-10). Release after one year. -/
def releasePeriod2013 : Nat := 1

/-- Source: DLR 6/2024/M [decreto] art. 119 n.º 2 e 3 (vigor 1900-01-01). Two years for requests filed from entry
into force, one year before. -/
def releasePeriodYears (request : Date) : Nat :=
  if entryIntoForce ≤ request then 2 else releasePeriod2013

/-- A caution release request is timely if the period, counted from reception (or service start), has elapsed. -/
def releaseTimely (start request : Date) : Bool :=
  decide ((⟨start.y + releasePeriodYears request, start.m, start.d⟩ : Date) ≤ request)

/-- Reception on 2023-03-01: a request on 2024-07-29 is timely, the same request on 2024-07-30 is not. -/
theorem late_requester_must_wait :
    releaseTimely ⟨2023, 3, 1⟩ ⟨2024, 7, 29⟩ = true ∧ releaseTimely ⟨2023, 3, 1⟩ ⟨2024, 7, 30⟩ = false := by
  decide +kernel

end Law.Acts.DLR_6_2024_M.P014
