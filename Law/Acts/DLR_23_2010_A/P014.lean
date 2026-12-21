import Law.Common
import Law.Coimas.Ambiente

/-!
# DLR 23/2010/A (Azores general noise regulation), articles 46, 48, 54, 57, 58, 60, 61, 68, 71

## Articles formalized
* 46 (valores limite de exposição e valores de acção): the three pairs (L_EX,8h, L_Cpico), the rule that
  hearing-protector attenuation counts for the limit values (n.º 2) but not for the action values (n.º 3), and
  the scope of n.º 4.  `pa_equivalents_round` checks that the Pa equivalents (200 / 140 / 112 Pa) round to the
  stated dB(C) values (reference pressure 20 µPa).
* 48 (avaliação de riscos): when a new assessment is due (n.º 2 triggers, n.º 3 yearly when the upper action
  value is reached or exceeded), and the record requirement (n.º 4).
* 54 (vigilância da saúde): n.º 1 surveillance when the assessment reveals risks, n.º 3 yearly hearing check above
  the upper action values, n.º 4 audiometry every two years above the lower action values.
* 57 (conservação de registos): retention for at least 30 years after the exposure ends; transfer to the
  regional labour inspection when the company ceases activity.
* 58 (derrogações): weekly averaging (n.º 1, subject to 87 dB(A)); the protector derogation of n.º 2 and its
  effect on art. 50 n.º 2 a)–b) and art. 51; the requirements of n.º 3; at most four years, renewable for an equal
  period, if the grounds persist (n.ºs 4–5).
* 60 (medidas cautelares): admissible measures, and the hearing of at least three days "sempre que possível".
* 61 (sanções): the classification of every environmental (n.ºs 1–3) and labour (n.ºs 4–5) offence; n.º 7
  (negligence and attempt punishable); n.º 8 publicity of grave convictions when the coima exceeds half the
  abstract maximum (frames of Lei 50/2006 art. 22, imported from `Law.Coimas.Ambiente`).
* 68 (entidades acreditadas): who may carry out the measurements, incl. the four-year transition (n.º 3).
* 71 (regime transitório): five-year deadline for the municipal noise-reduction plans and their priority
  criterion (more than 5 dB(A) over art. 22), ten-year deadline for airports in operation.

## Modelling choices and readings
* Sound levels in **tenths of a dB** (ℕ).  Exposure for the limit values = measured level minus the protector
  attenuation (art. 46 n.º 2); action values use the unattenuated level (n.º 3).
* Threshold words are kept as written: art. 48 n.º 3 "atingido ou excedido" (≥), art. 50 n.º 2 b) "iguale ou
  ultrapasse" (≥), art. 54 n.ºs 3–4 and art. 50 n.º 2 a) "acima" / "ultrapassado" (>), art. 51 "não superior" (a
  limit is exceeded when >).  `boundary_85` shows the consequence at exactly 85 dB(A).
* Entry into force: art. 74 "no dia imediato ao da sua publicação", publication 2010-06-30 (DB header), hence
  2010-07-01.  Periods "a contar da" entry into force are taken to end on the same calendar day N years later
  (2014-07-01, 2015-07-01, 2020-07-01); the counting rule itself is not stated in the act.
* Art. 48 n.º 3 "a periodicidade mínima da avaliação de riscos é de um ano" is read as "at least once a year".
* Art. 58 n.º 4 "renovada por igual período": the renewal is for the same length as the original authorization;
  the number of renewals is not limited by the text (modelled as a list of periods, each equal to the first).
* Art. 61 n.º 8: "montante máximo da coima abstracta aplicável" is the maximum of the Lei 50/2006 art. 22 frame
  for the cell (person, culpa), optionally modified (parameter `absMax`).
* Judgment facts (risk revealed, "alterações significativas", "danos graves", "sempre que possível", protectors
  aggravating risk) are `Bool` inputs.

