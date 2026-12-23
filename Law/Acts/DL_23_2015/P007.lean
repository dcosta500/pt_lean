import Law.Common
import Law.Prazos.Counting

/-!
# DL 23/2015 (incentivos do Estado à comunicação social regional e local), batch 007

## Articles formalized
8 (radio operators: local generalist/informative service, two years of licence and uninterrupted emission; Internet
radio, two years of registration), 9 (excluded publications, advertising over 50 % of the edition space averaged over
12 months), 13 (majorações of 5 %, 5 %, 5 % and 10 % for CCDR incentives), 19 n.º 4 (IEFP traineeships for access to
journalism: 12 or 18 months, supervised by accredited journalists), 21 (modernização tecnológica: eligible projects,
only post-approval investment, three-year ban on disposal), 22 (50 % of the forecast costs, regulatory cap),
24 (digital development plan: subscription reduction of 50 % with a floor of half the print subscription; 60 % for
digital or converting outlets and for radio, two years), 26 (acessibilidade: 80 %, two consecutive years),
28 (parcerias: +10 % of the total project value, single contribution, preference for outlets with no support in the
two previous years), 30 (literacia: 50 %, school subscriptions of at least one school year), 32 (execution: changes
requested by 31 December of the award year, one extension of at most one third of the initial period),
35 (final report within 30 days, restitution), 38 (coimas 200-1 500 / 400-3 000 € and 1 500-3 000 / 3 000-30 000 €,
negligence halves, accessory sanction up to two years), 40 (60 % State, 40 % CCDR), 42 (200 000 € over three
consecutive financial years, majorações included).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Facts left to judgment (generalist/informative service,
  pornographic content, "imputável", "motivo") are `Bool` inputs.
* Durations "dois anos" counted on dates: completed when the application date is on or after the same calendar day
  two years later (`yearsCompleted`, via `Date.key`).
* General rule, art. 43: «Os prazos previstos no presente decreto-lei contam-se nos termos do Código
  do Procedimento Administrativo.» By DL 4/2015 [anexo] art. 87, the day of the event is not counted
  (b)), the period is suspended on Saturdays, Sundays and holidays (c)), and an end on a day on
  which the service is closed moves to the next working day (f)).
* It applies to the 30 days of 35 n.º 1 (`finalReportTimely`) and to the change request of 32 n.º 2:
  its end, 31 December, is a fixed date, so only the transfer acts on it (`changeRequestTimely`).
* The years of arts. 8, 21 n.º 4, 24, 26, 28 and 38 and the months of 19 n.º 4 are requirements of
  past activity or durations, not periods for an act before a service: no transfer, and the last day
  may be a Sunday or a holiday. 32 n.º 4 compares two lengths in days and computes no deadline.
* 13: "isolada ou cumulativamente". Two readings of "majoração de 5 %": percentage points added to the base rate
  (`rateWithMajPP`) or a relative increase of the base rate (`rateWithMajRel`). b) refers to "os postos de trabalho
  previstos na alínea anterior", so b) presupposes a); b) can never apply "isolada" (`maj_b_requires_a`, note only).
  The majorações apply only to CCDR incentives, i.e. art. 10 b)-f) (art. 11 n.º 1, read from the DB), which include
  the incentives of arts. 22, 24, 26, 28 and 30.
* 22, 24, 26, 30: the "limite máximo fixado no regulamento" is a parameter (`regCap`), not in the DB act.
* 24 n.º 1 b): the plan must offer a digital price of half the current digital price, but never below half the print
  price; when the digital price is below the print price the floor binds and the reduction is less than 50 %
  (`digital_floor_binds`). The "em qualquer caso" settles the priority, so this is a note, not a finding.
* 28 n.º 1: the majoração base is "o valor total do projeto aprovado", taken equal to the costs used for the base rate.
* 32 n.º 4: one extension (n.º 3) of at most one third of the initial period; days, exact (3 * ext ≤ initial).
* 38 n.º 1 a) punishes "inobservância" of art. 21 n.º 3, which is a scope rule (only post-approval investment), not a
  duty; read as claiming pre-approval investment under the incentive. Note only.
