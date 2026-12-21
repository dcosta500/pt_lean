import Law.Common
import Law.Trabalho.Coletivo

/-!
# Miscellaneous acts, batch 1865

Articles from DL 47947/1967 (retained fishing vessels), DL 143/86 (VAT refunds to diplomatic and consular
missions), DL 227/89 (authentication of phonograms), DL 372/90 (parents' associations), DL 335/97 (FET, the
tax administration's stabilisation fund), DL 187/99 (Lojas do Cidadão), DL 172/99 (autonomous warrants) and
DL 466/99 (pensão de preço de sangue).

## Articles formalized
* DL 47947/1967 art. 9: what the retained vessel secures (everything retained except the catch), the owner's
  right to maintain it, and the maritime authority's non-liability.
* DL 143/86 art. 3 (personal-use exclusions, discretionary refusals, 270 € per-invoice floor, reciprocity),
  art. 3-A (vehicle caps per holder, 6-month window for administrative staff, 5-year resale rule and its
  dispensation), art. 4 (one-year filing window, filing through the mission), art. 5 (mandatory consultation
  of the Protocolo do Estado, 4-year archive), art. 6-A (offsetting of excess refunds, 90-day additional
  assessment, blocking of further refunds).
* DL 227/89 art. 2 (the DB fragment also carries arts. 3-15): authentication duty, coima frames of art. 8,
  120-day transitional period of art. 13, entry into force of art. 15.
* DL 372/90 art. 9 (n.os 3, 4, 6), art. 14 n.º 2 (5-day notice), art. 15 (absence regime and day credits).
* DL 335/97 art. 5 (revenue shares, ban on borrowing), art. 7 (80 % spending cap, proportional cut),
  art. 9 (board composition, 3-year renewable terms), art. 11 (fiscal único, 3 years renewable once).
* DL 187/99 arts. 8 and 9: opening and public-service hours.
* DL 172/99 art. 16: emolument exemption within five years of entry into force.
* DL 466/99 arts. 2 (events originating the pension), 8 (special requirements per beneficiary), 9 (amount),
  12 (start of payment), 17 (joint requests), 18 (20 working days for documents), 30 (proof of income).

## Modelling choices and readings
* Money in cents; DL 227/89 coimas stay in escudos (`$00`) as written: the DB gives no euro conversion.
* Judgment facts ("manifestamente", "razões fundadas", "comprovadamente", "por ocasião do serviço",
  reasonable number of mission vehicles, reciprocity) are `Bool`/`Nat` inputs.
* Year and month periods use `Coletivo.addMonths` (end-of-month clamping): one year from 29 February ends on
  28 February. Day periods are calendar days (`Date.addDays`).
* DL 143/86 art. 3 n.º 4 "valor unitário" is read as the value of the invoice (as the rest of the sentence
  says: "nele incluído o próprio IVA"), counting only taxable goods.
* DL 466/99 art. 9 n.º 5 (no link to the State: twice the minimum wage) replaces the remuneration; the GNR
  floor of n.º 3 is applied only to the remuneration case. Minimum wage and GNR soldier pay are parameters.
* DL 466/99 art. 12 n.º 2: for minors / incapable persons without representative the two-year window is
  treated as never run out (`exemptFromWindow`).
* DL 187/99 hours are minutes after midnight; the despacho-based reductions (art. 8 n.º 3, art. 9 n.º 2)
  are optional inputs. Art. 8 n.º 3 names the "modernização administrativa" minister and art. 9 n.º 2 the
  "reforma do Estado" minister; a reduction of the opening hours below the public-service hours would clash
  with art. 9 n.º 1 "obrigatória", but art. 9 n.º 2 allows that reduction too: note, not a finding
  (`service_within_opening`).

## Notes (not findings)
* DL 143/86 art. 3-A n.º 2: the depreciation table ("ver quadro no documento original") is missing from the
  DB; the minimum resale price is therefore an input (`minResaleBase`), the rest of the article is encoded.
* DL 227/89: the DB fragment for art. 2 contains arts. 3-15; art. 3 n.º 1 says "número anterior" for art. 2.
  Art. 1 (vigor 1996) now names the DGESP while arts. 2-12 still say DGEDA. DB/drafting artefacts.
* DL 172/99: the act has no entry-into-force article in the DB; the entry date is a parameter. The five-year
  window is long spent (the act was published 1999-05-20), but the rule is encoded.
* DL 335/97 art. 9 terms are renewable without limit, art. 11 (fiscal único) only once
  (`board_vs_auditor_terms`).
* DL 466/99 art. 12: filing one day after the two-year window moves the start of payment from the month after
  death to the month after filing (`late_filing_cliff`).

## Findings
* DL 466/99 art. 30 n.º 1 puts the yearly proof-of-income duty on "os beneficiários das pensões a
  que se refere o n.º 2 do artigo 12.º", and n.º 3 sanctions receipt "em violação do disposto nos
  n.os 2 e 3 do artigo 12.º". Both references are wrong: art. 12 n.º 2 is the exemption of minors /
  incapable persons from the filing window and n.º 3 the relevant date when the pension goes to the
  author himself; neither concerns income. Only the references are wrong. The subject of art. 30
  shows that it means the pensions that depend on income, those of art. 11 n.º 3 (deduction of the
  household income above twice the minimum wage), the only income test of the act: their
  beneficiaries have to prove income, are suspended if they do not, and repay what they were not
  owed. `art30_literal_misses_income_tested` and `art30_literal_no_repayment` show what the letter
  of the references alone would give; that is not the effect of the law.

## Left out
DL 143/86 art. 4 n.os 1, 4 (form of the request, bank data); DL 372/90 art. 9 n.os 1, 2, 5, 7 (lists of
rights), art. 14 n.º 1; DL 335/97 art. 11 n.os 1-3, 5, 6 (duties and appointment); DL 187/99 art. 9
n.os 3-7 (no compulsory booking: encoded as a flag only; information systems; SIADAP); DL 466/99 art. 18 n.º 1
(where documents are delivered).
-/

namespace Law.Acts.Varios.P1865

open Law

/-- One year / `k` years after `t` (end-of-month clamping). -/
def addYears (t : Date) (k : Nat) : Date := Law.Trabalho.Coletivo.addMonths t (12 * k)

/-- First day of the month after the month of `t`. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m ≥ 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-! ## DL 47947/1967 art. 9 -/

/-- Things retained with a fishing vessel. -/
inductive RetainedItem | vessel | gear | otherMaterial | catch
  deriving DecidableEq, Repr

/-- Source: DL 47947/1967 [corpo] art. 9 n.º 1 (vigor 1984-06-19). The retained vessel and all material retained
with it, except the catch ("à excepção do pescado"), answer for coimas, expenses, costs and stamps. -/
def securesFine (i : RetainedItem) : Bool := i != .catch

/-- Source: DL 47947/1967 [corpo] art. 9 n.º 2 (vigor 1984-06-19). The owner may maintain the vessel while it is
retained, under the maritime authority's supervision. -/
def ownerMayMaintain (stillRetained underSupervision : Bool) : Bool := stillRetained && underSupervision

/-- Source: DL 47947/1967 [corpo] art. 9 n.º 2 (vigor 1984-06-19). The maritime authority is never liable for
loss from lack of maintenance ("jamais responsável"). -/
def authorityLiability (_lossFromLackOfMaintenance : Cents) : Cents := 0

/-! ## DL 143/86 arts. 3, 3-A, 4, 5, 6-A -/

/-- Categories listed in art. 3 n.º 1 (plus `other`). -/
inductive PurchaseCat
  | realEstateWorks | utilities | food | catering | lodging | homePhone | other
  deriving DecidableEq, Repr

/-- Source: DL 143/1986 [corpo] art. 3 n.º 1 (vigor 2005-01-01). Categories never refunded when bought for
personal use (alíneas a) to f)). -/
def excludedForPersonalUse (c : PurchaseCat) : Bool := c != .other

