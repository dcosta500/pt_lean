import Law.Common

/-!
# DL 31095/1940 (Código Administrativo, 1940), batch 001

## Articles formalized
* decreto arts. 5, 8, 9 (transitional rules of the decree-law itself).
* Código Administrativo (`anexo2`): arts. 57, 83, 137 (n.ºs 16 to 18 only), 140, 142, 149, 157, 263, 327,
  369 (with the "Art 370.º" paragraph that the DB text carries inside the same fragment), 389, 392, 395, 397, 401,
  407 (n.º 10), 408, 460, 461.

## Triaged (see `results/triage/DL_31095_1940_001.jsonl`)
arts. 45 and 253 (lists of deliberative competences with nothing decidable).

## Modelling choices and readings
* Money is in escudos (`Escudos`, whole escudos; `conto` = 1000$00). The text predates the euro, so `Law.Cents` is not used.
* "Receita ordinária apurada pela média arrecadada nos últimos três anos" (arts. 140, 327): the average is never
  rounded; "average <= L" is tested as "sum of the three years <= 3 L".
* A period of N days "contado" from a date d ends on d + N (inclusive). A period of years/months is counted with
  `addMonths`/`addYears` (same day; last day of the month if it does not exist). "Mais de dois anos", "mais de dez
  anos", "decorrido o prazo" are read as strictly after the end of the period; "até" a date and "pelo menos" are inclusive.
* When the statute names a period without saying what starts it (art. 9 sixty days, art. 83 § 3 twenty days, art. 401
  twenty years, art. 149 § 1 is explicit) the start is a parameter of the caller.
* Facts of judgment or of another act (whether a decision "ofende lei", whether the movement of the treasury "exige" a
  proposto, ministerial authorisations, opinions) are `Bool` inputs.
* Art. 83: "dentro do prazo ... ou até à interposição dêste" is read as: the power ends at the EARLIER of the end of the
  period and the filing of the appeal (reading B). The literal disjunction (reading A) would leave no time limit at
  all when nobody appeals; `art83_readings_differ` gives the exact case.
* Art. 57 § único: the communication and the 30-day veto concern the exceptional deliberation (taken without the
  obligatory services being created); "por quatro quintos"/"três quartos" is read as at least that fraction of the
  members of the body.
* Art. 460 n.º 2: "não mais de trinta e cinco" is read on the age in completed years.
* Art. 460 n.º 4: "nos últimos sete anos" counted back from the date of the competition (`onDate`).
* Art. 408 § 3: "o mínimo legal" is not in the text, so it is a parameter; "respectivamente" pairs negligence with the first
  figure and dolo with the second, for each kind of person.

## Findings
None.

## Left out
Art. 8 § 3 (notification of deliberations), art. 83 § 4 (extension to the vice-president), art. 137 items 1 to 15 and 19
to 22 (duties of the chefe de secretaria with no deadline or condition), art. 140 caput and § 2, art. 142 caput, § 4
and § 6, art. 157 caput (command of the battalions), art. 407 items other than 10.º and the § único, art. 408 items 1.º to
18.º (competence list) and §§ 2, 6, art. 460 § 2 (optional circumstances), art. 460 § 1 declaration contents beyond the list
of requirements covered, art. 461 § 2 beyond the retake rule, art. 369 reimbursement procedure.
-/

namespace Law.Acts.DL_31095_1940.P001

open Law

abbrev Escudos := Int

/-- One conto = 1000$00. -/
def conto : Escudos := 1000

/-- `n` months after `d`, clamped to the last day of the resulting month. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

def addYears (d : Date) (n : Nat) : Date := addMonths d (12 * n)

/-- Sum of the three yearly ordinary revenues is at most three times `limit` (average at most `limit`). -/
def avgAtMost (r1 r2 r3 limit : Escudos) : Bool := decide (r1 + r2 + r3 ≤ 3 * limit)

/-! ### Decree-law, arts. 5, 8, 9 -/

/-- Date of publication of the decree-law (header of the DB text). -/
def publicationDate : Date := ⟨1940, 12, 31⟩

inductive Municipality | lisboa | porto | other
  deriving DecidableEq, Repr

inductive Post | diretorDeServicos | chefeDeRepartição | other
  deriving DecidableEq, Repr

structure Commission where
  publicOfficial : Bool
  inCommissionAtPublication : Bool
  municipality : Municipality
  post : Post
  /-- date on which the commission was declared ended, if ever -/
  endedOn : Option Date

/-- Last day on which the commission can be ended without the officials becoming definitive. -/
def art5Deadline : Date := ⟨1941, 1, 15⟩

/-- Source: DL 31095/1940 [decreto] art. 5 (vigor 1900-01-01). Public officials on commission in Lisbon or Porto as
director of services or head of repartição are definitively appointed unless the commission is ended by 15 Jan 1941. -/
def becomesDefinitive (c : Commission) : Bool :=
  c.publicOfficial && c.inCommissionAtPublication
    && (c.municipality == Municipality.lisboa || c.municipality == Municipality.porto)
    && (c.post == Post.diretorDeServicos || c.post == Post.chefeDeRepartição)
    && (match c.endedOn with
        | none => true
        | some d => !decide (d ≤ art5Deadline))

/-- Source: DL 31095/1940 [decreto] art. 8 (vigor 1900-01-01). Deadline to send the boletim to the Caixa Geral de Aposentações. -/
def art8Deadline : Date := ⟨1941, 3, 31⟩

structure Boletim where
  copies : Nat
  signed : Bool
  authenticated : Bool
  hasName : Bool
  hasCategory : Bool
  hasBirthDate : Bool
  hasGrossMonthlySalary : Bool
  hasAppointmentDate : Bool
  /-- service time to 31 Dec 1940 to be considered, as decided by the corpo administrativo -/
  hasServiceTime : Bool
  hasTimeWithoutPensionRight : Bool
  timeWithoutPensionRightSeparate : Bool
  legalBasisIndicated : Bool
  servedInSeveralBodies : Bool
  severalBodiesMentioned : Bool
  discriminated : Bool
  sentOn : Date

