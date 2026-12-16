import Law.Common

/-!
# Lei 26/2020 (mandatory disclosure of cross-border tax-planning mechanisms, DAC6), batch 007

## Articles formalized (all in the corpo)
* art. 5 (hallmarks: generic and specific main-benefit hallmarks, cross-border, financial-account / beneficial
  ownership and transfer-pricing hallmarks, including the 1 % nominal rate and the 50 % EBIT test).
* art. 10 (intermediary: 30-day deadline from the earliest trigger; deemed intermediary; quarterly update for
  marketable mechanisms; priority of Member States; dispensation by proof within the deadline + 10 days).
* art. 12 (relevant taxpayer: 30-day deadline; annual update; priority of Member States; which taxpayer reports
  when there are several; dispensation by proof within the deadline + 10 days).
* art. 13 (professional secrecy: 5-day notice, 30-day report back, 10-day subsidiary duty, chains of intermediaries).
* art. 15 (content of the disclosure; 10-to-20-day request to complete; retention until the end of the 15th year
  and destruction within six months).
* art. 16 (automatic exchange within one month of the end of the quarter; Commission has no access to items a, c, h).
* art. 19 (coima frames 6 000–80 000, 2 000–60 000, 3 000–80 000 €; one fifth for the art. 22 transitional regime).
* art. 22 (transitional regime: first step 2018-06-25 .. 2020-06-30, disclosure by 2021-02-28, notice by
  2020-12-01, extra 10-day period ending 2021-03-10).
* art. 23 (first exchange by 2021-04-30).

## Triaged
None (empty triage file).

## Modelling choices and readings
* Days are calendar days (`Law.Date.addDays`). "30 dias seguidos, a contar do dia seguinte àquele em que X" is read
  as: the day after X is day 1, so the period ends on `X + 30`. Art. 10 n.º 1 counts the first-step trigger "do
  momento" (not "do dia seguinte"); read literally, with that day as day 1, the period ends one day earlier
  (`firstStep_literal_one_day_shorter`). Under the usual rule that the day of the event is not counted, both
  coincide; the main definitions use `X + 30` for every trigger. Note, not a finding.
* "Conforme o que primeiro se verificar" over a list of Member States (arts. 10 n.º 5, 12 n.º 3) is read as list
  priority: the first criterion in the order a) .. d) that is satisfied picks the State.
* Art. 12 n.º 5 ("conforme o que primeiro ocorrer") is read the same way: the taxpayer that agreed the mechanism
  with the intermediary, else the one administering its application.
* Art. 13 n.º 4 gives the intermediary 10 days without saying from when; it is read as running from the end of the
  taxpayer's 30-day report-back window of n.º 3 (the earliest moment at which "não ter sido informado" is settled).
* Art. 15 n.º 4: data relating to year `Y` is kept until 31 December of `Y + 15` and destroyed by 30 June of
  `Y + 16` ("seis meses após o decurso deste prazo").
* Art. 16 n.º 2 "um mês a contar da data de fim do trimestre": the same day of the next month, clamped to the end of
  that month (the statute gives no clamping rule).
* Art. 5 n.º 5 c): "resultados anuais projetados … durante o período de três anos … inferiores a 50 % dos EBIT
  anuais projetados" admits two readings: each of the three years below 50 % (`ebitTestEachYear`) or the three-year
  totals (`ebitTestAggregate`). `ebit_readings_differ` gives a case where they differ. Note, not a finding.
* Judgment calls in art. 5 ("artificiosas", "substancialmente normalizados", "difíceis de avaliar", "diferença
  material", …) are `Bool` inputs.
* Money in cents (`Cents`), rates in milli-percent (`Rate`).

## Notes (not findings)
* Art. 13 n.º 3 gives the taxpayer 30 days from receipt of the notice, which can arrive up to 5 days after the art. 10
  trigger, so the report-back window may end after the 30-day disclosure deadline counted from the trigger
  (`reportBack_can_exceed_trigger30`); the subsidiary intermediary disclosure can be due up to 45 days after the
  trigger (`subsidiary_at_45`). Art. 13 does not itself fix the taxpayer's deadline (it points to art. 12, whose
  n.º 1 applies "inexistindo um intermediário"), so this is recorded as a reading note.
* Art. 12 n.º 4 / n.º 6 count the proof period from "o prazo previsto nos n.os 1 ou 2", but n.º 2 (annual update)
  states no deadline; modelled by an explicit `annualDeadline` input.
