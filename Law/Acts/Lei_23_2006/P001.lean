import Law.Common

/-!
# Lei 23/2006 (associativismo jovem), arts. 2, 3, 3-A, 5, 9, 10, 14, 16-18, 20-27, 34, 37, 39, 40, 47, 51

Formalized: every article of the batch (see the `Source:` lines).  Nothing was sent to triage.

Modelling choices and readings:
* Counts of days are `Nat` inputs ("elapsed days since the trigger"); the statute's "dias úteis" are likewise
  supplied by the caller as a number of working days, since no holiday calendar is in the text.
* Art. 3 n.º 1: "mais de 80 %" is strict; "constituído por 80 %" (executive body) is read as "at least 80 %".
  Ages are inputs of counts (members aged up to the threshold), not individual ages.
* Art. 3-A: the "e/ou" is a disjunction; "a reconhecer por despacho bienal" is an input.
* Art. 10 n.º 4: "maioria absoluta dos votos dos estudantes presentes" is read with the students *present* as
  denominator (`statutesApproved`); the other reading, votes validly expressed, is `statutesApprovedOfVotes`.
  `approval_readings_differ` gives the exact case.
* Art. 14 n.º 4: "até ao limite de 8/1000 do volume de vendas ... em valor correspondente a 120 %": reading A caps the
  *deductible amount* (120 % of the donation) at 8/1000 of turnover; reading B caps the *donation* at 8/1000 and then
  takes 120 %.  They differ (`donation_readings_differ`).  Integer division is floor division in cents.
* Art. 23 n.º 5: "um dirigente por cada 10000 associados jovens inscritos" is read literally (one more per full 10000 of
  *all* members, `minLeadersJuvenile`); the alternative counts only members above 20000 (`minLeadersJuvenileAlt`).  The
  literal reading jumps by 2 at 20001 (`literal_jump_at_20001`), the alternative never jumps by more than 1.
* Art. 23 n.º 6 refers to "os limites mínimos definidos no n.º 3"; n.º 3 defines no limits, the table is n.º 4.  It is
  read as a reference to n.º 4 (`minLeadersStudent`).
* Art. 25 n.º 6: "um ano ... desde que este prazo não seja superior ao tempo em que foi efectivamente exercido o
  mandato": window = min(12 months, months of mandate).
* Art. 26 n.º 2: "um mês consecutivo" is read as ending no later than the same day one month after the start.
* Art. 47 n.º 2 b) does not say when the one-year bar starts; the start date is a parameter.
* Art. 51 n.º 2: the 180 days start is not given in the text; parameter `start`.

Findings: none.  Left out: purely declaratory freedoms/lists (art. 5 n.º 1, 2, 5; art. 17 n.º 1; art. 18 n.º 1, 3, 4;
art. 21 n.º 3-6; art. 40 n.º 1, 3, 7; art. 34 n.º 1, 5-7) which contain nothing decidable.
-/

namespace Law.Acts.Lei_23_2006.P001

open Law

/-! ## Chapter I: definitions -/

/-- Source: Lei 23/2006 [corpo] art. 2 n.º 1 (vigor 2019-08-12). Youth associations: recognised juvenile associations, recognised student associations, and their federations. -/
def isYouthAssociation (recognisedJuvenile recognisedStudent federationOfThose : Bool) : Bool :=
  recognisedJuvenile || recognisedStudent || federationOfThose

/-- Source: Lei 23/2006 [corpo] art. 2 n.º 2 (vigor 2019-08-12). Informal youth group: all members aged 12 to 30, at least one aged 18 or more, at least three members. -/
def isInformalYouthGroup (ages : List Nat) : Bool :=
  ages.all (fun a => 12 ≤ a && a ≤ 30) && ages.any (fun a => 18 ≤ a) && 3 ≤ ages.length

/-- Counts describing an association for art. 3. -/
structure AssocFacts where
  members : Nat
  membersUpTo30 : Nat
  membersUpTo35 : Nat
  execSize : Nat
  execUpTo30 : Nat
  execUpTo35 : Nat
  leaderAgeAtElection : Nat

/-- Source: Lei 23/2006 [corpo] art. 3 n.º 1 a) (vigor 2019-08-12). More than 80 % of members aged up to 30, executive body at least 80 % aged up to 30, leader aged up to 30 at election. -/
def meets3a (a : AssocFacts) : Bool :=
  80 * a.members < 100 * a.membersUpTo30 && 0 < a.execSize &&
  80 * a.execSize ≤ 100 * a.execUpTo30 && a.leaderAgeAtElection ≤ 30

