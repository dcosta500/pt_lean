import Law.Common

/-!
# Azores school social action, insurance, manuals and transport (DLR 18/2007/A, annex), batch 007

## Articles formalized
92 (per-capita income formula and 14 x RMMG floor), 94 (income brackets, normal and disability-bonus limits, forced
brackets I and V, age limits 19/20), 101 (exclusions from school insurance), 102 (school-insurance fee by bracket),
106 (25 % margin cap in school shops), 114 (maximum contribution for manuals and school material, 50 % increase),
115 (co-financing of prostheses and orthoses, spectacle-frame cap), 116 (accommodation allowance, Corvo table,
eligibility, deadlines, loss and suspension), 117 (application calendar: 31 May, 30 June, 10 working days; forced
bracket V), 118 (monthly report by the 15th), 123 (adoption of manuals; four-week adoption process),
130 (specialised school transport contracts: 5-10 years, 60 days to acquire vehicles, admissible bidders),
131 (local networks: 5-year obligation, cost cap, family share), 132 (free transport by distance, disability,
family share for non-compulsory pupils, exclusions).

## Modelling choices and readings
* Money in cents; percentages in milli-percent (`Rate`). The RMMG in force in the Region is a parameter `rmmg`.
  "x % da RMMG" amounts are kept exact as `rate * rmmg` in units of 10^-5 cent.
* Art. 92: RC = [R - (DC + CL)] / (12 x N) is never divided: the bracket test compares
  `(R - DC - CL) * 100000` with `p * rmmg * 12 * N` (RC <= p % of the RMMG).
* Art. 92 n.º 5, literal reading (`annualIncome`): when the taxable income on the tax note is below 14 x RMMG the
  *global* income R is replaced by 14 x RMMG (social benefits included). The alternative (`annualIncomeAlt`) floors
  only the tax-note part and adds benefits. `annualIncome_cliff` shows the literal reading jumps by the whole benefit
  amount when the taxable income crosses the floor; the two readings differ exactly when benefits are positive and the
  floor binds (`incomeReadings_differ`). Recorded as a note (two readings), not a finding.
* `floor_single_person_bracketV`: with the floor binding and no deductions or tax, a one-person household has
  RC = 14/12 of the RMMG and lands in bracket V under both the normal and the disability table. Policy design, noted.
* Art. 94 n.º 4: bracket V for false declarations (c), third attendance of a non-compulsory year (e) and age 19
  without extension (f) overrides the n.º 3 placement in bracket I; n.º 3 overrides (a) (the text says "sem prejuízo
  do disposto no número anterior"), (b) and (d). This ordering is a modelling choice.
* Art. 94 n.º 5: the extension of n.º 4 f) is effective only if granted and the pupil had not completed 20 years.
* Art. 101 n.º 1 d) "maior de 16 anos" read as "aged 16 or more" (age in completed years >= 16).
* Art. 114 n.os 3-4: the 50 % increase is applied to the table that applies to the pupil (n.º 3 literally to the
  n.º 2 table; n.º 4 extends it to pupils who may be in the 1st cycle).
* Art. 116: whether the percentage is the monthly instalment or the yearly total is not stated; both readings are
  given (`accommodationTotalMonthlyReading`, `accommodationTotalYearlyReading`).
* Art. 117 n.º 8 / art. 116 n.º 7 e): periods counted as given (working days / days elapsed), as `Nat` inputs.
* Judgments ("motivo justificado", "clara vantagem", "necessidades transitórias devidamente comprovadas",
  authorisations) are `Bool` inputs.

## Findings
* `bracket_gap_normal`, `bracket_gap_bonus`: depends on the reading. Art. 94 n.os 1-2 give brackets
  as whole percentages («até 25 %», «de 26 % a 35 %», ...) while RC from the art. 92 n.º 2 formula
  is a quotient. The act gives no rounding rule.
  - RC is not rounded: an RC strictly between 25 % and 26 % of the RMMG (e.g. 255 EUR with an RMMG
    of 1000 EUR) falls in no bracket.
  - The brackets count whole percentages, so RC is first rounded to one: every RC has a bracket
    (`whole_percent_always_classified` shows it for 0 % to 120 %). No defect.
* `crossref_94_4b_literal_vs_intended`: art. 94 n.º 4 b) sends to bracket V the pupil who, "na ausência de nota de
  liquidação fiscal, não seja apresentada a declaração prevista no número anterior"; n.º 3 has a
  "declaração comprovativa" of the social security services, for institutionalised / RSI pupils.
  Depends on the reading, and the act does not say which holds. If alínea b) covers every pupil, a
  household without a tax note goes to bracket V even with the "certidão" that art. 92 n.º 4
  requires in that case. The defect disappears if alínea b) covers only the pupils who invoke n.º 3
  (the others follow art. 92 n.º 4), or if "número anterior" is a slip for art. 92 n.º 4.

