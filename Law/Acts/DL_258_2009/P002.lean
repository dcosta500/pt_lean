import Law.Common
import Law.Prazos.Counting

/-!
# DL 258/2009 (annex, regime of ITUR/ITED) — alterations of installed buildings, coimas, accessory sanctions,
# proceeds of coimas, forfeited objects, transitional deadlines, fibre adaptation of built buildings

## Articles formalized (`DL 258/2009 [anexo]`)
83, 84, 89, 90, 91 (n.º 6, 7, 8), 94, 95, 96, 98, 99, 100, 101, 103, 104 (the whole batch).

## Modelling choices and readings
* Dates are `Law.Date`; "N dias a contar de X" ends on `X + N` days (`Date.addDays`, consecutive
  days); "um ano" is `addMonths _ 12`. A deed is on time when its date is at most the last day.
* Money is in cents; the coima limits of art. 89 are cents (44 891,81 € = 4489181). Because 4489181 is odd, "reduzidos
  para metade os limites máximos" (n.º 9) is checked as `2 * amount ≤ max`, which is exact.
* Art. 89: an offence is a pair (number, letter) (`Offence`). Revoked letters (n.º 2 l, m, p) are not in the `catalogue`
  although n.º 5 still lists them. Attempt and negligence together reduce the maxima once (the text says "reduzidos para
  metade" once for "a tentativa e a negligência"); the minima are not reduced.
* Art. 90: the statute's condition "gravidade da infracção e a culpa do agente o justifique" is a `Bool` input; the maximum
  of two years is 24 months.
* Arts. 83 and 84: the two articles have the same duties; they differ in the building (with / without an ITED or RITA
  certificate) and in the third addressee of the termos de responsabilidade. "dono de obra ou administração do condomínio"
  is modelled as one addressee slot (the one that exists), likewise "proprietários ou condóminos que requeiram". "Precedida
  de projecto" is read as: the project is dated on or before the first day of works.
* Art. 91 n.º 7: the participation by the autarquia is a `Bool` (the n.º 5 participation that started the process).
* Arts. 95–101, 103, 104 n.º 6 are anchored on dates that are not in the text: the publication of the decree-law
  (`publication`, 2009-09-25, from the DRE header), its entry into force, the "aviso" of art. 106 n.º 2 and the date
  ICP-ANACOM defines the art. 99 elements. They are parameters.
* Art. 100: "até 30 dias após o aviso" is inclusive of day 30 and n.º 5 "30 dias após" starts on day 30 (inclusive reading);
  the two windows then share exactly day 30 (`art100_windows_cover`), which n.º 5 allows with "sem prejuízo dos n.os 3 e 4".
* Art. 104 n.º 4 b): "50 % do custo por si incorrido" is read as 50 % of the cost the first operator incurred; the
  proportion of later operators is left to the portaria (n.º 5) and is a parameter. Money is in 10⁻⁵ cent (`scaled`).
* «À contagem dos prazos administrativos previstos no presente decreto-lei aplicam-se as regras
  constantes do artigo 72.º do Código do Procedimento Administrativo» (art. 107).
  That article of the CPA then in force (DL 442/91) suspends the count on Saturdays, Sundays and
  holidays, except in periods of more than six months. The text does not say whether the periods of
  arts. 95, 96, 98, 99 and 101, set for the Government, for ICP-ANACOM and for companies, are
  "administrativos". The dates here are those of the reading that they are not; if they are, the
  periods in days end later.

## Findings
None.

## Observations (not findings)
* `z_has_no_coima_frame`: art. 89 n.º 2 z) (equipment placed on the market against art. 51) is in neither n.º 5 nor n.º 6;
  it is the only catalogued offence without a frame in this decree (the general frame of DL 433/82 art. 17 then applies,
  "se o contrário não resultar de lei"). Art. 90 a) gives forfeiture precisely for it (`forfeiture_only_for_unframed`).
* `accessory_cites_revoked`: art. 90 b) cites n.º 2 p) and c) cites n.º 2 l), both revoked letters.
* `art100_windows_cover`: no gap between art. 100 n.º 3/4 and n.º 5; the two share day 30 under the inclusive reading.

