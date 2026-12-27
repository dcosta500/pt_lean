import Law.Common
import Law.Civil.GeralObrigacoes
import Law.Prazos.Auxiliares

/-!
# Varios batch 1996 — patient transport (Despacho 7702-C/2012), State guarantees (Lei 112/97),
ONGD (Lei 66/98), military judges (Lei 101/2003), and assorted deadlines

## Articles formalized (text read from `data/dre.sqlite3`)
* `DRR 3/2024/M [decreto] art. 17` n.º 3: access to *coordenador especialista* requires ≥ 3 years as
  *coordenador* (`coordEspecialistaEligible`). N.º 1–2 only refer to other acts (noted, not encoded).
* `DRR 3/2024/M [decreto] art. 19` n.º 5: new organic decrees due within 45 days of the entry into
  force (`drr3OrganicDeadline`).
* `Deliberação 1276/2024 [corpo] art. 9` n.º 2: IPAC extension application within 6 months of entry
  into force (`citvDeadline`).
* `Despacho 7702-C/2012 [anexo]` arts. 2, 4, 5, 10, 11, 12: prescription fields and the 120-day
  physiotherapy limit; 48 h advance notice, the 15:30 cut-off, grouping intervals, the detour rule;
  requisition validity (30 / 90 days / annual); waiting-time billing, *taxa de saída*, billing
  deadlines; annual report by 30 March; 90-day AGIT transition.
* `Lei 90/1988 [corpo]` arts. 6, 8, 10: 60 working days from complaint to payment for wolf damage;
  90-day regulation deadline; entry into force 90 days after publication (1988-08-13, DB header).
* `Lei 112/1997 [corpo]` arts. 12, 14, 18, 19: 7-year utilisation / 50-year repayment ceilings;
  opinion in 15 working days, extendable by 15; 60-day lapse of the guarantee; 5-day and 30-day
  communications and the consequence of failing the latter.
* `Lei 66/1998 [corpo]` arts. 8, 10, 18: two-year recognition, communicated in 30 working days; 10
  paid days of justified absence per year; 60 working days to register, else loss of ONGD status.
* `Lei 101/2003 [corpo]` arts. 9, 15, 16: pay of military judges (base + 1/3 of the court's judges'
  pay, capped); 3-year commission renewable once; posse within 10 days.
* `Lei 12/2005 [corpo]` arts. 21, 22: biennial report; 180-day regulation deadline.

## Modelling choices
* A period in days for an act: consecutive days, start day excluded, and the end passes from a
  Sunday or holiday to the next working day (CC arts. 279 b), e) and 296; `Law.Prazos.fimDoPrazo`).
  Fixed dates and periods in years pass in the same way (`Law.Prazos.passaFim`).
* In an administrative procedure (Lei 112/97 art. 14 n.º 2; Lei 66/98 arts. 8 n.º 3 and 18 n.º 1;
  Lei 90/88 art. 6 n.º 3) the days are working days (CPA art. 87 b), c), f);
  `Law.Prazos.fimDiasUteis`). The IPAC application is a period in months: the corresponding day (CC
  art. 279 c)), passed from any day the service is closed, Saturdays too (CPA art. 87 f);
  `passaFimAdm`).
* Not passed: the validity of a requisition and of the ONGD recognition, the advance notices (48 h;
  30 days before a due date), the terms of Lei 112/97 art. 12, the 120 days of physiotherapy, the
  three-monthly dialysis reassessment and the entry into force of Lei 90/88.
* Lei 90/88 art. 6 n.º 3 is read in working days: complaint, proof of the damage and payment are an
  administrative procedure, and the act has no rule of its own. Other reading: consecutive days,
  because «O prazo que medeia […] não poderá exceder 60 dias» reads as a duration (a complaint of 2
  March 2026 would be paid by 2 May and not by 27 May).
* Lei 66/98 art. 18 n.º 1 is read in working days: it is the period for an application to the
  Administration, and the doubt should not cost the status. Other reading: consecutive days (CC art.
  279), as the period runs from the entry into force with no procedure open.
* Lei 66/98 art. 18 n.º 1 «proceder em conformidade com o artigo 7.º» is read as the ONGD's own act,
  applying for registration with the art. 7 elements. Other reading: the registration itself must be
  made within the period; then `ongdKeepsStatus` takes the date of registration.
* The 180 days of Despacho art. 10 n.º 22 run from the day the invoice became pending; the text
  names no start.
* Entry-into-force dates not stated in the batch text are parameters. "No prazo de 90/180 dias"
  without a stated trigger (Lei 90/88 art. 8, Lei 12/2005 art. 22) takes the start date as a
  parameter.
* Clock times are minutes after midnight; "até às 15 horas e 30 minutos" is inclusive (≤ 930).
* Money in cents. Waiting-time value is kept exact as `minutes × price-per-hour` (÷ 60 not
  performed: the text says "por frações de minutos" and gives no rounding).
