import Law.Common

/-!
# Miscellaneous acts, batch 1943

Articles from DL 109/2017, DL 147/2017 (social water tariff), DL 100/2018 (transfer of road sections to
municipalities), DL 26/2024 (Plataforma RAL+), DRR 5/2007/M, Lei 7/96 (Presidency of the Republic finances),
Lei 73/2009 (Sistema Integrado de Informação Criminal), Lei 49/2013 (IRC investment incentive), Lei 92/2019
and Portaria 536/95 (postal money orders).

## Articles formalized
* DL 109/2017 [decreto] art. 23: 180-day deadlines (n.º 1 from publication, n.º 3 from entry into force,
  art. 25, read: day after publication).
* DL 147/2017 art. 2 (eligibility for the social tariff, income ceiling 5 808 € + 50 % per non-earning
  member up to 10, municipal non-restrictive criteria), art. 3 (30-day information deadline, existing
  tariff until adhesion), art. 7 (30-day refund, 60-day suspension), art. 8 (annual check on 30 September,
  20-day DGAL answer, cessation from the next month's billing), art. 9 (180-day adaptation), art. 12
  (effects 90 days after entry into force; art. 13, read: day after publication).
* DL 100/2018 art. 5 (n.º 3: out-of-perimeter extension at most 1/3, contiguous), art. 7 (timeline of the
  dominial transfer), art. 7-A (simplified transfer: requirements and reversal), art. 13 (180 days),
  art. 14 (effects 2019-01-01, 60-day opt-out).
* DL 26/2024 art. 8 (retention periods: 20 years, unlimited, end of session, 5 years) and art. 10 (phased
  application: 45 days after publication, 2026-01-01).
* DRR 5/2007/M art. 12 n.º 2: 180 days from entry into force (art. 17, read: day after publication).
* Lei 7/96 art. 13 (five members, quorum of a majority, plurality vote), art. 24 (15 April), art. 27
  (30-day regulation, financial autonomy from the next economic year).
* Lei 73/2009 art. 8 (two-thirds of those present, not less than an absolute majority of deputies in office;
  four-year mandates), art. 11 (eight-hour answer or reasoned self-set deadline).
* Lei 49/2013 art. 4: eligible investment expenses and the minimum holding period.
* Lei 92/2019 arts. 9, 11: entry into force 30 days after publication, evaluation 12 months later.
* Portaria 536/95 [decreto] art. 8: ownership of the amount, 45-day delay for cancellation / alteration.

## Modelling choices and readings
* Day counts are calendar days via `Date.addDays`; months via `addMonths` (day clamped to month length).
  Procedural counting rules (CPA, working days) are left out: computed dates are the nominal ones.
* Where an act has no entry-into-force article in the DB (DL 100/2018, Lei 7/96) the date is a parameter.
* Judgment facts ("devidamente fundamentado", "reconhecida idoneidade", operational reasons, use in the
  personal sphere, related-party status under CIRC art. 63 n.º 4, useful life under DR 25/2009) are inputs.
* DL 147/2017 art. 2 n.º 3 "acrescido de 50 % por cada elemento ... até ao máximo de 10" is read as a cap of
  10 non-earning members counted (ceiling at most 6 × base). The base 5 808 € is updated automatically
  (n.º 7), so it is a parameter with `base2017` as the text's value. Income ceiling compared exactly
  (`2 * income ≤ base * (2 + min k 10)`).
* DL 147/2017 art. 9 n.º 2 does not say from when the 180 days run; read from entry into force.
* Lei 73/2009 art. 8: the number of deputies in office is an input (the Constitution is not read here).
* Lei 7/96 art. 24: "até 15 de Abril de cada ano" is the deadline in the year of submission.
* Lei 49/2013 art. 4: the art. 3 investment periods (n.os 1 and 4, read: 2013-06-01 to 2013-12-31, or the
  non-calendar period) are an input `inArt3Period`. Art. 3 is marked revoked in the DB; art. 4 is not.

## Notes (not findings)
* DL 109/2017 art. 23: n.º 1 counts 180 days from publication, n.º 3 from entry into force: the deadlines
  differ by one day (`dl109_deadlines_one_day_apart`).
* DL 147/2017 art. 7: payment is due within 30 days, but suspension only follows non-payment within 60, so a
  payment between day 31 and day 60 is late without consequence (`dl147_late_without_suspension`). Design.
* DL 100/2018 art. 14 n.º 1 cites "Lei n.º 50/2018, de 20 de agosto" while art. 7 n.º 3 cites it "de 16 de
  agosto"; the DB gives its publication as 2018-08-16. Same law, slip with no effect.
* DL 100/2018 art. 7 n.º 3 speaks of "a comunicação da IP referida no número anterior" although the IP
  communication is in n.º 1 (n.º 2 is the approval). Read as n.º 1; the rule is clear either way.
* DL 147/2017 art. 2 n.º 4 lets municipalities widen but not restrict: modelled as a disjunction, so
  statutory eligibility is always preserved (`dl147_municipal_never_restricts`).
* Lei 73/2009 art. 8: when fewer than about 3/4 of deputies attend, the absolute-majority floor, not the
  two-thirds, is what binds (`lei73_floor_binds`).

## Findings
None.

## Left out
DL 147/2017 art. 2 n.º 5-6 (publicity, income computed per Portaria 311-D/2011 and CIRS art. 13 — an input),
art. 3 n.º 4, art. 7 n.º 2; DL 100/2018 art. 5 n.os 1-2 (perimeter classes: an input), art. 7 n.os 5, 9-11
(organisational); DL 26/2024 art. 8 n.º 4; Lei 7/96 art. 27 n.os 3-4 (references to other law); Lei 73/2009
art. 8 n.os 5-8 (powers); Lei 92/2019 art. 9 n.os 2-3 (contents of the report).
-/

namespace Law.Acts.Varios.P1943

open Law

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months (`k < 12 * t.y`), clamping the day. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- First day of the month after `t`. -/
def nextMonthStart (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-! ## DL 109/2017 [decreto] art. 23 -/

/-- Source: DL 109/2017 [decreto] art. 25 (vigor 1900-01-01). Publication 2017-08-30 (DR 167/2017); entry into force the day after. -/
def dl109_entry : Date := (⟨2017, 8, 30⟩ : Date).addDays 1

/-- Source: DL 109/2017 [decreto] art. 23 n.º 1 (vigor 2024-01-06). Diploma of art. 3 approved within 180 days of publication; Portaria 796/94 applies meanwhile. -/
def dl109_art3DiplomaDeadline : Date := (⟨2017, 8, 30⟩ : Date).addDays 180

/-- Source: DL 109/2017 [decreto] art. 23 n.º 1 (vigor 2024-01-06). Regime applicable on a date: Portaria 796/94 until the new diploma enters into force. -/
def dl109_appliesPortaria796 (newDiplomaInForce : Bool) : Bool := !newDiplomaInForce

/-- Source: DL 109/2017 [decreto] art. 23 n.º 3 (vigor 2024-01-06). Portarias of art. 13 n.º 2 and art. 18 approved within 180 days of entry into force. -/
def dl109_portariasDeadline : Date := dl109_entry.addDays 180

theorem dl109_deadlines_one_day_apart :
    dl109_art3DiplomaDeadline = ⟨2018, 2, 26⟩ ∧ dl109_portariasDeadline = ⟨2018, 2, 27⟩ := by decide +kernel

/-! ## DL 147/2017 -/

/-- Source: DL 147/2017 [corpo] art. 13 (vigor 1900-01-01). Publication 2017-12-05; entry into force the day after. -/
def dl147_entry : Date := (⟨2017, 12, 5⟩ : Date).addDays 1

/-- Source: DL 147/2017 [corpo] art. 12 (vigor 1900-01-01). The decree-law produces effects 90 days after entry into force. -/
def dl147_effects : Date := dl147_entry.addDays 90

theorem dl147_effects_date : dl147_effects = ⟨2018, 3, 6⟩ := by decide +kernel

/-- Social benefits listed in art. 2 n.º 2. -/
inductive Benefit
  | csi | rsi | subsSocialDesemprego | abonoFamilia | pensaoSocialInvalidez | pensaoSocialVelhice
  deriving DecidableEq, Repr

/-- Source: DL 147/2017 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Base income ceiling 5 808 € (updated automatically under n.º 7). -/
def base2017 : Cents := 580800

/-- Source: DL 147/2017 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Twice the ceiling: base + 50 % per non-earning member, at most 10 counted. -/
def ceilingTimes2 (base : Cents) (nonEarning : Nat) : Int := base * (2 + (min nonEarning 10 : Nat))

/-- Source: DL 147/2017 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Economic need by income: annual household income ≤ ceiling. -/
def needByIncome (base : Cents) (income : Cents) (nonEarning : Nat) : Bool :=
  decide (2 * income ≤ ceilingTimes2 base nonEarning)

/-- Applicant facts for the social water tariff. -/
structure Applicant where
  natural : Bool             -- pessoa singular
  hasWaterContract : Bool
  benefits : List Benefit
  income : Cents             -- computed per n.º 6 (input)
  nonEarning : Nat           -- household members without income
  municipalCriterion : Bool  -- meets a municipal criterion adopted under n.º 4

/-- Source: DL 147/2017 [corpo] art. 2 n.os 1-4 (vigor 1900-01-01). Eligibility: natural person with a water contract in economic need (benefit, income, or wider municipal criterion). -/
def dl147_eligible (base : Cents) (a : Applicant) : Bool :=
  a.natural && a.hasWaterContract &&
    (!a.benefits.isEmpty || needByIncome base a.income a.nonEarning || a.municipalCriterion)

theorem dl147_ceiling_capped (base : Cents) (k : Nat) (h : 10 ≤ k) :
    ceilingTimes2 base k = 12 * base := by
  unfold ceilingTimes2
  rw [Nat.min_eq_right h]; push_cast; omega

theorem dl147_ceiling_mono (base : Cents) (hb : 0 ≤ base) (j k : Nat) (h : j ≤ k) :
    ceilingTimes2 base j ≤ ceilingTimes2 base k := by
  unfold ceilingTimes2
  have : (min j 10 : Nat) ≤ min k 10 := by omega
  have : ((min j 10 : Nat) : Int) ≤ ((min k 10 : Nat) : Int) := by exact_mod_cast this
  exact Int.mul_le_mul_of_nonneg_left (by omega) hb

theorem dl147_municipal_never_restricts (base : Cents) (a : Applicant) (h : dl147_eligible base a = true) :
    dl147_eligible base { a with municipalCriterion := true } = true := by
  simp only [dl147_eligible, Bool.and_eq_true, Bool.or_eq_true] at *
  exact ⟨h.1, Or.inr trivial⟩

/-- Source: DL 147/2017 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Water operators send client data to the câmara within 30 days of the request. -/
def dl147_infoDeadline (request : Date) : Date := request.addDays 30

/-- Source: DL 147/2017 [corpo] art. 3 n.os 1-2 (vigor 1900-01-01). Adhesion is voluntary by municipal assembly deliberation; existing tariff applies until adhesion. -/
def dl147_socialTariffApplies (assemblyAdhered : Bool) (eligible : Bool) : Bool := assemblyAdhered && eligible

/-- Source: DL 147/2017 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Câmara refunds the discount to a non-municipal supplier within 30 days of its communication. -/
def dl147_refundDue (comm : Date) : Date := comm.addDays 30

/-- Source: DL 147/2017 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Non-payment within 60 days suspends the supplier's application of the social tariff. -/
def dl147_suspended (supplierIsMunicipality : Bool) (comm : Date) (paidOn : Option Date) (today : Date) : Bool :=
  !supplierIsMunicipality &&
    decide (comm.addDays 60 < today) &&
    match paidOn with
    | none => true
    | some p => decide (comm.addDays 60 < p)

theorem dl147_late_without_suspension :
    let comm : Date := ⟨2024, 1, 2⟩
    let paid : Date := comm.addDays 45
    dl147_refundDue comm < paid ∧ dl147_suspended false comm (some paid) ⟨2024, 12, 31⟩ = false := by
  decide +kernel

/-- Source: DL 147/2017 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Annual verification of the requirements on 30 September. -/
def dl147_verificationDate (y : Nat) : Date := ⟨y, 9, 30⟩

/-- Source: DL 147/2017 [corpo] art. 8 n.º 2 (vigor 1900-01-01). DGAL answers within 20 days of receiving the updated AT / Social Security data. -/
def dl147_dgalDeadline (received : Date) : Date := received.addDays 20

/-- Source: DL 147/2017 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Cessation takes effect from the billing of the month after the câmara informs the biller. -/
def dl147_cessationFrom (informed : Date) : Date := nextMonthStart informed

theorem dl147_cessation_after (t : Date) (h : t.d ≤ 31) : t < dl147_cessationFrom t := by
  show t.key < (nextMonthStart t).key
  unfold nextMonthStart
  split <;> simp only [Date.key] <;> omega

/-- Source: DL 147/2017 [corpo] art. 9 n.os 1-2 (vigor 1900-01-01). Existing municipal support kept until adaptation, due within 180 days (read from entry into force). -/
def dl147_adaptationDeadline : Date := dl147_entry.addDays 180

/-! ## DL 100/2018 -/

/-- Source: DL 100/2018 [corpo] art. 5 n.º 3 (vigor 2025-11-01). End points may lie outside the urban perimeter only exceptionally, justified, contiguous, and at most 1/3 of the inside length. -/
def dl100_sectionShapeOk (insideLen outsideLen : Nat) (justified contiguous : Bool) : Bool :=
  outsideLen = 0 || (justified && contiguous && decide (3 * outsideLen ≤ insideLen))

/-- Source: DL 100/2018 [corpo] art. 5 n.º 1 (vigor 2025-11-01). Urban sections where local use equals or prevails over through traffic are subject to a mutation agreement. -/
def dl100_subjectToAgreement (inUrbanPerimeter localUsePrevails : Bool) : Bool :=
  inUrbanPerimeter && localUsePrevails

theorem dl100_outside_at_most_quarter_total (i o : Nat) (j c : Bool) (h : dl100_sectionShapeOk i o j c = true) :
    4 * o ≤ i + o := by
  unfold dl100_sectionShapeOk at h; simp at h; omega

/-- Source: DL 100/2018 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The decree-law produces effects on 2019-01-01. -/
def dl100_effects : Date := ⟨2019, 1, 1⟩

/-- Source: DL 100/2018 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Municipalities refusing the 2019 transfer notify DGAL within 60 calendar days of entry into force. -/
def dl100_optOutDeadline (entry : Date) : Date := entry.addDays 60

/-- Source: DL 100/2018 [corpo] art. 13 (vigor 1900-01-01). Organic regimes adapted within 180 days of the start of vigour. -/
def dl100_adaptationDeadline (entry : Date) : Date := entry.addDays 180

/-- Source: DL 100/2018 [corpo] art. 7 n.os 1, 3, 4 (vigor 2025-11-01). Deadline for IP's transfer project: 60 days after the art. 14 n.º 2 deadline; for 2019 refusers 60 days after the Lei 50/2018 art. 4 n.º 2 b) deadline; for ended concessions 3 months before the end. -/
def dl100_ipCommunicationDeadline (entry : Date) (refused2019 : Option Date) (concessionEnd : Option Date) : Date :=
  match concessionEnd, refused2019 with
  | some e, _ => subMonths e 3
  | none, some lei50Deadline => lei50Deadline.addDays 60
  | none, none => (dl100_optOutDeadline entry).addDays 60

/-- Source: DL 100/2018 [corpo] art. 7 n.º 2 (vigor 2025-11-01). Government approves the transfer project within 60 days. -/
def dl100_approvalDeadline (received : Date) : Date := received.addDays 60

/-- Source: DL 100/2018 [corpo] art. 7 n.º 6 (vigor 2025-11-01). The auto is signed within 10 days of the municipal assembly's approval. -/
def dl100_autoDeadline (assemblyApproval : Date) : Date := assemblyApproval.addDays 10

/-- Source: DL 100/2018 [corpo] art. 7 n.º 10 (vigor 2025-11-01). Agreements are communicated within 20 days of IP's receipt of the homologated agreement. -/
def dl100_registryDeadline (ipReceipt : Date) : Date := ipReceipt.addDays 20

/-- Source: DL 100/2018 [corpo] art. 7 n.os 7-8 (vigor 2025-11-01). Without agreement only management passes: 60 days after the câmara's communication, or at the end of the concession. -/
def dl100_managementTransferDate (camaraComm : Date) (concessionEnd : Option Date) : Date :=
  match concessionEnd with
  | some e => e
  | none => camaraComm.addDays 60

/-- Facts of a simplified (art. 7-A) transfer request. -/
structure SimplifiedTransfer where
  nationalOrRegionalRoad : Bool   -- EN or estrada regional
  managedByIP : Bool
  inUrbanPerimeter : Bool
  municipalInitiative : Bool
  waivesFunding : Bool            -- n.º 2
  detailedReport : Bool           -- n.º 3 (interventions, costs, debt limits, 3-year financing plan)
  technicalDeclaration : Bool     -- n.º 4
  assemblyAuthorisation : Bool    -- n.º 5
  imtApproval : Bool
  homologated : Bool
  annexesIncluded : Bool          -- n.º 6

/-- Source: DL 100/2018 [corpo] art. 7-A n.os 1-6 (vigor 2025-11-01). A simplified dominial transfer is valid only when every requirement holds. -/
def dl100_simplifiedValid (s : SimplifiedTransfer) : Bool :=
  s.nationalOrRegionalRoad && s.managedByIP && s.inUrbanPerimeter && s.municipalInitiative &&
  s.waivesFunding && s.detailedReport && s.technicalDeclaration && s.assemblyAuthorisation &&
  s.imtApproval && s.homologated && s.annexesIncluded

/-- Source: DL 100/2018 [corpo] art. 7-A n.º 8 (vigor 2025-11-01). Reversal by reasoned order possible on (partial) non-execution or lack of maintenance endangering traffic and safety. -/
def dl100_reversible (nonExecution noMaintenance safetyAtStake : Bool) : Bool :=
  (nonExecution || noMaintenance) && safetyAtStake

/-! ## DL 26/2024 -/

/-- Retention outcome. -/
inductive Retention
  | years (n : Nat)
  | unlimited
  | endOfSession
  | untilUserLeaves
  deriving DecidableEq, Repr

/-- Data categories of art. 8. -/
inductive RalData
  | procedural            -- n.º 1
  | finalDecisionJP_CAC   -- n.º 2 a)
  | agreementHomologation -- n.º 2 b)
  | authUserABC           -- n.º 3 a)
  | userDJ                -- n.º 3 b), other than name and category
  | userDJNameCategory    -- n.º 3 b), name and category
  | chronologicalLog      -- n.º 5
  deriving DecidableEq, Repr