/-- Source: DL 31095/1940 [decreto] art. 8 (vigor 1900-01-01). The boletim (in duplicate, signed and authenticated, with
the six listed items) is sent by 31 March 1941; § 1: time that does not correspond to a post with pension right is
stated separately with its legal basis; § 2: service in several bodies is mentioned and discriminated. -/
def Boletim.compliant (b : Boletim) : Bool :=
  b.copies == 2 && b.signed && b.authenticated && b.hasName && b.hasCategory && b.hasBirthDate
    && b.hasGrossMonthlySalary && b.hasAppointmentDate && b.hasServiceTime
    && (!b.hasTimeWithoutPensionRight || (b.timeWithoutPensionRightSeparate && b.legalBasisIndicated))
    && (!b.servedInSeveralBodies || (b.severalBodiesMentioned && b.discriminated))
    && decide (b.sentOn ≤ art8Deadline)

/-- Source: DL 31095/1940 [decreto] art. 9 (vigor 1900-01-01). A current administrative official who moved to the Caixa
Geral de Aposentações through a change of situation after 1 Jan 1937 may request, within 60 days (counted from `start`,
which the text does not fix), to the last corpo administrativo, the application of art. 8. -/
def art9MayRequest (currentOfficial alreadyTransferred addressedToLastBody : Bool) (changeOfSituation start requestDate : Date) : Bool :=
  currentOfficial && alreadyTransferred && addressedToLastBody
    && decide ((⟨1937, 1, 1⟩ : Date) < changeOfSituation)
    && decide (start ≤ requestDate) && decide (requestDate ≤ start.addDays 60)

/-! ### Art. 57 -/

inductive Seat | lisboaPorto | other
  deriving DecidableEq, Repr

/-- At least 4/5 of the vereadores (Lisbon, Porto) or 3/4 of the vogais of the conselho municipal (other concelhos). -/
def qualifiedMajority (s : Seat) (votesFor total : Nat) : Bool :=
  match s with
  | Seat.lisboaPorto => decide (4 * total ≤ 5 * votesFor)
  | Seat.other => decide (3 * total ≤ 4 * votesFor)

/-- Executory only if the Government did not veto within 30 days of the communication (`vetoDay` = days after it). -/
def executory (communicated : Bool) (vetoDay : Option Nat) : Bool :=
  communicated && (match vetoDay with
    | none => true
    | some n => decide (30 < n))

/-- Source: DL 31095/1940 [anexo2] art. 57 (vigor 1900-01-01). Optional works/services may be instituted only if the
obligatory ones exist; otherwise only by the qualified majority, communicated to the Government and not vetoed in 30 days. -/
def facultativeWorkEffective (obligatoryAllCreated : Bool) (s : Seat) (votesFor total : Nat)
    (communicated : Bool) (vetoDay : Option Nat) : Bool :=
  obligatoryAllCreated || (qualifiedMajority s votesFor total && executory communicated vetoDay)

/-! ### Art. 83 -/

/-- Source: DL 31095/1940 [anexo2] art. 83 (vigor 1900-01-01). The president may ratify, revoke, reform or convert his
decision if that does not offend law, regulation or contract: always if it created no rights; if it did, only when
illegal and while the contentious-appeal period runs and no appeal has been filed (reading B). -/
def mayChangeDecision (offendsLawOrContract constitutiveOfRights illegal withinAppealPeriod appealFiled : Bool) : Bool :=
  !offendsLawOrContract
    && (!constitutiveOfRights || (illegal && withinAppealPeriod && !appealFiled))

/-- Reading A of art. 83 n.º 2: "dentro do prazo ... ou até à interposição" as a plain disjunction. -/
def mayChangeDecisionLiteral (offendsLawOrContract constitutiveOfRights illegal withinAppealPeriod appealFiled : Bool) : Bool :=
  !offendsLawOrContract
    && (!constitutiveOfRights || (illegal && (withinAppealPeriod || !appealFiled)))

inductive ContentiousGround | incompetence | excessOfPower | violationOfLaw | violationOfRegulation
  | violationOfAdministrativeContract | other
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 83 § 2 (vigor 1900-01-01). Only contentious appeal lies from the president's final
decisions as administrative magistrate, and only for incompetence, excess of power or violation of law, regulation or contract. -/
def contentiousGroundAdmissible (g : ContentiousGround) : Bool := g != ContentiousGround.other

/-- Source: DL 31095/1940 [anexo2] art. 83 § 1 (vigor 1900-01-01). A decision taken in execution of a municipal deliberation
may be appealed to the câmara within the period for contentious appeal against that deliberation. -/
def appealToCâmaraAllowed (inExecutionOfDeliberation withinDeliberationAppealPeriod : Bool) : Bool :=
  inExecutionOfDeliberation && withinDeliberationAppealPeriod

/-- Source: DL 31095/1940 [anexo2] art. 83 § 3 (vigor 1900-01-01). Hierarchical appeal to the governor civil against the
president's police decisions, within twenty days of `start` (the text does not say what starts it). -/
def hierarchicalAppealInTime (start appealDate : Date) : Bool :=
  decide (start ≤ appealDate) && decide (appealDate ≤ start.addDays 20)

/-! ### Art. 137 n.ºs 16 to 18 -/

/-- Source: DL 31095/1940 [anexo2] art. 137 n.º 16 (vigor 1900-01-01). Annual accounts due by 1 April of the year `y`. -/
def accountsDeadlineAnnual (y : Nat) : Date := ⟨y, 4, 1⟩

/-- Source: DL 31095/1940 [anexo2] art. 137 n.º 16 (vigor 1900-01-01). Accounts after a total renewal of the câmara or
the replacement of a vogal for presumed irregularities are due within 30 days of that day. -/
def accountsDeadlineAfterRenewal (renewalDay : Date) : Date := renewalDay.addDays 30

/-- Source: DL 31095/1940 [anexo2] art. 137 n.º 17 (vigor 1900-01-01). Copies of minutes requested by the Ministério Público
are sent within 48 hours, without need of a despacho. -/
def minutesCopiesInTime (hoursAfterRequest : Nat) : Bool := decide (hoursAfterRequest ≤ 48)

/-- Source: DL 31095/1940 [anexo2] art. 137 n.º 18 (vigor 1900-01-01). The document naming new street names or renumbering is
sent to the land registries within twenty days of the deliberation. -/
def streetNamesSentInTime (deliberation sent : Date) : Bool :=
  decide (deliberation ≤ sent) && decide (sent ≤ deliberation.addDays 20)

/-! ### Arts. 140, 142, 327: treasurers -/

