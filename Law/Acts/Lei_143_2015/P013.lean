import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 143/2015 — Regime Jurídico do Processo de Adoção (RJPA), batch 013

## Articles formalized
[decreto] art. 7 (internal regulation of the Conselho Nacional para a Adoção within 30 days of entry into force;
ISS as first coordinator), 11 (entry into force 90 days after publication);
[anexo] art. 2 (definitions: national / international adoption, "criança"), 4 (secrecy, consultation by the
adoptee after majority, court authorisation, crime frame), 6 (access to origins: ≥ 16 on request, parental
authorisation during minority, 50-year retention, court route), 13 (Council: biennial rotating coordination,
fortnightly meetings, 15-day decision), 17 (prior authorisation of private institutions, favourable Council
opinion, crime frame), 21 (instruction 15 days, Council opinion 30 days), 23 (annual report by the end of the first
quarter, forwarded within 15 days), 25 (revocation grounds, suspension on proposal, 60-day decision),
27 f) (MP requests provisional curatorship 30 days after administrative confiança), 33 (communication; MP informed
within three months), 34 (prerequisites of the adoption decree; administrative confiança; spouse's-child
pre-adoption ≤ 3 months), 35 (prior consent: who may request, validity at ≥ 16, suspensive appeal),
36 (requirements of administrative confiança), 37 (proposal to the Council within 30 days, extendable once;
5-day communication to the MP), 41 (30-day characterisation study; listing of adoptable children),
42 (court informed after three months, then quarterly), 43 (30-day information; formalisation documents;
liminar rejection), 44 (preparation, evaluation and selection within six months; prior hearing on unfavourable
opinion), 45 (selection certificate: three years, renewable on request before expiry), 46 (appeal of rejection:
30 days; 15-day remittance; 15-day decision; no further appeal), 49 (transition period ≤ 15 days),
50 (pre-adoption ≤ 6 months, extendable by ≤ 3; report within 30 days).

Triaged: none.

## Modelling choices and readings
* Day periods are calendar days with `Date.addDays`; procedural suspension rules are not in these articles and
  are not modelled. Month periods (art. 33, 34, 42, 44, 50) are whole elapsed months given as `Nat` inputs.
* Art. 46 n.º 1: the appeal is presented to the entity that gave the decision (n.º 2), so the end of
  the 30 days passes from a Sunday or a holiday (Código Civil, arts. 279 e) and 296), and the
  judicial holidays do not count. Two other readings: it is an act in court, and they also move the
  end; or the rules of civil procedure apply to what the law omits (decreto art. 6), and then the
  30 days are suspended during the judicial holidays and an end on a Saturday passes too (Código de
  Processo Civil, art. 138 n.os 1 and 2).
* Ages are completed years. "maioridade" (art. 4 n.º 2) is 18 completed years; emancipation is not majority.
* Decreto art. 11 "90 dias após a data da sua publicação": publication date 2015-09-08 (DR header shown by the DB)
  plus 90 days = 2015-12-07; decreto art. 7 n.º 1 adds 30 days to that date.
* Art. 2 a)/b): a "transfer" means the child's and the adopters' countries of habitual residence differ.
* Art. 36 n.º 1: hearing is mandatory above 12 ("idade superior a 12 anos"); below or at 12 it depends on
  maturity (Bool input). Judgment calls (prognose favorável, motivos ponderosos, superior interesse, opposition
  of the persons in n.º 2 being accepted as a ground) are Bool inputs.
* Art. 13 n.º 2 "frequência mínima quinzenal": gap between ordinary meetings at most 15 days.
* Art. 23 n.º 1 "até ao fim do primeiro trimestre": by 31 March of the year after the one reported on.
* Art. 46 n.º 4: the judge's 15 days run from receipt of the appeal (`judgeDeadline` takes the receipt date).

## Notes (not findings)
* Art. 25 n.º 4 suspends the authorisation "até à prolação da decisão final", while n.º 5 requires the decision
  "no prazo máximo de 60 dias". Nothing ends the suspension if the 60 days pass without decision
  (`suspension_outlasts_deadline`); this is the usual effect of an administrative deadline without a tacit
  consequence, noted only.