* 38 n.º 2: both limits halved (exact in cents, all limits are even).
* 42: the cap applies to every window of three consecutive financial years of the beneficiary (n.º 2); aid amounts by
  financial year are an input.

## Findings
* 13 + 26 (+ 28 n.º 1): depends on the reading. Art. 26 grants «80 % dos custos necessários à
  execução do projeto apresentado, com o limite máximo fixado no regulamento»; art. 13 adds 5 + 5 +
  5 + 10 %, «isolada ou cumulativamente», and art. 28 n.º 1 «10 % do valor total do projeto
  aprovado» for a partnership.
  - The majorações add to the 80 % with no other limit: the grant is 105 % of the costs in
    percentage points (`acess_pp_exceeds_costs`), exactly 100 % as a relative increase
    (`acess_rel_exactly_full`), and 110 % with the partnership
    (`acess_rel_with_partnership_exceeds`).
  - The grant is a share of the «custos necessários» and does not go above them, whatever the
    majorações, or the regulamento sets that limit. No defect. No theorem encodes this reading, and
    the regulamento was not read.
  Art. 42 only has an absolute limit, 200 000 € in three financial years.

## Left out
Art. 9 n.º 2 (ERC competence), art. 19 n.ºs 1-3 (the IEFP measures are not quantified), art. 21 n.ºs 1-2 and 24 n.º 1
a), c), d), n.º 4 are kept only as Boolean eligibility inputs or omitted (no decidable condition), art. 30 n.º 2
(reference to the mecenato regime of DL 215/89, not read), art. 35 n.º 2 (CCDR approval).
-/

namespace Law.Acts.DL_23_2015.P007

open Law
open Law.Prazos (Cal cpaEnd roll)

/-- 100 % in milli-percent. -/
def full : Rate := 100000

/-- Whether `n` whole years have elapsed from `start` to `at` (same calendar day `n` years later or after). -/
def yearsCompleted (start t : Date) (n : Nat) : Bool :=
  decide (start.key + n * 10000 ≤ t.key)

/-! ## Art. 8 — radio operators -/

/-- Facts about a radio operator applicant. -/
structure RadioApplicant where
  generalGeneralConditions : Bool   -- art. 6 conditions (input)
  generalistOrInformative : Bool    -- n.º 1 a)
  exclusivelyLocalCommunity : Bool  -- n.º 1 b)
  licensedSince : Date              -- n.º 1 c)
  uninterruptedEmission : Bool      -- n.º 1 c), since licensing
  internetOnlyLocal : Bool          -- n.º 2: local-content services broadcast exclusively over the Internet
  registeredSince : Date            -- n.º 3
  application : Date

/-- Source: DL 23/2015 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Broadcast radio: art. 6 plus a), b), c) cumulatively, two years of licence and uninterrupted emission at the application date. -/
def eligibleBroadcastRadio (r : RadioApplicant) : Bool :=
  r.generalGeneralConditions && r.generalistOrInformative && r.exclusivelyLocalCommunity &&
  yearsCompleted r.licensedSince r.application 2 && r.uninterruptedEmission

/-- Source: DL 23/2015 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Internet-only local radio, with the two-year registration of n.º 3. -/
def eligibleInternetRadio (r : RadioApplicant) : Bool :=
  r.internetOnlyLocal && yearsCompleted r.registeredSince r.application 2 && r.uninterruptedEmission

/-- Source: DL 23/2015 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Either route of art. 8. -/
def eligibleRadio (r : RadioApplicant) : Bool := eligibleBroadcastRadio r || eligibleInternetRadio r

/-- One day short of two years of licence fails n.º 1 c). -/
example : yearsCompleted ⟨2013, 3, 1⟩ ⟨2015, 2, 28⟩ 2 = false := by decide
example : yearsCompleted ⟨2013, 3, 1⟩ ⟨2015, 3, 1⟩ 2 = true := by decide

/-! ## Art. 9 — excluded publications -/

