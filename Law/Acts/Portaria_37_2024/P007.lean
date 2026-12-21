import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 37/2024 (regime escolar: fruit, vegetables, milk and dairy in schools), articles 6-8, 12, 14-16,
# 18-20, 22, 24, 25

## Articles formalized
* 6 (produtos e quantidades): eligible product kinds and their conditions (annex list, NC code, natural yogurt
  without added sugar/sweetener, cheese in individual portions with fat ≤ 20 g and salt ≤ 1,3 g per 100 g), the
  per-pupil daily quantities of n.º 2, legal conformity of n.º 3.
* 7 (montantes): ceilings of 11,10 € (fruit/vegetables) and 5,70 € (milk/dairy) per pupil and year; the n.º 2
  allocation coefficient when the eligible total exceeds the allocation.
* 8 (modelo de distribuição): 2 distributions per week on distinct days for 37 weeks (fruit) and 1 per week for 30
  weeks (dairy); dairy alternatives replace milk and are capped at 40 % (n.º 2); the exceptional concentrated model
  with at most one portion per day (n.º 3).
* 12 (níveis e limites): 2 % envelope for accompanying measures + publicity; on overflow publicity is secured up to
  1 % and the remainder goes to the measures by a pro-rata reduction coefficient.
* 14 (Comissão de Acompanhamento): composition (n.ºs 1-2) and the 10 working-day deadline of n.º 7.
* 15 (comunicações) and 16 (avaliação): the fixed deadlines; report approval (15 Feb 2029) before submission
  (1 Mar 2029); the report covers the first five school years.
* 18 (custos elegíveis): who may request each cost; evaluation capped at 3,5 % of the global allocation in budget
  year 2028/2029; publicity routed through art. 12.
* 19 (aprovação): prior approval by 31 July before the school year, the eight written commitments, persistence of
  the approval, 31 October confirmation; with art. 23 n.º 3 (read and cited locally) for the consequence of missing it.
* 20 (pedidos de pagamento) and 22 (pagamento): request deadline (last day of the 3rd month after the school
  quarter), documentary conditions, payment within three months of the duly instructed request; 31 July report.
* 24 (sanções): 5 % reductions from the second failure, exclusion, two-consecutive-years exclusion, poster failures.
* 25 (transitória): carry-over of approvals, the 20 working-day transitional deadlines, eligibility of earlier
  purchases.

## Modelling choices and readings
* Money in cents, percentages exact (compare `100 * x ≤ p * base`) unless the text itself divides.
* School year (art. 3, read): 1 August of year `y` to 31 July of `y + 1`; it is indexed by `y`.
* Working days use `Law.Prazos.Cal.biz` for an arbitrary calendar; `pt` (national compulsory holidays) gives the
  concrete dates. Publication date 2024-02-01 is from the act header; entry into force the following day (art. 27).
* Art. 7 n.º 2: the text says the coefficient depends on pupils and products but gives no formula; it is a parameter
  (`Rate`, ≤ 100 %) applied only on overflow.
* Art. 8 n.º 2: "40 % das distribuições previstas no n.º 1" read literally (A: all 74 + 30 distributions) or as the
  dairy distributions of alínea b) (B: 30). See findings.
* Art. 12: "dotação disponível" read as the 2 % envelope of n.º 1; the reduction coefficient never exceeds 1.
* Art. 15 n.º 2: "ano civil subsequente ao ano letivo" read as the civil year after the one in which the school year
  ends (`y + 2`); the alternative `y + 1` is not modelled.
* Art. 24 n.º 1: default reading R1/E2 — 5 % per irregular verification counted from the second (2nd = 5 %,
  3rd = 10 %, 4th = 15 %) and exclusion beyond the limit of four (from the 5th). Alternatives: R2 (once applicable,
  5 % for every verification, 2nd = 10 %) and E1 ("a partir da qual" = from the 4th). `sanction_readings_differ`.
  Poster failures (n.º 3) are counted on their own counter with the same scale (pooling is not stated).
* Art. 24 n.º 2: the history `h` records only n.º 1 exclusions, so the carried exclusion of n.º 2 does not chain.

