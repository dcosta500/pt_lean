import Law.Common

/-!
# DL 29-A/2011 (execução do Orçamento do Estado para 2011), batch 014

## Articles formalized
* [decreto] 49: who uploads staff data to the DGAEP instruments (n.º 1-3) and the semi-annual deadlines of
  15 January / 15 July (n.º 4); the one-off 2010 training-data deadline of 15 April 2011 (n.º 5).
* [decreto] 50: SNS monthly accounts due by day 20 of the month following the month reported (n.º 1).
* [decreto] 51: 15 % retention on the budget appropriation / OE transfer in the month after the breach (n.º 1 a)),
  non-processing of DGO files (n.º 1 b)), restitution with the twelfth of the month after the cure (n.º 2), the
  exception for fixed and permanent pay (n.º 3), the 15 % retention on ACSS transfers for breach of art. 50 n.º 1
  (n.º 4) and its restitution (n.º 5).
* [decreto] 56: monthly deadline of day 7 for the institutions (n.º 1) and IGFSS's registration deadlines (n.º 2 a)-f)).
* [decreto] 59: the 260 000 000 € ceiling on short-term ESF bridging credit lines (n.º 2), amortisation by the end of
  the budget year (n.º 3), preference for IGCP in identical conditions (n.º 4).
* [decreto] 60: direct award up to the EU thresholds during 2011 (n.º 1-2), extra medical acts deemed awarded when the
  contract is below 12 500 € (n.º 3), avença renewal (n.º 4), extension to other technicians with prior authorisation
  (n.º 5).
* [decreto] 64: 31 May 2011 deadlines (n.º 1, n.º 3 second part) and the quarterly deadline of day 30 of the month after
  the quarter (n.º 2 b), n.º 3).
* [decreto] 66: default municipal IRS participation of 5 % absent a (timely) deliberation.
* [decreto] 81: six-month deadline for revising INAC's statutes (n.º 1) and the transitional regime (n.º 2).

## Modelling choices and readings
* Money in cents, rates in milli-percent; 15 % retentions are kept exact (`scaled`, units of 10⁻⁵ cent).
* Months for arts. 51 are absolute month indices (`Nat`); "no mês seguinte" is index + 1.
* 49 n.º 4: "semestralmente até 15 de Janeiro e 15 de Julho" is read as two upload deadlines in each calendar year; the
  text does not say which reference date each upload covers.
* 51 n.º 3 refers only to n.º 1, so the fixed-pay exception does not reach the ACSS retention of n.º 4
  (`art51_acss_retention_ignores_fixed_pay_exception`). A breach of art. 50 n.º 1 is also a breach of a duty "da
  presente secção" (arts. 49-51 form Secção III), so n.º 1 and n.º 4 can both apply, on different money flows (OE vs
  ACSS transfers); `art51_art50_breach_triggers_both`. Noted, not claimed as a finding: the flows differ.
* 51 n.º 2: if the information is supplied in the very month of the breach, retention and restitution fall in the same
  month (`art51_same_month_cure_nets_out`).