/-- Source: DL 26/2024 [corpo] art. 8 n.os 1-3, 5 (vigor 1900-01-01). Retention period by data category (years counted from administrative archive, n.º 1). -/
def dl26_retention : RalData → Retention
  | .procedural => .years 20
  | .finalDecisionJP_CAC => .unlimited
  | .agreementHomologation => .unlimited
  | .authUserABC => .endOfSession
  | .userDJ => .untilUserLeaves
  | .userDJNameCategory => .years 20
  | .chronologicalLog => .years 5

/-- Source: DL 26/2024 [corpo] art. 11 (vigor 1900-01-01). Publication 2024-04-03; entry into force the day after. -/
def dl26_entry : Date := (⟨2024, 4, 3⟩ : Date).addDays 1

/-- Courts / systems of art. 10. -/
inductive RalForum
  | phase1      -- n.º 1: public mediation systems, JP Oeste, Sintra, V. N. Poiares, Santo Tirso, Alvaiázere group
  | phase2      -- n.º 2: JP Terras de Bouro, Trofa, Aguiar da Beira group, Tarouca group, Miranda do Corvo
  | otherJP     -- n.º 3
  | consumerArbitration -- n.º 3
  deriving DecidableEq, Repr

/-- Source: DL 26/2024 [corpo] art. 10 n.os 1-3 (vigor 1900-01-01). Date from which the decree-law applies to each forum. -/
def dl26_applicationStart : RalForum → Date
  | .phase1 => dl26_entry
  | .phase2 => (⟨2024, 4, 3⟩ : Date).addDays 45
  | .otherJP => ⟨2026, 1, 1⟩
  | .consumerArbitration => ⟨2026, 1, 1⟩

