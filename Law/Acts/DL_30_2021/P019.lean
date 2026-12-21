import Law.Common

/-!
# DL 30/2021 — Mineral deposits (geological resources), batch 019

## Articles formalized ([decreto])
* art. 4 (what counts as a mineral deposit: n.º 1 economic-interest test, n.º 2 listed occurrences, n.º 3
  deposits from mining operations).
* art. 5 (qualification/disqualification: public consultation ≥ 30 days, DGEG opinion within 20 days,
  disqualification effective against a contract in force only on its extinction).
* art. 6 (public participation: 30-day floor for State tenders for prospecting and for concessions, AIA
  absorption, newspapers, ≥ 1 clarification session per municipality and parish with ≥ 20 days' notice).
* art. 7 (electronic platform; e-mail fallback when unavailable; insertion within 5 days).
* art. 10 (prior evaluation: screening within 10 days, correction ≤ 20 days once, refusal within 10 days,
  hearing before liminary rejection, consultation 20 days, area change 10/20 days, discussion ≥ 20 days,
  area unavailable afterwards, tender on incompatible overlapping requests).
* art. 11 (prior-evaluation contract: 20/20 days, lapse after 50 days, one per applicant per NUTS II,
  ≥ 30 days' notice before term, lapse of the preference).
* art. 12 (where prospecting works are forbidden or need express annual approval; 1 km perimeter).
* art. 14 (prospecting request: consultations within 10 days, 30-day opinion suspendable once ≤ 20 days,
  silence = non-opposition, binding opinions, 2-year self-binding, municipal unfavourable opinion,
  forced area exclusion, IGT non-conformity, 20 days to accept/withdraw, 10 days to delimit,
  participation ≥ 20 working days).
* art. 15 (minimum contract content a)–o), 30 days to define, accept/counter-proposal 30/30, 10 days to submit).
* art. 17 (tender areas exclude protected networks; non-binding opinions save legal non-conformity;
  30-day reanalysis; strategic environmental assessment dispenses n.º 2 and n.º 6; 20 days to submit).
* art. 19 (contract minimum content = art. 15 n.º 1; lapse after 50 days for causes imputable to the applicant;
  compensation = direct costs on public-interest refusal of the concession).
* art. 20 (works start within 6 months unless the contract says otherwise; work-programme timeline).
* art. 23 (transfer of contractual position; "controlo" thresholds; financing-entity exception;
  name change notified within 15 days).
* art. 24 (lapse causes, automatic vs declared lapse, 3-month renewal window, hearing ≥ 30 days,
  30-day opinion).
* art. 25 (experimental exploitation: extra rejection grounds, AIA consultation within 10 days, no exploitation
  charges unless a concession follows, then charges for the experimental period paid over as many years).
* art. 26 (experimental contract: 30 days; initial term plus extensions ≤ 5 years).
* art. 27 (concession to the discoverer conditional on favourable (or conditionally favourable) AIA;
  right to request lapses 2 years after the contracts end).

## Modelling choices and readings
* Periods are counted in whatever unit the statute names; "dias" not marked "úteis" are passed in as plain day
  counts (the CPA counting rules are not re-modelled here). art. 14 n.º 18 is the only "dias úteis" period.
* Judgment inputs ("relevante interesse económico", "motivos imputáveis", "razões de interesse público",
  aptness of silica sands) are `Bool` inputs.
* art. 4 n.º 2: the listed occurrences are deposits without the n.º 1 economic-interest test (only c) carries
  its own aptness condition); the silica > 90 % figure is an example ("nomeadamente"), not a threshold.
* art. 10 n.º 3: if a document is missing and cannot be supplied ex officio the outcome is correction
  (a)); liminary rejection (b)) is checked on the instructed file. This ordering is a reading.
* art. 12 n.º 2: the approval perimeter is 1 000 m unless another one is fixed; the fixed value is an input.
* art. 23 n.º 5: "pelo menos metade" encoded as `2 * part ≥ total`.
* art. 11 n.º 5 / art. 27 n.º 3 timing in whole months after the contract term.

## Notes (not findings)
* art. 14 n.º 9 and n.º 10 both allow a coordination conference, n.º 9 "por decisão da DGEG", n.º 10 "com a
  concordância das entidades envolvidas". Both are permissive; n.º 9 already allows it without consent, so
  n.º 10 adds nothing (`conference_n10_implies_n9`). Likely a drafting overlap from Lei 10/2022.
* art. 14 n.º 14 refers to "indeferimento previsto na alínea a) do n.º 10"; n.º 10 has no alíneas — the
  refusal is in n.º 11 a). Harmless: the conference power exists anyway under n.º 9.
