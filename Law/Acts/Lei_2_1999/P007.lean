import Law.Common

/-!
# Lei 2/1999 (Lei de Imprensa), articles 15-39 (selection)

## Articles formalized
* 15 (requisitos): front-page items of periodicals, the ficha técnica (n.º 2), items of non-periodicals (n.º 3),
  the magazine exemption for the director's name (n.º 4).
* 17 (estatuto editorial): council opinion, ratification, insertion in the first issue, 10-day remittance, annual
  publication, alterations.
* 19 (director): competence, hearing of the conselho de redacção, 5-day opinion, dispensations.
* 23 (conselho de redacção): exists with more than five journalists; 5-day opinion on disciplinary matters.
* 25 (exercício do direito de resposta): 30/60-day windows by periodicity, suspension by force majeure, form of
  delivery, 300-word limit or the length of the provoking part.
* 26 (publicação): paid excess, publication deadlines by periodicity, placement on interior odd page, refusal grounds
  and refusal-notice deadlines, triple price after a final judgment of falsity.
* 27 (efectivação coerciva): 10 days to go to court, 2 days to contest, 2 days to decide, publication per 26 n.º 2.
* 30, 31 (penalties for press crimes): limits raised by one third; director's omission: limits reduced by one third;
  authorship and exemptions.
* 33 (atentado à liberdade de imprensa): penalty frames, aggravated frame for State agents.
* 34 (publicação das decisões): 5-day request, 3-day / two-issue publication, ceased publications.
* 35 (contra-ordenações): four coima bands, halving for natural persons and for negligence, who answers.
* 36 (competence and destination of coimas): ICS for arts. 5 n.º 2, 15, 18 n.º 2; 40 % ICS / 60 % State.
* 39 (identificação do autor): 5-day notification and the consequences of silence or a false statement.

## Modelling choices and readings
* Time is counted in whole days as offsets from the triggering event (`Nat`); the statute does not say how days are
  counted, so no calendar rule is applied.
* Periodicity is a four-way classification (`Periodicity`): daily, weekly, more often than weekly but not daily
  (e.g. twice a week), and less often than weekly.
* 25 n.º 1 ("30 dias, se se tratar de diário ou semanário, e de 60 dias, no caso de publicação com menor
  frequência"): read literally, a publication more frequent than weekly but not daily is in neither branch
  (`replyWindow` returns `none`); the purposive reading (`replyWindowPurposive`) puts it with the 30-day branch.
  See Findings.
* 26 n.º 7 ("nos 3 ou 10 dias ... tratando-se respectivamente de publicações diárias ou semanais ou de periodicidade
  superior"): two numbers for three categories. Reading A: daily or weekly 3, longer 10. Reading B: daily 3, weekly or
  longer 10. `refusalNoticeA` / `refusalNoticeB`, `refusal_readings_differ_on_weekly`.
* 26 n.º 2 c): "demais publicações periódicas" is residual, so a twice-weekly publication gets the 7-day threshold,
  later than a weekly one (`twiceWeekly_later_than_weekly`). Noted, not a finding (the rule is complete, only uneven).
* 26 n.º 7 vs n.º 2 a): a daily may notify refusal on day 3 although publication was due by day 2
  (`daily_refusal_after_publication_deadline`). The refusal is a separate act, so this is a note.
* 30 n.º 2 and 31 n.º 3: limits are computed exactly in thirds of the base unit (`Frame` scaled by 3). Whether the
  director's reduced penalty (31 n.º 3) applies to the base frame of the "tipo legal" or to the frame already raised by
  30 n.º 2 is not said: `directorFrameOnBase` (2/3) vs `directorFrameOnRaised` (8/9),
  `director_readings_differ`.
* 35: amounts stay in escudos, as in the DB text (no conversion appears in the article). n.º 2 and n.º 7 both
  halve; read as cumulative (a negligent natural person: one quarter), `negligent_natural_quarter`.
* 39 n.º 2 ("se o notificado nada disser"): an answer after the 5-day period is read as silence.
* Judgment facts (force majeure, "manifestamente" unfounded, "podendo fazê-lo", "intervenção meramente técnica")
  are `Bool` inputs.

