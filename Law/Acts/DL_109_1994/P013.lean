import Law.Common
import Law.Prazos.Counting

/-!
# DL 109/94 (prospecção, pesquisa, desenvolvimento e produção de petróleo), articles 2, 11, 12, 14, 15, 17, 20, 22,
# 25, 26, 28, 31–33, 35, 36, 39, 41, 48, 51, 53, 55, 63, 66

## Articles formalized
* 2: 90-day deadline for the GPEP notice of areas; 1:400000 map.
* 11, 17 n.º 2: who is admitted to the concurso (entity types, fitness, documents, provisional caução) and the direct
  negotiation variant without caução.
* 12: language, sealed envelope, deadline ≥ 90 days after the JOC notice; no proposals ⇒ concurso extinct.
* 14: 15 days to cure irregularities (else exclusion); 15 days to decide a reclamação.
* 15: lawful outcomes of the adjudication (most advantageous proposal, or no award if all unsatisfactory); 15 days
  to notify.
* 17: 90 (+60) days of negotiation; 15 days to submit the agreed proposal.
* 20: 15 days to submit the initialled draft contract; establishment duty after initialling.
* 22: initial term 8 years (+ up to two 1-year extensions); production term +25 years, extensions ≥ 3 years each,
  at most 15 years in all.
* 25, 26: prior-evaluation licence valid ≤ 6 months, no extension; ≤ 35 contiguous lots.
* 28: 30 days to ask clarifications; 15 days to issue the licence.
* 31, 32, 33: annual work plan deadlines (31 October; first plan 60 days; second-semester coverage), refusal within
  15 days or tacit approval, 30 days to resubmit; field-work projects ≥ 30 days in advance.
* 35: one exploration well per block per year from year 4, surplus credited to the following year; extension
  requests up to 90 days before the end of the period.
* 36: area restitution (≥ 50 % after year 5; ≥ 50 % at the end of year 8 when an extension is sought), block count,
  30-day notice, demarcated areas excluded from the computation.
* 39, 41, 48: plan approval 60 (+30) days, 30 days to regularise; demarcation within 5 years; abandonment.
* 51: progressive production tax by location.
* 53, 55: RS payment deadlines and the pro-rata first guia; fee guia payment term ≥ 30 days.
* 63: renunciation windows and notice.
* 66 n.º 5–6: lapse of the GPEP's confidentiality duty.

## Modelling choices and readings
* Day periods are counted continuously on day numbers (`Date.toDays`); the decree fixes no counting regime.
  Year/month periods use `Law.Prazos.addMonths`.
* Judgment facts (idoneidade, "mais vantajosa", "insatisfatórias", "justificadamente", "tecnicamente justificável")
  are `Bool` inputs.
* 51: quantities in tonnes of dehydrated oil measured at the wellhead (n.º 2); the price per tonne (n.º 3, free
  market average) is an input in cents. Tax is in units of 10⁻⁵ cent (`Cents × Rate`), unrounded.
* 35 n.º 3: the surplus of a year is the wells drilled beyond that year's own obligation and is credited only to the
  next year (not carried further).
* 36 n.º 6: demarcated areas are removed from the base on which the 50 % is computed.
* 53 n.º 2: "número de meses que decorra entre a data da assinatura e o final do ano" is read either as whole
  months (a started month does not count) or as started months; `firstGuia_readings_differ` gives the cases.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Notes (not findings)
* 51 a) is cheaper offshore-shallow (b) than onshore below 1 700 000 t and dearer above
  (`shallow_le_onshore_iff`); a policy choice, not an error.
* 63 n.º 1 a)–b) open renunciation windows only at year ends "do prazo inicial", c) only in the production term:
  read literally, the end of the first extension year (art. 22 n.º 2) is not a window (`no_window_in_extension`).
  Harmless (the concessionaire asked for the extension and the term ends a year later).
* 36 n.º 3 ("blocos retidos ... não pode exceder o número de blocos existentes antes") is encoded as written.
* 20 n.º 1 cites "17.º, n.º 4" for the despacho de atribuição; the despacho is in 17 n.º 5. Drafting slip.
* 53 calls the charge "RS": renda de superfície (art. 52, read for the name only); its amount is an input.

