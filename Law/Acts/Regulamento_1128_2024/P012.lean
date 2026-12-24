import Law.Common
import Law.Prazos.Auxiliares

/-!
# Regulamento n.º 1128/2024 (BragaHabit, apoio à habitação) — batch 012

Articles formalized (context `decreto`): 52, 53, 55, 58, 59, 60, 64 (RADA); 66 n.º 4, 67, 68, 70, 73, 74, 75, 79 (RADE);
81, 82, 85, 87, 90 d) e), 96 (Regime de Residência Partilhada).
Triaged: art. 80 (objeto / purpose only).

## Modelling choices and readings
* "Dias" are calendar days with the day of the event as day 0 (`withinDays`); "dias úteis" use an input `isBusinessDay`.
  A month/year later is the same day, clamped to the end of the month.
* Cross-references to articles outside the batch (art. 6, 12, 18, 51 n.º 4, 54, 56, 61, 63, 76) are Bool/Nat inputs.
  Art. 6 is not imported: "impedimentos do artigo 6.º com as necessárias adaptações" is the input `art6Impediment`.
* Art. 52 n.º 2 / 67 n.º 2: "residentes há mais de três anos" is strict: today > residence start + 3 years.
* Art. 58 n.º 3: the formula `W − [(A−B)(W−Z)/(A−C)]` with A = 0,5 IAS, B = RMC, C = 4 IAS, W = 50 % and Z = 10 % of the
  "renda máxima" (a parameter, in the same period as the rent; the text says "anual" for W and nothing for Z, which we read
  as the same quantity). To stay exact we compute everything ×10 (so that 0,5 IAS and 10 % are integers) and keep the
  numerator over the positive denominator `C − A`; the cents value is an integer division (the Regulation says nothing
  on rounding).
* Art. 58 n.º 2 and 4: the final subsidy is the formula value limited to half the renda padrão and to half the rent
  actually paid (the part not covered by the subsidy is at least 50 % of the rent). Integer halves round down.
* Art. 52 n.º 6 is the literal difference (can be negative if the other support exceeds the formula; no floor at zero is stated).
* Art. 59 n.º 3: each renewal multiplies the previous subsidy by 90/100 (integer division); n.º 4: when an exceptional
  opinion with a proposal exists, no reduction; if the Board accepts the subsidy becomes the proposal (≤ 50 % of renda padrão),
  if it rejects the previous subsidy is kept (our reading; the text only says the reduction does not apply).
* Art. 60 / 75: automatic renewal at a date up to ten years after the first request, only for households of art. 51 n.º 4.
* Art. 64 / 79: "mora superior a 2 meses" counted from the first day of suspension, strict. N.º 3 of art. 64 (lifting the
  suspension) is exceptional and leaves one month of support until compliance is restored.
* Art. 70 n.º 4 and art. 79 n.º 3 say "RADA" inside the RADE chapter; read as RADE (same wording as arts. 55 and 64).
* Art. 66 n.º 4: the three conditions a), b), c) are read as alternatives (any one removes the temporary character).
* Art. 68: windows "nos dois / cinco anos anteriores à data da candidatura" = event strictly before the candidature and not
  more than 2 / 5 years earlier (`withinYearsBefore`). For e) the date used is the date the support ceased. N.º 3 extends the
  impediment of one member to all.
* Art. 87: opposition "com 90 dias de antecedência" = at least 90 days before the end of the current period.
* Art. 96 n.º 3: refusal, or no answer by the deadline, makes the vacating enforceable, provided the notice of n.º 2 is valid.

## Findings
None.

## Left out
Art. 52 n.º 1, 3 (criteria of the Capítulo II and art. 18, inputs only), consequences of art. 63/77; art. 55 n.º 1 (the
Câmara's choice of budget) beyond the limit itself; art. 59 n.º 2 "criteria in force at the date" and n.º 5 contents of the
report; art. 66 n.º 1-3; art. 90 a), b), c) (rights of use, no decidable condition); art. 96 n.º 1 audition content.
-/

namespace Law.Acts.Regulamento_1128_2024.P012

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Calendar helpers -/

/-- Months later, same day clamped to the last day of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- `event` is on time: at most `n` calendar days after `start`. -/
def withinDays (start event : Date) (n : Nat) : Bool := event.toDays ≤ start.toDays + n

