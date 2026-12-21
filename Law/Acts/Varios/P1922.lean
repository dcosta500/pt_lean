import Law.Common
import Law.Justica.Magistrados

/-!
# Varios batch 1922 — DRR 9/2025/M, Lei 2/1990, Lei 61/1993, Lei 27/1996, Lei 103/1997, Lei 33/1998,
# Lei 2/1998, Lei 17/2003

## Articles formalized (all 29 in the batch)
* DRR 9/2025/M [decreto] art. 26: 45-day deadline for the SRTAC organic decrees.
* Lei 2/1990 [decreto] art. 4: exclusion of officials indexed to magistrates; gross-pay ceiling (parameter).
* Lei 61/1993 [corpo] arts. 3, 4, 5, 7, 11, 12 (legislative authorisation on tax crimes, RJIFNA): qualifying
  circumstances of fraude fiscal (1 000 / 2 000 contos), penalty frames of art. 4 a)–e), general fine ranges and
  day-rates of art. 5, publication / dissolution accessory penalties, archiving and the 1/2 – 1/3 reductions of
  art. 7, coima bounds of art. 11 (2 000$00; 20 000 / 5 000 contos, halved for natural persons), 90-day duration.
* Lei 27/1996 [corpo] arts. 6, 11, 14: 30-day hearing / opinion and 60-day follow-up, standing, 20-day MP duty and
  5-year limit, size of the administrative commission (3 / 5) and the 90-day election.
* Lei 103/1997 [corpo] arts. 2, 5, 6: full deduction of amounts invested by the founder club, 20 % of image
  rights (players and coaches only), reorganisation types and the 30-day tacit opinion, 5-year art. 74 CIRC window.
* Lei 33/1998 [corpo] art. 6: 30-day council opinion when the assembly amends the draft regulation.
* Lei 2/1998 [corpo] arts. 4, 5, 7, 8, 9, 12, 15: eligibility of advisers (STJ: Bom com distinção, 5–15 years;
  others: CEJ surplus or court officials with 5 years and Bom), 3-month course and ranking, 3-year commission
  renewable twice by one year, alternation, transfer after one year, 2/3 study grant, CEJ access after 3 years.
* Lei 17/2003 [corpo] arts. 6, 7: 20 000 signatures (paper + electronic may be added), committee of 5 to 10.

## Modelling choices and readings
* Lei 61/1993 amounts in escudos (ℕ; 1 conto = 1 000$00). Prison in months. "Limites máximos abstractamente
  estabelecidos" (art. 4 a), b)) read as the art. 5 maxima: days × maximum day-rate (360 × 100 000$00 for natural
  persons, 1 000 × 500 000$00 for legal persons).
* "Acumulação de mais de um dos tipos de circunstâncias" (art. 4 a)) = at least two of the art. 3 n.º 1 c) types.
* Art. 4 a) gives two exceptions; `fraudFrame` applies them in the written order (accumulation first) — see Findings.
* Art. 4 b) "superior a 5000 contos" / "inferior a 250000$00": exactly 250 000$00 falls in the general frame.
* Art. 7: the reductions are kept exact in sixths of the penalty (`reduced6`). "Verificados os requisitos referidos
  na alínea a)" read as the substantive requisites (not the pre-trial stage, which would make reduction at sentence
  impossible).
* Art. 12 and the other day periods: end = start + n days (`Date.addDays`). Year periods add to the year field
  (a 29 February start is not normalised).
* Judgment facts ("forte gravidade", "interesse directo", "aptidões técnicas", municipal interest …) are Bool inputs.
  The Lei 102/88 art. 3 ceiling (Lei 2/1990), the auditor grant and the fixation allowance (Lei 2/1998 art. 12) are
  parameters. The court-official classification of Lei 2/1998 art. 5 b) reuses the `Classif` scale.
* Lei 2/1998 art. 7 n.º 2 tie-break (art. 6 n.º 4: age / seniority) is an input key; higher key wins.

