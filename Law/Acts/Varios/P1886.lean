import Law.Common

/-!
# Miscellaneous acts, batch 1886

Articles from Lei 65/2007 (municipal civil protection), Lei 49/2012 (municipal managerial posts), Lei 39/2025
(transitional rule on marriages of minors), Portaria 332/2012 (distribution of CIEG electricity costs), Portaria
188/2014 (SAAS social-attendance service), Portaria 59/2015 (residential homes for persons with disabilities) and
Portaria 77/2018 (Chave Móvel Digital). DRR 26/2024/M arts. 12-16 are triaged (organisational).

## Articles formalized
* Lei 65/2007 art. 14-A (municipal coordinator: 3-year commission, designation by the mayor, licenciatura and
  experience, remuneration equated only to a post of the municipality's own structure), art. 25 (180 days).
* Lei 49/2012 art. 4 (post → grade mapping; 3.º grau or lower paid between positions 3 and 6 of técnico superior),
  art. 11 (8 years since the degree; prior approval for non-bound candidates; 5-year commission renewable once;
  10-year cap; 5-year bar; effects; 30-day publication; nullity between elections and installation, except
  substitution), art. 24 (representation expenses: which grades, competent organ).
* Lei 39/2025 art. 6 (marriages at 16-17 celebrated before entry into force stay valid and keep the old rules
  until both spouses are of age).
* Portaria 332/2012 art. 2 (voltage levels, BTN split at 20,7 kVA), art. 4 (allocation keys, α split, deadlines,
  ERSE fallback), art. 5 (n.os 5-8: K-factor despacho timing, CMEC and sustainability allocation per client),
  art. 7 (transitional percentages for tariff convergence, 45-day window for K factors).
* Portaria 188/2014 art. 7 (at least 6 hours a day), art. 14-A (5 working days' notice or next working day),
  art. 18 (entry into force 30 days after publication).
* Portaria 59/2015 art. 3 (scope; arts. 16 and 20 not applicable to b)/c) unless a >30 % enlargement of a lar
  residencial), art. 6 (age 16, exception), art. 7 (30 residents), art. 14 (staffing ratios), art. 22 (18 months).
* Portaria 77/2018 art. 2 (identifier, single phone or e-mail, 4-8 digit PIN, qualified certificate from 16).

## Modelling choices and readings
* "N anos/meses" are calendar years/months (`addYears` keeps month and day; `addMonths` clamps the day). Day
  counts are calendar days; working days (Portaria 188/2014 art. 14-A) are integer indices on a working-day
  calendar supplied by the caller. Entry-into-force dates not printed in the batch are parameters.
* Lei 49/2012 art. 11 n.º 4: the 5-year bar is read as running from the end of the previous tenure in the same
  post. n.º 7: "entre a realização de eleições ... e a instalação" is read as election day inclusive, installation
  day exclusive. n.º 6: the 30 days run from the despacho date.
* Lei 49/2012 art. 11 n.os 3/4: one 5-year commission plus one 5-year renewal is exactly 10 years, so the n.º 4
  cap never cuts a regular commission short (`regular_tenure_meets_cap`); n.º 4 adds only the bar. Note.
* Lei 39/2025 art. 6: "realizados até à entrada em vigor" is read as celebrated before the entry-into-force day;
  "maiores de 16 anos e menores de 18 anos" is read as: each spouse who was a minor at the wedding was at least 16.
  Majority at 18 from CC art. 122 (defined locally). `old_regime_at_most_two_years`: the old rules stop applying at
  the latest two years after the wedding.
* Portaria 332/2012: amounts in cents, α in milli-percent (100 % = 100000), α-split kept exact (units 10⁻⁵ cent);
  proportional keys floor to the cent (the text does not round). The K-factor price formulas of art. 5 n.º 3 are
  "(ver documento original)" in the DB and are not formalized; the rest of art. 5 is. Contracted power in tenths
  of kVA (20,7 kVA = 207). Despacho deadlines: n.º 4 by 20 Sept (amendable until 30 Nov, n.º 7), α by 30 Sept
  (n.º 8), K factors by 15 Sept (art. 5 n.º 6); a timely despacho governs the next calendar year's tariffs. What a
  late despacho does is not stated; it is read as missing, so the ERSE fallback of art. 4 n.º 9 applies.
