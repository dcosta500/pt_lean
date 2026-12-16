import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 424-B/2008 (PROMAR aquaculture investment aid regulation): promoters, access, eligible expenses,
# selection score, aid rates, application, decision, payment, advances, obligations

## Articles formalized (all from the [anexo], the Regulamento)
2 (promoters: SMEs and other firms with < 750 workers or turnover < 200 M€), 4 (access conditions: licence by type of
works, title to the land, eligible investment ≥ 10 000 €), 6 (eligible expenses; caps on n), s) and t)–v)), 7 (ineligible
expenses; the leasing purchase-option deadlines of g) and the excess-cost rule of h)), 8 (final score PF and the three
formulas; exclusion below 50 points; two regional groups), 9 (aid rates, majorações and caps; "novas espécies"),
12 (10-day reply on pain of filing; closing of applications on 2013-12-31 unless the Gestor fixes another date),
13 (competence by the 2 500 000 € line; 50-day decision period suspended by requests; IFAP 10 + 10 days),
14 (payment: first instalment after 5 % realised; proportional payment; last instalment ≥ 10 %), 15 (advance up to
50 %; six months to show 50 % realised; penalty and refund; advance + payments ≤ aid), 16 (start within 180 days,
conclusion within 2 years or by 2015-06-30 for long leasing operations; balanced financial situation unless art. 8
waives VE; relocation; extension).

## Modelling choices and readings
* Money in cents (`Law.Cents`), rates in milli-percent (`Law.Rate`). Scores are natural numbers of points; the final score
  is kept in tenths of a point (`pf10`) so that 0,3 / 0,4 / 0,5 stay exact.
* Facts the regulation leaves to other acts or to judgment (SME status under Rec. 2003/361/CE, licences, "boas
  perspetivas de mercado", "tecnologia inovadora", "razões não imputáveis ao promotor", the Gestor's dates) are inputs.
* Art. 2 n.º 1 b) is read literally with "ou": fewer than 750 workers *or* turnover below 200 M€ suffices
  (`art2_or_reading`). The autonomy criterion only affects how the inputs are computed.
* Art. 6 n.º 1 n): "desde que ... não exceda o total de 37 000 €, nem 500 € por metro quadrado" is read as a condition
  (all-or-nothing), as the wording "desde que" says; see `vigilante_cliff`. The caps of n.os 2 and 3 ("não pode
  ultrapassar") are read as caps on the eligible amount. The regulation gives no rounding rule; the caps are floored to
  the cent.
* Art. 8 n.os 3 and 4 overlap below 25 000 €: n.º 3 (PF = AT) is applied there, as the more specific rule whose formula
  already omits VE; literally n.º 4 would give 0,5 AT + 0,5 AE (`art8_overlap_readings`). Not a finding: n.º 3 says AE is
  not required, so the n.º 4 formula cannot be applied as written.
* Art. 8 n.º 5: a candidate is excluded below 50 points in any appraisal that enters its formula.
* Art. 9: majorações are added to the 35 % base and then capped by n.º 3; they apply only to SMEs (n.º 2), the large
  firms of art. 2 n.º 1 b) get the flat rates of n.º 1. "Exportação de, pelo menos, um terço" is `3·export ≥ total`;
  "em pelo menos 50 %" is `2·new ≥ total`; a new species is one with national production < 500 t and good prospects.
* Day periods (arts. 12, 13, 15 n.º 4 b), 16 b)): the regulation gives no counting rule. Arts. 12 and 13 are modelled on
  counted days supplied by the caller (`Nat`); art. 15 n.º 4 b) and art. 16 b) "180 dias" use calendar days
  (`Date.addDays`). Month and year periods (art. 7 g) i), 15 n.º 3, 16 b)) use `Law.Prazos.addMonths` (corresponding day,
  or last day of the month). These are modelling choices.
* Art. 14 n.º 3 proportionality is read as: cumulative instalments ≤ aid × realised / eligible (floored); the advance of
  art. 15 is checked only against the global ceiling of art. 15 n.º 7.

