import Law.Prazos.Auxiliares

/-!
# DL 102-D/2020, Anexo I (RGGR): by-products (art. 91), SIRER records and deadlines (arts. 100, 101, 102, 105),
  fee update (art. 109) and the Taxa de Gestão de Resíduos (arts. 111, 112, 114, 115)

## Articles formalized
* 91 (by-product conditions, declaration, cancellation, 45-day term, recognition of by-products of other
  Member States), 100 (retention periods), 101 n.º 1 (one month to register), 102 n.º 4-5 (60 days, public
  fields), 105 n.º 4 (report deadline), 109 (annual CPI update, rounded up), 111 (TGR on municipal systems and
  treatment installations), 112 n.º 4, 6 (TGR of EPR schemes), 114 n.º 7 (40 % / 60 % split), 115 n.º 4 (30 %
  floor for municipalities).
* 114 n.º 6 (dates of the yearly report on the TGR).

## Modelling choices and readings
* Money is `Cents`; rates are milli-percent. TGR amounts are kept exact in units of 10⁻⁵ cent (`Money5`,
  = cents × milli-percent), because the statute gives no rounding rule for them. The per-tonne TGR of art. 110
  is a parameter (it is not in this batch).
* The act has no rule for counting periods. The 45 days of art. 91 n.º 12, for the ANR to assess a
  request, count in working days (Código do Procedimento Administrativo, art. 87 c)). The other
  reading counts consecutive days.
* Duties to register, report and publish (arts. 101 n.º 1, 102 n.º 4, 105 n.º 4, 109 and 114 n.º 6)
  count in consecutive days or calendar months, and their end passes from a Sunday or holiday to the
  next working day (Código Civil, arts. 279 e) and 296). The other reading of art. 102 n.º 4 counts
  the 60 days as working days, because the duty falls on administrative bodies.
* The retention periods of art. 100 are durations: they do not pass, and their last day counts.
* Art. 109: "arredondando-se o resultado para a casa decimal superior" is read as rounding up (never down) to a
  multiple of a `step` given in cents. The usual reading is the next tenth of a euro (`step = 10`); the next
  whole euro would be `step = 100`. Both are covered by the theorems.
* Art. 111 n.º 11: "desagravada em 3 p.p." is read as a reduction of 3 percentage points of the 20 % rate of
  n.º 1 c), so the rate becomes 17 %, 12,5 % or 5 %. "Pelo menos 20/prct." (the DB text writes `/prct.`) is
  read as 20 %. Thresholds: ≥ 20 %, ≥ 40 %, > 60 % (as written), and n.º 12 gives zero above 80 %.
* Art. 111 n.º 2 c): the deduction for waste incorporated in a kiln uses the 20 % rate of n.º 1 c) without the
  n.º 11 reduction (the text refers to "alínea c) do número anterior"). The other reading takes the
  value as already reduced by n.º 11, or as zero by n.º 12.
* Art. 111 n.os 2 and 6: the deductions are made "ao montante da TGR" of the operation they belong
  to, so they bring it down to zero at most and never lower the TGR of other operations. The
  deduction of n.º 13 is made to the total due.
* Art. 111 n.º 14: the minimum of 500 € is owed, after all deductions, by whoever has at least one
  operation subject to the TGR. An operation outside n.º 1 (n.º 10), exempt (n.os 15 and 18) or to
  which the TGR "não é aplicável" (n.º 12) does not make it due. The other reading, from the words
  "por sujeito passivo", asks for it from every taxable person.
* Art. 111 n.º 15 exempts "as operações", so the exemption is of each stream. Art. 111 n.º 18 is
  read as exempting the R 1 industry streams only.
* Art. 111 n.º 10: each stream carries two facts (law imposes a TGR-bearing treatment; judicial order); if
  either holds the stream is outside n.º 1.
* Art. 111 n.º 19: "entre 75 % e 100 %" is read as at least 75 % and below 100 % (100 % is the case a)). The
  reduced update is returned times 100 to stay exact.
* Art. 112 n.º 4: δ is read as the shortfall in tonnes against the target, and n.º 6 as capping the target
  at the quantity placed on the market (a collection performance above 100 % cannot be required or penalised).
  Tonnes are whole numbers.
