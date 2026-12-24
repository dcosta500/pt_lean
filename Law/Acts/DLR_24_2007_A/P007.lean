import Law.Common
import Law.Prazos.Auxiliares

/-!
# DLR 24/2007/A (Azores beekeeping regime), batch 007: registration, apiary density, sanitary programme,
# controlled zones, contra-ordenações, accessory sanctions, exclusion from benefits

## Articles formalized
DLR 24/2007/A [decreto] arts. 4 (beekeeper registration, stock declaration, 10-day alteration deadline),
5 (registration of wax traders, 30-day transitional period), 7 (apiary density: 1–25 colonies, colony counting,
250 m spacing, three-apiary limit), 11 (60-day deadline for analysis results, immediate notice of disease),
13 (recognition of a controlled zone: 60 % thresholds, 5 + 20 working-day deadlines), 14 (obligations in
controlled zones, 3-year retention), 20 (coima frame 100 € – 3 740 € / 44 890 €), 21 (accessory sanctions, 2-year
cap), 25 (one-year exclusion from benefits).
Art. 22 (competence to instruct and decide) is triaged as organisational.

## Modelling choices and readings
* Day deadlines are computed on `Date.toDays`. Art. 13's "dias úteis" are Monday–Friday days that are not in a
  `holiday` predicate supplied by the caller (the act gives no holiday list); a period "a contar de" a date counts
  the working days strictly after it.
* Art. 4 n.º 5 and art. 11 n.º 2: "no prazo máximo de N dias após" read as: the act is on time iff it happens no
  later than the N-th calendar day after the trigger.
* Art. 5 n.º 3: the act entered into force "no dia imediato ao da sua publicação" (art. 26); publication
  2007-11-07 (DR header), so entry into force 2007-11-08. "30 dias, contados a partir do dia de entrada em vigor"
  admits two readings: the entry day is day 1 (last day 2007-12-07, `art5_deadline_inclusive`) or the count starts
  the next day (last day 2007-12-08). They differ by exactly one day (`art5_readings_differ`). The rule is
  transitional and long spent; formalized because it is computable.
* Art. 7 n.º 3 a): "cada núcleo ou cortiço equivale a 0,5 colónia, sendo o total arredondado para o número
  imediatamente superior" read as rounding *up* (ceiling) of the half-units only when the total is fractional
  (`colonyCount`). The literal "imediatamente superior" applied to a whole total (e.g. 2 núcleos = 1,0) would add one
  more; the two readings differ exactly when the number of núcleos/cortiços is even and positive
  (`art7_rounding_readings_differ_iff`). Nucléolos are an input that is ignored (n.º 3 b)).
* Art. 7 n.º 2: the exception lifts the whole of n.º 1 (minimum and maximum) for apiaries in crops or
  incenso-dominated areas during flowering; the "relação direta" with area/capacity/objective is a `Bool` judgment.
* Art. 7 n.º 4: an autoconsumo apiary is exempt from the 250 m spacing but has at most two colonies.
* Art. 7 n.º 6: the table of anexo IV-A is "(ver documento original)" in the DB; it is a parameter
  (`AnnexIVA`) consulted only from the third apiary on, for beekeepers with more than 25 colonies.
* Art. 13 n.º 2: "igual ou superior a 60 % dos registados" and "pelo menos 60 % do total das colmeias" are two
  alternative thresholds, computed exactly in integers. The request is presented at the island service, so its
  receipt and "data do pedido" coincide; the decision period (20 working days) therefore includes the forwarding
  period (5 working days).
* Art. 20: one frame for every alínea (min 100 €, max 3 740 € natural / 44 890 € legal person). N.º 2 makes
  negligence punishable without its own maximum; RGCO art. 17 n.º 4 (read from the DB, defined locally) then halves
  the maximum (`art20_negligence_max`).
* Art. 21 n.º 2: "duração máxima de dois anos a contar da data da decisão condenatória definitiva" — the end date
  must not be after the same calendar day two years later; alínea a) (perda) has no duration.
* Art. 25 n.º 1: exclusion for one year from the date the facts were verified, read as the half-open window
  [v, same day one year later). N.º 2 (obstruction of inspection) triggers the same exclusion on its own.