## Notes (not findings)
* Art. 132 n.º 6 excepts "os casos previstos no artigo 10.º"; the DB marks art. 10 (secondary/professional options
  absent from the local school) as revoked, so the exception is now empty. Whether the rule moved elsewhere was not
  checked; kept as an input `art10Case`.
* Art. 132 n.º 4 states no distance condition for non-compulsory pupils, while n.os 1-2 condition free transport of
  compulsory pupils on distance; literally a non-compulsory bracket I pupil living 500 m away travels free and a
  compulsory 2nd-cycle pupil 2.5 km away has no entitlement (`noncompulsory_short_distance_free`). Plausibly the
  distance rule is implied for all; noted.
* Art. 114 n.º 5 points to "n.º 4 do artigo anterior" (art. 113 n.º 4, material for pupils with disability);
  harmless. Art. 115 n.º 4 says "Região Autónoma dos Açores" where the rest says "Região"; same RMMG.

## Left out
Art. 92 n.os 1, 3 (composition of the household: judgment), art. 117 n.os 2, 5-7, 9 and art. 118
n.º 1 (procedure / competence), art. 123 n.os 1, 4-6, 8 (competence), art. 130 n.º 2 and art. 131
n.º 4 b) (referrals to DLR 23/2006/A, kept as a Bool), art. 115 n.º 3 (ownership of equipment).
-/

namespace Law.Acts.DLR_18_2007_A.P007

open Law

/-! ## Brackets and the per-capita income (art. 92, 94) -/

inductive Escalao | I | II | III | IV | V
  deriving DecidableEq, Repr

/-- Source: DLR 18/2007/A [anexo] art. 92 n.º 5 (vigor 1900-01-01). Literal reading: if the taxable income on the
tax note is below 14 x RMMG, the global annual income R is 14 x RMMG; otherwise R = taxable + other social benefits
(n.º 2 b)). -/
def annualIncome (rmmg taxable benefits : Cents) : Cents :=
  if taxable < 14 * rmmg then 14 * rmmg else taxable + benefits

/-- Alternative reading of art. 92 n.º 5: only the tax-note part is floored; benefits are added on top. -/
def annualIncomeAlt (rmmg taxable benefits : Cents) : Cents :=
  (if taxable < 14 * rmmg then 14 * rmmg else taxable) + benefits

/-- Source: DLR 18/2007/A [anexo] art. 92 n.º 2 (vigor 1900-01-01). Numerator of RC = [R-(DC+CL)]/(12 x N). -/
def rcNum (R DC CL : Cents) : Int := R - (DC + CL)

/-- Source: DLR 18/2007/A [anexo] art. 92 n.º 2 (vigor 1900-01-01). Denominator of RC: 12 x N (household size N). -/
def rcDen (N : Nat) : Int := 12 * (N : Int)

/-- RC <= p % of the RMMG, by cross-multiplication (p in milli-percent; RC = num/den, den > 0). -/
def rcLE (num den rmmg : Int) (p : Rate) : Prop := num * 100000 ≤ p * rmmg * den

instance (num den rmmg : Int) (p : Rate) : Decidable (rcLE num den rmmg p) := by
  unfold rcLE; infer_instance

/-- Bracket bounds (upper limit of I; lower/upper of II, III, IV; V is "more than" the upper limit of IV). -/
structure Bounds where
  iHi : Rate
  iiLo : Rate
  iiHi : Rate
  iiiLo : Rate
  iiiHi : Rate
  ivLo : Rate
  ivHi : Rate

/-- Source: DLR 18/2007/A [anexo] art. 94 n.º 1 (vigor 1900-01-01). Normal limits: I <= 25 %, II 26-35 %,
III 36-45 %, IV 46-60 %, V > 60 % of the RMMG. -/
def normalBounds : Bounds := ⟨25000, 26000, 35000, 36000, 45000, 46000, 60000⟩

/-- Source: DLR 18/2007/A [anexo] art. 94 n.º 2 (vigor 1900-01-01). Disability bonus limits: I <= 30 %, II 31-40 %,
III 41-50 %, IV 51-100 %, V > 100 % of the RMMG. -/
def bonusBounds : Bounds := ⟨30000, 31000, 40000, 41000, 50000, 51000, 100000⟩

