import Law.Common

/-!
# DLR 35/2002/A (Azores airport public domain), batch 007: licence terms, transfer, fees, transitional rules

## Articles formalized
* art. 9 (term of licences): 5 years, 20 for amortizable investments, extensions up to 20 years, request at least
  90 days before the end, ministerial authorization.
* art. 15 (non-transferability): transfer only with express authorization or by death; revocation after 120 days of
  undivided estate or a successor without the requirements; liens and seizures need prior authorization; nullity.
* art. 17 (changes to the licensed object): 15 days to renounce or continue; reimbursement as in art. 16 n.º 2
  (read from the DB and transcribed locally).
* art. 22 (who fixes the fees; consultation of users at 500000 passengers or 50000 t; 30 days; 25 % representativeness).
* art. 25 (occupation and commercial fees fall due on day 1 of the previous month, paid by day 8; aircraft fees before
  departure), art. 26 (20 days from the invoice), art. 28 (60 days of silence = deemed granted; no suspension).
* art. 33 (transitional regime): automatic licence to the existing term or four years, 30 days to request the title,
  one year from publication (2002-11-21) to hold licences on pain of lapse; fees still due; old fees stay in force.

## Modelling choices and readings
* Years are added to a `Date` by changing the year field (`addYears`); periods in days use `Date.toDays`.
* Art. 9 n.º 3 "até ao limite máximo de 20 anos" has two readings: the whole duration, initial term included, is at
  most 20 years (`extensionOK_total`), or the extensions alone add up to at most 20 years (`extensionOK_extOnly`).
  Under the first, a 20-year licence of n.º 2 can never be extended (`total_reading_blocks_n2_extension`); the
  readings differ there (`readings_differ`, `total_implies_extOnly`). Not a finding: both are coherent.
* Art. 9 n.º 3 "requererem até 90 dias antes do termo": the request must be filed on or before the 90th day before
  the end of the current period.
* Art. 15 n.º 2: "no prazo de 30 dias a contar do conhecimento da pessoa do sucessor, esta não reunir os requisitos"
  is read as: the successor fails the requirements within 30 days of becoming known (a `Bool` input).
  "permanecer indivisa por mais de 120 dias": strictly more than 120 days.
* Art. 22 n.º 6: the 25 % is met on any one of the three measures (traffic moved, traffic assisted, fees collected).
  Shares are `Rate` (milli-percent).
* Art. 25 n.º 1: the fee for month m falls due on day 1 of month m-1 and is paid by day 8 of month m-1.
* Art. 28 n.º 1: tacit approval after 60 days counted from the filing; the payment duty is not suspended.
* Art. 33: the date of entry into force is not in the batch text (no article on it in the DB), so it is a parameter;
  n.º 3 counts from publication, 2002-11-21 (DR n.º 269/2002 header).

## Notes (not findings)
* Art. 33 n.º 1 grants an automatic licence of up to four years, while n.º 3 makes "autorizações ou licenciamentos
  inerentes" lapse one year after publication unless the entity holds licences "nos termos definidos neste diploma".
  Read with n.º 2 (the title requested within 30 days is such a licence), the four-year term survives for those who
  requested it; without a licence, the automatic licensing ends at 2003-11-21 (`no_licence_caps_at_lapse`).
* Art. 33 n.º 2 counts from entry into force, n.º 3 from publication; harmless.
* Art. 28 n.º 2 opens recourse only "Do indeferimento"; under n.º 1 silence means approval, so it concerns express
  refusals.

## Left out
* Art. 22 n.º 1 to 4 and art. 25 n.º 3, art. 33 n.º 6: competence and procedure, modelled only as which body fixes
  each kind of fee. Art. 15 n.º 4 "sem prejuízo das outras sanções": no sanction is defined here.
-/

namespace Law.Acts.DLR_35_2002_A.P007

open Law

/-- Add whole years to a date (same day and month). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 9 -/

/-- Source: DLR 35/2002/A [corpo] art. 9 n.º 1 (vigor 1900-01-01). Maximum initial term in years: 5, or 20 when the
investment's amortization justifies more (n.º 2). -/
def maxInitialTerm (amortizableInvestment : Bool) : Nat :=
  if amortizableInvestment then 20 else 5

/-- Source: DLR 35/2002/A [corpo] art. 9 n.º 1 (vigor 1900-01-01). A licence is granted for a fixed term
(`termYears > 0`) not above the limit of n.º 1 / n.º 2. -/
def initialTermOK (amortizableInvestment : Bool) (termYears : Nat) : Bool :=
  0 < termYears && termYears ≤ maxInitialTerm amortizableInvestment

