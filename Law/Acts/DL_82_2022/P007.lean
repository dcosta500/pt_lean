import Law.Common

/-!
# DL 82/2022 (accessibility requirements for products and services), batch 007

## Articles formalized (all in the decree body, ctx `decreto`)
Art. 7 n.º 2 c), e), f) (retention period, identification placement), art. 8 n.ºs 1 to 3 (lawful mandate),
art. 9 n.ºs 1 to 3 (importer's pre-placement checks), art. 12 (five-year identification window), art. 14 n.ºs 1 to 9
(fundamental-alteration / disproportionate-burden exception), art. 22 n.º 4 (provisional measure deemed justified),
art. 29 n.ºs 1 to 4 and 6 (offence catalogue, gravity, coima frames, negligence), art. 32 (split of coima proceeds),
art. 36 n.º 2 e) (annual report deadline), art. 37 (90-day deadline for the portarias), art. 38 (transitional rules).

## Modelling choices and readings
* Periods in years are counted by `addYears` (same day and month; 29 February is not normalised). Periods in months
  by `addMonths` (same day). "Durante cinco anos após X" is read as: the duty holds on dates `< X + 5 years`.
* Art. 12 "pelo menos, cinco anos" is a floor: the duty covers at least supplies on or after `request − 5 years`.
* Art. 14 n.º 1: the text says the requirements apply "apenas na medida em que o seu cumprimento: a) Não implique
  ...; ou b) Não resulte ...". Read literally, "ou" would keep the requirements whenever either negation holds, so the
  exception would need both grounds. N.º 2 ("implica uma alteração fundamental ... ou se determinam encargos
  desproporcionados") and n.ºs 6 and 7 (which let an operator invoke "a alínea b) do n.º 1" alone) show that either
  ground suffices. We encode that reading (`requirementsApply`); `art14_literal_or_differs` shows the two readings
  differ exactly when one ground holds without the other. This is a drafting slip resolved by context, not a finding.
* Art. 14 n.º 7: external accessibility funding bars only ground b) (burden); ground a) stays available.
* Art. 29 n.º 2: the muito grave ceiling is the RGCO ceiling of DL 433/82 art. 17 n.ºs 1, 2 (read from the DB).
  N.º 6 halves both limits for attempt and negligence; halving is done with integer division on cents, so the
  negligent muito grave ceiling for a pessoa coletiva is 22 445,90 € (exact half 22 445,905 €), one cent below the
  RGCO's own negligent ceiling of 22 445,91 € (art. 17 n.º 3). Harmless rounding, noted only.
* Art. 29 n.º 3 + n.º 4: every offence of n.º 1 is grave unless listed in n.º 4 (muito grave).
* Art. 32 shares are milli-percent; proceeds are split exactly (units of 10⁻⁵ cent, `Law.scaled`).
* Art. 37: "no prazo de 90 dias após a publicação" counts 90 calendar days from publication (2022-12-06, DRE header).
* Art. 38: "data de produção de efeitos" is 2025-06-28 (art. 39 n.º 1) and "entrada em vigor" is the day after
  publication (art. 40), i.e. 2022-12-07. Both read from the DB and defined locally with their own source lines.

## Findings
* `art29_e_cites_missing_alineas`, `art29_f_cross_refs_shifted` (art. 29 n.º 1 e) x), xi) and f) ii) to v)).
  Art. 29 n.º 1 e) x) and xi) punish distributors "em violação do disposto na alínea i) do artigo 10.º" and
  "... alínea j) do artigo 10.º", but art. 10 only has alíneas a) to h): the duties described (information on
  request, cooperation) are art. 10 g) and h). In f) the services offences cite art. 13 n.º 2 b), c), d), e) for
  duties that are art. 13 n.º 2 c), d), e), f) (procedures, corrective measures, information, cooperation): every
  citation is shifted one alínea back, so f) ii) cites the duty to explain compliance (b)) while describing the
  procedures duty (c)). Under n.º 4 e), f) iii) to v) and e) x), xi) are muito grave. Depends on reading the cited
  provision as part of the offence description (tipicidade); if the verbal description alone governs, the slip is
  harmless. Also, e) x) adds "durante cinco anos após a colocação do produto no mercado", a period art. 10 g) does
  not state.