/-- Source: DLR 18/2007/A [anexo] art. 94 n.os 1-2 (vigor 1900-01-01). Bracket of RC = num/den, or `none` when RC
falls between two literal bracket limits. -/
def classify (b : Bounds) (num den rmmg : Int) : Option Escalao :=
  if rcLE num den rmmg b.iHi then some .I
  else if ¬ rcLE num den rmmg b.ivHi then some .V
  else if rcLE num den rmmg b.iiHi then
    (if ¬ rcLE num den rmmg b.iiLo ∨ num * 100000 = b.iiLo * rmmg * den then some .II else none)
  else if rcLE num den rmmg b.iiiHi then
    (if ¬ rcLE num den rmmg b.iiiLo ∨ num * 100000 = b.iiiLo * rmmg * den then some .III else none)
  else
    (if ¬ rcLE num den rmmg b.ivLo ∨ num * 100000 = b.ivLo * rmmg * den then some .IV else none)

/-- Pupil facts relevant to the bracket (art. 94 n.os 3-5, art. 117 n.º 3). -/
structure PupilFacts where
  disabilityBonus : Bool        -- n.º 2: incapacity with significant extra costs
  institutionalOrRSI : Bool     -- n.º 3
  ssDeclaration : Bool          -- n.º 3 declaration by social security
  applied : Bool                -- n.º 4 a)
  hasTaxNote : Bool             -- n.º 4 b), art. 92 n.º 4
  absenceCertificate : Bool     -- art. 92 n.º 4 certificate
  fraud : Bool                  -- n.º 4 c)
  incomeIndeterminable : Bool   -- n.º 4 d), imputable to the pupil
  compulsory : Bool             -- subject to compulsory schooling
  attendance : Nat              -- times attending the current year (n.º 4 e))
  ageAtStart : Nat              -- completed years at start of the school year (n.º 4 f))
  extensionGranted : Bool       -- n.º 4 f) extension granted by the regional director

/-- Source: DLR 18/2007/A [anexo] art. 94 n.º 5 (vigor 1900-01-01). The extension is effective only if granted and the
pupil had not completed 20 years at the start of the school year. -/
def extensionEffective (p : PupilFacts) : Bool := p.extensionGranted && p.ageAtStart < 20

/-- Source: DLR 18/2007/A [anexo] art. 94 n.º 4 b) (vigor 1900-01-01). Literal: no tax note and no n.º 3 declaration. -/
def noIncomeProofLiteral (p : PupilFacts) : Bool := !p.hasTaxNote && !p.ssDeclaration

/-- Intended reading of art. 94 n.º 4 b): no tax note and no art. 92 n.º 4 certificate. -/
def noIncomeProofIntended (p : PupilFacts) : Bool := !p.hasTaxNote && !p.absenceCertificate

/-- Source: DLR 18/2007/A [anexo] art. 94 n.os 3-5 (vigor 1900-01-01). Final bracket: forced V (c, e, f), forced I
(n.º 3), forced V (a, b, d), else the income bracket. `literal` selects the reading of n.º 4 b). -/
def finalBracket (literal : Bool) (p : PupilFacts) (num den rmmg : Int) : Option Escalao :=
  let b := if p.disabilityBonus then bonusBounds else normalBounds
  let noProof := if literal then noIncomeProofLiteral p else noIncomeProofIntended p
  if p.fraud || (!p.compulsory && p.attendance ≥ 3) || (p.ageAtStart ≥ 19 && !extensionEffective p) then some .V
  else if p.institutionalOrRSI && p.ssDeclaration then some .I
  else if !p.applied || noProof || p.incomeIndeterminable then some .V
  else classify b num den rmmg

/-- Source: DLR 18/2007/A [anexo] art. 117 n.º 3 (vigor 1900-01-01). Not filling in the form, or filling it with false
declarations or fraudulent means, places the pupil immediately in bracket V. -/
def art117ForcedV (filled fraudulent : Bool) : Bool := !filled || fraudulent

/-! ### Theorems on brackets -/

/-- Finding that depends on the reading: if RC is not rounded, an RC of 255 EUR with an RMMG of 1000
EUR (25,5 %; R = 30 600 EUR, N = 10) is in no normal bracket. If RC is first rounded to a whole
percentage, there is no gap (`whole_percent_always_classified`). -/
theorem bracket_gap_normal :
    classify normalBounds (rcNum (annualIncome 100000 3060000 0) 0 0) (rcDen 10) 100000 = none := by
  decide +kernel

/-- Finding that depends on the reading: if RC is not rounded, an RC of 30,5 % of the RMMG is in no
disability-bonus bracket. If it is first rounded to a whole percentage, there is no gap. -/
theorem bracket_gap_bonus : classify bonusBounds 366000 12 100000 = none := by
  decide +kernel

