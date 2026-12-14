import Law.Common

/-!
# DL 10/2010 (gestão de resíduos de extracção), batch 002: fees, reporting, inventory, transitional regime, entry into force

## Articles formalized
* Art. 47 n.ºs 1, 2 (reporting deadlines to the European Commission).
* Art. 48 n.ºs 1, 2 (inventory of closed waste facilities and its deadline).
* Art. 49 n.ºs 1, 2, 4, 5 (licensing fees: which acts, refund, split of proceeds, annual update).
* Art. 51 n.ºs 1 to 4 (transitional regime).
* Art. 55 (entry into force 15 days after publication).

## Modelling choices and readings
* Art. 47: a period of "três anos" / "um ano" ends on a date supplied by the caller; the deadline is that date plus 9 / 3
  months, counted by `addMonths` (same day-of-month, or the last day of the month if it does not exist).
  "Deve remeter ... no prazo" is read as: in time iff the sending date is not after the deadline. The text does not say when the
  first three-year period starts, so the end of the period is an input.
* Art. 48 n.º 1: the two conditions ("impactos ambientais negativos graves" / "susceptíveis de se tornar ... ameaça grave")
  are judgment facts, so they are `Bool` inputs; they are alternatives ("ou"). "Encerradas" includes abandoned ones.
  n.º 2: "até 1 de Maio de 2012" is read as inclusive.
* Art. 49 n.º 3 (amounts set by portaria) are inputs. n.º 4: the 40 % is "repartir em partes iguais" among the consulted
  entities; amounts are exact in units of 10^-5 cent (`Law.scaled`), the equal share uses integer division and the
  remainder is exposed. n.º 5: "arredondando-se o resultado para a casa decimal superior" is read as rounding the
  updated fee up to the next whole cent; the CPI change is an input in milli-percent (may be negative).
* Art. 51: the operators' status on the stated dates is given by `Bool` inputs and an optional closure date.
  n.º 1 b) "do disposto no artigo anterior" (art. 50, cyanide limits with their own dates) has no 2012 deadline here.
  n.º 4: provisions are `(artigo, número)` pairs; "artigos 28.º a 35.º" etc. are whole articles, so the number is ignored
  for them. n.º 4 b) "estejam a concluir os procedimentos de encerramento" is a judgment `Bool`. "Encerradas até
  1 de Maio de 2008" is read as closure date <= 2008-05-01.
* Art. 55: "15 dias após a data da sua publicação" is read as publication date + 15 days (the day of publication is not counted).

## Findings
None.

## Left out
Art. 46 (triaged: only refers to the RJCE and Lei 50/2006), art. 47 n.ºs 3, 4 (duties to supply information, no condition),
art. 48 n.ºs 3, 4 (public access; reference to Commission methodologies), art. 49 n.º 3 amounts (fixed by portaria).
-/

namespace Law.Acts.DL_10_2010.P002

open Law

/-! ### Calendar helper -/

/-- Add `k` months keeping the day of month, or the last day of the target month if it does not exist. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ### Art. 47 -/

/-- Source: DL 10/2010 [decreto] art. 47 n.º 1 (vigor 2013-02-23). Deadline for the triennial report to the Commission: 9 months after the end of the three-year period. -/
def reportDeadline (endOfThreeYearPeriod : Date) : Date := addMonths endOfThreeYearPeriod 9

/-- Source: DL 10/2010 [decreto] art. 47 n.º 1 (vigor 2013-02-23). The report sent on `sent` is in time iff it is not after the deadline. -/
def reportInTime (endOfThreeYearPeriod sent : Date) : Bool :=
  decide (sent ≤ reportDeadline endOfThreeYearPeriod)

/-- Source: DL 10/2010 [decreto] art. 47 n.º 2 (vigor 2013-02-23). Deadline for forwarding the operators' serious occurrences and accidents: 3 months after the end of the one-year period. -/
def accidentsDeadline (endOfYearPeriod : Date) : Date := addMonths endOfYearPeriod 3

