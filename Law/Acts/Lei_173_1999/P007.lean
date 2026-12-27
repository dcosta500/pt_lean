import Law.Common
import Law.Coimas.Frames
import Law.Prazos.Suspensos

/-!
# Lei 173/1999 (Lei de Bases Gerais da Caça), batch 007

## Articles formalized (all [corpo])
6 (prohibitions for the conservation of fauna: 250 m / 30-day fire and flood bands, didactic exception),
15 n.º 2–3 (≤ 50 % of a municipality in non-national/non-municipal zones, pre-existing situations, ministerial
adjustment), 16 n.ºs 2, 5 (concession: prior written agreement of owners/usufructuaries/qualifying tenants,
minimum six years), 20 (age > 16, carta, licence, documents, written authorisation for minors),
21 (conditions for requesting the carta, scope-limited prohibition, caducidade on conviction),
28, 29, 30, 31, 32 (criminal penalty maxima), 34 (contra-ordenações: blood-alcohol bands and escudo coima
frames, special attenuation for attempt/negligence), 35 (accessory sanctions: 3–5 years, suspension does not
reach the interdiction), 36 (voluntary payment at the minimum, non-resident deposit at the maximum, seizure),
46 (one-year regulation deadline), 50 (90-day conversion window), 53 (entry into force one year after
publication).

## Modelling choices and readings
* Blood-alcohol content in **cg/l** (1,2 g/l = 120). Coimas in **escudos** as printed (art. 34 was never
  converted in the DB text). Prison maxima in months, fine maxima in days.
* "mais de 16 anos" (art. 20 n.º 1) and "maior de 16 anos" (art. 21 n.º 2 a)) are both read as "has
  completed 16 years" (age in completed years ≥ 16); `age_rules_agree` shows the two articles then coincide.
  "Menor" is taken from CC art. 122 (under 18 completed years).
* Art. 34 n.º 2 a)/b): b) ("igual ou superior a 0,5 g/l") literally also covers ≥ 0,8 g/l. Main reading: b) is
  residual, i.e. [0,5; 0,8) (`frame34`); the literal reading would let both frames apply at ≥ 0,8 g/l
  (`literal_overlap`). This is a drafting overlap resolved by speciality, noted, not a finding.
  "0, 8 g/l" with a space is a DB/printing artefact.
* Art. 34 n.º 3 "especialmente atenuada" is RGCO art. 18 n.º 3 (both limits halved, `Law.Coimas.attenAllows`);
  all limits are even, so the halved frames are exact.
* Art. 6 n.º 1 e)/g): "enquanto durar … e nos 30 dias seguintes": `daysSinceEnd` counts days after the
  fire/flood ended (0 = the day it ended); the band is "within 250 m" of the burnt area / flood line, inclusive.
  Regulatory exceptions (f), g)) and "nas condições previstas na lei" (a)) are Bool inputs.
* Art. 53 "um ano após a data da sua publicação" (publication 1999-09-21 per the DB header) and art. 46
  "no prazo de um ano a contar da data da publicação": the year is counted with CC art. 279 c) (corresponding
  day). Whether the law is in force on that day or the day after is not settled by the text; both are encoded
  (`vigorStart`) and `regulation_deadline_le_vigor` holds under either.
* Art. 50: 90 days from the (unknown) publication of the development diplomas. The act has no
  counting rule, and the request is made to the Administration: working days, the day of
  publication excluded (Código do Procedimento Administrativo of 1991, art. 72.º, the same as art.
  87.º of that of 2015; `Law.Prazos.cpaEnd`). Other reading, not encoded: calendar days, the end
  passed from a Sunday or holiday (CC art. 279).
* The last day of art. 46 passes from a Sunday or holiday to the next working day (art. 279 e),
  `Law.Prazos.passaFim`); the entry into force of art. 53 does not. The calendar has the
  national holidays; the regional and municipal ones are not in it.

