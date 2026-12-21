import Law.Common

/-!
# DLR 5/2012/A — Azores regime for industrial activity (licenciamento industrial), batch 007

## Articles formalized ([decreto])
3 (definitions: temporary industrial activity ≤ 2 years and outside AIA / PCIP / major-accident regimes;
local productive activity ≤ 3 workers and ≤ 15 kVA; workers counted without administrative / commercial staff;
kVA ↔ kW coefficient 1 kVA = 0,93 kW),
7 (instruction of the installation/alteration request, n.ºs 3–5; 10 working days to forward for opinions;
20 working days for opinions with tacit approval, except AIA / licença ambiental projects; licence valid 2 years,
up to 3 one-year renewals, prorrogável for reasons not imputable to the industrial),
8 (three-type classification, "tipo mais exigente" rule, types 2 and 3 exempt from installation licence),
13 (precautionary measures for grave danger, at most 4 months),
16 (coima frames 250–10 000 € / 500–45 000 €, minimum doubled for alínea a) or reincidence, negligence and attempt
punishable, displaced by harsher special regimes),
17 (accessory sanctions; b)–e) at most 2 years from the decision; restart subject to art. 9 n.º 1),
19 (coima revenue: Region, 10 % to a non-regional entity that drew up the auto de notícia),
20 (vistoria fee owed by the industrial, amount by portaria; 5-year exemption from publication; who bears
control expenses).

Triaged: art. 22 (duty to regulate within 60 days and programmatic dematerialisation; no consequence attached).

## Data taken from outside the batch (read from the DB in this session)
* DL 433/1982 [corpo] art. 17 n.ºs 1, 2, 4 (RGCO default maxima; negligence capped at half when the law does not
  distinguish) — `rgcoMaxNat`, `rgcoMaxLeg`, `negligentMax`.
* DL 433/1982 [corpo] art. 21 n.º 2 (accessory sanctions b)–g), including f) encerramento, last at most two years
  from the *definitive* decision) — `rgcoAccessoryCapYears`.
* Publication date of DLR 5/2012/A, 2012-01-17, from the DB header of the act.

## Modelling choices and readings
* Money in integer cents. Power in VA, area in dm² (0,01 m²), durations in months or working days (counts, no
  calendar). The vistoria fee amount (portaria) and the AIA / licença ambiental opinion deadline
  (DLR 30/2010/A) are parameters. Judgement facts (grave danger, "razões não imputáveis", membership of the
  annex section ii) are Bool inputs.
* Art. 7 n.º 7: for AIA / licença ambiental projects only the deadline is said to be the other diploma's; whether
  silence is then tacit approval is left to that diploma (`OpinionStatus.governedElsewhere`).
* Art. 20 n.º 3: "pelo período de cinco anos, a contar da data de publicação" — read as ending before 2017-01-17.
  The number is in its 2021 wording but still counts from the 2012 publication, so it is spent (`fee_exemption_spent`).

## FINDINGS
* `type3_conj_gap`, `type3_conj_gap_iff`, `type3_disj_trivial`: depends on the reading. Art. 8 n.º 1
  says that establishments «são classificados em três tipos»; a) and b) ask for «pelo menos, por um»
  or «pelo menos, por uma» circumstance, and c) only says «se encontrem abrangidos pelas seguintes
  circunstâncias».
  - If the circumstances of c) are cumulative, by contrast with a) and b) (i, ii and iii, even
    softened to "iii or iv or v"), an establishment outside types 1–2 with a covered area above 200
    m² that is neither temporary nor local-productive falls in no type, and so is not among the
    "tipos 2 e 3" exempted from installation licence by n.º 3.
  - If they are alternative, as in a) and b), c) i) holds for every establishment outside types 1–2
    (`type3_disj_trivial`): type 3 is "the rest", iii)–v) are idle, and every establishment has a
    type. No defect.

## Notes (not findings)
* Art. 17 n.º 2 caps only b)–e) and counts from "a decisão condenatória"; RGCO art. 21 n.º 2 caps encerramento
  (its f)) too and counts from the "decisão condenatória definitiva". If the RGCO applies subsidiarily the cap on
  f) is restored (`encerramento_readings_differ`).
