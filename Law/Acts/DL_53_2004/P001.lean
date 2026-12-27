import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# DL 53/2004 (CIRE), batch 001: entry into force and procedural rules of the insolvency process

## Formalized
* DL 53/2004 [decreto] art. 13 (entry into force).
* CIRE [anexo] Título I: art. 10 (death of the debtor).
* CIRE [anexo] Título II, petition and first decisions: arts. 24, 26, 27, 28, 30, 31, 35.
* CIRE [anexo] Título II, sentence, publicity and embargos: arts. 37, 38, 39, 40, 41.
* CIRE [anexo] Título III, administrator and creditors: arts. 53, 59, 61, 62, 64, 67, 69, 75, 76, 77.

## Modelling choices
* Days are `Date.toDays` numbers. The insolvency process is urgent (art. 9 n.º 1) and follows the
  Código de Processo Civil (art. 17 n.º 1): a period of days is continuous, also in the judicial
  holidays, and an end on a day the court is closed passes to the next open one (CPC art. 138 n.ºs 1
  e 2), which is `cpcEnd calendario true`. A dilation and the period that follows it are counted as
  one (CPC art. 142). A notice given in advance is not moved. "Dia útil" is `calendario.biz`, and
  "n-th dia útil after s" is `addC calendario.biz s n`. Months use `Law.Prazos.addMonths`. The
  calendar is the national one: regional and municipal holidays and tolerância de ponto are not
  in it.
* The day on which a period starts, when the article leaves it to other provisions (for example the
  citation of the debtor in art. 30 n.º 1), is a parameter.
* Facts left to judgment ("receio justificado", "manifestamente improcedente", "idoneidade ou
  aptidão", "casos devidamente justificados") are `Bool` inputs. Money is `Cents`; the unit of
  account `UC` is a parameter.
* Voting: heads (`votantes`) and amounts of credit (`votos emitidos`) are counted separately;
  abstentions are not counted (they are simply left out of `Votes`).

## Readings
* art. 13: "180 dias após a data da sua publicação" may enter into force on the 180th day or on the
  day after; the DRE gives 2004-09-15 as the start of vigor of the text, which matches the second
  (`entry_readings`).
* art. 10 n.º 1 b): "cinco dias, contados desde a data em que tenha ocorrido o óbito" is read with
  the day of death as the first of the five days. The other reading follows Código Civil art.
  279 b), by which the day of the event is not counted: the suspension would end a day later.
* art. 30 n.º 2: the "sem prejuízo do disposto no número seguinte" is not given a decidable effect;
  the list of the five largest creditors is simply required for the opposition to be received.
* art. 37 n.º 2: "caso não tenha já sido citado pessoalmente" governs only the form in which the
  debtor is notified (`debtorNotifiedAsForCitation`), and the sentence is always notified to him
  (CPC art. 220 n.º 1 also has notified "todos os que possam causar prejuízo às partes"). The other
  reading does not notify a debtor already cited in person.
* art. 39 n.º 2 a): where the citation of the sentence carries a dilation (art. 39 n.º 2 b)), it is
  counted with the five days as one period.
* art. 40 n.º 1 c): the period for the embargos "que ao devedor fosse lícito deduzir, nos termos da
  alínea a)" exists only if the debtor could oppose them (absolute default, not cited in person).
  The other reading looks only at the date of death.
* art. 53 n.º 1: "maioria dos votantes e dos votos emitidos" is read as a majority of the voters
  (heads) and a majority of the votes (amounts), both. `majority53_implies_77`,
  `majority77_not_53`.
* art. 62 n.º 1: each of the two events (notification of the conta de custas, end of functions)
  starts a period, and an extension lengthens that one period.
* art. 64 n.º 1: the five days to pronounce run after the ten days of the éditos, as one period of
  fifteen (`art64_readings_can_differ`).
* art. 69 n.º 2: "maioria de votos dos membros presentes" is read as more votes for than against;
  the stricter reading (more than half of those present) is `committeeCarriedAbsolute`
  (`committee_readings_differ`). A chairman who is absent or abstained casts no vote, and the tie
  stays; the other reading lets a chairman who abstained still break it.
* art. 37: for a creditor who is both the State and one of the five largest, n.º 5 is the specific
  rule.
* arts. 39 n.º 6 and 59 n.º 5: the end of a prescription passes from a Sunday or holiday (Código
  Civil arts. 279 e) and 296); in art. 59 n.º 5, after the earlier of the two ends is taken. The
  other readings: a prescription is a duration, and its end does not pass; or, as the claim may be
  brought in court, the judicial holidays move it too.

## Findings
None. `committee_readings_differ`, `art64_readings_can_differ` and `majority77_not_53` show readings
that differ, not defects: the text can be read consistently either way.

## Left out
Art. 24 n.º 3 (a plan may accompany the petition: a permission without condition), art. 37 n.º 8
and 39 n.º 1 (contents of the sentence, which belong to art. 36), art. 38 n.º 4 (what a provisional
registration is based on), n.º 10 (choice of the most similar foreign registration) and n.º 12, art.
39 n.º 1 (that payment of the costs and debts is not "por outra forma garantida"), art. 39 n.º 10 (a
cross-reference), art. 61 n.º 2 only as a flag, art. 64 n.º 1 (the opinion of the creditors'
committee on the accounts), art. 67 n.º 2 (members elected by the assembly need not be creditors and
the criteria of art. 66 n.º 1 do not bind it, but the one of art. 66 n.º 3, a member representing
the workers, must be respected). Also a dilation of the citation of the debtor (art. 30 n.º 1),
which is set outside these articles.
-/

namespace Law.Acts.DL_53_2004.P001

open Law Law.Prazos

/-! ## Votes -/

/-- Votes cast (abstentions are not counted): heads and amounts of credit. -/
structure Votes where
  votersFor : Nat
  votersAgainst : Nat
  amountFor : Nat
  amountAgainst : Nat
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 77 (vigor 1900-01-01). General majority of the creditors' assembly: more votes (amounts)
for than against, abstentions not counted, with no quorum, unless the Code requires a higher majority or other
requirements (`extra`). -/
def majority77 (v : Votes) (extra : Votes → Prop := fun _ => True) : Prop :=
  v.amountAgainst < v.amountFor ∧ extra v

/-- Source: DL 53/2004 [anexo] art. 53 n.º 1 (vigor 2012-05-20). The majority for electing another administrator (and, by
art. 67 n.º 3, for the committee decisions): a majority of the voters and of the votes cast, abstentions not counted. -/
def majority53 (v : Votes) : Prop :=
  v.votersAgainst < v.votersFor ∧ v.amountAgainst < v.amountFor

/-- Whatever passes the art. 53 majority passes the general art. 77 majority (the art. 53 one is the higher). -/
theorem majority53_implies_77 (v : Votes) (h : majority53 v) : majority77 v := ⟨h.2, trivial⟩

/-- Reading: the converse fails when a few large creditors outvote many small ones. -/
theorem majority77_not_53 :
    ∃ v : Votes, majority77 v ∧ ¬ majority53 v :=
  ⟨⟨1, 3, 100, 10⟩, ⟨by decide, trivial⟩, by simp [majority53]⟩

