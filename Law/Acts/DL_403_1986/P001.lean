import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 403/86 (Código do Registo Comercial): prazos, caducidade, qualificação e reclamação

## Articles formalized
Decreto art. 2 (transitional rules); Anexo (Código) arts. 15, 16, 18, 19, 29-A, 36-B, 50, 52, 54, 65, 71, 75, 80, 88, 90,
91, 93, 95, 96, 99, 100, 101, 101-B.

## Modelling choices and readings
* Dates are `Law.Date`. Deadlines in days are tested on `Date.toDays` (`onTime start act k` means `act ≤ start + k`
  calendar days); the statute never says "dias úteis" except in art. 54 n.º 2, so calendar days are read everywhere else
  (art. 50 "nos dois dias seguintes", art. 52 n.º 2 "cinco dias", etc.). The first day is counted from the trigger date itself.
* Month and year deadlines use `addMonths`/`addYears`, which keep the day number and clamp it to the last day of the month.
  A registration governed by a month/year term is read as lapsed when `today` is strictly after the anniversary date
  (arts. 18 and 19); this is a reading, the text says only "decorridos".
* Cross-references to articles outside this batch (art. 3, 4, 5, 6, 7, 8, 9, 10, 28, 48, 64, 112 of the Código) cannot be
  resolved from the text here, so the facts they describe are inputs (`FactRef`, letters of art. 64 n.º 1, grounds of art. 48 n.º 1).
* Art. 15: the five time limits are modelled by `DeadlineClass`; which class a fact falls in (accounts, suspension suit, final
  decision) is an input flag because the defining articles are not in this batch. The exemptions of n.º 6 are applied
  literally and are not transitive (`art15_n6_not_transitive`).
* Art. 29-A: the conservador's decision on a company's opposition (n.º 4) is a judgment, so it is an input `Bool`. The
  reimbursement rule of n.º 5 is read as applying whenever the conservador ends up registering or refusing, whichever path led there.
* Art. 36-B: "justificação" requires both a timely presentation and a "motivo devidamente comprovado" (input). The three-day period
  of n.º 5 for fixing the new date is read as running from the justification. n.os 5 and 6 allow any number of justified
  postponements (`postponements_never_cost_the_right`); the text sets no cap.
* Art. 52: the grounds of art. 48 n.º 1 are letters; the conservatória-side facts (deficiency can be filled officiously,
  would need a new request, omitted public-body document unobtainable) are inputs.
* Art. 65: the validity periods of the provisional inscriptions are expressed per (n.º, alínea) of art. 64 (not in this batch);
  any other provisional inscription falls back on the six months of art. 18 n.º 3. Inscriptions that are also provisional on another
  ground take the validity of that ground (n.º 2, "se não forem também provisórias com outro fundamento").
* Art. 71 n.º 3: the "prazo previsto no n.º 1" is "imediatamente"; no numeric term is encoded for it.
* Art. 91 n.º 6: the ten days run from the close of the evidence (input date), the text gives no start.
* Art. 99: the claim period is counted in `Date.toDays` from the end of the registration period; n.º 2 replaces the start by the notification.
* Art. 101 n.º 2: the challenge goes in at the conservatória, which sustains or repairs its decision
  (art. 101-B n.º 1), so the end passes from a Saturday, a Sunday or a holiday (Código do Registo
  Predial, art. 155 n.º 3, applied through art. 115). The other reading: it is an act in court, and
  the judicial holidays also move the end.
* Art. 100 n.º 2: 48 hours are counted as a number of hours elapsed since the decision.
* Art. 16 n.º 2 refers to "as decisões previstas no n.º 6 do artigo anterior", but art. 15 n.º 6 contains no decisions (the
  final decisions are in art. 15 n.º 8). Read here as the same monthly duty of the court secretariats; not reported as a finding
  because no theorem can show a reference error.

## Findings
None.

## Left out
Art. 15 n.º 1 cross-referred contents; art. 29-A n.º 6 (appeal route, only a pointer to art. 101); art. 36-B n.º 3 delivery by
registered letter beyond the content check; art. 52 n.os 4, 6 (revoked) and 8 (no appeal); art. 75 n.os 3 to 5 (form of electronic
certificates; evidential equivalence); art. 80 n.º 2 (citation of heirs); art. 88 n.os 2 (pointer); art. 91 n.os 3 to 5 (evidence methods);
art. 96 n.º 4; art. 101-B n.º 4 (electronic processing by portaria).
-/

namespace Law.Acts.DL_403_1986.P001

open Law
open Law.Prazos (roll roll_mono calendario)

/-! ### Calendar helpers -/

/-- `d` plus `n` years, keeping month and clamping the day to the month length (29 February becomes 28 February). -/
def addYears (d : Date) (n : Nat) : Date :=
  ⟨d.y + n, d.m, min d.d (Date.daysInMonth (d.y + n) d.m)⟩

/-- `d` plus `n` months, keeping the day number clamped to the length of the target month. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  ⟨t / 12, t % 12 + 1, min d.d (Date.daysInMonth (t / 12) (t % 12 + 1))⟩

/-- Day `day` of the month that is `n` months after the month of `d`. -/
def dayOfMonthAfter (d : Date) (n day : Nat) : Date :=
  let t := addMonths ⟨d.y, d.m, 1⟩ n
  ⟨t.y, t.m, day⟩

/-- `act` is at most `k` calendar days after `start` (the day of the trigger is day 0). -/
def onTime (start act : Date) (k : Nat) : Bool := decide (act.toDays ≤ start.toDays + k)

