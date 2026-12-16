import Law.Common
import Law.Prazos.Counting
import Law.Trabalho.Contraordenacoes

/-!
# Lei n.º 102/2009 (regime jurídico da promoção da segurança e saúde no trabalho), batch 014

## Articles formalized
Art. 77 (employer's representative for common/external services: groups within 50 km and up to 400 workers,
"formação adequada", ship master, coima), art. 78 (compulsory internal service: 400 workers / 30 exposed in
high-risk work; dispensa reserve; coima), art. 80 (dispensa of internal service: conditions, vistoria scheduling,
revocation grounds, 60-day decision period, six months to adopt internal services after revocation), art. 81
(employer or designated workers in units of at most nine workers; authorization, tacit approval after 45 days,
revocation grounds, 90 days to change modality, coima), art. 82 (common service: who may form it, 10-day
communication, coimas), art. 88 (vistoria of external services: 60/10/10 days, second vistoria within three days,
refusal grounds), art. 89 (urgent vistoria: 30 and 45 days), art. 91 (taxable acts, 10 working days to pay,
extinction or ineffectiveness), art. 93 n.ºs 5–6 (90/60-day decision periods, tacit approval ineffective until the
fees are paid), art. 94 (30-day communication, coima), art. 96 (grounds; suspension of at most two years), art. 101
(minimum number of safety technicians), art. 103 (who is a médico do trabalho; four-year period for authorized
non-specialists), art. 105 (minimum monthly hours of the médico do trabalho; 150-hour cap), art. 108 (admission,
periodic and occasional exams; dispensas; coima), art. 111 (24-hour accident communication, 30 days of working-time
records), art. 117 (transitional regime: 30 days, extinction, 120 days), art. 118 (one year to adapt statutes).
Art. 121 (entry into force) is read from the DB and defined locally because arts. 117–118 count from it.

## Modelling choices and readings
* Day periods are elapsed days after the trigger (`Nat`); the counting regime (CPA business days or calendar days)
  is not settled by these articles and is left to the caller. The only explicit "dias úteis" (art. 91 n.º 3) uses
  `Law.Prazos.addC` over the business days of a calendar `Law.Prazos.Cal`. Months/years use `Law.Prazos.addMonths`.
* Judgment facts ("formação adequada" content, "tempo e meios necessários", conformity of exposure limits,
  "insuficiência comprovada") are Bool inputs. "Risco elevado" (art. 79) is a Bool input.
* A group of establishments is described by its total workers and the largest distance (km) of any member from the
  member with most workers; a single establishment has distance 0.
* Art. 80 n.º 4 b) "taxas de incidência e de gravidade … superiores": read conjunctively (both above the sector
  mean), mirroring n.º 1 b). Under this reading there is a band where the dispensa could not be granted but need
  not be revoked (`art80_grant_revoke_band`) — a normal hysteresis, not a finding.
* Art. 81 n.º 10: the tacit approval exists once 45 days have elapsed without express decision (day 46 on).
* Art. 88 n.º 6: a second-vistoria request is accepted up to three days after the end of the period fixed for the
  conditions (an earlier request is accepted too; the text only speaks of "os três dias seguintes").
* Art. 101 n.º 2: "até 50 trabalhadores, um técnico, e, acima de 50, dois técnicos, por cada 1500 [3000]
  trabalhadores abrangidos ou fracção" = 1 for n ≤ 50, else 2·⌈n/1500⌉ (industrial) or 2·⌈n/3000⌉; "pelo menos um
  deles técnico superior" attaches to the above-50 case.
* Art. 105 n.º 2: one hour per month per group of 10 (industrial or high-risk) or 20 workers "ou fracção" = ⌈n/10⌉,
  ⌈n/20⌉ hours.
* Art. 108 n.º 3 b): annual for minors and for workers "com idade superior a 50 anos" (age 51 and up, strictly),
  biennial otherwise; minority is a Bool input. n.º 4 lets the doctor change the period (an optional override).
* Coima severities reuse `Law.Trabalho.Contraordenacoes.Grav` (leve/grave/mg).

## Notes (not findings)
* Art. 77 n.º 5 sanctions "a violação do disposto no n.º 2", which is the definition of adequate training; the
  designation duty itself (n.º 1) has no coima in this article. Modelled literally (`art77_coima`).
