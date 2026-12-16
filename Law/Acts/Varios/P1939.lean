import Law.Common
import Law.Prazos.Counting

/-!
# Varios, batch 1939: DL 279/1998 (bilhetes do Tesouro), DL 304/1998 (extraction solvents),
# DL 343/1998 (euro redenomination), DL 470/1999 (vigilante da natureza career), DL 26/1999 (vales sociais),
# DL 389/1999 (volunteering), DL 217/2001 (MJD organic law), DL 102/2001 (CFOJ trainers)

## Articles formalized
* DL 279/1998 [corpo] art. 4 (terms up to 18 months, issue at discount, fungibility by maturity date).
* DL 304/1998 [decreto] art. 7 (offences, coima frames, negligence halved, tentativa), art. 8-A (60/10/20/10 split).
* DL 343/1998 [corpo] art. 16 (30-day prior notice, also to bolsa / Banco de Portugal), art. 17 (simple majority,
  no judicial authorisation), art. 20 (exemptions and their exclusions, 1 January 2002 window), art. 22 (six-month
  caducidade, start from registration or from the art. 16 announcement).
* DL 470/1999 [decreto] art. 3 (admission, promotion, vertical intercommunicability), art. 4 (one-year estágio,
  index 180, definitive appointment), art. 9 (five days / 35 h, consecutive rest days, monthly Saturday–Sunday,
  one week notice of changes), art. 16 (transition table a)–r), effects from 1 September 1999, n.º 4 routes).
* DL 26/1999 [corpo] art. 1 (categories by age), art. 4 (emitters: 10 protocols + recognition), art. 5 (15 April
  list, protocol restriction, registers), art. 9 (attribution conditions).
* DL 389/1999 [corpo] art. 6 (seguro social voluntário requirements), art. 13 (convocation, 40-hour annual credit
  for alínea c)), art. 22 (one-year evaluation deadline), art. 23 (entry into force one month after publication).
* DL 217/2001 [decreto] art. 28 (120 days after the SG organic law), art. 32 (120-day deadline, interim regime).
* DL 102/2001 [decreto] art. 36 n.ºs 2–3 (placement on the trainers' scale, three years per escalão).
* Triaged: DL 304/1998 art. 8 and DL 291/2001 art. 8 (competence only).

## Modelling choices and readings
* Day periods: start day excluded (`Date.addDays`); month periods: `Law.Prazos.addMonths`.
* DL 389/1999 publication date 1999-09-30 is taken from the DB header of the act (Diário da República n.º
  229/1999, Série I-A de 1999-09-30).
* DL 304/1998 art. 7 n.º 4: "especialmente atenuada" is not computed (the RGCO rule was not read); the tentativa
  frame is the consummated frame, given as an upper envelope. Accessory sanctions (n.º 5) depend on "gravidade" and
  "culpa": a judgment `Bool`.
* DL 343/1998 art. 17: only the two listed deliberations are lowered to simple majority (votes for > votes
  against); every other deliberation keeps the majority required elsewhere (a parameter).
* DL 343/1998 art. 20 n.º 3: "até 1 de Janeiro de 2002" read inclusively. It extends only alínea a).
* DL 470/1999 art. 3 n.º 3: "classificados de Bom" read as a classification of at least Bom.
  Art. 3 n.º 6 "demais condições previstos no número antecedente" read as the course of n.º 2 plus adequate
  training (n.º 5).
* DL 470/1999 art. 16 n.º 2 needs the index values of the annex (not in the batch text): parameters.
* DL 26/1999 art. 1 n.º 2 b): "entre os sete e os 25 anos" read inclusively.
* DL 102/2001 art. 36 n.º 2: "escalão superior mais aproximado" admits two readings when the current pay equals the
  pay of an escalão: (A) that escalão, (B) the next one strictly above. `placementA`/`placementB`,
  `placement_readings_differ`.