* Judgment inputs (`exceptionalAuthorised`, `agreement`, fees "devidamente justificado") are `Bool`s.

## Theorems
* `n10_partition_15km`: at every distance exactly one of *taxa de saída* (≤ 15 km) and waiting time
  (> 15 km) can apply; at 15 km exactly it is *taxa de saída*.
* `waiting_first_hour_free`, `waiting_mono`: waits of ≤ 60 min bill nothing; billing is monotone;
  `justification_iff`: justification needed exactly when the total wait exceeds 300 min.
* `prolonged_capped`, `prolonged_needs_report`.
* `grouping_gap_at_threshold`: art. 4 n.º 6 b) gives no interval when the distance equals the
  threshold ("inferior ou superior") — see notes. `grouping_interval_mono`.
* `n4_effective_two_days`: an n+1 transport approved after 15:30 on day n slips to n+2.
* `lei112_util_before_repay`: the 7-year utilisation end always precedes the 50-year repayment end.
* `lei112_opinion_max`: the opinion takes 15 or, if extended, 30 working days.
* `juiz_total_below_base` (finding, depends on the reading), `juiz_supplement_reading_no_conflict`,
  `juiz_cap_bites_iff`.
* `juiz_commission_max`: at most 6 years of commission.
* `lei90_entry_value`: Lei 90/88 entered into force on 1988-11-11.

## Notes (not findings)
* Despacho 7702-C/2012 art. 4 n.º 6 b): a distance equal to the entity-set threshold is neither
  "inferior" nor "superior"; harmless in practice (the entity picks the threshold, km are measured
  by a single national method, art. 10 n.º 13) — recorded as `grouping_gap_at_threshold`.
* Art. 12 of the Despacho ends with "206157656" in the DB text: a DRE document id artefact.
* Art. 10 n.º 11 and n.º 14 of the Despacho are revoked.
* Lei 90/88 art. 8 vs art. 10: if the 90-day regulation period ran from publication it would end on
  the day the law enters into force; the text gives no trigger, so it is a parameter.
* DL 54/2016, which develops Lei 90/88, now regulates the inspection of damage by wolves (art. 9),
  the compensation (arts. 10 and 11), the recognition of the right and the payment, «até 30 dias
  após o reconhecimento do direito à indemnização […], em função do cabimento e disponibilidade
  orçamentais» (art. 11-A). Lei 90/88 art. 6 n.º 3, which the DB does not mark as revoked, counts
  its 60 days from the complaint. `wolfPaymentOnTime` encodes only Lei 90/88.

## Findings
* Lei 101/2003 art. 9 n.º 1–2 (depends on the reading): n.º 1 says the military judge's own pay "são
  mantidos" and a third of the judges' pay is added; n.º 2 caps "o montante que venha a resultar da
  aplicação da regra referida no número anterior" at the judges' pay. If n.º 2 caps the *total*
  (`juizTotalCapped3`), a military judge whose own pay (with supplements) exceeds the judges' pay
  ends up below his own pay (`juiz_total_below_base`), contradicting "são mantidos". If it caps only
  the added third, the «suplemento de exercício de funções judiciais» of n.º 3
  (`juizSupplementCapped3`), the defect disappears (`juiz_supplement_reading_no_conflict`), although
  n.º 2 then never binds (`juiz_readingB_vacuous`). The law does not say which of the two amounts it
  caps.

## Left out
* DRR 3/2024/M art. 17 n.os 1–2 (references to other acts), art. 19 n.os 1–3 (services created,
  extinguished and renamed) and n.º 4 (the extinctions of n.º 2 and the restructuring of n.º 3
  «produzem efeitos com a entrada em vigor do presente diploma», and the old organic decrees stay
  until the new ones).
* Deliberação 1276/2024 art. 9 n.º 1 (the inspections are a request to change the accreditation).
* Despacho 7702-C/2012 anexo art. 4 n.º 8 (data and preferences in the management of requisitions);
  art. 10 n.os 5, 6, 8, 9, 12 and 17 (invoices not accepted, how the kilometres are attributed and
  counted, deduction for a missing transport), n.os 13 and 18 (nothing to compute), n.os 1, 15 and
  20 (they refer to Portaria 142-B/2012, which was not read), n.º 19 a) (payment on requisition);
  art. 11 n.os 1, 2 and 4 (supervisors and audits); art. 12 n.º 2 (requisition by hand during the
  transition) and n.º 3 (requisitions issued until publication keep their 30-day validity: no
  computation beyond art. 5 n.º 1).
* Lei 90/1988 art. 6 n.os 1–2 (duty of the State; which department proves the damage and pays).
* Lei 112/1997 art. 14 n.º 1 (contents of the opinion).
* Lei 66/1998 art. 8 n.º 2 (optional, non-binding opinion), art. 10 a) and c) (flexible hours by
  agreement; student prerogatives by reference).
