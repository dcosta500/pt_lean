import Law.Common

/-!
# DL 24/1991 (crédito agrícola mútuo) — batch 011: decreto arts. 2, 3, 4, 8, 11; anexo arts. 5, 6, 8, 9, 10, 17,
18, 19, 24, 28, 36-A, 37, 39, 43, 44, 54, 55

Formalized:
* decreto art. 3: statute-amendment deadlines (Caixa Central 60 days from publication; caixas 120 days from the
  publication of the Caixa Central's amendments) and the Banco de Portugal's power to revoke on default.
* decreto art. 4: the 1991-1992 paying-up schedule of minimum capital (50 % / 75 % / 100 %), the Caixa Central's full
  paying-up at the deed, and when a caixa may become a limited-liability cooperative.
* decreto art. 8: the consolidated IRC regime: filing window (30 April of the year or 90 days from the constitution of
  the system), three-complete-exercise validity, lapse if the conditions are not met.
* decreto art. 11: entry into force 30 days after publication (1991-01-11, the date in the DB header).
* anexo art. 5: completeness of an authorization request (elements a) to i), Banco de Portugal waivers, criminal
  record issued less than 90 days before).
* anexo art. 6: decision deadlines (3 months; 3 months from the complementary information, capped at 6 months from the
  request), the 30-day opinion with tacit approval, communication to the European Commission.
* anexo art. 8: lapse of the authorization after 12 months without activity, unless extended.
* anexo art. 9: revocation grounds a) to h), the cure of ground d), hearing of the Caixa Central, Commission notice.
* anexo art. 10: the 30-day registration period for capital, the Caixa Central's 20-day opinion (silence = favourable)
  and its effect on the registration of board members.
* anexo art. 17: when capital can be reduced, when a withdrawal/reduction becomes effective, suspension of
  reimbursement, the cap on the reimbursed amount.
* anexo art. 18: 50 associates at constitution; dissolution after more than six months below 50.
* anexo art. 19: admission requirements, neighbouring municipalities, the 35 % (up to 50 %) cap on non-qualifying
  associates, the dual-membership approval.
* anexo art. 24: mandate of at most three years, re-election always allowed, optional remuneration.
* anexo art. 28: credit only to associates, except up to 35 % (up to 50 % with authorization) of total net assets for
  caixas meeting the prudential rules, and the n.º 4 exceptions.
* anexo art. 36-A: authorization of extended activities, CMVM and Caixa Central opinions (30 days, waivable on urgent
  revocation), the 35 % / 50 % cap on credit for purposes outside art. 27.
* anexo art. 37: mandatory audit service directed by a ROC; reports sent within 15 days.
* anexo art. 39: permitted holdings; the 20 %-of-own-funds cap of alínea b).
* anexo art. 43: distribution of results; ban while prudential ratios are breached; capitalisation up to 500 euros.
* anexo art. 44: the mandatory reserves and the 20 % / 20 % / at most 5 % allocations of the annual surplus.
* anexo art. 54: profit sharing in the Caixa Central, the all-to-reserves resolution, the 30-day due date.
* anexo art. 55: composition of the Caixa Central consultative organ and the two mandatory annual general meetings.

Triaged: decreto art. 2 (superseded: the monitoring commission worked only until 31 December 1992).

Modelling choices and readings:
* Periods in "dias" are calendar days (`Date.addDays`); "meses"/"anos" are calendar months/years with day clamping
  (`addMonths`). Where a period has no stated start (anexo art. 37 n.º 4, art. 9 n.º 2), the start is an input.
* "Por período superior a"/"por mais de" six months / one year: the situation started on `since` and `asOf` is strictly
  after `since + 6 months` (resp. 12).
* Judgments ("significativamente reduzida", "infracções graves", "problemas graves", "casos excepcionais, devidamente
  justificados", "razões evidentes de proximidade", "condições estruturais adequadas") are Bool inputs.
* Percentages use `Rate` (milli-percent): a cap `p` on base `b` is tested as `x * 100000 ≤ b * p`, exactly.
* anexo art. 6 n.º 2: the decision is due at the earlier of (receipt of the complementary information + 3 months) and
  (delivery of the request + 6 months). `art6_cap_can_precede_receipt`: if the information arrives after month 6, the
  deadline has already passed before the Banco de Portugal has it. Read as a deliberate cap (the Bank must decide,
  e.g. refuse, rather than wait), so noted here, not a finding.
* anexo art. 17 n.º 3 b): the three years are counted to the end of the financial year (the moment of effectiveness);
  the end of the financial year is an input.
