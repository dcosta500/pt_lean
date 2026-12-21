import Law.Common

/-!
# Varios batch 1986: Portarias 696/2009, 1194/2009, 1308/2010, 275-B/2011, 340/2012, 97/2015, 309/2015,
# 172-A/2015, 293/2017

## Articles formalized
* Portaria 696/2009 [corpo] 4-B: certidão permanente subscription/renewal fees (1, 3, 5 years: 10, 20, 40 €).
* Portaria 1194/2009 [anexo] 13, 15, 23, 29, 42 (GNR heraldry): ogival shield geometry (centres at the thirds of
  the horizontal median, radius two thirds of it), helm height = shield width, position of honour insignia and
  the one-insignia cap, the reference size of the bandeira de arvorar (1/7 to 1/5 of the mast), the law of
  tinctures and the law of proportions (1/4 or 1/6 of the width, pieces halved).
* Portaria 1308/2010 [corpo] 1: 2011 transitional interruptibility regime (dispensation window, installation
  deadline 2011-11-30, anticipation with at least 60 days' notice, contract ceases on failure). Spent rule.
* Portaria 275-B/2011 [corpo] 4, 6, 7: ASECE maintenance (tarifa social accumulation keeps eligibility; 5 and 10
  business-day deadlines), transitional effect date (2011), information duty scope (≤ 4,6 kVA / ≤ 500 m3, by
  2011-11-30) and the address presumption.
* Portaria 340/2012 [corpo] 4, 5, 7: CFT-ARS composition (6 to 8 members, equal numbers of doctors and
  pharmacists, both Ordens represented, CSP practitioners), 3-year mandates; monthly meetings, extraordinary
  convening, minimum weekly hours by population; entry into force and the 60-day start deadline.
* Portaria 97/2015 [corpo] 4: CUR gas supply obligation (≤ 10 000 m3/year, no switch) until 2027-12-31.
* Portaria 309/2015 [anexo4] 4-A: pousada category by building classification; dispensation from category by
  establishment type (allowed star levels, 20 % of optional points from "5. Qualidade e Sustentabilidade").
* Portaria 172-A/2015 [decreto] 4, 10, 14, 15, 16, 19: eligibility of entities, 5-business-day supplement,
  60-day contract signature, 15 July / 15 September duties, single renewal (end of February, no more turmas,
  60-day answer), 90 097,61 € per turma and year, 30-day restitution.
* Portaria 293/2017 [corpo] 4: 30-day notification by the AT; aptness for the SVAT.

## Triaged
* Portaria 1194/2009 [anexo] 11 (pure blazon of the arms), Portaria 172-A/2015 [decreto] 1 (object/competence).

## Modelling choices and readings
* Day periods use `Date.toDays`; "no prazo de N dias a contar de X" = `toDays t ≤ toDays X + N`.
  Business-day counts ("dias úteis") are given as counts (inputs), since holidays are not in the text.
* Heraldry: lengths are integers in an arbitrary unit; the text gives no list of which tinctures are metals or
  colours in art. 42, so the category is an input (`TinctureKind`). "Cerca de um quarto" (art. 23) and "dimensões
  aproximadas" (art. 29) are kept as exact reference values with a Bool for compliance by judgment where needed.
* Portaria 1308/2010 art. 1 n.º 5: the anticipated date replaces 30 November in every paragraph (dispensation end
  and installation deadline); the text says only "a data de 30 de Novembro pode ser antecipada".
* Portaria 275-B/2011 art. 4 n.º 5: the period runs from the information of n.º 3, or of n.º 4 where
  that applies; the reference to n.º 4 alone is also modelled, only to compare (see Findings).
* Portaria 340/2012 art. 4 n.º 5 "renováveis por igual período" is read as one renewal (max 6 years); the
  alternative (repeatable) is the input `repeatable`.
* Portaria 309/2015 art. 4-A n.º 2: "devendo 20 % da pontuação ... resultar" is read as at least 20 %.
* Portaria 172-A/2015 art. 15 n.º 2: "até ao final do mês de fevereiro" = last day of February of the term year.

## Notes (not findings)
* Portaria 340/2012 art. 4: with members only doctors and pharmacists (n.º 1) in equal number (n.º 4 a)), a
  7-member commission is impossible although n.º 2 allows 6 to 8 (`cft_size_even`). Harmless dead value.
