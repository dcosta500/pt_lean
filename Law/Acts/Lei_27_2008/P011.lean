import Law.Common

/-!
# Lei 27/2008 (asylum and subsidiary protection): arts. 2, 9, 12 to 33

## Articles formalized (Lei 27/2008 [corpo])
* art. 2 (definitions that carry a test: minor, unaccompanied minor, family member, applicant, subsequent application,
  safe country of origin, refugee, person eligible for subsidiary protection, social group n.º 2),
* art. 9 (exclusion from refugee status and from subsidiary protection),
* art. 12 (effects of the application on irregular-entry proceedings),
* art. 13 (access: forwarding, registration and presentation deadlines, extension to family),
* art. 15 (duties: biometrics from age 6, at most 10 witnesses),
* art. 16 (declarations: notice window, waiver grounds), art. 17 (report: 3 days), art. 17-B (30-day needs assessment),
* art. 19 (accelerated procedure), art. 19-A (inadmissible requests), art. 20 (decision deadlines),
* art. 22, 25, 30 (judicial challenge deadlines 8, 5 and 10 days), art. 23 and 24 (border procedure: 12 weeks, 12 working days),
* art. 27 (provisional residence: six months), art. 28 (six-month merit decision, extension up to six more),
* art. 29 (proposal, 10 + 10 + 8 days), art. 33 (subsequent application).

## Modelling choices and readings
* Day, working-day and month counts are inputs already measured by the caller (`Nat`). The caller
  counts them by the rule of the law: «Salvo as exceções previstas na presente lei, os prazos nela
  previstos são contados em conformidade com o artigo 73.º do Regulamento (UE) 2024/1348» (art.
  84-A, in force since 2026-09-11). That regulation is not in the database and no calendar is
  built here.
* Judgment facts ("suspeitas graves", "motivos válidos", "necessário", "complexidade") are `Bool` inputs.
* Art. 2 definitions: "family already constituted before arrival" is an input. Item v) (adult responsible for a minor) is read
  as the adult responsible for a minor applicant or beneficiary. The definition of applicant uses the statute's "decisão final".
* Art. 9 n.º 4: persons to whom arts. 26 and 27 of the Código Penal apply (co-authors/instigators and accomplices) count for
  art. 9 n.º 1 c) and n.º 2 a), c); modelled by a second flag next to the direct one (`Involvement`).
* Art. 13 n.º 7 and 8: the five-day registration deadline runs from receipt of the information when the police received the
  application; the 15-day deadline of n.º 8 runs from the filing date in every case (literal text).
* Art. 19 n.º 1 k): the 20 % threshold is non-strict ("igual ou inferior") and is held in milli-percent.
* Art. 20: n.º 1 is two months, extended by two months (n.º 6) in the three listed cases only, giving four; the case of
  art. 19-A n.º 1 h) has its own 10 working days (n.º 7). Art. 28 n.º 6: the extension is at most six months.
* Art. 33: n.º 5 (indications of eligibility) and n.º 6 (no new evidence) are encoded as written. They are not exhaustive
  and can both apply (see `subsequentOutcome`, case `both`).

## Findings
None.

## Left out
Art. 2 definitions that only name a notion without a decidable test (a to j, o, p, r, y, z, aa to ar, n.º 1 q) beyond rules i) and ii),
and the content of the persecution notions n)), art. 13 n.º 5, art. 15 n.º 1 a) to d), f), g) (content of the duties), art. 16 n.º 1 and 6,
art. 17 n.º 1, art. 17-B n.º 1, 4 to 8, art. 20 n.º 4, the references to art. 110 CPTA in arts. 22, 25, 30, 33, art. 24 n.º 2 and 3,
art. 25 n.º 4 (legal aid), art. 27 n.º 2 and 4, art. 28 n.º 1, 3, 7, art. 29 n.º 1, 3, 6, art. 33 n.º 2 (names the SEF where
the other paragraphs name the AIMA). Art. 20 n.º 9 and art. 23 n.º 6 (counting inside the six months of art. 28 n.º 2) are only
checked in `art20_deadlines_fit_in_art28`.
-/

namespace Law.Acts.Lei_27_2008.P011

/-! ## Article 2 -/

/-- Source: Lei 27/2008 [corpo] art. 2 n.º 1 l) (vigor 2026-09-11). A minor is a third-country national or stateless person under 18 (strict). -/
def isMinor (thirdCountryOrStateless : Bool) (age : Nat) : Bool :=
  thirdCountryOrStateless && decide (age < 18)

/-- Source: Lei 27/2008 [corpo] art. 2 n.º 1 m) (vigor 2026-09-11). Unaccompanied minor: under 18 and either entered without a responsible adult and not yet taken in charge by one, or abandoned after entry. -/
def isUnaccompaniedMinor (thirdCountryOrStateless : Bool) (age : Nat)
    (enteredWithoutResponsibleAdult takenInChargeByAdult abandonedAfterEntry : Bool) : Bool :=
  isMinor thirdCountryOrStateless age &&
    ((enteredWithoutResponsibleAdult && !takenInChargeByAdult) || abandonedAfterEntry)