* 59 n.º 2: the ceiling is read as a cap on the total amount of credit lines contracted.
* 60 n.º 1: "até aos limiares comunitários" read inclusively; the threshold is a parameter. Its year limit ("durante o
  presente ano económico") is modelled as `year = 2011`.
* 66: Lei 2/2007 art. 20 n.º 1 (read from the DB) fixes the maximum variable participation at 5 %; the default of
  art. 66 is that maximum, so a municipality that does not deliberate never receives less than one that deliberates
  (`art66_default_is_maximum`). Defined locally with its own Source line.
* 81 n.º 1: "seis meses a contar da data da publicação" computed as the same day six calendar months after
  2011-03-01 (publication date shown in the DB header).

## Findings
None.

## Left out (triage)
* 65 and 70: limited by their own text to 2011 (2011 debt limits and dates; report due by end of June 2011).
-/

namespace Law.Acts.DL_29_A_2011.P014

open Law

/-! ## Calendar helpers -/

/-- The month after `(y, m)`. -/
def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Day `d` of the month following `(y, m)`. -/
def dayOfNextMonth (y m d : Nat) : Date := ⟨(nextMonth y m).1, (nextMonth y m).2, d⟩

/-- Last day of the month following `(y, m)`. -/
def endOfNextMonth (y m : Nat) : Date :=
  ⟨(nextMonth y m).1, (nextMonth y m).2, Date.daysInMonth (nextMonth y m).1 (nextMonth y m).2⟩

/-- Month that ends a calendar quarter. -/
def isQuarterEnd (m : Nat) : Bool := m == 3 || m == 6 || m == 9 || m == 12

/-! ## Art. 49 -/

/-- Kinds of entity addressed by art. 49. -/
inductive Entity49
  | integratedService      -- serviço integrado (other than a secretaria-geral)
  | secretariaGeral        -- a secretaria-geral (itself an integrated service)
  | autonomousFund         -- serviço ou fundo autónomo
  | epe (hasPublicEmploymentMap : Bool)  -- entidade pública empresarial
  | other
  deriving DecidableEq, Repr

/-- Source: DL 29-A/2011 [decreto] art. 49 n.º 1 (vigor 1900-01-01). Integrated services and autonomous funds upload
data on their own staff (headcount by a) i)-v), disabled staff b), service providers c)). -/
def art49_uploadsOwnStaff : Entity49 → Bool
  | .integratedService | .secretariaGeral | .autonomousFund => true
  | _ => false

/-- Source: DL 29-A/2011 [decreto] art. 49 n.º 2 (vigor 1900-01-01). Secretarias-gerais also upload data on the staff
in special mobility assigned to them. -/
def art49_uploadsMobilityStaff : Entity49 → Bool
  | .secretariaGeral => true
  | _ => false

/-- Source: DL 29-A/2011 [decreto] art. 49 n.º 3 (vigor 1900-01-01). EPEs upload the same data for the staff in their
staff maps, only if they have staff maps under the public-employment regime. -/
def art49_epeUploads : Entity49 → Bool
  | .epe true => true
  | _ => false

/-- Source: DL 29-A/2011 [decreto] art. 49 n.º 4 (vigor 1900-01-01). The two semi-annual upload deadlines of year
`y`: 15 January (first upload) and 15 July (second upload). -/
def art49_deadline (y : Nat) (secondUpload : Bool) : Date :=
  if secondUpload then ⟨y, 7, 15⟩ else ⟨y, 1, 15⟩

/-- An upload made on `t` is on time for the given deadline. -/
def art49_onTime (y : Nat) (secondUpload : Bool) (t : Date) : Bool :=
  decide (t ≤ art49_deadline y secondUpload)

/-- Source: DL 29-A/2011 [decreto] art. 49 n.º 5 (vigor 1900-01-01). The n.º 1 services report 2010 training data
by 15 April 2011. -/
def art49_trainingDeadline : Date := ⟨2011, 4, 15⟩

/-- An entity must upload something under art. 49 n.º 1-3 iff it is a SI/SFA or an EPE with public-employment maps. -/
theorem art49_who_uploads (e : Entity49) :
    (art49_uploadsOwnStaff e || art49_epeUploads e) = true ↔
      (e = .integratedService ∨ e = .secretariaGeral ∨ e = .autonomousFund ∨ e = .epe true) := by
  cases e with
  | epe b => cases b <;> simp [art49_uploadsOwnStaff, art49_epeUploads]
  | _ => simp [art49_uploadsOwnStaff, art49_epeUploads]

/-! ## Art. 50 -/

/-- Source: DL 29-A/2011 [decreto] art. 50 n.º 1 (vigor 1900-01-01). Monthly accounts of SNS institutions for month
`(y, m)` are due at ACSS by day 20 of the following month. -/
def art50_deadline (y m : Nat) : Date := dayOfNextMonth y m 20

