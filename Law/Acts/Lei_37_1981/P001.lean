import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 37/1981 (Lei da Nacionalidade): arts. 1, 3, 6, 9, 10, 12-B, 12-C, 14, 15

## Articles formalized
* art. 1: Portuguese by origin (n.º 1 a)-g), presumption for exposed newborns n.º 2, the extra requirement of
  alínea d) in n.º 3, proof of legal residence for alínea f) in n.º 4).
* art. 3: acquisition by marriage or união de facto (more than three years, declaration, judicial recognition of the
  união de facto, the impediments of art. 6 n.º 1 f)-h), protection of the spouse in good faith after nullity).
* art. 6: naturalisation: general rule (n.º 1), minors born in Portugal (n.º 2), stateless persons (n.º 3), children in
  care (n.º 4), the three dispensations of the residence requirement (n.ºs 6, 8, 9), the language presumption (n.º 10),
  the criminal-record certificates (n.º 11), free procedures (n.º 12), the rebuttable presumption of alínea f)
  (n.ºs 14-15) and suspension of the instruction (n.º 16).
* art. 9: grounds of opposition (n.º 1) and the exception for long marriages / common children (n.º 2).
* art. 10: opposition by the Ministério Público within two years of the registration; duty to report.
* art. 12-B: consolidation of nationality after 10 years of good-faith holding, start of the count, fraud.
* art. 12-C: biometric data (which data, who may collect, when they are deleted after a refusal).
* art. 14: effect of filiation on nationality (minority / majority, three-year term).
* art. 15: legal residence (n.ºs 1, 2, 5) and the counting of residence periods within a maximum interval (n.º 3).

## Modelling choices and readings
* Dates are `Law.Date`. "Há mais de N anos" is `start + N years < now` (`addYears`; 29 February is clamped to 28
  February in a non-leap year); "pelo menos N anos" and "no prazo de N anos" use `≤`.
* Art. 15 n.º 3: legal-residence periods are inclusive `[start, stop]` date ranges and are assumed disjoint (the caller
  must not list overlapping periods). The residence requirement of `R` years holds when some window starting at the
  start of a period, of at most the maximum interval (6 / 9 / 12 years) and ending no later than the request, holds at
  least as many residence days as `R` calendar years from that start. Periods after the request are not counted.
* Art. 6 n.º 1 c) / n.º 10: the "primeira parte da alínea c)" is read as the knowledge of the language
  (`reqC`, main reading). The wider reading, language and culture (`reqC_wide`), is also given and
  `presumption_readings_differ` shows the case where they differ.
* Art. 6 n.º 1 f) and n.º 14: the impediment is a rebuttable presumption; whether it was rebutted (after weighing the
  elements of n.º 14 a)-f), by the Ministério Público or, under n.º 15, by a court) is a judgment, so it is an input
  (`presumptionRebutted`).
* Art. 6 n.º 11: "desde que neles tenha tido residência após completar a idade de imputabilidade penal" is read as
  applying to all three kinds of country (`certificateRequired`); the reading where it governs only the countries of
  residence is `certificateRequiredResidenceOnly`; `certificate_readings_differ` gives the difference.
* Art. 6 n.ºs 4, 6, 8, 9 are "pode conceder" (discretion): the functions decide only eligibility, never the grant.
* Art. 9: effective link (alínea a)) is a judgment, an input. When n.º 2 applies, the only surviving ground is alínea a)
  resting on the parameters of art. 6 n.º 1 f)-h); alínea c) falls (reading of "não há oposição ... exceto").
* Art. 10 n.º 1: the opposition is an action in court, so the end of the two years passes from a
  Sunday, a holiday or the judicial holidays (Código Civil, arts. 279 e) and 296). The other
  reading: the application may be filed during the judicial holidays, so they are not equated to
  Sundays.
* Art. 12-B n.º 2: the text does not say which of the three starting events applies in which case; the event is an
  input (`StartEvent`). n.º 3: fraud is the holder's own fraud; a third party in good faith is not affected by another
  person's fraud, which is why only the holder's own flag enters.
* Art. 12-C n.º 4: the 5 years run from the refusal (the text does not say from when). In case of challenge, the only
  trigger the text gives is the final judgment annulling or declaring null the refusal; if the challenge has no such
  outcome (yet) the text gives no date and the function returns `none`.
* Art. 14 n.º 2: "processo judicial" and "reconhecimento em ação judicial" are one Boolean, a final judicial
  establishment of the filiation.

## Findings
None.

## Left out
Art. 1 n.º 4 does not say how the "documentos comprovativos" are checked (inputs only); art. 6 n.º 4 "superior interesse
da criança" and the competence of the Ministério Público to start the procedure; art. 6 n.º 5 and 7 (revoked); art. 12-C
n.º 3 (reuse of data under Lei 7/2007, a cross-reference).
-/

namespace Law.Acts.Lei_37_1981.P001

open Law

/-! ## Helpers -/

