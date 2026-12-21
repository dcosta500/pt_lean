import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 60-A/2015 (Regulamento de Normas Comuns do FSE): duration, CIF, eligibility period, cost ceilings,
# results penalty, transitional rule and suspended operations

## Articles formalized
* [decreto] 3: an application is annual or multiannual; multiannual at most 36 months, unless the specific
  regulation provides a longer one or it is part of an investment project financed by another FEEI.
* [decreto] 5: who may submit a CIF (n.º 1), single axis of one PO (n.º 2), bar on other applications in the same
  call (n.º 3), 10 % ceiling for the technical-support structures (n.º 5), exclusive liability of the coordinating
  social partner and recourse against the associate that caused the reposição (n.os 8-9).
* [decreto] 10: eligibility period from 60 working days before submission to 45 working days after conclusion
  (n.º 1); no initial limit for applications contracted with public bodies (n.º 2); Pacts / DLBC start at signature
  (n.º 4); aviso window of at most 120 working days before its opening (n.º 5); authorised extension of the balance
  deadline (n.º 6).
* [decreto] 13: trainee costs: a) 10 % IAS bolsa de profissionalização; c) bolsa de formação eligibility and its
  50 % / 65 % IAS ceilings; f) hourly remuneration formula; g) transport (15 % IAS); h)-i) meals; j) childcare
  (50 % IAS); k) insurance; l) accommodation (30 % IAS, 50 km); n.os 3-4 sector supports (70 % IAS, once per action);
  n.os 5-6 attendance and the 5 % justified-absence allowance; n.º 7 `Vbp` formula; n.os 8-9 payee;
  n.os 10-11 caps on the sums (75 % / 100 % IAS).
* [decreto] 14: internal trainers/consultants (formula, capped at the external values unless fixed by law/IRCT);
  external trainers 30 / 20 euros per hour by qualification level; consultants 30 euros per hour and 40 h/week;
  average `T1/T2` (n.º 4) and per-hour ceiling of +50 % (n.º 5).
* [decreto] 15: other non-teaching staff, capped at the hourly cost of the 1.º grau direção superior remuneration;
  accumulation (c)) and external staff (d)).
* [decreto] 16: C/H/F table, flexible management of the envelope (n.º 2), exclusion of employment supports (n.º 6).
* [decreto] 17: list of non-eligible expenses with their exceptions (n.º 1); 25-hour minimum for FMC and
  competitiveness training, unless the aviso sets a lower limit (n.os 2-3).
* [decreto] 18: 50 % employability minimum (n.º 1); 0,5 p.p. reduction per p.p. below the contracted level, at most
  5 % (n.º 3); no penalty at 80 % (70 % low density) of the contracted result (n.º 4).
* [decreto] 23: transitional start of eligibility (1 January 2014; IEJ 1 September 2013) for applications submitted
  by 30 June 2016 when the aviso provides it, free of the art. 10 n.º 1 initial period.
* [anexo] 4: supports kept during a suspension, not dependent on attendance; internal costs; financing modalities
  (flat rate at most 40 % of direct staff costs).

## Modelling choices and readings
* Money in integer cents, rates in milli-percent, IAS a parameter; `pctOf` floors (no rounding rule in the text).
* Days are day numbers. "Dias úteis" forward use `Law.Prazos.addC`; backward ones use a local `subC` (k-th counted day
  before a day). The working-day predicate is a parameter.
* Art. 3: "anual" is read as at most 12 months (the text gives no figure for it).
* Art. 5 n.º 5: "valor aprovado ... ajustado à execução verificada no saldo final" is read as `min(approved,
  executed)` at the final balance.
* Art. 10 n.º 1 "sem prejuízo" of DL 159/2014 art. 15 n.os 4-8 is not modelled (other act). n.º 5 "sua abertura" is
  read as the opening of the aviso; the aviso window replaces the n.º 1 start (`n5_max_window_extends` shows that
  the 120-day maximum never starts later than n.º 1, for any working-day calendar).
* Art. 23 overrides the art. 10 n.º 1 start only for regular operations (n.º 3 refers to that period only).
* Art. 13 c): the age limit (23) is waived for NEET youth not receiving a), for persons at risk of social exclusion
  and for persons with disabilities; the unemployed-or-at-risk condition is kept for all. "Em regra" exceptions are
  not specified, so the 50 % / 65 % ceilings are applied as stated. g): the "não aufira subsídio de alojamento"
  condition is read as applying to the whole of g), and the 15 % ceiling to the subsidy (collective-transport cost is
  reimbursed as incurred).
