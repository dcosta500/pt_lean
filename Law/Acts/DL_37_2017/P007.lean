import Law.Common

/-!
# DL 37/2017 (recipientes sob pressão simples), batch 007

## Articles formalized
2 (scope: welded series vessels, materials, shapes, PS ≤ 30 bar, PS × V ≤ 10 000 bar.L, temperature range; exclusions),
7 (manufacturer duties split at PS × V = 50 bar.L, 10-year retention), 8 (authorised representative: non-delegable
duties, minimum content of the mandate, 10 years), 9 (importer duties split at 50 bar.L, 10-year retention),
12 (identification of economic operators, 10-year record), 18 (notifying authority: two-week objection window,
mandatory reaction to IPAC information), 23 (IPQ request to IPAC within five days), 27 (national risk procedure:
provisional measures, three months for objections), 37 (distribution of the coimas 60/10/20/10).

## Modelling choices and readings
* Units: pressure in millibar, capacity in millilitres, so PS × V is in 10⁻⁶ bar.L; temperatures in whole °C.
* 2 n.º 1 a) «pressão interior superior a 0,5 bar» is read as a condition on the maximum working pressure PS.
* 2 n.º 1 e): the upper temperature limit depends on the material (300 °C steel, 100 °C aluminium / alloy).
* 7 / 9: every in-scope vessel falls in exactly one branch (PS × V > 50 or ≤ 50 bar.L)
  (`art7_branches_partition`); both branches are inhabited inside the scope of art. 2 (`art2_both_branches_reachable`).
* 8 n.º 2 against n.º 3: every act that the mandate must cover is a delegable duty of art. 7
  (`art8_mandatory_acts_delegable`).
* Retention periods of «10 anos» are computed as the same calendar day ten years later (`plusYears`); a 29 February
  start is not adjusted (no rule in the text).
* 12 n.º 2: an intermediary holds two records; the later end date governs (`art12_intermediary_end`).
* 18 n.º 5: «nas duas semanas seguintes à notificação» is read as 14 calendar days counted from the day after the
  notification; activity may start from day 15 if no objection was raised.
* 23 n.º 3 and 27 n.º 12: the counting unit of «cinco dias» (calendar vs working days) is not stated here; the day
  count is a parameter-free offset in whatever unit the caller uses. «três meses» is computed as the same day three
  months later, clamped to the end of the month.
* 27 n.º 3: the «prazo razoável» is fixed by the authority; it is an input. Whether a measure is «adequada» is a `Bool`.
* 37: shares in milli-percent; they sum to 100 % (`art37_shares_total`). When ASAE itself raised the auto de notícia
  it receives 30 % (`art37_asae_self`).

## Notes (not findings)
* 9 n.º 2 d) ii) refers to the inscriptions of «n.º 1.2 do anexo iii», while 7 e) refers to «n.º 1 do anexo iii» for
  the same vessels (PS × V ≤ 50 bar.L). The annex was not read here; recorded as a drafting difference only.
* 9 n.º 2 i) «não está em conforme» is a typo with no effect.

## Findings
None.

## Left out
The technical content of annexes I-III, the conformity procedure (art. 14), the contents of the information of 27 n.ºs
10-11, and the competence rules of 18 n.ºs 1-4, 7 and 23 n.ºs 1-2 (electronic channel, fallback channel).
-/

namespace Law.Acts.DL_37_2017.P007

open Law

/-! ## Art. 2 — scope -/

inductive Material where
  | unalloyedSteel | unalloyedAluminium | nonAgeHardeningAlAlloy | other
  deriving DecidableEq, Repr

inductive Shape where
  /-- cylindrical part closed by dished (concave inward) or flat ends with the same axis -/
  | cylinderWithEnds
  /-- two dished ends with the same axis of revolution -/
  | twoDishedEnds
  | other
  deriving DecidableEq, Repr

