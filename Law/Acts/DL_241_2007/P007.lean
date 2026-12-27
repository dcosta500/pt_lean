import Law.Prazos.Auxiliares

/-!
# Regime jurídico dos bombeiros portugueses (DL 241/2007), part 7: benefits, social insurance, absences, careers,
# command structure, discipline

## Articles formalized
6 (education benefits), 6-B (other benefits), 10 (pension bonus), 13 (voluntary social insurance: eligibility),
14 (application file), 15 (decision period), 16 (start, cessation and restart of the insurance), 26 (absences from
work), 27 (licences), 32 (command structure), 33 (arbitration commissions), 34 (career of oficial bombeiro),
35 (career of bombeiro voluntário), 35-A (career of bombeiro especialista), 35-B (readmission), 38 (penalties),
41 (disciplinary appeals), 49 (deadline for regulations).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`).
* The act has no general rule on how to count. Art. 32 says «contados de forma contínua» (n.º 4) and
  «prazo contínuo» (n.º 7) when it wants consecutive days.
  - Art. 15 n.º 1 is a step of an administrative procedure: 30 working days (CPA, art. 87 c)). The
    other reading, consecutive days, ends on 1 April and not on 14 April for a file of 2 March 2026.
  - Art. 41 n.º 2: the 15 and 60 days are read as working days, because art. 37 n.º 2 applies the
    disciplinary statute of public workers in the alternative and the text does not say «contínuo».
    The other reading, consecutive days, takes the council as the body of a private association: 17
    March and 1 May, instead of 23 March and 27 May, from 2 March 2026.
  - Art. 33 n.º 3: the 60 days are read as consecutive, like the appeal of art. 32 n.º 7, since the
    commission is not a body of the Administration. The other reading, working days, gives 30 June
    and not 1 June for an appeal received on 1 April 2026.
  - The other periods for an act are consecutive. An end on a Sunday or holiday passes to the next
    working day (Código Civil, arts. 279 e) and 296): «contínuo» says that every day counts, not
    that the end stays where it falls. Regional and municipal holidays are not in the calendar.
  - «Oito dias» (art. 16 n.º 4) and «15 dias» (art. 32 n.º 7) are counted to the letter. In the
    other reading they are one and two weeks (Código Civil, art. 279 d)), a day less.
* Art. 16 n.º 7: «decorridos seis meses» is met on the day that completes them. In the other reading
  the request waits for the day after.
* Art. 35-B n.º 4: the absence runs from the resignation to the request, with the two dates, so
  three years and some days are already more than three years.
* Art. 6: the DB notes say the version shown (Lei 39/2026) "entram em vigor com a Lei do Orçamento do Estado de 2027";
  it is formalized as shown. n.º 8 lists public network and social-sector network with a cooperation agreement (100 %)
  and private network (50 %). A social-sector establishment without an agreement is read as falling in the private
  network (50 %); this is a reading, stated in `reimb8Rate`.
* Art. 6 n.º 2: "até cinco exames … com um limite máximo de dois por disciplina" is a list of extra exams per
  discipline in one school year.
* Art. 10 n.º 2: service and bonus are counted in months; the bonus is kept exact in units of 10⁻⁵ month
  (25 % of m months = m·25000 units). n.º 3: the contributions are split "em partes iguais"; each half is kept exact.
* Art. 13 a) "Ter mais de 18 anos" is a `Bool` input `over18` (older than 18 on the reference date).
* Art. 26 n.º 1: "em média, três dias por mês" gives no reference period; it is a parameter `months`, and
  `absences_bunching` shows that over a 12-month window all 36 days may fall in one month.
* Art. 32 n.º 1: a) asks for five years «de atividade nos quadros do corpo de bombeiros» and b) only
  for five years «de atividade», so they are two fields (`yearsInCorps`, `yearsActive`).
* Art. 32 n.º 1 b): the 12.º ano and the five years are read as asked of both groups that may
  replace an oficial, and the proposal of the commander also for a person of recognised merit
  (c)). In the other readings they concern only the last group, and c) needs no proposal.
* Art. 34 n.º 9 / 35 n.º 8: "três anos … com classificação de Muito bom ou cinco anos … com classificação de Bom" is
  encoded under two readings: strict (only years rated Bom count for the five) and inclusive (years rated Muito bom
  count as at least Bom). `promotion_readings` gives the case where they differ (2 MB + 3 Bom). Not a finding: the
  inclusive reading is the natural one, the other is noted.
* Art. 41 n.º 3 refers to "decisões aplicadas nos termos do n.º 3 do artigo anterior"; art. 40 n.º 3 (read from the DB)
  is "(Revogado)". The optional appeal therefore has no object; dead but harmless, noted only. n.º 1 is revoked.
* Art. 49: the 180 days run from publication (DR of 2007-06-21, as shown in the DB header); the deadline is long spent
  (`regulation_deadline`), encoded for completeness.
* Art. 6 n.º 4 and n.º 9 are "[Revogado.]".

## Findings
* Art. 6 n.º 10: «O montante máximo a conceder, para pagamento dos benefícios referidos no n.º 7, é
  o equivalente a 50 % do valor referido no número anterior.» Only the reference to a revoked number
  is claimed: n.º 9 is «[Revogado.]», and n.º 8 has only percentages, so the maximum has no written
  base. That the n.º 7 refund has no limit is not claimed: n.º 10 still sets a «montante máximo»,
  and the reference can be read to the value that n.º 9 had before it was revoked; with any base,
  the refund is at most half of it (`n7_capped_if_base`). `n7Refund_n9Base_eq_paid` only shows that
  the base is missing. The DB says that Lei 39/2026 amended the article, in force with the budget
  law for 2027; it does not have that act.
* Art. 35-B n.º 4: depends on the reading. a) is for «mais de três anos de ausência», b) for «menos
  de três anos de ausência».
  - The two alíneas are the whole list and exactly three years is a case of its own: it is in
    neither, and needs neither the knowledge test nor the three-month stage. It is only the day of
    the third anniversary (`readmission_gap_three_years`).
  - The two alíneas cover every absence, and the exact case goes with one of them: the three years
    end only at the end of the day (Código Civil art. 279 c)), so on that day the absence is not yet
    above three years, and b) applies. No defect. No theorem encodes this reading.

## Left out
Art. 6 n.º 1 a)–b), n.º 6 a) and e) (excused absences, rescheduled tests, priority in admission and recovery
subsidies: no amount or decidable condition beyond the facts themselves), 6-B n.º 1 c) (same conditions as public
workers), 6 n.ºs 11–12, 26 n.º 7, 34 n.ºs 2, 3, 12, 35 n.ºs 5, 11, 35-A n.ºs 2, 4, 13
(competence and regulations), 27 n.º 5 and 32 n.º 11 (references to other legislation), 6-B n.º 3 (no rule).
Art. 32 n.ºs 5 and 6 (carta de missão, and its breach as a ground not to renew) and n.º 10 (return
to the active quadro, or passage to the reserve or honour one, instead of the integration).
-/

namespace Law.Acts.DL_241_2007.P007

open Law
open Law.Prazos (addMonths calendario dentroDeDiasUteis fimDoPrazo passaFim)

/-! ## Art. 6 — education benefits -/

/-- Source: DL 241/2007 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Extra exams requested in one school year, given as
a list of counts per discipline: at most five in total and at most two per discipline. -/
def extraExamsOk (perDiscipline : List Nat) : Bool :=
  perDiscipline.foldr (· + ·) 0 ≤ 5 && perDiscipline.all (· ≤ 2)

/-- Using all five extra exams needs at least three disciplines. -/
theorem five_exams_need_three_disciplines (a b : Nat) : extraExamsOk [a, b] = true → a + b ≤ 4 := by
  simp [extraExamsOk, List.foldr]; omega

example : extraExamsOk [2, 2, 1] = true := by decide

/-- Firefighter categories relevant to art. 6 n.º 3 and 6 n.º 7/8. -/
inductive Quadro | comando | ativo | reserva | honra
  deriving DecidableEq, Repr

/-- Source: DL 241/2007 [corpo] art. 6 n.ºs 3 e 5 (vigor 1900-01-01). Refund of tuition and enrolment fees for
secondary or higher education: the firefighter is in the command structure or the active quadro (careers of oficial
bombeiro or bombeiro), has not had the benefit for the same degree, passed the previous year unless starting the
course, and, for a higher-education establishment abroad, the course is recognised. -/
def selfRefundEligible (q : Quadro) (sameDegreeBefore passedPrev startOfCourse abroad recognised : Bool) : Bool :=
  (q == .comando || q == .ativo) && !sameDegreeBefore && (passedPrev || startOfCourse) && (!abroad || recognised)

/-- Source: DL 241/2007 [corpo] art. 6 n.º 6 c) (vigor 1900-01-01). Descendants of a firefighter who died, was injured
in service or acquired a permanent illness or invalidity in service: refund of tuition and enrolment fees for
secondary or higher education, on proof of the parent's status and of passing the previous year, unless starting the
course. -/
def descendantVictimRefund (parentQualifies parentStatusProved passedPrev startOfCourse : Bool) : Bool :=
  parentQualifies && parentStatusProved && (passedPrev || startOfCourse)

/-- Source: DL 241/2007 [corpo] art. 6 n.º 6 b) (vigor 1900-01-01). Subsidy equal to the pre-school enrolment fee,
public or private network. -/
def preschoolSubsidy (parentQualifies : Bool) (enrolmentFee : Cents) : Cents :=
  if parentQualifies then enrolmentFee else 0

/-- Source: DL 241/2007 [corpo] art. 6 n.º 6 d) (vigor 1900-01-01). Preference for study grants requires passing the
previous year, unless starting the course. -/
def studyGrantPreference (parentQualifies passedPrev startOfCourse : Bool) : Bool :=
  parentQualifies && (passedPrev || startOfCourse)

/-- Source: DL 241/2007 [corpo] art. 6 n.º 7 (vigor 1900-01-01). First-degree descendants of volunteer firefighters
of the command or active quadros with at least seven years of effective service: refund of higher-education tuition
and enrolment fee, if they passed the previous year, unless starting the course. -/
def n7Eligible (q : Quadro) (yearsService : Nat) (firstDegree passedPrev startOfCourse : Bool) : Bool :=
  (q == .comando || q == .ativo) && 7 ≤ yearsService && firstDegree && (passedPrev || startOfCourse)

/-- Source: DL 241/2007 [corpo] art. 6 n.º 10 (vigor 1900-01-01). Ceiling of the n.º 7 refund: 50 %
of "o valor referido no número anterior". n.º 9 is "[Revogado.]", so the base is `none`: it is
missing in the text, not zero nor unlimited. -/
def n9Base : Option Cents := none

/-- Source: DL 241/2007 [corpo] art. 6 n.ºs 7 e 10 (vigor 1900-01-01). Refund under n.º 7, capped at 50 % of the base
when there is one (exact: the cap is `base * 50000` in 10⁻⁵ cent, compared with `paid * 100000`). Result in 10⁻⁵ cent. -/
def n7Refund (base : Option Cents) (eligible : Bool) (paid : Cents) : Int :=
  if !eligible then 0 else
  match base with
  | none => paid * 100000
  | some b => min (paid * 100000) (b * 50000)

/-- Finding (reference to a revoked number only): with n.º 9 revoked, the ceiling of n.º 10 has no
written base, and this function applies none. That the refund has no limit is not claimed. -/
theorem n7Refund_n9Base_eq_paid (paid : Cents) : n7Refund n9Base true paid = paid * 100000 := rfl

/-- With any base for n.º 10, the refund is at most half of it. -/
theorem n7_capped_if_base (b paid : Cents) : n7Refund (some b) true paid ≤ b * 50000 := by
  simp [n7Refund]; omega

/-- Networks of crèches and pre-school establishments in art. 6 n.º 8. -/
inductive Rede | publica | socialComAcordo | socialSemAcordo | privada
  deriving DecidableEq, Repr

/-- Source: DL 241/2007 [corpo] art. 6 n.º 8 (vigor 1900-01-01). Refund rate (milli-percent) of nursery, crèche and
pre-school expenses for first-degree descendants of volunteer firefighters of the command or active quadros: 100 %
in the public network and social network with cooperation agreement, 50 % in the private network (social sector
without agreement read as private). -/
def reimb8Rate : Rede → Rate
  | .publica | .socialComAcordo => 100000
  | .socialSemAcordo | .privada => 50000

/-- Source: DL 241/2007 [corpo] art. 6 n.º 8 (vigor 1900-01-01). Refund, exact in 10⁻⁵ cent. -/
def reimb8 (q : Quadro) (firstDegree : Bool) (r : Rede) (expense : Cents) : Int :=
  if (q == .comando || q == .ativo) && firstDegree then scaled expense (reimb8Rate r) else 0

theorem reimb8_private_half (e : Cents) :
    2 * reimb8 .ativo true .privada e = reimb8 .ativo true .publica e := by
  simp [reimb8, reimb8Rate, scaled]; omega

/-! ## Art. 6-B — other benefits -/

/-- Source: DL 241/2007 [corpo] art. 6-B n.º 1 a) e b) (vigor 2019-05-17). A volunteer pays half
of the Inatel annual fee and of the fees and emoluments of bodies under the minister for internal
administration (exact, in 10⁻⁵ cent). -/
def halfFee (volunteer : Bool) (fee : Cents) : Int :=
  scaled fee (if volunteer then 50000 else 100000)

/-- Source: DL 241/2007 [corpo] art. 6-B n.º 1 d) (vigor 2019-05-17). Free entry to national museums and monuments
of the DGPC. -/
def museumPrice (volunteer : Bool) (price : Cents) : Cents := if volunteer then 0 else price

/-- Source: DL 241/2007 [corpo] art. 6-B n.º 2 (vigor 2019-05-17). A benefit granted by another instrument stays,
unless it has identical nature and purpose to one in this decree-law (judgment input). -/
def otherBenefitKept (identicalNatureAndPurpose : Bool) : Bool := !identicalNatureAndPurpose

/-! ## Art. 10 — pension bonus -/

/-- Source: DL 241/2007 [corpo] art. 10 n.º 1 (vigor 1900-01-01). At least 15 years (180 months) in the active or
command quadro. -/
def bonusEligible (months : Nat) : Bool := 180 ≤ months

/-- Source: DL 241/2007 [corpo] art. 10 n.ºs 1 e 2 (vigor 1900-01-01). Bonus = 25 % of the service in the active and
command quadros, at most five years (60 months); in units of 10⁻⁵ month. -/
def bonusScaled (months : Nat) : Nat :=
  if bonusEligible months then min (months * 25000) (60 * 100000) else 0

/-- Cliff at 15 years: one month less gives nothing, 15 years give 3 years 9 months. -/
theorem bonus_cliff : bonusScaled 179 = 0 ∧ bonusScaled 180 = 45 * 100000 := by decide

/-- The five-year cap binds from 20 years of service on. -/
theorem bonus_cap_iff (m : Nat) (h : 180 ≤ m) : bonusScaled m = 60 * 100000 ↔ 240 ≤ m := by
  simp [bonusScaled, bonusEligible, h]; omega

theorem bonus_mono (m m' : Nat) (h : m ≤ m') : bonusScaled m ≤ bonusScaled m' := by
  unfold bonusScaled bonusEligible
  by_cases h1 : 180 ≤ m <;> by_cases h2 : 180 ≤ m' <;> simp [h1, h2] <;> omega

/-- Source: DL 241/2007 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The contributions for the bonus are borne in equal
parts by the person and the Fundo de Proteção Social do Bombeiro (each half exact in 10⁻⁵ cent). -/
def contributionShares (total : Cents) : Int × Int := (scaled total 50000, scaled total 50000)

/-! ## Arts. 13–16 — voluntary social insurance -/

/-- Source: DL 241/2007 [corpo] art. 13 (vigor 1900-01-01). Cumulative requirements for the seguro social voluntário. -/
def ssvEligible (over18 activeInCommandOrActive : Bool) (monthsServiceLast12 : Nat)
    (mandatoryScheme unemploymentRight pensioner : Bool) : Bool :=
  over18 && activeInCommandOrActive && 12 ≤ monthsServiceLast12 &&
    !mandatoryScheme && !unemploymentRight && !pensioner

/-- Source: DL 241/2007 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The application is complete when filed by the person
with ID, ANPC declaration covering the 12 months before the application, and a sworn declaration on art. 13 d) and e). -/
def applicationComplete (byPerson idDoc : Bool) (anpcMonthsCovered : Nat) (swornDecl : Bool) : Bool :=
  byPerson && idDoc && 12 ≤ anpcMonthsCovered && swornDecl

/-- Source: DL 241/2007 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Decision within 30 working days
from the complete application. -/
def decidedInTime (completeApplication decision : Date) : Bool :=
  dentroDeDiasUteis calendario.biz completeApplication 30 decision

example : [14, 15].map (fun d => decidedInTime ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 241/2007 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Effects from the first day of the month of approval. -/
def ssvStart (approval : Date) : Date := ⟨approval.y, approval.m, 1⟩

/-- The effects of approval can go back up to the start of the month, never later than approval. -/
theorem ssvStart_le (t : Date) (h : 1 ≤ t.d) : ssvStart t ≤ t := by
  show (ssvStart t).key ≤ t.key
  simp [ssvStart, Date.key]; omega

/-- Source: DL 241/2007 [corpo] art. 16 n.ºs 2, 3 e 6 (vigor 1900-01-01). The benefit ceases when a
requirement of art. 13 stops being met or when the person asks for it, with effect from the date of
that fact; with both, from the first. -/
def ssvCessationDate (requirementLost requested : Option Date) : Option Date :=
  match requirementLost, requested with
  | some lost, some asked => some (if lost ≤ asked then lost else asked)
  | some lost, none => some lost
  | none, asked => asked

example : ssvCessationDate none none = none ∧
    ssvCessationDate none (some ⟨2026, 3, 2⟩) = some ⟨2026, 3, 2⟩ ∧
    ssvCessationDate (some ⟨2026, 2, 1⟩) (some ⟨2026, 3, 2⟩) = some ⟨2026, 2, 1⟩ := by decide

/-- Source: DL 241/2007 [corpo] art. 16 n.º 4 (vigor 1900-01-01). Duty to inform the corps, in writing, within eight
days of starting a professional activity that ends the insurance. -/
def informedInTime (start informed : Date) : Bool := decide (informed ≤ passaFim (start.addDays 8))

/-- The eighth day from 23 May 2026 is Sunday, 31 May. -/
example : [1, 2].map (fun d => informedInTime ⟨2026, 5, 23⟩ ⟨2026, 6, d⟩) = [true, false] := by
  decide +kernel

/-- Source: DL 241/2007 [corpo] art. 16 n.º 5 (vigor 1900-01-01). The owning entity communicates the reason for
cessation by the end of the month following the month of the fact. -/
def communicationDeadline (fact : Date) : Date :=
  let next := addMonths ⟨fact.y, fact.m, 1⟩ 1
  passaFim ⟨next.y, next.m, Date.daysInMonth next.y next.m⟩

/-- 31 May 2026 and 31 January 2027 are Sundays. -/
example : communicationDeadline ⟨2026, 4, 15⟩ = ⟨2026, 6, 1⟩ ∧
    communicationDeadline ⟨2026, 12, 15⟩ = ⟨2027, 2, 1⟩ ∧
    communicationDeadline ⟨2026, 1, 31⟩ = ⟨2026, 2, 28⟩ := by
  decide +kernel

/-- Source: DL 241/2007 [corpo] art. 16 n.º 7 (vigor 1900-01-01). Restart on request, if the requirements are met and
six months have passed since cessation. -/
def restartAllowed (eligible : Bool) (cessation request : Date) : Bool :=
  eligible && decide (addMonths cessation 6 ≤ request)

/-! ## Art. 26 — absences from work -/

/-- Source: DL 241/2007 [corpo] art. 26 n.ºs 1 e 5 (vigor 2012-11-26). Absences for missions of the corps (incl.
training) by volunteers of the command or active quadros are paid and justified if they do not exceed, on average,
three days per month over the reference window of `months` months. -/
def missionAbsencesOk (q : Quadro) (months days : Nat) : Bool :=
  (q == .comando || q == .ativo) && days ≤ 3 * months

/-- The average allows bunching: with a 12-month window, 36 days may fall in a single month. -/
theorem absences_bunching : missionAbsencesOk .ativo 12 36 = true ∧ missionAbsencesOk .ativo 1 36 = false := by
  decide

/-- Source: DL 241/2007 [corpo] art. 26 n.º 2 (vigor 2012-11-26). Written, reasoned communication confirmed by the
commander; in extreme urgency oral, then confirmed in writing by the commander within three days.
`confirmedOn`: the day of that written confirmation of an oral communication. -/
def communicationOk (written commanderConfirmed extremeUrgency : Bool) (communicated : Date)
    (confirmedOn : Option Date) : Bool :=
  (written && commanderConfirmed) ||
    (extremeUrgency && confirmedOn.any fun d => decide (d ≤ fimDoPrazo communicated 3))

/-- The third day from 28 May 2026 is Sunday, 31 May. -/
example : [1, 2].map (fun d =>
    communicationOk false false true ⟨2026, 5, 28⟩ (some ⟨2026, 6, d⟩)) = [true, false] := by
  decide +kernel

/-- Source: DL 241/2007 [corpo] art. 26 n.º 3 (vigor 2012-11-26). The employer may oppose only for manifest and serious
harm to the company due to exceptional and unforeseen circumstances, duly reasoned (judgment inputs). -/
def employerMayOppose (manifestSeriousHarm exceptionalUnforeseen reasoned : Bool) : Bool :=
  manifestSeriousHarm && exceptionalUnforeseen && reasoned

/-- Source: DL 241/2007 [corpo] art. 26 n.ºs 4 e 5 (vigor 2012-11-26). Absences for courses at the Escola Nacional de
Bombeiros: up to 15 days per year, justified, employer compensated for the wages. -/
def enbAbsencesOk (daysThisYear : Nat) : Bool := daysThisYear ≤ 15

/-! ## Art. 27 — licences -/

/-- Source: DL 241/2007 [corpo] art. 27 n.ºs 1 e 2 (vigor 1900-01-01). Licences for volunteers of the command and
active quadros last at most one year. `back` is the day of the return, the first one after the
licence: from 1 January 2026, at the latest 1 January 2027. -/
def licenceOk (q : Quadro) (start back : Date) : Bool :=
  (q == .comando || q == .ativo) && decide (back ≤ addMonths start 12)

/-- Who grants a licence. -/
inductive Grantor | entidadeDetentora | comandante
  deriving DecidableEq, Repr

/-- Source: DL 241/2007 [corpo] art. 27 n.º 3 (vigor 1900-01-01). The owning entity for members of the command
structure (with immediate notice to ANPC and the municipality), the commander otherwise. -/
def licenceGrantor (commandStructure : Bool) : Grantor :=
  if commandStructure then .entidadeDetentora else .comandante

/-- Source: DL 241/2007 [corpo] art. 27 n.º 4 (vigor 1900-01-01). Holiday licence of a command member: notified to
ANPC at least 15 days before, with at least one command member present during the licence. -/
def commandHolidayOk (notice start : Date) (commandMembersPresent : Nat) : Bool :=
  notice.toDays + 15 ≤ start.toDays && 1 ≤ commandMembersPresent

/-! ## Arts. 32–33 — command structure and arbitration -/

/-- Who may be designated commander (art. 32 n.ºs 1 and 3). -/
structure CommandCandidate where
  age : Nat
  /-- belongs to the career of oficial bombeiro -/
  oficial : Bool
  highestCategory : Bool
  twelfthGrade : Bool
  /-- a): years of activity in the quadros of the corps -/
  yearsInCorps : Nat
  /-- b): years of activity, those in the corps included -/
  yearsActive : Nat
  recognisedMerit : Bool
  /-- n.º 3: the physical and psychotechnical assessment was made before the designation -/
  assessed : Bool
  /-- n.º 3: approved in the training course -/
  courseApproved : Bool
  deriving DecidableEq, Repr

/-- Source: DL 241/2007 [corpo] art. 32 n.º 1 a), c) e d) e n.º 3 (vigor 2012-11-26). Commander:
aged 25 to 60, homologated by ANPC; an oficial bombeiro (preferably) or, failing that or for
reasoned grounds, a bombeiro of the highest category with the 12.º ano and at least five years in
the corps, or a person of recognised merit. Whoever is not an oficial bombeiro needs the
assessment and the course. -/
def commanderEligible (c : CommandCandidate) (fallbackJustified homologated : Bool) : Bool :=
  25 ≤ c.age && c.age ≤ 60 && homologated &&
    (c.oficial ||
      (c.assessed && c.courseApproved &&
        ((fallbackJustified && c.highestCategory && c.twelfthGrade && 5 ≤ c.yearsInCorps) ||
          c.recognisedMerit)))

/-- Source: DL 241/2007 [corpo] art. 32 n.º 1 b), c) e d) e n.º 3 (vigor 2012-11-26). The 2.º
comandante and the adjunto: as the commander, but proposed by him, and the bombeiro that replaces
an oficial may be of the highest category or any other member of the active quadro. -/
def deputyEligible (c : CommandCandidate) (inActiveQuadro proposedByCommander fallbackJustified
    homologated : Bool) : Bool :=
  25 ≤ c.age && c.age ≤ 60 && homologated && proposedByCommander &&
    (c.oficial ||
      (c.assessed && c.courseApproved &&
        ((fallbackJustified && (c.highestCategory || inActiveQuadro) && c.twelfthGrade &&
            5 ≤ c.yearsActive) ||
          c.recognisedMerit)))

/-- A bombeiro of the active quadro below the highest category, with two of the five years in the
corps, may be the deputy, on a proposal of the commander, and not the commander. -/
example : let c : CommandCandidate := ⟨40, false, false, true, 2, 5, false, true, true⟩
    deputyEligible c true true true true = true ∧ deputyEligible c true false true true = false ∧
      commanderEligible c true true = false := by
  decide

/-- Whoever may be the commander may be a deputy, if the commander proposes it. -/
theorem commander_eligible_as_deputy (c : CommandCandidate) (active justified homologated : Bool)
    (hyears : c.yearsInCorps ≤ c.yearsActive)
    (h : commanderEligible c justified homologated = true) :
    deputyEligible c active true justified homologated = true := by
  simp only [commanderEligible, deputyEligible, Bool.and_eq_true, Bool.or_eq_true] at h ⊢
  grind

/-- Recognised merit does not dispense with the assessment nor with the course. -/
example : commanderEligible ⟨40, false, false, false, 0, 0, true, false, false⟩ false true = false ∧
    commanderEligible ⟨40, false, false, false, 0, 0, true, true, true⟩ false true = true := by
  decide

/-- Source: DL 241/2007 [corpo] art. 32 n.º 2 (vigor 2012-11-26). Maximum age in the command quadro: 65. -/
def maxCommandAge : Nat := 65

/-- Source: DL 241/2007 [corpo] art. 32 n.º 4 (vigor 2012-11-26). Commission of five years. -/
def commissionYears : Nat := 5

/-- Anyone designated within the age window can serve a full first commission before the age limit. -/
theorem first_commission_fits (age : Nat) (h : age ≤ 60) : age + commissionYears ≤ maxCommandAge := by
  simp [commissionYears, maxCommandAge]; omega

/-- Source: DL 241/2007 [corpo] art. 32 n.º 4 (vigor 2012-11-26). The commission renews automatically unless the
board notifies a reasoned non-renewal at least 45 continuous days before its end. -/
def renews (nonRenewalNotice : Option Date) (reasoned : Bool) (term : Date) : Bool :=
  match nonRenewalNotice with
  | none => true
  | some n => !(reasoned && n.toDays + 45 ≤ term.toDays)

/-- A late notice (44 days before term) does not stop renewal. -/
example : renews (some ⟨2027, 1, 1⟩) true (Date.addDays ⟨2027, 1, 1⟩ 44) = true := by decide

/-- Source: DL 241/2007 [corpo] art. 32 n.º 7 (vigor 2012-11-26). Appeal to the arbitration commission within 15
continuous days of notification of non-renewal. -/
def appealInTime (notification filed : Date) : Bool :=
  decide (filed ≤ passaFim (notification.addDays 15))

/-- The fifteenth day from 16 May 2026 is Sunday, 31 May. -/
example : [1, 2].map (fun d => appealInTime ⟨2026, 5, 16⟩ ⟨2026, 6, d⟩) = [true, false] := by
  decide +kernel

/-- Ranks of the career of oficial bombeiro (art. 34 n.º 1). -/
inductive OficialRank | superior | principal | primeira | segunda | estagiario
  deriving DecidableEq, Repr

/-- Why a commander left the post (art. 32 n.ºs 8 and 9). -/
inductive CommandCessation
  /-- n.º 8: the commission was not renewed; whether the owning entity has a favourable opinion -/
  | naoRenovada (favourableOpinion : Bool)
  /-- n.º 9: at the commander's request; whether for professional or health reasons -/
  | aPedido (professionalOrHealth : Bool)
  deriving DecidableEq, Repr

/-- The condition of each number for the integration in the career of oficial bombeiro.
Source: DL 241/2007 [corpo] art. 32 n.ºs 8 e 9 (vigor 2012-11-26). -/
def integrationOpen : CommandCessation → Bool
  | .naoRenovada favourableOpinion => favourableOpinion
  | .aPedido professionalOrHealth => professionalOrHealth

/-- Source: DL 241/2007 [corpo] art. 32 n.ºs 8 e 9 (vigor 2012-11-26). Rank on integration as
supernumerary oficial bombeiro: 1.ª after one commission, principal after two, superior after three
or more. -/
def integrationRank (activeQuadro : Bool) (cause : CommandCessation) (commissions : Nat) :
    Option OficialRank :=
  if !activeQuadro || !integrationOpen cause || commissions = 0 then none
  else if commissions = 1 then some .primeira
  else if commissions = 2 then some .principal
  else some .superior

/-- Only the non-renewal asks for the opinion of the owning entity. -/
example : integrationRank true (.naoRenovada false) 1 = none ∧
    integrationRank true (.naoRenovada true) 1 = some .primeira ∧
    integrationRank true (.aPedido true) 2 = some .principal ∧
    integrationRank true (.aPedido false) 2 = none := by
  decide

/-- Source: DL 241/2007 [corpo] art. 33 n.º 1 (vigor 2012-11-26). Members of the arbitration
commission. -/
def arbitrationMembers : Nat := 3

/-- Source: DL 241/2007 [corpo] art. 33 n.º 3 (vigor 2012-11-26). Last day of the decision: 60 days
counted from the day after receipt of the appeal. -/
def arbitrationDeadline (receipt : Date) : Date := fimDoPrazo receipt 60

example : arbitrationDeadline ⟨2026, 4, 1⟩ = ⟨2026, 6, 1⟩ := by decide +kernel

/-! ## Arts. 34–35-B — careers and readmission -/

/-- Source: DL 241/2007 [corpo] art. 34 n.º 5 (vigor 2012-11-26). Trainee oficial bombeiro: suitable licenciatura,
aged 20 to 45. -/
def oficialTraineeOk (degree : Bool) (age : Nat) : Bool := degree && 20 ≤ age && age ≤ 45

/-- Source: DL 241/2007 [corpo] art. 34 n.ºs 4 e 6 (vigor 2012-11-26); art. 35 n.ºs 2 e 4 (vigor 2012-11-26). The
stage lasts at least one year; its time counts for benefits and seniority only if it lasted at most two years and was
followed by entry. `ended` is the first day after the stage. -/
def stageCounts (start ended : Date) (followedByEntry : Bool) : Bool :=
  decide (addMonths start 12 ≤ ended) && decide (ended ≤ addMonths start 24) && followedByEntry

/-- Two years and twenty days are more than two years. -/
example : stageCounts ⟨2024, 3, 1⟩ ⟨2026, 3, 1⟩ true = true ∧
    stageCounts ⟨2024, 3, 1⟩ ⟨2026, 3, 21⟩ true = false := by decide

/-- Source: DL 241/2007 [corpo] art. 34 n.º 8 (vigor 2012-11-26). Special entry: member of the command or active
quadros with a suitable licenciatura and at least three years of service, meeting the regulation's conditions. -/
def specialEntryOk (q : Quadro) (degree : Bool) (years : Nat) (regulationConditions : Bool) : Bool :=
  (q == .comando || q == .ativo) && degree && 3 ≤ years && regulationConditions

/-- Source: DL 241/2007 [corpo] art. 34 n.º 9 (vigor 2012-11-26); art. 35 n.º 8 (vigor 2012-11-26). Promotion
eligibility, strict reading: three years rated Muito bom, or five years rated Bom, in the previous category. -/
def promotionStrict (yearsMB yearsBom : Nat) : Bool := 3 ≤ yearsMB || 5 ≤ yearsBom

/-- Source: DL 241/2007 [corpo] art. 34 n.º 9 (vigor 2012-11-26); art. 35 n.º 8 (vigor 2012-11-26). Inclusive
reading: years rated Muito bom also count as years rated at least Bom. -/
def promotionInclusive (yearsMB yearsBom : Nat) : Bool := 3 ≤ yearsMB || 5 ≤ yearsMB + yearsBom

theorem promotion_readings :
    promotionStrict 2 3 = false ∧ promotionInclusive 2 3 = true ∧
    ∀ a b, promotionStrict a b = true → promotionInclusive a b = true := by
  refine ⟨by decide, by decide, ?_⟩
  intro a b h; simp [promotionStrict, promotionInclusive] at *; omega

/-- Source: DL 241/2007 [corpo] art. 34 n.º 10 (vigor 2012-11-26); art. 35 n.º 9 (vigor 2012-11-26). A competition
is valid for vacancies opened within two years, the last day included. -/
def competitionValid (competition vacancyOpened : Date) : Bool :=
  decide (vacancyOpened ≤ addMonths competition 24)

/-- Source: DL 241/2007 [corpo] art. 34 n.º 11 (vigor 2012-11-26); art. 35 n.º 10 (vigor 2012-11-26); art. 35-A
n.º 12 (vigor 2012-11-26). Age limit for staying in the careers of oficial bombeiro, bombeiro voluntário and
bombeiro especialista: 65. -/
def careerAgeLimit : Nat := 65

/-- Source: DL 241/2007 [corpo] art. 35 n.º 3 (vigor 2012-11-26). Stage for the career of bombeiro: aged 17 to 45. -/
def bombeiroTraineeOk (age : Nat) : Bool := 17 ≤ age && age ≤ 45

/-- Source: DL 241/2007 [corpo] art. 35 n.ºs 6 e 7 (vigor 2012-11-26). Entry as bombeiro de 3.ª regardless of
vacancies; if the filled posts exceed the career's global allocation, the staff plan must be changed within six
months. Returns the deadline when a change is required. -/
def staffPlanChangeDeadline (filled allocation : Nat) (entry : Date) : Option Date :=
  if allocation < filled then some (passaFim (addMonths entry 6)) else none

/-- 14 June 2026 is a Sunday. -/
example : staffPlanChangeDeadline 31 30 ⟨2025, 12, 14⟩ = some ⟨2026, 6, 15⟩ := by decide +kernel

/-- Source: DL 241/2007 [corpo] art. 35-A n.º 5 (vigor 2012-11-26). Entry into the career of bombeiro especialista:
specific qualification and age 18 to 55. -/
def especialistaEntryOk (qualified : Bool) (age : Nat) : Bool := qualified && 18 ≤ age && age ≤ 55

/-- Source: DL 241/2007 [corpo] art. 35-A n.ºs 9, 10 e 11 (vigor 2012-11-26). Specialists (musicians and fanfare
players excluded) may not exceed 30 % of the approved staff plan. -/
def especialistaQuotaOk (specialists musicians approvedPlan : Nat) : Bool :=
  100 * (specialists - musicians) ≤ 30 * approvedPlan

/-- Musicians do not count, so a band of any size fits the quota. -/
theorem quota_musicians_free (m plan : Nat) : especialistaQuotaOk m m plan = true := by
  simp [especialistaQuotaOk]

/-- Source: DL 241/2007 [corpo] art. 35-B n.º 1 (vigor 2012-11-26). Readmission of members of the active or reserve
quadro who resigned: resignation not disciplinary, vacancy in the former career and category, age under 65. -/
def readmissionOk (disciplinary vacancy : Bool) (age : Nat) : Bool := !disciplinary && vacancy && age < 65

/-- Extra requirements on readmission (art. 35-B n.º 4). -/
structure ReadmissionReqs where
  knowledgeTest : Bool
  stageMonths : Nat
  deriving DecidableEq, Repr

/-- Source: DL 241/2007 [corpo] art. 35-B n.º 4 (vigor 2012-11-26). Readmission in the former category; more than
three years of absence: knowledge test and three-month stage; less than three years: three-month
stage. The third anniversary of the resignation is in neither alínea. -/
def readmissionReqs (resigned requested : Date) : ReadmissionReqs :=
  if addMonths resigned 36 < requested then ⟨true, 3⟩
  else if requested < addMonths resigned 36 then ⟨false, 3⟩
  else ⟨false, 0⟩

/-- Finding that depends on the reading: if the two alíneas are the whole list, an absence of
exactly three years is in neither. If it goes with one of them, there is no defect. -/
theorem readmission_gap_three_years :
    readmissionReqs ⟨2023, 3, 1⟩ ⟨2026, 3, 1⟩ = ⟨false, 0⟩ ∧
    readmissionReqs ⟨2023, 3, 1⟩ ⟨2026, 2, 28⟩ = ⟨false, 3⟩ ∧
    readmissionReqs ⟨2023, 3, 1⟩ ⟨2026, 3, 2⟩ = ⟨true, 3⟩ ∧
    readmissionReqs ⟨2023, 3, 1⟩ ⟨2026, 3, 20⟩ = ⟨true, 3⟩ := by
  decide

/-! ## Arts. 38, 41 — discipline -/

inductive Penalty | advertencia | repreensao | suspensao (days : Nat) | demissao
  deriving DecidableEq, Repr

/-- Source: DL 241/2007 [corpo] art. 38 n.º 1 (vigor 2012-11-26). Suspension lasts 10 to 180 days. -/
def penaltyValid : Penalty → Bool
  | .suspensao d => 10 ≤ d && d ≤ 180
  | _ => true

/-- Source: DL 241/2007 [corpo] art. 38 n.ºs 2 e 3 (vigor 2012-11-26). Suspension and dismissal require disciplinary
proceedings; warning and written reprimand only a hearing and defence. -/
def needsProceedings : Penalty → Bool
  | .suspensao _ | .demissao => true
  | _ => false

/-- Source: DL 241/2007 [corpo] art. 38 n.º 4 (vigor 2012-11-26). Dismissal bars new entry into any corps, unless the
penalty is annulled. -/
def mayReenter (dismissed annulled : Bool) : Bool := !dismissed || annulled

/-- Source: DL 241/2007 [corpo] art. 41 n.º 2 (vigor 2012-11-26). Hierarchical appeal from the
commander's disciplinary decision (corps owned by an association) to its disciplinary council, filed
within 15 working days. -/
def disciplinaryAppealInTime (notification filed : Date) : Bool :=
  dentroDeDiasUteis calendario.biz notification 15 filed

/-- Source: DL 241/2007 [corpo] art. 41 n.º 2 (vigor 2012-11-26). The council decides within 60
working days of the appeal. -/
def councilDecidedInTime (appeal decision : Date) : Bool :=
  dentroDeDiasUteis calendario.biz appeal 60 decision

example : [23, 24].map (fun d => disciplinaryAppealInTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
      [true, false] ∧
    [27, 28].map (fun d => councilDecidedInTime ⟨2026, 3, 2⟩ ⟨2026, 5, d⟩) = [true, false] := by
  decide +kernel

/-! ## Art. 49 — regulations -/

/-- Source: DL 241/2007 [corpo] art. 49 (vigor 1900-01-01). Regulations approved within 180 days of publication
(2007-06-21). -/
def regulationDeadline : Date := fimDoPrazo ⟨2007, 6, 21⟩ 180

theorem regulation_deadline : regulationDeadline = ⟨2007, 12, 18⟩ := by decide +kernel

end Law.Acts.DL_241_2007.P007