* Art. 13 n.º 7: the formula is computed as a share of the IAS (`vbpRate`, milli-percent), then capped by c).
  Since 52 × 30 = 12 × 130, the formula gives exactly `Vb` at 130 hours a month (`vbp_at_130`).
* Art. 14 n.os 2/3 a): the hourly values exclude VAT (added when due and non-deductible). n.º 4 is checked without
  division as `T1 ≤ std × T2`.
* Art. 15 a): the cap is the hourly cost obtained with the same formula from the 1.º grau base remuneration.
* Art. 17 n.º 1 e): both exceptions ("exigidas pela legislação nacional" and "instrumentos financeiros") are read as
  applying to guarantees only ("neste último caso").
* Art. 18 n.º 3: "por cada p.p." is read on whole p.p. (floor); for a contracted level of at least
  50 % the proportional reading gives the same result in every case the penalty can apply (see
  finding).

## Findings
* `penalty_zero_or_max`, `penalty_cliff`: depends on the reading. By art. 18 n.º 1, of the courses
  it lists, «só são financiadas operações que se proponham atingir no mínimo 50 % de
  empregabilidade». Below the contracted level n.º 3 orders «uma redução de meio p.p. sobre a
  despesa total elegível a pagar no saldo final, num máximo de 5 %», for each p.p., and n.º 4
  excludes it when the results «atinjam 80 % dos resultados contratualizados, ou 70 %» in
  low-density territories.
  - If n.º 3 holds only for the courses of n.º 1, failing the threshold of n.º 4 means a shortfall
    above 10 (or 15) p.p., which already gives the maximum: the reduction is always 0 or 5 %, never
    an intermediate value.
  - If n.º 3 also holds for operations with a contracted level below 50 %, there are intermediate
    values: contracted 20 % and achieved 15 % gives 2,5 %. No defect. No theorem encodes this
    reading.
* Art. 13 n.º 1 c) vs n.º 7: depends on the reading. By c) the maximum «pode ascender a 65 % do IAS»
  for persons with disabilities; n.º 7 defines «Vb = valor da bolsa (35 % ou 50 % do IAS,
  consoante a situação do formando)».
  - If the 35 % / 50 % list is closed for them too, the formula reaches the 65 % ceiling only from
    169 (`Vb` = 50 %) or 242 (`Vb` = 35 %) hours a month, against the 130 hours at which it pays
    `Vb` (`disabled_ceiling_needs_169h`, `disabled_ceiling_needs_242h`).
  - If the list only describes the general cases, and `Vb` may itself go up to 65 % for these
    trainees, the formula pays the 65 % at 130 hours (`vbp_at_130` holds for any `Vb`). No defect.
  No paragraph of art. 13 chooses.

## Notes (not findings)
* Art. 13 n.º 7 with `Vb` = 50 % exceeds the general 50 % ceiling of c) above 130 hours; c) caps it.
* Art. 14 n.º 4 (average) and n.º 5 (per hour) are independent tests (`avg_not_imply_perHour`,
  `perHour_not_imply_avg`).
* Art. 14 n.º 3 c) and n.º 6, art. 18 n.os 5 and 7-10 are revoked in the DB text.
* Art. 23 is spent for new applications (deadline 30 June 2016) but still governs the applications it covered.

## Left out
* Art. 5 n.os 4, 6, 7 (duties of the coordinator, disaggregated information, beneficiaries under DL 159/2014),
  art. 10 n.º 3, art. 13 b), d), e) (amounts set by other regimes), art. 14 c) and 15 e) (public-servant travel
  rules), art. 16 n.os 3-5 (CIC deliberation, specific regulation), art. 18 n.os 2 and 6, art. 23 n.º 4 (choice of
  the 2007-2013 regime, kept as a `Bool`), anexo art. 4 n.º 7 (procedural dispensation).
-/

namespace Law.Acts.Portaria_60_A_2015.P007
open Law

/-- `r` milli-percent of `x` cents, floored to cents. -/
def pctOf (x : Cents) (r : Rate) : Cents := x * r / 100000

/-! ## Art. 3 — duration -/

inductive AppKind | annual | multiannual
  deriving DecidableEq, Repr

/-- Source: Portaria 60-A/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Maximum duration of a multiannual application (months). -/
def maxMultiannualMonths : Nat := 36

/-- Source: Portaria 60-A/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Whether a duration is allowed: 36 months unless the specific regulation allows more or the application belongs to a project financed by another FEEI. -/
def durationAllowed (k : AppKind) (months : Nat) (specificRegAllows partOfOtherFEEI : Bool) : Bool :=
  match k with
  | .annual => months ≤ 12
  | .multiannual => months ≤ maxMultiannualMonths || specificRegAllows || partOfOtherFEEI

