import Law.Common

/-!
# Lei 30/2000 (decriminalisation of drug consumption), batch 007

## Articles formalized
art. 2 (consumption, acquisition and possession for own use are a contra-ordenação; above the 10-day average
quantity only an "indício"; exclusive own use demonstrated → arquivamento / não pronúncia / absolvição by phase plus
referral to the commission), 10 (right to a medical exam when the judgment was not based on one; exam within 30 days;
cost on the consumer only if he chose a private service), 12 (treatment: private service at the consumer's cost;
three-monthly reports), 13 (suspension of the process up to two years plus one year by reasoned decision; archive
conditions; otherwise the process proceeds; limitation does not run during the suspension), 14 (suspension of the
determination of the sanction up to three years; revocation on imputable non-compliance; extinction otherwise),
15 (who may receive a coima: only non-dependent consumers), 16 (coima frames in escudos by table; 60/40 split of the
proceeds), 17 (admonition, accessory sanctions a) to h), contribution / community service, suspension), 20 (suspension
of execution between one and three years, not counting time deprived of liberty; art. 19 n.º 3 measures at most six
months), 24 (art. 17 n.º 2 sanctions and art. 19 measures between one month and three years), 29 (decriminalisation
in force on 2001-07-01; 180 days from publication for regulatory measures).

Triaged: art. 5 (organisational).

## Modelling choices and readings
* Art. 16 amounts are kept in escudos (`Escudos := Int`), as in the DB text; the conversion to euros is outside the
  batch text. The salário mínimo nacional is a parameter.
* Judgment-based inputs (toxicodependência, "interrompido indevidamente", "razões que lhe são imputáveis",
  "demonstrado" exclusive use, "decisão fundamentada") are `Bool` inputs.
* Durations are counted in months (art. 13, 14, 20, 24) and in days (art. 10 n.º 5, art. 29). Art. 13 n.º 1 "prorrogada
  por mais um ano" is read as an extension of at most twelve months.
* Art. 2 n.º 2 is only an "indício": above the 10-day quantity the model does not decide the case unless exclusive
  own use is demonstrated (n.º 3); otherwise the outcome is `outsideThisLaw` (left to the criminal regime).
* Art. 29: the publication date 2000-11-29 is the one in the DB header of the act.

## Notes (not findings)
* Art. 20 n.º 2 caps the art. 19 n.º 3 measures at six months, while art. 24 gives all art. 19 measures a range of one
  month to three years. Both bounds can hold at once, so the effective range for n.º 3 measures is one to six months
  and the three-year cap of art. 24 is never binding for them (`art24_cap_not_binding_for_19_3`); it only matters for
  the periodic presentation of art. 19 n.º 1. Not an inconsistency.
* Art. 24 imposes a minimum duration of one month on every art. 17 n.º 2 sanction, including instantaneous ones such
  as f) cassação and g) apreensão; harmless.
* Art. 13 n.º 1 maximum (two years plus one) equals the art. 14 n.º 2 maximum of three years (`max_13_eq_max_14`).
* Art. 16 n.º 2 still states a fixed maximum of 30000$00 while n.º 1 follows the minimum wage; for any minimum wage of
  at least 30000$00 the heavier tables have the higher maximum (`frame1_max_ge_frame2_max`).

## Findings
none.
-/

namespace Law.Acts.Lei_30_2000.P007

open Law

/-! ### Art. 2 -/

/-- Phase of the criminal process when exclusive own use is demonstrated (art. 2 n.º 3). -/
inductive Phase | inquiry | instruction | trial
  deriving DecidableEq, Repr

/-- Outcome of a case of consumption / acquisition / possession. -/
inductive Art2Outcome
  | contraOrdenacao                 -- n.º 1
  | arquivamentoAndReferral         -- n.º 3, inquiry phase
  | naoPronunciaAndReferral         -- n.º 3, instruction phase
  | absolvicaoAndReferral           -- n.º 3, trial phase
  | outsideThisLaw                  -- indício of another purpose not rebutted
  deriving DecidableEq, Repr

