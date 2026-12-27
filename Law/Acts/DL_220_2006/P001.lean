import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 220/2006 (unemployment protection), batch 001

Ctx `corpo`, text as consolidated in the DRE snapshot. Unqualified "art." is of DL 220/2006.

## Formalized
* art. 10-A (agreed termination that reinforces the firm's qualification: when it is involuntary unemployment, the
  employment-level condition, the 30-day cure, the contraordenação and the employer's repayment);
* art. 17 n.º 2 a) (PPE within 15 days); art. 23 (what counts towards the guarantee period);
* art. 32 (amount for former invalidity pensioners); art. 35 (new IAS applies from its effective date);
* art. 42 (communications, 5 working days); arts. 44, 45 (absences, illness);
* art. 52 (suspension), art. 56 (cessation), art. 60 (non-accumulation), art. 65 (accessory sanction),
  art. 66 (audiência prévia, no reclamação, recurso), art. 70 n.os 3 to 5, 7, 8 (notices), art. 73 (request evidence),
  art. 75 (ACT declarations in 30 days), art. 77 (suspension of the time to apply).

## Modelling choices and readings
* Money in cents. IAS is a parameter.
* The act has no general counting rule, but says «dias consecutivos» where it wants consecutive days
  (arts. 44 n.º 3, 49, 72 n.º 1 and 78 n.º 2). So the other periods of the procedure run in working
  days, also without that word (`fimDiasUteis`; CPA art. 87 c)): arts. 17 n.º 2 a), 70 n.º 8 (the
  second transmission) and 75. The other reading takes consecutive days.
* Arts. 44 n.º 3 and 72 n.º 1: an act before a service, in consecutive days; an end on a Saturday,
  Sunday or holiday passes to the next working day (`fimPeranteServico`; CPA art. 87 f)).
* Art. 10-A n.ºs 2-3: the hire is not an act of a procedure. The 30 days are consecutive, and both
  ends pass from a Sunday or holiday (CC arts. 279 e) and 296). In the other readings the 30 days
  are working days, and the end of the month, to which the level of employment «tem de se
  verificar», does not pass.
* Art. 10-A n.º 2: a hire made before the termination also counts; the other reading of «novo
  trabalhador» asks for one made after it.
* Art. 10-A n.º 5: only a termination by agreement that aims at n.º 1 can violate n.ºs 1 to 3, by
  not keeping the level of employment. The violation exists once the last day for the hire has
  passed: the one of n.º 2 and, after a notification, the one of n.º 3. In the other reading it
  exists only after the period of n.º 3.
* The calendar is `Law.Prazos.calendario`; regional and municipal holidays are not in it.
* Open-textured facts (adequacy, "motivo justificativo" under the Código do Trabalho, "posto de trabalho de
  complexidade técnica") are `Bool` inputs.
* Art. 52 n.º 5 a) is read as lifting only the absence-from-territory suspension of n.º 4, not the suspension for
  working during the dispensation period.
* Art. 56 c): the five years end at the end of the anniversary (CC art. 279 c)), and the right
  ceases only after it; in the other reading it ceases on that day. The three years of a) are
  reached on the anniversary («igual ou superior»).
* Art. 70 n.º 3: the 3 working days' notice are counted from the sending to the appearance day. The
  other reading counts them back from the appearance: for Wednesday, 11 March 2026, a letter sent on
  Saturday the 7th would be late, and Friday the 6th the last day.
* Art. 70 n.º 8: the second transmission is deemed notified on the 3rd day after it, a presumption
  in calendar days. An access before that day notifies earlier, and a later one does not postpone
  it.
* Art. 70 n.º 5 says convocations and notifications are presumed made "nos termos do número anterior" (the 3rd working
  day of n.º 4); n.º 3 has its own presumption (3rd calendar day, or next working day). `art70_n4_never_before_n3`
  shows n.º 4's date is never earlier; `art70_n3_n4_differ` an exact case where they differ. We keep n.º 3 for
  summonses and n.º 4 for annulment notices, and n.º 5 as an effect rule, and do not call the overlap a defect.
* Art. 42 n.º 1 e) refers illness to art. 45, whose 5 working days run from the start of the
  illness, whereas art. 42 n.º 3 counts from knowledge of the fact. Art. 45, the specific rule, is
  used for illness (`illnessCommTimely`), so `commTimely` leaves it out.
* Art. 77 n.ºs 1 a) and 3: an illness suspends the time to apply without confirmation, and one of
  more than 30 days only if communicated and confirmed. In the other reading n.º 3 is the only
  case, and an illness of up to 30 days never suspends.
* Art. 32 n.º 2: the pension is compared on a monthly basis (the subsidy amount is for a 30 day month).

## Findings
None.

