import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Fiscal.CPPT

/-!
# Varios batch 1892: Azores medical incentives, President's remuneration, civil mobilisation,
# municipal police, disability discrimination, local taxes, CGA pensions, honorific orders

## Articles formalized
* DRR 1/2022/A art. 6 (non-pecuniary incentives: 10 working days' dispensation, 11 consecutive working days of
  holidays, 15 days/year of training, telework and the two tie-break preferences), art. 7 (five-year commitment,
  temporary-mobility exceptions), art. 8 (repayment on breach, 60-day deadline, extension, instalments, waiver).
* Lei 26/1984 art. 1 (salary 400 000$00 and 40 % representation allowance), art. 3 (80 % subvenção for former
  Presidents), art. 4 (50 % survivor pension, cumulable).
* Lei 20/1995 art. 31 (scope of civil mobilisation, conscientious objectors).
* Lei 19/2004 art. 9 (firearms of municipal police, calibre ≤ 7,65 mm), art. 20 (90-day regulation deadline).
* Lei 46/2006 art. 7 n.º 3-5 (publication of judgments, consent, 5 days), art. 9 (coima frames 5-10 / 20-30 RMMG),
  art. 10 (accessory sanctions, two-year cap), art. 11 (recidivism doubles the limits), art. 12 n.º 3 (8 days),
  art. 16 (120 days after publication).
* Lei 53-E/2006 art. 14 (four-year caducidade), art. 15 (eight-year prescription, interruption, one-year stoppage),
  art. 16 (reclamação 30 days, tacit rejection 60 days, impugnação 60 days, prior reclamação required).
* Lei 52/2007 art. 3 (absolute invalidity pension: 3-year qualifying period, minimum, sustainability factor at 65),
  art. 5 (bonus factor 1 + y, 90 % cap), art. 7 (safeguards), art. 8 (effective dates by pension band).
* Lei 5/2011 art. 3 (honorary membership, palma, 25-year condition for collective entities).

## Triaged
Lei 19/2004 art. 4 (list of competences of municipal police: organisational).

## Modelling choices and readings
* Money in `Cents`; escudo amounts of Lei 26/1984 in whole escudos (`Nat`). Percentages are exact: results are
  kept scaled (e.g. `× 100` for whole percent) instead of rounding.
* Periods "a contar de" a date in days: the trigger day is not counted (`Date.addDays t n` is the last day).
  Periods in months/years use art. 279 c) CC (`Law.Civil.GeralObrigacoes.addMonths`/`addYears`).
* DRR 1/2022/A art. 7: durations in whole months; "um ano" = 12, "cinco anos" = 60. N.º 2 is read as: when a
  temporary mobility becomes definitive, its months count towards the 60, so `60 - d` months remain.
* DRR 1/2022/A art. 8 n.º 3 "prorrogado até o limite de um ano" has two readings: (A) the deadline may run to one
  year after the fact; (B) the 60-day deadline may be extended by up to one year. Both defined
  (`art8_readings_differ`). The legal interest rate is an input.
* DRR 1/2022/A art. 6 g): whose "vínculo ... por tempo indeterminado" is required (the doctor's or the spouse's) is
  not clear; it is a `Bool` input.
* Lei 20/1995 art. 31: "maiores de 18 anos" is read as aged 18 or more (legal majority); the other reading (over 18)
  differs only at age 18 exactly.
* Lei 19/2004 art. 20: "no prazo de 90 dias" gives no trigger. Two readings: from publication (2004-05-20, DR
  header) or from entry into force (art. 23: 1st day of the 2nd month after publication = 2004-07-01).
* Lei 53-E/2006 art. 15: n.º 3 presupposes that the interruption lasts while the process is pending (durable
  effect); time counted in days from the tax event; the eight years are the days from the event to the same date
  eight years later. Art. 16: periods in calendar days.