/-- Facts about one relative of an applicant or beneficiary, for art. 2 n.º 1 k). -/
structure Relative where
  /-- spouse or person in a de facto union (i) -/
  spouseOrPartner : Bool
  /-- is a child of the couple or of one of them (ii) -/
  childOfCouple : Bool
  childAge : Nat
  childUnmarried : Bool
  /-- adult child dependent on the couple or one of them (ii) -/
  childDependent : Bool
  /-- is a parent or other responsible adult of the applicant (iii) -/
  parentOrResponsibleAdult : Bool
  /-- is an adult responsible for a minor (v) -/
  adultResponsibleForMinor : Bool

/-- Source: Lei 27/2008 [corpo] art. 2 n.º 1 k) (vigor 2026-09-11). Family member: only if the family existed before arrival; spouse or partner, unmarried minor or dependent adult child, parent or responsible adult when the applicant is an unmarried minor, adult responsible for a minor. -/
def isFamilyMember (constitutedBeforeArrival applicantIsUnmarriedMinor : Bool) (r : Relative) : Bool :=
  constitutedBeforeArrival &&
    (r.spouseOrPartner ||
     (r.childOfCouple && r.childUnmarried && (decide (r.childAge < 18) || r.childDependent)) ||
     (applicantIsUnmarriedMinor && r.parentOrResponsibleAdult) ||
     r.adultResponsibleForMinor)

/-- Source: Lei 27/2008 [corpo] art. 2 n.º 1 ae) (vigor 2026-09-11). Applicant: third-country national or stateless person who filed an application not yet subject to a final decision. -/
def isApplicant (thirdCountryOrStateless filedApplication finalDecisionTaken : Bool) : Bool :=
  thirdCountryOrStateless && filedApplication && !finalDecisionTaken

/-- Source: Lei 27/2008 [corpo] art. 2 n.º 1 t) (vigor 2026-09-11). Subsequent application: a new application by the same applicant after a definitive decision on a previous one (by any Member State; withdrawal included). -/
def isSubsequentApplication (sameApplicant newApplication priorDefinitiveDecision : Bool) : Bool :=
  sameApplicant && newApplication && priorDefinitiveDecision

/-- Source: Lei 27/2008 [corpo] art. 2 n.º 1 q) i) ii) (vigor 2026-09-11). The safe-country-of-origin concept applies to an applicant only if the country is shown safe, the applicant is not in an excepted category and has not justified that the concept does not apply to them. -/
def safeCountryOfOriginApplies (countryShownSafe inExceptedCategory applicantJustifiesInapplicable : Bool) : Bool :=
  countryShownSafe && !inExceptedCategory && !applicantJustifiesInapplicable

/-- Source: Lei 27/2008 [corpo] art. 2 n.º 2 (vigor 2026-09-11). A social group may rest on gender identity or a common sexual orientation, but orientation does not include acts typified as crime; gender alone creates no presumption. -/
def socialGroupMayRestOn (genderIdentityOrOrientation orientationIncludesCriminalActs : Bool) : Bool :=
  genderIdentityOrOrientation && !orientationIncludesCriminalActs

/-! ## Article 9 -/

/-- Participation in a crime relevant for art. 9: direct, or through arts. 26 and 27 of the Código Penal (art. 9 n.º 4). -/
structure Involvement where
  direct : Bool
  viaArts26And27 : Bool

/-- Art. 9 n.º 4: persons covered by arts. 26 and 27 of the Código Penal count as well. -/
def Involvement.counts (i : Involvement) : Bool := i.direct || i.viaArts26And27

/-- Facts for art. 9. Suspicion fields stand for "existam suspeitas graves" (judgment). -/
structure ExclusionFacts where
  /-- n.º 1 a): covered by Convention art. 1 D, protection by a UN body other than UNHCR not ceased without definitive resolution -/
  unProtectionOtherThanUNHCR : Bool
  /-- n.º 1 a): that protection ceased without the situation being definitively resolved -/
  unProtectionCeasedUnresolved : Bool
  /-- n.º 1 b): authorities of the country of residence consider the person to have the rights and duties of nationals -/
  residenceCountryTreatsAsNational : Bool
  /-- c) i): crime against peace, war crime, crime against humanity -/
  crimeI : Involvement
  /-- c) ii): serious crime before arrival, or convicted of a serious crime after arrival -/
  crimeII : Involvement
  /-- c) iii): acts contrary to the purposes and principles of the United Nations -/
  crimeIII : Involvement
  /-- n.º 1 d): danger to the security of the Member State -/
  dangerToStateSecurity : Bool
  /-- n.º 2 b): danger or well-founded threat to internal or external security or public order -/
  dangerOrThreatSecurityOrPublicOrder : Bool
  /-- n.º 2 c): other crimes, punishable by imprisonment if committed in Portugal -/
  otherPunishableCrime : Involvement
  /-- n.º 2 c): left the country of origin solely to avoid the penalty -/
  leftOnlyToAvoidSanction : Bool

/-- Source: Lei 27/2008 [corpo] art. 9 n.º 1 c) n.º 4 (vigor 2026-09-11). Ground c) of n.º 1: grave suspicion of any of the three kinds of crime, including persons under arts. 26 and 27 CP. -/
def groundC (f : ExclusionFacts) : Bool :=
  f.crimeI.counts || f.crimeII.counts || f.crimeIII.counts

