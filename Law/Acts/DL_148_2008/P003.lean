import Law.Common
import Law.Prazos.Counting

/-!
# DL 148/2008 (medicamentos veterinários), part 3: autovaccines, clinical trials, pharmacovigilance deadlines,
# accessory sanctions, prescription pads, archive, reclassification, blood banks, transitional rules, entry into force
(arts. 92, 99, 109, 110, 112, 115, 119, 124, 127, 128, 129, 132)

## Articles formalized
92 n.os 2-11 (production of autovaccines and herd vaccines: conditions, exceptional authorisation, records and
three-year retention, half-yearly notification, who may receive and administer, adverse-reaction notification, labelling,
14-day tacit approval), 99 (clinical trials: authorisation, content of the application, 30-day decision, suspension and
revocation, three-year retention), 109 n.º 1 d) (15-day communication of serious reactions), 110 (marketing-authorisation
holder: duties, 15-day notification, schedule of periodic safety reports, reference-member-state cases, prior notice of
public communications), 112 n.º 4 (veterinarians' 15-day notification), 115 (accessory sanctions, two-year cap),
119 n.os 3 and 5 (who may print pads and booklets; five-day notice of loss), 124 n.os 2-4 (archive: return or destruction,
30-day window, electronic copy), 127 (reclassification by 31 December 2011 or lapse), 128 (blood banks: authorisation,
application content, labelling, supply, five-year record), 129 (90 days to apply; pending requests), 132 (entry into force
60 days after publication).

## Modelling choices and readings
* Periods in days: «Salvo disposição em contrário, todos os prazos previstos no presente
  decreto-lei são fixados em dias consecutivos e contados nos termos do disposto no artigo 279.º
  do Código Civil» (art. 122 n.º 4). The day of the trigger is not counted (CC art. 279 b)). An act
  is in time on the last day, and the period has elapsed on the next.
* All of them are for an act and end on `actEnd`: an end on a Sunday or a holiday moves to the first
  working day (CC art. 279 e)), and a Saturday counts as one. The 15 days of arts. 109, 110 and 112
  are two weeks (d)); counted to the letter, they end one day later. The fixed dates of art. 92
  n.º 6 move in the same way. That of art. 127 n.º 1 was a Saturday and does not. The calendar is
  the national one.
* Art. 132: published in DR 145/2008 Série I of 2008-07-29 (date shown by the DB); "entra em vigor no prazo de 60 dias
  após a data da sua publicação" is read as entry on the day `publication + 60` (2008-09-27). Arts. 124 n.º 3 and 129 n.º 1
  count from that date.
* Facts left to judgment ("motivos excepcionais", "justificação médico-veterinária", "gravidade", "culpa") are Bool inputs.
* Art. 92 n.º 2: the conditions a)-e) are cumulative with authorisation of the laboratory (n.º 12: arts. 36 to 39, not
  re-encoded here; the caller says whether the laboratory is authorised).
* Art. 92 n.º 6: "semestralmente e até 30 de Junho e 31 de Dezembro" is read as: information about vaccines supplied in the
  first half of a year is notified by 30 June, about the second half by 31 December.
* Art. 92 n.º 11: the 14 days run from the receipt of the request (the statute names no trigger; the caller supplies it).
  Tacit approval happens only when, within the 14 days, DGV neither asked for further elements nor expressly refused.
* Art. 92 n.º 5, art. 99 n.º 8, art. 128 n.º 8: retention periods run from a trigger the statute does not name; the caller
  supplies it (production, end of the trial, supply).
* Art. 99 n.º 5: the 30 days are counted from a date supplied by the caller (the statute does not say from what).
* Art. 110 n.º 1 c): "graves inesperadas ou de reacções adversas em seres humanos" is read as (serious and unexpected) or
  (in humans); transmission of an infectious agent is a further, independent trigger. Art. 110 n.º 1 b) covers serious or
  human reactions without an "unexpected" requirement. "Imediatamente, ou no prazo máximo de 15 dias" is read as a
  15-day maximum from knowledge.
* Art. 110 n.º 2: with `M` the start of marketing, the half-yearly regime runs from the grant until `M + 2 years`
  (or, before marketing starts, until it starts), the annual regime for the two following years, then reports are due
  only on request and at renewal, then every three years from renewal. Dates are advanced with clamping of the day.
* Art. 115 n.º 2: "alíneas b) e seguintes" are b) to f); seizure (a) has no limit in time.
* Art. 119 n.º 5: "no prazo máximo de cinco dias" runs from the occurrence, supplied by the caller.
* Art. 124 n.º 2: the "prazo fixado para o efeito" is a date supplied by DGV.
* Art. 127 n.º 1: the AIM lapses at the end of 31 December 2011 if no request was made by that day.
* Art. 128 n.º 8: the DB text refers to "alíneas a), b), c) e d) do n.º 4"; n.º 4 has no alíneas and the list a)-d) that
  fits (name or nature of content, donor, blood group, collection date) is in n.º 5. It is read as n.º 5.

## Findings
None. (The cross-reference in art. 128 n.º 8 is a drafting slip with an evident reading, recorded above.)