## Left out
Art. 17 n.º 1 and n.º 2 b)-g) (contents of the programme), art. 52 n.º 3 (family protection is not affected), art. 44
n.º 2 (communication "com a devida antecedência", open-textured), art. 45 n.º 2 and 4 (certification procedure),
art. 70 n.º 1, 2, 6, 9, art. 73 n.º 2 and 3 (online forms). Arts. 67, 71, 84 are in the triage file.
-/

namespace Law.Acts.DL_220_2006.P001

open Law
open Law.Prazos (addMonths calendario emFalta fimDiasUteis fimDoPrazo passaFim roll uteisEntre)

/-! ## Calendar helpers -/

/-- First day after `d` (within `fuel` days) on which `ok` holds. -/
def nextWhere (ok : Date → Bool) : Nat → Date → Date
  | 0, d => d
  | f + 1, d => if ok (d.addDays 1) then d.addDays 1 else nextWhere ok f (d.addDays 1)

/-- The `n`-th day after `d` on which `ok` holds (counting from the day after `d`). -/
def nthDayAfter (ok : Date → Bool) (fuel : Nat) (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => nthDayAfter ok fuel (nextWhere ok fuel d) n

/-- Last day of a period of `dias` consecutive days for an act before a service, passed from a
Saturday, Sunday or holiday to the next working day.
Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def fimPeranteServico (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (roll calendario.opn (inicio.addDays dias).toDays)

def addYears (d : Date) (k : Nat) : Date := addMonths d (12 * k)

/-- Last day of the month following that of `d`. -/
def endOfNextMonth (d : Date) : Date :=
  let e := addMonths ⟨d.y, d.m, 1⟩ 1
  ⟨e.y, e.m, Date.daysInMonth e.y e.m⟩

/-! ## Art. 10-A -/

/-- A new hire made to keep the level of employment (art. 10-A n.º 2). -/
structure Hire where
  date : Date
  permanent : Bool          -- "contrato sem termo"
  fullTime : Bool           -- "a tempo completo"
  qualifiedPost : Bool      -- "complexidade técnica, elevado grau de responsabilidade ou especial qualificação"

/-- "contrato sem termo a tempo completo" for a qualified post (art. 10-A n.º 2). -/
def Hire.qualifies (h : Hire) : Bool := h.permanent && h.fullTime && h.qualifiedPost

/-- Source: DL 220/2006 [corpo] art. 10-A n.º 2 (vigor 2013-02-01). Last day for the hire: the end
of the month following the termination, passed from a Sunday or holiday. -/
def hireDeadline (cessation : Date) : Date := passaFim (endOfNextMonth cessation)

/-- Source: DL 220/2006 [corpo] art. 10-A n.º 3 (vigor 2013-02-01). Last day for the hire after the
employer's notification: 30 days, passed from a Sunday or holiday. -/
def hireDeadlineAfterNotice (notified : Date) : Date := fimDoPrazo notified 30

/-- Source: DL 220/2006 [corpo] art. 10-A n.º 2 (vigor 2013-02-01). A hire keeps the level of
employment if it qualifies and is made by `hireDeadline`. -/
def Hire.maintains (h : Hire) (cessation : Date) : Bool :=
  h.qualifies && decide (h.date ≤ hireDeadline cessation)

/-- Source: DL 220/2006 [corpo] art. 10-A n.º 3 (vigor 2013-02-01). A hire made within 30 days after
the employer's notification also assures the maintenance. -/
def Hire.maintainsAfterNotice (h : Hire) (notified : Date) : Bool :=
  h.qualifies && decide (h.date ≤ hireDeadlineAfterNotice notified)

/-- A termination of 10 April 2026 and a notification of 30 January 2026: both ends fall on a Sunday
and pass to Monday. -/
example : hireDeadline ⟨2026, 4, 10⟩ = ⟨2026, 6, 1⟩ ∧
    hireDeadlineAfterNotice ⟨2026, 1, 30⟩ = ⟨2026, 3, 2⟩ := by
  decide +kernel

/-- Source: DL 220/2006 [corpo] art. 10-A n.os 1 to 3 (vigor 2013-02-01). The agreement is "desemprego involuntário"
(for art. 9 n.º 1 d)) when it aims at reinforcing qualification and the employment level is kept: by a hire in time
(n.º 2) or, after notification, a hire within 30 days (n.º 3). `notified` is `none` if no notification occurred. -/
def involuntary (byAgreement aimsQualification : Bool) (cessation : Date) (hire : Option Hire)
    (notified : Option Date) : Bool :=
  byAgreement && aimsQualification &&
    (match hire with
     | none => false
     | some h => h.maintains cessation ||
         (match notified with | none => false | some n => h.maintainsAfterNotice n))

/-- Source: DL 220/2006 [corpo] art. 10-A n.º 4 (vigor 2013-02-01). The limits of art. 10 n.º 4 do not apply to
terminations under this article. -/
def art10n4LimitsApply : Bool := false

/-- Last day for the hire, on the day `hoje`: that of n.º 2 or, if later, that of n.º 3 for a
notification already made. Source: DL 220/2006 [corpo] art. 10-A n.ºs 2 e 3 (vigor 2013-02-01). -/
def lastDayToHire (hoje cessation : Date) (notified : Option Date) : Date :=
  match notified.filter fun n => decide (n ≤ hoje) with
  | none => hireDeadline cessation
  | some n =>
    if hireDeadline cessation ≤ hireDeadlineAfterNotice n then hireDeadlineAfterNotice n
    else hireDeadline cessation

/-- Source: DL 220/2006 [corpo] art. 10-A n.º 5 (vigor 2013-02-01). On the day `hoje`, is there a
"contraordenação grave"? For an agreement of n.º 1 with access to unemployment benefit, when the
last day has passed without a hire that keeps the level of employment. -/
def contraordenacaoGrave (hoje : Date) (givesAccessToBenefit byAgreement aimsQualification : Bool)
    (cessation : Date) (hire : Option Hire) (notified : Option Date) : Bool :=
  givesAccessToBenefit && byAgreement && aimsQualification &&
    emFalta (lastDayToHire hoje cessation notified) hoje
      ((hire.filter Hire.qualifies).map Hire.date)

/-- Agreement of 2 March 2026 without a hire: nothing until 30 April, a violation from 1 May. After
a notification of 4 May, the employer has until 3 June. A dismissal is not an agreement. -/
example : [(3, 2), (4, 30), (5, 1)].map (fun (m, d) =>
      contraordenacaoGrave ⟨2026, m, d⟩ true true true ⟨2026, 3, 2⟩ none none) =
        [false, false, true] ∧
    [3, 4].map (fun d => contraordenacaoGrave ⟨2026, 6, d⟩ true true true ⟨2026, 3, 2⟩ none
      (some ⟨2026, 5, 4⟩)) = [false, true] ∧
    contraordenacaoGrave ⟨2026, 5, 1⟩ true false false ⟨2026, 3, 2⟩ none none = false := by
  decide +kernel

/-- Source: DL 220/2006 [corpo] art. 10-A n.º 6 (vigor 2013-02-01). On a wilful violation the worker keeps the
benefit and the employer owes Social Security the whole amount of the initial benefit period. -/
def employerRepayment (dolo violation : Bool) (initialBenefitTotal : Cents) : Cents :=
  if dolo && violation then initialBenefitTotal else 0

/-! ## Art. 17 -/

/-- Source: DL 220/2006 [corpo] art. 17 n.º 2 a) (vigor 2016-10-01). The PPE must be drawn up within
15 working days after the registration at the employment centre. -/
def ppeInTime (registered done : Date) : Bool := decide (done ≤ fimDiasUteis registered 15)

