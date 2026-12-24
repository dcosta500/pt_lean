import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 2/2020 (Orçamento do Estado para 2020), arts. 205 to 257-A: forestry, justice, public administration, higher education, health

## Articles formalized (Lei 2/2020 [decreto])
* 205 (vespa velutina: EUR 5 000 000 cap, EUR 20 000 base, EUR 15 per nest, first-semester application),
  208 (forest special contribution: base rate on turnover minus investment deductions, 180-day regulation),
  209 (compulsory deposits: 30-day notice, forfeiture for eliminated cases), 210 (UC frozen in 2020),
  213 (seized vehicles: 30-day order, 15 December report), 214 (citizen shops: EUR 6 000 000 cap),
  215 (Espaço Cidadão: 5 % to 20 % share), 218 and 219 (60 and 90-day government deadlines),
  221 (digital archive substitution, relocation plan by end of first semester), 226 (PNAES deadlines, waivers),
  226-A (semi-annual publication from September 2020), 228 (accommodation complement), 229 (minimum base grant),
  231 (first instalments by 31 December), 232-A (annualised income), 233 (maximum tuition fee 697),
  236 (1 % update), 237 (disability of 60 % or more), 241 (credit terms up to 11 years),
  252 (hours bank of at least 12 hours), 257 (palliative care teams), 257-A (beds).

## Modelling choices and readings
* Money is `Cents`. Percentages of money are `Nat` percent and divide with floor (the text never says how to round).
* Where a government deadline "no prazo de N dias" has no stated start (arts. 208, 218, 219), the start is a parameter
  (the entry into force of the law).
* The periods in days (arts. 208, 209, 213, 218, 219) are consecutive days, by the Código Civil,
  art. 279, and an end on a Sunday or holiday passes to the next working day (`fimDoPrazo`). The
  other reading: working days, by the Código do Procedimento Administrativo, art. 87. That of art.
  213, a despacho of the judicial authorities in criminal proceedings: a period of the process,
  suspended in the judicial holidays, by the Código de Processo Civil, art. 138.
* "Até 31 de dezembro de 2020" and similar are inclusive. The yearly date of art. 231 n.º 2 passes
  too (`passaFim`); the other fixed dates are all of 2020, and none is a Sunday or holiday.
* Art. 226-A n.º 2: "com atualização semestral" is read as a frequency, so `nextUpdateDue` does not
  pass from a Sunday or holiday. The other reading: each update is an act with a last day, and it
  passes.
* Art. 205 n.º 2: "aprovada no primeiro semestre de 2020" is read as a decision dated between 1 January and 30 June 2020.
* Art. 208: the law fixes no rate; the rate (milli-percent) and the deductions are inputs. The text does not say whether
  deductions may take the contribution below zero; `contributionRaw` is unclamped, `contribution` is clamped at zero.
* Art. 228 n.º 1: the 50 % of the IAS is `ias * 50 / 100` (floor). The majoration cap of n.º 2/3 is an input
  (to be fixed by despacho), with the n.º 3 floor of 40 % of the IAS as a validity condition.
* Art. 232-A n.º 1 b): the formula is applied in the order written, `(income / months) * 12`, with integer division.
  "Per capita" is not applied again: the text defines the quotient it names.
* Art. 228 n.º 2: the limit is majored where the median rent of the region is "superior ao valor
  nacional do mesmo indicador"; that condition is an input (`majoredLimit` is then `some`). "Tem o
  seu valor majorado" is read as a limit not below the 50 % of n.º 1. So the 40 % of n.º 3 adds
  nothing (`minimum40_implied`).
* Art. 233: the cycles outside the four listed have no maximum. Their fee is set by the institution
  (Lei 37/2003, art. 16 n.os 4 to 6). The EUR 871 are those of art. 233 n.º 1 («reduzido de 871
  (euro) para 697 (euro)»). Lei 71/2018, art. 198 n.º 1, set that maximum, as twice the IAS, "a
  partir do ano letivo 2019/2020" and for the same four cycles, so `maxFee` gives none before that
  year. Its n.º 3 excludes the international students of DL 36/2014, and `maxFee` gives none for
  them in either year: art. 233 lowers the same maximum. The other reading: art. 233 does not
  repeat the exclusion, and its EUR 697 are for them too.
* Art. 236: 1 % update is `v * 101 / 100`.
* Judgment facts (relevant evidence, "durante o período estritamente necessário" of art. 226 n.º 5)
  are Bool inputs or omitted.

