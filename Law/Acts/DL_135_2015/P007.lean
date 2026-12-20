import Law.Common

/-!
# Decreto-Lei n.º 135/2015 (pyrotechnic articles) — batch 007

## Articles formalized
Context `decreto`: 7, 8, 9 (n.º 4, 7, 8, 10, 11), 10, 13 (n.º 1, 2, 3, 5, 11), 21 (n.º 4, 7),
27 (n.º 4, 5, 8, 9, 10), 30 (n.º 3, 6, 8), 40. Triaged: art. 38 (reference-only).

## Modelling choices and readings
* Categories F1–F4, T1–T2, P1–P2 are an enum. Art. 7 n.º 1 gives minimum consumer ages for F1, F2, F3, T1, P1;
  n.º 3 reserves F4, T2, P2 to persons with specialist knowledge; n.º 2 bars vehicle P1 articles (airbags,
  pretensioners) to the general public unless incorporated in a vehicle or a removable vehicle part. The three
  paragraphs are combined into one `mayMakeAvailable` decision. Who counts as "consumidor" / "público em geral"
  versus a person with "conhecimentos especializados" is a Bool input.
* "Durante o prazo de 10 anos após X" / "durante 10 anos a contar de X": the period ends on the same month and day
  10 years later (last day of the month if missing); a request on that day is still covered. Counting is a reading.
* Art. 10 n.º 1–2: the registration number is modelled as its three parts; validity = 4-digit body number,
  a category code from the n.º 1 b) list, a non-empty processing number. The rendered form uses " - " as in the text.
* Art. 13 n.º 2: the five pre-placement checks are a conjunction of Bool inputs; n.º 2 e) "Respeitar" (an infinitive
  after "devem assegurar que") is read as "the article respects the prohibitive or restrictive measures of the portaria".
* Art. 21 n.º 7: "nas duas semanas seguintes à notificação" = 14 days after the notification date; the body may act
  from the day after the period ends, if no objection was raised within it.
* Art. 30 n.º 6: three months from receipt of the n.º 4 information, read as same day three months later (month-end
  clamp). The period granted under art. 29 n.º 3 b) ("prazo razoável fixado", read from the DB) is an input date.
* Art. 40 n.º 1: validity ends at the earlier of the authorization's own term and 2017-07-04.

## Notes (not findings)
* Art. 30 n.º 8 says "no termo do procedimento previsto nos n.os 2 e 3", but the objection procedure is n.º 6; the rule
  (Commission decides justified / unjustified) is unaffected, so it is encoded without depending on the reference.
* Art. 30 n.º 3 cites art. 29 n.º 3 b) (withdrawal period) for the failure to take corrective measures; the period is
  an input either way.
* Art. 40 n.º 1 is spent since 2017-07-04 (theorem `transitional_authorization_spent`); it is kept because n.º 2 is not.

## Findings
* `importer_label_needs_no_importer_address`: depends on the reading. Art. 13 n.º 5 has importers
  indicate «a) O seu nome, o nome comercial registado ou a marca registada» and «b) O endereço
  postal em língua portuguesa, que deve indicar um único ponto de contacto do fabricante». Art. 9
  n.º 8 b) has the same words for the manufacturer, where they fit.
  - the address of b) is the manufacturer's: the importer never has to give an address at which the
    importer itself can be contacted;
  - the address of b) is the importer's, as the name of a) is, and a contact point of the
    manufacturer is added to it. No defect.

## Left out
Art. 9 n.º 1–3, 5, 6, 9, 12; art. 13 n.º 4, 6–10, 12; art. 21 n.º 1–3, 5, 6; art. 27 n.º 1–3, 6, 7; art. 30 n.º 1, 2,
4, 5, 7: duties of conduct, information content or competence with no decidable condition beyond what is encoded.
-/

namespace Law.Acts.DL_135_2015.P007

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; last day of the month if that day does not exist. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Same day `n` months later; last day of the month if that day does not exist. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let m0 := t.m - 1 + n
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 7 — age limits and other restrictions -/

/-- Categories of pyrotechnic articles (art. 10 n.º 1 b)). -/
inductive Category | F1 | F2 | F3 | F4 | T1 | T2 | P1 | P2
  deriving DecidableEq, Repr

/-- Source: DL 135/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Minimum consumer age per category; `none` for the
categories that n.º 1 does not list (F4, T2, P2, reserved by n.º 3). -/
def minConsumerAge : Category → Option Nat
  | .F1 => some 14
  | .F2 => some 16
  | .F3 => some 18
  | .T1 => some 18
  | .P1 => some 18
  | _ => none