* Art. 35 n.º 3 lets a 16-year-old give valid prior consent without parental authorisation, while art. 6 n.º 2
  requires the adoptive parents' authorisation for a 16- or 17-year-old adoptee to access origins
  (`consent_vs_origins_at_16`). Different acts, different protective aims; noted only.
* Art. 34 n.º 3 (spouse's child: pre-adoption ≤ 3 months, no extension) is shorter than art. 50 (≤ 6 months,
  + ≤ 3 exceptionally, total ≤ 9) (`spouse_preadoption_shorter`).
* Art. 6 n.º 6–7: under 16, origins are reachable only through the court (`under16_only_court`).
* Art. 2 d) excludes emancipated minors from "criança"; art. 4 n.º 2 speaks of "maioridade", so an emancipated
  17-year-old adoptee is neither a "criança" nor entitled to consult under n.º 2 (only via n.º 3).
* Art. 49 n.º 4 "não devendo exceder 15 dias" is encoded as a recommended limit (flag), not a hard bar.

## Findings
None.

## Left out
Art. 27 a)–e), g)–m) (MP competences without a decidable condition), art. 17 n.º 2 portaria content, art. 21
n.º 2 content of the information, art. 44 n.º 2–3 content of the evaluation, art. 49 n.º 2–3 and 50 n.º 2–3
(organisation of meetings and follow-up), document contents of art. 43 n.º 3 a) beyond their presence.
-/

namespace Law.Acts.Lei_143_2015.P013

open Law
open Law.Prazos (passaFim)

/-! ## Decreto art. 11 and 7 — entry into force and installation of the Council -/

/-- Publication date of Lei 143/2015 (DR n.º 175/2015, Série I de 2015-09-08, as shown in the DB header). -/
def publication : Date := ⟨2015, 9, 8⟩

/-- Source: Lei 143/2015 [decreto] art. 11 (vigor 1900-01-01). The law enters into force 90 days after
publication. -/
def entryIntoForce : Date := publication.addDays 90

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 12, 7⟩ := by decide +kernel

/-- Source: Lei 143/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Deadline for the Council to draft and approve
its internal regulation: 30 days after entry into force. -/
def regulationDeadline : Date := entryIntoForce.addDays 30

theorem regulationDeadline_eq : regulationDeadline = ⟨2016, 1, 6⟩ := by decide +kernel

/-- Bodies relevant to the Council's coordination. -/
inductive Body | ISS | other (n : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 143/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). From entry into force the ISS coordinates
the Council (first coordinator of the rotation in [anexo] art. 13 n.º 1). -/
def initialCoordinator : Body := Body.ISS

/-! ## Anexo art. 2 — definitions -/

/-- Source: Lei 143/2015 [anexo] art. 2 d) (vigor 2023-08-18). "Criança": under 18 and not emancipated. -/
def isCrianca (age : Nat) (emancipated : Bool) : Bool := age < 18 && !emancipated

/-- Source: Lei 143/2015 [anexo] art. 2 b) (vigor 2023-08-18). National adoption: child and candidate both
habitually resident in Portugal, whatever their nationality (country codes, `pt` = Portugal). -/
def isNationalAdoption (pt childCountry adopterCountry : Nat) : Bool :=
  childCountry == pt && adopterCountry == pt

/-- Source: Lei 143/2015 [anexo] art. 2 a), e), f) (vigor 2023-08-18). International adoption: the child is
transferred from its country of habitual residence (country of origin) to that of the adopters (receiving
country); read as the two countries being different. -/
def isInternationalAdoption (childCountry adopterCountry : Nat) : Bool :=
  childCountry != adopterCountry

/-- The two definitions never overlap. -/
theorem national_international_disjoint (pt c a : Nat) :
    ¬ (isNationalAdoption pt c a = true ∧ isInternationalAdoption c a = true) := by
  simp [isNationalAdoption, isInternationalAdoption]
  intro h1 h2; omega

/-- A case with both parties resident in the same foreign country is neither national nor international:
the RJPA definitions leave it outside both notions. -/
theorem same_foreign_country_neither (pt c : Nat) (h : c ≠ pt) :
    isNationalAdoption pt c c = false ∧ isInternationalAdoption c c = false := by
  simp [isNationalAdoption, isInternationalAdoption, h]

/-! ## Anexo art. 4 — secrecy -/

