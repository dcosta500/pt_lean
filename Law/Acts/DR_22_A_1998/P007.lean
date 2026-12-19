import Law.Common

/-!
# DR 22-A/1998 (Regulamento de Sinalização do Trânsito), batch 007

Articles formalized:
* [decreto] art. 3 — transitional validity of non-conforming signs (deadline 2002-01-01, ban on new
  non-conforming signs from 1999-01-01).
* [anexo] art. 1 n.ºs 2–4 — decoration / advertising / confusable objects and the 250–1 250 € coima.
* [anexo] art. 3 — who may install signs, emergency placement, 700–3 500 € coima (subsidiary).
* [anexo] art. 4 f) and art. 38-A — "estabelecimento de dimensão significativa" (≥ 1 000 workers or
  annual transport movement > 100 M€) and the conditions for the economic direction sign.
* [anexo] art. 13 — lateral clearance (50 cm), minimum heights (150 / 220 / 550 cm), complementary-sign
  exemption, signs and panels per support.
* [anexo] art. 22 — B1 distance ceilings (50 m / 25 m), B7–B9 window (150–300 m), pre-notice of B1/B2,
  B3/B8/B9 usable only on a road meeting a B1/B2 road.
* [anexo] art. 23, 26, 29, 65, 76 — coima frames for yield signs, prohibition signs, obligation signs,
  road markings and light signals.
* [anexo] art. 24 — the quantitative prohibition signs (C3d, C5–C10, C13), C4e and the overtaking signs
  C14a / C14c. The purely descriptive meanings of the other signs are not encoded.
* [anexo] art. 55 — where each tourist-cultural sign may be used; ≤ 2 cultural signs per direction per
  intersection; T1a only on motorways, segment > 15 km, spacing ≥ 5 km.
* [anexo] art. 62 — stopping / parking marks: what each forbids, colours, the 1,0 m accessibility symbol.
* [anexo] art. 75 — light-signal heights (2,4–3,5 m at the side, 5,0 m overhead; 1,8–2,2 m for
  pedestrians and cyclists) and the order of lights.
* [anexo] art. 79 — when a temporary-signalling project is required.
* [anexo] art. 80 — minimum contractual penalty on the contractor (escudos, as in the DB text).
* [anexo] art. 86 — degressive speed limits in 20 km/h steps, motorway floor 60 km/h, when overtaking
  must be prohibited.
* [anexo] art. 87 — residual carriageway width (5,8 m / 4,6 m), taper ≤ 1/10, M19 design speeds.
* [anexo] art. 96 — distances for temporary signalling (600/400 m, reductions to 150/30 m,
  speed sign ≤ 400/300 m, final sign 100 m, ≤ 2 signs grouped, height ≥ 80 cm).

Triaged: [anexo] art. 95 (`data-gap`): the speed/distance table survives in the DB only as the
garbled line "V  100 km - 250 m." (the comparison signs and the other rows are lost).

Modelling choices:
* Money in cents (`Cents`), lengths in centimetres or metres as stated, speeds in km/h.
* Judgment inputs ("absoluta impossibilidade", "casos excepcionais devidamente justificados",
  "natureza e extensão o justifiquem", "relevante interesse para a economia nacional") are `Bool`s.
* "se sanção mais grave não for aplicável" (art. 3) and "Se outra sanção não estiver prevista no Código
  da Estrada" (art. 26, 29) are `Bool` inputs; the Código is not consulted here.
* Art. 96 b): "colocado à distância de 600 m ou 400 m" and "reduzida para 150 m / 30 m" are read as
  exact distances (`firstAdvanceOk`).
* Art. 80 is the 1998 text in escudos (vigor 1900-01-01 in the DB); amounts are kept in escudos and
  not converted. The penalty is due per obligation breached.

Theorems / notes (no findings):
* `frames_ratio_five`: every coima frame in this batch has max = 5 × min.
* `significant_defs_agree`: art. 4 f) and art. 38-A n.º 3 give the same test. Note: art. 4 f) carries
  the words "mediante requerimento da entidade interessada" inside a definition — a drafting slip that
  changes nothing (the request requirement is in art. 38-A n.º 1).
* `minHeight_ge_150`, `minHeight_eq_nested`: art. 13 n.º 8 cases overlap (e.g. inside a locality and
  over the road); taking the strictest is the same as the 550 > 220 > 150 nesting.
* `temp_height_below_permanent`: art. 96 g) (80 cm) is below every art. 13 n.º 8 minimum — the
  temporary-signalling chapter is a special rule, not a conflict.
* `ped_vehicle_light_bands_disjoint`: the pedestrian/cyclist band (1,8–2,2 m) never meets the side
  vehicle band (2,4–3,5 m), consistent with art. 75 n.º 9.