## Left out
Content of the area notice (2 n.ºs 1–2), the evaluation factors (15 n.º 2) beyond the judgment input, the recurso
(14 n.º 3), field-work definitions (33 n.ºs 1, 4), area polygons (36 n.º 4), the tax collection procedure (53 n.ºs 3–4,
55 n.º 2), supervision competence (66 n.ºs 1–4, 7–8).
-/

namespace Law.Acts.DL_109_1994.P013

open Law Law.Prazos

/-! ## Article 2 -/

/-- Source: DL 109/1994 [corpo] art. 2 n.ºs 1, 3 (vigor 1900-01-01). The GPEP must publish the notice of areas within
90 days of the decree's entry into force (`entry`, day number); the areas are shown on a 1:400000 map. -/
def areaNoticeDeadline (entry : Nat) : Nat := entry + 90
def areaMapScaleDenominator : Nat := 400000

/-! ## Articles 11 and 17 n.º 2 -/

inductive EntityKind | sociedadeComercial | ace | aeie | other
  deriving DecidableEq, Repr

structure Candidacy where
  kind : EntityKind
  technicalFitness : Bool      -- n.º 1, judged on the n.º 3 evidence
  financialFitness : Bool
  bankDeclarations : Bool      -- n.º 3
  balanceSheets3y : Bool
  priorExperienceInfo : Bool
  legalExistenceCert : Bool    -- n.º 4 a)
  workProgramme : Bool         -- n.º 4 b), with costs and financing
  provisionalBond : Bool       -- n.º 4 c), art. 74

/-- Source: DL 109/1994 [corpo] art. 11 (vigor 1900-01-01). Admission to the concurso: a commercial company, ACE or
AEIE that proves technical and economic-financial fitness by the n.º 3 evidence and supplies the n.º 4 documents,
including the provisional caução. -/
def admittedToConcurso (c : Candidacy) : Bool :=
  c.kind != .other && c.technicalFitness && c.financialFitness && c.bankDeclarations && c.balanceSheets3y &&
  c.priorExperienceInfo && c.legalExistenceCert && c.workProgramme && c.provisionalBond

/-- Source: DL 109/1994 [corpo] art. 17 n.º 2 (vigor 1900-01-01). A direct-negotiation request is instructed as under
art. 11 except that the provisional caução is not required. -/
def directRequestComplete (c : Candidacy) : Bool :=
  admittedToConcurso { c with provisionalBond := true }

/-- The caução is the only difference between the two routes. -/
theorem direct_differs_only_by_bond (c : Candidacy) (h : c.provisionalBond = true) :
    directRequestComplete c = admittedToConcurso c := by
  cases c; simp_all [directRequestComplete]

/-! ## Article 12 -/

inductive ProposalLanguage | portuguese | otherWithTranslation | otherNoTranslation
  deriving DecidableEq, Repr

/-- Source: DL 109/1994 [corpo] art. 12 n.º 1 (vigor 1900-01-01). The concurso deadline must be at least 90 days after
the notice in the JOC. -/
def concursoDeadlineLawful (joPublished deadline : Nat) : Bool := decide (joPublished + 90 ≤ deadline)

/-- Source: DL 109/1994 [corpo] art. 12 n.º 1 (vigor 1900-01-01). A proposal is formally receivable if in Portuguese
(or translated), in a sealed envelope, delivered at the GPEP by the deadline. -/
def proposalReceivable (lang : ProposalLanguage) (sealed : Bool) (delivered deadline : Nat) : Bool :=
  lang != .otherNoTranslation && sealed && decide (delivered ≤ deadline)

/-- Source: DL 109/1994 [corpo] art. 12 n.º 3 (vigor 1900-01-01). With no proposals the concurso is extinct. -/
def concursoExtinct (numProposals : Nat) : Bool := numProposals == 0

/-! ## Article 14 -/

/-- Source: DL 109/1994 [corpo] art. 14 n.º 1 (vigor 1900-01-01). A notified candidate is excluded unless it cures the
irregularity within 15 days of receiving the notification (`cured` = day of cure, if any). -/
def excludedForIrregularity (notificationReceived : Nat) (cured : Option Nat) : Bool :=
  match cured with
  | none => true
  | some d => decide (notificationReceived + 15 < d)

