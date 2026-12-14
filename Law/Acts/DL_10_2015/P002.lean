import Law.Common

/-!
# DL 10/2015 (RJACSR), batch 002: pornography sales, wholesale markets, municipal regulations, GN tanks,
# insurance, tanning centres, restaurant facilities, accessory sanctions, fines, data retention

## Articles formalized (all in the annex, RJACSR)
Art. 48 (n.ºs 1 to 3), 51 (n.ºs 1, 2), 70 (n.ºs 1 to 4), 79 (n.ºs 1 to 4), 86 (n.ºs 1 to 9), 89 (n.ºs 1, 2, 4, 5),
92 (n.ºs 1, 3, 4, 6), 99 (n.ºs 1 to 5), 102, 104, 105, 107, 116, 129, 130, 133, 136, 139, 144, 146 (n.ºs 1, 2, 5),
147 (n.ºs 1, 2), 152-A.

## Modelling choices and readings
* Offences return `Option Gravity`: only the gravity class stated in the article is encoded; the fine frames are in
  the RJCE (outside this text). `none` means no offence of that article. When several violations of one article
  occur together, the more serious class is reported (a reading: the text does not say).
* Periods in "dias" are counted in calendar days by `Law.Date.toDays`; "no prazo de N dias contados da ocorrência"
  is read as: on time iff the communication date is at most N days after the occurrence. Periods in months use
  `addMonths` (same day of month, or the last day of the target month if it does not exist) and include the last day.
* Judgment facts ("bom estado de higiene", "isolamento do exterior", "sempre que possível", "adequadas") are `Bool`
  inputs. References to other acts (Decreto-Lei 7/2004, 92/2010, Lei 9/2009, 67/98, 102/2009) are not modelled;
  only their invocation as a `Bool` input.
* Art. 48 n.º 2 speaks of "a alínea a) do artigo anterior" (art. 47, outside this batch); it is encoded as a scope
  predicate only (which operators are caught), not as the content of the prohibition.
* Art. 51: sizes are whole m2, as the text writes them. See finding `art51_gap_at_500001`.
* Art. 89 and 107 n.º 2: "atualizado em cada ano civil pelo IPC, quando positivo, referente ao ano civil anterior"
  is read as cumulative (each year's update applies to the previous year's updated capital); the statute does not
  say how to round, so each year's increment is rounded down to the cent. The non-cumulative reading
  (each increment on the original amount) is `requiredCapitalSimple`; the two differ (`capital_readings_differ`).
  The IPC series is a parameter (milli-percent per year, oldest first).
* Art. 92: a professional is qualified if he has the specific initial training from a certified entity (n.º 1, 3) or
  has a recognised foreign qualification (n.º 4); the text does not say in terms that n.º 4 is an alternative to
  n.º 1, but n.º 6 lists n.ºs 1, 3 and 4 together and recognition would otherwise be pointless.
* Art. 102 n.º 1 e): "e ou" is inclusive or. The prohibition on phototype applies to those who "se declarem" of that
  phototype: a user who declares none is not caught by d) or e) (`art102_undeclared_phototype_allowed`).
* Art. 104 n.º 2: valid from signature to the sixth-month anniversary inclusive. n.º 1: the declaration must be
  signed on or before the day of the first exposure (the text has no time of day).
* Art. 105 n.º 2: no starting point is given for the five years; the caller supplies it (`archiveStart`).
* Art. 129 n.º 3: the exemption covers both the staff toilets and the lockers (the text names both).
* Art. 133: areas are in hundredths of m2 (0,75 m2 = 75, 0,50 m2 = 50). The "número máximo de lugares" is the whole
  number of places that fit; mixed seated and standing areas are computed separately and added. Area deducted per
  c) is the reception, cloakroom and toilets, in addition to the compulsory corridors. The 90 % cap on dance areas
  in d) is read against the net customer area computed above.
* Art. 136: n.º 1 requires communication to the município and the DGAE; n.º 3 says DGAE gets the information
  automatically in the n.º 2 case. This is read as: in that case a timely communication to the município also
  satisfies the DGAE limb.
* Art. 144 n.º 1: "podem ser aplicadas" is encoded as eligibility (`sanctionAllowed`), not as an obligation.
  Alíneas a), b) and e) have no stated maximum duration; c) and d) have two years.
* Art. 147 n.º 2: the 90 % share is rounded down to the cent for the município, the rest goes to the entity.

## Findings
* `art51_gap_at_500001` (art. 51 n.º 1 d) and e)): d) covers "entre 200 001 m2 a 500 000 m2" and e) "superior a
  500 001 m2". A market of exactly 500 001 m2 is in neither limb, so on the literal text no minimum applies to it,
  while a market of 500 000 m2 needs 20 000 m2 and one of 500 002 m2 needs 40 000 m2. Depends on reading "superior
  a" as strictly greater and on whole-m2 sizes; the intended text is presumably "superior a 500 000 m2". The same
  kind of gap exists between a) and b), c) and d) for non-integer sizes (e.g. 25 000,5 m2), not modelled.