/-- Source: Lei 143/2015 [anexo] art. 4 n.º 2–3 (vigor 1900-01-01). The adoption file may be consulted by the
adoptee after majority (18), or by anyone proving a legitimate interest if the court, for weighty reasons and
after hearing the MP (unless the MP is the applicant), authorises it. -/
def mayConsultFile (isAdoptee : Bool) (age : Nat) (legitimateInterest weightyReasons mpHeardOrApplicant
    courtAuthorises : Bool) : Bool :=
  (isAdoptee && 18 ≤ age) ||
  (legitimateInterest && weightyReasons && mpHeardOrApplicant && courtAuthorises)

/-- Source: Lei 143/2015 [anexo] art. 4 n.º 4 (vigor 1900-01-01). For administrative procedures, the request goes
to the family court of the area of the social-security body's seat (`true`), not of the child's residence. -/
def requestToCourtOfBodySeat (administrativeProcedure : Bool) : Bool := administrativeProcedure

/-- Criminal frame (maximum prison in months, maximum fine in days). -/
structure CrimeFrame where
  maxPrisonMonths : Nat
  maxFineDays : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 143/2015 [anexo] art. 4 n.º 5 (vigor 1900-01-01). Breach of secrecy, or use of certificates for
another purpose: prison up to one year or fine up to 120 days. -/
def secrecyBreachFrame : CrimeFrame := ⟨12, 120⟩

/-- Source: Lei 143/2015 [anexo] art. 17 n.º 4 (vigor 1900-01-01). Unauthorised activity in adoption matters:
prison up to two years or fine up to 240 days. -/
def unauthorisedActivityFrame : CrimeFrame := ⟨24, 240⟩

/-- The unauthorised-activity crime is exactly twice the secrecy crime on both limbs. -/
theorem unauthorised_double_secrecy :
    unauthorisedActivityFrame.maxPrisonMonths = 2 * secrecyBreachFrame.maxPrisonMonths ∧
    unauthorisedActivityFrame.maxFineDays = 2 * secrecyBreachFrame.maxFineDays := by decide

/-! ## Anexo art. 6 — access to origins -/

/-- Source: Lei 143/2015 [anexo] art. 6 n.º 1–2 (vigor 1900-01-01). The social-security body must support access
to origins on express request of an adoptee aged ≥ 16; during minority (< 18) the adoptive parents' or legal
representative's authorisation is always required (and technical support is mandatory). -/
def originsSupportDue (age : Nat) (expressRequest parentalAuthorisation : Bool) : Bool :=
  expressRequest && 16 ≤ age && (18 ≤ age || parentalAuthorisation)

/-- Source: Lei 143/2015 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Technical support is mandatory during minority. -/
def technicalSupportMandatory (age : Nat) : Bool := age < 18

/-- Source: Lei 143/2015 [anexo] art. 6 n.º 6–7 (vigor 1900-01-01). Court route for a minor adoptee, regardless of
n.º 1–2: on request of the parents (exceptional case, weighty reasons, MP heard) or of the MP (weighty health
reasons). -/
def courtAuthorisesHistoryAccess (age : Nat) (parentsRequest exceptionalWeighty mpHeard mpRequest
    healthReasons courtDecides : Bool) : Bool :=
  age < 18 && courtDecides &&
    ((parentsRequest && exceptionalWeighty && mpHeard) || (mpRequest && healthReasons))

/-- Source: Lei 143/2015 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Identity, origins and background information
must be kept for at least 50 years after the adoption judgment becomes final (year granularity). -/
def mayDiscardOriginsInfo (finalJudgmentYear currentYear : Nat) : Bool :=
  finalJudgmentYear + 50 ≤ currentYear

/-- Under 16, access to origins is reachable only through the court (n.º 6–7). -/
theorem under16_only_court (age : Nat) (h : age < 16) (r p : Bool) :
    originsSupportDue age r p = false := by
  simp [originsSupportDue]; intro _ h2; omega

/-- From 18 no authorisation is needed. -/
theorem adult_no_authorisation (age : Nat) (h : 18 ≤ age) :
    originsSupportDue age true false = true := by
  simp [originsSupportDue]; omega

/-! ## Anexo art. 13 — functioning of the Council -/

