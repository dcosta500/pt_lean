import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Ambiente

/-!
# DL 75/2015 — Licenciamento Único de Ambiente (LUA): concepts, TUA, TAU, coimas, transition (batch 007)

## Articles formalized ([decreto])
* art. 3 (vigor 2019-08-22): the decidable parts of the concepts — c) ii) "instalação permanente" of an
  aterro (useful life above one year), q) the duration thresholds that make a waste-accumulation surface
  an «instalação de resíduos» (6 months / 1 year / 3 years / no period, with the excavation-void exclusion),
  and n.º 2 (these concepts prevail over the sectoral definitions).
* art. 17 n.º 2 g) (indication that every licence is issued and effective) and n.º 3 (the TUA also titles the
  activity licence when the environmental licensing entity is itself the ECA); n.º 4 (what is averbado).
* art. 18 e)–f): the 48-hour information duty after a breach of a TUA condition, and the duty to interrupt the
  installation on an immediate risk until the measures of e) ii)–iii) are executed and compliance restored.
* art. 19 n.ºs 1 and 6: the TAU is due with the request; 15 % reduction when the request is accompanied by an
  accredited entity, unless a specific regime gives a higher reduction.
* art. 21 n.ºs 1 and 5: breach of art. 18 a), e), f), g), h), m), not covered by another specific regime, is a
  grave environmental contraordenação (frame taken from `Law.Coimas.Ambiente.t15`, Lei 50/2006 art. 22);
  final decisions are communicated to the ECA within 45 business days.
* art. 23 n.ºs 1, 2 and 4: procedures pending on 2015-06-01 (art. 26) stay outside the act; earlier licences
  keep their terms; old fee rules apply until the TAU portaria enters into force.

## Triaged
art. 13 (electronic dossier; content left to portarias), art. 22 (monitoring and three-year review by the
administration) — `organisational`.

## Data taken from outside the batch (read from the DB in this session)
* DL 75/2015 [decreto] art. 26: entry into force on 1 June 2015 (`entryIntoForce`).
* Lei 50/2006 frames: reused from `Law.Coimas.Ambiente` (not restated).

## Modelling choices and readings
* Art. 3 c) ii) and q): «vida útil superior a um ano» and «Mais de seis meses / um ano / três
  anos» are counted between the two dates (`addMonths`, Código Civil art. 279 c)): over the period
  is an end after the corresponding day. Thresholds in months (one year = 12). The five waste
  categories are an enumeration; "categoria A" and "perigosos no plano de gestão" share the no-period branch.
* Art. 18 e) i): hours counted from the moment the breach is verified (the text says "sempre que se verificar");
  this start is an input. Art. 18 f) is encoded as a Bool obligation to keep the installation stopped.
* Art. 19 n.º 6 is read non-cumulatively: the reduction is the larger of 15 % and the specific-regime reduction
  ("sem prejuízo da aplicação de redução superior"). Amounts exact in cents × milli-percent.
* Art. 21 n.º 5: 45 business days counted on an arbitrary calendar (`Law.Prazos.addC` with `Cal.biz`), from the
  day the decision becomes final (the text gives no start; this is an input day number).
* Art. 23 n.º 1: "em curso à data da sua entrada em vigor" read as started strictly before 2015-06-01 and not
  yet decided by then; a procedure started on 2015-06-01 itself falls under the act.

## Findings
none.

## Notes (not findings)
* Art. 21 n.º 1 sanctions only a), e), f), g), h), m) of art. 18: duties b), c), d), i), j), k), l) carry no
  coima under this act (`art21_unsanctioned`), including l) (mandatory financial guarantees of DL 147/2008),
  which is left to that regime. Not an inconsistency: art. 21 is expressly subsidiary.
* Art. 18 f) refers to "subalíneas ii) e iii) do número anterior"; art. 18 has no números, the meaning is
  clearly alínea e) ii)–iii) (drafting slip, encoded as such).
* Art. 3 q) is given "no âmbito do" DL 10/2010; the thresholds are encoded as printed.
* The 90-day regulatory deadlines (art. 13 n.º 3, art. 17 n.º 8, art. 23 n.º 4) bind the Government, run
  from publication (2015-05-11) and carry no consequence; art. 23 n.º 4 makes old fee rules the fallback, encoded.

## Left out
Art. 3 definitions with no decidable element (a)–b), d)–p), r)–dd)); art. 17 n.ºs 1, 5–8 and art. 18 a)–d),
g)–m) (qualitative duties, only as labels for art. 21); art. 19 n.ºs 2–5 (payment channel); art. 21 n.ºs 2–4
(competence of IGAMAOT).
-/

namespace Law.Acts.DL_75_2015.P007

open Law
open Law.Prazos (addMonths)

/-! ## Art. 3 — concepts -/