## Notes (not findings)
* 35 n.º 1 b) cites "no n.º 2 do artigo 28.º, e no n.º 2 do artigo 28.º": a duplicated reference, harmless.
* 35 n.º 1 a) cites "n.os 2 e 3 do artigo 19.º": n.º 2 is a competence rule and n.º 3 binds the conselho de
  redacção, not the owner who answers under 35 n.º 4; kept as stated.
* 35 n.º 1 a)/b) cover 26 n.º 1-6, not n.º 7-8; 35 n.º 6 makes attempt punishable without a stated reduction.
* 17 n.º 2 and 19 presuppose a conselho de redacção that exists only above five journalists (23 n.º 1).
* 17, 27, 34, 36 name the Alta Autoridade para a Comunicação Social and the Instituto da Comunicação Social, as in
  the DB text of this version.

## Findings
* `literal_reply_window_gap`: depends on the reading. Art. 25 n.º 1 gives «30 dias, se se tratar de
  diário ou semanário, e de 60 dias, no caso de publicação com menor frequência».
  - the list is literal: a periodical that comes out more than once a week, but not daily, is
    neither «diário» nor «semanário» nor of lower frequency, so it has no period;
  - «menor frequência» is lower than weekly, and whatever comes out at least once a week follows the
    rule of the semanário: it has 30 days. No defect.

## Left out
* 30 n.º 1 and 31 n.º 1 remissions to the general penal law; 35 n.º 3 (apreensão under DL 433/82 art. 48.º-A);
  the penalties of CP art. 360.º n.º 1 named in 39 n.º 2 (a parameter, not read here).
-/

namespace Law.Acts.Lei_2_1999.P007

open Law

/-! ## Periodicity -/

inductive Periodicity where
  | daily
  | weekly
  | moreThanWeeklyNotDaily
  | lessThanWeekly
  deriving DecidableEq, Repr

/-! ## Article 15 -/

/-- Items checked on the first page of a periodical. -/
structure FrontPage where
  title : Bool
  date : Bool
  period : Bool
  directorName : Bool
  priceOrFree : Bool

/-- Source: Lei 2/1999 [corpo] art. 15 n.º 1 (vigor 2015-09-27). Front page complete; n.º 4 exempts magazines from the
director's name. -/
def frontPageOk (isMagazine : Bool) (f : FrontPage) : Bool :=
  f.title && f.date && f.period && (f.directorName || isMagazine) && f.priceOrFree

/-- Items of the ficha técnica of a periodical. -/
structure FichaTecnica where
  registrationNumber : Bool
  ownerName : Bool
  ownerNIPC : Bool
  boardMembers : Bool
  holdersOf5PctOrMore : Bool
  directorsAndDeputies : Bool
  addresses : Bool
  printRun : Bool
  statuteOrLink : Bool

/-- Source: Lei 2/1999 [corpo] art. 15 n.º 2 (vigor 2015-09-27). The ficha técnica is complete; holders are listed from
a 5 % share of capital (shares in milli-percent, 5 % = 5000). -/
def fichaOk (f : FichaTecnica) : Bool :=
  f.registrationNumber && f.ownerName && f.ownerNIPC && f.boardMembers && f.holdersOf5PctOrMore &&
  f.directorsAndDeputies && f.addresses && f.printRun && f.statuteOrLink

/-- Source: Lei 2/1999 [corpo] art. 15 n.º 2 (vigor 2015-09-27). A capital holder must be named from 5 %. -/
def mustNameHolder (shareMilliPct : Rate) : Bool := shareMilliPct ≥ 5000

/-- Source: Lei 2/1999 [corpo] art. 15 n.º 3 (vigor 2015-09-27). Non-periodicals: author, publisher, number of copies,
printer's address, printing date. -/
def nonPeriodicalOk (author publisher copies printerAddr printDate : Bool) : Bool :=
  author && publisher && copies && printerAddr && printDate

theorem magazine_needs_no_director (f : FrontPage) :
    frontPageOk true f = frontPageOk true { f with directorName := false } := by
  cases f; simp [frontPageOk]