## Notes (not findings)
* DL 343/1998 art. 22: the first paragraph has no "1 -" while the second is numbered "2 -"; DB/drafting artefact.
* DL 102/2001 art. 36 n.º 2 refers to the "escala salarial referida no número anterior", but n.º 1 is revoked in
  the DB text; the scale is kept as a parameter. The rule itself (escalão 1 or the nearest escalão above) is
  unaffected in form.
* DL 470/1999 art. 16 n.º 1: old vigilantes de 2.ª classe at escalões 1 and 4, and principais / 1.ª classe at
  escalões 1–2, have no special rule; they fall under the general rule of art. 18 DL 353-A/89 (not read), so
  `specialTransition` returns `none` for them. Within each old category the special rules are monotone
  (`specialTransition_monotone`). Guardas da natureza at escalões 6–7 land in 1.ª classe, above old vigilantes
  de 2.ª classe at escalão 5 (2.ª classe, escalão 6); whether this is an inversion depends on the old indices.
* DL 470/1999 art. 3 n.ºs 5–6: an especialista principal at escalão 1–2 can reach técnico de 1.ª classe (n.º 6)
  but not técnico principal (n.º 5) (`n6_without_n5`).
* DL 304/1998 art. 7 n.º 2: the singular maximum (3 740 €) exceeds the colectiva minimum (1 000 €); frames overlap.
* DL 389/1999 art. 13 n.º 2: the 40-hour credit caps only alínea c); a) and b) are uncapped (`ab_uncapped`).

## Findings
None.

## Left out
Labelling and purity rules of DL 304/1998 arts. 3, 4, 6 (only referenced as offences), the RGCO, the lei geral on
progression, night work and overtime pay (DL 470/1999 art. 3 n.º 4, art. 9 n.ºs 5–6), EFJ art. 81 n.º 2, art. 18
DL 353-A/89, the index-100 value, and art. 6 of DL 26/1999 (requirements for adhering institutions).
-/

namespace Law.Acts.Varios.P1939

open Law

/-! ## DL 279/1998 -/

/-- Source: DL 279/1998 [corpo] art. 4 n.º 1 (vigor 2012-12-18). Term set by IGCP, in months: at most 18. -/
def validTermMonths (m : Nat) : Bool := 0 < m && m ≤ 18

/-- Source: DL 279/1998 [corpo] art. 4 n.º 2 (vigor 2012-12-18). Issue at discount: interest is deducted from the
nominal value, so the subscription price is nominal minus interest; the nominal is repaid at maturity. -/
def subscriptionPrice (nominal interest : Cents) : Cents := nominal - interest

/-- Source: DL 279/1998 [corpo] art. 4 n.º 3 (vigor 2012-12-18). Bilhetes are fungible iff they share the
maturity date. -/
def fungible (maturity1 maturity2 : Date) : Bool := maturity1 == maturity2

/-! ## DL 304/1998 -/

/-- Offences of DL 304/1998 art. 7 n.º 1. -/
inductive SolventOffence | art3n1 | art4 | art6n1
  deriving DecidableEq, Repr

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DL 304/1998 [decreto] art. 7 n.ºs 1–4 (vigor 2011-10-05). Coima frame (min, max) in cents:
100–3 740 € singular, 1 000–44 890 € colectiva; negligence halves both limits; tentativa uses the consummated
frame (special attenuation not computed). Every listed offence has the same frame. -/
def coimaFrame (_o : SolventOffence) (p : Person) (negligent : Bool) : Cents × Cents :=
  let (lo, hi) : Int × Int := match p with
    | .singular => (10000, 374000)
    | .colectiva => (100000, 4489000)
  if negligent then (lo / 2, hi / 2) else (lo, hi)

/-- Source: DL 304/1998 [decreto] art. 7 n.º 5 (vigor 2011-10-05). Accessory sanctions a)–g) may be applied
together with the coima, according to gravity and culpa (judgment). -/
def accessoryAllowed (coimaApplied justifiedByGravityAndCulpa : Bool) : Bool :=
  coimaApplied && justifiedByGravityAndCulpa