## Findings
None.

## Left out
Pure government duties without a computable condition (art. 218 a) and b), 252 a) and b), 257 n.º 1
to 4 and 6), publication and communication duties in art. 213 n.os 5 and 6, 214 n.º 2, 231 n.º 1,
cross-references to other acts. The periods of the properties listed later (art. 226): n.º 3 applies
those of DL 30/2019 "a partir da data de entrada em vigor dessa portaria", and n.º 4 "o prazo
previsto no n.º 2".
Art. 225-A is triaged (open-textured).
-/

namespace Law.Acts.Lei_2_2020.P004
open Law
open Law.Prazos (calendario ccEnd passaFim)

/-- The last of `dias` consecutive days after `inicio`; an end on a Sunday or holiday passes to the
next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-- A deadline of `days` days after `start` is met by `d` when `d` is not after its last day. -/
def onTime (start : Date) (days : Nat) (d : Date) : Bool := decide (d ≤ fimDoPrazo start days)

/-- Percentage of an amount, rounded down to the cent. -/
def pct (x : Cents) (p : Nat) : Cents := x * p / 100

/-! ## Art. 205 -/
namespace Art205

/-- Source: Lei 2/2020 [decreto] art. 205 n.º 1 (vigor 1900-01-01). The Fundo Florestal Permanente is allocated up to EUR 5 000 000. -/
def maxConsignation : Cents := 500000000

/-- Source: Lei 2/2020 [decreto] art. 205 n.º 2 (vigor 1900-01-01). Base subsidy of EUR 20 000 per municipality. -/
def baseSupport : Cents := 2000000

/-- Source: Lei 2/2020 [decreto] art. 205 n.º 3 (vigor 1900-01-01). EUR 15 for each primary or definitive nest or colony destroyed in the previous year and registered in SOSVESPA. -/
def perNest : Cents := 1500

/-- Source: Lei 2/2020 [decreto] art. 205 n.º 2 (vigor 1900-01-01). The application is approved in the first semester of 2020. -/
def approvalInTime (d : Date) : Bool := d.y == 2020 && 1 ≤ d.m && d.m ≤ 6

/-- Source: Lei 2/2020 [decreto] art. 205 n.º 1 (vigor 1900-01-01). Only municipalities in critical areas or in territories susceptible of proliferation are supported. -/
def eligible (inCriticalOrSusceptibleArea : Bool) : Bool := inCriticalOrSusceptibleArea

/-- Source: Lei 2/2020 [decreto] art. 205 n.º 2 e 3 (vigor 1900-01-01). Support of a municipality: base value plus EUR 15 per registered nest destroyed; zero if not eligible or not approved in time. -/
def support (inArea : Bool) (approvalDate : Date) (registeredNests : Nat) : Cents :=
  if eligible inArea && approvalInTime approvalDate then baseSupport + perNest * registeredNests else 0

/-- Source: Lei 2/2020 [decreto] art. 205 n.º 1 (vigor 1900-01-01). The sum of the supports respects the EUR 5 000 000 allocation. -/
def withinCap (supports : List Cents) : Bool := decide (supports.foldl (· + ·) 0 ≤ maxConsignation)

/-- The base support alone exhausts the cap at 250 municipalities: the 251st gets nothing, with or
without nests. With a single registered nest, already the 250th is not paid in full. -/
theorem base_exhausts_cap_at_250 : 250 * baseSupport = maxConsignation := by decide

theorem support_ge_base (nests : Nat) (d : Date) (h : approvalInTime d = true) :
    support true d nests ≥ baseSupport := by
  simp [support, eligible, h, baseSupport, perNest]
  show (2000000:Int) ≤ 2000000 + 1500 * (nests:Int)
  omega

end Art205

/-! ## Art. 208 -/
namespace Art208

/-- Source: Lei 2/2020 [decreto] art. 208 n.º 2 a) e b) (vigor 1900-01-01). Annual rate on turnover (milli-percent) minus the deductions for investment and conservation, in units of 10^-5 cent; zero if the taxpayer does not mainly carry out an intensive forest activity. -/
def contributionRaw (subject : Bool) (rate : Rate) (turnover deductions : Cents) : Int :=
  if subject then scaled turnover rate - deductions * 100000 else 0

/-- Source: Lei 2/2020 [decreto] art. 208 n.º 2 b) (vigor 1900-01-01). The contribution payable, reading the deduction as not creating a negative contribution. -/
def contribution (subject : Bool) (rate : Rate) (turnover deductions : Cents) : Int :=
  max 0 (contributionRaw subject rate turnover deductions)