## Findings
None.

## Notes (not findings)
* Art. 20 o) and p) describe the same conduct (unauthorised introduction into controlled zones), one under the
  veterinary directorate (art. 14 n.º 3) and one under the former "direcção regional ... desenvolvimento agrário";
  same frame, so the overlap changes nothing (`art20_o_p_same_frame`). Alínea n) still names the former
  directorate.
* Art. 20's maxima (3 740 € / 44 890 €) sit just below the RGCO art. 17 defaults (3 740,98 € / 44 891,81 €), and its
  minimum is above the RGCO 3,74 € (`art20_within_rgco17`); that is allowed ("se o contrário não resultar de lei").
* Art. 4 n.º 8 (proof of origin of the stock) and art. 11 n.º 2 carry no coima in art. 20.
* Art. 4 n.º 4 and art. 5 n.º 4 are revoked; art. 20 does not refer to them.

## Left out
Art. 4 n.ºs 2, 3, 7 (form, period set by despacho, who may do the paperwork), art. 11 n.ºs 1, 4 (content of the
programme and report), art. 14 n.º 1 d)–e) (periodicity set by the authority: `Bool` inputs), art. 25 n.º 3
(conditions set by despacho).
-/

namespace Law.Acts.DLR_24_2007_A.P007

open Law
open Law.Prazos (dentroDeUteis)

/-- Calendar days between two dates (0 if `b` is before `a`). -/
def daysBetween (a b : Date) : Nat := b.toDays - a.toDays

/-! ### Art. 4 — beekeeper registration and declarations -/

/-- Source: DLR 24/2007/A [decreto] art. 4 n.º 5 (vigor 2022-08-18). Maximum days to declare a change to the
registration or to the stock declaration. -/
def art4_alterationDays : Nat := 10

/-- Facts about one beekeeper relevant to art. 4. -/
structure Beekeeper where
  registeredBeforeActivity : Bool     -- n.º 1: registo prévio
  annualStockDeclared : Bool          -- n.º 3: declaração anual de existências
  numberPostedVisibly : Bool          -- n.º 6: número de registo aposto, legível à distância de segurança
  originProven : Bool                 -- n.º 8: origem do efetivo comprovada

/-- Source: DLR 24/2007/A [decreto] art. 4 n.º 5 (vigor 2022-08-18). A change occurred on `occ` and declared on
`decl` is declared in time iff no later than 10 days after it. -/
def art4_alterationOnTime (occ decl : Date) : Prop :=
  decl.toDays ≤ occ.toDays + art4_alterationDays

instance (o d : Date) : Decidable (art4_alterationOnTime o d) := by
  unfold art4_alterationOnTime; infer_instance

/-- Source: DLR 24/2007/A [decreto] art. 4 n.ºs 1, 3, 5, 6, 8 (vigor 2022-08-18). The beekeeper complies with
art. 4: prior registration, annual stock declaration, every change declared within 10 days, registration number
posted, origin of the stock proven. -/
def art4_compliant (b : Beekeeper) (changes : List (Date × Date)) : Prop :=
  b.registeredBeforeActivity = true ∧ b.annualStockDeclared = true ∧ b.numberPostedVisibly = true ∧
  b.originProven = true ∧ ∀ c ∈ changes, art4_alterationOnTime c.1 c.2

/-! ### Art. 5 — registration of wax traders -/

/-- Source: DLR 24/2007/A [decreto] art. 26 (vigor 1900-01-01). Entry into force: the day after publication
(DR n.º 214/2007, 2007-11-07). -/
def entryIntoForce : Date := ⟨2007, 11, 8⟩

/-- Source: DLR 24/2007/A [decreto] art. 5 n.º 3 (vigor 2022-08-18). Transitional period for traders already
active. -/
def art5_transitionalDays : Nat := 30

/-- Source: DLR 24/2007/A [decreto] art. 5 n.º 3 (vigor 2022-08-18). Last day of the transitional period when
the entry-into-force day counts as day 1 (`inclusive = true`) or when the count starts the next day. -/
def art5_lastDay (inclusive : Bool) : Date :=
  entryIntoForce.addDays (if inclusive then art5_transitionalDays - 1 else art5_transitionalDays)

