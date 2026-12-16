import Law.Common
import Law.Idades.Ages

/-!
# Lei 13/2013 — LPG/NG vehicles: auto/gas professional titles, coimas, entry into force (batch 007)

## Articles formalized ([corpo])
8 (professional title issued by IMT required to exercise the art. 7 activities; automatic issue for
EU/EEA professionals with the recognition decision; tacit approval: proof of the declaration plus proof of
payment of the fee is equivalent to the title; delegation of issuing competence for 5 years, renewable,
revocable at any time), 9 (requirements for the auto/gas mechanic title), 10 (requirements for the auto/gas
technician title), 11 (training courses: IMT certification of training entities, 10-day communication,
5-year delegation, delegated bodies communicate simultaneously), 13 (coima frames, ×3 for legal persons,
halved for negligence, removal of the vehicle), 15 (20 / 20 / 60 % split of coima proceeds),
17 (regulation due within 90 days of publication), 19 (entry into force 90 days after publication,
art. 17 on the day after publication).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* Art. 7: the two professional groups (mecânico de auto/gás, técnico de auto/gás).
* Art. 4 n.ºs 3–4 (the parking bans whose violation art. 13 n.º 1 a) punishes) — only the paragraph
  numbers are used; art. 5 (identification of vehicles) — only as the target of art. 13 n.º 1 b).
* Publication date 2013-01-31 (Diário da República n.º 22/2013, Série I), from the DB header of the act.

## Modelling choices and readings
* Money in integer cents. Coima frames are exact: every base bound is even, so ×3 and ÷2 commute and
  never need rounding (`frame_scaling_exact`).
* Art. 9 n.º 1 a) and art. 10 n.º 2 a) are open lists ("designadamente"): the four listed routes are
  encoded plus a free `otherAdequate` flag. Acceptance by IMT despacho (iii) is a Bool input.
* "Experiência superior a três anos" (iv): strictly more than three calendar years between the start and
  end dates of the experience (`experienceOver3Years`); exactly three years to the day does not suffice.
* Art. 10 n.º 1 a) "Ter mais de 18 anos": read as having completed 18 years (reading R1 of
  `Law.Idades.Ages`, the one that is coherent with majority).
* Art. 9 n.º 2 / art. 10 n.º 3: the integrated course replaces the training requirements (art. 9 n.º 1;
  art. 10 n.º 2) but, for technicians, not the age/schooling requirements of art. 10 n.º 1, which the
  n.º 2 says apply "para além" of the training ones.
* Day counts ("10 dias", "90 dias") are calendar days added to the trigger date (the trigger day not
  counted); whether art. 11 n.º 2's 10 days are business days is not stated, so a calendar reading is used.
* Art. 13 n.º 2 (legal persons ×3) and n.º 4 (negligence ÷2) are applied together when both hold.

## Notes (not findings)
* Art. 8 n.º 5 delegates the issuing competence "referida no número anterior", but n.º 4 is about the
  requirements for free provision of services; the competence is the one in n.º 1. Stale cross-reference
  after renumbering (art. 8 is in its 2015 wording); encoded as delegation of the n.º 1 competence.
* Art. 9 n.º 1 a) iii) and art. 10 n.º 2 a) iii) (both in their original wording) refer to "entidades a que
  se refere o n.º 2 do artigo 8.º"; in the current art. 8 n.º 2 the only entity is IMT; the delegated bodies
  are now in n.º 5. Same renumbering slip; the acceptance is an input regardless of who decides.
* Art. 17 sets the regulation deadline at 90 days after publication, which is exactly the day the rest of
  the law enters into force under art. 19 (`regulation_deadline_eq_entry`): coherent, not a gap.
* Art. 13 n.º 3 orders removal for any violation of art. 4, while the coima (n.º 1 a)) covers only
  n.ºs 3–4; n.º 2 is addressed to the car parks, so in practice removal follows n.ºs 3–4 violations.
  Encoded literally (removal on any art. 4 violation).

## Findings
none.

## Left out
* Art. 11 n.º 1 (certification "nos termos da Portaria n.º 851/2010", adapted by portaria) — the
  certification criteria are in those portarias; certification is an input. Revoked art. 11 n.ºs 6–7 and
  art. 13 n.º 1 c).
* The register duties (art. 8 n.º 7, art. 11 n.º 5 first part) have no decidable condition beyond being kept.
-/

namespace Law.Acts.Lei_13_2013.P007

open Law

/-! ## Calendar helpers -/

