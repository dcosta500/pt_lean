import Law.Common
import Law.Urbanismo.Expropriacoes

/-!
# Lei 168/1999 (Código das Expropriações) — batch 007

Text read from `data/dre.sqlite3` (all articles of this batch carry vigor 1900-01-01, original wording).

## Articles formalized
* `[decreto]` art. 2 (mais-valia: exclusive competence of the municipal assembly for urbanisation works
  and municipal / inter-municipal roads; municipal council fixes the benefited areas; entry into force
  15 days after publication in the 2.ª série), art. 4 (entry into force 60 days after publication,
  DR of 1999-09-18 per the DB header).
* `[anexo]` art. 3 (6-year phased programme; total expropriation on request, a) or b); extension to
  the area outside the DUP), 10 (contents of the resolution, parcel identification, 300 m cadastral
  rule, map scales 1:1000 / 1:2000), 11 (private-law acquisition duty and exceptions, 20 / 30-day
  answer windows, right to request the DUP, unidade de cultura disregarded on agreement),
  18 (occupation of neighbouring land: 15-day prior notice, vistoria on demand precedes occupation),
  22 (auto de posse contents, copies within 5 days), 35 (proposal 15 days after DUP, 15-day answer,
  litigious path, 8-day clarifications), 37 (deed within 8 days, contents, sharing of a global sum,
  latecomers), 52 (20-day appeal, immediate release of the agreed amount, 10-day request for the
  disputed share against guarantee, substitution of the deposit), 53 (title disputes: 30-day incident,
  no dependent payment without caução), 54 (10-day reclamação, standing of the expropriante,
  10-day remittance or avocation), 55 (total expropriation within the appeal window, 20 / 10 days,
  increments only against guarantee, buyers' order of preference), 60 (20-day response and reply),
  61 (evaluation ≤ 30 days, no second evaluation, preparo on the appellant only, fine ≤ 10 UC),
  65 (decision 30 days after the allegations term), 66 (10-day deposit, no appeal to the STJ on the
  value save where always admissible), 72 (30-day impugnation, 10-day answer, 10-day complementary
  deposit, enforcement), 75 (10 days to order notification, 15 days to answer, presumption of truth),
  78 (20-day opposition, second evaluation always possible, licitação), 82 (requisition: RCM,
  portaria contents, 15 working days to complain), 85 (beneficiary's duties and liability, caução,
  budget line, tacit refusal after 15 days).

## Modelling choices
* Deadlines are day numbers (`Nat`) relative to the trigger the article names; art. 98 (read: non-
  judicial periods per CPA arts. 72–73, judicial ones per CPC) decides how days are counted, and the
  caller supplies day numbers already counted that way. Art. 82 n.º 4 says "dias úteis" explicitly and
  is computed with `bdAdd` of `Law.Urbanismo.Expropriacoes` (Mon–Fri minus fixed holidays).
* Judgment calls ("necessário", "interesse económico … determinado objectivamente", "motivo
  justificativo", "dolo ou culpa grave", fault / vice / force majeure) are `Bool` inputs.
* Money in cents (`Law.Cents`).

## Notes (not findings)
* Art. 35 n.º 3 triggers the litigious path on "falta de resposta" or lack of interest in the
  counter-proposal; a plain refusal without counter-proposal is not named (art. 11 n.º 6 names
  "recusa"). Art. 38 n.º 1 ("Na falta de acordo … é este fixado por arbitragem") covers it, so this is
  a drafting gap without effect (`art35_refusal_not_named`).
* Art. 78 n.º 2 borrows the appeal procedure "salvo no que respeita à segunda avaliação, que é sempre
  possível", i.e. a deliberate exception to art. 61 n.º 6; same pattern in art. 84 n.º 4 c).
* Art. 82 n.º 4 "contado a partir da data da notificação ou da publicação" does not say which date
  governs when both exist; the earlier / later readings differ (`art82_readings_differ`). Natural
  reading: notification for the notified owner. Noted as an ambiguity, not a finding.
* Art. 85 n.º 5 ("A pretensão presume-se indeferida") has no explicit antecedent in art. 85; read as
  the request for requisition (art. 82 n.º 2, "a solicitação de uma das entidades").
* Cross-references checked against the DB text: 11 → 9 n.º 2, 10 n.º 5, 15; 18 → 11 n.º 4, 21, 71–72;
  37 → 36 n.º 1 b); 52 → 37 n.ºs 3–4, 51 n.º 5; 54 → 42 n.º 2; 55 → 3 n.º 2, 51 n.º 3; 66 → 52 n.ºs 2–4;
  72 → 53 n.º 3, 71 n.ºs 2, 4; 78 → 77 n.ºs 1 d)–e), 2; 82 → 81, 85 n.º 4; 85 → 84 n.º 4. All coherent.

