import Law.Common

/-!
# DL 66/2003 (civil aviation airworthiness: certification of organisations, products and aircraft)

## Articles formalized
DL 66/2003 [corpo] art. 2 (decidable definitions: aircraft, amateur-built aircraft, kinds of operation),
4 (30-day prior notice of structural changes), 8 (validity, revalidation, renewal of design/production organisation
certificates), 22 (validity of the type-certificate application; open-ended type certificate), 37 (two-year
airworthiness certificate and flight licence, 45-day request), 39 (export airworthiness certificate and certificate of
release to service for export), 41 (validity, revalidation, renewal of the maintenance-organisation approval
certificate), 42 (requirements for maintenance organisations; two-year record retention), 47 (accessory sanctions),
48 (precautionary seizure), 53 (entry into force).

Outside the batch, read from the DB: art. 46 (classification of the offences, needed for the letters cited by 47 and
48), art. 7 n.º 2 (the certificates art. 8 refers to), and DL 10/2004 art. 27 (preventive measures) for the finding.

## Modelling choices and readings
* Day arithmetic uses `Date.toDays`; "um ano" / "dois anos" are calendar years (`addYears`, 29 Feb clamped to 28 Feb
  in a common year).
* "no prazo mínimo de 30 dias imediatamente anteriores à data da sua caducidade" (art. 8 n.º 2, 41 n.º 2): the request
  must be made at least 30 days before expiry. A late request does not allow revalidation; the certificate lapses and
  only renewal (8 n.º 5, 41 n.º 3) remains.
* Art. 8 n.º 1 does not say from when a revalidated certificate runs; we follow art. 41 n.º 1 (from the end of the
  previous validity). Art. 8 n.º 6 does not say from when a renewed certificate runs; we follow 41 n.º 4 (from the
  date the requirements are met).
* Art. 8 n.º 3/4 and 41 n.º 5/6: when conditions are not maintained, whether to revalidate is INAC's judgment
  (`Bool`), and the period it grants is capped at one year (`revalidation_le_full`).
* Art. 37 n.º 2 "no prazo de 45 dias antes do termo": main reading "at least 45 days before" (as the "prazo mínimo"
  of 8 and 41); `art37_readings_differ` shows that the "within the last 45 days" reading gives opposite answers on
  concrete dates. Note, not a finding.
* Art. 2: o), p), q) can overlap (a remunerated specialised flight carrying cargo is both aerial work and commercial
  air transport, `operation_defs_overlap`); we give priority to q). Drafting note, no rule depends on it here.
* Art. 47/48 use the letters of art. 46, encoded as `Offence`.

## Notes (not findings)
* Art. 8 n.º 3 says "gravidade ou o número" and 41 n.º 5 "gravidade e o número" of non-conformities; both are INAC
  judgment, so the difference changes nothing in the model.
* Art. 47 n.º 2 a) allows suspension of a certificate for art. 46 n.º 2 a) ("certificados ... que não se encontrem
  válidos"): suspending an invalid certificate has little effect; harmless.
* Art. 47 n.º 3 (publicity under DL 10/2004 art. 13) is a permission with no condition beyond conviction: `Bool`.

## Findings
* `seizure_outlasts_max_suspension`: depends on the reading. For the offences of art. 46 n.º 2 d)
  and e), art. 48 a) allows the precautionary seizure of the certificate «até ao termo do processo
  contra-ordenacional e por prazo não superior a um ano», and art. 47 n.º 2 b) caps the accessory
  suspension at «até três meses».
  - a precautionary measure should not last longer than the sanction that it secures: here it can
    last four times the maximum sanction;
  - the two measures are of a different nature, and the seizure protects the safety and the proof
    while the proceedings last: its limit need not be that of the sanction. No defect.
  DL 10/2004 is not in the database, so whether it limits a precautionary measure, or deducts it
  from the sanction, was not checked.

## Left out
Art. 2 definitions with no decidable content (c-n, r-bb other than o-q), art. 39 n.º 5 (documents by complementary
regulation), art. 42 n.º 1/3/4 qualitative requirements (kept as `Bool` inputs).
-/