* `m17_two_frames`, `m12_no_frame`: in art. 65, M17 in lanes delimited by continuous lines is listed
  both in b) (60–300 €) and c) (30–150 €); lex specialis (b) is the qualified case) resolves it. M12,
  M12a and M14b appear in no paragraph of art. 65; whether another provision sanctions them was not
  checked, so this is a note, not a finding.
* `parking_sign_mark_same_frame`: parking bans by sign (C15/C16) and by mark (M13/M14a) carry the same
  30–150 € frame.
* `m19_motorway_matches_floor`: art. 87 n.º 6 (M19 design speed 60 km/h on motorways) equals the
  art. 86 n.º 4 motorway floor.
* `standard_distances_ordered`, `reduced_allows_misorder`: with the standard art. 96 b) distances any
  speed sign compliant with c) is downstream of the first advance sign; with the reduced 150 / 30 m
  distances c) alone no longer guarantees that, so the ordering rests on a) only.
* `degressive_strict`: a compliant degressive chain is strictly decreasing.
* `old_sign_valid_after_deadline` ([decreto] art. 3): n.º 1 keeps a non-conforming sign valid until
  replaced, even after the 2002 deadline; the deadline has no stated consequence (a spent
  transitional rule, noted only).
* Art. 95 n.º 2 b) says distances may be reduced "até ao limite máximo de 30 m": a floor phrased as a
  maximum — drafting slip, noted only (article triaged).

Left out: art. 13 n.ºs 1–3, 6–7 (visibility, orientation, I8 panel colour — judgment/organisational);
art. 55 n.ºs 6, 8 (continuity, authorisation procedure); art. 62 n.º 2 (time/vehicle limits come from
vertical signs); art. 75 n.ºs 1–3, 5 (placement by visibility); art. 79 n.º 3 (ANSR may ask for the
project); art. 87 n.ºs 1–3 (judgment); art. 96 a), d) (ordering/proximity principles).
-/

namespace Law.Acts.DR_22_A_1998.P007

open Law

/-- A coima frame (minimum, maximum) in cents. -/
structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-! ## [decreto] art. 3 — transition -/

/-- Source: DR 22-A/1998 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Replacement of non-conforming signs "até ao dia 1 de Janeiro de 2002". -/
def replacementDeadline : Date := ⟨2002, 1, 1⟩

/-- Source: DR 22-A/1998 [decreto] art. 3 n.º 2 (vigor 1900-01-01). From 1999-01-01 no new non-conforming signs. -/
def newSignBanFrom : Date := ⟨1999, 1, 1⟩

/-- Source: DR 22-A/1998 [decreto] art. 3 n.º 1 (vigor 1900-01-01). A non-conforming sign stays valid until replaced (no date condition). -/
def oldSignValid (_today : Date) (replaced : Bool) : Bool := !replaced

/-- Source: DR 22-A/1998 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Replacement is overdue after the deadline day. -/
def replacementOverdue (today : Date) (replaced : Bool) : Bool :=
  !replaced && decide (replacementDeadline < today)

/-- Source: DR 22-A/1998 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Placing a new sign is lawful if it conforms or was placed before 1999-01-01. -/
def newPlacementLawful (placed : Date) (conforms : Bool) : Bool :=
  conforms || decide (placed < newSignBanFrom)

/-- Missing the 2002 deadline does not invalidate the old sign. -/
theorem old_sign_valid_after_deadline (t : Date) :
    replacementOverdue t false = true → oldSignValid t false = true := by
  intro _; rfl

/-! ## [anexo] art. 1 -/

/-- Source: DR 22-A/1998 [anexo] art. 1 n.º 4 (vigor 2020-04-19). "coima de (euro) 250 a (euro) 1 250". -/
def art1Frame : Frame := ⟨25000, 125000⟩

/-- Source: DR 22-A/1998 [anexo] art. 1 n.º 2 (vigor 2020-04-19). Infringement of n.º 2 (decoration/advertising) or n.º 3 (confusable or obstructing objects). -/
def art1Infringes (decorationOrAdvert confusableOrObstructing : Bool) : Bool :=
  decorationOrAdvert || confusableOrObstructing

/-- Source: DR 22-A/1998 [anexo] art. 1 n.º 4 (vigor 2020-04-19). Coima for infringing n.ºs 2 and 3. -/
def art1Coima (decorationOrAdvert confusableOrObstructing : Bool) : Option Frame :=
  if art1Infringes decorationOrAdvert confusableOrObstructing then some art1Frame else none

/-! ## [anexo] art. 3 -/

inductive Installer
  | competentSignalling   -- entity competent for signalling
  | authorised            -- authorised by that entity
  | enforcement           -- entity competent for traffic enforcement
  | other
  deriving DecidableEq, Repr

/-- Source: DR 22-A/1998 [anexo] art. 3 n.º 1 (vigor 2020-04-19). Installation lawful by the competent entity, with its authorisation, or (n.º 2) by enforcement in an emergency. -/
def installLawful : Installer → Bool → Bool
  | .competentSignalling, _ => true
  | .authorised, _ => true
  | .enforcement, emergency => emergency
  | .other, _ => false