## Findings
* `fraud_exceptions_overlap`: depends on the reading. Lei 61/1993 art. 4 a) has two exceptions:
  «salvo se se verificar a acumulação de mais de um dos tipos de circunstâncias referidos na alínea
  c) do n.º 1 do artigo anterior, em que a pena aplicável é exclusivamente de prisão de um até cinco
  anos, ou salvo se a vantagem patrimonial pretendida não for superior a 100000$00, caso em que a
  pena será de multa até 60 dias». A fraud with two non-value circumstances (e.g. abuse by an
  official and falsified books) and an advantage of up to 100 000$00 meets both.
  - If neither exception prevails, the text prescribes prison only and fine only for the same fraud.
  - If one is special (the second for the small value, or the first for the gravity of the means),
    the other gives way. No defect. `fraudFrame` applies the first one.

  Spent authorisation (art. 12), so the effect is on what the Government was authorised to enact.

## Notes (not findings)
* Art. 4 a): for a natural person with an advantage above 36 000 contos and a single circumstance, the fine floor
  (the advantage) exceeds the abstract maximum; the text itself says the fine may not exceed the maximum, so the
  floor is clamped (`fraud_floor_above_cap`). In art. 4 b) this never happens because amounts above 5 000 contos
  are prison-only (`abuse_floor_within_cap`).
* All art. 4 day maxima and prison maxima fall inside the art. 5 a) ranges (`art4_within_art5`).
* Art. 5 a) reads "aos crimes fiscais cometidos por pessoas singulares … de 20 até 1000 dias para as pessoas
  colectivas": drafting slip, read as applying to both.
* Lei 2/1998: STJ advisers serve 3 years non-renewable (art. 4); other advisers up to 5 years (art. 8)
  (`stj_term_shorter`).
* Lei 27/1996 art. 11: the 20-day MP duty runs from knowledge; it can end after the 5-year limit (no rule extends it).

## Left out
Lei 61/1993 art. 3 n.os 2–4 (typification, no computable element beyond what art. 4 c)–e) uses), art. 5 c) and the
penalty-substitution references; competence and procedure paragraphs (Lei 27/1996 art. 6 n.os 1–3, art. 11 n.º 1,
art. 14 n.º 4; Lei 2/1998 art. 9 n.os 1–3; Lei 17/2003 art. 6 n.os 2, 3, 5, art. 7 n.º 2; Lei 103/1997 art. 5 n.os 3, 4, 7,
art. 6 n.os 2–3).
-/

namespace Law.Acts.Varios.P1922
open Law
open Law.Justica.Magistrados (Classif)

/-- Later of two dates. -/
def dmax (a b : Date) : Date := if a ≤ b then b else a

/-- Same day `k` years later (no 29-February normalisation). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## DRR 9/2025/M -/

/-- Source: DRR 9/2025/M [decreto] art. 26 (vigor 1900-01-01). The organic-decree drafts of the SRTAC services must
be ready for approval within 45 days from the decree's entry into force. -/
def organicDraftsOnTime (entryIntoForce ready : Date) : Bool :=
  decide (ready ≤ entryIntoForce.addDays 45)

/-! ## Lei 2/1990 -/

/-- Source: Lei 2/1990 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The law does not apply to civil servants whose pay
is indexed to magistrates' pay. -/
def lei2_1990Applies (indexedToMagistrates : Bool) : Bool := !indexedToMagistrates

/-- Source: Lei 2/1990 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Gross pay from the law's effects may not exceed
the ceiling of Lei 102/88 art. 3 (`ceiling`, a parameter). -/
def lei2_1990Pay (gross ceiling : Nat) : Nat := min gross ceiling

/-! ## Lei 61/1993 — authorisation on tax crimes (amounts in escudos) -/

/-- Facts of a fraude fiscal case relevant to art. 3 n.º 1 c) and art. 4 a). -/
structure FraudCase where
  advantage : Nat            -- vantagem patrimonial ilegítima pretendida (escudos)
  legalPerson : Bool
  officialAbuse : Bool       -- agent is an official who gravely abused his functions
  officialHelp : Bool        -- helped by an official with grave abuse
  collusion : Bool           -- colluded with third parties bound by accessory obligations
  documentsTampered : Bool   -- falsified / hid / destroyed / refused books or documents
  falseDocumentsUsed : Bool  -- used documents knowing them falsified by third parties
  deriving Repr

/-- Source: Lei 61/1993 [corpo] art. 3 n.º 1 c) (vigor 1900-01-01). Value circumstance: advantage above 1 000 contos
(natural persons) or 2 000 contos (legal persons). -/
def valueCircumstance (c : FraudCase) : Bool :=
  if c.legalPerson then decide (c.advantage > 2000000) else decide (c.advantage > 1000000)

