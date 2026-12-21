import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 272/2024 — genetic resources (PEPAC eixo C), batch 007

Support for conservation and improvement of animal, plant and forest genetic resources.

## Articles formalized
* art. 3 (definitions): n.º 1 c) "operações não concluídas materialmente nem totalmente executadas"
  (`notConcluded`), n.º 4 d) iv) "povoamento florestal" (`isPovoamento`). The other definitions are
  qualitative and are only used as named inputs.
* art. 6 (animal operations: eligibility, PCMGA ≤ 5 years, multi-territory plans), art. 10 (level from
  anexo iv as parameter, cap 1 500 000 € per candidatura).
* art. 13 (plant operations: eligibility, PCMGV ≤ 5 years), art. 17 (100 % / 75 %, cap 200 000 €).
* art. 21 (forest operations: eligibility and exclusions), art. 22 (temporal eligibility from
  2023-01-01; pre-submission expenses in the first payment request within 60 days of the termo de
  aceitação), art. 25 (100 %, cap 100 000 € / 150 000 € for pinheiro-bravo).
* art. 9, 16, 24 (beneficiary obligations): document retention, collection conservation (16),
  plantation lock (24), annual reports (31 Jan / 30 Apr), partnership manager, revocation grounds.
* art. 28 (45 / 60 / 5 dias úteis), art. 29 (30 dias úteis for the termo de aceitação, caducidade),
  art. 32 (advance ≤ 50 % with 100 % guarantee, proportional regularisation, last request 90 days,
  closing-year rule), art. 33 (45 dias úteis, report conditions on validation), art. 36 (reduction
  when declared exceeds validated by more than 10 %, cap at total support).

## Modelling choices
* Money in cents, percentages in milli-percent (`Rate`). Products with a rate are floored where the
  statute is silent on rounding (`rateOf`).
* "dias úteis" are counted with `Law.Prazos.addC (Cal.biz C)` (start day excluded, Mon–Fri and not a
  holiday of calendar `C`); "dias seguidos" (art. 32 n.º 4) and the unqualified "60 dias" of
  art. 22 n.º 3 as calendar days (`Date.addDays`). The counting mode of art. 22 n.º 3 is not stated;
  calendar days is a reading.
* Years / months are counted with `Law.Prazos.addMonths` (corresponding day, end-of-month clamp).
  "seis meses antes" (art. 32 n.º 7) is the mirror of that rule (`sixMonthsBefore`).
* "Tenham início após a aprovação" (art. 6/13 n.º 1 c)) is read strictly (start date > approval date).
* "constitui fundamento suscetível de determinar a revogação" is a ground for (discretionary)
  revocation, so `revocationGround` is a `Bool` ground, not an automatic outcome.
* art. 36 n.º 3: "diferença ... superior a 10 %" does not say 10 % of what. Main reading: of the
  validated amount (`payable`); alternative: of the declared amount (`payableDeclBase`). The
  "redução adicional no montante correspondente à diferença" is a second deduction of (declared −
  validated); n.º 4 floors the result at 0 (reductions never exceed the support).

## Findings
* art. 3 n.º 1 c) + art. 21 n.º 1 c) (depends on the reading): the definition asks for «uma execução
  física ou financeira igual ou inferior a 50 %», and art. 21 uses it without saying which execution
  counts when the two diverge. If one of them is enough (`notConcluded`), an operation that is 100 %
  physically executed (materially concluded in the ordinary sense) is still "não concluída
  materialmente" whenever its financial execution is ≤ 50 %, and passes the art. 21 n.º 1 c)
  eligibility test (`materially_concluded_but_eligible`). If both must be ≤ 50 %
  (`notConcludedBoth`), it does not pass and the defect disappears. The two readings differ exactly
  when one execution is ≤ 50 % and the other above (`conclusion_readings_differ`).

