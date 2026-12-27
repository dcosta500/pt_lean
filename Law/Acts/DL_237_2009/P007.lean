import Law.Common
import Law.Prazos.Counting

/-!
# DL 237/2009 (produtos de uso veterinário, PUV), batch 007: manufacture, wholesale, export, sale authorisation,
# renewal, revocation and suspension, special authorisation, trials, sanctions, transitional rules

## Articles formalized
DL 237/2009 arts. 5 (manufacturing authorisation: 15-day evaluation, suspension, 120-day correction, 10-day change
notice), 6 (manufacturer obligations, 5-year records, subcontracting), 8 (wholesaler obligations, permitted
recipients), 11 (export), 14 (sale-authorisation application: withdrawal periods, 30/60-day deadlines, tacit
approval, 30-day correction), 15 (expert remuneration: 15 % of the fee per expert), 24 (5-year validity and
renewal), 26 (revocation grounds), 27 (suspension/prohibition, 90-day cure period), 28 (special sale authorisation,
5 days), 29 (trials, 30-day decision and report), 34 (accessory sanctions, 2-year cap), 35 (coima proceeds split),
40 (return of documentation, 30 / 60 days), 41 (transitional rules), 44 (entry into force).

## Modelling choices and readings
* Periods in days: «Salvo disposição em contrário, todos os prazos previstos no presente
  decreto-lei são fixados em dias consecutivos e contados nos termos do disposto no artigo 279.º
  do Código Civil» (DL 237/2009 [corpo] art. 39 n.º 5, vigor 1900-01-01). No article of this batch
  says otherwise. The last day is `ccEnd`: an end on a Sunday or a holiday moves to the first
  working day (CC art. 279 e)), and a Saturday counts as one. The 15 days of art. 5 n.º 2 are two
  weeks (d)); counted to the letter, they end one day later. Days are day numbers (`Date.toDays`).
* Art. 5 n.º 4 fixes only the last day of the notice of a change: who tells the authority earlier
  is not worse off, so no first day is checked. Art. 29 n.º 4 is different: it needs the trial
  finished.
* A period suspended (arts. 5 n.º 3, 14 n.º 6) starts later by the number of suspended days, and
  only the new end moves.
* Two counts do not move with a Sunday or a holiday: the window of art. 24 n.º 1 a), which is
  counted back from the termo, and the entry into force (art. 44), which is not a period for an
  act.
* Judgment facts ("adequados e suficientes", "inconfundível", "nocivo", "adequado") are `Bool` inputs.
* Art. 8 c): "a explorações pecuárias e a organizações de produtores pecuários (OPP) que possuam um médico
  veterinário como responsável" can be read with the vet requirement on OPP only or on both. Both readings are
  encoded; they differ exactly for a livestock holding without a responsible vet (`art8_readings_differ`).
* Art. 24 n.º 1 a): "nos 90 dias anteriores ao termo" read as a window [termo − 90, termo) on day indices; a request
  filed earlier is literally outside the window (`art24_early_request_untimely`). The termo is five years after the
  grant, on day indices as `grant + 5 * 365 + leap days`, which is left as an input `termo`.
* Art. 24 n.º 4 applies the art. 14 n.os 4 e 5 deadlines to renewals. A first-renewal request filed in the last
  60 days before the termo can, under those deadlines, be decided after the authorisation has ended; the act says
  nothing about the interim (`art24_decision_may_postdate_termo`). Noted, not reported as a finding: the tacit
  approval of art. 14 n.º 5 and general administrative law may cover it.
* Art. 35: the DB text (vigor 2021-07-28) has two n.os 3: the 10/30/60 split and the RJCE rule for "contraordenações
  económicas". Read as: economic contraordenações follow the RJCE (a parameter), others the 10/30/60 split. The
  duplicated number is a DB/amendment artefact (note only).
* Art. 44: entry into force 30 days after publication (2009-09-15, from the DB header), modelled as
  `addDays publication 30` = 2009-10-15. Arts. 40 n.º 2 and 41 n.º 6 count from that date.
