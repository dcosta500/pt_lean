import Law.Common
import Law.Armas.Lei5_2006
import Law.Prazos.Counting

/-!
# Lei n.º 5/2006 (Regime Jurídico das Armas e Munições) — batch 002

## Articles formalized
63 (peritagem), 64 (customs procedures), 65 (no prior authorization), 68 (transfer from Member
States), 70 (European firearms card), 72 (arms register), 80 (seized arms), 94 (loss of the arm / sale), 106.º-B (coimas of
non-residents), 112, 112.º-A, 113, 115, 116.º-A (transitional rules), 119 (special legislation), 120 (entry into force).

## Modelling choices and readings
* Dates are `Law.Date`; day periods are calendar days (`addDays`), month and year periods use `addMonths` (day cut to the
  length of the month). A period "de N dias" that ends on a given day is met by an act done on that day (`≤`).
* Facts the text leaves to judgment or to other provisions ("quando exigida", "razões de segurança interna", "por motivos
  de segurança e ordem pública de especial relevo", the dual civil/military character) are `Bool` inputs.
* Art. 63 n.º 4: the articles of art. 3 are encoded as five flags (`DualProfile`); the semi-automatic/repeating
  restrictions of c) and d) are part of the rule.
* Art. 65 n.º 1: the 90 days run from the notification of the owner (the text says "notificado ... no prazo de 90 dias").
* Art. 68 n.º 11: "após ausência superior a um ano" qualifies the national citizens only; foreigners need only to be
  coming from a Member State and wish to settle in Portugal. The absence runs from the day it began
  to the day of the return, date to date (DL 47344/1966 [anexo] art. 279 c)).
* Art. 70 n.º 2: the card is valid for five years, so it is valid on the days strictly before the fifth anniversary of
  issue (and of each renewal, which is "por iguais períodos").
* Art. 106.º-B n.º 5: the conversion of the deposit into payment is stated "nos termos do n.º 1" (payment "pelo mínimo");
  we model only that the conversion happens, not what happens to any excess of the deposit over the minimum, because the
  text says nothing about it.
* Art. 116.º-A n.º 3: "a falta de cumprimento ... do disposto no n.º 1, ou no n.º 2" is read as: the arms are lost unless the
  holder either manifested them (n.º 1) or alienated them (n.º 2) within the period, since n.º 2 is a faculty.
* Transitional arts. (112, 113 n.º 2–3, 115, 116.º-A): "entrada em vigor da presente lei" is the date computed by art. 120
  from the publication date 2006-02-23 (`Law.Acts.Lei_5_2006.P002.publication`).
* Art. 119: formalized only as the deadline that falls on the same day as the entry into force.

## Findings
None.

## Left out
Art. 64 n.º 3 (filing of the authorization), art. 65 n.º 2 and n.º 3 (sending of the notice; revoked), art. 70 n.º 3, 6 and 7
(contents of the card and data consulted), art. 72 n.º 2 b) is modelled as a flag only, art. 80 n.º 5 b)-e) and n.º 6, n.º 7 (the
list of arms in the report; duty to communicate; duty to examine) and n.º 11 (reference to the whole article), art. 68 n.º 9
(reference to a paragraph of art. 67, which is not in this batch).
-/

namespace Law.Acts.Lei_5_2006.P002

open Law Law.Armas
open Law.Prazos (addMonths)

/-! ## Helpers -/

/-- Date of publication of the Lei 5/2006 in the Diário da República (header of the DRE text: série I-A, 2006-02-23). -/
def publication : Date := ⟨2006, 2, 23⟩

/-! ## Art. 120 (entry into force) -/

/-- Source: Lei 5/2006 [decreto] art. 120 (vigor 1900-01-01). The law enters into force 180 days after publication, except
arts. 109 to 111 (the day after publication). -/
def entryDate (pub : Date) (art : Nat) : Date :=
  if 109 ≤ art ∧ art ≤ 111 then pub.addDays 1 else pub.addDays 180

/-- The date on which the general regime entered into force (art. 120). -/
def entry : Date := entryDate publication 0

theorem entry_value : entry = ⟨2006, 8, 22⟩ := by decide +kernel

theorem arts_109_111_next_day : ∀ a, 109 ≤ a → a ≤ 111 → entryDate publication a = ⟨2006, 2, 24⟩ := by
  intro a h1 h2
  simp [entryDate, h1, h2]
  decide +kernel

/-! ## Art. 119 -/

/-- Source: Lei 5/2006 [decreto] art. 119 (vigor 1900-01-01). The special legislation must be elaborated within 180 days
(from publication, the only date the text gives a period from); `overdue` tells whether it is late on a given day. -/
def specialLegislationDeadline (pub : Date) : Date := pub.addDays 180

/-- Source: Lei 5/2006 [decreto] art. 119 (vigor 1900-01-01). The special legislation is late if not enacted by the deadline. -/
def specialLegislationOverdue (pub today : Date) (enactedOn : Option Date) : Bool :=
  match enactedOn with
  | some d => decide (specialLegislationDeadline pub < d)
  | none => decide (specialLegislationDeadline pub < today)

