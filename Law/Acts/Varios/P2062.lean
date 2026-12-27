import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 2062: DLR 22/2008/M arts. 5, 13, DLR 11/2016/M arts. 5, 16, 18, 22, 24, 36,
# DLR 11/2020/M arts. 7, 11, 23, 24, 25, DL 303/1981 arts. 3, 4, 6, DL 287/1984 Bases X, XI, XII, XIV,
# XVIII, XIX, DL 381-F/1985 art. 2, DL 164/1992 art. 1

## Articles formalized
* DLR 22/2008/M (IASAÚDE, IP-RAM) art. 5 (board of 4, substitution order of the president),
  art. 13 (180-day term for internal regulations).
* DLR 11/2016/M (ACES of Madeira) art. 5 n.º 3 (default opening hours), art. 16 (Coordenador Geral:
  eligibility, 3-year term, +20 %), art. 18 (Conselho Clínico e de Saúde: 1 + 10 members), art. 22
  n.ºs 3, 4 (head of the management-support unit: 3-year term, +10 %), art. 24 n.ºs 1, 2 (Diretor de
  centro de saúde: eligibility, +10 %), art. 36 (60-day regulation term).
* DLR 11/2020/M (inclusive education, Madeira) art. 7 n.º 1 (permanent members of the
  multidisciplinary team), art. 11 n.ºs 3, 5 (cessation of the CREE coordinators, at most 7 CREE),
  art. 23 n.ºs 2, 4, 6 (transition of CEI students), art. 24 n.º 2 (30-day term for the manual),
  art. 25 n.º 4 (six-year monitoring, interim every 2).
* DL 303/1981 (craft cooperatives) art. 3 (minors aged 14 or more), art. 4 (minimum entry of 3 capital titles),
  art. 6 (grounds to refuse admission and the protected employees).
* DL 287/1984 (Lisbon container terminal concession) Base X (homologation, tacit approval after 30 days),
  Base XI (2018 port fees, 25 % reduction without port cranes, Ro-ro vehicles, 30-day payment terms),
  Base XII (concession until 2038-12-31), Base XIV n.ºs 1, 2, 4 (redemption), Base XVIII n.ºs 1, 3 (bank
  guarantee of 3 500 000 €, triennial proportional update), Base XIX n.ºs 1, 2, 5 (contractual fines).
* DL 381-F/1985 art. 2 (cleaning in primary schools with fewer than three rooms).
* DL 164/1992 art. 1 n.ºs 1, 3 (25 % reduction of emoluments, exempt guarantee deed, crédito jovem bonificado).

## Modelling choices and readings
* Days are `Nat`; "N dias a contar de" a date does not count that date (last day = `addDays date N`). Triggers that
  the article does not fix (entry into force of DLR 22/2008/M, DLR 11/2016/M art. 36, DLR 11/2020/M) are parameters.
  "Um ano" of notice (Base XIV) ends on the same calendar day of the next year (29 February is not special-cased).
* Times of day are minutes since midnight. DLR 11/2016/M art. 5 n.º 3 gives no Saturday opening hour; it is read as
  the same 08:00 as weekdays. Holidays and the portaria adjustment of n.º 4 are inputs.
* Pay supplements are `Rate` (milli-percent) applied to the monthly gross pay in cents (exact, units of 10⁻⁵ cent).
* DL 287/1984 Base XI fees have four decimals: they are kept in ten-thousandths of a euro (`E4`, 1 € = 10000).
  Base XI n.º 4 («idêntica à de um contentor cheio nas condições previstas no número anterior») is read as the
  full-container fee of n.º 2 a) with the n.º 3 reduction when no port crane is used (the number before n.º 4 is
  n.º 3); for a vehicle moved without a crane both readings give the same 75 % fee.
* DL 287/1984 Base XIX: the n.º 2 day schedule is read as the special rule for delays, so the n.º 1 frame
  (3 000 € to 300 000 €) does not bound it; the cap of n.º 2 is the guarantee in force at application (an input).
* DL 303/1981 art. 6: "há mais de 2 anos" / "há mais de 1 ano" are counted from the day the work for
  the cooperative began to the day of the admission, from date to date (DL 47344/1966 [anexo] art.
  279 c)): from the day after the one on which the years end.