* Lei 53-E/2006 art. 16 n.º 4: the impugnação is an act in court, so its end passes from a Saturday,
  a Sunday, a holiday or the judicial holidays (CPPT, art. 20 n.º 1, applied through art. 2 e)). The
  other reading: the petition may be filed during the judicial holidays, so they are not equated to
  Sundays.
* Lei 52/2007 art. 5: the annex III monthly rate is not in the DB (image); it is an input (milli-percent per month).
  "com o limite de 70 anos" is read as: months after the subscriber's 70th birthday are not counted.
  The sustainability factor (art. 3) is an input in millionths.

## Findings
* DRR 1/2022/A art. 7 n.º 3 vs art. 1 n.º 3 (depends on the reading): the regime covers temporary
  mobility «igual ou superior a um ano» (art. 1 n.º 3), but the reduced commitment is for a mobility
  «superior a um ano e inferior a cinco anos» (art. 7 n.º 3). Read strictly
  (`art7_commitmentMonths`), a mobility of exactly one year stays in the general rule of art. 7 n.º
  1: that doctor must commit to five years of service, while one on 13 months commits to 13 months
  (`art7_one_year_cliff`). If n.º 3 is read by its purpose, which is to fit the commitment to the
  length of the mobility, a mobility of exactly one year also gets the reduced commitment and the
  jump disappears; no definition encodes that reading.

## Notes (not findings)
* Lei 26/1984 art. 1 gives the escudo amount of 1984; the later updating of the amount is outside this batch.
* Lei 46/2006 art. 11: the recidivist ceiling for a natural person (20 RMMG) equals the ordinary floor for a
  collective person (`recid_natural_max_eq_collective_min`); acts of art. 5 go to the Labour Code regime (n.º 5),
  so they get no frame here.
* Lei 52/2007 art. 8 a) is revoked.

## Left out
Lei 46/2006 art. 7 n.º 1-2 (amount of damages: judgment), art. 9 n.º 4 (substitution by work: judgment),
art. 12 n.º 1-2 (registry duties); Lei 26/1984 art. 4 n.º 2-3 (subsidiary regime, logistic support);
the content of the cited annexes, EA art. 37/43, and the Labour Code coima regime.
-/

namespace Law.Acts.Varios.P1892

open Law
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-! ## DRR 1/2022/A -/

/-- Inputs about one doctor for the non-pecuniary incentives of art. 6. -/
structure DoctorCtx where
  beneficiary : Bool          -- covered by the regime
  exceptionalSituation : Bool -- "situações excecionais que possam comprometer a prestação de cuidados"
  teleworkCompatible : Bool
  employerHasMeans : Bool

/-- Source: DRR 1/2022/A [corpo] art. 6 n.º 1 c) (vigor 2024-07-05). Dispensation after taking up the post: at most
10 working days, counted as effective work. -/
def art6_dispensaOk (d : DoctorCtx) (workingDays : Nat) : Bool :=
  d.beneficiary && workingDays ≤ 10

/-- Source: DRR 1/2022/A [corpo] art. 6 n.º 1 d) (vigor 2024-07-05). Right to 11 consecutive working days of holidays
during the school holidays of children in the household, unless an exceptional situation compromises care. -/
def art6_schoolHolidaysRight (d : DoctorCtx) (hasChildInHousehold : Bool) : Option Nat :=
  if d.beneficiary && hasChildInHousehold && !d.exceptionalSituation then some 11 else none

/-- Source: DRR 1/2022/A [corpo] art. 6 n.º 1 e) (vigor 2024-07-05). Holidays together with the spouse or partner,
unless an exceptional situation compromises care. -/
def art6_jointHolidays (d : DoctorCtx) (hasSpouseOrPartner : Bool) : Bool :=
  d.beneficiary && hasSpouseOrPartner && !d.exceptionalSituation

/-- Source: DRR 1/2022/A [corpo] art. 6 n.º 1 h) (vigor 2024-07-05). Research / training in a health service of
choice, with its prior authorisation: at most 15 days per year (continuous or not). -/
def art6_trainingOk (d : DoctorCtx) (authorised : Bool) (daysThisYear : Nat) : Bool :=
  d.beneficiary && authorised && daysThisYear ≤ 15

