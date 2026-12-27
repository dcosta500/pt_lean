import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 295/2003 (regime cambial) — batch 007

## Articles formalized
Context `corpo`: 3 (foreign-exchange operations), 4 (residents / non-residents), 5 (foreign
currency), 16, 17 (freedom of debt assumption / accounts), 19 n.º 1 and 2 (import/export of means of payment and
securities), 23 n.º 2 (record retention), 31, 32 (prescription), 33, 34, 35 (coima frames), 36 (accessory sanctions),
38 n.º 2 and 3 (seized values), 40 n.º 2 (defence period, witnesses), 41 (conciliatory settlement), 45 (transitional
deadline), 46 (entry into force).
Triaged: none (`results/triage/DL_295_2003_007.jsonl` is empty).

## Modelling choices and readings
* Money in cents (`Law.Cents`). Frames are closed intervals `[min, max]`.
* Periods in months/years ("um mês", "três meses", "cinco anos", "quatro anos") use `addMonths` (same day N months
  later, clamped to the last day of the month). A period "elapsed" (art. 31, 38 n.º 3) means the date is strictly after
  the end day; an act is on time if made on or before the end day. Periods in days (art. 45, 46) use `Date.addDays`.
  The statute does not say how periods are counted; this is a reading.
* Art. 4 n.º 2 a): «um período de tempo superior a 12 meses consecutivos» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): from the day after the one on which the 12 months end.
* Art. 4: n.º 2 f) residual clause «situações não abrangidas no número anterior» is read literally as "not covered by
  n.º 1". N.º 1 and n.º 2 a)–e) overlap (theorems `overlap_4_1b_4_2a`, `overlap_4_1e_4_2c`): a habitual resident
  working abroad non-occasionally for more than 12 consecutive months, and a Portuguese-seated company for its activity
  abroad. They are resolved by speciality: n.º 2 a)–e) prevail (`residenceStatus`). This is a reading, not a finding;
  the more specific condition of n.º 2 is plainly meant as the exception. The qualification "relativamente a" (scope)
  is modelled by a `Scope` input.
* Art. 41 n.º 2 «limite mínimo da moldura legal das coimas prevista nos artigos 34.º e 35.º» is read as the minimum of
  the frame applicable to the infraction and to the kind of agent. All those minimums are whole euros, so the 50% and
  75% bounds are exact in cents.
* Art. 46: "60 dias após a sua publicação" with publication 2003-11-21 (from the DB header) gives 2004-01-20 under
  `addDays`.

## Findings
None.

## Notes
* Art. 41 n.º 1 lists art. 34 and 35 only: the art. 33 offence (unauthorised exchange business) cannot be settled,
  consistent with art. 36 n.º 2 (forfeiture always applies to art. 33).
* Art. 36 n.º 2 contains a stray opening guillemet («com actividade ilícita) in the DB text; harmless.

## Left out
Art. 23 n.º 1 (reporting to Banco de Portugal per its notices: no decidable content here); art. 36 n.º 1 grounds
(gravity, guilt, economic situation) are judgment, only the catalogue and limits are encoded; art. 38 n.º 1 (seizure
grounds, judgment); art. 40 n.º 1 (content of the accusation, competence); art. 41 n.º 1 a) exchange rate choice;
art. 19 n.º 3, 4 (revoked).
-/

namespace Law.Acts.DL_295_2003.P007

open Law

/-! ## Calendar helpers -/

/-- Same day `n` months later; if that day does not exist, the last day of that month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.m - 1 + n
  let y := t.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `n` years later, as `12 * n` months. -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-! ## Art. 3 — Foreign-exchange operations -/

/-- Currency or unit in which an operation or account is expressed. -/
inductive Denom where
  | euro
  | foreign
  | gold
  | unitOfAccount  -- unidades de conta utilizadas em pagamentos ou compensações internacionais
  deriving DecidableEq, Repr

/-- Kinds of operation relevant to art. 3. -/
inductive Operation where
  | buySellForeignCurrency
  /-- transfer to/from abroad, its denomination, and whether it settles economic/financial operations abroad -/
  | transferAbroad (d : Denom) (settlesExternalOps : Bool)
  /-- account opened/moved; `inPT` = in national territory in an authorised institution's books -/
  | account (holderResident : Bool) (inPT : Bool) (d : Denom)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 295/2003 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Operations that are foreign-exchange operations:
