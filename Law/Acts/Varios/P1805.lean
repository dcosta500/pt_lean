import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1805: Portaria 851/2010, DL 21/2017, Lei 3/2014, DL 191-B/1979, DL 199/2006, DL 42-A/2016

## Articles formalized
* Portaria 851/2010 art. 22 and Lei 3/2014 art. 8: entry into force 60 / 30 days after publication (publication
  dates 2010-09-06 and 2014-01-28 are the ones in the DB headers of the acts).
* DL 21/2017 art. 7 (manufacturer duties, 10-year retention from placing on the market), art. 8 (written mandate,
  non-delegable duties a) and b), minimum content), art. 9 (importer: conjunctive pre-market checks, refrain-and-inform
  on non-conformity, 10-year retention), art. 12 (identification of suppliers/customers, 10-year record retention).
* DL 191-B/1979 art. 1 (new wording of the Estatuto das Pensões de Sobrevivência): mandatory and optional enrolment
  (Estatuto arts. 4-5), retroaction capped at 36 years (arts. 8, 63, 65), cancellation below the five-year guarantee
  period (art. 12), suspension and its exceptions (art. 13), 4 % interest on overdue quotas (art. 19), restitution with
  10 % deduction, 25$00 floor, 3-year and 1-year prescription (art. 22), guarantee period counting (art. 26), 15-day
  minimum completion period (art. 29), start of the pension and six-month window (art. 30), rounding to whole escudos
  (art. 31), omitted heirs (art. 34), 3-year archive (art. 36), ex-spouse and art. 2020.º CC partner (art. 41),
  income test at half of letra U (arts. 42, 44), extinction by marriage and its exceptions (art. 47), marriage subsidy
  6-month window (art. 48), 30-day window for heirs (art. 64).
* DL 191-B/1979 art. 4: transitional window until 1980-12-31, categories a)-f), n.º 2 exception, payment from the
  month after receipt.
* DL 199/2006 art. 5 (dissolution only by revocation or shareholder resolution; default hour 12:00), art. 7-A
  (pre-judicial administrators, up to 6 months renewable once), art. 7-D n.º 5 (10-day complaint, standing of
  creditors or qualified holders with at least 10 % of capital or votes, 20-day decision), art. 8 (10 working days, or
  6 months renewable when pre-judicial administrators were appointed).
* DL 42-A/2016 art. 4 n.º 3 (CESE allocation: at most one third to energy-efficiency policies, remainder to the SEN
  tariff debt), art. 5 n.º 2 (annual commission despacho by 30 January), art. 7 (annual plan content, maximum annual
  value, 10-day ANMP consultation).

## Modelling choices and readings
* "N dias" are calendar days (`Date.addDays`), save in the administrative procedures below; "N
  meses/anos" use `addMonths` (same day number, clamped to month end).
* Estatuto arts. 30 n.º 1, 34 n.º 2, 48 n.º 3 and 64 n.º 1, and DL 42-A/2016 art. 5 n.º 2: a last
  day on a Sunday or holiday passes to the next working day (Código Civil, art. 279 e), `passaFim`).
  The prescriptions of Estatuto art. 22 n.os 4 and 5 pass too (`restitutionClaimOk`,
  `collectionOk`); the other reading: a prescription is a duration, and its end does not pass. The
  archive of art. 36 does not pass.
* DL 199/2006 art. 7-D n.º 5 and DL 42-A/2016 art. 7 n.º 6: the periods belong to administrative
  procedures: working days (Código do Procedimento Administrativo, art. 87, `cpaEnd`). The other
  reading: consecutive days; for DL 199/2006, because its art. 8 n.º 3 says «10 dias úteis» and
  art. 7-D only «dias».
* DL 42-A/2016 art. 5 n.º 2 sets only a last day: a despacho signed before the year starts is in
  time.
* DL 199/2006 art. 8 n.º 3 counts working days: the working-day calendar is a parameter `wd : Date →
  Bool`.
* DL 199/2006 art. 8 n.ºs 3 and 4: the request is an act in court, so the end of either period
  passes from a Sunday, a holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). The
  other reading: the judicial holidays do not move the end, because the process is urgent (CIRE,
  art. 9 n.º 1, through art. 9 n.º 3) or because the application may be filed during them.