* Portaria 340/2012 art. 5 n.º 5: an ARS with more than 500 000 inhabitants also has more than 250 000; the 80 h
  floor absorbs the 40 h floor (`hours_floor_mono`). No floor below 250 001 inhabitants.
* Portaria 275-B/2011 art. 7 n.º 2 says "consumo igual ou inferior a 4,6 kVA" (kVA is a power): read as power,
  as in n.º 1.
* Portaria 1194/2009 art. 13: the ogive's point lies below the bottom edge of the construction square
  (`ogive_point_below_square`): geometry, not an error.

## Findings
* Portaria 275-B/2011 art. 4 n.º 5 has a wrong reference: the 10 business days run «após a recepção
  da informação prevista no número anterior», but n.º 4 has only the declaration for an abono de
  família processed «fora do sistema de informação da segurança social». The information that
  suppliers ask for and receive is that of n.º 3 («a informação solicitada nos termos do número
  anterior»). The clients of the general path are not left without a deadline: n.º 5 orders one
  communication for all of them. `literal_no_deadline_general_path` only shows what the reference
  leaves out. The text is that of Portaria 278-B/2014, which is not in the DB. DL 102/2011, which
  the DB shows as revoked by Lei 7-A/2016 art. 215 n.º 1 l), created the support, so the article no
  longer has effects.

## Left out
* Art. 1194/2009 art. 42 c)–e) (stylisation, simplicity: judgment), art. 23 n.º 1 b) "cerca de" tolerance.
* Portaria 340/2012 art. 4 n.º 4 b)–d) beyond the CSP requirement, art. 5 n.º 6–9 (information access).
-/

namespace Law.Acts.Varios.P1986

open Law

/-- Whole days from `a` to `b` are within `n` days: `b ≤ a + n`. -/
def withinDays (a b : Date) (n : Nat) : Bool := b.toDays ≤ a.toDays + n

/-! ## Portaria 696/2009 art. 4-B -/

/-- Subscription periods of the certidão permanente. -/
inductive Periodo | umAno | tresAnos | cincoAnos
  deriving DecidableEq, Repr

/-- Source: Portaria 696/2009 [corpo] art. 4-B n.º 1 (vigor 2015-11-01). Fee per subscription or renewal request. -/
def taxaCertidao : Periodo → Cents
  | .umAno => 1000
  | .tresAnos => 2000
  | .cincoAnos => 4000

/-- Longer subscriptions are cheaper per year: 10 €/yr, ≈ 6,67 €/yr, 8 €/yr. The 5-year option costs more per
year than the 3-year option (40/5 = 8 > 20/3). -/
theorem five_year_dearer_per_year_than_three :
    taxaCertidao .cincoAnos * 3 > taxaCertidao .tresAnos * 5 := by decide

/-! ## Portaria 1194/2009 (GNR heraldry) -/

/-- Source: Portaria 1194/2009 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Ogival shield on a square of side
`6*u`, horizontal median from x=0 to x=6u: the two arc centres are at the thirds (2u, 4u) and the radius is two
thirds of the median (4u). Returns (left centre, right centre, radius). -/
def ogiveConstruction (u : Nat) : Nat × Nat × Nat := (2 * u, 4 * u, 4 * u)

/-- Each arc passes through the opposite side of the square at the median height, with a horizontal radius
there, so it continues the side tangentially. -/
theorem ogive_arcs_meet_opposite_sides (u : Nat) :
    let (cl, cr, r) := ogiveConstruction u
    cl + r = 6 * u ∧ cr = r := by
  simp [ogiveConstruction]; omega

/-- The point of the ogive (x = 3u) lies at depth d below the median with d² = r² − u² = 15u², which exceeds the
half side (3u)² = 9u²: the point extends below the construction square. -/
theorem ogive_point_below_square (u : Nat) (hu : 0 < u) :
    let (cl, _, r) := ogiveConstruction u
    r * r - (3 * u - cl) * (3 * u - cl) > (3 * u) * (3 * u) := by
  simp only [ogiveConstruction]
  have h1 : 3 * u - 2 * u = u := by omega
  rw [h1]
  have : u * u > 0 := Nat.mul_pos hu hu
  have e1 : 4 * u * (4 * u) = 16 * (u * u) := by rw [Nat.mul_mul_mul_comm]
  have e2 : 3 * u * (3 * u) = 9 * (u * u) := by rw [Nat.mul_mul_mul_comm]
  rw [e1, e2]; omega

