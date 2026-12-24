import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Lei 31/2003 (adoption reform), batch 013: decreto art. 13; anexo arts. 1978–1984, 1991, 1992, 2002, 2002-A
# of the Código Civil (as re-enacted) and arts. 3, 4, 6–10, 13, 17, 22, 26-A, 163 of the annexed adoption regime

## Articles formalized
* decreto 13: entry into force one month after publication (2003-08-22 → 2003-09-22); not applicable to pending
  adoption processes unless more favourable to the bond; first report for the year 2004.
* CC 1978: grounds a)–e) for confiança com vista a futura adopção (e: ≥ 3 months of manifest disinterest),
  the n.º 4 bar when the child lives with an ascendant / collateral up to the 3rd degree / tutor, and legitimacy
  to apply (n.ºs 5–6).
* CC 1979: who may adopt plenamente (couple married > 4 years, both > 25; single person > 30, or > 25 for a
  spouse's child), the 60-year ceiling at confiança, the 50-year age-gap cap from age 50, its exception (n.º 4) and
  the stepchild exemption (n.º 5).
* CC 1980: who may be adopted plenamente (< 15 at the petition, or < 18 non-emancipated if confided at ≤ 15 or a
  spouse's child).
* CC 1981: required consents (n.º 1), the n.º 2 substitution, the dispensations (n.º 3, incl. the 18 / 6 months
  of c)).
* CC 1982 n.º 3: the mother's consent not before six weeks after birth; 1982 n.ºs 1–2 as inputs.
* CC 1983: lapse of consent after three years. CC 1984: mandatory hearings.
* CC 1991: legitimacy and periods for revision (6 months, capped at 3 years after res judicata for a)/b)).
* CC 1992: who may adopt restritamente. CC 2002: list of the adoptee's property within 30 days.
  CC 2002-A: accounts until two years after majority / emancipation.
* Regime arts. 3 (5-day / 15-day communications), 4 n.º 3 (15 days to the central authority), 6 (study within six
  months, confirmation every 18 months), 7 (appeal in 30 days, remittal in 15, decision in 15, no further appeal),
  8 (confiança administrativa: child > 6 weeks, non-opposition, court check when proceedings are pending, 5-day
  communication), 9 (pre-adoption ≤ 6 months, report in 30 days), 10 (when adoption may be requested; 1-year
  reappraisal), 13 (spouse's child: pre-adoption ≤ 3 months, no 1-year reappraisal), 17 (10 days), 22 and 26-A
  (3 months, then the MP / central authority must seek revision), 163 (curadoria provisória; MP after 30 days).

## Modelling choices and readings
* Ages and durations are completed years (`Nat`). "ter mais de N anos" is read as having passed the N-th
  birthday (`moreThan n age := n ≤ age`); the birthday itself is ignored. "menos de N anos" is `age < N`,
  "maior de 12 anos" / "idade superior a 12 anos" is `moreThan 12`. With this reading "idade não superior a 15"
  (1980 n.º 2) coincides with "menos de 15".
* 1979 n.º 3 "a partir dos 50 anos" is measured at the date of confiança, like the 60-year ceiling.
* Periods in months / years use the CC 279 c) calendar rule (`Law.Prazos.addMonths`); days are calendar days
  (no rolling to a working day, which would only lengthen them, except in regime art. 7 n.º 1). "no
  prazo de N" includes the last day.
* Regime art. 7 n.º 1: the appeal is presented to the body that gave the decision (n.º 2), so the
  end of the 30 days passes from a Sunday or a holiday (Código Civil, arts. 279 e) and 296), and the
  judicial holidays do not count. The other reading: it is an act in court, and they also move the
  end.
* 1982 n.º 3 "decorridas seis semanas após o parto" = on or after birth + 42 days; regime 8 n.º 2 "idade superior a
  seis semanas" = strictly after birth + 42 days (`confiancaAdmin_after_earliest_consent`).
