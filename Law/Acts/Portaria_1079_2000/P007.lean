import Law.Common

/-!
# Portaria 1079/2000 (aid for processing and marketing of fishery and aquaculture products), batch 007

## Articles formalized
Portaria 1079/2000 [decreto] arts. 6 (specific access conditions), 7 (selection score AF, exclusion, grouping),
8 (technical appraisal AT), 10 (sectoral appraisal AS), 11 (eligible expenses, caps of al. d) and r), relocation
deduction), 12 (non-eligible expenses), 13 (project types, rates, majorações, 50 % ceiling, form of aid, type 3 caps,
reimbursable-loan terms), 13-A (collective installations), 14 n.os 3-4 (15-day reply, desistência), 15 n.º 4 (90-day
decision period), 16 (contract within 30 days, payment conditions), 17 (promoter obligations with periods).
Nothing triaged.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Aid amounts are kept exact as `cents × milli-percent`
  (units of 10⁻⁵ cent); the statute says nothing about rounding.
* Day periods are modelled as elapsed day counts (the portaria does not say whether they are calendar or
  working days); year periods as elapsed whole years. Judgment facts ("parecer técnico favorável", "componentes
  ambientais ... significativas", "não lhe é imputável", "imperativos legais") are `Bool` inputs. Anexos II, IV and V
  (bonus points, sectoral parameters, PME definition) are not in the batch: their outcome is an input.
* Art. 6 c): "superior a € 100 000" strict. Art. 6 d): the exceptions (unfinished new-unit construction, audits of
  art. 11 o), studies of art. 11 r)) may have started at most 180 days before the application.
* Art. 7: AF is kept ×10 (`3·AE + 3·AT + 4·AS`, or `4·AT + 6·AS` under n.º 4) so it stays integral. "No mínimo, 50
  pontos em qualquer das valências" is ≥ 50 in each valência that enters the formula (AE is not required under
  n.º 4). Whether a project is of art. 3 f), m) or n), or exclusively environmental/hygiene, is an input.
* Art. 11 n.º 2: the relocation deduction is (net value of the abandoned unit + indemnities − land value of the new
  site). It is zero for a legal imperative / PDM case without capacity increase; with a capacity increase it is the
  full deduction times the increase share (input, milli-percent), never more than the full deduction; the corrected
  eligible investment never exceeds that of the new unit. "Na proporção directa desse aumento" does not say relative
  to what; the share is therefore an input.
* Art. 13: type by eligible investment (≤ € 600 000; ≤ € 2 000 000; above). Base 5 % State + 35 % IFOP; majorações
  raise the State share and, for types 2 and 3, only the fundo perdido part (60/40 and 40/60 split "antes da
  aplicação" of the majorações). N.º 2 caps State + IFOP at 50 %; for a PME "esta taxa é acrescida em 10 % ... sob a
  forma de subsídio reembolsável" is read as raising the ceiling to 60 %, the part above 50 % being reimbursable
  (reading A). Type 3 caps (€ 1 820 000 fundo perdido, € 3 500 000 total) applied after the rates; the total cap
  trims the reimbursable part.
* Art. 13-A: "até 35 %" each, so the rates are upper bounds; art. 13 (including its 50 % ceiling) does not apply.
* Art. 13 n.os 3, 4, 6: loan at 0 %, terms counted from payment of the subsidy.
* Art. 17 g)/i): "10 e 6 anos" / "6 ou 10 anos, respectivamente" read as buildings/installations 10 years,
  equipment 6 years.

## Notes (not findings)
* Art. 13 n.º 3 second sentence and n.º 4 (investment ≤ € 50 000) can apply only if "montante do investimento" is
  the eligible investment and differs from the "valor global" of art. 6 c), which must exceed € 100 000; read as
  the global investment the branch is unreachable (`short_loan_branch_unreachable`). Harmless dead clause.
* Art. 13: crossing € 600 000 or € 2 000 000 lowers the fundo perdido part while the total rate stays 40 %
  (`fp_cliff_at_type1Max`): a design choice (form of aid), not an error.
* Art. 13 1.3: with the full 15 % majoração the type 3 fundo perdido rate is 26 % and both caps bind at exactly
  € 7 000 000 (`type3_caps_meet`).