/-- Source: DL 26/2024 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Art. 3 n.º 4 applies to the phase-1 julgados de paz 45 days after publication. -/
def dl26_art3n4Phase1 : Date := (⟨2024, 4, 3⟩ : Date).addDays 45

theorem dl26_phases_ordered :
    dl26_applicationStart .phase1 < dl26_applicationStart .phase2 ∧
    dl26_applicationStart .phase2 = ⟨2024, 5, 18⟩ ∧
    dl26_applicationStart .phase2 < dl26_applicationStart .otherJP := by decide +kernel

/-! ## DRR 5/2007/M art. 12 -/

/-- Source: DRR 5/2007/M [corpo] art. 17 (vigor 1900-01-01). Publication 2007-07-23; entry into force the day after. -/
def drr5_entry : Date := (⟨2007, 7, 23⟩ : Date).addDays 1

/-- Source: DRR 5/2007/M [corpo] art. 12 n.º 2 (vigor 1900-01-01). Restructuring proposals submitted to the Regional Government Council within 180 days of entry into force. -/
def drr5_proposalDeadline : Date := drr5_entry.addDays 180

theorem drr5_deadline : drr5_proposalDeadline = ⟨2008, 1, 20⟩ := by decide +kernel

/-! ## Lei 7/96 -/