/-- Source: DL 135/2015 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Categories that manufacturers, importers and
distributors may make available only to persons with specialist knowledge. -/
def specialistOnly : Category → Bool
  | .F4 | .T2 | .P2 => true
  | _ => false

/-- A prospective recipient of a pyrotechnic article. -/
structure Recipient where
  age : Nat
  /-- "pessoas com conhecimentos especializados" (art. 7 n.º 3). -/
  specialist : Bool

/-- An article offered for sale. -/
structure Article where
  cat : Category
  /-- P1 article intended for vehicles (airbags, belt pretensioners), art. 7 n.º 2. -/
  forVehicle : Bool
  /-- Incorporated in a vehicle or a removable vehicle part, art. 7 n.º 2. -/
  incorporated : Bool

/-- Source: DL 135/2015 [decreto] art. 7 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Whether the article may be made
available to the recipient: specialists may receive anything; otherwise the specialist-only categories are barred,
vehicle P1 articles are barred unless incorporated, and the n.º 1 minimum age must be met. -/
def mayMakeAvailable (a : Article) (r : Recipient) : Bool :=
  if r.specialist then true
  else if specialistOnly a.cat then false
  else if a.cat = .P1 && a.forVehicle && !a.incorporated then false
  else match minConsumerAge a.cat with
    | some n => decide (n ≤ r.age)
    | none => false

/-- Every category has either a consumer minimum age (n.º 1) or is specialist-only (n.º 3), never both. -/
theorem age_or_specialist_partition (c : Category) :
    (minConsumerAge c).isSome = !specialistOnly c := by
  cases c <;> rfl

/-- Firework age limits rise with the category (F1 < F2 < F3). -/
theorem firework_ages_increase :
    (minConsumerAge .F1).getD 0 < (minConsumerAge .F2).getD 0 ∧
    (minConsumerAge .F2).getD 0 < (minConsumerAge .F3).getD 0 := by decide

/-- A non-specialist never gets an F4, T2 or P2 article, whatever the age. -/
theorem nonspecialist_never_specialist_category (a : Article) (r : Recipient)
    (hs : r.specialist = false) (hc : specialistOnly a.cat = true) : mayMakeAvailable a r = false := by
  simp [mayMakeAvailable, hs, hc]

/-- An airbag-type P1 article that is not incorporated is barred to any adult non-specialist, while the same article
incorporated in a vehicle is available from 18. -/
theorem vehicle_P1_only_incorporated (age : Nat) (h : 18 ≤ age) :
    mayMakeAvailable ⟨.P1, true, false⟩ ⟨age, false⟩ = false ∧
    mayMakeAvailable ⟨.P1, true, true⟩ ⟨age, false⟩ = true := by
  simp [mayMakeAvailable, specialistOnly, minConsumerAge, h]

/-- Availability is monotone in age: once allowed, it stays allowed for older recipients. -/
theorem availability_monotone_age (a : Article) (s : Bool) (x y : Nat) (hxy : x ≤ y)
    (h : mayMakeAvailable a ⟨x, s⟩ = true) : mayMakeAvailable a ⟨y, s⟩ = true := by
  unfold mayMakeAvailable at *
  cases s <;> simp at *
  split at h <;> simp_all <;> omega

/-! ## Art. 8, 9 n.º 4, 10 n.º 3, 13 n.º 11, 27 n.º 5 — ten-year retention periods -/

/-- Source: DL 135/2015 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Last day on which an economic operator must still be
able to identify its supplier / customer: 10 years after the article was supplied to it / by it. -/
def identificationEnd (supplyDate : Date) : Date := addYears supplyDate 10

/-- Source: DL 135/2015 [decreto] art. 8 n.º 1 (vigor 1900-01-01). On request of the inspection authority made on
`request`, the operator must identify the operator in the supply transaction of `supplyDate`. -/
def mustIdentify (supplyDate request : Date) : Bool := decide (request ≤ identificationEnd supplyDate)

/-- Source: DL 135/2015 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Last day of the manufacturer's duty to keep the
technical documentation, the EU declaration of conformity and the EU type-examination certificate: 10 years from
placing on the market. -/
def manufacturerDocsEnd (placed : Date) : Date := addYears placed 10