## Notes (not findings)
* art. 9 in the DB (as amended by Portaria 426/2026, not in the DB) has n.º 1 a)–f) and then jumps to
  n.º 3; n.ºs 3–5 cite "alíneas d), e) e f) do n.º 2" and n.º 1 f) cites "alínea d)" for annual
  reports, which in the DB text is the retention clause. Compared with art. 16 / 24 this looks like a
  consolidation artefact (lost n.º 2 with the extra obligations and the annual-report duty), so only
  n.º 1 d), f) and n.ºs 5–6 are encoded; the partnership and extension rules of art. 9 n.ºs 3–4 are
  left out. art. 33 n.ºs 5–6 also point at the missing art. 9 n.º 2 d).
* art. 33 n.º 6 cites art. 9 n.º 2 d) for the last payment, where the final report is f) (n.º 5);
  harmless since the final report is "incluído no último relatório anual de progresso".
* art. 17 n.º 4 gives the same 200 000 € to both programmes; art. 25 n.º 4 ends in ".." (typo).
* art. 9/16/24 n.º 6 add a revocation ground for breach of art. 32 n.º 4, which already entails
  "indeferimento" of the last request: two cumulative consequences, not a conflict.
* art. 32 n.º 7 applies "No ano do encerramento": read literally by calendar year, when the closure
  date is in January–June a request in the previous year but less than six months before closure
  escapes the rule (`closing_year_rule_by_calendar_year`); the closure date is not in the text.
  The n.º 5 extension covers only n.º 4, so an operation concluded within the last six months before
  closure cannot have a timely last request in the closing year (`closing_year_bars_late_conclusion`).

## Left out
Annex tables (anexos i, iv, v, vii, viii — breeds, unit-cost levels, minimum accessions, eligible
expenses, reduction grid) are inputs; PCMGA/PCMGV content requirements (art. 6/13/21 n.º 2) are a
single `Bool` each; obligations without a decidable condition (art. 9/16/24 n.º 1 a)–c), e)–j)).
-/

namespace Law.Acts.Portaria_272_2024.P007
open Law Law.Prazos

/-- `r` milli-percent of `x` cents, floored to a cent. -/
def rateOf (x : Cents) (r : Rate) : Cents := x * r / 100000

/-! ## art. 3 — definitions -/

/-- Source: Portaria 272/2024 [decreto] art. 3 n.º 1 c) (vigor 2026-09-09). "Não concluída materialmente
nem totalmente executada": physical OR financial execution ≤ 50 % (inclusive "ou"). -/
def notConcluded (physical financial : Rate) : Bool :=
  decide (physical ≤ 50000) || decide (financial ≤ 50000)

/-- Alternative (conjunctive) reading of art. 3 n.º 1 c): both executions ≤ 50 %. -/
def notConcludedBoth (physical financial : Rate) : Bool :=
  decide (physical ≤ 50000) && decide (financial ≤ 50000)

/-- Source: Portaria 272/2024 [decreto] art. 3 n.º 4 d) iv) (vigor 2026-09-09). "Povoamento florestal":
tree cover ≥ 10 %, area ≥ 0,5 ha (5 000 m²) and width ≥ 20 m (2 000 cm). -/
def isPovoamento (cover : Rate) (areaM2 widthCm : Nat) : Bool :=
  decide (10000 ≤ cover) && decide (5000 ≤ areaM2) && decide (2000 ≤ widthCm)

/-! ## Section I — animal genetic resources (art. 6, 9, 10) -/

structure AnimalOp where
  pcmgaApprovedByDGAV : Bool
  /-- n.º 2 a)–d) elements present (based on anexos ii–iii). -/
  pcmgaContentComplete : Bool
  pcmgaMonths : Nat
  /-- n.º 1 b): breed listed in anexo i. -/
  breedInAnnexI : Bool
  approval : Date
  start : Date
  inContinentPEPACArea : Bool

