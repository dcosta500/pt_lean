import Law.Common
import Law.Penal.Frames

/-!
# Lei 31/2003, anexo (adoption procedure provisions), part 14: arts. 169, 173-B, 173-E

## Articles formalized
* **Art. 169** (vigor 1900-01-01): if the inquiry of "n.º 2 do artigo 1973.º do Código Civil" does not accompany the
  petition, the court requests it from the competent social-security body, which must send it within at most 15 days,
  extendable "por igual período, em caso devidamente justificado".
* **Art. 173-B** (vigor 1900-01-01): secrecy of the adoption process and its preliminary procedures (n.º 1); judicial
  authorisation to consult them and extract certificates (n.º 2), with the competent court when no judicial process
  exists; crime of violating the secrecy or using certificates for another purpose, "pena de prisão até 1 ano ou multa
  até 120 dias" (n.º 3).
* **Art. 173-E** (vigor 1900-01-01): requests on prior consent and on judicial entrustment ("confiança judicial") are
  not subject to distribution; they are entered ("averbamento") daily until 12 h.

## Modelling choices and readings
* Art. 169: days are counted as a plain number of days from the court's request; the counting rules (continuous or
  not) come from procedural law and are not applied. "prorrogável por igual período" is read as a single extension of
  15 days, so the absolute ceiling is 30 days; "devidamente justificado" is a `Bool` input. The rule applies only when
  the inquiry did not accompany the petition.
* Art. 173-B n.º 2: "motivos ponderosos" and "interesse legítimo" are `Bool` inputs (judgment). The hearing of the
  Ministério Público is required unless the MP is itself the requester. When there is no judicial process, the
  request goes to the family and minors court of the area of the social-security body's seat; when there is one, the
  text does not say which court, and we read it as the court of that process (`Forum.courtOfProcess`).
  The "condições e limites a fixar na decisão" are not modelled.
* Art. 173-B n.º 3: the penalty is alternative (prison or fine). "até 1 ano" has no stated minimum, so the general
  minimum of CP art. 41 n.º 1 (`Law.Penal.Frames.prisonMin`) applies; "até 120 dias" of fine likewise takes the general
  minimum of CP art. 47 n.º 1 (`Law.Penal.Frames.fineMin`). Durations in days with the 30/360 convention of
  `Law.Penal.Frames`.
* Art. 173-E: the time of entry is minutes after midnight; "até às 12 horas" is read as at most 720 minutes. What
  happens to a request received after 12 h is not stated; it is not modelled.

## Theorems
* `art169_total_le_30`, `art169_extension_needs_justification`: the social-security body never has more than 30 days,
  and more than 15 only with a duly justified extension.
* `art173B_frame_within_general_limits`: the n.º 3 frame lies inside the general CP limits (arts. 41 and 47).
* `art173B_prison_max_substitutable`: the maximum prison term (1 year) does not exceed the CP art. 45 n.º 1
  threshold for substitution by a fine, so any prison sentence under n.º 3 is within that threshold.
* `art173B_mp_requester_no_hearing`: when the MP requests, no separate hearing of the MP is needed.

## Findings
None.

## Left out
The content of the inquiry of CC art. 1973 n.º 2 (not read from the DB in this session); the counting of procedural
time limits; the limits the court fixes in its authorisation decision.
-/

namespace Law.Acts.Lei_31_2003.P014

open Law.Penal.Frames (month year prisonMin fineMin fineMax prisonMaxRegra subst45)

/-! ## Art. 169 — inquiry requested from social security -/

/-- Source: Lei 31/2003 [anexo] art. 169 (vigor 1900-01-01). Basic time limit (days) for the social-security body to send the inquiry: "prazo máximo de 15 dias". -/
def art169Base : Nat := 15

/-- Source: Lei 31/2003 [anexo] art. 169 (vigor 1900-01-01). Time limit in days: 15, or 30 with one duly justified extension "por igual período". -/
def art169Limit (justifiedExtension : Bool) : Nat :=
  if justifiedExtension then art169Base + art169Base else art169Base

/-- Source: Lei 31/2003 [anexo] art. 169 (vigor 1900-01-01). The court must request the inquiry exactly when it did not accompany the petition. -/
def art169CourtMustRequest (inquiryWithPetition : Bool) : Bool := !inquiryWithPetition

/-- Source: Lei 31/2003 [anexo] art. 169 (vigor 1900-01-01). The inquiry sent `elapsed` days after the court's request is on time. -/
def art169OnTime (justifiedExtension : Bool) (elapsed : Nat) : Bool :=
  elapsed ≤ art169Limit justifiedExtension

theorem art169_total_le_30 (j : Bool) (e : Nat) (h : art169OnTime j e = true) : e ≤ 30 := by
  cases j <;> simp [art169OnTime, art169Limit, art169Base] at h <;> omega

theorem art169_extension_needs_justification (e : Nat) (h : 15 < e) :
    art169OnTime false e = false := by
  simp [art169OnTime, art169Limit, art169Base]; omega

/-! ## Art. 173-B — secrecy -/

/-- Source: Lei 31/2003 [anexo] art. 173-B n.º 1 (vigor 1900-01-01). Proceedings covered by secrecy: the adoption process and its preliminary procedures, administrative ones included. -/
inductive Proceeding | adoption | preliminaryJudicial | preliminaryAdministrative
  deriving DecidableEq, Repr