/-- Brackets are exhaustive when RC is a whole percentage multiple: here every integer percentage 0..120 of a 1000 EUR
RMMG (N = 1) receives a bracket under both tables. -/
theorem whole_percent_always_classified :
    ∀ k : Fin 121, (classify normalBounds (12 * 1000 * k.val) 12 100000).isSome ∧
      (classify bonusBounds (12 * 1000 * k.val) 12 100000).isSome := by
  decide +kernel

/-- Note: with the art. 92 n.º 5 floor binding and no deductions/tax, a one-person household is in bracket V under
both tables (RC = 14/12 RMMG). -/
theorem floor_single_person_bracketV (rmmg taxable benefits : Cents) (h : 0 < rmmg)
    (hlow : taxable < 14 * rmmg) :
    classify normalBounds (rcNum (annualIncome rmmg taxable benefits) 0 0) (rcDen 1) rmmg = some .V ∧
    classify bonusBounds (rcNum (annualIncome rmmg taxable benefits) 0 0) (rcDen 1) rmmg = some .V := by
  simp only [annualIncome, hlow, if_true, rcNum, rcDen, classify, rcLE, normalBounds, bonusBounds]
  unfold Cents at *
  constructor
  · rw [if_neg (by omega), if_pos (by omega)]
  · rw [if_neg (by omega), if_pos (by omega)]

/-- Note: the literal floor of art. 92 n.º 5 is a cliff. A household with taxable income just below 14 x RMMG and
benefits B is assessed at 14 x RMMG; one more cent of taxable income adds the whole B. -/
theorem annualIncome_cliff (rmmg B : Cents) :
    annualIncome rmmg (14 * rmmg) B - annualIncome rmmg (14 * rmmg - 1) B = B := by
  unfold annualIncome Cents at *
  rw [if_neg (by omega), if_pos (by omega)]
  omega

/-- The two readings of art. 92 n.º 5 differ exactly when the floor binds and benefits are non-zero. -/
theorem incomeReadings_differ (rmmg taxable B : Cents) :
    annualIncome rmmg taxable B ≠ annualIncomeAlt rmmg taxable B ↔ (taxable < 14 * rmmg ∧ B ≠ 0) := by
  unfold annualIncome annualIncomeAlt Cents at *
  by_cases h : taxable < 14 * rmmg
  · rw [if_pos h, if_pos h]; constructor <;> intro h' <;> omega
  · rw [if_neg h, if_neg h]; constructor <;> intro h' <;> omega

/-- Art. 94 n.º 5: a pupil aged 20 or more at the start of the year is in bracket V whatever was granted. -/
theorem age20_forcedV (literal : Bool) (p : PupilFacts) (num den rmmg : Int) (h : p.ageAtStart ≥ 20) :
    finalBracket literal p num den rmmg = some .V := by
  have h19 : p.ageAtStart ≥ 19 := by omega
  have hn : ¬ p.ageAtStart < 20 := by omega
  simp [finalBracket, extensionEffective, h19, hn]

/-- Example pupil: compulsory, applied, no tax note, presents the art. 92 n.º 4 certificate, not RSI. -/
def noTaxNotePupil : PupilFacts :=
  { disabilityBonus := false, institutionalOrRSI := false, ssDeclaration := false,
    applied := true, hasTaxNote := false, absenceCertificate := true, fraud := false,
    incomeIndeterminable := false, compulsory := true, attendance := 1, ageAtStart := 10,
    extensionGranted := false }

/-- Finding that depends on the reading of art. 94 n.º 4 b). For a household without a tax note that
presents the art. 92 n.º 4 certificate (and is not RSI/institutionalised): if alínea b) covers every
pupil, bracket V; if it asks for that certificate, or covers only the pupils of n.º 3, the bracket
of its income (here I). -/
theorem crossref_94_4b_literal_vs_intended :
    finalBracket true noTaxNotePupil 0 12 100000 = some .V ∧
    finalBracket false noTaxNotePupil 0 12 100000 = some .I := by
  decide +kernel

/-! ## School insurance (art. 101, 102) -/

/-- Accident facts for the exclusions of art. 101. -/
structure Accident where
  inSchoolTransport : Bool
  homeSchoolRouteMotorVehicle : Bool
  hoursToReport : Nat
  intentOrFault : Bool          -- aggression or act with dolo / mera culpa
  authorAge : Nat               -- completed years of the author at the date
  abroad : Bool
  travelAssistanceContract : Bool   -- valid for the period and place