* Judgment facts ("motivos ponderosos", "grave dificuldade em as ouvir", "se este o julgar necessário",
  "interesse do menor", "em tempo útil") are `Bool` inputs.

## Findings
None. The wrong cross-references of the 2003 text were corrected by Lei 143/2015 [decreto] art. 2;
they are kept as historical notes.

## Notes (not findings)
* 1978 n.º 4, in this 2003 text: «situações previstas nas alíneas a), c), d) e e) do número
  anterior» — the "número anterior" is n.º 3, which has no alíneas. Read literally the n.º 4 bar
  (child living with a grandparent, uncle, sibling or tutor) never applies:
  `art1978_n4_literal_void`, `art1978_n4_readings_differ`. The Código Civil in force (DL 47344/1966
  [anexo]) reads «nas alíneas a), c), d) e e) do n.º 1».
* 1981 n.º 2, in this 2003 text: «No caso previsto no n.º 2 do artigo 1978.º … o do parente aí
  referido ou do tutor» — 1978 n.º 2 states no case and names no relative (this text added new n.ºs
  2 and 3 to art. 1978, and the rule on the relatives became n.º 4). Read literally the substitute
  consent of the relative / tutor has no referent: `art1981_n2_readings_differ`. The text in force
  describes the case itself, «Nos casos previstos nas alíneas c), d) e e) do n.º 1 do artigo 1978.º,
  sempre que a criança se encontre a viver com ascendente colateral até ao 3.º grau ou tutor e a seu
  cargo»; n.º 3 b), which repeated «do n.º 2 do artigo 1978.º», is revoked.
* `diff_cap_automatic_below_50`: below 50 the age-gap cap of 1979 n.º 3 can never bind, so "a partir dos 50"
  changes nothing. `restricted_has_no_gap_cap`: CC 1992 has the 60-year ceiling but no age-gap cap, so a
  55-year-old may adopt a newborn restritamente but not plenamente.
* `couple_can_individual_cannot`: two spouses aged 26 married 5 years may adopt plenamente jointly, neither alone.
* `revision_ab_barred_late_knowledge`: for 1991 n.º 1 a)/b) a person who learns of the adoption more than 3 years
  after res judicata has no period at all.
* Regime arts. 22 and 26-A both require revision after 3 months (MP for a national child adopted abroad, central
  authority for an adoption decreed in the child's country of origin); they sit in different chapters.
* Regime art. 4 n.ºs 1–2, 6 n.ºs 2–3, 8 n.º 6 b)–c), 9 n.º 3, 17 n.ºs 1 and 3, 22 n.ºs 2–4, 26-A n.ºs 2–4,
  163 n.º 3 are procedural duties with nothing decidable; they are mentioned only.
* decreto 13 n.º 2 refers to the report of decreto art. 10 (read in the DB, current text: annual report to the AR by
  the end of March); only the first reporting year is encoded.

## Left out
* CC 1916 (lifting of inhibition), 1973 (inquiry), 1985 (secrecy), 1990 (revision grounds), the protection law.
-/

namespace Law.Acts.Lei_31_2003.P013

open Law
open Law.Prazos (passaFim)

/-- "ter mais de `n` anos" in completed years (past the `n`-th birthday). -/
def moreThan (n age : Nat) : Bool := n ≤ age

/-- Calendar addition of years (CC 279 c)). -/
def addYears (t : Date) (k : Nat) : Date := Law.Prazos.addMonths t (12 * k)

/-- Earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-! ## decreto art. 13 -/

def publication : Date := ⟨2003, 8, 22⟩

/-- Source: Lei 31/2003 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Entry into force one month after publication. -/
def entryIntoForce : Date := Law.Prazos.addMonths publication 1

example : entryIntoForce = ⟨2003, 9, 22⟩ := by decide

