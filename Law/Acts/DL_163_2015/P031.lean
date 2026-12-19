import Law.Common

/-!
# DL 163/2015 (execução de regulamentos europeus de navegação aérea), articles 10 and 13

## Articles formalized
* 10 (Regulamento (CE) n.º 262/2009, Modo S interrogator codes): classification of every listed conduct as
  muito grave (n.º 1 a)-c)), grave (n.º 2 a)-r)) or leve (n.º 3 a)-c)) for the regime of DL 10/2004; the party
  that commits each conduct; the six-monthly reporting trigger of n.º 3 a).
* 13 (Regulamento (UE) n.º 255/2010, ATFM): classification of every listed conduct (n.º 1 a)-f), with b) split
  into its four duties i)-iv); n.º 2 a)-u); n.º 3 a)-j)); the party that commits each conduct; the decidable
  triggers: n.º 1 b) (slot in the clearance, slot respected, EOBT tolerance, rejected/suspended plans), n.º 2 c)
  (derogation indicator without ANAC derogation), n.º 2 k) (slot compliance ≤ 80 % over a year), n.º 2 m)
  (derogations > 0,6 % of annual departures), n.º 2 p) (retention of ATFM data for less than two years); and the
  split of the duties of art. 5 of Reg. 255/2010 between n.º 2 d) (alíneas a, c, d, e, f, h: grave) and
  n.º 3 b) (alíneas b, g, i: leve).

## Modelling choices and readings
* Whether a duty under the EU regulation was breached (adequate monitoring, adequate training, "devidamente",
  "atempadamente", ...) is a `Bool` input: the EU regulations are not in the DB and are not formalized.
* Conducts are named after their alínea; the classification is a total function, so each listed conduct has
  exactly one gravity.
* 13 n.º 2 k): the compliance rate is `compliant / total` departures over the year; "igual ou inferior a 80 %"
  is `100 · compliant ≤ 80 · total`. A year with no slot-subject departures (`total = 0`) is read as not
  triggering the duty (no rate exists).
* 13 n.º 2 m): "superiores a 0,6 %" is strict: `1000 · derogations > 6 · departures`.
* 13 n.º 2 p): retention is measured from the date the data were recorded; "período inferior a dois anos" means
  the data were destroyed before the same calendar day two years later.
* 10 n.º 3 a): "pelo menos, de seis em seis meses" — the offence is committed when, with changes pending, six
  calendar months pass from the last information to ANAC without a new one (`addMonths`, day of month kept, no
  end-of-month normalisation: the text says nothing about it).
* 13 n.º 1 b) iii): a flight respects its EOBT when the actual off-block time differs from it by at most the
  established tolerance (minutes, a parameter: "tolerância horária estabelecida").
* Amounts of the coimas (DL 10/2004) are not read here and are left out.

## Notes (not findings)
* 10 n.º 2 i) (communication to ANAC, n.º 3 of art. 7) and n.º 3 c) (making the same information available to
  other operators, «segunda parte do n.º 3») split one paragraph between grave and leve; 2 i) cites n.º 3 as a
  whole, read as its first part.
* 10 n.º 1 c) (elaborate and maintain Modo S manuals: muito grave) vs n.º 2 q) (keep them accessible and updated:
  grave), and 13 n.º 1 f) vs n.º 2 t): the same graded pattern, deliberate.
* 10 n.º 2 k) and 13 n.º 3 a) name no offender; read as whoever the cited EU provision binds (`Party.unspecified`).
* 13 n.º 1 f) and n.º 2 r)-u) cover the parties of alíneas a)-e), g), h) of art. 1 n.º 3 of Reg. 255/2010, leaving
  out alínea f); the content of that alínea is not in the DB, so nothing is claimed about it.
* 13 n.º 2 c) refers to «n.º 2 do artigo anterior»; art. 12 n.º 2 (read) concerns publication of the ANAC
  derogation procedures, while the derogation competence is in art. 12 n.º 1. The reference does not change the
  rule of 2 c) (indicator inserted without a derogation granted by ANAC), so it is a note.

## Findings
None.
-/

namespace Law.Acts.DL_163_2015.P031

open Law

/-- Gravity classes of the contraordenações aeronáuticas civis (regime of DL 10/2004). -/
inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Parties to which the conducts are attributed. -/
inductive Party
  | modeSOperator | atsProvider | ansp | componentManufacturer | notifiedBody
  | localAtfmUnit | departureAtsUnit | atsUnits | atsReportingOffice | aircraftOperator
  | airportOperator | slotCoordinator | atfmParties | unspecified
  deriving DecidableEq, Repr