## Left out
* 89 n.º 1–4 contents of each offence (only the letter is kept), n.º 7 (local authorities are subject to the regime) and
  n.º 10; 91 n.º 1–5 (competence, delegation, cooperation); 94 n.º 2 beyond the destination; 100 n.º 2 beyond the
  `interconnectionsAdequate` flag; 103 n.º 1–2 (content of the training, duty of the public professional associations).
-/

namespace Law.Acts.DL_258_2009.P002

open Law

/-! ## Arts. 83 and 84 — alteration of existing buildings -/

inductive Role | projectista | installer
  deriving DecidableEq, Repr

/-- Addressees of the termos de responsabilidade: the owner of the work (or condominium administration), the requesting
owners / condóminos, and ICP-ANACOM. -/
inductive Recipient | ownerOrAdmin | requesters | anacom
  deriving DecidableEq, Repr

/-- Facts of an alteration of telecommunication infrastructure in an existing building. -/
structure Alteration where
  /-- the building holds an ITED or RITA certificate -/
  certified : Bool
  simplifiedProjectDate : Option Date
  worksStart : Date
  completion : Date
  projectistaHabilitado : Bool
  installerHabilitado : Bool
  followsITEDManual : Bool
  /-- date on which a term issued by `Role` was handed to `Recipient` -/
  delivered : Role → Recipient → Option Date

/-- Common core of arts. 83 and 84: simplified project made before the works, by a habilitated projectista, installation
by a habilitated installer, per the manual, and each of the two termos delivered to the three addressees within 10 days of
completion. -/
def alterationDuties (a : Alteration) : Bool :=
  (match a.simplifiedProjectDate with
    | none => false
    | some p => decide (p.toDays ≤ a.worksStart.toDays)) &&
  a.projectistaHabilitado && a.installerHabilitado && a.followsITEDManual &&
  [Role.projectista, Role.installer].all fun r =>
    [Recipient.ownerOrAdmin, Recipient.requesters, Recipient.anacom].all fun t =>
      match a.delivered r t with
      | none => false
      | some d => decide (d.toDays ≤ a.completion.toDays + 10)

/-- Source: DL 258/2009 [anexo] art. 83 n.º 1, 2 (vigor 1900-01-01). Building with an ITED/RITA certificate: simplified
project before the works by a habilitated projectista, installer habilitated, per the ITED manual, termos delivered to the
owner or condominium administration, the requesting condóminos and ICP-ANACOM within 10 days of completion. -/
def art83Compliant (a : Alteration) : Bool := a.certified && alterationDuties a

/-- Source: DL 258/2009 [anexo] art. 84 n.º 1, 2 (vigor 1900-01-01). Building with RITA or older specifications and no ITED
certificate: same duties; termos go to the owner, the requesting owners or condóminos and ICP-ANACOM within 10 days. -/
def art84Compliant (a : Alteration) : Bool := !a.certified && alterationDuties a

/-! ## Art. 89 — contra-ordenações and coimas -/

inductive Para | p1 | p2 | p3 | p4
  deriving DecidableEq, Repr

/-- An offence of art. 89: paragraph (n.º 1 to 4) and letter of the alínea (n.º 4 included). -/
structure Offence where
  para : Para
  letter : String
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 89 n.º 1, 2, 3, 4 (vigor 1900-01-01). The offences, by paragraph and letter, leaving
out the revoked n.º 2 l), m), p). -/
def catalogue : List Offence :=
  (["a","b","c","d","e","f","g","h","i","j","l","m","n","o","p","q","r"].map (Offence.mk .p1)) ++
  (["a","b","c","d","e","f","g","h","i","j","n","o","q","r","s","t","u","v","x","z","aa","bb"].map (Offence.mk .p2)) ++
  (["a","b","c","d","e","f","g","h","i","j","l","m","n","o","p","q","r","s","t","u","v"].map (Offence.mk .p3)) ++
  (["a","b","c"].map (Offence.mk .p4))

/-- Source: DL 258/2009 [anexo] art. 89 n.º 5 (vigor 1900-01-01). Letters punished with the first frame
(500–3740 € / 5000–44 891,81 €); all of n.º 4. -/
def frameALetters : Para → List String
  | .p1 => ["a","b","c","e","f","g","h","j","l","m","n","o","p","q","r"]
  | .p2 => ["a","b","c","d","e","f","g","i","l","m","n","p","r","s","t","u","x","bb"]
  | .p3 => ["a","b","c","d","e","f","i","j","m","n","o","p","q","r","s","t","u","v"]
  | .p4 => ["a","b","c"]

