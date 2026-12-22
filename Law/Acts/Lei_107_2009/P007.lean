import Law.Common
import Law.Trabalho.Contraordenacoes

/-!
# Lei n.º 107/2009 (procedure of labour and social-security contra-ordenações) — batch 007

## Articles formalized (`corpo`)
7 (notifications; address-change duty and deemed notification),
8 (registered letter, electronic equivalents, edital), 13 (auto de notícia vs participação;
probative value; 2–5 witnesses), 15-A (procedure for disguised employment contracts), 22
(adjournment of the hearing of witnesses), 31 (effects of compliance + payment), 36 (sending the
file to the MP; revocation), 45 n.º 2 (written pronouncement within 5 days), 59 (procedural costs in
UC), 62 n.º 2 (10-day communication between authorities).
Triaged: art. 62-A (organisational: competence of IGFSS for enforcement).

## Modelling choices and readings
* Periods in days: Lei 107 art. 6 sends counting to the criminal-procedure law and says it does not
  stop in court holidays; the imported `deadlineEnd` (calendar addition, then art. 27-A's August
  shift, already in `Law.Trabalho.Contraordenacoes`) is used for periods running inside a
  contra-ordenação or audition procedure (arts. 15-A, 31/29 n.º 2, 36, 45). Art. 62 n.º 2 (between
  authorities, outside any procedure) uses plain calendar days. An act is on time when its date is
  ≤ the end date.
* Art. 8 n.º 1 c) "terceiro dia útil": working days = Monday–Friday; public holidays are outside the
  text and not modelled (as in the imported art. 27-A model). The offset depends only on the
  weekday.
* Art. 8 n.º 1 d) (letter returned, re-sent by simple post, "considerando-se efetuada") fixes no
  date: `effectiveDate` returns `none` there (the date would come from subsidiary law, art. 60).
* Art. 8 n.º 3 c) "prazo de dilação de três dias": calendar days.
* Art. 13 n.º 4: the participation's 2–5 witnesses are fixed "independentemente do número de
  contra-ordenações". Compared with the defendant's allowance in art. 17 n.ºs 2–3 under the imported
  cap reading `witA`.
* Art. 15-A: archiving requires proof of regularisation reported to the start of the relationship,
  produced by the end of the 10-day period; otherwise the ACT must refer to the MP within 5 days
  of the end of that period. Archiving never removes the CT coimas (n.º 2).
* Art. 22 n.º 3: times on an hour line (`Int`, hours). Foreseeable impediment: communication ≥ 5 ×
  24 h before the scheduled time; unforeseeable: up to 24 h after the scheduled time (reading of "no
  dia e hora designados … ou no prazo de vinte e quatro horas"). Communication must state motive and
  expected duration "sob pena de não justificação". The n.º 4 duty to attach proof carries no stated
  sanction: it is a separate predicate, not a condition of justification.
* Art. 36 n.º 2 "Até ao envio dos autos": revocation strictly before the sending date.
* Art. 59 n.º 1 "1, 2 ou 3 unidades de conta … de acordo com o escalão de gravidade": read in the
  order of the CT severity steps (leve 1, grave 2, muito grave 3), per contra-ordenação decided; the
  UC is a parameter (cents). n.º 4: no instalments.

## Theorems (no findings)
* `thirdWorking_offset_bounds`: under 8 n.º 1 c) a notice signed by someone else takes effect 3 to 5
  calendar days after signature (weekends only), always later than if the addressee had signed.
* `defence_le_participation_max`, `defence_lt_participation_single`: the defendant's witness
  allowance (art. 17, cap reading) never exceeds the 5-witness maximum of a participation; for one
  infraction it is 2 against up to 5.
* `foreseeable_late_unjustified`: under 22 n.º 3 a foreseeable impediment communicated 4 days ahead
  leaves the absence unjustified, while an unforeseeable one communicated after the scheduled time
  justifies it — the earlier communication loses (a design choice of the text, not a gap).
