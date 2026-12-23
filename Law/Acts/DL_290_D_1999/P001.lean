import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei 290-D/1999 (assinaturas electrónicas), batch 001

## Validity
DL 12/2021 art. 36 a) revoked DL 290-D/1999 from 2021-03-11 (30 days after the publication of
2021-02-09, art. 37). This module formalizes the text before the revocation.

## Articles formalized
arts. 12, 13, 14 (credenciação: requirements, dossier, 200 000 € capital, 3-year validity), 16 and 17 (decision
deadline, tacit refusal, refusal grounds, registration and communication), 18 (as the DB text reads), 19 (caducidade),
20 (revogação), 22 and 23 (registration of the persons of art. 15), 24 (duties), 26 and 27 (liability, cessation),
30 (suspension and revocation of certificates), 33 (security auditor), 36-B (coimas), 36-C (proceeds of coimas) and
39 n.º 1 (150-day deadline for the regulation).

## Modelling choices and readings
* Money is in cents (`Law.Cents`); 200 000 € = `20000000`. Statute facts left to judgment ("adequados", "absoluta
  integridade", "fundadas razões", "irregularidades graves") are `Bool` inputs.
* "N meses" is `addMonths`: same day N months later, clamped to the last day of the month. Working days ("dias
  úteis") are counted by the caller; "dias" are calendar days counted by the caller.
* DB text artefacts: the text stored under art. 16 is the text of art. 17 n.ºs 2 to 5 (and art. 17 repeats it
  literally in n.ºs 2 to 5); art. 18 reads like art. 19 ("A credenciação é recusada ... caducidade"); art. 26 n.º 2 is
  art. 27 n.º 1 verbatim; art. 22 and art. 23 are the same text. Every article is formalized as it reads in the DB and
  the duplicates are proved equal (`art16_art17_same_deadline`, `art18_ab_are_art19_ab`, `art22_eq_art23_overdue`),
  and not reported as findings.
* Art. 16/17 n.º 2: the three months run from the latest of the trigger events (receipt, receipt of complementary
  information, end of the diligences), capped at six months from receipt.
* Art. 13: a dossier item is a `Bool` ("present and sufficient"). Item b) is only required of sociedades; the SA
  shareholders list is part of it. Item c) may be late if the authority allowed it (n.º 3). If the legal person does
  not yet exist, n.º 2 replaces item a).
* Art. 36-B n.º 3: the halved frame is checked as `2 * amount` against the original frame (no half-cent rounding is
  invented; 44 891,81 € / 2 is not a whole number of cents).
* Art. 36-C n.º 2: 60 % / 40 % in cents; the statute gives no rounding rule, so the State share is rounded down and
  the authority receives the remainder.
* Art. 39 n.º 1: the start of the 150 days is not stated; it is the parameter `start`.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Left out
Art. 13 n.º 1 c) cross-references to art. 15; art. 22 n.º 4 reference to art. 21; art. 36-C n.ºs 1 and 3
(competence); art. 39 n.º 2 (power to issue norms).
-/

namespace Law.Acts.DL_290_D_1999.P001

open Law
open Law.Prazos (mesesAntes)

/-! ## Calendar helpers -/

/-- `k` months after `t`, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + k
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `k` years after `t`, clamped (29 February). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Earlier of two dates. -/
def minDate (a b : Date) : Date := if a ≤ b then a else b

theorem minDate_le_left (a b : Date) : minDate a b ≤ a := by
  unfold minDate; split
  · exact Nat.le_refl _
  · rename_i h; exact Nat.le_of_lt (Nat.lt_of_not_ge h)

theorem minDate_le_right (a b : Date) : minDate a b ≤ b := by
  unfold minDate; split
  · assumption
  · exact Nat.le_refl _

/-! ## Art. 12 -/

/-- Judgments the authority makes on an applicant (art. 12 n.º 1 a) to d)). -/
structure Applicant where
  capitalAdequate : Bool
  integrityIndependence : Bool
  technicalHumanResources : Bool
  validInsurance : Bool

/-- Source: DL 290-D/1999 [corpo] art. 12 n.º 1 (vigor 2003-04-04). Accreditation is granted to a qualified-signature
certifier that applied to the authority and meets all four requirements a) to d). -/
def eligibleForAccreditation (applied : Bool) (a : Applicant) : Bool :=
  applied && a.capitalAdequate && a.integrityIndependence && a.technicalHumanResources && a.validInsurance

/-- Source: DL 290-D/1999 [corpo] art. 12 n.º 2 (vigor 2003-04-04). Validity is three years from the grant, and each
renewal adds a period of equal duration: end of validity after `renewals` renewals. -/
def accreditationExpiry (granted : Date) (renewals : Nat) : Date := addYears granted (3 * (renewals + 1))

/-- Source: DL 290-D/1999 [corpo] art. 12 n.º 2 (vigor 2003-04-04). Whether the accreditation is still valid on `today`. -/
def accreditationValid (granted : Date) (renewals : Nat) (today : Date) : Bool :=
  decide (today ≤ accreditationExpiry granted renewals)