/-- Not later than the last of the `n` business days after `start`. -/
def withinBusinessDays (isBusinessDay : Date → Bool) (start event : Date) (n : Nat) : Bool :=
  dentroDeDiasUteis (porData isBusinessDay) start n event

/-- `event` happened before `ref` and not more than `n` years earlier. -/
def withinYearsBefore (event ref : Date) (n : Nat) : Bool :=
  event < ref && ref ≤ addYears event n

/-- More than `n` full years have passed since `since` (strict). -/
def moreThanYears (since today : Date) (n : Nat) : Bool := addYears since n < today

/-! ## Shared access rules (RADA art. 52, RADE art. 67) -/

/-- Common content of art. 52 n.º 2 and art. 67 n.º 2: registered in Braga, resident there for more than three years, aged 18 or more. -/
def directSupportAccess (registeredInBraga : Bool) (residentSince today : Date) (age : Nat) : Bool :=
  registeredInBraga && moreThanYears residentSince today 3 && 18 ≤ age

/-- Common content of art. 52 n.º 5 and art. 67 n.º 5: other public housing support is declared with the application
or within 10 business days of the household learning of it. -/
def otherSupportDeclaredOnTime (isBD : Date → Bool) (declaredWithApplication : Bool) (knowledge declared : Date) : Bool :=
  declaredWithApplication || withinBusinessDays isBD knowledge declared 10

/-- Known on Friday, 9 January 2026: the last day is Friday the 23rd, and Saturday is late. -/
example : [23, 24].map (fun d => otherSupportDeclaredOnTime (fun t => decide (t.weekday < 5)) false
    ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) = [true, false] := by decide +kernel

/-! ## Art. 52 -/

/-- Source: Regulamento 1128/2024 [decreto] art. 52 n.º 1 e 2 (vigor 1900-01-01). RADA access: criteria of the Arrendamento Apoiado regime (input) plus registered in Braga, resident more than three years, age at least 18. -/
def radaAccess (arrendamentoApoiadoCriteriaMet : Bool) (registeredInBraga : Bool) (residentSince today : Date) (age : Nat) : Bool :=
  arrendamentoApoiadoCriteriaMet && directSupportAccess registeredInBraga residentSince today age

/-- Source: Regulamento 1128/2024 [decreto] art. 52 n.º 5 (vigor 1900-01-01). Other public housing support is declared at the application or within 10 business days of knowledge. -/
def radaOtherSupportDeclaredOnTime (isBD : Date → Bool) (declaredWithApplication : Bool) (knowledge declared : Date) : Bool :=
  otherSupportDeclaredOnTime isBD declaredWithApplication knowledge declared

/-- Source: Regulamento 1128/2024 [decreto] art. 52 n.º 4 e 6 (vigor 1900-01-01). With other public housing support the RADA subsidy is the art. 58 formula amount minus the other support (literal difference, may be negative). -/
def radaSubsidyWithOtherSupport (formulaAmount otherSupport : Cents) : Cents := formulaAmount - otherSupport

/-! ## Art. 53 -/

/-- Kinship of the beneficiary with a landlord. -/
inductive Relation where
  | directLine
  | collateral (degree : Nat)
  | none
  deriving DecidableEq, Repr

/-- Parente ou afim na linha reta, ou na linha colateral até ao 3.º grau. -/
def Relation.bars : Relation → Bool
  | .directLine => true
  | .collateral d => d ≤ 3
  | .none => false

/-- Source: Regulamento 1128/2024 [decreto] art. 53 n.º 1 e 2 (vigor 1900-01-01). RADA impediment: any art. 6 impediment (input), or kin (direct line, collateral up to 3rd degree) of any landlord. -/
def radaImpedimentKinship (art6Impediment : Bool) (landlords : List Relation) : Bool :=
  art6Impediment || landlords.any Relation.bars

/-- Source: Regulamento 1128/2024 [decreto] art. 53 n.º 2 (vigor 1900-01-01). The application is complete only with the landlord's declaration on the kinship. -/
def radaLandlordDeclarationComplete (declarationPresented : Bool) : Bool := declarationPresented

/-- Source: Regulamento 1128/2024 [decreto] art. 53 n.º 3 e 4 (vigor 1900-01-01). Impeded if, within five years before the request, BragaHabit/Câmara support ceased for breach or refusal, unless it ceased on BragaHabit's initiative merely to change regime. -/
def radaPriorSupportImpediment (cessation request : Date) (ceasedByBreachOrRefusal ceasedForRegimeChange : Bool) : Bool :=
  withinYearsBefore cessation request 5 && ceasedByBreachOrRefusal && !ceasedForRegimeChange