## Findings
None.

## Left out
The documentary contents of deeds and notices beyond completeness checks; Lei 2030 art. 17 (cited by
decreto art. 2) is not read or modelled; CPC rules referred to by arts. 52, 60, 61.
-/

namespace Law.Acts.Lei_168_1999.P007
open Law Law.Date

/-- A deadline of `k` days counted from day `trigger` is met on day `t`. -/
def within (trigger k t : Nat) : Bool := t ≤ trigger + k

/-! ## Decreto arts. 2 and 4 -/

/-- Works for which mais-valia is regulated. -/
inductive Works | urbanisation | municipalRoad | interMunicipalRoad | other
  deriving DecidableEq, Repr

/-- Source: Lei 168/1999 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Regulation of the mais-valia charge
and delimitation belong "exclusivamente à assembleia municipal" for urbanisation works or municipal /
inter-municipal roads (`true`); for other works this article assigns nothing (`false`). -/
def assemblyExclusive : Works → Bool
  | .other => false
  | _ => true

/-- Source: Lei 168/1999 [decreto] art. 2 n.º 2 (vigor 1900-01-01). The câmara municipal determines the
concretely benefited areas in the cases of n.º 1. -/
def councilFixesAreas (w : Works) : Bool := assemblyExclusive w

/-- Source: Lei 168/1999 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Those regulations / deliberations
enter into force 15 days after publication in the 2.ª série. -/
def regulationInForce (pub : Date) : Date := addDays pub 15

/-- Source: Lei 168/1999 [decreto] art. 4 (vigor 1900-01-01). The law enters into force 60 days after
publication (DR n.º 219/1999 of 1999-09-18). -/
def lawPublication : Date := ⟨1999, 9, 18⟩
def lawInForce : Date := addDays lawPublication 60

example : lawInForce = ⟨1999, 11, 17⟩ := by decide +kernel

/-! ## Art. 3: limit of expropriation, total expropriation -/

/-- Source: Lei 168/1999 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Future needs may be served only by a
phased, scheduled programme of at most six years (in months: 72). -/
def phasedProgrammeOk (scheduled : Bool) (months : Nat) : Bool := scheduled && months ≤ 72

/-- Source: Lei 168/1999 [anexo] art. 3 n.ºs 2–3 (vigor 1900-01-01). On partial expropriation the owner
may request total expropriation if a) the remainder does not proportionally keep the same cómodos, or
b) those cómodos have no objective economic interest; n.º 3 applies the same to the part of the area
outside the DUP. `isPartial` = only part of the prédio is expropriated. -/
def totalExpropriationRight (isPartial lossOfComodos noEconomicInterest : Bool) : Bool :=
  isPartial && (lossOfComodos || noEconomicInterest)

theorem total_needs_partial (a b : Bool) : totalExpropriationRight false a b = false := by
  cases a <;> cases b <;> rfl

/-! ## Art. 10: resolution to expropriate -/

/-- Source: Lei 168/1999 [anexo] art. 10 n.º 1 a)–d) (vigor 1900-01-01). Mandatory contents of the
reasoned resolution. -/
structure Resolution where
  causeAndNorm : Bool
  goodsOwnersInterested : Bool
  costEstimate : Bool
  planningRules : Bool
  /-- n.º 4: the estimate rests on a prior valuation by an official-list expert, with report. -/
  expertReport : Bool
  /-- n.º 5: notified by registered letter with acknowledgement of receipt. -/
  notifiedRegisteredAR : Bool