/-- Source: Lei 61/1993 [corpo] art. 3 n.º 1 c) (vigor 1900-01-01). Number of circumstance types present; the
concealment is qualified when at least one holds. -/
def circumstanceCount (c : FraudCase) : Nat :=
  [valueCircumstance c, c.officialAbuse, c.officialHelp, c.collusion, c.documentsTampered,
   c.falseDocumentsUsed].countP id

def qualifiedConcealment (c : FraudCase) : Bool := decide (circumstanceCount c ≥ 1)

/-- Source: Lei 61/1993 [corpo] art. 5 a) (vigor 1900-01-01). Fine ranges in days: 10–360 (natural persons),
20–1 000 (legal persons); prison up to five years. -/
def minFineDays (legalPerson : Bool) : Nat := if legalPerson then 20 else 10
def maxFineDays (legalPerson : Bool) : Nat := if legalPerson then 1000 else 360
def maxPrisonMonths : Nat := 60

/-- Source: Lei 61/1993 [corpo] art. 5 b) (vigor 1900-01-01). Day-rate between 2 000$00 and 100 000$00 (natural
persons) or 5 000$00 and 500 000$00 (legal persons), fixed by the court. -/
def minDayRate (legalPerson : Bool) : Nat := if legalPerson then 5000 else 2000
def maxDayRate (legalPerson : Bool) : Nat := if legalPerson then 500000 else 100000

def dayRateOk (legalPerson : Bool) (rate : Nat) : Bool :=
  decide (minDayRate legalPerson ≤ rate ∧ rate ≤ maxDayRate legalPerson)

/-- Abstract maximum of a fine in money (art. 5 a) × b)): the reading of "limites máximos abstractamente
estabelecidos". -/
def abstractFineCap (legalPerson : Bool) : Nat := maxFineDays legalPerson * maxDayRate legalPerson

/-- Penalty frames used by art. 4. Prison in months; money fines in escudos. -/
inductive Frame
  | prisonOrMoneyFine (prisonMax fineMin fineMax : Nat)
  | prisonOnly (min max : Nat)
  | dayFine (maxDays : Nat)
  | prisonOrDayFine (prisonMax maxDays : Nat)
  | prisonOrGeneralFine (prisonMax : Nat)   -- "prisão … ou multa" with no specific limit
  deriving DecidableEq, Repr

/-- Source: Lei 61/1993 [corpo] art. 4 a) (vigor 1993-09-09). Exception "acumulação de mais de um dos tipos de
circunstâncias": prison of one to five years only. -/
def fraudAccumulation (c : FraudCase) : Bool := decide (circumstanceCount c ≥ 2)

/-- Source: Lei 61/1993 [corpo] art. 4 a) (vigor 1993-09-09). Exception: advantage not above 100 000$00, fine up to
60 days. -/
def fraudSmall (c : FraudCase) : Bool := decide (c.advantage ≤ 100000)

/-- Source: Lei 61/1993 [corpo] art. 4 a) (vigor 1993-09-09). Fraude fiscal: prison up to three years or a fine
between the advantage and its double, capped by the abstract maximum; exceptions applied in written order. -/
def fraudFrame (c : FraudCase) : Frame :=
  if fraudAccumulation c then .prisonOnly 12 60
  else if fraudSmall c then .dayFine 60
  else
    let cap := abstractFineCap c.legalPerson
    .prisonOrMoneyFine 36 (min c.advantage cap) (min (2 * c.advantage) cap)

/-- Source: Lei 61/1993 [corpo] art. 4 b) (vigor 1993-09-09). Abuso de confiança fiscal: prison up to three years
or a fine between the unpaid amount and its double (capped); above 5 000 contos prison 1–5 years; below 250 000$00
fine up to 120 days. -/
def abuseFrame (legalPerson : Bool) (unpaid : Nat) : Frame :=
  if unpaid > 5000000 then .prisonOnly 12 60
  else if unpaid < 250000 then .dayFine 120
  else
    let cap := abstractFineCap legalPerson
    .prisonOrMoneyFine 36 (min unpaid cap) (min (2 * unpaid) cap)