/-- Source: DL 10/2010 [decreto] art. 47 n.º 2 (vigor 2013-02-23). The annual transmission sent on `sent` is in time iff not after the deadline. -/
def accidentsInTime (endOfYearPeriod sent : Date) : Bool :=
  decide (sent ≤ accidentsDeadline endOfYearPeriod)

/-! ### Art. 48 -/

/-- Source: DL 10/2010 [decreto] art. 48 n.º 1 (vigor 1900-01-01). A closed (or abandoned) waste facility must be in the inventory iff it causes serious negative environmental impacts or is likely to become a serious threat in the short or medium term. -/
def mustBeInventoried (closedOrAbandoned seriousNegativeImpacts likelySeriousThreat : Bool) : Bool :=
  closedOrAbandoned && (seriousNegativeImpacts || likelySeriousThreat)

/-- Source: DL 10/2010 [decreto] art. 48 n.º 2 (vigor 1900-01-01). The inventory deadline: 1 May 2012. -/
def inventoryDeadline : Date := ⟨2012, 5, 1⟩

/-- Source: DL 10/2010 [decreto] art. 48 n.º 2 (vigor 1900-01-01). The inventory completed on `done` is in time iff `done` is not after 1 May 2012. -/
def inventoryInTime (done : Date) : Bool := decide (done ≤ inventoryDeadline)

/-! ### Art. 49 -/

/-- The acts for which a fee is charged. -/
inductive FeeAct
  | projectApproval    -- a) aprovação do projecto
  | licenceIssue       -- b) emissão da licença
  | inspection         -- c) cada auto de vistoria
  | licenceReassessment -- d) reavaliação e actualização da licença
  deriving DecidableEq, Repr

/-- Source: DL 10/2010 [decreto] art. 49 n.º 1 (vigor 1900-01-01). The fee payable for an act: the amount set by portaria for that act (n.º 3, input). One fee for each inspection report. -/
def feeFor (amount : FeeAct → Cents) (act : FeeAct) (numberOfInspections : Nat) : Cents :=
  match act with
  | .inspection => amount .inspection * numberOfInspections
  | a => amount a

/-- Source: DL 10/2010 [decreto] art. 49 n.º 2 (vigor 1900-01-01). Refund of the fee paid: the whole fee if the application is rejected outright under art. 24, nothing otherwise. -/
def feeRefund (paid : Cents) (rejectedLiminarlyArt24 : Bool) : Cents :=
  if rejectedLiminarlyArt24 then paid else 0

/-- Source: DL 10/2010 [decreto] art. 49 n.º 4 a) (vigor 1900-01-01). Share of the fee proceeds kept by the licensing entity: 60 % (in 10^-5 cent). -/
def licensingEntityShare (proceeds : Cents) : Int := scaled proceeds 60000

/-- Source: DL 10/2010 [decreto] art. 49 n.º 4 b) (vigor 1900-01-01). The 40 % to be split among the consulted entities (in 10^-5 cent). -/
def consultedPool (proceeds : Cents) : Int := scaled proceeds 40000

/-- Source: DL 10/2010 [decreto] art. 49 n.º 4 b) (vigor 1900-01-01). Equal share of each of `n` consulted entities (integer division; the remainder is `consultedRemainder`). -/
def consultedShare (proceeds : Cents) (n : Nat) : Int := consultedPool proceeds / n

/-- Source: DL 10/2010 [decreto] art. 49 n.º 4 b) (vigor 1900-01-01). What the equal split leaves undistributed. -/
def consultedRemainder (proceeds : Cents) (n : Nat) : Int := consultedPool proceeds % n

/-- Source: DL 10/2010 [decreto] art. 49 n.º 5 (vigor 1900-01-01). Annual update of a fee (in cents) by the INE consumer price index change (milli-percent), rounded up to the next cent. -/
def updatedFee (fee : Cents) (cpiChange : Rate) : Cents :=
  -(((-(fee * (100000 + cpiChange))) / 100000))

/-! ### Art. 51 -/