/-- Add `k` months to a date, keeping the day of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let z := t.m - 1 + k
  ⟨t.y + z / 12, z % 12 + 1, t.d⟩

/-- Add `k` years to a date. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Article 10 — Modo S interrogator codes (Reg. (CE) 262/2009) -/

/-- The conducts of art. 10, named `n<number><alínea>`. -/
inductive ModeS
  | n1a | n1b | n1c
  | n2a | n2b | n2c | n2d | n2e | n2f | n2g | n2h | n2i | n2j | n2k | n2l | n2m | n2n | n2o | n2p | n2q | n2r
  | n3a | n3b | n3c
  deriving DecidableEq, Repr

/-- Source: DL 163/2015 [corpo] art. 10 n.ºs 1-3 (vigor 1900-01-01). Gravity of each Modo S conduct: n.º 1 muito grave, n.º 2 grave, n.º 3 leve. -/
def ModeS.gravity : ModeS → Gravity
  | .n1a | .n1b | .n1c => .muitoGrave
  | .n3a | .n3b | .n3c => .leve
  | _ => .grave

/-- Source: DL 163/2015 [corpo] art. 10 n.ºs 1-3 (vigor 1900-01-01). Who commits each Modo S conduct. -/
def ModeS.party : ModeS → Party
  | .n2d | .n3b => .atsProvider
  | .n2k => .unspecified
  | .n2l => .componentManufacturer
  | .n2m | .n2n => .ansp
  | .n2o => .notifiedBody
  | _ => .modeSOperator

def ModeS.all : List ModeS :=
  [.n1a, .n1b, .n1c, .n2a, .n2b, .n2c, .n2d, .n2e, .n2f, .n2g, .n2h, .n2i, .n2j, .n2k, .n2l, .n2m, .n2n, .n2o,
   .n2p, .n2q, .n2r, .n3a, .n3b, .n3c]

/-- 3 muito graves, 18 graves, 3 leves. -/
theorem modeS_counts :
    (ModeS.all.filter (·.gravity == .muitoGrave)).length = 3 ∧
    (ModeS.all.filter (·.gravity == .grave)).length = 18 ∧
    (ModeS.all.filter (·.gravity == .leve)).length = 3 := by decide

/-- Every muito grave and every leve Modo S conduct is attributed to the Modo S operator or the ATS provider:
the conducts of other parties (manufacturers, ANSPs, notified bodies) are all grave. -/
theorem modeS_other_parties_grave (c : ModeS)
    (h : c.party ≠ .modeSOperator ∧ c.party ≠ .atsProvider ∧ c.party ≠ .unspecified) :
    c.gravity = .grave := by
  cases c <;> simp_all [ModeS.party, ModeS.gravity]

/-- Source: DL 163/2015 [corpo] art. 10 n.º 1 a) (vigor 1900-01-01). Muito grave: operating an eligible interrogator with an eligible code without an ANAC code allocation. -/
def n1aCommitted (operatesEligible usesEligibleCode hasAllocation : Bool) : Bool :=
  operatesEligible && usesEligibleCode && !hasAllocation

/-- Source: DL 163/2015 [corpo] art. 10 n.º 3 a) (vigor 1900-01-01). Leve: changes to the installation plan or operational status pending and six months passed since the last information to ANAC. -/
def n3aCommitted (changesPending : Bool) (lastInfo today : Date) : Bool :=
  changesPending && decide (addMonths lastInfo 6 < today)

/-- On the six-month anniversary itself the operator is still in time; the day after it is not. -/
example : n3aCommitted true ⟨2025, 1, 15⟩ ⟨2025, 7, 15⟩ = false ∧
    n3aCommitted true ⟨2025, 1, 15⟩ ⟨2025, 7, 16⟩ = true := by decide

/-! ## Article 13 — ATFM (Reg. (UE) 255/2010) -/

/-- The conducts of art. 13, named `n<number><alínea>`; n.º 1 b) split into its duties i)-iv). -/
inductive Atfm
  | n1a | n1b_i | n1b_ii | n1b_iii | n1b_iv | n1c | n1d | n1e | n1f
  | n2a | n2b | n2c | n2d | n2e | n2f | n2g | n2h | n2i | n2j | n2k | n2l | n2m | n2n | n2o | n2p | n2q | n2r
  | n2s | n2t | n2u
  | n3a | n3b | n3c | n3d | n3e | n3f | n3g | n3h | n3i | n3j
  deriving DecidableEq, Repr