## Findings
* `dairy_cap_vacuous_literal` / `dairy_cap_readings_differ` (art. 8 n.º 2; depends on the reading):
  yogurt and cheese «não podem, conjuntamente, ultrapassar 40 % das distribuições previstas no
  n.º 1».
  - If the 40 % counts both alíneas of n.º 1 (74 + 30 = 104, 40 % = 41,6; `dairyPlanOkA`), the cap
    can never bind, since yogurt and cheese can only replace a milk distribution (30 per year).
  - If it counts only the dairy distributions of n.º 1 b) (40 % of 30 = 12; `dairyPlanOkB`), the cap
    has effect and the defect disappears.
* `publicity_cut_while_envelope_unused` / `publicity_cliff` (art. 12 n.º 2; depends on the reading):
  if the 1 % is the most publicity can get once the eligible total exceeds the 2 % envelope,
  publicity is cut to 1 % even when the measures need less than the other 1 %: e.g. with a 1 M€
  allocation (envelope 20 000 €), publicity 15 000 € + measures 4 000 € are paid in full, but
  publicity 15 000 € + measures 6 000 € pays only 10 000 € + 6 000 €, leaving 4 000 € of the
  envelope unused; a rise of 2 000 € in measures costs publicity 5 000 €. For this reading, the text
  gives the rest to the measures: «sendo o montante remanescente afeto aos custos elegíveis com as
  medidas de acompanhamento». If the 1 % is only the amount guaranteed to publicity, what the
  measures do not need can still pay it and the defect disappears. `pubPaid` encodes the first
  reading. Both read "dotação disponível" as the 2 % envelope.

## Notes
* Art. 8 n.º 2 cites "alíneas c) e d) do artigo 6.º" and art. 20 n.º 1 "alínea a) do artigo 5.º" (both mean n.º 1);
  harmless slips.
* `cap_per_distribution`: the art. 7 ceilings are exactly 0,15 € per fruit distribution (74) and 0,19 € per dairy
  distribution (30) under the art. 8 model.
* Art. 12 n.º 1 uses the "dotação definitiva anual" and art. 18 n.º 2 the "dotação global": different bases, not
  compared.
* Art. 25 n.º 5 states no lower date bound for earlier purchases; art. 27 makes the portaria effective from
  1 August 2023.
* `art14_deadline_pt` / `transitional_deadline_pt`: 15 Feb 2024 and 1 Mar 2024 on the national calendar (Carnaval,
  municipal holidays not included).
* The national strategy (EN) start year is not read: the five-year report window is parametric.

## Left out
Art. 6 annex list (not in this batch; an input), the EU-regulation conditions (NC codes as inputs), art. 14 n.ºs 3-6
(organisational), art. 15 n.º 1 contents of the request, art. 19 n.º 2 IFAP procedures, art. 24 n.º 4 (EU
regulation sanctions, reference only).
-/

namespace Law.Acts.Portaria_37_2024.P007

open Law Law.Prazos

/-! ## Article 6 — products and quantities -/

inductive Kind | fruitVeg | milk | yogurt | cheese
  deriving DecidableEq, Repr

/-- Facts about a product offered for aid; regulatory classifications are inputs. -/
structure ProductFacts where
  kind : Kind
  inAnnexList : Bool          -- fruit/vegetables/bananas: on the annex list
  ncCodeOk : Bool             -- NC 0401 / 0403 / 0406 and the cited EU-regulation definition
  naturalNoSugarOrSweetener : Bool
  individualPortions : Bool
  fatMgPer100g : Nat
  saltMgPer100g : Nat
  legalConformity : Bool      -- n.º 3
  deriving Repr

/-- Source: Portaria 37/2024 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Eligibility of a product (lactose-free
variants are allowed and are not an input); n.º 3: only products in conformity with applicable law. -/
def productEligible (p : ProductFacts) : Bool :=
  p.legalConformity &&
  match p.kind with
  | .fruitVeg => p.inAnnexList
  | .milk => p.ncCodeOk
  | .yogurt => p.ncCodeOk && p.naturalNoSugarOrSweetener
  | .cheese => p.ncCodeOk && p.individualPortions && p.fatMgPer100g ≤ 20000 && p.saltMgPer100g ≤ 1300

/-- Source: Portaria 37/2024 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Non-conforming products are never
eligible, whatever their kind. -/
theorem nonconforming_ineligible (p : ProductFacts) (h : p.legalConformity = false) :
    productEligible p = false := by simp [productEligible, h]

