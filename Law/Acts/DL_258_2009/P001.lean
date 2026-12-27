import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 258/2009 (ITUR / ITED regime, "anexo"), part 1: transitional deadline, rights of passage, access to
# infrastructure, cadastro, private ITUR, ITUR/ITED installers, designers and training entities

## Articles formalized
Decreto-Lei: 5 (30 days to comply with art. 96 n.º 2 of DL 123/2009).
Anexo: 6 (procedures for rights of passage: content, approval by the grantor, municipal domain), 7 (prior communication
for infrastructure works), 9 (announcement of works), 13 (right of access), 16 (refusal of access: ICP-ANACOM),
18 (access rules and approval), 19 (remuneration), 20 (access requests), 22 (use of infrastructure), 23 (sharing),
24 (cadastro), 32 (private ITUR: opposition to individual installations), 42 (ITUR installer registration),
46 to 49 (ITUR training entities), 50 (alteration of private ITUR), 52 (conformity of ITUR equipment),
64 (alteration of ITED infrastructure), 67 and 68 (ITED designers), 79 (ITED training entities).

## Modelling choices and readings
* Art. 46 n.º 3: starting an activity is not an act before a service, so the end of the six months
  passes from a Sunday or holiday to the next working day (DL 47344/1966 [anexo] art. 279 e)), and
  not from a Saturday. The other reading applies art. 107 and the Código do Procedimento
  Administrativo to it, and passes a Saturday too.
* Art. 47 b): «cessar a actividade por período superior a 12 meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): from the day after the one on which the 12 months end.
* Periods in days are natural numbers counted from the stated trigger (`elapsed`, `daysAfter...`);
  "no prazo de N dias" is `≤ N`, "decorrido o prazo" is `N <`. The caller counts the days: «À
  contagem dos prazos administrativos previstos no presente decreto-lei aplicam-se as regras
  constantes do artigo 72.º do Código do Procedimento Administrativo» (art. 107), and the CPA then
  in force (DL 442/91) leaves out Saturdays, Sundays and holidays, except in periods of more than
  six months. Periods in months/years use `addMonths` (day kept, clipped to the end of a shorter
  month); a term "valid for three years" is read as valid up to and including the anniversary.
* Tacit decisions (6 n.º 5, 16 n.º 4, 18 n.º 3, 19 n.º 5, 20 n.º 2, 22 n.º 7, 24 n.º 7) are modelled by one function,
  `tacitDecision`: an express decision counts only if taken within the period; after the period with no timely
  decision the outcome is approval / favourable opinion / acceptance. A decision taken after the period is read as
  "no decision" (the statute says the procedure is deemed approved when the period "seja excedido sem que tenha
  havido qualquer decisão").
* Facts left to judgment ("fundamentada", "tecnicamente viável", "adequada", "habilitados", "capacidade disponível") are
  `Bool` inputs. Which items a regulation "deve conter" (6 n.º 2, 18 n.º 1, 9 n.º 4, 24 n.º 2) is a record of `Bool`s,
  all required; the "entre outros" of 18 n.º 1 and the "nomeadamente" of 24 n.º 1 allow more, never less. 9 n.º 4
  "eventuais disposições preclusivas" is optional.
* 7 n.º 1: the prior communication regime is read as applying to works outside urbanisation/building operations that
  are neither under municipal authorisation of DL 11/2003 (a) nor urgent works (b). 7 n.º 2 counts the working day
  after the works in business days. 7 n.º 4 and 5 "um ano" is 12 months.
* 9 n.º 3, 5, 7: the lead time (20 days) and the minimum adhesion period (15 days) may both be reduced when the
  public-service obligation makes the normal periods incompatible and the works are publicised after completion.
* 20 n.º 3: the four months run from the deferral (express, or the day tacit acceptance arises: input date).
* 22 n.º 4: the literal text lets the managing entity remove "no prazo de 30 dias contados a partir da data do pedido
  de desocupação"; the main reading `mayRemoveLiteral` follows it. The alternative `mayRemoveAfterGrace` (the
  operator has 30 days, the entity may act afterwards) is also stated: `removal_readings_disjoint` shows the two
  disagree on every day.
* 32 n.º 4 / 64 n.º 2: "pelo menos dois terços do capital investido" is `3 * opposing ≥ 2 * total`. It applies where the
  owners did not install (or the collective infrastructure is not available after the 60 days) and the cost of the
  change does not fall on them.
* 52 n.os 1 and 2: if the manufacturer is not established in the EU but has an EU representative, the representative is
  responsible (n.º 1); only without either is the direct importer (n.º 2).
* 67 n.º 1 b): the condition of being registered at ICP-ANACOM on the date of entry into force is read as applying to
  every technician of that paragraph. 67 n.º 2: a person who is also qualified under a) or c) is not limited.
  "classe 2 de alvarás" is a number `class ≤ 2`.
* 46 n.º 1, 48 n.º 1 and 49 e), 79 e): the deadlines are duties; the text states no consequence for ICP-ANACOM's
  silence in 46 n.º 1 (unlike 20 n.º 2).

## Findings
None. `adhesion_may_outlast_works` and `removal_readings_disjoint` record gaps of the text but each is resolved by a
reading above, so none is reported. In art. 19, n.º 3 compares the remuneration with "a regra estabelecida no número
anterior", but the cost-orientation rule is in n.º 1 (n.º 2 is its exclusion); this is read as a reference to n.º 1.

## Left out
5: nothing. 6 n.º 1 and 3 (competence, availability at the SIC), 7 n.º 7 (portaria), 9 n.º 1 "de forma a permitir"
(purpose), 9 n.º 2 and 8, 13 n.º 1 beyond the duty flag, 19 n.º 4, 22 n.º 1 ("efectiva e eficiente"), 22 n.os 5, 6
(dispute resolution), 23 n.º 1, 5, 6 (powers without condition), 24 n.º 3, 32 n.º 1 and 2 (co-ownership),
64 n.º 3 beyond who convenes, 67 n.º 3 (revoked), 67 n.º 4 and 5, 68 n.º 3 (revoked), 42 n.º 4.
-/

namespace Law.Acts.DL_258_2009.P001

open Law

/-! ## Helpers -/