* Art. 12 f) «Aquisição de quaisquer veículos e de equipamentos sem certificado ATP»: if "sem certificado ATP"
  qualifies only "equipamentos", ATP-certified refrigerated vehicles, eligible under art. 11 n.º 1 d) and art. 3 i)
  (read from the DB), would be excluded. The distributive reading is the only one consistent with art. 11 d);
  `art12f_readings_differ` gives the exact case. Treated as a drafting ambiguity, not a finding.
* Art. 13-A allows up to 70 % public aid, above the 50 % ceiling of art. 13 n.º 2, which it expressly disapplies
  (`collective_above_art13_ceiling`).

## Findings
None.

## Left out
Art. 7 n.º 5 ordering is modelled only as group assignment plus a score comparison; art. 11 n.º 1 list items are
inputs (the amounts per alínea); art. 14 n.os 1-2, art. 15 n.os 1-3 and 5, art. 13 n.º 5 (competence and procedure);
art. 16 n.º 4 and 8; art. 17 a), b), d), e), f), h), m) (obligations without a decidable condition).
-/

namespace Law.Acts.Portaria_1079_2000.P007

open Law

/-! ## Art. 6 — specific access conditions -/

/-- Source: Portaria 1079/2000 [decreto] art. 6 c) (vigor 2003-02-16). Minimum global investment: above € 100 000. -/
def minGlobalInvestment : Cents := 10000000

/-- Source: Portaria 1079/2000 [decreto] art. 6 d) (vigor 2003-02-16). Exceptions may start up to 180 days before. -/
def preStartWindowDays : Nat := 180

/-- Facts of an application relevant to art. 6. -/
structure Access where
  hasVetNumber : Bool
  newEstablishment : Bool
  installationAuthorised : Bool       -- at the application date
  alterationsNeedAuthorisation : Bool
  alterationsAuthorised : Bool        -- at the application date
  globalInvestment : Cents
  /-- `none`: execution not started; `some (k, exc)`: started `k` days before the application, `exc` true if the
  work started is one of the exceptions (unfinished new-unit construction, art. 11 o) audits, art. 11 r) studies). -/
  started : Option (Nat × Bool)

/-- Source: Portaria 1079/2000 [decreto] art. 6 (vigor 2003-02-16). All four specific access conditions a)-d). -/
def accessOk (a : Access) : Bool :=
  -- a) vet number, or a new establishment with installation authorisation
  (a.hasVetNumber || (a.newEstablishment && a.installationAuthorised)) &&
  -- b) authorisation-requiring alterations in establishments with a vet number must be authorised
  (!(a.hasVetNumber && a.alterationsNeedAuthorisation) || a.alterationsAuthorised) &&
  -- c) global investment strictly above € 100 000
  decide (a.globalInvestment > minGlobalInvestment) &&
  -- d) not started, except the listed works started at most 180 days before
  (match a.started with
   | none => true
   | some (k, exc) => exc && decide (k ≤ preStartWindowDays))

/-! ## Arts. 7, 8, 10 — selection score -/

/-- Source: Portaria 1079/2000 [decreto] art. 8 n.os 1-2 (vigor 1900-01-01). AT: 0 if unfavourable; else 50 plus
the anexo II majorações capped at 50. -/
def technicalScore (favourable : Bool) (bonusPoints : Nat) : Nat :=
  if favourable then 50 + min bonusPoints 50 else 0

/-- Source: Portaria 1079/2000 [decreto] art. 10 n.º 2 (vigor 1900-01-01). AS: sum of the anexo IV parameters,
capped at 100. -/
def sectoralScore (paramSum : Nat) : Nat := min paramSum 100

/-- Source: Portaria 1079/2000 [decreto] art. 7 n.º 4 (vigor 2001-02-03). AE not required for art. 3 f), m), n)
projects or projects exclusively environmental / hygiene-sanitary. -/
def aeRequired (art3fmn exclusivelyEnvOrHygiene : Bool) : Bool := !(art3fmn || exclusivelyEnvOrHygiene)

/-- Source: Portaria 1079/2000 [decreto] art. 7 n.os 1, 4 (vigor 2001-02-03). AF ×10: `3AE+3AT+4AS` or `4AT+6AS`. -/
def af10 (aeReq : Bool) (ae tech as : Nat) : Nat :=
  if aeReq then 3 * ae + 3 * tech + 4 * as else 4 * tech + 6 * as