* Lei 12/2005 art. 22 n.º 2 (matters left to separate regulation).
-/

namespace Law.Acts.Varios.P1996

open Law Law.Date
open Law.Civil.GeralObrigacoes (addMonths addYears)
open Law.Prazos (calendario emFalta fimDiasUteis fimDoPrazo passaFim roll)

/-- The end of a period for an act before a service, passed from a day the service is closed to the
next working day. Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def passaFimAdm (fim : Date) : Date := Date.ofDays (roll calendario.opn fim.toDays)

/-! ## DRR 3/2024/M -/

/-- Source: DRR 3/2024/M [decreto] art. 17 n.º 3 (vigor 1900-01-01). Access to coordenador especialista
"de entre coordenadores com pelo menos três anos na respetiva categoria".
`yearsInCategory` counts the completed years in the category on the day of access. -/
def coordEspecialistaEligible (isCoordenador : Bool) (yearsInCategory : Nat) : Bool :=
  isCoordenador && 3 ≤ yearsInCategory

/-- Source: DRR 3/2024/M [decreto] art. 19 n.º 5 (vigor 1900-01-01). Organic decrees of the Direção
Regional de Economia and of the Direção Regional de Pescas e Mar due within 45 days of entry into force
(n.º 4: the extinctions and restructuring take effect on that entry into force). -/
def drr3OrganicDeadline (entryIntoForce : Date) : Date := fimDoPrazo entryIntoForce 45

/-! ## Deliberação 1276/2024 -/

/-- Source: Deliberação 1276/2024 [corpo] art. 9 n.º 2 (vigor 1900-01-01). CITV category B managing
entities must lodge the accreditation-extension application with IPAC within 6 months after entry
into force. -/
def citvDeadline (entryIntoForce : Date) : Date := passaFimAdm (addMonths entryIntoForce 6)

/-- Source: Deliberação 1276/2024 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Lodged no later than the
last day of `citvDeadline`. -/
def citvOnTime (entryIntoForce filed : Date) : Bool := decide (filed ≤ citvDeadline entryIntoForce)

/-! ## Despacho 7702-C/2012 — art. 2 (prescription) -/

/-- Source: Despacho 7702-C/2012 [anexo] art. 2 n.º 1 (vigor 1900-01-01). The facts of a
prescription on which the mandatory records depend. -/
structure Prescription where
  clinicalJustification : Bool
  economicCondition : Bool
  ambulance : Bool
  modalityJustified : Bool
  conditionsStated : Bool
  companion : Bool
  companionJustified : Bool
  healthProfessional : Bool
  healthProfessionalJustified : Bool
  treatmentDays : Nat
  prolongedJustified : Bool

/-- Source: Despacho 7702-C/2012 [anexo] art. 2 n.º 1 (vigor 1900-01-01). Mandatory records of a
transport prescription: a) and b) always; c) i)–ii) only for ambulance; d), e) only when a companion
or health professional is prescribed; f) only for treatments beyond 30 days. -/
def prescriptionComplete (p : Prescription) : Bool :=
  p.clinicalJustification && p.economicCondition &&
  (!p.ambulance || (p.modalityJustified && p.conditionsStated)) &&
  (!p.companion || p.companionJustified) &&
  (!p.healthProfessional || p.healthProfessionalJustified) &&
  (decide (p.treatmentDays ≤ 30) || p.prolongedJustified)

/-- Source: Despacho 7702-C/2012 [anexo] art. 2 n.º 2 (vigor 1900-01-01). Acute-phase physiotherapy
prescription limited "em regra" to 120 days from the first prescription (`exception` is the
"em regra" escape, a judgment input). `daysSinceFirst` counts consecutive days after the day of
the first prescription; it is a duration, so it does not pass a Sunday. -/
def physioWithinLimit (daysSinceFirst : Nat) (exception : Bool) : Bool :=
  decide (daysSinceFirst ≤ 120) || exception

/-! ## art. 4 (transport management) -/

/-- Source: Despacho 7702-C/2012 [anexo] art. 4 n.º 1 (vigor 2022-07-04). Requested at least 48 h
(2880 min) ahead, unless (n.º 2) exceptional, authorised and agreed between requester and carrier.
Times are absolute minutes. -/
def advanceOk (requestedAt serviceAt : Nat) (exceptionalAuthorised agreement : Bool) : Bool :=
  decide (requestedAt + 2880 ≤ serviceAt) || (exceptionalAuthorised && agreement)

/-- Source: Despacho 7702-C/2012 [anexo] art. 4 n.º 3 (vigor 2022-07-04). Tacit-acceptance cut-off
15:30 (930 min after midnight), inclusive. -/
def cutoff : Nat := 930

