import Law.Common

/-!
# Lei 2110/1961 — Regulamento Geral das Estradas e Caminhos Municipais (batch 013)

Articles formalized (all from `[decreto]`, vigor shown by the DB as 1900-01-01):
arts. 3, 7, 9, 10, 12, 14, 15, 16, 21, 22, 25, 35, 38, 41, 46, 54, 56, 57, 58, 59, 67, 68, 71, 73.

Units: lengths in **centimetres** (`Nat`) for heights and distances, in **metres** for network
and canton lengths; time in hours, days, months or years as the article states it; money in
`Cents` (wages) or escudos (`Nat`, art. 7 revenue threshold, 2000 contos = 2 000 000 escudos).

Modelling choices and readings:
* Art. 3: «em regra» (4–8 km per cantão, 8 cantões per esquadra) is a default the câmara may depart
  from; the departure is a named `Bool` input. The esquadra count is the ceiling of cantões / 8.
* Art. 7 + art. 3: one cantoneiro per cantão, one cabo per esquadra; the chief's post may be
  omitted under § único (≤ 75 km of network *or* ordinary revenue < 2000 contos).
* Art. 9 § 1: «não tenham menos de 21 anos nem mais de 35» read as completed years 21..35 inclusive.
  The «aproximadamente, de 1 para 3» class proportion is judgment and is not decided.
* Art. 10: the § único (no 4.ª classe → no promotion) presupposes cantoneiros admitted without the
  qualification that art. 9 § 1 makes compulsory for admission; it can only bite on staff admitted
  under earlier rules. Note, not a finding. Whether the 6 months of provisional service (art. 9 § 2)
  count towards the three years is not stated; service years are an input.
* Arts. 14 s), 15 f), 16 c): 48-hour deadlines for autos. For autos lavrados by subordinates the
  chief must «do mesmo modo» follow them up in 48 h; the text does not say whether that period runs
  from the drafting of the auto or from its receipt. `autoChain_readings_differ` shows the two
  readings give different latest dates (96 h vs 48 h after drafting). Note, not a finding.
* Arts. 21/22, 25 § 1, 54 § 2 count from the entry into force of the regulamento, which the DB does
  not give (vigor shows 1900-01-01, a DB artefact): it is a parameter `eif`. Art. 38 counts from the
  publication, 1961-08-19 (DG n.º 192/1961, header of the DB row).
* Art. 58: «dentro das zonas … limitadas … por uma linha que dista do seu eixo 6 m e 4,5 m» read as
  distance from the axis strictly below the line. The visibility-zone geometry (2.º) and the
  stamps for towns are inputs (`inVisibilityZone`). Art. 58 § 1 c) refers to fence alignments set
  elsewhere in the regulamento; they are an input.
* Art. 59: the corpo subjects fences (including sebes vivas) to approval by the câmara, § 4 waives the
  licence for sebes vivas; read as lex specialis (no licence for hedges). Case 4.º (cemeteries) defers
  to special regulations: its ceiling is a parameter. Case 5.º (sebe viva) has no numeric ceiling.
* Art. 68 refers to «a faixa definida na alínea b) do artigo 79.º» and art. 71 to arts. 24 and 101,
  which are outside this batch: membership in those zones and the art. 101 procedure are inputs;
  nothing is stated about their content.
* Art. 56 § único: «sobretudo quando a largura entre fachadas … seja superior a 15 m» is emphasis
  on an obligation conditioned on technical/economic feasibility (judgment, `Bool`).

Findings: none.

Left out: the purely descriptive lists of duties in arts. 14, 15, 16 (except their decidable
deadlines, distances and deduction rules), the list of afforestation works in art. 35 corpo and
§§ 2–4 (judgment / organisational), the cartographic content of art. 38 a)–c).
-/

namespace Law.Acts.Lei_2110_1961.P013

open Law

/-! ## Art. 3 — cantões and esquadras -/