## Left out
Art. 92 n.os 1 (revoked), 3 beyond the Bool of exceptional authorisation, 4 (content of the request is "considerados
necessários pelo requerente"), 12-14 (references and despacho); art. 99 n.os 4 (a period "fixado" by DGV), 6; art. 109
n.º 1 a)-c), e)-m) and n.º 2 (activities of the system); art. 110 n.os 4-5, 7-8; art. 112 n.os 1-3 (technical norms by
reference); art. 115 n.º 1 choice of sanctions; art. 119 n.os 1, 2, 4 (approval and price by portaria/despacho); art. 124
n.º 1; art. 127 n.os 2-3 (only the Bool for early reclassification is encoded); art. 128 n.os 4, 6, 9. Art. 116 is triaged.
-/

namespace Law.Acts.DL_148_2008.P003

open Law
open Law.Prazos (ccEnd ccOpen pt roll)

/-! ## Helpers -/

/-- Last day of a period of `n` days for an act, counted from `trigger`: an end on a Sunday or a
holiday moves to the first working day.

Source: DL 148/2008 [decreto] art. 122 n.º 4 (vigor 2009-10-29).

Source: DL 47344/1966 [anexo] arts. 279 and 296 (vigor 1900-01-01). -/
def actEnd (trigger : Date) (n : Nat) : Date := Date.ofDays (ccEnd pt trigger.toDays n)

/-- A period ending on `last` has elapsed once today is strictly after `last`. -/
def elapsed (last today : Date) : Bool := decide (last < today)

/-- Date `k` years later; the day is clamped to the length of the target month. -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- An act on `done` is within a period of `n` days from `trigger` (on or before its last day). -/
def withinDays (trigger done : Date) (n : Nat) : Bool := decide (done ≤ actEnd trigger n)

/-- A record kept from `start` until `disposal` satisfies a minimum retention of `years` years. -/
def retainedAtLeast (start disposal : Date) (years : Nat) : Bool := decide (addYears start years ≤ disposal)

/-! ## Art. 132: entry into force -/

/-- Date of publication in Diário da República (Série I, n.º 145/2008). -/
def publication : Date := ⟨2008, 7, 29⟩

/-- Source: DL 148/2008 [decreto] art. 132 (vigor 1900-01-01). The decree-law enters into force 60 days after the date of
its publication. -/
def entryIntoForce : Date := publication.addDays 60

/-! ## Art. 92: autovaccines and herd vaccines -/

/-- Facts for the production conditions of art. 92 n.º 2. -/
structure ProductionFacts where
  /-- Laboratory previously authorised by the director-general under n.º 12. -/
  laboratoryAuthorised : Bool
  /-- a) An authorised immunological veterinary medicine gives adequate protection against the disease or purpose. -/
  adequateAuthorisedProductExists : Bool
  /-- b) A veterinary requisition accompanied by the material for isolating the agent was presented. -/
  requisitionWithIsolationMaterial : Bool
  /-- c) The vaccine is prepared from a virus. -/
  preparedFromVirus : Bool
  /-- d) The raw materials conform to national or Community rules. -/
  rawMaterialsConform : Bool
  /-- e) It is prepared from agents of diseases under eradication and control plans. -/
  agentUnderEradicationPlan : Bool

/-- Source: DL 148/2008 [decreto] art. 92 n.º 2 a)-e) (vigor 2009-10-29). Autovaccines and herd vaccines may be produced only in an
authorised laboratory and if no adequate authorised product exists, a requisition with isolation material was presented, they are not
made from viruses, the raw materials conform and they are not made from agents under eradication or control plans. -/
def mayProduce (f : ProductionFacts) : Bool :=
  f.laboratoryAuthorised && !f.adequateAuthorisedProductExists && f.requisitionWithIsolationMaterial
    && !f.preparedFromVirus && f.rawMaterialsConform && !f.agentUnderEradicationPlan

/-- Source: DL 148/2008 [decreto] art. 92 n.º 3 (vigor 2009-10-29). For exceptional reasons the director-general may authorise (a) production and
use of vaccines different from those of the section, or (b) use of vaccines produced in another member state, in both cases on
veterinary justification (duly grounded for b). The Bool `directorGeneralAuthorises` is the exercise of that discretion. -/
def exceptionallyPermitted (exceptionalReasons directorGeneralAuthorises vetJustification : Bool) : Bool :=
  exceptionalReasons && directorGeneralAuthorises && vetJustification

/-- Source: DL 148/2008 [decreto] art. 92 n.º 3 (vigor 2009-10-29). A production or use is lawful when the n.º 2 conditions hold or the director-general
has authorised it as an exception. -/
def productionOrUseLawful (f : ProductionFacts) (exceptionGranted : Bool) : Bool := mayProduce f || exceptionGranted

/-- Items of the register kept by an LPVR under art. 92 n.º 5. -/
structure VaccineRecord where
  vetIdentified : Bool
  analysisBulletin : Bool
  dosesOrQuantity : Bool
  composition : Bool
  posologyAndRoute : Bool
  holderAndHoldingAddress : Bool
  deliveryDate : Bool

/-- Source: DL 148/2008 [decreto] art. 92 n.º 5 a)-g) (vigor 2009-10-29). A register entry is complete only if it has all seven items. -/
def recordComplete (r : VaccineRecord) : Bool :=
  r.vetIdentified && r.analysisBulletin && r.dosesOrQuantity && r.composition && r.posologyAndRoute
    && r.holderAndHoldingAddress && r.deliveryDate

/-- Source: DL 148/2008 [decreto] art. 92 n.º 5 (vigor 2009-10-29). The sample of the isolated agent, the copy of the requisition and the register are kept
for at least three years from `start` (supplied by the caller); `disposal` is the date they are discarded. -/
def recordsRetentionOk (start disposal : Date) : Bool := retainedAtLeast start disposal 3