/-- Source: Lei 61/1993 [corpo] art. 4 c) (vigor 1993-09-09). Frustração de créditos fiscais: prison up to two
years or fine up to 240 days (natural) / 700 days (legal person). -/
def frustrationFrame (legalPerson : Bool) : Frame :=
  .prisonOrDayFine 24 (if legalPerson then 700 else 240)

/-- Source: Lei 61/1993 [corpo] art. 4 d) (vigor 1993-09-09). Asset-transfer acts of art. 3 n.º 3: prison up to one
year or fine up to 120 days (natural) / 360 days (legal person). -/
def transferFrame (legalPerson : Bool) : Frame :=
  .prisonOrDayFine 12 (if legalPerson then 360 else 120)

/-- Source: Lei 61/1993 [corpo] art. 4 e) (vigor 1993-09-09). Tax secrecy: revelation/use without just cause →
prison up to one year or fine up to 240 days; unauthorised revelation by an official with intent → prison up to three
years or fine. -/
def secrecyFrame (byOfficialWithIntent : Bool) : Frame :=
  if byOfficialWithIntent then .prisonOrGeneralFine 36 else .prisonOrDayFine 12 240

/-- Prison maximum and day-fine maximum of a frame (none when not applicable). -/
def Frame.prisonMax : Frame → Option Nat
  | .prisonOrMoneyFine p _ _ => some p | .prisonOnly _ p => some p | .dayFine _ => none
  | .prisonOrDayFine p _ => some p | .prisonOrGeneralFine p => some p
def Frame.daysMax : Frame → Option Nat
  | .dayFine d => some d | .prisonOrDayFine _ d => some d | _ => none

/-- Source: Lei 61/1993 [corpo] art. 5 e) (vigor 1900-01-01). Publication of the sentence when convicted to
effective prison or a fine above 120 days (other Penal Code requisites as input). -/
def publicationApplies (otherRequisites effectivePrison : Bool) (fineDays : Nat) : Bool :=
  otherRequisites && (effectivePrison || decide (fineDays > 120))

/-- Source: Lei 61/1993 [corpo] art. 5 f) (vigor 1900-01-01). Dissolution of a legal person constituted exclusively
or mainly to commit tax crimes, or convicted in the last three years of two or more such crimes with ≥ 700 fine days.
Convictions given as (months ago, fine days). -/
def dissolutionApplies (constitutedForCrimes : Bool) (convictions : List (Nat × Nat)) : Bool :=
  constitutedForCrimes || decide ((convictions.filter (fun p => p.1 ≤ 36 && decide (p.2 ≥ 700))).length ≥ 2)

/-- Source: Lei 61/1993 [corpo] art. 5 d) (vigor 1900-01-01). Suspension of prison is always conditioned on paying
the tax (or benefits); an extra payment condition may not exceed the fine maximum. -/
def suspensionConditionsOk (legalPerson payTaxCondition : Bool) (extraPayment : Nat) : Bool :=
  payTaxCondition && decide (extraPayment ≤ abstractFineCap legalPerson)

/-- Source: Lei 61/1993 [corpo] art. 7 a) d) (vigor 1900-01-01). Archiving without penalty: before referral to trial,
crime not exclusively punishable with prison, no strong gravity, prevention satisfied; by the MP only after hearing
the assistente and with the investigating judge's agreement. Coimas remain due (d)). -/
def archivingAllowed (beforeTrialReferral exclusivelyPrison strongGravity preventionMet : Bool)
    (byMP assistantHeard judgeAgrees : Bool) : Bool :=
  beforeTrialReferral && !exclusivelyPrison && !strongGravity && preventionMet &&
    (!byMP || (assistantHeard && judgeAgrees))

inductive Payment | none | untilSentence | withinSentencePeriod
  deriving DecidableEq, Repr

/-- Source: Lei 61/1993 [corpo] art. 7 b) c) (vigor 1900-01-01). Six times the reduced penalty: halved when the tax
is paid until sentence, reduced by one third when paid within the period fixed in the sentence (requisites of a)
as input `requisites`). -/
def reduced6 (requisites : Bool) (penalty : Nat) : Payment → Nat
  | .untilSentence => if requisites then 3 * penalty else 6 * penalty
  | .withinSentencePeriod => if requisites then 4 * penalty else 6 * penalty
  | .none => 6 * penalty