/-- Source: Lei 23/2006 [corpo] art. 3 n.º 1 b) (vigor 2019-08-12). Socio-professional association: same test with the age limit 35. -/
def meets3b (socioProfessional : Bool) (a : AssocFacts) : Bool :=
  socioProfessional && 80 * a.members < 100 * a.membersUpTo35 && 0 < a.execSize &&
  80 * a.execSize ≤ 100 * a.execUpTo35 && a.leaderAgeAtElection ≤ 35

/-- Source: Lei 23/2006 [corpo] art. 3 n.º 1 (vigor 2019-08-12). Juvenile association under n.º 1 (a or b). -/
def isJuvenileAssociation (socioProfessional : Bool) (a : AssocFacts) : Bool :=
  meets3a a || meets3b socioProfessional a

/-- Source: Lei 23/2006 [corpo] art. 3 n.º 2 (vigor 2019-08-12). Party or union youth organisations are equated if they meet n.º 1 a) (the party/union laws being safeguarded). -/
def partyUnionEquated (isPartyOrUnionYouthOrg : Bool) (a : AssocFacts) : Bool :=
  isPartyOrUnionYouthOrg && meets3a a

/-- Source: Lei 23/2006 [corpo] art. 3 n.º 3 (vigor 2019-08-12). National organisations are equated if recognised by both WAGGGS and WOSM. -/
def scoutEquated (isNationalOrg recognisedByWAGGGS recognisedByWOSM : Bool) : Bool :=
  isNationalOrg && recognisedByWAGGGS && recognisedByWOSM

/-- Source: Lei 23/2006 [corpo] art. 3 n.º 4 (vigor 2019-08-12). Repealed: nothing to encode (kept so that the numbering is accounted for); returns false. -/
def art3n4Repealed : Bool := false

/-- Source: Lei 23/2006 [corpo] art. 3-A (vigor 2019-08-12). Non-profit entity that does not meet art. 3, with at least 50 % of its activity in the last three years aimed exclusively at those up to 30, and/or a youth-oriented social object, recognised by biennial despacho. -/
def isCaracterJuvenil (nonProfit meetsArt3 : Bool) (pctActivityForYouthLast3Years : Nat)
    (youthSocialObject recognisedByDespacho : Bool) : Bool :=
  nonProfit && !meetsArt3 && (50 ≤ pctActivityForYouthLast3Years || youthSocialObject) && recognisedByDespacho

/-- Source: Lei 23/2006 [corpo] art. 5 n.º 3 (vigor 2019-08-12). IPDJ recognises a federation only if its member associations are at least 25 % of those it intends to represent. -/
def federationRecognised (memberAssociations representableAssociations : Nat) : Bool :=
  25 * representableAssociations ≤ 100 * memberAssociations

/-- Source: Lei 23/2006 [corpo] art. 5 n.º 4 (vigor 2019-08-12). The same threshold applies, with adaptations, to federations of associations of caráter juvenil. -/
def federationRecognisedCaracterJuvenil (memberAssociations representableAssociations : Nat) : Bool :=
  federationRecognised memberAssociations representableAssociations

/-! ## Chapter II: recognition -/

/-- Source: Lei 23/2006 [corpo] art. 9 n.º 2 (vigor 2019-08-12). Only juvenile associations with at least 15 natural persons that meet art. 3 n.º 1 may be recognised. -/
def recognisable (naturalPersons : Nat) (socioProfessional : Bool) (a : AssocFacts) : Bool :=
  15 ≤ naturalPersons && isJuvenileAssociation socioProfessional a

/-- Source: Lei 23/2006 [corpo] art. 9 n.º 1 (vigor 2019-08-12). Recognition by IPDJ through inscription in the RNAJ; it needs a recognisable association. -/
def recognised (inscribedInRNAJ recognisableAssoc : Bool) : Bool :=
  inscribedInRNAJ && recognisableAssoc

/-- Source: Lei 23/2006 [corpo] art. 9 n.º 3, 4 (vigor 2019-08-12). Documents for recognition: with legal personality, constitutive document and statutes; without, statutes, general-assembly minutes, name-admissibility certificate, sent by deposit or registered letter with acknowledgement. -/
def recognitionFileComplete (legalPersonality : Bool) (hasConstitutiveDoc hasStatutes hasMinutes hasNameCertificate sentByDepositOrRegisteredLetter : Bool) : Bool :=
  if legalPersonality then hasConstitutiveDoc && hasStatutes
  else hasStatutes && hasMinutes && hasNameCertificate && sentByDepositOrRegisteredLetter

/-- Source: Lei 23/2006 [corpo] art. 9 n.º 5 (vigor 2019-08-12). Recognition of an association without legal personality takes effect only after the free publication of its statutes online. -/
def recognitionEffective (legalPersonality statutesPublishedOnline : Bool) : Bool :=
  legalPersonality || statutesPublishedOnline

/-! ## Chapter III: student associations -/