/-- Source: DLR 35/2002/A [corpo] art. 9 n.º 3 (vigor 1900-01-01). Request filed on or before the 90th day before the
end of the current period. -/
def requestInTime (request periodEnd : Date) : Bool :=
  request.toDays + 90 ≤ periodEnd.toDays

/-- Source: DLR 35/2002/A [corpo] art. 9 n.º 3 (vigor 1900-01-01). Extension, reading "20 years in total"
(initial term plus all extensions). -/
def extensionOK_total (ministerAuthorizes : Bool) (request periodEnd : Date)
    (initialYears pastExtYears newExtYears : Nat) : Bool :=
  ministerAuthorizes && requestInTime request periodEnd && 0 < newExtYears &&
    initialYears + pastExtYears + newExtYears ≤ 20

/-- Source: DLR 35/2002/A [corpo] art. 9 n.º 3 (vigor 1900-01-01). Extension, reading "extensions add up to at most
20 years". -/
def extensionOK_extOnly (ministerAuthorizes : Bool) (request periodEnd : Date)
    (_initialYears pastExtYears newExtYears : Nat) : Bool :=
  ministerAuthorizes && requestInTime request periodEnd && 0 < newExtYears &&
    pastExtYears + newExtYears ≤ 20

/-- Under the total reading, a licence granted for the full 20 years of n.º 2 can never be extended. -/
theorem total_reading_blocks_n2_extension (a : Bool) (r e : Date) (p n : Nat) :
    extensionOK_total a r e 20 p n = false := by
  unfold extensionOK_total
  cases a <;> cases requestInTime r e <;> simp <;> omega

/-- The total reading is the stricter one: whatever it allows, the extensions-only reading allows. -/
theorem total_implies_extOnly (a : Bool) (r e : Date) (i p n : Nat) :
    extensionOK_total a r e i p n = true →  extensionOK_extOnly a r e i p n = true := by
  unfold extensionOK_total extensionOK_extOnly
  cases a <;> cases requestInTime r e <;> simp <;> omega

/-- The readings differ: a 20-year licence extended by 5 years, authorized and requested in time. -/
theorem readings_differ (r e : Date) (h : requestInTime r e = true) :
    extensionOK_extOnly true r e 20 0 5 = true ∧ extensionOK_total true r e 20 0 5 = false := by
  simp [extensionOK_extOnly, extensionOK_total, h]

/-- No extension without the ministerial authorization or a timely request. -/
theorem extension_needs_authorization (r e : Date) (i p n : Nat) :
    extensionOK_extOnly false r e i p n = false ∧ extensionOK_total false r e i p n = false := by
  simp [extensionOK_extOnly, extensionOK_total]

/-! ## Art. 15 -/

/-- Source: DLR 35/2002/A [corpo] art. 15 n.º 1 (vigor 1900-01-01). Transfer of rights, duties or financed buildings is
valid only with express authorization of the licensing entity, or by death (n.º 2); otherwise null (n.º 4). -/
def transferValid (expressAuthorization byDeath : Bool) : Bool :=
  expressAuthorization || byDeath

/-- Source: DLR 35/2002/A [corpo] art. 15 n.º 3 (vigor 1900-01-01). A real guarantee, arrest, seizure or similar
measure on the licence rights or buildings is valid only with prior ministerial authorization; otherwise null
(n.º 4). -/
def encumbranceValid (priorMinisterialAuthorization : Bool) : Bool :=
  priorMinisterialAuthorization

/-- Source: DLR 35/2002/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). After transfer by death, the member of the
Regional Government may revoke if the estate stays undivided more than 120 days or the successor, within 30 days of
becoming known, does not meet the capacity and suitability requirements. -/
def deathRevocable (daysUndivided : Nat) (successorFailsWithin30 : Bool) : Bool :=
  decide (120 < daysUndivided) || successorFailsWithin30

/-- Source: DLR 35/2002/A [corpo] art. 15 n.º 4 (vigor 1900-01-01). Nullity of the act for breach of n.º 1 or n.º 3. -/
def actNull (isTransfer expressAuthorization byDeath priorAuth : Bool) : Bool :=
  if isTransfer then !transferValid expressAuthorization byDeath else !encumbranceValid priorAuth

theorem day_120_not_revocable : deathRevocable 120 false = false := by decide
theorem day_121_revocable : deathRevocable 121 false = true := by decide

/-! ## Art. 17 (and art. 16 n.º 2) -/

/-- Source: DLR 35/2002/A [corpo] art. 17 n.º 1 (vigor 1900-01-01). The holder may renounce or continue (at the new fee)
within 15 days of the managing entity's communication of the reduction or relocation. -/
def optionInTime (communication choice : Date) : Bool :=
  communication.toDays ≤ choice.toDays && choice.toDays ≤ communication.toDays + 15

