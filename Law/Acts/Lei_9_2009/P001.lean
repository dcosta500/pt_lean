import Law.Common

/-!
# Lei 9/2009 (recognition of professional qualifications), batch P001

## Articles formalized
1, 2 (only the decidable parts: n.º 1 u), n.º 1 m), n.º 2, n.º 4), 2-B, 2-C, 2-D, 2-E, 3, 5,
6, 9, 10, 11, 14.

## Modelling choices and readings
* Periods.  A "semana" is 7 days and a "mês" is a calendar month (`addMonths`; when the target
  month is shorter the last day of that month is used).  Periods that follow one another are
  chained (`addMonths (addMonths d 1) 2`). The periods run without stopping on weekends or
  holidays: «A contagem dos prazos previstos na presente lei é efetuada em dias corridos» (Lei
  9/2009 [decreto] art. 54, vigor 2021-06-01).  No period of this batch is fixed in days.  The day
  of the event is not counted (Código Civil art. 279 b)).  The move of an end on a Sunday or a
  holiday to the first working day (Código Civil art. 279 e)) is not modelled.  A decision on the
  last day of a period is in time (`deadline < d` means late).
* Tacit approval is `lapsedWithoutDecision`: the deadline has passed and no decision was made on or before it.
* Art. 2-B n.º 3: we read "no prazo de uma semana" after "para corrigir" as the applicant's week to correct,
  starting at the notification (the authority itself has one week from receipt to acknowledge and notify).
  n.º 4's extra week is granted only if the authority decides to (`pode`) and the impediment is proved and timely.
* Art. 2-D n.º 9/10: the two-week extensions are added after the base period (one month or two months).  n.º 11's
  "ou de organização da prova de aptidão" is read as a second trigger for automatic issuance: a test was required,
  and was not organised by the deadline.
* Art. 6: the stages are modelled by `Art6Stage`, with the date that starts each period passed in.
* Art. 9: qualification levels are assigned from the *duration* of a post-secondary diploma only (levels c-i, d, e);
  the statute also looks at the kind of institution and of access, which we take as already established.
  Durations are in months.
* Art. 10 n.º 5: both readings of "Sem prejuízo do disposto nos n.os 1 a 4" are modelled (`literalVerdict`,
  `derogationVerdict`).
* Judgement facts ("divergência substancial", "estrita necessidade", "justo impedimento", "razões imperiosas") are Bool inputs.
* Art. 14 is carried with vigor 1900-01-01 in the DB (no date available); it is formalized as stated.

## Findings
* `art9_levels_d_e_overlap` / `art9_four_year_diploma_is_d_and_e`: a four-year post-secondary diploma satisfies both
  alínea d) ("não superior a quatro") and alínea e) ("duração mínima de quatro anos"); art. 11 n.º 8-9 treat d) and
  e) differently (see `art10_11_row_a`).
* `art10_n5_literal_is_vacuous`: art. 10 n.º 5 ("Sem prejuízo do disposto nos n.os 1 a 4 ... pode recusar") read
  literally never changes any outcome, because anyone holding the alínea a) declaration required by another Member
  State is already entitled under n.º 1; read as a derogation (`derogation_differs`) it works.
* `art11_n7_cites_wrong_alinea`: art. 11 n.º 7 cites the "parte final da alínea l) do n.º 1 do artigo 2.º", but
  alínea l) is the definition of IMI; the non-EU rule is in the final part of alínea u), as n.º 11 repeats.

## Left out
Arts 2 (definitions other than those above), 2-B n.º 1-2 (portal, assistance), 2-C n.º 1, 4-6 beyond the flags given,
2-E data-protection responsibilities (n.º 2, 7-10, 13-14), 3 n.º 2 and 4, 5 n.º 6-10 (model and publication),
6 n.º 13, 11 n.º 12 are procedural or organisational and only partly encoded.
-/

namespace Law.Acts.Lei_9_2009.P001

open Law

/-! ## Helpers -/

/-- Add `n` calendar months; if the target month is shorter, clamp to its last day. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.y * 12 + (t.m - 1) + n
  let y := k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The deadline has passed on `today` and no decision was made on or before it (tacit approval trigger). -/
def lapsedWithoutDecision (deadline today : Date) (decision : Option Date) : Bool :=
  decide (deadline < today) &&
    (match decision with
     | none => true
     | some d => decide (deadline < d))

/-- Dates a period starting on `start` of `n` weeks ends. -/
def addWeeks (start : Date) (n : Nat) : Date := start.addDays (7 * n)

/-! ## Art. 1 -/

/-- Nationality classes relevant to art. 1 n.º 6. -/
inductive Nationality
  | memberState
  | eeaNonMemberSignatory
  | other
  deriving DecidableEq, Repr

/-- Facts that decide the scope of the law. -/
structure Art1Facts where
  nationality : Nationality
  /-- n.º 6 b): did a professional internship outside the home Member State. -/
  internshipOutsideHomeState : Bool
  regulatedProfession : Bool
  /-- The profession is covered by another specific regime (n.º 1, n.º 5 b)). -/
  coveredByOtherSpecificRegime : Bool
  isNotary : Bool

/-- Source: Lei 9/2009 [decreto] art. 1 n.º 6 (vigor 2021-06-01). Personal scope: national of an EU Member State or of an
EEA signatory State (a), or of a Member State who did an internship outside the home State (b). -/
def personalScope (f : Art1Facts) : Bool :=
  f.nationality == .memberState || f.nationality == .eeaNonMemberSignatory ||
    (f.nationality == .memberState && f.internshipOutsideHomeState)

/-- Source: Lei 9/2009 [decreto] art. 1 n.ºs 1, 6 and 8 (vigor 2021-06-01). The law applies to a regulated profession
not covered by another specific regime, to persons in personal scope, never to notaries. -/
def lawApplies (f : Art1Facts) : Bool :=
  personalScope f && f.regulatedProfession && !f.coveredByOtherSpecificRegime && !f.isNotary

/-- Source: Lei 9/2009 [decreto] art. 1 n.º 2 (vigor 2021-06-01). Qualifications obtained outside the EU are covered
by (a)(i) subsequent recognition with at least three years' certified experience in the recognising State, or (a)(ii)
initial automatic recognition for section III professions when the conditions there are met. -/
def thirdCountryCovered (certifiedYearsInRecognisingState : Nat) (automaticRecognitionProfession conditionsMet : Bool) : Bool :=
  decide (3 ≤ certifiedYearsInRecognisingState) || (automaticRecognitionProfession && conditionsMet)

