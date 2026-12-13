import Law.Common

/-!
# DL 131/1995 (Código do Registo Civil): intermediação, destruição de documentos, nascimento, casamento

## Articles formalized
13, 17, 78, 81-A, 96, 99, 101-A, 104, 105, 106, 109, 110, 113, 114, 144, 145, 146, 159, 166, 169, 172, 173, 174, 177.

## Modelling choices and readings
* Day counts (deadlines of "um dia", "24 horas", "20 dias" ...) are `Nat` offsets on one common day line; hours are `Nat`.
  A deadline "no prazo de N dias" is read as `done ≤ start + N`. Dates are `Law.Date` when months or years are involved;
  `addMonths` clamps the day to the length of the target month and `addYears n = addMonths (12 n)`.
* "Há mais de um ano" (art. 99) is read as strictly more than one year (`moreThanYears`); "há menos de um ano" (art. 113)
  and "há um ano ou mais" (art. 114) are complementary (`lessThanOneYear_iff_not_oneYearOrMore`).
* Where the text does not say when a period starts, the start is an input (art. 110, art. 169 n.º 1 read from the
  celebration, art. 177 n.º 2 read from the new assento). Facts left to judgment are `Bool` inputs.
* Art. 81-A: "imediatamente após" is the registration date itself; "cinco anos após" is that date plus five years.
  n.º 2 c) (early termination) is read as not applying when d) does (full satisfaction), d) being the specific case.
  n.º 3: when several registos exist, the elimination date is the latest of the dates (the "prazo mais longo").
* Art. 96: only the mandatary mentioned in n.º 1 a) may act for the progenitors, but n.º 3 limits meios a) and c) of n.º 2
  to the progenitors themselves; the regulation by portaria ("nos termos a regulamentar") is not encoded.
* Art. 104 n.º 2 c): the condition "se do assento constar apenas o nome próprio" is read as attaching only to the adding of
  apelidos, not to the particles. n.º 5: six months counted from the notification date, ending on the same day number.
* Art. 114: the 15-day reply is only counted when made in time; silence after the period makes the child hers.
* Art. 145 n.º 4 and art. 166 n.º 1: month/year periods end on the same day number; the validity of a certificate is
  read as strictly less than the period at the date of the process.
* Art. 146 n.º 2: the period for the certificate starts at the later of the despacho final and the manifestation of intent.
* Art. 159 n.º 2: the three days start at the later of the acta and the last diligência, unless n.º 3 applies.
* Art. 174: n.º 1 d) and e) overlap; both are encoded literally and the two readings of e)'s "ainda subsista" are compared.

## Findings
None.

## Left out
Art. 13 n.º 1 (presentation through any conservatória: an entitlement with no condition) beyond the immediate sending;
art. 78 n.º 3 (power of the presidente do IRN); art. 104 n.º 8 (communication to the identification service);
art. 146 n.os 3, 4 only through `mayDispatchCertificate`; art. 169 n.º 6 (reference to art. 83); art. 173 n.º 3 (power
to notify under pain of "desobediência" is encoded as a permission only); revoked numbers.
-/

namespace Law.Acts.DL_131_1995.P001

open Law

/-! ### Helpers -/

/-- Date plus `n` months, the day clamped to the length of the target month. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- Date plus `n` years. -/
def addYears (d : Date) (n : Nat) : Date := addMonths d (12 * n)

/-- `since` is strictly more than `n` years before `now`. -/
def moreThanYears (since now : Date) (n : Nat) : Bool := decide (addYears since n < now)

/-- `now` falls no earlier than `n` years after `since`. -/
def atLeastYears (since now : Date) (n : Nat) : Bool := decide (addYears since n ≤ now)

/-- `done` is within `n` days of `start`. -/
def withinDays (start done n : Nat) : Bool := decide (done ≤ start + n)

/-! ### Art. 13: intermediação com a Conservatória dos Registos Centrais -/

/-- Who reads the declarations aloud. -/
inductive Reader | conservador | oficialDeRegistos | someoneElse
  deriving DecidableEq

/-- A declaration made through an intermediary conservatória. -/
structure CentralDeclaration where
  reducedToWriting : Bool
  readAloud : Bool
  readInPresenceOfAllParticipants : Bool
  reader : Reader

/-- Source: DL 131/1995 [anexo] art. 13 n.º 2 (vigor 2007-09-29). Declarations are written, and read in the simultaneous
presence of all participants by the conservador or an oficial de registos. -/
def art13_n2_ok (d : CentralDeclaration) : Bool :=
  d.reducedToWriting && d.readAloud && d.readInPresenceOfAllParticipants &&
    (d.reader == Reader.conservador || d.reader == Reader.oficialDeRegistos)

/-- Source: DL 131/1995 [anexo] art. 13 n.º 1 (vigor 2007-09-29). The intermediary conservatória must send the papers
immediately (same day) by computer. -/
def art13_n1_sentImmediately (receivedDay sentDay : Nat) (byComputer : Bool) : Bool :=
  decide (sentDay ≤ receivedDay) && byComputer

/-- Source: DL 131/1995 [anexo] art. 13 n.º 3 (vigor 2007-09-29). The Conservatória dos Registos Centrais draws the
assento within one day of receiving the declaration. -/
def art13_n3_assentoOnTime (receivedDay assentoDay : Nat) : Bool := withinDays receivedDay assentoDay 1

/-- Source: DL 131/1995 [anexo] art. 13 n.º 4 (vigor 2007-09-29). Defective declarations: rectification requested at once
from the interested parties, with no additional charge (`charge = 0`); it may be done at any conservatória do registo civil. -/
def art13_n4_rectificationOk (requestedAtOnce : Bool) (additionalCharge : Cents) : Bool :=
  requestedAtOnce && decide (additionalCharge = 0)

/-! ### Art. 17: destruição de documentos -/

/-- Source: DL 131/1995 [anexo] art. 17 n.º 1 (vigor 2007-09-29). Every digitised document must be destroyed immediately. -/
def art17_n1_mustDestroy (digitised : Bool) : Bool := digitised

/-- Prior identification by nature and date plus annotation in the conservatória's inventory. -/
structure Formalities where
  identifiedByNatureAndDate : Bool
  annotatedInInventory : Bool

/-- Both formalities of n.º 2 done. -/
def Formalities.done (f : Formalities) : Bool := f.identifiedByNatureAndDate && f.annotatedInInventory

