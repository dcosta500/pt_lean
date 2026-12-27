import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# DL 63/1985 (Código do Direito de Autor e dos Direitos Conexos): terms, contracts, droit de suite, publishing

## Articles formalized
5 (title of periodicals), 26-A (orphan works: definition and place of search), 31, 32, 33, 34, 36 (terms of protection),
38 (public domain), 39 (publisher's 25-year right), 43 (partial transfer: form, scope, presumed duration, 7-year lapse),
44-C (additional remuneration), 44-E (revocation for non-exploitation), 48 (future works), 51 (escheated inheritance),
54 (droit de suite), 59 (modifications), 61 (moral rights on distraint), 65 (country of origin), 70 (posthumous works),
74-C n.º 2 (advance publicity of out-of-commerce licences), 86, 90, 91, 94 (publishing contract).

## Modelling choices and readings
* Dates are `Law.Date`; `addYears` keeps month and day (29 February is not adjusted, we only compare), `addMonths`
  clamps the day to the length of the target month.
* Terms: "caduca 70 anos após" an event `e` is modelled as a *lapse date* `⟨e.y+71, 1, 1⟩`: the 70 years end on the
  anniversary in year `e.y+70` and art. 31 n.º 2 postpones the lapse to 1 January of the next year. We apply the
  1 January rule of art. 31 n.º 2 to every 70-year term of arts. 31-36 (the text puts it in the general rule). A work is
  protected on `t` iff `t < lapse date`. Option results: `none` means "no lapse date yet" (the creator is still alive or
  unknown) or, for `collectiveLapse`, "this rule does not apply".
* Art. 33 n.º 2: identity "sem dúvidas" and revelation inside the 70 years are Boolean/date inputs.
* Art. 38 n.º 2: public domain after 70 years from creation unless lawfully published within them (deadline day inclusive).
* "Within N years/months" deadlines (art. 44-C n.º 4, 70 n.º 3, 90) include the anniversary day. The
  "decorridos N" periods (art. 5, 43 n.º 5, 44-E, 51 n.º 2) last until the end of that day (Código
  Civil, art. 279 c)): they have elapsed when `anniversary < now`.
* Art. 54 n.º 9: the three years to claim the information end passed from a Sunday or holiday
  (Código Civil arts. 279 e) and 296). The other reading: a prescription is a duration, and its end
  does not pass. As the claim may go to court (n.º 8), another moves it also in the judicial
  holidays.
* Art. 26-A n.º 1: a work is orphan iff no holder is both identified and located (a mixed set of unidentified and
  identified-but-unlocated holders is read as orphan). n.º 2 (non-exhaustive list of covered works), n.º 4 (non-exhaustive
  list of sources), n.os 3, 7-10 (duties of the institutions) are not modelled.
* Art. 54: the table is read as marginal tranches of the price (`participação sobre o preço ... compreendido entre`);
  the 3 000 € bottom is the start of the first tranche (reading A1). Reading A2 (first tranche from 0 once the price reaches
  3 000 €) and reading B (one rate for the whole price according to its bracket) are also defined to show how they
  differ. One-cent gaps in the statute's brackets (50 000,01 etc.) are ignored. Rounding down to cents is ours.
* Art. 65 n.º 3: "dentro de 30 dias a contar da primeira publicação, incluindo esta" is read as the first day being day 1,
  so a second publication is simultaneous iff it is at most 29 days after the first.
* Art. 74-C n.º 2: "nos seis meses anteriores ao início" is read literally as publication inside the six-month window
  before the start (reading W); the reading "at least six months before" (reading L) is also
  defined. In both the months are counted back from the start (`Law.Prazos.mesesAntes`).
* Art. 94 n.º 5: the "5 %" threshold is `5 * price / 100` rounded down; justification by new circumstances gives no rule.
* Art. 48 n.º 2: proportional reduction is `remuneration * 10 / term`, rounded down.
* Judgment facts (force majeure, justified retention of proofs, weighty moral reasons, "desproporcionadamente baixa",
  "significantly higher", reasonably remediable circumstances) are Boolean inputs.

## Findings
None.

## Left out
Art. 26-A n.os 2-4, 7-10; art. 31-39 beyond the terms; art. 43 n.º 3 consequences; art. 44-C n.º 3 (factors);
art. 44-E n.º 7 beyond the dispensation of insignificant contributors (the reference to art. 17 is not modelled);
art. 51 n.º 1 (reference to the Código de Processo Civil); art. 54 n.os 2, 8, 9 (definition, information claim);
art. 59 n.º 2 purpose test; art. 70 n.os 1-2; art. 74-C n.os 1 and 3; art. 86 n.os 1, 7; art. 90 n.º 4 beyond Booleans.
-/

namespace Law.Acts.DL_63_1985.P001

open Law
open Law.Prazos (mesesAntes passaFim)

/-! ## Date helpers -/