/-- Source: DRR 1/2022/A [corpo] art. 6 n.º 1 i) (vigor 2024-07-05). Telework when compatible with the activity and
the employer has the means. -/
def art6_telework (d : DoctorCtx) : Bool :=
  d.beneficiary && d.teleworkCompatible && d.employerHasMeans

/-- Source: DRR 1/2022/A [corpo] art. 6 n.º 1 g) (vigor 2024-07-05). Tie-break preference for the spouse/partner in an
art. 30 LTFP recruitment for a post in the direct or indirect regional administration of the Azores, when the
permanent public-employment bond condition holds. -/
def art6_spousePreference (d : DoctorCtx) (tie art30Procedure regionalAdminPost permanentBond : Bool) : Bool :=
  d.beneficiary && tie && art30Procedure && regionalAdminPost && permanentBond

/-- Source: DRR 1/2022/A [corpo] art. 6 n.º 1 j) (vigor 2024-07-05). Tie-break preference for assistente graduado
sénior: equal final classification, the doctor was placed and remains in a specially deprived unit, and the other
candidate is not bound to the Serviço Regional de Saúde. -/
def art6_seniorPreference (d : DoctorCtx) (tie placedAndRemainsInDeprivedUnit otherBoundToSRS : Bool) : Bool :=
  d.beneficiary && tie && placedAndRemainsInDeprivedUnit && !otherBoundToSRS

/-- Source: DRR 1/2022/A [corpo] art. 6 n.º 1 j) (vigor 2024-07-05). The preference never operates against a candidate
already bound to the regional health service. -/
theorem art6_no_preference_vs_SRS (d : DoctorCtx) (t p : Bool) :
    art6_seniorPreference d t p true = false := by
  simp [art6_seniorPreference]

/-- How the doctor entered the post (art. 1 n.º 2-3 and art. 7). Durations in months. -/
inductive Entry where
  | admitted
  | temporaryMobility (months : Nat)
  | definitiveAfterTemporary (temporaryMonths : Nat)
  deriving DecidableEq, Repr

/-- Source: DRR 1/2022/A [corpo] art. 1 n.º 3 (vigor 2024-07-05). Temporary mobility is covered only if it lasts one
year or more (read from the DB for the comparison with art. 7 n.º 3). -/
def art1_covered : Entry → Bool
  | .admitted => true
  | .temporaryMobility d => 12 ≤ d
  | .definitiveAfterTemporary _ => true

/-- Source: DRR 1/2022/A [corpo] art. 7 n.º 1-3 (vigor 2024-07-05). Months of service still to commit: 60 in general;
the mobility duration if it is over one year and under five (n.º 3); on a definitive mobility the prior temporary
months count (n.º 2). -/
def art7_commitmentMonths : Entry → Nat
  | .admitted => 60
  | .temporaryMobility d => if 12 < d ∧ d < 60 then d else 60
  | .definitiveAfterTemporary d => 60 - d

/-- Source: DRR 1/2022/A [corpo] art. 7 n.º 1 (vigor 2024-07-05). The incentives require the commitment. -/
def art7_incentivesDue (e : Entry) (commitmentAssumed : Bool) : Bool :=
  art1_covered e && commitmentAssumed

theorem art7_commitment_le_five_years (e : Entry) : art7_commitmentMonths e ≤ 60 := by
  cases e <;> simp [art7_commitmentMonths] <;> split <;> omega

/-- Finding (depends on the reading): if «superior a um ano» is read strictly, a covered mobility of
exactly one year carries the full five-year commitment, one of 13 months only 13 months. If n.º 3 is
read by its purpose, the one-year mobility also gets the reduced commitment. -/
theorem art7_one_year_cliff :
    art1_covered (.temporaryMobility 12) = true ∧ art7_commitmentMonths (.temporaryMobility 12) = 60 ∧
    art1_covered (.temporaryMobility 13) = true ∧ art7_commitmentMonths (.temporaryMobility 13) = 13 := by
  decide