* Art. 114 n.º 7: the n.º 1 and n.º 2 amounts are indexed by the CPI (floor division, as the statute is silent);
  when their sum exceeds 40 % of the annual revenue the amounts are scaled proportionally.
* Facts left to judgment (certainty of lawful use, "impactes globalmente adversos", hearing) are `Bool` inputs.

## Findings
None.

## Left out
Institutional and procedural parts: art. 91 n.º 2, 3, 5, 6, 9-11 (duties to notify and publish,
powers and procedure of the ANR), art. 100 n.º 2, 4, art. 101 n.º 2, art. 102 n.º 1-3, 6, art. 105
n.º 1-3 (the triennial periodicity is encoded only through the deadline of n.º 4), art. 111 n.º
15-17 beyond the exemption flag, art. 112 n.º 1-3, 5, 7, art. 114 n.º 1-5 beyond the cap, art. 115
n.º 1-3. Art. 107-A is triaged (expired).
-/

open Law

namespace Law.Acts.DL_102_D_2020.P003

open Law.Prazos (addMonths fimDiasUteis fimDoPrazo passaFim)

/-! ## Art. 91: by-products -/

/-- The four facts of art. 91 n.º 1 a)-d). -/
structure ByproductFacts where
  certainLawfulUse : Bool
  directUseWithoutExtraProcessing : Bool
  integralPartOfProduction : Bool
  meetsProductRequirementsNoAdverseImpact : Bool
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 91 n.º 1 (vigor 2026-11-01). A residue is a by-product when its main purpose is not its production and conditions a) to d) all hold. -/
def isByproduct (mainPurposeIsNotIt : Bool) (f : ByproductFacts) : Bool :=
  mainPurposeIsNotIt && f.certainLawfulUse && f.directUseWithoutExtraProcessing &&
    f.integralPartOfProduction && f.meetsProductRequirementsNoAdverseImpact

/-- Source: DL 102-D/2020 [anexo] art. 91 n.º 4 (vigor 2026-11-01). The producer may declare the qualification in SIRER when the n.º 1 conditions are met and the supporting documents are attached. -/
def mayDeclareInSirer (mainPurposeIsNotIt : Bool) (f : ByproductFacts) (documentsAttached : Bool) : Bool :=
  isByproduct mainPurposeIsNotIt f && documentsAttached

/-- Source: DL 102-D/2020 [anexo] art. 91 n.º 7 (vigor 2026-11-01). ANR may cancel the declaration when the n.º 1 requirements are not respected, after hearing the producer. -/
def mayCancelDeclaration (mainPurposeIsNotIt : Bool) (f : ByproductFacts) (producerHeard : Bool) : Bool :=
  !isByproduct mainPurposeIsNotIt f && producerHeard

/-- Source: DL 102-D/2020 [anexo] art. 91 n.º 8 (vigor 2026-11-01). Every party in the market chain must register the by-product in SIRER when the operator does not send it directly to final use. -/
def mustRegisterInSirer (sentDirectlyToFinalUse : Bool) : Bool := !sentDirectlyToFinalUse

/-- Source: DL 102-D/2020 [anexo] art. 91 n.º 12 (vigor 2026-11-01). The ANR must assess the
request for an experimentation space within 45 working days. -/
def experimentationDecisionDeadline (request : Date) : Date := fimDiasUteis request 45

example : experimentationDecisionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 5, 6⟩ := by decide +kernel

/-- Source: DL 102-D/2020 [anexo] art. 91 n.º 13 (vigor 2026-11-01). A by-product qualified under another Member State's national criteria may be qualified in Portugal if the same criteria apply and the same by-product qualifies there under national criteria (reciprocity). -/
def recognisedFromOtherMemberState (qualifiedByNationalCriteriaElsewhere sameCriteriaAsPortugal
    reciprocalQualification : Bool) : Bool :=
  qualifiedByNationalCriteriaElsewhere && sameCriteriaAsPortugal && reciprocalQualification

theorem byproduct_needs_each_condition (m : Bool) (f : ByproductFacts) :
    isByproduct m f = true → m = true ∧ f.certainLawfulUse = true ∧
      f.directUseWithoutExtraProcessing = true ∧ f.integralPartOfProduction = true ∧
      f.meetsProductRequirementsNoAdverseImpact = true := by
  cases m <;> cases f with
  | mk a b c d => cases a <;> cases b <;> cases c <;> cases d <;> simp [isByproduct]