## Notes (not findings)
* Art. 29 n.º 2: singular frames leave a gap (1 500 €, 2 000 €) between grave and muito grave; coletiva frames meet
  at 24 000 € (`art29_singular_gap`, `art29_coletiva_touch`). Parallel offences along the supply chain (CE marking,
  Portuguese instructions, corrective measures, cooperation, information) get the same class for every operator
  (`art29_parallel_offences_same_class`).
* Art. 38 n.º 2 exempts only contracts concluded before entry into force (2022-12-07), while n.ºs 1 and 4 use the
  later date of production of effects (2025-06-28): contracts concluded in between get no transitional period
  (`art38_contract_cliff`). Plausibly intended; recorded as a property, not a finding.
* Art. 38 n.º 4 lets self-service terminals run past 2030-06-28 (up to 20 years), which n.º 1 expressly preserves
  ("Sem prejuízo do disposto no n.º 4") (`art38_terminal_outlives_2030`).

## Left out
Art. 7 n.º 1 and n.º 2 a), b), d), g) to j) (qualitative duties, encoded only as Boolean inputs where needed);
art. 22 n.ºs 1 to 3 (content of notifications); art. 29 n.ºs 5, 7 to 9 (measure of the coima left to judgment,
accessory sanctions by reference); art. 33 (triaged); art. 36 n.ºs 1, 2 a) to d) and e) i) to viii) (competences
and report contents).
-/

namespace Law.Acts.DL_82_2022.P007

open Law

/-! ## Date helpers -/

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same day, `k` months later. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  ⟨t.y + idx / 12, idx % 12 + 1, t.d⟩

/-- Same day and month, `k` years earlier. -/
def subYears (t : Date) (k : Nat) : Date := ⟨t.y - k, t.m, t.d⟩

/-- Source: DL 82/2022 [decreto] art. 37 (vigor 1900-01-01). Publication date of DL 82/2022 (DRE header, 2022-12-06). -/
def publication : Date := ⟨2022, 12, 6⟩

/-- Source: DL 82/2022 [decreto] art. 40 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entryIntoForce : Date := ⟨2022, 12, 7⟩

theorem entryIntoForce_is_day_after : entryIntoForce = publication.addDays 1 := by
  unfold entryIntoForce publication; decide

/-- Source: DL 82/2022 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Production of effects: 28 June 2025. -/
def productionOfEffects : Date := ⟨2025, 6, 28⟩

/-! ## Art. 7: manufacturers -/

/-- Source: DL 82/2022 [decreto] art. 7 n.º 2 c) (vigor 1900-01-01). Technical documentation and EU declaration
must be kept for five years after placing on the market. -/
def retentionYears : Nat := 5

/-- Source: DL 82/2022 [decreto] art. 7 n.º 2 c) (vigor 1900-01-01). On `today`, the manufacturer must still hold
the documentation of a product placed on the market on `placed`. -/
def manufacturerMustRetain (placed today : Date) : Bool :=
  decide (placed ≤ today) && decide (today < addYears placed retentionYears)

/-- Where identification or contact data is shown. -/
inductive Placement | onProduct | onPackagingOrDocument | nowhere
  deriving DecidableEq, Repr

/-- Source: DL 82/2022 [decreto] art. 7 n.º 2 e) (vigor 1900-01-01). Type/batch/serial number: on the product, or on
the packaging or an accompanying document only if size or nature of the product does not allow it.
Source: DL 82/2022 [decreto] art. 7 n.º 2 f) (vigor 1900-01-01). Same fallback for name, trade name/mark and contact
address (which must also be given in Portuguese). -/
def placementCompliant (productAllows : Bool) (p : Placement) : Bool :=
  match p with
  | .onProduct => true
  | .onPackagingOrDocument => !productAllows
  | .nowhere => false

