import Law.Common

/-!
# DLR 26/2005/A (Azores regime of private pre-school and educational establishments), batch 014:
# pre-school funding priorities and rates, sanctions, transitional deadline

## Articles formalized
DLR 26/2005/A arts. 102 (zones by pre-school coverage), 103 (non-repayable funding of pre-school infrastructure),
112 (operating without authorisation), 113 (sanctions on owner entities), 114 (sanctions on directores
técnico-pedagógicos), 115 (teaching without qualification), 121 (one-year adaptation period).

## Modelling choices and readings
* Art. 102: coverage compared exactly as `100 * offer` against `k * population` (children aged 3 to 5).
  "Entre 76% e 90%" read inclusively; "acima de 90%" strictly. Classification returns `Option`.
* Art. 103: rates in milli-percent (`Law.Common.Rate`). N.º 3 is read as raising only the ceiling (to 100 %)
  of n.º 1 a) and n.º 2, for zones of art. 102 n.º 2 a), when a reasoned Conselho do Governo resolution exists
  (`Bool` input); the floors stay. N.º 3 does not reach n.º 1 b) (for-profit), although it lists
  "ampliação, remodelação ou beneficiação"; n.º 2 gives for-profit entities no rate at all (`none`).
* Coimas are expressed as multiples of the minimum wage, a parameter: national (`smn`) for arts. 112-114, regional
  (`smr`) for art. 115, as the text says. Art. 113 n.º 3 says "pena de multa" where n.º 1 b) says "coima"; read as
  the same sanction.
* Arts. 113 and 114 are escalation ladders: each "pratiquem reiteradamente os actos descritos no número anterior"
  moves a repeated offence of the previous paragraph one step up. Whether a breach endangers normal functioning,
  is "grave", etc. are `Bool` inputs. Art. 113 n.º 1 c) says "até dois anos", n.º 4 "até dois anos lectivos";
  the cap is modelled in school years.
* Art. 121: "um ano a contar da data da publicação"; publication 2005-11-04 (DR n.º 212/2005, from the DB header),
  deadline read as 2006-11-04 inclusive. The period is long expired, but formalized since it is a dated deadline.

## Notes (not findings)
* Art. 102 n.º 2: the three zone definitions leave coverage in [75 %, 76 %) unclassified — a zone with coverage of
  exactly 75 % is neither "inferior a 75%" nor "entre 76% e 90%" (`art102_gap`, `art102_unclassified_iff`). The
  only operative use of the classes (art. 103 n.º 3, which refers to alínea a)) treats such a zone like a
  "carenciada" one, so the slip does not change any rate; noted, not reported as a finding.
* Art. 102 n.º 1 also lists "equipamento e apetrechamento", for which art. 103 sets no rate.
* Art. 113 n.º 3 addresses "estabelecimentos de ensino particular e cooperativo" while n.º 1 addresses "valências
  educativas privadas"; read as the same addressees.
* Operating without authorisation (art. 112, 4-40 SMN) has a coima ceiling twice that of the art. 113 n.º 3 frame
  (2-20 SMN) (`art112_vs_art113_ceiling`).

## Findings
None.

## Left out
Art. 112 n.º 1 duty to request closure is modelled as a `Bool` obligation only; competence clauses
("pelo departamento ... competente") are not modelled.
-/

namespace Law.Acts.DLR_26_2005_A.P014

open Law

/-! ### Art. 102 — zones by coverage -/

/-- Zone classes of art. 102 n.º 2. -/
inductive Zone where
  | veryNeedy   -- «zona muito carenciada»
  | needy       -- «zona carenciada»
  | lessNeedy   -- «zona menos carenciada»
  deriving DecidableEq, Repr

/-- Source: DLR 26/2005/A [corpo] art. 102 n.º 2 (vigor 1900-01-01). Classification of a zone from the combined
public and private pre-school offer and the population aged 3 to 5; `none` when no alínea applies. -/
def art102_classify (offer population : Nat) : Option Zone :=
  if offer * 100 < 75 * population then some .veryNeedy
  else if 76 * population ≤ offer * 100 ∧ offer * 100 ≤ 90 * population then some .needy
  else if offer * 100 > 90 * population then some .lessNeedy
  else none