/-- Source: Lei 2110/1961 [decreto] art. 3 (vigor 1900-01-01). Regular canton length, 4 to 8 km (in metres), unless the câmara departs from the rule («em regra»). -/
def cantonLengthOk (lengthM : Nat) (departsFromRule : Bool) : Bool :=
  departsFromRule || (4000 ≤ lengthM && lengthM ≤ 8000)

/-- Source: Lei 2110/1961 [decreto] art. 3 (vigor 1900-01-01). Regular number of esquadras: groups of eight cantões (ceiling). -/
def esquadrasRegular (cantoes : Nat) : Nat := (cantoes + 7) / 8

/-- Source: Lei 2110/1961 [decreto] art. 3 § 2.º (vigor 1900-01-01). The division must be revised at least every ten years. -/
def revisionOverdue (yearsSinceLastDivision : Nat) : Bool := 10 < yearsSinceLastDivision

/-- If every canton respects the 4–8 km rule, the number of cantões of a network of `L` metres lies
between `L/8000` and `L/4000`. -/
theorem canton_count_bounds (n L : Nat) (lens : List Nat) (hn : lens.length = n)
    (hsum : lens.foldr (· + ·) 0 = L) (hok : ∀ x ∈ lens, cantonLengthOk x false = true) :
    4000 * n ≤ L ∧ L ≤ 8000 * n := by
  subst hn; subst hsum
  induction lens with
  | nil => simp
  | cons x xs ih =>
    have hx := hok x (by simp)
    simp [cantonLengthOk] at hx
    have := ih (fun y hy => hok y (by simp [hy]))
    simp only [List.length_cons, List.foldr_cons]
    omega

/-! ## Art. 7 — conservation staff -/

/-- Source: Lei 2110/1961 [decreto] art. 7 § único (vigor 1900-01-01). The chief's post may be omitted if the network does not exceed 75 km or ordinary revenue is below 2000 contos (2 000 000 escudos). -/
def chiefMayBeOmitted (networkM : Nat) (ordinaryRevenueEscudos : Nat) : Bool :=
  networkM ≤ 75000 || ordinaryRevenueEscudos < 2000000

structure Staff where
  chiefs : Nat
  cabos : Nat
  cantoneiros : Nat
  deriving Repr, DecidableEq

/-- Source: Lei 2110/1961 [decreto] art. 7 (vigor 1900-01-01). Staff: one chief (unless omitted under § único, the cabo then doing his work), one cabo per esquadra, one cantoneiro per cantão. -/
def requiredStaff (cantoes esquadras networkM revenue : Nat) (omitChief : Bool) : Staff :=
  { chiefs := if omitChief && chiefMayBeOmitted networkM revenue then 0 else 1,
    cabos := esquadras,
    cantoneiros := cantoes }

/-- With the regular 4–8 km cantões and 8-canton esquadras, a network of at most 75 km (the art. 7
§ único threshold) needs at most 18 cantoneiros and 3 cabos. -/
theorem small_network_staff (n L : Nat) (hL : L ≤ 75000) (h : 4000 * n ≤ L) :
    (requiredStaff n (esquadrasRegular n) L 0 true).cantoneiros ≤ 18 ∧
    (requiredStaff n (esquadrasRegular n) L 0 true).cabos ≤ 3 ∧
    (requiredStaff n (esquadrasRegular n) L 0 true).chiefs = 0 := by
  simp [requiredStaff, esquadrasRegular, chiefMayBeOmitted]
  omega

/-! ## Art. 9 — admission of cantoneiros -/

/-- Source: Lei 2110/1961 [decreto] art. 9 § 1.º (vigor 1900-01-01). Admission: 4.ª classe (or equivalent) and age 21 to 35. -/
def admissible (hasQuartaClasse : Bool) (ageYears : Nat) : Bool :=
  hasQuartaClasse && 21 ≤ ageYears && ageYears ≤ 35

/-- Source: Lei 2110/1961 [decreto] art. 9 § 2.º (vigor 1900-01-01). Appointment becomes definitive after six months of provisional service, if the câmara recognises aptitude on a favourable report of the chief. -/
def becomesDefinitive (monthsServed : Nat) (favourableReport aptitudeRecognised : Bool) : Bool :=
  6 ≤ monthsServed && favourableReport && aptitudeRecognised