/-- Same day and month `n` years later (compared through `Date.key`, so 29 February is handled by the
ordering: `y+n-02-29` sits between 28 February and 1 March). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-! ## Art. 8 — professional titles -/

/-- Source: Lei 13/2013 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The two professional groups. -/
inductive Group | mechanic | technician
  deriving DecidableEq, Repr

/-- How a professional may hold a title. -/
structure TitleFacts where
  /-- A title issued by IMT (or by a delegated body). -/
  issued : Bool
  /-- EU/EEA professional (free provision or establishment). -/
  euProfessional : Bool
  /-- Recognition of qualifications decided at the end of the Lei 9/2009 arts. 6 / 47 procedure. -/
  recognitionDecided : Bool
  /-- The recognition was tacitly granted (deferimento tácito). -/
  tacitApproval : Bool
  /-- Proof of submission of the Lei 9/2009 art. 6 declaration. -/
  declarationProof : Bool
  /-- Proof of payment of the fee due. -/
  feePaidProof : Bool

/-- Source: Lei 13/2013 [corpo] art. 8 n.º 1 (vigor 2015-03-01). Holding a title: issued by IMT;
n.º 2: automatic issue with the recognition decision for EU/EEA professionals; n.º 3: on tacit approval,
proof of the declaration plus proof of payment of the fee is equivalent to the title. -/
def hasTitle (f : TitleFacts) : Bool :=
  f.issued
  || (f.euProfessional && f.recognitionDecided)
  || (f.euProfessional && f.tacitApproval && f.declarationProof && f.feePaidProof)

/-- Source: Lei 13/2013 [corpo] art. 8 n.º 1 (vigor 2015-03-01). Exercising an art. 7 activity
without a title violates n.º 1 (punished by art. 13 n.º 1 d)). -/
def violatesArt8n1 (exercises : Bool) (f : TitleFacts) : Bool := exercises && !hasTitle f

/-- Tacit approval without proof of payment does not stand in for the title (n.º 3 requires both proofs). -/
theorem tacit_without_fee_violates (f : TitleFacts)
    (h1 : f.issued = false) (h2 : f.recognitionDecided = false) (h3 : f.feePaidProof = false) :
    violatesArt8n1 true f = true := by
  simp [violatesArt8n1, hasTitle, h1, h2, h3]

/-! ## Delegation of competence (art. 8 n.ºs 5–6, art. 11 n.ºs 3–4) -/

/-- Source: Lei 13/2013 [corpo] art. 8 n.º 6 (vigor 2015-03-01). Delegation of the issuing competence:
5 years, renewable, revocable at any time. -/
def delegationYears : Nat := 5

/-- A delegation granted on `start`, renewed `renewals` times, possibly revoked on `revokedOn`. -/
structure Delegation where
  start : Date
  renewals : Nat
  revokedOn : Option Date

/-- Source: Lei 13/2013 [corpo] art. 8 n.º 6 (vigor 2015-03-01); Lei 13/2013 [corpo] art. 11 n.º 4
(vigor 2015-03-01). A delegation is in force on `t` if `t` is in [start, start + 5·(1+renewals) years)
and it has not been revoked on or before `t`. -/
def delegationActive (d : Delegation) (t : Date) : Bool :=
  decide (d.start ≤ t) && decide (t < addYears d.start (delegationYears * (1 + d.renewals)))
  && (match d.revokedOn with
      | none => true
      | some r => decide (t < r))

/-- Without a renewal, a delegation lapses exactly 5 years after it was granted. -/
theorem delegation_lapses_without_renewal (s : Date) (r : Option Date) :
    delegationActive ⟨s, 0, r⟩ (addYears s 5) = false := by
  unfold delegationActive delegationYears
  have h : decide (addYears s 5 < addYears s (5 * (1 + 0))) = false :=
    decide_eq_false (Nat.lt_irrefl (addYears s 5).key)
  rw [h]
  simp

/-- Source: Lei 13/2013 [corpo] art. 8 n.º 5 (vigor 2015-03-01). IMT may delegate the issuing
competence to recognised bodies or to associations or other entities, demonstrating knowledge of the
applicable technical provisions (judgment input; the relative clause is read as qualifying every delegate). -/
def mayDelegateTitles (recognisedBody associationOrEntity demonstratesKnowledge : Bool) : Bool :=
  (recognisedBody || associationOrEntity) && demonstratesKnowledge

/-! ## Art. 9 and art. 10 — requirements -/

