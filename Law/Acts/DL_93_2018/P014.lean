import Law.Common

/-!
# DL 93/2018 (regime jurídico da náutica de recreio): transitional rules, application in time, entry into force

## Articles formalized
* 61 (norma transitória): official insertion of already registered ER (embarcações de recreio) in the SNEM within
  six months of entry into force, without new registration (n.º 1); free official reclassification of the
  navigation zone after an extraordinary inspection or on request (n.º 2); until then the navigation-area
  classification of the Regulamento da Náutica de Recreio (DL 124/2004) is kept (n.º 3); the name-distinctness
  rule of art. 12 n.º 2 does not apply to ER registered before entry into force (n.º 4); the radio-operator
  certificate is a mandatory on-board document when the carta was issued before entry into force (n.º 5).
* 63 (aplicação no tempo): next periodic inspection of ER inspected under the old law 5 or 10 years after the last
  inspection "consoante a idade" (n.º 1); old patrão holders dispensed from the radio-operator certificate, the
  carta being worth as certificate (n.º 2); equivalence of old cartas to the new categories, principiante =
  marinheiro júnior (n.º 3); the art. 37 renewal schedule applies to all current cartas whatever their issue
  date (n.º 4).
* 64: evaluation of the regime within three years of entry into force (deadline 2022-01-01).
* 65: entry into force by provision: 2019-01-01 in general; day after publication (2018-11-14) for art. 25
  n.os 2 and 5, art. 37 n.º 1, arts. 50, 51 and 63; 30 days after publication (2018-12-13) for art. 35 n.os 2
  and 6 and art. 57; 2020-01-01 for art. 59.

## Modelling choices and readings
* Publication date 2018-11-13 is the DR date shown by the DB header of the act. "30 dias após a publicação" is
  `addDays pub 30`; "no prazo de seis meses / três anos após a entrada em vigor" is the same calendar day six
  months / three years later (no clamping needed: the start date is 1 January).
* Art. 25 n.º 2 (read from the DB) sets periodic inspection every 10 years in general (a), every 5 years for ER
  longer than 24 m and wooden-hull ER longer than 12 m (b), and every 5 years for ER more than 20 years past first
  registration (c); defined locally as `art25Period`.
* Art. 63 n.º 1 says the art. 25 periods apply to ER inspected before entry into force, then describes the result
  as "cinco ou 10 anos após a última vistoria, consoante a idade da embarcação". The literal age-only phrase and
  the art. 25 schedule differ exactly for young (≤ 20 years) ER that are longer than 24 m or wooden and longer than
  12 m (`readings_differ_iff`). We take the art. 25 reading (the first clause says art. 25 periods apply; the
  second sentence summarises). Note, not a finding. Likewise "idade" is measured, as in art. 25 c), from first
  registration.
* Art. 37 n.º 1 (read from the DB): cartas are renewed from age 70 every five years and from 80 every two years;
  defined locally as `renewalIntervalYears`.
* Art. 35 n.º 2 (read from the DB) lists the five new categories; art. 63 n.º 3 maps the old patrão de costa,
  patrão local, marinheiro and principiante cartas. Old patrão de alto-mar is not listed in n.º 3 (its area is
  unlimited in both regimes), so it maps to `none` in `equivalentCategory` and is handled only by n.º 2.
* Art. 61 n.º 5 and art. 63 n.º 2 combine: for an old carta the radio certificate is required on board, but for the
  three patrão categories the carta itself is the certificate (`radioRequirementMet`). Not a conflict.
* Art. 63 enters into force on 2018-11-14 (art. 65 n.º 2) whereas art. 61 does on 2019-01-01, so "atuais
  detentores" (63 n.º 2) and "atribuída antes da entrada em vigor" (61 n.º 5) may refer to different dates; a patrão
  carta issued between those dates is outside 63 n.º 2 on a strict reading. Art. 35 n.º 6 (in force 2018-12-13)
  already gives patrão cartas GMDSS habilitation, so this is noted, not a finding. `currentHolderCutoff` is a
  parameter.
* Judgment facts (whether an extraordinary inspection took place, whether a reclassification was requested) are
  Bool inputs.

## Findings
None.

## Left out
* Art. 64 content of the evaluation (sector evolution, financial sustainability): organisational; only the
  deadline is encoded.
* The DL 124/2004 navigation areas themselves (art. 61 n.º 3 only keeps them) are an opaque parameter type.
-/

namespace Law.Acts.DL_93_2018.P014

open Law

/-! ### Dates (art. 65, art. 64, art. 61 n.º 1) -/

