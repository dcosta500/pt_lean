import Law.Common
import Law.Majorias.Votes
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Varios batch 1794: DL 232/2007 (strategic environmental assessment), Lei 53/2008 (internal security), Lei 25/2006
# (toll offences), Lei 4/2007 (social security framework), DL 597/1973 (radio-electric servitudes), Lei 41/2004
# (calling-line identification exceptions)

## Articles formalized
* DL 232/2007 art. 4 (small-area plans and minor changes: assessment only if significant effects; 30-day opinion),
  art. 5 (scoping: exclusion of effects better assessed at another level; 20-day opinions; joint opinion with art. 3
  n.º 3), art. 7 (30-day consultation of entities, public consultation of at least 30 days, shorter periods only by
  joint despacho for exceptional circumstances).
* Lei 53/2008 art. 7 (annual report by 31 March on the previous year; prior consultation of the opposition), art. 12
  n.º 2 g) (two deputies elected by 2/3 of those present, more than the absolute majority in office), n.os 3-4
  (participation of the Representantes da República and the PGR), art. 23-A n.os 4-5, 8-9 (PUC-CPI: management office,
  three-year renewable commissions, PJ heads EUROPOL/INTERPOL), art. 23-B n.os 3-5 (UCFE staff and commissions), art.
  33 (48 hours to communicate, 8 days to validate, nullity, exception for prior authorisation, unusable evidence), art.
  38 (entry into force 30 days after publication on 2008-08-29).
* Lei 25/2006 art. 7 (coima frame: 5 × toll, at least 25 €, maximum double the minimum, RGIT ceiling; unknown toll;
  cumulation in the same month), art. 10 (identification of the driver, 30 working days, who is liable), art. 15 n.º 6
  (annulment of the tax execution after acquittal), art. 17 (40/35/10/15 split), art. 17-A n.os 2, 6 (special lien,
  one execution per agent, month and concessionaire), art. 19 (120 days to adapt concessions), art. 22 (entry into
  force 120 days after publication on 2006-06-30, art. 19 the next day).
* Lei 4/2007 art. 60 n.os 3-4 (five-year prescription of contributions, interruption), art. 69 (five-year
  prescription of benefits), art. 91 (2 to 4 points to the stabilisation fund until two years of pensions are covered).
* DL 597/1973 art. 10 (secondary zones: 5 kV, 1 000 m ring, obstacle height ≤ 1/10 of the distance), art. 16 n.º 1
  (hearing when within 5 000 m of urbanised areas), art. 24 (multa frames in escudos, 10-day voluntary payment, all to
  the State).
* Lei 41/2004 art. 10 n.os 1-2 (override of calling-line restriction for at most 30 days, written reasoned request,
  CNPD opinion), n.º 3 (emergency calls).

## Modelling choices and readings
* DL 232/2007: the periods of the opinions and consultations are working days (`lastDay`). The act
  has no rule of its own for counting, and the Código do Procedimento Administrativo applies:
  DL 4/2015 [anexo] art. 87 c), and before it art. 72 of the code of 1991. The minimum length of the
  public consultation (art. 7 n.º 7) is a number of working days, because it runs inside the
  procedure. The other reading: consecutive days, as the length of an effect.
* The other day periods: the trigger day is excluded (`Date.addDays`). Year periods use
  `Law.Prazos.addMonths` (12 k months, day clamped to the month length). Working-day counts (Lei
  25/2006 art. 10) and hours (Lei 53/2008 art. 33) are inputs counted by the caller.
* Judgement-laden conditions («não prejudiquem o funcionamento», «circunstâncias excepcionais», «adequado»,
  proportionality, conjuntura económica) are `Bool` inputs.
* Money in cents; escudo amounts of DL 597/1973 in centavos (1$00 = 100). Shares in milli-percent.
* Lei 25/2006 art. 7 n.º 1: the RGIT maximum is a parameter (not read here); the frame is
  [max(5 × toll, 25 €), min(2 × min, RGIT max)].
* Lei 4/2007 art. 60 n.º 4: the effect of interruption (a new full period from the interrupting act) is taken from
  CC art. 326 n.os 1-2; an interruption after the period has run has no effect.
* Lei 4/2007 art. 69: the matured benefit is claimed by an act, so the end of the five years passes
  from a Sunday or holiday (CC arts. 279 e) and 296). The other reading: a prescription is a
  duration, and its end does not pass. The five years of art. 60 n.º 3 extinguish a debt of
  contributions, and do not pass.
* Lei 53/2008 art. 12 g): reuses `Law.Majorias.Votes.qualified` (the same formula as CRP art. 163 h)).
* DL 597/1973 art. 10 I c): «em mais de um décimo da distância» compared exactly: 10 × excess ≤ distance.