/-- Source: Lei 61/1993 [corpo] art. 11 a) b) (vigor 1900-01-01). Coimas: minimum 2 000$00; maximum 20 000 000$00
(dolo) or 5 000 000$00 (negligence), halved for natural persons. -/
def coimaMin : Nat := 2000
def coimaMax (dolo legalPerson : Bool) : Nat :=
  let base := if dolo then 20000000 else 5000000
  if legalPerson then base else base / 2

def coimaOk (dolo legalPerson : Bool) (x : Nat) : Bool :=
  decide (coimaMin ≤ x ∧ x ≤ coimaMax dolo legalPerson)

/-- Source: Lei 61/1993 [corpo] art. 11 d) e) (vigor 1900-01-01). Joint liability for the coima of the listed third
parties only when they contributed with dolo. -/
def jointlyLiable (listedThirdParty dolose : Bool) : Bool := listedThirdParty && dolose

/-- Source: Lei 61/1993 [corpo] art. 12 (vigor 1900-01-01). The authorisation lasts 90 days from entry into force. -/
def authorisationValid (entryIntoForce decreeDate : Date) : Bool :=
  decide (entryIntoForce ≤ decreeDate ∧ decreeDate ≤ entryIntoForce.addDays 90)

/-- Finding that depends on the reading: both art. 4 a) exceptions can hold at once (two non-value
circumstances, advantage ≤ 100 000$00). If neither prevails, the text gives prison only and fine
only for the same fraud. If one is special, there is no defect. -/
theorem fraud_exceptions_overlap :
    ∃ c : FraudCase, fraudAccumulation c = true ∧ fraudSmall c = true := by
  refine ⟨⟨50000, false, true, false, false, true, false⟩, ?_, ?_⟩ <;> decide

/-- The exceptions overlap exactly when the advantage is small and two non-value circumstances hold. -/
theorem fraud_overlap_needs_two_nonvalue (c : FraudCase) (h : fraudSmall c = true) :
    valueCircumstance c = false := by
  unfold fraudSmall at h; unfold valueCircumstance
  have := of_decide_eq_true h
  cases c.legalPerson <;> simp <;> omega

/-- Fraud: a natural person with a large advantage and one circumstance has a floor above the cap (clamped). -/
theorem fraud_floor_above_cap :
    ∃ c : FraudCase, fraudAccumulation c = false ∧ fraudSmall c = false ∧
      c.advantage > abstractFineCap c.legalPerson := by
  refine ⟨⟨40000000, false, false, false, false, false, false⟩, ?_, ?_, ?_⟩ <;> decide

/-- Abuse: in the general frame the floor never exceeds the cap. -/
theorem abuse_floor_within_cap (lp : Bool) (u : Nat) (h : ¬ u > 5000000) : u ≤ abstractFineCap lp := by
  cases lp <;> simp [abstractFineCap, maxFineDays, maxDayRate] <;> omega

/-- All art. 4 frames stay inside the art. 5 a) prison and day-fine maxima. -/
theorem art4_within_art5 (lp b : Bool) :
    ((frustrationFrame lp).daysMax.getD 0 ≤ maxFineDays lp) ∧
    ((transferFrame lp).daysMax.getD 0 ≤ maxFineDays lp) ∧
    ((secrecyFrame b).daysMax.getD 0 ≤ maxFineDays lp) ∧
    ((frustrationFrame lp).prisonMax.getD 0 ≤ maxPrisonMonths) ∧
    ((secrecyFrame b).prisonMax.getD 0 ≤ maxPrisonMonths) := by
  cases lp <;> cases b <;> decide

/-- Paying earlier gives the larger reduction. -/
theorem earlier_payment_better (p : Nat) :
    reduced6 true p .untilSentence ≤ reduced6 true p .withinSentencePeriod ∧
    reduced6 true p .withinSentencePeriod ≤ reduced6 true p .none := by
  simp [reduced6]; omega

/-- The coima frame is never empty. -/
theorem coima_frame_nonempty (d lp : Bool) : coimaMin < coimaMax d lp := by
  cases d <;> cases lp <;> decide

/-! ## Lei 27/1996 — administrative supervision of local authorities -/

/-- Source: Lei 27/1996 [corpo] art. 6 n.º 4 (vigor 1900-01-01). When dissolution or loss of mandate is at stake the
persons concerned must first be notified and have 30 days for written allegations. -/
def hearingRequired (dissolutionOrLossAtStake : Bool) : Bool := dissolutionOrLossAtStake
def allegationsDeadline (notified : Date) : Date := notified.addDays 30