/-- Source: Lei 2/2020 [decreto] art. 208 n.º 2 d) (vigor 1900-01-01). The proceeds go to the Fundo Florestal Permanente (tied to slow-growing forest species). -/
def proceedsToFFP : Bool := true

/-- Source: Lei 2/2020 [decreto] art. 208 n.º 3 (vigor 1900-01-01). The Government regulates within 180 days (from entry into force). -/
def regulationOnTime (entryIntoForce regulation : Date) : Bool := onTime entryIntoForce 180 regulation

theorem contribution_antitone_in_deductions (s : Bool) (r : Int) (t d1 d2 : Int) (h : d1 ≤ d2) :
    contribution s r t d2 ≤ contribution s r t d1 := by
  by_cases hs : s = true <;> simp [contribution, contributionRaw, hs, scaled] <;> omega

theorem contribution_nonneg (s : Bool) (r : Int) (t d : Int) : 0 ≤ contribution s r t d := by
  unfold contribution; omega

/-- Without the clamp, deductions above the gross amount would give a negative contribution (a credit); the text is silent. -/
theorem raw_can_be_negative : contributionRaw true 1000 100000 2000 < 0 := by decide

end Art208

/-! ## Art. 209 -/
namespace Art209

/-- Source: Lei 2/2020 [decreto] art. 209 n.º 1 (vigor 1900-01-01). Deposits existing at the CGD on 1 January 2004 and not yet transferred must be transferred immediately, without court order. -/
def mustTransferNow (depositDate : Date) (alreadyTransferred : Bool) : Bool :=
  decide (depositDate ≤ ⟨2004, 1, 1⟩) && !alreadyTransferred

/-- Source: Lei 2/2020 [decreto] art. 209 n.º 2 (vigor 1900-01-01). Deposits found later are transferred within 30 days of the notification by IGFEJ or a court. -/
def transferDeadline (notified : Date) : Date := fimDoPrazo notified 30

/-- Source: Lei 2/2020 [decreto] art. 209 n.º 2 (vigor 1900-01-01). The CGD complies when it transfers no later than 30 days after notification. -/
def transferOnTime (notified transferred : Date) : Bool := onTime notified 30 transferred

/-- Notified on Friday: the 30th day is a Sunday, and the period ends on Monday. -/
example : transferDeadline ⟨2020, 6, 5⟩ = ⟨2020, 7, 6⟩ := by decide +kernel

/-- Source: Lei 2/2020 [decreto] art. 209 n.º 3 (vigor 1900-01-01). Amounts held for eliminated judicial proceedings, after the administrative retention periods, are forfeited to IGFEJ. -/
def forfeitedToIGFEJ (processEliminated retentionPeriodElapsed : Bool) : Bool := processEliminated && retentionPeriodElapsed

end Art209

/-! ## Art. 210 -/
namespace Art210

/-- Source: Lei 2/2020 [decreto] art. 210 (vigor 1900-01-01). In 2020 the automatic update of the unidade de conta stays suspended: the court-costs value is the 2019 value whatever the automatic update would give. -/
def courtCostsUC2020 (uc2019 : Cents) (_automaticallyUpdated : Cents) : Cents := uc2019

theorem ignores_update (u a : Int) : courtCostsUC2020 u a = u := rfl

end Art210

/-! ## Art. 213 -/
namespace Art213

/-- Source: Lei 2/2020 [decreto] art. 213 n.º 1 e 2 (vigor 1900-01-01). Vehicles, vessels and aircraft seized in criminal proceedings before the entry into force of art. 185 n.º 4 CPP are to be sent to the GAB, whatever the phase of the proceedings. -/
def mustBeSentToGAB (seizedDate cppArt185n4Entry : Date) (isVehicleVesselOrAircraft : Bool) : Bool :=
  isVehicleVesselOrAircraft && decide (seizedDate < cppArt185n4Entry)

/-- Source: Lei 2/2020 [decreto] art. 213 n.º 1 (vigor 1900-01-01). The despacho is due within 30 days after the entry into force of the law. -/
def orderOnTime (entryIntoForce orderDate : Date) : Bool := onTime entryIntoForce 30 orderDate