structure Vessel where
  seriesMade : Bool
  welded : Bool
  /-- contains air or nitrogen -/
  airOrNitrogen : Bool
  /-- intended to be exposed to a flame -/
  flameExposed : Bool
  material : Material
  shape : Shape
  /-- maximum working pressure PS, millibar -/
  psMbar : Nat
  /-- capacity V, millilitres -/
  volMl : Nat
  /-- minimum working temperature, °C -/
  tMin : Int
  /-- maximum working temperature, °C -/
  tMax : Int
  /-- 2 n.º 2 a): nuclear use, failure could emit radioactivity -/
  nuclear : Bool
  /-- 2 n.º 2 b): for equipment or propulsion of ships or aircraft -/
  shipOrAircraft : Bool
  /-- 2 n.º 2 c) -/
  fireExtinguisher : Bool
  deriving Repr

/-- PS × V in units of 10⁻⁶ bar.L (mbar × mL). -/
def psv (v : Vessel) : Nat := v.psMbar * v.volMl

/-- One bar.L in the units of `psv`. -/
def barL : Nat := 1000 * 1000

/-- Source: DL 37/2017 [decreto] art. 2 n.º 1 e) (vigor 1900-01-01). Maximum working temperature by material:
300 °C for steel, 100 °C for aluminium or aluminium alloy. -/
def maxTemp : Material → Option Int
  | .unalloyedSteel => some 300
  | .unalloyedAluminium => some 100
  | .nonAgeHardeningAlAlloy => some 100
  | .other => none

/-- Source: DL 37/2017 [decreto] art. 2 n.º 1 (vigor 1900-01-01). The positive characteristics a) to e) of a
«recipiente sob pressão simples» made in series. -/
def characteristics (v : Vessel) : Bool :=
  v.seriesMade
  -- a)
  && v.welded && decide (v.psMbar > 500) && v.airOrNitrogen && !v.flameExposed
  -- b)
  && (v.material != .other)
  -- c)
  && (v.shape != .other)
  -- d)
  && decide (v.psMbar ≤ 30 * 1000) && decide (psv v ≤ 10000 * barL)
  -- e)
  && decide (v.tMin ≥ -50)
  && (match maxTemp v.material with
      | some t => decide (v.tMax ≤ t)
      | none => false)

/-- Source: DL 37/2017 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Exclusions: nuclear vessels, ship/aircraft
equipment or propulsion, fire extinguishers. -/
def excluded (v : Vessel) : Bool := v.nuclear || v.shipOrAircraft || v.fireExtinguisher

/-- Source: DL 37/2017 [decreto] art. 2 (vigor 1900-01-01). The decree-law applies. -/
def inScope (v : Vessel) : Bool := characteristics v && !excluded v

/-- An aluminium vessel at 150 °C is out of scope although a steel one would be in. -/
theorem art2_material_temperature (v : Vessel) (h : v.material = .unalloyedAluminium) (ht : v.tMax > 100) :
    inScope v = false := by
  simp [inScope, characteristics, maxTemp, h]
  intros; omega

/-- In scope implies PS × V ≤ 10 000 bar.L and PS ≤ 30 bar. -/
theorem art2_bounds (v : Vessel) (h : inScope v = true) :
    psv v ≤ 10000 * barL ∧ v.psMbar ≤ 30000 := by
  simp [inScope, characteristics] at h
  omega

/-! ## Art. 7 and 9 — the 50 bar.L split -/

/-- Source: DL 37/2017 [decreto] art. 7 a) (vigor 1900-01-01). The threshold of 50 bar.L separating vessels subject to
the essential safety requirements of annex I from those made according to good engineering practice («regras da
arte»); the same threshold is used in art. 9 n.º 2 a), d), g), k). -/
def highCategory (v : Vessel) : Bool := decide (psv v > 50 * barL)

/-- Manufacturer duties of art. 7, by alínea. -/
inductive MfrDuty where
  | a | b | c_docs | c_procedure | d | e | f | g | h | i | j | k | l | m | n | o
  deriving DecidableEq, Repr

