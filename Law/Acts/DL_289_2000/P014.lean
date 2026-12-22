import Law.Common

/-!
# DL 289/2000 (Regulamento da Lei do Serviço Militar), annex arts. 67 and 80

## Articles formalized
* art. 67 — dispensation from effective service on call-up (LSM art. 34 n.º 6): 15-day filing window from
  notification (n.º 1), documentary instruction (n.º 2), 10-day decision period from entry (n.º 3).
* art. 80 — contra-ordenações: the two coima frames (n.os 1 and 2, in escudos), the competent authority
  (n.º 3) and the 60 % / 40 % split of the proceeds (n.º 4).

## Modelling choices and readings
* Periods are counted in calendar days with `Date.addDays`, day 0 being the notification / entry date and the
  last admissible day being date + 15 (resp. + 10). The article says nothing about business days or about
  how a late filing or late decision is treated; we only decide timeliness.
* Whether the documents are "adequados à comprovação dos factos" (art. 67 n.º 2) is a judgment input (`Bool`).
* Coimas are kept in escudos, as written; the DB text gives no euro conversion.
* The 60/40 split is kept exact in hundredths of an escudo (no rounding rule in the text).
* The duties cited in art. 80 were read from the DB for Lei 174/1999 (LSM): art. 8 (recenseamento militar),
  art. 11 (Dia da Defesa Nacional; n.º 4 makes attendance a duty), art. 57 b) (attend DDN), c) (communicate
  change of residence), d) (present oneself when determined by the competent authority).

## Findings
* Art. 80 n.º 1 (wrong reference): it punishes the breach of the «deveres de recenseamento e de
  comparência ao Dia da Defesa Nacional», and cites for them the «alíneas c) e d) do artigo 57.º
  da LSM» along with arts. 8 and 11. In the LSM in the DB those alíneas are other duties, to
  communicate a change of residence and to present oneself when determined; attendance at the Dia
  da Defesa Nacional is alínea b). Only the reference is claimed, not that the same conduct has
  two frames: n.º 1 describes its duties, and those of c) and d) are punished by n.º 2, which also
  cites them. `applicableFrames_57cd_by_citation` and `art80_frames_overlap_50000_to_100000` only
  show what the citations, taken alone, would give. The wording of art. 57 is that of LO 1/2008;
  neither that act nor the original wording is in the DB, so it was not checked whether the
  alíneas were renumbered.

## Notes (not findings)
* LSM art. 8 (as in the DB) describes recenseamento as information gathered by the Ministry rather than a
  citizen duty; the n.º 1 reference to "deveres de recenseamento" is kept as a duty kind anyway.
* Art. 80 n.º 3 (competence of the chefe do estado-maior do ramo with jurisdiction) is encoded as a plain
  record field; there is nothing to decide.

## Left out
None.
-/

namespace Law.Acts.DL_289_2000.P014

open Law

/-! ## Art. 67 — dispensation procedure -/

/-- Source: DL 289/2000 [anexo] art. 67 n.º 1 (vigor 1900-01-01). Filing window for a dispensation request: 15 days from notification. -/
def requestWindowDays : Nat := 15

/-- Source: DL 289/2000 [anexo] art. 67 n.º 3 (vigor 1900-01-01). Decision period: 10 days from entry of the request. -/
def decisionWindowDays : Nat := 10

/-- A dispensation request to the chief of staff of the branch for which the citizen was called up. -/
structure DispensaRequest where
  notification : Date
  filed        : Date
  /-- judgment input (n.º 2): documents adequate to prove the facts grounding the request -/
  documentsAdequate : Bool

/-- Source: DL 289/2000 [anexo] art. 67 n.º 1 (vigor 1900-01-01). Request is timely: filed on or after notification and within 15 days of it. -/
def requestTimely (r : DispensaRequest) : Bool :=
  r.notification.toDays ≤ r.filed.toDays &&
  r.filed.toDays ≤ r.notification.toDays + requestWindowDays

/-- Source: DL 289/2000 [anexo] art. 67 n.º 2 (vigor 1900-01-01). Request is properly instructed (timely and documented). -/
def requestAdmissible (r : DispensaRequest) : Bool :=
  requestTimely r && r.documentsAdequate

/-- Source: DL 289/2000 [anexo] art. 67 n.º 3 (vigor 1900-01-01). Last day for the decision (calendar date): 10 days after entry. -/
def decisionDeadline (r : DispensaRequest) : Date :=
  r.filed.addDays decisionWindowDays

/-- Source: DL 289/2000 [anexo] art. 67 n.º 3 (vigor 1900-01-01). Decision on date `d` respects the 10-day period from entry. -/
def decisionTimely (r : DispensaRequest) (d : Date) : Bool :=
  d.toDays ≤ r.filed.toDays + decisionWindowDays

/-- For a timely request, any timely decision falls at most 25 days after notification
    (15 to file + 10 to decide): the citizen's maximum wait under art. 67. -/
theorem art67_total_span (r : DispensaRequest) (d : Date)
    (h₁ : requestTimely r = true) (h₂ : decisionTimely r d = true) :
    d.toDays ≤ r.notification.toDays + 25 := by
  simp [requestTimely, decisionTimely, requestWindowDays, decisionWindowDays] at h₁ h₂
  omega