/-- Monthly gratification by the sum of the three yearly revenues (art. 140 § 1): 300$00 up to 300 contos of average,
400$00 above 300 up to 600, 600$00 above 600 up to 1000; none above 1000 (no Fazenda Pública treasurer). -/
def municipalBonus (r1 r2 r3 : Escudos) : Option Escudos :=
  if avgAtMost r1 r2 r3 (300 * conto) then some 300
  else if avgAtMost r1 r2 r3 (600 * conto) then some 400
  else if avgAtMost r1 r2 r3 (1000 * conto) then some 600
  else none

/-- Source: DL 31095/1940 [anexo2] art. 140 § 1 (vigor 1900-01-01). In câmaras whose average ordinary revenue of the last
three years is at most 1000 contos, the Fazenda Pública treasurer takes the treasurer's post as vacancies arise, for the
monthly gratification of `municipalBonus`. -/
def municipalTreasurerByFazenda (r1 r2 r3 : Escudos) : Bool := avgAtMost r1 r2 r3 (1000 * conto)

/-- Source: DL 31095/1940 [anexo2] art. 140 § 1 (vigor 1900-01-01). Gratification of 300$00, 400$00 or 600$00 per month by
revenue band (see `municipalBonus`); a revenue above 1000 contos gives none. -/
def municipalTreasurerGratification (r1 r2 r3 : Escudos) : Option Escudos := municipalBonus r1 r2 r3

/-- Source: DL 31095/1940 [anexo2] art. 327 § único (vigor 1900-01-01). District treasurer functions are exercised by the
Fazenda Pública treasurer of the capital's concelho when average ordinary revenue is at most 3000 contos, with 400$00 (up
to 1200 contos) or 600$00 (above 1200 up to 3000) as gratification. -/
def districtTreasurerGratification (r1 r2 r3 : Escudos) : Option Escudos :=
  if avgAtMost r1 r2 r3 (1200 * conto) then some 400
  else if avgAtMost r1 r2 r3 (3000 * conto) then some 600
  else none

/-- Source: DL 31095/1940 [anexo2] art. 142 § 2 (vigor 1900-01-01). The proposto is provisionally put in charge of the
treasury when the treasurer is impeded for more than 30 days or the post is vacant. -/
def propostoInCharge (impedimentDays : Nat) (vacant : Bool) : Bool := decide (30 < impedimentDays) || vacant

/-- Source: DL 31095/1940 [anexo2] art. 142 § 2 (vigor 1900-01-01). He actually takes over only once the president orders it and
he has given the caução of art. 494; from then on he is paid as treasurer. -/
def propostoAssumes (impedimentDays : Nat) (vacant orderReceived caucaoGiven : Bool) : Bool :=
  propostoInCharge impedimentDays vacant && orderReceived && caucaoGiven

/-- Source: DL 31095/1940 [anexo2] art. 142 § 1 (vigor 1900-01-01). The proposto assists permanently where the treasury's
movement requires; elsewhere he serves (and is paid) only in absences, impediments and vacancy. -/
def propostoServes (movementRequiresPermanent absentOrVacant : Bool) : Bool := movementRequiresPermanent || absentOrVacant

/-- Source: DL 31095/1940 [anexo2] art. 142 § 3 (vigor 1900-01-01). Auxiliaries of the proposto may be appointed, in sufficient
number, only if the proposto is permanent, the movement justifies it and the Minister of the Interior authorises. -/
def auxiliariesMayBeAppointed (propostoPermanent movementJustifies ministerAuthorises : Bool) : Bool :=
  propostoPermanent && movementJustifies && ministerAuthorises

/-- Source: DL 31095/1940 [anexo2] art. 142 § 5 (vigor 1900-01-01). While the proposto holds the treasury, the president may, on
his proposal, name one auxiliary to help permanently or replace him in absences. -/
def auxiliaryNamedWhilePropostoInCharge (propostoHoldsTreasury proposedByProposto : Bool) : Bool :=
  propostoHoldsTreasury && proposedByProposto

/-! ### Art. 149 -/

/-- Source: DL 31095/1940 [anexo2] art. 149 § 1 (vigor 1900-01-01). A municipal doctor not living at the centre of his partido is
notified to settle there within thirty days of the notification; otherwise the post is deemed abandoned. -/
def postAbandoned (notified : Date) (settledOn : Option Date) : Bool :=
  match settledOn with
  | none => true
  | some d => !decide (d ≤ notified.addDays 30)

/-- Source: DL 31095/1940 [anexo2] art. 149 § 2 (vigor 1900-01-01). The Minister may authorise a rural-partido doctor to live
at the concelho seat only on the câmara's proposal, with the delegado de saúde heard, the concordant opinion of the governor
civil and of the commission of art. 145 § 4, and when it eases access and no better delimitation exists. -/
def mayResideAtSeat (cameraProposal delegadoHeard governorConcurs commissionConcurs ruralPartido easesAccess noBetterDelimitation : Bool) : Bool :=
  cameraProposal && delegadoHeard && governorConcurs && commissionConcurs && ruralPartido && easesAccess && noBetterDelimitation

/-! ### Art. 157 -/

inductive Penalty
  | repreensão
  | faxinas (n : Nat)
  | quartosDeServiço (n : Nat)
  | detenção (days : Nat)
  | perdaDeVencimento (days : Nat)
  | prisãoDisciplinar (days : Nat)
  | baixaDeClasse
  | baixaDeServiço

/-- Source: DL 31095/1940 [anexo2] art. 157 § único (vigor 1900-01-01). Disciplinary penalties for firemen soldiers and their
caps: faxinas up to 12, quartos de serviço up to 8, detention up to 20 days, loss of pay up to 30 days, disciplinary prison
up to 30 days; reprimand, reduction of class and discharge have no number. -/
def Penalty.allowed : Penalty → Bool
  | Penalty.repreensão => true
  | Penalty.faxinas n => decide (n ≤ 12)
  | Penalty.quartosDeServiço n => decide (n ≤ 8)
  | Penalty.detenção d => decide (d ≤ 20)
  | Penalty.perdaDeVencimento d => decide (d ≤ 30)
  | Penalty.prisãoDisciplinar d => decide (d ≤ 30)
  | Penalty.baixaDeClasse => true
  | Penalty.baixaDeServiço => true

/-! ### Art. 263 -/