/-! ## Art. 10 — promotions -/

inductive Grade | cantoneiro2 | cantoneiro1 | cabo2 | cabo1
  deriving DecidableEq, Repr

/-- Source: Lei 2110/1961 [decreto] art. 10 regras 1.ª–3.ª e § único (vigor 1900-01-01). Whether a move from `g` to `g'` may take place. -/
def mayPromote (g g' : Grade) (yearsGoodServiceInGrade : Nat) (hasQuartaClasse zealCompetence : Bool) : Bool :=
  match g, g' with
  | .cantoneiro2, .cantoneiro1 => 3 ≤ yearsGoodServiceInGrade && hasQuartaClasse
  | .cantoneiro1, .cabo2 => zealCompetence
  | .cabo2, .cabo1 => 3 ≤ yearsGoodServiceInGrade
  | _, _ => false

/-- Reaching cabo de 1.ª classe from cantoneiro de 2.ª classe takes at least 6 years of good service
(3 + 0 + 3); rule 2.ª sets no minimum time as cantoneiro de 1.ª classe. -/
theorem min_years_to_cabo1 (y1 y2 y3 : Nat) (q z : Bool)
    (h1 : mayPromote .cantoneiro2 .cantoneiro1 y1 q z = true)
    (h3 : mayPromote .cabo2 .cabo1 y3 q z = true) : 6 ≤ y1 + y2 + y3 := by
  simp [mayPromote] at h1 h3; omega

/-! ## Art. 12 — daily subsidy -/

/-- Source: Lei 2110/1961 [decreto] art. 12 (vigor 1900-01-01). Subsidy within the cap: one third of the wage without overnight stay, half with; nothing for service on a contiguous section (§ único). -/
def subsidyAllowed (wage subsidy : Cents) (outsideOwnSection overnight contiguousSection : Bool) : Bool :=
  if subsidy = 0 then true
  else if !outsideOwnSection || contiguousSection then false
  else if overnight then 2 * subsidy ≤ wage else 3 * subsidy ≤ wage

theorem subsidy_overnight_cap_larger (w s : Cents) (hs : 0 ≤ s) :
    subsidyAllowed w s true false false = true → subsidyAllowed w s true true false = true := by
  unfold Cents at *
  intro h
  by_cases h0 : s = 0
  · simp [subsidyAllowed, h0]
  · simp [subsidyAllowed, h0] at h ⊢
    exact Int.le_trans (Int.mul_le_mul_of_nonneg_right (by decide : (2:Int) ≤ 3) hs) h

/-! ## Arts. 14, 15, 16 — duties with decidable content -/

/-- Source: Lei 2110/1961 [decreto] art. 16 c) (vigor 1900-01-01). Also art. 15 f): an auto drafted by a cantoneiro (or cabo) must be sent within 48 hours. -/
def autoSentInTime (hoursAfterDrafting : Nat) : Bool := hoursAfterDrafting ≤ 48

/-- Source: Lei 2110/1961 [decreto] art. 15 f) (vigor 1900-01-01). The cabo sends his autos to the immediate superior within 48 hours. -/
def caboAutoSentInTime (hoursAfterDrafting : Nat) : Bool := autoSentInTime hoursAfterDrafting

/-- Source: Lei 2110/1961 [decreto] art. 14 s) (vigor 1900-01-01). The chief follows up autos within 48 hours; for autos drafted by subordinates the start of the period is a reading choice (`fromReceipt`). Returns the latest hour, counted from drafting. -/
def chiefFollowUpDeadline (receivedAtHour : Nat) (fromReceipt : Bool) : Nat :=
  if fromReceipt then receivedAtHour + 48 else 48

/-- The two readings of «do mesmo modo procederá» in art. 14 s) differ: an auto sent at the last
moment allowed by art. 16 c) leaves the chief 48 h under one reading and none under the other. -/
theorem autoChain_readings_differ :
    autoSentInTime 48 = true ∧ chiefFollowUpDeadline 48 true = 96 ∧ chiefFollowUpDeadline 48 false = 48 := by
  decide