* Art. 16 frames exceed the RGCO art. 17 defaults (allowed: "Se o contrário não resultar de lei") —
  `art16_above_rgco`.
* Art. 16 n.º 1 a) cites art. 7 n.º 1 (request) and n.º 8 (licence): both exist and fit.
* Art. 7 n.º 2 is revoked; arts. 9, 11, 12, 14 (cited by arts. 16–17) are outside this batch: their breach is an input.

## Left out
Art. 3 a), c)–h), j), k), n)–p) (pure naming definitions; n) is used as the area input), art. 7 n.ºs 1 and 8
(competence), art. 17 n.º 1 criteria ("gravidade da infração e da culpa").
-/

namespace Law.Acts.DLR_5_2012_A.P007

open Law

/-! ## Art. 3 — definitions -/

/-- Source: DLR 5/2012/A [decreto] art. 3 n.º b) (vigor 2021-09-11). Temporary industrial activity: at most two
years (24 months), for a specific purpose, outside the AIA, PCIP and major-accident regimes. -/
def isTemporaryActivity (durationMonths : Nat) (specificPurpose aia pcip seveso : Bool) : Bool :=
  decide (durationMonths ≤ 24) && specificPurpose && !aia && !pcip && !seveso

/-- Source: DLR 5/2012/A [decreto] art. 3 n.º i) (vigor 2021-09-11). Local productive activity: annex section ii
activity, individual or micro-enterprise of at most 3 workers, contracted power ≤ 15 kVA (15 000 VA). -/
def isLocalProductive (inAnnexSectionII : Bool) (workers powerVA : Nat) : Bool :=
  inAnnexSectionII && decide (workers ≤ 3) && decide (powerVA ≤ 15000)

/-- Source: DLR 5/2012/A [decreto] art. 3 n.º l) (vigor 2021-09-11). Number of workers: all workers assigned to the
industrial activity, whatever the bond, excluding those in administrative and commercial sectors. -/
def workerCount (total administrative commercial : Nat) : Nat := total - administrative - commercial

/-- Source: DLR 5/2012/A [decreto] art. 3 n.º m) (vigor 2021-09-11). Contracted power given in watts, converted
with 1 kVA = 0,93 kW: a power of `w` W exceeds a threshold of `t` VA iff `w > 0,93·t`. -/
def wattsExceedVA (w t : Nat) : Bool := decide (w * 100 > t * 93)

/-- The 100 kVA threshold of art. 8 is 93 kW. -/
theorem threshold100kVA_is_93kW (w : Nat) : wattsExceedVA w 100000 = decide (w > 93000) := by
  unfold wattsExceedVA
  by_cases h : w > 93000
  · simp only [h, decide_true]; apply decide_eq_true; omega
  · simp only [h, decide_false]; apply decide_eq_false; omega

/-- A local productive activity never reaches the type-1 or type-2 power or headcount thresholds. -/
theorem localProductive_small (a : Bool) (w p : Nat) (h : isLocalProductive a w p = true) :
    w ≤ 10 ∧ p ≤ 30000 := by
  simp [isLocalProductive] at h; omega

/-! ## Art. 8 — typology -/

/-- Inputs for the classification of an establishment (art. 8 n.º 1). -/
structure Establishment where
  aia : Bool          -- a) i)
  pcip : Bool         -- a) ii)
  seveso : Bool       -- a) iii)
  airEmissions : Bool -- a) iv)
  tegee : Bool        -- a) v)
  wasteOps : Bool     -- a) vi)
  powerVA : Nat
  workers : Nat
  areaDm2 : Nat       -- covered area (art. 3 n)), in 0,01 m²
  temporary : Bool    -- art. 3 b)
  localProductive : Bool -- art. 3 i)
  deriving Repr

