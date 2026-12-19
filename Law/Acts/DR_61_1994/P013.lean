import Law.Common

/-!
# DR 61/1994 (Regulamento do Decreto-Lei n.º 15/93, estupefacientes, psicotrópicos e precursores), selected articles

## Articles formalized
* 5: INFARMED decision within 60 days; grant only if founded on national needs (or a convention exception).
* 8: generic authorizations valid one year, tacitly renewed unless INFARMED speaks up to 90 days before the end;
  specific authorizations at most one year; notification within 10 days; intransmissibility.
* 9: continuation request within 60 days of the triggering event, rejected if late; automatic lapse on a prohibition
  portaria.
* 10: revocation when the requirements of arts. 5 n.º 2, 7 and 8 n.º 1 cease.
* 14: cultivation surplus tolerated up to 10 % if reported within 15 days; imputation on next year's quantity.
* 15: application deadline 31 October for the following year; table II-A manufacture only for research; industrial use
  of tables I, II-B, II-C only with proof of appropriate techniques.
* 20: delivery modes; prior police communication for table I transports over 1 kg, three days ahead; three-year
  retention of requisitions.
* 23: import of cannabis seeds not for sowing (germination below 10 %, at most 15 % hemp seed, 12 months, 30 days).
* 27, 28: prescription requirement; refusal grounds (wrong model, doubts, more than 10 days, already dispensed);
  three-year retention.
* 30: duplicates sent to INFARMED by day 8 of the following month.
* 31: record retention 5 years (manufacturers of tables I, II, IV) or 3 years, from the last entry.
* 34: special register closed on 31 December; communication within 10 days of art. 17 DL 15/93 supplies.
* 35, 49, 52-B: loss/theft reports within 24 hours.
* 39: infringements communicated within 24 hours.
* 41: annual report by 31 January; quarterly reports within 15 days of quarter end.
* 46: licence decision within 60 days; refusal grounds; changes reported within 10 days.
* 48, 48-A: annual communication by 31 March of the following year; three-year retention; operator registration before
  activity, new registration within 10 days of a change, valid three years.
* 53: changes communicated to the DGC within 30 days.
* 68: use for a different purpose is a "contraordenação económica grave" (RJCE); accessory interdiction 1-3 years.

## Modelling choices and readings
* Periods are counted as plain calendar days on day numbers (`Nat`, e.g. `Date.toDays`); the statute does not say
  whether CPA counting (business days, transfer to the next working day) applies, so that is left to the caller.
  "Até 90 dias antes do termo" is read inclusively (day `expiry - 90` still counts); "nos 60 dias seguintes" means
  the event day plus 60 days, inclusive.
* Judgment facts ("necessidades do País", "fundadas dúvidas", "motivos razoáveis", "domínio de técnicas apropriadas")
  are `Bool` inputs.
* 24-hour periods are in hours from knowledge/verification of the fact.
* Quantities and percentages: integer units; "não superiores a 10 %" is `100 * excess ≤ 10 * authorized`; "inferior a
  10 %" is strict; "percentagem máxima de 15 %" is inclusive.
* 68: the coima amounts for a "grave" economic offence are in the RJCE, not read here; only the classification and the
  accessory-sanction bounds are encoded.

## Results
* `application_decided_before_year`: an application filed on 31 October and decided on day 60 is decided before
  1 January of the year it refers to, for every year (arts. 15 n.º 1 and 5 n.º 1 fit together).
* `continuation_cliff`, `surplus_cliff`, `hemp_boundary`, `germination_boundary`, `prescription_cliff`: exact edges.
* `retention_manufacturer_longer`: art. 31 n.º 3 never yields less than n.º 4.
* `q4_report_before_annual`: the fourth-quarter report (art. 41 n.º 3) falls due before the annual report (n.º 1).
* `specific_never_longer_than_generic`.

## Findings
None.

## Notes (drafting, not findings)
* 46 n.º 4 refers to information supplied "em conformidade com o número anterior" (n.º 3, refusal grounds); the
  information is supplied under n.º 1. Read as n.º 1.
