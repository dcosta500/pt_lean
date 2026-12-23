import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1860: DL 176/1985 art. 60, DL 289/1988 arts. 4, 7, 8, 9, 10, 15, DL 111/1991 arts. 5, 12,
# DL 380/1997 arts. 4-A, 7, 8, DL 223/2000 arts. 12, 24, DL 329/2001 arts. 6, 11,
# DL 293/2003 arts. 3, 4, 6, 7, 10, DL 6/2004 arts. 3, 6, 9

## Articles formalized
* DL 176/1985 art. 60 (DB label «.º»): deposit of declared weapons / foreign lottery tickets at customs by travellers
  not staying more than 6 months.
* DL 289/1988 (global customs-clearance guarantee): art. 4 n.º 3 (minimum C = 1,5 A + 0,2 B), art. 7 (single monthly
  payment by day 15 of the following month, partial payments), art. 8 n.ºs 2, 3 (autonomous guarantee, subsidiarity
  of the global guarantee), art. 9 (escalation on breach of art. 5 n.º 1: 3 working days, reinforcement, six-month
  suspension), art. 10 (payment default: guarantor notified, six-month suspension, cure before notice, definitive
  cancellation on repeat), art. 15 (effects from 1988-07-01; art. 9 n.º 3 only for facts from 1989-01-01).
* DL 111/1991 art. 5 n.º 3 (one-year adaptation term), art. 12 (interdiction up to two years, seizure after 48 h).
* DL 380/1997 (IASFA economic-rent housing): art. 4-A (works cap 10 000 EUR excl. VAT, 150 + 90 days, 15 working days
  inspection, caducity, 120-month amortisation by rent exemption, works ≤ 120 rents), art. 7 (eviction grounds,
  30 km radius, 30-day communication, triple-rent indemnity), art. 8 (caducity on death, transmission).
* DL 223/2000 art. 12 n.º 2 (90-day declaration), art. 24 (three-year renewable mandate).
* DL 329/2001 art. 6 (opening days and the 8:30–22:00 window), art. 11 (one-year commission, renewable up to three).
* DL 293/2003 (airport noise): art. 3 (numeric definitions), art. 4 n.ºs 7, 8 (exceptional authorisation, 5 working
  days tacit outcome), art. 6 n.º 1 (phase-out timeline, ≤ 20 % per year), art. 7 (developing-country exemption
  until 2012-03-28), art. 10 n.º 1 (pre-notice periods).
* DL 6/2004 (price revision in public works): art. 3 (thirds of the bidding period, 3 % material threshold),
  art. 6 (polynomial formula, d = 0,10, weights summing to one, six-decimal rounding, 1 % / 3 % thresholds),
  art. 9 (revision only if |C − 1| ≥ 1 %).

## Modelling choices and readings
* Money in cents, dates as `Law.Date`. "N dias" counted from the day after the trigger; working days skip Saturdays,
  Sundays and a `holiday` predicate given as a parameter (the holiday calendar is not in these articles).
* "N meses / anos a contar de" ends on the same calendar day N months / years later (clamped to month end).
* Judgment-based facts ("adequada", "situações excecionais", "interesse público reconhecido") are `Bool` inputs.
* DL 289/1988 art. 9: the art. 5 n.º 1 breach itself is an input (art. 5 not needed). "Se repetir" (n.º 2) = at
  least one earlier occurrence; "voltar a repetir, relativamente à mesma caução e dentro do mesmo ano económico"
  (n.º 3) = at least two earlier occurrences on the same guarantee in the same year.
* DL 289/1988 art. 10: n.º 2 disapplies only "o disposto no número anterior" (n.º 1). Read literally, the definitive
  cancellation of n.º 3 applies to a repeated default even if cured before the guarantor is notified
  (`cured_repeat_still_cancels`); a first cured default has no consequence (`cured_first_default_no_measure`).
* DL 380/1997 art. 4-A n.º 3: the 150 days are counted from the lease contract ("após a celebração do contrato").
* DL 380/1997 art. 7 n.º 3: the indemnity is three times the sum of the rents fallen due between the occurrence and
  the return of the dwelling, given as the list of those rents.
* DL 293/2003 art. 3 e) is encoded literally (mass ≥ 34 000 kg or > 19 passenger seats); jet propulsion and
  subsonic flight are the caller's premise. Margins in tenths of EPNdB. "Superior a 50000 movimentos" on the
  three-year average is strict, i.e. three-year total > 150 000.
* DL 6/2004 art. 6: coefficients in hundredths; indices as positive naturals. "Somatório de parcelas com uma
  aproximação de seis casas decimais e arredondadas para mais quando ... sétima casa ... ≥ 5" is read as each
  parcel rounded half-up to 6 decimals, then summed (micro-units).
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
None.

## Notes (not findings)
* DL 380/1997 art. 4-A: n.º 8 (works ≤ 120 × rent) guarantees that the rent exemption of n.º 7 amortises the works
  within 120 months (`amortisation_fits_120_months`); with a rent below 10 000/120 EUR the n.º 8 cap is the binding
  one (`rent_cap_binds_below_n1`).