/-- `t` plus `n` years; 29 February in a non-leap target year becomes 28 February. -/
def addYears (t : Date) (n : Nat) : Date :=
  let y := t.y + n
  if t.m = 2 ∧ t.d = 29 ∧ Date.isLeap y = false then ⟨y, 2, 28⟩ else ⟨y, t.m, t.d⟩

/-- "Há mais de `n` anos": `now` is strictly after `start + n` years. -/
def moreThanYears (start now : Date) (n : Nat) : Bool := decide (addYears start n < now)

/-! ## Art. 15: legal residence -/

/-- Nationality groups the act distinguishes: Portuguese-speaking countries, EU Member States, others, stateless. -/
inductive Nationality
  | cplp | eu | other | stateless
  deriving DecidableEq, Repr

/-- Maximum interval, in years, in which legal-residence periods may be added up. -/
def Nationality.window : Nationality → Nat
  | .stateless => 6
  | .cplp | .eu => 9
  | .other => 12

/-- A period of legal residence, inclusive of both dates. -/
structure Period where
  start : Date
  stop : Date
  deriving Repr

/-- Days of the period inside `[ws, we)` (day numbers). -/
def Period.overlap (p : Period) (ws we : Nat) : Nat :=
  min (p.stop.toDays + 1) we - max p.start.toDays ws

/-- Days of legal residence in a window starting at `ws`, at most `win` years long and not beyond `asOf`. -/
def countedDays (ps : List Period) (ws : Date) (win : Nat) (asOf : Date) : Nat :=
  let we := min (addYears ws win).toDays (asOf.toDays + 1)
  (ps.map (fun p => p.overlap ws.toDays we)).foldl (· + ·) 0

/-- Days in `n` calendar years from `ws`. -/
def spanDays (ws : Date) (n : Nat) : Nat := (addYears ws n).toDays - ws.toDays

/-- Source: Lei 37/1981 [corpo] art. 15 n.º 3 (vigor 2026-05-19). The sum of the legal-residence periods, consecutive or
interleaved, reaches `req` years provided they fall within an interval of at most 6 / 9 / 12 years (stateless / CPLP or
EU / others). -/
def residenceMet (ps : List Period) (nat : Nationality) (req : Nat) (asOf : Date) : Bool :=
  ps.any (fun p => decide (spanDays p.start req ≤ countedDays ps p.start nat.window asOf))

/-- Source: Lei 37/1981 [corpo] art. 15 n.º 1 (vigor 2026-05-19). Legal residence: situation regularised under the
entry/stay/asylum regime; n.º 2: or a special regime of a binding treaty or agreement; n.º 5: or, for the purpose of
art. 6 n.º 4 only, a child in an institution with a cooperation agreement with the State. -/
def residesLegally (regularised treatyRegime : Bool) : Bool := regularised || treatyRegime

/-- Source: Lei 37/1981 [corpo] art. 15 n.º 5 (vigor 2026-05-19). Children and young people of foreigners taken in by an
institution with a cooperation agreement count as legally resident, for the purpose of the care route only. -/
def residesLegallyForCare (regularised treatyRegime inAgreementInstitution : Bool) : Bool :=
  residesLegally regularised treatyRegime || inAgreementInstitution

/-! ## Art. 6: naturalisation -/