/-! ## Art. 13 of the decree-law: entry into force -/

/-- Publication date of DL 53/2004 in the Diário da República (the header of every article says 2004-03-18). -/
def publication : Date := ⟨2004, 3, 18⟩

/-- Source: DL 53/2004 [decreto] art. 13 (vigor 1900-01-01). Reading 1 of "entra em vigor 180 dias após a data da sua
publicação": the 180th day counted from the day after publication. -/
def entryOnDay180 : Date := publication.addDays 180

/-- Source: DL 53/2004 [decreto] art. 13 (vigor 1900-01-01). Reading 2: the day after the 180th day, which is the date
the DRE gives as start of vigor of the consolidated text. -/
def entryNextDay : Date := publication.addDays 181

theorem entry_readings : entryOnDay180 = ⟨2004, 9, 14⟩ ∧ entryNextDay = ⟨2004, 9, 15⟩ := by decide +kernel

/-! ## Art. 10: death of the debtor -/

/-- Who the process runs against. -/
inductive Respondent | debtor | estate
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 10 n.º 1 a) (vigor 2012-05-20). On the debtor's death the process runs against the
undivided estate, which stays undivided until the process is closed. -/
def respondent (debtorDied : Bool) : Respondent := if debtorDied then .estate else .debtor

/-- Source: DL 53/2004 [anexo] art. 10 n.º 1 b) (vigor 2012-05-20). The process is suspended for five days, not extendable,
counted from the day of death (that day being the first). -/
def suspended (death today : Nat) : Prop := death ≤ today ∧ today < death + 5

instance (death today : Nat) : Decidable (suspended death today) := by unfold suspended; infer_instance

/-- Source: DL 53/2004 [anexo] art. 10 n.º 2 (vigor 2012-05-20). An act done during the suspension by someone who
should not or cannot know of it ("não deva ou não possa conhecer") may be confirmed or ratified by the interested parties by simple communication. -/
def ratifiable (death actDay : Nat) (actorShouldKnow actorCanKnow communicated : Bool) : Prop :=
  suspended death actDay ∧ (actorShouldKnow = false ∨ actorCanKnow = false) ∧ communicated = true

/-! ## Art. 24: documents the debtor files with its own petition -/

/-- The documents of art. 24 n.º 1, alíneas a) to j). -/
inductive Doc | a | b | c | d | e | f | g | h | i | j
  deriving DecidableEq, Repr

def Doc.all : List Doc := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j]

theorem Doc.mem_all (x : Doc) : x ∈ Doc.all := by cases x <;> decide

/-- Facts about the debtor that decide which documents are due. -/
structure Debtor24 where
  /-- the debtor is the one who files the petition -/
  isRequester : Bool
  /-- "tendo o devedor contabilidade organizada" (alínea f)) -/
  hasOrganisedAccounts : Bool
  /-- "sociedade compreendida em consolidação de contas" (alínea g)) -/
  inConsolidation : Bool
  /-- a company bound by the Código dos Valores Mobiliários and CMVM rules (alínea h)) -/
  boundByCMVMReporting : Bool
  /-- the debtor acts through administrators (n.º 2 a)) -/
  hasAdministrators : Bool
  /-- "pessoa singular": the debtor is a natural person (alínea d)) -/
  debtorNaturalPerson : Bool
  deriving Repr

/-- Source: DL 53/2004 [anexo] art. 24 n.º 1 (vigor 2022-04-11). Which of the documents a) to j) the
debtor must file with a petition it files itself. Alíneas d), f), g) and h) depend on the debtor:
d) is not asked of a natural person; the others are always due. -/
def required24 (d : Debtor24) : Doc → Bool
  | .d => !d.debtorNaturalPerson
  | .f => d.hasOrganisedAccounts
  | .g => d.inConsolidation
  | .h => d.boundByCMVMReporting
  | _ => true

/-- Source: DL 53/2004 [anexo] art. 24 n.º 1 e 2 (vigor 2022-04-11). The petition filed by the debtor is in order when each
required document is filed or its absence or non-conformity is justified (n.º 2 b)), and, where the debtor has
administrators, proof of their powers and the minutes of the decision to file (n.º 2 a)) are filed. The article
imposes nothing of this kind on a petition filed by someone else. -/
def petition24Ok (d : Debtor24) (filed justified : Doc → Bool) (powersProofFiled : Bool) : Prop :=
  d.isRequester = true →
    (∀ x ∈ Doc.all, required24 d x = true → (filed x = true ∨ justified x = true)) ∧
    (d.hasAdministrators = true → powersProofFiled = true)

/-- A natural person is not asked for alínea d). -/
example : required24 ⟨true, false, false, false, false, true⟩ .d = false ∧
    required24 ⟨true, false, false, false, false, false⟩ .d = true := by
  decide

/-! ## Art. 26: duplicates and copies -/

/-- Source: DL 53/2004 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Duplicates of the petition the requester must offer: one for
each of the five largest known creditors (fewer if fewer are known), one for the workers' committee and one for the
debtor when there is one, plus one for the court's archive. Where the petition is filed digitally the secretaria
extracts them and the requester offers none. -/
def duplicatesToOffer (digital : Bool) (knownCreditors : Nat) (hasWorkersCommittee debtorToReceive : Bool) : Nat :=
  if digital then 0
  else min 5 knownCreditors + (if hasWorkersCommittee then 1 else 0) + (if debtorToReceive then 1 else 0) + 1

/-- Source: DL 53/2004 [anexo] art. 26 n.º 2 (vigor 1900-01-01). Each document filed with the petition comes with two copies
(one for the court archive, one left in the secretaria for consultation). -/
def copiesPerDocument : Nat := 2

/-- Outcome of the delivery of duplicates and copies. -/
structure Delivery26 where
  /-- the process goes on -/
  proceeds : Bool
  /-- copies are extracted by the court at the requester's expense -/
  extractedOfficiously : Bool
  /-- upper bound of the multa, in cents -/
  maxMulta : Cents

/-- Source: DL 53/2004 [anexo] art. 26 n.º 3 (vigor 1900-01-01). If duplicates or copies are not delivered the process
proceeds anyway; they are extracted by the court against payment and a multa of up to 2 UC (`uc` is one UC in cents). -/
def delivery26 (uc : Cents) (allDelivered : Bool) : Delivery26 :=
  if allDelivered then ⟨true, false, 0⟩ else ⟨true, true, 2 * uc⟩

/-- Source: DL 53/2004 [anexo] art. 26 n.º 4 (vigor 1900-01-01). Copies of the petition for the debtor's administrators are
always extracted by the court, if there are administrators. -/
def administratorCopiesByCourt (hasAdministrators : Bool) : Bool := hasAdministrators

/-! ## Art. 27: preliminary assessment -/

/-- Source: DL 53/2004 [anexo] art. 38 n.º 8 (vigor 2022-04-11). Number of days to do all the steps of publicity and
registration of the sentence. -/
def publicityDays : Nat := 5