/-- Source: Lei 31/2003 [decreto] art. 13 n.º 1 (vigor 1900-01-01). The new law applies to an adoption process unless it
was pending at entry into force; to pending ones only if its provisions are more favourable to the bond. -/
def newLawApplies (pendingAtEntry moreFavourableToBond : Bool) : Bool :=
  !pendingAtEntry || moreFavourableToBond

/-- Source: Lei 31/2003 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The art. 10 report is due for a year iff year ≥ 2004. -/
def reportDueFor (year : Nat) : Bool := 2004 ≤ year

/-! ## CC art. 1978 — confiança com vista a futura adopção -/

inductive Ground | a | b | c | d | e
  deriving DecidableEq, Repr

structure ConfiancaFacts where
  parentsUnknownOrDeceased : Bool
  priorConsent : Bool
  abandoned : Bool
  seriousDanger : Bool            -- d), even by mental incapacity
  childInCare : Bool              -- e): acolhido por particular ou instituição
  manifestDisinterest : Bool
  monthsOfDisinterest : Nat       -- e): immediately preceding the application
  bondsAbsentOrCompromised : Bool -- n.º 1 chapeau
  livesWithRelativeOrTutor : Bool -- n.º 4: ascendente, colateral até ao 3.º grau ou tutor, a seu cargo
  relativeEndangers : Bool        -- n.º 4 first exception
  courtFindsInadequate : Bool     -- n.º 4 second exception

/-- Source: Lei 31/2003 [anexo] art. 1978 n.º 1 a)–e) (vigor 1900-01-01). Whether the invoked ground is objectively verified;
e) needs at least three months of manifest disinterest. -/
def groundVerified (f : ConfiancaFacts) : Ground → Bool
  | .a => f.parentsUnknownOrDeceased
  | .b => f.priorConsent
  | .c => f.abandoned
  | .d => f.seriousDanger
  | .e => f.childInCare && f.manifestDisinterest && 3 ≤ f.monthsOfDisinterest

/-- Readings of the n.º 4 cross-reference "alíneas … do número anterior". -/
inductive Reading | literal | intended
  deriving DecidableEq, Repr

/-- Source: Lei 31/2003 [anexo] art. 1978 n.º 4 (vigor 1900-01-01). Grounds subject to the relatives bar: literally the
alíneas of n.º 3 (there are none); intended a), c), d), e) of n.º 1. -/
def n4Grounds : Reading → Ground → Bool
  | .literal, _ => false
  | .intended, g => g != .b

/-- Source: Lei 31/2003 [anexo] art. 1978 n.ºs 1 and 4 (vigor 1900-01-01). The court may order confiança on ground `g`. -/
def confiancaPossible (r : Reading) (f : ConfiancaFacts) (g : Ground) : Bool :=
  f.bondsAbsentOrCompromised && groundVerified f g &&
  !(n4Grounds r g && f.livesWithRelativeOrTutor && !(f.relativeEndangers || f.courtFindsInadequate))

theorem art1978_n4_literal_void (f : ConfiancaFacts) (g : Ground) :
    confiancaPossible .literal f g = (f.bondsAbsentOrCompromised && groundVerified f g) := by
  cases g <;> simp [confiancaPossible, n4Grounds]

/-- Abandoned child living with and in the care of a grandparent who does not endanger it: barred under the intended
reading, allowed under the literal one. -/
theorem art1978_n4_readings_differ :
    ∃ f, confiancaPossible .literal f .c = true ∧ confiancaPossible .intended f .c = false :=
  ⟨⟨false, false, true, false, false, false, 0, true, true, false, false⟩, by decide, by decide⟩

inductive Applicant
  | ministerioPublico | segurancaSocial | administrativeCustodian | institutionDirector
  | candidateJudicialCustody   -- n.º 6 a)
  | candidateNotConfirmed      -- n.º 6 b)
  | other
  deriving DecidableEq, Repr

structure CandidateFacts where
  selected : Bool
  hasChildByPriorJudicialDecision : Bool
  hasChildInCare : Bool
  conditionsForAdminConfianca : Bool
  ssDidNotConfirm : Bool          -- after the study, or after the study period lapsed