/-- Source: Lei 7/1996 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The Conselho Administrativo has five members. -/
def lei7_councilSize : Nat := 5

/-- Source: Lei 7/1996 [corpo] art. 13 n.º 2 (vigor 1900-01-01). A deliberation passes by plurality with a majority of members present. -/
def lei7_deliberationPasses (present favour against : Nat) : Bool :=
  decide (2 * present > lei7_councilSize) && decide (present ≤ lei7_councilSize) &&
    decide (favour + against ≤ present) && decide (favour > against)

theorem lei7_quorum_is_three (p f a : Nat) (h : lei7_deliberationPasses p f a = true) : 3 ≤ p := by
  simp [lei7_deliberationPasses, lei7_councilSize] at h; omega

/-- Source: Lei 7/1996 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Report and account sent to the Tribunal de Contas by 15 April of each year. -/
def lei7_accountTimely (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year, 4, 15⟩)

/-- Source: Lei 7/1996 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Government regulates the law within 30 days of its entry into force. -/
def lei7_regulationDeadline (entry : Date) : Date := entry.addDays 30

/-- Source: Lei 7/1996 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Financial autonomy starts in the next economic year; council and expense-authorisation rules apply at once. -/
def lei7_ruleStart (entry : Date) (councilOrExpenseRule : Bool) : Date :=
  if councilOrExpenseRule then entry else ⟨entry.y + 1, 1, 1⟩