/-- A daily per-pupil portion: grams for solids, millilitres for milk. -/
inductive Portion
  | fruitVeg (g : Nat) | milk (ml : Nat) | yogurtSolid (g : Nat) | yogurtLiquid (g : Nat) | cheese (g : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 37/2024 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Quantity per pupil per day: 100 g of
fruit/vegetables; one pack of 0,2-0,25 l of milk; 125 g of solid natural yogurt, or 150-200 g of liquid natural
yogurt, or 20-30 g of cheese. -/
def portionOk : Portion → Bool
  | .fruitVeg g => g == 100
  | .milk ml => 200 ≤ ml && ml ≤ 250
  | .yogurtSolid g => g == 125
  | .yogurtLiquid g => 150 ≤ g && g ≤ 200
  | .cheese g => 20 ≤ g && g ≤ 30

/-! ## Article 8 — distribution model -/

/-- Source: Portaria 37/2024 [decreto] art. 8 n.º 1 a) (vigor 1900-01-01). Fruit/vegetables: two distributions a
week, 37 weeks per school year. -/
def fruitDistributionsPerYear : Nat := 2 * 37

/-- Source: Portaria 37/2024 [decreto] art. 8 n.º 1 a) (vigor 1900-01-01). The two weekly fruit distributions are
on distinct days (weekday indices 0-4 of the school week). -/
def fruitWeekOk (d1 d2 : Nat) : Bool := d1 != d2 && d1 < 7 && d2 < 7

/-- Source: Portaria 37/2024 [decreto] art. 8 n.º 1 b) (vigor 1900-01-01). Milk/dairy: one distribution a week,
30 weeks per school year. -/
def dairyDistributionsPerYear : Nat := 1 * 30

/-- What is handed out at one dairy distribution. Yogurt and cheese are alternatives to milk and cannot be cumulated
with it (art. 8 n.º 2): each distribution carries exactly one choice. -/
inductive DairyChoice | milk | yogurt | cheese
  deriving DecidableEq, Repr

def altCount (plan : List DairyChoice) : Nat := (plan.filter (fun c => c != .milk)).length

/-- Source: Portaria 37/2024 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Literal reading A: yogurt and cheese
together ≤ 40 % of all distributions of n.º 1 (fruit + dairy). -/
def dairyPlanOkA (plan : List DairyChoice) : Bool :=
  plan.length == dairyDistributionsPerYear &&
  altCount plan * 100 ≤ 40 * (fruitDistributionsPerYear + dairyDistributionsPerYear)

/-- Source: Portaria 37/2024 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Reading B: ≤ 40 % of the dairy
distributions of n.º 1 b). -/
def dairyPlanOkB (plan : List DairyChoice) : Bool :=
  plan.length == dairyDistributionsPerYear && altCount plan * 100 ≤ 40 * dairyDistributionsPerYear

theorem altCount_le (plan : List DairyChoice) : altCount plan ≤ plan.length := List.length_filter_le _ _

/-- FINDING (depends on the reading): under reading A the 40 % cap never binds: every
30-distribution dairy plan passes, even one made only of yogurt/cheese. Under reading B it binds
(`dairy_cap_readings_differ`). -/
theorem dairy_cap_vacuous_literal (plan : List DairyChoice) (h : plan.length = dairyDistributionsPerYear) :
    dairyPlanOkA plan = true := by
  have := altCount_le plan
  simp only [dairyPlanOkA, fruitDistributionsPerYear, dairyDistributionsPerYear] at *
  simp only [beq_iff_eq, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Reading B allows at most 12 alternatives; a plan of 13 yogurts and 17 milks (even 30 yogurts) passes A only. -/
theorem dairy_cap_readings_differ :
    dairyPlanOkA (List.replicate 30 .yogurt) = true ∧ dairyPlanOkB (List.replicate 30 .yogurt) = false ∧
    dairyPlanOkB (List.replicate 12 .yogurt ++ List.replicate 18 .milk) = true ∧
    dairyPlanOkB (List.replicate 13 .yogurt ++ List.replicate 17 .milk) = false := by decide

/-- Source: Portaria 37/2024 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Concentrated model: only in exceptional,
duly justified cases; the year's portions (`fruitDays`, `milkDays`: portions per day of the consecutive period) are
all delivered, with at most one portion per day of fruit and of milk. -/
def concentrationOk (exceptionalJustified : Bool) (fruitDays milkDays : List Nat) : Bool :=
  exceptionalJustified &&
  fruitDays.sum == fruitDistributionsPerYear && milkDays.sum == dairyDistributionsPerYear &&
  fruitDays.all (· ≤ 1) && milkDays.all (· ≤ 1)

theorem sum_le_length (l : List Nat) (h : l.all (· ≤ 1) = true) : l.sum ≤ l.length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.sum_cons, List.length_cons]
    have := ih h.2; omega