/-- Source: Lei 2110/1961 [decreto] art. 14 l) (vigor 1900-01-01). Sale notices posted at least eight days before the auction. -/
def saleNoticeInTime (daysBeforeAuction : Nat) : Bool := 8 ≤ daysBeforeAuction

/-- Source: Lei 2110/1961 [decreto] art. 14 § único (vigor 1900-01-01). Above 50 km of network the câmara shall seek to provide the chief with transport. -/
def transportDutyApplies (networkM : Nat) : Bool := 50000 < networkM

/-- Source: Lei 2110/1961 [decreto] art. 16 f) (vigor 1900-01-01). The bastão is placed on the right-hand berma, no more than 50 m from the work place. -/
def bastaoWellPlaced (rightSide : Bool) (distanceCm : Nat) : Bool := rightSide && distanceCm ≤ 5000

/-- Source: Lei 2110/1961 [decreto] art. 15 h) (vigor 1900-01-01). Also art. 16 e): a deduction for an article damaged (or, for cantoneiros, lost) through negligence is due, within the legal non-attachable limit (an input). -/
def deductionThisPayment (negligent : Bool) (value instalment protectedWageLimit wage : Cents) : Cents :=
  if negligent then min (min value instalment) (max 0 (wage - protectedWageLimit)) else 0

theorem deduction_respects_protection (n : Bool) (v i p w : Cents) (hv : 0 ≤ v) (hi : 0 ≤ i) :
    deductionThisPayment n v i p w ≤ max 0 (w - p) ∧ 0 ≤ deductionThisPayment n v i p w := by
  unfold Cents at *
  cases n <;> simp [deductionThisPayment] <;> omega

/-! ## Arts. 21–22 — armbands and uniforms -/

/-- Three years after a date (anniversary). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Source: Lei 2110/1961 [decreto] art. 21 (vigor 1900-01-01). During the first three years from entry into force only armbands are compulsory. -/
def onlyArmbandsRequired (eif today : Date) : Bool := decide (today < plusYears eif 3)

/-- Source: Lei 2110/1961 [decreto] art. 22 (vigor 1900-01-01). After those three years the uniform is compulsory in service. -/
def uniformRequired (eif today : Date) : Bool := decide (plusYears eif 3 ≤ today)

theorem armband_uniform_partition (eif t : Date) :
    onlyArmbandsRequired eif t = !uniformRequired eif t := by
  unfold onlyArmbandsRequired uniformRequired
  by_cases h : plusYears eif 3 ≤ t
  · have : ¬ t < plusYears eif 3 := by
      show ¬ t.key < (plusYears eif 3).key
      have : (plusYears eif 3).key ≤ t.key := h
      omega
    simp [h, this]
  · have : t < plusYears eif 3 := by
      show t.key < (plusYears eif 3).key
      have : ¬ (plusYears eif 3).key ≤ t.key := h
      omega
    simp [h, this]

/-- Source: Lei 2110/1961 [decreto] art. 22 § 1.º (vigor 1900-01-01). The staff share of uniform cost is at most half; raincoats, insignia and carrying accessories are wholly borne by the municipality. -/
def staffShareOk (exemptItem : Bool) (cost staffShare : Cents) : Bool :=
  if exemptItem then staffShare = 0 else decide (0 ≤ staffShare ∧ 2 * staffShare ≤ cost)

/-! ## Art. 25 — trees within the road zone -/

inductive TreeClaimForum | camara | courts
  deriving DecidableEq, Repr

/-- Source: Lei 2110/1961 [decreto] art. 25 § 1.º (vigor 1900-01-01). Ownership of existing trees (presumed municipal) can be proved before the câmara within two years of entry into force; afterwards only in court. -/
def treeClaimForum (eif claimDate : Date) : TreeClaimForum :=
  if claimDate < plusYears eif 2 then .camara else .courts