/-- Source: Lei 23/2006 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The general assembly on the draft statutes must be called by at least 10 % of the students represented, with at least 15 days' notice, by notice posted in all school buildings. -/
def statutesAssemblyValid (convening studentsRepresented noticeDays : Nat) (postedInAllBuildings : Bool) : Bool :=
  10 * studentsRepresented ≤ 100 * convening && 15 ≤ noticeDays && postedInAllBuildings

/-- Source: Lei 23/2006 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Statutes are approved by absolute majority of the students present (more than half of those present vote in favour). -/
def statutesApproved (inFavour present : Nat) : Bool :=
  present < 2 * inFavour

/-- Source: Lei 23/2006 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Alternative reading: absolute majority of the votes expressed (abstentions excluded). -/
def statutesApprovedOfVotes (inFavour against : Nat) : Bool :=
  against < inFavour

/-! ## Chapter IV: tax benefits -/

/-- Benefits of art. 14 n.º 1 and 2. -/
inductive Benefit
  | certificateFeesExemption   -- n.º 1 b)
  | stampDutyExemption         -- n.º 1 c)
  | registrationFeesExemption  -- n.º 1 d)
  | irc                        -- n.º 1 e)
  | iva                        -- n.º 2
  deriving DecidableEq, Repr

/-- Source: Lei 23/2006 [corpo] art. 14 n.º 1, 2 (vigor 2021-07-01). Youth associations enjoy the listed exemptions (n.º 1 a) is repealed) and IVA exemption on their supplies. -/
def entitledToBenefit (_ : Benefit) (isYouthAssociation : Bool) : Bool := isYouthAssociation

/-- Source: Lei 23/2006 [corpo] art. 14 n.º 3 (vigor 2021-07-01). Donations to youth-associativism organisations get the EBF patronage regime when its requirements are met. -/
def patronageRegimeApplies (isYouthAssociativismOrg ebfRequirementsMet : Bool) : Bool :=
  isYouthAssociativismOrg && ebfRequirementsMet

/-- Source: Lei 23/2006 [corpo] art. 14 n.º 4 (vigor 2021-07-01). Reading A: donations (when the patronage regime does not apply) count as expense at 120 % of the total, limited to 8/1000 of turnover. -/
def deductibleDonation (donations turnover : Cents) : Cents :=
  min (donations * 120 / 100) (turnover * 8 / 1000)

/-- Source: Lei 23/2006 [corpo] art. 14 n.º 4 (vigor 2021-07-01). Reading B: donations are first limited to 8/1000 of turnover, then taken at 120 %. -/
def deductibleDonationB (donations turnover : Cents) : Cents :=
  min donations (turnover * 8 / 1000) * 120 / 100

/-- Source: Lei 23/2006 [corpo] art. 14 n.º 4 (vigor 2021-07-01). The donation regime of n.º 4 applies only if the patronage regime of n.º 3 does not. -/
def donationRegimeN4Applies (isYouthAssociativismOrg ebfRequirementsMet : Bool) : Bool :=
  !(patronageRegimeApplies isYouthAssociativismOrg ebfRequirementsMet)

/-- Source: Lei 23/2006 [corpo] art. 14 n.º 5 (vigor 2021-07-01). A quota of 0.5 % of the IRS assessed may be assigned to a juvenile, caráter juvenil or student association (0.5 % = 500 milli-percent; floor division). -/
def irsQuota (irsAssessed : Cents) : Cents :=
  irsAssessed * 500 / 100000

/-- Source: Lei 23/2006 [corpo] art. 14 n.º 5 (vigor 2021-07-01). Eligible recipients of the IRS quota. -/
def irsQuotaRecipient (juvenile caracterJuvenil student : Bool) : Bool :=
  juvenile || caracterJuvenil || student

/-! ## Chapter IV, section II: student-association rights -/

/-- Source: Lei 23/2006 [corpo] art. 16 n.º 1 (vigor 2019-08-12). Premises must be available within at most 30 days. -/
def premisesInTime (daysToProvide : Nat) : Bool := daysToProvide ≤ 30

/-- Source: Lei 23/2006 [corpo] art. 16 n.º 3 (vigor 2019-08-12). The protocol renews automatically unless the association declared, within 20 days of the election, that it does not wish to keep the premises, or both parties expressly agreed otherwise. -/
def protocolRenews (declaredNoRenewalAfterDays : Option Nat) (bothAgreedOtherwise : Bool) : Bool :=
  let declaredInTime := match declaredNoRenewalAfterDays with
    | some d => d ≤ 20
    | none => false
  !declaredInTime && !bothAgreedOtherwise

/-- Source: Lei 23/2006 [corpo] art. 16 n.º 4 (vigor 2019-08-12). On a written request the allocation protocol must be concluded within 30 days of the request. -/
def protocolConcludedInTime (writtenRequest : Bool) (daysSinceRequest : Nat) : Bool :=
  !writtenRequest || daysSinceRequest ≤ 30