* art. 6 n.º 9 makes "o requerente" promote sessions "em todos os casos de atribuição de direitos de prospeção
  e pesquisa", which in a State tender has no applicant before award; not modelled further.
* art. 24 n.º 1 c) makes the prospecting contract lapse on the mere *request* of experimental exploitation or
  a concession; encoded as written.
* Participation floors differ by procedure: 20 days (art. 10 n.º 11, prior evaluation), 20 working days
  (art. 14 n.º 18, prospecting on request), 30 days (art. 6 n.º 6, State tender / concession)
  (`participation_floors`).

## Findings
* `prior_eval_window_conflict`: depends on the reading. Art. 11 n.º 5 says that «A preferência
  decorrente dos direitos de avaliação prévia caduca» if the rights are not requested «no prazo de
  um ano após o termo da vigência do contrato»; art. 27 n.º 3 (wording of Lei 10/2022) says that «O
  direito a requerer a concessão caduca no prazo de dois anos após o termo dos contratos», and n.º 1
  includes the holders of a prior evaluation. No provision says whether the two are the same right.
  - they are the same right, with two periods: between one and two years after the term it has
    lapsed under art. 11 and still exists under art. 27, which keeps the area unavailable;
  - they are two rights, the preference over others and the right to request the concession, each
    with its own period. No defect.
* art. 17 n.º 4: «A desconformidade com instrumentos de gestão territorial não impede a prossecução
  do procedimento nos termos previstos no n.º 12 do artigo 14.º». Only the wrong reference is
  claimed: n.º 12 is about the opinions of the municipalities, and the rule with the same words is
  n.º 13. Two effects are not claimed: that the written declaration of the competent entities is no
  longer needed (n.º 13 asks for it, and it is the rule that applies, `art17n4Intended`), and that
  an unfavourable opinion of a municipality forces the exclusion of the area (art. 17 n.º 3: it «não
  é vinculativa», save for legal non-conformity). `art17_n4_readings_differ` only shows what the
  reference to the letter would change.

## Left out
Lists of contract clauses beyond the minimum checklist of art. 15 n.º 1 (n.º 2–3, art. 26 n.º 1–2 are
optional/minimum lists checked only for the duration cap); platform features of art. 7 n.º 2–5; Annexes I–IV.
-/

namespace Law.Acts.DL_30_2021.P019

open Law

/-! ## Art. 4 — mineral deposits -/

/-- Categories of art. 4 n.º 2. -/
inductive ListedKind
  | rareEarthsGems       -- a)
  | industrialMinerals   -- b)
  | silicaSands          -- c)
  | specialClays         -- d)
  | evaporites           -- e)
  deriving DecidableEq, Repr

structure Occurrence where
  /-- substances usable to obtain metals, semimetals, non-metals or radioactive substances (n.º 1) -/
  n1Substance : Bool
  /-- "relevante interesse económico" (n.º 1) -/
  relevantEconomicInterest : Bool
  /-- listed in n.º 2 -/
  listed : Option ListedKind
  /-- silica sands apt for a use other than civil construction (n.º 2 c)) -/
  silicaAptNonConstruction : Bool
  /-- results from deposition of materials of mining operations under this DL or DL 10/2010 (n.º 3) -/
  fromMiningDeposition : Bool
  /-- "interesse económico" (n.º 3, not "relevante") -/
  economicInterest : Bool

/-- Source: DL 30/2021 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Listed occurrences; c) only if apt for non-construction use. -/
def listedDeposit (o : Occurrence) : Bool :=
  match o.listed with
  | some .silicaSands => o.silicaAptNonConstruction
  | some _ => true
  | none => false

/-- Source: DL 30/2021 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Economic-interest deposits. -/
def n1Deposit (o : Occurrence) : Bool := o.n1Substance && o.relevantEconomicInterest

/-- Source: DL 30/2021 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Mining-deposition deposits of n.º 1/2 substances. -/
def n3Deposit (o : Occurrence) : Bool :=
  o.fromMiningDeposition && o.economicInterest && (o.n1Substance || listedDeposit o)

/-- Source: DL 30/2021 [decreto] art. 4 (vigor 1900-01-01). Mineral deposit under n.º 1, n.º 2 or n.º 3. -/
def isMineralDeposit (o : Occurrence) : Bool := n1Deposit o || listedDeposit o || n3Deposit o

/-- A listed n.º 2 occurrence (other than silica sands) is a deposit even with no economic interest. -/
theorem listed_needs_no_economic_interest (o : Occurrence) (k : ListedKind) (hk : k ≠ .silicaSands)
    (h : o.listed = some k) : isMineralDeposit o = true := by
  cases k <;> simp_all [isMineralDeposit, listedDeposit]