/-- Source: Lei 31/2003 [anexo] art. 1978 n.ºs 5 and 6 (vigor 1900-01-01). Legitimacy to apply for confiança judicial. -/
def hasStanding (c : CandidateFacts) : Applicant → Bool
  | .ministerioPublico | .segurancaSocial | .administrativeCustodian | .institutionDirector => true
  | .candidateJudicialCustody => c.selected && c.hasChildByPriorJudicialDecision
  | .candidateNotConfirmed => c.selected && c.hasChildInCare && c.conditionsForAdminConfianca && c.ssDidNotConfirm
  | .other => false

/-! ## CC arts. 1979, 1980, 1992 — ages -/

/-- Source: Lei 31/2003 [anexo] art. 1979 n.º 1 (vigor 1900-01-01). Joint full adoption by spouses. -/
def jointEligible (yearsMarried : Nat) (separated : Bool) (age1 age2 : Nat) : Bool :=
  moreThan 4 yearsMarried && !separated && moreThan 25 age1 && moreThan 25 age2

/-- Source: Lei 31/2003 [anexo] art. 1979 n.º 2 (vigor 1900-01-01). Full adoption by one person. -/
def singleEligible (age : Nat) (spouseChild : Bool) : Bool :=
  moreThan 30 age || (spouseChild && moreThan 25 age)

/-- Source: Lei 31/2003 [anexo] art. 1979 n.ºs 3, 4 and 5 (vigor 1900-01-01). Ceiling of 60 at confiança and, from 50,
age gap ≤ 50 unless "motivos ponderosos" (n.º 4); none of it for a spouse's child (n.º 5). -/
def plenaAgeLimitsOk (spouseChild : Bool) (ageAtConfianca gap : Nat) (weightyReasons : Bool) : Bool :=
  spouseChild ||
    (!moreThan 60 ageAtConfianca && (ageAtConfianca < 50 || !moreThan 50 gap || weightyReasons))

/-- Source: Lei 31/2003 [anexo] art. 1980 n.ºs 1 and 2 (vigor 1900-01-01). Who may be adopted plenamente. -/
def adopteeEligible (spouseChild confided : Bool) (ageAtPetition : Nat) (emancipated : Bool)
    (ageWhenConfided : Nat) : Bool :=
  (spouseChild || confided) &&
    (ageAtPetition < 15 ||
      (ageAtPetition < 18 && !emancipated && ((confided && !moreThan 15 ageWhenConfided) || spouseChild)))

/-- Source: Lei 31/2003 [anexo] art. 1992 n.ºs 1 and 2 (vigor 1900-01-01). Who may adopt restritamente. -/
def restrictedEligible (age ageAtConfianca : Nat) (spouseChild : Bool) : Bool :=
  moreThan 25 age && (spouseChild || !moreThan 60 ageAtConfianca)

theorem diff_cap_automatic_below_50 (adopter adoptee : Nat) (h : adopter < 50) :
    moreThan 50 (adopter - adoptee) = false := by
  simp [moreThan]; omega

theorem restricted_has_no_gap_cap :
    restrictedEligible 55 55 false = true ∧ plenaAgeLimitsOk false 55 55 false = false := by decide

theorem couple_can_individual_cannot :
    jointEligible 5 false 26 26 = true ∧ singleEligible 26 false = false := by decide

/-- A child confided at 14 can still be adopted at 17 if not emancipated. -/
example : adopteeEligible false true 17 false 14 = true := by decide

/-! ## CC art. 1981 — consents -/

structure ConsentFacts where
  adopteeAge : Nat
  adopterMarriedNotSeparated : Bool
  judicialConfiancaOrMeasure : Bool  -- confiança judicial or protection measure com vista a futura adopção
  parentsDeceased : Bool
  relativeHasChargeAndLivesWith : Bool -- ascendente, colateral até 3.º grau ou tutor
  confiancaGroundCDE : Bool          -- confiança grounded on 1978 n.º 1 c), d) or e)
  relativesCase : Bool               -- the case of the relatives rule of 1978 (n.º 4 by intention)