* Art. 19 n.º 1 punishes communications "à AT"; the art. 13 n.º 2 notice to the taxpayer is not one, but a missing
  notice still leaves the intermediary uninformed, so the n.º 4 subsidiary duty (punishable) applies anyway.
* Art. 22 n.º 2 covers "dever legal ou contratual de sigilo", wider than art. 13 ("dever legal"). Art. 19 n.º 4
  reduces the frames for communications "exigido no n.º 1 do artigo 22.º"; the n.º 2 communications are read as the
  same n.º 1 obligation reallocated.
* Consistency checks that hold: art. 22 n.º 3 (2021-03-10) is exactly 2021-02-28 + 10 days (`art22_extra_consistent`);
  a disclosure received by 2021-02-28 is exchanged under art. 16 n.º 2 by 2021-04-30, the art. 23 date
  (`art23_matches_art16`); the latest art. 22 n.º 2 report-back window ends before 2021-02-28.
* Art. 19 n.º 4: every limit divides by 5 exactly (no rounding issue).

## Findings
None.
-/

namespace Law.Acts.Lei_26_2020.P007

open Law

/-! ## Art. 5 — hallmarks -/

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Inputs for the generic main-benefit hallmarks. -/
structure GenericFacts where
  /-- a) confidentiality undertaking not to reveal how the mechanism gives a tax advantage. -/
  confidentiality : Bool
  /-- b) intermediary entitled to fees … -/
  intermediaryFee : Bool
  /-- b) … fixed by reference to the tax advantage or to whether it is obtained. -/
  feeContingentOnAdvantage : Bool
  /-- c) substantially standardised documentation / structure … -/
  standardised : Bool
  /-- c) … available to more than one relevant taxpayer … -/
  availableToSeveral : Bool
  /-- c) … that needs substantial customisation to be applied. -/
  needsSubstantialAdaptation : Bool

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A generic main-benefit hallmark is present. -/
def genericHallmark (f : GenericFacts) : Bool :=
  f.confidentiality
  || (f.intermediaryFee && f.feeContingentOnAdvantage)
  || (f.standardised && f.availableToSeveral && !f.needsSubstantialAdaptation)

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Inputs for the specific main-benefit hallmarks. -/
structure SpecificMainBenefitFacts where
  /-- a) artificial steps: acquiring a loss-making company … -/
  acquiresLossCompany : Bool
  /-- a) … discontinuing its main activity … -/
  discontinuesMainActivity : Bool
  /-- a) … and using its losses to reduce tax (incl. transfer or acceleration). -/
  usesLosses : Bool
  /-- b) converts income into capital, gifts or lower-taxed / exempt categories. -/
  convertsIncome : Bool
  /-- c) circular transactions (round-tripping). -/
  roundTripping : Bool

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 2 (vigor 1900-01-01). A specific main-benefit hallmark is present
(a) requires all three steps of the loss-company scheme). -/
def specificMainBenefitHallmark (f : SpecificMainBenefitFacts) : Bool :=
  (f.acquiresLossCompany && f.discontinuesMainActivity && f.usesLosses) || f.convertsIncome || f.roundTripping