/-- Source: DLR 18/2007/A [anexo] art. 101 n.os 1-2 (vigor 1900-01-01). The accident is covered unless excluded:
school transport (a), home-school route by motor vehicle (b), not reported within 24 h (c), intent/fault by an author
aged 16 or more (d); abroad only with a travel-assistance contract (n.º 2). -/
def insuranceCovers (a : Accident) : Bool :=
  !a.inSchoolTransport && !a.homeSchoolRouteMotorVehicle && a.hoursToReport ≤ 24 &&
  !(a.intentOrFault && a.authorAge ≥ 16) && (!a.abroad || a.travelAssistanceContract)

/-- Insurance category of the pupil (art. 102). -/
inductive InsCategory
  | preschoolOrCompulsory      -- n.º 1
  | nonCompulsory              -- n.º 2
  | leisureRecurrentExtra      -- n.º 3
  | professionalArtisticNonCompulsory  -- n.º 4
  deriving DecidableEq, Repr

/-- Source: DLR 18/2007/A [anexo] art. 102 n.º 2 (vigor 1900-01-01). Fee as % of the RMMG: 0,50 / 0,75 / 1 / 1,50 /
2,50 %. -/
def insuranceRate : Escalao → Rate
  | .I => 500 | .II => 750 | .III => 1000 | .IV => 1500 | .V => 2500

/-- Source: DLR 18/2007/A [anexo] art. 102 n.os 1-4 (vigor 1900-01-01). Fee paid at enrolment (10^-5 cent): free for
pre-school / compulsory, bracket fee for other pupils, bracket V fee for leisure, recurrent, extra-school, and
non-compulsory professional or artistic pupils. -/
def insuranceFee (rmmg : Cents) (c : InsCategory) (e : Escalao) : Int :=
  match c with
  | .preschoolOrCompulsory => 0
  | .nonCompulsory => scaled rmmg (insuranceRate e)
  | .leisureRecurrentExtra => scaled rmmg (insuranceRate .V)
  | .professionalArtisticNonCompulsory => scaled rmmg (insuranceRate .V)

/-- Source: DLR 18/2007/A [anexo] art. 102 n.º 6 (vigor 1900-01-01). Indemnity processes above twice the RMMG are
handled by the regional directorate for education. -/
def indemnityByDirectorate (rmmg indemnity : Cents) : Bool := decide (indemnity > 2 * rmmg)

/-- No insurance fee exceeds 2,5 % of the RMMG. -/
theorem insuranceFee_le (rmmg : Cents) (h : 0 ≤ rmmg) (c : InsCategory) (e : Escalao) :
    insuranceFee rmmg c e ≤ rmmg * 2500 := by
  unfold Cents at *
  cases c <;> cases e <;> simp [insuranceFee, scaled, insuranceRate] <;> omega

/-! ## School shops (art. 106) -/

/-- Source: DLR 18/2007/A [anexo] art. 106 n.º 1 (vigor 2023-02-18). The margin for breakage and replacement may not
exceed 25 % of cost: price <= 125 % of cost. -/
def shopPriceLawful (cost price : Cents) : Bool := decide (price * 100 ≤ cost * 125)

/-! ## Manuals and school material (art. 114) -/

/-- Source: DLR 18/2007/A [anexo] art. 114 n.º 1 (vigor 1900-01-01). 1st cycle maximum: 15 / 15 / 5 / 5 / 0 % RMMG. -/
def manualsRate1st : Escalao → Rate
  | .I => 15000 | .II => 15000 | .III => 5000 | .IV => 5000 | .V => 0

/-- Source: DLR 18/2007/A [anexo] art. 114 n.º 2 (vigor 1900-01-01). 2nd/3rd cycles and secondary maximum:
40 / 35 / 30 / 20 / 0 % RMMG. -/
def manualsRateUpper : Escalao → Rate
  | .I => 40000 | .II => 35000 | .III => 30000 | .IV => 20000 | .V => 0

/-- Source: DLR 18/2007/A [anexo] art. 114 n.os 3-4 (vigor 1900-01-01). 50 % increase: secondary arts/music in
articulated regime with costly materials the school cannot provide (n.º 3), recovery programmes or programmes needing
the material of DLR 15/2006/A art. 38 (n.º 4). -/
def manualsIncrease (secondaryArtsArticulatedCostly recoveryOrSpecialProgramme : Bool) : Bool :=
  secondaryArtsArticulatedCostly || recoveryOrSpecialProgramme

/-- Source: DLR 18/2007/A [anexo] art. 114 n.os 1-4 (vigor 1900-01-01). Maximum contribution in milli-percent x RMMG,
times 2 to keep the 50 % increase exact (result / 2 = 10^-5 cent units). -/
def manualsMaxTimes2 (rmmg : Cents) (firstCycle increase : Bool) (e : Escalao) : Int :=
  let r := if firstCycle then manualsRate1st e else manualsRateUpper e
  if increase then rmmg * r * 3 else rmmg * r * 2