/-- Each renewal moves the year of the end of validity forward by exactly three (for a well-formed month). -/
theorem expiry_year (g : Date) (n : Nat) (hm : g.m ≤ 12) :
    (accreditationExpiry g n).y = g.y + 3 * (n + 1) := by
  unfold accreditationExpiry addYears addMonths
  show (g.y * 12 + (g.m - 1) + 12 * (3 * (n + 1))) / 12 = _
  omega

/-! ## Art. 13 -/

/-- Documents of a dossier, one `Bool` per item of art. 13 n.º 1 (true = supplied and sufficient). -/
structure Dossier where
  a_statutes : Bool
  b_partnersAndOrgans : Bool
  c_integrityDeclarations : Bool
  d_proofOfAssets : Bool
  e_organisationAndSecurityPlan : Bool
  f_technicalMeans : Bool
  g_securityAuditor : Bool
  h_threeYearProgramme : Bool
  i_pastActivityAndAccounts : Bool
  j_insuranceProof : Bool

/-- Documents replacing item a) when the legal person is not yet constituted (art. 13 n.º 2). -/
structure PreConstitutionDocs where
  a_minutes : Bool
  b_draftStatutes : Bool
  c_foundersCommitment : Bool

/-- Source: DL 290-D/1999 [corpo] art. 13 n.º 1 e n.º 2 (vigor 2003-04-04). Whether an application dossier is complete:
item b) is required only of a sociedade; if the person is not yet constituted, n.º 2 replaces item a); item c) may be
delivered later when the authority so allowed (n.º 3: `declarationsDeferred`). -/
def dossierComplete (isSociety constituted declarationsDeferred : Bool) (d : Dossier) (pre : PreConstitutionDocs) : Bool :=
  (if constituted then d.a_statutes else pre.a_minutes && pre.b_draftStatutes && pre.c_foundersCommitment)
  && (!isSociety || d.b_partnersAndOrgans)
  && (d.c_integrityDeclarations || declarationsDeferred)
  && d.d_proofOfAssets && d.e_organisationAndSecurityPlan && d.f_technicalMeans && d.g_securityAuditor
  && d.h_threeYearProgramme && d.i_pastActivityAndAccounts && d.j_insuranceProof

/-- Source: DL 290-D/1999 [corpo] art. 13 n.º 3 (vigor 2003-04-04). The art. 15 integrity declarations may be handed in
after the application, in the terms and period the authority sets: late delivery is acceptable iff within that deadline. -/
def declarationsOnTime (deadline delivered : Date) : Bool := decide (delivered ≤ deadline)

/-- Source: DL 290-D/1999 [corpo] art. 13 n.º 4 (vigor 2003-04-04). A holding is significant when it equals or exceeds
10 % of the share capital of the sociedade anónima (`holding * 10 ≥ capital`). -/
def significantHolding (holding capital : Nat) : Bool := decide (capital ≤ holding * 10)

/-- Source: DL 290-D/1999 [corpo] art. 13 n.º 5 (vigor 2003-04-04). Renewal dossier: programme for the next three
years, past activity with accounts, and the declaration that nothing changed since the original filing. -/
def renewalDossierComplete (programme pastActivityAndAccounts unchangedDeclaration : Bool) : Bool :=
  programme && pastActivityAndAccounts && unchangedDeclaration

/-- The threshold is inclusive: exactly 10 % is significant, one share fewer is not (for capital 1000). -/
theorem significant_boundary : significantHolding 100 1000 = true ∧ significantHolding 99 1000 = false := by decide

theorem significant_monotone (h h' c : Nat) (hh : h ≤ h') (s : significantHolding h c = true) :
    significantHolding h' c = true := by
  unfold significantHolding at *
  have := of_decide_eq_true s
  exact decide_eq_true (by omega)

/-- Missing the c) declarations without an authorised deferral makes the dossier incomplete. -/
theorem deferral_matters (d : Dossier) (pre : PreConstitutionDocs) (hd : d.c_integrityDeclarations = false) :
    dossierComplete true true false d pre = false := by
  simp [dossierComplete, hd]

/-! ## Art. 14 -/

/-- Minimum capital: 200 000 € in cents. -/
def minCapital : Int := 20000000

/-- Source: DL 290-D/1999 [corpo] art. 14 n.º 1 e n.º 2 (vigor 2003-04-04). A private certifier that is a legal person
needs capital (or equivalent assets) of at least 200 000 €, fully paid up at the accreditation date (or at
constitution, if the person is constituted later). -/
def legalPersonCapitalOk (private_ : Bool) (capital : Cents) (fullyPaid : Bool) : Bool :=
  !private_ || (decide (minCapital ≤ capital) && fullyPaid)

/-- Source: DL 290-D/1999 [corpo] art. 14 n.º 3 (vigor 2003-04-04). A natural-person certifier must hold, throughout the
activity, assets free of encumbrances worth at least the n.º 1 amount. -/
def naturalPersonAssetsOk (unencumberedAssets : Cents) : Bool := decide (minCapital ≤ unencumberedAssets)

/-- The capital is a floor: more capital is never worse, and exactly 200 000 € is enough. -/
theorem capital_floor_monotone (c c' : Int) (p : Bool) (f : Bool) (h : c ≤ c')
    (ok : legalPersonCapitalOk p c f = true) : legalPersonCapitalOk p c' f = true := by
  unfold legalPersonCapitalOk at *
  cases p <;> simp at ok ⊢
  · unfold minCapital at *
    exact ⟨by omega, ok.2⟩