/-- Source: DL 163/2015 [corpo] art. 13 n.ºs 1-3 (vigor 1900-01-01). Gravity of each ATFM conduct: n.º 1 muito grave, n.º 2 grave, n.º 3 leve. -/
def Atfm.gravity : Atfm → Gravity
  | .n1a | .n1b_i | .n1b_ii | .n1b_iii | .n1b_iv | .n1c | .n1d | .n1e | .n1f => .muitoGrave
  | .n3a | .n3b | .n3c | .n3d | .n3e | .n3f | .n3g | .n3h | .n3i | .n3j => .leve
  | _ => .grave

/-- Source: DL 163/2015 [corpo] art. 13 n.ºs 1-3 (vigor 1900-01-01). Who commits each ATFM conduct (2 j: ATS units and airport operators; 3 i: coordinators or coordinated-airport operators, both listed by their first party). -/
def Atfm.party : Atfm → Party
  | .n1a | .n1c | .n1d | .n1e | .n2d | .n2i | .n2m | .n2o | .n2p | .n2q | .n3b | .n3h | .n3j => .localAtfmUnit
  | .n1b_i | .n1b_ii | .n1b_iii | .n1b_iv => .departureAtsUnit
  | .n1f | .n2a | .n2b | .n2r | .n2s | .n2t | .n2u => .atfmParties
  | .n2c | .n2g | .n2h | .n2n | .n3f => .aircraftOperator
  | .n2e | .n2f | .n2j | .n2k | .n2l | .n3c | .n3e => .atsUnits
  | .n3d => .atsReportingOffice
  | .n3g => .airportOperator
  | .n3i => .slotCoordinator
  | .n3a => .unspecified

def Atfm.all : List Atfm :=
  [.n1a, .n1b_i, .n1b_ii, .n1b_iii, .n1b_iv, .n1c, .n1d, .n1e, .n1f,
   .n2a, .n2b, .n2c, .n2d, .n2e, .n2f, .n2g, .n2h, .n2i, .n2j, .n2k, .n2l, .n2m, .n2n, .n2o, .n2p, .n2q, .n2r,
   .n2s, .n2t, .n2u,
   .n3a, .n3b, .n3c, .n3d, .n3e, .n3f, .n3g, .n3h, .n3i, .n3j]

theorem atfm_counts :
    (Atfm.all.filter (·.gravity == .muitoGrave)).length = 9 ∧
    (Atfm.all.filter (·.gravity == .grave)).length = 21 ∧
    (Atfm.all.filter (·.gravity == .leve)).length = 10 := by decide

/-- Every muito grave ATFM conduct falls on the local ATFM unit, the departure ATS unit or the ATFM parties:
aircraft operators commit at most grave ATFM offences under art. 13. -/
theorem atfm_aircraftOperator_not_muitoGrave (c : Atfm) (h : c.party = .aircraftOperator) :
    c.gravity ≠ .muitoGrave := by
  cases c <;> simp_all [Atfm.party, Atfm.gravity]

/-! ### n.º 2 d) / n.º 3 b): the duties of art. 5 of Reg. 255/2010 -/

/-- The alíneas a)-i) of art. 5 of Reg. 255/2010 cited by art. 13. -/
inductive Art5Duty | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: DL 163/2015 [corpo] art. 13 n.º 2 d) (vigor 1900-01-01). Breach of art. 5 a), c), d), e), f), h) of Reg. 255/2010 by the local ATFM unit: grave. -/
def art5Grave : Art5Duty → Bool
  | .a | .c | .d | .e | .f | .h => true
  | _ => false

/-- Source: DL 163/2015 [corpo] art. 13 n.º 3 b) (vigor 1900-01-01). Breach of art. 5 b), g), i) of Reg. 255/2010 by the local ATFM unit: leve. -/
def art5Leve : Art5Duty → Bool
  | .b | .g | .i => true
  | _ => false

/-- The two lists partition the alíneas a)-i): every duty is classified, none twice. -/
theorem art5_partition (x : Art5Duty) : art5Grave x = !art5Leve x := by
  cases x <;> rfl

/-! ### n.º 1 b): duties of the departure ATS unit -/

structure DepartingFlight where
  subjectToSlot : Bool
  slotInClearance : Bool
  respectsSlot : Bool
  /-- estimated off-block time, minutes -/
  eobt : Int
  /-- actual off-block time, minutes -/
  aobt : Int
  planRejectedOrSuspended : Bool
  takeoffClearanceGiven : Bool

/-- Source: DL 163/2015 [corpo] art. 13 n.º 1 b) iii) (vigor 1900-01-01). EOBT respected within the established tolerance (minutes). -/
def respectsEobt (tol : Nat) (f : DepartingFlight) : Bool :=
  decide (f.aobt - f.eobt ≤ tol ∧ f.eobt - f.aobt ≤ tol)

