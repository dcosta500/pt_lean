import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 75-B/2020 (Orçamento do Estado para 2021), Capítulo IX: articles 190 to 288 (batch 046)

## Articles formalized
* 190: exceptional rent-payment regime: income-drop test (≥ 20 % against February 2020), written notice to the
  landlord at least five days before the rent falls due, with supporting documents.
* 192: in 2021, temporary residence permits valid two years, renewable for successive three-year periods.
* 207: ANEPC transfers to AHB: 2021 reference budget, per-AHB floor (previous year) and ceiling (+5,43 %),
  agrupamentos at 125 % of the formula.
* 212: Mata Nacional de Leiria: budget changes of at least 5 000 000 €, wood-sale proceeds wholly earmarked.
* 215: fuel-management networks in 2021: deadlines (15 March / 31 May), municipal substitution of
  owners in default and the notice posted after five days without answer, PMDFCI by 31 March, 20 %
  FEF duodécimo retention, 5 000 000 € credit line.
* 223: family-farming instruments: amounts, interest-subsidy plafond 5 000 €/year, insurance top-up 70 %.
* 231: deposits at CGD: immediate transfer of pre-2004 deposits, 30-day transfer after notice, forfeiture.
* 232: 2021 freeze of the procedural unit of account at its 2020 value.
* 234: housing for security forces: tenders of at least 10 000 000 € by the end of Q3 2021, plus 10 000 000 €.
* 236: seized vehicles: remittance order within 30 days of entry into force, scope by seizure date, report date.
* 240: lojas de cidadão: annual reimbursement cap 6 000 000 €, when the DGTF opinion is required.
* 241: Espaços Cidadão: managing-entity share between 5 % and 20 % of each fee.
* 247: Lusa public-service contract: six-year term.
* 250: support for publishers and bookshops: regulation within 90 days, programmes in the first half of 2021.
* 252: arts support programme: eligibility, application window (2021), 50 % advance within 45 days, remainder
  within 30 days of proof.
* 263: teaching material: 204 € per room with ≤ 20 pupils, 220 € per room with ≤ 26 pupils.
* 276: primary-care investment: plans by 31 January 2021, transfers up to 150 000 000 € on request.
* 277: extended primary-care opening hours, telecom/IT modernisation deadlines.
* 278: family doctors: 99 % coverage trigger, 1917 weighted-unit list ceiling, 935 recruits, hiring by
  30 April 2021, pension-age incentive.
* 279: ICU beds (409 new, 914 total), hires.
* 285: pneumococcal vaccine: free for chronic respiratory patients, 69 % (escalão B) for ≥ 65 with prescription.
* 287: SNS investment ceilings and amounts.
* 288: five child and adolescent mental-health teams, up to 30 professionals.

## Modelling choices and readings
* Money in integer cents, rates in milli-percent (`Law.Common`). The day periods of arts. 231, 236
  and 250 are consecutive days, by the Código Civil, art. 279, and an end on a Sunday or holiday
  passes to the next working day (`fimDoPrazo`). The other reading of arts. 231 and 250: working
  days, by the Código do Procedimento Administrativo, art. 87. That of art. 236, a despacho of the
  judicial authorities in criminal proceedings: a period of the process, suspended in the judicial
  holidays, by the Código de Processo Civil, art. 138.
* The periods of art. 252 n.º 8, to pay an applicant, and the five days of art. 215 n.º 3, for the
  owner to answer the municipality, run in an administrative procedure: working days, by the Código
  do Procedimento Administrativo, art. 87 c) (`fimDiasUteis`). The other reading: consecutive days.
* 215 n.º 3: the substitution depends on the default, once the municipality has communicated; an
  answer does not stop it (`maySubstitute`). The five days without answer only open the notice
  posted on site (`noticeToPost`). The other reading: the municipality waits the five days, and an
  owner who answers cannot be substituted by this way.
* 215 n.º 8: the municipality is in breach only after the last day of each deadline has passed.
* 223 n.º 1 c): the 5 000 € are read as the ceiling of the interest subsidy per year. The other
  reading: «plafond» is the ceiling of the credit per year, and the subsidy has no limit of its own.
* 277 n.º 1 a): on weekdays the article sets only the closing hour; the opening hour is an input.
* The fixed dates for an act (arts. 215, 234, 236, 250, 252, 276, 278, 279) pass from a Sunday or
  holiday to the next working day (`passaFim`). Only 31 January 2021 (art. 276) is one.
* The five days of art. 190 n.º 4 are an advance notice to a private landlord: consecutive days,
  counted back from the day the rent falls due, and they do not pass.
* Entry into force of Lei 75-B/2020 is 1 January 2021 (art. 445, read from the DB); it starts the periods of
  art. 236 n.º 1 and 250 a).