/-- Source: Lei 2/2020 [decreto] art. 213 n.º 3 e 4 (vigor 1900-01-01). With the asset the judicial authority communicates its probative value and probability of forfeiture; if it is relevant evidence, the GAB must be told when it stops being so. -/
def mustInformWhenNoLongerEvidence (flaggedRelevantEvidence noLongerRelevant : Bool) : Bool := flaggedRelevantEvidence && noLongerRelevant

/-- Source: Lei 2/2020 [decreto] art. 213 n.º 7 (vigor 1900-01-01). IGFEJ reports on 2020 by 15 December 2020. -/
def reportOnTime (d : Date) : Bool := decide (d ≤ ⟨2020, 12, 15⟩)

end Art213

/-! ## Art. 214 -/
namespace Art214

/-- Source: Lei 2/2020 [decreto] art. 214 n.º 1 (vigor 1900-01-01). Annual maximum transfer to municipalities managing citizen shops: EUR 6 000 000. -/
def annualCap : Cents := 600000000

/-- Source: Lei 2/2020 [decreto] art. 214 n.º 1 (vigor 1900-01-01). Reimbursement of the expenses borne, only for managing municipalities, within the annual cap (applied to the total of all municipalities). -/
def reimbursement (isManagingMunicipality : Bool) (expenses : Cents) : Cents := if isManagingMunicipality then expenses else 0

/-- Source: Lei 2/2020 [decreto] art. 214 n.º 1 (vigor 1900-01-01). Total reimbursements stay within EUR 6 000 000 a year. -/
def totalWithinCap (reimbursements : List Cents) : Bool := decide (reimbursements.foldl (· + ·) 0 ≤ annualCap)

/-- Source: Lei 2/2020 [decreto] art. 214 n.º 3 (vigor 1900-01-01). The DGTF opinion is not needed for protocols whose reimbursable expenses contain no space-use component of the price. -/
def dgtfOpinionNeeded (hasSpaceUseComponent : Bool) : Bool := hasSpaceUseComponent

end Art214

/-! ## Art. 215 -/
namespace Art215

/-- Source: Lei 2/2020 [decreto] art. 215 (vigor 1900-01-01). The portaria must fix the managing entity's share of each fee between 5 % and 20 % (milli-percent). -/
def validShare (r : Rate) : Bool := decide (5000 ≤ r ∧ r ≤ 20000)

/-- Source: Lei 2/2020 [decreto] art. 215 (vigor 1900-01-01). Revenue of the managing entity from a fee, in units of 10^-5 cent. -/
def entityRevenue (fee : Cents) (r : Rate) : Int := scaled fee r

theorem revenue_bounds (fee : Int) (r : Int) (hf : 0 ≤ fee) (h : validShare r = true) :
    fee * 5000 ≤ entityRevenue fee r ∧ entityRevenue fee r ≤ fee * 20000 := by
  simp [validShare] at h
  unfold entityRevenue scaled
  exact ⟨Int.mul_le_mul_of_nonneg_left h.1 hf, Int.mul_le_mul_of_nonneg_left h.2 hf⟩

end Art215

/-! ## Art. 218, 219, 221 -/
namespace Art218

/-- Source: Lei 2/2020 [decreto] art. 218 (vigor 1900-01-01). The Government approves the Teatro Camões plan and the São Carlos measures within 60 days. -/
def approvalOnTime (entryIntoForce approval : Date) : Bool := onTime entryIntoForce 60 approval

end Art218

namespace Art219

/-- Source: Lei 2/2020 [decreto] art. 219 n.º 2 (vigor 1900-01-01). The programme for artists with functional diversity is regulated within 90 days. -/
def regulationOnTime (entryIntoForce regulation : Date) : Bool := onTime entryIntoForce 90 regulation

/-- Source: Lei 2/2020 [decreto] art. 219 n.º 1 (vigor 1900-01-01). The programme is developed during 2020. -/
def duringProgrammeYear (d : Date) : Bool := d.y == 2020

end Art219

namespace Art221

/-- Digital storage may replace physical archives only by despacho of both ministers, within a
programme of simplification or of reduction of expenses, and keeping security, accessibility and
publicity. Source: Lei 2/2020 [decreto] art. 221 n.º 1 (vigor 1900-01-01). -/
def digitalSubstitutionAllowed (despachoBothMembers inProgramme securityOk accessibilityOk
    publicityOk : Bool) : Bool :=
  despachoBothMembers && inProgramme && securityOk && accessibilityOk && publicityOk

