import Law.Common
import Law.Prazos.Counting

/-!
# Lei 45/2011 (Gabinete de Recuperação de Ativos, Gabinete de Administração de Bens): competence, seizure, valuation,
# early sale, destination of assets, coordination with other regimes, reporting

## Articles formalized
Arts. 4 (competence of the GRA, challenge of seizure), 4.º-A (immediate seizure and 72-hour validation), 11 (when the GAB
intervenes), 12 (valuation, complaint, delivery against deposit), 13 (prior information by the Ministério Público),
14 (early sale), 17 (destination of the assets and split of the sale proceeds), 20.º-A (operational-utility procedure,
monthly information to ESPAP, cheap vehicles) and 22 (annual report, evaluation).

## Modelling choices and readings
* Days are day numbers (`Date.toDays`). «Aos prazos previstos na presente lei e à sua contagem são
  aplicáveis as regras relativas a prazos constantes do Código de Processo Penal» (art. 21 n.º 1),
  which sends to the civil procedure (CPP art. 104 n.º 1): the days are continuous, stop in the
  judicial holidays and an end on a closed day moves (`fimPrazo`). In the cases of CPP art. 103
  n.º 2 a) to e), such as those with persons in custody, the period also runs in the judicial
  holidays (CPP art. 104 n.º 2); that is the input `urgente`. Art. 4.º-A counts in hours.
* Dates fixed for an act (arts. 20.º-A n.º 7 and 22 n.º 1) follow the same rule: on a closed day
  they pass to the first working day (CPC art. 138 n.º 2).
* Arts. 4 n.º 3, 12 n.º 3 and 20.º-A n.º 2: the text fixes only the last day. An act before the
  event is not late, so no first day is checked.
* Money in cents; the unit of account (UC) is a parameter `uc`.
* Art. 4 n.º 1: both conditions (a) "e" (b) must hold; the prison frame is the maximum in years (`≥ 3`), the value must
  be strictly above 1000 UC. N.º 2 (other cases) needs prior PGR authorisation and a weighing of value and complexity,
  which enter as `Bool` inputs.
* Art. 4 n.º 6: whether the limits of CP art. 112.º-A are respected is a `Bool` input (that article is not encoded here).
* Art. 12 n.º 1 "Após o decurso do prazo fixado no n.º 3 do artigo 4.º ou da decisão nele prevista": if no request was
  made under art. 4 n.º 3, the valuation may start once the 10 days are over; if one was made, once it is decided.
* Art. 14 n.º 1: the conditions of CPP art. 185.º n.º 1 are a `Bool` input.
* Art. 17: the destination is a three-way outcome (special destination under n.ºs 2-3; public use or sale under n.º 4;
  sale only under n.º 5). The 50/49/1 % split of n.º 6 is computed by truncating division; the text does not say where
  the at most 2 cents lost to rounding go.
* Art. 22 n.º 3 does not say from when the five years run; the start is a parameter.

## Notes (not findings)
* Art. 20.º-A n.º 10 orders the immediate sale of vehicles, boats and aircraft valued below 3000 € "ao abrigo do disposto
  no n.º 2 do artigo 14.º ou no n.º 5 do artigo 17.º". The early-sale rule for such vehicles is art. 14 n.º 3; n.º 2 is the
  remission to CPP art. 185.º. The sale duty itself is stated in 20.º-A n.º 10, so the reference changes no rule.
* The 3000 € threshold is the same in arts. 14 n.º 3, 17 n.º 5 and 20.º-A n.º 10 (`cheapVehicle_same_threshold`), and
  art. 11 makes the GAB competent for every vehicle, boat or aircraft whatever its value, so such assets always reach
  the GAB (`gab_handles_every_cheap_vehicle`).
* Art. 17 n.º 6 shares add up to 100 % (`split_total`).

## Findings
None.

## Left out
Art. 4 n.ºs 4, 5 and 7, art. 12 n.º 3 last part, art. 13 n.º 4, art. 17 n.ºs 1, 3 (list of special regimes), 7 and 8,
art. 20.º-A n.ºs 1, 5, 6, 8, 9 and 11 and art. 22 n.º 2: duties or remissions with no decidable condition.
-/