* 190 n.º 2: the percentage is undefined with a zero February income; the test requires February income > 0.
  Proof of the drop (n.º 3, portaria) and the documents are `Bool` inputs.
* 207 n.º 3 is a clamp of the art. 4 n.º 2 Lei 94/2015 formula result (a parameter). Whether an agrupamento
  (n.º 5, 125 %) is also subject to the n.º 3 ceiling is not said: `agrupamento_readings_differ`.
* 215 n.º 1 b) concerns the works of DL 124/2006 art. 15 n.º 1 (read from the DB: entities responsible for roads,
  railways, power lines, gas pipelines), due by 31 May, the same day by which municipalities "garantem a realização
  de todos os trabalhos" (n.º 3). If n.º 3 covered those works, a default could only be known after the
  municipal deadline (`infra_default_after_municipal_deadline`). n.º 3 substitutes only "proprietários e outros
  produtores florestais" and n.º 11 extends to the infrastructure entities only n.ºs 5 and 6, so the narrower
  reading resolves it; recorded as a note, not a finding.
* 252 n.º 8: the chapeau speaks of 50 % of the "despesas comprovadas", a) of 50 % of the "despesas estimadas";
  the remainder is read as the support amount minus the advance and kept as an `Int`
  (`remainder_negative_possible`: the article does not say what happens if the advance exceeds the total).
* 263 n.º 2: the two brackets overlap (a room of ≤ 20 pupils is also ≤ 26). Reading A (specific bracket): 204 € up
  to 20, 220 € from 21 to 26. Reading B (literal, amounts being minimums): any room up to 26 may claim 220 €, so a)
  never binds (`literal_reading_a_dead`). Neither bracket covers rooms above 26 pupils.
* 285: "alarga a gratuitidade ... comparticipando-a pelo escalão B (69 %) para ... 65 anos" is read in two ways:
  A, free for chronic respiratory patients and 69 % for others aged 65+ with prescription; B, the free scheme for
  chronic respiratory patients becomes 69 % when they are 65+. `vaccine_readings_differ` gives the exact case.
* Programmatic amounts (212, 223, 234, 276, 287, 288) are encoded as compliance predicates over the amounts
  actually allocated.

## Findings
None.

## Left out
* 239 (legislative authorization, expired with 2021) is triaged.
* Purely organisational numbers: 207 n.º 1 and 4, 212 n.º 3, 215 n.ºs 5, 6, 9, 11, 13-17, 223 n.º 1 d)-e) and
  n.º 2, 236 n.ºs 2-6, 240 n.º 2, 252 n.ºs 1-3, 6, 10, 263 n.º 3, 276 n.º 2, 277 n.º 3, 278 n.ºs 1, 3, 6, 8,
  279 n.ºs 2-3, 287 n.º 5.
-/

namespace Law.Acts.Lei_75_B_2020.P046

open Law
open Law.Prazos (emFalta fimDiasUteis fimDoPrazo passaFim)

/-- Source: Lei 75-B/2020 [decreto] art. 445 (vigor 1900-01-01). Entry into force of the law: 1 January 2021. -/
def entryIntoForce : Date := ⟨2021, 1, 1⟩

/-- Day difference helper: `a` is at least `k` days before `b`. -/
def atLeastDaysBefore (a b : Date) (k : Nat) : Bool := a.toDays + k ≤ b.toDays

/-- `a` is on or before `b`. -/
def onOrBefore (a b : Date) : Bool := decide (a ≤ b)

/-! ## Article 190 -/

/-- Source: Lei 75-B/2020 [decreto] art. 190 n.º 2 (vigor 1900-01-01). Income drop of 20 % or more against the
monthly income of February 2020 (February income must be positive for the percentage to exist). -/
def incomeDrop (febIncome currentIncome : Int) : Bool :=
  decide (0 < febIncome) && decide ((febIncome - currentIncome) * 100 ≥ 20 * febIncome)

/-- Source: Lei 75-B/2020 [decreto] art. 190 n.º 1, 3 e 4 (vigor 1900-01-01). Tenant may use the exceptional
regime: income drop proved under the portaria, written notice to the landlord at least five days before the rent
falls due, with supporting documents. -/
def rentRegimeApplies (febIncome currentIncome : Cents) (dropProvedPerPortaria writtenNotice docsAttached : Bool)
    (noticeDate rentDue : Date) : Bool :=
  incomeDrop febIncome currentIncome && dropProvedPerPortaria && writtenNotice && docsAttached &&
    atLeastDaysBefore noticeDate rentDue 5

theorem incomeDrop_mono (f c c' : Int) (h : c' ≤ c) (hd : incomeDrop f c = true) :
    incomeDrop f c' = true := by
  unfold incomeDrop at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hd ⊢
  omega

/-- Exactly 80 % of February income qualifies; one cent more does not. -/
theorem incomeDrop_cliff : incomeDrop 100000 80000 = true ∧ incomeDrop 100000 80001 = false := by decide