* Art. 26 i): «período superior a três anos» is read from date to date (DL 47344/1966 [anexo] art.
  279 c)): from the day after the one on which the three years end. The last day does not move.

## Notes (not findings)
* `art15_remainder_negative_from_seven`, `art15_six_experts_ok`: with 7 or more experts the shares
  of art. 15 n.º 6 («repartida em 15 % para cada perito interveniente, revertendo o remanescente da
  taxa para a autoridade competente») exceed the fee. This was a finding and was withdrawn: it is an
  arithmetic property of the percentage. The rule presupposes a remainder, and n.º 2 («Sempre que
  considere necessário […] pode solicitar pareceres») leaves the number of experts to the authority,
  which can keep it at six or fewer.

## Findings
None.

## Left out
Art. 5 n.º 1 good-practice rules (portaria), art. 6 n.º 1 b)/d) (open-textured duties), art. 15 n.os 1-5
(procedure and competence), art. 24 n.º 2 (contents of the request), art. 35 n.os 1-2 (competence), art. 41
n.os 2-4 (references to DL 148/2008 and DL 232/99; only the scope-of-application switch is encoded).
-/

namespace Law.Acts.DL_237_2009.P007

open Law
open Law.Prazos (ccEnd ccEnd_ge ccEnd_mono pt)

/-! ### Art. 5 — manufacturing authorisation -/

/-- Source: DL 237/2009 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Manufacturing is authorised only with adequate and
sufficient premises and equipment able to ensure quality and good manufacturing practice (judgment inputs). -/
def art5_manufactureAuthorisable (adequatePremises adequateEquipment ensuresQualityAndGMP : Bool) : Bool :=
  adequatePremises && adequateEquipment && ensuresQualityAndGMP

/-- Last day for the evaluation: 15 days from receipt, after any days of suspension.

Source: DL 237/2009 [corpo] art. 5 n.os 2 e 3 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art5EvaluationDeadline (received suspendedDays : Nat) : Nat :=
  ccEnd pt (received + suspendedDays) 15

/-- The file is archived if the deficiencies remain after the 120-day maximum correction period,
counted from the authority's request.

Source: DL 237/2009 [corpo] art. 5 n.º 3 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art5Archived (correctionRequested : Nat) (correctedOn : Option Nat) (now : Nat) : Bool :=
  let limit := ccEnd pt correctionRequested 120
  match correctedOn with
  | some c => decide (limit < c) && decide (limit < now)
  | none => decide (limit < now)

/-- A change to the manufacturer authorisation is notified in time: within 10 days of its
occurrence. A notice given before the change is not late.

Source: DL 237/2009 [corpo] art. 5 n.º 4 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art5ChangeNoticeTimely (occurred notified : Nat) : Bool :=
  decide (notified ≤ ccEnd pt occurred 10)

/-- A change on 5 March 2026: the tenth day is Sunday 15 March, and the notice of Monday 16 is in
time. -/
theorem art5_changeNotice_sunday :
    art5ChangeNoticeTimely (Date.toDays ⟨2026, 3, 5⟩) (Date.toDays ⟨2026, 3, 16⟩) = true ∧
      art5ChangeNoticeTimely (Date.toDays ⟨2026, 3, 5⟩) (Date.toDays ⟨2026, 3, 17⟩) = false := by
  decide +kernel

/-! ### Art. 6 — manufacturer obligations -/

/-- Source: DL 237/2009 [corpo] art. 6 n.º 1 e) (vigor 1900-01-01). Batch records of PUV sold or dispensed are kept
for five years. -/
def art6_recordYears : Nat := 5

/-- Source: DL 237/2009 [corpo] art. 6 n.º 1 a) e e) (vigor 1900-01-01). Manufacturer compliance with the computable
duties: only authorised PUV, and the record still held while fewer than five years have elapsed. -/
def art6_compliant (allProductsAuthorised : Bool) (yearsSinceTransaction : Nat) (recordHeld : Bool) : Bool :=
  allProductsAuthorised && (decide (art6_recordYears ≤ yearsSinceTransaction) || recordHeld)