/-- Source: Lei 2/2020 [decreto] art. 221 n.º 2 (vigor 1900-01-01). Central administration bodies with archives in the concelho of Lisbon must have a relocation plan by the end of the first semester of 2020, unless dispensed. -/
def mustHaveRelocationPlan (centralAdministration archivesInLisbon dispensed : Bool) : Bool :=
  centralAdministration && archivesInLisbon && !dispensed

/-- Source: Lei 2/2020 [decreto] art. 221 n.º 2 (vigor 1900-01-01). The plan is in time when established by 30 June 2020. -/
def planOnTime (d : Date) : Bool := decide (d ≤ ⟨2020, 6, 30⟩)

end Art221

/-! ## Art. 226 and 226-A -/
namespace Art226

/-- Source: Lei 2/2020 [decreto] art. 226 n.º 1 (vigor 1900-01-01). Waiver of arts. 54, 59 n.º 3 and 67 n.º 2 b) of DL 280/2007 for student-housing part of the listed properties, if the entities are covered by art. 1 n.º 1 and by despacho of the three members of Government. -/
def waiverAllowed (inAnexoIIIOrAnexoIINotInFNRE studentHousingPart entityCovered despachoOfThree : Bool) : Bool :=
  inAnexoIIIOrAnexoIINotInFNRE && studentHousingPart && entityCovered && despachoOfThree

/-- Source: Lei 2/2020 [decreto] art. 226 n.º 2 (vigor 1900-01-01). The deadline of art. 4 n.º 1 of DL 30/2019 is extended to 30 June 2020. -/
def art4Deadline : Date := ⟨2020, 6, 30⟩

/-- Source: Lei 2/2020 [decreto] art. 226 n.º 2 (vigor 1900-01-01). The deadline of art. 5 of DL 30/2019 is extended to 31 December 2020. -/
def art5Deadline : Date := ⟨2020, 12, 31⟩

/-- Source: Lei 2/2020 [decreto] art. 226 n.º 3 e 4 (vigor 1900-01-01). Further properties may be listed by portaria only during 2020. -/
def portariaListingAllowed (portariaDate : Date) : Bool := portariaDate.y == 2020

/-- Source: Lei 2/2020 [decreto] art. 226 n.º 5 e 6 (vigor 1900-01-01). Waiver of the return on participation units for in-kind entries, for student housing, by despacho (State and institutes) or by decision of the competent body (municipalities and higher education institutions). -/
def returnWaiverAllowed (forStudentHousing : Bool) (isStateOrInstitute despacho isMunicipalityOrHEI competentBodyDecision : Bool) : Bool :=
  forStudentHousing && ((isStateOrInstitute && despacho) || (isMunicipalityOrHEI && competentBodyDecision))

theorem deadline_order : art4Deadline < art5Deadline := by decide

end Art226

namespace Art226A