/-- Declaring and cancelling are exclusive: a declaration that is admissible can never be cancelled under n.º 7. -/
theorem declare_and_cancel_exclusive (m : Bool) (f : ByproductFacts) (docs heard : Bool) :
    ¬ (mayDeclareInSirer m f docs = true ∧ mayCancelDeclaration m f heard = true) := by
  intro ⟨h1, h2⟩
  unfold mayDeclareInSirer at h1
  unfold mayCancelDeclaration at h2
  revert h1 h2
  cases isByproduct m f <;> simp

/-! ## Arts. 100, 101, 102, 105: records and deadlines -/

/-- Source: DL 102-D/2020 [anexo] art. 100 n.º 1 (vigor 1900-01-01). Entities keep submitted data and proof for at least three years, or longer where specific legislation sets a longer period. -/
def entityRetentionEnd (submitted : Date) (specificYears : Nat) : Date :=
  addMonths submitted (12 * max 3 specificYears)

/-- Destroyed on `disposed` (`none`: still kept), the record was kept long enough: the last day of
the period counts.  Source: DL 102-D/2020 [anexo] art. 100 n.º 1 (vigor 1900-01-01). -/
def entityRetentionRespected (submitted : Date) (specificYears : Nat) (disposed : Option Date) :
    Bool :=
  disposed.all fun day => decide (entityRetentionEnd submitted specificYears < day)

example : [none, some ⟨2026, 3, 10⟩, some ⟨2026, 3, 11⟩].map
    (entityRetentionRespected ⟨2023, 3, 10⟩ 0) = [true, false, true] := by decide

/-- Source: DL 102-D/2020 [anexo] art. 100 n.º 3 (vigor 1900-01-01). The ANR keeps the chronological record for at least 10 years. -/
def anrRetentionEnd (submitted : Date) : Date := addMonths submitted (12 * 10)

/-- Source: DL 102-D/2020 [anexo] art. 101 n.º 1 (vigor 1900-01-01). Registration in SIRER is due within one month after the fact that makes it mandatory. -/
def sirerRegistrationDeadline (fact : Date) : Date := passaFim (addMonths fact 1)

/-- Source: DL 102-D/2020 [anexo] art. 101 n.º 1 (vigor 1900-01-01). Registration is on time when done on or before the deadline. -/
def sirerRegistrationOnTime (fact registered : Date) : Prop := registered ≤ sirerRegistrationDeadline fact

/-- Source: DL 102-D/2020 [anexo] art. 102 n.º 4 (vigor 1900-01-01). Licensing entities must insert the information in SIRER within 60 days after the licence or binding opinion is issued. -/
def licenceDataDeadline (issued : Date) : Date := fimDoPrazo issued 60

/-- Source: DL 102-D/2020 [anexo] art. 102 n.º 4 (vigor 1900-01-01). On-time insertion of licence data. -/
def licenceDataOnTime (issued inserted : Date) : Prop := inserted ≤ licenceDataDeadline issued

/-- Information items of art. 102 n.º 4 a) to e). -/
inductive LicenceInfo | location | operations | dates | technicalManager | copy
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 102 n.º 5 (vigor 1900-01-01). Only items a), b) and e) are made available to the public. -/
def licenceInfoPublic : LicenceInfo → Bool
  | .location | .operations | .copy => true
  | .dates | .technicalManager => false

/-- Source: DL 102-D/2020 [anexo] art. 105 n.º 4 (vigor 1900-01-01). The triennial report on year `y` goes to Parliament and is published by 31 October of the following year. -/
def monitoringReportDeadline (reportYear : Nat) : Date :=
  passaFim ⟨reportYear + 1, 10, 31⟩

/-- Ends on a Sunday (8 February 2026 and 31 October 2027) and on 1 May. -/
example : sirerRegistrationDeadline ⟨2026, 1, 8⟩ = ⟨2026, 2, 9⟩ ∧
    licenceDataDeadline ⟨2026, 3, 2⟩ = ⟨2026, 5, 2⟩ ∧
    monitoringReportDeadline 2026 = ⟨2027, 11, 2⟩ := by
  decide +kernel