* Portaria 332/2012 art. 4 n.º 8 excludes "o CIEG referido na alínea c) do n.º 1" of art. 3, which is not in the
  batch: a `Bool` input.
* Portaria 59/2015 art. 3 n.º 3: "alargamento da capacidade superior a 30 %" is (new − old) > 30 % of old. With the
  art. 7 cap of 30 residents the exception is reachable only from a capacity of at most 23
  (`enlargement_exception_needs_small_home`). Note, not a finding.
* Portaria 59/2015 art. 14 n.º 2: "correspondente a 1/3 (1/10) da ocupação" is read as a floor: staff × 3 ≥
  occupancy, i.e. the ceiling of the fraction (`ada_rule_iff_ceiling`). At full capacity: 10 and 3 staff.
* Portaria 59/2015 art. 6 n.º 2: the under-16 exception is stated without the n.º 1 a)-d) grounds; modelled as
  written.

## Findings
None.

## Left out
Lei 65/2007 art. 14-A n.os 1, 2, 6 (one coordinator per municipality, territorial scope, representation expenses
"nos termos da lei"); Lei 49/2012 art. 24 amount (fixed by the central-administration despacho: a parameter);
Portaria 332/2012 art. 2 definitions other than voltage levels and contracted power; art. 5 n.º 3 formulas (data
gap) and n.os 1-2 (modulation principle, no numbers); Portaria 188/2014 art. 7 n.os 1, 3 and art. 14-A n.º 3;
Portaria 59/2015 art. 14 n.os 3 and 5 (judgment / optional doctor).
-/

namespace Law.Acts.Varios.P1886

open Law

/-! ## Calendar helpers -/

/-- Add whole calendar years, keeping month and day. -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Add whole calendar months, clamping the day to the last day of the resulting month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.m - 1 + n
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Lei 49/2012 art. 4: municipal managerial posts -/

/-- Grades of managerial posts. -/
inductive Grade where
  | superior1
  | intermediate1
  | intermediate2
  | intermediate3OrLower
  deriving DecidableEq, Repr

/-- Managerial posts of a câmara municipal. -/
inductive MunicipalPost where
  | diretorMunicipal
  | diretorDepartamento
  | chefeDivisao
  /-- A post of intermediate direction of 3.º grau or lower, created by the organic structure (n.º 2). -/
  | intermediateLower
  deriving DecidableEq, Repr

/-- Source: Lei 49/2012 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Grade corresponding to each municipal post
(a) diretor municipal = superior 1.º grau, b) departamento = intermédia 1.º, c) divisão = intermédia 2.º; n.º 2
lower grades). -/
def MunicipalPost.grade : MunicipalPost → Grade
  | .diretorMunicipal => .superior1
  | .diretorDepartamento => .intermediate1
  | .chefeDivisao => .intermediate2
  | .intermediateLower => .intermediate3OrLower

/-- Source: Lei 49/2012 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Posts of 3.º grau or lower exist only if the
organic structure provides them; the three posts of n.º 1 always exist in the scheme. -/
def postAvailable (structureProvidesLower : Bool) : MunicipalPost → Bool
  | .intermediateLower => structureProvidesLower
  | _ => true

/-- Source: Lei 49/2012 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Remuneration of a 3.º-grau-or-lower post: fixed by
the assembleia municipal on the câmara's proposal, at a remuneratory position of the técnico superior career between
the 3.ª and the 6.ª inclusive; requirements must include an adequate licenciatura. -/
def lowerPostRemunerationValid (fixedByAssemblyOnCamaraProposal : Bool) (position : Nat) : Bool :=
  fixedByAssemblyOnCamaraProposal && 3 ≤ position && position ≤ 6

/-! ## Lei 49/2012 art. 11: superior posts -/

/-- Source: Lei 49/2012 [corpo] art. 11 n.os 1-2 (vigor 1900-01-01). Eligibility for a superior post: degree
completed at least eight years before the opening of the competition, adequate competence (judgment), and, for a
candidate not bound to the Public Administration, prior approval of the câmara on the mayor's proposal. -/
def superiorEligible (degreeDate competitionOpening : Date) (adequateProfile boundToAP priorCamaraApproval : Bool) :
    Bool :=
  decide (addYears degreeDate 8 ≤ competitionOpening) && adequateProfile && (boundToAP || priorCamaraApproval)