/-- Tax position of the recipient of a cross-border payment, for art. 5 n.º 3 a). -/
structure RecipientFacts where
  /-- i) resident for tax purposes in no jurisdiction. -/
  residentNowhere : Bool
  /-- ii) residence jurisdiction listed as non-cooperative (EU collectively or OECD). -/
  nonCooperativeList : Bool
  /-- iii) no corporate tax at all in the residence jurisdiction. -/
  noCorporateTax : Bool
  /-- iii) exempt from corporate tax. -/
  exempt : Bool
  /-- iii) nominal corporate tax rate, milli-percent. -/
  nominalRate : Rate
  /-- iv) the payment itself is taxed more favourably / exempt / not taxed there. -/
  paymentFavourable : Bool

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 3 a) iii) (vigor 1900-01-01). Zero tax, exemption, or nominal rate
below 1 % (1000 milli-percent); i), ii) and iv) need residence for iii) to matter. -/
def lowTaxCondition (r : RecipientFacts) : Bool :=
  !r.residentNowhere && (r.noCorporateTax || r.exempt || decide (r.nominalRate < 1000))

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Inputs for the cross-border hallmarks. -/
structure CrossBorderFacts where
  /-- a) deductible cross-border payment between two or more associated enterprises. -/
  deductibleAssociatedPayment : Bool
  recipient : RecipientFacts
  /-- b) depreciation on the same asset claimed in more than one jurisdiction. -/
  doubleDepreciation : Bool
  /-- c) double-tax relief claimed in more than one jurisdiction for the same item. -/
  doubleRelief : Bool
  /-- d) asset transfer with a material difference in the amount treated as payable. -/
  assetTransferMismatch : Bool

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 3 (vigor 1900-01-01). A cross-border hallmark is present: a) needs the
associated-enterprise deductible payment and at least one of i)–iv). -/
def crossBorderHallmark (f : CrossBorderFacts) : Bool :=
  (f.deductibleAssociatedPayment &&
    (f.recipient.residentNowhere
      || (!f.recipient.residentNowhere && f.recipient.nonCooperativeList)
      || lowTaxCondition f.recipient
      || f.recipient.paymentFavourable))
  || f.doubleDepreciation || f.doubleRelief || f.assetTransferMismatch

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Inputs for the CRS / beneficial-ownership
hallmarks. -/
structure ReportingFacts where
  /-- a) may circumvent automatic-exchange reporting or exploit its absence. -/
  circumventsCRS : Bool
  /-- a) i)–vi), one flag each. -/
  crsConditions : List Bool
  /-- b) non-transparent chain of legal or beneficial ownership. -/
  opaqueChain : Bool
  /-- b) i) no substantial economic activity supported by staff, equipment, assets, premises. -/
  noSubstance : Bool
  /-- b) ii) set up in a jurisdiction other than the residence of a beneficial owner. -/
  otherJurisdiction : Bool
  /-- b) iii) beneficial owners not identifiable (definition of Lei 83/2017). -/
  ownersUnidentifiable : Bool

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 4 (vigor 1900-01-01). a) circumvention plus at least one of i)–vi);
b) opaque chain with i), ii) and iii) cumulatively ("e", "e, ainda"). -/
def reportingHallmark (f : ReportingFacts) : Bool :=
  (f.circumventsCRS && f.crsConditions.any id)
  || (f.opaqueChain && f.noSubstance && f.otherJurisdiction && f.ownersUnidentifiable)

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 5 c) (vigor 1900-01-01). Each projected annual EBIT of the transferor in
the three years after the transfer is below 50 % of the projected annual EBIT without the transfer. -/
def ebitTestEachYear (withT withoutT : Cents × Cents × Cents) : Bool :=
  decide (2 * withT.1 < withoutT.1) && decide (2 * withT.2.1 < withoutT.2.1)
    && decide (2 * withT.2.2 < withoutT.2.2)

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 5 c) (vigor 1900-01-01). Alternative reading: the three-year projected
EBIT with the transfer is below 50 % of the three-year projection without it. -/
def ebitTestAggregate (withT withoutT : Cents × Cents × Cents) : Bool :=
  decide (2 * (withT.1 + withT.2.1 + withT.2.2) < withoutT.1 + withoutT.2.1 + withoutT.2.2)

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Inputs for the transfer-pricing hallmarks. -/
structure TransferPricingFacts where
  /-- a) unilateral safe harbour not in the OECD consensus. -/
  unilateralSafeHarbour : Bool
  /-- b) transfer of hard-to-value intangibles. -/
  hardToValueIntangibles : Bool
  /-- c) intra-group cross-border transfer of functions / risks / assets. -/
  crossBorderTransfer : Bool
  /-- c) projected EBIT with the transfer, years 1–3. -/
  ebitWith : Cents × Cents × Cents
  /-- c) projected EBIT without the transfer, years 1–3. -/
  ebitWithout : Cents × Cents × Cents

/-- Source: Lei 26/2020 [corpo] art. 5 n.º 5 (vigor 1900-01-01). A transfer-pricing hallmark is present
(c) under the each-year reading). -/
def transferPricingHallmark (f : TransferPricingFacts) : Bool :=
  f.unilateralSafeHarbour || f.hardToValueIntangibles
  || (f.crossBorderTransfer && ebitTestEachYear f.ebitWith f.ebitWithout)

