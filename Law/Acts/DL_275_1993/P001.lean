import Law.Common

/-!
# DL 275/1993 (direitos reais de habitação periódica / habitação turística) — batch 001

Articles formalized: 3, 4, 5, 10, 11, 13-A, 16, 17, 18, 22, 23, 24, 30, 31, 34, 35, 37, 40, 41, 42, 45, 47, 48, 49.
Triaged: none.

Modelling choices and readings:
* Dates are `Law.Date`. Periods "de N dias seguidos" run from the day after the trigger: the last admissible day is
  `trigger + N` (the trigger day itself is not counted). Calendar months/years are added with `addMonths`, which clamps the
  day to the length of the target month (2024-02-29 + 12 months = 2025-02-28).
* "Decorridos N dias" / "no prazo de N dias" after a trigger day `d`, checked on day `t`: the period has elapsed
  iff `d + N < t` (see `elapsed`). Plain day counts (`Nat`) are used where only a difference matters (arts. 5, 10).
* Judgment facts ("motivo", "excessiva ou insuficiente", "proporcional à fruição", "gravidade", coherent urban set,
  "idoneidade") are Boolean inputs, never decided here.
* Art. 4: alínea f) is revoked, so alínea g) ("requisitos previstos na alínea anterior") has no live antecedent; the
  requirement is read as the n.º 3 requirement (situação líquida ≥ 25 % do activo total líquido). Units under
  HRP still count as "afectas à exploração turística" (n.º 5), i.e. they stay in the denominator of alínea b).
  The percentage in b) can be replaced by a ministerial decision only if all four cumulative conditions of n.º 2 hold.
* Art. 5 n.º 3/5: the 30-day silence period is read as *suspended* (not restarted) from the day the Turismo de Portugal
  asks for missing documents until the file is complete; a request made after the 10-day window does not suspend.
* Art. 16: n.º 1 b) applies only when both the contract delivery and the form delivery are known and the later of them
  is after the contract date. The one-year-plus-14-days limit of n.º 3 a) is anchored at the contract date (alínea a)).
  n.º 3 b) is counted from the later signature date. Late supply of the missing items (n.º 4) after the cap does not
  reopen the right.
* "Maioria": art. 24 n.º 1 "maioria dos votos dos titulares presentes" is read as an absolute majority of the votes
  present; art. 35 n.º 7 "maioria simples" as more votes for than against; arts. 31 n.º 4, 37 n.º 1 and 41 count against
  all votes of the rights transmitted ("constituídos" in art. 34 n.º 7 is read the same way). Thresholds
  "5 %", "dois terços" are read as "at least".
* Art. 34 n.º 4: "no 1.º trimestre de cada ano" is read as qualifying the meeting date.
* Art. 40 and art. 37: the cross-reference of art. 40 n.º 1 to the deliberation of art. 36 n.º 1 is the dismissal
  deliberation, which art. 37 n.º 1 makes subject to a two-thirds majority; both are modelled.

Findings: none. (The apparent tension between art. 35 n.º 7 "maioria simples" and the stricter majorities elsewhere is
resolved by the specific rules; `absolute_implies_simple` and `majority_readings_differ` only fix the readings.)
Left out: ranking of the credit privilege of art. 23 n.º 1 beyond the order of claims; arts. 7 n.º 2, 9, 13, 25, 32-33,
36, 38-39, 47-A that are referred to but outside this batch.
-/

namespace Law.Acts.DL_275_1993.P001

open Law

/-! ## Helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months, clamping the day to the target month's length. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) - k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The later of two dates. -/
def laterOf (a b : Date) : Date := if a.toDays ≤ b.toDays then b else a

/-- A period of `n` days after day `start` has elapsed on day `today`. -/
def elapsed (start today : Date) (n : Nat) : Bool := decide (start.toDays + n < today.toDays)

/-! ## Art. 3 — Duração -/

/-- Source: DL 275/1993 [corpo] art. 3 n.º 1 (vigor 2011-04-09). The right is perpetual unless a limit is fixed; a fixed
limit must be at least one year from the constitution date, or from the opening date if the resort is still under
construction. `limitEnd = none` means perpetual. -/
def durationLimitValid (limitEnd : Option Date) (constitution opening : Date) (underConstruction : Bool) : Bool :=
  match limitEnd with
  | none => true
  | some e =>
    let s := if underConstruction then opening else constitution
    decide ((addMonths s 12).toDays ≤ e.toDays)

/-- A time period within one year. -/
structure Period where
  startD : Date
  endD : Date

/-- Length in days (end minus start). -/
def Period.len (p : Period) : Nat := p.endD.toDays - p.startD.toDays

/-- Source: DL 275/1993 [corpo] art. 3 n.º 3 (vigor 2011-04-09). All the time periods of the year have the same duration. -/
def periodsEqualLength (ps : List Period) : Bool :=
  match ps with
  | [] => true
  | p :: rest => rest.all (fun q => q.len == p.len)

/-- Source: DL 275/1993 [corpo] art. 3 n.º 2 e 4 (vigor 2011-04-09). Each period lies in one civil year, except that the
last period of the year (last in the list) may end in the following civil year. -/
def periodsFitCalendar : List Period → Bool
  | [] => true
  | [p] => p.endD.y == p.startD.y || p.endD.y == p.startD.y + 1
  | p :: rest => p.endD.y == p.startD.y && periodsFitCalendar rest

/-- Source: DL 275/1993 [corpo] art. 3 n.º 5 (vigor 2011-04-09). For each accommodation unit the owner reserves (at least)
seven consecutive days a year for repairs, upkeep, cleaning and common purposes. -/
def maintenanceReserveOk (consecutiveDaysReservedPerUnit : Nat) : Bool := decide (7 ≤ consecutiveDaysReservedPerUnit)

/-! ## Art. 4 — Condições de exploração -/

/-- Source: DL 275/1993 [corpo] art. 4 n.º 2 (vigor 2011-04-09). Conditions for a government decision to change the
percentage of art. 4 n.º 1 b): the four cumulative requirements a) to d). -/
structure PercentException where
  decisionTaken : Bool
  newPercent : Nat
  contractualGuaranteeOfTouristUse : Bool
  regionalDevelopment : Bool
  employmentImpact : Bool
  fiveStars : Bool

/-- Source: DL 275/1993 [corpo] art. 4 n.º 1 b) e n.º 2 (vigor 2011-04-09). The percentage (default 30) of tourist units
that must stay free of HRP and tourist housing rights; replaced by the decision only if all four conditions of n.º 2 hold. -/
def effectivePercent (e : PercentException) : Nat :=
  if e.decisionTaken && e.contractualGuaranteeOfTouristUse && e.regionalDevelopment && e.employmentImpact && e.fiveStars
  then e.newPercent else 30