/-- A specific legislation period shorter than three years never shortens the three-year minimum. -/
theorem entityRetention_minimum_three (submitted : Date) (k : Nat) (h : k ≤ 3) :
    entityRetentionEnd submitted k = addMonths submitted 36 := by
  simp [entityRetentionEnd, Nat.max_eq_left h]

/-! ## Art. 109: annual update of fees -/

/-- Source: DL 102-D/2020 [anexo] art. 109 (vigor 1900-01-01). Fee (in cents) updated by the CPI variation (milli-percent) and rounded up to a multiple of `step` cents. -/
def updatedFee (fee : Int) (cpi : Int) (step : Nat) : Int :=
  ((fee * (100000 + cpi) + 100000 * (step : Int) - 1) / (100000 * (step : Int))) * (step : Int)

/-- Source: DL 102-D/2020 [anexo] art. 109 (vigor 1900-01-01). The ANR must publish the fees in force for each year by 31 January of that year. -/
def feePublicationDeadline (year : Nat) : Date := passaFim ⟨year, 1, 31⟩

/-- 31 January 2027 is a Sunday. -/
example : feePublicationDeadline 2027 = ⟨2027, 2, 1⟩ := by decide +kernel

/-- Rounding up: the updated fee is at least the exact indexed fee and less than one step above it. -/
theorem updatedFee_roundsUp (fee : Int) (cpi : Int) (step : Nat) (hs : 0 < step) :
    fee * (100000 + cpi) ≤ updatedFee fee cpi step * 100000 ∧
    updatedFee fee cpi step * 100000 < fee * (100000 + cpi) + 100000 * (step : Int) := by
  have hb : (0 : Int) < 100000 * (step : Int) := by omega
  have h1 := Int.ediv_add_emod (fee * (100000 + cpi) + 100000 * (step : Int) - 1) (100000 * (step : Int))
  have h2 := Int.emod_nonneg (fee * (100000 + cpi) + 100000 * (step : Int) - 1) (Int.ne_of_gt hb)
  have h3 := Int.emod_lt_of_pos (fee * (100000 + cpi) + 100000 * (step : Int) - 1) hb
  unfold updatedFee
  generalize (fee * (100000 + cpi) + 100000 * (step : Int) - 1) / (100000 * (step : Int)) = q at *
  generalize (fee * (100000 + cpi) + 100000 * (step : Int) - 1) % (100000 * (step : Int)) = r at *
  have : q * (step : Int) * 100000 = 100000 * (step : Int) * q := by
    simp only [Int.mul_comm, Int.mul_assoc]
  rw [this]
  constructor <;> omega

/-- With a non-negative CPI variation the update never lowers a fee. -/
theorem updatedFee_ge_fee (fee : Int) (cpi : Int) (step : Nat) (hs : 0 < step) (hf : 0 ≤ fee) (hc : 0 ≤ cpi) :
    fee ≤ updatedFee fee cpi step := by
  have h := (updatedFee_roundsUp fee cpi step hs).1
  have : fee * 100000 ≤ fee * (100000 + cpi) := by
    have := Int.mul_nonneg hf hc
    rw [Int.mul_add]; omega
  omega

/-! ## Art. 111: TGR on municipal systems and treatment installations -/

/-- TGR amounts in units of 10⁻⁵ cent (cents × milli-percent). -/
abbrev Money5 := Int

/-- Operations on which art. 111 n.º 1 levies the TGR. For R 1, `industry` marks R 1 in industry (n.º 11-12) and
`nationalShare` is the share of national waste incorporated, in milli-percent. -/
inductive Op
  | landfillD1
  | incinerationD10
  | energyR1 (industry : Bool) (nationalShare : Int)
  deriving DecidableEq, Repr

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 11 (vigor 2026-11-01). Rate of the TGR for R 1 in industry as a function of the national share: 20 % reduced by 3, 7,5 or 15 percentage points, and zero above 80 % (n.º 12). -/
def industryR1Rate (share : Int) : Int :=
  if 80000 < share then 0
  else if 60000 < share then 5000
  else if 40000 ≤ share then 12500
  else if 20000 ≤ share then 17000
  else 20000

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 1 (vigor 2026-11-01). Percentage of the art. 110 TGR per tonne: D 1 100 %, D 10 85 %, R 1 20 % (R 1 in industry as per n.º 11 and 12). -/
def opRate : Op → Int
  | .landfillD1 => 100000
  | .incinerationD10 => 85000
  | .energyR1 false _ => 20000
  | .energyR1 true share => industryR1Rate share

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 2 (vigor 2026-11-01). Rate used for the material-valorisation deduction: 85 % for D 10 (alínea a)), 20 % for R 1 (alíneas b) and c)), nothing for D 1. -/
def deductionRate : Op → Int
  | .landfillD1 => 0
  | .incinerationD10 => 85000
  | .energyR1 _ _ => 20000