/-- Source: DL 143/1986 [corpo] art. 3 n.º 4 (vigor 2005-01-01). Invoice floor: 270 € including VAT, counting only
taxable goods. -/
def invoiceFloor : Cents := 27000

structure RefundClaim where
  cat : PurchaseCat
  personalUse : Bool
  /-- invoice value of taxable goods, VAT included -/
  invoiceTaxable : Cents
  /-- n.º 2: manifestly exceeds consumption needs -/
  manifestExcess : Bool
  /-- n.º 3: founded reasons to believe not for own consumption -/
  notOwnConsumption : Bool
  /-- n.º 5: no reciprocity with the mission's country -/
  noReciprocity : Bool
  deriving Repr

inductive RefundOutcome | refused | mayBeDenied | due
  deriving DecidableEq, Repr

/-- Source: DL 143/1986 [corpo] art. 3 (vigor 2005-01-01). Outcome of a refund claim: n.os 1 and 4 bar it,
n.os 2, 3 and 5 let the administration deny or limit it. -/
def refundOutcome (c : RefundClaim) : RefundOutcome :=
  if c.personalUse && excludedForPersonalUse c.cat then .refused
  else if c.invoiceTaxable < invoiceFloor then .refused
  else if c.manifestExcess || c.notOwnConsumption || c.noReciprocity then .mayBeDenied
  else .due

/-- The 270 € floor is a cliff: 1 cent below it the claim is barred whatever else holds. -/
theorem invoice_floor_cliff (c : RefundClaim) (h : c.invoiceTaxable = invoiceFloor - 1) :
    refundOutcome c = .refused := by
  unfold refundOutcome
  have : c.invoiceTaxable < invoiceFloor := by rw [h]; unfold invoiceFloor; decide
  split <;> simp_all