/-- Source: Lei 31/2003 [anexo] art. 1981 n.º 1 a) and b) (vigor 1900-01-01). Consent of the adoptee over 12 and of the
non-separated spouse. -/
def adopteeConsentNeeded (c : ConsentFacts) : Bool := moreThan 12 c.adopteeAge
def spouseConsentNeeded (c : ConsentFacts) : Bool := c.adopterMarriedNotSeparated

/-- Source: Lei 31/2003 [anexo] art. 1981 n.º 1 c) and n.º 2 (vigor 1900-01-01). Parents' consent, unless there was
confiança judicial / protection measure, or in the n.º 2 case. Literally n.º 2 points to 1978 n.º 2, which states
no case, so it never applies; intended, the 1978 n.º 4 relatives case with a c)/d)/e) ground. -/
def n2Case (r : Reading) (c : ConsentFacts) : Bool :=
  match r with
  | .literal => false
  | .intended => c.relativesCase && c.confiancaGroundCDE

def parentsConsentNeeded (r : Reading) (c : ConsentFacts) : Bool :=
  !c.judicialConfiancaOrMeasure && !n2Case r c

/-- Source: Lei 31/2003 [anexo] art. 1981 n.º 1 d) and n.º 2 (vigor 1900-01-01). Consent of the relative / tutor. -/
def relativeConsentNeeded (r : Reading) (c : ConsentFacts) : Bool :=
  (c.parentsDeceased && c.relativeHasChargeAndLivesWith) ||
    (n2Case r c && !c.judicialConfiancaOrMeasure)

theorem art1981_n2_readings_differ :
    ∃ c, parentsConsentNeeded .literal c = true ∧ parentsConsentNeeded .intended c = false ∧
      relativeConsentNeeded .literal c = false ∧ relativeConsentNeeded .intended c = true :=
  ⟨⟨5, false, false, false, true, true, true⟩, by decide, by decide, by decide, by decide⟩

inductive ConsentHolder | adoptee | spouse | parent | relative
  deriving DecidableEq, Repr

/-- Source: Lei 31/2003 [anexo] art. 1981 n.º 3 c) (vigor 1900-01-01). Parents inhibited: dispensable once 18 months have
passed since the inhibition became final (or 6 months since the decision rejecting another request) without a
request to lift it. -/
def inhibitionDispensable (finalDecision today : Date) (rejectionOfOtherRequest liftRequested : Bool) : Bool :=
  let months := if rejectionOfOtherRequest then 6 else 18
  Law.Prazos.addMonths finalDecision months ≤ today && !liftRequested

/-- Source: Lei 31/2003 [anexo] art. 1981 n.º 3 a), b) and c) (vigor 1900-01-01). The court may dispense the consent. -/
def consentDispensable (h : ConsentHolder) (incapableOrHardToHear situationAllowingConfiancaCDE
    parentInhibitionDispensable : Bool) : Bool :=
  incapableOrHardToHear ||
    (match h with
     | .parent => situationAllowingConfiancaCDE || parentInhibitionDispensable
     | .relative => situationAllowingConfiancaCDE
     | _ => false)

/-! ## CC arts. 1982–1984 -/

/-- Source: Lei 31/2003 [anexo] art. 1982 n.ºs 1 and 3 (vigor 1900-01-01). The mother's consent is valid only before the
judge, referring unequivocally to full adoption, and not before six weeks after birth. -/
def motherConsentValid (birth consent : Date) (beforeJudge unequivocal : Bool) : Bool :=
  beforeJudge && unequivocal && decide (birth.addDays 42 ≤ consent)

/-- Source: Lei 31/2003 [anexo] art. 1982 n.ºs 1 and 2 (vigor 1900-01-01). Any other consent: before the judge,
unequivocal; no pending process or identified adopter needed. -/
def consentValid (beforeJudge unequivocal : Bool) : Bool := beforeJudge && unequivocal