/-- Source: DR 22-A/1998 [anexo] art. 3 n.º 3 (vigor 2020-04-19). "coima de (euro) 700 a (euro) 3 500, se sanção mais grave não for aplicável". -/
def art3Coima (who : Installer) (emergency graverApplies : Bool) : Option Frame :=
  if installLawful who emergency then none
  else if graverApplies then none
  else some ⟨70000, 350000⟩

/-! ## [anexo] art. 4 f) and art. 38-A -/

/-- 100 000 000 € in cents. -/
def transportThreshold : Cents := 10000000000

/-- Source: DR 22-A/1998 [anexo] art. 4 f) (vigor 2020-04-19). At least 1 000 workers or annual transport movement over (euro) 100 000 000. -/
def significantArt4 (workers : Nat) (annualTransport : Cents) : Bool :=
  decide (1000 ≤ workers) || decide (transportThreshold < annualTransport)

/-- Source: DR 22-A/1998 [anexo] art. 38-A n.º 3 (vigor 2003-07-01). "pelo menos mil trabalhadores" or transport movement "superior a 100 milhões de euros". -/
def significant38A (workers : Nat) (annualTransport : Cents) : Bool :=
  decide (workers ≥ 1000) || decide (annualTransport > 100000000 * 100)

theorem significant_defs_agree (w : Nat) (t : Cents) : significantArt4 w t = significant38A w t := by
  simp [significantArt4, significant38A, transportThreshold, GE.ge, GT.gt]

structure EconSignCase where
  requested : Bool            -- requerimento da entidade interessada
  jointOrder : Bool           -- despacho conjunto of the three ministers
  adjacentRoad : Bool         -- locais de via pública adjacentes
  usefulIndication : Bool     -- mostre-se aconselhável dar indicações úteis
  nationalInterest : Bool     -- relevante interesse para a economia nacional
  trafficJustifies : Bool     -- volume or predominantly distant origins
  workers : Nat
  annualTransport : Cents

/-- Source: DR 22-A/1998 [anexo] art. 38-A n.º 1 (vigor 2003-07-01). Economic direction sign: request, joint order, adjacency, and (n.º 2) significant size, national interest and traffic. -/
def econSignAllowed (c : EconSignCase) : Bool :=
  c.requested && c.jointOrder && c.adjacentRoad && c.usefulIndication &&
  significant38A c.workers c.annualTransport && c.nationalInterest && c.trafficJustifies

/-! ## [anexo] art. 13 — placement of vertical signs -/

structure SignPos where
  insideLocality : Bool
  atIntersection : Bool       -- cruzamentos, entroncamentos ou rotundas
  overPedestrian : Bool       -- sobre passeios ou vias destinadas a peões
  overRoad : Bool             -- sinais colocados sobre a via

/-- Source: DR 22-A/1998 [anexo] art. 13 n.º 8 (vigor 2020-04-19). Minimum height in cm: the strictest applicable of a) 150 outside localities, b) 220, c) 550 over the road. -/
def minHeightCm (p : SignPos) : Nat :=
  max (if p.overRoad then 550 else 0)
    (max (if p.insideLocality || p.atIntersection || p.overPedestrian then 220 else 0)
         (if p.insideLocality then 0 else 150))

theorem minHeight_eq_nested (p : SignPos) :
    minHeightCm p = if p.overRoad then 550
      else if p.insideLocality || p.atIntersection || p.overPedestrian then 220 else 150 := by
  cases h1 : p.overRoad <;> cases h2 : p.insideLocality <;> cases h3 : p.atIntersection <;>
    cases h4 : p.overPedestrian <;> simp [minHeightCm, h1, h2, h3, h4]

theorem minHeight_ge_150 (p : SignPos) : 150 ≤ minHeightCm p := by
  rw [minHeight_eq_nested]; split <;> (try split) <;> omega

inductive SignRole
  | regular
  | complementary
  | complementaryO6D3a   -- O6a, O6b, D3a
  deriving DecidableEq, Repr

/-- Source: DR 22-A/1998 [anexo] art. 13 n.º 9 (vigor 2020-04-19). Complementary signs are exempt from n.º 8, except O6a, O6b and D3a (≥ 150 cm). -/
def heightReqCm : SignRole → SignPos → Option Nat
  | .regular, p => some (minHeightCm p)
  | .complementary, _ => none
  | .complementaryO6D3a, _ => some 150

/-- Source: DR 22-A/1998 [anexo] art. 13 n.º 4 (vigor 2020-04-19). Lateral clearance ≥ 50 cm; inside localities save absolute impossibility, outside (n.º 5) also beyond the verge. -/
def clearanceOk (insideLocality impossible beyondVerge : Bool) (cm : Nat) : Bool :=
  if insideLocality then impossible || decide (50 ≤ cm)
  else beyondVerge && decide (50 ≤ cm)