/-- Source: DL 237/2009 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Subcontracting of manufacturing phases or controls
is allowed iff the contractor holds a manufacturing authorisation and the authority has been informed. -/
def art6_subcontractAllowed (contractorAuthorised authorityInformed : Bool) : Bool :=
  contractorAuthorised && authorityInformed

/-! ### Art. 8 — wholesale distribution -/

/-- Recipients of a wholesaler (art. 8 c)). -/
inductive Recipient where
  | wholesaler | retailer | pharmacy | veterinarian | vetCentre | teachingResearch
  | livestockHolding (hasResponsibleVet : Bool)
  | producerOrganisation (hasResponsibleVet : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 237/2009 [corpo] art. 8 c) (vigor 1900-01-01). Permitted recipient, reading A: the responsible-vet
requirement attaches only to OPP. -/
def art8_permittedRecipientA : Recipient → Bool
  | .wholesaler | .retailer | .pharmacy | .veterinarian | .vetCentre | .teachingResearch => true
  | .livestockHolding _ => true
  | .producerOrganisation v => v
  | .other => false

/-- Source: DL 237/2009 [corpo] art. 8 c) (vigor 1900-01-01). Permitted recipient, reading B: the responsible-vet
requirement attaches to both livestock holdings and OPP. -/
def art8_permittedRecipientB : Recipient → Bool
  | .wholesaler | .retailer | .pharmacy | .veterinarian | .vetCentre | .teachingResearch => true
  | .livestockHolding v => v
  | .producerOrganisation v => v
  | .other => false

/-- A wholesale dispensing event (art. 8 a)-d), f)). -/
structure Dispensing where
  supplierAuthorised : Bool
  packagingIntact : Bool
  hasSaleAuthorisation : Bool
  recipient : Recipient
  withdrawnFromMarket : Bool
  storedPerLabel : Bool

/-- Source: DL 237/2009 [corpo] art. 8 a) b) c) d) f) (vigor 1900-01-01). A dispensing is lawful under the
wholesaler duties (with the art. 8 c) reading as parameter). -/
def art8_dispensingLawful (permitted : Recipient → Bool) (x : Dispensing) : Bool :=
  x.supplierAuthorised && x.packagingIntact && x.hasSaleAuthorisation && permitted x.recipient
    && !x.withdrawnFromMarket && x.storedPerLabel

/-- Source: DL 237/2009 [corpo] art. 8 e) (vigor 1900-01-01). Transaction records are kept for five years. -/
def art8_recordYears : Nat := 5

/-- Source: DL 237/2009 [corpo] art. 8 g) (vigor 1900-01-01). Changes to the art. 7 n.os 2 e 3 information must be
reported to the DGV before they are made. -/
def art8_changeReportedInTime (reported changed : Nat) : Bool := decide (reported < changed)

/-- The two readings of art. 8 c) differ exactly for livestock holdings without a responsible vet. -/
theorem art8_readings_differ (r : Recipient) :
    art8_permittedRecipientA r ≠ art8_permittedRecipientB r ↔ r = .livestockHolding false := by
  cases r with
  | livestockHolding v => cases v <;> decide
  | producerOrganisation v => cases v <;> decide
  | _ => decide

/-- Reading B is stricter than reading A. -/
theorem art8_B_stricter (r : Recipient) :
    art8_permittedRecipientB r = true → art8_permittedRecipientA r = true := by
  cases r <;> simp [art8_permittedRecipientA, art8_permittedRecipientB]

/-! ### Art. 11 — export -/

/-- Why a PUV was withdrawn from the market, if it was (art. 11 n.º 4). -/
inductive Withdrawal where
  | none | publicHealth | animalHealth | environment | otherReason
  deriving DecidableEq, Repr