/-- Source: Portaria 272/2024 [decreto] art. 6 n.º 1 a)–d), n.º 2 (vigor 1900-01-01). Animal operation
eligibility: DGAV-approved PCMGA of at most five years with the n.º 2 elements, anexo i breed, start
after approval, carried out in the PEPAC continental area. -/
def animalEligible (o : AnimalOp) : Bool :=
  o.pcmgaApprovedByDGAV && o.pcmgaContentComplete && decide (o.pcmgaMonths ≤ 60) &&
  o.breedInAnnexI && decide (o.approval < o.start) && o.inContinentPEPACArea

inductive Territory | continente | acores
  deriving DecidableEq, Repr

inductive Eixo | C | E
  deriving DecidableEq, Repr

/-- Source: Portaria 272/2024 [decreto] art. 6 n.º 4 (vigor 1900-01-01). A PCMGA with actions in both
territories needs one candidatura per territory: eixo C for the continent, eixo E for the Azores,
whatever the seat of the managing entity (the seat is not an input). -/
def eixoFor : Territory → Eixo
  | .continente => .C
  | .acores => .E

/-- Source: Portaria 272/2024 [decreto] art. 6 n.º 3 (vigor 1900-01-01). A PCMGA spanning the continent
and the Azores must identify the NUTS I, the number of actions and the budget per territory. -/
def multiTerritoryPlanOk (ts : List Territory) (identifiesNutsActionsBudget : Bool) : Bool :=
  if ts.contains .continente && ts.contains .acores then identifiesNutsActionsBudget else true

/-- Source: Portaria 272/2024 [decreto] art. 10 n.º 1–4 (vigor 1900-01-01). Non-reimbursable grant as
unit costs at the anexo iv level (parameter), capped at 1 500 000 € per candidatura. -/
def animalSupport (unitCostBase : Cents) (annexIVLevel : Rate) : Cents :=
  min (rateOf unitCostBase annexIVLevel) 150000000

/-! ## Section II — plant genetic resources (art. 13, 16, 17) -/

structure PlantOp where
  pcmgvApprovedByDGAV : Bool
  pcmgvContentComplete : Bool
  pcmgvMonths : Nat
  /-- n.º 1 b): species in the PNRGV, in an anexo v group, with the anexo v minimum counts. -/
  annexVGroupAndMinimum : Bool
  approval : Date
  start : Date
  inContinentPEPACArea : Bool

/-- Source: Portaria 272/2024 [decreto] art. 13 n.º 1 a)–d), n.º 2 (vigor 1900-01-01). Plant operation
eligibility: DGAV-approved PCMGV of at most five years, anexo v group and minimum, start after
approval, PEPAC continental area. -/
def plantEligible (o : PlantOp) : Bool :=
  o.pcmgvApprovedByDGAV && o.pcmgvContentComplete && decide (o.pcmgvMonths ≤ 60) &&
  o.annexVGroupAndMinimum && decide (o.approval < o.start) && o.inContinentPEPACArea

inductive PlantAction | conservacao | melhoramento
  deriving DecidableEq, Repr

/-- Source: Portaria 272/2024 [decreto] art. 17 n.º 3 a)–b) (vigor 2026-02-03). Support level: 100 % for
conservation, 75 % for improvement actions. -/
def plantLevel : PlantAction → Rate
  | .conservacao => 100000
  | .melhoramento => 75000

/-- Source: Portaria 272/2024 [decreto] art. 17 n.º 1, n.º 4 (vigor 2026-02-03). Annual grant per PCMGV,
capped at 200 000 € for either programme. -/
def plantSupport (a : PlantAction) (eligible : Cents) : Cents :=
  min (rateOf eligible (plantLevel a)) 20000000

/-! ## Section III — forest genetic resources (art. 21, 22, 24, 25) -/

structure ForestOp where
  inLineWithPROGEN : Bool
  planInAnnexVII : Bool
  speciesInPROGEN : Bool
  /-- execution at the date of submission -/
  physicalExec : Rate
  financialExec : Rate
  inContinent : Bool
  pcmgfMonths : Nat
  pcmgfContentComplete : Bool
  /-- n.º 3: actions already approved under other support (e.g. SANCO). -/
  approvedElsewhere : Bool
  /-- n.º 4: incompatible with existing commitments under A.1.1 … D.2.5 or an OTE. -/
  incompatibleCommitments : Bool