example : requestTimely ⟨⟨2001, 1, 10⟩, ⟨2001, 1, 25⟩, true⟩ = true := by decide
example : requestTimely ⟨⟨2001, 1, 10⟩, ⟨2001, 1, 26⟩, true⟩ = false := by decide
example : decisionDeadline ⟨⟨2001, 1, 10⟩, ⟨2001, 1, 25⟩, true⟩ = ⟨2001, 2, 4⟩ := by decide

/-! ## Art. 80 — contra-ordenações -/

/-- Duties whose breach art. 80 punishes (as cited there; contents read from Lei 174/1999). -/
inductive Duty where
  | recenseamento     -- LSM art. 8
  | diaDefesaNacional -- LSM art. 11 (n.º 4: attendance is a duty)
  | lsm57c            -- LSM art. 57 c): communicate change of residence
  | lsm57d            -- LSM art. 57 d): present oneself when and where determined
  deriving DecidableEq, Repr

/-- A coima frame in escudos. -/
structure Frame where
  min : Nat
  max : Nat
  deriving DecidableEq, Repr

/-- Source: DL 289/2000 [anexo] art. 80 n.º 1 (vigor 1900-01-01). Frame 50 000$00 – 250 000$00. -/
def frameN1 : Frame := ⟨50000, 250000⟩

/-- Source: DL 289/2000 [anexo] art. 80 n.º 2 (vigor 1900-01-01). Frame 20 000$00 – 100 000$00. -/
def frameN2 : Frame := ⟨20000, 100000⟩

/-- Source: DL 289/2000 [anexo] art. 80 n.º 1 (vigor 1900-01-01). Duties covered by n.º 1: LSM arts. 8 and 11 and art. 57 c) and d). -/
def coveredN1 : Duty → Bool
  | .recenseamento | .diaDefesaNacional | .lsm57c | .lsm57d => true

/-- Source: DL 289/2000 [anexo] art. 80 n.º 2 (vigor 1900-01-01). Duties covered by n.º 2: LSM art. 57 c) and d). -/
def coveredN2 : Duty → Bool
  | .lsm57c | .lsm57d => true
  | _ => false

/-- Source: DL 289/2000 [anexo] art. 80 n.º 1 (vigor 1900-01-01). All frames applicable to a breach, read literally (n.os 1 and 2). -/
def applicableFrames (d : Duty) : List Frame :=
  (if coveredN1 d then [frameN1] else []) ++ (if coveredN2 d then [frameN2] else [])

/-- A fine `x` lies within frame `f`. -/
def inFrame (f : Frame) (x : Nat) : Bool := f.min ≤ x && x ≤ f.max

/-- Every duty in art. 80 is punishable (n.º 1 covers all four). -/
theorem art80_every_duty_punishable (d : Duty) : applicableFrames d ≠ [] := by
  cases d <;> decide

/-- By the citations alone, LSM art. 57 c) and d) get the frames of n.os 1 and 2. It shows that
the reference of n.º 1 is wrong; by its description, n.º 1 does not cover those duties. -/
theorem applicableFrames_57cd_by_citation :
    applicableFrames .lsm57c = [frameN1, frameN2] ∧
    applicableFrames .lsm57d = [frameN1, frameN2] ∧ frameN1 ≠ frameN2 := by
  decide

/-- A coima of 30 000$00 fits only the n.º 2 frame and one of 200 000$00 only that of n.º 1; the
two frames share 50 000$00 to 100 000$00. -/
theorem art80_frames_overlap_50000_to_100000 :
    inFrame frameN2 30000 = true ∧ inFrame frameN1 30000 = false ∧
    inFrame frameN1 200000 = true ∧ inFrame frameN2 200000 = false ∧
    (∀ x, inFrame frameN1 x = true ∧ inFrame frameN2 x = true ↔ 50000 ≤ x ∧ x ≤ 100000) := by
  refine ⟨by decide, by decide, by decide, by decide, ?_⟩
  intro x
  simp [inFrame, frameN1, frameN2]
  omega

/-- Source: DL 289/2000 [anexo] art. 80 n.º 3 (vigor 1900-01-01). Authority competent to apply the coimas. -/
def competentAuthority : String :=
  "chefe do estado-maior do ramo com jurisdição sobre o infractor"

/-- Source: DL 289/2000 [anexo] art. 80 n.º 4 (vigor 1900-01-01). State's share of the proceeds, in hundredths of an escudo (60 %). -/
def stateShareCentiEsc (amount : Nat) : Nat := amount * 60

/-- Source: DL 289/2000 [anexo] art. 80 n.º 4 (vigor 1900-01-01). Branch's share of the proceeds, in hundredths of an escudo (40 %). -/
def branchShareCentiEsc (amount : Nat) : Nat := amount * 40

/-- The split of n.º 4 is exhaustive: the two shares add up to the whole coima. -/
theorem art80_split_exhaustive (amount : Nat) :
    stateShareCentiEsc amount + branchShareCentiEsc amount = amount * 100 := by
  simp [stateShareCentiEsc, branchShareCentiEsc]
  omega

end Law.Acts.DL_289_2000.P014