/-- A waste facility and its history, as far as the transitional regime looks at it. -/
structure Facility where
  operatingOn2006_05_01 : Bool
  operatingOn2008_05_01 : Bool
  licensedBefore2008_05_01 : Bool
  /-- date from which the facility is effectively closed, if it is. -/
  closedOn : Option Date
  /-- date it last accepted waste, if it has stopped. -/
  stoppedAcceptingWasteOn : Option Date
  /-- judgment: it is concluding the closure procedures under the applicable law or approved programmes. -/
  concludingClosure : Bool

/-- The kind of obligation under the decree-law that a transitional deadline is asked about. -/
inductive Obligation
  | general           -- the rest of the decree-law
  | financialGuarantee -- art. 31
  | cyanide           -- art. 50
  deriving DecidableEq, Repr

private def onOrBefore (d : Option Date) (limit : Date) : Bool :=
  match d with
  | some x => decide (x ≤ limit)
  | none => false

/-- Source: DL 10/2010 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Facility closed by 1 May 2008. -/
def closedByMay2008 (f : Facility) : Bool := onOrBefore f.closedOn ⟨2008, 5, 1⟩

/-- Source: DL 10/2010 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Operators covered by the transitional deadline: facilities operating on 1 May 2008 or already licensed, except (n.º 2) those closed by that date. -/
def coveredByTransitional (f : Facility) : Bool :=
  (f.operatingOn2008_05_01 || f.licensedBefore2008_05_01) && !closedByMay2008 f

/-- Source: DL 10/2010 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Compliance deadline for a covered operator: 1 May 2012 in general, 1 May 2014 for the financial guarantee (art. 31) and none for art. 50 (which has its own dates). -/
def complianceDeadline (o : Obligation) : Option Date :=
  match o with
  | .general => some ⟨2012, 5, 1⟩
  | .financialGuarantee => some ⟨2014, 5, 1⟩
  | .cyanide => none

/-- Source: DL 10/2010 [decreto] art. 51 n.º 1 (vigor 1900-01-01). An operator of a covered facility complies in time with obligation `o` when it complies on `date` and `date` is not after the deadline; for art. 50 the transitional deadline does not apply. -/
def transitionalOnTime (f : Facility) (o : Obligation) (date : Date) : Bool :=
  match complianceDeadline o with
  | some limit => !coveredByTransitional f || decide (date ≤ limit)
  | none => true

/-- Source: DL 10/2010 [decreto] art. 51 n.º 3 (vigor 1900-01-01). Operators of facilities that operated on 1 May 2006 and closed before 1 May 2008 must adopt measures for art. 6 n.º 1 and Lei 58/2005. -/
def mustAdoptClosureMeasures (f : Facility) : Bool :=
  f.operatingOn2006_05_01 && match f.closedOn with
    | some c => decide (c < (⟨2008, 5, 1⟩ : Date))
    | none => false

/-- Source: DL 10/2010 [decreto] art. 51 n.º 4 (vigor 1900-01-01). The provisions listed in n.º 4: art. 10; art. 13 n.ºs 1 to 5; arts. 15 to 17; art. 19 n.º 1; arts. 21 to 26; arts. 28 to 35. -/
def listedProvision (art : Nat) (num : Nat) : Bool :=
  art == 10 || (art == 13 && 1 ≤ num && num ≤ 5) || (15 ≤ art && art ≤ 17)
    || (art == 19 && num == 1) || (21 ≤ art && art ≤ 26) || (28 ≤ art && art ≤ 35)

/-- Source: DL 10/2010 [decreto] art. 51 n.º 4 (vigor 1900-01-01). Facility excluded from the listed provisions: it stopped accepting waste before 1 May 2006, or is concluding closure, or has been effectively closed on 31 December 2010. -/
def excludedFromListed (f : Facility) : Bool :=
  (match f.stoppedAcceptingWasteOn with
    | some d => decide (d < (⟨2006, 5, 1⟩ : Date))
    | none => false)
  || f.concludingClosure || onOrBefore f.closedOn ⟨2010, 12, 31⟩