/-! ## Art. 5 — candidaturas integradas de formação (CIF) -/

structure CIFProponent where
  inCPCS : Bool                -- parceiro social com assento na CPCS
  inCES : Bool                 -- outra entidade com assento no CES
  despachoFundamentado : Bool  -- despacho of the three Government members (CES case)
  deriving Repr

/-- Source: Portaria 60-A/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Who may submit a CIF, and the conditions on execution (by them or associates, certified structures). -/
def cifAdmissible (p : CIFProponent) (executedByThemOrAssociates certifiedStructures : Bool) : Bool :=
  (p.inCPCS || (p.inCES && p.despachoFundamentado)) && executedByThemOrAssociates && certifiedStructures

/-- Source: Portaria 60-A/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). All typologies of a CIF (as (programa, eixo) pairs) lie in one axis of one PO. -/
def cifSingleAxis : List (Nat × Nat) → Bool
  | [] => false
  | x :: xs => xs.all (· == x)

/-- Source: Portaria 60-A/2015 [decreto] art. 5 n.º 3 (vigor 1900-01-01). A CIF member may not submit another application (even individually) in the same call to a covered typology. -/
def otherApplicationBarred (memberOfCIF sameCall typologyCovered : Bool) : Bool :=
  memberOfCIF && sameCall && typologyCovered

/-- Source: Portaria 60-A/2015 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Ceiling for the technical-support structures: 10 % of the approved real-cost value, adjusted to execution at the final balance. -/
def techSupportCap (approved executed : Cents) (atFinalBalance : Bool) : Cents :=
  pctOf (if atFinalBalance then min approved executed else approved) 10000

theorem techSupportCap_saldo_le (a e : Cents) :
    techSupportCap a e true ≤ techSupportCap a e false := by
  unfold techSupportCap pctOf; simp only [ite_true]; unfold Cents Rate at *; omega