theorem negligent_halves_exactly (o : SolventOffence) (p : Person) :
    2 * (coimaFrame o p true).1 = (coimaFrame o p false).1 ∧
    2 * (coimaFrame o p true).2 = (coimaFrame o p false).2 := by
  cases o <;> cases p <;> decide

theorem singular_colectiva_overlap (o : SolventOffence) :
    (coimaFrame o .colectiva false).1 < (coimaFrame o .singular false).2 := by
  cases o <;> decide

/-- Source: DL 304/1998 [decreto] art. 8-A a)-d) (vigor 2011-10-05). Shares of the fines (milli-percent):
State 60 %, entity that drew up the auto 10 %, instructing entity 20 %, CACMEP 10 %. -/
def fineShares : List Rate := [60000, 10000, 20000, 10000]

theorem fineShares_total : fineShares.foldl (· + ·) 0 = 100000 := by decide

/-! ## DL 343/1998 -/

/-- Source: DL 343/1998 [corpo] art. 16 n.ºs 1, 3, 4, 5 (vigor 1900-01-01). The decision to redenominate must be
communicated to the CMVM, announced in a newspaper (and, where applicable, published in the bolsa bulletin or
communicated to the Banco de Portugal) at least 30 days before the redenomination date. -/
def noticeInTime (notice redenomination : Date) : Bool :=
  decide (notice.addDays 30 ≤ redenomination)

/-- Deliberations listed in DL 343/1998 art. 17 n.º 1, or another one. -/
inductive Deliberation | capitalDenominationToEuro | standardMethodRedenomination | other
  deriving DecidableEq, Repr

/-- Source: DL 343/1998 [corpo] art. 17 n.º 1 (vigor 1900-01-01). The two listed deliberations pass by simple
majority; others follow the majority required elsewhere (parameter `otherRule`). -/
def deliberationPasses (otherRule : Nat → Nat → Bool) (d : Deliberation) (votesFor votesAgainst : Nat) : Bool :=
  match d with
  | .capitalDenominationToEuro | .standardMethodRedenomination => decide (votesAgainst < votesFor)
  | .other => otherRule votesFor votesAgainst

/-- Source: DL 343/1998 [corpo] art. 17 n.º 2 (vigor 1900-01-01). A capital reduction caused by the standard
redenomination method does not need judicial authorisation (CSC art. 95); otherwise the CSC rule applies. -/
def needsJudicialAuthorisation (fromStandardMethod cscRequires : Bool) : Bool :=
  !fromStandardMethod && cscRequires

/-- Features of an operation relevant to DL 343/1998 art. 20. -/
structure EuroOperation where
  isRedenominationOrEuroAmendment : Bool
  /-- capital reduction beyond what the standard method would cause -/
  reductionBeyondStandard : Bool
  changesNumberOfShares : Bool
  capitalIncreaseByContributions : Bool
  /-- amendment adopting the new minimum capitals, with its date -/
  newMinimumCapitalAmendment : Option Date
  deriving Repr

/-- Source: DL 343/1998 [corpo] art. 20 n.ºs 1–2 (vigor 1900-01-01). The exemptions (escritura, publications,
emoluments) apply to redenominations / euro amendments, unless there is a reduction beyond the standard method, a
change in the number of shares or a capital increase by contributions. -/
def exemptionsApply (o : EuroOperation) : Bool :=
  o.isRedenominationOrEuroAmendment &&
    !(o.reductionBeyondStandard || o.changesNumberOfShares || o.capitalIncreaseByContributions)

/-- Source: DL 343/1998 [corpo] art. 20 n.º 3 (vigor 1900-01-01). Alínea a) (no escritura) also covers amendments
adopting the new minimum capitals until 1 January 2002. -/
def escrituraExempt (o : EuroOperation) : Bool :=
  exemptionsApply o ||
    match o.newMinimumCapitalAmendment with
    | some t => decide (t ≤ ⟨2002, 1, 1⟩)
    | none => false

/-- Source: DL 343/1998 [corpo] art. 20 n.ºs 1 b)–c) (vigor 1900-01-01). Publications and emoluments exemptions
are not extended by n.º 3. -/
def publicationAndFeeExempt (o : EuroOperation) : Bool := exemptionsApply o