/-- The 180 days of art. 119 end exactly on the day the law enters into force (art. 120). -/
theorem legislation_deadline_is_entry_day (pub : Date) :
    specialLegislationDeadline pub = entryDate pub 0 := by
  simp [specialLegislationDeadline, entryDate]

/-! ## Art. 63 (peritagem) -/

/-- Source: Lei 5/2006 [decreto] art. 63 n.º 1 (vigor 2019-08-23). The peritagem must be done at most four days after it is
requested. -/
def peritagemDeadline (requested : Date) : Date := requested.addDays 4

/-- Source: Lei 5/2006 [decreto] art. 63 n.º 1 (vigor 2019-08-23). The peritagem done on `done` is within the four days. -/
def peritagemTimely (requested done : Date) : Bool := decide (done ≤ peritagemDeadline requested)

/-- Source: Lei 5/2006 [decreto] art. 63 n.º 2 (vigor 2019-08-23). The peritagem may be carried out only after the importer or
exporter has supplied the data it had not given with the prior-authorization request (if any are missing). -/
def peritagemMayStart (dataMissing : Bool) (suppliedOn start : Date) : Bool :=
  !dataMissing || decide (suppliedOn ≤ start)

/-- Art. 63 n.º 1 and 2 together: if the missing data arrive after the fourth day, no lawful peritagem can be timely. -/
theorem late_data_makes_deadline_unreachable (requested suppliedOn start : Date)
    (h : peritagemDeadline requested < suppliedOn) :
    peritagemMayStart true suppliedOn start = true → peritagemTimely requested start = false := by
  intro hm
  simp [peritagemMayStart] at hm
  simp [peritagemTimely]
  intro hle
  have h1 : (peritagemDeadline requested).key < suppliedOn.key := h
  have h2 : suppliedOn.key ≤ start.key := hm
  have h3 : start.key ≤ (peritagemDeadline requested).key := hle
  omega

/-- Source: Lei 5/2006 [decreto] art. 63 n.º 3 (vigor 2019-08-23). Volumes with arms, essential components, munitions,
primed cases or primers may be opened only at a customs office, with a PSP expert present, on presentation of the customs
declaration with all required documents ready for verification. -/
def volumeOpeningAllowed (atCustomsOffice pspExpertPresent declarationWithAllDocuments : Bool) : Bool :=
  atCustomsOffice && pspExpertPresent && declarationWithAllDocuments

/-- The dual-use features of an item, as the paragraphs of art. 3 that it falls under (art. 63 n.º 4). -/
structure DualProfile where
  /-- the arm, munition or accessory has dual, civil and military character -/
  dual : Bool
  /-- art. 3 n.º 2 a) to c), q) or r) -/
  art3n2 : Bool
  /-- art. 3 n.º 3 -/
  art3n3 : Bool
  /-- art. 3 n.º 5 a) to c) -/
  art3n5 : Bool
  /-- art. 3 n.º 6 a) -/
  art3n6a : Bool
  semiAutomatic : Bool
  repeating : Bool

/-- Source: Lei 5/2006 [decreto] art. 63 n.º 4 (vigor 2019-08-23). The peritagem is made jointly with the Direção-Geral de
Recursos da Defesa Nacional when the item is dual and falls under art. 3 n.º 2 a)-c), q), r); n.º 3; n.º 5 a)-c) (only
semi-automatic and repeating arms); or n.º 6 a) (only semi-automatic arms). -/
def jointWithDGRDN (p : DualProfile) : Bool :=
  p.dual && (p.art3n2 || p.art3n3 || (p.art3n5 && (p.semiAutomatic || p.repeating)) ||
    (p.art3n6a && p.semiAutomatic))

/-- Source: Lei 5/2006 [decreto] art. 63 n.º 5 (vigor 2019-08-23). Items classified as possible military goods are lost to the
State unless returned to origin, at the applicant's expense, by the end of the authorization's period. -/
def lostToStateAfterClassification (classifiedMilitary returnedToOrigin : Bool) (returnedOn authorizationEnd : Date) : Bool :=
  classifiedMilitary && !(returnedToOrigin && decide (returnedOn ≤ authorizationEnd))

/-- Source: Lei 5/2006 [decreto] art. 63 n.º 6 (vigor 2019-08-23). External experts (degree in criminology or forensic
sciences) may accompany and carry out the peritagens only when the PSP requests it. -/
def externalExpertAllowed (requestedByPSP hasRelevantDegree : Bool) : Bool := requestedByPSP && hasRelevantDegree

/-- A semi-automatic or repeating item under art. 3 n.º 5 a)-c) is joint; a single-shot one is not. -/
theorem joint_n5_needs_semi_or_repeating :
    jointWithDGRDN ⟨true, false, false, true, false, false, false⟩ = false ∧
    jointWithDGRDN ⟨true, false, false, true, false, false, true⟩ = true ∧
    jointWithDGRDN ⟨true, false, false, false, true, false, true⟩ = false := by decide