/-- Source: DL 237/2009 [corpo] art. 11 n.os 1 e 4 (vigor 1900-01-01). Export is allowed iff the PUV is made by a
holder of a manufacturing authorisation and was not withdrawn for public-health, animal-health or environmental
reasons. -/
def art11_exportAllowed (madeByAuthorisedManufacturer : Bool) (w : Withdrawal) : Bool :=
  madeByAuthorisedManufacturer &&
    match w with
    | .publicHealth | .animalHealth | .environment => false
    | .none | .otherReason => true

/-- Source: DL 237/2009 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Packaging, labelling and presentation rules apply
unless the PUV is exclusively for export. -/
def art11_labellingRulesApply (exclusivelyForExport : Bool) : Bool := !exclusivelyForExport

/-- Last day to issue the export certificates: 10 days from the request by the manufacturer, the
exporter or the importing third-country authority.

Source: DL 237/2009 [corpo] art. 11 n.º 3 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art11CertificateDeadline (requested : Nat) : Nat := ccEnd pt requested 10

/-! ### Art. 14 — sale-authorisation application -/

/-- Food commodities for withdrawal periods (art. 14 n.º 3 b)). -/
inductive Commodity where
  | eggs | milk | meat | fish
  deriving DecidableEq, Repr

/-- Unit of a withdrawal period. -/
inductive WUnit where
  | days | degreeDays
  deriving DecidableEq, Repr

/-- Source: DL 237/2009 [corpo] art. 14 n.º 3 b) i)-iv) (vigor 1900-01-01). Minimum withdrawal period when MRL
extrapolation is impossible: 7 days eggs, 7 days milk, 28 days meat (poultry and mammals, incl. fat and offal),
500 degree-days fish. -/
def art14_minWithdrawal : Commodity → Nat × WUnit
  | .eggs => (7, .days)
  | .milk => (7, .days)
  | .meat => (28, .days)
  | .fish => (500, .degreeDays)

/-- Active-substance situation of a PUV for food-producing animals (art. 14 n.os 2-3). -/
structure Substances where
  inAnnexesIToIIIor434_97 : Bool     -- all active substances in annexes i-iii of Reg. 2377/90 or Reg. 434/97
  equineNotForConsumption : Bool     -- destined to equines declared not for human consumption (n.º 3 a))
  speciesWithoutMRL : Bool           -- species for which no MRL is established (n.º 3 b))
  extrapolationPossible : Bool
  extrapolatedPeriodsAdequate : Bool
  /-- proposed withdrawal period for each commodity, in the unit of `art14_minWithdrawal` -/
  proposed : Commodity → Nat

/-- Source: DL 237/2009 [corpo] art. 14 n.os 2 e 3 (vigor 1900-01-01). Substance condition for a sale authorisation
of a PUV for food-producing animals: annex substances, or the equine derogation, or the no-MRL derogation with
adequate extrapolated periods or at least the minimum periods. -/
def art14_substancesOk (s : Substances) : Bool :=
  s.inAnnexesIToIIIor434_97 || s.equineNotForConsumption ||
    (s.speciesWithoutMRL &&
      (if s.extrapolationPossible then s.extrapolatedPeriodsAdequate
       else [Commodity.eggs, .milk, .meat, .fish].all fun c => decide ((art14_minWithdrawal c).1 ≤ s.proposed c)))

/-- Source: DL 237/2009 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The proposed name must be unique and not
confusable with the product, other PUV, veterinary biocides or veterinary medicines (judgment inputs). -/
def art14_nameOk (unique notConfusing : Bool) : Bool := unique && notConfusing

/-- Last day for the validation: 30 days after receipt, after any days of suspension.

Source: DL 237/2009 [corpo] art. 14 n.os 4 e 6 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art14ValidationDeadline (received suspendedDays : Nat) : Nat :=
  ccEnd pt (received + suspendedDays) 30

/-- Last day for the decision: 60 days from the entry of the application, after any days of
suspension.

Source: DL 237/2009 [corpo] art. 14 n.os 5 e 6 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art14DecisionDeadline (received suspendedDays : Nat) : Nat :=
  ccEnd pt (received + suspendedDays) 60

