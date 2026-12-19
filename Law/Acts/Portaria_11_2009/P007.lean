import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 11/2009 (organisations of the hunting sector, CCTC, CNHT) — arts. 3–6, 9, 11–13

## Formalized
* art. 3 — 1st-level OSC: national confederations/federations (n.º 2 a)–d)) and national associations
  of tourist hunting zones (n.º 3 a)–c)) (`level1`).
* art. 4 — 2nd-level OSC (n.ºs 1–3) and 3rd-level OSC (n.º 4) (`level2`, `level3`).
* art. 5 — five-year validity of 1st/2nd-level registration and the annual acta (n.º 2), single level
  (n.º 4) (`registrationInForce`, `actasOk`, `registrationAllowed`).
* art. 6 — who may be credentialed / sign protocols (n.ºs 1–3, 5) and the 30 % cap on transfers
  (n.º 4) (`mayContractFirstLevel`, `mayProtocolSecondLevel`, `art6Cap`).
* art. 9 — five-year CCTC mandate, 18-month rotating presidency, composition (`cctcPresident`,
  `cctcSize`).
* art. 11 — CNHT composition, report deadline (31 March), transitional deadlines in dias úteis
  (n.ºs 8–9), no remuneration (`cnhtSize`, `reportOnTime`, `firstMeetingDeadline`,
  `representativesDeadline`).
* art. 12 n.º 3 — 0,15 % cap on CNHT protocol transfers (`art12Cap`).
* art. 13 — 2009-only 30 % cap on total annual-licence revenue (`art13Cap`).

## Modelling choices / readings
* "mais de N anos" is tested on dates: the evaluation date is after the start date shifted by N years
  (`moreThanYears`); Feb 29 shifted to a common year compares as after Feb 28, consistent with CC 279 c).
* Percentages of districts / tourist zones are cross-multiplied (`2·d > total` for "mais de 50 %");
  the number of districts of the mainland is a parameter (not in the text).
* "maioritariamente", "competências delegadas", "organização de modalidade específica" and the
  absence of other funding (art. 6 n.º 5) are `Bool` inputs.
* Art. 4 n.º 4 says "todas as federações e associações": confederations are not listed, so a
  confederation meeting no other condition gets no level (kept literal).
* Art. 5 n.º 2 annual acta: read as one acta for every calendar year after the registration year
  up to the evaluation year.
* Art. 6 n.º 4 / art. 13: money in cents, rates in milli-percent; caps kept exact (`Law.scaled`).
  Art. 13 is "sem prejuízo" of art. 6 n.º 4, read cumulatively (`cap2009`).
* Art. 11 n.ºs 8–9: "dias úteis" counted Monday–Friday minus holidays of a calendar parameter
  (`Law.Prazos.addC`); the publication day of the amending portaria is a parameter (not read).
* CCTC rotation (art. 9 n.º 2): president for month `m` of the mandate is OSC `(m / 18) % n`.

## Notes (not findings)
* `level1_tourist_also_level2`: art. 4 n.º 2 lacks the "não preenchendo as condições definidas no
  artigo 3.º" proviso of n.º 1, so every 1st-level tourist-zone association (≥ 200 000 ha) also meets
  n.º 2 (> 50 000 ha). `level2_level3_overlap`: art. 4 n.º 4 excludes only n.ºs 1 and 2, not n.º 3, so a
  hunters' association meeting n.º 3 is both 2nd and 3rd level. Art. 5 n.º 4 (one level only) resolves
  both for registration purposes, so these are drafting slips.
* `rotation_skips_fifth`, `fourth_turn_short`: with 5 or more 1st-level OSCs, a 60-month mandate fits
  only 4 turns of 18 months (the 4th lasts 6 months); the text does not say whether rotation carries
  over between mandates.
* `first_level_controls_college_iff`: in the college of art. 9 n.º 3 (which picks the up-to-10
  personalities of n.º 4) 1st-level OSCs are a strict majority iff there are at least 5 of them.
* `representatives_before_meeting`: art. 11 n.º 9 deadline (20 dias úteis) always falls before the
  n.º 8 first-meeting deadline (30 dias úteis), for every calendar.
