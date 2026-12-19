import Law.Common

/-!
# Decreto-Lei n.º 7/2006 (cabotagem nacional) — batch 007

Articles formalized (context `corpo`, all shown with vigor 1900-01-01): 5 (n.ºs 1–3), 10, 11, 12, 13, 14 n.º 2,
15, 18. Nothing triaged.

## Modelling choices and readings
* Art. 5 n.º 1: the ten cumulative conditions for regular general/container cargo transport between the mainland and
  the Autonomous Regions. Conditions that turn on facts or judgment ("ligações semanais", "escala quinzenal … com
  meios adequados", "casos devidamente justificados", "circunstâncias especiais fundamentadas") are `Bool` inputs.
  Al. d) is computed: transit time in working days (counted by the caller) ≤ 7, unless force majeure.
  Al. f): the committed continuity of service in months must be ≥ 24 ("dois anos").
  Al. i): the commander and the first officer ("imediato") must always be national/EU seafarers; other crew may be
  third-country nationals only under a justified shortage for the safety crew.
* Art. 5 n.ºs 2–3: subcontracting requires prior authorization of the competent entities; any operation under the
  article requires IPTM authorization. Whether IPTM grants it (conformity, non-discrimination, no serious disturbance)
  is a `Bool` input.
* Arts. 10–13: coima frames in cents (ℕ), with the maximum raised for legal persons (n.º 2 of each article); the
  minimum is the same for both person types (the text raises only the maximum).
* Art. 14 n.º 2: 40 % to IPTM, 60 % to the State. IPTM's share is truncated to the cent and the State receives the
  remainder, so nothing is lost (reading; the text does not say how to round).
* Art. 18: in force "30 dias após a sua publicação"; publication date 2006-01-04 (DR n.º 3/2006, Série I-A, from the
  DB header). Reading: entry into force = publication + 30 calendar days (2006-02-03).
* Art. 15: the 180-day adaptation period runs from that entry into force, calendar days (reading).

## Notes (not findings)
* Art. 10 sanctions only breaches of art. 5 n.º 1 and art. 11 only of n.º 3; subcontracting without the prior
  authorization of art. 5 n.º 2 has no explicit coima of its own (it may fall under art. 11 if the subcontractor
  lacks the n.º 3 authorization). Left as a note.
* Art. 5 n.º 3 "estão cm conformidade" is a typo in the DB text ("em").
* The natural-person maximum is the same (3 740 €) in arts. 10, 11 and 12; operating without authorization
  (arts. 11, 12) has a higher minimum (2 000 €) than breaching the conditions while authorized (art. 10, 1 000 €)
  — `noAuth_min_gt_conditions_min`.

## Findings
None.

## Left out
Art. 14 n.º 1 (competence of IPTM and its president; organisational).
-/

namespace Law.Acts.DL_7_2006.P007

open Law

/-! ## Art. 5 — conditions for regular general/container cargo transport (mainland ↔ Regions) -/

/-- Crew composition facts for art. 5 n.º 1 i). -/
structure Crew where
  commanderEU : Bool          -- commander is a national or EU seafarer
  firstOfficerEU : Bool       -- "imediato" is a national or EU seafarer
  othersAllEU : Bool          -- every other crew member is national or EU
  shortageJustified : Bool    -- "insuficiência de marítimos nacionais ou comunitários" for the safety crew
  deriving Repr

/-- Source: DL 7/2006 [corpo] art. 5 n.º 1 i) (vigor 1900-01-01). Crew exclusively national/EU, except third-country
seafarers on a justified shortage, never as commander or first officer. -/
def crewOk (c : Crew) : Bool :=
  c.commanderEU && c.firstOfficerEU && (c.othersAllEU || c.shortageJustified)

/-- Vessel tenure for art. 5 n.º 1 h). -/
inductive Tenure | owner | lessee | bareboatCharterer | timeOrVoyageCharterer
  deriving DecidableEq, Repr

/-- Facts on one operator for art. 5 n.º 1. -/
structure Operator where
  weeklyLinksEachRegion : Bool     -- a) weekly links mainland ↔ each Region where it operates, both ways
  presetItineraries : Bool         -- b)
  fortnightlyCallAllIslands : Bool -- c) fortnightly call at every island, with adequate means
  transitWorkingDays : Nat         -- d) origin-to-destination dispatch time, working days
  forceMajeure : Bool              -- d) "salvo caso de força maior"
  alwaysDeconsolidated : Bool      -- e) container cargo deconsolidated at the destination port
  deconsolidationExceptionJustified : Bool -- e) "salvo em casos devidamente justificados"
  continuityMonths : Nat           -- f) committed continuity of service
  sameFreightPerRegion : Bool      -- g) same freight for same goods within each Region
  tenure : Tenure                  -- h)
  crew : Crew                      -- i)
  wagesAtLeastBTEMinimum : Bool    -- j) wages ≥ minima published in the BTE
  flagStateSocialFiscalRegime : Bool -- j) social security and tax regime of the flag State for its nationals
  deriving Repr