/-! ## Art. 55 -/

/-- Source: Regulamento 1128/2024 [decreto] art. 55 n.º 2 e 3 (vigor 1900-01-01). The annual amount is common to RADA and RADE and is a limit: a subsidy can be granted only if the amounts already committed plus this one fit in it. -/
def fundsAvailable (annualAmount committedRADA committedRADE subsidy : Cents) : Bool :=
  committedRADA + committedRADE + subsidy ≤ annualAmount

/-- A candidate in the queue: date the request entered, and position from the art. 12 / Anexo II criteria (lower is better). -/
structure Candidate where
  entry : Date
  rank : Nat

/-- Source: Regulamento 1128/2024 [decreto] art. 55 n.º 4 e 5 (vigor 1900-01-01). `a` is served before `b`: earlier entry date, ties broken by the Anexo II ranking. -/
def radaServedBefore (a b : Candidate) : Bool :=
  a.entry < b.entry || (a.entry == b.entry && a.rank < b.rank)

/-- Source: Regulamento 1128/2024 [decreto] art. 55 n.º 6 (vigor 1900-01-01). Households with RMC above four IAS get no RADA (exactly four IAS is still allowed). -/
def radaRmcAllowed (ias rmc : Cents) : Bool := rmc ≤ 4 * ias

/-- Source: Regulamento 1128/2024 [decreto] art. 55 n.º 7 (vigor 1900-01-01). Applications are automatically refused when the household's movable assets exceed 60 IAS. -/
def radaAutoRefusedByAssets (ias assets : Cents) : Bool := 60 * ias < assets

/-! ## Art. 58 -/

/-- Numerator of the art. 58 n.º 3 formula, over the positive denominator `C − A`, everything ×10:
`W(C−A) + (A−B)(W−Z)` with A = 5·IAS, B = 10·RMC, C = 40·IAS, W = 5·renda máxima, Z = renda máxima (all ×10). -/
def formulaNumerator (ias rmc rendaMaxima : Cents) : Int :=
  (5 * rendaMaxima) * (40 * ias - 5 * ias) + (5 * ias - 10 * rmc) * (5 * rendaMaxima - rendaMaxima)

/-- Denominator `C − A` (×10), in terms of IAS. Positive when `ias > 0`. -/
def formulaDenominator (ias : Cents) : Int := 40 * ias - 5 * ias

/-- Source: Regulamento 1128/2024 [decreto] art. 58 n.º 3 (vigor 1900-01-01). Subsidy = W − (A−B)(W−Z)/(A−C), in cents (division rounds down; the Regulation is silent on rounding). -/
def formulaSubsidy (ias rmc rendaMaxima : Cents) : Cents :=
  formulaNumerator ias rmc rendaMaxima / (formulaDenominator ias * 10)

/-- Source: Regulamento 1128/2024 [decreto] art. 58 n.º 2 e 4 (vigor 1900-01-01). Final RADA subsidy: the formula amount, at most 50 % of the renda padrão, and leaving at least 50 % of the rent actually paid uncovered. -/
def radaFinalSubsidy (formulaAmount rendaPadrao rentPaid : Cents) : Cents :=
  min formulaAmount (min (rendaPadrao / 2) (rentPaid / 2))

/-! ## Art. 59 and 60 -/

/-- Source: Regulamento 1128/2024 [decreto] art. 59 n.º 1 (vigor 1900-01-01). The subsidy is granted for 12 months with at most nine renewals: `k` renewals already granted allow another one only if `k < 9`. -/
def radaMayRenew (renewalsSoFar : Nat) : Bool := renewalsSoFar < 9

/-- Source: Regulamento 1128/2024 [decreto] art. 59 n.º 2 (vigor 1900-01-01). The renewal request is made at least 30 days before the end of the period. -/
def radaRenewalRequestOnTime (termEnd request : Date) : Bool := request.toDays + 30 ≤ termEnd.toDays

/-- Source: Regulamento 1128/2024 [decreto] art. 59 n.º 3 e 4 (vigor 1900-01-01). Subsidy after a renewal: reduced by 10 % of the previous year's; no reduction when an exceptional opinion exists, and then the Board's accepted proposal (≤ 50 % of renda padrão) applies. -/
def radaRenewedSubsidy (previous : Cents) (exceptionalOpinion boardAccepts : Bool) (proposal rendaPadrao : Cents) : Cents :=
  if exceptionalOpinion then
    (if boardAccepts then min proposal (rendaPadrao / 2) else previous)
  else previous * 90 / 100