## Notes (not findings)
* Art. 6 n.º 1 n) is a cliff: 37 000 € of guard housing is fully eligible, one cent more makes all of it ineligible
  (`vigilante_cliff`); the same holds for the 500 €/m² limit.
* Art. 6: expenses s) and t)–v) together can never exceed 28 % of the a)–p) base (`art6_capped_share`); q) and r) are
  uncapped by this article (q) is limited by Despacho Normativo 4-A/2008, not read here).
* Art. 9: in Lisboa an SME gets either 35 % or 40 %, whatever its majorações (`lisboa_sme_two_values`); elsewhere the
  majorações can add up to 90 % before the 60 % cap (`majoracao_bounds`, `majoracao_max_attained`, `cap_binds_outside_lisboa`). SMEs always get a
  higher rate than large firms in the same region (`sme_above_large`).
* Art. 7 g) / art. 16 b): for operations with contracts received late, the fixed 2015-06-30 date for "demais operações"
  leaves less time than the 2 years given to short operations (`long_leasing_less_time`). Art. 16 b) otherwise requires
  every project to conclude within 2 years, so the "operações de prazo superior a 24 meses" of art. 7 g) ii) only exist
  as leasing cases or via the extension of art. 16 n.º 3. A design choice of the transition, not an error.
* Art. 8 n.º 3 applies to admissible projects: the art. 4 c) floor of 10 000 € is below 25 000 € (`art8_atOnly_reachable`).
* Art. 15 n.º 4: a refund can only be demanded once the penalty already applies (`refund_implies_penalty`).
* Art. 16 n.º 1 f) waives the financial-balance proof exactly when art. 8 n.º 4 waives VE (`art16f_waiver_iff_no_ve`).

## Findings
None.

## Left out
Art. 8 n.º 2 and annexes II/III (score computation, financial balance) are not in this batch; art. 8 n.º 6 only splits
the ranking into two groups (`group`); art. 12 n.º 4 (powers of the Gestor on reopening), art. 13 n.º 1 competence beyond
the threshold test, art. 15 n.os 5–6 (guarantees, PROMAR funds) and art. 16 n.º 1 a), c)–e) are qualitative and appear
only as Bool inputs where they gate a rule. The amount of interest at the taxa legal (art. 15 n.º 4) is a parameter.
-/

namespace Law.Acts.Portaria_424_B_2008.P007

open Law Law.Date

/-! ## Art. 2 — promoters -/

structure Promotor where
  /-- object is aquaculture or depuration and dispatch of bivalve molluscs -/
  aquacultureObject : Bool
  /-- micro, small or medium enterprise under Rec. 2003/361/CE (external definition) -/
  isSME : Bool
  /-- workers, counted with the autonomy criterion of the Recommendation -/
  workers : Nat
  /-- turnover, counted with the autonomy criterion of the Recommendation -/
  turnover : Cents

inductive PromoterCategory | sme | large
  deriving DecidableEq, Repr

/-- Source: Portaria 424-B/2008 [anexo] art. 2 n.º 1 a) b) (vigor 1900-01-01). Eligible promoter: aquaculture or bivalve
depuration/dispatch firm that is an SME (a) or has fewer than 750 workers or turnover under 200 M€ (b). -/
def category (p : Promotor) : Option PromoterCategory :=
  if !p.aquacultureObject then none
  else if p.isSME then some .sme
  else if p.workers < 750 || p.turnover < 20000000000 then some .large
  else none

/-- Literal "ou": a non-SME with 10 000 workers but 150 M€ turnover still qualifies under b). -/
theorem art2_or_reading :
    category ⟨true, false, 10000, 15000000000⟩ = some .large := by decide

/-! ## Art. 4 — access conditions of the project -/

inductive Works | newEstablishment | modernisation
  deriving DecidableEq, Repr