/-- Facts about an applicant for naturalisation. `languageKnown`, `cultureKnown`, `historySymbolsKnown` are the three
parts of alínea c), proved by test or certificate. `presumptionRebutted` is the outcome of the n.º 14 / n.º 15 weighing. -/
structure Applicant where
  nat : Nationality
  periods : List Period
  adult : Bool
  languageKnown : Bool
  cultureKnown : Bool
  historySymbolsKnown : Bool
  rightsDutiesKnown : Bool
  adhesionDeclared : Bool
  convictedOver3y : Bool
  presumptionRebutted : Bool
  threatToSecurity : Bool
  restrictiveMeasures : Bool
  canSupportSelf : Bool
  manifestLanguageLack : Bool
  deriving Repr

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). Years of legal residence the general rule asks:
7 for Portuguese-speaking countries and EU nationals, 10 for others; none applies to the stateless (they have n.º 3). -/
def generalYears : Nationality → Option Nat
  | .cplp | .eu => some 7
  | .other => some 10
  | .stateless => none

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 c) (vigor 1900-01-01). Knowledge of language, culture, history and symbols,
with the n.º 10 presumption: a CPLP national is presumed to know the language unless the lack is manifest. -/
def reqC (a : Applicant) : Bool :=
  (a.languageKnown || (a.nat == .cplp && !a.manifestLanguageLack)) && a.cultureKnown && a.historySymbolsKnown

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 10 (vigor 1900-01-01). Wider reading of "primeira parte da alínea c)": the
presumption covers language and culture. -/
def reqC_wide (a : Applicant) : Bool :=
  (((a.languageKnown && a.cultureKnown) || (a.nat == .cplp && !a.manifestLanguageLack))) && a.historySymbolsKnown

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 d) (vigor 1900-01-01). Knowledge of fundamental rights and duties and of the
political organisation. -/
def reqD (a : Applicant) : Bool := a.rightsDutiesKnown

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 e) (vigor 1900-01-01). Solemn declaration of adhesion to the principles of
the democratic rule of law. -/
def reqE (a : Applicant) : Bool := a.adhesionDeclared

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 f) (vigor 1900-01-01). No final conviction to effective prison over 3 years
for the listed crimes; by n.º 14 a conviction is a rebuttable presumption (n.º 15: court action), so the requirement
holds when there is no such conviction or the presumption was rebutted. -/
def reqF (a : Applicant) : Bool := !a.convictedOver3y || a.presumptionRebutted

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 g) (vigor 1900-01-01). Not a danger or threat to national security or defence. -/
def reqG (a : Applicant) : Bool := !a.threatToSecurity

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 h) (vigor 1900-01-01). Not the target of UN or EU restrictive measures. -/
def reqH (a : Applicant) : Bool := !a.restrictiveMeasures

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 i) (vigor 1900-01-01). Capacity to ensure one's own subsistence. -/
def reqI (a : Applicant) : Bool := a.canSupportSelf

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Requirements c) to h) taken together (the block that
other provisions of the act refer to). -/
def reqCtoH (a : Applicant) : Bool := reqC a && reqD a && reqE a && reqF a && reqG a && reqH a

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Requirements e) to h) taken together. -/
def reqEtoH (a : Applicant) : Bool := reqE a && reqF a && reqG a && reqH a

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Requirements f) to h) taken together. -/
def reqFtoH (a : Applicant) : Bool := reqF a && reqG a && reqH a

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 (vigor 1900-01-01). The government grants nationality to an adult who, at
the request, cumulatively satisfies a) adult, b) 7 / 10 years of legal residence, c)-h) and i). -/
def generalEligible (a : Applicant) (asOf : Date) : Bool :=
  a.adult
  && (match generalYears a.nat with
      | some y => residenceMet a.periods a.nat y asOf
      | none => false)
  && reqCtoH a && reqI a

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 1 (vigor 1900-01-01). All requirements of the general rule except the
residence requirement b); the base that n.ºs 6 and 8 keep. -/
def generalExceptResidence (a : Applicant) : Bool := a.adult && reqCtoH a && reqI a

/-- A minor born in Portugal of foreign parents. `app` carries the minor's own facts for requirements e)-h). -/
structure Minor where
  app : Applicant
  parentNat : Nationality
  parentPeriods : List Period
  schoolApplicable : Bool
  enrolledAndAttending : Bool
  reachedPenalAge : Bool

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Minors born in Portugal of foreigners: a parent legally
resident for at least 5 years; enrolled and attending compulsory schooling when applicable; if of penal age, the minor
meets e)-h). -/
def minorEligible (m : Minor) (asOf : Date) : Bool :=
  residenceMet m.parentPeriods m.parentNat 5 asOf
  && (!m.schoolApplicable || m.enrolledAndAttending)
  && (!m.reachedPenalAge || reqEtoH m.app)

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Stateless persons legally resident for at least 4 years
who meet c) to h). -/
def statelessEligible (a : Applicant) (asOf : Date) : Bool :=
  a.nat == .stateless && residenceMet a.periods .stateless 4 asOf && reqCtoH a

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Minors in an institution with a cooperation agreement,
after a definitive promotion-and-protection measure, may be granted nationality (eligibility only; the grant is
discretionary and weighs the best interest of the child). -/
def careEligible (isMinor inAgreementInstitution definitiveMeasure : Bool) : Bool :=
  isMinor && inAgreementInstitution && definitiveMeasure

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 6 (vigor 1900-01-01). Dispensation of b) for those who kept an effective link,
lost Portuguese nationality and never acquired another; the other requirements remain. -/
def lostNationalityEligible (a : Applicant) (effectiveLink lostPortuguese neverAcquiredOther : Bool) : Bool :=
  effectiveLink && lostPortuguese && neverAcquiredOther && generalExceptResidence a

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 8 (vigor 1900-01-01). Dispensation of b) for descendants in the 3rd degree of
original Portuguese with at least 5 years of legal residence; the other requirements remain. -/
def descendantEligible (a : Applicant) (thirdDegreeDescendantOfOriginal : Bool) (asOf : Date) : Bool :=
  thirdDegreeDescendantOfOriginal && residenceMet a.periods a.nat 5 asOf && generalExceptResidence a

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 9 (vigor 1900-01-01). Dispensation of b) and c) for foreigners who rendered or
are called to render relevant services to the Portuguese State; a), d)-i) remain. -/
def servicesEligible (a : Applicant) (relevantServices : Bool) : Bool :=
  relevantServices && a.adult && reqD a && reqE a && reqF a && reqG a && reqH a && reqI a