## Findings
* `artisan_less_protected_than_non_artisan` (depends on the reading): DL 303/1981 art. 6 n.º 2
  protects from refusal those who work «há mais de 2 anos ao serviço da cooperativa»; by n.º 3, «A
  admissão também não poderá ser recusada às pessoas que, embora não sendo artesãos, em regime de
  contrato de trabalho, desenvolvam há mais de 1 ano a sua actividade ao serviço da cooperativa». If
  n.º 3 is only for those who are not artisans, an artisan employed for more than one year and not
  more than two can still be
  refused on the n.º 1 grounds while a non-artisan with the same service cannot: the cooperative's
  own trade gets the weaker protection. If «embora» is concessive and extends the protection of
  n.º 3 to those who are not artisans, without taking it from those who are, nobody is worse off and
  the defect disappears. No paragraph says which. `refusalAllowed` encodes the first reading.

## Notes (not findings)
* DLR 11/2016/M art. 18: the vogais listed in n.º 2 (2 + 1, 3, 4) add up to the ten of n.º 1 (`council_vogais_ten`).
* DLR 11/2020/M art. 7 n.º 1 frames the team between 3 and 7 members, but its own list always gives at least 4
  (`team_size_bounds`): the minimum of 3 (from DL 54/2018, not read) is never reached; harmless.
* DLR 11/2016/M: the coordinator's +20 % is twice the director's +10 % (`coordinator_supplement_double_director`);
  the director requires 5 years' exercise, the coordinator 5 years only in the «assistente graduado» branch.
* DL 287/1984 Base XIX: a 1-day delay costs 120 € (below the n.º 1 minimum of 3 000 €) and from the 113th day the
  accumulated delay fine exceeds the n.º 1 maximum of 300 000 € (`delay_fine_outside_general_frame`). Read as lex
  specialis, not a conflict. Base XIX n.º 3 updates the n.º 1 bounds only.
* DL 287/1984 Base XI n.º 6 a): fees paid «no mês anterior àquele a que disser respeito, no prazo de 30 dias a contar
  da data da respetiva fatura» — only the 30-day term from the invoice is encoded. Base XIV n.º 2 (400 000 TEU)
  advances redemption only if the threshold was first passed in 2024 or earlier (`teu_route_only_matters_before_2025`).

## Left out
* DLR 22/2008/M art. 5 n.ºs 2, 3, 5 (competences).
* DLR 11/2016/M art. 5 n.ºs 1, 2 (access, publicity of the opening hours) and 4 (portaria that
  adjusts them, an input); art. 16 n.ºs 1, 4 (competence, deputies); art. 22 n.ºs 1, 2 (functions);
  art. 24 n.º 1 the three-year term, n.º 3 (substitute) and n.ºs 4–6 (plan of activities, duties,
  deputy).
* DLR 11/2020/M art. 7 n.ºs 2–5 (designation, coordinator, working time); art. 11 n.ºs 1, 2, 4, 6
  (nature, coordinator, supplement set by portaria, regulation) and n.º 3 the term of one school
  year; art. 23 n.ºs 1, 3, 5 (reassessment, certification, context of the measures); art. 24 n.º 1
  (who makes the manual); art. 25 n.ºs 1–3 (regional team, model, self-assessment reports).
* DL 303/1981 art. 3 n.º 2 (incapacity supplied under the Código Civil); art. 6 n.º 3 the option of
  the statutes to bar these members from the governing bodies.
* DL 287/1984 Base X n.º 1 (list of deliberations subject to homologation); Base XI n.ºs 7, 8
  (interest, annual revision); Base XIV n.ºs 3, 5–7 (contracts assumed, indemnity, transfer of the
  assets); Base XIX n.ºs 3, 4, 6 (update of the bounds, competence, other sanctions).
* DL 164/1992 art. 1 n.º 2 (cumulation with DL 328-B/86 art. 23 n.º 5, not read).
-/

namespace Law.Acts.Varios.P2062

open Law

/-! ## DLR 22/2008/M — IASAÚDE, IP-RAM -/

inductive BoardRole | president | vicePresident | vogal
  deriving DecidableEq, Repr

/-- Source: DLR 22/2008/M [anexo] art. 5 n.º 1 (vigor 2020-11-17). Board: one president, one vice-president
and two vogais. -/
def iasaudeBoardSize : Nat := 1 + 1 + 2