/-- The fallback to packaging is not a free choice: it is lawful only when the product does not allow marking. -/
theorem art7_packaging_only_when_needed (allows : Bool) :
    placementCompliant allows .onPackagingOrDocument = true ↔ allows = false := by
  cases allows <;> decide

/-! ## Art. 8: authorised representatives -/

/-- Tasks that may appear in a mandate. -/
inductive Task
  | keepDocs5y          -- n.º 2 a)
  | provideInfo         -- n.º 2 b)
  | cooperate           -- n.º 2 c)
  | designConformity    -- art. 7 n.º 1 (excluded by n.º 3)
  | draftTechDoc        -- art. 7 n.º 2 a), drafting (excluded by n.º 3)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 82/2022 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Mandate must be in writing.
Source: DL 82/2022 [decreto] art. 8 n.º 2 (vigor 1900-01-01). It must authorise at least tasks a) to c).
Source: DL 82/2022 [decreto] art. 8 n.º 3 (vigor 1900-01-01). It cannot transfer art. 7 n.º 1 or the drafting of the
technical documentation. -/
def mandateLawful (written : Bool) (tasks : List Task) : Bool :=
  written && tasks.contains .keepDocs5y && tasks.contains .provideInfo && tasks.contains .cooperate
    && !tasks.contains .designConformity && !tasks.contains .draftTechDoc

/-- Source: DL 82/2022 [decreto] art. 8 n.º 2 a) (vigor 1900-01-01). Representative keeps the declaration and
technical documentation available for five years. -/
def representativeRetentionYears : Nat := 5

theorem art8_same_period_as_manufacturer : representativeRetentionYears = retentionYears := rfl

/-! ## Art. 9: importers -/

/-- Facts an importer must ensure before placing a product (art. 9 n.º 2 a) to f)) and n.º 1 conformity. -/
structure ImporterChecks where
  conforms : Bool             -- n.º 1
  conformityAssessed : Bool   -- n.º 2 a)
  techDocAndCE : Bool         -- n.º 2 b): tech doc, CE marking, documents, art. 7 n.º 2 e), f)
  importerContactShown : Bool -- n.º 2 c)
  ptInstructions : Bool       -- n.º 2 d)
  storageSafe : Bool          -- n.º 2 e)
  keepsDeclaration5y : Bool   -- n.º 2 f)

/-- Source: DL 82/2022 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Only conforming products.
Source: DL 82/2022 [decreto] art. 9 n.º 2 (vigor 1900-01-01). All of a) to f) ensured beforehand.
Source: DL 82/2022 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Non-conforming: abstain until conformity is ensured. -/
def importerMayPlace (c : ImporterChecks) : Bool :=
  c.conforms && c.conformityAssessed && c.techDocAndCE && c.importerContactShown && c.ptInstructions
    && c.storageSafe && c.keepsDeclaration5y

/-- Source: DL 82/2022 [decreto] art. 9 n.º 3 (vigor 1900-01-01). When the product does not conform, the importer
must inform the manufacturer and the market surveillance authorities. -/
def importerMustInform (c : ImporterChecks) : Bool := !c.conforms

theorem art9_nonconforming_blocked (c : ImporterChecks) (h : c.conforms = false) :
    importerMayPlace c = false ∧ importerMustInform c = true := by
  simp [importerMayPlace, importerMustInform, h]

/-! ## Art. 12: identification of operators -/

/-- Source: DL 82/2022 [decreto] art. 12 (vigor 1900-01-01). On request, an operator must identify suppliers and
customers of a product at least for supplies within five years before the request. -/
def mustIdentifySupply (request supply : Date) : Bool :=
  decide (subYears request 5 ≤ supply) && decide (supply ≤ request)