/-- Facts about a publication. Advertising share is the 12-month average, in milli-percent. -/
structure Publication where
  partyOwned : Bool             -- a)
  unionOrAssocOwned : Bool      -- b)
  publicAdminOwned : Bool       -- c)
  pornOrHate : Bool             -- d) (ERC's view, n.º 2)
  discriminatory : Bool         -- e)
  mainlyDistributedNational : Bool  -- f)
  forDiasporaOrCPLP : Bool      -- f) exception
  avgAdShare : Rate             -- g) average over the editions of the 12 months before the application
  isPress : Bool                -- h)
  freePeriodical : Bool         -- i)
  digitalOutletArt7n2 : Bool    -- i) "sem prejuízo do n.º 2 do artigo 7.º"

/-- Source: DL 23/2015 [corpo] art. 9 n.º 1 g) (vigor 1900-01-01). Advertising over 50 % of the available space (strictly). -/
def adExcess (p : Publication) : Bool := decide (p.avgAdShare > 50000)

/-- Source: DL 23/2015 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The publication is excluded from the incentives regime. -/
def excluded (p : Publication) : Bool :=
  p.partyOwned || p.unionOrAssocOwned || p.publicAdminOwned || p.pornOrHate || p.discriminatory ||
  (!p.mainlyDistributedNational && !p.forDiasporaOrCPLP) || adExcess p || !p.isPress ||
  (p.freePeriodical && !p.digitalOutletArt7n2)

/-- Exactly 50 % advertising is not an exclusion ground ("superior a 50 %"). -/
theorem ad_exactly_half_ok (p : Publication) (h : p.avgAdShare = 50000) : adExcess p = false := by
  simp [adExcess, h]

/-! ## Art. 13 — majorações -/

/-- Conditions of art. 13 a)-d). -/
structure MajFacts where
  netJournalistJobs : Bool     -- a) net creation of ≥1 journalist post for ≥ 2 years
  filledByVulnerable : Bool    -- b) those posts filled by long-term unemployed, RSI, disability ≥ 60 %
  digitalOnly : Bool           -- c)
  lowDensityOrPoorNuts : Bool  -- d) low density or NUTS III GDP per capita < 75 % of national
  ccdrIncentive : Bool         -- only CCDR incentives

/-- Source: DL 23/2015 [corpo] art. 13 (vigor 1900-01-01). Total majoração in milli-percent; b) only counts with a). -/
def majoracao (f : MajFacts) : Rate :=
  if f.ccdrIncentive then
    (if f.netJournalistJobs then 5000 else 0) +
    (if f.netJournalistJobs && f.filledByVulnerable then 5000 else 0) +
    (if f.digitalOnly then 5000 else 0) +
    (if f.lowDensityOrPoorNuts then 10000 else 0)
  else 0

/-- Source: DL 23/2015 [corpo] art. 13 (vigor 1900-01-01). Reading 1: majorações as percentage points on the base rate. -/
def rateWithMajPP (base : Rate) (f : MajFacts) : Rate := base + majoracao f

/-- Source: DL 23/2015 [corpo] art. 13 (vigor 1900-01-01). Reading 2: majorações as relative increase of the base rate (exact, ×10⁻⁵). -/
def rateWithMajRel (base : Rate) (f : MajFacts) : Int := base * (full + majoracao f)

theorem majoracao_le_25 (f : MajFacts) : majoracao f ≤ 25000 := by
  unfold majoracao; cases f.ccdrIncentive <;> cases f.netJournalistJobs <;> cases f.filledByVulnerable <;>
    cases f.digitalOnly <;> cases f.lowDensityOrPoorNuts <;> decide

/-- b) cannot apply "isolada": without a) the vulnerable-hire condition adds nothing. -/
theorem maj_b_requires_a (f : MajFacts) (h : f.netJournalistJobs = false) :
    majoracao f = majoracao { f with filledByVulnerable := false } := by
  simp [majoracao, h]

/-! ## Art. 19 n.º 4 — journalism traineeships -/