/-- Source: DRR 1/2022/A [corpo] art. 8 n.º 1 (vigor 2024-07-05). On breach imputable to the doctor, the pecuniary
incentives received are repaid with legal interest (interest amount is an input); waived if the finance member
authorises it (n.º 5). -/
def art8_repayment (imputable waived : Bool) (received interest : Cents) : Cents :=
  if imputable && !waived then received + interest else 0

/-- Source: DRR 1/2022/A [corpo] art. 8 n.º 2 (vigor 2024-07-05). Payment within 60 days of the fact. -/
def art8_deadline (fact : Date) : Date := fact.addDays 60

/-- Source: DRR 1/2022/A [corpo] art. 8 n.º 3-4 (vigor 2024-07-05). Reading A: if the doctor proves the economic
situation and the extension is authorised on request (after the finance opinion), the deadline may run up to one year
after the fact. -/
def art8_extendedLimitA (fact : Date) (proven authorised : Bool) : Date :=
  if proven && authorised then addYears fact 1 else art8_deadline fact

/-- Source: DRR 1/2022/A [corpo] art. 8 n.º 3-4 (vigor 2024-07-05). Reading B: the 60-day deadline extended by up to
one year. -/
def art8_extendedLimitB (fact : Date) (proven authorised : Bool) : Date :=
  if proven && authorised then addYears (art8_deadline fact) 1 else art8_deadline fact

theorem art8_readings_differ :
    art8_extendedLimitA ⟨2025, 1, 10⟩ true true = ⟨2026, 1, 10⟩ ∧
    art8_extendedLimitB ⟨2025, 1, 10⟩ true true = ⟨2026, 3, 11⟩ := by
  decide

/-! ## Lei 26/1984 -/

/-- Source: Lei 26/1984 [corpo] art. 1 (vigor 2008-08-30). Monthly gross salary of the President: 400 000$00. -/
def presidentSalaryEsc : Nat := 400000

/-- Source: Lei 26/1984 [corpo] art. 1 (vigor 2008-08-30). Representation allowance: 40 % of the salary. -/
def representationAllowanceEsc : Nat := presidentSalaryEsc * 40 / 100

theorem representation_is_160000 : representationAllowanceEsc = 160000 := by decide

/-- Source: Lei 26/1984 [corpo] art. 3 (vigor 1900-01-01). Monthly subvenção of a former President elected under the
current Constitution, from the end of the mandate: 80 % of the salary of the President in office.
Result scaled by 100 (exact). -/
def subvencaoX100 (electedUnderCurrentConstitution mandateEnded : Bool) (salaryInOffice : Cents) : Int :=
  if electedUnderCurrentConstitution && mandateEnded then salaryInOffice * 80 else 0

/-- Source: Lei 26/1984 [corpo] art. 4 n.º 1 a) b) (vigor 2021-11-06). Global survivor pension: 50 % of the salary
(death in office) or of the subvenção (former President); cumulable in full with other pensions.
Result scaled by 10 000 (exact). -/
def survivorPensionX10000 (diedInOffice : Bool) (salaryInOffice : Cents) (elected : Bool) : Int :=
  if diedInOffice then salaryInOffice * 100 * 50
  else subvencaoX100 elected true salaryInOffice * 50

/-- The survivor pension of a former President's family is 40 % of the current President's salary. -/
theorem survivor_former_is_40pct (s : Cents) :
    survivorPensionX10000 false s true = s * 4000 := by
  simp [survivorPensionX10000, subvencaoX100]; omega

/-! ## Lei 20/1995 -/

/-- Source: Lei 20/1995 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Civil mobilisation covers citizens aged 18 or more
not in effective service in the Armed Forces or security forces. -/
def mobilisable (age : Nat) (inArmedForcesService inSecurityForces : Bool) : Bool :=
  18 ≤ age && !inArmedForcesService && !inSecurityForces

