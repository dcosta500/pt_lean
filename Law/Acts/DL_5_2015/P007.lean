import Law.Common

/-!
# Decreto-Lei n.º 5/2015 (estatutos da CMVM) — batch 007

Articles formalized: `decreto` art. 4 (n.º 1, 2, 3, 4, 7, 8, 10, 12), art. 5; `anexo` (estatutos da CMVM) art. 11, 12
(c, d, m, p), 15, 16 (n.º 2, 3, 4), 18, 20, 21, 23, 25, 27, 36 (n.º 2, 4, 5, 6, 7). Nothing triaged.

## Modelling choices and readings
* Periods in days ("90 dias", "30 dias") are counted as calendar days from the trigger, with the deadline day itself
  included (`act ≤ trigger + n`). The statute does not say how they are counted; this is a reading.
* Periods in years/months: same day N years/months later, clamped to the last day of the month.
* The date of entry into force of DL 5/2015 is an input (not stated in the articles of this batch).
* Decreto art. 4 n.º 1–2: SNC is read as governing the annual accounts from the 2015 exercise onward; POCP is an
  alternative only for interim accounts during the 2015 exercise. Years before 2015 are outside the rule (`none`).
* Anexo art. 15: the president's vote is `Option Bool` (`none` = not participating); no abstentions (n.º 5), so
  participants = yes + no. "Maioria ... incluindo obrigatoriamente o voto do presidente" (n.º 3) is read together with
  the casting vote (n.º 4): a reserved matter passes iff it passes as an ordinary matter and the president voted yes.
  `reserved_iff_ordinary_and_president` shows the two rules differ only when a majority is in favour and the
  president votes against. Consequence (note, not a finding): a reserved matter can never pass in the president's
  absence (`reserved_needs_president`); the estatutos of this batch provide no substitute.
* Anexo art. 16 n.º 4: "compensação equivalente a 1/2 do vencimento mensal" is read as a monthly payment of half the
  monthly salary during the two-year period (24 payments).
* Anexo art. 20 n.º 4: monthly pay = 1/4 of the corresponding CA salary, truncated to the cent (the statute does not
  round); paid 12 times a year.
* Anexo art. 23 n.º 5: "pelo menos dois terços das pessoas referidas nos n.os 1 e 2". N.º 1 refers to 16 persons (the
  president plus 15 seats, al. j revoked). N.º 2 says "até cinco", so the denominator is ambiguous: reading A counts the
  personalities actually designated, reading B the maximum five. `constituted_readings_differ` gives a case where they
  differ (11 of the n.º 1 persons, no personality). Recorded as a note: the text fixes no number for n.º 2.
* Anexo art. 27: "metade das pessoas que o constituem" is the number of members designated (input). Simple majority =
  more yes than no votes (abstentions are not excluded in this article).
* Anexo art. 36 n.º 6: the remuneration to be returned is given as yearly net amounts already updated by the CPI
  coefficient (most recent year first); the cap "até ao máximo de três anos" keeps the three most recent years.
* Anexo art. 12 d) with art. 21 n.º 1 c) and n.º 3: the CF has 30 days for its opinion on the accounts, which must reach
  the minister with that opinion by 31 March; `accounts_late_receipt` shows that documents sent to the CF on 2 March
  2026 allow a lawful opinion after 31 March. This is a scheduling consequence, not an inconsistency.

## Notes
* Anexo art. 18 n.º 1 b) speaks of "termo da comissão de serviço" for board members, who are appointed for a mandate;
  harmless drafting (the alternative "ou do período para o qual foram designados" covers them).
* Staff (art. 36 n.º 4 a) may trade money-market and PPR-educação products without authorization; board members
  (art. 16 n.º 2 d) may not (`staff_broader_exemption`). A policy difference, not a finding.
* Art. 16 n.º 4 grants a compensation for the two-year cooling-off; art. 36 n.º 6 imposes the same cooling-off on
  directors without one, but with a repayment sanction. Policy difference.

## Findings
None.