/-- Source: DL 275/1993 [corpo] art. 4 n.º 1 b) e n.º 5 (vigor 2011-04-09). At least `pct` % of the units affected to
tourist exploitation (this includes the units subject to HRP, n.º 5) carry no HRP or tourist housing rights. -/
def freeShareOk (freeUnits touristUnits pct : Nat) : Bool := decide (pct * touristUnits ≤ freeUnits * 100)

/-- Source: DL 275/1993 [corpo] art. 4 n.º 1 b) e n.º 4 (vigor 2011-04-09). If the project is built in phases the
percentage applies to each phase: each entry is (free units, tourist units). -/
def phasesFreeShareOk (phases : List (Nat × Nat)) (pct : Nat) : Bool :=
  phases.all (fun p => freeShareOk p.1 p.2 pct)

/-- Source: DL 275/1993 [corpo] art. 4 n.º 1 c) (vigor 2011-04-09). Physical coverage: normally all of one or more
properties; hotel-apartments and tourist apartments need only a majority (more than half) of the units of one or more
buildings, at least 10 units, forming a coherent urban set. -/
def coverageOk (apartmentType : Bool) (coversWholeProperties : Bool) (unitsOccupied unitsInBuildings : Nat)
    (coherentSet : Bool) : Bool :=
  if apartmentType then
    decide (unitsInBuildings < 2 * unitsOccupied) && decide (10 ≤ unitsOccupied) && coherentSet
  else coversWholeProperties

/-- Source: DL 275/1993 [corpo] art. 4 n.º 1 d) (vigor 2011-04-09). In hotel-apartments and tourist apartments the units
must be contiguous and functionally independent. -/
def contiguityOk (apartmentType contiguousAndIndependent : Bool) : Bool := !apartmentType || contiguousAndIndependent

/-- Source: DL 275/1993 [corpo] art. 4 n.º 1 e) (vigor 2011-04-09). A single owner; and, if the building is in horizontal
property, the title guarantees HRP holders use of the common installations and equipment. -/
def ownershipOk (singleOwner horizontalProperty titleGuaranteesCommonUse : Bool) : Bool :=
  singleOwner && (!horizontalProperty || titleGuaranteesCommonUse)

/-- Source: DL 275/1993 [corpo] art. 4 n.º 1 a) (vigor 2011-04-09). Units independent, distinct and isolated, each with
its own exit to a common part or the public road. -/
def unitsIndependentOk (independentDistinctIsolated ownExit : Bool) : Bool := independentDistinctIsolated && ownExit

/-- Source: DL 275/1993 [corpo] art. 4 n.º 1 g) e n.º 3 (vigor 2011-04-09). If the resort is operated under a cession
there must be a single cessionary, whose equity is at least 25 % of total net assets. -/
def cessionaryOk (hasCession singleCessionary : Bool) (equity totalNetAssets : Int) : Bool :=
  !hasCession || (singleCessionary && decide (25 * totalNetAssets ≤ 100 * equity))

/-- A lower required percentage never makes compliance harder. -/
theorem freeShare_antitone (free tour p q : Nat) (h : q ≤ p) (hp : freeShareOk free tour p = true) :
    freeShareOk free tour q = true := by
  simp only [freeShareOk, decide_eq_true_eq] at *
  exact Nat.le_trans (Nat.mul_le_mul_right _ h) hp

/-- Without five stars the default 30 % always applies (art. 4 n.º 2 d)). -/
theorem no_five_stars_default (e : PercentException) (h : e.fiveStars = false) : effectivePercent e = 30 := by
  simp [effectivePercent, h]

/-- Phases (n.º 4): a resort that meets 30 % overall can fail it in a phase. Phase 1: 10 tourist units, none free;
phase 2: 10 tourist units, all free. -/
theorem phases_stricter_than_whole :
    freeShareOk 10 20 30 = true ∧ phasesFreeShareOk [(0, 10), (10, 10)] 30 = false := by decide

/-! ## Art. 5 — Comunicação prévia -/

/-- Source: DL 275/1993 [corpo] art. 5 n.º 2 (vigor 2011-04-09). Which items of the prior communication were supplied
(one flag per alínea; there is no alínea k). -/
structure PriorCommunication where
  ownersOfResort : Bool          -- a)
  ownerOfUnits : Bool            -- b)
  resortAndRegistry : Bool       -- c)
  classification : Bool          -- d) provisional if not yet operating, definitive after 2 months open
  horizontalPropertyTitle : Bool -- e)
  constructionLicence : Bool     -- f) only if still under construction
  liensAndEncumbrances : Bool    -- g)
  plannedOpeningDate : Bool      -- h)
  unitsDescription : Bool        -- i)
  unitCountAndShare : Bool       -- j)
  commonFacilities : Bool        -- l)
  rightsCountAndLimit : Bool     -- m)
  relativeValue : Bool           -- n)
  periodicPaymentCriterion : Bool -- o)
  periodStartEnd : Bool          -- p)
  holdersPowers : Bool           -- q)
  holdersDuties : Bool           -- r)
  ownerPowersDuties : Bool       -- s)
  maxCapacity : Bool             -- t)

/-- Source: DL 275/1993 [corpo] art. 5 n.º 1 e 2 (vigor 2011-04-09). The prior communication to Turismo de Portugal
must contain every item a) to t); the construction licence (f) is required only for a resort still under construction. -/
def communicationComplete (c : PriorCommunication) (underConstruction : Bool) : Bool :=
  c.ownersOfResort && c.ownerOfUnits && c.resortAndRegistry && c.classification && c.horizontalPropertyTitle &&
  (!underConstruction || c.constructionLicence) && c.liensAndEncumbrances && c.plannedOpeningDate &&
  c.unitsDescription && c.unitCountAndShare && c.commonFacilities && c.rightsCountAndLimit && c.relativeValue &&
  c.periodicPaymentCriterion && c.periodStartEnd && c.holdersPowers && c.holdersDuties && c.ownerPowersDuties &&
  c.maxCapacity

/-- Source: DL 275/1993 [corpo] art. 5 n.º 3 a 5 (vigor 2011-04-09). Day on which the 30-day silence period ends (the
owner may proceed if there is no pronouncement by then). `request` is the day Turismo de Portugal asked for missing
items (valid only within 10 days of submission), `instructed` the day the last missing item arrived (n.º 4); the
period is suspended in between. `none` while the file is incomplete. -/
def silenceDeadline (submitted : Nat) (request instructed : Option Nat) : Option Nat :=
  match request with
  | none => some (submitted + 30)
  | some r =>
    if submitted ≤ r ∧ r ≤ submitted + 10 then
      match instructed with
      | none => none
      | some i => some (max i r + (30 - (r - submitted)))
    else some (submitted + 30)