structure Projeto where
  works : Works
  hasInstallationAuth : Bool
  hasExploitationLicence : Bool
  /-- the project includes alterations for which an alteration authorisation is required -/
  alterationAuthRequired : Bool
  hasAlterationAuth : Bool
  /-- property of land and facilities, or right to use them, is proved -/
  titleProved : Bool
  eligibleInvestment : Cents

/-- Source: Portaria 424-B/2008 [anexo] art. 4 a) b) c) (vigor 1900-01-01). Access conditions: installation
authorisation (new) or exploitation licence (modernisation), alteration authorisation where required, title to land,
eligible investment ≥ 10 000 €. -/
def art4Access (p : Projeto) : Bool :=
  (match p.works with
   | .newEstablishment => p.hasInstallationAuth
   | .modernisation => p.hasExploitationLicence) &&
  (!p.alterationAuthRequired || p.hasAlterationAuth) &&
  p.titleProved &&
  decide (1000000 ≤ p.eligibleInvestment)

/-! ## Art. 6 — eligible expenses and their caps -/

structure Despesas where
  /-- expenses a) to p) other than n), already restricted to those directly related to the activity -/
  aToPOther : Cents
  /-- n) guard housing (inside the establishment area): cost and floor area in m² -/
  guardCost : Cents
  guardArea : Nat
  guardInside : Bool
  /-- q) training, r) HACCP plans -/
  q : Cents
  r : Cents
  /-- s) ATP refrigerated vehicles -/
  s : Cents
  /-- t) studies, u) works supervision by an external entity, v) guarantee costs, together -/
  tuv : Cents

/-- Source: Portaria 424-B/2008 [anexo] art. 6 n.º 1 n) (vigor 2010-11-17). Guard housing is eligible only inside the
establishment area and if it exceeds neither 37 000 € in total nor 500 € per m² (condition, all-or-nothing). -/
def guardEligible (d : Despesas) : Cents :=
  if d.guardInside && decide (d.guardCost ≤ 3700000) && decide (d.guardCost ≤ 50000 * (d.guardArea : Int))
  then d.guardCost else 0

/-- Base of the caps: expenses a) to p) (n) included as eligible). -/
def baseAP (d : Despesas) : Cents := d.aToPOther + guardEligible d

/-- Source: Portaria 424-B/2008 [anexo] art. 6 n.º 2 (vigor 2010-11-17). s) may not exceed 20 % of a)–p). -/
def sCapped (d : Despesas) : Cents := min d.s (baseAP d * 20 / 100)

/-- Source: Portaria 424-B/2008 [anexo] art. 6 n.º 3 (vigor 2010-11-17). t)–v) together may not exceed 8 % of a)–p). -/
def tuvCapped (d : Despesas) : Cents := min d.tuv (baseAP d * 8 / 100)

/-- Source: Portaria 424-B/2008 [anexo] art. 6 n.º 1 (vigor 2010-11-17). Total eligible expense after the caps. -/
def eligibleTotal (d : Despesas) : Cents := baseAP d + d.q + d.r + sCapped d + tuvCapped d

theorem art6_capped_share (d : Despesas) :
    100 * (sCapped d + tuvCapped d) ≤ 28 * baseAP d := by
  unfold sCapped tuvCapped
  generalize baseAP d = b at *
  simp only [Cents] at *
  omega

theorem vigilante_cliff :
    guardEligible ⟨0, 3700000, 100, true, 0, 0, 0, 0⟩ = 3700000 ∧
    guardEligible ⟨0, 3700001, 100, true, 0, 0, 0, 0⟩ = 0 := by decide

/-! ## Art. 7 — ineligible expenses -/

inductive Kind
  | officeOrNonProductive
  | externalTransport (atpVehicle : Bool)
  | operatingCosts
  | livestock
  | financing
  | fishingVesselConversion
  | communityStandard (afterMandatory : Bool) (installOrExpand : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 424-B/2008 [anexo] art. 7 a) b) c) e) f) i) j) (vigor 2012-06-01). Kinds of expense that are not