* Art. 91 n.º 1 c) cites "vistoria nos termos do n.º 1 do artigo 88.º"; the marking of the vistoria is in 88 n.º 3
  (n.º 1 lists what is verified). Harmless.
* Art. 117 n.º 1 cites "secção iv do capítulo vi", but in the DB structure the external-service authorization
  regime (art. 88) sits in Capítulo IX, Secção IV; n.º 2 cites art. 88 directly, so the intent is clear.
* Arts. 117–118 are spent: deadlines 2009-10-31 and 2010-10-01 (`art117_deadline_value`, `art118_deadline_value`).
* `art88_worstcase_exceeds_art93`: if the authority uses every statutory window (60 + 10 + 10, then the second
  vistoria under the same windows), the 90-day decision period of art. 93 n.º 5 is overrun and tacit approval
  (n.º 6) would precede the second vistoria. Not a finding: the windows are maxima controlled by the authority, and
  the suspension of periods while waiting for the applicant (CPA) is not modelled.
* `art105_one_doctor_iff` / `art101_step`: the 150-hour cap means one doctor covers at most 1500 (industrial or
  high-risk) or 3000 workers — the same steps as the technician table of art. 101.

## Findings
None.

## Left out
Arts. 77 n.º 3, 78 n.ºs 1–2 and 4 (definitions/organisation), 80 n.º 2, 88 n.ºs 1–2 and 5 (contents of the
verification and of the auto), 91 n.º 2, 93 n.ºs 1–4, 94 n.º 2, 101 n.º 3, 105 n.º 1, 108 n.ºs 1–2 and 5 are
organisational or judgment-only and are reflected only as inputs.
-/

namespace Law.Acts.Lei_102_2009.P014

open Law.Trabalho.Contraordenacoes (Grav)

/-! ## Shared descriptions -/

/-- An establishment or group of establishments: total workers, largest distance (km) of a member from the member
with most workers, whether it carries out high-risk work (art. 79) and how many workers are exposed to it. -/
structure Unit where
  workers : Nat
  maxDistKm : Nat
  highRisk : Bool
  exposedHighRisk : Nat
  deriving Repr

/-- Organisation modalities (art. 74 n.º 1, plus the art. 81 regime). -/
inductive Modality | internal | common | external | employerOrDesignated
  deriving DecidableEq, Repr

/-! ## Art. 77 — employer's representative -/

/-- Source: Lei 102/2009 [corpo] art. 77 n.º 1 (vigor 2015-11-01). A unit for which one representative may be
designated: establishments within 50 km of the largest, total limit 400 workers. -/
def art77_representableUnit (u : Unit) : Bool := u.maxDistKm ≤ 50 && u.workers ≤ 400

/-- Providers of the training (art. 77 n.º 2 a), b)). -/
inductive Provider | certifiedSSTTrainer | specificallyCertified | other
  deriving DecidableEq, Repr

structure Training where
  basicCompetences : Bool        -- safety, health, ergonomics, environment, work organisation
  communicatedBeforehand : Bool  -- to the labour-ministry SST service
  provider : Provider

/-- Source: Lei 102/2009 [corpo] art. 77 n.º 2 (vigor 2015-11-01). "Formação adequada": basic competences,
prior communication, and given by an entity of a) or b). -/
def art77_adequateTraining (t : Training) : Bool :=
  t.basicCompetences && t.communicatedBeforehand && t.provider != .other

inductive Rep | none | designatedWorker | shipMaster
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 77 n.ºs 1 and 4 (vigor 2015-11-01). Who represents the employer in prevention
activities: the master of a ship under the MLC 2006 whatever the modality; otherwise a designated worker if the
modality is common or external service. -/
def art77_representative (mlcShip : Bool) (m : Modality) : Rep :=
  if mlcShip then .shipMaster
  else if m == .common || m == .external then .designatedWorker else .none

/-- Source: Lei 102/2009 [corpo] art. 77 n.º 5 (vigor 2015-11-01). Grave contra-ordenação for violating n.º 2
(literal: a designated representative without adequate training). -/
def art77_coima (designated : Bool) (t : Training) : Option Grav :=
  if designated && !art77_adequateTraining t then some .grave else none

/-! ## Art. 78 — compulsory internal service -/