/-- Same day and month, `n` years later. -/
def addYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-- `n` calendar months later; the day is clamped to the length of the target month. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let total := d.y * 12 + (d.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- The earlier of two dates. -/
def minDate (a b : Date) : Date := if a.key ≤ b.key then a else b

/-- The later of two dates. -/
def laterDate (a b : Date) : Date :=
  if a.y < b.y ∨ (a.y = b.y ∧ (a.m < b.m ∨ (a.m = b.m ∧ a.d ≤ b.d))) then b else a

/-- Latest of a non-empty list, folding from a seed. -/
def latestAux : Date → List Date → Date
  | a, [] => a
  | a, d :: ds => latestAux (laterDate a d) ds

/-- Latest date of a list (`none` for the empty list). -/
def latest : List Date → Option Date
  | [] => none
  | d :: ds => some (latestAux d ds)

theorem latestAux_ge (ds : List Date) : ∀ a : Date,
    a.y ≤ (latestAux a ds).y ∧ ∀ d ∈ ds, d.y ≤ (latestAux a ds).y := by
  induction ds with
  | nil => intro a; simp [latestAux]
  | cons x xs ih =>
    intro a
    have h := ih (laterDate a x)
    have h1 : a.y ≤ (laterDate a x).y := by unfold laterDate; split <;> omega
    have h2 : x.y ≤ (laterDate a x).y := by unfold laterDate; split <;> omega
    refine ⟨by simp only [latestAux]; omega, ?_⟩
    intro d hd
    simp only [latestAux]
    rcases List.mem_cons.mp hd with rfl | hd
    · omega
    · exact h.2 d hd

/-! ## Art. 5 -/

/-- Source: DL 63/1985 [anexo] art. 5 n.º 1 (vigor 1900-01-01). A periodical's title is protected while publication is
regular and the title is registered with the competent registry. -/
def titleProtected (registered publishedRegularly : Bool) : Bool := registered && publishedRegularly

/-- Source: DL 63/1985 [anexo] art. 5 n.º 2 (vigor 1900-01-01). A similar publication may use the
title only 1 year after the (announced) extinction of the right to publish, or 3 years after the
interruption of publication.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def titleReusable (now : Date) (extinctionAnnounced interruption : Option Date) : Bool :=
  (match extinctionAnnounced with
    | some e => (addYears e 1).key < now.key
    | none => false) ||
  (match interruption with
    | some i => (addYears i 3).key < now.key
    | none => false)

/-- One year after an extinction on 10 March 2024, the title can be used from 11 March 2025. -/
example :
    titleReusable ⟨2025, 3, 10⟩ (some ⟨2024, 3, 10⟩) none = false ∧
    titleReusable ⟨2025, 3, 11⟩ (some ⟨2024, 3, 10⟩) none = true := by
  decide

/-! ## Art. 26-A -/

/-- A rights holder of a work, with the two facts art. 26-A n.º 1 looks at. -/
structure Holder where
  identified : Bool
  located : Bool

/-- Source: DL 63/1985 [anexo] art. 26-A n.º 1 (vigor 2023-07-04). A work is orphan when no holder is identified or, if
identified, none has been located (read: no holder is both identified and located). -/
def isOrphan (holders : List Holder) : Bool := !holders.any (fun h => h.identified && h.located)

/-- Where the diligent search must be carried out. -/
inductive SearchPlace
  | portugal
  /-- the Member State of the producer's seat or habitual residence -/
  | producerState
  /-- not determined by art. 26-A -/
  | unspecified
  deriving DecidableEq, Repr

/-- Source: DL 63/1985 [anexo] art. 26-A n.º 5 (vigor 2023-07-04). For a work first published in Portugal the search is in
Portugal, except for film/audiovisual works and phonograms produced by producers seated or resident in an EU Member State,
where it is in that State. -/
def searchPlaceFirstPublishedInPortugal (filmOrPhonogram producerInEUState : Bool) : SearchPlace :=
  if filmOrPhonogram && producerInEUState then .producerState else .portugal

/-- Source: DL 63/1985 [anexo] art. 26-A n.º 6 (vigor 2023-07-04). Unpublished works made available with the holders'
consent: the search is in Portugal when the entity that made the work available is established in Portugal. -/
def searchPlaceMadeAvailable (entityEstablishedInPortugal : Bool) : SearchPlace :=
  if entityEstablishedInPortugal then .portugal else .unspecified

/-- Source: DL 63/1985 [anexo] art. 26-A n.º 3 (vigor 2023-07-04). Orphan status and use are conditioned on a prior,
registered, diligent and good-faith search. -/
def orphanStatusAllowed (holders : List Holder) (diligentSearchDoneAndRegistered : Bool) : Bool :=
  isOrphan holders && diligentSearchDoneAndRegistered

/-! ## Arts. 31-39: terms of protection -/

/-- First day on which a 70-year term running from `event` has lapsed: 1 January of the year after the anniversary
(art. 31 n.º 2). -/
def lapseDate (event : Date) : Date := ⟨event.y + 71, 1, 1⟩

/-- A work is still protected on `t` when its lapse date is after `t`. -/
def protectedOn (lapse t : Date) : Bool := t.key < lapse.key

/-- Source: DL 63/1985 [anexo] art. 31 n.º 1 (vigor 2023-07-04). General rule: copyright lapses 70 years after the
creator's death, also for works published posthumously; combined with n.º 2, on 1 January of the following year. -/
def generalLapse (creatorDeath : Date) : Date := lapseDate creatorDeath

/-- Source: DL 63/1985 [anexo] art. 31 n.º 2 (vigor 2023-07-04). Lapse operates only from 1 January of the year after the
end of the 70 years; `true` when `t` is after the anniversary but the right has not yet lapsed. -/
def inGracePeriod (event t : Date) : Bool :=
  (addYears event 70).key < t.key && protectedOn (lapseDate event) t

/-- Latest death if every person is dead (`none` when someone is still alive or the list is empty). -/
def lastToDie (deaths : List (Option Date)) : Option Date :=
  let ds := deaths.filterMap id
  if ds.length = deaths.length then latest ds else none

/-- Source: DL 63/1985 [anexo] art. 32 n.º 1 (vigor 1997-11-02). Work of collaboration: lapses 70 years after the death of
the last collaborator to die. -/
def collaborationLapse (collaboratorDeaths : List (Option Date)) : Option Date :=
  (lastToDie collaboratorDeaths).map lapseDate

/-- Source: DL 63/1985 [anexo] art. 32 n.º 2 (vigor 1997-11-02). Collective work or work originally attributed to a legal
person: 70 years after first lawful publication, unless the natural-person creators are identified in the versions made
public (then this rule does not apply: `none`). -/
def collectiveLapse (firstLawfulPublication : Date) (creatorsIdentified : Bool) : Option Date :=
  if creatorsIdentified then none else some (lapseDate firstLawfulPublication)

/-- Source: DL 63/1985 [anexo] art. 32 n.º 3 (vigor 1997-11-02). Individual contributions to a collective work that can be
separated last as provided in art. 31, i.e. from the contributor's own death. -/
def contributionLapse (contributorDeath : Date) : Date := generalLapse contributorDeath

/-- Source: DL 63/1985 [anexo] art. 33 n.º 1 (vigor 1997-11-02). Anonymous work or work published without identification of
the author: 70 years after publication. -/
def anonymousLapse (publication : Date) : Date := lapseDate publication

/-- Source: DL 63/1985 [anexo] art. 33 n.º 2 (vigor 1997-11-02). If the name used leaves no doubt about the author, or the
author reveals himself within the 70 years, the term is that of a work published under the author's own name (from death;
`none` while he is alive). Otherwise art. 33 n.º 1. -/
def pseudonymLapse (publication : Date) (identityClear : Bool) (revealedOn : Option Date)
    (authorDeath : Option Date) : Option Date :=
  let revealedInTime := match revealedOn with
    | some r => r.key ≤ (addYears publication 70).key
    | none => false
  if identityClear || revealedInTime then authorDeath.map generalLapse else some (anonymousLapse publication)

