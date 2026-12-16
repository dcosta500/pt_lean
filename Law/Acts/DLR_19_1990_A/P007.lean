import Law.Common

/-!
# DLR 19/1990/A (Statute of the deputies to the Azores Legislative Assembly): suspension, immunities, transport,
# allowances, non-permanent deputies, declaration deadlines

## Articles formalized
4 (grounds of suspension; lifting for art. 22 n.º 1 i) and q)), 5 (temporary substitution: motives, who files, 10-day
minimum, two-year global cap, protection of employees), 6 (cessation of suspension; early return not before 10 days),
12 (inviolability: detention, suspension for criminal proceedings, secret ballot by absolute majority of those present),
14 (authorisation to act as juror, expert, witness, declarant, defendant; adjournment of official acts at most once),
16 (transport: means, 5 km threshold, five trips per session, island visits, communication to the Mesa),
17 (per diem allowances: full, one third, three-day caps, 6/10-day visit caps, three-day gap between meetings),
21 (dispensation of non-permanently assigned deputies), 24 (60-day declaration after taking office),
26 (60-day transitional deadline for deputies in office).

## Modelling choices and readings
* Penalties are the statutory maximum in months; "pena superior a três anos" is `> 36`.
* Art. 12 n.º 2: for crimes punishable with more than three years the Assembly does not decide; read (with art. 4 n.º 1 b))
  as automatic suspension. The national statute (Lei 7/1993 art. 11 n.º 3 a), read this session) says this expressly
  ("A suspensão é obrigatória").
* Art. 12 n.º 3 "maioria absoluta dos deputados presentes": more than half of those present (`2 * yes > present`).
* Art. 14 n.º 1 "sem autorização da Assembleia ..., no período de funcionamento efectivo do Plenário ou da Comissão
  Permanente, nos restantes casos": authorisation is always needed (outside the exceptions); the body that gives it is the
  plenary while it sits and the Comissão Permanente otherwise.
* Art. 5 n.º 1 "dois anos" per mandate: the number of days is a parameter `capDays` (calendar dependent).
* Art. 5 n.º 4 "por um período, de 30 dias, seguidos ou interpolados, em cada sessão legislativa": read as protection for up
  to 30 suspended days per session (`art5_protectedDays`).
* Art. 17: amounts are kept exact in thirds of a cent (n.º 4 grants one third). The daily rate (that of members of the
  Government) is a parameter. Art. 17 n.º 6, transport unavailability beyond three days without express justification:
  read as paying only three days. Gap between two meetings: "desde que não exceda três dias" is a condition on the whole
  gap, so a four-day gap gives nothing (`art17_gap_cliff`). Note only: the deputy is expected to travel home then.
* Art. 16 n.º 7: the number of trips "ali previstas" under n.º 6 is an input (`legsAllowed`).
* Distances in metres; art. 16 n.º 3 c) and art. 17 n.º 4 both require "superior a 5 km" (strict).
* Art. 24 and 26 "nos 60 dias posteriores": filing date ≤ trigger + 60 calendar days. The entry into force of the act is a
  parameter (the DB text has no entry-into-force article). Art. 26 concerns deputies in office at publication
  (1990-11-20) and is spent; it is encoded for completeness.

## Comparisons with the national statute (Lei 7/1993, read this session)
* Art. 5: regional minimum substitution 10 days (n.º 5); national minimum 30 days for motive d) (Lei 7/1993 art. 5 n.º 5).
  `regional_substitution_shorter_than_national`.
* Art. 12 n.º 1: the regional exception covers any crime punishable with more than three years in flagrante delito; the
  national one only "crime doloso" (Lei 7/1993 art. 11 n.º 1). `regional_detention_exception_wider`.

## Notes (not findings)
* Art. 14 n.º 1 lets a deputy be heard as defendant without authorisation when "presos em caso de flagrante delito". By
  art. 12 n.º 1 such an arrest without authorisation is lawful only for crimes over three years, already covered by the
  second limb; the first limb adds something only when the arrest was authorised (`art14_flagrante_limb`).
* Art. 6 n.º 3 and art. 5 n.º 5 agree: a granted substitution lasts at least 10 days (`art6_min_effective`).
* Art. 4 n.º 2: at most three liftings per session (`art4_at_most_three_liftings`).

## Findings
None.

