import Law.Common
import Law.Prazos.Counting

/-!
# Lei 9/2009 (professional qualifications): experience-based activities and minimum training conditions

## Articles formalized
Decree: 15, 16 (activities of lists II and III of annex I by professional experience), 17 (automatic recognition),
19 (acquired rights), 21 (basic medical training), 24 (acquired rights of specialist doctors), 25 (general medicine),
28 (general-care nurse), 30 (acquired rights of nurses), 31 (dentist), 32 (specialist dentist), 34 (acquired rights of
dentists), 35 (veterinary), 36 (acquired rights of veterinarians), 37 (midwife), 38 (recognition of midwife titles).

## Modelling choices and readings
* Durations are in whole years or whole months; hours are whole hours; dates are `Law.Date`.
* "Pelo menos, três anos consecutivos no decurso dos últimos cinco" (arts. 19, 24, 30, 34, and the
  same with other numbers in arts. 19 n.º 6, 24 n.º 5 and 36) is `Practice.consecutiveWithin`, on
  the dates of one uninterrupted period of practice and of the certificate.
* Art. 17 n.º 6: a new pharmacy is one open for less than three years; "a contar da data de entrada
  em vigor" has three readings (`LeituraFarmacia`). The exception exists only for pharmacies without
  territorial restrictions, an input of `mustRecognisePharmacist`.
* Art. 17 n.ºs 4 and 5: arts. 27, 19 and 40 are other ways to be recognised, not conditions.
* Facts that depend on a foreign authority or on judgment (a certificate exists, the programme of annex II is
  covered, "equivalência", "a título principal") are `Bool` inputs. Dates and points of annex II or annex III that the
  decree text refers to but that are not in these articles (reference dates per Member State, entry into force of the
  law for art. 17 n.º 6 and 7) are parameters.
* Art. 15 and 16 n.º 2 (via art. 14 n.º 2): the exercise of the activity must not have ceased more than 10 years before
  the complete file is presented. It applies to the alíneas named in n.º 2 only (15: a and d; 16: a and c).
  Art. 16 "formação prévia" has no length: any positive number of months of training counts.
* Art. 25 n.º 2: the two alíneas split on the issue date of the title around 1 January 2006; the
  readings of that day are `Leitura25` (see findings).
* Art. 25 n.º 3: the practical training of the cycle of art. 21 is credited, up to one year, to the three years of
  art. 25 n.º 2 b) only when the specific training was two years long on 1 January 2001.
* Art. 28 n.º 3: "um terço" and "metade" are fractions of the 4600 hours (the "duração mínima").
* Art. 34 n.º 4 and 8: "entre" two dates is read as inclusive of both.
* Art. 38 n.º 1 a): "pelo menos um terço da duração mínima de formação clínica" is read as one third of the 4600 hours.

## Findings
* `Art38.n2_literal_not_the_practice_year` : art. 38 n.º 2 says the certificate of satisfactory practice is the one
  "referido nas alíneas b) e d) do número anterior", but the year of practice is in alínea c), alínea d) is revoked and
  alínea b) has no practice period. The reference does not correspond to alínea c), and the text of
  art. 38 does not say why. Alínea c) itself says the practice is "certificada nos termos do número
  seguinte", so the certificate is the one of alínea c), and a title under c) does require it. The
  `.literal` reading of the module applies the two letters as written and leaves out those words of
  alínea c); it is there for comparison only.
* `Art25.gap_on_2006_01_01`: depends on the reading. Art. 25 n.º 2 a) is for the titles issued
  «antes de 1 de Janeiro de 2006» (two years) and b) for those «emitidos após a data referida na
  alínea anterior» (three years).
  - «após» is strictly after: a title issued exactly on 1 January 2006 has no minimum duration;
  - the two alíneas divide all the titles, and that day is the first one of b). No gap.

## Left out
Lists of competences (art. 21 n.º 4, 28 n.º 5 and 8 to 9, 31 n.º 4 and 5, 35 n.º 4, 37 n.º 5), the programmes of
annex II, partial exemption of art. 28 n.º 4 (a judgment), and the cross-references of art. 17 n.º 3.
-/

namespace Law.Acts.Lei_9_2009.P002

open Law
open Law.Prazos (addMonths)

/-! ## Art. 15 and 16: professional experience -/

/-- Professional history of an applicant for an activity of annex I. -/
structure Experience where
  /-- consecutive years as self-employed or company director in the activity -/
  selfYears : Nat
  /-- consecutive years as employee in the activity -/
  employeeConsecYears : Nat
  /-- total years of work for an employer in the activity ("por conta de outrem") -/
  employeeTotalYears : Nat
  /-- months of prior training for the activity (art. 16 sets no minimum length) -/
  trainingMonths : Nat
  /-- training attested by a certificate recognised by the State of origin or a professional body -/
  trainingCertified : Bool
  /-- years since the exercise ended, at the date of the complete file (0 if still exercising) -/
  yearsSinceCeased : Nat

/-- Art. 14 n.º 2 (applied by 15 n.º 2 and 16 n.º 2): exercise not ceased more than 10 years ago. -/
def recent (e : Experience) : Prop := e.yearsSinceCeased ≤ 10

/-- Source: Lei 9/2009 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Alíneas a) to f) of the ways to exercise an activity of list II, each with the condition of n.º 2 (a and d: not ceased over 10 years) or n.º 3 (b, c, e, f: certified training). -/
def alinea15 (e : Experience) : Char → Prop
  | 'a' => 5 ≤ e.selfYears ∧ recent e
  | 'b' => 3 ≤ e.selfYears ∧ 36 ≤ e.trainingMonths ∧ e.trainingCertified = true
  | 'c' => 4 ≤ e.selfYears ∧ 24 ≤ e.trainingMonths ∧ e.trainingCertified = true
  | 'd' => 3 ≤ e.selfYears ∧ 5 ≤ e.employeeTotalYears ∧ recent e
  | 'e' => 5 ≤ e.employeeConsecYears ∧ 36 ≤ e.trainingMonths ∧ e.trainingCertified = true
  | 'f' => 6 ≤ e.employeeConsecYears ∧ 24 ≤ e.trainingMonths ∧ e.trainingCertified = true
  | _ => False

/-- Source: Lei 9/2009 [decreto] art. 15 n.º 1 (vigor 1900-01-01). A list II activity may be
exercised iff one alínea holds (the conditions of n.ºs 2 and 3 are inside `alinea15`). -/
def allowed15 (e : Experience) : Prop :=
  alinea15 e 'a' ∨ alinea15 e 'b' ∨ alinea15 e 'c' ∨ alinea15 e 'd' ∨ alinea15 e 'e' ∨ alinea15 e 'f'

/-- Source: Lei 9/2009 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Training of alíneas b, c, e, f must be certified; shown to be a necessary condition of those alíneas. -/
def needsCertificate15 (c : Char) : Bool := c == 'b' || c == 'c' || c == 'e' || c == 'f'