/-- Source: Despacho 7702-C/2012 [anexo] art. 4 n.º 4 (vigor 2022-07-04). A transport scheduled for
day n+1 approved after the cut-off on day n takes effect only on n+2; otherwise on the scheduled day.
Days are day numbers. -/
def effectiveDay (scheduled approvalDay approvalMinute : Nat) : Nat :=
  if approvalDay + 1 = scheduled ∧ cutoff < approvalMinute then scheduled + 1 else scheduled

/-- Source: Despacho 7702-C/2012 [anexo] art. 4 n.º 5 (vigor 2022-07-04). Any other authorisation
after 15:30 is grouped with the other requests on the following day. -/
def groupingDay (approvalDay approvalMinute : Nat) : Nat :=
  if cutoff < approvalMinute then approvalDay + 1 else approvalDay

/-- Source: Despacho 7702-C/2012 [anexo] art. 4 n.º 6 b) (vigor 2022-07-04). The entity-set km
threshold must lie in [100, 130]. -/
def thresholdValid (t : Nat) : Bool := decide (100 ≤ t ∧ t ≤ 130)

/-- Source: Despacho 7702-C/2012 [anexo] art. 4 n.º 6 (vigor 2022-07-04). Maximum interval (minutes)
between first and last patient's care time: a) within the municipality or radius ≤ 10 km: 60;
b) outside: 120 if km below the threshold, 240 if above; `none` when km equals the threshold
(the text covers only "inferior ou superior") or the threshold is not `thresholdValid`. -/
def groupingInterval (withinMunicipality : Bool) (radiusKm km threshold : Nat) : Option Nat :=
  if withinMunicipality || decide (radiusKm ≤ 10) then some 60
  else if !thresholdValid threshold then none
  else if km < threshold then some 120
  else if threshold < km then some 240
  else none

/-- Source: Despacho 7702-C/2012 [anexo] art. 4 n.º 7 (vigor 2022-07-04). Maximum-detour rule: a
pick-up may be grouped only if its detour is ≤ 10 km and ≤ 30 minutes. -/
def detourOk (detourKm detourMin : Nat) : Bool := decide (detourKm ≤ 10 ∧ detourMin ≤ 30)

theorem n4_effective_two_days (n m : Nat) (h : cutoff < m) : effectiveDay (n + 1) n m = n + 2 := by
  simp [effectiveDay, h]

theorem grouping_gap_at_threshold (t : Nat) :
    groupingInterval false 11 t t = none := by
  simp [groupingInterval]

/-- A threshold of 200 km is outside the range of n.º 6 b): no interval follows from it. -/
example : groupingInterval false 11 150 200 = none ∧
    groupingInterval false 11 110 120 = some 120 := by
  decide

/-- Outside the municipality, a longer trip never gets a shorter interval (where defined). -/
theorem grouping_interval_mono (r k1 k2 t a b : Nat) (hr : 10 < r) (hk : k1 ≤ k2)
    (h1 : groupingInterval false r k1 t = some a) (h2 : groupingInterval false r k2 t = some b) :
    a ≤ b := by
  have hr' : ¬ r ≤ 10 := by omega
  simp only [groupingInterval, hr', decide_false, Bool.false_or, Bool.false_eq_true,
    ite_false] at h1 h2
  split at h1 <;> split at h2 <;> (try split at h1) <;> (try split at h2) <;>
    simp_all <;> omega

/-! ## art. 5 (validity of the requisition) -/

inductive Treatment | ordinary | prolonged | dialysis
  deriving DecidableEq, Repr

/-- Source: Despacho 7702-C/2012 [anexo] art. 5 (vigor 1900-01-01). Validity from first use:
n.º 1 30 days; n.º 2 prolonged treatment: the whole period up to 90 days (needs a clinical report);
n.º 3 dialysis: one year (reassessed every three months). -/
def validityEnd (t : Treatment) (firstUse : Date) (treatmentEnd : Date) : Date :=
  match t with
  | .ordinary => firstUse.addDays 30
  | .prolonged =>
      let cap := firstUse.addDays 90
      if treatmentEnd ≤ cap then treatmentEnd else cap
  | .dialysis => addYears firstUse 1

/-- Source: Despacho 7702-C/2012 [anexo] art. 5 n.º 2 (vigor 1900-01-01). A clinical report is
required when treatments go beyond 30 days. -/
def needsClinicalReport (t : Treatment) (treatmentDays : Nat) : Bool :=
  t == .prolonged && decide (30 < treatmentDays)

/-- Source: Despacho 7702-C/2012 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Dialysis reassessment dates:
every three months from first use. -/
def dialysisReassessment (firstUse : Date) (k : Nat) : Date := addMonths firstUse (3 * k)