purchase/sale of foreign currency, and transfers abroad in foreign currency settling external operations. -/
def isFxOperation : Operation → Bool
  | .buySellForeignCurrency => true
  | .transferAbroad d s => d == .foreign && s
  | _ => false

/-- Source: DL 295/2003 [corpo] art. 3 n.º 2 (vigor 1900-01-01). Operations equated to foreign-exchange operations:
accounts in PT of non-residents (a), accounts in PT of residents in foreign currency or units of account (b), and
accounts abroad of residents (c). -/
def isEquatedFxOperation : Operation → Bool
  | .account false true _ => true
  | .account true true d => d == .foreign || d == .unitOfAccount
  | .account true false _ => true
  | _ => false

/-! ## Art. 4 — Residents and non-residents -/

/-- Facts about a natural person relevant to art. 4. -/
structure NaturalFacts where
  habitualResidencePT : Bool
  /-- away abroad for study or health reasons -/
  abroadStudyOrHealth : Bool
  /-- develops activity abroad in a non-occasional way (frontier/seasonal workers, crews, ...) -/
  nonOccasionalActivityAbroad : Bool
  /-- abroad for that activity without a break since this day; `none`: not abroad -/
  abroadSince : Option Date
  /-- hired by a foreign embassy/consulate/military establishment in PT or an international organisation in PT -/
  hiredByForeignMissionInPT : Bool
  /-- Portuguese national: diplomatic/military staff at PT missions abroad or public service for the PT State abroad -/
  ptPublicServiceAbroad : Bool
  /-- foreign national: diplomatic/military staff at foreign missions in PT or public service for a foreign State in PT -/
  foreignPublicServiceInPT : Bool
  /-- the day the stay abroad ended, or the current day -/
  today : Date

/-- The persons and entities art. 4 classifies. -/
inductive Entity where
  | natural (f : NaturalFacts)
  /-- private-law legal person: seat in PT?, main activity abroad?, months holding PT buildings/land -/
  | privateLegal (seatPT : Bool) (mainActivityAbroad : Bool) (monthsHoldingPTRealEstate : Nat)
  /-- branch/agency/stable representation: located in PT?, parent is resident (seat in PT or resident entity)? -/
  | branch (locatedPT : Bool) (parentResident : Bool)
  /-- PT public-law legal person, autonomous public fund, PT diplomatic/military/other establishment abroad -/
  | ptPublic
  /-- international organisation with seat or representation in PT -/
  | intlOrgInPT
  /-- any other person or entity -/
  | other

/-- What the classification is "relative to" (art. 4 n.º 1 b), e), n.º 2 c)). -/
inductive Scope where
  | general
  /-- transactions on the PT buildings/land held (n.º 1 e)) -/
  | ptRealEstateTransactions
  /-- the activity carried out abroad (n.º 1 b), n.º 2 c)) -/
  | activityAbroad
  deriving DecidableEq, Repr

/-- Source: DL 295/2003 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Listed residents, alíneas a) to g). -/
def listedResident (e : Entity) (s : Scope) : Bool :=
  match e with
  | .natural f =>
      (f.habitualResidencePT && (s != .activityAbroad || f.abroadStudyOrHealth))                -- a)
      || (f.habitualResidencePT && f.nonOccasionalActivityAbroad && s == .activityAbroad)        -- b)
      || (f.habitualResidencePT && f.hiredByForeignMissionInPT)                                  -- c)
      || f.ptPublicServiceAbroad                                                                -- d)
  | .privateLegal seatPT _ months =>
      seatPT || (!seatPT && 12 ≤ months && s == .ptRealEstateTransactions)                      -- e)
  | .branch locatedPT _ => locatedPT                                                            -- f)
  | .ptPublic => true                                                                           -- g)
  | _ => false

/-- Source: DL 295/2003 [corpo] art. 4 n.º 2 a)-e) (vigor 1900-01-01). Specifically listed non-residents. -/
def listedNonResident (e : Entity) (s : Scope) : Bool :=
  match e with
  | .natural f =>
      (f.habitualResidencePT && f.nonOccasionalActivityAbroad &&                               -- a)
        f.abroadSince.any (fun d => decide (Law.Prazos.addMonths d 12 < f.today)))
      || f.foreignPublicServiceInPT                                                             -- b)
  | .privateLegal seatPT mainAbroad _ => seatPT && mainAbroad && s == .activityAbroad           -- c)
  | .branch locatedPT parentResident => !locatedPT && parentResident                            -- d)
  | .intlOrgInPT => true                                                                        -- e)
  | _ => false