/-- A non-dual item is never examined jointly. -/
theorem joint_requires_dual (p : DualProfile) (h : p.dual = false) : jointWithDGRDN p = false := by
  simp [jointWithDGRDN, h]

/-! ## Art. 64 (customs procedures) -/

/-- Source: Lei 5/2006 [decreto] art. 64 n.º 1 e 2 (vigor 2019-08-23). The importer or exporter must show at the customs
office that it holds the PSP authorization; the customs declaration depends on presenting it. -/
def customsDeclarationAccepted (authorizationPresented : Bool) : Bool := authorizationPresented

/-- Source: Lei 5/2006 [decreto] art. 64 n.º 4 (vigor 2019-08-23). The declaration is to be communicated to the PSP within the
15 days after it is completed ("ultimação"). -/
def declarationCommunicationDeadline (completed : Date) : Date := completed.addDays 15

/-- Source: Lei 5/2006 [decreto] art. 64 n.º 4 (vigor 2019-08-23). Communication on `communicated` is in time. -/
def declarationCommunicatedInTime (completed communicated : Date) : Bool :=
  decide (communicated ≤ declarationCommunicationDeadline completed) &&
  decide (completed ≤ communicated)

/-- Source: Lei 5/2006 [decreto] art. 64 n.º 5 (vigor 2019-08-23). If the Autoridade Tributária has restricted the formalities
for firearms, parts, essential components and munitions to enabled offices, they may be completed only at one. -/
def customsOfficeAllowed (restrictionAdopted officeEnabled : Bool) : Bool := !restrictionAdopted || officeEnabled

/-! ## Art. 65 (no prior authorization) -/

/-- The kinds of goods in art. 65 n.º 1 (the grip carries its length in millimetres between recoil plate and trigger). -/
inductive Art65Item
  | arma | municao | componenteEssencial
  | punho (distanceMm : Nat)
  | outro
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 65 n.º 1 (vigor 2019-08-23). Arms, munitions, essential components, and grips for
long firearms with folding or retractable stocks shorter than 30 cm between recoil plate and trigger. -/
def covered65 : Art65Item → Bool
  | .arma | .municao | .componenteEssencial => true
  | .punho mm => decide (mm < 300)
  | .outro => false

/-- Source: Lei 5/2006 [decreto] art. 65 n.º 1 (vigor 2019-08-23). The goods are seized when declared for import or export
without prior authorization by one of the listed persons (licence/alvará holders of art. 60 n.º 3, 61 n.º 2 and 6, owner,
armeiro, commercial agent or entity of art. 62 n.º 2). -/
def seizedWithoutAuthorization (item : Art65Item) (declared priorAuthorization declarantListed : Bool) : Bool :=
  declared && !priorAuthorization && declarantListed && covered65 item

/-- Source: Lei 5/2006 [decreto] art. 65 n.º 1 (vigor 2019-08-23). The owner is notified to regularize with the PSP within
90 days (from the notification, our reading). -/
def regularizationDeadline (notified : Date) : Date := notified.addDays 90

/-- Source: Lei 5/2006 [decreto] art. 65 n.º 1 (vigor 2019-08-23). The seized goods are lost to the State when the owner has
not regularized the situation by the end of the 90 days. -/
def lostToStateUnregularized (notified : Date) (regularizedOn : Option Date) : Bool :=
  match regularizedOn with
  | some d => decide (regularizationDeadline notified < d)
  | none => true

/-- Source: Lei 5/2006 [decreto] art. 65 n.º 4 (vigor 2019-08-23). For articles from third countries the customs office draws
up a record of delivery to the PSP stating the tariff classification and the own-resources rate. -/
def deliveryRecordValid (thirdCountryOrigin statesTariffClass statesOwnResourcesRate : Bool) : Bool :=
  !thirdCountryOrigin || (statesTariffClass && statesOwnResourcesRate)

/-- A grip of exactly 30 cm is not covered; one just below is. -/
theorem grip_threshold : covered65 (.punho 300) = false ∧ covered65 (.punho 299) = true := by decide

/-- Nothing is seized under art. 65 when the prior authorization exists. -/
theorem no_seizure_with_authorization (i : Art65Item) (d l : Bool) :
    seizedWithoutAuthorization i d true l = false := by
  simp [seizedWithoutAuthorization]

/-! ## Art. 68 (transfer from Member States) -/

/-- The goods of art. 68 n.º 1 and the exemption of n.º 10. -/
structure TransferItem where
  /-- armas de aquisição condicionada, essential components, munitions, primers, cartridges or cases with primers -/
  listedInN1 : Bool
  /-- folding or retractable stocks shorter than 30 cm between recoil plate and trigger (n.º 1) -/
  shortStock : Bool
  /-- culatra, caixa da culatra or carcaça (n.º 10) -/
  breechOrFrame : Bool

