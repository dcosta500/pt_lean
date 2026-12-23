import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 265/2026 (forestry aid under the PEPAC, intervention C.3.2), batch 007

## Articles formalized ([decreto])
* art. 3 — definitions with a decidable test: «áreas contíguas» (c: confining, or separated by an element
  ≤ 20 m wide) and «povoamento florestal» (u: cover ≥ 10 %, mature height > 5 m, area ≥ 0,50 ha, mean width
  ≥ 20 m). The other definitions are classificatory or point to other acts (no computation).
* art. 4 — operations of relevant territorial scale: ≥ 750 ha (n.º 1); ≥ 100 ha of special areas or holders
  (n.º 2); local administration with PMDFCI/PME consonance and, for biotic agents, ≥ 100 ha (n.º 3);
  infrastructure-only investments excluded from the area (n.º 4).
* art. 10 — eligibility of operations (biotic / abiotic): contiguous area ≥ 0,50 ha net of infrastructure-only
  areas (n.ºs 1 i), 2), total investment ≥ 5 000 € (ii), judgment conditions iii)–v), PGF condition vi) with
  the n.ºs 3–4 timing (approved at submission, or requested and approved within the art. 17 n.º 3 analysis
  period), no double funding vii).
* art. 12 — complementary expenses (n.º 2), proportional reduction to the annex limits (n.º 3), expense date
  window (n.º 4: after submission; points 17, 18, 35, 36 of anexo I up to six months before), exclusions
  n.ºs 5–6.
* art. 14 — cumulation caps 3 M€ / 1,5 M€ excluding typologies C.3.2.4/7/8 and proportional reduction
  (n.ºs 5–6), single-beneficiary test at 50 % (n.º 7), progressive reduction of the aid level by 10 / 20 p.p.
  above 250 k€ / 500 k€ for private beneficiaries outside the listed entities (n.ºs 9–10).
* art. 17 — 45 business days for the parecer, 60 for the decision (from the data-limite), 5 to communicate it;
  missing documents ground non-approval (n.º 2); prior hearing (n.º 5).
* art. 18 — 30 business days to accept, from notification, under pain of caducity unless justified.
* art. 19 — decidable obligations: start / non-interruption proven by a non-advance payment request (n.º 2 a),
  f), with the n.º 6 unit-cost alternative), 3-year document conservation or a longer legal period (n.º 1 d)),
  5-year ban on leasing / selling without authorisation (n.º 2 e)) and 5-year holding (g)), 90-day
  interruption limit (f)), 3-business-day notice (h)), extension (n.º 4) and revocation grounds (n.ºs 5, 7).
* art. 20 — 6 months to start, 24 to finish (48 for biotic investments defined in OT), from acceptance.
* art. 22 — accepted payment methods (n.º 3, n.º 11), advance ≤ 50 % with a 100 % guarantee (n.º 4), each
  request ≥ 10 % of the approved public expenditure (n.º 6), 90-day intercalary cadence (n.º 7), final request
  within 90 days of conclusion (n.ºs 8–9) and, in the closing year, six months before closing (n.º 12).
* art. 23 — 45 business days for the parecer on a payment request; missing elements ground non-approval.
* art. 26 — n.º 3 reduction when the declared amount exceeds the validated one by more than 10 %, with the
  n.º 4 cap (total reductions never exceed recovery of the whole aid).

## Modelling choices and readings
* Areas in m² (`Nat`; 1 ha = 10 000 m²), lengths in cm, money in cents, rates in milli-percent (`Rate`).
* "dias úteis" use `Law.Prazos.Cal.biz` counted with `addC` (start day excluded) on `Date.toDays` day numbers;
  the calendar is a parameter (`Law.Prazos.pt` is the national one). "dias seguidos" add calendar days.
  Months use `Law.Prazos.addMonths`; six months *before* a date use the local `subMonths` (same day, clipped to
  the month's last day). No weekend rolling is stated, none is applied.
* Art. 4 n.º 2 "numa área igual ou superior a 100 hectares" is read on the special part of the operation (areas
  in regime florestal, AIGP, ZIF, or held by the listed entities), not on the whole operation.
* Art. 12 n.º 4 "após a data de submissão" is read strictly (expense date > submission date); the excepted
  points may be incurred from six months before submission onwards.
* Art. 12 n.º 2 "em conjunto com, pelo menos, outra despesa elegível": the literal reading lets two
  complementary expenses support each other (`complementaryOkLiteral`); the stricter reading needs a
  non-complementary one (`complementaryOkStrict`). `art12_complementary_readings_differ`. The annex (not in
  this batch) says which expenses go together; noted, not a finding.
* Proportional reductions (art. 12 n.º 3, art. 14 n.º 6) scale each item by cap / total; the text gives no
  rounding, we floor (`propReduce`).
* Art. 14 n.ºs 9–10: the aid amount is the sum, per tier, of the tier's investment times its level (n.º 10
  "de forma progressiva aos valores correspondentes a cada escalão"); the weighted average level is that
  amount divided by the investment. Levels saturate at 0 (Nat subtraction) if the anexo II level were below
  20 p.p. The anexo II base level is a parameter. Read alone, n.º 9 would apply the reduced level to the whole
  investment, with a cliff (`art14_flat_reading_cliff`); n.º 10 removes it (`art14_progressive_mono`).