## Left out
Art. 5 n.º 2 motives are judged by the President (inputs); art. 16 n.º 6 regulation by the Mesa; art. 17 n.º 7 and
art. 16 n.º 9 Mesa deliberation (input); art. 21 n.º 1 scope of assignment (input).
-/

namespace Law.Acts.DLR_19_1990_A.P007

open Law

/-! ### Art. 4: grounds of suspension and lifting -/

/-- The alíneas of art. 22 n.º 1 that matter for art. 4 n.º 2; every other alínea is `other`. -/
inductive Incompat where
  | i_mayorFullTime
  | q_publicCompanyBoard
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 19/1990/A [corpo] art. 4 n.º 1 (vigor 1900-01-01). The mandate is suspended on a granted substitution
request (art. 5), a criminal suspension (art. 12) or an incompatibility of art. 22 n.º 1. -/
def art4_suspended (substitutionGranted criminalSuspension incompatible : Bool) : Bool :=
  substitutionGranted || criminalSuspension || incompatible

/-- Sum of a list of periods in days. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- Source: DLR 19/1990/A [corpo] art. 4 n.º 2 (vigor 1900-01-01). Suspension for art. 22 n.º 1 i) or q) may be lifted
for periods of at least 10 days each, at most 30 days in the session, with a substitute ensured for the same period. -/
def art4_liftingAllowed (a : Incompat) (periods : List Nat) (substituteEnsured : Bool) : Bool :=
  (a == .i_mayorFullTime || a == .q_publicCompanyBoard) && substituteEnsured &&
    periods.all (fun p => decide (10 ≤ p)) && decide (total periods ≤ 30)

theorem total_ge (ps : List Nat) (h : ps.all (fun p => decide (10 ≤ p)) = true) : 10 * ps.length ≤ total ps := by
  induction ps with
  | nil => simp [total]
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih h.2
    simp only [List.length_cons, total]
    omega

/-- At most three liftings per legislative session. -/
theorem art4_at_most_three_liftings (a : Incompat) (ps : List Nat) (s : Bool)
    (h : art4_liftingAllowed a ps s = true) : ps.length ≤ 3 := by
  simp only [art4_liftingAllowed, Bool.and_eq_true, decide_eq_true_eq] at h
  have := total_ge ps h.1.2
  omega

/-- No other incompatibility can be lifted. -/
theorem art4_lifting_only_i_q (ps : List Nat) (s : Bool) : art4_liftingAllowed .other ps s = false := by
  simp [art4_liftingAllowed]

/-! ### Art. 5: temporary substitution -/

inductive Motive where
  | seriousIllness
  | urgentProfessional
  | partyFunctions
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 19/1990/A [corpo] art. 5 n.º 2 (vigor 1900-01-01). The closed list of relevant motives. -/
def art5_relevant : Motive → Bool
  | .other => false
  | _ => true

inductive Filer where
  | deputy
  | groupDirection
  | partyOrgan
  deriving DecidableEq, Repr

/-- Source: DLR 19/1990/A [corpo] art. 5 n.os 1, 3, 5 (vigor 1900-01-01). A substitution request may be granted when the
motive is relevant, it is filed by the deputy or (with the deputy's consent declaration) by the group direction or party
organ, it lasts at least 10 days, and the substitutions of the mandate total at most two years (`capDays`). -/
def art5_mayBeGranted (m : Motive) (f : Filer) (consent : Bool) (days priorDays capDays : Nat) : Bool :=
  art5_relevant m && (f == .deputy || consent) && decide (10 ≤ days) && decide (priorDays + days ≤ capDays)

/-- Source: DLR 19/1990/A [corpo] art. 5 n.º 4 (vigor 1900-01-01). Employees (public service, public companies, other
employees) keep their rights except pay for up to 30 suspended days per legislative session. -/
def art5_protectedDays (employee : Bool) (suspendedDaysInSession : Nat) : Nat :=
  if employee then min suspendedDaysInSession 30 else 0

/-- Source: Lei 7/1993 [decreto] art. 5 n.º 5 (vigor 2021-08-17). National minimum substitution period for motive d): 30 days. -/
def national_minSubstitutionDays : Nat := 30

/-- A 10-to-29-day substitution is possible regionally, below the national minimum for motive d). -/
theorem regional_substitution_shorter_than_national :
    art5_mayBeGranted .urgentProfessional .deputy false 10 0 730 = true ∧ 10 < national_minSubstitutionDays := by
  decide

/-! ### Art. 6: cessation of suspension -/