/-- Source: DL 31095/1940 [anexo2] art. 263 (vigor 1900-01-01). A junta de freguesia may contract a fiel de tesoureiro, on the
treasurer's proposal and responsibility, when its annual revenue exceeds 250 contos. -/
def mayContractFiel (annualRevenue : Escudos) (proposedByTreasurer : Bool) : Bool :=
  decide (250 * conto < annualRevenue) && proposedByTreasurer

/-- Source: DL 31095/1940 [anexo2] art. 263 § 2 (vigor 1900-01-01). Employees of parish services are not "funcionários administrativos"
for the Code's age limits, accumulation and retirement rules: those rules apply only to employees who are not parish staff. -/
def subjectToOfficialLimits (isParishServiceEmployee : Bool) : Bool := !isParishServiceEmployee

/-! ### Art. 369 (and the art. 370 paragraph carried in its fragment) -/

/-- Strictly more than two years of domicile (or residence) at `today`. -/
def moreThanTwoYears (since today : Date) : Bool := decide (addYears since 2 < today)

/-- Source: DL 31095/1940 [anexo2] art. 369 (vigor 1900-01-01). A taxpayer in full civil and political rights, domiciled more than
two years in the local authority, may sue in its name to keep or recover its goods or rights, but (§ 1) only if the body
has not sued within three months after receiving the circumstantiated exposition. -/
def popularActionAllowed (taxpayer fullRights : Bool) (domicileSince : Date) (expositionDelivered today : Date)
    (bodySuedOn : Option Date) : Bool :=
  taxpayer && fullRights && moreThanTwoYears domicileSince today
    && decide (addMonths expositionDelivered 3 < today)
    && (match bodySuedOn with
        | none => true
        | some d => decide (addMonths expositionDelivered 3 < d))

/-- Source: DL 31095/1940 [anexo2] art. 369 § 2 (vigor 1900-01-01). The successful plaintiff is reimbursed what he spent, up to
two thirds of the real value of the goods or rights kept or recovered. -/
def reimbursementAllowed (won : Bool) (spent claimed value : Escudos) : Bool :=
  won && decide (claimed ≤ spent) && decide (3 * claimed ≤ 2 * value)

/-- Source: DL 31095/1940 [anexo2] art. 369 (vigor 1900-01-01). (Paragraph "Art 370.º" of the fragment.) In any action where a
corpo administrativo is plaintiff or defendant, a taxpayer resident for more than two years in its area may join as assistant,
exempt from costs and stamp duty. -/
def mayJoinAsAssistant (taxpayer : Bool) (residentSince today : Date) : Bool :=
  taxpayer && moreThanTwoYears residentSince today

/-! ### Arts. 389, 392, 395, 397, 401: baldios -/

inductive UserBase | wholeConcelho | severalFreguesias | oneFreguesia | partOfFreguesia
  deriving DecidableEq, Repr

inductive BaldioKind | municipal | parochial
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 389 (vigor 1900-01-01). A baldio that for at least thirty years has been in the common and
exclusive use of the inhabitants of a concelho or of several of its freguesias is presumed municipal; of one freguesia or a
part of it, parochial. -/
def presumedKind (exclusiveCommonUse : Bool) (users : UserBase) (years : Nat) : Option BaldioKind :=
  if exclusiveCommonUse && decide (30 ≤ years) then
    match users with
    | UserBase.wholeConcelho => some BaldioKind.municipal
    | UserBase.severalFreguesias => some BaldioKind.municipal
    | UserBase.oneFreguesia => some BaldioKind.parochial
    | UserBase.partOfFreguesia => some BaldioKind.parochial
  else none

/-- Source: DL 31095/1940 [anexo2] art. 392 (vigor 1900-01-01). Last day of the public exhibition of the baldios inventory (thirty days). -/
def inventoryExhibitionEnd (start : Date) : Date := start.addDays 30

/-- Source: DL 31095/1940 [anexo2] art. 392 § 1 (vigor 1900-01-01). Appeal to the câmara, within the exhibition period, by a
head of family living in the concelho, an interested junta de freguesia, or a person disputing ownership or possession. -/
def inventoryAppealAdmissible (headOfFamilyResident interestedJunta disputesOwnership : Bool) (start appealDate : Date) : Bool :=
  (headOfFamilyResident || interestedJunta || disputesOwnership)
    && decide (start ≤ appealDate) && decide (appealDate ≤ inventoryExhibitionEnd start)

/-- Source: DL 31095/1940 [anexo2] art. 392 § 3 (vigor 1900-01-01). The appeal is decided within thirty days after the end of the
period to file it. -/
def inventoryAppealDecisionDeadline (start : Date) : Date := (inventoryExhibitionEnd start).addDays 30

/-- Source: DL 31095/1940 [anexo2] art. 392 § 3 (vigor 1900-01-01). The câmara's decision can be appealed contentiously, except
when it concerns ownership or possession of the land, which belongs to the ordinary courts. -/
def contentiousAppealOfInventoryDecision (concernsOwnershipOrPossession : Bool) : Bool := !concernsOwnershipOrPossession

/-- Source: DL 31095/1940 [anexo2] art. 395 (vigor 1900-01-01). The text in the DB has no caput; the three limbs are: (1) baldios so
classified by the administering body, after the official body's opinion, and inscribed in the inventory; (2) baldios released from
common use at the request of at least two thirds of the heads of family using them; (3) baldios abandoned for more than ten years
(not serving common use, or only isolated acts). -/
def art395Case (classifiedAfterOpinionAndInscribed : Bool) (requestingHeads totalHeads : Nat) (requestedToAdministeringBody : Bool)
    (abandonedSince today : Date) (notServingCommonUseOrOnlyIsolatedActs : Bool) : Bool :=
  classifiedAfterOpinionAndInscribed
    || (requestedToAdministeringBody && decide (2 * totalHeads ≤ 3 * requestingHeads))
    || (notServingCommonUseOrOnlyIsolatedActs && decide (addYears abandonedSince 10 < today))

/-- Source: DL 31095/1940 [anexo2] art. 397 (vigor 1900-01-01). Dispensable baldios suited to cultivation and not reserved are divided
into plots of at least one hectare (10 000 m²), let in perpetual lease or sold at auction to heads of family who were co-users for more than one year. -/
def plotAllowed (areaSquareMetres : Nat) : Bool := decide (10000 ≤ areaSquareMetres)