/-- Source: DL 131/1995 [anexo] art. 17 n.º 2 (vigor 2007-09-29). Archived documents that were not the basis of any registo
may be destroyed when more than one year old, after identification and annotation in the inventory. -/
def art17_n2_mayDestroyArchived (archivedSince now : Date) (servedAsBasisOfRegisto : Bool) (f : Formalities) : Bool :=
  moreThanYears archivedSince now 1 && !servedAsBasisOfRegisto && f.done

/-- Source: DL 131/1995 [anexo] art. 17 n.º 3 (vigor 2007-09-29). Expense vouchers may be destroyed when more than five
years old "nos termos referidos no número anterior" (read: same formalities; the "no basis of a registo" condition is not
imported). -/
def art17_n3_mayDestroyExpenseVouchers (issued now : Date) (f : Formalities) : Bool :=
  moreThanYears issued now 5 && f.done

/-- Source: DL 131/1995 [anexo] art. 17 n.º 4 (vigor 2007-09-29). Certidões of court sentences (given or reviewed and
confirmed by Portuguese courts) and of conservador decisions that served as basis of averbamentos may be destroyed
when more than one year old. -/
def art17_n4_mayDestroyCertidoes (issued now : Date) (isCertidaoOfSentenceOrDecision servedAsBasisOfAverbamento : Bool) : Bool :=
  moreThanYears issued now 1 && isCertidaoOfSentenceOrDecision && servedAsBasisOfAverbamento

/-! ### Art. 78: comunicações de decisões judiciais -/

/-- Contents of the court's communication (n.º 2). -/
structure CourtCommunication where
  hasCounterclaim : Bool
  courtJuizoSecao : Bool
  parties : Bool
  objectOfAction : Bool
  objectOfCounterclaim : Bool
  groundsOfClaim : Bool
  dispositivePartTranscribed : Bool
  decisionDate : Bool
  finalJudgmentDate : Bool
  otherElementsForAverbamento : Bool

/-- Source: DL 131/1995 [anexo] art. 78 n.º 1 (vigor 2010-10-28). The court must communicate decisions in actions on facts
subject to registo that are to be annotated, except under art. 274. -/
def art78_n1_courtMustCommunicate (concernsRegistrableFact toBeAnnotated exceptionArt274 : Bool) : Bool :=
  concernsRegistrableFact && toBeAnnotated && !exceptionArt274

/-- Source: DL 131/1995 [anexo] art. 78 n.º 2 (vigor 2010-10-28). Sent within one day after the decision becomes final and
carrying all the listed elements (the counterclaim's object only if there is one). -/
def art78_n2_communicationOk (finalDay sentDay : Nat) (c : CourtCommunication) : Bool :=
  withinDays finalDay sentDay 1 && c.courtJuizoSecao && c.parties && c.objectOfAction &&
    (!c.hasCounterclaim || c.objectOfCounterclaim) && c.groundsOfClaim && c.dispositivePartTranscribed &&
    c.decisionDate && c.finalJudgmentDate && c.otherElementsForAverbamento

/-! ### Art. 81-A: eliminação de averbamentos de insolvência -/

/-- The registered insolvency-related facts of a person. -/
structure InsolvencyRecord where
  /-- a) registration of the final judgment dismissing the insolvency petition. -/
  dismissalFinalRegistered : Option Date
  /-- b) registration of the closing decision, or confirmation of the end of the plan's supervision. -/
  closureOrSupervisionEndRegistered : Option Date
  /-- c) end dates of the periods of inabilitação / inibição (the longest counts). -/
  inabilitationEnds : List Date
  /-- n.º 2: registo of the initial despacho of the exoneração do passivo restante procedure exists. -/
  exonerationInitialOrderRegistered : Bool
  /-- Registration date of the final decision on exoneração, and whether it was granted. -/
  exonerationFinalDecision : Option (Date × Bool)
  /-- Registration of the early-termination order, and whether it was due to full satisfaction of all insolvency credits. -/
  exonerationEarlyTermination : Option (Date × Bool)
  /-- Registration of the order revoking the exoneração. -/
  exonerationRevocation : Option Date

/-- The later of two dates. -/
def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-- Latest date of a list. -/
def latestOf : List Date → Option Date
  | [] => none
  | x :: xs => some (match latestOf xs with | none => x | some y => maxDate x y)

/-- Source: DL 131/1995 [anexo] art. 81-A n.º 1 (vigor 2007-09-29). The dates at which each ground of n.º 1 a) to c) allows
the new assento: the registration itself (a), five years after it (b), five years after the longest period (c). -/
def art81A_n1_dates (r : InsolvencyRecord) : List Date :=
  (match r.dismissalFinalRegistered with | some d => [d] | none => []) ++
  (match r.closureOrSupervisionEndRegistered with | some d => [addYears d 5] | none => []) ++
  (match latestOf r.inabilitationEnds with | some d => [addYears d 5] | none => [])

/-- Source: DL 131/1995 [anexo] art. 81-A n.º 2 (vigor 2007-09-29). Only if the initial exoneração despacho is registered:
a) immediately after a final granting decision; b) five years after a final refusal; c) five years after early
termination, d) immediately if that was due to full satisfaction of all credits; e) five years after revocation. -/
def art81A_n2_dates (r : InsolvencyRecord) : List Date :=
  if r.exonerationInitialOrderRegistered then
    (match r.exonerationFinalDecision with
      | some (d, true) => [d]
      | some (d, false) => [addYears d 5]
      | none => []) ++
    (match r.exonerationEarlyTermination with
      | some (d, true) => [d]
      | some (d, false) => [addYears d 5]
      | none => []) ++
    (match r.exonerationRevocation with | some d => [addYears d 5] | none => [])
  else []

/-- Source: DL 131/1995 [anexo] art. 81-A n.º 3 (vigor 2007-09-29). With several grounds, the new assento is made only after
the longest period: the latest of all dates; `none` if no ground applies. -/
def art81A_n3_eliminationDate (r : InsolvencyRecord) : Option Date :=
  latestOf (art81A_n1_dates r ++ art81A_n2_dates r)

/-- Source: DL 131/1995 [anexo] art. 81-A n.os 1 to 3 (vigor 2007-09-29). The new assento may be drawn on `today` iff a ground
applies and `today` is not before the elimination date. -/
def art81A_mayEliminate (r : InsolvencyRecord) (today : Date) : Bool :=
  match art81A_n3_eliminationDate r with
  | some d => decide (d ≤ today)
  | none => false

