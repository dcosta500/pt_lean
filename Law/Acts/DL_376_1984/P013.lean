import Law.Common

/-!
# DL 376/1984 (explosives regulations) — batch 013

DL 376/1984 approves several regulations whose articles all sit under ctx `decreto` in the DB, so labels repeat.
This batch covers, from the *Regulamento sobre o Licenciamento dos Estabelecimentos de Fabrico e de Armazenagem de
Produtos Explosivos* (namespace `Licenc`): arts. 8, 10, 11, 12, 13, 14, 20, 21, 22, 23, 31; from the *Regulamento
sobre o fabrico, armazenagem, comércio e emprego de produtos explosivos* (namespace `Fabrico`): arts. 15, 22, 30, 31,
33, 34, 38; from the *Regulamento sobre a Fiscalização de Produtos Explosivos* (namespace `Fiscal`): art. 7.
Each `Source:` line names the regulation in words after the citation, since the act/ctx/label key is shared.

Formalized (all articles; nothing is triaged):
* Licenc art. 8: the licence exemption for small stores of dangerous materials (five categories, kg ceilings,
  nitrocellulose composition limits, location and destination conditions); n.º 2 kept as an output flag.
* Licenc arts. 10, 11, 12, 20, 21, 22, 23: the application dossiers, as completeness predicates over one `Dossier`
  record (copies, drawing and location-plan scales, location-plan radius, fee receipt, site certificate, owner
  declaration, notarised signature, initialled sheets, signatories). Art. 22 n.º 7 and art. 23 n.º 3–5 add rules.
* Licenc art. 13: the site-survey request and its two outcomes.
* Licenc art. 14: the municipal procedure: 30-day claims period, 10-day publication, 30-day environmental opinion,
  15-day reply, and when the file may be sent to the Comissão dos Explosivos.
* Licenc arts. 20, 21: provisional magazines: 90-day provisional authorisation, licence of at most 2 years, extensions
  of at most 1 year up to 4 consecutive years.
* Licenc art. 31: lapse of the alvará/licence (grounds a–h, 2-year interruption, 6-month heirs' window, extensions by
  the president for force majeure) and the deciding authority.
* Fabrico art. 15: prohibited manufactures (incl. the 50 g per shot cap).
* Fabrico art. 22: sale rules (packaging labels, 5 kg hunting-powder requisition, authorised buyers, no priming or
  cutting, 20 detonators per kg, art. 15 ban, throwing bombs).
* Fabrico art. 30: operator cards (models II/III/IV, age over 21, schooling, exams, 5-year validity, withdrawal).
* Fabrico art. 31: acquisition-and-use authorisations (matching operator card or manufacturer exemption, favourable
  opinion, validity to the end of the year with yearly extension; throwing bombs: age ≥ 18 and three conditions).
* Fabrico art. 33: district PSP authorisations (≤ 90 days, ≤ 30 kg, 30-day extensions).
* Fabrico art. 34: storage requirements and the three dispensations from a fixed magazine; mobile magazine dispensed
  within 5 km.
* Fabrico art. 38: firework licences (qualified operator, firefighters informed, art. 15 ban, licensee ≥ 18, test
  firings exempt).
* Fiscal art. 7: the monthly return due by the 10th of the following month.

Modelling choices and readings:
* Masses are in kg (art. 8, 33, 34) or grams (Fabrico art. 15 and the detonator ratio of art. 22). Durations of
  "anos"/"meses" are in months; "dias" in days (calendar days: the text does not say "úteis").
* Licenc art. 8: "alguma ou algumas das seguintes matérias … em quantidades até" is read per alínea: the quantities of
  all materials of the same alínea are summed and compared with that alínea's ceiling; there is no aggregate ceiling
  across alíneas (`art8_no_aggregate_cap`). "Peróxidos orgânicos" (a, 100 kg) are read as excluded from the generic
  "peróxidos" of b) (200 kg) by specialty; under the other reading organic peroxides would get 200 kg. A material outside
  the list (or a nitrocellulose outside the composition limits) means no exemption.
* "Em triplicado"/"em duplicado" are read as at least 3/2 copies. Scales are given by their denominator.
* Licenc art. 11 and 12 say the applicant "procederá nos termos do artigo anterior / do artigo 10.º": read as the
  same submission at the câmara municipal with a notarised signature; the signatory rule of art. 10 n.º 3 is not
  carried over (the text lists only what the project must contain). Art. 21 "de forma análoga" likewise carries the
  notarised signature of art. 20 n.º 1.
* Licenc art. 22 n.º 1 b): the 1:10 or 1:50 depiction of 1st-species depots is not modelled (it is a drawing detail).
* Licenc art. 14: the 30-day claims period is read as running from the posting of the editais (the text does not say),
  while publication may be up to 10 days later; under this reading a reader of the Diário da República may have only
  20 days (`art14_dr_reader_window`). This is a note, not a finding, because the start of the period is not fixed by
  the text. "Conselho" in n.º 3 is a slip for "concelho".
* Licenc art. 20 n.º 7: the 4 years are read as licence plus extensions; whether the 90-day provisional authorisation
  counts is not said and it is kept outside. Art. 21 n.º 3 says "períodos anuais" where art. 20 says "períodos máximos
  de 1 ano"; art. 21 points to art. 20 n.º 3 to 8, so the art. 20 rule is used for both.