/-- Source: DLR 19/1990/A [corpo] art. 6 n.º 1 a), n.º 3 (vigor 1900-01-01). A substitution suspension ends on day `t`
when the period has run, or on an early return announced by the deputy (or with consent through the group or party),
but never before day 10. -/
def art6_substitutionEnds (requestedDays t : Nat) (earlyReturn returnAuthorised : Bool) : Bool :=
  decide (requestedDays ≤ t) || (earlyReturn && returnAuthorised && decide (10 ≤ t))

/-- Source: DLR 19/1990/A [corpo] art. 6 n.º 1 b), c) (vigor 1900-01-01). Criminal suspension ends on acquittal or
equivalent or when the sentence is served; incompatibility suspension when the incompatible function ends. -/
def art6_otherEnds (criminal acquittal sentenceServed incompatibleFunctionEnded : Bool) : Bool :=
  if criminal then acquittal || sentenceServed else incompatibleFunctionEnded

/-- Source: DLR 19/1990/A [corpo] art. 6 n.º 2 (vigor 1900-01-01). The substitute's powers end on the date the deputy resumes. -/
def art6_substituteEnd (suspensionEnd : Date) : Date := suspensionEnd

/-- With art. 5 n.º 5, a granted substitution lasts at least 10 days. -/
theorem art6_min_effective (m : Motive) (f : Filer) (c : Bool) (d p cap t : Nat) (e r : Bool)
    (hg : art5_mayBeGranted m f c d p cap = true) (he : art6_substitutionEnds d t e r = true) : 10 ≤ t := by
  simp only [art5_mayBeGranted, Bool.and_eq_true, decide_eq_true_eq] at hg
  simp only [art6_substitutionEnds, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at he
  omega

/-! ### Art. 12: inviolability -/

/-- Source: DLR 19/1990/A [corpo] art. 12 n.º 1 (vigor 1900-01-01). Detention without authorisation of the Assembly only
for a crime punishable with more than three years and in flagrante delito. -/
def art12_detainWithoutAuth (maxPenaltyMonths : Nat) (flagrante : Bool) : Bool :=
  decide (36 < maxPenaltyMonths) && flagrante

/-- Source: DLR 19/1990/A [corpo] art. 12 n.º 2 (vigor 1900-01-01). After a definitive indictment the deputy is suspended:
automatically for crimes over three years (reading), otherwise if the Assembly so decides. -/
def art12_suspended (indicted : Bool) (maxPenaltyMonths : Nat) (assemblyVotesSuspension : Bool) : Bool :=
  indicted && (decide (36 < maxPenaltyMonths) || assemblyVotesSuspension)

/-- Source: DLR 19/1990/A [corpo] art. 12 n.º 3 (vigor 1900-01-01). The decision is taken by secret ballot, by absolute
majority of the deputies present, after the opinion of the Comissão de Organização e Legislação. -/
def art12_decisionPasses (secretBallot opinionGiven : Bool) (yes present : Nat) : Bool :=
  secretBallot && opinionGiven && decide (present < 2 * yes)

/-- Source: Lei 7/1993 [decreto] art. 11 n.º 1 (vigor 1900-01-01). National exception: intentional crime ("doloso") with
maximum over three years, in flagrante delito. -/
def national_detainWithoutAuth (maxPenaltyMonths : Nat) (intentional flagrante : Bool) : Bool :=
  intentional && decide (36 < maxPenaltyMonths) && flagrante

/-- The regional exception also covers non-intentional crimes, which the national one excludes. -/
theorem regional_detention_exception_wider :
    (∀ n i f, national_detainWithoutAuth n i f = true → art12_detainWithoutAuth n f = true) ∧
    (art12_detainWithoutAuth 48 true = true ∧ national_detainWithoutAuth 48 false true = false) := by
  refine ⟨?_, by decide⟩
  intro n i f h
  simp only [national_detainWithoutAuth, art12_detainWithoutAuth, Bool.and_eq_true] at *
  exact ⟨h.1.2, h.2⟩

/-! ### Art. 14: hearings and adjournment -/

inductive Role where
  | juror
  | expert
  | witness
  | declarant
  | defendant
  deriving DecidableEq, Repr

inductive AuthBody where
  | plenary
  | standingCommittee
  deriving DecidableEq, Repr

/-- Source: DLR 19/1990/A [corpo] art. 14 n.º 1 (vigor 1900-01-01). Authorisation is needed except for a defendant arrested
in flagrante delito or suspected of a crime punishable with more than three years. -/
def art14_needsAuth (r : Role) (arrestedFlagrante : Bool) (maxPenaltyMonths : Nat) : Bool :=
  !(r == .defendant && (arrestedFlagrante || decide (36 < maxPenaltyMonths)))

/-- Source: DLR 19/1990/A [corpo] art. 14 n.º 1 (vigor 1900-01-01). The plenary authorises while it sits; the Comissão
Permanente otherwise. -/
def art14_authBody (plenarySitting : Bool) : AuthBody :=
  if plenarySitting then .plenary else .standingCommittee

/-- Source: DLR 19/1990/A [corpo] art. 14 n.º 2 (vigor 1900-01-01). A decision on authorisation is valid only after hearing
the deputy. -/
def art14_decisionValid (deputyHeard : Bool) : Bool := deputyHeard

/-- Source: DLR 19/1990/A [corpo] art. 14 n.os 3, 4 (vigor 1900-01-01). Absence due to Assembly work justifies adjournment
of an external official act without cost, at most once per act. -/
def art14_adjournmentJustified (absenceForAssembly : Bool) (priorInvocations : Nat) : Bool :=
  absenceForAssembly && priorInvocations == 0

/-- An arrest is lawful when authorised or within art. 12 n.º 1. If a deputy arrested in flagrante for a crime of at most
three years is heard as defendant without authorisation under art. 14, the arrest itself must have been authorised. -/
theorem art14_flagrante_limb (authorised : Bool) (n : Nat)
    (lawful : (authorised || art12_detainWithoutAuth n true) = true) (hn : n ≤ 36) : authorised = true := by
  cases authorised
  · simp [art12_detainWithoutAuth] at lawful; omega
  · rfl

/-! ### Art. 16: transport -/

inductive Means where
  | requisition
  | charterReimbursement
  | carReimbursement
  deriving DecidableEq, Repr

/-- Source: DLR 19/1990/A [corpo] art. 16 n.º 3 (vigor 1900-01-01). Official requisition of air or sea transport; charter
reimbursement only when that is shown impossible; car reimbursement only for distances over 5 km. -/
def art16_meansAllowed (m : Means) (collectiveImpossible : Bool) (distanceMetres : Nat) : Bool :=
  match m with
  | .requisition => true
  | .charterReimbursement => collectiveImpossible
  | .carReimbursement => decide (5000 < distanceMetres)

inductive Trip where
  /-- n.º 1: residence to plenary, Mesa or committee work. -/
  | work
  /-- n.º 2: assigned deputies to the meeting of art. 17 n.º 3. -/
  | groupMeeting
  /-- n.º 4: home at the end of each week of work. -/
  | weekend
  /-- n.º 5: residence to the electoral circle, for deputies living outside it. -/
  | toCircle
  /-- n.os 6, 7: annual visit to the islands. -/
  | islandVisit
  /-- n.º 9: any other trip. -/
  | other
  deriving DecidableEq, Repr

structure TripCtx where
  assigned : Bool
  residesOutsideCircle : Bool
  toCircleTripsUsed : Nat
  islandVisitsUsed : Nat
  /-- n.º 7 option: two visits to islands with regional secretariats. -/
  twoVisitOption : Bool
  allToSecretariatIslands : Bool
  legsUsed : Nat
  legsAllowed : Nat
  communicatedToMesa : Bool
  officialMission : Bool

/-- Source: DLR 19/1990/A [corpo] art. 16 n.os 1, 2, 4 to 9 (vigor 1900-01-01). Whether the next trip of kind `t` is
covered, given the trips already used. -/
def art16_entitled (t : Trip) (c : TripCtx) : Bool :=
  match t with
  | .work => true
  | .groupMeeting => c.assigned
  | .weekend => c.communicatedToMesa
  | .toCircle => c.residesOutsideCircle && decide (c.toCircleTripsUsed < 5) && c.communicatedToMesa
  | .islandVisit =>
      c.communicatedToMesa &&
        (if c.twoVisitOption then
          decide (c.islandVisitsUsed < 2) && c.allToSecretariatIslands && decide (c.legsUsed < c.legsAllowed)
        else decide (c.islandVisitsUsed < 1))
  | .other => c.officialMission

/-! ### Art. 17: per diem allowances (exact, in thirds of a cent) -/

inductive AllowanceCase where
  /-- n.º 1: meetings, deputy resident outside the island. -/
  | meeting
  /-- n.º 2: days at the seat just before each legislative period. -/
  | preSession
  /-- n.º 3: group meetings in months without plenary. -/
  | groupMeeting
  /-- n.º 5: visits under art. 16 n.os 4 to 6. -/
  | visit (saoMiguel : Bool)
  /-- n.º 6: transport unavailable. -/
  | noTransport (justified : Bool)
  /-- n.º 6: gap between two meetings, deputy not going home. -/
  | gap (wentHome : Bool)
  deriving DecidableEq, Repr

/-- Source: DLR 19/1990/A [corpo] art. 17 n.os 1 to 3, 5, 6 (vigor 1990-12-31). Days paid at the full rate, for a deputy
resident outside the meeting island. -/
def art17_paidDays : AllowanceCase → Nat → Nat
  | .meeting, d => d
  | .preSession, d => min d 3
  | .groupMeeting, d => min d 3
  | .visit sm, d => min d (if sm then 10 else 6)
  | .noTransport j, d => if j then d else min d 3
  | .gap home, d => if !home && d ≤ 3 then d else 0

/-- Source: DLR 19/1990/A [corpo] art. 17 n.os 1, 4 (vigor 1990-12-31). Meeting allowance in thirds of a cent: full rate for
residents outside the island; one third for residents of the island living more than 5 km away; nothing otherwise. -/
def art17_meetingThirds (rate : Cents) (outsideIsland : Bool) (distanceMetres days : Nat) : Int :=
  if outsideIsland then 3 * rate * days
  else if 5000 < distanceMetres then rate * days else 0

/-- Source: DLR 19/1990/A [corpo] art. 17 n.º 7 (vigor 1990-12-31). Other trips give an allowance only on an official
mission by Mesa deliberation. -/
def art17_otherEntitled (officialMission : Bool) : Bool := officialMission

/-- A three-day gap between meetings is paid in full; a four-day gap gives nothing. -/
theorem art17_gap_cliff : art17_paidDays (.gap false) 3 = 3 ∧ art17_paidDays (.gap false) 4 = 0 := by decide

/-- Residents of the island at exactly 5 km get nothing; just above, one third. -/
theorem art17_five_km (rate : Cents) (d : Nat) :
    art17_meetingThirds rate false 5000 d = 0 ∧ art17_meetingThirds rate false 5001 d = rate * d := by
  simp [art17_meetingThirds]

/-! ### Art. 21: non-permanently assigned deputies -/

inductive Dispensation where
  /-- a) effective sittings of plenary, Mesa, committees or delegations. -/
  | sitting
  /-- b) in the circle, day `k` (1-based) before the plenary/departure or after its end/return. -/
  | aroundPlenary (k : Nat)
  /-- c) in the circle, the `k`-th day used in the month. -/
  | monthlyCircle (k : Nat)
  /-- d) trips of art. 16 n.os 4 to 6. -/
  | trip16
  deriving DecidableEq, Repr