/-! ## Art. 5 — qualification and disqualification -/

/-- Source: DL 30/2021 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Minimum public consultation (days). -/
def qualifConsultMinDays : Nat := 30

/-- Source: DL 30/2021 [decreto] art. 5 n.º 3 (vigor 1900-01-01). DGEG opinion after the consultation (days). -/
def qualifOpinionDays : Nat := 20

/-- Source: DL 30/2021 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Valid consultation: published on Participa.pt
and lasting ≥ 30 days; applies to disqualification via n.º 4. -/
def qualifConsultOk (onParticipa : Bool) (days : Nat) : Bool := onParticipa && decide (qualifConsultMinDays ≤ days)

/-- Source: DL 30/2021 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Disqualification is effective against a
contract conferring rights only once that contract is extinct. -/
def disqualEffectiveAgainst (contractInForce contractExtinct : Bool) : Bool := !contractInForce || contractExtinct

/-! ## Art. 6 — public participation -/

inductive Proc
  | priorEvaluation | prospectingRequest | prospectingStateTender | experimental | concession
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 6 n.º 6 (vigor 2022-01-13). Statutory floor of the participation period
under art. 6 (0 = only the DGEG-fixed period of n.º 5). -/
def art6MinDays : Proc → Nat
  | .prospectingStateTender => 30
  | .concession => 30
  | _ => 0

/-- Source: DL 30/2021 [decreto] art. 6 n.º 11 (vigor 2022-01-13). When an AIA takes place, participation is
exercised there (art. 6 floor not separately applied); otherwise the n.º 6 floor applies. -/
def participationOk (p : Proc) (aia : Bool) (days : Nat) : Bool := aia || decide (art6MinDays p ≤ days)

/-- Source: DL 30/2021 [decreto] art. 6 n.º 8 (vigor 2022-01-13). Applicant publishes in two newspapers
(one national, one regional) for concessions. -/
def newspapersRequired (p : Proc) : Bool := p == .concession

/-- Source: DL 30/2021 [decreto] art. 6 n.º 9 (vigor 2022-01-13). Clarification sessions required for
prospecting and concessions. -/
def sessionsRequired : Proc → Bool
  | .prospectingRequest | .prospectingStateTender | .concession => true
  | _ => false

/-- Source: DL 30/2021 [decreto] art. 6 n.º 9 (vigor 2022-01-13). Minimum notice of a session (days). -/
def sessionNoticeDays : Nat := 20

/-- Source: DL 30/2021 [decreto] art. 6 n.º 9 (vigor 2022-01-13). Each covered municipality and parish
(list of session counts and notice given) has ≥ 1 session announced ≥ 20 days ahead. -/
def sessionsOk (p : Proc) (perLocality : List (Nat × Nat)) : Bool :=
  !sessionsRequired p || perLocality.all fun (n, notice) => decide (1 ≤ n) && decide (sessionNoticeDays ≤ notice)

/-! ## Art. 7 — electronic platform -/

inductive Channel | platform | email
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 7 n.º 6 (vigor 1900-01-01). E-mail to DGEG when the platform is
temporarily unavailable. -/
def channel (platformAvailable : Bool) : Channel := if platformAvailable then .platform else .email

/-- Source: DL 30/2021 [decreto] art. 7 n.º 7 (vigor 1900-01-01). DGEG inserts e-mailed elements within 5 days
after the unavailability ends. -/
def insertionOnTime (daysAfterCessation : Nat) : Bool := decide (daysAfterCessation ≤ 5)

/-! ## Art. 10 — prior evaluation -/

/-- Source: DL 30/2021 [decreto] art. 10 n.º 3 (vigor 2022-01-13). DGEG screening deadline (days). -/
def screeningDays : Nat := 10

inductive Screening | correction | liminaryRejection | proceed
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 10 n.º 3 (vigor 2022-01-13). Outcome of screening: a) correction when
a required document is missing and cannot be supplied ex officio; b) liminary rejection on any of i)–iv). -/
def screen (missingDoc suppliableExOfficio illegal notViable noCapacity publicInterest : Bool) : Screening :=
  if missingDoc && !suppliableExOfficio then .correction
  else if illegal || notViable || noCapacity || publicInterest then .liminaryRejection
  else .proceed

/-- Source: DL 30/2021 [decreto] art. 10 n.º 4 (vigor 2022-01-13). Correction period fixed by DGEG,
notified once, at most 20 days. -/
def correctionPeriodOk (fixedDays timesNotified : Nat) : Bool := decide (fixedDays ≤ 20) && timesNotified == 1