/-- Source: DL 37/2017 [decreto] art. 7 (vigor 1900-01-01). Which manufacturer duties apply to a vessel: a), c), d)
only when PS × V > 50 bar.L; b), e) only when ≤ 50 bar.L; the rest always (h), l), m) are further conditioned on
risk/judgment, recorded separately). -/
def mfrDutyApplies (v : Vessel) : MfrDuty → Bool
  | .a | .c_docs | .c_procedure | .d => highCategory v
  | .b | .e => !highCategory v
  | _ => true

/-- Source: DL 37/2017 [decreto] art. 7 d) (vigor 1900-01-01). CE marking and EU declaration are due only for
the high category and only once conformity was demonstrated by the conformity procedure. -/
def mustAffixCE (v : Vessel) (conformityDemonstrated : Bool) : Bool := highCategory v && conformityDemonstrated

/-- Exactly one of the design duties a) / b) applies to every vessel. -/
theorem art7_branches_partition (v : Vessel) :
    (mfrDutyApplies v .a = true ∨ mfrDutyApplies v .b = true) ∧
    ¬ (mfrDutyApplies v .a = true ∧ mfrDutyApplies v .b = true) := by
  cases h : highCategory v <;> simp [mfrDutyApplies, h]

/-- Both branches occur inside the scope of art. 2. -/
theorem art2_both_branches_reachable :
    ∃ v w : Vessel, inScope v = true ∧ inScope w = true ∧ highCategory v = true ∧ highCategory w = false := by
  refine ⟨⟨true, true, true, false, .unalloyedSteel, .twoDishedEnds, 10000, 100000, -10, 50, false, false, false⟩,
          ⟨true, true, true, false, .unalloyedSteel, .twoDishedEnds, 10000, 1000, -10, 50, false, false, false⟩,
          ?_, ?_, ?_, ?_⟩ <;> decide

/-- `t + k` years, same month and day. -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DL 37/2017 [decreto] art. 7 f) (vigor 1900-01-01). The manufacturer keeps the technical documentation
and EU declaration for 10 years from placing on the market: still due on `today`? -/
def mfrMustRetain (placedOnMarket today : Date) : Bool := decide (today < plusYears placedOnMarket 10)

/-! ## Art. 8 — authorised representative -/

/-- Source: DL 37/2017 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Duties a), b) and the first part of c) (gathering
the technical documentation) of art. 7 cannot be entrusted to a mandatário. -/
def delegable : MfrDuty → Bool
  | .a | .b | .c_docs => false
  | _ => true

/-- Source: DL 37/2017 [decreto] art. 8 n.º 3 (vigor 1900-01-01). The acts the mandate must at least cover:
a) keep the declaration and documentation available for 10 years (art. 7 f)), b) provide information on reasoned
request (art. 7 n)), c) cooperate on risk elimination (art. 7 o)). -/
def mandatoryMandateActs : List MfrDuty := [.f, .n, .o]

/-- Source: DL 37/2017 [decreto] art. 8 n.º 1 (vigor 1900-01-01). A mandate is valid if written, does not include a
non-delegable duty, and covers the mandatory acts of n.º 3. -/
def validMandate (written : Bool) (duties : List MfrDuty) : Bool :=
  written && duties.all delegable && mandatoryMandateActs.all (· ∈ duties)

/-- n.º 2 and n.º 3 are compatible: the minimum mandate contains only delegable duties. -/
theorem art8_mandatory_acts_delegable : mandatoryMandateActs.all delegable = true := by decide

theorem art8_minimum_mandate_valid : validMandate true mandatoryMandateActs = true := by decide

/-- The conformity procedure (second part of 7 c)) may be delegated, the documentation (first part) may not. -/
theorem art8_c_split : delegable .c_procedure = true ∧ delegable .c_docs = false := by decide