/-- Source: Lei 9/2009 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Alíneas a) to d) for list III, with the conditions of n.º 2 (a and c: not ceased over 10 years) and n.º 3 (b and d: certified training; any positive training counts). -/
def alinea16 (e : Experience) : Char → Prop
  | 'a' => 3 ≤ e.selfYears ∧ recent e
  | 'b' => 2 ≤ e.selfYears ∧ 0 < e.trainingMonths ∧ e.trainingCertified = true
  | 'c' => 2 ≤ e.selfYears ∧ 3 ≤ e.employeeTotalYears ∧ recent e
  | 'd' => 3 ≤ e.employeeConsecYears ∧ 0 < e.trainingMonths ∧ e.trainingCertified = true
  | _ => False

/-- Source: Lei 9/2009 [decreto] art. 16 n.º 1 (vigor 1900-01-01). A list III activity may be
exercised iff one alínea holds (the conditions of n.ºs 2 and 3 are inside `alinea16`). -/
def allowed16 (e : Experience) : Prop :=
  alinea16 e 'a' ∨ alinea16 e 'b' ∨ alinea16 e 'c' ∨ alinea16 e 'd'

/-- Source: Lei 9/2009 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Training of alíneas b and d must be certified. -/
def needsCertificate16 (c : Char) : Bool := c == 'b' || c == 'd'

/-- List III is never harder than list II: whoever may exercise a list II activity may exercise a list III one. -/
theorem list2_implies_list3 (e : Experience) : allowed15 e → allowed16 e := by
  rcases e with ⟨s, c, t, tr, cert, y⟩
  cases cert <;> simp [allowed15, allowed16, alinea15, alinea16, recent] <;> omega

/-- The converse fails: three years self-employed and recent suffice for list III but not for list II. -/
theorem list3_not_list2 :
    ∃ e : Experience, allowed16 e ∧ ¬ allowed15 e :=
  ⟨⟨3, 0, 0, 0, false, 0⟩, by simp [allowed16, alinea16, recent],
    by simp [allowed15, alinea15, recent]⟩

/-- Cliff of n.º 2: five years self-employed ended 11 years ago give nothing under list II (alínea a), while
ended 10 years ago they do. -/
theorem list2_cliff_ten_years :
    (¬ allowed15 ⟨5, 0, 0, 0, false, 11⟩) ∧ allowed15 ⟨5, 0, 0, 0, false, 10⟩ := by
  constructor <;> simp [allowed15, alinea15, recent]

/-- Without certificate the alíneas that need one never apply (n.º 3). -/
theorem uncertified_only_a_or_d (e : Experience) (h : e.trainingCertified = false) :
    allowed15 e → alinea15 e 'a' ∨ alinea15 e 'd' := by
  unfold allowed15 alinea15
  simp [h]

/-! ## Art. 17: automatic recognition -/

/-- Professions of art. 17 n.º 1 (points 1.1, 1.2, 2.2, 3.2, 3.3, 4.2, 6.2 and 7 of annex II). -/
inductive Profession
  | doctorBasic | doctorSpecialist | generalNurse | dentist | specialistDentist | vet | pharmacist | architect
  deriving DecidableEq, Repr

/-- A training title presented for recognition. -/
structure Title where
  profession : Profession
  /-- listed in the corresponding point of annex II -/
  listedInAnnexII : Bool
  /-- respects the minimum training conditions of the article for that profession -/
  meetsMinimum : Bool
  /-- issued by the competent national bodies (n.º 2) -/
  issuedByCompetentBody : Bool
  /-- accompanied by the certificates of annex II when applicable (n.º 2) -/
  certificatesAttached : Bool
  /-- architects: first academic year of the training; reference academic year of annex II point 7 (n.º 8) -/
  trainingStartYear : Nat
  architectReferenceYear : Nat

/-- Source: Lei 9/2009 [decreto] art. 17 n.º 1 (vigor 2021-06-01). Titles listed in annex II that meet the minimum conditions are recognised automatically, with the issuing and certificate conditions of n.º 2 and the architect start-year condition of n.º 8. -/
def recognisedAutomatically (t : Title) : Prop :=
  t.listedInAnnexII = true ∧ t.meetsMinimum = true ∧ t.issuedByCompetentBody = true ∧
    t.certificatesAttached = true ∧
    (t.profession = Profession.architect → t.architectReferenceYear ≤ t.trainingStartYear)

/-- Source: Lei 9/2009 [decreto] art. 17 n.º 4 (vigor 2021-06-01). General practitioner titles of
point 1.4 granted by another Member State under art. 25. Art. 27 is reserved because it recognises
the right of doctors without that title. -/
def recognisedGP (listed14 meetsArt25 : Bool) : Prop :=
  listed14 = true ∧ meetsArt25 = true

/-- Source: Lei 9/2009 [decreto] art. 17 n.º 5 (vigor 2021-06-01). A midwife title of point 5.2 from another Member State is recognised if it meets art. 37 and the criteria of art. 38 (acquired rights of art. 19 and 40 aside). -/
def recognisedMidwife (listed52 meetsArt37 meetsArt38 : Bool) : Prop :=
  listed52 = true ∧ meetsArt37 = true ∧ meetsArt38 = true

/-- A pharmacy open to the public with its opening date. -/
structure Pharmacy where
  opened : Date

/-- Readings of «farmácias abertas há menos de três anos, a contar da data de entrada em vigor da
presente lei» (art. 17 n.º 6). -/
inductive LeituraFarmacia
  /-- the age is that at the assessment; the entry into force is only when the rule starts -/
  | regraDesdeALei
  /-- the age is that at the assessment; only pharmacies opened since the entry into force count -/
  | aberturaDesdeALei
  /-- the age is that at the entry into force, whatever the date of the assessment -/
  | idadeNaEntradaEmVigor

/-- Source: Lei 9/2009 [decreto] art. 17 n.º 6 (vigor 2021-06-01). New pharmacy: open for less than
three years, on the date that the reading fixes; `entry` is the entry into force and `avaliacao` the
date of the assessment. -/
def isNewPharmacy (l : LeituraFarmacia) (entry avaliacao : Date) (p : Pharmacy) : Prop :=
  match l with
  | .regraDesdeALei => entry ≤ avaliacao ∧ avaliacao < addMonths p.opened 36
  | .aberturaDesdeALei => entry ≤ p.opened ∧ avaliacao < addMonths p.opened 36
  | .idadeNaEntradaEmVigor => p.opened ≤ entry ∧ entry < addMonths p.opened 36

/-- Source: Lei 9/2009 [decreto] art. 17 n.º 7 (vigor 2021-06-01). The exception of n.º 6 does not apply to pharmacists recognised for other purposes who practised effectively and lawfully three consecutive years in Portugal from the entry into force. -/
def exemptFromNoRecognition (recognisedOtherPurposes : Bool) (consecYearsInPortugal : Nat) : Prop :=
  recognisedOtherPurposes = true ∧ 3 ≤ consecYearsInPortugal