/-! ## Article 17 -/

/-- Source: Lei 2/1999 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Content of the editorial statute of an informative
periodical. -/
def statuteContentOk (orientationAndObjectives deontologyCommitment readersGoodFaith : Bool) : Bool :=
  orientationAndObjectives && deontologyCommitment && readersGoodFaith

/-- Facts about the adoption of the editorial statute (days counted from the first issue). -/
structure StatuteAdoption where
  draftedByDirector : Bool
  councilOpinion : Bool
  ratifiedByOwner : Bool
  inFirstPageOfFirstIssue : Bool
  daysToRegulator : Nat
  publishedWithAnnualAccounts : Bool

/-- Source: Lei 2/1999 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Adoption procedure; remittance to the AACS within 10
days. Source: Lei 2/1999 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Annual publication with the accounts. -/
def adoptionOk (a : StatuteAdoption) : Bool :=
  a.draftedByDirector && a.councilOpinion && a.ratifiedByOwner && a.inFirstPageOfFirstIssue &&
  a.daysToRegulator ≤ 10 && a.publishedWithAnnualAccounts

/-- Source: Lei 2/1999 [corpo] art. 17 n.º 4 (vigor 1900-01-01). Alterations: prior council opinion, reproduction in the
first issue after ratification, sent within 10 days. -/
def alterationOk (priorCouncilOpinion inFirstIssueAfterRatification : Bool) (daysToRegulator : Nat) : Bool :=
  priorCouncilOpinion && inFirstIssueAfterRatification && daysToRegulator ≤ 10

/-! ## Article 19 -/

/-- Source: Lei 2/1999 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Designation or dismissal of the director requires
hearing the council; n.º 4 dispenses it for the first director and doctrinal publications. -/
def councilHearingRequired (firstDirector doctrinal : Bool) : Bool := !(firstDirector || doctrinal)

/-- Source: Lei 2/1999 [corpo] art. 19 n.º 3 (vigor 1900-01-01). The council's reasoned opinion is due within five
days of receipt of the request. -/
def directorOpinionTimely (daysFromRequest : Nat) : Bool := daysFromRequest ≤ 5

/-- Source: Lei 2/1999 [corpo] art. 19 n.º 2 (vigor 1900-01-01). A designation is regular when made by the owner and,
where required, after hearing the council. -/
def designationOk (byOwner heardCouncil firstDirector doctrinal : Bool) : Bool :=
  byOwner && (heardCouncil || !councilHearingRequired firstDirector doctrinal)

/-! ## Article 23 -/

/-- Source: Lei 2/1999 [corpo] art. 23 n.º 1 (vigor 1900-01-01). A conselho de redacção is elected with more than five
journalists. -/
def hasCouncil (journalists : Nat) : Bool := journalists > 5

/-- Source: Lei 2/1999 [corpo] art. 23 n.º 2 f) (vigor 1900-01-01). Opinion on admission/discipline within five days
of delivery of the file. -/
def disciplinaryOpinionTimely (daysFromDelivery : Nat) : Bool := daysFromDelivery ≤ 5

theorem five_journalists_no_council : hasCouncil 5 = false ∧ hasCouncil 6 = true := by decide

/-! ## Article 25 -/

/-- Source: Lei 2/1999 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Literal window: 30 days for a diário or semanário,
60 days for less frequent publications; nothing for the intermediate class. -/
def replyWindow : Periodicity → Option Nat
  | .daily | .weekly => some 30
  | .lessThanWeekly => some 60
  | .moreThanWeeklyNotDaily => none

/-- Source: Lei 2/1999 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Purposive reading: anything at least weekly gets
30 days. -/
def replyWindowPurposive : Periodicity → Nat
  | .lessThanWeekly => 60
  | _ => 30

/-- Source: Lei 2/1999 [corpo] art. 25 n.º 1 (vigor 1900-01-01). The holder, legal representative or heirs may
exercise the right; n.º 2: the period is suspended for the days of force-majeure impediment. -/
def replyTimely (window : Nat) (byEntitledPerson : Bool) (daysSinceInsertion suspendedDays : Nat) : Bool :=
  byEntitledPerson && daysSinceInsertion ≤ window + suspendedDays

