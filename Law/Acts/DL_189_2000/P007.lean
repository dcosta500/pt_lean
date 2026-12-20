import Law.Common

/-!
# Decreto-Lei n.º 189/2000 (dispositivos médicos para diagnóstico in vitro), batch 007

## Articles formalized
* Art. 8: conformity-assessment routes per device category (n.º 1-2), what the mandatary may apply (n.º 5),
  five-year retention of documentation and who must make it available (n.os 6-7), language of the files (n.º 9),
  validity / extension of notified-body authorisations (n.º 11), the isolated-device exception (n.º 12) and the
  extension to in-house manufacturers (n.º 13).
* Art. 9: definition of "novo produto" (three years of continuous presence) and the duty to declare it (n.º 2).
* Art. 17 n.º 4: report on experience with new products, requestable for two years.
* Art. 19: coima frames (minimum 3 000 € / 2 000 €, maximum the lower of 15 % of turnover and 180 000 €; 3 700 € for
  singular persons), punishability of attempt and negligence.
* Art. 19.º-A: which turnover counts (previous exercise, accounts for IRC-exempt entities, second previous exercise
  when no declaration exists yet, only the fixed limits for a short period or first exercise).
* Art. 20 n.º 3: split of coima proceeds 10 % / 30 % / 60 %.
* Art. 26: transitional regime (old regime for placement until 7 Dec 2003, entry into service until 7 Dec 2005).

## Modelling choices and readings
* Money in cents. "15 % do volume de negócios" is kept exact: an amount `a` respects it iff `20 * a ≤ 3 * vn`.
* Art. 19 n.º 2 "os montantes máximos ... são reduzidos para (euro) 3700": reading A (`Reading.capOnly`) replaces only
  the fixed 180 000 € cap, keeping the 15 % limit; reading B (`Reading.flat`) makes 3 700 € the whole maximum.
  They differ exactly when 15 % of turnover is below 3 700 € (`singular_readings_differ`).
* Art. 19.º-A n.º 4: "são apenas considerados os limites máximos e mínimos da coima" is read as dropping the 15 % limit
  (fixed minimum and fixed cap only).
* Art. 8 n.º 1: device categories are inputs (annex II lists and self-test status are not in this batch). Procedures
  are named by their annexes. Judgment facts (justified request, health protection, compromising safety) are Bool.
* Art. 8 n.º 6 / art. 17 n.º 4: "cinco anos após" / "dois anos subsequentes" are compared on `Date.key` with the year
  shifted (29 February maps to a key between 28 February and 1 March, i.e. the period ends on 28 February).
* Art. 9: continuous presence is an input in whole months ending at the reference date; "três anos" = 36 months.

## Findings
* Art. 19 n.º 1 a)-f): the maximum is "15 % do volume de negócios do responsável ou (euro) 180 000, consoante o que
  for inferior", the minimum 3 000 € (2 000 € in b), c)). For a legal person whose relevant turnover is below
  20 000 € (13 333,34 € for b), c)), including zero, the maximum is below the minimum and no coima satisfies the
  frame (`art19_frame_empty_iff`, `art19_low_turnover_no_coima`). Only the written frame is empty:
  the conduct is still an offence, and the act does not say which limit yields. Art. 19.º-A n.º 4
  removes the 15 % limit only for a short period or a first exercise, so it does not cure the
  ordinary low-turnover case (`art19A_n4_only_cure`).
  For singular persons it depends on the reading of n.º 2: the same gap exists under reading A, not
  under reading B (`singular_gap_readingA`, `singular_no_gap_readingB`).

## Notes (not findings)
* Art. 8 n.º 1 a) ("não abrangidos no anexo II") literally also covers the self-test devices of b); b) is read as the
  special rule. b) ii)/iii) let self-test devices use the list A / list B routes.
* Art. 8 n.º 5 lets the mandatary apply annexes III, V, VI and VIII but not IV or VII, so no list A route can be run
  entirely by the mandatary (`listA_no_full_mandatary_route`); this is the directive's design, not a gap.
* Art. 17 n.º 4 "Nos dois anos subsequentes": the anchor of the period was in the now revoked numbers; the current
  text leaves it unspecified, so it is an input (`anchor`).