/-- Source: DL 258/2009 [anexo] art. 89 n.º 6 (vigor 1900-01-01). Letters punished with the second frame
(250–2000 € / 1000–44 891,81 €). -/
def frameBLetters : Para → List String
  | .p1 => ["d","i"]
  | .p2 => ["h","j","o","q","v","aa"]
  | .p3 => ["g","h","l"]
  | .p4 => []

/-- A coima frame: bounds for natural and legal persons, in cents. -/
structure Frame where
  minNatural : Cents
  maxNatural : Cents
  minLegal : Cents
  maxLegal : Cents
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 89 n.º 5 (vigor 1900-01-01). 500 € to 3740 € (natural), 5000 € to 44 891,81 € (legal). -/
def frameA : Frame := ⟨50000, 374000, 500000, 4489181⟩

/-- Source: DL 258/2009 [anexo] art. 89 n.º 6 (vigor 1900-01-01). 250 € to 2000 € (natural), 1000 € to 44 891,81 € (legal). -/
def frameB : Frame := ⟨25000, 200000, 100000, 4489181⟩

/-- Source: DL 258/2009 [anexo] art. 89 n.º 5, 6 (vigor 1900-01-01). The coima frame of an offence; `none` when neither n.º 5
nor n.º 6 lists it. -/
def coimaFrame (o : Offence) : Option Frame :=
  if (frameBLetters o.para).contains o.letter then some frameB
  else if (frameALetters o.para).contains o.letter then some frameA
  else none

inductive Person | natural | legal
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 89 n.º 5, 6, 9 (vigor 1900-01-01). Is `amount` an admissible coima for the offence and
the kind of person? `reduced` is attempt or negligence: the maximum is halved (checked as `2 * amount ≤ max`), the minimum is
kept. `none` when the decree gives no frame. -/
def coimaAdmissible (o : Offence) (p : Person) (reduced : Bool) (amount : Cents) : Option Bool :=
  (coimaFrame o).map fun f =>
    let lo := if p = .natural then f.minNatural else f.minLegal
    let hi := if p = .natural then f.maxNatural else f.maxLegal
    decide (lo ≤ amount) && (if reduced then decide (2 * amount ≤ hi) else decide (amount ≤ hi))

/-- Source: DL 258/2009 [anexo] art. 89 n.º 8 (vigor 1900-01-01). When the offence is an omission of a duty or of an order of
ICP-ANACOM, paying the coima does not dispense the duty, if it is still possible. -/
def dutyRemainsAfterSanction (omission stillPossible : Bool) : Bool := omission && stillPossible

/-! ## Art. 90 — accessory sanctions -/

inductive Accessory | forfeiture | interdiction | deprivation
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 90 a), b), c) (vigor 1900-01-01). Offences for which each accessory sanction may be
applied (letters of art. 89). -/
def accessoryTargets : Accessory → List Offence
  | .forfeiture => [⟨.p2, "z"⟩]
  | .interdiction =>
      (["e","n","p","q","t","u","v","x"].map (Offence.mk .p2)) ++
      (["e","i","j","l","o","p","q","t","u"].map (Offence.mk .p3))
  | .deprivation =>
      (["f","g","h","o","r"].map (Offence.mk .p1)) ++ (["f","i","l"].map (Offence.mk .p2))

/-- Source: DL 258/2009 [anexo] art. 90 b), c) (vigor 1900-01-01). Maximum duration in months: two years for interdiction
of the activity and for deprivation of the right to take part in tenders; forfeiture has no duration. -/
def accessoryMaxMonths : Accessory → Option Nat
  | .forfeiture => none
  | _ => some 24

/-- Source: DL 258/2009 [anexo] art. 90 (vigor 1900-01-01). The accessory sanction may be applied when the offence is one
of its targets, the seriousness of the infraction and the culpa of the agent justify it (`justified`), and the duration does
not exceed two years. -/
def accessoryImposable (a : Accessory) (o : Offence) (justified : Bool) (months : Nat) : Bool :=
  (accessoryTargets a).contains o && justified &&
    (match accessoryMaxMonths a with | none => true | some m => decide (months ≤ m))