/-- Source: Lei 9/2009 [decreto] art. 1 n.ºs 7 and 9 (vigor 2021-06-01). Exercise of a covered
profession is unlawful when the regime is not respected; by n.º 7 the "nacional de Estado membro
da União Europeia" of n.º 9 also covers EEA nationals. -/
def exerciseUnlawful (f : Art1Facts) (respectsRegime : Bool) : Bool :=
  lawApplies f && !respectsRegime

/-- Source: Lei 9/2009 [decreto] art. 1 n.º 4 (vigor 2021-06-01). The profession sought is the same as the one the
applicant is qualified for when the activities covered are comparable. -/
def sameProfession (activitiesComparable : Bool) : Bool := activitiesComparable

/-! ## Art. 2 -/

/-- Source: Lei 9/2009 [decreto] art. 2 n.º 1 u) (vigor 2021-06-01). "Título de formação": a diploma issued by a Member
State authority for training acquired mainly in the EU, or a title issued outside it when the holder has at least three
years' certified experience in the State that first recognised it. -/
def isTituloDeFormacao (issuedByMemberStateAuthority trainingMainlyInEU issuedOutsideEU : Bool)
    (certifiedYearsInRecognisingState : Nat) : Bool :=
  (issuedByMemberStateAuthority && trainingMainlyInEU) ||
    (issuedOutsideEU && decide (3 ≤ certifiedYearsInRecognisingState))

/-- Source: Lei 9/2009 [decreto] art. 2 n.º 1 m) and n.º 2 (vigor 2021-06-01). A profession is regulated when access or
exercise depends directly or indirectly on qualifications (m), or, failing that, when practised by members of the
associations in annex IV (n.º 2). -/
def isRegulatedProfession (dependsOnQualifications memberOfAnnexIVAssociation : Bool) : Bool :=
  dependsOnQualifications || memberOfAnnexIVAssociation

/-- Source: Lei 9/2009 [decreto] art. 2 n.ºs 3 and 4 (vigor 2021-06-01). An authority that grants recognition to an
association for annex IV must inform the European Commission. -/
def mustInformCommission (grantsRecognitionToAssociation : Bool) : Bool := grantsRecognitionToAssociation

/-- The definitions of art. 2 n.º 1, by letter (only the term, as printed). -/
def art2Alinea : Char → Option String
  | 'a' => some "Aprendizagem ao longo da vida"
  | 'b' => some "Atividade profissional"
  | 'c' => some "Autoridade competente"
  | 'd' => some "Carteira profissional europeia"
  | 'e' => some "Dirigente de empresa"
  | 'f' => some "Estado membro de estabelecimento"
  | 'g' => some "Estado membro de origem"
  | 'h' => some "Estágio de adaptação"
  | 'i' => some "Estágio profissional"
  | 'j' => some "Experiência profissional"
  | 'k' => some "Formação regulamentada"
  | 'l' => some "IMI"
  | 'm' => some "Profissão regulamentada"
  | 'n' => some "Prova de aptidão"
  | 'o' => some "QEQ"
  | 'p' => some "Quadro de formação comum"
  | 'q' => some "Qualificações profissionais"
  | 'r' => some "Razões imperiosas de interesse geral"
  | 's' => some "Sistema Europeu de Transferência e Acumulação de Créditos"
  | 't' => some "Teste de formação comum"
  | 'u' => some "Título de formação"
  | 'v' => some "Trabalhador independente"
  | _ => none

/-! ## Art. 2-B -/

/-- Source: Lei 9/2009 [decreto] art. 2-B n.º 3 (vigor 2021-06-01). The authority must acknowledge receipt (and notify
any defects) within one week of receiving the application for a European professional card. -/
def acknowledgementDeadline (received : Date) : Date := addWeeks received 1

/-- Source: Lei 9/2009 [decreto] art. 2-B n.ºs 3 and 4 (vigor 2021-06-01). The applicant has one week from the
notification to correct defects; one more week if the impediment is proved and timely communicated and the authority
decides to grant it. -/
def correctionDeadline (notified : Date) (impedimentProvedAndTimely authorityGrants : Bool) : Date :=
  addWeeks notified (if impedimentProvedAndTimely && authorityGrants then 2 else 1)

/-- Source: Lei 9/2009 [decreto] art. 2-B n.º 8 (vigor 2021-06-01). On a new application the authority must not ask for
documents already in the IMI that remain valid. -/
def mayRequestDocumentAgain (inIMI stillValid : Bool) : Bool := !(inIMI && stillValid)

/-- Source: Lei 9/2009 [decreto] art. 2-B n.ºs 5 to 7 (vigor 2021-06-01). The authority must issue any certificate
required by Directive 2005/36/CE when asked by the person or by the host authority; it may ask for certified copies
of foreign documents only when it has well-founded doubt. -/
def mustIssueCertificate (askedByApplicant askedByHostAuthority : Bool) : Bool := askedByApplicant || askedByHostAuthority

/-- Source: Lei 9/2009 [decreto] art. 2-B n.º 7 (vigor 2021-06-01). Certified copies of a document issued by another
Member State may be requested only in case of well-founded doubt. -/
def mayAskCertifiedCopy (wellFoundedDoubt issuedByOtherMemberState : Bool) : Bool := wellFoundedDoubt && issuedByOtherMemberState

/-! ## Art. 2-C -/

/-- Source: Lei 9/2009 [decreto] art. 2-C n.º 2 (vigor 2021-06-01). The three-week period starts on receipt of the
application and documents, or, if art. 2-B n.ºs 3-4 applied, on receipt of the missing documents. -/
def ecpTemporaryStart (received : Date) (missingReceived : Option Date) : Date := missingReceived.getD received

/-- Source: Lei 9/2009 [decreto] art. 2-C n.º 2 (vigor 2021-06-01). The card for temporary and occasional services
(other than art. 6) must be issued within three weeks of the start. -/
def ecpTemporaryDeadline (start : Date) : Date := addWeeks start 3

/-- Source: Lei 9/2009 [decreto] art. 2-C n.º 2 (vigor 2021-06-01). Tacit approval if not issued in time. -/
def ecpTemporaryTacitApproval (start today : Date) (issued : Option Date) : Bool :=
  lapsedWithoutDecision (ecpTemporaryDeadline start) today issued

