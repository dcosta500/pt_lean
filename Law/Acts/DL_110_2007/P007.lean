import Law.Common

/-!
# DL 110/2007 — avian influenza control measures, batch 007

## Articles formalized (all, [decreto])
3 (definitions: day-old chicks, holding and its exclusions, slaughter vs killing, primary outbreak),
10 (supplementary measures; 72-hour cap on extending movement restrictions to domestic mammals),
16 (HPAI protection zone ≥ 3 km, surveillance zone ≥ 10 km including it; derogations for outbreaks in other
birds), 22 (protection-zone movement bans, meat 21-day rule, through-transit exemption),
23 (derogations for direct transport to slaughter, from and into the protection zone), 24 (day-old chicks),
25 (ready-to-lay poultry), 29 (protection-zone measures last ≥ 21 days after preliminary cleaning and until
testing), 30 (surveillance-zone measures), 31 (surveillance measures ≥ 30 days), 38 (24 hours after
cleaning before re-introducing birds into slaughterhouses, border posts, transport), 43 (LPAI restricted zone
≥ 1 km), 44 (LPAI restricted-zone measures), 45 (LPAI duration), 49 (restocking: 21-day wait, 21-day
post-restocking regime), 61 n.º 4 (contingency plan updated at least every five years).

## Modelling choices and readings
* Time: days and hours are `Nat` counters on a common time line (day indices / hour indices); distances in
  metres. "Pelo menos N dias após X" = allowed from day `X + N` on.
* Discretionary findings ("se necessário", "se tal se justificar", "medidas de biossegurança adequadas",
  "não prejudiquem a luta contra a doença", authority's authorisation) are `Bool` inputs.
* Art. 3 aa): the Barbary-duck branch is read as independent of the poultry branch (fed or not, < 72 h).
* Art. 16: a point at distance `d` from the outbreak is in the protection zone if `d ≤ rP`, in the
  surveillance zone if `d ≤ rV` (which includes the protection zone, n.º 1 b)).
* Art. 45: the text lists a) (≥ 21 days after preliminary cleaning) and b) (≥ 42 days after confirmation)
  without saying whether they are cumulative or alternative. Both readings are encoded; `art45_readings_differ`
  gives a case where they part. Reported as an open reading, not as a finding.
* Art. 61 n.º 4: "pelo menos de cinco em cinco anos" read as: the next update is due before the 5th
  anniversary of the last approval/update.

## Notes (drafting slips that change no rule, not findings)
* Art. 29 n.º 2: «deve suceder-se a aplicação das medidas estabelecidas no artigo 29.º» refers to itself;
  the surveillance-zone measures are in art. 30. Since the surveillance zone contains the protection zone
  (art. 16 n.º 1 b)), art. 30 applies there anyway (`protection_inside_surveillance`).
* Art. 30 e), 38 b), 44 g) send cleaning and disinfection to «procedimentos previstos no artigo 49.º»; art. 49 is
  restocking and the cleaning procedures are in art. 48 (read in the DB). The duty to clean "sem demora" stands.
* Art. 3 ac) cites the contingency plan «previsto no artigo 62.º»; the plan is in art. 61 (art. 62 is about
  movement/sanitary-police measures, read in the DB).
* Art. 49 n.º 1 refers to «n.os 2 a 6», the DB text has n.os 1 to 5 only.
* Art. 24 n.º 1 d) and 25 e) require the 21-day stay only when birds leave the zones, whereas art. 30 c) ii)/iii)
  require it always (`dayOld_protection_vs_surveillance`): the destination inside the zones is still under the
  zone measures, so this is no loophole.

## Findings
none.

## Left out
Art. 3 definitions with no decidable content (authority, flock, carcasses, DIVA, official supervision, ...);
art. 10 n.os 1, 2, 4–6 and art. 16 n.º 3–4 (discretionary powers, criteria); art. 30 a), d), g) and 44 a), b),
e)–g) (duties without conditions beyond those modelled); art. 61 n.os 1–3, 5 (plan contents).
-/

namespace Law.Acts.DL_110_2007.P007

/-! ## Art. 3 — definitions -/

/-- Source: DL 110/2007 [decreto] art. 3 aa) (vigor 1900-01-01). «Pintos do dia»: poultry under 72 hours not
yet fed, or Barbary ducks (Cairina moschata) or their crosses under 72 hours, fed or not. -/
def pintoDoDia (isPoultry isBarbaryDuck : Bool) (ageHours : Nat) (fed : Bool) : Bool :=
  (isPoultry && ageHours < 72 && !fed) || (isBarbaryDuck && ageHours < 72)