## Left out
Art. 48 n.º 1 c), d) (pure references to other regimes); art. 89 n.º 3 and art. 107 n.º 3 (portaria on minimum
conditions); art. 92 n.º 2, 5 (definition and reference), art. 105 n.º 1 content is only the list of fields;
art. 130 and 129 judgment items are inputs; art. 136 n.º 3 as a rule of data flow; art. 144 n.º 2, 3 are encoded
only as small predicates; art. 146 n.º 3, 4 (duties of cooperation with no decidable condition other than n.º 5).
-/

namespace Law.Acts.DL_10_2015.P002

open Law

/-- Gravity class of an economic offence (contraordenação). The frames are in the RJCE. -/
inductive Gravity where
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- `d` plus `n` months: same day-of-month, or the last day of the target month if it does not exist. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- On time iff the communication is made at most `n` calendar days after the occurrence. -/
def withinDays (occurrence communication : Date) (n : Nat) : Bool :=
  decide (communication.toDays ≤ occurrence.toDays + n)

/-! ## Art. 48 -/

/-- Where the pornographic or obscene products are sold. -/
inductive SaleChannel where
  | distance | doorToDoor | specialisedExhibition | other
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [anexo] art. 48 n.º 1 (vigor 2021-07-28). The extra duties apply to operators selling
pornographic or obscene products by distance, door to door or at specialised exhibitions. -/
def art48Caught (sellsPornographic : Bool) (c : SaleChannel) : Bool :=
  sellsPornographic && (c == .distance || c == .doorToDoor || c == .specialisedExhibition)

/-- Source: DL 10/2015 [anexo] art. 48 n.º 2 (vigor 2021-07-28). The prohibition (art. 47 a)) applies to every
operator whose products are meant for national territory, wherever established. -/
def art48n2Applies (productsForNationalTerritory : Bool) (_establishedInPortugal : Bool) : Bool :=
  productsForNationalTerritory

/-- Source: DL 10/2015 [anexo] art. 48 n.º 3 (vigor 2021-07-28). Failing to announce the 18-year access ban (a) or
using explicit names, expressions or content (b) is a grave offence; failing c) or d) is not covered by n.º 3. -/
def art48Offence (caught : Bool) (announcedAdultsOnly avoidsExplicit : Bool) : Option Gravity :=
  if caught && (!announcedAdultsOnly || !avoidsExplicit) then some .grave else none

theorem art48n2_independent_of_establishment (p e e' : Bool) :
    art48n2Applies p e = art48n2Applies p e' := rfl

/-! ## Art. 51 -/

/-- Source: DL 10/2015 [anexo] art. 51 n.º 1 (vigor 1900-01-01). Minimum construction area (m2) for wholesale of
food in a new wholesale market of `size` m2, literally as the limbs a) to e) are written; `none` where no limb
applies. -/
def art51MinFoodArea (size : Nat) : Option Nat :=
  if size ≤ 25000 then some 500
  else if 25001 ≤ size ∧ size ≤ 75000 then some 3000
  else if 75001 ≤ size ∧ size ≤ 200000 then some 6000
  else if 200001 ≤ size ∧ size ≤ 500000 then some 20000
  else if 500001 < size then some 40000
  else none

/-- Source: DL 10/2015 [anexo] art. 51 n.º 1, 2 (vigor 1900-01-01). A new market complies if its food wholesale
construction area reaches the minimum; where no limb applies there is no stated minimum. Urbanistic operations
must respect it (n.º 2), so the same test applies to the operation. -/
def art51Compliant (size foodArea : Nat) : Bool :=
  match art51MinFoodArea size with
  | some m => decide (m ≤ foodArea)
  | none => true

/-- Finding: a market of exactly 500 001 m2 falls in no limb of art. 51 n.º 1. -/
theorem art51_gap_at_500001 :
    art51MinFoodArea 500001 = none ∧ art51MinFoodArea 500000 = some 20000 ∧
    art51MinFoodArea 500002 = some 40000 ∧
    (∀ s, art51MinFoodArea s = none → s = 500001) := by
  refine ⟨by decide, by decide, by decide, ?_⟩
  intro s h
  unfold art51MinFoodArea at h
  repeat' split at h
  all_goals first | omega | (simp at h; done) | skip

/-- The minimum area never decreases as the market grows (where defined). -/
theorem art51_monotone (s t m n : Nat) (h : s ≤ t) (hs : art51MinFoodArea s = some m)
    (ht : art51MinFoodArea t = some n) : m ≤ n := by
  unfold art51MinFoodArea at hs ht
  repeat' split at hs
  all_goals repeat' split at ht
  all_goals simp_all <;> omega

/-- At least 500 m2 of food wholesale space is needed whatever the size, where a limb applies. -/
theorem art51_min_500 (s m : Nat) (h : art51MinFoodArea s = some m) : 500 ≤ m := by
  unfold art51MinFoodArea at h
  repeat' split at h
  all_goals simp_all <;> omega

/-! ## Art. 70 and 79: municipal regulations -/

/-- Contents of the internal regulation of municipal markets, art. 70 n.º 2 a) to h). -/
structure MarketRegulationContents where
  admissionAndAllocationNonDiscriminatory : Bool
  usageRulesOfSalesSpaces : Bool
  operatingRules : Bool
  guarantees : Bool
  commonAreasRules : Bool
  fees : Bool
  usersRightsAndDuties : Bool
  penalties : Bool