/-- `n` calendar months after `t`; if the month is shorter, the last day of that month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `t` minus `k` calendar days. -/
def daysBefore (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- Outcome of a procedure with a time limit and tacit approval. -/
inductive Decision
  | approved
  | rejected
  | pending
  deriving DecidableEq, Repr

/-- A decision procedure with a period of `limit` days: `decision = some (day, approve)` is an express decision taken on
`day` after the start; only a decision taken within the period counts; after the period with no timely decision the
outcome is approval (tacit). `elapsed` is the number of days since the start. -/
def tacitDecision (limit : Nat) (decision : Option (Nat × Bool)) (elapsed : Nat) : Decision :=
  match decision.filter (fun p => p.1 ≤ limit) with
  | some (_, true) => .approved
  | some (_, false) => .rejected
  | none => if limit < elapsed then .approved else .pending

/-- Whether a decision that is contrary, totally or partially, to a (possibly tacit) sectoral regulator opinion must give
specific reasons for not following it. -/
def mustGiveSpecificReasons (opinion : Decision) (followsOpinionFully : Bool) : Bool :=
  opinion != .pending && !followsOpinionFully

/-- After the limit with nothing timely decided, the outcome is always approval, whatever happened late. -/
theorem tacit_after_limit (limit elapsed : Nat) (h : limit < elapsed) :
    tacitDecision limit none elapsed = .approved := by
  simp [tacitDecision, h]

/-- A decision taken after the period is the same as no decision. -/
theorem late_decision_ignored (limit d elapsed : Nat) (ok : Bool) (h : limit < d) :
    tacitDecision limit (some (d, ok)) elapsed = tacitDecision limit none elapsed := by
  have : ¬ d ≤ limit := Nat.not_le.mpr h
  simp [tacitDecision, Option.filter, this]

/-- Within the period and with no timely decision nothing has happened yet. -/
theorem pending_within_period (limit elapsed : Nat) (h : elapsed ≤ limit) :
    tacitDecision limit none elapsed = .pending := by
  simp [tacitDecision, Nat.not_lt.mpr h]

/-! ## Article 5 of the decree-law: transitional deadline -/

/-- Status of a duty with a deadline. -/
inductive DutyStatus
  | met
  | breached
  | running
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [decreto] art. 5 (vigor 1900-01-01). Electronic communications companies must comply with art. 96
n.º 2 of DL 123/2009 within 30 days of publication: `compliedAfter` is the day (after publication) they did, if ever. -/
def art5Status (compliedAfter : Option Nat) (elapsed : Nat) : DutyStatus :=
  match compliedAfter with
  | some d => if d ≤ 30 then .met else .breached
  | none => if 30 < elapsed then .breached else .running

/-! ## Article 6: rights of passage -/

/-- Source: DL 258/2009 [anexo] art. 6 n.º 2 (vigor 1900-01-01). The elements a rights-of-passage procedure must contain
(alíneas a) to f)). -/
structure PassageProcedure where
  requestElementsAndAddressee : Bool
  reservedSpaceInDucts : Bool
  repairObligations : Bool
  depositOrGuaranteeOfRestoration : Bool
  unblockingProcedures : Bool
  priorAnnouncementRules : Bool

/-- Source: DL 258/2009 [anexo] art. 6 n.º 2 (vigor 1900-01-01). The procedure contains all of alíneas a) to f). -/
def PassageProcedure.complete (p : PassageProcedure) : Bool :=
  p.requestElementsAndAddressee && p.reservedSpaceInDucts && p.repairObligations &&
  p.depositOrGuaranteeOfRestoration && p.unblockingProcedures && p.priorAnnouncementRules

/-- Source: DL 258/2009 [anexo] art. 6 n.º 4 e 5 (vigor 1900-01-01). Procedures set by a concessionaire (art. 2 b) need the
grantor's approval within 20 days of receipt, and are deemed approved if the period is exceeded without a decision;
other entities need no approval. -/
def art6Approval (isConcessionaire : Bool) (decision : Option (Nat × Bool)) (elapsed : Nat) : Decision :=
  if isConcessionaire then tacitDecision 20 decision elapsed else .approved

/-- Source: DL 258/2009 [anexo] art. 6 n.º 6 (vigor 1900-01-01). For municipal public domain the right of passage is granted
by the non-rejection of the prior communication of art. 7. -/
def art6MunicipalRightGranted (communicated rejected : Bool) : Bool := communicated && !rejected

/-! ## Article 7: prior communication -/

/-- Source: DL 258/2009 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Works outside urbanisation/building operations are subject
to the prior communication of arts. 35, 36 and 36-A of the RJUE unless covered by municipal authorisation of DL 11/2003
(a) or urgent works for public health/safety or repair (b). -/
def art7SubjectToPriorCommunication (outsideUrbanOperations municipalAuthorisationDL11 urgentWorks : Bool) : Bool :=
  outsideUrbanOperations && !municipalAuthorisationDL11 && !urgentWorks

/-- Source: DL 258/2009 [anexo] art. 7 n.º 2 (vigor 1900-01-01). For the urgent works of n.º 1 b) the municipality must be
told on the business day after (`noticeDay ≤ workDay + 1`, both counted in business days). -/
def art7UrgentNoticeOnTime (workDay noticeDay : Nat) : Bool := noticeDay ≤ workDay + 1

/-- An act of the câmara municipal under art. 7 n.º 3: the day (after receipt of the communication) it was taken, in writing,
with reasons. -/
structure CamaraAct where
  day : Nat
  inWriting : Bool
  reasoned : Bool

/-- Source: DL 258/2009 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Common requirements: within 20 days of receipt, in writing and
reasoned. -/
def CamaraAct.valid (a : CamaraAct) : Bool := a.day ≤ 20 && a.inWriting && a.reasoned

/-- Source: DL 258/2009 [anexo] art. 7 n.º 3 a) (vigor 1900-01-01). Postponing the installation: valid act, for planning
or execution reasons (to make the intervention be announced), for at most 30 days. -/
def art7PostponementValid (a : CamaraAct) (planningMotive : Bool) (postponementDays : Nat) : Bool :=
  a.valid && planningMotive && postponementDays ≤ 30

/-- Source: DL 258/2009 [anexo] art. 7 n.º 3 b) (vigor 1900-01-01). Rejecting the works: valid act, public infrastructure
suitable for housing networks exists with available capacity that meets the applicant's needs. -/
def art7RejectionValid (a : CamaraAct) (existingPublicInfrastructure capacityMeetsNeed : Bool) : Bool :=
  a.valid && existingPublicInfrastructure && capacityMeetsNeed

