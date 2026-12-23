import Law.Common
import Law.LGT.Deadlines
import Law.Prazos.Counting

/-!
# DL 31/1989 (import relief: personal goods, marriage, inheritance, students, tourism, fuel), batch 007

## Articles formalized
* art. 3 (removal of residence: conditions on the goods, burden of proof): `art3Eligible`.
* art. 7 (12-month ban on lending/pledging/hiring/transfer, IVA on early disposal): `disposal`, `art7Disposal`.
* art. 8 (goods imported before settling: undertaking to settle within 6 months, guarantee, shifted
  start of the art. 3 n.º 1 a) period): `art8Admissible`, `art8Settled`, `art3PeriodEnd`.
* art. 11 (marriage: trousseau/movables; wedding gifts of unit value ≤ 1000 ecus): `art11GiftExempt`.
* art. 14 (marriage: declaration window 2 months before / 4 months after): `art14InWindow`.
* art. 15 (2-year ban, IVA on early disposal): `art15Disposal`.
* art. 18 (inheritance: declaration within 2 years of possession, extensions): `art18InTime`.
* art. 20 (students: trousseau, school material, used student-room furniture): `art20Exempt`.
* art. 78 (tourist publicity material, ≤ 25 % private commercial advertising): `art78Exempt`.
* art. 82 (fuel in normal tanks; portable tanks ≤ 10 l; vehicle definitions): `art82FuelExempt`.

Out-of-batch provisions defined locally (each with its own `Source:` line): art. 6 n.º 1 (12-month
window after settling, needed by art. 8) and art. 12 (conditions referred to by art. 11 n.º 2).

## Readings and modelling choices
* Month/year periods use `Law.LGT.Deadlines.addMonths`/`addYears` (CC art. 279 c), end-of-month clamp).
  "antes de decorrido o prazo" is strict (`<` the end date); "o mais tardar"/"não mais de" are `≤`.
* Judgement inputs ("casos justificados por circunstâncias especiais", "casos excepcionais", Ministerial
  authorisation, "evidente" propaganda purpose) are `Bool` inputs.
* art. 7 n.º 2 / art. 15 n.º 2, read literally, apply IVA to *every* disposal before the period ends,
  authorised or not; authorisation only makes the act lawful (`art7_authorised_still_taxed`). This
  matches the structure of n.º 1/n.º 2 and is not reported as a finding.
* art. 14 n.º 1 b) ("o mais tardar quatro meses após") is read as covering declarations made after the
  wedding. Read as a bare upper bound it would admit every earlier declaration and leave a) (with its
  guarantee) without effect: `art14_literal_b_swallows_a`. Drafting point, recorded as a note only.
* art. 7 counts from the "numeração" of the declaration, art. 15 from its "aceitação"; both are taken
  as a given `Date` input. art. 7 = 12 months, art. 15 = 2 years: `art7_art15_differ`.
* art. 8 n.º 2 moves the end of the art. 3 n.º 1 a) six-month usage period to the acceptance date of the
  declaration; importing early can therefore make the usage condition fail
  (`art8_early_import_can_fail_usage`). This is the rule, not a finding.
* art. 82: "veículo automóvel de turismo" is the complement of "comercial" (n.º 2 b)), so the
  classification is total; motorcycles are a separate category. Litres are whole `Nat`.
* art. 82 is "sem prejuízo" of arts. 83–85 (quantity limits for commercial vehicles etc.): not encoded.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Left out
art. 92 (saving clause for returning workers) is triaged `reference-only`.
-/

namespace Law.Acts.DL_31_1989.P007
open Law Law.Date
open Law.LGT.Deadlines (addMonths addYears)
open Law.Prazos (mesesAntes)

/-! ## art. 3 and art. 8: removal of residence -/

/-- Source: DL 31/1989 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Normal window: declaration before 12 months
from the date residence was fixed in Portugal, unless special justified case. -/
def art6InWindow (settled decl : Date) (specialCase : Bool) : Bool :=
  specialCase || decide (decl < addMonths settled 12)

/-- Source: DL 31/1989 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Import before settling is admissible
(notwithstanding art. 6 n.º 1) with an undertaking to settle within six months and a guarantee. -/
def art8Admissible (undertaking guarantee : Bool) : Bool := undertaking && guarantee

/-- Source: DL 31/1989 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The undertaking is honoured when residence is
effectively fixed within six months (counted from the acceptance of the declaration). -/
def art8Settled (accepted settled : Date) : Bool := decide (settled ≤ addMonths accepted 6)

/-- Source: DL 31/1989 [corpo] art. 8 n.º 2 (vigor 1900-01-01). End of the art. 3 n.º 1 a) usage period:
the date residence outside the Community ceased, or, under art. 8, the acceptance date of the declaration. -/
def art3PeriodEnd (leftOutside accepted : Date) (underArt8 : Bool) : Date :=
  if underArt8 then accepted else leftOutside

