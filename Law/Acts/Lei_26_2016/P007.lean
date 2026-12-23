import Law.Common
import Law.Prazos.Counting

/-!
# Lei 26/2016 (acesso à informação administrativa e reutilização): scope, restrictions, procedure, CADA, sanctions

## Articles formalized
* art. 4 (subjective scope: n.º 1 categories, n.º 2 bodies governed by public law with the three alternative
  criteria, n.º 3 former entities for documents of that period, n.º 4 extension of the environmental-information rules);
* art. 6 (restrictions: n.º 3 deferral to the earliest of decision / archiving / one year, n.º 4 deferral of audit
  content, n.ºs 5-6 third-party access, n.ºs 1 and 7 classified / protected content, n.º 8 partial communication,
  n.º 9 presumed basis of a request);
* art. 10 (active disclosure: at least every six months, n.º 4 retention, n.º 6 optional for small freguesias except
  n.º 1 c)), together with art. 46 n.º 3 (transitional period of those freguesias for n.º 1 c) until 1 May 2017);
* art. 12 (written request, verbal requests, n.º 4 precondition of a complaint to CADA, n.º 6 five-day invitation);
* art. 14 (reproduction fees: cost formula capped at the market average, certidão surcharge, anonymisation and postage,
  free electronic reproduction, local cap of +100 %, ONGA 50 % reduction, exemptions of n.ºs 6-7);
* art. 15 (10-day reply, its five outcomes, abusive requests, extension up to two months);
* art. 16 (complaint to CADA within 20 days, CADA's 10 and 40 days, entity's final 10 days, judicial challenge);
* art. 22 (10-day reply to a reuse request, extension once by an equal period, closed list of refusal grounds,
  indication of the right-holder, exemption of education and research bodies);
* art. 25 (exclusivity agreements: three-yearly review, publication two months before, cultural digitisation up to
  10 years then review that year and every seven years, free copy);
* art. 27-A (high-value datasets: categories, free availability and its three exceptions);
* art. 29 (composition of CADA, posse within 10 days, three-year mandates, at most two renewals) with art. 46 n.º 4;
* art. 33 (remuneration percentages), art. 38 (crime of false declaration of interest), art. 39 (coima frames),
  art. 41 (reclamação and remittance deadlines), art. 43 (40/40/20 split of coimas), art. 46 (transitional rules).

Triaged: art. 30 (competences of CADA, organisational).

## Modelling choices and readings
* Day periods: a period of `n` days from day `s` ends on `Date.addDays s n` (start day excluded, continuous count).
  The articles do not say how days are counted (no counting rule is read here); with another counting regime only the
  end-day function changes. Periods in months / years use `addMonths` (day clamped to the end of the month).
* Money in cents, rates in milli-percent (`Law.Common`); percentages of a base are exact in units of 10⁻⁵ cent
  (`Law.scaled`), since the law does not say how to round. Amounts fixed elsewhere (base salary of a judge, index 100
  of the dirigentes scale, government fee tables, market average) are parameters.
* Judgement facts ("interesse … suficientemente relevante", "manifestamente abusivos", "casos excecionais",
  "distorção da concorrência", "impacto substancial", "tempo adequado") are `Bool` inputs.
* Art. 4 n.º 1 g) and n.º 2 refer back to entities "previstas no presente número": membership of a controlling entity
  in the covered set is an input. "Maioritariamente financiada" is read as more than half of the funding; "mais de
  metade" of the board is strict (`board_half_not_enough`).
* Art. 15 n.º 4 "pode ser prorrogado até ao máximo de dois meses": reading T (the whole period is at most two months
  from the request) and reading E (the extension adds up to two months to the 10 days) differ by 10 days
  (`ext_readings_differ`). Reading T is used in `replyDeadline`. Not a finding: both are within the text.
* Art. 46 n.º 3 "até 1 de maio de 2017" is read inclusively: small freguesias must publish n.º 1 c) from 2 May 2017.
* Art. 29 n.º 1 e): "uma personalidade designada por cada um dos Governos Regionais": the number of regional
  governments is a parameter (`nRegional`), so the size of CADA is `9 + nRegional`.
* Art. 29 n.º 6 "renováveis duas vezes": at most three mandates of the same member; art. 46 n.º 4 excludes mandates
  prior to / running at the entry into force of the law from the count.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* `art38_gap_n2`: art. 38 n.º 1 punishes the false declaration of a "interesse direto, pessoal, legítimo e
  constitucionalmente protegido" only when made "perante órgão ou entidade referida no n.º 1 do artigo 4.º". The same
  false declaration made to obtain nominative documents from a body covered by art. 4 n.º 2 (organismos de direito
  público), or from a former entity under art. 4 n.º 3, is the very basis of access under art. 6 n.º 5 b), yet falls
  outside the crime. Depends on reading art. 38's reference to art. 4 n.º 1 as exhaustive (strict legality in criminal
  law), on art. 6 n.º 5 applying to n.º 2 bodies through art. 4 n.º 2 ("as disposições da presente
  lei são ainda aplicáveis aos documentos detidos …"), and on n.º 1 and n.º 2 being separate sets.
  In the other reading a body of n.º 2 that decides a request for access is itself within n.º 1 i)
  ("Outras entidades no exercício de funções materialmente administrativas ou de poderes públicos"),
  and there is no gap for it. The limit to n.º 1 may also be a choice of the legislator.