theorem prolonged_needs_report (d : Nat) (h : 30 < d) : needsClinicalReport .prolonged d = true := by
  simp [needsClinicalReport, h]

/-- The prolonged-treatment validity never exceeds 90 days from first use. -/
theorem prolonged_capped (f e : Date) : validityEnd .prolonged f e ≤ f.addDays 90 := by
  simp only [validityEnd]
  split
  · assumption
  · show (f.addDays 90).key ≤ (f.addDays 90).key; omega

/-! ## art. 10 (billing) -/

/-- Source: Despacho 7702-C/2012 [anexo] art. 10 n.º 2 (vigor 2022-07-10). Waiting time counts only
on trips > 15 km, per group, without the first hour. Billable minutes. -/
def billableWaitMin (distanceKm waitedMin : Nat) : Nat :=
  if 15 < distanceKm then waitedMin - 60 else 0

/-- Source: Despacho 7702-C/2012 [anexo] art. 10 n.º 3 (vigor 2022-07-10). Value = (exit of last patient
− entry of last patient − first hour) × hourly price; kept exact as minutes × cents-per-hour (÷ 60). -/
def waitValueTimes60 (distanceKm entryMin exitMin : Nat) (pricePerHour : Nat) : Nat :=
  billableWaitMin distanceKm (exitMin - entryMin) * pricePerHour

/-- Source: Despacho 7702-C/2012 [anexo] art. 10 n.º 4 (vigor 2022-07-10). Beyond four hours of wait
(excluding the first), justification by the care provider and authorisation by the payer required. -/
def waitNeedsJustification (distanceKm waitedMin : Nat) : Bool :=
  decide (240 < billableWaitMin distanceKm waitedMin)

/-- Source: Despacho 7702-C/2012 [anexo] art. 10 n.º 10 (vigor 2022-07-10). *Taxa de saída*, only for
trips ≤ 15 km, per patient and companion up to vehicle capacity: 10 € in A1/A2 ambulances, 9 € in VDTD.
(n.º 7: not combinable with kilometres.) -/
def taxaSaida (distanceKm : Nat) (vdtd : Bool) (persons capacity : Nat) : Option Cents :=
  if distanceKm ≤ 15 then
    some ((if vdtd then 900 else 1000) * (Int.ofNat (min persons capacity)))
  else none

/-- Source: Despacho 7702-C/2012 [anexo] art. 10 n.º 16 (vigor 2022-07-10). A trip "previamente
autorizado e aceite", not carried out for a cause attributable to the patient or the SNS, is billed
on the distance carrier-base → patient origin, round trip. -/
def noShowBilledKm (authorisedAndAccepted attributableToPatientOrSNS : Bool)
    (baseToOriginKm : Nat) : Nat :=
  if authorisedAndAccepted && attributableToPatientOrSNS then 2 * baseToOriginKm else 0

/-- Without prior authorisation and acceptance nothing is billed. -/
example : noShowBilledKm false true 12 = 0 ∧ noShowBilledKm true true 12 = 24 := by decide

/-- Source: Despacho 7702-C/2012 [anexo] art. 10 n.º 19 b) (vigor 2022-07-10). Debit note to the user
payable within 30 days. -/
def debitNoteDue (issued : Date) : Date := fimDoPrazo issued 30

/-- Source: Despacho 7702-C/2012 [anexo] art. 10 n.º 21 (vigor 2022-07-10). Monthly accounting closes by
day 10 of the following month. -/
def monthClose (y m : Nat) : Date :=
  passaFim (if m = 12 then ⟨y + 1, 1, 10⟩ else ⟨y, m + 1, 10⟩)

/-- Source: Despacho 7702-C/2012 [anexo] art. 10 n.º 22 (vigor 2022-07-10). Pending invoices beyond 180
days are returned to the carrier. Returned once the last of the 180 days has passed without the
invoice being presented or justified. -/
def invoiceReturned (pendingSince : Date) (presented : Option Date) (today : Date) : Bool :=
  emFalta (fimDoPrazo pendingSince 180) today presented

/-- The 180 days from 9 September 2025 end on Sunday, 8 March 2026: Monday the 9th is in time. -/
example : [9, 10].map (fun d =>
      invoiceReturned ⟨2025, 9, 9⟩ (some ⟨2026, 3, d⟩) ⟨2026, 4, 1⟩) = [false, true] ∧
    invoiceReturned ⟨2025, 9, 9⟩ none ⟨2026, 3, 9⟩ = false := by
  decide +kernel

/-- *Taxa de saída* and waiting time never apply to the same trip, and the taxa applies exactly up to
15 km. -/
theorem n10_partition_15km (d : Nat) (v : Bool) (p c w : Nat) :
    ((taxaSaida d v p c).isSome = true ↔ d ≤ 15) ∧
    ¬ ((taxaSaida d v p c).isSome = true ∧ 0 < billableWaitMin d w) := by
  unfold taxaSaida billableWaitMin
  by_cases h : d ≤ 15
  · have : ¬ 15 < d := by omega
    simp [h, this]
  · simp [h]