/-- Source: Lei 27/2008 [corpo] art. 9 n.º 1 a) b) c) d) (vigor 2026-09-11). Exclusion from refugee status: any of the grounds a) to d). -/
def excludedFromRefugeeStatus (f : ExclusionFacts) : Bool :=
  (f.unProtectionOtherThanUNHCR && !f.unProtectionCeasedUnresolved) ||
  f.residenceCountryTreatsAsNational || groundC f || f.dangerToStateSecurity

/-- Source: Lei 27/2008 [corpo] art. 9 n.º 2 a) b) c) n.º 4 (vigor 2026-09-11). Exclusion from subsidiary protection: ground c) of n.º 1, danger or threat to security or public order, or other punishable crime and departure solely to avoid sanction. -/
def excludedFromSubsidiaryProtection (f : ExclusionFacts) : Bool :=
  groundC f || f.dangerOrThreatSecurityOrPublicOrder ||
  (f.otherPunishableCrime.counts && f.leftOnlyToAvoidSanction)

/-- Source: Lei 27/2008 [corpo] art. 2 n.º 1 ac) (vigor 2026-09-11). Refugee: third-country national or stateless, outside the country, with a well-founded fear for a listed reason, unable or unwilling to seek its protection, and not excluded by art. 9. -/
def isRefugee (thirdCountryOrStateless outsideCountry wellFoundedFear unableOrUnwillingToSeekProtection : Bool)
    (f : ExclusionFacts) : Bool :=
  thirdCountryOrStateless && outsideCountry && wellFoundedFear && unableOrUnwillingToSeekProtection &&
    !excludedFromRefugeeStatus f

/-- Source: Lei 27/2008 [corpo] art. 2 n.º 1 x) (vigor 2026-09-11). Person eligible for subsidiary protection: not a refugee, substantial grounds to believe in a real risk of serious harm on return, unable or unwilling to seek protection, and art. 9 does not apply (n.º 2 grounds). -/
def isEligibleForSubsidiaryProtection (isRefugeeAlready substantialGroundsOfRealRisk unableOrUnwillingToSeekProtection : Bool)
    (f : ExclusionFacts) : Bool :=
  !isRefugeeAlready && substantialGroundsOfRealRisk && unableOrUnwillingToSeekProtection &&
    !excludedFromSubsidiaryProtection f

/-! ## Article 12 -/

/-- Source: Lei 27/2008 [corpo] art. 12 n.º 1 (vigor 2026-09-11). Filing an application does not suspend the administrative or criminal proceeding for irregular entry. -/
def applicationSuspendsEntryProceedings : Bool := false

/-- Source: Lei 27/2008 [corpo] art. 12 n.º 2 (vigor 2026-09-11). The final criminal decision comes after the protection decision. -/
def criminalFinalDecisionAllowed (protectionDecided : Bool) : Bool := protectionDecided

/-- Source: Lei 27/2008 [corpo] art. 12 n.º 3 (vigor 2026-09-11). The proceeding is closed if protection is granted. -/
def entryProceedingsArchived (protectionGranted : Bool) : Bool := protectionGranted

/-- Source: Lei 27/2008 [corpo] art. 12 n.º 4 (vigor 2026-09-11). Application and decision are communicated to the proceeding's entity within five working days. -/
def communicationToProceedingOnTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 5)

/-! ## Article 13 -/

/-- Source: Lei 27/2008 [corpo] art. 13 n.º 1 (vigor 2026-09-11). The application is filed when the person personally states to AIMA or a police authority the intention to obtain protection. -/
def applicationFiled (thirdCountryOrStateless statedPersonally toAimaOrPolice : Bool) : Bool :=
  thirdCountryOrStateless && statedPersonally && toAimaOrPolice

/-- Source: Lei 27/2008 [corpo] art. 13 n.º 2 (vigor 2026-09-11). A police authority forwards the application to AIMA at the latest within three working days. -/
def policeForwardingOnTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 3)

/-- Source: Lei 27/2008 [corpo] art. 13 n.º 4 (vigor 2026-09-11). Extension to accompanying family members (minor or adult) may be requested until the decision, and needs their prior express consent, otherwise it is inadmissible. -/
def extensionToFamilyAdmissible (beforeDecision accompanying priorExpressConsent : Bool) : Bool :=
  beforeDecision && accompanying && priorExpressConsent

/-- Source: Lei 27/2008 [corpo] art. 13 n.º 6 (vigor 2026-09-11). A minor applicant may apply in their own name. -/
def minorMayApplyInOwnName : Bool := true

/-- Source: Lei 27/2008 [corpo] art. 13 n.º 7 n.º 8 (vigor 2026-09-11). Registration deadline: five days from filing (from receipt of the information if filed with the police), or at most 15 days from filing when the number of applications is disproportionate. -/
def registrationDeadlineMet (disproportionateNumber viaPolice : Bool)
    (daysFromFiling daysFromReceipt : Nat) : Bool :=
  if disproportionateNumber then decide (daysFromFiling ≤ 15)
  else if viaPolice then decide (daysFromReceipt ≤ 5) else decide (daysFromFiling ≤ 5)