/-- Source: Lei 102/2009 [corpo] art. 78 n.º 3 a), b) (vigor 2014-02-27). At least 400 workers in the establishment
or in the group within 50 km of the largest. -/
def art78_ab (u : Unit) : Bool := u.maxDistKm ≤ 50 && 400 ≤ u.workers

/-- Source: Lei 102/2009 [corpo] art. 78 n.º 3 c) (vigor 2014-02-27). High-risk activities with at least 30
exposed workers. -/
def art78_c (u : Unit) : Bool := u.highRisk && 30 ≤ u.exposedHighRisk

/-- Source: Lei 102/2009 [corpo] art. 78 n.º 3 (vigor 2014-02-27). Internal service is compulsory under a)–c),
"salvo nos casos em que obtiver dispensa nos termos do artigo 80.º" (the dispensa only reaches a) and b), art. 80
n.º 1). -/
def art78_internalRequired (u : Unit) (dispensa : Bool) : Bool :=
  art78_c u || (art78_ab u && !dispensa)

/-- Source: Lei 102/2009 [corpo] art. 78 n.º 5 (vigor 2014-02-27). Muito grave contra-ordenação for violating n.º 3. -/
def art78_coima (u : Unit) (dispensa : Bool) (m : Modality) : Option Grav :=
  if art78_internalRequired u dispensa && m != .internal then some .mg else none

/-- An establishment within the art. 77 description and obliged to internal service under 78 n.º 3 a)/b) exists
only at exactly 400 workers. -/
theorem art77_art78_overlap (u : Unit) :
    (art77_representableUnit u && art78_ab u) = true ↔ u.maxDistKm ≤ 50 ∧ u.workers = 400 := by
  simp [art77_representableUnit, art78_ab]; omega

/-! ## Art. 80 — dispensa of internal service -/

structure DispensaFacts where
  highRisk : Bool
  incidence : Nat
  gravity : Nat
  sectorIncidence : Nat
  sectorGravity : Nat
  occDiseaseRecords : Bool
  punishedMGSameEstab2y : Bool
  exposureLimitsRespected : Bool

/-- Source: Lei 102/2009 [corpo] art. 80 n.º 1 (vigor 2014-02-27). The dispensa may be authorized only for an
establishment under 78 n.º 3 a) or b) meeting a)–e). -/
def art80_eligible (u : Unit) (f : DispensaFacts) : Bool :=
  art78_ab u && !f.highRisk && f.incidence ≤ f.sectorIncidence && f.gravity ≤ f.sectorGravity &&
  !f.occDiseaseRecords && !f.punishedMGSameEstab2y && f.exposureLimitsRespected

/-- Source: Lei 102/2009 [corpo] art. 80 n.º 3 (vigor 2014-02-27). If a vistoria is held: marked within 45 days of
the request, and the requester and the other body informed at least 10 days in advance. -/
def art80_vistoriaOk (markDay noticeDay vistoriaDay : Nat) : Bool :=
  markDay ≤ 45 && noticeDay + 10 ≤ vistoriaDay

/-- Source: Lei 102/2009 [corpo] art. 80 n.º 5 (vigor 2014-02-27). The body has 60 days from entry of the request
to grant the dispensa (no tacit approval is provided, unlike art. 81 n.º 10). -/
def art80_decisionInTime (decisionDay : Nat) : Bool := decisionDay ≤ 60

structure RevocationFacts where
  fatalAccidentImputed : Bool
  dataAvailable : Bool
  incidence : Nat
  gravity : Nat
  sectorIncidence : Nat
  sectorGravity : Nat
  occDisease : Bool
  convictedMG2y : Bool
  reincidentGrave2y : Bool

/-- Source: Lei 102/2009 [corpo] art. 80 n.º 4 (vigor 2014-02-27). The dispensa must be revoked on a)–d)
(b read conjunctively, only where data exist). -/
def art80_mustRevoke (r : RevocationFacts) : Bool :=
  r.fatalAccidentImputed ||
  (r.dataAvailable && r.sectorIncidence < r.incidence && r.sectorGravity < r.gravity) ||
  r.occDisease || r.convictedMG2y || r.reincidentGrave2y

