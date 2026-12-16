import Law.Common

/-!
# DL 276/2003 — Railway public domain (servitudes, non-building zones, offences), batch 007

## Articles formalized ([corpo])
4 (modes of constituting a railway servitude; 10-year usucapião; demolition right on definitive closure),
13 (delimitation by majority of three experts), 15 (non aedificandi distances: 10 m / height + 10 m, 5 m /
depth + 5 m, 1,5 × embankment height, ministerial alteration, 25 m floor on high-speed lines),
16 (activity prohibitions, industrial activity within 40 m), 17 (duty to allow occupation, effective only after
≥ 30 days' notice with details; compensation), 23 (precarious authorisations, 30-day removal period that may be
shortened with reasons, execution at the user's cost, invoice as executive title), 34 (coima frames, two tiers,
singular/collective person, negligence punishable), 36 (40 % INTF / 60 % State split).

## Modelling choices and readings
* Lengths in centimetres (`Nat`). Money in cents, shares exact via `Law.scaled` (no rounding stated).
* Art. 15 n.º 1 a) / n.º 2: a work is lawful iff its distance is at least `constructionMinDistance`;
  "a distância inferior a 10 m" is prohibited, so exactly 10 m is allowed.
* Art. 15 n.º 3: the main reading is cumulative (base 5 m, plus 1,5 × embankment height when on an embankment,
  plus depth + 5 m when depth > 5 m, the strictest applies). The alternative reading — on an embankment the
  1,5 × height replaces the 5 m of n.º 1 b) — is also encoded; `excav_cumulative_stricter` and
  `excav_readings_differ` give the relation (they part only for embankments lower than 10/3 m).
* Art. 15 n.º 4-5: the ministerial order is an input (`Limits`); it takes effect only when the procedural
  conditions hold (occasion, INTF opinion, request by manager/operator, safety ground) and, on high-speed lines
  (≥ 220 km/h), only if it keeps both a) and b) limits ≥ 25 m. Without a valid order the statutory limits apply.
* Art. 16 n.º 2 ("com as devidas adaptações" of art. 15 n.º 2-5) is modelled only as a configurable industrial
  limit (default 40 m); a)-c) turn on judgment ("possam prejudicar", "possa provocar perturbações") and are Bool
  inputs.
* Art. 17 n.º 2 "antecedência mínima de 30 dias": days of notice is an input (count not specified).
  Art. 34 n.º 1 b) punishes refusal "nos casos e nos termos previstos no artigo 17.º", so refusal is an offence
  only when the art. 17 duty is effective (`refusal_without_notice_not_offence`).
* Art. 23 n.º 3-4: calendar days assumed (the text does not say); a reduced period counts only if reasoned.
* Art. 4 n.º 2 c): "anos" counted as calendar anniversaries of the completion of the railway work.

## Notes (not findings)
* Art. 15 has two built-in cliffs: a 10 m high building needs 10 m, one 1 cm higher needs 20,01 m
  (`construction_cliff`); likewise excavation at depth 5 m vs 5,01 m (`excavation_cliff`). Intended by the text.
* Art. 15 n.º 4 lets the order alter the limits on conventional lines with no floor (`conventional_order_no_floor`),
  while n.º 5 imposes a 25 m floor only on high-speed lines. Discretionary and safety-grounded; noted only.
* Art. 13 n.º 1 calls the party-appointed experts "árbitros" after naming them "peritos" (drafting slip).
* Art. 34: the two tiers overlap (a singular person's light maximum 3 000 € exceeds the serious minimum 500 €),
  and the same construction can fall under n.º 1 a) and n.º 2 a). Ordinary for coima frames.
* Art. 34 n.º 3 (negligence punishable) gives no specific reduction; the general regime is not modelled here.

## Findings
None.