* anexo art. 39 n.º 2 b): "o total das participações" can mean the total of the alínea b) holdings
  (`HoldingsCap.alineaB`) or of all holdings (`HoldingsCap.all`); `art39_readings_differ`.
* anexo art. 43 n.º 4: only the part needed to bring the holding to 500 euros is capitalised; the rest is paid out.
* anexo art. 44 n.º 2 a)/b): the 20 % minimum is due only while the reserve is below its target, and is read as capped
  at the gap to the target. The education/mutualism reserves are mandatory (n.º 1 c), d)) but have only a 5 % maximum
  allocation, so 0 % is allowed: a note, since the reserves may be funded otherwise.
* anexo art. 54: n.º 2 counts "maioria absoluta dos votos", n.º 3 "dos votos expressos"; n.º 2 is read as all votes
  that can be cast and n.º 3 as votes cast; `art54_majority_bases_differ`.
* anexo art. 55 n.º 2: "no máximo por 15 membros, dos quais 9 ... e os 6 restantes" fixes 9 + 6 = 15, so the "maximum"
  is also the only size; encoded as "at most 9 elected and at most 6 non-elected", total at most 15 (a note).
* anexo art. 36-A n.º 6/7 reproduce the 35 % / 50 % limits of art. 28 n.º 2/3 for a different object (credit for
  purposes outside art. 27, on "activo líquido" rather than "activo líquido total"); each cap is applied separately
  (`art36A_caps_match_art28`).
* anexo art. 9 n.º 1 h) and art. 18 use the same six-month window for fewer than 50 associates (revocation and
  dissolution respectively); `art9h_and_art18_agree`.

Findings: none.

Left out: anexo art. 55 n.º 1 (reference to CSC art. 278 and art. 20), n.º 3 (term of the consultative organ equals the
others'), n.º 4 (compatibility statement); anexo art. 37 n.º 3 (optional extra scope); art. 10 n.º 1 a)/c) (what is
registered); art. 19 n.º 1 activity lists (an input Bool). The minimum legal capital is a parameter.
-/

namespace Law.Acts.DL_24_1991.P011

open Law

theorem le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Add `k` calendar months, clamping the day to the month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `x` is within `p` (milli-percent) of `base`, exactly. -/
def withinRate (x base : Int) (p : Rate) : Bool := decide (x * 100000 ≤ base * p)

/-- A situation that began on `since` has lasted more than `k` months on `asOf`. -/
def lastedMoreThan (since asOf : Date) (k : Nat) : Bool := decide (addMonths since k < asOf)

/-! ## Decreto art. 3 and 11 — statutes and entry into force -/

/-- Publication date of DL 24/91 (Diário da República n.º 9/1991, Série I-A de 1991-01-11, DB header). -/
def publication : Date := ⟨1991, 1, 11⟩

/-- Source: DL 24/1991 [decreto] art. 11 (vigor 1900-01-01). The decree enters into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: DL 24/1991 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Deadline for the Caixa Central to amend its statutes: 60 days from publication of the decree. -/
def centralStatutesDeadline : Date := publication.addDays 60

/-- Source: DL 24/1991 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Deadline for existing caixas: 120 days from publication of the Caixa Central's amendments. -/
def caixaStatutesDeadline (centralAmendmentsPublished : Date) : Date := centralAmendmentsPublished.addDays 120

/-- Source: DL 24/1991 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Banco de Portugal may revoke a caixa's authorization if it has not amended its statutes by the n.º 2 deadline. -/
def mayRevokeForStatutes (centralAmendmentsPublished asOf : Date) (amendedOn : Option Date) : Bool :=
  let dl := caixaStatutesDeadline centralAmendmentsPublished
  decide (dl < asOf) && match amendedOn with
    | none => true
    | some d => decide (dl < d)

/-- The decree was in force on 10 February 1991; the Caixa Central's deadline fell on 12 March 1991. -/
theorem decreto_dates : entryIntoForce = ⟨1991, 2, 10⟩ ∧ centralStatutesDeadline = ⟨1991, 3, 12⟩ := by decide +kernel

/-! ## Decreto art. 4 — minimum capital schedule -/