/-- An application of 4 March 2026: the 60th day is Sunday 3 May, and a refusal of Monday 4 is still
in time, so there is no tacit approval on that day. -/
theorem art14_decision_sunday :
    Date.ofDays (art14DecisionDeadline (Date.toDays ⟨2026, 3, 4⟩) 0) = ⟨2026, 5, 4⟩ := by
  decide +kernel

/-- Source: DL 237/2009 [corpo] art. 14 n.º 5 (vigor 1900-01-01). Tacit approval if no decision by the deadline. -/
def art14TacitlyApproved (received suspendedDays : Nat) (decidedOn : Option Nat) (now : Nat) :
    Bool :=
  match decidedOn with
  | some d => decide (art14DecisionDeadline received suspendedDays < d) &&
              decide (art14DecisionDeadline received suspendedDays < now)
  | none => decide (art14DecisionDeadline received suspendedDays < now)

/-- The file is archived if deficiencies remain after the 30-day maximum correction period.

Source: DL 237/2009 [corpo] art. 14 n.º 6 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art14Archived (correctionRequested : Nat) (correctedOn : Option Nat) (now : Nat) : Bool :=
  let limit := ccEnd pt correctionRequested 30
  match correctedOn with
  | some c => decide (limit < c) && decide (limit < now)
  | none => decide (limit < now)

/-- The validation never falls due after the decision, for the same suspension. -/
theorem art14_validation_not_after_decision (r s : Nat) :
    art14ValidationDeadline r s ≤ art14DecisionDeadline r s :=
  ccEnd_mono pt (r + s) (by decide)

/-- The equine and no-MRL derogations are real: a PUV with non-annex substances can still qualify. -/
theorem art14_derogation_example :
    art14_substancesOk ⟨false, false, true, false, false, fun c => (art14_minWithdrawal c).1⟩ = true := by decide

/-! ### Art. 15 — expert remuneration -/

/-- Source: DL 237/2009 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Share of the fee per intervening expert: 15 %
(milli-percent). -/
def art15_expertShare : Rate := 15000

/-- Source: DL 237/2009 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Total paid to `n` experts, in units of 10⁻⁵ cent
(`scaled`). -/
def art15_expertsTotal (fee : Cents) (n : Nat) : Int := scaled fee art15_expertShare * n

/-- Source: DL 237/2009 [corpo] art. 15 n.º 6 (vigor 1900-01-01). Remainder reverting to the authority, in units of
10⁻⁵ cent. -/
def art15_authorityRemainder (fee : Cents) (n : Nat) : Int := scaled fee 100000 - art15_expertsTotal fee n

/-- Not a finding: with seven or more experts the remainder is negative for any positive fee. It is
an arithmetic property of the 15 %; the authority chooses how many experts it consults (art. 15
n.º 2). -/
theorem art15_remainder_negative_from_seven (fee : Cents) (n : Nat) (hf : 0 < fee) (hn : 7 ≤ n) :
    art15_authorityRemainder fee n < 0 := by
  unfold art15_authorityRemainder art15_expertsTotal art15_expertShare scaled
  unfold Cents at *
  have h : (7 : Int) ≤ n := by exact_mod_cast hn
  have : fee * 100000 * 7 ≤ fee * 100000 * n := Int.mul_le_mul_of_nonneg_left h (by omega)
  have e : fee * 15000 * (n : Int) = 15000 * (fee * n) := by
    rw [Int.mul_comm fee, Int.mul_assoc]
  have e2 : fee * 100000 * (n : Int) = 100000 * (fee * n) := by
    rw [Int.mul_comm fee, Int.mul_assoc]
  rw [e]; rw [e2] at this; omega