/-- Source: DLR 5/2012/A [decreto] art. 8 n.º 1 a) (vigor 2021-09-11). Type 1: at least one of regimes i)–vi), or
contracted power above 100 kVA. -/
def isType1 (e : Establishment) : Bool :=
  e.aia || e.pcip || e.seveso || e.airEmissions || e.tegee || e.wasteOps || decide (e.powerVA > 100000)

/-- Source: DLR 5/2012/A [decreto] art. 8 n.º 1 b) (vigor 2021-09-11). Type 2: not type 1 and power in
(30, 100] kVA or more than 10 workers. -/
def isType2 (e : Establishment) : Bool :=
  !isType1 e && (decide (30000 < e.powerVA ∧ e.powerVA ≤ 100000) || decide (e.workers > 10))

/-- The five circumstances of art. 8 n.º 1 c). -/
def c_i (e : Establishment) : Bool := decide (e.powerVA ≤ 30000)
def c_ii (e : Establishment) : Bool := decide (e.workers ≤ 10)
def c_iii (e : Establishment) : Bool := decide (e.areaDm2 ≤ 20000)

/-- Source: DLR 5/2012/A [decreto] art. 8 n.º 1 c) (vigor 2021-09-11). Type 3, disjunctive reading: not type 1 or 2
and at least one of c) i)–v). -/
def isType3Disj (e : Establishment) : Bool :=
  !isType1 e && !isType2 e && (c_i e || c_ii e || c_iii e || e.temporary || e.localProductive)

/-- Source: DLR 5/2012/A [decreto] art. 8 n.º 1 c) (vigor 2021-09-11). Type 3, cumulative reading (softened):
not type 1 or 2, power ≤ 30 kVA and ≤ 10 workers, and area ≤ 200 m² or temporary or local productive. -/
def isType3Conj (e : Establishment) : Bool :=
  !isType1 e && !isType2 e && c_i e && c_ii e && (c_iii e || e.temporary || e.localProductive)

/-- Outside types 1–2, c) i) and ii) always hold: the disjunctive reading makes type 3 "the rest". -/
theorem type3_disj_trivial (e : Establishment) :
    isType3Disj e = (!isType1 e && !isType2 e) := by
  unfold isType3Disj
  cases h1 : isType1 e <;> cases h2 : isType2 e <;> simp only [Bool.not_false, Bool.not_true,
    Bool.true_and, Bool.false_and, Bool.and_false, Bool.and_true]
  have hp : ¬ e.powerVA > 100000 := by
    intro hc; simp [isType1, hc] at h1
  have hc : e.powerVA ≤ 30000 := by
    simp [isType2, h1] at h2; omega
  simp [c_i, hc]

/-- Finding that depends on the reading: if the circumstances of art. 8 n.º 1 c) are cumulative,
some establishments fall in no type. If they are alternative, there is no defect
(`type3_disj_trivial`). -/
theorem type3_conj_gap :
    ∃ e : Establishment, isType1 e = false ∧ isType2 e = false ∧ isType3Conj e = false :=
  ⟨{ aia := false, pcip := false, seveso := false, airEmissions := false, tegee := false, wasteOps := false,
     powerVA := 20000, workers := 5, areaDm2 := 50000, temporary := false, localProductive := false },
   by decide, by decide, by decide⟩

/-- Exactly which establishments are unclassified under the cumulative reading of art. 8 n.º 1 c).
-/
theorem type3_conj_gap_iff (e : Establishment) (h1 : isType1 e = false) (h2 : isType2 e = false) :
    isType3Conj e = false ↔ (e.areaDm2 > 20000 ∧ e.temporary = false ∧ e.localProductive = false) := by
  have hp : ¬ e.powerVA > 100000 := by intro hc; simp [isType1, hc] at h1
  have hc : e.powerVA ≤ 30000 ∧ e.workers ≤ 10 := by simp [isType2, h1] at h2; omega
  cases ht : e.temporary <;> cases hl : e.localProductive <;>
    simp [isType3Conj, h1, h2, c_i, c_ii, c_iii, ht, hl, hc.1, hc.2]

/-- Type of an establishment with a single activity (disjunctive reading; `none` cannot then occur). -/
def typeOf (e : Establishment) : Option Nat :=
  if isType1 e then some 1 else if isType2 e then some 2 else if isType3Disj e then some 3 else none