/-- Source: Lei 2/1999 [corpo] art. 25 n.º 3 (vigor 1900-01-01). Form: signed, identified, proof of receipt, sent to the
director, invoking the right. -/
def replyFormOk (signedAndIdentified proofOfReceipt toDirector invokesRight : Bool) : Bool :=
  signedAndIdentified && proofOfReceipt && toDirector && invokesRight

/-- Source: Lei 2/1999 [corpo] art. 25 n.º 4 (vigor 1900-01-01). Word limit: 300 words or the provoking part, if longer
(identification, signature and formulae excluded). -/
def wordLimit (provokingWords : Nat) : Nat := max 300 provokingWords

/-- Source: Lei 2/1999 [corpo] art. 25 n.º 4 (vigor 1900-01-01). Content limits: direct and useful relation, length,
no disproportionately offensive or criminal expressions. -/
def replyContentOk (directUsefulRelation : Bool) (words provokingWords : Nat) (offensive : Bool) : Bool :=
  directUsefulRelation && words ≤ wordLimit provokingWords && !offensive

/-- Finding that depends on the reading: taken literally, art. 25 n.º 1 gives no period for
periodicals more frequent than weekly but not daily, and only for them. No defect if they follow the
rule of the semanário. -/
theorem literal_reply_window_gap :
    replyWindow .moreThanWeeklyNotDaily = none ∧
    ∀ p, p ≠ .moreThanWeeklyNotDaily → replyWindow p = some (replyWindowPurposive p) := by
  refine ⟨rfl, ?_⟩
  intro p h; cases p <;> simp_all [replyWindow, replyWindowPurposive]

theorem wordLimit_at_least_300 (n : Nat) : 300 ≤ wordLimit n := Nat.le_max_left _ _

/-! ## Article 26 -/