* `art13_idle_if_total_ge_mb`: art. 13 only binds if 30 % of total licence revenue is below the
  art. 6 n.º 4 cap; when total revenue (all channels) ≥ last year's Multibanco revenue it is idle.
  Art. 12 n.º 3 does not say which year's revenue (unlike art. 6 n.º 4): parameter.
* Art. 5 n.º 2 sets no validity for 3rd-level registrations. Art. 11 n.ºs 8–9 are spent transitional
  rules of the amending portaria. DB label of art. 11 is garbled («ional de troféus de caça maior»).

## Left out
Art. 5 n.ºs 1, 3 (creation of the register; conditions by despacho), art. 6 n.º 6 (amounts set in each
protocol), art. 9 n.ºs 5–6 and art. 11 n.ºs 1, 4, 7 (internal organisation), art. 12 n.ºs 1–2.

## Findings
None.
-/

namespace Law.Acts.Portaria_11_2009.P007

open Law Law.Prazos

/-! ## Arts. 3–4: levels of the OSC -/

/-- Legal form of the organisation. -/
inductive Kind
  | confederation
  | federation
  | touristZoneAssoc   -- associação de zonas de caça turística
  | hunterAssoc        -- associação de caçadores
  | otherAssoc
  | other
  deriving DecidableEq, Repr

/-- Facts about one organisation of the hunting sector at the evaluation date. -/
structure OSC where
  kind : Kind
  /-- represents mainly associative hunting zones (art. 3 n.º 2) -/
  mainlyAssociativeZones : Bool
  /-- represents mainly tourist hunting zones (art. 3 n.º 3) -/
  mainlyTouristZones : Bool
  /-- represents managing entities of associative or municipal hunting zones (art. 4 n.º 1 a)) -/
  representsAssocMunicipal : Bool
  /-- mainland districts with associative structures (art. 3 n.º 2 a)) -/
  districtsStructures : Nat
  /-- mainland districts where associative structures have their seat (art. 4 n.º 1 b)) -/
  districtsSeat : Nat
  /-- associations and managing entities within it (art. 3 n.º 2 b)) -/
  assocAndManagers : Nat
  /-- associations represented (art. 4 n.º 1 c)) -/
  associations : Nat
  hunters : Nat
  /-- tourist hunting zones represented (art. 3 n.º 3 a)) -/
  touristZones : Nat
  /-- area represented, in hectares -/
  areaHa : Nat
  /-- constitution / start of continuous work and operation -/
  founded : Date
  /-- date competences were delegated by the State, if any (art. 4 n.º 3) -/
  delegatedSince : Option Date
  /-- organisation of hunters of a specific modality (art. 4 n.º 4) -/
  specificModality : Bool

/-- "há mais de `n` anos": `now` is strictly after `start` shifted by `n` years. -/
def moreThanYears (start now : Date) (n : Nat) : Bool :=
  decide ((⟨start.y + n, start.m, start.d⟩ : Date) < now)

/-- Source: Portaria 11/2009 [corpo] art. 3 n.º 2 (vigor 1900-01-01). National confederation/federation:
mainly associative zones and, cumulatively, structures in > 50 % of mainland districts, > 500 associations
and managing entities, > 50 000 hunters, constituted and working for > 10 years. -/
def nationalConfederation (totalDistricts : Nat) (now : Date) (o : OSC) : Bool :=
  (o.kind == .confederation || o.kind == .federation) && o.mainlyAssociativeZones &&
  decide (2 * o.districtsStructures > totalDistricts) && decide (o.assocAndManagers > 500) &&
  decide (o.hunters > 50000) && moreThanYears o.founded now 10

/-- Source: Portaria 11/2009 [corpo] art. 3 n.º 3 (vigor 1900-01-01). National association of tourist
hunting zones: mainly tourist zones and, cumulatively, > 30 % of existing tourist zones, area not below
200 000 ha, constituted and working for > 10 years. -/
def nationalTouristAssoc (existingTouristZones : Nat) (now : Date) (o : OSC) : Bool :=
  o.kind == .touristZoneAssoc && o.mainlyTouristZones &&
  decide (100 * o.touristZones > 30 * existingTouristZones) && decide (o.areaHa ≥ 200000) &&
  moreThanYears o.founded now 10