/-- Source: DL 75/2015 [decreto] art. 3 n.º 1 c) ii) (vigor 2019-08-22). A temporary-storage installation
is a permanent one (hence an aterro) when its useful life, from `lifeStart` to `lifeEnd`, is more
than one year. -/
def permanentInstallation (lifeStart lifeEnd : Date) : Bool :=
  decide (addMonths lifeStart 12 < lifeEnd)

/-- One year to the day is not permanent; one year and twenty days is. -/
example : permanentInstallation ⟨2026, 3, 2⟩ ⟨2027, 3, 2⟩ = false ∧
    permanentInstallation ⟨2026, 3, 2⟩ ⟨2027, 3, 22⟩ = true := by
  decide +kernel

/-- Waste categories distinguished by art. 3 n.º 1 q). -/
inductive WasteCat
  | hazardousUnforeseen   -- i) resíduos perigosos gerados de forma imprevista
  | nonInertNonHazardous  -- ii) resíduos não inertes e não perigosos
  | inertEtc              -- iii) solo não poluído, prospeção não perigosos, turfa, inertes
  | catA                  -- iv) instalações de resíduos da categoria A
  | hazardousInPlan       -- iv) caracterizados como perigosos no plano de gestão de resíduos
  deriving DecidableEq, Repr

/-- Source: DL 75/2015 [decreto] art. 3 n.º 1 q) (vigor 2019-08-22). Minimum duration (months, strict)
for the surface to be an instalação de resíduos; `none` = "sem prazo". -/
def minMonths : WasteCat → Option Nat
  | .hazardousUnforeseen => some 6
  | .nonInertNonHazardous => some 12
  | .inertEtc => some 36
  | .catA => none
  | .hazardousInPlan => none

/-- Source: DL 75/2015 [decreto] art. 3 n.º 1 q) (vigor 2019-08-22). «Instalação de resíduos»:
surface used from `start` to `finish` for the period of i)–iv), excluding excavation voids refilled
with waste for rehabilitation, geomechanical stabilisation or as a requirement of the mining
method. -/
def isWasteFacility (cat : WasteCat) (start finish : Date) (refilledVoid : Bool) : Bool :=
  !refilledVoid &&
  match minMonths cat with
  | none => true
  | some m => decide (addMonths start m < finish)

/-- Source: DL 75/2015 [decreto] art. 3 n.º 2 (vigor 2019-08-22). The act's concepts prevail over the
corresponding definitions of the regimes of art. 2 n.º 2. -/
def prevailingConcept {α : Type} (actConcept : α) (_sectoral : Option α) : α := actConcept

/-- Longer use never removes the qualification (q) is monotone in the duration). -/
theorem wasteFacility_mono (c : WasteCat) (start a b : Date) (v : Bool) (h : a ≤ b)
    (ha : isWasteFacility c start a v = true) : isWasteFacility c start b v = true := by
  unfold isWasteFacility at *
  cases hm : minMonths c with
  | none => simp_all
  | some m =>
    simp_all
    exact Nat.lt_of_lt_of_le ha.2 h

/-- On the day that completes exactly 6 / 12 / 36 months a surface is not yet a waste facility
("mais de"); category A needs no time at all. -/
theorem wasteFacility_boundaries (start : Date) :
    isWasteFacility .hazardousUnforeseen start (addMonths start 6) false = false ∧
    isWasteFacility .nonInertNonHazardous start (addMonths start 12) false = false ∧
    isWasteFacility .inertEtc start (addMonths start 36) false = false ∧
    isWasteFacility .catA start start false = true := by
  have h (d : Date) : decide (d < d) = false := decide_eq_false (Nat.lt_irrefl d.key)
  exact ⟨h _, h _, h _, rfl⟩

/-- Six months and twenty days of hazardous waste are more than six months. -/
example : isWasteFacility .hazardousUnforeseen ⟨2026, 3, 2⟩ ⟨2026, 9, 22⟩ false = true := by
  decide +kernel