/-- Routes to nationality by naturalisation. -/
inductive Route
  | general | minorBornInPT | stateless | care | lostNationality | descendant | services
  deriving DecidableEq, Repr

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 12 (vigor 1900-01-01). The procedure is free for the persons of n.ºs 2, 3 and 4
(minors born in Portugal, stateless, children in care). -/
def procedureIsFree : Route → Bool
  | .minorBornInPT | .stateless | .care => true
  | _ => false

/-- What the certificates of art. 6 n.º 11 b) are asked of. -/
structure Country where
  isBirth : Bool
  isNationality : Bool
  hadResidence : Bool
  residedAfterPenalAge : Bool

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 11 b) (vigor 1900-01-01). A certificate from the country of birth, of nationality
or of residence is required provided the applicant resided there after reaching the penal age (proviso read as applying
to all three). A Portuguese certificate (a)) is always required. -/
def certificateRequired (c : Country) : Bool :=
  (c.isBirth || c.isNationality || c.hadResidence) && c.residedAfterPenalAge

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 11 b) (vigor 1900-01-01). Alternative reading: the proviso governs only the
countries of residence; birth and nationality countries always count. -/
def certificateRequiredResidenceOnly (c : Country) : Bool :=
  c.isBirth || c.isNationality || (c.hadResidence && c.residedAfterPenalAge)

/-- The elements the Ministério Público (n.º 14) and the court (n.º 15) weigh to rebut the presumption of alínea f). -/
inductive Weighed
  | sentenceMeasure | crimeType | intentOrNegligence | timeElapsed | recidivism | integrationCircumstances
  deriving DecidableEq, Repr

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 14 (vigor 1900-01-01). The six elements to weigh when the presumption of alínea f)
is appreciated. -/
def weighedElements : List Weighed :=
  [.sentenceMeasure, .crimeType, .intentOrNegligence, .timeElapsed, .recidivism, .integrationCircumstances]

/-- Source: Lei 37/1981 [corpo] art. 6 n.º 16 (vigor 1900-01-01). The instruction is suspended from the request for
appreciation until the Ministério Público decides, or, if a court action is brought, until it ends. -/
def instructionSuspended (requestPresented mpPronounced actionInstituted actionConcluded : Bool) : Bool :=
  requestPresented && !(mpPronounced && (!actionInstituted || actionConcluded))

/-! ## Art. 1: nationality by origin -/

/-- Facts of a birth. `parentInOwnStateService` is whether the foreign parents are in the service of their own State. -/
structure Birth where
  parentPortuguese : Bool
  bornInPT : Bool
  exposedInPT : Bool
  provenBornElsewhere : Bool
  portugueseParentInStateServiceAbroad : Bool
  birthRegisteredInPT : Bool
  declaresWish : Bool
  ascendant2ndDegreeOriginal : Bool
  effectiveLink : Bool
  art6CtoH : Bool
  foreignParents : Bool
  parentAlsoBornInPT : Bool
  parentResidentAtBirth : Bool
  parentInOwnStateService : Bool
  parentLegalYearsAtBirth : Nat
  otherNationality : Bool

/-- Source: Lei 37/1981 [corpo] art. 1 n.º 2 (vigor 2026-05-19). Newborns exposed in Portugal are presumed born in Portugal
unless the contrary is proved. -/
def bornInPTEffective (b : Birth) : Bool := b.bornInPT || (b.exposedInPT && !b.provenBornElsewhere)

/-- Source: Lei 37/1981 [corpo] art. 1 n.º 1 a) (vigor 2026-05-19). Child of a Portuguese parent born in Portuguese territory. -/
def originA (b : Birth) : Bool := b.parentPortuguese && bornInPTEffective b

/-- Source: Lei 37/1981 [corpo] art. 1 n.º 1 b) (vigor 2026-05-19). Child of a Portuguese parent born abroad, the parent
being there in the service of the Portuguese State. -/
def originB (b : Birth) : Bool :=
  b.parentPortuguese && !bornInPTEffective b && b.portugueseParentInStateServiceAbroad

/-- Source: Lei 37/1981 [corpo] art. 1 n.º 1 c) (vigor 2026-05-19). Child of a Portuguese parent born abroad whose birth is
registered in Portugal or who declares the wish to be Portuguese. -/
def originC (b : Birth) : Bool :=
  b.parentPortuguese && !bornInPTEffective b && (b.birthRegisteredInPT || b.declaresWish)

/-- Source: Lei 37/1981 [corpo] art. 1 n.º 1 d) (vigor 2026-05-19). Person with an original-Portuguese ascendant in the 2nd
degree of the straight line who has not lost the nationality, who declares the wish and has an effective link; n.º 3: and
who meets requirements c)-h) of the naturalisation rule. -/
def originD (b : Birth) : Bool :=
  b.ascendant2ndDegreeOriginal && b.declaresWish && b.effectiveLink && b.art6CtoH

/-- Source: Lei 37/1981 [corpo] art. 1 n.º 1 e) (vigor 2026-05-19). Born in Portugal of foreigners, at least one parent also
born here and resident here at the birth, whatever the title. -/
def originE (b : Birth) : Bool :=
  bornInPTEffective b && b.foreignParents && b.parentAlsoBornInPT && b.parentResidentAtBirth