/-- Source: Lei 9/2009 [decreto] art. 17 n.º 6 (vigor 2021-06-01). «No caso de exploração de
farmácias não sujeitas a restrições territoriais» (`semRestricoesTerritoriais`), the authority is
not obliged to recognise a point 6.2 title for a new pharmacy, unless n.º 7 holds. With territorial
restrictions the exception does not apply. -/
def mustRecognisePharmacist (l : LeituraFarmacia) (entry avaliacao : Date) (p : Pharmacy)
    (semRestricoesTerritoriais recognisedOtherPurposes : Bool) (consecYearsInPortugal : Nat) :
    Prop :=
  semRestricoesTerritoriais = false ∨ ¬ isNewPharmacy l entry avaliacao p ∨
    exemptFromNoRecognition recognisedOtherPurposes consecYearsInPortugal

/-- A pharmacy open for three years or more at the assessment is new in neither of the readings that
measure its age then. -/
theorem farmacia_com_tres_anos_nao_e_nova (l : LeituraFarmacia) (entry avaliacao : Date)
    (p : Pharmacy) (hl : l ≠ .idadeNaEntradaEmVigor) (h : addMonths p.opened 36 ≤ avaliacao) :
    ¬ isNewPharmacy l entry avaliacao p := by
  cases l with
  | regraDesdeALei => exact fun hn => Nat.not_lt.mpr h hn.2
  | aberturaDesdeALei => exact fun hn => Nat.not_lt.mpr h hn.2
  | idadeNaEntradaEmVigor => exact absurd rfl hl

/-- The first two readings differ for a pharmacy opened shortly before the entry into force. -/
theorem leituras_farmacia_diferem :
    isNewPharmacy .regraDesdeALei ⟨2009, 3, 5⟩ ⟨2010, 1, 1⟩ ⟨⟨2008, 1, 1⟩⟩ ∧
    ¬ isNewPharmacy .aberturaDesdeALei ⟨2009, 3, 5⟩ ⟨2010, 1, 1⟩ ⟨⟨2008, 1, 1⟩⟩ := by
  constructor
  · exact ⟨by decide, by decide⟩
  · exact fun h => absurd h.1 (by decide)

/-- Four years after its opening, that pharmacy is new in the third reading and not in the first. -/
theorem idade_na_entrada_em_vigor_difere :
    isNewPharmacy .idadeNaEntradaEmVigor ⟨2009, 3, 5⟩ ⟨2012, 1, 1⟩ ⟨⟨2008, 1, 1⟩⟩ ∧
    ¬ isNewPharmacy .regraDesdeALei ⟨2009, 3, 5⟩ ⟨2012, 1, 1⟩ ⟨⟨2008, 1, 1⟩⟩ := by
  constructor
  · exact ⟨by decide, by decide⟩
  · exact fun h => absurd h.2 (by decide)

/-- Source: Lei 9/2009 [decreto] art. 17 n.º 9 (vigor 2021-06-01). The practice of the six health
professions listed there depends on a title that proves the knowledge of the training articles. -/
def mayPractise (hasListedTitle provesKnowledge : Bool) : Prop :=
  hasListedTitle = true ∧ provesKnowledge = true

/-- Automatic recognition needs every condition: dropping the certificates gives non-recognition. -/
theorem no_certificates_no_recognition (t : Title) (h : t.certificatesAttached = false) :
    ¬ recognisedAutomatically t := by
  unfold recognisedAutomatically
  simp [h]

/-- An architect whose training began before the reference academic year is not recognised under n.º 1. -/
theorem architect_early_start_not_recognised (t : Title) (hp : t.profession = Profession.architect)
    (h : t.trainingStartYear < t.architectReferenceYear) : ¬ recognisedAutomatically t := by
  unfold recognisedAutomatically
  intro ⟨_, _, _, _, h5⟩
  have := h5 hp
  omega

/-! ## Art. 19: acquired rights -/

/-- One uninterrupted period of effective and lawful practice, with its certificate. -/
structure Practice where
  start : Date
  /-- the day after the last day of practice, so that a practice from 2010-01-01 to 2012-12-31 has
  three years; the date of issue of the certificate if the practice still goes on -/
  stop : Date
  /-- date of issue of the certificate -/
  issued : Date

/-- «pelo menos, `years` anos consecutivos no decurso dos últimos `window`» before the certificate.
The last `years` years of the period fall inside the window iff the practice stopped at most
`window - years` years before the certificate. A longer period also counts. -/
def Practice.consecutiveWithin (p : Practice) (years window : Nat) : Prop :=
  addMonths p.start (12 * years) ≤ p.stop ∧ p.stop ≤ p.issued ∧
    p.issued ≤ addMonths p.stop (12 * (window - years))

instance (p : Practice) (years window : Nat) : Decidable (p.consecutiveWithin years window) :=
  inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- Ten years in a row up to the certificate meet «pelo menos, três anos»; three years that ended
three years before it do not. -/
theorem dez_anos_seguidos_cumprem :
    Practice.consecutiveWithin ⟨⟨2010, 1, 1⟩, ⟨2020, 1, 1⟩, ⟨2020, 1, 1⟩⟩ 3 5 ∧
    ¬ Practice.consecutiveWithin ⟨⟨2010, 1, 1⟩, ⟨2013, 1, 1⟩, ⟨2016, 1, 1⟩⟩ 3 5 := by decide

/-- Source: Lei 9/2009 [decreto] art. 19 n.º 1 (vigor 2021-06-01). A title below the minimum is
sufficient if the training began before the reference date of annex II and a certificate shows three
consecutive years of practice within the last five. -/
def acquiredRight19 (trainingStart referenceDate : Date) (p : Practice) (certificate : Bool) :
    Prop :=
  trainingStart < referenceDate ∧ certificate = true ∧ p.consecutiveWithin 3 5

/-- Source: Lei 9/2009 [decreto] art. 19 n.º 2 (vigor 2021-06-01). Former German Democratic Republic titles: training begun before 3 October 1990 (basic doctors, nurses, dentists, midwives, pharmacists, vets) or 3 April 1992 (specialist doctors). -/
def gdrCutoff (specialistDoctor : Bool) : Date :=
  if specialistDoctor then ⟨1992, 4, 3⟩ else ⟨1990, 10, 3⟩

/-- Source: Lei 9/2009 [decreto] art. 19 n.º 2 (vigor 2021-06-01). «O disposto no número anterior é
aplicável»: a GDR title needs the certificate of n.º 1; only the reference date changes. -/
def gdrQualifies (specialistDoctor : Bool) (trainingStart : Date) (p : Practice)
    (certificate : Bool) : Prop :=
  acquiredRight19 trainingStart (gdrCutoff specialistDoctor) p certificate

/-- The professions of art. 19 n.ºs 3 to 5: those of art. 17 n.º 1 and the midwife. -/
inductive Profession19
  | art17 (p : Profession)
  | midwife
  deriving DecidableEq

/-- Origin of a title under art. 19 n.º 3 to 5 (Czechoslovakia, Soviet Union, Yugoslavia). -/
inductive FormerState
  | czechoslovakia | czechOrSlovakTraining | sovietUnion | estonia | latvia | lithuania | yugoslavia | slovenia | croatia