/-- Facts about one personal good, for art. 3. -/
structure Good where
  possessed : Bool          -- in the owner's possession
  consumable : Bool
  usedSince : Date          -- start of use at the former normal residence
  sameUse : Bool            -- to be used for the same purposes in the Portuguese residence (n.º 1 b))
  domesticTaxPaid : Bool    -- acquired under the general taxation conditions of its home market (n.º 2)
  exportRelief : Bool       -- benefited from an exemption/refund of turnover tax on export (n.º 2)
  deriving Repr

/-- Goods eligible for the removal-of-residence relief: possession and, if non-consumable, use since
at least six months before `periodEnd` (waivable for special circumstances, and proven), same use,
domestic tax paid, no export relief.

Source: DL 31/1989 [corpo] art. 3 n.º 1 a) b), n.º 2, n.º 3 (vigor 1900-01-01);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def art3Eligible (g : Good) (periodEnd : Date) (specialCirc proved : Bool) : Bool :=
  let a := specialCirc ||
    (g.possessed && (g.consumable || decide (g.usedSince ≤ mesesAntes periodEnd 6)))
  a && proved && g.sameUse && g.domesticTaxPaid && !g.exportRelief

/-- Residence left on 28 February 2026: the use has to come from 28 August 2025, and a good used
only since the 31st does not qualify. -/
example :
    let g (d : Date) : Good := ⟨true, false, d, true, true, false⟩
    art3Eligible (g ⟨2025, 8, 28⟩) ⟨2026, 2, 28⟩ false true = true ∧
    art3Eligible (g ⟨2025, 8, 31⟩) ⟨2026, 2, 28⟩ false true = false := by
  decide

/-- The special-circumstances waiver of n.º 1 a) never rescues goods that fail n.º 2 (export relief). -/
theorem art3_waiver_does_not_cover_n2 (g : Good) (e : Date) (p : Bool) (h : g.exportRelief = true) :
    art3Eligible g e true p = false := by
  simp [art3Eligible, h]

/-- art. 8 n.º 2: a good used from 1 March 2024, whose owner leaves on 1 October 2024 but imports early
(acceptance 1 August 2024), qualifies under the normal regime and fails under art. 8. -/
theorem art8_early_import_can_fail_usage :
    let g : Good := ⟨true, false, ⟨2024, 3, 1⟩, true, true, false⟩
    art3Eligible g (art3PeriodEnd ⟨2024, 10, 1⟩ ⟨2024, 8, 1⟩ false) false true = true ∧
    art3Eligible g (art3PeriodEnd ⟨2024, 10, 1⟩ ⟨2024, 8, 1⟩ true) false true = false := by
  decide

/-! ## art. 7 and art. 15: restricted disposal -/

/-- Outcome of lending, pledging, hiring or transferring relieved goods. -/
structure DisposalOutcome where
  lawful : Bool   -- permitted without authorisation, or authorised
  ivaDue : Bool   -- IVA at the rate and value of the disposal date
  deriving DecidableEq, Repr

/-- Generic ban of `months` months from `start`; early disposal is lawful only if authorised, and always
attracts IVA (n.º 2). -/
def disposal (months : Nat) (start act : Date) (authorised : Bool) : DisposalOutcome :=
  if act < addMonths start months then ⟨authorised, true⟩ else ⟨true, false⟩

/-- Source: DL 31/1989 [corpo] art. 7 n.º 1, n.º 2 (vigor 1991-07-01). Removal-of-residence goods: 12 months
from the numbering of the declaration; Minister of Finance may authorise; IVA on early disposal. -/
def art7Disposal (numbered act : Date) (authorised : Bool) : DisposalOutcome :=
  disposal 12 numbered act authorised

/-- Source: DL 31/1989 [corpo] art. 15 n.º 1, n.º 2 (vigor 1900-01-01). Marriage goods: two years from the
acceptance of the declaration; exceptional justified cases on request to the Minister; IVA on early disposal. -/
def art15Disposal (accepted act : Date) (authorised : Bool) : DisposalOutcome :=
  disposal 24 accepted act authorised

/-- Literal reading of n.º 2: authorisation makes an early disposal lawful but never removes IVA. -/
theorem art7_authorised_still_taxed (s a : Date) (h : a < addMonths s 12) :
    art7Disposal s a true = ⟨true, true⟩ := by
  simp [art7Disposal, disposal, h]

theorem art15_authorised_still_taxed (s a : Date) (h : a < addMonths s 24) :
    art15Disposal s a true = ⟨true, true⟩ := by
  simp [art15Disposal, disposal, h]