/-- Source: DL 109/1994 [corpo] art. 14 n.º 2 (vigor 1900-01-01). The jury decides a reclamação within 15 days of its
filing. -/
def complaintDecisionDeadline (filed : Nat) : Nat := filed + 15

/-! ## Article 15 -/

inductive AwardDecision | award (most_advantageous : Bool) | noAward
  deriving DecidableEq, Repr

/-- Source: DL 109/1994 [corpo] art. 15 n.ºs 3, 5 (vigor 1900-01-01). The minister may award only to the proposal judged
most advantageous, or award none if he finds all proposals unsatisfactory under the n.º 2 criteria. -/
def awardLawful (d : AwardDecision) (allUnsatisfactory : Bool) : Bool :=
  match d with
  | .award best => best
  | .noAward => allUnsatisfactory

/-- Source: DL 109/1994 [corpo] art. 15 n.º 6 (vigor 1900-01-01). The decision is notified to all candidates within 15
days of the despacho. -/
def awardNoticeDeadline (despacho : Nat) : Nat := despacho + 15

/-! ## Article 17 -/

/-- Source: DL 109/1994 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Negotiations end 90 days after the request, or 150
days if the GPEP extends them by 60. -/
def negotiationDeadline (requested : Nat) (extended : Bool) : Nat :=
  requested + 90 + (if extended then 60 else 0)

/-- Source: DL 109/1994 [corpo] art. 17 n.º 4 (vigor 1900-01-01). An agreed proposal goes to the minister within 15 days
of the end of negotiations. -/
def negotiatedSubmissionDeadline (concluded : Nat) : Nat := concluded + 15

/-! ## Article 20 -/

/-- Source: DL 109/1994 [corpo] art. 20 n.ºs 2–3 (vigor 1900-01-01). The initialled draft contract goes to ministerial
approval within at most 15 days (counted from initialling); from initialling the future concessionaire must set up an
establishment in Portugal. -/
def draftSubmissionDeadline (initialled : Nat) : Nat := initialled + 15
def mustHaveEstablishment (initialled today : Nat) : Bool := decide (initialled ≤ today)

/-! ## Article 22 -/

/-- Source: DL 109/1994 [corpo] art. 22 n.ºs 1–2 (vigor 1900-01-01). End of the initial term: 8 years from signature,
plus one year for each extension granted (at most two). -/
def initialTermEnd (signed : Date) (extensions : Nat) : Date := addMonths signed (12 * (8 + min extensions 2))

/-- Source: DL 109/1994 [corpo] art. 22 n.º 5 (vigor 1900-01-01). Extensions of the production term: each ≥ 3 years,
together ≤ 15 years. -/
def productionExtensionsValid (exts : List Nat) : Bool :=
  exts.all (fun e => 3 ≤ e) && decide (exts.foldr (· + ·) 0 ≤ 15)

/-- Source: DL 109/1994 [corpo] art. 22 n.ºs 3–5 (vigor 1900-01-01). End of the production term for the area under an
approved development plan: 25 years from approval, plus valid extensions. -/
def productionTermEnd (approved : Date) (exts : List Nat) : Date :=
  addMonths approved (12 * (25 + exts.foldr (· + ·) 0))