/-- Source: DL 295/2003 [corpo] art. 4 n.º 1, n.º 2 (vigor 1900-01-01). Residence status: n.º 2 a)-e) prevail (reading:
speciality); otherwise resident iff listed in n.º 1; everything else is non-resident by n.º 2 f). `true` = resident. -/
def residenceStatus (e : Entity) (s : Scope) : Bool :=
  if listedNonResident e s then false else listedResident e s

/-- Abroad since 10 January 2025: not resident for that activity from 11 January 2026 on. -/
example : [10, 11].map (fun d => residenceStatus (.natural
    ⟨true, false, true, some ⟨2025, 1, 10⟩, false, false, false, ⟨2026, 1, d⟩⟩) .activityAbroad) =
    [true, false] := by
  decide

/-- A habitual resident working abroad non-occasionally for more than 12 months is listed both as
resident (n.º 1 b)) and as non-resident (n.º 2 a)) for that activity. -/
theorem overlap_4_1b_4_2a :
    let f : NaturalFacts :=
      ⟨true, false, true, some ⟨2025, 1, 10⟩, false, false, false, ⟨2026, 1, 11⟩⟩
    listedResident (.natural f) .activityAbroad = true ∧
    listedNonResident (.natural f) .activityAbroad = true ∧
    residenceStatus (.natural f) .activityAbroad = false := by decide

/-- A company seated in PT with its main activity abroad is resident by n.º 1 e) and non-resident by n.º 2 c) for
that activity; for its other dealings it stays resident. -/
theorem overlap_4_1e_4_2c :
    listedResident (.privateLegal true true 0) .activityAbroad = true ∧
    listedNonResident (.privateLegal true true 0) .activityAbroad = true ∧
    residenceStatus (.privateLegal true true 0) .activityAbroad = false ∧
    residenceStatus (.privateLegal true true 0) .general = true := by decide

/-- A foreign-seated company holding PT real estate for at least one year is resident only for transactions on it. -/
theorem foreign_company_realestate (m : Nat) (h : 12 ≤ m) :
    residenceStatus (.privateLegal false false m) .ptRealEstateTransactions = true ∧
    residenceStatus (.privateLegal false false m) .general = false := by
  simp [residenceStatus, listedNonResident, listedResident]
  omega

/-- Source: DL 295/2003 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Residence is presumed habitual once one year has
passed since it began; earlier habituality may be proved. -/
def residenceHabitual (start today : Date) (provedEarlier : Bool) : Bool :=
  provedEarlier || decide (addYears start 1 ≤ today)

/-- Source: DL 295/2003 [corpo] art. 4 n.º 4 (vigor 1900-01-01). After a change of resident/non-resident status,
previously acquired assets and rights follow the new status (`true` = resident). -/
def assetsStatusAfterChange (_oldStatus newStatus : Bool) : Bool := newStatus

/-! ## Art. 5 — Foreign currency -/

/-- Items art. 5 classifies. `nonEuro` = expressed in / legal tender of a country outside the euro area. -/
inductive MoneyItem where
  | notesOrCoins (legalTenderNonEuro : Bool)
  | eMoney (denominatedNonEuro : Bool)
  /-- net, due credit from an account in an institution authorised to take deposits -/
  | accountCredit (authorisedDepositInstitution : Bool) (net : Bool) (due : Bool) (d : Denom) (nonEuro : Bool)
  /-- credit instrument used to make payments -/
  | paymentInstrument (d : Denom) (nonEuro : Bool)
  | other

/-- Source: DL 295/2003 [corpo] art. 5 n.º 1, n.º 2 (vigor 1900-01-01). Foreign currency: non-euro notes/coins and
e-money (n.º 1); net due account credits and payment instruments in non-euro currency or units of account (n.º 2). -/
def isForeignCurrency : MoneyItem → Bool
  | .notesOrCoins b => b
  | .eMoney b => b
  | .accountCredit inst net due d nonEuro =>
      inst && net && due && ((d == .foreign && nonEuro) || d == .unitOfAccount)
  | .paymentInstrument d nonEuro => (d == .foreign && nonEuro) || d == .unitOfAccount
  | .other => false