theorem maxDate_ge_left (a b : Date) : a ≤ maxDate a b := by
  unfold maxDate
  split
  · assumption
  · exact Nat.le_refl _

theorem maxDate_ge_right (a b : Date) : b ≤ maxDate a b := by
  unfold maxDate
  split
  · exact Nat.le_refl _
  · rename_i h
    have h' : ¬ a.key ≤ b.key := h
    show b.key ≤ a.key
    omega

theorem latestOf_ge (l : List Date) : ∀ x, x ∈ l → ∃ m, latestOf l = some m ∧ x ≤ m := by
  induction l with
  | nil => intro x hx; simp at hx
  | cons y ys ih =>
    intro x hx
    simp only [latestOf]
    cases h : latestOf ys with
    | none =>
      have hys : ys = [] := by
        cases ys with
        | nil => rfl
        | cons z zs =>
          obtain ⟨m, hm, _⟩ := ih z (List.mem_cons_self ..)
          rw [h] at hm
          cases hm
      subst hys
      have : x = y := by simpa using hx
      subst this
      exact ⟨x, rfl, Nat.le_refl _⟩
    | some m =>
      refine ⟨maxDate y m, rfl, ?_⟩
      rcases List.mem_cons.mp hx with rfl | hx'
      · exact maxDate_ge_left _ _
      · obtain ⟨m', hm', hle⟩ := ih x hx'
        rw [h] at hm'
        cases hm'
        have h2 : m.key ≤ (maxDate y m).key := maxDate_ge_right y m
        have h3 : x.key ≤ m.key := hle
        show x.key ≤ (maxDate y m).key
        omega

/-- With several registos the new assento is never made before any single ground's date (n.º 3). -/
theorem art81A_waits_for_every_ground (r : InsolvencyRecord) (d : Date)
    (hd : d ∈ art81A_n1_dates r ++ art81A_n2_dates r) (today : Date)
    (h : art81A_mayEliminate r today = true) : d ≤ today := by
  unfold art81A_mayEliminate at h
  obtain ⟨m, hm, hle⟩ := latestOf_ge _ d hd
  unfold art81A_n3_eliminationDate at h
  rw [hm] at h
  simp only [decide_eq_true_eq] at h
  have h1 : d.key ≤ m.key := hle
  have h2 : m.key ≤ today.key := h
  show d.key ≤ today.key
  omega

/-! ### Art. 96: declaração do nascimento -/

/-- A person who declares a birth. -/
inductive Declarant
  | progenitor
  | otherLegalRepresentative
  /-- Mandated by a progenitor or legal representative; `writtenPrivateDocument` is the mandate form of n.º 1 a). -/
  | mandatary (writtenPrivateDocument : Bool)
  /-- A relative; the n.º 1 b) conditions are capacity, being the closest, and knowing of the birth. -/
  | relative (capable closest knowsOfBirth : Bool)

/-- Source: DL 131/1995 [anexo] art. 96 n.º 1 (vigor 2023-12-27). Who is a person bound to / entitled to declare a birth:
progenitors, other legal representatives, a written-mandated person, or the closest capable relative who knows of it. -/
def art96_n1_mayDeclare : Declarant → Bool
  | .progenitor => true
  | .otherLegalRepresentative => true
  | .mandatary w => w
  | .relative capable closest knows => capable && closest && knows

/-- Place and form of the declaration of a birth in Portugal. -/
inductive Means
  | electronic
  | inPerson (daysSinceBirth : Nat)
  | healthUnit (isUnitOfBirthOrTransfer declarationPossibleThere notYetDischarged : Bool)

/-- Source: DL 131/1995 [anexo] art. 96 n.os 2 and 3 (vigor 2023-12-27). Valid means for a birth in Portugal: electronic or
at the health unit (only by the progenitors, before discharge, where possible), or in person at any conservatória within
20 days of the birth. -/
def art96_n2_meansValid (isProgenitor : Bool) : Means → Bool
  | .electronic => isProgenitor
  | .inPerson days => decide (days ≤ 20)
  | .healthUnit unit possible notDischarged => isProgenitor && unit && possible && notDischarged

/-- Source: DL 131/1995 [anexo] art. 96 n.º 4 (vigor 2023-12-27). The obligation is discharged for everyone once any
obliged person has complied. -/
def art96_n4_obligationDischarged (complied : List Bool) : Bool := complied.any id

/-- A mandatary or other non-progenitor can never use the electronic or health-unit means (n.º 3). -/
theorem art96_non_progenitor_only_in_person (m : Means) (h : art96_n2_meansValid false m = true) :
    ∃ d, m = Means.inPerson d := by
  cases m <;> simp_all [art96_n2_meansValid]

/-! ### Art. 99: declarações tardias -/

/-- Who declares a late birth. -/
inductive LateDeclarant
  | parent
  | personInCharge
  | theRegistered
  | other

/-- Source: DL 131/1995 [anexo] art. 99 n.º 1 (vigor 1900-01-01). A voluntary declaration of a birth more than a year ago
is received only from a parent, the person caring for the registando, or the registando if older than 14 years. -/
def art99_n1_declarantAllowed (birth declaration : Date) : LateDeclarant → Bool
  | .parent => true
  | .personInCharge => true
  | .theRegistered => moreThanYears birth declaration 14
  | .other => false

/-- Source: DL 131/1995 [anexo] art. 99 n.º 1 (vigor 1900-01-01). The rule applies only to births more than a year old;
the parents are heard whenever possible when they are not the declarants. -/
def art99_n1_accepted (birth declaration : Date) (who : LateDeclarant) : Bool :=
  !moreThanYears birth declaration 1 || art99_n1_declarantAllowed birth declaration who

/-- Source: DL 131/1995 [anexo] art. 99 n.º 2 (vigor 1900-01-01). A birth more than 14 years old requires two witnesses. -/
def art99_n2_witnessesRequired (birth declaration : Date) : Nat :=
  if moreThanYears birth declaration 14 then 2 else 0

/-- Under n.º 1 the registando can only declare when older than 14, and then n.º 2 already requires two witnesses. -/
theorem art99_self_declaration_needs_witnesses (birth declaration : Date)
    (h : art99_n1_declarantAllowed birth declaration .theRegistered = true) :
    art99_n2_witnessesRequired birth declaration = 2 := by
  simp [art99_n1_declarantAllowed] at h
  simp [art99_n2_witnessesRequired, h]