/-- Registered on 2 March 2026: the last day is 23 March. -/
example : [23, 24].map (fun d => ppeInTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

/-! ## Art. 23 -/

/-- Where a record of remunerations comes from. -/
inductive Origin
  | contribution            -- real contributions
  | equivUnemployment       -- equivalence from the grant of unemployment benefit (n.º 1)
  | equivOther              -- other equivalence to contributions (n.º 4)
  | partialCoexistence      -- record from partial benefit plus work (n.º 3)
  deriving DecidableEq

structure RecordPeriod where
  days : Nat
  origin : Origin
  usedForEarlierAward : Bool   -- relevant for a guarantee period that led to benefits (n.º 2)

/-- Source: DL 220/2006 [corpo] art. 23 n.os 1 to 3 (vigor 2010-07-01). A period counts towards the guarantee
period only if not an equivalence from unemployment benefit, not from partial-benefit coexistence, and not already
used for an earlier award. -/
def RecordPeriod.eligible (p : RecordPeriod) : Bool :=
  !p.usedForEarlierAward && p.origin != Origin.equivUnemployment && p.origin != Origin.partialCoexistence

def realDays (ps : List RecordPeriod) : Nat :=
  (ps.map (fun p => if p.eligible && p.origin == Origin.contribution then p.days else 0)).sum

def equivDays (ps : List RecordPeriod) : Nat :=
  (ps.map (fun p => if p.eligible && p.origin == Origin.equivOther then p.days else 0)).sum

/-- Source: DL 220/2006 [corpo] art. 23 n.os 1 to 4 (vigor 2010-07-01). Days counting for the guarantee period; for
agricultural and domestic workers equivalence days count at most 120. -/
def guaranteeDays (agriOrDomestic : Bool) (ps : List RecordPeriod) : Nat :=
  realDays ps + (if agriOrDomestic then min (equivDays ps) 120 else equivDays ps)

/-! ## Art. 32 and 35 -/

/-- Source: DL 220/2006 [corpo] art. 32 n.º 1 (vigor 2026-08-14). Monthly (30-day) subsidy of an ex-invalidity
pensioner before the pension cap: 100 % of IAS with household, 80 % if isolated. -/
def exInvalidityMonthly (ias : Cents) (withHousehold : Bool) : Cents :=
  if withHousehold then ias else ias * 80 / 100

/-- Source: DL 220/2006 [corpo] art. 32 n.os 1 and 2 (vigor 2026-08-14). The amount is capped by the last pension
(monthly basis). -/
def exInvalidityAmount (ias : Cents) (withHousehold : Bool) (lastPension : Cents) : Cents :=
  min (exInvalidityMonthly ias withHousehold) lastPension

/-- Source: DL 220/2006 [corpo] art. 35 (vigor 1900-01-01). A new IAS value is used from the date the act fixing it
produces effects (never earlier, never later). `table` gives (effective date, value) pairs, newest first. -/
def iasAt (table : List (Date × Cents)) (d : Date) : Option Cents :=
  (table.find? (fun e => decide (e.1 ≤ d))).map (·.2)

/-! ## Art. 42, 44, 45 -/

/-- What art. 42 orders to be communicated, except illness (n.º 1 e)), which follows art. 45. -/
inductive Comm
  | residenceChange | annualDispense | absenceFromTerritory | maternityProtection
  | factAffectingBenefit   -- n.º 2 a), c): facts that suspend/end benefits, court decisions
  deriving DecidableEq