/-- Source: DL 163/2015 [corpo] art. 13 n.º 1 b) (vigor 1900-01-01). Which of the duties i)-iv) of the departure ATS unit is breached for a flight; any is a muito grave offence. -/
def n1bBreaches (tol : Nat) (f : DepartingFlight) : List Atfm :=
  (if f.subjectToSlot && !f.slotInClearance then [.n1b_i] else []) ++
  (if f.subjectToSlot && !f.respectsSlot && f.takeoffClearanceGiven then [.n1b_ii] else []) ++
  (if !respectsEobt tol f && f.takeoffClearanceGiven then [.n1b_iii] else []) ++
  (if f.planRejectedOrSuspended && f.takeoffClearanceGiven then [.n1b_iv] else [])

/-- A larger tolerance never creates a iii) breach. -/
theorem respectsEobt_mono {t1 t2 : Nat} (h : t1 ≤ t2) (f : DepartingFlight) :
    respectsEobt t1 f = true → respectsEobt t2 f = true := by
  simp only [respectsEobt, decide_eq_true_eq]; omega

/-- Without a take-off clearance only duty i) can be breached. -/
theorem n1b_no_clearance (tol : Nat) (f : DepartingFlight) (h : f.takeoffClearanceGiven = false) :
    n1bBreaches tol f ⊆ [.n1b_i] := by
  simp [n1bBreaches, h]
  split <;> simp

/-! ### n.º 2 c), k), m), p) -/

/-- Source: DL 163/2015 [corpo] art. 13 n.º 2 c) (vigor 1900-01-01). Grave: the operator inserts a derogation indicator in the flight plan without a derogation granted by ANAC. -/
def n2cCommitted (indicatorInserted derogationGrantedByAnac : Bool) : Bool :=
  indicatorInserted && !derogationGrantedByAnac

/-- Source: DL 163/2015 [corpo] art. 13 n.º 2 k) (vigor 1900-01-01). The ATS units' duty to report arises when slot compliance at the departure aerodrome over a year is ≤ 80 %. -/
def n2kDutyArises (compliant total : Nat) : Bool :=
  decide (0 < total ∧ 100 * compliant ≤ 80 * total)

/-- Source: DL 163/2015 [corpo] art. 13 n.º 2 k) (vigor 1900-01-01). Grave: duty arisen and the information not provided. -/
def n2kCommitted (compliant total : Nat) (reported : Bool) : Bool :=
  n2kDutyArises compliant total && !reported

/-- Exactly 80 % triggers the duty; 80,1 % does not. -/
example : n2kDutyArises 800 1000 = true ∧ n2kDutyArises 801 1000 = false := by decide

/-- More compliant departures (same total) never create the duty. -/
theorem n2k_antitone {c1 c2 t : Nat} (h : c1 ≤ c2) :
    n2kDutyArises c2 t = true → n2kDutyArises c1 t = true := by
  simp only [n2kDutyArises, decide_eq_true_eq]; omega

/-- Source: DL 163/2015 [corpo] art. 13 n.º 2 m) (vigor 1900-01-01). Notification to ANAC required when derogations granted exceed 0,6 % of annual departures. -/
def n2mDutyArises (derogations departures : Nat) : Bool :=
  decide (6 * departures < 1000 * derogations)

/-- Source: DL 163/2015 [corpo] art. 13 n.º 2 m) (vigor 1900-01-01). Grave: the threshold exceeded and ANAC not notified by the local ATFM unit. -/
def n2mCommitted (derogations departures : Nat) (notified : Bool) : Bool :=
  n2mDutyArises derogations departures && !notified

/-- Exactly 0,6 % does not require notification; one derogation more does. -/
example : n2mDutyArises 600 100000 = false ∧ n2mDutyArises 601 100000 = true := by decide

/-- Source: DL 163/2015 [corpo] art. 13 n.º 2 p) (vigor 1900-01-01). Grave: ATFM data recorded on `recorded` destroyed before two years have passed. -/
def n2pCommitted (recorded destroyed : Date) : Bool :=
  decide (destroyed < addYears recorded 2)

/-- Keeping the data longer never makes p) committed. -/
theorem n2p_mono (r d1 d2 : Date) (h : d1 ≤ d2) :
    n2pCommitted r d2 = true → n2pCommitted r d1 = true := by
  simp only [n2pCommitted, decide_eq_true_eq]
  intro h2
  show d1.key < (addYears r 2).key
  have : d1.key ≤ d2.key := h
  have : d2.key < (addYears r 2).key := h2
  omega

end Law.Acts.DL_163_2015.P031