/-- The later of two dates. -/
def Date.maxDate (a b : Date) : Date := if a ≤ b then b else a

/-! ### Decreto art. 2: transitional rules -/

/-- Source: DL 403/1986 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The art. 19 term is counted from the registration date,
including time elapsed before the Código entered into force (not from the entry into force). -/
def art19CountStart (registration _entryIntoForce : Date) : Date := registration

/-- Source: DL 403/1986 [decreto] art. 2 n.º 2 (vigor 1900-01-01). A registration that was not subject to lapse under the old law
may be renewed in the six months after the Código entered into force. -/
def renewableUnderTransitionalRule (lapsedUnderOldLaw : Bool) (entryIntoForce today : Date) : Bool :=
  !lapsedUnderOldLaw && decide (entryIntoForce.toDays < today.toDays) && decide (today ≤ addMonths entryIntoForce 6)

/-! ### Art. 15: mandatory registration and its deadlines -/

/-- A reference to a fact of the Código: article, number (0 if none), letter (if any). -/
structure FactRef where
  art : Nat
  num : Nat
  letter : Option Char

/-- Source: DL 403/1986 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Whether registration of a fact is mandatory: art. 3 n.º 1 a) to c) and e) to z),
art. 3 n.º 2, art. 4, art. 5 a), e), f), arts. 6, 7, 8 and art. 10 c), d). -/
def isMandatory (f : FactRef) : Bool :=
  match f.art with
  | 3 => (f.num == 1 && (match f.letter with
            | some c => (decide ('a' ≤ c) && decide (c ≤ 'c')) || (decide ('e' ≤ c) && decide (c ≤ 'z'))
            | none => false)) || f.num == 2
  | 4 | 6 | 7 | 8 => true
  | 5 => f.letter == some 'a' || f.letter == some 'e' || f.letter == some 'f'
  | 10 => f.letter == some 'c' || f.letter == some 'd'
  | _ => false

/-- The kinds of proceeding of art. 9. -/
inductive Art9Kind
  | mainAction | injunction | injunctionProcedure
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 15 n.os 5 and 6 (vigor 1900-01-01). Registration of art. 9 proceedings is mandatory, except that the procedure is
not mandatory if the injunction's registration is already requested, and the injunction is not if the main action's is. -/
def art9Mandatory (k : Art9Kind) (injunctionRegistrationRequested mainActionRegistrationRequested : Bool) : Bool :=
  match k with
  | .mainAction => true
  | .injunction => !mainActionRegistrationRequested
  | .injunctionProcedure => !injunctionRegistrationRequested

/-- The exemptions of n.º 6 are not transitive: a procedure stays mandatory when only the main action (not the injunction)
has been requested, even though the injunction itself would then be exempt. -/
theorem art15_n6_not_transitive :
    art9Mandatory .injunctionProcedure false true = true ∧ art9Mandatory .injunction false true = false := by decide

/-- Which of the time limits of art. 15 applies to a mandatory fact. -/
inductive DeadlineClass
  | titling | decreePublication | accounts | suspensionSuit | finalDecision
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 15 n.os 2, 3, 4, 7 and 8 (vigor 1900-01-01). Chooses the deadline class: art. 5 facts run from the decree (n.º 3), accounts of companies and
EIRL from the fiscal year end (n.º 4), suspension suits from filing (n.º 7), their final decisions from res judicata (n.º 8),
all else two months from titling (n.º 2). -/
def deadlineClass (f : FactRef) (isAccounts isSuspensionSuit isFinalDecision : Bool) : DeadlineClass :=
  if f.art == 5 then .decreePublication
  else if isAccounts then .accounts
  else if isSuspensionSuit then .suspensionSuit
  else if isFinalDecision then .finalDecision
  else .titling

/-- Source: DL 403/1986 [anexo] art. 15 n.os 2, 3, 4, 7 and 8 (vigor 1900-01-01). Last day to request registration: two months from the trigger
date (titling, decree publication, filing of the suit, res judicata), or the 15th of the 7th month after the fiscal year end for accounts. -/
def filingDeadline (c : DeadlineClass) (trigger : Date) : Date :=
  match c with
  | .accounts => dayOfMonthAfter trigger 7 15
  | _ => addMonths trigger 2

/-- Source: DL 403/1986 [anexo] art. 15 n.º 4 (vigor 1900-01-01). A company with a calendar fiscal year ending 31 December 2023 must request registration of its accounts by 15 July 2024. -/
theorem accounts_deadline_calendar_year :
    filingDeadline .accounts ⟨2023, 12, 31⟩ = ⟨2024, 7, 15⟩ := by decide

/-- A request is timely if made on or before the deadline. -/
def filingTimely (c : DeadlineClass) (trigger requested : Date) : Bool :=
  decide (requested ≤ filingDeadline c trigger)

/-! ### Art. 16: monthly lists -/

/-- Who must send a monthly list. -/
inductive Sender
  | notary | courtSecretariat
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 16 n.os 1 and 2 (vigor 1900-01-01). The list for documents (notaries) or decisions (court secretariats) of a month is due by the 15th of the following month. -/
def monthlyListDeadline (_s : Sender) (month : Date) : Date := dayOfMonthAfter month 1 15

/-- Source: DL 403/1986 [anexo] art. 16 n.º 1 (vigor 1900-01-01). The list goes to the conservatória in the concelho of the registered entity's seat (concelho codes are inputs). -/
def listAddressedCorrectly (concelhoOfConservatoria concelhoOfSeat : Nat) : Bool :=
  concelhoOfConservatoria == concelhoOfSeat