## Notes (not findings)
* Art. 39: the frames of n.º 3 (alínea b) of n.º 1) are exactly half of those of n.º 2 (`frames_half`); the natural- and
  legal-person frames overlap (`frames_overlap`).
* Art. 43: 40 + 40 + 20 = 100 % (`split_total`); the article does not say where the 20 % goes if there is no
  "entidade lesada".
* Art. 25 n.º 5 excludes cultural digitisation from n.ºs 1-4, so exclusivity agreements for it are not subject to the
  publication duty of n.º 4 (only n.ºs 6-8 apply) (`cultural_no_publication_duty`).
* Art. 15 n.º 4 requires the extension to be communicated within 10 days, the same length as the original period.
* Art. 12 n.º 6 does not say whether the 10 days of art. 15 run again after the request is corrected; the period is
  counted here from the receipt of the (corrected) request given as input.

## Left out
Art. 6 n.ºs 1-2 and 7 (restriction regimes in other acts; only their effect is an input), art. 10 n.ºs 2-3 and 5
(format and indexing), art. 12 n.ºs 1-2 and 5 (content of the request, assistance), art. 14 n.ºs 2 and 4, art. 16 n.º 2
(interruption of the CPTA period, a flag only), art. 22 n.º 7, art. 25 n.º 8 (free copy, a flag), art. 27-A n.ºs 2-3
(EU delegated acts), art. 29 n.ºs 2 and 5, art. 33 n.ºs 4-5 (ajudas de custo of a diretor-geral), the amount of the
multa in art. 38, art. 41 n.º 2.
-/

namespace Law.Acts.Lei_26_2016.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Helpers -/

/-- `t` plus `k` months, day clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `t` plus `k` years. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- End of a period of `n` days from day `s` (start day excluded). -/
def endDays (s : Date) (n : Nat) : Date := Date.addDays s n

/-- The earlier of two dates. -/
def earliest (a b : Date) : Date := if a ≤ b then a else b

/-- The later of two dates. -/
def latest (a b : Date) : Date := if a ≤ b then b else a

theorem earliest_le_right (a b : Date) : earliest a b ≤ b := by
  unfold earliest; split
  · assumption
  · exact Nat.le_refl _

theorem le_trans' {a b c : Date} (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c := Nat.le_trans h1 h2

/-! ## Art. 4 — subjective scope -/

/-- The nine categories of art. 4 n.º 1 a)-i). -/
inductive Cat4 where
  | a_soberaniaAP | b_otherStateOrgan | c_institutoEAI | d_empresaPublica | e_autarquia
  | f_empresaLocal | g_privateControlled | h_publicArchive | i_adminFunctions
  deriving DecidableEq, Repr

/-- Facts needed for art. 4 n.º 1. -/
structure Facts4 where
  /-- b): the organ is exercising materially administrative functions (for the act in question). -/
  materiallyAdmin : Bool
  /-- g): covered entities control management or designate the majority of the board. -/
  controlledByCovered : Bool
  /-- h): manages archives of public character. -/
  publicArchives : Bool
  /-- i): exercises materially administrative functions or public powers (e.g. concessionaire). -/
  adminOrPublicPowers : Bool

/-- Source: Lei 26/2016 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Whether an organ / entity of a category is covered by
n.º 1: b) only "na medida em que exerçam funções materialmente administrativas", g) only if controlled by a covered
entity, h) and i) only on their functional condition. -/
def coveredN1 (c : Cat4) (f : Facts4) : Bool :=
  match c with
  | .b_otherStateOrgan => f.materiallyAdmin
  | .g_privateControlled => f.controlledByCovered
  | .h_publicArchive => f.publicArchives
  | .i_adminFunctions => f.adminOrPublicPowers
  | _ => true

/-- Facts for art. 4 n.º 2 (bodies governed by public law). -/
structure Facts4n2 where
  legalPersonality : Bool
  generalInterestNonIndustrial : Bool
  /-- funding (any unit) coming from covered entities, and total funding. -/
  fundingFromCovered : Nat
  fundingTotal : Nat
  managementControlledByCovered : Bool
  /-- members of the administration / direction / supervisory organ designated by covered entities, and total. -/
  boardDesignated : Nat
  boardTotal : Nat

/-- Source: Lei 26/2016 [corpo] art. 4 n.º 2 a)-c) (vigor 1900-01-01). Legal personality, created for needs of general
interest without industrial or commercial character, and one of: activity "maioritariamente financiada" by covered
entities (> half), management controlled by them, or organs composed "em mais de metade" by members they designate. -/
def coveredN2 (f : Facts4n2) : Bool :=
  f.legalPersonality && f.generalInterestNonIndustrial &&
    (decide (2 * f.fundingFromCovered > f.fundingTotal) || f.managementControlledByCovered ||
      decide (2 * f.boardDesignated > f.boardTotal))