/-- Source: Regulamento 1128/2024 [decreto] art. 59 n.º 5 (vigor 1900-01-01). After the last renewal ends BragaHabit must produce the detailed technical report. -/
def radaFinalReportDue (renewalsGranted : Nat) (lastPeriodEnded : Bool) : Bool := 9 ≤ renewalsGranted && lastPeriodEnded

/-- Source: Regulamento 1128/2024 [decreto] art. 60 (vigor 1900-01-01). Renewals for households of art. 51 n.º 4 are automatic up to ten years from the first request, with no reduction. -/
def radaAutomaticRenewal (inArt51n4 : Bool) (firstRequest renewalDate : Date) : Bool :=
  inArt51n4 && renewalDate ≤ addYears firstRequest 10

/-! ## Art. 64 -/

/-- Suspension and cessation shared by art. 64 (RADA, rent receipts) and art. 79 (RADE, bank receipts). -/
def suspensionStart (deadline : Date) : Date := deadline.addDays 1

/-- Source: Regulamento 1128/2024 [decreto] art. 64 n.º 1 e 2 (vigor 1900-01-01). Suspended from the day after the receipt deadline, for at most two months; `start` is the first day of suspension. -/
def radaSuspended (receiptDeadline today : Date) (receiptDelivered : Bool) : Bool :=
  !receiptDelivered && suspensionStart receiptDeadline ≤ today && today ≤ addMonths (suspensionStart receiptDeadline) 2

/-- Source: Regulamento 1128/2024 [decreto] art. 64 n.º 4 (vigor 1900-01-01). Arrears of more than two months end the RADA support without notice. -/
def radaCeased (receiptDeadline today : Date) (receiptDelivered : Bool) : Bool :=
  !receiptDelivered && addMonths (suspensionStart receiptDeadline) 2 < today

/-- Source: Regulamento 1128/2024 [decreto] art. 64 n.º 3 (vigor 1900-01-01). Exceptionally, at the beneficiary's express request and with proof of payment of the penultimate rent, the suspension is lifted and support drops to one month at a time until compliance returns. -/
def radaSuspensionLifted (exceptional requested proofOfPenultimateRent : Bool) : Option Nat :=
  if exceptional && requested && proofOfPenultimateRent then some 1 else none

/-- Source: Regulamento 1128/2024 [decreto] art. 64 n.º 5 (vigor 1900-01-01). During suspension the beneficiary resumes the support by presenting the rent receipts. -/
def radaMayResume (suspended receiptsPresented : Bool) : Bool := suspended && receiptsPresented

/-- Source: Regulamento 1128/2024 [decreto] art. 64 n.º 6 (vigor 1900-01-01). A renewal is refused outright, and unreceived benefits are lost, if the support is suspended at the renewal date. -/
def radaRenewalRefusedForSuspension (suspendedAtRenewal : Bool) : Bool := suspendedAtRenewal

/-! ## Art. 66 -/

/-- Source: Regulamento 1128/2024 [decreto] art. 66 n.º 4 (vigor 1900-01-01). RADE is temporary unless all members are retired, or a member has incapacity ≥ 60 % and needs a family carer, or it is a single-parent family with minor dependent children. -/
def radeTemporary (allRetired : Bool) (incapacityPercents : List Nat) (needsFamilyCarer : Bool)
    (singleParentWithMinors : Bool) : Bool :=
  !(allRetired || (needsFamilyCarer && incapacityPercents.any (fun p => 60 ≤ p)) || singleParentWithMinors)

/-! ## Art. 67 -/

/-- Source: Regulamento 1128/2024 [decreto] art. 67 n.º 1 e 2 (vigor 1900-01-01). RADE access: Arrendamento Apoiado criteria (input) plus registered in Braga, resident more than three years, age at least 18. -/
def radeAccess (arrendamentoApoiadoCriteriaMet : Bool) (registeredInBraga : Bool) (residentSince today : Date) (age : Nat) : Bool :=
  arrendamentoApoiadoCriteriaMet && directSupportAccess registeredInBraga residentSince today age