/-- Source: Lei 2110/1961 [decreto] art. 25 § 2.º (vigor 1900-01-01). The câmara may block felling only by paying the fair value. -/
def fellingBlocked (camaraOpposes : Bool) (fairValuePaid : Bool) : Bool := camaraOpposes && fairValuePaid

/-! ## Art. 35 — tree placement -/

/-- Source: Lei 2110/1961 [decreto] art. 35 § 1.º (vigor 1900-01-01). Trees at least 1 m from the outer edge of the berma plus the width of the valeta, if any. -/
def treePlacementOk (distFromBermaEdgeCm valetaWidthCm : Nat) : Bool :=
  100 + valetaWidthCm ≤ distFromBermaEdgeCm

/-! ## Art. 38 — municipal road map -/

/-- Publication of the regulamento (DG n.º 192/1961, 1961-08-19). -/
def publication : Date := ⟨1961, 8, 19⟩

/-- Source: Lei 2110/1961 [decreto] art. 38 (vigor 1900-01-01). The 1:25 000 map is due within one year of publication. -/
def mapDeadline : Date := plusYears publication 1

/-- Source: Lei 2110/1961 [decreto] art. 38 (vigor 1900-01-01). Map scale denominator. -/
def mapScale : Nat := 25000

theorem mapDeadline_value : mapDeadline = ⟨1962, 8, 19⟩ := rfl

/-! ## Art. 41 — stray animals and objects -/

inductive StrayOutcome | returnedAgainstFineAndCosts | policeUnderCivilCode
  deriving DecidableEq, Repr

/-- Source: Lei 2110/1961 [decreto] art. 41 §§ 1.º–2.º (vigor 1900-01-01). Return to an owner who is known or appears within three days and does not abandon; otherwise referral to the police. -/
def strayOutcome (ownerKnown : Bool) (daysToAppear : Option Nat) (prefersAbandon : Bool) : StrayOutcome :=
  let appears := ownerKnown || (match daysToAppear with | some d => d ≤ 3 | none => false)
  if appears && !prefersAbandon then .returnedAgainstFineAndCosts else .policeUnderCivilCode

/-! ## Art. 46 — façades and awnings -/

/-- Source: Lei 2110/1961 [decreto] art. 46 (vigor 1900-01-01). Outward-opening doors/windows and protruding bodies that may obstruct traffic are forbidden. -/
def facadeOk (opensOutward obstructingProjection : Bool) : Bool := !opensOutward && !obstructingProjection

/-- Source: Lei 2110/1961 [decreto] art. 46 § único (vigor 1900-01-01). Awnings: only with a pavement or valeta, not beyond the berma edge, clearance at least 2 m. -/
def awningAdmissible (pavementOrValeta beyondBermaEdge : Bool) (clearanceCm : Nat) : Bool :=
  pavementOrValeta && !beyondBermaEdge && 200 ≤ clearanceCm

/-! ## Art. 54 — poles -/

inductive Spot | plataforma | valeta | restOfZone
  deriving DecidableEq, Repr

/-- Source: Lei 2110/1961 [decreto] art. 54 corpo e § 1.º (vigor 1900-01-01). Poles never on the plataforma or valeta; elsewhere in the zone only if authorised. -/
def poleAllowed (s : Spot) (authorised : Bool) : Bool :=
  match s with
  | .restOfZone => authorised
  | _ => false

/-- Source: Lei 2110/1961 [decreto] art. 54 § 2.º (vigor 1900-01-01). Existing poles on the plataforma or valeta must be moved within two years of entry into force. -/
def poleRelocationDeadline (eif : Date) : Date := plusYears eif 2

/-! ## Art. 56 — underground pipes -/

/-- Source: Lei 2110/1961 [decreto] art. 56 corpo (vigor 1900-01-01). Pipes go outside the carriageway whenever possible. -/
def pipeLocationOk (underCarriageway outsidePossible : Bool) : Bool := !underCarriageway || !outsidePossible