/-- Source: DLR 5/2012/A [decreto] art. 8 n.º 2 (vigor 2021-09-11). Several activities with different types: the
establishment takes the most demanding (lowest-numbered) type. -/
def combinedType : List Nat → Option Nat
  | [] => none
  | t :: ts => match combinedType ts with
    | none => some t
    | some u => some (min t u)

/-- Source: DLR 5/2012/A [decreto] art. 8 n.º 3 (vigor 2021-09-11). Types 2 and 3 are exempt from the installation
licence; type 1 (and an unclassified establishment) is not exempt. -/
def needsInstallationLicence : Option Nat → Bool
  | some 2 | some 3 => false
  | _ => true

theorem typeOf_total (e : Establishment) : typeOf e ≠ none := by
  unfold typeOf; rw [type3_disj_trivial]
  cases isType1 e <;> cases isType2 e <;> simp

/-! ## Art. 7 — installation / alteration licence -/

/-- Inputs for instruction of the request (art. 7 n.ºs 3–5). -/
structure Request where
  aiaOrEnvLicence : Bool     -- subject to AIA or licença ambiental (DLR 30/2010/A)
  hasDIAorEnvLicence : Bool  -- n.º 3 a)
  simultaneousStart : Bool   -- n.º 4 option
  hasEIAorLARequest : Bool   -- n.º 4 substitute documents (with resumo não técnico)
  wasteOpOutside30_2010 : Bool
  hasBindingWasteOpinion : Bool -- n.º 3 b)
  dischargesWastewater : Bool
  hasDischargeRequest : Bool    -- n.º 3 c)
  otherElementsOk : Bool        -- n.º 3 d)
  needsLocationAuth : Bool
  hasLocationCertRequest : Bool -- n.º 5

/-- Source: DLR 5/2012/A [decreto] art. 7 n.ºs 3, 4 e 5 (vigor 2021-09-11). The request is duly instructed only with
the documents of the specific regimes (DIA / licença ambiental, or the EIA / LA request if started simultaneously;
binding waste opinion; wastewater discharge request; other elements) and the location-certificate request. -/
def duelyInstructed (r : Request) : Bool :=
  (!r.aiaOrEnvLicence || r.hasDIAorEnvLicence || (r.simultaneousStart && r.hasEIAorLARequest)) &&
  (!r.wasteOpOutside30_2010 || r.hasBindingWasteOpinion) &&
  (!r.dischargesWastewater || r.hasDischargeRequest) &&
  r.otherElementsOk &&
  (!r.needsLocationAuth || r.hasLocationCertRequest)

/-- Source: DLR 5/2012/A [decreto] art. 7 n.º 6 (vigor 2021-09-11). The licensing entity must forward the project
for opinions within 10 working days. -/
def forwardingOnTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 10)

inductive OpinionStatus
  | explicit (favourable : Bool)
  | tacitApproval
  | pending
  | governedElsewhere
  deriving DecidableEq, Repr

/-- Source: DLR 5/2012/A [decreto] art. 7 n.º 7 (vigor 2021-09-11). Consulted entities have 20 working days; silence
is tacit approval, except for AIA / licença ambiental projects, whose deadline is that of DLR 30/2010/A
(`otherDeadline`, a parameter). -/
def opinionStatus (aiaOrEnvLicence : Bool) (otherDeadline workingDays : Nat) (issued : Option Bool) :
    OpinionStatus :=
  match issued with
  | some f => .explicit f
  | none =>
    if aiaOrEnvLicence then (if workingDays > otherDeadline then .governedElsewhere else .pending)
    else if workingDays > 20 then .tacitApproval else .pending

/-- Source: DLR 5/2012/A [decreto] art. 7 n.º 9 (vigor 2021-09-11). Validity of the licence in months from issue:
two years plus one year per renewal, at most three renewals; beyond that only by prorrogação for reasons not
imputable to the industrial (`extensionMonths`, which the text does not bound). `none` = renewals over the cap. -/
def licenceValidityMonths (renewals : Nat) (notImputable : Bool) (extensionMonths : Nat) : Option Nat :=
  if renewals ≤ 3 then some (24 + 12 * renewals + (if notImputable then extensionMonths else 0)) else none