/-! ## Art. 14: fundamental alteration and disproportionate burden -/

structure Art14Facts where
  fundamentalAlteration : Bool   -- n.º 1 a)
  disproportionateBurden : Bool  -- n.º 1 b)
  externalFunding : Bool         -- n.º 7: non-own funding made available to improve accessibility
  microProducts : Bool           -- microempresa do setor dos produtos (n.ºs 4, 5, 9)
  serviceProvider : Bool

/-- Source: DL 82/2022 [decreto] art. 14 n.º 7 (vigor 1900-01-01). Externally funded operators cannot invoke b). -/
def mayInvokeBurden (f : Art14Facts) : Bool := f.disproportionateBurden && !f.externalFunding

/-- Source: DL 82/2022 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Requirements apply unless compliance implies a
fundamental alteration (a) or an admissible disproportionate burden (b); either ground suffices (n.ºs 2, 6, 7). -/
def requirementsApply (f : Art14Facts) : Bool := !(f.fundamentalAlteration || mayInvokeBurden f)

/-- The literal reading of n.º 1 ("a) Não implique ...; ou b) Não resulte ..."): requirements apply if either
negation holds, i.e. the exception needs both grounds. Kept only for comparison. -/
def requirementsApplyLiteralOr (f : Art14Facts) : Bool := !f.fundamentalAlteration || !mayInvokeBurden f

theorem art14_literal_or_differs (f : Art14Facts) :
    requirementsApply f ≠ requirementsApplyLiteralOr f ↔
      (f.fundamentalAlteration ≠ mayInvokeBurden f) := by
  cases h1 : f.fundamentalAlteration <;> cases h2 : mayInvokeBurden f <;>
    simp [requirementsApply, requirementsApplyLiteralOr, h1, h2]

/-- N.º 7: with external funding, a burden-only case never escapes the requirements. -/
theorem art14_funded_burden_only_applies (f : Art14Facts)
    (hf : f.externalFunding = true) (ha : f.fundamentalAlteration = false) :
    requirementsApply f = true := by
  simp [requirementsApply, mayInvokeBurden, hf, ha]

/-- Source: DL 82/2022 [decreto] art. 14 n.º 3 (vigor 1900-01-01). An operator invoking n.º 1 must document the
assessment. Source: DL 82/2022 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Not micro-enterprises in products. -/
def mustDocumentAssessment (f : Art14Facts) (invokes : Bool) : Bool := invokes && !f.microProducts

/-- Source: DL 82/2022 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Micro-enterprises in products invoking n.º 1 must,
on request, gather and supply the information underlying the assessment. -/
def mustSupplyInfoOnRequest (f : Art14Facts) (invokes requested : Bool) : Bool :=
  invokes && requested && f.microProducts

/-- Source: DL 82/2022 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Results kept for five years from the last time the
product or service was made available. -/
def mustKeepAssessment (lastAvailable today : Date) : Bool :=
  decide (today < addYears lastAvailable 5)

/-- Source: DL 82/2022 [decreto] art. 14 n.º 8 (vigor 1900-01-01). Inform the competent authorities when invoking
n.º 1. Source: DL 82/2022 [decreto] art. 14 n.º 9 (vigor 1900-01-01). Not micro-enterprises in products. -/
def mustInformAuthorities (f : Art14Facts) (invokes : Bool) : Bool := invokes && !f.microProducts

/-- Source: DL 82/2022 [decreto] art. 14 n.º 6 (vigor 1900-01-01). A service provider invoking b) must update the
burden assessment when the service changes (a), when the authorities ask (b), and in any case at least every five
years (c). Returns whether an update is due on `today`. -/
def burdenUpdateDue (f : Art14Facts) (invokesB serviceChanged authorityAsked : Bool)
    (lastAssessment today : Date) : Bool :=
  f.serviceProvider && invokesB &&
    (serviceChanged || authorityAsked || decide (addYears lastAssessment 5 ≤ today))