supported: office/non-productive items, external transport except the ATP vehicles of art. 6 n.º 1 s), operating
costs, eggs/larvae/juveniles/broodstock, financing costs, conversion of fishing vessels, and compliance with community
standards already mandatory, except installation or expansion of establishments. -/
def excludedKind : Kind → Bool
  | .officeOrNonProductive => true
  | .externalTransport atp => !atp
  | .operatingCosts => true
  | .livestock => true
  | .financing => true
  | .fishingVesselConversion => true
  | .communityStandard after inst => after && !inst
  | .other => false

/-- Source: Portaria 424-B/2008 [anexo] art. 7 g) i) ii) (vigor 2012-06-01). Deadline for exercising and paying the
purchase option of a leasing / long-term rental: 2 years from receipt of the IFAP contract for operations of at most
24 months, 2015-06-30 for the others. -/
def leasingOptionDeadline (receipt : Date) (shortOp : Bool) : Date :=
  if shortOp then Law.Prazos.addMonths receipt 24 else ⟨2015, 6, 30⟩

/-- Source: Portaria 424-B/2008 [anexo] art. 7 g) h) (vigor 2012-06-01). Eligible part of a leased asset: zero unless the
purchase option is exercised and paid by the deadline; then the leasing costs only up to the acquisition cost. -/
def leasingEligible (receipt : Date) (shortOp : Bool) (optionPaid : Option Date)
    (leasingCosts acquisitionCost : Cents) : Cents :=
  match optionPaid with
  | some d => if d ≤ leasingOptionDeadline receipt shortOp then min leasingCosts acquisitionCost else 0
  | none => 0

theorem long_leasing_less_time :
    leasingOptionDeadline ⟨2014, 1, 1⟩ false < leasingOptionDeadline ⟨2014, 1, 1⟩ true := by decide

/-! ## Art. 8 — selection score -/

inductive Formula | full | atOnly | atAe
  deriving DecidableEq, Repr

/-- Source: Portaria 424-B/2008 [anexo] art. 8 n.os 1, 3, 4 (vigor 1900-01-01). Formula by eligible investment: PF = AT
below 25 000 € (n.º 3, prevailing over n.º 4), 0,5 AT + 0,5 AE below 100 000 €, 0,3 AT + 0,3 VE + 0,4 AE otherwise. -/
def formula (inv : Cents) : Formula :=
  if inv < 2500000 then .atOnly else if inv < 10000000 then .atAe else .full

/-- Source: Portaria 424-B/2008 [anexo] art. 8 n.os 1, 3, 4 (vigor 1900-01-01). Final score PF in tenths of a point. -/
def pf10 (inv : Cents) (tec ve ae : Nat) : Nat :=
  match formula inv with
  | .full => 3 * tec + 3 * ve + 4 * ae
  | .atOnly => 10 * tec
  | .atAe => 5 * tec + 5 * ae

def veRequired (inv : Cents) : Bool := formula inv == .full
def aeRequired (inv : Cents) : Bool := formula inv != .atOnly

/-- Source: Portaria 424-B/2008 [anexo] art. 8 n.º 5 (vigor 1900-01-01). Excluded below 50 points in any appraisal that
enters the applicable formula. -/
def excluded (inv : Cents) (tec ve ae : Nat) : Bool :=
  tec < 50 || (veRequired inv && ve < 50) || (aeRequired inv && ae < 50)

inductive Region | lisboa | norte | centro | alentejo | algarve
  deriving DecidableEq, Repr

inductive Group | lisboa | rest
  deriving DecidableEq, Repr

/-- Source: Portaria 424-B/2008 [anexo] art. 8 n.º 6 (vigor 1900-01-01). Selected applications are ranked in two groups:
Lisboa region and the other mainland regions. -/
def group : Region → Group
  | .lisboa => .lisboa
  | _ => .rest