/-- Source: Lei 27/2008 [corpo] art. 13 n.º 9 (vigor 2026-09-11). After a transfer to Portugal, the application is lodged at the latest 21 days after the person identifies themselves to the authorities. -/
def transferApplicationOnTime (daysSinceIdentification : Nat) : Bool := decide (daysSinceIdentification ≤ 21)

/-- Source: Lei 27/2008 [corpo] art. 13 n.º 10 (vigor 2026-09-11). The application is deemed filed at AIMA's registration when the applicant declares in the preliminary inquiry that they have no further elements or documents. -/
def deemedFiledAtRegistration (registered declaresNoFurtherDocuments : Bool) : Bool :=
  registered && declaresNoFurtherDocuments

/-- Source: Lei 27/2008 [corpo] art. 13 n.º 11 (vigor 2026-09-11). Applicant with further elements must present them in person within 21 days of registration. -/
def furtherDocumentsOnTime (daysSinceRegistration : Nat) : Bool := decide (daysSinceRegistration ≤ 21)

/-! ## Article 15 -/

/-- Source: Lei 27/2008 [corpo] art. 15 n.º 1 e) (vigor 2026-09-11). The duty to allow biometric collection applies from age 6 inclusive. -/
def mustAllowBiometrics (age : Nat) : Bool := decide (6 ≤ age)

/-- Source: Lei 27/2008 [corpo] art. 15 n.º 2 (vigor 2026-09-11). At most 10 witnesses may be presented. -/
def witnessesWithinLimit (n : Nat) : Bool := decide (n ≤ 10)

/-! ## Article 16 and 17 -/

/-- Source: Lei 27/2008 [corpo] art. 16 n.º 2 (vigor 2026-09-11). Declarations are individual unless the presence of family members is considered necessary. -/
def declarationsIndividual (familyPresenceNecessary : Bool) : Bool := !familyPresenceNecessary

/-- Source: Lei 27/2008 [corpo] art. 16 n.º 3 (vigor 2026-09-11). AIMA notifies the applicant at once to give declarations within a window of two to five days. -/
def declarationsDateValid (daysAfterNotice : Nat) : Bool := decide (2 ≤ daysAfterNotice ∧ daysAfterNotice ≤ 5)

/-- Source: Lei 27/2008 [corpo] art. 16 n.º 5 (vigor 2026-09-11). Declarations can be waived only in cases a), b), d), e), f) (c is repealed). -/
def declarationsMayBeWaived (favourableDecisionPossible permanentlyIncapable notInadmissibleOnEvidence
    subsequentWrittenPreliminary inadmissibleUnderArt19A1b : Bool) : Bool :=
  favourableDecisionPossible || permanentlyIncapable || notInadmissibleOnEvidence ||
  subsequentWrittenPreliminary || inadmissibleUnderArt19A1b

/-- Source: Lei 27/2008 [corpo] art. 16 n.º 7 (vigor 2026-09-11). The absence of an interview does not prevent the decision when sufficient efforts were made to offer it. -/
def decisionMayProceedWithoutInterview (sufficientEffortsMade : Bool) : Bool := sufficientEffortsMade

/-- Source: Lei 27/2008 [corpo] art. 17 n.º 2 (vigor 2026-09-11). The report is notified and the applicant may respond within three days, which is the prior hearing. -/
def reportResponseOnTime (daysSinceNotice : Nat) : Bool := decide (daysSinceNotice ≤ 3)

/-- Source: Lei 27/2008 [corpo] art. 17 n.º 4 (vigor 2026-09-11). Refusal to confirm the report is recorded but does not prevent the decision. -/
def refusalBlocksDecision : Bool := false

/-! ## Article 17-B -/

/-- Source: Lei 27/2008 [corpo] art. 17-B n.º 2 (vigor 2026-09-11). The needs assessment must be complete within 30 days of filing. -/
def needsAssessmentOnTime (daysSinceFiling : Nat) : Bool := decide (daysSinceFiling ≤ 30)

/-- Source: Lei 27/2008 [corpo] art. 17-B n.º 3 (vigor 2026-09-11). The assessment is re-examined on a relevant change of circumstances or when a need appears after completion. -/
def needsAssessmentReexamined (relevantChange needAppearsAfterCompletion : Bool) : Bool :=
  relevantChange || needAppearsAfterCompletion

/-! ## Article 19 -/

/-- Facts for the accelerated procedure of art. 19 n.º 1. Judgment elements are Bool inputs. -/
structure AcceleratedFacts where
  misledAuthorities : Bool
  likelyDestroyedDocumentsInBadFaith : Bool
  incoherentOrFalseStatements : Bool
  enteredOrStayedIllegally : Bool
  enteredLegally : Bool
  notAppliedAsSoonAsPossible : Bool
  validReasonForDelay : Bool
  onlyIrrelevantIssues : Bool
  fromSafeCountryOfOrigin : Bool
  subsequentNotInadmissible : Bool
  onlyToDelayRemoval : Bool
  dangerToSecurityOrPublicOrder : Bool
  refusesBiometrics : Bool
  /-- recent Eurostat EU-average share of protection decisions for the nationality, in milli-percent -/
  eurostatRecognitionRate : Nat
  significantChangesInCountry : Bool
  categoryNotRepresented : Bool