/-- Source: DLR 26/2005/A [corpo] art. 102 n.º 1 (vigor 1900-01-01). Priority rank for regional support
(lower = higher priority): the most needy zones first. Unclassified zones get no rank. -/
def art102_priority : Zone → Nat
  | .veryNeedy => 0
  | .needy => 1
  | .lessNeedy => 2

/-- Coverage of exactly 75 % falls in no class. -/
theorem art102_gap : art102_classify 75 100 = none := by decide

/-- The unclassified band is exactly [75 %, 76 %). -/
theorem art102_unclassified_iff (o p : Nat) :
    art102_classify o p = none ↔ (75 * p ≤ o * 100 ∧ o * 100 < 76 * p) := by
  unfold art102_classify
  by_cases h1 : o * 100 < 75 * p <;> by_cases h2 : 76 * p ≤ o * 100 <;>
    by_cases h3 : o * 100 ≤ 90 * p <;> simp [h1, h2, h3] <;> omega

/-! ### Art. 103 — funding rates -/

inductive Beneficiary where
  | nonProfit   -- IPSS and non-profit institutions in education
  | forProfit   -- private establishments or for-profit institutions
  deriving DecidableEq, Repr

inductive Works where
  | construction
  | expansion   -- ampliação, remodelação e beneficiação
  deriving DecidableEq, Repr

/-- A rate band `[lo, hi]` in milli-percent. -/
structure Band where
  lo : Rate
  hi : Rate
  deriving DecidableEq, Repr

/-- Source: DLR 26/2005/A [corpo] art. 103 n.os 1 e 2 (vigor 2013-08-23). Ordinary band of non-repayable funding
as a share of total cost; `none` if the case has no rate. -/
def art103_baseBand : Works → Beneficiary → Option Band
  | .construction, .nonProfit => some ⟨25000, 75000⟩
  | .construction, .forProfit => some ⟨15000, 25000⟩
  | .expansion, .nonProfit => some ⟨25000, 50000⟩
  | .expansion, .forProfit => none

/-- Source: DLR 26/2005/A [corpo] art. 103 n.º 3 (vigor 2013-08-23). Band after a reasoned resolution of the
Conselho do Governo Regional in a zone of art. 102 n.º 2 a): ceiling up to 100 % for n.º 1 a) and n.º 2. -/
def art103_band (w : Works) (b : Beneficiary) (zone : Option Zone) (resolution : Bool) : Option Band :=
  (art103_baseBand w b).map fun band =>
    if b == .nonProfit && zone == some .veryNeedy && resolution then ⟨band.lo, 100000⟩ else band

/-- Source: DLR 26/2005/A [corpo] art. 103 (vigor 2013-08-23). Whether a funding share `r` (milli-percent) is
admissible. -/
def art103_rateAllowed (w : Works) (b : Beneficiary) (zone : Option Zone) (resolution : Bool) (r : Rate) : Bool :=
  match art103_band w b zone resolution with
  | none => false
  | some band => decide (band.lo ≤ r ∧ r ≤ band.hi)

/-- For-profit establishments never receive more than 25 %, whatever the zone or resolution. -/
theorem art103_forProfit_cap (w : Works) (z : Option Zone) (res : Bool) (r : Rate)
    (h : art103_rateAllowed w .forProfit z res r = true) : r ≤ 25000 := by
  unfold Rate at *
  cases w <;> cases res <;> rcases z with _ | ⟨_ | _ | _⟩ <;>
    simp [art103_rateAllowed, art103_band, art103_baseBand] at h ⊢ <;> simp only [Rate] at * <;> omega

/-- For-profit entities get no funding for expansion/remodelling. -/
theorem art103_forProfit_expansion (z : Option Zone) (res : Bool) (r : Rate) :
    art103_rateAllowed .expansion .forProfit z res r = false := by
  simp [art103_rateAllowed, art103_band, art103_baseBand]

/-- The n.º 3 exception only widens: anything admissible without it stays admissible. -/
theorem art103_n3_widens (w : Works) (b : Beneficiary) (z : Option Zone) (r : Rate)
    (h : art103_rateAllowed w b z false r = true) : art103_rateAllowed w b z true r = true := by
  unfold Rate at *
  cases w <;> cases b <;> rcases z with _ | ⟨_ | _ | _⟩ <;>
    simp [art103_rateAllowed, art103_band, art103_baseBand] at h ⊢ <;> simp only [Rate] at * <;> omega