/-- Source: Lei 5/2006 [decreto] art. 68 n.º 1, 6 e 10 (vigor 2019-08-23). Entry and circulation of the goods from Member States
depend on prior authorization of the PSP director when it is required; there is no need when the Minister of Internal
Administration exempted the transfer (n.º 6) or when breeches, breech boxes or frames are transferred by armeiros of type 1
or 2 (n.º 10). -/
def transferAuthorizationNeeded (i : TransferItem) (requiredByLaw ministerExempted : Bool) (armeiroType : Option Nat) : Bool :=
  (i.listedInN1 || i.shortStock) && requiredByLaw && !ministerExempted &&
    !(i.breechOrFrame && (armeiroType == some 1 || armeiroType == some 2))

/-- Source: Lei 5/2006 [decreto] art. 68 n.º 3 e 4 (vigor 2019-08-23). The arms must carry the authorization of the country of
origin; after verification by a PSP expert of the features of the goods, the guia de verificação is issued. -/
def guiaIssued (accompaniedByOriginAuthorization pspExpertVerified : Bool) : Bool :=
  accompaniedByOriginAuthorization && pspExpertVerified

/-- Source: Lei 5/2006 [decreto] art. 68 n.º 5 (vigor 2019-08-23). The verification must be requested of the PSP within 15 days
after receiving the goods named in the authorization. -/
def verificationRequestDeadline (received : Date) : Date := received.addDays 15

/-- Source: Lei 5/2006 [decreto] art. 68 n.º 5 (vigor 2019-08-23). A request made on `requested` is in time. -/
def verificationRequestInTime (received requested : Date) : Bool :=
  decide (requested ≤ verificationRequestDeadline received)

/-- Source: Lei 5/2006 [decreto] art. 68 n.º 7 (vigor 2019-08-23). Only firearms, replicas, blank/alarm and starter arms and
munitions approved by order of the PSP director (art. 11.º-A) may be admitted; a definitive transfer further depends on the
Centro Nacional de Peritagens confirming that the declared item is the item transferred. -/
def mayBeAdmitted (homologated definitiveTransfer conformityVerified : Bool) : Bool :=
  homologated && (!definitiveTransfer || conformityVerified)

/-- Source: Lei 5/2006 [decreto] art. 68 n.º 11 (vigor 2019-08-23). Transfer of arms of classes B, B1, C, D, E, F or G (and
their munitions) may be authorized for nationals returned from an EU country after more than one year abroad, and for
foreigners from such a country who wish to take up residence in Portugal. -/
def returneeTransferAuthorizable (c : WClass) (national : Bool) (abroadSince returned : Date)
    (foreignerSettling : Bool) : Bool :=
  (c != .A) &&
    (if national then decide (addMonths abroadSince 12 < returned) else foreignerSettling)

/-- Source: Lei 5/2006 [decreto] art. 68 n.º 12 (vigor 2019-08-23). The authorization of n.º 11 must be obtained before the
physical arrival of the goods in Portugal (strictly before). -/
def returneeAuthorizationInTime (authorizedOn arrivedOn : Date) : Bool := decide (authorizedOn < arrivedOn)

/-- Class A is the only class excluded from n.º 11. -/
theorem returnee_excludes_only_A (c : WClass) (since returned : Date) :
    returneeTransferAuthorizable c false since returned true = false → c = .A := by
  cases c <;> simp [returneeTransferAuthorizable]

/-- Up to the last day of the year abroad, the absence is not "superior a um ano". -/
theorem returnee_one_year_not_enough (since returned : Date)
    (h : ¬ addMonths since 12 < returned) :
    returneeTransferAuthorizable .B true since returned false = false := by
  simp [returneeTransferAuthorizable, h]

/-- Abroad since 10 January 2025: a return on 11 January 2026 is after more than a year. -/
example : [10, 11].map (fun d =>
    returneeTransferAuthorizable .B true ⟨2025, 1, 10⟩ ⟨2026, 1, d⟩ false) = [false, true] := by
  decide

/-- An armeiro of type 1 or 2 needs no authorization for breeches, boxes and frames, but type 3 does. -/
theorem armeiro_exemption_n10 :
    transferAuthorizationNeeded ⟨true, false, true⟩ true false (some 1) = false ∧
    transferAuthorizationNeeded ⟨true, false, true⟩ true false (some 2) = false ∧
    transferAuthorizationNeeded ⟨true, false, true⟩ true false (some 3) = true := by decide

/-! ## Art. 70 (European firearms card) -/

/-- Source: Lei 5/2006 [decreto] art. 70 n.º 2 (vigor 1900-01-01). The end of validity of a card issued on `issued` and renewed
`renewals` times, each for five years: the fifth anniversary of the last issue or renewal. -/
def cardExpiry (issued : Date) (renewals : Nat) : Date := addMonths issued (60 * (renewals + 1))

/-- Source: Lei 5/2006 [decreto] art. 70 n.º 2 (vigor 1900-01-01). The card is valid on days before its expiry; renewal
requires that the requirements that led to issue still hold. -/
def cardValidOn (issued : Date) (renewals : Nat) (today : Date) : Bool := decide (today < cardExpiry issued renewals)