/-- The two readings of the 50 % EBIT test differ: one bad year can pass the aggregate test but not the
each-year test, and vice versa. -/
theorem ebit_readings_differ :
    ebitTestAggregate (0, 0, 100) (100, 100, 100) = true ∧
    ebitTestEachYear (0, 0, 100) (100, 100, 100) = false ∧
    ebitTestEachYear (0, 0, 0) (1, 1, 1) = true := by decide

/-- Exactly 1 % nominal rate is not low-tax under art. 5 n.º 3 a) iii); anything below is. -/
theorem lowTax_threshold (r : RecipientFacts) (h1 : r.residentNowhere = false)
    (h2 : r.noCorporateTax = false) (h3 : r.exempt = false) :
    lowTaxCondition r = true ↔ r.nominalRate < 1000 := by
  simp [lowTaxCondition, h1, h2, h3]

/-! ## Arts. 10 and 12 — deadlines -/

/-- Source: Lei 26/2020 [corpo] art. 10 n.º 1 (vigor 2026-06-08). The three triggers; the earliest counts. -/
structure Triggers where
  madeAvailable : Date
  readyForImplementation : Date
  firstStep : Date

/-- Earliest of two dates. -/
def Date.min (a b : Date) : Date := if a ≤ b then a else b

/-- Earliest trigger date. -/
def Triggers.earliest (t : Triggers) : Date :=
  Date.min (Date.min t.madeAvailable t.readyForImplementation) t.firstStep

/-- Source: Lei 26/2020 [corpo] art. 10 n.º 1 (vigor 2026-06-08). Intermediary deadline (situations not under
professional secrecy): 30 calendar days from the earliest trigger, day after the event = day 1. -/
def intermediaryDeadline (t : Triggers) : Date := t.earliest.addDays 30

/-- Source: Lei 26/2020 [corpo] art. 10 n.º 1 (vigor 2026-06-08). Literal reading of "do momento em que tenha sido
realizado o primeiro passo" with that day as day 1. -/
def firstStepDeadlineLiteral (firstStep : Date) : Date := firstStep.addDays 29

/-- Read literally, the first-step trigger ("do momento") gives one day less than the "dia seguinte" triggers. -/
theorem firstStep_literal_one_day_shorter :
    firstStepDeadlineLiteral ⟨2025, 3, 1⟩ = ⟨2025, 3, 30⟩ ∧
    intermediaryDeadline ⟨⟨2025, 3, 1⟩, ⟨2025, 3, 1⟩, ⟨2025, 3, 1⟩⟩ = ⟨2025, 3, 31⟩ := by decide +kernel

/-- Who must disclose to the AT under art. 10 n.ºs 1–2. -/
inductive Basis where
  /-- n.º 1: not covered by professional secrecy. -/
  | noSecrecy
  /-- n.º 2: covered by secrecy, but the subsidiary duty of art. 13 n.ºs 4 / 5 arose. -/
  | subsidiary
  /-- covered by secrecy and no subsidiary duty: the taxpayer discloses (art. 13 n.º 1). -/
  | taxpayerDiscloses
  deriving DecidableEq, Repr

/-- Source: Lei 26/2020 [corpo] art. 10 n.º 2 (vigor 2026-06-08). The intermediary must disclose either when
there is no professional secrecy (n.º 1) or when the art. 13 n.ºs 4 / 5 subsidiary duty arose (n.º 2). -/
def intermediaryBasis (secrecy subsidiaryDuty : Bool) : Basis :=
  if !secrecy then .noSecrecy else if subsidiaryDuty then .subsidiary else .taxpayerDiscloses

/-- Source: Lei 26/2020 [corpo] art. 10 n.º 3 (vigor 2026-06-08). Deemed intermediary (art. 9 n.º 2): 30 days
from the day after the aid, assistance or advice was given. -/
def deemedIntermediaryDeadline (assistance : Date) : Date := assistance.addDays 30

/-- Source: Lei 26/2020 [corpo] art. 10 n.º 4 (vigor 2026-06-08). Marketable mechanisms: an update report every
three months; the `k`-th report is due `3k` months after the initial disclosure (months counted on the calendar,
day clamped). Contents: items a), d), g), h) of art. 15 n.º 1. -/
def quarterlyUpdateDue (initial : Date) (k : Nat) : Date :=
  let m0 := initial.y * 12 + (initial.m - 1) + 3 * k
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, Nat.min initial.d (Date.daysInMonth y m)⟩