/-- Source: Lei 20/1995 [corpo] art. 31 n.º 3-4 (vigor 1900-01-01). Whether a mobilised citizen may be assigned a
task: objectors never to arms/munitions manufacture, repair, trade or related research; retired citizens only to
tasks compatible with their capacities. -/
def assignable (age : Nat) (inFA inSF objector retired armsTask compatible : Bool) : Bool :=
  mobilisable age inFA inSF && !(objector && armsTask) && (!retired || compatible)

/-! ## Lei 19/2004 -/

/-- Source: Lei 19/2004 [corpo] art. 9 n.º 1-2 (vigor 2019-09-22). A municipal police firearm is allowed iff it is a
short repeating or semi-automatic firearm of the calibre fixed by the câmara, which may not exceed 7,65 mm
(calibres in hundredths of mm), kept in its own armoury. -/
def firearmAllowed (short repeatingOrSemiauto : Bool) (municipalCalibre weaponCalibre : Nat)
    (depositedInArmoury : Bool) : Bool :=
  short && repeatingOrSemiauto && municipalCalibre ≤ 765 && weaponCalibre == municipalCalibre && depositedInArmoury

theorem firearm_calibre_bound (s r : Bool) (m w : Nat) (a : Bool) (h : firearmAllowed s r m w a = true) :
    w ≤ 765 := by
  simp [firearmAllowed] at h; omega

/-- Publication of Lei 19/2004 (DR header in the DB). -/
def lei19_2004_publication : Date := ⟨2004, 5, 20⟩

/-- Source: Lei 19/2004 [corpo] art. 23 (vigor 1900-01-01). Entry into force: 1st day of the 2nd month after
publication. -/
def lei19_2004_inForce : Date := ⟨2004, 7, 1⟩

/-- Source: Lei 19/2004 [corpo] art. 20 (vigor 1900-01-01). Deadline for the Government to regulate: 90 days,
counted from publication (reading 1) or from entry into force (reading 2). -/
def art20_deadline (fromEntryIntoForce : Bool) : Date :=
  (if fromEntryIntoForce then lei19_2004_inForce else lei19_2004_publication).addDays 90

theorem art20_readings : art20_deadline false = ⟨2004, 8, 18⟩ ∧ art20_deadline true = ⟨2004, 9, 29⟩ := by
  decide +kernel

/-! ## Lei 46/2006 -/

/-- Source: Lei 46/2006 [corpo] art. 7 n.º 3-4 (vigor 1900-01-01). The published extract names the victims only if
they consented expressly by the end of the trial hearing. -/
def art7_publishVictimIdentity (consentGiven consentByEndOfHearing : Bool) : Bool :=
  consentGiven && consentByEndOfHearing

/-- Source: Lei 46/2006 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Publication within five days of the judicial
notification. -/
def art7_publicationDeadline (notification : Date) : Date := notification.addDays 5

/-- Offender type and act type of art. 9. -/
inductive Offender where | natural | collective
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 46/2006 [corpo] art. 9 n.º 1, 2 e 5 (vigor 2022-01-01). Coima frame: 5-10 RMMG for natural persons,
20-30 RMMG for collective persons; acts of art. 5 follow the Labour Code regime (`none` here).
Source: Lei 46/2006 [corpo] art. 11 (vigor 1900-01-01). Recidivism doubles both limits. -/
def coimaFrame (rmmg : Cents) (o : Offender) (art5Act recidivist : Bool) : Option Frame :=
  if art5Act then none else
  let k : Int := if recidivist then 2 else 1
  match o with
  | .natural => some ⟨k * 5 * rmmg, k * 10 * rmmg⟩
  | .collective => some ⟨k * 20 * rmmg, k * 30 * rmmg⟩

/-- A recidivist natural person's ceiling is exactly a first-time collective person's floor. -/
theorem recid_natural_max_eq_collective_min (r : Cents) :
    (coimaFrame r .natural false true).map (·.hi) = (coimaFrame r .collective false false).map (·.lo) := by
  simp [coimaFrame]