/-- Feeding disqualifies an ordinary chick but not a Barbary duck; at 72 hours neither qualifies. -/
theorem pintoDoDia_feeding (h : Nat) (hh : h < 72) :
    pintoDoDia true false h true = false ∧ pintoDoDia false true h true = true := by
  simp [pintoDoDia, hh]

theorem pintoDoDia_cliff (p b f : Bool) : pintoDoDia p b 72 f = false := by
  cases p <;> cases b <;> cases f <;> decide

/-- Kinds of premises relevant to the definition of «exploração». -/
inductive Premises
  | agricultural | hatchery | circus | zoo | petShop | birdMarket | aviary | otherPremises
  | slaughterhouse | transport | quarantine | borderInspectionPost | authorisedLab
  deriving DecidableEq, Repr

/-- Source: DL 110/2007 [decreto] art. 3 l) (vigor 1900-01-01). «Exploração»: any premises where poultry or
other captive birds are reared or kept, excluding slaughterhouses, means of transport, quarantine facilities,
border inspection posts and laboratories authorised to hold the virus. -/
def isExploracao (p : Premises) (keepsBirds : Bool) : Bool :=
  keepsBirds && match p with
    | .slaughterhouse | .transport | .quarantine | .borderInspectionPost | .authorisedLab => false
    | _ => true

/-- Animal classes for art. 3 a)/x)/u). -/
inductive Animal | mammal | poultry | otherCaptiveBird | human
  deriving DecidableEq, Repr

/-- Source: DL 110/2007 [decreto] art. 3 a) (vigor 1900-01-01). «Abate»: killing of a mammal (u): not a human)
or of poultry by bleeding for human consumption. -/
def isAbate (a : Animal) (byBleeding forHumanConsumption : Bool) : Bool :=
  (a == .mammal || a == .poultry) && byBleeding && forHumanConsumption

/-- Source: DL 110/2007 [decreto] art. 3 x) (vigor 1900-01-01). «Occisão»: any killing of a mammal, poultry or
other captive bird other than «abate». -/
def isOccisao (a : Animal) (byBleeding forHumanConsumption : Bool) : Bool :=
  (a == .mammal || a == .poultry || a == .otherCaptiveBird) && !isAbate a byBleeding forHumanConsumption

/-- Killing an «outra ave em cativeiro» is never «abate», even when bled for human consumption. -/
theorem otherBird_never_abate (b c : Bool) :
    isAbate .otherCaptiveBird b c = false ∧ isOccisao .otherCaptiveBird b c = true := by
  cases b <;> cases c <;> decide

/-- For mammals and poultry «abate» and «occisão» partition all killings. -/
theorem abate_occisao_partition (a : Animal) (ha : a = .mammal ∨ a = .poultry) (b c : Bool) :
    isAbate a b c ≠ isOccisao a b c := by
  rcases ha with rfl | rfl <;> cases b <;> cases c <;> decide

/-- Source: DL 110/2007 [decreto] art. 3 q) (vigor 1900-01-01). «Foco primário»: an outbreak not
epidemiologically linked to an earlier outbreak in the same region, or the first outbreak in a different region. -/
def isFocoPrimario (linkedToEarlierInSameRegion firstInDifferentRegion : Bool) : Bool :=
  !linkedToEarlierInSameRegion || firstInDifferentRegion

/-! ## Art. 10 — supplementary measures -/

/-- Source: DL 110/2007 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Extending the n.º 2 movement restrictions to
domestic mammals may not exceed 72 hours unless justified. -/
def art10_mammalRestrictionLawful (durationHours : Nat) (justified : Bool) : Bool :=
  durationHours ≤ 72 || justified

theorem art10_cap (h : Nat) : art10_mammalRestrictionLawful h false = true ↔ h ≤ 72 := by
  simp [art10_mammalRestrictionLawful]

/-! ## Art. 16 / 43 — zones -/

/-- Source: DL 110/2007 [decreto] art. 16 n.º 1 a) (vigor 1900-01-01). HPAI protection zone: radius at least
3 km (in metres). -/
def protectionMinRadius : Nat := 3000