/-- Source: Portaria 1194/2009 [anexo] art. 15 n.º 2 (vigor 1900-01-01). The helm sits on the middle of the top
edge of the shield and its height equals the shield's width. -/
def helmCompliant (shieldWidth helmHeight : Nat) (centredOnTopEdge : Bool) : Bool :=
  helmHeight == shieldWidth && centredOnTopEdge

/-- Kinds of honour insignia. -/
inductive Insignia | colar | cruz | medalha
  deriving DecidableEq, Repr

/-- Placement of an insignia relative to the shield. -/
inductive Placement | aroundFromCorners | behindShield | pendantFromPoint
  deriving DecidableEq, Repr

/-- Source: Portaria 1194/2009 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Required placement by kind. -/
def insigniaPlacement : Insignia → Placement
  | .colar => .aroundFromCorners
  | .cruz => .behindShield
  | .medalha => .pendantFromPoint

/-- Source: Portaria 1194/2009 [anexo] art. 23 n.º 1 b) (vigor 1900-01-01). Reference visible length of each
cross extremity: about a quarter of the shield width (exact reference value). -/
def crossExtremityRef (shieldWidth : Nat) : Nat := shieldWidth / 4

/-- Source: Portaria 1194/2009 [anexo] art. 23 n.º 1-2 (vigor 1900-01-01). Arms with these insignia (each with
the placement used) comply: at most one insignia, placed as its kind requires. -/
def insigniaCompliant (xs : List (Insignia × Placement)) : Bool :=
  xs.length ≤ 1 && xs.all (fun p => insigniaPlacement p.1 == p.2)

/-- The GNR arms of art. 11 (collar of the Torre e Espada around the shield) satisfy art. 23. -/
example : insigniaCompliant [(.colar, .aroundFromCorners)] = true := by decide

/-- Two insignia never comply, whatever their kinds and placements. -/
theorem two_insignia_never (a b : Insignia × Placement) : insigniaCompliant [a, b] = false := by
  simp [insigniaCompliant]

/-- Source: Portaria 1194/2009 [anexo] art. 29 n.º 2-3 (vigor 1900-01-01). The bandeira de arvorar is square;
reference side between one seventh and one fifth of the mast height (approximate, a reference only: "pode"). -/
def flagWithinReference (side mastHeight : Nat) : Bool :=
  5 * side ≤ mastHeight && mastHeight ≤ 7 * side

/-- The reference band is never empty: for every mast height divisible by 5 the side H/5 fits. -/
theorem flag_reference_nonempty (k : Nat) : flagWithinReference k (5 * k) = true := by
  simp [flagWithinReference]; omega

/-- Heraldic tincture categories (art. 42 a)). Which tincture belongs to which is outside art. 42. -/
inductive TinctureKind | metal | cor | pele
  deriving DecidableEq, Repr

/-- Source: Portaria 1194/2009 [anexo] art. 42 a) (vigor 1900-01-01). Law of tinctures: metal on metal and
colour on colour are forbidden; furs combine with anything. -/
def mayJoin : TinctureKind → TinctureKind → Bool
  | .metal, .metal => false
  | .cor, .cor => false
  | _, _ => true

/-- The rule is symmetric, and a fur may always be joined. -/
theorem mayJoin_symm (a b : TinctureKind) : mayJoin a b = mayJoin b a := by
  cases a <;> cases b <;> rfl

theorem fur_always (a : TinctureKind) : mayJoin .pele a = true ∧ mayJoin a .pele = true := by
  cases a <;> decide

/-- Elements subject to the law of proportions. -/
inductive Element | peca | movel | figura
  deriving DecidableEq, Repr

/-- Source: Portaria 1194/2009 [anexo] art. 42 b) (vigor 1900-01-01). Law of proportions: the width of an
element is a quarter or a sixth of the shield width; pieces (only) may be halved (1/8, 1/12). -/
def proportionOk (e : Element) (shieldWidth w : Nat) : Bool :=
  4 * w == shieldWidth || 6 * w == shieldWidth ||
    (e == .peca && (8 * w == shieldWidth || 12 * w == shieldWidth))

/-- A halved width is legal for a piece but not for a móvel or figure. -/
example : proportionOk .peca 24 3 = true ∧ proportionOk .movel 24 3 = false := by decide

/-! ## Portaria 1308/2010 art. 1 (spent 2011 regime) -/

def start2011 : Date := ⟨2011, 1, 1⟩
def nominalEnd2011 : Date := ⟨2011, 11, 30⟩