* `second_adjournment_never`: 22 n.º 1 — no second adjournment, whatever the justification.
* `custas_unknown_eq_leve`, `custas_bounds`, `custas_le_min_coima`, `custas_eq_min_coima_iff`:
  art. 59 costs are n to 3n UC for n contra-ordenações; for CT offences the costs of one offence
  never exceed the minimum coima of its frame (arts. 554/555), with equality only for a leve offence
  by negligence of an agent under art. 555 (1 UC).

## Notes (not findings)
* Art. 8 n.º 2 lists three electronic channels and then says "equivalendo ambas" — a drafting slip
  from an earlier two-channel text; all three are treated as equivalent.
* Art. 36 n.º 1 "efectuado o depósito referido no artigo anterior": art. 35 n.ºs 2–3 are revoked in
  the DB, so no deposit is now provided there; "sendo caso disso" makes the reference idle, not
  wrong.
* Art. 7 n.º 4 and 8 n.º 2 point to DL 93/2017 (morada única digital) — reference only.

## Left out
Art. 7 n.º 1 (channels — encoded only as an enumeration), 13 n.º 1 (which inspector), 45 n.ºs 1 and
3 (communications without condition), 59 n.º 5 (destination of revenue), 62 n.º 1 (quarterly
exchange — organisational).
-/

namespace Law.Acts.Lei_107_2009.P007

open Law
open Law.Trabalho.Contraordenacoes (Grav Culpa Band f554 f555 deadlineEnd witA)

/-- On time: `act` falls on or before `deadline`. -/
def onOrBefore (act deadline : Date) : Bool := act.toDays ≤ deadline.toDays

/-! ## Art. 7 — notifications, address change -/

/-- Source: Lei 107/2009 [corpo] art. 7 n.º 1 (vigor 2023-05-01): notifications go to the seat or
domicile, to the electronic mailbox, or are published by edital. -/
inductive Channel7 | seatOrDomicile | electronicMailbox | edital
  deriving DecidableEq, Repr

/-- Source: Lei 107/2009 [corpo] art. 7 n.º 2 (vigor 2023-05-01): "devem comunicar, no prazo de 10
dias, qualquer alteração da sua sede ou domicílio". -/
def addressChangeDays : Nat := 10

def addressChangeCommOnTime (change : Date) (comm : Option Date) : Bool :=
  match comm with
  | some c => c.toDays ≤ change.toDays + addressChangeDays
  | none => false

/-- Source: Lei 107/2009 [corpo] art. 7 n.ºs 2–3 (vigor 2023-05-01): a notification not received is
"considera-se efectuada para todos os efeitos legais" when the non-receipt results from failing to
communicate an address change within 10 days. `causedByOldAddress` is the causal link (a fact). -/
def deemedNotified7 (received : Bool) (change : Option Date) (comm : Option Date)
    (causedByOldAddress : Bool) : Bool :=
  received ||
    (match change with
     | some ch => !addressChangeCommOnTime ch comm && causedByOldAddress
     | none => false)

theorem onTime_comm_no_fiction : ∀ ch comm,
    addressChangeCommOnTime ch comm = true →
    ∀ c, deemedNotified7 false (some ch) comm c = false := by
  intro ch comm h c; simp [deemedNotified7, h]

/-! ## Art. 8 — registered letter, electronic, edital -/

/-- Working weekday residue (0 = Monday … 6 = Sunday, as `Date.weekday`). -/
def workingW (w : Nat) : Bool := w % 7 < 5

/-- Calendar days from weekday `w` to the `k`-th working day after it (fuel-bounded). -/
def offsetW (w k : Nat) : Nat → Nat
  | 0 => 0
  | f + 1 => if k = 0 then 0 else 1 + offsetW (w + 1) (if workingW (w + 1) then k - 1 else k) f

def thirdWorkingOffset (w : Nat) : Nat := offsetW (w % 7) 3 15