/-- Source: DL 23/2015 [corpo] art. 19 n.º 4 (vigor 2024-01-01). IEFP traineeship for access to journalism: 12 or 18 months; n.º 5: supervised by accredited journalists. -/
def traineeshipValid (months : Nat) (supervisedByAccredited : Bool) : Bool :=
  (months == 12 || months == 18) && supervisedByAccredited

/-! ## Arts. 21-22 — modernização tecnológica -/

/-- Source: DL 23/2015 [corpo] art. 21 n.º 3 (vigor 2024-01-01). Only investments made after the approval decision count. -/
def investmentEligible (approval investment : Date) : Bool := decide (approval < investment)

/-- Source: DL 23/2015 [corpo] art. 21 n.º 4 (vigor 2024-01-01). A disposal (sale, lease, charge) of a project asset is forbidden within three years of the award. -/
def disposalForbidden (award disposal : Date) : Bool := !yearsCompleted award disposal 3

/-- Source: DL 23/2015 [corpo] art. 22 (vigor 1900-01-01). Non-refundable grant of 50 % of forecast costs, up to the regulatory cap (exact, ×10⁻⁵ cent). -/
def modernizationGrant (costs regCap : Cents) : Int := min (costs * 50000) (regCap * full)

/-! ## Art. 24 — desenvolvimento digital -/

/-- Source: DL 23/2015 [corpo] art. 24 n.º 1 b) (vigor 1900-01-01). Required digital subscription price: half the current digital price, never below half the print price (×2 to stay exact). -/
def requiredDigitalPrice2 (digital print : Cents) : Int := max digital print

/-- When the digital price is below the print price, the floor binds: the price cannot be halved. -/
theorem digital_floor_binds (digital print : Cents) (h : digital < print) :
    requiredDigitalPrice2 digital print = print := by
  unfold requiredDigitalPrice2 Cents at *; rw [Int.max_def]; split <;> omega

/-- Source: DL 23/2015 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Digital outlets or regional/local outlets converting fully: 60 % of costs, cap, single grant over at most two consecutive years. -/
def digitalConversionGrant (costs regCap : Cents) (years : Nat) : Option Int :=
  if years ≤ 2 then some (min (costs * 60000) (regCap * full)) else none

/-- Source: DL 23/2015 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Radio operators converting contents to digital: 60 % of costs, cap. -/
def radioDigitalGrant (costs regCap : Cents) : Int := min (costs * 60000) (regCap * full)

/-! ## Art. 26 — acessibilidade -/

/-- Source: DL 23/2015 [corpo] art. 26 (vigor 1900-01-01). Base rate of the accessibility incentive: 80 %, single grant over at most two consecutive years. -/
def accessibilityRate : Rate := 80000

/-- Source: DL 23/2015 [corpo] art. 26 (vigor 1900-01-01). Accessibility grant with cap, period ≤ 2 years. -/
def accessibilityGrant (costs regCap : Cents) (years : Nat) : Option Int :=
  if years ≤ 2 then some (min (costs * accessibilityRate) (regCap * full)) else none

/-! ## Art. 28 — parcerias estratégicas -/

/-- Source: DL 23/2015 [corpo] art. 28 n.º 1 (vigor 1900-01-01). Partnership for a project under any incentive (art. 27 n.º 2 a)): +10 % of the total approved project value. -/
def partnershipBonusRate : Rate := 10000

/-- Source: DL 23/2015 [corpo] art. 28 n.º 3 (vigor 1900-01-01). Preferential partnership: involves an outlet that received no support in the two previous years. -/
def preferentialPartnership (involvesOutletWithoutRecentSupport : Bool) : Bool := involvesOutletWithoutRecentSupport

/-- Source: DL 23/2015 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Partnerships of art. 27 n.º 2 b), c): single non-refundable grant up to the regulatory cap. -/
def partnershipGrantOk (grant regCap : Cents) : Bool := decide (grant ≤ regCap)

/-! ## Rates above 100 % of costs (depends on the reading, see Findings) -/