/-- Holders of the vehicle exemption (art. 3-A n.º 1). -/
inductive VehicleHolder
  | mission (reasonableCount : Nat) | headOfMission | diplomaticStaff | careerConsul | adminTechnical
  deriving DecidableEq, Repr

/-- Source: DL 143/1986 [corpo] art. 3-A n.º 1 (vigor 2015-01-01). Number of VAT-exempt vehicles: mission as set by
MNE criteria; head of mission 3; diplomatic staff and career consuls 1, or 2 if married / de facto union /
dependent family; administrative and technical staff 1 unless permanently resident in Portugal. -/
def vehicleCap (h : VehicleHolder) (family residentPT : Bool) : Nat :=
  match h with
  | .mission k => k
  | .headOfMission => 3
  | .diplomaticStaff => if family then 2 else 1
  | .careerConsul => if family then 2 else 1
  | .adminTechnical => if residentPT then 0 else 1

/-- Source: DL 143/1986 [corpo] art. 3-A n.º 1 e) (vigor 2015-01-01). Administrative / technical staff must acquire
or import the vehicle within six months of arrival. -/
def adminVehicleInTime (arrival acquisition : Date) : Bool :=
  decide (acquisition ≤ Law.Trabalho.Coletivo.addMonths arrival 6)

/-- Source: DL 143/1986 [corpo] art. 3-A n.os 2, 4 (vigor 2015-01-01). A sale within five years of acquisition
requires VAT liquidation, unless the Finance Minister dispenses it after death, theft or unrecoverable accident. -/
def resaleVatDue (acquisition sale : Date) (dispensed : Bool) : Bool :=
  decide (sale < addYears acquisition 5) && !dispensed

/-- Source: DL 143/1986 [corpo] art. 3-A n.º 2 (vigor 2015-01-01). VAT base on resale: the sale price, but never
below the new-vehicle price times the table percentage (`minResaleBase`, table missing from the DB). -/
def resaleVatBase (salePrice minResaleBase : Cents) : Cents := max salePrice minResaleBase

/-- Family status raises the cap only for diplomatic staff and consuls, never above the head of mission's. -/
theorem vehicle_family_cap (h : VehicleHolder) (r : Bool) (hm : ∀ k, h ≠ .mission k) :
    vehicleCap h true r ≤ 3 := by
  cases h <;> simp_all [vehicleCap] <;> split <;> omega

/-- Source: DL 143/1986 [corpo] art. 4 n.º 2 (vigor 2007-01-01). The request must be made within one year of the
invoice date. -/
def requestInTime (invoice request : Date) : Bool := decide (request ≤ addYears invoice 1)

/-- Source: DL 143/1986 [corpo] art. 4 n.º 3 (vigor 2007-01-01). Requests for members or staff are valid only if
submitted by the mission itself. -/
def requestValid (invoice request : Date) (forStaff submittedByMission : Bool) : Bool :=
  requestInTime invoice request && (!forStaff || submittedByMission)

/-- Source: DL 143/1986 [corpo] art. 5 n.º 1 (vigor 2007-01-01). The Protocolo do Estado is consulted when there
are doubts, and always in the hypotheses of art. 3 n.os 2 and 3. -/
def protocolConsultationRequired (c : RefundClaim) (doubts : Bool) : Bool :=
  doubts || c.manifestExcess || c.notOwnConsumption

/-- Source: DL 143/1986 [corpo] art. 5 n.º 3 (vigor 2007-01-01). Originals must be kept for four years. -/
def archiveYears : Nat := 4

/-- A discretionary refusal on the art. 3 n.º 2/3 grounds always comes with a mandatory consultation
(art. 5 n.º 1); a refusal on reciprocity alone does not. -/
theorem discretionary_denial_needs_consultation (c : RefundClaim)
    (h : refundOutcome c = .mayBeDenied) (hr : c.noReciprocity = false) :
    protocolConsultationRequired c false = true := by
  unfold refundOutcome at h
  unfold protocolConsultationRequired
  split at h; · cases h
  split at h; · cases h
  split at h
  · simp_all
  · cases h

/-- Source: DL 143/1986 [corpo] art. 6-A n.º 1 (vigor 2007-01-01). Excess refunded is deducted from the next refund
up to its amount: returns (amount paid, excess still outstanding). -/
def offsetExcess (excess nextRefund : Cents) : Cents × Cents :=
  let d := min excess nextRefund
  (nextRefund - d, excess - d)

/-- Source: DL 143/1986 [corpo] art. 6-A n.º 3 (vigor 2007-01-01). After more than 90 days without possible
deduction, an additional assessment is made. -/
def additionalAssessmentDue (daysSinceUndueRefund : Nat) (deductionPossible : Bool) : Bool :=
  decide (daysSinceUndueRefund > 90) && !deductionPossible

/-- Source: DL 143/1986 [corpo] art. 6-A n.º 4 (vigor 2007-01-01). No refund to an entity with an unpaid
additional assessment. -/
def refundPayable (unpaidAssessment : Bool) (amount : Cents) : Cents :=
  if unpaidAssessment then 0 else amount