/-- Source: Lei 49/2012 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Commission of service: five years from the start;
renewable once for an equal period without a new competition. -/
def commissionYears : Nat := 5

/-- Source: Lei 49/2012 [corpo] art. 11 n.º 3 (vigor 1900-01-01). End of the commission, with or without the single
renewal. -/
def commissionEnd (start : Date) (renewed : Bool) : Date :=
  addYears start (if renewed then 2 * commissionYears else commissionYears)

/-- Source: Lei 49/2012 [corpo] art. 11 n.º 4 (vigor 1900-01-01). Global cap of 10 consecutive years on commission
plus renewal. -/
def tenureCapYears : Nat := 10

/-- Source: Lei 49/2012 [corpo] art. 11 n.º 4 (vigor 1900-01-01). A tenure from `start` to `stop` respects the
10-year cap. -/
def withinCap (start stop : Date) : Bool := decide (stop ≤ addYears start tenureCapYears)

/-- Source: Lei 49/2012 [corpo] art. 11 n.º 4 (vigor 1900-01-01). The same manager may be appointed again to the
same post only once five years have passed since the end of the previous tenure in it. -/
def reappointmentAllowed (previousEnd appointment : Date) : Bool :=
  decide (addYears previousEnd 5 ≤ appointment)

/-- Source: Lei 49/2012 [corpo] art. 11 n.º 5 (vigor 1900-01-01). Appointment takes effect on the despacho date
unless another date is expressly fixed. -/
def appointmentEffect (despacho : Date) (fixedDate : Option Date) : Date := fixedDate.getD despacho

/-- Source: Lei 49/2012 [corpo] art. 11 n.º 6 (vigor 1900-01-01). The reasoned despacho, with a CV note, is published
in the Diário da República within 30 days of its date. -/
def publicationTimely (despacho publication : Date) (withCvNote : Bool) : Bool :=
  withCvNote && decide (despacho ≤ publication) && decide (publication ≤ despacho.addDays 30)

/-- Source: Lei 49/2012 [corpo] art. 11 n.os 7-8 (vigor 1900-01-01). A designation for a superior post is null if
made between the general or intercalary elections of the executive and the installation of the newly elected câmara
(election day inclusive, installation day exclusive), unless it is a designation by substitution (art. 27 Lei
2/2004 / art. 19). -/
def designationNull (election installation despacho : Date) (bySubstitution : Bool) : Bool :=
  !bySubstitution && decide (election ≤ despacho) && decide (despacho < installation)

/-- One commission plus its single renewal lasts exactly the 10-year cap: n.º 4 never shortens a regular tenure. -/
theorem regular_tenure_meets_cap (start : Date) (renewed : Bool) :
    withinCap start (commissionEnd start renewed) = true ∧
    (renewed = true → commissionEnd start renewed = addYears start tenureCapYears) := by
  have key : ∀ k, k ≤ tenureCapYears → withinCap start (addYears start k) = true := by
    intro k hk
    simp only [withinCap, decide_eq_true_eq]
    show Date.key _ ≤ Date.key _
    simp only [Date.key, addYears, tenureCapYears] at *
    omega
  cases renewed
  · exact ⟨key _ (by decide), fun h => nomatch h⟩
  · exact ⟨key _ (by decide), fun _ => rfl⟩

/-- Substitution designations escape the nullity window. -/
theorem substitution_never_null (e i d : Date) : designationNull e i d true = false := by
  simp [designationNull]

/-! ## Lei 49/2012 art. 24: representation expenses -/

/-- Source: Lei 49/2012 [corpo] art. 24 n.os 1-2 (vigor 1900-01-01). Representation expenses may be paid to superior
1.º grau and intermediate 1.º and 2.º grau holders, in the amount set for central-administration managers
(`centralAmount`), when granted by the assembleia municipal on the câmara's proposal. -/
def representationExpenses (g : Grade) (grantedByAssemblyOnProposal : Bool) (centralAmount : Cents) : Cents :=
  match g with
  | .superior1 | .intermediate1 | .intermediate2 => if grantedByAssemblyOnProposal then centralAmount else 0
  | .intermediate3OrLower => 0

/-- Posts of 3.º grau or lower never receive representation expenses under art. 24. -/
theorem lower_posts_no_expenses (b : Bool) (a : Cents) :
    representationExpenses MunicipalPost.intermediateLower.grade b a = 0 := rfl