namespace Law.Acts.Lei_45_2011.P007

open Law
open Law.Prazos (cpcEnd pt roll)

/-! ## Art. 21 — counting of periods -/

/-- Last day of a period of `n` days that starts with an event on `inicio`; `urgente` says that the
period also runs in the judicial holidays.

Source: Lei 45/2011 [corpo] art. 21 n.º 1 (vigor 2017-05-31);
DL 78/1987 [corpo] art. 104 (vigor 2007-09-15);
Lei 41/2013 [anexo] art. 138 n.ºs 1 e 2 (vigor 1900-01-01). -/
def fimPrazo (urgente : Bool) (inicio n : Nat) : Nat := cpcEnd pt urgente inicio n

/-! ## Art. 4 — competence of the GRA -/

/-- Source: Lei 45/2011 [corpo] art. 4 n.º 1 (vigor 2026-09-01). GRA investigates by order of the MP when the crime is
punishable with prison of 3 years or more AND the estimated value exceeds 1000 UC. -/
def graByMP (maxPrisonYears : Nat) (value uc : Cents) : Bool :=
  decide (3 ≤ maxPrisonYears) && decide (1000 * uc < value)

/-- Source: Lei 45/2011 [corpo] art. 4 n.º 2 (vigor 2026-09-01). Outside n.º 1, the GRA may investigate only with prior
authorisation of the PGR (or, by delegation, a procurador-geral distrital), weighing value and complexity. -/
def graMayInvestigate (maxPrisonYears : Nat) (value uc : Cents) (mpOrder pgrAuthorisation weighingFavourable : Bool) :
    Bool :=
  (mpOrder && graByMP maxPrisonYears value uc) ||
  (!graByMP maxPrisonYears value uc && pgrAuthorisation && weighingFavourable)

/-- The affected person may ask the judge to modify or revoke the seizure within 10 days after
notification.

Source: Lei 45/2011 [corpo] art. 4 n.º 3 (vigor 2026-09-01); Lei 45/2011 [corpo] art. 21 n.º 1
(vigor 2017-05-31). -/
def challengeInTime (urgente : Bool) (notifDay requestDay : Nat) : Bool :=
  decide (requestDay ≤ fimPrazo urgente notifDay 10)

/-- Notified on 10 July 2026: the period stops from 16 July to 31 August and ends on Monday 7
September. In an urgent case it ends on 20 July. -/
theorem challengeInTime_example :
    challengeInTime false (Date.toDays ⟨2026, 7, 10⟩) (Date.toDays ⟨2026, 9, 7⟩) = true ∧
      challengeInTime false (Date.toDays ⟨2026, 7, 10⟩) (Date.toDays ⟨2026, 9, 8⟩) = false ∧
      challengeInTime true (Date.toDays ⟨2026, 7, 10⟩) (Date.toDays ⟨2026, 7, 21⟩) = false := by
  decide +kernel

/-- Stage of a financial investigation, for art. 4 n.ºs 6 and 7. -/
inductive Stage | inquiry | afterInquiry | afterForfeiture
  deriving DecidableEq, Repr

/-- Source: Lei 45/2011 [corpo] art. 4 n.º 6 (vigor 2026-09-01). After the inquiry closes the investigation is allowed
only for art. 8 n.º 2 of Lei 5/2002; after the forfeiture decision only to detect and trace the assets, within the
limits of CP art. 112.º-A. -/
def investigationAllowed (s : Stage) (forLei5_2002_art8 forTracing withinCP112A : Bool) : Bool :=
  match s with
  | .inquiry => true
  | .afterInquiry => forLei5_2002_art8 || (forTracing && withinCP112A)
  | .afterForfeiture => forTracing && withinCP112A

/-- Raising the value never removes the n.º 1 route. -/
theorem graByMP_mono (y : Nat) (v v' uc : Cents) (h : v ≤ v') (hv : graByMP y v uc = true) :
    graByMP y v' uc = true := by
  unfold graByMP at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hv ⊢
  exact ⟨hv.1, Int.lt_of_lt_of_le hv.2 h⟩