/-- Source: Lei 27/1996 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Dissolution of an executive organ also requires the
deliberative organ's written opinion within 30 days. -/
def opinionRequired (executiveDissolution : Bool) : Bool := executiveDissolution
def opinionDeadline (requested : Date) : Date := requested.addDays 30

/-- Moment a step is done: the submission if on time, otherwise the deadline. -/
def stepClosed (deadline : Date) (submitted : Option Date) : Date :=
  match submitted with
  | some d => if d ≤ deadline then d else deadline
  | none => deadline

/-- Source: Lei 27/1996 [corpo] art. 6 n.º 6 (vigor 1900-01-01). After the allegations / opinion (or their deadlines),
the minister has at most 60 days to forward the report under n.º 3. `opinion` = (request date, issue date) when an
opinion is required. -/
def ministerDeadline (notified : Date) (allegations : Option Date)
    (opinion : Option (Date × Option Date)) : Date :=
  let a := stepClosed (allegationsDeadline notified) allegations
  let t := match opinion with
    | some (req, iss) => dmax a (stepClosed (opinionDeadline req) iss)
    | none => a
  t.addDays 60

/-- Source: Lei 27/1996 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Standing: the MP, any member of the organ, or anyone
with a direct interest. -/
def hasStanding (isMP isOrganMember directInterest : Bool) : Bool := isMP || isOrganMember || directInterest

/-- Source: Lei 27/1996 [corpo] art. 11 n.º 3 (vigor 1900-01-01). The MP must file within 20 days of learning the
grounds. -/
def mpFilingDeadline (knowledge : Date) : Date := knowledge.addDays 20

/-- Source: Lei 27/1996 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Actions only within five years after the facts. -/
def actionTimely (facts filing : Date) : Bool := decide (filing ≤ addYears facts 5)

inductive DissolvedOrgan | parishDeliberative | regionDeliberative | municipalExecutive
  deriving DecidableEq, Repr

/-- Source: Lei 27/1996 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Administrative commission: 3 members in parishes,
5 in municipal councils and administrative regions. -/
def commissionSize : DissolvedOrgan → Nat
  | .parishDeliberative => 3
  | .regionDeliberative | .municipalExecutive => 5

/-- Source: Lei 27/1996 [corpo] art. 14 n.º 3 (vigor 1900-01-01). When the new organ is directly elected, the
election must be held within 90 days after the dissolution becomes final, unless general local elections are set in
that period (then `none`). -/
def electionDeadline (finalDecision : Date) (generalElectionsInPeriod : Bool) : Option Date :=
  if generalElectionsInPeriod then none else some (finalDecision.addDays 90)

/-! ## Lei 103/1997 — sports companies, tax regime -/

/-- Source: Lei 103/1997 [corpo] art. 2 n.º 1 (vigor 2013-08-15). Amounts given to a founder club of public utility
and invested by it in facilities or training are fully expenses of the year. -/
def founderClubExpense (amount : Cents) (publicUtility investedInFacilitiesOrTraining : Bool) : Cents :=
  if publicUtility && investedInFacilitiesOrTraining then amount else 0

/-- Source: Lei 103/1997 [corpo] art. 2 n.º 2 n.º 3 (vigor 2013-08-15). Image-rights payments count as expenses at
20 % (exact, 10⁻⁵ cent), only for players and coaches hired by the company; otherwise outside the article. -/
def imageRightsExpense (paid : Cents) (playerOrCoach : Bool) : Option Int :=
  if playerOrCoach then some (scaled paid 20000) else none

inductive ReorgKind | newSportsCompany | incorporationBySportsCompany | newCompany | incorporationByCompany
  deriving DecidableEq, Repr

structure Reorg where
  kind : ReorgKind
  autonomousActivity : Bool       -- technically autonomous exploitation
  activityMovesFully : Bool       -- ceases at the club and passes to the company
  onlyPartOfAssets : Bool        -- c) d): only part of the club's assets
  majorityBySDOrFounder : Bool    -- capital mainly held by a sports company or the founder club
  deriving Repr