/-- Source: DLR 22/2008/M [anexo] art. 5 n.º 4 (vigor 2020-11-17). Who substitutes the president in absences
and impediments: the vice-president, failing whom one of the vogais (`none` if nobody is available). -/
def presidentSubstitute (vpAvailable vogalAvailable : Bool) : Option BoardRole :=
  if vpAvailable then some .vicePresident
  else if vogalAvailable then some .vogal else none

/-- Source: DLR 22/2008/M [anexo] art. 13 (vigor 2020-11-17). Last day to approve the internal regulations:
180 days from the diploma's entry into force (a parameter). -/
def internalRegulationsDue (entryIntoForce : Date) : Date := entryIntoForce.addDays 180

/-! ## DLR 11/2016/M — ACES of Madeira -/

/-- Source: DLR 11/2016/M [corpo] art. 5 n.º 3 (vigor 1900-01-01). Default normal operation of a health centre
(outside the urgent-care services): 08:00–20:00 on working days; on Saturdays, for non-postponable care, until
13:00 (opening read as 08:00). `weekday`: 0 = Monday … 6 = Sunday; `minute` since midnight. -/
def healthCentreOpen (weekday : Nat) (holiday : Bool) (nonPostponable : Bool) (minute : Nat) : Bool :=
  if weekday ≤ 4 && !holiday then 8 * 60 ≤ minute && minute < 20 * 60
  else if weekday = 5 && nonPostponable then 8 * 60 ≤ minute && minute < 13 * 60
  else false

inductive MedCategory | assistente | assistenteGraduado | assistenteGraduadoSenior
  deriving DecidableEq, Repr

/-- Source: DLR 11/2016/M [corpo] art. 16 n.º 2 (vigor 2016-05-21). Eligibility for Coordenador Geral: specialist
in medicina geral e familiar, «assistente graduado sénior», or «assistente graduado» with at least 5 years. -/
def coordinatorEligible (isMGF : Bool) (cat : MedCategory) (yearsEffective : Nat) : Bool :=
  isMGF && (cat == .assistenteGraduadoSenior || (cat == .assistenteGraduado && 5 ≤ yearsEffective))

/-- Source: DLR 11/2016/M [corpo] art. 16 n.º 2 (vigor 2016-05-21). Commission of service of three years. -/
def coordinatorTermYears : Nat := 3

/-- Source: DLR 11/2016/M [corpo] art. 16 n.º 3 (vigor 2016-05-21). Supplement of 20 % on the monthly gross pay. -/
def coordinatorSupplement : Rate := 20000

/-- Source: DLR 11/2016/M [corpo] art. 16 n.º 5 (vigor 2016-05-21). The coordinator's substitute must be a vogal
of the council who is an MGF specialist. -/
def coordinatorSubstituteEligible (isCouncilVogal isMGF : Bool) : Bool := isCouncilVogal && isMGF

/-- Source: DLR 11/2016/M [corpo] art. 18 n.º 2 (vigor 2016-05-21). Vogais by alínea: a) two MGF doctors and one
dentist, b) three nurses, c) four health technicians. -/
def councilVogais : List Nat := [2 + 1, 3, 4]

/-- Source: DLR 11/2016/M [corpo] art. 18 n.º 1 (vigor 2016-05-21). The council: the Coordenador Geral (chair)
and ten vogais. -/
def councilSize : Nat := 1 + 10

/-- Source: DLR 11/2016/M [corpo] art. 18 n.º 3 (vigor 2016-05-21). A vogal's commission is in force while within
its 3 years and while the coordinator who proposed it is still in office. -/
def vogalCommissionInForce (yearsElapsed : Nat) (coordinatorInOffice : Bool) : Bool :=
  yearsElapsed < 3 && coordinatorInOffice