/-- Source: Lei 2110/1961 [decreto] art. 56 § único (vigor 1900-01-01). Two pipes, one each side, when technically and economically feasible; especially stressed above 15 m between façades. -/
def twoPipesExpected (feasible : Bool) (_facadeGapCm : Nat) : Bool := feasible

/-- Source: Lei 2110/1961 [decreto] art. 56 § único (vigor 1900-01-01). The emphasised case: façade gap above 15 m. -/
def twoPipesEmphasised (feasible : Bool) (facadeGapCm : Nat) : Bool := feasible && 1500 < facadeGapCm

/-! ## Art. 57 — overhead crossings -/

/-- Source: Lei 2110/1961 [decreto] art. 57 (vigor 1900-01-01). New or rebuilt crossings at least 5 m above the pavement. -/
def crossingHeightOk (heightCm : Nat) : Bool := 500 ≤ heightCm

/-- Source: Lei 2110/1961 [decreto] art. 57 (vigor 1900-01-01). An existing lower crossing may be ordered raised, at the câmara's expense, when it harms traffic. -/
def mayOrderRaise (heightCm : Nat) (harmsTraffic : Bool) : Bool := !crossingHeightOk heightCm && harmsTraffic

/-! ## Art. 58 — non aedificandi -/

inductive RoadKind | estrada | caminho
  deriving DecidableEq, Repr

/-- Source: Lei 2110/1961 [decreto] art. 58 1.º (vigor 1900-01-01). Base half-width of the non aedificandi zone from the axis: 6 m (estradas), 4,5 m (caminhos). -/
def baseHalfWidthCm : RoadKind → Nat
  | .estrada => 600
  | .caminho => 450

/-- Source: Lei 2110/1961 [decreto] art. 58 1.º (vigor 1900-01-01). Maximum enlargement by the câmara: 8 m (estradas), 6 m (caminhos). -/
def maxHalfWidthCm : RoadKind → Nat
  | .estrada => 800
  | .caminho => 600

/-- Source: Lei 2110/1961 [decreto] art. 58 1.º (vigor 1900-01-01). Effective half-width: the câmara's enlargement, if any, clamped to [base, max]. -/
def halfWidthCm (k : RoadKind) (enlargedTo : Option Nat) : Nat :=
  match enlargedTo with
  | none => baseHalfWidthCm k
  | some w => min (max w (baseHalfWidthCm k)) (maxHalfWidthCm k)

structure Exceptions where
  isFence : Bool
  urbanPlanApproved : Bool
  simpleAgriculturalAuthorised : Bool
  respectsFenceAlignment : Bool
  steepSlopeRegulation : Bool

/-- Source: Lei 2110/1961 [decreto] art. 58 § 1.º (vigor 1900-01-01). Exceptions a)–d). -/
def excepted (e : Exceptions) : Bool :=
  e.isFence || e.urbanPlanApproved || (e.simpleAgriculturalAuthorised && e.respectsFenceAlignment)
    || e.steepSlopeRegulation

/-- Source: Lei 2110/1961 [decreto] art. 58 1.º e 2.º (vigor 1900-01-01). Construction forbidden inside the non aedificandi zone or a visibility zone, save the § 1.º exceptions. -/
def constructionForbidden (k : RoadKind) (enlargedTo : Option Nat) (distFromAxisCm : Nat)
    (inVisibilityZone : Bool) (e : Exceptions) : Bool :=
  (decide (distFromAxisCm < halfWidthCm k enlargedTo) || inVisibilityZone) && !excepted e

/-- Source: Lei 2110/1961 [decreto] art. 58 § 2.º (vigor 1900-01-01). No trees or shrubs that may impair visibility in visibility zones. -/
def plantingForbidden (inVisibilityZone mayImpairVisibility : Bool) : Bool :=
  inVisibilityZone && mayImpairVisibility

theorem halfWidth_bounds (k : RoadKind) (o : Option Nat) :
    baseHalfWidthCm k ≤ halfWidthCm k o ∧ halfWidthCm k o ≤ maxHalfWidthCm k := by
  cases k <;> cases o <;> simp [halfWidthCm, baseHalfWidthCm, maxHalfWidthCm] <;> omega