## Findings
* `licence_gap_calendar`, `licence_gap_iff`: depends on the reading. Art. 27 n.º 3 (read for this
  purpose) ties a licença especial de ruído «emitida por um período superior a 30 dias» to the 60/55
  dB(A) limits, but by art. 61 n.º 1 c) their violation is an offence «quando a licença especial de
  ruído é emitida por período superior a um mês».
  - «um mês» is a calendar month: a licence of 31 days from 2025-01-01 is bound by the limits of
    n.º 3, yet breaching them is not the c) offence (and not b), which covers only the conditions
    fixed under art. 27 n.º 1);
  - «um mês» is 30 days: the two rules cover the same licences. No defect
    (`licence_no_gap_thirty`).
  No rule of the act says how the month is counted.

## Notes (not findings)
* Art. 61 n.º 1 i)–j) cite "n.º 1" and "n.º 2" of art. 37, which in the DB is a single paragraph; i) already covers
  the only order art. 37 provides, so j) is dead but harmless.
* `mg_never_published`: n.º 8 provides publicity only for *grave* environmental offences (n.º 2), never for the
  muito graves of n.º 3; Lei 50/2006 art. 38 n.º 1 leaves the choice of cases to the law, so this is a policy
  choice, but it is anomalous.  `publicity_above_min`: the minimum grave coima is never published.
* Art. 61 n.ºs 4–5 do not classify art. 53 (information and consultation) nor art. 49 n.º 7 (a permission):
  `art53_unclassified`.  N.º 6 sends the labour offences to the Código do Trabalho general regime (not read).
* Art. 58: the weekly averaging of n.º 1 has no stated authority and no time limit (n.ºs 3–4 refer only to n.º 2);
  n.º 4 limits the "autorização" only, while n.º 5 speaks of renewing the "autorização e … dispensa".
* `limit_exceeded_implies_yearly_check`: exceeding a limit value (even after protectors) always triggers the
  yearly hearing check of art. 54 n.º 3, since attenuation can only lower the effective level.
* Art. 68 n.º 3 reads "entrada vigor" (typo).

## Left out
Art. 48 n.º 1 (the list of aspects to take into account: open-textured checklist), art. 54 n.º 2 and n.º 5
(qualitative), art. 71 n.º 1 (organisational), art. 61 n.º 6 (reference to the Código do Trabalho).
-/

namespace Law.Acts.DLR_23_2010_A.P014

open Law
open Law.Coimas.Ambiente (Grav Who Cul t15)

/-! ## Article 46 — limit and action values -/

/-- Source: DLR 23/2010/A [decreto] art. 46 n.º 1 (vigor 1900-01-01). The three pairs of values, in tenths of
dB: L_EX,8h in dB(A), L_Cpico in dB(C). -/
inductive Level | limit | upperAction | lowerAction
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 46 n.º 1 a)–c) (vigor 1900-01-01). L_EX,8h: 87 / 85 / 80 dB(A). -/
def lex8h : Level → Nat
  | .limit => 870 | .upperAction => 850 | .lowerAction => 800

/-- Source: DLR 23/2010/A [decreto] art. 46 n.º 1 a)–c) (vigor 1900-01-01). L_Cpico: 140 / 137 / 135 dB(C),
"equivalente a 200 Pa / 140 Pa / 112 Pa". Pair (tenths of dB, Pa). -/
def peak : Level → Nat × Nat
  | .limit => (1400, 200) | .upperAction => (1370, 140) | .lowerAction => (1350, 112)

/-- The Pa equivalents round to the stated whole dB(C) (20·log10(p / 20 µPa) within ±0,5 dB), checked as
10^(2L−1) ≤ (p/p₀)^40 < 10^(2L+1) with p/p₀ = 50 000·p. -/
theorem pa_equivalents_round : ∀ l : Level,
    let L := (peak l).1 / 10; let x := (peak l).2 * 50000
    10 ^ (2 * L - 1) ≤ x ^ 40 ∧ x ^ 40 < 10 ^ (2 * L + 1) := by
  intro l
  cases l <;> decide +kernel