/-- Source: Lei 26/2020 [corpo] art. 10 n.º 4 (vigor 2026-06-08). The art. 15 n.º 1 items an update report covers. -/
def updateReportItems : List Char := ['a', 'd', 'g', 'h']

/-- Member-State criteria for multiple filing obligations. -/
structure IntermediaryLinks where
  /-- a) Member State of tax residence. -/
  residence : Option String
  /-- b) Member State of the permanent establishment providing the services. -/
  permanentEstablishment : Option String
  /-- c) Member State of incorporation / governing law. -/
  incorporation : Option String
  /-- d) Member State of professional-association registration. -/
  professionalAssociation : Option String

/-- Source: Lei 26/2020 [corpo] art. 10 n.º 5 (vigor 2026-06-08). With filing duties in several Member States, the
intermediary files only in the first State in the order a)–d). -/
def intermediaryFilingState (l : IntermediaryLinks) : Option String :=
  l.residence <|> l.permanentEstablishment <|> l.incorporation <|> l.professionalAssociation

/-- Source: Lei 26/2020 [corpo] art. 10 n.º 6 (vigor 2026-06-08). Deadline for documentary proof (filed in another
Member State, n.º 6, or by another intermediary, n.º 8): the n.º 1, 2 or 3 deadline plus 10 calendar days. -/
def proofDeadline (baseDeadline : Date) : Date := baseDeadline.addDays 10

/-- Source: Lei 26/2020 [corpo] art. 10 n.º 8 (vigor 2026-06-08). Each intermediary in the mechanism must disclose
(n.º 7) unless it produced, by the extended deadline, proof that the same information was already filed with the AT
by another intermediary (n.º 8) or with another Member State (n.º 6, when the AT is one of several filings). -/
def intermediaryStillMustFile (baseDeadline : Date) (proofDate : Option Date)
    (filedByOther filedInOtherMS : Bool) : Bool :=
  match proofDate with
  | some p => !(decide (p ≤ proofDeadline baseDeadline) && (filedByOther || filedInOtherMS))
  | none => true

/-- Source: Lei 26/2020 [corpo] art. 12 n.º 1 (vigor 1900-01-01). With no intermediary (art. 9), the relevant
taxpayer discloses within 30 days of the earliest trigger (day after the event = day 1). -/
def taxpayerDeadline (t : Triggers) : Date := t.earliest.addDays 30

/-- Source: Lei 26/2020 [corpo] art. 12 n.º 2 (vigor 1900-01-01). The taxpayer also informs the AT in each year in
which it applies the mechanism; one report per year of application. -/
def annualReportYears (yearsApplied : List Nat) : List Nat := yearsApplied.eraseDups

/-- Member-State criteria for the taxpayer. -/
structure TaxpayerLinks where
  residence : Option String
  /-- b) permanent establishment benefiting from the mechanism. -/
  permanentEstablishment : Option String
  /-- c) State where it receives income or generates profits (no residence / PE in the EU). -/
  incomeSource : Option String
  /-- d) State where it carries on an activity (no residence / PE in the EU). -/
  activity : Option String

/-- Source: Lei 26/2020 [corpo] art. 12 n.º 3 (vigor 1900-01-01). First Member State in the order a)–d). -/
def taxpayerFilingState (l : TaxpayerLinks) : Option String :=
  l.residence <|> l.permanentEstablishment <|> l.incomeSource <|> l.activity

/-- Source: Lei 26/2020 [corpo] art. 12 n.º 4 (vigor 1900-01-01). Proof deadline for the taxpayer: the n.º 1
deadline, or the (unstated) n.º 2 annual deadline, plus 10 days. -/
def taxpayerProofDeadline (annual : Bool) (n1Deadline annualDeadline : Date) : Date :=
  (if annual then annualDeadline else n1Deadline).addDays 10

/-- Role of one of several relevant taxpayers. -/
structure TaxpayerRole where
  name : String
  agreedWithIntermediary : Bool
  administersApplication : Bool

/-- Source: Lei 26/2020 [corpo] art. 12 n.º 5 (vigor 1900-01-01). With several relevant taxpayers, the one that
agreed the mechanism with the intermediary reports; failing that, the one administering its application. -/
def reportingTaxpayer (ts : List TaxpayerRole) : Option String :=
  match ts.find? (·.agreedWithIntermediary) with
  | some t => some t.name
  | none => (ts.find? (·.administersApplication)).map (·.name)