/-- Source: DL 220/2006 [corpo] art. 42 n.os 1 to 3 (vigor 2026-08-14). The communication is timely
when made within 5 working days after knowledge of the fact. The annual dispensation (n.º 1 b)) is
outside this deadline: art. 41 n.º 2 asks for it 30 days in advance, which is not checked here. -/
def commTimely (k : Comm) (knew told : Date) : Bool :=
  match k with
  | Comm.annualDispense => true
  | _ => decide (told ≤ fimDiasUteis knew 5)

/-- Source: DL 220/2006 [corpo] art. 44 n.os 1, 3 and 5 (vigor 2010-07-01). An absence is justified
only if justified under the Código do Trabalho regime (adapted) and proved within 5 consecutive days
of the facts; otherwise it is unjustified. -/
def absenceJustified (justifiedUnderCT : Bool) (facts proof : Date) : Bool :=
  justifiedUnderCT && decide (proof ≤ fimPeranteServico facts 5)

/-- Facts of 3 March 2026: the five days end on Sunday the 8th, and Monday is still in time. -/
example : [9, 10].map (fun d => absenceJustified true ⟨2026, 3, 3⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

inductive Verification | notDone | confirmed | notConfirmed
  deriving DecidableEq

/-- Source: DL 220/2006 [corpo] art. 45 n.º 1 (vigor 2013-02-01). Illness is communicated within 5
working days of its start. -/
def illnessCommTimely (start told : Date) : Bool := decide (told ≤ fimDiasUteis start 5)

/-- Source: DL 220/2006 [corpo] art. 45 n.os 1, 3 and 5 (vigor 2013-02-01). Illness (or inescapable
care of a child under 12 or a disabled child, n.º 3) excuses a non-compliance only if communicated
in time, certified, and not found unconfirmed by the incapacity verification. -/
def illnessExcuses (start told : Date) (certified : Bool) (v : Verification) : Bool :=
  illnessCommTimely start told && certified && v != Verification.notConfirmed

/-- Source: DL 220/2006 [corpo] art. 45 n.º 3 (vigor 2013-02-01). Care leave covers a child under 12, or a disabled
child, step-child or adoptee. -/
def careCovered (childAge : Nat) (disabled : Bool) : Bool := decide (childAge < 12) || disabled

/-! ## Art. 52 and 56 -/

/-- Source: DL 220/2006 [corpo] art. 52 n.º 1 a) (vigor 2010-07-01) and art. 56 a) (vigor 1900-01-01). Work lasted
three years in a row when `asOf` reaches the third anniversary of `start`. -/
def threeYears (start asOf : Date) : Bool := decide (addYears start 3 ≤ asOf)

structure Facts where
  workLessThan3y : Bool          -- n.º 1 a)
  trainingWithCompensation : Bool -- n.º 1 b)
  compensation : Cents
  holidayPayRecord : Bool        -- n.º 1 c)
  absentFromTerritory : Bool     -- n.º 4
  inAnnualDispense : Bool        -- n.º 5 a)
  medicalTreatmentAbroad : Bool  -- n.º 5 b), attested
  partialWork : Bool             -- n.º 6
  partialIncome : Cents