/-- Source: DL 37/2017 [decreto] art. 8 n.º 3 a) (vigor 1900-01-01). Same 10-year period as art. 7 f). -/
def repMustRetain (placedOnMarket today : Date) : Bool := decide (today < plusYears placedOnMarket 10)

theorem art8_retention_matches_art7 (p t : Date) : repMustRetain p t = mfrMustRetain p t := rfl

/-! ## Art. 9 — importers -/

structure ImporterCheck where
  /-- a) i) / ii): conformity procedure and technical documentation done by manufacturer -/
  procedureAndDocs : Bool
  /-- a) iii): CE marking and inscriptions, accompanying documents -/
  ceAndInscriptions : Bool
  /-- d) i): designed and made per «regras da arte» -/
  goodPractice : Bool
  /-- d) ii): inscriptions of annex III n.º 1.2 -/
  lowInscriptions : Bool
  /-- a) iv) / d) iii): manufacturer complied with art. 7 i) and j) -/
  identification : Bool
  /-- b): importer considers or has reason to believe the vessel is non-conforming -/
  suspectsNonConformity : Bool
  /-- n.º 1: the vessel conforms -/
  conforms : Bool

/-- Source: DL 37/2017 [decreto] art. 9 n.º 1 and n.º 2 a), b), d) (vigor 1900-01-01). May the importer place this
vessel on the market? -/
def importerMayPlace (v : Vessel) (c : ImporterCheck) : Bool :=
  c.conforms && !c.suspectsNonConformity && c.identification &&
  (if highCategory v then c.procedureAndDocs && c.ceAndInscriptions
   else c.goodPractice && c.lowInscriptions)

/-- Source: DL 37/2017 [decreto] art. 9 n.º 2 g), k) (vigor 1900-01-01). Storage/transport duty and 10-year
retention of declaration and documentation apply only above 50 bar.L. -/
def importerMustRetain (v : Vessel) (placedOnMarket today : Date) : Bool :=
  highCategory v && decide (today < plusYears placedOnMarket 10)

/-- Source: DL 37/2017 [decreto] art. 9 n.º 2 c), j) (vigor 1900-01-01). Immediate information of manufacturer and
authority when the vessel presents a risk. -/
def importerMustInform (presentsRisk : Bool) : Bool := presentsRisk

/-- A suspected non-conformity blocks placing even when all checks pass. -/
theorem art9_suspicion_blocks (v : Vessel) (c : ImporterCheck) (h : c.suspectsNonConformity = true) :
    importerMayPlace v c = false := by
  simp [importerMayPlace, h]

/-! ## Art. 12 — identification of economic operators -/

/-- Source: DL 37/2017 [decreto] art. 12 n.º 2 (vigor 1900-01-01). End of the duty to keep the record: 10 years from
receipt (a)) and 10 years from supply (b)); an operator who did both keeps until the later end. -/
def recordUntil (received supplied : Option Date) : Option Date :=
  match received, supplied with
  | some r, some s => some (if plusYears r 10 ≤ plusYears s 10 then plusYears s 10 else plusYears r 10)
  | some r, none => some (plusYears r 10)
  | none, some s => some (plusYears s 10)
  | none, none => none

/-- An intermediary that supplied after it received keeps the record 10 years from the supply. -/
theorem art12_intermediary_end (r s : Date) (h : r ≤ s) : recordUntil (some r) (some s) = some (plusYears s 10) := by
  have : plusYears r 10 ≤ plusYears s 10 := by
    show (plusYears r 10).key ≤ (plusYears s 10).key
    have h' : r.y * 10000 + r.m * 100 + r.d ≤ s.y * 10000 + s.m * 100 + s.d := h
    simp only [plusYears, Date.key]; omega
  simp [recordUntil, this]

/-! ## Art. 18 — notifying authority -/

/-- Source: DL 37/2017 [decreto] art. 18 n.º 5 (vigor 1900-01-01). A notified body may start its activities only if no
objection was raised in the two weeks following the notification; `daysSince` counts days after the notification. -/
def bodyMayStart (daysSince : Nat) (objectionRaised : Bool) : Bool := decide (daysSince > 14) && !objectionRaised