/-- With up to six experts the remainder is non-negative. -/
theorem art15_six_experts_ok (fee : Cents) (n : Nat) (hf : 0 ≤ fee) (hn : n ≤ 6) :
    0 ≤ art15_authorityRemainder fee n := by
  unfold art15_authorityRemainder art15_expertsTotal art15_expertShare scaled
  unfold Cents at *
  have h : (n : Int) ≤ 6 := by exact_mod_cast hn
  have : fee * (n : Int) ≤ fee * 6 := Int.mul_le_mul_of_nonneg_left h hf
  have e : fee * 15000 * (n : Int) = 15000 * (fee * n) := by
    rw [Int.mul_comm fee, Int.mul_assoc]
  rw [e]; omega

/-! ### Art. 24 — validity and renewal -/

/-- Source: DL 237/2009 [corpo] art. 24 n.º 1 (vigor 1900-01-01). A sale authorisation is valid for five years. -/
def art24_validityYears : Nat := 5

/-- Source: DL 237/2009 [corpo] art. 24 n.º 1 a) (vigor 1900-01-01). The first-renewal request is timely iff filed
in the 90 days before the termo of the first authorisation; otherwise the authorisation lapses. -/
def art24_firstRenewalTimely (termo request : Nat) : Bool :=
  decide (termo ≤ request + 90) && decide (request < termo)

/-- Source: DL 237/2009 [corpo] art. 24 n.º 1 b) (vigor 1900-01-01). Subsequent renewals are automatic while the
pharmacovigilance reports are sent every three years; otherwise the authorisation is revoked. -/
def art24_subsequentRenewalAutomatic (triennialReportsSent : Bool) : Bool := triennialReportsSent

/-- Source: DL 237/2009 [corpo] art. 24 n.º 4 (vigor 1900-01-01). Renewal decision deadline: the art. 14 n.º 5
deadline (60 days plus suspensions). -/
def art24RenewalDecisionDeadline (request suspendedDays : Nat) : Nat :=
  art14DecisionDeadline request suspendedDays

/-- A request filed more than 90 days before the termo is, read literally, untimely. -/
theorem art24_early_request_untimely (termo request : Nat) (h : request + 90 < termo) :
    art24_firstRenewalTimely termo request = false := by
  simp [art24_firstRenewalTimely]; omega

/-- A timely request filed in the last 60 days may have its decision deadline after the termo. -/
theorem art24_decision_may_postdate_termo (termo request : Nat) (h : termo < request + 60)
    (_ht : art24_firstRenewalTimely termo request = true) (s : Nat) :
    termo < art24RenewalDecisionDeadline request s := by
  have h60 : request + s + 60 ≤ ccEnd pt (request + s) 60 := ccEnd_ge pt (request + s) 60
  unfold art24RenewalDecisionDeadline art14DecisionDeadline
  omega

/-! ### Arts. 26 and 27 — revocation, suspension and prohibition -/

/-- Grounds of art. 26 (all judgment inputs except i)). -/
structure RevocationFacts where
  harmfulToAnimals : Bool          -- a)
  noOrInsufficientEffect : Bool    -- b)
  withdrawalPeriodInadequate : Bool -- c)
  healthProtectionNeeded : Bool    -- d)
  erroneousInformation : Bool      -- e)
  compositionNotAsDeclared : Bool  -- f)
  foodAnimalsAnnexIV : Bool        -- g)
  prohibitedUse : Bool             -- h)
  notMarketedSince : Option Date   -- i) not marketed since this day; `none`: marketed
  today : Date                     -- the day the non-marketing ended, or the current day

/-- Source: DL 237/2009 [corpo] art. 26 a)-i) (vigor 1900-01-01). The director-general may revoke the sale
authorisation iff one of the grounds holds; i) is non-marketing for more than three years. -/
def art26Revocable (f : RevocationFacts) : Bool :=
  f.harmfulToAnimals || f.noOrInsufficientEffect || f.withdrawalPeriodInadequate || f.healthProtectionNeeded
    || f.erroneousInformation || f.compositionNotAsDeclared || f.foodAnimalsAnnexIV || f.prohibitedUse
    || f.notMarketedSince.any (fun d => decide (Law.Prazos.addMonths d 36 < f.today))