/-- A concentrated period lasts at least 74 days for fruit (one portion a day at most). -/
theorem concentration_min_days (j : Bool) (f m : List Nat) (h : concentrationOk j f m = true) :
    fruitDistributionsPerYear ≤ f.length ∧ dairyDistributionsPerYear ≤ m.length := by
  simp only [concentrationOk, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨⟨⟨_, hf⟩, hm⟩, hfa⟩, hma⟩ := h
  have a := sum_le_length f hfa; have b := sum_le_length m hma
  omega

/-! ## Article 7 — amounts and ceilings -/

inductive Line | fruitVeg | dairy
  deriving DecidableEq, Repr

/-- Source: Portaria 37/2024 [decreto] art. 7 n.º 1 (vigor 2025-11-07). Ceiling per pupil and year: 11,10 € for
fruit/vegetables (art. 6 n.º 1 a)), 5,70 € for milk, yogurt, cheese (art. 6 n.º 1 b)-d)). -/
def capPerPupil : Line → Cents
  | .fruitVeg => 1110
  | .dairy => 570

/-- Source: Portaria 37/2024 [decreto] art. 7 n.º 1 (vigor 2025-11-07). Eligible aid of an establishment: the
claimed cost, capped at the per-pupil ceiling times the pupils. -/
def eligibleAid (l : Line) (pupils : Nat) (claimed : Cents) : Cents :=
  min claimed (capPerPupil l * pupils)

/-- Source: Portaria 37/2024 [decreto] art. 7 n.º 2 (vigor 2025-11-07). If the total eligible amount exceeds the
allocation, an allocation coefficient `coef` (milli-percent; formula not stated) is applied. Result in 10⁻⁵ cent. -/
def allocatedAid (eligible totalEligible allocation : Cents) (coef : Rate) : Int :=
  if totalEligible ≤ allocation then scaled eligible 100000 else scaled eligible coef

theorem allocated_le (e t a : Cents) (c : Rate) (he : 0 ≤ e) (hc : c ≤ 100000) :
    allocatedAid e t a c ≤ scaled e 100000 := by
  unfold allocatedAid scaled; split
  · exact Int.le_refl _
  · exact Int.mul_le_mul_of_nonneg_left hc he

/-- Under the art. 8 model the ceilings are exactly 0,15 € per fruit distribution and 0,19 € per dairy one. -/
theorem cap_per_distribution :
    capPerPupil .fruitVeg = 15 * fruitDistributionsPerYear ∧
    capPerPupil .dairy = 19 * dairyDistributionsPerYear := by decide

/-! ## Article 12 — accompanying measures and publicity -/

/-- Source: Portaria 37/2024 [decreto] art. 12 n.º 1 (vigor 2026-06-02). Envelope for accompanying measures +
publicity: 2 % of the definitive annual allocation `D` (cents, floor). -/
def envelope (D : Cents) : Cents := D * 2 / 100

/-- Source: Portaria 37/2024 [decreto] art. 12 n.º 2 (vigor 2026-06-02). Publicity secured up to 1 % of `D`. -/
def pubFloor (D : Cents) : Cents := D / 100

def overflow (D pub meas : Cents) : Bool := decide (envelope D < pub + meas)

/-- Source: Portaria 37/2024 [decreto] art. 12 n.ºs 1-2 (vigor 2026-06-02). Publicity paid: in full if the
envelope suffices, otherwise up to 1 %. -/
def pubPaid (D pub meas : Cents) : Cents :=
  if overflow D pub meas then min pub (pubFloor D) else pub