/-- One waste stream of a taxable person. -/
structure Stream where
  op : Op
  tonnes : Nat
  /-- n.º 10: for waste produced in Portugal only, the law imposes a treatment operation that is
  itself subject to TGR. -/
  lawImposesTaxedTreatment : Bool
  /-- n.º 10: the material is eliminated by judicial order. -/
  judicialOrder : Bool
  /-- n.º 2: tonnes materially valorised (from slag, or incorporated in the product of an industrial kiln). -/
  valorisedTonnes : Nat
  /-- n.º 2 a)-c): the operation occurs in the setting the paragraph requires (dedicated incinerator, or kiln). -/
  deductionSetting : Bool
  /-- n.º 2 d): the ANR approved the methodology for the tonnage. -/
  methodologyApproved : Bool
  /-- n.º 15-16: tied to an environmental liability of the State, recognised by despacho. -/
  stateLiabilityExempt : Bool
  /-- n.º 6: TGR charged on the earlier TGR-bearing operation for waste derived from other taxed waste. -/
  priorTgrCharged : Money5

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 10 (vigor 2026-11-01). Art. 111 n.º 1 does not apply to a stream whose treatment is imposed by law with its own TGR, or that is eliminated by judicial order. -/
def Stream.inScope (s : Stream) : Bool := !(s.lawImposesTaxedTreatment || s.judicialOrder)

/-- Whether the stream is R 1 in industry. -/
def Stream.isIndustryR1 (s : Stream) : Bool :=
  match s.op with
  | .energyR1 true _ => true
  | _ => false

/-- The TGR falls on the stream: in the scope of n.º 1, not exempt and with a rate above zero.

Source: DL 102-D/2020 [anexo] art. 111 n.º 1, 10, 12, 15 and 18 (vigor 2026-11-01). -/
def Stream.taxed (annualR1Exemption : Bool) (s : Stream) : Bool :=
  s.inScope && !s.stateLiabilityExempt && !(annualR1Exemption && s.isIndustryR1) &&
    decide (0 < s.tonnes) && decide (0 < opRate s.op)

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 1 (vigor 2026-11-01). TGR on a stream before
deductions: tonnes × TGR per tonne × rate of the operation. -/
def streamTgr (tgrPerTonne : Int) (annualR1Exemption : Bool) (s : Stream) : Money5 :=
  if s.taxed annualR1Exemption then (s.tonnes : Int) * tgrPerTonne * opRate s.op else 0

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 2 (vigor 2026-11-01). Deduction for materially
valorised waste, at most the tonnes of the stream, in the required setting and with the methodology
approved by the ANR. -/
def streamDeduction (tgrPerTonne : Int) (s : Stream) : Money5 :=
  if s.deductionSetting && s.methodologyApproved
  then (min s.valorisedTonnes s.tonnes : Nat) * tgrPerTonne * deductionRate s.op else 0

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 1, 2 and 6 (vigor 2026-11-01). TGR due on a stream:
its own deductions bring it down to zero at most. -/
def streamDue (tgrPerTonne : Int) (annualR1Exemption : Bool) (s : Stream) : Money5 :=
  if s.taxed annualR1Exemption then
    max 0 (streamTgr tgrPerTonne annualR1Exemption s - streamDeduction tgrPerTonne s
      - s.priorTgrCharged)
  else 0