/-- Source: Lei 9/2009 [decreto] art. 2-C n.º 3 (vigor 2021-06-01). After a prior verification of qualifications under
article 6 the authority may not require any declaration other than the card for 18 months. -/
def otherDeclarationAllowed (verifiedOn today : Date) : Bool :=
  decide (addMonths verifiedOn 18 < today)

/-- Source: Lei 9/2009 [decreto] art. 2-C n.º 6 (vigor 2021-06-01). The card is valid in Portugal only while the holder
keeps the right to practise in the home Member State. -/
def ecpValid (rightToPractiseInHomeState : Bool) : Bool := rightToPractiseInHomeState

/-! ## Art. 2-D -/

/-- Cases of host-State issuance. -/
inductive HostCase
  /-- Arts 13, 17, 46-A, 46-B (automatic recognition): one month (n.º 4). -/
  | automaticRecognition
  /-- Prior verification of qualifications (art. 6): two months (n.º 5). -/
  | priorVerification
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 2-D n.º 2 (vigor 2021-06-01). The final decision on the home-State application
is due within one month of receipt of application and documents (or of the missing items), tacit approval otherwise. -/
def homeDecisionDeadline (start : Date) : Date := addMonths start 1

/-- Source: Lei 9/2009 [decreto] art. 2-D n.ºs 4 and 5 (vigor 2021-06-01). Portugal as host State: one month (n.º 4) in
the automatic cases, two months (n.º 5) under prior verification, from receipt of the request transmitted by the
home authority. -/
def hostBaseDeadline (c : HostCase) (received : Date) : Date :=
  match c with
  | .automaticRecognition => addMonths received 1
  | .priorVerification => addMonths received 2

/-- Source: Lei 9/2009 [decreto] art. 2-D n.ºs 9 and 10 (vigor 2021-06-01). Number of two-week extensions allowed: none;
one by reasoned decision (n.º 9); a second only if also strictly necessary, e.g. public order or safety (n.º 10). -/
def extensionsAllowed (n : Nat) (reasoned strictlyNecessary : Bool) : Bool :=
  decide (n = 0) || (decide (n = 1) && reasoned) || (decide (n = 2) && reasoned && strictlyNecessary)

/-- Source: Lei 9/2009 [decreto] art. 2-D n.ºs 9 and 10 (vigor 2021-06-01). Deadline after `n` two-week extensions. -/
def hostExtendedDeadline (c : HostCase) (received : Date) (n : Nat) : Date :=
  addWeeks (hostBaseDeadline c received) (2 * n)

/-- Source: Lei 9/2009 [decreto] art. 2-D n.º 11 (vigor 2021-06-01). The card is issued automatically through the IMI when
the host authority has not decided by the deadline (including extensions), or has not organised a required aptitude
test by then. -/
def automaticIssuance (deadline today : Date) (decision : Option Date) (aptitudeTestRequired testOrganisedByDeadline : Bool) : Bool :=
  lapsedWithoutDecision deadline today decision ||
    (aptitudeTestRequired && !testOrganisedByDeadline && decide (deadline < today))

/-- Source: Lei 9/2009 [decreto] art. 2-D n.º 7 (vigor 2021-06-01). The national (home) authority must supply additional
information or a certified copy requested by the host within two weeks; the host's own deadlines keep running. -/
def supplyInfoDeadline (requested : Date) : Date := addWeeks requested 2

/-- Source: Lei 9/2009 [decreto] art. 2-D n.º 8 (vigor 2021-06-01). The authority may refuse the card, by reasoned
decision, when it did not receive the information it is entitled to require. -/
def mayRefuseForMissingInfo (informationEntitledToRequire informationReceived reasoned : Bool) : Bool :=
  informationEntitledToRequire && !informationReceived && reasoned

/-- Source: Lei 9/2009 [decreto] art. 2-D n.º 6 (vigor 2021-06-01). Complementary information or an authenticated copy may be
requested only on duly justified doubt. -/
def mayRequestComplementaryInfo (duePlausibleDoubt : Bool) : Bool := duePlausibleDoubt

/-! ## Art. 2-E -/

/-- Who may look at an IMI file. -/
inductive Accessor
  | competentAuthority
  | cardHolder
  | employerOrOther
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 2-E n.º 5 (vigor 2017-06-01). Access to the IMI file is admitted only to the
competent authorities. -/
def imiFileAccess (a : Accessor) : Bool := a == .competentAuthority

/-- Source: Lei 9/2009 [decreto] art. 2-E n.ºs 6 and 15 (vigor 2017-06-01). The holder may be informed of the content of
the file on request; employers, clients, patients and others may ask the authority to verify authenticity and validity. -/
def mayAskAuthority (a : Accessor) (requestsFileContent : Bool) : Bool :=
  match a with
  | .cardHolder => requestsFileContent
  | _ => !requestsFileContent

/-- Source: Lei 9/2009 [decreto] art. 2-E n.º 11 (vigor 2017-06-01). The holder is told of the right to rectification or
erasure at issuance and again every two years. -/
def nextRightsNoticeDue (lastNotice : Date) : Date := addMonths lastNotice 24

/-- Source: Lei 9/2009 [decreto] art. 2-E n.º 12 (vigor 2017-06-01). If erasure is requested for a card issued for
establishment or for art. 6 services, the authorities must grant a title attesting recognition. -/
def mustGrantRecognitionTitleOnErasure (cardForEstablishmentOrArt6 erasureRequested : Bool) : Bool :=
  cardForEstablishmentOrArt6 && erasureRequested

/-- Data the update duty of art. 2-E n.º 4 covers (and only these). -/
inductive UpdateDatum
  | identity | profession | decidingAuthority | scope | period
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 2-E n.ºs 1 and 4 (vigor 2017-06-01). The authorities must keep the IMI file up
to date with criminal, administrative-offence and disciplinary sanctions that prohibit or restrict practice, but only
with the five items of n.º 4; any other datum (such as the name of the offence) is outside the duty. -/
def updateDutyCovers (sanctionRestrictsPractice : Bool) (d : Option UpdateDatum) : Bool :=
  sanctionRestrictsPractice && d.isSome

/-- Source: Lei 9/2009 [decreto] art. 2-E n.ºs 7 and 8 (vigor 2017-06-01). Experience and compensation measures appear
only in the IMI file, not on the card. -/
def appearsOnCard (isExperienceOrCompensation : Bool) : Bool := !isExperienceOrCompensation