* Art. 19.º-A n.º 3: if neither the previous nor the second previous exercise has a declaration, the article gives no
  turnover; `turnoverBasis` returns `none` there.
* Art. 19 n.º 2 keeps the 3 000 € minimum, so for singular persons the frame is 3 000-3 700 € (reading B).
* Art. 26 is spent: both transitional dates are before the DB snapshot (`art26_spent`).

## Left out
* Art. 8 n.os 3, 4, 8, 10 (open-textured / free choice), art. 20 n.os 1-2 (competence).
* Art. 19.º-B (gradation criteria) is triaged as open-textured.
-/

namespace Law.Acts.DL_189_2000.P007
open Law

/-! ## Art. 8 — conformity assessment -/

/-- Device category for art. 8 n.º 1-2 (an input: annex II is not in this batch). -/
inductive Category
  | general        -- not in annex II, not self-test
  | selfTest       -- self-test, not in annex II
  | listA          -- annex II list A
  | listB          -- annex II list B
  | performanceEval -- devices for performance evaluation
  deriving DecidableEq, Repr

/-- Conformity-assessment routes named by annex. -/
inductive Route
  | annexIII_2to5       -- annex III n.os 2-5 + CE declaration
  | annexIII_2to6       -- annex III n.os 2-6 + CE declaration
  | annexIV             -- full quality assurance
  | annexV_VI           -- type examination + CE verification
  | annexV_VII          -- type examination + production quality assurance
  | annexVIII           -- performance-evaluation declaration
  deriving DecidableEq, Repr

/-- Source: DL 189/2000 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Routes open to the manufacturer for each device
category: a) general, b) self-test (incl. the c) and d) routes), c) list A, d) list B; n.º 2 performance evaluation. -/
def allowedRoute : Category → Route → Bool
  | .general, r => r == .annexIII_2to5
  | .selfTest, r => r == .annexIII_2to6 || r == .annexIV || r == .annexV_VII || r == .annexV_VI
  | .listA, r => r == .annexIV || r == .annexV_VII
  | .listB, r => r == .annexIV || r == .annexV_VI || r == .annexV_VII
  | .performanceEval, r => r == .annexVIII

/-- Annexes a route consists of. -/
def Route.annexes : Route → List Nat
  | .annexIII_2to5 => [3] | .annexIII_2to6 => [3] | .annexIV => [4]
  | .annexV_VI => [5, 6] | .annexV_VII => [5, 7] | .annexVIII => [8]

/-- Source: DL 189/2000 [decreto] art. 8 n.º 5 (vigor 1900-01-01). The mandatary established in the Community may
apply the procedures of annexes III, V, VI and VIII. -/
def mandataryMayApply (annex : Nat) : Bool := annex == 3 || annex == 5 || annex == 6 || annex == 8

/-- A route the mandatary can carry out entirely (art. 8 n.º 5). -/
def fullyDelegable (r : Route) : Bool := r.annexes.all mandataryMayApply

theorem listA_no_full_mandatary_route (r : Route) :
    allowedRoute .listA r = true → fullyDelegable r = false := by
  cases r <;> decide

/-- Every category has at least one route. -/
theorem every_category_has_route (c : Category) : ∃ r, allowedRoute c r = true := by
  cases c
  · exact ⟨.annexIII_2to5, rfl⟩
  · exact ⟨.annexIV, rfl⟩
  · exact ⟨.annexIV, rfl⟩
  · exact ⟨.annexIV, rfl⟩
  · exact ⟨.annexVIII, rfl⟩

/-- Self-test devices may use every list A and list B route (art. 8 n.º 1 b) ii)-iii)). -/
theorem selfTest_covers_lists (r : Route) :
    (allowedRoute .listA r || allowedRoute .listB r) = true → allowedRoute .selfTest r = true := by
  cases r <;> decide

/-- Source: DL 189/2000 [decreto] art. 8 n.º 6 (vigor 1900-01-01). Documentation (declaration, technical file,
notified-body decisions, reports, certificates) must be kept available for five years after the manufacture of
the last product. -/
def mustKeepDocs (lastManufacture today : Date) : Bool :=
  decide (today.key ≤ (⟨lastManufacture.y + 5, lastManufacture.m, lastManufacture.d⟩ : Date).key)