/-- Exactly half of the board designated by covered entities does not satisfy n.º 2 c). -/
theorem board_half_not_enough (k : Nat) :
    coveredN2 ⟨true, true, 0, 1, false, k, 2 * k⟩ = false := by
  simp [coveredN2]

/-- Source: Lei 26/2016 [corpo] art. 4 n.º 3 (vigor 1900-01-01). The law applies to a document of an entity if the
entity is covered now, or was covered at the time the document corresponds to ("relativamente aos documentos
correspondentes a esse período"). `subjectAt t` says whether n.ºs 1-2 were met at time `t`. -/
def appliesToDocument (subjectAt : Date → Bool) (docTime now : Date) : Bool :=
  subjectAt now || subjectAt docTime

/-- Source: Lei 26/2016 [corpo] art. 4 n.º 4 a)-b) (vigor 1900-01-01). The environmental-information rules also apply to
a person of the indirect administration of covered entities with environment-related attributions / public functions /
public services, or to anyone holding environmental information on behalf of a covered entity. -/
def envRulesApply (covered indirectEnvFunctions holdsOnBehalf : Bool) : Bool :=
  covered || indirectEnvFunctions || holdsOnBehalf

/-- How an entity falls under art. 4 (used for art. 38). -/
inductive Scope4 where
  | n1 | n2 | former | envOnly | outside
  deriving DecidableEq, Repr

/-- Source: Lei 26/2016 [corpo] art. 4 n.ºs 1-4 (vigor 1900-01-01). The general provisions of the law (incl. art. 6
on nominative documents) reach n.º 1 and n.º 2 entities and former entities (n.º 3); n.º 4 entities only for
environmental information. -/
def generalRulesApply : Scope4 → Bool
  | .n1 | .n2 | .former => true
  | _ => false

/-! ## Art. 6 — restrictions -/

/-- Source: Lei 26/2016 [corpo] art. 6 n.º 3 (vigor 2021-08-27). Access to preparatory documents / documents of
unfinished procedures may be deferred until the decision, the archiving, or one year after elaboration, "consoante o
evento que ocorra em primeiro lugar". -/
def deferralEnd (elaborated : Date) (decision archived : Option Date) : Date :=
  let y := addYears elaborated 1
  let d := match decision with | some x => earliest x y | none => y
  match archived with | some x => earliest x d | none => d

/-- The n.º 3 deferral never exceeds one year after elaboration, whatever happens to the procedure. -/
theorem deferral_le_one_year (e : Date) (d a : Option Date) : deferralEnd e d a ≤ addYears e 1 := by
  unfold deferralEnd
  cases d <;> cases a <;> simp only
  · exact Nat.le_refl _
  · exact earliest_le_right _ _
  · exact earliest_le_right _ _
  · exact le_trans' (earliest_le_right _ _) (earliest_le_right _ _)

/-- Source: Lei 26/2016 [corpo] art. 6 n.º 4 (vigor 2021-08-27). Access to audits, inspections, inquiries may be deferred
until the end of the period to institute disciplinary proceedings (`disciplinaryEnd`, from other law). -/
def auditAccessAllowed (deferred : Bool) (disciplinaryEnd t : Date) : Bool :=
  !deferred || decide (disciplinaryEnd < t)

/-- Source: Lei 26/2016 [corpo] art. 6 n.º 5 a)-b) (vigor 2021-08-27). A third party has access to nominative documents
only with a written authorisation of the data subject explicit and specific as to purpose and type of data, or by
demonstrating a direct, personal, legitimate, constitutionally protected and sufficiently relevant interest after the
proportionality balance (`relevantInterest`, judgement). -/
def thirdPartyNominative (writtenAuth explicitPurpose explicitDataType relevantInterest : Bool) : Bool :=
  (writtenAuth && explicitPurpose && explicitDataType) || relevantInterest

/-- Source: Lei 26/2016 [corpo] art. 6 n.º 6 (vigor 2021-08-27). Third-party access to documents with commercial,
industrial or internal business secrets: written authorisation of the company or a relevant interest (judgement). -/
def thirdPartyTradeSecret (writtenAuthCompany relevantInterest : Bool) : Bool :=
  writtenAuthCompany || relevantInterest

/-- Result of a request after the restrictions. -/
inductive AccessResult where
  | full | partialAccess | refused
  deriving DecidableEq, Repr

/-- Source: Lei 26/2016 [corpo] art. 6 n.ºs 1, 7, 8 (vigor 2021-08-27). A document with restricted content
(classification under n.º 1, decision under n.º 7 or another restriction) is communicated partially whenever the
reserved information can be expunged; otherwise access is refused (or subject to authorisation). -/
def communicate (restricted expurgable : Bool) : AccessResult :=
  if !restricted then .full else if expurgable then .partialAccess else .refused

/-- Basis of a request. -/
inductive Basis where
  | adminDocs | personalData | other
  deriving DecidableEq, Repr

/-- Source: Lei 26/2016 [corpo] art. 6 n.º 9 (vigor 2021-08-27). For nominative documents without sensitive data (ethnic
origin, political opinions, religion, union membership, genetic, biometric, health, private life, sexual life or
orientation), absent another basis indicated by the requester, the request is presumed to be based on the right of access
to administrative documents. -/
def presumedBasis (sensitiveData : Bool) (indicated : Option Basis) : Option Basis :=
  match indicated with
  | some b => some b
  | none => if sensitiveData then none else some .adminDocs