/-- Source: DL 135/2015 [decreto] art. 10 n.º 3 a) (vigor 1900-01-01). Minimum end of the electronic register of
registration numbers kept by manufacturers and importers: at least 10 years after placing on the market. A register
kept until `keptUntil` complies when it is not shorter. -/
def registerRetentionOk (placed keptUntil : Date) : Bool := decide (addYears placed 10 ≤ keptUntil)

/-- Source: DL 135/2015 [decreto] art. 13 n.º 11 (vigor 1900-01-01). Last day of the importer's duty to keep a copy of
the EU declaration of conformity: 10 years from placing on the market. -/
def importerDocsEnd (placed : Date) : Date := addYears placed 10

/-- Source: DL 135/2015 [decreto] art. 27 n.º 5 (vigor 1900-01-01). Minimum end of the notified body's register entry:
at least 10 years after the date of the certificate or approval. -/
def bodyRegisterRetentionOk (certDate keptUntil : Date) : Bool := decide (addYears certDate 10 ≤ keptUntil)

/-- For the same placing date, the manufacturer's documentation duty (art. 9 n.º 4), the register minimum (art. 10
n.º 3 a)) and the importer's duty (art. 13 n.º 11) end on the same day: keeping the register exactly as long as the
documents satisfies art. 10. -/
theorem retention_periods_aligned (placed : Date) :
    manufacturerDocsEnd placed = importerDocsEnd placed ∧
    registerRetentionOk placed (manufacturerDocsEnd placed) = true := by
  simp [manufacturerDocsEnd, importerDocsEnd, registerRetentionOk]
  exact Nat.le_refl _

/-! ## Art. 9 n.º 7, 8 and art. 13 n.º 5 — labelling and contact details -/

/-- Contact details shown on the article, its packaging or an accompanying document. -/
structure ContactMarking where
  ownName : Bool
  /-- A Portuguese-language postal address that is a single contact point of the manufacturer. -/
  manufacturerContactAddress : Bool
  /-- A postal address at which the importer itself can be contacted. -/
  importerContactAddress : Bool

/-- Source: DL 135/2015 [decreto] art. 9 n.º 7, n.º 8 (vigor 1900-01-01). Manufacturer's marking duty: labelled per
art. 11 or 12, own name or registered trade name/mark, and the postal address of its single contact point. -/
def manufacturerMarkingOk (labelled : Bool) (m : ContactMarking) : Bool :=
  labelled && m.ownName && m.manufacturerContactAddress

/-- Source: DL 135/2015 [decreto] art. 13 n.º 5 (vigor 1900-01-01). Importer's marking duty, literal reading: its own
name, and a postal address "que deve indicar um único ponto de contacto do fabricante". -/
def importerMarkingOk (m : ContactMarking) : Bool :=
  m.ownName && m.manufacturerContactAddress

/-- Finding that depends on the reading: if the address of art. 13 n.º 5 b) is the manufacturer's,
an importer's marking complies without any address at which the importer can be contacted. No defect
if the address is the importer's. -/
theorem importer_label_needs_no_importer_address :
    ∃ m : ContactMarking, importerMarkingOk m = true ∧ m.importerContactAddress = false :=
  ⟨⟨true, true, false⟩, rfl, rfl⟩

/-! ## Art. 9 n.º 10, 11 and art. 13 n.º 1, 2, 3 — placing on the market and corrective action -/

/-- Source: DL 135/2015 [decreto] art. 9 n.º 10, n.º 11 (vigor 1900-01-01). A manufacturer that believes a placed
article is non-conforming must take corrective measures at once; it must also notify the competent authorities of the
Member States where it made the article available when the article presents a risk. Returns (correct, notify). -/
def manufacturerReaction (believesNonConforming presentsRisk : Bool) : Bool × Bool :=
  (believesNonConforming, believesNonConforming && presentsRisk)

/-- Pre-placement checks an importer must ensure (art. 13 n.º 2). -/
structure ImporterChecks where
  conformityAssessmentDone : Bool   -- a) procedure of art. 17
  technicalDocs : Bool              -- b)
  ceMarkingAndDocs : Bool           -- c)
  manufacturerArt9_7_8 : Bool       -- d) art. 9 n.º 7 and 8
  respectsPortariaMeasures : Bool   -- e)