/-- Who must make the documentation available. -/
inductive Holder | manufacturer | mandatary deriving DecidableEq, Repr

/-- Source: DL 189/2000 [decreto] art. 8 n.º 7 (vigor 1900-01-01). If the manufacturer is not established in the
Community, the duty to make the documentation available lies with the mandatary. -/
def docsHolder (establishedInCommunity : Bool) : Holder :=
  if establishedInCommunity then .manufacturer else .mandatary

/-- Source: DL 189/2000 [decreto] art. 8 n.º 9 (vigor 1900-01-01). Files and correspondence of procedures in Portugal
must be in Portuguese unless the notified body accepts another Community language. -/
def languageOk (inPortugal isPortuguese otherCommunityLangAccepted : Bool) : Bool :=
  !inPortugal || isPortuguese || otherCommunityLangAccepted

/-- Source: DL 189/2000 [decreto] art. 8 n.º 11 (vigor 1900-01-01). Authorisations under annexes III, IV and V: initial
validity of at most five years, each extension at most five years, on a request within the contractual deadline. -/
def authorisationTermsOk (initialMonths : Nat) (extensions : List Nat) (requestsInTime : Bool) : Bool :=
  decide (initialMonths ≤ 60) && extensions.all (· ≤ 60) && (extensions.isEmpty || requestsInTime)

/-- Source: DL 189/2000 [decreto] art. 8 n.º 12 (vigor 1900-01-01). The competent authority may authorise placement
of isolated devices not yet assessed only on a duly justified request where use contributes to health protection. -/
def isolatedDeviceAuthorisable (justifiedRequest protectsHealth : Bool) : Bool :=
  justifiedRequest && protectsHealth

/-- Source: DL 189/2000 [decreto] art. 8 n.º 13 (vigor 1900-01-01). Art. 8 also binds whoever manufactures devices
and, without placing them on the market, puts them into service in their professional activity. -/
def art8Applies (placesOnMarket inHouseUse : Bool) : Bool := placesOnMarket || inHouseUse

/-! ## Art. 9 — new products -/

/-- Source: DL 189/2000 [decreto] art. 9 n.º 1 (vigor 1900-01-01). A device is a new product when, for the analyte or
parameter, the device (a) or the analytical technology (b) has not been continuously on the Community market for
the previous three years (inputs: months of continuous presence ending at the reference date). -/
def isNewProduct (deviceMonths technologyMonths : Nat) : Bool :=
  decide (deviceMonths < 36) || decide (technologyMonths < 36)

/-- Source: DL 189/2000 [decreto] art. 9 n.º 2 (vigor 1900-01-01). A CE-marked new product must be declared as such
in the art. 10 notification. -/
def mustDeclareNovelty (ceMarked : Bool) (deviceMonths technologyMonths : Nat) : Bool :=
  ceMarked && isNewProduct deviceMonths technologyMonths

/-! ## Art. 17 n.º 4 — report on new products -/

/-- Source: DL 189/2000 [decreto] art. 17 n.º 4 (vigor 2010-03-21). Within the two following years, for new products
(art. 9), the authority may, with justification, require a post-market experience report. The anchor is an input. -/
def reportRequestable (anchor today : Date) (newProduct justified : Bool) : Bool :=
  newProduct && justified && decide (anchor.key ≤ today.key) &&
    decide (today.key ≤ (⟨anchor.y + 2, anchor.m, anchor.d⟩ : Date).key)

/-! ## Art. 19 and 19.º-A — coimas and turnover -/

/-- Offences of art. 19 n.º 1. -/
inductive Offence
  | unsafeDevice       -- a)
  | noCEMarking        -- b)
  | ceMisuse           -- c)
  | confidentiality    -- d)
  | noPortugueseLabel  -- e)
  | otherDuties        -- f) (incl. art. 8 n.os 6-7, art. 9 n.º 2)
  deriving DecidableEq, Repr