## Left out
Art. 4 n.º 1 (legal nature), art. 13 n.º 2 (judicial recourse preserved), art. 23 n.º 1-2 (precariousness, fee
amount not set), art. 34 n.º 4 (how INTF learns of offences), the expropriation-code valuation in art. 4 n.º 2 a)
and art. 17 n.º 3 (taken as an external amount).
-/

namespace Law.Acts.DL_276_2003.P007

open Law

/-! ## Art. 4 — railway servitudes -/

/-- Same day and month, `k` years later (no normalisation of 29 February). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Ways of constituting a railway servitude. -/
inductive ServitudeMode where
  /-- Ministerial order; requires prior hearing of the owner. -/
  | despacho (ownerHeard : Bool)
  /-- Agreement REFER–owner; must be in a public deed. -/
  | acordo (publicDeed : Bool)
  /-- Usucapião, counted from the completion of the railway work. -/
  | usucapiao (workCompleted : Date)
  deriving Repr

/-- Source: DL 276/2003 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Whether a servitude is constituted on `today` under each mode (despacho after hearing, public-deed agreement, 10 years after the work). -/
def servitudeConstituted (mode : ServitudeMode) (today : Date) : Bool :=
  match mode with
  | .despacho heard => heard
  | .acordo deed => deed
  | .usucapiao done => decide (addYears done 10 ≤ today)

/-- Source: DL 276/2003 [corpo] art. 4 n.º 2 a) (vigor 1900-01-01). Compensation (expropriation-law valuation) is owed only for a servitude imposed by ministerial order. -/
def servitudeCompensationDue (mode : ServitudeMode) : Bool :=
  match mode with
  | .despacho _ => true
  | _ => false

/-- Source: DL 276/2003 [corpo] art. 4 n.º 3 (vigor 1900-01-01). The burdened owner may demand demolition once a line of art. 1 n.º 1 a)-c) is definitively closed. -/
def demolitionRight (definitiveClosure lineOfArt1abc : Bool) : Bool :=
  definitiveClosure && lineOfArt1abc

/-- Usucapião, once acquired, stays acquired at every later date. -/
theorem usucapiao_monotone (done t t' : Date) (h : t ≤ t')
    (hc : servitudeConstituted (.usucapiao done) t = true) :
    servitudeConstituted (.usucapiao done) t' = true := by
  simp only [servitudeConstituted, decide_eq_true_eq] at *
  show (addYears done 10).key ≤ t'.key
  have h1 : (addYears done 10).key ≤ t.key := hc
  have h2 : t.key ≤ t'.key := h
  omega

/-- No usucapião in the 9th year after the work. -/
theorem usucapiao_not_before_10y (done : Date) :
    servitudeConstituted (.usucapiao done) (addYears done 9) = false := by
  simp only [servitudeConstituted, addYears, decide_eq_false_iff_not]
  show ¬ ((done.y + 10) * 10000 + done.m * 100 + done.d ≤ (done.y + 9) * 10000 + done.m * 100 + done.d)
  omega

/-! ## Art. 13 — delimitation by three experts -/

/-- Source: DL 276/2003 [corpo] art. 13 n.º 1 (vigor 1900-01-01). A proposed boundary is adopted iff at least two of the three experts (owner's, REFER's, jointly chosen) vote for it. -/
def delimitationAdopted (ownerExpert referExpert thirdExpert : Bool) : Bool :=
  (if ownerExpert then 1 else 0) + (if referExpert then 1 else 0) + (if thirdExpert then 1 else 0) ≥ 2

/-- Source: DL 276/2003 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The record (auto) must be signed by the manager's representative, the neighbouring owner (or representatives) and the experts. -/
def delimitationRecordValid (signedByManager signedByOwner signedByExperts : Bool) : Bool :=
  signedByManager && signedByOwner && signedByExperts

/-- On a yes/no question the three-expert panel never deadlocks: exactly one of a proposal and its rejection
gets a majority. -/
theorem delimitation_no_deadlock (a b c : Bool) :
    delimitationAdopted a b c = !delimitationAdopted (!a) (!b) (!c) := by
  cases a <;> cases b <;> cases c <;> decide