/-- Source: DLR 19/1990/A [corpo] art. 21 n.os 1, 2 (vigor 1900-01-01). Dispensation from professional activity for a
deputy who opted out of permanent assignment. -/
def art21_dispensed (permanentlyAssigned : Bool) : Dispensation → Bool
  | .sitting => !permanentlyAssigned
  | .aroundPlenary k => !permanentlyAssigned && decide (1 ≤ k ∧ k ≤ 5)
  | .monthlyCircle k => !permanentlyAssigned && decide (1 ≤ k ∧ k ≤ 5)
  | .trip16 => !permanentlyAssigned

/-! ### Arts. 24 and 26: declaration deadlines -/

/-- Source: DLR 19/1990/A [corpo] art. 24 (vigor 1900-01-01). The declaration of no incompatibility is filed at the
Procuradoria-Geral da República within 60 days after taking office. -/
def art24_onTime (tookOffice filed : Date) : Bool :=
  decide (tookOffice.toDays ≤ filed.toDays ∧ filed.toDays ≤ tookOffice.toDays + 60)

/-- Source: DLR 19/1990/A [corpo] art. 26 (vigor 1900-01-01). Deputies in office at publication comply within 60 days of
the entry into force (a parameter). -/
def art26_onTime (entryIntoForce done : Date) : Bool :=
  decide (done.toDays ≤ entryIntoForce.toDays + 60)

end Law.Acts.DLR_19_1990_A.P007