/-- Source: DL 110/2007 [decreto] art. 16 n.º 1 b) (vigor 1900-01-01). HPAI surveillance zone: radius at least
10 km (in metres), including the protection zone. -/
def surveillanceMinRadius : Nat := 10000

/-- Source: DL 110/2007 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The radii chosen by the authority comply. -/
def art16_zonesValid (rP rV : Nat) : Bool := protectionMinRadius ≤ rP && surveillanceMinRadius ≤ rV

inductive Zone | protection | surveillance | outside
  deriving DecidableEq, Repr

/-- Source: DL 110/2007 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Zone of a point at distance `d` m from the
HPAI outbreak, given the radii; the surveillance zone includes the protection zone. -/
def zoneOf (rP rV d : Nat) : Zone :=
  if d ≤ rP then .protection else if d ≤ rV then .surveillance else .outside

/-- Whatever compliant radii are chosen, every point within 3 km is in the protection zone and every point
within 10 km is in the protection or surveillance zone. -/
theorem zones_floor (rP rV d : Nat) (hv : art16_zonesValid rP rV = true) :
    (d ≤ 3000 → zoneOf rP rV d = .protection) ∧ (d ≤ 10000 → zoneOf rP rV d ≠ .outside) := by
  simp [art16_zonesValid, protectionMinRadius, surveillanceMinRadius] at hv
  refine ⟨fun h => ?_, fun h => ?_⟩
  · simp [zoneOf]; omega
  · unfold zoneOf; split
    · simp
    · split
      · simp
      · omega

/-- Surveillance (art. 30) also covers the protection zone, as long as `rP ≤ rV`. -/
theorem protection_inside_surveillance (rP rV d : Nat) (h : rP ≤ rV) (hp : zoneOf rP rV d = .protection) :
    d ≤ rV := by
  unfold zoneOf at hp; split at hp
  · omega
  · split at hp <;> simp at hp

/-- Holdings in which an HPAI outbreak in other birds allows derogations (art. 16 n.º 2 a)–f)). -/
inductive DerogHolding
  | nonCommercial | circus | zoo | petShop | natureReserve | fencedScientificNoPoultry | other
  deriving DecidableEq, Repr

/-- Source: DL 110/2007 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Derogations from the zone rules may be
granted after a risk assessment, if they do not prejudice disease control, when HPAI is confirmed in other
captive birds in one of the listed holdings. -/
def art16_derogationAllowed (h : DerogHolding) (inOtherBirds riskAssessed notPrejudicial : Bool) : Bool :=
  h != .other && inOtherBirds && riskAssessed && notPrejudicial

/-- Source: DL 110/2007 [decreto] art. 43 (vigor 1900-01-01). LPAI restricted zone: radius at least 1 km. -/
def lpaiMinRadius : Nat := 1000

/-- Source: DL 110/2007 [decreto] art. 44 n.º 1 b) (vigor 1900-01-01). Laboratory testing of commercial poultry
holdings within at least 1 km of the LPAI outbreak. -/
def art44_mustTest (commercialPoultry : Bool) (distance : Nat) : Bool :=
  commercialPoultry && decide (distance ≤ lpaiMinRadius)

theorem lpai_zone_smaller : lpaiMinRadius < protectionMinRadius := by decide

/-! ## Art. 22 — protection-zone movement bans -/

inductive Item | poultry | otherCaptiveBirds | readyToLay | dayOldChicks | eggs | carcasses | other
  deriving DecidableEq, Repr

inductive Mode | road | rail | other
  deriving DecidableEq, Repr

/-- Source: DL 110/2007 [decreto] art. 22 n.os 1 e 3 (vigor 1900-01-01). From holdings in the protection zone,
road (except private access roads) or rail movement of the listed items is prohibited, except through transit
without unloading or stopping. Derogations under arts. 23–25 are separate. -/
def art22_movementProhibited (fromHolding : Bool) (i : Item) (m : Mode) (privateAccessRoad transitNoStop : Bool) :
    Bool :=
  fromHolding && i != .other && (m == .rail || (m == .road && !privateAccessRoad)) && !transitNoStop

/-- Source: DL 110/2007 [decreto] art. 22 n.os 2 e 3 (vigor 1900-01-01). Transport of poultry meat from
slaughterhouses, cutting plants and cold stores is allowed only if a) from poultry from outside the zone, kept
separately, or b) produced at least 21 days before the estimated date of first infection in the zone and kept
separately since; or in through transit. Days are indices. -/
def art22_meatTransportAllowed (fromOutsideZone keptSeparate : Bool) (producedDay estFirstInfectionDay : Nat)
    (transitNoStop : Bool) : Bool :=
  transitNoStop || (keptSeparate && (fromOutsideZone || decide (producedDay + 21 ≤ estFirstInfectionDay)))