/-! ## Arts. 16 and 17: decision deadline and follow-up -/

/-- Source: DL 290-D/1999 [corpo] art. 16 n.º 2 (vigor 2003-04-04). Deadline to notify the decision: three months from
the latest trigger (`trigger` = receipt, or receipt of complementary information, or end of diligences), never beyond six
months after receipt of the application. -/
def decisionDeadline (receipt trigger : Date) : Date := minDate (addMonths trigger 3) (addMonths receipt 6)

/-- Source: DL 290-D/1999 [corpo] art. 16 n.º 3 (vigor 2003-04-04). Tacit refusal is presumed when, on `today`, the
deadline has passed and no notification was made within it (`notifiedOn = none` or later than the deadline). -/
def tacitRefusal (receipt trigger : Date) (notifiedOn : Option Date) (today : Date) : Bool :=
  decide (decisionDeadline receipt trigger < today) &&
  (match notifiedOn with
   | none => true
   | some n => decide (decisionDeadline receipt trigger < n))

/-- Registration and communications made after an accreditation decision. -/
structure FollowUp where
  registered : Bool
  publishedDR2 : Bool
  communicatedEU : Bool

/-- Source: DL 290-D/1999 [corpo] art. 16 n.º 4 e n.º 5 (vigor 2003-04-04). Accreditation is entered in the register
and published in the Diário da República 2.ª série, and the decision is communicated to the Commission and Member States. -/
def grantFollowUpDone (f : FollowUp) : Bool := f.registered && f.publishedDR2 && f.communicatedEU

/-- Source: DL 290-D/1999 [corpo] art. 17 n.º 2 (vigor 2003-04-04). Same decision deadline as art. 16 n.º 2. -/
def art17_decisionDeadline (receipt trigger : Date) : Date := minDate (addMonths trigger 3) (addMonths receipt 6)

/-- Source: DL 290-D/1999 [corpo] art. 17 n.º 3 (vigor 2003-04-04). Tacit refusal when no notification within the deadline. -/
def art17_tacitRefusal (receipt trigger : Date) (notifiedOn : Option Date) (today : Date) : Bool :=
  decide (art17_decisionDeadline receipt trigger < today) &&
  (match notifiedOn with
   | none => true
   | some n => decide (art17_decisionDeadline receipt trigger < n))

/-- Source: DL 290-D/1999 [corpo] art. 17 n.º 4 e n.º 5 (vigor 2003-04-04). Registration, DR 2.ª série publication and communication to the EU. -/
def art17_followUpDone (f : FollowUp) : Bool := f.registered && f.publishedDR2 && f.communicatedEU

/-- Source: DL 290-D/1999 [corpo] art. 17 n.º 1 (vigor 2003-04-04). Accreditation must be refused when the dossier is
incomplete, or contains inaccuracies or falsehoods, or the authority does not consider a requirement of arts. 12 ff.
demonstrated. -/
def mustRefuse (dossierComplete noInaccuracies requirementsDemonstrated : Bool) : Bool :=
  !dossierComplete || !noInaccuracies || !requirementsDemonstrated

theorem art16_art17_same_deadline (r t : Date) : decisionDeadline r t = art17_decisionDeadline r t := rfl

/-- However late the trigger, the deadline never passes six months after receipt. -/
theorem deadline_capped (r t : Date) : decisionDeadline r t ≤ addMonths r 6 := minDate_le_right _ _

/-- The deadline is never later than three months after the trigger. -/
theorem deadline_le_trigger (r t : Date) : decisionDeadline r t ≤ addMonths t 3 := minDate_le_left _ _

/-- A notification made within the deadline prevents tacit refusal. -/
theorem notified_in_time_no_tacit (r t n today : Date) (h : n ≤ decisionDeadline r t) :
    tacitRefusal r t (some n) today = false := by
  unfold tacitRefusal
  have : ¬ (decisionDeadline r t < n) := by
    intro hlt; exact absurd h (Nat.not_le_of_gt hlt)
  simp [this]

/-! ## Art. 18 (as the DB text reads) and art. 19 -/

/-- Source: DL 290-D/1999 [corpo] art. 18 n.º 1 (vigor 2003-04-04). Grounds listed in art. 18 as stored: activity not
started within 12 months of receiving the notification of accreditation, dissolution of the legal person, or a
requirement not considered demonstrated. -/
def art18_refused (notified today : Date) (startedOn : Option Date) (legalPersonDissolved requirementNotDemonstrated : Bool) : Bool :=
  (decide (addMonths notified 12 < today) &&
    (match startedOn with | none => true | some s => decide (addMonths notified 12 < s)))
  || legalPersonDissolved || requirementNotDemonstrated

/-- Source: DL 290-D/1999 [corpo] art. 19 n.º 1 (vigor 2003-04-04). Accreditation lapses (caduca) if the activity is not
started within 12 months of the notification; if the legal person is dissolved (liquidation acts aside); if the natural
person dies or is declared interdicted or incapacitated; or if, at the end of validity, it was not renewed. -/
def lapses (notified today : Date) (startedOn : Option Date) (isLegalPerson dissolved personDiedOrIncapacitated : Bool)
    (expiry : Date) (renewed : Bool) : Bool :=
  (decide (addMonths notified 12 < today) &&
    (match startedOn with | none => true | some s => decide (addMonths notified 12 < s)))
  || (isLegalPerson && dissolved)
  || (!isLegalPerson && personDiedOrIncapacitated)
  || (decide (expiry < today) && !renewed)