* Art. 26 n.º 3: the "10 %" is read relative to the validated amount (as in the EU practice the article
  refers to); relative to the declared amount the trigger differs (`art26_base_readings_differ`). Amounts are
  in support terms; the additional reduction equals the difference; the n.º 4 cap floors the payment at 0.
* Judgment conditions ("coerência técnica", "consonância", "devidamente justificados", "motivo justificado")
  are `Bool` inputs. Revocation in art. 19 n.ºs 5 and 7 is a *ground* ("suscetível de determinar"), not an
  automatic effect.

## Notes (not findings)
* Art. 4 n.º 3 b) imposes the 100 ha floor only "no caso da prevenção e controlo de agentes bióticos nocivos":
  an abiotic operation of local administration qualifies with any area if in consonance with the PMDFCI/PME
  (`art4_local_abiotic_no_floor`), while a private one needs 750 ha. Condition a) (consonance with "a
  totalidade da área" of the plan) bounds this in practice; read as deliberate.
* Art. 22 n.º 6 (each request ≥ 10 %) has no exception for the last request: once less than 10 % of the
  approved public expenditure remains, no compliant request can claim it (`art22_residual_unclaimable`), and
  non-advance requests are at most 10 (`art22_at_most_ten_requests`), while n.º 7 and art. 19 n.º 2 f) demand a
  request at least every 90 days. The beneficiary can plan the requests, so noted only.
* Art. 22 n.º 3 speaks of a "conta bancária específica afeta à operação", art. 19 n.º 2 c) of a "conta
  bancária única, ainda que não exclusiva": wording tension, no decidable conflict.
* Art. 14 n.º 7 (≥ 50 % holdings, or a common ≥ 50 % personal substrate) is not transitive across chains of
  entities; applied pairwise as written.
* Art. 14: the list of entities exempt from the n.º 9 reduction includes OPF, the higher n.º 5 a) cap does not;
  different purposes, no conflict.
* Art. 10 n.º 4 cites "n.º 3 do artigo 17.º", which is indeed the 45-business-day parecer period (consistent).

## Findings
None.

## Left out
Art. 3 definitions that are purely classificatory or refer to other acts; art. 12 n.º 1 and art. 14 n.º 8 /
art. 26 n.º 2 (anexos I–III, not in this batch); art. 14 n.ºs 1–4 (form of aid fixed by the avisos); art. 19
obligations without a decidable condition (n.º 1 a)–c), e)–j), n.º 2 b)–d), n.º 3); art. 22 n.º 5 (advance
regularisation "de forma proporcional", base not stated); art. 23 n.ºs 3–5.
-/

namespace Law.Acts.Portaria_265_2026.P007

open Law Law.Prazos

/-! ## Art. 3 — definitions -/

/-- Source: Portaria 265/2026 [decreto] art. 3 n.º 1 c) (vigor 1900-01-01). «Áreas contíguas»: confining, or
separated by a natural or artificial element (path, road, water line) of width ≤ 20 m (2 000 cm). -/
def contiguous (confining : Bool) (separatorWidthCm : Nat) : Bool :=
  confining || decide (separatorWidthCm ≤ 2000)

/-- Source: Portaria 265/2026 [decreto] art. 3 n.º 1 u) (vigor 1900-01-01). «Povoamento florestal»: cover
≥ 10 % (milli-percent), height > 5 m at maturity (cm), area ≥ 0,50 ha (m²), mean width ≥ 20 m (cm); young
stands count through their mature height. -/
def isPovoamento (cover : Rate) (matureHeightCm areaM2 meanWidthCm : Nat) : Bool :=
  decide (10000 ≤ cover) && decide (500 < matureHeightCm) && decide (5000 ≤ areaM2) &&
    decide (2000 ≤ meanWidthCm)