inductive Party | coordinator | associate (i : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 60-A/2015 [decreto] art. 5 n.º 8 (vigor 1900-01-01). Responsibility before the managing authorities (and full reposição) lies exclusively with the coordinating social partner, whoever caused it. -/
def liableToAuthority (_cause : Party) : Party := .coordinator

/-- Source: Portaria 60-A/2015 [decreto] art. 5 n.º 9 (vigor 1900-01-01). The coordinator keeps recourse against the associate that caused the reposição. -/
def recourseAgainst : Party → Option Party
  | .associate i => some (.associate i)
  | .coordinator => none

/-! ## Art. 10 — eligibility period -/

/-- Last counted day strictly before `d` (0 if none). -/
def prevC (c : Nat → Bool) : Nat → Nat
  | 0 => 0
  | d + 1 => if c d then d else prevC c d

theorem prevC_le (c : Nat → Bool) : ∀ d, prevC c d ≤ d
  | 0 => Nat.le_refl 0
  | d + 1 => by
      unfold prevC
      split
      · omega
      · have := prevC_le c d; omega

theorem prevC_step (c : Nat → Bool) (d : Nat) : prevC c d ≤ prevC c (d + 1) := by
  show prevC c d ≤ (if c d = true then d else prevC c d)
  split
  · exact prevC_le c d
  · exact Nat.le_refl _

theorem prevC_mono (c : Nat → Bool) {d e : Nat} (h : d ≤ e) : prevC c d ≤ prevC c e := by
  induction h with
  | refl => exact Nat.le_refl _
  | step _ ih => exact Nat.le_trans ih (prevC_step c _)

/-- The `k`-th counted day before `s`. -/
def subC (c : Nat → Bool) (s : Nat) : Nat → Nat
  | 0 => s
  | k + 1 => prevC c (subC c s k)

theorem subC_mono_s (c : Nat → Bool) {s s' : Nat} (h : s ≤ s') : ∀ k, subC c s k ≤ subC c s' k
  | 0 => h
  | k + 1 => prevC_mono c (subC_mono_s c h k)

theorem subC_anti_k (c : Nat → Bool) (s : Nat) {j k : Nat} (h : j ≤ k) : subC c s k ≤ subC c s j := by
  induction h with
  | refl => exact Nat.le_refl _
  | step _ ih => exact Nat.le_trans (prevC_le c _) ih

inductive OpKind
  | regular
  | publicContracted            -- n.º 2 (DL 137/2014 art. 39 bodies)
  | pactOrDLBC (signDay : Nat)  -- n.º 4
  deriving DecidableEq, Repr

structure Art10In where
  wd : Nat → Bool                     -- working days
  submission : Nat
  avisoOpening : Nat
  avisoWindow : Option Nat            -- n.º 5: working days before the aviso opening, when the aviso sets them
  conclusion : Nat
  extendedBalanceDate : Option Nat    -- n.º 6: new date authorised by the managing authority

/-- Source: Portaria 60-A/2015 [decreto] art. 10 n.º 1 (vigor 2018-01-18). Initial eligibility day: 60 working days before submission. -/
def startN1 (i : Art10In) : Nat := subC i.wd i.submission 60

/-- Source: Portaria 60-A/2015 [decreto] art. 10 n.º 5 (vigor 2018-01-18). Aviso window: at most 120 working days before the opening of the aviso. -/
def startN5 (i : Art10In) (w : Nat) : Nat := subC i.wd i.avisoOpening (min w 120)

/-- Source: Portaria 60-A/2015 [decreto] art. 10 n.º 2 (vigor 2018-01-18). Start of eligibility by kind of operation (n.º 2: no initial limit; n.º 4: signature of the Pact / DLBC contract; else n.os 1 and 5). -/
def eligStart (i : Art10In) : OpKind → Option Nat
  | .publicContracted => none
  | .pactOrDLBC s => some s
  | .regular =>
      match i.avisoWindow with
      | none => some (startN1 i)
      | some w => some (startN5 i w)

/-- Source: Portaria 60-A/2015 [decreto] art. 10 n.º 6 (vigor 2018-01-18). End of eligibility: 45 working days after conclusion (n.º 1), or the extended balance date when authorised. -/
def eligEnd (i : Art10In) : Nat :=
  match i.extendedBalanceDate with
  | none => Law.Prazos.addC i.wd i.conclusion 45
  | some d => d

/-- Source: Portaria 60-A/2015 [decreto] art. 10 n.º 4 (vigor 2018-01-18). An expense made on day `day` is within the eligibility period. -/
def expenseInPeriod (i : Art10In) (k : OpKind) (day : Nat) : Bool :=
  (match eligStart i k with
   | none => true
   | some s => decide (s ≤ day)) && decide (day ≤ eligEnd i)

/-- The 120-working-day maximum of n.º 5 never starts later than n.º 1 (aviso opens before submission). -/
theorem n5_max_window_extends (i : Art10In) (h : i.avisoOpening ≤ i.submission) :
    startN5 i 120 ≤ startN1 i := by
  unfold startN5 startN1
  exact Nat.le_trans (subC_anti_k i.wd _ (by decide : 60 ≤ min 120 120)) (subC_mono_s i.wd h 60)

/-! ## Art. 23 — transitional rule -/

/-- Source: Portaria 60-A/2015 [decreto] art. 23 n.º 2 (vigor 1900-01-01). The transitional rule covers applications submitted by 30 June 2016 when the aviso so defines. -/
def transitionalApplies (submitted : Date) (avisoDefines : Bool) : Bool :=
  decide (submitted ≤ ⟨2016, 6, 30⟩) && avisoDefines

/-- Source: Portaria 60-A/2015 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Start of eligibility under the transitional rule: 1 January 2014, or 1 September 2013 for the IEJ (axis 2 of the PO ISE). -/
def transitionalStart (iej : Bool) : Date := if iej then ⟨2013, 9, 1⟩ else ⟨2014, 1, 1⟩

/-- Source: Portaria 60-A/2015 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Covered applications are not subject to the art. 10 n.º 1 initial period. -/
def eligStartWithTransitional (i : Art10In) (k : OpKind) (submitted : Date) (avisoDefines iej : Bool) :
    Option Nat :=
  if k = .regular && transitionalApplies submitted avisoDefines then some (transitionalStart iej).toDays
  else eligStart i k

/-- Source: Portaria 60-A/2015 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Projects started before entry into force may keep the 2007-2013 regime until conclusion, if submitted under n.º 2 and not contrary to EU rules / PO decision. -/
def may2007Regime (startedBefore submitted : Date) (entryIntoForce : Date) (avisoDefines notContraryEU : Bool) : Bool :=
  decide (startedBefore < entryIntoForce) && transitionalApplies submitted avisoDefines && notContraryEU

/-! ## Art. 13 — trainee costs -/

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 a) (vigor 2018-06-20). Bolsa de profissionalização: 10 % of the IAS a month, in alternância or during workplace training / curricular internship. -/
def bolsaProfissionalizacao (ias : Cents) (alternancia inWorkplaceTraining : Bool) : Cents :=
  if alternancia || inWorkplaceTraining then pctOf ias 10000 else 0