/-- Source: Lei 143/2015 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Coordination rotates every two years among
the member bodies (indexed `0 … n-1`, starting with the first coordinator at year `startYear`). -/
def coordinatorIndex (members startYear year : Nat) : Nat :=
  if members = 0 then 0 else ((year - startYear) / 2) % members

/-- Source: Lei 143/2015 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Ordinary meetings at least fortnightly: the
gap between consecutive ordinary meetings is at most 15 days. -/
def meetingGapOk (gapDays : Nat) : Bool := gapDays ≤ 15

/-- Source: Lei 143/2015 [anexo] art. 13 n.º 3 (vigor 1900-01-01). The Council decides on proposals within at
most 15 days of their presentation. -/
def councilDecisionDeadline (presented : Date) : Date := presented.addDays 15

/-- Coordination is held for two consecutive years by the same body. -/
theorem coordinator_biennial (n s k : Nat) :
    coordinatorIndex n s (s + 2 * k) = coordinatorIndex n s (s + 2 * k + 1) := by
  unfold coordinatorIndex
  split
  · rfl
  · have h1 : (s + 2 * k - s) / 2 = k := by omega
    have h2 : (s + 2 * k + 1 - s) / 2 = k := by omega
    rw [h1, h2]

/-! ## Anexo art. 17 and 21 — authorisation of private institutions -/

/-- Source: Lei 143/2015 [anexo] art. 17 n.º 1–3 (vigor 1900-01-01). A private institution may act in adoption
only with a prior authorisation, granted by portaria after a favourable prior opinion of the Council, and only
from the start date and within the validity set in the portaria. -/
def mayOperate (portaria favourableOpinion : Bool) (start expiry today : Date) : Bool :=
  portaria && favourableOpinion && decide (start ≤ today) && decide (today ≤ expiry)

/-- Source: Lei 143/2015 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Instruction of the request by the
social-security body within at most 15 days of receipt. -/
def instructionDeadline (received : Date) : Date := received.addDays 15

/-- Source: Lei 143/2015 [anexo] art. 21 n.º 3 (vigor 1900-01-01). The Council's opinion (art. 17 n.º 3) within
at most 30 days of remittance. -/
def opinionDeadline (remitted : Date) : Date := remitted.addDays 30

/-- Without a favourable Council opinion no institution may operate, whatever the portaria says. -/
theorem no_opinion_no_operation (p : Bool) (s e t : Date) : mayOperate p false s e t = false := by
  simp [mayOperate]

/-- Example: a request received on 2024-01-10, both steps used in full, reaches the Council's opinion deadline
45 days later, on 2024-02-24. -/
example : opinionDeadline (instructionDeadline ⟨2024, 1, 10⟩) = ⟨2024, 2, 24⟩ := by decide +kernel

/-! ## Anexo art. 23 — annual activity report -/

/-- Source: Lei 143/2015 [anexo] art. 23 n.º 1 (vigor 1900-01-01). The report on year `y` is due by the end of
the first quarter of year `y + 1` (31 March). -/
def activityReportDeadline (reportedYear : Nat) : Date := ⟨reportedYear + 1, 3, 31⟩

/-- Source: Lei 143/2015 [anexo] art. 23 n.º 2 (vigor 1900-01-01). The social-security body forwards the report,
with its opinion, to the Council within 15 days (of receipt). -/
def reportForwardDeadline (received : Date) : Date := received.addDays 15

/-! ## Anexo art. 25 — revocation of the authorisation -/

/-- Grounds for revocation. -/
structure RevocationGrounds where
  practicesContraryToAdoptionAims : Bool   -- n.º 2
  nonObservanceStandardisation : Bool      -- n.º 2 (art. 14)
  requirementsArt18_19Missing : Bool       -- n.º 3 a)
  monthsWithoutActivity : Nat              -- n.º 3 b)

/-- Source: Lei 143/2015 [anexo] art. 25 n.º 2–3 (vigor 1900-01-01). There is a ground for revocation if any of
the listed facts holds; inactivity counts from one year (12 months). -/
def revocationGround (g : RevocationGrounds) : Bool :=
  g.practicesContraryToAdoptionAims || g.nonObservanceStandardisation || g.requirementsArt18_19Missing ||
    decide (12 ≤ g.monthsWithoutActivity)