/-- Source: Lei 102/2009 [corpo] art. 80 n.º 7 (vigor 2014-02-27). After revocation, internal services within six
months. -/
def art80_adoptDeadline (revokedOn : Date) : Date := Law.Prazos.addMonths revokedOn 6

/-- The dispensa never reaches an establishment under 78 n.º 3 c): internal service stays compulsory. -/
theorem art80_never_for_c (u : Unit) (f : DispensaFacts) (h : f.highRisk = u.highRisk) :
    art78_c u = true → art80_eligible u f = false := by
  intro hc; simp [art78_c] at hc; simp [art80_eligible, h, hc.1]

/-- Reading check: with both rates above the sector mean the dispensa could not be granted; with only one above it
cannot be granted either, but (conjunctive reading) need not be revoked. -/
theorem art80_grant_revoke_band :
    ∃ (u : Unit) (f : DispensaFacts) (r : RevocationFacts),
      f.incidence = r.incidence ∧ f.gravity = r.gravity ∧ f.sectorIncidence = r.sectorIncidence ∧
      f.sectorGravity = r.sectorGravity ∧ art78_ab u = true ∧
      art80_eligible u f = false ∧ art80_mustRevoke r = false :=
  ⟨⟨400, 0, false, 0⟩, ⟨false, 5, 1, 3, 3, false, false, true⟩,
   ⟨false, true, 5, 1, 3, 3, false, false, false⟩, rfl, rfl, rfl, rfl, by decide, by decide, by decide⟩

/-- Marking on the last allowed day with the minimum notice still leaves the vistoria inside the 60-day window. -/
theorem art80_vistoria_fits (m : Nat) (hm : m ≤ 45) :
    art80_vistoriaOk m m (m + 10) = true ∧ art80_decisionInTime (m + 10) = true := by
  simp [art80_vistoriaOk, art80_decisionInTime]; omega

/-! ## Art. 81 — employer or designated workers -/

/-- Source: Lei 102/2009 [corpo] art. 81 n.º 1 (vigor 2014-02-27). At most nine workers, within 50 km of the
largest, activity not high-risk. -/
def art81_smallUnit (u : Unit) : Bool := u.workers ≤ 9 && u.maxDistKm ≤ 50 && !u.highRisk

/-- Source: Lei 102/2009 [corpo] art. 81 n.º 10 (vigor 2014-02-27). Authorization: express decision, or tacit
approval once 45 days from entry of the request elapse without express decision. -/
def art81_authorized (decision : Option Bool) (daysSinceEntry : Nat) : Bool :=
  match decision with
  | some b => b
  | none => 45 < daysSinceEntry

/-- Source: Lei 102/2009 [corpo] art. 81 n.ºs 1, 3 and 8 (vigor 2014-02-27). The employer may perform the safety
activities itself: small unit, adequate training (art. 77 n.º 2), habitually present, authorized. -/
def art81_employerMay (u : Unit) (t : Training) (habituallyPresent authorized : Bool) : Bool :=
  art81_smallUnit u && art77_adequateTraining t && habituallyPresent && authorized

/-- Source: Lei 102/2009 [corpo] art. 81 n.ºs 2, 3 and 8 (vigor 2014-02-27). Designated workers: small unit,
adequate training, time and means, authorized. -/
def art81_designatedMay (u : Unit) (t : Training) (timeAndMeans authorized : Bool) : Bool :=
  art81_smallUnit u && art77_adequateTraining t && timeAndMeans && authorized

/-- Source: Lei 102/2009 [corpo] art. 81 n.º 6 (vigor 2014-02-27). Revocation grounds a)–c); `changeCommDay` is the
day (after the change) on which it was communicated, `none` if never. -/
def art81_mustRevoke (fatalAccident convictedMG2y reincidentGrave2y changeOccurred : Bool)
    (changeCommDay : Option Nat) : Bool :=
  fatalAccident || convictedMG2y || reincidentGrave2y ||
  (changeOccurred && match changeCommDay with | some d => 30 < d | none => true)

/-- Source: Lei 102/2009 [corpo] art. 81 n.º 7 (vigor 2014-02-27). After revocation another modality within 90 days. -/
def art81_changeInTime (daysAfterRevocation : Nat) : Bool := daysAfterRevocation ≤ 90