/-- Source: Portaria 1308/2010 [corpo] art. 1 n.º 5 (vigor 1900-01-01). Effective end date: 30 November 2011,
anticipated to `newDate` only if installation conditions are met and the TSO's notice was given at least 60 days
before `newDate`. -/
def effectiveEnd (anticipation : Option (Date × Date)) (conditionsMet : Bool) : Date :=
  match anticipation with
  | some (notice, newDate) =>
      if conditionsMet && newDate.toDays < nominalEnd2011.toDays &&
          notice.toDays + 60 ≤ newDate.toDays then newDate else nominalEnd2011
  | none => nominalEnd2011

/-- Source: Portaria 1308/2010 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Interruptibility may be contracted on
the free market without art. 8 c) d) of Portaria 592/2010 on day `t` within the window. -/
def dispensationApplies (t endDate : Date) : Bool :=
  start2011.toDays ≤ t.toDays && t.toDays ≤ endDate.toDays

/-- Source: Portaria 1308/2010 [corpo] art. 1 n.º 3-4 (vigor 1900-01-01). The adhesion contract ceases unless
the equipment was installed by the effective end date. -/
def contractCeases (installedOn : Option Date) (endDate : Date) : Bool :=
  match installedOn with
  | some d => endDate.toDays < d.toDays
  | none => true

/-- Anticipation never extends the deadline. -/
theorem effectiveEnd_le (a : Option (Date × Date)) (c : Bool) :
    (effectiveEnd a c).toDays ≤ nominalEnd2011.toDays := by
  unfold effectiveEnd
  split
  · split
    · rename_i h; simp at h; omega
    · exact Nat.le_refl _
  · exact Nat.le_refl _

/-! ## Portaria 275-B/2011 -/

/-- Source: Portaria 275-B/2011 [corpo] art. 4 n.º 1-2 (vigor 2014-12-30). ASECE eligibility is kept while the
client also benefits from the tarifa social; otherwise it depends on the yearly (September) updated information. -/
def asecemaintained (accumulatesTarifaSocial updatedInfoEligible : Bool) : Bool :=
  accumulatesTarifaSocial || updatedInfoEligible

/-- Source: Portaria 275-B/2011 [corpo] art. 4 n.º 4 (vigor 2014-12-30). The managing entity issues the abono
declaration within at most 5 business days of the beneficiary's request. -/
def declarationOnTime (businessDaysTaken : Nat) : Bool := businessDaysTaken ≤ 5

/-- Source of the information on which the supplier acts. -/
inductive InfoSource | n3SocialSecurityAT | n4AbonoDeclaration
  deriving DecidableEq, Repr

/-- Source: Portaria 275-B/2011 [corpo] art. 4 n.º 5 (vigor 2014-12-30). Deadline (business days
after receipt of the information) for communicating non-eligible clients to the network operator.
The information of n.º 3 or n.º 4 starts it; `literal = true` takes the reference to the "número
anterior" as it is written (n.º 4 only), to compare. -/
def communicationDeadline (literal : Bool) : InfoSource → Option Nat
  | .n4AbonoDeclaration => some 10
  | .n3SocialSecurityAT => if literal then none else some 10

/-- Source: Portaria 275-B/2011 [corpo] art. 4 n.º 6 (vigor 2014-12-30). The supplier stops the discount within
10 business days of receiving the n.º 5 communication. -/
def cessationOnTime (businessDaysAfterCommunication : Nat) : Bool := businessDaysAfterCommunication ≤ 10

/-- Finding (wrong reference): the "número anterior" of n.º 5 leaves out the information of n.º 3,
the general path. The deadline of 10 business days applies to it all the same. -/
theorem literal_no_deadline_general_path :
    communicationDeadline true .n3SocialSecurityAT = none ∧
    communicationDeadline false .n3SocialSecurityAT = some 10 ∧
    ∀ l, communicationDeadline l .n4AbonoDeclaration = some 10 := by
  refine ⟨rfl, rfl, fun _ => rfl⟩

def oct1_2011 : Date := ⟨2011, 10, 1⟩
def dec31_2011 : Date := ⟨2011, 12, 31⟩