/-- A selected application always has PF ≥ 50. -/
theorem pf_ge_50 (inv : Cents) (tec ve ae : Nat) (h : excluded inv tec ve ae = false) :
    500 ≤ pf10 inv tec ve ae := by
  unfold excluded veRequired aeRequired at h
  unfold pf10
  cases hf : formula inv <;> simp_all <;> omega

/-- PF stays within 0–100 when the appraisals do. -/
theorem pf_le_100 (inv : Cents) (tec ve ae : Nat) (h1 : tec ≤ 100) (h2 : ve ≤ 100) (h3 : ae ≤ 100) :
    pf10 inv tec ve ae ≤ 1000 := by
  unfold pf10; cases formula inv <;> simp <;> omega

/-- Below 25 000 € the literal n.º 4 formula differs from n.º 3 whenever AT ≠ AE. -/
theorem art8_overlap_readings (inv : Cents) (tec ae : Nat) (hi : inv < 2500000) (hne : tec ≠ ae) :
    pf10 inv tec 0 ae ≠ 5 * tec + 5 * ae := by
  simp [pf10, formula, hi]; omega

/-- Projects meeting the art. 4 c) floor can fall under art. 8 n.º 3. -/
theorem art8_atOnly_reachable :
    ∃ p : Projeto, art4Access p = true ∧ formula p.eligibleInvestment = .atOnly :=
  ⟨⟨.newEstablishment, true, false, false, false, true, 1000000⟩, by decide⟩

/-! ## Art. 9 — aid rates -/

structure Majoracoes where
  exportShare : Nat        -- planned exported production (any unit)
  newSpeciesShare : Nat    -- planned production of new species (same unit)
  totalProduction : Nat
  /-- n.º 4: the new species have national annual production below 500 t (statistics at application) -/
  newSpeciesNationalTonnes : Nat
  /-- n.º 4: good market prospects (judgment) -/
  goodProspects : Bool
  openSea : Bool
  preFattening : Bool
  shellfishEtc : Bool       -- installation/expansion for bivalves, gastropods, echinoderms, cephalopods, crustaceans
  innovativeTech : Bool
  hatchery : Bool           -- installation of reproduction establishments

/-- Source: Portaria 424-B/2008 [anexo] art. 9 n.º 4 (vigor 2012-06-01). New species: national annual production under
500 t and good market prospects. -/
def isNewSpecies (m : Majoracoes) : Bool := decide (m.newSpeciesNationalTonnes < 500) && m.goodProspects

def pts (b : Bool) (r : Rate) : Rate := if b then r else 0

/-- Source: Portaria 424-B/2008 [anexo] art. 9 n.º 2 a)–g) (vigor 2012-06-01). Sum of the majorações: 15 % export ≥ 1/3,
5 % new species ≥ 50 %, 5 % open sea, 5 % pre-fattening, 5 % shellfish etc., 5 % innovative technology, 15 % hatchery. -/
def majoracao (m : Majoracoes) : Rate :=
  pts (decide (m.totalProduction ≤ 3 * m.exportShare)) 15000 +
  pts (isNewSpecies m && decide (m.totalProduction ≤ 2 * m.newSpeciesShare)) 5000 +
  pts m.openSea 5000 + pts m.preFattening 5000 + pts m.shellfishEtc 5000 +
  pts m.innovativeTech 5000 + pts m.hatchery 15000

/-- Source: Portaria 424-B/2008 [anexo] art. 9 n.º 3 (vigor 2012-06-01). Caps: 40 % in Lisboa, 60 % elsewhere. -/
def cap : Region → Rate
  | .lisboa => 40000
  | _ => 60000

/-- Source: Portaria 424-B/2008 [anexo] art. 9 n.os 1, 2, 3 (vigor 2012-06-01). Aid rate: large firms (art. 2 n.º 1 b)) 20 %
in Lisboa, 30 % elsewhere; SMEs 35 % plus majorações, capped. -/
def aidRate (c : PromoterCategory) (r : Region) (m : Majoracoes) : Rate :=
  match c with
  | .large => if r = .lisboa then 20000 else 30000
  | .sme => min (35000 + majoracao m) (cap r)