/-- Source: Lei 102/2009 [corpo] art. 81 n.º 11 (vigor 2014-02-27). Muito grave: exercising the n.º 1/2 activities
without authorization. -/
def art81_coima (exercising authorized : Bool) : Option Grav :=
  if exercising && !authorized then some .mg else none

/-- The art. 81 regime and compulsory internal service (78 n.º 3) never overlap. -/
theorem art81_disjoint_art78 (u : Unit) (d : Bool) :
    art81_smallUnit u = true → art78_internalRequired u d = false := by
  intro h
  simp only [art81_smallUnit, Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h
  simp [art78_internalRequired, art78_ab, art78_c, h.2]; omega

/-! ## Art. 82 — common service -/

/-- Source: Lei 102/2009 [corpo] art. 82 n.º 1 (vigor 2014-02-27). Companies may set up a common service only if
not in a group relation and not covered by art. 78 n.º 3. -/
def art82_mayFormCommon (groupRelation coveredBy78 : Bool) : Bool := !groupRelation && !coveredBy78

/-- Source: Lei 102/2009 [corpo] art. 82 n.ºs 2–3 (vigor 2014-02-27). Written agreement communicated, with the
workers' opinion, within 10 days of its signature. -/
def art82_communicationOk (written withOpinion : Bool) (commDay : Nat) : Bool :=
  written && withOpinion && commDay ≤ 10

/-- Source: Lei 102/2009 [corpo] art. 82 n.º 5 (vigor 2014-02-27). Muito grave (per company) for violating n.º 1;
grave for n.ºs 2 and 3. -/
def art82_coima (violates1 violates23 : Bool) : Option Grav :=
  if violates1 then some .mg else if violates23 then some .grave else none

/-! ## Art. 88 — vistorias of external services -/

/-- Source: Lei 102/2009 [corpo] art. 88 n.ºs 3–4 (vigor 2014-02-27). Marked within 60 days of the request,
requester informed at least 10 days in advance, result communicated within 10 days. -/
def art88_scheduleOk (markDay noticeDay vistoriaDay resultDay : Nat) : Bool :=
  markDay ≤ 60 && noticeDay + 10 ≤ vistoriaDay && resultDay ≤ vistoriaDay + 10

inductive Art88Next | proceed | secondVistoria | refused
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 88 n.ºs 5–7 (vigor 2014-02-27). After the first vistoria: no conditions →
proceed; conditions imposed with a period ending on `condEnd` → second vistoria if met and requested within three
days after; otherwise refusal. -/
def art88_next (conditionsImposed conditionsMet : Bool) (condEnd : Nat) (requestDay : Option Nat) : Art88Next :=
  if !conditionsImposed then .proceed
  else match requestDay with
    | some d => if conditionsMet && d ≤ condEnd + 3 then .secondVistoria else .refused
    | none => .refused

/-- Missing the three-day window always leads to refusal. -/
theorem art88_late_refused (met : Bool) (e d : Nat) (h : e + 3 < d) :
    art88_next true met e (some d) = .refused := by
  simp [art88_next]; intro _; omega

/-- With every statutory window used in full (60 + 10 + 10 for each vistoria, plus three days for the request) the
second vistoria ends at day 163 + p (p = conditions period), beyond the 90 days of art. 93 n.º 5. -/
theorem art88_worstcase_exceeds_art93 (p : Nat) : 90 < (60 + 10 + 10) + p + 3 + (60 + 10 + 10) := by omega

/-! ## Art. 89 — urgent vistoria -/

/-- Source: Lei 102/2009 [corpo] art. 89 n.ºs 1–2 (vigor 1900-01-01). Urgent vistoria: requested with the
application and a declaration on honour; marked within 30 days; decided within 45 days; granted if the vistoria
requirements (art. 85 n.º 1 a)–c)) and the art. 86 n.º 3 elements are verified (inputs). -/
def art89_urgentOk (requestedWithApplication declaration : Bool) (markDay decisionDay : Nat) : Bool :=
  requestedWithApplication && declaration && markDay ≤ 30 && decisionDay ≤ 45

def art89_grant (vistoriaReqsMet elementsVerified : Bool) : Bool := vistoriaReqsMet && elementsVerified

/-! ## Art. 91 — fees -/

