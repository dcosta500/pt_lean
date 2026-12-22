import Law.Common

/-!
# Tratado de Amizade, Cooperação e Consulta Portugal–Brasil (RAR 83/2000, anexo): arts. 7, 17, 39, 77

The DB carries two versions of each article (the Portuguese and the Brazilian spelling of the treaty); they
are identical in substance and are encoded once.

## Articles formalized
* art. 7 — visa exemption for ordinary passport holders (purposes, 90-day ceiling) and its extension
  (at most 90 more days, under each country's immigration law).
* art. 17 — recognition of political rights: three years of habitual residence, request, not deprived of
  equivalent rights in the State of nationality; suspension of the same rights in the State of nationality.
* art. 39 — recognition of higher-education degrees: authorised institution, national of either Party,
  legalised documents, post-secondary training of at least three years (n.º 2).
* art. 77 — entry into force (30 days after receipt of the second note), amendments (same rule), and
  denunciation (effects cease six months after receipt of the notification).

## Modelling choices
* Durations of stay are in days; the 90-day periods of art. 7 are inclusive ceilings ("até 90 dias",
  "período máximo de 90 dias"). Whether the extension is granted is left to domestic immigration law: a
  `Bool` input.
* Training duration (art. 39 n.º 2) is counted in months; "duração mínima de três anos" = at least 36 months.
* "Seis meses após" (art. 77 n.º 3) is computed as the same day number six months later, clamped to the last
  day of the target month. This day-counting convention is a modelling choice; the article does not give one.
* Judgement inputs ("passaporte válido", "devidamente legalizados", "habilitados", "privadas de direitos
  equivalentes") are named `Bool` inputs.

## Findings
* art. 39 n.º 2 defines the «graus e títulos académicos» «Para efeitos do disposto no artigo
  anterior». The cross-reference is wrong: art. 38 deals with the «equivalência de estudos» and
  does not use that term. The term is in n.º 1 of the same article, so the text should say "número
  anterior". The three-year minimum therefore applies to the recognition of n.º 1, and `recognised`
  is the rule. `recognisedLiteral` only shows what the wrong reference would give
  (`recognised_literal_ne_intended`: a two-year degree). Both DB versions carry the same wording.

## Notes (not findings)
* art. 39 n.º 1 (Portuguese version) reads "serão reconhecimentos" for "serão reconhecidos": spelling slip.
* art. 78 e) (Portuguese version) cites the "Acordo Cultural de 7 de Setembro de 1996", while the same list
  (d) and the Brazilian version give 1966; a slip with no effect on the revocation.
* art. 7 n.º 1 also covers the reverse direction (Portuguese entering Brazil); the rule is symmetric and
  modelled once with an `entersOtherParty` input.

## Left out
Art. 78, triaged (list of revoked bilateral instruments, nothing to compute).
-/

namespace Law.Acts.RAR_83_2000.P007

open Law

/-! ## Art. 7 — visa exemption -/

inductive Nationality | portugal | brasil
  deriving DecidableEq, Repr

inductive Purpose | cultural | business | journalistic | tourism | other
  deriving DecidableEq, Repr

/-- Source: RAR 83/2000 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Purposes covered by the visa exemption:
cultural, business, journalistic or tourist. -/
def exemptPurpose : Purpose → Bool
  | .cultural | .business | .journalistic | .tourism => true
  | .other => false

/-- Source: RAR 83/2000 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Ceiling of the visa-free stay, in days. -/
def visaFreeDays : Nat := 90

/-- Source: RAR 83/2000 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Maximum extension of the visa-free period,
in days. -/
def maxExtensionDays : Nat := 90

/-- Source: RAR 83/2000 [anexo] art. 7 n.º 1 (vigor 1900-01-01). A holder of a valid ordinary passport of
Portugal or Brazil entering the other Party's territory for an exempt purpose, for up to 90 days, needs no
visa. -/
def visaExempt (validOrdinaryPassport entersOtherParty : Bool) (p : Purpose) (days : Nat) : Bool :=
  validOrdinaryPassport && entersOtherParty && exemptPurpose p && days ≤ visaFreeDays

/-- Source: RAR 83/2000 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Maximum lawful visa-free stay: 90 days,
extended by at most 90 days (requested extension capped) when domestic immigration law grants it. -/
def maxStay (extensionGranted : Bool) (requestedExtension : Nat) : Nat :=
  visaFreeDays + (if extensionGranted then min requestedExtension maxExtensionDays else 0)

theorem maxStay_le_180 (g : Bool) (r : Nat) : maxStay g r ≤ 180 := by
  unfold maxStay visaFreeDays maxExtensionDays; cases g <;> simp <;> omega

/-- The exemption itself never covers more than 90 days: day 91 needs the n.º 2 extension or a visa. -/
theorem not_exempt_beyond_90 (v e : Bool) (p : Purpose) (d : Nat) (h : 90 < d) :
    visaExempt v e p d = false := by
  unfold visaExempt visaFreeDays
  have : decide (d ≤ 90) = false := by simp; omega
  simp [this]

/-- Other purposes (e.g. study, work) are never exempt, whatever the length of stay. -/
theorem other_purpose_not_exempt (v e : Bool) (d : Nat) : visaExempt v e .other d = false := by
  simp [visaExempt, exemptPurpose]

/-! ## Art. 17 — political rights -/

/-- Source: RAR 83/2000 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Minimum habitual residence, in years. -/
def minResidenceYears : Nat := 3

/-- Source: RAR 83/2000 [anexo] art. 17 n.º 1, n.º 2 (vigor 1900-01-01). Political rights in the State of
residence are recognised only with three years of habitual residence and a request, and not to persons
deprived of equivalent rights in the State of nationality. -/
def politicalRightsRecognised (residenceYears : Nat) (requested deprivedAtHome : Bool) : Bool :=
  decide (minResidenceYears ≤ residenceYears) && requested && !deprivedAtHome

/-- Source: RAR 83/2000 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Enjoying political rights in the State of
residence suspends their exercise in the State of nationality. -/
def canExerciseAtHome (enjoysInResidence : Bool) : Bool := !enjoysInResidence

/-- Political rights are never exercisable in both States at once. -/
theorem never_both (y : Nat) (r d : Bool) :
    !(politicalRightsRecognised y r d && canExerciseAtHome (politicalRightsRecognised y r d)) := by
  cases politicalRightsRecognised y r d <;> rfl

theorem not_recognised_under_3y (y : Nat) (r d : Bool) (h : y < 3) :
    politicalRightsRecognised y r d = false := by
  unfold politicalRightsRecognised minResidenceYears
  have : decide (3 ≤ y) = false := by simp; omega
  simp [this]

/-! ## Art. 39 — recognition of degrees -/

/-- Source: RAR 83/2000 [anexo] art. 39 n.º 2 (vigor 1900-01-01). Minimum duration of post-secondary
training for a "grau ou título académico", in months (three years). -/
def minTrainingMonths : Nat := 36

/-- Source: RAR 83/2000 [anexo] art. 39 n.º 2 (vigor 1900-01-01). A "grau ou título académico": sanctions
post-secondary training of at least three years. -/
def isAcademicDegree (postSecondary : Bool) (months : Nat) : Bool :=
  postSecondary && decide (minTrainingMonths ≤ months)

structure Degree where
  authorisedInstitution : Bool  -- "estabelecimentos para tal habilitados por uma das Partes"
  holderNationalOfAParty : Bool
  legalisedDocuments : Bool     -- "certificados por documentos devidamente legalizados"
  postSecondary : Bool
  months : Nat
  deriving Repr

/-- Source: RAR 83/2000 [anexo] art. 39 n.º 1, n.º 2 (vigor 1900-01-01). Intended reading: recognition by
the other Party requires an authorised institution, a holder national of either Party, legalised documents,
and a degree within the n.º 2 definition. -/
def recognised (g : Degree) : Bool :=
  g.authorisedInstitution && g.holderNationalOfAParty && g.legalisedDocuments &&
    isAcademicDegree g.postSecondary g.months

/-- Source: RAR 83/2000 [anexo] art. 39 n.º 1 (vigor 1900-01-01). Literal reading: n.º 2 applies only to
"o artigo anterior" (art. 38), so n.º 1 carries no minimum duration. -/
def recognisedLiteral (g : Degree) : Bool :=
  g.authorisedInstitution && g.holderNationalOfAParty && g.legalisedDocuments

/-- The intended reading is strictly narrower than the literal one. -/
theorem recognised_imp_literal (g : Degree) (h : recognised g = true) : recognisedLiteral g = true := by
  simp [recognised, recognisedLiteral] at *
  exact ⟨⟨h.1.1.1, h.1.1.2⟩, h.1.2⟩

/-- Finding: what the wrong reference of n.º 2 would change, e.g. for a two-year post-secondary
degree. The rule is `recognised`, which refuses it. -/
theorem recognised_literal_ne_intended :
    let g : Degree := ⟨true, true, true, true, 24⟩
    recognisedLiteral g = true ∧ recognised g = false := by decide

/-! ## Art. 77 — entry into force, amendment, denunciation -/

/-- Source: RAR 83/2000 [anexo] art. 77 n.º 1 (vigor 1900-01-01). Days between receipt of the second note
and entry into force. -/
def entryDelayDays : Nat := 30

/-- Source: RAR 83/2000 [anexo] art. 77 n.º 1 (vigor 1900-01-01). Entry into force: 30 days after receipt of
the second (i.e. later) of the two notes of approval. -/
def entryIntoForce (noteA noteB : Date) : Date :=
  Date.addDays (if noteA.toDays ≤ noteB.toDays then noteB else noteA) entryDelayDays

/-- Source: RAR 83/2000 [anexo] art. 77 n.º 2 (vigor 1900-01-01). Amendments (by common agreement) enter
into force under the n.º 1 rule. -/
def amendmentEntryIntoForce (agreed : Bool) (noteA noteB : Date) : Option Date :=
  if agreed then some (entryIntoForce noteA noteB) else none

/-- Same day number `k` months later, clamped to the end of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: RAR 83/2000 [anexo] art. 77 n.º 3 (vigor 1900-01-01). Months between receipt of a notification
of denunciation and the end of the Treaty's effects. -/
def denunciationMonths : Nat := 6

/-- Source: RAR 83/2000 [anexo] art. 77 n.º 3 (vigor 1900-01-01). Date on which the Treaty ceases to have
effect after a unilateral denunciation received on `receipt`. -/
def denunciationEffect (receipt : Date) : Date := addMonths receipt denunciationMonths

/-- Entry into force does not depend on which note is received first. -/
theorem entryIntoForce_symm (a b : Date) : entryIntoForce a b = entryIntoForce b a := by
  unfold entryIntoForce
  by_cases h1 : a.toDays ≤ b.toDays <;> by_cases h2 : b.toDays ≤ a.toDays <;> simp [h1, h2]
  · have : a.toDays = b.toDays := by omega
    simp [Date.addDays, this]
  · omega

example : entryIntoForce ⟨2001, 9, 1⟩ ⟨2001, 8, 1⟩ = ⟨2001, 10, 1⟩ := by decide +kernel
example : denunciationEffect ⟨2027, 8, 31⟩ = ⟨2028, 2, 29⟩ := by decide +kernel

end Law.Acts.RAR_83_2000.P007