* 48 n.º 3 names "o responsável referido na alínea d) do n.º 1 do artigo 46.º"; the responsible person is in
  alínea b) (alínea d) is production capacity). 48 n.º 5 sets retention for "os registos a que se reporta o n.º 1",
  but n.º 1 is revoked in the DB; read as the records of n.º 3. 49 n.º 3 speaks of the activity records "a que se
  refere o n.º 1 do artigo 48.º-A", which is the operator registration. All read purposively.
* 52-B n.º 2 says "de imediato ... no prazo de vinte e quatro horas" (and "devem participam", a typo): same 24-hour
  cap as 35 and 49 n.º 3.

## Left out
Lists of documents to accompany applications (15 n.º 4, 23 n.º 1, 46 n.º 1, 53 n.º 1) beyond completeness flags,
the content of reports and registers, competences and publication of revocation orders, and the remissions to
DL 15/93 (5 n.º 3, 9 n.º 3, 14 n.º 3-4). Art. 65 is triaged as reference-only.
-/

namespace Law.Acts.DR_61_1994.P013

open Law

/-! ## Article 5 -/

/-- Source: DR 61/1994 [corpo] art. 5 n.º 1 (vigor 2009-11-11). The INFARMED president decides on authorization,
revocation or suspension within 60 days. -/
def decisionPeriodDays : Nat := 60

/-- Source: DR 61/1994 [corpo] art. 5 n.º 1 (vigor 2009-11-11). Whether a decision on `decided` for a procedure
started on `start` (day numbers) is within the 60-day period. -/
def decisionTimely (start decided : Nat) : Bool := decided ≤ start + decisionPeriodDays

/-- Source: DR 61/1994 [corpo] art. 5 n.º 2 (vigor 2009-11-11). An authorization may only be granted if founded on
national needs (medical, veterinary, scientific and didactic interests prevailing), save the exceptions of the
conventions of art. 3. -/
def mayGrant (foundedOnNationalNeeds conventionException : Bool) : Bool :=
  foundedOnNationalNeeds || conventionException

/-! ## Article 8 -/

/-- Kind of authorization (art. 8 n.º 2 and 3). -/
inductive AuthKind | generic | specific
  deriving DecidableEq, Repr

/-- Source: DR 61/1994 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Authorizations are intransmissible: only the holder
may use them. -/
def mayUse (isHolder : Bool) : Bool := isHolder

/-- Source: DR 61/1994 [corpo] art. 8 n.º 2 (vigor 1900-01-01). A generic authorization (one year) is renewed for an
equal period unless INFARMED said something at the latest 90 days before its end. `infarmedNotice` is the day of
INFARMED's pronouncement, if any. -/
def genericRenewed (expiry : Nat) (infarmedNotice : Option Nat) : Bool :=
  match infarmedNotice with
  | none => true
  | some n => !(n + 90 ≤ expiry)

/-- Source: DR 61/1994 [corpo] art. 8 n.º 2 e 3 (vigor 1900-01-01). Maximum validity in months: generic authorizations
are valid one year; specific ones for the period fixed in the order, not exceeding one year. -/
def maxValidityMonths : AuthKind → Nat
  | .generic => 12
  | .specific => 12

/-- Source: DR 61/1994 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Whether the period fixed for a specific authorization
is lawful (at most one year). -/
def specificPeriodLawful (months : Nat) : Bool := months ≤ 12

/-- Source: DR 61/1994 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The authorization order on a first application
(art. 5 n.º 3) is notified within 10 days of its issue. -/
def notificationTimely (issued notified : Nat) : Bool := notified ≤ issued + 10

theorem specific_never_longer_than_generic (k : AuthKind) :
    maxValidityMonths k ≤ maxValidityMonths .generic := by cases k <;> decide

/-- A pronouncement exactly 90 days before the end blocks renewal; one day later it does not. -/
theorem renewal_edge (e : Nat) :
    genericRenewed (e + 90) (some e) = false ∧ genericRenewed (e + 90) (some (e + 1)) = true := by
  simp [genericRenewed]

/-! ## Article 9 -/

