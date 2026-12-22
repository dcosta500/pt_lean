import Law.Common

/-!
# Varios batch 2027: Portaria 1386/2004 (legal-aid fees), Portaria 931/2006 (firearms licence models),
# Portaria 794-B/2007 (Casa Pronta), Portaria 1513/2007 (lost property), Portaria 937/2008 (rural tourism),
# Portaria 68-B/2008 (penal mediators), Portaria 282/2010 (labour mediators), Portaria 112-A/2011 (tax
# arbitration), Portaria 11/2012 (IPDJ structure)

## Articles formalized
* Portaria 1386/2004 art. 2-A (reference unit 28 € for 2025; later years updated under Lei 34/2004 art. 36, a
  parameter), art. 5 (22 € per hour of intervention; daily cap for summary processes; appeal / reclamation fees;
  +1/4 for special complexity; proof of settlement), art. 8 (expense note right after the act, or within 5 days of
  the decision).
* Portaria 931/2006 art. 4 (replacement of old licence models at renewal; domiciliary-detention holders within 2
  years of entry into force; transitional hunting use of reclassified class C arms; voluntary replacement).
* Portaria 794-B/2007 art. 3 (scheduling within 5 working days unless the party wants later; documents 3 working days
  before, 6 working days for mailing; rescheduling; cancellation = withdrawal), art. 12 (1-year availability).
* Portaria 1513/2007 art. 2 (custody of found objects), art. 3 (restitution: documents 3 months from the
  announcement, other objects 1 year from delivery; finder's claim), art. 4 (destination of unclaimed objects).
* Portaria 937/2008 art. 23 (casas de campo: 1 bathroom per 3 rooms, 7 / 9 m²), art. 24 (agro-turismo: 1 bathroom
  per 2 units; annex units of up to 3 rooms with 1 or 2 bathrooms).
* Portaria 68-B/2008 [anexo] arts. 7-11 (penal mediators: requirements, admission deadlines, scoring with interview
  weight at most 50 %, pass mark 9.5, final list, appeal).
* Portaria 282/2010 [anexo3] arts. 4, 6, 8, 10, 11 (labour mediators: requirements, admission deadlines, pass mark 10,
  final decision deadlines, 1-year validity of the lists).
* Portaria 112-A/2011 art. 3 (tax arbitration binding up to 10 000 000 €; qualified presiding arbitrator from
  500 000 € and 1 000 000 €).
* Portaria 11/2012 [anexo] art. 1 (IPDJ: caps of 18 second-level units, 4 teams, 60 local service points).

## Modelling choices and readings
* Money in `Cents`; scores in hundredths of a valor (0..2000); weights in percent.
* Months and years are added on the calendar (`addMonths`, `addYears`, same day number; an invalid day such as
  31 April sorts just after the month's last day, which is harmless for "until" comparisons).
* Portaria 1386/2004 art. 5 n.º 1 does not say how part-hours count: the fee is kept exact pro rata
  (`hourlyFeeX60`, in 1/60 cent from minutes). «quando autorizada» is read as qualifying the intervention (an input).
  N.º 2 caps the day at the highest table fee for summary processes (a parameter) plus the hourly amount. N.º 5 is
  kept exact in quarter-cents.
* Portaria 1386/2004 art. 8: «seguidamente ao acto» is a judgment input; «cinco dias» counted as calendar days.
* Portaria 931/2006 art. 4 n.º 2: entry into force is a parameter; «dois anos após» = same calendar day 2 years later.
* Portaria 794-B/2007 art. 3: dates are working-day ordinals (the calendar of holidays is outside the text).
  N.º 1 «posterior a cinco dias úteis» = more than 5 working days after the request.
* Portaria 1513/2007 art. 2 n.º 2 is not applied to goods that must be seized by law (n.º 4 c)), nor to the objects of
  n.º 3. Art. 4 n.º 2: the one-month period is counted from the moment the documents become unclaimed (the text does
  not say), an input.
* Portaria 937/2008: «uma instalação sanitária para cada três quartos» read as `3 * baths ≥ rooms` (rounding up).
* Portaria 68-B/2008 art. 7 a) / 282/2010 art. 4 a): «ter mais de 25 anos» read literally as strictly more than 25
  years at the closing date of applications (the day after the 25th birthday suffices).