/-- Source: Lei 30/2000 [corpo] art. 2 n.º 1 (vigor 2023-10-01). Consumption, acquisition and possession for own
use, up to the average individual consumption for 10 days, are a contra-ordenação; above it with exclusive own use
demonstrated (n.º 3) the judicial authority closes the case according to the phase and refers it to the commission;
otherwise n.º 2 only gives an indício that the purpose may not be consumption. -/
def art2Outcome (quantity tenDayQuantity : Nat) (exclusiveOwnUseShown : Bool) (phase : Phase) : Art2Outcome :=
  if quantity ≤ tenDayQuantity then .contraOrdenacao
  else if exclusiveOwnUseShown then
    match phase with
    | .inquiry => .arquivamentoAndReferral
    | .instruction => .naoPronunciaAndReferral
    | .trial => .absolvicaoAndReferral
  else .outsideThisLaw

/-- Source: Lei 30/2000 [corpo] art. 2 n.º 2 (vigor 2023-10-01). The 10-day reference period. -/
def indicioPeriodDays : Nat := 10

/-- Above the 10-day quantity, a demonstrated exclusive own use never yields a criminal conviction path. -/
theorem art2_shown_own_use_never_outside (q t : Nat) (p : Phase) :
    art2Outcome q t true p ≠ .outsideThisLaw := by
  unfold art2Outcome; split <;> (try cases p) <;> simp

/-! ### Art. 10 -/

/-- Source: Lei 30/2000 [corpo] art. 10 n.º 4 (vigor 1900-01-01). The consumer may request a medical exam when the
commission's judgment was not based on such an exam. -/
def mayRequestExam (judgmentBasedOnExam : Bool) : Bool := !judgmentBasedOnExam

/-- Source: Lei 30/2000 [corpo] art. 10 n.º 5 (vigor 1900-01-01). The exam takes place within 30 days. -/
def examDeadlineDays : Nat := 30

/-- Source: Lei 30/2000 [corpo] art. 10 n.º 5 (vigor 1900-01-01). Exam on time. -/
def examOnTime (daysAfterReferral : Nat) : Bool := daysAfterReferral ≤ examDeadlineDays

/-- Source: Lei 30/2000 [corpo] art. 10 n.º 5 (vigor 1900-01-01). The consumer pays the exam only if he chose a
private service. -/
def consumerPaysExam (privateServiceChosenByConsumer : Bool) : Bool := privateServiceChosenByConsumer

/-! ### Art. 12 -/

/-- Source: Lei 30/2000 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Treatment costs fall on the consumer when he
opts for a private health service. -/
def consumerPaysTreatment (privateService : Bool) : Bool := privateService

/-- Source: Lei 30/2000 [corpo] art. 12 n.º 3 (vigor 1900-01-01). The health service reports to the commission
every three months: a report is due at each positive multiple of three months. -/
def treatmentReportDue (monthsSinceStart : Nat) : Bool := monthsSinceStart > 0 && monthsSinceStart % 3 == 0

/-! ### Art. 13 -/

/-- Source: Lei 30/2000 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Suspension of the process: at most 24 months,
plus an extension of at most 12 months only by reasoned decision of the commission. -/
def suspension13Valid (baseMonths extensionMonths : Nat) (reasonedDecision : Bool) : Bool :=
  baseMonths ≤ 24 && extensionMonths ≤ 12 && (extensionMonths == 0 || reasonedDecision)

/-- Outcome at the end of the suspension of the process. -/
inductive Art13Outcome | archivedFinal | proceeds
  deriving DecidableEq, Repr

/-- Source: Lei 30/2000 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Archive (not reopenable) if a non-dependent
consumer did not reoffend, or a dependent consumer underwent treatment without undue interruption; otherwise (n.º 3)
the process proceeds. -/
def art13Outcome (dependent reoffended underwentTreatment interruptedUnduly : Bool) : Art13Outcome :=
  if (!dependent && !reoffended) || (dependent && underwentTreatment && !interruptedUnduly) then .archivedFinal
  else .proceeds

/-- Source: Lei 30/2000 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Limitation of the procedure does not run during
the suspension: days counted for limitation are the elapsed days minus the suspended days (also applied by art. 14
n.º 6). -/
def limitationDaysCounted (elapsedDays suspendedDays : Nat) : Nat := elapsedDays - suspendedDays

/-- Source: Lei 30/2000 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Limitation reached for a given period (parameter). -/
def limitationReached (limitationPeriodDays elapsedDays suspendedDays : Nat) : Bool :=
  limitationPeriodDays ≤ limitationDaysCounted elapsedDays suspendedDays

