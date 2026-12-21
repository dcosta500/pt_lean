import Law.Common

/-!
# DL 65/1997 (recintos com diversões aquáticas), batch 007

## Articles formalized
* 9.º: IPDJ authorization for works not subject to municipal licensing / prior communication (RJUE); optional
  20-day reply to a request for clarification; 20-day decision period and tacit approval.
* 13.º: vistoria within 30 days of the art. 12.º n.º 1 request; unfavourable auto bars the licence.
* 14.º: licence within 15 days of the vistoria, on exhibition of the alvará de autorização de utilização;
  presumption of deferral on expiry.
* 16.º: alvará within 15 days of the request, fees paid; presumption of deferral and start of activity on
  communication to the IPDJ (holder of the alvará de autorização de utilização).
* 18.º: three-yearly ex officio renewal after a new vistoria; licence stays valid without vistoria / express
  decision; new licence on altered conditions (new vistoria, 15-day consultation).
* 19.º: caducity if activity does not start within one year of the alvará's emission; new licence per 18 n.º 3.
* 22.º: suspension pending an extraordinary vistoria, held within at most five days.
* 23.º: coima frame 250 to 44 000 EUR for a) and b).
* 24.º: accessory sanctions (interdiction up to two years, closure and cassação), publicity (30 days' posting).
* 26.º: competence to apply coimas (presidente IPDJ below 22 000 EUR, member of Government from 22 000 EUR and for
  accessory sanctions, câmaras for the norms they enforce).
* 27.º: destination of the coimas: 50 % State, 40 % IND, 10 % inspecting body; câmara coimas to the municipality.
* 30.º: transitional regime: vistorias within 60 days of the regulation's entry into force, outcomes a)-c),
  works period up to three months, new vistoria within 30 days.

Also encoded, with its own `Source:` line, from outside the batch: art. 15.º (non-vistoria within the art. 13 n.º 2
period, or no final decision within the art. 14 period, counts as deferral of the licence).

## Modelling choices and readings
* Days are plain day numbers; a period of `k` days from day `s` ends on day `s + k`. The counting regime
  (calendar or working days, transfer of the end) is not modelled. Years (arts. 18, 19, 24) are counted on
  `Date` as same day and month `k` years later (29 February not adjusted) or as months.
* 9 n.º 2-3: the decision period runs from the latest of: receipt; the reply to a clarification request if given
  within the 20 days; otherwise the end of those 20 days. A reply after the 20 days is ignored (the period then
  runs from the end of the 20 days), reading "termo do prazo nele referido" literally.
* 14 n.º 2 / art. 15: tacit deferral is read as arising from silence only; an express refusal within the period
  prevents it (`expressRefusal`).
* 16 n.º 1: "apresentação do requerimento" is a day input (`alvaraRequestDay`). The text does not say whether this
  is the art. 12 n.º 1 request for the licence or a separate request for the alvará (n.º 2 speaks of a "pedido de
  alvará"). Under the first reading the alvará deadline expires before the vistoria deadline
  (`alvara_deadline_before_vistoria_if_same_request`): noted, not claimed.
* 16 n.º 2: the presumption requires the fees to be paid (the n.º 1 period only runs then) and the alvará de
  autorização de utilização.
* "Gravidade que o justifique", "situações excepcionais" are `Bool` inputs. Money in cents.

## Findings
* 13 n.º 5 / 14 n.º 2 (with art. 15): depends on the reading. «Quando o auto de vistoria conclua em
  sentido desfavorável não pode ser emitida a licença de funcionamento» (13 n.º 5). The end of the
  15 days without a licence «confere o direito a presumir que o pedido de licença se encontra
  deferido» (14 n.º 2), and art. 15 makes the lack of a final decision count as deferral. No article
  says whether this also holds after an unfavourable auto.
  - Silence gives the deferral whatever the auto concluded: if the IPDJ stays silent after an
    unfavourable auto, the operator is presumed licensed
    (`unfavourable_vistoria_silence_presumed_licensed`).
  - 13 n.º 5 is the special rule: an unfavourable auto bars the presumed licence as it bars the
    express one. No defect. No theorem encodes this reading.

## Notes (not findings)
* `no_vistoria_still_deferred`: had art. 14 stood alone, a missing vistoria would leave no period running; art. 15
  closes this.
* 18 n.º 1 / n.º 2: the three-yearly renewal has no consequence if omitted; the licence stays valid
  (`licence_valid_without_renewal`).
* 19 n.º 1 counts from the alvará's emission; an alvará presumed under 16 n.º 2 has no emission date, so the
  caducity period never starts (`presumed_alvara_never_lapses`). Drafting gap, harmless in practice.
* Arts. 13, 19, 22, 24, 27, 30 still name the IND while 9, 14, 16, 18, 26 name the IPDJ, I. P. (partial updating
  of the text). Art. 13 n.º 2 is duplicated in the DB text (DB artefact).
* 26: `competence_cutoff` - exactly 22 000 EUR goes to the member of Government; the art. 23 frame
  (max 44 000 EUR) straddles the cutoff.

## Left out
13 n.º 3-4, 18 n.º 3 consultation content and art. 29 remission, 30 n.º 2 (commission composition, art. 21), the
regulation of art. 3.º, RJUE content.
-/

namespace Law.Acts.DL_65_1997.P007

open Law

/-! ## Article 9.º -/

/-- Source: DL 65/1997 [corpo] art. 9 n.º 1 (vigor 2012-04-11). Works in a recinto with diversões aquáticas need
IPDJ authorization when the RJUE subjects them neither to municipal licensing nor to prior communication. -/
def needsIPDJAuthorization (municipalLicensing priorCommunication : Bool) : Bool :=
  !municipalLicensing && !priorCommunication

/-- Outcome of an optional IPDJ request for clarification (art. 9 n.º 2). -/
inductive Clarification
  | none
  | answered (requestDay replyDay : Nat)
  | unanswered (requestDay : Nat)

/-- Source: DL 65/1997 [corpo] art. 9 n.º 2 (vigor 2012-04-11). The applicant may reply to a clarification
request within 20 days. -/
def clarificationReplyDays : Nat := 20

/-- Source: DL 65/1997 [corpo] art. 9 n.º 3 (vigor 2012-04-11). Day from which the 20-day decision period runs:
receipt, the timely reply, or the end of the 20-day reply period. -/
def decisionStart (receipt : Nat) : Clarification → Nat
  | .none => receipt
  | .answered q a => if a ≤ q + clarificationReplyDays then max receipt a else max receipt (q + clarificationReplyDays)
  | .unanswered q => max receipt (q + clarificationReplyDays)

/-- Source: DL 65/1997 [corpo] art. 9 n.º 3 (vigor 2012-04-11). Last day for the authorization. -/
def authorizationDeadline (receipt : Nat) (c : Clarification) : Nat := decisionStart receipt c + 20

/-- Source: DL 65/1997 [corpo] art. 9 n.º 3 (vigor 2012-04-11). Tacit approval: on day `today`, past the
deadline, with no express decision taken by the deadline. -/
def tacitlyAuthorized (receipt : Nat) (c : Clarification) (decisionDay : Option Nat) (today : Nat) : Bool :=
  decide (authorizationDeadline receipt c < today) &&
    match decisionDay with
    | none => true
    | some d => decide (authorizationDeadline receipt c < d)

/-- With a clarification request made after receipt, the decision may take at most 40 days from that request. -/
theorem authorization_deadline_le_forty (receipt q a : Nat) (hq : receipt ≤ q) :
    authorizationDeadline receipt (.answered q a) ≤ q + 40 ∧
    authorizationDeadline receipt (.unanswered q) = q + 40 := by
  simp only [authorizationDeadline, decisionStart, clarificationReplyDays]
  constructor
  · split <;> omega
  · omega

/-- Replying is never worse for the applicant than not replying. -/
theorem reply_not_later (receipt q a : Nat) :
    authorizationDeadline receipt (.answered q a) ≤ authorizationDeadline receipt (.unanswered q) := by
  simp only [authorizationDeadline, decisionStart, clarificationReplyDays]
  split <;> omega

/-! ## Articles 13.º, 14.º, 15.º -/

/-- Source: DL 65/1997 [corpo] art. 13 n.º 2 (vigor 2012-04-11). The vistoria must take place within 30 days of
the art. 12 n.º 1 request. -/
def vistoriaDeadline (requestDay : Nat) : Nat := requestDay + 30

/-- Result of a vistoria (art. 13 n.º 4 auto). -/
inductive Auto | favourable | unfavourable
  deriving DecidableEq

/-- Source: DL 65/1997 [corpo] art. 13 n.º 1 n.º 5 (vigor 2012-04-11), art. 14 n.º 1 (vigor 2012-04-11). The IPDJ
may expressly issue the licence only after a favourable vistoria and on exhibition of the alvará de autorização de
utilização. -/
def mayIssueLicence (auto : Auto) (useAuthorizationShown : Bool) : Bool :=
  auto == .favourable && useAuthorizationShown

/-- Source: DL 65/1997 [corpo] art. 14 n.º 1 (vigor 2012-04-11). Last day for the licence: 15 days after the
vistoria. -/
def licenceDeadline (vistoriaDay : Nat) : Nat := vistoriaDay + 15

/-- Facts of a licence procedure. -/
structure LicenceCase where
  requestDay : Nat
  vistoriaDay : Option Nat
  auto : Auto
  licenceIssued : Bool
  expressRefusal : Bool

/-- Source: DL 65/1997 [corpo] art. 14 n.º 2 (vigor 2012-04-11). Presumed deferral: the 15 days after the
vistoria have run with no licence issued (and, in our reading, no express refusal). -/
def presumedByArt14 (c : LicenceCase) (today : Nat) : Bool :=
  match c.vistoriaDay with
  | none => false
  | some v => decide (licenceDeadline v < today) && !c.licenceIssued && !c.expressRefusal

/-- Source: DL 65/1997 [corpo] art. 15 (vigor 2012-04-11). Deferral also by non-realization of the vistoria
within the art. 13 n.º 2 period, or by lack of final decision within the art. 14 period. -/
def deferredByArt15 (c : LicenceCase) (today : Nat) : Bool :=
  match c.vistoriaDay with
  | none => decide (vistoriaDeadline c.requestDay < today)
  | some v =>
      decide (vistoriaDeadline c.requestDay < v) ||
        (decide (licenceDeadline v < today) && !c.licenceIssued && !c.expressRefusal)

/-- Finding that depends on the reading: if silence counts whatever the auto concluded, after an
unfavourable vistoria, which bars an express licence, it still yields a presumed (art. 14 n.º 2) and
deemed (art. 15) deferral. If art. 13 n.º 5 also bars the presumed licence, there is no defect. -/
theorem unfavourable_vistoria_silence_presumed_licensed (r v today : Nat) (shown : Bool)
    (ht : v + 15 < today) :
    let c : LicenceCase := ⟨r, some v, .unfavourable, false, false⟩
    mayIssueLicence c.auto shown = false ∧ presumedByArt14 c today = true ∧ deferredByArt15 c today = true := by
  simp [mayIssueLicence, presumedByArt14, deferredByArt15, licenceDeadline, vistoriaDeadline]
  omega

/-- Art. 14 alone gives nothing when no vistoria is held; art. 15 then deems the licence granted once the 30 days
have run. -/
theorem no_vistoria_still_deferred (r today : Nat) (a : Auto) (i e : Bool) (ht : r + 30 < today) :
    presumedByArt14 ⟨r, none, a, i, e⟩ today = false ∧ deferredByArt15 ⟨r, none, a, i, e⟩ today = true := by
  simp [presumedByArt14, deferredByArt15, vistoriaDeadline]
  omega

/-! ## Article 16.º -/

/-- Source: DL 65/1997 [corpo] art. 16 n.º 1 (vigor 2012-04-11). Once the licence is granted and the fees paid,
the alvará is due within 15 days of the request. -/
def alvaraDeadline (alvaraRequestDay : Nat) : Nat := alvaraRequestDay + 15

/-- Source: DL 65/1997 [corpo] art. 16 n.º 2 (vigor 2012-04-11). Presumed alvará: licence granted, fees paid,
no alvará by the deadline, applicant holding the alvará de autorização de utilização; activity may start on
communication to the IPDJ. -/
def mayStartOnPresumedAlvara (licenceGranted feesPaid alvaraIssued useAuthorization communicated : Bool)
    (alvaraRequestDay today : Nat) : Bool :=
  licenceGranted && feesPaid && !alvaraIssued && useAuthorization && communicated &&
    decide (alvaraDeadline alvaraRequestDay < today)

/-- Source: DL 65/1997 [corpo] art. 16 n.º 3 (vigor 2012-04-11). Mandatory content of the alvará. -/
structure Alvara where
  recinto : String
  operator : String
  activities : List String
  capacity : String → Option Nat
  issued : Date

/-- Source: DL 65/1997 [corpo] art. 16 n.º 3 d) (vigor 2012-04-11). Every listed activity carries its capacity. -/
def Alvara.complete (a : Alvara) : Bool := a.activities.all (fun x => (a.capacity x).isSome)

/-- If the alvará request is the art. 12 n.º 1 request, the alvará deadline falls before the vistoria deadline,
and before the licence can be due. -/
theorem alvara_deadline_before_vistoria_if_same_request (r v : Nat) (hv : r ≤ v) :
    alvaraDeadline r < vistoriaDeadline r ∧ alvaraDeadline r < licenceDeadline v + 1 := by
  unfold alvaraDeadline vistoriaDeadline licenceDeadline; omega

/-! ## Articles 18.º and 19.º -/

/-- `k` years after a date (same day and month). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DL 65/1997 [corpo] art. 18 n.º 1 (vigor 2012-04-11). Renewal due every three years. -/
def renewalDue (lastGrant : Date) : Date := plusYears lastGrant 3

/-- Source: DL 65/1997 [corpo] art. 18 n.º 2 (vigor 2012-04-11). The licence remains valid unless the IPDJ
expressly revokes it; the lack of vistoria or of an express decision does not end it. -/
def licenceValidAfterRenewalDate (vistoriaHeld expressRevocation : Bool) : Bool :=
  let _ := vistoriaHeld
  !expressRevocation

/-- Omitting the three-yearly renewal never ends the licence. -/
theorem licence_valid_without_renewal (v : Bool) : licenceValidAfterRenewalDate v false = true := rfl

/-- Source: DL 65/1997 [corpo] art. 18 n.º 3 (vigor 2012-04-11). New licence for altered conditions: a new
vistoria under art. 13 and consultation of the infrastructure entities within 15 days of the request. -/
def consultationDeadline (requestDay : Nat) : Nat := requestDay + 15

/-- Source: DL 65/1997 [corpo] art. 18 n.º 3 (vigor 2012-04-11). A new licence on altered conditions needs a new
vistoria. -/
def newLicenceNeedsVistoria (conditionsAltered : Bool) : Bool := conditionsAltered

/-- Source: DL 65/1997 [corpo] art. 19 n.º 1 (vigor 1900-01-01). The licence lapses if activity has not started
within one year of the alvará's emission (`none` = presumed alvará, no emission date). -/
def lapsed (alvaraEmitted : Option Date) (activityStart : Option Date) (today : Date) : Bool :=
  match alvaraEmitted with
  | none => false
  | some e =>
      let limit := plusYears e 1
      decide (limit < today) &&
        match activityStart with
        | none => true
        | some s => decide (limit < s)

/-- Source: DL 65/1997 [corpo] art. 19 n.º 2 n.º 3 (vigor 1900-01-01). After caducity the alvará is seized after
notice, and the holder may apply for a new licence under art. 18 n.º 3 (new vistoria). -/
def afterLapse (isLapsed notified : Bool) : Bool × Bool := (isLapsed && notified, isLapsed)

/-- An alvará presumed under art. 16 n.º 2 has no emission date: the art. 19 period never runs. -/
theorem presumed_alvara_never_lapses (s : Option Date) (today : Date) : lapsed none s today = false := rfl

/-! ## Article 22.º -/

/-- Source: DL 65/1997 [corpo] art. 22 n.º 1 n.º 2 (vigor 1900-01-01). Grounds on which the IND may suspend the
recinto immediately, ex officio or at any interested party's request, until an extraordinary vistoria. -/
def maySuspend (exceptionalRisk accident breachOfRules : Bool) : Bool :=
  exceptionalRisk || accident || breachOfRules

/-- Source: DL 65/1997 [corpo] art. 22 n.º 3 (vigor 1900-01-01). The extraordinary vistoria within at most five
days (of the suspension). -/
def extraordinaryVistoriaDeadline (suspensionDay : Nat) : Nat := suspensionDay + 5

/-! ## Articles 23.º, 24.º, 26.º, 27.º -/

/-- Contraordenações of art. 23. -/
inductive Offence
  | unlicensedActivity   -- a)
  | obstructingInspection -- b)