/-! ## Art. 16, 17 — Freedoms -/

/-- Source: DL 295/2003 [corpo] art. 16 (vigor 1900-01-01). Residents may, among themselves, assume debts or assign
credits in foreign currency or units of account (`denominations euro/gold` are outside the article). -/
def debtAssumptionPermitted (partyAResident partyBResident : Bool) (d : Denom) : Bool :=
  partyAResident && partyBResident && (d == .foreign || d == .unitOfAccount)

/-- Source: DL 295/2003 [corpo] art. 17 (vigor 1900-01-01). Free opening/movement of accounts in PT in authorised
institutions: residents in foreign currency, gold or units of account (a); non-residents in euros, foreign currency,
gold or units of account (b). -/
def accountFree (holderResident : Bool) (d : Denom) : Bool :=
  if holderResident then d == .foreign || d == .gold || d == .unitOfAccount
  else true

/-- Every account in national territory that art. 3 n.º 2 a), b) equates to a foreign-exchange operation is free under
art. 17. -/
theorem equated_domestic_accounts_free (r : Bool) (d : Denom) :
    isEquatedFxOperation (.account r true d) = true → accountFree r d = true := by
  cases r <;> cases d <;> decide

/-! ## Art. 19 — Import, export and re-export -/

/-- Source: DL 295/2003 [corpo] art. 19 n.º 1 (vigor 2007-06-15). Free import/export/re-export of notes and coins in
circulation with legal tender in the issuing country, of other means of payment in those currencies or units of
account, and of notes/coins out of circulation while the issuing central bank's liability is not extinguished. -/
def cashMovementFree (inCirculation legalTenderInIssuer otherMeansOfPayment centralBankLiabilityExtinct : Bool) :
    Bool :=
  (inCirculation && legalTenderInIssuer) || otherMeansOfPayment ||
  (!inCirculation && !centralBankLiabilityExtinct)

/-- Source: DL 295/2003 [corpo] art. 19 n.º 2 (vigor 2007-06-15). Free import/export/re-export of certificated
securities (valores mobiliários titulados) and analogous titles, subject to securities-market legislation. -/
def securitiesMovementFree (certificatedOrAnalogous marketLawAllows : Bool) : Bool :=
  certificatedOrAnalogous && marketLawAllows

/-! ## Art. 23 — Record retention -/

/-- Source: DL 295/2003 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Records of operations are kept for five years from
the operation, or longer if another law fixes a longer period (in years). -/
def retentionEnd (operation : Date) (otherLawYears : Option Nat) : Date :=
  addYears operation (max 5 (otherLawYears.getD 0))

/-! ## Art. 31, 32 — Prescription -/

/-- Source: DL 295/2003 [corpo] art. 31 (vigor 1900-01-01). The procedure is extinguished by prescription once five
years have elapsed since the offence. -/
def procedurePrescribed (offence today : Date) : Bool := decide (addYears offence 5 < today)

/-- Source: DL 295/2003 [corpo] art. 32 (vigor 1900-01-01). Coimas and accessory sanctions prescribe five years after
the final conviction. -/
def sanctionPrescribed (finalConviction today : Date) : Bool := decide (addYears finalConviction 5 < today)

/-! ## Art. 33–35 — Coima frames -/

inductive Agent where
  | legalPerson  -- pessoa colectiva ou equiparada
  | natural
  deriving DecidableEq, Repr

structure Frame where
  min : Cents
  max : Cents

def Frame.contains (f : Frame) (x : Cents) : Bool := decide (f.min ≤ x ∧ x ≤ f.max)

/-- Source: DL 295/2003 [corpo] art. 33 (vigor 1900-01-01). Unauthorised habitual, for-profit foreign-exchange
operations: €5 000–€1 250 000 (legal person) or €2 500–€625 000 (natural person). -/
def frame33 : Agent → Frame
  | .legalPerson => ⟨500000, 125000000⟩
  | .natural => ⟨250000, 62500000⟩

/-- Source: DL 295/2003 [corpo] art. 33 (vigor 1900-01-01). The offence requires lack of authorisation, habituality
and profit intent. -/
def offence33 (authorised habitual profitIntent : Bool) : Bool := !authorised && habitual && profitIntent