/-- Source: DL 30/2021 [decreto] art. 10 n.º 5 (vigor 2022-01-13). Refusal within 10 days of the end of the
correction period when elements are missing or deficient. -/
def refusalDue (complied : Bool) : Bool := !complied
def refusalDays : Nat := 10

/-- Source: DL 30/2021 [decreto] art. 10 n.º 6 (vigor 2022-01-13). Liminary rejection is valid only after
hearing the applicant (CPA). -/
def liminaryRejectionValid (heard : Bool) : Bool := heard

/-- Source: DL 30/2021 [decreto] art. 10 n.º 7 (vigor 2022-01-13). Presumption of proper instruction. -/
def presumedInstructed (rejected refused : Bool) : Bool := !rejected && !refused

/-- Source: DL 30/2021 [decreto] art. 10 n.º 8 (vigor 2022-01-13). Consulted entities and municipalities
answer within 20 days (only for areas under easements/restrictions/conditions). -/
def priorEvalConsultDays : Nat := 20

/-- Source: DL 30/2021 [decreto] art. 10 n.º 10 (vigor 2022-01-13). DGEG communicates the altered area within
10 days; the applicant accepts or withdraws within 20 days. -/
def areaChangeNoticeDays : Nat := 10
def areaChangeReplyDays : Nat := 20

/-- Source: DL 30/2021 [decreto] art. 10 n.º 11 (vigor 2022-01-13). Public discussion lasts ≥ 20 days. -/
def priorEvalDiscussionMinDays : Nat := 20

/-- Source: DL 30/2021 [decreto] art. 10 n.º 12 (vigor 2022-01-13). Area still available for new requests
iff the participation period has not ended. -/
def areaAvailable (participationEnded : Bool) : Bool := !participationEnded

/-- Source: DL 30/2021 [decreto] art. 10 n.º 13 (vigor 2022-01-13). Tender required for overlapping,
same-object, mutually incompatible prior-evaluation requests on available areas. -/
def tenderRequired (available overlap sameObject incompatible : Bool) : Bool :=
  available && overlap && sameObject && incompatible

/-! ## Art. 11 — prior-evaluation contract -/

/-- Source: DL 30/2021 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Draft contract within 20 days after
participation; applicant comments within 20 days. -/
def draftContractDays : Nat := 20
def draftCommentDays : Nat := 20

/-- Source: DL 30/2021 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Procedure lapses if the contract is not
signed within 50 days of sending the draft. -/
def priorEvalLapsed (daysSinceDraft : Nat) (signed : Bool) : Bool := !signed && decide (50 < daysSinceDraft)

/-- Source: DL 30/2021 [decreto] art. 11 n.º 3 (vigor 1900-01-01). At most one proposal/contract per applicant
per NUTS II region of the mainland: a new one is allowed iff the applicant has none in that region. -/
def newPriorEvalAllowed (existingInSameNuts : Nat) : Bool := existingInSameNuts == 0

/-- Source: DL 30/2021 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Holder's notice ≥ 30 days before term. -/
def priorEvalNoticeOk (daysBeforeTerm : Nat) : Bool := decide (30 ≤ daysBeforeTerm)

/-- Source: DL 30/2021 [decreto] art. 11 n.º 5 (vigor 1900-01-01). The preference lapses without timely
notice, or if no request is filed within one year (12 months) after the contract term. -/
def priorEvalPreferenceLapsed (noticeOk : Bool) (requestFiled : Bool) (monthsAfterTerm : Nat) : Bool :=
  !noticeOk || (!requestFiled && decide (12 ≤ monthsAfterTerm))

/-! ## Art. 12 — where prospecting works may be done -/

inductive Spot
  | bedOrBanks             -- leito e margens das águas superficiais
  | interdictionPerimeter  -- identified under art. 14 n.º 6 and accepted by DGEG
  | exclusionPerimeter     -- fixed by DGEG under n.º 3
  | ordinary
  deriving DecidableEq, Repr

inductive WorksStatus | forbidden | needsAnnualApproval | allowed
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Default perimeter around settlements (m). -/
def settlementPerimeterM : Nat := 1000

/-- Source: DL 30/2021 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Works status; within the settlement
perimeter (1 km or another fixed) works need express approval in the annual work programme.
Also encodes n.º 3 (exclusion perimeters). -/
def worksStatus (s : Spot) (distToSettlementM : Nat) (otherPerimeter : Option Nat) : WorksStatus :=
  match s with
  | .bedOrBanks | .interdictionPerimeter | .exclusionPerimeter => .forbidden
  | .ordinary =>
    if distToSettlementM < otherPerimeter.getD settlementPerimeterM then .needsAnnualApproval else .allowed