/-- A taxable person under art. 111. -/
structure Taxpayer where
  streams : List Stream
  /-- n.º 13: tonnes of recoverable waste recovered from landfill under the applicable regimes. -/
  recoveredFromLandfillTonnes : Nat
  /-- n.º 18: annual exemption for R 1 in industry granted by despacho. -/
  annualR1Exemption : Bool

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 1, 2 and 6 (vigor 2026-11-01). -/
def totalDue (tgrPerTonne : Int) (t : Taxpayer) : Money5 :=
  (t.streams.map (streamDue tgrPerTonne t.annualR1Exemption)).sum

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 13 (vigor 2026-11-01). Landfill recovery deduction:
recovered tonnes × TGR per tonne, up to the TGR due. -/
def landfillRecoveryDeduction (tgrPerTonne : Int) (t : Taxpayer) : Money5 :=
  min ((t.recoveredFromLandfillTonnes : Int) * tgrPerTonne * 100000) (totalDue tgrPerTonne t)

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 14 (vigor 2026-11-01). Minimum TGR of 500 € per taxable person, in units of 10⁻⁵ cent. -/
def minimumTgr : Money5 := 50000 * 100000

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 13 and 14 (vigor 2026-11-01). TGR payable: nothing
if no stream is taxed, otherwise the TGR due less the landfill recovery, and never below 500 €. -/
def payableTgr (tgrPerTonne : Int) (t : Taxpayer) : Money5 :=
  if t.streams.any (Stream.taxed t.annualR1Exemption) then
    max minimumTgr (totalDue tgrPerTonne t - landfillRecoveryDeduction tgrPerTonne t)
  else 0

/-- 1 000 t in a landfill, for the examples. -/
def landfillStream : Stream :=
  { op := .landfillD1, tonnes := 1000, lawImposesTaxedTreatment := false, judicialOrder := false,
    valorisedTonnes := 0, deductionSetting := false, methodologyApproved := false,
    stateLiabilityExempt := false, priorTgrCharged := 0 }

/-- 1 000 t incorporated in a kiln with 90 % of national waste, for the examples. -/
def kilnStream : Stream :=
  { landfillStream with
    op := .energyR1 true 90000, valorisedTonnes := 1000, deductionSetting := true,
    methodologyApproved := true }

/-- At 35 € per tonne the landfill pays 35 000 €. A kiln that owes nothing, 1 000 t of a State
liability and ash that already bore more TGR than it owes do not change that. -/
example : ([[], [kilnStream], [{ landfillStream with stateLiabilityExempt := true }],
      [{ landfillStream with tonnes := 10, priorTgrCharged := 297500 * 100000 }]].map fun others =>
        payableTgr 3500 ⟨landfillStream :: others, 0, false⟩) =
    List.replicate 4 (3500000 * 100000) := by
  decide

/-- Nothing, not even the minimum, for a judicial order or for a kiln under the annual exemption. -/
example : payableTgr 3500 ⟨[{ landfillStream with judicialOrder := true }], 0, false⟩ = 0 ∧
    payableTgr 3500 ⟨[{ kilnStream with op := .energyR1 true 0 }], 0, true⟩ = 0 := by
  decide

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 19 (vigor 2026-11-01). Municipal TGR (times 100): full compliance keeps last year's value; 75 % to below 100 % reduces the annual update by 25 %; otherwise the full update applies. -/
def municipalTgrX100 (previous updated : Int) (fulfilment : Int) : Int :=
  if 100000 ≤ fulfilment then previous * 100
  else if 75000 ≤ fulfilment then previous * 100 + (updated - previous) * 75
  else updated * 100

/-- Source: DL 102-D/2020 [anexo] art. 111 n.º 20 (vigor 2026-11-01). The TGR on separately collected bio-waste may not be passed on to the municipalities: what may be passed on is at most the total less that part. -/
def passThroughAllowed (passedOn totalTgr biowasteTgr : Money5) : Prop :=
  passedOn ≤ totalTgr - biowasteTgr

theorem industryR1Rate_antitone {a b : Int} (h : a ≤ b) : industryR1Rate b ≤ industryR1Rate a := by
  unfold industryR1Rate; repeat' (first | omega | split)

theorem industryR1Rate_le_base (s : Int) : industryR1Rate s ≤ 20000 := by
  unfold industryR1Rate; repeat' (first | omega | split)

theorem industryR1Rate_zero_iff (s : Int) : industryR1Rate s = 0 ↔ 80000 < s := by
  unfold industryR1Rate; repeat' (first | omega | split)

/-- Every national share is covered by exactly one tier: the rate is one of the five values the text yields. -/
theorem industryR1Rate_values (s : Int) :
    industryR1Rate s = 0 ∨ industryR1Rate s = 5000 ∨ industryR1Rate s = 12500 ∨
    industryR1Rate s = 17000 ∨ industryR1Rate s = 20000 := by
  unfold industryR1Rate; repeat' (first | omega | split)