/-! ## Article 192 -/

/-- Source: Lei 75-B/2020 [decreto] art. 192 (vigor 1900-01-01). Validity in years of a temporary residence
permit (Lei 23/2007 art. 75 n.º 1): if the title is issued in 2021, two years, then renewals of three years;
otherwise the general regime (`generalFirst`, `generalRenewal`, parameters outside this article). -/
def permitValidityYears (issueYear : Nat) (isRenewal : Bool) (generalFirst generalRenewal : Nat) : Nat :=
  if issueYear = 2021 then (if isRenewal then 3 else 2)
  else (if isRenewal then generalRenewal else generalFirst)

/-- Source: Lei 75-B/2020 [decreto] art. 192 (vigor 1900-01-01). Expiry (exclusive) of a 2021 permit: two years
from the date of issue of the title. -/
def permitExpiry2021 (issue : Date) : Date := ⟨issue.y + 2, issue.m, issue.d⟩

/-! ## Article 207 -/

/-- Source: Lei 75-B/2020 [decreto] art. 207 n.º 2 (vigor 1900-01-01). Reference budget of Lei 94/2015 art. 4
n.º 2 for 2021: 28 653 640,08 €. -/
def referenceBudget2021 : Cents := 2865364008

/-- Source: Lei 75-B/2020 [decreto] art. 207 n.º 3 (vigor 1900-01-01). Ceiling rate over the previous year: 5,43 %. -/
def ahbCeilingRate : Rate := 5430

/-- Source: Lei 75-B/2020 [decreto] art. 207 n.º 3 (vigor 1900-01-01). Transfer to one AHB, in 10⁻⁵ cent: the
formula result clamped between the previous year's transfer and that amount plus 5,43 %. -/
def ahbTransferScaled (formula previous : Cents) : Int :=
  max (previous * 100000) (min (formula * 100000) (previous * (100000 + ahbCeilingRate)))

/-- Source: Lei 75-B/2020 [decreto] art. 207 n.º 5 (vigor 1900-01-01). Funding of an AHB agrupamento in 2021:
125 % of the formula, in 10⁻⁵ cent; `clampedByN3` selects the reading where the n.º 3 bounds also apply. -/
def agrupamentoFundingScaled (formula previous : Cents) (clampedByN3 : Bool) : Int :=
  let raw := formula * 125000
  if clampedByN3 then max (previous * 100000) (min raw (previous * (100000 + ahbCeilingRate))) else raw

theorem ahbTransfer_bounds (f p : Int) (hp : 0 ≤ p) :
    p * 100000 ≤ ahbTransferScaled f p ∧ ahbTransferScaled f p ≤ p * 105430 := by
  simp only [ahbTransferScaled, ahbCeilingRate]
  constructor <;> omega

theorem agrupamento_readings_differ :
    agrupamentoFundingScaled 100 100 true ≠ agrupamentoFundingScaled 100 100 false := by decide

/-! ## Article 212 -/

/-- Source: Lei 75-B/2020 [decreto] art. 212 n.º 1 e 2 (vigor 1900-01-01). The budget changes for Leiria and
other public forests reach at least 5 000 000 €, and the proceeds of the burnt-wood sale go wholly to
reforestation. -/
def leiriaCompliant (budgetChanges woodProceeds toReforestation : Cents) : Bool :=
  decide (500000000 ≤ budgetChanges) && decide (toReforestation = woodProceeds)

/-! ## Article 215 -/

/-- Works under DL 124/2006 art. 15 referred to in art. 215 n.º 1. -/
inductive FuelWork | n1 | n2 | n10 | n13
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 215 n.º 1 (vigor 2021-07-24). 2021 deadline, whether or not a PMDFCI
is approved: 15 March for the works of art. 15 n.ºs 2, 10 and 13, 31 May for those of n.º 1. -/
def fuelWorkDeadline : FuelWork → Date
  | .n1 => passaFim ⟨2021, 5, 31⟩
  | _ => passaFim ⟨2021, 3, 15⟩

/-- Source: Lei 75-B/2020 [decreto] art. 215 n.º 3 (vigor 2021-07-24). Municipal deadline to guarantee all
fuel-management works: 31 May 2021. -/
def municipalDeadline : Date := passaFim ⟨2021, 5, 31⟩

/-- The municipality carries out the works in place of an owner in default once it has
communicated. An answer does not stop it.

Source: Lei 75-B/2020 [decreto] art. 215 n.º 3 (vigor 2021-07-24). -/
def maySubstitute (ownerInDefault : Bool) (communication today : Date) : Bool :=
  ownerInDefault && decide (communication ≤ today)

/-- With no answer within five days, the notice is posted on the site of the works.