/-- Source: Lei 5/2006 [decreto] art. 70 n.º 2 (vigor 1900-01-01). A renewal is granted only when the issue requirements
still hold. -/
def renewalGranted (requirementsStillHold : Bool) : Bool := requirementsStillHold

/-- Source: Lei 5/2006 [decreto] art. 70 n.º 1, 4 e 5 (vigor 1900-01-01). The card entitles its holder to hold the arm in
another Member State only while valid, not seized by the PSP director, in the hands of the holder (it is non-transferable),
and provided the destination State authorizes. -/
def cardEntitlesInMemberState (valid seized holderIsTitular destinationAuthorizes : Bool) : Bool :=
  valid && !seized && holderIsTitular && destinationAuthorizes

/-- Source: Lei 5/2006 [decreto] art. 70 n.º 4 (vigor 1900-01-01). The PSP director may seize the card at any time for reasons
of security and public order of special relevance (judgment input). -/
def cardMaybeSeized (reasonsOfSpecialRelevance : Bool) : Bool := reasonsOfSpecialRelevance

theorem card_first_period : cardValidOn ⟨2020, 3, 1⟩ 0 ⟨2025, 2, 28⟩ = true ∧ cardValidOn ⟨2020, 3, 1⟩ 0 ⟨2025, 3, 1⟩ = false := by
  decide

/-- Each renewal extends validity by five years. -/
theorem renewal_extends : cardExpiry ⟨2020, 3, 1⟩ 1 = ⟨2030, 3, 1⟩ := by decide

/-! ## Art. 72 (arms register) -/

/-- Which items of the register are present (art. 72 n.º 2). -/
structure ArmsRecord where
  typeBrandModelCalibreSerialMarking : Bool
  /-- true when the essential components carry a marking different from the frame's -/
  componentMarkingDiffers : Bool
  componentMarkingRecorded : Bool
  suppliersAndAcquirersWithTaxIdAndDates : Bool
  reclassificationsWithDates : Bool

/-- Source: Lei 5/2006 [decreto] art. 72 n.º 2 (vigor 2019-08-23). The register includes the identifying data a), the marking
of essential components when different from that of the frame b), suppliers, acquirers or holders with tax numbers and dates of
change c), and modifications resulting in reclassification, including deactivation or destruction and date d). -/
def recordComplete (r : ArmsRecord) : Bool :=
  r.typeBrandModelCalibreSerialMarking && (!r.componentMarkingDiffers || r.componentMarkingRecorded) &&
    r.suppliersAndAcquirersWithTaxIdAndDates && r.reclassificationsWithDates

/-- Source: Lei 5/2006 [decreto] art. 72 n.º 3 (vigor 2019-08-23). Records are kept for 30 years after the destruction of the
arm or component; `destroyed` is the date of destruction. -/
def retentionEnd (destroyed : Date) : Date := addMonths destroyed (12 * 30)

/-- Who consults the register. -/
inductive Accessor | administrativeOrCustoms | judicialOrCriminalPolice
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 72 n.º 4 (vigor 2019-08-23). Administrative and customs authorities may access the records
for 10 years after destruction; judicial authorities and criminal police bodies for 30 years. -/
def accessEnd (a : Accessor) (destroyed : Date) : Date :=
  match a with
  | .administrativeOrCustoms => addMonths destroyed (12 * 10)
  | .judicialOrCriminalPolice => addMonths destroyed (12 * 30)

/-- Source: Lei 5/2006 [decreto] art. 72 n.º 4 (vigor 2019-08-23). Access on `today` is allowed until the end of the period. -/
def mayAccess (a : Accessor) (destroyed today : Date) : Bool := decide (today ≤ accessEnd a destroyed)

/-- Source: Lei 5/2006 [decreto] art. 72 n.º 5 (vigor 2019-08-23). After the periods of n.º 3 and 4 the records are deleted,
unless still needed in a criminal proceeding. -/
def mustBeDeleted (destroyed today : Date) (neededInCriminalProceeding : Bool) : Bool :=
  decide (retentionEnd destroyed < today) && !neededInCriminalProceeding

/-- `addMonths` is monotone in the number of months (days of month at most 31). -/
theorem addMonths_mono (t : Date) (n k : Nat) (hd : t.d ≤ 31) (ht : n ≤ k) :
    (addMonths t n).key ≤ (addMonths t k).key := by
  rcases Nat.eq_or_lt_of_le ht with rfl | hlt
  · exact Nat.le_refl _
  simp only [addMonths, Date.key]
  have h1 : min t.d (Date.daysInMonth (t.y + (t.m - 1 + n) / 12) ((t.m - 1 + n) % 12 + 1)) ≤ 31 :=
    by omega
  have h2 : min t.d (Date.daysInMonth (t.y + (t.m - 1 + k) / 12) ((t.m - 1 + k) % 12 + 1)) ≤ 31 :=
    by omega
  omega