## Notes (not findings)
* Art. 34 n.º 2 c) maxima (750 000$ / 9 000 000$) are exactly the escudo equivalents of the RGCO art. 17
  defaults in force (`c_maxima_are_rgco_defaults`); the attenuated a) frame coincides with the unattenuated
  b) frame (`atten_a_eq_b`).
* Art. 28 n.º 3 carries the same maxima as art. 29, so art. 29's "se pena mais grave não for aplicável" only
  yields to art. 28 n.ºs 1–2 (`art28_more_severe_than_29`).
* Art. 34 n.º 1 a) (0,5 ≤ BAC < 1,2) and art. 29 (≥ 1,2) partition BAC ≥ 0,5 g/l with no gap or overlap
  (`alcohol_partition`).

## Findings
None.

## Left out
Art. 15 n.º 1, 16 n.ºs 1, 3, 4, 6 (competence, "em termos a regular", publication on the website);
the content of arts. 24 n.º 2, 25, 26 n.º 2 referred to by arts. 31 and 34 (taken as Bool inputs);
graduation of coimas and penalties within the frames.
-/

namespace Law.Acts.Lei_173_1999.P007

open Law.Prazos (calendario cpaEnd passaFim)

/-! ## Art. 6 — prohibitions -/

/-- Facts of one hunting/capture act relevant to art. 6. -/
structure Act6 where
  /-- a) captures or destroys nests, burrows, eggs or young of any species -/
  destroysNestsEggsYoung : Bool
  /-- a) "salvo nas condições previstas na lei" -/
  lawfulConditionsA : Bool
  /-- b) the species is not a game species -/
  nonGameSpecies : Bool
  /-- c) game species not listed / out of season / outside jornadas / forbidden day / unauthorised means -/
  irregularGameHunting : Bool
  /-- n.º 2: capture authorised by the Government for didactic or scientific purposes -/
  didacticAuthorisation : Bool
  /-- d) capture limits exceeded -/
  exceedsQuota : Bool
  /-- e) fire: inside the burnt area -/
  inBurntArea : Bool
  /-- e) distance (m) from the burnt area, for confining land -/
  distFromBurntM : Nat
  /-- e) fire still burning -/
  fireActive : Bool
  /-- e) days since the fire ended -/
  daysSinceFireEnd : Nat
  /-- f) land covered by snow -/
  snowCovered : Bool
  /-- f) case foreseen in regulation -/
  snowRegException : Bool
  /-- g) land completely surrounded by water during floods -/
  floodIsland : Bool
  /-- g) distance (m) from the most advanced flood line -/
  distFromFloodLineM : Nat
  /-- g) flood still ongoing -/
  floodActive : Bool
  /-- g) days since the flood ended -/
  daysSinceFloodEnd : Nat
  /-- g) case foreseen in regulation -/
  floodRegException : Bool
  /-- h) abandons the hunter's auxiliary animals -/
  abandonsAuxiliaryAnimals : Bool

/-- Source: Lei 173/1999 [corpo] art. 6 n.º 1 e) (vigor 1900-01-01). Fire band: 250 m. -/
def fireBandM : Nat := 250
/-- Source: Lei 173/1999 [corpo] art. 6 n.º 1 e) (vigor 1900-01-01). Fire period: 30 days after. -/
def fireDays : Nat := 30
/-- Source: Lei 173/1999 [corpo] art. 6 n.º 1 g) (vigor 1900-01-01). Flood band: 250 m. -/
def floodBandM : Nat := 250
/-- Source: Lei 173/1999 [corpo] art. 6 n.º 1 g) (vigor 1900-01-01). Flood period: 30 days after. -/
def floodDays : Nat := 30

/-- Source: Lei 173/1999 [corpo] art. 6 n.º 1 e) (vigor 1900-01-01). Hunting in burnt areas or within 250 m,
while the fire lasts and 30 days after. -/
def fireBan (a : Act6) : Bool :=
  (a.inBurntArea || decide (a.distFromBurntM ≤ fireBandM)) &&
  (a.fireActive || decide (a.daysSinceFireEnd ≤ fireDays))