theorem art22_meat_cliff (e : Nat) :
    art22_meatTransportAllowed false true e (e + 21) false = true ∧
    art22_meatTransportAllowed false true (e + 1) (e + 21) false = false := by
  simp [art22_meatTransportAllowed]

/-! ## Art. 23 — direct transport to slaughter -/

/-- Conditions of art. 23 n.º 1. -/
structure Ship23 where
  examHoursBeforeDispatch : Nat   -- a) clinical exam by the official vet
  testsNeeded : Bool              -- b) "se necessário"
  testsFavourable : Bool
  sealedVehicle : Bool            -- c)
  inspectorConfirmed : Bool       -- d)
  separateSlaughter : Bool        -- e)
  examAtSlaughterhouse : Bool     -- f)
  noTradeAndNationalMark : Bool   -- g)
  commissionAllowsTrade : Bool    -- g) "salvo decisão em contrário"
  meatSeparate : Bool             -- h)
  meatTreatedAnnexIII : Bool      -- h) i)
  euDecisionOtherwise : Bool      -- h) ii)

/-- Source: DL 110/2007 [decreto] art. 23 n.º 1 a), b), d) (vigor 1900-01-01). The three conditions that
art. 30 c) i) also applies. -/
def art23_core (s : Ship23) : Bool :=
  decide (s.examHoursBeforeDispatch ≤ 24) && (!s.testsNeeded || s.testsFavourable) && s.inspectorConfirmed

/-- Source: DL 110/2007 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Direct transport of poultry from a holding in
the protection zone to a designated slaughterhouse for immediate slaughter may be authorised if a)–h) hold. -/
def art23_1_authorisable (s : Ship23) : Bool :=
  art23_core s && s.sealedVehicle && s.separateSlaughter && s.examAtSlaughterhouse &&
  (s.noTradeAndNationalMark || s.commissionAllowsTrade) &&
  (s.meatSeparate || s.meatTreatedAnnexIII || s.euDecisionOtherwise)

/-- Source: DL 110/2007 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Direct transport of poultry from outside the
protection zone to a designated slaughterhouse inside it may be authorised if a)–d) hold. -/
def art23_2_authorisable (inspectorConfirmed keptSeparate meatSeparate byproductsDisposed : Bool) : Bool :=
  inspectorConfirmed && keptSeparate && meatSeparate && byproductsDisposed

theorem art23_exam_window (s : Ship23) (h : 24 < s.examHoursBeforeDispatch) : art23_1_authorisable s = false := by
  have : decide (s.examHoursBeforeDispatch ≤ 24) = false := by simp; omega
  simp [art23_1_authorisable, art23_core, this]

/-! ## Art. 24 / 25 — day-old chicks and ready-to-lay poultry from the protection zone -/

/-- Source: DL 110/2007 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Day-old chicks from the protection zone may be
moved directly if sealed vehicles, biosecurity, official surveillance on arrival and, when moved outside the
protection or surveillance zone, a stay of at least 21 days at destination. -/
def art24_1_authorisable (sealed biosecurity surveillance destOutsideZones : Bool) (stayDays : Nat) : Bool :=
  sealed && biosecurity && surveillance && (!destOutsideZones || decide (21 ≤ stayDays))

/-- Source: DL 110/2007 [decreto] art. 24 n.os 2 e 3 (vigor 1900-01-01). Chicks from eggs from holdings outside
the zones may go to any holding only if the dispatching hatchery guarantees no contact with other eggs or chicks. -/
def art24_2_authorisable (eggsFromOutsideZones hatcheryGuarantee : Bool) : Bool :=
  eggsFromOutsideZones && hatcheryGuarantee

/-- Source: DL 110/2007 [decreto] art. 25 (vigor 1900-01-01). Ready-to-lay poultry may be moved directly to a
holding or house with no other poultry if a)–e) hold (21-day stay only if moved outside the zones). -/
def art25_authorisable (destHasOtherPoultry clinicalExam testsNeeded testsFavourable sealed surveillance
    destOutsideZones : Bool) (stayDays : Nat) : Bool :=
  !destHasOtherPoultry && clinicalExam && (!testsNeeded || testsFavourable) && sealed && surveillance &&
  (!destOutsideZones || decide (21 ≤ stayDays))