/-! ## Art. 59 — fences -/

inductive FenceCase | ordinary | retainingWall | garden | specialBuilding | cemetery | hedge
  deriving DecidableEq, Repr

/-- Source: Lei 2110/1961 [decreto] art. 59 corpo, 1.º–5.º (vigor 1900-01-01). Ceiling for a non-open fence, in cm above the berma (retaining wall: above the uphill ground; cemetery: special rules; hedge: none). `none` = no numeric ceiling. -/
def fenceCeilingCm (c : FenceCase) (cemeteryCeiling : Nat) (gardenDeparture : Bool) : Option Nat :=
  match c with
  | .ordinary => some 120
  | .retainingWall => some 50
  | .garden => if gardenDeparture then none else some 200
  | .specialBuilding => some 250
  | .cemetery => some cemeteryCeiling
  | .hedge => some 120

/-- Source: Lei 2110/1961 [decreto] art. 59 5.º (vigor 1900-01-01). A hedge may exceed 1,20 m if advisable for embellishment and harmless. -/
def fenceHeightOk (c : FenceCase) (heightCm cemeteryCeiling : Nat) (gardenDeparture hedgeHarmlessEmbellishment open_ : Bool) : Bool :=
  open_ || (c = .hedge && hedgeHarmlessEmbellishment) ||
  match fenceCeilingCm c cemeteryCeiling gardenDeparture with
  | none => true
  | some m => heightCm ≤ m

/-- Source: Lei 2110/1961 [decreto] art. 59 § 1.º (vigor 1900-01-01). Open guards on walls: at least 50 % open surface. -/
def guardOpenEnough (openArea totalArea : Nat) : Bool := totalArea ≤ 2 * openArea

/-- Source: Lei 2110/1961 [decreto] art. 59 § 3.º (vigor 1900-01-01). Barbed wire only from 2 m above the berma, unless authorised for wild-cattle areas; no glass on wall tops. -/
def barbedWireOk (lowestWireCm : Nat) (wildCattleAuthorised : Bool) : Bool :=
  wildCattleAuthorised || 200 ≤ lowestWireCm

/-- Source: Lei 2110/1961 [decreto] art. 59 § 2.º (vigor 1900-01-01). Owners must remove demolition materials within fifteen days, else the câmara may dispose of them; demolition cost cannot be charged. -/
def camaraMayDisposeMaterials (daysSinceDemolition : Nat) (removed : Bool) : Bool :=
  !removed && 15 < daysSinceDemolition

/-- Source: Lei 2110/1961 [decreto] art. 59 § 4.º (vigor 1900-01-01). Hedges need no licence. -/
def licenceNeeded (c : FenceCase) : Bool := c != .hedge

/-- Barbed wire laid at the crown of any fence kept within the ordinary 1,20 m ceiling is never
allowed (outside wild-cattle areas). -/
theorem no_barbed_wire_on_ordinary_fence (h : Nat) (hh : h ≤ 120) : barbedWireOk h false = false := by
  simp [barbedWireOk]; omega

/-! ## Art. 67 — fuel stations -/

/-- Source: Lei 2110/1961 [decreto] art. 67 (vigor 1900-01-01). Allowed only if vehicles must leave the plataforma, onto lay-bys separated by an island at least 0,50 m wide. -/
def fuelStationAllowed (vehiclesLeavePlataforma : Bool) (islandWidthCm : Nat) : Bool :=
  vehiclesLeavePlataforma && 50 ≤ islandWidthCm

/-! ## Art. 68 — advertising -/

/-- Source: Lei 2110/1961 [decreto] art. 68 § 1.º (vigor 1900-01-01). An ad is isolated if independent of constructions or exceeding their outline. -/
def isolated (independent exceedsOutline : Bool) : Bool := independent || exceedsOutline