/-- Source: Regulamento 1128/2024 [decreto] art. 67 n.º 5 (vigor 1900-01-01). Other public housing support is declared at the application or within 10 business days of knowledge. -/
def radeOtherSupportDeclaredOnTime (isBD : Date → Bool) (declaredWithApplication : Bool) (knowledge declared : Date) : Bool :=
  otherSupportDeclaredOnTime isBD declaredWithApplication knowledge declared

/-- Source: Regulamento 1128/2024 [decreto] art. 67 n.º 4 e 6 (vigor 1900-01-01). With other public housing support the RADE subsidy is the art. 58 formula amount minus the other support (literal difference). -/
def radeSubsidyWithOtherSupport (formulaAmount otherSupport : Cents) : Cents := formulaAmount - otherSupport

/-! ## Art. 68 -/

/-- Facts about one member of the household for the art. 68 impediments. -/
structure RadeMember where
  /-- a) owns, co-owns, has usufruct, promise to buy or lease of another dwelling in Braga or neighbouring concelhos -/
  otherDwelling : Bool
  /-- b) receives public housing support without telling BragaHabit -/
  undeclaredPublicSupport : Bool
  /-- c) received compensation instead of a dwelling in a rehousing programme -/
  rehousingCompensation : Bool
  /-- d) date of false declaration or omission, if any -/
  falseDeclaration : Option Date
  /-- e) date a BragaHabit support ceased for breach of obligations, if any -/
  ceasedForBreach : Option Date
  /-- art. 68 n.º 2: that cessation was only a change of regime at BragaHabit's initiative -/
  ceasedForRegimeChange : Bool
  /-- f) overdue unpaid debt to BragaHabit -/
  overdueDebt : Bool
  /-- f) start of punctual compliance with a payment agreement, if any -/
  agreementCompliantSince : Option Date
  /-- g) date of unlawful occupation or eviction, if any -/
  unlawfulOccupationOrEviction : Option Date
  /-- h) date of a refusal of BragaHabit support without serious justification, if any -/
  unjustifiedRefusal : Option Date

/-- The event, if present, lies within `n` years before the candidature. -/
def optWithin (e : Option Date) (candidature : Date) (n : Nat) : Bool :=
  match e with
  | some d => withinYearsBefore d candidature n
  | none => false

/-- Source: Regulamento 1128/2024 [decreto] art. 68 n.º 1 e 2 (vigor 1900-01-01). Impediments a) to h) for one member; e) is lifted when the support ceased only for a change of regime. -/
def RadeMember.impeded (m : RadeMember) (candidature : Date) : Bool :=
  m.otherDwelling
  || m.undeclaredPublicSupport
  || m.rehousingCompensation
  || optWithin m.falseDeclaration candidature 2
  || (optWithin m.ceasedForBreach candidature 5 && !m.ceasedForRegimeChange)
  || (m.overdueDebt && !(match m.agreementCompliantSince with
        | some s => addMonths s 6 < candidature
        | none => false))
  || optWithin m.unlawfulOccupationOrEviction candidature 5
  || optWithin m.unjustifiedRefusal candidature 2

/-- Source: Regulamento 1128/2024 [decreto] art. 68 n.º 3 (vigor 1900-01-01). The impediment of one member extends to the whole household. -/
def radeHouseholdImpeded (members : List RadeMember) (candidature : Date) : Bool :=
  members.any (fun m => m.impeded candidature)

/-! ## Art. 70 -/

/-- Source: Regulamento 1128/2024 [decreto] art. 70 n.º 2 e 3 (vigor 1900-01-01). The annual amount is common to RADA and RADE and limits RADE grants. -/
def radeFundsAvailable (annualAmount committedRADA committedRADE subsidy : Cents) : Bool :=
  fundsAvailable annualAmount committedRADA committedRADE subsidy

/-- Source: Regulamento 1128/2024 [decreto] art. 70 n.º 4 e 5 (vigor 1900-01-01). `a` is served before `b`: earlier entry date, ties broken by the Anexo II ranking. -/
def radeServedBefore (a b : Candidate) : Bool := radaServedBefore a b

/-- Source: Regulamento 1128/2024 [decreto] art. 70 n.º 6 (vigor 1900-01-01). Households with RMC above four IAS get no RADE. -/
def radeRmcAllowed (ias rmc : Cents) : Bool := rmc ≤ 4 * ias

/-- Source: Regulamento 1128/2024 [decreto] art. 70 n.º 7 (vigor 1900-01-01). Applications are automatically refused when the movable assets exceed 60 IAS. -/
def radeAutoRefusedByAssets (ias assets : Cents) : Bool := 60 * ias < assets