/-- Source: Lei 143/2015 [anexo] art. 25 n.º 1 (vigor 1900-01-01). Revocation is by portaria on a reasoned
proposal of the Inspeção-Geral or of the Council, and requires a ground. -/
def mayRevoke (proposalByIGorCouncil reasoned : Bool) (g : RevocationGrounds) : Bool :=
  proposalByIGorCouncil && reasoned && revocationGround g

/-- Source: Lei 143/2015 [anexo] art. 25 n.º 4 (vigor 1900-01-01). Once a proposal is presented, the
authorisation is suspended until the final decision. -/
def suspended (proposalPresented finalDecisionGiven : Bool) : Bool :=
  proposalPresented && !finalDecisionGiven

/-- Source: Lei 143/2015 [anexo] art. 25 n.º 5 (vigor 1900-01-01). Final decision within at most 60 days (of the
proposal). -/
def revocationDecisionDeadline (proposal : Date) : Date := proposal.addDays 60

/-- Note: the suspension of n.º 4 is tied only to the decision, not to the 60-day deadline: if no decision has
been given, the institution stays suspended after the deadline. -/
theorem suspension_outlasts_deadline (p today : Date) (_h : revocationDecisionDeadline p < today) :
    suspended true false = true := rfl

/-- Eleven months of inactivity alone is not a ground; twelve is. -/
theorem inactivity_cliff :
    revocationGround ⟨false, false, false, 11⟩ = false ∧ revocationGround ⟨false, false, false, 12⟩ = true := by
  decide

/-! ## Anexo art. 27 f) — provisional curatorship -/

/-- Source: Lei 143/2015 [anexo] art. 27 f) (vigor 1900-01-01). The MP must request provisional curatorship if the
adopters have not done so within 30 days of the administrative confiança decision. -/
def mpMustRequestCuratorship (confiancaDecision today : Date) (adoptersRequested : Bool) : Bool :=
  !adoptersRequested && decide (confiancaDecision.addDays 30 < today)

/-! ## Anexo art. 33 — mandatory communications -/

/-- Source: Lei 143/2015 [anexo] art. 33 n.º 2 (vigor 1900-01-01). After the immediate communication to the MP,
the social-security body must report the results of its studies and measures within at most three months. -/
def resultsReportLate (monthsSinceCommunication : Nat) (reported : Bool) : Bool :=
  !reported && 3 < monthsSinceCommunication

/-! ## Anexo art. 34 — prerequisites of the adoption decree -/

/-- The three gateways of art. 34 n.º 1. -/
inductive Gateway
  | judicialAdoptability        -- a) measure under LPCJP art. 35 n.º 1 g)
  | administrativeConfianca     -- b)
  | spouseChildEvaluation       -- c)
  deriving DecidableEq, Repr

/-- Source: Lei 143/2015 [anexo] art. 34 n.º 1 (vigor 1900-01-01). The adoption decree requires one of the prior
decisions a) – c); for c) the evaluation must be favourable. -/
def decreeMayIssue : Gateway → (priorDecision favourable : Bool) → Bool
  | .judicialAdoptability, d, _ => d
  | .administrativeConfianca, d, _ => d
  | .spouseChildEvaluation, d, f => d && f

/-- Source: Lei 143/2015 [anexo] art. 34 n.º 2 (vigor 1900-01-01). Administrative confiança is either the handing
over of a child for whom prior consent was given (a), or the confirmation of a child's stay with a candidate who
already exercises parental responsibilities under art. 36 n.º 8 a) (b). -/
def confiancaModality (priorConsent handover alreadyParentalResp confirmation : Bool) : Bool :=
  (priorConsent && handover) || (alreadyParentalResp && confirmation)

/-- Source: Lei 143/2015 [anexo] art. 34 n.º 3 (vigor 1900-01-01). The spouse's-child evaluation follows a
pre-adoption period of at most three months, starting right after the candidate's request. -/
def spousePreAdoptionOk (months : Nat) : Bool := months ≤ 3

/-! ## Anexo art. 35 — prior consent -/

/-- Who may request the taking of prior consent. -/
inductive ConsentApplicant | personWhoMustConsent | ministerioPublico | socialSecurity | other
  deriving DecidableEq, Repr

/-- Source: Lei 143/2015 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Prior consent may be requested by the persons
who must give it, the MP or the social-security bodies. -/
def mayRequestConsent : ConsentApplicant → Bool
  | .other => false
  | _ => true