/-- Source: DL 24/1991 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Share (milli-percent) of minimum capital an existing caixa must have paid up by `asOf`: 50 % on 30-06-1991, 75 % on 31-12-1991, 100 % (fully subscribed) on 31-12-1992. -/
def requiredPaidUpRate (asOf : Date) : Rate :=
  if (⟨1992, 12, 31⟩ : Date) ≤ asOf then 100000
  else if (⟨1991, 12, 31⟩ : Date) ≤ asOf then 75000
  else if (⟨1991, 6, 30⟩ : Date) ≤ asOf then 50000
  else 0

/-- Source: DL 24/1991 [decreto] art. 4 n.º 2 (vigor 1900-01-01). An existing caixa complies with the paying-up schedule on `asOf`. -/
def capitalScheduleMet (asOf : Date) (minCapital paidUp subscribed : Cents) : Bool :=
  decide (paidUp * 100000 ≥ minCapital * requiredPaidUpRate asOf)
    && (!decide ((⟨1992, 12, 31⟩ : Date) ≤ asOf) || decide (subscribed ≥ minCapital))

/-- Source: DL 24/1991 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The Caixa Central's minimum capital must be fully subscribed and paid up on the date of the deed amending its statutes. -/
def centralCapitalAtDeed (minCapital paidUp subscribed : Cents) : Bool :=
  decide (subscribed ≥ minCapital) && decide (paidUp ≥ minCapital)

/-- Source: DL 24/1991 [decreto] art. 4 n.º 3 e 4 (vigor 1900-01-01). A caixa may become a limited-liability cooperative once its minimum capital is fully paid up, or, if associated with the Caixa Central in the integrated system, together with the art. 3 n.º 2 statute amendment (proved by the Diário da República issue with the Central's amendments). -/
def mayTransformToLimited (minCapitalFullyPaid associatedInSystem withStatuteAmendment showsCentralDR : Bool) : Bool :=
  minCapitalFullyPaid || (associatedInSystem && withStatuteAmendment && showsCentralDR)

/-! ## Decreto art. 8 — consolidated taxation -/

/-- Source: DL 24/1991 [decreto] art. 8 n.º 1 e 2 (vigor 1900-01-01). The Caixa Central's request (once the integrated system is constituted) is timely for year `y` if made by 30 April of `y`, or within 90 days of the constitution of the system. -/
def consolidationRequestTimely (systemConstituted : Date) (y : Nat) (requested : Date) : Bool :=
  decide (systemConstituted ≤ requested) &&
    (decide (requested ≤ ⟨y, 4, 30⟩) || decide (requested ≤ systemConstituted.addDays 90))

/-- Source: DL 24/1991 [decreto] art. 8 n.º 4 e 5 (vigor 1900-01-01). The authorization covers three complete exercises from the first authorized year, and lapses when the conditions attached under n.º 3 are not met. -/
def consolidationApplies (firstYear year : Nat) (conditionsMet : Bool) : Bool :=
  decide (firstYear ≤ year ∧ year < firstYear + 3) && conditionsMet

/-! ## Anexo art. 5 and 6 — request and decision -/

/-- Source: DL 24/1991 [anexo] art. 5 n.º 1 f) (vigor 2009-06-17). A criminal record certificate is acceptable if issued less than 90 days before the request is presented. -/
def criminalRecordFresh (issued presented : Date) : Bool :=
  decide (issued ≤ presented) && decide (presented < issued.addDays 90)

/-- Source: DL 24/1991 [anexo] art. 5 n.º 1 e 2 (vigor 2009-06-17). The request is complete when each of the nine elements a) to i) is either delivered or waived by the Banco de Portugal (which already has it); element i) is due only if the caixa will join the Caixa Central. -/
def requestComplete (delivered waived : Fin 9 → Bool) (willJoinCentral : Bool) : Bool :=
  (List.finRange 9).all fun i => delivered i || waived i || (i.val = 8 && !willJoinCentral)

/-- Source: DL 24/1991 [anexo] art. 6 n.º 1 e 2 (vigor 2009-06-17). Decision deadline: 3 months from delivery of the complete request; if complementary information was requested, 3 months from its receipt but never later than 6 months from delivery of the request. -/
def decisionDeadline (requestDelivered completeDelivered : Date) (complementReceived : Option Date) : Date :=
  match complementReceived with
  | none => addMonths completeDelivered 3
  | some r =>
    let a := addMonths r 3
    let cap := addMonths requestDelivered 6
    if a ≤ cap then a else cap