/-- Source: DL 29-A/2011 [decreto] art. 50 n.º 1 (vigor 1900-01-01). Sending on `t` complies with the deadline. -/
def art50_compliant (y m : Nat) (t : Date) : Bool := decide (t ≤ art50_deadline y m)

/-- The December accounts are due on 20 January of the next year. -/
theorem art50_december_rolls_over (y : Nat) : art50_deadline y 12 = ⟨y + 1, 1, 20⟩ := by
  simp [art50_deadline, dayOfNextMonth, nextMonth]

/-! ## Art. 51 -/

/-- Source: DL 29-A/2011 [decreto] art. 51 n.º 1 a) (vigor 1900-01-01). Retention rate: 15 %. -/
def art51_retentionRate : Rate := 15000

/-- Source: DL 29-A/2011 [decreto] art. 51 n.º 1 a) e n.º 3 (vigor 1900-01-01). Retention, in units of 10⁻⁵ cent, on a
monthly appropriation / OE transfer `amount` of which `fixedPay` is for fixed and permanent pay (excepted by n.º 3);
zero if there is no breach of the section's information duties. -/
def art51_oeRetention (breach : Bool) (amount fixedPay : Cents) : Int :=
  if breach then scaled (max (amount - max fixedPay 0) 0) art51_retentionRate else 0

/-- Source: DL 29-A/2011 [decreto] art. 51 n.º 1 a) (vigor 1900-01-01). The retention is applied in the month after the
breach (absolute month index). -/
def art51_retentionMonth (breachMonth : Nat) : Nat := breachMonth + 1

/-- Source: DL 29-A/2011 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Restitution with the twelfth of the month after
the information is supplied. -/
def art51_restitutionMonth (cureMonth : Nat) : Nat := cureMonth + 1

/-- Source: DL 29-A/2011 [decreto] art. 51 n.º 1 b) (vigor 1900-01-01). Files sent to DGO by a defaulting entity are
not processed. -/
def art51_dgoProcesses (inBreach : Bool) : Bool := !inBreach

/-- Source: DL 29-A/2011 [decreto] art. 51 n.º 4 (vigor 1900-01-01). Total or partial breach of art. 50 n.º 1: 15 % of
the monthly ACSS transfer (duodécimo or advance), no fixed-pay exception. -/
def art51_acssRetention (totalOrPartialBreach : Bool) (transfer : Cents) : Int :=
  if totalOrPartialBreach then scaled (max transfer 0) art51_retentionRate else 0

/-- Source: DL 29-A/2011 [decreto] art. 51 n.º 5 (vigor 1900-01-01). ACSS restitution in the month after the cure. -/
def art51_acssRestitutionMonth (cureMonth : Nat) : Nat := cureMonth + 1

/-- Duties of Secção III (arts. 49 and 50) whose breach triggers art. 51 n.º 1. -/
inductive Duty | art49 | art50n1 | art50other
  deriving DecidableEq, Repr

/-- Source: DL 29-A/2011 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Every duty of the section triggers n.º 1. -/
def art51_n1Applies (_ : Duty) : Bool := true

/-- Source: DL 29-A/2011 [decreto] art. 51 n.º 4 (vigor 1900-01-01). Only art. 50 n.º 1 triggers n.º 4. -/
def art51_n4Applies : Duty → Bool
  | .art50n1 => true
  | _ => false

/-- A breach of art. 50 n.º 1 triggers both retentions (on different flows). -/
theorem art51_art50_breach_triggers_both :
    art51_n1Applies .art50n1 = true ∧ art51_n4Applies .art50n1 = true := ⟨rfl, rfl⟩

/-- The n.º 1 retention never exceeds 15 % of the amount. -/
theorem art51_oe_retention_bounded (a f : Cents) (ha : 0 ≤ a) :
    art51_oeRetention true a f ≤ a * 15000 := by
  unfold Cents at *
  simp only [art51_oeRetention, scaled, art51_retentionRate, if_true]
  have h1 : max (a - max f 0) 0 ≤ a := by simp only [Int.max_def]; split <;> split <;> omega
  omega