## Findings
* `cumulA_inverted`, `cumulC_inverted`, `cumulB_wellformed`, `cumulB_max_eq_sum_when_above_floor`:
  depends on the reading. Lei 25/2006 art. 7 n.º 4: «o valor máximo da coima é o correspondente ao
  de uma única contraordenação, sendo o valor mínimo a que se refere o n.º 1 correspondente ao
  cúmulo das taxas de portagem».
  - If the maximum is that of an offence with a single toll while the minimum grows with the
    cumulated tolls, the minimum ends above the maximum: from 3 equal tolls of at least 5 € if the
    minimum is 5 times the sum of the tolls (`cumulA_inverted`), and from 11 if it is the plain sum
    (`cumulC_inverted`).
  - If the bundle is one offence with the summed toll, the maximum is double the minimum (n.º 1) and
    the frame is never inverted while the RGIT ceiling is at least the minimum
    (`cumulB_wellformed`). No defect, although the cap «de uma única contraordenação» then adds
    nothing beyond the 25 € floor (`cumulB_max_eq_sum_when_above_floor`).

## Notes (not findings)
* DL 232/2007 art. 4 n.º 2 gives 30 days for the opinion on whether a small-area plan has
  significant effects, while the general consultation on subjection of art. 3 n.º 3 gives 20 days
  and art. 3 n.º 4 disregards late opinions. Read as lex specialis; noted only.
* Lei 25/2006 art. 19 n.º 1: the 120-day adaptation deadline ends on the same day the law enters into force
  (`adaptation_deadline_eq_entry`), though art. 19 itself is in force from the day after publication.
* Lei 25/2006 art. 17 n.º 1 still names DGCI and InIR (bodies since restructured); n.º 4 already says AT. Harmless.
* DL 597/1973: escudo amounts are historical; formalized as stated. Art. 10 II leaves lines ≤ 5 kV unconstrained in
  the outer secondary zone, so the 1 000 m boundary is a cliff (`line_cliff_at_1000m`).

## Left out
DL 232/2007 art. 5 n.º 1, art. 7 n.os 1-2, 4-6, 8 (competence and procedure); Lei 53/2008 art. 12 n.os 1, 2 a)-f),
h)-o), 5-6 (composition by office), art. 23-A n.os 1-3, 6-7, 10-14 and art. 23-B n.os 1-2, 7-9 (functions);
Lei 25/2006 art. 15 n.º 1, art. 17 n.os 4-5, art. 17-A n.º 1 (competence of the tax administration); Lei 4/2007 art.
60 n.os 1-2; DL 597/1973 art. 16 n.º 2; Lei 41/2004 art. 10 n.os 4-6 (information duties).
-/

namespace Law.Acts.Varios.P1794

open Law
open Law.Prazos (calendario cpaEnd passaFim)

/-- Euros to cents. -/
def eur (n : Int) : Cents := n * 100

/-! ## DL 232/2007 -/

/-- The last of `n` working days after `trigger`, in the administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c) e f) (vigor 1900-01-01). -/
def lastDay (trigger : Date) (n : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false trigger.toDays n)

/-- Source: DL 232/2007 [decreto] art. 4 n.º 1 (vigor 1900-01-01). A plan of art. 3 n.º 1 a)/b) that only uses small
areas at local level or is a minor change needs assessment only if found to have significant effects; `none` means
the article does not apply (art. 3 governs). -/
def smallAreaAssessmentRequired (inArt3n1ab smallAreaOrMinorChange significantEffects : Bool) : Option Bool :=
  if inArt3n1ab && smallAreaOrMinorChange then some significantEffects else none

/-- Source: DL 232/2007 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Last day of the optional opinion
on significant effects: 30 working days after the request. -/
def smallAreaOpinionDue (requested : Date) : Date := lastDay requested 30

/-- Source: DL 232/2007 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Last day of the general
consultation on subjection: 20 working days after the request. -/
def subjectionOpinionDue (requested : Date) : Date := lastDay requested 20

/-- Source: DL 232/2007 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Effects better assessed at another level of the
system of plans are excluded from the scope. -/
def effectInScope (inSystemOfPlans betterAssessedAtOtherLevel : Bool) : Bool :=
  !(inSystemOfPlans && betterAssessedAtOtherLevel)

/-- Source: DL 232/2007 [decreto] art. 5 n.º 3-4 (vigor 1900-01-01). Scoping opinions are due 20
working days after the request. -/
def scopingOpinionDue (requested : Date) : Date := lastDay requested 20