/-! ## Art. 91 n.º 6–8 and art. 94 — destination of coimas and objects -/

/-- Shares of a coima, in percent. -/
structure Split where
  state : Nat
  anacom : Nat
  municipality : Nat
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 91 n.º 6, 7 (vigor 1900-01-01). Coimas go 60 % to the State and 40 % to ICP-ANACOM;
when the process began on a participation by an autarquia (n.º 5), 60 % / 20 % / 20 % to the State, ICP-ANACOM and the
autarquia. -/
def coimaSplit (startedOnLocalParticipation : Bool) : Split :=
  if startedOnLocalParticipation then ⟨60, 20, 20⟩ else ⟨60, 40, 0⟩

/-- Source: DL 258/2009 [anexo] art. 91 n.º 8, art. 94 n.º 1, 2 (vigor 1900-01-01). Objects declared forfeited under art. 90 a),
or lost to the State under art. 94 n.º 1, revert to ICP-ANACOM. -/
def revertsToAnacom (forfeitedUnder90a lostUnder94 : Bool) : Bool := forfeitedUnder90a || lostUnder94

/-- Source: DL 258/2009 [anexo] art. 94 n.º 1 (vigor 1900-01-01). A seized object is lost to the State when, after the
interested parties were notified to take it back, nobody claimed it within 60 days of the notification (`today` is after
that period). -/
def lostToState (notified today : Date) (claimed : Option Date) : Bool :=
  decide (notified.toDays + 60 < today.toDays) &&
    (match claimed with
     | none => true
     | some c => !(decide (notified.toDays ≤ c.toDays) && decide (c.toDays ≤ notified.toDays + 60)))

/-! ## Arts. 95, 96, 98, 99, 101 — deadlines counted from the publication or entry into force -/

/-- Source: DL 258/2009 [anexo] art. 96 n.º 1 (vigor 1900-01-01). The decree-law was published in DR 187/2009, 2009-09-25. -/
def publication : Date := ⟨2009, 9, 25⟩

/-- Source: DL 258/2009 [anexo] art. 95 (vigor 1900-01-01). The portaria of art. 7 n.º 7 is to be issued within 30 days of
the publication. -/
def art95Deadline : Date := publication.addDays 30

inductive Art96Item | n1a | n1b | n2a | n2b | n2c | n2d
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 96 n.º 1, 2 (vigor 1900-01-01). Days from publication for each duty: 90 for the
procedures on rights of way (n.º 1 a), 30 for the others (n.º 1 b and n.º 2 a–d). -/
def art96Days : Art96Item → Nat
  | .n1a => 90
  | _ => 30

/-- Source: DL 258/2009 [anexo] art. 96 n.º 1, 2 (vigor 1900-01-01). Last day of each information duty. -/
def art96Deadline (i : Art96Item) : Date := publication.addDays (art96Days i)

/-- Source: DL 258/2009 [anexo] art. 96 n.º 3 (vigor 1900-01-01). At most one year after the art. 99 elements are defined,
the entities must make all art. 25 information available in the SIC. -/
def art96n3Deadline (art99Defined : Date) : Date := Law.Prazos.addMonths art99Defined 12

inductive Channel | sic | anacomWebsite
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 96 n.º 4 (vigor 1900-01-01). While the SIC is not operating, the announcements of works
(art. 9 n.º 1) are communicated to ICP-ANACOM, which publishes them on its website. -/
def worksAnnouncementChannel (sicOperating : Bool) : Channel := if sicOperating then .sic else .anacomWebsite

/-- Source: DL 258/2009 [anexo] art. 98 (vigor 1900-01-01). Within 30 days of publication, electronic communications
companies must communicate their existing sharing agreements (art. 23 n.º 2). -/
def art98Deadline : Date := publication.addDays 30

/-- Source: DL 258/2009 [anexo] art. 99 (vigor 1900-01-01). ICP-ANACOM must specify the minimum elements of the SIC within
60 days of publication. -/
def art99Deadline : Date := publication.addDays 60