/-- Source: Portaria 37/2024 [decreto] art. 12 n.º 2 (vigor 2026-06-02). Measures paid (total): the remainder of
the envelope, reduced pro rata but never above the eligible amount (a reduction coefficient). -/
def measPaid (D pub meas : Cents) : Cents :=
  if overflow D pub meas then min meas (envelope D - pubPaid D pub meas) else meas

/-- Source: Portaria 37/2024 [decreto] art. 12 n.º 2 (vigor 2026-06-02). One applicant's measure aid after the
reduction coefficient = taxa de rateio `remaining / total`. -/
def applicantMeasures (e remaining total : Nat) : Nat :=
  if total ≤ remaining then e else e * remaining / total

theorem applicant_reduced_le (e r t : Nat) : applicantMeasures e r t ≤ e := by
  unfold applicantMeasures; split
  · exact Nat.le_refl _
  · rename_i h
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm t e]
    exact Nat.mul_le_mul_left e (by omega)

/-- What is paid never exceeds the 2 % envelope. -/
theorem paid_within_envelope (D pub meas : Cents) :
    pubPaid D pub meas + measPaid D pub meas ≤ envelope D := by
  unfold measPaid pubPaid overflow envelope pubFloor
  unfold Cents at *
  by_cases h : D * 2 / 100 < pub + meas <;> simp only [h, decide_true, decide_false, ite_true, ite_false, Bool.false_eq_true] <;>
    first | omega | (simp only [Int.min_def]; split <;> split <;> omega)

/-- FINDING (depends on the reading): if the 1 % of art. 12 n.º 2 is a maximum, on overflow
publicity above 1 % is cut while part of the envelope stays unused whenever the measures need less
than the rest. If it is only a guaranteed amount, that part can still pay publicity. -/
theorem publicity_cut_while_envelope_unused (D pub meas : Cents)
    (hov : envelope D < pub + meas) (hp : pubFloor D < pub) (hmeas : meas < envelope D - pubFloor D) :
    pubPaid D pub meas < pub ∧ pubPaid D pub meas + measPaid D pub meas < envelope D := by
  unfold measPaid pubPaid overflow at *
  simp only [hov, decide_true, ite_true]
  unfold envelope pubFloor at *
  unfold Cents at *
  simp only [Int.min_def]
  split <;> split <;> omega

/-- The concrete cliff, with the 1 % read as a maximum (allocation 1 M€): measures 4 000 € →
publicity 15 000 € paid; measures 6 000 € → publicity 10 000 €, total 16 000 € of a 20 000 €
envelope. -/
theorem publicity_cliff :
    pubPaid 100000000 1500000 400000 = 1500000 ∧
    pubPaid 100000000 1500000 600000 = 1000000 ∧
    measPaid 100000000 1500000 600000 = 600000 ∧ envelope 100000000 = 2000000 := by decide

/-! ## Article 14 — Comissão de Acompanhamento -/

inductive Member | gpp | ifap | dgeste | dgeec | dge | dgs | dgal | regAcores | regMadeira
  deriving DecidableEq, Repr

/-- Source: Portaria 37/2024 [decreto] art. 14 n.ºs 1-2 (vigor 1900-01-01). Permanent members: seven services
(GPP coordinating) plus one representative of each autonomous region; invited participants (n.º 3) are not members. -/
def members : List Member := [.gpp, .ifap, .dgeste, .dgeec, .dge, .dgs, .dgal, .regAcores, .regMadeira]
def coordinator : Member := .gpp

/-- Source: Portaria 37/2024 [decreto] art. 14 n.º 7 (vigor 1900-01-01). Representatives are indicated to the GPP
within 10 working days from publication (day number `pub`). -/
def representativesDeadline (C : Cal) (pub : Nat) : Nat := addC C.biz pub 10

/-- Publication date of the portaria (act header: Diário da República n.º 23/2024, 2024-02-01). -/
def publication : Date := ⟨2024, 2, 1⟩

theorem art14_deadline_pt : representativesDeadline pt publication.toDays = D 2024 2 15 := by decide +kernel

/-! ## Articles 15 and 16 — communications and evaluation -/

/-- Source: Portaria 37/2024 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Aid request for the school year starting
1 August `y`: by 31 January `y`. -/
def aidRequestDeadline (y : Nat) : Date := ⟨y, 1, 31⟩