/-! ## Lei 65/2007 art. 14-A and art. 25: municipal civil-protection coordinator -/

/-- Source: Lei 65/2007 [corpo] art. 14-A n.º 3 (vigor 2019-04-02). Commission of service of the municipal
coordinator: three years from designation by the mayor (on whom he depends hierarchically and functionally). -/
def coordinatorCommissionEnd (designation : Date) : Date := addYears designation 3

/-- Source: Lei 65/2007 [corpo] art. 14-A n.º 4 (vigor 2019-04-02). Eligibility: licenciatura and adequate functional
experience, with or without a public employment relationship. -/
def coordinatorEligible (licenciatura adequateExperience : Bool) : Bool := licenciatura && adequateExperience

/-- Source: Lei 65/2007 [corpo] art. 14-A n.os 3, 5 (vigor 2019-04-02). Designation and remuneration are valid when the
mayor designates and the câmara deliberates on the mayor's proposal; the remuneration may be equated, for that sole
purpose, only to a managerial post existing in that câmara (`equatedTo`), or to none. -/
def coordinatorStatusValid (designatedByMayor camaraDeliberatedOnProposal structureProvidesLower : Bool)
    (equatedTo : Option MunicipalPost) : Bool :=
  designatedByMayor && camaraDeliberatedOnProposal &&
    (match equatedTo with
     | none => true
     | some p => postAvailable structureProvidesLower p)

/-- Source: Lei 65/2007 [corpo] art. 25 (vigor 1900-01-01). Municipalities adapt their services within 180 days of
the law's entry into force (a parameter). -/
def adaptationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 180

/-! ## Lei 39/2025 art. 6: marriages of 16-17-year-olds -/

/-- Source: DL 47344/1966 [anexo] art. 122 (vigor 1978-04-01). "É menor quem não tiver ainda completado dezoito anos":
the date a person born on `birth` comes of age. -/
def majorityDate (birth : Date) : Date := addYears birth 18

/-- Source: Lei 39/2025 [corpo] art. 6 (vigor 1900-01-01). A marriage is covered by the transitional rule when it was
legally celebrated before the law's entry into force and each spouse was at least 16 at the wedding; it then stays
valid (and so does the resulting emancipation). -/
def transitionalMarriage (wedding entryIntoForce birth1 birth2 : Date) (legallyCelebrated : Bool) : Bool :=
  legallyCelebrated && decide (wedding < entryIntoForce) &&
    decide (addYears birth1 16 ≤ wedding) && decide (addYears birth2 16 ≤ wedding)

/-- Source: Lei 39/2025 [corpo] art. 6 (vigor 1900-01-01). On date `d`, a covered marriage is still governed by the
amended or revoked rules: until both spouses have come of age. -/
def oldRulesApply (wedding entryIntoForce birth1 birth2 : Date) (legallyCelebrated : Bool) (d : Date) : Bool :=
  transitionalMarriage wedding entryIntoForce birth1 birth2 legallyCelebrated &&
    (decide (d < majorityDate birth1) || decide (d < majorityDate birth2))

/-- The old regime never lasts beyond two years after the wedding. -/
theorem old_regime_at_most_two_years (w e b1 b2 : Date) (lc : Bool) (d : Date)
    (h : addYears w 2 ≤ d) : oldRulesApply w e b1 b2 lc d = false := by
  unfold oldRulesApply transitionalMarriage majorityDate
  cases lc
  · simp
  · simp only [Bool.true_and, Bool.and_eq_false_iff, Bool.or_eq_false_iff, decide_eq_false_iff_not]
    by_cases h1 : addYears b1 16 ≤ w
    · by_cases h2 : addYears b2 16 ≤ w
      · right
        have k : (addYears w 2).key ≤ d.key := h
        have k1 : (addYears b1 16).key ≤ w.key := h1
        have k2 : (addYears b2 16).key ≤ w.key := h2
        simp only [addYears, Date.key] at k k1 k2
        constructor
        · intro hl
          have : d.key < (addYears b1 18).key := hl
          simp only [addYears, Date.key] at this
          omega
        · intro hl
          have : d.key < (addYears b2 18).key := hl
          simp only [addYears, Date.key] at this
          omega
      · exact Or.inl (Or.inr h2)
    · exact Or.inl (Or.inl (Or.inr h1))