/-- A publication deadline: within `k` days of receipt, or the first issue after day `k`. -/
inductive PubDeadline where
  | within (k : Nat)
  | firstIssueAfter (k : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 2/1999 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Daily: within two days; weekly: first issue printed
after the second day; others: first issue distributed after the 7th day. -/
def pubDeadline : Periodicity → PubDeadline
  | .daily => .within 2
  | .weekly => .firstIssueAfter 2
  | _ => .firstIssueAfter 7

/-- Source: Lei 2/1999 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Compliance given the publication day and the day of
the first issue strictly after a given day (`nextIssueAfter`), both counted from receipt. -/
def pubTimely (nextIssueAfter : Nat → Nat) (p : Periodicity) (pubDay : Nat) : Bool :=
  match pubDeadline p with
  | .within k => pubDay ≤ k
  | .firstIssueAfter k => pubDay ≤ nextIssueAfter k

theorem twiceWeekly_later_than_weekly :
    pubDeadline .weekly = .firstIssueAfter 2 ∧ pubDeadline .moreThanWeeklyNotDaily = .firstIssueAfter 7 := ⟨rfl, rfl⟩

/-- Source: Lei 2/1999 [corpo] art. 26 n.º 1 (vigor 1900-01-01). Words beyond the art. 25 n.º 4 limit are published
only if paid in advance at the commercial-advertising price. -/
def paidExcessWords (words provokingWords : Nat) : Nat := words - wordLimit provokingWords

/-- Source: Lei 2/1999 [corpo] art. 26 n.º 3 (vigor 1900-01-01). Free, same section, same prominence, in one go, headed
as a reply. -/
def presentationOk (free sameSection sameProminence oneGo headed : Bool) : Bool :=
  free && sameSection && sameProminence && oneGo && headed

/-- Source: Lei 2/1999 [corpo] art. 26 n.º 4 (vigor 1900-01-01). A reply to front-page matter occupying less than half
the page may go on an interior odd page with a front-page call note; n.º 5: a rectification of front-page matter
always may. -/
def mayGoInteriorOdd (isRectification frontPage lessThanHalf callNote : Bool) : Bool :=
  frontPage && (isRectification || (lessThanHalf && callNote))

/-- Source: Lei 2/1999 [corpo] art. 26 n.º 7 (vigor 1900-01-01). Grounds on which the director, after hearing the
council, may refuse. -/
def mayRefuse (untimely noStanding manifestlyUnfounded breachesArt25n4 : Bool) : Bool :=
  untimely || noStanding || manifestlyUnfounded || breachesArt25n4

/-- Source: Lei 2/1999 [corpo] art. 26 n.º 7 (vigor 1900-01-01). Refusal notice, reading A: daily or weekly 3 days,
longer periodicity 10. -/
def refusalNoticeA : Periodicity → Option Nat
  | .daily | .weekly => some 3
  | .lessThanWeekly => some 10
  | .moreThanWeeklyNotDaily => none

/-- Source: Lei 2/1999 [corpo] art. 26 n.º 7 (vigor 1900-01-01). Refusal notice, reading B: daily 3 days, weekly or
longer 10. -/
def refusalNoticeB : Periodicity → Option Nat
  | .daily => some 3
  | .weekly | .lessThanWeekly => some 10
  | .moreThanWeeklyNotDaily => none

theorem refusal_readings_differ_on_weekly :
    ∀ p, refusalNoticeA p ≠ refusalNoticeB p ↔ p = .weekly := by
  intro p; cases p <;> simp [refusalNoticeA, refusalNoticeB]

theorem daily_refusal_after_publication_deadline :
    pubDeadline .daily = .within 2 ∧ refusalNoticeA .daily = some 3 ∧ refusalNoticeB .daily = some 3 :=
  ⟨rfl, rfl, rfl⟩

/-- Source: Lei 2/1999 [corpo] art. 26 n.º 8 (vigor 1900-01-01). After a final judgment of falsity, the author pays the
space at three times the advertising table price. -/
def falsityCharge (tablePrice : Cents) (spaceUnits : Nat) : Cents := 3 * tablePrice * spaceUnits

/-! ## Article 27 -/

/-- Source: Lei 2/1999 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Recourse to court within 10 days. -/
def courtRecourseTimely (unsatisfiedOrUnfoundedRefusal : Bool) (days : Nat) : Bool :=
  unsatisfiedOrUnfoundedRefusal && days ≤ 10

/-- Source: Lei 2/1999 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Two days to contest after notification, decision in an
equal period: latest decision day counted from notification. -/
def latestDecisionDay : Nat := 2 + 2

/-- Source: Lei 2/1999 [corpo] art. 27 n.º 4 (vigor 1900-01-01). On success, publication follows art. 26 n.º 2 with a
mention of the judicial or regulatory decision. -/
def coercivePubOk (nextIssueAfter : Nat → Nat) (p : Periodicity) (pubDay : Nat) (mention : Bool) : Bool :=
  pubTimely nextIssueAfter p pubDay && mention

/-! ## Articles 30, 31, 33 -/

/-- A penalty frame (minimum, maximum) in some unit. -/
structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- A frame expressed in thirds of the unit. -/
def Frame.inThirds (f : Frame) : Frame := ⟨3 * f.lo, 3 * f.hi⟩

/-- Source: Lei 2/1999 [corpo] art. 30 n.º 2 (vigor 1900-01-01). Press crimes: limits raised by one third (result in
thirds), unless the law provides another aggravation for the means. -/
def pressFrame (otherAggravation : Bool) (f : Frame) : Frame :=
  if otherAggravation then f.inThirds else ⟨4 * f.lo, 4 * f.hi⟩

/-- Source: Lei 2/1999 [corpo] art. 31 n.º 3 (vigor 1900-01-01). Director's omission, reduced by one third, applied to
the base frame of the offence (result in thirds). -/
def directorFrameOnBase (f : Frame) : Frame := ⟨2 * f.lo, 2 * f.hi⟩

/-- Source: Lei 2/1999 [corpo] art. 31 n.º 3 (vigor 1900-01-01). Same, applied to the frame raised by art. 30 n.º 2
(result in ninths). -/
def directorFrameOnRaised (f : Frame) : Frame := ⟨8 * f.lo, 8 * f.hi⟩

theorem director_readings_differ (f : Frame) (h : 0 < f.hi) :
    3 * (directorFrameOnBase f).hi < (directorFrameOnRaised f).hi := by
  simp [directorFrameOnBase, directorFrameOnRaised]; omega

/-- Roles in a press publication. -/
inductive Role where
  | creator | promoter | declarant | opinionAuthor | director | technical
  deriving DecidableEq, Repr

/-- Facts for art. 31. -/
structure Facts31 where
  consented : Bool
  reproducedIdentifiedDeclaration : Bool
  instigation : Bool
  identifiedOpinionAuthor : Bool
  directorCouldOppose : Bool
  directorOpposed : Bool

/-- Source: Lei 2/1999 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Criminal responsibility by role: creator (n.º 1),
promoter of unconsented publication (n.º 2), director who could but did not oppose (n.º 3), only the declarant /
identified opinion author unless instigation (n.º 4-5), technical intervention exempt (n.º 6). -/
def responsible (r : Role) (x : Facts31) : Bool :=
  let onlyAuthor := (x.reproducedIdentifiedDeclaration && !x.instigation) || x.identifiedOpinionAuthor
  match r with
  | .technical => false
  | .declarant => x.reproducedIdentifiedDeclaration
  | .opinionAuthor => x.identifiedOpinionAuthor
  | .creator => x.consented && !(x.reproducedIdentifiedDeclaration && !x.instigation)
  | .promoter => !x.consented
  | .director => !onlyAuthor && x.directorCouldOppose && !x.directorOpposed

theorem technical_never_responsible (x : Facts31) : responsible .technical x = false := rfl

/-- Source: Lei 2/1999 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Prison 3 months to 2 years or fine of 25 to 100 days;
n.º 2: State agents acting as such, 3 months to 3 years or 30 to 150 days. Returns (prison months, fine days). -/
def attackFrames (stateAgent : Bool) : Frame × Frame :=
  if stateAgent then (⟨3, 36⟩, ⟨30, 150⟩) else (⟨3, 24⟩, ⟨25, 100⟩)

theorem state_agent_frame_wider :
    (attackFrames false).1.lo = (attackFrames true).1.lo ∧ (attackFrames false).1.hi < (attackFrames true).1.hi ∧
    (attackFrames false).2.lo < (attackFrames true).2.lo ∧ (attackFrames false).2.hi < (attackFrames true).2.hi := by
  decide

/-! ## Article 34 -/

/-- Source: Lei 2/1999 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Publication of a conviction is due when the offended
person asks within five days of the final judgment. -/
def convictionPubDue (requested : Bool) (daysAfterFinal : Nat) : Bool := requested && daysAfterFinal ≤ 5

/-- Source: Lei 2/1999 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Daily: within three days of notification; otherwise in
one of the next two issues (`issueIndex` 1 or 2). -/
def convictionPubTimely (p : Periodicity) (daysFromNotification issueIndex : Nat) : Bool :=
  match p with
  | .daily => daysFromNotification ≤ 3
  | _ => 1 ≤ issueIndex && issueIndex ≤ 2

/-- Source: Lei 2/1999 [corpo] art. 34 n.º 3 (vigor 1900-01-01). If the periodical ceased, insertion in a widely
circulated local periodical at the expense of those responsible. -/
def insertElsewhere (ceased : Bool) : Bool := ceased

/-! ## Article 35 -/

/-- Coima bands of art. 35 n.º 1. -/
inductive Band where
  | a | b | c | d
  deriving DecidableEq, Repr

/-- Source: Lei 2/1999 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Coima bands in escudos: a) 100 000-500 000,
b) 200 000-1 000 000, c) 500 000-1 000 000, d) 500 000-3 000 000. -/
def bandFrame : Band → Int × Int
  | .a => (100000, 500000)
  | .b => (200000, 1000000)
  | .c => (500000, 1000000)
  | .d => (500000, 3000000)