inductive FeeAct | appraisal | vistoria80 | vistoria88 | urgentVistoria | audit
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 91 n.º 3 (vigor 2014-02-27). Payment within 10 working days after the trigger
(notification for a)–d), the alteration decision without vistoria, notification of the audit date for e)). -/
def art91_payDeadline (C : Law.Prazos.Cal) (trigger : Nat) : Nat := Law.Prazos.addC C.biz trigger 10

inductive FeeStatus | ok | procedureExtinguished | decisionIneffective
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 91 n.º 5 (vigor 2014-02-27). Non-payment extinguishes the pending procedure
or, if the decision was already given, makes it ineffective. -/
def art91_status (paid decided : Bool) : FeeStatus :=
  if paid then .ok else if decided then .decisionIneffective else .procedureExtinguished

/-- The deadline is at least 10 and at most 10·65 calendar days after the trigger, for every calendar. -/
theorem art91_deadline_bounds (C : Law.Prazos.Cal) (t : Nat) :
    t + 10 ≤ art91_payDeadline C t ∧ art91_payDeadline C t ≤ t + 10 * (Law.Prazos.W + 1) :=
  ⟨Law.Prazos.addC_ge _ _ _, Law.Prazos.addC_le _ _ _⟩

/-! ## Art. 93 — decision periods and tacit approval -/

inductive Request | authorization | alterationWithVistoria | alterationNoVistoria
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 93 n.º 5 (vigor 2014-02-27). 90 days (authorization, alteration with
vistoria) or 60 days (alteration without vistoria) from entry of the request. -/
def art93_period : Request → Nat
  | .authorization => 90 | .alterationWithVistoria => 90 | .alterationNoVistoria => 60

inductive Outcome | pending | refused | grantedEffective | grantedIneffective
  deriving DecidableEq, Repr

/-- Source: Lei 102/2009 [corpo] art. 93 n.º 6 (vigor 2014-02-27). Without decision within the period the request
is tacitly granted, but ineffective until the fees due are paid. -/
def art93_outcome (r : Request) (decision : Option Bool) (days : Nat) (feesPaid : Bool) : Outcome :=
  match decision with
  | some false => .refused
  | some true => if feesPaid then .grantedEffective else .grantedIneffective
  | none => if art93_period r < days then (if feesPaid then .grantedEffective else .grantedIneffective)
            else .pending

/-- A tacit approval is never effective before the fees are paid (consistent with art. 91 n.º 5). -/
theorem art93_tacit_needs_fees (r : Request) (d : Nat) :
    art93_outcome r none d false ≠ .grantedEffective := by
  simp [art93_outcome]; split <;> simp

/-! ## Art. 94 — communications of external services -/

/-- Source: Lei 102/2009 [corpo] art. 94 n.ºs 1 and 3 (vigor 2014-02-27). Interruption, cessation or change of
object communicated within 30 days; otherwise grave contra-ordenação. -/
def art94_coima (commDay : Option Nat) : Option Grav :=
  match commDay with
  | some d => if d ≤ 30 then none else some .grave
  | none => some .grave

/-! ## Art. 96 — suspension, revocation, reduction -/

/-- Source: Lei 102/2009 [corpo] art. 96 n.º 1 (vigor 1900-01-01). The body may (discretion) suspend, revoke or
reduce on communicated changes, missing essential requirements found by audit, or non-exercise of art. 98
activities. -/
def art96_mayAct (changesCommunicated missingRequirements notExercising : Bool) : Bool :=
  changesCommunicated || missingRequirements || notExercising

/-- Source: Lei 102/2009 [corpo] art. 96 n.º 2 (vigor 1900-01-01). A suspension lasts at most two years. -/
def art96_suspensionOk (start stop : Date) : Bool := decide (stop ≤ Law.Prazos.addMonths start 24)

/-! ## Art. 101 — safety technicians -/

/-- Source: Lei 102/2009 [corpo] art. 101 n.º 2 (vigor 1900-01-01). Minimum technicians per company: 1 up to 50
workers; above 50, two per 1500 (industrial) or 3000 (other) workers or fraction. -/
def art101_technicians (industrial : Bool) (n : Nat) : Nat :=
  if n ≤ 50 then 1
  else let step := if industrial then 1500 else 3000
       2 * ((n + step - 1) / step)