/-- Source: Portaria 1079/2000 [decreto] art. 7 n.º 3 (vigor 2001-02-03). Excluded below 50 points in any valência. -/
def admitted (aeReq : Bool) (ae tech as : Nat) : Bool :=
  (!aeReq || decide (50 ≤ ae)) && decide (50 ≤ tech) && decide (50 ≤ as)

/-- Source: Portaria 1079/2000 [decreto] art. 7 n.º 5 (vigor 2001-02-03). The two ranking groups. -/
inductive Group | lisboaValeTejo | restoContinente
  deriving DecidableEq, Repr

/-- Source: Portaria 1079/2000 [decreto] art. 7 n.º 5 (vigor 2001-02-03). `p` ranks ahead of `q` iff same group
and higher AF. -/
def ranksAhead (gp gq : Group) (afp afq : Nat) : Bool := gp == gq && decide (afq < afp)

/-- An unfavourable technical opinion always excludes the application (art. 8 n.º 2 with art. 7 n.º 3). -/
theorem unfavourable_excluded (aeReq : Bool) (ae b as : Nat) :
    admitted aeReq ae (technicalScore false b) as = false := by
  simp [admitted, technicalScore]

/-- A favourable technical opinion always clears the AT threshold, and AT never exceeds 100. -/
theorem favourable_at_bounds (b : Nat) :
    50 ≤ technicalScore true b ∧ technicalScore true b ≤ 100 := by
  simp [technicalScore]; omega

/-- Every admitted application has AF ≥ 50 (AF ×10 ≥ 500), under either formula. -/
theorem admitted_af_ge_50 (aeReq : Bool) (ae tech as : Nat) (h : admitted aeReq ae tech as = true) :
    500 ≤ af10 aeReq ae tech as := by
  cases aeReq <;> simp [admitted, af10] at * <;> omega

/-! ## Art. 11 — eligible expenses -/

/-- Source: Portaria 1079/2000 [decreto] art. 11 n.º 1 d), n.º 3 a) (vigor 2003-02-16). ATP transport ≤ 20 %. -/
def transportCap : Rate := 20000
/-- Source: Portaria 1079/2000 [decreto] art. 11 n.º 1 r), n.º 3 b) (vigor 2003-02-16). General costs ≤ 12 %. -/
def generalCostsCap : Rate := 12000

/-- Source: Portaria 1079/2000 [decreto] art. 11 n.º 1 d), n.º 3 a) (vigor 2003-02-16). Eligible al. d) amount,
×100000: capped at 20 % of the other alíneas except r). -/
def eligibleD (others transport : Cents) : Int := min (transport * 100000) (others * transportCap)

/-- Source: Portaria 1079/2000 [decreto] art. 11 n.º 1 r), n.º 3 b) (vigor 2003-02-16). Eligible al. r) amount,
×100000: capped at 12 % of all other alíneas including the eligible al. d). -/
def eligibleR (others transport general : Cents) : Int :=
  min (general * 100000) ((others * 100000 + eligibleD others transport) * generalCostsCap / 100000)

/-- Source: Portaria 1079/2000 [decreto] art. 11 n.os 1, 3 (vigor 2003-02-16). Total eligible expense ×100000. -/
def eligibleTotal (others transport general : Cents) : Int :=
  others * 100000 + eligibleD others transport + eligibleR others transport general

/-- The caps of al. d) and r) together never add more than 34.4 % on top of the other alíneas (1.2 × 1.12). -/
theorem eligibleTotal_le (o t g : Cents) :
    eligibleTotal o t g ≤ o * 134400 := by
  unfold eligibleTotal eligibleR eligibleD transportCap generalCostsCap
  simp only [Cents] at *
  generalize hd : min (t * 100000) (o * 20000) = d
  have h1 : d ≤ o * 20000 := hd ▸ Int.min_le_right _ _
  have h2 := Int.min_le_right (g * 100000) ((o * 100000 + d) * 12000 / 100000)
  simp only [Cents, Rate] at *
  omega

/-- Relocation facts of art. 11 n.º 2. -/
structure Relocation where
  newEligible : Cents
  abandonedNetValue : Cents
  indemnities : Cents
  newLandValue : Cents
  legalOrPdm : Bool          -- legal imperative, or PDM fixes a different use for the old site
  capacityIncrease : Bool
  increaseShare : Rate       -- the "proporção directa" of the capacity increase, milli-percent