/-- Source: DL 63/1985 [anexo] art. 34 (vigor 1997-11-02). Cinematographic or audiovisual work: 70 years after the death of
the last survivor among the director, author of the script or adaptation, author of the dialogues and composer of the
music created for the work (`none` for a person who is still alive). -/
def audiovisualLapse (principalAuthorsDeaths : List (Option Date)) : Option Date :=
  (lastToDie principalAuthorsDeaths).map lapseDate

/-- Source: DL 63/1985 [anexo] art. 36 n.º 1 (vigor 1997-11-02). Computer program: the creator's right ends 70 years after
his death; n.º 2: if the right originally belongs to someone else, 70 years after first lawful publication. -/
def softwareLapse (rightOriginallyWithCreator : Bool) (creatorDeath firstLawfulPublication : Option Date) :
    Option Date :=
  if rightOriginallyWithCreator then creatorDeath.map lapseDate else firstLawfulPublication.map lapseDate

/-- Source: DL 63/1985 [anexo] art. 38 n.º 1 (vigor 1997-11-02). A work falls into the public domain when the protection
terms have elapsed. -/
def inPublicDomainByLapse (lapse : Option Date) (t : Date) : Bool :=
  match lapse with
  | some l => !protectedOn l t
  | none => false

/-- Source: DL 63/1985 [anexo] art. 38 n.º 2 (vigor 1997-11-02). Also public domain: a work not lawfully published within
70 years of its creation, when the term is not computed from the author's death. -/
def inPublicDomainUnpublished (termFromDeath : Bool) (creation : Date) (lawfulPublication : Option Date) (t : Date) :
    Bool :=
  let deadline := addYears creation 70
  let publishedInTime := match lawfulPublication with
    | some p => p.key ≤ deadline.key
    | none => false
  !termFromDeath && !publishedInTime && deadline.key < t.key

/-- Source: DL 63/1985 [anexo] art. 39 n.º 1 (vigor 1997-11-02). Whoever lawfully publishes an
unpublished work after the copyright has lapsed is protected for 25 years from publication
(equivalent to the author's economic rights).
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01): the 25th anniversary is still
protected. -/
def publisherProtectedUnpublished (copyrightLapsed : Bool) (publication t : Date) : Bool :=
  copyrightLapsed && publication.key ≤ t.key && t.key ≤ (addYears publication 25).key

/-- Source: DL 63/1985 [anexo] art. 39 n.º 2 (vigor 1997-11-02). Critical and scientific publications of public-domain works
are protected for 25 years from first lawful publication.
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01): the 25th anniversary is still
protected. -/
def criticalEditionProtected (workInPublicDomain : Bool) (firstLawfulPublication t : Date) : Bool :=
  workInPublicDomain && firstLawfulPublication.key ≤ t.key &&
    t.key ≤ (addYears firstLawfulPublication 25).key

/-- Published on 10 May 2001: protected on 10 May 2026 and no longer on the 11th. -/
example :
    publisherProtectedUnpublished true ⟨2001, 5, 10⟩ ⟨2026, 5, 10⟩ = true ∧
    publisherProtectedUnpublished true ⟨2001, 5, 10⟩ ⟨2026, 5, 11⟩ = false ∧
    criticalEditionProtected true ⟨2001, 5, 10⟩ ⟨2026, 5, 10⟩ = true ∧
    criticalEditionProtected true ⟨2001, 5, 10⟩ ⟨2026, 5, 11⟩ = false := by
  decide

/-- The 70-year anniversary precedes the lapse date, which is less than a year after it. -/
theorem lapse_after_anniversary (e : Date) (hm : e.m ≤ 12) (hd : e.d ≤ 31) (hm1 : 1 ≤ e.m) (hd1 : 1 ≤ e.d) :
    (addYears e 70).key < (lapseDate e).key ∧ (lapseDate e).key ≤ (addYears e 71).key := by
  unfold addYears lapseDate Date.key
  constructor <;> simp <;> omega

/-- In a work of collaboration the last-dying collaborator controls: the lapse date is never earlier than that obtained
from any single collaborator's death. -/
theorem collaboration_lapse_ge (ds : List Date) (d : Date) (hd : d ∈ ds) :
    ∃ m, latest ds = some m ∧ (lapseDate d).key ≤ (lapseDate m).key := by
  cases ds with
  | nil => simp at hd
  | cons x xs =>
    refine ⟨latestAux x xs, rfl, ?_⟩
    have h := latestAux_ge xs x
    unfold lapseDate Date.key
    simp only
    rcases List.mem_cons.mp hd with rfl | hd
    · have := h.1; omega
    · have := h.2 d hd; omega

/-- A work only ever protected by the 70-year-from-publication rules is protected for at most about 141 years from
creation: 70 years from creation to a lawful publication (art. 38 n.º 2) plus 70 years (+ up to a year) after it. -/
theorem publication_term_bound (c p : Date) (hm : c.m ≤ 12) (hd : c.d ≤ 31)
    (hp : p.key ≤ (addYears c 70).key) :
    (lapseDate p).y ≤ c.y + 141 := by
  unfold addYears Date.key at hp
  unfold lapseDate
  simp at hp ⊢
  omega