namespace Law.Acts.DL_66_2003.P007

open Law

/-! ## Date helpers -/

/-- Same day `n` years later; 29 February becomes 28 February in a common year. -/
def addYears (t : Date) (n : Nat) : Date :=
  let y := t.y + n
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- Earlier of two dates. -/
def dmin (a b : Date) : Date := if a ≤ b then a else b

/-- `request` is at least `k` days before `deadline`. -/
def atLeastBefore (k : Nat) (request deadline : Date) : Bool :=
  request.toDays + k ≤ deadline.toDays

theorem dmin_le_right (a b : Date) : dmin a b ≤ b := by
  unfold dmin
  split
  · assumption
  · show b.key ≤ b.key; exact Nat.le_refl _

/-! ## Art. 2 — definitions -/

/-- Source: DL 66/2003 [corpo] art. 2 a) (vigor 1900-01-01). «Aeronaves»: sustained by reactions of the air other than
against the ground surface, excluding ultralights and free-flight aircraft. -/
def isAeronave (airReactions groundEffectOnly ultralight freeFlight : Bool) : Bool :=
  airReactions && !groundEffectOnly && !ultralight && !freeFlight

/-- Source: DL 66/2003 [corpo] art. 2 b) (vigor 1900-01-01). Amateur-built: more than 50% built by non-professional
persons or organisations, non-profit, for own purposes and without commercial aim (`amateurWork` out of `totalWork`). -/
def isAmateurBuilt (amateurWork totalWork : Nat) (nonProfit ownPurposes noCommercialAim : Bool) : Bool :=
  decide (2 * amateurWork > totalWork) && nonProfit && ownPurposes && noCommercialAim

/-- A flight, as relevant to art. 2 o)-q), bb). -/
structure Flight where
  remunerated : Bool
  /-- q): carries passengers, cargo or mail. -/
  carriesPaxCargoMail : Bool
  /-- bb): specialised service defined by law (agriculture, aerial photography, ...). -/
  specialisedService : Bool

inductive OperationKind | commercialTransport | aerialWork | generalAviation
  deriving DecidableEq, Repr

/-- Source: DL 66/2003 [corpo] art. 2 o) p) q) bb) (vigor 1900-01-01). Kind of operation: commercial air transport
(remunerated carriage), aerial work (remunerated specialised service), otherwise general aviation; q) has priority. -/
def operationKind (f : Flight) : OperationKind :=
  if f.remunerated && f.carriesPaxCargoMail then .commercialTransport
  else if f.remunerated && f.specialisedService then .aerialWork
  else .generalAviation

/-- p) and q) overlap: the same flight satisfies both definitions. -/
theorem operation_defs_overlap :
    ∃ f : Flight, (f.remunerated && f.carriesPaxCargoMail) = true ∧
      (f.remunerated && f.specialisedService) = true :=
  ⟨⟨true, true, true⟩, rfl, rfl⟩

/-- Unremunerated flights are always general aviation. -/
theorem unremunerated_general (f : Flight) (h : f.remunerated = false) :
    operationKind f = .generalAviation := by
  simp [operationKind, h]

/-- Exactly half built by amateurs is not enough ("mais de 50%"). -/
theorem half_not_amateur (n : Nat) (a b c : Bool) : isAmateurBuilt n (2 * n) a b c = false := by
  simp [isAmateurBuilt]

/-! ## Art. 4 — notice of structural changes -/

inductive ChangeKind | name | seat | extraPremises | accountableManager | facilitiesAffectingScope | other
  deriving DecidableEq, Repr

/-- Source: DL 66/2003 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Changes that must be notified; the list is open
("nomeadamente"), so `other` counts when it is a structural change (judgment). -/
def mustNotify (k : ChangeKind) (structuralOther : Bool) : Bool :=
  match k with
  | .other => structuralOther
  | _ => true

/-- Source: DL 66/2003 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The notice to INAC complies when made at least 30 days
before the change. -/
def noticeCompliant (k : ChangeKind) (structuralOther : Bool) (notice change : Date) : Bool :=
  !mustNotify k structuralOther || atLeastBefore 30 notice change