/-- Same day `k` months later (no day clamping; used only from day 1). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Same day `k` years later, 29 Feb clamped to 28 Feb in a non-leap year. -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-- Source: DL 93/2018 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Publication date of the act (DR 218/2018, Série I
of 2018-11-13), start of the "dia seguinte ao da publicação" and "30 dias após a publicação" periods. -/
def publication : Date := ⟨2018, 11, 13⟩

/-- Provisions of DL 93/2018 named in art. 65. -/
inductive Provision where
  | art25n2 | art25n5 | art37n1 | art50 | art51 | art63
  | art35n2 | art35n6 | art57
  | art59
  | other
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 65 n.º 1 (vigor 1900-01-01). General entry into force: 1 January 2019. -/
def generalEntry : Date := ⟨2019, 1, 1⟩

/-- Source: DL 93/2018 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Entry into force of each provision: general rule
2019-01-01, save n.os 2-4 (also cites n.º 2, n.º 3, n.º 4 below). -/
def entryIntoForce : Provision → Date
  -- n.º 2: day after publication
  | .art25n2 | .art25n5 | .art37n1 | .art50 | .art51 | .art63 => Date.addDays publication 1
  -- n.º 3: 30 days after publication
  | .art35n2 | .art35n6 | .art57 => Date.addDays publication 30
  -- n.º 4
  | .art59 => ⟨2020, 1, 1⟩
  | .other => generalEntry

/-- Art. 65 n.º 2: day after publication: 2018-11-14. -/
theorem earlyEntry_date : entryIntoForce .art63 = ⟨2018, 11, 14⟩ := by decide +kernel

/-- Art. 65 n.º 3: 30 days after publication: 2018-12-13. -/
theorem thirtyDayEntry_date : entryIntoForce .art57 = ⟨2018, 12, 13⟩ := by decide +kernel

/-- Art. 65 n.º 4: art. 59 enters into force on 2020-01-01, the
latest date; every special date precedes or follows the general one in the intended order. -/
theorem entry_order :
    entryIntoForce .art63 < entryIntoForce .art57 ∧
    entryIntoForce .art57 < generalEntry ∧
    generalEntry < entryIntoForce .art59 := by decide +kernel

/-- Every provision is in force by 2020-01-01, and none before the day after publication. -/
theorem entry_bounds (p : Provision) :
    Date.addDays publication 1 ≤ entryIntoForce p ∧ entryIntoForce p ≤ ⟨2020, 1, 1⟩ := by
  cases p <;> decide +kernel

/-- Source: DL 93/2018 [decreto] art. 64 (vigor 1900-01-01). Deadline for evaluating the regime: three years after
entry into force. -/
def evaluationDeadline : Date := addYears generalEntry 3

theorem evaluationDeadline_eq : evaluationDeadline = ⟨2022, 1, 1⟩ := by decide

/-! ### Art. 61: transitional rules for registered ER -/

/-- Source: DL 93/2018 [decreto] art. 61 n.º 1 (vigor 1900-01-01). Deadline for the official insertion in the SNEM of
ER registered before entry into force: six months after entry into force. -/
def snemInsertionDeadline : Date := addMonths generalEntry 6

theorem snemInsertionDeadline_eq : snemInsertionDeadline = ⟨2019, 7, 1⟩ := by decide

/-- An ER for the transitional rules. -/
structure ER where
  registrationDate : Date
  /-- already classified under DL 93/2018 -/
  classifiedUnderNewLaw : Bool
  deriving Repr

def ER.registeredBefore (e : ER) : Bool := decide (e.registrationDate < generalEntry)

/-- Source: DL 93/2018 [decreto] art. 61 n.º 1 (vigor 1900-01-01). An ER registered before entry into force is inserted
in the SNEM ex officio and is dispensed from a new registration. -/
def needsNewRegistration (e : ER) : Bool := !e.registeredBefore

/-- Source: DL 93/2018 [decreto] art. 61 n.º 2 (vigor 1900-01-01). An ER not classified under the new law is
reclassified ex officio as to navigation zone after an extraordinary inspection or on request. -/
def reclassificationDue (e : ER) (extraordinaryInspection requested : Bool) : Bool :=
  !e.classifiedUnderNewLaw && (extraordinaryInspection || requested)

/-- Source: DL 93/2018 [decreto] art. 61 n.º 2 (vigor 1900-01-01). The reclassification is "sem custos para o
interessado": cost to the owner in cents. -/
def reclassificationCost (_e : ER) : Cents := 0

/-- Classification in force for an ER (old areas of DL 124/2004 or new zones). -/
inductive Classification (OldArea NewZone : Type) where
  | old (a : OldArea)
  | new (z : NewZone)