/-- Exactly 1000 UC is not enough for n.º 1 ("superior"). -/
theorem graByMP_boundary (y : Nat) (uc : Cents) : graByMP y (1000 * uc) uc = false := by
  simp [graByMP]

/-! ## Art. 4.º-A — immediate actions -/

/-- Source: Lei 45/2011 [corpo] art. 4-A n.ºs 1-2 (vigor 2026-09-01). Urgent provisional seizure by the MP or the GRA
director is valid only if validated by the judicial authority within 72 hours; otherwise it is null. -/
def urgentSeizureValid (urgencyOrDanger byMPorDirector : Bool) (validatedAfterHours : Option Nat) : Bool :=
  urgencyOrDanger && byMPorDirector &&
  match validatedAfterHours with
  | some h => decide (h ≤ 72)
  | none => false

theorem urgentSeizure_null_after_72 (h : Nat) (hh : 72 < h) (a b : Bool) :
    urgentSeizureValid a b (some h) = false := by
  simp [urgentSeizureValid]; intro _ _; omega

/-! ## Art. 11 — intervention of the GAB -/

/-- Source: Lei 45/2011 [corpo] art. 11 (vigor 2018-01-01). The GAB intervenes at the request of the GRA or of judicial
authorities when the seized asset is worth more than 50 UC or, whatever its value, is a vehicle, boat or aircraft. -/
def gabIntervenes (requested isVehicleBoatAircraft : Bool) (value uc : Cents) : Bool :=
  requested && (decide (50 * uc < value) || isVehicleBoatAircraft)

/-! ## Art. 12 — valuation -/

/-- Valuation by the GAB may start after the 10-day period of art. 4 n.º 3 has run (no request) or
after the decision on the request.

Source: Lei 45/2011 [corpo] art. 12 n.º 1 (vigor 2026-09-01); Lei 45/2011 [corpo] art. 21 n.º 1
(vigor 2017-05-31). -/
def valuationMayStart (urgente : Bool) (notifDay : Nat) (decisionDay : Option Nat) (d : Nat) :
    Bool :=
  match decisionDay with
  | none => decide (fimPrazo urgente notifDay 10 < d)
  | some dec => decide (dec ≤ d)

/-- Notification of 10 July 2026: five days run before the judicial holidays and five after, to
Saturday, 5 September, which passes to Monday the 7th. In an urgent case they end on 20 July. -/
example :
    valuationMayStart false (Date.toDays ⟨2026, 7, 10⟩) none (Date.toDays ⟨2026, 9, 7⟩) = false ∧
    valuationMayStart false (Date.toDays ⟨2026, 7, 10⟩) none (Date.toDays ⟨2026, 9, 8⟩) = true ∧
    valuationMayStart true (Date.toDays ⟨2026, 7, 10⟩) none (Date.toDays ⟨2026, 7, 21⟩) = true := by
  decide +kernel

/-- Complaint to the judge against the homologation of the valuation within 10 days after
notification.

Source: Lei 45/2011 [corpo] art. 12 n.º 3 (vigor 2026-09-01); Lei 45/2011 [corpo] art. 21 n.º 1
(vigor 2017-05-31). -/
def valuationComplaintInTime (urgente : Bool) (notifDay requestDay : Nat) : Bool :=
  decide (requestDay ≤ fimPrazo urgente notifDay 10)

/-- The same notification: a complaint of 7 September 2026 is in time, one of the 8th is not. -/
example :
    valuationComplaintInTime false (Date.toDays ⟨2026, 7, 10⟩) (Date.toDays ⟨2026, 9, 7⟩) = true ∧
    valuationComplaintInTime false (Date.toDays ⟨2026, 7, 10⟩) (Date.toDays ⟨2026, 9, 8⟩) =
      false := by
  decide +kernel

/-- Source: Lei 45/2011 [corpo] art. 12 n.º 4 (vigor 2026-09-01). The owner or possessor may ask for delivery against
deposit of the valuation amount only if the asset is not relevant evidence. -/
def mayRequestDelivery (ownerOrPossessor relevantEvidence : Bool) : Bool :=
  ownerOrPossessor && !relevantEvidence

/-! ## Art. 13 — prior information -/