/-- A worker's exposure: measured daily personal exposure and peak (tenths of dB), and the attenuation of the
hearing protectors worn (tenths of dB). -/
structure Exposure where
  lex : Nat
  pk : Nat
  attLex : Nat
  attPk : Nat
  deriving Repr

/-- Source: DLR 23/2010/A [decreto] art. 46 n.º 2 (vigor 1900-01-01): for the limit values "é tida em conta a
atenuação do ruído proporcionada pelos protectores auditivos". A limit is exceeded when the effective level is
above it (art. 51 n.º 1 "não superior"). -/
def exceedsLimit (e : Exposure) : Bool :=
  e.lex - e.attLex > lex8h .limit || e.pk - e.attPk > (peak .limit).1

/-- Source: DLR 23/2010/A [decreto] art. 46 n.º 3 (vigor 1900-01-01): for the action values the protectors "não
são tidos em conta". `reaches`: level equal or above (art. 48 n.º 3, art. 50 n.º 2 b)). -/
def reaches (l : Level) (e : Exposure) : Bool := e.lex ≥ lex8h l || e.pk ≥ (peak l).1

/-- Source: DLR 23/2010/A [decreto] art. 46 n.º 3 (vigor 1900-01-01): unattenuated level strictly above an action
value (art. 54 n.ºs 3–4 "acima", art. 50 n.º 2 a) "ultrapassado"). -/
def above (l : Level) (e : Exposure) : Bool := e.lex > lex8h l || e.pk > (peak l).1