/-- Source: Lei 31/2003 [anexo] art. 1983 (vigor 1900-01-01). The consent has lapsed on `today` if three years have run
and the child was neither adopted nor confided (administrative, judicial or protection measure) within them. -/
def consentLapsed (consent today : Date) (adoptedOrConfidedOn : Option Date) : Bool :=
  let deadline := addYears consent 3
  decide (deadline < today) &&
    match adoptedOrConfidedOn with
    | none => true
    | some t => decide (deadline < t)

/-- Source: Lei 31/2003 [anexo] art. 1984 a) and b) (vigor 1900-01-01). Mandatory hearings: an adopter's child over 12;
the ascendants (or, failing them, adult siblings) of the deceased parent of a spouse's child whose consent is not
required, unless incapable or hard to hear. -/
def mustHearAdopterChild (age : Nat) : Bool := moreThan 12 age
def mustHearDeceasedParentsKin (spouseChild consentNeeded incapableOrHardToHear : Bool) : Bool :=
  spouseChild && !consentNeeded && !incapableOrHardToHear

/-! ## CC art. 1991 — revision -/

inductive RevisionCase | missingConsent | viciatedConsent | adopteeGround   -- 1990 n.º 1 a)/b), c)/d), e)
  deriving DecidableEq, Repr

/-- Source: Lei 31/2003 [anexo] art. 1991 n.ºs 1 and 2 (vigor 1900-01-01). Last day to ask for revision: 6 months from
knowledge capped at 3 years after res judicata (a/b), 6 months after the vice ceased (c/d), 6 months after the
adoptee's majority or emancipation (e). `trigger` is that knowledge / cessation / majority date. -/
def revisionDeadline (k : RevisionCase) (resJudicata trigger : Date) : Date :=
  match k with
  | .missingConsent => dmin (Law.Prazos.addMonths trigger 6) (addYears resJudicata 3)
  | .viciatedConsent | .adopteeGround => Law.Prazos.addMonths trigger 6

/-- Source: Lei 31/2003 [anexo] art. 1991 n.º 1 (vigor 1900-01-01). Who may ask. -/
def revisionStanding (k : RevisionCase) (consentMissing consentViciated isAdoptee : Bool) : Bool :=
  match k with
  | .missingConsent => consentMissing
  | .viciatedConsent => consentViciated
  | .adopteeGround => isAdoptee

theorem revision_ab_barred_late_knowledge (rj k : Date) (h : addYears rj 3 < k) :
    revisionDeadline .missingConsent rj k < k := by
  show (dmin (Law.Prazos.addMonths k 6) (addYears rj 3)).key < k.key
  have h' : (addYears rj 3).key < k.key := h
  unfold dmin
  by_cases h1 : Law.Prazos.addMonths k 6 ≤ addYears rj 3
  · rw [if_pos h1]
    have : (Law.Prazos.addMonths k 6).key ≤ (addYears rj 3).key := h1
    omega
  · rw [if_neg h1]; exact h'

/-! ## CC arts. 2002, 2002-A — restricted adoption: property -/

/-- Source: Lei 31/2003 [anexo] art. 2002 n.º 1 (vigor 1900-01-01). If the court deems it necessary, the adopter files the
list of the adoptee's property within 30 days of notification of the decree (`none` = no duty). -/
def propertyListDeadline (notification : Date) (courtDeemsNecessary : Bool) : Option Date :=
  if courtDeemsNecessary then some (notification.addDays 30) else none

/-- Source: Lei 31/2003 [anexo] art. 2002 n.º 2 (vigor 1900-01-01). A complementary list may be demanded while the adoptee
is a minor or incapable and acquires property or there is subrogation. -/
def complementaryListDemandable (minorOrIncapable newPropertyOrSubrogation : Bool) : Bool :=
  minorOrIncapable && newPropertyOrSubrogation