/-- Requested on Monday, 1 March 2027, with Good Friday on the 26th: the 20 days end on Tuesday, the
30th, and the 30 days of art. 4 n.º 2 on 13 April. -/
example : scopingOpinionDue ⟨2027, 3, 1⟩ = ⟨2027, 3, 30⟩ ∧
    subjectionOpinionDue ⟨2027, 3, 1⟩ = ⟨2027, 3, 30⟩ ∧
    smallAreaOpinionDue ⟨2027, 3, 1⟩ = ⟨2027, 4, 13⟩ := by decide +kernel

/-- Source: DL 232/2007 [decreto] art. 5 n.º 5 (vigor 1900-01-01). When an art. 3 n.º 3 opinion is requested it must
also cover the scope and the reach of the information. -/
def subjectionOpinionMustCoverScope (art3n3Requested : Bool) : Bool := art3n3Requested

/-- Who is consulted under art. 7. -/
inductive Consultee | entity | publicAudience
  deriving DecidableEq, Repr

/-- Source: DL 232/2007 [decreto] art. 7 n.º 3, n.º 7 e n.º 9 (vigor 1900-01-01). Consultation
period in working days: entities 30, public at least 30; shorter only under a joint despacho
recognising exceptional circumstances, and the period must still be adequate. -/
def consultationPeriodValid (who : Consultee) (workingDays : Nat)
    (exceptionalJointDespacho adequate : Bool) : Bool :=
  let normal := match who with
    | .entity => workingDays == 30
    | .publicAudience => decide (30 ≤ workingDays)
  normal || (exceptionalJointDespacho && adequate && decide (workingDays < 30))

/-- Source: DL 232/2007 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Publicity: electronic means always; newspaper
notices in at least two successive editions when the scope justifies it. -/
def publicityValid (electronic scopeJustifiesPress : Bool) (successiveEditions : Nat) : Bool :=
  electronic && (!scopeJustifiesPress || decide (2 ≤ successiveEditions))

theorem short_period_needs_despacho (who : Consultee) (d : Nat) (h : d < 30) (adequate : Bool) :
    consultationPeriodValid who d false adequate = false := by
  cases who <;> simp [consultationPeriodValid] <;> omega

/-! ## Lei 53/2008 -/

/-- Source: Lei 53/2008 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The internal-security report on year `y - 1` is due
by 31 March of year `y`. -/
def reportDue (y : Nat) : Date := ⟨y, 3, 31⟩

/-- Source: Lei 53/2008 [decreto] art. 7 n.º 2-3 (vigor 1900-01-01). Government compliance: opposition consulted in
advance on the general orientation, report submitted by the deadline. -/
def art7Complied (oppositionConsulted : Bool) (y : Nat) (submitted : Date) : Bool :=
  oppositionConsulted && decide (submitted ≤ reportDue y)

/-- Source: Lei 53/2008 [decreto] art. 12 n.º 2 g) (vigor 1900-01-01). Two deputies designated by a 2/3 majority of
those present, provided it exceeds the absolute majority of deputies in office (`E` in office, `p` present, `f` for). -/
def deputyDesignationValid (E p f : Nat) : Prop :=
  f ≤ p ∧ p ≤ E ∧ Law.Majorias.Votes.qualified E p f

/-- With 230 deputies in office, designation always needs at least 116 votes. -/
theorem designation_needs_116 (p f : Nat) (h : deputyDesignationValid 230 p f) : 116 ≤ f := by
  unfold deputyDesignationValid Law.Majorias.Votes.qualified Law.Majorias.Votes.absEff at h
  omega

/-- With at least 174 of 230 present, the proviso never binds: 2/3 of those present already exceed 115. -/
theorem proviso_idle_full_house (p f : Nat) (hp : 174 ≤ p) (h : Law.Majorias.Votes.twoThirdsPresent p f) :
    Law.Majorias.Votes.absEff 230 f := by
  unfold Law.Majorias.Votes.twoThirdsPresent at h
  unfold Law.Majorias.Votes.absEff
  omega

/-- Source: Lei 53/2008 [decreto] art. 12 n.º 3-4 (vigor 1900-01-01). Representantes da República attend meetings on
matters of interest to their region; the PGR may attend on own initiative or on the president's invitation. -/
def representanteAttends (regionalMatter : Bool) : Bool := regionalMatter

/-- Source: Lei 53/2008 [decreto] art. 12 n.º 4 (vigor 1900-01-01). The PGR may attend on own initiative or invited. -/
def pgrMayAttend (ownInitiative invited : Bool) : Bool := ownInitiative || invited

/-- Forces and services relevant to arts. 23-A and 23-B. -/
inductive Force | gnr | psp | pj | policiaMaritima | at | other
  deriving DecidableEq, Repr