/-- Source: DL 275/1993 [corpo] art. 5 n.º 5 (vigor 2011-04-09). On day `today` the owner may promote the constitution
of the rights on the terms of the communication: no pronouncement by the Turismo de Portugal and the silence period has
elapsed. -/
def mayProceedBySilence (pronounced : Bool) (today submitted : Nat) (request instructed : Option Nat) : Bool :=
  !pronounced &&
    match silenceDeadline submitted request instructed with
    | none => false
    | some d => decide (d < today)

/-- A timely request for missing items followed by completion never shortens the silence period. -/
theorem suspension_never_shortens (s r i : Nat) (h1 : s ≤ r) (h2 : r ≤ s + 10) (h3 : r ≤ i) :
    ∃ d, silenceDeadline s (some r) (some i) = some d ∧ s + 30 ≤ d := by
  refine ⟨max i r + (30 - (r - s)), ?_, ?_⟩
  · simp [silenceDeadline, h1, h2]
  · omega

/-- If the owner answers within the 10 days of n.º 3, the silence period grows by at most 10 days (suspension reading;
a restart reading would allow up to 20 more days). -/
theorem suspension_costs_at_most_ten (s r i : Nat) (h1 : s ≤ r) (h2 : r ≤ s + 10) (h3 : r ≤ i) (h4 : i ≤ r + 10) :
    ∃ d, silenceDeadline s (some r) (some i) = some d ∧ d ≤ s + 40 := by
  refine ⟨max i r + (30 - (r - s)), ?_, ?_⟩
  · simp [silenceDeadline, h1, h2]
  · omega

/-! ## Art. 10 — Certificado predial -/

/-- Source: DL 275/1993 [corpo] art. 10 n.º 1 e 2 (vigor 2011-04-09). The certificate may be issued only in favour of the
owner of the units and after definitive registration of the title constituting the right. -/
def certificateIssuable (inFavourOfOwner definitiveRegistrationDone : Bool) : Bool :=
  inFavourOfOwner && definitiveRegistrationDone

/-- Source: DL 275/1993 [corpo] art. 10 n.º 3 e 4 (vigor 2011-04-09). A second copy only for destruction or loss alleged in
the holder's request, and only after 30 days from the request (days as plain counts). -/
def secondCopyIssuable (destructionOrLossAlleged : Bool) (request today : Nat) : Bool :=
  destructionOrLossAlleged && decide (request + 30 < today)

/-! ## Art. 11 — Requisitos do certificado predial -/

/-- Source: DL 275/1993 [corpo] art. 11 n.º 1 (vigor 2011-04-09). Mandatory contents of the certificate (alíneas a) to g)). -/
structure CertificateContent where
  constitutionDate : Bool       -- a)
  titleElements : Bool          -- b) art. 5 n.º 2 a) to c)
  holderId : Bool               -- c)
  unitAndResortType : Bool      -- d)
  maxCapacity : Bool            -- e)
  exercisePeriodAndDuration : Bool -- f)
  encumbrances : Bool           -- g)

/-- Source: DL 275/1993 [corpo] art. 11 n.º 2 (vigor 2011-04-09). Items of the complementary document in force
(alíneas b), e) to h) and l) are revoked). -/
structure ComplementaryDocument where
  standardFormInformation : Bool   -- a)
  relativeValue : Bool             -- c)
  noOtherCostsStatement : Bool     -- d)
  constructionDeclaration : Bool   -- i)
  operatorIdentity : Bool          -- j)
  guaranteesIndicated : Bool       -- m)

/-- Source: DL 275/1993 [corpo] art. 11 n.º 1 e 2 (vigor 2011-04-09). The certificate contains every item of n.º 1 and
mentions a complementary document containing every item of n.º 2. -/
def certificateContentComplete (c : CertificateContent) (d : ComplementaryDocument) : Bool :=
  c.constitutionDate && c.titleElements && c.holderId && c.unitAndResortType && c.maxCapacity &&
  c.exercisePeriodAndDuration && c.encumbrances &&
  d.standardFormInformation && d.relativeValue && d.noOtherCostsStatement && d.constructionDeclaration &&
  d.operatorIdentity && d.guaranteesIndicated

/-- Source: DL 275/1993 [corpo] art. 11 n.º 3 a 7 (vigor 2011-04-09). Formalities: written receipt declaration of the
complementary document (n.º 3), clear Portuguese text plus delivered translations (n.º 4 and 6), the mention of the
14-day withdrawal right and of the payment ban just before the signatures (n.º 5), and the withdrawal form attached
(n.º 7). `mentionedWithdrawalDays` must be 14. -/
def certificateFormalitiesOk (writtenReceiptOfComplementaryDoc clearPortuguese translationsDelivered
    withdrawalMentionBeforeSignatures paymentBanMentionBeforeSignatures buyerDeclaresTranslationReceived
    withdrawalFormIncluded : Bool) (mentionedWithdrawalDays : Nat) : Bool :=
  writtenReceiptOfComplementaryDoc && clearPortuguese && translationsDelivered && withdrawalMentionBeforeSignatures &&
  paymentBanMentionBeforeSignatures && decide (mentionedWithdrawalDays = 14) && buyerDeclaresTranslationReceived &&
  withdrawalFormIncluded

/-! ## Art. 13-A — Dever especial de informação -/

/-- Source: DL 275/1993 [corpo] art. 13-A n.º 1 e 2 (vigor 2011-04-09). Before signing, the seller must tell the buyer
about the 14-day resolution period and the ban on payments; the burden of proof is on the seller, so the duty counts as
met only if the seller can prove it. -/
def informationDutyMet (toldAboutResolutionPeriod toldAboutPaymentBan sellerCanProve : Bool)
    (informedDays : Nat) : Bool :=
  toldAboutResolutionPeriod && toldAboutPaymentBan && decide (informedDays = 14) && sellerCanProve

/-! ## Art. 16 — Direito de resolução -/

/-- Source: DL 275/1993 [corpo] art. 16 n.º 1 (vigor 2015-10-21). Day from which the 14 days run: the contract date, or,
if the contract and the withdrawal form have both been delivered and the later of the two deliveries is after the
contract date, that later delivery. -/
def n1Start (contract : Date) (contractDelivered formDelivered : Option Date) : Date :=
  match contractDelivered, formDelivered with
  | some c, some f => if contract.toDays < (laterOf c f).toDays then laterOf c f else contract
  | _, _ => contract