/-- Source: Lei 168/1999 [anexo] art. 10 n.ºs 1, 4, 5 (vigor 1900-01-01). -/
def Resolution.valid (r : Resolution) : Bool :=
  r.causeAndNorm && r.goodsOwnersInterested && r.costEstimate && r.planningRules && r.expertReport &&
  r.notifiedRegisteredAR

/-- Source: Lei 168/1999 [anexo] art. 10 n.º 2 (vigor 1900-01-01). The cadastral limits of the prédio
must appear on the parcel plan iff there is a cadastral plan and they lie less than 300 m from the
parcel limits (distance in metres). -/
def showCadastralLimits (cadastralPlan : Bool) (distM : Nat) : Bool := cadastralPlan && distM < 300

/-- Source: Lei 168/1999 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Scale `1:den` of the parcel plan:
the cadastral scale if there is a geometric cadastre; otherwise "não inferior a 1:1000" inside urban
perimeters and 1:2000 outside, i.e. `den ≤ 1000` / `den ≤ 2000`. -/
def scaleOk (cadastreDen : Option Nat) (insideUrban : Bool) (den : Nat) : Bool :=
  match cadastreDen with
  | some c => den == c
  | none => if insideUrban then den ≤ 1000 else den ≤ 2000

theorem scale_inside_implies_outside (den : Nat) (h : scaleOk none true den = true) :
    scaleOk none false den = true := by
  simp [scaleOk] at *; omega

/-! ## Art. 11: acquisition under private law -/

/-- Source: Lei 168/1999 [anexo] art. 11 n.º 1 (vigor 1900-01-01). The private-law attempt is due
before the DUP request, save in art. 15 cases (urgency) and where it is legally or materially
impossible. -/
def privateAttemptRequired (urgent15 impossible : Bool) : Bool := !(urgent15 || impossible)

/-- Source: Lei 168/1999 [anexo] art. 11 n.ºs 4–5 (vigor 1900-01-01). Answer window: 20 days from
receipt of the proposal, or 30 days from the last newspaper publication when owners are unknown or the
letters were returned (editais). Returns the last day. -/
def answerDeadline (viaEditais : Bool) (receipt lastPub : Nat) : Nat :=
  if viaEditais then lastPub + 30 else receipt + 20

inductive Answer | none | refusal | counter (interesting : Bool) | accept
  deriving DecidableEq, Repr

/-- Source: Lei 168/1999 [anexo] art. 11 n.º 6 (vigor 1900-01-01). Refusal, no answer within the
window, or a counter-proposal of no interest gives "de imediato" the right to request the DUP. -/
def mayRequestDUP (a : Answer) (deadline t : Nat) : Bool :=
  match a with
  | .refusal => true
  | .none => deadline < t
  | .counter i => !i
  | .accept => false

theorem dup_request_monotone (a : Answer) (d t t' : Nat) (h : t ≤ t')
    (hm : mayRequestDUP a d t = true) : mayRequestDUP a d t' = true := by
  cases a <;> simp [mayRequestDUP] at * <;> omega

/-- Source: Lei 168/1999 [anexo] art. 11 n.º 7 (vigor 1900-01-01). With agreement, private acquisition
may take place even if the parcel or remainder is below the unidade de cultura (areas are inputs). -/
def privateAcquisitionAllowed (agreement : Bool) (_area _unidadeCultura : Nat) : Bool := agreement

theorem art11_n7_area_irrelevant (g : Bool) (a a' u u' : Nat) :
    privateAcquisitionAllowed g a u = privateAcquisitionAllowed g a' u' := rfl

/-! ## Art. 18: occupation of neighbouring land -/