/-! ## Art. 43 -/

/-- Source: DL 63/1985 [anexo] art. 43 n.º 1 (vigor 1900-01-01). A partial transfer or encumbrance covers only the modes of
use designated in the act. -/
def coversMode {α : Type} [DecidableEq α] (designated : List α) (mode : α) : Bool := designated.contains mode

/-- Source: DL 63/1985 [anexo] art. 43 n.º 2 (vigor 1900-01-01). A contract of partial transfer or encumbrance must be a
written document with notarially recognised signatures, otherwise it is null. -/
def partialTransferValid (written signaturesNotarised : Bool) : Bool := written && signaturesNotarised

/-- Source: DL 63/1985 [anexo] art. 43 n.º 3 (vigor 1900-01-01). The instrument must state the faculties disposed of, the
conditions of exercise (time and place) and, if for consideration, the price. -/
def instrumentContentComplete (statesFaculties statesConditions statesPrice onerous : Bool) : Bool :=
  statesFaculties && statesConditions && (!onerous || statesPrice)

/-- Source: DL 63/1985 [anexo] art. 43 n.º 4 (vigor 1900-01-01). A temporary transfer with no stated duration is presumed to
last at most 25 years, or 10 years for photographic work or applied art. -/
def presumedMaxYears (photographicOrAppliedArt : Bool) : Nat := if photographicOrAppliedArt then 10 else 25

/-- Source: DL 63/1985 [anexo] art. 43 n.º 5 (vigor 1900-01-01). The exclusive lapses if, after 7 years, the work has not
been used.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def exclusiveLapsed (granted now : Date) (workUsed : Bool) : Bool :=
  (addYears granted 7).key < now.key && !workUsed

/-- The seven years of an exclusive granted on 10 March 2018 end on 10 March 2025. -/
example :
    exclusiveLapsed ⟨2018, 3, 10⟩ ⟨2025, 3, 10⟩ false = false ∧
    exclusiveLapsed ⟨2018, 3, 10⟩ ⟨2025, 3, 11⟩ false = true := by
  decide

/-! ## Art. 44-C -/

/-- Source: DL 63/1985 [anexo] art. 44-C n.os 1, 2, 5 (vigor 2023-07-04). Authors and performers may claim additional
remuneration when the agreed one is disproportionately low relative to all later relevant revenue and that revenue is
significantly higher than foreseeable at signing; not if a collective agreement has a comparable mechanism (n.º 2) nor for
collective licences through collective management bodies (n.º 5). -/
def additionalRemunerationRight (disproportionatelyLow significantlyHigher comparableCollectiveAgreement
    collectiveManagementLicence : Bool) : Bool :=
  disproportionatelyLow && significantlyHigher && !comparableCollectiveAgreement && !collectiveManagementLicence

/-- Source: DL 63/1985 [anexo] art. 44-C n.º 4 (vigor 2023-07-04). The right lapses if not exercised within two years from
knowledge of the circumstances; `true` when `exercisedOn` is within them. -/
def additionalRemunerationTimely (knowledge exercisedOn : Date) : Bool :=
  knowledge.key ≤ exercisedOn.key && exercisedOn.key ≤ (addYears knowledge 2).key

/-! ## Art. 44-E -/

/-- Source: DL 63/1985 [anexo] art. 44-E n.os 2 and 3 (vigor 2023-07-04). Last day of the waiting
period, after which the right may be exercised: five years after the contract or one third of its
initial duration (in days), whichever occurs first; for future works the base is the completion of
the work or the fixing of the performance. -/
def waitingPeriodEnd (base : Date) (initialDurationDays : Option Nat) : Date :=
  match initialDurationDays with
  | none => addYears base 5
  | some dd => minDate (addYears base 5) (base.addDays (dd / 3))

/-- Facts for art. 44-E. -/
structure Revocation where
  exclusive : Bool
  nonExploitation : Bool
  videographicOrCinematographic : Bool
  /-- n.º 8: non-exploitation not attributable to the counterparty -/
  notAttributableToCounterparty : Bool
  /-- n.º 8: objective impediment beyond the counterparty's control -/
  objectiveImpediment : Bool
  /-- n.º 8: circumstances the author could reasonably be expected to remedy -/
  authorCouldRemedy : Bool
  notifiedInWritingWithReceipt : Bool
  noticeDate : Date
  deadlineGiven : Date

/-- Source: DL 63/1985 [anexo] art. 44-E n.os 1, 4, 8 (vigor 2023-07-04). The revocation mechanism applies to exclusive
licences/transfers in case of non-exploitation, not to videographic/cinematographic works (save art. 136), and not when the
non-exploitation is not the counterparty's fault, results from an objective impediment, or is essentially caused by
circumstances the author could remedy. -/
def revocationMechanismApplies (r : Revocation) : Bool :=
  r.exclusive && r.nonExploitation && !r.videographicOrCinematographic &&
    !((r.notAttributableToCounterparty || r.objectiveImpediment) || r.authorCouldRemedy)

/-- Source: DL 63/1985 [anexo] art. 44-E n.os 5 and 6 (vigor 2023-07-04). The author must notify the counterparty in
writing with proof of receipt, giving at least six months to exploit; after that deadline, if non-exploitation persists, he may
revoke or end the exclusivity. Also requires the n.º 2 waiting period to be over.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def mayRevokeNow (r : Revocation) (base : Date) (initialDurationDays : Option Nat) (now : Date)
    (stillNotExploited : Bool) : Bool :=
  revocationMechanismApplies r && (waitingPeriodEnd base initialDurationDays).key < now.key &&
    r.notifiedInWritingWithReceipt && (addMonths r.noticeDate 6).key ≤ r.deadlineGiven.key &&
    r.deadlineGiven.key < now.key && stillNotExploited