/-- Source: DL 258/2009 [anexo] art. 7 n.º 4 (vigor 1900-01-01). After determining the announcement obligation of n.º 3 a)
the câmara may set, in the act of announcement, a temporary bar on works in the area of at most one year (12 months). -/
def art7ImpedimentAfterPostponement (postponementDetermined : Bool) (months : Nat) : Bool :=
  postponementDetermined && months ≤ 12

/-- Source: DL 258/2009 [anexo] art. 7 n.º 5 (vigor 1900-01-01). The same bar (at most 12 months) may be set for
announcements of works under art. 9. -/
def art7ImpedimentAfterArt9Announcement (announcedUnderArt9 : Bool) (months : Nat) : Bool :=
  announcedUnderArt9 && months ≤ 12

/-- Source: DL 258/2009 [anexo] art. 7 n.º 6 (vigor 1900-01-01). Municipalities must make their n.º 3 determinations
available at the SIC: every determination made is published. -/
def art7SicDutyMet (determinationMade publishedAtSic : Bool) : Bool := !determinationMade || publishedAtSic

/-! ## Article 9: announcement of works -/

/-- Source: DL 258/2009 [anexo] art. 9 n.º 1 (vigor 1900-01-01). The art. 2 entities must announce works that enable the
building or extension of infrastructure, except in the situations of chapter V. -/
def art9MustAnnounce (projectsEnablingWorks inChapterVSituation : Bool) : Bool :=
  projectsEnablingWorks && !inChapterVSituation

/-- Source: DL 258/2009 [anexo] art. 9 n.º 4 (vigor 1900-01-01). What the announcement must make available at the SIC:
features, execution period, charges and conditions, adhesion period, contact point; preclusive provisions are only
"eventuais". -/
structure AnnouncementContent where
  interventionFeatures : Bool
  executionPeriod : Bool
  chargesAndConditions : Bool
  adhesionPeriod : Bool
  contactPoint : Bool
  preclusiveProvisions : Bool

/-- Source: DL 258/2009 [anexo] art. 9 n.º 4 (vigor 1900-01-01). All mandatory elements are present. -/
def AnnouncementContent.complete (c : AnnouncementContent) : Bool :=
  c.interventionFeatures && c.executionPeriod && c.chargesAndConditions && c.adhesionPeriod && c.contactPoint

/-- Source: DL 258/2009 [anexo] art. 9 n.º 7 (vigor 1900-01-01). The periods may be shortened when the execution period of
a public-service work is incompatible with them and the work is publicised after completion for later access. -/
def art9ReductionAllowed (incompatibleWithServiceObligation publicisedAfterCompletion : Bool) : Bool :=
  incompatibleWithServiceObligation && publicisedAfterCompletion

/-- Source: DL 258/2009 [anexo] art. 9 n.º 3 (vigor 1900-01-01). The announcement is at the SIC at least 20 days before
works start (unless reduced under n.º 7). -/
def art9LeadOk (leadDays : Nat) (reduction : Bool) : Bool := 20 ≤ leadDays || reduction

/-- Source: DL 258/2009 [anexo] art. 9 n.º 5 (vigor 1900-01-01). The adhesion period is at least 15 days from the
announcement (unless reduced under n.º 7). -/
def art9AdhesionPeriodOk (periodDays : Nat) (reduction : Bool) : Bool := 15 ≤ periodDays || reduction

/-- Source: DL 258/2009 [anexo] art. 9 n.º 6 (vigor 1900-01-01). A company wanting to join must ask the promoter during
the adhesion period (`daysAfterAnnouncement ≤ periodDays`). -/
def art9RequestInTime (periodDays daysAfterAnnouncement : Nat) : Bool := daysAfterAnnouncement ≤ periodDays

/-- With the minimum lead (20) and minimum adhesion period (15), adhesion closes before the works start. -/
theorem min_periods_adhesion_closes_before_start (lead period : Nat) (h1 : 20 ≤ lead) (h2 : period = 15) :
    period ≤ lead := by omega

/-- The text sets no upper limit on the adhesion period: a 30-day adhesion period with a 20-day lead complies with
n.os 3 and 5 although adhesion stays open after the works start. -/
theorem adhesion_may_outlast_works :
    ∃ lead period : Nat, art9LeadOk lead false = true ∧ art9AdhesionPeriodOk period false = true ∧ lead < period :=
  ⟨20, 30, by decide, by decide, by decide⟩

/-! ## Article 13: right of access -/

/-- Source: DL 258/2009 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Art. 2 entities must ensure access to infrastructure they
hold or manage: the duty exists when the entity holds or manages it. -/
def art13AccessDuty (isArt2Entity holdsOrManages : Bool) : Bool := isArt2Entity && holdsOrManages

/-- Source: DL 258/2009 [anexo] art. 13 n.º 2 e 5 (vigor 1900-01-01). Access on equal, transparent and non-discriminatory
terms, with cost-oriented remuneration, except that cost orientation (art. 19) does not apply to infrastructure of local
authorities (n.º 4, 5). -/
def art13TermsLawful (municipalInfrastructure equal transparent nonDiscriminatory costOriented : Bool) : Bool :=
  equal && transparent && nonDiscriminatory && (municipalInfrastructure || costOriented)

/-- Source: DL 258/2009 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The access procedure takes at most 20 days from the
effective receipt of the request. -/
def art13ProcedureOnTime (daysFromReceipt : Nat) : Bool := daysFromReceipt ≤ 20

/-- Source: DL 258/2009 [anexo] art. 13 n.º 4 (vigor 1900-01-01). For infrastructure in the public or private domain of
local authorities only the art. 106 LCE taxa is due: any other charge, price or remuneration (in cents) must be zero. -/
def art13MunicipalChargesLawful (municipalInfrastructure : Bool) (otherCharges : Cents) : Bool :=
  !municipalInfrastructure || otherCharges == 0

/-- For municipal infrastructure, any other charge makes the charges unlawful, whatever the cost base. -/
theorem municipal_other_charges_unlawful (c : Cents) (h : c ≠ 0) :
    art13MunicipalChargesLawful true c = false := by
  simp [art13MunicipalChargesLawful, h]

/-! ## Article 16: refusal of access -/