/-- Source: Portaria 1079/2000 [decreto] art. 11 n.º 2 (vigor 2003-02-16). Full deduction: abandoned net value plus
indemnities, minus the land value of the new site. -/
def fullDeduction (r : Relocation) : Cents := r.abandonedNetValue + r.indemnities - r.newLandValue

/-- Source: Portaria 1079/2000 [decreto] art. 11 n.º 2 (vigor 2003-02-16). Deduction ×100000: full; none for a
legal/PDM case without capacity increase; proportional to the increase (never above full) otherwise. -/
def deduction (r : Relocation) : Int :=
  if r.legalOrPdm then
    if r.capacityIncrease then min (fullDeduction r * r.increaseShare) (fullDeduction r * 100000) else 0
  else fullDeduction r * 100000

/-- Source: Portaria 1079/2000 [decreto] art. 11 n.º 2 (vigor 2003-02-16). Corrected eligible investment ×100000,
never above the new unit's eligible investment. -/
def correctedEligible (r : Relocation) : Int := min (r.newEligible * 100000 - deduction r) (r.newEligible * 100000)

/-- A legal/PDM relocation never ends with less eligible investment than an ordinary one. -/
theorem legalPdm_no_worse (r : Relocation) :
    correctedEligible { r with legalOrPdm := false } ≤ correctedEligible { r with legalOrPdm := true } := by
  unfold correctedEligible deduction fullDeduction at *
  simp only [Bool.false_eq_true, if_false, if_true]
  split <;> omega

/-! ## Art. 12 — non-eligible expenses -/

/-- Features of an expense relevant to art. 12. -/
structure Expense where
  landPurchase : Bool
  leasedOrALD : Bool
  purchaseOptionStipulatedAndPaid : Bool  -- by the request for payment of the balance
  provisionalWorksUnrelated : Bool
  secondHand : Bool
  embellishmentOrMaintenance : Bool
  isVehicle : Bool
  isEquipment : Bool
  atpCertified : Bool
  mobileCommsOrOffice : Bool
  runningCost : Bool
  consumable : Bool
  amortisationMonths : Nat               -- period allowed by tax law
  dispensable : Bool
  retail : Bool
  nonHumanConsumption : Bool
  exclusivelyByProducts : Bool
  financialOrAdminOrWorkingCapital : Bool
  isArt11rGuaranteeCost : Bool
  undocumented : Bool
  recoverableVat : Bool

/-- Source: Portaria 1079/2000 [decreto] art. 12 f) (vigor 2003-02-16). Distributive reading: vehicles and
equipment are excluded only without an ATP certificate. -/
def excludedF (e : Expense) : Bool := (e.isVehicle || e.isEquipment) && !e.atpCertified

/-- Source: Portaria 1079/2000 [decreto] art. 12 f) (vigor 2003-02-16). Literal alternative: any vehicle is
excluded; equipment only without an ATP certificate. -/
def excludedFLiteral (e : Expense) : Bool := e.isVehicle || (e.isEquipment && !e.atpCertified)

/-- Source: Portaria 1079/2000 [decreto] art. 12 (vigor 2003-02-16). The expense is not caught by any alínea a)-q)
(with the exceptions of b), n), o)); f) under the distributive reading. -/
def notExcluded (e : Expense) : Bool :=
  !e.landPurchase &&
  !(e.leasedOrALD && !e.purchaseOptionStipulatedAndPaid) &&
  !e.provisionalWorksUnrelated && !e.secondHand && !e.embellishmentOrMaintenance &&
  !excludedF e && !e.mobileCommsOrOffice && !e.runningCost && !e.consumable &&
  !decide (e.amortisationMonths ≤ 12) && !e.dispensable && !e.retail &&
  !(e.nonHumanConsumption && !e.exclusivelyByProducts) &&
  !(e.financialOrAdminOrWorkingCapital && !e.isArt11rGuaranteeCost) &&
  !e.undocumented && !e.recoverableVat

/-- The two readings of art. 12 f) differ exactly on ATP-certified vehicles, i.e. the transport means made
eligible by art. 11 n.º 1 d). -/
theorem art12f_readings_differ (e : Expense) :
    excludedF e ≠ excludedFLiteral e ↔ (e.isVehicle = true ∧ e.atpCertified = true) := by
  cases h1 : e.isVehicle <;> cases h2 : e.isEquipment <;> cases h3 : e.atpCertified <;>
    simp [excludedF, excludedFLiteral, h1, h2, h3]