Source: Lei 75-B/2020 [decreto] art. 215 n.º 3 (vigor 2021-07-24). -/
def noticeToPost (ownerInDefault : Bool) (communication today : Date)
    (answer : Option Date) : Bool :=
  ownerInDefault && emFalta (fimDiasUteis communication 5) today answer

/-- Communicated on Monday, 12 April 2021: the owner may still answer on Monday, the 19th. -/
example : [19, 20].map (fun d => noticeToPost true ⟨2021, 4, 12⟩ ⟨2021, 4, d⟩ none) =
    [false, true] := by
  decide +kernel

/-- An owner who answers on the 14th and does not clear may be substituted, with no notice. -/
example : maySubstitute true ⟨2021, 4, 12⟩ ⟨2021, 4, 20⟩ = true ∧
    noticeToPost true ⟨2021, 4, 12⟩ ⟨2021, 4, 20⟩ (some ⟨2021, 4, 14⟩) = false := by
  decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 215 n.º 7 (vigor 2021-07-24). PMDFCI approved or updated by 31 March 2021. -/
def pmdfciDeadline : Date := passaFim ⟨2021, 3, 31⟩

/-- On `today`, the municipality is in breach: the last day has passed without all the works done
by 31 May 2021, or without the PMDFCI approved or updated by 31 March 2021.

Source: Lei 75-B/2020 [decreto] art. 215 n.º 3, 7 e 8 (vigor 2021-07-24). -/
def municipalBreach (today : Date) (worksDone pmdfciApproved : Option Date) : Bool :=
  emFalta municipalDeadline today worksDone || emFalta pmdfciDeadline today pmdfciApproved

/-- With the plan approved in time and the works still to do, there is no breach on 31 May. -/
example : [⟨2021, 5, 31⟩, ⟨2021, 6, 1⟩].map
    (municipalBreach · none (some ⟨2021, 3, 1⟩)) = [false, true] := by
  decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 215 n.º 8 (vigor 2021-07-24). Retention in the following month of 20 %
of the duodécimo of the FEF current transfers, in 10⁻⁵ cent, on breach. -/
def fefRetentionScaled (duodecimo : Cents) (breach : Bool) : Int :=
  if breach then duodecimo * 20000 else 0

/-- Source: Lei 75-B/2020 [decreto] art. 215 n.º 12 (vigor 2021-07-24). Credit line for repayable grants to
municipalities: total 5 000 000 €. -/
def creditLineTotal : Cents := 500000000

/-- Source: Lei 75-B/2020 [decreto] art. 215 n.º 12 (vigor 2021-07-24). New grant fits within the credit line. -/
def grantFits (alreadyGranted request : Cents) : Bool := decide (alreadyGranted + request ≤ creditLineTotal)

/-- For an owner in default on 15 March and told on the next day, the notice can be posted before
the municipal deadline: the five working days are over by then. -/
theorem owner_notice_window :
    fimDiasUteis (Date.addDays (fuelWorkDeadline .n2) 1) 5 < municipalDeadline := by
  decide +kernel

/-- A default on the n.º 1 b) works exists only from 1 June, after the municipal deadline. -/
theorem infra_default_after_municipal_deadline :
    municipalDeadline < Date.addDays (fuelWorkDeadline .n1) 1 := by decide +kernel

/-! ## Article 223 -/

/-- Source: Lei 75-B/2020 [decreto] art. 223 n.º 1 a) e b) (vigor 1900-01-01). Amounts: 500 000 € for
multi-product producer organisations, 3 000 000 € for small-farm investment. -/
def producerOrgSupport : Cents := 50000000
/-- Source: Lei 75-B/2020 [decreto] art. 223 n.º 1 b) (vigor 1900-01-01). Small-farm investment: 3 000 000 €. -/
def smallFarmSupport : Cents := 300000000

/-- Extra interest subsidy on the DL 298/98 short-term credit line for a holder of the Estatuto de
Agricultura Familiar, capped at 5 000 € per year. The other reading: the 5 000 € are the ceiling of
the credit per year, not of the subsidy.

Source: Lei 75-B/2020 [decreto] art. 223 n.º 1 c) (vigor 1900-01-01). -/
def interestBonusCapped (claimedThisYear : Cents) (holdsStatute : Bool) : Cents :=
  if holdsStatute then max 0 (min claimedThisYear 500000) else 0

/-- Source: Lei 75-B/2020 [decreto] art. 223 n.º 1 f) (vigor 1900-01-01). Agricultural insurance top-up raised to
70 % under PDR 2020 for holders of the statute (rate in milli-percent). -/
def insuranceTopUp (holdsStatute : Bool) : Rate := if holdsStatute then 70000 else 0

/-! ## Article 231 -/