/-- Source: Portaria 275-B/2011 [corpo] art. 6 (vigor 1900-01-01). For requests made by 31 December 2011, the
discount takes effect on 1 October 2011 or on the later date the client became eligible. Later requests are not
governed by this article (`none`). -/
def asecEffectDate (requestDate eligibleFrom : Date) : Option Date :=
  if requestDate.toDays ≤ dec31_2011.toDays then
    some (if oct1_2011.toDays < eligibleFrom.toDays then eligibleFrom else oct1_2011)
  else none

/-- The effect date is never before 1 October 2011 nor before eligibility. -/
theorem asecEffect_bounds (r e d : Date) (h : asecEffectDate r e = some d) :
    oct1_2011.toDays ≤ d.toDays ∧ e.toDays ≤ d.toDays := by
  unfold asecEffectDate at h
  split at h
  · simp at h; subst h; split <;> omega
  · simp at h

/-- Source: Portaria 275-B/2011 [corpo] art. 7 n.º 1-2 (vigor 1900-01-01). Clients covered by the information
duty (by 30 November 2011, and for new contracts): BT normal with power ≤ 4,6 kVA (tenths of kVA) or low-pressure
gas with annual consumption ≤ 500 m3. -/
def infoDutyCovers (btNormalPowerTenthsKVA : Option Nat) (gasBPm3 : Option Nat) : Bool :=
  (match btNormalPowerTenthsKVA with | some p => p ≤ 46 | none => false) ||
  (match gasBPm3 with | some c => c ≤ 500 | none => false)

/-- Source: Portaria 275-B/2011 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Deadline for the information duty to
existing clients. -/
def infoDutyDeadline : Date := ⟨2011, 11, 30⟩

/-- Source: Portaria 275-B/2011 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Presumed permanent residence: the
address given by social security (a rebuttable presumption, so a proven different residence prevails). -/
def presumedResidence (ssAddress : String) (provenOther : Option String) : String :=
  provenOther.getD ssAddress

/-! ## Portaria 340/2012 (CFT-ARS) -/

/-- Composition of a CFT-ARS. -/
structure CFT where
  medicos : Nat
  farmaceuticos : Nat
  outros : Nat
  repOrdemMedicos : Bool
  repOrdemFarmaceuticos : Bool
  medicoCSP : Bool
  farmaceuticoCSP : Bool

/-- Source: Portaria 340/2012 [corpo] art. 4 n.º 1, 2, 4 a) b) (vigor 2017-03-31). Valid composition: doctors
and pharmacists only, both Ordens represented, 6 to 8 members, equal numbers, CSP doctors and pharmacists. -/
def cftValid (c : CFT) : Bool :=
  c.outros == 0 && c.repOrdemMedicos && c.repOrdemFarmaceuticos &&
  6 ≤ c.medicos + c.farmaceuticos && c.medicos + c.farmaceuticos ≤ 8 &&
  c.medicos == c.farmaceuticos && c.medicoCSP && c.farmaceuticoCSP

/-- A valid CFT-ARS has 6 or 8 members; 7 is unreachable. -/
theorem cft_size_even (c : CFT) (h : cftValid c = true) :
    c.medicos + c.farmaceuticos + c.outros = 6 ∨ c.medicos + c.farmaceuticos + c.outros = 8 := by
  simp [cftValid] at h; omega

/-- Source: Portaria 340/2012 [corpo] art. 4 n.º 5 (vigor 2017-03-31). Maximum total mandate in years: 3, renewable
for an equal period (one renewal: 6 years; if read as repeatable, no cap: `none`). -/
def maxMandateYears (repeatable : Bool) : Option Nat := if repeatable then none else some 6

/-- Source: Portaria 340/2012 [corpo] art. 5 n.º 3 (vigor 2017-03-31). An extraordinary meeting may be convened
by the president or at the request of half of the members. -/
def extraordinaryConvened (byPresident : Bool) (members requesting : Nat) : Bool :=
  byPresident || members ≤ 2 * requesting

/-- Source: Portaria 340/2012 [corpo] art. 5 n.º 3 (vigor 2017-03-31). Ordinary meetings at least monthly. -/
def meetingsOk (meetingsInMonth : Nat) : Bool := 1 ≤ meetingsInMonth

/-- Source: Portaria 340/2012 [corpo] art. 5 n.º 5 (vigor 2017-03-31). Minimum total weekly hours of the members:
80 above 500 000 inhabitants, 40 above 250 000, none otherwise. -/
def minWeeklyHours (population : Nat) : Nat :=
  if population > 500000 then 80 else if population > 250000 then 40 else 0