/-! ## Art. 22 n.º 4: provisional measure deemed justified -/

/-- Source: DL 82/2022 [decreto] art. 22 n.º 4 (vigor 1900-01-01). The provisional measure is deemed justified if,
three months after receipt of the information, neither the Commission nor another Member State has objected. -/
def provisionalMeasureJustified (receipt today : Date) (objectionRaised : Bool) : Bool :=
  !objectionRaised && decide (addMonths receipt 3 ≤ today)

/-! ## Art. 29: offences and coimas -/

/-- An offence of art. 29 n.º 1: a), b), or subalínea `k` of c) (manufacturers), d) (importers), e) (distributors),
f) (service providers). -/
inductive Offence
  | a | b
  | c (k : Nat) | d (k : Nat) | e (k : Nat) | f (k : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 82/2022 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Subalíneas that exist: c) i–xiv, d) i–xiv,
e) i–xi, f) i–v. -/
def Offence.exists : Offence → Bool
  | .a | .b => true
  | .c k => 1 ≤ k && k ≤ 14
  | .d k => 1 ≤ k && k ≤ 14
  | .e k => 1 ≤ k && k ≤ 11
  | .f k => 1 ≤ k && k ≤ 5

inductive Gravity | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 82/2022 [decreto] art. 29 n.º 4 (vigor 1900-01-01). Muito grave: a), b); c) i, ii, iii, v, vi, vii,
xi–xiv; d) i, ii, ix–xiv; e) vii–xi; f) iii–v.
Source: DL 82/2022 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Every other offence of n.º 1 is grave. -/
def gravity : Offence → Gravity
  | .a | .b => .muitoGrave
  | .c k => if k ∈ [1, 2, 3, 5, 6, 7, 11, 12, 13, 14] then .muitoGrave else .grave
  | .d k => if k ∈ [1, 2, 9, 10, 11, 12, 13, 14] then .muitoGrave else .grave
  | .e k => if k ∈ [7, 8, 9, 10, 11] then .muitoGrave else .grave
  | .f k => if k ∈ [3, 4, 5] then .muitoGrave else .grave

/-- Parallel duties along the chain get the same class: CE marking (c iv, d iii, e i) grave; Portuguese instructions
(c x, d viii, e iii) grave; corrective measures (c xi, d xiii, e ix, f iii), information on request (c xiii, d x,
e x, f iv) and cooperation (c xiv, d xiv, e xi, f v) muito grave. -/
theorem art29_parallel_offences_same_class :
    [gravity (.c 4), gravity (.d 3), gravity (.e 1)].all (· == .grave) ∧
    [gravity (.c 10), gravity (.d 8), gravity (.e 3)].all (· == .grave) ∧
    [gravity (.c 11), gravity (.d 13), gravity (.e 9), gravity (.f 3),
     gravity (.c 13), gravity (.d 10), gravity (.e 10), gravity (.f 4),
     gravity (.c 14), gravity (.d 14), gravity (.e 11), gravity (.f 5)].all (· == .muitoGrave) := by
  decide

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). RGCO maximum for natural persons: 3 740,98 €.
Source: DL 433/1982 [corpo] art. 17 n.º 2 (vigor 2002-01-01). RGCO maximum for legal persons: 44 891,81 €. -/
def rgcoMax : Person → Cents
  | .singular => 374098
  | .coletiva => 4489181

/-- Source: DL 433/1982 [corpo] art. 17 n.º 3 (vigor 2002-01-01). RGCO negligent maxima: 1 870,49 € and 22 445,91 €.
Used only for comparison with the halving of DL 82/2022 art. 29 n.º 6. -/
def rgcoNegligentMax : Person → Cents
  | .singular => 187049
  | .coletiva => 2244591