/-- Source: DL 24/1991 [anexo] art. 6 n.º 3 (vigor 2009-06-17). An art. 4 opinion counts as favourable unless an unfavourable one is given within 30 days of the Bank's communication. -/
def opinionFavourable (communicated : Date) (unfavourableGivenOn : Option Date) : Bool :=
  match unfavourableGivenOn with
  | none => true
  | some d => decide (communicated.addDays 30 < d)

/-- Source: DL 24/1991 [anexo] art. 6 n.º 4 (vigor 2009-06-17). The grant is communicated to the European Commission when the caixa is outside the integrated system. -/
def notifyCommissionOfGrant (inIntegratedSystem : Bool) : Bool := !inIntegratedSystem

/-- The deadline is never later than six months after the request when information was requested. -/
theorem art6_cap (d c r : Date) : decisionDeadline d c (some r) ≤ addMonths d 6 := by
  simp only [decisionDeadline]
  split
  · assumption
  · exact Nat.le_refl _

/-- Information received in month 7 arrives after the decision deadline has already passed. -/
theorem art6_cap_can_precede_receipt :
    decisionDeadline ⟨2024, 1, 10⟩ ⟨2024, 1, 10⟩ (some ⟨2024, 8, 1⟩) < ⟨2024, 8, 1⟩ := by decide

/-! ## Anexo art. 8 and 9 — lapse and revocation -/

/-- Source: DL 24/1991 [anexo] art. 8 (vigor 1900-01-01). The authorization lapses if activity has not started within 12 months (plus any extension in months granted by Banco de Portugal on a reasoned request). -/
def authorizationLapsed (granted asOf : Date) (started : Option Date) (extensionMonths : Nat) : Bool :=
  let dl := addMonths granted (12 + extensionMonths)
  decide (dl < asOf) && match started with
    | none => true
    | some s => decide (dl < s)

/-- Inputs for the revocation grounds of anexo art. 9 n.º 1. -/
structure RevocationFacts where
  falseDeclarations : Bool
  ceasedOrReducedSince : Option Date      -- activity ceased or significantly reduced since
  declaredJoinCentral : Bool
  joinedCentralBeforeStart : Bool
  boardRegistrationRefused : Bool         -- d) refused for lack of fitness/experience/qualification
  replacementAcceptedInTime : Bool        -- n.º 2 cure
  graveInfringements : Bool
  noCreditorGuarantees : Bool
  breachesRules : Bool
  belowMinimumSince : Option Date         -- capital below legal minimum or fewer than 50 associates since

/-- Source: DL 24/1991 [anexo] art. 9 n.º 1 e 2 (vigor 2009-06-17). Some ground for revocation exists on `asOf` (b) more than one year, h) more than six months; d) is cured by a timely accepted replacement). -/
def revocationGround (f : RevocationFacts) (asOf : Date) : Bool :=
  f.falseDeclarations
  || (match f.ceasedOrReducedSince with | some s => lastedMoreThan s asOf 12 | none => false)
  || (f.declaredJoinCentral && !f.joinedCentralBeforeStart)
  || (f.boardRegistrationRefused && !f.replacementAcceptedInTime)
  || f.graveInfringements || f.noCreditorGuarantees || f.breachesRules
  || (match f.belowMinimumSince with | some s => lastedMoreThan s asOf 6 | none => false)

/-- Source: DL 24/1991 [anexo] art. 9 n.º 3 e 4 (vigor 2009-06-17). Procedure: the Caixa Central is heard first for permanently associated caixas; the Commission is told when the caixa is outside the integrated system. -/
def revocationProcedure (permanentlyAssociated inSystem : Bool) : Bool × Bool :=
  (permanentlyAssociated, !inSystem)

/-! ## Anexo art. 10 — registration -/

/-- Source: DL 24/1991 [anexo] art. 10 n.º 2 (vigor 2009-06-17). Registration of capital changes is due within 30 days of the general assembly approving the accounts. -/
def capitalRegistrationTimely (assembly requested : Date) : Bool :=
  decide (requested ≤ assembly.addDays 30)

/-- Caixa Central opinion on registration of board members of an associated caixa. -/
inductive CentralOpinion
  | favourable
  | unfavourable
  | requestedNoReply (requestedOn : Date)
  | none