/-- At most five production-term extensions fit in the 15-year cap. -/
theorem at_most_five_extensions (exts : List Nat) (h : productionExtensionsValid exts = true) :
    exts.length ≤ 5 := by
  simp only [productionExtensionsValid, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  obtain ⟨h1, h2⟩ := h
  have key : ∀ l : List Nat, (∀ x ∈ l, 3 ≤ x) → 3 * l.length ≤ l.foldr (· + ·) 0 := by
    intro l; induction l with
    | nil => simp
    | cons a t ih =>
      intro hl
      have ha := hl a (by simp)
      have ht := ih (fun x hx => hl x (by simp [hx]))
      simp [List.foldr, List.length]; omega
  have := key exts h1; omega

/-- The production term never exceeds 40 years from approval. -/
theorem production_term_le_40y (exts : List Nat) (h : productionExtensionsValid exts = true) :
    25 + exts.foldr (· + ·) 0 ≤ 40 := by
  simp only [productionExtensionsValid, Bool.and_eq_true, decide_eq_true_eq] at h; omega

/-! ## Articles 25, 26 -/

/-- Source: DL 109/1994 [corpo] art. 25 (vigor 1900-01-01). The prior-evaluation licence is valid at most six months
from issue and cannot be extended. -/
def evaluationLicenceValid (issued today : Date) : Bool :=
  decide (issued.toDays ≤ today.toDays) && decide (today.toDays ≤ (addMonths issued 6).toDays)

/-- Source: DL 109/1994 [corpo] art. 26 (vigor 1900-01-01). The licence area is made of contiguous lots (each sharing a
side) and at most 35 of them. -/
def evaluationAreaValid (lots : Nat) (contiguousSharingSide : Bool) : Bool :=
  contiguousSharingSide && decide (1 ≤ lots) && decide (lots ≤ 35)

/-! ## Article 28 -/

/-- Source: DL 109/1994 [corpo] art. 28 n.ºs 1, 3 (vigor 1900-01-01). The GPEP may ask for clarifications within 30 days
of receipt; it issues the licence within 15 days of the minister's authorisation. -/
def clarificationRequestDeadline (received : Nat) : Nat := received + 30
def licenceIssueDeadline (authorised : Nat) : Nat := authorised + 15

/-! ## Articles 31–33 -/

/-- Source: DL 109/1994 [corpo] art. 31 n.º 1 (vigor 1900-01-01). The annual plan for year `y` is due by 31 October of
year `y - 1`. -/
def annualPlanDeadline (y : Nat) : Date := ⟨y - 1, 10, 31⟩

/-- Source: DL 109/1994 [corpo] art. 31 n.ºs 2–3 (vigor 1900-01-01). The first plan is due within 60 days of
signature; if signed in the second semester it covers the rest of that year and the next year. Returns (deadline day,
years covered). -/
def firstPlan (signed : Date) : Nat × List Nat :=
  (signed.toDays + 60, if 7 ≤ signed.m then [signed.y, signed.y + 1] else [signed.y])

/-- Source: DL 109/1994 [corpo] art. 32 n.ºs 1–4 (vigor 1900-01-01). The GPEP may refuse only for breach of law or
contract, notifying with reasons within 15 days of receipt; otherwise the plan is tacitly approved. `refusalNotified`
is the day of notice, if any. -/
def refusalLawful (breachOfLawOrContract : Bool) (received : Nat) (refusalNotified : Nat) : Bool :=
  breachOfLawOrContract && decide (refusalNotified ≤ received + 15)
def planTacitlyApproved (received today : Nat) (refusalNotified : Option Nat) : Bool :=
  decide (received + 15 < today) &&
    match refusalNotified with
    | none => true
    | some r => decide (received + 15 < r)

/-- Source: DL 109/1994 [corpo] art. 32 n.º 3 (vigor 1900-01-01). After a refusal, the new or rectified plan is due
within 30 days of the refusal notice. -/
def resubmissionDeadline (refusalNotified : Nat) : Nat := refusalNotified + 30

/-- Source: DL 109/1994 [corpo] art. 33 n.ºs 2–3 (vigor 1900-01-01). Field work may start only if its project was
submitted to the GPEP at least 30 days before. -/
def fieldWorkMayStart (projectSubmitted : Option Nat) (start : Nat) : Bool :=
  match projectSubmitted with
  | none => false
  | some s => decide (s + 30 ≤ start)

/-! ## Article 35 -/

/-- Source: DL 109/1994 [corpo] art. 35 n.º 2 (vigor 1900-01-01). Minimum wells per block in year `y` of the initial
period: one from the 4th year inclusive. -/
def wellObligation (y : Nat) : Nat := if 4 ≤ y then 1 else 0

/-- Source: DL 109/1994 [corpo] art. 35 n.ºs 2–3 (vigor 1900-01-01). A block's yearly obligation is met if the wells
of the year plus the previous year's surplus (beyond its own obligation) reach the obligation. `wells y` is the count
of wells started in year `y`. -/
def yearCompliant (wells : Nat → Nat) (y : Nat) : Bool :=
  decide (wellObligation y ≤ wells y + (wells (y - 1) - wellObligation (y - 1)))

def initialPeriodCompliant (wells : Nat → Nat) (lastYear : Nat) : Bool :=
  (List.range lastYear).all (fun i => yearCompliant wells (i + 1))

/-- A well drilled in year 3 already counts for year 4. -/
theorem year3_counts_for_year4 :
    yearCompliant (fun y => if y = 3 then 1 else 0) 4 = true := by decide

/-- The surplus carries one year only: three wells in year 4 and none after leave year 6 unmet. -/
theorem surplus_one_year_only :
    yearCompliant (fun y => if y = 4 then 3 else 0) 5 = true ∧
    yearCompliant (fun y => if y = 4 then 3 else 0) 6 = false := by decide

/-- Source: DL 109/1994 [corpo] art. 35 n.ºs 4–5 (vigor 1900-01-01). An extension (first: of the initial term; second:
of the first extension) must be requested at least 90 days before the period ends; the first needs works that could
justifiably not be finished, the second a need to support a development plan. -/
def extensionRequestTimely (periodEnd request : Nat) : Bool := decide (request + 90 ≤ periodEnd)
def extensionGround (second worksUnfinishedJustified neededForDevelopmentPlan : Bool) : Bool :=
  if second then neededForDevelopmentPlan else worksUnfinishedJustified

/-! ## Article 36 -/

/-- Source: DL 109/1994 [corpo] art. 36 n.ºs 1, 2, 6 (vigor 1994-05-31). At least 50 % of the base area must be
restituted, the base excluding areas demarcated for development and production. Areas in any common unit. -/
def restitutionSufficient (baseArea demarcated restituted : Nat) : Bool :=
  decide (baseArea - demarcated ≤ 2 * restituted)

/-- Source: DL 109/1994 [corpo] art. 36 n.ºs 1, 2 (vigor 1994-05-31). When restitution is due: after year 5 unless the
concessionaire renounces; at the end of year 8 only if it intends to request the extension of art. 35 n.º 4. -/
def restitutionDue (yearEnd : Nat) (renounced intendsExtension : Bool) : Bool :=
  (yearEnd == 5 && !renounced) || (yearEnd == 8 && intendsExtension)

/-- Source: DL 109/1994 [corpo] art. 36 n.ºs 3, 5 (vigor 1994-05-31). The restitution is lawful if the retained blocks
do not exceed the blocks before, and the written notice reached the GPEP at least 30 days before the date. -/
def restitutionFormalOK (blocksBefore blocksRetained noticeDay restitutionDay : Nat) : Bool :=
  decide (blocksRetained ≤ blocksBefore) && decide (noticeDay + 30 ≤ restitutionDay)

/-- With no demarcated areas, two minimal restitutions leave at most a quarter of the initial area (rounded up). -/
theorem two_restitutions_quarter (a r1 r2 : Nat) (h1 : restitutionSufficient a 0 r1 = true) (hr1 : r1 ≤ a)
    (h2 : restitutionSufficient (a - r1) 0 r2 = true) :
    4 * (a - r1 - r2) ≤ a := by
  simp [restitutionSufficient] at h1 h2; omega

/-! ## Articles 39, 41, 48 -/

/-- Source: DL 109/1994 [corpo] art. 39 n.ºs 1, 3 (vigor 1900-01-01). The GPEP decides a development plan (or an
amendment) within 60 days of receipt, exceptionally 90 if extended with timely notice. -/
def planDecisionDeadline (received : Nat) (extended : Bool) : Nat := received + 60 + (if extended then 30 else 0)

/-- Source: DL 109/1994 [corpo] art. 39 n.º 2 (vigor 1900-01-01). Missing documents are supplied within 30 days of the
notification. -/
def planRegularisationDeadline (notified : Nat) : Nat := notified + 30

/-- Source: DL 109/1994 [corpo] art. 41 (vigor 1900-01-01). Definitive demarcation within five years of plan approval,
or by the date of an extension the GPEP authorises when technically justified. -/
def demarcationDeadline (approved : Date) (authorisedExtension : Option Date) : Date :=
  match authorisedExtension with
  | some e => e
  | none => addMonths approved 60

/-- Source: DL 109/1994 [corpo] art. 48 n.ºs 2–3 (vigor 1900-01-01). The GPEP submits its opinion within 30 days of
receipt; abandonment takes effect 60 days after the approval is communicated. -/
def abandonmentOpinionDeadline (received : Nat) : Nat := received + 30
def abandonmentEffective (approvalCommunicated : Nat) : Nat := approvalCommunicated + 60

/-! ## Article 51 -/

inductive FieldLocation | onshoreOrInland | offshoreTo200m | offshoreBeyond200m
  deriving DecidableEq, Repr

/-- Source: DL 109/1994 [corpo] art. 51 n.º 1 (vigor 1994-05-31). Tax base in tonne·milli-percent for an annual
production of `q` tonnes: a) 0 up to 300 000 t, 6 % from 300 000 to 500 000 t, 9 % above; b) 0 up to 500 000 t, 10 %
above; c) exempt. -/
def taxUnits : FieldLocation → Nat → Nat
  | .onshoreOrInland, q => (min q 500000 - 300000) * 6000 + (q - 500000) * 9000
  | .offshoreTo200m, q => (q - 500000) * 10000
  | .offshoreBeyond200m, _ => 0