/-- Thirteen months after the declaration: free under art. 7, still banned (and taxed) under art. 15. -/
theorem art7_art15_differ :
    art7Disposal ⟨2024, 1, 15⟩ ⟨2025, 2, 15⟩ false = ⟨true, false⟩ ∧
    art15Disposal ⟨2024, 1, 15⟩ ⟨2025, 2, 15⟩ false = ⟨false, true⟩ := by
  decide

/-! ## art. 11, 12, 14: marriage -/

/-- Source: DL 31/1989 [corpo] art. 12 a) b) (vigor 1900-01-01). Beneficiary of the marriage relief: normal
residence outside the Community for ≥ 12 consecutive months (or intended ≥ 12 months), and proof of the
marriage or of the official steps towards it. -/
def art12Qualifies (monthsOutside : Nat) (intended12 : Bool) (marriageProof : Bool) : Bool :=
  (decide (12 ≤ monthsOutside) || intended12) && marriageProof

/-- Source: DL 31/1989 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Wedding gifts: unit value ≤ 1000 ecus
(here in ecu cents, ≤ 100000), from donors resident outside the Community, to a person meeting art. 12. -/
def art11GiftExempt (unitValueEcuCents : Nat) (donorOutside recipientQualifies : Bool) : Bool :=
  decide (unitValueEcuCents ≤ 100000) && donorOutside && recipientQualifies

/-- Source: DL 31/1989 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Trousseau and movables (even new) of a person
moving normal residence from outside the Community to Portugal on marriage, subject to arts. 12–15. -/
def art11MovablesExempt (movesOnMarriage art12ok inWindow : Bool) : Bool :=
  movesOnMarriage && art12ok && inWindow

/-- Source: DL 31/1989 [corpo] art. 14 n.º 1 a) b) (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back in a). Declaration window: a) before the wedding but not
more than 2 months before the planned date (with guarantee); b) after the wedding, at the latest 4
months after it; unless special justified case.

n.º 2: one or several imports, each tested. -/
def art14InWindow (planned decl : Date) (celebrated : Option Date) (guarantee specialCase : Bool) : Bool :=
  let before := match celebrated with
    | some c => decide (decl < c)
    | none => true
  let a := before && decide (mesesAntes planned 2 ≤ decl) && guarantee
  let b := match celebrated with
    | some c => decide (c ≤ decl) && decide (decl ≤ addMonths c 4)
    | none => false
  specialCase || a || b

/-- Wedding planned for 30 April: the declaration may be made from 28 February on. -/
example :
    art14InWindow ⟨2026, 4, 30⟩ ⟨2026, 2, 28⟩ none true false = true ∧
    art14InWindow ⟨2026, 4, 30⟩ ⟨2026, 2, 27⟩ none true false = false := by decide

/-- Literal b) as a bare upper bound ("o mais tardar quatro meses após"). -/
def art14LiteralB (decl c : Date) : Bool := decide (decl ≤ addMonths c 4)

/-- Read as a bare upper bound, b) would accept a declaration a year before the wedding, without a
guarantee, which a) excludes; that reading would leave a) without effect. -/
theorem art14_literal_b_swallows_a :
    art14LiteralB ⟨2024, 1, 10⟩ ⟨2025, 1, 10⟩ = true ∧
    art14InWindow ⟨2025, 1, 10⟩ ⟨2024, 1, 10⟩ (some ⟨2025, 1, 10⟩) false false = false := by
  decide

/-- Window boundary: 4 months after the wedding is in, the next day is out. -/
theorem art14_b_boundary :
    art14InWindow ⟨2024, 6, 1⟩ ⟨2024, 10, 1⟩ (some ⟨2024, 6, 1⟩) false false = true ∧
    art14InWindow ⟨2024, 6, 1⟩ ⟨2024, 10, 2⟩ (some ⟨2024, 6, 1⟩) false false = false := by
  decide

/-! ## art. 18: inheritance -/

/-- Source: DL 31/1989 [corpo] art. 18 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Declaration at the latest two
years after taking possession, extended by `extensionMonths` granted by the director-general of Customs for
exceptional circumstances (0 otherwise); imports may be split, each tested. -/
def art18InTime (possession decl : Date) (extensionMonths : Nat) : Bool :=
  decide (decl ≤ addMonths (addYears possession 2) extensionMonths)

/-- Without an extension the deadline is exactly two years: the anniversary is in, the next day out. -/
theorem art18_boundary :
    art18InTime ⟨2023, 5, 10⟩ ⟨2025, 5, 10⟩ 0 = true ∧
    art18InTime ⟨2023, 5, 10⟩ ⟨2025, 5, 11⟩ 0 = false := by
  decide

/-! ## art. 20: students -/

inductive StudentGood
  | trousseau        -- personal or household linen, even new (n.º 2 b))
  | schoolMaterial   -- objects/instruments normally used in studies, incl. calculators, typewriters (n.º 2 c))
  | roomFurniture    -- movables constituting the normal furniture of a student room
  | other
  deriving DecidableEq, Repr