/-- Source: DL 135/2015 [decreto] art. 13 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). An importer may place the article on
the market only if it conforms, all five n.º 2 checks hold, and the importer has no reason to believe it fails the
essential safety requirements of annex I. -/
def importerMayPlace (conforms : Bool) (c : ImporterChecks) (believesNonConforming : Bool) : Bool :=
  conforms && c.conformityAssessmentDone && c.technicalDocs && c.ceMarkingAndDocs &&
    c.manufacturerArt9_7_8 && c.respectsPortariaMeasures && !believesNonConforming

/-- The importer's n.º 2 d) check is exactly the manufacturer's labelling-and-marking duty: an importer cannot place an
article whose manufacturer failed art. 9 n.º 7/8. -/
theorem importer_blocked_by_manufacturer_marking (conforms b : Bool) (c : ImporterChecks)
    (h : c.manufacturerArt9_7_8 = false) : importerMayPlace conforms c b = false := by
  simp [importerMayPlace, h]

/-! ## Art. 10 — registration number -/

/-- Source: DL 135/2015 [decreto] art. 10 n.º 1 b) (vigor 1900-01-01). Abbreviated upper-case category code. -/
def Category.code : Category → String
  | .F1 => "F1" | .F2 => "F2" | .F3 => "F3" | .F4 => "F4"
  | .T1 => "T1" | .T2 => "T2" | .P1 => "P1" | .P2 => "P2"

/-- Conformity assessment module that leads to the notified body's number (art. 10 n.º 1 a) i–iii)). -/
inductive Module | B | G | H
  deriving DecidableEq, Repr

/-- Source: DL 135/2015 [decreto] art. 10 n.º 1 a) (vigor 1900-01-01). What the notified body named in the number did:
issued the EU type-examination certificate (B), the certificate of conformity (G), or approved the quality system (H). -/
def bodyRole : Module → String
  | .B => "certificado de exame UE de tipo"
  | .G => "certificado de conformidade"
  | .H => "aprovação do sistema de qualidade"

/-- The three parts of a registration number. -/
structure RegNumber where
  bodyId : String
  cat : Category
  processing : String

/-- Source: DL 135/2015 [decreto] art. 10 n.º 1, n.º 2 (vigor 1900-01-01). A registration number is valid when the
notified body number has exactly four digits and the processing number is non-empty (the category is from the list). -/
def RegNumber.valid (r : RegNumber) : Bool :=
  r.bodyId.length == 4 && r.bodyId.all Char.isDigit && !r.processing.isEmpty

/-- Source: DL 135/2015 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Rendered structure «XXXX - YY - ZZZZ...». -/
def RegNumber.render (r : RegNumber) : String :=
  r.bodyId ++ " - " ++ r.cat.code ++ " - " ++ r.processing

/-- Every category code has exactly two characters, as «YY» requires. -/
theorem category_code_two_chars (c : Category) : c.code.length = 2 := by
  cases c <;> rfl

/-! ## Art. 21 — notification of conformity assessment bodies -/

/-- Source: DL 135/2015 [decreto] art. 21 n.º 4 (vigor 1900-01-01). IPQ may notify only bodies meeting art. 24. -/
def mayNotify (meetsArt24 : Bool) : Bool := meetsArt24

/-- Source: DL 135/2015 [decreto] art. 21 n.º 7 (vigor 1900-01-01). The notified body may act on `day` only if it was
notified, no objection was raised within the two weeks after notification, and those two weeks have elapsed. -/
def mayActAsNotifiedBody (notifiedOn day : Date) (objectionWithinTwoWeeks : Bool) : Bool :=
  !objectionWithinTwoWeeks && decide (notifiedOn.addDays 14 < day)

/-- An objection within two weeks blocks activity on every day. -/
theorem objection_blocks (n d : Date) : mayActAsNotifiedBody n d true = false := by
  simp [mayActAsNotifiedBody]

/-! ## Art. 27 — functional duties of notified bodies -/

/-- Source: DL 135/2015 [decreto] art. 27 n.º 4 (vigor 1900-01-01). The register must cover articles for which the body
issued a module B or G certificate or approved a module H quality system: every module triggers a register entry. -/
def mustRegister (_m : Module) : Bool := true

/-- Source: DL 135/2015 [decreto] art. 27 n.º 8 (vigor 1900-01-01). A certificate may be issued only if the essential
requirements, harmonised standards or other technical specifications were respected. -/
def mayIssueCertificate (requirementsRespected : Bool) : Bool := requirementsRespected

/-- Outcome for an existing certificate after a later assessment (art. 27 n.º 9, 10). -/
inductive CertOutcome | keep | demandCorrection | restrictSuspendOrWithdraw
  deriving DecidableEq, Repr