/-! ## Art. 3 -/

/-- Source: Lei 9/2009 [decreto] art. 3 n.º 1 (vigor 2017-06-01). Free provision of services: the provider is legally
established in another Member State for the profession and, if neither profession nor training is regulated there, has
practised it for at least one year (12 months) in the preceding 10 years. -/
def mayProvideServices (legallyEstablished professionRegulated trainingRegulated : Bool) (monthsPractisedInLast10Years : Nat) : Bool :=
  legallyEstablished && (professionRegulated || trainingRegulated || decide (12 ≤ monthsPractisedInLast10Years))

/-- Source: Lei 9/2009 [decreto] art. 3 n.º 3 (vigor 2017-06-01). The chapter applies only if the provision is temporary
and occasional (a case-by-case judgement). -/
def chapterApplies (mayProvide temporaryAndOccasional : Bool) : Bool := mayProvide && temporaryAndOccasional

/-- Source: Lei 9/2009 [decreto] art. 3 n.º 2 (vigor 2017-06-01). The provider is subject to the professional conduct,
title and disciplinary rules directly tied to qualifications that apply to national practitioners. -/
def subjectToConductRules (isProvider : Bool) : Bool := isProvider

/-! ## Art. 5 -/

/-- Documents of the prior declaration (n.º 1 a) to f)). -/
inductive Doc
  | nationalityProof
  | trainingTitles
  | oneYearExperienceProof
  | noSuspensionCertificate
  | criminalRecordCertificate
  | languageDeclaration
  | activityCertificate
  deriving DecidableEq, Repr

/-- Facts about the provider and the profession. -/
structure ProviderFacts where
  firstTravel : Bool
  /-- Profession regulated within a public professional association. -/
  publicProfessionalAssociation : Bool
  /-- Profession does not benefit from automatic recognition (section III of chapter III). -/
  notAutomaticallyRecognised : Bool
  /-- Exercise must be communicated for imperative reasons of public interest (sector law or n.º 2). -/
  communicationRequired : Bool
  /-- Neither profession nor training is regulated in the State of establishment (art. 3 n.º 1, final part). -/
  unregulatedAtHome : Bool
  /-- Security, health, childcare or education of minors. -/
  sensitiveSector : Bool
  securitySector : Bool
  /-- A criminal-record certificate is required of those practising in Portugal. -/
  nationalCriminalRecordRequired : Bool
  patientSafetyImpact : Bool
  coversArt13Activities : Bool

/-- Source: Lei 9/2009 [decreto] art. 5 n.º 1 (vigor 2021-06-01). On the first travel, a prior written declaration is due
for a profession regulated within a public professional association or, if not automatically recognised, one whose
exercise must be communicated. -/
def declarationRequired (f : ProviderFacts) : Bool :=
  f.firstTravel && (f.publicProfessionalAssociation || (f.notAutomaticallyRecognised && f.communicationRequired))

/-- Source: Lei 9/2009 [decreto] art. 5 n.º 1 (vigor 2021-06-01). Documents that must accompany the declaration. -/
def requiredDocuments (f : ProviderFacts) : List Doc :=
  [Doc.nationalityProof, Doc.trainingTitles] ++
  (if f.unregulatedAtHome then [Doc.oneYearExperienceProof] else []) ++
  (if f.sensitiveSector then [Doc.noSuspensionCertificate] else []) ++
  (if f.sensitiveSector && f.nationalCriminalRecordRequired then [Doc.criminalRecordCertificate] else []) ++
  (if f.patientSafetyImpact then [Doc.languageDeclaration] else []) ++
  (if f.coversArt13Activities then [Doc.activityCertificate] else [])

/-- Source: Lei 9/2009 [decreto] art. 5 n.º 3 (vigor 2021-06-01). Additional information about qualifications may be
requested only if all four cumulative requirements hold. -/
def mayRequestAdditionalQualificationInfo (territoriallyDifferentiated appliesToAllNationals justifiedByHealthOrSafety noOtherMeans : Bool) : Bool :=
  territoriallyDifferentiated && appliesToAllNationals && justifiedByHealthOrSafety && noOtherMeans

/-- Validity of a declaration. -/
inductive DeclarationValidity
  | indefinite
  | renewAnnually
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 5 n.ºs 2 and 4 (vigor 2021-06-01). Outside the art. 6 cases the mere declaration allows
exercise nationwide, with indefinite validity, except for the security sector, where it is renewed annually for
later services. -/
def declarationValidity (securitySector : Bool) : DeclarationValidity :=
  if securitySector then .renewAnnually else .indefinite

/-- Source: Lei 9/2009 [decreto] art. 5 n.º 5 (vigor 2021-06-01). The authority must ask the home State's authority for a
certificate of legal establishment and absence of impediment to practise. -/
def mustRequestHomeStateCertificate (declarationPresented : Bool) : Bool := declarationPresented

/-! ## Art. 6 -/

/-- Source: Lei 9/2009 [decreto] art. 6 n.º 1 (vigor 2021-06-01). Prior verification applies on the first provision of a
regulated profession with health or safety impact (on the published lists) that is not automatically recognised, to the
extent needed to avoid serious harm. -/
def priorVerificationApplies (firstProvision regulatedWithHealthOrSafetyImpact listed automaticallyRecognised : Bool) : Bool :=
  firstProvision && regulatedWithHealthOrSafetyImpact && listed && !automaticallyRecognised

/-- Stages whose periods run against the authority or the applicant. -/
inductive Art6Stage
  /-- n.º 3: inform within one month of receipt (starts at receipt). -/
  | firstAnswer
  /-- n.º 4: if the n.º 3 period cannot be met, give the reasons within the same period (starts at receipt). -/
  | reasonsForDelay
  /-- n.º 5: one month from that notification to resolve the difficulties. -/
  | resolveDifficulties
  /-- n.º 6: two months after the n.º 5 period to inform of the decision (starts when the n.º 5 period ends). -/
  | decisionAfterDelay
  /-- n.º 8: the applicant complies with the measure within one month (starts at the measure). -/
  | applicantCompliesWithMeasure
  /-- n.º 9: notification of the decision within two months of compliance. -/
  | decisionAfterMeasure
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 6 n.ºs 3 to 6, 8 and 9 (vigor 2021-06-01). End of the period of each stage, given the
date `start` that begins it (see `Art6Stage`). -/
def art6Deadline (s : Art6Stage) (start : Date) : Date :=
  match s with
  | .firstAnswer => addMonths start 1
  | .reasonsForDelay => addMonths start 1
  | .resolveDifficulties => addMonths start 1
  | .decisionAfterDelay => addMonths start 2
  | .applicantCompliesWithMeasure => addMonths start 1
  | .decisionAfterMeasure => addMonths start 2