/-- On the same amount, the ACSS retention ignores the fixed-pay exception and so is strictly larger when the amount
has a positive fixed-pay share. -/
theorem art51_acss_retention_ignores_fixed_pay_exception (a f : Cents) (hf : 0 < f) (hfa : f ≤ a) :
    art51_oeRetention true a f < art51_acssRetention true a := by
  unfold Cents at *
  simp only [art51_oeRetention, art51_acssRetention, scaled, art51_retentionRate, if_true]
  have h1 : max (a - max f 0) 0 = a - f := by simp only [Int.max_def]; split <;> split <;> omega
  have h2 : max a 0 = a := by simp only [Int.max_def]; split <;> omega
  rw [h1, h2]
  omega

/-- If the information is supplied in the month of the breach, retention and restitution fall in the same month. -/
theorem art51_same_month_cure_nets_out (m : Nat) :
    art51_retentionMonth m = art51_restitutionMonth m := rfl

/-! ## Art. 56 -/

/-- Source: DL 29-A/2011 [decreto] art. 56 n.º 1 (vigor 1900-01-01). Institutions report month `(y, m)` to IGFSS by the
7th day of the following month. -/
def art56_institutionDeadline (y m : Nat) : Date := dayOfNextMonth y m 7

/-- Source: DL 29-A/2011 [decreto] art. 56 n.º 2 a) (vigor 1900-01-01). IGFSS registers the monthly execution by day 18
of the following month. -/
def art56_monthlyRegistration (y m : Nat) : Date := dayOfNextMonth y m 18

/-- Source: DL 29-A/2011 [decreto] art. 56 n.º 2 b), c) e f) (vigor 1900-01-01). Quarterly execution, annual forecast
and debt/assets: by the end of the month following the quarter ending in month `m`; `none` if `m` is not a quarter
end. -/
def art56_quarterlyRegistration (y m : Nat) : Option Date :=
  if isQuarterEnd m then some (endOfNextMonth y m) else none

/-- Source: DL 29-A/2011 [decreto] art. 56 n.º 2 e) (vigor 1900-01-01). Debt and assets data under Reg. 3605/93: by
31 January and 31 July. -/
def art56_debtDeadlines (y : Nat) : List Date := [⟨y, 1, 31⟩, ⟨y, 7, 31⟩]

/-- IGFSS's monthly registration deadline is always 11 days after the institutions' deadline, in the same month. -/
theorem art56_igfss_after_institutions (y m : Nat) :
    art56_institutionDeadline y m < art56_monthlyRegistration y m := by
  show (dayOfNextMonth y m 7).key < (dayOfNextMonth y m 18).key
  simp [dayOfNextMonth, Date.key]

/-- The quarterly registration deadlines are exactly 30 April, 31 July, 31 October and 31 January. -/
theorem art56_quarterly_dates (y : Nat) :
    art56_quarterlyRegistration y 3 = some ⟨y, 4, 30⟩ ∧ art56_quarterlyRegistration y 6 = some ⟨y, 7, 31⟩ ∧
    art56_quarterlyRegistration y 9 = some ⟨y, 10, 31⟩ ∧
    art56_quarterlyRegistration y 12 = some ⟨y + 1, 1, 31⟩ := by
  simp [art56_quarterlyRegistration, isQuarterEnd, endOfNextMonth, nextMonth, Date.daysInMonth]

/-! ## Art. 59 -/

/-- Source: DL 29-A/2011 [decreto] art. 59 n.º 2 (vigor 1900-01-01). Ceiling on short-term ESF bridging credit lines:
260 000 000 €. -/
def art59_creditCeiling : Cents := 26000000000

/-- Source: DL 29-A/2011 [decreto] art. 59 n.º 2 (vigor 1900-01-01). Total amount of credit lines within the ceiling. -/
def art59_withinCeiling (total : Cents) : Bool := decide (total ≤ art59_creditCeiling)