/-- Source: DL 258/2009 [anexo] art. 16 n.º 1 (vigor 1900-01-01). After a refusal, any party may ask ICP-ANACOM for a
binding decision. -/
def art16MayRequestAfterRefusal (isPartyInvolved refused : Bool) : Bool := isPartyInvolved && refused

/-- Source: DL 258/2009 [anexo] art. 16 n.º 7 (vigor 1900-01-01). Before refusing, an art. 2 entity with doubts about a
ground of art. 15 may ask ICP-ANACOM to intervene. -/
def art16MayRequestBeforeRefusal (isArt2Entity doubtAboutGround : Bool) : Bool := isArt2Entity && doubtAboutGround

/-- Source: DL 258/2009 [anexo] art. 16 n.º 2 (vigor 1900-01-01). The request identifies the infrastructure, its route and
main use, and other relevant elements. -/
def art16RequestComplete (identifiesInfrastructure route mainUse : Bool) : Bool :=
  identifiesInfrastructure && route && mainUse

/-- Source: DL 258/2009 [anexo] art. 16 n.º 3 (vigor 1900-01-01). ICP-ANACOM must hear the holder, the sectoral regulator
if there is one, and, if the request came from a third party, the requester. -/
def art16HearingsDone (regulatorExists requestByThirdParty holderHeard regulatorHeard requesterHeard : Bool) : Bool :=
  holderHeard && (!regulatorExists || regulatorHeard) && (!requestByThirdParty || requesterHeard)

/-- Source: DL 258/2009 [anexo] art. 16 n.º 4 (vigor 1900-01-01). The regulator has 15 days (not extendable); silence is a
favourable opinion (`approved`). -/
def art16RegulatorOpinion (opinion : Option (Nat × Bool)) (elapsed : Nat) : Decision := tacitDecision 15 opinion elapsed

/-- Source: DL 258/2009 [anexo] art. 16 n.º 5 (vigor 1900-01-01). A decision wholly or partly contrary to the opinion needs
specific reasons. -/
def art16MustGiveReasons (opinion : Decision) (followsOpinionFully : Bool) : Bool :=
  mustGiveSpecificReasons opinion followsOpinionFully

/-- A decision contrary to the regulator's mere silence still needs specific reasons (silence counts as a favourable
opinion). -/
theorem silence_then_contrary_needs_reasons :
    art16MustGiveReasons (art16RegulatorOpinion none 16) false = true := by decide

/-! ## Article 18: access rules and conditions -/

/-- Source: DL 258/2009 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Minimum content (alíneas a) to h)) of the access rules
published at the SIC ("entre outros"). -/
structure AccessRules where
  addresseeAndContacts : Bool
  requestElements : Bool
  accessPeriodsAndRenewal : Bool
  standardContractConditionsAndForms : Bool
  remunerationConditions : Bool
  technicalInstructions : Bool
  sanctions : Bool
  otherConditions : Bool

/-- Source: DL 258/2009 [anexo] art. 18 n.º 1 (vigor 1900-01-01). All listed elements present. -/
def AccessRules.complete (r : AccessRules) : Bool :=
  r.addresseeAndContacts && r.requestElements && r.accessPeriodsAndRenewal && r.standardContractConditionsAndForms &&
  r.remunerationConditions && r.technicalInstructions && r.sanctions && r.otherConditions

/-- Source: DL 258/2009 [anexo] art. 18 n.º 2 e 3 (vigor 1900-01-01). Rules set by concessionaires need the grantor's
approval within 20 days of receipt, tacitly granted if exceeded. -/
def art18Approval (isConcessionaire : Bool) (decision : Option (Nat × Bool)) (elapsed : Nat) : Decision :=
  if isConcessionaire then tacitDecision 20 decision elapsed else .approved

/-! ## Article 19: remuneration -/

/-- Source: DL 258/2009 [anexo] art. 19 n.º 1 (vigor 1900-01-01). The cost base to which remuneration is oriented:
construction, maintenance, repair and improvement costs. -/
def art19CostBase (construction maintenance repair improvement : Cents) : Cents :=
  construction + maintenance + repair + improvement

/-- Source: DL 258/2009 [anexo] art. 19 n.º 1 e 2 (vigor 1900-01-01). The cost-orientation rule applies to infrastructure
of art. 2 entities except public ITUR (art. 34); art. 13 n.º 5 also excludes municipal infrastructure. -/
def art19CostRuleApplies (publicITUR municipalInfrastructure : Bool) : Bool := !publicITUR && !municipalInfrastructure

/-- Who is asking ICP-ANACOM. -/
inductive Requester
  | electronicCommunicationsCompany
  | art2Entity
  | other
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 19 n.º 3 (vigor 1900-01-01). On request of a company or an art. 2 entity ICP-ANACOM
must assess, in a concrete case, the adequacy of the remuneration asked. -/
def art19MayRequestAssessment (r : Requester) : Bool := r != .other

/-- Source: DL 258/2009 [anexo] art. 19 n.º 5 (vigor 1900-01-01). When the holder is regulated, ICP-ANACOM must consult the
sectoral regulator, which has 15 days; silence is a favourable opinion. -/
def art19RegulatorOpinion (holderRegulated : Bool) (opinion : Option (Nat × Bool)) (elapsed : Nat) : Decision :=
  if holderRegulated then tacitDecision 15 opinion elapsed else .approved

/-- Source: DL 258/2009 [anexo] art. 19 n.º 6 (vigor 1900-01-01). A decision wholly or partly contrary to the opinion needs
specific reasons. -/
def art19MustGiveReasons (opinion : Decision) (followsOpinionFully : Bool) : Bool :=
  mustGiveSpecificReasons opinion followsOpinionFully

/-! ## Article 20: access requests -/

/-- Source: DL 258/2009 [anexo] art. 20 n.º 2 (vigor 1900-01-01). A request must be answered within 20 days of effective
receipt; if no express decision is given by then, the request is deemed accepted. -/
def art20RequestOutcome (decision : Option (Nat × Bool)) (elapsed : Nat) : Decision := tacitDecision 20 decision elapsed

/-- Source: DL 258/2009 [anexo] art. 20 n.º 3 (vigor 1900-01-01). After deferral the company must complete installation
within four months (from the deferral date) or the right of access lapses. `completedOn` is the completion date. -/
def art20AccessLapsed (deferral : Date) (completedOn : Option Date) (today : Date) : Bool :=
  match completedOn with
  | some c => !(c ≤ addMonths deferral 4)
  | none => addMonths deferral 4 < today