inductive SupportKind | ordinary | direction | d6OrH1a
  deriving DecidableEq, Repr

/-- Source: DR 22-A/1998 [anexo] art. 13 n.º 10 (vigor 2020-04-19). At most two signs and two panels per support; direction signs exempt; D6/H1a up to four panels. -/
def supportOk : SupportKind → Nat → Nat → Bool
  | .ordinary, s, p => decide (s ≤ 2) && decide (p ≤ 2)
  | .direction, _, _ => true
  | .d6OrH1a, s, p => decide (s ≤ 2) && decide (p ≤ 4)

/-! ## [anexo] art. 22, 23 — yield signs -/

/-- Source: DR 22-A/1998 [anexo] art. 22 n.º 2 (vigor 2002-08-25). B1 not further than 50 m (outside) / 25 m (inside localities) from the intersection. -/
def b1MaxDistM (insideLocality : Bool) : Nat := if insideLocality then 25 else 50

/-- Source: DR 22-A/1998 [anexo] art. 22 n.º 7 (vigor 2002-08-25). B7/B8/B9 at 150–300 m, unless the site prevents it and a distance panel is used. -/
def b789Ok (distM : Nat) (siteForbids distancePanel : Bool) : Bool :=
  (decide (150 ≤ distM) && decide (distM ≤ 300)) || (siteForbids && distancePanel)

inductive YieldSign | B1 | B2 | B3 | B4 | B5 | B6 | B7 | B8 | B9
  deriving DecidableEq, Repr

/-- Source: DR 22-A/1998 [anexo] art. 22 n.º 3 (vigor 2002-08-25). Pre-notice: B1 + panel 1a for B1 (n.º 3); B1 + panel 1b for B2 (n.º 4). -/
def preNoticePanel : YieldSign → Option String
  | .B1 => some "1a"
  | .B2 => some "1b"
  | _ => none

/-- Source: DR 22-A/1998 [anexo] art. 22 n.º 8 (vigor 2002-08-25). B3, B8, B9 only where the road meets one signed with B1 or B2. -/
def yieldSignUsable (s : YieldSign) (meetsB1B2Road : Bool) : Bool :=
  match s with
  | .B3 | .B8 | .B9 => meetsB1B2Road
  | _ => true

/-- Source: DR 22-A/1998 [anexo] art. 23 (vigor 2020-04-19). Coima: a) B1, B2 120–600 €; b) B5 60–300 €. -/
def art23Frame : YieldSign → Option Frame
  | .B1 | .B2 => some ⟨12000, 60000⟩
  | .B5 => some ⟨6000, 30000⟩
  | _ => none

/-! ## [anexo] art. 24, 26 — prohibition signs -/

/-- Source: DR 22-A/1998 [anexo] art. 24 (vigor 2021-08-25). C3d, C5, C6, C7, C8, C9: access barred when the vehicle's value (weight, axle weight, length, width, height) exceeds the one shown. -/
def exceedsSign (shown actual : Nat) : Bool := decide (shown < actual)

/-- Source: DR 22-A/1998 [anexo] art. 24 (vigor 2021-08-25). C10: following closer than the distance shown is forbidden. -/
def c10Violated (shownM gapM : Nat) : Bool := decide (gapM < shownM)

/-- Source: DR 22-A/1998 [anexo] art. 24 (vigor 2021-08-25). C13: driving faster than the speed shown is forbidden. -/
def c13Violated (shownKmh speed : Nat) : Bool := decide (shownKmh < speed)

inductive VClass
  | pedestrian | animal | animalDrawn | velocipede | moped | motorcycle | tricycle
  | quadricycle | agricultural | touristTrain | car | heavy
  deriving DecidableEq, Repr

structure RoadUser where
  cls : VClass
  cc : Nat                   -- cilindrada (cm3)
  designMaxKmh : Nat         -- velocidade em patamar
  fixedMaxKmh : Option Nat   -- velocidade máxima fixada

/-- "insuscetíveis de atingir em patamar velocidade superior a 60 km/h ou aos quais tenha sido fixada velocidade máxima igual ou inferior àquele valor". -/
def slowVehicle (u : RoadUser) : Bool :=
  decide (u.designMaxKmh ≤ 60) || (match u.fixedMaxKmh with | some v => decide (v ≤ 60) | none => false)

/-- Source: DR 22-A/1998 [anexo] art. 24 (vigor 2021-08-25). C4e: barred are pedestrians, animals, animal-drawn, velocipedes, mopeds, motorcycles/tricycles ≤ 50 cm3, quadricycles, agricultural, tourist trains, and vehicles not exceeding 60 km/h. -/
def c4eBarred (u : RoadUser) : Bool :=
  match u.cls with
  | .motorcycle | .tricycle => decide (u.cc ≤ 50) || slowVehicle u
  | .car | .heavy => slowVehicle u
  | _ => true