* DL 380/1997 art. 8: a married tenant separated only de facto, living for more than five years with a partner,
  transmits to neither: n.º 2 excludes the de facto separated spouse, n.º 3 covers only tenants unmarried or
  judicially separated (`de_facto_separated_tenant_lease_lapses`). This looks deliberate drafting; kept as a note.
* DL 293/2003 arts. 6 and 10: applied at the earliest dates, for a decision of 2024-03-15 the last
  day of both pre-notices, a) six months and b) one year, is the date of the decision
  (`prenotice_a_at_decision`, `prenotice_b_at_decision`). At the end of a month it can be earlier: a
  restriction decided on 2025-08-31 may start on 2026-02-28, and the last day was 2025-08-28.
  Art. 10 n.º 1 c) also covers all art. 6 measures, cumulating with a) and b).
* DL 293/2003 art. 6 n.º 1 b): at ≤ 20 % of the initial number per year, a full phase-out needs at least five annual
  steps (`phaseout_needs_five_years`). Art. 7 has expired on its own terms (2012-03-28).
* DL 293/2003 art. 4 n.º 8: silence of the Instituto do Ambiente makes INAC authorisation mandatory ("autorizará"),
  although n.º 7 calls the opinion binding (`silence_forces_authorisation`).
* DL 6/2004: with all indices unchanged, C = 1 exactly and no revision is due (`unchanged_indices_no_revision`).

## Left out
Competences, form of requests and content of manuals (DL 289/1988 art. 4 n.ºs 1, 2, art. 9 n.ºs 4, 5, art. 10 n.º 4;
DL 111/1991 art. 5 n.ºs 1, 2, art. 12 n.º 3; DL 223/2000 art. 12 n.ºs 1, 3; DL 329/2001 art. 6 n.º 3; DL 293/2003
art. 3 a), f), h), i), art. 4 n.ºs 1 to 6, 9, art. 6 n.º 2, art. 10 n.º 2; DL 380/1997 art. 7 n.ºs 4, 5; DL 6/2004
art. 3 n.º 6, art. 6 n.ºs 2, 4). The amounts of the art. 10 n.º 1 c) disciplinary sanction (Reforma Aduaneira) and the
art. 10 n.º 1 b) sanction of DL 111/1991 are not read and not encoded.
-/

namespace Law.Acts.Varios.P1860

open Law
open Law.Prazos (mesesAntes)

/-! ## Helpers -/