* Licenc art. 31: "no prazo de 6 meses" is read as lapse once more than 6 months have passed without the heirs'
  habilitação; an extension granted by the president (n.º 2) is added to the period and only counts with force majeure.
* Fabrico art. 22 n.º 3 c): read per sale. Literally it caps detonators sold without explosives at zero
  (`art22_detonators_alone`); whether a buyer holding explosives may buy detonators alone depends on reading the ratio
  per authorisation instead. Note only.
* Fabrico art. 30 n.º 4 "tendo mais de 21 anos": read on completed years as `21 < age`; the alternative "21 completed"
  differs only at 21 (`art30_age_readings_differ`).
* Fabrico art. 31 n.º 3: an authorisation for year `y` extended `k` times is valid to the end of year `y + k`.
* Fiscal art. 7 n.º 2 sends the duplicate to the "Inspecção dos Explosivos" while n.º 1 says Comissão dos Explosivos;
  the addressee is not modelled.

Findings: none.

Left out: fees (tabela A/B/C are not in the batch text), the content lists of the memórias descritivas (descriptive,
nothing to decide beyond presence), the bodies to which licences are communicated, and Licenc art. 13 n.º 2 (the
delegation's opinion, an input).
-/

namespace Law.Acts.DL_376_1984.P013

/-! ## Regulamento sobre o Licenciamento dos Estabelecimentos de Fabrico e de Armazenagem -/
namespace Licenc

/-- Dangerous materials named in art. 8 n.º 1 (with nitrocellulose composition in milli-percent). -/
inductive Material
  | nitrocelluloseWetted (nitrogen : Rate)
  | nitrocellulosePlasticized (nitrogen plasticizer : Rate)
  | organicPeroxide
  | chlorate | perchlorate | chlorite | peroxide | permanganate
  | whitePhosphorus | yellowPhosphorus | redPhosphorus | metalPowder | alkaliMetal | alkalineEarthMetal
  | nitrate | nitrite
  | charcoalPowder | sulphur
  | other
  deriving Repr

/-- The five alíneas of art. 8 n.º 1. -/
inductive Art8Cat | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: DL 376/1984 [decreto] art. 8 n.º 1 a) a e) (vigor 1900-01-01). Regulamento sobre o Licenciamento: which
alínea a material falls in; nitrocelluloses only below 12,6 % nitrogen (plasticised: also ≥ 18 % plasticiser). -/
def art8Classify : Material → Option Art8Cat
  | .nitrocelluloseWetted n => if n < 12600 then some .a else none
  | .nitrocellulosePlasticized n p => if n < 12600 ∧ 18000 ≤ p then some .a else none
  | .organicPeroxide => some .a
  | .chlorate | .perchlorate | .chlorite | .peroxide | .permanganate => some .b
  | .whitePhosphorus | .yellowPhosphorus | .redPhosphorus | .metalPowder | .alkaliMetal
  | .alkalineEarthMetal => some .c
  | .nitrate | .nitrite => some .d
  | .charcoalPowder | .sulphur => some .e
  | .other => none

/-- Source: DL 376/1984 [decreto] art. 8 n.º 1 a) a e) (vigor 1900-01-01). Regulamento sobre o Licenciamento: ceiling
in kg per alínea (100, 200, 300, 10000; e) "em qualquer quantidade" = none). -/
def art8CeilingKg : Art8Cat → Option Nat
  | .a => some 100 | .b => some 200 | .c => some 300 | .d => some 10000 | .e => none

/-- Total kg stored of materials of alínea `c`. -/
def art8CatTotal (store : List (Material × Nat)) (k : Art8Cat) : Nat :=
  (store.filter (fun x => art8Classify x.1 == some k)).foldr (fun x s => x.2 + s) 0

def art8WithinCat (store : List (Material × Nat)) (k : Art8Cat) : Bool :=
  match art8CeilingKg k with
  | none => true
  | some m => art8CatTotal store k ≤ m

/-- Source: DL 376/1984 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Regulamento sobre o Licenciamento: a store is exempt
from the licences when it is not inside a manufacturing establishment, its materials are not destined for
manufacturing explosives, every material is listed, and each alínea is within its ceiling. -/
def art8Exempt (store : List (Material × Nat)) (insideFactory destinedForManufacture : Bool) : Bool :=
  !insideFactory && !destinedForManufacture &&
  store.all (fun x => (art8Classify x.1).isSome) &&
  [Art8Cat.a, .b, .c, .d, .e].all (art8WithinCat store)

/-- Source: DL 376/1984 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Regulamento sobre o Licenciamento: an exempt store
still has to comply with the installation, packaging and stowage rules of the regulation of art. 2 (always true). -/
def art8MustComplySafetyRegulation (_exempt : Bool) : Bool := true

/-- No ceiling across alíneas: 100 + 200 + 300 + 10000 kg of different materials, plus 50 t of sulphur, is exempt. -/
theorem art8_no_aggregate_cap :
    art8Exempt [(.organicPeroxide, 100), (.chlorate, 200), (.redPhosphorus, 300), (.nitrate, 10000),
      (.sulphur, 50000)] false false = true := by decide

/-- Splitting a category over several materials does not help: 150 kg chlorate + 100 kg perchlorate exceeds b). -/
theorem art8_category_summed :
    art8Exempt [(.chlorate, 150), (.perchlorate, 100)] false false = false := by decide