/-! ## Art. 4 — operations of relevant territorial scale -/

/-- Inputs for art. 4. Areas in m². `specialAreaM2`: part of the operation in regime florestal, AIGP or ZIF,
or held by central administration, baldio managers, EGF or UGF. `localAreaM2`: part presented by local
administration or intermunicipal associations. `infraOnly*`: the corresponding areas of investments that are
exclusively infrastructure (n.º 4). -/
structure ScaleInput where
  totalAreaM2 : Nat
  infraOnlyTotalM2 : Nat
  specialAreaM2 : Nat
  infraOnlySpecialM2 : Nat
  localAreaM2 : Nat
  infraOnlyLocalM2 : Nat
  localInConsonance : Bool   -- n.º 3 a): consonance with the whole area of PMDFCI / PME / equivalent
  biotic : Bool              -- prevention and control of harmful biotic agents

/-- Source: Portaria 265/2026 [decreto] art. 4 n.ºs 1-4 (vigor 1900-01-01). Relevant territorial scale:
≥ 750 ha (n.º 1); or ≥ 100 ha of special areas/holders (n.º 2); or local-administration areas in consonance
with the PMDFCI/PME, with ≥ 100 ha when biotic (n.º 3); areas of infrastructure-only investments not counted
(n.º 4). -/
def relevantScale (i : ScaleInput) : Bool :=
  decide (7500000 ≤ i.totalAreaM2 - i.infraOnlyTotalM2) ||
  decide (1000000 ≤ i.specialAreaM2 - i.infraOnlySpecialM2) ||
  (decide (0 < i.localAreaM2 - i.infraOnlyLocalM2) && i.localInConsonance &&
    (!i.biotic || decide (1000000 ≤ i.localAreaM2 - i.infraOnlyLocalM2)))

/-- Art. 4 n.º 3: an abiotic local-administration operation of 1 ha in consonance with the PMDFCI qualifies;
the same 1 ha without the local part does not. -/
theorem art4_local_abiotic_no_floor :
    relevantScale ⟨10000, 0, 0, 0, 10000, 0, true, false⟩ = true ∧
    relevantScale ⟨10000, 0, 0, 0, 0, 0, false, false⟩ = false ∧
    relevantScale ⟨10000, 0, 0, 0, 10000, 0, true, true⟩ = false := by decide

/-- Art. 4 n.º 4: infrastructure-only areas can take an operation below the 750 ha threshold. -/
theorem art4_infra_excluded :
    relevantScale ⟨7500000, 1, 0, 0, 0, 0, false, false⟩ = false ∧
    relevantScale ⟨7500000, 0, 0, 0, 0, 0, false, false⟩ = true := by decide

/-! ## Art. 10 — eligibility of operations -/

inductive Agent | biotic | abiotic
  deriving DecidableEq, Repr

/-- Inputs for art. 10. Days are `Date.toDays` numbers. -/
structure EligInput where
  agent : Agent
  contiguousAreaM2 : Nat       -- contiguous area to intervene
  infraOnlyAreaM2 : Nat        -- of which infrastructure-only investments (n.º 2)
  totalInvestment : Cents
  technicalCoherence : Bool    -- iii)
  riskOrHazard : Bool          -- a) iv) risk recognised and published / b) iv) hazard «Alta» or «Muito alta»
  orientations : Bool          -- v) POSF / PMDFCI / PME consonance
  pgfRequired : Bool           -- vi) PGF compulsory under DL 16/2009
  pgfApprovalDay : Option Nat  -- day the PGF was approved by the ICNF (if ever)
  pgfRequestedBySubmission : Bool
  submissionDay : Nat
  dataLimiteDay : Nat          -- data-limite of the call (start of the art. 17 n.º 3 period)
  pendingOrFundedElsewhere : Bool
  withdrew : Bool              -- vii) desistência presented

/-- Source: Portaria 265/2026 [decreto] art. 17 n.º 3 (vigor 1900-01-01). Parecer on the application within
45 business days from the data-limite for submission. -/
def parecerDeadline (C : Cal) (dataLimite : Nat) : Nat := addC C.biz dataLimite 45