/-- Source: DL 10/2010 [decreto] art. 51 n.º 4 (vigor 1900-01-01). Whether provision `(art, num)` applies to the facility under the transitional rule n.º 4 (it does not if listed and the facility is excluded). -/
def provisionApplies (f : Facility) (art num : Nat) : Bool :=
  !(listedProvision art num && excludedFromListed f)

/-! ### Art. 55 -/

/-- Source: DL 10/2010 [decreto] art. 55 (vigor 1900-01-01). Entry into force: 15 days after the publication date. -/
def entryIntoForce (publication : Date) : Date := Date.addDays publication 15

/-! ### Theorems -/

/-- Art. 47: the report deadline is never before the end of the period it refers to (any month 1..12, day <= 31). -/
theorem reportDeadline_after (t : Date) (hm : 1 ≤ t.m) (hm' : t.m ≤ 12) (hd : t.d ≤ 31) :
    t ≤ reportDeadline t := by
  show t.key ≤ (addMonths t 9).key
  unfold addMonths Date.key
  generalize Date.daysInMonth ((t.y * 12 + (t.m - 1) + 9) / 12) ((t.y * 12 + (t.m - 1) + 9) % 12 + 1) = k
  simp only [Nat.min_def]
  split <;> omega

/-- Art. 47: same for the annual transmission. -/
theorem accidentsDeadline_after (t : Date) (hm : 1 ≤ t.m) (hm' : t.m ≤ 12) (hd : t.d ≤ 31) :
    t ≤ accidentsDeadline t := by
  show t.key ≤ (addMonths t 3).key
  unfold addMonths Date.key
  generalize Date.daysInMonth ((t.y * 12 + (t.m - 1) + 3) / 12) ((t.y * 12 + (t.m - 1) + 3) % 12 + 1) = k
  simp only [Nat.min_def]
  split <;> omega

example : reportDeadline ⟨2013, 12, 31⟩ = ⟨2014, 9, 30⟩ := by decide
example : accidentsDeadline ⟨2013, 12, 31⟩ = ⟨2014, 3, 31⟩ := by decide

/-- Art. 49 n.º 4: the 60 % and the 40 % exhaust the proceeds. -/
theorem split_exhausts (p : Cents) :
    licensingEntityShare p + consultedPool p = p * 100000 := by
  unfold licensingEntityShare consultedPool scaled; omega

/-- Art. 49 n.º 4 b): the equal shares plus the remainder rebuild the 40 % pool, whatever the number of consulted entities (n >= 1). -/
theorem consulted_split_exact (p : Cents) (n : Nat) :
    (n : Int) * consultedShare p n + consultedRemainder p n = consultedPool p := by
  unfold consultedShare consultedRemainder
  have := Int.ediv_add_emod (consultedPool p) (n : Int)
  omega

/-- Art. 49 n.º 4 b): with no consulted entity the 40 % is unallocated by the text (division by zero gives share 0), a gap rather than a rule. -/
theorem no_consulted_entities_pool_unassigned (p : Cents) :
    consultedShare p 0 = 0 := by
  simp [consultedShare]

private theorem ceil_ge (x : Int) : x ≤ (-((-x) / 100000)) * 100000 := by omega
private theorem ceil_lt (x : Int) : (-((-x) / 100000)) * 100000 < x + 100000 := by omega
private theorem ceil_mono (x y : Int) (h : x ≤ y) : -((-x) / 100000) ≤ -((-y) / 100000) := by omega

/-- Art. 49 n.º 5: with no inflation the fee is unchanged. -/
theorem updatedFee_zero (fee : Cents) : updatedFee fee 0 = fee := by
  unfold updatedFee
  have : fee * (100000 + 0) = fee * 100000 := by simp
  rw [this]
  have h : ∀ f : Int, -(-(f*100000)/100000) = f := by intro f; omega
  exact h fee