/-- Source: DL 53/2004 [anexo] art. 27 n.º 1 (vigor 2017-07-01). The judge decides on the day of the
distribution or, when that is not feasible, by the third business day after it. -/
def prelimTimely (distribution : Nat) (sameDayFeasible : Bool) (decisionDay : Nat) : Prop :=
  decisionDay = distribution ∨
    (sameDayFeasible = false ∧ distribution < decisionDay ∧
      decisionDay ≤ addC calendario.biz distribution 3)

/-- The preliminary decisions. -/
inductive Prelim
  | rejectOutright
  | orderCorrection
  | proceed
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 27 n.º 1 a) e b) (vigor 2017-07-01). The petition is rejected outright when manifestly
unfounded or when there are evident, incurable dilatory exceptions the court must notice by itself; otherwise, if it
has curable defects (missing legal requirements, or missing documents whose absence is not justified), the
requester is given a period to correct them; otherwise the process proceeds. -/
def prelimDecision (manifestlyUnfounded evidentIncurableException curableDefects : Bool) : Prelim :=
  if manifestlyUnfounded || evidentIncurableException then .rejectOutright
  else if curableDefects then .orderCorrection
  else .proceed

/-- Source: DL 53/2004 [anexo] art. 27 n.º 1 b) (vigor 2017-07-01). The period granted to correct the defects is at most five
days, and failure to correct leads to rejection. -/
def correctionPeriodOk (granted : Nat) : Prop := granted ≤ 5

/-- Source: DL 53/2004 [anexo] art. 27 n.º 1 b) (vigor 2017-07-01). After the period: the process proceeds only if the defects
were corrected in time. -/
def afterCorrection (correctedInTime : Bool) : Prelim :=
  if correctedInTime then .proceed else .rejectOutright

/-- Source: DL 53/2004 [anexo] art. 27 n.º 2 (vigor 2017-07-01). When the debtor files for its own insolvency, a rejection
not based, wholly or in part, on missing the documents of art. 24 n.º 2 a) is published on the Citius portal, within
the five days of art. 38 n.º 8. -/
def mustPublishRejection (debtorFiled rejected basedOnMissing24n2a : Bool) : Bool :=
  debtorFiled && rejected && !basedOnMissing24n2a

/-- Source: DL 53/2004 [anexo] art. 27 n.º 2 (vigor 2017-07-01). Last day for that publication. -/
def rejectionPublicationLastDay (rejectionDay : Nat) : Nat :=
  cpcEnd calendario true rejectionDay publicityDays

/-! ## Art. 28: immediate declaration -/

/-- Source: DL 53/2004 [anexo] art. 28 (vigor 1900-01-01). When the debtor files for its own insolvency, insolvency is
declared by the third business day after the distribution of the petition or, if there were curable defects, after
they were corrected (`cureDay`). -/
def declarationLastDay (distribution : Nat) (cureDay : Option Nat) : Nat :=
  addC calendario.biz (cureDay.getD distribution) 3

/-- Source: DL 53/2004 [anexo] art. 28 (vigor 1900-01-01). Filing by the debtor is an acknowledgement of insolvency. -/
def acknowledgesInsolvency (debtorFiled : Bool) : Bool := debtorFiled

/-- Correcting defects can only push the declaration deadline later. -/
theorem declaration_cure_later (dist cure : Nat) (h : dist ≤ cure) :
    declarationLastDay dist none ≤ declarationLastDay dist (some cure) := by
  unfold declarationLastDay
  exact addC_mono_s calendario.biz h 3

/-! ## Art. 30: opposition of the debtor -/

/-- Source: DL 53/2004 [anexo] art. 30 n.º 1 (vigor 2004-09-15). Last day for the opposition: ten
days from the day the period starts (`start`, set by the rules on citation, which are outside this
article). -/
def oppositionLastDay (start : Nat) : Nat := cpcEnd calendario true start 10

/-- From 5 March 2026 the ten days end on Sunday the 15th, and pass to Monday the 16th. -/
example : oppositionLastDay (Date.toDays ⟨2026, 3, 5⟩) = Date.toDays ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 30 n.º 2 (vigor 2004-09-15). The opposition is received only if
filed in time and accompanied by the list of the five largest creditors, excluding the requester,
with their addresses. -/
def oppositionReceived (start filedDay : Nat) (listOfFiveLargestCreditors : Bool) : Prop :=
  filedDay ≤ oppositionLastDay start ∧ listOfFiveLargestCreditors = true

/-- The two grounds of opposition named in n.º 3 ("pode basear-se na inexistência do facto ... ou na inexistência da situação de insolvência"). -/
inductive Ground30 | factDoesNotExist | notInsolvent
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 30 n.º 4 (vigor 2004-09-15). On the ground of solvency, the debtor bears the burden of
proof. -/
def burdenOnDebtor : Ground30 → Bool
  | .notInsolvent => true
  | .factDoesNotExist => false

/-- Source: DL 53/2004 [anexo] art. 30 n.º 5 (vigor 2004-09-15). If the debtor was to be heard (not dispensed under art. 12)
and does not oppose, the facts of the petition are taken as confessed and insolvency is declared on the business day
after the end of the period, provided the facts fit one of the alíneas of art. 20 n.º 1. -/
def declaredByDefault (hearingDispensed opposed factsFitArt20 : Bool) : Bool :=
  !hearingDispensed && !opposed && factsFitArt20

/-- Source: DL 53/2004 [anexo] art. 30 n.º 5 (vigor 2004-09-15). The day of that declaration. -/
def defaultDeclarationDay (start : Nat) : Nat :=
  next calendario.biz (oppositionLastDay start)

/-! ## Art. 31: precautionary measures -/

/-- Source: DL 53/2004 [anexo] art. 31 n.º 1 (vigor 2012-05-20). On justified fear of acts of bad management the judge,
ex officio or on request, orders the measures necessary or convenient to prevent the debtor's assets from worsening,
until the sentence. -/
def mustOrderMeasures (justifiedFearOfMismanagement : Bool) : Bool := justifiedFearOfMismanagement

/-- Source: DL 53/2004 [anexo] art. 31 n.º 3 (vigor 2012-05-20). Measures may be adopted before the debtor is cited only if
that is judged indispensable not to endanger their purpose. -/
def beforeCitationAllowed (indispensable : Bool) : Bool := indispensable

/-- Source: DL 53/2004 [anexo] art. 31 n.º 3 (vigor 2012-05-20). Whatever measures were taken earlier, the citation may in
no case be delayed by more than ten days beyond the day on which it would otherwise have taken place. -/
def citationDelayOk (normalDay actualDay : Nat) : Prop :=
  actualDay ≤ cpcEnd calendario true normalDay 10

/-! ## Art. 35: hearing and judgment -/

/-- Source: DL 53/2004 [anexo] art. 35 n.º 1 (vigor 2017-07-01). When the debtor opposed, or was not to be heard, the hearing is
set at once for one of the five following days. -/
def hearingDayOk (settingDay hearingDay : Nat) : Prop :=
  settingDay < hearingDay ∧ hearingDay ≤ cpcEnd calendario true settingDay 5