theorem near_settlement_needs_approval (d : Nat) (h : d < 1000) :
    worksStatus .ordinary d none = .needsAnnualApproval := by
  simp [worksStatus, settlementPerimeterM, h]

/-! ## Art. 14 — prospecting request -/

/-- Source: DL 30/2021 [decreto] art. 14 n.º 2 (vigor 2022-01-13). Mandatory consultations (municipalities,
sectoral entities; and LNEG under n.º 3) launched within 10 days of screening. -/
def consultLaunchDays : Nat := 10

/-- Source: DL 30/2021 [decreto] art. 14 n.º 5 (vigor 2022-01-13). Opinion deadline: 30 days, plus one
suspension of at most 20 days. Returns `none` if the suspension is not allowed. -/
def opinionDeadline (suspensions suspensionDays : Nat) : Option Nat :=
  if suspensions = 0 then some 30
  else if suspensions = 1 ∧ suspensionDays ≤ 20 then some (30 + suspensionDays)
  else none

inductive Opinion | favourable | unfavourable | none
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 14 n.º 5 (vigor 2022-01-13). Silence is non-opposition. -/
def effectiveOpinion (o : Opinion) : Opinion := if o = .none then .favourable else o

/-- Source: DL 30/2021 [decreto] art. 14 n.º 6 (vigor 2022-01-13). Opinion binds the entity for 2 years;
binding on DGEG when sectoral law says so or it rests on legal non-conformity. -/
def selfBindingYears : Nat := 2
def opinionBindsDGEG (sectoralBinding legalNonConformity : Bool) : Bool := sectoralBinding || legalNonConformity

/-- Source: DL 30/2021 [decreto] art. 14 n.º 8 (vigor 2022-01-13). A (totally or partly) unfavourable municipal
opinion is binding, and must be grounded on legal rules or the municipal PDM strategy. -/
def municipalOpinionValidAndBinding (unfavourable grounded : Bool) : Bool := unfavourable && grounded

/-- Source: DL 30/2021 [decreto] art. 14 n.º 11 (vigor 2022-01-13). DGEG may refuse (after hearing) or alter
the area when there is a legally grounded unfavourable opinion, a negative n.º 7 analysis, or accepted
exclusion proposals. -/
def mayRefuseOrAlter (legalUnfav negativeViability acceptedExclusion : Bool) : Bool :=
  legalUnfav || negativeViability || acceptedExclusion

/-- Source: DL 30/2021 [decreto] art. 14 n.º 12 (vigor 2022-01-13). Divergent or partly unfavourable municipal
opinions force exclusion of the area concerned. -/
def mustExcludeArea (municipalDivergentOrPartlyUnfav : Bool) : Bool := municipalDivergentOrPartlyUnfav

/-- Source: DL 30/2021 [decreto] art. 14 n.º 13 (vigor 2022-01-13). IGT non-conformity does not block the
procedure when the competent entities declare in writing availability to amend/suspend the IGT. -/
def igtAllowsProceeding (igtNonConform writtenDeclaration : Bool) : Bool := !igtNonConform || writtenDeclaration

/-- Source: DL 30/2021 [decreto] art. 14 n.º 9 (vigor 2022-01-13). Coordination conference by DGEG decision. -/
def conferenceN9 (dgegDecides : Bool) : Bool := dgegDecides
/-- Source: DL 30/2021 [decreto] art. 14 n.º 10 (vigor 2022-01-13). Coordination conference with the entities' concordance. -/
def conferenceN10 (dgegDecides entitiesAgree : Bool) : Bool := dgegDecides && entitiesAgree

theorem conference_n10_implies_n9 (a b : Bool) : conferenceN10 a b = true → conferenceN9 a = true := by
  cases a <;> cases b <;> decide

/-- Source: DL 30/2021 [decreto] art. 14 n.º 15 (vigor 2022-01-13). Applicant has 20 days to accept the
altered area or withdraw; n.º 16: DGEG delimits within 10 days. -/
def prospAreaReplyDays : Nat := 20
def prospDelimitDays : Nat := 10

/-- Source: DL 30/2021 [decreto] art. 14 n.º 18 (vigor 2022-01-13). Participation ≥ 20 working days. -/
def prospParticipationMinWorkingDays : Nat := 20