/-- A nitrocellulose at exactly 12,6 % nitrogen is outside a) and so blocks the exemption whatever the quantity. -/
theorem art8_nitrogen_cliff :
    art8Exempt [(.nitrocelluloseWetted 12599, 100)] false false = true ∧
    art8Exempt [(.nitrocelluloseWetted 12600, 1)] false false = false := by decide

theorem art8_inside_factory_never_exempt (s : List (Material × Nat)) (d : Bool) :
    art8Exempt s true d = false := by simp [art8Exempt]

/-! ### Application dossiers (arts. 10, 11, 12, 20, 21, 22, 23) -/

/-- Who signed a technical document. -/
inductive Signer | engineer | technicalEngineer | architect | other
  deriving DecidableEq, Repr

/-- The pieces of a licensing application. Scales are denominators (1:100 → 100); radius in metres. -/
structure Dossier where
  notarisedSignature : Bool
  allSheetsInitialled : Bool
  memoriaCopies : Nat          -- 0 = absent
  drawingsCopies : Nat
  drawingScale : Nat
  locationCopies : Nat
  locationScale : Nat
  locationRadiusM : Nat
  equipmentNoteCopies : Nat
  safetyRegulationCopies : Nat
  feeReceipt : Bool            -- guia of tabela A
  siteCertificate : Bool       -- certidão of art. 13
  ownerDeclaration : Bool      -- with notarised signature
  applicantIsOwner : Bool
  projectSigner : Signer
  civilWorksSigner : Signer
  safetySigner : Signer
  deriving Repr

def isEngineer (s : Signer) : Bool := s == .engineer || s == .technicalEngineer

/-- Source: DL 376/1984 [decreto] art. 10 n.º 1 a 3 (vigor 1900-01-01). Regulamento sobre o Licenciamento: complete
dossier for factories of explosives, powder or pyrotechnics: notarised application; project, equipment note and safety
regulation in triplicate; drawings at 1:100 or 1:50; location plan at 1:2000 covering 1000 m; fee receipt; site
certificate; owners' declarations; project and safety regulation signed by an engineer or technical engineer, the
civil-construction part possibly by an architect. -/
def art10Complete (d : Dossier) : Bool :=
  d.notarisedSignature && 3 ≤ d.memoriaCopies && 3 ≤ d.drawingsCopies && 3 ≤ d.locationCopies &&
  (d.drawingScale == 100 || d.drawingScale == 50) && d.locationScale == 2000 && 1000 ≤ d.locationRadiusM &&
  3 ≤ d.equipmentNoteCopies && 3 ≤ d.safetyRegulationCopies &&
  d.feeReceipt && d.siteCertificate && d.ownerDeclaration &&
  isEngineer d.projectSigner && isEngineer d.safetySigner &&
  (isEngineer d.civilWorksSigner || d.civilWorksSigner == .architect)

/-- Shared core of arts. 11 and 12: notarised application, triplicate project with drawings at 1:100/1:50 and a
1:2000 location plan covering 1000 m, fee receipt, site certificate and owner's declaration. -/
def workshopOrMagazineCore (d : Dossier) : Bool :=
  d.notarisedSignature && 3 ≤ d.memoriaCopies && 3 ≤ d.drawingsCopies && 3 ≤ d.locationCopies &&
  (d.drawingScale == 100 || d.drawingScale == 50) && d.locationScale == 2000 && 1000 ≤ d.locationRadiusM &&
  d.feeReceipt && d.siteCertificate && d.ownerDeclaration

/-- Source: DL 376/1984 [decreto] art. 11 n.º 1 e 2 (vigor 1985-01-31). Regulamento sobre o Licenciamento: dossier for
manufacturing workshops; hunting-cartridge loading workshops are excluded (they follow art. 22). -/
def art11Complete (huntingCartridgeWorkshop : Bool) (d : Dossier) : Bool :=
  !huntingCartridgeWorkshop && workshopOrMagazineCore d

/-- Source: DL 376/1984 [decreto] art. 12 n.º 1 e 2 (vigor 1900-01-01). Regulamento sobre o Licenciamento: dossier for
permanent magazines (with fixed paiolins); same pieces as workshops. -/
def art12Complete (d : Dossier) : Bool := workshopOrMagazineCore d

/-- Source: DL 376/1984 [decreto] art. 20 n.º 1 e 2 (vigor 1985-01-31). Regulamento sobre o Licenciamento: dossier for
fixed provisional magazines: notarised application, all sheets initialled, memória and drawings in duplicate at 1:100
or 1:50, location plan in duplicate at 1:2000 covering 500 m, fee receipt, owner's declaration (no site certificate). -/
def art20Complete (d : Dossier) : Bool :=
  d.notarisedSignature && d.allSheetsInitialled && 2 ≤ d.memoriaCopies && 2 ≤ d.drawingsCopies &&
  (d.drawingScale == 100 || d.drawingScale == 50) && 2 ≤ d.locationCopies && d.locationScale == 2000 &&
  500 ≤ d.locationRadiusM && d.feeReceipt && d.ownerDeclaration