/-- Source: DL 66/2003 [corpo] art. 4 n.º 3 (vigor 1900-01-01). During the change, if safety standards are not
maintained, the organisation may operate only if INAC so determines. -/
def mayOperateDuringChange (standardsMaintained inacAllows : Bool) : Bool :=
  standardsMaintained || inacAllows

/-! ## Art. 8 and 41 — organisation certificates -/

/-- Outcome of a revalidation request. -/
structure RevalCase where
  expiry : Date
  request : Date
  /-- Inspection shows the conditions of issue are maintained. -/
  conditionsMaintained : Bool
  /-- INAC's judgment on revalidating despite non-conformities (8 n.º 3, 41 n.º 5). -/
  inacRevalidatesAnyway : Bool
  /-- End date INAC fixes for a shorter revalidation (8 n.º 4, 41 n.º 6). -/
  reducedUntil : Date

/-- Common revalidation rule: request at least 30 days before expiry; full year from expiry if conditions are
maintained; else at INAC's discretion, for at most one year. `none` = not revalidated (lapses). -/
def revalidate (c : RevalCase) : Option Date :=
  if !atLeastBefore 30 c.request c.expiry then none
  else if c.conditionsMaintained then some (addYears c.expiry 1)
  else if c.inacRevalidatesAnyway then some (dmin c.reducedUntil (addYears c.expiry 1))
  else none

/-- Source: DL 66/2003 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Design/production organisation certificates (art. 7
n.º 2) are valid one year from issue. -/
def art8Expiry (issue : Date) : Date := addYears issue 1

/-- Source: DL 66/2003 [corpo] art. 8 n.º 1-4 (vigor 1900-01-01). Revalidation of design/production organisation
certificates: inspection requested at least 30 days before expiry, INAC discretion on non-conformities. -/
def art8Revalidation (c : RevalCase) : Option Date := revalidate c

/-- Source: DL 66/2003 [corpo] art. 8 n.º 5-6 (vigor 1900-01-01). A lapsed certificate is renewed only if all issue
requirements are met; it is then valid one year (from the date requirements are met, as in art. 41 n.º 4). -/
def art8Renewal (allRequirementsMet : Bool) (metOn : Date) : Option Date :=
  if allRequirementsMet then some (addYears metOn 1) else none

/-- Source: DL 66/2003 [corpo] art. 41 n.º 1 (vigor 1900-01-01). Maintenance approval certificate: one year from issue
or, when revalidated, from the end of the previous validity. -/
def art41Expiry (issue : Date) : Date := addYears issue 1

/-- Source: DL 66/2003 [corpo] art. 41 n.º 2, 5, 6 (vigor 1900-01-01). Revalidation of the maintenance approval
certificate: request at least 30 days before expiry, inspection, INAC discretion on non-conformities. -/
def art41Revalidation (c : RevalCase) : Option Date := revalidate c

/-- Source: DL 66/2003 [corpo] art. 41 n.º 3-4 (vigor 1900-01-01). Renewal of a lapsed certificate: all initial
requirements; valid one year from the date they are met. -/
def art41Renewal (allRequirementsMet : Bool) (metOn : Date) : Option Date :=
  if allRequirementsMet then some (addYears metOn 1) else none

/-- Source: DL 66/2003 [corpo] art. 41 n.º 7 (vigor 1900-01-01). The certificate is in force unless INAC has suspended
it (in whole or in part) while the conditions of issue are not met. -/
def art41InForce (expiry today : Date) (conditionsMet inacSuspends : Bool) : Bool :=
  decide (today ≤ expiry) && (conditionsMet || !inacSuspends)

/-- A revalidation never runs beyond one year after the previous expiry. -/
theorem revalidation_le_full (c : RevalCase) (d : Date) (h : revalidate c = some d) :
    d ≤ addYears c.expiry 1 := by
  unfold revalidate at h
  split at h
  · cases h
  · split at h
    · cases h; show (addYears c.expiry 1).key ≤ (addYears c.expiry 1).key; exact Nat.le_refl _
    · split at h
      · cases h; exact dmin_le_right _ _
      · cases h