/-- Source: Lei 173/1999 [corpo] art. 6 n.º 1 g) (vigor 1900-01-01). Hunting on flood islands or within
250 m of the most advanced flood line, while the flood lasts and 30 days after, save regulation. -/
def floodBan (a : Act6) : Bool :=
  !a.floodRegException &&
  (a.floodIsland || decide (a.distFromFloodLineM ≤ floodBandM)) &&
  (a.floodActive || decide (a.daysSinceFloodEnd ≤ floodDays))

/-- Source: Lei 173/1999 [corpo] art. 6 n.ºs 1–2 (vigor 1900-01-01). The act falls under a prohibition of
n.º 1 (alíneas a)–h)); a didactic/scientific authorisation (n.º 2) lifts c) for game species. -/
def prohibited6 (a : Act6) : Bool :=
  (a.destroysNestsEggsYoung && !a.lawfulConditionsA) ||
  a.nonGameSpecies ||
  (a.irregularGameHunting && !a.didacticAuthorisation) ||
  a.exceedsQuota ||
  fireBan a ||
  (a.snowCovered && !a.snowRegException) ||
  floodBan a ||
  a.abandonsAuxiliaryAnimals

/-- The fire ban lapses on day 31 after the fire ended (a cliff), wherever the land is. -/
theorem fireBan_day31 (a : Act6) (h1 : a.fireActive = false) (h2 : a.daysSinceFireEnd = 31) :
    fireBan a = false := by
  simp [fireBan, h1, h2, fireDays]

/-- The fire ban is monotone in proximity: moving closer never lifts it. -/
theorem fireBan_closer (a : Act6) (d : Nat) (hd : d ≤ a.distFromBurntM) (h : fireBan a = true) :
    fireBan { a with distFromBurntM := d } = true := by
  simp only [fireBan, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at *
  obtain ⟨h1, h2⟩ := h
  exact ⟨h1.imp_right (fun x => Nat.le_trans hd x), h2⟩

/-- The n.º 2 authorisation never covers non-game species (alínea b)). -/
theorem didactic_not_for_nongame (a : Act6) (h : a.nonGameSpecies = true) :
    prohibited6 { a with didacticAuthorisation := true } = true := by
  simp [prohibited6, h]

/-! ## Art. 15 — 50 % ceiling per municipality -/

/-- Source: Lei 173/1999 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Default ceiling, in percent. -/
def zoneCeilingPct : Nat := 50

/-- Source: Lei 173/1999 [corpo] art. 15 n.ºs 2–3 (vigor 1900-01-01). The area of zones that are not of
national or municipal interest may not exceed `pct` % of the municipality's area (`pct` = 50 unless the
Minister decides otherwise, n.º 3), save situations existing when the law entered into force. -/
def zoneAreaAllowed (zoneArea muniArea : Nat) (ministerPct : Option Nat) (preExisting : Bool) : Bool :=
  preExisting || decide (100 * zoneArea ≤ (ministerPct.getD zoneCeilingPct) * muniArea)

/-- Exactly half is allowed by default; any excess over half is not (absent n.º 3 or pre-existence). -/
theorem zone_half_exact (m : Nat) :
    zoneAreaAllowed m (2 * m) none false = true ∧ zoneAreaAllowed (m + 1) (2 * m + 1) none false = false := by
  simp only [zoneAreaAllowed, Option.getD, zoneCeilingPct, Bool.false_or, decide_eq_true_eq,
    decide_eq_false_iff_not]
  omega

/-! ## Art. 16 — concessions -/

/-- Source: Lei 173/1999 [corpo] art. 16 n.º 5 (vigor 2011-01-11). Minimum concession term, years. -/
def concessionMinYears : Nat := 6