/-- Source: DL 10/2015 [anexo] art. 70 n.º 2 (vigor 1900-01-01). All eight items a) to h) must be in the
internal regulation of a municipal market. -/
def art70ContentsComplete (c : MarketRegulationContents) : Bool :=
  c.admissionAndAllocationNonDiscriminatory && c.usageRulesOfSalesSpaces && c.operatingRules && c.guarantees &&
  c.commonAreasRules && c.fees && c.usersRightsAndDuties && c.penalties

/-- The consultation of interested entities: `respondedAfterDays` days after receiving the communication. -/
def consultationTimely (respondedAfterDays : Nat) : Bool := decide (respondedAfterDays ≤ 15)

/-- Source: DL 10/2015 [anexo] art. 70 n.º 3 (vigor 1900-01-01). Entities consulted before approval have 15 days
from receipt to respond; the approval must be preceded by the consultation. -/
def art70n3ConsultationPeriod : Nat := 15

/-- Source: DL 10/2015 [anexo] art. 70 n.º 1, 2, 3, 4 (vigor 1900-01-01). An internal regulation of a municipal
market is lawful if approved by the assembleia municipal on the câmara's proposal, with the required contents,
after consultation, and published on the municipality's site and in the Balcão do empreendedor. -/
def art70Lawful (approvedByAssembly proposedByCamara : Bool) (c : MarketRegulationContents)
    (consultationBeforeApproval publishedOnMunicipalSite publishedOnBalcao : Bool) : Bool :=
  approvedByAssembly && proposedByCamara && art70ContentsComplete c && consultationBeforeApproval &&
  publishedOnMunicipalSite && publishedOnBalcao

/-- Contents of the regulation of non-sedentary retail, art. 79 n.º 1 and 3. -/
structure NonSedentaryRegulationContents where
  fairRules : Bool
  streetVendingConditions : Bool
  rightsAndDutiesOfTraders : Bool
  listOfProhibitedOrConditionalProducts : Bool

/-- Source: DL 10/2015 [anexo] art. 79 n.º 1, 2, 3, 4 (vigor 1900-01-01). A municipal regulation of non-sedentary
retail is lawful if approved by the assembleia municipal on the câmara's proposal, with the contents of n.º 1 and
3, after the 15-day consultation, and published in the Balcão do empreendedor. -/
def art79Lawful (approvedByAssembly proposedByCamara : Bool) (c : NonSedentaryRegulationContents)
    (consultationBeforeApproval publishedOnBalcao : Bool) : Bool :=
  approvedByAssembly && proposedByCamara && c.fairRules && c.streetVendingConditions &&
  c.rightsAndDutiesOfTraders && c.listOfProhibitedOrConditionalProducts && consultationBeforeApproval &&
  publishedOnBalcao

/-- Source: DL 10/2015 [anexo] art. 79 n.º 2 (vigor 1900-01-01). The entities consulted have 15 days from receipt. -/
def art79n2ConsultationPeriod : Nat := 15

theorem consultation_periods_agree : art70n3ConsultationPeriod = art79n2ConsultationPeriod := rfl

/-! ## Art. 86: natural-gas tanks -/

/-- Source: DL 10/2015 [anexo] art. 86 n.º 1 (vigor 2021-07-28). A tank that is not an integral part of the frame
or bodywork may not be used longer than the manufacturer's period, which itself may not exceed 20 years. -/
def art86n1Ok (integralPart : Bool) (manufacturerYears usedYears : Nat) : Bool :=
  integralPart || decide (usedYears ≤ min manufacturerYears 20)

/-- State of one GN tank for the purposes of art. 86. -/
structure GnTank where
  integralPart : Bool
  manufacturerYears : Nat
  usedYears : Nat
  validityMarkedOutside : Bool
  limitDateInVehicleDocuments : Bool
  /-- No longer valid under n.º 1 and removed: was it rendered unusable? -/
  expiredAndRemoved : Bool
  renderedUnusable : Bool
  structuralAlteration : Bool
  detailedInspectionByAccreditedBody : Bool
  yellowLabelWithNextInspection : Bool

/-- Source: DL 10/2015 [anexo] art. 86 n.º 1 to 9 (vigor 2021-07-28). Violations of n.ºs 1, 4, 5, 6 are very
grave offences; of n.ºs 2, 3, 7 light offences; the more serious class prevails. -/
def art86Offence (t : GnTank) : Option Gravity :=
  let v1 := !art86n1Ok t.integralPart t.manufacturerYears t.usedYears
  let v2 := !t.validityMarkedOutside
  let v3 := !t.limitDateInVehicleDocuments
  let v4 := t.expiredAndRemoved && !t.renderedUnusable
  let v5 := t.structuralAlteration
  let v6 := !t.detailedInspectionByAccreditedBody
  let v7 := !t.yellowLabelWithNextInspection
  if v1 || v4 || v5 || v6 then some .muitoGrave
  else if v2 || v3 || v7 then some .leve
  else none

/-- No tank may lawfully be used more than 20 years unless it is an integral part of the frame. -/
theorem art86_never_over_20 (m u : Nat) (h : art86n1Ok false m u = true) : u ≤ 20 := by
  simp [art86n1Ok] at h
  omega