theorem n3_extends_only_escritura :
    ∃ o, escrituraExempt o = true ∧ publicationAndFeeExempt o = false :=
  ⟨⟨false, false, false, false, some ⟨2001, 6, 1⟩⟩, by decide, by decide⟩

/-- Source: DL 343/1998 [corpo] art. 22 (vigor 1900-01-01). Damages claims for breach of the euro / redenomination
rules lapse six months after the registration of the redenominated capital or bond loan; for securities not
subject to registration, six months after the art. 16 prior announcement. Returns the last day. -/
def claimDeadline (subjectToRegistration : Bool) (registration announcement : Date) : Date :=
  Law.Prazos.addMonths (if subjectToRegistration then registration else announcement) 6

/-- Source: DL 343/1998 [corpo] art. 22 (vigor 1900-01-01). Claim exercised in time. -/
def claimInTime (subjectToRegistration : Bool) (registration announcement exercised : Date) : Bool :=
  decide (exercised ≤ claimDeadline subjectToRegistration registration announcement)

/-! ## DL 470/1999 -/

/-- Categories of the vigilante da natureza career, in increasing order. -/
inductive Cat | segunda | primeira | principal | especialista | especialistaPrincipal
  deriving DecidableEq, Repr

def Cat.rank : Cat → Nat
  | .segunda => 0 | .primeira => 1 | .principal => 2 | .especialista => 3 | .especialistaPrincipal => 4

inductive Rating | insuficiente | regular | bom | muitoBom
  deriving DecidableEq, Repr

def Rating.atLeastBom : Rating → Bool
  | .bom | .muitoBom => true
  | _ => false

/-- Source: DL 470/1999 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Admission to the entry competition: adequate
secondary technological course (or equivalent), driving licence, and age under 30. -/
def admissible (adequateCourse drivingLicence : Bool) (age : Nat) : Bool :=
  adequateCourse && drivingLicence && decide (age < 30)

/-- Source: DL 470/1999 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Promotion by competition after at least three
years in the immediately lower category with ratings of (at least) Bom. -/
def promotable (yearsInLowerCategory : Nat) (ratings : List Rating) : Bool :=
  decide (3 ≤ yearsInLowerCategory) && ratings.all Rating.atLeastBom

/-- Source: DL 470/1999 [decreto] art. 3 n.º 5 (vigor 1900-01-01). Especialista principal at escalão 3 or higher
with a course of n.º 2 and adequate training may reach técnico principal. -/
def toTecnicoPrincipal (c : Cat) (escalao : Nat) (course training : Bool) : Bool :=
  c == .especialistaPrincipal && decide (3 ≤ escalao) && course && training

/-- Source: DL 470/1999 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Especialista principal (any), or especialista
with at least three years in the category, with the conditions of n.º 5, may reach técnico de 1.ª classe. -/
def toTecnicoPrimeira (c : Cat) (yearsInCategory : Nat) (course training : Bool) : Bool :=
  (c == .especialistaPrincipal || (c == .especialista && decide (3 ≤ yearsInCategory))) && course && training

theorem n6_without_n5 :
    toTecnicoPrimeira .especialistaPrincipal 0 true true = true ∧
    toTecnicoPrincipal .especialistaPrincipal 2 true true = false := by decide

/-- Source: DL 470/1999 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The estágio lasts one year. -/
def estagioEnd (start : Date) : Date := Law.Prazos.addMonths start 12

/-- Source: DL 470/1999 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Trainees are paid at index 180 of the general
scale; `index100` is the value of index 100 (parameter). Exact value in cents × 100. -/
def traineePayX100 (index100 : Cents) : Int := index100 * 180

/-- Source: DL 470/1999 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Approved trainees within the vacancies are
appointed definitively; the estágio time then counts for promotion and progression. -/
def appointedDefinitively (approved withinVacancies : Bool) : Bool := approved && withinVacancies