/-- What the court does at the hearing. -/
inductive Outcome35
  | declareInsolvency
  | notDeclared
  | homologateWithdrawal
  | identifyDisputeThemes
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 35 n.º 2 a 5 (vigor 2017-07-01). If neither the debtor nor a representative appears and
the debtor was to be heard, the facts are confessed and the judge declares insolvency if they fit art. 20 n.º 1
(n.º 2 and 4; when they do not fit, the text provides no declaration). Otherwise, if the requester does not appear
the request is withdrawn and the withdrawal is homologated (n.º 3 and 4). Otherwise (the requester appears, the
debtor appears or was not to be heard) the judge identifies the subject of the dispute and the themes of proof
(n.º 5). -/
def hearingOutcome (debtorPresent requesterPresent hearingDispensed factsFitArt20 : Bool) : Outcome35 :=
  if !debtorPresent && !hearingDispensed then
    (if factsFitArt20 then .declareInsolvency else .notDeclared)
  else if !requesterPresent then .homologateWithdrawal
  else .identifyDisputeThemes

/-- Source: DL 53/2004 [anexo] art. 35 n.º 8 (vigor 2017-07-01). If the sentence cannot be given at once, it is given within
five days. -/
def sentenceLastDay (hearingDay : Nat) : Nat := cpcEnd calendario true hearingDay 5

/-! ## Art. 37: citation and notification of the sentence -/

/-- Ways of being told of the sentence. -/
inductive Cit
  | personal
  | registeredLetter
  | electronic
  | edital
  deriving DecidableEq, Repr

/-- Facts about a creditor that decide how it is cited. -/
structure Creditor37 where
  /-- one of the five largest known creditors, not the requester -/
  bigFiveNotRequester : Bool
  /-- habitual residence, domicile or seat in Portugal -/
  inPortugal : Bool
  /-- known creditor with residence, domicile or statutory seat in another Member State -/
  knownInOtherMemberState : Bool
  /-- the State, a public institute that is not a public company, or a social security body -/
  isStatePublicBody : Bool
  /-- sending by electronic means is possible (CPC 246 n.os 9 e 13) -/
  electronicPossible : Bool
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 37 n.º 3, 4, 5 e 7 (vigor 2024-11-10). How a creditor is cited: known creditors in another
Member State by registered letter (n.º 4); State and public bodies electronically when possible and otherwise only by
registered letter (n.º 5); the five largest creditors other than the requester personally (as in n.º 1) if they are in
Portugal and by registered letter if not (n.º 3); all others by edital and announcement (n.º 7). -/
def citationMethod (c : Creditor37) : Cit :=
  if c.knownInOtherMemberState then .registeredLetter
  else if c.isStatePublicBody then (if c.electronicPossible then .electronic else .registeredLetter)
  else if c.bigFiveNotRequester then (if c.inPortugal then .personal else .registeredLetter)
  else .edital

/-- Source: DL 53/2004 [anexo] art. 37 n.º 7 e 8 (vigor 2024-11-10). The edital carries a dilation
of five days, counted from the publication of the announcement on Citius; the period for appeal,
embargos and claims of credits starts after it, and the two are counted as one (CPC art. 142). -/
def editalDilation : Nat := 5

/-- Who must be notified of the sentence. -/
inductive Recipient
  | publicProsecutor
  | socialSecurityInstitute
  | requester
  | debtor
  | workersCommittee
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 37 n.º 2 (vigor 2024-11-10). The sentence is notified to the
Ministério Público, the Instituto de Segurança Social, the requester, the debtor and, if the debtor
owns an enterprise, the workers' committee (without prejudice to labour-law notifications). -/
def notifiedOfSentence (debtorOwnsEnterprise : Bool) : List Recipient :=
  [.publicProsecutor, .socialSecurityInstitute, .requester, .debtor] ++
    (if debtorOwnsEnterprise then [.workersCommittee] else [])

/-- Source: DL 53/2004 [anexo] art. 37 n.º 2 (vigor 2024-11-10). The debtor is notified "nos termos
previstos para a citação" when not yet cited in person for the process. -/
def debtorNotifiedAsForCitation (alreadyCitedPersonally : Bool) : Bool := !alreadyCitedPersonally

/-- A debtor already cited in person is still notified, though not as for a citation. -/
example : Recipient.debtor ∈ notifiedOfSentence false ∧
    debtorNotifiedAsForCitation true = false := by
  decide

/-- Source: DL 53/2004 [anexo] art. 37 n.º 1 (vigor 2024-11-10). The debtor's administrators for whom a residence was fixed
are notified of the sentence personally, as for a citation, and sent copies of the petition. -/
def administratorsNotifiedPersonally (residenceFixed : Bool) : Bool := residenceFixed

/-! ## Art. 38: publicity and registration -/

/-- Registrations and publications. -/
inductive Registry
  | civil
  | commercial
  | otherPublic
  | executionsRegister
  | courtWebsite
  | bancoDePortugal
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 38 n.º 2 e 6 (vigor 2022-04-11). Registrations ex officio of the declaration and of the
administrator's appointment: civil registry if the debtor is a natural person; commercial registry if there are facts
about the debtor subject to it; any other public registry the debtor is subject to; and, by the secretaria, the
register of executions, the court website (also with the period for claims) and the report to Banco de Portugal. -/
def registriesOfSentence (naturalPerson commercialFacts otherRegistry : Bool) : List Registry :=
  (if naturalPerson then [.civil] else []) ++
  (if commercialFacts then [.commercial] else []) ++
  (if otherRegistry then [.otherPublic] else []) ++
  [.executionsRegister, .courtWebsite, .bancoDePortugal]

/-- Source: DL 53/2004 [anexo] art. 38 n.º 3 (vigor 2022-04-11). The declaration is also entered in the land, commercial and
vehicle registers for the assets of the estate, on the administrator's declaration identifying them, and on a final
court certificate only when the registry service cannot reach the information electronically. -/
def needsJudicialCertificate (registryCanAccessElectronically : Bool) : Bool := !registryCanAccessElectronically

/-- Source: DL 53/2004 [anexo] art. 38 n.º 3 (vigor 2022-04-11). The administrator's declaration is always needed. -/
def needsAdministratorDeclaration : Bool := true

/-- Source: DL 53/2004 [anexo] art. 38 n.º 5 (vigor 2022-04-11). If a register shows ownership or possession of an estate
asset in favour of someone other than the insolvent, the administrator must file the certificate of those entries. -/
def mustFileCertificates (inscriptionInFavourOfThirdParty : Bool) : Bool := inscriptionInFavourOfThirdParty

/-- Source: DL 53/2004 [anexo] art. 38 n.º 7 (vigor 2022-04-11). The registration of the administrator's appointment must
state his professional address. -/
def registrationStatesProfessionalAddress : Bool := true

/-- Source: DL 53/2004 [anexo] art. 38 n.º 8 (vigor 2022-04-11). All the steps of publicity and
registration are done within five days of the sentence, and not before it: they are «diligências
destinadas à publicidade e registo da sentença». -/
def publicityTimely (sentenceDay doneDay : Nat) : Prop :=
  sentenceDay ≤ doneDay ∧ doneDay ≤ cpcEnd calendario true sentenceDay publicityDays