/-- Offsetting conserves money: what is paid plus what is deducted equals the refund. -/
theorem offset_conserves (e r : Cents) :
    (offsetExcess e r).1 + (e - (offsetExcess e r).2) = r ∧ 0 ≤ (offsetExcess e r).1 ∧
      0 ≤ (offsetExcess e r).2 := by
  unfold offsetExcess; simp only [Cents] at *; omega

/-! ## DL 227/89 (art. 2 fragment, carrying arts. 2-15) -/

/-- Source: DL 227/1989 [corpo] art. 2 (vigor 1900-01-01). Phonograms produced or imported must be authenticated;
art. 8 n.º 1 (in the same fragment): unauthenticated ones are illegally produced. -/
def illegallyProduced (authenticated : Bool) : Bool := !authenticated

/-- Offences of art. 8 (fragment of art. 2). -/
inductive PhonogramOffence | dealsUnauthenticated | breachArt6Records | breachArt7Exhibit
  deriving DecidableEq, Repr

/-- Source: DL 227/1989 [corpo] art. 2 (vigor 1900-01-01). Art. 8 n.os 1, 3, 4: coima from 40 000$00 to
3 000 000$00 (escudos) for each offence. -/
def phonogramCoima (_o : PhonogramOffence) : Nat × Nat := (40000, 3000000)

/-- Source: DL 227/1989 [corpo] art. 2 (vigor 1900-01-01). Art. 15: entry into force on 1 August 1989. -/
def dl227_entry : Date := ⟨1989, 8, 1⟩

/-- Source: DL 227/1989 [corpo] art. 2 (vigor 1900-01-01). Art. 13: phonograms on sale at entry into force, or
put on sale within 120 days, must be authenticated within that period. -/
def transitionalDeadline : Date := dl227_entry.addDays 120

theorem transitional_deadline_value : transitionalDeadline = ⟨1989, 11, 29⟩ := by decide +kernel

/-! ## DL 372/90 arts. 9, 14, 15 -/

inductive AssocScope | national | regional | local
  deriving DecidableEq, Repr

/-- Source: DL 372/1990 [corpo] art. 9 n.os 2-4 (vigor 2006-07-05). Exercise of the n.º 2 rights: the right of
antenna (c)) only for national associations; a) and b) for regional and local ones only as far as the
measure falls within their area and object; the others for every scope. -/
def mayExerciseN2 (s : AssocScope) (alinea : Char) (withinArea : Bool) : Bool :=
  if alinea = 'c' then s == .national
  else if (alinea = 'a' || alinea = 'b') && s != .national then withinArea
  else true

/-- Source: DL 372/1990 [corpo] art. 9 n.º 6 (vigor 2006-07-05). Consultation on education legislation: at least
8 days from when the draft is made available. -/
def consultationPeriodValid (days : Nat) : Bool := decide (days ≥ 8)

/-- Source: DL 372/1990 [corpo] art. 14 n.º 2 (vigor 2006-07-05). Use of premises for meetings is requested at least
five days in advance. -/
def roomRequestTimely (request meeting : Date) : Bool := decide (request.addDays 5 ≤ meeting)

/-- School bodies whose meetings carry a day credit (art. 15 n.º 2). -/
inductive SchoolBody | assembly | pedagogicalCouncil | classCouncil | municipalCouncil | childProtection
  deriving DecidableEq, Repr

/-- A credit: `days` per `months` months, or one per meeting. -/
inductive DayCredit | per (days months : Nat) | perMeeting
  deriving DecidableEq, Repr

/-- Source: DL 372/1990 [corpo] art. 15 n.º 2 (vigor 2006-07-05). Paid day credit: assembly 1 per quarter,
pedagogical council 1 per month, class council 1 per quarter, municipal council each meeting, CPCJ 1 per
two months. -/
def credit : SchoolBody → DayCredit
  | .assembly => .per 1 3
  | .pedagogicalCouncil => .per 1 1
  | .classCouncil => .per 1 3
  | .municipalCouncil => .perMeeting
  | .childProtection => .per 1 2

structure AbsenceEffect where
  justified : Bool
  paid : Bool
  countsAsService : Bool
  mealAllowance : Bool
  deriving DecidableEq, Repr

inductive AbsenceKind
  /-- n.º 1: officers of parents' associations, convened, for art. 9 n.º 2 b) / art. 12 -/
  | associationOfficer (convened : Bool)
  /-- n.º 3: school-body member within the credit -/
  | withinCredit
  /-- n.º 4: beyond the credit, proven to serve the same purpose -/
  | beyondCredit (provenSamePurpose : Bool)
  deriving DecidableEq, Repr

/-- Source: DL 372/1990 [corpo] art. 15 n.os 1, 3, 4 (vigor 2006-07-05). Effects of the absence. -/
def absenceEffect : AbsenceKind → AbsenceEffect
  | .associationOfficer c => ⟨c, false, false, false⟩
  | .withinCredit => ⟨true, true, true, false⟩
  | .beyondCredit p => ⟨p, false, p, false⟩