/-- The administrative window closes no later than the judicial one, which is exactly the retention period; so no record is
deleted while anyone may still consult it (given a calendar date). -/
theorem administrative_access_within_judicial (destroyed today : Date) (hd : destroyed.d ≤ 31) :
    mayAccess .administrativeOrCustoms destroyed today = true → mayAccess .judicialOrCriminalPolice destroyed today = true := by
  intro h
  have := addMonths_mono destroyed (12 * 10) (12 * 30) hd (by omega)
  simp only [mayAccess, accessEnd, decide_eq_true_eq] at *
  have h1 : today.key ≤ (addMonths destroyed (12 * 10)).key := h
  show today.key ≤ (addMonths destroyed (12 * 30)).key
  omega

theorem judicial_access_equals_retention (destroyed today : Date) :
    mayAccess .judicialOrCriminalPolice destroyed today = true ↔ ¬ (retentionEnd destroyed < today) := by
  simp only [mayAccess, accessEnd, retentionEnd, decide_eq_true_eq]
  show today.key ≤ _ ↔ ¬ _ < today.key
  omega

/-- No record is deleted while a judicial authority may still access it. -/
theorem no_deletion_while_accessible (destroyed today : Date) (needed : Bool) :
    mayAccess .judicialOrCriminalPolice destroyed today = true → mustBeDeleted destroyed today needed = false := by
  intro h
  have := (judicial_access_equals_retention destroyed today).1 h
  simp [mustBeDeleted, this]

/-! ## Art. 80 (seized arms) -/

/-- Where seized arms are deposited. -/
inductive Depository | pspOrBestSecured | gnr | militaryUnit
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 80 n.º 2, 3 e 4 (vigor 2019-08-23). Arms are deposited at the police force or military unit
that best guarantees their security; at the GNR only if the PSP does not operate in the court's area; exceptionally, given the
nature and dangerousness of the arm, the judge may order deposit in a military unit with security conditions after the Ministry
of Defence has indicated it. -/
def depositAllowed (d : Depository) (pspOperatesInCourtArea exceptionalNatureAndDanger judgeOrdered mdnIndicated : Bool) : Bool :=
  match d with
  | .pspOrBestSecured => true
  | .gnr => !pspOperatesInCourtArea
  | .militaryUnit => exceptionalNatureAndDanger && judgeOrdered && mdnIndicated

/-- Source: Lei 5/2006 [decreto] art. 80 n.º 1 (vigor 2019-08-23). Arms seized in criminal proceedings remain at the disposal of
the judicial authority until a final decision. -/
def atJudicialDisposal (seizedInCriminalProceeding finalDecisionTaken : Bool) : Bool :=
  seizedInCriminalProceeding && !finalDecisionTaken

/-- Source: Lei 5/2006 [decreto] art. 80 n.º 5 (vigor 2019-08-23). The PSP publishes the annual report on seizures up to
30 September. -/
def reportDeadline (year : Nat) : Date := ⟨year, 9, 30⟩

/-- Source: Lei 5/2006 [decreto] art. 80 n.º 5 (vigor 2019-08-23). Publication on `published` meets the deadline of `year`. -/
def reportInTime (year : Nat) (published : Date) : Bool := decide (published ≤ reportDeadline year)

/-- Source: Lei 5/2006 [decreto] art. 80 n.º 9 (vigor 2019-08-23). The report must state, among other things, the seizing entity
and the judicial order that ordered or validated the seizure with the case number and court. -/
def reportEntryComplete (seizingEntity judicialOrderWithCaseAndCourt : Bool) : Bool :=
  seizingEntity && judicialOrderWithCaseAndCourt

/-- Source: Lei 5/2006 [decreto] art. 80 n.º 7 e 8 (vigor 2019-08-23). Every seized arm must be examined; the examiner may be
a person with a degree in Forensic Sciences or Criminology under art. 63 n.º 6, that is when the PSP requests it. -/
def seizureExaminerAllowed (isPspExpert hasDegreeAndPspRequested : Bool) : Bool := isPspExpert || hasDegreeAndPspRequested

/-- Source: Lei 5/2006 [decreto] art. 80 n.º 10 (vigor 2019-08-23). For the report, the judicial authority communicates to the PSP
its decision on the seized arms. -/
def decisionMustBeCommunicated (decisionTaken : Bool) : Bool := decisionTaken

/-- Deposit at the GNR is closed when the PSP operates in the area. -/
theorem gnr_closed_when_psp_operates (a b c : Bool) : depositAllowed .gnr true a b c = false := by
  simp [depositAllowed]

/-! ## Art. 94 (loss of the arm) -/

/-- How an arm delivered to the PSP under an accessory penalty or security measure is sold. -/
inductive SaleChannel | buyerIndicatedByConvict | auction
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 94 n.º 2 (vigor 1900-01-01). The sale requested by the convicted is made to the buyer
indicated by him, or, if he indicates none within 180 days of the request, by auction (art. 79). -/
def saleChannel (requested : Date) (buyerIndicatedOn : Option Date) : SaleChannel :=
  match buyerIndicatedOn with
  | some d => if d ≤ requested.addDays 180 then .buyerIndicatedByConvict else .auction
  | none => .auction