/-- Source: DLR 11/2016/M [corpo] art. 22 n.º 4 (vigor 2016-05-21). Head of the management-support unit: +10 %.
(n.º 3: same 3-year commission ending with the coordinator's, as `vogalCommissionInForce`.) -/
def managementUnitSupplement : Rate := 10000

/-- Source: DLR 11/2016/M [corpo] art. 24 n.º 1 (vigor 2016-05-21). Eligibility for Diretor de centro de saúde:
MGF specialist with at least five years' exercise; designated for three years. -/
def directorEligible (isMGF : Bool) (yearsExercise : Nat) : Bool := isMGF && 5 ≤ yearsExercise

/-- Source: DLR 11/2016/M [corpo] art. 24 n.º 2 (vigor 2016-05-21). Director's supplement: +10 %. -/
def directorSupplement : Rate := 10000

/-- Supplemented monthly pay, exact in units of 10⁻⁵ cent (base × (100 % + supplement)). -/
def supplementedPay (base : Cents) (s : Rate) : Int := scaled base (100000 + s)

/-- Source: DLR 11/2016/M [corpo] art. 36 (vigor 2016-05-21). Regulation due within 60 days (trigger is a
parameter: the article gives none). -/
def acesRegulationDue (trigger : Date) : Date := trigger.addDays 60

theorem council_vogais_ten : councilVogais.foldl (· + ·) 0 + 1 = councilSize := by decide

theorem coordinator_supplement_double_director : coordinatorSupplement = 2 * directorSupplement := by decide

/-- A senior graduated assistant with less than five years can be coordinator but not director. -/
theorem coordinator_without_five_years :
    coordinatorEligible true .assistenteGraduadoSenior 0 = true ∧ directorEligible true 0 = false := by decide

theorem supplemented_pay_mono (b₁ b₂ : Cents) (h : b₁ ≤ b₂) :
    supplementedPay b₁ coordinatorSupplement ≤ supplementedPay b₂ coordinatorSupplement := by
  unfold supplementedPay scaled coordinatorSupplement; unfold Cents at *; omega

theorem saturday_closes_at_13 :
    healthCentreOpen 5 false true (13 * 60) = false ∧ healthCentreOpen 5 false true (12 * 60 + 59) = true ∧
    healthCentreOpen 5 false false (10 * 60) = false := by decide

/-! ## DLR 11/2020/M — inclusive education in Madeira -/

/-- Which council supplies the coordinators of alínea c). -/
inductive CouncilKind | escolar | pedagogico
  deriving DecidableEq, Repr

/-- Source: DLR 11/2020/M [decreto] art. 7 n.º 1 (vigor 1900-01-01). A composition is lawful if alínea c) has 1–3
members of the conselho escolar or 1–4 of the conselho pedagógico (alíneas a), b), d): one each). -/
def teamCompositionValid (k : CouncilKind) (n : Nat) : Bool :=
  match k with
  | .escolar => 1 ≤ n && n ≤ 3
  | .pedagogico => 1 ≤ n && n ≤ 4

/-- Source: DLR 11/2020/M [decreto] art. 7 n.º 1 (vigor 1900-01-01). Number of permanent members. -/
def teamSize (n : Nat) : Nat := 1 + 1 + n + 1

theorem team_size_bounds (k : CouncilKind) (n : Nat) (h : teamCompositionValid k n = true) :
    4 ≤ teamSize n ∧ teamSize n ≤ 7 := by
  cases k <;> simp [teamCompositionValid] at h <;> unfold teamSize <;> omega

/-- Source: DLR 11/2020/M [decreto] art. 11 n.º 3 (vigor 1900-01-01). Cessation by the Diretor Regional is valid
only with notice given at least 60 days before it takes effect. -/
def creeCessationByDirectorValid (notice effect : Date) : Bool := decide (notice.addDays 60 ≤ effect)

/-- Source: DLR 11/2020/M [decreto] art. 11 n.º 3 (vigor 1900-01-01). A coordinator's request to cease must be
filed between 1 and 15 July. -/
def creeRequestTimely (filed : Date) : Bool := filed.m == 7 && 1 ≤ filed.d && filed.d ≤ 15

/-- Source: DLR 11/2020/M [decreto] art. 11 n.º 5 (vigor 1900-01-01). At most 7 CREE. -/
def creeWithinCap (count : Nat) : Bool := count ≤ 7

/-- Source: DLR 11/2020/M [decreto] art. 23 n.º 4 (vigor 1900-01-01). A transition student gets a plano individual
de transição if they reach the compulsory-schooling age limit within the three years after entry into force. -/
def pitRequired (entryIntoForce reachesAgeLimit : Date) : Bool :=
  decide (entryIntoForce < reachesAgeLimit) &&
  decide (reachesAgeLimit ≤ ⟨entryIntoForce.y + 3, entryIntoForce.m, entryIntoForce.d⟩)