theorem at15_taxa (v : Bool) (p c w : Nat) :
    (taxaSaida 15 v p c).isSome = true ∧ billableWaitMin 15 w = 0 := by
  simp [taxaSaida, billableWaitMin]

theorem waiting_first_hour_free (d w : Nat) (h : w ≤ 60) : billableWaitMin d w = 0 := by
  unfold billableWaitMin; split <;> omega

theorem waiting_mono (d w1 w2 : Nat) (h : w1 ≤ w2) : billableWaitMin d w1 ≤ billableWaitMin d w2 := by
  unfold billableWaitMin; split <;> omega

/-- Justification is needed exactly when the total wait exceeds five hours (first hour + four). -/
theorem justification_iff (d w : Nat) (hd : 15 < d) : waitNeedsJustification d w = true ↔ 300 < w := by
  simp [waitNeedsJustification, billableWaitMin, hd]; omega

/-! ## art. 11 and 12 -/

/-- Source: Despacho 7702-C/2012 [anexo] art. 11 n.º 3 (vigor 1900-01-01). The ARS annual report is sent
to ACSS by 30 March of each year. -/
def arsReportDue (y : Nat) : Date := passaFim ⟨y, 3, 30⟩

/-- Source: Despacho 7702-C/2012 [anexo] art. 12 n.º 1 (vigor 1900-01-01). SNS entities without an AGIT
must implement it within the 90 days following entry into force (manual requisition meanwhile, n.º 2). -/
def agitDeadline (entryIntoForce : Date) : Date := fimDoPrazo entryIntoForce 90

/-! ## Lei 90/1988 -/

/-- Source: Lei 90/1988 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Wolf-damage indemnity must be paid
within 60 days of the complaint, read as working days (n.º 1–2: State liable when the wolf is
confirmed as the cause). -/
def wolfPaymentOnTime (wolfConfirmed : Bool) (complaint paid : Date) : Bool :=
  !wolfConfirmed || decide (paid ≤ fimDiasUteis complaint 60)

/-- A complaint of 2 March 2026 is to be paid by 27 May. -/
example : [27, 28].map (fun d => wolfPaymentOnTime true ⟨2026, 3, 2⟩ ⟨2026, 5, d⟩) =
    [true, false] := by
  decide +kernel

/-- Source: Lei 90/1988 [corpo] art. 8 (vigor 1900-01-01). Government regulation within 90 days
(start date not stated: parameter). -/
def lei90RegulationDeadline (start : Date) : Date := fimDoPrazo start 90

/-- Source: Lei 90/1988 [corpo] art. 10 (vigor 1900-01-01). Entry into force 90 days after publication
(published 1988-08-13, DR n.º 187/1988). -/
def lei90Entry : Date := (Date.mk 1988 8 13).addDays 90

theorem lei90_entry_value : lei90Entry = ⟨1988, 11, 11⟩ := by decide

/-! ## Lei 112/1997 -/

/-- Source: Lei 112/1997 [corpo] art. 12 (vigor 2015-01-01). On pain of lapse of the guarantee:
utilisation period ≤ 7 years and full repayment ≤ 50 years from the contract date. -/
def guaranteeTermsOk (contract utilisationEnd repaymentEnd : Date) : Bool :=
  decide (utilisationEnd ≤ addYears contract 7) && decide (repaymentEnd ≤ addYears contract 50)

theorem lei112_util_before_repay (c : Date) : addYears c 7 < addYears c 50 :=
  Law.Civil.GeralObrigacoes.addMonths_strict c (by decide)

/-- Source: Lei 112/1997 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Ministerial opinion within 15 days
of request, extendable once by an identical period. Working days, in an administrative procedure. -/
def opinionDeadline (requested : Date) (extended : Bool) : Date :=
  fimDiasUteis requested (if extended then 30 else 15)

theorem lei112_opinion_max (r : Date) (e : Bool) :
    opinionDeadline r e = fimDiasUteis r 15 ∨ opinionDeadline r e = fimDiasUteis r 30 := by
  cases e
  · exact Or.inl rfl
  · exact Or.inr rfl

/-- Requested on 2 March 2026: due on 23 March, or on 14 April if extended. -/
example : opinionDeadline ⟨2026, 3, 2⟩ false = ⟨2026, 3, 23⟩ ∧
    opinionDeadline ⟨2026, 3, 2⟩ true = ⟨2026, 4, 14⟩ := by
  decide +kernel

