import Law.Common

/-!
# DLR 3/2015/A (Azores): regional cultural heritage regime, articles 5 to 50 (batch 007)

## Articles formalized
* 5: classification procedure — 60-day deadline for the proposal on opening, 8-day deadline to notify interested
  parties and the conselho de ilha, required notification channels, notification of the final decision.
* 10 n.º 3: 30-day deadline for public entities to send the description instruments after acquiring a good;
  n.º 2: private goods may be inscribed, with the right to an identity title.
* 11 n.º 2: municipalities communicate classification acts (and their opposites) within 10 days.
* 12: communication of inscriptions/eliminations to the conservatória within 10 days.
* 14: 30-day prior communication of temporary expedition; Conselho do Governo authorisation for definitive
  export/expedition; right of preference when the request is for sale.
* 17: obligatory plano de pormenor de salvaguarda within 3 years; which works need parecer + authorisation, which
  need only communication, and which the municipality may license (n.os 4 to 6).
* 24: favourable dispatch required for public works; 20-day deadline restarting on delivery of missing elements;
  extinction after more than six months of stoppage imputable to the interested party.
* 33: entulho removal within 72 hours; prohibitions of n.os 1, 3, 4 as a compliance predicate.
* 34: the two coima frames (n.º 1 split by singular/collective, n.º 2 a single frame).
* 36: who applies the coima and whose revenue it is.
* 37: substitution by the administration (n.os 3, 4) and the 20-day voluntary payment deadline (n.º 5).
* 46: the four conjuntos classified by the act itself and the non aedificandi rule of n.º 2 c).
* 47, 50: transitional 3-year deadlines counted from entry into force; entry into force 30 days after publication.

## Modelling choices and readings
* Money in cents (`Cents`). Dates use `Law.Date`; "no prazo de N dias a contar de X" is `addDays X N` and the act is
  timely when done on or before that date (continuous counting; the act says nothing about working days).