/-- Source: DL 24/1991 [anexo] art. 10 n.º 3 a 5 (vigor 2009-06-17). The registration request of an associated caixa may proceed: favourable opinion, or proof of a request unanswered for 20 days (silence = favourable); an unfavourable opinion or no opinion means (liminary) rejection. -/
def boardRegistrationMayProceed (op : CentralOpinion) (filed : Date) : Bool :=
  match op with
  | .favourable => true
  | .unfavourable => false
  | .requestedNoReply r => decide (r.addDays 20 < filed)
  | .none => false

/-! ## Anexo art. 17 — capital reduction -/

/-- Grounds of anexo art. 17 n.º 1. -/
inductive ReductionCause
  | withdrawal | partialReduction | exclusion | death
  deriving DecidableEq

/-- Source: DL 24/1991 [anexo] art. 17 n.º 1, 2 e 6 (vigor 2009-06-17). Capital can be reduced by redeeming titles only for the four causes (death only if successors do not or cannot join; partial reduction only down to the statutory minimum), or by general-assembly resolution to cover losses. -/
def reductionAllowed (c : Option ReductionCause) (successorsJoin : Bool) (remainingHolding minHolding : Cents)
    (assemblyToCoverLosses : Bool) : Bool :=
  match c with
  | some .death => !successorsJoin
  | some .partialReduction => decide (remainingHolding ≥ minHolding)
  | some _ => true
  | none => assemblyToCoverLosses

/-- Source: DL 24/1991 [anexo] art. 17 n.º 3 (vigor 2009-06-17). A withdrawal or reduction takes effect at the end of the financial year if the written request was made at least 90 days before, three years have passed since the titles were paid up, and the refund keeps capital at the statutory minimum and causes no prudential breach. -/
def withdrawalEffective (requestedInWriting : Date) (paidUp yearEnd : Date) (capitalAfter statutoryMin : Cents)
    (prudentialBreach : Bool) : Bool :=
  decide (requestedInWriting.addDays 90 ≤ yearEnd)
  && decide (⟨paidUp.y + 3, paidUp.m, paidUp.d⟩ ≤ yearEnd)
  && decide (capitalAfter ≥ statutoryMin) && !prudentialBreach

/-- Source: DL 24/1991 [anexo] art. 17 n.º 4 (vigor 2009-06-17). The administration must suspend reimbursement: a) grave harm to the caixa (any cause); b) exclusion or death when the n.º 3 c) condition fails; c) exclusion from a caixa of the integrated system harming the system. -/
def reimbursementSuspended (c : ReductionCause) (graveHarm conditionCFails inSystem systemHarm : Bool) : Bool :=
  graveHarm
  || ((c == .exclusion || c == .death) && conditionCFails)
  || (c == .exclusion && inSystem && systemHarm)

/-- Source: DL 24/1991 [anexo] art. 17 n.º 5 (vigor 2009-06-17). The reimbursement follows the statutes but never exceeds the book value of the titles net of mandatory reserves. -/
def reimbursement (statutoryValue bookValueNet : Cents) : Cents := min statutoryValue bookValueNet

/-! ## Anexo art. 18 and 19 — associates -/

/-- Source: DL 24/1991 [anexo] art. 18 (vigor 1900-01-01). A caixa may be constituted only with at least 50 associates. -/
def mayConstitute (associates : Nat) : Bool := decide (50 ≤ associates)

/-- Source: DL 24/1991 [anexo] art. 18 (vigor 1900-01-01). Dissolution is due when the caixa has run below 50 associates for more than six months. -/
def dissolutionDue (belowFiftySince : Option Date) (asOf : Date) : Bool :=
  match belowFiftySince with
  | some s => lastedMoreThan s asOf 6
  | none => false

/-- Revocation ground h) restricted to the associates limb fires exactly when art. 18 requires dissolution. -/
theorem art9h_and_art18_agree (s : Option Date) (asOf : Date) :
    revocationGround ⟨false, none, false, false, false, false, false, false, false, s⟩ asOf = dissolutionDue s asOf := by
  cases s <;> simp [revocationGround, dissolutionDue]

/-- Source: DL 24/1991 [anexo] art. 19 n.º 3 e 4 (vigor 2009-06-17). Cap on associates not meeting n.º 1 (but working or living in the area): 35 % of all associates, raised up to 50 % when Banco de Portugal so authorizes. -/
def nonQualifyingCap (bdpAuthorizedRate : Option Rate) : Rate :=
  match bdpAuthorizedRate with
  | some r => max 35000 (min r 50000)
  | none => 35000