/-- Sentence on 2 March 2026: the five days end on Saturday the 7th and pass to Monday the 9th. The
day before the sentence is not in time. -/
example : publicityTimely (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 3, 9⟩) ∧
    ¬ publicityTimely (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 3, 10⟩) ∧
    ¬ publicityTimely (Date.toDays ⟨2026, 3, 2⟩) (Date.toDays ⟨2026, 3, 1⟩) := by
  unfold publicityTimely
  decide +kernel

/-- Courts competent to publish a foreign proceeding. -/
inductive Court | areaOfEstablishment | lisbonCommerceFirstSection
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 38 n.º 9 (vigor 2022-04-11). Publicity and registration of a foreign insolvency
proceeding is requested from the Portuguese court of the area of the debtor's establishment or, if there is none, the
1.ª Secção do Juízo de Comércio de Lisboa. -/
def courtForForeignProceeding (hasEstablishmentInPortugal : Bool) : Court :=
  if hasEstablishmentInPortugal then .areaOfEstablishment else .lisbonCommerceFirstSection

/-- Source: DL 53/2004 [anexo] art. 38 n.º 11 (vigor 2022-04-11). The publication under art. 28 n.º 1 of the Regulation is
ordered ex officio by the registry services if the debtor holds an establishment in Portugal. -/
def ex_officioPublication (hasEstablishmentInPortugal : Bool) : Bool := hasEstablishmentInPortugal

/-! ## Art. 39: insufficiency of the estate -/

/-- Source: DL 53/2004 [anexo] art. 39 n.º 9 (vigor 2022-04-11). Insufficiency of the estate is presumed when the debtor's
assets are worth less than 5000 euros (500 000 cents). -/
def presumedInsufficient (assets : Cents) : Prop := assets < 500000

instance (a : Cents) : Decidable (presumedInsufficient a) := by unfold presumedInsufficient; infer_instance

/-- Source: DL 53/2004 [anexo] art. 39 n.º 8 (vigor 2022-04-11). The article does not apply when the debtor, a natural
person, asked for the discharge of remaining liabilities before the sentence. -/
def art39Applies (naturalPerson requestedDischargeBeforeSentence : Bool) : Bool :=
  !(naturalPerson && requestedDischargeBeforeSentence)

/-- Source: DL 53/2004 [anexo] art. 39 n.º 1 (vigor 2022-04-11). The sentence then complies only with alíneas a) to d) and h)
of art. 36 n.º 1 and, if elements justify it, opens a limited qualification incident. -/
def limitedSentenceItems : List Char := ['a', 'b', 'c', 'd', 'h']

/-- Source: DL 53/2004 [anexo] art. 39 n.º 1 (vigor 2022-04-11). The limited qualification incident is opened only if the
judge has elements that justify it. -/
def limitedQualificationOpened (elementsJustify : Bool) : Bool := elementsJustify

/-- Source: DL 53/2004 [anexo] art. 39 n.º 2 a) (vigor 2022-04-11). Any interested party may ask
within five days that the sentence be completed with the other items of art. 36 n.º 1; `dilation` is
0, or that of the citation, counted with the five days as one period. -/
def complementRequestTimely (start dilation requestDay : Nat) : Prop :=
  requestDay ≤ cpcEnd calendario true start (dilation + 5)

/-- Source: DL 53/2004 [anexo] art. 39 n.º 3 (vigor 2022-04-11). The applicant deposits the amount the judge specifies, or
secures it by bank guarantee. -/
def securityGiven (amountSpecified deposited guaranteed : Cents) : Prop :=
  amountSpecified ≤ deposited ∨ amountSpecified ≤ guaranteed

/-- Source: DL 53/2004 [anexo] art. 39 n.º 4 (vigor 2022-04-11). Once the complement is requested validly, art. 36 is complied
with in full and the qualification incident proceeds with full character. -/
def fullProceedings (complementRequestedAndSecured : Bool) : Bool := complementRequestedAndSecured

/-- Source: DL 53/2004 [anexo] art. 39 n.º 5 e 6 (vigor 2022-04-11). Whoever requested the
complement may demand reimbursement from the persons who, in breach of their duties as
administrators, did not ask for the declaration of insolvency or delayed it; the right "prescreve"
after five years (`start` is not fixed by the article), passed from a Sunday or holiday. -/
def reimbursementTimely (start claimDay : Date) : Prop :=
  claimDay.toDays ≤ (passaFim (addMonths start 60)).toDays

/-- The five years end on Sunday, 8 March 2026: the claim of Monday the 9th is in time. -/
example : reimbursementTimely ⟨2021, 3, 8⟩ ⟨2026, 3, 9⟩ ∧
    ¬ reimbursementTimely ⟨2021, 3, 8⟩ ⟨2026, 3, 10⟩ := by
  unfold reimbursementTimely
  decide +kernel

/-- Consequences of art. 39 n.º 7 when nobody asks for the complement. -/
structure NoComplement where
  debtorKeepsPowers : Bool
  normalEffectsOfDeclaration : Bool
  processEndsOnFinalSentence : Bool
  administratorLimitedToOpinion : Bool

/-- Source: DL 53/2004 [anexo] art. 39 n.º 7 a) a c) (vigor 2022-04-11). If the complement is not requested the debtor keeps its
powers and none of the usual effects of the declaration occurs; the process is closed when the sentence is final
(without prejudice to the limited incident); the administrator only gives the opinion of art. 188 n.º 6. -/
def noComplementRegime : NoComplement := ⟨true, false, true, true⟩

/-- Source: DL 53/2004 [anexo] art. 39 n.º 7 d) (vigor 2022-04-11). After the closure anyone entitled may start a new
insolvency process at any time, but it continues only if the amount the judge reasonably thinks necessary is
deposited. -/
def newProcessContinues (required deposited : Cents) : Prop := required ≤ deposited

/-! ## Art. 40: embargos to the sentence -/

/-- Who may oppose by embargos (n.º 1). -/
inductive Embargante
  | debtorInAbsoluteDefault
  | closeRelative
  | heirOrRepresentativeOfDeceased
  | creditor
  | legallyLiable
  | partnerOrMember
  deriving DecidableEq, Repr

/-- The facts that decide standing. -/
structure Facts40 where
  /-- "revelia absoluta": the debtor never took part in the process -/
  absoluteDefault : Bool
  notPersonallyCited : Bool
  debtorNaturalPerson : Bool
  sentenceBasedOnFlight : Bool
  deathBeforeEndOfPeriodOfA : Bool
  creditorLegitimated : Bool
  deriving Repr

/-- Source: DL 53/2004 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Standing: a) debtor in absolute
default not cited in person; b) close family of a natural person, when the declaration rests on
flight; c) spouse, heir, legatee or representative, when the debtor could oppose under a) and died
before that period ended; d) creditors who show that quality; e) those legally liable; f) partners
or members. -/
def hasStanding (e : Embargante) (f : Facts40) : Bool :=
  match e with
  | .debtorInAbsoluteDefault => f.absoluteDefault && f.notPersonallyCited
  | .closeRelative => f.debtorNaturalPerson && f.sentenceBasedOnFlight
  | .heirOrRepresentativeOfDeceased =>
    f.absoluteDefault && f.notPersonallyCited && f.deathBeforeEndOfPeriodOfA
  | .creditor => f.creditorLegitimated
  | .legallyLiable => true
  | .partnerOrMember => true