/-- Cutoff date of training begun in a successor State (art. 19 n.º 3 to 5); `none` means titles issued by the former State itself. -/
def formerStateCutoff : FormerState → Option Date
  | .czechoslovakia => none
  | .czechOrSlovakTraining => some ⟨1993, 1, 1⟩
  | .sovietUnion => none
  | .estonia => some ⟨1991, 8, 20⟩
  | .latvia => some ⟨1991, 8, 21⟩
  | .lithuania => some ⟨1990, 3, 11⟩
  | .yugoslavia => none
  | .slovenia => some ⟨1991, 6, 25⟩
  | .croatia => some ⟨1991, 10, 8⟩

/-- Source: Lei 9/2009 [decreto] art. 19 n.º 6 (vigor 2021-06-01). The attestation that goes with
the certification of n.ºs 3 to 5: three consecutive years of practice in the certifying State within
the last five, or five within the last seven for a veterinary title granted by Estonia. -/
def attestation19n6 (estonianVet : Bool) (p : Practice) : Prop :=
  if estonianVet then p.consecutiveWithin 5 7 else p.consecutiveWithin 3 5

/-- Source: Lei 9/2009 [decreto] art. 19 n.º 3 (vigor 2021-06-01). Titles of the former
Czechoslovakia, or training begun before 1 January 1993 in Czechia or Slovakia, with the certified
legal value and the attestation of n.º 6. Dentists are not in this list: they have art. 34 n.ºs 1
to 3. -/
def recognised19n3 (origin : FormerState) (prof : Profession19) (trainingStart : Date)
    (sameLegalValueCertified : Bool) (p : Practice) : Prop :=
  prof ≠ .art17 .dentist ∧ prof ≠ .art17 .specialistDentist ∧
    sameLegalValueCertified = true ∧ attestation19n6 false p ∧
    (match formerStateCutoff origin with
     | none => origin = FormerState.czechoslovakia
     | some c => (origin = FormerState.czechOrSlovakTraining) ∧ trainingStart < c)

/-- Source: Lei 9/2009 [decreto] art. 19 n.º 4 (vigor 2021-06-01). Titles of the former Soviet
Union, or training begun in Estonia before 20 August 1991, Latvia before 21 August 1991 or Lithuania
before 11 March 1990, with the certified legal value and the attestation of n.º 6. -/
def recognised19n4 (origin : FormerState) (prof : Profession19) (trainingStart : Date)
    (sameLegalValueCertified : Bool) (p : Practice) : Prop :=
  sameLegalValueCertified = true ∧
    attestation19n6 (origin matches .estonia && prof == .art17 .vet) p ∧
    (origin = FormerState.sovietUnion ∨
      ((origin = FormerState.estonia ∨ origin = FormerState.latvia ∨ origin = FormerState.lithuania) ∧
        ∃ c, formerStateCutoff origin = some c ∧ trainingStart < c))

/-- Source: Lei 9/2009 [decreto] art. 19 n.º 5 (vigor 2021-06-01). Titles of the former Yugoslavia,
or training begun in Slovenia before 25 June 1991 or Croatia before 8 October 1991, with the
certified legal value and the attestation of n.º 6. -/
def recognised19n5 (origin : FormerState) (trainingStart : Date) (sameLegalValueCertified : Bool)
    (p : Practice) : Prop :=
  sameLegalValueCertified = true ∧ attestation19n6 false p ∧
    (origin = FormerState.yugoslavia ∨
      ((origin = FormerState.slovenia ∨ origin = FormerState.croatia) ∧
        ∃ c, formerStateCutoff origin = some c ∧ trainingStart < c))

/-- Source: Lei 9/2009 [decreto] art. 19 n.º 7 (vigor 2021-06-01). A title whose name differs from annex II is recognised if accompanied by a certificate that the training conforms to the minimum articles and is considered equivalent by the issuing State. -/
def recognised19n7 (certificateConform certificateEquivalent : Bool) : Prop :=
  certificateConform = true ∧ certificateEquivalent = true

/-- Source: Lei 9/2009 [decreto] art. 19 n.º 8 (vigor 2021-06-01). Holders of the Bulgarian feldsher title have no right to recognition as doctors or general-care nurses. -/
def feldsherRecognisable (profession : Profession) : Prop :=
  profession ≠ Profession.doctorBasic ∧ profession ≠ Profession.doctorSpecialist ∧ profession ≠ Profession.generalNurse