theorem hours_floor_mono (p q : Nat) (h : p ≤ q) : minWeeklyHours p ≤ minWeeklyHours q := by
  unfold minWeeklyHours; split <;> split <;> (try split) <;> (try split) <;> omega

def pub340 : Date := ⟨2012, 10, 25⟩

/-- Source: Portaria 340/2012 [corpo] art. 7 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entry340 : Date := pub340.addDays 1

/-- Source: Portaria 340/2012 [corpo] art. 7 (vigor 1900-01-01). CFT-ARS must start within 60 days of entry
into force. -/
def cftStartOnTime (start : Date) : Bool := withinDays entry340 start 60

example : entry340 = ⟨2012, 10, 26⟩ := by decide +kernel
example : cftStartOnTime ⟨2012, 12, 25⟩ = true ∧ cftStartOnTime ⟨2012, 12, 26⟩ = false := by decide +kernel

/-! ## Portaria 97/2015 art. 4 -/

/-- Source: Portaria 97/2015 [corpo] art. 4 (vigor 2025-03-21). The CUR must supply natural gas on day `t` to a
final client with annual consumption ≤ 10 000 m3 who has not switched to a free-market supplier, until
31 December 2027. -/
def curMustSupply (annualM3 : Nat) (switched : Bool) (t : Date) : Bool :=
  annualM3 ≤ 10000 && !switched && t.toDays ≤ (Date.mk 2027 12 31).toDays

/-! ## Portaria 309/2015 anexo IV art. 4-A -/

/-- Classification of the building housing a pousada. -/
inductive Building | interesseNacionalOuPublico | interesseMunicipalOuRepresentativo | other
  deriving DecidableEq, Repr

/-- Source: Portaria 309/2015 [anexo4] art. 4-A n.º 1 (vigor 2015-09-26). Category whose anexo I requirements a
pousada must meet. -/
def pousadaCategory : Building → Option Nat
  | .interesseNacionalOuPublico => some 4
  | .interesseMunicipalOuRepresentativo => some 3
  | .other => none

/-- Establishment types that may ask for dispensation. -/
inductive EstType | hoteleiroOuHotelRural | aldeamento | apartamentos
  deriving DecidableEq, Repr

/-- Source: Portaria 309/2015 [anexo4] art. 4-A n.º 2 (vigor 2015-09-26). Star levels whose requirements allow
dispensation. -/
def dispensationLevels : EstType → List Nat
  | .hoteleiroOuHotelRural => [3, 4, 5]
  | .aldeamento => [4, 5]
  | .apartamentos => [4, 5]

/-- Source: Portaria 309/2015 [anexo4] art. 4-A n.º 2, 5 (vigor 2015-09-26). Dispensation granted (on express
request) when the requirements of an allowed level are met and at least 20 % of the optional points come from
"5. Qualidade e Sustentabilidade"; the result is the level the establishment is equated with. -/
def dispensation (t : EstType) (requested : Bool) (levelMet : Nat) (optPoints optPointsSec5 : Nat) :
    Option Nat :=
  if requested && (dispensationLevels t).contains levelMet && optPoints ≤ 5 * optPointsSec5 then some levelMet
  else none

/-- Aldeamentos and apartamentos can never be equated with 3 stars. -/
theorem no_three_star_equiv (t : EstType) (h : t ≠ .hoteleiroOuHotelRural) (r : Bool) (a b : Nat) :
    dispensation t r 3 a b = none := by
  cases t <;> simp_all [dispensation, dispensationLevels]

/-! ## Portaria 172-A/2015 -/

/-- Source: Portaria 172-A/2015 [decreto] art. 4 (vigor 1900-01-01). Eligible entity: operating authorisation,
regularised tax/social security/CGA situation, and no rescission of public financial support for breach in the
last three years (date of last such rescission, if any). -/
def entityEligible (authorised regularised : Bool) (lastRescission : Option Date) (today : Date) : Bool :=
  authorised && regularised &&
  (match lastRescission with
   | some d => (Date.mk (d.y + 3) d.m d.d).toDays ≤ today.toDays
   | none => true)

/-- Source: Portaria 172-A/2015 [decreto] art. 10 n.º 2-3 (vigor 2026-08-18). An incomplete application is
excluded unless the omissions are supplied within 5 business days of the notification (no later changes are
otherwise allowed). -/
def applicationExcluded (complete : Bool) (suppliedWithinBusinessDays : Option Nat) : Bool :=
  !complete && (match suppliedWithinBusinessDays with | some k => 5 < k | none => true)