/-- Source: Lei 168/1999 [anexo] art. 18 n.ºs 2–3 (vigor 1900-01-01). Known owners: notice by registered
letter at least 15 days before; any of them may demand a vistoria ad perpetuam rei memoriam, which
"precede sempre a ocupação". Unknown owners: editais as in art. 11 n.º 4. -/
def occupationAllowed (ownersKnown : Bool) (noticeDay occDay : Nat) (editais : Bool)
    (vistoriaRequested vistoriaDone : Bool) : Bool :=
  (if ownersKnown then noticeDay + 15 ≤ occDay else editais) && (!vistoriaRequested || vistoriaDone)

theorem occupation_earliest (n o : Nat) (e : Bool) :
    occupationAllowed true n o e false false = true ↔ n + 15 ≤ o := by
  simp [occupationAllowed]

/-! ## Art. 22: auto de posse -/

/-- Source: Lei 168/1999 [anexo] art. 22 n.ºs 1–2 (vigor 1900-01-01). Contents: a) interested parties
identified or expressly said unknown; b) DR of the DUP/urgency or possession order; c) vistoria report
annexed; n.º 2 physical description when matrix / registry cannot identify the prédio. -/
def autoPosseComplete (ident dr vistoria : Bool) (registryIdentifies physicalDescription : Bool) : Bool :=
  ident && dr && vistoria && (registryIdentifies || physicalDescription)

/-- Source: Lei 168/1999 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Copies sent by registered letter
within 5 days. -/
def autoCopiesOnTime (autoDay sentDay : Nat) : Bool := within autoDay 5 sentDay

/-! ## Art. 35: proposal by the expropriating entity -/

/-- Source: Lei 168/1999 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Proposal within 15 days of the DUP
publication. -/
def proposalOnTime (dupPub sent : Nat) : Bool := within dupPub 15 sent

/-- Source: Lei 168/1999 [anexo] art. 35 n.ºs 2–3 (vigor 1900-01-01). 15 days to answer; no answer, or
no interest of the entity in the counter-proposal, starts the litigious expropriation (`true`). -/
def litigiousLiteral (a : Answer) (receipt t : Nat) : Bool :=
  match a with
  | .none => receipt + 15 < t
  | .counter i => !i
  | _ => false

/-- A plain refusal is not named by art. 35 n.º 3 (see note; art. 38 n.º 1 covers it). -/
theorem art35_refusal_not_named (r t : Nat) : litigiousLiteral .refusal r t = false := rfl

/-- Source: Lei 168/1999 [anexo] art. 35 n.º 4 (vigor 1900-01-01). Written clarifications within 8 days
of being notified for that purpose. -/
def clarificationOnTime (notified answered : Nat) : Bool := within notified 8 answered

/-! ## Art. 37: deed or auto of amicable expropriation -/

/-- Source: Lei 168/1999 [anexo] art. 37 n.ºs 1–2 (vigor 1900-01-01). Drawn up within 8 days of the
communication of the agreement, stating indemnity and payment form, DR date and number of the DUP,
extract of the parcel plan. -/
def deedOk (commDay deedDay : Nat) (indemnity dr extract : Bool) : Bool :=
  within commDay 8 deedDay && indemnity && dr && extract

inductive GlobalSum | sharedByAgreement | toDesignee | deposited
  deriving DecidableEq, Repr

/-- Source: Lei 168/1999 [anexo] art. 37 n.ºs 3–4 (vigor 1900-01-01). A global sum is shared as agreed;
without agreement on the sharing it goes to the person designated by all, else it is deposited to the
order of the judge (partition under the CPC). -/
def globalSumFate (agreeSharing allDesignate : Bool) : GlobalSum :=
  if agreeSharing then .sharedByAgreement else if allDesignate then .toDesignee else .deposited

/-- Source: Lei 168/1999 [anexo] art. 37 n.º 5 (vigor 1900-01-01). A latecomer interested party gets
only reconstitution of the position it would have had in the agreement, save dolo or culpa grave of the
entity (`true` = remedy limited to reconstitution). -/
def latecomerLimitedToReconstitution (doloOrCulpaGrave : Bool) : Bool := !doloOrCulpaGrave