/-- Source: DL 148/2008 [decreto] art. 92 n.º 6 (vigor 2009-10-29). Half-yearly notification to DGV: information on a supply made on `d` is due by 30 June
(first half) or 31 December (second half) of that year. -/
def semesterDeadline (d : Date) : Date := if d.m ≤ 6 then ⟨d.y, 6, 30⟩ else ⟨d.y, 12, 31⟩

/-- Source: DL 148/2008 [decreto] art. 92 n.º 6 (vigor 2009-10-29). The notification of a supply made on `supplied` is on time if made by the semester deadline. -/
def semesterNotificationOnTime (supplied notified : Date) : Bool :=
  decide (notified.toDays ≤ roll (ccOpen pt) (semesterDeadline supplied).toDays)

/-- Who receives a vaccine and where it is given, art. 92 n.º 7. -/
structure Supply where
  toRequestingVet : Bool
  toPersonNamedInRequisition : Bool
  administeredOnSameHolding : Bool

/-- Source: DL 148/2008 [decreto] art. 92 n.º 7 (vigor 2009-10-29). Supply only to the requesting veterinarian or to the person he indicates in the requisition
(or an annexed declaration), and administration only to animals of the same holding. -/
def supplyLawful (s : Supply) : Bool :=
  (s.toRequestingVet || s.toPersonNamedInRequisition) && s.administeredOnSameHolding

/-- Source: DL 148/2008 [decreto] art. 92 n.º 8 (vigor 2009-10-29). Administration only by the veterinarian or under his direct responsibility. -/
def administrationLawful (byVet underVetDirectResponsibility : Bool) : Bool := byVet || underVetDirectResponsibility

/-- Source: DL 148/2008 [decreto] art. 92 n.º 9 (vigor 2009-10-29). The administering veterinarian must notify both the LPVR and DGV of any suspected adverse
reaction or other information from use; the duty is met only if both were notified. -/
def adverseReactionDutyMet (suspicionOrInformation notifiedLPVR notifiedDGV : Bool) : Bool :=
  !suspicionOrInformation || (notifiedLPVR && notifiedDGV)

/-- Items of the label under art. 92 n.º 10. -/
structure VaccineLabel where
  /-- a) The words «Autovacina ou vacina de rebanho», according to the case. -/
  typeMention : Bool
  analysisNumbers : Bool
  targetSpeciesAndRoutes : Bool
  /-- d) Name of the animal holder and destination holding, if applicable (true if not applicable). -/
  holderAndHoldingIfApplicable : Bool
  storageAndDisposalPrecautions : Bool
  volume : Bool
  expiry : Bool
  /-- h) The words «Uso veterinário», prominently. -/
  veterinaryUseProminent : Bool
  lpvrHolderAndAuthorisationNumber : Bool

/-- Source: DL 148/2008 [decreto] art. 92 n.º 10 a)-i) (vigor 2009-10-29). The label must contain at least all nine mentions. -/
def labelComplete (l : VaccineLabel) : Bool :=
  l.typeMention && l.analysisNumbers && l.targetSpeciesAndRoutes && l.holderAndHoldingIfApplicable
    && l.storageAndDisposalPrecautions && l.volume && l.expiry && l.veterinaryUseProminent
    && l.lpvrHolderAndAuthorisationNumber

/-- Source: DL 148/2008 [decreto] art. 92 n.º 11 (vigor 2009-10-29). The request of n.º 4 is tacitly granted if, within 14 days of receipt, DGV neither asked for
further elements nor expressly refused (the refusal must be reasoned). `asked` and `refused` are the dates, if any, of those acts.
Only after the 14 days have elapsed. -/
def tacitlyGranted (received today : Date) (asked refused : Option Date) : Bool :=
  elapsed (actEnd received 14) today
    && !(asked.any fun a => withinDays received a 14)
    && !(refused.any fun r => withinDays received r 14)

/-- Source: DL 148/2008 [decreto] art. 92 n.º 13 (vigor 2009-10-29). The authorisations of the section may be granted subject to specific obligations; the authorisation
is effective only if all such conditions imposed are met. -/
def authorisationEffective (granted conditionsImposed conditionsMet : Bool) : Bool :=
  granted && (!conditionsImposed || conditionsMet)

/-! ## Art. 99: clinical trials in animals -/

/-- Content of an application for a clinical trial, art. 99 n.º 2 a)-h) and n.º 3 a)-b). -/
structure TrialApplication where
  applicantAndEvidence : Bool
  scientificJustification : Bool
  objectives : Bool
  sponsorMonitorInvestigator : Bool
  responsibleVet : Bool
  animalProtectionConditions : Bool
  placesStaffAnimalsSchedule : Bool
  experimentalProductInformation : Bool
  protocolOnDGVForm : Bool
  responsibilityStatementOfDAndE : Bool

/-- Source: DL 148/2008 [decreto] art. 99 n.os 2 and 3 (vigor 1900-01-01). The application is complete only if it has the ten items of n.º 2 a)-h) and n.º 3 a)-b). -/
def trialApplicationComplete (a : TrialApplication) : Bool :=
  a.applicantAndEvidence && a.scientificJustification && a.objectives && a.sponsorMonitorInvestigator
    && a.responsibleVet && a.animalProtectionConditions && a.placesStaffAnimalsSchedule
    && a.experimentalProductInformation && a.protocolOnDGVForm && a.responsibilityStatementOfDAndE