/-- Source: Portaria 272/2024 [decreto] art. 21 n.º 1 a)–d), n.ºs 2–4 (vigor 2026-09-09). Forest
operation eligibility: PROGEN, anexo vii plan, PROGEN species, not concluded per art. 3 n.º 1 c) at
submission, continental territory, PCMGF ≤ five years, not funded elsewhere, not incompatible. -/
def forestEligible (o : ForestOp) : Bool :=
  o.inLineWithPROGEN && o.planInAnnexVII && o.speciesInPROGEN &&
  notConcluded o.physicalExec o.financialExec && o.inContinent &&
  decide (o.pcmgfMonths ≤ 60) && o.pcmgfContentComplete &&
  !o.approvedElsewhere && !o.incompatibleCommitments

/-- Source: Portaria 272/2024 [decreto] art. 22 n.º 2 (vigor 2026-09-09). Temporal eligibility: the
aviso start date may not precede 2023-01-01, the expense must not precede it, and the operation must be
"not concluded" per art. 3 n.º 1 c). -/
def expenseTimeEligible (avisoStart expense : Date) (physical financial : Rate) : Bool :=
  decide ((⟨2023, 1, 1⟩ : Date) ≤ avisoStart) && decide (avisoStart ≤ expense) &&
  notConcluded physical financial

/-- Source: Portaria 272/2024 [decreto] art. 22 n.º 3 (vigor 2026-09-09). An expense made before
submission is eligible only if it is time-eligible and presented in the first payment request,
submitted within 60 (calendar) days of the signature of the termo de aceitação. -/
def preSubmissionExpenseEligible (avisoStart expense submission signature request : Date)
    (physical financial : Rate) (inFirstRequest : Bool) : Bool :=
  if expense < submission then
    expenseTimeEligible avisoStart expense physical financial && inFirstRequest &&
      decide (request ≤ signature.addDays 60)
  else expenseTimeEligible avisoStart expense physical financial

/-- Source: Portaria 272/2024 [decreto] art. 25 n.º 1–4 (vigor 2026-09-09). Annual grant at 100 % of
eligible costs (reimbursement or unit costs), capped at 100 000 € per PCMGF, 150 000 € for the
pinheiro-bravo PCMGF. -/
def forestSupport (pinheiroBravo : Bool) (eligible : Cents) : Cents :=
  min eligible (if pinheiroBravo then 15000000 else 10000000)

/-! ## Obligations (art. 9, 16, 24) -/

/-- Source: Portaria 272/2024 [decreto] art. 9 n.º 1 d) (vigor 2026-09-09); art. 16 n.º 1 d)
(vigor 2026-09-09); art. 24 n.º 1 d) (vigor 2026-09-09). Documents are kept three years from the
closure reference date, or longer if national or State-aid law sets a longer period. -/
def retentionEnd (closureRef : Date) (otherLegalYears : Nat) : Date :=
  addMonths closureRef (12 * max 3 otherLegalYears)

/-- The later of two dates. -/
def later (a b : Date) : Date := if a ≤ b then b else a

/-- Source: Portaria 272/2024 [decreto] art. 16 n.º 2 a) (vigor 2026-09-09). Collections are kept five
years from acceptance of the support, or until conclusion of the operation if that is later. -/
def collectionKeepUntil (acceptance conclusion : Date) : Date :=
  later (addMonths acceptance 60) conclusion

/-- Disposal of a collection before `collectionKeepUntil` without prior authorisation is a breach. -/
def collectionBreach (acceptance conclusion disposal : Date) (authorised : Bool) : Bool :=
  decide (disposal < collectionKeepUntil acceptance conclusion) && !authorised