/-- More years added to a date never give an earlier one. -/
theorem addMonths_anos_mono (t : Date) {a b : Nat} (h : a ≤ b) :
    addMonths t (12 * a) ≤ addMonths t (12 * b) := by
  rcases Nat.eq_or_lt_of_le h with rfl | h
  · exact Nat.le_refl _
  · have dias (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
      unfold Date.daysInMonth
      repeat' split
      all_goals omega
    show (addMonths t (12 * a)).key ≤ (addMonths t (12 * b)).key
    have hm : (t.m - 1 + 12 * a) % 12 = (t.m - 1 + 12 * b) % 12 := by omega
    have ha := dias (t.y + (t.m - 1 + 12 * a) / 12) ((t.m - 1 + 12 * a) % 12 + 1)
    simp only [addMonths, Date.key]
    omega

/-- The Estonian veterinary attestation is stricter than the general one: five consecutive years
within the last seven always include three within the last five. -/
theorem estonian_vet_stricter (p : Practice) : attestation19n6 true p → attestation19n6 false p :=
  fun h => ⟨Nat.le_trans (addMonths_anos_mono p.start (by decide : 3 ≤ 5)) h.1, h.2⟩

/-- The converse fails: three years up to the attestation meet only the general rule. -/
theorem general_history_not_estonian :
    ∃ p : Practice, attestation19n6 false p ∧ ¬ attestation19n6 true p :=
  ⟨⟨⟨2010, 1, 1⟩, ⟨2013, 1, 1⟩, ⟨2013, 1, 1⟩⟩, by simp only [attestation19n6]; decide⟩

/-! ## Art. 21: basic medical training -/

/-- Basic medical training course. -/
structure MedicalCourse where
  years : Nat
  hours : Nat
  /-- admission by diploma or certificate giving access to university studies -/
  admittedWithUniversityAccess : Bool
  /-- date the applicant started the studies -/
  start : Date

/-- Source: Lei 9/2009 [decreto] art. 21 n.º 3 (vigor 2017-06-01). Months of full-time university-level practical training that may be included in the course: six for studies begun before 1 January 1972, none otherwise. -/
def includedPracticalMonths21 (c : MedicalCourse) : Nat :=
  if c.start < ⟨1972, 1, 1⟩ then 6 else 0

/-- Source: Lei 9/2009 [decreto] art. 21 n.º 1 (vigor 2017-06-01). Admission depends on a diploma or certificate giving access to university studies. -/
def admission21 (c : MedicalCourse) : Prop := c.admittedWithUniversityAccess = true

/-- Source: Lei 9/2009 [decreto] art. 21 n.º 2 (vigor 2017-06-01). Basic medical training lasts at least five years (ECTS may complement) and 5500 hours of theory and practice at or under a university. -/
def meets21 (c : MedicalCourse) : Prop := admission21 c ∧ 5 ≤ c.years ∧ 5500 ≤ c.hours

/-- 5500 hours in five years is about 1100 hours a year; a course of 5 years with fewer hours fails. -/
theorem meets21_needs_both : ¬ meets21 ⟨5, 5499, true, ⟨2000, 1, 1⟩⟩ ∧ ¬ meets21 ⟨4, 6000, true, ⟨2000, 1, 1⟩⟩ := by
  simp [meets21, admission21]

/-! ## Art. 24: acquired rights of specialist doctors -/

/-- Source: Lei 9/2009 [decreto] art. 24 n.º 1 (vigor 2021-06-01). The authority may require a certificate of 3 consecutive years of practice within the last 5 from doctors whose part-time specialist training followed the rules in force on 20 June 1975 and began by 31 December 1983. -/
def mayRequireCertificate24n1 (partTimeUnder1975Rules : Bool) (trainingStart : Date) : Prop :=
  partTimeUnder1975Rules = true ∧ trainingStart ≤ ⟨1983, 12, 31⟩

/-- Source: Lei 9/2009 [decreto] art. 24 n.º 1 (vigor 2021-06-01). The practice certificate itself:
three consecutive years within the last five before its issue. -/
def practiceCertificate24n1 (p : Practice) : Prop := p.consecutiveWithin 3 5

/-- Source: Lei 9/2009 [decreto] art. 24 n.º 2 (vigor 2021-06-01). A Spanish specialist title is recognised if the training ended before 1 January 1995 and the title comes with the Spanish certificate of having passed the exam under Real Decreto 1497/99. -/
def recognised24n2 (trainingEnd : Date) (examCertificate : Bool) : Prop :=
  trainingEnd < ⟨1995, 1, 1⟩ ∧ examCertificate = true

/-- Source: Lei 9/2009 [decreto] art. 24 n.º 3 (vigor 2021-06-01). Equal treatment: a title issued before the date from which the State stopped issuing that specialty benefits from the same acquired-rights measures. -/
def equalTreatment24n3 (issued stoppedIssuing : Date) (stateTookMeasures : Bool) : Prop :=
  stateTookMeasures = true ∧ issued < stoppedIssuing

/-- Source: Lei 9/2009 [decreto] art. 24 n.º 4 (vigor 2021-06-01). The revocation dates for n.º 3 are those of point 1.3 of annex II: they are the `stoppedIssuing` input of `equalTreatment24n3`. -/
def revocationDateIsAnnexII (stoppedIssuing annexIIDate : Date) : Prop := stoppedIssuing = annexIIDate

/-- Source: Lei 9/2009 [decreto] art. 24 n.º 5 (vigor 2021-06-01). An Italian specialist title is
recognised when the training began after 31 December 1983 and before 1 January 1991, with an Italian
certificate of seven consecutive years of practice within the ten before it. -/
def recognised24n5 (trainingStart : Date) (p : Practice) (certificate : Bool) : Prop :=
  ⟨1983, 12, 31⟩ < trainingStart ∧ trainingStart < ⟨1991, 1, 1⟩ ∧ certificate = true ∧
    p.consecutiveWithin 7 10

/-- The Italian window of n.º 5 starts exactly on 1 January 1984. -/
theorem italy_window_starts_1984 :
    let p : Practice := ⟨⟨1995, 1, 1⟩, ⟨2002, 1, 1⟩, ⟨2005, 1, 1⟩⟩
    ¬ recognised24n5 ⟨1983, 12, 31⟩ p true ∧ recognised24n5 ⟨1984, 1, 1⟩ p true := by
  unfold recognised24n5
  decide

/-! ## Art. 25: specific training in general medicine -/

/-- Specific training in general medicine. -/
structure GPTraining where
  /-- years of previous studies completed in the cycle of art. 21 -/
  priorStudyYears : Nat
  /-- duration of the specific training in months -/
  specificMonths : Nat
  /-- date of issue of the title -/
  issued : Date
  fullTime : Bool
  /-- the cycle of art. 21 included approved practical training (hospital, GP practice or primary care centre) -/
  cycleIncludedApprovedPractice : Bool
  /-- months of that practical training -/
  cyclePracticeMonths : Nat
  /-- the specific training lasted two years on 1 January 2001 -/
  twoYearsOn2001 : Bool

/-- Readings of «emitidos após a data referida na alínea anterior» (art. 25 n.º 2 b)). -/
inductive Leitura25
  /-- strictly after: neither alínea covers a title issued on 1 January 2006 -/
  | estritamenteApos
  /-- the two alíneas divide all the titles: that day is the first one of b) -/
  | desdeEsseDia

/-- Source: Lei 9/2009 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Minimum months of the specific
training: 24 if the title was issued before 1 January 2006 (a), 36 if after that date (b). `none` is
the day that no alínea covers. -/
def minMonths25 (l : Leitura25) (issued : Date) : Option Nat :=
  if issued < ⟨2006, 1, 1⟩ then some 24
  else if ⟨2006, 1, 1⟩ < issued then some 36
  else match l with
    | .estritamenteApos => none
    | .desdeEsseDia => some 36

/-- Source: Lei 9/2009 [decreto] art. 25 n.º 3 (vigor 1900-01-01). Months of the cycle's practical training credited to the three years of alínea b): at most 12, and only when the specific training was two years on 1 January 2001. -/
def creditedMonths25 (g : GPTraining) : Nat :=
  if g.cycleIncludedApprovedPractice = true ∧ g.twoYearsOn2001 = true then min g.cyclePracticeMonths 12 else 0

/-- Source: Lei 9/2009 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Admission requires six years of studies completed with success in the cycle of art. 21. -/
def admission25 (g : GPTraining) : Prop := 6 ≤ g.priorStudyYears

/-- Source: Lei 9/2009 [decreto] art. 25 n.º 4 (vigor 1900-01-01). The specific training is full time under the competent bodies and mainly practical. -/
def fullTime25 (g : GPTraining) : Prop := g.fullTime = true

/-- Source: Lei 9/2009 [decreto] art. 25 n.º 2 (vigor 1900-01-01). The duration requirement, with
the credit of n.º 3, which only counts for the three years of alínea b). Without a minimum, any
duration will do. -/
def durationOk25 (l : Leitura25) (g : GPTraining) : Prop :=
  match minMonths25 l g.issued with
  | none => True
  | some m =>
    if m = 36 then 36 ≤ g.specificMonths + creditedMonths25 g else m ≤ g.specificMonths

/-- Source: Lei 9/2009 [decreto] art. 25 n.º 5 (vigor 1900-01-01). Practical training: at least 6 months in an approved hospital, at least 6 months in an approved GP practice or primary care centre, and up to 6 further months in another approved GP structure; connected to other facilities; participation in the same activities and responsibilities. -/
def practicalTraining25 (hospital gpPractice other : Nat) (linked participates : Bool) : Prop :=
  6 ≤ hospital ∧ 6 ≤ gpPractice ∧ other ≤ 6 ∧ linked = true ∧ participates = true