theorem addMonths_lt_addMonths (t : Date) {j k : Nat} (h : j < k) :
    addMonths t j < addMonths t k := by
  have hd (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
    unfold Date.daysInMonth
    repeat' split
    all_goals omega
  have := hd (t.y + (t.m - 1 + j) / 12) ((t.m - 1 + j) % 12 + 1)
  show (addMonths t j).key < (addMonths t k).key
  simp only [addMonths, Date.key]
  omega

/-- The thresholds are ordered by hazard: whatever qualifies as inert-type also qualifies as
non-inert, and that as hazardous-unforeseen. -/
theorem wasteFacility_hazard_order (start finish : Date) (v : Bool) :
    (isWasteFacility .inertEtc start finish v = true →
      isWasteFacility .nonInertNonHazardous start finish v = true) ∧
    (isWasteFacility .nonInertNonHazardous start finish v = true →
      isWasteFacility .hazardousUnforeseen start finish v = true) := by
  have h1 := addMonths_lt_addMonths start (show 12 < 36 by decide)
  have h2 := addMonths_lt_addMonths start (show 6 < 12 by decide)
  cases v
  · simp only [isWasteFacility, minMonths, Bool.not_false, Bool.true_and, decide_eq_true_eq]
    exact ⟨Nat.lt_trans h1, Nat.lt_trans h2⟩
  · simp [isWasteFacility]

/-! ## Art. 17 — TUA -/

/-- Status of one licence / prior-control act registered in the TUA. -/
structure Act where
  issued : Bool      -- emitido, expressa ou tacitamente
  effective : Bool   -- eficaz
  deriving DecidableEq, Repr

/-- Source: DL 75/2015 [decreto] art. 17 n.º 2 g) (vigor 1900-01-01). The TUA indicates that every applicable
licence and prior-control act is issued and effective. -/
def allIssuedEffective (acts : List Act) : Bool := acts.all (fun a => a.issued && a.effective)

/-- Source: DL 75/2015 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The TUA also titles the licensing or
authorisation of the activity when the environmental licensing entity is simultaneously the ECA. -/
def tuaTitlesActivity (licensingEntityIsECA : Bool) : Bool := licensingEntityIsECA

/-- Events that are averbados in the TUA. -/
inductive Event
  | modification | suspension | revocation          -- 4 a) administrative acts on issued licences
  | courtNullity | courtAnnulment | courtSuspension -- 4 b) judgments
  | art21Decision                                   -- 4 c)
  | precautionaryMeasure                            -- 4 d)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 75/2015 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Closed list of averbamentos. -/
def averbado : Event → Bool
  | .other => false
  | _ => true

/-! ## Art. 18 — duties after a breach -/

/-- Source: DL 75/2015 [decreto] art. 18 e) i) (vigor 1900-01-01). Informing the coordinating and the
environmental licensing entity within at most 48 hours of the breach being verified (hours). -/
def informedInTime (verifiedAt informedAt : Nat) : Bool :=
  decide (verifiedAt ≤ informedAt ∧ informedAt ≤ verifiedAt + 48)

/-- Source: DL 75/2015 [decreto] art. 18 f) (vigor 1900-01-01). The installation must stay stopped while the
breach poses an immediate risk to people and goods or threatens an immediate significant adverse effect on the
environment, until the measures of e) ii) and iii) are executed and compliance restored. -/
def mustInterrupt (breach immediateRisk significantEnvThreat measuresDone complianceRestored : Bool) : Bool :=
  breach && (immediateRisk || significantEnvThreat) && !(measuresDone && complianceRestored)

/-- Executing the measures alone does not lift the duty: compliance must also be restored. -/
theorem interrupt_needs_both (r e : Bool) (h : r || e) :
    mustInterrupt true r e true false = true ∧ mustInterrupt true r e false true = true ∧
    mustInterrupt true r e true true = false := by
  cases r <;> cases e <;> simp_all [mustInterrupt]

/-! ## Art. 19 — Taxa Ambiental Única -/

/-- Source: DL 75/2015 [decreto] art. 19 n.º 6 (vigor 1900-01-01). Reduction (milli-percent): 15 % when the
request comes with an accredited entity, unless a specific regime gives a higher reduction (`specRed`, which
applies by its own regime in any case). -/
def tauReduction (accredited : Bool) (specRed : Rate) : Rate :=
  if accredited then max 15000 specRed else specRed

/-- Source: DL 75/2015 [decreto] art. 19 n.ºs 1, 6 (vigor 1900-01-01). TAU payable with the request, exact,
in units of 10⁻⁵ cent: base (portaria of n.º 4) × (100 % − reduction). -/
def tauDue (base : Cents) (accredited : Bool) (specRed : Rate) : Int :=
  scaled base (100000 - tauReduction accredited specRed)

/-- With accreditation the TAU never exceeds 85 % of the base. -/
theorem tau_accredited_le85 (base : Cents) (s : Rate) (hb : 0 ≤ base) :
    tauDue base true s ≤ scaled base 85000 := by
  unfold tauDue tauReduction scaled
  simp only [↓reduceIte]
  unfold Rate Cents at *
  have h1 := Int.le_max_left 15000 s
  have : 100000 - max 15000 s ≤ 85000 := by omega
  exact Int.mul_le_mul_of_nonneg_left this hb