/-- Source: DLR 11/2020/M [decreto] art. 23 n.º 2 (vigor 1900-01-01). An individual educational programme is
required whenever the report provides for significant curricular adaptations; n.º 6: report and programme must
be done before the school year in which the decree takes effect starts. -/
def transitionCompliant (significantAdaptations hasPEI : Bool) (doneOn schoolYearStart : Date) : Bool :=
  (!significantAdaptations || hasPEI) && decide (doneOn < schoolYearStart)

/-- Source: DLR 11/2020/M [decreto] art. 24 n.º 2 (vigor 1900-01-01). Manual of inclusive practice due 30 days
after entry into force. -/
def manualDue (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: DLR 11/2020/M [decreto] art. 25 n.º 4 (vigor 1900-01-01). Year `k` of the six-year monitoring period
is an interim-evaluation year when it is a multiple of two. -/
def interimEvaluationYear (k : Nat) : Bool := 0 < k && k ≤ 6 && k % 2 == 0

theorem three_interim_evaluations :
    ((List.range 10).filter interimEvaluationYear) = [2, 4, 6] := by decide

/-! ## DL 303/1981 — craft cooperatives -/

/-- Source: DL 303/1981 [corpo] art. 3 n.º 1 (vigor 1900-01-01). A minor can be a member of a first-degree craft
cooperative from 14 years of age. -/
def minorMayJoin (age : Nat) (firstDegree : Bool) : Bool := firstDegree && 14 ≤ age

/-- Source: DL 303/1981 [corpo] art. 4 (vigor 1900-01-01). Minimum capital entry: the equivalent of 3 titles. -/
def minEntryOk (entry titleValue : Cents) : Bool := decide (3 * titleValue ≤ entry)

/-- Facts about an applicant to a craft cooperative. -/
structure Applicant where
  patentInaptitude : Bool      -- n.º 1, first ground
  activityNotNeeded : Bool     -- n.º 1, second ground
  employee : Bool              -- works for the cooperative under an employment contract
  employedSince : Date         -- the day the work for the cooperative began
  admission : Date             -- the day of the admission decision
  artisan : Bool

/-- Source: DL 303/1981 [corpo] art. 6 (vigor 1981-12-10). Admission may be refused only on the n.º 1 grounds,
never for an employee of more than 2 years (n.º 2), nor for a non-artisan employee of more than 1 year (n.º 3). -/
def refusalAllowed (a : Applicant) : Bool :=
  (a.patentInaptitude || a.activityNotNeeded) &&
  !(a.employee && decide (Law.Prazos.addMonths a.employedSince 24 < a.admission)) &&
  !(a.employee && !a.artisan && decide (Law.Prazos.addMonths a.employedSince 12 < a.admission))

/-- Finding (depends on the reading): after more than one year of service and up to the last day of
the second, an artisan can be refused and a non-artisan cannot. There is no defect if «embora não
sendo artesãos» extends the protection of n.º 3 without taking it from the artisans. -/
theorem artisan_less_protected_than_non_artisan (since admission : Date)
    (h1 : Law.Prazos.addMonths since 12 < admission)
    (h2 : ¬ Law.Prazos.addMonths since 24 < admission) :
    refusalAllowed ⟨true, false, true, since, admission, true⟩ = true ∧
    refusalAllowed ⟨true, false, true, since, admission, false⟩ = false := by
  simp [refusalAllowed, h1, h2]

/-- Employed since 10 January 2024: an artisan is protected from 11 January 2026 on. -/
example : [10, 11].map (fun d => refusalAllowed
    ⟨true, false, true, ⟨2024, 1, 10⟩, ⟨2026, 1, d⟩, true⟩) = [true, false] := by decide

/-! ## DL 287/1984 — Lisbon container terminal concession -/

/-- Source: DL 287/1984 [anexo] art. Base X n.º 2 (vigor 1900-01-01). A deliberation subject to homologation is
approved if the AGPL homologates it, or tacitly if it has not pronounced itself 30 days after registration
(`decision`: `some true` homologated, `some false` refused, `none` silence). -/
def deliberationApproved (registration today : Date) (decision : Option Bool) : Bool :=
  match decision with
  | some b => b
  | none => decide (registration.addDays 30 < today)

/-- Ten-thousandths of a euro. -/
abbrev E4 := Int

/-- Source: DL 287/1984 [anexo] art. Base XI n.º 1 (vigor 2021-12-17). Monthly fees at 2018 values, per m² or per
linear metre: covered area 8,5781, yard 3,0455, terrapleno 0,5095, berth line 60,54, dock quay 30,27 €. -/
def monthlyFeeCoveredM2 : E4 := 85781
def monthlyFeeYardM2 : E4 := 30455
def monthlyFeeTerraplenoM2 : E4 := 5095
def monthlyFeeBerthM : E4 := 605400
def monthlyFeeDockM : E4 := 302700

inductive Movement | fullContainer | emptyContainer | transhipment | roRoVehicle
  deriving DecidableEq, Repr

/-- Source: DL 287/1984 [anexo] art. Base XI n.º 2 (vigor 2021-12-17). Per-movement fee at 2018 values by crane:
full 7,7427, empty 3,8959, transhipment 1,9863 €; n.º 4: a Ro-ro/Con-ro vehicle pays as a full container. -/
def craneFee : Movement → E4
  | .fullContainer => 77427
  | .emptyContainer => 38959
  | .transhipment => 19863
  | .roRoVehicle => 77427

/-- Source: DL 287/1984 [anexo] art. Base XI n.º 3 (vigor 2021-12-17). Without port cranes the fee is reduced by
25 % (exact, in units of 10⁻⁶ €: fee × 100). -/
def movementFee (m : Movement) (byPortCrane : Bool) : Int :=
  if byPortCrane then craneFee m * 100 else craneFee m * 75

/-- Source: DL 287/1984 [anexo] art. Base XI n.º 2 d) (vigor 2021-12-17). General cargo: 0,5623 € per tonne. -/
def generalCargoFee (tonnes : Nat) : E4 := 5623 * tonnes