/-- A debtor cited in person could not oppose, and so neither can the heir. -/
example : hasStanding .heirOrRepresentativeOfDeceased
    ⟨true, false, true, false, true, false⟩ = false := by
  decide

/-- Source: DL 53/2004 [anexo] art. 40 n.º 2 (vigor 1900-01-01). Last day for the embargos: five
days after the notification to the embargante (`start`, `dilation` 0) or after the end of the
dilation that applies, counted with it as one period from the day `start` it runs from (for the
edital, the publication of the announcement). -/
def embargosLastDay (start dilation : Nat) : Nat :=
  cpcEnd calendario true start (dilation + 5)

/-- Announcement published on 2 March 2026: five days of dilation and five for the embargos end on
the 12th. -/
example : embargosLastDay (Date.toDays ⟨2026, 3, 2⟩) editalDilation =
    Date.toDays ⟨2026, 3, 12⟩ := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 40 n.º 2 (vigor 1900-01-01). Embargos are admissible only if
filed in time, by someone with standing, and alleging facts or requesting evidence not considered by
the court and capable of defeating the grounds of the declaration. -/
def embargosAdmissible (e : Embargante) (f : Facts40) (start dilation filedDay : Nat)
    (newFactsOrEvidenceCapableOfDefeating : Bool) : Prop :=
  filedDay ≤ embargosLastDay start dilation ∧ hasStanding e f = true ∧
    newFactsOrEvidenceCapableOfDefeating = true

/-- Source: DL 53/2004 [anexo] art. 40 n.º 3 (vigor 1900-01-01). Embargos, or an appeal against a decision maintaining the
declaration, suspend the liquidation and partition of the assets, without prejudice to art. 158 n.º 2 (the case it
permits is `art158n2Permits`). -/
def liquidationSuspended (embargosFiled appealPending art158n2Permits : Bool) : Bool :=
  (embargosFiled || appealPending) && !art158n2Permits

/-! ## Art. 41: processing of the embargos -/

/-- Source: DL 53/2004 [anexo] art. 41 n.º 1 (vigor 2004-09-15). The petition is filed at once as a
separate record and the case goes to the judge for the preliminary order on the day after the period
of art. 40 n.º 2 ended, or on the next day the court is open. -/
def embargosConclusionDay (start dilation : Nat) : Nat :=
  roll calendario.opn (embargosLastDay start dilation + 1)

/-- Notification on 1 March 2026: the period ends on Friday the 6th, and the case goes to the judge
on Monday the 9th. -/
example : embargosConclusionDay (Date.toDays ⟨2026, 3, 1⟩) 0 = Date.toDays ⟨2026, 3, 9⟩ := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 41 n.º 2 (vigor 2004-09-15). Unless rejected at once, the
administrator and the other party are notified to answer within five days. -/
def answerLastDay (notificationDay : Nat) : Nat := cpcEnd calendario true notificationDay 5

/-- Source: DL 53/2004 [anexo] art. 41 n.º 4 (vigor 2004-09-15). After the answer and the evidence
that must be produced beforehand (at most ten days), the trial takes place within the next five
days. Latest day of the trial, counted from the notification to answer. -/
def latestTrialDay (notificationDay : Nat) : Nat :=
  cpcEnd calendario true (cpcEnd calendario true (answerLastDay notificationDay) 10) 5

/-! ## Art. 53: another administrator chosen by the creditors -/

/-- Source: DL 53/2004 [anexo] art. 53 n.º 1 (vigor 2012-05-20). The creditors in assembly may, after the administrator is
appointed, elect another person, listed or not, and fix his remuneration, provided his acceptance was filed before the
vote and the decision has the majority of art. 53 n.º 1. -/
def electionApproved (acceptanceFiledBeforeVote : Bool) (v : Votes) : Prop :=
  acceptanceFiledBeforeVote = true ∧ majority53 v

/-- Source: DL 53/2004 [anexo] art. 53 n.º 2 (vigor 2012-05-20). A person not on the official list may be elected only in cases
duly justified by the size of the enterprise, the specificity of its branch of activity or the complexity of the
process. -/
def nomineeEligible (onOfficialList : Bool) (justifiedBySizeBranchOrComplexity : Bool) : Bool :=
  onOfficialList || justifiedBySizeBranchOrComplexity

/-- Source: DL 53/2004 [anexo] art. 53 n.º 3 (vigor 2012-05-20). The judge may refuse to appoint the person elected only if he
lacks idoneidade or aptidão, the remuneration approved is manifestly excessive, or, for a person not on the list,
none of the circumstances of n.º 2 holds. -/
def judgeMayRefuse (lacksSuitability manifestlyExcessivePay onOfficialList circumstanceOfN2 : Bool) : Bool :=
  lacksSuitability || manifestlyExcessivePay || (!onOfficialList && !circumstanceOfN2)

/-! ## Art. 59: liability of the administrator -/

/-- Source: DL 53/2004 [anexo] art. 59 n.º 1 e 4 (vigor 2012-05-20). Liability to the debtor and to the creditors of the
insolvency and of the estate for damage from culpable breach of duty, the fault being measured by a careful and
orderly administrator; only for acts or omissions after the appointment. -/
def liableForBreach (breachOfDuty culpableByDiligentAdministratorStandard damage afterAppointment : Bool) : Bool :=
  breachOfDuty && culpableByDiligentAdministratorStandard && damage && afterAppointment

/-- Source: DL 53/2004 [anexo] art. 59 n.º 2 e 4 (vigor 2012-05-20). Liability to the creditors of
the estate when it is insufficient to satisfy them in full and their claims result from an act of
the administrator after his appointment, unless the insufficiency was unforeseeable given what he
knew or should not have ignored. -/
def liableToEstateCreditors (estateInsufficient claimResultsFromAdministratorAct
    insufficiencyUnforeseeable afterAppointment : Bool) : Bool :=
  estateInsufficient && claimResultsFromAdministratorAct && !insufficiencyUnforeseeable &&
    afterAppointment

/-- Source: DL 53/2004 [anexo] art. 59 n.º 3 e 4 (vigor 2012-05-20). Joint liability with his
auxiliaries for their acts and omissions after his appointment, unless he proves he was not at fault
or that the damage would have occurred even with due diligence. -/
def liableForAuxiliaries (auxiliaryCausedDamage provedNoFault provedDamageUnavoidable
    afterAppointment : Bool) : Bool :=
  auxiliaryCausedDamage && !(provedNoFault || provedDamageUnavoidable) && afterAppointment

/-- Nothing done before the appointment makes him liable. -/
example : liableToEstateCreditors true true false false = false ∧
    liableForAuxiliaries true false false false = false := by
  decide