/-- Source: Lei 27/2008 [corpo] art. 19 n.º 1 k) (vigor 1900-01-01). Ground k): recognition rate at most 20 % (non-strict), unless the decision body finds significant changes or a category for which the rate is not representative. -/
def lowRecognitionGround (f : AcceleratedFacts) : Bool :=
  decide (f.eurostatRecognitionRate ≤ 20000) && !f.significantChangesInCountry && !f.categoryNotRepresented

/-- Source: Lei 27/2008 [corpo] art. 19 n.º 1 a) to l) (vigor 1900-01-01). The accelerated procedure applies when any of the twelve grounds a) to l) holds. -/
def acceleratedProcedure (f : AcceleratedFacts) : Bool :=
  f.misledAuthorities || f.likelyDestroyedDocumentsInBadFaith || f.incoherentOrFalseStatements ||
  (f.enteredOrStayedIllegally && f.notAppliedAsSoonAsPossible && !f.validReasonForDelay) ||
  f.onlyIrrelevantIssues || f.fromSafeCountryOfOrigin || f.subsequentNotInadmissible ||
  f.onlyToDelayRemoval || f.dangerToSecurityOrPublicOrder || f.refusesBiometrics ||
  lowRecognitionGround f ||
  (f.enteredLegally && f.notAppliedAsSoonAsPossible && !f.validReasonForDelay)

/-- Source: Lei 27/2008 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Manifestly unfounded: under this procedure the applicant does not meet the conditions for protection. -/
def manifestlyUnfounded (underAcceleratedProcedure meetsConditions : Bool) : Bool :=
  underAcceleratedProcedure && !meetsConditions

/-! ## Article 19-A -/

/-- Facts for art. 19-A n.º 1 (a, f revoked). -/
structure InadmissibilityFacts where
  protectedInOtherMemberState : Bool
  nonMemberFirstCountryOfAsylum : Bool
  nonMemberSafeThirdCountry : Bool
  subsequentWithoutNewElements : Bool
  internationalCriminalCourtRelocation : Bool
  /-- g): relevant circumstances not assessed by that court that could not legally be put to it -/
  newRelevantCircumstancesNotAssessed : Bool
  returnDecisionUnderDirective : Bool
  workingDaysAfterReturnDecision : Nat
  informedOfConsequences : Bool
  newElementsSinceDeadline : Bool

/-- Source: Lei 27/2008 [corpo] art. 19-A n.º 1 h) (vigor 1900-01-01). Ground h): return decision, application more than seven working days after receipt (strict), applicant informed, no new elements since. -/
def lateAfterReturnDecision (f : InadmissibilityFacts) : Bool :=
  f.returnDecisionUnderDirective && decide (7 < f.workingDaysAfterReturnDecision) &&
  f.informedOfConsequences && !f.newElementsSinceDeadline

/-- Source: Lei 27/2008 [corpo] art. 19-A n.º 1 b) c) d) e) g) h) (vigor 1900-01-01). Inadmissible if any ground b), c), d), e), g), h) holds; g) fails if new relevant circumstances were not assessed. -/
def inadmissible (f : InadmissibilityFacts) : Bool :=
  f.protectedInOtherMemberState || f.nonMemberFirstCountryOfAsylum || f.nonMemberSafeThirdCountry ||
  f.subsequentWithoutNewElements ||
  (f.internationalCriminalCourtRelocation && !f.newRelevantCircumstancesNotAssessed) ||
  lateAfterReturnDecision f

/-- Source: Lei 27/2008 [corpo] art. 19-A n.º 3 (vigor 1900-01-01). A decision based exclusively on c) or d) requires delivering a document, in the third country's language, saying the merits were not examined. -/
def documentForThirdCountryRequired (f : InadmissibilityFacts) : Bool :=
  (f.nonMemberFirstCountryOfAsylum || f.nonMemberSafeThirdCountry) &&
  !(f.protectedInOtherMemberState || f.subsequentWithoutNewElements ||
    (f.internationalCriminalCourtRelocation && !f.newRelevantCircumstancesNotAssessed) || lateAfterReturnDecision f)

/-- Procedure track of an application. -/
inductive Track
  | inadmissible
  | accelerated
  | ordinary
  deriving DecidableEq, Repr

/-- Source: Lei 27/2008 [corpo] art. 19-A n.º 2 (vigor 1900-01-01). Inadmissible cases skip the merits (so take precedence over the accelerated grounds). -/
def track (i : InadmissibilityFacts) (a : AcceleratedFacts) : Track :=
  if inadmissible i then .inadmissible else if acceleratedProcedure a then .accelerated else .ordinary

/-! ## Article 20 -/

/-- Source: Lei 27/2008 [corpo] art. 20 n.º 1 n.º 6 (vigor 1900-01-01). Months to decide an inadmissible application: two, plus two more if extended for a disproportionate number, complexity or the applicant's breach of art. 15. -/
def inadmissibleDecisionMonths (disproportionate complexity breachOfArt15 extended : Bool) : Nat :=
  if extended && (disproportionate || complexity || breachOfArt15) then 4 else 2

/-- Source: Lei 27/2008 [corpo] art. 20 n.º 3 (vigor 1900-01-01). Months, from filing, for the accelerated procedure decision. -/
def acceleratedDecisionMonths : Nat := 3