* Escudo amounts are integer centavos (25$00 = 2500, $50 = 50). The 10 % deduction of art. 22 is kept exact in tenths
  of a centavo.
* Judgment-laden conditions ("adequado", "sempre que apropriado", "necessária", "urgência") are `Bool` inputs.
* "Letra U" salary, the age limit and the enrolment years are parameters (outside the text).
* DL 199/2006 art. 7-D n.º 5: "individualmente ou em conjunto" is read as summing the stakes of qualified holders
  joining the complaint; the 10 % threshold applies to capital or to voting rights separately.
* DL 42-A/2016 art. 4 n.º 3 b): "no montante remanescente" is read as revenue minus the a) share.

## Findings
None.

## Notes
* DL 191-B/1979 art. 1 is modelled in its wording of 1979, since changed. In the consolidated
  Estatuto (DL 142/1973), art. 30 n.º 1 gives 12 months and art. 41 n.º 2 no longer asks for a
  judgment (both in `DL_142_1973/P007`), and art. 34 lets the omitted heir apply «a todo o tempo».
* DL 199/2006 art. 7-A and art. 8 n.º 4 both give 6 months renewable once, so the pre-judicial mandate and the
  deadline to request liquidation end together (`prejudicial_matches_nominal_request_end`) when that
  day is not a Sunday, a holiday or in the judicial holidays: only the deadline passes to a later
  day. The renewal
  conditions differ (7-A: discretionary; 8 n.º 4: "se tal renovação for necessária"), which are separate inputs.
* DL 199/2006 art. 7-D n.º 1 "alíneas a) a d) e e)" is just a) to e) of CIRE art. 161 n.º 3: drafting slip, not
  modelled further (reference to CIRE).
* DL 42-A/2016 art. 4 n.º 3 introduces a)-d) with "considerando que", but a)-b) are allocation rules: read as such.
  The tariff-debt share is always at least two thirds (`cese_tariff_share_ge_two_thirds`).
* DL 191-B/1979 art. 30 n.º 1: a request one day after the six-month window loses all months up to the request
  (`pension_start_cliff`). Art. 41 n.º 2 (partner under art. 2020.º CC) always starts from the month after the request.
* DL 191-B/1979 art. 4 (window closed 1980-12-31) is spent; it is formalized because it states a computable rule.
* DL 191-B/1979 art. 1 is an amending text; Estatuto paragraphs shown as "..." in the DB are not modelled.

## Left out
Lists of qualitative duties in DL 21/2017 art. 7 a)-c), e)-k) and art. 9 d)-h), j) (kept as named Bool inputs only
where they condition something), the revenue list of DL 42-A/2016 art. 4 n.º 1 and n.º 2, 4-6, expenses of art. 5
n.º 1, 3-5, art. 7 n.º 4 exceptions (beyond a flag), DL 191-B/1979 Estatuto arts. 6, 7, 10, 16, 23,
25, 40, 46, 62, 67 (procedural or reference-only). Estatuto art. 43 (grandchildren): it asks for the
conditions of art. 42, on the children, and for facts about the parents (death, absence, means),
which would all be inputs. Also Estatuto arts. 4 n.º 2 and 5 n.os 3, 4 (who enrols, where to apply,
date of the enrolment), 13 n.º 3 (effect of the suspension), 30 n.os 2 to 7 (end and payment of the
pension) and 47 n.º 1 d), e) (end of the incapacity, «indignidade»).
-/

namespace Law.Acts.Varios.P1805

open Law
open Law.Prazos (addMonths calendario cpaEnd passaFim)

/-! ## Date helpers -/