structure Trainee where
  age : Nat
  unemployedOrAtRisk : Bool
  neet : Bool
  receivesProfBolsa : Bool
  atRiskExclusion : Bool
  disabled : Bool
  deriving Repr

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 c) (vigor 2018-06-20). Eligibility for the bolsa de formação: unemployed or at risk, aged 23+, age limit waived for NEET not receiving a), at risk of exclusion, or disabled. -/
def bolsaFormacaoEligible (t : Trainee) : Bool :=
  t.unemployedOrAtRisk &&
    (decide (23 ≤ t.age) || (t.neet && !t.receivesProfBolsa) || t.atRiskExclusion || t.disabled)

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 c) (vigor 2018-06-20). Monthly ceiling of the bolsa de formação, as share of the IAS: 50 %, or 65 % for persons with disabilities. -/
def bolsaFormacaoCapRate (disabled : Bool) : Rate := if disabled then 65000 else 50000

inductive VbLevel | p35 | p50
  deriving DecidableEq, Repr

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 7 (vigor 2018-06-20). `Vb`: 35 % or 50 % of the IAS, according to the trainee's situation. -/
def vbRate : VbLevel → Rate
  | .p35 => 35000
  | .p50 => 50000

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 7 (vigor 2018-06-20). `Vbp = Nhf × Vb × 12 / (52 × 30)`, as a share of the IAS. -/
def vbpRate (nhf : Nat) (vb : Rate) : Rate := (nhf : Int) * vb * 12 / (52 * 30)

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 c) (vigor 2018-06-20). Monthly bolsa de formação paid: n.º 7 formula on credited hours, capped by c). -/
def bolsaFormacao (ias : Cents) (t : Trainee) (l : VbLevel) (nhf : Nat) : Cents :=
  if bolsaFormacaoEligible t then pctOf ias (min (vbpRate nhf (vbRate l)) (bolsaFormacaoCapRate t.disabled))
  else 0

theorem vbp_at_130 (vb : Rate) : vbpRate 130 vb = vb := by
  unfold vbpRate; unfold Rate at *; omega

/-- Finding that depends on the reading: with `Vb` = 50 % the 65 % ceiling is reached only from 169
hours a month. If `Vb` may itself be 65 % for persons with disabilities, 130 hours are enough. -/
theorem disabled_ceiling_needs_169h (nhf : Nat) :
    65000 ≤ vbpRate nhf (vbRate .p50) ↔ 169 ≤ nhf := by
  simp only [vbpRate, vbRate]; unfold Rate at *; omega

/-- Finding that depends on the reading, as `disabled_ceiling_needs_169h`: with `Vb` = 35 % the 65 %
ceiling is reached only from 242 hours a month. -/
theorem disabled_ceiling_needs_242h (nhf : Nat) :
    65000 ≤ vbpRate nhf (vbRate .p35) ↔ 242 ≤ nhf := by
  simp only [vbpRate, vbRate]; unfold Rate at *; omega

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 f) (vigor 2018-06-20). Hourly remuneration cost `(Rbm × m) / (48 × n)`. -/
def hourlyCost (rbm : Cents) (m n : Nat) : Cents :=
  if n = 0 then 0 else rbm * (m : Int) / (48 * (n : Int))

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 g) (vigor 2018-06-20). Transport: collective-transport cost, or a subsidy up to 15 % of the IAS a month; none if the trainee receives accommodation subsidy. -/
def transport (ias collectiveCost subsidy : Cents) (collectiveUsable receivesAccommodation : Bool) : Cents :=
  if receivesAccommodation then 0
  else if collectiveUsable then collectiveCost
  else min subsidy (pctOf ias 15000)

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 i) (vigor 2018-06-20). Daily meal allowance (public-servant amount) on days with 3+ hours of training; for employed trainees only outside working time. -/
def mealAllowance (publicAmount : Cents) (trainingMinutes : Nat) (employed duringWorkingTime : Bool) : Cents :=
  if 180 ≤ trainingMinutes && (!employed || !duringWorkingTime) then publicAmount else 0

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 h) (vigor 2018-06-20). Cash meal payment where the entity has no canteen: at most the i) amount, doubled under the l) conditions. -/
def mealCashCap (iAmount : Cents) (lConditions : Bool) : Cents :=
  if lConditions then 2 * iAmount else iAmount

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 j) (vigor 2018-06-20). Care of dependants: up to 50 % of the IAS a month, when the need is proven. -/
def childcare (ias cost : Cents) (provenNeed : Bool) : Cents :=
  if provenNeed then min cost (pctOf ias 50000) else 0

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 k) (vigor 2018-06-20). Personal-accident insurance: inactive, unemployed, or employed trainees attending on own initiative. -/
def insuranceEligible (inactive unemployed employedOwnInitiative : Bool) : Bool :=
  inactive || unemployed || employedOwnInitiative

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 1 l) (vigor 2018-06-20). Accommodation: up to 30 % of the IAS a month, if 50 km or more from residence or no compatible collective transport. -/
def accommodation (ias cost : Cents) (distanceKm : Nat) (noCompatibleTransport : Bool) : Cents :=
  if 50 ≤ distanceKm || noCompatibleTransport then min cost (pctOf ias 30000) else 0

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 3 (vigor 2018-06-20). Fisheries / aquaculture professionals (n.º 3) and, per n.º 4, farmers: up to 70 % of the IAS a month, in actions addressed to them, once per action. -/
def sectorSupport (ias requested : Cents) (eligibleGroup actionAddressedToThem : Bool) (priorAttendances : Nat) : Cents :=
  if eligibleGroup && actionAddressedToThem && priorAttendances == 0 then min requested (pctOf ias 70000) else 0

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 4 (vigor 2018-06-20). Agriculture: non-business farmers, family farm labour and casual agricultural workers form the eligible group of the 70 % support. -/
def agriGroup (nonBusinessFarmer familyLabour casualWorker : Bool) : Bool :=
  nonBusinessFarmer || familyLabour || casualWorker

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 6 (vigor 2018-06-20). Hours credited for attendance (n.º 5): attended plus justified absences up to 5 % of the total hours, or a higher authorised limit. -/
def creditedHours (attended justified totalHours : Nat) (authorisedLimit : Option Nat) : Nat :=
  let lim := match authorisedLimit with
    | none => totalHours * 5 / 100
    | some l => max l (totalHours * 5 / 100)
  attended + min justified lim

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 5 (vigor 2018-06-20). Payments of a), c), transport and meals depend on attendance. -/
def attendanceDependent (s : Char) : Bool := s == 'a' || s == 'c' || s == 'g' || s == 'h' || s == 'i'

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 9 (vigor 2018-06-20). Payment by monthly transfer to an account held by the trainee (n.º 8); for minors, the guardian's account; other forms only if authorised. -/
def payeeOk (accountOfTrainee accountOfGuardian minor otherAuthorised : Bool) : Bool :=
  accountOfTrainee || (minor && accountOfGuardian) || otherAuthorised

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 10 (vigor 2018-06-20). Transport g) plus meals i) at most 75 % of the IAS. -/
def capN10 (ias g i : Cents) : Bool := decide (g + i ≤ pctOf ias 75000)