/-- Source: DL 237/2009 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Prohibition, withdrawal or suspension is
available on any art. 26 ground, on pharmacovigilance measures, quality defects or health/welfare/environment
grounds. -/
def art27MeasureAvailable (f : RevocationFacts)
    (pharmacovigilance qualityDefect safeguard : Bool) : Bool :=
  art26Revocable f || pharmacovigilance || qualityDefect || safeguard

/-- Source: DL 237/2009 [corpo] art. 27 n.º 3 (vigor 1900-01-01). The cure period granted on suspension may not
exceed 90 days. -/
def art27_curePeriodOk (days : Nat) : Bool := decide (days ≤ 90)

/-- Revocation after suspension becomes possible once the cure period ended without compliance.

Source: DL 237/2009 [corpo] art. 27 n.º 3 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art27RevocableAfterSuspension (suspended curePeriod now : Nat) (complied : Bool) : Bool :=
  art27_curePeriodOk curePeriod && decide (ccEnd pt suspended curePeriod < now) && !complied

/-- Every revocation ground also allows suspension or withdrawal. -/
theorem art26_sub_art27 (f : RevocationFacts) (p q s : Bool) (h : art26Revocable f = true) :
    art27MeasureAvailable f p q s = true := by
  simp [art27MeasureAvailable, h]

/-- On the day the three years end it is not yet a ground; the next day it is. -/
theorem art26_threshold :
    let f : Nat → RevocationFacts := fun d =>
      ⟨false, false, false, false, false, false, false, false, some ⟨2023, 1, 10⟩, ⟨2026, 1, d⟩⟩
    art26Revocable (f 10) = false ∧ art26Revocable (f 11) = true := by decide

/-! ### Art. 28 — special sale authorisation -/

/-- Source: DL 237/2009 [corpo] art. 28 n.os 1 e 3 (vigor 1900-01-01). A special sale authorisation can be granted
to a legally authorised marketer for a health/welfare/environment purpose or for research, analysis or trials (not
for profit), with a reasoned technical opinion and proof of fee payment. -/
def art28_grantable (requesterAuthorised healthPurpose researchPurpose soldForProfit opinion feePaid : Bool) :
    Bool :=
  requesterAuthorised && (healthPurpose || (researchPurpose && !soldForProfit)) && opinion && feePaid

/-- Last day for the special authorisation and for the prior import authorisation: five days from
the request.

Source: DL 237/2009 [corpo] art. 28 n.os 1 e 2 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art28DecisionDeadline (requested : Nat) : Nat := ccEnd pt requested 5

/-! ### Art. 29 — trials -/

/-- Source: DL 237/2009 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Trials with non-authorised PUV need authorisation. -/
def art29_trialNeedsAuthorisation (puvAuthorised : Bool) : Bool := !puvAuthorised

/-- Last day for the decision on a trial: 30 days from the receipt of the request.

Source: DL 237/2009 [corpo] art. 29 n.º 3 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art29DecisionDeadline (received : Nat) : Nat := ccEnd pt received 30

/-- The final report is sent in time: once the trial ended («após finalizado o ensaio») and within
30 days.

Source: DL 237/2009 [corpo] art. 29 n.º 4 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art29ReportTimely (trialEnded reportSent : Nat) : Bool :=
  decide (trialEnded ≤ reportSent) && decide (reportSent ≤ ccEnd pt trialEnded 30)

/-! ### Art. 34 — accessory sanctions -/

/-- Accessory sanctions of art. 34 n.º 1. -/
inductive Accessory where
  | forfeiture | interdiction | fairsBan | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 237/2009 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Maximum duration in years from the decision
becoming final: two years for b)-e); none for forfeiture a). -/
def art34_maxYears : Accessory → Option Nat
  | .forfeiture => none
  | _ => some 2

/-- Source: DL 237/2009 [corpo] art. 34 n.os 1 e 2 (vigor 1900-01-01). An accessory sanction of `months` duration
is within the cap. -/
def art34_durationOk (a : Accessory) (months : Nat) : Bool :=
  match art34_maxYears a with
  | none => true
  | some y => decide (months ≤ 12 * y)