/-- Context of the evaluation: number of mainland districts, existing tourist zones, date. -/
structure Ctx where
  totalDistricts : Nat
  existingTouristZones : Nat
  now : Date

/-- Source: Portaria 11/2009 [corpo] art. 3 n.º 1 (vigor 1900-01-01). 1st level: a) national
confederations/federations (n.º 2) or b) national associations of tourist hunting zones (n.º 3). -/
def level1 (c : Ctx) (o : OSC) : Bool :=
  nationalConfederation c.totalDistricts c.now o || nationalTouristAssoc c.existingTouristZones c.now o

/-- Source: Portaria 11/2009 [corpo] art. 4 n.º 1 (vigor 1900-01-01). 2nd level, n.º 1: not 1st level
and, cumulatively, a confederation/federation of associative or municipal zone managers, seats in > 25 %
of mainland districts, > 200 associations, > 12 000 hunters. -/
def art4n1 (c : Ctx) (o : OSC) : Bool :=
  !level1 c o && (o.kind == .confederation || o.kind == .federation) && o.representsAssocMunicipal &&
  decide (4 * o.districtsSeat > c.totalDistricts) && decide (o.associations > 200) &&
  decide (o.hunters > 12000)

/-- Source: Portaria 11/2009 [corpo] art. 4 n.º 2 (vigor 1900-01-01). 2nd level, n.º 2: associations of
tourist hunting zones representing > 50 000 ha (no proviso excluding 1st level). -/
def art4n2 (o : OSC) : Bool := o.kind == .touristZoneAssoc && decide (o.areaHa > 50000)

/-- Source: Portaria 11/2009 [corpo] art. 4 n.º 3 (vigor 1900-01-01). 2nd level, n.º 3: hunters'
associations existing and operating for > 10 years with competences delegated by the State > 5 years ago. -/
def art4n3 (now : Date) (o : OSC) : Bool :=
  o.kind == .hunterAssoc && moreThanYears o.founded now 10 &&
  (match o.delegatedSince with
   | some d => moreThanYears d now 5
   | none => false)

/-- Source: Portaria 11/2009 [corpo] art. 4 n.ºs 1-3 (vigor 1900-01-01). 2nd level. -/
def level2 (c : Ctx) (o : OSC) : Bool := art4n1 c o || art4n2 o || art4n3 c.now o

/-- A federation or association in the sense of art. 4 n.º 4 ("federações e associações"). -/
def isFedOrAssoc : Kind → Bool
  | .federation | .touristZoneAssoc | .hunterAssoc | .otherAssoc => true
  | _ => false

/-- Source: Portaria 11/2009 [corpo] art. 4 n.º 4 (vigor 1900-01-01). 3rd level: federations and
associations outside art. 3 and art. 4 n.ºs 1 and 2 (n.º 3 is not excluded), and organisations of hunters
of specific modalities. -/
def level3 (c : Ctx) (o : OSC) : Bool :=
  (isFedOrAssoc o.kind && !level1 c o && !art4n1 c o && !art4n2 o) || o.specificModality