/-- Source: DL 82/2022 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Coima frame (min, max) in cents: grave
650–1 500 € / 12 000–24 000 €; muito grave 2 000 € / 24 000 € up to the RGCO ceiling. -/
def frame : Gravity → Person → Cents × Cents
  | .grave, .singular => (65000, 150000)
  | .grave, .coletiva => (1200000, 2400000)
  | .muitoGrave, .singular => (200000, rgcoMax .singular)
  | .muitoGrave, .coletiva => (2400000, rgcoMax .coletiva)

/-- Source: DL 82/2022 [decreto] art. 29 n.º 6 (vigor 1900-01-01). Attempt and negligence are punishable, with both
limits halved (integer cents, rounded down). -/
def frameFor (o : Offence) (p : Person) (attemptOrNegligence : Bool) : Cents × Cents :=
  let fr := frame (gravity o) p
  if attemptOrNegligence then (fr.1 / 2, fr.2 / 2) else fr

/-- A coima amount is within the legal frame. -/
def coimaLawful (o : Offence) (p : Person) (neg : Bool) (amount : Cents) : Bool :=
  o.exists && decide ((frameFor o p neg).1 ≤ amount) && decide (amount ≤ (frameFor o p neg).2)

/-- Every frame, intentional or halved, is non-empty. -/
theorem art29_frames_nonempty (g : Gravity) (p : Person) :
    (frame g p).1 ≤ (frame g p).2 ∧ (frame g p).1 / 2 ≤ (frame g p).2 / 2 := by
  cases g <;> cases p <;> decide

/-- Natural persons: amounts strictly between 1 500 € and 2 000 € belong to no frame. -/
theorem art29_singular_gap (o : Offence) (x : Int) (hx1 : 150000 < x) (hx2 : x < 200000) :
    coimaLawful o .singular false x = false := by
  unfold coimaLawful frameFor
  cases gravity o with
  | grave =>
    have : ¬ (x ≤ 150000) := by omega
    simp [frame, this]
  | muitoGrave =>
    have : ¬ (200000 ≤ x) := by omega
    simp [frame, this]

/-- Legal persons: the grave and muito grave frames touch at exactly 24 000 €. -/
theorem art29_coletiva_touch :
    (frame .grave .coletiva).2 = (frame .muitoGrave .coletiva).1 := rfl

/-- Halving the coletiva muito grave ceiling gives one cent less than the RGCO's own negligent ceiling. -/
theorem art29_halving_vs_rgco :
    (frame .muitoGrave .coletiva).2 / 2 + 1 = rgcoNegligentMax .coletiva ∧
    (frame .muitoGrave .singular).2 / 2 = rgcoNegligentMax .singular := by decide

/-! ### Cross-references of art. 29 n.º 1 e) and f) (finding) -/

/-- Source: DL 82/2022 [decreto] art. 10 (vigor 1900-01-01). Art. 10 has alíneas a) to h) (8 alíneas). -/
def art10Alineas : Nat := 8

/-- Source: DL 82/2022 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Art. 13 n.º 2 has alíneas a) to f) (6 alíneas). -/
def art13n2Alineas : Nat := 6

/-- Source: DL 82/2022 [decreto] art. 29 n.º 1 e) (vigor 1900-01-01). Alínea of art. 10 cited by each distributor
offence (a = 1, ..., j = 10). -/
def eCited : Nat → Nat
  | 1 => 1 | 2 => 2 | 3 => 2 | 4 => 3 | 5 => 3 | 6 => 3 | 7 => 4 | 8 => 5 | 9 => 6 | 10 => 9 | 11 => 10
  | _ => 0

/-- Alínea of art. 10 whose duty the offence describes (x: information on request = g; xi: cooperation = h). -/
def eMatter : Nat → Nat
  | 10 => 7 | 11 => 8 | k => eCited k