/-- Source: Lei 37/1981 [corpo] art. 1 n.º 1 f) (vigor 2026-05-19). Born in Portugal of foreigners not in the service of their
State, who declare the wish, a parent being legally resident for at least five years at the birth. -/
def originF (b : Birth) : Bool :=
  bornInPTEffective b && b.foreignParents && !b.parentInOwnStateService && b.declaresWish
  && decide (5 ≤ b.parentLegalYearsAtBirth)

/-- Source: Lei 37/1981 [corpo] art. 1 n.º 1 g) (vigor 2026-05-19). Born in Portugal and without another nationality. -/
def originG (b : Birth) : Bool := bornInPTEffective b && !b.otherNationality

/-- Source: Lei 37/1981 [corpo] art. 1 n.º 1 (vigor 2026-05-19). Portuguese by origin: any of alíneas a) to g). -/
def portugueseByOrigin (b : Birth) : Bool :=
  originA b || originB b || originC b || originD b || originE b || originF b || originG b

/-- Source: Lei 37/1981 [corpo] art. 1 n.º 4 (vigor 2026-05-19). Proof of legal residence for alínea f): at the declaration,
the parent's identity document and a document proving one of the valid titles or statuses. -/
def legalResidenceProved (parentIdShown titleDocShown : Bool) : Bool := parentIdShown && titleDocShown

/-! ## Art. 3: marriage and união de facto -/

/-- Source: Lei 37/1981 [corpo] art. 3 n.º 4 (vigor 2026-05-19). Acquisition by marriage or união de facto depends on none
of the situations of art. 6 n.º 1 f), g), h). -/
def noFtoH (a : Applicant) : Bool := reqFtoH a

/-- Source: Lei 37/1981 [corpo] art. 3 n.º 1 (vigor 2026-05-19). A foreigner married for more than three years to a
Portuguese national may acquire nationality by a declaration made while the marriage lasts; n.º 4: no f)-h) situation. -/
def marriageAcquisition (marriage declaration : Date) (a : Applicant) (marriageSubsists : Bool) : Bool :=
  moreThanYears marriage declaration 3 && marriageSubsists && noFtoH a

/-- Source: Lei 37/1981 [corpo] art. 3 n.º 3 (vigor 2026-05-19). A foreigner living in união de facto for more than three
years at the declaration with a Portuguese national may acquire nationality after the judicial recognition decision
has been issued; n.º 4: no f)-h) situation. -/
def unionAcquisition (unionStart declaration : Date) (a : Applicant) (recognitionIssued : Bool) : Bool :=
  moreThanYears unionStart declaration 3 && recognitionIssued && noFtoH a

/-- Source: Lei 37/1981 [corpo] art. 3 n.º 2 (vigor 2026-05-19). Nullity or annulment of the marriage does not affect the
nationality acquired by the spouse who contracted it in good faith (the text says nothing of the spouse in bad faith). -/
def keepsNationalityAfterVoidMarriage (goodFaith : Bool) : Bool := goodFaith

/-! ## Art. 9 and 10: opposition -/

/-- Facts for a ground of opposition. -/
structure OppositionFacts where
  lacksEffectiveLink : Bool
  lackRestsOnFtoH : Bool
  foreignPublicFunctionOrVoluntaryService : Bool

/-- Source: Lei 37/1981 [corpo] art. 9 n.º 2 (vigor 2026-05-19). No opposition when the marriage or união de facto is over
six years old or there are common children with Portuguese nationality, except on the parameters of art. 6 n.º 1 f)-h). -/
def oppositionExempt (start now : Date) (commonPortugueseChildren : Bool) : Bool :=
  moreThanYears start now 6 || commonPortugueseChildren

/-- Source: Lei 37/1981 [corpo] art. 9 n.º 1 (vigor 2026-05-19). Grounds of opposition to acquisition by will: a) lack of
effective link; c) public functions of a non-predominantly technical nature, or non-compulsory military service, for a
foreign State. Under n.º 2 (`exempt`) only alínea a) resting on the f)-h) parameters remains. -/
def oppositionGround (exempt : Bool) (o : OppositionFacts) : Bool :=
  if exempt then o.lacksEffectiveLink && o.lackRestsOnFtoH
  else o.lacksEffectiveLink || o.foreignPublicFunctionOrVoluntaryService

/-- Source: Lei 37/1981 [corpo] art. 10 n.º 1 (vigor 2026-05-19). The Ministério Público files the opposition within two
years counted from the date of the registration of the acquisition. -/
def oppositionInTime (registration filed : Date) : Bool :=
  decide (registration ≤ filed) && Prazos.ateFimEmJuizo (addYears registration 2) filed

/-- The two years end on 3 August 2028, in the judicial holidays: the last day is 1 September. -/
example : [⟨2028, 9, 1⟩, ⟨2028, 9, 2⟩].map (oppositionInTime ⟨2026, 8, 3⟩) = [true, false] := by
  decide +kernel