/-! ## Art. 13 — nature and amount of aid -/

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.º 1.1 (vigor 2013-08-03). Type 1: eligible ≤ € 600 000. -/
def type1Max : Cents := 60000000
/-- Source: Portaria 1079/2000 [decreto] art. 13 n.º 1.2 (vigor 2013-08-03). Type 2: eligible ≤ € 2 000 000. -/
def type2Max : Cents := 200000000

inductive PType | t1 | t2 | t3
  deriving DecidableEq, Repr

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 1.1-1.3 (vigor 2013-08-03). Project type by eligible
investment. -/
def ptype (elig : Cents) : PType :=
  if elig ≤ type1Max then .t1 else if elig ≤ type2Max then .t2 else .t3

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 1.1 a), 1.2 a), 1.3 a) (vigor 2013-08-03). State 5 %. -/
def stateBase : Rate := 5000
/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 1.1 a), 1.2 a), 1.3 a) (vigor 2013-08-03). IFOP 35 %. -/
def ifopRate : Rate := 35000

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 1.1 c), 1.2 c2), 1.3 c2) (vigor 2013-08-03). Jobs needed for
the 5 % job majoração: 4, 6, 10. -/
def jobsThreshold : PType → Nat
  | .t1 => 4 | .t2 => 6 | .t3 => 10

structure Profile where
  environmentalOrEnergy : Bool
  jobsCreated : Nat
  demoOrIso9000 : Bool
  conservas : Bool
  pme : Bool

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 1.1 b)-e), 1.2 c), 1.3 c) (vigor 2013-08-03). Sum of the
majorações of the State share (no demonstration/ISO majoração for type 3). -/
def bonusRate (t : PType) (p : Profile) : Rate :=
  (if p.environmentalOrEnergy then 5000 else 0) +
  (if jobsThreshold t ≤ p.jobsCreated then 5000 else 0) +
  (if p.demoOrIso9000 && t != .t3 then 10000 else 0) +
  (if p.conservas then 5000 else 0)

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.º 2 (vigor 2013-08-03). State + IFOP ceiling 50 %. -/
def ceiling : Rate := 50000
/-- Source: Portaria 1079/2000 [decreto] art. 13 n.º 2 (vigor 2013-08-03). PME: +10 % as reimbursable subsidy. -/
def pmeExtra : Rate := 10000

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.º 2 (vigor 2013-08-03). Total aid rate after the ceiling
(reading A: 60 % for a PME). -/
def totalRate (t : PType) (p : Profile) : Rate :=
  min (stateBase + ifopRate + bonusRate t p) (if p.pme then ceiling + pmeExtra else ceiling)

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 1.1 f), 1.2 b), 1.3 b) (vigor 2013-08-03). Fundo perdido
share of the 40 % base: all, 60 %, 40 %. -/
def baseFP : PType → Rate
  | .t1 => 40000 | .t2 => 24000 | .t3 => 16000

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 1.2 c), 1.3 c), n.º 2 (vigor 2013-08-03). Fundo perdido rate:
base share plus majorações, within the 50 % ceiling. -/
def fpRate (t : PType) (p : Profile) : Rate := baseFP t + min (bonusRate t p) (ceiling - 40000)

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 1.2 b), 1.3 b), n.º 2 (vigor 2013-08-03). Reimbursable rate:
the rest of the total rate. -/
def reimbRate (t : PType) (p : Profile) : Rate := totalRate t p - fpRate t p

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.º 1.3 d) (vigor 2013-08-03). Type 3 fundo perdido cap. -/
def type3FPCap : Cents := 182000000
/-- Source: Portaria 1079/2000 [decreto] art. 13 n.º 1.3 d) (vigor 2013-08-03). Type 3 total aid cap. -/
def type3TotalCap : Cents := 350000000

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 1, 2 (vigor 2013-08-03). Fundo perdido amount ×100000. -/
def fpAmount (elig : Cents) (p : Profile) : Int :=
  let t := ptype elig
  let raw := elig * fpRate t p
  if t = .t3 then min raw (type3FPCap * 100000) else raw

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 1, 2 (vigor 2013-08-03). Total aid amount ×100000. -/
def totalAmount (elig : Cents) (p : Profile) : Int :=
  let t := ptype elig
  let raw := fpAmount elig p + elig * reimbRate t p
  if t = .t3 then min raw (type3TotalCap * 100000) else raw