/-- Cliff: a car whose fixed maximum is exactly 60 km/h is barred by C4e; at 61 km/h it is not. -/
theorem c4e_cliff_60 :
    c4eBarred ⟨.car, 1000, 150, some 60⟩ = true ∧ c4eBarred ⟨.car, 1000, 150, some 61⟩ = false := by
  decide

inductive OvertakenKind | velocipede | moped2 | motorcycle2NoSidecar | other
  deriving DecidableEq, Repr

/-- Source: DR 22-A/1998 [anexo] art. 24 (vigor 2021-08-25). C14a forbids overtaking vehicles other than velocipedes, two-wheel mopeds and two-wheel motorcycles without sidecar. -/
def c14aForbids : OvertakenKind → Bool
  | .other => true
  | _ => false

/-- Source: DR 22-A/1998 [anexo] art. 24 (vigor 2021-08-25). C14c binds motorcycles, mopeds, tricycles, quadricycles and velocipedes. -/
def c14cBinds : VClass → Bool
  | .motorcycle | .moped | .tricycle | .quadricycle | .velocipede => true
  | _ => false

/-- Source: DR 22-A/1998 [anexo] art. 26 n.º 1 (vigor 2020-04-19). Prohibition signs: 60–300 €, C15/C16 30–150 €, unless the Código da Estrada provides another sanction; n.º 2 pedestrians 10–50 €. -/
def art26Frame (isC15orC16 pedestrian ceOther : Bool) : Option Frame :=
  if pedestrian then some ⟨1000, 5000⟩
  else if ceOther then none
  else if isC15orC16 then some ⟨3000, 15000⟩ else some ⟨6000, 30000⟩

/-! ## [anexo] art. 29 — obligation signs -/

/-- Source: DR 22-A/1998 [anexo] art. 29 n.º 1 (vigor 2020-04-19). Obligation signs: 60–300 €, D6/D6a 120–600 €, unless the Código provides otherwise; n.º 2 pedestrians 10–50 €. -/
def art29Frame (isD6orD6a pedestrian ceOther : Bool) : Option Frame :=
  if pedestrian then some ⟨1000, 5000⟩
  else if ceOther then none
  else if isD6orD6a then some ⟨12000, 60000⟩ else some ⟨6000, 30000⟩

/-! ## [anexo] art. 55 — tourist-cultural signs -/

inductive TCKind | region | cultural | geographic | ensemble | locality
  deriving DecidableEq, Repr

structure Road where
  nationalNetwork : Bool
  ipOrIc : Bool             -- itinerário principal ou complementar
  insideLocality : Bool

/-- Source: DR 22-A/1998 [anexo] art. 55 n.º 1 (vigor 2020-04-19). Roads where each kind may be used (n.ºs 1–5); n.º 9: classified national heritage on any national-network road. -/
def tcRoadAllowed (k : TCKind) (r : Road) (classifiedHeritage : Bool) : Bool :=
  (classifiedHeritage && r.nationalNetwork) ||
  match k with
  | .region => r.nationalNetwork
  | .cultural => r.ipOrIc
  | .geographic => true
  | .ensemble => !r.ipOrIc
  | .locality => r.insideLocality

/-- Source: DR 22-A/1998 [anexo] art. 55 n.º 2 (vigor 2020-04-19). No more than two cultural signs per direction at each intersection. -/
def culturalCountOk (n : Nat) : Bool := decide (n ≤ 2)

/-- Source: DR 22-A/1998 [anexo] art. 55 n.º 4 (vigor 2020-04-19). Circuits signed in one direction only, routes in both. -/
def ensembleDirectionsMax (isRoute : Bool) : Nat := if isRoute then 2 else 1

/-- Source: DR 22-A/1998 [anexo] art. 55 n.º 7 (vigor 2020-04-19). T1a only on motorways, segment > 15 km, at least 5 km between such signs. -/
def t1aOk (motorway : Bool) (segmentM spacingM : Nat) : Bool :=
  motorway && decide (15000 < segmentM) && decide (5000 ≤ spacingM)

/-- Without the heritage clause, no road admits both cultural (IP/IC only) and ensemble signs. -/
theorem cultural_ensemble_disjoint (r : Road) :
    ¬ (tcRoadAllowed .cultural r false = true ∧ tcRoadAllowed .ensemble r false = true) := by
  cases h : r.ipOrIc <;> simp [tcRoadAllowed, h]

/-! ## [anexo] art. 62 — parking and stopping marks -/

inductive PMark | M12 | M12a | M13 | M13a | M14 | M14a | M14b
  deriving DecidableEq, Repr

inductive Colour | yellow | white | blue
  deriving DecidableEq, Repr