/-- Source: DL 220/2006 [corpo] art. 52 n.os 1, 4, 5 and 6 (vigor 2010-07-01). The whole payment is suspended
for short work, a holiday-pay record, absence abroad (unless in the annual dispensation or for attested medical
treatment) and, for partial benefit, income at least equal to the benefit. -/
def fullySuspended (benefit : Cents) (f : Facts) : Bool :=
  f.workLessThan3y || f.holidayPayRecord
  || (f.absentFromTerritory && !f.inAnnualDispense && !f.medicalTreatmentAbroad)
  || (f.partialWork && decide (benefit ≤ f.partialIncome))

/-- Source: DL 220/2006 [corpo] art. 52 n.os 1 b) and 2 (vigor 2010-07-01). Training with a compensation suspends
only the compensation when it is below the benefit. -/
def suspendedAmount (benefit : Cents) (f : Facts) : Cents :=
  if fullySuspended benefit f then benefit
  else if f.trainingWithCompensation then min f.compensation benefit else 0

/-- Source: DL 220/2006 [corpo] art. 56 a) to c) (vigor 1900-01-01). A suspended right ceases after
three years of work, absence longer than three months without proof of work, or once five years from
the request have passed. -/
def rightCeases (suspended : Bool) (workStart : Option Date) (absenceStart : Option Date) (provedWorkAbroad : Bool)
    (requested asOf : Date) : Bool :=
  suspended &&
    ((match workStart with | none => false | some s => threeYears s asOf)
     || (match absenceStart with
         | none => false
         | some a => !provedWorkAbroad && decide (addMonths a 3 < asOf))
     || decide (addYears requested 5 < asOf))

/-- Requested on 10 March 2021: the right still exists on 10 March 2026. -/
example : [10, 11].map (fun d => rightCeases true none none false ⟨2021, 3, 10⟩ ⟨2026, 3, d⟩) =
    [false, true] := by
  decide +kernel

/-! ## Art. 60 -/

structure Income where
  compensatoryBenefit : Bool          -- n.º 1 a)
  pension : Bool                      -- n.º 1 b)
  survivorOrRelativeInvalidity : Bool -- n.º 2 b)
  pensionAmount : Cents
  occupationalRiskPension : Bool      -- n.º 2 a)
  preRetirementOrEmployerRent : Bool  -- n.º 1 c)

/-- Source: DL 220/2006 [corpo] art. 60 n.os 1 and 2 (vigor 2023-12-01). Whether a pension is irrelevant for the
accumulation test: occupational-risk compensation, or a survivor or relative-invalidity pension below 1 IAS. -/
def pensionIrrelevant (ias : Cents) (i : Income) : Bool :=
  i.occupationalRiskPension || (i.survivorOrRelativeInvalidity && decide (i.pensionAmount < ias))

/-- Source: DL 220/2006 [corpo] art. 60 n.os 1 and 2 (vigor 2023-12-01). Benefits are not accumulable with
compensatory benefits, relevant pensions, or pre-retirement and employer rents. -/
def accumulationBarred (ias : Cents) (i : Income) : Bool :=
  i.compensatoryBenefit || (i.pension && !pensionIrrelevant ias i) || i.preRetirementOrEmployerRent

/-- Source: DL 220/2006 [corpo] art. 60 n.os 3 and 4 (vigor 2023-12-01). Work income is accumulable only if this
decree or an active-employment-measure law allows it, and never from the former employer or its group. -/
def workIncomeAllowed (expresslyAllowed fromFormerEmployerOrGroup : Bool) : Bool :=
  expresslyAllowed && !fromFormerEmployerOrGroup

/-! ## Art. 65, 66 -/

/-- Source: DL 220/2006 [corpo] art. 65 (vigor 2026-08-14). The accessory sanction (loss of access for at most two
years from the final conviction) can be applied only for breach of the duty to report the start of work
(art. 42 n.º 2 a), c)), given the gravity (`grave`). Returns the latest end date. -/
def accessorySanctionLatestEnd (breachReportStartOfWork grave : Bool) (finalDecision : Date) : Option Date :=
  if breachReportStartOfWork && grave then some (addYears finalDecision 2) else none

/-- Source: DL 220/2006 [corpo] art. 66 n.os 2 to 4 (vigor 2010-07-01). Response to audiência prévia
within 5 working days; no reclamação; appeal only against annulment of the registration. -/
def hearingTimely (notified answered : Date) : Bool := decide (answered ≤ fimDiasUteis notified 5)

def reclamacaoAllowed : Bool := false

def appealAllowed (annulmentOfRegistration : Bool) : Bool := annulmentOfRegistration

/-! ## Art. 70 -/

/-- Source: DL 220/2006 [corpo] art. 70 n.º 3 (vigor 2016-10-01). A summons posted to the domicile
needs at least 3 working days between sending and appearance. -/
def summonsNoticeOk (sent appear : Date) : Bool :=
  decide (3 ≤ uteisEntre calendario.biz sent.toDays appear.toDays)