/-- Source: DL 24/1991 [anexo] art. 19 n.º 1 a 4 (vigor 2009-06-17). A person may be admitted: qualifying activity in the area; or in a neighbouring municipality with no caixa there or justified by proximity/connection; or, otherwise working or living in the area, if non-qualifying associates (after admission) stay within the cap. -/
def admissible (qualifyingActivityInArea inNeighbouringMunicipality noCaixaThere proximityJustified
    worksOrLivesInArea : Bool) (nonQualAfter totalAfter : Nat) (bdpAuthorizedRate : Option Rate) : Bool :=
  qualifyingActivityInArea
  || (inNeighbouringMunicipality && (noCaixaThere || proximityJustified))
  || (worksOrLivesInArea && withinRate nonQualAfter totalAfter (nonQualifyingCap bdpAuthorizedRate))

/-- Source: DL 24/1991 [anexo] art. 19 n.º 5 (vigor 2009-06-17). Joining a second caixa needs the second caixa's prior approval by the Federação Nacional and, if associated, by the Caixa Central. -/
def dualMembershipAllowed (fedApproves secondIsAssociated centralApproves : Bool) : Bool :=
  fedApproves && (!secondIsAssociated || centralApproves)

/-- With the 50 associates needed to constitute a caixa, at most 17 may be non-qualifying (25 under the maximum 50 % authorization; a higher authorized rate is clamped to 50 %). -/
theorem art19_at_fifty :
    withinRate 17 50 (nonQualifyingCap none) = true ∧ withinRate 18 50 (nonQualifyingCap none) = false ∧
    withinRate 25 50 (nonQualifyingCap (some 50000)) = true ∧
    withinRate 26 50 (nonQualifyingCap (some 90000)) = false := by decide

/-! ## Anexo art. 24 — mandates -/

/-- Source: DL 24/1991 [anexo] art. 24 n.º 1 (vigor 2009-06-17). A mandate of the governing bodies or the general-assembly bureau lasts at most three years; re-election is always allowed (no limit on the number of mandates). -/
def mandateValid (years : Nat) (_previousMandates : Nat) : Bool := decide (years ≤ 3)

/-- Source: DL 24/1991 [anexo] art. 24 n.º 2 (vigor 2009-06-17). Board/supervisory members may be paid only for effective exercise and as the general assembly defines. -/
def remunerationAllowed (effectiveExercise assemblyDefined : Bool) : Bool := effectiveExercise && assemblyDefined

/-! ## Anexo art. 28 and 36-A — credit limits and extended activities -/

/-- Source: DL 24/1991 [anexo] art. 28 n.º 1 a 3 (vigor 2009-06-17). Credit to non-associates is allowed only to caixas meeting the art. 99 RGICSF prudential rules individually, up to 35 % of total net assets, or up to the rate (at most 50 %) authorized by Banco de Portugal. -/
def nonAssociateCreditAllowed (meetsPrudential : Bool) (credit totalNetAssets : Cents) (auth : Option Rate) : Bool :=
  meetsPrudential && withinRate credit totalNetAssets (nonQualifyingCap auth)

/-- Source: DL 24/1991 [anexo] art. 28 n.º 4 (vigor 2009-06-17). Outside n.º 1 a caixa may also fund its workers' welfare spending (and their household's) and, with Banco de Portugal's authorization, regional development programmes. -/
def otherCreditAllowed (workerWelfare regionalProgramme bdpAuthorized : Bool) : Bool :=
  workerWelfare || (regionalProgramme && bdpAuthorized)

/-- Source: DL 24/1991 [anexo] art. 36-A n.º 6 e 7 (vigor 2009-06-17). Credit for purposes other than those of art. 27, on the art. 28 n.º 2 terms: up to 35 % of net assets, or up to 50 % with Banco de Portugal's authorization. -/
def nonArt27CreditAllowed (meetsPrudential : Bool) (credit netAssets : Cents) (auth : Option Rate) : Bool :=
  meetsPrudential && withinRate credit netAssets (nonQualifyingCap auth)

/-- Source: DL 24/1991 [anexo] art. 36-A n.º 1 a 4 (vigor 2009-06-17). Extended activities may be authorized for caixas with adequate structure and means; CMVM's favourable opinion is needed for securities intermediation; an associated caixa needs the Caixa Central's opinion (given within 30 days) unless, for a revocation, urgency justifies dispensing with it. -/
def extensionDecisionValid (adequateMeans intermediation cmvmFavourable associated : Bool)
    (centralOpinionObtainedOrLapsed isRevocation urgent : Bool) : Bool :=
  (isRevocation || adequateMeans)
  && (!intermediation || cmvmFavourable)
  && (!associated || centralOpinionObtainedOrLapsed || (isRevocation && urgent))