/-! ## Art. 73 -/

/-- Source: Regulamento 1128/2024 [decreto] art. 73 n.º 2, 3 e 4 (vigor 1900-01-01). Final RADE subsidy: the art. 58 formula amount, at most 50 % of the renda padrão, and leaving at least 50 % of the monthly loan installment actually paid uncovered. -/
def radeFinalSubsidy (formulaAmount rendaPadrao installmentPaid : Cents) : Cents :=
  min formulaAmount (min (rendaPadrao / 2) (installmentPaid / 2))

/-- Source: Regulamento 1128/2024 [decreto] art. 73 n.º 5 (vigor 1900-01-01). The support must be revised at any time when the uncovered part of the installment is below 50 %. -/
def radeRevisionRequired (subsidy installmentPaid : Cents) : Bool := installmentPaid < 2 * subsidy

/-! ## Art. 74 and 75 -/

/-- Source: Regulamento 1128/2024 [decreto] art. 74 n.º 1 (vigor 1900-01-01). 12 months with at most nine renewals. -/
def radeMayRenew (renewalsSoFar : Nat) : Bool := renewalsSoFar < 9

/-- Source: Regulamento 1128/2024 [decreto] art. 74 n.º 2 (vigor 1900-01-01). The renewal request is made at least 30 days before the end of the period. -/
def radeRenewalRequestOnTime (termEnd request : Date) : Bool := request.toDays + 30 ≤ termEnd.toDays

/-- Source: Regulamento 1128/2024 [decreto] art. 74 n.º 3 e 4 (vigor 1900-01-01). Subsidy after a renewal: reduced by 10 %; no reduction when an exceptional opinion exists, then the Board's accepted proposal (≤ 50 % of renda padrão). -/
def radeRenewedSubsidy (previous : Cents) (exceptionalOpinion boardAccepts : Bool) (proposal rendaPadrao : Cents) : Cents :=
  if exceptionalOpinion then
    (if boardAccepts then min proposal (rendaPadrao / 2) else previous)
  else previous * 90 / 100

/-- Source: Regulamento 1128/2024 [decreto] art. 74 n.º 5 (vigor 1900-01-01). After the last renewal ends BragaHabit must produce the detailed technical report. -/
def radeFinalReportDue (renewalsGranted : Nat) (lastPeriodEnded : Bool) : Bool := 9 ≤ renewalsGranted && lastPeriodEnded

/-- Source: Regulamento 1128/2024 [decreto] art. 75 (vigor 1900-01-01). Renewals for households of art. 51 n.º 4 are automatic up to ten years from the first request, with no reduction. -/
def radeAutomaticRenewal (inArt51n4 : Bool) (firstRequest renewalDate : Date) : Bool :=
  inArt51n4 && renewalDate ≤ addYears firstRequest 10

/-! ## Art. 79 -/

/-- Source: Regulamento 1128/2024 [decreto] art. 79 n.º 1 e 2 (vigor 1900-01-01). Suspended from the day after the deadline for the bank receipt of the last installment, for at most two months. -/
def radeSuspended (receiptDeadline today : Date) (receiptDelivered : Bool) : Bool :=
  !receiptDelivered && suspensionStart receiptDeadline ≤ today && today ≤ addMonths (suspensionStart receiptDeadline) 2

/-- Source: Regulamento 1128/2024 [decreto] art. 79 n.º 3 (vigor 1900-01-01). Arrears of more than two months end the support without notice (the text says RADA; read as RADE). -/
def radeCeased (receiptDeadline today : Date) (receiptDelivered : Bool) : Bool :=
  !receiptDelivered && addMonths (suspensionStart receiptDeadline) 2 < today

/-- Source: Regulamento 1128/2024 [decreto] art. 79 n.º 4 (vigor 1900-01-01). During suspension the beneficiary resumes the support by presenting the bank payment proofs. -/
def radeMayResume (suspended proofsPresented : Bool) : Bool := suspended && proofsPresented

/-- Source: Regulamento 1128/2024 [decreto] art. 79 n.º 5 (vigor 1900-01-01). A renewal is refused outright, and unreceived benefits are lost, if the support is suspended at the renewal date. -/
def radeRenewalRefusedForSuspension (suspendedAtRenewal : Bool) : Bool := suspendedAtRenewal

/-! ## Art. 81 and 82 (Residência Partilhada) -/