/-! ### Art. 18: lapse -/

/-- Source: DL 403/1986 [anexo] art. 18 n.os 2 and 3 (vigor 1900-01-01). Provisional registration is valid for six months unless another term is given; it lapses once that term has passed without conversion or renewal. -/
def provisionalLapsed (registration today : Date) (otherTermMonths : Option Nat) (convertedInTime renewedInTime : Bool) : Bool :=
  !convertedInTime && !renewedInTime && decide (addMonths registration (otherTermMonths.getD 6) < today)

/-- Source: DL 403/1986 [anexo] art. 18 n.º 1 (vigor 1900-01-01). A registration lapses by operation of law or when the term of the underlying business ends. -/
def registrationLapses (byOperationOfLaw : Bool) (businessTermEnd : Option Date) (today : Date) : Bool :=
  byOperationOfLaw || (match businessTermEnd with | some e => decide (e < today) | none => false)

/-- Source: DL 403/1986 [anexo] art. 18 n.º 4 (vigor 1900-01-01). The lapse is annotated "logo que verificada": the annotation is due as soon as the lapse is established, so it is never due before. -/
def lapseAnnotationDue (lapseEstablished : Bool) : Bool := lapseEstablished

/-! ### Art. 19: special lapse terms -/

/-- Kinds of registration with a special term. -/
inductive RegKind
  | arresto | penhora | penhor | consignacaoRendimentos | apreensao | arrolamento | otherInjunction | prestacaoContas
  | usufrutoQuotas | usufrutoPartesSociais | mandatoComercial
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 19 n.os 1 and 2 (vigor 1900-01-01). Lapse term in years: 10 for the seizure-type registrations and accounts, 50 for usufruct of quotas/shares and commercial mandate. -/
def lapseYears : RegKind → Nat
  | .usufrutoQuotas | .usufrutoPartesSociais | .mandatoComercial => 50
  | _ => 10

/-- Source: DL 403/1986 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Expiry date after `renewals` renewals, each for a period equal to the original. -/
def expiry (k : RegKind) (registration : Date) (renewals : Nat) : Date :=
  addYears registration (lapseYears k * (renewals + 1))

/-- Source: DL 403/1986 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Lapsed once the expiry date (read as the anniversary) has passed. -/
def lapsedByTerm (k : RegKind) (registration today : Date) (renewals : Nat) : Bool :=
  decide (expiry k registration renewals < today)

/-- Each renewal moves the expiry date later (for plausible calendar dates). -/
theorem expiry_strictly_later_with_renewal (k : RegKind) (r : Date) (n : Nat) (hd : r.d ≤ 31) :
    (expiry k r n).key < (expiry k r (n + 1)).key := by
  have h : 0 < lapseYears k := by cases k <;> decide
  simp only [expiry, addYears, Date.key]
  have h1 : r.d + 0 ≤ 31 := by omega
  have h2 := Nat.mul_le_mul_left (lapseYears k) (Nat.le_add_right n 1)
  have h3 : lapseYears k * (n + 1) ≤ lapseYears k * (n + 1 + 1) := Nat.mul_le_mul_left _ (Nat.le_add_right _ 1)
  have h4 : lapseYears k * (n + 1 + 1) = lapseYears k * (n + 1) + lapseYears k := by rw [Nat.mul_succ]
  have hm : min r.d (Date.daysInMonth (r.y + lapseYears k * (n + 1)) r.m) ≤ 31 := by omega
  have hm' : 1 ≤ lapseYears k := h
  have : min r.d (Date.daysInMonth (r.y + lapseYears k * (n + 1 + 1)) r.m) ≥ 0 := Nat.zero_le _
  rw [h4]
  omega

/-- Usufruct of quotas and commercial mandate outlast seizure-type registrations by 40 years. -/
theorem long_term_kinds_outlast : lapseYears .mandatoComercial = lapseYears .penhora + 40 := by decide

/-- Art. 2 n.º 1 of the decree shows its bite: a penhora registered in 1970 is already lapsed on 1 January 1987 when counted
from its own date, but would not be if counting started at the entry into force (here taken as 1 January 1987). -/
theorem decree_art2_counts_pre_entry_time :
    lapsedByTerm .penhora (art19CountStart ⟨1970, 3, 1⟩ ⟨1987, 1, 1⟩) ⟨1987, 1, 1⟩ 0 = true ∧
    lapsedByTerm .penhora ⟨1987, 1, 1⟩ ⟨1987, 1, 1⟩ 0 = false := by decide

/-! ### Art. 29-A: registration promoted by the conservatória -/

/-- Outcome of a request under art. 29-A. -/
inductive PromotionOutcome
  | notApplicable | pending | promotedByCompany | registeredByDefault | registeredAfterOpposition | refusedAfterOpposition | oppositionAwaitingDecision
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 29-A n.os 1 to 4 (vigor 2007-01-18). After a request (company failed to promote under art. 28 n.º 5), the company is notified and has
10 days; it either promotes, opposes (then the conservador decides) or, by silence, the conservatória registers. -/
def promotionOutcome (requested : Bool) (notified today : Date) (companyPromoted companyOpposed : Bool)
    (conservadorRegisters : Option Bool) : PromotionOutcome :=
  if !requested then .notApplicable
  else if companyPromoted then .promotedByCompany
  else if companyOpposed then
    (match conservadorRegisters with
     | some true => .registeredAfterOpposition
     | some false => .refusedAfterOpposition
     | none => .oppositionAwaitingDecision)
  else if onTime notified today 10 then .pending
  else .registeredByDefault