/-- Source: Portaria 172-A/2015 [decreto] art. 14 n.º 1 a) (vigor 2026-08-18). The right to support lapses unless
the contract is signed within 60 days of the notification of the award decision. -/
def supportLapses (notified : Date) (signed : Option Date) : Bool :=
  match signed with
  | some s => !withinDays notified s 60
  | none => true

/-- Source: Portaria 172-A/2015 [decreto] art. 14 n.º 1 g) h) (vigor 2026-08-18). Class proposals for the next
year by 15 July; list of pupils by 15 September of each year. -/
def yearlyDutiesOnTime (year : Nat) (turmasSubmitted listSent : Date) : Bool :=
  turmasSubmitted.toDays ≤ (Date.mk year 7 15).toDays && listSent.toDays ≤ (Date.mk year 9 15).toDays

/-- Source: Portaria 172-A/2015 [decreto] art. 15 n.º 1, 2, 5 (vigor 2026-08-18). A renewal proposal is
admissible if the contract was not renewed before, the intention is expressed by the end of February of the
year the contract ends, and the classes do not exceed those of the contract. -/
def renewalAdmissible (timesRenewed : Nat) (termYear : Nat) (expressed : Date)
    (turmasProposed turmasContract : Nat) : Bool :=
  timesRenewed == 0 &&
  expressed.toDays ≤ (Date.mk termYear 2 (Date.daysInMonth termYear 2)).toDays &&
  turmasProposed ≤ turmasContract

/-- Source: Portaria 172-A/2015 [decreto] art. 15 n.º 7 (vigor 2026-08-18). The renewal decision is communicated
within 60 days of receipt of the application. -/
def renewalAnswerOnTime (received answered : Date) : Bool := withinDays received answered 60

/-- A contract can be renewed at most once. -/
theorem no_second_renewal (y : Nat) (e : Date) (a b : Nat) : renewalAdmissible 1 y e a b = false := by
  simp [renewalAdmissible]

/-- Source: Portaria 172-A/2015 [decreto] art. 16 n.º 1 (vigor 2026-08-18). Support per turma and school year:
90 097,61 €. -/
def apoioPorTurma : Cents := 9009761

/-- Source: Portaria 172-A/2015 [decreto] art. 16 n.º 1 (vigor 2026-08-18). Yearly support for `turmas` classes
(unless revised under n.º 2). -/
def apoioAnual (turmas : Nat) : Cents := apoioPorTurma * turmas

/-- Source: Portaria 172-A/2015 [decreto] art. 19 n.º 4 (vigor 2026-08-18). Late-payment interest at the legal
rate is due if the refund is not made within 30 days of the notification of the resolution. -/
def moraInterestDue (notified : Date) (refunded : Option Date) : Bool :=
  match refunded with
  | some r => !withinDays notified r 30
  | none => true

/-- Source: Portaria 172-A/2015 [decreto] art. 15 n.º 5 e art. 16 n.º 1 (vigor 2026-08-18). A renewal cannot raise
the yearly support above that of the renewed contract. -/
theorem renewal_support_capped (k y : Nat) (e : Date) (p c : Nat) (h : renewalAdmissible k y e p c = true) :
    apoioAnual p ≤ apoioAnual c := by
  simp [renewalAdmissible] at h
  unfold apoioAnual apoioPorTurma
  have h3 := h.2
  show (9009761 : Int) * (p : Int) ≤ 9009761 * (c : Int)
  omega

/-! ## Portaria 293/2017 art. 4 -/

/-- Source: Portaria 293/2017 [corpo] art. 4 n.º 1 (vigor 2017-10-03). The AT notifies the producer of the
elements needed within 30 days of receiving the request for conformity tests. -/
def atNotificationOnTime (requestReceived notified : Date) : Bool := withinDays requestReceived notified 30

/-- Source: Portaria 293/2017 [corpo] art. 4 n.º 2-4 (vigor 2017-10-03). The program is apt for the SVAT only if,
during the tests, it is proven that records are fully and correctly exported to SAF-T (PT), the file is free of
structure and content errors, and the published SVAT instructions are observed. -/
def svatApt (exportComplete safTErrorFree instructionsObserved provenDuringTests : Bool) : Bool :=
  exportComplete && safTErrorFree && instructionsObserved && provenDuringTests

end Law.Acts.Varios.P1986