* Portaria 68-B/2008 art. 9: final score = weighted mean; with no interview the curricular score is the final score.
* Portaria 112-A/2011 art. 3: degrees are ordered (doctorate in tax law ≥ master in tax law); a former tax judge
  qualifies at every level. «igual ou superior» thresholds are inclusive, the binding cap is «não superior».

## Findings
* Portaria 1513/2007 art. 3 n.º 4 has an outdated reference. It gives the object to the finder
  «Quando não tenha ocorrido restituição nos termos do número anterior», but n.º 3 provides no
  restitution: it only says «Ficam excluídos do número anterior os objetos que, pela sua natureza,
  sejam suscetíveis de conter dados pessoais». The reference should be to n.º 2, by which objects
  «podem ser reclamados durante um ano após a entrega». The text is that of Portaria 232/2025/1,
  which is not in the DB; n.º 3 has the spelling «objetos», unlike n.ºs 2 and 4, a sign that it was
  inserted then. The finder still has to wait for one year, counted from the delivery (n.º 2) or,
  if the finder keeps the thing, «a contar do anúncio ou aviso» (art. 2 n.º 2), and cannot have
  data-bearing objects (art. 2 n.º 3, art. 4 n.º 5). `finder_claim_readings_differ` and
  `finder_claim_literal_data_bearing` only show what the reference, taken as written, would change.
* `documents_sent_while_claimable` (depends on the reading): by Portaria 1513/2007 art. 3 n.º 1
  documents can be claimed «até três meses, desde o dia do anúncio de que foram achados», and by
  art. 4 n.º 1 they go to the issuer «Findo o prazo de três meses após a entrega à PSP ou à GNR». If
  the sending is counted from the delivery and the announcement is made later, the documents leave
  the police while the holder can still claim them. If art. 2 n.º 6 rules («Tratando-se de
  documentos, o prazo de depósito é o previsto no n.º 1 do artigo seguinte»), the deposit lasts
  until the end of the period to claim, and the defect disappears. No paragraph says which.

## Notes (not findings)
* Portaria 794-B/2007 art. 3: with the default scheduling (n.º 1), a party sending documents by post (n.º 4, 6 working
  days) must have posted them before making the request (`mail_must_precede_request`); the party can ask for a later
  date, so no conflict.
* Portaria 1513/2007 art. 3 n.º 3 removes data-bearing objects from the restitution rule of n.º 2 without giving
  them another one; art. 4 n.º 5 counts their destruction period from the end of the art. 3 n.º 1 (documents) period.
* Portaria 937/2008 arts. 23-24: paragraph breaks are missing in the DB text (artefact).
* Portaria 68-B/2008 vs 282/2010: the penal route accepts professional experience instead of a degree and passes at
  9.5; the labour route requires a degree and 10 (`experience_only_penal_not_labour`, `pass_marks_differ`).
* Portaria 1319/2010 art. 4: triaged (spent transitional rule, ended 2011-02-28, plus a delegation).
* Portaria 1386/2004 art. 2-A n.º 1 is limited to 2025 by its text; the later value is a parameter.

## Left out
Portaria 11/2012 art. 1 n.º 1-3 and 6 list units (organisational; only counted); Portaria 68-B/2008 art. 9 n.º 2-4
and 8 (factors of the curricular and interview assessment); Portaria 282/2010 art. 8 n.º 2 (grid content).
-/

namespace Law.Acts.Varios.P2027

open Law