/-- Source: DL 24/1991 [anexo] art. 36-A n.º 3 (vigor 2009-06-17). The Caixa Central's opinion is due within 30 days of the request. -/
def centralOpinionLapsed (requested asOf : Date) : Bool := decide (requested.addDays 30 < asOf)

/-- The art. 36-A n.º 6/7 limits are the same numbers as art. 28 n.º 2/3, for every input. -/
theorem art36A_caps_match_art28 (p : Bool) (c a : Cents) (r : Option Rate) :
    nonArt27CreditAllowed p c a r = nonAssociateCreditAllowed p c a r := rfl

/-- The authorized limit never exceeds 50 % nor falls below 35 %. -/
theorem cap_bounds (r : Option Rate) :
    (35000 : Int) ≤ nonQualifyingCap r ∧ (nonQualifyingCap r : Int) ≤ 50000 := by
  cases r with
  | none => decide
  | some x =>
    show (35000 : Int) ≤ max 35000 (min x 50000) ∧ (max 35000 (min x 50000) : Int) ≤ 50000
    omega

/-! ## Anexo art. 37 — audit -/

/-- Source: DL 24/1991 [anexo] art. 37 n.º 1, 2 e 4 (vigor 2009-06-17). Audit reports (service directed by a ROC) must be sent within 15 days of being drawn up (for the Caixa Central, to the Banco de Portugal). -/
def auditReportTimely (directedByROC : Bool) (drawnUp sent : Date) : Bool :=
  directedByROC && decide (sent ≤ drawnUp.addDays 15)

/-- Source: DL 24/1991 [anexo] art. 37 n.º 2 (vigor 2009-06-17). Recipients: boards, Banco de Portugal, the Caixa Central if associated, the Fundo de Garantia if it asks. Returns (central, fund). -/
def auditRecipients (associated fundAsked : Bool) : Bool × Bool := (associated, fundAsked)

/-! ## Anexo art. 39 — holdings -/

/-- Readings of "o total das participações" in art. 39 n.º 2 b). -/
inductive HoldingsCap
  | alineaB | all
  deriving DecidableEq

/-- Source: DL 24/1991 [anexo] art. 39 n.º 2 (vigor 2009-06-17). Holdings are permitted (a: cooperative bodies; b: regional-interest firms in art. 19 activities within 20 % of own funds; c: to secure credits; d: specially authorized), under either reading of the 20 % base. -/
def holdingsPermitted (r : HoldingsCap) (otherKindsOk : Bool) (alineaBTotal allTotal ownFunds : Cents) : Bool :=
  otherKindsOk && withinRate (match r with | .alineaB => alineaBTotal | .all => allTotal) ownFunds 20000

theorem art39_readings_differ :
    holdingsPermitted .alineaB true 1000 5000 10000 = true ∧
    holdingsPermitted .all true 1000 5000 10000 = false := by decide

/-! ## Anexo art. 43 and 44 — results and reserves -/

/-- Source: DL 24/1991 [anexo] art. 43 n.º 2 e 3 (vigor 2009-06-17). Results may be distributed only from distributable results or available reserves and never while mandatory prudential ratios or limits are breached. -/
def distributionAllowed (fromDistributable prudentialBreach : Bool) : Bool := fromDistributable && !prudentialBreach

/-- Source: DL 24/1991 [anexo] art. 43 n.º 4 (vigor 2009-06-17). Part of an associate's share that is capitalised: up to what brings a holding below 500 euros to 500 euros. -/
def capitalisedPart (holding share : Cents) : Cents :=
  if holding < 50000 then max 0 (min share (50000 - holding)) else 0

theorem art43_never_beyond_500 (h s : Int) (hs : 0 ≤ s) (hh : h < 50000) :
    h + capitalisedPart h s ≤ 50000 ∧ 0 ≤ capitalisedPart h s ∧ capitalisedPart h s ≤ s := by
  show h + (if h < 50000 then max 0 (min s (50000 - h)) else 0) ≤ 50000 ∧
    0 ≤ (if h < 50000 then max 0 (min s (50000 - h)) else 0) ∧
    (if h < 50000 then max 0 (min s (50000 - h)) else 0) ≤ s
  rw [if_pos hh]; omega