/-- Source: DR 22-A/1998 [anexo] art. 62 n.º 1 (vigor 2020-04-19). Marks forbidding stopping (M12, M12a, M14a save loading). -/
def forbidsStopping : PMark → Bool
  | .M12 | .M12a | .M14a => true
  | _ => false

/-- Source: DR 22-A/1998 [anexo] art. 62 n.º 1 (vigor 2020-04-19). Marks forbidding parking (M12–M14a). -/
def forbidsParking : PMark → Bool
  | .M14b => false
  | _ => true

/-- Source: DR 22-A/1998 [anexo] art. 62 n.º 2 (vigor 2020-04-19). Bans of M12, M12a, M13, M13a, M14a may be limited in time or vehicle kind. -/
def limitable : PMark → Bool
  | .M14 | .M14b => false
  | _ => true

/-- Source: DR 22-A/1998 [anexo] art. 62 n.º 4 (vigor 2020-04-19). Allowed colours: M12–M14a yellow; n.º 5 M14b white, blue if limited/paid, yellow if reserved for disabled persons. -/
def colourAllowed (m : PMark) (c : Colour) (limitedOrPaid disabledReserved : Bool) : Bool :=
  match m, c with
  | .M14b, .white => true
  | .M14b, .blue => limitedOrPaid
  | .M14b, .yellow => disabledReserved
  | _, .yellow => true
  | _, _ => false

/-- Source: DR 22-A/1998 [anexo] art. 62 n.º 5 (vigor 2020-04-19). Accessibility symbol side "não inferior a 1,0 m". -/
def accessSymbolMinCm : Nat := 100

theorem stopping_implies_parking (m : PMark) : forbidsStopping m = true → forbidsParking m = true := by
  cases m <;> decide

/-! ## [anexo] art. 65 — road markings -/

inductive RMark
  | M1 | M2 | M3 | M6 | M6a | M7 | M7a | M8 | M8a | M9 | M9a | M10 | M10a | M11 | M11a
  | M12 | M12a | M13 | M13a | M14 | M14a | M14b | M15 | M16 | M17 | M17a | M17b | M21 | M21a
  deriving DecidableEq, Repr

structure MarkCtx where
  separatesDirections : Bool
  nearestContinuous : Bool     -- for M3
  continuousLanes : Bool       -- in lanes delimited by continuous lines (M17…)

/-- In art. 65 a): M1, M3 (nearest line continuous), M7. -/
def inA (m : RMark) (c : MarkCtx) : Bool :=
  match m with
  | .M1 | .M7 => true
  | .M3 => c.nearestContinuous
  | _ => false

/-- In art. 65 b): M7a, M8, M8a; M17, M17a, M17b in lanes delimited by continuous lines; and the a)
marks when they do not separate directions. -/
def inB (m : RMark) (c : MarkCtx) : Bool :=
  (match m with
    | .M7a | .M8 | .M8a => true
    | .M17 | .M17a | .M17b => c.continuousLanes
    | _ => false) || (inA m c && !c.separatesDirections)

/-- In art. 65 c). -/
def inC (m : RMark) (c : MarkCtx) : Bool :=
  match m with
  | .M2 | .M6 | .M6a | .M9 | .M9a | .M10 | .M10a | .M11 | .M11a | .M13 | .M13a
  | .M14 | .M14a | .M15 | .M16 | .M17 | .M21 | .M21a => true
  | .M3 => !c.nearestContinuous
  | _ => false

/-- Source: DR 22-A/1998 [anexo] art. 65 (vigor 2020-04-19). Every frame literally applicable: a) 120–600, b) 60–300, c) 30–150. -/
def art65Frames (m : RMark) (c : MarkCtx) : List Frame :=
  (if inA m c && c.separatesDirections then [⟨12000, 60000⟩] else []) ++
  (if inB m c then [⟨6000, 30000⟩] else []) ++
  (if inC m c then [⟨3000, 15000⟩] else [])

/-- M17 in lanes delimited by continuous lines is listed in both b) and c). -/
theorem m17_two_frames (s : Bool) :
    art65Frames .M17 ⟨s, false, true⟩ = [⟨6000, 30000⟩, ⟨3000, 15000⟩] := by
  cases s <;> decide

/-- M12, M12a and M14b fall in no paragraph of art. 65. -/
theorem m12_no_frame (c : MarkCtx) :
    art65Frames .M12 c = [] ∧ art65Frames .M12a c = [] ∧ art65Frames .M14b c = [] := by
  obtain ⟨a, b, d⟩ := c
  cases a <;> cases b <;> cases d <;> decide

/-- Parking bans by sign (C15/C16, art. 26) and by mark (M13/M14a, art. 65 c)) have the same frame. -/
theorem parking_sign_mark_same_frame (c : MarkCtx) :
    art26Frame true false false = some ⟨3000, 15000⟩ ∧
    art65Frames .M13 c = [⟨3000, 15000⟩] ∧ art65Frames .M14a c = [⟨3000, 15000⟩] := by
  obtain ⟨a, b, d⟩ := c
  cases a <;> cases b <;> cases d <;> decide