/-- A tank lacking only the outside marking is a light offence, not a very grave one. -/
example : art86Offence ⟨false, 15, 10, false, true, false, false, false, true, true⟩ = some .leve := by decide

/-! ## Art. 89 and 107: civil liability cover -/

/-- Yearly update of a minimum capital by the previous year's IPC (milli-percent), only when positive; the
increment is rounded down to the cent. -/
def updateCapital (c : Cents) (ipc : Rate) : Cents :=
  if 0 < ipc then c + c * ipc / 100000 else c

/-- Cumulative reading: capital after the successive yearly updates (oldest first). -/
def requiredCapital (base : Cents) (ipc : List Rate) : Cents := ipc.foldl updateCapital base

/-- Non-cumulative reading: each positive IPC applied to the original base. -/
def requiredCapitalSimple (base : Cents) (ipc : List Rate) : Cents :=
  base + (ipc.map (fun r => if 0 < r then base * r / 100000 else 0)).foldl (· + ·) 0

/-- Source: DL 10/2015 [anexo] art. 89 n.º 2 (vigor 2021-07-28). Minimum insured capital for workshops adapting or
repairing GPL/GN vehicles: 600 000 euros, updated yearly by positive IPC. -/
def art89BaseCapital : Cents := 60000000

/-- Source: DL 10/2015 [anexo] art. 107 n.º 2 (vigor 2021-07-28). Minimum insured capital for tanning centres:
250 000 euros, updated yearly by positive IPC. -/
def art107BaseCapital : Cents := 25000000

/-- Source: DL 10/2015 [anexo] art. 89 n.º 1, 2, 4, 5 (vigor 2021-07-28). A workshop adapting or repairing GPL or GN
vehicles needs valid cover for material and bodily damage with at least the updated capital; cover taken in another
Member State counts if recognised under art. 13 of DL 92/2010. Absence or shortfall is a very grave offence. -/
def art89Offence (adaptsOrRepairs : Bool) (hasValidCover : Bool) (coverIssuedInOtherMemberState recognised : Bool)
    (cover : Cents) (ipc : List Rate) : Option Gravity :=
  let counts := hasValidCover && (!coverIssuedInOtherMemberState || recognised)
  if adaptsOrRepairs && !(counts && decide (requiredCapital art89BaseCapital ipc ≤ cover))
  then some .muitoGrave else none

/-- Source: DL 10/2015 [anexo] art. 107 n.º 1, 2, 4, 5 (vigor 2021-07-28). The person in effective charge of a
tanning centre needs valid cover for damage from the activity with at least the updated capital; cover from
another Member State counts if recognised. Absence or shortfall is a very grave offence. -/
def art107Offence (effectiveDirector : Bool) (hasValidCover : Bool) (coverIssuedInOtherMemberState recognised : Bool)
    (cover : Cents) (ipc : List Rate) : Option Gravity :=
  let counts := hasValidCover && (!coverIssuedInOtherMemberState || recognised)
  if effectiveDirector && !(counts && decide (requiredCapital art107BaseCapital ipc ≤ cover))
  then some .muitoGrave else none

theorem updateCapital_ge (c : Cents) (r : Rate) (h : 0 ≤ c) : c ≤ updateCapital c r := by
  by_cases hr : 0 < r
  · have : 0 ≤ c * r / 100000 := Int.ediv_nonneg (Int.mul_nonneg h (Int.le_of_lt hr)) (by decide)
    unfold updateCapital
    rw [if_pos hr]
    exact Int.le_add_of_nonneg_right this
  · unfold updateCapital
    rw [if_neg hr]
    exact Int.le_refl c

theorem updateCapital_nonneg (c : Cents) (r : Rate) (h : 0 ≤ c) : 0 ≤ updateCapital c r :=
  Int.le_trans h (updateCapital_ge c r h)

/-- The required capital never falls below the base, whatever the IPC series (negative IPC does not reduce it). -/
theorem requiredCapital_ge (ipc : List Rate) : ∀ base : Cents, 0 ≤ base → base ≤ requiredCapital base ipc := by
  induction ipc with
  | nil => intro base _; simp [requiredCapital]
  | cons r rs ih =>
    intro base h
    have h1 := updateCapital_ge base r h
    have h2 := ih (updateCapital base r) (updateCapital_nonneg base r h)
    have e : requiredCapital base (r :: rs) = requiredCapital (updateCapital base r) rs := rfl
    rw [e]
    exact Int.le_trans h1 h2

/-- Two readings of the yearly update differ: after two years of 1 % IPC the cumulative capital for art. 89 is
612 060,00 euros against 612 000,00 non-cumulatively. -/
theorem capital_readings_differ :
    requiredCapital art89BaseCapital [1000, 1000] = 61206000 ∧
    requiredCapitalSimple art89BaseCapital [1000, 1000] = 61200000 := by decide

/-- A year of negative IPC leaves the base untouched. -/
theorem negative_ipc_ignored : requiredCapital art89BaseCapital [-2000] = art89BaseCapital := by decide

/-! ## Art. 92: qualification of tanning-centre staff -/