## Left out
Decreto art. 4 n.º 5, 6, 9, 11, 13 (preservation of status, reference to Lei 67/2013 and the lei-quadro); anexo art. 12
other alíneas (pure competences); art. 16 n.º 1, 5–8; art. 21 n.º 1–2 (competences, encoded only through n.º 3);
art. 36 n.º 1, 3, 8–13 (competence, internal-regulation content, recruitment principles left to judgment).
-/

namespace Law.Acts.DL_5_2015.P007

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later, clamped to the last day of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Same day `n` months later (months 1–12), clamped to the last day of the month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let idx := (t.m - 1) + n
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `act` is on time for `deadline` (the deadline day counts). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-! ## Decreto art. 4 — transitional provisions -/

inductive Framework | snc | pocp
  deriving DecidableEq, Repr

inductive AccountsKind | annual | interim
  deriving DecidableEq, Repr

/-- Source: DL 5/2015 [decreto] art. 4 n.º 1 (vigor 1900-01-01). SNC applies to the annual accounts of the exercise
begun on 1 January 2015 (read: and later). Source: DL 5/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Interim
accounts during that exercise may follow the POCP. `none`: exercise outside the rule. -/
def frameworkAllowed (exerciseYear : Nat) (kind : AccountsKind) (fw : Framework) : Option Bool :=
  if exerciseYear < 2015 then none
  else match kind with
    | .annual => some (fw == .snc)
    | .interim => some (fw == .snc || exerciseYear == 2015)

/-- POCP is allowed only for interim accounts of the 2015 exercise. -/
theorem pocp_only_interim_2015 (y : Nat) (k : AccountsKind) :
    frameworkAllowed y k .pocp = some true ↔ (y = 2015 ∧ k = .interim) := by
  unfold frameworkAllowed
  cases k <;> by_cases h : y < 2015 <;> simp [h] <;> omega

/-- Source: DL 5/2015 [decreto] art. 4 n.º 3 (vigor 1900-01-01). A complaint submitted to the CMVM and still unresolved
when the regulation of art. 6 n.º 9 of the estatutos enters into force follows the new resolution regime. -/
def complaintUnderNewRegime (submitted resolved : Option Date) (regulationInForce : Date) : Bool :=
  match submitted with
  | none => false
  | some s => decide (s ≤ regulationInForce) &&
      (match resolved with
       | none => true
       | some r => decide (regulationInForce ≤ r))

/-- Source: DL 5/2015 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Mandates of the conselho diretivo in office keep their
original end date and cannot be renewed. Returns (end date, renewable). -/
def transitionalMandate (originalEnd : Date) : Date × Bool := (originalEnd, false)

/-- Source: DL 5/2015 [decreto] art. 4 n.º 7 (vigor 1900-01-01) and n.º 8. Workers with a public employment relation
must opt within 90 days, unless they serve under mobility, cedência, comissão de serviço or another limited-duration
modality. -/
def mustOpt (publicEmployment limitedDurationModality : Bool) : Bool :=
  publicEmployment && !limitedDurationModality

/-- Source: DL 5/2015 [decreto] art. 4 n.º 7 (vigor 1900-01-01). Deadline for the option: 90 days from entry into
force. -/
def optionDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

inductive WorkerRegime | publicEmployment | individualContract
  deriving DecidableEq, Repr

/-- Source: DL 5/2015 [decreto] art. 4 n.º 10 (vigor 1900-01-01). Whichever bond is kept under n.º 7, the development
and discipline of the contract follows the regime of the other CMVM workers. Returns (bond, contract follows the
general CMVM regime). -/
def regimeAfterOption (choice : WorkerRegime) : WorkerRegime × Bool := (choice, true)

/-- Source: DL 5/2015 [decreto] art. 4 n.º 12 (vigor 1900-01-01). The fees in force at entry into force remain due
until the portaria of art. 31 of the estatutos enters into force. -/
def oldFeesDue (d : Date) (portariaInForce : Option Date) : Bool :=
  match portariaInForce with
  | none => true
  | some p => decide (d < p)

/-! ## Decreto art. 5 — regulations -/

inductive RegulationItem | complaints | fees | internalRegulation
  deriving DecidableEq, Repr