/-- Source: DL 290-D/1999 [corpo] art. 19 n.º 2 e n.º 3 (vigor 2003-04-04). Lapse is entered in the register, published
in the DR 2.ª série and communicated to the Commission and the Member States. -/
def lapseFollowUpDone (f : FollowUp) : Bool := f.registered && f.publishedDR2 && f.communicatedEU

/-- Source: DL 290-D/1999 [corpo] art. 18 n.º 2 (vigor 2003-04-04). Entry in the register and DR 2.ª série publication. -/
def art18_followUpDone (f : FollowUp) : Bool := f.registered && f.publishedDR2

/-- Grounds a) and b) of art. 18 as stored are exactly grounds a) and b) of art. 19 (for a legal person): the
stored art. 18 duplicates art. 19, so the only difference is ground c) of art. 18 and c)/d) of art. 19. -/
theorem art18_ab_are_art19_ab (n t : Date) (s : Option Date) (dis : Bool) (e : Date) :
    art18_refused n t s dis false = lapses n t s true dis false e true := by
  unfold art18_refused lapses; simp

/-- A credential not renewed by `expiry` lapses even if it was in use. -/
theorem unrenewed_lapses (n t : Date) (s : Option Date) (pl d p : Bool) (e : Date) (h : e < t) :
    lapses n t s pl d p e false = true := by
  unfold lapses; simp [h]

/-! ## Art. 20 -/

/-- Revocation grounds, art. 20 n.º 1 a) to g). Input judgments as `Bool`; c) takes the months of inactivity. -/
structure RevocationFacts where
  a_obtainedByFalseDeclarations : Bool
  b_requirementOfArt12Lost : Bool
  c_monthsCeasedOrInsignificant : Nat
  d_graveIrregularities : Bool
  e_unlawfulActsHarmingTrust : Bool
  f_supervenientUnfitness : Bool
  g_auditorCertificatesRevoked : Bool

/-- Source: DL 290-D/1999 [corpo] art. 20 n.º 1 (vigor 2003-04-04). Accreditation is revoked when any ground a) to g)
holds; ground c) needs cessation or insignificant activity for more than 12 months. -/
def mustRevoke (r : RevocationFacts) : Bool :=
  r.a_obtainedByFalseDeclarations || r.b_requirementOfArt12Lost || decide (12 < r.c_monthsCeasedOrInsignificant)
  || r.d_graveIrregularities || r.e_unlawfulActsHarmingTrust || r.f_supervenientUnfitness
  || r.g_auditorCertificatesRevoked

/-- Source: DL 290-D/1999 [corpo] art. 20 n.º 2 (vigor 2003-04-04). Revocation is for the accrediting authority, by
reasoned decision notified to the entity within eight working days (`workingDaysToNotify`). -/
def revocationProcedureOk (byAccreditingAuthority reasoned : Bool) (workingDaysToNotify : Nat) : Bool :=
  byAccreditingAuthority && reasoned && decide (workingDaysToNotify ≤ 8)

/-- Source: DL 290-D/1999 [corpo] art. 20 n.º 3 e n.º 4 (vigor 2003-04-04). Revocation is registered, published in the DR
2.ª série and communicated to the Commission and Member States. -/
def revocationFollowUpDone (f : FollowUp) : Bool := f.registered && f.publishedDR2 && f.communicatedEU

/-- Exactly 12 months of inactivity is not yet a ground; 13 is. -/
theorem inactivity_cliff (r : RevocationFacts) (h0 : r.a_obtainedByFalseDeclarations = false)
    (h1 : r.b_requirementOfArt12Lost = false) (h2 : r.d_graveIrregularities = false)
    (h3 : r.e_unlawfulActsHarmingTrust = false) (h4 : r.f_supervenientUnfitness = false)
    (h5 : r.g_auditorCertificatesRevoked = false) :
    (mustRevoke { r with c_monthsCeasedOrInsignificant := 12 } = false) ∧
    (mustRevoke { r with c_monthsCeasedOrInsignificant := 13 } = true) := by
  simp [mustRevoke, h0, h1, h2, h3, h4, h5]

/-! ## Arts. 22 and 23: registration of the persons of art. 15 -/

/-- Source: DL 290-D/1999 [corpo] art. 23 n.º 1 (vigor 2003-04-04). Registration of a person who assumed a quality of
art. 15 n.º 1 must be requested within 15 days (`daysSinceAssumed`), with proof of the art. 15 requirements; otherwise
the accreditation is revoked. -/
def registrationOverdue (daysSinceAssumed : Nat) (requested : Bool) : Bool :=
  decide (15 < daysSinceAssumed) && !requested

/-- Source: DL 290-D/1999 [corpo] art. 23 n.º 2 (vigor 2003-04-04). A provisional registration, requested before the
person assumes the quality, lapses unless conversion to definitive is requested within 30 days of the designation. -/
def provisionalLapses (daysSinceDesignation : Nat) (conversionRequested : Bool) : Bool :=
  decide (30 < daysSinceDesignation) && !conversionRequested