/-- Every 1st-level tourist-zone association also meets art. 4 n.º 2 (≥ 200 000 ha > 50 000 ha). -/
theorem level1_tourist_also_level2 (c : Ctx) (o : OSC)
    (h : nationalTouristAssoc c.existingTouristZones c.now o = true) : level2 c o = true := by
  simp only [nationalTouristAssoc, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  have : art4n2 o = true := by
    simp only [art4n2, Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq]; exact ⟨h.1.1.1.1, by omega⟩
  simp [level2, this]

/-- A hunters' association meeting art. 4 n.º 3 is both 2nd and 3rd level. -/
theorem level2_level3_overlap (c : Ctx) (o : OSC) (h : art4n3 c.now o = true) :
    level2 c o = true ∧ level3 c o = true := by
  have hk : o.kind = .hunterAssoc := by
    simp only [art4n3, Bool.and_eq_true, beq_iff_eq] at h; exact h.1.1
  refine ⟨by simp [level2, h], ?_⟩
  have h1 : level1 c o = false := by
    simp [level1, nationalConfederation, nationalTouristAssoc, hk]
  have h2 : art4n1 c o = false := by simp [art4n1, hk]
  have h3 : art4n2 o = false := by simp [art4n2, hk]
  simp [level3, isFedOrAssoc, hk, h1, h2, h3]

/-! ## Art. 5: register -/

inductive Level | one | two | three
  deriving DecidableEq, Repr

/-- Source: Portaria 11/2009 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Registration of 1st/2nd-level OSC is
valid for five years from registration (no period is set for 3rd level). -/
def registrationInForce (lvl : Level) (reg now : Date) : Bool :=
  match lvl with
  | .three => decide (reg ≤ now)
  | _ => decide (reg ≤ now) && decide (now < addMonths reg 60)

/-- Source: Portaria 11/2009 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Annual acta of the general meeting
confirming the conditions: one for every calendar year after the registration year up to `now`. -/
def actasOk (reg now : Date) (delivered : Nat → Bool) : Prop :=
  ∀ y, reg.y < y → y ≤ now.y → delivered y = true

/-- Source: Portaria 11/2009 [corpo] art. 5 n.º 4 (vigor 1900-01-01). The same entity may register in one
level only, and only in a level it meets. -/
def registrationAllowed (c : Ctx) (o : OSC) (lvls : List Level) : Bool :=
  decide (lvls.length ≤ 1) && lvls.all fun
    | .one => level1 c o
    | .two => level2 c o
    | .three => level3 c o

/-! ## Art. 6: credentialing, protocols, transfers cap -/

/-- Source: Portaria 11/2009 [corpo] art. 6 n.ºs 1-3 (vigor 1900-01-01). Credentialing (n.º 1), management
protocols (n.º 2) and programme protocols (n.º 3) are open only to 1st-level OSC (and are discretionary). -/
def mayContractFirstLevel (lvl : Level) (afnDecides : Bool) : Bool := lvl == .one && afnDecides

/-- Source: Portaria 11/2009 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Protocols with 2nd-level OSC only if
they did not benefit from specific protocols or funding through linkage/affiliation to a 1st-level OSC or a
protocol signatory with the AFN. -/
def mayProtocolSecondLevel (lvl : Level) (benefitedViaFirstLevel afnDecides : Bool) : Bool :=
  lvl == .two && !benefitedViaFirstLevel && afnDecides

/-- Source: Portaria 11/2009 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Transfers for the n.º 3 instruments in
a year ≤ 30 % of the previous year's Multibanco revenue from annual hunter licence fees. -/
def art6Cap (transfers mbPrevYear : Cents) : Prop :=
  transfers * 100000 ≤ scaled mbPrevYear 30000

/-- Source: Portaria 11/2009 [corpo] art. 12 n.º 3 (vigor 1900-01-01). CNHT protocol transfers per year
≤ 0,15 % of Multibanco revenue from annual hunter licence fees (year not stated: parameter). -/
def art12Cap (transfers mbRevenue : Cents) : Prop :=
  transfers * 100000 ≤ scaled mbRevenue 150

/-- Source: Portaria 11/2009 [corpo] art. 13 (vigor 1900-01-01). For 2009 only, transfers ≤ 30 % of the
total revenue from annual licence fees (all channels). -/
def art13Cap (year : Nat) (transfers totalRevenue : Cents) : Prop :=
  year = 2009 → transfers * 100000 ≤ scaled totalRevenue 30000

/-- Source: Portaria 11/2009 [corpo] art. 13 (vigor 1900-01-01). "Sem prejuízo" of art. 6 n.º 4: in 2009
both caps apply. -/
def cap2009 (transfers mbPrevYear totalRevenue : Cents) : Prop :=
  art6Cap transfers mbPrevYear ∧ art13Cap 2009 transfers totalRevenue

theorem art13_idle_if_total_ge_mb (t mb tot : Cents) (h : mb ≤ tot) :
    cap2009 t mb tot ↔ art6Cap t mb := by
  unfold cap2009 art6Cap art13Cap scaled
  constructor
  · exact fun h' => h'.1
  · intro h1; refine ⟨h1, fun _ => ?_⟩
    simp only [Cents] at *; omega

/-! ## Art. 9: CCTC -/

/-- Source: Portaria 11/2009 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The CCTC mandate lasts five years. -/
def cctcMandateEnd (start : Date) : Date := addMonths start 60

/-- Source: Portaria 11/2009 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Rotating presidency by 1st-level OSC
in periods of 18 months: index of the president in month `m` of the mandate, with `n` 1st-level OSC. -/
def cctcPresident (n m : Nat) : Nat := (m / 18) % n

/-- Source: Portaria 11/2009 [corpo] art. 9 n.ºs 3-4 (vigor 1900-01-01). Members: AFN director (1), one per
1st-level OSC, three for 2nd/3rd levels, and up to 10 personalities. -/
def cctcSize (firstLevel personalities : Nat) : Option Nat :=
  if personalities ≤ 10 then some (1 + firstLevel + 3 + personalities) else none

/-- With ≥ 5 first-level OSC, the fifth in rotation order never presides within one 60-month mandate. -/
theorem rotation_skips_fifth (n m : Nat) (hn : 5 ≤ n) (hm : m < 60) : cctcPresident n m ≠ 4 := by
  unfold cctcPresident
  have : m / 18 ≤ 3 := by omega
  rw [Nat.mod_eq_of_lt (by omega)]; omega

/-- The fourth turn inside a mandate lasts only months 54–59 (6 months). -/
theorem fourth_turn_short (n m : Nat) (hn : 4 ≤ n) (hm : m < 60) :
    cctcPresident n m = 3 ↔ 54 ≤ m := by
  unfold cctcPresident
  rw [Nat.mod_eq_of_lt (by omega)]; omega

/-- In the college of art. 9 n.º 3 (1 + n + 3 members), 1st-level OSC are a strict majority iff n ≥ 5. -/
theorem first_level_controls_college_iff (n : Nat) : 2 * n > 1 + n + 3 ↔ 5 ≤ n := by omega

/-! ## Art. 11: CNHT -/

/-- Source: Portaria 11/2009 [corpo] art. 11 n.ºs 2-3 (vigor 2012-10-11). Members: ICNF (1), president of
the Clube Português de Monteiros (1), one per 1st-level OSC, two for 2nd/3rd levels, one for the regional
big-game clubs, and up to 10 personalities appointed for 3 years. -/
def cnhtSize (firstLevel personalities : Nat) : Option Nat :=
  if personalities ≤ 10 then some (1 + 1 + firstLevel + 2 + 1 + personalities) else none

/-- Source: Portaria 11/2009 [corpo] art. 11 n.º 3 (vigor 2012-10-11). Personalities serve 3 years,
renewable. -/
def personalityTermEnd (appointed : Date) : Date := addMonths appointed 36

/-- Source: Portaria 11/2009 [corpo] art. 11 n.ºs 5-6 (vigor 2012-10-11). The annual report on year `y`
must reach the ICNF by 31 March of year `y + 1`. -/
def reportOnTime (y : Nat) (delivered : Date) : Bool := decide (delivered ≤ ⟨y + 1, 3, 31⟩)

/-- Source: Portaria 11/2009 [corpo] art. 11 n.º 8 (vigor 2012-10-11). First meeting (electing the new
president) within 30 dias úteis after publication of the (amending) portaria; days as `Date.toDays`. -/
def firstMeetingDeadline (C : Cal) (pub : Nat) : Nat := addC C.biz pub 30

/-- Source: Portaria 11/2009 [corpo] art. 11 n.º 9 (vigor 2012-10-11). Entities of n.º 2 name their
representatives within 20 dias úteis after publication. -/
def representativesDeadline (C : Cal) (pub : Nat) : Nat := addC C.biz pub 20

/-- Source: Portaria 11/2009 [corpo] art. 11 n.º 10 (vigor 2012-10-11). Participation in meetings is
unpaid. -/
def cnhtRemuneration : Cents := 0

theorem representatives_before_meeting (C : Cal) (pub : Nat) :
    representativesDeadline C pub < firstMeetingDeadline C pub :=
  addC_strict C.biz pub (by decide)

end Law.Acts.Portaria_11_2009.P007