/-- Source: Lei 45/2011 [corpo] art. 13 n.º 1 (vigor 2026-09-01). Before sale, allocation or destruction prior to a
final forfeiture decision, the GAB asks the MP, who has 10 days to report on evidentiary value and likely forfeiture. -/
def mpInformationRequired (finalForfeiture : Bool) : Bool := !finalForfeiture

/-- Last day for the MP's information.

Source: Lei 45/2011 [corpo] art. 13 n.º 1 (vigor 2026-09-01); Lei 45/2011 [corpo] art. 21 n.º 1
(vigor 2017-05-31). -/
def mpInformationDeadline (urgente : Bool) (requestDay : Nat) : Nat :=
  fimPrazo urgente requestDay 10

/-- Request of 5 March 2026: the tenth day is a Sunday, so the information is due by 16 March. -/
theorem mpInformationDeadline_example :
    mpInformationDeadline false (Date.toDays ⟨2026, 3, 5⟩) = Date.toDays ⟨2026, 3, 16⟩ := by
  decide +kernel

/-! ## Arts. 14, 17 n.º 5, 20.º-A n.º 10 — vehicles under 3000 € -/

/-- 3000 € in cents. -/
def cheapVehicleLimit : Cents := 300000

/-- Source: Lei 45/2011 [corpo] art. 14 n.º 3 (vigor 2026-09-01). Before a final forfeiture decision, a vehicle, boat or
aircraft valued below 3000 € may only be sold. -/
def earlyOnlySale (isVehicleBoatAircraft : Bool) (valuation : Cents) : Bool :=
  isVehicleBoatAircraft && decide (valuation < cheapVehicleLimit)

/-- Source: Lei 45/2011 [corpo] art. 14 n.º 1 (vigor 2026-09-01). Early sale before a final forfeiture decision of the
assets of CPP art. 185.º n.º 1 under its conditions, or (n.º 3) of a cheap vehicle. -/
def earlySale (finalForfeiture cpp185n1Conditions isVehicleBoatAircraft : Bool) (valuation : Cents) : Bool :=
  !finalForfeiture && (cpp185n1Conditions || earlyOnlySale isVehicleBoatAircraft valuation)

/-- Destination of an asset forfeited by final decision. -/
inductive Destination | special | publicUseOrSale | saleOnly
  deriving DecidableEq, Repr

/-- Source: Lei 45/2011 [corpo] art. 17 n.ºs 2, 4 e 5 (vigor 2019-01-01). Special destination when the decision applies
a law fixing one; otherwise public/social use or sale; a vehicle, boat or aircraft valued below 3000 € is sold. -/
def destination (specialLaw isVehicleBoatAircraft : Bool) (valuation : Cents) : Destination :=
  if specialLaw then .special
  else if isVehicleBoatAircraft && decide (valuation < cheapVehicleLimit) then .saleOnly
  else .publicUseOrSale

/-- Source: Lei 45/2011 [corpo] art. 20-A n.º 10 (vigor 2019-01-01). Vehicles, boats and aircraft valued below 3000 € are
excluded from the operational-utility and State-fleet procedure (n.ºs 2-9) and sold at once. -/
def excludedFromFleetProcedure (isVehicleBoatAircraft : Bool) (valuation : Cents) : Bool :=
  isVehicleBoatAircraft && decide (valuation < cheapVehicleLimit)

theorem cheapVehicle_same_threshold (s : Bool) (v : Cents) :
    earlyOnlySale s v = excludedFromFleetProcedure s v ∧
    (destination false s v = .saleOnly ↔ excludedFromFleetProcedure s v = true) := by
  cases s <;> by_cases h : v < cheapVehicleLimit <;> simp [earlyOnlySale, excludedFromFleetProcedure, destination, h]

theorem gab_handles_every_cheap_vehicle (v uc : Cents) :
    gabIntervenes true true v uc = true := by simp [gabIntervenes]

/-! ## Art. 17 n.º 6 — split of the sale proceeds -/