/-- Source: DL 189/2000 [decreto] art. 19 n.º 1 (vigor 2014-08-26). Minimum coima: 2 000 € for b) and c), 3 000 € otherwise. -/
def minCoima : Offence → Cents
  | .noCEMarking | .ceMisuse => 200000
  | _ => 300000

/-- Source: DL 189/2000 [decreto] art. 19 n.º 1 (vigor 2014-08-26). Fixed cap of 180 000 € for legal persons. -/
def capLegal : Cents := 18000000

/-- Source: DL 189/2000 [decreto] art. 19 n.º 2 (vigor 2014-08-26). Maximum for singular persons reduced to 3 700 €. -/
def capSingular : Cents := 370000

/-- Source: DL 189/2000 [decreto] art. 19 n.º 3 (vigor 2014-08-26). Attempt and negligence are punishable. -/
def punishable (_attempt _negligent : Bool) : Bool := true

inductive Person | singular | collective deriving DecidableEq, Repr

/-- Readings of art. 19 n.º 2 for singular persons. -/
inductive Reading | capOnly | flat deriving DecidableEq, Repr

/-- Turnover basis resulting from art. 19.º-A. -/
inductive Basis
  | turnover (vn : Cents)   -- the 15 % limit applies to this turnover
  | onlyLimits              -- n.º 4: only the fixed minimum and maximum
  deriving DecidableEq, Repr

/-- Source: DL 189/2000 [decreto] art. 19-A (vigor 2014-08-26). Turnover to use: n.º 4 short period / first exercise →
only the fixed limits; n.º 2 IRC-exempt legal person → previous exercise per accounts; n.º 1 previous exercise as
declared; n.º 3 if that declaration does not exist by the end of the hearing period, the second previous exercise.
`none` where the article gives no answer. -/
def turnoverBasis (shortPeriodOrFirstExercise ircExempt : Bool) (accountsPrev : Cents)
    (declaredPrev declaredSecondPrev : Option Cents) : Option Basis :=
  if shortPeriodOrFirstExercise then some .onlyLimits
  else if ircExempt then some (.turnover accountsPrev)
  else match declaredPrev with
    | some v => some (.turnover v)
    | none => declaredSecondPrev.map .turnover

/-- Source: DL 189/2000 [decreto] art. 19 n.º 1 (vigor 2014-08-26). Coima `a` is within the frame: at least the
minimum, at most the lower of 15 % of turnover and the cap (n.º 2: 3 700 € for singular persons, per reading). -/
def admissible (rd : Reading) (p : Person) (o : Offence) (b : Basis) (a : Cents) : Prop :=
  minCoima o ≤ a ∧
  match p, b with
  | .collective, .turnover vn => 20 * a ≤ 3 * vn ∧ a ≤ capLegal
  | .collective, .onlyLimits => a ≤ capLegal
  | .singular, .onlyLimits => a ≤ capSingular
  | .singular, .turnover vn =>
      match rd with
      | .capOnly => 20 * a ≤ 3 * vn ∧ a ≤ capSingular
      | .flat => a ≤ capSingular

/-- The frame is empty: no coima is admissible. -/
def frameEmpty (rd : Reading) (p : Person) (o : Offence) (b : Basis) : Prop :=
  ∀ a, ¬ admissible rd p o b a

theorem art19_frame_empty_iff (rd : Reading) (o : Offence) (vn : Cents) :
    frameEmpty rd .collective o (.turnover vn) ↔ 3 * vn < 20 * minCoima o := by
  unfold frameEmpty admissible
  constructor
  · intro h
    apply Classical.byContradiction
    intro hn
    exact h (minCoima o) ⟨Int.le_refl _, by unfold Cents at *; omega,
      by cases o <;> simp [minCoima, capLegal]⟩
  · intro h a ⟨h1, h2, _⟩
    unfold Cents at *; omega

/-- For a legal person with turnover below 20 000 € (3 000 € minimum offences) the written frame is
empty. This says nothing about impunity: the act does not say which of the two limits yields. -/
theorem art19_low_turnover_no_coima (rd : Reading) (vn : Cents) (h : vn < 2000000) :
    frameEmpty rd .collective .unsafeDevice (.turnover vn) := by
  rw [art19_frame_empty_iff]; simp only [minCoima]; unfold Cents at *; omega