/-- Source: Lei 173/1999 [corpo] art. 16 n.ºs 2, 5 (vigor 2011-01-11). A concession zone may be established
only with the prior written agreement of every owner/usufructuary and of every rural tenant whose contract
includes hunting exploitation, and for at least six years. Each holder: (isTenant, contractIncludesHunting,
agreedInWriting). -/
def concessionValid (holders : List (Bool × Bool × Bool)) (termYears : Nat) : Bool :=
  holders.all (fun (isTenant, hunting, agreed) => (isTenant && !hunting) || agreed) &&
  decide (concessionMinYears ≤ termYears)

/-- A tenant whose contract excludes hunting has no veto. -/
theorem tenant_without_hunting_no_veto (hs : List (Bool × Bool × Bool)) (t : Nat) :
    concessionValid ((true, false, false) :: hs) t = concessionValid hs t := by
  simp [concessionValid]

/-! ## Arts. 20–21 — who may hunt; carta de caçador -/

/-- Source: DL 47344/1966 [anexo] art. 122 (vigor 1978-04-01). Minor: not yet 18 completed years. -/
def isMinor (age : Nat) : Bool := decide (age < 18)

/-- Source: Lei 173/1999 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Minimum age ("mais de 16 anos"). -/
def minHuntAge : Nat := 16

/-- Source: Lei 173/1999 [corpo] art. 20 n.ºs 1–2 (vigor 1900-01-01). Hunting is permitted only to persons
over 16 holding a carta, licence and the other required documents; a minor also needs the written authorisation
of the legal representative. -/
def mayHunt (age : Nat) (carta licence docs guardianAuth : Bool) : Bool :=
  decide (minHuntAge ≤ age) && carta && licence && docs && (!isMinor age || guardianAuth)

/-- Source: Lei 173/1999 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Conditions for requesting the carta:
over 16, no dangerous psychic/organic anomaly, no legal or judicial hunting prohibition. -/
def mayRequestCarta (age : Nat) (dangerousAnomaly prohibited : Bool) : Bool :=
  decide (16 ≤ age) && !dangerousAnomaly && !prohibited

/-- Source: Lei 173/1999 [corpo] art. 21 n.ºs 1, 4, 5 (vigor 1900-01-01). The carta is obtained by passing the
exam and paying the fee; it is temporally limited and lapses on conviction for a hunting crime. -/
def cartaInForce (passedExam feePaid withinValidity convictedHuntingCrime : Bool) : Bool :=
  passedExam && feePaid && withinValidity && !convictedHuntingCrime

/-- Source: Lei 173/1999 [corpo] art. 21 n.º 3 (vigor 1900-01-01). A prohibition for anomaly may be limited to
hunting with firearms, bow or crossbow: whether a given method is barred. -/
def anomalyBars (limitedToWeapons usesFirearmBowCrossbow : Bool) : Bool :=
  !limitedToWeapons || usesFirearmBowCrossbow

/-- The age thresholds of arts. 20 and 21 coincide: whoever may hunt by age could have requested the carta by age. -/
theorem age_rules_agree (age : Nat) : decide (minHuntAge ≤ age) = decide (16 ≤ age) := rfl

/-- Exactly 16- and 17-year-olds need the guardian's authorisation. -/
theorem guardian_needed_iff (age : Nat) :
    (mayHunt age true true true false = false ∧ mayHunt age true true true true = true) ↔
      (16 ≤ age ∧ age < 18) := by
  simp only [mayHunt, isMinor, minHuntAge, Bool.and_true]
  by_cases h1 : 16 ≤ age <;> by_cases h2 : age < 18 <;> simp [h1, h2]

/-! ## Arts. 28–32 — crimes (maxima) -/

/-- Maximum prison (months) and maximum fine (days) of a crime. -/
structure CrimeMax where
  prisonMonths : Nat
  fineDays : Nat
  deriving DecidableEq, Repr

def CrimeMax.le (a b : CrimeMax) : Prop := a.prisonMonths ≤ b.prisonMonths ∧ a.fineDays ≤ b.fineDays
def CrimeMax.lt (a b : CrimeMax) : Prop := a.le b ∧ a ≠ b