/-- Source: DL 5/2015 [decreto] art. 5 (vigor 1900-01-01). The CMVM approves the regulation of each item (complaints,
art. 31 fees, internal regulation) within 90 days of entry into force. -/
def regulationTimely (entryIntoForce : Date) (_item : RegulationItem) (approvedOn : Date) : Bool :=
  onTime (entryIntoForce.addDays 90) approvedOn

/-! ## Anexo art. 11 / art. 20 n.º 3 / art. 25 — mandates -/

/-- Source: DL 5/2015 [anexo] art. 11 (vigor 1900-01-01). Board mandate: six years, not renewable. Returns the end
date. -/
def boardMandateEnd (start : Date) : Date := addYears start 6

/-- Source: DL 5/2015 [anexo] art. 11 (vigor 1900-01-01). Non-renewal: a person who already held a board mandate cannot
be appointed for another. -/
def boardReappointmentAllowed (heldMandateBefore : Bool) : Bool := !heldMandateBefore

/-- Source: DL 5/2015 [anexo] art. 20 n.º 3 (vigor 2016-01-01). CF mandate: four years, not renewable. -/
def cfMandateEnd (start : Date) : Date := addYears start 4

/-- Source: DL 5/2015 [anexo] art. 25 (vigor 1900-01-01). Advisory-council mandate: four years; the member may be
replaced before its end, only by the entity that designated it. -/
def ccSubstitutionAllowed (start substitutionDate : Date) (byDesignatingEntity : Bool) : Bool :=
  byDesignatingEntity && decide (substitutionDate < addYears start 4)

/-- The board mandate is longer than the CF mandate (for a valid start day). -/
theorem cf_mandate_ends_first (t : Date) (hd : t.d ≤ 28) : cfMandateEnd t < boardMandateEnd t := by
  show (cfMandateEnd t).key < (boardMandateEnd t).key
  simp only [Date.key, cfMandateEnd, boardMandateEnd, addYears]
  omega

/-! ## Anexo art. 12 — reporting deadlines and prior authorizations -/

/-- Source: DL 5/2015 [anexo] art. 12 c) (vigor 1900-01-01). Activity report for exercise `y` presented to the
finance minister by 30 June of each year (read: of year `y + 1`). -/
def activityReportDeadline (exerciseYear : Nat) : Date := ⟨exerciseYear + 1, 6, 30⟩

/-- Source: DL 5/2015 [anexo] art. 12 d) (vigor 1900-01-01). Report and accounts of exercise `y`, with the CF
opinion, submitted for approval by 31 March of the following year. -/
def accountsDeadline (exerciseYear : Nat) : Date := ⟨exerciseYear + 1, 3, 31⟩

/-- Source: DL 5/2015 [anexo] art. 12 d) (vigor 1900-01-01). The submission complies only if on time and accompanied by
the CF opinion. -/
def accountsSubmissionOk (exerciseYear : Nat) (submittedOn : Date) (withCfOpinion : Bool) : Bool :=
  withCfOpinion && onTime (accountsDeadline exerciseYear) submittedOn

inductive BoardAct | movableAcquisition | immovableAcquisition | immovableLease | donationAcceptance | other
  deriving DecidableEq, Repr

/-- Source: DL 5/2015 [anexo] art. 12 m) (vigor 1900-01-01) and p). Acquisition, alienation or financial lease of
immovables, and acceptance of donations, inheritances or legacies, need prior authorization of the finance minister;
the other listed acts (al. l) do not. -/
def needsMinisterAuthorization : BoardAct → Bool
  | .immovableAcquisition | .donationAcceptance => true
  | _ => false

/-! ## Anexo art. 15 — board meetings and votes -/

/-- A board vote. `presidentVote = none`: president not participating. Other members' votes counted apart; no
abstentions (n.º 5). -/
structure BoardVote where
  members : Nat
  othersYes : Nat
  othersNo : Nat
  presidentVote : Option Bool

def BoardVote.yes (v : BoardVote) : Nat := v.othersYes + (if v.presidentVote = some true then 1 else 0)
def BoardVote.no (v : BoardVote) : Nat := v.othersNo + (if v.presidentVote = some false then 1 else 0)

/-- Source: DL 5/2015 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Ordinary meetings at least once a week. -/
def weeklyMeetingOk (ordinaryMeetingsInWeek : Nat) : Bool := 1 ≤ ordinaryMeetingsInWeek