/-! ## Art. 10 and art. 46 n.º 3 — active disclosure -/

/-- Source: Lei 26/2016 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Publication "de forma periódica e atualizada, no
mínimo semestralmente": the next update is due at most six months after the previous one. -/
def updateOnTime (last next : Date) : Bool := decide (next ≤ addMonths last 6)

/-- The items of art. 10 n.º 1 a)-d). -/
inductive Item10 where
  | a_freeDocs | b_contacts | c_transparency | d_reuseRules
  deriving DecidableEq, Repr

/-- End of the transitional period for small freguesias.
Source: Lei 26/2016 [corpo] art. 46 n.º 3 (vigor 2021-08-27). -/
def smallFreguesiaTransitionEnd : Date := ⟨2017, 5, 1⟩

/-- Threshold of voters of art. 10 n.º 6 and art. 46 n.º 3. -/
def smallFreguesiaVoters : Nat := 10000

/-- Source: Lei 26/2016 [corpo] art. 10 n.ºs 1, 6 (vigor 1900-01-01); Lei 26/2016 [corpo] art. 46 n.º 3 (vigor
2021-08-27). Whether item `i` is mandatory at date `t`: optional for freguesias with fewer than 10 000 voters except
alínea c); for alínea c) those freguesias had until 1 May 2017 (read inclusively). -/
def mustPublish (i : Item10) (freguesia : Bool) (voters : Nat) (t : Date) : Bool :=
  let small := freguesia && decide (voters < smallFreguesiaVoters)
  if !small then true
  else match i with
    | .c_transparency => decide (smallFreguesiaTransitionEnd < t)
    | _ => false

/-- For small freguesias the transparency item becomes compulsory exactly on 2 May 2017. -/
theorem small_freguesia_c_cliff (v : Nat) (h : v < 10000) :
    mustPublish .c_transparency true v ⟨2017, 5, 1⟩ = false ∧
    mustPublish .c_transparency true v ⟨2017, 5, 2⟩ = true := by
  simp [mustPublish, smallFreguesiaVoters, smallFreguesiaTransitionEnd, h]
  decide

/-- Source: Lei 26/2016 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Items of n.º 1 c) stay available for two years, or for
local authorities for the duration of a mandate (`mandateYears`), counted after the end of their period of validity
when applicable (`from`), or for the adequate time if longer (`adequateEnd`). -/
def availableUntil (from_ : Date) (autarquia : Bool) (mandateYears : Nat) (adequateEnd : Date) : Date :=
  latest (addYears from_ (if autarquia then mandateYears else 2)) adequateEnd

/-! ## Art. 12 — request -/

/-- Source: Lei 26/2016 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Verbal requests: the entity may accept them, and must
when the law so determines. -/
def verbalRequestAccepted (lawRequires entityAccepts : Bool) : Bool := lawRequires || entityAccepts

/-- Source: Lei 26/2016 [corpo] art. 12 n.º 4 (vigor 1900-01-01). A complaint to CADA presupposes a written request or,
at least, the written formalisation of the refusal of a verbal request. -/
def complaintPrecondition (writtenRequest verbalRefusalInWriting : Bool) : Bool :=
  writtenRequest || verbalRefusalInWriting

/-- Source: Lei 26/2016 [corpo] art. 12 n.º 6 (vigor 1900-01-01). An insufficiently precise request: within five days of
its receipt the entity indicates the deficiency and invites the requester to correct it. -/
def invitationDeadline (receipt : Date) : Date := endDays receipt 5

/-! ## Art. 14 — reproduction fees -/

/-- Inputs of a fee under art. 14 n.º 1 (all amounts in cents). -/
structure FeeIn where
  machines : Cents
  materials : Cents
  service : Cents
  marketAverage : Cents
  /-- b): certidão of a fee-bearing administrative activity, and the reasonable surcharge. -/
  certidaoOfFeeActivity : Bool
  surcharge : Cents
  /-- c): anonymisation cost (when required by law) and postage (postal delivery). -/
  anonymisationRequired : Bool
  anonymisation : Cents
  postal : Bool
  postage : Cents
  /-- d): reproduction by electronic means. -/
  electronic : Bool

/-- Source: Lei 26/2016 [corpo] art. 14 n.º 1 a)-d) (vigor 1900-01-01). Fee: sum of proportional costs of machines,
materials and service, not above the market average; plus the certidão surcharge (b), anonymisation and postage (c);
nothing at all for electronic reproduction (d). -/
def baseFee (f : FeeIn) : Cents :=
  if f.electronic then 0
  else min (f.machines + f.materials + f.service) f.marketAverage
    + (if f.certidaoOfFeeActivity then f.surcharge else 0)
    + (if f.anonymisationRequired then f.anonymisation else 0)
    + (if f.postal then f.postage else 0)