/-- Source: Portaria 265/2026 [decreto] art. 10 n.ºs 1 vi), 3, 4 (vigor 1900-01-01). PGF condition: met if not
compulsory; else approved by the submission date, or requested by then and approved within the art. 17 n.º 3
analysis period. -/
def pgfOk (C : Cal) (i : EligInput) : Bool :=
  !i.pgfRequired ||
  match i.pgfApprovalDay with
  | none => false
  | some a => decide (a ≤ i.submissionDay) ||
      (i.pgfRequestedBySubmission && decide (a ≤ parecerDeadline C i.dataLimiteDay))

/-- Source: Portaria 265/2026 [decreto] art. 10 n.ºs 1-2 (vigor 1900-01-01). Eligibility of the operation: same
seven conditions for biotic and abiotic agents (only iv) and v) change in content): contiguous area net of
infrastructure-only areas ≥ 0,50 ha, total investment ≥ 5 000 €, coherence, risk / hazard, orientations, PGF,
no pending or other EU funding unless withdrawn. -/
def operationEligible (C : Cal) (i : EligInput) : Bool :=
  decide (5000 ≤ i.contiguousAreaM2 - i.infraOnlyAreaM2) &&
  decide (500000 ≤ i.totalInvestment) &&
  i.technicalCoherence && i.riskOrHazard && i.orientations && pgfOk C i &&
  (!i.pendingOrFundedElsewhere || i.withdrew)

/-- Art. 10 n.º 4: a PGF approved after submission but within the parecer period still counts, if it was
requested before submission; requested late, it does not. -/
theorem art10_pgf_late_approval (C : Cal) (i : EligInput) (h : i.pgfRequired = true)
    (hs : i.submissionDay < a) (hp : a ≤ parecerDeadline C i.dataLimiteDay)
    (ha : i.pgfApprovalDay = some a) :
    pgfOk C i = i.pgfRequestedBySubmission := by
  unfold pgfOk; rw [h, ha]
  cases i.pgfRequestedBySubmission <;> simp <;> omega

/-! ## Art. 12 — eligible expenses -/

/-- Six months before a date (same day, clipped to the last day of the month). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 265/2026 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Expenses are eligible after the
submission date; those of points 17, 18, 35 and 36 of anexo I also from six months before it. -/
def expenseDateOk (annexPoint : Nat) (expense submission : Date) : Bool :=
  if annexPoint ∈ [17, 18, 35, 36] then decide (subMonths submission 6 ≤ expense)
  else decide (submission < expense)

example : expenseDateOk 17 ⟨2026, 1, 15⟩ ⟨2026, 7, 15⟩ = true := by decide
example : expenseDateOk 17 ⟨2026, 1, 14⟩ ⟨2026, 7, 15⟩ = false := by decide
example : expenseDateOk 1 ⟨2026, 7, 15⟩ ⟨2026, 7, 15⟩ = false := by decide

/-- Source: Portaria 265/2026 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Complementary expense, literal
reading: needs at least one *other* eligible expense at the same investment location. `loc` lists the
eligible expenses at the location (true = complementary), including this one. -/
def complementaryOkLiteral (loc : List Bool) : Bool := decide (2 ≤ loc.length)

/-- Art. 12 n.º 2, stricter reading: the other expense must itself be non-complementary. -/
def complementaryOkStrict (loc : List Bool) : Bool := loc.any (fun c => !c)

theorem art12_complementary_readings_differ :
    complementaryOkLiteral [true, true] = true ∧ complementaryOkStrict [true, true] = false := by decide

/-- Source: Portaria 265/2026 [decreto] art. 12 n.ºs 5-6 (vigor 1900-01-01). Exclusions: incompatible with
existing PEPAC commitments; or a similar operation approved / commitments in force for the same area under
rural development programmes, except prevention operations provided for in OT. -/
def notExcluded (incompatiblePEPAC similarOrCommitments preventionInOT : Bool) : Bool :=
  !incompatiblePEPAC && (!similarOrCommitments || preventionInOT)

/-- Source: Portaria 265/2026 [decreto] art. 12 n.º 3 (vigor 1900-01-01) and art. 14 n.º 6 (vigor 1900-01-01).
Proportional reduction of an item when the validated total exceeds the limit (floored). -/
def propReduce (item total cap : Nat) : Nat :=
  if total ≤ cap then item else item * cap / total

theorem propReduce_le (item total cap : Nat) : propReduce item total cap ≤ item := by
  unfold propReduce; split
  · exact Nat.le_refl _
  · rename_i h
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm total item]
    exact Nat.mul_le_mul_left _ (by omega)