/-- Source: DL 275/1993 [corpo] art. 16 n.º 1 e 3 a) (vigor 2015-10-21). End of the window ignoring the complementary
document: start + 14 days if the form was supplied within one year and 14 days of the contract date, else that cap
(also the whole window when the form is never supplied). -/
def formWindowEnd (contract : Date) (contractDelivered formDelivered : Option Date) : Date :=
  let formCap := (addMonths contract 12).addDays 14
  match formDelivered with
  | none => formCap
  | some f => if f.toDays ≤ formCap.toDays then (n1Start contract contractDelivered formDelivered).addDays 14 else formCap

/-- Source: DL 275/1993 [corpo] art. 16 n.º 1 a 4 (vigor 2015-10-21). Last day to send the resolution declaration. Base:
start + 14 days. If the form is never supplied, or only after the cap, the right lasts until one year and 14 days after
the contract date (n.º 3 a)). If the contract lacks the elements of the complementary document the right lasts at least
until three months and 14 days after the later signature (n.º 3 b)), or 14 days after the missing elements are
supplied if that happens within that cap (n.º 4). -/
def resolutionDeadline (contract signature : Date) (contractDelivered formDelivered elementsSupplied : Option Date)
    (contractHasElements : Bool) : Date :=
  let afterForm := formWindowEnd contract contractDelivered formDelivered
  if contractHasElements then afterForm
  else
    let elemCap := (addMonths signature 3).addDays 14
    match elementsSupplied with
    | some e => if e.toDays ≤ elemCap.toDays then laterOf afterForm (e.addDays 14) else laterOf afterForm elemCap
    | none => laterOf afterForm elemCap

/-- Source: DL 275/1993 [corpo] art. 16 n.º 2 (vigor 2015-10-21). The declaration is valid if it is on paper or another
durable medium and sent no later than the deadline. -/
def resolutionDeclarationValid (durableMedium : Bool) (sent deadline : Date) : Bool :=
  durableMedium && decide (sent.toDays ≤ deadline.toDays)

/-- Source: DL 275/1993 [corpo] art. 16 n.º 5 (vigor 2015-10-21). A linked exchange-system contract has the same
resolution deadline as the acquisition contract. -/
def exchangeContractDeadline (acquisitionDeadline : Date) : Date := acquisitionDeadline

/-- Consequences of a resolution. -/
structure ResolutionEffects where
  creditContractResolved : Bool
  accessoryContractsResolved : Bool
  refund : Int
  indemnityOrCharges : Int

/-- Source: DL 275/1993 [corpo] art. 16 n.º 6 a 9 (vigor 2015-10-21). Effects of a valid resolution: the seller refunds
everything received up to the resolution date; the credit contract is resolved if the price was wholly or partly covered by
credit granted by the seller or by a third party under an agreement with the seller; accessory contracts (services related
to the contract, supplied by the professional or a third party under agreement) are resolved automatically; no
indemnity or charge is due. Payments are (date, amount in cents). -/
def resolutionEffects (resolved : Bool) (payments : List (Date × Int)) (resolutionDate : Date)
    (priceCoveredByCredit lenderIsSellerOrAgreedThirdParty hasAccessoryContracts : Bool) : ResolutionEffects :=
  if resolved then
    { creditContractResolved := priceCoveredByCredit && lenderIsSellerOrAgreedThirdParty
      accessoryContractsResolved := hasAccessoryContracts
      refund := (payments.filter (fun p => p.1.toDays ≤ resolutionDate.toDays)).foldl (fun a p => a + p.2) 0
      indemnityOrCharges := 0 }
  else ⟨false, false, 0, 0⟩

/-- Source: DL 275/1993 [corpo] art. 16 n.º 9 (vigor 2015-10-21). A contract is accessory if the consumer acquires
services related to a periodic-use contract or long-term holiday product, supplied by a professional or by a third party
under agreement with the professional. -/
def isAccessoryContract (servicesRelatedToTimeshareOrHolidayProduct providedByProfessional providedByAgreedThirdParty :
    Bool) : Bool :=
  servicesRelatedToTimeshareOrHolidayProduct && (providedByProfessional || providedByAgreedThirdParty)

/-- Same-day delivery of contract and form: 14 days from the contract date. -/
theorem deadline_plain_case :
    resolutionDeadline ⟨2025, 3, 1⟩ ⟨2025, 3, 1⟩ (some ⟨2025, 3, 1⟩) (some ⟨2025, 3, 1⟩) none true = ⟨2025, 3, 15⟩ := by
  decide +kernel

/-- Form never supplied: one year and 14 days. -/
theorem deadline_no_form :
    resolutionDeadline ⟨2025, 3, 1⟩ ⟨2025, 3, 1⟩ none none none true = ⟨2026, 3, 15⟩ := by
  decide +kernel

/-- Form delivered later restarts the 14 days (n.º 1 b)). -/
theorem deadline_late_form :
    resolutionDeadline ⟨2025, 3, 1⟩ ⟨2025, 3, 1⟩ (some ⟨2025, 3, 1⟩) (some ⟨2025, 4, 1⟩) none true = ⟨2025, 4, 15⟩ := by
  decide +kernel

/-- Form delivered after the one-year-and-14-days cap: no new window (right already lapsed). -/
theorem form_after_cap_no_new_window (contract signature : Date) (cd : Option Date) (f : Date) (es : Option Date)
    (h : ¬ f.toDays ≤ ((addMonths contract 12).addDays 14).toDays) :
    resolutionDeadline contract signature cd (some f) es true = (addMonths contract 12).addDays 14 := by
  simp [resolutionDeadline, formWindowEnd, h]

/-- Missing complementary-document elements never shorten the right. -/
theorem missing_elements_never_shorten (contract signature : Date) (cd fd es : Option Date) :
    (resolutionDeadline contract signature cd fd es true).toDays ≤
      (resolutionDeadline contract signature cd fd es false).toDays := by
  have key : ∀ a b : Date, a.toDays ≤ (laterOf a b).toDays := by
    intro a b
    unfold laterOf
    split <;> rename_i h
    · exact h
    · exact Nat.le_refl _
  unfold resolutionDeadline
  generalize formWindowEnd contract cd fd = a
  generalize (addMonths signature 3).addDays 14 = cap
  simp only [↓reduceIte, Bool.false_eq_true]
  cases es with
  | none => exact key _ _
  | some e =>
    generalize e.addDays 14 = x
    simp only []
    split
    · exact key _ _
    · exact key _ _

/-- The month arithmetic clamps: a leap-day contract plus twelve months ends on 28 February. -/
theorem leap_day_clamps : addMonths ⟨2024, 2, 29⟩ 12 = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 17 — Contratos-promessa -/