/-- Source: Lei 143/2015 [anexo] art. 35 n.º 3 (vigor 1900-01-01). Prior consent by a person aged 16 or more is
valid without authorisation of parents or legal representative. -/
def consentValid (age : Nat) (parentalAuthorisation : Bool) : Bool :=
  16 ≤ age || parentalAuthorisation

/-- Source: Lei 143/2015 [anexo] art. 35 n.º 6 (vigor 1900-01-01). Appeals in prior-consent proceedings have
suspensive effect. -/
def consentAppealSuspensive : Bool := true

/-- Note: at 16 a parent consents alone (art. 35 n.º 3) while an adoptee of the same age needs authorisation to
access origins (art. 6 n.º 2). -/
theorem consent_vs_origins_at_16 :
    consentValid 16 false = true ∧ originsSupportDue 16 true false = false := by decide

/-! ## Anexo art. 36 — requirements of administrative confiança -/

/-- Facts relevant to the attribution of administrative confiança. -/
structure ConfiancaCase where
  childAge : Nat
  matureEnough : Bool            -- n.º 1: maturity and discernment of a child aged ≤ 12
  childHeard : Bool
  unequivocalNonOpposition : Bool
  thirdPartiesHeard : Bool       -- n.º 2 "sendo caso disso"
  thirdPartyOppositionUpheld : Bool  -- n.º 4
  favourablePrognosis : Bool     -- n.º 3
  courtCasePending : Bool        -- n.º 6
  courtFindsBestInterest : Bool  -- n.º 6

/-- Source: Lei 143/2015 [anexo] art. 36 n.º 1 (vigor 1900-01-01). The child must be heard if older than 12, or if
younger in view of maturity. -/
def hearingRequired (age : Nat) (matureEnough : Bool) : Bool := 12 < age || matureEnough

/-- Source: Lei 143/2015 [anexo] art. 36 n.º 1–4, 6 (vigor 1900-01-01). Administrative confiança may be
attributed only if: where the child must be heard, it was heard and unequivocally does not oppose; the relevant
third parties were heard; no third-party opposition is upheld as ground for refusal; a favourable prognosis is
possible; and, with a pending protection or civil case, the court finds it in the child's best interest. -/
def confiancaMayBeAttributed (c : ConfiancaCase) : Bool :=
  (!hearingRequired c.childAge c.matureEnough || (c.childHeard && c.unequivocalNonOpposition)) &&
  c.thirdPartiesHeard && !c.thirdPartyOppositionUpheld && c.favourablePrognosis &&
  (!c.courtCasePending || c.courtFindsBestInterest)

/-- Source: Lei 143/2015 [anexo] art. 36 n.º 7 (vigor 1900-01-01). The court's urgent assessment within at most
15 days after the social-security body's request. -/
def courtAssessmentDeadline (request : Date) : Date := request.addDays 15

/-- Source: Lei 143/2015 [anexo] art. 36 n.º 8 (vigor 1900-01-01). The confirmation modality requires prior
attribution of personal parental responsibilities in a civil protective measure and a prior evaluation. -/
def confirmationModalityOk (parentalRespAttributed priorEvaluation : Bool) : Bool :=
  parentalRespAttributed && priorEvaluation

/-- A child older than 12 who has not unequivocally stated non-opposition blocks the confiança. -/
theorem older_child_blocks (c : ConfiancaCase) (h : 12 < c.childAge) (hn : c.unequivocalNonOpposition = false) :
    confiancaMayBeAttributed c = false := by
  have : hearingRequired c.childAge c.matureEnough = true := by
    simp [hearingRequired]; omega
  simp [confiancaMayBeAttributed, this, hn]

/-! ## Anexo art. 37 — specific duties of the social-security bodies -/

/-- Source: Lei 143/2015 [anexo] art. 37 n.º 1 c), n.º 2 (vigor 1900-01-01). The proposal to the Council is due
within 30 days, extendable once by an equal period in justified exceptional cases. -/
def proposalDeadlineDays (exceptionalJustified : Bool) : Nat := if exceptionalJustified then 60 else 30

/-- Source: Lei 143/2015 [anexo] art. 37 n.º 1 d) (vigor 1900-01-01). The final decision on administrative
confiança and its grounds are communicated to the MP within five days. -/
def mpCommunicationDeadline (decision : Date) : Date := decision.addDays 5