/-- The 500 € minimum is a floor that no deduction can pierce, once a stream is taxed. -/
theorem payableTgr_ge_minimum (tgr : Int) (t : Taxpayer)
    (h : t.streams.any (Stream.taxed t.annualR1Exemption) = true) :
    minimumTgr ≤ payableTgr tgr t := by
  unfold payableTgr
  rw [if_pos h]
  exact Int.le_max_left _ _

/-- An untaxed stream changes nothing for the others, whatever deductions it carries. -/
theorem untaxed_stream_changes_nothing (tgr : Int) (s : Stream) (streams : List Stream)
    (recovered : Nat) (annual : Bool) (h : s.taxed annual = false) :
    payableTgr tgr ⟨s :: streams, recovered, annual⟩ =
      payableTgr tgr ⟨streams, recovered, annual⟩ := by
  simp [payableTgr, landfillRecoveryDeduction, totalDue, streamDue, h]

/-- N.º 2 c) with n.º 12: above 80 % of national waste the kiln owes no TGR, and its deduction,
which taken alone is positive, is worth nothing. -/
theorem kiln_deduction_worth_nothing (tgr : Int) (annual : Bool) (s : Stream) (share : Int)
    (hop : s.op = .energyR1 true share) (hs : 80000 < share) :
    streamDue tgr annual s = 0 := by
  have h0 : industryR1Rate share = 0 := (industryR1Rate_zero_iff share).2 hs
  simp [streamDue, Stream.taxed, hop, opRate, h0]

/-- Municipal reduction is monotone: more compliance never raises the TGR (when the update is an increase). -/
theorem municipalTgr_antitone (previous updated : Int) (hu : previous ≤ updated) {a b : Int} (h : a ≤ b) :
    municipalTgrX100 previous updated b ≤ municipalTgrX100 previous updated a := by
  unfold municipalTgrX100; repeat' (first | omega | split)

/-! ## Art. 112: TGR of EPR schemes -/

/-- Source: DL 102-D/2020 [anexo] art. 112 n.º 6 (vigor 2026-11-01). The target is capped at the quantity placed on the market: collection above 100 % cannot be required. -/
def effectiveTarget (target placedOnMarket : Nat) : Nat := min target placedOnMarket

/-- Source: DL 102-D/2020 [anexo] art. 112 n.º 4 (vigor 2026-11-01). Shortfall δ in tonnes against the (capped) target. -/
def deviation (target placedOnMarket collected : Nat) : Nat := effectiveTarget target placedOnMarket - collected

/-- Source: DL 102-D/2020 [anexo] art. 112 n.º 4 (vigor 2026-11-01). TGR = TGR_EG × δ, liquidated from the 2025 exercise on. -/
def eprTgr (year : Nat) (costPerTonne : Int) (target placedOnMarket collected : Nat) : Int :=
  if year < 2025 then 0 else costPerTonne * (deviation target placedOnMarket collected : Int)

theorem eprTgr_zero_when_target_met (y : Nat) (c : Int) (tg p col : Nat) (h : effectiveTarget tg p ≤ col) :
    eprTgr y c tg p col = 0 := by
  have : deviation tg p col = 0 := by unfold deviation; omega
  simp [eprTgr, this]

/-- Collecting everything placed on the market is never penalised, whatever the target. -/
theorem eprTgr_zero_at_full_collection (y : Nat) (c : Int) (tg p : Nat) : eprTgr y c tg p p = 0 :=
  eprTgr_zero_when_target_met y c tg p p (by unfold effectiveTarget; omega)

theorem eprTgr_antitone_in_collected (y : Nat) (c : Int) (hc : 0 ≤ c) (tg p : Nat) {a b : Nat} (h : a ≤ b) :
    eprTgr y c tg p b ≤ eprTgr y c tg p a := by
  unfold eprTgr deviation
  repeat' split
  · exact Int.le_refl _
  · apply Int.mul_le_mul_of_nonneg_left _ hc
    omega

/-! ## Art. 114 n.os 6 and 7 and art. 115 n.º 4: allocation of the revenue -/