/-- Source: Lei 112/1997 [corpo] art. 18 (vigor 1900-01-01). The guarantee lapses 60 days after
communication of the grant if the operation has not started, unless the grant fixes a longer period.
Lapsed once the last day has passed with no start by then; a later start does not revive it. -/
def guaranteeLapsed (communicated : Date) (fixedLongerDays : Option Nat) (startedOn : Option Date)
    (today : Date) : Bool :=
  let days := match fixedLongerDays with
    | some d => max d 60
    | none => 60
  emFalta (fimDoPrazo communicated days) today startedOn

/-- Communicated on 2 March 2026 and started in August: the guarantee had lapsed. -/
example : guaranteeLapsed ⟨2026, 3, 2⟩ none (some ⟨2026, 8, 3⟩) ⟨2026, 12, 1⟩ = true := by
  decide +kernel

/-- Source: Lei 112/1997 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Proof of amortisation/interest
sent to the DGT within 5 days of the facts. -/
def amortisationReportDue (fact : Date) : Date := fimDoPrazo fact 5

/-- Source: Lei 112/1997 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Notice of inability to pay at least
30 days before the due date. -/
def inabilityNoticeOnTime (notice due : Date) : Bool := decide (notice.addDays 30 ≤ due)

/-- Source: Lei 112/1997 [corpo] art. 19 n.º 3 (vigor 1900-01-01). If the n.º 2 notice was not given,
the State can be called to execute the guarantee only upon interpelação by the creditor. The
article says only what happens without the notice; `true` with the notice means that n.º 3 adds no
condition. -/
def stateCallable (noticeGiven creditorInterpellation : Bool) : Bool :=
  noticeGiven || creditorInterpellation

/-! ## Lei 66/1998 -/

/-- Source: Lei 66/1998 [corpo] art. 8 n.º 1 (vigor 1900-01-01). ONGD status recognised for two years. -/
def ongdRecognitionEnd (recognised : Date) : Date := addYears recognised 2

/-- Source: Lei 66/1998 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Recognition communicated within the 30
days following receipt of all documents. Working days, in an administrative procedure. -/
def ongdCommunicationDue (allDocsReceived : Date) : Date := fimDiasUteis allDocsReceived 30

/-- All documents received on 2 March 2026: the 30 working days end on 14 April. -/
example : ongdCommunicationDue ⟨2026, 3, 2⟩ = ⟨2026, 4, 14⟩ := by decide +kernel

/-- Source: Lei 66/1998 [corpo] art. 10 b) (vigor 1900-01-01). Absences for meetings in which the leader
represents the ONGD or with sovereign bodies are justified, without loss of pay, up to 10 working
days per year: the days so covered. -/
def ongdPaidJustifiedDays (daysThisYear : Nat) : Nat := min daysThisYear 10

/-- Source: Lei 66/1998 [corpo] art. 18 (vigor 1900-01-01). Existing ONGD must apply for the art. 7
registration within 60 days (working days) of entry into force; the status is lost only once the
last day has passed without it. -/
def ongdKeepsStatus (entryIntoForce : Date) (pedidoRegisto : Option Date) (today : Date) : Bool :=
  !emFalta (fimDiasUteis entryIntoForce 60) today pedidoRegisto

/-- With an entry into force on 2 March 2026 (illustrative), an ONGD not yet registered keeps the
status on that day and up to 27 May, and has lost it on 28 May. -/
example : [(3, 2), (5, 27), (5, 28)].map (fun (m, d) =>
    ongdKeepsStatus ⟨2026, 3, 2⟩ none ⟨2026, m, d⟩) = [true, true, false] := by
  decide +kernel

/-! ## Lei 101/2003 -/

/-- Source: Lei 101/2003 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Own pay (salary or reserve pay plus
supplements) plus one third of the court's other judges' pay (exact: in thirds of a cent). -/
def juizUncapped3 (ownPay judgesPay : Nat) : Nat := 3 * ownPay + judgesPay

/-- Source: Lei 101/2003 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Reading A: the cap applies to the
total resulting from n.º 1 (in thirds of a cent). -/
def juizTotalCapped3 (ownPay judgesPay : Nat) : Nat := min (juizUncapped3 ownPay judgesPay) (3 * judgesPay)

/-- Source: Lei 101/2003 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Reading B: only the added third
(the "suplemento", n.º 3) is capped at the judges' pay. -/
def juizSupplementCapped3 (ownPay judgesPay : Nat) : Nat := 3 * ownPay + min judgesPay (3 * judgesPay)

/-- Finding (depends on the reading): if the cap applies to the total (reading A), a military judge
whose own pay exceeds the judges' pay is paid less than his own pay, against n.º 1 "são mantidos o
vencimento ou a remuneração de reserva". -/
theorem juiz_total_below_base (own j : Nat) (h : j < own) : juizTotalCapped3 own j < 3 * own := by
  unfold juizTotalCapped3 juizUncapped3; omega