/-- The reduced item never exceeds its exact share item · cap / total. -/
theorem propReduce_share (item total cap : Nat) (h : cap < total) :
    propReduce item total cap * total ≤ item * cap := by
  unfold propReduce; rw [if_neg (by omega)]; exact Nat.div_mul_le_self _ _

/-! ## Art. 14 — cumulation, single beneficiary, progressive reduction -/

/-- Beneficiary class for the cumulation caps of n.º 5. -/
inductive CapClass
  | collective  -- ZIF, AIGP, grupo/agrupamento de baldios, EGF, UGF, Mata Nacional e Perímetro Florestal
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 265/2026 [decreto] art. 14 n.º 5 a)-b) (vigor 1900-01-01). Cumulation cap of eligible
investment: 3 000 000 € (collective) / 1 500 000 € (others), in cents. -/
def cumulationCap : CapClass → Nat
  | .collective => 300000000
  | .other => 150000000

/-- Typologies of intervention C.3.2 (only the three excluded ones are named). -/
inductive Typology | c324 | c327 | c328 | otherC32
  deriving DecidableEq, Repr

/-- Source: Portaria 265/2026 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Accumulated eligible investment for
the caps: C.3.2.4, C.3.2.7 and C.3.2.8 are not counted. -/
def countedInvestment : List (Typology × Nat) → Nat
  | [] => 0
  | (t, v) :: r => (if t = .otherC32 then v else 0) + countedInvestment r

/-- Source: Portaria 265/2026 [decreto] art. 14 n.ºs 5-6 (vigor 1900-01-01). Each counted item after the
proportional reduction to the cap; excluded typologies untouched. -/
def cappedItem (cls : CapClass) (all : List (Typology × Nat)) (t : Typology) (v : Nat) : Nat :=
  if t = .otherC32 then propReduce v (countedInvestment all) (cumulationCap cls) else v

/-- Source: Portaria 265/2026 [decreto] art. 14 n.º 7 (vigor 1900-01-01). One single beneficiary: either
holds, directly or indirectly, ≥ 50 % of the other's capital, or both are held ≥ 50 % by the same personal
substrate (milli-percent). -/
def singleBeneficiary (aInB bInA commonInA commonInB : Rate) : Bool :=
  decide (50000 ≤ aInB) || decide (50000 ≤ bInA) ||
    (decide (50000 ≤ commonInA) && decide (50000 ≤ commonInB))

/-- Beneficiary kind for n.º 9. -/
inductive BenKind
  | privatePerson     -- natural person or private legal person not listed below
  | listedEntity      -- entidade gestora de ZIF / AIGP, baldio, grupo de baldios, EGF, UGF, OPF
  | publicEntity
  deriving DecidableEq, Repr

/-- Source: Portaria 265/2026 [decreto] art. 14 n.ºs 9-10 (vigor 1900-01-01). Aid amount (cents × milli-percent)
for eligible investment `inv` (cents) at base level `L` (anexo II, milli-percent): for private beneficiaries the
part up to 250 000 € keeps `L`, the part in ]250 000, 500 000] gets `L − 10 p.p.`, the part above 500 000 €
`L − 20 p.p.`, applied progressively per tier; others keep `L` throughout. -/
def aidAmount (k : BenKind) (L inv : Nat) : Nat :=
  if k = .privatePerson then
    min inv 25000000 * L + min (inv - 25000000) 25000000 * (L - 10000) + (inv - 50000000) * (L - 20000)
  else inv * L

/-- Art. 14 n.º 9 read alone (without n.º 10): the reduced level applied to the whole investment. -/
def aidAmountFlat (L inv : Nat) : Nat :=
  if inv ≤ 25000000 then inv * L
  else if inv ≤ 50000000 then inv * (L - 10000) else inv * (L - 20000)

/-- With n.º 10, more eligible investment never yields less aid, for every base level. -/
theorem art14_progressive_mono (k : BenKind) (L : Nat) {i j : Nat} (h : i ≤ j) :
    aidAmount k L i ≤ aidAmount k L j := by
  unfold aidAmount; split
  · have h1 : min i 25000000 ≤ min j 25000000 := by omega
    have h2 : min (i - 25000000) 25000000 ≤ min (j - 25000000) 25000000 := by omega
    have h3 : i - 50000000 ≤ j - 50000000 := by omega
    exact Nat.add_le_add (Nat.add_le_add (Nat.mul_le_mul_right _ h1) (Nat.mul_le_mul_right _ h2))
      (Nat.mul_le_mul_right _ h3)
  · exact Nat.mul_le_mul_right _ h