theorem pts_cases (b : Bool) (r : Rate) : pts b r = r ∨ pts b r = 0 := by
  cases b <;> simp [pts]

theorem majoracao_bounds (m : Majoracoes) :
    0 ≤ majoracao m ∧ majoracao m ≤ 55000 ∧ majoracao m % 5000 = 0 := by
  unfold majoracao
  rcases pts_cases (decide (m.totalProduction ≤ 3 * m.exportShare)) 15000 with h1 | h1 <;>
  rcases pts_cases (isNewSpecies m && decide (m.totalProduction ≤ 2 * m.newSpeciesShare)) 5000
    with h2 | h2 <;>
  rcases pts_cases m.openSea 5000 with h3 | h3 <;>
  rcases pts_cases m.preFattening 5000 with h4 | h4 <;>
  rcases pts_cases m.shellfishEtc 5000 with h5 | h5 <;>
  rcases pts_cases m.innovativeTech 5000 with h6 | h6 <;>
  rcases pts_cases m.hatchery 15000 with h7 | h7 <;>
  simp only [h1, h2, h3, h4, h5, h6, h7] <;> decide

/-- The 55 % of majorações is attainable, so the uncapped SME rate reaches 90 %. -/
theorem majoracao_max_attained :
    majoracao ⟨1, 1, 2, 0, true, true, true, true, true, true⟩ = 55000 := by decide

theorem lisboa_sme_two_values (m : Majoracoes) :
    aidRate .sme .lisboa m = 35000 ∨ aidRate .sme .lisboa m = 40000 := by
  have ⟨h1, _, h3⟩ := majoracao_bounds m
  simp only [aidRate, cap]
  rw [Int.min_def]; split <;> (unfold Rate at *; omega)

theorem cap_binds_outside_lisboa :
    aidRate .sme .norte ⟨1, 0, 3, 1000, false, false, false, false, false, true⟩ = 60000 ∧
    35000 + majoracao ⟨1, 0, 3, 1000, false, false, false, false, false, true⟩ = 65000 := by decide

theorem sme_above_large (r : Region) (m : Majoracoes) : aidRate .large r m < aidRate .sme r m := by
  have := (majoracao_bounds m).1
  cases r <;> simp only [aidRate, cap, reduceCtorEq, if_true, if_false] <;> rw [Int.min_def] <;> split <;> (unfold Rate at *; omega)

/-! ## Art. 12 — applications -/

/-- Source: Portaria 424-B/2008 [anexo] art. 12 n.º 2 (vigor 2014-05-23). Reply period to a request for clarification:
10 days unless another is fixed. -/
def replyPeriod (fixed : Option Nat) : Nat := fixed.getD 10

/-- Source: Portaria 424-B/2008 [anexo] art. 12 n.º 2 (vigor 2014-05-23). The file is archived when no reply has arrived
by the end of the period (`replyDay`: counted days from the request; `elapsed`: counted days so far). -/
def archived (fixed : Option Nat) (replyDay : Option Nat) (elapsed : Nat) : Bool :=
  match replyDay with
  | some d => decide (replyPeriod fixed < d) && decide (replyPeriod fixed < elapsed)
  | none => decide (replyPeriod fixed < elapsed)

/-- Source: Portaria 424-B/2008 [anexo] art. 12 n.os 1, 3 (vigor 2014-05-23). Applications may be submitted at any time
until the closing date, 2013-12-31 unless the Gestor fixes another. -/
def applicationOpen (gestorDate : Option Date) (d : Date) : Bool :=
  decide (d ≤ gestorDate.getD ⟨2013, 12, 31⟩)

/-! ## Art. 13 — decision and contract -/

inductive Decider | gestor | minister
  deriving DecidableEq, Repr