/-- Source: Lei 27/2008 [corpo] art. 20 n.º 7 (vigor 1900-01-01). Working days to decide a case of art. 19-A n.º 1 h). -/
def returnDecisionCaseWorkingDays : Nat := 10

/-- Source: Lei 27/2008 [corpo] art. 20 n.º 8 (vigor 1900-01-01). The decision is notified within two days. -/
def notificationOnTime (daysAfterDecision : Nat) : Bool := decide (daysAfterDecision ≤ 2)

/-! ## Articles 22, 25, 30 and 33 n.º 6: judicial challenge -/

/-- Source: Lei 27/2008 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Challenge of the AIMA board decision within eight days. -/
def challengeOnTimeArt22 (days : Nat) : Bool := decide (days ≤ 8)

/-- Source: Lei 27/2008 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Challenge of the border-procedure decision within five days. -/
def challengeOnTimeArt25 (days : Nat) : Bool := decide (days ≤ 5)

/-- Source: Lei 27/2008 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Challenge of a refusal after the ordinary procedure within 10 days. -/
def challengeOnTimeArt30 (days : Nat) : Bool := decide (days ≤ 10)

/-! ## Articles 23 and 24: border procedure -/

/-- Source: Lei 27/2008 [corpo] art. 23 n.º 1 n.º 3 n.º 4 (vigor 1900-01-01). The border regime applies to those refused entry who applied at the border or in a transit zone (or are intercepted, landed after rescue or relocated), except art. 53 of Regulation 2024/1348 cases and when national capacity is reached; unaccompanied minors only in art. 42 n.º 3 b) circumstances. -/
def borderProcedureApplies (entryNotAuthorised inScope art53Exception capacityReached unaccompaniedMinor art42_3bCircumstances : Bool) : Bool :=
  entryNotAuthorised && inScope && !art53Exception && !capacityReached &&
  (!unaccompaniedMinor || art42_3bCircumstances)

/-- Source: Lei 27/2008 [corpo] art. 23 n.º 5 (vigor 1900-01-01). Maximum duration of the border procedure: 12 weeks (84 days) from registration. -/
def borderProcedureWithinLimit (daysSinceRegistration : Nat) : Bool := decide (daysSinceRegistration ≤ 12 * 7)

/-- Source: Lei 27/2008 [corpo] art. 24 n.º 4 (vigor 1900-01-01). The AIMA board decides in the border procedure within 12 working days. -/
def borderDecisionOnTime (workingDays : Nat) : Bool := decide (workingDays ≤ 12)

/-- Source: Lei 27/2008 [corpo] art. 24 n.º 5 (vigor 1900-01-01). Border decision notice: in writing, with the challenge rights, in a language understood or reasonably presumed. -/
def borderNotificationValid (inWriting informsChallengeRights understoodLanguage : Bool) : Bool :=
  inWriting && informsChallengeRights && understoodLanguage

/-! ## Articles 27 and 28 -/

/-- Source: Lei 27/2008 [corpo] art. 27 n.º 1 n.º 3 (vigor 1900-01-01). Provisional residence authorisation on acceptance (also for family members to whom the effects are extended): valid six months from the acceptance decision. -/
def provisionalPermitMonths : Nat := 6

/-- Source: Lei 27/2008 [corpo] art. 27 n.º 1 (vigor 1900-01-01). It is renewable until the final decision or, in the art. 31 case, until that period expires. -/
def provisionalPermitRenewable (accepted finalDecisionTaken art31PeriodExpired : Bool) : Bool :=
  accepted && !finalDecisionTaken && !art31PeriodExpired

/-- Source: Lei 27/2008 [corpo] art. 28 n.º 2 n.º 6 (vigor 1900-01-01). Months, from filing, to decide an accepted application on the merits: six, extended by at most six more (never beyond twelve) in the three listed cases. -/
def meritDecisionMonths (disproportionate complexity breachOfArt15 : Bool) (extensionMonths : Nat) : Nat :=
  6 + (if disproportionate || complexity || breachOfArt15 then min extensionMonths 6 else 0)

/-! ## Article 29 -/

/-- Source: Lei 27/2008 [corpo] art. 29 n.º 2 (vigor 1900-01-01). The applicant may comment on the proposal within 10 days. -/
def proposalResponseOnTime (days : Nat) : Bool := decide (days ≤ 10)

/-- Source: Lei 27/2008 [corpo] art. 29 n.º 4 (vigor 1900-01-01). After the comment period the proposal is presented to the Government member within 10 days. -/
def proposalForwardedOnTime (days : Nat) : Bool := decide (days ≤ 10)

/-- Source: Lei 27/2008 [corpo] art. 29 n.º 5 (vigor 1900-01-01). The Government member decides within eight days of the presentation. -/
def governmentDecisionOnTime (days : Nat) : Bool := decide (days ≤ 8)

/-! ## Article 33 -/

/-- Source: Lei 27/2008 [corpo] art. 33 n.º 1 (vigor 1900-01-01). A subsequent application is possible only after a definitive decision (by any Member State). -/
def subsequentApplicationPossible (priorDefinitiveDecision : Bool) : Bool := priorDefinitiveDecision

/-- Source: Lei 27/2008 [corpo] art. 33 n.º 4 (vigor 1900-01-01). Preliminary assessment within 10 days of presentation. -/
def preliminaryAssessmentOnTime (days : Nat) : Bool := decide (days ≤ 10)