/-! ## Article 22: use of infrastructure -/

/-- Source: DL 258/2009 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Without prejudice to contractual conditions, replacing
equipment by more advanced equipment is allowed if the occupied capacity does not increase. -/
def art22ReplacementAllowed (newCapacity oldCapacity : Nat) : Bool := newCapacity ≤ oldCapacity

/-- Source: DL 258/2009 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Removal duty: elements unused and not foreseen to be used
in the following year must be removed at the company's cost when the infrastructure is needed by the holder/manager or
to house other companies' elements for which they showed interest. -/
def art22MustRemove (unused notForeseenWithinYear neededByHolder neededByInterestedCompany : Bool) : Bool :=
  unused && notForeseenWithinYear && (neededByHolder || neededByInterestedCompany)

/-- Source: DL 258/2009 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Literal reading: if the company has not removed, the
managing entity (or, with its agreement, the interested company) may remove within 30 days from the vacating request, at
its own cost. -/
def art22MayRemoveLiteral (companyRemoved : Bool) (daysSinceRequest : Nat) : Bool :=
  !companyRemoved && daysSinceRequest ≤ 30

/-- Source: DL 258/2009 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Alternative reading: the company has 30 days from the
request and only afterwards may the entity remove. -/
def art22MayRemoveAfterGrace (companyRemoved : Bool) (daysSinceRequest : Nat) : Bool :=
  !companyRemoved && 30 < daysSinceRequest

/-- The two readings of n.º 4 disagree on every day when the company has not removed. -/
theorem removal_readings_disjoint (d : Nat) :
    art22MayRemoveLiteral false d ≠ art22MayRemoveAfterGrace false d := by
  simp only [art22MayRemoveLiteral, art22MayRemoveAfterGrace, Bool.not_false, Bool.true_and]
  by_cases h : d ≤ 30 <;> simp [h, Nat.not_le.mp, Nat.not_lt.mpr]

/-- Source: DL 258/2009 [anexo] art. 22 n.º 7 (vigor 1900-01-01). For regulated holders the n.º 5 decision needs the sectoral
regulator's opinion within 15 days; silence is a favourable opinion. -/
def art22RegulatorOpinion (holderRegulated : Bool) (opinion : Option (Nat × Bool)) (elapsed : Nat) : Decision :=
  if holderRegulated then tacitDecision 15 opinion elapsed else .approved

/-- Source: DL 258/2009 [anexo] art. 22 n.º 8 (vigor 1900-01-01). A decision wholly or partly contrary to the opinion needs
specific reasons. -/
def art22MustGiveReasons (opinion : Decision) (followsOpinionFully : Bool) : Bool :=
  mustGiveSpecificReasons opinion followsOpinionFully

/-! ## Article 23: sharing -/

/-- Source: DL 258/2009 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Sharing agreements between companies (ducts, poles,
chambers, sites, resources) must be communicated to ICP-ANACOM within 10 days of being made. -/
def art23AgreementCommunicatedOnTime (daysAfterAgreement : Nat) : Bool := daysAfterAgreement ≤ 10

/-- Source: DL 258/2009 [anexo] art. 23 n.º 3 (vigor 1900-01-01). ICP-ANACOM may order sharing only if the infrastructure
cannot house other equipment, there is no viable alternative to new infrastructure for environmental, health/safety,
heritage, planning or townscape reasons, and sharing is technically viable and does not harm existing resources. -/
def art23MayOrderSharing (occupancyBlocks noViableAlternativeForProtectedReasons technicallyViable harmsExisting : Bool) : Bool :=
  occupancyBlocks && noViableAlternativeForProtectedReasons && technicallyViable && !harmsExisting

/-- Source: DL 258/2009 [anexo] art. 23 n.º 4 (vigor 1900-01-01). Addressees of the n.º 3 decisions: any art. 2 entity and
companies already installed in the infrastructure. -/
def art23ValidAddressee (isArt2Entity alreadyInstalledCompany : Bool) : Bool := isArt2Entity || alreadyInstalledCompany

/-! ## Article 24: cadastro -/

/-- Source: DL 258/2009 [anexo] art. 24 n.º 2 (vigor 1900-01-01). Minimum elements of the cadastro: location,
georeferencing, route and main use (a); main technical characteristics including size, type of infrastructure and of use
(b). -/
structure CadastroEntry where
  location : Bool
  georeferencing : Bool
  routeAndMainUse : Bool
  technicalCharacteristics : Bool

/-- Source: DL 258/2009 [anexo] art. 24 n.º 2 (vigor 1900-01-01). All minimum elements are present. -/
def CadastroEntry.complete (e : CadastroEntry) : Bool :=
  e.location && e.georeferencing && e.routeAndMainUse && e.technicalCharacteristics

/-- Source: DL 258/2009 [anexo] art. 24 n.º 1 (vigor 1900-01-01). The duty to hold a permanently updated, georeferenced
cadastro: it exists, has all minimum elements and is up to date. -/
def art24CadastroDutyMet (exists_ : Bool) (entry : CadastroEntry) (upToDate : Bool) : Bool :=
  exists_ && entry.complete && upToDate

/-- Source: DL 258/2009 [anexo] art. 24 n.º 4 (vigor 1900-01-01). Art. 2 entities must answer information requests, and
supply information on location and available capacity, within 10 days. -/
def art24InformationOnTime (daysAfterRequest : Nat) : Bool := daysAfterRequest ≤ 10

/-- Source: DL 258/2009 [anexo] art. 24 n.º 6 (vigor 1900-01-01). The right of access to infrastructure suitable for housing
networks does not depend on its being in the cadastro. -/
def art24AccessRightExists (suitableInfrastructure _inCadastro : Bool) : Bool := suitableInfrastructure

/-- Being in the cadastro or not changes nothing. -/
theorem access_independent_of_cadastro (s c : Bool) : art24AccessRightExists s c = art24AccessRightExists s (!c) := by
  simp [art24AccessRightExists]