/-- A request made less than 30 days before expiry cannot lead to revalidation. -/
theorem late_request_lapses (c : RevalCase) (h : c.request.toDays + 30 > c.expiry.toDays) :
    revalidate c = none := by
  have : atLeastBefore 30 c.request c.expiry = false := by
    simp [atLeastBefore]; omega
  simp [revalidate, this]

/-! ## Art. 22 — type certificate -/

inductive ProductKind | turbineAircraft | largeHelicopter | other
  deriving DecidableEq, Repr

/-- Source: DL 66/2003 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Validity of the type-certificate application: five
years for turbine-engined aircraft or large helicopters, three years for other products. -/
def applicationYears : ProductKind → Nat
  | .turbineAircraft | .largeHelicopter => 5
  | .other => 3

/-- Source: DL 66/2003 [corpo] art. 22 n.º 1-2 (vigor 1900-01-01). End of validity of the application; INAC may extend
it (strictly necessary period) if the applicant shows it needs longer for development and tests. -/
def applicationValidUntil (k : ProductKind) (filed : Date) (needsMore inacAuthorises : Bool)
    (extendedTo : Date) : Date :=
  let base := addYears filed (applicationYears k)
  if needsMore && inacAuthorises && decide (base ≤ extendedTo) then extendedTo else base

/-- Source: DL 66/2003 [corpo] art. 22 n.º 3-4 (vigor 1900-01-01). The type certificate has no time limit: it is in
force unless suspended for safety or cancelled, and any change to its content requires a replacement certificate. -/
def typeCertInForce (suspended cancelled contentChangedWithoutReplacement : Bool) : Bool :=
  !suspended && !cancelled && !contentChangedWithoutReplacement

/-- An extension never shortens the application's validity. -/
theorem extension_not_shorter (k : ProductKind) (f e : Date) (a b : Bool) :
    addYears f (applicationYears k) ≤ applicationValidUntil k f a b e := by
  unfold applicationValidUntil
  simp only
  split
  · rename_i h; simp at h; exact h.2
  · show (addYears f (applicationYears k)).key ≤ (addYears f (applicationYears k)).key
    exact Nat.le_refl _

/-! ## Art. 37 — airworthiness certificate and flight licence -/

/-- Source: DL 66/2003 [corpo] art. 37 n.º 1 (vigor 1900-01-01). The airworthiness certificate and flight licence are
valid for two years; revalidation requires an inspection by INAC technicians. -/
def art37Expiry (issue : Date) : Date := addYears issue 2

/-- Source: DL 66/2003 [corpo] art. 37 n.º 2 (vigor 1900-01-01). The certificate lapses at the end of its validity
unless the owner or operator requested revalidation at least 45 days before (main reading). -/
def art37Lapses (request : Option Date) (expiry : Date) : Bool :=
  match request with
  | none => true
  | some r => !atLeastBefore 45 r expiry

/-- Alternative reading of art. 37 n.º 2: the request must fall within the last 45 days before expiry. -/
def art37LapsesWindow (request : Option Date) (expiry : Date) : Bool :=
  match request with
  | none => true
  | some r => !(decide (r.toDays ≤ expiry.toDays) && decide (expiry.toDays ≤ r.toDays + 45))

/-- The two readings give opposite answers: 10 days before and 100 days before expiry. -/
theorem art37_readings_differ :
    art37Lapses (some ⟨2025, 6, 21⟩) ⟨2025, 7, 1⟩ = true ∧
    art37LapsesWindow (some ⟨2025, 6, 21⟩) ⟨2025, 7, 1⟩ = false ∧
    art37Lapses (some ⟨2025, 3, 23⟩) ⟨2025, 7, 1⟩ = false ∧
    art37LapsesWindow (some ⟨2025, 3, 23⟩) ⟨2025, 7, 1⟩ = true := by decide

/-! ## Art. 39 — export -/