/-- Source: DL 10/2015 [anexo] art. 92 n.º 1, 3, 4, 6 (vigor 2021-07-28). Technical manager and technical staff must
have the specific initial training from a certified entity (n.º 1, 3), or a recognised foreign qualification, the
latter with prior declaration if it is free provision of services (n.º 4). Hiring anyone without these is a grave
offence. -/
def art92Qualified (initialTrainingFromCertifiedEntity : Bool) (foreignQualificationRecognised : Bool)
    (freeProvisionOfServices priorDeclarationMade : Bool) : Bool :=
  initialTrainingFromCertifiedEntity ||
    (foreignQualificationRecognised && (!freeProvisionOfServices || priorDeclarationMade))

/-- Source: DL 10/2015 [anexo] art. 92 n.º 6 (vigor 2021-07-28). Hiring a manager or technician who is not
qualified is a grave offence. -/
def art92Offence (qualified : Bool) : Option Gravity := if qualified then none else some .grave

/-- Source: DL 10/2015 [anexo] art. 92 n.º 3 (vigor 2021-07-28). The Direção-Geral de Saúde must communicate each
certification of a training entity to the central services of the training ministry within 10 days. -/
def art92n3CommunicationOnTime (certificationDate communicationDate : Date) : Bool :=
  withinDays certificationDate communicationDate 10

/-! ## Art. 99: labelling of tanning appliances -/

/-- A tanning appliance's labelling. -/
structure TanningAppliance where
  /-- Luminance in cd/m2. -/
  luminance : Nat
  generalWarning : Bool
  intenseLightWarning : Bool
  emitterIdentification : Bool
  markingsVisibleAndPermanent : Bool

/-- Source: DL 10/2015 [anexo] art. 99 n.º 2 (vigor 2021-07-28). The intense-light warning is required when the
luminance is strictly above 100 000 cd/m2. -/
def intenseLightRequired (luminance : Nat) : Bool := decide (100000 < luminance)

/-- Source: DL 10/2015 [anexo] art. 99 n.º 1, 3, 4, 5 (vigor 2021-07-28). Every appliance needs the general UV
warning, the identification of the UV emitters, and visible, permanent, legible markings; above 100 000 cd/m2 also
the intense-light warning. Failing any is a grave offence. -/
def art99Offence (a : TanningAppliance) : Option Gravity :=
  if !a.generalWarning || (intenseLightRequired a.luminance && !a.intenseLightWarning) || !a.emitterIdentification
      || !a.markingsVisibleAndPermanent
  then some .grave else none

/-- At exactly 100 000 cd/m2 the intense-light warning is not required; one unit above it is. -/
theorem art99_threshold_strict :
    intenseLightRequired 100000 = false ∧ intenseLightRequired 100001 = true := by decide

/-! ## Art. 102: prohibition of tanning services -/

/-- A prospective customer, as declared and observed. -/
structure TanningCustomer where
  age : Nat
  pregnant : Bool
  signsOfSunstroke : Bool
  /-- Phototype declared by the customer (1 to 6), if any. -/
  declaredPhototype : Option Nat
  atypicalNevi : Bool
  photosensitisingDrugs : Bool

/-- Source: DL 10/2015 [anexo] art. 102 n.º 1 (vigor 2021-07-28). Tanning services are forbidden to under 18s,
pregnant women, people with signs of sunstroke, people declaring phototype I, and people declaring phototype II
with atypical naevi and/or concurrent photosensitising drugs. -/
def tanningProhibited (c : TanningCustomer) : Bool :=
  decide (c.age < 18) || c.pregnant || c.signsOfSunstroke || c.declaredPhototype == some 1 ||
  (c.declaredPhototype == some 2 && (c.atypicalNevi || c.photosensitisingDrugs))

/-- Source: DL 10/2015 [anexo] art. 102 n.º 2 (vigor 2021-07-28). Providing the service to a person for whom it is
prohibited is a very grave offence. -/
def art102Offence (c : TanningCustomer) (serviceProvided : Bool) : Option Gravity :=
  if serviceProvided && tanningProhibited c then some .muitoGrave else none

theorem art102_age_18_not_barred_by_age (c : TanningCustomer) (h : c.age = 18)
    (hp : c.pregnant = false) (hs : c.signsOfSunstroke = false) (hph : c.declaredPhototype = none)
    (_hn : c.atypicalNevi = false) (_hd : c.photosensitisingDrugs = false) : tanningProhibited c = false := by
  simp [tanningProhibited, h, hp, hs, hph]

/-- Someone who declares no phototype is caught by neither d) nor e). -/
theorem art102_undeclared_phototype_allowed (age : Nat) (h : 18 ≤ age) :
    tanningProhibited ⟨age, false, false, none, true, true⟩ = false := by
  simp [tanningProhibited]
  omega

/-- Phototype II without atypical naevi or photosensitising drugs is allowed; with either it is prohibited. -/
theorem art102_phototype_II :
    tanningProhibited ⟨30, false, false, some 2, false, false⟩ = false ∧
    tanningProhibited ⟨30, false, false, some 2, true, false⟩ = true ∧
    tanningProhibited ⟨30, false, false, some 2, false, true⟩ = true := by decide

/-! ## Art. 104 and 105: consent and personal file -/