/-- Source: Lei 107/2009 [corpo] art. 8 n.º 1 a)–d) (vigor 2023-05-01): how a registered letter with
AR is deemed effected: b) refusal certified by the postman — "considerando-se efetuada"; c) on the
date the AR is signed, "ou no terceiro dia útil após essa data, quando o aviso seja assinado por
pessoa diversa do notificando"; d) returned → re-sent by simple post, deemed effected (no date). -/
inductive Delivery
  | signedByAddressee (d : Date)
  | signedByOther (d : Date)
  | refused (d : Date)
  | returnedResent
  deriving Repr

/-- Source: Lei 107/2009 [corpo] art. 8 n.º 1 b)–d) (vigor 2023-05-01). Effective date; `none` when
the text fixes no date (d)). -/
def effectiveDate : Delivery → Option Date
  | .signedByAddressee d => some d
  | .signedByOther d => some (d.addDays (thirdWorkingOffset d.weekday))
  | .refused d => some d
  | .returnedResent => none

/-- Source: Lei 107/2009 [corpo] art. 8 n.º 1 (vigor 2023-05-01): deemed effected in every case
b)–d) (only a date for a), c) and b)). -/
def deemedEffected (_ : Delivery) : Bool := true

/-- Source: Lei 107/2009 [corpo] art. 8 n.º 1 a) (vigor 2023-05-01): registered letter with AR is
required for notifying the auto de notícia, the participação and the decision applying a coima,
sanção acessória or admoestação. -/
inductive Act8 | autoNoticia | participacao | decisaoSancionatoria | other
  deriving DecidableEq, Repr

def requiresRegisteredAR : Act8 → Bool
  | .other => false
  | _ => true

/-- Source: Lei 107/2009 [corpo] art. 8 n.ºs 2–3 (vigor 2023-05-01): electronic channels (morada
única digital, SS electronic notifications, caixa postal eletrónica) are equivalent to registered
post with AR; edital only "Na impossibilidade de concretizar a notificação prevista nos números
anteriores". -/
inductive Channel8 | registeredAR | moradaUnicaDigital | ssElectronic | caixaPostal | edital
  deriving DecidableEq, Repr

def channelAllowed8 (impossibleOtherwise : Bool) : Channel8 → Bool
  | .edital => impossibleOtherwise
  | _ => true

/-- Source: Lei 107/2009 [corpo] art. 8 n.º 3 b)–c) (vigor 2023-05-01): edital "Considera-se feita
no dia da publicitação do anúncio" and "Produz efeitos após o prazo de dilação de três dias". -/
def editalDilation : Nat := 3
def editalDeemed (pub : Date) : Date := pub
def editalEffect (pub : Date) : Date := pub.addDays editalDilation

theorem thirdWorking_offset_bounds : ∀ w, 3 ≤ thirdWorkingOffset w ∧ thirdWorkingOffset w ≤ 5 := by
  intro w
  have h : w % 7 < 7 := Nat.mod_lt _ (by decide)
  unfold thirdWorkingOffset
  generalize w % 7 = r at h
  match r, h with
  | 0, _ | 1, _ | 2, _ | 3, _ | 4, _ | 5, _ | 6, _ => decide


example : effectiveDate (.signedByOther ⟨2026, 12, 9⟩) = some ⟨2026, 12, 14⟩ := by decide
example : effectiveDate (.signedByOther ⟨2026, 12, 7⟩) = some ⟨2026, 12, 10⟩ := by decide


/-! ## Art. 13 — auto de notícia and participação -/

inductive Instrument | autoNoticia | participacao
  deriving DecidableEq, Repr

/-- Source: Lei 107/2009 [corpo] art. 13 n.ºs 2 and 4 (vigor 1900-01-01): auto de notícia when the
inspector, in the exercise of functions, verifies "pessoal e directamente" an infraction sanctioned
with coima; otherwise (not personally verified) a participação. -/
def instrument13 (inFunctions personallyVerified : Bool) : Instrument :=
  if inFunctions && personallyVerified then .autoNoticia else .participacao