inductive AccountsRequester | ministerioPublico | naturalParent | adoptee | other
  deriving DecidableEq, Repr

/-- Source: Lei 31/2003 [anexo] art. 2002-A (vigor 1900-01-01). Accounts may be demanded on the request of MP, natural
parents or the adoptee, until two years after majority or emancipation. -/
def accountsDemandable (who : AccountsRequester) (majorityOrEmancipation request : Date) : Bool :=
  who != .other && decide (request ≤ addYears majorityOrEmancipation 2)

/-! ## Annexed regime -/

/-- Source: Lei 31/2003 [anexo] art. 3 n.ºs 1, 2 and 4 (vigor 1900-01-01). IPSS report a placement within 5 days to the
CPCJ (or the MP); social security reports to the MP within 15 days of what it receives or does. -/
def ipssPlacementReportDeadline (placement : Date) : Date := placement.addDays 5
def ssToMinisterioPublicoDeadline (received : Date) : Date := received.addDays 15

/-- Source: Lei 31/2003 [anexo] art. 3 n.ºs 1 and 3 (vigor 1900-01-01). Duties to inform social security (no period). -/
def mustInformSS (knowsOfSituation1978OrHasAdoptableChild : Bool) : Bool := knowsOfSituation1978OrHasAdoptableChild

/-- Source: Lei 31/2003 [anexo] art. 4 n.º 3 (vigor 1900-01-01). If adoption in Portugal is not possible in useful time
and confiança judicial is final, social security informs the central authority within 15 days of res judicata. -/
def centralAuthorityNotice (adoptionInPTFeasible judicialConfianca : Bool) (resJudicata : Date) : Option Date :=
  if !adoptionInPTFeasible && judicialConfianca then some (resJudicata.addDays 15) else none

/-- Source: Lei 31/2003 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Study of the candidacy within six months of receipt. -/
def studyDeadline (received : Date) : Date := Law.Prazos.addMonths received 6

/-- Source: Lei 31/2003 [anexo] art. 6 n.º 4 (vigor 1900-01-01). The k-th confirmation request (every 18 months). -/
def confirmationRequest (start : Date) (k : Nat) : Date := Law.Prazos.addMonths start (18 * k)

inductive SSDecision | rejectsCandidacy | refusesDelivery | notConfirmPermanence | accepts
  deriving DecidableEq, Repr

/-- Source: Lei 31/2003 [anexo] art. 6 n.º 3 and art. 7 n.º 1 (vigor 1900-01-01). Adverse decisions are appealable (and the
notification must say so). -/
def appealable : SSDecision → Bool
  | .accepts => false
  | _ => true

/-- Source: Lei 31/2003 [anexo] art. 7 n.ºs 1–4 (vigor 1900-01-01). Appeal within 30 days; if not repaired, remittal to
court within 15 days; judge decides within 15 days; that decision is final. -/
def appealDeadline (notified : Date) : Date := passaFim (notified.addDays 30)
def remittalDeadline (appealFiled : Date) : Date := appealFiled.addDays 15
def judgeDecisionDeadline (received : Date) : Date := received.addDays 15
def courtDecisionAppealable : Bool := false

/-- The 30 days end on Sunday, 6 July 2025: the last day is Monday the 7th. -/
example : appealDeadline ⟨2025, 6, 6⟩ = ⟨2025, 7, 7⟩ := by decide +kernel

structure AdminConfianca where
  birth : Date
  decision : Date
  representativeOpposes : Bool
  guardianOpposes : Bool        -- de direito ou de facto (n.º 5)
  childAge : Nat
  childOpposes : Bool
  proceedingsPending : Bool     -- promoção e protecção or tutelar cível
  courtFindsInInterest : Bool