/-- Source: DL 287/1984 [anexo] art. Base XI n.º 6 (vigor 2021-12-17). Fees are paid within 30 days of the
invoice (n.º 2 fees are invoiced right after the movement). -/
def feeDue (invoice : Date) : Date := invoice.addDays 30

theorem no_crane_cheaper (m : Movement) : movementFee m false < movementFee m true := by
  cases m <;> decide

/-- Source: DL 287/1984 [anexo] art. Base XII n.º 1 (vigor 2021-12-17). The concession is in force until
2038-12-31. -/
def concessionEnd : Date := ⟨2038, 12, 31⟩

def concessionInForce (t : Date) : Bool := decide (t ≤ concessionEnd)

/-- Source: DL 287/1984 [anexo] art. Base XIV n.ºs 1, 2 (vigor 2021-12-17). APL may redeem on date `t` for public
interest with at least one year's notice, from 2025-05-05, or from the calendar year after the first year above
400 000 TEU (`firstYearOver400k`). -/
def redemptionAllowed (publicInterest : Bool) (notice t : Date) (firstYearOver400k : Option Nat) : Bool :=
  publicInterest &&
  decide (⟨notice.y + 1, notice.m, notice.d⟩ ≤ t) &&
  (decide (⟨2025, 5, 5⟩ ≤ t) || match firstYearOver400k with
    | some y => decide (y + 1 ≤ t.y)
    | none => false)

/-- Source: DL 287/1984 [anexo] art. Base XIV n.º 4 (vigor 2021-12-17). An obligation assumed after the notice binds
APL only with its prior express authorisation. -/
def bindsAPL (assumedAfterNotice priorAuthorisation : Bool) : Bool := !assumedAfterNotice || priorAuthorisation

theorem teu_route_only_matters_before_2025 (pi : Bool) (n t : Date) (y : Nat) (hy : 2024 < y) :
    redemptionAllowed pi n t (some y) = redemptionAllowed pi n t none := by
  unfold redemptionAllowed
  by_cases h : (⟨2025, 5, 5⟩ : Date) ≤ t
  · simp [h]
  · have : ¬ (y + 1 ≤ t.y) := by
      intro h'; apply h; show 2025 * 10000 + 5 * 100 + 5 ≤ t.y * 10000 + t.m * 100 + t.d; omega
    simp [h, this]