/-- Source: Lei 2/1999 [corpo] art. 35 n.º 2 (vigor 1900-01-01). Halved for natural persons; n.º 7: halved for
negligence (cumulative). -/
def coimaFrame (band : Band) (naturalPerson negligent : Bool) : Int × Int :=
  let (lo, hi) := bandFrame band
  let k : Int := (if naturalPerson then 2 else 1) * (if negligent then 2 else 1)
  (lo / k, hi / k)

/-- Infringements mapped to bands. -/
inductive Infringement where
  | art15n2or3 | art16 | art18n2 | art19n2or3 | art26n1
  | art26n2to6 | art28n2 | missingFrontPageRequirements
  | art17
  | replyUnsatisfiedOrRefused | art27n4 | art34
  deriving DecidableEq, Repr

/-- Source: Lei 2/1999 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Band of each infringement. -/
def bandOf : Infringement → Band
  | .art15n2or3 | .art16 | .art18n2 | .art19n2or3 | .art26n1 => .a
  | .art26n2to6 | .art28n2 | .missingFrontPageRequirements => .b
  | .art17 => .c
  | .replyUnsatisfiedOrRefused | .art27n4 | .art34 => .d

/-- Source: Lei 2/1999 [corpo] art. 35 n.º 4 (vigor 1900-01-01). The owner answers; n.º 5: for missing front-page
requirements with no identifiable owner, whoever wrote, printed or distributed. -/
def answersOwner (i : Infringement) (ownerKnown : Bool) : Bool :=
  ownerKnown || i != .missingFrontPageRequirements