/-- Source: Lei 26/2020 [corpo] art. 12 n.º 6 (vigor 1900-01-01). The designated taxpayer is released if it
produces, within the deadline plus 10 days, proof that another taxpayer already filed with the AT. -/
def taxpayerReleased (n1Deadline : Date) (proofDate : Date) (filedByOther : Bool) : Bool :=
  filedByOther && decide (proofDate ≤ n1Deadline.addDays 10)

/-! ## Art. 13 — professional secrecy -/

/-- Source: Lei 26/2020 [corpo] art. 13 n.º 2 (vigor 2026-06-08). The intermediary notifies the taxpayer within 5
days, counted as in art. 10 n.º 1 or 3 (from the trigger). -/
def noticeDeadline (trigger : Date) : Date := trigger.addDays 5

/-- Source: Lei 26/2020 [corpo] art. 13 n.º 3 (vigor 2026-06-08). The taxpayer must show the intermediary proof of
filing within 30 days of receiving the notice. -/
def reportBackDeadline (noticeReceived : Date) : Date := noticeReceived.addDays 30

/-- Source: Lei 26/2020 [corpo] art. 13 n.º 4 (vigor 2026-06-08). Not informed by the end of the n.º 3 window, the
intermediary files within 10 days (read as counted from the end of that window). -/
def subsidiaryDeadline (noticeReceived : Date) : Date := (reportBackDeadline noticeReceived).addDays 10

/-- Source: Lei 26/2020 [corpo] art. 13 n.º 4 (vigor 2026-06-08). The subsidiary duty arises unless the
intermediary was informed, with proof of filing, within the n.º 3 window. -/
def subsidiaryDutyArises (noticeReceived : Date) (informedOn : Option Date) : Bool :=
  match informedOn with
  | some d => !decide (d ≤ reportBackDeadline noticeReceived)
  | none => true

/-- Source: Lei 26/2020 [corpo] art. 13 n.º 5 (vigor 2026-06-08). Chain: the secrecy-bound intermediary's client is
another intermediary. The first one's subsidiary duty subsists unless the client intermediary informed it that it
filed itself (with the proof of n.º 3), or — if also bound by secrecy — informed it in writing that it notified the
taxpayer under n.º 2. -/
def chainSubsidiaryDuty (clientFiledAndShowedProof clientSecrecy clientNotifiedTaxpayerInWriting : Bool) : Bool :=
  !(clientFiledAndShowedProof || (clientSecrecy && clientNotifiedTaxpayerInWriting))

/-- With the notice on the last allowed day, the taxpayer's report-back window ends 35 days after the trigger,
beyond the 30-day trigger-based deadline. -/
theorem reportBack_can_exceed_trigger30 :
    let t : Date := ⟨2025, 3, 1⟩
    t.addDays 30 < reportBackDeadline (noticeDeadline t) := by decide


/-- With the notice given on the last allowed day, the subsidiary intermediary disclosure falls due 45 days after
the trigger (5 + 30 + 10), against 30 days without secrecy. -/
theorem subsidiary_at_45 :
    let t : Date := ⟨2025, 3, 1⟩
    subsidiaryDeadline (noticeDeadline t) = t.addDays 45 ∧ intermediaryDeadline ⟨t, t, t⟩ = t.addDays 30 := by
  decide

/-! ## Art. 15 — content, completion request, retention -/

/-- The items of art. 15 n.º 1. -/
inductive Item where
  | a_identification | b_hallmarks | c_summary | d_firstStepDate
  | e_legalBasis | f_value | g_memberStates | h_otherPersons
  deriving DecidableEq, Repr

/-- Source: Lei 26/2020 [corpo] art. 15 n.º 1 (vigor 2026-06-08). The items to disclose, as applicable. -/
def allItems : List Item :=
  [.a_identification, .b_hallmarks, .c_summary, .d_firstStepDate, .e_legalBasis, .f_value, .g_memberStates,
   .h_otherPersons]

/-- Source: Lei 26/2020 [corpo] art. 15 n.º 1 a) (vigor 2026-06-08). An intermediary is identified in the
disclosure only if not bound by legally protected professional secrecy for that mechanism. -/
def identifyIntermediary (boundBySecrecy : Bool) : Bool := !boundBySecrecy

/-- Source: Lei 26/2020 [corpo] art. 15 n.º 2 (vigor 2026-06-08). The period the AT may fix to clarify, perfect or
complete the information: between 10 and 20 calendar days. -/
def validCompletionPeriod (days : Nat) : Bool := decide (10 ≤ days ∧ days ≤ 20)