/-- Source: DL 372/1990 [corpo] art. 15 n.º 5 (vigor 2006-07-05). Absences may be taken in half days (unit: half
days). -/
def absenceUnitHalfDays : Nat := 1

/-- No absence under art. 15 ever carries the meal allowance, and only absences within the credit are paid. -/
theorem absence_paid_iff_within (k : AbsenceKind) :
    (absenceEffect k).mealAllowance = false ∧ ((absenceEffect k).paid = true ↔ k = .withinCredit) := by
  cases k <;> simp [absenceEffect]

/-! ## DL 335/97 arts. 5, 7, 9, 11 (FET) -/

/-- Source: DL 335/1997 [corpo] art. 5 n.º 1 a) (vigor 2021-02-27). The annual portaria share of coercive
collections may not exceed 5 %. -/
def portariaShareValid (r : Rate) : Bool := decide (0 ≤ r ∧ r ≤ 5000)

/-- Source: DL 335/1997 [corpo] art. 5 n.º 1 f) (vigor 2021-02-27). 15 % of the fees of arts. 6-10 and 13 of the
Reforma Aduaneira table. -/
def customsFeeShare : Rate := 15000

/-- Source: DL 335/1997 [corpo] art. 5 n.º 1 h) (vigor 2021-02-27). 4 % of the amounts retained as collection costs
of EU customs duties. -/
def collectionCostShare : Rate := 4000

/-- Source: DL 335/1997 [corpo] art. 5 n.os 1, 2 (vigor 2021-02-27). Revenue from the listed bases, in 10⁻⁵ cent
(portaria share `r` of coercive collections; f) and h) shares). The FET may not borrow (n.º 2): loans
are not a revenue. -/
def fetRevenue (r : Rate) (coercive customsFees collectionCosts : Cents) : Int :=
  scaled coercive r + scaled customsFees customsFeeShare + scaled collectionCosts collectionCostShare

/-- Source: DL 335/1997 [corpo] art. 7 n.os 1, 2 (vigor 1900-01-01). Spending in a year is capped at 80 % of the
assets on 31 December of the previous year; the rest is the reserve. -/
def spendingCap (assetsPrevYear : Cents) : Cents := assetsPrevYear * 80 / 100

/-- Source: DL 335/1997 [corpo] art. 7 n.º 3 (vigor 1900-01-01). When funds fall short of what is needed, every
maximum compensation falls in the proportion of the shortfall: max × available / needed. -/
def reducedMaximum (maxComp needed available : Cents) : Cents :=
  if available < needed then maxComp * available / needed else maxComp

/-- Source: DL 335/1997 [corpo] art. 9 n.os 1, 3 (vigor 2017-09-08). Board: AT director-general (chair), two AT
managers, two AT workers; members b) and c) serve 3-year terms renewable for equal periods without limit. -/
def boardSize : Nat := 1 + 2 + 2
/-- Source: DL 335/1997 [corpo] art. 9 n.º 3 (vigor 2017-09-08). Term of members b) and c), in years. -/
def boardTermYears : Nat := 3
/-- Source: DL 335/1997 [corpo] art. 9 n.º 3 (vigor 2017-09-08). Renewals allowed: unlimited. -/
def boardMayRenew (_renewalsSoFar : Nat) : Bool := true

/-- Source: DL 335/1997 [corpo] art. 11 n.º 4 (vigor 2017-09-08). Fiscal único: 3-year term, renewable once. -/
def auditorTermYears : Nat := 3
/-- Source: DL 335/1997 [corpo] art. 11 n.º 4 (vigor 2017-09-08). The fiscal único may be renewed only once. -/
def auditorMayRenew (renewalsSoFar : Nat) : Bool := decide (renewalsSoFar < 1)

/-- The proportional cut never raises a maximum. -/
theorem reduced_maximum_bounds (m need avail : Cents) (hm : 0 ≤ m) (hn : 0 < need) :
    reducedMaximum m need avail ≤ m := by
  unfold reducedMaximum
  simp only [Cents] at *
  split
  · have : m * avail ≤ m * need := Int.mul_le_mul_of_nonneg_left (by omega) hm
    have h2 : m * avail / need ≤ m * need / need := Int.ediv_le_ediv hn this
    rwa [Int.mul_ediv_cancel _ (by omega)] at h2
  · exact Int.le_refl _

/-- Board members may serve any number of terms, the fiscal único at most two (6 years). -/
theorem board_vs_auditor_terms :
    (∀ k, boardMayRenew k = true) ∧ auditorMayRenew 0 = true ∧ auditorMayRenew 1 = false ∧
      auditorTermYears * 2 = 6 := by
  refine ⟨fun _ => rfl, rfl, rfl, rfl⟩

/-! ## DL 187/99 arts. 8, 9 (Lojas do Cidadão) -/

