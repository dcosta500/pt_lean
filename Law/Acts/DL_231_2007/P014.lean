import Law.Common

/-!
# DL 231/2007 — rail access and safety regime (anexo), batch 014

## Articles formalized
[anexo] 63 (accounting balance of the infrastructure manager; no state financing when rail competes;
financial/extraordinary costs excluded; calamity costs compensated; investment contract-programmes ≥ 3 years),
66-B (approval of safety management systems: 30 days; revision/suspension/revocation only on safety danger),
66-E (safety certificate: validity ≤ 5 years, 10 working-day notice, suspension, revocation, cassação, 30-day
communication to the ERA), 66-F (rolling stock in use: decision in less than four months),
66-H (safety authorisation: same frame as 66-E without cassação), 66-I (decision in less than four months,
Portuguese-language application), 66-O (annual safety report by 30 September of the following year),
67 (regulation-making: 30 working-day comment period, Ministry of Finance hearing, not for instructions),
70 (appeals: 15 working days, no deadline for n.º 4), 71 (manager forwards in 15 working days, IMTT decides in 30),
72 (complaints: decision within 60 working days), 77 (coima frames 10 000-44 800 € and 1 000-5 000 €, negligence),
79 (40 % IMTT / 60 % State), 82 (transitional licensing presumption; 12 months counted from the 66-I regulation),
86 (regulation fee of metro infrastructure managers; portaria by 31 July).

## Modelling choices and readings
* Money in cents (`Law.Cents`), shares in milli-percent (`Law.Rate`).
* Periods stated in «dias úteis» are checked on a count of working days elapsed (`Nat` input); the working-day
  calendar itself is outside the text. Periods stated in «dias» (66-B n.º 2, 66-E n.º 11, 66-H n.º 9) are read as
  calendar days on `Law.Date`. «Meses»/«anos» are the same calendar day k months later (`addMonths`; day not
  normalised, immaterial for comparisons).
* «prazo inferior a quatro meses» (66-F n.º 3, 66-I n.º 3) is strict: the decision date must be before the same
  day four months after receipt.
* 63 n.º 1 «equilíbrio» is read as equality of a) revenues and b) costs (costs net of financial and extraordinary
  costs, n.º 7). Whether the manager is in the n.º 2 regime (rail «em condições de concorrer») is a `Bool` input.
* Judgment elements (danger to safety, substantial change, conditions no longer met, intended use) are `Bool`.

## Findings
None.

## Notes (not findings)
* 63 n.º 7 excludes extraordinary costs from the n.º 1 b) costs, while n.º 8 has the State compensate calamity
  extraordinary costs. If that compensation were booked as n.º 1 a) «financiamento estatal», it would sit on the
  revenue side with no matching cost (`calamity_comp_overbalances`) and, in the n.º 2 regime, would be barred
  (`regime2_bars_calamity_comp_as_financing`). Read as compensation outside the n.º 1 balance, there is no clash.
* 66-E n.º 10: cassação turns only on non-use in the calendar year after issue (`cassacao_only_year_after`);
  later dormancy falls under revocation (n.º 8) only. 66-H has no cassação at all.
* 77 n.º 2 (1 000-5 000 €) is strictly below 77 n.º 1 (from 10 000 €) (`frames_disjoint`); a failure to report
  licence changes literally fits both n.º 1 e) and n.º 2; the special rule n.º 1 e) is read as prevailing.
* 82 n.º 9: the 12-month adaptation runs from the entry into force of the 66-I regulation, so it has no end
  while that regulation is not in force (`no_regulation_no_end`).
* 79: the 40/60 split is exact on 10⁻⁵ cent; the statute says nothing on rounding.

## Left out
63 n.º 3-5 (cost-allocation method, accounting separation, access to incentives: no decidable content beyond the
inputs used), 66-B n.º 1 and 4, 66-E n.º 1 and 12, 66-H n.º 1 and 10, 66-I n.º 1-2, 66-O n.º 1-2, 67 n.º 1, 5-7,
71 n.º 3-4 (contents of the file), 72 n.º 1, 86 n.º 3-4 (criteria the proposal «tem em conta»): competence,
content lists and procedure.
-/

namespace Law.Acts.DL_231_2007.P014