/-! ## Portaria 332/2012: allocation of CIEG -/

/-- Voltage levels / supply types (art. 2 f)). -/
inductive Level where
  | MAT | AT | MT | BTE | BTNge | BTNlt
  deriving DecidableEq, Repr

/-- Source: Portaria 332/2012 [decreto] art. 2 f) (vigor 1900-01-01). Normal low voltage is split at a contracted
power of 20,7 kVA (power in tenths of kVA): BTN> from 20,7 inclusive, BTN< below. -/
def btnLevel (contractedTenthsKVA : Nat) : Level :=
  if 207 ≤ contractedTenthsKVA then .BTNge else .BTNlt

/-- Source: Portaria 332/2012 [decreto] art. 4 n.º 5 (vigor 2015-10-15). For the n.º 4 costs (tariff convergence,
CAE) the two BTN levels are aggregated into one BTN level. -/
def aggregateBTN : Level → Level
  | .BTNlt => .BTNge
  | l => l

/-- The allocation key of each CIEG (art. 4 n.os 1-4). -/
inductive Key where
  | energy | customers | contractedPower | despacho
  deriving DecidableEq, Repr

/-- CIEG cost kinds named in art. 4. -/
inductive Cieg where
  | preNonRenewable | powerGuarantee | deferredDL165 | sustainability | hydroLand | ppec
  | preRenewable | cmec | tariffConvergence | cae
  deriving DecidableEq, Repr

/-- Source: Portaria 332/2012 [decreto] art. 4 n.os 1-4 (vigor 2015-10-15). Base key by which each CIEG is split
among voltage levels: energy delivered (n.º 1), number of final customers (n.º 2), contracted power (n.º 3, CMEC),
ministerial despacho (n.º 4). -/
def baseKey : Cieg → Key
  | .preNonRenewable | .powerGuarantee | .deferredDL165 | .sustainability | .hydroLand | .ppec => .energy
  | .preRenewable => .customers
  | .cmec => .contractedPower
  | .tariffConvergence | .cae => .despacho

/-- Source: Portaria 332/2012 [decreto] art. 4 n.º 8 (vigor 2015-10-15). CIEG that may have an α share split by
contracted power (CMEC already is; tariff convergence is not listed). -/
def alphaEligible : Cieg → Bool
  | .preRenewable | .preNonRenewable | .cae | .powerGuarantee | .deferredDL165 | .sustainability
  | .hydroLand | .ppec => true
  | .cmec | .tariffConvergence => false

/-- Source: Portaria 332/2012 [decreto] art. 4 n.os 1-3 (vigor 2015-10-15). Share of a level in a CIEG amount split
proportionally to the level's weight (kWh, customers or contracted power) over the total weight, floored to the
cent. -/
def proportionalShare (total weight totalWeight : Nat) : Nat := total * weight / totalWeight

/-- Source: Portaria 332/2012 [decreto] art. 4 n.º 8 (vigor 2015-10-15). Part of CIEG_i split by contracted power:
α × CIEG_i, α in [0, 1] (milli-percent, 100000 = 1), only for eligible CIEG and not for the one excluded by art. 3
n.º 1 c); exact in 10⁻⁵ cent. The remainder follows the base keys. -/
def alphaPart (c : Cieg) (excludedArt3_1c : Bool) (amount : Cents) (alpha : Rate) : Int :=
  if alphaEligible c && !excludedArt3_1c && decide (0 ≤ alpha) && decide (alpha ≤ 100000) then
    scaled amount alpha else 0

/-- Source: Portaria 332/2012 [decreto] art. 4 n.º 8 (vigor 2015-10-15). The remaining part, split by the base key. -/
def baseKeyPart (c : Cieg) (excludedArt3_1c : Bool) (amount : Cents) (alpha : Rate) : Int :=
  amount * 100000 - alphaPart c excludedArt3_1c amount alpha

/-- The α split never takes more than the whole CIEG, nor makes the base-key part negative. -/
theorem alpha_split_bounded (c : Cieg) (x : Bool) (amount : Cents) (alpha : Rate) (h : 0 ≤ amount) :
    0 ≤ alphaPart c x amount alpha ∧ 0 ≤ baseKeyPart c x amount alpha := by
  unfold baseKeyPart alphaPart scaled
  split
  · rename_i hc
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
    obtain ⟨⟨⟨-, -⟩, h0⟩, h1⟩ := hc
    constructor
    · exact Int.mul_nonneg h h0
    · have : amount * alpha ≤ amount * 100000 := Int.mul_le_mul_of_nonneg_left h1 h
      simp only [Cents, Rate] at *
      omega
  · simp only [Cents, Rate] at *
    constructor <;> omega