/-- Source: Portaria 37/2024 [decreto] art. 15 n.º 2 (vigor 1900-01-01). On-the-spot controls of school year `y`
(ending 31 July `y+1`): by 31 October of the subsequent civil year. -/
def controlsDeadline (y : Nat) : Date := ⟨y + 2, 10, 31⟩

/-- Source: Portaria 37/2024 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Monitoring results of school year `y`: by
the 31 January following its end. -/
def monitoringDeadline (y : Nat) : Date := ⟨y + 2, 1, 31⟩

/-- Source: Portaria 37/2024 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Five-year evaluation report to the
Commission by 1 March 2029. -/
def reportSubmission : Date := ⟨2029, 3, 1⟩

/-- Source: Portaria 37/2024 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Approval by the Comissão de
Acompanhamento by 15 February 2029. -/
def reportApproval : Date := ⟨2029, 2, 15⟩

/-- Source: Portaria 37/2024 [decreto] art. 16 n.º 2 (vigor 1900-01-01). The report covers the first five school
years of the strategy (starting school year `enStart`). -/
def reportCovers (enStart y : Nat) : Bool := enStart ≤ y && y < enStart + 5

/-- The approval deadline precedes the submission deadline by 14 days. -/
theorem approval_before_submission :
    reportApproval < reportSubmission ∧ reportSubmission.toDays - reportApproval.toDays = 14 := by decide

/-! ## Article 18 — evaluation and publicity costs -/

inductive Cost | evaluation | poster | website
  deriving DecidableEq, Repr
inductive Body | dgs | dge | gpp
  deriving DecidableEq, Repr

/-- Source: Portaria 37/2024 [decreto] art. 18 n.ºs 1 e 3 (vigor 2026-06-02). Who may request the aid for each
cost: evaluation the DGS (art. 16 n.º 1), the poster the DGE, the website the GPP. -/
def requester : Cost → Body
  | .evaluation => .dgs
  | .poster => .dge
  | .website => .gpp

/-- Source: Portaria 37/2024 [decreto] art. 18 n.º 2 (vigor 2026-06-02). Evaluation aid: only in budget year
2028/2029 and at most 3,5 % of the global allocation `G`. -/
def evaluationAidOk (budgetYear : Nat) (amount G : Cents) : Bool :=
  budgetYear == 2028 && decide (amount * 1000 ≤ 35 * G)

/-- Source: Portaria 37/2024 [decreto] art. 18 n.º 4 (vigor 2026-06-02). Publicity aid (poster + website) is paid
under the art. 12 limits. -/
def publicityAid (D poster website meas : Cents) : Cents := pubPaid D (poster + website) meas

/-! ## Article 19 — approval of applicants -/

/-- The eight written commitments of art. 19 n.º 1 a)-h). -/
structure Commitments where
  useForChildren : Bool
  manageAmounts : Bool
  provideDocuments : Bool
  acceptChecks : Bool
  keepRecords : Bool
  adjustDeliveries : Bool
  specificProcurement : Bool
  publicProcurement : Bool

def Commitments.all (c : Commitments) : Bool :=
  c.useForChildren && c.manageAmounts && c.provideDocuments && c.acceptChecks && c.keepRecords &&
  c.adjustDeliveries && c.specificProcurement && c.publicProcurement

/-- Source: Portaria 37/2024 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Approval request for the school year
starting 1 August `y`: by 31 July `y`. -/
def approvalRequestDeadline (y : Nat) : Date := ⟨y, 7, 31⟩

/-- Source: Portaria 37/2024 [decreto] art. 19 n.ºs 1 e 4 (vigor 1900-01-01). Approval requires a timely request
and all eight commitments in writing (also for evaluation/publicity applicants, n.º 4). -/
def approvable (y : Nat) (filed : Date) (c : Commitments) : Bool :=
  decide (filed ≤ approvalRequestDeadline y) && c.all

/-- Source: Portaria 37/2024 [decreto] art. 19 n.º 2 (vigor 1900-01-01). An approval granted for school year `y0`
holds in school year `y` if commitments were kept every year from `y0` to `y` and the applicant has not formally
cancelled (cancellation effective from school year `c`). -/
def approvalHolds (y0 : Nat) (kept : Nat → Bool) (cancelledFrom : Option Nat) (y : Nat) : Bool :=
  decide (y0 ≤ y) && (List.range (y - y0 + 1)).all (fun i => kept (y0 + i)) &&
  match cancelledFrom with
  | none => true
  | some c => decide (y < c)