/-- Source: Lei 23/2006 [corpo] art. 17 n.º 2 (vigor 1900-01-01). Period for opinions on draft legislation: never below 30 days, or 20 days in case of urgency. -/
def legislationOpinionPeriodOk (days : Nat) (urgent : Bool) : Bool :=
  30 ≤ days || (urgent && 20 ≤ days)

/-- Source: Lei 23/2006 [corpo] art. 17 n.º 3 (vigor 1900-01-01). When an opinion was requested, the preamble or report must mention the consultation. -/
def consultationMentionOk (opinionRequested mentioned : Bool) : Bool :=
  !opinionRequested || mentioned

/-- Source: Lei 23/2006 [corpo] art. 18 n.º 2 (vigor 1900-01-01). School consultations must allow at least 15 days from the day the consultation is made available. -/
def schoolConsultationPeriodOk (daysFromAvailable : Nat) : Bool := 15 ≤ daysFromAvailable

/-- Source: Lei 23/2006 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Higher-education student associations get at least 15 days to opine on draft legislation. -/
def higherEdLegislationPeriodOk (days : Nat) : Bool := 15 ≤ days

/-- Source: Lei 23/2006 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Higher-education consultations must allow at least 15 days from the day the consultation is made available. -/
def higherEdConsultationPeriodOk (daysFromAvailable : Nat) : Bool := 15 ≤ daysFromAvailable

/-! ## Chapter IV, section III: duties -/

/-- Source: Lei 23/2006 [corpo] art. 22 n.º 1 (vigor 2019-08-12). Duties: keep accounts, prepare account and activity reports, publicise IPJ support. -/
def dutiesMet (keepsAccounts reportsPrepared publicisesSupport : Bool) : Bool :=
  keepsAccounts && reportsPrepared && publicisesSupport

/-- Source: Lei 23/2006 [corpo] art. 22 n.º 2 (vigor 2019-08-12). Debts to the tax authority, social security or IPDJ cancel any support application and automatically suspend the RNAJ rights. -/
structure DebtConsequence where
  applicationCancelled : Bool
  rnajRightsSuspended : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 23/2006 [corpo] art. 22 n.º 2 (vigor 2019-08-12). Consequence of debts to tax, social security or IPDJ. -/
def debtConsequence (debtToTax debtToSocialSecurity debtToIPDJ : Bool) : DebtConsequence :=
  let d := debtToTax || debtToSocialSecurity || debtToIPDJ
  ⟨d, d⟩

/-- Source: Lei 23/2006 [corpo] art. 22 n.º 3 (vigor 2019-08-12). Organised accounting is required of associations eligible for biennial support or with an activity plan above 100000 euros (10000000 cents). -/
def organisedAccountingRequired (eligibleBiennial : Bool) (planValue : Cents) : Bool :=
  eligibleBiennial || 10000000 < planValue

/-! ## Chapter V: dirigente associativo jovem -/

/-- Source: Lei 23/2006 [corpo] art. 23 n.º 1, 2 (vigor 2019-08-12). Status for members of governing bodies of youth associations inscribed in the RNAJ whose direction has communicated them; members of student associations not inscribed in the RNAJ benefit anyway. -/
def hasDirigenteStatus (isBodyMember inscribedRNAJ studentAssociation communicatedByDirection : Bool) : Bool :=
  isBodyMember && ((studentAssociation && !inscribedRNAJ) || (inscribedRNAJ && communicatedByDirection))

/-- Source: Lei 23/2006 [corpo] art. 23 n.º 4, 5 (vigor 2019-08-12). Minimum number of dirigentes with status in a juvenile association, by number of young members; above 20000 members, one more per full 10000 members (literal reading). -/
def minLeadersJuvenile (members : Nat) : Nat :=
  if members ≤ 250 then 5
  else if members ≤ 1000 then 7
  else if members ≤ 5000 then 11
  else if members ≤ 10000 then 15
  else if members ≤ 20000 then 20
  else 20 + members / 10000

/-- Source: Lei 23/2006 [corpo] art. 23 n.º 5 (vigor 2019-08-12). Alternative reading of n.º 5: one more per full 10000 members above 20000. -/
def minLeadersJuvenileAlt (members : Nat) : Nat :=
  if members ≤ 20000 then minLeadersJuvenile members else 20 + (members - 20000) / 10000

/-- Source: Lei 23/2006 [corpo] art. 23 n.º 6 (vigor 2019-08-12). For student associations the same minimum limits apply, by number of students of the school (n.º 6 cites "n.º 3"; read as the table of n.º 4). -/
def minLeadersStudent (students : Nat) : Nat := minLeadersJuvenile students