/-- The aid rate never exceeds 50 %, or 60 % for a PME. -/
theorem totalRate_le (t : PType) (p : Profile) :
    totalRate t p ≤ (if p.pme then 60000 else 50000) := by
  unfold totalRate ceiling pmeExtra
  cases p.pme <;> simp only [Bool.false_eq_true, if_false, if_true, Rate] <;> omega

/-- The fundo perdido rate never exceeds 50 %, so a PME's extra 10 % is always reimbursable. -/
theorem fpRate_le (t : PType) (p : Profile) : fpRate t p ≤ 50000 := by
  have := Int.min_le_right (bonusRate t p) (ceiling - 40000)
  have hb : baseFP t ≤ 40000 := by cases t <;> decide
  unfold fpRate; unfold ceiling at *; simp only [Rate] at *; omega

/-- Crossing € 600 000 of eligible investment (no majorações) lowers the fundo perdido from € 240 000 to about
€ 144 000, while the total rate is 40 % on both sides. -/
theorem fp_cliff_at_type1Max :
    let p : Profile := ⟨false, 0, false, false, false⟩
    fpAmount type1Max p = 24000000 * 100000 ∧ fpAmount (type1Max + 1) p = 14400000 * 100000 + 24000 ∧
    totalRate (ptype type1Max) p = totalRate (ptype (type1Max + 1)) p := by
  decide

/-- Type 3 with all majorações (non-PME): fundo perdido rate 26 %, total 50 %; both caps bind at exactly
€ 7 000 000. -/
theorem type3_caps_meet :
    let p : Profile := ⟨true, 10, false, true, false⟩
    fpRate .t3 p = 26000 ∧ totalRate .t3 p = 50000 ∧
    700000000 * 26000 = type3FPCap * 100000 ∧ 700000000 * 50000 = type3TotalCap * 100000 := by
  decide

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.º 3 (vigor 2013-08-03). Threshold for the long loan term. -/
def loanThreshold : Cents := 5000000

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 3, 4 (vigor 2013-08-03). Loan (grace, repayment, maximum)
years: 3/3/6 above € 50 000, 2/2/4 otherwise; on a reasoned request to IFAP the maximum becomes 8 or 6 years. -/
def loanTerms (investment : Cents) (exceptional : Bool) : Nat × Nat × Nat :=
  if investment > loanThreshold then (3, 3, if exceptional then 8 else 6)
  else (2, 2, if exceptional then 6 else 4)

/-- Source: Portaria 1079/2000 [decreto] art. 13 n.os 3, 6 (vigor 2013-08-03). Interest-free loan; the instalment is
due in time if paid within the maximum term counted from the payment of the subsidy. -/
def loanRepaidInTime (investment : Cents) (exceptional : Bool) (yearsFromPayment : Nat) : Bool :=
  decide (yearsFromPayment ≤ (loanTerms investment exceptional).2.2)

/-- Read with "montante do investimento" as the global investment of art. 6 c), the short-loan branch of art. 13
n.os 3-4 is unreachable for any admitted application. -/
theorem short_loan_branch_unreachable (a : Access) (h : accessOk a = true) (e : Bool) :
    loanTerms a.globalInvestment e = (3, 3, if e then 8 else 6) := by
  have : a.globalInvestment > minGlobalInvestment := by
    by_cases hc : a.globalInvestment > minGlobalInvestment
    · exact hc
    · simp [accessOk, hc] at h
  unfold loanTerms loanThreshold; unfold minGlobalInvestment at this
  simp only [Cents] at *
  rw [if_pos (by omega)]

/-! ## Art. 13-A — collective installations -/

/-- Source: Portaria 1079/2000 [decreto] art. 13-A a) (vigor 2001-02-03). State up to 35 %. -/
def collectiveStateMax : Rate := 35000
/-- Source: Portaria 1079/2000 [decreto] art. 13-A a) (vigor 2001-02-03). IFOP up to 35 %. -/
def collectiveIfopMax : Rate := 35000