/-- Buyer or lessee of a plot (art. 397): a head of family who was co-user for more than one year. -/
def plotBuyerEligible (headOfFamily : Bool) (usedSince today : Date) : Bool :=
  headOfFamily && decide (addYears usedSince 1 < today)

/-- Source: DL 31095/1940 [anexo2] art. 397 § 2 (vigor 1900-01-01). Until the regulations of § 1 are published, these lands may be
leased for at most six years. -/
def interimLeaseAllowed (regulationsPublished : Bool) (years : Nat) : Bool := !regulationsPublished && decide (years ≤ 6)

/-- Source: DL 31095/1940 [anexo2] art. 401 (vigor 1900-01-01). Afforestable baldios must be afforested within twenty years (from
`start`, which the text does not fix), per the Government's plan, from the body's budget or with State co-funding. -/
def afforestationInTime (start finished : Date) : Bool := decide (finished ≤ addYears start 20)

/-! ### Art. 407 n.º 10 and art. 408 -/

/-- Source: DL 31095/1940 [anexo2] art. 407 n.º 10 (vigor 1977-11-23). The governor civil may grant the staff of the governo civil
leave of up to fifteen days in each year (read as cumulative per person and year). -/
def governorLeaveAllowed (alreadyGrantedThisYear requested : Nat) : Bool := decide (alreadyGrantedThisYear + requested ≤ 15)

inductive Person | natural | legal
  deriving DecidableEq, Repr

inductive Fault | negligence | intent
  deriving DecidableEq, Repr

/-- Maximum coima in escudos: 400 000$00 / 500 000$00 (natural persons, negligence / dolo), 800 000$00 / 1 000 000$00 (legal persons). -/
def maxCoima : Person → Fault → Escudos
  | Person.natural, Fault.negligence => 400000
  | Person.natural, Fault.intent => 500000
  | Person.legal, Fault.negligence => 800000
  | Person.legal, Fault.intent => 1000000

/-- Source: DL 31095/1940 [anexo2] art. 408 § 3 (vigor 1997-07-01). A regulation's coima lies between the legal minimum
(`minLegal`, not in the text) and the maximum of `maxCoima`. -/
def coimaValid (minLegal : Escudos) (p : Person) (f : Fault) (amount : Escudos) : Bool :=
  decide (minLegal ≤ amount) && decide (amount ≤ maxCoima p f)

/-- Source: DL 31095/1940 [anexo2] art. 408 § 5 (vigor 1997-07-01). An order forbidding the offender to frequent public places lasts
2 to 12 months, and only where the frequency or gravity of the offence justifies it and the regulation provides for it. -/
def interdictionValid (regulationProvides justifiedByGravity : Bool) (months : Nat) : Bool :=
  regulationProvides && justifiedByGravity && decide (2 ≤ months) && decide (months ≤ 12)

/-- Source: DL 31095/1940 [anexo2] art. 408 § 1 (vigor 1997-07-01). A district regulation may cover only police matters of the
governor's competence not already governed by a law or general regulation. -/
def districtRegulationAllowed (policeMatterOfGovernor coveredByLawOrGeneralRegulation : Bool) : Bool :=
  policeMatterOfGovernor && !coveredByLawOrGeneralRegulation

/-- Source: DL 31095/1940 [anexo2] art. 408 § 7 (vigor 1997-07-01). Regulations need ratification by the Government and publication in the Diário da República to be in force. -/
def regulationInForce (ratified published : Bool) : Bool := ratified && published

/-- Source: DL 31095/1940 [anexo2] art. 408 § 4 (vigor 1997-07-01). A regulation may order closure of an establishment operating without
the required licences or conditions, until the causes are removed. -/
def closureMayBeOrdered (regulationProvides operatesWithoutLicenceOrConditions : Bool) : Bool :=
  regulationProvides && operatesWithoutLicenceOrConditions

/-! ### Art. 460: requirements for admission to competitions -/

inductive Nationality | byBirth | acquired (yearsSinceAcquisition : Nat) | foreigner

structure Candidate where
  nationality : Nationality
  /-- age in completed years -/
  age : Nat
  /-- already a public or administrative official -/
  official : Bool
  judiciallyInterdicted : Bool
  politicalRightsSuspended : Bool
  physicallyRobust : Bool
  contagiousDisease : Bool
  /-- date of the last smallpox vaccination or attack -/
  lastSmallpoxEvent : Option Date
  tetanusVaccinated : Bool
  militaryDutiesMet : Bool
  criminalRecordClear : Bool
  dismissalPenaltyNotRehabilitated : Bool
  requiredQualification : Bool
  validIdCard : Bool

def Candidate.req1 (c : Candidate) : Bool :=
  match c.nationality with
  | Nationality.byBirth => true
  | Nationality.acquired y => decide (10 ≤ y)
  | Nationality.foreigner => false

def Candidate.req2 (c : Candidate) : Bool := decide (18 ≤ c.age) && (decide (c.age ≤ 35) || c.official)

def Candidate.req3 (c : Candidate) : Bool := !c.judiciallyInterdicted && !c.politicalRightsSuspended

def Candidate.req4 (c : Candidate) (onDate : Date) : Bool :=
  c.physicallyRobust && !c.contagiousDisease && c.tetanusVaccinated
    && (match c.lastSmallpoxEvent with
        | none => false
        | some d => decide (d ≤ onDate) && decide (onDate ≤ addYears d 7))

def Candidate.req6 (c : Candidate) : Bool := c.criminalRecordClear && !c.dismissalPenaltyNotRehabilitated

/-- Source: DL 31095/1940 [anexo2] art. 460 (vigor 1900-01-01). The eight essential requirements for admission: nationality (by birth,
or naturalised/married over ten years ago); age 18 to 35 (no upper limit for officials); not interdicted nor deprived of
political rights; physical fitness, no contagious disease, smallpox vaccination or attack in the last 7 years, tetanus
vaccination; military duties; clean record and no unrehabilitated dismissal penalty; required schooling; valid identity card. -/
def Candidate.admissible (c : Candidate) (onDate : Date) : Bool :=
  c.req1 && c.req2 && c.req3 && c.req4 onDate && c.militaryDutiesMet && c.req6 && c.requiredQualification && c.validIdCard