/-- Source: Portaria 60-A/2015 [decreto] art. 13 n.º 11 (vigor 2018-06-20). g) plus i) plus the n.os 3/4 supports at most 100 % of the IAS. -/
def capN11 (ias g i s34 : Cents) : Bool := decide (g + i + s34 ≤ pctOf ias 100000)

/-! ## Art. 14 — trainers and consultants -/

/-- Source: Portaria 60-A/2015 [decreto] art. 14 n.º 2 (vigor 2018-01-18). External-trainer standard value (cents per hour, excluding VAT): 30 euros for levels 5-6, 20 euros for levels 1-4. -/
def trainerStd (level : Nat) : Option Cents :=
  if 5 ≤ level ∧ level ≤ 6 then some 3000
  else if 1 ≤ level ∧ level ≤ 4 then some 2000
  else none

/-- Source: Portaria 60-A/2015 [decreto] art. 14 n.º 3 (vigor 2018-01-18). External-consultant standard value: 30 euros per hour (excluding VAT). -/
def consultantStd : Cents := 3000

/-- Source: Portaria 60-A/2015 [decreto] art. 14 n.º 3 (vigor 2018-01-18). At most 40 consulting hours a week per consultant. -/
def consultantHoursOk (hoursThisWeek : Nat) : Bool := hoursThisWeek ≤ 40

/-- Source: Portaria 60-A/2015 [decreto] art. 14 n.º 1 a) (vigor 2018-01-18). Internal trainer / consultant hourly cost: formula, capped at the external limit unless fixed by law or IRCT. -/
def internalHourly (rbm : Cents) (m n : Nat) (externalLimit : Cents) (fixedByLawOrIRCT : Bool) : Cents :=
  if fixedByLawOrIRCT then hourlyCost rbm m n else min (hourlyCost rbm m n) externalLimit

/-- Source: Portaria 60-A/2015 [decreto] art. 14 n.º 4 (vigor 2018-01-18). Average `T1/T2` (paid amounts over hours of external trainers/consultants) within the standard value; entries are (amount, hours). -/
def avgOk (std : Cents) (l : List (Cents × Nat)) : Bool :=
  decide ((l.map Prod.fst).foldl (· + ·) 0 ≤ std * ((l.map Prod.snd).foldl (· + ·) 0 : Nat))