/-- Proportional floor shares of two levels never exceed the total when the weights fit in the total weight. -/
theorem shares_le_total (t a b w : Nat) (h : a + b ≤ w) :
    proportionalShare t a w + proportionalShare t b w ≤ t := by
  unfold proportionalShare
  rcases Nat.eq_zero_or_pos w with hw | hw
  · subst hw; simp
  · have h1 : t * a / w + t * b / w ≤ (t * a + t * b) / w := by
      rw [Nat.le_div_iff_mul_le hw, Nat.add_mul]
      exact Nat.add_le_add (Nat.div_mul_le_self _ _) (Nat.div_mul_le_self _ _)
    have h2 : (t * a + t * b) / w ≤ t * w / w :=
      Nat.div_le_div_right (by rw [← Nat.mul_add]; exact Nat.mul_le_mul_left _ h)
    rw [Nat.mul_div_cancel _ hw] at h2
    omega

/-- Who fixes the art. 4 n.º 4 split for a tariff year. -/
inductive ParamSource where
  | government | erse
  deriving DecidableEq, Repr

/-- Source: Portaria 332/2012 [decreto] art. 4 n.os 6, 8 (vigor 2015-10-15). A despacho issued in year Y by the
deadline (month `m`, day `d`) governs the tariffs from 1 January of Y+1: 20 September for n.º 4 (n.º 6), 30 September
for α (n.º 8). -/
def timelyFor (despacho : Date) (m d tariffYear : Nat) : Bool :=
  despacho.y + 1 == tariffYear && decide (despacho ≤ ⟨despacho.y, m, d⟩)

/-- Source: Portaria 332/2012 [decreto] art. 4 n.os 4, 6, 7, 9 (vigor 2015-10-15). Source of the n.º 4 split for
tariff year Y: the government if a timely despacho (by 20 Sept) or an amendment by 30 Nov of Y-1 exists; otherwise
ERSE may set it. -/
def art4_4Source (despacho amendment : Option Date) (tariffYear : Nat) : ParamSource :=
  let ok := (despacho.map fun t => timelyFor t 9 20 tariffYear).getD false ||
    (amendment.map fun t => timelyFor t 11 30 tariffYear).getD false
  if ok then .government else .erse

/-- Source: Portaria 332/2012 [decreto] art. 4 n.os 8-9 (vigor 2015-10-15). Source of α for tariff year Y: a
despacho by 30 September of Y-1, otherwise ERSE. -/
def alphaSource (despacho : Option Date) (tariffYear : Nat) : ParamSource :=
  if (despacho.map fun t => timelyFor t 9 30 tariffYear).getD false then .government else .erse

/-- Source: Portaria 332/2012 [decreto] art. 5 n.os 5-6 (vigor 2015-10-15). K factors in force for tariff year Y:
the latest despacho is used if it was issued by 15 September of a year before Y; a despacho with new parameters
issued later in Y-1 only governs from Y+1. Returns whether a despacho of date `t` governs year `Y`. -/
def kDespachoGoverns (t : Date) (tariffYear : Nat) : Bool :=
  decide (t ≤ ⟨t.y, 9, 15⟩) && decide (t.y + 1 ≤ tariffYear) ||
    decide (t.y + 2 ≤ tariffYear)

/-- Source: Portaria 332/2012 [decreto] art. 5 n.º 7 (vigor 2015-10-15). CMEC charged to a final customer: the
level's CMEC amount pro rata the customer's contracted power over the level's total contracted power. -/
def cmecCustomerShare (levelAmount customerPower levelPower : Nat) : Nat :=
  proportionalShare levelAmount customerPower levelPower

/-- Source: Portaria 332/2012 [decreto] art. 5 n.º 8 (vigor 2015-10-15). Sustainability costs charged to a final
customer: pro rata the kWh delivered to the customer over the level's total kWh. -/
def sustainabilityCustomerShare (levelAmount customerKWh levelKWh : Nat) : Nat :=
  proportionalShare levelAmount customerKWh levelKWh