/-- Source: DR 61/1994 [corpo] art. 9 n.º 1 (vigor 1900-01-01). A request to continue an authorized activity
(change of firm, death or replacement of the holder or legal representative) must be filed within the 60 days after
the event; a late request is rejected. -/
def continuationAdmissible (event filed : Nat) : Bool := event ≤ filed && filed ≤ event + 60

/-- Source: DR 61/1994 [corpo] art. 9 n.º 2 (vigor 1900-01-01). An authorization lapses automatically when a portaria
prohibiting the activity is published. -/
def lapsed (prohibitionPublished : Bool) : Bool := prohibitionPublished

theorem continuation_cliff (e : Nat) :
    continuationAdmissible e (e + 60) = true ∧ continuationAdmissible e (e + 61) = false := by
  simp [continuationAdmissible]

/-! ## Article 10 -/

/-- Source: DR 61/1994 [corpo] art. 10 n.º 1 (vigor 1900-01-01). The authorization is revoked as soon as the
requirements of art. 5 n.º 2 (national needs), art. 7 (suitability) or art. 8 n.º 1 (non-transfer) cease to hold. -/
def mustRevoke (nationalNeedsHold suitabilityHolds notTransferred : Bool) : Bool :=
  !(nationalNeedsHold && suitabilityHolds && notTransferred)

/-! ## Article 14 -/

/-- Source: DR 61/1994 [corpo] art. 14 n.º 1 (vigor 2009-11-11). A cultivation surplus is tolerable if not above 10 %
of the authorized quantity and reported to INFARMED within 15 days of being ascertained. -/
def surplusTolerated (authorized surplus ascertained reported : Nat) : Bool :=
  100 * surplus ≤ 10 * authorized && ascertained ≤ reported && reported ≤ ascertained + 15

/-- Source: DR 61/1994 [corpo] art. 14 n.º 2 (vigor 2009-11-11). Surpluses are imputed on the quantity to produce in
the following year. -/
def nextYearQuantity (nextAuthorized surplus : Nat) : Nat := nextAuthorized - surplus

/-- Source: DR 61/1994 [corpo] art. 14 n.º 3 (vigor 2009-11-11). INFARMED orders seizure of surpluses that are not
tolerated. -/
def surplusSeized (authorized surplus ascertained reported : Nat) : Bool :=
  0 < surplus && !surplusTolerated authorized surplus ascertained reported

theorem surplus_cliff (r : Nat) :
    surplusTolerated 100 10 r r = true ∧ surplusTolerated 100 11 r r = false := by
  simp [surplusTolerated]

/-! ## Article 15 -/

/-- Source: DR 61/1994 [corpo] art. 15 n.º 1 e 2 (vigor 1900-01-01). A first-time application for extraction or
manufacture for year `y` must be filed by 31 October of year `y - 1`. -/
def applicationDeadline (y : Nat) : Date := ⟨y - 1, 10, 31⟩

/-- Source: DR 61/1994 [corpo] art. 15 n.º 1 e 2 (vigor 1900-01-01). Whether an application filed on `filed` for year
`y` is timely. -/
def applicationTimely (y : Nat) (filed : Date) : Bool := decide (filed ≤ applicationDeadline y)

/-- Purposes for which manufacture may be sought. -/
inductive Purpose | medical | veterinary | research | industrialOther
  deriving DecidableEq, Repr

/-- Tables of DL 15/93 relevant to arts. 15 and 20. -/
inductive Table | I | IIA | IIB | IIC | III | IV
  deriving DecidableEq, Repr

/-- Source: DR 61/1994 [corpo] art. 15 n.º 3 e 6 (vigor 1900-01-01). Purpose test: table II-A only for scientific
research; industrial use of tables I, II-B, II-C for non-medical/scientific purposes only if the applicant shows
appropriate techniques preventing abuse, harm or recovery. -/
def purposeAllowed (t : Table) (p : Purpose) (showsTechniques : Bool) : Bool :=
  match t, p with
  | .IIA, .research => true
  | .IIA, _ => false
  | .I, .industrialOther | .IIB, .industrialOther | .IIC, .industrialOther => showsTechniques
  | _, _ => true