/-- Source: DL 7/2006 [corpo] art. 5 n.º 1 d) (vigor 1900-01-01). Dispatch time ≤ 7 working days, unless force majeure. -/
def transitOk (o : Operator) : Bool := o.forceMajeure || decide (o.transitWorkingDays ≤ 7)

/-- Source: DL 7/2006 [corpo] art. 5 n.º 1 h) (vigor 1900-01-01). Owned, leased or bareboat-chartered vessels only. -/
def tenureOk : Tenure → Bool
  | .owner | .lessee | .bareboatCharterer => true
  | .timeOrVoyageCharterer => false

/-- Source: DL 7/2006 [corpo] art. 5 n.º 1 (vigor 1900-01-01). All ten conditions a) to j), cumulatively. -/
def art5Conditions (o : Operator) : Bool :=
  o.weeklyLinksEachRegion && o.presetItineraries && o.fortnightlyCallAllIslands && transitOk o &&
  (o.alwaysDeconsolidated || o.deconsolidationExceptionJustified) &&
  decide (24 ≤ o.continuityMonths) && o.sameFreightPerRegion && tenureOk o.tenure && crewOk o.crew &&
  o.wagesAtLeastBTEMinimum && o.flagStateSocialFiscalRegime

/-- How the operator performs the service. -/
inductive Mode | ownVessels | subcontracting
  deriving DecidableEq, Repr

/-- Source: DL 7/2006 [corpo] art. 5 n.ºs 2–3 (vigor 1900-01-01). Lawful operation: national/EU operator, IPTM
authorization (n.º 3), the n.º 1 conditions, and for subcontracting the prior authorization of the competent
entities (n.º 2). -/
def mayOperate (nationalOrEU iptmAuthorized subcontractAuthorized : Bool) (m : Mode) (o : Operator) : Bool :=
  nationalOrEU && iptmAuthorized && art5Conditions o &&
  (match m with | .ownVessels => true | .subcontracting => subcontractAuthorized)

/-- Art. 5 n.º 1 i): a third-country commander or first officer always breaks the crew condition, whatever the
shortage. -/
theorem crew_command_always_EU (c : Crew) (h : crewOk c = true) :
    c.commanderEU = true ∧ c.firstOfficerEU = true := by
  cases hc : c.commanderEU <;> cases hf : c.firstOfficerEU <;> simp_all [crewOk]

/-- Without force majeure, the transit limit is exactly 7 working days (8 fails). -/
theorem transit_cliff (o : Operator) (hfm : o.forceMajeure = false) :
    transitOk o = true ↔ o.transitWorkingDays ≤ 7 := by
  simp [transitOk, hfm]

/-- Without IPTM authorization no operation is lawful, even if every n.º 1 condition holds. -/
theorem no_iptm_no_operation (n s : Bool) (m : Mode) (o : Operator) : mayOperate n false s m o = false := by
  simp [mayOperate]

/-! ## Arts. 10–13 — coima frames (cents) -/

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

def Frame.contains (f : Frame) (x : Nat) : Bool := decide (f.lo ≤ x ∧ x ≤ f.hi)

/-- Source: DL 7/2006 [corpo] art. 10 n.ºs 1–2 (vigor 1900-01-01). Breach of the art. 5 n.º 1 conditions:
1 000 € to 3 740 €, maximum 44 500 € for legal persons. -/
def coimaArt10 : Person → Frame
  | .singular => ⟨100000, 374000⟩
  | .colectiva => ⟨100000, 4450000⟩

/-- Source: DL 7/2006 [corpo] art. 11 n.ºs 1–2 (vigor 1900-01-01). Insular cabotage of general/container cargo
without the art. 5 n.º 3 authorization: 2 000 € to 3 740 €, maximum 44 500 € for legal persons. -/
def coimaArt11 : Person → Frame
  | .singular => ⟨200000, 374000⟩
  | .colectiva => ⟨200000, 4450000⟩

/-- Source: DL 7/2006 [corpo] art. 12 n.ºs 1–2 (vigor 1900-01-01). National cabotage without the special
authorization of art. 6 n.º 1: 2 000 € to 3 740 €, maximum 44 500 € for legal persons. -/
def coimaArt12 : Person → Frame
  | .singular => ⟨200000, 374000⟩
  | .colectiva => ⟨200000, 4450000⟩