/-- Source: DL 220/2006 [corpo] art. 70 n.º 3 (vigor 2016-10-01). Postal notification is presumed
made on the 3rd day after sending, or the first working day if that is not one. -/
def presumedPostal (sent : Date) : Date := fimPeranteServico sent 3

/-- Source: DL 220/2006 [corpo] art. 70 n.º 4 (vigor 2016-10-01). Notice of annulment of the
registration (registered simple mail) is presumed made on the 3rd working day after sending. -/
def presumedAnnulment (sent : Date) : Date := fimDiasUteis sent 3

/-- Source: DL 220/2006 [corpo] art. 70 n.º 5 (vigor 2016-10-01). A notice sent to the address given by the beneficiary
takes effect even if returned. -/
def noticeEffective (sentToDeclaredAddress : Bool) : Bool := sentToDeclaredAddress

/-- Source: DL 220/2006 [corpo] art. 70 n.os 7 and 8 (vigor 2016-10-01). Electronic notification is
made when the mailbox is accessed or, if earlier, on the 3rd day after the second transmission,
unless the beneficiary proves he reported a change of address or that it was impossible. -/
def electronicNotification (access secondSent : Option Date) (proofOfChange : Bool) : Option Date :=
  let presumed := if proofOfChange then none else secondSent.map (·.addDays 3)
  match access, presumed with
  | some a, some p => some (if a ≤ p then a else p)
  | some a, none => some a
  | none, p => p

/-- Second transmission on 10 March 2026: an access of the 30th does not postpone the notification
of the 13th; one of the 11th comes first; with the proof of n.º 8 only the access counts. -/
example : [30, 11].map (fun d =>
      electronicNotification (some ⟨2026, 3, d⟩) (some ⟨2026, 3, 10⟩) false) =
        [some ⟨2026, 3, 13⟩, some ⟨2026, 3, 11⟩] ∧
    electronicNotification (some ⟨2026, 3, 30⟩) (some ⟨2026, 3, 10⟩) true =
      some ⟨2026, 3, 30⟩ := by
  decide +kernel

/-- Source: DL 220/2006 [corpo] art. 70 n.º 8 (vigor 2016-10-01). The second transmission must be
within 3 working days following the centre's knowledge. -/
def secondSendingTimely (knew sent : Date) : Bool := decide (sent ≤ fimDiasUteis knew 3)

/-- Known on Thursday, 5 March 2026: the last day is Tuesday the 10th. -/
example : [10, 11].map (fun d => secondSendingTimely ⟨2026, 3, 5⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-! ## Art. 73, 75, 77 -/

/-- Source: DL 220/2006 [corpo] art. 73 n.º 1 (vigor 2023-12-01). The request is instructed with the employer's
information (situation and last remuneration date) and, where unemployment is under art. 9 n.º 7, the domestic
violence declaration. -/
def requestInstructed (employerInfo lastRemunerationDate : Bool) (art9n7 violenceDeclaration : Bool) : Bool :=
  employerInfo && lastRemunerationDate && (!art9n7 || violenceDeclaration)

/-- Source: DL 220/2006 [corpo] art. 73 n.º 4 (vigor 2023-12-01). Originals of the proofs must be kept five years
(`start` is not fixed by the text) and shown on request. -/
def retainUntil (start : Date) : Date := addYears start 5

/-- Source: DL 220/2006 [corpo] art. 75 (vigor 2023-12-01). Where art. 43 is not complied with, the
ACT issues the declarations at the worker's request within 30 working days of the request. -/
def actDeclarationTimely (requested issued : Date) : Bool :=
  decide (issued ≤ fimDiasUteis requested 30)

/-- Asked on 2 March 2026: the last day is 14 April. -/
example : [14, 15].map (fun d => actDeclarationTimely ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) =
    [true, false] := by
  decide +kernel

structure Situation where
  kind : Nat   -- 0 illness, 1 maternity/paternity/adoption, 2 gravidez subsidy (espectáculos), 3 public interest, 4 prison
  confirmedPublicInterestLaw : Bool  -- n.º 4 for kind 3
  incapacityDaysIn90 : Nat           -- n.º 3 for kind 0
  communicated : Bool                -- n.º 3 for kind 0, by the interested party
  confirmedByVerification : Bool

/-- Source: DL 220/2006 [corpo] art. 77 n.os 1, 3 and 4 (vigor 1900-01-01). Whether a situation
suspends the time to apply: an illness of more than 30 days in the 90 days after unemployment only
if communicated and confirmed; public-interest duties only where a law guarantees the rights from
the earlier employment; the others always. -/
def Situation.suspends (s : Situation) : Bool :=
  match s.kind with
  | 0 => decide (s.incapacityDaysIn90 ≤ 30) || (s.communicated && s.confirmedByVerification)
  | 3 => s.confirmedPublicInterestLaw
  | _ => true

/-- Without confirmation, an illness of 30 days suspends the time to apply and one of 31 does not.
-/
example : [30, 31].map (fun n => (Situation.mk 0 false n true false).suspends) = [true, false] ∧
    (Situation.mk 0 false 31 true true).suspends = true := by
  decide

/-- Source: DL 220/2006 [corpo] art. 77 n.os 1 and 2 (vigor 1900-01-01). Last day to apply: the
`period`-th day after `start` that is not a day of suspension (`susp` marks days of a suspending
situation or between the request for the declaration and its issue), passed from a Saturday, Sunday
or holiday to the next working day. -/
def applyDeadline (susp : Date → Bool) (period : Nat) (start : Date) : Date :=
  fimPeranteServico (nthDayAfter (fun d => !susp d) 5000 start period) 0

/-- Unemployed on 2 March 2026: the 90 days of art. 72 n.º 1 end on Sunday, 31 May. -/
example : applyDeadline (fun _ => false) 90 ⟨2026, 3, 2⟩ = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-! ## Theorems -/

/-- Art. 56 b): absence not longer than three months never ends the right. -/
theorem short_absence_no_cessation (a requested asOf : Date) (p : Bool)
    (h : ¬ addMonths a 3 < asOf) (h5 : ¬ addYears requested 5 < asOf) :
    rightCeases true none (some a) p requested asOf = false := by
  simp [rightCeases, h, h5]