/-- An application filed on the last day (31 October) and decided on the 60th day (art. 5 n.º 1) is decided before
1 January of the year it refers to, for every year. -/
theorem application_decided_before_year (y : Nat) :
    (Date.mk y 10 31).toDays + decisionPeriodDays < (Date.mk (y + 1) 1 1).toDays := by
  simp [Date.toDays, decisionPeriodDays]

/-! ## Article 20 -/

/-- Source: DR 61/1994 [corpo] art. 20 n.º 2 e 4 (vigor 1900-01-01). Transport of table I substances above 1 kg
(quantities in grams) needs prior written communication to the police, with three days' notice. Returns whether
the transport is in order given the communication day (if any) and the transport day. -/
def transportInOrder (t : Table) (grams : Nat) (communicated : Option Nat) (transport : Nat) : Bool :=
  if t = .I && grams > 1000 then
    match communicated with
    | none => false
    | some c => c + 3 ≤ transport
  else true

/-- Source: DR 61/1994 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Delivery of tables I-IV (except II-A) only in person
(with identification noted) or through a transport agency or private mail. -/
def deliveryAllowed (t : Table) (inPersonWithId viaCarrier : Bool) : Bool :=
  t = .IIA || inPersonWithId || viaCarrier

/-- Source: DR 61/1994 [corpo] art. 20 n.º 5 (vigor 1900-01-01). Requisitions (and carrier receipts) are kept three
years by the supplier; the requisitioner keeps the copy for the same period. -/
def requisitionRetentionYears : Nat := 3

/-! ## Article 23 -/

/-- Source: DR 61/1994 [corpo] art. 23 n.º 4 b) i) (vigor 2004-05-05). Germination reduced to zero or below 10 %
(percentages in whole units). -/
def germinationOk (germinationPct : Nat) : Bool := germinationPct < 10

/-- Source: DR 61/1994 [corpo] art. 23 n.º 4 b) ii) (vigor 2004-05-05). Feed mixture with at most 15 % hemp seed of
the total. -/
def mixtureOk (hemp total : Nat) : Bool := 100 * hemp ≤ 15 * total

/-- Source: DR 61/1994 [corpo] art. 23 n.º 5 e 6 (vigor 2004-05-05). The rendering operation must take place within
12 months of the import certificate, and the proof be delivered to INFARMED within 30 days of the operation.
Months are counted as calendar month indices. -/
def seedObligationsMet (certMonth opMonth : Nat) (opDay proofDay : Nat) : Bool :=
  certMonth ≤ opMonth && opMonth ≤ certMonth + 12 && opDay ≤ proofDay && proofDay ≤ opDay + 30

theorem germination_boundary : germinationOk 9 = true ∧ germinationOk 10 = false := by decide

theorem hemp_boundary : mixtureOk 15 100 = true ∧ mixtureOk 16 100 = false := by decide

/-! ## Articles 27 and 28 -/

/-- Source: DR 61/1994 [corpo] art. 27 n.º 1 (vigor 2009-11-11). Tables I and II may be supplied to the public for
treatment only on a medical or veterinary prescription. -/
def supplyRequiresPrescription (t : Table) : Bool :=
  match t with
  | .I | .IIA | .IIB | .IIC => true
  | _ => false

/-- Source: DR 61/1994 [corpo] art. 27 n.º 4 (vigor 2009-11-11). The prescriber keeps the stub for three years. -/
def stubRetentionYears : Nat := 3

/-- Source: DR 61/1994 [corpo] art. 28 n.º 3 (vigor 2009-11-11). The pharmacist refuses to dispense if the
prescription is not of the approved model, there are well-founded doubts on authenticity, more than 10 days have
passed since issue, or it was already dispensed. -/
def mustRefuse (approvedModel foundedDoubts : Bool) (issued today : Nat) (alreadyDispensed : Bool) : Bool :=
  !approvedModel || foundedDoubts || today > issued + 10 || alreadyDispensed