/-! ## Art. 15 — non aedificandi zones -/

/-- Distances of art. 15, in centimetres. -/
structure Limits where
  /-- n.º 1 a): constructions, embankments, deposits, trees. -/
  constr : Nat
  /-- n.º 2: height above which height is added. -/
  heightTrigger : Nat
  /-- n.º 1 b): excavations. -/
  excav : Nat
  /-- n.º 3: depth above which depth is added. -/
  depthTrigger : Nat
  deriving Repr, DecidableEq

/-- Source: DL 276/2003 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Statutory limits: 10 m for constructions (n.º 1 a), n.º 2 trigger 10 m), 5 m for excavations (n.º 1 b), n.º 3 trigger 5 m). -/
def statutoryLimits : Limits := ⟨1000, 1000, 500, 500⟩

/-- Source: DL 276/2003 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Minimum distance for a construction/embankment/deposit/tree of (real or potential) height `h`: the limit of a), or height + that limit when the height exceeds 10 m. -/
def constructionMinDistance (L : Limits) (h : Nat) : Nat :=
  if h > L.heightTrigger then h + L.constr else L.constr

/-- Source: DL 276/2003 [corpo] art. 15 n.º 1 a) (vigor 1900-01-01). A construction at distance `d` is allowed iff not closer than the minimum distance. -/
def constructionAllowed (L : Limits) (h d : Nat) : Bool :=
  decide (d ≥ constructionMinDistance L h)

/-- Source: DL 276/2003 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Excavation, cumulative reading: at least the b) limit, at least 1,5 × embankment height when the line sits on an embankment, and depth + b) limit when depth exceeds 5 m. -/
def excavationAllowed (L : Limits) (embankment : Option Nat) (depth d : Nat) : Bool :=
  decide (d ≥ L.excav)
  && (match embankment with
      | some e => decide (2 * d ≥ 3 * e)
      | none => true)
  && (if depth > L.depthTrigger then decide (d ≥ depth + L.excav) else true)

/-- Source: DL 276/2003 [corpo] art. 15 n.º 3 (vigor 1900-01-01). Excavation, alternative reading: on an embankment the 1,5 × height replaces the b) limit. -/
def excavationAllowedReplace (L : Limits) (embankment : Option Nat) (depth d : Nat) : Bool :=
  (match embankment with
   | some e => decide (2 * d ≥ 3 * e)
   | none => decide (d ≥ L.excav))
  && (if depth > L.depthTrigger then decide (d ≥ depth + L.excav) else true)

/-- Conditions for a ministerial order altering the limits. -/
structure OrderContext where
  /-- Construction, enlargement or remodelling of the infrastructure (n.º 4), or construction/renewal of a
  high-speed line (n.º 5). -/
  occasion : Bool
  intfOpinion : Bool
  requestedByManagerOrOperator : Bool
  safetyGround : Bool
  /-- Line for speeds ≥ 220 km/h. -/
  highSpeed : Bool
  deriving Repr

/-- Source: DL 276/2003 [corpo] art. 15 n.º 5 (vigor 1900-01-01). On high-speed lines (≥ 220 km/h) the a) and b) limits can never be below 25 m. -/
def highSpeedFloor : Nat := 2500

/-- Source: DL 276/2003 [corpo] art. 15 n.º 4 (vigor 1900-01-01). An order altering the limits is valid iff on the right occasion, after INTF opinion, at the request of the manager or operator, on safety grounds; on high-speed lines (n.º 5) it must keep a) and b) ≥ 25 m. -/
def orderValid (c : OrderContext) (L : Limits) : Bool :=
  c.occasion && c.intfOpinion && c.requestedByManagerOrOperator && c.safetyGround
  && (!c.highSpeed || (decide (L.constr ≥ highSpeedFloor) && decide (L.excav ≥ highSpeedFloor)))