/-- Source: Lei 46/2006 [corpo] art. 10 n.º 1 b)-g) and n.º 2 (vigor 1900-01-01). Accessory sanctions (indexed by
alínea 1 = a) … 9 = i)); those of b) to g) last at most two years from the final decision. -/
def art10_durationOk (alinea : Nat) (finalDecision endDate : Date) : Bool :=
  if 2 ≤ alinea ∧ alinea ≤ 7 then decide (endDate ≤ addYears finalDecision 2) else 1 ≤ alinea ∧ alinea ≤ 9

/-- Source: Lei 46/2006 [corpo] art. 12 n.º 3 (vigor 1900-01-01). The SNRIPD answers within eight days of the
notification. -/
def art12_answerDeadline (notification : Date) : Date := notification.addDays 8

/-- Publication of Lei 46/2006 (DR header in the DB). -/
def lei46_2006_publication : Date := ⟨2006, 8, 28⟩

/-- Source: Lei 46/2006 [corpo] art. 16 (vigor 1900-01-01). Regulation within 120 days after publication. -/
def art16_regulationDeadline : Date := lei46_2006_publication.addDays 120

theorem art16_deadline_value : art16_regulationDeadline = ⟨2006, 12, 26⟩ := by decide +kernel

/-! ## Lei 53-E/2006 -/

/-- Source: Lei 53-E/2006 [corpo] art. 14 (vigor 1900-01-01). The right to assess a local tax lapses unless the
assessment is validly notified within four years of the tax event. -/
def art14_assessmentValid (taxEvent notification : Date) (validlyNotified : Bool) : Bool :=
  validlyNotified && decide (notification ≤ addYears taxEvent 4)

/-- State of the proceedings relevant to prescription, all as day counts from the tax event. -/
structure PrescriptionCtx where
  interruptedAt : Option Nat  -- citação, reclamação or impugnação (autuação), days after the event
  stoppedAt : Option Nat      -- day the process stopped for a reason not imputable to the taxpayer

/-- Source: Lei 53-E/2006 [corpo] art. 15 n.º 1-3 (vigor 1900-01-01). Days of prescription time counted on day `t`:
without interruption, all days; with an interruption, the days up to the autuação, plus, if the process has been
stopped for more than one year (365 days) for a reason not imputable to the taxpayer, the days after that year. -/
def art15_counted (c : PrescriptionCtx) (t : Nat) : Nat :=
  match c.interruptedAt with
  | none => t
  | some i =>
    match c.stoppedAt with
    | some s => if s + 365 < t then min i t + (t - (s + 365)) else min i t
    | none => min i t

/-- Source: Lei 53-E/2006 [corpo] art. 15 n.º 1 (vigor 1900-01-01). The debt prescribes once the
counted time exceeds eight years from the tax event.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def art15Prescribed (taxEvent : Date) (c : PrescriptionCtx) (t : Nat) : Bool :=
  (addYears taxEvent 8).toDays - taxEvent.toDays < art15_counted c t

/-- Tax event on 10 March 2016, without interruption: 10 March 2024 is still inside the eight
years. -/
example :
    let dias (hoje : Date) : Nat := hoje.toDays - Date.toDays ⟨2016, 3, 10⟩
    art15Prescribed ⟨2016, 3, 10⟩ ⟨none, none⟩ (dias ⟨2024, 3, 10⟩) = false ∧
    art15Prescribed ⟨2016, 3, 10⟩ ⟨none, none⟩ (dias ⟨2024, 3, 11⟩) = true := by
  decide

/-- When the stoppage follows the interruption, the counted time never exceeds the elapsed time. -/
theorem art15_counted_le (c : PrescriptionCtx) (t : Nat)
    (h : ∀ i s, c.interruptedAt = some i → c.stoppedAt = some s → i ≤ s) : art15_counted c t ≤ t := by
  unfold art15_counted
  split
  · omega
  · rename_i i hi
    split
    · rename_i s hs
      have := h i s hi hs
      split <;> omega
    · omega