/-- Result of the preliminary assessment of a subsequent application. -/
inductive SubsequentOutcome
  | proceeds
  | notAccepted
  | both
  | unregulated
  deriving DecidableEq, Repr

/-- Source: Lei 27/2008 [corpo] art. 33 n.º 5 n.º 6 (vigor 1900-01-01). With indications of eligibility the procedure follows art. 27 ff.; with no new evidence the board decides non-acceptance as inadmissible; both can apply and neither may. -/
def subsequentOutcome (indicationsOfEligibility noNewEvidence : Bool) : SubsequentOutcome :=
  match indicationsOfEligibility, noNewEvidence with
  | true, false => .proceeds
  | false, true => .notAccepted
  | true, true => .both
  | false, false => .unregulated

/-- Source: Lei 27/2008 [corpo] art. 33 n.º 6 (vigor 1900-01-01). Challenge of the non-acceptance decision within five days. -/
def challengeOnTimeArt33 (days : Nat) : Bool := decide (days ≤ 5)

/-- Source: Lei 27/2008 [corpo] art. 33 n.º 8 (vigor 1900-01-01). The appeal on that challenge has devolutive (not suspensive) effect. -/
def appealSuspendsDecision : Bool := false

/-- Source: Lei 27/2008 [corpo] art. 33 n.º 9 (vigor 1900-01-01). When the applicant is in national territory the decision is also communicated to PSP for the removal procedure. -/
def decisionCommunicatedToPSP (inNationalTerritory : Bool) : Bool := inNationalTerritory

/-! ## Theorems -/

/-- Art. 9: a c) ground excludes from both statuses. -/
theorem groundC_excludes_both (f : ExclusionFacts) (h : groundC f = true) :
    excludedFromRefugeeStatus f = true ∧ excludedFromSubsidiaryProtection f = true := by
  unfold excludedFromRefugeeStatus excludedFromSubsidiaryProtection
  simp [h]

/-- Art. 9 n.º 1 d) versus n.º 2 b): a danger to State security excludes from refugee status but, on the text, not from
subsidiary protection unless the broader n.º 2 b) ground is also found. -/
theorem state_security_only_excludes_refugee :
    ∃ f : ExclusionFacts, excludedFromRefugeeStatus f = true ∧ excludedFromSubsidiaryProtection f = false :=
  ⟨{ unProtectionOtherThanUNHCR := false, unProtectionCeasedUnresolved := false,
     residenceCountryTreatsAsNational := false,
     crimeI := ⟨false, false⟩, crimeII := ⟨false, false⟩, crimeIII := ⟨false, false⟩,
     dangerToStateSecurity := true, dangerOrThreatSecurityOrPublicOrder := false,
     otherPunishableCrime := ⟨false, false⟩, leftOnlyToAvoidSanction := false }, by decide⟩

/-- Art. 9 n.º 4: a person covered only by arts. 26 and 27 CP is excluded like a direct author. -/
theorem art26_27_counts (f : ExclusionFacts) (h : f.crimeI = ⟨false, true⟩) :
    groundC f = true := by
  simp [groundC, Involvement.counts, h]

/-- Art. 2 ac) and x): a refugee is never eligible for subsidiary protection (x requires "não possa ser considerado refugiado"). -/
theorem refugee_not_subsidiary (a b c d e g : Bool) (f : ExclusionFacts) :
    isEligibleForSubsidiaryProtection (isRefugee a b c d f) e g f = true → isRefugee a b c d f = false := by
  intro h
  simp [isEligibleForSubsidiaryProtection] at h
  simp [h]

/-- Art. 13 n.º 7 and 8: the extended 15-day deadline is never shorter, so a registration on time under five days is on time
when the volume is disproportionate and the filing date is the start. -/
theorem registration_five_days_implies_fifteen (viaPolice : Bool) (df dr : Nat)
    (h : registrationDeadlineMet false false df dr = true) :
    registrationDeadlineMet true viaPolice df dr = true := by
  simp [registrationDeadlineMet] at *
  omega

/-- Art. 13 n.º 7: filing with the police gives extra time: counted from receipt, a case can be on time only because of the
later start. -/
theorem police_start_gives_extra_time :
    ∃ df dr, registrationDeadlineMet false true df dr = true ∧ registrationDeadlineMet false false df dr = false :=
  ⟨6, 5, by decide⟩

/-- Art. 15 n.º 1 e): the age limit is non-strict, a six-year-old is covered, a five-year-old is not. -/
theorem biometrics_age_cliff : mustAllowBiometrics 6 = true ∧ mustAllowBiometrics 5 = false := by decide

/-- Art. 19 n.º 1 d) and l): "entered or stayed illegally" and "entered legally" together cover every applicant who did not
apply as soon as possible without valid reason, so that failure is a ground whatever the manner of entry. -/
theorem late_application_ground_regardless_of_entry (f : AcceleratedFacts)
    (hentry : f.enteredOrStayedIllegally = true ∨ f.enteredLegally = true)
    (hlate : f.notAppliedAsSoonAsPossible = true) (hno : f.validReasonForDelay = false) :
    acceleratedProcedure f = true := by
  unfold acceleratedProcedure
  rcases hentry with h | h <;> simp [h, hlate, hno]