inductive DayKind | weekday | saturday | sunday | holiday
  deriving DecidableEq, Repr

/-- Source: DL 187/1999 [corpo] art. 8 n.os 1, 2 (vigor 2026-02-01). Opening window in minutes after midnight:
8:15-20:00 Monday to Friday, 8:15-14:15 Saturday, closed Sundays and holidays. -/
def openingWindow : DayKind → Option (Nat × Nat)
  | .weekday => some (8 * 60 + 15, 20 * 60)
  | .saturday => some (8 * 60 + 15, 14 * 60 + 15)
  | _ => none

/-- Source: DL 187/1999 [corpo] art. 9 n.º 1 (vigor 2026-02-01). Compulsory uninterrupted public service:
8:30-19:30 Monday to Friday, 8:30-14:00 Saturday. -/
def serviceWindow : DayKind → Option (Nat × Nat)
  | .weekday => some (8 * 60 + 30, 19 * 60 + 30)
  | .saturday => some (8 * 60 + 30, 14 * 60)
  | _ => none

/-- Source: DL 187/1999 [corpo] art. 8 n.º 3 (vigor 2026-02-01). Opening window possibly reduced by despacho
(`reduced` replaces it when present). Art. 9 n.º 2 allows the same for the service window. -/
def effectiveWindow (base : Option (Nat × Nat)) (reduced : Option (Nat × Nat)) : Option (Nat × Nat) :=
  match base, reduced with
  | some _, some r => some r
  | b, _ => b

/-- Source: DL 187/1999 [corpo] art. 9 n.º 3 (vigor 2026-02-01). Service is in person and needs no compulsory
prior booking. -/
def bookingCompulsory : Bool := false

/-- `inner` lies within `outer` (both closed, or both open with inclusion). -/
def windowWithin (outer inner : Option (Nat × Nat)) : Bool :=
  match outer, inner with
  | some (o, c), some (s, e) => decide (o ≤ s ∧ e ≤ c)
  | none, none => true
  | _, _ => false

/-- Without reductions, the public-service window lies inside the opening window (15 minutes before; 30 minutes
after on weekdays, 15 on Saturdays), and both are closed on Sundays and holidays. -/
theorem service_within_opening (d : DayKind) :
    windowWithin (openingWindow d) (serviceWindow d) = true := by
  cases d <;> decide

/-! ## DL 172/99 art. 16 -/

/-- Source: DL 172/1999 [corpo] art. 16 (vigor 1900-01-01). Deeds and registrations whose sole object is the
art. 5 restriction or authorisation are free of fees if made within five years of entry into force
(`entry` is a parameter: the act has no entry-into-force article in the DB). -/
def warrantAmendmentExempt (entry actDate : Date) (soleObject : Bool) : Bool :=
  soleObject && decide (entry ≤ actDate) && decide (actDate ≤ addYears entry 5)

/-! ## DL 466/99 (pensão de preço de sangue) -/

/-- Categories of art. 2. -/
inductive BloodCat
  | military | civilianIncorporated | disabledForces | justiceSecurity | health | radiation
  | civilProtection | publicEmergency | officeHolder
  deriving DecidableEq, Repr

inductive BloodEvent | death | disappearanceInCampaign | absolutePermanentIncapacity
  deriving DecidableEq, Repr

/-- Source: DL 466/1999 [corpo] art. 2 (vigor 1900-01-01). Whether the event originates the pension: n.º 1 death
linked to service (`linked`: in and because of service / duty, as each alínea requires), for disabled
servicemen death with incapacity ≥ 60 %; n.º 2 disappearance in campaign equals death for a) and b);
n.º 3 death or absolute permanent incapacity of office holders, in and because of their functions. -/
def originatesPension (c : BloodCat) (e : BloodEvent) (linked : Bool) (disabilityPct : Nat) : Bool :=
  match c, e with
  | .officeHolder, .death | .officeHolder, .absolutePermanentIncapacity => linked
  | .disabledForces, .death => decide (disabilityPct ≥ 60)
  | .military, .disappearanceInCampaign | .civilianIncorporated, .disappearanceInCampaign => true
  | .officeHolder, _ => false
  | _, .death => linked
  | _, _ => false

/-- Only office holders (n.º 3) acquire the pension through their own incapacity; for the others, art. 2
requires death (or, for a) and b), disappearance). -/
theorem incapacity_only_office_holders (c : BloodCat) (l : Bool) (p : Nat) :
    originatesPension c .absolutePermanentIncapacity l p = true → c = .officeHolder := by
  cases c <;> simp [originatesPension]

/-- The 60 % threshold of n.º 1 c) is a cliff. -/
theorem disabled_threshold : originatesPension .disabledForces .death false 59 = false ∧
    originatesPension .disabledForces .death false 60 = true := by decide

inductive Claimant | spouse | exSpouse | art2020 | descendant | carer | ascendant | sibling
  deriving DecidableEq, Repr