/-! ### Art. 35 — destination of coimas -/

/-- Source: DL 237/2009 [corpo] art. 35 n.º 3 (vigor 2021-07-28). Split of coima proceeds (milli-percent) to the
entity that drew up the auto, the DGV and the State; economic contraordenações follow the RJCE split (parameter). -/
def art35_split (economic : Bool) (rjce : Rate × Rate × Rate) : Rate × Rate × Rate :=
  if economic then rjce else (10000, 30000, 60000)

/-- The non-economic split sums to 100 %. -/
theorem art35_split_total : (art35_split false (0, 0, 0)).1 + (art35_split false (0, 0, 0)).2.1
    + (art35_split false (0, 0, 0)).2.2 = 100000 := by decide

/-! ### Arts. 40, 41 and 44 — documentation, transitional rules, entry into force -/

/-- Source: DL 237/2009 [corpo] art. 44 (vigor 1900-01-01). Publication date (DR n.º 179/2009, 2009-09-15) and entry
into force 30 days later. -/
def art44_publication : Date := ⟨2009, 9, 15⟩

/-- Source: DL 237/2009 [corpo] art. 44 (vigor 1900-01-01). Entry into force: 30 days after publication. -/
def art44_entryIntoForce : Date := art44_publication.addDays 30

theorem art44_entry_date : art44_entryIntoForce = ⟨2009, 10, 15⟩ := by decide +kernel

/-- Unneeded documentation is returned, or destroyed if the representative does not object within
30 days after notification.

Source: DL 237/2009 [corpo] art. 40 n.º 1 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art40MayDestroy (notified objectedOn : Option Nat) (now : Nat) : Bool :=
  match notified with
  | none => false
  | some n => decide (ccEnd pt n 30 < now) && (match objectedOn with
      | none => true
      | some o => decide (ccEnd pt n 30 < o))

/-- For files closed under DL 232/99, the 60-day objection period runs from the entry into force
of this decree-law.

Source: DL 237/2009 [corpo] art. 40 n.º 2 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art40N2Deadline : Date :=
  Date.ofDays (ccEnd pt art44_entryIntoForce.toDays 60)

/-- Source: DL 237/2009 [corpo] art. 41 n.º 1 (vigor 1900-01-01). Manufacturing and wholesale authorisations granted
under DL 232/99 remain valid. -/
def art41_oldAuthorisationValid (grantedUnderDL232_99 : Bool) : Bool := grantedUnderDL232_99

/-- Source: DL 237/2009 [corpo] art. 41 n.os 2 e 3 (vigor 1900-01-01). An excluded PUV stays under this decree-law
until its reclassification is concluded. -/
def art41_coveredByThisAct (excludedFromScope reclassificationConcluded : Bool) : Bool :=
  !excludedFromScope || !reclassificationConcluded

/-- Source: DL 237/2009 [corpo] art. 41 n.º 5 (vigor 1900-01-01). PUV with at least one five-yearly renewal under
DL 232/99 are exempt from renewal. -/
def art41_renewalExempt (renewalsUnderDL232_99 : Nat) : Bool := decide (1 ≤ renewalsUnderDL232_99)

/-- PUV without any marketing authorisation on the entry into force have 120 days from that date to
regularise.

Source: DL 237/2009 [corpo] art. 41 n.º 6 (vigor 1900-01-01);
DL 237/2009 [corpo] art. 39 n.º 5 (vigor 1900-01-01). -/
def art41RegularisationDeadline : Date :=
  Date.ofDays (ccEnd pt art44_entryIntoForce.toDays 120)

theorem art40_41_deadlines :
    art40N2Deadline = ⟨2009, 12, 14⟩ ∧ art41RegularisationDeadline = ⟨2010, 2, 12⟩ := by
  decide +kernel

end Law.Acts.DL_237_2009.P007