/-- Source: DL 135/2015 [decreto] art. 27 n.º 9, n.º 10 (vigor 1900-01-01). If the article no longer conforms the body
demands corrective measures; if they are not taken or have no effect, it restricts, suspends or withdraws the
certificate (n.º 9 also allows suspension or withdrawal "se necessário", a judgment input). -/
def certificateOutcome (stillConforms correctiveTaken correctiveEffective necessary : Bool) : CertOutcome :=
  if stillConforms then .keep
  else if !correctiveTaken || !correctiveEffective || necessary then .restrictSuspendOrWithdraw
  else .demandCorrection

/-- A non-conforming article whose corrective measures failed always loses (part of) its certificate. -/
theorem failed_correction_sanctioned (t n : Bool) :
    certificateOutcome false t false n = .restrictSuspendOrWithdraw := by
  cases t <;> cases n <;> rfl

/-! ## Art. 30 — EU safeguard procedure -/

/-- Source: DL 135/2015 [decreto] art. 30 n.º 3 (vigor 1900-01-01). DNPSP must inform the Commission and the other
Member States of its measures when the operator has not taken adequate corrective measures by the period granted under
art. 29 n.º 3 b), evaluated on `day`. -/
def mustInformOfMeasures (granted day : Date) (correctiveTaken : Bool) : Bool :=
  !correctiveTaken && decide (granted < day)

/-- Source: DL 135/2015 [decreto] art. 30 n.º 6 (vigor 1900-01-01). A provisional measure is deemed justified once three
months have run from receipt of the n.º 4 information without objection from a Member State or the Commission. -/
def deemedJustified (received day : Date) (objectionInPeriod : Bool) : Bool :=
  !objectionInPeriod && decide (addMonths received 3 < day)

/-- Status of a national measure after the safeguard procedure (art. 30 n.º 8). -/
inductive MeasureStatus | pending | justified | revoked
  deriving DecidableEq, Repr

/-- Source: DL 135/2015 [decreto] art. 30 n.º 6, n.º 8 (vigor 1900-01-01). With no objection the measure becomes
justified after three months; with objections, the Commission's assessment decides (justified: kept; unjustified:
DNPSP revokes). -/
def measureStatus (received day : Date) (objection : Bool) (commission : Option Bool) : MeasureStatus :=
  if objection then
    match commission with
    | some true => .justified
    | some false => .revoked
    | none => .pending
  else if deemedJustified received day false then .justified else .pending

/-- Without objections the Commission's assessment is irrelevant. -/
theorem no_objection_commission_irrelevant (r d : Date) (c₁ c₂ : Option Bool) :
    measureStatus r d false c₁ = measureStatus r d false c₂ := rfl

/-! ## Art. 40 — transitional rule -/

/-- Source: DL 135/2015 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Hard end of the old PSP authorizations. -/
def oldAuthorizationCap : Date := ⟨2017, 7, 4⟩

/-- Source: DL 135/2015 [decreto] art. 40 n.º 1 (vigor 1900-01-01). A PSP authorization granted before 2013-07-04
under rules prior to DL 34/2010 is valid on `day` if it was granted before that date and `day` is not after both its
own term and 2017-07-04. -/
def oldAuthorizationValid (granted ownTerm day : Date) : Bool :=
  decide (granted < ⟨2013, 7, 4⟩) && decide (day ≤ ownTerm) && decide (day ≤ oldAuthorizationCap)

/-- Source: DL 135/2015 [decreto] art. 40 n.º 2 (vigor 1900-01-01). An article conforming to DL 34/2010 (as amended by
DL 144/2013) may still be made available if placed on the market before 2015-07-01. -/
def legacyArticleAvailable (conformsDL34_2010 : Bool) (placed : Date) : Bool :=
  conformsDL34_2010 && decide (placed < ⟨2015, 7, 1⟩)

/-- Art. 40 n.º 1 is spent: no old authorization is valid on any day after 2017-07-04, whatever its own term. -/
theorem transitional_authorization_spent (g t d : Date) (h : oldAuthorizationCap < d) :
    oldAuthorizationValid g t d = false := by
  unfold oldAuthorizationValid
  have h' : oldAuthorizationCap.key < d.key := h
  have : ¬ (d ≤ oldAuthorizationCap) := fun h2 => by
    have h2' : d.key ≤ oldAuthorizationCap.key := h2
    omega
  simp [this]

end Law.Acts.DL_135_2015.P007