/-- Source: DL 24/1991 [anexo] art. 44 n.º 2 a) e b) (vigor 2009-06-17). Minimum allocation (exact, in 10⁻⁵ cent) to a reserve with a target: 20 % of the surplus while the reserve is below target, capped at the gap. -/
def minAllocation (surplus reserve target : Cents) : Int :=
  if reserve < target then min (surplus * 20000) ((target - reserve) * 100000) else 0

/-- Source: DL 24/1991 [anexo] art. 44 n.º 1 e 2 (vigor 2009-06-17). An allocation of the annual surplus is valid: legal reserve at least its minimum (target: share capital), special reserve at least its minimum (only after recovery/sanitation; target: benefits received), education + mutualism at most 5 %. Amounts in 10⁻⁵ cent. -/
def allocationValid (surplus capital legalRes benefits specialRes : Cents) (recovered : Bool)
    (toLegal toSpecial toEduMutual : Int) : Bool :=
  decide (toLegal ≥ minAllocation surplus legalRes capital)
  && (!recovered || decide (toSpecial ≥ minAllocation surplus specialRes benefits))
  && decide (0 ≤ toEduMutual ∧ toEduMutual ≤ surplus * 5000)

/-- The minimums plus the 5 % maximum never exceed the surplus: art. 44 n.º 2 is always satisfiable. -/
theorem art44_feasible (s c l b sp : Int) (hs : 0 ≤ s) :
    allocationValid s c l b sp true (minAllocation s l c) (minAllocation s sp b) (s * 5000) = true ∧
    minAllocation s l c + minAllocation s sp b + s * 5000 ≤ s * 100000 := by
  refine ⟨?_, ?_⟩
  · simp [allocationValid]; omega
  · simp only [minAllocation]; split <;> split <;> omega

/-- Source: DL 24/1991 [anexo] art. 44 n.º 3 (vigor 2009-06-17). On withdrawal or exclusion an associated caixa repays the recovery benefits received, on the date it takes effect. -/
def benefitsRepaymentDue (effective : Date) (benefits : Cents) : Date × Cents := (effective, benefits)

/-! ## Anexo art. 54 — profit sharing in the Caixa Central -/

/-- Source: DL 24/1991 [anexo] art. 54 n.º 1 e 2 (vigor 1900-01-01). Profits shared among associates (after legal/statutory reserves), unless an absolute majority of all votes sends the whole profit to reserves. -/
def profitsToReserves (votesFor totalVotes : Nat) : Bool := decide (2 * votesFor > totalVotes)

/-- Source: DL 24/1991 [anexo] art. 54 n.º 3 (vigor 1900-01-01). The share falls due 30 days after the resolution, unless an absolute majority of votes cast sets another date. -/
def shareDueDate (resolution : Date) (otherDate : Option Date) (votesFor votesCast : Nat) : Date :=
  match otherDate with
  | some d => if 2 * votesFor > votesCast then d else resolution.addDays 30
  | none => resolution.addDays 30

theorem art54_majority_bases_differ :
    profitsToReserves 40 100 = false ∧ decide (2 * 40 > 70) = true := by decide

/-! ## Anexo art. 55 — Caixa Central bodies -/

/-- Source: DL 24/1991 [anexo] art. 55 n.º 2 (vigor 2009-06-17). Consultative organ: at most 15 members, of whom 9 caixas elected among associates not represented in other bodies and 6 non-elected (ex officio or external personalities). -/
def consultativeOrganValid (elected nonElected : Nat) (electedNotRepresented nonElectedExternalOrExOfficio : Bool) :
    Bool :=
  decide (elected ≤ 9 ∧ nonElected ≤ 6 ∧ elected + nonElected ≤ 15)
    && electedNotRepresented && nonElectedExternalOrExOfficio

/-- Source: DL 24/1991 [anexo] art. 55 n.º 5 (vigor 2009-06-17). The two ordinary general meetings of year `y` were held in time: accounts by 31 May, plan and budget by 31 December. -/
def ordinaryMeetingsTimely (y : Nat) (accountsMeeting planMeeting : Date) : Bool :=
  decide (accountsMeeting.y = y ∧ accountsMeeting ≤ ⟨y, 5, 31⟩ ∧ planMeeting.y = y ∧ planMeeting ≤ ⟨y, 12, 31⟩)

end Law.Acts.DL_24_1991.P011