/-- Source: Portaria 37/2024 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Confirmation of schools, weekly schedule
and accompanying measures: by 31 October of the school year starting in `y`. -/
def confirmationDeadline (y : Nat) : Date := ⟨y, 10, 31⟩

/-- Source: Portaria 37/2024 [decreto] art. 23 n.º 3 (vigor 1900-01-01). An applicant that misses the
communications of art. 19 n.º 3 is excluded in that school year. -/
def excludedForNoConfirmation (y : Nat) (sent : Option Date) : Bool :=
  match sent with
  | none => true
  | some d => decide (confirmationDeadline y < d)

/-- A lapse in commitments in any year ends the approval for every later year. -/
theorem lapse_ends_approval (y0 : Nat) (kept : Nat → Bool) (c : Option Nat) (z y : Nat)
    (hz : y0 ≤ z) (hzy : z ≤ y) (hk : kept z = false) : approvalHolds y0 kept c y = false := by
  unfold approvalHolds
  have : (List.range (y - y0 + 1)).all (fun i => kept (y0 + i)) = false := by
    rw [List.all_eq_false]
    exact ⟨z - y0, List.mem_range.2 (by omega), by simp [show y0 + (z - y0) = z by omega, hk]⟩
  simp [this]

/-! ## Articles 20 and 22 — payment requests and payment -/

/-- Source: Portaria 37/2024 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Distribution payment requests: by the
last day of the 3rd month after the end of the school quarter (ending in month `m` of year `y`). -/
def distributionRequestDeadline (y m : Nat) : Date :=
  let m0 := m - 1 + 3
  let y' := y + m0 / 12
  let m' := m0 % 12 + 1
  ⟨y', m', Date.daysInMonth y' m'⟩

/-- Source: Portaria 37/2024 [decreto] art. 20 n.ºs 2-4 (vigor 1900-01-01). A request is duly instructed: for
distribution, with proof of quantities delivered; for measures, evaluation and publicity, only after the action is
concluded, with expense proofs, execution report and copies of the material where applicable. -/
def dulyInstructed (isDistribution quantitiesProof concluded expenseProofs report materialOk : Bool) : Bool :=
  if isDistribution then quantitiesProof else concluded && expenseProofs && report && materialOk

/-- Source: Portaria 37/2024 [decreto] art. 22 n.º 1 (vigor 1900-01-01). IFAP pays within three months of the
presentation of the duly instructed request. -/
def paymentDeadline (presented : Date) : Date := addMonths presented 3

/-- Source: Portaria 37/2024 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Interim report to the CARE by 31 July of
each year. -/
def interimReportDeadline (y : Nat) : Date := ⟨y, 7, 31⟩

/-- A quarter ending in December 2024: request by 31 March 2025, paid by 30 June 2025; a quarter ending in November
2024: request by 28 February 2025, paid by 28 May 2025 (three months from the last day of February). -/
theorem payment_chain :
    distributionRequestDeadline 2024 12 = ⟨2025, 3, 31⟩ ∧ paymentDeadline ⟨2025, 3, 31⟩ = ⟨2025, 6, 30⟩ ∧
    distributionRequestDeadline 2024 11 = ⟨2025, 2, 28⟩ ∧ paymentDeadline ⟨2025, 2, 28⟩ = ⟨2025, 5, 28⟩ := by
  decide

/-! ## Article 24 — sanctions -/

/-- Source: Portaria 37/2024 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Reading R1: reduction (%) after `n`
irregular verifications: 5 % per verification from the second on. -/
def reductionR1 (n : Nat) : Nat := 5 * (n - 1)

/-- Reading R2: once applicable (n ≥ 2), 5 % for every irregular verification. -/
def reductionR2 (n : Nat) : Nat := if n < 2 then 0 else 5 * n

/-- Source: Portaria 37/2024 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Reading E2: exclusion beyond the limit
of four irregularities. -/
def excludedE2 (n : Nat) : Bool := decide (4 < n)
/-- Reading E1: exclusion from the fourth irregularity. -/
def excludedE1 (n : Nat) : Bool := decide (4 ≤ n)