/-- The date six months later (same day, limited to the month's length). -/
def plusSixMonths (d : Date) : Date :=
  let m := if d.m + 6 > 12 then d.m + 6 - 12 else d.m + 6
  let y := if d.m + 6 > 12 then d.y + 1 else d.y
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- Source: Lei 2/2020 [decreto] art. 226-A n.º 2 (vigor 2020-07-25). The data are published from September 2020 and updated every six months. -/
def firstPublication : Date := ⟨2020, 9, 1⟩

/-- Next semi-annual update after a publication date, read as a frequency: it does not pass from a
Sunday or holiday. Source: Lei 2/2020 [decreto] art. 226-A n.º 2 (vigor 2020-07-25). -/
def nextUpdateDue (publication : Date) : Date := plusSixMonths publication

/-- Source: Lei 2/2020 [decreto] art. 226-A n.º 1 (vigor 2020-07-25). Required content: location and number of students, expected opening date and the increase over previous supply. -/
def contentComplete (location studentsNumber openingDate increase : Bool) : Bool := location && studentsNumber && openingDate && increase

theorem update_is_later_month (d : Date) (h : d.m ≤ 12) :
    d.y * 100 + d.m < (plusSixMonths d).y * 100 + (plusSixMonths d).m := by
  unfold plusSixMonths
  by_cases hm : d.m + 6 > 12 <;> simp [hm] <;> omega

end Art226A

/-! ## Art. 228 and 229 -/
namespace Art228

/-- Source: Lei 2/2020 [decreto] art. 228 n.º 1 (vigor 1900-01-01). Base limit of the monthly complement: 50 % of the IAS. -/
def baseLimit (ias : Cents) : Cents := pct ias 50

/-- A majored limit is not below the limit of n.º 1, nor below 40 % of the IAS.
Source: Lei 2/2020 [decreto] art. 228 n.os 2 e 3 (vigor 1900-01-01). -/
def validMajoredLimit (ias majoredLimit : Cents) : Bool :=
  decide (baseLimit ias ≤ majoredLimit) && decide (pct ias 40 ≤ majoredLimit)

/-- The minimum of n.º 3 adds nothing: whoever respects the 50 % of n.º 1 is above it. -/
theorem minimum40_implied (ias c : Cents) (h0 : 0 ≤ ias) (h : baseLimit ias ≤ c) :
    validMajoredLimit ias c = true := by
  simp only [validMajoredLimit, baseLimit, pct, Cents, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- Source: Lei 2/2020 [decreto] art. 228 n.º 1 e 2 (vigor 1900-01-01). Monthly complement for a displaced scholarship student without a place in a residence: the housing cost paid and proven by receipt, up to the limit (50 % of the IAS, or the majored limit from 2020/2021). -/
def complement (ias paid : Cents) (displacedScholar withoutResidence : Bool) (majoredLimit : Option Cents) : Cents :=
  if displacedScholar && withoutResidence then
    min paid (match majoredLimit with | none => baseLimit ias | some c => c)
  else 0

theorem complement_le_paid (ias paid : Int) (a b : Bool) (m : Option Int) (h : 0 ≤ paid) :
    complement ias paid a b m ≤ paid := by
  unfold complement
  split
  · exact Int.min_le_left _ _
  · exact h

/-- With a valid majored limit, nobody receives less than under the limit of n.º 1. -/
theorem majoration_never_lowers (ias paid c : Int) (hv : validMajoredLimit ias c = true) :
    complement ias paid true true none ≤ complement ias paid true true (some c) := by
  simp only [validMajoredLimit, Bool.and_eq_true, decide_eq_true_eq] at hv
  simp only [complement, Bool.and_self, if_true]
  exact Int.le_min.mpr ⟨Int.min_le_left _ _, Int.le_trans (Int.min_le_right _ _) hv.1⟩

/-- With a valid majored limit, a student paying at least 40 % of the IAS always receives at least 40 % of the IAS. -/
theorem complement_floor (ias paid c : Int) (hv : validMajoredLimit ias c = true) (hp : pct ias 40 ≤ paid) :
    pct ias 40 ≤ complement ias paid true true (some c) := by
  simp only [validMajoredLimit, Bool.and_eq_true, decide_eq_true_eq] at hv
  simp only [complement, Bool.and_self, if_true]
  exact Int.le_min.mpr ⟨hp, hv.2⟩

end Art228

namespace Art229

/-- Source: Lei 2/2020 [decreto] art. 229 (vigor 1900-01-01). From 2020/2021 the minimum annual base grant is 125 % of the tuition fee actually paid, up to 125 % of the maximum fee for the first cycle in that year. -/
def minBaseGrant (feePaid maxFirstCycleFee : Cents) : Cents := min (pct feePaid 125) (pct maxFirstCycleFee 125)

theorem minBaseGrant_le_cap (p m : Int) : minBaseGrant p m ≤ pct m 125 := by
  unfold minBaseGrant; exact Int.min_le_right _ _

end Art229

/-! ## Art. 231, 232-A, 233 -/
namespace Art231

/-- From 2020/2021 the first amounts of the grant (September to December) are paid to all grantees
by 31 December of each year. Source: Lei 2/2020 [decreto] art. 231 n.º 2 (vigor 1900-01-01). -/
def firstInstalmentDeadline (calendarYear : Nat) : Date := passaFim ⟨calendarYear, 12, 31⟩

/-- Source: Lei 2/2020 [decreto] art. 231 n.º 2 (vigor 1900-01-01). The rule applies for academic years starting in 2020 or later; the instalment covers four months. -/
def firstInstalment (academicYearStart : Nat) (monthly : Cents) : Cents := if 2020 ≤ academicYearStart then 4 * monthly else 0

/-- Source: Lei 2/2020 [decreto] art. 231 n.º 2 (vigor 1900-01-01). Payment is in time when made by 31 December of the year. -/
def paidOnTime (calendarYear : Nat) (paid : Date) : Bool := decide (paid ≤ firstInstalmentDeadline calendarYear)

/-- 31 December 2023 is a Sunday and the next day a holiday: the end passes to Tuesday. -/
example : firstInstalmentDeadline 2023 = ⟨2024, 1, 2⟩ ∧
    firstInstalmentDeadline 2020 = ⟨2020, 12, 31⟩ := by decide +kernel

end Art231

namespace Art232A

/-- Source: Lei 2/2020 [decreto] art. 232-A n.º 1 b) (vigor 2020-07-25). Revised income of 2020: total income received divided by the whole months elapsed up to the request, times 12. -/
def annualisedIncome (totalReceived : Cents) (monthsElapsed : Nat) : Cents :=
  if monthsElapsed = 0 then 0 else totalReceived / monthsElapsed * 12

/-- Source: Lei 2/2020 [decreto] art. 232-A n.º 1 a) (vigor 2020-07-25). Exceptionally, household income may be the sum of income of applicant and household over the 12 months before the application. -/
def trailing12MonthsIncome (monthlyIncomes : List Cents) : Cents := (monthlyIncomes.take 12).foldl (· + ·) 0