/-- Source: Lei 23/2006 [corpo] art. 23 n.º 8 (vigor 2019-08-12). Federations of youth associations: at least 10 dirigentes have the status. -/
def minLeadersFederation : Nat := 10

/-- Source: Lei 23/2006 [corpo] art. 23 n.º 9 (vigor 2019-08-12). The association informs IPJ of the number of body members covered within 20 working days of taking office. -/
def informTakeOfficeInTime (workingDaysSinceTakingOffice : Nat) : Bool := workingDaysSinceTakingOffice ≤ 20

/-- Source: Lei 23/2006 [corpo] art. 23 n.º 10 (vigor 2019-08-12). Suspension, cessation or loss of mandate is communicated within 15 working days of knowledge or effect. -/
def informMandateEndInTime (workingDaysSinceKnowledge : Nat) : Bool := workingDaysSinceKnowledge ≤ 15

/-- Source: Lei 23/2006 [corpo] art. 24 n.º 1, 2, 3 (vigor 2019-08-12). Absences are excused if due to organ meetings overlapping class hours or acts of manifest associative interest, with proof; in basic and secondary education the excused total may not exceed a third of the legal maximum. -/
def absenceExcusable (basicOrSecondary : Bool) (dueToMeetingOverlappingClass dueToActOfInterest proofPresented : Bool)
    (alreadyExcused newAbsences legalMaxAbsences : Nat) : Bool :=
  (dueToMeetingOverlappingClass || dueToActOfInterest) && proofPresented &&
  (!basicOrSecondary || 3 * (alreadyExcused + newAbsences) ≤ legalMaxAbsences)

/-- Source: Lei 23/2006 [corpo] art. 25 n.º 1 a) (vigor 2019-08-12). Up to five extra exams per academic year, at most two per subject. -/
def extraExamsOk (totalInYear : Nat) (perSubject : List Nat) : Bool :=
  totalInYear ≤ 5 && perSubject.all (fun n => n ≤ 2)

/-- Source: Lei 23/2006 [corpo] art. 25 n.º 3 (vigor 2019-08-12). Proof of the associative activity (for rescheduled tests) within 48 hours of knowing of it. -/
def testProofInTime (hoursSinceKnowledge : Nat) : Bool := hoursSinceKnowledge ≤ 48

/-- Source: Lei 23/2006 [corpo] art. 25 n.º 4, 5 (vigor 2019-08-12). The statute applies only if the certified minutes are filed within 30 working days of taking office, or of the enrolment in higher education when the mandate began earlier. -/
def statuteAppliesHigherEd (mandateStartedBeforeEnrolment : Bool) (workingDaysSinceTakingOffice workingDaysSinceEnrolment : Nat) : Bool :=
  (if mandateStartedBeforeEnrolment then workingDaysSinceEnrolment else workingDaysSinceTakingOffice) ≤ 30

/-- Source: Lei 23/2006 [corpo] art. 25 n.º 6 (vigor 2019-08-12). The rights may be used for one year after the mandate ends, but not for longer than the mandate actually lasted (months). -/
def postMandateRightsOpen (monthsSinceMandateEnd mandateMonths : Nat) : Bool :=
  monthsSinceMandateEnd ≤ min 12 mandateMonths

/-- First instant one month after a date (day clamped to the month length). -/
def oneMonthAfter (t : Date) : Date :=
  let y := if t.m = 12 then t.y + 1 else t.y
  let m := if t.m = 12 then 1 else t.m + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 23/2006 [corpo] art. 26 n.º 1, 2, 5 (vigor 1900-01-01). Employees covered may obtain unpaid leave, requested in writing by the association; per mandate at most two requests, each for at most one consecutive month. -/
def employeeLeaveGrantable (covered writtenRequestByAssociation : Bool) (requestsAlreadyInMandate : Nat) (start finish : Date) : Bool :=
  covered && writtenRequestByAssociation && requestsAlreadyInMandate < 2 && finish ≤ oneMonthAfter start

/-- Source: Lei 23/2006 [corpo] art. 26 n.º 3, 4 (vigor 1900-01-01). Leave: pay is lost, time counts as effective service, and counts for retirement and survivor pension if contributions are maintained on the salary at the date of grant. -/
structure LeaveEffects where
  paid : Bool
  countsAsService : Bool
  countsForPension : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 23/2006 [corpo] art. 26 n.º 3, 4 (vigor 1900-01-01). Effects of the unpaid leave of art. 26. -/
def leaveEffects (contributionsMaintained : Bool) : LeaveEffects :=
  ⟨false, true, contributionsMaintained⟩

/-- Source: Lei 23/2006 [corpo] art. 27 n.º 1, 5 (vigor 1900-01-01). Public employees under 35 may obtain unpaid leave, or serve on requisition, which needs the authorisation of the head of the service. -/
def civilServantLeaveOrRequisition (age : Nat) (requisition authorisedByHead : Bool) : Bool :=
  age < 35 && (!requisition || authorisedByHead)