/-- Max opinion period under n.º 5 is 50 days; a second suspension is never allowed. -/
theorem opinion_deadline_max (s d n : Nat) (h : opinionDeadline s d = some n) : n ≤ 50 := by
  unfold opinionDeadline at h
  split at h
  · cases h; omega
  · split at h
    · cases h; omega
    · cases h

/-! ## Art. 15 — conditions of prospecting rights -/

/-- Minimum clauses a)–o) of art. 15 n.º 1. -/
inductive Clause
  | holder | area | depositType | term | guarantee | constraints | permits | firstProgramme | periodicity
  | intlStandards | restoration | progressiveRelinquishment | compensation | terminationGrounds | special
  deriving DecidableEq, Repr

def allClauses : List Clause :=
  [.holder, .area, .depositType, .term, .guarantee, .constraints, .permits, .firstProgramme, .periodicity,
   .intlStandards, .restoration, .progressiveRelinquishment, .compensation, .terminationGrounds, .special]

/-- Source: DL 30/2021 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Contract terms contain at least a)–o),
defined within 30 days after participation. -/
def minimalContentOk (cs : List Clause) : Bool := allClauses.all (cs.contains ·)
def conditionsDays : Nat := 30

inductive Reply | accept | counter | silent
  deriving DecidableEq, Repr

inductive Outcome15 | submitToMinister | refused | open_
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Applicant replies within 30 days;
a counter-proposal not expressly accepted by DGEG within 30 days means refusal. Silence is not regulated
(`open_`). n.º 5: then DGEG submits to the minister within 10 days. -/
def outcome15 (r : Reply) (dgegExpresslyAcceptedWithin30 : Bool) : Outcome15 :=
  match r with
  | .accept => .submitToMinister
  | .counter => if dgegExpresslyAcceptedWithin30 then .submitToMinister else .refused
  | .silent => .open_
def submitDays : Nat := 10

/-! ## Art. 17 — tender procedure -/

structure TenderArea where
  protectedNetwork : Bool   -- RNAP
  natura2000 : Bool
  intlClassified : Bool     -- biosphere, Ramsar, UNESCO, GIAHS

/-- Source: DL 30/2021 [decreto] art. 17 n.º 1 (vigor 2022-01-13). Areas eligible for the tender proposal. -/
def tenderEligible (a : TenderArea) : Bool := !a.protectedNetwork && !a.natura2000 && !a.intlClassified

/-- Source: DL 30/2021 [decreto] art. 17 n.º 3 (vigor 2022-01-13). Opinions in the tender procedure (including
municipalities) bind only when grounded on legal non-conformity. -/
def tenderOpinionBinding (legalNonConformity : Bool) : Bool := legalNonConformity

/-- Source: DL 30/2021 [decreto] art. 17 n.º 5 (vigor 2022-01-13). Reanalysis within 30 days; n.º 8: submit
within 20 days. -/
def tenderReanalysisDays : Nat := 30
def tenderSubmitDays : Nat := 20

/-- Source: DL 30/2021 [decreto] art. 17 n.º 7 (vigor 2022-01-13). Consultation (n.º 2) and participation
(n.º 6) are run only if no strategic environmental assessment under DL 232/2007 took place. -/
def tenderConsultRequired (seaDone : Bool) : Bool := !seaDone

/-- The reference of art. 17 n.º 4 to the letter (art. 14 n.º 12), which has no written IGT
declaration. Not claimed as the law: see `art17n4Intended`. -/
def art17n4Literal (_igtNonConform _writtenDeclaration : Bool) : Bool := true
/-- Art. 17 n.º 4 with the rule that has the same words, art. 14 n.º 13. -/
def art17n4Intended (igtNonConform writtenDeclaration : Bool) : Bool := igtAllowsProceeding igtNonConform writtenDeclaration

/-- Finding (wrong reference only): n.º 12 and n.º 13 of art. 14 give different outcomes exactly
when there is IGT non-conformity and no written declaration, and n.º 12 forces an exclusion that
art. 17 n.º 3 does not. That n.º 12 applies is not claimed. -/
theorem art17_n4_readings_differ :
    art17n4Literal true false = true ∧ art17n4Intended true false = false ∧
    (∀ i w, art17n4Literal i w ≠ art17n4Intended i w ↔ (i = true ∧ w = false)) ∧
    mustExcludeArea true = true ∧ tenderOpinionBinding false = false := by
  refine ⟨rfl, rfl, ?_, rfl, rfl⟩
  intro i w; cases i <;> cases w <;> decide

/-! ## Art. 19 — prospecting contract -/

/-- Source: DL 30/2021 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Minimum content = art. 15 n.º 1. -/
def prospContractContentOk (cs : List Clause) : Bool := minimalContentOk cs

