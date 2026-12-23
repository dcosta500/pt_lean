import Law.Common
import Law.Prazos.Counting

/-!
# DL 74/2005 (EC type-approval of agricultural and forestry tractors, trailers and towed interchangeable
machinery), batch 007: scope, definitions, approval procedure, certificate of conformity, small series,
end-of-series vehicles, incompatible technologies, information duties, safeguard, non-conformity

## Articles formalized
DL 74/2005 [anexo] arts. 1 (scope), 2 (definitions: vehicle categories, tractor, trailer / towed machine
classification by mass ratio), 4 (grant / refusal of EC approval; restricted component approvals; one-month
transmission), 6 (certificate of conformity, three-month advance notice for extra elements, marking), 9 (small
series cap, three-month decision of other Member States), 10 (end-of-series: 24 / 30 months from expiry,
three-month decision), 11 (provisional approval: one-month transmission, three-month Commission decision,
validity of at least 36 months), 14 (one-month notice of revocation), 15 (safeguard measure of at most six
months), 17 (non-conformity check within six months). Nothing triaged.

## Modelling choices and readings
* Dates use `Law.Date`; periods in months use CC art. 279 c) (`Law.Prazos.addMonths`: same day of the month, or
  last day of the month). No rolling to the next business day is applied (the act states none).
  "No prazo de X meses" is read as: the act is done on or before `addMonths trigger X`.
* Art. 1 n.º 1 "veículos fabricados em uma ou várias fases, bem como aos veículos com uma velocidade máxima por
  construção não inferior a 6 km/h, definidos na alínea d)" is read as one cumulative condition: a vehicle in
  the sense of art. 2 d) with design speed ≥ 6 km/h (inclusive). The exclusions of n.º 3 b)–d) are inputs.
* Art. 2 l)/m): masses in kg; "relação ... superior a 3" is `mtta > 3·m`, "inferior a 3" is `mtta < 3·m`.
  The general parts of l)/m) ("essencialmente destinado ao transporte de cargas", "modifica a função") are
  judgment inputs; only the equiparation clauses are computed.
* Art. 4 n.º 4: refusal of a compliant vehicle/part on "sério risco" is discretionary ("pode recusar"); the
  risk assessment is a `Bool` input.
* Art. 6 n.º 3: "com, pelo menos, três meses de antecedência" counted back from the request
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* Art. 9 n.º 1 and art. 10 n.º 1: the quantitative limits of anexo V sections A and B are not in the article
  text; they are parameters (not a data gap: the articles' own rules are formalized around them).
* Art. 10 n.º 3 fixes periods only for complete (24 months) and completed (30 months) vehicles. Reading taken:
  an incomplete vehicle has no period, so the end-of-series derogation is unavailable to it
  (`art10_incomplete_never`). The text of n.º 3 says "O disposto no n.º 2", while n.º 1 points to "o período
  previsto no n.º 3"; both lead to the same rule (noted, harmless).
* Art. 11 n.º 3: "não podendo nunca o período de validade ... ser inferior a 36 meses" is a lower bound on the
  validity granted (inclusive).

## Findings
None.

## Notes (not findings)
* Art. 2 l)/m) classification gap (`art2_gap_ratio_three`, `art2_gap_treatment_heavy`): a towed vehicle
  with a permanent implement and mass ratio exactly 3, or a materials-treatment vehicle with ratio above 3,
  falls under neither equiparation clause. The general definitions of l)/m) may still classify it on their own
  terms (judgment), so this is recorded as a boundary note, not a finding. The two clauses never overlap
  (`art2_equiparations_disjoint`).
* Art. 6 n.º 5 cites "alínea c) do n.º 1 do artigo 4.º" for approvals with restrictions of use; the restrictions
  are in art. 4 n.ºs 2–3. The condition ("ficha ... que preveja restrições") is self-standing, so the rule is
  unchanged.
* Art. 15 n.º 1 lets DGV act on road safety or work safety only, while art. 4 n.º 4 also lists environment;
  a difference of scope, not a conflict.
* Art. 11 n.º 4 is grammatically truncated ("e os veículos, ... as unidades técnicas," with no verb); the
  conversion duty is still clear and is not computed here.