/-- Source: Lei 75-B/2020 [decreto] art. 231 n.º 1 (vigor 1900-01-01). A CGD mandatory deposit is transferred to
IGFEJ immediately, without court order, if it existed on 1 January 2004 and was not yet transferred. -/
def immediateTransfer (existedOn2004_01_01 alreadyTransferred : Bool) : Bool :=
  existedOn2004_01_01 && !alreadyTransferred

/-- Source: Lei 75-B/2020 [decreto] art. 231 n.º 2 (vigor 1900-01-01). Deadline for CGD to transfer later-found
deposits: 30 days from notification by IGFEJ or a court. -/
def cgdTransferDeadline (notified : Date) : Date := fimDoPrazo notified 30

/-- Notified on Friday: the 30th day is a Sunday, and the period ends on Monday. -/
example : cgdTransferDeadline ⟨2021, 6, 4⟩ = ⟨2021, 7, 5⟩ := by decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 231 n.º 3 (vigor 1900-01-01). Values at CGD or with the courts for a
judicial process are forfeit to IGFEJ when the process was eliminated after the legal conservation periods. -/
def forfeitToIGFEJ (processEliminated conservationPeriodsElapsed : Bool) : Bool :=
  processEliminated && conservationPeriodsElapsed

/-! ## Article 232 -/

/-- Source: Lei 75-B/2020 [decreto] art. 232 (vigor 1900-01-01). In 2021 the automatic update of the procedural
unit of account stays suspended: the 2021 value is the 2020 value; other years follow the given schedule. -/
def unitOfAccount (schedule : Nat → Cents) (year : Nat) : Cents :=
  if year = 2021 then schedule 2020 else schedule year

/-! ## Article 234 -/

/-- Source: Lei 75-B/2020 [decreto] art. 234 n.º 1 e 3 (vigor 1900-01-01). Housing programme for security forces:
tenders of at least 10 000 000 € launched by the end of Q3 2021, plus at least 10 000 000 € of EU funds for new
projects. -/
def securityHousingCompliant (tenderValue : Cents) (launched : Date) (euFundsAllocated : Cents) : Bool :=
  decide (1000000000 ≤ tenderValue) && onOrBefore launched (passaFim ⟨2021, 9, 30⟩) &&
    decide (1000000000 ≤ euFundsAllocated)

/-! ## Article 236 -/

/-- Source: Lei 75-B/2020 [decreto] art. 236 n.º 1 e 2 (vigor 1900-01-01). A seized vehicle, vessel or aircraft
must be remitted to the GAB if seized in criminal proceedings before the entry into force of CPP art. 185 n.º 4
(as amended by Lei 114/2017; date `cpp185n4` is a parameter), whatever the stage of the process. -/
def mustRemitToGAB (seizedInCriminalProceedings : Bool) (seizure cpp185n4 : Date) : Bool :=
  seizedInCriminalProceedings && decide (seizure < cpp185n4)

/-- Source: Lei 75-B/2020 [decreto] art. 236 n.º 1 (vigor 1900-01-01). Deadline for the remittance order: 30 days
after the entry into force of the law. -/
def remittanceOrderDeadline : Date := fimDoPrazo entryIntoForce 30

/-- The 30th day is Sunday, 31 January 2021. -/
example : remittanceOrderDeadline = ⟨2021, 2, 1⟩ := by decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 236 n.º 7 (vigor 1900-01-01). IGFEJ report on 2021 due by 15 December 2021. -/
def igfejReportDeadline : Date := passaFim ⟨2021, 12, 15⟩

/-! ## Article 240 -/

/-- Source: Lei 75-B/2020 [decreto] art. 240 n.º 1 (vigor 1900-01-01). Reimbursement to a managing municipality,
limited by what remains of the 6 000 000 € annual ceiling. -/
def lojaReimbursement (expenses alreadyPaidThisYear : Int) : Int :=
  max 0 (min expenses (600000000 - alreadyPaidThisYear))

/-- Source: Lei 75-B/2020 [decreto] art. 240 n.º 3 (vigor 1900-01-01). The DGTF opinion is required only for
protocols whose reimbursed expenses include a component of price for use of the space. -/
def dgtfOpinionRequired (includesSpaceComponent : Bool) : Bool := includesSpaceComponent

/-- Payments within the year never exceed the 6 000 000 € ceiling once it has not already been passed. -/
theorem lojaReimbursement_cap (e p : Int) (hp : p ≤ 600000000) : lojaReimbursement e p + p ≤ 600000000 := by
  simp only [lojaReimbursement, Int.max_def, Int.min_def]
  split <;> split <;> omega

/-! ## Article 241 -/

/-- Source: Lei 75-B/2020 [decreto] art. 241 (vigor 1900-01-01). The portaria share of each Espaço Cidadão fee for
the managing entity must lie between 5 % and 20 % (milli-percent). -/
def validFeeShare (share : Rate) : Bool := decide (5000 ≤ share) && decide (share ≤ 20000)