/-- Source: Lei 23/2006 [corpo] art. 27 n.º 6, 7 (vigor 1900-01-01). The statute applies only if the certified minutes are filed within 30 working days of taking office. -/
def civilServantStatuteApplies (workingDaysSinceTakingOffice : Nat) : Bool := workingDaysSinceTakingOffice ≤ 30

/-! ## Chapter VI: RNAJ -/

/-- Source: Lei 23/2006 [corpo] art. 34 n.º 2 (vigor 2019-08-12). Youth associations, caráter juvenil associations, their federations and informal groups that wish to apply for IPDJ programmes must register. -/
def mustRegister (isCoveredEntity wishesToApply : Bool) : Bool := isCoveredEntity && wishesToApply

/-- Source: Lei 23/2006 [corpo] art. 34 n.º 3 (vigor 2019-08-12). Registration is a condition of eligibility for the support programmes. -/
def eligibleForSupport (registered otherConditions : Bool) : Bool := registered && otherConditions

/-- Source: Lei 23/2006 [corpo] art. 34 n.º 4 (vigor 2019-08-12). An association without legal personality gets the art. 14 benefits only after at least five years of RNAJ registration. -/
def benefitsAccessNoPersonality (yearsRegistered : Nat) : Bool := 5 ≤ yearsRegistered

/-- Source: Lei 23/2006 [corpo] art. 34 n.º 4 (vigor 2019-08-12). Access to the art. 14 benefits: associations with legal personality directly, those without only after five years of registration. -/
def benefitsAccess (legalPersonality : Bool) (yearsRegistered : Nat) : Bool :=
  legalPersonality || benefitsAccessNoPersonality yearsRegistered

/-- Source: Lei 23/2006 [corpo] art. 34 n.º 4 (vigor 2019-08-12). IPJ must send the list to the tax administration by 31 January of the year. -/
def listSentToTaxInTime (year : Nat) (sent : Date) : Bool := sent.y = year && sent ≤ ⟨year, 1, 31⟩

/-- Source: Lei 23/2006 [corpo] art. 37 n.º 2 (vigor 2019-08-12). Changes to the registered data must be notified within 30 days of their occurrence. -/
def changeNotifiedInTime (daysSinceChange : Nat) : Bool := daysSinceChange ≤ 30

/-- Reasons for cancelling registration (art. 39 n.º 1). -/
inductive CancelReason
  | longSuspension | requested | dissolved
  deriving DecidableEq, Repr

/-- Source: Lei 23/2006 [corpo] art. 39 n.º 1 a) (vigor 2019-08-12). A suspension lasts more than three years once `now` is after the third anniversary of its start. -/
def suspensionExceedsThreeYears (start now : Date) : Bool := ⟨start.y + 3, start.m, start.d⟩ < now

/-- Source: Lei 23/2006 [corpo] art. 39 n.º 1 (vigor 2019-08-12). Registration is cancelled for suspension over three years, on the entity's request, or on its dissolution. -/
def registrationCancelled (suspendedOverThreeYears requestedByEntity dissolved : Bool) : Bool :=
  suspendedOverThreeYears || requestedByEntity || dissolved

/-- Source: Lei 23/2006 [corpo] art. 39 n.º 2 (vigor 2019-08-12). IPDJ notifies the consulate of the cancellation for associations seated abroad. -/
def notifyConsulate (seatedAbroad cancelled : Bool) : Bool := seatedAbroad && cancelled

/-! ## Chapter VII: financial support -/

/-- Applicants for the Programa de Apoio Juvenil. -/
inductive PajApplicant
  | juvenileAssociation | informalGroup
  deriving DecidableEq, Repr

/-- Modalities of the PAJ (art. 40 n.º 2). -/
inductive PajModality
  | biennial | annual | occasional
  deriving DecidableEq, Repr

/-- Source: Lei 23/2006 [corpo] art. 40 n.º 2 (vigor 2019-08-12). PAJ: biennial and annual support only for juvenile associations; occasional support for juvenile associations and informal groups. -/
def pajModalityOpen (m : PajModality) (a : PajApplicant) : Bool :=
  match m, a with
  | .occasional, _ => true
  | _, .juvenileAssociation => true
  | _, .informalGroup => false

/-- Measures of the PAE (art. 40 n.º 5). -/
inductive PaeMeasure
  | occasional | annualHigherEd
  deriving DecidableEq, Repr

/-- Source: Lei 23/2006 [corpo] art. 40 n.º 5 (vigor 2019-08-12). PAE: measure 1 (occasional) for student associations of basic, secondary and higher education; measure 2 (annual) only for higher education. -/
def paeMeasureOpen (m : PaeMeasure) (higherEducation : Bool) : Bool :=
  match m with
  | .occasional => true
  | .annualHigherEd => higherEducation