/-- Who pays. -/
structure Payer where
  /-- n.º 5: ONGA asking for environmental information. -/
  ongaEnvInfo : Bool
  /-- n.º 6: beneficiary of apoio judiciário, information needed for that process. -/
  legalAidForProcess : Bool
  /-- n.º 7: victim of domestic violence / association, information for protection or judicial action. -/
  dvVictimForProtection : Bool

/-- Source: Lei 26/2016 [corpo] art. 14 n.ºs 5-7 (vigor 1900-01-01). Rate of the fee payable (milli-percent): 0 for the
exemptions of n.ºs 6-7, 50 % for an ONGA (environmental information), 100 % otherwise. -/
def payableRate (p : Payer) : Rate :=
  if p.legalAidForProcess || p.dvVictimForProtection then 0
  else if p.ongaEnvInfo then 50000 else 100000

/-- Amount payable, exact, in units of 10⁻⁵ cent. -/
def payable (f : FeeIn) (p : Payer) : Int := scaled (baseFee f) (payableRate p)

/-- Electronic reproduction is free for everyone. -/
theorem electronic_free (f : FeeIn) (p : Payer) (h : f.electronic = true) : payable f p = 0 := by
  simp [payable, baseFee, h, scaled]

/-- The cost part never exceeds the market average (n.º 1 a)). -/
theorem cost_le_market (f : FeeIn) (h : f.electronic = false) (hc : f.certidaoOfFeeActivity = false)
    (ha : f.anonymisationRequired = false) (hp : f.postal = false) : baseFee f ≤ f.marketAverage := by
  simp only [baseFee, h, hc, ha, hp]
  simp
  exact Int.min_le_right _ _

/-- Source: Lei 26/2016 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Entities with autonomous taxing power may not exceed by
more than 100 % the values fixed by the Government (which apply while they have no own table). -/
def localFeeOk (own : Option Cents) (gov : Cents) : Bool :=
  match own with
  | none => true
  | some x => decide (x ≤ 2 * gov)

/-- Fee applicable at a local entity: its own table if any, else the Government value. -/
def localFee (own : Option Cents) (gov : Cents) : Cents := own.getD gov

/-! ## Art. 15 — reply to an access request -/

/-- The outcomes of art. 15 n.º 1 a)-e). -/
inductive Reply15 where
  | a_consultation | b_reproduction | c_refusal | d_notHeld | e_askCADA
  deriving DecidableEq, Repr

/-- Source: Lei 26/2016 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Ordinary period for the reply: 10 days. -/
def replyDays : Nat := 10

/-- Source: Lei 26/2016 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Valid extension: exceptional case (volume /
complexity, judgement) and requester informed with reasons within 10 days. -/
def extensionValid (r : Date) (exceptional : Bool) (informed : Option Date) : Bool :=
  exceptional && match informed with | some d => decide (d ≤ endDays r replyDays) | none => false

/-- Source: Lei 26/2016 [corpo] art. 15 n.ºs 1, 3-4 (vigor 1900-01-01). Last day for the reply to a request received on
`r`: 10 days; with a valid extension up to two months (reading T: two months from the request); a manifestly abusive
request need not be satisfied (`none`). -/
def replyDeadline (r : Date) (abusive exceptional : Bool) (informed : Option Date) : Option Date :=
  if abusive then none
  else if extensionValid r exceptional informed then some (latest (endDays r replyDays) (addMonths r 2))
  else some (endDays r replyDays)

/-- Reading E of n.º 4: the extension adds up to two months to the 10 days. -/
def extendedEndE (r : Date) : Date := addMonths (endDays r replyDays) 2

/-- Reading T of n.º 4: at most two months in all. -/
def extendedEndT (r : Date) : Date := addMonths r 2

/-- The two readings of n.º 4 differ by 10 days (request on 1 March 2027: 1 May vs 11 May). -/
theorem ext_readings_differ :
    extendedEndT ⟨2027, 3, 1⟩ = ⟨2027, 5, 1⟩ ∧ extendedEndE ⟨2027, 3, 1⟩ = ⟨2027, 5, 11⟩ := by
  decide

/-! ## Art. 16 — complaint to CADA -/

/-- Grounds of a complaint (n.º 1). -/
inductive Ground16 where
  | noReply | refusal | partialSatisfaction | otherLimiting
  deriving DecidableEq, Repr

/-- Source: Lei 26/2016 [corpo] art. 16 n.º 1 (vigor 1900-01-01); Lei 26/2016 [corpo] art. 12 n.º 4 (vigor 1900-01-01).
The requester may complain within 20 days of the trigger (end of the reply period for silence, notification of the
decision otherwise), provided the request (or the refusal of a verbal one) is in writing. -/
def complaintAdmissible (writtenRequest verbalRefusalInWriting : Bool) (trigger filed : Date) : Bool :=
  complaintPrecondition writtenRequest verbalRefusalInWriting && decide (trigger ≤ filed) &&
    decide (filed ≤ endDays trigger 20)

/-- Source: Lei 26/2016 [corpo] art. 16 n.ºs 3-5 (vigor 1900-01-01). Deadlines after a complaint (or a consultation under
art. 15 n.º 1 e)): unless rejected in limine, CADA invites the entity to answer within 10 days; CADA reports within 40
days; the entity decides within 10 days of receiving the report. -/
structure CADATimes where
  entityAnswerDays : Option Nat
  reportDays : Nat
  finalDecisionDays : Nat