/-- An opposition filed by the company can never lead to the automatic registration of n.º 3. -/
theorem opposition_blocks_default (n t : Date) (p : Bool) (d : Option Bool) :
    promotionOutcome true n t p true d ≠ .registeredByDefault := by
  unfold promotionOutcome
  cases p <;> cases d <;> simp <;> split <;> simp

/-- Who pays whom after a decision. -/
inductive Reimbursement
  | none | companyPaysApplicant | conservatoriaPaysCompany
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 29-A n.º 5 (vigor 2007-01-18). If the registration is made the company refunds the applicant's fees; if refused the conservatória refunds the company's. -/
def reimbursement : PromotionOutcome → Reimbursement
  | .registeredByDefault | .registeredAfterOpposition => .companyPaysApplicant
  | .refusedAfterOpposition => .conservatoriaPaysCompany
  | _ => .none

/-! ### Art. 36-B: notification of the withdrawing shareholder (SE transfer of seat) -/

/-- The contents the auto of n.º 2 must show. -/
structure RequestAuto where
  identifiesPartner : Bool
  statesIntentionToAcquire : Bool
  requestsDateAndNotification : Bool

/-- Source: DL 403/1986 [anexo] art. 36-B n.º 2 (vigor 2007-01-01). A verbal request is reduced to an auto that must contain items a), b) and c). -/
def RequestAuto.complete (a : RequestAuto) : Bool :=
  a.identifiesPartner && a.statesIntentionToAcquire && a.requestsDateAndNotification

/-- Source: DL 403/1986 [anexo] art. 36-B n.º 3 (vigor 2007-01-01). The conservatória notifies the partner by registered letter within three days, repeating the auto's items and warning of loss of the right. -/
def notificationValid (request notified : Date) (registeredLetter includesAutoItems includesLossWarning : Bool) : Bool :=
  onTime request notified 3 && registeredLetter && includesAutoItems && includesLossWarning

/-- Source: DL 403/1986 [anexo] art. 36-B n.º 4 (vigor 2007-01-01). A justification is accepted if the reason is duly proven and presented within five days of the fixed date. -/
def justificationAccepted (fixedDate : Date) (justifiedOn : Option Date) (reasonProven : Bool) : Bool :=
  match justifiedOn with
  | some d => reasonProven && onTime fixedDate d 5
  | none => false

/-- Outcome of the hearing date. -/
inductive ExonerationStep
  | awaitingSession | contractCelebrated | newDateToBeFixed | rightLost
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 36-B n.os 5 and 6 (vigor 2007-01-01). A sequence of (attended, justification accepted) per fixed date; attending ends the matter, an accepted justified absence leads to a new date, any other absence loses the right. -/
def exonerationRun : List (Bool × Bool) → ExonerationStep
  | [] => .awaitingSession
  | (attended, justified) :: rest =>
    if attended then .contractCelebrated
    else if justified then (match rest with | [] => .newDateToBeFixed | _ => exonerationRun rest)
    else .rightLost

/-- Source: DL 403/1986 [anexo] art. 36-B n.º 5 (vigor 2007-01-01). The new date must be fixed and notified within the three days of n.º 3, read as running from the justification. -/
def newDateNotificationTimely (justifiedOn notified : Date) : Bool := onTime justifiedOn notified 3

/-- The statute sets no cap on postponements: any number of justified absences never costs the right. -/
theorem postponements_never_cost_the_right : ∀ n, exonerationRun (List.replicate n (false, true)) ≠ .rightLost
  | 0 => by decide
  | 1 => by decide
  | n + 2 => by
    have ih := postponements_never_cost_the_right (n + 1)
    simpa [exonerationRun, List.replicate] using ih

/-! ### Art. 50: notification of refusal and provisional dispatches -/

/-- Source: DL 403/1986 [anexo] art. 50 n.º 1 (vigor 2008-07-21). Dispatches of refusal or provisionality are notified within the two following days. -/
def dispatchNotificationTimely (dispatch notified : Date) : Bool := onTime dispatch notified 2

/-- Source: DL 403/1986 [anexo] art. 50 n.º 1 (vigor 2008-07-21). A request may be dispatched before an earlier-presented one only if the latter is under suprimento de deficiências (art. 52). -/
def mayDispatchBefore (presentedFirst presentedOther : Nat) (otherUnderSuprimento : Bool) : Bool :=
  decide (presentedFirst ≤ presentedOther) || otherUnderSuprimento

/-- Source: DL 403/1986 [anexo] art. 50 n.º 2 (vigor 2008-07-21). The qualification as provisional by nature must be notified in the same period, except for art. 64 n.º 1 a), c), n). -/
def provisionalByNatureMustBeNotified (art64n1Letter : Char) : Bool :=
  !(art64n1Letter == 'a' || art64n1Letter == 'c' || art64n1Letter == 'n')

/-- Source: DL 403/1986 [anexo] art. 50 n.º 3 (vigor 2008-07-21). The notification date is annotated on the ficha. -/
def notificationDateAnnotated (annotated : Bool) : Bool := annotated

/-! ### Art. 52: supply of deficiencies -/