/-- Source: Portaria 1079/2000 [decreto] art. 13-A (vigor 2001-02-03). Collective environmental installation: rates
within the maxima, all as fundo perdido (art. 13 disapplied). -/
def collectiveOk (state ifop : Rate) : Bool :=
  decide (0 ≤ state ∧ state ≤ collectiveStateMax ∧ 0 ≤ ifop ∧ ifop ≤ collectiveIfopMax)

theorem collective_above_art13_ceiling :
    collectiveOk 35000 35000 = true ∧ collectiveStateMax + collectiveIfopMax > ceiling + pmeExtra := by
  decide

/-! ## Art. 14 n.os 3-4 — requests for clarification -/

/-- Source: Portaria 1079/2000 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Default reply period: 15 days. -/
def replyDays : Nat := 15

/-- Source: Portaria 1079/2000 [decreto] art. 14 n.os 3-4 (vigor 1900-01-01). The application lapses (desistência)
if the promoter does not reply within the period (15 days unless another is fixed), unless within that period it
shows the failure is not imputable to it. -/
def application_lapses (fixedDays : Option Nat) (replyDay : Option Nat) (showsNotImputableDay : Option Nat) : Bool :=
  let lim := fixedDays.getD replyDays
  let replied := match replyDay with | some d => decide (d ≤ lim) | none => false
  let excused := match showsNotImputableDay with | some d => decide (d ≤ lim) | none => false
  !replied && !excused

/-! ## Art. 15 n.º 4 — decision period -/

/-- Source: Portaria 1079/2000 [decreto] art. 15 n.º 4 (vigor 2003-02-16). Decision within 90 days. -/
def decisionDays : Nat := 90

/-- Source: Portaria 1079/2000 [decreto] art. 15 n.º 4 (vigor 2003-02-16). Decision deadline: 90 days from the
application, running only once the file is complete and restarting (interruption) at each request answered; inputs
are day numbers. -/
def decisionDeadline (submitted completed : Nat) (requestsAnswered : List Nat) : Nat :=
  (requestsAnswered.foldl max (max submitted completed)) + decisionDays

theorem decisionDeadline_ge (s c : Nat) (rs : List Nat) : s + decisionDays ≤ decisionDeadline s c rs := by
  unfold decisionDeadline
  suffices ∀ (a : Nat) (l : List Nat), a ≤ l.foldl max a by
    have := this (max s c) rs; omega
  intro a l; induction l generalizing a with
  | nil => simp
  | cons x xs ih => simp only [List.foldl]; have := ih (max a x); omega

/-! ## Art. 16 — contract and payments -/

/-- Source: Portaria 1079/2000 [decreto] art. 16 n.º 1 (vigor 2003-02-16). Contract within 30 days. -/
def contractDays : Nat := 30
/-- Source: Portaria 1079/2000 [decreto] art. 16 n.º 2 (vigor 2003-02-16). Excuse within the next 15 days. -/
def contractExcuseDays : Nat := 15

/-- Source: Portaria 1079/2000 [decreto] art. 16 n.os 1-2 (vigor 2003-02-16). The right to aid is kept if the
contract is signed within 30 days of receiving the award notice, or if the promoter proves within the following 15
days that the delay is not imputable to it (days counted from receipt). -/
def keepsRight (signedDay : Option Nat) (proofDay : Option Nat) : Bool :=
  (match signedDay with | some d => decide (d ≤ contractDays) | none => false) ||
  (match proofDay with
   | some d => decide (contractDays < d ∧ d ≤ contractDays + contractExcuseDays)
   | none => false)

/-- Source: Portaria 1079/2000 [decreto] art. 16 n.os 3, 5 (vigor 2003-02-16). First instalment: contributions
regularised and at least 25 % of the eligible investment realised. -/
def firstInstalmentPayable (regularised : Bool) (realised elig : Cents) : Bool :=
  regularised && decide (elig ≤ 4 * realised)

/-- Source: Portaria 1079/2000 [decreto] art. 16 n.º 6 (vigor 2003-02-16). Cumulative payments ×eligible never
exceed aid × realised (proportional payment). -/
def paymentsProportional (paid aid realised elig : Cents) : Bool := decide (paid * elig ≤ aid * realised)