/-- Art. 19 n.º 1 k): exactly 20 % is covered, 20,001 % is not. -/
theorem recognition_rate_threshold_non_strict (f : AcceleratedFacts)
    (hs : f.significantChangesInCountry = false) (hc : f.categoryNotRepresented = false) :
    (f.eurostatRecognitionRate = 20000 → lowRecognitionGround f = true) ∧
    (f.eurostatRecognitionRate = 20001 → lowRecognitionGround f = false) := by
  constructor <;> intro h <;> simp [lowRecognitionGround, hs, hc, h]

/-- Art. 19-A n.º 1 h): exactly seven working days is on time (not late), eight is late. -/
theorem return_decision_seven_days_cliff (f : InadmissibilityFacts)
    (h1 : f.returnDecisionUnderDirective = true) (h2 : f.informedOfConsequences = true)
    (h3 : f.newElementsSinceDeadline = false) :
    (f.workingDaysAfterReturnDecision = 7 → lateAfterReturnDecision f = false) ∧
    (f.workingDaysAfterReturnDecision = 8 → lateAfterReturnDecision f = true) := by
  constructor <;> intro h <;> simp [lateAfterReturnDecision, h1, h2, h3, h]

/-- Art. 19-A n.º 2: an inadmissible application takes the inadmissible track whatever the accelerated grounds. -/
theorem inadmissible_overrides_accelerated (i : InadmissibilityFacts) (a : AcceleratedFacts)
    (h : inadmissible i = true) : track i a = .inadmissible := by
  simp [track, h]

/-- Art. 19 n.º 1 g): a subsequent application that is inadmissible (art. 19-A) never reaches the accelerated track. -/
theorem inadmissible_subsequent_not_accelerated (i : InadmissibilityFacts) (a : AcceleratedFacts)
    (h : inadmissible i = true) : track i a ≠ .accelerated := by
  simp [track, h]

/-- Art. 20 n.º 9 with art. 28 n.º 2: each decision deadline of art. 20 n.º 1 and 3 (at most four months) fits inside
the six months of art. 28 n.º 2. -/
theorem art20_deadlines_fit_in_art28 (a b c e : Bool) :
    inadmissibleDecisionMonths a b c e ≤ 6 ∧ acceleratedDecisionMonths ≤ 6 := by
  unfold inadmissibleDecisionMonths acceleratedDecisionMonths
  split <;> omega

/-- Art. 20 n.º 6: the extension is not available unless one of the three cases holds. -/
theorem no_extension_without_ground (e : Bool) : inadmissibleDecisionMonths false false false e = 2 := by
  simp [inadmissibleDecisionMonths]

/-- Art. 28 n.º 6: the total never exceeds twelve months, however long an extension is requested. -/
theorem merit_decision_at_most_twelve (a b c : Bool) (n : Nat) : meritDecisionMonths a b c n ≤ 12 := by
  unfold meritDecisionMonths
  split <;> omega

/-- Art. 28 n.º 2: without a ground the six months stay. -/
theorem merit_decision_six_without_ground (n : Nat) : meritDecisionMonths false false false n = 6 := by
  simp [meritDecisionMonths]

/-- Art. 29 n.º 2, 4, 5: the three steps from notification of the proposal to the ministerial decision take at most 28 days
when each is on time (the 10 + 10 + 8 days run one after the other). -/
theorem proposal_chain_at_most_28_days (a b c : Nat)
    (h1 : proposalResponseOnTime a = true) (h2 : proposalForwardedOnTime b = true)
    (h3 : governmentDecisionOnTime c = true) : a + b + c ≤ 28 := by
  simp [proposalResponseOnTime, proposalForwardedOnTime, governmentDecisionOnTime] at *
  omega

/-- Arts. 22, 25 and 30: the challenge window is shortest in the border procedure (5 days), then 8, then 10 days: a challenge
filed on day 6 is late in the border procedure but on time in the other two. -/
theorem challenge_windows_differ :
    challengeOnTimeArt25 6 = false ∧ challengeOnTimeArt22 6 = true ∧ challengeOnTimeArt30 6 = true ∧
    challengeOnTimeArt22 9 = false ∧ challengeOnTimeArt30 9 = true := by decide

/-- Art. 33 n.º 5 and 6: the two rules overlap when there are indications of eligibility but no new evidence; the text does
not say which prevails. -/
theorem subsequent_rules_overlap : subsequentOutcome true true = .both := rfl

/-- Art. 33 n.º 5 and 6: and neither speaks when there are no indications and new evidence exists. -/
theorem subsequent_rules_gap : subsequentOutcome false false = .unregulated := rfl

/-- Art. 23 n.º 5: the border procedure has the day boundary at exactly 84 days. -/
theorem border_limit_84 : borderProcedureWithinLimit 84 = true ∧ borderProcedureWithinLimit 85 = false := by decide

/-- Art. 23 n.º 4: an unaccompanied minor is not subject to the border procedure outside art. 42 n.º 3 b). -/
theorem unaccompanied_minor_excluded (a b c d : Bool) :
    borderProcedureApplies a b c d true false = false := by
  simp [borderProcedureApplies]

end Law.Acts.Lei_27_2008.P011