/-- Art. 52 n.os 1 and 2: the suspended part is never negative and never exceeds the benefit. -/
theorem suspended_le_benefit (b : Int) (f : Facts) (hb : 0 ≤ b) (hc : 0 ≤ f.compensation) :
    0 ≤ suspendedAmount b f ∧ suspendedAmount b f ≤ b := by
  unfold suspendedAmount
  simp only [Cents] at *
  split
  · exact ⟨hb, Int.le_refl _⟩
  · split <;> omega

/-- Art. 32: the cap by the last pension and the 80 % reduction for isolated beneficiaries never raise the amount. -/
theorem exInvalidity_le (ias pen : Int) (h : 0 ≤ ias) :
    exInvalidityAmount ias false pen ≤ exInvalidityAmount ias true pen ∧
    exInvalidityAmount ias true pen ≤ pen ∧ exInvalidityAmount ias true pen ≤ ias := by
  simp only [exInvalidityAmount, exInvalidityMonthly, Cents]; simp; omega

/-- Art. 32 n.º 2: the pension cap binds exactly when the pension is at most the monthly IAS share. -/
theorem exInvalidity_cap_binds (ias pen : Int) (w : Bool) :
    exInvalidityAmount ias w pen = pen ↔ pen ≤ exInvalidityMonthly ias w := by
  unfold exInvalidityAmount; generalize exInvalidityMonthly ias w = m
  simp only [Cents] at *
  omega

/-- Art. 60 n.º 2 b): the cliff at exactly 1 IAS: a survivor's pension of 1 IAS bars accumulation, one cent less does not. -/
theorem pension_cliff (ias : Int) :
    accumulationBarred ias ⟨false, true, true, ias, false, false⟩ = true ∧
    accumulationBarred ias ⟨false, true, true, ias - 1, false, false⟩ = false := by
  simp [accumulationBarred, pensionIrrelevant, Cents]
  omega

/-- Art. 60 n.º 4: a former employer's income is barred even when the decree expressly allows work income. -/
theorem former_employer_barred (e : Bool) : workIncomeAllowed e true = false := by simp [workIncomeAllowed]

/-- Art. 23: equivalence from unemployment benefit and partial coexistence never add days. -/
theorem guarantee_ignores_benefit_equivalence (ps : List RecordPeriod) (d : Nat) (b : Bool) :
    guaranteeDays b (⟨d, Origin.equivUnemployment, false⟩ :: ⟨d, Origin.partialCoexistence, false⟩ :: ps)
      = guaranteeDays b ps := by
  simp [guaranteeDays, realDays, equivDays, RecordPeriod.eligible]

/-- Art. 23 n.º 4: an agricultural or domestic worker never gets more than 120 days from equivalence. -/
theorem agri_cap (ps : List RecordPeriod) :
    guaranteeDays true ps ≤ realDays ps + 120 := by
  unfold guaranteeDays; simp; omega

theorem agri_le_other (ps : List RecordPeriod) : guaranteeDays true ps ≤ guaranteeDays false ps := by
  unfold guaranteeDays; simp; omega

/-- Art. 10-A n.os 2 and 3: a hire after the end of the following month still cures the violation if made within 30
days of the notification. -/
theorem cure_after_deadline :
    involuntary true true ⟨2024, 1, 15⟩ (some ⟨⟨2024, 3, 10⟩, true, true, true⟩) (some ⟨2024, 3, 1⟩) = true ∧
    involuntary true true ⟨2024, 1, 15⟩ (some ⟨⟨2024, 3, 10⟩, true, true, true⟩) none = false := by
  decide +kernel