/-- Source: Lei 173/1999 [corpo] art. 28 n.ºs 1–3 (vigor 1900-01-01). Dangerous hunting while impaired:
both conduct and danger intentional 3 years / 360 days; danger by negligence 2 years / 240 days; conduct by
negligence 1 year / 120 days. -/
def art28 (conductNegligent dangerNegligent : Bool) : CrimeMax :=
  if conductNegligent then ⟨12, 120⟩ else if dangerNegligent then ⟨24, 240⟩ else ⟨36, 360⟩

/-- Source: Lei 173/1999 [corpo] art. 29 (vigor 1900-01-01). Hunting with BAC ≥ 1,2 g/l (cg/l ≥ 120):
1 year / 120 days, unless a more severe penalty applies. -/
def art29 : CrimeMax := ⟨12, 120⟩
/-- Source: Lei 173/1999 [corpo] art. 29 (vigor 1900-01-01). Crime threshold, cg/l. -/
def crimeBAC : Nat := 120

/-- Source: Lei 173/1999 [corpo] art. 30 n.ºs 1–2 (vigor 1900-01-01). Breach of art. 6 n.º 1, or hunting in
non-hunting land, conditioned land without consent, no-hunting areas or zones without lawful access:
6 months / 100 days. -/
def art30 : CrimeMax := ⟨6, 100⟩
/-- Source: Lei 173/1999 [corpo] art. 30 n.ºs 1–2 (vigor 1900-01-01). When art. 30 applies. -/
def art30Applies (a : Act6) (forbiddenGround : Bool) : Bool := prohibited6 a || forbiddenGround

/-- Source: Lei 173/1999 [corpo] art. 31 n.ºs 1–2 (vigor 1900-01-01). Auxiliaries outside art. 24 n.º 2, or
ferret outside art. 26 n.º 2: 6 months / 100 days. -/
def art31 : CrimeMax := ⟨6, 100⟩

/-- Source: Lei 173/1999 [corpo] art. 32 (vigor 1900-01-01). Hunting without the carta when required:
3 months / 90 days. -/
def art32 : CrimeMax := ⟨3, 90⟩

/-- Art. 28's three tiers are strictly ordered. -/
theorem art28_tiers :
    (art28 true false).lt (art28 false true) ∧ (art28 false true).lt (art28 false false) ∧
    art28 true true = art28 true false := by
  simp [art28, CrimeMax.lt, CrimeMax.le]

/-- Art. 28 n.ºs 1–2 are more severe than art. 29 (so art. 29 yields); n.º 3 is equal, not more severe. -/
theorem art28_more_severe_than_29 :
    art29.lt (art28 false false) ∧ art29.lt (art28 false true) ∧ art28 true false = art29 := by
  simp [art28, art29, CrimeMax.lt, CrimeMax.le]

/-! ## Art. 34 — contra-ordenações (escudos) -/

/-- Source: Lei 173/1999 [corpo] art. 34 n.º 1 a) (vigor 1900-01-01). Lower BAC bound of the contra-ordenação, cg/l. -/
def coBAC : Nat := 50
/-- Source: Lei 173/1999 [corpo] art. 34 n.º 2 a) (vigor 1900-01-01). Higher-frame BAC threshold (0,8 g/l), cg/l. -/
def highBAC : Nat := 80

/-- Outcome of a BAC test for someone hunting. -/
inductive AlcoholOutcome | none | coimaB | coimaA | crime
  deriving DecidableEq, Repr

/-- Source: Lei 173/1999 [corpo] art. 34 n.ºs 1 a), 2 a)–b) (vigor 1900-01-01); art. 29 (vigor 1900-01-01).
≥ 1,2 crime; [0,8; 1,2) frame a); [0,5; 0,8) frame b) (residual reading); below 0,5 nothing. -/
def alcoholOutcome (bac : Nat) : AlcoholOutcome :=
  if crimeBAC ≤ bac then .crime else if highBAC ≤ bac then .coimaA else if coBAC ≤ bac then .coimaB else .none