/-- Source: DL 7/2006 [corpo] art. 13 n.ºs 1–2 (vigor 1900-01-01). Breach of the duty to inform of art. 7 n.º 3:
250 € to 1 250 €, maximum 5 000 € for legal persons. -/
def coimaArt13 : Person → Frame
  | .singular => ⟨25000, 125000⟩
  | .colectiva => ⟨25000, 500000⟩

def allFrames (p : Person) : List Frame := [coimaArt10 p, coimaArt11 p, coimaArt12 p, coimaArt13 p]

/-- Every frame is non-empty, for both person types. -/
theorem frames_wellformed (p : Person) :
    ∀ f ∈ allFrames p, f.lo ≤ f.hi := by
  cases p <;> decide

/-- In every article the legal-person maximum is strictly higher than the natural-person one. -/
theorem colectiva_max_higher :
    (coimaArt10 .singular).hi < (coimaArt10 .colectiva).hi ∧
    (coimaArt11 .singular).hi < (coimaArt11 .colectiva).hi ∧
    (coimaArt12 .singular).hi < (coimaArt12 .colectiva).hi ∧
    (coimaArt13 .singular).hi < (coimaArt13 .colectiva).hi := by decide

/-- Operating without authorization (arts. 11, 12) has a higher floor than breaching the conditions while
authorized (art. 10), with the same ceilings: the authorized-but-non-compliant operator can never get a heavier
frame. -/
theorem noAuth_min_gt_conditions_min (p : Person) :
    (coimaArt10 p).lo < (coimaArt11 p).lo ∧ (coimaArt11 p).hi = (coimaArt10 p).hi ∧
    coimaArt11 p = coimaArt12 p := by
  cases p <;> decide

/-- The information-duty frame (art. 13) has a lower floor and a lower ceiling than art. 10, for both person types. -/
theorem art13_lightest (p : Person) : (coimaArt13 p).hi < (coimaArt10 p).hi ∧ (coimaArt13 p).lo < (coimaArt10 p).lo := by
  cases p <;> decide

/-! ## Art. 14 n.º 2 — destination of the coimas -/

/-- Source: DL 7/2006 [corpo] art. 14 n.º 2 (vigor 1900-01-01). 40 % of the coima to IPTM (truncated to the cent). -/
def shareIPTM (c : Nat) : Nat := c * 40 / 100

/-- Source: DL 7/2006 [corpo] art. 14 n.º 2 (vigor 1900-01-01). 60 % to the State (the remainder after IPTM's share). -/
def shareEstado (c : Nat) : Nat := c - shareIPTM c

theorem shares_sum (c : Nat) : shareIPTM c + shareEstado c = c := by
  unfold shareEstado shareIPTM; omega

/-- The State's share is never below 60 % (it absorbs the rounding). -/
theorem estado_ge_60 (c : Nat) : c * 60 ≤ shareEstado c * 100 := by
  unfold shareEstado shareIPTM; omega

/-! ## Arts. 18 and 15 — entry into force and the transitional period -/

/-- Publication date of DL 7/2006 (DR n.º 3/2006, Série I-A, 2006-01-04). -/
def publication : Date := ⟨2006, 1, 4⟩

/-- Source: DL 7/2006 [corpo] art. 18 (vigor 1900-01-01). In force 30 days after publication (calendar days). -/
def entryIntoForce : Date := publication.addDays 30

example : entryIntoForce = ⟨2006, 2, 3⟩ := by decide +kernel

/-- Source: DL 7/2006 [corpo] art. 15 (vigor 1900-01-01). Operators already active at entry into force that do not
meet the requirements have 180 days to adapt; returns the last day of that period. -/
def adaptationDeadline : Date := entryIntoForce.addDays 180

example : adaptationDeadline = ⟨2006, 8, 2⟩ := by decide +kernel

/-- Source: DL 7/2006 [corpo] art. 15 (vigor 1900-01-01). An operator is in breach of the requirements on `d` only if
it fails them and is not within the transitional period (it was already operating at entry into force and `d` is
not after the deadline). -/
def inBreach (meetsRequirements operatingAtEntry : Bool) (d : Date) : Bool :=
  !meetsRequirements && !(operatingAtEntry && decide (d ≤ adaptationDeadline))

/-- During the transitional period an incumbent operator is never in breach. -/
theorem incumbent_protected (m : Bool) (d : Date) (h : d ≤ adaptationDeadline) : inBreach m true d = false := by
  simp [inBreach, h]

end Law.Acts.DL_7_2006.P007