/-- The stages in which silence of the authority counts (n.º 11 lists n.ºs 3, 4, 5, 6 and 9). -/
def silenceDeemsGrantedN11 : Art6Stage → Bool
  | .firstAnswer | .reasonsForDelay | .resolveDifficulties | .decisionAfterDelay | .decisionAfterMeasure => true
  | .applicantCompliesWithMeasure => false

/-- The stages n.º 12 lists for "deferimento tácito" (n.ºs 3, 4, 5 and 6 only). -/
def tacitApprovalN12 : Art6Stage → Bool
  | .firstAnswer | .reasonsForDelay | .resolveDifficulties | .decisionAfterDelay => true
  | _ => false

/-- Source: Lei 9/2009 [decreto] art. 6 n.º 11 (vigor 2021-06-01). The request is deemed granted if the authority does not
rule within the period of an authority stage; the receipt of the declaration then serves as professional title. -/
def deemedGranted (s : Art6Stage) (start today : Date) (decision : Option Date) : Bool :=
  silenceDeemsGrantedN11 s && lapsedWithoutDecision (art6Deadline s start) today decision

/-- Source: Lei 9/2009 [decreto] art. 6 n.º 12 (vigor 2021-06-01). Tacit approval for absence of notification of the final
decision in the periods of n.ºs 3 to 6. -/
def tacitApproval (s : Art6Stage) (start today : Date) (decision : Option Date) : Bool :=
  tacitApprovalN12 s && lapsedWithoutDecision (art6Deadline s start) today decision

/-- The three outcomes of n.º 3 a), b), c). -/
inductive Art6Outcome
  | nonConformity
  | substantialDivergence
  | permitted
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 6 n.º 7 (vigor 2021-06-01). Compensation measures for substantial divergence: (a)
information and proof of experience or lifelong learning; (b) an aptitude test only when the divergence can harm health
or safety and cannot be covered by (a). Every measure must be justified by strict necessity, adequacy and proportionality. -/
inductive Art6Measure
  | proofOfExperienceOrLearning
  | aptitudeTest
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 6 n.º 7 (vigor 2021-06-01). Whether a measure may be indicated. -/
def measureAllowed (m : Art6Measure) (justifiedByNecessityAdequacyProportionality mayHarmHealthOrSafety compensableByProof : Bool) : Bool :=
  justifiedByNecessityAdequacyProportionality &&
    (match m with
     | .proofOfExperienceOrLearning => true
     | .aptitudeTest => mayHarmHealthOrSafety && !compensableByProof)

/-- Source: Lei 9/2009 [decreto] art. 6 n.º 2 (vigor 2021-06-01). Where qualifications diverge substantially from the
national training so as to risk health or safety, the provider may show the required knowledge, e.g. by aptitude test. -/
def mayDemonstrateKnowledge (substantialDivergence riskToHealthOrSafety : Bool) : Bool :=
  substantialDivergence && riskToHealthOrSafety

/-- Source: Lei 9/2009 [decreto] art. 6 n.º 10 (vigor 2021-06-01). When qualifications were verified through the n.ºs 5 and 6
route, services are provided under the professional title used in Portugal. -/
def usesNationalTitle (verifiedUnderN5N6 : Bool) : Bool := verifiedUnderN5N6

/-- Source: Lei 9/2009 [decreto] art. 6 n.º 13 (vigor 2021-06-01). A recognition decision (express or tacit) is valid for the
whole national territory whichever national, regional or local authority issued it. -/
def recognitionValidNationwide (decisionExists : Bool) : Bool := decisionExists

/-! ## Art. 9 -/

/-- The five levels of art. 9 n.º 1. -/
inductive Level
  | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 9 n.º 1 a) (vigor 2021-06-01). A declaration of competence
rests on training without a diploma, or a specific exam without prior training, or three consecutive
full-time years (or equivalent part-time) of practice in the last 10 years (i), or general basic or
secondary education (ii). Months of practice. -/
def levelA (consecutiveFullTimeMonths partTimeEquivalentMonthsInLast10Years : Nat)
    (generalEducationCertificate trainingWithoutDiplomaOrSpecificExam : Bool) : Bool :=
  trainingWithoutDiplomaOrSpecificExam || decide (36 ≤ consecutiveFullTimeMonths) ||
    decide (36 ≤ partTimeEquivalentMonthsInLast10Years) || generalEducationCertificate

/-- Source: Lei 9/2009 [decreto] art. 9 n.º 1 c) d) and e) (vigor 2021-06-01). Post-secondary diploma classes by duration in
months: c-i at least one year (and not of the kinds in d and e), d from three to four years inclusive, e at least four
years. -/
def classOfDuration (months : Nat) : Level → Bool
  | .c => decide (12 ≤ months) && !(decide (36 ≤ months)) -- c-i: "diferente do referido nas alíneas d) e e)"
  | .d => decide (36 ≤ months) && decide (months ≤ 48)
  | .e => decide (48 ≤ months)
  | _ => false

/-- Source: Lei 9/2009 [decreto] art. 9 n.º 1 (vigor 2021-06-01). All levels c, d, e a diploma of the given duration can
be classified as. -/
def levelsOfDuration (months : Nat) : List Level :=
  [Level.c, Level.d, Level.e].filter (classOfDuration months)

/-- Source: Lei 9/2009 [decreto] art. 9 n.º 2 (vigor 2021-06-01). A title or set of titles issued in the EU, full- or
part-time, formal or not, recognised by the State as of equivalent level and giving the same rights counts as the level. -/
def equivalentTitle (issuedInEUByCompetentAuthority recognisedAsEquivalentLevel sameRights : Bool) : Bool :=
  issuedInEUByCompetentAuthority && recognisedAsEquivalentLevel && sameRights

/-! ## Art. 10 -/