/-- Source: DL 258/2009 [anexo] art. 24 n.º 7 (vigor 1900-01-01). For regulated holders the n.º 5 decision on inclusion
needs the sectoral regulator's opinion within 15 days; silence is a favourable opinion. -/
def art24RegulatorOpinion (holderRegulated : Bool) (opinion : Option (Nat × Bool)) (elapsed : Nat) : Decision :=
  if holderRegulated then tacitDecision 15 opinion elapsed else .approved

/-- Source: DL 258/2009 [anexo] art. 24 n.º 8 (vigor 1900-01-01). A decision wholly or partly contrary to the opinion needs
specific reasons. -/
def art24MustGiveReasons (opinion : Decision) (followsOpinionFully : Bool) : Bool :=
  mustGiveSpecificReasons opinion followsOpinionFully

/-! ## Articles 32 and 64: opposition to individual telecom infrastructure -/

/-- Opposition under the common rule of 32 n.º 3 / 64 n.º 1: allowed only if, within 60 days of the communication, the
owners installed a collective infrastructure giving the same services and technology (`installedAfterDays`), or the
building already has one. -/
def mayOpposeIndividual (installedAfterDays : Option Nat) (alreadyHasCollective sameServicesAndTechnology : Bool) : Bool :=
  sameServicesAndTechnology &&
    (alreadyHasCollective || match installedAfterDays with | some d => d ≤ 60 | none => false)

/-- Two thirds of the capital invested are represented by the opposing owners (at least two thirds). -/
def twoThirdsOfCapital (opposing total : Nat) : Bool := 2 * total ≤ 3 * opposing

/-- Opposition to the alteration by resolution: applies when the owners decided not to install, or the collective
infrastructure was not available after 60 days, and the cost of the alteration does not fall on them; then it needs
owners representing at least two thirds of the invested capital. -/
def oppositionToAlteration (notInstalledOrUnavailable costFallsOnOwners : Bool) (opposing total : Nat) : Bool :=
  notInstalledOrUnavailable && !costFallsOnOwners && twoThirdsOfCapital opposing total

/-- Source: DL 258/2009 [anexo] art. 32 n.º 3 (vigor 1900-01-01). Owners or administrations of building complexes can only
oppose an individual installation in cases a) or b). -/
def art32MayOpposeIndividual (installedAfterDays : Option Nat) (alreadyHasCollective sameServicesAndTechnology : Bool) :
    Bool :=
  mayOpposeIndividual installedAfterDays alreadyHasCollective sameServicesAndTechnology

/-- Source: DL 258/2009 [anexo] art. 32 n.º 4 (vigor 1900-01-01). Opposition to the alteration needs a resolution of owners
or condominiums representing at least two thirds of the invested capital. -/
def art32OppositionToAlteration (notInstalledOrUnavailable costFallsOnOwners : Bool) (opposing total : Nat) : Bool :=
  oppositionToAlteration notInstalledOrUnavailable costFallsOnOwners opposing total

/-- Source: DL 258/2009 [anexo] art. 64 n.º 1 (vigor 1900-01-01). Same rule for buildings (ITED): opposition only in cases
a) or b). -/
def art64MayOpposeIndividual (installedAfterDays : Option Nat) (alreadyHasCollective sameServicesAndTechnology : Bool) :
    Bool :=
  mayOpposeIndividual installedAfterDays alreadyHasCollective sameServicesAndTechnology

/-- Source: DL 258/2009 [anexo] art. 64 n.º 2 (vigor 1900-01-01). Opposition to the alteration needs a resolution of
condominiums representing at least two thirds of the invested capital. -/
def art64OppositionToAlteration (notInstalledOrUnavailable costFallsOnOwners : Bool) (opposing total : Nat) : Bool :=
  oppositionToAlteration notInstalledOrUnavailable costFallsOnOwners opposing total

/-- Source: DL 258/2009 [anexo] art. 64 n.º 3 (vigor 1900-01-01). The meeting of condominiums is called under the Código
Civil by the interested condominium or by the one representing the tenant or occupant who wants the service. -/
def art64MeetingConvenedByAllowedPerson (isInterestedCondominium representsTenantOrOccupant : Bool) : Bool :=
  isInterestedCondominium || representsTenantOrOccupant

/-- Source: DL 258/2009 [anexo] art. 64 n.º 4 (vigor 1900-01-01). A proposal reaching the administration after the meeting
was called is added to the agenda and notified at the latest five days before the meeting. -/
def art64AgendaNoticeOnTime (daysBeforeMeeting : Nat) : Bool := 5 ≤ daysBeforeMeeting

/-- Source: DL 258/2009 [anexo] art. 64 n.º 5 (vigor 1900-01-01). Dismantling of the individual infrastructure is mandatory
when, cumulatively, a collective one giving the same technology and services is installed and damage to third parties
caused by the installation is proven. -/
def art64MustDismantle (collectiveInstalledSame damageToThirdPartiesProven : Bool) : Bool :=
  collectiveInstalledSame && damageToThirdPartiesProven

/-- The two-thirds test is monotone in the opposing capital. -/
theorem two_thirds_monotone (a b total : Nat) (hab : a ≤ b) (h : twoThirdsOfCapital a total = true) :
    twoThirdsOfCapital b total = true := by
  simp only [twoThirdsOfCapital, decide_eq_true_eq] at *
  omega

/-- Exactly half of the capital is not enough, whenever there is any capital. -/
theorem half_is_not_enough (total : Nat) (h : 0 < total) : twoThirdsOfCapital (total / 2) total = false := by
  simp only [twoThirdsOfCapital, decide_eq_false_iff_not]
  omega

/-! ## Article 42: ITUR installer registration -/

/-- Source: DL 258/2009 [anexo] art. 42 n.º 1 (vigor 1900-01-01). Technicians of art. 41 b) must be registered with
ICP-ANACOM before working as ITUR installers. -/
def art42MayWorkAsInstaller (isArt41bTechnician registered : Bool) : Bool := !isArt41bTechnician || registered

/-- Source: DL 258/2009 [anexo] art. 42 n.º 2 (vigor 1900-01-01). Registration needs the enrolment form and proof of the
required qualifications. -/
def art42ApplicationComplete (enrolmentForm proofOfQualifications : Bool) : Bool := enrolmentForm && proofOfQualifications

/-- Source: DL 258/2009 [anexo] art. 42 n.º 3 (vigor 1900-01-01). A registration is valid three years; renewal interest must
reach ICP-ANACOM at least 30 days before the end, otherwise the registration lapses. Here: the last day to express it. -/
def art42RenewalDeadline (registered : Date) : Date := daysBefore (addMonths registered 36) 30