/-- Source: DL 275/1993 [corpo] art. 17 n.º 1 a 3 (vigor 2011-04-09). Formalities of a promise contract: written; a
translation of it (and of the contract, in the language of the State of the property) delivered to the buyer; and the
information about the 14-day resolution right placed immediately before the signature field. -/
def promiseFormalitiesOk (written translationDelivered contractTranslationDelivered mentionImmediatelyBeforeSignatures :
    Bool) (mentionedDays : Nat) : Bool :=
  written && translationDelivered && contractTranslationDelivered && mentionImmediatelyBeforeSignatures &&
  decide (mentionedDays = 14)

/-- Source: DL 275/1993 [corpo] art. 17 n.º 5 (vigor 2011-04-09). A clause making the promised contract depend on the
sale of HRP on the remaining units is null. -/
def conventionNull (makesContractDependOnSaleOfOtherUnits : Bool) : Bool := makesContractDependOnSaleOfOtherUnits

/-! ## Art. 18 — Requisitos dos contratos-promessa -/

/-- Source: DL 275/1993 [corpo] art. 18 n.º 1 (vigor 2011-04-09). Items a promise contract must contain when the
promisor-seller acts in trade. -/
structure PromiseContent where
  ownerIdentityAndSellerCapacity : Bool   -- a)
  promiseeIdentified : Bool               -- b)
  art5Items : Bool                        -- c) art. 5 n.º 2 c) to h), o), q) to t)
  art11Items : Bool                       -- d) art. 11 n.º 1 a), c) to f)
  withdrawalMentionBeforeSignatures : Bool -- e) 14 days
  mentionedDays : Nat

/-- Source: DL 275/1993 [corpo] art. 18 n.º 1 e 2 (vigor 2011-04-09). A promise by a promisor acting in trade must contain
every item of n.º 1 and the complementary document must be delivered (n.º 2, read as unconditional). -/
def promiseContentOk (promisorInTrade : Bool) (c : PromiseContent) (complementaryDocDelivered : Bool) : Bool :=
  complementaryDocDelivered &&
    (!promisorInTrade ||
      (c.ownerIdentityAndSellerCapacity && c.promiseeIdentified && c.art5Items && c.art11Items &&
       c.withdrawalMentionBeforeSignatures && decide (c.mentionedDays = 14)))

/-! ## Art. 22 — Prestação periódica -/

/-- Uses of the periodic payment. -/
inductive PaymentUse
  | utilisationAndTouristServices
  | contributionsAndTaxes
  | otherExpenseInTitle
  | managementFee
  | anyOtherUse

/-- Source: DL 275/1993 [corpo] art. 22 n.º 2 (vigor 1999-05-23). The payment is only for service expenses, taxes, other
expenses foreseen in the title, and the owner's management fee; no other use. -/
def allowedUse : PaymentUse → Bool
  | .anyOtherUse => false
  | _ => true

/-- Source: DL 275/1993 [corpo] art. 22 n.º 4 (vigor 1999-05-23). The management share may not exceed 20 % of the total
payment (cents). -/
def managementShareOk (managementShare total : Cents) : Bool := decide (managementShare * 100 ≤ 20 * total)

/-- Source: DL 275/1993 [corpo] art. 22 n.º 1 e 3 (vigor 1999-05-23). The annual payment is the amount fixed in the title;
it may vary with the season but must be proportional to the holder's enjoyment (judgment input). -/
def paymentTermsOk (amountEqualsTitle proportionalToEnjoyment : Bool) : Bool := amountEqualsTitle && proportionalToEnjoyment

/-! ## Art. 23 — Falta de pagamento -/

/-- Claims relevant to the ranking of the periodic-payment credit. -/
inductive Claim
  | ccArt746
  | ccArt748
  | specialLegislationInForce
  | periodicPaymentCredit

/-- Source: DL 275/1993 [corpo] art. 23 n.º 1 (vigor 2011-04-09). The credit for periodic payments/indemnities (and
default interest) has a real-estate privilege over the right, ranking after the claims of arts. 746 and 748 of the Civil
Code and those of special legislation in force; lower number = higher priority. -/
def priority : Claim → Nat
  | .ccArt746 => 0
  | .ccArt748 => 0
  | .specialLegislationInForce => 0
  | .periodicPaymentCredit => 1

/-- Kinds of title with executive force. -/
inductive ExecTitle
  | transferContract
  | landRegistryCertificate
  | holdersMeetingMinutes                         -- the meeting of the following article
  | generalAssemblyMinutes (fixedValueByMajorityOfPresent : Bool)

/-- Source: DL 275/1993 [corpo] art. 23 n.º 2 (vigor 2011-04-09). Which documents have executive force for the unpaid
periodic payments or indemnities: the transfer contract, the registry certificate, the minutes of the meeting of the
following article, and the minutes of the holders' general assembly that fixed the payment by majority of those present. -/
def hasExecutiveForce : ExecTitle → Bool
  | .generalAssemblyMinutes ok => ok
  | _ => true

/-- Source: DL 275/1993 [corpo] art. 23 n.º 3 (vigor 2011-04-09). If the payment has not been made by two months before
the start of the period of exercise, the owner may oppose the exercise (`paidOn = none`: never paid). -/
def ownerMayOpposeExercise (paidOn : Option Date) (periodStart : Date) : Bool :=
  match paidOn with
  | none => true
  | some d => decide ((subMonths periodStart 2).toDays < d.toDays)

/-- Source: DL 275/1993 [corpo] art. 23 n.º 4 (vigor 2011-04-09). If the owner opposed and used the unit for tourist
exploitation during that period, the periodic payment is considered fully paid. -/
def paymentConsideredSettled (opposed usedForTourism : Bool) : Bool := opposed && usedForTourism

/-- The two-month cut-off is calendar-based and clamped: for a period starting 31 March it is 31 January, for one
starting 30 April it is 28 February. -/
theorem opposition_cutoff_examples :
    subMonths ⟨2026, 3, 31⟩ 2 = ⟨2026, 1, 31⟩ ∧ subMonths ⟨2026, 4, 30⟩ 2 = ⟨2026, 2, 28⟩ := by decide

/-! ## Art. 24 — Alteração da prestação periódica -/

/-- Source: DL 275/1993 [corpo] art. 24 n.º 1 (vigor 1999-05-23). The payment may be changed only on the proposal of the
accounts auditor (in the opinion), when it is excessive or insufficient (judgment input), and approved by the majority of
the votes of the holders present at a meeting called for that purpose (read as more than half of the votes present). -/
def installmentChangeApproved (proposedByAuditor excessiveOrInsufficient : Bool) (votesFor votesPresent : Nat) : Bool :=
  proposedByAuditor && excessiveOrInsufficient && decide (votesPresent < 2 * votesFor)

/-- The alternative "simple majority" reading (art. 35 n.º 7): more votes for than against. -/
def simpleMajority (votesFor votesAgainst : Nat) : Bool := decide (votesAgainst < votesFor)