/-- Same calendar day `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same day number `k` months later. -/
def addMonths (t : Date) (k : Nat) : Date :=
  ⟨t.y + (t.m - 1 + k) / 12, (t.m - 1 + k) % 12 + 1, t.d⟩

/-! ## Portaria 1386/2004 -/

/-- Source: Portaria 1386/2004 [decreto] art. 2-A n.º 1 (vigor 2025-08-02). Reference unit: 28,00 € for 2025; from 2026 the value updated under Lei 34/2004 art. 36 (parameter `updated`); undefined before 2025. -/
def referenceUnit (year : Nat) (updated : Nat → Cents) : Option Cents :=
  if year = 2025 then some 2800 else if 2026 ≤ year then some (updated year) else none

/-- Source: Portaria 1386/2004 [decreto] art. 5 n.º 1 (vigor 2025-08-02). Fee for an authorised intervention, 22 € per hour from the effective start to the declared end, exact pro rata, in 1/60 cent. -/
def hourlyFeeX60 (authorised : Bool) (startMin endMin : Nat) : Int :=
  if authorised then 2200 * ((endMin - startMin : Nat) : Int) else 0

/-- Source: Portaria 1386/2004 [decreto] art. 5 n.º 2 (vigor 2025-08-02). A day in which all interventions are in summary / sumaríssimo processes: table fees capped at the highest table fee for these processes, plus the hourly amount (in 1/60 cent). -/
def summaryDayFeesX60 (allSummary : Bool) (tableFees : List Cents) (highestSummaryFee : Cents)
    (hourlyX60 : Int) : Int :=
  let total := tableFees.foldl (· + ·) 0
  (if allSummary then min total highestSummaryFee else total) * 60 + hourlyX60

/-- However many interventions, a summary-only day never exceeds the highest fee plus the hourly amount. -/
theorem summaryDay_capped (fees : List Cents) (h : Cents) (x : Int) :
    summaryDayFeesX60 true fees h x ≤ h * 60 + x := by
  unfold summaryDayFeesX60
  simp only [Cents, ite_true] at *
  have := Int.min_le_right (fees.foldl (· + ·) 0) h
  omega

/-- Source: Portaria 1386/2004 [decreto] art. 5 n.º 3 (vigor 2025-08-02). Fees for an appeal (ordinary, extraordinary, Constitutional Court) are due when it is admitted; if not admitted, n.º 4: the reclamation against non-admission is paid per table only when upheld. -/
def appealFee (admitted reclamationUpheld : Bool) (appealTable reclamationTable : Cents) : Cents :=
  if admitted then appealTable else if reclamationUpheld then reclamationTable else 0

/-- Source: Portaria 1386/2004 [decreto] art. 5 n.º 5 (vigor 2025-08-02). Fee for a process, in quarter-cents: table value plus one quarter of it when special complexity is recognised by judicial order. -/
def processFeeX4 (tableValue : Cents) (complexityByOrder : Bool) : Int :=
  4 * tableValue + (if complexityByOrder then tableValue else 0)

/-- Source: Portaria 1386/2004 [decreto] art. 5 n.º 6 (vigor 2025-08-02). Settlement in legal consultation is paid only against the beneficiary's signed declaration with the transaction document attached. -/
def settlementPayable (signedDeclaration documentAttached : Bool) : Bool :=
  signedDeclaration && documentAttached

/-- Situation of the expense note. -/
inductive ExpenseCase | actForWhichAppointed | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1386/2004 [decreto] art. 8 (vigor 1900-01-01). Expense note on time: n.º 1 right after the act or diligence for which the professional was appointed (judgment input); n.º 2 otherwise within 5 days of the decision in the process. -/
def expenseNoteOnTime (c : ExpenseCase) (presentedRightAfterAct : Bool) (decision presented : Date) : Bool :=
  match c with
  | .actForWhichAppointed => presentedRightAfterAct
  | .other => decide (presented ≤ decision.addDays 5)

/-! ## Portaria 931/2006 -/

/-- Holders covered by the transitional rule. -/
inductive LicenceHolder
  | existingLicence          -- n.º 1 and 3: alvarás, licenças, livretes
  | domiciliaryDetention     -- n.º 2: licence under art. 46 of DL 37313
  | bigGameClassC            -- n.º 4: big-game arms reclassified as class C, no military configuration
  deriving DecidableEq, Repr

/-- When the new model is due. -/
inductive ReplacementDue | atRenewal | byDate (d : Date)
  deriving DecidableEq, Repr

/-- Source: Portaria 931/2006 [decreto] art. 4 (vigor 1900-01-01). New models replace old ones at renewal (n.º 1, 3, 4); domiciliary-detention holders must apply to PSP within 2 years of entry into force (n.º 2). -/
def replacementDue (h : LicenceHolder) (entryIntoForce : Date) : ReplacementDue :=
  match h with
  | .domiciliaryDetention => .byDate (addYears entryIntoForce 2)
  | _ => .atRenewal

/-- Source: Portaria 931/2006 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Until replacement, reclassified class C arms may be used for hunting by legally qualified holders. -/
def transitionalHuntingUse (h : LicenceHolder) (legallyQualified : Bool) : Bool :=
  h == .bigGameClassC && legallyQualified

/-- Source: Portaria 931/2006 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Voluntary replacement is always allowed. -/
def voluntaryReplacementAllowed (_h : LicenceHolder) : Bool := true

/-! ## Portaria 794-B/2007 (dates are working-day ordinals) -/

/-- Source: Portaria 794-B/2007 [corpo] art. 3 n.º 1 (vigor 1900-01-01). The act can be scheduled more than 5 working days after the request only if the party so wishes. -/
def schedulingAllowed (request date : Nat) (partyWantsLater : Bool) : Bool :=
  decide (request ≤ date) && (decide (date ≤ request + 5) || partyWantsLater)

/-- How the documents reach the registry. -/
inductive DocDelivery | handOrElectronic (day : Nat) | post (sentDay : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 794-B/2007 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Documents available at least 3 working days before (electronic sending counts, n.º 3); by post, sent at least 6 working days before (n.º 4). -/
def documentsOnTime (d : DocDelivery) (date : Nat) : Bool :=
  match d with
  | .handOrElectronic day => decide (day + 3 ≤ date)
  | .post sent => decide (sent + 6 ≤ date)

/-- Source: Portaria 794-B/2007 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Failure of n.º 1-4 forces rescheduling unless holding the act does not harm the service. -/
def mustReschedule (rulesMet noHarmToService : Bool) : Bool := !rulesMet && !noHarmToService

/-- Source: Portaria 794-B/2007 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Cancellation for reasons attributable to the parties counts, for fees, as withdrawal. -/
def countsAsWithdrawal (cancelled attributableToParties : Bool) : Bool := cancelled && attributableToParties

/-- With default scheduling, documents sent by post must have been posted before the request itself. -/
theorem mail_must_precede_request (req date sent : Nat)
    (hs : schedulingAllowed req date false = true) (hd : documentsOnTime (.post sent) date = true) :
    sent < req := by
  simp [schedulingAllowed, documentsOnTime] at hs hd
  omega

/-- Source: Portaria 794-B/2007 [corpo] art. 12 (vigor 1900-01-01). The pre-emption information stays available for one year from the confirmation of payment. -/
def preemptionInfoAvailable (paymentConfirmed d : Date) : Bool :=
  decide (paymentConfirmed ≤ d) && decide (d < addYears paymentConfirmed 1)

/-! ## Portaria 1513/2007 -/

/-- Kind of found object. -/
inductive FoundKind
  | personalDocument | dataBearing | perishable | degraded | mustBeSeized | cash | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1513/2007 [decreto] art. 2 n.º 1 (vigor 2025-05-24). Delivery is regular if place, day and hour are declared; identification is needed only to invoke Código Civil arts. 1318 and 1323. -/
def deliveryRegular (placeTimeDeclared invokesCivilCode identified : Bool) : Bool :=
  placeTimeDeclared && (!invokesCivilCode || identified)

/-- Outcome of the delivery. -/
inductive Custody
  | finderKeeps | donated | destroyed | seizedUnderDL11_2007 | bankDepositBy (d : Date)
  | documentDeposit | policePost
  deriving DecidableEq, Repr

/-- Source: Portaria 1513/2007 [decreto] art. 2 (vigor 2025-05-24). n.º 2: finder keeps an object of unknown owner he wants to acquire (police only register and announce), never for documents or data-bearing objects (n.º 3); n.º 4: perishables donated unless worthless (destroyed), degraded objects destroyed, seizable goods under DL 11/2007; n.º 6 documents deposited; n.º 7 cash banked within 2 days; n.º 5 otherwise kept at the post. -/
def custody (k : FoundKind) (ownerUnknown finderWantsIt finderIdentified worthless : Bool)
    (delivery : Date) : Custody :=
  if k != .personalDocument && k != .dataBearing && k != .mustBeSeized
      && ownerUnknown && finderWantsIt && finderIdentified then .finderKeeps
  else match k with
    | .perishable => if worthless then .destroyed else .donated
    | .degraded => .destroyed
    | .mustBeSeized => .seizedUnderDL11_2007
    | .personalDocument => .documentDeposit
    | .cash => .bankDepositBy (delivery.addDays 2)
    | _ => .policePost

/-- The finder never holds documents or data-bearing objects (n.º 3). -/
theorem finder_never_holds_data (k : FoundKind) (hk : k = .personalDocument ∨ k = .dataBearing)
    (a b c w : Bool) (d : Date) : custody k a b c w d ≠ .finderKeeps := by
  rcases hk with h | h <;> subst h <;> cases a <;> cases b <;> cases c <;> cases w <;> simp [custody]

/-- Source: Portaria 1513/2007 [decreto] art. 3 n.º 1 (vigor 2025-05-24). Identity and nominative documents can be claimed by their holder until three months from the day of the announcement. -/
def documentClaimable (announcement d : Date) : Bool :=
  decide (announcement ≤ d) && decide (d ≤ addMonths announcement 3)

/-- Source: Portaria 1513/2007 [decreto] art. 3 n.º 2 (vigor 2025-05-24). Other objects can be claimed by whoever proves ownership during one year after delivery; n.º 3 excludes data-bearing objects. -/
def objectClaimableByOwner (k : FoundKind) (delivery d : Date) (provesOwnership : Bool) : Bool :=
  k != .personalDocument && k != .dataBearing && provesOwnership
    && decide (delivery ≤ d) && decide (d ≤ addYears delivery 1)

/-- Source: Portaria 1513/2007 [decreto] art. 3 n.º 4 (vigor 2025-05-24). Finder's claim, intended reading («número anterior» = n.º 2): object within n.º 2, its year over without restitution; not for officers or staff whose job is recovering lost goods (n.º 5); special regimes apply instead (n.º 6). -/
def finderEntitledIntended (k : FoundKind) (delivery d : Date) (restituted isRecoveryStaff
    specialRegime : Bool) : Bool :=
  k != .personalDocument && k != .dataBearing && !restituted && decide (addYears delivery 1 < d)
    && !isRecoveryStaff && !specialRegime

/-- Source: Portaria 1513/2007 [decreto] art. 3 n.º 4 (vigor 2025-05-24). Only to compare: the
finder's claim with the outdated reference taken as written («número anterior» = n.º 3, which
restitutes nothing); only no restitution, n.º 5 and n.º 6 remain. -/
def finderEntitledLiteral (k : FoundKind) (_delivery _d : Date) (restituted isRecoveryStaff
    specialRegime : Bool) : Bool :=
  k != .personalDocument && !restituted && !isRecoveryStaff && !specialRegime

/-- Finding (outdated reference): «número anterior» in n.º 4 should be n.º 2. Taken as written
(n.º 3), it would let the finder take the object on the day of delivery; the rule is that of n.º 2,
with the year of the owner. -/
theorem finder_claim_readings_differ (t : Date) :
    finderEntitledLiteral .other t t false false false = true ∧
    finderEntitledIntended .other t t false false false = false := by
  have h : ¬ ((addYears t 1).key < t.key) := by simp only [addYears, Date.key]; omega
  refine ⟨by simp [finderEntitledLiteral], ?_⟩
  simp only [finderEntitledIntended]
  have : decide (addYears t 1 < t) = false := decide_eq_false h
  simp [this]

/-- Finding (outdated reference, as the previous one): taken as written, n.º 4 would also reach
data-bearing objects, which art. 2 n.º 3 and art. 4 n.º 5 keep from the finder. -/
theorem finder_claim_literal_data_bearing (t d : Date) :
    finderEntitledLiteral .dataBearing t d false false false = true ∧
    finderEntitledIntended .dataBearing t d false false false = false := by
  simp [finderEntitledLiteral, finderEntitledIntended]

/-- Destination of unclaimed objects. -/
inductive Destination
  | issuerBy (d : Date) | embassyBy (d : Date) | mai_SG | issuer | destroyed | annualAuction
  | destroyBy (d : Date) | keptWithSecureWipe | none
  deriving DecidableEq, Repr

/-- Unclaimed item categories for art. 4. -/
inductive UnclaimedKind
  | officialNominative | foreignPublicNominative | otherNominative | dataBearing | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1513/2007 [decreto] art. 4 (vigor 2025-05-24). n.º 1 official documents to the issuer after 3 months from delivery; n.º 2 foreign documents to the embassy within one month (else MAI General Secretariat); n.º 3 other nominative documents to an identifiable issuer seated in Portugal, else destroyed; n.º 4 other goods of no interest to the force to the annual auction; n.º 5 data-bearing goods destroyed within a year of the end of the art. 3 n.º 1 period unless of interest (then secure wipe and report). -/
def destination (k : UnclaimedKind) (delivery unclaimedSince claimEnd : Date)
    (embassyExists issuerIdentifiedInPT ofInterestToForce : Bool) : Destination :=
  match k with
  | .officialNominative => .issuerBy (addMonths delivery 3)
  | .foreignPublicNominative => if embassyExists then .embassyBy (addMonths unclaimedSince 1) else .mai_SG
  | .otherNominative => if issuerIdentifiedInPT then .issuer else .destroyed
  | .dataBearing => if ofInterestToForce then .keptWithSecureWipe else .destroyBy (addYears claimEnd 1)
  | .other => if ofInterestToForce then .none else .annualAuction

/-- Finding (depends on the reading): delivered 10 Jan 2025 and announced 20 Jan 2025. If the three
months of art. 4 n.º 1 run from the delivery, on 15 Apr 2025 the document has already been sent to
the issuer while the holder can still claim it under art. 3 n.º 1. There is no defect if the deposit
lasts for the period to claim (art. 2 n.º 6). -/
theorem documents_sent_while_claimable :
    destination .officialNominative ⟨2025, 1, 10⟩ ⟨2025, 1, 10⟩ ⟨2025, 1, 10⟩ false false false
      = .issuerBy ⟨2025, 4, 10⟩ ∧
    (⟨2025, 4, 10⟩ : Date) < ⟨2025, 4, 15⟩ ∧ documentClaimable ⟨2025, 1, 20⟩ ⟨2025, 4, 15⟩ = true := by
  decide

/-! ## Portaria 937/2008 -/

/-- Source: Portaria 937/2008 [corpo] art. 23 (vigor 1900-01-01). Casa de campo: at least one bathroom per three rooms; single rooms at least 7 m², double rooms at least 9 m². -/
def casaDeCampoOk (rooms baths : Nat) (singleAreas doubleAreas : List Nat) : Bool :=
  decide (rooms ≤ 3 * baths) && singleAreas.all (7 ≤ ·) && doubleAreas.all (9 ≤ ·)

/-- Source: Portaria 937/2008 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Annex unit of agro-turismo: up to 3 rooms, a private living room, one bathroom for 1-2 rooms and two for 3. -/
def annexUnitOk (rooms baths : Nat) (privateLivingRoom : Bool) : Bool :=
  decide (1 ≤ rooms ∧ rooms ≤ 3) && privateLivingRoom && decide ((if rooms = 3 then 2 else 1) ≤ baths)

/-- Source: Portaria 937/2008 [corpo] art. 24 (vigor 1900-01-01). Agro-turismo: at least one bathroom per two units (n.º 1), annex units per n.º 2-3 (architectural harmony is a judgment input), room areas 7 / 9 m² (n.º 4). -/
def agroTurismoOk (units baths : Nat) (annexes : List (Nat × Nat × Bool)) (annexHarmonises : Bool)
    (singleAreas doubleAreas : List Nat) : Bool :=
  decide (units ≤ 2 * baths)
    && annexes.all (fun a => annexUnitOk a.1 a.2.1 a.2.2)
    && (annexes.isEmpty || annexHarmonises)
    && singleAreas.all (7 ≤ ·) && doubleAreas.all (9 ≤ ·)

/-- A three-room annex unit with a single bathroom fails n.º 3 whatever else holds. -/
theorem three_room_annex_needs_two_baths (b : Bool) : annexUnitOk 3 1 b = false := by
  cases b <;> decide

/-! ## Portaria 68-B/2008 (penal mediators) and 282/2010 (labour mediators) -/

/-- Common requirements (judgment facts as inputs). -/
structure MediatorCandidate where
  birth : Date
  civilPoliticalRights : Bool
  degreeAdequate : Bool
  experienceAdequate : Bool
  recognisedCourse : Bool
  suitable : Bool          -- idóneo
  portuguese : Bool        -- domínio da língua portuguesa
  deriving Repr

/-- Source: Portaria 68-B/2008 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Penal mediator: more than 25 years old at the closing date; civil and political rights; adequate degree or professional experience; recognised penal-mediation course; suitability; Portuguese. -/
def penalMediatorEligible (c : MediatorCandidate) (closing : Date) : Bool :=
  decide (addYears c.birth 25 < closing) && c.civilPoliticalRights
    && (c.degreeAdequate || c.experienceAdequate) && c.recognisedCourse && c.suitable && c.portuguese

/-- Source: Portaria 282/2010 [anexo3] art. 4 (vigor 1900-01-01). Labour mediator: as above, but an adequate degree is required (experience does not replace it) and the course is in labour mediation. -/
def labourMediatorEligible (c : MediatorCandidate) (closing : Date) : Bool :=
  decide (addYears c.birth 25 < closing) && c.civilPoliticalRights
    && c.degreeAdequate && c.recognisedCourse && c.suitable && c.portuguese

theorem experience_only_penal_not_labour (c : MediatorCandidate) (t : Date)
    (_h : penalMediatorEligible c t = true) (hd : c.degreeAdequate = false) :
    labourMediatorEligible c t = false := by
  simp [labourMediatorEligible, hd]

/-- A deadline in days, calendar or working. -/
structure Period where
  days : Nat
  working : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 68-B/2008 [anexo] art. 8 (vigor 1900-01-01). Penal mediators: verification of admission within 10 working days of the close of applications; appeal of exclusion within 5 days to the GRAL director, without suspensive effect; final list within 15 working days of deciding the appeals. -/
def penalAdmission : Period × Period × Period × Bool := (⟨10, true⟩, ⟨5, false⟩, ⟨15, true⟩, false)

/-- Scores in hundredths of a valor (0..2000); weights in percent. -/
structure PenalScores where
  curricular : Nat
  interview : Option Nat
  wInterview : Nat
  deriving Repr

/-- Source: Portaria 68-B/2008 [anexo] art. 9 n.º 5-6 (vigor 1900-01-01). Valid scoring: scores on 0-20, interview weight at most 50 %. -/
def penalScoringValid (s : PenalScores) : Bool :=
  decide (s.curricular ≤ 2000) && decide (s.wInterview ≤ 50)
    && (match s.interview with | some i => decide (i ≤ 2000) | none => true)

/-- Source: Portaria 68-B/2008 [anexo] art. 9 n.º 5 (vigor 1900-01-01). Final score times 100 (weighted mean; without interview, the curricular score). -/
def penalFinalX100 (s : PenalScores) : Nat :=
  match s.interview with
  | some i => (100 - s.wInterview) * s.curricular + s.wInterview * i
  | none => 100 * s.curricular

/-- Source: Portaria 68-B/2008 [anexo] art. 9 n.º 7 (vigor 1900-01-01). Apt iff final score at least 9.5 valores. -/
def penalApt (s : PenalScores) : Bool := decide (950 * 100 ≤ penalFinalX100 s)

/-- Because the interview weighs at most 50 %, a curricular score of 19 or more guarantees aptness. -/
theorem curricular_19_always_apt (s : PenalScores) (hv : penalScoringValid s = true)
    (hc : 1900 ≤ s.curricular) : penalApt s = true := by
  simp only [penalScoringValid, Bool.and_eq_true, decide_eq_true_eq] at hv
  simp only [penalApt, penalFinalX100, decide_eq_true_eq]
  cases hi : s.interview with
  | none => dsimp only; omega
  | some i =>
    dsimp only
    have h1 : 50 * 1900 ≤ (100 - s.wInterview) * s.curricular :=
      Nat.mul_le_mul (by omega) hc
    omega

/-- Source: Portaria 68-B/2008 [anexo] art. 10 (vigor 1900-01-01). Final list within 10 working days of the selection; homologation by the GRAL director within 5 days; then published and sent to those not apt. -/
def penalFinalList : Period × Period := (⟨10, true⟩, ⟨5, false⟩)

/-- Source: Portaria 68-B/2008 [anexo] art. 11 (vigor 1900-01-01). Appeal against homologation to the Minister of Justice within 10 days, with suspensive effect. -/
def penalAppeal : Period × Bool := (⟨10, false⟩, true)

/-- Source: Portaria 282/2010 [anexo3] art. 6 (vigor 1900-01-01). Labour mediators: verification within 10 days (extendable once by 10 by reasoned order of the GRAL director); hearing of the excluded 10 days; jury decides in 5 days; reclamation against exclusion in 15 days. Returns the latest day of each step from the close of applications (calendar days). -/
def labourAdmissionSchedule (close : Nat) (extended : Bool) : Nat × Nat × Nat × Nat :=
  let v := close + 10 + (if extended then 10 else 0)
  let hearing := v + 10
  let jury := hearing + 5
  (v, hearing, jury, jury + 15)

theorem labourAdmission_max (c : Nat) (e : Bool) : (labourAdmissionSchedule c e).2.2.2 ≤ c + 50 := by
  cases e <;> simp [labourAdmissionSchedule] <;> omega

/-- Source: Portaria 282/2010 [anexo3] art. 8 (vigor 1900-01-01). Curricular assessment within 10 days of the definitive list, scored 0-20; approved iff at least 10 valores (hundredths). -/
def labourApproved (curricularX100 : Nat) : Bool := decide (1000 ≤ curricularX100 ∧ curricularX100 ≤ 2000)

theorem pass_marks_differ :
    penalApt ⟨975, none, 0⟩ = true ∧ labourApproved 975 = false := by decide

/-- Source: Portaria 282/2010 [anexo3] art. 10 (vigor 1900-01-01). Final decision: proposal within 10 days, hearing 10 days, final list within 10 days, hearing on geographic lists 10 days, submission for homologation within 5 days; homologation open to hierarchical appeal. -/
def labourFinalDecisionDays : List Nat := [10, 10, 10, 10, 5]

/-- Source: Portaria 282/2010 [anexo3] art. 11 (vigor 1900-01-01). Homologated lists are valid for one year, or until the date set by an extension order of the GRAL director. -/
def labourListValid (homologated d : Date) (extendedUntil : Option Date) : Bool :=
  decide (homologated ≤ d) && decide (d < extendedUntil.getD (addYears homologated 1))

/-! ## Portaria 112-A/2011 -/

/-- Qualification of the presiding arbitrator (ordered). -/
inductive Qual | none | masterTax | doctorTax
  deriving DecidableEq, Repr

def Qual.rank : Qual → Nat | .none => 0 | .masterTax => 1 | .doctorTax => 2

/-- Source: Portaria 112-A/2011 [corpo] art. 3 n.º 1 (vigor 1900-01-01). The tax administration is bound only for disputes not above 10 000 000 €. -/
def arbitrationBinding (valueCents : Nat) : Bool := decide (valueCents ≤ 1000000000)

/-- Source: Portaria 112-A/2011 [corpo] art. 3 n.º 2-3 (vigor 1900-01-01). From 500 000 € the presiding arbitrator must be a former tax judge or master in tax law; from 1 000 000 € a former tax judge or doctor; if none can be found the CAAD Ethics Council president designates. -/
def presidentQualified (valueCents : Nat) (formerTaxJudge : Bool) (q : Qual)
    (designatedByCAADForImpossibility : Bool) : Bool :=
  designatedByCAADForImpossibility || formerTaxJudge ||
    (if 100000000 ≤ valueCents then q.rank ≥ 2
     else if 50000000 ≤ valueCents then q.rank ≥ 1 else true)

/-- The requirement only tightens as the value rises. -/
theorem president_requirement_monotone (v v' : Nat) (j : Bool) (q : Qual) (c : Bool) (h : v ≤ v')
    (hq : presidentQualified v' j q c = true) : presidentQualified v j q c = true := by
  cases q <;> cases j <;> cases c <;> simp [presidentQualified, Qual.rank] at * <;> omega

/-! ## Portaria 11/2012 -/

/-- Source: Portaria 11/2012 [anexo] art. 1 n.º 3 (vigor 2024-01-31). Second-level units created directly (a) to l)). -/
def createdSecondLevel : Nat := 12

/-- Source: Portaria 11/2012 [anexo] art. 1 n.º 4-5, 7 (vigor 2024-01-31). At most 18 second-level units at any time (including those of n.º 3), up to 4 multidisciplinary teams, up to 60 local service points. -/
def ipdjStructureOk (secondLevel teams servicePoints : Nat) : Bool :=
  decide (secondLevel ≤ 18) && decide (teams ≤ 4) && decide (servicePoints ≤ 60)

/-- The board can add at most 6 second-level units beyond those of n.º 3 without abolishing any. -/
theorem room_for_six_more (k : Nat) :
    ipdjStructureOk (createdSecondLevel + k) 0 0 = true ↔ k ≤ 6 := by
  simp [ipdjStructureOk, createdSecondLevel]; omega

end Law.Acts.Varios.P2027