/-- Source: Lei 2/2020 [decreto] art. 232-A n.º 1 b) e 2 (vigor 2020-07-25). The grant is revised on request of the student, or when household composition or economic situation changed significantly in 2020. -/
def revisionApplies (studentRequest compositionChanged significantChange : Bool) : Bool := studentRequest || compositionChanged || significantChange

/-- Floor division before multiplying never overstates the exact annualisation. -/
theorem annualised_le_exact (t : Int) (m : Nat) (hm : 0 < m) :
    annualisedIncome t m * m ≤ t * 12 := by
  have h1 : 0 < (m : Int) := by exact_mod_cast hm
  have h2 : t / m * m ≤ t := Int.ediv_mul_le t (by omega)
  have : annualisedIncome t m = t / m * 12 := by simp [annualisedIncome]; omega
  rw [this]
  have := Int.mul_le_mul_of_nonneg_right h2 (by decide : (0:Int) ≤ 12)
  calc t / ↑m * 12 * ↑m = t / ↑m * ↑m * 12 := by rw [Int.mul_right_comm]
    _ ≤ t * 12 := this

end Art232A

namespace Art233

/-- Cycles of studies relevant for the maximum fee. -/
inductive Cycle
  | licenciado
  | integradoMestre
  | mestreIndispensavelParaProfissao
  | tesp
  | other
  deriving DecidableEq

/-- Source: Lei 2/2020 [decreto] art. 233 n.º 2 (vigor 1900-01-01). The reduction covers the licenciado cycle, integrated master, master indispensable for a profession (together with a licenciado), and TeSP. -/
def reduced : Cycle → Bool
  | .other => false
  | _ => true

/-- Maximum tuition fee in public higher education for the listed cycles: EUR 697 from 2020/2021 and
EUR 871 in 2019/2020. `none`: there is no maximum (another cycle, an earlier year, or an
international student).
Source: Lei 2/2020 [decreto] art. 233 n.º 1 (vigor 1900-01-01).
Source: Lei 71/2018 [corpo] art. 198 n.os 1 and 3 (vigor 2019-01-01). -/
def maxFee (international : Bool) (academicYearStart : Nat) (c : Cycle) : Option Cents :=
  if international || !reduced c || academicYearStart < 2019 then none
  else if academicYearStart = 2019 then some 87100
  else some 69700

theorem reduction_amount : maxFee false 2019 .licenciado = some (69700 + 17400) ∧
    maxFee false 2020 .licenciado = some 69700 := by decide

example : maxFee true 2020 .licenciado = none := by decide

/-- A master's degree outside n.º 2 has no maximum fee in any year. -/
theorem other_cycles_no_maximum (i : Bool) (y : Nat) : maxFee i y .other = none := by
  simp [maxFee, reduced]

/-- With the 2020/2021 maximum fee, 125 % of it (the cap of art. 229) is EUR 871.25. -/
theorem art229_cap_2020 :
    (maxFee false 2020 .licenciado).map (Art229.minBaseGrant 100000) = some 87125 := by decide

end Art233

/-! ## Art. 236, 237, 241 -/
namespace Art236

/-- Source: Lei 2/2020 [decreto] art. 236 (vigor 1900-01-01). Monthly maintenance subsidies of FCT research grants are updated by 1 % (floor), without prejudice to other updates. -/
def updated (monthlySubsidy : Cents) : Cents := monthlySubsidy * 101 / 100

theorem updated_ge (v : Int) (h : 0 ≤ v) : v ≤ updated v := by unfold updated; show v ≤ v * 101 / 100; omega