/-- Source: DL 148/2008 [decreto] art. 99 n.º 1 (vigor 1900-01-01). A clinical trial in animals may be carried out only with the authorisation of the
director-general of Veterinary, which is no longer in force once suspended or revoked (n.º 7). -/
def mayConductTrial (authorised suspendedOrRevoked : Bool) : Bool := authorised && !suspendedOrRevoked

/-- Source: DL 148/2008 [decreto] art. 99 n.º 5 (vigor 1900-01-01). The decision is notified within 30 days (from `start`, supplied by the caller), and a
favourable decision must state the conditions and deadlines of the trial. -/
def decisionNotificationOk (start notified : Date) (favourable statesConditionsAndDeadlines : Bool) : Bool :=
  withinDays start notified 30 && (!favourable || statesConditionsAndDeadlines)

/-- Source: DL 148/2008 [decreto] art. 99 n.º 7 (vigor 1900-01-01). DGV suspends or revokes the authorisation when situations collide with its conditions or
others whose gravity so determines. -/
def mustSuspendOrRevoke (collidesWithConditions gravitySoDetermines : Bool) : Bool :=
  collidesWithConditions || gravitySoDetermines

/-- Source: DL 148/2008 [decreto] art. 99 n.º 8 (vigor 1900-01-01). The applicant keeps all records on the trials and the animals (species, identification,
origin, arrival date) for at least three years from `start` (supplied by the caller). -/
def trialRecordsRetentionOk (start disposal : Date) : Bool := retainedAtLeast start disposal 3

/-! ## Pharmacovigilance: arts. 109, 110, 112 -/

/-- Characteristics of a suspected adverse reaction. -/
structure Reaction where
  serious : Bool
  unexpected : Bool
  inHumans : Bool
  infectiousAgentTransmission : Bool

/-- Where a reaction occurred. -/
inductive Place where
  | portugal
  | otherMemberState
  | thirdCountry
  deriving DecidableEq, Repr

/-- Source: DL 148/2008 [decreto] art. 109 n.º 1 d) (vigor 2009-10-29). The System communicates to the Agency, the other member states and the AIM holder
every notification of a suspected serious adverse reaction or reaction in humans that occurred in national territory, within 15
days of receiving the notification (`received`). `communicated` is the date of communication. -/
def systemCommunicationOnTime (r : Reaction) (received communicated : Date) : Bool :=
  !(r.serious || r.inHumans) || withinDays received communicated 15

/-- Source: DL 148/2008 [decreto] art. 110 n.º 1 b) and c) (vigor 2009-10-29). The AIM holder must record and notify DGV of: (b) serious or human reactions
in Portugal; (c) serious and unexpected, or human, reactions in a third country, and suspected transmission of an infectious agent.
Reactions in other member states are only to be recorded (a), and notified under n.º 3 in the cases there. -/
def mustNotifyDGV (p : Place) (r : Reaction) : Bool :=
  match p with
  | .portugal => r.serious || r.inHumans
  | .thirdCountry => (r.serious && r.unexpected) || r.inHumans || r.infectiousAgentTransmission
  | .otherMemberState => false

/-- Source: DL 148/2008 [decreto] art. 110 n.º 1 c) (vigor 2009-10-29). For reactions in a third country the Agency must be notified as well as DGV. -/
def mustNotifyAgency (p : Place) (r : Reaction) : Bool :=
  match p with
  | .thirdCountry => mustNotifyDGV p r
  | _ => false

/-- Source: DL 148/2008 [decreto] art. 110 n.º 1 b) and c) (vigor 2009-10-29). The notification is "imediatamente, ou no prazo máximo de 15 dias" from the
holder's knowledge. -/
def holderNotificationOnTime (p : Place) (r : Reaction) (knowledge notified : Date) : Bool :=
  !mustNotifyDGV p r || withinDays knowledge notified 15

/-- Source: DL 148/2008 [decreto] art. 110 n.º 1 f) (vigor 2009-10-29). A veterinarian responsible for pharmacovigilance, resident in the Community, must be
available permanently and continuously. -/
def pharmacovigilanceVetOk (permanentlyAvailable residentInCommunity : Bool) : Bool :=
  permanentlyAvailable && residentInCommunity

/-- Source: DL 148/2008 [decreto] art. 110 n.os 3 and 4 (vigor 2009-10-29). When DGV is reference member state for a high-technology (biotechnology), mutual
recognition or decentralised product, or one referred to the Agency because of a risk to animal or public health, the holder also
notifies serious and human reactions in any member state, and DGV analyses and follows them up. -/
def holderMustNotifyMemberStateReaction (dgvIsReference highTech mutualOrDecentralised referredToAgency : Bool)
    (r : Reaction) : Bool :=
  dgvIsReference && (highTech || mutualOrDecentralised || referredToAgency) && (r.serious || r.inHumans)

/-- Number of months between periodic safety reports required at a given moment, art. 110 n.º 2, if any. -/
def reportIntervalMonths (grant : Date) (marketing renewal : Option Date) (today : Date) : Option Nat :=
  match renewal with
  | some rn =>
      if rn ≤ today then some 36
      else
        match marketing with
        | none => some 6
        | some m =>
            if today < addYears m 2 then some 6
            else if today < addYears m 4 then some 12
            else none
  | none =>
      if today < grant then none
      else
        match marketing with
        | none => some 6
        | some m =>
            if today < addYears m 2 then some 6
            else if today < addYears m 4 then some 12
            else none