/-- Source: Lei 103/1997 [corpo] art. 5 n.º 2 (vigor 2013-08-15). Operations that count as reorganisation. -/
def isReorganisation (r : Reorg) : Bool :=
  r.autonomousActivity && r.activityMovesFully &&
  match r.kind with
  | .newSportsCompany | .incorporationBySportsCompany => true
  | .newCompany | .incorporationByCompany => r.onlyPartOfAssets && r.majorityBySDOrFounder

/-- Source: Lei 103/1997 [corpo] art. 5 n.º 1 (vigor 2013-08-15). IMT exemption (total or partial) needs approval by
the municipal organ after recognition of municipal interest; stamp duty and fees exemption for the process acts. -/
def imtExemptionPossible (r : Reorg) (municipalInterest municipalApproval : Bool) : Bool :=
  isReorganisation r && municipalInterest && municipalApproval
def stampDutyExemptionPossible (r : Reorg) : Bool := isReorganisation r

/-- Source: Lei 103/1997 [corpo] art. 5 n.º 6 (vigor 2013-08-15). Opinions due within 30 days of receipt; without a
reply in time the requisites are presumed verified. `none` = still pending. -/
def opinionOutcome (receipt today : Date) (reply : Option (Date × Bool)) : Option Bool :=
  let dl := receipt.addDays 30
  match reply with
  | some (d, v) => if d ≤ dl then some v else some true
  | none => if dl < today then some true else none

/-- Source: Lei 103/1997 [corpo] art. 6 n.º 1 (vigor 2013-08-15). Art. 74 CIRC applies to transfers from the club to
the sports company (or a company mainly held by it or by the founder club) during the first five years of activity. -/
def art74Applies (startOfActivity transfer : Date) (eligibleRecipient : Bool) : Bool :=
  eligibleRecipient && decide (startOfActivity ≤ transfer ∧ transfer < addYears startOfActivity 5)

/-! ## Lei 33/1998 — municipal security councils -/

/-- Source: Lei 33/1998 [corpo] art. 6 n.º 2 (vigor 2019-03-05). If the assembly amends the draft, the council gives its
opinion within 30 days of receiving the new proposal; otherwise no new opinion (`none`). -/
def councilOpinionDeadline (assemblyAmended : Bool) (sent : Date) : Option Date :=
  if assemblyAmended then some (sent.addDays 30) else none

/-! ## Lei 2/1998 — court advisers -/

/-- "Não inferior a Bom com distinção". -/
def atLeastBomDistincao : Classif → Bool
  | .muitoBom | .bomDistincao => true
  | _ => false

/-- "Não inferior a Bom". -/
def atLeastBom : Classif → Bool
  | .muitoBom | .bomDistincao | .bom => true
  | _ => false

/-- Source: Lei 2/1998 [corpo] art. 4 (vigor 1900-01-01). STJ advisers: first-instance judges or prosecutors with
at least Bom com distinção and 5 to 15 years of seniority; 3-year commission, not renewable. -/
def stjEligible (firstInstanceOrProsecutor : Bool) (c : Classif) (seniorityYears : Nat) : Bool :=
  firstInstanceOrProsecutor && atLeastBomDistincao c && decide (5 ≤ seniorityYears ∧ seniorityYears ≤ 15)
def stjTermMonths : Nat := 36

inductive Group | cejSurplus | courtOfficials
  deriving DecidableEq, Repr

/-- Source: Lei 2/1998 [corpo] art. 5 (vigor 1900-01-01). Other advisers come from a) CEJ candidates graded Apto beyond
the vacancies or b) court officials with a law degree, at least five years' service and at least Bom. -/
def recruitable : Group → (aptoBeyondVacancies lawDegree : Bool) → (years : Nat) → Classif → Bool
  | .cejSurplus, apto, _, _, _ => apto
  | .courtOfficials, _, deg, y, c => deg && decide (y ≥ 5) && atLeastBom c

/-- Source: Lei 2/1998 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Training course of three months. -/
def courseMonths : Nat := 3

/-- Source: Lei 2/1998 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Successful candidates are ranked by decreasing merit
within their group; ties by the art. 6 n.º 4 criterion (`tie`, higher first). -/
def ranksBefore (meritA tieA meritB tieB : Nat) : Bool :=
  decide (meritA > meritB) || (meritA == meritB && decide (tieA > tieB))

/-- Source: Lei 2/1998 [corpo] art. 7 n.º 3 (vigor 1900-01-01). The course stays valid until a new competition opens. -/
def courseValid (newCompetitionOpened : Bool) : Bool := !newCompetitionOpened