/-- Facts about a deficiency in a registration by transcription. -/
structure Deficiency where
  fillableOfficiously : Bool
  needsNewRequest : Bool
  /-- Letter of art. 48 n.º 1 of the refusal ground, if the deficiency is one. -/
  refusalGroundLetter : Option Char
  omittedPublicBodyDocument : Bool
  publicBodyInfoUnobtainable : Bool

/-- Source: DL 403/1986 [anexo] art. 52 n.º 2 (vigor 2015-11-01). The communication-and-5-days route is open if not officiously fillable, no new request is needed and the ground is not art. 48 n.º 1 c) to e) or h). -/
def Deficiency.communicationRoute (d : Deficiency) : Bool :=
  !d.fillableOfficiously && !d.needsNewRequest &&
    !(match d.refusalGroundLetter with
      | some c => c == 'c' || c == 'd' || c == 'e' || c == 'h'
      | none => false)

/-- Result of the supply procedure. -/
inductive SupplyResult
  | suppliedOfficiously | suppliedByInterested | laidWithoutSupply | provisionalOrRefused
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 52 n.os 1 to 3 and 7 (vigor 2015-11-01). Officious supply (n.º 1); else within five days of the communication (n.º 2) with payment (n.º 7); the registration is neither provisional nor refused when the missing documents are public-body documents that could not be obtained and the interested asked in time that the service obtain them (n.º 3). -/
def supplyResult (d : Deficiency) (communicated supplied : Date) (suppliedFlag askedToObtainInTime paid : Bool) : SupplyResult :=
  if d.fillableOfficiously then .suppliedOfficiously
  else if !d.communicationRoute then .provisionalOrRefused
  else if d.omittedPublicBodyDocument && d.publicBodyInfoUnobtainable && askedToObtainInTime && paid then .laidWithoutSupply
  else if suppliedFlag && onTime communicated supplied 5 && paid then .suppliedByInterested
  else .provisionalOrRefused

/-- Source: DL 403/1986 [anexo] art. 52 n.º 5 (vigor 2015-11-01). A missing title (art. 48 n.º 1 b)) can be supplied if the fact predates the presentation: earlier date, or same date with hours stated and earlier. -/
def missingTitleSuppliable (factDate : Date) (factHour : Option Nat) (presentationDate : Date) (presentationHour : Nat) : Bool :=
  decide (factDate.toDays < presentationDate.toDays) ||
    (decide (factDate = presentationDate) && (match factHour with | some h => decide (h < presentationHour) | none => false))

/-! ### Art. 54: term and order of registrations -/

/-- Source: DL 403/1986 [anexo] art. 54 n.º 1 (vigor 1900-01-01). Registration by transcription within 10 days of presentation (counted from the diary annotation date, a reading). -/
def transcriptionOnTime (presented done : Date) : Bool := onTime presented done 10

/-- Source: DL 403/1986 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Urgent registration is due within one working day. -/
def urgentOnTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 1)

/-- Source: DL 403/1986 [anexo] art. 54 n.os 1 and 2 (vigor 1900-01-01). A registration may be done before an earlier annotated one if that is under suprimento, or if urgent and not dependent on it. -/
def mayRegisterBeforeEarlier (urgent dependsOnEarlier earlierUnderSuprimento : Bool) : Bool :=
  earlierUnderSuprimento || (urgent && !dependsOnEarlier)

/-- Source: DL 403/1986 [anexo] art. 54 n.º 3 (vigor 1900-01-01). The mention for a deposit registration is made the same day it is requested. -/
def depositMentionOnTime (requested made : Date) : Bool := decide (made = requested)

/-! ### Art. 65: special validity of provisional inscriptions -/

/-- How long a provisional inscription is valid. -/
inductive Validity
  | months (n : Nat)
  | noLapse
  | tiedToPrincipal
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 65 n.os 1 to 5 (vigor 1900-01-01). Validity of a provisional inscription of art. 64 (number, letter): 1 year for n.º 1 a) to c); 5 years for n.º 1 e), n.º 2 c) and d) unless also provisional on another ground; none for n.º 1 n); that of the registration it depends on for n.º 2 b); otherwise 6 months (art. 18 n.º 3). -/
def provisionalValidity (num : Nat) (letter : Char) (otherGround : Option Validity) : Validity :=
  match num, letter with
  | 1, 'a' | 1, 'b' | 1, 'c' => .months 12
  | 1, 'e' | 2, 'c' | 2, 'd' => otherGround.getD (.months 60)
  | 1, 'n' => .noLapse
  | 2, 'b' => .tiedToPrincipal
  | _, _ => .months 6

/-- Source: DL 403/1986 [anexo] art. 65 n.º 2 (vigor 1900-01-01). The five-year inscriptions are renewed for equal periods only on proof that the reason for provisionality persists; the expiry after `renewals` renewals. -/
def fiveYearExpiry (start : Date) (renewals : Nat) : Date := addMonths start (60 * (renewals + 1))

/-- Source: DL 403/1986 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Renewal is available only with proof of the persistence of the reason. -/
def renewalAllowed (proofOfPersistence : Bool) : Bool := proofOfPersistence

/-- How an inscription relates to a provisional registration (n.º 4). -/
inductive Dependence
  | dependent | incompatible
  deriving DecidableEq, Repr

/-- What happens to the principal registration. -/
inductive PrincipalEvent
  | convertedToDefinitive | cancelledOrLapsed
  deriving DecidableEq, Repr