/-- Without a prorrogação the licence lasts at most five years. -/
theorem licence_max_five_years (r e : Nat) (v : Nat) (h : licenceValidityMonths r false e = some v) :
    v ≤ 60 := by
  unfold licenceValidityMonths at h
  split at h
  · simp at h; omega
  · simp at h

/-! ## Art. 13 — precautionary measures -/

/-- Source: DLR 5/2012/A [decreto] art. 13 (vigor 1900-01-01). Suspension, preventive closure or seizure by sealing
is lawful only on grave danger to public health, safety, workplace hygiene and safety or the environment, and for at
most four months. -/
def precautionaryMeasureLawful (graveDanger : Bool) (months : Nat) : Bool :=
  graveDanger && decide (months ≤ 4)

/-! ## Art. 16 — coimas -/

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Source: DLR 5/2012/A [decreto] art. 16 n.º 1 (vigor 1900-01-01). Base minimum: 250 € (singular), 500 €
(colectiva). -/
def baseMin : Person → Cents
  | .singular => 25000
  | .colectiva => 50000

/-- Source: DLR 5/2012/A [decreto] art. 16 n.º 1 (vigor 1900-01-01). Maximum: 10 000 € (singular), 45 000 €
(colectiva). -/
def coimaMax : Person → Cents
  | .singular => 1000000
  | .colectiva => 4500000

/-- Source: DLR 5/2012/A [decreto] art. 16 n.º 2 (vigor 1900-01-01). Minimum doubled for the infractions of n.º 1 a)
(installation/alteration without request or licence) or on reincidence. -/
def coimaMin (p : Person) (alineaA reincidence : Bool) : Cents :=
  if alineaA || reincidence then 2 * baseMin p else baseMin p

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). When the law does not distinguish dolo from
negligence as to the maximum, negligence is punished up to half of it (art. 16 n.º 3 makes negligence punishable
without its own frame). -/
def negligentMax (p : Person) : Cents := coimaMax p / 2

/-- Source: DLR 5/2012/A [decreto] art. 16 n.ºs 1-3 (vigor 1900-01-01). A coima `c` is within the frame, unless a
harsher sanctioning regime of a specific diploma applies (then this frame is displaced: `none`). -/
def coimaInFrame (harsherRegime : Bool) (p : Person) (alineaA reincidence negligent : Bool) (c : Cents) :
    Option Bool :=
  if harsherRegime then none
  else some (decide (coimaMin p alineaA reincidence ≤ c ∧ c ≤ (if negligent then negligentMax p else coimaMax p)))

/-- Every combination yields a non-empty frame, even with the doubled minimum and the halved negligence maximum. -/
theorem coima_frames_nonempty (p : Person) (a r n : Bool) :
    coimaMin p a r ≤ (if n then negligentMax p else coimaMax p) := by
  cases p <;> cases a <;> cases r <;> cases n <;> decide

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). RGCO default maximum for natural persons,
3 740,98 €. -/
def rgcoMaxNat : Cents := 374098
/-- Source: DL 433/1982 [corpo] art. 17 n.º 2 (vigor 2002-01-01). RGCO default maximum for legal persons,
44 891,81 €. -/
def rgcoMaxLeg : Cents := 4489181

/-- Both maxima of art. 16 exceed the RGCO defaults (permitted by "Se o contrário não resultar de lei"). -/
theorem art16_above_rgco : coimaMax .singular > rgcoMaxNat ∧ coimaMax .colectiva > rgcoMaxLeg := by decide

/-! ## Art. 17 — accessory sanctions -/

inductive Accessory | lossOfEquipment | noSubsidies | noPublicProcurement | noFairs | licenceSuspension | closure
  deriving DecidableEq, Repr