/-- Source: Portaria 272/2024 [decreto] art. 24 n.º 2 b) (vigor 2026-09-09). Funded trial plantations may
not be leased or sold for five years from the final payment without prior authorisation. -/
def plantationBreach (finalPayment disposal : Date) (authorised : Bool) : Bool :=
  decide (disposal < addMonths finalPayment 60) && !authorised

/-- Source: Portaria 272/2024 [decreto] art. 16 n.º 2 c), n.º 4 (vigor 2026-09-09); art. 24 n.º 2 d),
n.º 4 (vigor 2026-09-09). The annual progress report on the actions of year `y` is due on 31 January of
`y + 1`, unless the managing authority extends the deadline. -/
def annualReportTimely (y : Nat) (submitted : Date) (extendedTo : Option Date) : Bool :=
  decide (submitted ≤ later ⟨y + 1, 1, 31⟩ (extendedTo.getD ⟨y + 1, 1, 31⟩))

/-- Source: Portaria 272/2024 [decreto] art. 16 n.º 2 c) (vigor 2026-09-09); art. 24 n.º 2 d)
(vigor 2026-09-09). Validation and communication of the report on year `y` by 30 April of `y + 1`. -/
def reportValidationDue (y : Nat) : Date := ⟨y + 1, 4, 30⟩

inductive Party | beneficiary | partnershipManager
  deriving DecidableEq, Repr

/-- Source: Portaria 272/2024 [decreto] art. 16 n.º 3 (vigor 2026-09-09); art. 24 n.º 3
(vigor 2026-09-09). In partnership candidaturas the annual and final reports are assured by the
partnership manager. -/
def reportResponsible (partnership : Bool) : Party :=
  if partnership then .partnershipManager else .beneficiary

/-- Source: Portaria 272/2024 [decreto] art. 9 n.ºs 5–6 (vigor 2026-09-09); art. 16 n.ºs 5–6
(vigor 2026-09-09); art. 24 n.ºs 5–6 (vigor 2026-09-09). Ground (not automatic) for revoking the
approval: no final report, or last payment request outside art. 32 n.º 4 (unless extended, n.º 5). -/
def revocationGround (finalReportMissing lastRequestLate : Bool) : Bool :=
  finalReportMissing || lastRequestLate

/-! ## Procedure (art. 28, 29, 32, 33) -/

/-- Source: Portaria 272/2024 [decreto] art. 28 n.º 3 (vigor 1900-01-01). Opinion within 45 dias úteis
of the application deadline (days as `Date.toDays`). -/
def opinionDeadline (C : Cal) (appDeadline : Nat) : Nat := addC C.biz appDeadline 45

/-- Source: Portaria 272/2024 [decreto] art. 28 n.º 6 (vigor 1900-01-01). Decision within 60 dias úteis
of the application deadline. -/
def decisionDeadline (C : Cal) (appDeadline : Nat) : Nat := addC C.biz appDeadline 60

/-- Source: Portaria 272/2024 [decreto] art. 28 n.º 6 (vigor 1900-01-01). Communication within 5 dias
úteis of the decision. -/
def communicationDeadline (C : Cal) (decision : Nat) : Nat := addC C.biz decision 5

/-- Source: Portaria 272/2024 [decreto] art. 29 n.º 2 (vigor 1900-01-01). The approval lapses if the
termo de aceitação is not submitted within 30 dias úteis of notification, unless a justified reason
not attributable to the beneficiary is accepted. -/
def approvalLapses (C : Cal) (notification submission : Nat) (justified : Bool) : Bool :=
  decide (addC C.biz notification 30 < submission) && !justified

/-- Source: Portaria 272/2024 [decreto] art. 32 n.º 2 (vigor 1900-01-01). An advance of at most 50 % of
the approved public expenditure, against a guarantee of 100 % of the advance. -/
def advanceAllowed (approvedPublic advance guarantee : Cents) : Bool :=
  decide (0 ≤ advance) && decide (2 * advance ≤ approvedPublic) && decide (advance ≤ guarantee)