/-- A zone in the unclassified 75-76 % band cannot get the 100 % ceiling. -/
theorem art103_gap_zone_no_full (w : Works) :
    art103_rateAllowed w .nonProfit (art102_classify 75 100) true 100000 = false := by
  cases w <;> decide

/-! ### Coima frames -/

/-- A coima frame `[min, max]` in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

def Frame.within (f : Frame) (x : Cents) : Bool := decide (f.min ≤ x ∧ x ≤ f.max)

/-! ### Art. 112 — operating without authorisation -/

/-- Source: DLR 26/2005/A [corpo] art. 112 n.º 1 (vigor 1900-01-01). The inspection must request closure of a
private educational unit lacking a provisional or definitive operating authorisation. -/
def art112_mustRequestClosure (hasProvisional hasDefinitive : Bool) : Bool :=
  !hasProvisional && !hasDefinitive

/-- Source: DLR 26/2005/A [corpo] art. 112 n.º 2 (vigor 1900-01-01). Coima of 4 to 40 national minimum wages,
in addition to closure. -/
def art112_coima (smn : Cents) : Frame := ⟨4 * smn, 40 * smn⟩

/-! ### Art. 113 — sanctions on owner entities -/

/-- Sanctions of art. 113 n.º 1, in increasing severity. -/
inductive OwnerSanction where
  | warning | fine | temporaryClosure | definitiveClosure
  deriving DecidableEq, Repr

def OwnerSanction.rank : OwnerSanction → Nat
  | .warning => 0 | .fine => 1 | .temporaryClosure => 2 | .definitiveClosure => 3

/-- Facts about an owner's breach (all judged by the administration). -/
structure OwnerBreach where
  breachesLaw : Bool              -- violates the diploma / legal determinations
  endangersFunctioning : Bool     -- may compromise normal functioning, enrolment or pupils' results
  listedN3 : Bool                 -- one of n.º 3 a) to h)
  graveN4 : Bool                  -- n.º 4 a) or b)
  reiterated : Bool               -- the acts are repeated
  afterTempClosureNotRestored : Bool  -- n.º 5, first case
  deriving Repr

/-- Source: DLR 26/2005/A [corpo] art. 113 n.os 2 a 5 (vigor 1900-01-01). Applicable sanction, by the ladder:
n.º 2 warning; n.º 3 fine (incl. i) repeated n.º 2 acts); n.º 4 temporary closure (incl. c) repeated n.º 3 acts);
n.º 5 definitive closure (not restored after temporary closure, or repeated n.º 4 acts). -/
def art113_sanction (x : OwnerBreach) : Option OwnerSanction :=
  if x.afterTempClosureNotRestored || (x.graveN4 && x.reiterated) then some .definitiveClosure
  else if x.graveN4 || (x.listedN3 && x.reiterated) then some .temporaryClosure
  else if x.listedN3 || (x.breachesLaw && !x.endangersFunctioning && x.reiterated) then some .fine
  else if x.breachesLaw && !x.endangersFunctioning then some .warning
  else none

/-- Source: DLR 26/2005/A [corpo] art. 113 n.º 3 (vigor 1900-01-01). Fine of 2 to 20 national minimum wages. -/
def art113_fine (smn : Cents) : Frame := ⟨2 * smn, 20 * smn⟩

/-- Source: DLR 26/2005/A [corpo] art. 113 n.º 1 c) e n.º 4 (vigor 1900-01-01). Temporary closure of at most two
school years. -/
def art113_closureOk (schoolYears : Nat) : Bool := 0 < schoolYears && schoolYears ≤ 2

/-- Repetition always moves an owner's breach strictly up the ladder (unless already at the top). -/
theorem art113_reiteration_escalates (x : OwnerBreach) (s : OwnerSanction)
    (h : art113_sanction { x with reiterated := false } = some s) (hs : s ≠ .definitiveClosure) :
    ∃ t, art113_sanction { x with reiterated := true } = some t ∧ s.rank < t.rank := by
  cases x with
  | mk a b c d e f =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases f <;>
      simp [art113_sanction] at h ⊢ <;> subst h <;> simp_all [OwnerSanction.rank]