/-- Source: DL 376/1984 [decreto] art. 21 n.º 1 e 2 (vigor 1900-01-01). Regulamento sobre o Licenciamento: dossier for
mobile provisional magazines: memória in duplicate, drawing in duplicate at 1:10, sheets initialled, fee receipt. -/
def art21Complete (d : Dossier) : Bool :=
  d.notarisedSignature && d.allSheetsInitialled && 2 ≤ d.memoriaCopies && 2 ≤ d.drawingsCopies &&
  d.drawingScale == 10 && d.feeReceipt

/-- Source: DL 376/1984 [decreto] art. 22 n.º 1 e 2 (vigor 1900-01-01). Regulamento sobre o Licenciamento: dossier for
hunting-cartridge workshops and 1st/2nd-species depots: triplicate memória and drawings at 1:100/1:50, location plan in
triplicate at 1:1000 or 1:500 (no radius), fee receipt and the owner's declaration in every case. -/
def art22Complete (d : Dossier) : Bool :=
  d.notarisedSignature && d.allSheetsInitialled && 3 ≤ d.memoriaCopies && 3 ≤ d.drawingsCopies &&
  (d.drawingScale == 100 || d.drawingScale == 50) && 3 ≤ d.locationCopies &&
  (d.locationScale == 1000 || d.locationScale == 500) && d.feeReceipt && d.ownerDeclaration

/-- Source: DL 376/1984 [decreto] art. 23 n.º 1 e 2 (vigor 1900-01-01). Regulamento sobre o Licenciamento: dossier for
3rd-species depots and armazéns: triplicate memória and drawings at 1:100/1:50, location plan in triplicate at 1:2000
covering 500 m, fee receipt; the owner's declaration only when the owner is not the applicant. -/
def art23Complete (d : Dossier) : Bool :=
  d.notarisedSignature && d.allSheetsInitialled && 3 ≤ d.memoriaCopies && 3 ≤ d.drawingsCopies &&
  (d.drawingScale == 100 || d.drawingScale == 50) && 3 ≤ d.locationCopies && d.locationScale == 2000 &&
  500 ≤ d.locationRadiusM && d.feeReceipt && (d.applicantIsOwner || d.ownerDeclaration)

/-- A sample dossier: 1:2000 plan covering 500 m, applicant owns the land and gives no declaration. -/
def sampleOwnerDossier : Dossier :=
  { notarisedSignature := true, allSheetsInitialled := true, memoriaCopies := 3, drawingsCopies := 3,
    drawingScale := 100, locationCopies := 3, locationScale := 2000, locationRadiusM := 500,
    equipmentNoteCopies := 0, safetyRegulationCopies := 0, feeReceipt := true, siteCertificate := true,
    ownerDeclaration := false, applicantIsOwner := true, projectSigner := .engineer,
    civilWorksSigner := .engineer, safetySigner := .engineer }

/-- Only art. 23 waives the owner's declaration for an owner-applicant; the 500 m plan is too short for art. 12. -/
theorem dossier_owner_and_radius :
    art23Complete sampleOwnerDossier = true ∧
    art20Complete sampleOwnerDossier = false ∧
    art12Complete sampleOwnerDossier = false ∧
    art12Complete { sampleOwnerDossier with ownerDeclaration := true } = false ∧
    art12Complete { sampleOwnerDossier with ownerDeclaration := true, locationRadiusM := 1000 } = true := by
  decide

/-- Every art. 10 dossier also satisfies the workshop/permanent-magazine requirements (arts. 11, 12). -/
theorem art10_implies_art12 (d : Dossier) (h : art10Complete d = true) : art12Complete d = true := by
  simp only [art10Complete, art12Complete, workshopOrMagazineCore, Bool.and_eq_true] at *
  simp_all

/-- Source: DL 376/1984 [decreto] art. 22 n.º 7 (vigor 1900-01-01). Regulamento sobre o Licenciamento: a
hunting-cartridge loading workshop may operate only with at least one 1st- or 2nd-species depot. -/
def art22WorkshopMayOperate (depots1st depots2nd : Nat) : Bool := 1 ≤ depots1st + depots2nd

/-- Source: DL 376/1984 [decreto] art. 22 n.º 3 a 6 (vigor 1900-01-01). Regulamento sobre o Licenciamento: the licence
is issued after the fitness check, the survey (with a fire-brigade officer where one exists), a favourable decision
of the Comissão and a final survey confirming the works match what was approved. -/
def art22LicenceIssued (fitnessInfo surveyDone fireOfficerPresent fireBrigadeExists favourable worksConform : Bool) :
    Bool :=
  fitnessInfo && surveyDone && (fireOfficerPresent || !fireBrigadeExists) && favourable && worksConform

/-- Source: DL 376/1984 [decreto] art. 23 n.º 3 a 5 (vigor 1900-01-01). Regulamento sobre o Licenciamento: licence for
3rd-species depots/armazéns: the art. 22 n.º 3–6 steps, a PSP opinion when the depot is for chlorates, and, if damage
outside the site is possible, a safety zone plus the permanent-magazine procedure, failing which no licence. -/
def art23LicenceIssued (art22Steps forChlorates psPOpinion externalDamagePossible safetyZoneAndArt12Procedure : Bool) :
    Bool :=
  art22Steps && (!forChlorates || psPOpinion) && (!externalDamagePossible || safetyZoneAndArt12Procedure)

theorem art23_external_damage_blocks (s c p : Bool) :
    art23LicenceIssued s c p true false = false := by cases s <;> cases c <;> cases p <;> rfl