/-- First day of the month following the month of `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-! ## Portaria 851/2010 and Lei 3/2014: entry into force -/

/-- Publication date of Portaria 851/2010 (DR n.º 173/2010, 2010-09-06, from the DB header). -/
def pubPortaria851_2010 : Date := ⟨2010, 9, 6⟩

/-- Source: Portaria 851/2010 [decreto] art. 22 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def vigorPortaria851_2010 : Date := pubPortaria851_2010.addDays 60

example : vigorPortaria851_2010 = ⟨2010, 11, 5⟩ := by decide +kernel

/-- Publication date of Lei 3/2014 (DR n.º 19/2014, 2014-01-28, from the DB header). -/
def pubLei3_2014 : Date := ⟨2014, 1, 28⟩

/-- Source: Lei 3/2014 [decreto] art. 8 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def vigorLei3_2014 : Date := pubLei3_2014.addDays 30

example : vigorLei3_2014 = ⟨2014, 2, 27⟩ := by decide +kernel

/-! ## DL 21/2017: electrical equipment operators -/

/-- Retention period common to arts. 7 d), 8 n.º 3 a), 9 i) and 12 n.º 2, in years. -/
def retentionYears : Nat := 10

/-- Source: DL 21/2017 [decreto] art. 7 d) (vigor 1900-01-01). The manufacturer keeps the technical documentation and
the EU declaration until 10 years after placing on the market: the last day, ten years after, still
counts. -/
def manufacturerRetentionOk (placed t : Date) (kept : Bool) : Bool :=
  kept || decide (addMonths placed (12 * retentionYears) < t)

example : [⟨2027, 3, 1⟩, ⟨2027, 3, 2⟩].map (manufacturerRetentionOk ⟨2017, 3, 1⟩ · false) =
    [false, true] := by
  decide

/-- Manufacturer duties of DL 21/2017 art. 7 that are decidable from flags. -/
structure ManufacturerState where
  designedConform : Bool        -- a)
  docAndAssessment : Bool       -- b)
  declarationAndCE : Bool       -- c)
  conformityShown : Bool        -- condition of c)
  typeOrBatchMarked : Bool      -- g)
  nameAddressMarked : Bool      -- h)
  instructionsPortuguese : Bool -- i)
  believesNonConform : Bool     -- j) trigger
  correctiveTaken : Bool        -- j)
  presentsRisk : Bool           -- j) second trigger
  authoritiesInformed : Bool    -- j)

/-- Source: DL 21/2017 [decreto] art. 7 (vigor 1900-01-01). Decidable core of the manufacturer duties: a), b), g), h),
i); c) only for equipment whose conformity was shown; j) corrective measures if non-conformity is suspected, and
informing authorities if, in addition, it presents a risk. -/
def manufacturerCompliant (s : ManufacturerState) : Bool :=
  s.designedConform && s.docAndAssessment && (!s.conformityShown || s.declarationAndCE) &&
  s.typeOrBatchMarked && s.nameAddressMarked && s.instructionsPortuguese &&
  (!s.believesNonConform || (s.correctiveTaken && (!s.presentsRisk || s.authoritiesInformed)))

/-- Duties of art. 7 by letter. -/
inductive Duty7 | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

/-- Source: DL 21/2017 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Duties a) and b) of art. 7 cannot be delegated. -/
def delegable : Duty7 → Bool
  | .a | .b => false
  | _ => true

/-- A mandate under art. 8: written form, delegated duties, and the three minimum powers of n.º 3. -/
structure Mandate where
  written : Bool
  delegated : List Duty7
  keepsDocs10y : Bool   -- n.º 3 a)
  providesInfo : Bool   -- n.º 3 b)
  cooperates : Bool     -- n.º 3 c)

/-- Source: DL 21/2017 [decreto] art. 8 (vigor 1900-01-01). Valid mandate: written (n.º 1), no non-delegable duty
(n.º 2), and at least the powers of n.º 3 a)-c). -/
def mandateValid (m : Mandate) : Bool :=
  m.written && m.delegated.all delegable && m.keepsDocs10y && m.providesInfo && m.cooperates

theorem mandate_never_covers_design (m : Mandate) (h : mandateValid m = true) :
    Duty7.a ∉ m.delegated ∧ Duty7.b ∉ m.delegated := by
  simp only [mandateValid, Bool.and_eq_true, List.all_eq_true] at h
  have hd := h.1.1.1.2
  exact ⟨fun hm => by simpa [delegable] using hd _ hm, fun hm => by simpa [delegable] using hd _ hm⟩

/-- Importer state for DL 21/2017 art. 9. -/
structure ImporterState where
  procedureApplied : Bool   -- b) i)
  techDocDrawn : Bool       -- b) ii)
  ceAndDocs : Bool          -- b) iii)
  marksGH : Bool            -- b) iv) (art. 7 g) and h))
  believesNonConform : Bool -- c) trigger
  placed : Bool             -- placed on the market
  presentsRisk : Bool
  informedMakerAndAuthority : Bool

/-- Source: DL 21/2017 [decreto] art. 9 b) (vigor 1900-01-01). Before placing, the importer must have checked all four
manufacturer steps i)-iv). -/
def importerMayPlace (s : ImporterState) : Bool :=
  s.procedureApplied && s.techDocDrawn && s.ceAndDocs && s.marksGH && !s.believesNonConform

/-- Source: DL 21/2017 [decreto] art. 9 c) (vigor 1900-01-01). Refrain from placing while non-conformity is suspected,
and if there is a risk inform the manufacturer and the authority. Placing is lawful only if b) and c) hold. -/
def importerCompliant (s : ImporterState) : Bool :=
  (!s.placed || importerMayPlace s) &&
  (!(s.believesNonConform && s.presentsRisk) || s.informedMakerAndAuthority)

/-- Source: DL 21/2017 [decreto] art. 9 i) (vigor 1900-01-01). Importer retention: 10 years from placing on the market. -/
def importerRetentionEnd (placed : Date) : Date := addMonths placed (12 * retentionYears)

/-- Source: DL 21/2017 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Records of supplier (a) and customer (b) are kept 10
years from the date of receipt or of supply respectively; the last record expires at the later of the two. -/
def recordRetentionEnd (received supplied : Option Date) : Option Date :=
  match received.map (addMonths · (12 * retentionYears)), supplied.map (addMonths · (12 * retentionYears)) with
  | some a, some b => some (if a ≤ b then b else a)
  | some a, none => some a
  | none, some b => some b
  | none, none => none

/-- Manufacturer (art. 7 d)) and importer (art. 9 i)) retention ends coincide. -/
theorem retention_same (placed t : Date) :
    manufacturerRetentionOk placed t false = decide (importerRetentionEnd placed < t) := by
  simp [manufacturerRetentionOk, importerRetentionEnd]

/-! ## DL 191-B/1979 art. 1: Estatuto das Pensões de Sobrevivência (new wording) -/

/-- Guarantee period in years (Estatuto art. 26 n.º 1, as cited by art. 12: "mínimo de cinco anos de inscrição"). -/
def guaranteeYears : Nat := 5

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 4 n.º 1 and art. 5 n.º 1: CGA subscribers
(or agents of EA art. 1 n.º 2 b)) are enrolled mandatorily if they can complete the guarantee period by the age limit
(`yearsAtLimit` already includes retroaction/counting), unless already in another survivors' fund (then optional). -/
def mandatoryEnrolment (subscriber otherFund : Bool) (yearsAtLimit : Nat) : Bool :=
  subscriber && !otherFund && decide (guaranteeYears ≤ yearsAtLimit)

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 5: optional enrolment for subscribers in
another fund who meet art. 4 n.º 1 (n.º 1), and for retired staff at any age if not in another fund (n.º 2). -/
def optionalEnrolment (subscriber retired otherFund : Bool) (yearsAtLimit : Nat) : Bool :=
  (subscriber && otherFund && decide (guaranteeYears ≤ yearsAtLimit)) || (retired && !otherFund)

/-- Retroaction cap in years. -/
def retroCapYears : Nat := 36

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 8 n.º 2, art. 63 n.º 1 and art. 65 n.º 1:
retroaction (or conversion of prior Montepio time) counts all the time, up to 36 years. -/
def retroCounted (years : Nat) : Nat := min years retroCapYears

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 12: enrolment is cancelled when the
contributor retires without the five-year minimum. -/
def cancelledOnRetirement (retired : Bool) (enrolledYears : Nat) : Bool :=
  retired && decide (enrolledYears < guaranteeYears)

/-- Causes of suspension, Estatuto art. 13 n.º 1. -/
inductive SuspCause | criminalOrDisciplinaryExit | otherDefinitiveExit | unlimitedLeave | disciplinarySuspension
  deriving DecidableEq, Repr

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 13 n.º 1 and n.º 4: a)-d) suspend the
enrolment, except that a) and b) do not apply to one who retires (even compulsorily) or who, not being a CGA
subscriber, reaches the legal age limit for the post. -/
def suspended (c : SuspCause) (retires nonSubscriberAtAgeLimit : Bool) : Bool :=
  match c with
  | .criminalOrDisciplinaryExit | .otherDefinitiveExit => !(retires || nonSubscriberAtAgeLimit)
  | _ => true

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 19 n.º 3 b): overdue quotas bear interest
at 4 % a year (milli-percent). Simple interest in units of 10⁻⁵ centavo over `years`. -/
def overdueInterestRate : Rate := 4000

def overdueInterest (quotas : Cents) (years : Nat) : Int := scaled quotas overdueInterestRate * years

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 22 n.º 1 b) and n.º 3: on death before the
guarantee period, all quotas are refunded less 10 %; result in tenths of a centavo; amounts under 25$00 (2 500
centavos) are not refunded. -/
def refundTenths (quotasCentavos : Nat) : Nat :=
  if 9 * quotasCentavos < 25000 then 0 else 9 * quotasCentavos

theorem refund_le_paid (q : Nat) : refundTenths q ≤ 10 * q := by
  unfold refundTenths; split <;> omega

/-- Estatuto art. 22 n.º 4: the right to restitution prescribes 3 years after the interested party
learns of it; the end passes from a Sunday or holiday.

Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def restitutionClaimOk (known claim : Date) : Bool :=
  decide (claim ≤ passaFim (addMonths known 36))

/-- Estatuto art. 22 n.º 5: the right to receive an authorised amount prescribes 1 year after the
decision is communicated; the end passes from a Sunday or holiday.

Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def collectionOk (communicated collect : Date) : Bool :=
  decide (collect ≤ passaFim (addMonths communicated 12))

/-- Known on 9 March 2022, or communicated on 9 March 2024: both periods end on Sunday, 9 March
2025. -/
example : [10, 11].map (fun d => restitutionClaimOk ⟨2022, 3, 9⟩ ⟨2025, 3, d⟩) = [true, false] ∧
    [10, 11].map (fun d => collectionOk ⟨2024, 3, 9⟩ ⟨2025, 3, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 26 n.º 2-3: guarantee period met counting
mandatory time in other survivors' schemes; if enrolment was suspended at death, the right exists iff the deceased kept
the right to a retirement pension. -/
def guaranteeMet (montepioYears otherMandatoryYears : Nat) (suspendedAtDeath keptRetirementRight : Bool) : Bool :=
  if suspendedAtDeath then keptRetirementRight
  else decide (guaranteeYears ≤ montepioYears + otherMandatoryYears)

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 29 n.º 2: the period fixed to complete a
deficient application cannot be under 15 days. -/
def completionPeriodValid (days : Nat) : Bool := decide (15 ≤ days)

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 30 n.º 1: the pension is due from the 1st
of the month after death if requested within six months of death; otherwise from the 1st of the month after the
request. -/
def pensionStart (death request : Date) : Date :=
  if request ≤ passaFim (addMonths death 6) then firstOfNextMonth death
  else firstOfNextMonth request

/-- 15 July 1990 is a Sunday: the last day is the 16th, and one day later six months are lost. -/
theorem pension_start_cliff :
    pensionStart ⟨1990, 1, 15⟩ ⟨1990, 7, 16⟩ = ⟨1990, 2, 1⟩ ∧
    pensionStart ⟨1990, 1, 15⟩ ⟨1990, 7, 17⟩ = ⟨1990, 8, 1⟩ := by decide +kernel

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 31 n.º 1: pension and deductions are
rounded to whole escudos (100 centavos), down if the fraction is under $50, up otherwise. -/
def roundEscudo (c : Nat) : Nat := if c % 100 < 50 then c - c % 100 else c - c % 100 + 100

theorem roundEscudo_whole (c : Nat) : roundEscudo c % 100 = 0 := by
  unfold roundEscudo; split <;> omega

theorem roundEscudo_close (c : Nat) : roundEscudo c ≤ c + 50 ∧ c ≤ roundEscudo c + 49 := by
  unfold roundEscudo; split <;> omega

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 34: an omitted heir's rights count from the
1st of the month after the own request, which must be filed within six months of death (art. 30 n.º 1) or, when it
rests on a defect of an earlier habilitação, within six months of learning of the defect. -/
def omittedHeirStart (death request : Date) (defectKnown : Option Date) : Option Date :=
  let inWindow := decide (request ≤ passaFim (addMonths death 6)) ||
    (match defectKnown with
      | some k => decide (request ≤ passaFim (addMonths k 6))
      | none => false)
  if inWindow then some (firstOfNextMonth request) else none

example : [⟨1990, 7, 16⟩, ⟨1990, 7, 17⟩].map (omittedHeirStart ⟨1990, 1, 15⟩ · none) =
    [some ⟨1990, 8, 1⟩, none] := by
  decide +kernel

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 36: payment records are kept 3 years;
afterwards no complaint about those payments is admitted. -/
def paymentComplaintAdmissible (payment complaint : Date) : Bool := decide (complaint ≤ addMonths payment 36)

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 41: an ex-spouse is an heir only with a
judicially fixed maintenance right at death (n.º 1); an art. 2020.º CC partner only after a judgment fixing
maintenance, with the pension due from the month after the request (n.º 2). -/
def exSpouseHeir (maintenanceAtDeath : Bool) : Bool := maintenanceAtDeath

def partnerPensionStart (judgmentObtained : Bool) (request : Date) : Option Date :=
  if judgmentObtained then some (firstOfNextMonth request) else none

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 42 n.º 2 and art. 44 n.º 2: income test,
household income (excluding this pension) not above half of the letra U salary. -/
def incomeTest (income letraU : Nat) : Bool := decide (2 * income ≤ letraU)

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 42 n.º 2: permanently and totally
incapacitated children qualify; if married, only under the income test. -/
def incapacitatedChildEligible (incapacitated married : Bool) (coupleIncome letraU : Nat) : Bool :=
  incapacitated && (!married || incomeTest coupleIncome letraU)

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 44: parents and grandparents qualify if
dependent at death, i.e. income (own, or the couple's if married) within the income test. -/
def ascendantEligible (income letraU : Nat) : Bool := incomeTest income letraU

/-- Pensioner category for art. 47 n.º 1 a). -/
inductive PensionerKind | spouseOrEx | ordinaryDescendant | incapacitatedChild | ascendant | other
  deriving DecidableEq, Repr

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 47 n.º 1 a): marriage ends pensioner status,
except for those under art. 42 n.º 2 and art. 44. -/
def marriageEndsPension : PensionerKind → Bool
  | .incapacitatedChild | .ascendant => false
  | _ => true

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 48: descendants, widowed and divorced who
lose the pension by marriage get a one-off subsidy (unless under DL 197/77 complementary benefits), requested within six
months of the marriage. -/
def marriageSubsidy (k : PensionerKind) (underDL197_77 : Bool) (marriage request : Date) : Bool :=
  marriageEndsPension k && (k == .spouseOrEx || k == .ordinaryDescendant) && !underDL197_77 &&
  decide (request ≤ passaFim (addMonths marriage 6))

example : [⟨1990, 7, 16⟩, ⟨1990, 7, 17⟩].map (marriageSubsidy .spouseOrEx false ⟨1990, 1, 15⟩) =
    [true, false] := by
  decide +kernel

theorem no_subsidy_without_loss (u : Bool) (m r : Date) :
    marriageSubsidy .incapacitatedChild u m r = false ∧ marriageSubsidy .ascendant u m r = false := by
  simp [marriageSubsidy, marriageEndsPension]

/-- Source: DL 191-B/1979 [corpo] art. 1 (vigor 1979-06-01). Estatuto art. 64 n.º 1: heirs may ask for the new regime
within 30 days of habilitação. -/
def heirsNewRegimeOk (habilitacao request : Date) : Bool :=
  decide (request ≤ passaFim (habilitacao.addDays 30))

/-- 6 July 1980 is a Sunday. -/
example : [⟨1980, 7, 7⟩, ⟨1980, 7, 8⟩].map (heirsNewRegimeOk ⟨1980, 6, 6⟩) = [true, false] := by
  decide +kernel

/-! ## DL 191-B/1979 art. 4: transitional window (spent) -/

/-- Categories of art. 4 n.º 1. `marriedUnderOneYear`/`pensionToOthers` refine c) and d). -/
inductive Art4Cat | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: DL 191-B/1979 [corpo] art. 4 (vigor 1900-01-01). n.º 1: request by 1980-12-31; c) and d) require that the
pension was not granted to other heirs, except in the case of n.º 2 (marriage by 1977-06-01 after more than two years
of cohabitation following divorce of an indissoluble Catholic marriage); d) also requires art. 41 n.º 1 maintenance. -/
def art4Eligible (cat : Art4Cat) (request : Date) (pensionToOthers n2Case maintenance : Bool) : Bool :=
  decide (request ≤ ⟨1980, 12, 31⟩) &&
  match cat with
  | .c => !pensionToOthers || n2Case
  | .d => (!pensionToOthers || n2Case) && maintenance
  | _ => true

/-- Source: DL 191-B/1979 [corpo] art. 4 n.º 4 (vigor 1900-01-01). Payment is due from the 1st of the month after the
request is received by the Montepio. -/
def art4PaymentStart (received : Date) : Date := firstOfNextMonth received

theorem art4_window_closed (k : Art4Cat) (p n m : Bool) :
    art4Eligible k snapshot p n m = false := by
  have h : decide (snapshot ≤ (⟨1980, 12, 31⟩ : Date)) = false := by decide
  simp [art4Eligible, h]

/-! ## DL 199/2006: liquidation of credit institutions -/

/-- Source: DL 199/2006 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A credit institution dissolves only by revocation of
its authorisation or by shareholder resolution; n.º 2: dissolution opens the liquidation. -/
def dissolves (revoked shareholderResolution : Bool) : Bool := revoked || shareholderResolution

/-- Source: DL 199/2006 [corpo] art. 5 n.º 3 (vigor 1900-01-01). The time of revocation (minutes after midnight) is the
one stated in the decision, or 12:00 if omitted; it is the moment the liquidation starts. -/
def revocationMinute (stated : Option Nat) : Nat := stated.getD (12 * 60)

/-- Source: DL 199/2006 [corpo] art. 7-A (vigor 1900-01-01). Pre-judicial administrators may be appointed in the
revocation decision only in case of urgency, for up to 6 months, renewable once for an equal period. -/
def prejudicialEnd (revocation : Date) (urgency renewed : Bool) : Option Date :=
  if urgency then some (addMonths revocation (if renewed then 12 else 6)) else none

/-- Source: DL 199/2006 [corpo] art. 8 n.º 3-4 (vigor 1900-01-01). Only the Banco de Portugal may request liquidation:
within 10 working days of revocation (filing on the 10th working day at the latest), or, if pre-judicial
administrators were appointed (art. 7-A), within 6 months, renewable once if needed to complete ongoing operations. -/
def liquidationRequestTimely (wd : Date → Bool) (byBdP : Bool) (revocation req : Date)
    (prejudicial renewalNeeded : Bool) : Bool :=
  let fim := if prejudicial then (addMonths revocation (if renewalNeeded then 12 else 6)).toDays
    else Prazos.addC (Prazos.porData wd) revocation.toDays 10
  byBdP && decide (revocation ≤ req) &&
    decide (req.toDays ≤ Prazos.ccEndJuizo Prazos.calendario fim 0)

/-- The six months end on 10 August 2025, and the 10 working days on 24 July, in the judicial
holidays: the last day is 1 September. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (fun r =>
      liquidationRequestTimely (fun _ => true) true ⟨2025, 2, 10⟩ r true false) = [true, false] ∧
    [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (fun r => liquidationRequestTimely
        (fun d => Prazos.calendario.biz d.toDays) true ⟨2025, 7, 10⟩ r false false) =
      [true, false] := by
  decide +kernel

theorem prejudicial_matches_nominal_request_end (rev : Date) (r : Bool) :
    prejudicialEnd rev true r = some (addMonths rev (if r then 12 else 6)) := rfl

/-- A party joining a complaint under art. 7-D n.º 5 (stakes in milli-percent). -/
structure Complainant where
  creditor : Bool
  qualifiedHolder : Bool
  capital : Rate
  votes : Rate

/-- Source: DL 199/2006 [corpo] art. 7-D n.º 5 (vigor 1900-01-01). Last day to complain, 10 working
days after the act is known. -/
def complaintDeadline (known : Date) : Date :=
  Date.ofDays (cpaEnd calendario false known.toDays 10)

example : complaintDeadline ⟨2026, 6, 1⟩ = ⟨2026, 6, 17⟩ := by decide +kernel

/-- Source: DL 199/2006 [corpo] art. 7-D n.º 5 (vigor 1900-01-01). Standing to complain to the Banco de Portugal about
a harmful act: an interested creditor, or qualified holders reaching, alone or together, 10 % of capital or of votes;
within 10 days of knowledge. -/
def complaintAdmissible (cs : List Complainant) (known filed : Date) : Bool :=
  let q := cs.filter (·.qualifiedHolder)
  decide (filed ≤ complaintDeadline known) &&
  (cs.any (·.creditor) ||
    decide (10000 ≤ (q.map (·.capital)).foldr (· + ·) 0) ||
    decide (10000 ≤ (q.map (·.votes)).foldr (· + ·) 0))

/-- Source: DL 199/2006 [corpo] art. 7-D n.º 5 (vigor 1900-01-01). The Banco de Portugal decides within 20 days. -/
def complaintDecisionDeadline (filed : Date) : Date :=
  Date.ofDays (cpaEnd calendario false filed.toDays 20)

example : complaintDecisionDeadline ⟨2026, 6, 1⟩ = ⟨2026, 7, 1⟩ := by decide +kernel

/-- Two 5 % qualified holders together have standing; each alone does not. -/
theorem joint_standing (k f : Date) (hf : f ≤ complaintDeadline k) :
    let h : Complainant := ⟨false, true, 5000, 0⟩
    complaintAdmissible [h] k f = false ∧ complaintAdmissible [h, h] k f = true := by
  simp [complaintAdmissible, hf]

/-! ## DL 42-A/2016: Fundo Ambiental -/

/-- Source: DL 42-A/2016 [decreto] art. 4 n.º 3 (vigor 2021-12-16). CESE allocation: energy-efficiency share at most
one third of the revenue (a)), the remainder to reduce the SEN tariff debt (b)). -/
def ceseAllocationValid (revenue efficiency tariff : Nat) : Bool :=
  decide (3 * efficiency ≤ revenue) && decide (tariff + efficiency = revenue)

theorem cese_tariff_share_ge_two_thirds (r e t : Nat) (h : ceseAllocationValid r e t = true) :
    2 * r ≤ 3 * t := by
  simp [ceseAllocationValid] at h; omega

/-- Source: DL 42-A/2016 [decreto] art. 5 n.º 2 (vigor 2025-01-01). The annual commission despacho is issued by
30 January of each year. -/
def commissionDespachoTimely (year : Nat) (issued : Date) : Bool :=
  decide (issued ≤ passaFim ⟨year, 1, 30⟩)

/-- 30 January 2028 is a Sunday. -/
example : [⟨2027, 12, 20⟩, ⟨2028, 1, 31⟩, ⟨2028, 2, 1⟩].map (commissionDespachoTimely 2028) =
    [true, true, false] := by
  decide +kernel

/-- Annual support programme of art. 7 n.º 3. -/
structure Programme where
  typologies : List String
  amountPerTypology : List (String × Nat)
  annualMax : Option Nat

/-- Source: DL 42-A/2016 [decreto] art. 7 (vigor 2025-01-01). The programme must state support types
(n.º 3 a); the eligible beneficiaries, also required there, are not modelled) and the annual amount
for each type (f)); the plan fixes a maximum per year (n.º 5), and the amounts
cannot exceed it; the plan proposal follows ANMP consultation, answered within 10 days at most (n.º 6). -/
def programmeValid (p : Programme) : Bool :=
  !p.typologies.isEmpty &&
  p.typologies.all (fun t => p.amountPerTypology.any (·.1 == t)) &&
  match p.annualMax with
  | some mx => decide ((p.amountPerTypology.map (·.2)).foldr (· + ·) 0 ≤ mx)
  | none => false

/-- Source: DL 42-A/2016 [decreto] art. 7 n.º 6 (vigor 2025-01-01). Last day for the ANMP opinion. -/
def anmpDeadline (consulted : Date) : Date :=
  Date.ofDays (cpaEnd calendario false consulted.toDays 10)

example : anmpDeadline ⟨2026, 6, 1⟩ = ⟨2026, 6, 17⟩ := by decide +kernel

end Law.Acts.Varios.P1805