/-- Source: Lei 102/2009 [corpo] art. 101 n.º 2 (vigor 1900-01-01). At least one técnico superior above 50
workers. -/
def art101_minSuperior (n : Nat) : Nat := if n ≤ 50 then 0 else 1

/-- Cliff: the 51st worker doubles the minimum staffing. -/
theorem art101_cliff (ind : Bool) :
    art101_technicians ind 50 = 1 ∧ art101_technicians ind 51 = 2 := by
  cases ind <;> decide

theorem art101_mono (ind : Bool) (a b : Nat) (h : a ≤ b) :
    art101_technicians ind a ≤ art101_technicians ind b := by
  cases ind <;> simp only [art101_technicians, Bool.false_eq_true, if_false, if_true] <;>
    by_cases ha : a ≤ 50 <;> by_cases hb : b ≤ 50 <;> simp [ha, hb] <;> omega

theorem art101_industrial_ge (n : Nat) : art101_technicians false n ≤ art101_technicians true n := by
  simp only [art101_technicians]; split
  · omega
  · simp; omega

/-- The steps of art. 101: two technicians suffice exactly up to 1500 (industrial) / 3000 (other) workers. -/
theorem art101_step (n : Nat) (h : 50 < n) :
    (art101_technicians true n = 2 ↔ n ≤ 1500) ∧ (art101_technicians false n = 2 ↔ n ≤ 3000) := by
  simp only [art101_technicians, Bool.false_eq_true, if_false, if_true]
  have : ¬ n ≤ 50 := by omega
  simp [this]; omega

/-! ## Art. 103 — médico do trabalho -/

/-- Source: Lei 102/2009 [corpo] art. 103 n.ºs 1–3 (vigor 1900-01-01). Specialist recognised by the Ordem, or
recognised technical idoneity, or another physician authorized on insufficiency of doctors — the last only until
four years after the authorization (unless the specialty has meanwhile been obtained, n.º 1). -/
def art103_mayAct (specialist idoneity : Bool) (authorizedOn : Option Date) (today : Date) : Bool :=
  specialist || idoneity ||
  match authorizedOn with
  | some a => decide (today ≤ Law.Prazos.addMonths a 48)
  | none => false

/-! ## Art. 105 — doctor's hours -/

/-- Source: Lei 102/2009 [corpo] art. 105 n.º 2 (vigor 1900-01-01). At least one hour per month per 10 workers or
fraction (industrial or high-risk), per 20 otherwise. -/
def art105_minHours (industrialOrHighRisk : Bool) (n : Nat) : Nat :=
  if industrialOrHighRisk then (n + 9) / 10 else (n + 19) / 20

/-- Source: Lei 102/2009 [corpo] art. 105 n.º 3 (vigor 1900-01-01). A doctor may not cover workers corresponding to
more than 150 hours per month. -/
def art105_capOk (hours : Nat) : Bool := hours ≤ 150

/-- One doctor can cover an establishment iff it has at most 1500 (industrial/high-risk) or 3000 workers. -/
theorem art105_one_doctor_iff (n : Nat) :
    (art105_capOk (art105_minHours true n) = true ↔ n ≤ 1500) ∧
    (art105_capOk (art105_minHours false n) = true ↔ n ≤ 3000) := by
  simp [art105_capOk, art105_minHours]; omega

theorem art105_mono (b : Bool) (a c : Nat) (h : a ≤ c) : art105_minHours b a ≤ art105_minHours b c := by
  cases b <;> simp [art105_minHours] <;> omega

/-! ## Art. 108 — health exams -/

/-- Source: Lei 102/2009 [corpo] art. 108 n.º 3 a) (vigor 2014-02-27). Admission exam before work starts or, if
urgency justifies it, within the 15 following days. -/
def art108_admissionInTime (urgent : Bool) (startDay examDay : Nat) : Bool :=
  examDay ≤ startDay || (urgent && examDay ≤ startDay + 15)