/-! ### Art. 101-A: unidades de saúde -/

/-- Data to be entered by the health unit. -/
structure HealthUnitEntry where
  birthDateAndHour : Bool
  sexOfChild : Bool
  nameOfMother : Bool
  residenceOfMother : Bool

/-- Source: DL 131/1995 [anexo] art. 101-A n.º 1 (vigor 2007-08-07). Within 24 hours of the birth the health unit enters
the data (date and hour, sex, name and residence of the mother) in the restricted computer register. -/
def art101A_n1_entryOk (hoursSinceBirth : Nat) (e : HealthUnitEntry) : Bool :=
  decide (hoursSinceBirth ≤ 24) && e.birthDateAndHour && e.sexOfChild && e.nameOfMother && e.residenceOfMother

/-- Source: DL 131/1995 [anexo] art. 101-A n.os 2 and 3 (vigor 2007-08-07). The birth is proved by consulting the register;
if it cannot be confirmed there, the assento is not drawn (until urgently confirmed and entered). -/
def art101A_n2_assentoMayBeDrawn (confirmedInRegister : Bool) : Bool := confirmedInRegister

/-! ### Art. 104: alteração do nome -/

/-- Reasons for a name change. -/
inductive NameChange
  | filiationAdoptionOrLaterMarriage      -- a)
  | rectificationOfRegisto                -- b)
  | particlesOnly                         -- c) first part
  | addSurnames (assentoOnlyHasGivenName : Bool) -- c) second part
  | renounceMarriageSurnames              -- d) first part
  | lossOfRightToName                     -- d) final part
  | civilCodeArt1876                      -- e)
  | initiallyIntendedName (assentoDrawnPendingOnomasticConsultation : Bool) -- f)
  | givenNameAfterSexChange               -- g)
  | other

/-- Source: DL 131/1995 [anexo] art. 104 n.os 1 and 2 (vigor 2011-03-20). Authorisation of the conservador dos Registos
Centrais is needed unless the change falls under an exception of n.º 2 a) to g). -/
def art104_n1_needsAuthorization : NameChange → Bool
  | .filiationAdoptionOrLaterMarriage => false
  | .rectificationOfRegisto => false
  | .particlesOnly => false
  | .addSurnames onlyGiven => !onlyGiven
  | .renounceMarriageSurnames => false
  | .lossOfRightToName => false
  | .civilCodeArt1876 => false
  | .initiallyIntendedName pending => !pending
  | .givenNameAfterSexChange => false
  | .other => true

/-- Source: DL 131/1995 [anexo] art. 104 n.º 3 (vigor 2011-03-20). An averbamento not needing authorisation is made on the
interested party's request, which if oral must be reduced to an auto. -/
def art104_n3_requestFormOk (c : NameChange) (oral reducedToAuto : Bool) : Bool :=
  art104_n1_needsAuthorization c || !oral || reducedToAuto

/-- Source: DL 131/1995 [anexo] art. 104 n.º 4 (vigor 2011-03-20). In the case of the final part of n.º 2 d) (loss of the
right to the name) the averbamento is made ex officio. -/
def art104_n4_exOfficio : NameChange → Bool
  | .lossOfRightToName => true
  | _ => false

/-- Source: DL 131/1995 [anexo] art. 104 n.º 5 (vigor 2011-03-20). In the case of alínea f) the request must be made within
six months of the notification of the admissibility despacho. -/
def art104_n5_requestInTime (notified request : Date) : Bool := decide (request ≤ addMonths notified 6)

/-- How the ex-spouse's authorisation to keep surnames is given (n.º 6). -/
inductive ExSpouseAuthorization
  | autoBeforeConservador
  | authenticDocument
  | authenticatedPrivateDocument
  | termInCourt
  | courtAuthorization
  | none

/-- Source: DL 131/1995 [anexo] art. 104 n.º 6 (vigor 2011-03-20). A divorced spouse keeps surnames only with one of the
listed forms of authorisation. -/
def art104_n6_divorcedMayKeep : ExSpouseAuthorization → Bool
  | .none => false
  | _ => true

/-- Source: DL 131/1995 [anexo] art. 104 n.º 7 (vigor 2011-03-20). A widowed spouse who remarries keeps surnames on a
declaration before the conservador, in auto, in the marriage process. -/
def art104_n7_widowedMayKeep (declarationBeforeConservador inAuto inMarriageProcess : Bool) : Bool :=
  declarationBeforeConservador && inAuto && inMarriageProcess

/-! ### Art. 105: conceito de abandonado -/

/-- Facts about a person for the purposes of art. 105. -/
structure Foundling where
  newborn : Bool
  parentsUnknown : Bool
  foundAbandonedAnywhere : Bool
  apparentAgeYears : Nat
  demented : Bool
  parentsAbsentToUnknownPlace : Bool
  leftHelpless : Bool

/-- Source: DL 131/1995 [anexo] art. 105 (vigor 1900-01-01). Abandoned: newborns of unknown parents found abandoned, and
persons of apparent age under 14 or demented whose parents (known or not) left for an unknown place leaving them helpless. -/
def art105_abandoned (p : Foundling) : Bool :=
  (p.newborn && p.parentsUnknown && p.foundAbandonedAnywhere) ||
  ((decide (p.apparentAgeYears < 14) || p.demented) && p.parentsAbsentToUnknownPlace && p.leftHelpless)

/-! ### Art. 106: apresentação do abandonado -/

/-- Contents of the auto of occurrence (n.º 2). -/
structure AutoDeOcorrencia where
  dateHourPlace : Bool
  apparentAge : Bool
  identifyingMarks : Bool
  clothesAndObjects : Bool

/-- Source: DL 131/1995 [anexo] art. 106 n.º 1 (vigor 1900-01-01). The finder presents the abandoned person, with all
objects and clothes, to the administrative or police authority within 24 hours. -/
def art106_n1_presentedInTime (hoursSinceFound : Nat) (withAllObjectsAndClothes : Bool) : Bool :=
  decide (hoursSinceFound ≤ 24) && withAllObjectsAndClothes

/-- Source: DL 131/1995 [anexo] art. 106 n.º 2 (vigor 1900-01-01). The authority draws an auto stating date, hour and place,
apparent age, identifying marks, description of clothes and objects. -/
def art106_n2_autoComplete (a : AutoDeOcorrencia) : Bool :=
  a.dateHourPlace && a.apparentAge && a.identifyingMarks && a.clothesAndObjects