/-- Source: DL 53/2004 [anexo] art. 59 n.º 5 (vigor 2012-05-20). Last day of the claim: two years
from when the injured party learned of the right, and never after the same period from the end of
the administrator's functions; passed from a Sunday or holiday. -/
def prescriptionEnd (knowledge : Date) (cessation : Option Date) : Nat :=
  let named := match cessation with
    | none => (addMonths knowledge 24).toDays
    | some c => min (addMonths knowledge 24).toDays (addMonths c 24).toDays
  ccEnd calendario named 0

/-- The two years end on Sunday, 9 March 2025, and pass to Monday, also when the cap sets them. -/
example : prescriptionEnd ⟨2023, 3, 9⟩ none = (⟨2025, 3, 10⟩ : Date).toDays ∧
    prescriptionEnd ⟨2024, 6, 1⟩ (some ⟨2023, 3, 9⟩) = (⟨2025, 3, 10⟩ : Date).toDays := by
  decide +kernel

/-- The cap binds: someone who learns of the damage three years after the administrator left cannot claim, although
two years from knowledge would give a later date. -/
theorem prescription_cap_binds :
    prescriptionEnd ⟨2020, 6, 1⟩ (some ⟨2017, 6, 1⟩) <
      ccEnd calendario (addMonths ⟨2020, 6, 1⟩ 24).toDays 0 := by decide +kernel

/-! ## Art. 61: quarterly information and filing -/

/-- Source: DL 53/2004 [anexo] art. 61 n.º 1 (vigor 1900-01-01). The `k`-th quarterly report (k ≥ 1)
is due at the end of the `k`-th three months after `assembly`, the assembly that appraised the
report or, when none is held, the 45th day after the sentence (art. 36 n.º 4). The creditors'
committee, if any, countersigns it. -/
def quarterlyReportDue (assembly : Date) (k : Nat) : Date :=
  Date.ofDays (roll calendario.opn (addMonths assembly (3 * k)).toDays)

/-- Assembly on 1 February 2026: 1 May is a holiday, and the first report is due on Monday the
4th. -/
example : quarterlyReportDue ⟨2026, 2, 1⟩ 1 = ⟨2026, 5, 4⟩ := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 61 n.º 2 (vigor 1900-01-01). The administrator files every record of each liquidation step
and states in the case file where the documents are kept. -/
def archiveDutyMet (filed locationStated : Bool) : Bool := filed && locationStated

/-! ## Art. 62: accounts -/

/-- Source: DL 53/2004 [anexo] art. 62 n.º 1 (vigor 2022-04-11). Last day to present accounts: ten
days after the notification of the conta de custas or after the end of functions, whatever the
reason (`event` is the day of either), extended by the judge's order by `extension` days. -/
def accountsLastDay (event extension : Nat) : Nat :=
  cpcEnd calendario true event (10 + extension)

/-- From 5 March 2026 with ten more days the period ends on the 25th; without them on Monday the
16th. -/
example : accountsLastDay (Date.toDays ⟨2026, 3, 5⟩) 10 = Date.toDays ⟨2026, 3, 25⟩ ∧
    accountsLastDay (Date.toDays ⟨2026, 3, 5⟩) 0 = Date.toDays ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Source: DL 53/2004 [anexo] art. 62 n.º 2 (vigor 2022-04-11). Accounts may be demanded at any moment by the judge, on his
own initiative or at the request of the committee or the assembly; the period he fixes may not be less than 15 days. -/
def demandedPeriodOk (days : Nat) : Prop := 15 ≤ days

/-- Source: DL 53/2004 [anexo] art. 62 n.º 3 (vigor 2022-04-11). The accounts are drawn as a current account with a summary of
all receipts and expenses, including payments in partial distributions (art. 178), and accompanied by numbered
vouchers cross-referenced in each item. -/
def accountsInProperForm (currentAccountForm summaryOfReceiptsAndExpenses partialDistributionsMade includesPartialDistributions
    vouchersNumberedAndReferenced : Bool) : Bool :=
  currentAccountForm && summaryOfReceiptsAndExpenses && (!partialDistributionsMade || includesPartialDistributions) &&
    vouchersNumberedAndReferenced

/-! ## Art. 64: judgment of the accounts -/

/-- Source: DL 53/2004 [anexo] art. 64 n.º 1 (vigor 2012-05-20). Reading 1: the creditors and the
debtor are notified by éditos of ten days and then have five days to pronounce. Last day to
pronounce, counted from the posting, the two periods as one. -/
def pronounceLastDay (posting : Nat) : Nat := cpcEnd calendario true posting (10 + 5)

/-- Source: DL 53/2004 [anexo] art. 64 n.º 1 (vigor 2012-05-20). Reading 2: the five days run at the
same time as the ten days of the éditos, so the last day is that of the éditos. -/
def pronounceLastDayConcurrent (posting : Nat) : Nat :=
  max (cpcEnd calendario true posting 10) (cpcEnd calendario true posting 5)

/-- Source: DL 53/2004 [anexo] art. 64 n.º 2 (vigor 2012-05-20). After the pronouncements the Ministério Público is given the
case file, then the judge decides after any evidence needed. -/
def prosecutorHeardBeforeDecision : Bool := true

/-- The concurrent reading never ends later. -/
theorem art64_concurrent_not_later (p : Nat) :
    pronounceLastDayConcurrent p ≤ pronounceLastDay p :=
  Nat.max_le.mpr ⟨roll_mono _ (Nat.add_le_add_left (by decide : 10 ≤ 15) p),
    roll_mono _ (Nat.add_le_add_left (by decide : 5 ≤ 15) p)⟩

/-- Éditos posted on 5 March 2026: 20 March on the first reading, 16 March on the second. -/
theorem art64_readings_can_differ :
    pronounceLastDay (Date.toDays ⟨2026, 3, 5⟩) = Date.toDays ⟨2026, 3, 20⟩ ∧
      pronounceLastDayConcurrent (Date.toDays ⟨2026, 3, 5⟩) = Date.toDays ⟨2026, 3, 16⟩ := by
  decide +kernel

/-! ## Art. 67: creditors' committee, assembly's powers -/

/-- Source: DL 53/2004 [anexo] art. 67 n.º 1 (vigor 1900-01-01). When the assembly itself creates the committee (the judge
not having done so) it has three, five or seven members and two alternates. -/
def committeeSizeOk (members alternates : Nat) : Prop :=
  (members = 3 ∨ members = 5 ∨ members = 7) ∧ alternates = 2

instance (m a : Nat) : Decidable (committeeSizeOk m a) := by unfold committeeSizeOk; infer_instance

/-- Source: DL 53/2004 [anexo] art. 67 n.º 1 (vigor 1900-01-01). The assembly may elect two additional members to a committee
named by the judge. -/
def additionalElectedMembers : Nat := 2

/-- Which majority a decision of the assembly under n.º 1 needs. -/
inductive Maj | art53 | general77
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 67 n.º 3 (vigor 1900-01-01). Decisions of n.º 1 need the majority of art. 53 n.º 1, except
the removal of a member for just cause, which falls back on the general rule of art. 77. -/
def requiredMajority (dismissalForJustCause : Bool) : Maj :=
  if dismissalForJustCause then .general77 else .art53