/-- Contract of 10 March 2015, notice of 1 June 2019 with a deadline of 1 December 2019: the five
years last until 10 March 2020, and the author may revoke from the 11th. -/
example :
    let aviso : Revocation :=
      ⟨true, true, false, false, false, false, true, ⟨2019, 6, 1⟩, ⟨2019, 12, 1⟩⟩
    mayRevokeNow aviso ⟨2015, 3, 10⟩ none ⟨2020, 3, 10⟩ true = false ∧
    mayRevokeNow aviso ⟨2015, 3, 10⟩ none ⟨2020, 3, 11⟩ true = true := by
  decide

/-- Source: DL 63/1985 [anexo] art. 44-E n.º 7 (vigor 2023-07-04). In works with several authors the consent of authors whose
contribution is not significant is dispensed. -/
def consentRequiredFromAuthor (contributionSignificant : Bool) : Bool := contributionSignificant

/-- Source: DL 63/1985 [anexo] art. 44-E n.º 10 (vigor 2023-07-04). Revocation cannot be set against a third party who validly
acquired rights earlier, unless the non-exploitation is attributable to that third party. -/
def revocationOpposableToThirdParty (priorValidAcquirer nonExploitationAttributableToThird : Bool) : Bool :=
  !priorValidAcquirer || nonExploitationAttributableToThird

theorem waiting_period_le_five_years (base : Date) (dd : Option Nat) :
    (waitingPeriodEnd base dd).key ≤ (addYears base 5).key := by
  unfold waitingPeriodEnd
  cases dd with
  | none => simp
  | some n => simp only [minDate]; split <;> omega

/-! ## Art. 48 -/

/-- Source: DL 63/1985 [anexo] art. 48 n.os 1, 3 (vigor 1900-01-01). A contract on future works is null without a limited
term; otherwise it covers only works produced within at most 10 years (`none`: null). -/
def futureWorksYearsCovered (termYears : Option Nat) : Option Nat := termYears.map (min 10)

/-- Source: DL 63/1985 [anexo] art. 48 n.º 2 (vigor 1900-01-01). A contract covering a longer period is reduced to 10 years and
the stipulated remuneration reduced proportionally. -/
def futureWorksRemuneration (termYears : Nat) (remuneration : Int) : Int :=
  if termYears ≤ 10 then remuneration else remuneration * 10 / termYears

theorem future_remuneration_le (t : Nat) (r : Int) (hr : 0 ≤ r) : futureWorksRemuneration t r ≤ r := by
  unfold futureWorksRemuneration
  split
  · exact Int.le_refl _
  · rename_i h
    have h10 : (10 : Int) < (t : Int) := by omega
    have ht : (0 : Int) < (t : Int) := by omega
    apply Int.ediv_le_of_le_mul ht
    have := Int.mul_le_mul_of_nonneg_left (Int.le_of_lt h10) hr
    omega

/-! ## Art. 51 -/

/-- Source: DL 63/1985 [anexo] art. 51 n.º 2 (vigor 1900-01-01). If 10 years pass from the vacancy of the inheritance without
the State using or authorising use of the work, it falls into the public domain.

Source: DL 47344/1966 [anexo] arts. 279 c) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day. -/
def escheatedWorkPublicDomain (vacancy now : Date) (stateUsedOrAuthorised : Bool) : Bool :=
  (addYears vacancy 10).key < now.key && !stateUsedOrAuthorised

/-- The ten years from a vacancy on 10 March 2015 end on 10 March 2025. -/
example :
    escheatedWorkPublicDomain ⟨2015, 3, 10⟩ ⟨2025, 3, 10⟩ false = false ∧
    escheatedWorkPublicDomain ⟨2015, 3, 10⟩ ⟨2025, 3, 11⟩ false = true := by
  decide

/-- Source: DL 63/1985 [anexo] art. 51 n.º 3 (vigor 1900-01-01). If a collaborator's inheritance goes to the State, the
copyright on the work as a whole belongs only to the remaining collaborators. -/
def remainingHolders {α : Type} (collaborators : List α) (heirIsState : α → Bool) : List α :=
  collaborators.filter (fun c => !heirIsState c)

/-! ## Art. 54: droit de suite -/

/-- Facts for the right of participation. -/
structure ResaleRight where
  originalArt : Bool
  architectureOrAppliedArt : Bool
  /-- sale made through a professional, stable art-market agent -/
  throughMarketProfessional : Bool
  /-- sale after the author's initial alienation -/
  afterInitialAlienation : Bool
  /-- n.º 6: for a non-profit museum open to the public -/
  forMuseum : Bool
  /-- n.º 11: author is a national of a non-EU country -/
  nonCommunityNational : Bool
  reciprocity : Bool

/-- Source: DL 63/1985 [anexo] art. 54 n.os 1, 6, 11 (vigor 1900-01-01). The author of an original work (not architecture or
applied art) is entitled to a share of the tax-free price of a resale through a professional art-market agent after his initial
alienation; not for sales to a non-profit public museum; non-EU nationals only under reciprocity. -/
def resaleRightApplies (r : ResaleRight) : Bool :=
  r.originalArt && !r.architectureOrAppliedArt && r.throughMarketProfessional && r.afterInitialAlienation &&
    !r.forMuseum && (!r.nonCommunityNational || r.reciprocity)

/-- Portion of price `p` between `lo` and `hi` (cents) times `rate` (milli-percent). -/
def tranche (p lo hi : Int) (rate : Rate) : Int := (max 0 (min p hi - lo)) * rate

/-- Un-rounded share (units of 10⁻⁵ cent) of a tax-free price in cents, marginal tranches, reading A1. -/
def shareScaled (p : Int) : Int :=
  tranche p 300000 5000000 4000 + tranche p 5000000 20000000 3000 + tranche p 20000000 35000000 1000 +
  tranche p 35000000 50000000 500 + (max 0 (p - 50000000)) * 250