/-- Progressive and flat readings agree up to 250 000 €. -/
theorem art14_readings_agree_low (L inv : Nat) (h : inv ≤ 25000000) :
    aidAmount .privatePerson L inv = aidAmountFlat L inv := by
  unfold aidAmount aidAmountFlat
  simp only [if_pos h, if_true]
  rw [show min inv 25000000 = inv by omega, show inv - 25000000 = 0 by omega,
    show inv - 50000000 = 0 by omega]
  simp

/-- Without n.º 10 there would be a cliff: at a 50 % base level, one more cent above 250 000 € loses
25 000 € of aid; with n.º 10 the aid grows. -/
theorem art14_flat_reading_cliff :
    aidAmountFlat 50000 25000001 < aidAmountFlat 50000 25000000 ∧
    aidAmount .privatePerson 50000 25000000 < aidAmount .privatePerson 50000 25000001 := by decide

/-! ## Art. 17 — analysis and decision of applications -/

/-- Source: Portaria 265/2026 [decreto] art. 17 n.º 6 (vigor 1900-01-01). Decision within 60 business days from
the data-limite; communication within 5 business days of the decision. -/
def decisionDeadline (C : Cal) (dataLimite : Nat) : Nat := addC C.biz dataLimite 60
def communicationDeadline (C : Cal) (decisionDay : Nat) : Nat := addC C.biz decisionDay 5

/-- Source: Portaria 265/2026 [decreto] art. 17 n.ºs 2, 5, 6 (vigor 1900-01-01). A decision is regular if it
follows the prior hearing, is taken on time and communicated on time; missing requested documents (n.º 2)
ground non-approval. -/
def decisionRegular (C : Cal) (dataLimite decisionDay commDay : Nat) (heard : Bool) : Bool :=
  heard && decide (decisionDay ≤ decisionDeadline C dataLimite) &&
    decide (commDay ≤ communicationDeadline C decisionDay)
def groundForNonApproval (documentsRequested delivered : Bool) : Bool := documentsRequested && !delivered

/-- The parecer deadline always precedes the decision deadline, for every calendar. -/
theorem art17_parecer_before_decision (C : Cal) (s : Nat) :
    parecerDeadline C s < decisionDeadline C s := addC_strict C.biz s (by decide)

/-! ## Art. 18 — acceptance -/

/-- Source: Portaria 265/2026 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The approval lapses if the acceptance
term is not submitted within 30 business days of the notification, unless a justified motive not imputable to
the beneficiary is accepted by the managing authority. -/
def approvalLapses (C : Cal) (notif : Nat) (accepted : Option Nat) (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted &&
  match accepted with
  | none => true
  | some a => decide (addC C.biz notif 30 < a)

/-! ## Art. 19 — obligations of beneficiaries -/

/-- Source: Portaria 265/2026 [decreto] art. 19 n.º 1 d) (vigor 1900-01-01). Documents kept 3 years from the
closure (or Commission acceptance of the closure declaration), or a longer period in national / state-aid law. -/
def retainUntil (closure : Date) (otherYears : Nat) : Date :=
  addMonths closure (12 * max 3 otherYears)

/-- Source: Portaria 265/2026 [decreto] art. 19 n.º 2 e), g) (vigor 1900-01-01). Leasing or selling cofinanced
equipment, stands or installations, or losing the holding of the areas, within five years of the liquidation
of the last payment, is a breach (e) unless previously authorised by the managing authority). -/
def lockBreach (lastLiquidation event : Date) (authorised : Bool) : Bool :=
  !authorised && decide (event < addMonths lastLiquidation 60)

/-- Execution of drilling, fertilisation, pH correction and irrigation must be notified at least
three business days in advance: three from the day of the notice, which counts, to the eve of the
execution («com uma antecedência mínima de três dias úteis»).

Source: Portaria 265/2026 [decreto] art. 19 n.º 2 h) (vigor 1900-01-01); DL 4/2015 [anexo] art. 87
b), c) (vigor 1900-01-01), counted back. -/
def noticeOk (C : Cal) (noticeDay execDay : Nat) : Bool :=
  decide (addC C.biz (noticeDay - 1) 3 < execDay)

/-- For an execution on Wednesday 18 March 2026, Sunday the 15th is too late and Friday the 13th is
in time. -/
example :
    let execution := Date.toDays ⟨2026, 3, 18⟩
    noticeOk pt (Date.toDays ⟨2026, 3, 15⟩) execution = false ∧
    noticeOk pt (Date.toDays ⟨2026, 3, 13⟩) execution = true := by decide +kernel