/-- Source: DL 148/2008 [decreto] art. 110 n.º 2 a)-e) (vigor 2009-10-29). Periodic safety reports are due immediately on request; half-yearly from the grant
until marketing starts or two years after it starts; yearly for the following two years; at renewal; and every three years from renewal.
This returns the interval, in months, of the regular reports in force on `today` (`none` if none is due on a schedule). -/
def periodicReportInterval (grant : Date) (marketing renewal : Option Date) (today : Date) : Option Nat :=
  if today < grant then none else reportIntervalMonths grant marketing renewal today

/-- Source: DL 148/2008 [decreto] art. 110 n.º 2 a) (vigor 2009-10-29). A periodic safety report must be presented immediately after DGV's request. -/
def reportOnRequestDue (requested : Bool) : Bool := requested

/-- Source: DL 148/2008 [decreto] art. 110 n.º 2 d) (vigor 2009-10-29). A periodic safety report is also due on the occasion of renewal of the AIM. -/
def reportDueAtRenewal (renewalRequested : Bool) : Bool := renewalRequested

/-- Source: DL 148/2008 [decreto] art. 110 n.os 6 and 7 (vigor 2009-10-29). The holder may inform the general public on pharmacovigilance only after prior
notice to DGV and if the information is objective and not misleading (`objectiveAndNotMisleading` is a judgment). -/
def publicCommunicationAllowed (priorNoticeToDGV objectiveAndNotMisleading : Bool) : Bool :=
  priorNoticeToDGV && objectiveAndNotMisleading

/-- Source: DL 148/2008 [decreto] art. 112 n.º 4 (vigor 2009-10-29). Veterinarians and other animal-health professionals must notify DGV or the holder of
a suspected adverse reaction (serious, unexpected or in humans included), on paper or electronically on DGV's form, immediately or
within 15 days of knowledge. -/
def vetNotificationOnTime (knowledge notified : Date) (onDGVFormOrElectronic : Bool) : Bool :=
  withinDays knowledge notified 15 && onDGVFormOrElectronic

/-! ## Art. 115: accessory sanctions -/

/-- The accessory sanctions of art. 115 n.º 1. -/
inductive AccessorySanction where
  | seizure
  | professionBan
  | lossOfSubsidy
  | fairsBan
  | closure
  | suspensionOfLicences
  deriving DecidableEq, Repr

/-- Source: DL 148/2008 [decreto] art. 115 n.º 1 (vigor 1900-01-01). Accessory sanctions may be applied together with the fine, according to the gravity of
the offence and the offender's fault (judgment inputs). -/
def sanctionMayBeApplied (withFine gravityJustifies faultJustifies : Bool) : Bool :=
  withFine && gravityJustifies && faultJustifies

/-- Source: DL 148/2008 [decreto] art. 115 n.º 2 (vigor 1900-01-01). Sanctions b) to f) last at most two years from the final (res judicata) decision; seizure
is not limited in time. `end` is the date the sanction ends. -/
def sanctionDurationLawful (s : AccessorySanction) (finalDecision «end» : Date) : Bool :=
  match s with
  | .seizure => true
  | _ => decide («end» ≤ addYears finalDecision 2)

/-! ## Art. 119: prescription pads -/

/-- Source: DL 148/2008 [decreto] art. 119 n.º 3 (vigor 1900-01-01). The Order of Veterinarians may edit and distribute the sticker and the prescription books
only under a protocol with DGV. -/
def orderMayDistribute (protocolWithDGV : Bool) : Bool := protocolWithDGV

/-- Source: DL 148/2008 [decreto] art. 119 n.º 5 (vigor 1900-01-01). If stickers are lost, spoiled or destroyed, in whole or part, the veterinarian must tell DGV
within five days, indicating the circumstances. -/
def lossNotificationOnTime (occurrence notified : Date) (circumstancesIndicated : Bool) : Bool :=
  withinDays occurrence notified 5 && circumstancesIndicated

/-! ## Art. 124: archive -/

/-- Fate of the documents of an old file, art. 124 n.os 2 and 3. -/
inductive ArchiveFate where
  | stillInArchive
  | returnedOrDestroyed
  deriving DecidableEq, Repr

/-- Source: DL 148/2008 [decreto] art. 124 n.º 2 (vigor 1900-01-01). After analysis the documents are returned to the legal representatives or destroyed by
DGV when they do not manifest a contrary intention within the period fixed by DGV (`fixedEnd`). -/
def fateAfterAnalysis (fixedEnd today : Date) (contraryIntentionManifested : Bool) : ArchiveFate :=
  if contraryIntentionManifested then .stillInArchive
  else if fixedEnd < today then .returnedOrDestroyed else .stillInArchive

/-- Source: DL 148/2008 [decreto] art. 124 n.º 3 (vigor 1900-01-01). For concluded files filed under earlier legislation, the documents (after DGV withdraws what it
needs) are returned or destroyed unless interest to the contrary is shown within 30 days from the entry into force of the decree-law. -/
def oldFileFate (today : Date) (interestShown : Option Date) : ArchiveFate :=
  match interestShown with
  | some d => if withinDays entryIntoForce d 30 then .stillInArchive else
      if elapsed (actEnd entryIntoForce 30) today then .returnedOrDestroyed else .stillInArchive
  | none =>
      if elapsed (actEnd entryIntoForce 30) today then .returnedOrDestroyed else .stillInArchive