/-- Source: DL 53/2004 [anexo] art. 67 n.º 3 (vigor 1900-01-01). The decision is carried. -/
def assemblyDecisionCarried (dismissalForJustCause : Bool) (v : Votes) : Prop :=
  match requiredMajority dismissalForJustCause with
  | .art53 => majority53 v
  | .general77 => majority77 v

/-- Removing a member for just cause is never harder than any other change to the committee. -/
theorem just_cause_dismissal_easier (v : Votes) (h : assemblyDecisionCarried false v) :
    assemblyDecisionCarried true v := by
  simp only [assemblyDecisionCarried, requiredMajority, if_true] at *
  exact majority53_implies_77 v h

/-! ## Art. 69: committee deliberations -/

/-- Source: DL 53/2004 [anexo] art. 69 n.º 1 (vigor 1900-01-01). The committee meets when the chairman convenes it or two
other members do. -/
def mayConvene (isChairman : Bool) (otherMembersAsking : Nat) : Prop :=
  isChairman = true ∨ 2 ≤ otherMembersAsking

/-- Outcomes of a committee vote. -/
inductive Decision | carried | rejected | noQuorum | tie
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 69 n.º 2 (vigor 1900-01-01). No deliberation without the
majority of the members. Decisions go by the majority of the votes of those present (read: more for
than against); on a tie the chairman has the casting vote. `chairmanVote` is `none` when he is
absent or abstained, and the tie stays (the text does not say). -/
def committeeDecision (members present votesFor votesAgainst : Nat) (chairmanVote : Option Bool) :
    Decision :=
  if present * 2 ≤ members then .noQuorum
  else if votesAgainst < votesFor then .carried
  else if votesFor < votesAgainst then .rejected
  else match chairmanVote with
    | some inFavour => if inFavour then .carried else .rejected
    | none => .tie

/-- Two for, two against: the tie stays if the chairman abstained. -/
example : committeeDecision 5 5 2 2 none = .tie ∧
    committeeDecision 5 5 2 2 (some true) = .carried := by
  decide

/-- Source: DL 53/2004 [anexo] art. 69 n.º 2 (vigor 1900-01-01). Stricter reading of "maioria de votos dos membros presentes":
more than half of those present vote in favour (abstentions count against). -/
def committeeCarriedAbsolute (present votesFor : Nat) : Prop := present < 2 * votesFor

/-- The strict reading implies the literal one in a quorate meeting where `votesFor + votesAgainst ≤ present`. -/
theorem absolute_implies_relative (present votesFor votesAgainst : Nat) (h : present < 2 * votesFor)
    (hle : votesFor + votesAgainst ≤ present) : votesAgainst < votesFor := by omega

/-- Five present, two for, one against, two abstaining: carried on the reading used, not on the strict reading. -/
theorem committee_readings_differ :
    committeeDecision 7 5 2 1 (some true) = .carried ∧ ¬ committeeCarriedAbsolute 5 2 := by
  refine ⟨by decide, ?_⟩
  unfold committeeCarriedAbsolute; decide

/-- Source: DL 53/2004 [anexo] art. 69 n.º 3 (vigor 1900-01-01). A written vote is admitted if all members previously agreed to
deliberate in that form. -/
def writtenVoteAdmitted (allMembersAgreedBeforehand : Bool) : Bool := allMembersAgreedBeforehand

/-- Source: DL 53/2004 [anexo] art. 69 n.º 4 e 5 (vigor 1900-01-01). The chairman communicates the deliberations to the judge;
no complaint to the court lies against them. -/
def complaintAdmissible : Bool := false

/-- Source: DL 53/2004 [anexo] art. 69 n.º 4 (vigor 1900-01-01). The committee's deliberations are communicated to the judge by
its chairman, and by no one else. -/
def communicatedByChairman (isChairman : Bool) : Bool := isChairman

/-! ## Art. 75: convening the creditors' assembly -/

/-- Source: DL 53/2004 [anexo] art. 75 n.º 1 (vigor 2012-05-20). The judge convenes the assembly on his own initiative or at the
request of the administrator, the committee, or a creditor or group of creditors whose claims are, in the judge's
estimate, at least one fifth of the total of non-subordinated claims. -/
def creditorsMayRequest (creditorsClaims totalNonSubordinated : Nat) : Prop :=
  totalNonSubordinated ≤ 5 * creditorsClaims

instance (a b : Nat) : Decidable (creditorsMayRequest a b) := by unfold creditorsMayRequest; infer_instance

/-- Source: DL 53/2004 [anexo] art. 75 n.º 2 (vigor 2012-05-20). Announcement on Citius and posting
on the door of the debtor's seat or residence and establishments, at least ten days before the
meeting. It is a notice counted back from the meeting, and is not moved. -/
def noticeTimely (noticeDay meetingDay : Nat) : Prop := noticeDay + 10 ≤ meetingDay

/-- Recipients of the registered circulars. -/
inductive Addressee
  | fiveLargestCreditors
  | debtor
  | debtorsAdministrators
  | workersCommittee
  deriving DecidableEq, Repr

/-- Source: DL 53/2004 [anexo] art. 75 n.º 3 (vigor 2012-05-20). The five largest creditors, the debtor, its administrators and
the workers' committee are also warned by registered circulars, with the same notice. -/
def circularAddressees : List Addressee :=
  [.fiveLargestCreditors, .debtor, .debtorsAdministrators, .workersCommittee]

/-- What the notice must contain. -/
structure Notice75 where
  processId : Bool
  debtorNameAndAddress : Bool
  warnsUnclaimedCreditors : Bool
  participationLimits : Bool

/-- Source: DL 53/2004 [anexo] art. 75 n.º 4 (vigor 2012-05-20). The notice contains the process, the debtor's name and seat or
residence if known, the warning to creditors who have not claimed (while the period for claims is still running) and
the limits to participation set under art. 72 n.º 4 (when there are any), with the possibility of grouping or
representation. -/
def noticeComplete (claimsPeriodRunning limitsSet : Bool) (n : Notice75) : Prop :=
  n.processId = true ∧ n.debtorNameAndAddress = true ∧
  (claimsPeriodRunning = true → n.warnsUnclaimedCreditors = true) ∧
  (limitsSet = true → n.participationLimits = true)

/-! ## Art. 76: suspension of the assembly -/

/-- Source: DL 53/2004 [anexo] art. 76 (vigor 2012-05-20). The judge may suspend the work of the
assembly and resume it on one of the next 15 business days. -/
def resumptionOk (suspensionDay resumeDay : Nat) : Prop :=
  calendario.biz resumeDay = true ∧ suspensionDay < resumeDay ∧
    resumeDay ≤ addC calendario.biz suspensionDay 15

/-! ## Art. 77: general majority, in use -/

/-- Source: DL 53/2004 [anexo] art. 77 (vigor 1900-01-01). The deliberation is carried by the general majority whatever the
number of creditors present or represented or the percentage of the credits they hold (no quorum). -/
def assemblyCarriedGeneral (v : Votes) (higherRequirement : Votes → Prop := fun _ => True) : Prop :=
  majority77 v higherRequirement

end Law.Acts.DL_53_2004.P001