open Law

/-- Same calendar day `k` months later (day not normalised). -/
def addMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-! ## Art. 63 — accounts of the infrastructure manager -/

structure Accounts where
  tariffRevenue : Cents
  otherSurplus : Cents
  stateFinancing : Cents
  serviceCosts : Cents        -- management, maintenance and conservation, gross
  financialCosts : Cents
  extraordinaryCosts : Cents
  deriving Repr

/-- Source: DL 231/2007 [anexo] art. 63 n.º 1 a) (vigor 1900-01-01). Revenue side: tariffs + surpluses + state financing. -/
def revenueSide (a : Accounts) : Cents := a.tariffRevenue + a.otherSurplus + a.stateFinancing

/-- Source: DL 231/2007 [anexo] art. 63 n.º 7 (vigor 1900-01-01). Cost side of n.º 1 b): financial and extraordinary costs are not counted. -/
def costSide (a : Accounts) : Cents := a.serviceCosts - a.financialCosts - a.extraordinaryCosts

/-- Source: DL 231/2007 [anexo] art. 63 n.º 1 (vigor 1900-01-01). Balance; with n.º 2: no state financing when rail can compete. -/
def balanced (railCompetitive : Bool) (a : Accounts) : Prop :=
  revenueSide a = costSide a ∧ (railCompetitive = true → a.stateFinancing = 0)

instance (b : Bool) (a : Accounts) : Decidable (balanced b a) := by
  unfold balanced; infer_instance

/-- Source: DL 231/2007 [anexo] art. 63 n.º 8 (vigor 1900-01-01). State compensation owed for extraordinary costs of a natural calamity. -/
def calamityCompensationDue (fromNaturalCalamity : Bool) (extraordinaryCost : Cents) : Cents :=
  if fromNaturalCalamity then extraordinaryCost else 0

/-- Source: DL 231/2007 [anexo] art. 63 n.º 6 (vigor 1900-01-01). Investment contract-programme: term ≥ 3 years and terms, payment dates, execution period stated. -/
def contractProgrammeValid (termYears : Nat) (statesTerms statesPaymentDates statesExecutionPeriod : Bool) : Bool :=
  3 ≤ termYears && statesTerms && statesPaymentDates && statesExecutionPeriod

/-- If the calamity compensation (n.º 8) is booked as state financing while the cost is excluded (n.º 7),
the revenue side rises by the compensation and the cost side does not move. -/
theorem calamity_comp_overbalances (a : Accounts) (c : Cents) :
    revenueSide { a with stateFinancing := a.stateFinancing + c,
                         extraordinaryCosts := a.extraordinaryCosts + c } = revenueSide a + c ∧
    costSide { a with serviceCosts := a.serviceCosts + c,
                      extraordinaryCosts := a.extraordinaryCosts + c } = costSide a := by
  simp only [revenueSide, costSide]; unfold Cents at *; constructor <;> omega

/-- In the n.º 2 regime, a positive calamity compensation cannot be booked as state financing. -/
theorem regime2_bars_calamity_comp_as_financing (a : Accounts) (c : Cents) (hc : 0 < c)
    (h : a.stateFinancing = c) : ¬ balanced true a := by
  intro ⟨_, h2⟩; have := h2 rfl; unfold Cents at *; omega

/-! ## Art. 66-B — approval of safety management systems -/

/-- Source: DL 231/2007 [anexo] art. 66-B n.º 2 (vigor 1900-01-01). IMTT decides within 30 days of receiving the complete documentation. -/
def smsDecisionTimely (completeDocsReceived decision : Date) : Bool :=
  decision.toDays ≤ completeDocsReceived.toDays + 30

/-- Source: DL 231/2007 [anexo] art. 66-B n.º 3 (vigor 1900-01-01). Ordering revision, suspension or revocation requires a ground of danger to rail safety. -/
def smsInterventionLawful (dangerToSafety : Bool) : Bool := dangerToSafety

/-! ## Art. 66-E — safety certificate -/

/-- Source: DL 231/2007 [anexo] art. 66-E n.º 2 (vigor 1900-01-01). Validity fixed in the certificate, never more than five years. -/
def certValidityLawful (issue expiry : Date) : Bool := expiry ≤ addMonths issue 60