/-- Source: Portaria 1079/2000 [decreto] art. 16 n.º 6 (vigor 2003-02-16). The last instalment is at least 10 % of
the aid; for a new construction it is paid only after proof of the veterinary control number. -/
def lastInstalmentPayable (last aid : Cents) (newConstruction vetNumber : Bool) : Bool :=
  decide (aid ≤ 10 * last) && (!newConstruction || vetNumber)

/-- Source: Portaria 1079/2000 [decreto] art. 16 n.º 7 (vigor 2003-02-16). Reimbursable subsidy released only after
the fundo perdido is paid. -/
def reimbursableReleasable (fpFullyPaid : Bool) : Bool := fpFullyPaid

/-- With proportional payment, nothing beyond 75 % of the aid can be paid before 75 % of the investment is
realised; in particular the reserved last 10 % cannot be reached early. -/
theorem proportional_caps_early (paid aid realised elig : Cents) (he : 0 < elig) (ha : 0 ≤ aid)
    (h : paymentsProportional paid aid realised elig = true) (hr : 4 * realised ≤ 3 * elig) :
    4 * paid ≤ 3 * aid := by
  unfold paymentsProportional at h; simp at h
  simp only [Cents] at *
  have h1 : 4 * paid * elig ≤ 3 * aid * elig := by
    have := Int.mul_le_mul_of_nonneg_left hr ha
    have e1 : 4 * paid * elig = 4 * (paid * elig) := by rw [Int.mul_assoc]
    have e2 : 3 * aid * elig = aid * (3 * elig) := by
      rw [Int.mul_comm 3 aid, Int.mul_assoc]
    have e3 : aid * (4 * realised) = 4 * (aid * realised) := by
      rw [← Int.mul_assoc, Int.mul_comm aid 4, Int.mul_assoc]
    simp only [Cents] at *
    omega
  exact Int.le_of_mul_le_mul_right h1 he

/-! ## Art. 17 — promoter obligations -/

/-- Source: Portaria 1079/2000 [decreto] art. 17 c) (vigor 1900-01-01). Start within 180 days of the contract. -/
def startDays : Nat := 180
/-- Source: Portaria 1079/2000 [decreto] art. 17 c) (vigor 1900-01-01). Complete within 2 years of the contract. -/
def completionYears : Nat := 2

/-- Source: Portaria 1079/2000 [decreto] art. 17 c) (vigor 1900-01-01). Execution on time (days and whole years
elapsed since the contract). -/
def executionOnTime (startDay : Nat) (contract completion : Date) : Bool :=
  decide (startDay ≤ startDays) &&
  decide (completion ≤ ⟨contract.y + completionYears, contract.m, contract.d⟩)

/-- Source: Portaria 1079/2000 [decreto] art. 17 g), i) (vigor 1900-01-01). Insurance and non-alienation period:
10 years for buildings/installations, 6 for equipment. -/
def lockYears (isBuilding : Bool) : Nat := if isBuilding then 10 else 6

/-- Source: Portaria 1079/2000 [decreto] art. 17 i) (vigor 1900-01-01). Alienation is lawful if authorised by the
manager or after the period (from acquisition for equipment, end of works for installations). -/
def alienationOk (isBuilding authorised : Bool) (yearsSince : Nat) : Bool :=
  authorised || decide (lockYears isBuilding ≤ yearsSince)

/-- Source: Portaria 1079/2000 [decreto] art. 17 g) (vigor 1900-01-01). Insurance of at least the aid amount during
the lock period after completion of the works. -/
def insuranceOk (isBuilding : Bool) (insured aid : Cents) (yearsCovered : Nat) : Bool :=
  decide (aid ≤ insured) && decide (lockYears isBuilding ≤ yearsCovered)

/-- Source: Portaria 1079/2000 [decreto] art. 17 j) (vigor 1900-01-01). Report within one year of material
completion. -/
def reportOnTime (completion report : Date) : Bool :=
  decide (report ≤ ⟨completion.y + 1, completion.m, completion.d⟩)

/-- Source: Portaria 1079/2000 [decreto] art. 17 l) (vigor 1900-01-01). While reimbursable aid is outstanding, the
previous year's tax returns are due by 30 June of each year. -/
def taxReturnsOnTime (outstanding : Bool) (year : Nat) (sent : Option Date) : Bool :=
  !outstanding || (match sent with | some s => decide (s ≤ ⟨year, 6, 30⟩) | none => false)

end Law.Acts.Portaria_1079_2000.P007