/-! ### Art. 13: site survey -/

inductive SurveyOutcome | certificate (alterationsListed : Bool) | refusalNotice
  deriving DecidableEq, Repr

/-- Source: DL 376/1984 [decreto] art. 13 n.º 1 (vigor 1985-01-31). Regulamento sobre o Licenciamento: survey request:
notarised signature, location plan at 1:2000 with contour lines covering 1000 m, fee receipt. -/
def art13RequestComplete (notarised contours : Bool) (scale radiusM : Nat) (fee : Bool) : Bool :=
  notarised && contours && scale == 2000 && 1000 ≤ radiusM && fee

/-- Source: DL 376/1984 [decreto] art. 13 n.º 3 a 5 (vigor 1985-01-31). Regulamento sobre o Licenciamento: if the
Comissão finds the site favourable it sends the certificate, listing the indispensable alterations (if any);
otherwise it notifies the applicant. -/
def art13Outcome (favourable : Bool) (alterations : Bool) : SurveyOutcome :=
  if favourable then .certificate alterations else .refusalNotice

/-! ### Art. 14: municipal procedure -/

/-- Grounds of a claim admissible under art. 14 n.º 2. -/
inductive ClaimGround | publicHealth | personalOrPropertySafety | publicInterest | neighbourhoodNuisance | other
  deriving DecidableEq, Repr

/-- Source: DL 376/1984 [decreto] art. 14 n.º 2 e 5 (vigor 1900-01-01). Regulamento sobre o Licenciamento: a claim
counts if written, filed within 30 days of the posting and based on a listed ground (official bodies may also claim,
on public-interest grounds). -/
def art14ClaimAdmissible (posting filed : Date) (written : Bool) (g : ClaimGround) : Bool :=
  written && filed.toDays ≤ posting.toDays + 30 && g != .other

/-- Source: DL 376/1984 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Regulamento sobre o Licenciamento: last day for the
câmara to promote publication (Diário da República and a newspaper), 10 days after posting. -/
def art14PublicationDeadline (posting : Date) : Date := posting.addDays 10

/-- Source: DL 376/1984 [decreto] art. 14 n.º 7 (vigor 1900-01-01). Regulamento sobre o Licenciamento: the environment
directorate has 30 days from receiving the file to give its opinion. -/
def art14EnvOpinionDeadline (received : Date) : Date := received.addDays 30

/-- Source: DL 376/1984 [decreto] art. 14 n.º 8, 9 e 11 (vigor 1900-01-01). Regulamento sobre o Licenciamento: earliest
day the câmara may send the file to the Comissão: after the 30-day claims period if there are no claims; otherwise
after the applicant's 15-day reply period counted from the notice of the claims. -/
def art14EarliestDispatch (posting : Date) (claims : Option Date) : Date :=
  match claims with
  | none => posting.addDays 31
  | some notice => notice.addDays 16

/-- Under the reading that the 30 days run from posting, a reader of the Diário da República published on the 10th
day keeps only 20 days to claim. -/
theorem art14_dr_reader_window :
    (Date.addDays ⟨2025, 3, 3⟩ 30).toDays - (art14PublicationDeadline ⟨2025, 3, 3⟩).toDays = 20 := by decide

/-! ### Arts. 20 and 21: provisional magazines -/

/-- Source: DL 376/1984 [decreto] art. 20 n.º 3 (vigor 1985-01-31). Regulamento sobre o Licenciamento: the delegation's
chief inspector may grant a provisional operating authorisation of at most 90 days, only after both surveys find the
installation and use conditions compliant and in proven urgency. -/
def art20ProvisionalOk (bothSurveys compliant urgency : Bool) (days : Nat) : Bool :=
  bothSurveys && compliant && urgency && days ≤ 90

/-- Source: DL 376/1984 [decreto] art. 20 n.º 4 e 7 (vigor 1985-01-31). Regulamento sobre o Licenciamento: licence of at
most 24 months, extensions of at most 12 months each (each requested with justification and a declaration), total at
most 48 consecutive months. -/
def art20ScheduleOk (licenceMonths : Nat) (extensions : List Nat) (eachRequestedWithDeclaration : Bool) : Bool :=
  licenceMonths ≤ 24 && extensions.all (· ≤ 12) && licenceMonths + extensions.foldr (· + ·) 0 ≤ 48 &&
  (extensions.isEmpty || eachRequestedWithDeclaration)

/-- Source: DL 376/1984 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Regulamento sobre o Licenciamento: mobile
provisional magazines follow the same 90-day / 2-year / extensions-up-to-4-years scheme as art. 20. -/
def art21ScheduleOk := art20ScheduleOk

/-- Source: DL 376/1984 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Regulamento sobre o Licenciamento: provisional
authorisation of mobile magazines, 90 days, by analogy with art. 20 n.º 3. -/
def art21ProvisionalOk := art20ProvisionalOk

/-- Source: DL 376/1984 [decreto] art. 20 n.º 6 (vigor 1985-01-31). Regulamento sobre o Licenciamento: after a refusal
the magazine must stop being used (even under a running provisional authorisation). -/
def art20MayUse (provisionalRunning refused : Bool) (licenceRunning : Bool) : Bool :=
  !refused && (provisionalRunning || licenceRunning)