/-- Source: DL 31/1989 [corpo] art. 20 n.º 1, n.º 2 a) b) c) (vigor 1900-01-01). Exempt: trousseau, school
material and *used* student-room furniture of a full-time enrolled student coming to reside in Portugal to
study, for personal use. -/
def art20Exempt (k : StudentGood) (used fullTimeEnrolled comesToStudy personalUse : Bool) : Bool :=
  let goodOk := match k with
    | .trousseau => true
    | .schoolMaterial => true
    | .roomFurniture => used
    | .other => false
  goodOk && fullTimeEnrolled && comesToStudy && personalUse

/-- New furniture is never exempt, while new linen (trousseau) can be. -/
theorem art20_new_furniture_vs_linen :
    art20Exempt .roomFurniture false true true true = false ∧
    art20Exempt .trousseau false true true true = true := by
  decide

/-! ## art. 78: tourist publicity material -/

inductive TourismItem
  | publicity        -- a): leaflets, brochures, posters, maps, calendars, etc.
  | hotelLists       -- b): hotel lists/yearbooks by official tourism bodies, foreign transport timetables
  | technical        -- c): technical material sent to accredited representatives of official tourism bodies
  deriving DecidableEq, Repr

/-- Source: DL 31/1989 [corpo] art. 78 a) b) c) (vigor 1900-01-01). a) free distribution, aim of attracting
visits abroad, ≤ 25 % private commercial advertising (`adShare` in milli-percent), evident general propaganda
purpose; b) free distribution, ≤ 25 % advertising; c) not intended for distribution. -/
def art78Exempt (k : TourismItem) (adShare : Rate) (freeDistribution promotesVisits evidentPropaganda
    notForDistribution : Bool) : Bool :=
  match k with
  | .publicity => freeDistribution && promotesVisits && decide (adShare ≤ 25000) && evidentPropaganda
  | .hotelLists => freeDistribution && decide (adShare ≤ 25000)
  | .technical => notForDistribution

/-- Cliff at 25 %: 25,000 % advertising is exempt, 25,001 % is not. -/
theorem art78_cliff :
    art78Exempt .hotelLists 25000 true false false false = true ∧
    art78Exempt .hotelLists 25001 true false false false = false := by
  decide

/-! ## art. 82: fuel -/

/-- A road motor vehicle, as relevant to art. 82 n.º 2. -/
structure Vehicle where
  motorcycle : Bool
  seatsInclDriver : Nat      -- persons it is fit and intended to carry, incl. driver
  carriesGoods : Bool        -- fit and intended for goods transport
  specificUse : Bool         -- assigned to a specific use other than transport proper
  deriving Repr

/-- Source: DL 31/1989 [corpo] art. 82 n.º 2 a) b) (vigor 1900-01-01). Commercial: more than nine persons incl.
driver, or goods, or specific non-transport use; tourism: any other motor vehicle. -/
def isCommercial (v : Vehicle) : Bool :=
  !v.motorcycle && (decide (9 < v.seatsInclDriver) || v.carriesGoods || v.specificUse)

def isTourism (v : Vehicle) : Bool := !v.motorcycle && !isCommercial v

/-- Source: DL 31/1989 [corpo] art. 82 n.º 1 a) b) (vigor 1900-01-01). Fuel exempt: all fuel in normal tanks
(of tourism/commercial vehicles, motorcycles, special-use containers; limits of arts. 83–85 not encoded),
plus fuel in portable tanks on board tourism vehicles or motorcycles up to 10 l per vehicle. Returns litres. -/
def art82FuelExempt (v : Vehicle) (normalTankL portableL : Nat) : Nat :=
  normalTankL + (if v.motorcycle || isTourism v then min portableL 10 else 0)

/-- Portable-tank fuel is never exempt on a commercial vehicle. -/
theorem art82_commercial_no_portable (v : Vehicle) (n p : Nat) (h : isCommercial v = true) :
    art82FuelExempt v n p = n := by
  have hm : v.motorcycle = false := by
    cases hv : v.motorcycle <;> simp_all [isCommercial]
  simp [art82FuelExempt, isTourism, hm, h]

/-- Nine seats incl. driver, no goods, no specific use: a tourism vehicle (the boundary is "mais de nove"). -/
theorem art82_nine_seats_tourism :
    isTourism ⟨false, 9, false, false⟩ = true ∧ isCommercial ⟨false, 10, false, false⟩ = true := by
  decide

/-- The portable allowance never exceeds 10 l per vehicle. -/
theorem art82_portable_cap (v : Vehicle) (n p : Nat) : art82FuelExempt v n p ≤ n + 10 := by
  unfold art82FuelExempt
  split <;> omega

end Law.Acts.DL_31_1989.P007