/-- Source: DL 276/2003 [corpo] art. 15 n.º 4 (vigor 1900-01-01). Limits in force: the order's when valid, else the statutory ones. -/
def effectiveLimits (c : OrderContext) (order : Option Limits) : Limits :=
  match order with
  | some L => if orderValid c L then L else statutoryLimits
  | none => statutoryLimits

/-- Cliff in n.º 2: at exactly 10 m height 10 m suffice; above, more than 20 m are needed. -/
theorem construction_cliff (h : Nat) :
    (h ≤ 1000 → constructionMinDistance statutoryLimits h = 1000) ∧
    (h > 1000 → constructionMinDistance statutoryLimits h > 2000) := by
  constructor <;> intro hh <;> simp only [constructionMinDistance, statutoryLimits] <;> split <;> omega

/-- Same cliff for excavations: depth 5 m needs 5 m; any deeper needs more than 10 m. -/
theorem excavation_cliff (depth d : Nat) :
    (depth ≤ 500 → (excavationAllowed statutoryLimits none depth d = decide (d ≥ 500))) ∧
    (depth > 500 → excavationAllowed statutoryLimits none depth d = true → d > 1000) := by
  constructor
  · intro hd
    simp only [excavationAllowed, statutoryLimits]
    have : ¬ depth > 500 := by omega
    simp [this]
  · intro hd h
    simp only [excavationAllowed, statutoryLimits, hd, if_true, Bool.and_eq_true,
      decide_eq_true_eq] at h
    omega

/-- The cumulative reading of n.º 3 is never more permissive than the replacement reading. -/
theorem excav_cumulative_stricter (L : Limits) (e : Option Nat) (depth d : Nat)
    (h : excavationAllowed L e depth d = true) : excavationAllowedReplace L e depth d = true := by
  cases e <;> simp_all [excavationAllowed, excavationAllowedReplace]

/-- The readings part on a low embankment: 2 m embankment, shallow dig 4 m from the line. -/
theorem excav_readings_differ :
    excavationAllowed statutoryLimits (some 200) 100 400 = false ∧
    excavationAllowedReplace statutoryLimits (some 200) 100 400 = true := by decide

/-- On a high-speed line the limits in force are never below the statutory ones for a) and b). -/
theorem highSpeed_never_below_statutory (c : OrderContext) (o : Option Limits) (hs : c.highSpeed = true) :
    (effectiveLimits c o).constr ≥ 1000 ∧ (effectiveLimits c o).excav ≥ 500 := by
  cases o with
  | none => simp [effectiveLimits, statutoryLimits]
  | some L =>
    simp only [effectiveLimits]
    split
    · rename_i hv
      simp only [orderValid, hs, Bool.not_true, Bool.false_or, Bool.and_eq_true,
        decide_eq_true_eq, highSpeedFloor] at hv
      omega
    · simp [statutoryLimits]

/-- On a conventional line a valid order can remove the a) and b) distances altogether. -/
theorem conventional_order_no_floor :
    let c : OrderContext := ⟨true, true, true, true, false⟩
    (effectiveLimits c (some ⟨0, 1000, 0, 500⟩)).constr = 0 := by decide

/-! ## Art. 16 — activity prohibitions -/

/-- Source: DL 276/2003 [corpo] art. 16 n.º 1 d) (vigor 1900-01-01). Industrial activity is prohibited at a distance under 40 m (limit adaptable by n.º 2). -/
def industrialLimit : Nat := 4000

/-- Judgment inputs of art. 16 n.º 1 a)-c). -/
structure ActivityFacts where
  /-- a) lights/reflectors that may impair or mimic railway signalling. -/
  confusingLights : Bool
  /-- b) activity that may disturb circulation (smoke, toxic gas, fire/explosion risk). -/
  disturbingActivity : Bool
  /-- c) damming, dumping into or diverting water to the railway drainage. -/
  drainageInterference : Bool
  /-- d) industrial activity and its distance (cm). -/
  industrial : Bool
  distance : Nat
  deriving Repr