/-- Source: Lei 23/2006 [corpo] art. 40 n.º 4 (vigor 2019-08-12). PAI measures may be granted only as biennial or annual support. -/
def paiModalityAllowed (m : PajModality) : Bool :=
  match m with
  | .occasional => false
  | _ => true

/-- Source: Lei 23/2006 [corpo] art. 40 n.º 6 (vigor 2019-08-12). Eligible structure expenses: up to 40 % of the expense of the supported activity (floor division). -/
def eligibleStructureExpense (structureExp activity : Cents) : Cents :=
  min structureExp (activity * 40 / 100)

/-- Source: Lei 23/2006 [corpo] art. 40 n.º 8 (vigor 2019-08-12). Annual subsidy of a student association: 0.25 % of the IAS per student, with a total minimum of 125 % of the IAS; the result is in units of 10^-5 cent (rates in milli-percent). -/
def studentSubsidy (ias : Cents) (students : Nat) : Int :=
  max (ias * 250 * (students : Int)) (ias * 125000)

/-- Source: Lei 23/2006 [corpo] art. 40 n.º 9 (vigor 2019-08-12). Federation dues are eligible in full, up to the value of the IAS. -/
def eligibleFederationDues (dues ias : Cents) : Cents := min dues ias

/-- Source: Lei 23/2006 [corpo] art. 40 n.º 10 (vigor 2019-08-12). Expenses for adopting organised accounting are eligible for all youth and student associations that wish to adopt it. -/
def accountingAdoptionEligible (wishesToAdopt : Bool) : Bool := wishesToAdopt

/-! ## Chapter VIII-IX -/

/-- Measures of art. 47 n.º 1. -/
inductive RegistryMeasure
  | suspension | cancellation
  deriving DecidableEq, Repr

/-- Source: Lei 23/2006 [corpo] art. 47 n.º 1 (vigor 1900-01-01). Breach of the obligations leads to suspension or cancellation of RNAJ inscription (besides other sanctions of the law). -/
def registryMeasures (breach : Bool) : List RegistryMeasure :=
  if breach then [.suspension, .cancellation] else []

/-- Source: Lei 23/2006 [corpo] art. 47 n.º 2 b) (vigor 1900-01-01). After an irregularity in the use or justification of support, the entity cannot apply for IPJ support for one year (start of the year is a parameter). -/
def barredFromSupport (barStart application : Date) : Bool :=
  barStart ≤ application && application < ⟨barStart.y + 1, barStart.m, barStart.d⟩

/-- Source: Lei 23/2006 [corpo] art. 47 n.º 2 a) (vigor 1900-01-01). On irregularity, the support is cancelled and everything unduly received is returned in full. -/
def refundDue (irregularity : Bool) (received : Cents) : Cents := if irregularity then received else 0

/-- Source: Lei 23/2006 [corpo] art. 51 n.º 1 (vigor 1900-01-01). Associations registered with IPJ before the law transit ex officio to the RNAJ once the mandatory requirements are met. -/
def transitsToRNAJ (previouslyRegistered requirementsMet : Bool) : Bool := previouslyRegistered && requirementsMet

/-- Source: Lei 23/2006 [corpo] art. 51 n.º 2 (vigor 1900-01-01). IPJ must notify the associations within 180 days (from `start`, a parameter). -/
def notifiedInTime (start notification : Date) : Bool := start ≤ notification && notification ≤ start.addDays 180

/-! ## Theorems -/

/-- The 80 %/35-year test of art. 3 n.º 1 b) is weaker than a) for the same facts, when the counts are consistent. -/
theorem meets3a_implies_3b (a : AssocFacts) (h1 : a.membersUpTo30 ≤ a.membersUpTo35)
    (h2 : a.execUpTo30 ≤ a.execUpTo35) (h3 : a.leaderAgeAtElection ≤ 30) :
    meets3a a = true → meets3b true a = true := by
  intro h
  simp only [meets3a, meets3b, Bool.and_eq_true, decide_eq_true_eq, Bool.true_and] at *
  omega

/-- A federation with no member association is recognised only if it represents none (cliff at 25 %). -/
theorem federation_threshold (m t : Nat) :
    federationRecognised m t = true ↔ t ≤ 4 * m := by
  simp [federationRecognised]; omega

/-- Federation recognition is monotone in the number of member associations. -/
theorem federation_monotone (m m' t : Nat) (h : m ≤ m') :
    federationRecognised m t = true → federationRecognised m' t = true := by
  simp [federationRecognised]; omega