/-- Source: DL 30/2021 [decreto] art. 19 n.º 4 (vigor 1900-01-01). Lapse if not signed within 50 days of the
notification for reasons imputable to the applicant. -/
def prospProcedureLapsed (daysSinceNotice : Nat) (signed imputable : Bool) : Bool :=
  !signed && imputable && decide (50 < daysSinceNotice)

/-- Source: DL 30/2021 [decreto] art. 19 n.º 2 c) (vigor 1900-01-01). Public-interest refusal of the
concession: compensation equals the direct costs incurred. -/
def refusalCompensation (directCosts : Cents) : Cents := directCosts

/-! ## Art. 20 — prospecting works -/

/-- Source: DL 30/2021 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Works start within 6 months after signature,
unless the contract fixes another period. -/
def startDeadlineMonths (contractPeriod : Option Nat) : Nat := contractPeriod.getD 6

/-- Source: DL 30/2021 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Timeline: entities 20 days, DGEG changes 20 days
(n.º 5), holder 15 days or DGEG-fixed (n.º 6), approval 10 days (n.º 7). Total maximum days. -/
def programmeMaxDays (holderDays : Option Nat) : Nat := 20 + 20 + holderDays.getD 15 + 10

/-- Source: DL 30/2021 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Entity opinion binding iff grounded on legal non-conformity. -/
def programmeOpinionBinding (legalNonConformity : Bool) : Bool := legalNonConformity

theorem programme_default_65 : programmeMaxDays none = 65 := rfl

/-! ## Art. 23 — transfer of contractual position -/

/-- Source: DL 30/2021 [decreto] art. 23 n.º 5 (vigor 1900-01-01). "Controlo": ≥ half of capital, of votes, or
of the right to appoint management/supervisory members. Each pair is (held, total). -/
def control (capital votes appointees : Nat × Nat) : Bool :=
  let half := fun (p : Nat × Nat) => decide (p.2 ≤ 2 * p.1)
  half capital || half votes || half appointees

/-- Source: DL 30/2021 [decreto] art. 23 n.º 4 (vigor 1900-01-01). An encumbrance of shares needs the
transfer procedure (n.º 1–3) iff it may change control and is not in favour of financing entities. -/
def encumbranceNeedsApproval (mayChangeControl toFinancier : Bool) : Bool := mayChangeControl && !toFinancier

/-- Source: DL 30/2021 [decreto] art. 23 n.º 7 (vigor 1900-01-01). Corporate events (merger, demerger, by-laws)
need approval if they transfer the rights or change control or capacity. -/
def corporateEventNeedsApproval (transfersRights changesControl changesCapacity : Bool) : Bool :=
  transfersRights || changesControl || changesCapacity

/-- Source: DL 30/2021 [decreto] art. 23 n.º 8 (vigor 1900-01-01). Name change notified within 15 days. -/
def nameChangeOnTime (days : Nat) : Bool := decide (days ≤ 15)

/-- Exactly half already is control (a 50/50 deadlock partner controls). -/
theorem half_is_control : control (50, 100) (0, 1) (0, 1) = true := by decide

/-! ## Art. 24 — cessation of the prospecting contract -/

/-- Source: DL 30/2021 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Automatic lapse (n.º 2: no DGEG declaration
needed): term expired, holder extinct, or request for experimental exploitation / concession. -/
def lapsesAutomatically (termExpired holderExtinct requestedExploitation : Bool) : Bool :=
  termExpired || holderExtinct || requestedExploitation

/-- Source: DL 30/2021 [decreto] art. 24 n.º 3 (vigor 1900-01-01). Lapse by DGEG declaration: a needed title
ceased and was not renewed within 3 months. -/
def declaredLapseAvailable (titleCeased renewed : Bool) (monthsSinceCessation : Nat) : Bool :=
  titleCeased && !renewed && decide (3 < monthsSinceCessation)

/-- Source: DL 30/2021 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Hearing period before termination ≥ 30 days. -/
def terminationHearingOk (days : Nat) : Bool := decide (30 ≤ days)

/-- Source: DL 30/2021 [decreto] art. 24 n.º 8 (vigor 1900-01-01). DGEG opinion on holder's termination: 30 days. -/
def holderTerminationOpinionDays : Nat := 30

/-! ## Art. 25 — experimental exploitation -/

/-- Source: DL 30/2021 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Additional liminary-rejection grounds:
tender opened, or breach of earlier prior-evaluation/prospecting contracts. -/
def experimentalExtraRejection (tenderOpened priorBreach : Bool) : Bool := tenderOpened || priorBreach