/-- Source: DL 290-D/1999 [corpo] art. 23 n.º 4 (vigor 2003-04-04). Registration is refused exactly when the person is
unfit under art. 15. -/
def registrationRefused (unfitUnderArt15 : Bool) : Bool := unfitUnderArt15

/-- Source: DL 290-D/1999 [corpo] art. 23 n.º 5 (vigor 2003-04-04). Absence of registration does not by itself affect
the validity of the person's acts: validity is that given by other law. -/
def actValidDespiteNoRegistration (validUnderOtherLaw _registered : Bool) : Bool := validUnderOtherLaw

/-- Source: DL 290-D/1999 [corpo] art. 22 n.º 1 (vigor 2003-04-04). Registration to be requested within 15 days of assuming the quality, otherwise the accreditation is revoked. -/
def art22_registrationOverdue (daysSinceAssumed : Nat) (requested : Bool) : Bool :=
  decide (15 < daysSinceAssumed) && !requested

/-- Source: DL 290-D/1999 [corpo] art. 22 n.º 2 (vigor 2003-04-04). Provisional registration lapses unless made definitive within 30 days of designation. -/
def art22_provisionalLapses (daysSinceDesignation : Nat) (conversionRequested : Bool) : Bool :=
  decide (30 < daysSinceDesignation) && !conversionRequested

/-- Source: DL 290-D/1999 [corpo] art. 22 n.º 4 (vigor 2003-04-04). Registration is refused for unfitness under art. 15. -/
def art22_registrationRefused (unfitUnderArt15 : Bool) : Bool := unfitUnderArt15

/-- Source: DL 290-D/1999 [corpo] art. 22 n.º 5 (vigor 2003-04-04). Lack of registration does not by itself invalidate the acts. -/
def art22_actValid (validUnderOtherLaw _registered : Bool) : Bool := validUnderOtherLaw

theorem art22_eq_art23_overdue (d : Nat) (r : Bool) : art22_registrationOverdue d r = registrationOverdue d r := rfl

theorem art22_eq_art23_provisional (d : Nat) (r : Bool) : art22_provisionalLapses d r = provisionalLapses d r := rfl

/-- The 30-day conversion period is longer than the 15-day period: a provisional entry that has not been converted by
day 16 is not yet lapsed. -/
theorem provisional_longer_than_definitive (r : Bool) :
    provisionalLapses 16 r = false ∧ registrationOverdue 16 false = true := by
  simp [provisionalLapses, registrationOverdue]

theorem registration_does_not_decide_validity (v r r' : Bool) :
    actValidDespiteNoRegistration v r = actValidDespiteNoRegistration v r' := rfl

/-! ## Art. 24 -/

/-- Compliance of a certifier issuing qualified certificates with art. 24 a) to r); conditional duties carry a flag. -/
structure Duties where
  a_assets : Bool
  b_integrityIndependence : Bool
  c_reliability : Bool
  d_insurance : Bool
  e_resources : Bool
  f_trustedSystems : Bool
  g_preventForgery : Bool
  g_keyConfidentialityWhenGenerating : Bool
  h_i_consentBeforePublicConsultation : Bool
  h_ii_onlyAuthorisedModify : Bool
  h_iii_authenticityVerifiable : Bool
  h_iv_technicalChangesDetectable : Bool
  i_identityAndRepresentationVerified : Bool
  j_keepsRealIdentityOfPseudonyms : Bool
  l_informsApplicantsInWriting : Bool
  m_personalDataSecurity : Bool
  n_noCopyOfSignatureCreationData : Bool
  o_i_registryConsultation : Bool
  o_ii_immediateRevocationSuspension : Bool
  p_immediatePublication : Bool
  q_timestamping : Bool
  r_retentionYears : Nat

/-- Source: DL 290-D/1999 [corpo] art. 24 alíneas a) a r) (vigor 2003-04-04). The certifier complies with every duty;
the duty on key confidentiality applies only if it generates signature-creation data, the duty on pseudonym identities
only if it issues pseudonym certificates, and the duty not to copy signature-creation data only if it offers key
management; certificates must be kept at least 20 years. -/
def dutiesMet (generatesKeys issuesPseudonyms offersKeyManagement : Bool) (d : Duties) : Bool :=
  d.a_assets && d.b_integrityIndependence && d.c_reliability && d.d_insurance && d.e_resources && d.f_trustedSystems
  && d.g_preventForgery && (!generatesKeys || d.g_keyConfidentialityWhenGenerating)
  && d.h_i_consentBeforePublicConsultation && d.h_ii_onlyAuthorisedModify && d.h_iii_authenticityVerifiable
  && d.h_iv_technicalChangesDetectable && d.i_identityAndRepresentationVerified
  && (!issuesPseudonyms || d.j_keepsRealIdentityOfPseudonyms)
  && d.l_informsApplicantsInWriting && d.m_personalDataSecurity
  && (!offersKeyManagement || d.n_noCopyOfSignatureCreationData)
  && d.o_i_registryConsultation && d.o_ii_immediateRevocationSuspension && d.p_immediatePublication
  && d.q_timestamping && decide (20 ≤ d.r_retentionYears)