/-- Source: DL 148/2008 [decreto] art. 124 n.º 4 (vigor 1900-01-01). Requests for alteration, renewal or reassessment on files of n.º 3 must be filed with a
complete copy of the file in electronic form. -/
def oldFileRequestAdmissible (completeElectronicCopy : Bool) : Bool := completeElectronicCopy

/-! ## Art. 127: reclassification of PUV -/

/-- Last day on which holders of an AIM under DL 232/99 may ask for reclassification. -/
def reclassificationDeadline : Date := ⟨2011, 12, 31⟩

/-- Source: DL 148/2008 [decreto] art. 127 n.º 1 (vigor 1900-01-01). A holder of an AIM of veterinary-use products granted under DL 232/99, covered by this
decree-law, must request reclassification by 31 December 2011; otherwise the authorisation lapses and is revoked at the end of that period.
`requested` is the date of the request, if any. -/
def aimLapsed (requested : Option Date) (today : Date) : Bool :=
  elapsed reclassificationDeadline today
    && !(requested.any fun r => decide (r ≤ reclassificationDeadline))

/-- Source: DL 148/2008 [decreto] art. 127 n.º 2 (vigor 1900-01-01). For reasons of animal health, public health, environment or other legislation, the
director-general may order reclassification before the deadline. -/
def earlyReclassificationOrdered (reasonPresent directorGeneralDecides : Bool) : Bool :=
  reasonPresent && directorGeneralDecides

/-! ## Art. 128: veterinary blood banks -/

/-- Source: DL 148/2008 [decreto] art. 128 n.º 1 (vigor 2009-10-29). A veterinary blood bank depends on the director-general's authorisation, without prejudice to
art. 3 (whose exclusion is the Bool `excludedByArt3`). -/
def bloodBankMayOperate (authorised excludedByArt3 : Bool) : Bool := authorised || excludedByArt3

/-- Content of the application to open a blood bank, art. 128 n.º 2 a)-m). -/
structure BloodBankApplication where
  nameAndDetails : Bool
  addressPhoneEmail : Bool
  taxNumber : Bool
  technicalDirectorVet : Bool
  establishmentLocation : Bool
  equipmentDescription : Bool
  donorWelfareMeasures : Bool
  productionProcessDescription : Bool
  rejectedProductDisposal : Bool
  planAndDescription : Bool
  usageLicenceCopy : Bool
  feePaymentProof : Bool

/-- Source: DL 148/2008 [decreto] art. 128 n.º 2 a)-m) (vigor 2009-10-29). The application must include all twelve items. -/
def bloodBankApplicationComplete (a : BloodBankApplication) : Bool :=
  a.nameAndDetails && a.addressPhoneEmail && a.taxNumber && a.technicalDirectorVet && a.establishmentLocation
    && a.equipmentDescription && a.donorWelfareMeasures && a.productionProcessDescription
    && a.rejectedProductDisposal && a.planAndDescription && a.usageLicenceCopy && a.feePaymentProof

/-- Source: DL 148/2008 [decreto] art. 128 n.º 3 (vigor 2009-10-29). The authorisation may be granted only after inspection of the premises (vistoria), and may be subject
to specific obligations; it is effective only if those imposed are met. -/
def bloodBankAuthorisationGranted (inspected conditionsImposed conditionsMet : Bool) : Bool :=
  inspected && (!conditionsImposed || conditionsMet)

/-- Items of the container label under art. 128 n.º 5. -/
structure BloodLabel where
  contentAndAnticoagulant : Bool
  donorIdentification : Bool
  bloodGroup : Bool
  collectionDate : Bool
  /-- e) Precautions for use, if applicable (true if not applicable). -/
  usePrecautionsIfApplicable : Bool
  storageAndDisposalPrecautions : Bool
  volume : Bool
  /-- h) The words «Manter fora do alcance e da vista das crianças». -/
  keepOutOfReachOfChildren : Bool
  expiry : Bool
  /-- j) The words «Uso veterinário», prominently. -/
  veterinaryUseProminent : Bool
  holderAndAuthorisationNumber : Bool

/-- Source: DL 148/2008 [decreto] art. 128 n.º 5 a)-l) (vigor 2009-10-29). The label must contain at least all eleven mentions. -/
def bloodLabelComplete (l : BloodLabel) : Bool :=
  l.contentAndAnticoagulant && l.donorIdentification && l.bloodGroup && l.collectionDate
    && l.usePrecautionsIfApplicable && l.storageAndDisposalPrecautions && l.volume && l.keepOutOfReachOfChildren
    && l.expiry && l.veterinaryUseProminent && l.holderAndAuthorisationNumber

/-- Source: DL 148/2008 [decreto] art. 128 n.º 6 (vigor 2009-10-29). The package leaflet is included at the applicant's request or when the director-general so
determines. -/
def leafletIncluded (requestedByApplicant determinedByDG : Bool) : Bool := requestedByApplicant || determinedByDG

/-- Source: DL 148/2008 [decreto] art. 128 n.º 7 (vigor 2009-10-29). Blood, red-cell concentrate and plasma may be supplied only to a veterinarian on requisition (or to the
person he names in it or an annexed declaration), and administered by him or under his direct responsibility to companion animals or to
any species not producing food for human consumption. -/
def bloodSupplyLawful (toVetOnRequisition namedPerson underVetResponsibility : Bool)
    (companionOrNonFoodSpecies : Bool) : Bool :=
  (toVetOnRequisition || namedPerson) && underVetResponsibility && companionOrNonFoodSpecies