/-- Source: DL 258/2009 [anexo] art. 101 (vigor 1900-01-01). ICP-ANACOM and the professional associations must agree the terms
of the information of art. 37 n.º 2 and art. 67 n.º 4 within 30 days of the entry into force. -/
def art101Deadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-! ## Art. 100 — transitional regime for ITUR -/

/-- Last day of the transition: 30 days after the publication of the aviso of art. 106 n.º 2 (ITUR manual). -/
def cutoff (aviso : Date) : Date := aviso.addDays 30

inductive PrivateCase | alteration | newProcess
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 100 n.º 1, 3 (vigor 1900-01-01). A private ITUR is under the transitional duties when
the alteration is made up to 30 days after the aviso (n.º 1), or when the licensing, authorisation or prior-communication
process is filed after the entry into force and up to that day (n.º 3). -/
def privateTransitional (c : PrivateCase) (entry aviso d : Date) : Bool :=
  match c with
  | .alteration => decide (d ≤ cutoff aviso)
  | .newProcess => decide (entry < d) && decide (d ≤ cutoff aviso)

/-- Source: DL 258/2009 [anexo] art. 100 n.º 1, 2, 3 (vigor 1900-01-01). Private ITUR: when under the transitional duties the
works must provide space for fibre equipment and cabling, its entry, the connection to the existing infrastructure by more
than one company (n.º 1), and interconnections with space for the cables needed for the number of buildings (n.º 2). -/
def privateItur (c : PrivateCase) (entry aviso d : Date)
    (spaceForFibre entryProvided linkedForSeveral interconnectionsAdequate : Bool) : Bool :=
  !privateTransitional c entry aviso d ||
    (spaceForFibre && entryProvided && linkedForSeveral && interconnectionsAdequate)

/-- Source: DL 258/2009 [anexo] art. 100 n.º 4 (vigor 1900-01-01). Public ITUR whose process is filed after the entry into
force and up to 30 days after the aviso must have tubing adapted for fibre, copper pairs and coaxial cabling, for more than
one company. -/
def publicItur (entry aviso d : Date) (tubingForFibreCopperCoax forSeveralCompanies : Bool) : Bool :=
  !(decide (entry < d) && decide (d ≤ cutoff aviso)) || (tubingForFibreCopperCoax && forSeveralCompanies)

/-- Source: DL 258/2009 [anexo] art. 100 n.º 5 (vigor 1900-01-01). The chapter V regime is mandatory for subdivision and
urbanisation processes filed 30 days after the publication of the aviso (inclusive reading: from day 30 on). -/
def chapterVMandatory (aviso d : Date) : Bool := decide (cutoff aviso ≤ d)

/-! ## Art. 103 — updating of ITED technicians -/

/-- Source: DL 258/2009 [anexo] art. 103 n.º 3 (vigor 1900-01-01). The training is to be done within one year of the
publication of the aviso of art. 106 n.º 2. -/
def trainingDeadline (aviso : Date) : Date := Law.Prazos.addMonths aviso 12

/-- Source: DL 258/2009 [anexo] art. 103 n.º 1, 4 (vigor 1900-01-01). A technician registered with ICP-ANACOM on the date
of publication, not covered by a public professional association, whose proof of training has not reached ICP-ANACOM by the
deadline, is liable to revocation of the registration (`today` is after the deadline). -/
def registrationRevocable (registered : Date) (inPublicAssociation : Bool) (proof : Option Date)
    (aviso today : Date) : Bool :=
  decide (registered ≤ publication) && !inPublicAssociation && decide (trainingDeadline aviso < today) &&
    (match proof with
     | none => true
     | some p => decide (trainingDeadline aviso < p))

/-! ## Art. 104 — fibre adaptation of built buildings -/

/-- Where the sharing point is placed. -/
inductive SharingPoint | atMainDistributor | otherInBuilding | buildingEntranceBox | urbanisationCollective
  deriving DecidableEq, Repr