/-- Source: DLR 24/2007/A [decreto] art. 5 n.ºs 1–3 (vigor 2022-08-18). A wax trader operating in the Azores is
in order iff registered before starting, or — if already active at entry into force — registered by the last day
of the 30-day period. -/
def art5_traderInOrder (inclusive : Bool) (start : Date) (registration : Option Date) : Prop :=
  match registration with
  | none => False
  | some r =>
    if start < entryIntoForce then r.toDays ≤ (art5_lastDay inclusive).toDays
    else r.toDays ≤ start.toDays

theorem art5_deadline_inclusive : art5_lastDay true = ⟨2007, 12, 7⟩ := by decide +kernel

theorem art5_readings_differ :
    art5_lastDay false = ⟨2007, 12, 8⟩ ∧
    (art5_lastDay false).toDays = (art5_lastDay true).toDays + 1 := by decide +kernel

/-! ### Art. 7 — density of apiaries -/

/-- Source: DLR 24/2007/A [decreto] art. 7 n.º 1 (vigor 2022-08-18). Minimum colonies per apiary. -/
def art7_minColonies : Nat := 1
/-- Source: DLR 24/2007/A [decreto] art. 7 n.º 1 (vigor 2022-08-18). Maximum colonies per apiary. -/
def art7_maxColonies : Nat := 25
/-- Source: DLR 24/2007/A [decreto] art. 7 n.º 4 (vigor 2022-08-18). Minimum distance between apiaries (m). -/
def art7_minDistance : Nat := 250
/-- Source: DLR 24/2007/A [decreto] art. 7 n.º 4 (vigor 2022-08-18). Maximum colonies of an autoconsumo
apiary. -/
def art7_autoconsumoMax : Nat := 2

/-- Contents of one apiary. -/
structure Apiary where
  colonies : Nat         -- full colonies (colmeias)
  halfUnits : Nat        -- núcleos and cortiços
  nucleolos : Nat        -- not counted
  autoconsumo : Bool
  floweringException : Bool   -- n.º 2: in crops / incenso areas, during flowering
  proportionate : Bool        -- n.º 2: number in direct relation to area, capacity, objective (judgment)

/-- Source: DLR 24/2007/A [decreto] art. 7 n.º 3 a)–b) (vigor 2022-08-18). Colony count: núcleos/cortiços
are 0,5 each, a fractional total rounded up; nucléolos are not counted. -/
def colonyCount (a : Apiary) : Nat := a.colonies + (a.halfUnits + 1) / 2

/-- Literal alternative: "arredondado para o número imediatamente superior" always moves to the next integer
when there is any núcleo or cortiço, even if the total is whole. -/
def colonyCountLiteral (a : Apiary) : Nat :=
  if a.halfUnits = 0 then a.colonies else a.colonies + a.halfUnits / 2 + 1

theorem art7_rounding_readings_differ_iff (a : Apiary) :
    colonyCount a ≠ colonyCountLiteral a ↔ (a.halfUnits % 2 = 0 ∧ a.halfUnits > 0) := by
  unfold colonyCount colonyCountLiteral
  split <;> omega

/-- Source: DLR 24/2007/A [decreto] art. 7 n.ºs 1, 2, 4 (vigor 2022-08-18). The size of one apiary is lawful:
autoconsumo apiaries at most 2 colonies; apiaries under the flowering exception proportionate; otherwise 1–25. -/
def art7_apiarySizeOk (a : Apiary) : Prop :=
  if a.floweringException then a.proportionate = true
  else art7_minColonies ≤ colonyCount a ∧ colonyCount a ≤ art7_maxColonies ∧
    (a.autoconsumo = true → colonyCount a ≤ art7_autoconsumoMax)

instance (a : Apiary) : Decidable (art7_apiarySizeOk a) := by
  unfold art7_apiarySizeOk; infer_instance

/-- Source: DLR 24/2007/A [decreto] art. 7 n.º 4 (vigor 2022-08-18). Two apiaries at distance `d` metres are
lawfully spaced iff `d ≥ 250`, unless one of them is exclusively for autoconsumo. -/
def art7_spacingOk (a b : Apiary) (d : Nat) : Prop :=
  a.autoconsumo = true ∨ b.autoconsumo = true ∨ art7_minDistance ≤ d