/-! ## Arts. 52–53: appeal, release of deposits, title disputes -/

/-- Source: Lei 168/1999 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Appeal (including subordinate) within
20 days of the notification under art. 51 n.º 5. -/
def appealDays : Nat := 20
def appealOnTime (notif t : Nat) : Bool := within notif appealDays t

/-- Source: Lei 168/1999 [anexo] art. 52 n.º 3 (vigor 1900-01-01). With an appeal, the agreed amount is
released at once, retaining if necessary the probable costs. -/
def releasedAtOnce (agreed probableCosts : Cents) (retain : Bool) : Cents :=
  if retain then max 0 (agreed - probableCosts) else agreed

/-- Source: Lei 168/1999 [anexo] art. 52 n.º 4 (vigor 1900-01-01). Within 10 days of that decision's
notification, a holder may obtain its share of the disputed part against a bank guarantee / surety of
equal amount. -/
def disputedRelease (notif req : Nat) (share guarantee : Cents) : Cents :=
  if req ≤ notif + 10 ∧ share ≤ guarantee then share else 0

theorem disputed_release_secured (n r : Nat) (s g : Cents) (hg : 0 ≤ g) :
    disputedRelease n r s g ≤ g := by
  unfold disputedRelease Cents at *; split <;> omega

/-- Source: Lei 168/1999 [anexo] art. 52 n.º 5 (vigor 1900-01-01). If the n.º 4 right is not exercised,
the entity may ask to replace the deposit of the disputed part by a caução. -/
def mayReplaceDepositByCaucao (n4Exercised : Bool) : Bool := !n4Exercised

/-- Source: Lei 168/1999 [anexo] art. 53 n.ºs 2–3 (vigor 1900-01-01). The title incident is decided
within 30 days; while title is not definitively settled, no payment depending on it is made without
caução. -/
def incidentOnTime (filed decided : Nat) : Bool := within filed 30 decided
def paymentAllowed53 (dependsOnTitle settled caucao : Bool) : Bool :=
  !dependsOnTitle || settled || caucao

theorem payment53_secured (s c : Bool) (h : paymentAllowed53 true s c = true) : s || c := by
  cases s <;> cases c <;> simp_all [paymentAllowed53]

/-! ## Art. 54: reclamação -/

inductive Party | expropriado | expropriante | otherInterested
  deriving DecidableEq, Repr

/-- Source: Lei 168/1999 [anexo] art. 54 n.º 1 (vigor 1900-01-01). Within 10 days of knowledge; the
expropriante only for irregularities not imputable to it. -/
def reclamacaoAdmissible (p : Party) (imputableToEntity : Bool) (known filed : Nat) : Bool :=
  (p != .expropriante || !imputableToEntity) && within known 10 filed

/-- Source: Lei 168/1999 [anexo] art. 54 n.º 2 (vigor 1900-01-01). The file must reach the judge within
10 days of the reclamação, else the court avocates it on the claimant's participation. -/
def avocation (filed : Nat) (remitted : Option Nat) (now : Nat) (participation : Bool) : Bool :=
  participation && filed + 10 < now &&
    (match remitted with
     | none => true
     | some r => filed + 10 < r && now < r)

/-- Source: Lei 168/1999 [anexo] art. 54 n.ºs 4–5 (vigor 1900-01-01); with art. 42 n.º 2 a) (vigor
1900-01-01). Unfounded → file back to the entity; founded → acts to be repeated and the arbitration
functions pass to the judge. `true` = judge takes over. -/
def judgeTakesOver (founded : Bool) : Bool := founded

/-! ## Art. 55: total expropriation in court -/

/-- Source: Lei 168/1999 [anexo] art. 55 n.ºs 1–3 (vigor 1900-01-01). Request within the appeal period
(art. 52 n.º 1: 20 days); entity answers within 20 days; judge decides within 10. -/
def totalRequestOnTime (notif t : Nat) : Bool := appealOnTime notif t
def totalAnswerDays : Nat := 20
def totalDecisionDays : Nat := 10