/-- Source: DLR 23/2010/A [decreto] art. 46 n.º 4 (vigor 1900-01-01): the values apply in every sector listed
("sectores privado, cooperativo e social, … administração pública central, regional e local, … institutos
públicos …, demais pessoas colectivas de direito público, bem como a trabalhadores por conta própria"). -/
inductive Sector | privado | cooperativo | social | adminCentral | adminRegional | adminLocal
  | institutoPublico | outraPessoaColectivaPublica | contaPropria
  deriving DecidableEq, Repr

def Sector.covered : Sector → Bool := fun _ => true

/-! ## Article 48 — risk assessment -/

/-- Source: DLR 23/2010/A [decreto] art. 48 n.ºs 2–3 (vigor 1900-01-01). A new assessment is due on significant
changes (creation or modification of work posts), when health surveillance shows the need, and — when the upper
action value "seja atingido ou excedido" — at the latest one year after the last one. -/
def assessmentDue (last today : Date) (e : Exposure) (significantChange surveillanceDemands : Bool) : Bool :=
  significantChange || surveillanceDemands ||
    (reaches .upperAction e && decide (Date.mk (last.y + 1) last.m last.d ≤ today))

/-- Source: DLR 23/2010/A [decreto] art. 48 n.º 4 (vigor 1900-01-01): "registada em suporte de papel ou digital". -/
inductive RecordMedium | papel | digital | none
  deriving DecidableEq, Repr

def recordOk : RecordMedium → Bool | .none => false | _ => true

/-! ## Article 54 — health surveillance -/

/-- Source: DLR 23/2010/A [decreto] art. 54 n.º 1 (vigor 1900-01-01): surveillance is owed to workers "em relação
aos quais o resultado da avaliação revele a existência de riscos". -/
def surveillanceOwed (riskRevealed : Bool) : Bool := riskRevealed

/-- Source: DLR 23/2010/A [decreto] art. 54 n.ºs 3–4 (vigor 1900-01-01): above the upper action values, yearly
hearing check and audiometry (12 months); above the lower ones, audiometry "de dois em dois anos" (24 months). -/
def audiometryMonths (e : Exposure) : Option Nat :=
  if above .upperAction e then some 12 else if above .lowerAction e then some 24 else none

/-- At exactly 85 dB(A) (peak below 135 dB(C)): yearly reassessment of art. 48 n.º 3 applies ("atingido"), but the
worker gets only the two-yearly audiometry of art. 54 n.º 4, not the yearly check of n.º 3 ("acima"). -/
theorem boundary_85 :
    let e : Exposure := ⟨850, 1300, 0, 0⟩
    reaches .upperAction e = true ∧ audiometryMonths e = some 24 := by decide

/-- Exceeding a limit value (after attenuation) always means being above the upper action value (unattenuated),
hence the yearly check of art. 54 n.º 3 is owed. -/
theorem limit_exceeded_implies_yearly_check (e : Exposure) (h : exceedsLimit e = true) :
    audiometryMonths e = some 12 := by
  unfold exceedsLimit at h
  have : above .upperAction e = true := by
    simp [above, lex8h, peak] at h ⊢; omega
  simp [audiometryMonths, this]

/-- Higher unattenuated exposure never gives a longer audiometry interval (none counts as longest). -/
theorem audiometry_mono (e f : Exposure) (h1 : e.lex ≤ f.lex) (h2 : e.pk ≤ f.pk) :
    (audiometryMonths e).getD 1000 ≥ (audiometryMonths f).getD 1000 := by
  unfold audiometryMonths above
  simp only [lex8h, peak]
  by_cases a : e.lex > 850 <;> by_cases b : e.pk > 1370 <;> by_cases c : e.lex > 800 <;>
    by_cases d : e.pk > 1350 <;> by_cases a' : f.lex > 850 <;> by_cases b' : f.pk > 1370 <;>
    by_cases c' : f.lex > 800 <;> by_cases d' : f.pk > 1350 <;> simp [a, b, c, d, a', b', c', d'] <;> omega

/-! ## Article 57 — keeping records -/

/-- Source: DLR 23/2010/A [decreto] art. 57 n.º 1 (vigor 1900-01-01): records kept "durante, pelo menos, 30 anos
após ter terminado a exposição". They may be discarded only from the same calendar day 30 years later. -/
def mayDiscard (exposureEnd today : Date) : Bool :=
  decide (Date.mk (exposureEnd.y + 30) exposureEnd.m exposureEnd.d ≤ today)

/-- Source: DLR 23/2010/A [decreto] art. 57 n.º 2 (vigor 1900-01-01): if the company ceases activity the records
go to the regional labour inspection services, which keep them. -/
inductive Keeper | employer | regionalLabourInspection
  deriving DecidableEq, Repr

def keeper (ceased : Bool) : Keeper := if ceased then .regionalLabourInspection else .employer

/-! ## Article 58 — derogations -/

/-- Source: DLR 23/2010/A [decreto] art. 58 n.º 1 (vigor 1900-01-01): weekly average allowed for activities with
significant day-to-day variation, if authorized, the 87 dB(A) limit is not exceeded and adequate measures are
taken. `weeklyEff` is the effective weekly level (tenths of dB(A)). -/
def weeklyAverageAllowed (variesSignificantly authorized measures : Bool) (weeklyEff : Nat) : Bool :=
  variesSignificantly && authorized && measures && weeklyEff ≤ 870

/-- Source: DLR 23/2010/A [decreto] art. 58 n.º 3 (vigor 1900-01-01): the "requerimento fundamentado" must state
the activity, the safety-service manager, the risk-assessment result, the occupational doctor, the health
surveillance data and the reinforcement measures. -/
structure Request where
  activity : Bool
  safetyManager : Bool
  assessmentResult : Bool
  doctor : Bool
  surveillanceData : Bool
  reinforcement : Bool

def Request.complete (r : Request) : Bool :=
  r.activity && r.safetyManager && r.assessmentResult && r.doctor && r.surveillanceData && r.reinforcement

/-- Source: DLR 23/2010/A [decreto] art. 58 n.ºs 2–4 (vigor 1900-01-01): grantable (by the regional labour
inspection) when protectors would aggravate the risk, on a complete request, for "um período não superior a
quatro anos" (48 months). -/
def derogationGrantable (protectorsAggravate : Bool) (r : Request) (months : Nat) : Bool :=
  protectorsAggravate && r.complete && months ≤ 48

/-- Source: DLR 23/2010/A [decreto] art. 58 n.ºs 4–5 (vigor 1900-01-01): renewal "por igual período", if the
employer shows "que se mantém os pressupostos". -/
def renewalOk (original renewal : Nat) (groundsPersist : Bool) : Bool :=
  groundsPersist && renewal == original

/-- Source: DLR 23/2010/A [decreto] art. 58 n.º 2 (vigor 1900-01-01), with art. 50 n.º 2 a)–b) and art. 51 (read):
under the derogation the employer need not make protectors available (above lower action value), nor enforce
their use (upper action value reached), and is dispensed from the art. 51 limit-value measures. -/
structure Duties where
  makeProtectorsAvailable : Bool
  enforceProtectors : Bool
  respectLimit : Bool
  deriving DecidableEq, Repr