/-- Proof of a step of execution (art. 19 n.º 2 a), f), n.º 6). -/
inductive Proof
  | paymentRequest   -- ordinary payment request
  | advanceRequest   -- payment request as advance
  | geoPhoto         -- dated, georeferenced digital photograph
  | otherDocument    -- document defined in specific rules
  deriving DecidableEq, Repr

/-- Source: Portaria 265/2026 [decreto] art. 19 n.º 2 a), f) and n.º 6 (vigor 1900-01-01). The start of
execution and its non-interruption are proven by a non-advance payment request; for operations wholly under unit
costs also by a georeferenced dated photo or another specified document. -/
def proofAccepted (wholeUnitCosts : Bool) : Proof → Bool
  | .paymentRequest => true
  | .advanceRequest => false
  | .geoPhoto | .otherDocument => wholeUnitCosts

/-- Source: Portaria 265/2026 [decreto] art. 19 n.º 2 f) and n.ºs 4-5 (vigor 1900-01-01). Interruption breach:
more than 90 consecutive days between two accepted proofs (day numbers), plus any extension authorised; it is a
ground for revocation of the approval. -/
def interruptionBreach (prevProof nextProof extension : Nat) : Bool :=
  decide (prevProof + 90 + extension < nextProof)

/-! ## Art. 20 — execution periods -/

/-- Source: Portaria 265/2026 [decreto] art. 20 n.ºs 1-3 (vigor 1900-01-01). Start within 6 months and conclude
within 24 months (48 for biotic investments defined in OT) of the authenticated acceptance, plus extensions
authorised (months); the avisos may provide otherwise. -/
def startDeadline (acceptance : Date) (extMonths : Nat) : Date := addMonths acceptance (6 + extMonths)
def endDeadline (acceptance : Date) (bioticOT : Bool) (extMonths : Nat) : Date :=
  addMonths acceptance ((if bioticOT then 48 else 24) + extMonths)

theorem dim_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- Without extensions, the start deadline is always strictly before the end deadline (any start date). -/
theorem art20_start_before_end (t : Date) (b : Bool) : startDeadline t 0 < endDeadline t b 0 := by
  show Date.key _ < Date.key _
  have h1 := dim_le_31 (t.y + (t.m - 1 + (6 + 0)) / 12) ((t.m - 1 + (6 + 0)) % 12 + 1)
  have h2 := dim_le_31 (t.y + (t.m - 1 + ((if b then 48 else 24) + 0)) / 12)
    ((t.m - 1 + ((if b then 48 else 24) + 0)) % 12 + 1)
  cases b <;> simp only [startDeadline, endDeadline, addMonths, Date.key] at * <;> simp at * <;> omega

/-! ## Art. 22 — payment requests -/

inductive PayMethod | transfer | debit | cheque | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 265/2026 [decreto] art. 22 n.ºs 3, 11 (vigor 1900-01-01). Only transfer, debit or cheque,
proven by bank statement, are accepted; not applicable to projects approved exclusively with unit costs. -/
def methodAccepted (exclusivelyUnitCosts : Bool) (m : PayMethod) (statement : Bool) : Bool :=
  exclusivelyUnitCosts || ((m = .transfer || m = .debit || m = .cheque) && statement)

/-- Source: Portaria 265/2026 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Advance up to 50 % of the approved
public expenditure, against a guarantee of 100 % of the advance. -/
def advanceOk (adv approvedPublic guarantee : Nat) : Bool :=
  decide (2 * adv ≤ approvedPublic) && decide (adv ≤ guarantee)

/-- Source: Portaria 265/2026 [decreto] art. 22 n.º 6 (vigor 1900-01-01). Each payment request is at least
10 % of the approved public expenditure. -/
def requestMinOk (req approvedPublic : Nat) : Bool := decide (approvedPublic ≤ 10 * req)

/-- Source: Portaria 265/2026 [decreto] art. 22 n.ºs 7, 8, 9, 12 (vigor 1900-01-01). Intercalary requests within
90 consecutive days of the liquidation of the previous one; the last within 90 consecutive days of the
conclusion (or the IFAP extension), and in the PEPAC closing year at least six months before the closing date. -/
def intercalaryOnTime (prevLiquidation submission : Nat) : Bool := decide (submission ≤ prevLiquidation + 90)
def finalOnTime (conclusion submission extension : Nat) (closing : Option Date) (submissionDate : Date) : Bool :=
  decide (submission ≤ conclusion + 90 + extension) &&
  match closing with
  | none => true
  | some c => decide (submissionDate ≤ subMonths c 6)