/-- Source: Lei 9/2009 [decreto] art. 25 n.º 6 (vigor 1900-01-01). The title of specific training is issued only to holders of a basic medical title of point 1.1 of annex II. -/
def mayIssueSpecificTitle (hasBasicTitle : Bool) : Prop := hasBasicTitle = true

/-- Source: Lei 9/2009 [decreto] art. 25 n.º 7 (vigor 1900-01-01). The authority may grant a point 1.4 title to a doctor without the training if other proven training is of equivalent level and the applicant has at least 6 months of GP practice experience as in n.º 5. -/
def mayGrantEquivalent25 (equivalentLevelProven : Bool) (gpExperienceMonths : Nat) : Prop :=
  equivalentLevelProven = true ∧ 6 ≤ gpExperienceMonths

/-- Source: Lei 9/2009 [decreto] art. 25 n.º 8 (vigor 1900-01-01). In the cases of n.º 7 the authority decides to what extent the complementary training and experience replace the training; this extent is a judgment and is the input `replacedMonths`, bounded by the full requirement. -/
def replacedWithinBounds25 (replacedMonths required : Nat) : Prop := replacedMonths ≤ required

/-- Finding that depends on the reading: if «após» is strictly after, a title issued on 1 January
2006 has no minimum duration under n.º 2. No gap if that day is the first one of alínea b). -/
theorem gap_on_2006_01_01 :
    minMonths25 .estritamenteApos ⟨2006, 1, 1⟩ = none ∧
    minMonths25 .desdeEsseDia ⟨2006, 1, 1⟩ = some 36 := by decide

/-- Before 2006 the minimum is two years, after it three, in both readings. -/
theorem minMonths25_cases (l : Leitura25) :
    minMonths25 l ⟨2005, 12, 31⟩ = some 24 ∧ minMonths25 l ⟨2006, 1, 2⟩ = some 36 := by
  cases l <;> decide

/-- Where the minimum is three years, the credit of n.º 3 never replaces more than one: the specific
training must last at least 24 months. -/
theorem credit_never_below_two_years (l : Leitura25) (g : GPTraining)
    (h : minMonths25 l g.issued = some 36) (hd : durationOk25 l g) : 24 ≤ g.specificMonths := by
  have hc : creditedMonths25 g ≤ 12 := by
    unfold creditedMonths25
    split <;> omega
  simp only [durationOk25, h, if_true] at hd
  omega

/-! ## Art. 28 and 30: general-care nurse -/

/-- Source: Lei 9/2009 [decreto] art. 28 n.º 1 (vigor 2017-06-01). Admission needs 12 years of general schooling giving access to higher education (a), or 10 years giving access to professional nursing schools or programmes (b), each proven by diploma, certificate or an admission exam. -/
def admission28 (schoolYears : Nat) (proof givesHigherEducationAccess givesNursingSchoolAccess : Bool) : Prop :=
  proof = true ∧
    ((12 ≤ schoolYears ∧ givesHigherEducationAccess = true) ∨ (10 ≤ schoolYears ∧ givesNursingSchoolAccess = true))

/-- Nursing course. -/
structure NursingCourse where
  fullTime : Bool
  includesAnnexIIProgramme : Bool
  years : Nat
  hours : Nat
  theoryHours : Nat
  clinicalHours : Nat

/-- Source: Lei 9/2009 [decreto] art. 28 n.º 2 (vigor 2017-06-01). Training is full time and includes at least the programme of point 2.1 of annex II. -/
def fullTimeProgramme28 (c : NursingCourse) : Prop := c.fullTime = true ∧ c.includesAnnexIIProgramme = true

/-- Source: Lei 9/2009 [decreto] art. 28 n.º 3 (vigor 2017-06-01). At least three years, 4600 hours, theory at least one third and clinical teaching at least half of the minimum duration (4600 hours). -/
def meets28 (c : NursingCourse) : Prop :=
  fullTimeProgramme28 c ∧ 3 ≤ c.years ∧ 4600 ≤ c.hours ∧ 4600 ≤ 3 * c.theoryHours ∧ 4600 ≤ 2 * c.clinicalHours

/-- The two minimum shares of n.º 3 are compatible with the total: one third plus one half is 5/6 of 4600 hours,
leaving at least 766 hours free. -/
theorem shares28_leave_room : ∃ c : NursingCourse, meets28 c ∧ c.theoryHours + c.clinicalHours + 766 ≤ c.hours := by
  exact ⟨⟨true, true, 3, 4600, 1534, 2300⟩, by simp [meets28, fullTimeProgramme28], by decide⟩

/-- The two minima together take at least 3834 of the 4600 hours. -/
theorem shares28_fit (c : NursingCourse) (ht : 4600 ≤ 3 * c.theoryHours) (hc : 4600 ≤ 2 * c.clinicalHours) :
    3834 ≤ c.theoryHours + c.clinicalHours := by omega

/-- Source: Lei 9/2009 [decreto] art. 30 n.º 1 (vigor 2017-06-01). For the acquired rights of art. 19 applied to nurses, the activities counted include full responsibility for planning, organising and administering nursing care. -/
def nurseActivityCounts (fullResponsibility : Bool) : Prop := fullResponsibility = true

/-- Source: Lei 9/2009 [decreto] art. 30 n.º 2 (vigor 2017-06-01). Polish nurse titles: training completed before 1 May 2004 below the minimum of art. 28, proven by a bachelor's diploma from the special upgrading programme of the listed Polish laws. -/
def recognised30n2 (trainingCompleted : Date) (bachelorFromSpecialProgramme : Bool) : Prop :=
  trainingCompleted < ⟨2004, 5, 1⟩ ∧ bachelorFromSpecialProgramme = true

/-- The three Romanian titles of art. 30 n.º 3 with the date before which training must have begun. -/
inductive RomanianTitle | postSecondary | shortHigher | longHigher
  deriving DecidableEq

/-- Training start must be before this date for each Romanian title (alíneas a, b, c). -/
def romanianCutoff : RomanianTitle → Date
  | .postSecondary => ⟨2007, 1, 1⟩
  | .shortHigher => ⟨2003, 10, 1⟩
  | .longHigher => ⟨2003, 10, 1⟩

/-- Source: Lei 9/2009 [decreto] art. 30 n.º 3 (vigor 2017-06-01). Romanian titles below the art. 28
minimum are sufficient if the training began before the cutoff of the title and a certificate shows
three consecutive years of practice with full responsibility within the last five. -/
def recognised30n3 (t : RomanianTitle) (trainingStart : Date)
    (certificate fullResponsibility : Bool) (p : Practice) : Prop :=
  trainingStart < romanianCutoff t ∧ certificate = true ∧ fullResponsibility = true ∧
    p.consecutiveWithin 3 5

/-- The post-secondary Romanian title has a later cutoff than the higher-education ones: training
begun in 2005 qualifies only for the post-secondary title. -/
theorem romanian_cutoffs_differ :
    let p : Practice := ⟨⟨2010, 1, 1⟩, ⟨2013, 1, 1⟩, ⟨2013, 1, 1⟩⟩
    recognised30n3 .postSecondary ⟨2005, 1, 1⟩ true true p ∧
    ¬ recognised30n3 .shortHigher ⟨2005, 1, 1⟩ true true p := by
  unfold recognised30n3 romanianCutoff
  decide