/-- All four art. 13 conditions on a CCDR incentive. -/
def allMaj : MajFacts := ⟨true, true, true, true, true⟩

/-- Finding that depends on the reading: if nothing limits the grant to the costs, 80 % + 25
percentage points give 105 % of them. If it is a share of the «custos necessários», it does not go
above them. -/
theorem acess_pp_exceeds_costs : rateWithMajPP accessibilityRate allMaj = 105000 ∧
    rateWithMajPP accessibilityRate allMaj > full := by decide

/-- With the majorações as a relative increase: 80 % × 1.25 = exactly 100 % of the costs. -/
theorem acess_rel_exactly_full : rateWithMajRel accessibilityRate allMaj = full * full := by decide

/-- The same finding, under the same reading: the relative increase and the art. 28 n.º 1
partnership bonus give 110 % of the costs. -/
theorem acess_rel_with_partnership_exceeds :
    rateWithMajRel accessibilityRate allMaj + partnershipBonusRate * full = 110000 * full ∧
    rateWithMajRel accessibilityRate allMaj + partnershipBonusRate * full > full * full := by decide

/-- The 50 % and 60 % incentives stay at or below 100 % even with every majoração and the partnership bonus. -/
theorem other_rates_within_costs (f : MajFacts) :
    rateWithMajPP 60000 f + partnershipBonusRate ≤ full := by
  have h : (majoracao f : Int) ≤ 25000 := majoracao_le_25 f
  show (60000 : Int) + majoracao f + 10000 ≤ 100000
  unfold Rate at *; omega

/-! ## Art. 30 — literacia -/

/-- Source: DL 23/2015 [corpo] art. 30 n.º 1 a) (vigor 2024-01-01). Literacy grant: 50 % of costs, cap. -/
def literacyGrant (costs regCap : Cents) : Int := min (costs * 50000) (regCap * full)

/-- Source: DL 23/2015 [corpo] art. 30 n.º 1 b) (vigor 2024-01-01). Subscriptions to partner schools last at least one school year and while the project lasts. -/
def schoolSubscriptionOk (schoolYears : Nat) (projectRunning : Bool) : Bool := 1 ≤ schoolYears && projectRunning

/-! ## Art. 32 — execution -/

/-- Source: DL 23/2015 [corpo] art. 32 n.º 2 and art. 43 (vigor 1900-01-01). A change request is
timely if filed by 31 December of the award year, or on the next working day if the service is
closed then (DL 4/2015 [anexo] art. 87 f)). -/
def changeRequestTimely (C : Cal) (award request : Date) : Bool :=
  decide (request.toDays ≤ roll C.opn (Date.toDays ⟨award.y, 12, 31⟩))

/-- Source: DL 23/2015 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Extension: only once, on reasoned request, at most one third of the initial period (n.º 4). -/
def extensionAllowed (previousExtensions initialDays extDays : Nat) (reasoned : Bool) : Bool :=
  previousExtensions == 0 && reasoned && decide (3 * extDays ≤ initialDays)

/-- Total execution time never exceeds 4/3 of the initial period. -/
theorem extension_total_bound (p i e : Nat) (r : Bool) (h : extensionAllowed p i e r = true) :
    3 * (i + e) ≤ 4 * i := by
  simp only [extensionAllowed, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at h; omega

/-! ## Art. 35 — final report -/

/-- Source: DL 23/2015 [corpo] art. 35 n.º 1 and art. 43 (vigor 1900-01-01). Final report due within
30 days, counted by the CPA, of the end of execution (or of the execution deadline, if earlier); a
report sent before that is not the final one. -/
def finalReportTimely (C : Cal) (endExec deadline sent : Date) : Bool :=
  let trigger := if endExec ≤ deadline then endExec else deadline
  decide (trigger.toDays ≤ sent.toDays) &&
    decide (sent.toDays ≤ cpaEnd C false trigger.toDays 30)

/-- Source: DL 23/2015 [corpo] art. 35 n.º 3 (vigor 1900-01-01). Restitution: always if the non-approval is imputable to the beneficiary (n.º 4); otherwise at the CCDR's discretion (input). -/
def restitutionDue (reportApproved imputable ccdrDecides : Bool) : Bool :=
  !reportApproved && (imputable || ccdrDecides)

/-! ## Art. 38 — contraordenações -/

inductive Offence | art21 | execution  -- n.º 1 a) / n.º 1 b)
  deriving DecidableEq