/-- Source: Lei 37/1981 [corpo] art. 10 n.º 2 (vigor 2026-05-19). Anyone who knows of the facts of the grounds must report
them to the Ministério Público. -/
def mustReportToMP (knowsFacts : Bool) : Bool := knowsFacts

/-! ## Art. 12-B: consolidation -/

/-- Event from which the 10 years of art. 12-B run: registration of birth, registration of the nationality, or issue of the
first identification document as a national. -/
inductive StartEvent
  | birthRegistration | nationalityRegistration | firstIdDocument
  deriving DecidableEq, Repr

/-- Source: Lei 37/1981 [corpo] art. 12-B n.º 2 (vigor 2026-05-19). The date the 10 years start from, according to the case. -/
def countingStart (e : StartEvent) (birthReg natReg firstId : Date) : Date :=
  match e with
  | .birthRegistration => birthReg
  | .nationalityRegistration => natReg
  | .firstIdDocument => firstId

/-- Source: Lei 37/1981 [corpo] art. 12-B n.º 1 (vigor 2026-05-19). Good-faith holding of Portuguese nationality, original
or acquired, for at least 10 years consolidates it even if the act that gave rise to it is null; n.º 3: not when the
holder obtained it fraudulently. -/
def consolidated (goodFaith fraudulent : Bool) (start asOf : Date) : Bool :=
  goodFaith && !fraudulent && decide (addYears start 10 ≤ asOf)

/-! ## Art. 12-C: biometric data -/

/-- Biometric data collected from applicants. -/
inductive Biometric
  | facialImage | fingerprints | height
  deriving DecidableEq, Repr

/-- Source: Lei 37/1981 [corpo] art. 12-C n.º 1 (vigor 2026-05-19). The data collected: facial image, fingerprints, height. -/
def collectedData : List Biometric := [.facialImage, .fingerprints, .height]

/-- Who may collect the data. -/
inductive Collector
  | irnCredentialedStaff | dgaccpCredentialedStaff | irnSelfService | artSelfServiceEspacoCidadao | other
  deriving DecidableEq, Repr

/-- Source: Lei 37/1981 [corpo] art. 12-C n.º 2 (vigor 2026-05-19). Collection by qualified staff accredited by IRN or
DGACCP, or through self-service terminals provided by IRN or by AMA in the Espaços Cidadão. -/
def collectorAllowed : Collector → Bool
  | .other => false
  | _ => true

/-- Source: Lei 37/1981 [corpo] art. 12-C n.º 4 (vigor 2026-05-19). After a refusal the data are deleted after five years
(counted from the refusal) or, if the refusal is challenged, after the final judgment that annuls it or declares it null
(`none`: challenged without such a judgment, the text gives no date). -/
def deletionDate (refusal : Date) (challenged : Bool) (annulmentFinal : Option Date) : Option Date :=
  if challenged then annulmentFinal else some (addYears refusal 5)

/-! ## Art. 14: filiation -/

/-- Source: Lei 37/1981 [corpo] art. 14 n.ºs 1-2 (vigor 2026-05-19). Filiation established in minority produces effects on
nationality; established in majority only for original nationality and after a final judicial decision. -/
def filiationEffective (establishedInMinority originalNationality finalJudicial : Bool) : Bool :=
  establishedInMinority || (originalNationality && finalJudicial)

/-- Source: Lei 37/1981 [corpo] art. 14 n.º 3 (vigor 2026-05-19). In the case of a filiation established in majority, the
attribution must be requested within three years after the judgment became final. -/
def attributionRequestInTime (finalJudgment request : Date) : Bool :=
  decide (finalJudgment ≤ request) && decide (request ≤ addYears finalJudgment 3)

/-! ## Theorems -/

/-- The residence required is never above the interval in which it may be added up. -/
theorem required_le_window (n : Nationality) (y : Nat) (h : generalYears n = some y) : y ≤ n.window := by
  cases n <;> simp [generalYears, Nationality.window] at h ⊢ <;> omega

/-- Art. 6 n.º 3: the stateless need 4 years, fewer than any national under n.º 1 b). -/
theorem stateless_shorter (n : Nationality) (y : Nat) (h : generalYears n = some y) : 4 < y := by
  cases n <;> simp [generalYears] at h <;> omega

private def d (y m dd : Nat) : Date := ⟨y, m, dd⟩

/-- An applicant who meets every requirement except that no residence is recorded. -/
private def sampleApplicant : Applicant :=
  { nat := .eu, periods := [], adult := true, languageKnown := true, cultureKnown := true,
    historySymbolsKnown := true, rightsDutiesKnown := true, adhesionDeclared := true, convictedOver3y := false,
    presumptionRebutted := false, threatToSecurity := false, restrictiveMeasures := false, canSupportSelf := true,
    manifestLanguageLack := false }