/-! ## Art. 31 and 32: dentists -/

/-- Dental course. -/
structure DentalCourse where
  admittedWithUniversityAccess : Bool
  years : Nat
  hours : Nat
  fullTime : Bool
  coversAnnexIIProgramme : Bool

/-- Source: Lei 9/2009 [decreto] art. 31 n.º 1 (vigor 2017-06-01). Admission needs a diploma or certificate giving access to university studies or equivalent higher institutes of a Member State. -/
def admission31 (c : DentalCourse) : Prop := c.admittedWithUniversityAccess = true

/-- Source: Lei 9/2009 [decreto] art. 31 n.º 2 (vigor 2017-06-01). Basic dental training: at least five years (ECTS may complement), at least 5000 hours full time, at a university or under one, covering at least the programme of point 3.1 of annex II. -/
def meets31 (c : DentalCourse) : Prop :=
  admission31 c ∧ 5 ≤ c.years ∧ 5000 ≤ c.hours ∧ c.fullTime = true ∧ c.coversAnnexIIProgramme = true

/-- Source: Lei 9/2009 [decreto] art. 32 n.º 1 (vigor 2017-06-01). Admission to specialist training needs the basic dental training of art. 31 or the documents of art. 19 and 34. -/
def admission32 (completedBasic hasArt19Docs hasArt34Docs : Bool) : Prop :=
  completedBasic = true ∨ hasArt19Docs = true ∨ hasArt34Docs = true

/-- Source: Lei 9/2009 [decreto] art. 32 n.º 3 (vigor 2017-06-01). Specialist dentist courses last at least three years, full time, under the competent bodies with personal participation of the candidate. -/
def meets32 (years : Nat) (fullTime participates : Bool) : Prop :=
  3 ≤ years ∧ fullTime = true ∧ participates = true

/-- Source: Lei 9/2009 [decreto] art. 32 n.º 5 (vigor 2017-06-01). The title of specialist dentist is issued only to holders of the basic dental titles of point 3.2 of annex II. -/
def mayIssueSpecialist (hasBasicTitle32 : Bool) : Prop := hasBasicTitle32 = true

/-- A dental course of exactly 5 years with 5000 hours satisfies art. 31, one hour fewer does not. -/
theorem dental_hours_cliff :
    meets31 ⟨true, 5, 5000, true, true⟩ ∧ ¬ meets31 ⟨true, 5, 4999, true, true⟩ := by
  simp [meets31, admission31]

/-! ## Art. 34: acquired rights of dentists -/

/-- Certificate conditions for doctors' titles used as dental titles. -/
structure Cert34 where
  /-- effective, lawful, principal practice as dentist, and the date of the certificate -/
  practice : Practice
  /-- authorised on the same conditions as holders of the point 3.2 title -/
  sameConditions : Bool
  /-- studies of at least three years proven equivalent to art. 31 (n.º 2) -/
  studiesEquivalent3Years : Bool

/-- Source: Lei 9/2009 [decreto] art. 34 n.º 1 (vigor 2017-06-01). Doctors' titles from Italy, Spain, Austria, Czechia, Slovakia and Romania are recognised for dentist activity if training began by the annex reference date and the certificate shows 3 consecutive years of dentist practice in the last 5 (a), waived by n.º 2 for 3 years of equivalent studies, and authorisation on the same conditions (b). -/
def recognised34n1 (trainingStart referenceDate : Date) (c : Cert34) : Prop :=
  trainingStart ≤ referenceDate ∧ c.sameConditions = true ∧
    (c.practice.consecutiveWithin 3 5 ∨ c.studiesEquivalent3Years = true)

/-- Source: Lei 9/2009 [decreto] art. 34 n.º 3 (vigor 2017-06-01). Czech and Slovak titles of the former Czechoslovakia are recognised like those of Czechia and Slovakia, under the same conditions. -/
def recognised34n3 (formerCzechoslovakTitle : Bool) (conditionsOfN1 : Prop) : Prop :=
  formerCzechoslovakTitle = true ∧ conditionsOfN1

/-- Source: Lei 9/2009 [decreto] art. 34 n.º 4 (vigor 2017-06-01). Italian doctors' titles for those who began university medical training after 28 January 1980 and until 31 December 1984 are recognised if the certificate shows: passed the specific aptitude test (a), 3 consecutive years of principal dentist practice in the last 5 (b), authorised on the same conditions (c). Per n.º 5 the aptitude test is waived for three years of studies equivalent to art. 31, and per n.º 6 that waiver also covers those who began after 31 December 1984 if the three years of studies began before 31 December 1994. -/
def recognised34n4 (trainingStart : Date) (aptitudeTest : Bool) (c : Cert34) (threeYearStudiesStart : Date) : Prop :=
  let inWindow := ⟨1980, 1, 28⟩ < trainingStart ∧ trainingStart ≤ ⟨1984, 12, 31⟩
  let lateWindow := ⟨1984, 12, 31⟩ < trainingStart ∧ threeYearStudiesStart < ⟨1994, 12, 31⟩
  c.sameConditions = true ∧
    c.practice.consecutiveWithin 3 5 ∧
    ((inWindow ∧ (aptitudeTest = true ∨ c.studiesEquivalent3Years = true)) ∨
      (lateWindow ∧ c.studiesEquivalent3Years = true))

/-- Source: Lei 9/2009 [decreto] art. 34 n.º 7 (vigor 2017-06-01). Dentist titles of applicants who began training by 18 January 2016 are recognised under art. 17. -/
def recognisedUnderArt17 (trainingStart : Date) : Prop := trainingStart ≤ ⟨2016, 1, 18⟩

/-- Source: Lei 9/2009 [decreto] art. 34 n.º 8 (vigor 2017-06-01). Spanish doctors' titles for those who began medical studies between 1 January 1986 and 31 December 1997 are recognised if the certificate shows at least three years of studies equivalent to art. 31 (a), principal practice of the art. 33 activities for 3 consecutive years in the last 5 (b), and authorisation on the same conditions (c). -/
def recognised34n8 (trainingStart : Date) (threeYearStudies : Bool) (c : Cert34) : Prop :=
  ⟨1986, 1, 1⟩ ≤ trainingStart ∧ trainingStart ≤ ⟨1997, 12, 31⟩ ∧ threeYearStudies = true ∧
    c.practice.consecutiveWithin 3 5 ∧ c.sameConditions = true

/-- The Italian windows of n.º 4 and n.º 6 meet at 31 December 1984 without gap or overlap in the start of the medical
training: a start on 31 December 1984 is in the first window, 1 January 1985 in the second. -/
theorem italy_windows_adjacent :
    (⟨1980, 1, 28⟩ < (⟨1984, 12, 31⟩ : Date) ∧ (⟨1984, 12, 31⟩ : Date) ≤ ⟨1984, 12, 31⟩) ∧
    ((⟨1984, 12, 31⟩ : Date) < ⟨1985, 1, 1⟩) := by decide