/-- Operating without authorisation carries a ceiling twice the art. 113 n.º 3 ceiling, and the frames overlap. -/
theorem art112_vs_art113_ceiling (smn : Cents) (h : 0 < smn) :
    (art112_coima smn).max = 2 * (art113_fine smn).max ∧
    (art113_fine smn).min < (art112_coima smn).min ∧ (art112_coima smn).min ≤ (art113_fine smn).max := by
  simp only [art112_coima, art113_fine]
  unfold Cents at *
  omega

/-! ### Art. 114 — sanctions on directores técnico-pedagógicos -/

inductive DirectorSanction where
  | warning | fine | suspension
  deriving DecidableEq, Repr

structure DirectorBreach where
  breachesDuty : Bool             -- legal or pedagogical determinations
  endangersFunctioning : Bool
  listedN3 : Bool                 -- n.º 3 a) to g)
  graveN4 : Bool                  -- grave negligence/disinterest, n.º 4 a) to e)
  reiterated : Bool
  deriving Repr

/-- Source: DLR 26/2005/A [corpo] art. 114 n.os 2 a 4 (vigor 1900-01-01). Applicable sanction: n.º 4 suspension
(incl. f) repeated n.º 3 acts); n.º 3 fine (incl. h) repeated n.º 2 acts); n.º 2 warning. -/
def art114_sanction (x : DirectorBreach) : Option DirectorSanction :=
  if x.graveN4 || (x.listedN3 && x.reiterated) then some .suspension
  else if x.listedN3 || (x.breachesDuty && !x.endangersFunctioning && x.reiterated) then some .fine
  else if x.breachesDuty && !x.endangersFunctioning then some .warning
  else none

/-- Source: DLR 26/2005/A [corpo] art. 114 n.º 3 (vigor 1900-01-01). Coima of 1 to 10 national minimum wages. -/
def art114_fine (smn : Cents) : Frame := ⟨smn, 10 * smn⟩

/-- Source: DLR 26/2005/A [corpo] art. 114 n.º 1 c) e n.º 4 (vigor 1900-01-01). Suspension of one month to one
year. -/
def art114_suspensionOk (months : Nat) : Bool := 1 ≤ months && months ≤ 12

/-! ### Art. 115 — teaching without qualification -/

/-- Source: DLR 26/2005/A [corpo] art. 115 n.º 1 (vigor 1900-01-01). Exercising teaching functions without
qualification or authorisation: 1 to 4 regional minimum wages. -/
def art115_n1 (smr : Cents) : Frame := ⟨smr, 4 * smr⟩

/-- Source: DLR 26/2005/A [corpo] art. 115 n.º 2 (vigor 1900-01-01). Teaching a level or subject without
qualification or authorisation: 1 to 3 regional minimum wages. -/
def art115_n2 (smr : Cents) : Frame := ⟨smr, 3 * smr⟩

/-- The n.º 2 frame lies inside the n.º 1 frame. -/
theorem art115_n2_inside_n1 (smr : Cents) (x : Cents)
    (hx : (art115_n2 smr).within x = true) : (art115_n1 smr).within x = true := by
  simp [Frame.within, art115_n1, art115_n2] at hx ⊢
  unfold Cents at *
  omega

/-! ### Art. 121 — adaptation period -/

/-- Source: DLR 26/2005/A [corpo] art. 121 (vigor 1900-01-01). Publication date of the diploma (DR n.º 212/2005,
2005-11-04), from which the one-year period runs. -/
def art121_publication : Date := ⟨2005, 11, 4⟩

/-- Source: DLR 26/2005/A [corpo] art. 121 (vigor 1900-01-01). End of the one-year period (same day, next year). -/
def art121_deadline : Date := ⟨art121_publication.y + 1, art121_publication.m, art121_publication.d⟩

/-- Source: DLR 26/2005/A [corpo] art. 121 (vigor 1900-01-01). An establishment created under earlier legislation
restructured its organs in time. -/
def art121_inTime (createdUnderPrior : Bool) (restructured : Date) : Bool :=
  !createdUnderPrior || decide (restructured ≤ art121_deadline)

end Law.Acts.DLR_26_2005_A.P014