/-- Source: DL 65/1997 [corpo] art. 23 (vigor 2012-04-11). Coima frame 250 to 44 000 EUR (in cents), for a) and
b) alike. -/
def coimaFrame (_ : Offence) : Cents × Cents := (25000, 4400000)

/-- Source: DL 65/1997 [corpo] art. 23 (vigor 2012-04-11). A coima is within the frame. -/
def coimaLawful (o : Offence) (x : Cents) : Bool := (coimaFrame o).1 ≤ x && x ≤ (coimaFrame o).2

/-- Source: DL 65/1997 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Accessory sanctions, when gravity justifies:
interdiction up to two years (24 months), closure and cassação of the alvará. -/
def interdictionLawful (gravityJustifies : Bool) (months : Nat) : Bool := gravityJustifies && months ≤ 24

/-- Source: DL 65/1997 [corpo] art. 24 n.º 1 b) (vigor 1900-01-01). Closure and cassação only when gravity
justifies. -/
def closureLawful (gravityJustifies : Bool) : Bool := gravityJustifies

/-- Source: DL 65/1997 [corpo] art. 24 n.º 2 a) (vigor 1900-01-01). Posting of the decision in the recinto for
30 days. -/
def postingDays : Nat := 30

/-- Who applies a coima. -/
inductive Authority | presidenteIPDJ | governmentMember | camaraMunicipal
  deriving DecidableEq