end Art236

namespace Art237

/-- Source: Lei 2/2020 [decreto] art. 237 n.º 1 (vigor 1900-01-01). From 2020/2021 students proven to have a degree of disability of 60 % or more are eligible for a grant. -/
def eligible (academicYearStart disabilityPct : Nat) (enrolled : Bool) : Bool :=
  enrolled && decide (2020 ≤ academicYearStart) && decide (60 ≤ disabilityPct)

/-- Source: Lei 2/2020 [decreto] art. 237 n.º 2 (vigor 1900-01-01). The grant equals the tuition fee actually paid, up to the FCT maximum fee subsidy for a doctorate. -/
def grant (feePaid fctMaxDoctoralFeeSubsidy : Cents) : Cents := min feePaid fctMaxDoctoralFeeSubsidy

theorem grant_le_paid (p m : Int) : grant p m ≤ p := by unfold grant; exact Int.min_le_left _ _

theorem boundary : eligible 2020 59 true = false ∧ eligible 2020 60 true = true := by decide

end Art237

namespace Art241

/-- Source: Lei 2/2020 [decreto] art. 241 (vigor 1900-01-01). Exceptionally, credits guaranteed under Lei 112/97 for school infrastructure financed by the Council of Europe Development Bank may have utilisation terms up to 11 years, with the authorisation of that regime. -/
def termAllowed (financedByCEB schoolInfrastructure authorised : Bool) (years : Nat) : Bool :=
  financedByCEB && schoolInfrastructure && authorised && decide (years ≤ 11)

end Art241

/-! ## Art. 252, 257, 257-A -/
namespace Art252

/-- Source: Lei 2/2020 [decreto] art. 252 c) (vigor 1900-01-01). The yearly hours bank for families with a deaf parent and a school-age child is at least 12 hours. -/
def hoursBankValid (hoursPerYear : Nat) : Bool := decide (12 ≤ hoursPerYear)

/-- Source: Lei 2/2020 [decreto] art. 252 c) (vigor 1900-01-01). Beneficiary families: a deaf parent and a child of school age. -/
def familyEligible (deafParent childOfSchoolAge : Bool) : Bool := deafParent && childOfSchoolAge

end Art252

namespace Art257

/-- Source: Lei 2/2020 [decreto] art. 257 n.º 5 (vigor 2020-07-25). The plan creates at least 20 ECSCP in each of 2020 and 2021. -/
def minNewTeams (year : Nat) : Nat := if year = 2020 ∨ year = 2021 then 20 else 0

/-- Source: Lei 2/2020 [decreto] art. 257 n.º 5 (vigor 2020-07-25). A plan (new teams per year) satisfies the minimum in 2020 and 2021. -/
def planOk (newTeams : Nat → Nat) : Bool := decide (20 ≤ newTeams 2020 ∧ 20 ≤ newTeams 2021)

/-- Source: Lei 2/2020 [decreto] art. 257 n.º 5 (vigor 2020-07-25). Coverage goal: at least one ECSCP per ACES or local health unit. -/
def coverageOk (teamsPerACES : Nat) : Bool := decide (1 ≤ teamsPerACES)

/-- Source: Lei 2/2020 [decreto] art. 257 n.º 7 (vigor 2020-07-25). The schedule with deadlines and amounts is presented by 31 July. -/
def scheduleOnTime (d : Date) : Bool := decide (d ≤ ⟨2020, 7, 31⟩)

theorem two_year_total (f : Nat → Nat) (h : planOk f = true) : 40 ≤ f 2020 + f 2021 := by
  simp [planOk] at h; omega

end Art257

namespace Art257A

/-- Source: Lei 2/2020 [decreto] art. 257-A n.º 1 (vigor 2020-07-25). Acute-care capacity increases by 800 beds by the end of 2020. -/
def acuteTargetMet (addedBeds : Nat) (d : Date) : Bool := decide (800 ≤ addedBeds) && decide (d ≤ ⟨2020, 12, 31⟩)

/-- Source: Lei 2/2020 [decreto] art. 257-A n.º 2 (vigor 2020-07-25). Intensive-care beds reach 950 in September 2020 (read as by 30 September). -/
def icuTargetMet (beds : Nat) (d : Date) : Bool := decide (950 ≤ beds) && decide (d ≤ ⟨2020, 9, 30⟩)

end Art257A

end Law.Acts.Lei_2_2020.P004