/-- An absolute majority of the votes present implies more votes for than against. -/
theorem absolute_implies_simple (f a p : Nat) (h : f + a ≤ p) (hm : p < 2 * f) : simpleMajority f a = true := by
  simp only [simpleMajority, decide_eq_true_eq]; omega

/-- The two readings of "maioria" differ when there are abstentions: 3 for, 2 against, 7 present. -/
theorem majority_readings_differ :
    simpleMajority 3 2 = true ∧ installmentChangeApproved true true 3 7 = false := by decide

/-! ## Art. 30 — Fundo de reserva -/

/-- Source: DL 275/1993 [corpo] art. 30 n.º 1 (vigor 1999-05-23). At least 4 % of the periodic payments paid by the holders
goes to the reserve fund (cents). -/
def reserveAllocationOk (allocated payments : Cents) : Bool := decide (4 * payments ≤ 100 * allocated)

/-- Source: DL 275/1993 [corpo] art. 30 n.º 2 a 4 (vigor 1999-05-23). Balances of the periodic payments in the annual
accounts revert to the fund; the fund is kept in its own bank account; the owner or operator files proof of its
constitution with the Direcção-Geral do Turismo. -/
def reserveFundRegimeOk (balancesRevert separateBankAccount proofFiledWithDGT : Bool) : Bool :=
  balancesRevert && separateBankAccount && proofFiledWithDGT

/-! ## Art. 31 — Caução de boa administração -/

/-- Source: DL 275/1993 [corpo] art. 31 n.º 1 a 3 (vigor 2011-04-09). The owner (or cessionary) provides a guarantee
whose amount is at least the annual sum of the periodic payments of all holders of the rights transmitted, and whose
title is deposited with Turismo de Portugal. -/
def guaranteeAdequate (amount : Cents) (annualPaymentsOfAllHolders : List Cents) (titleDeposited : Bool) : Bool :=
  titleDeposited && decide (annualPaymentsOfAllHolders.foldl (· + ·) 0 ≤ amount)

/-- Source: DL 275/1993 [corpo] art. 31 n.º 4 (vigor 2011-04-09). The guarantee can be called only by a resolution of the
holders with the majority of the votes corresponding to all the rights transmitted. -/
def guaranteeCallable (votesFor votesOfRightsTransmitted : Nat) : Bool := decide (votesOfRightsTransmitted < 2 * votesFor)

/-- Source: DL 275/1993 [corpo] art. 31 n.º 5 (vigor 2011-04-09). Whenever the periodic payment is updated the guarantee
must be updated so as to remain at least the new annual total. -/
def guaranteeUpdatedOk (newAmount : Cents) (newAnnualTotal : Cents) : Bool := decide (newAnnualTotal ≤ newAmount)

/-! ## Art. 34 — Assembleia geral -/

/-- Source: DL 275/1993 [corpo] art. 34 n.º 2 a) (vigor 2011-04-09). The president is elected among the members of the
assembly, and the owner of the resort cannot be elected. -/
def presidentEligible (isMember isOwnerOfResort : Bool) : Bool := isMember && !isOwnerOfResort

/-- Convocation methods. -/
inductive Convocation
  | registeredLetter
  | emailWithReadReceipt (alsoPublishedOnWebsite : Bool)
  | other

/-- Source: DL 275/1993 [corpo] art. 34 n.º 3 e 4 (vigor 2011-04-09). The annual meeting is called by the entity
managing the resort by registered letter, or by email with read receipt plus publication on the company website, at least
30 days before the meeting, which takes place in the first quarter (January to March) of the year. -/
def annualConvocationValid (c : Convocation) (sent meeting : Date) (calledByManager : Bool) : Bool :=
  calledByManager &&
  (match c with
   | .registeredLetter => true
   | .emailWithReadReceipt published => published
   | .other => false) &&
  decide (sent.toDays + 30 ≤ meeting.toDays) && decide (meeting.m ≤ 3)

/-- Source: DL 275/1993 [corpo] art. 34 n.º 5 (vigor 2011-04-09). The president must call the assembly on the proposal of
holders representing at least 5 % of the votes of the rights transmitted. -/
def presidentMustConvene (proposingVotes votesOfRightsTransmitted : Nat) : Bool :=
  decide (5 * votesOfRightsTransmitted ≤ 100 * proposingVotes)

/-- Source: DL 275/1993 [corpo] art. 34 n.º 6 e 7 (vigor 2011-04-09). The assembly deliberates whatever the number present,
except that one called under n.º 5 needs, on first call, holders with at least one third of the votes of the rights
constituted. -/
def quorumOk (calledUnderN5 firstCall : Bool) (presentVotes votesOfRightsConstituted : Nat) : Bool :=
  !(calledUnderN5 && firstCall) || decide (votesOfRightsConstituted ≤ 3 * presentVotes)

/-- Source: DL 275/1993 [corpo] art. 34 n.º 8 (vigor 2011-04-09). The president is elected for two years, renewable. -/
def presidentTermYears : Nat := 2

/-! ## Art. 35 — Participação na assembleia -/

/-- Source: DL 275/1993 [corpo] art. 35 n.º 2 (vigor 1900-01-01). Nobody may represent more than one tenth of the votes of
the rights constituted, unless they are held by a single holder. -/
def representationAllowed (representedVotes votesOfRightsConstituted : Nat) (heldBySingleHolder : Bool) : Bool :=
  heldBySingleHolder || decide (10 * representedVotes ≤ votesOfRightsConstituted)

/-- Source: DL 275/1993 [corpo] art. 35 n.º 4 e 5 (vigor 1900-01-01). A holder's votes correspond to the value of the right
under the title; an owner holding rights has no votes for units whose construction is not finished. -/
def holderVotes (rightValue votesPerValueUnit : Nat) (isOwnerOfResort unitFinished : Bool) : Nat :=
  if isOwnerOfResort && !unitFinished then 0 else rightValue * votesPerValueUnit

/-- Source: DL 275/1993 [corpo] art. 35 n.º 6 (vigor 1900-01-01). The owner or cessionary of the resort cannot represent
holders nor vote on the change of the periodic payment. -/
def mayVoteOrRepresent (isOwnerOrCessionary onInstallmentChangeOrRepresenting : Bool) : Bool :=
  !(isOwnerOrCessionary && onInstallmentChangeOrRepresenting)

/-- Source: DL 275/1993 [corpo] art. 35 n.º 7 (vigor 1900-01-01). Resolutions pass by simple majority (more for than
against), except where art. 37 n.º 1 requires more. -/
def resolutionPasses (isDismissal : Bool) (votesFor votesAgainst votesOfRightsTransmitted : Nat) : Bool :=
  if isDismissal then decide (3 * votesFor ≥ 2 * votesOfRightsTransmitted) else simpleMajority votesFor votesAgainst