/-- Source: Lei 53/2008 [decreto] art. 23-A n.º 4 (vigor 2022-12-17). Coordinators of the PUC-CPI management office
come from GNR, PSP and PJ. -/
def pucCoordinatorEligible : Force → Bool
  | .gnr | .psp | .pj => true
  | _ => false

/-- Source: Lei 53/2008 [decreto] art. 23-A n.º 8 (vigor 2022-12-17). The EUROPOL and INTERPOL office is headed, ex
officio, by the PJ office coordinator. -/
def europolInterpolHead : Force := .pj

/-- Source: Lei 53/2008 [decreto] art. 23-A n.º 9 (vigor 2022-12-17). Polícia Marítima and AT may place liaison
officers. -/
def mayPlaceLiaison : Force → Bool
  | .policiaMaritima | .at => true
  | _ => false

/-- Source: Lei 53/2008 [decreto] art. 23-A n.º 5 (vigor 2022-12-17). Coordinators are appointed by the SG on a
proposal of their force's head, in a three-year renewable commission; this gives the end of a term. -/
def pucCommissionEnd (start : Date) : Date := Law.Prazos.addMonths start 36

/-- Source: Lei 53/2008 [decreto] art. 23-A n.º 5 (vigor 2022-12-17). Valid appointment of a PUC-CPI coordinator. -/
def pucAppointmentValid (f : Force) (proposedByHead : Bool) : Bool :=
  pucCoordinatorEligible f && proposedByHead

/-- Kind of UCFE member. -/
inductive UcfeMember | police (f : Force) | publicWorker | coordinator (publicAdminWorker : Bool)
  deriving DecidableEq, Repr

/-- Source: Lei 53/2008 [decreto] art. 23-B n.º 3-5 (vigor 2023-10-28). UCFE appointments: police members only from
GNR and PSP; public workers and coordinators need the consent of the entity of origin; coordinators must be
public-administration workers. All serve three-year renewable commissions. -/
def ucfeAppointmentValid (m : UcfeMember) (originConsents : Bool) : Bool :=
  match m with
  | .police f => f == .gnr || f == .psp
  | .publicWorker => originConsents
  | .coordinator pa => pa && originConsents

/-- Source: Lei 53/2008 [decreto] art. 23-B n.º 3-5 (vigor 2023-10-28). End of a three-year UCFE commission. -/
def ucfeCommissionEnd (start : Date) : Date := Law.Prazos.addMonths start 36

theorem ucfe_no_pj : ucfeAppointmentValid (.police .pj) true = false := by decide

/-- Source: Lei 53/2008 [decreto] art. 33 n.º 1-2 (vigor 1900-01-01). A special police measure is null unless
previously authorised or communicated to the court within 48 hours (`none` = never communicated). -/
def measureNull (priorAuthorisation : Bool) (hoursToCommunication : Option Nat) : Bool :=
  !priorAuthorisation &&
    (match hoursToCommunication with
     | none => true
     | some h => decide (48 < h))

/-- Source: Lei 53/2008 [decreto] art. 33 n.º 1 (vigor 1900-01-01). The judge must rule on validation within 8 days. -/
def validationTimely (daysToRuling : Nat) : Bool := decide (daysToRuling ≤ 8)

/-- Source: Lei 53/2008 [decreto] art. 33 n.º 4 (vigor 1900-01-01). Evidence from special measures is usable in
criminal proceedings only if previously authorised or validated. -/
def evidenceUsable (priorAuthorisation validated : Bool) : Bool := priorAuthorisation || validated

/-- Timely communication avoids nullity, but without validation the evidence is still unusable. -/
theorem timely_but_unvalidated :
    measureNull false (some 48) = false ∧ evidenceUsable false false = false := by decide

/-- Source: Lei 53/2008 [decreto] art. 38 (vigor 1900-01-01). Entry into force 30 days after publication
(2008-08-29, DB header). -/
def lei53_2008_inForce : Date := Date.addDays ⟨2008, 8, 29⟩ 30

example : lei53_2008_inForce = ⟨2008, 9, 28⟩ := by decide +kernel

/-! ## Lei 25/2006 -/

/-- Source: Lei 25/2006 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Toll used: the actual toll if determinable, else
the maximum chargeable at the barrier / detection point. -/
def tollUsed (actual : Option Cents) (maxAtPoint : Cents) : Cents := actual.getD maxAtPoint

/-- Source: Lei 25/2006 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Minimum coima: 5 × the toll, never below 25 €. -/
def coimaMin (toll : Cents) : Cents := max (5 * toll) (eur 25)