/-- Source: DL 65/1997 [corpo] art. 26 (vigor 2012-04-11). Competence: câmaras for the norms they enforce, any
amount; otherwise presidente IPDJ below 22 000 EUR, member of Government from 22 000 EUR. -/
def coimaAuthority (camaraNorm : Bool) (x : Cents) : Authority :=
  if camaraNorm then .camaraMunicipal
  else if x < 2200000 then .presidenteIPDJ else .governmentMember

/-- Source: DL 65/1997 [corpo] art. 26 n.º 2 (vigor 2012-04-11). Accessory sanctions: member of Government. -/
def accessoryAuthority : Authority := .governmentMember

/-- The cutoff: 22 000 EUR exactly goes to the member of Government, and the art. 23 frame straddles it. -/
theorem competence_cutoff :
    coimaAuthority false 2199999 = .presidenteIPDJ ∧ coimaAuthority false 2200000 = .governmentMember ∧
    coimaLawful .unlicensedActivity 2199999 = true ∧ coimaLawful .unlicensedActivity 2200000 = true := by
  decide

/-- Source: DL 65/1997 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Shares (milli-percent): State, IND, inspecting
body. -/
def shares : Rate × Rate × Rate := (50000, 40000, 10000)

/-- Source: DL 65/1997 [corpo] art. 27 (vigor 1900-01-01). Split of a coima (cents, floor), as (State, IND,
inspecting body, municipality); coimas applied by câmaras (art. 26 n.º 3) go wholly to the municipality. -/
def split (byCamara : Bool) (x : Cents) : Cents × Cents × Cents × Cents :=
  if byCamara then (0, 0, 0, x)
  else (x * shares.1 / 100000, x * shares.2.1 / 100000, x * shares.2.2 / 100000, 0)