/-- An aircraft presented for an export airworthiness certificate. -/
structure ExportAircraft where
  conformsTypeDesignAcceptedByImporter : Bool
  isNew : Bool
  /-- n.º 3 b): produced in accordance with art. 13 to 15 (new aircraft). -/
  producedPerArt13to15 : Bool
  /-- n.º 3 c): holds a valid airworthiness certificate or meets the conditions for one (used aircraft). -/
  validCoAOrConditions : Bool
  meetsImporterAdditional : Bool
  /-- n.º 4: declaration of acceptance by the importing country's authority. -/
  importerAcceptance : Bool

/-- Source: DL 66/2003 [corpo] art. 39 n.º 3-4 (vigor 1900-01-01). INAC issues the export airworthiness certificate
when all requirements of n.º 3 hold (b for new, c for used aircraft), or otherwise with the importer's acceptance. -/
def exportCoAIssuable (a : ExportAircraft) : Bool :=
  (a.conformsTypeDesignAcceptedByImporter &&
    (if a.isNew then a.producedPerArt13to15 else a.validCoAOrConditions) &&
    a.meetsImporterAdditional) || a.importerAcceptance

/-- Source: DL 66/2003 [corpo] art. 39 n.º 6 (vigor 1900-01-01). Export airworthiness certificates are valid 30 days
(last day of validity: issue + 30). -/
def exportCoAValidUntil (issue : Date) : Date := issue.addDays 30

/-- Source: DL 66/2003 [corpo] art. 39 n.º 1 b), 7 (vigor 1900-01-01). Production or maintenance organisations issue a
certificate of release to service for export of non-aircraft items if issued per airworthiness requirements and the
importer's additional requirements are met. -/
def exportCRSIssuable (certifiedOrg perAirworthinessReqs meetsImporterAdditional : Bool) : Bool :=
  certifiedOrg && perAirworthinessReqs && meetsImporterAdditional

/-- Source: DL 66/2003 [corpo] art. 39 n.º 8 (vigor 1900-01-01). Holder's obligations after issue: documents to the
importer's authority, assembly and test-flight instructions if exported disassembled, packing, removal of temporary
installations. -/
def exportHolderCompliant (docsSupplied disassembled assemblyInstrSupplied packed tempRemoved : Bool) : Bool :=
  docsSupplied && (!disassembled || assemblyInstrSupplied) && packed && tempRemoved

/-- With the importer's acceptance, n.º 4 overrides every n.º 3 requirement. -/
theorem acceptance_suffices (a : ExportAircraft) (h : a.importerAcceptance = true) :
    exportCoAIssuable a = true := by
  simp [exportCoAIssuable, h]

/-! ## Art. 42 — maintenance organisations -/

/-- Source: DL 66/2003 [corpo] art. 42 n.º 2-5 (vigor 1900-01-01). Requirements for a maintenance organisation
approval: maintenance and quality sectors, adequate resources and staff (judgment), and the required documents. -/
def art42RequirementsMet (maintenanceSector qualitySector adequateResources accountableManagerOk
    managersQualified certifyingStaffLicensed mechanicsQualified moe techDocs records occurrenceLog : Bool) : Bool :=
  maintenanceSector && qualitySector && adequateResources && accountableManagerOk && managersQualified &&
    certifyingStaffLicensed && mechanicsQualified && moe && techDocs && records && occurrenceLog

/-- Source: DL 66/2003 [corpo] art. 42 n.º 5 c) (vigor 1900-01-01). Maintenance records must still be kept on `today`
if fewer than two years have passed since the certificate of release to service (minimum period). -/
def mustKeepRecord (crsDate today : Date) : Bool := decide (today < addYears crsDate 2)

/-! ## Art. 46 (outside batch), 47, 48 — offences and sanctions -/

/-- Source: DL 66/2003 [corpo] art. 46 n.º 1-3 (vigor 2004-08-24). Letters of the very serious (n.º 1), serious
(n.º 2) and minor (n.º 3) offences. -/
inductive Offence
  | vg (l : Char)  -- n.º 1 a)-n)
  | g (l : Char)   -- n.º 2 a)-g)
  | l (l : Char)   -- n.º 3 a)-c)
  deriving DecidableEq, Repr