/-- Source: Lei 107/2009 [corpo] art. 13 n.º 3 (vigor 1900-01-01): facts in an auto de notícia are
proven "enquanto a autenticidade do documento ou a veracidade do seu conteúdo não forem fundadamente
postas em causa". -/
def factsProven13 (i : Instrument) (authenticityChallenged veracityChallenged : Bool) : Bool :=
  i == .autoNoticia && !authenticityChallenged && !veracityChallenged

/-- Source: Lei 107/2009 [corpo] art. 13 n.º 4 (vigor 1900-01-01): participação with "pelo menos,
duas testemunhas e o máximo de cinco, independentemente do número de contra-ordenações em causa". -/
def participationWitnessesOk (_nOffences w : Nat) : Bool := 2 ≤ w && w ≤ 5

theorem participation_independent_of_offences : ∀ n m w,
    participationWitnessesOk n w = participationWitnessesOk m w := by
  intro n m w; rfl

/-- The defendant's allowance (art. 17 n.ºs 2–3, cap reading `witA`) never exceeds the participation
maximum. -/
theorem defence_le_participation_max : ∀ n, 1 ≤ n → witA n ≤ 5 := by
  intro n _; unfold witA; split <;> omega

theorem defence_lt_participation_single :
    witA 1 = 2 ∧ participationWitnessesOk 1 5 = true := by decide

/-! ## Art. 15-A — disguised employment contract -/

/-- Source: Lei 107/2009 [corpo] art. 15-A n.º 1 (vigor 2023-05-01): employer notified "para, no
prazo de 10 dias, regularizar a situação, ou se pronunciar". -/
def regularisationDays : Nat := 10

/-- Source: Lei 107/2009 [corpo] art. 15-A n.º 3 (vigor 2023-05-01): "a ACT remete, em cinco dias,
participação dos factos para os serviços do Ministério Público". -/
def referralDays : Nat := 5

def regularisationEnd (notif : Date) : Date := deadlineEnd notif regularisationDays
def referralDeadline (notif : Date) : Date := deadlineEnd (regularisationEnd notif) referralDays

inductive Out15A | archived | referToMP
  deriving DecidableEq, Repr

/-- Source: Lei 107/2009 [corpo] art. 15-A n.ºs 2–3 (vigor 2023-05-01): archived immediately if the
employer proves regularisation "reportada à data do início da relação laboral"; otherwise, once the
10 days have run, referral to the MP. -/
def outcome15A (notif : Date) (proofDate : Option Date) (retroactiveToStart : Bool) : Out15A :=
  match proofDate with
  | some p => if onOrBefore p (regularisationEnd notif) && retroactiveToStart then .archived
              else .referToMP
  | none => .referToMP

/-- Source: Lei 107/2009 [corpo] art. 15-A n.º 2 (vigor 2023-05-01): archiving "não dispensa a
aplicação das contraordenações previstas no n.º 2 do artigo 12.º e no n.º 10 do artigo 12.º-A do
Código do Trabalho". -/
def ctCoimasStillApply (_o : Out15A) : Bool := true

/-- Source: Lei 107/2009 [corpo] art. 15-A n.º 4 (vigor 2023-05-01): the recognition action suspends
the contra-ordenação procedure (or its enforcement) "até ao trânsito em julgado da decisão". -/
def coSuspended15A (actionFiled finalJudgment : Bool) : Bool := actionFiled && !finalJudgment

theorem late_proof_referred : ∀ n p r,
    onOrBefore p (regularisationEnd n) = false → outcome15A n (some p) r = .referToMP := by
  intro n p r h; simp [outcome15A, h]

-- 27-A in action: notified 22 July 2026, the 10 days end in August → 1 September (Tuesday).
example : regularisationEnd ⟨2026, 7, 22⟩ = ⟨2026, 9, 1⟩ := by decide

/-! ## Art. 22 — adjournment of witness hearing -/