/-- Source: DL 295/2003 [corpo] art. 34 (vigor 1900-01-01). Operations in breach of art. 12, 13 or 21:
€2 500–€625 000 (legal person) or €1 000–€312 500 (natural person). -/
def frame34 : Agent → Frame
  | .legalPerson => ⟨250000, 62500000⟩
  | .natural => ⟨100000, 31250000⟩

/-- Source: DL 295/2003 [corpo] art. 35 (vigor 1900-01-01). Breach of information/document duties: €5 000–€25 000
(legal person) or €2 000–€10 000 (natural person), without prejudice to a more serious sanction. -/
def frame35 : Agent → Frame
  | .legalPerson => ⟨500000, 2500000⟩
  | .natural => ⟨200000, 1000000⟩

/-- Each frame is non-empty, and the natural-person frame of art. 33 and 34 is exactly half the legal-person frame. -/
theorem frames_wellformed (a : Agent) :
    (frame33 a).min ≤ (frame33 a).max ∧ (frame34 a).min ≤ (frame34 a).max ∧ (frame35 a).min ≤ (frame35 a).max ∧
    2 * (frame33 .natural).min = (frame33 .legalPerson).min ∧ 2 * (frame33 .natural).max = (frame33 .legalPerson).max ∧
    2 * (frame34 .natural).max = (frame34 .legalPerson).max := by
  cases a <;> decide

/-- The minimum for a natural person under art. 35 (information duty) is twice the art. 34 minimum (substantive
breach), although art. 34's maximum is much higher. -/
theorem info_min_above_substantive_min :
    (frame35 .natural).min = 2 * (frame34 .natural).min ∧
    (frame35 .legalPerson).min = 2 * (frame34 .legalPerson).min := by decide

/-! ## Art. 36 — Accessory sanctions -/

inductive Accessory where
  | forfeiture | publication | officeBan | fxInterdiction
  deriving DecidableEq, Repr

/-- Offence the sanction is attached to. -/
inductive Offence where
  | art33 | art34 | art35
  deriving DecidableEq, Repr

/-- Source: DL 295/2003 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Forfeiture to the State of goods used in or obtained
by the illicit activity is mandatory for the art. 33 offence. -/
def forfeitureMandatory (o : Offence) : Bool := o == .art33

/-- Source: DL 295/2003 [corpo] art. 36 n.º 3 (vigor 1900-01-01). The office ban (c)) and the interdiction (d)) last
from six months to three years from the final conviction. -/
def durationValid (s : Accessory) (months : Nat) : Bool :=
  match s with
  | .officeBan | .fxInterdiction => decide (6 ≤ months ∧ months ≤ 36)
  | _ => true

/-- Source: DL 295/2003 [corpo] art. 36 n.º 3 (vigor 1900-01-01). End of an office ban / interdiction. -/
def sanctionEnd (finalConviction : Date) (months : Nat) : Date := addMonths finalConviction months

/-- Source: DL 295/2003 [corpo] art. 36 n.º 1 d) (vigor 1900-01-01). Any suspension of the economic activity that
accompanies the interdiction may not exceed the interdiction period. -/
def suspensionValid (interdictionMonths suspensionMonths : Nat) : Bool :=
  decide (suspensionMonths ≤ interdictionMonths)

/-- Who the sanction is imposed on. -/
structure Target where
  /-- member of management/supervisory bodies, equivalent functions, or employee with direction/lead functions -/
  officerOfAuthorisedEntity : Bool
  /-- ordered, practised or collaborated in the acts constituting the entity's offence -/
  involved : Bool
  /-- entity authorised to carry on the foreign-exchange trade -/
  authorisedEntity : Bool

/-- Source: DL 295/2003 [corpo] art. 36 n.º 4, n.º 5 (vigor 1900-01-01). The office ban may target involved officers
of authorised entities (n.º 4); the interdiction may target non-authorised entities (n.º 5). -/
def accessoryTargetAllowed (s : Accessory) (t : Target) : Bool :=
  match s with
  | .officeBan => t.officerOfAuthorisedEntity && t.involved
  | .fxInterdiction => !t.authorisedEntity
  | _ => true

/-! ## Art. 38 — Seized values -/

/-- Source: DL 295/2003 [corpo] art. 38 n.º 3 (vigor 1900-01-01). Seized values are declared forfeit to the State when
the agent is unknown and four years have elapsed since the seizure, unless proved to belong to uninvolved third
parties. -/
def seizedForfeit (agentKnown : Bool) (seizure today : Date) (thirdPartyProved : Bool) : Bool :=
  !agentKnown && decide (addYears seizure 4 < today) && !thirdPartyProved