/-- Facts of an applicant for access under art. 10. -/
structure Art10Facts where
  holdsTitleOrDeclarationRequiredByOtherState : Bool
  /-- The home State does not regulate the profession. -/
  homeStateDoesNotRegulate : Bool
  holdsCompetenceDeclarationOrProof : Bool
  /-- Months of full-time practice (or part-time equivalent) in the preceding 10 years. -/
  monthsPractisedInLast10Years : Nat
  regulatedTraining : Bool
  /-- n.º 6: qualification recognised by the home State as valid for practice as an acquired right. -/
  acquiredRight : Bool
  heldLevel : Level
  nationalRequiredLevel : Level

/-- Source: Lei 9/2009 [decreto] art. 10 n.ºs 1, 2, 3 and 6 (vigor 2017-06-01). Entitlement to access and exercise on the
same conditions as nationals: the declaration or title required by another State (n.º 1); or one year in the preceding
10 years in a State not regulating the profession, with a declaration or proof (n.º 2), the year being unnecessary if
the proof shows regulated training (n.º 3); or an acquired right in the home State (n.º 6). -/
def entitled (a : Art10Facts) : Bool :=
  a.holdsTitleOrDeclarationRequiredByOtherState ||
  (a.homeStateDoesNotRegulate && a.holdsCompetenceDeclarationOrProof &&
     (decide (12 ≤ a.monthsPractisedInLast10Years) || a.regulatedTraining)) ||
  a.acquiredRight

/-- Source: Lei 9/2009 [decreto] art. 10 n.º 5 (vigor 2017-06-01). The refusal case: holder of a level a) declaration where
the national qualification is level e). -/
def refusalCase (a : Art10Facts) : Bool := a.heldLevel == .a && a.nationalRequiredLevel == .e

/-- Source: Lei 9/2009 [decreto] art. 10 n.º 5 (vigor 2017-06-01). Literal reading of "Sem prejuízo do disposto nos n.os 1 a
4": those paragraphs prevail, so the refusal never removes an entitlement they give. -/
def literalVerdict (a : Art10Facts) : Bool := entitled a

/-- Source: Lei 9/2009 [decreto] art. 10 n.º 5 (vigor 2017-06-01). Derogation reading: the refusal prevails over the entitlement
in the refusal case. -/
def derogationVerdict (a : Art10Facts) : Bool := entitled a && !refusalCase a

/-- Source: Lei 9/2009 [decreto] art. 10 n.º 4 (vigor 2017-06-01). The authority must recognise levels and titles from another
State and the certificate that regulated training of art. 9 n.º 1 c) ii) is equivalent to c) i). -/
def mustRecogniseLevel (obtainedInOtherMemberState : Bool) : Bool := obtainedInOtherMemberState

/-! ## Art. 11 -/

/-- Compensation measures. -/
inductive CompMeasure
  | adaptationPeriod
  | aptitudeTest
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 11 n.º 1 (vigor 2021-06-01). The authority may decide on a compensation measure when
the training covers substantially different matters (a) or the profession covers activities with no counterpart in the
home State requiring training in substantially different matters (b). -/
def mayImposeCompensation (trainingSubstantiallyDifferent activitiesWithoutCounterpartAndDifferentTraining : Bool) : Bool :=
  trainingSubstantiallyDifferent || activitiesWithoutCounterpartAndDifferentTraining

/-- Source: Lei 9/2009 [decreto] art. 11 n.º 1 (vigor 2021-06-01). An adaptation period lasts at most three years (36 months). -/
def adaptationPeriodOk (months : Nat) : Bool := decide (months ≤ 36)

/-- Source: Lei 9/2009 [decreto] art. 11 n.ºs 5 and 6 (vigor 2021-06-01). The applicant chooses between the adaptation period
and the aptitude test, unless the authority decided (justifiedly) that one of them is required for the profession. -/
def chosenBy (authorityRequiresOneForProfession : Bool) : Bool := authorityRequiresOneForProfession

/-- Source: Lei 9/2009 [decreto] art. 11 n.ºs 5 and 6 (vigor 2021-06-01). The measures the applicant may pick from. -/
def applicantOptions (authorityFixedMeasure : Option CompMeasure) : List CompMeasure :=
  match authorityFixedMeasure with
  | none => [CompMeasure.adaptationPeriod, CompMeasure.aptitudeTest]
  | some m => [m]

/-- How many measures the authority may require on level grounds. -/
inductive LevelRule
  | generalRuleOnly
  | oneMeasure
  | bothMeasures
  deriving DecidableEq, Repr

/-- Source: Lei 9/2009 [decreto] art. 11 n.ºs 8 and 9 (vigor 2021-06-01). By reasoned decision, one measure may be required
of a level a) holder where the national level is c), and of a level b) holder where it is d) or e) (n.º 8); both
measures where a level a) holder faces national level d) (n.º 9). -/
def levelRule (held required : Level) : LevelRule :=
  match held, required with
  | .a, .c => .oneMeasure
  | .b, .d => .oneMeasure
  | .b, .e => .oneMeasure
  | .a, .d => .bothMeasures
  | _, _ => .generalRuleOnly

/-- Source: Lei 9/2009 [decreto] art. 11 n.º 3 (vigor 2021-06-01). An aptitude test must take into account the applicant's
qualifications and fix the applicant's status until completion. -/
def aptitudeTestValid (considersQualifications fixesStatus : Bool) : Bool := considersQualifications && fixesStatus

/-- The content a compensation decision must have (n.º 10). -/
structure CompensationDecision where
  proportionality : Bool
  namesRequiredLevel : Bool
  namesHeldLevel : Bool
  describesFundamentalDifferences : Bool
  fixesPeriodOrDate : Bool

/-- Source: Lei 9/2009 [decreto] art. 11 n.º 10 (vigor 2021-06-01). The decision must observe proportionality, state both
levels, describe the differences and why they cannot be compensated, and set the period or the test date. -/
def decisionComplete (d : CompensationDecision) : Bool :=
  d.proportionality && d.namesRequiredLevel && d.namesHeldLevel && d.describesFundamentalDifferences && d.fixesPeriodOrDate

/-- Source: Lei 9/2009 [decreto] art. 11 n.º 10 (vigor 2021-06-01). The aptitude test must be held within six months of the
decision. -/
def aptitudeTestDateOk (decision testDate : Date) : Bool := decide (testDate ≤ addMonths decision 6)