/-- Source: Lei 2/1998 [corpo] art. 8 n.º 1 n.º 3 (vigor 1900-01-01). Commission of three years, extendable twice by
one year. -/
def termMonths (extensions : Nat) : Option Nat :=
  if extensions ≤ 2 then some (36 + 12 * extensions) else none

/-- Source: Lei 2/1998 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Appointments alternate between groups starting with
the larger one (tie: the group of the oldest candidate); when one group is exhausted the other continues. -/
def startGroup (nCej nOff : Nat) (oldestInCej : Bool) : Group :=
  if nCej > nOff then .cejSurplus else if nOff > nCej then .courtOfficials
  else if oldestInCej then .cejSurplus else .courtOfficials

def other : Group → Group
  | .cejSurplus => .courtOfficials | .courtOfficials => .cejSurplus

/-- Appointment order given remaining candidates per group and whose turn it is. -/
def alternation : Nat → Nat → Group → List Group
  | 0, 0, _ => []
  | a + 1, 0, _ => .cejSurplus :: alternation a 0 .courtOfficials
  | 0, b + 1, _ => .courtOfficials :: alternation 0 b .cejSurplus
  | a + 1, b + 1, .cejSurplus => .cejSurplus :: alternation a (b + 1) .courtOfficials
  | a + 1, b + 1, .courtOfficials => .courtOfficials :: alternation (a + 1) b .cejSurplus

def appointmentOrder (nCej nOff : Nat) (oldestInCej : Bool) : List Group :=
  alternation nCej nOff (startGroup nCej nOff oldestInCej)

/-- Source: Lei 2/1998 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The Minister may end the commission at any time, on
proposal of the CSM / PGR after hearing the magistrates, for lack of aptitude, zeal or suitability. -/
def commissionEndable (proposal heardMagistrates groundShown : Bool) : Bool :=
  proposal && heardMagistrates && groundShown

/-- Source: Lei 2/1998 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Transfer between judicial and MP services may be
requested after at least one year, with preference over first appointments. -/
def transferRequestable (monthsServed : Nat) : Bool := decide (monthsServed ≥ 12)

/-- Source: Lei 2/1998 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Course grant: two thirds of the auditors' grant
(exact: three times the grant equals twice the auditors' grant). -/
def candidateGrant3 (auditorGrant : Cents) : Cents := 2 * auditorGrant

/-- Source: Lei 2/1998 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Salary = auditors' grant + fixation allowance
(parameter). -/
def adviserSalary (auditorGrant fixationAllowance : Cents) : Cents := auditorGrant + fixationAllowance

/-- Source: Lei 2/1998 [corpo] art. 15 (vigor 1900-01-01). Access to the CEJ after three years of effective service
with good service reports, within the reserved quota and with exam approval. -/
def cejAccess (yearsEffective : Nat) (goodReports quotaPlace examPassed : Bool) : Bool :=
  decide (yearsEffective ≥ 3) && goodReports && quotaPlace && examPassed

/-- Every alternation schedules every candidate. -/
theorem alternation_length (a b : Nat) (g : Group) : (alternation a b g).length = a + b := by
  induction a, b, g using alternation.induct <;> simp_all [alternation] <;> omega

/-- STJ advisers have a shorter maximum tenure than other advisers. -/
theorem stj_term_shorter : ∀ k, termMonths k = some m → stjTermMonths ≤ m ∧ m ≤ 60 := by
  intro k h
  unfold termMonths at h
  split at h
  · cases h; simp [stjTermMonths]; omega
  · cases h

/-! ## Lei 17/2003 — citizens' legislative initiative -/

/-- Source: Lei 17/2003 [corpo] art. 6 n.º 1 n.º 4 n.º 6 (vigor 1900-01-01). At least 20 000 voter signatures; paper
and electronic signatures may be added up; electronic signatures need a valid e-mail address. -/
def signaturesSufficient (paper electronicValid : Nat) : Bool := decide (paper + electronicValid ≥ 20000)

/-- Source: Lei 17/2003 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Representative committee of 5 to 10 signatories. -/
def committeeSizeOk (n : Nat) : Bool := decide (5 ≤ n ∧ n ≤ 10)

end Law.Acts.Varios.P1922