/-- Source: Lei 25/2006 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Maximum coima: double the minimum, within the RGIT
maximum (parameter). -/
def coimaMax (toll rgitMax : Cents) : Cents := min (2 * coimaMin toll) rgitMax

/-- Source: Lei 25/2006 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Reading A of the cumulation: minimum from 5 × the sum
of the tolls, maximum that of a single offence (taken with the largest single toll). -/
def cumulA (tolls : List Cents) (rgitMax : Cents) : Cents × Cents :=
  (coimaMin tolls.sum, coimaMax (tolls.foldl max 0) rgitMax)

/-- Source: Lei 25/2006 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Reading B: the bundle is one offence whose toll is
the sum of the tolls. -/
def cumulB (tolls : List Cents) (rgitMax : Cents) : Cents × Cents :=
  (coimaMin tolls.sum, coimaMax tolls.sum rgitMax)

/-- Source: Lei 25/2006 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Reading C: the minimum is the plain sum of the
tolls (at least 25 €), the maximum that of a single offence. -/
def cumulC (tolls : List Cents) (rgitMax : Cents) : Cents × Cents :=
  (max tolls.sum (eur 25), coimaMax (tolls.foldl max 0) rgitMax)

/-- Source: Lei 25/2006 [corpo] art. 7 n.º 4-5 (vigor 1900-01-01). Cumulation applies to offences by the same agent,
same month, same vehicle, same infrastructure (same concessionaire or sub-concessionaire). -/
def cumulationApplies (sameAgent sameMonth sameVehicle sameConcessionaire : Bool) : Bool :=
  sameAgent && sameMonth && sameVehicle && sameConcessionaire

/-- Finding that depends on the reading: reading A inverts the frame with three equal tolls of at
least 5 € (whatever the RGIT ceiling). Under reading B there is no defect (`cumulB_wellformed`). -/
theorem cumulA_inverted (t R : Cents) (ht : 500 ≤ t) :
    (cumulA [t, t, t] R).2 < (cumulA [t, t, t] R).1 := by
  simp only [cumulA, coimaMax, coimaMin, eur, List.sum_cons, List.sum_nil, List.foldl, Cents] at *
  omega

/-- Finding that depends on the reading: reading C inverts the frame with eleven equal tolls of at
least 5 €. Under reading B there is no defect (`cumulB_wellformed`). -/
theorem cumulC_inverted (t R : Cents) (ht : 500 ≤ t) :
    (cumulC (List.replicate 11 t) R).2 < (cumulC (List.replicate 11 t) R).1 := by
  simp only [cumulC, coimaMax, coimaMin, eur, List.replicate, List.sum_cons, List.sum_nil, List.foldl, Cents] at *
  omega

/-- Reading B never inverts the frame when the RGIT ceiling is at least the minimum. -/
theorem cumulB_wellformed (ts : List Cents) (R : Cents) (hR : coimaMin ts.sum ≤ R) :
    (cumulB ts R).1 ≤ (cumulB ts R).2 := by
  simp only [cumulB, coimaMax, coimaMin, eur, Cents] at *
  omega

/-- Under reading B, with each toll above the floor, the cumulated maximum is the sum of the separate maxima. -/
theorem cumulB_max_eq_sum_when_above_floor (a b : Cents) (ha : 500 ≤ a) (hb : 500 ≤ b) :
    2 * coimaMin (a + b) = 2 * coimaMin a + 2 * coimaMin b := by
  simp only [coimaMin, eur, Cents] at *
  omega

/-- Identification of the driver supplied by the vehicle holder. -/
structure Identification where
  fullName : Bool
  fullAddress : Bool
  nif : Bool
  foreignWithoutNif : Bool
  drivingLicence : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 25/2006 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The identification is effective only with full name,
full address and NIF (or the driving-licence number for a foreigner without NIF). -/
def Identification.valid (i : Identification) : Bool :=
  i.fullName && i.fullAddress && (i.nif || (i.foreignWithoutNif && i.drivingLicence))

/-- Holder's reaction to the notice of art. 10 n.º 1. -/
inductive HolderReply | identifies (i : Identification) | pays | nothing
  deriving DecidableEq, Repr

/-- Identified agent's reaction to the notice of art. 10 n.º 4. -/
inductive AgentReply | pays | deniesDriving | nothing
  deriving DecidableEq, Repr

/-- Result of the art. 10 procedure. -/
inductive Outcome
  | settled
  | ownerSideLiable   -- owner / reserved-title buyer / usufructuary / lessee / holder
  | ownerSideNotifiedDouble -- n.º 7: notified to pay toll + 2 × administrative costs
  | autoDeNoticia     -- n.º 5
  deriving DecidableEq, Repr