/-- Source: Portaria 60-A/2015 [decreto] art. 14 n.º 5 (vigor 2018-01-18). Each hour at most 50 % above the standard value. -/
def perHourOk (std : Cents) (l : List (Cents × Nat)) : Bool :=
  l.all fun (amt, h) => decide (2 * amt ≤ 3 * std * (h : Int))

theorem avg_not_imply_perHour : avgOk 3000 [(5000, 1), (1000, 1)] = true ∧
    perHourOk 3000 [(5000, 1), (1000, 1)] = false := by decide

theorem perHour_not_imply_avg : perHourOk 3000 [(4500, 1)] = true ∧ avgOk 3000 [(4500, 1)] = false := by
  decide

/-! ## Art. 15 — other non-teaching staff -/

/-- Source: Portaria 60-A/2015 [decreto] art. 15 a) (vigor 1900-01-01). Hourly cost of non-teaching staff: art. 14 n.º 1 a) formula, capped at that of the 1.º grau direção superior base remuneration (without representation expenses). -/
def nonTeachingHourly (rbm : Cents) (m n : Nat) (topBaseRemuneration : Cents) : Cents :=
  min (hourlyCost rbm m n) (hourlyCost topBaseRemuneration m n)

/-- Source: Portaria 60-A/2015 [decreto] art. 15 c) (vigor 1900-01-01). Accumulated imputations (b) overtime, d) external staff included) never above the a) limit. -/
def accumulationOk (imputedHourly : List Cents) (limitA : Cents) : Bool :=
  decide (imputedHourly.foldl (· + ·) 0 ≤ limitA)

/-! ## Art. 16 — maximum eligible costs -/

inductive Modality
  | aprendizagem | profissionais | cet | ctesp | efJovens | artistico | fmc | efa
  | competitividade | formacaoAcao | qualifAP | vocacionais | capacitacaoInclusao | ensinoRecorrente
  deriving DecidableEq, Repr

/-- Source: Portaria 60-A/2015 [decreto] art. 16 n.º 1 (vigor 2018-01-18). C/H/F indicator in cents per hour and trainee. -/
def chf : Modality → Cents
  | .fmc => 300
  | .capacitacaoInclusao => 350
  | _ => 250

/-- Source: Portaria 60-A/2015 [decreto] art. 16 n.º 6 (vigor 2018-01-18). Ceiling of the C/H/F-covered costs (other staff, rents, direct and general costs) for a volume of hours × trainees; not applicable to employment supports. -/
def chfCeiling (m : Modality) (hourTrainees : Nat) (employmentSupport : Bool) : Option Cents :=
  if employmentSupport then none else some (chf m * (hourTrainees : Int))

/-- Source: Portaria 60-A/2015 [decreto] art. 16 n.º 2 (vigor 2018-01-18). Flexible management: the C/H/F items may be redistributed provided the approved total cost is respected. -/
def flexOk (items : List Cents) (approvedTotal : Cents) : Bool :=
  decide (items.foldl (· + ·) 0 ≤ approvedTotal)

theorem chf_range (m : Modality) : 250 ≤ chf m ∧ chf m ≤ 350 := by cases m <;> decide

/-! ## Art. 17 — non-eligible expenses -/

inductive ExpenseCat
  | disproportionateContract | conditionalOnApproval | penaltiesInterestFx
  | judicial (fseCreditRecovery : Bool)
  | bankCharges (isGuarantee requiredByNationalLaw financialInstrument : Bool)
  | severanceOrFCT | nonMandatoryStaffCharges
  | dealWithOfficer (priorEmploymentContract : Bool)
  | traineePenaltyClause | realEstate
  | depreciableMovable (art16n4 : Bool)
  | noWageArrearsDeclaration
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 60-A/2015 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Expense categories not supported by the FSE, with their exceptions. -/
def notEligible : ExpenseCat → Bool
  | .judicial r => !r
  | .bankCharges g law fi => !(g && (law || fi))
  | .dealWithOfficer prior => !prior
  | .depreciableMovable n4 => !n4
  | .other => false
  | _ => true

/-- Source: Portaria 60-A/2015 [decreto] art. 17 n.º 2 (vigor 1900-01-01). FMC and competitiveness training actions need at least 25 hours. -/
def minHours : Nat := 25

/-- Source: Portaria 60-A/2015 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Duration eligibility, with a lower limit the aviso may exceptionally fix. -/
def durationEligible (fmcOrCompetitiveness : Bool) (hours : Nat) (avisoLowerLimit : Option Nat) : Bool :=
  !fmcOrCompetitiveness ||
    decide (min (avisoLowerLimit.getD minHours) minHours ≤ hours)

/-! ## Art. 18 — efficiency and results -/