theorem sum_le_mul (l : List Nat) (h : l.all (· ≤ 12) = true) : l.foldr (· + ·) 0 ≤ 12 * l.length := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.foldr_cons, List.length_cons]
    have := ih h.2
    omega

/-- Reaching the full 4 years always takes at least two extensions. -/
theorem art20_full_term_needs_two_extensions (lic : Nat) (ext : List Nat) (b : Bool)
    (h : art20ScheduleOk lic ext b = true) (hfull : lic + ext.foldr (· + ·) 0 = 48) : 2 ≤ ext.length := by
  simp only [art20ScheduleOk, Bool.and_eq_true, decide_eq_true_eq] at h
  have := sum_le_mul ext h.1.1.2
  omega

/-! ### Art. 31: lapse of the alvará or licence -/

/-- Facts relevant to art. 31 n.º 1 (durations in months). -/
structure LapseFacts where
  missedStartDeadline : Bool        -- a), after any extension
  interruptionMonths : Nat          -- b)
  holderWithdrew : Bool             -- c)
  unfitnessRecognised : Bool        -- d)
  holderDied : Bool                 -- e)
  monthsSinceDeath : Nat
  heirsQualified : Bool
  irremediableDanger : Bool         -- f)
  closureOrdered : Bool             -- g)
  closureAsPenalty : Bool           -- h)
  forceMajeure : Bool               -- n.º 2
  extensionB : Nat                  -- months added by the president to b)
  extensionE : Nat                  -- months added by the president to e)
  deriving Repr

/-- Source: DL 376/1984 [decreto] art. 31 n.º 1 e 2 (vigor 1985-01-31). Regulamento sobre o Licenciamento: the title
lapses on any ground a)–h); the 2-year interruption and 6-month heirs' periods may be extended by the president only
for force majeure. -/
def art31Lapses (f : LapseFacts) : Bool :=
  let eb := if f.forceMajeure then f.extensionB else 0
  let ee := if f.forceMajeure then f.extensionE else 0
  f.missedStartDeadline || decide (24 + eb < f.interruptionMonths) || f.holderWithdrew || f.unfitnessRecognised ||
  (f.holderDied && !f.heirsQualified && decide (6 + ee < f.monthsSinceDeath)) ||
  f.irremediableDanger || f.closureOrdered || f.closureAsPenalty

inductive Title | alvara | licence
  deriving DecidableEq, Repr

inductive LapseAuthority | ministerialDespachoPublishedInDR | presidentOfComissao
  deriving DecidableEq, Repr

/-- Source: DL 376/1984 [decreto] art. 31 n.º 3 e 4 (vigor 1985-01-31). Regulamento sobre o Licenciamento: lapse of an
alvará is decided by ministerial despacho (published in the Diário da República); of a licence by the president. -/
def art31Decider : Title → LapseAuthority
  | .alvara => .ministerialDespachoPublishedInDR
  | .licence => .presidentOfComissao

/-- An extension without force majeure is ignored: 30 months' interruption lapses even with 12 months "granted". -/
theorem art31_extension_needs_force_majeure :
    art31Lapses ⟨false, 30, false, false, false, 0, false, false, false, false, false, 12, 0⟩ = true ∧
    art31Lapses ⟨false, 30, false, false, false, 0, false, false, false, false, true, 12, 0⟩ = false := by decide

end Licenc

/-! ## Regulamento sobre o fabrico, armazenagem, comércio e emprego de produtos explosivos -/
namespace Fabrico

/-- Products relevant to art. 15. -/
inductive Product
  | chloratePowder
  | mortarOrCannonRocket (abnormallyNuisanceOrDangerous : Bool)
  | rocket (gramsPerShot : Nat)
  | fireworkWithExplosiveOrMetalCasing
  | pyroDetonableByShockOrDetonator
  | other
  deriving Repr

/-- Source: DL 376/1984 [decreto] art. 15 a) a e) (vigor 1900-01-01). Regulamento sobre o fabrico, armazenagem,
comércio e emprego: prohibited manufactures (rockets: more than 50 g per shot). -/
def art15Prohibited : Product → Bool
  | .chloratePowder => true
  | .mortarOrCannonRocket abn => abn
  | .rocket g => 50 < g
  | .fireworkWithExplosiveOrMetalCasing => true
  | .pyroDetonableByShockOrDetonator => true
  | .other => false

/-- Label of a sale package (art. 22 n.º 1). -/
structure Label where
  sealedByManufacturer : Bool
  firm : Bool
  registeredMark : Bool
  designation : Bool
  weight : Bool
  monthYear : Bool
  deriving Repr

/-- Source: DL 376/1984 [decreto] art. 22 n.º 1 (vigor 1988-12-27). Regulamento sobre o fabrico, armazenagem, comércio
e emprego (venda): sold in the manufacturer's sealed package showing firm, registered mark, designation, weight,
month and year; products of pyrotechnic workshops are excused only the mark. -/
def art22LabelOk (fromPyroWorkshop : Bool) (l : Label) : Bool :=
  l.sealedByManufacturer && l.firm && (l.registeredMark || fromPyroWorkshop) && l.designation && l.weight &&
  l.monthYear

/-- Source: DL 376/1984 [decreto] art. 22 n.º 2 (vigor 1988-12-27). Regulamento sobre o fabrico, armazenagem, comércio
e emprego (venda): hunting powder above 5 kg only against a requisition signed by a licensed establishment holder. -/
def art22HuntingPowderOk (grams : Nat) (requisition : Bool) : Bool := grams ≤ 5000 || requisition