/-- Source: Lei 5/2006 [decreto] art. 94 n.º 1 (vigor 1900-01-01). The arm may be sold to someone with conditions to possess it. -/
def saleToBuyerAllowed (buyerMayPossess : Bool) : Bool := buyerMayPossess

/-- Source: Lei 5/2006 [decreto] art. 94 n.º 2 (vigor 1900-01-01). The proceeds revert to the convicted after deducting expenses
and applicable fees (cents; may be negative when the deductions exceed the price, which the text does not address). -/
def proceedsToConvicted (price expenses fees : Cents) : Cents := price - expenses - fees

theorem sale_day_180 (r : Date) :
    saleChannel r (some (r.addDays 180)) = .buyerIndicatedByConvict := by
  simp [saleChannel, Date.addDays]
  show (r.addDays 180).key ≤ (r.addDays 180).key
  exact Nat.le_refl _

/-! ## Art. 106.º-B (coimas of non-residents) -/

/-- The position of a non-resident offender facing a coima. -/
inductive NonResidentStatus | paidMinimum | depositedFine | objectsSeized
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 106.º-B n.º 1 a 4 (vigor 2019-08-23). A non-resident pays the minimum coima when the offence is
found; failing that he must deposit an amount equal to the coima applied; failing that his objects and documents are seized, and
stay seized until deposit, payment or acquittal. -/
def nonResidentStatus (paidMinimum deposited : Bool) : NonResidentStatus :=
  if paidMinimum then .paidMinimum else if deposited then .depositedFine else .objectsSeized

/-- Source: Lei 5/2006 [decreto] art. 106.º-B n.º 3 (vigor 2019-08-23). Seized objects stay seized until the deposit is made,
the coima is paid or an acquittal. -/
def seizureMaintained (depositMade paid acquitted : Bool) : Bool := !(depositMade || paid || acquitted)

/-- Source: Lei 5/2006 [decreto] art. 106.º-B n.º 2 (vigor 2019-08-23). The deposit is returned if there is no conviction. -/
def depositReturned (convicted : Bool) : Bool := !convicted

/-- Source: Lei 5/2006 [decreto] art. 106.º-B n.º 5 (vigor 2019-08-23). A deposit with no defence filed within the period set is
converted automatically into payment of the coima under n.º 1. -/
def depositConvertedToPayment (depositMade defenceFiledInTime : Bool) : Bool := depositMade && !defenceFiledInTime

/-- The deposit is returned only without conviction, while conversion to payment happens when no defence is filed. Both can
hold: a deposit returned after acquittal in a case where no defence was filed in time (the text does not say which prevails). -/
theorem conversion_and_return_overlap :
    depositConvertedToPayment true false = true ∧ depositReturned false = true := by decide

/-! ## Transitional articles -/

/-- Source: Lei 5/2006 [decreto] art. 112 (vigor 1900-01-01). The owners of arms manifested in the countries formerly under
Portuguese administration had 180 days after the law's entry into force to replace the old manifest by the livrete de manifesto
and the register of munitions. -/
def art112Deadline (entry : Date) : Date := entry.addDays 180

/-- Source: Lei 5/2006 [decreto] art. 112 (vigor 1900-01-01). The replacement on `done` is in time. -/
def art112InTime (entry done : Date) : Bool := decide (done ≤ art112Deadline entry)

/-- Source: Lei 5/2006 [decreto] art. 112.º-A n.º 1 e 2 (vigor 2019-08-23). Reclassified arms may be held and used only as the law
permits; the holder who can no longer use it has six months to sell or deactivate it, otherwise it is declared lost to the State. -/
def reclassifiedDeadline (reclassified : Date) : Date := addMonths reclassified 6

/-- Source: Lei 5/2006 [decreto] art. 112.º-A n.º 2 (vigor 2019-08-23). The arm is lost to the State when the holder cannot use
it and has neither sold nor deactivated it within six months (counted from the reclassification, our reading). -/
def reclassifiedLost (holderCanUse : Bool) (reclassified : Date) (soldOrDeactivatedOn : Option Date) : Bool :=
  !holderCanUse &&
    (match soldOrDeactivatedOn with
     | some d => decide (reclassifiedDeadline reclassified < d)
     | none => true)

/-- Old licences that convert at renewal (art. 113 n.º 1). -/
inductive OldLicence | defesa | caca | recreioCanoLiso | modeloV
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 113 n.º 1 a) a d) (vigor 2009-06-05). Defence licence becomes B1; hunting licence becomes C or
D according to the case (`huntingIsC`); smooth-bore recreational licence becomes D; authorization 'modelo V' and 'V-A' becomes
the special licence. -/
def convertedLicence (o : OldLicence) (huntingIsC : Bool) : Lic :=
  match o with
  | .defesa => .B1
  | .caca => if huntingIsC then .C else .D
  | .recreioCanoLiso => .D
  | .modeloV => .Esp