/-! ## [anexo] art. 75, 76 — light signals -/

/-- Source: DR 22-A/1998 [anexo] art. 75 n.º 8 (vigor 2020-04-19). Vehicle lights: 2,4–3,5 m at the side, 5,0 m overhead; n.º 4 allows lower repeaters where visibility requires. -/
def vehicleLightHeightOk (overhead repeater : Bool) (cm : Nat) : Bool :=
  if repeater then decide (cm < 240)
  else if overhead then decide (cm = 500)
  else decide (240 ≤ cm) && decide (cm ≤ 350)

/-- Source: DR 22-A/1998 [anexo] art. 75 n.º 10 (vigor 2020-04-19). Pedestrian and cyclist signals at 1,8–2,2 m. -/
def pedLightHeightOk (cm : Nat) : Bool := decide (180 ≤ cm) && decide (cm ≤ 220)

theorem ped_vehicle_light_bands_disjoint (cm : Nat) :
    ¬ (pedLightHeightOk cm = true ∧ vehicleLightHeightOk false false cm = true) := by
  simp [pedLightHeightOk, vehicleLightHeightOk]; omega

inductive Light | red | amber | green
  deriving DecidableEq, Repr

/-- Source: DR 22-A/1998 [anexo] art. 75 n.º 6 (vigor 2020-04-19). Three-light order red, amber, green (top-down, or left-right only when vertical is impossible). -/
def threeLightOrder : List Light := [.red, .amber, .green]

/-- Source: DR 22-A/1998 [anexo] art. 75 n.º 6 (vigor 2020-04-19). Horizontal arrangement allowed only when vertical is not possible. -/
def horizontalAllowed (verticalPossible : Bool) : Bool := !verticalPossible

/-- Source: DR 22-A/1998 [anexo] art. 75 n.º 7 (vigor 2020-04-19). S18: red above green. -/
def s18Order : List Light := [.red, .green]

inductive LightProv
  | a69n1a | a69n2a | a69n2cArrow | a70n1Arrow | a71n3 | a73n1b   -- a)
  | a69n1b | a69n2b | a71n1a | a71n1b | a71n1c                    -- b)
  | a74n1a                                                         -- c)
  deriving DecidableEq, Repr

/-- Source: DR 22-A/1998 [anexo] art. 76 (vigor 2020-04-19). Coima per provision infringed: a) 120–600 €, b) 60–300 €, c) 10–50 €. -/
def art76Frame : LightProv → Frame
  | .a69n1a | .a69n2a | .a69n2cArrow | .a70n1Arrow | .a71n3 | .a73n1b => ⟨12000, 60000⟩
  | .a69n1b | .a69n2b | .a71n1a | .a71n1b | .a71n1c => ⟨6000, 30000⟩
  | .a74n1a => ⟨1000, 5000⟩

/-! ## [anexo] art. 79, 80 — temporary signalling -/

/-- Source: DR 22-A/1998 [anexo] art. 79 n.º 1 (vigor 2020-04-19). Project required if works last over 30 days or their nature/extent justify it; n.º 2 waived if covered by an approved manual. -/
def projectRequired (durationDays : Nat) (natureJustifies coveredByManual : Bool) : Bool :=
  (decide (30 < durationDays) || natureJustifies) && !coveredByManual

/-- Source: DR 22-A/1998 [anexo] art. 80 n.º 2 (vigor 1900-01-01). Minimum contractual penalty in escudos: 50 000$00 plus 10 000$00 per day, per obligation breached. -/
def minPenaltyEsc (obligationsBreached daysIrregular : Nat) : Nat :=
  obligationsBreached * (50000 + 10000 * daysIrregular)

/-- Source: DR 22-A/1998 [anexo] art. 80 n.º 1 (vigor 1900-01-01). The penalty clause is mandatory when temporary signalling is the contractor's charge. -/
def penaltyClauseRequired (needsTempSignalling contractorCharged : Bool) : Bool :=
  needsTempSignalling && contractorCharged

theorem minPenalty_mono (o d d' : Nat) (h : d ≤ d') : minPenaltyEsc o d ≤ minPenaltyEsc o d' := by
  unfold minPenaltyEsc; exact Nat.mul_le_mul_left _ (by omega)

/-! ## [anexo] art. 86, 87 -/

/-- Source: DR 22-A/1998 [anexo] art. 86 n.º 3 (vigor 1900-01-01). Degressive chain: each successive maximum is 20 km/h below the previous. -/
def degressiveOk : List Nat → Bool
  | a :: b :: rest => decide (a = b + 20) && degressiveOk (b :: rest)
  | _ => true

theorem degressive_strict (a b : Nat) (rest : List Nat) :
    degressiveOk (a :: b :: rest) = true → b < a := by
  simp [degressiveOk]; omega