/-- Anexo IV-A (missing from the DB): may a beekeeper with `total` colonies hold `n` apiaries? -/
abbrev AnnexIVA := Nat → Nat → Bool

/-- Source: DLR 24/2007/A [decreto] art. 7 n.ºs 5–6 (vigor 2022-08-18). Number of apiaries of one beekeeper on
one island: with ≤ 25 colonies at most three, the third only with ≥ 15 colonies; with more, from the third
apiary on, the anexo IV-A table decides. -/
def art7_apiaryCountOk (annex : AnnexIVA) (total apiaries : Nat) : Prop :=
  if total ≤ 25 then apiaries ≤ 3 ∧ (apiaries = 3 → 15 ≤ total)
  else apiaries < 3 ∨ annex total apiaries = true

/-- One núcleo alone is a lawful (ordinary) apiary: it counts as one colony. -/
theorem art7_single_nucleo_ok :
    art7_apiarySizeOk ⟨0, 1, 0, false, false, false⟩ := by decide

/-- 25 colonies plus one núcleo exceed the per-apiary maximum. -/
theorem art7_25_plus_nucleo_over :
    ¬ art7_apiarySizeOk ⟨25, 1, 0, false, false, false⟩ := by decide

/-- A beekeeper with at most 25 colonies and three apiaries on an island has at least 15 colonies, whatever the
annex says; and never more than three apiaries. -/
theorem art7_small_beekeeper (annex : AnnexIVA) (total n : Nat) (h : total ≤ 25)
    (ok : art7_apiaryCountOk annex total n) : n ≤ 3 ∧ (n = 3 → 15 ≤ total) := by
  unfold art7_apiaryCountOk at ok; simp [h] at ok; exact ok

/-! ### Art. 11 — sanitary programme -/

/-- Source: DLR 24/2007/A [decreto] art. 11 n.º 2 (vigor 2022-08-18). Maximum days from sampling to communication
of analysis results. -/
def art11_resultDays : Nat := 60

/-- Source: DLR 24/2007/A [decreto] art. 11 n.ºs 2–3 (vigor 2022-08-18). Communication of results is timely:
within 60 days of sampling; immediately (`immediate`) if an anexo I disease is detected. E-mail is only a
preference and is not a condition. -/
def art11_communicationOk (sampled communicated : Date) (diseaseDetected immediate : Bool) : Prop :=
  communicated.toDays ≤ sampled.toDays + art11_resultDays ∧ (diseaseDetected = true → immediate = true)

/-! ### Art. 13 — recognition of a controlled zone -/

/-- Source: DLR 24/2007/A [decreto] art. 13 n.º 2 (vigor 2022-08-18). Representativeness threshold, percent. -/
def art13_thresholdPct : Nat := 60

/-- Source: DLR 24/2007/A [decreto] art. 13 n.º 2 (vigor 2022-08-18). A legally constituted beekeepers'
organisation may apply for an island iff its members are ≥ 60 % of the island's registered beekeepers or hold
≥ 60 % of its hives. -/
def art13_mayApply (legallyConstituted : Bool) (members registered memberHives totalHives : Nat) : Prop :=
  legallyConstituted = true ∧
  (100 * members ≥ art13_thresholdPct * registered ∨ 100 * memberHives ≥ art13_thresholdPct * totalHives)

instance (l : Bool) (a b c d : Nat) : Decidable (art13_mayApply l a b c d) := by
  unfold art13_mayApply; infer_instance

/-- The hive route lets a small minority of beekeepers apply: 1 of 10 beekeepers holding 60 % of the hives. -/
theorem art13_minority_by_hives : art13_mayApply true 1 10 60 100 := by decide

/-- A working day: Monday–Friday and not a holiday. -/
def isWorkingDay (holiday : Nat → Bool) (n : Nat) : Bool := (n + 2) % 7 < 5 && !holiday n