/-- Source: DL 376/1984 [decreto] art. 22 n.º 3 e 5 (vigor 1988-12-27). Regulamento sobre o fabrico, armazenagem,
comércio e emprego (venda): explosives/black powder only to PSP-authorised buyers, never primed, no cut cartridges,
at most 20 detonators per kg of explosives, and never a product whose manufacture art. 15 prohibits. -/
def art22ExplosivesSaleOk (buyerAuthorised primed cutCartridge : Bool) (explosiveGrams detonators : Nat)
    (products : List Product) : Bool :=
  buyerAuthorised && !primed && !cutCartridge && detonators * 1000 ≤ 20 * explosiveGrams &&
  products.all (fun p => !art15Prohibited p)

/-- Source: DL 376/1984 [decreto] art. 22 n.º 6 (vigor 1988-12-27). Regulamento sobre o fabrico, armazenagem, comércio
e emprego (venda): throwing bombs only to buyers showing an authorisation to acquire and throw them. -/
def art22BombSaleOk (authorisationShown : Bool) : Bool := authorisationShown

/-- Read per sale, no detonator may be sold without explosives in the same sale. -/
theorem art22_detonators_alone (n : Nat) (ps : List Product) :
    art22ExplosivesSaleOk true false false 0 n ps = true → n = 0 := by
  simp only [art22ExplosivesSaleOk, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- Operator card models (art. 30 n.º 2). -/
inductive CardModel | II | III | IV
  deriving DecidableEq, Repr

inductive Kind | explosive | powder
  deriving DecidableEq, Repr

/-- Source: DL 376/1984 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Regulamento sobre o fabrico, armazenagem, comércio
e emprego: model II covers all explosive substances, III only explosives, IV only powders. -/
def art30Covers : CardModel → Kind → Bool
  | .II, _ => true
  | .III, k => k == .explosive
  | .IV, k => k == .powder

/-- Source: DL 376/1984 [decreto] art. 30 n.º 4 (vigor 1900-01-01). Regulamento sobre o fabrico, armazenagem, comércio
e emprego: card granted to a person over 21 (completed years, `21 < age`) with compulsory schooling and both exams
passed. -/
def art30Eligible (ageYears : Nat) (schooling theoryPassed practicePassed : Bool) : Bool :=
  decide (21 < ageYears) && schooling && theoryPassed && practicePassed

/-- The alternative reading "21 completed" differs only at exactly 21. -/
theorem art30_age_readings_differ (a : Nat) :
    (decide (21 < a) ≠ decide (21 ≤ a)) ↔ a = 21 := by
  by_cases h1 : 21 < a <;> by_cases h2 : 21 ≤ a <;> simp [h1, h2] <;> omega

/-- Source: DL 376/1984 [decreto] art. 30 n.º 7 e 8 (vigor 1900-01-01). Regulamento sobre o fabrico, armazenagem,
comércio e emprego: a card is valid for 60 months from issue (renewable) unless withdrawn for carelessness,
incompetence or breach of safety rules. -/
def art30Valid (monthsSinceIssueOrRenewal : Nat) (withdrawn : Bool) : Bool :=
  monthsSinceIssueOrRenewal < 60 && !withdrawn

/-- Source: DL 376/1984 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Regulamento sobre o fabrico, armazenagem, comércio
e emprego: use of explosive products in mines, quarries, engineering works and similar only by holders of a card
covering the product. -/
def art30MayUse (card : Option CardModel) (k : Kind) : Bool :=
  match card with
  | some c => art30Covers c k
  | none => false

/-- Source: DL 376/1984 [decreto] art. 31 n.º 2 e 5 (vigor 1988-12-27). Regulamento sobre o fabrico, armazenagem,
comércio e emprego (aquisição e emprego): granted only with staff holding a card matching the product (black powder is
a powder) and a favourable official opinion on need and quantities; manufacturers buying for their own manufacture
need no card holders. -/
def art31Grantable (staffCards : List CardModel) (k : Kind) (favourableOpinion manufacturerForOwnUse : Bool) : Bool :=
  favourableOpinion && (manufacturerForOwnUse || staffCards.any (fun c => art30Covers c k))

/-- Source: DL 376/1984 [decreto] art. 31 n.º 3 (vigor 1988-12-27). Regulamento sobre o fabrico, armazenagem, comércio
e emprego (aquisição e emprego): valid during the year it refers to; each extension carries it to the end of the next
year. -/
def art31ValidIn (yearOfAuthorisation extensions year : Nat) : Bool :=
  yearOfAuthorisation ≤ year && year ≤ yearOfAuthorisation + extensions

/-- Source: DL 376/1984 [decreto] art. 31 n.º 6 (vigor 1988-12-27). Regulamento sobre o fabrico, armazenagem, comércio
e emprego (aquisição e emprego): throwing-bomb authorisation: age ≥ 18, non-recreational use (crop/forest defence or
authorised battue), no danger to others at the launch site, justified quantities. -/
def art31BombAuthorisation (age : Nat) (nonRecreational noDanger justified : Bool) : Bool :=
  decide (18 ≤ age) && nonRecreational && noDanger && justified

/-- Source: DL 376/1984 [decreto] art. 33 (vigor 1900-01-01). Regulamento sobre o fabrico, armazenagem, comércio e
emprego: district PSP commands may authorise use in public-interest works, water prospecting or farming when validity
≤ 90 days and consumption ≤ 30 kg; extensions by 30-day periods if justified and after consulting the Comando-Geral. -/
def art33DistrictMayAuthorise (eligiblePurpose : Bool) (days kg : Nat) (extensions : Nat)
    (justifiedAndConsulted : Bool) : Bool :=
  eligiblePurpose && days ≤ 90 && kg ≤ 30 && (extensions == 0 || justifiedAndConsulted)

/-- Total validity of an art. 33 authorisation with `n` extensions. -/
def art33TotalDays (days n : Nat) : Nat := days + 30 * n

/-- Source: DL 376/1984 [decreto] art. 34 n.º 4 (vigor 1985-01-31). Regulamento sobre o fabrico, armazenagem, comércio
e emprego: the user's own fixed magazine is dispensed with if a) another licensed entity's magazine is used with
consent and licence, within its capacity; b) total ≤ 30 kg, work ≤ 90 days, daily lots ≤ 10 kg consumed the same day;
c) stock ≤ 50 kg explosives or ≤ 100 kg black powder kept in a parked mobile magazine (or a 1st/2nd-species depot for
powder). -/
def art34FixedMagazineDispensed
    (otherMagazineWithConsentAndLicence withinCapacity : Bool)
    (totalKg workDays maxDailyKg : Nat) (consumedSameDay : Bool)
    (explosivesKg blackPowderKg : Nat) (inParkedMobileOrDepot : Bool) : Bool :=
  (otherMagazineWithConsentAndLicence && withinCapacity) ||
  (decide (totalKg ≤ 30) && decide (workDays ≤ 90) && decide (maxDailyKg ≤ 10) && consumedSameDay) ||
  ((decide (explosivesKg ≤ 50) || decide (blackPowderKg ≤ 100)) && inParkedMobileOrDepot)