/-- Source: Lei 168/1999 [anexo] art. 55 n.º 5 (vigor 1900-01-01). Before the total-expropriation
decision is final, the increment is paid only against guarantee of equal amount. -/
def incrementPaid (final : Bool) (incr guarantee : Cents) : Cents :=
  if final || incr ≤ guarantee then incr else 0

theorem incr55_secured (i g : Cents) (h : incrementPaid false i g ≠ 0) : i ≤ g := by
  unfold incrementPaid at h; by_cases hc : i ≤ g
  · exact hc
  · simp [hc] at h

inductive Buyer | legalPreference | confining
  deriving DecidableEq, Repr

/-- Source: Lei 168/1999 [anexo] art. 55 n.º 6 (vigor 1900-01-01). The part not needed may be acquired
by holders of a legal preference, then by confining owners, "por esta ordem". -/
def buyerOf (prefWants confiningWants : Bool) : Option Buyer :=
  if prefWants then some .legalPreference else if confiningWants then some .confining else none

theorem confining_only_if_no_pref (p c : Bool) (h : buyerOf p c = some .confining) : p = false := by
  cases p <;> cases c <;> simp_all [buyerOf]

/-! ## Arts. 60, 61, 65, 66: appeal procedure -/

/-- Source: Lei 168/1999 [anexo] art. 60 n.º 1 (vigor 1900-01-01). Response within 20 days of the
notification of the admission; reply to a subordinate appeal within 20 days of its admission. -/
def responseOnTime (admissionNotif t : Nat) : Bool := within admissionNotif 20 t
def replyOnTime (subAdmissionNotif t : Nat) : Bool := within subAdmissionNotif 20 t

/-- Source: Lei 168/1999 [anexo] art. 61 n.ºs 2, 4, 6, 7 (vigor 1900-01-01). Evaluation term fixed by
the court ≤ 30 days; preparo borne by the appellant only, even if exempt from costs; no second
evaluation; fine up to 10 UC for unjustified non-compliance. -/
def evalTermOk (term : Nat) : Bool := term ≤ 30
def preparoPayer (_appellantExempt : Bool) : String := "recorrente"
def secondEvaluation61 : Bool := false
def fine61Ok (late justified : Bool) (uc fine : Cents) : Bool :=
  if late && !justified then 0 ≤ fine && fine ≤ 10 * uc else fine == 0

/-- Source: Lei 168/1999 [anexo] art. 65 (vigor 1900-01-01). Decision within 30 days of the term fixed
for the parties' allegations. -/
def decisionOnTime (allegTerm t : Nat) : Bool := within allegTerm 30 t

/-- Source: Lei 168/1999 [anexo] art. 66 n.ºs 3, 5 (vigor 1900-01-01). Deposit ordered within 10 days;
no appeal to the STJ of the Relação ruling fixing the value, save where appeal is always admissible. -/
def deposit66OnTime (order t : Nat) : Bool := within order 10 t
def stjAppealOnValue (alwaysAdmissible : Bool) : Bool := alwaysAdmissible

/-! ## Art. 72: impugnation of deposited amounts -/

inductive Step72 | paid | enforcedFromCaucoes
  deriving DecidableEq, Repr

/-- Source: Lei 168/1999 [anexo] art. 72 n.ºs 1–4 (vigor 1900-01-01). Impugnation within 30 days of the
art. 71 n.º 2 notification; answer within 10; complementary deposit within 10 of the decision, failing
which payment is enforced from the cauções (and art. 71 n.º 4). -/
def impugnationOnTime (notif t : Nat) : Bool := within notif 30 t
def answer72OnTime (admitted t : Nat) : Bool := within admitted 10 t
def step72 (decision depositDay : Nat) : Step72 :=
  if depositDay ≤ decision + 10 then .paid else .enforcedFromCaucoes

/-! ## Arts. 75, 78: reversion -/