/-! ### Art. 109: viagem por mar ou por ar -/

/-- Source: DL 131/1995 [anexo] art. 109 n.º 1 (vigor 1900-01-01). For a birth on a Portuguese ship or aircraft the
authority on board draws the registo within 24 hours, adding latitude and longitude. -/
def art109_n1_registoOk (portugueseVessel : Bool) (hoursSinceBirth : Nat) (latitudeAndLongitude : Bool) : Bool :=
  !portugueseVessel || (decide (hoursSinceBirth ≤ 24) && latitudeAndLongitude)

/-- Source: DL 131/1995 [anexo] art. 109 n.º 2 (vigor 1900-01-01). With no proper book on board, the registo is made on a
loose sheet in duplicate (two copies). -/
def art109_n2_formOk (hasBookOnBoard : Bool) (looseSheet : Bool) (copies : Nat) : Bool :=
  hasBookOnBoard || (looseSheet && decide (copies = 2))

/-! ### Art. 110: remessa do duplicado -/

/-- Who has to send the duplicate to the Conservatória dos Registos Centrais. -/
inductive Sender | diplomaticOrConsularAgent | authorityOnBoard
  deriving DecidableEq

/-- Source: DL 131/1995 [anexo] art. 110 n.os 1 and 2 (vigor 1900-01-01). If the first port or landing is foreign and has a
Portuguese diplomatic or consular representation, the agent sends it (the authority first handing him a copy); otherwise
(no such representation, or first port is national) the authority that drew the registo sends it. -/
def art110_sender (firstLandingForeign hasPortugueseRepresentation : Bool) : Sender :=
  if firstLandingForeign && hasPortugueseRepresentation then .diplomaticOrConsularAgent else .authorityOnBoard

/-- Source: DL 131/1995 [anexo] art. 110 n.os 1 and 2 (vigor 1900-01-01). The sender dispatches the duplicate to the
Conservatória dos Registos Centrais within 20 days (of receiving it for the agent; from the landing for the authority;
the start is an input as the text gives none for n.º 2). -/
def art110_dispatchedInTime (startDay sentDay : Nat) : Bool := withinDays startDay sentDay 20

/-! ### Arts. 113 and 114: maternidade -/

/-- Source: DL 131/1995 [anexo] art. 113 n.º 1 (vigor 1900-01-01). Birth declared less than a year after it happened. -/
def lessThanOneYear (birth declaration : Date) : Bool := decide (declaration < addYears birth 1)

/-- Source: DL 131/1995 [anexo] art. 114 n.º 1 (vigor 1900-01-01). Birth one year or more before the declaration. -/
def oneYearOrMore (birth declaration : Date) : Bool := atLeastYears birth declaration 1

/-- Art. 113 and art. 114 split all cases: exactly one applies. -/
theorem lessThanOneYear_iff_not_oneYearOrMore (b d : Date) :
    lessThanOneYear b d = !oneYearOrMore b d := by
  simp only [lessThanOneYear, oneYearOrMore, atLeastYears]
  by_cases h : d < addYears b 1
  · have h' : d.key < (addYears b 1).key := h
    have : ¬ addYears b 1 ≤ d := fun h2 => by
      have h3 : (addYears b 1).key ≤ d.key := h2
      omega
    simp [h, this]
  · have h' : ¬ d.key < (addYears b 1).key := h
    have : addYears b 1 ≤ d := by
      show (addYears b 1).key ≤ d.key
      omega
    simp [h, this]

/-- Source: DL 131/1995 [anexo] art. 113 n.os 1 and 2 (vigor 1900-01-01). Birth under a year ago: maternity as stated is
established; unless the declarant is the mother or her husband, the content is notified to the mother personally
where possible (and annotated ex officio). -/
def art113_maternityEstablished (birth declaration : Date) : Bool := lessThanOneYear birth declaration

/-- Source: DL 131/1995 [anexo] art. 113 n.º 2 (vigor 1900-01-01). The mother is to be notified (where possible) unless the
declaration was made by her or by her husband. -/
def art113_mustNotifyMother (declaredByMotherOrHusband : Bool) : Bool := !declaredByMotherOrHusband

/-- State of the stated maternity under art. 114. -/
inductive Maternity | established | pending | withoutEffect
  deriving DecidableEq

/-- The mother's answer to the notification. -/
inductive Reply | confirms | denies

/-- Facts for art. 114. -/
structure Art114Case where
  motherIsDeclarant : Bool
  motherPresentOrRepresentedWithSpecialPowers : Bool
  proofOfMotherDeclaration : Bool   -- escritura, testamento or termo lavrado em juízo
  canBeNotified : Bool
  notified : Bool
  replyInTime : Option Reply
  daysSinceNotification : Nat

/-- Source: DL 131/1995 [anexo] art. 114 n.º 1 (vigor 1900-01-01). For a birth one year or more old, maternity is established
if the mother declares, is present or represented by an attorney with special powers, or proof of her declaration is shown. -/
def art114_n1_established (c : Art114Case) : Bool :=
  c.motherIsDeclarant || c.motherPresentOrRepresentedWithSpecialPowers || c.proofOfMotherDeclaration

/-- Source: DL 131/1995 [anexo] art. 114 n.os 2 and 3 (vigor 1900-01-01). Otherwise the stated mother is notified to confirm
within 15 days, failing which the child is deemed hers; denial or impossibility of notification voids the mention. -/
def art114_outcome (c : Art114Case) : Maternity :=
  if art114_n1_established c then .established
  else if !c.canBeNotified then .withoutEffect
  else if !c.notified then .pending
  else match c.replyInTime with
    | some .confirms => .established
    | some .denies => .withoutEffect
    | none => if c.daysSinceNotification > 15 then .established else .pending

/-- Silence is never the same as denial: no reply never yields `withoutEffect` once she could be notified. -/
theorem art114_silence_never_voids (c : Art114Case) (h : c.replyInTime = none) (hn : c.canBeNotified = true)
    (h1 : art114_n1_established c = false) : art114_outcome c ≠ .withoutEffect := by
  unfold art114_outcome
  simp [h1, hn, h]
  intro hh
  split at hh
  · cases hh
  · split at hh <;> cases hh