/-- Retaining certificates 19 years is never enough, whatever else is complied with. -/
theorem retention_under_20_fails (g i k : Bool) (d : Duties) (h : d.r_retentionYears < 20) :
    dutiesMet g i k d = false := by
  unfold dutiesMet
  have : ¬ (20 ≤ d.r_retentionYears) := by omega
  simp [this]

/-! ## Arts. 26 and 27 -/

/-- Source: DL 290-D/1999 [corpo] art. 26 n.º 1 (vigor 2003-04-04). The certifier is liable for damage to holders and
third parties caused by breach of its duties, unless it proves it acted neither with intent nor negligently
(presumption of fault reversed onto the certifier). -/
def certifierLiable (damageFromBreach provedNoIntentOrNegligence : Bool) : Bool :=
  damageFromBreach && !provedNoIntentOrNegligence

/-- Voluntary-cessation notice (art. 26 n.º 2, art. 27 n.º 1). -/
structure CessationNotice where
  toAuthority : Bool
  toHoldersOfValidCertificates : Bool
  indicatesSuccessorOrRevocation : Bool
  /-- when no successor: documentation put in the authority's custody if the certifier is accredited -/
  documentationDeposited : Bool

/-- Source: DL 290-D/1999 [corpo] art. 26 n.º 2 (vigor 2003-04-04); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Voluntary cessation requires notice to the authority and to
holders of valid certificates at least three months ahead, naming a successor or revocation at the
end; in the revocation case an accredited certifier deposits its documentation with the authority.
-/
def cessationAllowed (notice : CessationNotice) (noticeDate ceasesOn : Date) (accredited hasSuccessor : Bool) : Bool :=
  notice.toAuthority && notice.toHoldersOfValidCertificates && notice.indicatesSuccessorOrRevocation
  && decide (noticeDate ≤ mesesAntes ceasesOn 3)
  && (hasSuccessor || !accredited || notice.documentationDeposited)

/-- Source: DL 290-D/1999 [corpo] art. 27 n.º 1 (vigor 2003-04-04); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Same rule as art. 26 n.º 2. -/
def art27CessationAllowed (notice : CessationNotice) (noticeDate ceasesOn : Date)
    (accredited hasSuccessor : Bool) : Bool :=
  notice.toAuthority && notice.toHoldersOfValidCertificates && notice.indicatesSuccessorOrRevocation
  && decide (noticeDate ≤ mesesAntes ceasesOn 3)
  && (hasSuccessor || !accredited || notice.documentationDeposited)

/-- Source: DL 290-D/1999 [corpo] art. 27 n.º 2 (vigor 2003-04-04). A certifier at risk of bankruptcy, recovery
proceedings or involuntary cessation must inform the authority immediately: a duty breached iff at risk and not informed. -/
def involuntaryRiskDutyBreached (atRisk informedImmediately : Bool) : Bool := atRisk && !informedImmediately

/-- Source: DL 290-D/1999 [corpo] art. 27 n.º 3 (vigor 2003-04-04). Measures against forgery or alteration of
certificate data, and compliance with rules, using duly qualified staff. -/
def art27_n3_ok (measuresAgainstForgery rulesComplied qualifiedStaff : Bool) : Bool :=
  measuresAgainstForgery && rulesComplied && qualifiedStaff

/-- Source: DL 290-D/1999 [corpo] art. 27 n.º 4 e n.º 5 (vigor 2003-04-04). Cessation of a qualified-certificate issuer
is registered and published in the DR 2.ª série (n.º 4) and communicated to the Commission and Member States (n.º 5). -/
def cessationFollowUpDone (f : FollowUp) : Bool := f.registered && f.publishedDR2 && f.communicatedEU

theorem art26_art27_same_cessation_rule (n : CessationNotice) (a b : Date) (x y : Bool) :
    cessationAllowed n a b x y = art27CessationAllowed n a b x y := rfl

/-- Proving absence of fault is the only way out of liability once damage from a breach exists. -/
theorem liability_iff_not_exonerated (d p : Bool) :
    certifierLiable d p = true ↔ d = true ∧ p = false := by
  cases d <;> cases p <;> simp [certifierLiable]

/-- Notice on 30 November 2025 with cessation on 28 February 2026: the last day was 28 November. -/
example (n : CessationNotice) :
    cessationAllowed n ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ false true = false := by
  have : ¬ (⟨2025, 11, 30⟩ : Date) ≤ mesesAntes ⟨2026, 2, 28⟩ 3 := by decide
  simp [cessationAllowed, this]

/-- Notice on 1 January 2026 with cessation on 31 March 2026 (less than three months) is rejected. -/
theorem short_notice_rejected (n : CessationNotice) (h1 : n.toAuthority = true) (h2 : n.toHoldersOfValidCertificates = true)
    (h3 : n.indicatesSuccessorOrRevocation = true) :
    cessationAllowed n ⟨2026, 1, 1⟩ ⟨2026, 3, 31⟩ false true = false := by
  simp [cessationAllowed, mesesAntes, h1, h2, h3, Date.daysInMonth]
  decide

/-! ## Art. 30 -/

/-- Source: DL 290-D/1999 [corpo] art. 30 n.º 1 (vigor 2003-04-04). The certificate is suspended on the identified
holder's request, or when there are well-founded reasons to believe it was issued on wrong/false information, that its
content no longer matches reality, or that confidentiality of the signature-creation data is not assured. -/
def mustSuspend (holderRequestIdentified wellFoundedReasons : Bool) : Bool := holderRequestIdentified || wellFoundedReasons