/-- Source: DL 5/2015 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Quorum: participation of a majority of the members. -/
def boardQuorum (v : BoardVote) : Bool := decide (v.members < 2 * (v.yes + v.no))

/-- Source: DL 5/2015 [anexo] art. 15 n.º 3 (vigor 1900-01-01) and n.º 4. Ordinary matter: majority of the votes of
participants; in a tie the president's casting vote decides. -/
def ordinaryPasses (v : BoardVote) : Bool :=
  boardQuorum v && (decide (v.no < v.yes) || (decide (v.yes = v.no) && v.presidentVote == some true))

/-- Source: DL 5/2015 [anexo] art. 15 n.º 3 a)-e) (vigor 1900-01-01). Reserved matters (regulations, recommendations,
draft laws, art. 12 a/b/c/l, markets and systems): the majority must include the president's vote. -/
def reservedPasses (v : BoardVote) : Bool :=
  boardQuorum v && decide (v.no < v.yes ∨ v.yes = v.no) && v.presidentVote == some true

/-- The reserved rule is the ordinary rule plus the president's yes. -/
theorem reserved_iff_ordinary_and_president (v : BoardVote) :
    reservedPasses v = (ordinaryPasses v && v.presidentVote == some true) := by
  unfold reservedPasses ordinaryPasses
  cases boardQuorum v <;> cases h : v.presidentVote <;> simp
  · rename_i b; cases b <;> simp

/-- A reserved matter never passes without the president's participation. -/
theorem reserved_needs_president (v : BoardVote) (h : v.presidentVote = none) : reservedPasses v = false := by
  simp [reservedPasses, h]

/-- The only difference: a majority in favour with the president voting against. -/
theorem president_veto_reserved :
    let v : BoardVote := ⟨5, 4, 0, some false⟩
    ordinaryPasses v = true ∧ reservedPasses v = false := by decide

/-- With the president in favour, a tie passes even a reserved matter (casting vote). -/
theorem tie_passes_with_president :
    let v : BoardVote := ⟨4, 1, 2, some true⟩
    reservedPasses v = true := by decide

/-! ## Anexo art. 16 — board members' status -/

/-- Source: DL 5/2015 [anexo] art. 16 n.º 2 a) (vigor 2022-01-30). Exclusivity: teaching or research is the only
allowed other activity, and only if unpaid and communicated in advance to the board. -/
def boardOtherActivityAllowed (teachingOrResearch paid communicatedInAdvance : Bool) : Bool :=
  teachingOrResearch && !paid && communicatedInAdvance

inductive InstrumentObject | publicFunds | ppr | ppre | moneyMarket | other
  deriving DecidableEq, Repr

/-- Source: DL 5/2015 [anexo] art. 16 n.º 2 d) (vigor 2022-01-30). Board members may trade financial instruments only
in public funds, PPR, or when exercising rights inherent in instruments previously acquired. -/
def boardTradeAllowed (obj : InstrumentObject) (exercisingInherentRights : Bool) : Bool :=
  obj == .publicFunds || obj == .ppr || exercisingInherentRights

/-- Source: DL 5/2015 [anexo] art. 16 n.º 3 (vigor 2022-01-30). Instruments held at appointment: sold before taking
office, or declared in writing; once declared, sale only with the minister's authorization. -/
def heldInstrumentsCompliant (soldBeforeOffice declaredInWriting : Bool) : Bool :=
  soldBeforeOffice || declaredInWriting

/-- Source: DL 5/2015 [anexo] art. 16 n.º 3 (vigor 2022-01-30). Sale of declared instruments during office. -/
def declaredSaleAllowed (ministerAuthorized : Bool) : Bool := ministerAuthorized

/-- Source: DL 5/2015 [anexo] art. 16 n.º 4 (vigor 2022-01-30). Two-year cooling-off after the mandate ends: no bond
with supervised entities before `cessation + 2 years`. -/
def boardBondProhibited (cessation bondDate : Date) : Bool := decide (bondDate < addYears cessation 2)