inductive NotifAction where | restrict | suspend | withdraw
  deriving DecidableEq, Repr

/-- Source: DL 37/2017 [decreto] art. 18 n.º 6 (vigor 1900-01-01). When informed by IPAC that a body no longer meets
art. 20 or does not fulfil its obligations, IPQ must restrict, suspend or withdraw (which one is «consoante o caso»,
a judgment input) and inform the Commission and other Member States immediately. -/
def ipqAction (informedByIpac : Bool) (chosen : NotifAction) : Option NotifAction :=
  if informedByIpac then some chosen else none

theorem art18_no_start_inside_window (d : Nat) (h : d ≤ 14) (o : Bool) : bodyMayStart d o = false := by
  simp [bodyMayStart]; omega

/-! ## Art. 23 — request to IPAC -/

/-- Source: DL 37/2017 [decreto] art. 23 n.º 3 (vigor 1900-01-01). IPQ asks IPAC for the accreditation certificate
within five days after the submission of the form (day count in the caller's unit). -/
def ipqRequestDeadline (submissionDay : Nat) : Nat := submissionDay + 5

def ipqRequestTimely (submissionDay requestDay : Nat) : Bool :=
  decide (submissionDay ≤ requestDay ∧ requestDay ≤ ipqRequestDeadline submissionDay)

/-! ## Art. 27 — vessels presenting a risk at national level -/

/-- `t` plus `k` months, day clamped to the end of the target month. -/
def plusMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 37/2017 [decreto] art. 27 n.º 3 and n.º 8 (vigor 1900-01-01). The authority must take provisional
measures when it found non-conformity and the operator did not take adequate corrective measures within the
reasonable period it fixed (`deadline`). -/
def mustTakeProvisional (nonConforming correctiveAdequate : Bool) (deadline today : Date) : Bool :=
  nonConforming && !correctiveAdequate && decide (deadline < today)

/-- Source: DL 37/2017 [decreto] art. 27 n.º 12 (vigor 1900-01-01). A provisional measure is deemed justified if no
Member State or the Commission objected within three months of receipt of the information of n.º 9. -/
def deemedJustified (received today : Date) (objection : Bool) : Bool :=
  !objection && decide (plusMonths received 3 < today)

example : plusMonths ⟨2017, 11, 30⟩ 3 = ⟨2018, 2, 28⟩ := by decide

/-- Source: DL 37/2017 [decreto] art. 27 n.º 6 (vigor 1900-01-01). Communication to the Commission and other Member
States when the non-conformity is not limited to national territory. -/
def mustCommunicateEU (notOnlyNational : Bool) : Bool := notOnlyNational

/-! ## Art. 37 — distribution of coimas -/

inductive Beneficiary where | estado | autuante | asae | ipq
  deriving DecidableEq, Repr

/-- Source: DL 37/2017 [decreto] art. 37 (vigor 1900-01-01). Shares of the coima proceeds, milli-percent:
60 % State, 10 % entity raising the auto de notícia, 20 % ASAE, 10 % IPQ. -/
def share : Beneficiary → Rate
  | .estado => 60000
  | .autuante => 10000
  | .asae => 20000
  | .ipq => 10000

theorem art37_shares_total : share .estado + share .autuante + share .asae + share .ipq = 100000 := by decide

/-- The four amounts (in 10⁻⁵ cent) add up to the whole coima for every amount. -/
theorem art37_amounts_total (x : Cents) :
    scaled x (share .estado) + scaled x (share .autuante) + scaled x (share .asae) + scaled x (share .ipq)
      = x * 100000 := by
  simp only [scaled, share]; omega

/-- If ASAE raised the auto de notícia it receives 30 % in total. -/
theorem art37_asae_self : share .autuante + share .asae = 30000 := by decide

end Law.Acts.DL_37_2017.P007