/-- Source: DL 29-A/2011 [decreto] art. 59 n.º 3 (vigor 1900-01-01). Credit lines are amortised by the end of the
budget year `y`. -/
def art59_amortisationDeadline (y : Nat) : Date := ⟨y, 12, 31⟩

/-- Source: DL 29-A/2011 [decreto] art. 59 n.º 4 (vigor 1900-01-01). IGFSS uses IGCP when IGCP offers identical
conditions; otherwise the preference does not bind. -/
def art59_mustPreferIGCP (igcpIdenticalConditions : Bool) : Bool := igcpIdenticalConditions

/-! ## Art. 60 -/

/-- Source: DL 29-A/2011 [decreto] art. 60 n.º 1 e n.º 2 (vigor 1900-01-01). Direct award of medical services (social
security incapacity systems, or ADSE medical boards / home checks) allowed in 2011 up to the EU threshold
(a parameter). -/
def art60_directAwardAllowed (year : Nat) (coveredService : Bool) (value euThreshold : Cents) : Bool :=
  year == 2011 && coveredService && decide (value ≤ euThreshold)

/-- Source: DL 29-A/2011 [decreto] art. 60 n.º 3 (vigor 1900-01-01). Value below which extra medical acts by
contracted experts are deemed legally awarded: 12 500 €. -/
def art60_extraActsCeiling : Cents := 1250000

/-- Source: DL 29-A/2011 [decreto] art. 60 n.º 3 (vigor 1900-01-01). Extra acts beyond the committed number are deemed
awarded iff the contract value is strictly below 12 500 €. -/
def art60_extraActsDeemedAwarded (actsDone actsCommitted : Nat) (contractValue : Cents) : Bool :=
  decide (actsCommitted < actsDone) && decide (contractValue < art60_extraActsCeiling)

/-- Source: DL 29-A/2011 [decreto] art. 60 n.º 4 (vigor 1900-01-01). Avença contracts for the n.º 3 functions may be
kept and renewed for the purposes of art. 78 of the Estatuto da Aposentação. -/
def art60_avencaRenewalAllowed (forN3Functions : Bool) : Bool := forN3Functions

/-- Source: DL 29-A/2011 [decreto] art. 60 n.º 5 (vigor 1900-01-01). The article extends to other technicians of the
special-education multidisciplinary teams only with prior authorisation of the finance and public-administration
ministers. -/
def art60_extendsToOtherTechnicians (specialEducationTeam priorAuthorisation : Bool) : Bool :=
  specialEducationTeam && priorAuthorisation

/-- The 12 500 € cliff: a contract of exactly 12 500 € does not benefit, one cent less does. -/
theorem art60_cliff (d c : Nat) (h : c < d) :
    art60_extraActsDeemedAwarded d c 1250000 = false ∧ art60_extraActsDeemedAwarded d c 1249999 = true := by
  simp [art60_extraActsDeemedAwarded, art60_extraActsCeiling, h]

/-- Outside 2011 the n.º 1 direct-award route is closed, whatever the value. -/
theorem art60_only_2011 (y : Nat) (h : y ≠ 2011) (s : Bool) (v t : Cents) :
    art60_directAwardAllowed y s v t = false := by
  simp [art60_directAwardAllowed, h]

/-! ## Art. 64 -/

/-- Source: DL 29-A/2011 [decreto] art. 64 n.º 1 (vigor 1900-01-01). Municipalities report 2010 accounts to DGO by
31 May 2011. -/
def art64_accountsDeadline : Date := ⟨2011, 5, 31⟩

/-- Source: DL 29-A/2011 [decreto] art. 64 n.º 2 b) e n.º 3 (vigor 1900-01-01). Quarterly information to DGAL by day 30
of the month after the quarter ending in month `m`; `none` if `m` is not a quarter end. -/
def art64_quarterlyDeadline (y m : Nat) : Option Date :=
  if isQuarterEnd m then some (dayOfNextMonth y m 30) else none