/-- Bracket V never receives anything, with or without the increase. -/
theorem manuals_bracketV_zero (rmmg : Cents) (f i : Bool) : manualsMaxTimes2 rmmg f i .V = 0 := by
  cases f <;> cases i <;> simp [manualsMaxTimes2, manualsRate1st, manualsRateUpper]

/-! ## Prostheses and orthoses (art. 115) -/

/-- Source: DLR 18/2007/A [anexo] art. 115 n.º 1 (vigor 1900-01-01). Co-financing of the remaining cost: 75 / 50 / 25 /
10 / 5 %. -/
def prosthesisRate : Escalao → Rate
  | .I => 75000 | .II => 50000 | .III => 25000 | .IV => 10000 | .V => 5000

/-- Source: DLR 18/2007/A [anexo] art. 115 n.os 1, 2, 4 (vigor 1900-01-01). Co-financing (10^-5 cent) of the cost left
after the health system: only SRS-reimbursable devices or specific IT material (n.º 2); spectacle frames capped at
15 % of the RMMG (n.º 4). -/
def prosthesisAid (rmmg remaining : Cents) (srsReimbursable specificIT frames : Bool) (e : Escalao) : Int :=
  if !(srsReimbursable || specificIT) then 0
  else
    let base := remaining * prosthesisRate e
    if frames then min base (rmmg * 15000) else base

/-! ## Accommodation (art. 116) -/

/-- Source: DLR 18/2007/A [anexo] art. 116 n.º 2 (vigor 1900-01-01). General table: 50 / 40 / 30 / 25 / 10 % RMMG. -/
def accommodationRate : Escalao → Rate
  | .I => 50000 | .II => 40000 | .III => 30000 | .IV => 25000 | .V => 10000

/-- Source: DLR 18/2007/A [anexo] art. 116 n.º 3 (vigor 1900-01-01). Permanent residents of Corvo:
150 / 120 / 100 / 80 / 50 % RMMG. -/
def accommodationRateCorvo : Escalao → Rate
  | .I => 150000 | .II => 120000 | .III => 100000 | .IV => 80000 | .V => 50000

/-- Accommodation facts (art. 116). -/
structure AccFacts where
  localSchoolsLackOption : Bool
  alternativeWithinTwoHours : Bool   -- public land transport, at most 2 h each way
  appliedDay : Date                  -- date the application was delivered
  year : Nat                         -- year of the application
  passedLastYear : Bool
  justifiedReasonAccepted : Bool     -- by the regional director
  irregularAttendance : Bool
  suspensionDays : Nat
  failedForAbsences : Bool
  falseDeclarations : Bool
  incomeChangeUndeclaredDays : Option Nat  -- days elapsed without declaring an income change, if any

/-- Source: DLR 18/2007/A [anexo] art. 116 n.os 1, 4, 6 (vigor 1900-01-01). Eligibility: no local option and no
alternative school within 2 h by public land transport; application by 15 July; loss for not passing last year without
an accepted justification. -/
def accommodationEligible (a : AccFacts) : Bool :=
  a.localSchoolsLackOption && !a.alternativeWithinTwoHours &&
  decide (a.appliedDay ≤ (⟨a.year, 7, 15⟩ : Date)) &&
  (a.passedLastYear || a.justifiedReasonAccepted)

/-- Source: DLR 18/2007/A [anexo] art. 116 n.º 7 (vigor 1900-01-01). Payment stops during the year: irregular
attendance, suspension of 8 days or more, failure for absences, false declarations, income change not declared within
15 days. -/
def accommodationStops (a : AccFacts) : Bool :=
  a.irregularAttendance || a.suspensionDays ≥ 8 || a.failedForAbsences || a.falseDeclarations ||
  (match a.incomeChangeUndeclaredDays with | some d => d > 15 | none => false)

/-- Source: DLR 18/2007/A [anexo] art. 116 n.os 1-3 (vigor 1900-01-01). Reading 1: the percentage is each of the ten
monthly instalments; yearly total (10^-5 cent). -/
def accommodationTotalMonthlyReading (rmmg : Cents) (corvo : Bool) (e : Escalao) : Int :=
  10 * scaled rmmg (if corvo then accommodationRateCorvo e else accommodationRate e)

/-- Source: DLR 18/2007/A [anexo] art. 116 n.os 1-3 (vigor 1900-01-01). Reading 2: the percentage is the yearly total,
paid in ten monthly instalments. -/
def accommodationTotalYearlyReading (rmmg : Cents) (corvo : Bool) (e : Escalao) : Int :=
  scaled rmmg (if corvo then accommodationRateCorvo e else accommodationRate e)