/-- Source: Lei 31/2003 [anexo] art. 8 n.ºs 2–4 (vigor 1900-01-01). Confiança administrativa: child older than six weeks;
no opposition by the legal representative, the guardian, or the child over 12; court approval if proceedings pend. -/
def adminConfiancaAllowed (a : AdminConfianca) : Bool :=
  decide (a.birth.addDays 42 < a.decision) && !a.representativeOpposes && !a.guardianOpposes &&
    !(moreThan 12 a.childAge && a.childOpposes) && (!a.proceedingsPending || a.courtFindsInInterest)

/-- Source: Lei 31/2003 [anexo] art. 8 n.º 6 a) (vigor 1900-01-01). Report of the decision (or blocking opposition) to the
MP within five days. -/
def adminConfiancaReportDeadline (decision : Date) : Date := decision.addDays 5

/-- Regime 8 n.º 2 vs CC 1982 n.º 3: any admissible confiança administrativa comes after the earliest day the mother can
consent. -/
theorem confiancaAdmin_after_earliest_consent (a : AdminConfianca) (h : adminConfiancaAllowed a = true) :
    motherConsentValid a.birth a.decision true true = true := by
  simp only [adminConfiancaAllowed, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [motherConsentValid, Bool.true_and, decide_eq_true_eq]
  have := h.1.1.1.1
  show (a.birth.addDays 42).key ≤ a.decision.key
  have : (a.birth.addDays 42).key < a.decision.key := this
  omega

/-- Source: Lei 31/2003 [anexo] art. 9 n.ºs 1–2 and art. 13 n.º 1 (vigor 1900-01-01). Pre-adoption lasts at most six months
(three for a spouse's child); the inquiry report is due 30 days after the earlier of conditions being met and the end
of the pre-adoption period. -/
def preAdoptionMaxMonths (spouseChild : Bool) : Nat := if spouseChild then 3 else 6

def reportDeadline (start : Date) (spouseChild : Bool) (conditionsMetOn : Option Date) : Date :=
  let endPre := Law.Prazos.addMonths start (preAdoptionMaxMonths spouseChild)
  let trigger := match conditionsMetOn with
    | none => endPre
    | some t => dmin t endPre
  trigger.addDays 30

/-- Source: Lei 31/2003 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Adoption may be requested once notified of the report or
once the report period has lapsed. -/
def adoptionRequestable (today : Date) (notifiedOn : Option Date) (reportDue : Date) : Bool :=
  decide (reportDue < today) ||
    match notifiedOn with
    | none => false
    | some t => decide (t ≤ today)

/-- Source: Lei 31/2003 [anexo] art. 10 n.º 2 and art. 13 n.º 2 (vigor 1900-01-01). Mandatory reappraisal when adoption is
not requested within one year (counted from when it became requestable); not for a spouse's child. -/
def reappraisalDue (spouseChild : Bool) (requestableFrom today : Date) (requested : Bool) : Bool :=
  !spouseChild && !requested && decide (addYears requestableFrom 1 < today)

/-- Source: Lei 31/2003 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The central authority decides on a foreign candidacy
within 10 days of receipt. -/
def candidacyDecisionDeadline (received : Date) : Date := received.addDays 10

/-- Source: Lei 31/2003 [anexo] art. 22 n.º 1 and art. 26-A n.º 1 (vigor 1900-01-01). If the adopters have not sought
revision of the foreign decree within three months of res judicata, the MP (art. 22) / central authority (art. 26-A)
must do so. -/
def officialRevisionDue (resJudicata today : Date) (adoptersRequested : Bool) : Bool :=
  !adoptersRequested && decide (Law.Prazos.addMonths resJudicata 3 < today)

/-- Source: Lei 31/2003 [anexo] art. 163 n.ºs 1–2 (vigor 1900-01-01). After confiança administrativa the candidate may ask
to be provisional curator; if not requested within 30 days of the decision, the MP must request it. -/
def mpMustRequestCuradoria (decision today : Date) (candidateRequested : Bool) : Bool :=
  !candidateRequested && decide (decision.addDays 30 < today)

end Law.Acts.Lei_31_2003.P013