/-- Source: Lei 25/2006 [corpo] art. 10 n.º 1-5, n.º 7 (vigor 1900-01-01). Holder has 30 working days to identify
the driver or pay; the identified agent then has 30 working days to pay or deny being the driver. -/
def art10Outcome (holder : HolderReply) (holderWorkingDays : Nat)
    (agent : AgentReply) (agentWorkingDays : Nat) : Outcome :=
  if 30 < holderWorkingDays then .ownerSideLiable else
  match holder with
  | .pays => .settled
  | .nothing => .ownerSideLiable
  | .identifies i =>
    if !i.valid then .ownerSideLiable
    else if 30 < agentWorkingDays then .autoDeNoticia
    else match agent with
      | .pays => .settled
      | .deniesDriving => .ownerSideNotifiedDouble
      | .nothing => .autoDeNoticia

/-- Source: Lei 25/2006 [corpo] art. 10 n.º 1 e n.º 7 (vigor 1900-01-01). Voluntary payment amount: toll plus
administrative costs, doubled costs after a denial by the identified agent. -/
def voluntaryAmount (toll adminCosts : Cents) (afterDenial : Bool) : Cents :=
  toll + (if afterDenial then 2 * adminCosts else adminCosts)

/-- An invalid identification (missing the NIF of a national) leaves the owner side liable. -/
theorem missing_nif_owner_liable (a : AgentReply) (d : Nat) :
    art10Outcome (.identifies ⟨true, true, false, false, true⟩) 10 a d = .ownerSideLiable := by
  simp [art10Outcome, Identification.valid]

/-- Acquittal outcome before the tax office. -/
inductive Verdict | acquitted | partlyConvicted | convicted
  deriving DecidableEq, Repr

/-- Annulment of the tax execution. -/
inductive Annulment | none | partialAnn | total
  deriving DecidableEq, Repr

/-- Source: Lei 25/2006 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Acquittal annuls the execution totally, partial
conviction partially, except when the only ground is the missing subjective element; costs then fall on the
inspecting entity that issued the auto. -/
def executionAnnulment (v : Verdict) (onlySubjectiveElement : Bool) : Annulment :=
  if onlySubjectiveElement then .none else
  match v with
  | .acquitted => .total
  | .partlyConvicted => .partialAnn
  | .convicted => .none

/-- Beneficiaries of art. 17 n.º 1. -/
inductive Beneficiary | estado | dgci | inir | art11Entities
  deriving DecidableEq, Repr

/-- Source: Lei 25/2006 [corpo] art. 17 n.º 1 (vigor 2013-01-01). Share of the collected coima, in milli-percent. -/
def coimaShare : Beneficiary → Rate
  | .estado => 40000
  | .dgci => 35000
  | .inir => 10000
  | .art11Entities => 15000

theorem coimaShare_total :
    coimaShare .estado + coimaShare .dgci + coimaShare .inir + coimaShare .art11Entities = 100000 := by decide

/-- A toll debt for art. 17-A. -/
structure TollDebt where
  agent : Nat
  year : Nat
  month : Nat
  concessionaire : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 25/2006 [corpo] art. 17-A n.º 6 (vigor 2015-08-01). Toll debts go into one execution per agent,
month and concessionaire. -/
def sameExecution (a b : TollDebt) : Bool :=
  a.agent == b.agent && a.year == b.year && a.month == b.month && a.concessionaire == b.concessionaire

/-- Source: Lei 25/2006 [corpo] art. 17-A n.º 2 (vigor 2015-08-01). Special movable lien on the vehicle only if it was
the defendant's property at the time of the offence. -/
def specialLien (ownedByDefendantAtOffence : Bool) : Bool := ownedByDefendantAtOffence

/-- Source: Lei 25/2006 [corpo] art. 22 (vigor 1900-01-01). Publication date of Lei 25/2006 (DB header). -/
def lei25_2006_published : Date := ⟨2006, 6, 30⟩

/-- Source: Lei 25/2006 [corpo] art. 22 (vigor 1900-01-01). Entry into force 120 days after publication. -/
def lei25_2006_inForce : Date := lei25_2006_published.addDays 120

/-- Source: Lei 25/2006 [corpo] art. 22 (vigor 1900-01-01). Art. 19 enters into force the day after publication. -/
def art19_inForce : Date := lei25_2006_published.addDays 1

/-- Source: Lei 25/2006 [corpo] art. 19 n.º 1-2 (vigor 1900-01-01). Concession contracts must be adapted within 120
days of publication; failing that, the regime applies anyway. -/
def adaptationDeadline : Date := lei25_2006_published.addDays 120