/-- Accreditation never raises the fee, and brings nothing once the specific regime already gives ≥ 15 %. -/
theorem tau_accreditation_gain (base : Cents) (s : Rate) (hb : 0 ≤ base) :
    tauDue base true s ≤ tauDue base false s ∧ (15000 ≤ s → tauDue base true s = tauDue base false s) := by
  unfold tauDue tauReduction scaled
  simp only [↓reduceIte, Bool.false_eq_true]
  unfold Rate Cents at *
  have h1 := Int.le_max_right 15000 s
  refine ⟨Int.mul_le_mul_of_nonneg_left (by omega) hb, fun h => ?_⟩
  rw [Int.max_eq_right h]

/-! ## Art. 21 — contraordenações -/

/-- Alíneas of art. 18. -/
inductive Duty | a | b | c | d | e | f | g | h | i | j | k | l | m
  deriving DecidableEq, Repr

/-- Source: DL 75/2015 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Breach of art. 18 a), e), f), g), h), m),
when not provided for in another specific regime, is a grave environmental contraordenação. -/
def art21Offence (dty : Duty) (coveredElsewhere : Bool) : Option Coimas.Ambiente.Grav :=
  if coveredElsewhere then none else
  match dty with
  | .a | .e | .f | .g | .h | .m => some .grave
  | _ => none

/-- Source: DL 75/2015 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Applicable frame (cents) via Lei 50/2006
art. 22 (`Law.Coimas.Ambiente.t15`). -/
def art21Frame (dty : Duty) (coveredElsewhere : Bool) (w : Coimas.Ambiente.Who) (c : Coimas.Ambiente.Cul) :
    Option Coimas.Ambiente.Frame :=
  (art21Offence dty coveredElsewhere).map (fun g => Coimas.Ambiente.t15 g w c)

/-- Duties b), c), d), i), j), k), l) of art. 18 are never sanctioned under art. 21. -/
theorem art21_unsanctioned (dty : Duty) (x : Bool) :
    art21Offence dty x ≠ none ↔ (x = false ∧ dty ∈ [.a, .e, .f, .g, .h, .m]) := by
  cases dty <;> cases x <;> simp [art21Offence]

/-- Range of art. 21 coimas: from 2 000 € (singular, negligence) to 216 000 € (collective, dolo). -/
theorem art21_range (dty : Duty) (w : Coimas.Ambiente.Who) (c : Coimas.Ambiente.Cul) (fr : Coimas.Ambiente.Frame)
    (h : art21Frame dty false w c = some fr) : 200000 ≤ fr.lo ∧ fr.hi ≤ 21600000 := by
  cases dty <;> cases w <;> cases c <;>
    simp [art21Frame, art21Offence, Coimas.Ambiente.t15] at h <;> subst h <;> decide

/-- Source: DL 75/2015 [decreto] art. 21 n.º 5 (vigor 1900-01-01). Last day (day number) for communicating the
final decision to the ECA: 45 business days of calendar `C` after `finalDay`. -/
def art21CommDeadline (C : Prazos.Cal) (finalDay : Nat) : Nat := Prazos.addC C.biz finalDay 45

theorem art21Comm_ge (C : Prazos.Cal) (d : Nat) : d + 45 ≤ art21CommDeadline C d :=
  Prazos.addC_ge _ _ _

/-! ## Art. 23 — transitional rules -/

/-- Source: DL 75/2015 [decreto] art. 26 (vigor 1900-01-01). "entra em vigor no dia 1 de junho de 2015". -/
def entryIntoForce : Date := ⟨2015, 6, 1⟩

/-- Source: DL 75/2015 [decreto] art. 23 n.º 1 (vigor 1900-01-01). The act does not apply to licensing
procedures pending at its entry into force (started before, not decided by then). -/
def actAppliesToProcedure (started : Date) (decided : Option Date) : Bool :=
  if started < entryIntoForce then
    match decided with
    | some dd => decide (dd < entryIntoForce)  -- already closed: question moot, never "em curso"
    | none => false
  else true

/-- Source: DL 75/2015 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Licences issued under earlier law stay in
force in exactly their terms: their conditions are those originally issued. -/
def licenceTerms {α : Type} (issuedUnderOldLaw : Bool) (original underNewAct : α) : α :=
  if issuedUnderOldLaw then original else underNewAct

/-- Fee regime applicable on a date. -/
inductive FeeRegime | previousFees | tau deriving DecidableEq, Repr

/-- Source: DL 75/2015 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Until the TAU portaria (art. 19 n.º 4)
enters into force the current rules on value, payment, collection and allocation of the fees apply.
`portaria = none`: not yet in force. -/
def feeRegime (portaria : Option Date) (t : Date) : FeeRegime :=
  match portaria with
  | some p => if p ≤ t then .tau else .previousFees
  | none => .previousFees

theorem pending_procedure_excluded (s : Date) (hs : s < entryIntoForce) :
    actAppliesToProcedure s none = false := by
  simp [actAppliesToProcedure, hs]

end Law.Acts.DL_75_2015.P007