/-- Source: Lei 168/1999 [anexo] art. 75 n.ºs 1, 4 (vigor 1900-01-01). Notification ordered within 10
days of receipt; answer within 15 days; facts not contested by the entity are presumed true (rebuttable). -/
def order75OnTime (receipt t : Nat) : Bool := within receipt 10 t
def answer75OnTime (notif t : Nat) : Bool := within notif 15 t
def presumedTrue (contestedByEntity contraryProof : Bool) : Bool := !contestedByEntity && !contraryProof

/-- Source: Lei 168/1999 [anexo] art. 78 n.ºs 1–3 (vigor 1900-01-01). Opposition within 20 days of the
citation; the court evaluation follows the appeal procedure but a second evaluation "é sempre possível";
after the value is final, absent the art. 77 n.º 2 agreement, licitação among the requesters. -/
def opposition78OnTime (citation t : Nat) : Bool := within citation 20 t
def secondEvaluation78 : Bool := true
def licitacao78 (valueFinal agreement77 : Bool) (requesters : Nat) : Bool :=
  valueFinal && !agreement77 && 2 ≤ requesters

/-! ## Arts. 82, 85: requisition -/

/-- Source: Lei 168/1999 [anexo] art. 82 n.ºs 1–3 (vigor 1900-01-01). Prior RCM recognising necessity;
portaria of the competent member of Government stating object, start and end of use, minimum amount,
deadline and payer of the indemnity, and beneficiary. -/
structure Portaria where
  object : Bool
  start : Bool
  stop : Bool
  minAmount : Bool
  payDeadline : Bool
  payer : Bool
  beneficiary : Bool

def requisitionValid (rcm : Bool) (p : Portaria) : Bool :=
  rcm && p.object && p.start && p.stop && p.minAmount && p.payDeadline && p.payer && p.beneficiary

/-- Source: Lei 168/1999 [anexo] art. 82 n.º 4 (vigor 1900-01-01). Complaint within 15 working days
from notification or publication (day numbers as `Date.toDays`). -/
def complaintBy (start : Nat) : Nat := Law.Urbanismo.Expropriacoes.bdAdd start 15
def complaintByEarlier (notif pub : Nat) : Nat := complaintBy (min notif pub)
def complaintByLater (notif pub : Nat) : Nat := complaintBy (max notif pub)

theorem art82_readings_differ :
    complaintByEarlier (toDays ⟨2025, 3, 3⟩) (toDays ⟨2025, 3, 10⟩) ≠
    complaintByLater (toDays ⟨2025, 3, 3⟩) (toDays ⟨2025, 3, 10⟩) := by decide +kernel

/-- Source: Lei 168/1999 [anexo] art. 85 n.º 2 (vigor 1900-01-01). The beneficiary answers for damage
during the requisition unless due to the owner, to a vice of the thing, or to fortuitous event / force
majeure. -/
def beneficiaryLiable (damage ownerFault vice forceMajeure : Bool) : Bool :=
  damage && !(ownerFault || vice || forceMajeure)

/-- Source: Lei 168/1999 [anexo] art. 85 n.ºs 3–4 (vigor 1900-01-01). A private institution of public
interest must prove the indemnity fund is guaranteed; a public entity's portaria must name the budget
line and its cativação. -/
inductive Requester | privatePublicInterest | publicEntity
  deriving DecidableEq, Repr

def fundingOk : Requester → (caucaoDoc budgetLine : Bool) → Bool
  | .privatePublicInterest, c, _ => c
  | .publicEntity, _, b => b

/-- Source: Lei 168/1999 [anexo] art. 85 n.º 5 (vigor 1900-01-01). The request is presumed refused if no
decision within 15 days. -/
def tacitlyRefused (request : Nat) (decided : Option Nat) (now : Nat) : Bool :=
  match decided with
  | some d => request + 15 < d && request + 15 < now
  | none => request + 15 < now

theorem tacit_refusal_not_before (r n : Nat) (d : Option Nat) (h : n ≤ r + 15) :
    tacitlyRefused r d n = false := by
  cases d <;> simp [tacitlyRefused] <;> omega

end Law.Acts.Lei_168_1999.P007