/-- Source: DL 287/1984 [anexo] art. Base XVIII n.º 1 (vigor 2021-12-17). Bank guarantee of 3 500 000 €. -/
def baseGuarantee : Cents := 350000000

/-- Source: DL 287/1984 [anexo] art. Base XVIII n.º 3 (vigor 2021-12-17). Triennial update in proportion to the
increase of the Base XI fees (`feesOld`, `feesNew` in any common unit); exact rational value as numerator over
`feesOld`. -/
def updatedGuaranteeNum (guarantee : Cents) (feesNew : Int) : Int := guarantee * feesNew

/-- Source: DL 287/1984 [anexo] art. Base XIX n.º 1 (vigor 2021-12-17). General frame of a contractual fine:
3 000 € to 300 000 € (bounds updated yearly by n.º 3). -/
def fineWithinFrame (fine : Cents) : Bool := 300000 ≤ fine && fine ≤ 30000000

/-- Source: DL 287/1984 [anexo] art. Base XIX n.º 2 (vigor 2021-12-17). Fine for the `k`-th day of delay (k ≥ 1):
120 € (days 1–5), 600 € (days 6–15), 3 000 € (day 16 on). -/
def dailyDelayFine (k : Nat) : Cents :=
  if k ≤ 5 then 12000 else if k ≤ 15 then 60000 else 300000

/-- Accumulated delay fine for `n` days, before the cap. -/
def delayFineUncapped : Nat → Cents
  | 0 => 0
  | n + 1 => delayFineUncapped n + dailyDelayFine (n + 1)

/-- Source: DL 287/1984 [anexo] art. Base XIX n.º 2 (vigor 2021-12-17). Accumulated delay fine, capped at the
guarantee in force at the date the fine is applied. -/
def delayFine (n : Nat) (guaranteeAtApplication : Cents) : Cents :=
  min (delayFineUncapped n) guaranteeAtApplication

/-- Source: DL 287/1984 [anexo] art. Base XIX n.º 5 (vigor 2021-12-17). APL may draw on the caution if the fine
is not paid within 30 days of notification. -/
def mayUseCaution (notified today : Date) (paid : Bool) : Bool := !paid && decide (notified.addDays 30 < today)

theorem delay_fine_closed_form (n : Nat) :
    delayFineUncapped n =
      if n ≤ 5 then 12000 * (n : Int) else if n ≤ 15 then 60000 + 60000 * ((n : Int) - 5)
      else 660000 + 300000 * ((n : Int) - 15) := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [delayFineUncapped, ih, dailyDelayFine]
    repeat' split
    all_goals (simp only [Cents] at *; push_cast; omega)

theorem delay_fine_outside_general_frame :
    fineWithinFrame (delayFineUncapped 1) = false ∧
    fineWithinFrame (delayFineUncapped 112) = true ∧
    fineWithinFrame (delayFineUncapped 113) = false := by
  refine ⟨by decide, ?_, ?_⟩ <;> rw [delay_fine_closed_form] <;> decide

/-- With the unupdated guarantee the cap is reached on day 1 180. -/
theorem delay_cap_reached :
    delayFineUncapped 1179 < baseGuarantee ∧ baseGuarantee ≤ delayFineUncapped 1180 := by
  constructor <;> rw [delay_fine_closed_form] <;> decide

/-! ## DL 381-F/1985 and DL 164/1992 -/

/-- Source: DL 381-F/1985 [corpo] art. 2 (vigor 1900-01-01). In primary schools with fewer than three rooms,
cleaning by hired staff up to one hour per day per room: maximum minutes per day (`none` if not covered). -/
def cleaningMinutesCap (rooms : Nat) : Option Nat := if rooms < 3 then some (60 * rooms) else none

inductive CJBAct | acquisitionOrMortgage | guaranteeDeed
  deriving DecidableEq, Repr

/-- Source: DL 164/1992 [corpo] art. 1 n.ºs 1, 3 (vigor 1992-08-31). Emolument payable (in units of 10⁻² cent) for
acts under crédito jovem bonificado: the guarantee deed is exempt; deeds and registrations of acquisition and
mortgage pay 75 % of the legal amount. -/
def cjbEmolument (act : CJBAct) (legalAmount : Cents) : Int :=
  match act with
  | .acquisitionOrMortgage => legalAmount * 75
  | .guaranteeDeed => 0

end Law.Acts.Varios.P2062