/-- Source: Lei 9/2009 [decreto] art. 11 n.º 2 (vigor 2021-06-01). The authority must tell the applicant in good time the list
of subjects essential to practice, including ethics, not sufficiently covered by the titles presented. -/
def mustCommunicateSubjectList (compensationConsidered : Bool) : Bool := compensationConsidered

/-- Source: Lei 9/2009 [decreto] art. 11 n.ºs 7 and 11 (vigor 2021-06-01). Titles obtained outside the EU are treated the
same way as in n.º 6, per the final part of article 2 n.º 1 u). -/
def nonEUTitleTreatedLike (titleFromOutsideEU : Bool) : Bool := titleFromOutsideEU

/-- Source: Lei 9/2009 [decreto] art. 11 n.º 12 (vigor 2021-06-01). No discrimination in access to professional specialisation
between those with national basic qualifications and those recognised under the law. -/
def specialisationDiscriminationAllowed : Bool := false

/-- Source: Lei 9/2009 [decreto] art. 11 n.º 4 (vigor 2021-06-01). "Matérias substancialmente diferentes": essential to the
profession and with substantial differences in content from the national training. -/
def substantiallyDifferent (essentialToProfession differsInContent : Bool) : Bool := essentialToProfession && differsInContent

/-! ## Art. 14 -/

/-- Facts of a person claiming a list I (annex I) activity by experience. Years are consecutive unless said. -/
structure Art14Facts where
  independentOrDirectorYears : Nat
  independentOnlyYears : Nat
  employeeYears : Nat
  seniorStaffYears : Nat
  /-- Of the senior-staff years, those with commercial or technical functions responsible for departments. -/
  seniorStaffCommercialTechnicalYears : Nat
  priorTrainingYears : Nat
  trainingCertified : Bool
  /-- Years since the activity ceased, at the time of the complete file. -/
  yearsSinceCeased : Nat
  hairdressing : Bool

/-- Source: Lei 9/2009 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Recency: the activity must not have ceased more than 10
years before the file is submitted (applies to routes a and d only). -/
def recent (f : Art14Facts) : Bool := decide (f.yearsSinceCeased ≤ 10)

/-- Source: Lei 9/2009 [decreto] art. 14 n.º 1 a) (vigor 1900-01-01). Six consecutive years as independent worker or company director, recent. -/
def routeA (f : Art14Facts) : Bool := decide (6 ≤ f.independentOrDirectorYears) && recent f

/-- Source: Lei 9/2009 [decreto] art. 14 n.º 1 b) and n.º 3 (vigor 1900-01-01). Three years as independent worker or director with at least three years' prior certified training. -/
def routeB (f : Art14Facts) : Bool :=
  decide (3 ≤ f.independentOrDirectorYears) && decide (3 ≤ f.priorTrainingYears) && f.trainingCertified

/-- Source: Lei 9/2009 [decreto] art. 14 n.º 1 c) and n.º 3 (vigor 1900-01-01). Four years as independent worker or director with at least two years' prior certified training. -/
def routeC (f : Art14Facts) : Bool :=
  decide (4 ≤ f.independentOrDirectorYears) && decide (2 ≤ f.priorTrainingYears) && f.trainingCertified

/-- Source: Lei 9/2009 [decreto] art. 14 n.º 1 d) (vigor 1900-01-01). Three consecutive years as independent worker having worked at least five years for others, recent. -/
def routeD (f : Art14Facts) : Bool :=
  decide (3 ≤ f.independentOnlyYears) && decide (5 ≤ f.employeeYears) && recent f

/-- Source: Lei 9/2009 [decreto] art. 14 n.º 1 e) and n.ºs 3 and 4 (vigor 1900-01-01). Five consecutive years as senior staff, three of them with commercial or technical functions heading departments, with three years' prior certified training; not for hairdressing salons. -/
def routeE (f : Art14Facts) : Bool :=
  decide (5 ≤ f.seniorStaffYears) && decide (3 ≤ f.seniorStaffCommercialTechnicalYears) &&
    decide (3 ≤ f.priorTrainingYears) && f.trainingCertified && !f.hairdressing

/-- Source: Lei 9/2009 [decreto] art. 14 n.º 1 (vigor 1900-01-01). May practise a list I activity if any of the routes holds. -/
def mayPractiseListI (f : Art14Facts) : Bool :=
  routeA f || routeB f || routeC f || routeD f || routeE f

/-! ## Theorems -/

/-- The notary exclusion is absolute. -/
theorem notary_never_covered (f : Art1Facts) (h : f.isNotary = true) : lawApplies f = false := by
  simp [lawApplies, h]

/-- Art. 1 n.ºs 7 and 9: an EEA national who does not respect the regime practises unlawfully. -/
theorem eea_national_exercise_unlawful :
    exerciseUnlawful { nationality := .eeaNonMemberSignatory, internshipOutsideHomeState := false,
                       regulatedProfession := true, coveredByOtherSpecificRegime := false,
                       isNotary := false } false = true := by
  decide

/-- Nobody outside the EU/EEA nationalities is in scope unless an internship rule applies; the internship rule requires
EU nationality, so it adds nobody (clause 6 b) is subsumed by 6 a)). -/
theorem personalScope_b_adds_nothing (f : Art1Facts) :
    personalScope f = (f.nationality == .memberState || f.nationality == .eeaNonMemberSignatory) := by
  unfold personalScope
  cases f.nationality <;> simp

/-- Only the two sensitive-sector documents differ by sector: a criminal-record certificate is only ever demanded
together with the no-suspension certificate. -/
theorem criminalRecord_needs_noSuspension (f : ProviderFacts)
    (h : Doc.criminalRecordCertificate ∈ requiredDocuments f) : Doc.noSuspensionCertificate ∈ requiredDocuments f := by
  unfold requiredDocuments at *
  cases hs : f.sensitiveSector <;> cases hc : f.nationalCriminalRecordRequired <;> simp_all

/-- Nationality and training titles are always required. -/
theorem always_required_docs (f : ProviderFacts) :
    Doc.nationalityProof ∈ requiredDocuments f ∧ Doc.trainingTitles ∈ requiredDocuments f := by
  unfold requiredDocuments
  simp

/-- Only the security sector gets an annual renewal. -/
theorem renewal_only_security (b : Bool) : declarationValidity b = .renewAnnually ↔ b = true := by
  cases b <;> simp [declarationValidity]