/-- Source: Lei 45/2011 [corpo] art. 17 n.º 6 (vigor 2019-01-01). Shares in milli-percent: 50 % Fundo de Modernização
da Justiça, 49 % IGFEJ, 1 % Comissão de Proteção às Vítimas de Crimes. -/
def shareFMJ : Rate := 50000
def shareIGFEJ : Rate := 49000
def shareCPVC : Rate := 1000

/-- Source: Lei 45/2011 [corpo] art. 17 n.º 6 (vigor 2019-01-01). Amount of proceeds `x` going to share `r`, truncated. -/
def portion (x : Cents) (r : Rate) : Cents := x * r / 100000

theorem split_total : shareFMJ + shareIGFEJ + shareCPVC = 100000 := by decide

/-- The truncated split never exceeds the proceeds and loses at most 2 cents. -/
theorem split_rounding (x : Cents) :
    portion x shareFMJ + portion x shareIGFEJ + portion x shareCPVC ≤ x ∧
    x - (portion x shareFMJ + portion x shareIGFEJ + portion x shareCPVC) ≤ 2 := by
  unfold portion shareFMJ shareIGFEJ shareCPVC Cents Rate at *
  omega

/-! ## Art. 20.º-A — operational utility, ESPAP -/

/-- After the GAB's communication on day `c`, it stops administering the asset iff an
operational-utility procedure is pending or is started within 5 days; otherwise a later procedure
is barred and the asset stays with the GAB.

Source: Lei 45/2011 [corpo] art. 20-A n.ºs 2-4 (vigor 2019-01-01); Lei 45/2011 [corpo] art. 21 n.º
1 (vigor 2017-05-31). -/
def gabCeases (urgente : Bool) (c : Nat) (pending : Bool) (startedDay : Option Nat) : Bool :=
  pending || startedDay.any (fun s => decide (s ≤ fimPrazo urgente c 5))

/-- Communication of 13 July 2026: the five days end on 3 September, after the judicial holidays. -/
example :
    gabCeases false (Date.toDays ⟨2026, 7, 13⟩) false (some (Date.toDays ⟨2026, 9, 3⟩)) = true ∧
    gabCeases false (Date.toDays ⟨2026, 7, 13⟩) false (some (Date.toDays ⟨2026, 9, 4⟩)) =
      false := by
  decide +kernel

theorem late_start_barred (u : Bool) (c s : Nat) (h : fimPrazo u c 5 < s) :
    gabCeases u c false (some s) = false := by
  simp [gabCeases, h]

/-- The GAB informs ESPAP by the 15th of each month; `y` and `mes` are the month of the duty.

Source: Lei 45/2011 [corpo] art. 20-A n.º 7 (vigor 2019-01-01); Lei 45/2011 [corpo] art. 21 n.º 1
(vigor 2017-05-31). -/
def espapInfoInTime (y mes : Nat) (t : Date) : Bool :=
  decide (t.toDays ≤ roll pt.opn (Date.toDays ⟨y, mes, 15⟩))

/-- 15 March 2026 is a Sunday. -/
example :
    espapInfoInTime 2026 3 ⟨2026, 3, 16⟩ = true ∧ espapInfoInTime 2026 3 ⟨2026, 3, 17⟩ = false := by
  decide +kernel

/-! ## Art. 22 — report and evaluation -/

/-- The joint report on year `y` is due by 31 March of the following year.

Source: Lei 45/2011 [corpo] art. 22 n.º 1 (vigor 2017-05-31); Lei 45/2011 [corpo] art. 21 n.º 1
(vigor 2017-05-31). -/
def reportDeadline (y : Nat) : Date := Date.ofDays (roll pt.opn (Date.toDays ⟨y + 1, 3, 31⟩))

/-- 31 March 2024 was a Sunday. -/
example : reportDeadline 2023 = ⟨2024, 4, 1⟩ ∧ reportDeadline 2025 = ⟨2026, 3, 31⟩ := by
  decide +kernel

/-- Source: Lei 45/2011 [corpo] art. 22 n.º 3 (vigor 2017-05-31). The offices' activity is evaluated within five years
of a start date the article leaves open. -/
def evaluationInTime (start t : Date) : Bool := decide (t ≤ ⟨start.y + 5, start.m, start.d⟩)

end Law.Acts.Lei_45_2011.P007