/-- The consent declaration of a tanning customer. -/
structure ConsentDeclaration where
  risksEnumerated : Bool
  /-- Phototype is stated if the user knows it, together with the express ban for phototype I. -/
  phototypeAndPhototypeIBanStated : Bool
  photosensitisingDrugsUse : Bool
  signedOn : Date

/-- Source: DL 10/2015 [anexo] art. 104 n.º 2 (vigor 2021-07-28). The declaration is valid from its signature until
six months after it. -/
def art104ValidOn (d : ConsentDeclaration) (t : Date) : Bool :=
  decide (d.signedOn ≤ t) && decide (t ≤ addMonths d.signedOn 6)

/-- Source: DL 10/2015 [anexo] art. 104 n.º 1, 3 (vigor 2021-07-28). The centre must supply a declaration with the
three mandatory items, signed by the user on or before the day of his first exposure at that centre. Otherwise it
commits a grave offence. -/
def art104Offence (supplied : Bool) (d : ConsentDeclaration) (firstExposure : Date) : Option Gravity :=
  if supplied && d.risksEnumerated && d.phototypeAndPhototypeIBanStated && d.photosensitisingDrugsUse &&
      decide (d.signedOn ≤ firstExposure)
  then none else some .grave

/-- The declaration signed on 31 August 2025 is valid until 28 February 2026 (the last day of the month). -/
example : art104ValidOn ⟨true, true, true, ⟨2025, 8, 31⟩⟩ ⟨2026, 2, 28⟩ = true := by decide
example : art104ValidOn ⟨true, true, true, ⟨2025, 8, 31⟩⟩ ⟨2026, 3, 1⟩ = false := by decide

/-- The personal file of a tanning customer, art. 105 n.º 1. -/
structure PersonalFile where
  identification : Bool
  phototype : Bool
  recommendedProgramme : Bool
  sessionsDone : Bool
  declarationOfArt104 : Bool

/-- Source: DL 10/2015 [anexo] art. 105 n.º 1 (vigor 2021-07-28). The file must hold all five elements a) to e). -/
def art105FileComplete (f : PersonalFile) : Bool :=
  f.identification && f.phototype && f.recommendedProgramme && f.sessionsDone && f.declarationOfArt104

/-- Source: DL 10/2015 [anexo] art. 105 n.º 2 (vigor 2021-07-28). The files must be kept in an organised archive
for five years, counted from `archiveStart` (the text gives no starting point). -/
def art105MustStillKeep (archiveStart today : Date) : Bool := decide (today ≤ addMonths archiveStart 60)

/-- Source: DL 10/2015 [anexo] art. 105 n.º 3 (vigor 2021-07-28). An incomplete file or an archive discarded too
soon is a light offence. -/
def art105Offence (f : PersonalFile) (archiveStart today : Date) (archiveDiscarded : Bool) : Option Gravity :=
  if !art105FileComplete f || (archiveDiscarded && art105MustStillKeep archiveStart today) then some .leve
  else none

/-! ## Art. 116, 136, 139: communications and closure -/

/-- Source: DL 10/2015 [anexo] art. 116 n.º 1, 2 (vigor 2021-07-28). Closure of the premises, and appointment or
change of technical manager, must be communicated to the DGAE through the Balcão do empreendedor within 60 days of
the occurrence; otherwise a light offence. -/
def art116Offence (occurrence : Date) (communicatedOn : Option Date) : Option Gravity :=
  match communicatedOn with
  | some c => if withinDays occurrence c 60 then none else some .leve
  | none => some .leve

/-- Source: DL 10/2015 [anexo] art. 136 n.º 1, 2, 3, 4 (vigor 2021-07-28). Closure of a restaurant or bar must be
communicated to the município and the DGAE within 60 days; where the opening had been communicated to or authorised
by the municipality it must also be communicated to it within the same period (n.º 2). The DGAE limb is satisfied
automatically in that case (n.º 3, read as above). Failure is a light offence. -/
def art136Offence (closure : Date) (toMunicipality toDgae : Option Date) (openingWithMunicipality : Bool) :
    Option Gravity :=
  let onTime (o : Option Date) := match o with | some c => withinDays closure c 60 | none => false
  let municipalityOk := onTime toMunicipality
  let dgaeOk := onTime toDgae || (openingWithMunicipality && municipalityOk)
  if municipalityOk && dgaeOk then none else some .leve

/-- Source: DL 10/2015 [anexo] art. 139 n.º 1, 2 (vigor 2021-07-28). Providers established in Portugal offering
non-sedentary restaurant or bar services must communicate cessation within 60 days; otherwise a light offence. -/
def art139Offence (establishedInPortugal nonSedentary : Bool) (cessation : Date) (communicatedOn : Option Date) :
    Option Gravity :=
  if establishedInPortugal && nonSedentary then
    match communicatedOn with
    | some c => if withinDays cessation c 60 then none else some .leve
    | none => some .leve
  else none

/-- Communication on the 60th day is in time, on the 61st it is late (example from 2026-01-01). -/
example : withinDays ⟨2026, 1, 1⟩ ⟨2026, 3, 2⟩ 60 = true ∧ withinDays ⟨2026, 1, 1⟩ ⟨2026, 3, 3⟩ 60 = false := by
  decide