/-- Art. 15 n.º 3: seven years of legal residence spread over ten years (2010-2013 and 2019-2021) are enough for an
applicant of an "other" nationality (12-year interval) for a requirement of 7 years, but not for an EU national (9-year
interval). -/
theorem interleaved_window_matters :
    let ps := [Period.mk (d 2010 1 1) (d 2013 12 31), Period.mk (d 2019 1 1) (d 2021 12 31)]
    residenceMet ps .other 7 (d 2022 6 1) = true ∧ residenceMet ps .eu 7 (d 2022 6 1) = false := by
  decide

/-- Art. 6 n.º 10: the two readings of the presumption differ for a CPLP national who knows no Portuguese culture and is
not manifestly ignorant of the language. -/
theorem presumption_readings_differ :
    ∃ a : Applicant, reqC a = false ∧ reqC_wide a = true :=
  ⟨{ nat := .cplp, periods := [], adult := true, languageKnown := false, cultureKnown := false, historySymbolsKnown := true,
     rightsDutiesKnown := true, adhesionDeclared := true, convictedOver3y := false, presumptionRebutted := false,
     threatToSecurity := false, restrictiveMeasures := false, canSupportSelf := true, manifestLanguageLack := false },
   by decide⟩

/-- Art. 6 n.º 10: the wide reading is never stricter than the narrow one. -/
theorem reqC_imp_wide (a : Applicant) (h : reqC a = true) : reqC_wide a = true := by
  revert h
  unfold reqC reqC_wide
  cases a.languageKnown <;> cases a.cultureKnown <;> cases a.historySymbolsKnown <;> cases a.manifestLanguageLack <;>
    cases a.nat <;> simp_all

/-- Art. 6 n.º 11 b): a country of birth where the applicant never lived after the penal age needs no certificate in the
first reading but does in the second. -/
theorem certificate_readings_differ :
    ∃ c : Country, certificateRequired c = false ∧ certificateRequiredResidenceOnly c = true :=
  ⟨⟨true, false, false, false⟩, by decide⟩

/-- The first reading of art. 6 n.º 11 b) never asks for more certificates than the second. -/
theorem certificate_first_le_second (c : Country) :
    certificateRequired c = true → certificateRequiredResidenceOnly c = true := by
  cases c with | mk a b e f => cases a <;> cases b <;> cases e <;> cases f <;> simp [certificateRequired, certificateRequiredResidenceOnly]

/-- Art. 6 n.º 14: a conviction blocks requirement f) unless the presumption was rebutted. -/
theorem convicted_blocks_unless_rebutted (a : Applicant) (h : a.convictedOver3y = true) :
    reqF a = a.presumptionRebutted := by
  simp [reqF, h]

/-- Art. 6 n.ºs 6, 8, 9: each dispensation route is implied by the general route (given its own extra fact), so none is
stricter than the general rule. -/
theorem general_implies_dispensed (a : Applicant) (asOf : Date) (h : generalEligible a asOf = true) :
    generalExceptResidence a = true := by
  unfold generalEligible generalExceptResidence at *
  simp_all [Bool.and_assoc]

theorem general_implies_services (a : Applicant) (asOf : Date) (h : generalEligible a asOf = true) :
    servicesEligible a true = true := by
  unfold generalEligible reqCtoH at h
  unfold servicesEligible
  simp only [Bool.and_eq_true] at h ⊢
  simp_all

/-- Art. 6 n.º 8: the descendant route (5 years) is reached before the general one (7 years): for a CPLP or EU national
with 5 years but not 7, the general rule fails and the descendant rule can hold. -/
theorem descendant_route_earlier :
    let a : Applicant := { sampleApplicant with nat := .eu, periods := [Period.mk (d 2015 1 1) (d 2019 12 31)] }
    generalEligible a (d 2020 1 1) = false ∧ descendantEligible a true (d 2020 1 1) = true := by
  decide

/-- Art. 6 n.º 16: the suspension ends when the Ministério Público decides and no action is brought. -/
theorem suspension_ends_without_action :
    instructionSuspended true true false false = false := by decide

/-- Art. 6 n.º 16: if an action is brought, the suspension lasts until it ends. -/
theorem suspension_lasts_during_action :
    instructionSuspended true true true false = true ∧ instructionSuspended true true true true = false := by decide

/-- Art. 6 n.º 12: the free procedures are exactly those of n.ºs 2, 3, 4. -/
theorem free_only_minor_stateless_care (r : Route) :
    procedureIsFree r = true ↔ (r = .minorBornInPT ∨ r = .stateless ∨ r = .care) := by
  cases r <;> simp [procedureIsFree]

/-- Art. 1 n.º 2: an exposed newborn is presumed born in Portugal unless the contrary is proved. -/
theorem exposed_presumed_born (b : Birth) (h1 : b.exposedInPT = true) (h2 : b.provenBornElsewhere = false) :
    bornInPTEffective b = true := by
  simp [bornInPTEffective, h1, h2]