/-- Two readings of art. 10 n.º 4 differ: with 10 present, 4 in favour, 1 against and 5 abstaining, approval
counts only if the denominator is the votes expressed. -/
theorem approval_readings_differ :
    statutesApproved 4 10 = false ∧ statutesApprovedOfVotes 4 1 = true := by decide

/-- If nobody abstains the two readings agree. -/
theorem approval_readings_agree (f a : Nat) : statutesApproved f (f + a) = statutesApprovedOfVotes f a := by
  simp [statutesApproved, statutesApprovedOfVotes]
  by_cases h : a < f <;> simp [h] <;> omega

/-- Reading A of art. 14 n.º 4 never exceeds reading B, and they differ: donations of 1000.00 against a cap of 1100.00. -/
theorem donation_A_le_B (d t : Int) (hd : 0 ≤ d) (ht : 0 ≤ t) : deductibleDonation d t ≤ deductibleDonationB d t := by
  have key : ∀ d c : Int, 0 ≤ d → 0 ≤ c → min (d * 120 / 100) c ≤ min d c * 120 / 100 := by
    intros; omega
  have cap : ∀ t : Int, 0 ≤ t → 0 ≤ t * 8 / 1000 := by intros; omega
  exact key d (t * 8 / 1000) hd (cap t ht)

theorem donation_readings_differ :
    deductibleDonation 100000 13750000 = 110000 ∧ deductibleDonationB 100000 13750000 = 120000 := by decide

/-- The IRS quota is exactly the floor of one two-hundredth (0.5 %) of the tax assessed. -/
theorem irsQuota_eq (x : Int) : irsQuota x = x / 200 := by
  have key : ∀ y : Int, y * 500 / 100000 = y / 200 := by intro y; omega
  exact key x

/-- The leaders table is monotone up to 20000 members. -/
theorem minLeaders_monotone_to_20000 (a b : Nat) (h : a ≤ b) (hb : b ≤ 20000) :
    minLeadersJuvenile a ≤ minLeadersJuvenile b := by
  simp only [minLeadersJuvenile]; repeat' (first | omega | split)

/-- Literal reading of art. 23 n.º 5: going from 20000 to 20001 members raises the minimum by 2 (22 instead of 20). -/
theorem literal_jump_at_20001 : minLeadersJuvenile 20000 = 20 ∧ minLeadersJuvenile 20001 = 22 := by decide

/-- Alternative reading: no jump; it stays 20 until 29999 members. -/
theorem alt_no_jump : minLeadersJuvenileAlt 20000 = 20 ∧ minLeadersJuvenileAlt 20001 = 20 ∧
    minLeadersJuvenileAlt 30000 = 21 := by decide

/-- The two readings of art. 23 n.º 5 agree up to 20000 members and the literal one is never smaller. -/
theorem literal_ge_alt (n : Nat) : minLeadersJuvenileAlt n ≤ minLeadersJuvenile n := by
  simp only [minLeadersJuvenileAlt, minLeadersJuvenile]
  repeat' (first | omega | split)

/-- Art. 40 n.º 8: below 500 students the minimum (125 % of the IAS) applies, above 500 the per-student amount. -/
theorem subsidy_threshold (ias : Cents) (n : Nat) (h : 0 ≤ ias) :
    (n ≤ 500 → studentSubsidy ias n = ias * 125000) ∧ (500 ≤ n → studentSubsidy ias n = ias * 250 * n) := by
  have key : ias * (250 * (n : Int)) = ias * 250 * n := by rw [Int.mul_assoc]
  constructor
  · intro hn
    have h1 : ias * (250 * (n : Int)) ≤ ias * 125000 :=
      Int.mul_le_mul_of_nonneg_left (by omega) h
    rw [key] at h1
    simp only [studentSubsidy]
    exact Int.max_eq_right (by omega)
  · intro hn
    have h1 : ias * 125000 ≤ ias * (250 * (n : Int)) :=
      Int.mul_le_mul_of_nonneg_left (by omega) h
    rw [key] at h1
    simp only [studentSubsidy]
    exact Int.max_eq_left (by omega)

/-- A suspension is not over three years on the third anniversary, but is the day after. -/
theorem suspension_boundary :
    suspensionExceedsThreeYears ⟨2020, 5, 1⟩ ⟨2023, 5, 1⟩ = false ∧
    suspensionExceedsThreeYears ⟨2020, 5, 1⟩ ⟨2023, 5, 2⟩ = true := by decide

/-- Art. 26 n.º 2: a third request in the same mandate is never grantable. -/
theorem third_leave_never (c w : Bool) (s f : Date) (n : Nat) (h : 2 ≤ n) :
    employeeLeaveGrantable c w n s f = false := by
  simp only [employeeLeaveGrantable]
  have : ¬ (n < 2) := by omega
  simp [this]

end Law.Acts.Lei_23_2006.P001