/-- Source: Lei 31/2003 [anexo] art. 173-B n.º 1 (vigor 1900-01-01). Every covered proceeding is secret. -/
def isSecret (_ : Proceeding) : Bool := true

/-- Who files the request for consultation. -/
inductive Requester | ministerioPublico | other
  deriving DecidableEq, Repr

/-- Inputs of a consultation request under n.º 2. -/
structure ConsultRequest where
  requester : Requester
  legitimateInterest : Bool   -- "quem invoque interesse legítimo" (judgment)
  weightyReasons : Bool       -- "motivos ponderosos" (judgment)
  mpHeard : Bool              -- "ouvido o Ministério Público"
  deriving Repr

/-- Source: Lei 31/2003 [anexo] art. 173-B n.º 2 (vigor 1900-01-01). The MP must be heard unless it is the requester. -/
def mpHearingRequired (r : ConsultRequest) : Bool := r.requester != .ministerioPublico

/-- Source: Lei 31/2003 [anexo] art. 173-B n.º 2 (vigor 1900-01-01). The court may authorise consultation and certificates ("pode", so this is a permission, not a duty). -/
def mayAuthorise (r : ConsultRequest) : Bool :=
  r.legitimateInterest && r.weightyReasons && (!mpHearingRequired r || r.mpHeard)

/-- Court to which the request is addressed. -/
inductive Forum | courtOfProcess | familyCourtOfSSSeatArea
  deriving DecidableEq, Repr

/-- Source: Lei 31/2003 [anexo] art. 173-B n.º 2 (vigor 1900-01-01). Without a judicial process, the family and minors court of the area of the social-security body's seat; otherwise (reading) the court of the process. -/
def forum (judicialProcessExists : Bool) : Forum :=
  if judicialProcessExists then .courtOfProcess else .familyCourtOfSSSeatArea

theorem art173B_mp_requester_no_hearing (r : ConsultRequest) (h : r.requester = .ministerioPublico) :
    mayAuthorise r = (r.legitimateInterest && r.weightyReasons) := by
  cases r; subst h; simp [mayAuthorise, mpHearingRequired]

theorem art173B_no_weighty_reasons (r : ConsultRequest) (h : r.weightyReasons = false) :
    mayAuthorise r = false := by
  simp [mayAuthorise, h]

/-- Source: Lei 31/2003 [anexo] art. 173-B n.º 3 (vigor 1900-01-01). Conducts constituting the crime: violating the secrecy, or using certificates for a purpose other than the one expressly alleged. -/
inductive Conduct | breachOfSecrecy | certificateMisuse
  deriving DecidableEq, Repr

/-- Alternative penalties. -/
inductive Penalty
  | prison (days : Nat)
  | fine (days : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 31/2003 [anexo] art. 173-B n.º 3 (vigor 1900-01-01). Maximum prison: 1 year (days, 360-day year). -/
def art173BPrisonMax : Nat := 1 * year

/-- Source: Lei 31/2003 [anexo] art. 173-B n.º 3 (vigor 1900-01-01). Maximum fine: 120 days. -/
def art173BFineMax : Nat := 120

/-- Source: Lei 31/2003 [anexo] art. 173-B n.º 3 (vigor 1900-01-01). A penalty admissible for either conduct: prison up to 1 year or fine up to 120 days, with the general CP minimums. -/
def art173BAdmissible (_ : Conduct) : Penalty → Bool
  | .prison d => prisonMin ≤ d && d ≤ art173BPrisonMax
  | .fine d => fineMin ≤ d && d ≤ art173BFineMax

theorem art173B_frame_within_general_limits (c : Conduct) (p : Penalty)
    (h : art173BAdmissible c p = true) :
    match p with
    | .prison d => prisonMin ≤ d ∧ d ≤ prisonMaxRegra
    | .fine d => fineMin ≤ d ∧ d ≤ fineMax := by
  cases p <;>
    simp [art173BAdmissible, art173BPrisonMax, art173BFineMax, prisonMin, prisonMaxRegra, fineMin, fineMax,
      year, month] at h ⊢ <;> omega

theorem art173B_prison_max_substitutable (c : Conduct) (d : Nat)
    (h : art173BAdmissible c (.prison d) = true) : d ≤ subst45 := by
  simp [art173BAdmissible, art173BPrisonMax, subst45, year] at h ⊢; omega

/-! ## Art. 173-E — no distribution, daily entry until 12 h -/

/-- Kinds of request in the adoption procedure relevant here. -/
inductive RequestKind | priorConsent | judicialEntrustment | other
  deriving DecidableEq, Repr

/-- Source: Lei 31/2003 [anexo] art. 173-E (vigor 1900-01-01). Requests on prior consent and judicial entrustment do not depend on distribution; other requests are outside this article (`none`). -/
def exemptFromDistribution : RequestKind → Option Bool
  | .priorConsent => some true
  | .judicialEntrustment => some true
  | .other => none

/-- Source: Lei 31/2003 [anexo] art. 173-E (vigor 1900-01-01). Latest time of the daily entry, in minutes after midnight: "até às 12 horas". -/
def entryDeadlineMinute : Nat := 12 * 60

/-- Source: Lei 31/2003 [anexo] art. 173-E (vigor 1900-01-01). An entry ("averbamento") of an exempt request made at `minute` of the day complies. -/
def entryOnTime (k : RequestKind) (minute : Nat) : Bool :=
  exemptFromDistribution k == some true && minute ≤ entryDeadlineMinute

end Law.Acts.Lei_31_2003.P014