/-- Source: DL 31095/1940 [anexo2] art. 460 § 1 (vigor 1900-01-01). Unless the notice says otherwise, documents are not required with
the application; the declaration on honour covers requirements 1, 2, 5, 7 and 8 only. -/
def declaredRequirements : List Nat := [1, 2, 5, 7, 8]

/-- Source: DL 31095/1940 [anexo2] art. 460 § 3 (vigor 1900-01-01). Documents are demanded only when appointment is due, in thirty days
from the notice, extendable once, when the failure is not the candidate's fault. -/
def documentDeadline (notice : Date) (extended : Bool) (extensionDays : Nat) : Date :=
  notice.addDays (30 + (if extended then extensionDays else 0))

def mayExtendDocumentDeadline (alreadyExtended notAttributableToCandidate : Bool) : Bool :=
  !alreadyExtended && notAttributableToCandidate

/-- Source: DL 31095/1940 [anexo2] art. 460 § 4 (vigor 1900-01-01). Candidates who are officials at appointment are dispensed from
documents on proof of that status, except the one proving requirement 7. -/
def documentRequired (isOfficialAtAppointment : Bool) (requirement : Nat) : Bool :=
  !isOfficialAtAppointment || requirement == 7

/-- Source: DL 31095/1940 [anexo2] art. 460 § 5 (vigor 1900-01-01). When documents are dispensed under § 1, the application for a
habilitação competition bears, besides stamp duty on the paper, a duty of 50$00. -/
def extraStampDuty (documentsDispensed : Bool) : Escudos := if documentsDispensed then 50 else 0

inductive Sanction | prisonMonths (n : Nat) | fineEscudos (n : Nat)

/-- Source: DL 31095/1940 [anexo2] art. 460 § 6 (vigor 1900-01-01). False declarations: prison up to one year, but only a fine of up
to 1000$00 if negligence is proved. -/
def falseDeclarationSanctionAllowed (negligenceProved : Bool) : Sanction → Bool
  | Sanction.prisonMonths n => !negligenceProved && decide (n ≤ 12)
  | Sanction.fineEscudos n => negligenceProved && decide (n ≤ 1000)

/-! ### Art. 461 -/

/-- Source: DL 31095/1940 [anexo2] art. 461 (vigor 1970-01-01). Where officials may apply, they must be in effective service (not in the
situations of art. 521 n.º 4 or art. 522 b)) and, where relevant, hold a definitive appointment. -/
def officialMayApply (inEffectiveService inExcludedSituation definitiveRelevant definitive : Bool) : Bool :=
  inEffectiveService && !inExcludedSituation && (!definitiveRelevant || definitive)

/-- Years to wait after the `n`-th failure; none once there have been three. -/
def waitYears : Nat → Option Nat
  | 0 => some 0
  | 1 => some 1
  | 2 => some 3
  | _ => none

inductive ContestKind | promotion | habilitation
  deriving DecidableEq, Repr

/-- Source: DL 31095/1940 [anexo2] art. 461 § 1 (vigor 1970-01-01). After one failure in a promotion contest the candidate waits one
year from the last test, after a second failure three years, and after three failures is never admitted again. § 2: same
regime in habilitation contests for candidates who are not yet administrative officials. -/
def mayRetake (kind : ContestKind) (alreadyOfficial : Bool) (failures : Nat) (lastTest today : Date) : Bool :=
  if kind == ContestKind.habilitation && alreadyOfficial then true
  else match waitYears failures with
    | none => false
    | some y => decide (addYears lastTest y < today) || y == 0

/-! ### Theorems -/

/-- Ending the commission after 15 January 1941 does not stop the definitive appointment; ending it on the 15th does. -/
theorem art5_late_end_still_definitive (c : Commission) (d : Date) (h : c.endedOn = some d) (hd : art5Deadline < d)
    (hc : becomesDefinitive { c with endedOn := none } = true) : becomesDefinitive c = true := by
  simp only [becomesDefinitive, h] at *
  have : ¬ d ≤ art5Deadline := by
    intro h2; exact absurd (Nat.lt_of_lt_of_le hd h2) (Nat.lt_irrefl _)
  simp [this] at *
  exact hc

theorem art5_end_on_deadline_blocks (c : Commission) (h : c.endedOn = some art5Deadline) :
    becomesDefinitive c = false := by
  have : decide (art5Deadline ≤ art5Deadline) = true := by decide
  simp [becomesDefinitive, h, this]

/-- The two readings of art. 83: the period has expired and nobody appealed. The literal disjunction still allows the
revocation of a right-creating illegal decision, the "earlier of" reading does not. -/
theorem art83_readings_differ :
    mayChangeDecision false true true false false = false
      ∧ mayChangeDecisionLiteral false true true false false = true := by decide

/-- Where the decision created no rights, the timing flags are irrelevant (always and at any time). -/
theorem art83_no_rights_any_time (o ill w a : Bool) :
    mayChangeDecision o false ill w a = !o := by
  cases o <;> simp [mayChangeDecision]

/-- A decision that creates rights can never be changed by reading B once an appeal was filed. -/
theorem art83_appeal_freezes (o ill w : Bool) : mayChangeDecision o true ill w true = false := by
  cases o <;> simp [mayChangeDecision]

/-- Reading B is never more permissive than the literal reading. -/
theorem art83_B_implies_A (o c i w a : Bool) :
    mayChangeDecision o c i w a = true → mayChangeDecisionLiteral o c i w a = true := by
  cases o <;> cases c <;> cases i <;> cases w <;> cases a <;> simp [mayChangeDecision, mayChangeDecisionLiteral]

/-- The Lisbon/Porto majority (4/5) implies the 3/4 majority for the same numbers: the former is the stricter. -/
theorem art57_lisbon_stricter (v t : Nat) :
    qualifiedMajority Seat.lisboaPorto v t = true → qualifiedMajority Seat.other v t = true := by
  simp only [qualifiedMajority, decide_eq_true_eq]
  omega

/-- With 12 members, Lisbon/Porto needs 10 votes (9 is short of 4/5) but another concelho needs only 9 (3/4). -/
theorem art57_thresholds : qualifiedMajority Seat.lisboaPorto 9 12 = false ∧ qualifiedMajority Seat.lisboaPorto 10 12 = true
    ∧ qualifiedMajority Seat.other 9 12 = true ∧ qualifiedMajority Seat.other 8 12 = false := by decide