/-- Source: DL 30/2021 [decreto] art. 25 n.º 3 (vigor 1900-01-01). AIA authority consulted within 10 days,
regardless of thresholds or sensitive area. -/
def experimentalAiaConsultDays : Nat := 10

/-- Source: DL 30/2021 [decreto] art. 25 n.º 6 (vigor 1900-01-01). Exploitation charges due for the experimental
period: none, unless a concession follows (n.º 7), then the concession's annual charge for each experimental
year (total). -/
def experimentalCharges (concessionFollows : Bool) (annualCharge : Cents) (years : Nat) : Cents :=
  if concessionFollows then annualCharge * years else 0

/-- Source: DL 30/2021 [decreto] art. 25 n.º 7 (vigor 1900-01-01). Paid in instalments over as many years as the
experimental period lasted (per-year instalment, floor in cents). -/
def experimentalInstalment (total : Cents) (years : Nat) : Cents := if years = 0 then 0 else total / years

/-! ## Art. 26 — experimental contract -/

/-- Source: DL 30/2021 [decreto] art. 26 n.º 1 d) (vigor 2022-01-13). Initial term plus extensions ≤ 5 years. -/
def experimentalTermOk (initialYears : Nat) (extensions : List Nat) : Bool :=
  decide (initialYears + extensions.sum ≤ 5)

/-- Source: DL 30/2021 [decreto] art. 26 n.º 1 (vigor 2022-01-13). Conditions defined within 30 days after participation. -/
def experimentalConditionsDays : Nat := 30

theorem experimental_no_extension_after_5 (e : List Nat) (h : e.sum > 0) :
    experimentalTermOk 5 e = false := by
  simp [experimentalTermOk]; omega

/-! ## Art. 27 — concession following discovery rights -/

inductive AiaDecision | favourable | favourableConditioned | unfavourable
  deriving DecidableEq, Repr

/-- Source: DL 30/2021 [decreto] art. 27 n.º 1 (vigor 2022-01-13). The concession goes to the holder who revealed
the resource, provided the AIA decision is favourable or conditionally favourable. -/
def concessionGrantable (revealedByHolder : Bool) (d : AiaDecision) : Bool :=
  revealedByHolder && (d == .favourable || d == .favourableConditioned)

/-- Source: DL 30/2021 [decreto] art. 27 n.º 3 (vigor 2022-01-13). Right to request the concession lapses two years
(24 months) after the contracts end; then the area becomes available. -/
def concessionRightLapsed (monthsAfterTerm : Nat) : Bool := decide (24 ≤ monthsAfterTerm)

/-- Source: DL 30/2021 [decreto] art. 27 n.º 5 (vigor 2022-01-13). AIA authority always consulted on the need for AIA. -/
def concessionAiaConsultRequired : Bool := true

/-- Finding that depends on the reading: if the preference of art. 11 n.º 5 and the right of art. 27
n.º 3 are the same right, for a prior-evaluation holder who gave timely notice and has not yet filed
it has lapsed and still exists between month 12 and month 24 after the term; without timely notice,
for the whole two years. No defect if they are two rights. -/
theorem prior_eval_window_conflict :
    (∀ m, 12 ≤ m → m < 24 →
      priorEvalPreferenceLapsed true false m = true ∧ concessionRightLapsed m = false) ∧
    (∀ m, m < 24 → priorEvalPreferenceLapsed false false m = true ∧ concessionRightLapsed m = false) := by
  constructor
  · intro m h1 h2; simp [priorEvalPreferenceLapsed, concessionRightLapsed]; omega
  · intro m h; simp [priorEvalPreferenceLapsed, concessionRightLapsed]; omega

/-! ## Cross-article -/

/-- Participation floors: prior evaluation 20 days (art. 10 n.º 11), prospecting on request 20 working days
(art. 14 n.º 18), State tender and concession 30 days (art. 6 n.º 6); art. 6 itself sets no floor for prior
evaluation or prospecting on request. -/
theorem participation_floors :
    priorEvalDiscussionMinDays = 20 ∧ prospParticipationMinWorkingDays = 20 ∧
    art6MinDays .prospectingStateTender = 30 ∧ art6MinDays .concession = 30 ∧
    art6MinDays .priorEvaluation = 0 ∧ art6MinDays .prospectingRequest = 0 := by decide

/-- A concession needs both the 30-day participation (absent AIA) and clarification sessions. -/
theorem concession_participation (days : Nat) (h : days < 30) :
    participationOk .concession false days = false ∧ sessionsRequired .concession = true := by
  simp [participationOk, art6MinDays, sessionsRequired]; omega

end Law.Acts.DL_30_2021.P019