/-- Source: DR 61/1994 [corpo] art. 28 n.º 5 (vigor 2009-11-11). Pharmacies keep duplicates three years. -/
def pharmacyDuplicateRetentionYears : Nat := 3

theorem prescription_cliff (i : Nat) :
    mustRefuse true false i (i + 10) false = false ∧ mustRefuse true false i (i + 11) false = true := by
  simp [mustRefuse]

/-! ## Article 30 -/

/-- Source: DR 61/1994 [corpo] art. 30 n.º 3 (vigor 2009-11-11). Duplicates of prescriptions dispensed in month `m`
of year `y` are sent to INFARMED by day 8 of the following month. -/
def duplicatesDeadline (y m : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, 8⟩ else ⟨y, m + 1, 8⟩

/-! ## Article 31 -/

/-- Source: DR 61/1994 [corpo] art. 31 n.º 3 e 4 (vigor 1900-01-01). Retention of registers from the last entry: five
years for entities authorized to manufacture tables I, II or IV; three years otherwise. -/
def registerRetentionYears (manufacturerOfI_II_IV : Bool) : Nat :=
  if manufacturerOfI_II_IV then 5 else 3

theorem retention_manufacturer_longer (b : Bool) :
    registerRetentionYears false ≤ registerRetentionYears b := by cases b <;> decide

/-! ## Article 34 -/

/-- Source: DR 61/1994 [corpo] art. 34 n.º 1 (vigor 2009-11-11). The special register of year `y` is closed on
31 December. -/
def registerClosing (y : Nat) : Date := ⟨y, 12, 31⟩

/-- Source: DR 61/1994 [corpo] art. 34 n.º 3 (vigor 2009-11-11). Supplies under art. 17 DL 15/93 are communicated to
INFARMED within 10 days. -/
def art17CommunicationTimely (supplied communicated : Nat) : Bool := communicated ≤ supplied + 10

/-! ## Articles 35, 39, 49, 52-B: 24-hour reports -/

/-- Source: DR 61/1994 [corpo] art. 35 (vigor 2009-11-11). Theft, loss or destruction of registers and prescription
books is reported in writing to the local police, the PJ and INFARMED within 24 hours of knowledge (hours). -/
def registerLossReportTimely (knownHour reportHour : Nat) : Bool := reportHour ≤ knownHour + 24

/-- Source: DR 61/1994 [corpo] art. 39 n.º 4 (vigor 1900-01-01). Infringements detected in an inspection are
communicated to the competent authorities within 24 hours of verification. -/
def infringementCommunicationTimely (verifiedHour commHour : Nat) : Bool := commHour ≤ verifiedHour + 24

/-- Source: DR 61/1994 [corpo] art. 49 n.º 3 (vigor 2009-11-11). Theft, loss or disappearance of scheduled
substances (categories 1-3) is reported to police, PJ and DGAE at once, not beyond 24 hours of finding it. -/
def precursorLossReportTimely (foundHour reportHour : Nat) : Bool := reportHour ≤ foundHour + 24

/-- Source: DR 61/1994 [corpo] art. 52-B n.º 2 (vigor 2009-11-11). Same for operators in external trade, reporting
to police, PJ and DGAIEC within 24 hours. -/
def externalTradeLossReportTimely (foundHour reportHour : Nat) : Bool := reportHour ≤ foundHour + 24

/-! ## Article 41 -/

/-- Source: DR 61/1994 [corpo] art. 41 n.º 1 e 2 (vigor 2009-11-11). The annual report for year `y` is due by
31 January of `y + 1`. -/
def annualReportDeadline (y : Nat) : Date := ⟨y + 1, 1, 31⟩

/-- Source: DR 61/1994 [corpo] art. 41 n.º 3 e 5 (vigor 2009-11-11). Quarterly reports (manufacturers of tables I,
II-B, II-C) and pharmacies' register copies are due within 15 days after the end of quarter `q` (1-4) of year `y`. -/
def quarterlyDeadline (y q : Nat) : Date :=
  match q with
  | 1 => ⟨y, 4, 15⟩
  | 2 => ⟨y, 7, 15⟩
  | 3 => ⟨y, 10, 15⟩
  | _ => ⟨y + 1, 1, 15⟩

theorem q4_report_before_annual (y : Nat) : quarterlyDeadline y 4 < annualReportDeadline y := by
  show (y + 1) * 10000 + 1 * 100 + 15 < (y + 1) * 10000 + 1 * 100 + 31
  omega

/-! ## Article 46 -/

/-- Source: DR 61/1994 [corpo] art. 46 n.º 2 (vigor 2009-11-11). The licence decision is taken within 60 days of the
application. -/
def licenceDecisionTimely (filed decided : Nat) : Bool := decided ≤ filed + 60

/-- Source: DR 61/1994 [corpo] art. 46 n.º 3 (vigor 2009-11-11). The licence is refused if the n.º 1 elements are not
complete or there are reasonable grounds to suspect diversion to illicit manufacture. -/
def licenceRefused (elementsComplete reasonableSuspicion : Bool) : Bool :=
  !elementsComplete || reasonableSuspicion

/-- Source: DR 61/1994 [corpo] art. 46 n.º 4 (vigor 2009-11-11). Changes to the information supplied are reported to
the DGAE within 10 days. -/
def licenceChangeReportTimely (changed reported : Nat) : Bool := reported ≤ changed + 10

/-! ## Articles 48 and 48-A -/

/-- Source: DR 61/1994 [corpo] art. 48 n.º 3 (vigor 2009-11-11). The annual communication on year `y` is due to the
DGAE by 31 March of `y + 1`. -/
def annualCommunicationDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DR 61/1994 [corpo] art. 48 n.º 5 (vigor 2009-11-11). Activity records are kept three years. -/
def activityRecordRetentionYears : Nat := 3

/-- Source: DR 61/1994 [corpo] art. 48-A n.º 2, 3 e 4 (vigor 2009-11-11). Operator registration for categories 2 and 3:
producers, manufacturers and processors must register before starting; a change requires a new registration within
10 days; the registration is valid three years (`expiry`, see `operatorRegistrationExpiry`). Returns whether the
operator is in order on `today`. -/
def operatorRegistrationInOrder (registered start : Nat) (requiresPriorRegistration : Bool)
    (expiry today : Nat) (lastChange : Option Nat) (reRegistered : Option Nat) : Bool :=
  (!requiresPriorRegistration || registered ≤ start) && today < expiry &&
  match lastChange with
  | none => true
  | some c => match reRegistered with
    | some r => c ≤ r && r ≤ c + 10
    | none => today ≤ c + 10

/-- Source: DR 61/1994 [corpo] art. 48-A n.º 4 (vigor 2009-11-11). Expiry of an operator registration issued on
`issued`: three years later, same calendar day. -/
def operatorRegistrationExpiry (issued : Date) : Date := ⟨issued.y + 3, issued.m, issued.d⟩

/-! ## Article 53 -/

/-- Source: DR 61/1994 [corpo] art. 53 n.º 2 (vigor 1900-01-01). Changes to the elements of a table V licence
application are communicated to the DGC within 30 days. -/
def tableVChangeTimely (changed communicated : Nat) : Bool := communicated ≤ changed + 30

/-! ## Article 68 -/

/-- Classification of economic offences under the RJCE. -/
inductive OffenceClass | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DR 61/1994 [corpo] art. 68 n.º 1 e 2 (vigor 2021-07-28). Using the substances or the authorization for a
different purpose, or breaching the special conditions of an art. 8 n.º 4 order, is a serious economic offence. -/
def art68Offence (differentPurpose breachedSpecialConditions : Bool) : Option OffenceClass :=
  if differentPurpose || breachedSpecialConditions then some .grave else none

/-- Source: DR 61/1994 [corpo] art. 68 n.º 3 (vigor 2021-07-28). The accessory interdiction of activity, if applied,
lasts from one to three years. -/
def interdictionLawful (years : Nat) : Bool := 1 ≤ years && years ≤ 3

end Law.Acts.DR_61_1994.P013