/-! ## Article 247 -/

/-- Source: Lei 75-B/2020 [decreto] art. 247 (vigor 1900-01-01). The new Lusa public-service contract runs for six
years from its start (end exclusive). -/
def lusaContractEnd (start : Date) : Date := ⟨start.y + 6, start.m, start.d⟩

/-! ## Article 250 -/

/-- Source: Lei 75-B/2020 [decreto] art. 250 a) (vigor 2021-01-01). The DGLAB aid programme is regulated within 90
days of the entry into force of the law. -/
def dglabRegulationDeadline : Date := fimDoPrazo entryIntoForce 90

/-- Source: Lei 75-B/2020 [decreto] art. 250 (vigor 2021-01-01). The programmes are created during the first
half of 2021. -/
def publishersProgrammeTimely (created : Date) : Bool :=
  onOrBefore entryIntoForce created && onOrBefore created (passaFim ⟨2021, 6, 30⟩)

theorem regulation_within_semester :
    publishersProgrammeTimely dglabRegulationDeadline = true := by decide +kernel

/-! ## Article 252 -/

/-- Applicant type under art. 252 n.º 4. -/
inductive Applicant
  | legalPerson (seatInPT forProfit isSME : Bool)
  | naturalPerson (taxDomicilePT : Bool)
  | informalGroup (representativeInPT : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 75-B/2020 [decreto] art. 252 n.º 4 e 5 (vigor 1900-01-01). Eligibility: professional activity in
an area of n.º 2 and the applicant-type condition (for-profit legal persons only if micro, small or medium). -/
def artsEligible (a : Applicant) (activeInArea : Bool) : Bool :=
  activeInArea &&
  match a with
  | .legalPerson seat forProfit sme => seat && (!forProfit || sme)
  | .naturalPerson dom => dom
  | .informalGroup rep => rep

/-- Source: Lei 75-B/2020 [decreto] art. 252 n.º 9 (vigor 1900-01-01). Applications from 1 January to
31 December 2021. -/
def artsApplicationOpen (d : Date) : Bool :=
  onOrBefore ⟨2021, 1, 1⟩ d && onOrBefore d (passaFim ⟨2021, 12, 31⟩)

/-- Source: Lei 75-B/2020 [decreto] art. 252 n.º 8 a) (vigor 1900-01-01). Advance: 50 % of estimated expenses
(n.º 6 i)), in 10⁻⁵ cent, due within 45 days of validation of the application. -/
def artsAdvanceScaled (estimated : Cents) : Int := estimated * 50000

/-- Source: Lei 75-B/2020 [decreto] art. 252 n.º 8 a) (vigor 1900-01-01). Deadline of the advance. -/
def artsAdvanceDeadline (validated : Date) : Date := fimDiasUteis validated 45

/-- Source: Lei 75-B/2020 [decreto] art. 252 n.º 7 e 8 b) (vigor 1900-01-01). Remainder (support amount of
n.º 7 minus the advance), in 10⁻⁵ cent, due within 30 days of delivery of proof of the expenses. -/
def artsRemainderScaled (supportAmount estimated : Cents) : Int :=
  supportAmount * 100000 - artsAdvanceScaled estimated

/-- Source: Lei 75-B/2020 [decreto] art. 252 n.º 8 b) (vigor 1900-01-01). Deadline of the remainder. -/
def artsRemainderDeadline (proofDelivered : Date) : Date := fimDiasUteis proofDelivered 30

/-- From Friday, 3 September 2021: the 30th working day is 18 October (5 October is a holiday). -/
example : artsRemainderDeadline ⟨2021, 9, 3⟩ = ⟨2021, 10, 18⟩ := by decide +kernel

theorem remainder_negative_possible : artsRemainderScaled 100 300 < 0 := by decide

theorem forProfit_large_excluded : artsEligible (.legalPerson true true false) true = false := by decide

/-! ## Article 263 -/

/-- Source: Lei 75-B/2020 [decreto] art. 263 n.º 2 (vigor 1900-01-01). Reading A: minimum annual support per room,
specific bracket: 204 € up to 20 pupils, 220 € from 21 to 26, no minimum stated above 26. -/
def roomSupportSpecific (pupils : Nat) : Cents :=
  if pupils ≤ 20 then 20400 else if pupils ≤ 26 then 22000 else 0

/-- Source: Lei 75-B/2020 [decreto] art. 263 n.º 2 (vigor 1900-01-01). Reading B: literal brackets as minimums; a
room meeting both may claim the larger, so every room up to 26 pupils gets at least 220 €. -/
def roomSupportLiteral (pupils : Nat) : Cents :=
  max (if pupils ≤ 20 then 20400 else 0) (if pupils ≤ 26 then 22000 else 0)