/-- With the extension the proposal deadline never exceeds 60 days. -/
theorem proposal_deadline_le_60 (b : Bool) : proposalDeadlineDays b ≤ 60 := by
  cases b <;> decide

/-! ## Anexo art. 41 and 42 — the child -/

/-- Source: Lei 143/2015 [anexo] art. 41 n.º 1 (vigor 1900-01-01). Characterisation study within at most 30 days of
the communication under art. 39. -/
def characterisationDeadline (communication : Date) : Date := communication.addDays 30

/-- Source: Lei 143/2015 [anexo] art. 41 n.º 2–3 (vigor 1900-01-01). The study must include the opinion of the
institution's team if the child is in residential care; children with an adoptability measure are listed in the
national list (art. 10). -/
def studyComplete (childInCare teamOpinionAttached : Bool) : Bool := !childInCare || teamOpinionAttached

/-- Source: Lei 143/2015 [anexo] art. 41 n.º 3 (vigor 1900-01-01). -/
def mustBeListed (adoptabilityMeasure : Bool) : Bool := adoptabilityMeasure

/-- Source: Lei 143/2015 [anexo] art. 42 n.º 1–2 (vigor 1900-01-01). The adoption team informs the court three
months after the adoptability decision and then every three months (besides relevant supervening facts):
reports are due at months 3, 6, 9, … -/
def courtReportDue (monthsSinceAdoptability : Nat) (supervening : Bool) : Bool :=
  supervening || (3 ≤ monthsSinceAdoptability && monthsSinceAdoptability % 3 == 0)

/-! ## Anexo art. 43 – 46 — candidates -/

/-- Source: Lei 143/2015 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Full information within at most 30 days of the
expression of intent. -/
def informationDeadline (intent : Date) : Date := intent.addDays 30

/-- Source: Lei 143/2015 [anexo] art. 43 n.º 3–4 (vigor 1900-01-01). The candidacy is formalised only with the
form plus proofs of residence, age, civil status, economic situation, health (medical declaration) and good
character (criminal record), and the availability declaration. -/
def candidacyFormalised (form residence age civilStatus economic medicalDecl criminalRecord
    availabilityDecl : Bool) : Bool :=
  form && residence && age && civilStatus && economic && medicalDecl && criminalRecord && availabilityDecl

/-- Source: Lei 143/2015 [anexo] art. 43 n.º 5 (vigor 1900-01-01). Liminar rejection when the documents make
manifest that the Civil Code's substantive requirements are not met. -/
def liminarRejection (manifestlyUnmet : Bool) : Bool := manifestlyUnmet

/-- Source: Lei 143/2015 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Preparation, evaluation and selection must be
concluded within at most six months of formalisation. -/
def selectionLate (monthsSinceFormalisation : Nat) (concluded : Bool) : Bool :=
  !concluded && 6 < monthsSinceFormalisation

/-- Source: Lei 143/2015 [anexo] art. 44 n.º 4 (vigor 1900-01-01). A rejection after an unfavourable opinion is
lawful only after prior hearing of the persons concerned. -/
def rejectionProcedureOk (unfavourableOpinion priorHearing : Bool) : Bool :=
  !unfavourableOpinion || priorHearing

/-- Source: Lei 143/2015 [anexo] art. 44 n.º 7 (vigor 1900-01-01). The rejection notice must mention the appeal,
its deadline and the competent court. -/
def rejectionNoticeOk (mentionsAppeal mentionsDeadline mentionsCourt : Bool) : Bool :=
  mentionsAppeal && mentionsDeadline && mentionsCourt

/-- Source: Lei 143/2015 [anexo] art. 45 n.º 1 (vigor 1900-01-01). The selection certificate is valid three years;
the expiry date is read as the third anniversary of issue (a 29 February issue is not normalised). -/
def certificateExpiry (issued : Date) : Date := ⟨issued.y + 3, issued.m, issued.d⟩

/-- Source: Lei 143/2015 [anexo] art. 45 n.º 1–2 (vigor 1900-01-01). Renewal for an identical period requires the
candidate's express request before expiry (and a reappraisal under art. 43). -/
def renewable (expiry request : Date) (reappraisalOk : Bool) : Bool :=
  decide (request < expiry) && reappraisalOk