/-- Source: DL 290-D/1999 [corpo] art. 30 n.º 2 (vigor 2003-04-04). A suspension on well-founded reasons must be
reasoned, promptly communicated to the holder and immediately entered in the certificate's register. -/
def reasonSuspensionProcedureOk (reasoned communicated registered : Bool) : Bool := reasoned && communicated && registered

/-- Source: DL 290-D/1999 [corpo] art. 30 n.º 3 (vigor 2003-04-04). The certificate is revoked on the identified holder's
request; after a suspension when the false/erroneous/changed information or lost confidentiality is confirmed; when the
certifier ceases without transferring its documentation; or when the authority orders it for a legally founded reason. -/
def mustRevokeCertificate (holderRequestIdentified suspendedAndGroundConfirmed certifierCeasedWithoutTransfer authorityOrders : Bool) : Bool :=
  holderRequestIdentified || suspendedAndGroundConfirmed || certifierCeasedWithoutTransfer || authorityOrders

/-- Source: DL 290-D/1999 [corpo] art. 30 n.º 4 (vigor 2003-04-04). A revocation under n.º 3 b), c) or d) is always
reasoned, communicated to the holder and immediately registered. -/
def revocationDecisionProcedureOk (reasoned communicated registered : Bool) : Bool := reasoned && communicated && registered

/-- Source: DL 290-D/1999 [corpo] art. 30 n.º 5 (vigor 2003-04-04). Suspension or revocation can be set up against third
parties from entry in the register, unless it is proved that the third party already knew the reason. -/
def opposableToThirdParty (entered : Bool) (thirdPartyKnewReason : Bool) : Bool := entered || thirdPartyKnewReason

/-- Source: DL 290-D/1999 [corpo] art. 30 n.º 6 (vigor 2003-04-04). Information on a certificate is kept for at least 20
years from its suspension or revocation: the earliest date until which it must be kept. -/
def retainUntil (suspendedOrRevoked : Date) : Date := addYears suspendedOrRevoked 20

/-- Source: DL 290-D/1999 [corpo] art. 30 n.º 7 (vigor 2003-04-04). Suspension or revocation states the date and time from
which it takes effect, which cannot precede its public disclosure (times as minutes since an origin). -/
def effectTimeValid (effective publiclyDisclosed : Nat) : Bool := decide (publiclyDisclosed ≤ effective)

/-- Source: DL 290-D/1999 [corpo] art. 30 n.º 8 (vigor 2003-04-04). After suspension, revocation or expiry of a certificate,
issuing a certificate for the same signature-creation data (by anyone) is forbidden. -/
def reissueForbidden (suspendedRevokedOrExpired : Bool) : Bool := suspendedRevokedOrExpired

/-- A revocation request by the identified holder always forces revocation, with no suspension step needed. -/
theorem holder_request_forces_revocation (a b c : Bool) : mustRevokeCertificate true a b c = true := by
  simp [mustRevokeCertificate]

/-- The retention of art. 30 n.º 6 is the 20 years of art. 24 r) counted from a later start: for any dates the end falls
at least 20 calendar years after (same month and day, or the clamped day). -/
theorem retainUntil_year (d : Date) (hm : d.m ≤ 12) : (retainUntil d).y = d.y + 20 := by
  unfold retainUntil addYears addMonths
  show (d.y * 12 + (d.m - 1) + 12 * 20) / 12 = d.y + 20
  omega

/-- An effect stamped before publication is invalid; at publication it is fine. -/
theorem no_retroactive_effect (e p : Nat) (h : e < p) : effectTimeValid e p = false := by
  unfold effectTimeValid; simp; omega

/-! ## Art. 33 -/

/-- Source: DL 290-D/1999 [corpo] art. 33 n.º 1 (vigor 2003-04-04). A certifier issuing qualified certificates must be
audited by a security auditor meeting the regulated requirements. -/
def auditRequired (issuesQualifiedCertificates : Bool) : Bool := issuesQualifiedCertificates

/-- Source: DL 290-D/1999 [corpo] art. 33 n.º 2 (vigor 2003-04-04). The auditor sends the annual security report to the
authority by 31 March of each calendar year: last day for the report of civil year `y`. -/
def auditReportDue (y : Nat) : Date := ⟨y, 3, 31⟩

/-- Source: DL 290-D/1999 [corpo] art. 33 n.º 2 (vigor 2003-04-04). Whether a report sent on `sent` meets the deadline of
the calendar year of dispatch. -/
def auditReportOnTime (sent : Date) : Bool := decide (sent ≤ auditReportDue sent.y)

theorem audit_report_cliff : auditReportOnTime ⟨2026, 3, 31⟩ = true ∧ auditReportOnTime ⟨2026, 4, 1⟩ = false := by decide

/-! ## Art. 36-B -/

/-- The two classes of infraction: n.º 1 and n.º 2 of art. 35 (the article itself is outside this batch). -/
inductive InfractionClass where
  | n1
  | n2
  deriving DecidableEq, Repr

/-- Lower and upper bound of a coima in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving Repr