/-- Source: DL 93/2018 [decreto] art. 61 n.º 3 (vigor 1900-01-01). Until reclassification (n.º 2) the navigation-area
classification of the Regulamento da Náutica de Recreio (DL 124/2004) is kept. -/
def classificationInForce {OldArea NewZone : Type} (e : ER) (oldArea : OldArea)
    (reclassifiedZone : Option NewZone) (currentNewZone : NewZone) : Classification OldArea NewZone :=
  if e.classifiedUnderNewLaw then .new currentNewZone
  else match reclassifiedZone with
    | some z => .new z
    | none => .old oldArea

/-- Source: DL 93/2018 [decreto] art. 61 n.º 4 (vigor 1900-01-01). The name-distinctness requirement of art. 12 n.º 2
applies only to ER registered from entry into force onwards. -/
def nameDistinctnessApplies (e : ER) : Bool := !e.registeredBefore

/-- Old (pre-2019) and new carta categories. -/
inductive OldCarta where
  | patraoAltoMar | patraoCosta | patraoLocal | marinheiro | principiante
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 35 n.º 2 (vigor 1900-01-01). The five categories of the carta de navegador de
recreio (a) to e)). -/
inductive NewCarta where
  | patraoAltoMar | patraoCosta | patraoLocal | marinheiro | marinheiroJunior
  deriving DecidableEq, Repr

/-- Source: DL 93/2018 [decreto] art. 61 n.º 5 (vigor 1900-01-01). The radio-operator certificate is a mandatory
on-board document when the carta was issued before entry into force. -/
def radioCertRequired (cartaIssue : Date) : Bool := decide (cartaIssue < generalEntry)

/-- Source: DL 93/2018 [decreto] art. 63 n.º 2 (vigor 1900-01-01). Current holders of patrão de alto-mar, de costa and
local cartas are dispensed from obtaining and renewing the radio-operator certificate: the carta is worth as
certificate. `currentHolderCutoff` is the date at which "atuais detentores" is assessed. -/
def cartaServesAsRadioCert (currentHolderCutoff cartaIssue : Date) : OldCarta → Bool
  | .patraoAltoMar | .patraoCosta | .patraoLocal => decide (cartaIssue < currentHolderCutoff)
  | .marinheiro | .principiante => false

/-- Art. 61 n.º 5 combined with art. 63 n.º 2: is the on-board radio-certificate requirement met? -/
def radioRequirementMet (currentHolderCutoff cartaIssue : Date) (c : OldCarta) (hasRadioCert : Bool) : Bool :=
  !radioCertRequired cartaIssue || hasRadioCert || cartaServesAsRadioCert currentHolderCutoff cartaIssue c