/-- Source: DR 22-A/1998 [anexo] art. 86 n.º 4 (vigor 1900-01-01). On motorways no maximum below 60 km/h save justified exceptional cases. -/
def motorwayLimitOk (motorway exceptional : Bool) (limit : Nat) : Bool :=
  !motorway || exceptional || decide (60 ≤ limit)

/-- Source: DR 22-A/1998 [anexo] art. 86 n.º 5 (vigor 1900-01-01). Overtaking must be prohibited on considerable narrowing, lane suppression or detour, together with a speed limit. -/
def overtakingBanRequired (narrowing laneSuppressed detour : Bool) : Bool :=
  narrowing || laneSuppressed || detour

/-- Source: DR 22-A/1998 [anexo] art. 86 n.º 5 (vigor 1900-01-01). An overtaking ban is compliant only with an associated speed limit. -/
def overtakingBanOk (hasSpeedLimit : Bool) : Bool := hasSpeedLimit

/-- Source: DR 22-A/1998 [anexo] art. 87 n.º 4 (vigor 1900-01-01). Residual carriageway ≥ 5,8 m (heavy vehicles) or 4,6 m, save alternating traffic. -/
def residualWidthOk (alternating heavyAllowed : Bool) (cm : Nat) : Bool :=
  alternating || decide ((if heavyAllowed then 580 else 460) ≤ cm)

/-- Source: DR 22-A/1998 [anexo] art. 87 n.º 5 (vigor 1900-01-01). Taper of the transition line not steeper than 1/10. -/
def taperOk (lateral longitudinal : Nat) : Bool := decide (10 * lateral ≤ longitudinal)

/-- Source: DR 22-A/1998 [anexo] art. 87 n.º 6 (vigor 1900-01-01). M19 detour design speed ≥ 60 km/h (motorways) or 40 km/h, down to 20 km/h inside localities. -/
def m19MinKmh (motorway insideLocality : Bool) : Nat :=
  if motorway then 60 else if insideLocality then 20 else 40

theorem m19_motorway_matches_floor (inside : Bool) (v : Nat) :
    v ≥ m19MinKmh true inside ↔ motorwayLimitOk true false v = true := by
  simp [m19MinKmh, motorwayLimitOk]

/-! ## [anexo] art. 96 -/

/-- Source: DR 22-A/1998 [anexo] art. 96 b) (vigor 2020-04-19). First advance sign at 600 m (motorway) / 400 m; except on motorways, 150 m outside and 30 m inside localities. -/
def firstAdvanceOk (motorway insideLocality : Bool) (m : Nat) : Bool :=
  decide (m = (if motorway then 600 else 400)) ||
  (!motorway && decide (m = (if insideLocality then 30 else 150)))

/-- Source: DR 22-A/1998 [anexo] art. 96 c) (vigor 2020-04-19). First speed-limit sign not further than 400 m (motorway) / 300 m, save justified exceptions. -/
def firstSpeedSignOk (motorway exceptional : Bool) (m : Nat) : Bool :=
  exceptional || decide (m ≤ (if motorway then 400 else 300))

/-- Source: DR 22-A/1998 [anexo] art. 96 e) (vigor 2020-04-19). Final signalling 100 m after the works. -/
def finalSignM : Nat := 100

/-- Source: DR 22-A/1998 [anexo] art. 96 f) (vigor 2020-04-19). At most two signs on one support or side by side. -/
def tempGroupOk (n : Nat) : Bool := decide (n ≤ 2)

/-- Source: DR 22-A/1998 [anexo] art. 96 g) (vigor 2020-04-19). Temporary signs at least 80 cm above ground. -/
def tempMinHeightCm : Nat := 80

theorem temp_height_below_permanent (p : SignPos) : tempMinHeightCm < minHeightCm p := by
  have := minHeight_ge_150 p; unfold tempMinHeightCm; omega

theorem standard_distances_ordered (mw : Bool) (s : Nat) :
    firstSpeedSignOk mw false s = true → s < (if mw then 600 else 400) := by
  cases mw <;> simp [firstSpeedSignOk] <;> omega

theorem reduced_allows_misorder :
    firstAdvanceOk false true 30 = true ∧ firstSpeedSignOk false false 300 = true ∧ 30 < 300 := by
  decide

/-! ## Coima frames -/

/-- Every coima frame in this batch has maximum = 5 × minimum. -/
theorem frames_ratio_five :
    ∀ f ∈ [art1Frame, ⟨70000, 350000⟩, ⟨12000, 60000⟩, ⟨6000, 30000⟩, ⟨3000, 15000⟩,
      ⟨1000, 5000⟩], f.hi = 5 * f.lo := by
  decide

theorem art76_ratio_five (p : LightProv) : (art76Frame p).hi = 5 * (art76Frame p).lo := by
  cases p <;> decide

end Law.Acts.DR_22_A_1998.P007