## Left out
Definitions in art. 2 without a decidable condition (a)–i), n)–ee) other than d), j)); art. 4 n.ºs 6–7 and
art. 9 n.ºs 2–3 (periodic / on-request transmissions without a computable period beyond "mensalmente",
"anualmente", "imediatamente").
-/

namespace Law.Acts.DL_74_2005.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Art. 1 — scope -/

/-- Vehicle categories of art. 2 d): tractor, trailer, towed interchangeable machine. -/
inductive VehKind | tractor | reboque | maquinaRebocada | other
  deriving DecidableEq, Repr

/-- Source: DL 74/2005 [anexo] art. 2 d) (vigor 1900-01-01). A «veículo» is a tractor, trailer or towed
interchangeable machine for agriculture or forestry. -/
def isVehicle : VehKind → Bool
  | .other => false
  | _ => true

structure ScopeInput where
  kind : VehKind
  /-- design speed in km/h -/
  maxSpeedKmh : Nat
  /-- n.º 3 a): the procedure is an individual approval -/
  individualApproval : Bool
  /-- n.º 3 b): interchangeable machine strictly for forestry use (ISO 6814-2000) -/
  forestryOnlyMachine : Bool
  /-- n.º 3 c): forestry interchangeable machine built on an earth-moving chassis (ISO 6165-2001) -/
  forestryOnEarthMovingFrame : Bool
  /-- n.º 3 d): interchangeable machine fully carried during road travel -/
  fullyCarried : Bool

/-- Source: DL 74/2005 [anexo] art. 1 n.ºs 1, 3 (vigor 1900-01-01). The Regulation applies to the approval of a
vehicle (art. 2 d)) with design speed ≥ 6 km/h, unless it is an individual approval or one of the excluded
interchangeable machines of n.º 3 b)–d). -/
def art1_applies (x : ScopeInput) : Bool :=
  isVehicle x.kind && 6 ≤ x.maxSpeedKmh && !x.individualApproval
    && !x.forestryOnlyMachine && !x.forestryOnEarthMovingFrame && !x.fullyCarried

/-- Source: DL 74/2005 [anexo] art. 1 n.º 2 (vigor 1900-01-01). EC approval of systems, components and
technical units is covered when they are intended for a vehicle within n.º 1. -/
def art1_componentApplies (intendedFor : ScopeInput) (isECComponentApproval : Bool) : Bool :=
  isECComponentApproval && art1_applies intendedFor

/-! ## Art. 2 — definitions with a decidable condition -/

structure TractorInput where
  motorised : Bool
  wheelsOrTracks : Bool
  axles : Nat
  maxSpeedKmh : Nat
  /-- function essentially in traction power, designed for agricultural/forestry machines or trailers -/
  essentiallyTraction : Bool

/-- Source: DL 74/2005 [anexo] art. 2 j) (vigor 1900-01-01). «Tractor»: motorised, on wheels or tracks, at
least two axles, design speed ≥ 6 km/h, essentially a traction machine. -/
def art2_isTractor (t : TractorInput) : Bool :=
  t.motorised && t.wheelsOrTracks && 2 ≤ t.axles && 6 ≤ t.maxSpeedKmh && t.essentiallyTraction

/-- Source: DL 74/2005 [anexo] art. 2 l) (vigor 1900-01-01). Equiparation to a trailer: towed by a tractor,
permanently carrying an implement, mass ratio (technically permissible total / unladen, kg) above 3, and not
designed for the treatment of materials. -/
def art2_reboqueEquiparado (permImplement treatment : Bool) (mtta unladen : Nat) : Bool :=
  permImplement && decide (3 * unladen < mtta) && !treatment

/-- Source: DL 74/2005 [anexo] art. 2 m) (vigor 1900-01-01). Equiparation to a towed interchangeable machine:
towed agricultural/forestry vehicle permanently carrying an implement or designed for treatment of materials,
with mass ratio below 3. -/
def art2_maquinaEquiparada (permImplement treatment : Bool) (mtta unladen : Nat) : Bool :=
  (permImplement || treatment) && decide (mtta < 3 * unladen)