/-- Source: DL 66/2003 [corpo] art. 47 n.º 1-2 (vigor 2004-08-24). Maximum accessory suspension (months) of the
certificate, authorisation or approval: 24 for n.º 1 d)-f), 12 for n.º 2 a) b), 3 for n.º 2 d) e); none otherwise. -/
def maxSuspensionMonths : Offence → Option Nat
  | .vg 'd' | .vg 'e' | .vg 'f' => some 24
  | .g 'a' | .g 'b' => some 12
  | .g 'd' | .g 'e' => some 3
  | _ => none

/-- Source: DL 66/2003 [corpo] art. 47 n.º 3 (vigor 2004-08-24). Conviction may be published (DL 10/2004 art. 13):
INAC's choice. -/
def mayPublish (convicted inacDecides : Bool) : Bool := convicted && inacDecides

/-- Source: DL 66/2003 [corpo] art. 48 (vigor 1900-01-01). Maximum precautionary seizure: until the end of the
proceedings and at most one year (12 months). -/
def maxSeizureMonths : Nat := 12

/-- Source: DL 66/2003 [corpo] art. 48 a) (vigor 1900-01-01). Offences allowing precautionary seizure of the
certificate, authorisation or approval: art. 46 n.º 1 d)-f), n.º 2 a), b), d), e). -/
def certSeizable : Offence → Bool
  | .vg 'd' | .vg 'e' | .vg 'f' | .g 'a' | .g 'b' | .g 'd' | .g 'e' => true
  | _ => false

/-- Source: DL 66/2003 [corpo] art. 48 b) (vigor 1900-01-01). Offences allowing precautionary seizure of the aircraft:
art. 46 n.º 1 d), h), i), n.º 2 c). -/
def aircraftSeizable : Offence → Bool
  | .vg 'd' | .vg 'h' | .vg 'i' | .g 'c' => true
  | _ => false

/-- Source: DL 66/2003 [corpo] art. 48 (vigor 1900-01-01). Months of certificate seizure allowed: the shorter of the
time to the end of the proceedings and one year, only for the offences of a). -/
def certSeizureMonths (o : Offence) (monthsToEndOfProceedings : Nat) : Nat :=
  if certSeizable o then min monthsToEndOfProceedings maxSeizureMonths else 0

/-- Consistency: every offence allowing seizure of the certificate also carries an accessory suspension. -/
theorem seizable_has_suspension (o : Offence) (h : certSeizable o = true) :
    maxSuspensionMonths o ≠ none := by
  unfold certSeizable at h
  split at h <;> simp_all [maxSuspensionMonths]

/-- Finding that depends on the reading: for art. 46 n.º 2 d) and e) the precautionary seizure (up
to 12 months) can last four times the maximum accessory suspension (3 months). No defect if the two,
of a different nature, need not have the same limit. -/
theorem seizure_outlasts_max_suspension :
    ∀ o ∈ [Offence.g 'd', Offence.g 'e'],
      maxSuspensionMonths o = some 3 ∧ certSeizureMonths o 12 = 12 ∧ 4 * 3 ≤ certSeizureMonths o 12 := by
  decide

/-- For the very serious offences d)-f) the seizure stays within the suspension cap. -/
theorem seizure_within_cap_vg (n : Nat) :
    ∀ o ∈ [Offence.vg 'd', Offence.vg 'e', Offence.vg 'f'], certSeizureMonths o n ≤ 24 := by
  intro o ho
  simp at ho
  rcases ho with rfl | rfl | rfl <;> simp [certSeizureMonths, certSeizable, maxSeizureMonths] <;> omega

/-! ## Art. 53 — entry into force -/

/-- Publication date of DL 66/2003 (Diário da República n.º 82/2003, Série I-A, as shown by the DB header). -/
def publication : Date := ⟨2003, 4, 7⟩

/-- Source: DL 66/2003 [corpo] art. 53 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2003, 5, 7⟩ := by decide +kernel

end Law.Acts.DL_66_2003.P007