/-- Whoever started on 28 January 1980 is outside the Italian window of n.º 4 (it is "após"). -/
theorem italy_start_on_boundary_excluded :
    let c : Cert34 := ⟨⟨⟨1995, 1, 1⟩, ⟨1998, 1, 1⟩, ⟨1998, 1, 1⟩⟩, true, false⟩
    ¬ recognised34n4 ⟨1980, 1, 28⟩ true c ⟨2000, 1, 1⟩ ∧
    recognised34n4 ⟨1980, 1, 29⟩ true c ⟨2000, 1, 1⟩ := by
  unfold recognised34n4
  decide

/-! ## Art. 35 and 36: veterinarians -/

/-- Source: Lei 9/2009 [decreto] art. 35 n.º 1 (vigor 2017-06-01). Veterinary training: at least five years of full-time theoretical and practical study (ECTS may complement) at a university or under one, covering at least the programme of point 4.1 of annex II. -/
def meets35 (years : Nat) (fullTime coversProgramme : Bool) : Prop :=
  5 ≤ years ∧ fullTime = true ∧ coversProgramme = true

/-- Source: Lei 9/2009 [decreto] art. 35 n.º 3 (vigor 2017-06-01). Admission needs a diploma or certificate giving access to university studies or higher institutes of equivalent level. -/
def admission35 (admittedWithUniversityAccess : Bool) : Prop := admittedWithUniversityAccess = true

/-- Source: Lei 9/2009 [decreto] art. 36 (vigor 1900-01-01). Estonian veterinary titles granted
before 1 May 2004, or for training begun there before that date, are recognised with a certificate
of five consecutive years of practice there within the seven before it. -/
def recognised36 (issuedOrBegun : Date) (certificate : Bool) (p : Practice) : Prop :=
  issuedOrBegun < ⟨2004, 5, 1⟩ ∧ certificate = true ∧ p.consecutiveWithin 5 7

/-! ## Art. 37 and 38: midwives -/

/-- Midwife training routes of art. 37 n.º 1. -/
inductive MidwifeRoute | via1 | via2
  deriving DecidableEq

/-- Source: Lei 9/2009 [decreto] art. 37 n.º 1 (vigor 2017-06-01). Midwife training is the whole of one of: full-time specific training of at least three years (via I), or full-time of 18 months (via II) to the extent equivalent teaching was not given in general nursing; both cover at least the programme of point 5.1. Minimum months by route. -/
def minMonths37 : MidwifeRoute → Nat
  | .via1 => 36
  | .via2 => 18

/-- Source: Lei 9/2009 [decreto] art. 37 n.º 4 (vigor 2017-06-01). Access: via I needs at least the first 12 years of general schooling or an equivalent admission exam; via II needs a general-care nurse title of point 2.2 of annex II. -/
def access37 (r : MidwifeRoute) (schoolYears : Nat) (admissionExam hasNurseTitle : Bool) : Prop :=
  match r with
  | .via1 => 12 ≤ schoolYears ∨ admissionExam = true
  | .via2 => hasNurseTitle = true

/-- Source: Lei 9/2009 [decreto] art. 37 n.º 2 (vigor 2017-06-01). The institutions are responsible for coordinating theoretical and practical teaching across the programme. -/
def coordinated37 (institutionCoordinates : Bool) : Prop := institutionCoordinates = true

/-- Midwife title under art. 38. -/
structure MidwifeTitle where
  fullTimeMonths : Nat
  hours : Nat
  clinicalHours : Nat
  holdsNurseTitle : Bool
  /-- one year of professional practice after the title -/
  practiceMonths : Nat
  /-- certificate of satisfactory practice issued by the competent authority of the home Member State -/
  practiceCertificate : Bool

/-- How n.º 2 identifies the alíneas needing the practice certificate. -/
inductive LeituraCertificado | literal | intended
  deriving DecidableEq

/-- Source: Lei 9/2009 [decreto] art. 38 n.º 2 (vigor 2017-06-01). Literal text: the certificate is "referido nas alíneas b) e d)". Intended (from alínea c) "certificada nos termos do número seguinte"): the certificate belongs to alínea c). -/
def certRequired (r : LeituraCertificado) : Char → Bool
  | 'b' => r == .literal
  | 'c' => r == .intended
  | 'd' => r == .literal
  | _ => false

/-- Source: Lei 9/2009 [decreto] art. 38 n.º 1 (vigor 2017-06-01). Criteria for automatic recognition of point 5.2 titles: (a) three years full time, 4600 hours, at least one third clinical; (b) two years, 3600 hours, holding a nurse title; (c) 18 months, 3000 hours, holding a nurse title, followed by one year of certified practice (d is revoked). The n.º 2 certificate is demanded for the alíneas selected by the reading. -/
def alinea38 (r : LeituraCertificado) (t : MidwifeTitle) : Char → Prop
  | 'a' => 36 ≤ t.fullTimeMonths ∧ 4600 ≤ t.hours ∧ 4600 ≤ 3 * t.clinicalHours
  | 'b' => 24 ≤ t.fullTimeMonths ∧ 3600 ≤ t.hours ∧ t.holdsNurseTitle = true ∧
      (certRequired r 'b' = true → t.practiceCertificate = true)
  | 'c' => 18 ≤ t.fullTimeMonths ∧ 3000 ≤ t.hours ∧ t.holdsNurseTitle = true ∧ 12 ≤ t.practiceMonths ∧
      (certRequired r 'c' = true → t.practiceCertificate = true)
  | _ => False

/-- Source: Lei 9/2009 [decreto] art. 38 n.º 1 (vigor 2017-06-01). A title is recognised iff alínea a), b) or c) holds (d revoked). -/
def recognised38 (r : LeituraCertificado) (t : MidwifeTitle) : Prop :=
  alinea38 r t 'a' ∨ alinea38 r t 'b' ∨ alinea38 r t 'c'

/-- N.º 2 does not cite the alínea of the year of practice: with the letters as written, a title
under alínea c) with the practice but no certificate would be recognised. Alínea c) itself requires
the certificate (`.intended`), so the law does not recognise it. -/
theorem n2_literal_not_the_practice_year :
    ∃ t : MidwifeTitle, recognised38 .literal t ∧ ¬ recognised38 .intended t := by
  refine ⟨⟨18, 3000, 0, true, 12, false⟩, ?_, ?_⟩ <;> simp [recognised38, alinea38, certRequired]

/-- And under the literal reading a title under alínea b) (two years, 3600 hours) is refused if it has no certificate,
though alínea b) has no practice period to certify. -/
theorem literal_asks_certificate_for_b :
    ∃ t : MidwifeTitle, alinea38 .intended t 'b' ∧ ¬ alinea38 .literal t 'b' := by
  refine ⟨⟨24, 3600, 0, true, 0, false⟩, ?_, ?_⟩ <;> simp [alinea38, certRequired]

/-- The route of art. 37 via II (18 months) and alínea c) of art. 38 (18 months) coincide in duration. -/
theorem via2_matches_38c : minMonths37 .via2 = 18 := rfl

end Law.Acts.Lei_9_2009.P002