/-- Source: DL 276/2003 [corpo] art. 16 n.º 1 (vigor 1900-01-01). In the scope of art. 15 n.º 1, an activity is prohibited if any of a)-c) holds or it is industrial within the limit (default 40 m). -/
def activityProhibited (inScope : Bool) (f : ActivityFacts) (limit : Nat := industrialLimit) : Bool :=
  inScope && (f.confusingLights || f.disturbingActivity || f.drainageInterference
    || (f.industrial && decide (f.distance < limit)))

/-! ## Art. 17 — duty to allow occupation for works -/

/-- Source: DL 276/2003 [corpo] art. 17 n.º 1-2 (vigor 1900-01-01). The duty to allow occupation/crossing/diversion is effective iff the land is needed for studies or preparatory works (a), or for works where expropriation is not justified (b), and the owner was notified ≥ 30 days ahead with detailed facts and schedule. -/
def occupationDutyEffective (neededForStudies neededForWorks expropriationJustified : Bool)
    (noticeDays : Nat) (detailsCommunicated : Bool) : Bool :=
  (neededForStudies || (neededForWorks && !expropriationJustified))
  && decide (noticeDays ≥ 30) && detailsCommunicated

/-- Source: DL 276/2003 [corpo] art. 17 n.º 3 (vigor 1900-01-01). Compensation equals the proven, direct damage (amount agreed or set by the art. 4 n.º 2 a) method); zero otherwise. -/
def occupationCompensation (provenAndDirect : Bool) (damage : Cents) : Cents :=
  if provenAndDirect then damage else 0

/-! ## Art. 23 — transit authorisations and crossing licences -/

/-- Source: DL 276/2003 [corpo] art. 23 n.º 3-4 (vigor 1900-01-01). Removal period after notice of revocation: 30 days, or a shorter period if the company gives reasons. -/
def removalPeriod (reduced : Option Nat) (reasoned : Bool) : Nat :=
  match reduced with
  | some k => if reasoned && decide (k ≤ 30) then k else 30
  | none => 30

/-- Source: DL 276/2003 [corpo] art. 23 n.º 3 (vigor 1900-01-01). Last day for the user to remove the works. -/
def removalDeadline (notified : Date) (reduced : Option Nat) (reasoned : Bool) : Date :=
  notified.addDays (removalPeriod reduced reasoned)

/-- Source: DL 276/2003 [corpo] art. 23 n.º 3 (vigor 1900-01-01). The company may remove the works itself at the user's cost iff they were not removed and the period has run out. -/
def companyMayExecute (notified today : Date) (reduced : Option Nat) (reasoned removed : Bool) : Bool :=
  !removed && decide (removalDeadline notified reduced reasoned < today)

/-- Source: DL 276/2003 [corpo] art. 23 n.º 5 (vigor 1900-01-01). The invoice copy is an executive title only for the cost of a removal executed by the company under n.º 3. -/
def invoiceExecutive (notified today : Date) (reduced : Option Nat) (reasoned removed : Bool) : Bool :=
  companyMayExecute notified today reduced reasoned removed

/-- The removal period never exceeds 30 days, and an unreasoned reduction is ignored. -/
theorem removalPeriod_le_30 (r : Option Nat) (b : Bool) : removalPeriod r b ≤ 30 := by
  cases r with
  | none => simp [removalPeriod]
  | some k =>
    simp only [removalPeriod]
    split <;> simp_all

theorem unreasoned_reduction_ignored (r : Option Nat) : removalPeriod r false = 30 := by
  cases r <;> simp [removalPeriod]

/-! ## Art. 34 — offences -/