def cadaTimes (liminarRejection : Bool) : CADATimes :=
  ⟨if liminarRejection then none else some 10, 40, 10⟩

/-- Source: Lei 26/2016 [corpo] art. 16 n.ºs 5-6 (vigor 1900-01-01). The final decision, or its absence at the end of the
10 days after the report is received, can be challenged in the administrative courts. -/
def challengeable (reportReceived t : Date) (decided : Bool) : Bool :=
  decided || decide (endDays reportReceived 10 < t)

/-! ## Art. 22 — reply to a reuse request -/

/-- Source: Lei 26/2016 [corpo] art. 22 n.ºs 1, 5, 6 (vigor 2021-08-27). Last day of the reply to a reuse request: 10
days, extendable once by an equal period for extensive or complex requests, the requester being informed within at most
five days; not applicable to education / research establishments and research funders (`none`). -/
def reuseExtOk (r : Date) (complex : Bool) (informed : Option Date) : Bool :=
  complex && match informed with | some d => decide (d ≤ endDays r 5) | none => false

def reuseDeadline (r : Date) (exempt complex : Bool) (informed : Option Date) : Option Date :=
  if exempt then none
  else some (endDays r (if reuseExtOk r complex informed then 20 else 10))

/-- The reuse reply never takes more than 20 days. -/
theorem reuse_le_20 (r : Date) (c : Bool) (i : Option Date) (d : Date) (h : reuseDeadline r false c i = some d) :
    d = endDays r 10 ∨ d = endDays r 20 := by
  simp only [reuseDeadline, if_neg (Bool.false_ne_true), Option.some.injEq] at h
  subst h
  by_cases hb : reuseExtOk r c i = true
  · rw [if_pos hb]; exact Or.inr rfl
  · rw [if_neg hb]; exact Or.inl rfl

/-- Refusal grounds of a reuse request (n.º 2 is a closed list). -/
inductive ReuseRefusal where
  | legalViolation | noDutyToHold | other
  deriving DecidableEq, Repr

/-- Source: Lei 26/2016 [corpo] art. 22 n.º 2 (vigor 2021-08-27). Reuse may be refused only for violation of legal
provisions or when the entity no longer has an obligation to produce, hold or store the information. -/
def refusalAllowed : ReuseRefusal → Bool
  | .legalViolation | .noDutyToHold => true
  | .other => false

/-- Source: Lei 26/2016 [corpo] art. 22 n.ºs 3-4 (vigor 2021-08-27). When copyright / related-rights ownership is the
ground of refusal, the entity must name the right-holder or the licensor, unless it is a library (incl. of higher
education), a museum or an archive. -/
def mustNameRightHolder (ownershipIsGround libraryMuseumArchive : Bool) : Bool :=
  ownershipIsGround && !libraryMuseumArchive

/-! ## Art. 25 — exclusivity agreements -/

/-- Source: Lei 26/2016 [corpo] art. 25 n.ºs 1-5 (vigor 2021-08-27); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Outside cultural digitisation, agreements create no exclusivity
unless needed for a service of public interest; then the justification is reviewed at least every
three years and the agreement is published on dados.gov at least two months before entry into force.
-/
def exclusivityOk (cultural neededPublicService : Bool) (published entry lastReview nextReview : Date) : Bool :=
  cultural ||
    (neededPublicService && decide (published ≤ mesesAntes entry 2) &&
      decide (nextReview ≤ addYears lastReview 3))

/-- Source: Lei 26/2016 [corpo] art. 25 n.ºs 6-8 (vigor 2021-08-27). Cultural digitisation: exclusivity should not exceed
10 years; if exceeded, review in that (11th) year and then every seven years; the free copy is delivered. Returns the
years (counted from the start) in which a review is due, up to `horizon`. -/
def culturalReviewYears (durationYears horizon : Nat) : List Nat :=
  if durationYears ≤ 10 then []
  else (List.range (horizon + 1)).filter (fun y => decide (11 ≤ y ∧ y ≤ durationYears ∧ (y - 11) % 7 = 0))

/-- Source: Lei 26/2016 [corpo] art. 25 n.ºs 9-10 (vigor 2021-08-27); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Provisions or practices that limit reuse without formal
exclusivity: published two months before entry into force, reviewed at least every three years. -/
def limitingPracticeOk (published entry lastReview nextReview : Date) : Bool :=
  decide (published ≤ mesesAntes entry 2) && decide (nextReview ≤ addYears lastReview 3)

/-- Published on 31 December for 28 February: the last day was 28 December. -/
example :
    limitingPracticeOk ⟨2025, 12, 31⟩ ⟨2026, 2, 28⟩ ⟨2026, 2, 28⟩ ⟨2027, 2, 28⟩ = false := by decide

/-- n.º 5 lifts n.º 4 for cultural digitisation: such an agreement is acceptable even if never published in advance. -/
theorem cultural_no_publication_duty (p e l n : Date) : exclusivityOk true false p e l n = true := rfl