structure ClaimantFacts where
  age : Nat
  enrolledSecondary : Bool
  enrolledHigher : Bool
  absolutelyIncapable : Bool
  /-- spouse: living in "comunhão de mesa e habitação" at death -/
  cohabiting : Bool
  /-- ex-spouse: judicially fixed maintenance at death -/
  maintenanceRight : Bool
  /-- ex-spouse: remarried or in the art. 2020 CC situation -/
  remarriedOr2020 : Bool
  /-- art. 2020 CC: judgment fixing maintenance (even provisional) -/
  maintenanceJudgment : Bool
  orphanBoth : Bool
  deriving Repr

/-- Source: DL 466/1999 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Descendants: under 18, or under 21 in secondary
education, or under 25 in higher education, or absolutely and permanently incapable. -/
def descendantQualifies (f : ClaimantFacts) : Bool :=
  decide (f.age < 18) || (decide (f.age < 21) && f.enrolledSecondary) ||
    (decide (f.age < 25) && f.enrolledHigher) || f.absolutelyIncapable

/-- Source: DL 466/1999 [corpo] art. 8 (vigor 1900-01-01). Special requirements per claimant (n.os 1-6). -/
def meetsSpecialRequirements (k : Claimant) (f : ClaimantFacts) : Bool :=
  match k with
  | .spouse => f.cohabiting
  | .exSpouse => f.maintenanceRight && !f.remarriedOr2020
  | .art2020 => f.maintenanceJudgment
  | .descendant => descendantQualifies f
  | .carer | .ascendant => decide (f.age > 65) || f.absolutelyIncapable
  | .sibling => descendantQualifies f && f.orphanBoth

/-- Source: DL 466/1999 [corpo] art. 8 n.º 3 (vigor 1900-01-01). For the art. 2020 claimant the pension runs from
the 1st of the month after the request. -/
def art2020Start (request : Date) : Date := firstOfNextMonth request

/-- Ascendants must be over 65: at exactly 65, a capable ascendant does not qualify. -/
theorem ascendant_65_excluded (f : ClaimantFacts) (h : f.age = 65) (hi : f.absolutelyIncapable = false) :
    meetsSpecialRequirements .ascendant f = false := by
  simp [meetsSpecialRequirements, h, hi]

/-- Source: DL 466/1999 [corpo] art. 9 n.os 1, 2 (vigor 1900-01-01). 70 % for the author himself or art. 5 n.º 1 a)
claimants, 50 % for the others. -/
def pensionRate (authorOrFirstGroup : Bool) : Rate := if authorOrFirstGroup then 70000 else 50000

/-- Source: DL 466/1999 [corpo] art. 9 n.os 3-5 (vigor 1900-01-01). Base: the remuneration at the date of the facts,
not below GNR soldier step 1 (n.º 3); if no link to the State, twice the minimum wage (n.º 5). -/
def pensionBase (linkedToState : Bool) (remuneration gnrFloor minWage : Cents) : Cents :=
  if linkedToState then max remuneration gnrFloor else 2 * minWage

/-- Source: DL 466/1999 [corpo] art. 9 (vigor 1900-01-01). Monthly pension in 10⁻⁵ cent. -/
def bloodPension (authorOrFirstGroup linked : Bool) (rem gnr mw : Cents) : Int :=
  scaled (pensionBase linked rem gnr mw) (pensionRate authorOrFirstGroup)

/-- Source: DL 466/1999 [corpo] art. 9 n.º 6 (vigor 1900-01-01). Payment suspended until a third-party indemnity
for patrimonial damage is exhausted by the pension: number of months suspended. -/
def suspensionMonths (indemnity monthlyPension : Cents) : Nat :=
  if monthlyPension ≤ 0 then 0 else ((indemnity + monthlyPension - 1) / monthlyPension).toNat

/-- The pension is monotone in the remuneration and the floor binds below it. -/
theorem pension_monotone (a l : Bool) (r₁ r₂ g m : Cents) (h : r₁ ≤ r₂) :
    bloodPension a l r₁ g m ≤ bloodPension a l r₂ g m := by
  unfold bloodPension scaled pensionBase pensionRate
  have hr : (0 : Int) ≤ (if a = true then 70000 else 50000) := by split <;> decide
  apply Int.mul_le_mul_of_nonneg_right _ hr
  split
  · exact Int.max_le.mpr ⟨Int.le_trans h (Int.le_max_left _ _), Int.le_max_right _ _⟩
  · exact Int.le_refl _

/-- Source: DL 466/1999 [corpo] art. 12 n.os 1-3 (vigor 1900-01-01). Start of payment: month after the death (or,
for the author, after the incapacity is verified) if requested within two years; otherwise month after the
petition. Minors / incapable persons without representative are not bound by the window (n.º 2). -/
def paymentStart (event petition : Date) (exemptFromWindow : Bool) : Date :=
  if exemptFromWindow || decide (petition ≤ addYears event 2) then firstOfNextMonth event
  else firstOfNextMonth petition