/-! ## Lei 73/2009 -/

/-- Source: Lei 73/2009 [corpo] art. 8 n.º 2 (vigor 1900-01-01). The three citizens are elected by two-thirds of deputies present, not less than an absolute majority of deputies in office. -/
def lei73_elected (inOffice present favour : Nat) : Bool :=
  decide (present ≤ inOffice) && decide (favour ≤ present) &&
    decide (3 * favour ≥ 2 * present) && decide (2 * favour > inOffice)

/-- Source: Lei 73/2009 [corpo] art. 8 n.os 3-4 (vigor 1900-01-01). All mandates (elected and designated) last four years. -/
def lei73_mandateEnd (start : Date) : Date := ⟨start.y + 4, start.m, start.d⟩

theorem lei73_floor_binds :
    lei73_elected 230 150 100 = false ∧ lei73_elected 230 150 116 = true ∧
    lei73_elected 230 230 116 = false := by decide +kernel

/-- Source: Lei 73/2009 [corpo] art. 11 n.os 1-2 (vigor 1900-01-01). Indirect access: answer within 8 hours, or state reasons and fix one's own deadline. -/
def lei73_answerCompliant (hoursTaken : Nat) (reasonsGiven : Bool) (ownDeadlineH : Option Nat) : Bool :=
  decide (hoursTaken ≤ 8) ||
    (reasonsGiven && match ownDeadlineH with
      | some d => decide (hoursTaken ≤ d)
      | none => false)