/-- The tractor definition already contains the art. 1 n.º 1 speed floor. -/
theorem art2_tractor_meets_speed_floor (t : TractorInput) (h : art2_isTractor t = true) :
    6 ≤ t.maxSpeedKmh := by
  simp [art2_isTractor] at h
  omega

/-- The two equiparation clauses never both apply. -/
theorem art2_equiparations_disjoint (p tr : Bool) (mtta m : Nat) :
    ¬ (art2_reboqueEquiparado p tr mtta m = true ∧ art2_maquinaEquiparada p tr mtta m = true) := by
  simp [art2_reboqueEquiparado, art2_maquinaEquiparada]
  intros
  omega

/-- Boundary: with ratio exactly 3 neither equiparation applies. -/
theorem art2_gap_ratio_three (p tr : Bool) (m : Nat) :
    art2_reboqueEquiparado p tr (3 * m) m = false ∧ art2_maquinaEquiparada p tr (3 * m) m = false := by
  simp [art2_reboqueEquiparado, art2_maquinaEquiparada]

/-- A materials-treatment vehicle with ratio above 3 falls under neither equiparation. -/
theorem art2_gap_treatment_heavy (p : Bool) (mtta m : Nat) (h : 3 * m < mtta) :
    art2_reboqueEquiparado p true mtta m = false ∧ art2_maquinaEquiparada p true mtta m = false := by
  simp [art2_reboqueEquiparado, art2_maquinaEquiparada]
  omega

/-! ## Art. 4 — grant of EC approval -/

inductive Art4Outcome | mustGrant | mayRefuse | noGrant
  deriving DecidableEq, Repr

/-- Source: DL 74/2005 [anexo] art. 4 n.ºs 1, 4 (vigor 1900-01-01). DGV must grant EC approval (vehicle,
multi-stage, or system/component/technical unit) when the object conforms to the manufacturing dossier and meets
all applicable specific directives (n.º 1 a)–c)); if it does but DGV considers it a serious risk to road safety,
environment or work safety, DGV may refuse (n.º 4), informing the other Member States and the Commission. -/
def art4_outcome (conformsDossier meetsDirectives seriousRisk : Bool) : Art4Outcome :=
  if conformsDossier && meetsDirectives then
    (if seriousRisk then .mayRefuse else .mustGrant)
  else .noGrant

/-- Source: DL 74/2005 [anexo] art. 4 n.ºs 2–3 (vigor 1900-01-01). When a part only works with other vehicle
parts, the approval scope is restricted and the approval sheet must state restrictions of use and mounting
conditions (to be checked at vehicle approval). Returns whether a restriction must be recorded. -/
def art4_restrictionRequired (worksOnlyWithOtherParts verifiableOnlyInCombination : Bool) : Bool :=
  worksOnlyWithOtherParts && verifiableOnlyInCombination

/-- Source: DL 74/2005 [anexo] art. 4 n.º 5 (vigor 1900-01-01). The approval sheet of each vehicle type granted,
refused or revoked must be sent to the other Member States within one month. -/
def art4_sentInTime (decision sent : Date) : Bool :=
  decide (sent ≤ Law.Prazos.addMonths decision 1)

/-- The serious-risk refusal is only ever available for a fully compliant object; a non-compliant one is simply
not granted, whatever the risk assessment. -/
theorem art4_refusal_only_if_compliant (c d r : Bool) (h : art4_outcome c d r = .mayRefuse) :
    c = true ∧ d = true ∧ r = true := by
  cases c <;> cases d <;> cases r <;> simp_all [art4_outcome]

/-! ## Art. 6 — certificate of conformity and approval marks -/

/-- Source: DL 74/2005 [anexo] art. 6 n.ºs 1–2 (vigor 1900-01-01). Each complete or incomplete vehicle built to
an approved type must be accompanied by a certificate of conformity drawn up by the manufacturer. -/
def art6_vehicleCompliant (builtToApprovedType hasCoC : Bool) : Bool :=
  !builtToApprovedType || hasCoC