/-- Filing one day late costs almost two years of arrears. -/
theorem late_filing_cliff :
    paymentStart ⟨2020, 3, 10⟩ ⟨2022, 3, 10⟩ false = ⟨2020, 4, 1⟩ ∧
    paymentStart ⟨2020, 3, 10⟩ ⟨2022, 3, 11⟩ false = ⟨2022, 4, 1⟩ := by decide

inductive JoinMode | mandatory | optional | individual
  deriving DecidableEq, Repr

/-- Source: DL 466/1999 [corpo] art. 17 (vigor 1900-01-01). Requests are individual, except: a) spouse-type
claimants include descendants under 18 in their charge; b) tutors include all wards; c) ascendants may file
together. -/
def joinMode (applicant : Claimant) (isTutorOfOther : Bool) (otherIsAscendant : Bool)
    (otherIsDescendantUnder18InCharge : Bool) : JoinMode :=
  if isTutorOfOther then .mandatory
  else if (applicant == .spouse || applicant == .exSpouse || applicant == .art2020) &&
      otherIsDescendantUnder18InCharge then .mandatory
  else if applicant == .ascendant && otherIsAscendant then .optional
  else .individual

/-- Source: DL 466/1999 [corpo] art. 18 n.os 2, 3 (vigor 1900-01-01). Authorities supply the documents within
20 working days; the process is free and exempt from stamp duty. -/
def documentsSuppliedInTime (workingDays : Nat) : Bool := decide (workingDays ≤ 20)
/-- Source: DL 466/1999 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Fees and stamp duty on the process. -/
def processFee : Cents := 0

/-! ### Art. 30 and the cross-reference to art. 12 n.º 2 -/

structure Beneficiary where
  /-- minor, interdict or incapable adult: the group of art. 12 n.º 2 -/
  art12n2Group : Bool
  /-- pension subject to the household-income deduction of art. 11 n.º 3 -/
  incomeTested : Bool
  deriving DecidableEq, Repr

/-- Source: DL 466/1999 [corpo] art. 30 n.º 1 (vigor 1900-01-01). Deadline for the yearly income declaration:
31 May. -/
def incomeProofDeadline (year : Nat) : Date := ⟨year, 5, 31⟩

/-- Source: DL 466/1999 [corpo] art. 30 n.º 1 (vigor 1900-01-01). By the letter of the wrong
reference alone: the beneficiaries of the pensions "a que se refere o n.º 2 do artigo 12.º". The
sense of the rule is `obligedIntended`. -/
def obligedLiteral (b : Beneficiary) : Bool := b.art12n2Group

/-- The sense of art. 30 n.º 1: the beneficiaries of art. 11 n.º 3, the only income test of the
act. -/
def obligedIntended (b : Beneficiary) : Bool := b.incomeTested

/-- Source: DL 466/1999 [corpo] art. 30 n.º 2 (vigor 1900-01-01). Failure to deliver by 31 May suspends payment
at once; it is due again from the 1st of the month after delivery (`none`: still suspended). -/
def resumeDate (obliged : Beneficiary → Bool) (b : Beneficiary) (year : Nat)
    (delivery : Option Date) : Option Date :=
  if !obliged b then some (incomeProofDeadline year)  -- never suspended
  else match delivery with
    | some d => if d ≤ incomeProofDeadline year then some (incomeProofDeadline year)
                else some (firstOfNextMonth d)
    | none => none

/-- Source: DL 466/1999 [corpo] art. 30 n.º 3 (vigor 1900-01-01). By the letter of the wrong
reference alone: the n.os 2 and 3 of art. 12 impose no duty on the beneficiary, so no receipt is "em
violação" of them. The rule itself is about pensions that depend on income (art. 11 n.º 3). -/
def repaymentOwedLiteral (_b : Beneficiary) (_amountReceived : Cents) : Cents := 0

/-- Finding: art. 30 n.º 1 cites art. 12 n.º 2, which does not concern income. By that letter alone
the duty would miss the adult whose pension is income-tested and catch a minor whose pension is not;
read as art. 11 n.º 3, as its subject shows, it binds the first and not the second. -/
theorem art30_literal_misses_income_tested :
    let adult : Beneficiary := ⟨false, true⟩
    let minor : Beneficiary := ⟨true, false⟩
    resumeDate obligedLiteral adult 2025 none = some ⟨2025, 5, 31⟩ ∧
    resumeDate obligedIntended adult 2025 none = none ∧
    resumeDate obligedLiteral minor 2025 none = none ∧
    resumeDate obligedIntended minor 2025 none = some ⟨2025, 5, 31⟩ := by decide

/-- Finding: art. 30 n.º 3 cites art. 12 n.os 2 and 3, which cannot be breached by receiving a
pension. By that letter alone there would be no repayment; it is not the effect of the law. -/
theorem art30_literal_no_repayment (b : Beneficiary) (x : Cents) : repaymentOwedLiteral b x = 0 := rfl

end Law.Acts.Varios.P1865