def duties (e : Exposure) (derogation : Bool) : Duties :=
  ⟨above .lowerAction e && !derogation, reaches .upperAction e && !derogation, !derogation⟩

/-- With the art. 58 n.º 2 derogation none of the three duties remains, whatever the exposure. -/
theorem derogation_clears (e : Exposure) : duties e true = ⟨false, false, false⟩ := by
  simp [duties]

/-! ## Article 60 — interim measures -/

/-- Source: DLR 23/2010/A [decreto] art. 60 n.º 2 (vigor 1900-01-01): suspension, preventive closure, or seizure of
equipment, "por determinado período de tempo". -/
inductive Measure | suspension | closure | seizure
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 60 n.ºs 1, 3 (vigor 1900-01-01): ordered to avoid serious damage from
activities violating the act; urgent by presumption; the interested party is heard "sempre que possível" with
"prazo não inferior a três dias". -/
def measureLawful (violation seriousDamageRisk hearingPossible : Bool) (hearingDays : Option Nat) : Bool :=
  violation && seriousDamageRisk &&
    (!hearingPossible || match hearingDays with | some d => d ≥ 3 | none => false)

/-! ## Article 61 — sanctions -/

/-- Source: DLR 23/2010/A [decreto] art. 61 n.ºs 1–3 (vigor 1900-01-01): the environmental offences, by paragraph
and letter. -/
inductive EnvOffence
  | n1a | n1b | n1c | n1d | n1e | n1f | n1g | n1h | n1i | n1j
  | n2a | n2b | n2c | n2d | n2e | n2f | n2g | n2h | n2i
  | n3a | n3b
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 61 n.ºs 1–3 (vigor 1900-01-01): n.º 1 "leve", n.º 2 "grave", n.º 3 "muito
grave" (classes of Lei 50/2006). -/
def envClass : EnvOffence → Grav
  | .n1a | .n1b | .n1c | .n1d | .n1e | .n1f | .n1g | .n1h | .n1i | .n1j => .leve
  | .n2a | .n2b | .n2c | .n2d | .n2e | .n2f | .n2g | .n2h | .n2i => .grave
  | .n3a | .n3b => .mg

/-- Source: DLR 23/2010/A [decreto] art. 61 n.º 1 c) (vigor 1900-01-01) and, for comparison, art. 27 n.º 3 (vigor
1900-01-01). Two readings of "um mês". -/
inductive MonthReading | calendar | thirtyDays
  deriving DecidableEq, Repr

/-- Same day next month (day clamped to the month's length). -/
def nextMonth (s : Date) : Date :=
  let (y, m) := if s.m = 12 then (s.y + 1, 1) else (s.y, s.m + 1)
  ⟨y, m, min s.d (Date.daysInMonth y m)⟩

/-- Length in days of the calendar month starting on `s`. -/
def monthSpan (s : Date) : Nat := (nextMonth s).toDays - s.toDays

/-- Source: DLR 23/2010/A [decreto] art. 27 n.º 3 (vigor 1900-01-01): the 60 / 55 dB(A) limits bind a licence
"emitida por um período superior a 30 dias". -/
def n3Binds (days : Nat) : Bool := days > 30

/-- Source: DLR 23/2010/A [decreto] art. 61 n.º 1 c) (vigor 1900-01-01): violating the n.º 3 limits is a leve
offence "quando a licença especial de ruído é emitida por período superior a um mês". -/
def offenceC (r : MonthReading) (start : Date) (days : Nat) (limitsBreached : Bool) : Bool :=
  limitsBreached && match r with
    | .calendar => days > monthSpan start
    | .thirtyDays => days > 30