/-- Source: DL 102-D/2020 [anexo] art. 114 n.º 6 (vigor 2026-11-01). Last day for the entities to
send the ANR the information for the report of `year`. -/
def tgrInformationDeadline (year : Nat) : Date := passaFim ⟨year, 3, 31⟩

/-- Source: DL 102-D/2020 [anexo] art. 114 n.º 6 (vigor 2026-11-01). Last day to publish the yearly
report. -/
def tgrReportDeadline (year : Nat) : Date := passaFim ⟨year, 6, 30⟩

/-- In 2024 the first was Easter Sunday and the second a Sunday. -/
example : tgrInformationDeadline 2024 = ⟨2024, 4, 1⟩ ∧ tgrReportDeadline 2024 = ⟨2024, 7, 1⟩ := by
  decide +kernel

/-- Source: DL 102-D/2020 [anexo] art. 114 n.º 1 (vigor 2026-11-01). Previous year's amount indexed by the CPI variation (milli-percent; floor division since the statute is silent on rounding). -/
def indexedAmount (previous : Int) (cpi : Int) : Int := previous * (100000 + cpi) / 100000

/-- Source: DL 102-D/2020 [anexo] art. 114 n.º 7 (vigor 2026-11-01). Ceiling of 40 % of the annual TGR revenue for the enforcement bodies and the ANR. -/
def authoritiesCap (revenue : Int) : Int := revenue * 40 / 100

/-- Source: DL 102-D/2020 [anexo] art. 114 n.º 7 (vigor 2026-11-01). One body's amount, scaled proportionally down when the total requested exceeds the 40 % cap. -/
def scaledAllocation (amount requested revenue : Int) : Int :=
  if requested ≤ authoritiesCap revenue then amount else amount * authoritiesCap revenue / requested

/-- Source: DL 102-D/2020 [anexo] art. 114 n.º 7 (vigor 2026-11-01). Remainder transferred to the Fundo Ambiental (n.º 3): revenue less the total allocated, which is the requested total or the cap if lower. -/
def fundoAmbientalTransfer (requested revenue : Int) : Int :=
  revenue - min requested (authoritiesCap revenue)

/-- The Fundo Ambiental always receives at least 60 % of the revenue. -/
theorem fund_at_least_60_percent (requested revenue : Int) :
    60 * revenue ≤ 100 * fundoAmbientalTransfer requested revenue := by
  unfold fundoAmbientalTransfer authoritiesCap
  omega

/-- When the cap binds, two bodies' scaled amounts together stay within it. -/
theorem scaled_pair_within_cap (a b revenue : Int) (hrev : 0 ≤ revenue)
    (hbind : authoritiesCap revenue < a + b) :
    scaledAllocation a (a + b) revenue + scaledAllocation b (a + b) revenue ≤ authoritiesCap revenue := by
  unfold scaledAllocation
  have hcap : 0 ≤ authoritiesCap revenue := by unfold authoritiesCap; omega
  have hn : ¬ (a + b ≤ authoritiesCap revenue) := by omega
  simp only [hn, if_false]
  have hr : 0 < a + b := by omega
  have h1 := Int.ediv_mul_le (a * authoritiesCap revenue) (Int.ne_of_gt hr)
  have h2 := Int.ediv_mul_le (b * authoritiesCap revenue) (Int.ne_of_gt hr)
  have h3 : (a * authoritiesCap revenue / (a + b) + b * authoritiesCap revenue / (a + b)) * (a + b)
      ≤ authoritiesCap revenue * (a + b) := by
    rw [Int.add_mul]
    have e2 : authoritiesCap revenue * (a + b) = a * authoritiesCap revenue + b * authoritiesCap revenue := by
      rw [Int.mul_add, Int.mul_comm (authoritiesCap revenue) a, Int.mul_comm (authoritiesCap revenue) b]
    rw [e2]
    omega
  exact Int.le_of_mul_le_mul_right h3 hr

/-- Source: DL 102-D/2020 [anexo] art. 115 n.º 4 (vigor 2026-11-01). The amount available to municipalities must be at least 30 % of the TGR proceeds under art. 111. -/
def municipalFloorRespected (toMunicipalities proceedsArt111 : Int) : Prop :=
  30 * proceedsArt111 ≤ 100 * toMunicipalities

end Law.Acts.DL_102_D_2020.P003