/-- Source: DL 148/2008 [decreto] art. 128 n.º 8 (vigor 2009-10-29). The holder keeps for five years (from `start`, supplied by the caller) a register with name or content,
donor, blood group and collection date, the name of the responsible veterinarian and of the requesting one, and the supply date. -/
def bloodRecordRetentionOk (start disposal : Date) (hasAllElements : Bool) : Bool :=
  hasAllElements && retainedAtLeast start disposal 5

/-! ## Art. 129: transitional provisions -/

/-- Source: DL 148/2008 [decreto] art. 129 n.º 1 (vigor 1900-01-01). BSV and LPVR already operating when the decree-law came into force have 90 days from its entry
into force to apply for authorisation; this is the last day. -/
def transitionalApplicationDeadline : Date := actEnd entryIntoForce 90

/-- Source: DL 148/2008 [decreto] art. 129 n.º 1 (vigor 1900-01-01). An application for authorisation by an already-operating BSV or LPVR is in time if made by that last day. -/
def transitionalApplicationInTime (applied : Date) : Bool := decide (applied ≤ transitionalApplicationDeadline)

/-- The body of rules applying to an AIM request. -/
inductive Regime where
  | previousLegislation
  | thisDecreeLaw
  deriving DecidableEq, Repr

/-- Source: DL 148/2008 [decreto] art. 129 n.º 2 (vigor 1900-01-01). AIM requests in progress on the entry into force (filed before it and not yet decided) follow the
legislation in force on the date of the request; others follow this decree-law. -/
def aimRegime (requestDate : Date) (pendingOnEntry : Bool) : Regime :=
  if pendingOnEntry && decide (requestDate < entryIntoForce) then .previousLegislation else .thisDecreeLaw

/-! ## Theorems -/

/-- Art. 132: with publication on 29 July 2008, the decree-law entered into force on 27 September 2008. -/
theorem entryIntoForce_date : entryIntoForce = ⟨2008, 9, 27⟩ := by decide +kernel

/-- Art. 129 n.º 1 with art. 132: the 90 days for BSV and LPVR end on 26 December 2008. -/
theorem transitionalDeadline_date : transitionalApplicationDeadline = ⟨2008, 12, 26⟩ := by decide +kernel

/-- Art. 124 n.º 3 with art. 132: the 30-day window for old files ends on 27 October 2008. -/
theorem oldFileWindow_end : actEnd entryIntoForce 30 = ⟨2008, 10, 27⟩ := by decide +kernel

/-- Art. 92 n.º 11: no tacit approval is possible while the 14 days still run, whatever DGV did. -/
theorem tacit_not_before_deadline (received today : Date) (asked refused : Option Date)
    (h : today ≤ actEnd received 14) : tacitlyGranted received today asked refused = false := by
  have : ¬ actEnd received 14 < today := Nat.not_lt.mpr h
  simp [tacitlyGranted, elapsed, this]

/-- Art. 92 n.º 11: an express (reasoned) refusal within the 14 days prevents tacit approval. -/
theorem refusal_blocks_tacit (received today refusal : Date) (asked : Option Date)
    (h : refusal ≤ actEnd received 14) :
    tacitlyGranted received today asked (some refusal) = false := by
  simp [tacitlyGranted, withinDays, h]

/-- Art. 92 n.º 11: a request for further elements within the 14 days prevents tacit approval. -/
theorem request_blocks_tacit (received today asked : Date) (refused : Option Date)
    (h : asked ≤ actEnd received 14) :
    tacitlyGranted received today (some asked) refused = false := by
  simp [tacitlyGranted, withinDays, h]

/-- Art. 92 n.º 11: silence for 14 days gives tacit approval (e.g. received 1 March 2010, checked on 16 March). -/
example : tacitlyGranted ⟨2010, 3, 1⟩ ⟨2010, 3, 16⟩ none none = true := by decide +kernel

/-- Received on 8 March 2026: the 14 days end on Sunday, the 22nd, and pass to Monday. DGV can still
refuse on that day, and silence grants the request from the 24th. -/
example :
    tacitlyGranted ⟨2026, 3, 8⟩ ⟨2026, 3, 23⟩ none none = false ∧
    tacitlyGranted ⟨2026, 3, 8⟩ ⟨2026, 3, 24⟩ none none = true ∧
    tacitlyGranted ⟨2026, 3, 8⟩ ⟨2026, 3, 24⟩ none (some ⟨2026, 3, 23⟩) = false := by
  decide +kernel

/-- Ends on a Sunday that pass to Monday: 30 days until 31 May 2026, five until 22 March 2026, and
the fixed date of 30 June 2024. -/
example :
    decisionNotificationOk ⟨2026, 5, 1⟩ ⟨2026, 6, 1⟩ false false = true ∧
    lossNotificationOnTime ⟨2026, 3, 17⟩ ⟨2026, 3, 23⟩ true = true ∧
    semesterNotificationOnTime ⟨2024, 2, 1⟩ ⟨2024, 7, 1⟩ = true ∧
    semesterNotificationOnTime ⟨2024, 2, 1⟩ ⟨2024, 7, 2⟩ = false := by
  decide +kernel

/-- Knowledge on Monday, 2 March 2026: the two weeks to notify a reaction end on Monday, the 16th.
-/
example :
    vetNotificationOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, 16⟩ true = true ∧
    vetNotificationOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, 17⟩ true = false := by
  decide +kernel