/-! ### Art. 144: despacho final -/

/-- How an unfavourable despacho is notified. -/
inductive Notification | personal | registeredLetter | other

/-- Source: DL 131/1995 [anexo] art. 144 n.º 1 (vigor 2007-09-29). The conservador issues the despacho within one day of the
last diligence. -/
def art144_n1_despachoOnTime (lastDiligenceDay despachoDay : Nat) : Bool := withinDays lastDiligenceDay despachoDay 1

/-- Source: DL 131/1995 [anexo] art. 144 n.º 2 (vigor 2007-09-29). The despacho identifies the nubentes, refers to the
existence or absence of impediments and appraises their capacidade matrimonial. -/
def art144_n2_contentOk (identifiesNubentes mentionsImpediments appraisesCapacity : Bool) : Bool :=
  identifiesNubentes && mentionsImpediments && appraisesCapacity

/-- Source: DL 131/1995 [anexo] art. 144 n.º 3 (vigor 2007-09-29). Irregularities in registos, certidões or certificados
(names, surnames) do not prevent authorisation unless they raise founded doubts about identity. -/
def art144_n3_irregularityPreventsAuthorization (foundedDoubtAboutIdentity : Bool) : Bool := foundedDoubtAboutIdentity

/-- Source: DL 131/1995 [anexo] art. 144 n.º 4 (vigor 2007-09-29). An unfavourable despacho is notified personally or by
registered letter. -/
def art144_n4_notificationOk : Notification → Bool
  | .personal => true
  | .registeredLetter => true
  | .other => false

/-! ### Art. 145: prazo para a celebração -/

/-- Source: DL 131/1995 [anexo] art. 145 n.º 1 (vigor 2007-09-29). After a favourable despacho the marriage is to be
celebrated within the following six months. -/
def art145_n1_celebratedInTime (despacho celebration : Date) : Bool := decide (celebration ≤ addMonths despacho 6)

/-- Source: DL 131/1995 [anexo] art. 145 n.os 2 to 4 (vigor 2007-09-29). If not celebrated in time the process may be
revalidated, only within one year of the despacho final. -/
def art145_mayRevalidate (despacho celebrationOrNone : Option Date) (revalidation : Date) : Bool :=
  match despacho with
  | none => false
  | some d =>
    (match celebrationOrNone with
      | none => true
      | some c => !art145_n1_celebratedInTime d c) && decide (revalidation ≤ addYears d 1)

/-- Source: DL 131/1995 [anexo] art. 145 n.º 3 (vigor 2007-09-29). Identification documents past their validity must be
presented again. -/
def art145_n3_mustRepresentDocuments (idDocumentExpired : Bool) : Bool := idDocumentExpired

/-- A marriage celebrated in time never needs revalidation. -/
theorem art145_celebrated_in_time_no_revalidation (d c r : Date) (h : art145_n1_celebratedInTime d c = true) :
    art145_mayRevalidate (some d) (some c) r = false := by
  simp [art145_mayRevalidate, h]

/-! ### Art. 146: certificado -/

/-- Source: DL 131/1995 [anexo] art. 146 n.os 1 and 2 (vigor 2007-09-29). Certificate for a Catholic or religious-form civil
marriage, issued within one day counted from the later of the despacho final and the nubentes' manifestation of intent. -/
def art146_n1_certificateOnTime (despachoDay manifestationDay issueDay : Nat) : Bool :=
  withinDays (max despachoDay manifestationDay) issueDay 1

/-- Source: DL 131/1995 [anexo] art. 146 n.º 5 (vigor 2007-09-29). The certificate for a civil marriage in religious form is
not issued until the conservador has ensured the nubentes know arts. 1577, 1600, 1671 and 1672 of the Código Civil. -/
def art146_n5_mayIssueReligiousFormCertificate (ensuredKnowledgeOfCivilCodeArticles : Bool) : Bool :=
  ensuredKnowledgeOfCivilCodeArticles

/-- Source: DL 131/1995 [anexo] art. 146 n.os 3 and 4 (vigor 2007-09-29). The certificate is sent ex officio (electronically
where possible) to the competent pároco or the minister of religion, after payment of the emolumentos. -/
def art146_n3_mayDispatchCertificate (emolumentsPaid : Bool) : Bool := emolumentsPaid

/-! ### Art. 159: casamento urgente -/

/-- Source: DL 131/1995 [anexo] art. 159 n.os 2 and 3 (vigor 2007-09-29). Existing preliminary process: the despacho final is
issued within three days from the later of the acta and the last diligência, or from receipt of the communication when the
process was opened in another conservatória; a late despacho needs a justification specified in it. -/
def art159_n2_despachoOnTime (actaDay lastDiligenceDay : Nat) (communicationReceivedDay : Option Nat)
    (despachoDay : Nat) (justifiedInDespacho : Bool) : Bool :=
  let start := match communicationReceivedDay with | some r => r | none => max actaDay lastDiligenceDay
  withinDays start despachoDay 3 || justifiedInDespacho

/-- Source: DL 131/1995 [anexo] art. 159 n.º 4 (vigor 2007-09-29). The process is concluded within 30 days of the acta,
unless of absolute impossibility, justified in the despacho final. -/
def art159_n4_concludedInTime (actaDay concludedDay : Nat) (absoluteImpossibilityJustifiedInDespacho : Bool) : Bool :=
  withinDays actaDay concludedDay 30 || absoluteImpossibilityJustifiedInDespacho

/-- Source: DL 131/1995 [anexo] art. 159 n.º 1 (vigor 2007-09-29). With no earlier process, the conservador organises it ex
officio from the acta, and presentation of the identification document is waived. -/
def art159_n1_identificationRequired : Bool := false

/-- Source: DL 131/1995 [anexo] art. 159 n.º 5 (vigor 2007-09-29). An urgent marriage requires the conservador's
homologation, whose despacho fixes all elements of the assento. -/
def art159_n5_homologationComplete (homologated despachoFixesAllElements : Bool) : Bool :=
  homologated && despachoFixesAllElements

/-- The two time limits can pull apart: if the communication of n.º 3 arrives after day 27 from the acta, the three days of
n.º 2 run past the 30 days of n.º 4, so the despacho on time under n.º 2 breaches n.º 4 unless impossibility is justified
(this depends on reading "processo concluído" of n.º 4 as the despacho final, and is a case, not a conflict resolution). -/
theorem art159_n3_deadline_can_exceed_n4 :
    ∃ acta received despacho,
      art159_n2_despachoOnTime acta acta (some received) despacho false = true ∧
      art159_n4_concludedInTime acta despacho false = false :=
  ⟨0, 28, 31, by decide⟩