/-- Art. 10-A n.º 2: the deadline is after the termination date, in particular when the next month is January. -/
theorem endOfNextMonth_dec : endOfNextMonth ⟨2024, 12, 31⟩ = ⟨2025, 1, 31⟩ := by decide

theorem endOfNextMonth_after (y m d : Nat) (hm : 1 ≤ m ∧ m ≤ 12) (hd : d ≤ 31) :
    (⟨y, m, d⟩ : Date) < endOfNextMonth ⟨y, m, d⟩ := by
  obtain ⟨h1, h2⟩ := hm
  show Date.key _ < Date.key _
  simp only [endOfNextMonth, addMonths, Date.key]
  have hdim : ∀ y m, 28 ≤ Date.daysInMonth y m := by
    intro y m
    unfold Date.daysInMonth
    split <;> (try split) <;> omega
  have := hdim (y + (m - 1 + 1) / 12) ((m - 1 + 1) % 12 + 1)
  by_cases h12 : m = 12
  · subst h12
    omega
  · have e1 : (m - 1 + 1) / 12 = 0 := by omega
    have e2 : (m - 1 + 1) % 12 = m := by omega
    rw [e1, e2] at this ⊢
    omega

/-- From Friday, 9 January 2026, the five working days end on Friday the 16th: Saturday is late.
From 30 March 2026, Good Friday does not count, and they end on 7 April. -/
example : [16, 17].map (fun d => hearingTimely ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩) = [true, false] ∧
    [7, 8].map (fun d => hearingTimely ⟨2026, 3, 30⟩ ⟨2026, 4, d⟩) = [true, false] := by
  decide +kernel

/-- Art. 70 n.os 3 and 4: for every day of a sample fortnight, with Good Friday in it, the
3rd-working-day presumption is not earlier than the "3rd day or next working day" presumption. -/
theorem art70_n4_never_before_n3 :
    ∀ i : Fin 14, presumedPostal (Date.addDays ⟨2026, 3, 23⟩ i) ≤
      presumedAnnulment (Date.addDays ⟨2026, 3, 23⟩ i) := by
  decide +kernel

/-- Art. 70 n.os 3 and 4: sent on a Thursday, the two presumptions differ (Monday and Tuesday). -/
theorem art70_n3_n4_differ :
    presumedPostal ⟨2026, 3, 5⟩ ≠ presumedAnnulment ⟨2026, 3, 5⟩ := by
  decide +kernel

/-- Art. 70 n.º 3: a summons with 3 working days' notice is presumed delivered by the day of
appearance. -/
theorem art70_notice_arrives_in_time :
    ∀ i : Fin 14, ∀ j : Fin 14,
      summonsNoticeOk (Date.addDays ⟨2026, 3, 23⟩ i) (Date.addDays ⟨2026, 3, 23⟩ (i.val + j.val)) =
        true →
      presumedPostal (Date.addDays ⟨2026, 3, 23⟩ i) ≤
        Date.addDays ⟨2026, 3, 23⟩ (i.val + j.val) := by
  decide +kernel

/-- Arts. 42 n.º 3 and 45 n.º 1: an illness started on 2 March 2026 and told on the 10th is late,
although another fact known on the 5th would still be in time. -/
theorem illness_deadline_reading :
    illnessCommTimely ⟨2026, 3, 2⟩ ⟨2026, 3, 10⟩ = false ∧
    commTimely Comm.residenceChange ⟨2026, 3, 5⟩ ⟨2026, 3, 10⟩ = true := by
  decide +kernel

/-- Art. 65: the sanction never ends later than two years after the decision. -/
theorem sanction_two_years (g : Bool) (d : Date) (e : Date)
    (h : accessorySanctionLatestEnd true g d = some e) : e = addYears d 2 := by
  simp [accessorySanctionLatestEnd] at h
  obtain ⟨_, rfl⟩ := h; rfl

theorem sanction_needs_reporting_breach (g : Bool) (d : Date) :
    accessorySanctionLatestEnd false g d = none := by simp [accessorySanctionLatestEnd]

/-- Art. 77: with no suspended days the 30 days from 1 March 2026 end on the 31st. -/
theorem deadline_no_suspension :
    applyDeadline (fun _ => false) 30 ⟨2026, 3, 1⟩ = ⟨2026, 3, 31⟩ := by
  decide +kernel

/-- Art. 77: suspending 10 days postpones the deadline by exactly 10 days. -/
theorem deadline_suspended_10 :
    applyDeadline (fun d => decide (⟨2026, 3, 5⟩ ≤ d ∧ d ≤ ⟨2026, 3, 14⟩)) 30 ⟨2026, 3, 1⟩ = ⟨2026, 4, 10⟩ := by
  decide +kernel

end Law.Acts.DL_220_2006.P001