/-- Source: DL 231/2007 [anexo] art. 66-E n.º 3 (vigor 1900-01-01). Renewal on the holder's request, if the issue requirements are met. -/
def certRenewable (holderRequested meetsIssueRequirements : Bool) : Bool :=
  holderRequested && meetsIssueRequirements

/-- Source: DL 231/2007 [anexo] art. 66-E n.º 5 (vigor 1900-01-01). Holder informs IMTT of significant changes within 10 working days. -/
def certChangeNoticeTimely (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 10

/-- Source: DL 231/2007 [anexo] art. 66-E n.º 4 (vigor 1900-01-01). Amendment required when type or scope of operation changes substantially. -/
def certAmendmentRequired (scopeSubstantiallyChanged : Bool) : Bool := scopeSubstantiallyChanged

/-- Source: DL 231/2007 [anexo] art. 66-E n.º 6 (vigor 1900-01-01). Ex officio revision on substantial regulatory change affecting the issue conditions. -/
def certRevisionRequired (regulatoryChangeWithImpact : Bool) : Bool := regulatoryChangeWithImpact

/-- Source: DL 231/2007 [anexo] art. 66-E n.º 7 (vigor 1900-01-01). Suspension pending amendment/revocation only for serious, immediate and relevant danger. -/
def certSuspensionAllowed (serious immediate relevant : Bool) : Bool := serious && immediate && relevant

/-- Source: DL 231/2007 [anexo] art. 66-E n.º 8 (vigor 1900-01-01). Revocation (parts A and/or B) when conditions are no longer met. -/
def certRevocationRequired (conditionsNoLongerMet : Bool) : Bool := conditionsNoLongerMet

/-- Source: DL 231/2007 [anexo] art. 66-E n.º 9 (vigor 1900-01-01). Revoking part B must be communicated to the part-A authority. -/
def notifyPartAAuthority (partBRevoked : Bool) : Bool := partBRevoked

/-- Source: DL 231/2007 [anexo] art. 66-E n.º 10 (vigor 1900-01-01). Cassação possible when the certificate was not used as intended in the year after issue.
`unusedInYear y` says whether the intended use was absent in calendar year `y`. -/
def cassacaoAllowed (issue : Date) (unusedInYear : Nat → Bool) : Bool := unusedInYear (issue.y + 1)

/-- Source: DL 231/2007 [anexo] art. 66-E n.º 11 (vigor 1900-01-01). Communication to the ERA within 30 days of the act. -/
def eraNoticeTimely (act notice : Date) : Bool := notice.toDays ≤ act.toDays + 30

/-- Non-use in the issue year or in any year after the following one does not ground cassação. -/
theorem cassacao_only_year_after (issue : Date) (y : Nat) (hy : y ≠ issue.y + 1) :
    cassacaoAllowed issue (fun z => z == y) = false := by
  simp [cassacaoAllowed]; omega

/-! ## Art. 66-F — rolling stock already in use -/

/-- Source: DL 231/2007 [anexo] art. 66-F n.º 3 (vigor 1900-01-01). Decision in less than four months from complete technical documentation. -/
def rollingStockDecisionTimely (completeDocs decision : Date) : Bool := decision < addMonths completeDocs 4

/-- Source: DL 231/2007 [anexo] art. 66-F n.º 1 (vigor 1900-01-01). IMTT authorisation needed for stock authorised by another State's part B but not fully covered by TSIs. -/
def rollingStockNeedsImttAuth (otherStatePartB fullyCoveredByTSI : Bool) : Bool :=
  otherStatePartB && !fullyCoveredByTSI

/-! ## Art. 66-H — safety authorisation -/

/-- Source: DL 231/2007 [anexo] art. 66-H n.º 2 (vigor 1900-01-01). Validity never more than five years; renewal on request. -/
def authValidityLawful (issue expiry : Date) : Bool := expiry ≤ addMonths issue 60

/-- Source: DL 231/2007 [anexo] art. 66-H n.º 3 (vigor 1900-01-01). Renewal on request if the issue requirements are met. -/
def authRenewable (holderRequested meetsIssueRequirements : Bool) : Bool :=
  holderRequested && meetsIssueRequirements

/-- Source: DL 231/2007 [anexo] art. 66-H n.º 5 (vigor 1900-01-01). Holder informs IMTT of the n.º 4 changes within 10 working days. -/
def authChangeNoticeTimely (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 10

/-- Source: DL 231/2007 [anexo] art. 66-H n.º 8 (vigor 1900-01-01). Suspension only for serious, immediate and relevant danger. -/
def authSuspensionAllowed (serious immediate relevant : Bool) : Bool := serious && immediate && relevant

/-- Source: DL 231/2007 [anexo] art. 66-H n.º 7 (vigor 1900-01-01). Revocation when conditions for keeping it are no longer met. -/
def authRevocationRequired (conditionsNoLongerMet : Bool) : Bool := conditionsNoLongerMet

/-- Source: DL 231/2007 [anexo] art. 66-H n.º 9 (vigor 1900-01-01). Communication to the ERA within 30 days of the act. -/
def authEraNoticeTimely (act notice : Date) : Bool := notice.toDays ≤ act.toDays + 30

/-! ## Art. 66-I — issuing procedure -/

/-- Source: DL 231/2007 [anexo] art. 66-I n.º 3 (vigor 1900-01-01). Application must be in Portuguese; decision in less than four months from all information. -/
def certAppDecisionTimely (inPortuguese : Bool) (allInfo decision : Date) : Bool :=
  inPortuguese && decision < addMonths allInfo 4

/-! ## Art. 66-O — annual safety report -/

/-- Source: DL 231/2007 [anexo] art. 66-O n.º 3 (vigor 1900-01-01). Report for year `y` sent to the ERA by 30 September of `y + 1`. -/
def reportDeadline (y : Nat) : Date := ⟨y + 1, 9, 30⟩

/-- Source: DL 231/2007 [anexo] art. 66-O n.º 3 (vigor 1900-01-01). Timeliness of sending the report. -/
def reportTimely (y : Nat) (sent : Date) : Bool := sent ≤ reportDeadline y

/-! ## Art. 67 — regulation-making -/

/-- Source: DL 231/2007 [anexo] art. 67 n.º 4 (vigor 1900-01-01). Comments within 30 working days. -/
def commentTimely (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 30

/-- Source: DL 231/2007 [anexo] art. 67 n.º 2 (vigor 1900-01-01). Prior consultation (n.º 2), Ministry of Finance hearing for chapter IV section VI matters (n.º 3); none for instructions (n.º 8). -/
def regulationProcedureOk (isInstruction stakeholdersConsulted chIVsecVI financeHeard : Bool) : Bool :=
  isInstruction || (stakeholdersConsulted && (!chIVsecVI || financeHeard))

/-! ## Arts. 70-72 — appeals and complaints -/

inductive AppealKind | networkStatement | tariffs | pathAllocation | accessRights
  deriving DecidableEq, Repr

/-- Source: DL 231/2007 [anexo] art. 70 n.º 1 (vigor 1900-01-01). 15 working days for n.º 1-3 appeals (from knowledge / communication of art. 48); none set for n.º 4. -/
def appealTimely : AppealKind → Nat → Bool
  | .accessRights, _ => true
  | _, wd => wd ≤ 15

/-- Source: DL 231/2007 [anexo] art. 71 n.º 2 (vigor 1900-01-01). Manager forwards the appeal to IMTT within 15 working days. -/
def forwardTimely (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 15

/-- Source: DL 231/2007 [anexo] art. 71 n.º 5 (vigor 1900-01-01). IMTT decides within 30 working days of receiving the file and all relevant information. -/
def appealDecisionTimely (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 30

/-- Source: DL 231/2007 [anexo] art. 72 n.º 2 (vigor 1900-01-01). Decision on corrective measures within 60 working days. -/
def marketDecisionTimely (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 60

/-- Worst case of an n.º 1-3 appeal through art. 71: 15 + 15 + 30 = 60 working days after knowledge,
plus the IMTT's own information requests (which suspend the 30-day count). -/
theorem appeal_path_max (a f d : Nat) (ha : appealTimely .tariffs a) (hf : forwardTimely f)
    (hd : appealDecisionTimely d) : a + f + d ≤ 60 := by
  simp [appealTimely, forwardTimely, appealDecisionTimely] at *; omega

/-! ## Art. 77 — contra-ordenações -/

/-- Source: DL 231/2007 [anexo] art. 77 n.º 1 (vigor 1900-01-01). Coima frame 10 000 € - 44 800 € for the offences in a)-v). -/
def frameSerious : Cents × Cents := (1000000, 4480000)

/-- Source: DL 231/2007 [anexo] art. 77 n.º 2 (vigor 1900-01-01). Coima frame 1 000 € - 5 000 € for breach of information duties. -/
def frameInformation : Cents × Cents := (100000, 500000)

/-- Source: DL 231/2007 [anexo] art. 77 n.º 3 (vigor 1900-01-01). Coima within the frame; negligence is punishable (same frame, no reduction stated). -/
def coimaLawful (frame : Cents × Cents) (_negligent : Bool) (c : Cents) : Bool :=
  frame.1 ≤ c && c ≤ frame.2

theorem frames_disjoint (c : Cents) (n₁ n₂ : Bool) :
    ¬ (coimaLawful frameSerious n₁ c = true ∧ coimaLawful frameInformation n₂ c = true) := by
  simp only [coimaLawful, frameSerious, frameInformation, Bool.and_eq_true, decide_eq_true_eq]; unfold Cents at *; omega

/-! ## Art. 79 — destination of coimas -/

/-- Source: DL 231/2007 [anexo] art. 79 a) (vigor 1900-01-01). 40 % to IMTT (exact, 10⁻⁵ cent). -/
def shareImtt (total : Cents) : Int := scaled total 40000

/-- Source: DL 231/2007 [anexo] art. 79 b) (vigor 1900-01-01). 60 % to the State (exact, 10⁻⁵ cent). -/
def shareState (total : Cents) : Int := scaled total 60000

theorem shares_exhaust (total : Cents) : shareImtt total + shareState total = total * 100000 := by
  simp only [shareImtt, shareState, scaled]; omega

/-! ## Art. 82 — transitional licensing and safety certification -/

/-- Source: DL 231/2007 [anexo] art. 82 n.º 2 (vigor 1900-01-01). Presumption of arts. 10-11 requirements: incumbent, first licensing, national licence, not rebutted (n.º 4). -/
def presumptionApplies (incumbentAtEntry firstLicensing nationalLicence rebutted : Bool) : Bool :=
  incumbentAtEntry && firstLicensing && nationalLicence && !rebutted

/-- Source: DL 231/2007 [anexo] art. 82 n.º 9 (vigor 1900-01-01). End of the 12-month adaptation (n.º 7), counted from the 66-I regulation's entry into force. -/
def adaptationEnd (regulationInForce : Option Date) : Option Date :=
  regulationInForce.map (addMonths · 12)

/-- Source: DL 231/2007 [anexo] art. 82 n.º 8 (vigor 1900-01-01). An incumbent may operate without certificate during the period, unless IMTT finds a danger. -/
def mayOperateWithoutCert (incumbentAtEntry imttDangerDecision : Bool)
    (regulationInForce : Option Date) (today : Date) : Bool :=
  incumbentAtEntry && !imttDangerDecision &&
    match adaptationEnd regulationInForce with
    | none => true
    | some e => today ≤ e

theorem no_regulation_no_end (today : Date) :
    mayOperateWithoutCert true false none today = true := rfl

/-! ## Art. 86 — regulation fee -/

/-- Source: DL 231/2007 [anexo] art. 86 n.º 1 (vigor 1900-01-01). Fee payable by infrastructure managers of metro and light-metro systems. -/
def regulationFeeDue (isMetroOrLightMetroInfraManager : Bool) : Bool := isMetroOrLightMetroInfraManager

/-- Source: DL 231/2007 [anexo] art. 86 n.º 2 (vigor 1900-01-01). Joint portaria fixing the amount by 31 July of each year, on IMTT proposal. -/
def portariaTimely (y : Nat) (fixed : Date) (onImttProposal : Bool) : Bool :=
  onImttProposal && fixed.y == y && fixed ≤ ⟨y, 7, 31⟩

end Law.Acts.DL_231_2007.P014