/-- Source: Lei 75-B/2020 [decreto] art. 263 n.º 1 e 2 (vigor 1900-01-01). Annual minimum for a 1st-cycle school
from 2021/2022, summing per-room minimums (reading chosen by `literal`). -/
def schoolSupport (rooms : List Nat) (literal : Bool) : Cents :=
  rooms.foldl (fun acc n => acc + (if literal then roomSupportLiteral n else roomSupportSpecific n)) 0

theorem literal_reading_a_dead (n : Nat) (h : n ≤ 26) : roomSupportLiteral n = 22000 := by
  by_cases h20 : n ≤ 20 <;> simp [roomSupportLiteral, h, h20] <;> decide

theorem readings_differ_iff (n : Nat) : roomSupportSpecific n ≠ roomSupportLiteral n ↔ n ≤ 20 := by
  by_cases h20 : n ≤ 20
  · have h26 : n ≤ 26 := by omega
    simp [roomSupportSpecific, roomSupportLiteral, h20, h26] <;> decide
  · by_cases h26 : n ≤ 26 <;> simp [roomSupportSpecific, roomSupportLiteral, h20, h26] <;> decide

theorem no_minimum_above_26 (n : Nat) (h : 26 < n) :
    roomSupportSpecific n = 0 ∧ roomSupportLiteral n = 0 := by
  have h20 : ¬ n ≤ 20 := by omega
  have h26 : ¬ n ≤ 26 := by omega
  simp [roomSupportSpecific, roomSupportLiteral, h20, h26]

/-! ## Article 276 -/

/-- Source: Lei 75-B/2020 [decreto] art. 276 n.º 1 (vigor 1900-01-01). ARS plans due by 31 January 2021. -/
def arsPlanDeadline : Date := passaFim ⟨2021, 1, 31⟩

/-- 31 January 2021 is a Sunday. -/
example : arsPlanDeadline = ⟨2021, 2, 1⟩ := by decide +kernel

/-- Source: Lei 75-B/2020 [decreto] art. 276 n.º 3 (vigor 1900-01-01). ACSS transfer for a requested investment in
the plans, limited by what remains of the 150 000 000 € overall ceiling. -/
def acssTransfer (requested : Bool) (amount alreadyTransferred : Cents) : Cents :=
  if requested then max 0 (min amount (15000000000 - alreadyTransferred)) else 0

/-- Source: Lei 75-B/2020 [decreto] art. 276 n.º 1 c) (vigor 1900-01-01). Radiology technicians to hire: 165. -/
def radiologyTechnicians : Nat := 165

/-! ## Article 277 -/

/-- Extended opening of primary care: weekdays (0 = Monday … 4 = Friday) until 22 h, Saturday
between 10 h and 14 h; `hour` is the hour started. The article sets no opening hour on weekdays:
`weekdayOpening` is an input.

Source: Lei 75-B/2020 [decreto] art. 277 n.º 1 a) (vigor 1900-01-01). -/
def extendedHoursOpen (weekdayOpening weekday hour : Nat) : Bool :=
  if weekday ≤ 4 then weekdayOpening ≤ hour && hour < 22
  else if weekday = 5 then 10 ≤ hour && hour < 14 else false

/-- Source: Lei 75-B/2020 [decreto] art. 277 n.º 2 (vigor 1900-01-01). Dispensation of authorisation: telecoms
modernisation until the end of Q1 2021, IT equipment until the end of the first half of 2021. -/
def modernisationDispensed (isTelecom : Bool) (d : Date) : Bool :=
  onOrBefore d (if isTelecom then ⟨2021, 3, 31⟩ else ⟨2021, 6, 30⟩)

/-! ## Article 278 -/

/-- Source: Lei 75-B/2020 [decreto] art. 278 n.º 2 (vigor 1900-01-01). Revision of list size starts when total
coverage with a family doctor is 99 % or more (milli-percent). -/
def listRevisionTriggered (coverage : Rate) : Bool := decide (99000 ≤ coverage)

/-- Source: Lei 75-B/2020 [decreto] art. 278 n.º 5 (vigor 1900-01-01). List of a family doctor within 1917
weighted units. -/
def listWithinCeiling (weightedUnits : Nat) : Bool := decide (weightedUnits ≤ 1917)

/-- Source: Lei 75-B/2020 [decreto] art. 278 n.º 4 (vigor 1900-01-01). Family-medicine specialists to recruit in
2021 (two phases: April and October-November): 935. -/
def mgfRecruitment2021 : Nat := 935

/-- Source: Lei 75-B/2020 [decreto] art. 278 n.º 7 (vigor 1900-01-01). Hiring for primary care by 30 April 2021:
at least 630 nurses, 465 technical assistants and 110 operational assistants, open-ended contracts. -/
def primaryCareHiringMet (nurses techAssistants opAssistants : Nat) (openEnded : Bool) (d : Date) : Bool :=
  decide (630 ≤ nurses) && decide (465 ≤ techAssistants) && decide (110 ≤ opAssistants) && openEnded &&
    onOrBefore d (passaFim ⟨2021, 4, 30⟩)