/-- Source: Portaria 272/2024 [decreto] art. 32 n.º 3 (vigor 1900-01-01). Proportional regularisation:
each payment request for `claimed` out of `approvedPublic` offsets the same share of the advance. -/
def advanceOffset (advance approvedPublic claimed : Cents) : Cents :=
  if approvedPublic = 0 then 0 else advance * claimed / approvedPublic

/-- The same day six months earlier, clamped to the end of the month. -/
def sixMonthsBefore (t : Date) : Date :=
  let y := if t.m > 6 then t.y else t.y - 1
  let m := if t.m > 6 then t.m - 6 else t.m + 6
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 272/2024 [decreto] art. 32 n.ºs 4, 5, 7 (vigor 1900-01-01). Last payment request:
within 90 consecutive days of conclusion (extendable by IFAP, n.º 5); in the calendar year of PEPAC
closure also no later than six months before the closure date (not extendable). -/
def lastRequestTimely (conclusion submission closure : Date) (extendedTo : Option Date) : Bool :=
  decide (submission ≤ later (conclusion.addDays 90) (extendedTo.getD (conclusion.addDays 90))) &&
  (submission.y != closure.y || decide (submission ≤ sixMonthsBefore closure))

/-- Source: Portaria 272/2024 [decreto] art. 33 n.º 1 (vigor 1900-01-01). IFAP opinion on a payment
request within 45 dias úteis of its submission. -/
def paymentOpinionDeadline (C : Cal) (submission : Nat) : Nat := addC C.biz submission 45

/-- Source: Portaria 272/2024 [decreto] art. 33 n.ºs 5–6 (vigor 1900-01-01). A payment request is
validated only if the annual reports are approved; the last one also needs the final report. -/
def paymentValidatable (isLast annualApproved finalApproved : Bool) : Bool :=
  annualApproved && (!isLast || finalApproved)

/-! ## art. 36 — reductions -/

/-- Source: Portaria 272/2024 [decreto] art. 36 n.ºs 3–4 (vigor 1900-01-01). If declared exceeds
validated by more than 10 % (of the validated amount, main reading), pay the validated amount minus the
difference again, never below 0; otherwise the validated amount. -/
def payable (declared validated : Cents) : Cents :=
  if 10 * (declared - validated) > validated then max 0 (validated - (declared - validated))
  else validated

/-- art. 36 n.º 3 with the 10 % measured on the declared amount (alternative reading). -/
def payableDeclBase (declared validated : Cents) : Cents :=
  if 10 * (declared - validated) > declared then max 0 (validated - (declared - validated))
  else validated

/-- Source: Portaria 272/2024 [decreto] art. 36 n.ºs 2, 4 (vigor 1900-01-01). The anexo viii reductions
and the n.º 3 reductions together never exceed the whole support. -/
def afterAllReductions (support : Cents) (reductions : List Cents) : Cents :=
  max 0 (support - reductions.foldl (· + ·) 0)

/-! ## Theorems -/

/-- Finding (depends on the reading): if one execution ≤ 50 % is enough, a 100 % physically executed
(materially concluded) operation with 50 % financial execution is "não concluída materialmente" and
passes art. 21. If both must be ≤ 50 %, it does not pass. -/
theorem materially_concluded_but_eligible :
    forestEligible ⟨true, true, true, 100000, 50000, true, 60, true, false, false⟩ = true ∧
    notConcludedBoth 100000 50000 = false := by decide

/-- The inclusive and conjunctive readings of art. 3 n.º 1 c) differ exactly when one execution is
≤ 50 % and the other above. -/
theorem conclusion_readings_differ (p f : Rate) :
    notConcluded p f ≠ notConcludedBoth p f ↔ ((p ≤ 50000) ≠ (f ≤ 50000)) := by
  unfold notConcluded notConcludedBoth Rate at *
  by_cases hp : p ≤ 50000 <;> by_cases hf : f ≤ 50000 <;> simp [hp, hf]