/-- Source: Regulamento 1128/2024 [decreto] art. 81 n.º 1 e 2 (vigor 1900-01-01). Access: Arrendamento Apoiado criteria (input), registered in Braga and resident there more than three years (no age limit is stated here). -/
def sharedResidenceAccess (criteriaMet registeredInBraga : Bool) (residentSince today : Date) : Bool :=
  criteriaMet && registeredInBraga && moreThanYears residentSince today 3

/-- Source: Regulamento 1128/2024 [decreto] art. 81 n.º 3 (vigor 1900-01-01). The application needs a medical declaration attesting autonomy, physical health and mobility, and mental health. -/
def medicalDeclarationOk (presented autonomy physicalHealthAndMobility mentalHealth : Bool) : Bool :=
  presented && autonomy && physicalHealthAndMobility && mentalHealth

/-- Source: Regulamento 1128/2024 [decreto] art. 82 n.º 1, 2 e 3 (vigor 1900-01-01). Impediment: an art. 6 impediment (input), no medical declaration, or a refusal of BragaHabit/Câmara support within two years before the request. -/
def sharedResidenceImpeded (art6Impediment declarationPresented : Bool) (refusal : Option Date) (request : Date) : Bool :=
  art6Impediment || !declarationPresented || optWithin refusal request 2

/-! ## Art. 85, 87, 90, 96 -/

/-- Source: Regulamento 1128/2024 [decreto] art. 85 n.º 1 (vigor 1900-01-01). The admitted applicant formalizes acceptance at BragaHabit's office within 15 days of the notification. -/
def acceptanceOnTime (notification acceptance : Date) : Bool := withinDays notification acceptance 15

/-- Source: Regulamento 1128/2024 [decreto] art. 87 (vigor 1900-01-01). The support lasts two years, then one-year renewals: end of the period after `renewals` renewals. -/
def sharedResidenceTermEnd (start : Date) (renewals : Nat) : Date := addYears start (2 + renewals)

/-- Source: Regulamento 1128/2024 [decreto] art. 87 (vigor 1900-01-01). Opposition by either party stops the renewal if made at least 90 days before the end of the current period. -/
def sharedResidenceRenews (termEnd : Date) (opposition : Option Date) : Bool :=
  match opposition with
  | some o => !(o.toDays + 90 ≤ termEnd.toDays)
  | none => true

/-- Source: Regulamento 1128/2024 [decreto] art. 90 d) e e) (vigor 1900-01-01). Visits are allowed until 22:00 (minutes after midnight, 1320); later only in justified situations authorized beforehand in writing by BragaHabit. -/
def visitAllowed (minuteOfDay : Nat) (justified authorizedInWriting : Bool) : Bool :=
  minuteOfDay ≤ 22 * 60 || (justified && authorizedInWriting)

/-- Source: Regulamento 1128/2024 [decreto] art. 96 n.º 1 (vigor 1900-01-01). BragaHabit may terminate and reallocate only for housing-stock management reasons, after hearing the occupants, with another support in the same concelho and within availability. -/
def mobilityMayTerminate (managementReason heardOccupants alternativeInSameConcelho availableInStock : Bool) : Bool :=
  managementReason && heardOccupants && alternativeInSameConcelho && availableInStock

/-- Source: Regulamento 1128/2024 [decreto] art. 96 n.º 2 (vigor 1900-01-01). The notice is by registered letter with return receipt, naming the new address, the duty to vacate and hand over, a deadline of at least 60 days, and the consequence of non-compliance. -/
def mobilityNoticeValid (registeredWithReceipt namesNewAddress statesDutyToVacate mentionsConsequence : Bool) (deadlineDays : Nat) : Bool :=
  registeredWithReceipt && namesNewAddress && statesDutyToVacate && mentionsConsequence && 60 ≤ deadlineDays

/-- Source: Regulamento 1128/2024 [decreto] art. 96 n.º 3 (vigor 1900-01-01). Refusal, or no reply within the deadline, makes vacating enforceable and the notice a basis for coercive execution (if the notice was valid). -/
def mobilityEnforceable (noticeValid refused noReplyInDeadline : Bool) : Bool :=
  noticeValid && (refused || noReplyInDeadline)

/-! ## Theorems -/