/-! ## Art. 29 / 31 — duration of zone measures -/

/-- Source: DL 110/2007 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Protection-zone measures may be lifted only
from 21 days after the end of preliminary cleaning and disinfection, and once holdings in the zone are tested. -/
def art29_mayLift (today cleanDoneDay : Nat) (zoneTested : Bool) : Bool :=
  decide (cleanDoneDay + 21 ≤ today) && zoneTested

/-- Source: DL 110/2007 [decreto] art. 31 (vigor 1900-01-01). Surveillance-zone measures may be lifted only from
30 days after the end of preliminary cleaning and disinfection. -/
def art31_mayLift (today cleanDoneDay : Nat) : Bool := decide (cleanDoneDay + 30 ≤ today)

/-- Surveillance measures last at least 9 days longer than the protection-zone minimum. -/
theorem surveillance_outlasts (c : Nat) :
    art31_mayLift (c + 29) c = false ∧ art29_mayLift (c + 21) c true = true := by
  simp [art31_mayLift, art29_mayLift]

/-! ## Art. 30 — surveillance-zone measures -/

/-- Source: DL 110/2007 [decreto] art. 30 b) (vigor 1900-01-01). Movement of poultry, ready-to-lay poultry, chicks
and eggs within the surveillance zone: only with authorisation ensuring biosecurity, or in through transit. -/
def art30b_allowed (authorised biosecurity transitNoStop : Bool) : Bool :=
  transitNoStop || (authorised && biosecurity)

/-- Derogations of art. 30 c) i)–vii) for movements to outside the surveillance zone. -/
inductive Derog30
  | slaughter | readyToLay | dayOld | dayOldCleanEggs | hatchingEggs | tableEggs | eggProducts | eggsForDisposal
  deriving DecidableEq, Repr

/-- Facts relevant to an art. 30 c) / 44 d) shipment. -/
structure Ship where
  authorised : Bool
  core23 : Bool                -- art. 23 n.º 1 a), b), d) satisfied
  destHasOtherPoultry : Bool
  destSurveillance : Bool
  stayDays : Nat
  biosecurity : Bool
  hatcheryGuarantee : Bool
  disinfectedAndTraced : Bool
  disposablePackaging : Bool

/-- Source: DL 110/2007 [decreto] art. 30 c) (vigor 1900-01-01). Movements to holdings, slaughterhouses, packing
centres or egg-product plants outside the surveillance zone are prohibited unless the authority authorises one of
the direct transports i)–vii) under its conditions. -/
def art30c_allowed (d : Derog30) (s : Ship) : Bool :=
  s.authorised && match d with
    | .slaughter => s.core23
    | .readyToLay => !s.destHasOtherPoultry && s.destSurveillance && decide (21 ≤ s.stayDays)
    | .dayOld => s.biosecurity && s.destSurveillance && decide (21 ≤ s.stayDays)
    | .dayOldCleanEggs => s.hatcheryGuarantee
    | .hatchingEggs => s.disinfectedAndTraced
    | .tableEggs => s.disposablePackaging && s.biosecurity
    | .eggProducts => true
    | .eggsForDisposal => true

/-- The surveillance-zone slaughter derogation needs only a), b), d) of art. 23 n.º 1: every shipment
authorisable from the protection zone qualifies, but not conversely (no sealed vehicle needed). -/
theorem slaughter_surveillance_weaker (s : Ship23) (sh : Ship) (hc : sh.core23 = art23_core s)
    (ha : sh.authorised = true) (h : art23_1_authorisable s = true) : art30c_allowed .slaughter sh = true := by
  simp only [art23_1_authorisable, Bool.and_eq_true] at h
  simp [art30c_allowed, ha, hc, h.1.1.1.1.1]

theorem slaughter_surveillance_strict :
    ∃ s : Ship23, art23_core s = true ∧ art23_1_authorisable s = false :=
  ⟨⟨0, false, false, false, true, true, true, true, false, true, false, false⟩, by decide, by decide⟩