/-- Source: DLR 5/2012/A [decreto] art. 17 n.º 2 (vigor 1900-01-01). Maximum duration in years from the condemnatory
decision: two years for b)–e); no cap stated for a) (loss) and f) (closure). -/
def accessoryCapYears : Accessory → Option Nat
  | .noSubsidies | .noPublicProcurement | .noFairs | .licenceSuspension => some 2
  | .lossOfEquipment | .closure => none

/-- Source: DL 433/1982 [corpo] art. 21 n.º 2 (vigor 1995-10-01). RGCO caps its accessory sanctions b)–g), closure of
an establishment (its f)) included, at two years from the definitive decision. -/
def rgcoAccessoryCapYears : Accessory → Option Nat
  | .lossOfEquipment => none
  | _ => some 2

/-- Source: DLR 5/2012/A [decreto] art. 17 n.º 3 (vigor 1900-01-01). Restart of the activity (after closure or
suspension) depends on compliance with art. 9 n.º 1. -/
def mayRestart (compliesArt9n1 : Bool) : Bool := compliesArt9n1

/-- The two texts agree except on closure, which only the RGCO caps. -/
theorem encerramento_readings_differ (s : Accessory) :
    accessoryCapYears s ≠ rgcoAccessoryCapYears s ↔ s = .closure := by
  cases s <;> decide

/-! ## Art. 19 — destination of coima revenue -/

/-- Source: DLR 5/2012/A [decreto] art. 19 n.ºs 1-2 (vigor 1900-01-01). Share of a coima `c` going to the entity that
drew up the auto de notícia, when it is not the regional administration: 10 % (rounded down to the cent). -/
def entityShare (nonRegionalAuto : Bool) (c : Cents) : Cents :=
  if nonRegionalAuto then c / 10 else 0

/-- Source: DLR 5/2012/A [decreto] art. 19 n.º 1 (vigor 1900-01-01). The rest is own revenue of the Region. -/
def regionShare (nonRegionalAuto : Bool) (c : Cents) : Cents := c - entityShare nonRegionalAuto c

theorem revenue_split_exact (b : Bool) (c : Cents) : regionShare b c + entityShare b c = c := by
  unfold regionShare; simp only [Cents] at *; omega

/-! ## Art. 20 — fees and control expenses -/

/-- Source: DLR 5/2012/A [decreto] art. 20 n.º 3 (vigor 2021-09-11). Five-year fee exemption counted from publication
(2012-01-17): requests dated before 2017-01-17. -/
def feeExempt (requestDate : Date) : Bool := decide (requestDate.key < Date.key ⟨2017, 1, 17⟩)

/-- Source: DLR 5/2012/A [decreto] art. 20 n.ºs 1-3 (vigor 2021-09-11). Fee owed by the industrial on requesting the
vistoria for the operating licence; amount `portariaFee` fixed by joint portaria. -/
def vistoriaFee (portariaFee : Cents) (requestDate : Date) : Cents :=
  if feeExempt requestDate then 0 else portariaFee

/-- The exemption of art. 20 n.º 3 is spent: no request dated at or after the snapshot is exempt. -/
theorem fee_exemption_spent (d : Date) (h : Date.key snapshot ≤ d.key) : feeExempt d = false := by
  unfold feeExempt; simp [Date.key, snapshot] at *; omega

inductive Payer | promoter | industrial
  deriving DecidableEq, Repr

/-- Source: DLR 5/2012/A [decreto] art. 20 n.º 4 (vigor 2021-09-11). Sampling, tests, other assessments and expert
services are borne by whoever promoted them, unless they derive from legal obligations or non-compliance with
mandatory technical prescriptions is found, in which case the industrial pays. -/
def controlExpensePayer (legalObligation nonCompliance : Bool) : Payer :=
  if legalObligation || nonCompliance then .industrial else .promoter

/-- Source: DLR 5/2012/A [decreto] art. 20 n.º 5 (vigor 2021-09-11). Cutting and restoring electricity, water or
communications is always borne by the industrial. -/
def supplyCutPayer : Payer := .industrial

end Law.Acts.DLR_5_2012_A.P007