/-! ### Art. 166: certificado do estrangeiro -/

/-- Source: DL 131/1995 [anexo] art. 166 n.º 1 (vigor 2007-09-29). A foreigner marrying in Portugal presents a certificate of
no impediment issued less than six months earlier, or within another validity fixed by the competent authority of the home country. -/
def art166_n1_certificateValid (issued processDate : Date) (otherValidityMonths : Option Nat) : Bool :=
  match otherValidityMonths with
  | some m => decide (processDate < addMonths issued m)
  | none => decide (processDate < addMonths issued 6)

/-- Source: DL 131/1995 [anexo] art. 166 n.os 2 and 3 (vigor 2007-09-29). When the certificate cannot be presented
(no diplomatic or consular representation, or other force majeure) a declaration of no impediment under the personal law
suffices; if the conservador or oficial doubts it, he must clear this by hearing two witnesses. -/
def art166_n2_declarationSuffices (cannotPresentCertificate : Bool) : Bool := cannotPresentCertificate

/-- Source: DL 131/1995 [anexo] art. 166 n.º 3 (vigor 2007-09-29). Witnesses to hear when the declaration is doubted. -/
def art166_n3_witnessesToHear (doubts : Bool) : Nat := if doubts then 2 else 0

/-! ### Art. 169: remessa do duplicado do assento paroquial -/

/-- How the duplicate is delivered (n.º 4). -/
inductive Delivery
  | registeredMail
  | handDelivered (receiptInSpecialProtocol : Bool)
  | other

/-- Documents sent with the duplicate. -/
structure Art169Package where
  hasDuplicate : Bool
  immediateCelebrationAuthorizedByOrdinary : Bool
  hasAuthenticatedCopyOfAuthorization : Bool
  art167n3or4Applies : Bool
  hasArt167n3or4Documents : Bool
  processInstitutedByDiplomatOrConsul : Bool
  hasDiplomatOrConsulCertificate : Bool

/-- Source: DL 131/1995 [anexo] art. 169 n.os 1 to 3 (vigor 2007-09-29). The pároco sends the duplicate within three days
(read from the celebration), with the copy of the ordinary's authorisation when given, the documents of art. 167
n.os 3 and 4 when they apply, and the diplomatic or consular certificate if the process was instituted by them. -/
def art169_packageOk (celebrationDay sentDay : Nat) (p : Art169Package) : Bool :=
  withinDays celebrationDay sentDay 3 && p.hasDuplicate &&
  (!p.immediateCelebrationAuthorizedByOrdinary || p.hasAuthenticatedCopyOfAuthorization) &&
  (!p.art167n3or4Applies || p.hasArt167n3or4Documents) &&
  (!p.processInstitutedByDiplomatOrConsul || p.hasDiplomatOrConsulCertificate)

/-- Source: DL 131/1995 [anexo] art. 169 n.º 4 (vigor 2007-09-29). Sent by registered mail, or handed in directly with a
receipt in the special protocol. -/
def art169_n4_deliveryOk : Delivery → Bool
  | .registeredMail => true
  | .handDelivered receipt => receipt
  | .other => false

/-- Source: DL 131/1995 [anexo] art. 169 n.os 5 and 7 (vigor 2007-09-29). If the duplicate is lost the pároco sends a
certidão of the full assento as soon as he knows, and communications go electronically where possible. -/
def art169_n5_mustSendCertidao (duplicateLost : Bool) : Bool := duplicateLost

/-! ### Art. 172: prazo para a transcrição -/

/-- What starts the one-day period of art. 172 n.º 2. -/
inductive TranscriptionStart
  | completedOrClarifiedDocumentReceived (day : Nat)   -- art. 174 n.º 3 cases
  | noPriorProcessDespachoFinal (day : Nat)            -- art. 173
  | duplicateOrCertidaoReceived (day : Nat)            -- remaining cases

/-- Source: DL 131/1995 [anexo] art. 172 n.º 2 (vigor 2007-09-29). Start of the period. -/
def art172_n2_startDay : TranscriptionStart → Nat
  | .completedOrClarifiedDocumentReceived d => d
  | .noPriorProcessDespachoFinal d => d
  | .duplicateOrCertidaoReceived d => d

/-- Source: DL 131/1995 [anexo] art. 172 n.º 1 (vigor 2007-09-29). The conservador transcribes within one day and notifies
the pároco (electronically if possible) by the end of the day after the transcription. -/
def art172_n1_ok (s : TranscriptionStart) (transcriptionDay notifiedParishDay : Nat) : Bool :=
  withinDays (art172_n2_startDay s) transcriptionDay 1 && decide (notifiedParishDay ≤ transcriptionDay + 1)

/-- Source: DL 131/1995 [anexo] art. 172 n.º 3 (vigor 2007-09-29). If the pároco never sends the duplicate, transcription may
be made at any time on the request of an interested person or the Ministério Público. -/
def art172_n3_mayTranscribeLate (duplicateSent : Bool) (requestedByInterestedOrMP : Bool) : Bool :=
  !duplicateSent && requestedByInterestedOrMP

/-! ### Art. 173: transcrição sem processo preliminar -/

/-- Source: DL 131/1995 [anexo] art. 173 n.º 1 (vigor 2007-09-29). With no earlier process, transcription follows only after
the process is organised under arts. 134 ff, the duplicate or certidão replacing the nubentes' declaration. -/
def art173_n1_mayTranscribe (hadPriorProcess processOrganised : Bool) : Bool := hadPriorProcess || processOrganised

/-- Source: DL 131/1995 [anexo] art. 173 n.os 3 and 4 (vigor 2007-09-29). The conservador may summon the spouses (personally or
by registered letter, under pain of disobedience); they may be heard at the conservatória of their residence or another of
their choice. -/
def art173_n3_summonsOk (n : Notification) : Bool := art144_n4_notificationOk n

/-- Source: DL 131/1995 [anexo] art. 173 n.º 6 (vigor 2007-09-29). Unless exempt, the spouses are warned to pay within 10
days, failing which coercive collection follows. -/
def art173_n6_coerciveCollection (exempt : Bool) (warningDay today : Nat) (paid : Bool) : Bool :=
  !exempt && !paid && decide (today > warningDay + 10)