/-- Source: DL 63/1985 [anexo] art. 54 n.º 5 (vigor 1900-01-01). The total share per transaction cannot exceed 12 500 €. -/
def shareCap : Int := 1250000

/-- Source: DL 63/1985 [anexo] art. 54 n.º 4 (vigor 1900-01-01). Share of the price, in cents: 4 % of the part from 3 000 € to
50 000 €, 3 % of the part to 200 000 €, 1 % to 350 000 €, 0,5 % to 500 000 €, 0,25 % above; capped at 12 500 € (n.º 5). Reading
A1, rounded down to cents. -/
def resaleShare (p : Int) : Int := min (shareScaled p / 100000) shareCap

/-- Reading A2 of n.º 4 (a): once the price reaches 3 000 €, 4 % applies to the whole of the first 50 000 €. -/
def shareScaledA2 (p : Int) : Int :=
  (if 300000 ≤ p then min p 5000000 * 4000 else 0) + tranche p 5000000 20000000 3000 +
  tranche p 20000000 35000000 1000 + tranche p 35000000 50000000 500 + (max 0 (p - 50000000)) * 250

/-- Reading B of n.º 4: the rate of the bracket in which the price falls applies to the whole price (milli-percent). -/
def bracketRate (p : Int) : Rate :=
  if p < 300000 then 0
  else if p ≤ 5000000 then 4000
  else if p ≤ 20000000 then 3000
  else if p ≤ 35000000 then 1000
  else if p ≤ 50000000 then 500
  else 250

/-- Reading B share in cents (rounded down), capped. -/
def bracketShare (p : Int) : Int := min (p * bracketRate p / 100000) shareCap

/-- Who pays the share. -/
inductive ResalePayer
  | seller
  | marketAgent
  deriving DecidableEq, Repr

/-- Source: DL 63/1985 [anexo] art. 54 n.º 7 (vigor 1900-01-01). The seller is liable for payment and, subsidiarily, the
market agent through whom the sale took place. -/
def resalePayers : List ResalePayer := [.seller, .marketAgent]

/-- Source: DL 63/1985 [anexo] art. 54 n.os 3, 9, 10 (vigor 1900-01-01). The right is inalienable
and unwaivable; the claim for information prescribes 3 years after knowledge of each transaction;
heirs may exercise the right until the copyright lapses.

Source: DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). The period lasts until
24:00 of the corresponding day, passed from a Sunday or holiday. -/
def informationClaimPrescribed (knowledge now : Date) : Bool :=
  (passaFim (Law.Prazos.addMonths knowledge 36)).key < now.key

/-- With knowledge on 10 March 2022, the last day is 10 March 2025. -/
example :
    informationClaimPrescribed ⟨2022, 3, 10⟩ ⟨2025, 3, 10⟩ = false ∧
    informationClaimPrescribed ⟨2022, 3, 10⟩ ⟨2025, 3, 11⟩ = true := by
  decide +kernel

/-- With knowledge on 8 March 2023 the three years end on a Sunday: Monday is still in time. -/
example :
    informationClaimPrescribed ⟨2023, 3, 8⟩ ⟨2026, 3, 9⟩ = false ∧
    informationClaimPrescribed ⟨2023, 3, 8⟩ ⟨2026, 3, 10⟩ = true := by
  decide +kernel

/-- The share never exceeds 12 500 €. -/
theorem resaleShare_le_cap (p : Int) : resaleShare p ≤ shareCap := by
  unfold resaleShare shareCap; omega

/-- No share is due up to a price of 3 000 €. -/
theorem resaleShare_zero_low (p : Int) (h : p ≤ 300000) : resaleShare p = 0 := by
  unfold resaleShare shareScaled tranche shareCap; omega

/-- The share is non-decreasing in the price (reading A1). -/
theorem resaleShare_mono (p q : Int) (h : p ≤ q) : resaleShare p ≤ resaleShare q := by
  unfold resaleShare shareScaled tranche shareCap; omega

/-- The cap of n.º 5 binds exactly from a price of 2 048 000 € (reading A1). -/
theorem cap_binds_iff (p : Int) : resaleShare p = shareCap ↔ 204800000 ≤ p := by
  unfold resaleShare shareScaled tranche shareCap; omega

/-- Readings A1 and A2 differ by exactly 120 € (before rounding, 1 200 000 000 units) at every price from 3 000 €. -/
theorem readingA2_gap (p : Int) (h : 300000 ≤ p) : shareScaledA2 p = shareScaled p + 1200000000 := by
  unfold shareScaledA2 shareScaled tranche; simp only [h, if_true]; omega

/-- Reading B is not monotone: a price of 50 000 € yields 2 000 €, one cent more yields less. -/
theorem readingB_cliff : bracketShare 5000001 < bracketShare 5000000 := by decide

/-! ## Art. 59 -/

/-- Source: DL 63/1985 [anexo] art. 59 n.os 1-3 (vigor 1985-09-22). Modifications need the author's consent, even where the use is
lawful; in teaching anthologies the modifications the purpose requires are allowed unless the author objects within one month
from the registration of the registered letter (with acknowledgement of receipt) requesting consent. -/
def modificationAllowed (authorConsents teachingAnthology : Bool) (registeredLetter : Date)
    (objectionOn : Option Date) : Bool :=
  let objectedInTime := match objectionOn with
    | some o => o.key ≤ (addMonths registeredLetter 1).key
    | none => false
  authorConsents || (teachingAnthology && !objectedInTime)

/-! ## Art. 61 -/

/-- Source: DL 63/1985 [anexo] art. 61 n.os 1 and 2 (vigor 1985-09-22). Where the purchaser at a distraint sale of a published
work promotes its publication, the author keeps the right to revise proofs and the moral rights (n.º 1), but if he keeps the
proofs without justification for more than 60 days, printing may continue without his revision (n.º 2). -/
def printingMayProceedWithoutRevision (purchaserPublishes : Bool) (daysRetained : Nat) (justified : Bool) : Bool :=
  purchaserPublishes && 60 < daysRetained && !justified