/-- Source: Lei 5/2006 [decreto] art. 113 n.º 1 e) (vigor 2009-06-05). References in organic laws and professional statutes to the
defence-arm licence mean the licence of class B (for art. 5 n.º 3 a)). -/
def defenceReferenceMeansLicence : Lic := .B

/-- Source: Lei 5/2006 [decreto] art. 113 n.º 2 e 3 (vigor 2009-06-05). Licensed armeiros in activity, and the owners of
establishments selling class G and F arms, had six months from the entry into force to apply for an alvará (type 3 for the
latter). -/
def alvaraApplicationDeadline (entry : Date) : Date := addMonths entry 6

/-- Source: Lei 5/2006 [decreto] art. 113 n.º 2 e 3 (vigor 2009-06-05). The application on `applied` is in time. -/
def alvaraApplicationInTime (entry applied : Date) : Bool := decide (applied ≤ alvaraApplicationDeadline entry)

/-- Source: Lei 5/2006 [decreto] art. 115 n.º 1 (vigor 1900-01-01). Holders of unregistered firearms had 120 days from the entry into
force to request their presentation for examination and manifesto; in that case there is no criminal proceeding. -/
def noCriminalProceeding (entry requested : Date) : Bool := decide (requested ≤ entry.addDays 120)

/-- Source: Lei 5/2006 [decreto] art. 115 n.º 2 e 3 (vigor 1900-01-01). After examination and manifesto, on the holder's request, an
arm that can be legalized is placed in provisional home detention for 180 days (counted from `start`, the date the regime
begins), during which the holder must obtain the licence; the application must include the criminal-record certificate. -/
def provisionalDetentionGranted (susceptibleOfLegalization requestedByHolder criminalRecordAttached : Bool) : Bool :=
  susceptibleOfLegalization && requestedByHolder && criminalRecordAttached

/-- What befalls an arm presented under art. 115. -/
inductive Art115Fate | lostToState | licensed | depositedAtPSP | inProvisionalDetention
  deriving DecidableEq, Repr

/-- Source: Lei 5/2006 [decreto] art. 115 n.º 2 e 4 (vigor 1900-01-01). An arm that cannot be legalized is lost to the State; one
that can, but whose detention was not granted (indeferimento), or whose 180 days passed without the licence, is deposited at the
PSP (n.º 7 of art. 18 applies); while the 180 days run it stays in provisional detention. -/
def art115Fate (susceptible granted : Bool) (start today : Date) (licensedOn : Option Date) : Art115Fate :=
  if !susceptible then .lostToState
  else if !granted then .depositedAtPSP
  else
    match licensedOn with
    | some d => if d ≤ start.addDays 180 then .licensed else .depositedAtPSP
    | none => if today ≤ start.addDays 180 then .inProvisionalDetention else .depositedAtPSP

/-- Source: Lei 5/2006 [decreto] art. 116.º-A n.º 1 a 3 (vigor 2011-05-02). Holders of conditional-acquisition compressed-air arms
held at the entry into force keep the right to hold and use them for recreational shooting without licence if they manifest
them within six months; they may also alienate them within the same period to a licence holder; otherwise the arms are lost to
the State. -/
def compressedAirRetained (heldAtEntry : Bool) (entry manifestedOn : Date) : Bool :=
  heldAtEntry && decide (manifestedOn ≤ addMonths entry 6)

/-- Source: Lei 5/2006 [decreto] art. 116.º-A n.º 2 e 3 (vigor 2011-05-02). Alienation to a licence holder within the six months. -/
def compressedAirAlienated (entry alienatedOn : Date) (buyerHoldsLicence : Bool) : Bool :=
  buyerHoldsLicence && decide (alienatedOn ≤ addMonths entry 6)

/-- Source: Lei 5/2006 [decreto] art. 116.º-A n.º 3 (vigor 2011-05-02). The arms are lost unless the holder manifested (n.º 1) or
alienated (n.º 2) within the period. -/
def compressedAirLost (retained alienated : Bool) : Bool := !(retained || alienated)

/-- Source: Lei 5/2006 [decreto] art. 116.º-A n.º 4 (vigor 2011-05-02). The right of the holders is certified by a document from
the PSP's Direção Nacional (the certificate may be issued only to those who retained the right). -/
def certificateIssuable (retained : Bool) : Bool := retained

/-- A licence obtained on the 180th day of the detention saves the arm; one day later it goes to PSP deposit. -/
theorem art115_day_180 :
    art115Fate true true ⟨2007, 1, 1⟩ ⟨2007, 1, 1⟩ (some (Date.addDays ⟨2007, 1, 1⟩ 180)) = .licensed ∧
    art115Fate true true ⟨2007, 1, 1⟩ ⟨2007, 8, 1⟩ (some (Date.addDays ⟨2007, 1, 1⟩ 181)) = .depositedAtPSP := by
  decide +kernel

end Law.Acts.Lei_5_2006.P002