/-- With the cutoff at entry into force, an old patrão carta always meets the requirement by itself, while an old
marinheiro or principiante carta needs a separate certificate. -/
theorem patrao_needs_no_cert (issue : Date) (h : issue < generalEntry) :
    (∀ c, c = OldCarta.patraoAltoMar ∨ c = .patraoCosta ∨ c = .patraoLocal →
        radioRequirementMet generalEntry issue c false = true) ∧
    radioRequirementMet generalEntry issue .marinheiro false = false ∧
    radioRequirementMet generalEntry issue .principiante false = false := by
  have h' : decide (issue < generalEntry) = true := decide_eq_true h
  refine ⟨?_, ?_, ?_⟩
  · intro c hc
    rcases hc with rfl | rfl | rfl <;> simp [radioRequirementMet, cartaServesAsRadioCert, h']
  · simp [radioRequirementMet, radioCertRequired, cartaServesAsRadioCert, h']
  · simp [radioRequirementMet, radioCertRequired, cartaServesAsRadioCert, h']

/-- Cartas issued under the new law carry no radio-certificate on-board requirement from art. 61 n.º 5. -/
theorem new_carta_free (cut issue : Date) (c : OldCarta) (b : Bool) (h : ¬ issue < generalEntry) :
    radioRequirementMet cut issue c b = true := by
  simp [radioRequirementMet, radioCertRequired, h]

/-! ### Art. 63: application in time -/

/-- Source: DL 93/2018 [decreto] art. 63 n.º 3 (vigor 1900-01-01). Old patrão de costa, patrão local and marinheiro
cartas allow command within the equivalent new limits; the carta de principiante is equated to marinheiro júnior.
Patrão de alto-mar is not listed in n.º 3. -/
def equivalentCategory : OldCarta → Option NewCarta
  | .patraoCosta => some .patraoCosta
  | .patraoLocal => some .patraoLocal
  | .marinheiro => some .marinheiro
  | .principiante => some .marinheiroJunior
  | .patraoAltoMar => none

/-- The mapping of n.º 3 is injective on the listed cartas. -/
theorem equivalentCategory_injective (a b : OldCarta) (c : NewCarta)
    (ha : equivalentCategory a = some c) (hb : equivalentCategory b = some c) : a = b := by
  cases a <;> cases b <;> simp [equivalentCategory] at ha hb <;> subst ha <;> simp_all

/-- Source: DL 93/2018 [decreto] art. 37 n.º 1 (vigor 1900-01-01). Renewal interval (years) of a carta by the holder's
age: none below 70, every five years from 70, every two years from 80. -/
def renewalIntervalYears (age : Nat) : Option Nat :=
  if 80 ≤ age then some 2 else if 70 ≤ age then some 5 else none

/-- Source: DL 93/2018 [decreto] art. 63 n.º 4 (vigor 1900-01-01). The renewal periods apply to current holders
whatever the issue date of their carta: the interval depends only on age. -/
def renewalIntervalForCarta (age : Nat) (_issue : Date) : Option Nat := renewalIntervalYears age

theorem renewal_independent_of_issue (age : Nat) (d₁ d₂ : Date) :
    renewalIntervalForCarta age d₁ = renewalIntervalForCarta age d₂ := rfl

/-- The renewal interval shortens (weakly) with age once renewal is required. -/
theorem renewal_monotone (a b : Nat) (hab : a ≤ b) (ha : 70 ≤ a) :
    ∃ x y, renewalIntervalYears a = some x ∧ renewalIntervalYears b = some y ∧ y ≤ x := by
  unfold renewalIntervalYears
  by_cases h1 : 80 ≤ a
  · exact ⟨2, 2, by simp [h1], by simp [Nat.le_trans h1 hab]⟩
  · by_cases h2 : 80 ≤ b
    · exact ⟨5, 2, by simp [h1, ha], by simp [h2], by decide⟩
    · exact ⟨5, 5, by simp [h1, ha], by simp [h2, Nat.le_trans ha hab], Nat.le_refl _⟩

/-- Facts about an ER relevant to the periodic inspection period. -/
structure Hull where
  /-- length in centimetres -/
  lengthCm : Nat
  wooden : Bool
  /-- whole years elapsed since first registration -/
  yearsSinceFirstRegistration : Nat
  deriving Repr

/-- Source: DL 93/2018 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Periodic inspection every 10 years in general (a),
every 5 years for ER longer than 24 m or wooden hull longer than 12 m (b), and every 5 years for ER with more than
20 years since first registration (c). -/
def art25Period (h : Hull) : Nat :=
  if h.lengthCm > 2400 || (h.wooden && h.lengthCm > 1200) || h.yearsSinceFirstRegistration > 20 then 5 else 10

/-- Source: DL 93/2018 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Next periodic inspection of an ER inspected before
entry into force: the art. 25 period counted from the last inspection (adopted reading). -/
def nextInspectionDue (h : Hull) (lastInspection : Date) : Date :=
  addYears lastInspection (art25Period h)

/-- Literal age-only reading of art. 63 n.º 1 ("cinco ou 10 anos ... consoante a idade"). -/
def ageOnlyPeriod (h : Hull) : Nat := if h.yearsSinceFirstRegistration > 20 then 5 else 10

/-- The two readings of art. 63 n.º 1 differ exactly for ER of at most 20 years that are longer than 24 m, or
wooden and longer than 12 m; the age-only reading is then 10 years instead of 5. -/
theorem readings_differ_iff (h : Hull) :
    art25Period h ≠ ageOnlyPeriod h ↔
      (h.yearsSinceFirstRegistration ≤ 20 ∧ (h.lengthCm > 2400 ∨ (h.wooden = true ∧ h.lengthCm > 1200))) := by
  unfold art25Period ageOnlyPeriod
  cases hw : h.wooden <;>
  by_cases a : h.lengthCm > 2400 <;> by_cases b : h.lengthCm > 1200 <;>
  by_cases c : h.yearsSinceFirstRegistration > 20 <;> simp [a, b, c] <;> omega

/-- The period is always 5 or 10 years, and never longer than the age-only reading. -/
theorem art25Period_le_ageOnly (h : Hull) :
    (art25Period h = 5 ∨ art25Period h = 10) ∧ art25Period h ≤ ageOnlyPeriod h := by
  unfold art25Period ageOnlyPeriod
  split <;> split <;> simp_all

end Law.Acts.DL_93_2018.P014