/-! ## Lei 49/2013 art. 4 -/

/-- Asset kind for Lei 49/2013 art. 4. -/
inductive AssetKind
  | tangible | biologicalNonConsumable | biologicalConsumable | intangibleDepreciable | land | other
  deriving DecidableEq, Repr

/-- Facts on an investment expense. -/
structure Investment where
  kind : AssetKind
  acquiredNew : Bool
  inUseByEndOfFirst2014Period : Bool
  inArt3Period : Bool              -- addition in the periods of art. 3 n.os 1 and 4
  fromTransferOfWorkInProgress : Bool
  personalUse : Bool               -- n.º 5 a)-c), exceptions applied by the caller
  concessionOrPPP : Bool
  relatedParty : Bool              -- CIRC art. 63 n.º 4

/-- Source: Lei 49/2013 [corpo] art. 4 n.os 1-8 (vigor 1900-01-01). Eligibility of an investment expense for the IRC incentive. -/
def lei49_eligible (i : Investment) : Bool :=
  let base :=
    match i.kind with
    | .tangible | .biologicalNonConsumable => i.acquiredNew && i.inUseByEndOfFirst2014Period && !i.personalUse
    | .intangibleDepreciable => !i.relatedParty
    | _ => false
  base && i.inArt3Period && !i.fromTransferOfWorkInProgress && !i.concessionOrPPP