/-- art. 17: the cap binds for conservation from 200 000 € of eligible cost, for improvement only from
266 666,67 €. -/
theorem plant_cap_thresholds (e : Cents) :
    (plantSupport .conservacao e = 20000000 ↔ 20000000 ≤ e) ∧
    (plantSupport .melhoramento e = 20000000 ↔ 26666667 ≤ e) := by
  simp only [plantSupport, rateOf, plantLevel, Cents] at *
  constructor <;> constructor <;> intro h <;> omega

/-- art. 28: for every calendar the opinion deadline precedes the decision deadline, and the
communication of a decision taken on the last day falls on the 65th dia útil. -/
theorem decision_timeline (C : Cal) (d : Nat) :
    opinionDeadline C d < decisionDeadline C d ∧
    communicationDeadline C (decisionDeadline C d) = addC C.biz d 65 := by
  refine ⟨addC_strict _ _ (by decide), ?_⟩
  unfold communicationDeadline decisionDeadline
  rw [← addC_add]

/-- art. 32 n.º 7: if the operation is concluded later than six months before closure, a last request
in the closing year is never timely, whatever extension IFAP grants under n.º 5. -/
theorem closing_year_bars_late_conclusion (conclusion submission closure : Date)
    (ext : Option Date) (h1 : sixMonthsBefore closure < conclusion) (h2 : conclusion ≤ submission)
    (hy : submission.y = closure.y) :
    lastRequestTimely conclusion submission closure ext = false := by
  have hk : (sixMonthsBefore closure).key < submission.key := Nat.lt_of_lt_of_le h1 h2
  have hn : ¬ submission ≤ sixMonthsBefore closure := fun h => Nat.lt_irrefl _ (Nat.lt_of_le_of_lt h hk)
  simp [lastRequestTimely, hy, hn]

/-- art. 32 n.º 7 read by calendar year: closure 31 March 2030; a request on 1 Dec 2029 (four months
before closure) is timely, one on 2 Jan 2030 is not, for an operation concluded 1 Nov 2029. -/
theorem closing_year_rule_by_calendar_year :
    lastRequestTimely ⟨2029, 11, 1⟩ ⟨2029, 12, 1⟩ ⟨2030, 3, 31⟩ none = true ∧
    lastRequestTimely ⟨2029, 11, 1⟩ ⟨2030, 1, 2⟩ ⟨2030, 3, 31⟩ none = false ∧
    sixMonthsBefore ⟨2030, 3, 31⟩ = ⟨2029, 9, 30⟩ := by decide

/-- art. 36 cliff: a difference of exactly 10 % (floored) costs nothing; one cent more removes the
difference a second time. -/
theorem reduction_cliff (v : Cents) (hv : 0 < v) :
    payable (v + v / 10) v = v ∧ payable (v + v / 10 + 1) v = v - v / 10 - 1 := by
  unfold payable Cents at *
  constructor
  · rw [if_neg (by omega)]
  · rw [if_pos (by omega)]; omega

/-- art. 36: declaring more never increases the payment. -/
theorem declaring_more_never_helps (d d' v : Cents) (hv : 0 ≤ v) (h : d ≤ d') :
    payable d' v ≤ payable d v := by
  unfold payable Cents at *
  split <;> split <;> omega

/-- art. 36: the payment never exceeds the validated amount and is never negative. -/
theorem payable_bounds (d v : Cents) (hv : 0 ≤ v) : 0 ≤ payable d v ∧ payable d v ≤ v := by
  unfold payable Cents at *
  split <;> omega

/-- art. 36: the two readings of the 10 % base differ (declared 111 €, validated 100 €). -/
theorem reduction_base_readings_differ :
    payable 11100 10000 = 8900 ∧ payableDeclBase 11100 10000 = 10000 := by decide

end Law.Acts.Portaria_272_2024.P007