/-- A day-old-chick shipment from the protection zone that stays inside the zones needs no 21-day stay
(art. 24 n.º 1 d)), whereas the corresponding shipment from the surveillance zone always does (art. 30 c) iii)). -/
theorem dayOld_protection_vs_surveillance :
    art24_1_authorisable true true true false 0 = true ∧
    art30c_allowed .dayOld ⟨true, false, false, true, 0, true, false, false, false⟩ = false := by decide

/-- Source: DL 110/2007 [decreto] art. 30 f) (vigor 1900-01-01). Entry into or exit from a poultry holding of
poultry, other captive birds or domestic mammals needs authorisation, except mammals with access only to human
living quarters, with no contact with the birds and no access to their cages or areas. -/
def art30f_allowed (isMammal onlyLivingQuarters noContact noAccess authorised : Bool) : Bool :=
  authorised || (isMammal && onlyLivingQuarters && noContact && noAccess)

/-- Source: DL 110/2007 [decreto] art. 30 h) (vigor 1900-01-01). Removing or spreading used litter, manure or
slurry needs authorisation. -/
def art30h_allowed (authorised : Bool) : Bool := authorised

/-- Source: DL 110/2007 [decreto] art. 30 i), j) (vigor 1900-01-01). Fairs, markets, shows and other gatherings of
birds are prohibited outright; no poultry is released for restocking game. -/
def art30_gatheringAllowed (_authorised : Bool) : Bool := false

/-- Source: DL 110/2007 [decreto] art. 30 j) (vigor 1900-01-01). Release for game restocking: poultry never. -/
def art30_releaseAllowed (isPoultry : Bool) : Bool := !isPoultry

/-! ## Art. 38 — slaughterhouses, border posts, transport -/

/-- Source: DL 110/2007 [decreto] art. 38 a) (vigor 1900-01-01). After suspected/confirmed HPAI, no birds are
introduced until at least 24 hours after the end of cleaning and disinfection. -/
def art38_introductionAllowed (cleaningDone : Bool) (hoursSinceCleaning : Nat) : Bool :=
  cleaningDone && decide (24 ≤ hoursSinceCleaning)

/-! ## Art. 44 — LPAI restricted-zone measures -/

/-- Source: DL 110/2007 [decreto] art. 44 n.º 1 c) (vigor 1900-01-01). Movements within or into the LPAI zone need
authorisation, except through transit by road or rail. -/
def art44c_allowed (authorised transitNoStop : Bool) : Bool := transitNoStop || authorised

/-- Derogations of art. 44 n.º 1 d) i)–vii). -/
inductive Derog44
  | slaughter | poultryToEmptyHolding | dayOld | dayOldCleanEggs | hatchingEggs | tableEggs | eggProducts
  | eggsForDisposal
  deriving DecidableEq, Repr

/-- Source: DL 110/2007 [decreto] art. 44 n.º 1 d) (vigor 1900-01-01). Movements out of the LPAI zone are
prohibited unless the authority authorises one of the direct transports i)–vii); ii) and iii) require 21 days at
destination under official surveillance. -/
def art44d_allowed (d : Derog44) (s : Ship) : Bool :=
  s.authorised && match d with
    | .slaughter => true
    | .poultryToEmptyHolding => !s.destHasOtherPoultry && s.destSurveillance && decide (21 ≤ s.stayDays)
    | .dayOld => s.destSurveillance && decide (21 ≤ s.stayDays)
    | .dayOldCleanEggs => s.hatcheryGuarantee
    | .hatchingEggs => s.disinfectedAndTraced
    | .tableEggs => s.disposablePackaging && s.biosecurity
    | .eggProducts => true
    | .eggsForDisposal => true

/-- Source: DL 110/2007 [decreto] art. 44 n.º 1 h), i) (vigor 1900-01-01). Entry/exit of birds or domestic
mammals, and removal of litter/manure, need authorisation (living-quarters mammal exemption as in art. 30 f)). -/
def art44h_allowed (isMammal onlyLivingQuarters noContact noAccess authorised : Bool) : Bool :=
  authorised || (isMammal && onlyLivingQuarters && noContact && noAccess)

/-- Source: DL 110/2007 [decreto] art. 44 n.º 1 j) (vigor 1900-01-01). Gatherings of birds prohibited unless
authorised. -/
def art44_gatheringAllowed (authorised : Bool) : Bool := authorised

/-- Source: DL 110/2007 [decreto] art. 44 n.º 1 l) (vigor 1900-01-01). No poultry nor other captive birds are
released for game restocking. -/
def art44_releaseAllowed (isPoultry isOtherCaptiveBird : Bool) : Bool := !isPoultry && !isOtherCaptiveBird