/-- Source: Portaria 332/2012 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Transitional split of tariff-convergence
costs from the 2013 tariffs (BTN aggregated): MAT 0 %, AT 5 %, MT 20 %, BTE 10 %, BTN 65 % (milli-percent). -/
def convergenceSplit : Level → Rate
  | .MAT => 0
  | .AT => 5000
  | .MT => 20000
  | .BTE => 10000
  | .BTNge => 65000
  | .BTNlt => 0  -- aggregated into BTN (art. 4 n.º 5)

/-- The transitional percentages add up to exactly 100 %. -/
theorem convergence_split_total :
    convergenceSplit .MAT + convergenceSplit .AT + convergenceSplit .MT + convergenceSplit .BTE +
      convergenceSplit (aggregateBTN .BTNlt) = 100000 := by decide

/-- Source: Portaria 332/2012 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The minister may change the annex I K factors
by despacho issued within 45 days of the Portaria's entry into force (a parameter). -/
def kChangeTimely (entryIntoForce despacho : Date) : Bool :=
  decide (entryIntoForce ≤ despacho) && decide (despacho ≤ entryIntoForce.addDays 45)

/-! ## Portaria 188/2014: SAAS -/

/-- Source: Portaria 188/2014 [corpo] art. 7 n.º 2 (vigor 2015-05-20). The SAAS assures at least 6 hours of
attendance a day (minutes). -/
def saasHoursOk (dailyAttendanceMinutes : Nat) : Bool := 6 * 60 ≤ dailyAttendanceMinutes

/-- Source: Portaria 188/2014 [corpo] art. 14-A n.os 1-2 (vigor 2021-03-18). The câmara communicates a new user or a
cessation to ISS, I. P. at least 5 working days ahead of the event, or, if that is not possible, at the latest on the
working day after it (indices on a working-day calendar). -/
def communicationTimely (eventWD communicationWD : Int) (advancePossible : Bool) : Bool :=
  decide (communicationWD + 5 ≤ eventWD) || (!advancePossible && decide (communicationWD ≤ eventWD + 1))

/-- The fallback lets the communication arrive after the event: up to 6 working days later than the regular rule. -/
theorem fallback_after_event (e : Int) :
    communicationTimely e (e + 1) false = true ∧ communicationTimely e (e + 1) true = false := by
  simp [communicationTimely]
  omega

/-- Source: Portaria 188/2014 [corpo] art. 18 (vigor 1900-01-01). Entry into force 30 days after publication
(published 2014-09-18 in DR 180/2014). -/
def saasEntryIntoForce : Date := (⟨2014, 9, 18⟩ : Date).addDays 30

example : saasEntryIntoForce = ⟨2014, 10, 18⟩ := by decide

/-! ## Portaria 59/2015: residential homes for persons with disabilities -/

/-- Situation of the establishment under art. 3 n.º 1. -/
inductive Situation where
  /-- a) new building or existing building to adapt. -/
  | newOrAdapted
  /-- b) licensing or cooperation agreement pending at entry into force. -/
  | pendingProcess
  /-- c) already licensed / provisionally authorised / with an agreement. -/
  | licensed
  deriving DecidableEq, Repr

/-- Source: Portaria 59/2015 [decreto] art. 7 n.º 1 (vigor 2022-02-04). Maximum capacity of a lar residencial: 30. -/
def maxCapacity : Nat := 30

/-- Source: Portaria 59/2015 [decreto] art. 7 n.º 1 (vigor 2022-02-04). Capacity within the cap. -/
def capacityOk (c : Nat) : Bool := c ≤ maxCapacity

/-- Source: Portaria 59/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Works enlarge capacity by more than 30 %. -/
def enlargementOver30 (oldCap newCap : Nat) : Bool := 30 * oldCap < (newCap - oldCap) * 100

/-- Source: Portaria 59/2015 [decreto] art. 3 n.os 2-3 (vigor 1900-01-01). Whether arts. 16 and 20 apply: always to
a) establishments; to b) and c) only for a lar residencial undergoing works that enlarge capacity by more than 30 %. -/
def arts16_20Apply (s : Situation) (isLarResidencial : Bool) (oldCap newCap : Nat) : Bool :=
  match s with
  | .newOrAdapted => true
  | .pendingProcess | .licensed => isLarResidencial && enlargementOver30 oldCap newCap