/-- Source: Portaria 37/2024 [decreto] art. 24 n.ºs 1 e 3 (vigor 1900-01-01). Amount payable (cents, floor) after
`n` irregular verifications (missing distribution, or missing poster, each on its own counter), reading R1/E2;
`none` = excluded in that school year. -/
def payable (amount : Nat) (n : Nat) : Option Nat :=
  if excludedE2 n then none else some (amount * (100 - reductionR1 n) / 100)

/-- Source: Portaria 37/2024 [decreto] art. 24 n.º 2 (vigor 1900-01-01). With `h y` = excluded under n.º 1 in
school year `y`: excluded in `y` also when n.º 1 exclusions hit the two preceding consecutive years. -/
def excluded (h : Nat → Bool) (y : Nat) : Bool :=
  h y || (decide (2 ≤ y) && h (y - 1) && h (y - 2))

/-- Under R1/E2 the reduction never exceeds 15 %; the first failure costs nothing. -/
theorem reduction_bounds (n : Nat) : excludedE2 n = false → reductionR1 n ≤ 15 ∧ (n ≤ 1 → reductionR1 n = 0) := by
  simp [excludedE2, reductionR1]; omega

/-- The readings differ: at 4 failures E1 excludes while E2 cuts 15 %; at 2 failures R1 cuts 5 %, R2 10 %. -/
theorem sanction_readings_differ :
    excludedE1 4 = true ∧ excludedE2 4 = false ∧ reductionR1 4 = 15 ∧
    reductionR1 2 = 5 ∧ reductionR2 2 = 10 ∧ (∀ n, excludedE1 n ≠ excludedE2 n → n = 4) := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, ?_⟩
  intro n h; simp [excludedE1, excludedE2] at h; omega

/-- Two consecutive n.º 1 exclusions exclude the next school year too; a single one does not carry over. -/
theorem consecutive_exclusion (h : Nat → Bool) (y : Nat) :
    (h y = true → h (y + 1) = true → excluded h (y + 2) = true) ∧
    (h (y + 1) = false → h (y + 2) = false → excluded h (y + 2) = false) := by
  constructor
  · intro a b; simp [excluded, a, b]
  · intro a b; simp [excluded, a, b]

/-! ## Article 25 — transitional rules -/

/-- Source: Portaria 37/2024 [decreto] art. 27 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entryIntoForce : Nat := publication.toDays + 1

/-- Source: Portaria 37/2024 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Applicants approved under Portaria
113/2018 remain approved for the new period. -/
def approvedNewPeriod (approvedUnder113 approvedUnderThis : Bool) : Bool := approvedUnder113 || approvedUnderThis

/-- Source: Portaria 37/2024 [decreto] art. 25 n.ºs 2-3 (vigor 1900-01-01). For 2023/2024: the approval request
(n.º 2) and the art. 19 n.º 3 communications of carried-over applicants (n.º 3) within 20 working days from entry
into force. -/
def transitionalDeadline (C : Cal) : Nat := addC C.biz entryIntoForce 20

/-- Source: Portaria 37/2024 [decreto] art. 25 n.º 4 (vigor 1900-01-01). For 2023/2024, new applicants send the
art. 19 n.º 3 information within 20 working days after notification of their approval. -/
def newApplicantDeadline (C : Cal) (approvalNotified : Nat) : Nat := addC C.biz approvalNotified 20

/-- Source: Portaria 37/2024 [decreto] art. 25 n.º 5 (vigor 1900-01-01). Purchases made before entry into force are
eligible if their quantities match art. 6 and the products were eligible under the law at contracting. -/
def earlyPurchaseEligible (purchaseDay : Nat) (quantitiesMatchArt6 eligibleAtContract : Bool) : Bool :=
  decide (purchaseDay < entryIntoForce) && quantitiesMatchArt6 && eligibleAtContract

theorem transitional_deadline_pt : transitionalDeadline pt = D 2024 3 1 := by decide +kernel

/-- New applicants can never have a shorter period than carried-over ones when notified after entry into force. -/
theorem new_applicant_not_earlier (C : Cal) (n : Nat) (h : entryIntoForce ≤ n) :
    transitionalDeadline C ≤ newApplicantDeadline C n := addC_mono_s _ h _

end Law.Acts.Portaria_37_2024.P007