/-- Source: Portaria 424-B/2008 [anexo] art. 13 n.º 1 (vigor 2012-06-01). Final decision: Gestor below 2 500 000 € of
eligible expense, member of Government for the fisheries otherwise. -/
def decider (eligible : Cents) : Decider := if eligible < 250000000 then .gestor else .minister

/-- Source: Portaria 424-B/2008 [anexo] art. 13 n.º 2 (vigor 2012-06-01). Decision within 50 days of entry, the period
being suspended while clarifications, information or documents are requested (counted days). -/
def decisionTimely (elapsed suspended : Nat) : Bool := elapsed - suspended ≤ 50

/-- Source: Portaria 424-B/2008 [anexo] art. 13 n.os 3, 4 (vigor 2012-06-01). IFAP notifies within 10 days of knowing the
decision and grants the signed contract within 10 days of receiving it from the promoter. -/
def ifapTimely (notifyDays grantDays : Nat) : Bool := notifyDays ≤ 10 && grantDays ≤ 10

/-- Without suspensions, administration time from entry to the granted contract (excluding the promoter's own time to
sign) is at most 70 days. -/
theorem admin_time_le_70 (e s n g : Nat) (h1 : decisionTimely e s = true) (h2 : ifapTimely n g = true) :
    (e - s) + n + g ≤ 70 := by
  simp [decisionTimely, ifapTimely] at h1 h2; omega

/-! ## Art. 14 — payment -/

/-- Source: Portaria 424-B/2008 [anexo] art. 14 n.º 2 (vigor 2013-10-22). The first instalment requires 5 % of the
eligible investment to be realised. -/
def firstInstalmentAllowed (realised eligible : Cents) : Bool := decide (5 * eligible ≤ 100 * realised)

/-- Source: Portaria 424-B/2008 [anexo] art. 14 n.º 3 (vigor 2013-10-22). Proportional ceiling of cumulative instalments. -/
def proportionalCeiling (aid realised eligible : Cents) : Cents := aid * realised / eligible

/-- Source: Portaria 424-B/2008 [anexo] art. 14 n.os 2, 3 and art. 15 n.º 7 (vigor 2013-10-22). A payment request of
`amount` is admissible: 5 % threshold for the first, cumulative instalments within the proportional ceiling, advance plus
instalments never above the aid, and the last instalment (the one completing the aid) at least 10 % of the aid. -/
def paymentAdmissible (aid eligible realised advance paidBefore amount : Cents) (first : Bool) : Bool :=
  (!first || firstInstalmentAllowed realised eligible) &&
  decide (paidBefore + amount ≤ proportionalCeiling aid realised eligible) &&
  decide (advance + paidBefore + amount ≤ aid) &&
  (decide (advance + paidBefore + amount < aid) || decide (aid ≤ 10 * amount))

/-! ## Art. 15 — advances -/

/-- Source: Portaria 424-B/2008 [anexo] art. 15 n.os 1, 5 (vigor 2013-10-22). An advance may be requested after receipt
of the IFAP contract, up to 50 % of the aid, against guarantees. -/
def advanceAdmissible (aid advance : Cents) (contractReceived guarantees : Bool) : Bool :=
  contractReceived && guarantees && decide (0 ≤ advance) && decide (2 * advance ≤ aid)

/-- Source: Portaria 424-B/2008 [anexo] art. 15 n.º 3 (vigor 2013-10-22). Six months from the advance to show 50 % of the
eligible investment realised. -/
def proofDeadline (granted : Date) : Date := Law.Prazos.addMonths granted 6

structure AdvanceStatus where
  penalty : Bool           -- n.º 4 a): late-payment interest at the legal rate on the advance
  refundDemandable : Bool  -- n.º 4 b): repayment of the advance plus interest may be demanded
  deriving DecidableEq, Repr