/-- Source: DL 470/1999 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Years counted in the entry category. -/
def countedServiceYears (approved withinVacancies : Bool) (estagioYears serviceYears : Nat) : Nat :=
  if appointedDefinitively approved withinVacancies then estagioYears + serviceYears else serviceYears

/-- A weekly plan: hours, number of working days and the two rest days (0 = Monday … 6 = Sunday). -/
structure WeekPlan where
  hours : Nat
  workDays : Nat
  rest1 : Nat
  rest2 : Nat
  deriving Repr

/-- Source: DL 470/1999 [decreto] art. 9 n.ºs 1–3 (vigor 1900-01-01). Five working days, 35 hours (any day may
be a working day, n.º 2), and the weekly and complementary rest days taken consecutively. -/
def weekValid (w : WeekPlan) : Bool :=
  w.hours == 35 && w.workDays == 5 && w.rest1 < 7 && w.rest2 == (w.rest1 + 1) % 7

/-- Source: DL 470/1999 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Monthly programme: every week valid, and at
least once a month the rest days coincide with Saturday and Sunday. -/
def monthValid (ws : List WeekPlan) : Bool :=
  ws.all weekValid && ws.any (fun w => w.rest1 == 5 && w.rest2 == 6)

/-- Source: DL 470/1999 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Exceptional changes to the programme must be
communicated at least one week in advance, unless that is manifestly impossible. -/
def changeNoticeOk (communicated effective : Date) (manifestlyImpossible : Bool) : Bool :=
  decide (communicated.addDays 7 ≤ effective) || manifestlyImpossible

/-- Old careers before DL 470/1999. -/
inductive OldCat | vEspecialista | vPrincipal | vPrimeira | vSegunda | guarda
  deriving DecidableEq, Repr

/-- Source: DL 470/1999 [decreto] art. 16 n.º 1 a)-r) (vigor 1900-01-01). Special transition rules: old category
and escalão to new category and escalão; `none` means the general rule of art. 18 DL 353-A/89 applies. -/
def specialTransition : OldCat → Nat → Option (Cat × Nat)
  | .vEspecialista, 5 => some (.especialistaPrincipal, 2)
  | .vPrincipal, 5 => some (.especialista, 2)
  | .vPrincipal, 4 => some (.especialista, 1)
  | .vPrincipal, 3 => some (.principal, 2)
  | .vPrimeira, 5 => some (.principal, 2)
  | .vPrimeira, 4 => some (.principal, 1)
  | .vPrimeira, 3 => some (.primeira, 2)
  | .vSegunda, 5 => some (.segunda, 6)
  | .vSegunda, 3 => some (.segunda, 4)
  | .vSegunda, 2 => some (.segunda, 3)
  | .guarda, 7 => some (.primeira, 2)
  | .guarda, 6 => some (.primeira, 1)
  | .guarda, 5 => some (.segunda, 5)
  | .guarda, 4 => some (.segunda, 4)
  | .guarda, 3 => some (.segunda, 3)
  | .guarda, 2 => some (.segunda, 2)
  | .guarda, 1 => some (.segunda, 1)
  | _, _ => none

/-- Lexicographic position (category, escalão). -/
def posKey (p : Cat × Nat) : Nat := p.1.rank * 100 + p.2

/-- Ordered pair check for the monotonicity theorem. -/
def monoPair (o : OldCat) (i j : Nat) : Bool :=
  match specialTransition o i, specialTransition o j with
  | some a, some b => decide (i ≤ j → posKey a ≤ posKey b)
  | _, _ => true

/-- Within each old category, a higher old escalão never lands lower (over the listed rules; escalões 0–9). -/
theorem specialTransition_monotone :
    [OldCat.vEspecialista, .vPrincipal, .vPrimeira, .vSegunda, .guarda].all (fun o =>
      (List.range 10).all (fun i => (List.range 10).all (fun j => monoPair o i j))) = true := by decide