/-- Source: Lei 13/2013 [corpo] art. 9 n.º 1 a) iv) (vigor 1900-01-01). "Experiência superior a três
anos": strictly more than three years between start and end of the experience. -/
def experienceOver3Years (start finish : Date) : Bool := decide (addYears start 3 < finish)

/-- Exactly three years to the day is not "superior a três anos"; one more day is. -/
theorem experience_cliff :
    experienceOver3Years ⟨2020, 3, 1⟩ ⟨2023, 3, 1⟩ = false ∧
    experienceOver3Years ⟨2020, 3, 1⟩ ⟨2023, 3, 2⟩ = true := by decide

/-- Training routes common to art. 9 n.º 1 a) and art. 10 n.º 2 a). -/
structure Training where
  /-- i) course in the Catálogo Nacional de Qualificações. -/
  cnqCourse : Bool
  /-- ii) RVCC professional certification. -/
  rvccCert : Bool
  /-- iii) other training accepted by despacho of the IMT president (or the delegated entities). -/
  otherAccepted : Bool
  /-- iv) experience dates, if any. -/
  experience : Option (Date × Date)
  /-- iv) CV plus employer declaration corroborating the experience. -/
  cvWithEmployerDecl : Bool
  /-- "designadamente": any other adequate training (judgment input). -/
  otherAdequate : Bool

/-- Source: Lei 13/2013 [corpo] art. 9 n.º 1 a) (vigor 1900-01-01); Lei 13/2013 [corpo] art. 10 n.º 2 a)
(vigor 1900-01-01). Adequate training in automotive mechanics / mechatronics through any listed route. -/
def adequateTraining (t : Training) : Bool :=
  t.cnqCourse || t.rvccCert || t.otherAccepted || t.otherAdequate
  || (match t.experience with
      | none => false
      | some (s, e) => experienceOver3Years s e && t.cvWithEmployerDecl)

/-- Source: Lei 13/2013 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Mechanic: adequate training (a) and a
completed auto/gas mechanic specialty course (b); n.º 2: or a completed integrated auto/gas mechanic course. -/
def mechanicEligible (t : Training) (specialtyCourse integratedCourse : Bool) : Bool :=
  (adequateTraining t && specialtyCourse) || integratedCourse

open Law.Idades.Ages in
/-- Source: Lei 13/2013 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Technician: over 18 (completed years)
and compulsory schooling or equivalent certification; n.º 2: in addition, adequate training and a completed
technician specialty course; n.º 3: or, instead of n.º 2, a completed integrated technician course. -/
def technicianEligible (age : Age) (schooling : Bool) (t : Training)
    (specialtyCourse integratedCourse : Bool) : Prop :=
  completed 18 age ∧ schooling = true ∧
    ((adequateTraining t && specialtyCourse) || integratedCourse) = true

open Law.Idades.Ages in
/-- The integrated course never dispenses a technician from the age and schooling requirements, whereas
for a mechanic it is sufficient on its own. -/
theorem integrated_course_asymmetry (t : Training) (age : Age) (h : age.y < 18) :
    mechanicEligible t false true = true ∧ ¬ technicianEligible age true t false true := by
  refine ⟨by simp [mechanicEligible], ?_⟩
  intro ⟨ha, _⟩
  simp [completed] at ha
  omega

/-! ## Art. 11 — training entities -/

/-- Source: Lei 13/2013 [corpo] art. 11 n.º 2 (vigor 2015-03-01). Certification of a training entity
must be communicated to the competent central services within at most 10 days. -/
def certificationCommunicatedOnTime (certified communicated : Date) : Bool :=
  decide (communicated ≤ Date.addDays certified 10)

/-- Source: Lei 13/2013 [corpo] art. 11 n.º 5 (vigor 2015-03-01). A delegated body communicates its
certifications to IMT simultaneously with the n.º 2 communication. -/
def delegatedCommunicationCompliant (toCentralServices toIMT : Date) : Bool :=
  decide (toIMT = toCentralServices)

/-- Source: Lei 13/2013 [corpo] art. 11 n.º 3 (vigor 2015-03-01). Unlike art. 8 n.º 5, delegation of
certification additionally requires the associations/entities to be declared of public utility
(same reading of the knowledge clause). -/
def mayDelegateCertification (recognisedBody publicUtility demonstratesKnowledge : Bool) : Bool :=
  (recognisedBody || publicUtility) && demonstratesKnowledge

/-! ## Art. 13 — coimas -/