/-- Source: Portaria 424-B/2008 [anexo] art. 15 n.os 3, 4 (vigor 2013-10-22). Failure to show 50 % realised by the
six-month deadline triggers the penalty; 30 (calendar) days after the deadline, still in default, the refund may be
demanded. `shownOn`: date the 50 % realisation was shown, if any. Dates are compared as day numbers. -/
def advanceStatus (granted : Date) (shownOn : Option Date) (today : Date) : AdvanceStatus :=
  let dl := (proofDeadline granted).toDays
  let now := today.toDays
  let shownBy (t : Nat) : Bool := match shownOn with | some s => decide (s.toDays ≤ t) | none => false
  { penalty := decide (dl < now) && !shownBy dl,
    refundDemandable := decide (dl + 30 < now) && !shownBy now }

/-- Source: Portaria 424-B/2008 [anexo] art. 15 n.º 4 a) (vigor 2013-10-22). Penalty: interest at the legal annual rate
(parameter, milli-percent) on the advance over `days` of default, in units of 10⁻⁵ cent. -/
def penaltyInterest (advance : Cents) (legalRate : Rate) (days : Nat) : Int :=
  scaled advance legalRate * days / 365

theorem refund_implies_penalty (g t : Date) (s : Option Date)
    (h : (advanceStatus g s t).refundDemandable = true) : (advanceStatus g s t).penalty = true := by
  cases s <;> simp [advanceStatus] at h ⊢ <;> omega

/-! ## Art. 16 — obligations of the beneficiaries -/

/-- Source: Portaria 424-B/2008 [anexo] art. 16 n.º 1 b) (vigor 2012-06-01). Execution must start within 180 days of
receipt of the IFAP contract. -/
def startDeadline (receipt : Date) : Date := receipt.addDays 180

/-- Source: Portaria 424-B/2008 [anexo] art. 16 n.º 1 b) (vigor 2012-06-01). Conclusion: 2 years from receipt; for the
leasing operations of art. 7 g) ii), 2015-06-30, or the purchase-option date if earlier. -/
def conclusionDeadline (receipt : Date) (longLeasing : Bool) (optionDate : Option Date) : Date :=
  if longLeasing then
    match optionDate with
    | some d => if d < ⟨2015, 6, 30⟩ then d else ⟨2015, 6, 30⟩
    | none => ⟨2015, 6, 30⟩
  else Law.Prazos.addMonths receipt 24

/-- Source: Portaria 424-B/2008 [anexo] art. 16 n.º 3 (vigor 2012-06-01). The deadlines may be extended exceptionally
when the need is justified and due to reasons not attributable to the promoter. -/
def extensionAdmissible (justified notAttributable : Bool) : Bool := justified && notAttributable

/-- Source: Portaria 424-B/2008 [anexo] art. 16 n.º 1 f) (vigor 2012-06-01). Proof of a balanced financial situation by the
last payment request is required except where art. 8 waives the economic-financial appraisal. -/
def financialBalanceRequired (inv : Cents) : Bool := veRequired inv

/-- Source: Portaria 424-B/2008 [anexo] art. 16 n.os 1 e), 2 (vigor 2012-06-01). Relocation of the establishment does not
breach the duty to keep the project unchanged if the promoter holds the authorisations for the new site. -/
def relocationAllowed (authorisedNewSite : Bool) : Bool := authorisedNewSite

theorem art16f_waiver_iff_no_ve (inv : Cents) :
    financialBalanceRequired inv = false ↔ inv < 10000000 := by
  unfold financialBalanceRequired veRequired formula
  by_cases h1 : inv < 2500000 <;> by_cases h2 : inv < 10000000 <;> simp [h1, h2]
  all_goals (unfold Cents at *; omega)

theorem conclusion_long_le (r : Date) (o : Option Date) :
    conclusionDeadline r true o ≤ ⟨2015, 6, 30⟩ := by
  simp only [conclusionDeadline, if_true]
  cases o with
  | none => exact Nat.le_refl _
  | some d =>
    by_cases h : d < (⟨2015, 6, 30⟩ : Date)
    · simp only [h, if_true]; exact Nat.le_of_lt h
    · simp only [h, if_false]; exact Nat.le_refl _

end Law.Acts.Portaria_424_B_2008.P007