/-- Source: DL 258/2009 [anexo] art. 104 n.º 1 (vigor 1900-01-01). The first operator in the building must install the whole
riser with capacity for all fractions, provide customer connection points so each company reaches each fraction through the
riser, and allow sharing by other companies (`adequate` covers "capacidade adequada ao fornecimento de serviços"). -/
def firstOperatorDuties (totalFractions riserFractionsServed : Nat) (adequate customerPoints sharingPossible : Bool) : Bool :=
  decide (totalFractions ≤ riserFractionsServed) && adequate && customerPoints && sharingPossible

/-- Source: DL 258/2009 [anexo] art. 104 n.º 2, 3 (vigor 1900-01-01). The sharing point is inside the building in or next to
the main distributor; if that is technically impossible, the companies must find an alternative (other place in the
building, entrance box, or the urbanisation's collective point). -/
def sharingPointOk (loc : SharingPoint) (technicallyImpossible alternativeAgreed : Bool) : Bool :=
  (decide (loc = .atMainDistributor)) || (technicallyImpossible && alternativeAgreed)

/-- Source: DL 258/2009 [anexo] art. 104 n.º 4 a), b) (vigor 1900-01-01). The second operator pays the first 50 % of the cost
the first incurred (in 10⁻⁵ cent; `scaled`). -/
def secondOperatorPayment (firstCost : Cents) : Int := scaled firstCost 50000

/-- Source: DL 258/2009 [anexo] art. 104 n.º 4 a), b) (vigor 1900-01-01). Net cost left to the first operator: all the cost,
less the second operator's 50 % and the payments of the later operators (`laterPayments`, "na proporção que lhes corresponder",
left to the portaria of n.º 5), in 10⁻⁵ cent. -/
def firstOperatorNetCost (firstCost : Cents) (laterPayments : Int) : Int :=
  scaled firstCost 100000 - secondOperatorPayment firstCost - laterPayments

/-- Source: DL 258/2009 [anexo] art. 104 n.º 1, 6 (vigor 1900-01-01). The regime is mandatory for buildings whose projects are
filed with the municipality 30 days after the entry into force and up to the date of the aviso of art. 106 n.º 2. -/
def art104Mandatory (entry aviso d : Date) : Bool := decide (entry.addDays 30 ≤ d) && decide (d ≤ aviso)

/-! ## Theorems -/

theorem frames_disjoint :
    [Para.p1, Para.p2, Para.p3, Para.p4].all (fun p =>
      (frameALetters p).all fun l => !(frameBLetters p).contains l) = true := by decide

/-- Every catalogued offence has a frame in n.º 5 or n.º 6 except n.º 2 z). -/
theorem z_has_no_coima_frame :
    (catalogue.filter fun o => (coimaFrame o).isNone) = [⟨.p2, "z"⟩] := by decide

/-- The offences of art. 83 and 84 are punished with the first frame. -/
theorem alteration_offences_frame :
    coimaFrame ⟨.p3, "s"⟩ = some frameA ∧ coimaFrame ⟨.p3, "t"⟩ = some frameA := by decide

/-- Forfeiture is available only for the one offence without a coima frame. -/
theorem forfeiture_only_for_unframed :
    ∀ o ∈ accessoryTargets .forfeiture, (coimaFrame o).isNone = true := by decide

/-- Accessory sanctions cite revoked letters: art. 90 b) n.º 2 p) and c) n.º 2 l). -/
theorem accessory_cites_revoked :
    ((accessoryTargets .interdiction ++ accessoryTargets .deprivation).filter
      fun o => !catalogue.contains o) = [⟨.p2, "p"⟩, ⟨.p2, "l"⟩] := by decide

/-- The minimum is never above the maximum, and legal persons are never below natural persons. -/
theorem frames_ordered : ∀ f ∈ [frameA, frameB],
    f.minNatural ≤ f.maxNatural ∧ f.minLegal ≤ f.maxLegal ∧ f.minNatural ≤ f.minLegal ∧ f.maxNatural ≤ f.maxLegal := by
  decide

/-- Attempt or negligence can only narrow the admissible coimas. -/
theorem reduced_narrows (o : Offence) (p : Person) (amount : Cents) (h0 : 0 ≤ amount) :
    coimaAdmissible o p true amount = some true → coimaAdmissible o p false amount = some true := by
  unfold coimaAdmissible
  cases coimaFrame o with
  | none => simp
  | some f =>
    have h0' : (0 : Int) ≤ amount := h0
    by_cases hp : p = .natural <;> simp [hp] <;> intro h1 h2 <;> refine ⟨h1, ?_⟩
    · have : (2 : Int) * amount ≤ f.maxNatural := h2
      exact Int.le_trans (by omega) this
    · have : (2 : Int) * amount ≤ f.maxLegal := h2
      exact Int.le_trans (by omega) this