/-- Source: DL 29-A/2011 [decreto] art. 64 n.º 3 (vigor 1900-01-01). 2010 accounts of participated entities by 31 May
(2011). -/
def art64_participatedAccountsDeadline : Date := ⟨2011, 5, 31⟩

/-- Day 30 exists in every month that follows a quarter end, so the quarterly deadline is always a valid date. -/
theorem art64_quarterly_deadline_valid (y m : Nat) (d : Date) (h : art64_quarterlyDeadline y m = some d) :
    d.valid = true := by
  unfold art64_quarterlyDeadline isQuarterEnd at h
  by_cases h3 : m = 3
  · subst h3; simp [dayOfNextMonth, nextMonth] at h; subst h; simp [Date.valid, Date.daysInMonth]
  by_cases h6 : m = 6
  · subst h6; simp [dayOfNextMonth, nextMonth] at h; subst h; simp [Date.valid, Date.daysInMonth]
  by_cases h9 : m = 9
  · subst h9; simp [dayOfNextMonth, nextMonth] at h; subst h; simp [Date.valid, Date.daysInMonth]
  by_cases h12 : m = 12
  · subst h12; simp [dayOfNextMonth, nextMonth] at h; subst h; simp [Date.valid, Date.daysInMonth]
  simp [h3, h6, h9, h12] at h

/-! ## Art. 66 -/

/-- Source: Lei 2/2007 [decreto] art. 20 n.º 1 (vigor 2014-01-01). Maximum variable municipal participation in IRS: 5 %. -/
def lei2_2007_maxParticipation : Rate := 5000

/-- Source: DL 29-A/2011 [decreto] art. 66 (vigor 1900-01-01). Municipal IRS participation: the deliberated rate if
deliberated and communicated on time (Lei 2/2007 art. 20 n.º 3 equates late or missing communication to no
deliberation), else 5 %. -/
def art66_participation (deliberated : Option Rate) (communicatedOnTime : Bool) : Rate :=
  match deliberated, communicatedOnTime with
  | some r, true => r
  | _, _ => 5000

/-- The default equals the statutory maximum, so not deliberating never yields less than any lawful deliberation. -/
theorem art66_default_is_maximum (r : Rate) (hr : r ≤ lei2_2007_maxParticipation) (b : Bool) :
    art66_participation (some r) b ≤ art66_participation none b ∧
    art66_participation none b = lei2_2007_maxParticipation := by
  unfold lei2_2007_maxParticipation at hr
  cases b <;> simp [art66_participation, lei2_2007_maxParticipation] <;> omega

/-! ## Art. 81 -/

/-- Same day number `k` months after `t` (no end-of-month clamping needed for day 1). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let z := t.m - 1 + k
  ⟨t.y + z / 12, z % 12 + 1, t.d⟩

/-- Source: DL 29-A/2011 [decreto] art. 81 n.º 1 (vigor 1900-01-01). INAC's orgânica and statutes are revised within
six months of publication (2011-03-01). -/
def art81_revisionDeadline : Date := addMonths ⟨2011, 3, 1⟩ 6

/-- Source: DL 29-A/2011 [decreto] art. 81 n.º 2 (vigor 1900-01-01). Retired / reservist specialised aeronautical
staff contracted or appointed under INAC's organic law keep the pre-DL 137/2010 bond and pay until the revised
diplomas enter into force (without prejudice to Lei 55-A/2010 arts. 19 and 22, not modelled). -/
def art81_keepsPreviousRegime (retiredAeronauticalStaff contractedUnderOrganicLaw newDiplomasInForce : Bool) : Bool :=
  retiredAeronauticalStaff && contractedUnderOrganicLaw && !newDiplomasInForce

theorem art81_deadline_is_1_september_2011 : art81_revisionDeadline = ⟨2011, 9, 1⟩ := by
  decide

end Law.Acts.DL_29_A_2011.P014