/-- Source: DL 5/2015 [anexo] art. 16 n.º 4 (vigor 2022-01-30). Monthly compensation during the cooling-off: half the
monthly salary (truncated to the cent); 24 payments. -/
def coolingOffMonthly (monthlySalary : Cents) : Cents := monthlySalary / 2

def coolingOffTotal (monthlySalary : Cents) : Cents := 24 * coolingOffMonthly monthlySalary

/-- The total compensation never exceeds twelve monthly salaries. -/
theorem coolingOff_le_twelve (s : Cents) : coolingOffTotal s ≤ 12 * s := by
  unfold coolingOffTotal coolingOffMonthly; unfold Cents at *; omega

/-! ## Anexo art. 18 — termination of mandates -/

inductive Cessation
  | expiry | incapacity | incompatibility | renunciation | conviction | imprisonment | dissolution | extinction
  | falseDeclarations
  deriving DecidableEq, Repr

/-- Source: DL 5/2015 [anexo] art. 18 n.º 1 d) (vigor 2022-01-30). Renunciation is effective only by written
declaration to the finance minister. -/
def renunciationValid (written toFinanceMinister : Bool) : Bool := written && toFinanceMinister

/-- Source: DL 5/2015 [anexo] art. 18 n.º 1 e) (vigor 2022-01-30). A conviction ends the mandate only if final, for an
intentional crime, and calling fitness into question. -/
def convictionEndsMandate (final intentional affectsFitness : Bool) : Bool := final && intentional && affectsFitness

/-- Source: DL 5/2015 [anexo] art. 18 n.º 3 (vigor 2022-01-30). Justified ground for dismissal: a serious fault found
in an inquiry by an entity independent of the Government, after the advisory council's opinion and hearing of the
parliamentary committee, consisting of one of a) to c). -/
def dismissalGround (independentInquiry ccOpinion parliamentHeard : Bool)
    (seriousBreachOfRules exclusivityOrSecrecyBreach planOrBudgetBreach : Bool) : Bool :=
  independentInquiry && ccOpinion && parliamentHeard &&
    (seriousBreachOfRules || exclusivityOrSecrecyBreach || planOrBudgetBreach)

/-- Source: DL 5/2015 [anexo] art. 18 n.º 2 (vigor 2022-01-30). Dissolution or dismissal only by a reasoned Council
of Ministers resolution on a justified ground. -/
def dismissalValid (councilOfMinistersResolution reasoned justifiedGround : Bool) : Bool :=
  councilOfMinistersResolution && reasoned && justifiedGround

/-- Source: DL 5/2015 [anexo] art. 18 n.º 4 (vigor 2022-01-30). After expiry or renunciation the member stays in office
until actually replaced; for the other causes the mandate ends at once. -/
def staysUntilReplaced : Cessation → Bool
  | .expiry | .renunciation => true
  | _ => false

/-- Source: DL 5/2015 [anexo] art. 18 n.º 5 (vigor 2022-01-30). Each member's mandate end is individual: computed from
that member's own start. -/
def memberMandateEnd (ownStart : Date) : Date := boardMandateEnd ownStart

/-! ## Anexo art. 20 — comissão de fiscalização -/

/-- Source: DL 5/2015 [anexo] art. 20 n.º 1 (vigor 2016-01-01) and n.º 2. A president and two vogais, all designated by
the finance minister; one vogal is a ROC (or ROC firm) registered with the CMVM. -/
def cfCompositionOk (hasPresident : Bool) (vogais rocVogais : Nat) (rocRegisteredWithCmvm byMinister : Bool) : Bool :=
  hasPresident && vogais == 2 && rocVogais == 1 && rocRegisteredWithCmvm && byMinister

/-- Source: DL 5/2015 [anexo] art. 20 n.º 4 (vigor 2016-01-01). Monthly pay: 1/4 of the monthly salary of the
corresponding CA member (president ↔ president, vogal ↔ vogal), truncated to the cent. -/
def cfMonthlyPay (caCounterpartMonthly : Cents) : Cents := caCounterpartMonthly / 4

/-- Source: DL 5/2015 [anexo] art. 20 n.º 4 (vigor 2016-01-01). Paid 12 times a year. -/
def cfAnnualPay (caCounterpartMonthly : Cents) : Cents := 12 * cfMonthlyPay caCounterpartMonthly