/-- Art. 49 n.º 5: the update never goes below the exact value (it rounds up). -/
theorem updatedFee_ge_exact (fee : Cents) (c : Rate) :
    fee * (100000 + c) ≤ updatedFee fee c * 100000 := ceil_ge _

/-- Art. 49 n.º 5: rounding up adds less than one cent. -/
theorem updatedFee_lt_exact_plus_one (fee : Cents) (c : Rate) :
    updatedFee fee c * 100000 < fee * (100000 + c) + 100000 := ceil_lt _

/-- Art. 49 n.º 5: monotone in the index change. -/
theorem updatedFee_mono (fee : Cents) (hf : 0 ≤ fee) (c d : Rate) (h : c ≤ d) :
    updatedFee fee c ≤ updatedFee fee d :=
  ceil_mono _ _ (Int.mul_le_mul_of_nonneg_left (Int.add_le_add_left h _) hf)

/-- Art. 49 n.º 2: the refund never exceeds what was paid. -/
theorem refund_le_paid (paid : Cents) (hp : 0 ≤ paid) (b : Bool) : feeRefund paid b ≤ paid := by
  unfold feeRefund; split <;> first | exact Int.le_refl _ | exact hp

/-- Art. 51 n.º 1 and n.º 2: a facility closed by 1 May 2008 is never covered, even if it was licensed or operating. -/
theorem closed_before_not_covered (f : Facility) (h : closedByMay2008 f = true) :
    coveredByTransitional f = false := by
  simp [coveredByTransitional, h]

/-- Art. 51 n.º 1: the financial guarantee deadline is strictly later than the general one, by two years. -/
theorem guarantee_later : complianceDeadline .general = some ⟨2012, 5, 1⟩ ∧
    complianceDeadline .financialGuarantee = some ⟨2014, 5, 1⟩ := ⟨rfl, rfl⟩

/-- Art. 51 n.º 4 reaches art. 31, which n.º 1 a) still gives a deadline of 2014: for a facility closed by 31 Dec 2010
and covered by n.º 1 (it operated on 1 May 2008 and closed in 2009, say), art. 31 does not apply at all although n.º 1 a) sets a deadline for it. -/
theorem art31_deadline_vs_exclusion :
    ∃ f : Facility, coveredByTransitional f = true ∧
      transitionalOnTime f .financialGuarantee ⟨2014, 5, 1⟩ = true ∧
      provisionApplies f 31 1 = false := by
  refine ⟨⟨true, true, true, some ⟨2009, 6, 1⟩, none, false⟩, ?_, ?_, ?_⟩ <;> decide

/-- Art. 51 n.º 3 and n.º 2 do not clash: a facility closed before May 2008 that operated in May 2006 is outside n.º 1 yet bound by n.º 3. -/
theorem n3_outside_n1 :
    ∃ f : Facility, coveredByTransitional f = false ∧ mustAdoptClosureMeasures f = true :=
  ⟨⟨true, false, true, some ⟨2007, 1, 1⟩, none, false⟩, by decide, by decide⟩

/-- Art. 51 n.º 4: unlisted articles are never excluded. -/
theorem unlisted_always_applies (f : Facility) (art num : Nat) (h : listedProvision art num = false) :
    provisionApplies f art num = true := by
  simp [provisionApplies, h]

/-- Art. 51 n.º 4: art. 12, 14, 18, 20, 27 and 36 onwards are not listed (gaps between the listed ranges). -/
theorem gaps_unlisted : listedProvision 12 1 = false ∧ listedProvision 14 1 = false ∧ listedProvision 18 1 = false ∧
    listedProvision 20 1 = false ∧ listedProvision 27 1 = false ∧ listedProvision 36 1 = false ∧
    listedProvision 13 6 = false ∧ listedProvision 19 2 = false := by decide

/-- Art. 55: a decree-law published on 2010-02-04 enters into force on 2010-02-19. -/
example : entryIntoForce ⟨2010, 2, 4⟩ = ⟨2010, 2, 19⟩ := by decide

end Law.Acts.DL_10_2010.P002