/-- Art. 34 n.º 1 a) and art. 29 partition BAC ≥ 0,5 g/l. -/
theorem alcohol_partition (bac : Nat) :
    (alcoholOutcome bac = .crime ↔ 120 ≤ bac) ∧
    ((alcoholOutcome bac = .coimaA ∨ alcoholOutcome bac = .coimaB) ↔ (50 ≤ bac ∧ bac < 120)) ∧
    (alcoholOutcome bac = .none ↔ bac < 50) := by
  unfold alcoholOutcome crimeBAC highBAC coBAC
  by_cases h1 : 120 ≤ bac <;> by_cases h2 : 80 ≤ bac <;> by_cases h3 : 50 ≤ bac <;>
    simp [h1, h2, h3] <;> omega

/-- Which coima of art. 34 n.º 1. -/
inductive Coima34 | alcoholA | alcoholB | minorNoAuth | art25 | managementPlans
  deriving DecidableEq, Repr

/-- Source: Lei 173/1999 [corpo] art. 34 n.º 2 a)–c) (vigor 1900-01-01). Coima frame (min, max) in escudos:
a) 30 000–150 000$; b) 15 000–75 000$; c) 5 000–750 000$, legal persons up to 9 000 000$. -/
def frame34 (k : Coima34) (legalPerson : Bool) : Nat × Nat :=
  match k with
  | .alcoholA => (30000, 150000)
  | .alcoholB => (15000, 75000)
  | _ => (5000, if legalPerson then 9000000 else 750000)

/-- Source: Lei 173/1999 [corpo] art. 34 n.º 3 (vigor 1900-01-01); DL 433/1982 [corpo] art. 18 n.º 3
(vigor 1995-10-01). Attempt and negligence: the consummated frame specially attenuated (both limits halved). -/
def frame34Eff (k : Coima34) (legalPerson attemptOrNeg : Bool) : Nat × Nat :=
  let f := frame34 k legalPerson
  if attemptOrNeg then (f.1 / 2, f.2 / 2) else f

/-- Halving is exact for every frame, so `frame34Eff` agrees with RGCO art. 18 n.º 3 (`attenAllows`). -/
theorem atten_exact (k : Coima34) (lp : Bool) (c : Nat) :
    (let f := frame34Eff k lp true; f.1 ≤ c ∧ c ≤ f.2) ↔
      Law.Coimas.attenAllows (frame34 k lp).1 (frame34 k lp).2 c := by
  cases k <;> cases lp <;> simp [frame34Eff, frame34, Law.Coimas.attenAllows] <;> omega

/-- The attenuated a) frame is exactly the b) frame. -/
theorem atten_a_eq_b (lp : Bool) : frame34Eff .alcoholA lp true = frame34Eff .alcoholB lp false := by
  cases lp <;> rfl

/-- Literal reading of n.º 2 b) ("igual ou superior a 0,5 g/l") also covers BAC ≥ 0,8: then both frames
would apply, overlapping on [30 000; 75 000]$, and a 20 000$ coima would be admissible only under b). -/
theorem literal_overlap :
    (frame34 .alcoholA false).1 ≤ (frame34 .alcoholB false).2 ∧
    (frame34 .alcoholB false).1 ≤ 20000 ∧ 20000 < (frame34 .alcoholA false).1 := by decide

/-- Art. 34 n.º 2 c) maxima equal the escudo equivalents of the RGCO art. 17 n.ºs 1–2 default maxima
(3 740,98 € and 44 891,81 €). -/
theorem c_maxima_are_rgco_defaults :
    Law.Coimas.roundsFromPTE Law.Coimas.rgcoMaxNat (frame34 .art25 false).2 ∧
    Law.Coimas.roundsFromPTE Law.Coimas.rgcoMaxLeg (frame34 .art25 true).2 := by decide

/-! ## Art. 35 — accessory sanctions -/