/-- An owner with an unfinished unit gets no votes for it. -/
theorem unfinished_owner_no_votes (v u : Nat) : holderVotes v u true false = 0 := by simp [holderVotes]

/-! ## Art. 37 — Processo de destituição -/

/-- Source: DL 275/1993 [corpo] art. 37 n.º 1 (vigor 1900-01-01). The dismissal deliberation needs two thirds of the votes
of the rights transmitted, and takes effect only after the arbitral decision or the judicial appointment of art. 40. -/
def dismissalDeliberationPasses (votesFor votesOfRightsTransmitted : Nat) : Bool :=
  decide (2 * votesOfRightsTransmitted ≤ 3 * votesFor)

/-- Source: DL 275/1993 [corpo] art. 37 n.º 1 (vigor 1900-01-01). The dismissal produces effects only after an arbitral
decision or the judicial nomination of art. 40, and only if the deliberation passed. -/
def dismissalTakesEffect (deliberationPassed arbitralDecision judicialAppointment : Bool) : Bool :=
  deliberationPassed && (arbitralDecision || judicialAppointment)

/-- Source: DL 275/1993 [corpo] art. 37 n.º 2 (vigor 1900-01-01). The arbitral court has three arbitrators: one named by
the holders, one by the owner and the cessionary (if any), and the third by the two. -/
def arbitralCourtValid (byHolders byOwnerAndCessionary byTheTwoArbitrators : Nat) : Bool :=
  decide (byHolders = 1 ∧ byOwnerAndCessionary = 1 ∧ byTheTwoArbitrators = 1)

/-- Source: DL 275/1993 [corpo] art. 37 n.º 3 e 4 (vigor 1900-01-01). If the court fixed a period for the administrator to
perform and it elapsed without compliance, the court must dismiss immediately and appoint a substitute. -/
def courtMustDismiss (periodFixed periodElapsed obligationsStillUnmet : Bool) : Bool :=
  periodFixed && periodElapsed && obligationsStillUnmet

/-- A dismissal needs a two-thirds vote even though ordinary resolutions need only a simple majority: 3 for, 2 against,
5 total votes passes ordinarily but not as dismissal. -/
theorem dismissal_stricter_than_ordinary :
    resolutionPasses false 3 2 5 = true ∧ resolutionPasses true 3 2 5 = false := by decide

/-! ## Art. 40 — Nomeação judicial de administrador -/

/-- Source: DL 275/1993 [corpo] art. 40 n.º 1 (vigor 1900-01-01). If 60 days have elapsed since the dismissal deliberation
without the arbitral court being constituted, the holders may ask the district court to appoint a judicial administrator. -/
def mayRequestJudicialAdministrator (deliberation today : Date) (arbitralCourtConstituted : Bool) : Bool :=
  !arbitralCourtConstituted && elapsed deliberation today 60

/-- Source: DL 275/1993 [corpo] art. 40 n.º 2 (vigor 1900-01-01). The action is brought against the owner and the
cessionary of the operation, if there is one. -/
def appointmentDefendants (hasCessionary : Bool) : Nat := if hasCessionary then 2 else 1

/-- The request is not admissible on day 60 but is on day 61 (full 60 days must have elapsed). -/
theorem judicial_request_from_day_61 (d t t' : Date) (h60 : t.toDays = d.toDays + 60) (h61 : t'.toDays = d.toDays + 61) :
    mayRequestJudicialAdministrator d t false = false ∧ mayRequestJudicialAdministrator d t' false = true := by
  simp [mayRequestJudicialAdministrator, elapsed, h60, h61]

/-! ## Art. 41 — Cessação do regime de substituição -/

/-- Source: DL 275/1993 [corpo] art. 41 (vigor 1900-01-01). The substitution regime ends by a resolution with the majority
of the votes of the rights transmitted; the owner or cessionary resumes functions as soon as it posts the guarantee of
art. 31. -/
def substitutionEnds (votesFor votesOfRightsTransmitted : Nat) : Bool := decide (votesOfRightsTransmitted < 2 * votesFor)

/-- Source: DL 275/1993 [corpo] art. 41 (vigor 1900-01-01). The owner or cessionary resumes functions once the substitution
regime has ended and the guarantee of art. 31 has been given. -/
def ownerResumes (substitutionEnded guaranteePosted : Bool) : Bool := substitutionEnded && guaranteePosted

/-! ## Art. 42 — Renúncia -/

/-- Source: DL 275/1993 [corpo] art. 42 n.º 1 (vigor 1900-01-01). Renunciation is a declaration on the property certificate
with the signature recognised in person. -/
def renunciationFormValid (onCertificate signatureRecognisedInPerson : Bool) : Bool :=
  onCertificate && signatureRecognisedInPerson

/-- Source: DL 275/1993 [corpo] art. 42 n.º 2 e 3 (vigor 1900-01-01). The declaration takes effect six months after the
notifications to the owner and to the Direcção-Geral do Turismo (counted from the later of the two). -/
def renunciationEffectiveFrom (notifiedOwner notifiedDGT : Date) : Date := addMonths (laterOf notifiedOwner notifiedDGT) 6

/-- Renunciation takes effect only after the later notification: owner 1 March, DGT 20 March, effect 20 September. -/
theorem renunciation_example :
    renunciationEffectiveFrom ⟨2025, 3, 1⟩ ⟨2025, 3, 20⟩ = ⟨2025, 9, 20⟩ := by decide +kernel

/-! ## Art. 45 — Regime dos direitos de habitação turística -/

/-- Source: DL 275/1993 [corpo] art. 45 n.º 1 a 3 (vigor 2011-04-09). The chapter applies to housing rights in tourist
resorts for limited periods each year that are not HRP, and to contracts that promise or transfer such rights against
advance payment (with or without periodic instalments); including periodic-use contracts and long-term holiday product
contracts (duration over one year, onerous); not to multiple bookings, ordinary leases or ordinary loyalty schemes. -/
def chapterApplies (limitedPeriodsEachYearNotHRP promiseOrTransferAgainstAdvancePayment : Bool)
    (durationMonths : Nat) (onerous excludedKind : Bool) : Bool :=
  !excludedKind && (limitedPeriodsEachYearNotHRP || promiseOrTransferAgainstAdvancePayment ||
    (decide (12 < durationMonths) && onerous))

/-- Exactly one year does not make a contract a periodic-use or holiday-product contract by itself ("superior a um ano"). -/
theorem exactly_one_year_not_long (b : Bool) : chapterApplies false false 12 true b = false := by
  simp [chapterApplies]

/-! ## Art. 47 — Duração -/