/-! ## Art. 65 -/

/-- A publication of a work in one country. -/
structure Pub where
  country : String
  date : Date
  /-- duration of copyright granted by that country, in years -/
  duration : Nat
  deriving DecidableEq, Repr

/-- Earliest publication (first in the list among ties). -/
def firstPub : Pub → List Pub → Pub
  | f, [] => f
  | f, p :: ps => firstPub (if p.date.toDays < f.date.toDays then p else f) ps

/-- Publication with the shortest duration (first among ties). -/
def shortestPub : Pub → List Pub → Pub
  | f, [] => f
  | f, p :: ps => shortestPub (if p.duration < f.duration then p else f) ps

/-- How the country of origin is fixed. -/
inductive Origin
  | country (c : String)
  /-- several simultaneous publications with different durations and an applicable treaty decides -/
  | byTreaty
  deriving DecidableEq, Repr

/-- Source: DL 63/1985 [anexo] art. 65 n.º 3 (vigor 1985-09-22). Published simultaneously in several countries: published in
two or more within 30 days of the first publication, counting it. -/
def simultaneous (first p : Pub) : Bool := p.date.toDays < first.date.toDays + 30

/-- Source: DL 63/1985 [anexo] art. 65 n.os 1, 2 (vigor 1985-09-22). Country of origin is that of first publication; for
simultaneous publications granting different durations, absent an applicable treaty, the country granting the shortest
protection. -/
def countryOfOrigin (pubs : List Pub) (treatyApplies : Bool) : Option Origin :=
  match pubs with
  | [] => none
  | p :: ps =>
    let f := firstPub p ps
    let sim := pubs.filter (simultaneous f)
    if sim.any (fun q => q.duration != f.duration) then
      if treatyApplies then some Origin.byTreaty
      else match sim with
        | [] => some (Origin.country f.country)
        | s :: ss => some (Origin.country (shortestPub s ss).country)
    else some (Origin.country f.country)

/-- A publication on day 30 (counting the first as day 1) in a country with shorter protection becomes the country of origin;
on day 31 it does not. -/
theorem origin_example :
    countryOfOrigin [⟨"A", ⟨2000, 1, 1⟩, 70⟩, ⟨"B", ⟨2000, 1, 30⟩, 50⟩] false = some (Origin.country "B") ∧
    countryOfOrigin [⟨"A", ⟨2000, 1, 1⟩, 70⟩, ⟨"B", ⟨2000, 1, 31⟩, 50⟩] false = some (Origin.country "A") := by decide

/-! ## Art. 70 -/

/-- Source: DL 63/1985 [anexo] art. 70 n.º 3 (vigor 1985-09-22). If the successors have not used the unpublished work within 25
years from the author's death (barring impossibility or delay for weighty moral reasons), they can no longer oppose its
publication. -/
def successorsCanOppose (death now : Date) (used impossibleOrWeightyMoralReasons : Bool) : Bool :=
  !((addYears death 25).key < now.key && !used && !impossibleOrWeightyMoralReasons)

/-! ## Art. 74-C -/

/-- Source: DL 63/1985 [anexo] art. 74-C n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Collective management bodies and cultural heritage
institutions must publicise the licence information in the six months before the use begins
(reading W: publication inside the window). -/
def publicityInWindow (publication useStart : Date) : Bool :=
  (mesesAntes useStart 6).key ≤ publication.key && publication.key ≤ useStart.key

/-- Use from 31 August: the window opens on 28 February. -/
example :
    publicityInWindow ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ = true ∧
    publicityInWindow ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ = false := by decide

/-- Source: DL 63/1985 [anexo] art. 74-C n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. Reading L: publication at least six months before the use. -/
def publicityAtLeastSixMonths (publication useStart : Date) : Bool :=
  publication.key ≤ (mesesAntes useStart 6).key

/-- Published on 31 August for a use from 28 February: the last day was 28 August. -/
example : publicityAtLeastSixMonths ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- The two readings of art. 74-C n.º 2 agree only on the boundary day: a publication satisfying
both is made on the last day that is six months before the use. -/
theorem publicity_readings_overlap (p u : Date) (h1 : publicityInWindow p u = true)
    (h2 : publicityAtLeastSixMonths p u = true) : p.key = (mesesAntes u 6).key := by
  simp only [publicityInWindow, publicityAtLeastSixMonths, Bool.and_eq_true, decide_eq_true_eq]
    at h1 h2
  omega

/-! ## Art. 86 -/

/-- Source: DL 63/1985 [anexo] art. 86 n.º 2 (vigor 1985-09-22). If the number of editions was not fixed, the publisher may make
only one. -/
def editionsAllowed (agreed : Option Nat) : Nat := agreed.getD 1

/-- Source: DL 63/1985 [anexo] art. 86 n.º 3 (vigor 1985-09-22). If the contract does not state the number of copies, the
publisher must produce at least 2000. -/
def copiesOwed (agreed : Option Nat) : Nat := agreed.getD 2000