/-- A 25-year cultural exclusivity is reviewed in years 11, 18 and 25. -/
theorem cultural_reviews_25 : culturalReviewYears 25 30 = [11, 18, 25] := by decide

/-! ## Art. 27-A — high-value datasets -/

/-- The thematic categories of art. 27-A n.º 1. -/
inductive HVCategory where
  | geospatial | earthEnvironment | meteorological | statistics | companies | mobility
  deriving DecidableEq, Repr

/-- Holder of a high-value dataset (n.º 4). -/
inductive HVHolder where
  | publicCompany | libraryMuseumArchive | revenueBody | otherPublic
  deriving DecidableEq, Repr

/-- Source: Lei 26/2016 [corpo] art. 27-A n.ºs 3-4 (vigor 2021-08-27). Specific high-value datasets are available free
of charge, except: public companies when that distorts competition; libraries, museums, archives; bodies required to
generate revenue when there is a substantial budget impact, until two years after the entry into force of the delegated
act (inclusive). -/
def hvFree (h : HVHolder) (distortion substantialImpact : Bool) (delegatedActEntry t : Date) : Bool :=
  match h with
  | .publicCompany => !distortion
  | .libraryMuseumArchive => false
  | .revenueBody => !(substantialImpact && decide (t ≤ addYears delegatedActEntry 2))
  | .otherPublic => true

/-- The revenue-body exception is temporary: from two years after the delegated act on, the datasets are free. -/
theorem revenue_exception_expires (s t : Date) (b : Bool) (h : addYears s 2 < t) :
    hvFree .revenueBody false b s t = true := by
  have : ¬ (t ≤ addYears s 2) := fun h' => absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)
  simp [hvFree, this]

/-! ## Art. 29 and art. 46 n.º 4 — composition and mandates of CADA -/

/-- Source: Lei 26/2016 [corpo] art. 29 n.º 1 a)-h) (vigor 2020-08-13). Number of members: 1 judge (president) + 2
elected by the AR + 1 law professor + 2 government + one per regional government + 1 ANMP + 1 lawyer + 1 CNPD. -/
def cadaSize (nRegional : Nat) : Nat := 1 + 2 + 1 + 2 + nRegional + 1 + 1 + 1

/-- Source: Lei 26/2016 [corpo] art. 29 n.º 3 (vigor 2020-08-13). Members take office within the 10 days following the
publication of the designation in the 1.ª série. -/
def posseDeadline (publication : Date) : Date := endDays publication 10

/-- Source: Lei 26/2016 [corpo] art. 29 n.ºs 4-5 (vigor 2020-08-13). Mandates are of three years (members of b): the
duration of the legislature), ceasing only when the new members take office: the mandate runs until the later of its
term and the new members' posse. -/
def mandateEnds (start : Date) (electedByAR : Bool) (legislatureEnd newPosse : Date) : Date :=
  latest (if electedByAR then legislatureEnd else addYears start 3) newPosse

/-- Source: Lei 26/2016 [corpo] art. 29 n.º 6 (vigor 2020-08-13); Lei 26/2016 [corpo] art. 46 n.º 4 (vigor 2021-08-27).
Mandates are renewable twice: a member may start a new mandate if fewer than three countable mandates were served;
mandates before or running at the entry into force of the law (`lawEntry`) do not count. -/
def mayStartMandate (lawEntry : Date) (pastMandateStarts : List Date) : Bool :=
  decide ((pastMandateStarts.filter (fun s => decide (lawEntry < s))).length < 3)

/-- Old mandates never block a new one: only mandates started after the law count. -/
theorem old_mandates_ignored (e : Date) (old : List Date) (h : ∀ s ∈ old, s ≤ e) :
    mayStartMandate e old = true := by
  have : old.filter (fun s => decide (e < s)) = [] := by
    rw [List.filter_eq_nil_iff]
    intro s hs hlt
    have h1 := h s hs
    simp only [decide_eq_true_eq] at hlt
    exact absurd (Nat.lt_of_lt_of_le hlt h1) (Nat.lt_irrefl _)
  simp [mayStartMandate, this]

/-! ## Art. 30 is triaged (organisational). -/

/-! ## Art. 33 — remuneration -/

/-- Source: Lei 26/2016 [corpo] art. 33 n.º 1 (vigor 1900-01-01). The president: remuneration of a judge of the STA plus a
monthly representation allowance of 20 % of the base salary (exact, 10⁻⁵ cent). -/
def presidentRepresentation (baseSalary : Cents) : Int := scaled baseSalary 20000

/-- Source: Lei 26/2016 [corpo] art. 33 n.ºs 2-3 (vigor 1900-01-01). Other members: an allowance of 25 % of index 100 of
the dirigentes scale, plus 5 % of it per CADA session attended; nothing of this for the president (exact, 10⁻⁵ cent). -/
def memberAllowance (president : Bool) (index100 : Cents) (sessions : Nat) : Int :=
  if president then 0 else scaled index100 25000 + scaled index100 (5000 * (sessions : Int))

/-- Five sessions double the fixed allowance of a non-president member. -/
theorem five_sessions_double (i : Cents) : memberAllowance false i 5 = 2 * scaled i 25000 := by
  simp [memberAllowance, scaled]; omega