/-- A suspension can only delay limitation, never bring it forward. -/
theorem limitation_suspension_delays (L e s : Nat) (h : limitationReached L e s = true) :
    limitationReached L e 0 = true := by
  unfold limitationReached limitationDaysCounted at *; simp at *; omega

/-! ### Art. 14 -/

/-- Source: Lei 30/2000 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Suspension of the determination of the sanction:
at most three years (36 months); it requires a dependent consumer accepting voluntary treatment (n.º 1). -/
def suspension14Valid (dependent acceptsTreatment : Bool) (months : Nat) : Bool :=
  dependent && acceptsTreatment && months ≤ 36

/-- Outcome of the art. 14 suspension. -/
inductive Art14Outcome | revokedSanctionDetermined | extinguished | pending
  deriving DecidableEq, Repr

/-- Source: Lei 30/2000 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Non-submission to or interruption of treatment for
imputable reasons during the period revokes the suspension and the sanction is determined; at the end of the period
without grounds for revocation the process is extinguished (n.º 4). -/
def art14Outcome (imputableNonCompliance periodElapsed : Bool) : Art14Outcome :=
  if imputableNonCompliance then .revokedSanctionDetermined
  else if periodElapsed then .extinguished else .pending

/-- The art. 13 maximum (two years plus one year) equals the art. 14 maximum (three years). -/
theorem max_13_eq_max_14 :
    (∀ b e r, suspension13Valid b e r = true → b + e ≤ 36) ∧ suspension13Valid 24 12 true = true ∧
    suspension14Valid true true 36 = true := by
  refine ⟨?_, by decide, by decide⟩
  intro b e r h; simp [suspension13Valid] at h; omega

/-! ### Art. 15 and 17 -/

/-- Kinds of sanction. -/
inductive Sanction
  | coima | admonition
  | accessory (alinea : Fin 8)      -- art. 17 n.º 2 a) to h)
  | contributionOrCommunityService  -- art. 17 n.º 3
  deriving DecidableEq, Repr

/-- Source: Lei 30/2000 [corpo] art. 15 n.º 1 (vigor 1900-01-01). Non-dependent consumers: coima or a non-pecuniary
sanction; dependent consumers (n.º 2): only non-pecuniary sanctions. Also art. 17 n.º 1 (admonition), n.º 2 (sanctions
a) to h) "sem prejuízo do n.º 2 do artigo 15.º") and n.º 3 (contribution or community service only with the
consumer's acceptance). -/
def sanctionAllowed (dependent consumerAccepts : Bool) : Sanction → Bool
  | .coima => !dependent
  | .admonition => true
  | .accessory _ => true
  | .contributionOrCommunityService => consumerAccepts

/-- Source: Lei 30/2000 [corpo] art. 17 n.º 3 (vigor 1900-01-01). The contribution / community service is the only
sanction that requires the consumer's acceptance. -/
def needsAcceptance : Sanction → Bool
  | .contributionOrCommunityService => true
  | _ => false

/-- A dependent consumer can never receive a coima. -/
theorem dependent_no_coima (a : Bool) : sanctionAllowed true a .coima = false := rfl

/-- Source: Lei 30/2000 [corpo] art. 17 n.º 4 (vigor 1900-01-01). Any of the sanctions may have its execution
suspended (art. 19 conditions are judgment inputs). -/
def executionSuspendable (_ : Sanction) (art19ConditionsMet : Bool) : Bool := art19ConditionsMet

/-! ### Art. 16 -/

/-- Amounts in escudos, as stated in the DB text. -/
abbrev Escudos := Int

/-- Tables named in art. 16. -/
inductive Table | IA | IB | IIA | IIB | IIC | IC | III | IV
  deriving DecidableEq, Repr

/-- Source: Lei 30/2000 [corpo] art. 16 n.º 1 (vigor 2023-11-01). Tables I-A, I-B, II-A, II-B, II-C: coima from
5000$00 to the national minimum wage; n.º 2: tables I-C, III and IV: 5000$00 to 30000$00. Returns (min, max). -/
def coimaFrame (smn : Escudos) : Table → Escudos × Escudos
  | .IA | .IB | .IIA | .IIB | .IIC => (5000, smn)
  | .IC | .III | .IV => (5000, 30000)

/-- Source: Lei 30/2000 [corpo] art. 16 n.º 1 (vigor 2023-11-01). A coima is lawful if within the frame and the
consumer is not dependent (art. 15 n.º 2). -/
def coimaLawful (smn : Escudos) (t : Table) (dependent : Bool) (c : Escudos) : Bool :=
  !dependent && (coimaFrame smn t).1 ≤ c && c ≤ (coimaFrame smn t).2

/-- Source: Lei 30/2000 [corpo] art. 16 n.º 3 (vigor 2023-11-01). Shares of the proceeds in milli-percent: 60 % State,
40 % ICAD, I. P. -/
def shareState : Rate := 60000
/-- Source: Lei 30/2000 [corpo] art. 16 n.º 3 b) (vigor 2023-11-01). 40 % for ICAD, I. P. -/
def shareICAD : Rate := 40000