/-- A request made on the expiry day itself is too late. -/
theorem request_on_expiry_too_late (e : Date) (b : Bool) : renewable e e b = false := by
  have h : ¬ (e < e) := Nat.lt_irrefl e.key
  simp [renewable, h]

/-- Source: Lei 143/2015 [anexo] art. 46 n.º 1 (vigor 1900-01-01). Appeal against rejection within 30 days (of
notification), to the family court of the seat of the deciding body. -/
def appealInTime (notified filed : Date) : Bool :=
  decide (filed ≤ passaFim (notified.addDays 30))

/-- The 30 days end on Sunday, 6 July 2025: the last day is Monday the 7th. -/
example : [⟨2025, 7, 7⟩, ⟨2025, 7, 8⟩].map (appealInTime ⟨2025, 6, 6⟩) = [true, false] := by
  decide +kernel

/-- Source: Lei 143/2015 [anexo] art. 46 n.º 2–3 (vigor 1900-01-01). If the deciding body does not repair the
decision, it remits the file to court within at most 15 days. -/
def remittanceDeadline (appealFiled : Date) (repaired : Bool) : Option Date :=
  if repaired then none else some (appealFiled.addDays 15)

/-- Source: Lei 143/2015 [anexo] art. 46 n.º 4–5 (vigor 1900-01-01). The judge decides within 15 days of receiving
the appeal; that decision admits no further appeal. -/
def judgeDeadline (received : Date) : Date := received.addDays 15

/-- Source: Lei 143/2015 [anexo] art. 46 n.º 5 (vigor 1900-01-01). -/
def furtherAppealAllowed : Bool := false

/-- A repaired decision is never sent to court. -/
theorem repaired_not_remitted (d : Date) : remittanceDeadline d true = none := rfl

/-! ## Anexo art. 49 and 50 — transition and pre-adoption -/

/-- Source: Lei 143/2015 [anexo] art. 49 n.º 4 (vigor 1900-01-01). The transition period should not exceed 15 days
("não devendo exceder"): a recommended limit. -/
def transitionWithinRecommended (days : Nat) : Bool := days ≤ 15

/-- Source: Lei 143/2015 [anexo] art. 49 n.º 5–6 (vigor 1900-01-01). Outcome of the transition period: if the
technical evaluation finds no favourable signs of bonding, it ends at once (communicated to the Council);
otherwise, absent an obstacle, pre-adoption starts. -/
inductive TransitionOutcome | preAdoption | ceaseAndNotifyCouncil | continueTransition
  deriving DecidableEq, Repr

def transitionOutcome (noFavourableSigns ended obstacle : Bool) : TransitionOutcome :=
  if noFavourableSigns then .ceaseAndNotifyCouncil
  else if ended && !obstacle then .preAdoption
  else .continueTransition

/-- Source: Lei 143/2015 [anexo] art. 50 n.º 1, 5 (vigor 1900-01-01). Pre-adoption lasts at most six months,
extendable exceptionally (reasoned, notified to the MP) by at most three months. -/
def preAdoptionMaxMonths (extensionMonths : Nat) (justifiedAndNotified : Bool) : Nat :=
  if justifiedAndNotified then 6 + min extensionMonths 3 else 6

/-- Source: Lei 143/2015 [anexo] art. 50 n.º 4 (vigor 1900-01-01). The report with an opinion on the adoption
project is due 30 days after the end of pre-adoption (or after the conditions to request adoption are met). -/
def preAdoptionReportDeadline (trigger : Date) : Date := trigger.addDays 30

/-- Pre-adoption never exceeds nine months. -/
theorem preAdoption_le_9 (e : Nat) (b : Bool) : preAdoptionMaxMonths e b ≤ 9 := by
  unfold preAdoptionMaxMonths; split <;> omega

/-- Note: the spouse's-child pre-adoption (art. 34 n.º 3) is capped below even the unextended general period. -/
theorem spouse_preadoption_shorter (n : Nat) (h : spousePreAdoptionOk n = true) :
    n < preAdoptionMaxMonths 0 false := by
  simp [spousePreAdoptionOk, preAdoptionMaxMonths] at *; omega

end Law.Acts.Lei_143_2015.P013