/-! ## Art. 129 and 130: sanitary facilities of restaurants and bars -/

/-- Facts about an establishment for arts. 129 and 130. -/
structure Establishment where
  isRestaurantOrBar : Bool
  /-- Total area in hundredths of m2. -/
  totalAreaCentiares : Nat
  seats : Nat
  integratedInCommercialAreaOrTouristOrHousing : Bool
  /-- That area has reserved, equipped, adequate facilities for the establishment's staff. -/
  sharedAreaHasAdequateStaffFacilities : Bool
  /-- That area has common toilets meeting art. 130 n.º 1 and 2. -/
  sharedAreaHasCommonToiletsMeetingN1N2 : Bool
  publicToiletsMeetStaffRequirements : Bool
  takeawayOnly : Bool

/-- Source: DL 10/2015 [anexo] art. 129 n.º 3 (vigor 1900-01-01). Staff toilets and lockers are not compulsory in
establishments in a commercial, tourist or housing area with adequate reserved facilities, or of at most 150 m2 whose
public toilets meet the staff-toilet requirements. -/
def art129Exempt (e : Establishment) : Bool :=
  (e.integratedInCommercialAreaOrTouristOrHousing && e.sharedAreaHasAdequateStaffFacilities) ||
  (decide (e.totalAreaCentiares ≤ 15000) && e.publicToiletsMeetStaffRequirements)

/-- Source: DL 10/2015 [anexo] art. 129 n.º 1, 2, 3 (vigor 1900-01-01). Staff lockers are required in the service
area, and restaurants and bars need staff toilets separated from food-handling areas and, where possible, by sex,
unless exempt. -/
def art129Compliant (e : Establishment) (lockers staffToilets toiletsSeparatedFromFoodHandling
    toiletsSeparatedBySex sexSeparationPossible : Bool) : Bool :=
  art129Exempt e ||
    (lockers &&
      (!e.isRestaurantOrBar ||
        (staffToilets && toiletsSeparatedFromFoodHandling && (!sexSeparationPossible || toiletsSeparatedBySex))))

/-- The 150 m2 limit is inclusive: 150 m2 is exempt (given adequate public toilets), 150,01 m2 is not. -/
theorem art129_area_boundary (e : Establishment) (h1 : e.integratedInCommercialAreaOrTouristOrHousing = false)
    (h2 : e.publicToiletsMeetStaffRequirements = true) :
    (art129Exempt { e with totalAreaCentiares := 15000 } = true) ∧
    (art129Exempt { e with totalAreaCentiares := 15001 } = false) := by
  simp [art129Exempt, h1, h2]

/-- Facts about the customer toilets for art. 130. -/
structure CustomerToilets where
  insideEstablishment : Bool
  separatedFromDiningAndFoodHandling : Bool
  equippedAndKeptHygienic : Bool
  noDirectAccessFromServiceOrDiningOrBar : Bool
  isolatedFromOutside : Bool
  separatedBySex : Bool
  individualCubicles : Bool

/-- Source: DL 10/2015 [anexo] art. 130 n.º 4 (vigor 1900-01-01). Establishments with 30 seats or more must have
toilets separated by sex with individual cubicles. -/
def sexSeparationRequired (seats : Nat) : Bool := decide (30 ≤ seats)

/-- Source: DL 10/2015 [anexo] art. 130 n.º 5 (vigor 1900-01-01). Customer toilets are not required in
establishments in a commercial or tourist area whose common toilets meet n.º 1 and 2, nor in establishments serving
meals only for consumption outside. -/
def art130Exempt (e : Establishment) : Bool :=
  (e.integratedInCommercialAreaOrTouristOrHousing && e.sharedAreaHasCommonToiletsMeetingN1N2) || e.takeawayOnly

/-- Source: DL 10/2015 [anexo] art. 130 n.º 1, 2, 3, 4, 5 (vigor 1900-01-01). Customer toilets must be inside,
separated from the dining rooms and food handling, equipped and hygienic, without direct access from service,
dining or bar rooms, isolated from outside, and, from 30 seats, separated by sex with individual cubicles. -/
def art130Compliant (e : Establishment) (t : CustomerToilets) : Bool :=
  art130Exempt e ||
    (t.insideEstablishment && t.separatedFromDiningAndFoodHandling && t.equippedAndKeptHygienic &&
     t.noDirectAccessFromServiceOrDiningOrBar && t.isolatedFromOutside &&
     (!sexSeparationRequired e.seats || (t.separatedBySex && t.individualCubicles)))

theorem art130_threshold : sexSeparationRequired 29 = false ∧ sexSeparationRequired 30 = true := by decide

/-! ## Art. 133: capacity -/

/-- Source: DL 10/2015 [anexo] art. 133 c) (vigor 1900-01-01). Net customer area (hundredths of m2): service area
less compulsory corridors, reception, cloakroom and toilets. -/
def customerArea (serviceArea corridors reception cloakroom toilets : Nat) : Nat :=
  serviceArea - corridors - reception - cloakroom - toilets