/-- If all obligatory services exist, neither majority nor veto matters. -/
theorem art57_obligatory_first (s : Seat) (v t : Nat) (c : Bool) (veto : Option Nat) :
    facultativeWorkEffective true s v t c veto = true := by
  simp [facultativeWorkEffective]

/-- Otherwise a veto on or before day 30 stops the work however large the majority. -/
theorem art57_veto_blocks (s : Seat) (v t n : Nat) (hn : n ≤ 30) :
    facultativeWorkEffective false s v t true (some n) = false := by
  have : ¬ 30 < n := by omega
  simp [facultativeWorkEffective, executory, this]

/-- The municipal gratification never decreases as revenue grows (where it exists). -/
theorem municipalBonus_monotone (a b c a' b' c' g g' : Int) (h : a + b + c ≤ a' + b' + c')
    (h1 : municipalBonus a b c = some g) (h2 : municipalBonus a' b' c' = some g') : g ≤ g' := by
  simp only [municipalBonus, avgAtMost, conto, decide_eq_true_eq] at h1 h2
  simp only [Int.reduceMul] at h1 h2
  by_cases p1 : a + b + c ≤ 900000 <;> by_cases p2 : a + b + c ≤ 1800000 <;> by_cases p3 : a + b + c ≤ 3000000 <;>
  by_cases q1 : a' + b' + c' ≤ 900000 <;> by_cases q2 : a' + b' + c' ≤ 1800000 <;> by_cases q3 : a' + b' + c' ≤ 3000000 <;>
  simp [p1, p2, p3, q1, q2, q3] at h1 h2 <;> subst h1 h2 <;> first | omega | decide

/-- The district gratification never decreases as revenue grows (where it exists). -/
theorem districtBonus_monotone (a b c a' b' c' g g' : Int) (h : a + b + c ≤ a' + b' + c')
    (h1 : districtTreasurerGratification a b c = some g) (h2 : districtTreasurerGratification a' b' c' = some g') : g ≤ g' := by
  simp only [districtTreasurerGratification, avgAtMost, conto, decide_eq_true_eq] at h1 h2
  simp only [Int.reduceMul] at h1 h2
  by_cases p1 : a + b + c ≤ 3600000 <;> by_cases p2 : a + b + c ≤ 9000000 <;>
  by_cases q1 : a' + b' + c' ≤ 3600000 <;> by_cases q2 : a' + b' + c' ≤ 9000000 <;>
  simp [p1, p2, q1, q2] at h1 h2 <;> subst h1 h2 <;> first | omega | decide

/-- The municipal gratification exists exactly when the Fazenda Pública treasurer is entitled to take the post. -/
theorem municipalBonus_iff_fazenda (a b c : Int) :
    (municipalBonus a b c).isSome = municipalTreasurerByFazenda a b c := by
  simp only [municipalBonus, municipalTreasurerByFazenda, avgAtMost, conto, Int.reduceMul]
  by_cases p1 : a + b + c ≤ 900000 <;> by_cases p2 : a + b + c ≤ 1800000 <;> by_cases p3 : a + b + c ≤ 3000000 <;>
  simp [p1, p2, p3] <;> omega

/-- Edge: exactly 1000 contos in each of the three years still falls in the 600$00 band. -/
theorem municipalBonus_edge :
    municipalBonus (1000 * conto) (1000 * conto) (1000 * conto) = some 600
      ∧ municipalBonus (1000 * conto) (1000 * conto) (1000 * conto + 1) = none := by decide

/-- Impediment of exactly 30 days is not enough; 31 is, and a vacancy always is. -/
theorem proposto_threshold : propostoInCharge 30 false = false ∧ propostoInCharge 31 false = true
    ∧ propostoInCharge 0 true = true := by decide

theorem proposto_needs_order_and_caucao (d : Nat) (v : Bool) :
    propostoAssumes d v false true = false ∧ propostoAssumes d v true false = false := by
  simp [propostoAssumes]

/-- Settling on exactly the thirtieth day after notification avoids abandonment; one day later does not. -/
theorem abandonment_edge :
    postAbandoned ⟨2000, 1, 1⟩ (some ⟨2000, 1, 31⟩) = false ∧ postAbandoned ⟨2000, 1, 1⟩ (some ⟨2000, 2, 1⟩) = true := by decide

/-- Every numeric penalty has an upper bound: faxinas beyond 12, quartos beyond 8, detention beyond 20 days, and
loss of pay or disciplinary prison beyond 30 days are not allowed. -/
theorem penalty_bounds (n : Nat) :
    (Penalty.faxinas n).allowed = true ↔ n ≤ 12 := by simp [Penalty.allowed]

theorem penalty_bounds' (n : Nat) :
    ((Penalty.quartosDeServiço n).allowed = true ↔ n ≤ 8)
    ∧ ((Penalty.detenção n).allowed = true ↔ n ≤ 20)
    ∧ ((Penalty.perdaDeVencimento n).allowed = true ↔ n ≤ 30)
    ∧ ((Penalty.prisãoDisciplinar n).allowed = true ↔ n ≤ 30) := by simp [Penalty.allowed]

/-- A fiel is allowed only above 250 contos; exactly 250 contos is not enough. -/
theorem fiel_edge : mayContractFiel (250 * conto) true = false ∧ mayContractFiel (250 * conto + 1) true = true := by decide

/-- Reimbursement can never exceed the expenses actually made nor two thirds of the value. -/
theorem reimbursement_bounded (spent claimed value : Int) (h : reimbursementAllowed true spent claimed value = true) :
    claimed ≤ spent ∧ 3 * claimed ≤ 2 * value := by
  simp [reimbursementAllowed] at h
  exact h

/-- A taxpayer who sues exactly three months after the exposition, or whose domicile is exactly two years old, is too early. -/
theorem popular_action_edges :
    popularActionAllowed true true ⟨2020, 1, 1⟩ ⟨2024, 1, 10⟩ ⟨2024, 4, 10⟩ none = false
    ∧ popularActionAllowed true true ⟨2020, 1, 1⟩ ⟨2024, 1, 10⟩ ⟨2024, 4, 11⟩ none = true
    ∧ popularActionAllowed true true ⟨2022, 4, 11⟩ ⟨2024, 1, 10⟩ ⟨2024, 4, 11⟩ none = false
    ∧ popularActionAllowed true true ⟨2022, 4, 10⟩ ⟨2024, 1, 10⟩ ⟨2024, 4, 11⟩ none = true
    ∧ popularActionAllowed true true ⟨2020, 1, 1⟩ ⟨2024, 1, 10⟩ ⟨2024, 4, 11⟩ (some ⟨2024, 4, 10⟩) = false := by decide

/-- Below thirty years there is no presumption, and beyond it age is irrelevant. -/
theorem presumption_thirty_years (u : UserBase) (y : Nat) (hy : 30 ≤ y) :
    presumedKind true u y = presumedKind true u 30 := by
  cases u <;> simp [presumedKind, hy]

theorem no_presumption_below_thirty (u : UserBase) (y : Nat) (hy : y < 30) : presumedKind true u y = none := by
  simp [presumedKind]
  omega

/-- The appeal against the inventory must be filed inside the exhibition and the decision falls due sixty days after it starts. -/
theorem inventory_calendar :
    inventoryAppealDecisionDeadline ⟨2000, 1, 1⟩ = ⟨2000, 3, 1⟩
    ∧ inventoryAppealAdmissible true false false ⟨2000, 1, 1⟩ ⟨2000, 1, 31⟩ = true
    ∧ inventoryAppealAdmissible true false false ⟨2000, 1, 1⟩ ⟨2000, 2, 1⟩ = false := by decide +kernel

/-- A plot is allowed from exactly one hectare. -/
theorem plot_edge : plotAllowed 9999 = false ∧ plotAllowed 10000 = true := by decide

/-- Interim lease: never beyond six years and never once regulations exist. -/
theorem interim_lease_edge : interimLeaseAllowed false 6 = true ∧ interimLeaseAllowed false 7 = false
    ∧ interimLeaseAllowed true 1 = false := by decide

/-- The coima ceilings are ordered: legal persons above natural persons, intent above negligence. -/
theorem coima_maxima_ordered :
    (∀ f, maxCoima Person.natural f < maxCoima Person.legal f)
    ∧ (∀ p, maxCoima p Fault.negligence < maxCoima p Fault.intent) := by
  constructor <;> intro x <;> cases x <;> decide

/-- A coima can be set only if the legal minimum does not exceed the ceiling. -/
theorem coima_empty_if_min_above (m : Int) (p : Person) (f : Fault) (h : maxCoima p f < m) (a : Int) :
    coimaValid m p f a = false := by
  unfold coimaValid
  by_cases h1 : m ≤ a
  · have : ¬ a ≤ maxCoima p f := fun hh => Int.lt_irrefl _ (Int.lt_of_lt_of_le h (Int.le_trans h1 hh))
    simp [h1, this]
  · simp [h1]

/-- Interdiction: 1 month and 13 months are out, 2 and 12 are in. -/
theorem interdiction_edge :
    interdictionValid true true 1 = false ∧ interdictionValid true true 2 = true
    ∧ interdictionValid true true 12 = true ∧ interdictionValid true true 13 = false := by decide

/-- Over thirty-five, a non-official is never admissible; an official over thirty-five can be (but under 18 never). -/
theorem age_rules (c : Candidate) (d : Date) :
    (35 < c.age → c.official = false → c.admissible d = false)
    ∧ (c.age < 18 → c.admissible d = false) := by
  constructor
  · intro h1 h2
    have : ¬ c.age ≤ 35 := by omega
    simp [Candidate.admissible, Candidate.req2, this, h2]
  · intro h1
    have : ¬ 18 ≤ c.age := by omega
    simp [Candidate.admissible, Candidate.req2, this]

/-- Naturalised or married-in Portuguese need ten years; nine are not enough. -/
theorem nationality_ten_years : (Candidate.req1 ⟨Nationality.acquired 9, 0, false, false, false, false, false, none, false, false, false, false, false, false⟩) = false
    ∧ (Candidate.req1 ⟨Nationality.acquired 10, 0, false, false, false, false, false, none, false, false, false, false, false, false⟩) = true := by decide

/-- The sworn declaration of § 1 does not cover requirements 3, 4 and 6 (those are checked from documents only at appointment). -/
theorem declaration_gap : 3 ∉ declaredRequirements ∧ 4 ∉ declaredRequirements ∧ 6 ∉ declaredRequirements := by decide

/-- Only an extension once is possible. -/
theorem extension_once (n : Bool) : mayExtendDocumentDeadline true n = false := by
  simp [mayExtendDocumentDeadline]

/-- The penalties of § 6 are mutually exclusive: prison only without proven negligence, a fine only with it. -/
theorem false_declaration_exclusive (b : Bool) (m n : Nat) :
    ¬ (falseDeclarationSanctionAllowed b (Sanction.prisonMonths m) = true
        ∧ falseDeclarationSanctionAllowed b (Sanction.fineEscudos n) = true) := by
  cases b <;> simp [falseDeclarationSanctionAllowed]

/-- Waiting time is non-decreasing in the number of failures, and after three failures there is no way back. -/
theorem waitYears_monotone (n m a b : Nat) (h : n ≤ m) (h1 : waitYears n = some a) (h2 : waitYears m = some b) : a ≤ b := by
  match n, m with
  | 0, 0 | 0, 1 | 0, 2 | 1, 1 | 1, 2 | 2, 2 => simp [waitYears] at h1 h2; omega
  | 0, k+3 | 1, k+3 | 2, k+3 => simp [waitYears] at h2
  | 1, 0 | 2, 0 | 2, 1 => omega
  | k+3, _ => simp [waitYears] at h1

theorem three_failures_final (kind : ContestKind) (f : Nat) (hf : 3 ≤ f) (l t : Date) :
    mayRetake kind false f l t = false := by
  have : ∃ k, f = k + 3 := ⟨f - 3, by omega⟩
  obtain ⟨k, rfl⟩ := this
  cases kind <;> simp [mayRetake, waitYears]

/-- After a second failure the candidate waits three years; a day before the third anniversary is still too early. -/
theorem second_failure_wait :
    mayRetake ContestKind.promotion true 2 ⟨2000, 6, 1⟩ ⟨2003, 6, 1⟩ = false
    ∧ mayRetake ContestKind.promotion true 2 ⟨2000, 6, 1⟩ ⟨2003, 6, 2⟩ = true := by decide

end Law.Acts.DL_31095_1940.P001