/-- Source: Lei 26/2020 [corpo] art. 15 n.º 4 (vigor 2026-06-08). Personal data relating to year `y` is kept until
the end of the fifteenth following year. -/
def keepUntil (y : Nat) : Date := ⟨y + 15, 12, 31⟩

/-- Source: Lei 26/2020 [corpo] art. 15 n.º 4 (vigor 2026-06-08). Mandatory destruction within six months after the
retention period ends. -/
def destroyBy (y : Nat) : Date := ⟨y + 16, 6, 30⟩

/-- Source: Lei 26/2020 [corpo] art. 15 n.º 4 (vigor 2026-06-08). Status of data of year `y` on date `d`:
0 = must be kept, 1 = may / must be destroyed (destruction window), 2 = destruction overdue. -/
def retentionStatus (y : Nat) (d : Date) : Nat :=
  if d ≤ keepUntil y then 0 else if d ≤ destroyBy y then 1 else 2

/-! ## Arts. 16 and 23 — automatic exchange -/

/-- Last day of the calendar quarter containing `d`. -/
def quarterEnd (d : Date) : Date :=
  let m := ((d.m + 2) / 3) * 3
  ⟨d.y, m, Date.daysInMonth d.y m⟩

/-- Same day of the next month, clamped to the end of that month. -/
def addOneMonth (d : Date) : Date :=
  let (y, m) := if d.m = 12 then (d.y + 1, 1) else (d.y, d.m + 1)
  ⟨y, m, Nat.min d.d (Date.daysInMonth y m)⟩

/-- Source: Lei 26/2020 [corpo] art. 16 n.º 2 (vigor 1900-01-01). Information on cross-border mechanisms received by
the AT on `received` is exchanged within one month of the end of that quarter. -/
def exchangeDeadline (received : Date) : Date := addOneMonth (quarterEnd received)

/-- Source: Lei 26/2020 [corpo] art. 16 n.º 4 (vigor 1900-01-01). The European Commission has access to the
disclosed information except items a), c) and h) of art. 15 n.º 1. -/
def commissionAccess (i : Item) : Bool :=
  !(i == .a_identification || i == .c_summary || i == .h_otherPersons)

/-- Source: Lei 26/2020 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Only cross-border mechanisms are exchanged with
the other Member States. -/
def exchanged (crossBorder : Bool) : Bool := crossBorder

/-- Source: Lei 26/2020 [corpo] art. 23 (vigor 2020-08-12). First exchange by the AT to the other Member States. -/
def firstExchangeBy : Date := ⟨2021, 4, 30⟩

/-! ## Art. 19 — coimas -/

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- The infractions of art. 19. -/
inductive Infraction where
  /-- n.º 1: missing / late communication under arts. 10, 12, 13, incl. the proof of arts. 10 n.ºs 6, 8 and
  12 n.ºs 4, 6. -/
  | communication
  /-- n.º 2: omissions or inaccuracies in the art. 15 n.º 1 information. -/
  | inaccuracy
  /-- n.º 3: missing / late clarification under art. 15 n.º 2. -/
  | clarification
  deriving DecidableEq, Repr

/-- Source: Lei 26/2020 [corpo] art. 19 n.ºs 1–3 (vigor 1900-01-01). Coima frames: 6 000–80 000 €,
2 000–60 000 €, 3 000–80 000 €. -/
def frame : Infraction → Frame
  | .communication => ⟨600000, 8000000⟩
  | .inaccuracy => ⟨200000, 6000000⟩
  | .clarification => ⟨300000, 8000000⟩

/-- Source: Lei 26/2020 [corpo] art. 19 n.º 4 (vigor 1900-01-01). For the art. 22 n.º 1 transitional disclosures the
same infractions are punished with both limits reduced to one fifth. -/
def applicableFrame (i : Infraction) (transitional : Bool) : Frame :=
  let f := frame i
  if transitional then ⟨f.min / 5, f.max / 5⟩ else f

/-- Source: Lei 26/2020 [corpo] art. 19 (vigor 1900-01-01). A coima amount is within the applicable frame. -/
def coimaLawful (i : Infraction) (transitional : Bool) (amount : Cents) : Bool :=
  let f := applicableFrame i transitional
  decide (f.min ≤ amount ∧ amount ≤ f.max)