/-- Source: DL 290-D/1999 [corpo] art. 36-B n.º 1 e n.º 2 (vigor 2009-04-14). Coima frame by class and offender: class n.º 1:
1 500 € to 3 740,98 € (natural persons), 15 000 € to 44 891,81 € (legal persons); class n.º 2: 500 € to 2 500 € and
6 000 € to 30 000 €. -/
def frame (c : InfractionClass) (legalPerson : Bool) : Frame :=
  match c, legalPerson with
  | .n1, false => ⟨150000, 374098⟩
  | .n1, true => ⟨1500000, 4489181⟩
  | .n2, false => ⟨50000, 250000⟩
  | .n2, true => ⟨600000, 3000000⟩

/-- Source: DL 290-D/1999 [corpo] art. 36-B n.º 1, n.º 2 e n.º 3 (vigor 2009-04-14). A coima is within the frame; when the
act is negligent, negligence is punishable and both limits are halved (checked as `2 * amount` against the original frame). -/
def coimaLawful (c : InfractionClass) (legalPerson negligent : Bool) (amount : Cents) : Bool :=
  let f := frame c legalPerson
  if negligent then decide (f.lo ≤ 2 * amount) && decide (2 * amount ≤ f.hi)
  else decide (f.lo ≤ amount) && decide (amount ≤ f.hi)

/-- Source: DL 290-D/1999 [corpo] art. 36-B n.º 4 (vigor 2009-04-14). The accessory sanction of prohibition from
acting as a certifier issuing qualified certificates lasts at most two years (24 months), according to gravity and fault
(`gravityAndFaultJustify`). -/
def accessorySanctionLawful (months : Nat) (gravityAndFaultJustify : Bool) : Bool :=
  gravityAndFaultJustify && decide (months ≤ 24)

/-- Source: DL 290-D/1999 [corpo] art. 36-B n.º 5 (vigor 2009-04-14). Whenever an infraction of art. 35 n.º 1 is
committed, it is published on the authority's website and in the register of art. 9 n.º 2. -/
def publicityDone (class_ : InfractionClass) (onWebsite inRegister : Bool) : Bool :=
  match class_ with
  | .n1 => onWebsite && inRegister
  | .n2 => true

/-- A negligent coima is lawful iff its double lies in the original frame (both limits halved). -/
theorem negligent_halving (c : InfractionClass) (lp : Bool) (x : Cents) :
    coimaLawful c lp true x = true ↔ (frame c lp).lo ≤ 2 * x ∧ 2 * x ≤ (frame c lp).hi := by
  unfold coimaLawful; simp

/-- Frames are non-degenerate. -/
theorem frames_nonempty (c : InfractionClass) (lp : Bool) : (frame c lp).lo < (frame c lp).hi := by
  cases c <;> cases lp <;> decide

/-- The upper limit for legal persons (class n.º 1) is odd in cents, so the negligent maximum is a half-cent: this is
why the halving is stated on doubled amounts. -/
theorem legal_n1_halved_max_not_whole_cents : (frame .n1 true).hi % 2 = 1 := by decide

/-- The largest negligent coima (class n.º 1, natural person) is 1 870,49 €, i.e. 187049 cents. -/
theorem negligent_max_natural_n1 :
    coimaLawful .n1 false true 187049 = true ∧ coimaLawful .n1 false true 187050 = false := by decide

/-- Negligence never raises the minimum: the lowest negligent coima is half the ordinary minimum. -/
theorem negligent_minimum_halved (c : InfractionClass) (lp : Bool) :
    coimaLawful c lp true ((frame c lp).lo / 2) = true := by
  cases c <;> cases lp <;> decide

/-! ## Art. 36-C -/

/-- Source: DL 290-D/1999 [corpo] art. 36-C n.º 2 (vigor 2009-04-14). Proceeds of coimas: 60 % to the State (rounded
down to a whole cent) and 40 % to the authority (the remainder). -/
def stateShare (proceeds : Int) : Int := proceeds * 60 / 100

/-- Source: DL 290-D/1999 [corpo] art. 36-C n.º 2 (vigor 2009-04-14). The credentialing authority's share: the remainder after the State's 60 %. -/
def authorityShare (proceeds : Int) : Int := proceeds - stateShare proceeds

theorem shares_add_up (p : Int) : stateShare p + authorityShare p = p := by
  unfold authorityShare stateShare; omega

/-- On any proceeds the authority gets at least the 40 %. -/
theorem authority_at_least_40 (p : Int) : 40 * p ≤ 100 * authorityShare p := by
  unfold authorityShare stateShare; omega

/-! ## Art. 39 -/

/-- Source: DL 290-D/1999 [corpo] art. 39 n.º 1 (vigor 2003-04-04). The regulatory decree is to be adopted within 150
days: last day, counting from `start` (the statute does not say from what event; see header). -/
def regulationDeadline (start : Date) : Date := Date.addDays start 150

/-- Source: DL 290-D/1999 [corpo] art. 39 n.º 1 (vigor 2003-04-04). Whether the regulation is late on `today`. -/
def regulationLate (start today : Date) (adopted : Option Date) : Bool :=
  decide (regulationDeadline start < today) &&
  (match adopted with | none => true | some a => decide (regulationDeadline start < a))

end Law.Acts.DL_290_D_1999.P001