/-! ## Art. 38 — false declaration of interest -/

/-- Source: Lei 26/2016 [corpo] art. 38 n.ºs 1-2 (vigor 1900-01-01). Crime: with the intent of unduly accessing nominative
data, falsely declaring or attesting, before an organ or entity of art. 4 n.º 1, to hold a direct, personal, legitimate
and constitutionally protected interest; attempt punishable. -/
def art38Crime (intent falseDeclaration : Bool) (scope : Scope4) : Bool :=
  intent && falseDeclaration && scope == .n1

/-- Source: Lei 26/2016 [corpo] art. 38 n.º 1 (vigor 1900-01-01). Penalty: prison up to one year (12 months) or a fine. -/
inductive Penalty38 where
  | prison (months : Nat) | fine
  deriving DecidableEq, Repr

def penaltyLawful : Penalty38 → Bool
  | .prison m => decide (1 ≤ m ∧ m ≤ 12)
  | .fine => true

/-- Finding, if art. 4 n.ºs 1 and 2 are separate sets: art. 6 n.º 5 governs nominative documents
held by art. 4 n.º 2 bodies and former entities, but the false declaration of interest made to them
is outside art. 38. -/
theorem art38_gap_n2 :
    (generalRulesApply .n2 = true ∧ art38Crime true true .n2 = false) ∧
    (generalRulesApply .former = true ∧ art38Crime true true .former = false) := by decide

/-! ## Art. 39 — coimas -/

/-- The infractions of art. 39 n.º 1 a)-c). -/
inductive Infr39 where
  | a_noAuthorisation | b_conditions | c_unpaid
  deriving DecidableEq, Repr

/-- Source: Lei 26/2016 [corpo] art. 39 n.ºs 2-3 (vigor 1900-01-01). Coima frame (min, max) in cents: a) and c):
300-3 500 € (natural person), 2 500-25 000 € (legal person); b): 150-1 750 € / 1 250-12 500 €. -/
def frame39 (i : Infr39) (legalPerson : Bool) : Cents × Cents :=
  match i, legalPerson with
  | .b_conditions, false => (15000, 175000)
  | .b_conditions, true => (125000, 1250000)
  | _, false => (30000, 350000)
  | _, true => (250000, 2500000)

/-- Coima within the frame (n.º 4: attempt punishable, same frame as read here). -/
def coimaLawful (i : Infr39) (legalPerson : Bool) (c : Cents) : Bool :=
  decide ((frame39 i legalPerson).1 ≤ c ∧ c ≤ (frame39 i legalPerson).2)

/-- The b) frames are exactly half of the a)/c) frames. -/
theorem frames_half (lp : Bool) :
    2 * (frame39 .b_conditions lp).1 = (frame39 .a_noAuthorisation lp).1 ∧
    2 * (frame39 .b_conditions lp).2 = (frame39 .a_noAuthorisation lp).2 ∧
    frame39 .a_noAuthorisation lp = frame39 .c_unpaid lp := by
  cases lp <;> decide

/-- Natural- and legal-person frames overlap for every infraction (legal minimum ≤ natural maximum). -/
theorem frames_overlap (i : Infr39) : (frame39 i true).1 ≤ (frame39 i false).2 := by
  cases i <;> decide

/-! ## Art. 41 — impugnação -/

/-- Source: Lei 26/2016 [corpo] art. 41 n.ºs 1, 3 (vigor 2021-08-27). Reclamação within 10 days of the notification; if
CADA keeps its deliberation it remits the reclamação to the Ministério Público within 10 days (of the reclamação). -/
def reclamacaoOnTime (notified filed : Date) : Bool :=
  decide (notified ≤ filed) && decide (filed ≤ endDays notified 10)

def remittanceDeadline (reclamacao : Date) : Date := endDays reclamacao 10

/-! ## Art. 43 — destination of coimas -/

/-- Source: Lei 26/2016 [corpo] art. 43 a)-c) (vigor 2021-08-27). Coima proceeds: 40 % CADA, 40 % State, 20 % injured
entity (exact, 10⁻⁵ cent). -/
def split43 (amount : Cents) : Int × Int × Int :=
  (scaled amount 40000, scaled amount 40000, scaled amount 20000)

/-- The three shares add up to the whole amount. -/
theorem split_total (x : Cents) :
    (split43 x).1 + (split43 x).2.1 + (split43 x).2.2 = scaled x 100000 := by
  simp [split43, scaled]; omega

/-! ## Art. 46 — transitional rules -/

/-- Source: Lei 26/2016 [corpo] art. 46 n.ºs 1-2 (vigor 2021-08-27). An existing exclusivity agreement not conforming to
art. 25 lapses at the end of the contract (an earlier lapse stands): it remains effective at `t` only if conforming,
or not yet lapsed and `t` is within the contract term. -/
def existingAgreementEffective (conforming alreadyLapsed : Bool) (contractEnd t : Date) : Bool :=
  !alreadyLapsed && (conforming || decide (t ≤ contractEnd))

end Law.Acts.Lei_26_2016.P007