/-- Source: DL 109/1994 [corpo] art. 51 n.ºs 1–4 (vigor 1994-05-31). Annual tax on a field (units of 10⁻⁵ cent):
liquid oil only (natural gas and its condensate are not taxed), valued at the free-market average price per tonne. -/
def productionTax (loc : FieldLocation) (isLiquidOil : Bool) (tonnes : Nat) (pricePerTonne : Cents) : Int :=
  if isLiquidOil then pricePerTonne * (taxUnits loc tonnes : Int) else 0

/-- No cliff: each extra tonne adds at most 10 % of its value, and the tax never falls as production rises. -/
theorem tax_marginal_bounded (loc : FieldLocation) (q : Nat) :
    taxUnits loc q ≤ taxUnits loc (q + 1) ∧ taxUnits loc (q + 1) ≤ taxUnits loc q + 10000 := by
  cases loc <;> simp only [taxUnits] <;> omega

/-- Shallow-offshore fields pay no more than onshore fields exactly up to 1 700 000 t. -/
theorem shallow_le_onshore_iff (q : Nat) :
    taxUnits .offshoreTo200m q ≤ taxUnits .onshoreOrInland q ↔ q ≤ 1700000 := by
  simp only [taxUnits]; omega

/-! ## Articles 53, 55 -/