/-- Fate of the related inscription. -/
inductive Fate
  | convertedOfficiously | lapses | followsPrincipalTerm
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 65 n.º 4 (vigor 1900-01-01). Conversion of the registration converts dependent inscriptions and lapses incompatible ones; cancellation or lapse of the provisional registration converts the incompatible inscription (the dependent one simply ends with the registration's term). -/
def fate : Dependence → PrincipalEvent → Fate
  | .dependent, .convertedToDefinitive => .convertedOfficiously
  | .incompatible, .convertedToDefinitive => .lapses
  | .incompatible, .cancelledOrLapsed => .convertedOfficiously
  | .dependent, .cancelledOrLapsed => .followsPrincipalTerm

/-- For an incompatible inscription the two possible events have opposite outcomes: it survives the principal registration's
death and perishes with its success. -/
theorem incompatible_inverts : fate .incompatible .convertedToDefinitive = .lapses ∧
    fate .incompatible .cancelledOrLapsed = .convertedOfficiously := by decide

/-- The art. 65 fixed terms (1 year, 5 years) all exceed the six-month default of art. 18 n.º 3. -/
theorem fixed_terms_exceed_default : ∀ (num : Nat) (c : Char) (n : Nat),
    provisionalValidity num c none = .months n → 6 ≤ n := by
  intro num c n h
  unfold provisionalValidity at h
  split at h <;> simp_all <;> omega

/-! ### Art. 71: publication -/

/-- Source: DL 403/1986 [anexo] art. 71 n.os 1 and 2 (vigor 1900-01-01). Publications under art. 70 n.º 4 are promoted within five days of the registration. -/
def publicationOnTime (registered published : Date) : Bool := onTime registered published 5

/-- Basis of a publication. -/
inductive PublicationBasis
  | electronicData | certificate
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 71 n.º 3 (vigor 1900-01-01). Publication rests on electronic data, and on certificates only when that channel is unavailable. -/
def publicationBasis (electronicAvailable : Bool) : PublicationBasis :=
  if electronicAvailable then .electronicData else .certificate

/-- Source: DL 403/1986 [anexo] art. 71 n.º 4 (vigor 1900-01-01). Certificates for publication must contain the indications required by Community law. -/
def publicationCertificateValid (containsRequiredIndications : Bool) : Bool := containsRequiredIndications

/-- Who may sign the annotation of publication. -/
inductive Official
  | conservador | registryOfficial | other
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 71 n.º 5 (vigor 1900-01-01). The annotation of publications on the ficha is signed by the conservador or any registry official. -/
def mayAnnotatePublication : Official → Bool
  | .conservador | .registryOfficial => true
  | .other => false

/-! ### Art. 75: proof -/

/-- Source: DL 403/1986 [anexo] art. 75 n.os 1 and 2 (vigor 2012-10-01). Registration is proved by certificate, valid for six months from issue. -/
def certificateValid (issued today : Date) : Bool := decide (today ≤ addMonths issued 6)

/-- Source: DL 403/1986 [anexo] art. 75 n.º 6 (vigor 2012-10-01). The free online service lasts three months per registration process. -/
def freeOnlineServiceActive (processStart today : Date) : Bool := decide (today ≤ addMonths processStart 3)

/-! ### Art. 80: supply in case of seizure of shares registered to a third party -/

/-- What the cited holder does. -/
inductive HolderDeclaration
  | notTheirs | theirs | silent
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 80 n.º 1 (vigor 1900-01-01). The judge must order citation of the registered holder when a provisional registration of arrest, seizure or insolvency apprehension of shares concerns shares registered to someone other than the debtor. -/
def citationRequired (provisionalSeizureRegistration holderIsDebtor : Bool) : Bool :=
  provisionalSeizureRegistration && !holderIsDebtor

/-- Source: DL 403/1986 [anexo] art. 80 n.os 1, 3 and 4 (vigor 1900-01-01). The holder declares within 10 days whether the shares are theirs; a late or absent declaration counts as silence. -/
def effectiveDeclaration (cited : Date) : Option (Bool × Date) → HolderDeclaration
  | some (owns, d) => if onTime cited d 10 then (if owns then .theirs else .notTheirs) else .silent
  | none => .silent

/-- Judge's consequence. -/
inductive JudgeAction
  | certificateForOfficiousConversion | referToOrdinaryMeansAndAnnotate
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 80 n.os 3 and 4 (vigor 1900-01-01). Denial or silence leads to a certificate for officious conversion; a claim of ownership sends the parties to ordinary means, with annotation. -/
def judgeAction : HolderDeclaration → JudgeAction
  | .notTheirs | .silent => .certificateForOfficiousConversion
  | .theirs => .referToOrdinaryMeansAndAnnotate

/-- Source: DL 403/1986 [anexo] art. 80 n.º 5 (vigor 1900-01-01). The provisional registration's term is extended until the registration of the declaratory action lapses or is cancelled (`none` = still running); never shortened below the original end. -/
def provisionalEnd (original : Date) (actionRegistered : Bool) (actionRegistrationEnd : Option Date) : Option Date :=
  if actionRegistered then (match actionRegistrationEnd with | some e => some (Date.maxDate original e) | none => none)
  else some original

/-- Source: DL 403/1986 [anexo] art. 80 n.º 6 (vigor 1900-01-01). If the action succeeds, conversion may be requested within eight days of res judicata. -/
def conversionRequestOnTime (resJudicata requested : Date) : Bool := onTime resJudicata requested 8

/-- The extension of n.º 5 never ends the registration earlier than its original term. -/
theorem extension_never_shortens (o : Date) (e : Option Date) (r : Bool) :
    ∀ x, provisionalEnd o r e = some x → o ≤ x := by
  intro x h
  unfold provisionalEnd at h
  have hrefl : o ≤ o := Nat.le_refl _
  cases r
  · simp at h; subst h; exact hrefl
  · cases e with
    | none => simp at h
    | some e' =>
      simp at h
      subst h
      unfold Date.maxDate
      by_cases hc : o ≤ e'
      · rw [if_pos hc]; exact hc
      · rw [if_neg hc]; exact hrefl

/-! ### Art. 88: summary rejection -/

/-- Stage reached by a request in art. 88. -/
inductive LiminarStage
  | proceeds | rejected | impugned | repairedAndProceeds | forwardedAfterNotice
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 88 n.os 1, 3 and 4 (vigor 2008-07-21). A manifestly unfounded request is rejected by reasoned order; if challenged the conservador may repair it, otherwise the interested parties are notified for 10 days and the file is forwarded. -/
def liminarStage (manifestlyUnfounded challenged repaired : Bool) (noticeGiven : Date) (today : Date) : LiminarStage :=
  if !manifestlyUnfounded then .proceeds
  else if !challenged then .rejected
  else if repaired then .repairedAndProceeds
  else if onTime noticeGiven today 10 then .impugned
  else .forwardedAfterNotice

/-! ### Art. 90: notification of interested parties -/

/-- Who is notified. -/
inductive Notifiee
  | interested | publicProsecutor
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 90 n.os 1 and 2 (vigor 2008-07-21). Non-applicant interested parties are notified, or the Ministério Público if they are unknown. -/
def notifiee (interestedKnown : Bool) : Notifiee := if interestedKnown then .interested else .publicProsecutor

/-- Source: DL 403/1986 [anexo] art. 90 n.º 1 (vigor 2008-07-21). The opposition must be lodged within 10 days with evidence and payment of the fees due. -/
def oppositionValid (notified lodged : Date) (evidenceAttached feesPaid : Bool) : Bool :=
  onTime notified lodged 10 && evidenceAttached && feesPaid

/-- Means of notification. -/
inductive NotificationMeans
  | electronic | registeredLetter | publishedNotice
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 90 n.os 3 and 4 (vigor 2008-07-21). Electronic notification; otherwise registered letter with return receipt; if the letter comes back or the receipt is unsigned because of refusal, a notice is published (art. 167 n.º 1 CSC). -/
def notificationMeans (electronicPossible letterReturnedOrRefused : Bool) : NotificationMeans :=
  if electronicPossible then .electronic
  else if letterReturnedOrRefused then .publishedNotice
  else .registeredLetter

/-- Source: DL 403/1986 [anexo] art. 90 n.º 5 (vigor 2008-07-21). No fee is due for the notice publication. -/
def noticePublicationFee : Cents := 0

/-! ### Art. 91: evidence and decision -/

/-- Source: DL 403/1986 [anexo] art. 91 n.º 2 (vigor 2008-07-21). A party may present at most three witnesses (read per party). -/
def witnessesAllowed (n : Nat) : Bool := decide (n ≤ 3)

/-- Source: DL 403/1986 [anexo] art. 91 n.º 6 (vigor 2008-07-21). The decision on rectification is due within 10 days (here from the close of the evidence). -/
def rectificationDecisionOnTime (evidenceClosed decided : Date) : Bool := onTime evidenceClosed decided 10

/-- Source: DL 403/1986 [anexo] art. 91 n.º 1 (vigor 2008-07-21). Evidence starts once the opposition is received or its period elapsed. -/
def evidencePhaseMayStart (oppositionReceived : Bool) (notified today : Date) : Bool :=
  oppositionReceived || !onTime notified today 10

/-! ### Art. 93: judicial challenge -/

/-- Next step of the judicial challenge. -/
inductive ChallengeStep
  | waitingForReplies | toPublicProsecutor
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 93 n.os 1 and 2 (vigor 2007-01-01). Interested parties are notified for 10 days; with none to notify or once the 10 days have run, the file goes to the Ministério Público. -/
def challengeStep (anyoneToNotify : Bool) (notified today : Date) : ChallengeStep :=
  if !anyoneToNotify || !onTime notified today 10 then .toPublicProsecutor else .waitingForReplies

/-! ### Arts. 95 and 96: reconstitution (reforma) -/

/-- Source: DL 403/1986 [anexo] art. 95 n.º 1 (vigor 1900-01-01). The auto starting the process must state the circumstances, the documents affected and the period of the registrations. -/
def reformaAutoComplete (circumstances documentsSpecified periodStated : Bool) : Bool :=
  circumstances && documentsSpecified && periodStated

/-- Source: DL 403/1986 [anexo] art. 95 n.os 2 and 3 (vigor 1900-01-01). Interested parties have two months from the edital citation to bring their documents; after the period, with the citation held valid by final order, the Ministério Público communicates to the conservador. -/
def reformaCommunicationMayBePromoted (citation today : Date) (citationValidByFinalOrder : Bool) : Bool :=
  decide (addMonths citation 2 < today) && citationValidByFinalOrder

/-- Kind of claim in art. 96. -/
inductive ClaimKind
  | omittedInscription | againstReformedRegistration
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 96 n.º 1 (vigor 1900-01-01). Claims against the reconstituted records may be made within 30 days of the second edital citation. -/
def claimOnTime (citation lodged : Date) : Bool := onTime citation lodged 30

/-- Treatment of a claim. -/
inductive ClaimTreatment
  | inscribedProvisionalByNature | copiesAttachedAndPendencyAnnotated
  deriving DecidableEq, Repr

/-- Source: DL 403/1986 [anexo] art. 96 n.os 2 and 3 (vigor 1900-01-01). A claim of omission is inscribed provisionally by nature; a challenge to the reformed record has copies attached and its pendency annotated. -/
def claimTreatment : ClaimKind → ClaimTreatment
  | .omittedInscription => .inscribedProvisionalByNature
  | .againstReformedRegistration => .copiesAttachedAndPendencyAnnotated

/-! ### Arts. 99, 100: claim (reclamação) -/

/-- Source: DL 403/1986 [anexo] art. 99 n.os 1 and 2 (vigor 1900-01-01). A claim is due 30 days from the end of the registration period; if the request was by post or the dispatch was issued outside the legal period, 30 days from notification of the dispatch. -/
def claimDeadlineDay (registrationPeriodEnd notified : Date) (byPost dispatchLate : Bool) : Nat :=
  (if byPost || dispatchLate then notified.toDays else registrationPeriodEnd.toDays) + 30

/-- Source: DL 403/1986 [anexo] art. 99 n.º 3 (vigor 1900-01-01). The claim must be written and reasoned, and filed in time. -/
def reclamationValid (registrationPeriodEnd notified lodged : Date) (byPost dispatchLate written reasoned : Bool) : Bool :=
  decide (lodged.toDays ≤ claimDeadlineDay registrationPeriodEnd notified byPost dispatchLate) && written && reasoned

/-- A late dispatch is notified after the registration period ended, so the n.º 2 deadline is never earlier than the n.º 1 deadline. -/
theorem late_dispatch_not_earlier (e n : Date) (b : Bool) (h : e.toDays ≤ n.toDays) :
    claimDeadlineDay e n b true ≥ claimDeadlineDay e n b false := by
  unfold claimDeadlineDay
  cases b <;> simp <;> omega

/-- A postal applicant who is notified early gets an earlier deadline than the general rule would give:
registration period ends on day 10 after presentation, notification on day 3, so the n.º 2 deadline is 33 and n.º 1 would give 40. -/
theorem postal_early_notification_shorter :
    ∃ e n : Date, claimDeadlineDay e n true false < claimDeadlineDay e n false false := by
  refine ⟨⟨2024, 1, 11⟩, ⟨2024, 1, 4⟩, ?_⟩
  decide

/-- Source: DL 403/1986 [anexo] art. 100 n.os 1 and 2 (vigor 1900-01-01). The conservador rules on the claim within five days, repairing or maintaining the decision; the claimant is notified within 48 hours. -/
def claimRulingOnTime (received ruled : Date) (hoursUntilNotified : Nat) : Bool :=
  onTime received ruled 5 && decide (hoursUntilNotified ≤ 48)

/-! ### Arts. 101, 101-B: challenge of refusal -/

/-- Source: DL 403/1986 [anexo] art. 101 n.º 1 (vigor 2007-01-01). A refusal may be challenged by hierarchical appeal to the director-geral or judicially in the court of the conservatória's area. -/
def refusalChallengeRoutes : List String := ["recurso hierárquico", "impugnação judicial"]

/-- Source: DL 403/1986 [anexo] art. 101 n.º 2 (vigor 2007-01-01). Judicial impugnation within 30 days of the art. 50 notification. -/
def judicialImpugnationOnTime (notified lodged : Date) : Bool :=
  decide (lodged.toDays ≤ roll calendario.opn (notified.toDays + 30))

/-- The 30 days end on Saturday, 5 July 2025: the last day is Monday the 7th. -/
example : [⟨2025, 7, 7⟩, ⟨2025, 7, 8⟩].map (judicialImpugnationOnTime ⟨2025, 6, 5⟩) =
    [true, false] := by decide +kernel

/-- If the art. 50 notification is made on time, the judicial impugnation window closes, at the
latest, on the day to which the end of 32 days after the dispatch passes. -/
theorem impugnation_window_le_passed_end (dispatch notified lodged : Date)
    (h1 : dispatchNotificationTimely dispatch notified = true) (h2 : judicialImpugnationOnTime notified lodged = true) :
    lodged.toDays ≤ roll calendario.opn (dispatch.toDays + 32) := by
  unfold dispatchNotificationTimely onTime at h1
  unfold judicialImpugnationOnTime at h2
  simp only [decide_eq_true_eq] at h1 h2
  exact Nat.le_trans h2 (roll_mono _ (by omega))

/-- Source: DL 403/1986 [anexo] art. 101-B n.os 1 and 2 (vigor 2008-07-21). After a challenge the conservador sustains or repairs within 10 days and notifies, enclosing photocopies of the file's documents. -/
def sustainOrRepairOnTime (challenged ruled : Date) (copiesEnclosed : Bool) : Bool :=
  onTime challenged ruled 10 && copiesEnclosed

/-- Source: DL 403/1986 [anexo] art. 101-B n.º 3 (vigor 2008-07-21). If the decision is sustained, the file goes to the competent body within five days with certified copy of the qualification dispatch and the necessary documents. -/
def forwardingOnTime (sustained forwarded : Date) (certifiedDispatchCopy documentsIncluded : Bool) : Bool :=
  onTime sustained forwarded 5 && certifiedDispatchCopy && documentsIncluded

end Law.Acts.DL_403_1986.P001