/-- Source: DLR 24/2007/A [decreto] art. 13 n.º 4 (vigor 2022-08-18). Working days for the island service to
forward the request (from receipt). -/
def art13_forwardDays : Nat := 5
/-- Source: DLR 24/2007/A [decreto] art. 13 n.º 4 (vigor 2022-08-18). Working days for the decision (from the
date of the request). -/
def art13_decisionDays : Nat := 20

/-- Source: DLR 24/2007/A [decreto] art. 13 n.ºs 3–4 (vigor 2022-08-18). The procedure kept its deadlines: the
request carried the calendared proposal, was forwarded within 5 working days of receipt and decided within 20
working days of the request (receipt = request date, since it is filed at the island service). -/
def requestTimely13 (holiday : Nat → Bool) (hasProposal : Bool)
    (request forwarded decided : Date) : Prop :=
  hasProposal = true ∧ request ≤ forwarded ∧ forwarded ≤ decided ∧
  dentroDeUteis (isWorkingDay holiday) request.toDays art13_forwardDays forwarded.toDays = true ∧
  dentroDeUteis (isWorkingDay holiday) request.toDays art13_decisionDays decided.toDays = true

/-- Requested on Friday, 9 January 2026: the five working days end on Friday the 16th, and the
request forwarded on Saturday is late. -/
example : requestTimely13 (fun _ => false) true ⟨2026, 1, 9⟩ ⟨2026, 1, 16⟩ ⟨2026, 1, 20⟩ ∧
    ¬ requestTimely13 (fun _ => false) true ⟨2026, 1, 9⟩ ⟨2026, 1, 17⟩ ⟨2026, 1, 20⟩ := by
  unfold requestTimely13
  decide +kernel

/-! ### Art. 14 — obligations in controlled zones -/

/-- Source: DLR 24/2007/A [decreto] art. 14 n.º 1 c) (vigor 2022-08-18). Minimum retention period of the
sanitary record and apiary bulletin, in years. -/
def art14_retentionYears : Nat := 3

/-- Same calendar day `k` years later. -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DLR 24/2007/A [decreto] art. 14 n.ºs 1–3 (vigor 2022-08-18). A beekeeper with an apiary in a
controlled zone complies: record and bulletin kept, available for at least 3 years from `entry` (kept until
`keptUntil`), diagnosis and control measures followed, and any introduction into the zone previously authorised. -/
def art14_compliant (recordKept bulletinKept diagnosisDone controlApplied : Bool)
    (entry keptUntil : Date) (introductions authorised : Bool) : Prop :=
  recordKept = true ∧ bulletinKept = true ∧ diagnosisDone = true ∧ controlApplied = true ∧
  plusYears entry art14_retentionYears ≤ keptUntil ∧ (introductions = true → authorised = true)

/-! ### Art. 20 — contra-ordenações -/

/-- Source: DLR 24/2007/A [decreto] art. 20 n.º 1 (vigor 2022-08-18). Minimum coima, cents. -/
def art20_min : Cents := 10000
/-- Source: DLR 24/2007/A [decreto] art. 20 n.º 1 (vigor 2022-08-18). Maximum coima, natural person, cents. -/
def art20_maxNatural : Cents := 374000
/-- Source: DLR 24/2007/A [decreto] art. 20 n.º 1 (vigor 2022-08-18). Maximum coima, legal person, cents. -/
def art20_maxLegal : Cents := 4489000

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). RGCO default minimum and maximum, natural
person (cents). -/
def rgco17_minNatural : Cents := 374
/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). RGCO default maximum, natural person. -/
def rgco17_maxNatural : Cents := 374098
/-- Source: DL 433/1982 [corpo] art. 17 n.º 2 (vigor 2002-01-01). RGCO default maximum, legal person. -/
def rgco17_maxLegal : Cents := 4489181

/-- The offences of art. 20 n.º 1 (alínea m) revoked). -/
inductive Offence
  | a_art3 | b_art4n1 | c_art4n3 | d_art4n5 | e_art4n6 | f_art5n1 | g_art5An1 | h_art6 | i_art7 | j_art9n1
  | k_art10 | l_art10n2n3 | n_welfare | o_art14n3 | p_controlledZoneOld | q_annexIV | r_art15BC | s_art15D
  | t_art15An1a | u_art15An1 | v_art15An2
  deriving DecidableEq, Repr