/-- Zero turnover empties every frame for legal persons. -/
theorem art19_zero_turnover (rd : Reading) (o : Offence) : frameEmpty rd .collective o (.turnover 0) := by
  rw [art19_frame_empty_iff]; cases o <;> decide

/-- Art. 19.º-A n.º 4 (only limits) always yields a non-empty frame, but outside short periods / first exercises the
basis is a turnover, so the gap remains. -/
theorem art19A_n4_only_cure (ircExempt : Bool) (acc : Cents)
    (dp dsp : Option Cents) (b : Basis) (hb : turnoverBasis false ircExempt acc dp dsp = some b) :
    ∃ vn, b = .turnover vn := by
  unfold turnoverBasis at hb
  cases ircExempt <;> simp at hb
  · cases dp <;> simp at hb
    · obtain ⟨v, -, rfl⟩ := hb; exact ⟨v, rfl⟩
    · exact ⟨_, hb.symm⟩
  · exact ⟨_, hb.symm⟩

theorem onlyLimits_nonempty (rd : Reading) (p : Person) (o : Offence) :
    ¬ frameEmpty rd p o .onlyLimits := by
  intro h
  apply h (minCoima o)
  cases p <;> cases o <;> simp [admissible, minCoima, capLegal, capSingular]

theorem singular_gap_readingA (o : Offence) (vn : Cents) (h : 3 * vn < 20 * minCoima o) :
    frameEmpty .capOnly .singular o (.turnover vn) := by
  intro a ⟨h1, h2, _⟩; unfold Cents at *; omega

theorem singular_no_gap_readingB (o : Offence) (vn : Cents) :
    ¬ frameEmpty .flat .singular o (.turnover vn) := by
  intro h
  apply h (minCoima o)
  cases o <;> simp [admissible, minCoima, capSingular]

/-- The two readings of n.º 2 differ exactly when 15 % of turnover is below 3 700 €: e.g. 3 600 € is admissible
under reading B but not A for a turnover of 20 000 €. -/
theorem singular_readings_differ :
    admissible .flat .singular .unsafeDevice (.turnover 2000000) 360000 ∧
    ¬ admissible .capOnly .singular .unsafeDevice (.turnover 2000000) 360000 := by
  simp [admissible, minCoima, capSingular]

/-! ## Art. 20 n.º 3 — proceeds -/

/-- Recipients of coima proceeds. -/
inductive Recipient | reportingEntity | infarmed | state deriving DecidableEq, Repr

/-- Source: DL 189/2000 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Shares (percent): 10 % to the entity that
drew up the auto de notícia, 30 % to INFARMED, 60 % to the State. -/
def share : Recipient → Nat
  | .reportingEntity => 10 | .infarmed => 30 | .state => 60

theorem shares_sum_100 : share .reportingEntity + share .infarmed + share .state = 100 := rfl

/-! ## Art. 26 — transitional regime -/

/-- Source: DL 189/2000 [decreto] art. 26 n.º 1 (vigor 2002-12-25). Until 7 December 2003 placement on the market may
follow the regime applicable on 7 June 2000. -/
def oldRegimePlacementUntil : Date := ⟨2003, 12, 7⟩

/-- Source: DL 189/2000 [decreto] art. 26 n.º 2 (vigor 2002-12-25). Such devices may be put into service until
7 December 2005. -/
def oldRegimeServiceUntil : Date := ⟨2005, 12, 7⟩

/-- Source: DL 189/2000 [decreto] art. 26 n.os 1-2 (vigor 2002-12-25). Whether an old-regime device may be placed on
the market / put into service on a date. -/
def oldRegimePlacementOk (d : Date) : Bool := decide (d ≤ oldRegimePlacementUntil)
def oldRegimeServiceOk (d : Date) : Bool := decide (d ≤ oldRegimeServiceUntil)

theorem art26_spent : oldRegimePlacementOk snapshot = false ∧ oldRegimeServiceOk snapshot = false := by
  decide

end Law.Acts.DL_189_2000.P007