* Months and years are added on the calendar (`addMonths`, day clamped to the month's length). "Por mais de seis
  meses" is strictly after `addMonths start 6`.
* Art. 50: publication date 2015-02-04 is the Diário da República date shown in the DB header of the act. "Entra em
  vigor trinta dias após a respetiva publicação" is read as publication date + 30 days (2015-03-06). Provisions needing
  development take effect with their development diploma (`inForce`).
* Judgment calls are `Bool` inputs: "sempre que possível" (postal notification), "ponderosa razão justificativa",
  "causa imputável ao interessado", whether a work is "de manutenção", whether the plan is "plenamente eficaz".
* Art. 17 n.º 5: municipal licensing is allowed only for works "em conformidade" with the plan; a non-conforming work
  under an effective plan is not licensable under n.º 5 (we return `notLicensable`).
* Art. 46: the boundaries (n.os 1 to 4) and the annex plans are descriptive; only the list of conjuntos, their
  category, and the 30 m non aedificandi rule are modelled.

## Notes (not findings)
* Art. 17 n.º 1 counts the 3 years from "publicação do ato que os classifique"; for the conjuntos classified by art. 46
  itself that act is this decree (published 2015-02-04), but art. 47 n.º 1 counts from entry into force, 30 days
  later (`art47_later_than_art17_for_art46_conjuntos`). Art. 47 is the special transitional rule, so it prevails.
* Art. 34 n.º 1 punishes a late or missing 30-day notice of a *temporary* expedition (art. 14 n.º 1) with the same
  frame as an unauthorised *definitive* export (art. 14 n.º 2) (`art34_same_frame_n1_n2`). A policy choice.
* Art. 34 n.º 2 speaks of works "sem a devida autorização por parte da direção regional", while art. 17 n.º 4 gives
  the authorisation to the membro do Governo Regional after the direção regional's parecer. Read as the regional
  administration's consent; no rule changes.
* Art. 34: the collective minimum of n.º 1 equals the singular maximum (`art34_n1_frames_adjacent`). The n.º 2 frame
  does not distinguish singular from collective persons.

## Left out
* Art. 10 n.os 1, 4; 11 n.os 1, 3, 4; 14 n.º 4; 37 n.os 1, 2: competences and information duties with no decidable
  condition beyond what is modelled. References to Lei 107/2001 and the Estatuto are not formalized.
* Findings: none.
-/

namespace Law.Acts.DLR_3_2015_A.P007

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` calendar years (29 February clamps to 28 February). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Timely: the act happened on or before the deadline. -/
def timely (act deadline : Date) : Bool := decide (act ≤ deadline)

/-! ## Art. 50 — entry into force -/

/-- Source: DLR 3/2015/A [decreto] art. 50 n.º 1 (vigor 1900-01-01). Publication date of the act (DR n.º 24/2015,
Série I, 2015-02-04) and the 30-day vacatio legis. -/
def publication : Date := ⟨2015, 2, 4⟩

/-- Source: DLR 3/2015/A [decreto] art. 50 n.º 1 (vigor 1900-01-01). Days between publication and entry into force. -/
def vacatioDays : Nat := 30

/-- Source: DLR 3/2015/A [decreto] art. 50 n.º 1 (vigor 1900-01-01). Entry into force of the provisions that need
no development: publication + 30 days. -/
def entryIntoForce : Date := Date.addDays publication vacatioDays

/-- Source: DLR 3/2015/A [decreto] art. 50 n.º 2 (vigor 1900-01-01). A provision is in force at `t`: provisions that
need development take effect with their development diploma (date `dev`, if any). -/
def inForce (needsDevelopment : Bool) (dev : Option Date) (t : Date) : Bool :=
  if needsDevelopment then
    match dev with
    | some d => decide (d ≤ t)
    | none => false
  else decide (entryIntoForce ≤ t)

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 3, 6⟩ := by decide +kernel

/-! ## Art. 5 — classification procedure -/

/-- Source: DLR 3/2015/A [decreto] art. 5 n.º 1 (vigor 1900-01-01). Deadline (days after receipt of the request) for
the organismo instrutor to submit the proposal on opening the procedure. -/
def proposalDays : Nat := 60

/-- Source: DLR 3/2015/A [decreto] art. 5 n.º 2 (vigor 1900-01-01). Deadline (days after the act opening the
procedure) to notify interested parties; n.º 4 applies the same deadline to the conselho de ilha. -/
def notifyDays : Nat := 8

/-- Source: DLR 3/2015/A [decreto] art. 5 n.º 1 (vigor 1900-01-01). Last day to submit the opening proposal. -/
def proposalDeadline (requestReceived : Date) : Date := Date.addDays requestReceived proposalDays

/-- Source: DLR 3/2015/A [decreto] art. 5 n.º 2 (vigor 1900-01-01). Last day to notify interested parties and (n.º 4)
the conselho de ilha. -/
def notifyDeadline (openingAct : Date) : Date := Date.addDays openingAct notifyDays

/-- Channels used for the opening notification. -/
structure Channels where
  edital : Bool
  jornalOficial : Bool
  jornalMaiorTiragemIlha : Bool
  postal : Bool

/-- Source: DLR 3/2015/A [decreto] art. 5 n.º 3 (vigor 1900-01-01). The notification is valid in form: edital,
announcement in the Jornal Oficial and in the island's largest-circulation newspaper, and post whenever possible. -/
def notificationFormOk (c : Channels) (postPossible : Bool) : Bool :=
  c.edital && c.jornalOficial && c.jornalMaiorTiragemIlha && (!postPossible || c.postal)

/-- Source: DLR 3/2015/A [decreto] art. 5 n.os 2, 3, 4 (vigor 1900-01-01). The opening notifications comply: form of
n.º 3, interested parties and conselho de ilha notified within 8 days of the opening act. -/
def openingNotificationsOk (openingAct notifiedParties notifiedConselho : Date) (c : Channels)
    (postPossible : Bool) : Bool :=
  notificationFormOk c postPossible && timely notifiedParties (notifyDeadline openingAct)
    && timely notifiedConselho (notifyDeadline openingAct)

/-- Recipients of a final classification decision. -/
inductive Recipient | interessadoArt29Lei107 | conselhoDeIlha | other
  deriving DecidableEq, Repr

/-- Source: DLR 3/2015/A [decreto] art. 5 n.º 5 (vigor 1900-01-01). Who must be notified of the final decision:
the interested parties of Lei 107/2001 art. 29 n.º 1 and also the conselho de ilha where the good is. -/
def mustNotifyFinal : Recipient → Bool
  | .interessadoArt29Lei107 => true
  | .conselhoDeIlha => true
  | .other => false

/-- Without postal notification the form is still valid when post is not possible, never otherwise. -/
theorem post_needed_iff_possible (c : Channels) (h : c.edital ∧ c.jornalOficial ∧ c.jornalMaiorTiragemIlha)
    (hp : c.postal = false) (pp : Bool) : notificationFormOk c pp = !pp := by
  obtain ⟨a, b, d⟩ := h
  cases pp <;> simp [notificationFormOk, a, b, d, hp]

/-! ## Art. 10 — inventory -/

/-- Source: DLR 3/2015/A [decreto] art. 10 n.º 3 (vigor 1900-01-01). Days after acquisition within which a regional
or local public entity must send the description instruments of goods that may integrate the cultural heritage. -/
def inventoryDays : Nat := 30

/-- Source: DLR 3/2015/A [decreto] art. 10 n.º 3 (vigor 1900-01-01). The obligation binds public entities dependent
on the regional or local administration; compliance when sent within 30 days of acquisition. -/
def inventoryDutyOk (publicRegionalOrLocal : Bool) (acquired : Date) (sent : Option Date) : Bool :=
  if publicRegionalOrLocal then
    match sent with
    | some s => timely s (Date.addDays acquired inventoryDays)
    | none => false
  else true

/-- Source: DLR 3/2015/A [decreto] art. 10 n.º 2 (vigor 1900-01-01). Inscription of a private good in the regional
inventory confers on its holder the right to an identity title. -/
def identityTitleRight (privateGoodInscribed : Bool) : Bool := privateGoodInscribed

/-! ## Art. 11, 12 — registry communications -/

/-- Source: DLR 3/2015/A [decreto] art. 11 n.º 2 (vigor 1900-01-01). Maximum days after a municipal classification
decision (or its opposite) to communicate it to the regional registry. -/
def municipalCommDays : Nat := 10

/-- Source: DLR 3/2015/A [decreto] art. 11 n.º 2 (vigor 1900-01-01). Municipal communication timely. -/
def municipalCommOk (decision comm : Date) : Bool := timely comm (Date.addDays decision municipalCommDays)

/-- Source: DLR 3/2015/A [decreto] art. 12 (vigor 1900-01-01). Maximum days after an inscription or elimination of
registry to communicate it to the conservatória do registo predial. -/
def predialCommDays : Nat := 10

/-- Source: DLR 3/2015/A [decreto] art. 12 (vigor 1900-01-01). Communication to the conservatória timely. -/
def predialCommOk (registered comm : Date) : Bool := timely comm (Date.addDays registered predialCommDays)

/-! ## Art. 14 — export and expedition -/

/-- Kind of movement of a classified (or in classification) good. -/
inductive Movement
  | temporaryInterIsland | temporaryOutOfRegion | definitiveOutOfRegion
  deriving DecidableEq, Repr

/-- Source: DLR 3/2015/A [decreto] art. 14 n.º 1 (vigor 1900-01-01). Minimum advance (days) of the communication to
the regional culture member for a temporary expedition. -/
def temporaryNoticeDays : Nat := 30

/-- Facts of a movement. -/
structure MoveFacts where
  movement : Movement
  /-- classified or in classification (n.º 1) -/
  classifiedOrPending : Bool
  /-- classified or in classification "como de interesse público" (n.º 2) -/
  publicInterest : Bool
  departure : Date
  /-- date of the communication to the Government member, if any -/
  notice : Option Date
  /-- authorised by Conselho do Governo resolution -/
  councilResolution : Bool

/-- Source: DLR 3/2015/A [decreto] art. 14 n.os 1, 2 (vigor 1900-01-01). The movement complies: temporary
expeditions need notice at least 30 days before; definitive export/expedition of public-interest goods needs a
Conselho do Governo resolution. -/
def movementOk (f : MoveFacts) : Bool :=
  match f.movement with
  | .temporaryInterIsland | .temporaryOutOfRegion =>
      if f.classifiedOrPending then
        match f.notice with
        | some n => decide (Date.addDays n temporaryNoticeDays ≤ f.departure)
        | none => false
      else true
  | .definitiveOutOfRegion =>
      if f.publicInterest then f.councilResolution else true

/-- Source: DLR 3/2015/A [decreto] art. 14 n.º 3 (vigor 1900-01-01). A request to export or expedite for sale gives
the Region a right of preference in the acquisition. -/
def regionPreference (requestFiled forSale : Bool) : Bool := requestFiled && forSale

/-! ## Art. 34 — coimas -/

/-- Natural or collective person. -/
inductive Person | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DLR 3/2015/A [decreto] art. 34 n.º 1 (vigor 1900-01-01). Coima frame (cents) for violation of art. 14
n.os 1 and 2: 15 000–30 000 € (singular), 30 000–400 000 € (coletiva). -/
def frameArt14 : Person → Cents × Cents
  | .singular => (1500000, 3000000)
  | .coletiva => (3000000, 40000000)

/-- Source: DLR 3/2015/A [decreto] art. 34 n.º 2 (vigor 1900-01-01). Coima frame (cents) for construction,
alteration or reconstruction in protection zones without authorisation: 1 500–50 000 €, for any person. -/
def frameUnauthorisedWorks (_ : Person) : Cents × Cents := (150000, 5000000)

/-- Infractions of art. 34. -/
inductive Infraction | lateTemporaryNotice | unauthorisedDefinitiveExport | unauthorisedWorksProtectionZone
  deriving DecidableEq, Repr

/-- Source: DLR 3/2015/A [decreto] art. 34 n.os 1, 2 (vigor 1900-01-01). Frame applicable to each infraction. -/
def frame (i : Infraction) (p : Person) : Cents × Cents :=
  match i with
  | .lateTemporaryNotice | .unauthorisedDefinitiveExport => frameArt14 p
  | .unauthorisedWorksProtectionZone => frameUnauthorisedWorks p

/-- Source: DLR 3/2015/A [decreto] art. 34 n.os 1, 2 (vigor 1900-01-01). A coima amount is within its legal frame. -/
def coimaInFrame (i : Infraction) (p : Person) (c : Cents) : Bool :=
  decide ((frame i p).1 ≤ c ∧ c ≤ (frame i p).2)

/-- Every frame is non-empty. -/
theorem frames_nonempty (i : Infraction) (p : Person) : (frame i p).1 ≤ (frame i p).2 := by
  cases i <;> cases p <;> decide

/-- The collective minimum of n.º 1 equals the singular maximum. -/
theorem art34_n1_frames_adjacent : (frameArt14 .coletiva).1 = (frameArt14 .singular).2 := rfl

/-- A missing/late 30-day notice of a temporary expedition carries the same frame as an unauthorised definitive
export (note). -/
theorem art34_same_frame_n1_n2 (p : Person) :
    frame .lateTemporaryNotice p = frame .unauthorisedDefinitiveExport p := rfl

/-- Under n.º 2 a collective person can receive a coima 20 times smaller than the collective minimum of n.º 1. -/
theorem art34_n2_collective_floor : (frame .unauthorisedWorksProtectionZone .coletiva).1 * 20
    = (frame .unauthorisedDefinitiveExport .coletiva).1 := by decide

/-! ## Art. 36 — application and destination of coimas -/

/-- Entity that instructed the process. -/
inductive Instructor | direcaoRegionalCultura | camaraMunicipal
  deriving DecidableEq, Repr

/-- Who applies the coima. -/
inductive Authority | dirigenteMaximoDRC | presidenteCamara
  deriving DecidableEq, Repr

/-- Whose revenue the coima is. -/
inductive Revenue | fundoRegionalAcaoCultural | municipio
  deriving DecidableEq, Repr

/-- Source: DLR 3/2015/A [decreto] art. 36 n.º 1 (vigor 1900-01-01). The authority competent to apply coimas and
accessory sanctions follows the entity that instructed the process. -/
def applyingAuthority : Instructor → Authority
  | .direcaoRegionalCultura => .dirigenteMaximoDRC
  | .camaraMunicipal => .presidenteCamara

/-- Source: DLR 3/2015/A [decreto] art. 36 n.os 1, 2 (vigor 1900-01-01). The coima is revenue of the instructing
entity; for the direção regional, of the Fundo Regional de Ação Cultural. -/
def revenueOf : Instructor → Revenue
  | .direcaoRegionalCultura => .fundoRegionalAcaoCultural
  | .camaraMunicipal => .municipio

/-! ## Art. 17 — safeguard plans and works -/

/-- Source: DLR 3/2015/A [decreto] art. 17 n.º 1 (vigor 1900-01-01). Years within which a conjunto classified of
public or municipal interest must have a plano de pormenor de salvaguarda. -/
def planYears : Nat := 3

/-- Source: DLR 3/2015/A [decreto] art. 17 n.º 1 (vigor 1900-01-01). Deadline for the plan, counted from the
publication of the classifying act; the duty binds conjuntos of public or municipal interest. -/
def planDeadline (classifyingActPublished : Date) : Date := addYears classifyingActPublished planYears

/-- Category of a classified property. -/
inductive Category | monumentoRegional | interessePublico | interesseMunicipal
  deriving DecidableEq, Repr

/-- Situation of the property for art. 17 n.os 4 to 6. -/
structure Property where
  /-- imóvel classificado, inserted in a classified (or in classification) conjunto, or in a protection zone -/
  covered : Bool
  /-- classified as monumento regional or of public interest (n.º 6); category of the imóvel itself -/
  monumentOrPublicInterest : Bool
  /-- the plano de pormenor de salvaguarda is fully effective -/
  planEffective : Bool
  /-- the works conform to the plan -/
  conformsToPlan : Bool
  /-- the works are maintenance works -/
  maintenance : Bool

/-- Procedure to which works are subject. -/
inductive Regime
  | free
  | communicationOnly
  | parecerAndAuthorisation
  | municipalLicenceWithCommunication
  | notLicensable
  deriving DecidableEq, Repr

/-- Source: DLR 3/2015/A [decreto] art. 17 n.os 4, 5, 6 (vigor 1900-01-01). Regime of works on a property:
maintenance works need only communication; monumento regional / public-interest imóveis always need DRC parecer and
Government authorisation (n.º 6); others need them while the plan is not fully effective (n.º 4), and afterwards
conforming works may be licensed by the municipality, with communication to the DRC within 15 days (n.º 5). -/
def worksRegime (p : Property) : Regime :=
  if !p.covered then .free
  else if p.maintenance then .communicationOnly
  else if p.monumentOrPublicInterest then .parecerAndAuthorisation
  else if !p.planEffective then .parecerAndAuthorisation
  else if p.conformsToPlan then .municipalLicenceWithCommunication
  else .notLicensable

/-- Source: DLR 3/2015/A [decreto] art. 17 n.º 5 (vigor 1900-01-01). Maximum days to communicate licences granted to
the direção regional. -/
def licenceCommDays : Nat := 15

/-- Source: DLR 3/2015/A [decreto] art. 17 n.º 5 (vigor 1900-01-01). Licence communication timely. -/
def licenceCommOk (licence comm : Date) : Bool := timely comm (Date.addDays licence licenceCommDays)

/-- For monumento regional / public-interest imóveis the plan never relieves non-maintenance works of parecer and
authorisation (n.º 6). -/
theorem plan_irrelevant_for_monuments (p : Property) (hc : p.covered = true) (hm : p.maintenance = false)
    (hp : p.monumentOrPublicInterest = true) : worksRegime p = .parecerAndAuthorisation := by
  simp [worksRegime, hc, hm, hp]

/-- Maintenance works on a covered property are subject only to communication, plan or no plan. -/
theorem maintenance_communication_only (p : Property) (hc : p.covered = true) (hm : p.maintenance = true) :
    worksRegime p = .communicationOnly := by
  simp [worksRegime, hc, hm]

/-! ## Art. 47 — transitional deadlines -/

/-- Source: DLR 3/2015/A [decreto] art. 47 n.º 1 (vigor 1900-01-01). For plans not yet elaborated, the 3-year period
of art. 17 n.º 1 starts at the entry into force of the decree. -/
def transitionalPlanDeadline : Date := addYears entryIntoForce planYears

/-- Source: DLR 3/2015/A [decreto] art. 47 n.º 2 (vigor 1900-01-01). Plans approved before entry into force must be
revised within 3 years of that date. -/
def revisionDeadline : Date := addYears entryIntoForce 3

/-- Source: DLR 3/2015/A [decreto] art. 47 n.º 1 (vigor 1900-01-01). Deadline of a conjunto's plan: plans of
conjuntos classified before entry into force (including by art. 46) count from entry into force; later ones from the
publication of their classifying act (art. 17 n.º 1). -/
def planDeadlineFor (classifyingActPublished : Date) : Date :=
  if classifyingActPublished < entryIntoForce then transitionalPlanDeadline
  else planDeadline classifyingActPublished

theorem transitional_deadlines : transitionalPlanDeadline = ⟨2018, 3, 6⟩ ∧ revisionDeadline = ⟨2018, 3, 6⟩ := by
  decide +kernel

/-- For the conjuntos classified by art. 46 (classifying act = this decree), art. 17 n.º 1 alone would give
2018-02-04; art. 47 n.º 1 gives 2018-03-06 (note). -/
theorem art47_later_than_art17_for_art46_conjuntos :
    planDeadline publication = ⟨2018, 2, 4⟩ ∧ planDeadlineFor publication = ⟨2018, 3, 6⟩ := by decide +kernel

/-! ## Art. 24 — public works -/

/-- Source: DLR 3/2015/A [decreto] art. 24 n.º 3 (vigor 1900-01-01). Days for the regional administration to issue
the dispatch, counted from receipt of the process. -/
def dispatchDays : Nat := 20

/-- Source: DLR 3/2015/A [decreto] art. 24 n.os 3, 4 (vigor 1900-01-01). Dispatch deadline: 20 days from receipt,
restarting from the delivery of the last requested elements, if any. -/
def dispatchDeadline (received : Date) (lastElementsDelivered : Option Date) : Date :=
  match lastElementsDelivered with
  | some d => Date.addDays d dispatchDays
  | none => Date.addDays received dispatchDays

/-- Source: DLR 3/2015/A [decreto] art. 24 n.os 1, 2 (vigor 1900-01-01). Public works on covered properties may be
executed only after a favourable dispatch, whatever their nature or extent and regardless of municipal licensing. -/
def publicWorksMayStart (coveredProperty favourableDispatch _municipalLicence : Bool) : Bool :=
  !coveredProperty || favourableDispatch

/-- Source: DLR 3/2015/A [decreto] art. 24 n.º 5 (vigor 1900-01-01). Months of stoppage imputable to the interested
party after which the procedure is declared extinct. -/
def stoppageMonths : Nat := 6

/-- Source: DLR 3/2015/A [decreto] art. 24 n.º 5 (vigor 1900-01-01). The procedure is extinct when stopped for a
cause imputable to the interested party for more than six months. -/
def procedureExtinct (imputable : Bool) (stoppedSince now : Date) : Bool :=
  imputable && decide (addMonths stoppedSince stoppageMonths < now)

/-- A municipal licence never substitutes for the dispatch. -/
theorem licence_irrelevant (lic : Bool) : publicWorksMayStart true false lic = false := rfl

/-! ## Art. 33 — demolitions and public road -/

/-- Source: DLR 3/2015/A [decreto] art. 33 n.º 2 (vigor 1900-01-01). Hours within which entulho on the public road
must be removed. -/
def entulhoHours : Nat := 72

/-- Site facts for art. 33. -/
structure Site where
  demolition : Bool
  isolatedByPanels : Bool
  entulhoOnRoad : Bool
  entulhoInContainers : Bool
  /-- hours the entulho has been on the road -/
  entulhoHoursOnRoad : Nat
  pavementDamaged : Bool
  pavementRestoredByOwner : Bool
  mortarOrMaterialsOnPavement : Bool

/-- Source: DLR 3/2015/A [decreto] art. 33 n.os 1 to 4 (vigor 1900-01-01). The site complies: demolitions isolated by
panels; entulho in containers and removed within 72 hours; damaged pavement restored by the owner; no mortar or
materials directly on the pavement. -/
def siteOk (s : Site) : Bool :=
  (!s.demolition || s.isolatedByPanels)
    && (!s.entulhoOnRoad || (s.entulhoInContainers && decide (s.entulhoHoursOnRoad ≤ entulhoHours)))
    && (!s.pavementDamaged || s.pavementRestoredByOwner)
    && !s.mortarOrMaterialsOnPavement

/-! ## Art. 37 — accessory sanctions -/

/-- Source: DLR 3/2015/A [decreto] art. 37 n.os 3, 4 (vigor 1900-01-01). The administration may substitute itself
for the owner, at the owner's expense: for embargoed works (n.º 3), or when works stay unfinished without ponderous
justification for more than six months after the building licence lapsed (n.º 4). -/
def maySubstitute (embargoed : Bool) (licenceLapsed : Option Date) (unfinished ponderousReason : Bool)
    (now : Date) : Bool :=
  embargoed ||
    match licenceLapsed with
    | some l => unfinished && !ponderousReason && decide (addMonths l 6 < now)
    | none => false

/-- Source: DLR 3/2015/A [decreto] art. 37 n.º 5 (vigor 1900-01-01). Days after notification to pay the expenses
voluntarily, after which they are collected by execução fiscal. -/
def voluntaryPaymentDays : Nat := 20

/-- Source: DLR 3/2015/A [decreto] art. 37 n.º 5 (vigor 1900-01-01). Expenses go to execução fiscal when unpaid
on the day after the 20-day period. -/
def toFiscalExecution (notified : Date) (paid : Option Date) (now : Date) : Bool :=
  decide (Date.addDays notified voluntaryPaymentDays < now) &&
    match paid with
    | some p => decide (Date.addDays notified voluntaryPaymentDays < p)
    | none => true

/-! ## Art. 46 — conjuntos classified by the decree -/

/-- The conjuntos classified by art. 46. -/
inductive Conjunto | angraDoHeroismo | santaCruzDaGraciosa | vilaDoPorto | vilaDoCorvo
  deriving DecidableEq, Repr

/-- Source: DLR 3/2015/A [decreto] art. 46 n.os 1 to 4 (vigor 1900-01-01). All four are conjuntos of public interest;
Angra do Heroísmo carries the designation Monumento Regional. -/
def conjuntoCategory : Conjunto → Category
  | .angraDoHeroismo => .monumentoRegional
  | _ => .interessePublico

/-- Source: DLR 3/2015/A [decreto] art. 46 n.º 2 c) (vigor 1900-01-01). In the monte de Nossa Senhora da Ajuda
(Santa Cruz da Graciosa), the area above the 30 m contour is non aedificandi. Heights in metres. -/
def nonAedificandi (inMonteNSAjuda : Bool) (heightMetres : Nat) : Bool :=
  inMonteNSAjuda && decide (30 < heightMetres)

/-- Every art. 46 conjunto falls under art. 17 n.º 1 (public interest, or Monumento Regional which is itself of public
interest), so each needs a plan by `transitionalPlanDeadline`. -/
theorem art46_conjuntos_need_plan (c : Conjunto) :
    planDeadlineFor publication = transitionalPlanDeadline ∧ conjuntoCategory c ≠ .interesseMunicipal := by
  constructor
  · decide +kernel
  · cases c <;> decide

end Law.Acts.DLR_3_2015_A.P007