/-- Source: DLR 24/2007/A [decreto] art. 20 n.ºs 1–2 (vigor 2022-08-18) and DL 433/1982 [corpo] art. 17 n.º 4
(vigor 2002-01-01). Frame (min, max) in cents for any art. 20 offence: one frame for all alíneas; negligence
(punishable, n.º 2) without its own maximum is capped at half the maximum (RGCO art. 17 n.º 4). -/
def art20_frame (_o : Offence) (legalPerson negligent : Bool) : Cents × Cents :=
  let mx := if legalPerson then art20_maxLegal else art20_maxNatural
  (art20_min, if negligent then mx / 2 else mx)

/-- Source: DLR 24/2007/A [decreto] art. 20 n.º 1 (vigor 2022-08-18). A coima is lawful iff within the frame. -/
def art20_lawful (o : Offence) (legalPerson negligent : Bool) (c : Cents) : Prop :=
  (art20_frame o legalPerson negligent).1 ≤ c ∧ c ≤ (art20_frame o legalPerson negligent).2

theorem art20_negligence_max :
    (art20_frame .a_art3 false true).2 = 187000 ∧ (art20_frame .a_art3 true true).2 = 2244500 := by decide

/-- Every frame (including the negligence ones) is non-empty. -/
theorem art20_frames_nonempty (o : Offence) (l n : Bool) :
    (art20_frame o l n).1 ≤ (art20_frame o l n).2 := by
  unfold art20_frame; cases l <;> cases n <;> decide

/-- The regional frame lies within the RGCO art. 17 defaults: higher minimum, maxima slightly lower. -/
theorem art20_within_rgco17 :
    rgco17_minNatural < art20_min ∧ art20_maxNatural < rgco17_maxNatural ∧ art20_maxLegal < rgco17_maxLegal ∧
    rgco17_maxNatural - art20_maxNatural = 98 ∧ rgco17_maxLegal - art20_maxLegal = 181 := by decide

/-- Alíneas o) and p) overlap, but carry the same frame. -/
theorem art20_o_p_same_frame (l n : Bool) :
    art20_frame .o_art14n3 l n = art20_frame .p_controlledZoneOld l n := rfl

/-! ### Art. 21 — accessory sanctions -/

/-- The accessory sanctions of art. 21 n.º 1 a)–f). -/
inductive Accessory
  | a_loss | b_interdiction | c_subsidy | d_fairs | e_closure | f_suspension
  deriving DecidableEq, Repr

/-- Source: DLR 24/2007/A [decreto] art. 21 n.º 2 (vigor 1900-01-01). Maximum duration in years of the sanctions
b)–f). -/
def art21_maxYears : Nat := 2

/-- Source: DLR 24/2007/A [decreto] art. 21 n.ºs 1–2 (vigor 1900-01-01). An accessory sanction is lawful: applied
together with a coima, justified by gravity and culpability (judgment), and — for b) to f) — ending no later than
two years after the final conviction. -/
def art21_lawful (s : Accessory) (withCoima justified : Bool) (finalDecision endDate : Date) : Prop :=
  withCoima = true ∧ justified = true ∧
  (s ≠ .a_loss → endDate ≤ plusYears finalDecision art21_maxYears)

/-! ### Art. 25 — exclusion from benefits -/

/-- Source: DLR 24/2007/A [decreto] art. 25 n.ºs 1–2 (vigor 2022-08-18). On date `t`, a beekeeper whose infraction
of the act, or obstruction of inspection, was verified on `v` is excluded from beekeeping support iff
`v ≤ t < v + 1 year`. -/
def art25_excluded (infraction obstruction : Bool) (v t : Date) : Prop :=
  (infraction = true ∨ obstruction = true) ∧ v ≤ t ∧ t < plusYears v 1

/-- Obstruction alone triggers the exclusion, as from the day of verification. -/
theorem art25_obstruction_alone (v : Date) : art25_excluded false true v v := by
  refine ⟨Or.inr rfl, Nat.le_refl _, ?_⟩
  show v.key < (plusYears v 1).key
  unfold Date.key plusYears; simp

end Law.Acts.DLR_24_2007_A.P007