/-- Source: Lei 102/2009 [corpo] art. 108 n.º 6 (vigor 2014-02-27). Dispensa of the admission exam: a) transfer of
the employment relation, same post, no substantial changes; b) contract ≤ 45 days, identical work, same risks, no
known inaptitude, last exam within the previous two years (in months, ≤ 24) known to the doctor. -/
def art108_admissionDispensed (transfer samePost noSubstChange : Bool)
    (contractDays : Nat) (identicalWork sameRisks noInaptitude : Bool) (monthsSinceLastExam : Option Nat)
    (fileKnown : Bool) : Bool :=
  (transfer && samePost && noSubstChange) ||
  (contractDays ≤ 45 && identicalWork && sameRisks && noInaptitude && fileKnown &&
    match monthsSinceLastExam with | some m => m ≤ 24 | none => false)

/-- Source: Lei 102/2009 [corpo] art. 108 n.ºs 3 b) and 4 (vigor 2014-02-27). Periodic exams: yearly for minors and
workers older than 50, every two years otherwise, unless the doctor sets another period. -/
def art108_periodYears (minor : Bool) (age : Nat) (doctorOverride : Option Nat) : Nat :=
  match doctorOverride with
  | some p => p
  | none => if minor || 50 < age then 1 else 2

/-- Source: Lei 102/2009 [corpo] art. 108 n.º 3 c) (vigor 2014-02-27). Occasional exam on substantial changes or on
return after more than 30 days' absence for illness or accident. -/
def art108_occasionalRequired (substantialChange : Bool) (absenceDays : Nat) (illnessOrAccident : Bool) : Bool :=
  substantialChange || (illnessOrAccident && 30 < absenceDays)

/-- Source: Lei 102/2009 [corpo] art. 108 n.º 7 (vigor 2014-02-27). Grave: violating n.ºs 1 or 3, or using a
doctor not qualified under art. 103. -/
def art108_coima (violates13 unqualifiedDoctor : Bool) : Option Grav :=
  if violates13 || unqualifiedDoctor then some .grave else none

/-- Cliff at 50: a 50-year-old adult has biennial exams, a 51-year-old yearly ones. -/
theorem art108_age_cliff : art108_periodYears false 50 none = 2 ∧ art108_periodYears false 51 none = 1 := by decide

/-! ## Art. 111 — accident communications -/

/-- Source: Lei 102/2009 [corpo] art. 111 n.ºs 1 and 3 (vigor 1900-01-01). Fatal accidents and those with serious
physical injury communicated within 24 hours; otherwise grave. -/
def art111_coima (fatal seriousInjury : Bool) (hoursAfter : Option Nat) : Option Grav :=
  if !(fatal || seriousInjury) then none
  else match hoursAfter with
    | some h => if h ≤ 24 then none else some .grave
    | none => some .grave

/-- Source: Lei 102/2009 [corpo] art. 111 n.º 2 (vigor 1900-01-01). Working-time records of the 30 days preceding
the accident (`k` days before the accident). -/
def art111_recordsDay (k : Nat) : Bool := 1 ≤ k && k ≤ 30

/-! ## Arts. 117–118, 121 — transitional rules -/

/-- Source: Lei 102/2009 [corpo] art. 121 (vigor 1900-01-01). Entry into force on the first day of the month after
publication (DR of 2009-09-10). -/
def entryIntoForce : Date := Law.Prazos.addMonths ⟨2009, 9, 1⟩ 1

/-- Source: Lei 102/2009 [corpo] art. 117 n.ºs 2–3 (vigor 1900-01-01). Pending applicants must request the art. 88
vistoria within 30 days of entry into force; otherwise the process is extinguished. -/
def art117_deadline : Date := entryIntoForce.addDays 30

def art117_extinguished (requestedOn : Option Date) : Bool :=
  match requestedOn with
  | some d => decide (art117_deadline < d)
  | none => true

/-- Source: Lei 102/2009 [corpo] art. 117 n.º 4 (vigor 1900-01-01). The authorization period restarts from the
vistoria request and is 120 days. -/
def art117_decisionDeadline (vistoriaRequest : Date) : Date := vistoriaRequest.addDays 120

/-- Source: Lei 102/2009 [corpo] art. 118 (vigor 1900-01-01). Associative external services adapt their statutes
within one year of entry into force. -/
def art118_deadline : Date := Law.Prazos.addMonths entryIntoForce 12

theorem art117_deadline_value : art117_deadline = ⟨2009, 10, 31⟩ := by decide +kernel
theorem art118_deadline_value : art118_deadline = ⟨2010, 10, 1⟩ := by decide +kernel

end Law.Acts.Lei_102_2009.P014