/-- The same calendar day `k` months later (clamped to the last day of the month). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- The same calendar day `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Working day: not Saturday/Sunday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool :=
  decide (t.weekday < 5) && !holiday t

/-- Next working day strictly after `t` (searching at most `fuel` days). -/
def nextWorkingDay (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | f + 1 =>
    let u := t.addDays 1
    if isWorkingDay holiday u then u else nextWorkingDay holiday u f

/-- `k` working days after `t` (the trigger day is not counted). -/
def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingDay holiday (addWorkingDays holiday t k) 366

def noHolidays : Date → Bool := fun _ => false

/-! ## DL 176/1985 art. 60 -/

/-- Objects art. 60 allows to be deposited. -/
inductive DepositObject where
  | firearm | bladedWeapon | foreignLotteryTicket
  deriving DecidableEq, Repr

/-- Source: DL 176/1985 [decreto] art. .º (Artigo 60.º) (vigor 1900-01-01). A traveller not intending to stay, who declared
the weapons or foreign lottery tickets, may deposit them at customs for return on exit, provided the stay does not
exceed 6 months. -/
def mayDepositAtCustoms (_obj : DepositObject) (intendsToStay declared : Bool) (entry exit : Date) : Bool :=
  !intendsToStay && declared && decide (exit ≤ addMonths entry 6)

/-! ## DL 289/1988 -/

/-- Source: DL 289/1988 [decreto] art. 4 n.º 3 (vigor 2012-01-01). Minimum global guarantee, in tenths of cent:
10·C ≥ 15·A + 2·B, A and B the monthly averages of duties paid and guaranteed over the previous six months
(B excluding duties under permanent autonomous guarantees in suspensive regimes). -/
def minGuaranteeTenths (avgPaid avgGuaranteed : Cents) : Int := 15 * avgPaid + 2 * avgGuaranteed

/-- Source: DL 289/1988 [decreto] art. 4 n.º 3 (vigor 2012-01-01). The proposed amount is admissible only if not below
1,5 A + 0,2 B. -/
def guaranteeAdmissible (proposed avgPaid avgGuaranteed : Cents) : Bool :=
  decide (10 * proposed ≥ minGuaranteeTenths avgPaid avgGuaranteed)

/-- The minimum is monotone: higher past duties never lower it. -/
theorem minGuarantee_monotone (a a' b b' : Cents) (ha : a ≤ a') (hb : b ≤ b') :
    minGuaranteeTenths a b ≤ minGuaranteeTenths a' b' := by
  unfold minGuaranteeTenths; unfold Cents at *; omega

/-- Source: DL 289/1988 [decreto] art. 7 n.º 1 (vigor 1993-01-04). Duties of calendar month `m` of year `y` are paid
in a single payment by day 15 of the following month. -/
def paymentDeadline (y m : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, 15⟩ else ⟨y, m + 1, 15⟩

/-- Source: DL 289/1988 [decreto] art. 7 n.º 2 (vigor 1993-01-04). Partial payments are allowed if made by the
deadline; the month is settled when the payments made by the deadline cover the amount due. -/
def monthSettled (y m : Nat) (due : Cents) (payments : List (Date × Cents)) : Bool :=
  decide (((payments.filter (fun p => decide (p.1 ≤ paymentDeadline y m))).map Prod.snd).foldl (· + ·) 0 ≥ due)

/-- December duties are due on 15 January of the next year. -/
example : paymentDeadline 2024 12 = ⟨2025, 1, 15⟩ := by decide

/-- Source: DL 289/1988 [decreto] art. 8 n.º 2 (vigor 2012-01-01). Duties first covered by the global guarantee may be
moved to an autonomous guarantee given by the end of day 15 of the month after acceptance of the declaration, when
payment stays suspended beyond that date or special law grants a longer deferral than art. 7 n.º 1. -/
def autonomousGuaranteeAllowed (acceptance given : Date) (suspendedBeyond longerDeferral : Bool) : Bool :=
  (suspendedBeyond || longerDeferral) && decide (given ≤ paymentDeadline acceptance.y acceptance.m)

/-- Source: DL 289/1988 [decreto] art. 8 n.º 3 (vigor 2012-01-01). Where a permanent autonomous guarantee exists in a
suspensive regime, the global guarantee is drawn only for the part it does not cover. -/
def globalGuaranteeDraw (debt autonomous : Cents) (permanentAutonomous : Bool) : Cents :=
  if permanentAutonomous then max 0 (debt - autonomous) else debt

theorem globalGuaranteeDraw_le (debt autonomous : Cents) (p : Bool) (h : 0 ≤ autonomous) (hd : 0 ≤ debt) :
    globalGuaranteeDraw debt autonomous p ≤ debt := by
  unfold Cents at *; cases p <;> simp [globalGuaranteeDraw] <;> omega

/-- Source: DL 289/1988 [decreto] art. 15 n.º 1 (vigor 1900-01-01). The decree produces effects from 1 July 1988. -/
def effectsStart : Date := ⟨1988, 7, 1⟩

/-- Source: DL 289/1988 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Art. 9 n.º 3 applies only to facts occurring six
months after 1 July 1988. -/
def art9n3Start : Date := addMonths effectsStart 6

theorem art9n3Start_eq : art9n3Start = ⟨1989, 1, 1⟩ := by decide

/-- Facts of a breach of art. 5 n.º 1. -/
structure Breach9 where
  factDate : Date
  /-- Debit balance found now. -/
  debit : Cents
  /-- Highest debit balance ever found (including now). -/
  highestDebit : Cents
  /-- Earlier breaches (any). -/
  priorBreaches : Nat
  /-- Earlier breaches on the same guarantee in the same economic year. -/
  priorSameGuaranteeSameYear : Nat

structure Measures9 where
  notifyToRegularise : Bool
  minDeposit : Cents
  suspendUntilRegularised : Bool
  reinforcement : Cents
  sixMonthSuspension : Bool
  deriving Repr

/-- Source: DL 289/1988 [decreto] art. 9 n.ºs 1 to 3 (vigor 1900-01-01). Notification to deposit at least the debit
balance in 3 working days and suspension until regularised; on repeat, reinforcement by the highest debit balance;
on a further repeat on the same guarantee in the same economic year, six-month suspension (art. 15 n.º 2: only for
facts from 1989-01-01). -/
def art9Measures (b : Breach9) : Measures9 :=
  { notifyToRegularise := true
    minDeposit := b.debit
    suspendUntilRegularised := true
    reinforcement := if 1 ≤ b.priorBreaches then b.highestDebit else 0
    sixMonthSuspension := decide (2 ≤ b.priorSameGuaranteeSameYear) && decide (art9n3Start ≤ b.factDate) }

/-- Source: DL 289/1988 [decreto] art. 9 n.º 1 a) (vigor 1900-01-01). Deadline for the regularising deposit: three
working days from notification; after it, art. 10 applies. -/
def regularisationDeadline (holiday : Date → Bool) (notified : Date) : Date :=
  addWorkingDays holiday notified 3

/-- Notified on Friday 2024-03-01 (no holidays): deposit due Wednesday 2024-03-06. -/
example : regularisationDeadline noHolidays ⟨2024, 3, 1⟩ = ⟨2024, 3, 6⟩ := by decide +kernel

/-- Source: DL 289/1988 [decreto] art. 9 n.º 1 a) (vigor 1900-01-01). The regularisation obligation is missed if no
deposit of at least the debit balance was made by the deadline. -/
def missedRegularisation (holiday : Date → Bool) (notified : Date) (debit : Cents)
    (deposit : Option (Date × Cents)) : Bool :=
  match deposit with
  | none => true
  | some (d, amt) => !(decide (d ≤ regularisationDeadline holiday notified) && decide (amt ≥ debit))

structure Measures10 where
  notifyGuarantor : Bool
  sixMonthSuspension : Bool
  disciplinaryProceedings : Bool
  definitiveCancellation : Bool
  deriving Repr, DecidableEq

/-- Source: DL 289/1988 [decreto] art. 10 n.ºs 1 to 3 (vigor 1993-01-04). Default under art. 7 n.º 1 or art. 9 n.º 1
a): guarantor notified, six-month suspension, disciplinary proceedings, unless duties and default interest were paid
before the guarantor's notification (n.º 2, which covers n.º 1 only); a repeat leads to definitive cancellation. -/
def art10Measures (missedArt7 missedArt9a paidWithInterestBeforeNotice : Bool) (priorDefaults : Nat) : Measures10 :=
  let defaulted := missedArt7 || missedArt9a
  let n1 := defaulted && !paidWithInterestBeforeNotice
  { notifyGuarantor := n1, sixMonthSuspension := n1, disciplinaryProceedings := n1
    definitiveCancellation := defaulted && decide (1 ≤ priorDefaults) }

theorem cured_first_default_no_measure :
    art10Measures true false true 0 = ⟨false, false, false, false⟩ := by decide

/-- Literal reading: the cure of n.º 2 does not prevent the n.º 3 cancellation on a repeat. -/
theorem cured_repeat_still_cancels (k : Nat) :
    (art10Measures true false true (k + 1)).definitiveCancellation = true := by
  simp [art10Measures]

/-! ## DL 111/1991 -/

/-- Source: DL 111/1991 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Operators adapt structures and manuals within one
year of publication of the regulating portaria; otherwise art. 10 n.º 1 b) applies. -/
def adaptationDeadline (portariaPublished : Date) : Date := addYears portariaPublished 1

def adaptationLate (portariaPublished adapted : Date) : Bool := decide (adapted > adaptationDeadline portariaPublished)

/-- Source: DL 111/1991 [corpo] art. 12 n.º 1 (vigor 2004-08-24). Accessory interdiction for arts. 9 and 10
offences, at most two years (in months). -/
def interdictionAllowed (art9or10 : Bool) (months : Nat) : Bool := art9or10 && decide (months ≤ 24)

/-- Source: DL 111/1991 [corpo] art. 12 n.º 2 (vigor 2004-08-24). For the art. 10 e) offence, seizure of aircraft and
equipment only if operations did not cease within 48 hours of notification (`ceasedAfterHours = none`: never ceased). -/
def seizureAllowed (art10e : Bool) (ceasedAfterHours : Option Nat) : Bool :=
  art10e && match ceasedAfterHours with
    | none => true
    | some h => decide (h > 48)

/-! ## DL 380/1997 art. 4-A -/

/-- Source: DL 380/1997 [corpo] art. 4-A n.º 1 (vigor 2022-10-13). A contest for vacant houses needing works may be
opened if the estimated works do not exceed 10 000 EUR excluding VAT. -/
def contestAllowed (estimatedWorksExVat : Cents) : Bool := decide (estimatedWorksExVat ≤ 1000000)

/-- Source: DL 380/1997 [corpo] art. 4-A n.º 3 (vigor 2022-10-13). Works within 150 days of the contract, plus an
exceptional 90-day extension if authorised. -/
def worksDeadline (contract : Date) (extensionAuthorised : Bool) : Date :=
  contract.addDays (150 + if extensionAuthorised then 90 else 0)

/-- Source: DL 380/1997 [corpo] art. 4-A n.º 4 (vigor 2022-10-13). Inspection within 15 working days of the
communication of completion. -/
def inspectionDeadline (holiday : Date → Bool) (communicated : Date) : Date :=
  addWorkingDays holiday communicated 15

/-- Source: DL 380/1997 [corpo] art. 4-A n.ºs 5, 6 (vigor 2022-10-13). The lease lapses, without indemnity, if works are
not completed in time, or completion is not communicated with proof of payment, save exceptional non-imputable
situations. -/
def leaseLapses (contract : Date) (extensionAuthorised : Bool) (completed : Option Date)
    (communicatedWithProof : Bool) (exceptionalNotImputable : Bool) : Bool :=
  let late := match completed with
    | none => true
    | some d => decide (d > worksDeadline contract extensionAuthorised)
  (late || !communicatedWithProof) && !exceptionalNotImputable

/-- Source: DL 380/1997 [corpo] art. 4-A n.º 8 (vigor 2022-10-13). The tenant may not carry out works worth more than
120 times the rent. -/
def worksWithinRentCap (works rent : Cents) : Bool := decide (works ≤ rent * 120)

/-- Source: DL 380/1997 [corpo] art. 4-A n.º 7 (vigor 2022-10-13). Amortisation by exemption from the rents falling
due until the works' value is reached (number of exempt months, rounded up), within 120 months of the contract. -/
def exemptMonths (works rent : Nat) : Nat := (works + rent - 1) / rent

def amortisedInTime (works rent : Nat) : Bool := decide (exemptMonths works rent ≤ 120)

theorem amortisation_fits_120_months (works rent : Nat) (hr : 0 < rent) (h : works ≤ rent * 120) :
    amortisedInTime works rent = true := by
  simp only [amortisedInTime, exemptMonths, decide_eq_true_eq]
  apply Nat.le_of_lt_succ
  rw [Nat.div_lt_iff_lt_mul hr]
  rw [Nat.succ_mul, Nat.mul_comm]
  omega

/-- With a rent of 80 EUR, works of 10 000 EUR pass n.º 1 but break n.º 8. -/
theorem rent_cap_binds_below_n1 :
    contestAllowed 1000000 = true ∧ worksWithinRentCap 1000000 8000 = false := by decide

/-- Maximum time before occupancy: 240 days. -/
theorem works_deadline_max : worksDeadline ⟨2024, 1, 1⟩ true = ⟨2024, 8, 28⟩ := by decide

/-! ## DL 380/1997 art. 7 -/

/-- Facts relevant to the specific eviction grounds. -/
structure Grounds7 where
  lostBeneficiaryStatus : Bool                       -- a)
  survivingSpouseRemarried : Bool                    -- b)
  exSpouseRemarried : Bool                           -- c)
  art8n3TransfereeMarried : Bool                     -- d)
  newSpouseIsTitularBeneficiary : Bool               -- exception to b), c), d)
  wilfulFalseDeclarationsMisclassified : Bool        -- e)
  omittedDeclarationUndueBenefit : Bool              -- e)
  /-- f) distance (km) of an own adequate house or another official economic-rent house, if any. -/
  otherHouseKm : Option Nat
  otherHouseByLegalDuty : Bool                       -- exception to f) for official houses
  notPermanentResidence : Bool                       -- g)
  absenceJustified : Bool                            -- force majeure, illness, service, official mission
  notReturnedAfterRehousing : Bool                   -- h)
  art13ProcessPending : Bool                         -- exception to h)
  lodgesOutsider : Bool                              -- i)
  breachesIasfaDeterminations : Bool                 -- j)

/-- Source: DL 380/1997 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Specific grounds for termination and eviction
(30 km radius for f), inclusive). -/
def evictionGround (g : Grounds7) : Bool :=
  g.lostBeneficiaryStatus
  || ((g.survivingSpouseRemarried || g.exSpouseRemarried || g.art8n3TransfereeMarried)
        && !g.newSpouseIsTitularBeneficiary)
  || g.wilfulFalseDeclarationsMisclassified || g.omittedDeclarationUndueBenefit
  || (match g.otherHouseKm with
      | some k => decide (k ≤ 30) && !g.otherHouseByLegalDuty
      | none => false)
  || (g.notPermanentResidence && !g.absenceJustified)
  || (g.notReturnedAfterRehousing && !g.art13ProcessPending)
  || g.lodgesOutsider || g.breachesIasfaDeterminations

/-- Source: DL 380/1997 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Facts a), b), c), d), f), g) must be communicated by
registered letter within 30 days of their occurrence. -/
def communicationDeadline (occurrence : Date) : Date := occurrence.addDays 30

/-- Source: DL 380/1997 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Failure to communicate: indemnity of three times the
rents fallen due between the occurrence and the return of the dwelling. -/
def nonCommunicationIndemnity (communicatedOn occurrence : Date) (rentsDue : List Cents) : Cents :=
  if communicatedOn ≤ communicationDeadline occurrence then 0 else 3 * rentsDue.foldl (· + ·) 0

/-! ## DL 380/1997 art. 8 -/

inductive MaritalStatus where
  | unmarried | married | judiciallySeparated | deFactoSeparated
  deriving DecidableEq, Repr

inductive Transfer8 where
  | lapses | toSpouse | toPartner
  deriving DecidableEq, Repr

/-- Source: DL 380/1997 [corpo] art. 8 n.ºs 1 to 3 (vigor 1900-01-01). On the tenant's death: transfer to a surviving
spouse not separated judicially or de facto; otherwise, if the tenant was unmarried or judicially separated, to a
person living with him for more than five years as spouses; otherwise the lease lapses. -/
def onDeath (status : MaritalStatus) (spouseSurvives : Bool) (partnerYears : Option Nat) : Transfer8 :=
  if status = .married && spouseSurvives then .toSpouse
  else if (status = .unmarried || status = .judiciallySeparated)
          && (match partnerYears with | some y => decide (y > 5) | none => false) then .toPartner
  else .lapses

theorem de_facto_separated_tenant_lease_lapses (y : Nat) (s : Bool) :
    onDeath .deFactoSeparated s (some (y + 6)) = .lapses := by
  simp [onDeath]

/-! ## DL 223/2000 -/

/-- Source: DL 223/2000 [corpo] art. 12 n.º 2 (vigor 1900-01-01). CCE associates keep the status in AGEN by a
declaration in authentic or authenticated form within 90 days of the decree's entry into force. -/
def keepsAssociateStatus (entryIntoForce declared : Date) (authenticForm : Bool) : Bool :=
  authenticForm && decide (declared ≤ entryIntoForce.addDays 90)

/-- Source: DL 223/2000 [corpo] art. 24 (vigor 1900-01-01). Three-year mandates of the governing bodies, renewable for
equal periods without limit: end of the mandate after `renewals` renewals. -/
def mandateEnd (start : Date) (renewals : Nat) : Date := addYears start (3 * (renewals + 1))

/-! ## DL 329/2001 -/

/-- Source: DL 329/2001 [corpo] art. 6 n.ºs 1, 2 (vigor 1900-01-01). Julgados de paz open every working day and may open
on weekends/holidays; the opening window may lie within 8:30 to 22:00 (minutes since midnight). -/
def openingSlotAllowed (workingDay : Bool) (weekendOrHolidayOpeningSet : Bool) (fromMin toMin : Nat) : Bool :=
  (workingDay || weekendOrHolidayOpeningSet) && decide (510 ≤ fromMin) && decide (fromMin ≤ toMin)
    && decide (toMin ≤ 1320)

/-- Source: DL 329/2001 [corpo] art. 11 (vigor 1900-01-01). Juízes de paz serve one-year commissions, renewable for
equal periods up to three years in total. -/
def commissionRenewalAllowed (yearsServed : Nat) : Bool := decide (1 ≤ yearsServed) && decide (yearsServed + 1 ≤ 3)

theorem at_most_two_renewals : ((List.range 10).filter commissionRenewalAllowed) = [1, 2] := by decide

/-! ## DL 293/2003 art. 3 -/

/-- Source: DL 293/2003 [decreto] art. 3 b) (vigor 1900-01-01). Marginally compliant: meets the chapter 3 limits at the
three reference points with a cumulative margin not above 5 EPNdB (margins in tenths of EPNdB). -/
def marginallyCompliant (m1 m2 m3 : Int) : Bool :=
  decide (0 ≤ m1) && decide (0 ≤ m2) && decide (0 ≤ m3) && decide (m1 + m2 + m3 ≤ 50)

/-- Source: DL 293/2003 [decreto] art. 3 c) (vigor 1900-01-01). Airport: average over the last three years above
50 000 movements of civil subsonic jets per year. -/
def isAirport (y1 y2 y3 : Nat) : Bool := decide (y1 + y2 + y3 > 150000)

/-- Source: DL 293/2003 [decreto] art. 3 d) (vigor 1900-01-01). City airport: no runway with TORA above 2000 m,
exclusively point-to-point European services, in the centre of a large agglomeration with significant noise impact. -/
def isCityAirport (runwayToras : List Nat) (pointToPointEuropeOnly cityCentreSignificantImpact : Bool) : Bool :=
  runwayToras.all (fun t => decide (t ≤ 2000)) && pointToPointEuropeOnly && cityCentreSignificantImpact

/-- Source: DL 293/2003 [decreto] art. 3 e) (vigor 1900-01-01). Civil subsonic jet aeroplane: maximum take-off mass of
at least 34 000 kg, or certified for more than 19 passenger seats. -/
def isCoveredJet (mtowKg passengerSeats : Nat) : Bool := decide (mtowKg ≥ 34000) || decide (passengerSeats > 19)

theorem airport_threshold_strict : isAirport 50000 50000 50000 = false ∧ isAirport 50000 50000 50001 = true := by
  decide

/-! ## DL 293/2003 art. 4 -/

inductive Outcome4 where
  | authorised | refused
  deriving DecidableEq, Repr

/-- Source: DL 293/2003 [decreto] art. 4 n.ºs 7, 8 (vigor 1900-01-01). INAC may temporarily authorise restricted
operations in exceptional cases of recognised public interest with a favourable binding opinion of the Instituto do
Ambiente; if the opinion is not issued within 5 working days, INAC authorises. `opinion = none`: not issued in time. -/
def exceptionalAuthorisation (exceptionalPublicInterest inacGrants : Bool) (opinion : Option Bool) : Outcome4 :=
  match opinion with
  | none => .authorised
  | some favourable =>
    if exceptionalPublicInterest && favourable && inacGrants then .authorised else .refused

/-- Source: DL 293/2003 [decreto] art. 4 n.º 8 (vigor 1900-01-01). Deadline for the opinion: 5 working days. -/
def opinionDeadline (holiday : Date → Bool) (requested : Date) : Date := addWorkingDays holiday requested 5

theorem silence_forces_authorisation (e g : Bool) :
    exceptionalAuthorisation e g none = .authorised := rfl

/-! ## DL 293/2003 arts. 6 and 10 -/

/-- Source: DL 293/2003 [decreto] art. 6 n.º 1 a) (vigor 1900-01-01). From six months after the decision, no additional
services with marginally compliant aircraft compared with the same period of the previous year. -/
def noAdditionalServicesFrom (decision : Date) : Date := addMonths decision 6

def additionalServicesAllowed (decision today : Date) (servicesNow servicesLastYear : Nat) : Bool :=
  decide (today < noAdditionalServicesFrom decision) || decide (servicesNow ≤ servicesLastYear)

/-- Source: DL 293/2003 [decreto] art. 6 n.º 1 b) (vigor 1900-01-01). Reductions may be required no earlier than six
months after the a) date. -/
def earliestReduction (decision : Date) : Date := addMonths (noAdditionalServicesFrom decision) 6

/-- Source: DL 293/2003 [decreto] art. 6 n.º 1 b) (vigor 1900-01-01). A required yearly reduction may not exceed 20 % of
the initial number of movements. -/
def reductionAllowed (initial reduction : Nat) : Bool := decide (5 * reduction ≤ initial)

/-- After `k` annual steps, at least `initial - k·20 %` movements remain. -/
theorem phaseout_needs_five_years (initial : Nat) (rs : List Nat) (h : rs.all (reductionAllowed initial) = true)
    (hk : rs.length < 5) (hpos : 0 < initial) : 5 * rs.foldl (· + ·) 0 < 5 * initial := by
  have key : ∀ (l : List Nat) (acc : Nat), l.all (reductionAllowed initial) = true →
      5 * l.foldl (· + ·) acc ≤ 5 * acc + l.length * initial := by
    intro l
    induction l with
    | nil => intro acc _; simp
    | cons x xs ih =>
      intro acc hall
      simp only [List.all_cons, Bool.and_eq_true, reductionAllowed, decide_eq_true_eq] at hall
      have := ih (acc + x) hall.2
      simp only [List.foldl_cons, List.length_cons, Nat.add_mul, Nat.one_mul]
      omega
  have := key rs 0 h
  have : rs.length * initial < 5 * initial := Nat.mul_lt_mul_of_pos_right hk hpos
  omega

/-- Source: DL 293/2003 [decreto] art. 10 n.º 1 a) (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Public notice six months before the a) measures. -/
def prenoticeA (measureStart : Date) (noticeGiven : Date) : Bool :=
  decide (noticeGiven ≤ mesesAntes measureStart 6)

/-- Notice on 31 August for measures from 28 February: the last day was 28 August. -/
example : prenoticeA ⟨2026, 2, 28⟩ ⟨2025, 8, 31⟩ = false := by decide

/-- Source: DL 293/2003 [decreto] art. 10 n.º 1 b), c) (vigor 1900-01-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. Public notice one year before the b) or art. 6 n.º 2
measures, and two months before the slot-scheduling conference for all art. 6 measures. -/
def prenoticeB (measureStart conference noticeGiven : Date) : Bool :=
  decide (noticeGiven ≤ mesesAntes measureStart 12) &&
  decide (noticeGiven ≤ mesesAntes conference 2)

/-- Notice on 31 December for a conference on 28 February: the last day was 28 December. -/
example :
    prenoticeB ⟨2027, 1, 1⟩ ⟨2026, 2, 28⟩ ⟨2025, 12, 31⟩ = false := by decide

/-- Notice on 29 February 2024 for measures from 28 February 2025: the last day was 28 February. -/
example : prenoticeB ⟨2025, 2, 28⟩ ⟨2025, 1, 1⟩ ⟨2024, 2, 29⟩ = false := by decide

/-- At the earliest a) date, the notice must be given on the decision date itself (example decision). -/
theorem prenotice_a_at_decision :
    prenoticeA (noAdditionalServicesFrom ⟨2024, 3, 15⟩) ⟨2024, 3, 15⟩ = true ∧
    prenoticeA (noAdditionalServicesFrom ⟨2024, 3, 15⟩) ⟨2024, 3, 16⟩ = false := by decide

/-- Decided on 31 August 2025: the last day for the notice was three days before the decision. -/
example :
    prenoticeA (noAdditionalServicesFrom ⟨2025, 8, 31⟩) ⟨2025, 8, 31⟩ = false ∧
    prenoticeA (noAdditionalServicesFrom ⟨2025, 8, 31⟩) ⟨2025, 8, 28⟩ = true := by decide

theorem prenotice_b_at_decision :
    prenoticeB (earliestReduction ⟨2024, 3, 15⟩) ⟨2025, 1, 1⟩ ⟨2024, 3, 15⟩ = true ∧
    prenoticeB (earliestReduction ⟨2024, 3, 15⟩) ⟨2025, 1, 1⟩ ⟨2024, 3, 16⟩ = false := by decide

/-! ## DL 293/2003 art. 7 -/

/-- Source: DL 293/2003 [decreto] art. 7 (vigor 1900-01-01). Marginally compliant aircraft registered in developing
countries are exempt from art. 6 until 2012-03-28 if chapter-3 certified, used at that airport between 1996-01-01 and
2001-12-31, registered in that country during that period and still operated by a person established there. -/
def developingCountryExempt (today : Date) (chapter3Certified usedInReferencePeriod registeredThereInPeriod
    stillOperatedFromThere : Bool) : Bool :=
  decide (today ≤ ⟨2012, 3, 28⟩) && chapter3Certified && usedInReferencePeriod && registeredThereInPeriod
    && stillOperatedFromThere

/-! ## DL 6/2004 art. 3 -/

/-- Source: DL 6/2004 [corpo] art. 3 n.ºs 1, 2 (vigor 2021-09-17). Requests to correct the price-revision regime, or
proposals when the specifications omit the formula, are made in the first third of the bidding period (`day` counted
from 1). -/
def inFirstThird (period day : Nat) : Bool := decide (1 ≤ day) && decide (3 * day ≤ period)

/-- Source: DL 6/2004 [corpo] art. 3 n.ºs 3, 4 (vigor 2021-09-17). The contracting body informs bidders of the formulas
in the second third of the period, otherwise none of the requests is accepted; proposals lacking the communicated
formulas are excluded. -/
def requestsAccepted (period : Nat) (informedDay : Option Nat) : Bool :=
  match informedDay with
  | some d => decide (period < 3 * d) && decide (3 * d ≤ 2 * period)
  | none => false

def proposalExcluded (formulasCommunicated proposalHasThem : Bool) : Bool :=
  formulasCommunicated && !proposalHasThem

/-- Source: DL 6/2004 [corpo] art. 3 n.º 5 (vigor 2021-09-17). Where no index exists for a material whose market price
times the quantity exceeds 3 % of the proposal, the bidder may propose its price as guaranteed index. -/
def mayProposeMaterialPrice (indexExists : Bool) (materialCost proposalValue : Cents) : Bool :=
  !indexExists && decide (100 * materialCost > 3 * proposalValue)

/-! ## DL 6/2004 arts. 6 and 9 -/

/-- One revisable term of the formula: weight (hundredths), index of month t, base index. -/
structure Term where
  weight : Nat
  idxT : Nat
  idx0 : Nat

/-- Source: DL 6/2004 [corpo] art. 6 n.º 1 (vigor 2021-09-17). One parcel w·(It/I0) in millionths, rounded half-up at
the sixth decimal. -/
def parcelMicro (t : Term) : Nat := (2 * t.weight * t.idxT * 10000 + t.idx0) / (2 * t.idx0)

/-- Source: DL 6/2004 [corpo] art. 6 n.º 1 (vigor 2021-09-17). Monthly updating coefficient C_t in millionths: sum of the
rounded parcels plus the non-revisable part d. -/
def coefficientMicro (terms : List Term) (d : Nat) : Nat :=
  terms.foldl (fun acc t => acc + parcelMicro t) 0 + d * 10000

/-- Source: DL 6/2004 [corpo] art. 6 n.º 1 (vigor 2021-09-17). Valid coefficients: a + b + ... + c + d = 1, d = 0,10 when
the revision is made only by formula, and every base index positive. -/
def formulaValid (terms : List Term) (d : Nat) (formulaOnly : Bool) : Bool :=
  decide (terms.foldl (fun acc t => acc + t.weight) 0 + d = 100) && (!formulaOnly || d == 10)
    && terms.all (fun t => decide (0 < t.idx0))

/-- Source: DL 6/2004 [corpo] art. 6 n.ºs 1, 3 (vigor 2021-09-17). A material or profession gets its own term when it
represents at least 1 % of the total contract value. -/
def significantForFormula (cost contractValue : Cents) : Bool := decide (100 * cost ≥ contractValue)

/-- Source: DL 6/2004 [corpo] art. 6 n.º 5 (vigor 2021-09-17). Cost-guarantee revision may be agreed for labour or
materials without specific indicators representing at least 3 % of the proposal. -/
def costGuaranteeAllowed (indicatorExists : Bool) (cost proposalValue : Cents) : Bool :=
  !indicatorExists && decide (100 * cost ≥ 3 * proposalValue)

/-- Source: DL 6/2004 [corpo] art. 9 (vigor 1900-01-01). Price revision only when C_t differs from one by at least 1 %
(in millionths: |C − 10⁶| ≥ 10⁴). -/
def revisionDue (cMicro : Nat) : Bool :=
  decide (cMicro + 10000 ≤ 1000000) || decide (1010000 ≤ cMicro)

theorem parcelMicro_unchanged (w i : Nat) (hi : 0 < i) : parcelMicro ⟨w, i, i⟩ = w * 10000 := by
  unfold parcelMicro
  have h2 : 0 < 2 * i := by omega
  have : 2 * w * i * 10000 + i = (w * 10000) * (2 * i) + i := by
    simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]
  rw [this, Nat.add_comm, Nat.add_mul_div_right _ _ h2, Nat.div_eq_of_lt (by omega)]
  omega

theorem unchanged_indices_no_revision (ws : List Nat) (i d : Nat) (hi : 0 < i)
    (hsum : ws.foldl (· + ·) 0 + d = 100) :
    coefficientMicro (ws.map (fun w => ⟨w, i, i⟩)) d = 1000000 ∧
    revisionDue (coefficientMicro (ws.map (fun w => ⟨w, i, i⟩)) d) = false := by
  have key : ∀ (l : List Nat) (acc a : Nat), acc = a * 10000 →
      (l.map (fun w => (⟨w, i, i⟩ : Term))).foldl (fun acc t => acc + parcelMicro t) acc
        = (l.foldl (· + ·) a) * 10000 := by
    intro l
    induction l with
    | nil => intro acc a h; simpa using h
    | cons x xs ih =>
      intro acc a h
      simp only [List.map_cons, List.foldl_cons]
      apply ih
      rw [parcelMicro_unchanged x i hi, h, Nat.add_mul]
  have hc : coefficientMicro (ws.map (fun w => ⟨w, i, i⟩)) d = 1000000 := by
    unfold coefficientMicro
    rw [key ws 0 0 (by simp)]
    rw [← Nat.add_mul, hsum]
  refine ⟨hc, ?_⟩
  rw [hc]; decide

/-- Example: labour 0,40, one material 0,30, equipment 0,20, d = 0,10; indices up 5 %, 2 %, 0 %: C = 1,026 (revision
due). -/
example : coefficientMicro [⟨40, 105, 100⟩, ⟨30, 102, 100⟩, ⟨20, 100, 100⟩] 10 = 1026000 ∧
    revisionDue 1026000 = true := by decide

end Law.Acts.Varios.P1860