/-- Source: DL 10/2015 [anexo] art. 133 a), b) (vigor 1900-01-01). Maximum number of places: 0,75 m2 per seated
place and 0,50 m2 per standing place, on the net areas (hundredths of m2) allotted to each. -/
def maxPlaces (seatedArea standingArea : Nat) : Nat := seatedArea / 75 + standingArea / 50

/-- Source: DL 10/2015 [anexo] art. 133 d) (vigor 1900-01-01). Dance rooms or spaces may not exceed 90 % of the net
customer area. -/
def danceAreaOk (danceArea customerArea : Nat) : Bool := decide (10 * danceArea ≤ 9 * customerArea)

/-- Standing places always fit at least as many as seated places on the same area. -/
theorem standing_ge_seated (a : Nat) : maxPlaces a 0 ≤ maxPlaces 0 a := by
  simp [maxPlaces]
  omega

/-- A larger area never gives fewer places. -/
theorem maxPlaces_mono (s s' t t' : Nat) (hs : s ≤ s') (ht : t ≤ t') : maxPlaces s t ≤ maxPlaces s' t' := by
  simp [maxPlaces]
  omega

/-! ## Art. 144, 146, 147: sanctions, enforcement, proceeds -/

/-- The accessory sanctions of art. 144 n.º 1 a) to e). -/
inductive AccessorySanction where
  | forfeitureOfGoods | lossOfSubsidies | activityBan | closure | suspensionOfAuthorisations
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [anexo] art. 144 n.º 1 (vigor 1900-01-01). Accessory sanctions may be applied only with
grave and very grave offences; the activity ban and closure may not exceed two years (24 months). The other three
have no stated maximum. -/
def sanctionAllowed (g : Gravity) (s : AccessorySanction) (months : Nat) : Bool :=
  (g == .grave || g == .muitoGrave) &&
    (match s with
      | .activityBan => decide (months ≤ 24)
      | .closure => decide (months ≤ 24)
      | _ => true)

/-- Source: DL 10/2015 [anexo] art. 144 n.º 2 (vigor 1900-01-01). The ban, closure and suspension (c, d, e) are
published by the authority at the offender's expense. -/
def sanctionPublicised (s : AccessorySanction) : Bool :=
  match s with
  | .activityBan | .closure | .suspensionOfAuthorisations => true
  | _ => false

/-- Source: DL 10/2015 [anexo] art. 144 n.º 3 (vigor 1900-01-01). Reopening after a closure sanction is subject to
the requirements for installing a new establishment. -/
def reopeningNeedsInstallationRequirements (s : AccessorySanction) : Bool := s == .closure

/-- No accessory sanction is available for a light offence. -/
theorem light_offence_no_accessory (s : AccessorySanction) (m : Nat) : sanctionAllowed .leve s m = false := by
  cases s <;> simp [sanctionAllowed]

/-- Authority that investigated the offence. -/
inductive Investigator where
  | asae | municipalChamber
  deriving DecidableEq, Repr

/-- Who applies the fine and accessory sanctions. -/
inductive Decider where
  | asaeInspectorGeneral | mayor
  deriving DecidableEq, Repr

/-- Source: DL 10/2015 [anexo] art. 146 n.º 1, 2 (vigor 1900-01-01). ASAE investigates, and the câmara municipal
where it is the competent authority; fines are applied by the ASAE inspector-general or the mayor accordingly. -/
def art146Decider : Investigator → Decider
  | .asae => .asaeInspectorGeneral
  | .municipalChamber => .mayor

/-- Source: DL 10/2015 [anexo] art. 146 n.º 5 (vigor 1900-01-01). Not providing information, or providing inexact or
incomplete information, to a request of the inspecting authorities is a grave offence. -/
def art146n5Offence (providedInfo : Bool) (exactAndComplete : Bool) : Option Gravity :=
  if providedInfo && exactAndComplete then none else some .grave

/-- Source: DL 10/2015 [anexo] art. 147 n.º 1, 2 (vigor 2021-07-28). The proceeds of fines imposed by the mayor go
90 % to the município and 10 % to the issuing entity (cents, municipality's share rounded down); the rest is shared
as the RJCE says (`none`). -/
def art147Split (d : Decider) (fine : Cents) : Option (Cents × Cents) :=
  match d with
  | .mayor => some (fine * 90 / 100, fine - fine * 90 / 100)
  | .asaeInspectorGeneral => none

/-- The mayor's split distributes the whole fine. -/
theorem art147_split_total (fine : Int) (a b : Int) (h : art147Split .mayor fine = some (a, b)) :
    a + b = fine := by
  simp only [art147Split, Option.some.injEq, Prod.mk.injEq] at h
  obtain ⟨h1, h2⟩ := h
  rw [← h1, ← h2]
  omega

/-! ## Art. 152-A: data retention -/

/-- Source: DL 10/2015 [anexo] art. 152-A (vigor 1900-01-01). Personal data collected that is unrelated to the
activity of the establishment must be deleted from the commercial-register database within 180 days of the
communication of cessation. -/
def art152ADeletionOnTime (unrelatedToActivity : Bool) (cessationCommunicated deletedOn : Date) : Bool :=
  !unrelatedToActivity || withinDays cessationCommunicated deletedOn 180

end Law.Acts.DL_10_2015.P002