/-- Finding that depends on the reading: if «um mês» is a calendar month, a 31-day licence from
2025-01-01 is bound by art. 27 n.º 3, but breaching its limits is not the offence of art. 61 n.º 1
c). No defect if «um mês» is 30 days (`licence_no_gap_thirty`). -/
theorem licence_gap_calendar :
    n3Binds 31 = true ∧ offenceC .calendar ⟨2025, 1, 1⟩ 31 true = false := by decide

/-- The exact set of that finding: under the calendar reading, the licences bound but not sanctioned
are those longer than 30 days and no longer than the month counted from their start. -/
theorem licence_gap_iff (s : Date) (d : Nat) :
    (n3Binds d = true ∧ offenceC .calendar s d true = false) ↔ (30 < d ∧ d ≤ monthSpan s) := by
  simp [n3Binds, offenceC]

theorem licence_no_gap_thirty (s : Date) (d : Nat) :
    n3Binds d = offenceC .thirtyDays s d true := by
  simp [n3Binds, offenceC]

/-- Source: DLR 23/2010/A [decreto] art. 61 n.ºs 4–5 (vigor 1900-01-01): labour offences. `art a n` is
"n.º n of art. a"; art. 52 is split into information duties (muito grave) and training duties (grave). -/
inductive LabProv | art (a n : Nat) | art52 (training : Bool)
  deriving DecidableEq, Repr

inductive LabClass | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DLR 23/2010/A [decreto] art. 61 n.ºs 4–5 (vigor 1900-01-01): muito grave: art. 47 n.ºs 1–2, art. 48,
art. 49 n.ºs 1–6, arts. 50, 51, information duties of art. 52; grave: art. 47 n.ºs 3–9, training duties of
art. 52, arts. 54–57. -/
def labClass : LabProv → Option LabClass
  | .art52 t => some (if t then .grave else .muitoGrave)
  | .art a n =>
    if a = 47 ∧ 1 ≤ n ∧ n ≤ 2 then some .muitoGrave
    else if a = 47 ∧ 3 ≤ n ∧ n ≤ 9 then some .grave
    else if a = 48 ∨ a = 50 ∨ a = 51 then some .muitoGrave
    else if a = 49 ∧ 1 ≤ n ∧ n ≤ 6 then some .muitoGrave
    else if 54 ≤ a ∧ a ≤ 57 then some .grave
    else none

/-- Art. 53 (information and consultation) is classified by neither n.º 4 nor n.º 5. -/
theorem art53_unclassified (n : Nat) : labClass (.art 53 n) = none := by
  simp [labClass]

/-- Source: DLR 23/2010/A [decreto] art. 61 n.º 7 (vigor 1900-01-01): "A negligência e a tentativa são puníveis". -/
def punishable (_negligent _attempt : Bool) : Bool := true

/-- Source: DLR 23/2010/A [decreto] art. 61 n.º 8 (vigor 1900-01-01): conviction for a grave offence of n.º 2 may
be published "quando a medida concreta da coima aplicada ultrapasse metade do montante máximo da coima abstracta
aplicável". Coima and maximum in cents. -/
def publicityAllowed (o : EnvOffence) (coima absMax : Nat) : Bool :=
  envClass o == .grave && 2 * coima > absMax

/-- Default abstract maximum: the Lei 50/2006 art. 22 frame for the offence class, person and culpa. -/
def publicityDefault (o : EnvOffence) (w : Who) (c : Cul) (coima : Nat) : Bool :=
  publicityAllowed o coima (t15 (envClass o) w c).hi

theorem mg_never_published (coima absMax : Nat) :
    publicityAllowed .n3a coima absMax = false ∧ publicityAllowed .n3b coima absMax = false := by
  simp [publicityAllowed, envClass]