/-- Source: Lei 75-B/2020 [decreto] art. 278 n.º 9 (vigor 1900-01-01). A family-medicine specialist who reaches the
normal pension age (DL 187/2007 art. 20, date `reachesAge` a parameter) in 2021 and stays in service gets, on
request, the incentives for shortage areas, from the date the age is reached. Returns the start date. -/
def pensionAgeIncentiveFrom (isMGF staysInService requested : Bool) (reachesAge : Date) : Option Date :=
  if isMGF && staysInService && requested && reachesAge.y = 2021 then some reachesAge else none

/-! ## Article 279 -/

/-- Source: Lei 75-B/2020 [decreto] art. 279 n.º 1 (vigor 1900-01-01). ICU reinforcement by 31 March 2021: 409 new
beds for a total of 914; 47 doctors, 626 nurses, 198 operational assistants. -/
def icuNewBeds : Nat := 409
/-- Source: Lei 75-B/2020 [decreto] art. 279 n.º 1 a) (vigor 1900-01-01). Total ICU beds after reinforcement. -/
def icuTotalBeds : Nat := 914

/-- Hiring target met by 31 March 2021, with open-ended contracts.

Source: Lei 75-B/2020 [decreto] art. 279 n.º 1 b) (vigor 1900-01-01). -/
def icuHiringMet (doctors nurses opAssistants : Nat) (openEnded : Bool) (d : Date) : Bool :=
  decide (47 ≤ doctors) && decide (626 ≤ nurses) && decide (198 ≤ opAssistants) && openEnded &&
    onOrBefore d (passaFim ⟨2021, 3, 31⟩)

/-- The full numbers hired by 31 March, on fixed-term contracts, do not meet the target. -/
example : [true, false].map (icuHiringMet 47 626 198 · ⟨2021, 3, 31⟩) = [true, false] := by
  decide +kernel

/-- The two figures imply a starting network of 505 ICU beds. -/
theorem icu_baseline : icuTotalBeds - icuNewBeds = 505 := by decide

/-! ## Article 285 -/

/-- Source: Lei 75-B/2020 [decreto] art. 285 (vigor 1900-01-01). State share of the pneumococcal vaccine in 2021
(milli-percent). Reading A (`readingB = false`): free for chronic respiratory patients; 69 % for others aged 65+
with prescription. Reading B: chronic respiratory patients aged 65+ get 69 %, younger ones free. -/
def vaccineShare (chronicRespiratory : Bool) (age : Nat) (prescribed readingB : Bool) : Rate :=
  if readingB && chronicRespiratory && 65 ≤ age then (if prescribed then 69000 else 0)
  else if chronicRespiratory then 100000
  else if 65 ≤ age && prescribed then 69000
  else 0

theorem vaccine_readings_differ :
    vaccineShare true 70 true false = 100000 ∧ vaccineShare true 70 true true = 69000 := by decide

theorem vaccine_readings_agree (c : Bool) (age : Nat) (p : Bool) (h : c = false ∨ age < 65) :
    vaccineShare c age p true = vaccineShare c age p false := by
  rcases h with h | h
  · subst h; simp [vaccineShare]
  · have : ¬ 65 ≤ age := by omega
    simp [vaccineShare, this]

/-! ## Article 287 -/

/-- Source: Lei 75-B/2020 [decreto] art. 287 n.º 1 e 3 (vigor 1900-01-01). 2021 SNS investment within the ceilings:
primary care up to 90 000 000 €, mental health up to 19 000 000 €. -/
def snsCeilingsRespected (primaryCare mentalHealth : Cents) : Bool :=
  decide (primaryCare ≤ 9000000000) && decide (mentalHealth ≤ 1900000000)

/-- Source: Lei 75-B/2020 [decreto] art. 287 n.º 2 e 4 (vigor 1900-01-01). Fixed 2021 amounts: Hospital Central do
Alentejo 25 868 861,24 €, Hospital do Seixal tender 5 505 975,20 €, RNCCI/RNCP 27 725 000 €. -/
def snsFixedAmounts : List Cents := [2586886124, 550597520, 2772500000]

/-! ## Article 288 -/

/-- Source: Lei 75-B/2020 [decreto] art. 288 (vigor 1900-01-01). Five child and adolescent community mental-health
teams in 2021, one per continental region, with up to 30 professionals in total. -/
def mentalHealthTeamsCompliant (teamsPerRegion : List Nat) (professionals : Nat) : Bool :=
  decide (teamsPerRegion.length = 5) && teamsPerRegion.all (· == 1) && decide (professionals ≤ 30)

end Law.Acts.Lei_75_B_2020.P046