/-- Source: Lei 53-E/2006 [corpo] art. 16 n.º 1-2 (vigor 1900-01-01). Reclamação before the assessing body within 30
days of the notification of the assessment. -/
def art16_reclamacaoDeadline (notification : Date) : Date := notification.addDays 30

/-- Source: Lei 53-E/2006 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Tacit rejection 60 days after the reclamação if
undecided. -/
def art16_tacitRejection (reclamacao : Date) : Date := reclamacao.addDays 60

/-- Source: Lei 53-E/2006 [corpo] art. 16 n.º 4-5 (vigor 1900-01-01). Judicial challenge is admissible only after a
timely reclamação and within 60 days of the (tacit or express) rejection. -/
def impugnacaoAdmissivel16 (notification : Date) (reclamacao : Option Date)
    (rejection impugnacao : Date) : Bool :=
  match reclamacao with
  | none => false
  | some r => decide (r ≤ art16_reclamacaoDeadline notification) &&
      decide (impugnacao.toDays ≤ Law.Fiscal.CPPT.shiftCourt (rejection.toDays + 60))

/-- The 60 days end on a holiday, 25 April 2025: the last day is Monday the 28th. -/
example : [⟨2025, 4, 28⟩, ⟨2025, 4, 29⟩].map
    (impugnacaoAdmissivel16 ⟨2025, 1, 6⟩ (some ⟨2025, 1, 20⟩) ⟨2025, 2, 24⟩) = [true, false] := by
  decide +kernel

theorem art16_needs_reclamacao (n r i : Date) : impugnacaoAdmissivel16 n none r i = false := rfl

/-! ## Lei 52/2007 -/

/-- Source: Lei 52/2007 [decreto] art. 3 n.º 1 a) b) (vigor 1900-01-01). Absolute-invalidity pension: due only with
three years of service; never below the general-regime minimum for the service time (annex I, input). -/
def art3_pension (serviceYears : Nat) (computed minimumForService : Cents) : Option Cents :=
  if 3 ≤ serviceYears then some (max computed minimumForService) else none

/-- Source: Lei 52/2007 [decreto] art. 3 n.º 1 c) and n.º 2 (vigor 1900-01-01). At 65 the pension is multiplied by the
sustainability factor of that year (in millionths), unless the pension was received for more than 20 years by then.
Result scaled by 10⁶. -/
def art3_at65X1e6 (pension : Cents) (factorMillionths : Nat) (yearsReceivedAt65 : Nat) : Int :=
  if 20 < yearsReceivedAt65 then pension * 1000000 else pension * factorMillionths

theorem art3_long_invalidity_unchanged (p : Cents) (f y : Nat) (h : 20 < y) :
    art3_at65X1e6 p f y = p * 1000000 := by simp [art3_at65X1e6, h]

/-- Source: Lei 52/2007 [decreto] art. 5 n.º 3 e 5 (vigor 2019-08-18). Months counted for the bonus: between the
month the ordinary-retirement conditions were met and the month of the determining act, only after
2008-01-01 and before the subscriber turns 70 (month indices `y*12 + m - 1`). -/
def art5_months (conditionsMonth actMonth month70 : Nat) : Nat :=
  let start := max conditionsMonth (2008 * 12)
  let stop := min actMonth month70
  stop - start

/-- Source: Lei 52/2007 [decreto] art. 5 n.º 1-3 e 6 (vigor 2019-08-18). Bonused pension: base × (1 + y), y = monthly
rate (annex III, milli-percent) × months, capped at 90 % of the last monthly remuneration.
Result in units of 10⁻⁵ cent. -/
def art5_bonusedX1e5 (base lastRemuneration : Cents) (monthlyRate : Rate) (months : Nat) : Int :=
  min (base * (100000 + monthlyRate * months)) (lastRemuneration * 90000)