/-- If the cap applies only to the added third (reading B), the judge never gets less than his own
pay. -/
theorem juiz_supplement_reading_no_conflict (own j : Nat) : 3 * own ≤ juizSupplementCapped3 own j := by
  unfold juizSupplementCapped3; omega

/-- Reading B leaves n.º 2 without effect: a third of the judges' pay never exceeds the judges' pay,
so the cap never binds. That weighs against reading B but does not settle the question. -/
theorem juiz_readingB_vacuous (own j : Nat) : juizSupplementCapped3 own j = juizUncapped3 own j := by
  unfold juizSupplementCapped3 juizUncapped3; omega

/-- Under reading A the cap bites as soon as own pay exceeds two thirds of the judges' pay. -/
theorem juiz_cap_bites_iff (own j : Nat) :
    juizTotalCapped3 own j < juizUncapped3 own j ↔ 2 * j < 3 * own := by
  unfold juizTotalCapped3 juizUncapped3; omega

/-- Source: Lei 101/2003 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Commission of three years, renewable
once for the same period: allowed iff at most one renewal. Total years. -/
def juizCommissionYears (renewals : Nat) : Option Nat := if renewals ≤ 1 then some (3 * (renewals + 1)) else none

theorem juiz_commission_max (r y : Nat) (h : juizCommissionYears r = some y) : y ≤ 6 := by
  unfold juizCommissionYears at h; split at h <;> simp_all; omega

/-- Source: Lei 101/2003 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Transition to reserve/retirement is
suspended during the commission (and on renewal) unless the judge expressly declares otherwise. -/
def reserveSuspended (inCommission expressDeclaration : Bool) : Bool := inCommission && !expressDeclaration

inductive Court | stj | relacao | primeira
  deriving DecidableEq, Repr

/-- Source: Lei 101/2003 [corpo] art. 16 (vigor 1900-01-01). Posse before the STJ President (n.º 1) or the
presidents of the Relação de Lisboa / Porto (n.º 2), encoded as "is STJ president". -/
def posseBeforeStjPresident (c : Court) : Bool := c == .stj

/-- Source: Lei 101/2003 [corpo] art. 16 n.º 3 (vigor 1900-01-01). Last day for the posse: 10 days
after publication of the act that determined the placement. -/
def posseDeadline (publication : Date) : Date := fimDoPrazo publication 10

/-! ## Lei 12/2005 -/

/-- Source: Lei 12/2005 [corpo] art. 21 (vigor 1900-01-01). Government report to the Assembleia within
two years of entry into force and every two subsequent years: the k-th report (k ≥ 1) is due
2k years after entry into force. -/
def lei12ReportDue (entryIntoForce : Date) (k : Nat) : Date :=
  passaFim (addYears entryIntoForce (2 * k))

/-- Source: Lei 12/2005 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Government regulation within 180 days
(start date not stated: parameter). -/
def lei12RegulationDeadline (start : Date) : Date := fimDoPrazo start 180

/-! ## Ends of periods that fall on a Sunday or holiday -/

/-- The IPAC application (1 May 2025 is a holiday), the debit note, the accounting of April 2026,
the ARS report of 2025 and the posse. -/
example : citvDeadline ⟨2024, 11, 1⟩ = ⟨2025, 5, 2⟩ ∧
    debitNoteDue ⟨2026, 2, 6⟩ = ⟨2026, 3, 9⟩ ∧
    monthClose 2026 4 = ⟨2026, 5, 11⟩ ∧
    arsReportDue 2025 = ⟨2025, 3, 31⟩ ∧
    posseDeadline ⟨2026, 3, 5⟩ = ⟨2026, 3, 16⟩ := by
  decide +kernel

/-- Lei 112/97: the guarantee communicated on 4 March 2026 has not lapsed on 4 May, and has on the
5th; the proof of a fact of 3 March is due on the 9th. -/
example : [4, 5].map (fun d => guaranteeLapsed ⟨2026, 3, 4⟩ none none ⟨2026, 5, d⟩) =
      [false, true] ∧
    amortisationReportDue ⟨2026, 3, 3⟩ = ⟨2026, 3, 9⟩ := by
  decide +kernel

/-- The organic decrees, the AGIT, the two regulations and the report to the Assembleia. -/
example : drr3OrganicDeadline ⟨2024, 1, 25⟩ = ⟨2024, 3, 11⟩ ∧
    agitDeadline ⟨2026, 2, 9⟩ = ⟨2026, 5, 11⟩ ∧
    lei90RegulationDeadline ⟨2026, 2, 9⟩ = ⟨2026, 5, 11⟩ ∧
    lei12RegulationDeadline ⟨2025, 9, 9⟩ = ⟨2026, 3, 9⟩ ∧
    lei12ReportDue ⟨2024, 3, 8⟩ 1 = ⟨2026, 3, 9⟩ := by
  decide +kernel

end Law.Acts.Varios.P1996