/-- Source: DL 109/1994 [corpo] art. 53 n.º 1 (vigor 1900-01-01). The RS guia is issued in January; payment is due
within 15 days of its delivery to the concessionaire. -/
def rsGuiaIssuedOnTime (issued : Date) : Bool := issued.m == 1
def rsPaymentDeadline (guiaDelivered : Nat) : Nat := guiaDelivered + 15

/-- Source: DL 109/1994 [corpo] art. 53 n.º 2 (vigor 1900-01-01). The first guia is processed within 30 days of
signature. -/
def firstGuiaDeadline (signed : Nat) : Nat := signed + 30

/-- Source: DL 109/1994 [corpo] art. 53 n.º 2 (vigor 1900-01-01). Months counted for the first guia: whole months
from signature to year end (a started month does not count), or started months. -/
def firstGuiaMonthsWhole (signed : Date) : Nat := 12 - signed.m + (if signed.d = 1 then 1 else 0)
def firstGuiaMonthsStarted (signed : Date) : Nat := 13 - signed.m

/-- Source: DL 109/1994 [corpo] art. 53 n.º 2 (vigor 1900-01-01). First RS, pro rata: annual RS × months / 12, kept
exact in twelfths of a cent. -/
def firstGuiaTwelfths (annualRS : Cents) (months : Nat) : Int := annualRS * months