/-- Source: Lei 25/2006 [corpo] art. 19 n.º 2 (vigor 1900-01-01). The regime applies whether or not the contract was
adapted. -/
def regimeApplies (_contractAdapted : Bool) (inForce : Bool) : Bool := inForce

theorem adaptation_deadline_eq_entry : adaptationDeadline = lei25_2006_inForce ∧
    lei25_2006_inForce = ⟨2006, 10, 28⟩ := by decide +kernel

/-! ## Lei 4/2007 -/

/-- An act that may interrupt prescription. -/
structure Diligence where
  date : Date
  knownToDebtor : Bool
  towardsLiquidationOrCollection : Bool
  deriving DecidableEq, Repr

/-- Source: DL 47344/1966 [anexo] arts. 326 n.º 1-2 and 279 c) (vigor 1900-01-01). Interruption
starts a new period of the same length from the interrupting act. Given the current start, apply
an interruption occurring before expiry, that is, up to the last day. -/
def applyInterruption (years : Nat) (start : Date) (d : Diligence) : Date :=
  if d.knownToDebtor && d.towardsLiquidationOrCollection &&
      decide (start ≤ d.date) && decide (d.date ≤ Law.Prazos.addMonths start (12 * years))
  then d.date else start

/-- Source: Lei 4/2007 [corpo] art. 60 n.º 3-4 (vigor 1900-01-01). Contributions prescribe five years after they were
due; any administrative diligence known to the debtor towards liquidation or collection interrupts (diligences in
chronological order).

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def contributionsPrescribed (due : Date) (ds : List Diligence) (now : Date) : Bool :=
  let start := ds.foldl (applyInterruption 5) due
  decide (Law.Prazos.addMonths start 60 < now)

/-- Matured benefits prescribe five years after being put to payment with the creditor's knowledge;
the end passes from a Sunday or holiday.

Source: Lei 4/2007 [corpo] art. 69 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def benefitPrescribed (putToPaymentKnown : Date) (now : Date) : Bool :=
  decide (passaFim (Law.Prazos.addMonths putToPaymentKnown 60) < now)

/-- Due on 15 January 2015: the last day is 15 January 2020, and a diligence on that day still
interrupts. An interruption the debtor did not know of has no effect. -/
example :
    contributionsPrescribed ⟨2015, 1, 15⟩ [] ⟨2020, 1, 15⟩ = false ∧
    contributionsPrescribed ⟨2015, 1, 15⟩ [] ⟨2020, 1, 16⟩ = true ∧
    contributionsPrescribed ⟨2015, 1, 15⟩ [⟨⟨2019, 6, 1⟩, true, true⟩] ⟨2020, 1, 16⟩ = false ∧
    contributionsPrescribed ⟨2015, 1, 15⟩ [⟨⟨2020, 1, 15⟩, true, true⟩] ⟨2020, 1, 16⟩ = false ∧
    contributionsPrescribed ⟨2015, 1, 15⟩ [⟨⟨2019, 6, 1⟩, false, true⟩] ⟨2020, 1, 16⟩ = true := by
  decide +kernel

/-- Put to payment on 10 March 2020: the last day is 10 March 2025. -/
example :
    benefitPrescribed ⟨2020, 3, 10⟩ ⟨2025, 3, 10⟩ = false ∧
    benefitPrescribed ⟨2020, 3, 10⟩ ⟨2025, 3, 11⟩ = true := by
  decide +kernel

/-- Put to payment on 9 March 2020: the five years end on Sunday, 9 March 2025. -/
example : [10, 11].map (fun d => benefitPrescribed ⟨2020, 3, 9⟩ ⟨2025, 3, d⟩) = [false, true] := by
  decide +kernel

/-- Source: Lei 4/2007 [corpo] art. 91 n.º 1 e n.º 3 (vigor 1900-01-01). Transfer to the stabilisation fund of 2 to 4
points (milli-percent) of the employees' quota rate is due while the fund covers less than two years of expected
pension spending, unless the economic or financial situation justifiably prevents it. -/
def transferDue (fund annualPensions : Cents) (situationPrevents : Bool) : Bool :=
  decide (fund < 2 * annualPensions) && !situationPrevents

/-- Source: Lei 4/2007 [corpo] art. 91 n.º 1 (vigor 1900-01-01). The transferred share is between 2 and 4 points. -/
def transferShareValid (points : Rate) : Bool := decide (2000 ≤ points) && decide (points ≤ 4000)

theorem no_transfer_once_covered (f a : Int) (b : Bool) (h : 2 * a ≤ f) : transferDue f a b = false := by
  have : ¬ f < 2 * a := Int.not_lt.mpr h
  simp [transferDue, this]

/-! ## DL 597/1973 -/