/-- Source: Lei 107/2009 [corpo] art. 22 n.º 1 (vigor 1900-01-01): "apenas pode ser adiada uma única
vez, ainda que a falta à primeira marcação tenha sido considerada justificada". -/
def adjournmentAllowed (priorAdjournments : Nat) (_absenceJustified : Bool) : Bool :=
  priorAdjournments == 0

/-- Source: Lei 107/2009 [corpo] art. 22 n.º 3 (vigor 1900-01-01): foreseeable — "com cinco dias de
antecedência"; unforeseeable — "no dia e hora designados … ou no prazo de vinte e quatro horas".
Times in hours. -/
def commOnTime22 (foreseeable : Bool) (comm scheduled : Int) : Bool :=
  if foreseeable then comm ≤ scheduled - 5 * 24 else comm ≤ scheduled + 24

/-- Source: Lei 107/2009 [corpo] art. 22 n.ºs 2–3 (vigor 1900-01-01): justified iff caused by a fact
"não imputável ao faltoso que o impeça de comparecer", communicated on time with motive and expected
duration ("sob pena de não justificação da falta"). -/
def absenceJustified22 (notImputable prevents foreseeable : Bool) (comm scheduled : Int)
    (statesMotiveAndDuration : Bool) : Bool :=
  notImputable && prevents && commOnTime22 foreseeable comm scheduled && statesMotiveAndDuration

/-- Source: Lei 107/2009 [corpo] art. 22 n.º 4 (vigor 1900-01-01): proof "devem ser apresentados com
a comunicação" — a duty with no stated sanction. -/
def proofDutyMet22 (proofWithComm : Bool) : Bool := proofWithComm

theorem second_adjournment_never : ∀ k j, 1 ≤ k → adjournmentAllowed k j = false := by
  intro k j h; unfold adjournmentAllowed; cases k with
  | zero => omega
  | succ k => rfl

theorem foreseeable_late_unjustified :
    absenceJustified22 true true true (-96) 0 true = false ∧
    absenceJustified22 true true false 10 0 true = true := by decide

/-! ## Art. 31 — compliance and payment under art. 29 n.º 2 -/