/-- The shares always add up to 100 %. -/
theorem split_total (b : Bool) :
    (coimaSplit b).state + (coimaSplit b).anacom + (coimaSplit b).municipality = 100 := by
  cases b <;> decide

/-- A participation by an autarquia costs ICP-ANACOM half of its share and the State nothing. -/
theorem participation_moves_anacom_share_only :
    (coimaSplit true).state = (coimaSplit false).state ∧
    (coimaSplit true).anacom + (coimaSplit true).municipality = (coimaSplit false).anacom := by decide

/-- A claim made at any time from the notification to the 60th day (inclusive) saves the object. -/
theorem timely_claim_saves (n t c : Date) (h1 : n.toDays ≤ c.toDays) (h2 : c.toDays ≤ n.toDays + 60) :
    lostToState n t (some c) = false := by
  simp [lostToState, h1, h2]

/-- Once lost, an object stays lost as time passes. -/
theorem lost_mono (n t t' : Date) (c : Option Date) (h : t.toDays ≤ t'.toDays) :
    lostToState n t c = true → lostToState n t' c = true := by
  unfold lostToState
  intro h1
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h1 ⊢
  exact ⟨by omega, h1.2⟩

/-- Art. 100: from the entry into force on, the transitional window (n.º 3/4) and the mandatory regime (n.º 5) leave no
gap; they share exactly day 30. -/
theorem art100_windows_cover (entry aviso d : Date) (h : entry < d) :
    privateTransitional .newProcess entry aviso d = true ∨ chapterVMandatory aviso d = true := by
  unfold privateTransitional chapterVMandatory
  simp only [decide_eq_true_eq, Bool.and_eq_true]
  show (entry.key < d.key ∧ d.key ≤ (cutoff aviso).key) ∨ (cutoff aviso).key ≤ d.key
  have h' : entry.key < d.key := h
  omega

theorem art100_overlap_only_on_day30 (entry aviso d : Date) (h : entry < d) :
    (privateTransitional .newProcess entry aviso d = true ∧ chapterVMandatory aviso d = true) ↔
      d.key = (cutoff aviso).key := by
  unfold privateTransitional chapterVMandatory
  simp only [decide_eq_true_eq, Bool.and_eq_true]
  show ((entry.key < d.key) ∧ d.key ≤ (cutoff aviso).key) ∧ (cutoff aviso).key ≤ d.key ↔ _
  have h' : entry.key < d.key := h
  omega

/-- With only two operators, the first bears exactly half of its cost. -/
theorem two_operators_split_evenly (c : Cents) :
    firstOperatorNetCost c 0 = secondOperatorPayment c := by
  simp [firstOperatorNetCost, secondOperatorPayment, scaled]
  omega

/-- The first operator's net cost is non-negative exactly as long as the later payments do not exceed the other half:
nothing in the text caps what later operators may pay. -/
theorem first_net_nonneg_iff (c : Cents) (later : Int) :
    0 ≤ firstOperatorNetCost c later ↔ later ≤ scaled c 50000 := by
  simp [firstOperatorNetCost, secondOperatorPayment, scaled]
  omega

/-- Arts. 83 and 84 never both apply: they are split by the certificate. -/
theorem art83_art84_exclusive (a : Alteration) : ¬ (art83Compliant a = true ∧ art84Compliant a = true) := by
  simp [art83Compliant, art84Compliant]
  intro h; simp [h]

/-- A termo of the installer to ICP-ANACOM delivered after the tenth day makes the alteration non-compliant. -/
theorem late_termo_breaks_compliance (a : Alteration) (d : Date)
    (h : a.delivered .installer .anacom = some d) (hl : a.completion.toDays + 10 < d.toDays) :
    alterationDuties a = false := by
  simp [alterationDuties, h]
  intro _ _ _ _ _ _ _ _ _
  omega

end Law.Acts.DL_258_2009.P002