/-- Source: DL 74/2005 [anexo] art. 6 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. For taxation or registration DGV may request extra elements in the
certificate only after notifying the Commission and Member States at least three months in advance,
and only for elements stated in, or derivable by simple calculation from, the approval dossier. -/
def art6ExtraElementsAllowed (notified request : Date) (inDossier derivableSimply : Bool) : Bool :=
  decide (notified ≤ mesesAntes request 3) && (inDossier || derivableSimply)

/-- Notice on 30 November for 28 February: the last day was 28 November. -/
example : art6ExtraElementsAllowed ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ true true = false := by decide

/-- Source: DL 74/2005 [anexo] art. 6 n.º 4 (vigor 1900-01-01). Each system/component/technical unit built to an
approved type must bear the manufacturer's or trade mark, the type indication and, if the specific directive so
provides, the EC approval number or mark. -/
def art6_partMarked (brand typeIndication directiveRequiresNumber approvalNumber : Bool) : Bool :=
  brand && typeIndication && (!directiveRequiresNumber || approvalNumber)

/-- Source: DL 74/2005 [anexo] art. 6 n.º 5 (vigor 1900-01-01). Where the approval sheet provides restrictions of
use, each unit must be supplied with detailed information on them and the mounting conditions. -/
def art6_restrictionInfoOk (sheetHasRestrictions infoSupplied : Bool) : Bool :=
  !sheetHasRestrictions || infoSupplied

/-! ## Art. 9 — small series -/

/-- Source: DL 74/2005 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Vehicles of a small series registered, offered for
sale or put into service each year may not exceed the maximum of anexo V section A (parameter). -/
def art9_withinCap (annexVA_max unitsThisYear : Nat) : Bool :=
  decide (unitsThisYear ≤ annexVA_max)

/-- Source: DL 74/2005 [anexo] art. 9 n.º 4 (vigor 1900-01-01). The other Member States decide within three months
whether, and for how many vehicles, they accept the small-series EC approval. -/
def art9_decisionInTime (received decided : Date) : Bool :=
  decide (decided ≤ Law.Prazos.addMonths received 3)

/-! ## Art. 10 — end-of-series vehicles -/

inductive Completion | complete | incomplete | completed
  deriving DecidableEq, Repr

/-- Source: DL 74/2005 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Period from the expiry of the EC approval: 24
months for complete vehicles, 30 for completed ones; none is stated for incomplete vehicles. -/
def art10_periodMonths : Completion → Option Nat
  | .complete => some 24
  | .completed => some 30
  | .incomplete => none

structure EndSeriesInput where
  completion : Completion
  /-- n.º 4: request filed by the manufacturer with DGV, stating technical/economic reasons -/
  requestFiled : Bool
  /-- n.º 2 a) -/
  inCommunity : Bool
  /-- n.º 2 b): valid CoC issued while the approval was valid -/
  validCoC : Bool
  /-- n.º 2 b): registered or put into service before expiry -/
  registeredBeforeExpiry : Bool
  approvalExpiry : Date
  registration : Date
  /-- n.ºs 1, 5: units already accepted under the anexo V section B limit and DGV's decision -/
  unitsSoFar : Nat
  quota : Nat

/-- Source: DL 74/2005 [anexo] art. 10 n.ºs 1–4 (vigor 1900-01-01). DGV may register a new vehicle of a type whose
approval expired if requested by the manufacturer, the vehicle is in the Community with a valid CoC issued while
the approval was valid and was not registered before expiry, within the quota, and within 24 (complete) / 30
(completed) months of expiry. -/
def art10_eligible (x : EndSeriesInput) : Bool :=
  match art10_periodMonths x.completion with
  | none => false
  | some k =>
    x.requestFiled && x.inCommunity && x.validCoC && !x.registeredBeforeExpiry
      && decide (x.unitsSoFar < x.quota)
      && decide (x.registration ≤ Law.Prazos.addMonths x.approvalExpiry k)

/-- Source: DL 74/2005 [anexo] art. 10 n.º 5 (vigor 1900-01-01). DGV decides within three months whether, and for
how many units, it accepts registration of the type. -/
def art10_decisionInTime (request decided : Date) : Bool :=
  decide (decided ≤ Law.Prazos.addMonths request 3)