/-- Source: DL 63/1985 [anexo] art. 86 n.º 4 (vigor 1985-09-22). Copies missing from the agreed edition, which the publisher may
be compelled to complete (else the right holder may have them made at the publisher's expense, without prejudice to damages). -/
def shortfall (agreed : Option Nat) (produced : Nat) : Nat := copiesOwed agreed - produced

/-- Source: DL 63/1985 [anexo] art. 86 n.º 5 (vigor 1985-09-22). Excess copies, which the right holder may have judicially seized
and keep, the publisher losing their cost. -/
def excess (agreed : Option Nat) (produced : Nat) : Nat := produced - copiesOwed agreed

/-- Source: DL 63/1985 [anexo] art. 86 n.º 6 (vigor 1985-09-22). If excess copies were already sold in whole or in part, or the
right holder did not request seizure, the publisher pays damages. -/
def excessGivesDamages (agreed : Option Nat) (produced soldExcess : Nat) (seizureRequested : Bool) : Bool :=
  0 < excess agreed produced && (0 < soldExcess || !seizureRequested)

/-- A shortfall and an excess are never both positive. -/
theorem shortfall_excess_exclusive (a : Option Nat) (n : Nat) : shortfall a n = 0 ∨ excess a n = 0 := by
  unfold shortfall excess; omega

/-! ## Art. 90 -/

/-- Source: DL 63/1985 [anexo] art. 90 n.º 2 (vigor 1991-09-08). Absent a different agreement, reproduction must begin within 6
months of delivery of the original. -/
def startDeadline (delivery : Date) : Date := addMonths delivery 6

/-- Source: DL 63/1985 [anexo] art. 90 n.os 2, 3 (vigor 1991-09-08). Reproduction must be completed within 12 months of delivery;
with duly proved force majeure, within the semester following that deadline. Lack of funds or higher costs are not force majeure. -/
def completionDeadline (delivery : Date) (forceMajeureProved lackOfFundsOrCostIncrease : Bool) : Date :=
  if forceMajeureProved && !lackOfFundsOrCostIncrease then addMonths (addMonths delivery 12) 6
  else addMonths delivery 12

/-- Source: DL 63/1985 [anexo] art. 90 n.º 4 (vigor 1991-09-08). Works of great topicality or which lose interest if delayed:
immediate start and completion within a time that avoids the loss. -/
def topicalWorkCompliant (startedImmediately completedInTimeToAvoidLoss : Bool) : Bool :=
  startedImmediately && completedInTimeToAvoidLoss

/-- Source: DL 63/1985 [anexo] art. 90 n.º 1 (vigor 1991-09-08). The publisher owes the author damages if he fails the care
and diligence in reproduction and promotion. -/
def publisherOwesDamages (careAndDiligenceShown : Bool) : Bool := !careAndDiligenceShown

/-- Financial hardship never extends the completion deadline. -/
theorem lack_of_funds_no_extension (d : Date) (fm : Bool) :
    completionDeadline d fm true = addMonths d 12 := by
  simp [completionDeadline]

/-! ## Art. 91 -/

/-- Source: DL 63/1985 [anexo] art. 91 n.º 1 (vigor 1991-09-08). The publishing contract is presumed to be for consideration. -/
def presumedOnerous (statedOtherwise : Bool) : Bool := !statedOtherwise

/-- Source: DL 63/1985 [anexo] art. 91 n.º 3 (vigor 1991-09-08). Without stipulation the author receives 25 % of the cover price
of each copy sold (milli-percent). -/
def royaltyRate (stipulated : Option Rate) : Rate := stipulated.getD 25000

/-- Source: DL 63/1985 [anexo] art. 91 n.os 4 and 5 (vigor 1991-09-08). Cover price on which the royalty of one copy is
computed: price changes count, but a reduction without the author's agreement (outside art. 99) does not reduce the royalty
base: the previous price applies. -/
def royaltyBasePrice (previous current : Int) (authorAgreed art99Case : Bool) : Int :=
  if current < previous && !authorAgreed && !art99Case then previous else current

/-- Source: DL 63/1985 [anexo] art. 91 n.os 3 and 4 (vigor 1991-09-08). Royalty (units of 10⁻⁵ cent) on a list of
(base price, copies sold) at the given rate. -/
def royaltyTotal (rate : Rate) (sales : List (Int × Nat)) : Int :=
  sales.foldl (fun acc s => acc + s.1 * s.2 * rate) 0

/-- Without the author's agreement (and outside art. 99) the royalty base is the higher of the old and new price. -/
theorem base_unagreed_is_max (prev cur : Int) : royaltyBasePrice prev cur false false = max prev cur := by
  unfold royaltyBasePrice; split <;> simp_all <;> omega

/-! ## Art. 94 -/

/-- Source: DL 63/1985 [anexo] art. 94 n.º 1 (vigor 1991-09-08). In normal conditions the author must return the proofs within 20
days, and the cover project within 5 days. -/
def proofsReturnDeadline (received : Date) : Date := received.addDays 20

/-- Source: DL 63/1985 [anexo] art. 94 n.º 1 (vigor 1991-09-08). Cover project return deadline: 5 days. -/
def coverReturnDeadline (received : Date) : Date := received.addDays 5

/-- Source: DL 63/1985 [anexo] art. 94 n.º 3 (vigor 1991-09-08). Notice by registered letter with acknowledgement of receipt is a
condition for a damages claim for delay in publication. -/
def delayDamagesClaimAdmissible (notifiedByRegisteredLetter : Bool) : Bool := notifiedByRegisteredLetter

/-- Source: DL 63/1985 [anexo] art. 94 n.º 5 (vigor 1991-09-08). Cost of corrections of the text not justified by new
circumstances: absent agreement otherwise, the publisher bears it fully up to 5 % of the composition price and the author bears
what exceeds it. Returns (publisher, author); `none` when justified by new circumstances (no rule stated). -/
def textCorrectionSplit (cost compositionPrice : Int) (justifiedByNewCircumstances : Bool) : Option (Int × Int) :=
  if justifiedByNewCircumstances then none
  else
    let limit := 5 * compositionPrice / 100
    if cost ≤ limit then some (cost, 0) else some (limit, cost - limit)

/-- A party to the publishing contract. -/
inductive Party
  | publisher
  | author
  deriving DecidableEq, Repr

/-- Source: DL 63/1985 [anexo] art. 94 n.º 4 (vigor 1991-09-08). The author may make typographical corrections in galleys and
page proofs, at the publisher's cost. -/
def typographicalCorrectionBearer : Party := .publisher

theorem correction_split_sums (c p : Int) :
    ∀ s, textCorrectionSplit c p false = some s → s.1 + s.2 = c := by
  intro s h
  unfold textCorrectionSplit at h
  simp only [Bool.false_eq_true, if_false] at h
  split at h <;> (injection h with h; subst h; simp; try omega)

end Law.Acts.DL_63_1985.P001