/-- Art. 1 n.º 1 g): born in Portugal with no other nationality is enough, whatever the parents. -/
theorem born_stateless_is_portuguese (b : Birth) (h1 : bornInPTEffective b = true) (h2 : b.otherNationality = false) :
    portugueseByOrigin b = true := by
  simp [portugueseByOrigin, originG, h1, h2]

/-- Art. 1 n.º 3: alínea d) is never satisfied without art. 6 c)-h). -/
theorem originD_needs_art6 (b : Birth) (h : originD b = true) : b.art6CtoH = true := by
  simp [originD] at h; exact h.2

/-- Art. 3 n.º 4: a threat to security blocks both acquisitions by marriage and by união de facto. -/
theorem threat_blocks_marriage_and_union (a : Applicant) (m u dec : Date) (s r : Bool)
    (h : a.threatToSecurity = true) :
    marriageAcquisition m dec a s = false ∧ unionAcquisition u dec a r = false := by
  simp [marriageAcquisition, unionAcquisition, noFtoH, reqFtoH, reqG, h]

/-- Art. 3 n.º 1: exactly three years of marriage is not "mais de três anos". -/
theorem three_years_exactly_not_enough (a : Applicant) :
    marriageAcquisition (d 2020 5 10) (d 2023 5 10) a true = false := by
  have h : moreThanYears (d 2020 5 10) (d 2023 5 10) 3 = false := by decide
  simp [marriageAcquisition, h]

/-- Art. 9 n.º 2: where the exemption applies, the foreign-service ground never operates. -/
theorem exempt_excludes_foreign_service (o : OppositionFacts) (h : o.lacksEffectiveLink = false) :
    oppositionGround true o = false := by
  simp [oppositionGround, h]

/-- Art. 9 n.º 2: the exemption only narrows the grounds. -/
theorem exempt_narrows (o : OppositionFacts) (h : oppositionGround true o = true) :
    oppositionGround false o = true := by
  simp [oppositionGround] at *
  simp [h.1]

/-- Art. 9 n.º 2 against art. 3 n.º 1: a marriage of three years and a day is enough to acquire but only a marriage of
more than six years excludes opposition on the ground of foreign service. -/
theorem exemption_later_than_acquisition :
    moreThanYears (d 2020 1 1) (d 2023 1 2) 3 = true ∧ oppositionExempt (d 2020 1 1) (d 2023 1 2) false = false := by
  decide

/-- Art. 10 n.º 1: the deadline day itself is in time, the day after is not. -/
theorem opposition_deadline_boundary :
    oppositionInTime (d 2020 3 15) (d 2022 3 15) = true ∧ oppositionInTime (d 2020 3 15) (d 2022 3 16) = false := by
  decide +kernel

/-- Arts. 10 and 12-B: the nominal end of the two-year opposition window, before it passes from a
day on which it cannot fall (`oppositionInTime`), always comes before the ten years of consolidation
could run out from the same registration date. -/
theorem opposition_closes_before_consolidation (r : Date) :
    addYears r 2 < addYears r 10 := by
  show (addYears r 2).key < (addYears r 10).key
  unfold addYears Date.key
  dsimp only
  split <;> split <;> dsimp only <;> omega

/-- Art. 12-B n.º 3: fraud always prevents consolidation. -/
theorem fraud_blocks_consolidation (g : Bool) (s a : Date) : consolidated g true s a = false := by
  simp [consolidated]

/-- Art. 12-B n.º 1: consolidation needs good faith. -/
theorem bad_faith_blocks_consolidation (f : Bool) (s a : Date) : consolidated false f s a = false := by
  simp [consolidated]

/-- Art. 12-B: consolidation is monotone in time: once reached it stays. -/
theorem consolidation_monotone (g f : Bool) (s a b : Date) (hab : a ≤ b) (h : consolidated g f s a = true) :
    consolidated g f s b = true := by
  simp only [consolidated, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  refine ⟨h.1, ?_⟩
  exact Nat.le_trans h.2 hab

/-- Art. 12-C n.º 4: without challenge the data are deleted exactly five years after the refusal. -/
theorem deletion_without_challenge (r : Date) (j : Option Date) :
    deletionDate r false j = some (addYears r 5) := by
  simp [deletionDate]

/-- Art. 12-C n.º 4: with a challenge that has not ended in annulment, the text gives no deletion date. -/
theorem deletion_gap_when_challenge_fails (r : Date) : deletionDate r true none = none := by
  simp [deletionDate]

/-- Art. 14: filiation established in majority produces effects only for original nationality and after a final judgment. -/
theorem majority_filiation_needs_judgment (orig fin : Bool) :
    filiationEffective false orig fin = true ↔ (orig = true ∧ fin = true) := by
  cases orig <;> cases fin <;> simp [filiationEffective]

/-- Art. 14 n.º 3: the request is in time on the third anniversary of the judgment but not a day later. -/
theorem attribution_deadline_boundary :
    attributionRequestInTime (d 2021 6 1) (d 2024 6 1) = true ∧ attributionRequestInTime (d 2021 6 1) (d 2024 6 2) = false := by
  decide

end Law.Acts.Lei_37_1981.P001