theorem shares_sum_100 : shareState + shareICAD = 100000 := by decide

theorem frame1_max_ge_frame2_max (smn : Escudos) (h : 30000 ≤ smn) (t₁ t₂ : Table)
    (h₁ : t₁ ∈ [.IA, .IB, .IIA, .IIB, .IIC]) (h₂ : t₂ ∈ [.IC, .III, .IV]) :
    (coimaFrame smn t₂).2 ≤ (coimaFrame smn t₁).2 := by
  simp at h₁ h₂
  rcases h₁ with rfl | rfl | rfl | rfl | rfl <;> rcases h₂ with rfl | rfl | rfl <;> simpa [coimaFrame] using h

/-! ### Art. 20 and 24 -/

/-- Source: Lei 30/2000 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Suspension of execution between one and three
years (12 to 36 months) from the decision becoming final. -/
def suspension20Valid (months : Nat) : Bool := 12 ≤ months && months ≤ 36

/-- Source: Lei 30/2000 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Time deprived of liberty (coercive measure,
penalty or security measure) does not count towards the suspension period. -/
def suspension20Counted (elapsedDays deprivedDays : Nat) : Nat := elapsedDays - deprivedDays

/-- Kinds of art. 19 measures. -/
inductive Measure19 | periodicPresentation | accompaniment (alinea : Fin 4)
  deriving DecidableEq, Repr

/-- Source: Lei 30/2000 [corpo] art. 24 (vigor 1900-01-01). Art. 17 n.º 2 sanctions and art. 19 measures last one
month to three years. -/
def duration24Valid (months : Nat) : Bool := 1 ≤ months && months ≤ 36

/-- Source: Lei 30/2000 [corpo] art. 20 n.º 2 (vigor 1900-01-01). The art. 19 n.º 3 accompaniment measures last at
most six months; combined with art. 24 for every art. 19 measure. -/
def measure19DurationValid : Measure19 → Nat → Bool
  | .periodicPresentation, m => duration24Valid m
  | .accompaniment _, m => duration24Valid m && m ≤ 6

/-- Art. 24's three-year cap never binds for art. 19 n.º 3 measures: art. 20 n.º 2 is stricter. -/
theorem art24_cap_not_binding_for_19_3 (a : Fin 4) (m : Nat) :
    measure19DurationValid (.accompaniment a) m = true ↔ (1 ≤ m ∧ m ≤ 6) := by
  simp [measure19DurationValid, duration24Valid]; omega

/-! ### Art. 29 -/

/-- Source: Lei 30/2000 [corpo] art. 29 (vigor 1900-01-01). Decriminalisation in force on 2001-07-01. -/
def decriminalisationInForce : Date := ⟨2001, 7, 1⟩

/-- Publication date of Lei 30/2000 (DB header: Diário da República n.º 276/2000, Série I-A de 2000-11-29). -/
def publication : Date := ⟨2000, 11, 29⟩

/-- Source: Lei 30/2000 [corpo] art. 29 (vigor 1900-01-01). Regulatory, organisational, technical and financial
measures within 180 days of publication. -/
def regulatoryDeadline : Date := publication.addDays 180

/-- The 180-day deadline ends on 2001-05-28, before the decriminalisation takes effect. -/
theorem regulatory_deadline_before_force :
    regulatoryDeadline = ⟨2001, 5, 28⟩ ∧ regulatoryDeadline < decriminalisationInForce := by
  decide +kernel

end Law.Acts.Lei_30_2000.P007