/-- Source: DL 597/1973 [corpo] art. 10 (vigor 1900-01-01). Overhead power line in a secondary zone (`distM` metres
from the primary zone, voltage in volts): within 1 000 m only up to 5 kV and if harmless; beyond, lines above 5 kV
only if harmless. -/
def lineAllowed (distM volts : Nat) (harmless : Bool) : Bool :=
  if distM ≤ 1000 then decide (volts ≤ 5000) && harmless
  else if 5000 < volts then harmless else true

/-- Source: DL 597/1973 [corpo] art. 10 I c) (vigor 1900-01-01). Within 1 000 m, an obstacle may be authorised only if
its top exceeds the maximum ground level by at most one tenth of its distance to the primary zone (centimetres). -/
def obstacleAllowed (distCm excessCm : Nat) : Bool := decide (10 * excessCm ≤ distCm)

theorem line_cliff_at_1000m : lineAllowed 1000 4000 false = false ∧ lineAllowed 1001 4000 false = true ∧
    lineAllowed 1000 6000 true = false ∧ lineAllowed 1001 6000 true = true := by decide

/-- Source: DL 597/1973 [corpo] art. 16 n.º 1 (vigor 1900-01-01). Planning bodies are always heard when the centre is
less than 5 000 m from urbanised or reserved land. -/
def planningHearingRequired (distToUrbanM : Nat) : Bool := decide (distToUrbanM < 5000)

/-- Multa frames of art. 24, in centavos. -/
inductive Infr | obstacle | lateRemovalPerDay | disturbingEquipment | repeatedUse
  deriving DecidableEq, Repr

/-- Source: DL 597/1973 [corpo] art. 24 n.º 1 a), b), c), e) (vigor 1900-01-01). Multa frames: a) 100$00–20 000$00;
b) 200$00–5 000$00 per day of delay; c) 100$00–5 000$00; e) 1 000$00–10 000$00 (centavos). -/
def multaFrame : Infr → Nat × Nat
  | .obstacle => (10000, 2000000)
  | .lateRemovalPerDay => (20000, 500000)
  | .disturbingEquipment => (10000, 500000)
  | .repeatedUse => (100000, 1000000)

/-- Source: DL 597/1973 [corpo] art. 24 n.º 1 (vigor 1900-01-01). A multa is within its frame (b: per day of delay). -/
def multaLawful (i : Infr) (amount : Nat) : Bool :=
  decide ((multaFrame i).1 ≤ amount) && decide (amount ≤ (multaFrame i).2)

/-- Source: DL 597/1973 [corpo] art. 24 n.º 1 d) e e) (vigor 1900-01-01). Sealing is immediate for unauthorised
equipment or breach of art. 10 I b); on request of the operator after continued disturbance; seizure on reuse. -/
def sealingOrdered (unauthorisedOrArt10Ib continuedAfterNoticeAndRequested : Bool) : Bool :=
  unauthorisedOrArt10Ib || continuedAfterNoticeAndRequested

/-- Source: DL 597/1973 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Voluntary payment period: ten days from
notification; afterwards coercive collection through the courts. -/
def voluntaryPaymentEnd (notified : Date) : Date := notified.addDays 10

/-- Source: DL 597/1973 [corpo] art. 24 n.º 3 (vigor 1900-01-01). The whole proceeds go to the State (milli-percent). -/
def stateShare : Rate := 100000

theorem multaFrames_wellformed :
    ∀ i ∈ [Infr.obstacle, .lateRemovalPerDay, .disturbingEquipment, .repeatedUse],
      (multaFrame i).1 ≤ (multaFrame i).2 := by decide

/-! ## Lei 41/2004 -/

/-- Source: Lei 41/2004 [corpo] art. 10 n.º 1-2 (vigor 2022-11-14). Override of the calling-line restriction on a
subscriber's written, reasoned request about disturbing anonymous calls: only if necessary, adequate and
proportionate, after a mandatory CNPD opinion, and for at most 30 days. -/
def overrideLawful (writtenReasoned proportionate cnpdOpinion : Bool) (days : Nat) : Bool :=
  writtenReasoned && proportionate && cnpdOpinion && decide (days ≤ 30)

/-- Source: Lei 41/2004 [corpo] art. 10 n.º 3 (vigor 2022-11-14). For emergency calls (art. 7 n.º 2 case) the
restriction is overridden line by line and location data processed, without a request or time limit. -/
def emergencyOverride (emergencyCall : Bool) : Bool := emergencyCall

theorem override_needs_cnpd (w p : Bool) (d : Nat) : overrideLawful w p false d = false := by
  cases w <;> cases p <;> rfl

end Law.Acts.Varios.P1794