/-- Source: Portaria 60-A/2015 [decreto] art. 18 n.º 1 (vigor 2019-10-24). Listed courses are financed only if they aim at 50 % employability or more (milli-percent). -/
def fundable (contracted : Rate) : Bool := decide (50000 ≤ contracted)

/-- Source: Portaria 60-A/2015 [decreto] art. 18 n.º 3 (vigor 2019-10-24). Raw reduction: 0,5 p.p. of the total eligible expense per whole p.p. below the contracted level, at most 5 %. -/
def rawReduction (contracted achieved : Rate) : Rate :=
  if achieved < contracted then min 5000 (500 * ((contracted - achieved) / 1000)) else 0

/-- Source: Portaria 60-A/2015 [decreto] art. 18 n.º 4 (vigor 2019-10-24). No penalty when the result reaches 80 % of the contracted one (70 % in low-density territories). -/
def exempt (contracted achieved : Rate) (lowDensity : Bool) : Bool :=
  decide ((if lowDensity then 70 else 80) * contracted ≤ 100 * achieved)

/-- Source: Portaria 60-A/2015 [decreto] art. 18 n.º 3 (vigor 2019-10-24). Reduction applied to the final balance (milli-percent of the total eligible expense). -/
def reduction (contracted achieved : Rate) (lowDensity : Bool) : Rate :=
  if exempt contracted achieved lowDensity then 0 else rawReduction contracted achieved

/-- Finding that depends on the reading: if art. 18 n.º 3 holds only for the courses of n.º 1
(contracted level of at least 50 %), the reduction is either 0 or the 5 % maximum. If it also holds
for lower contracted levels, there are intermediate values and no defect. -/
theorem penalty_zero_or_max (c a : Rate) (ld : Bool) (hc : fundable c = true) :
    reduction c a ld = 0 ∨ reduction c a ld = 5000 := by
  unfold fundable at hc
  have hc' : 50000 ≤ c := of_decide_eq_true hc
  unfold reduction exempt rawReduction
  unfold Rate at *
  cases ld <;> simp only [Bool.false_eq_true, ite_false, ite_true] <;>
    by_cases h : (80 * c ≤ 100 * a) <;> by_cases h7 : (70 * c ≤ 100 * a) <;> simp [h, h7] <;> omega

/-- The cliff: at a contracted 60 %, 48 % achieved gives no reduction, 47,999 % gives 5 %. -/
theorem penalty_cliff : reduction 60000 48000 false = 0 ∧ reduction 60000 47999 false = 5000 := by decide

/-! ## Anexo art. 4 — suspended operations -/

/-- Source: Portaria 60-A/2015 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Art. 13 supports kept during a suspension that cannot be replaced (e.g. by distance learning): a), c), j), k), l), n.os 3-4; h) only for meals in kind (n.º 2). Keys: letters, '3', '4'. -/
def keptDuringSuspension (suspended replaceable : Bool) (s : Char) (mealsInKind : Bool) : Bool :=
  suspended && !replaceable &&
    (s == 'a' || s == 'c' || s == 'j' || s == 'k' || s == 'l' || s == '3' || s == '4' ||
      (s == 'h' && mealsInKind))

/-- Source: Portaria 60-A/2015 [anexo] art. 4 n.º 3 (vigor 1900-01-01). During the suspension the kept supports do not depend on attendance (art. 13 n.os 5-6 derogated; n.º 4: also internship grants). -/
def attendanceRequired (suspended : Bool) (s : Char) : Bool := !suspended && attendanceDependent s

/-- Source: Portaria 60-A/2015 [anexo] art. 4 n.º 5 (vigor 1900-01-01). Internal costs kept if indispensable and urgent for continuity or resumption, causality verified by the managing authority, internal staff only. -/
def internalCostKept (indispensable causalityVerified internalStaff withinArt14_15Limits : Bool) : Bool :=
  indispensable && causalityVerified && internalStaff && withinArt14_15Limits

/-- Source: Portaria 60-A/2015 [anexo] art. 4 n.º 6 (vigor 1900-01-01). Flat-rate modality b): at most 40 % of direct staff costs. -/
def flatRateFinancing (directStaffCosts : Cents) (rate : Rate) : Cents :=
  pctOf directStaffCosts (min rate 40000)

theorem suspension_drops_transport_and_meal_allowance (mk : Bool) :
    keptDuringSuspension true false 'g' mk = false ∧ keptDuringSuspension true false 'i' mk = false ∧
    keptDuringSuspension true false 'a' mk = true ∧ keptDuringSuspension true false 'c' mk = true := by
  cases mk <;> decide

end Law.Acts.Portaria_60_A_2015.P007