/-- Source: DL 131/1995 [anexo] art. 173 n.º 5 (vigor 2007-09-29). A pending preliminary process on receipt of the duplicate
follows art. 159 n.os 2 and 3 (despacho within three days). -/
def art173_n5_despachoOnTime (actaDay lastDiligenceDay : Nat) (communicationReceivedDay : Option Nat)
    (despachoDay : Nat) (justified : Bool) : Bool :=
  art159_n2_despachoOnTime actaDay lastDiligenceDay communicationReceivedDay despachoDay justified

/-! ### Art. 174: recusa da transcrição -/

/-- An impediment that existed at the celebration, and whether it still exists. -/
structure ImpedimentStatus where
  existedAtCelebration : Bool
  stillSubsists : Bool

/-- Both conditions. -/
def ImpedimentStatus.holds (i : ImpedimentStatus) : Bool := i.existedAtCelebration && i.stillSubsists

/-- Facts for refusing the transcription of a Catholic marriage. -/
structure Art174Case where
  lacksArt167Indications : Bool
  lacksDueSignatures : Bool
  foundedDoubtsAboutIdentity : Bool
  dirimentImpedimentAtCelebration : Bool
  celebratedWithoutProcess : Bool
  ageImpediment : ImpedimentStatus
  acompanhamentoImpedimentByRuling : ImpedimentStatus
  priorUndissolvedCivilMarriage : ImpedimentStatus

/-- Source: DL 131/1995 [anexo] art. 174 n.º 1 e) (vigor 2019-02-10). For a marriage celebrated without prior process: age,
acompanhamento (when the ruling so decides) or earlier undissolved civil marriage, existing at celebration and still subsisting. -/
def art174_n1e (c : Art174Case) : Bool :=
  c.celebratedWithoutProcess &&
    (c.ageImpediment.holds || c.acompanhamentoImpedimentByRuling.holds || c.priorUndissolvedCivilMarriage.holds)

/-- Source: DL 131/1995 [anexo] art. 174 n.º 1 (vigor 2019-02-10). Refusal is mandatory in cases b) to e): missing
indications or signatures; founded doubts on identity; a dirimente impediment opposable at the celebration; and e). -/
def art174_n1_mustRefuse (c : Art174Case) : Bool :=
  c.lacksArt167Indications || c.lacksDueSignatures || c.foundedDoubtsAboutIdentity ||
  c.dirimentImpedimentAtCelebration || art174_n1e c

/-- Source: DL 131/1995 [anexo] art. 174 n.º 2 (vigor 2019-02-10). In cases b) and c) the duplicate or certidão goes back to
the pároco, where possible electronically, to be completed or clarified so that transcription happens, where possible,
within seven days after the celebration. -/
def art174_n2_sendBackToParish (c : Art174Case) : Bool :=
  c.lacksArt167Indications || c.lacksDueSignatures || c.foundedDoubtsAboutIdentity

/-- Source: DL 131/1995 [anexo] art. 174 n.º 2 (vigor 2019-02-10). Target for transcription after the celebration. -/
def art174_n2_targetDays : Nat := 7

/-- Source: DL 131/1995 [anexo] art. 174 n.os 4 and 5 (vigor 2019-02-10). Death of one or both spouses does not prevent
transcription (so the reason for refusal never includes death); a refusal is notified personally or by registered letter. -/
def art174_n4_deathBlocks (_oneOrBothSpousesDied : Bool) : Bool := false

/-- Source: DL 131/1995 [anexo] art. 174 n.º 5 (vigor 2019-02-10). Notification of the refusal. -/
def art174_n5_notificationOk (n : Notification) : Bool := art144_n4_notificationOk n

/-- Death never changes the refusal decision (n.º 4). -/
theorem art174_death_irrelevant (c : Art174Case) (b : Bool) :
    art174_n1_mustRefuse c || art174_n4_deathBlocks b = art174_n1_mustRefuse c := by
  simp [art174_n4_deathBlocks]

/-- Read literally, alínea d) refuses on any dirimente impediment existing at the celebration, even one that has ceased
(a marriage without process where the spouses were under age at the time but are adults now), whereas alínea e) requires
that the impediment "ainda subsista". The two readings of the case differ: with d) read to include ceased
impediments the transcription is refused; with d) read as limited to subsisting ones it is not. -/
theorem art174_ceased_age_impediment_readings :
    let c : Art174Case :=
      { lacksArt167Indications := false, lacksDueSignatures := false, foundedDoubtsAboutIdentity := false
        dirimentImpedimentAtCelebration := true, celebratedWithoutProcess := true
        ageImpediment := ⟨true, false⟩, acompanhamentoImpedimentByRuling := ⟨false, false⟩
        priorUndissolvedCivilMarriage := ⟨false, false⟩ }
    art174_n1_mustRefuse c = true ∧ art174_n1e c = false := by
  decide

/-! ### Art. 177: sanação e convalidação -/

/-- Source: DL 131/1995 [anexo] art. 177 n.º 1 (vigor 2007-09-29). The sanação in radice of a null but transcribed Catholic
marriage is annotated on communication of the pároco, made in the spouses' interest and with the consent of the ordinary of
the place of celebration. -/
def art177_n1_mayAnnotateSanacao (communicatedByParish inInterestOfSpouses ordinaryConsent : Bool) : Bool :=
  communicatedByParish && inInterestOfSpouses && ordinaryConsent

/-- Source: DL 131/1995 [anexo] art. 177 n.º 2 (vigor 2007-09-29). Simple convalidation by renewed consent of both spouses in
canonical form: the pároco draws a new assento and sends a duplicate to any conservatória within five days (read from the
new assento). -/
def art177_n2_convalidationOk (renewedByBothSpousesCanonicalForm : Bool) (newAssentoDay sentDay : Nat) : Bool :=
  renewedByBothSpousesCanonicalForm && withinDays newAssentoDay sentDay 5

/-- Source: DL 131/1995 [anexo] art. 177 n.os 3 and 4 (vigor 2007-09-29). Once the new assento is transcribed the convalidated
one is cancelled, without prejudice to third parties' rights; communications are electronic where possible. -/
def art177_n3_cancelConvalidatedAssento (newAssentoTranscribed : Bool) : Bool := newAssentoTranscribed

end Law.Acts.DL_131_1995.P001