theorem art5_cap (b l : Cents) (r : Rate) (m : Nat) :
    art5_bonusedX1e5 b l r m ≤ l * 90000 := by
  unfold art5_bonusedX1e5; omega

theorem art5_no_months_before_2008 (c a m70 : Nat) (h : a ≤ 2008 * 12) : art5_months c a m70 = 0 := by
  show min a m70 - max c (2008 * 12) = 0; omega

/-- Source: Lei 52/2007 [decreto] art. 7 n.º 1, 3 e 4 (vigor 1900-01-01). The new calculation rules apply only to
someone who did not already meet retirement conditions before entry into force and whose rights were not
transferred to the CGA from a pension fund; pensions in payment are not reduced. -/
def art7_newRulesApply (conditionsBeforeEntry transferredFromFund : Bool) : Bool :=
  !conditionsBeforeEntry && !transferredFromFund

/-- Source: Lei 52/2007 [decreto] art. 7 n.º 1 (vigor 1900-01-01). A pension in payment keeps at least its value. -/
def art7_inPayment (old recomputed : Cents) : Cents := max old recomputed

/-- Source: Lei 52/2007 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The 12 IAS cap on the first parcel (and the
no-update rule above it) does not apply if the Lei 60/2005 formula (input `alt`) gives more than 12 IAS. -/
def art7_firstParcel (raw alt ias : Cents) : Cents :=
  if 12 * ias < alt then raw else min raw (12 * ias)

theorem art7_firstParcel_ge_capped (raw alt ias : Cents) :
    min raw (12 * ias) ≤ art7_firstParcel raw alt ias := by
  unfold art7_firstParcel; unfold Cents at *; split <;> omega

/-- Source: Lei 52/2007 [decreto] art. 8 (vigor 2008-02-21). Date from which the update regime applies to a pension,
by band (IAS units compared exactly): up to 1,5 IAS from 2008-01-01; above 1,5 and up to 6 IAS from 2009-01-01;
above 6 IAS from 2011-01-01. -/
def art8_updateRegimeFrom (pension ias : Cents) : Date :=
  if 2 * pension ≤ 3 * ias then ⟨2008, 1, 1⟩
  else if pension ≤ 6 * ias then ⟨2009, 1, 1⟩
  else ⟨2011, 1, 1⟩

theorem art8_monotone (p q ias : Cents) (h : p ≤ q) :
    art8_updateRegimeFrom p ias ≤ art8_updateRegimeFrom q ias := by
  unfold art8_updateRegimeFrom
  unfold Cents at *
  repeat' split
  all_goals first | decide | omega

/-! ## Lei 5/2011 -/

/-- Kinds of honorary members (art. 3 n.º 3-5). -/
inductive HonoraryKind where
  | foreigner
  | militaryBody          -- corpos militarizados, unidades ou estabelecimentos militares
  | locality
  | collectivity (publicLawOrUtility : Bool) (years : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 5/2011 [decreto] art. 3 n.º 3-5 (vigor 1900-01-01). Who may be an honorary member: foreigners (any
grade), military bodies and localities (no grade), and collectivities that have been public-law or public-utility
legal persons for at least 25 years (no grade). -/
def honoraryEligible : HonoraryKind → Bool
  | .foreigner | .militaryBody | .locality => true
  | .collectivity p y => p && 25 ≤ y

/-- Source: Lei 5/2011 [decreto] art. 3 n.º 3-5 (vigor 1900-01-01). Only foreigners receive a grade. -/
def honoraryHasGrade : HonoraryKind → Bool
  | .foreigner => true
  | _ => false

/-- Source: Lei 5/2011 [decreto] art. 3 n.º 2 (vigor 1900-01-01). The decoration carries a palm when it rewards heroic
deeds in campaign. -/
def withPalm (heroicDeedInCampaign : Bool) : Bool := heroicDeedInCampaign

theorem collectivity_25_cliff :
    honoraryEligible (.collectivity true 24) = false ∧ honoraryEligible (.collectivity true 25) = true := by
  decide

end Law.Acts.Varios.P1892