/-- A CF member earns in a year at most three monthly salaries of the CA counterpart. -/
theorem cfAnnual_le_three (s : Cents) : cfAnnualPay s ≤ 3 * s := by
  unfold cfAnnualPay cfMonthlyPay; unfold Cents at *; omega

/-- Source: DL 5/2015 [anexo] art. 20 n.º 5 (vigor 2016-01-01). CF members are bound by art. 16 n.º 2 b)-d) and n.º 3,
and may not keep any employment bond with the State. -/
def cfIncompatibilityFree (supervisedBond conflictingBond prohibitedTrade heldUndeclared stateEmployment : Bool) :
    Bool :=
  !supervisedBond && !conflictingBond && !prohibitedTrade && !heldUndeclared && !stateEmployment

/-! ## Anexo art. 21 — CF opinions -/

/-- Source: DL 5/2015 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Opinions of n.º 1 within 30 days of receipt of the
documents, save urgency (`none`: the 30-day rule does not bind). -/
def cfOpinionDeadline (received : Date) (urgent : Bool) : Option Date :=
  if urgent then none else some (received.addDays 30)

/-- Documents sent to the CF on 2 March 2026 allow a lawful opinion on 1 April, after the 31 March accounts deadline. -/
theorem accounts_late_receipt :
    cfOpinionDeadline ⟨2026, 3, 2⟩ false = some ⟨2026, 4, 1⟩ ∧ accountsDeadline 2025 < ⟨2026, 4, 1⟩ := by decide

/-- Sent on 1 March 2026, the CF deadline is exactly 31 March. -/
theorem accounts_receipt_march_first :
    cfOpinionDeadline ⟨2026, 3, 1⟩ false = some (accountsDeadline 2025) := by decide

/-! ## Anexo art. 23 / 27 — conselho consultivo -/

/-- Source: DL 5/2015 [anexo] art. 23 n.º 1 (vigor 2022-01-30). Seats per alínea a)–k) (al. j revoked = 0). -/
def ccSeats : List Nat := [1, 1, 1, 2, 1, 1, 2, 3, 2, 0, 1]

/-- The n.º 1 list holds 15 seats, i.e. 16 persons with the president. -/
theorem ccSeats_total : ccSeats.foldl (· + ·) 0 = 15 := by decide

/-- Source: DL 5/2015 [anexo] art. 23 n.º 2 (vigor 2022-01-30). Up to five independent personalities. -/
def ccPersonalitiesOk (k : Nat) : Bool := k ≤ 5

/-- Source: DL 5/2015 [anexo] art. 23 n.º 5 (vigor 2022-01-30). Constituted once at least 2/3 of the persons of
n.º 1 and 2 are designated. Reading A: n.º 2 counts the personalities actually designated. -/
def ccConstitutedA (designatedN1 designatedN2 : Nat) : Bool :=
  decide (2 * (16 + designatedN2) ≤ 3 * (designatedN1 + designatedN2))

/-- Source: DL 5/2015 [anexo] art. 23 n.º 5 (vigor 2022-01-30). Reading B: n.º 2 counts the maximum of five. -/
def ccConstitutedB (designatedN1 designatedN2 : Nat) : Bool :=
  decide (2 * (16 + 5) ≤ 3 * (designatedN1 + designatedN2))

theorem constituted_readings_differ : ccConstitutedA 11 0 = true ∧ ccConstitutedB 11 0 = false := by decide

/-- Reading B is never easier to satisfy than reading A (within the five-person cap). -/
theorem constitutedB_imp_A (a b : Nat) (hb : b ≤ 5) : ccConstitutedB a b = true → ccConstitutedA a b = true := by
  simp [ccConstitutedA, ccConstitutedB]; omega

/-- Source: DL 5/2015 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Ordinary meeting at least once a year; an extraordinary
one is due when requested by a quarter of the members. -/
def ccAnnualMeetingOk (ordinaryMeetingsInYear : Nat) : Bool := 1 ≤ ordinaryMeetingsInYear

def ccExtraordinaryRequestSuffices (members requesters : Nat) : Bool := decide (members ≤ 4 * requesters)