/-- Within the 30-resident cap, the n.º 3 exception can be triggered only from a capacity of at most 23. -/
theorem enlargement_exception_needs_small_home (s : Situation) (oldCap newCap : Nat)
    (hs : s ≠ .newOrAdapted) (hcap : capacityOk newCap = true) (h : arts16_20Apply s true oldCap newCap = true) :
    oldCap ≤ 23 := by
  cases s <;> simp_all [arts16_20Apply, enlargementOver30, capacityOk, maxCapacity] <;> omega

/-- Source: Portaria 59/2015 [decreto] art. 6 n.os 1-2 (vigor 2022-02-04). Admission to a lar residencial: a person
with disability aged 16 or more in one of the situations a)-d); exceptionally and temporarily a younger person in a
justified emergency when more adequate responses are exhausted. -/
def admissible (age : Nat) (disability groundAtoD justifiedEmergency alternativesExhausted : Bool) : Bool :=
  disability && (if 16 ≤ age then groundAtoD else justifiedEmergency && alternativesExhausted)

/-- Source: Portaria 59/2015 [decreto] art. 14 n.os 1-2, 4 (vigor 2024-12-11). Minimum staff besides the technical
director: direct-action helpers ≥ 1/3 and general-service workers ≥ 1/10 of residents, one sociocultural animator at
weekends, 24-hour coverage; volunteers do not count (only paid staff are passed in). -/
def staffingOk (occupancy ada aux weekendAnimators : Nat) (covers24h : Bool) : Bool :=
  covers24h && occupancy ≤ 3 * ada && occupancy ≤ 10 * aux && 1 ≤ weekendAnimators

/-- The 1/3 rule is the ceiling of a third of the occupancy. -/
theorem ada_rule_iff_ceiling (occ ada : Nat) : occ ≤ 3 * ada ↔ (occ + 2) / 3 ≤ ada := by omega

/-- At full capacity (30 residents) the minimum is 10 helpers and 3 general-service workers. -/
theorem full_capacity_staff :
    staffingOk maxCapacity 10 3 1 true = true ∧ staffingOk maxCapacity 9 3 1 true = false ∧
      staffingOk maxCapacity 10 2 1 true = false := by decide

/-- Source: Portaria 59/2015 [decreto] art. 22 (vigor 1900-01-01). Establishments under art. 3 n.º 1 c) must comply
within 18 months of the Portaria's entry into force (a parameter). -/
def adequacyDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 18

/-- Source: Portaria 59/2015 [decreto] art. 22 (vigor 1900-01-01). Whether the adequacy duty applies and is met. -/
def adequacyMet (s : Situation) (entryIntoForce compliedOn : Date) : Bool :=
  match s with
  | .licensed => decide (compliedOn ≤ adequacyDeadline entryIntoForce)
  | _ => true

/-! ## Portaria 77/2018 art. 2: CMD registration -/

/-- Identifier associated in the registration. -/
inductive Identifier where
  | civilId | nif | passport
  deriving DecidableEq, Repr

/-- Source: Portaria 77/2018 [decreto] art. 2 n.º 1 (vigor 2022-12-31). Valid registration: the civil ID number, or
for a foreigner without a Portuguese civil ID number the NIF or passport number, associated with exactly one mobile
number or one e-mail address, with a permanent PIN of four to eight digits. -/
def registrationValid (id : Identifier) (hasPortugueseCivilId : Bool) (contacts : Nat) (pin : List Char) : Bool :=
  (match id with
   | .civilId => hasPortugueseCivilId
   | .nif | .passport => !hasPortugueseCivilId) &&
  contacts == 1 && 4 ≤ pin.length && pin.length ≤ 8 && pin.all Char.isDigit

/-- Source: Portaria 77/2018 [decreto] art. 2 n.º 3 (vigor 2022-12-31). With the CMD a citizen aged 16 or more, not
under accompaniment measures requiring representation for the act, may also request the qualified certificate for
qualified electronic signature. -/
def mayRequestQualifiedCertificate (age : Nat) (accompanimentRequiresRepresentation : Bool) : Bool :=
  16 ≤ age && !accompanimentRequiresRepresentation

example : registrationValid .civilId true 1 "1234".toList = true := by decide
example : registrationValid .civilId true 1 "123".toList = false := by decide

end Law.Acts.Varios.P1886