/-- In every grave cell half the maximum is above the minimum: the minimum coima is never published, the
maximum always is. -/
theorem publicity_above_min : ∀ w : Who, ∀ c : Cul,
    publicityDefault .n2a w c (t15 .grave w c).lo = false ∧
    publicityDefault .n2a w c (t15 .grave w c).hi = true := by
  intro w c; cases w <;> cases c <;> decide

/-! ## Article 68 — accredited entities -/

/-- Source: DLR 23/2010/A [decreto] art. 74 (vigor 1900-01-01): "entra em vigor no dia imediato ao da sua
publicação" (published 2010-06-30). -/
def entryIntoForce : Date := ⟨2010, 7, 1⟩

/-- Source: DLR 23/2010/A [decreto] art. 68 n.º 3 (vigor 1900-01-01): "prazo de quatro anos, a contar da data da
entrada vigor" to become accredited. -/
def accreditationDeadline : Date := ⟨entryIntoForce.y + 4, entryIntoForce.m, entryIntoForce.d⟩

/-- Source: DLR 23/2010/A [decreto] art. 68 n.ºs 1–3 (vigor 1900-01-01): measurements by accredited entities; an
entity accredited in another Member State must notify the Portuguese accreditation body; unaccredited entities
may still measure until the end of the transition. -/
def mayMeasure (accreditedPT accreditedOtherMS notified : Bool) (d : Date) : Bool :=
  accreditedPT || (accreditedOtherMS && notified) || decide (d ≤ accreditationDeadline)

/-! ## Article 71 — transitional regime -/

/-- Source: DLR 23/2010/A [decreto] art. 22 n.º 1 a)–e) (vigor 1900-01-01): zone kinds and their limits
(L_den, L_n) in dB(A): mista 65/55; sensível 55/45; sensível near existing large transport infrastructure 65/55;
near projected large air infrastructure 65/55; near projected large non-air infrastructure 60/50. -/
inductive Zone | mista | sensivel | sensExistingTransport | sensProjectedAir | sensProjectedOther
  deriving DecidableEq, Repr

def zoneLimits : Zone → Nat × Nat
  | .mista => (65, 55) | .sensivel => (55, 45) | .sensExistingTransport => (65, 55)
  | .sensProjectedAir => (65, 55) | .sensProjectedOther => (60, 50)

/-- Source: DLR 23/2010/A [decreto] art. 71 n.º 2 (vigor 1900-01-01): priority measures for zones "expostas a ruído
ambiente exterior que exceda em mais de 5 dB(A) os valores limite fixados no artigo 22.º". -/
def priorityZone (z : Zone) (lden ln : Nat) : Bool :=
  lden > (zoneLimits z).1 + 5 || ln > (zoneLimits z).2 + 5

/-- Source: DLR 23/2010/A [decreto] art. 71 n.º 2 (vigor 1900-01-01): plans executed "num prazo máximo de cinco
anos" from entry into force. -/
def plansDeadline : Date := ⟨entryIntoForce.y + 5, entryIntoForce.m, entryIntoForce.d⟩

/-- Source: DLR 23/2010/A [decreto] art. 71 n.º 3 (vigor 1900-01-01): airports in operation at entry into force
comply with art. 22 "até 10 anos após a sua entrada em vigor". -/
def airportDeadline : Date := ⟨entryIntoForce.y + 10, entryIntoForce.m, entryIntoForce.d⟩

def airportCompliant (inOperationAtEntry meetsArt22 : Bool) (d : Date) : Bool :=
  meetsArt22 || (inOperationAtEntry && decide (d ≤ airportDeadline))

/-- A plain sensitive zone is a priority whenever a mixed zone with the same exposure is. -/
theorem priority_sensitive_ge_mixed (lden ln : Nat) (h : priorityZone .mista lden ln = true) :
    priorityZone .sensivel lden ln = true := by
  simp [priorityZone, zoneLimits] at *; omega

end Law.Acts.DLR_23_2010_A.P014