/-- Source: Lei 49/2013 [corpo] art. 4 n.º 9 (vigor 1900-01-01). Minimum holding period in years: five, or the shorter minimum useful life, or until physical write-off. -/
def lei49_holdingYears (minUsefulLife : Nat) (writeOffAfter : Option Nat) : Nat :=
  let h := min 5 minUsefulLife
  match writeOffAfter with
  | some w => min h w
  | none => h

theorem lei49_land_never_eligible (i : Investment) (h : i.kind = .land) : lei49_eligible i = false := by
  simp [lei49_eligible, h]

theorem lei49_holding_le_five (u : Nat) (w : Option Nat) : lei49_holdingYears u w ≤ 5 := by
  unfold lei49_holdingYears; cases w <;> simp <;> omega

/-! ## Lei 92/2019 -/

/-- Source: Lei 92/2019 [corpo] art. 11 (vigor 1900-01-01). Entry into force 30 days after publication (2019-09-04). -/
def lei92_entry : Date := (⟨2019, 9, 4⟩ : Date).addDays 30

/-- Source: Lei 92/2019 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Evaluation 12 months after entry into force. -/
def lei92_evaluation : Date := addMonths lei92_entry 12

theorem lei92_dates : lei92_entry = ⟨2019, 10, 4⟩ ∧ lei92_evaluation = ⟨2020, 10, 4⟩ := by decide +kernel

/-! ## Portaria 536/95 [decreto] art. 8 -/

/-- Source: Portaria 536/1995 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Until paid, the amount of the vale belongs to the sender. -/
def p536_ownerIsSender (paid : Bool) : Bool := !paid

/-- Source: Portaria 536/1995 [decreto] art. 8 n.os 2-3 (vigor 1900-01-01). Cancellation / alteration by the sender takes effect 45 days after issue, unless the sender holds the vale; the amount itself cannot be altered. -/
def p536_changeEffective (issued : Date) (senderHoldsVale : Bool) (changesAmount : Bool) (today : Date) : Bool :=
  !changesAmount && (senderHoldsVale || decide (issued.addDays 45 ≤ today))

end Law.Acts.Varios.P1943