/-- The art. 27 n.º 1 shares add up to 100 %. -/
theorem shares_total : shares.1 + shares.2.1 + shares.2.2 = 100000 := by decide

/-! ## Article 30.º -/

/-- Source: DL 65/1997 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Transitional vistorias within 60 days of the
regulation's entry into force. -/
def transitionalVistoriaDeadline (regulationInForce : Nat) : Nat := regulationInForce + 60

/-- Source: DL 65/1997 [corpo] art. 30 n.º 4 n.º 6 (vigor 1900-01-01). Outcomes of the transitional auto; works
period at most three months; conformity leads to the alvará by the IND. -/
inductive TransitionalAuto
  | closeAndCassate
  | works (months : Nat)
  | conforms

/-- Source: DL 65/1997 [corpo] art. 30 n.º 4 b) (vigor 1900-01-01). A works period may not exceed three months. -/
def TransitionalAuto.lawful : TransitionalAuto → Bool
  | .works m => decide (m ≤ 3)
  | _ => true

/-- Source: DL 65/1997 [corpo] art. 30 n.º 5 (vigor 1900-01-01). After the works period, a new vistoria within
30 days, ending in closure or opening. -/
def followUpVistoriaDeadline (worksPeriodEnd : Nat) : Nat := worksPeriodEnd + 30

end Law.Acts.DL_65_1997.P007