/-- Source: DL 82/2022 [decreto] art. 29 n.º 1 f) (vigor 1900-01-01). Alínea of art. 13 n.º 2 cited by each service
offence. -/
def fCited : Nat → Nat
  | 1 => 1 | 2 => 2 | 3 => 3 | 4 => 4 | 5 => 5 | _ => 0

/-- Alínea of art. 13 n.º 2 whose duty the offence describes: ii procedures = c, iii corrective = d,
iv information = e, v cooperation = f. -/
def fMatter : Nat → Nat
  | 1 => 1 | 2 => 3 | 3 => 4 | 4 => 5 | 5 => 6 | _ => 0

/-- Finding: e) x) and xi) cite alíneas i) and j) of art. 10, which has only a) to h); both are muito grave. -/
theorem art29_e_cites_missing_alineas :
    eCited 10 > art10Alineas ∧ eCited 11 > art10Alineas ∧
    eMatter 10 ≤ art10Alineas ∧ eMatter 11 ≤ art10Alineas ∧
    gravity (.e 10) = .muitoGrave ∧ gravity (.e 11) = .muitoGrave ∧
    (∀ k, 1 ≤ k → k ≤ 9 → eCited k ≤ art10Alineas) := by
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, ?_⟩
  intro k h1 h2
  have : k = 1 ∨ k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 ∨ k = 6 ∨ k = 7 ∨ k = 8 ∨ k = 9 := by omega
  rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide

/-- Finding: in f) ii) to v) every cited alínea is one behind the duty described; f) iii) to v) are muito grave. -/
theorem art29_f_cross_refs_shifted :
    (∀ k, 2 ≤ k → k ≤ 5 → fCited k + 1 = fMatter k ∧ fMatter k ≤ art13n2Alineas) ∧
    [gravity (.f 3), gravity (.f 4), gravity (.f 5)].all (· == .muitoGrave) := by
  refine ⟨?_, by decide⟩
  intro k h1 h2
  have : k = 2 ∨ k = 3 ∨ k = 4 ∨ k = 5 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> decide

/-! ## Art. 32: destination of coima proceeds -/

inductive Recipient | state | reportingEntity | instructingEntity | inr | disabilityFund
  deriving DecidableEq, Repr

/-- Source: DL 82/2022 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Shares in milli-percent: State 40 %, entity
drawing up the report 10 %, instructing entities 30 %, INR 10 %, disability support fund 10 %. -/
def share : Recipient → Rate
  | .state => 40000
  | .reportingEntity => 10000
  | .instructingEntity => 30000
  | .inr => 10000
  | .disabilityFund => 10000

theorem art32_shares_sum_100 :
    share .state + share .reportingEntity + share .instructingEntity + share .inr + share .disabilityFund
      = 100000 := rfl

/-- Who receives the State's share. -/
inductive StateShareHolder | republic | autonomousRegion
  deriving DecidableEq, Repr

/-- Source: DL 82/2022 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Coimas collected in the Autonomous Regions: the
State's percentage is the Region's own revenue. -/
def stateShareHolder (collectedInRegion : Bool) : StateShareHolder :=
  if collectedInRegion then .autonomousRegion else .republic

/-- Amount to each recipient, exact (units of 10⁻⁵ cent). -/
def allocation (proceeds : Cents) (r : Recipient) : Int := scaled proceeds (share r)

theorem art32_allocation_exhaustive (x : Cents) :
    allocation x .state + allocation x .reportingEntity + allocation x .instructingEntity
      + allocation x .inr + allocation x .disabilityFund = scaled x 100000 := by
  simp only [allocation, scaled, share]; omega

/-! ## Art. 36 n.º 2 e): annual report -/

/-- Source: DL 82/2022 [decreto] art. 36 n.º 2 e) (vigor 1900-01-01). From 2026, the INR issues its annual report by
31 March of each calendar year; no report is due before 2026. -/
def annualReportDue (year : Nat) : Option Date :=
  if 2026 ≤ year then some ⟨year, 3, 31⟩ else none