/-- Source: DL 376/1984 [decreto] art. 34 n.º 1, 2 e 6 (vigor 1985-01-31). Regulamento sobre o fabrico, armazenagem,
comércio e emprego: storage equipment required: a fixed magazine (unless dispensed), a mobile magazine unless the
distance from the fixed magazine is ≤ 5 km (mobile paiolins then suffice), and, for detonators, fixed and mobile
paiolins. -/
def art34Equipped (fixed mobile fixedPaiolim mobilePaiolim fixedDispensed usesDetonators : Bool) (distanceM : Nat) :
    Bool :=
  (fixed || fixedDispensed) && (mobile || (decide (distanceM ≤ 5000) && mobilePaiolim)) &&
  (!usesDetonators || (fixedPaiolim && mobilePaiolim))

/-- A district authorisation extended once (120 days) is still lawful under art. 33, but the 90-day work limit of
art. 34 n.º 4 b) then no longer dispenses with a fixed magazine. -/
theorem art33_extension_loses_art34b :
    art33DistrictMayAuthorise true 90 30 1 true = true ∧
    art34FixedMagazineDispensed false false 30 (art33TotalDays 90 1) 10 true 51 101 false = false ∧
    art34FixedMagazineDispensed false false 30 (art33TotalDays 90 0) 10 true 51 101 false = true := by decide

/-- Source: DL 376/1984 [decreto] art. 38 n.º 1 a 5 (vigor 1988-12-27). Regulamento sobre o fabrico, armazenagem,
comércio e emprego: firework licence only for qualified operators indicated by the pyrotechnic technicians, with the
fire brigade informed, never for products banned by art. 15, never to a licensee under 18; factory/workshop test
firings at Comissão-approved sites need no licence. -/
def art38Lawful (testAtApprovedSite : Bool) (licensed qualifiedOperator firefightersInformed : Bool)
    (licenseeAge : Nat) (products : List Product) : Bool :=
  products.all (fun p => !art15Prohibited p) &&
  (testAtApprovedSite ||
    (licensed && qualifiedOperator && firefightersInformed && decide (18 ≤ licenseeAge)))

theorem art38_banned_never_lawful (t l q f : Bool) (a g : Nat) (h : 50 < g) :
    art38Lawful t l q f a [.rocket g] = false := by
  simp [art38Lawful, art15Prohibited, h]

end Fabrico

/-! ## Regulamento sobre a Fiscalização de Produtos Explosivos -/
namespace Fiscal

/-- Source: DL 376/1984 [decreto] art. 7 n.º 1 e 2 (vigor 1988-12-27). Regulamento sobre a Fiscalização: the monthly
return for month `m` of year `y` (factories, workshops and importers: full return; tobacconists and firework
resellers: duplicate of the register sheet) is due by the 10th of the following month. -/
def art7Deadline (y m : Nat) : Date := if m = 12 then ⟨y + 1, 1, 10⟩ else ⟨y, m + 1, 10⟩

theorem art7_deadline_valid (y m : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) : (art7Deadline y m).valid = true := by
  unfold art7Deadline
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨ m = 11 ∨ m = 12 := by
    omega
  rcases this with h | h | h | h | h | h | h | h | h | h | h | h <;> subst h <;>
    simp [Date.valid, Date.daysInMonth] <;> split <;> decide

end Fiscal

end Law.Acts.DL_376_1984.P013