/-- Source: DL 258/2009 [anexo] art. 42 n.º 3 (vigor 1900-01-01). The registration has lapsed at `today`: the three years
are over and renewal interest was not given on or before the deadline. -/
def art42Lapsed (registered : Date) (renewalExpressedOn : Option Date) (today : Date) : Bool :=
  addMonths registered 36 < today &&
    match renewalExpressedOn with
    | some r => !(r ≤ art42RenewalDeadline registered)
    | none => true

/-- A request made on the last day of validity is too late: for a registration of 15 Jan 2020 (valid until 15 Jan 2023),
the deadline is 16 Dec 2022 and a request on 17 Dec 2022 lapses it. -/
theorem art42_cliff :
    art42Lapsed ⟨2020, 1, 15⟩ (some ⟨2022, 12, 16⟩) ⟨2023, 1, 16⟩ = false ∧
    art42Lapsed ⟨2020, 1, 15⟩ (some ⟨2022, 12, 17⟩) ⟨2023, 1, 16⟩ = true := by decide

/-! ## Articles 46 to 49: ITUR training entities -/

/-- Source: DL 258/2009 [anexo] art. 46 n.º 1 (vigor 1900-01-01). ICP-ANACOM registers the entity within 90 days of
receiving the complete request. -/
def art46RegistrationOnTime (daysAfterRequest : Nat) : Bool := daysAfterRequest ≤ 90

/-- Source: DL 258/2009 [anexo] art. 46 n.º 3 (vigor 1900-01-01). The registered entity must start
activity within six months of the registration. -/
def art46StartedInTime (registered started : Date) : Bool :=
  decide (started ≤ Law.Prazos.passaFim (Law.Prazos.addMonths registered 6))

/-- Registered on 12 October 2025: the six months end on Sunday, 12 April 2026, so a start on Monday
the 13th is in time. -/
example : art46StartedInTime ⟨2025, 10, 12⟩ ⟨2026, 4, 13⟩ = true ∧
    art46StartedInTime ⟨2025, 10, 12⟩ ⟨2026, 4, 14⟩ = false := by
  decide +kernel

/-- Source: DL 258/2009 [anexo] art. 46 n.º 4 (vigor 1900-01-01). The registration lasts three years, then ICP-ANACOM
reassesses the conditions: the reassessment date. -/
def art46ReassessmentDate (registered : Date) : Date := addMonths registered 36

/-- Source: DL 258/2009 [anexo] art. 47 (vigor 1900-01-01). Facts on an ITUR training entity relevant for revocation. -/
structure TrainerFacts where
  art45RequirementsHold : Bool
  startedWithinSixMonths : Bool     -- `art46StartedInTime`; `true` while the six months run
  activityCeasedSince : Option Date -- `none`: active
  today : Date                      -- the day the cessation ended, or the current day
  violated49a : Bool
  violated49b : Bool
  violated49c : Bool

/-- Source: DL 258/2009 [anexo] art. 47 (vigor 1900-01-01). ICP-ANACOM must revoke the registration when a requirement of
art. 45 no longer holds (a), the entity did not start in time or ceased activity for more than 12 months (b), or it
violated art. 49 a), b) or c) (c). -/
def art47Revocable (f : TrainerFacts) : Bool :=
  !f.art45RequirementsHold || !f.startedWithinSixMonths ||
  f.activityCeasedSince.any (fun d => decide (Law.Prazos.addMonths d 12 < f.today)) ||
  f.violated49a || f.violated49b || f.violated49c

/-- Ceased on 10 January 2025: a ground from 11 January 2026 on. -/
example : [10, 11].map (fun d => art47Revocable
    ⟨true, true, some ⟨2025, 1, 10⟩, ⟨2026, 1, d⟩, false, false, false⟩) = [false, true] := by
  decide

/-- Source: DL 258/2009 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Changes to registration elements must be communicated to
ICP-ANACOM within 30 days of occurring. -/
def art48ChangeCommunicatedOnTime (daysAfterChange : Nat) : Bool := daysAfterChange ≤ 30

/-- Source: DL 258/2009 [anexo] art. 48 n.º 2 (vigor 1900-01-01). The declaration of art. 45 n.º 2 b) must be delivered every
year: the number of years of a registration without it must be zero. -/
def art48AnnualDeclarationMet (yearsWithoutDeclaration : Nat) : Bool := yearsWithoutDeclaration == 0

/-- Source: DL 258/2009 [anexo] art. 49 (vigor 1900-01-01). Which ITUR training-entity obligations were breached (a) to e)). -/
structure ItuTrainerBreaches where
  a : Bool
  b : Bool
  c : Bool
  d : Bool
  e : Bool

/-- Source: DL 258/2009 [anexo] art. 49 (vigor 1900-01-01). All obligations are fulfilled. -/
def ItuTrainerBreaches.compliant (v : ItuTrainerBreaches) : Bool := !(v.a || v.b || v.c || v.d || v.e)

/-- Source: DL 258/2009 [anexo] art. 49 e) (vigor 1900-01-01). Information on trainees is given within 15 days after the end
of the course. -/
def art49InformationOnTime (daysAfterCourseEnd : Nat) : Bool := daysAfterCourseEnd ≤ 15

/-- Breaching only obligations d) or e) of art. 49 is never a ground for revocation under art. 47 c). -/
theorem breach_d_e_not_revocation_ground (v : ItuTrainerBreaches) (f : TrainerFacts)
    (h1 : f.violated49a = v.a) (h2 : f.violated49b = v.b) (h3 : f.violated49c = v.c)
    (ha : v.a = false) (hb : v.b = false) (hc : v.c = false)
    (hreq : f.art45RequirementsHold = true) (hs : f.startedWithinSixMonths = true)
    (hm : ∀ d, f.activityCeasedSince = some d → ¬ Law.Prazos.addMonths d 12 < f.today) :
    art47Revocable f = false := by
  have hi : f.activityCeasedSince.any
      (fun d => decide (Law.Prazos.addMonths d 12 < f.today)) = false := by
    cases h : f.activityCeasedSince with
    | none => rfl
    | some d => simp [hm d h]
  simp [art47Revocable, h1, h2, h3, ha, hb, hc, hreq, hs, hi]