/-- Source: DLR 35/2002/A [corpo] art. 16 n.º 2 (vigor 1900-01-01). Reimbursement (applied by art. 17 n.º 2):
non-amortized expenses on investments in goods inseparable from the land or installations, unless expressly agreed
otherwise. -/
def reimbursement (expressAgreementOtherwise : Bool) (unamortizedInseparable : Cents) : Cents :=
  if expressAgreementOtherwise then 0 else max 0 unamortizedInseparable

/-- Source: DLR 35/2002/A [corpo] art. 17 n.º 2 (vigor 1900-01-01). In both cases (renounce or continue) the holder is
reimbursed as under art. 16 n.º 2. -/
def art17Reimbursement (_renounced : Bool) (agreement : Bool) (unamortized : Cents) : Cents :=
  reimbursement agreement unamortized

/-- The reimbursement does not depend on the holder's choice. -/
theorem reimbursement_choice_independent (ag : Bool) (u : Cents) :
    art17Reimbursement true ag u = art17Reimbursement false ag u := rfl

/-! ## Art. 22 -/

inductive FeeKind | traffic | groundHandling | occupation | otherCommercial
  deriving DecidableEq, Repr

inductive Fixer | ministerByPortaria | managingEntityAfterFavourableDespacho
  deriving DecidableEq, Repr

/-- Source: DLR 35/2002/A [corpo] art. 22 n.º 1 (vigor 1900-01-01). Who fixes each fee (n.º 2 for other commercial fees). -/
def fixer : FeeKind → Fixer
  | .otherCommercial => .managingEntityAfterFavourableDespacho
  | _ => .ministerByPortaria

/-- Source: DLR 35/2002/A [corpo] art. 22 n.º 4 (vigor 1900-01-01). Operators of airport public domain must be heard
on exemptions and reductions not resulting from international agreements or recommendations. -/
def hearingRequired (exemptionOrReduction fromInternational : Bool) : Bool :=
  exemptionOrReduction && !fromInternational

/-- Source: DLR 35/2002/A [corpo] art. 22 n.º 5 (vigor 1900-01-01). Prior consultation is due when annual traffic is
at least 500000 passengers or 50000 t of cargo. -/
def consultationRequired (passengers cargoTonnes : Nat) : Bool :=
  decide (500000 ≤ passengers) || decide (50000 ≤ cargoTonnes)

/-- Source: DLR 35/2002/A [corpo] art. 22 n.º 5 (vigor 1900-01-01). Compliance with n.º 5 for a change to the system
or amounts of fees: no consultation needed, or a consultation of at least 30 days. -/
def consultationOK (passengers cargoTonnes consultationDays : Nat) : Bool :=
  !consultationRequired passengers cargoTonnes || decide (30 ≤ consultationDays)

/-- Source: DLR 35/2002/A [corpo] art. 22 n.º 6 (vigor 1900-01-01). Representative association: the users' committee
under DL 275/99, or a legally constituted association whose members represent at least 25 % of annual traffic moved
or assisted, or of fees collected (shares in milli-percent). -/
def representative (usersCommittee legallyConstituted : Bool) (trafficShare feeShare : Rate) : Bool :=
  usersCommittee || (legallyConstituted && (decide (25000 ≤ trafficShare) || decide (25000 ≤ feeShare)))

theorem consultation_threshold :
    consultationRequired 499999 49999 = false ∧ consultationRequired 500000 0 = true ∧
      consultationRequired 0 50000 = true := by decide

/-! ## Art. 25, 26, 28 -/

/-- Previous calendar month of (y, m). -/
def prevMonth (y m : Nat) : Nat × Nat := if m ≤ 1 then (y - 1, 12) else (y, m - 1)

/-- Source: DLR 35/2002/A [corpo] art. 25 n.º 1 (vigor 1900-01-01). Occupation and commercial fees for month (y, m)
fall due on day 1 of the previous month. -/
def occupationDue (y m : Nat) : Date := let p := prevMonth y m; ⟨p.1, p.2, 1⟩

/-- Source: DLR 35/2002/A [corpo] art. 25 n.º 1 (vigor 1900-01-01). ... and are paid by day 8 of that month. -/
def occupationPayBy (y m : Nat) : Date := let p := prevMonth y m; ⟨p.1, p.2, 8⟩

/-- Source: DLR 35/2002/A [corpo] art. 25 n.º 2 (vigor 1900-01-01). Aircraft fees are collected before departure,
unless a special regime (n.º 2) or a periodic regime for regular users (n.º 3) has been fixed. -/
def aircraftFeeDueBeforeDeparture (specialRegime periodicRegime : Bool) : Bool :=
  !specialRegime && !periodicRegime

/-- Source: DLR 35/2002/A [corpo] art. 26 (vigor 1900-01-01). Other fees and sums owed: 20 days from the invoice date. -/
def generalPayBy (invoice : Date) : Nat := invoice.toDays + 20