/-- Report issued on `issued` is on time for `year`. -/
def annualReportOnTime (year : Nat) (issued : Date) : Bool :=
  match annualReportDue year with
  | some due => decide (issued.y = year) && decide (issued ≤ due)
  | none => true

/-! ## Art. 37: implementing portarias -/

/-- Source: DL 82/2022 [decreto] art. 37 (vigor 1900-01-01). The portaria defining the requirements and the burden
criteria is due within 90 days after publication of the decree-law. -/
def portariaDeadline : Date := publication.addDays 90

theorem art37_deadline : portariaDeadline = ⟨2023, 3, 6⟩ := by
  unfold portariaDeadline publication; decide

/-! ## Art. 38: transitional provisions -/

/-- Source: DL 82/2022 [decreto] art. 38 n.º 1 (vigor 1900-01-01). End date for services in installations in lawful
use and with products already lawfully used: 28 June 2030. Also the cap of n.º 3 for pre-existing contracts. -/
def transitionEnd : Date := ⟨2030, 6, 28⟩

/-- Source: DL 82/2022 [decreto] art. 38 n.º 1 (vigor 1900-01-01). A provider whose installations were in lawful use
by the production of effects may keep providing the service with products it already lawfully used, until
2030-06-28 (inclusive reading of "até"). -/
def legacyProductsAllowed (installationInUseSince today : Date) (productLawfullyUsed : Bool) : Bool :=
  decide (installationInUseSince ≤ productionOfEffects) && productLawfullyUsed && decide (today ≤ transitionEnd)

/-- Source: DL 82/2022 [decreto] art. 38 n.º 2 (vigor 1900-01-01). The decree-law does not apply to service contracts
concluded before its entry into force. Source: DL 82/2022 [decreto] art. 38 n.º 3 (vigor 1900-01-01). Such contracts
cannot run beyond 2030-06-28. Returns whether the contract, on `today`, is outside the decree-law. -/
def contractExempt (concluded today : Date) : Bool :=
  decide (concluded < entryIntoForce) && decide (today ≤ transitionEnd)

/-- Source: DL 82/2022 [decreto] art. 38 n.º 3 (vigor 1900-01-01). A pre-existing contract may still be in force. -/
def contractMayRun (concluded today : Date) : Bool :=
  !decide (concluded < entryIntoForce) || decide (today ≤ transitionEnd)

/-- Source: DL 82/2022 [decreto] art. 38 n.º 4 (vigor 1900-01-01). Self-service terminals used before the production
of effects may remain in use until the end of their economic life, at most 20 years after entry into service. -/
def terminalAllowed (inService economicLifeEnd today : Date) : Bool :=
  decide (inService < productionOfEffects) && decide (today ≤ economicLifeEnd)
    && decide (today ≤ addYears inService 20)

/-- N.º 4 outlives n.º 1: a terminal in service since 1 June 2025 with a long economic life may run into 2045. -/
theorem art38_terminal_outlives_2030 :
    terminalAllowed ⟨2025, 6, 1⟩ ⟨2050, 1, 1⟩ ⟨2045, 5, 31⟩ = true ∧
    legacyProductsAllowed ⟨2025, 6, 1⟩ ⟨2045, 5, 31⟩ true = false := by decide

/-- Contracts concluded between entry into force (2022-12-07) and production of effects (2025-06-28) get no
transitional exemption, while one concluded a day earlier is exempt until 2030. -/
theorem art38_contract_cliff :
    contractExempt ⟨2022, 12, 6⟩ ⟨2026, 1, 1⟩ = true ∧
    contractExempt ⟨2022, 12, 7⟩ ⟨2026, 1, 1⟩ = false ∧
    productionOfEffects ≤ ⟨2026, 1, 1⟩ := by decide

end Law.Acts.DL_82_2022.P007