/-- Source: DL 470/1999 [decreto] art. 16 n.º 2 (vigor 1900-01-01). If the salary impulse (new index − old index,
from the annex: parameters) is 10 points or less, time in the old index counts for progression. -/
def oldIndexTimeCounts (oldIndex newIndex : Nat) : Bool := decide (newIndex ≤ oldIndex + 10)

/-- Source: DL 470/1999 [decreto] art. 16 n.ºs 3, 5 (vigor 1900-01-01). Transition of n.º 1 takes effect on
1 September 1999; the n.º 4 personnel are excluded from that retroactive date (`none`: effect from the act of
transition). -/
def transitionEffect (underN4 : Bool) : Option Date :=
  if underN4 then none else some ⟨1999, 9, 1⟩

/-- Source: DL 470/1999 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Additional transition of staff performing
the functions: (a) ≥ 3 years, 9.º ano and approved course, or (b) ≥ 10 years and approved course. -/
def n4Eligible (yearsInFunctions : Nat) (nineYearsSchooling courseApproved : Bool) : Bool :=
  courseApproved && ((decide (3 ≤ yearsInFunctions) && nineYearsSchooling) || decide (10 ≤ yearsInFunctions))

/-! ## DL 26/1999 -/

inductive Vale | infancia | educacao
  deriving DecidableEq, Repr

/-- Source: DL 26/1999 [corpo] art. 1 n.ºs 2–3 (vigor 2015-01-01). Vale category by the child's age: under 7
infância; 7 to 25 educação; none above 25. -/
def valeFor (age : Nat) : Option Vale :=
  if age < 7 then some .infancia else if age ≤ 25 then some .educacao else none

/-- Source: DL 26/1999 [corpo] art. 9 n.ºs 1–3 (vigor 2015-01-01). Vales may be attributed only to workers with
children or equiparados aged at most 25 in their charge, free of charge, non-transferable, and not replacing pay. -/
def attributionLawful (childAge : Nat) (inCharge gratuitous transferred replacesPay : Bool) : Bool :=
  decide (childAge ≤ 25) && inCharge && gratuitous && !transferred && !replacesPay

/-- Art. 9 and art. 1 agree: every lawful attribution falls in exactly one category. -/
theorem attribution_has_category (a : Nat) (i g t r : Bool) (h : attributionLawful a i g t r = true) :
    (valeFor a).isSome = true := by
  simp [attributionLawful] at h
  unfold valeFor; split <;> (try split) <;> simp_all <;> omega

/-- Source: DL 26/1999 [corpo] art. 4 n.ºs 1, 3 (vigor 1900-01-01). May emit vales: protocols with at least 10
adhering institutions and DGAS recognition (which may be withdrawn on breach). -/
def mayEmit (protocols : Nat) (recognised withdrawn : Bool) : Bool :=
  decide (10 ≤ protocols) && recognised && !withdrawn

/-- Source: DL 26/1999 [corpo] art. 5 n.º 1 (vigor 2015-01-01). Annual list of adhering institutions sent to DGAS
by 15 April of year `y`. -/
def annualListInTime (y : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨y, 4, 15⟩)

/-- Source: DL 26/1999 [corpo] art. 5 n.ºs 2–4 (vigor 2015-01-01). Protocols only with entities meeting art. 6
n.º 1 a) and c) (inputs); registers of emitted / attributed vales and invoices kept. -/
def emitterCompliant (partnersMeetA partnersMeetC registerKept invoicesIssued : Bool) : Bool :=
  partnersMeetA && partnersMeetC && registerKept && invoicesIssued

/-! ## DL 389/1999 -/

/-- Source: DL 389/1999 [corpo] art. 6 a)-d) (vigor 1900-01-01). Seguro social voluntário: over 18, in a
volunteering programme, not covered by a mandatory scheme, not a pensioner. -/
def voluntaryInsuranceEligible (age : Nat) (inProgramme mandatoryCover pensioner : Bool) : Bool :=
  decide (18 < age) && inProgramme && !mandatoryCover && !pensioner

inductive Convocation | urgentMission | emergency | specialSituation
  deriving DecidableEq, Repr