/-- The one-fifth reduction is exact on every limit (no rounding question) and keeps every frame non-empty. -/
theorem reduction_exact (i : Infraction) :
    (frame i).min % 5 = 0 ∧ (frame i).max % 5 = 0 ∧
    (applicableFrame i true).min ≤ (applicableFrame i true).max := by
  cases i <;> decide

/-- The reduced transitional frame for a missing communication (1 200–16 000 €) overlaps the full frame
(6 000–80 000 €): an amount between 6 000 and 16 000 € is lawful under both. -/
theorem transitional_overlaps_full :
    coimaLawful .communication true 1000000 = true ∧ coimaLawful .communication false 1000000 = true ∧
    applicableFrame .communication true = ⟨120000, 1600000⟩ := by decide

/-! ## Art. 22 — transitional regime -/

/-- Source: Lei 26/2020 [corpo] art. 22 n.º 1 (vigor 2020-08-12). Cross-border mechanisms whose first step occurred
between 25 June 2018 and 30 June 2020 (inclusive) are reportable under the transitional regime. -/
def transitionalMechanism (crossBorder : Bool) (firstStep : Date) : Bool :=
  crossBorder && decide ((⟨2018, 6, 25⟩ : Date) ≤ firstStep ∧ firstStep ≤ ⟨2020, 6, 30⟩)

/-- Source: Lei 26/2020 [corpo] art. 22 n.º 1 (vigor 2020-08-12). Transitional disclosure deadline. -/
def transitionalDeadline : Date := ⟨2021, 2, 28⟩

/-- Source: Lei 26/2020 [corpo] art. 22 n.º 2 (vigor 2020-08-12). Under legal or contractual secrecy the
intermediary notifies the taxpayer by 1 December 2020. -/
def transitionalNoticeBy : Date := ⟨2020, 12, 1⟩

/-- Source: Lei 26/2020 [corpo] art. 22 n.º 2 (vigor 2020-08-12). The taxpayer discloses within 30 days of the
notice; if the intermediary is not informed within that window it discloses by 28 February 2021. -/
def transitionalTaxpayerDeadline (notice : Date) : Date := notice.addDays 30

/-- Source: Lei 26/2020 [corpo] art. 22 n.º 2 (vigor 2020-08-12). Whether the intermediary must disclose
subsidiarily (by `transitionalDeadline`). -/
def transitionalSubsidiary (secrecy : Bool) (notice : Date) (informedOn : Option Date) : Bool :=
  secrecy && match informedOn with
    | some d => !decide (d ≤ transitionalTaxpayerDeadline notice)
    | none => true

/-- Source: Lei 26/2020 [corpo] art. 22 n.º 3 (vigor 2020-08-12). The extra 10-day proof period of arts. 10 n.ºs 6,
8 and 12 n.ºs 4, 6 ends on 10 March 2021. -/
def transitionalProofDeadline : Date := ⟨2021, 3, 10⟩

/-- Art. 22 n.º 3 is exactly the art. 10 n.º 6 rule (deadline + 10 days) applied to 28 February 2021. -/
theorem art22_extra_consistent : proofDeadline transitionalDeadline = transitionalProofDeadline := by decide +kernel

/-- A timely notice (by 1 December 2020) gives the taxpayer a window ending by 31 December 2020, before the
intermediary's subsidiary deadline. -/
theorem transitional_windows_ordered :
    transitionalTaxpayerDeadline transitionalNoticeBy = ⟨2020, 12, 31⟩ ∧
    transitionalTaxpayerDeadline transitionalNoticeBy < transitionalDeadline := by decide +kernel

/-- Art. 23 matches art. 16 n.º 2: information received on the last transitional day is exchanged by 30 April 2021. -/
theorem art23_matches_art16 : exchangeDeadline transitionalDeadline = firstExchangeBy := by decide

/-- The art. 16 n.º 2 one-month exchange deadline for each quarter of 2021 (Q2 and Q3 end on day 30, so the deadline
is the 30th of the next month). -/
theorem exchange_deadlines_2021 :
    exchangeDeadline ⟨2021, 5, 10⟩ = ⟨2021, 7, 30⟩ ∧ exchangeDeadline ⟨2021, 12, 1⟩ = ⟨2022, 1, 31⟩ := by decide

end Law.Acts.Lei_26_2020.P007