/-- An advance request must lie between 10 % and 50 % of the approved public expenditure. -/
theorem art22_advance_window (adv pub g : Nat) (h1 : advanceOk adv pub g = true)
    (h2 : requestMinOk adv pub = true) : pub ≤ 10 * adv ∧ 2 * adv ≤ pub := by
  simp [advanceOk, requestMinOk] at *; omega

/-- Once less than 10 % of the approved public expenditure remains unpaid, no compliant request can claim it. -/
theorem art22_residual_unclaimable (pub paid req : Nat) (hr : 10 * (pub - paid) < pub)
    (hreq : req ≤ pub - paid) : requestMinOk req pub = false := by
  simp [requestMinOk]; omega

theorem sum_ge (pub : Nat) : ∀ l : List Nat, (∀ r ∈ l, pub ≤ 10 * r) → l.length * pub ≤ 10 * l.sum
  | [], _ => by simp
  | r :: rs, h => by
    have ih := sum_ge pub rs (fun x hx => h x (List.mem_cons_of_mem _ hx))
    have hr := h r List.mem_cons_self
    simp only [List.length_cons, List.sum_cons, Nat.succ_mul, Nat.mul_add]
    omega

/-- At most 10 requests can each meet the 10 % floor without exceeding the approved public expenditure. -/
theorem art22_at_most_ten_requests (pub : Nat) (hp : 0 < pub) (l : List Nat)
    (h : ∀ r ∈ l, requestMinOk r pub = true) (hs : l.sum ≤ pub) : l.length ≤ 10 := by
  have h' : ∀ r ∈ l, pub ≤ 10 * r := fun r hr => by have := h r hr; simpa [requestMinOk] using this
  have := sum_ge pub l h'
  have : l.length * pub ≤ 10 * pub := Nat.le_trans this (Nat.mul_le_mul_left _ hs)
  exact Nat.le_of_mul_le_mul_right this hp

/-! ## Art. 23 — analysis of payment requests -/

/-- Source: Portaria 265/2026 [decreto] art. 23 n.ºs 1-2 (vigor 1900-01-01). Parecer within 45 business days of
the submission of the payment request; missing complementary elements ground non-approval. -/
def paymentParecerDeadline (C : Cal) (submission : Nat) : Nat := addC C.biz submission 45
def paymentNonApprovalGround (requested delivered : Bool) : Bool := requested && !delivered

/-! ## Art. 26 — reductions -/

/-- Source: Portaria 265/2026 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Trigger: the declared amount exceeds the
validated one by more than 10 % (of the validated amount). -/
def overDeclared (declared validated : Nat) : Bool := decide (validated < 10 * (declared - validated))

/-- Alternative base: 10 % of the declared amount. -/
def overDeclaredOnDeclared (declared validated : Nat) : Bool :=
  decide (declared < 10 * (declared - validated))

/-- Source: Portaria 265/2026 [decreto] art. 26 n.ºs 3-4 (vigor 1900-01-01). Payable support: the validated
support, minus — when triggered — an additional reduction equal to the difference; the sum of reductions never
exceeds recovery of the whole aid (floor at 0). -/
def payable (declared validated : Nat) : Nat :=
  if overDeclared declared validated then validated - (declared - validated) else validated

/-- Cliff at 10 %: a difference of ⌊v/10⌋ costs nothing more, one unit more costs the whole difference again. -/
theorem art26_cliff (v : Nat) (hv : 0 < v) :
    payable (v + v / 10) v = v ∧ payable (v + v / 10 + 1) v = v - (v / 10 + 1) := by
  constructor
  · unfold payable overDeclared; rw [if_neg (by simp; omega)]
  · unfold payable overDeclared; rw [if_pos (by simp; omega)]; omega

/-- The n.º 4 cap binds exactly when the declared amount reaches twice the validated one. -/
theorem art26_cap_binds (d v : Nat) (hv : 0 < v) : payable d v = 0 ↔ 2 * v ≤ d := by
  unfold payable overDeclared
  by_cases h : v < 10 * (d - v)
  · simp [h]; omega
  · simp [h]; omega

theorem art26_base_readings_differ :
    overDeclared 111 100 = true ∧ overDeclaredOnDeclared 111 100 = false := by decide

end Law.Acts.Portaria_265_2026.P007