/-- Source: DL 23/2015 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Coima frame (min, max) in cents; n.º 2 halves both limits for negligence. -/
def coimaFrame (o : Offence) (collective negligent : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match o, collective with
    | .art21, false => (20000, 150000)
    | .art21, true => (40000, 300000)
    | .execution, false => (150000, 300000)
    | .execution, true => (300000, 3000000)
  if negligent then (lo / 2, hi / 2) else (lo, hi)

/-- Every frame is non-empty, negligent ones included. -/
theorem coima_frames_ordered : ∀ o c n, (coimaFrame o c n).1 ≤ (coimaFrame o c n).2 := by
  intro o c n; cases o <;> cases c <;> cases n <;> decide

/-- Negligent execution offences by a collective person (1 500-15 000 €) overlap the intentional individual frame. -/
example : coimaFrame .execution true true = (150000, 1500000) := by decide

/-- Source: DL 23/2015 [corpo] art. 38 n.º 3 (vigor 1900-01-01). Accessory deprivation of the incentives regime: at most two years. -/
def accessorySanctionOk (months : Nat) : Bool := months ≤ 24

/-! ## Art. 40 — destination of coimas -/

/-- Source: DL 23/2015 [corpo] art. 40 (vigor 1900-01-01). Split of the coima proceeds (State, CCDR), exact in ×10⁻⁵ cent. -/
def coimaSplit (amount : Cents) : Int × Int := (amount * 60000, amount * 40000)

theorem coimaSplit_total (a : Cents) : (coimaSplit a).1 + (coimaSplit a).2 = a * full := by
  simp [coimaSplit, full]; omega

/-! ## Art. 42 — cumulation cap -/

/-- Source: DL 23/2015 [corpo] art. 42 n.º 1 (vigor 1900-01-01). Cap of 200 000 € of public incentives (majorações included) per three consecutive financial years. -/
def deMinimisCap : Cents := 20000000

/-- Source: DL 23/2015 [corpo] art. 42 n.º 2 (vigor 1900-01-01). The cap holds on the window of three financial years starting at `y` (years of the beneficiary). -/
def windowOk (aid : Nat → Cents) (y : Nat) : Bool := decide (aid y + aid (y + 1) + aid (y + 2) ≤ deMinimisCap)

/-- A grant `g` in year `y` respects art. 42 iff every three-year window containing `y` stays within the cap. -/
def grantAllowed (aid : Nat → Cents) (y : Nat) (g : Cents) : Bool :=
  let aid' := fun z => if z = y then aid z + g else aid z
  windowOk aid' y && windowOk aid' (y - 1) && windowOk aid' (y - 2)

/-- A single grant above 200 000 € is never allowed (with non-negative prior aid). -/
theorem grant_over_cap_refused (aid : Nat → Cents) (y : Nat) (g : Cents)
    (hnn : ∀ z, 0 ≤ aid z) (hg : g > deMinimisCap) : grantAllowed aid y g = false := by
  have h0 : (0 : Int) ≤ aid (y + 1) := hnn (y + 1)
  have h1 : (0 : Int) ≤ aid (y + 2) := hnn (y + 2)
  have hg' : (g : Int) > 20000000 := hg
  have hy0 : aid y ≥ (0 : Int) := hnn y
  have a1 : (y + 1 = y) = False := by simp
  have a2 : (y + 2 = y) = False := by simp
  simp only [grantAllowed, windowOk, deMinimisCap, a1, a2, if_true, if_false, Bool.and_eq_false_iff,
    decide_eq_false_iff_not]
  left; left
  unfold Cents at *; omega

end Law.Acts.DL_23_2015.P007