/-- Source: Lei 107/2009 [corpo] art. 29 n.º 2 (vigor 2023-05-01): payment "no prazo de cinco dias"
from the communication (read for art. 31's reference). -/
def specialPaymentDays : Nat := 5

/-- Source: Lei 107/2009 [corpo] art. 31 (vigor 2023-05-01): "O cumprimento da obrigação devida e o
pagamento da coima nos termos do n.º 2 do artigo 29.º equivale a decisão condenatória definitiva",
the fact cannot be re-assessed nor the decision challenged. Both conditions required. -/
def finalConviction31 (communication : Date) (obligationFulfilled : Bool)
    (payment : Option Date) : Bool :=
  obligationFulfilled &&
    (match payment with
     | some p => onOrBefore p (deadlineEnd communication specialPaymentDays)
     | none => false)

def impugnationBarred31 (c : Date) (o : Bool) (p : Option Date) : Bool := finalConviction31 c o p

/-! ## Art. 36 — sending to the MP -/

/-- Source: Lei 107/2009 [corpo] art. 36 n.º 1 (vigor 1900-01-01): the authority "envia os autos ao
Ministério Público no prazo de 10 dias" from receipt of the impugnação (and deposit, where due). -/
def sendDays36 : Nat := 10
def sendDeadline36 (received : Date) : Date := deadlineEnd received sendDays36

/-- Source: Lei 107/2009 [corpo] art. 36 n.º 2 (vigor 1900-01-01): "Até ao envio dos autos" the
authority may revoke the decision, totally or partially. -/
def mayRevoke36 (sent : Option Date) (t : Date) : Bool :=
  match sent with
  | some s => t.toDays < s.toDays
  | none => true

/-! ## Art. 45 n.º 2 — MP request for pronouncement -/

inductive CourtOutcome | archived | acquittal | alteredConviction | confirmed
  deriving DecidableEq, Repr

/-- Source: Lei 107/2009 [corpo] art. 45 n.º 2 (vigor 1900-01-01): after "arquivamento do processo,
absolvição ou alteração da condenação" the MP asks the authority for a written pronouncement "no
prazo de cinco dias". -/
def mpMustRequest45 : CourtOutcome → Bool
  | .confirmed => false
  | _ => true

def pronouncementDays45 : Nat := 5
def pronouncementOnTime45 (request reply : Date) : Bool :=
  onOrBefore reply (deadlineEnd request pronouncementDays45)

/-! ## Art. 59 — procedural costs -/

/-- Source: Lei 107/2009 [corpo] art. 59 n.ºs 1–2 (vigor 2023-05-01): "1, 2 ou 3 unidades de conta
(UC), de acordo com o escalão de gravidade de cada uma das contraordenações"; "Quando não seja
possível determinar o escalão … é cobrada 1 UC". `none` = severity undeterminable. -/
def custasUC : Option Grav → Nat
  | none => 1
  | some .leve => 1
  | some .grave => 2
  | some .mg => 3

/-- Source: Lei 107/2009 [corpo] art. 59 n.ºs 1, 3 (vigor 2023-05-01): sum over the
contra-ordenações decided (coima, sanção acessória or admoestação), times the UC (`uc`, cents), plus
expert and translation charges (`encargos`, cents). -/
def custasTotal (offences : List (Option Grav)) (uc encargos : Nat) : Nat :=
  (offences.map custasUC).foldr (· + ·) 0 * uc + encargos

/-- Source: Lei 107/2009 [corpo] art. 59 n.º 4 (vigor 2023-05-01): "pagas integralmente e de uma só
vez" — no instalments. -/
def custasInstalmentsAllowed : Bool := false

theorem custas_unknown_eq_leve : custasUC none = custasUC (some .leve) := rfl

def sumUC (l : List (Option Grav)) : Nat := (l.map custasUC).foldr (· + ·) 0

theorem custas_bounds : ∀ l : List (Option Grav), l.length ≤ sumUC l ∧ sumUC l ≤ 3 * l.length := by
  intro l
  induction l with
  | nil => simp [sumUC]
  | cons g t ih =>
    simp only [sumUC, List.map, List.foldr, List.length] at *
    have : 1 ≤ custasUC g ∧ custasUC g ≤ 3 := by
      cases g with
      | none => decide
      | some g => cases g <;> decide
    omega

/-- Costs of one CT offence (in half-UC: × 2) never exceed the minimum coima of its frame. -/
theorem custas_le_min_coima : ∀ (g : Grav) (b : Band) (c : Culpa),
    2 * custasUC (some g) ≤ (f554 g b c).lo ∧ 2 * custasUC (some g) ≤ (f555 g c).lo := by
  intro g b c; cases g <;> cases b <;> cases c <;> decide

theorem custas_eq_min_coima_iff : ∀ (g : Grav) (b : Band) (c : Culpa),
    (2 * custasUC (some g) = (f554 g b c).lo → False) ∧
    (2 * custasUC (some g) = (f555 g c).lo ↔ (g = .leve ∧ c = .neg)) := by
  intro g b c; cases g <;> cases b <;> cases c <;> decide

/-! ## Art. 62 n.º 2 — communication between authorities -/

/-- Source: Lei 107/2009 [corpo] art. 62 n.º 2 (vigor 1900-01-01): authorities "devem comunicar
entre si, no prazo de 10 dias, a verificação de infracção" outside their competence (plain calendar
days). -/
def interAuthorityDays : Nat := 10
def interAuthorityOnTime (verified comm : Date) (withinOwnCompetence : Bool) : Bool :=
  withinOwnCompetence || comm.toDays ≤ verified.toDays + interAuthorityDays

end Law.Acts.Lei_107_2009.P007