/-- Reading taken: an incomplete vehicle never qualifies for the end-of-series derogation. -/
theorem art10_incomplete_never (x : EndSeriesInput) (h : x.completion = .incomplete) :
    art10_eligible x = false := by
  simp [art10_eligible, h, art10_periodMonths]

/-- Example: approval expired on 31 Aug 2005; a complete vehicle registered on 1 Mar 2008 is out of time
(window ended 31 Aug 2007), a completed one registered on 29 Feb 2008 is still in time (30 months, last day of
February). -/
theorem art10_window_example :
    let base : EndSeriesInput :=
      { completion := .complete, requestFiled := true, inCommunity := true, validCoC := true,
        registeredBeforeExpiry := false, approvalExpiry := ⟨2005, 8, 31⟩, registration := ⟨2007, 9, 1⟩,
        unitsSoFar := 0, quota := 10 }
    art10_eligible base = false ∧
    art10_eligible { base with registration := ⟨2007, 8, 31⟩ } = true ∧
    art10_eligible { base with completion := .completed, registration := ⟨2008, 2, 29⟩ } = true ∧
    art10_eligible { base with completion := .completed, registration := ⟨2008, 3, 1⟩ } = false := by
  decide

/-! ## Art. 11 — incompatible technologies -/

/-- Source: DL 74/2005 [anexo] art. 11 n.º 1 (vigor 1900-01-01). After granting a provisional EC approval, DGV must
send a copy of the provisional sheet to the other Member States and the Commission within one month. -/
def art11_copySentInTime (provisionalGrant sent : Date) : Bool :=
  decide (sent ≤ Law.Prazos.addMonths provisionalGrant 1)

/-- Source: DL 74/2005 [anexo] art. 11 n.º 1 a)–c) (vigor 1900-01-01). The request to the Commission must contain
the reasons for incompatibility, the safety/environment/work-safety issues and measures, and the test results. -/
def art11_requestComplete (reasons issuesAndMeasures testResults : Bool) : Bool :=
  reasons && issuesAndMeasures && testResults

/-- Source: DL 74/2005 [anexo] art. 11 n.º 2 (vigor 1900-01-01). The Commission decides within three months of
receiving the complete request. -/
def art11_commissionInTime (completeRequestReceived decided : Date) : Bool :=
  decide (decided ≤ Law.Prazos.addMonths completeRequestReceived 3)

/-- Source: DL 74/2005 [anexo] art. 11 n.º 3 (vigor 1900-01-01). If authorised, DGV issues an EC approval whose
validity may never be less than 36 months. -/
def art11_validityOk (validityMonths : Nat) : Bool :=
  decide (36 ≤ validityMonths)

/-! ## Art. 14, 15, 17 — information, safeguard, non-conformity -/

/-- Source: DL 74/2005 [anexo] art. 14 (vigor 1900-01-01). Any revocation of an EC approval, with its grounds, must
be communicated to the other Member States within one month. -/
def art14_noticeInTime (revocation notice : Date) : Bool :=
  decide (notice ≤ Law.Prazos.addMonths revocation 1)

/-- Source: DL 74/2005 [anexo] art. 15 n.º 1 (vigor 1900-01-01). For approved/marked items that seriously affect
road safety or work safety, DGV may refuse registration or prohibit sale or entry into service for at most six
months. Returns whether a measure from `start` to `stop` is within the power. -/
def art15_measureAllowed (validCoCOrMarked seriousRoadOrWorkRisk : Bool) (start stop : Date) : Bool :=
  validCoCOrMarked && seriousRoadOrWorkRisk && decide (stop ≤ Law.Prazos.addMonths start 6)

/-- Source: DL 74/2005 [anexo] art. 17 n.º 2 (vigor 1900-01-01). The approving Member State must verify conformity
as soon as possible and in any case within six months of the request. -/
def art17_verifiedInTime (request verified : Date) : Bool :=
  decide (verified ≤ Law.Prazos.addMonths request 6)

end Law.Acts.DL_74_2005.P007