/-- Source: DL 275/1993 [corpo] art. 47 (vigor 2011-04-09). Tourist housing rights are perpetual unless a limit of at least
one year from constitution (or from opening, if the resort is still under construction) is fixed. -/
def touristRightDurationValid (limitEnd : Option Date) (constitution opening : Date) (underConstruction : Bool) : Bool :=
  durationLimitValid limitEnd constitution opening underConstruction

/-! ## Art. 48 — Contrato de transmissão de direitos de habitação turística -/

/-- Source: DL 275/1993 [corpo] art. 48 n.º 1 a 4 (vigor 2011-04-09). Formalities: written and delivered on paper or durable
medium; contract in the language of the State of the property and a translation, chosen by the buyer, into a (community
official) language of the State of residence or of nationality; before the signatures the mention of the 14-day resolution
right and of the payment ban; the buyer declares receipt of the translation. -/
def contractFormalitiesOk (written deliveredOnPaperOrDurableMedium inLanguageOfPropertyState translationProvided
    translationInChosenOfficialLanguage withdrawalMentionBeforeSignatures paymentBanMentionBeforeSignatures
    buyerDeclaresReceiptOfTranslation : Bool) (mentionedDays : Nat) : Bool :=
  written && deliveredOnPaperOrDurableMedium && inLanguageOfPropertyState && translationProvided &&
  translationInChosenOfficialLanguage && withdrawalMentionBeforeSignatures && paymentBanMentionBeforeSignatures &&
  decide (mentionedDays = 14) && buyerDeclaresReceiptOfTranslation

/-- Source: DL 275/1993 [corpo] art. 48 n.º 5 (vigor 2011-04-09). Items a contract (or promise) must mention when the seller
acts in trade. -/
structure TouristContractContent where
  art5Items : Bool                 -- a) art. 5 n.º 2 c), d), g), p) to t)
  art11Items : Bool                -- b) art. 11 n.º 2 c), d)
  guaranteesArt52 : Bool           -- c)
  statesNotARealRight : Bool       -- d)
  authorisationAttached : Bool     -- f) if the seller is neither owner nor mandated
  standardFormInformation : Bool   -- g) art. 47-A n.º 2 and 3

/-- Source: DL 275/1993 [corpo] art. 48 n.º 5 (vigor 2011-04-09). The contract is voidable (anulável) if the seller acts in
trade and any required item is missing; the authorisation item is required only when the seller is neither the owner nor
duly mandated. -/
def contractVoidable (sellerInTrade sellerIsOwnerOrMandated : Bool) (c : TouristContractContent) : Bool :=
  sellerInTrade &&
    !(c.art5Items && c.art11Items && c.guaranteesArt52 && c.statesNotARealRight &&
      (sellerIsOwnerOrMandated || c.authorisationAttached) && c.standardFormInformation)

/-- Source: DL 275/1993 [corpo] art. 48 n.º 6 (vigor 2011-04-09). Marketing by someone who is not the owner, or who acts as
mediator, agent or assignee, requires prior communication to Turismo de Portugal. -/
def priorCommunicationRequired (sellerIsOwner actsByMandate : Bool) : Bool := !sellerIsOwner || actsByMandate

/-- Source: DL 275/1993 [corpo] art. 48 n.º 7 e 8 (vigor 2011-04-09). The communication is admissible only if the applicant
guarantees full enjoyment of the rights during their duration and is commercially reputable: not legally barred from
trade, not barred by bankruptcy/insolvency until rehabilitation, and not having been holder/manager of an entity punished
with three or more coimas that was given the sanction of interdiction. -/
def communicationAdmissible (guaranteesFullEnjoyment legallyBarredFromTrade barredByInsolvencyNotRehabilitated : Bool)
    (coimasOfEntitiesHeld : Nat) (interdictionApplied : Bool) : Bool :=
  guaranteesFullEnjoyment && !legallyBarredFromTrade && !barredByInsolvencyNotRehabilitated &&
  !(decide (3 ≤ coimasOfEntitiesHeld) && interdictionApplied)

/-- Source: DL 275/1993 [corpo] art. 48 n.º 9 e 10 (vigor 2011-04-09). Documents accompanying the communication: a)
constitution certificate (or ID copy for a natural person without an establishment), b) definitive commercial-registry
certificate (for legal persons or natural persons with an establishment), c) no tax debt, d) social-security regularity —
a) to d) may be replaced by online access indications and an authorisation (n.º 10) — and e) copies of contracts with the
owners guaranteeing the enjoyment. -/
def communicationDocumentsComplete (naturalPersonWithoutEstablishment : Bool)
    (constitutionOrIdDoc registryCertificate noTaxDebtCertificate socialSecurityCertificate : Bool)
    (availableOnlineAndIndicated : Bool) (ownerContractsCopy : Bool) : Bool :=
  ownerContractsCopy &&
  (availableOnlineAndIndicated ||
    (constitutionOrIdDoc && (naturalPersonWithoutEstablishment || registryCertificate) && noTaxDebtCertificate &&
     socialSecurityCertificate))

/-- Source: DL 275/1993 [corpo] art. 48 n.º 11 (vigor 2011-04-09). The prior-communication process follows art. 5 n.º 3 to 5
with the necessary adaptations: the same silence deadline. -/
def touristCommunicationSilenceDeadline (submitted : Nat) (request instructed : Option Nat) : Option Nat :=
  silenceDeadline submitted request instructed

/-- A natural person without an establishment need not present the registry certificate. -/
theorem natural_person_needs_no_registry (a c d o : Bool) :
    communicationDocumentsComplete true a false c d false o = (o && (a && c && d)) := by
  cases a <;> cases c <;> cases d <;> cases o <;> rfl

/-! ## Art. 49 — Direito de resolução -/

/-- Source: DL 275/1993 [corpo] art. 49 n.º 1 (vigor 2011-04-09). The buyer or promisee of tourist housing rights may
resolve without giving a reason or paying charges within 14 consecutive days, with the declaration in the form of art. 16
n.º 2 (durable medium, sent by the end of the period). -/
def touristResolutionDeclarationValid (durableMedium : Bool) (sent deadline : Date) : Bool :=
  resolutionDeclarationValid durableMedium sent deadline

/-- Source: DL 275/1993 [corpo] art. 49 n.º 2 (vigor 2011-04-09). Art. 16 n.º 3 to 9 apply with the necessary adaptations:
the deadlines, caps and effects are those of art. 16 (the contract replaces the property certificate). -/
def touristResolutionDeadline (contract signature : Date) (contractDelivered formDelivered elementsSupplied : Option Date)
    (contractHasElements : Bool) : Date :=
  resolutionDeadline contract signature contractDelivered formDelivered elementsSupplied contractHasElements

end Law.Acts.DL_275_1993.P001