/-- Source: DL 389/1999 [corpo] art. 13 n.ºs 1–2 (vigor 1900-01-01). Convocation of an employed volunteer during
working time: alíneas a) and b) on their own grounds (judgment `grounds`); alínea c) only within the 40-hour annual
credit. -/
def convocationAllowed (c : Convocation) (grounds : Bool) (usedCHoursThisYear hours : Nat) : Bool :=
  match c with
  | .urgentMission | .emergency => grounds
  | .specialSituation => grounds && decide (usedCHoursThisYear + hours ≤ 40)

theorem ab_uncapped (u h : Nat) : convocationAllowed .emergency true u h = true := rfl

/-- DL 389/1999 publication date, from the DB header of the act. -/
def dl389Publication : Date := ⟨1999, 9, 30⟩

/-- Source: DL 389/1999 [corpo] art. 23 (vigor 1900-01-01). Entry into force one month after publication. -/
def dl389EntryIntoForce : Date := Law.Prazos.addMonths dl389Publication 1

/-- Source: DL 389/1999 [corpo] art. 22 (vigor 1900-01-01). Evaluation due within one year of entry into force. -/
def dl389EvaluationDeadline : Date := Law.Prazos.addMonths dl389EntryIntoForce 12

example : dl389EntryIntoForce = ⟨1999, 10, 30⟩ := by decide
example : dl389EvaluationDeadline = ⟨2000, 10, 30⟩ := by decide

/-! ## DL 217/2001 -/

/-- Source: DL 217/2001 [decreto] art. 28 n.ºs 1–2 (vigor 1900-01-01). The transfer of the cabinets' assets to
the SG takes effect 120 days after the SG organic law enters into force (parameter). -/
def assetTransferEffective (sgLawInForce : Date) : Date := sgLawInForce.addDays 120

/-- Source: DL 217/2001 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Organic laws of the services must be approved
within 120 days after entry into force of DL 217/2001 (parameter). -/
def organicLawDeadline (inForce : Date) : Date := inForce.addDays 120

/-- Source: DL 217/2001 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Until its organic law enters into force a
service keeps its former rules. -/
def keepsFormerRules (organicLawInForce : Option Date) (today : Date) : Bool :=
  match organicLawInForce with
  | some t => decide (today < t)
  | none => true

/-! ## DL 102/2001 -/

/-- First 1-based index `i ≥ start` of `scale` satisfying `p`. -/
def firstIdx (p : Cents → Bool) : List Cents → Nat → Option Nat
  | [], _ => none
  | x :: xs, i => if p x then some i else firstIdx p xs (i + 1)

/-- Source: DL 102/2001 [decreto] art. 36 n.º 2 (vigor 2025-04-19). Reading A: escalão 1, or, if already earning
at least escalão 1, the nearest escalão paying at least the current pay. -/
def placementA (scale : List Cents) (pay : Cents) : Option Nat :=
  match scale with
  | [] => none
  | s1 :: _ => if pay < s1 then some 1 else firstIdx (fun x => decide (pay ≤ x)) scale 1

/-- Source: DL 102/2001 [decreto] art. 36 n.º 2 (vigor 2025-04-19). Reading B: "superior" strictly above the
current pay. -/
def placementB (scale : List Cents) (pay : Cents) : Option Nat :=
  match scale with
  | [] => none
  | s1 :: _ => if pay < s1 then some 1 else firstIdx (fun x => decide (pay < x)) scale 1

theorem placement_readings_differ :
    placementA [100000, 110000, 120000] 100000 = some 1 ∧
    placementB [100000, 110000, 120000] 100000 = some 2 := by decide

/-- Source: DL 102/2001 [decreto] art. 36 n.º 3 (vigor 2025-04-19). Progression after three years in the
previous escalão (oficiais de justiça: EFJ art. 81 n.º 2, input `efjOk`). -/
def mayProgress (yearsInEscalao : Nat) (oficialDeJustica efjOk : Bool) : Bool :=
  decide (3 ≤ yearsInEscalao) && (!oficialDeJustica || efjOk)

end Law.Acts.Varios.P1939