/-- Corvo residents receive at least twice the general amount in every bracket (3x in I-III and 3,2x in IV, 5x in V). -/
theorem corvo_at_least_double (e : Escalao) : accommodationRateCorvo e ≥ 2 * accommodationRate e := by
  cases e <;> decide

/-! ## Application calendar (art. 117, 118) -/

/-- Source: DLR 18/2007/A [anexo] art. 117 n.os 1, 4 (vigor 1900-01-01). Application form by 31 May; triage complete
by 30 June of the same year. -/
def applicationDeadline (y : Nat) : Date := ⟨y, 5, 31⟩
def triageDeadline (y : Nat) : Date := ⟨y, 6, 30⟩

/-- Source: DLR 18/2007/A [anexo] art. 117 n.º 8 (vigor 1900-01-01). Complaint against the bracket within 10 working
days of the communication. -/
def complaintTimely (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 10

/-- Source: DLR 18/2007/A [anexo] art. 117 n.º 7 (vigor 1900-01-01). Pupils of brackets I and II are listed to the
Instituto de Acção Social for later verification. -/
def sentToIAS (e : Escalao) : Bool := e == .I || e == .II

/-- Source: DLR 18/2007/A [anexo] art. 118 n.º 2 (vigor 1900-01-01). Amounts for month m of year y are reported to the
regional directorate by the 15th of the following month. -/
def monthlyReportDeadline (y m : Nat) : Date :=
  if m = 12 then ⟨y + 1, 1, 15⟩ else ⟨y, m + 1, 15⟩

/-! ## Adoption of manuals (art. 123) -/

/-- Source: DLR 18/2007/A [anexo] art. 123 n.os 2-3 (vigor 1900-01-01). A manual may be adopted only if certified, or
if no certified manual exists for that year and subject; an auxiliary book only with a clear advantage that the
school's other resources cannot supply. -/
def manualAdoptable (certified certifiedExists : Bool) : Bool := certified || !certifiedExists
def auxiliaryAdoptable (clearAdvantage substitutable : Bool) : Bool := clearAdvantage && !substitutable

/-- Source: DLR 18/2007/A [anexo] art. 123 n.º 7 (vigor 1900-01-01). The adoption process lasts four weeks from the
first day of the 2nd week of the 3rd term; returns the last day (start + 27 days). -/
def adoptionEnd (secondWeekStart : Date) : Date := secondWeekStart.addDays 27

/-! ## Transport contracts and local networks (art. 130, 131) -/

/-- Source: DLR 18/2007/A [anexo] art. 130 n.os 1, 3-4 (vigor 1900-01-01). Specialised transport may be procured only
if the public network cannot be adapted and the directorate authorised it; the contract term is 5 to 10 years unless
the need is proven transitory. -/
def specialisedContractLawful (networkInadequate authorised transitory : Bool) (years : Nat) : Bool :=
  networkInadequate && authorised && (transitory || (5 ≤ years && years ≤ 10))

/-- Bidder kind (art. 130 n.º 5). -/
inductive Bidder | concessionaire | transportCompanyWithMeans | transportCompanyWithoutMeans
  | qualifiedProfessionalWithMeans | other
  deriving DecidableEq, Repr

/-- Source: DLR 18/2007/A [anexo] art. 130 n.º 5 (vigor 1900-01-01). Admissible bidders for private school routes. -/
def bidderAdmissible : Bidder → Bool
  | .concessionaire => true
  | .transportCompanyWithMeans => true
  | .qualifiedProfessionalWithMeans => true
  | _ => false

/-- Source: DLR 18/2007/A [anexo] art. 130 n.º 6 (vigor 1900-01-01). A bidder without the vehicles must acquire them
within 60 days after the award. -/
def vehicleDeadline (award : Date) : Date := award.addDays 60

/-- Source: DLR 18/2007/A [anexo] art. 131 n.º 4 (vigor 1900-01-01). Regional financing of vehicles for a local
network: transport obligation of at least five years, compliance with DLR 23/2006/A, and cost to the school unit not
above the public-network tariff cost. -/
def localNetworkFinancingLawful (obligationYears : Nat) (compliesDLR23_2006 : Bool) (unitCost tariffCost : Cents) :
    Bool :=
  obligationYears ≥ 5 && compliesDLR23_2006 && decide (unitCost ≤ tariffCost)

/-! ## Family share in school transport (art. 131 n.º 3, art. 132) -/

/-- Transport facts (art. 132). -/
structure TransportFacts where
  preschoolOrFirstCycle : Bool
  preschool : Bool
  compulsory : Bool
  distanceM : Nat                  -- metres from home to the school
  closureOrDanger : Bool           -- n.º 2: school closure or danger/hardship/slope
  disabilityPct : Nat              -- certified incapacity, %
  freeChoiceOtherSchool : Bool     -- n.º 6
  art10Case : Bool                 -- n.º 6 exception
  recurrentOrArtisticElsewhere : Bool  -- n.º 7

/-- Outcome of art. 132. -/
inductive TransportOutcome | free | pays (amount : Int) | notEntitled
  deriving DecidableEq, Repr

/-- Source: DLR 18/2007/A [anexo] art. 132 n.º 4 (vigor 1900-01-01). Monthly family share for non-compulsory pupils:
free / free / 1 / 2 / 6 % RMMG. -/
def transportRate : Escalao → Rate
  | .I => 0 | .II => 0 | .III => 1000 | .IV => 2000 | .V => 6000

/-- Source: DLR 18/2007/A [anexo] art. 132 n.os 1-2 (vigor 1900-01-01). Distance threshold in metres: 3 km; 2 km for
pre-school and 1st cycle; 1 km for these after a closure or in dangerous / hard situations. -/
def distanceThreshold (t : TransportFacts) : Nat :=
  if t.preschoolOrFirstCycle then (if t.closureOrDanger then 1000 else 2000) else 3000

/-- Source: DLR 18/2007/A [anexo] art. 132 n.os 1-7 (vigor 1900-01-01). Exclusions first (n.os 6-7), free transport
for disability >= 60 % (n.º 3) and for pre-school / compulsory pupils beyond the threshold (n.os 1-2), family share
min(cost, rate x RMMG) for non-compulsory pupils (n.os 4-5), in 10^-5 cent. -/
def transport (rmmg monthlyCost : Cents) (t : TransportFacts) (e : Escalao) : TransportOutcome :=
  if (t.freeChoiceOtherSchool && !t.art10Case) || t.recurrentOrArtisticElsewhere then .notEntitled
  else if t.disabilityPct ≥ 60 then .free
  else if t.preschool || t.compulsory then
    (if t.distanceM > distanceThreshold t then .free else .notEntitled)
  else
    let share := min (monthlyCost * 100000) (scaled rmmg (transportRate e))
    if share ≤ 0 then .free else .pays share

/-- Source: DLR 18/2007/A [anexo] art. 131 n.º 3 (vigor 1900-01-01). In a local network the operator may take over all or
part of the family share: what the family pays is between 0 and the art. 132 share. -/
def localNetworkFamilyShareLawful (art132Share familyPays : Int) : Bool :=
  decide (0 ≤ familyPays ∧ familyPays ≤ art132Share)

/-- Free transport for compulsory pupils is monotone in distance. -/
theorem transport_monotone_distance (rmmg c : Cents) (t : TransportFacts) (e : Escalao) (d : Nat)
    (h : t.compulsory = true) (hfree : transport rmmg c t e = .free) (hd : t.distanceM ≤ d) :
    transport rmmg c { t with distanceM := d } e = .free := by
  unfold transport distanceThreshold at *
  simp only [h, Bool.or_true, if_true] at *
  split <;> simp_all
  split <;> simp_all
  split at hfree <;> simp_all
  all_goals (intro h1; have := hfree h1; omega)

/-- Example: non-compulsory secondary pupil living 500 m from school, no exclusion, no disability. -/
def shortDistancePupil : TransportFacts :=
  { preschoolOrFirstCycle := false, preschool := false, compulsory := false,
    distanceM := 500, closureOrDanger := false, disabilityPct := 0, freeChoiceOtherSchool := false,
    art10Case := false, recurrentOrArtisticElsewhere := false }

/-- Note: literally, a non-compulsory bracket I pupil 500 m away travels free while a compulsory 2nd-cycle pupil
2,5 km away has no entitlement under art. 132. -/
theorem noncompulsory_short_distance_free :
    transport 100000 5000 shortDistancePupil .I = .free ∧
    transport 100000 5000 { shortDistancePupil with compulsory := true, distanceM := 2500 } .I = .notEntitled := by
  decide +kernel

/-- Art. 132 n.º 5: the family never pays more than the transport cost. -/
theorem transport_share_le_cost (rmmg c : Cents) (t : TransportFacts) (e : Escalao) (a : Int)
    (h : transport rmmg c t e = .pays a) : a ≤ c * 100000 := by
  unfold transport at h
  split at h; · cases h
  split at h; · cases h
  split at h
  · split at h <;> cases h
  · simp only at h
    split at h
    · cases h
    · cases h; exact Int.min_le_left _ _

end Law.Acts.DLR_18_2007_A.P007