/-- The two month counts agree exactly when the contract is signed on the 1st of a month. -/
theorem firstGuia_readings_differ (s : Date) (hm : 1 ≤ s.m ∧ s.m ≤ 12) :
    firstGuiaMonthsWhole s = firstGuiaMonthsStarted s ↔ s.d = 1 := by
  unfold firstGuiaMonthsWhole firstGuiaMonthsStarted
  by_cases h : s.d = 1 <;> simp [h] <;> omega

/-- Source: DL 109/1994 [corpo] art. 55 n.º 1 (vigor 1900-01-01). The payment period fixed in a fee guia is lawful only
if not less than 30 days. -/
def feeGuiaTermLawful (termDays : Nat) : Bool := decide (30 ≤ termDays)

/-! ## Article 63 -/

/-- When the renunciation is to take effect. -/
inductive RenunciationPoint
  | endOfInitialYear (k : Nat)   -- end of year k of the initial term (art. 22 n.º 1, 8 years)
  | endOfExtensionYear (k : Nat) -- end of extension year k (art. 22 n.º 2)
  | duringProduction
  deriving DecidableEq, Repr

/-- Source: DL 109/1994 [corpo] art. 63 n.º 1 (vigor 1900-01-01). Renunciation windows: end of year 3 of the initial
term, end of each later year of it, or any time in the production term. -/
def renunciationWindow : RenunciationPoint → Bool
  | .endOfInitialYear k => decide (3 ≤ k) && decide (k ≤ 8)
  | .endOfExtensionYear _ => false
  | .duringProduction => true

/-- Source: DL 109/1994 [corpo] art. 63 n.ºs 2–3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Notice to the GPEP: at least 30 days before the date in the
initial term; at least one year before effect in the production term. -/
def renunciationNoticeOK (p : RenunciationPoint) (notice effective : Date) : Bool :=
  match p with
  | .duringProduction => decide (notice.toDays ≤ (mesesAntes effective 12).toDays)
  | _ => decide (notice.toDays + 30 ≤ effective.toDays)

/-- Notice on 29 February 2028 for 28 February 2029: the last day was 28 February 2028. -/
example : renunciationNoticeOK .duringProduction ⟨2028, 2, 29⟩ ⟨2029, 2, 28⟩ = false := by decide

/-- Source: DL 109/1994 [corpo] art. 63 n.ºs 4–6 (vigor 1900-01-01). A renunciation is lawful in a window with due
notice and, if partial, respecting the delimitation criteria of art. 36 n.ºs 3–4; a total one extinguishes the
contract (on the effective date, until which all obligations bind). -/
def renunciationLawful (p : RenunciationPoint) (notice effective : Date) (total delimitationOK : Bool) : Bool :=
  renunciationWindow p && renunciationNoticeOK p notice effective && (total || delimitationOK)
def contractExtinguishedByRenunciation (lawful total : Bool) : Bool := lawful && total

/-- Literal reading: no window at the end of an extension year (see header note). -/
theorem no_window_in_extension (k : Nat) (n e : Date) (t d : Bool) :
    renunciationLawful (.endOfExtensionYear k) n e t d = false := by
  simp [renunciationLawful, renunciationWindow]

/-- The earliest window (end of year 3) precedes the first drilling year (year 4, art. 35 n.º 2). -/
theorem can_renounce_before_drilling : renunciationWindow (.endOfInitialYear 3) = true ∧ wellObligation 3 = 0 := by
  decide

/-! ## Article 66 -/

/-- Source: DL 109/1994 [corpo] art. 66 n.ºs 5–6 (vigor 1900-01-01). Information received by the GPEP is confidential
until five years after receipt or the earlier extinction of the licence or contract; general information (geological
mapping, statistics) never is. -/
def confidential (received today : Date) (extinction : Option Date) (general : Bool) : Bool :=
  let lapse := match extinction with
    | some e => min (addMonths received 60).toDays e.toDays
    | none => (addMonths received 60).toDays
  !general && decide (today.toDays < lapse)

/-- Confidentiality never outlasts five years from receipt. -/
theorem confidential_le_5y (r t : Date) (e : Option Date) (g : Bool)
    (h : (addMonths r 60).toDays ≤ t.toDays) : confidential r t e g = false := by
  unfold confidential
  cases e <;> simp <;> omega

end Law.Acts.DL_109_1994.P013