/-! ## Article 50: alteration of private ITUR -/

/-- Source: DL 258/2009 [anexo] art. 50 n.º 1 (vigor 1900-01-01). Altering private ITUR must be preceded by a simplified
technical project by a qualified designer, executed by a qualified installer, per the ITUR manual. -/
def art50PrerequisitesMet (simplifiedProject designerQualified installerQualified followsManual : Bool) : Bool :=
  simplifiedProject && designerQualified && installerQualified && followsManual

/-- Source: DL 258/2009 [anexo] art. 50 n.º 2 (vigor 1900-01-01). Designer and installer issue terms of responsibility and
deliver them to the owner or administration, to the requesting owners/tenants/users and to ICP-ANACOM within 10 days of
completion. -/
def art50TermsDelivered (daysAfterCompletion : Nat) (toOwner toRequesters toAnacom : Bool) : Bool :=
  daysAfterCompletion ≤ 10 && toOwner && toRequesters && toAnacom

/-! ## Article 52: conformity of equipment -/

/-- Who answers for the conformity of ITUR equipment. -/
inductive Responsible
  | manufacturer
  | euRepresentative
  | directImporter
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 52 n.º 1 e 2 (vigor 1900-01-01). The manufacturer, or its representative established
in the EU, demonstrates conformity; if neither is established in the EU, the person making the direct import. -/
def art52Responsible (manufacturerInEU hasEURepresentative : Bool) : Responsible :=
  if manufacturerInEU then .manufacturer else if hasEURepresentative then .euRepresentative else .directImporter

/-- Source: DL 258/2009 [anexo] art. 52 n.º 3 (vigor 1900-01-01). Information must be kept available to ICP-ANACOM for at
least 10 years after the last unit was placed on the market. -/
def art52RetentionSufficient (lastUnitPlaced keptUntil : Date) : Bool := addMonths lastUnitPlaced 120 ≤ keptUntil

/-! ## Articles 67 and 68: ITED designers -/

/-- Source: DL 258/2009 [anexo] art. 67 n.º 1 (vigor 1900-01-01). Attributes of a person who wants to be an ITED designer. -/
structure DesignerCandidate where
  isEngineerOrTechnicalEngineer : Bool
  registeredInProfessionalBody : Bool
  bodyConsidersQualified : Bool
  hasTechnicalTraining : Bool
  registeredAtAnacomOnEntryIntoForce : Bool
  isLegalPerson : Bool

/-- Source: DL 258/2009 [anexo] art. 67 n.º 1 a) (vigor 1900-01-01). Engineers and technical engineers registered in a
professional body that considers them qualified. -/
def DesignerCandidate.qualifiedA (c : DesignerCandidate) : Bool :=
  c.isEngineerOrTechnicalEngineer && c.registeredInProfessionalBody && c.bodyConsidersQualified

/-- Source: DL 258/2009 [anexo] art. 67 n.º 1 b) (vigor 1900-01-01). Technicians with the listed training who were registered
at ICP-ANACOM on the entry into force of the decree-law. -/
def DesignerCandidate.qualifiedB (c : DesignerCandidate) : Bool :=
  c.hasTechnicalTraining && c.registeredAtAnacomOnEntryIntoForce

/-- Source: DL 258/2009 [anexo] art. 67 n.º 1 c) (vigor 1900-01-01). Legal persons with the collaboration of at least one
engineer or technical engineer meeting a). -/
def DesignerCandidate.qualifiedC (c : DesignerCandidate) (collaborators : List DesignerCandidate) : Bool :=
  c.isLegalPerson && collaborators.any DesignerCandidate.qualifiedA

/-- Source: DL 258/2009 [anexo] art. 67 n.º 2 (vigor 1900-01-01). A designer qualified only under b) may subscribe projects
for buildings with a budget estimate up to class 2 of building permits; those under a) or c) are not limited here. -/
def art67MaySubscribe (c : DesignerCandidate) (collaborators : List DesignerCandidate) (buildingClass : Nat) : Bool :=
  c.qualifiedA || c.qualifiedC collaborators || (c.qualifiedB && buildingClass ≤ 2)

/-- A designer qualified only under b) cannot subscribe projects above class 2. -/
theorem b_only_limited_to_class_2 (c : DesignerCandidate) (col : List DesignerCandidate) (k : Nat)
    (hb : c.qualifiedB = true) (ha : c.qualifiedA = false) (hc : c.qualifiedC col = false) (hk : 3 ≤ k) :
    art67MaySubscribe c col k = false := by
  simp [art67MaySubscribe, ha, hc, hb, Nat.not_le.mpr (by omega : 2 < k)]

/-- Source: DL 258/2009 [anexo] art. 68 n.º 1 e 2 (vigor 1900-01-01). Technicians of art. 67 b) are subject to registration
renewal; each registration lasts three years and is renewable for equal periods, otherwise it lapses. After `renewals`
renewals it is valid until 36 * (renewals + 1) months after the first registration. -/
def art68ValidUntil (first : Date) (renewals : Nat) : Date := addMonths first (36 * (renewals + 1))

/-- Source: DL 258/2009 [anexo] art. 68 n.º 2 (vigor 1900-01-01). The registration has lapsed at `today` if its current
period is over. -/
def art68Lapsed (first : Date) (renewals : Nat) (today : Date) : Bool := art68ValidUntil first renewals < today

/-! ## Article 79: ITED training entities -/

/-- Source: DL 258/2009 [anexo] art. 79 (vigor 1900-01-01). Which ITED training-entity obligations were breached (a) to e). -/
structure ItedTrainerBreaches where
  a : Bool
  b : Bool
  c : Bool
  d : Bool
  e : Bool

/-- Source: DL 258/2009 [anexo] art. 79 (vigor 1900-01-01). All obligations are fulfilled. -/
def ItedTrainerBreaches.compliant (v : ItedTrainerBreaches) : Bool := !(v.a || v.b || v.c || v.d || v.e)

/-- Source: DL 258/2009 [anexo] art. 79 e) (vigor 1900-01-01). Information on trainees is given within 15 days after the
request of ICP-ANACOM (not after the end of the course, as in art. 49 e)). -/
def art79InformationOnTime (daysAfterRequest : Nat) : Bool := daysAfterRequest ≤ 15

end Law.Acts.DL_258_2009.P001