/-- Bird gatherings: the HPAI surveillance zone bans them outright, the LPAI zone allows them with authorisation. -/
theorem gatherings_gaap_stricter : art30_gatheringAllowed true = false ∧ art44_gatheringAllowed true = true := by
  decide

/-! ## Art. 45 — duration of LPAI measures -/

/-- Source: DL 110/2007 [decreto] art. 45 a) (vigor 1900-01-01). ≥ 21 days after end of preliminary cleaning and
until the authority deems the LPAI spread risk low. -/
def art45a_met (today cleanDoneDay : Nat) (riskLow : Bool) : Bool :=
  decide (cleanDoneDay + 21 ≤ today) && riskLow

/-- Source: DL 110/2007 [decreto] art. 45 b) (vigor 1900-01-01). ≥ 42 days after confirmation of the outbreak and
until the authority deems the LPAI spread risk low. -/
def art45b_met (today confirmDay : Nat) (riskLow : Bool) : Bool :=
  decide (confirmDay + 42 ≤ today) && riskLow

/-- Source: DL 110/2007 [decreto] art. 45 (vigor 1900-01-01). Cumulative reading: lift only when a) and b) are met
(or a Commission period under c) has ended). -/
def art45_mayLift_cumulative (today cleanDoneDay confirmDay : Nat) (riskLow commissionPeriodOver : Bool) : Bool :=
  (art45a_met today cleanDoneDay riskLow && art45b_met today confirmDay riskLow) || commissionPeriodOver

/-- Source: DL 110/2007 [decreto] art. 45 (vigor 1900-01-01). Alternative reading: lift when either a) or b) is met
(or c)). -/
def art45_mayLift_alternative (today cleanDoneDay confirmDay : Nat) (riskLow commissionPeriodOver : Bool) : Bool :=
  art45a_met today cleanDoneDay riskLow || art45b_met today confirmDay riskLow || commissionPeriodOver

/-- The readings part when cleaning ends early: confirmation day 0, cleaning done day 5, day 26. -/
theorem art45_readings_differ :
    art45_mayLift_alternative 26 5 0 true false = true ∧ art45_mayLift_cumulative 26 5 0 true false = false := by
  decide

/-! ## Art. 49 — restocking -/

/-- Source: DL 110/2007 [decreto] art. 49 n.º 2 (vigor 1900-01-01). Commercial poultry holdings are not restocked
until 21 days after the end of final cleaning and disinfection. -/
def art49_restockAllowed (commercialPoultry : Bool) (today finalCleanDay : Nat) : Bool :=
  !commercialPoultry || decide (finalCleanDay + 21 ≤ today)

/-- Source: DL 110/2007 [decreto] art. 49 n.º 3 (vigor 1900-01-01). The post-restocking regime (clinical exam,
tests, biosecurity, records, no bird leaving without authorisation) runs for 21 days from restocking. -/
def art49_inRestockPhase (today restockDay : Nat) : Bool :=
  decide (restockDay ≤ today) && decide (today < restockDay + 21)

/-- Source: DL 110/2007 [decreto] art. 49 n.º 3 e) (vigor 1900-01-01). During the restocking phase no poultry
leaves the commercial holding without authorisation. -/
def art49_birdMayLeave (today restockDay : Nat) (authorised : Bool) : Bool :=
  !art49_inRestockPhase today restockDay || authorised

/-- Earliest restocking plus the 21-day phase: birds can leave freely only 42 days after final cleaning. -/
theorem art49_earliest_free_exit (c t d : Nat) (hr : art49_restockAllowed true t c = true)
    (hl : art49_birdMayLeave d t false = true) (hd : t ≤ d) : c + 42 ≤ d := by
  simp [art49_restockAllowed, art49_birdMayLeave, art49_inRestockPhase] at hr hl
  omega

/-! ## Art. 61 — contingency plan -/

/-- Source: DL 110/2007 [decreto] art. 61 n.º 4 (vigor 1900-01-01). Approved contingency plans are updated at
least every five years: the plan is current before the fifth anniversary of its last update. -/
def art61_planCurrent (lastUpdate today : Date) : Bool :=
  decide (today < ⟨lastUpdate.y + 5, lastUpdate.m, lastUpdate.d⟩)

end Law.Acts.DL_110_2007.P007