/-- Offences of art. 34 n.º 1 (a-e) and n.º 2 (a-c). -/
inductive Offence where
  | buildWithoutDelimitation  -- n.º 1 a)
  | refuseOccupationArt17     -- n.º 1 b)
  | railCirculation           -- n.º 1 c), arts. 19-20
  | sharedRoadCirculation     -- n.º 1 d), art. 21
  | stationCirculation        -- n.º 1 e), art. 22
  | nonAedificandiArt15       -- n.º 2 a)
  | activityArt16             -- n.º 2 b)
  | levelCrossingBarrier      -- n.º 2 c)
  deriving Repr, DecidableEq

/-- Source: DL 276/2003 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Offences in the higher tier. -/
def Offence.serious : Offence → Bool
  | .nonAedificandiArt15 | .activityArt16 | .levelCrossingBarrier => true
  | _ => false

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving Repr, DecidableEq

/-- Source: DL 276/2003 [corpo] art. 34 n.º 1-2 (vigor 1900-01-01). Coima frame: 250–3 000 € / 750–20 000 € (n.º 1) and 500–3 740 € / 1 500–44 800 € (n.º 2), for singular / collective persons. -/
def coimaFrame (o : Offence) (collective : Bool) : Frame :=
  match o.serious, collective with
  | false, false => ⟨25000, 300000⟩
  | false, true => ⟨75000, 2000000⟩
  | true, false => ⟨50000, 374000⟩
  | true, true => ⟨150000, 4480000⟩

/-- Source: DL 276/2003 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Liability: intentional or negligent conduct is punishable (same frame; no reduction stated here). -/
def punishable (intentional negligent : Bool) : Bool := intentional || negligent

/-- Source: DL 276/2003 [corpo] art. 34 n.º 1 b) (vigor 1900-01-01). Refusing occupation is an offence only "nos casos e nos termos" of art. 17, i.e. when the duty is effective. -/
def refusalIsOffence (refused dutyEffective : Bool) : Bool := refused && dutyEffective

/-- Every frame is well formed, and the higher tier is strictly above the lower one at both ends, for each
kind of person. -/
theorem frames_consistent :
    (∀ o c, (coimaFrame o c).min ≤ (coimaFrame o c).max) ∧
    (∀ c, (coimaFrame .buildWithoutDelimitation c).min < (coimaFrame .nonAedificandiArt15 c).min ∧
          (coimaFrame .buildWithoutDelimitation c).max < (coimaFrame .nonAedificandiArt15 c).max) ∧
    (∀ o, (coimaFrame o false).max < (coimaFrame o true).max) := by
  refine ⟨?_, ?_, ?_⟩
  · intro o c; cases o <;> cases c <;> decide
  · intro c; cases c <;> decide
  · intro o; cases o <;> decide

/-- Refusal with less than 30 days' notice is not the art. 34 n.º 1 b) offence. -/
theorem refusal_without_notice_not_offence (a b x : Bool) (days : Nat) (det : Bool) (h : days < 30) :
    refusalIsOffence true (occupationDutyEffective a b x days det) = false := by
  have : decide (days ≥ 30) = false := by simp; omega
  simp [refusalIsOffence, occupationDutyEffective, this]

/-! ## Art. 36 — allocation of coima proceeds -/

/-- Source: DL 276/2003 [corpo] art. 36 a) (vigor 1900-01-01). 40 % to INTF (exact, units of 10⁻⁵ cent). -/
def intfShare (total : Cents) : Int := scaled total 40000

/-- Source: DL 276/2003 [corpo] art. 36 b) (vigor 1900-01-01). 60 % to the State (exact, units of 10⁻⁵ cent). -/
def stateShare (total : Cents) : Int := scaled total 60000

/-- The two shares exhaust the proceeds. -/
theorem shares_exhaust (total : Cents) : intfShare total + stateShare total = total * 100000 := by
  simp only [intfShare, stateShare, scaled]; omega

end Law.Acts.DL_276_2003.P007