/-- Source: DLR 35/2002/A [corpo] art. 26 (vigor 1900-01-01). Payment deadline (as a day number) for a debt: art. 25
cases keep their own rule; others 20 days after the invoice. -/
def paidInTime (coveredByArt25 : Bool) (art25Deadline invoice payment : Date) : Bool :=
  if coveredByArt25 then payment.toDays ≤ art25Deadline.toDays
  else payment.toDays ≤ generalPayBy invoice

/-- Source: DLR 35/2002/A [corpo] art. 28 n.º 1 (vigor 1900-01-01). A complaint or appeal on assessed fees is deemed
granted if not expressly decided within 60 days. -/
def deemedGranted (filed : Date) (expressDecision : Option Date) (today : Date) : Bool :=
  match expressDecision with
  | some d => decide (filed.toDays + 60 < d.toDays) && decide (filed.toDays + 60 < today.toDays)
  | none => decide (filed.toDays + 60 < today.toDays)

/-- Source: DLR 35/2002/A [corpo] art. 28 n.º 1 (vigor 1900-01-01). Filing does not suspend the payment duty. -/
def paymentSuspended (_complaintPending : Bool) : Bool := false

theorem january_fee_due_in_december :
    occupationDue 2025 1 = ⟨2024, 12, 1⟩ ∧ occupationPayBy 2025 1 = ⟨2024, 12, 8⟩ := by decide

/-- The fee for a month is always due before that month begins. -/
theorem occupation_paid_in_advance (y m : Nat) (hy : 1 ≤ y) (hm : 1 ≤ m ∧ m ≤ 12) :
    occupationPayBy y m < ⟨y, m, 1⟩ := by
  unfold occupationPayBy prevMonth
  show Date.key _ < Date.key _
  unfold Date.key
  split <;> simp <;> omega

/-! ## Art. 33 -/

/-- Publication date of DLR 35/2002/A (DR n.º 269/2002, Série I-A de 2002-11-21). -/
def publication : Date := ⟨2002, 11, 21⟩

/-- Source: DLR 35/2002/A [corpo] art. 33 n.º 1 (vigor 1900-01-01). End of the automatic licence: the legal term of
the existing authorization, or four years from entry into force if it has no term or a longer one. -/
def automaticLicenceEnd (entryIntoForce : Date) (existingTerm : Option Date) : Date :=
  let cap := addYears entryIntoForce 4
  match existingTerm with
  | some t => if t ≤ cap then t else cap
  | none => cap

/-- Source: DLR 35/2002/A [corpo] art. 33 n.º 2 (vigor 1900-01-01). The licence title must be requested within 30 days
of entry into force. -/
def titleRequestInTime (entryIntoForce request : Date) : Bool :=
  request.toDays ≤ entryIntoForce.toDays + 30

/-- Source: DLR 35/2002/A [corpo] art. 33 n.º 3 (vigor 1900-01-01). Lapse date: one year after publication. -/
def lapseDate : Date := addYears publication 1

/-- Source: DLR 35/2002/A [corpo] art. 33 n.º 3 (vigor 1900-01-01). End of the transitional right: an entity holding a
licence under the diploma by the lapse date keeps the n.º 1 term; otherwise its authorizations lapse then. -/
def transitionalEnd (entryIntoForce : Date) (existingTerm : Option Date) (hasLicenceByLapse : Bool) : Date :=
  let e := automaticLicenceEnd entryIntoForce existingTerm
  if hasLicenceByLapse then e else if e ≤ lapseDate then e else lapseDate

/-- Source: DLR 35/2002/A [corpo] art. 33 n.º 4 (vigor 1900-01-01). Automatic licensing does not waive the fees due for
the licence; old fee amounts stay until replaced (n.º 5). -/
def feesWaivedByAutoLicence : Bool := false

/-- The automatic licence never lasts more than four years from entry into force. -/
theorem automatic_at_most_four_years (e : Date) (t : Option Date) :
    automaticLicenceEnd e t ≤ addYears e 4 := by
  unfold automaticLicenceEnd
  cases t with
  | none => exact Nat.le_refl _
  | some t =>
    simp only
    split
    · assumption
    · show Date.key _ ≤ Date.key _; omega

/-- Without a licence under the diploma, no transitional right runs past 2003-11-21. -/
theorem no_licence_caps_at_lapse (e : Date) (t : Option Date) :
    transitionalEnd e t false ≤ ⟨2003, 11, 21⟩ := by
  unfold transitionalEnd
  simp only [Bool.false_eq_true, if_false]
  split
  · rename_i h; exact Nat.le_trans h (by decide)
  · show Date.key _ ≤ Date.key _; decide

end Law.Acts.DLR_35_2002_A.P007