theorem negligent_natural_quarter (bd : Band) :
    coimaFrame bd true true = ((bandFrame bd).1 / 4, (bandFrame bd).2 / 4) ∧
    4 * (coimaFrame bd true true).1 = (bandFrame bd).1 ∧ 4 * (coimaFrame bd true true).2 = (bandFrame bd).2 := by
  cases bd <;> decide

theorem bands_c_b_same_max : (bandFrame .c).2 = (bandFrame .b).2 ∧ (bandFrame .b).1 < (bandFrame .c).1 := by decide

/-! ## Article 36 -/

/-- Source: Lei 2/1999 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Coimas for arts. 5 n.º 2, 15 and 18 n.º 2 are applied
by the ICS; all others by the AACS. -/
def appliedByICS (aboutArt5n2 aboutArt15 aboutArt18n2 : Bool) : Bool := aboutArt5n2 || aboutArt15 || aboutArt18n2

/-- Source: Lei 2/1999 [corpo] art. 36 n.º 3 (vigor 1900-01-01). ICS coima revenue: 40 % to the ICS, the rest (60 %) to
the State. -/
def icsShare (x : Cents) : Cents := x * 40 / 100

/-- Source: Lei 2/1999 [corpo] art. 36 n.º 3 (vigor 1900-01-01). The State's 60 %, as the remainder. -/
def stateShare (x : Cents) : Cents := x - icsShare x

theorem revenue_split_complete (x : Cents) : icsShare x + stateShare x = x := by
  have h : ∀ a b : Int, a + (b - a) = b := fun a b => by omega
  exact h _ _

/-! ## Article 39 -/

/-- Outcomes of the director's response to the notification. -/
inductive DirectorAnswer where
  | silent | truthful | falseOrUnknownClaimed
  deriving DecidableEq, Repr

/-- Liability of the notified director. -/
inductive Liability39 where
  | none | qualifiedDisobedience | art360n1Penalties
  deriving DecidableEq, Repr

/-- Source: Lei 2/1999 [corpo] art. 39 n.º 1 (vigor 1900-01-01). The director must name the author within five days;
n.º 2: silence is qualified disobedience, a false answer incurs CP art. 360 n.º 1 penalties. -/
def liability39 (a : DirectorAnswer) (days : Nat) : Liability39 :=
  match a with
  | .silent => .qualifiedDisobedience
  | .falseOrUnknownClaimed => .art360n1Penalties
  | .truthful => if days ≤ 5 then .none else .qualifiedDisobedience  -- a late answer read as silence

end Law.Acts.Lei_2_1999.P007