/-- Source: Lei 2110/1961 [decreto] art. 68 2.º (vigor 1900-01-01). Minimum distance of an isolated ad from the zone limit: 25 m (estradas), 20 m (caminhos); 50 m within 100 m (along the axis) of a junction. -/
def minAdDistanceCm (k : RoadKind) (alongAxisFromJunctionCm : Option Nat) : Nat :=
  match alongAxisFromJunctionCm with
  | some a => if a ≤ 10000 then 5000 else (match k with | .estrada => 2500 | .caminho => 2000)
  | none => match k with | .estrada => 2500 | .caminho => 2000

/-- Source: Lei 2110/1961 [decreto] art. 68 1.º–3.º (vigor 1900-01-01). Licence may be granted only if aesthetically acceptable, not dangerous, and (for isolated ads not of public interest) outside the distance band. -/
def adLicensable (inFaixa79b aestheticallyOk dangerous isolatedAd publicInterest : Bool)
    (k : RoadKind) (junction : Option Nat) (distFromZoneLimitCm : Nat) : Bool :=
  inFaixa79b && aestheticallyOk && !dangerous &&
  (!isolatedAd || publicInterest || decide (minAdDistanceCm k junction ≤ distFromZoneLimitCm))

/-- Source: Lei 2110/1961 [decreto] art. 68 § 2.º (vigor 1900-01-01). Failure to carry out notified maintenance within the time fixed leads to removal and loss of materials. -/
def adRemoved (notified completedInTime : Bool) : Bool := notified && !completedInTime

theorem junction_distance_dominates (k : RoadKind) (j : Option Nat) :
    minAdDistanceCm k none ≤ minAdDistanceCm k j := by
  cases k <;> cases j <;> simp [minAdDistanceCm] <;> split <;> omega

/-! ## Art. 71 — frontagers' duties -/

/-- Source: Lei 2110/1961 [decreto] art. 71 4.º (vigor 1900-01-01). Side-trimming window: 1 April to 15 May. -/
def inTrimWindow (d : Date) : Bool :=
  decide ((d.m = 4) ∨ (d.m = 5 ∧ d.d ≤ 15))

/-- Source: Lei 2110/1961 [decreto] art. 71 5.º (vigor 1900-01-01). Top-cutting window: 1 October to 31 December, to at most 1,50 m. -/
def inTopCutWindow (d : Date) : Bool := decide (10 ≤ d.m ∧ d.m ≤ 12)

/-- Source: Lei 2110/1961 [decreto] art. 71 5.º (vigor 1900-01-01). Height after top cutting at most 1,50 m. -/
def topCutHeightOk (heightCm : Nat) : Bool := heightCm ≤ 150

/-- Source: Lei 2110/1961 [decreto] art. 71 4.º (vigor 1900-01-01). Fallen leaves and branches removed within 48 hours. -/
def debrisRemovedInTime (hours : Nat) : Bool := hours ≤ 48

/-- Source: Lei 2110/1961 [decreto] art. 71 § único (vigor 1900-01-01). After summons and the time fixed, the câmara's staff do the work at the frontager's cost (procedure of art. 101, an input). -/
def camaraActsAtOwnerCost (summoned doneInTime : Bool) : Bool := summoned && !doneInTime

theorem trim_and_topcut_windows_disjoint (d : Date) :
    !(inTrimWindow d && inTopCutWindow d) := by
  simp [inTrimWindow, inTopCutWindow]; omega

/-! ## Art. 73 — paving in front of buildings -/

/-- Source: Lei 2110/1961 [decreto] art. 73 corpo e § 1.º (vigor 1900-01-01). Width (cm, from the berma edge) the owner must pave outside entrances: all of it up to 2 m, at least 2 m beyond (more may be dispensed). -/
def pavingWidthRequiredCm (distBermaToFacadeCm : Nat) (atEntrance : Bool) : Nat :=
  if atEntrance || distBermaToFacadeCm ≤ 200 then distBermaToFacadeCm else 200

theorem paving_capped_outside_entrances (d : Nat) : pavingWidthRequiredCm d false ≤ 200 := by
  simp [pavingWidthRequiredCm]; split <;> omega

end Law.Acts.Lei_2110_1961.P013