inductive Offence | art4n3n4 | art5 | art8n1
  deriving DecidableEq, Repr

inductive Offender | natural | legal
  deriving DecidableEq, Repr

inductive Culpa | dolo | negligence
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 13/2013 [corpo] art. 13 n.º 1 (vigor 2015-03-01). Base frames: a) 250–1250 € (art. 4
n.ºs 3–4), b) 60–300 € (art. 5), d) 500–2000 € (art. 8 n.º 1). -/
def baseFrame : Offence → Frame
  | .art4n3n4 => ⟨25000, 125000⟩
  | .art5 => ⟨6000, 30000⟩
  | .art8n1 => ⟨50000, 200000⟩

/-- Source: Lei 13/2013 [corpo] art. 13 n.º 2 (vigor 2015-03-01). Legal persons: both limits tripled;
n.º 4: negligence halves the limits. -/
def frame (o : Offence) (w : Offender) (c : Culpa) : Frame :=
  let b := baseFrame o
  let m : Int := match w with | .natural => 1 | .legal => 3
  let f : Frame := ⟨b.lo * m, b.hi * m⟩
  match c with
  | .dolo => f
  | .negligence => ⟨f.lo / 2, f.hi / 2⟩

def allO : List Offence := [.art4n3n4, .art5, .art8n1]
def allW : List Offender := [.natural, .legal]
def allC : List Culpa := [.dolo, .negligence]

/-- Every frame is non-empty, and halving is exact (no rounding needed). -/
theorem frame_scaling_exact :
    allO.all (fun o => allW.all (fun w => allC.all (fun c =>
      decide ((frame o w c).lo ≤ (frame o w c).hi) &&
      decide ((frame o w .negligence).lo * 2 = (frame o w .dolo).lo) &&
      decide ((frame o w .negligence).hi * 2 = (frame o w .dolo).hi)))) = true := by decide

/-- A negligent legal person's frame for unlicensed exercise (750–3000 €) overlaps but exceeds the
intentional natural-person frame (500–2000 €): the ×3 dominates the ÷2. -/
theorem legal_negligent_vs_natural_dolo :
    frame .art8n1 .legal .negligence = ⟨75000, 300000⟩ ∧
    frame .art8n1 .natural .dolo = ⟨50000, 200000⟩ := by decide

/-- Source: Lei 13/2013 [corpo] art. 13 n.º 3 (vigor 2015-03-01). Any violation of art. 4 entails
immediate removal of the vehicle, cumulatively with the n.º 1 a) coima. -/
def removalOrdered (violatesArt4 : Bool) : Bool := violatesArt4

/-! ## Art. 15 — proceeds -/

/-- Source: Lei 13/2013 [corpo] art. 15 (vigor 1900-01-01). Shares in milli-percent: a) 20 % to the
entity that instructs and applies the coima, b) 20 % to the inspecting entity, c) 60 % to the State. -/
def shareInstructing : Rate := 20000
def shareInspecting : Rate := 20000
def shareState : Rate := 60000

/-- The three shares exhaust the proceeds exactly. -/
theorem shares_exhaust (x : Cents) :
    scaled x shareInstructing + scaled x shareInspecting + scaled x shareState = x * 100000 := by
  simp only [scaled, shareInstructing, shareInspecting, shareState]
  omega

/-! ## Arts. 17 and 19 — regulation deadline and entry into force -/

/-- Publication date of Lei 13/2013 (DR n.º 22/2013, Série I, 2013-01-31), from the DB header. -/
def publication : Date := ⟨2013, 1, 31⟩

/-- Source: Lei 13/2013 [corpo] art. 17 (vigor 1900-01-01). The regulation must be issued within
90 days after publication. -/
def regulationDeadline : Date := Date.addDays publication 90

/-- Source: Lei 13/2013 [corpo] art. 19 (vigor 1900-01-01). Entry into force 90 days after
publication, except art. 17, in force on the day after publication. -/
def entryIntoForce (art : Nat) : Date :=
  if art = 17 then Date.addDays publication 1 else Date.addDays publication 90

/-- The regulation deadline falls exactly on the day the law (other than art. 17) enters into force:
2013-05-01; art. 17 itself applies from 2013-02-01. -/
theorem regulation_deadline_eq_entry :
    regulationDeadline = ⟨2013, 5, 1⟩ ∧ entryIntoForce 8 = regulationDeadline ∧
    entryIntoForce 17 = ⟨2013, 2, 1⟩ := by decide +kernel

end Law.Acts.Lei_13_2013.P007