/-- Art. 92 n.º 2: the conditions are cumulative; a virus-based vaccine can never be produced under n.º 2. -/
theorem no_virus_vaccine (f : ProductionFacts) (h : f.preparedFromVirus = true) : mayProduce f = false := by
  simp [mayProduce, h]

/-- Art. 92 n.º 2 e) and n.º 3: a vaccine from an agent under an eradication plan cannot be produced under n.º 2, but
the exception of n.º 3 still allows it if the director-general grants it. -/
theorem exception_overrides_condition (f : ProductionFacts) (h : f.agentUnderEradicationPlan = true) :
    mayProduce f = false ∧ productionOrUseLawful f true = true := by
  simp [mayProduce, productionOrUseLawful, h]

/-- Art. 92 n.º 6: a supply on 30 June must be notified by 30 June, one on 1 July by 31 December. -/
example : semesterDeadline ⟨2012, 6, 30⟩ = ⟨2012, 6, 30⟩ ∧ semesterDeadline ⟨2012, 7, 1⟩ = ⟨2012, 12, 31⟩ := by decide

/-- Art. 115 n.º 2: the two-year limit applies to every sanction except seizure. -/
theorem seizure_only_unlimited :
    ∀ s : AccessorySanction,
      (∀ fd e : Date, sanctionDurationLawful s fd e = true) ↔ s = .seizure := by
  intro s
  cases s <;> simp [sanctionDurationLawful] <;>
    exact ⟨⟨2020, 1, 1⟩, ⟨2030, 1, 1⟩, by decide⟩

/-- Art. 115 n.º 2: a closure from 1 June 2020 (final decision) may last until 1 June 2022 but not one day more. -/
example : sanctionDurationLawful .closure ⟨2020, 6, 1⟩ ⟨2022, 6, 1⟩ = true
    ∧ sanctionDurationLawful .closure ⟨2020, 6, 1⟩ ⟨2022, 6, 2⟩ = false := by decide

/-- Art. 127 n.º 1: a request made on the last day (31 December 2011) is in time; one made the day after cannot save the AIM. -/
theorem reclassification_boundary :
    aimLapsed (some ⟨2011, 12, 31⟩) ⟨2012, 1, 1⟩ = false
    ∧ aimLapsed (some ⟨2012, 1, 1⟩) ⟨2012, 1, 2⟩ = true
    ∧ aimLapsed none ⟨2011, 12, 31⟩ = false
    ∧ aimLapsed none ⟨2012, 1, 1⟩ = true := by decide

/-- Art. 127 n.º 1: nothing lapses before the deadline has passed, whatever was requested. -/
theorem no_lapse_before_deadline (requested : Option Date) (today : Date)
    (h : today ≤ reclassificationDeadline) : aimLapsed requested today = false := by
  have : ¬ reclassificationDeadline < today := Nat.not_lt.mpr h
  simp [aimLapsed, elapsed, this]

/-- Art. 110 n.º 2: periodic reports are only on a schedule while the marketing-based regimes run.  With marketing
starting at the grant (1 January 2010) and renewal on 1 January 2015, there is no scheduled report cadence in the
year before renewal; reports are then due only on request and at renewal. -/
theorem schedule_gap_before_renewal :
    periodicReportInterval ⟨2010, 1, 1⟩ (some ⟨2010, 1, 1⟩) (some ⟨2015, 1, 1⟩) ⟨2011, 6, 1⟩ = some 6
    ∧ periodicReportInterval ⟨2010, 1, 1⟩ (some ⟨2010, 1, 1⟩) (some ⟨2015, 1, 1⟩) ⟨2013, 6, 1⟩ = some 12
    ∧ periodicReportInterval ⟨2010, 1, 1⟩ (some ⟨2010, 1, 1⟩) (some ⟨2015, 1, 1⟩) ⟨2014, 6, 1⟩ = none
    ∧ periodicReportInterval ⟨2010, 1, 1⟩ (some ⟨2010, 1, 1⟩) (some ⟨2015, 1, 1⟩) ⟨2015, 1, 1⟩ = some 36 := by
  decide

/-- Art. 110 n.º 1: reactions in other member states are only recorded, never notified under b) or c). -/
theorem member_state_reactions_not_notified (r : Reaction) : mustNotifyDGV .otherMemberState r = false := rfl

/-- Art. 110 n.º 1 b) and c): the third-country triggers differ from the Portuguese ones: a serious but expected reaction
in a third country need not be notified, while in Portugal it must. -/
theorem serious_expected_differs :
    mustNotifyDGV .portugal ⟨true, false, false, false⟩ = true
    ∧ mustNotifyDGV .thirdCountry ⟨true, false, false, false⟩ = false := by decide

/-- Art. 129 n.º 2: a request filed on the day of entry into force follows this decree-law; one filed the day before
follows the previous legislation (if still pending). -/
theorem pending_boundary :
    aimRegime ⟨2008, 9, 26⟩ true = .previousLegislation
    ∧ aimRegime ⟨2008, 9, 27⟩ true = .thisDecreeLaw
    ∧ aimRegime ⟨2008, 9, 26⟩ false = .thisDecreeLaw := by decide

/-- Art. 99 n.º 5: a decision notified on day 30 is in time, on day 31 it is not. -/
example : decisionNotificationOk ⟨2020, 1, 1⟩ ⟨2020, 1, 31⟩ false false = true
    ∧ decisionNotificationOk ⟨2020, 1, 1⟩ ⟨2020, 2, 1⟩ false false = false := by decide

end Law.Acts.DL_148_2008.P003