/-- Source: DL 295/2003 [corpo] art. 38 n.º 2 (vigor 1900-01-01). Seized values secure the coima and costs: the amount
applied is the lesser of the seized value and what is owed. -/
def seizedApplied (seized coima costs : Cents) : Cents := min seized (coima + costs)

/-! ## Art. 40 — Defence -/

/-- Source: DL 295/2003 [corpo] art. 40 n.º 2 (vigor 1900-01-01). The agent has one month from notification of the
accusation to defend, ask to be heard, or prove the art. 41 deposit. -/
def defenceDeadline (notification : Date) : Date := addMonths notification 1

/-- Source: DL 295/2003 [corpo] art. 40 n.º 2 a) (vigor 1900-01-01). At most five witnesses per infraction (list of
witnesses listed per infraction). -/
def witnessesValid (perInfraction : List Nat) : Bool := perInfraction.all (· ≤ 5)

/-! ## Art. 41 — Conciliatory settlement -/

/-- Source: DL 295/2003 [corpo] art. 41 n.º 2 (vigor 1900-01-01). Deposit between 50% and 75% of the minimum of the
applicable frame of art. 34 or 35 (`none` for art. 33, which is excluded). -/
def depositRange (o : Offence) (a : Agent) : Option (Cents × Cents) :=
  match o with
  | .art33 => none
  | .art34 => some ((frame34 a).min / 2, (frame34 a).min * 3 / 4)
  | .art35 => some ((frame35 a).min / 2, (frame35 a).min * 3 / 4)

/-- Source: DL 295/2003 [corpo] art. 41 n.º 1, n.º 3 (vigor 1900-01-01). The procedure is extinguished (no coima or
accessory sanction, costs still due) iff the offence is under art. 34 or 35, the deposit is within range and made
within the art. 40 n.º 2 period, and the applicable accessory obligations are met within three months of the
notification; otherwise the procedure continues. -/
def settlementExtinguishes (o : Offence) (a : Agent) (notification depositDate : Date) (deposit : Cents)
    (obligationsMetBy : Option Date) : Bool :=
  match depositRange o a with
  | none => false
  | some (lo, hi) =>
      decide (lo ≤ deposit ∧ deposit ≤ hi) && decide (depositDate ≤ defenceDeadline notification) &&
      (match obligationsMetBy with
       | some d => decide (d ≤ addMonths notification 3)
       | none => false)

/-- The settlement deposit is always strictly below the minimum coima it replaces, and the art. 33 offence can never
be settled. -/
theorem deposit_below_min (o : Offence) (a : Agent) (lo hi : Cents) (h : depositRange o a = some (lo, hi)) :
    0 < lo ∧ lo ≤ hi ∧ hi < (match o with | .art34 => (frame34 a).min | _ => (frame35 a).min) := by
  cases o <;> cases a <;> simp [depositRange] at h <;> obtain ⟨rfl, rfl⟩ := h <;> decide +revert

theorem art33_never_settled (a : Agent) (n d : Date) (x : Cents) (m : Option Date) :
    settlementExtinguishes .art33 a n d x m = false := rfl

/-- Source: DL 295/2003 [corpo] art. 41 n.º 4 (vigor 1900-01-01). Destination of the deposit: to the State once the
procedure is extinguished; otherwise it answers for any coima applied. `true` = reverts to the State. -/
def depositRevertsToState (extinguished : Bool) : Bool := extinguished

/-! ## Art. 45, 46 — Transitional and final -/

/-- Source: DL 295/2003 [corpo] art. 45 (vigor 1900-01-01). Non-financial entities previously authorised for manual
exchange must comply with art. 12 within 90 days of the publication of the notice referred to in art. 12 n.º 4. -/
def transitionalDeadline (noticePublication : Date) : Date := Date.addDays noticePublication 90

/-- Source: DL 295/2003 [corpo] art. 46 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce (publication : Date) : Date := Date.addDays publication 60

/-- With the DR publication date 2003-11-21, the decree-law enters into force on 2004-01-20. -/
theorem entry_into_force_2004 : entryIntoForce ⟨2003, 11, 21⟩ = ⟨2004, 1, 20⟩ := by decide

end Law.Acts.DL_295_2003.P007