/-- The formula gives exactly W (50 % of renda máxima) when RMC equals 0,5 IAS. -/
theorem formula_at_A (ias rmc R : Int) (h : 2 * rmc = ias) :
    formulaNumerator ias rmc R = (5 * R) * formulaDenominator ias := by
  have : 5 * ias - 10 * rmc = 0 := by omega
  simp only [formulaNumerator, formulaDenominator, this, Int.zero_mul, Int.add_zero]

/-- The formula gives exactly Z (10 % of renda máxima) when RMC equals 4 IAS. -/
theorem formula_at_C (ias rmc R : Int) (h : rmc = 4 * ias) :
    formulaNumerator ias rmc R = R * formulaDenominator ias := by
  subst h
  simp only [formulaNumerator, formulaDenominator]
  grind

/-- The subsidy is non-increasing in RMC (for positive IAS and non-negative renda máxima). -/
theorem formula_antitone (ias R rmc1 rmc2 : Int) (hias : 0 < ias) (hR : 0 ≤ R) (h : rmc1 ≤ rmc2) :
    formulaSubsidy ias rmc2 R ≤ formulaSubsidy ias rmc1 R := by
  unfold formulaSubsidy
  have hd : 0 < formulaDenominator ias * 10 := by unfold formulaDenominator; omega
  apply Int.ediv_le_ediv hd
  unfold formulaNumerator
  have h1 : 0 ≤ (10 * rmc2 - 10 * rmc1) * (5 * R - R) := by
    apply Int.mul_nonneg <;> omega
  have h2 : (5 * ias - 10 * rmc1) * (5 * R - R) - (5 * ias - 10 * rmc2) * (5 * R - R)
      = (10 * rmc2 - 10 * rmc1) * (5 * R - R) := by grind
  omega

/-- For very low incomes (RMC below 0,5 IAS) the raw formula exceeds W, so the cap of n.º 2 is not redundant. -/
theorem formula_exceeds_W_below_A (ias rmc R : Int) (hR : 0 < R) (h : 2 * rmc < ias) :
    (5 * R) * formulaDenominator ias < formulaNumerator ias rmc R := by
  unfold formulaNumerator formulaDenominator
  have : 0 < (5 * ias - 10 * rmc) * (5 * R - R) := by
    apply Int.mul_pos <;> omega
  exact Int.lt_add_of_pos_right _ this

/-- The final RADA subsidy always respects both caps of art. 58 n.º 2 and 4. -/
theorem radaFinal_respects_caps (f p r : Int) :
    2 * radaFinalSubsidy f p r ≤ p ∧ 2 * radaFinalSubsidy f p r ≤ r := by
  unfold radaFinalSubsidy
  show 2 * min f (min (p / 2) (r / 2)) ≤ p ∧ 2 * min f (min (p / 2) (r / 2)) ≤ r
  omega

/-- Cliff at four IAS: RMC = 4 IAS is admitted and still receives the positive minimum Z; one cent more gets nothing. -/
theorem cliff_at_four_ias (ias R : Int) (hias : 0 < ias) (hR : 0 < R) :
    radaRmcAllowed ias (4 * ias) = true ∧ radaRmcAllowed ias (4 * ias + 1) = false ∧
    0 < formulaNumerator ias (4 * ias) R := by
  refine ⟨?_, ?_, ?_⟩
  · simp [radaRmcAllowed]
  · simp [radaRmcAllowed]; omega
  · rw [formula_at_C ias (4 * ias) R rfl]
    unfold formulaDenominator
    exact Int.mul_pos hR (by omega)

/-- Each automatic renewal strictly lowers a positive subsidy. -/
theorem renewal_reduces (p : Int) (hp : 0 < p) :
    radaRenewedSubsidy p false false 0 0 < p := by
  simp only [radaRenewedSubsidy]
  simp
  show p * 90 / 100 < p
  omega

/-- The art. 55 n.º 4/5 order: with different entry dates the ranking is irrelevant. -/
theorem served_before_entry_dominates (a b : Candidate) (h : a.entry < b.entry) :
    radaServedBefore a b = true := by
  simp [radaServedBefore, h]

/-- A household with an impeded member is impeded (art. 68 n.º 3). -/
theorem impeded_member_impedes_household (m : RadeMember) (ms : List RadeMember) (c : Date)
    (hm : m ∈ ms) (h : m.impeded c = true) : radeHouseholdImpeded ms c = true := by
  simp only [radeHouseholdImpeded, List.any_eq_true]
  exact ⟨m, hm, h⟩

end Law.Acts.Regulamento_1128_2024.P012