/-- Source: DL 5/2015 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Valid deliberation: at least half of the members take
part, and a simple majority of the votes cast is in favour. -/
def ccDeliberationPasses (members participants yes no : Nat) : Bool :=
  decide (members ≤ 2 * participants) && decide (no < yes) && decide (yes + no ≤ participants)

/-- The CC quorum (half) is weaker than the board's (majority): with an even number exactly half suffices. -/
theorem cc_half_quorum : ccDeliberationPasses 16 8 5 3 = true := by decide

/-! ## Anexo art. 36 — staff -/

/-- Source: DL 5/2015 [anexo] art. 36 n.º 2 (vigor 2022-01-30). Staff may not exercise a conflicting activity, except
higher-education teaching or research authorized by the board. -/
def staffOtherActivityAllowed (conflicting teachingOrResearch boardAuthorized : Bool) : Bool :=
  !conflicting || (teachingOrResearch && boardAuthorized)

/-- Source: DL 5/2015 [anexo] art. 36 n.º 5 (vigor 2022-01-30). Board authorization may be granted only if the market
is not affected, no confidential information is used and, for a sale, more than six months passed since acquisition. -/
def staffAuthorizationGrantable (affectsMarket usesConfidentialInfo : Bool) (sale : Option (Date × Date)) : Bool :=
  !affectsMarket && !usesConfidentialInfo &&
    (match sale with
     | none => true
     | some (acquired, sold) => decide (addMonths acquired 6 < sold))

/-- Source: DL 5/2015 [anexo] art. 36 n.º 4 (vigor 2022-01-30). Staff may trade or contract only in public funds, PPR,
PPR-educação or money-market products, or with written board authorization (granted under n.º 5). -/
def staffTradeAllowed (obj : InstrumentObject) (writtenAuthorization authorizationGrantable : Bool) : Bool :=
  obj != .other || (writtenAuthorization && authorizationGrantable)

/-- Staff may trade money-market products without authorization; board members may not trade them at all. -/
theorem staff_broader_exemption :
    staffTradeAllowed .moneyMarket false false = true ∧ boardTradeAllowed .moneyMarket false = false := by decide

/-- A sale exactly six months after acquisition cannot be authorized ("mais de seis meses"). -/
theorem six_months_exact_blocked :
    staffAuthorizationGrantable false false (some (⟨2025, 8, 31⟩, ⟨2026, 2, 28⟩)) = false := by decide

/-- Source: DL 5/2015 [anexo] art. 36 n.º 7 (vigor 2022-01-30). Excluded from the cooling-off: expiry of a fixed-term
contract, end of a comissão de serviço with return to the original post, or cessation on the CMVM's initiative. -/
def directorCoolingOffApplies (fixedTermExpiry returnToOrigin cmvmInitiative : Bool) : Bool :=
  !(fixedTermExpiry || returnToOrigin || cmvmInitiative)

/-- Source: DL 5/2015 [anexo] art. 36 n.º 6 (vigor 2022-01-30). A former director breaches the two-year ban by a bond
with a supervised entity before `cessation + 2 years`; the sanction is repayment of the net remuneration received,
capped at three years (yearly amounts already CPI-updated, most recent first). -/
def directorRepayment (applies : Bool) (cessation bondDate : Date) (yearlyNetUpdated : List Cents) : Cents :=
  if applies && decide (bondDate < addYears cessation 2) then ((yearlyNetUpdated.take 3).foldl (· + ·) 0) else 0

/-- The repayment never exceeds three years of remuneration, when each year is bounded by `m`. -/
theorem directorRepayment_le (a : Bool) (c b : Date) (y0 y1 y2 : Cents) (rest : List Cents) (m : Cents)
    (h0 : 0 ≤ y0 ∧ y0 ≤ m) (h1 : 0 ≤ y1 ∧ y1 ≤ m) (h2 : 0 ≤ y2 ∧ y2 ≤ m) :
    directorRepayment a c b (y0 :: y1 :: y2 :: rest) ≤ 3 * m := by
  unfold directorRepayment
  split
  · simp only [List.take, List.foldl]; unfold Cents at *; omega
  · unfold Cents at *; omega

end Law.Acts.DL_5_2015.P007