/-- Source: Lei 173/1999 [corpo] art. 35 n.ºs 2, 8 (vigor 1900-01-01). Interdiction of hunting and inhibition
from concessionaire bodies: 3 to 5 years. -/
def accessoryYearsOk (years : Nat) : Bool := decide (3 ≤ years ∧ years ≤ 5)

/-- Source: Lei 173/1999 [corpo] art. 35 n.º 4 (vigor 1900-01-01). With a suspended sentence the interdiction
still runs; forfeiture runs unless the court extends the suspension to it. -/
def accessoryEffective (suspended interdicted forfeiture suspensionCoversForfeiture : Bool) : Bool × Bool :=
  (interdicted, forfeiture && !(suspended && suspensionCoversForfeiture))

theorem suspension_never_lifts_interdiction (s f c : Bool) :
    (accessoryEffective s true f c).1 = true := rfl

/-! ## Art. 36 — voluntary payment and deposit -/

/-- Source: Lei 173/1999 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Voluntary payment at the minimum applicable. -/
def voluntaryPayment (k : Coima34) (lp attemptOrNeg : Bool) : Nat := (frame34Eff k lp attemptOrNeg).1

/-- Source: Lei 173/1999 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Non-resident who does not pay voluntarily:
deposit equal to the maximum of the coima. -/
def nonResidentDeposit (k : Coima34) (lp attemptOrNeg : Bool) : Nat := (frame34Eff k lp attemptOrNeg).2

/-- Source: Lei 173/1999 [corpo] art. 36 n.ºs 2–4 (vigor 1900-01-01). Objects stay seized when a non-resident
neither paid voluntarily nor deposited, until deposit, payment or acquittal. -/
def objectsSeized (nonResident paidVoluntarily deposited paidLater acquitted : Bool) : Bool :=
  nonResident && !paidVoluntarily && !deposited && !paidLater && !acquitted

/-- The deposit is never below the voluntary payment. -/
theorem payment_le_deposit (k : Coima34) (lp an : Bool) :
    voluntaryPayment k lp an ≤ nonResidentDeposit k lp an := by
  cases k <;> cases lp <;> cases an <;> decide

/-! ## Arts. 46, 50, 53 — dates -/

/-- Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). End of a period of `n` years from `t`: the
corresponding day, or the last day of the month if there is none. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Source: Lei 173/1999 [corpo] art. 53 (vigor 1900-01-01). Publication date (DR n.º 221/1999 of 1999-09-21). -/
def publication : Date := ⟨1999, 9, 21⟩

/-- Source: Lei 173/1999 [corpo] art. 46 (vigor 1900-01-01). Government must regulate within one
year of publication; the last day. -/
def regulationDeadline : Date := passaFim (addYears publication 1)

/-- Source: Lei 173/1999 [corpo] art. 53 (vigor 1900-01-01). In force one year after publication; `dayAfter`
selects the reading that starts on the day after the year ends. -/
def vigorStart (dayAfter : Bool) : Date :=
  if dayAfter then (addYears publication 1).addDays 1 else addYears publication 1

/-- Source: Lei 173/1999 [corpo] art. 50 (vigor 1900-01-01). Conversion requests are timely up to 90
working days after publication of the development diplomas.
Source: DL 442/1991 [anexo] art. 72 n.º 1 (vigor 2015-04-07). The count of working days. -/
def conversionTimely (devPub request : Date) : Bool :=
  decide (devPub < request) && decide (request.toDays ≤ cpaEnd calendario false devPub.toDays 90)

/-- From 26 January 2000, with Good Friday and the holidays of 25 April and 1 May left out. -/
example : conversionTimely ⟨2000, 1, 26⟩ ⟨2000, 6, 5⟩ = true ∧
    conversionTimely ⟨2000, 1, 26⟩ ⟨2000, 6, 6⟩ = false := by
  decide +kernel

/-- The regulation deadline never falls after the start of vigor, under either reading. -/
theorem regulation_deadline_le_vigor (b : Bool) : regulationDeadline ≤ vigorStart b := by
  cases b <;> decide +kernel

end Law.Acts.Lei_173_1999.P007