/-- Silence is approved at exactly the stages n.º 11 lists; n.º 12 lists the same stages except n.º 9 ("decisionAfterMeasure"). -/
theorem art6_n11_n12_differ_only_at_n9 (s : Art6Stage) :
    silenceDeemsGrantedN11 s ≠ tacitApprovalN12 s ↔ s = .decisionAfterMeasure := by
  cases s <;> simp [silenceDeemsGrantedN11, tacitApprovalN12]

/-- The silent applicant case: with no decision at all, the deemed approval arises the day after the deadline. -/
theorem art6_silence_means_approval (s : Art6Stage) (start today : Date)
    (hs : silenceDeemsGrantedN11 s = true) (h : art6Deadline s start < today) :
    deemedGranted s start today none = true := by
  simp [deemedGranted, lapsedWithoutDecision, hs, h]

/-- A decision made on or before the deadline prevents deemed approval. -/
theorem art6_timely_decision_blocks (s : Art6Stage) (start today d : Date) (hd : ¬ art6Deadline s start < d) : deemedGranted s start today (some d) = false := by
  simp [deemedGranted, lapsedWithoutDecision, hd]

/-- At most two extensions, adding at most four weeks, and the second needs strict necessity. -/
theorem extensions_bounded (n : Nat) (r s : Bool) (h : extensionsAllowed n r s = true) : n ≤ 2 := by
  unfold extensionsAllowed at h
  simp at h
  omega

theorem second_extension_needs_necessity (r : Bool) : extensionsAllowed 2 r false = false := by
  simp [extensionsAllowed]

/-- Art. 9: the diplomas of exactly four years fall under both d) and e). -/
theorem art9_levels_d_e_overlap (m : Nat) : (classOfDuration m .d = true ∧ classOfDuration m .e = true) ↔ m = 48 := by
  simp [classOfDuration]
  omega

theorem art9_four_year_diploma_is_d_and_e : levelsOfDuration 48 = [Level.d, Level.e] := by decide

/-- Art. 9 n.º 1 a) i): a specific exam without prior training is enough, with no practice. -/
theorem levelA_specific_exam_suffices : levelA 0 0 false true = true := by
  decide

/-- Art. 9: no duration is classified in more than one level other than 48 months. -/
theorem art9_unique_otherwise (m : Nat) (h : m ≠ 48) : (levelsOfDuration m).length ≤ 1 := by
  by_cases h1 : 36 ≤ m <;> by_cases h2 : m ≤ 48 <;> by_cases h3 : 48 ≤ m <;> by_cases h4 : 12 ≤ m <;>
    simp [levelsOfDuration, classOfDuration, List.filter, h1, h2, h3, h4] <;> omega

/-- The wording of art. 11 n.º 8-9 and art. 10 n.º 5 treats levels d) and e) differently for a level a) holder: d) allows both
measures, e) allows refusal; the four-year diploma falls on both. -/
theorem art10_11_row_a :
    levelRule .a .d = .bothMeasures ∧ levelRule .a .e = .generalRuleOnly ∧
      refusalCase { holdsTitleOrDeclarationRequiredByOtherState := true, homeStateDoesNotRegulate := false,
                    holdsCompetenceDeclarationOrProof := true, monthsPractisedInLast10Years := 0,
                    regulatedTraining := false, acquiredRight := false, heldLevel := .a,
                    nationalRequiredLevel := .e } = true := by
  decide

/-- Refusal (art. 10 n.º 5) and level-based compensation (art. 11 n.ºs 8-9) never apply to the same pair of levels. -/
theorem refusal_vs_compensation_disjoint (h r : Level) :
    ¬ (h = .a ∧ r = .e ∧ levelRule h r ≠ .generalRuleOnly) := by
  intro ⟨h1, h2, h3⟩
  subst h1; subst h2
  exact h3 rfl

/-- Art. 10 n.º 5 read literally: the refusal has no effect on anyone. -/
theorem art10_n5_literal_is_vacuous (a : Art10Facts) : literalVerdict a = entitled a := rfl

/-- Anyone holding the level a) declaration required by another State is entitled under n.º 1, so on the literal reading the
n.º 5 refusal case is empty for exactly the persons it targets. -/
theorem art10_n5_targets_are_entitled (a : Art10Facts) (h1 : a.holdsTitleOrDeclarationRequiredByOtherState = true)
    (_h2 : refusalCase a = true) : literalVerdict a = true := by
  simp [literalVerdict, entitled, h1]

/-- Under the derogation reading, the same person is refused. -/
theorem derogation_differs (a : Art10Facts) (h1 : a.holdsTitleOrDeclarationRequiredByOtherState = true)
    (h2 : refusalCase a = true) : derogationVerdict a = false ∧ literalVerdict a = true := by
  simp [derogationVerdict, literalVerdict, entitled, h1, h2]

/-- n.º 3 of art. 10: with regulated training the one-year requirement is waived. -/
theorem art10_regulated_training_waives_year (a : Art10Facts) (h1 : a.homeStateDoesNotRegulate = true)
    (h2 : a.holdsCompetenceDeclarationOrProof = true) (h3 : a.regulatedTraining = true) : entitled a = true := by
  simp [entitled, h1, h2, h3]

/-- Art. 11 n.º 7 cites alínea l) of art. 2 n.º 1; that alínea defines IMI, whereas the non-EU title rule is in alínea u). -/
theorem art11_n7_cites_wrong_alinea :
    art2Alinea 'l' = some "IMI" ∧ art2Alinea 'u' = some "Título de formação" := by
  decide

/-- Art. 11: an adaptation period of three years is the maximum. -/
theorem adaptation_cap (m : Nat) : adaptationPeriodOk m = true ↔ m ≤ 36 := by
  simp [adaptationPeriodOk]

/-- Art. 14: routes b, c and e have no recency requirement, a and d do. -/
theorem art14_recency_only_a_d (f : Art14Facts) (h : f.yearsSinceCeased = 40)
    (hb : f.independentOrDirectorYears = 10) (ht : f.priorTrainingYears = 3) (hc : f.trainingCertified = true) :
    routeB f = true ∧ routeA f = false := by
  simp [routeB, routeA, recent, h, hb, ht, hc]

/-- Art. 14 n.º 4: hairdressing salons are never admitted through route e. -/
theorem art14_hairdressing_not_route_e (f : Art14Facts) (h : f.hairdressing = true) : routeE f = false := by
  simp [routeE, h]

end Law.Acts.Lei_9_2009.P001
