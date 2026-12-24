import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 15/2022 (SEN) — production licence revocation, ZAER sector programme, environmental incidences, municipal
# transfers, RAN, certification, over-equipment, self-consumption (UPAC, ACC), metering

## Articles formalized (`DL 15/2022 [decreto]`)
39, 40-C, 40-D, 42-A, 45, 46, 48, 49, 50, 57, 64, 69, 81-A, 82, 84, 85, 86, 87, 89, 91, 94 (the whole batch).

## Modelling choices and readings
* Periods of the administrative procedure (arts. 40-C n.º 7, 40-D n.º 3, 42-A n.os 4–6, 45, 46, 57
  n.º 5, 69 n.º 9 and 81-A n.º 3) are working days: art. 4 n.º 2 of the decree-law sends its
  procedures to the CPA, whose art. 87 b), c) and f) excludes the first day and Saturdays, Sundays
  and holidays. They are counted with `cpaEnd` and the national calendar (`Law.Prazos.calendario`),
  and are day numbers (`Date.toDays`). The dilação of CPA art. 88 and tolerância de ponto are not
  applied. A specific period of art. 45 n.º 6 is counted in the same way. The 30 days of public
  consultation of art. 40-C n.º 6 are read as working days too.
* Art. 45 n.º 4: the five days run from the receipt of the elements that open the procedure (those
  of n.º 1 when the file conforms, the additional ones otherwise). See the first finding.
* Art. 69 n.º 9: the 30 days are working days, because the integration or transformation is a change
  to the title that follows its procedure (n.º 7). The other reading, calendar days with the end
  passing from a Sunday or holiday, is not encoded.
* Periods between private parties and dates for a duty (arts. 57 n.º 8, 85 n.os 4–6 and 86 n.º 1)
  run in calendar days, months or years and, ending on a Sunday or holiday, pass to the next working
  day (CC art. 279 e), `passaFim`). Notice periods (art. 85 n.os 2 and 7) do not move. Months and
  years end on the corresponding day, or on the last day of the month (`addMonths`).
* Art. 57 n.º 10: an inspection made after the eight years does not undo the failure. The other
  reading, that it does while the registration is not yet revoked, is not encoded.
* An answer or act dated after the last day of its period does not undo a silence or a failure.
* Renewable source is that of art. 3 hh): «a energia de fontes renováveis não fósseis, a saber,
  energia eólica, solar (térmica e fotovoltaica), geotérmica, ... e biogás». Art. 48 n.º 1 asks it
  of plants («centros eletroprodutores de fontes de energia renovável»), not of storage; a UPAC has
  it by definition (art. 3 vvv)). Art. 49 n.º 1 asks it of plants, not of storage.
* Power is in watts (W) or volt-amperes (VA); 1 MW = 1 000 000 W. Art. 49 takes the connection power
  in kVA, so that the compensation of € 1 500 per MVA is an exact integer number of cents (150 cents
  per kVA), and the UPAC in W: 1 % of 1 kVA is 10 W. «Com capacidade equivalente», the charging
  points have that same figure.
* Matters left to judgment (the complexity that allows an extension, the justified need for an exemption, whether a
  beneficiary opposes on a listed ground) are `Bool` inputs.
* A deemed approval or deemed issue ("equivale a parecer favorável", "deferimento tácito", "considera-se atribuído")
  takes effect on the day after the last day of the period.
* 39 n.º 1 e): "abandonar … ou interromper … por um período … igual ou superior a seis meses" is read as: the six
  months in the year are required for abandonment as well as for interruption, and the lack of technical or capacity
  justification is required in both cases.
* 48 n.º 3: the three limbs a) b) c) are alternatives; n.º 4 restricts only limb a).
* 82 n.º 2 b): "não exceda os limiares da alínea b) do número anterior" is read (`reinspection`) as: every power change
  that is not a substantial alteration requires a new inspection. The narrower reading, only the 20 % band of UPAC above
  1 MW, is `reinspectionNarrow`; `reinspection_readings_differ` gives a case where they differ.
* 87 n.º 1: the default sharing is pro rata to measured consumption; numerators are kept over the common denominator
  (total consumption), so nothing is rounded.
* 49 n.º 7: the share of each municipality is proportional to its area, kept as a numerator over the total area.

## Findings
* `literal_remission_no_opening_date` (art. 45 n.º 4): the five days run «a contar da receção dos
  elementos mencionados no n.º 2 ou da receção dos elementos adicionais referidos no número
  anterior». The elements of n.º 2 are the «elementos instrutórios adicionais», the very ones of n.º
  3, so the two limbs are one and a file that conforms when first delivered (n.º 1) has no day to
  count from. The first limb evidently means n.º 1. Depends on reading «elementos mencionados no n.º
  2» as those n.º 2 itself names, not as the elements whose non-conformity it refers to. The
  republication made by DL 99/2024 has the same words.
* `upac_readings_differ` (art. 81-A n.º 1): UPAC certification follows art. 57 «com exceção do prazo
  previsto no n.º 4», but art. 57 n.º 4 fixes no period; the period of 10 days is in n.º 5. Reading
  A, literal: the exception excludes nothing and the certificate waits for the 10 days
  (`upacCertificateWithPeriod`). Reading B: it excludes those 10 days and the certificate is issued
  with the report (`upacCertificateNoPeriod`). The error is in DL 99/2024 itself: its art. 3 gave
  new wording to art. 57 n.os 4 and 5 (the former n.º 5 became n.º 6), its art. 4 added art. 81-A,
  and the republication annexed to it repeats both texts.

## Left out
* 39 n.º 3 (weight given to a cure is a matter of the decision), 40-C n.º 1, n.º 3–5, n.º 9–11 (competence, environmental
  assessment, composition of the commission, publication, review), 40-D n.º 1–2 and n.º 4–5 (content of the opinion,
  no remuneration), 42-A n.º 1–3 (what the applicant files), 45 n.º 7 (ICNF consulted), 46 n.º 3 (dispensing an opinion
  under DL 140/99), 48 n.º 2 and n.º 5, 49 n.º 2, n.º 4 (uses of the cash compensation) and n.º 9, 50 n.º 1 beyond the
  filing duty, 57 n.º 1–3, n.º 6–7, n.º 9 and n.º 11, 64 (only the permission and the unchanged connection power),
  69 n.º 3–8 and n.º 11, 84 n.º 3–6 (duties of the installer), 85 n.º 1, n.º 3, n.º 8–9, 86 n.º 2–6 (EGAC, ERSE
  regulation, liability), 87 n.º 2–11 and n.º 13 (modes of sharing, ERSE regulation, operator duties), 89 n.º 1–2
  (CIVA self-billing procedure), 91 n.º 1 and n.º 3.
-/

namespace Law.Acts.DL_15_2022.P002

open Law
open Law.Prazos (addMonths calendario passaFim emFalta cpaEnd Adequate addC addC_add addC_mono_s
  addC_mono_k addC_strict roll_mono cpa_transfer_idle)

/-- A day, as a day number (`Date.toDays`). -/
abbrev Day := Nat

/-- Add `k` years to a date; 29 February in a year without it becomes 28 February. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Periods of the procedure and silence (shared helpers) -/

/-- Last of `n` working days after day `s` (CPA art. 87 b), c) and f)). -/
def workingDaysEnd (s : Day) (n : Nat) : Day := cpaEnd calendario false s n

theorem working_days_mono (s : Day) {n m : Nat} (h : n ≤ m) :
    workingDaysEnd s n ≤ workingDaysEnd s m := by
  unfold workingDaysEnd cpaEnd
  exact roll_mono _ (addC_mono_k _ _ h)

/-- With a working day in every stretch of 64 days, the end is the `k + 1`-th working day. -/
theorem working_days_eq (hA : Adequate calendario.biz) (s : Day) (k : Nat) :
    workingDaysEnd s (k + 1) = addC calendario.biz s (k + 1) :=
  cpa_transfer_idle calendario (fun _ => rfl) hA s k

theorem working_days_strict (hA : Adequate calendario.biz) (s : Day) {j k : Nat} (h : j < k) :
    workingDaysEnd s (j + 1) < workingDaysEnd s (k + 1) := by
  rw [working_days_eq hA, working_days_eq hA]
  exact addC_strict _ _ (by omega)

/-- Two periods in working days in a row end no later than their sum. -/
theorem working_days_chain (hA : Adequate calendario.biz) {s r : Day} {a : Nat}
    (h : r ≤ workingDaysEnd s (a + 1)) (b : Nat) :
    workingDaysEnd r (b + 1) ≤ workingDaysEnd s (a + 1 + (b + 1)) := by
  rw [working_days_eq hA] at h
  rw [working_days_eq hA r b, show a + 1 + (b + 1) = (a + b + 1) + 1 by omega,
    working_days_eq hA, show a + b + 1 + 1 = (a + 1) + (b + 1) by omega,
    addC_add calendario.biz s (a + 1) (b + 1)]
  exact addC_mono_s _ h _

/-- A period that starts on or after the end of another ends no earlier than their sum. -/
theorem working_days_chain_ge (hA : Adequate calendario.biz) {s r : Day} {a : Nat}
    (h : workingDaysEnd s (a + 1) ≤ r) (b : Nat) :
    workingDaysEnd s (a + 1 + (b + 1)) ≤ workingDaysEnd r (b + 1) := by
  rw [working_days_eq hA] at h
  rw [working_days_eq hA r b, show a + 1 + (b + 1) = (a + b + 1) + 1 by omega,
    working_days_eq hA, show a + b + 1 + 1 = (a + 1) + (b + 1) by omega,
    addC_add calendario.biz s (a + 1) (b + 1)]
  exact addC_mono_s _ h _

/-- An answer dated after the last day counts as none: it does not undo the effect of silence. -/
theorem late_answer_is_silence (limit today answer : Date) (h : limit < answer) :
    emFalta limit today (some answer) = emFalta limit today none := by
  have hn : ¬ answer ≤ limit := by
    intro hle
    change answer.key ≤ limit.key at hle
    change limit.key < answer.key at h
    omega
  simp [emFalta, hn]

/-! ## Art. 39 — revocation of the production licence -/

/-- Facts about the licence holder relevant to revocation. -/
structure Holder where
  /-- fails the duties of the activity, under the law and the licence -/
  breachesDuties : Bool
  /-- does not comply with determinations of the technical inspection -/
  ignoresInspection : Bool
  /-- liability insurance not taken out or not kept up to date -/
  insuranceLapsed : Bool
  /-- number of consecutive failures to send the art. 31 n.º 2 information to DGEG and ERSE -/
  consecutiveReportFailures : Nat
  /-- abandoned the installations -/
  abandoned : Bool
  /-- interrupted the licensed activity -/
  interrupted : Bool
  /-- months, continuous or not, of abandonment or interruption within one year -/
  monthsOutInYear : Nat
  /-- the stoppage is explained by technical reasons or by a capacity mechanism or system service -/
  stoppageJustified : Bool
  /-- made substantial changes without licensing under this decree-law -/
  unlicensedSubstantialChange : Bool

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 a) (vigor 1900-01-01). Breach of the duties of the activity. -/
def groundA (h : Holder) : Bool := h.breachesDuties

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 b) (vigor 1900-01-01). Non-compliance with inspection determinations. -/
def groundB (h : Holder) : Bool := h.ignoresInspection

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 c) (vigor 1900-01-01). Civil liability insurance not constituted or kept up to date. -/
def groundC (h : Holder) : Bool := h.insuranceLapsed

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 d) (vigor 1900-01-01). Failure to send the information twice in a row. -/
def groundD (h : Holder) : Bool := decide (2 ≤ h.consecutiveReportFailures)

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 e) (vigor 1900-01-01). Abandonment or interruption for six months or more
in a year, not justified by technical reasons or a capacity mechanism or system service. -/
def groundE (h : Holder) : Bool :=
  (h.abandoned || h.interrupted) && decide (6 ≤ h.monthsOutInYear) && !h.stoppageJustified

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 f) (vigor 1900-01-01). Substantial changes without licensing. -/
def groundF (h : Holder) : Bool := h.unlicensedSubstantialChange

/-- Source: DL 15/2022 [decreto] art. 39 n.º 1 (vigor 1900-01-01). The licensing entity may revoke the licence when
at least one of the grounds a) to f) holds. -/
def mayRevoke (h : Holder) : Bool :=
  groundA h || groundB h || groundC h || groundD h || groundE h || groundF h

/-- Source: DL 15/2022 [decreto] art. 39 n.º 2 (vigor 1900-01-01). A revocation decision is lawful only on a ground and
after the prior hearing of the holder. -/
def revocationLawful (h : Holder) (heardHolder : Bool) : Bool := mayRevoke h && heardHolder

/-- Source: DL 15/2022 [decreto] art. 39 n.º 4 (vigor 1900-01-01). DGEG has a right of first refusal on a sale of the
installations only when the revocation was for abandonment under n.º 1 e). -/
def dgegPreemption (h : Holder) (revokedForGroundE : Bool) (sale : Bool) : Bool :=
  revokedForGroundE && groundE h && h.abandoned && sale

/-- Who must be told of a revocation. -/
inductive Recipient
  | networkOperators | globalSystemManager | curOrLastResortAggregator
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 39 n.º 5 (vigor 1900-01-01). The revocation is communicated to the network
operators and the global SEN manager, and also to the CUR or last-resort aggregator when the plant is under guaranteed
remuneration or another supported regime. -/
def revocationRecipients (supported : Bool) : List Recipient :=
  [.networkOperators, .globalSystemManager] ++
    (if supported then [.curOrLastResortAggregator] else [])

/-- Five months out in a year is not a ground under e). -/
theorem five_months_not_ground (h : Holder) (hm : h.monthsOutInYear = 5) : groundE h = false := by
  simp [groundE, hm]

/-- A single missed report is not a ground under d); two consecutive ones are. -/
theorem one_failure_not_ground (h : Holder) (hf : h.consecutiveReportFailures = 1) : groundD h = false := by
  simp [groundD, hf]

/-- Without a hearing no revocation is lawful, whatever the grounds. -/
theorem no_hearing_unlawful (h : Holder) : revocationLawful h false = false := by
  simp [revocationLawful]

example : revocationRecipients true =
    [.networkOperators, .globalSystemManager, .curOrLastResortAggregator] := by decide

/-! ## Art. 40-C — drawing up the ZAER sector programme -/

/-- Entity drawing up the sector programme. -/
inductive Author | emer2030 | dgeg
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 40-C n.º 1 (vigor 1900-01-01). EMER 2030 draws up the programme; DGEG succeeds
it when EMER 2030 is extinguished. -/
def programmeAuthor (emerExtinct : Bool) : Author := if emerExtinct then .dgeg else .emer2030

/-- Source: DL 15/2022 [decreto] art. 40-C n.º 2 (vigor 1900-01-01). The RNT and RND operators must be heard when the
ZAER include network or storage infrastructure needed to integrate renewables. -/
def mustHearOperators (coversNetworkOrStorage : Bool) : Bool := coversNetworkOrStorage

/-- Source: DL 15/2022 [decreto] art. 40-C n.º 6 (vigor 1900-01-01). Public consultation lasts at least 30 days. -/
def consultationLengthOk (days : Nat) : Bool := decide (30 ≤ days)

/-- Source: DL 15/2022 [decreto] art. 40-C n.º 7 (vigor 1900-01-01). The municipalities concerned
are notified with the submission to public consultation and have 30 working days from that
notification to pronounce themselves. -/
def municipalDeadline (notified : Date) : Day := workingDaysEnd notified.toDays 30

/-- Source: DL 15/2022 [decreto] art. 40-C n.º 8 (vigor 1900-01-01). If some municipality is unfavourable, the author must
seek to reconcile the final version with its grounds. -/
def mustReconcile (anyMunicipalityUnfavourable : Bool) : Bool := anyMunicipalityUnfavourable

/-- A municipality notified on the day of the submission answers no later than the end of a public
consultation of at least 30 working days, so its pronouncement can still be taken into account. -/
theorem municipal_window_within_working_day_consultation (submission : Date) (len : Nat)
    (h : consultationLengthOk len = true) :
    municipalDeadline submission ≤ workingDaysEnd submission.toDays len :=
  working_days_mono _ (by simpa [consultationLengthOk] using h)

/-- Notified on 2 March 2026, a municipality has until 14 April. A consultation of 30 calendar days
would have closed on 1 April. -/
example : municipalDeadline ⟨2026, 3, 2⟩ = Date.toDays ⟨2026, 4, 14⟩ ∧
    Date.toDays (Date.addDays ⟨2026, 3, 2⟩ 30) = Date.toDays ⟨2026, 4, 1⟩ := by
  decide +kernel

/-! ## Art. 40-D — advisory commission -/

/-- Source: DL 15/2022 [decreto] art. 40-D n.º 3 (vigor 1900-01-01). The opinion is due in 30
working days, extendable by an equal period given the complexity of the matter. The text names no
first day: `start` is read as the day the commission is asked. -/
def opinionDeadline (start : Date) (extendedForComplexity : Bool) : Day :=
  workingDaysEnd start.toDays (if extendedForComplexity then 30 + 30 else 30)

/-- The opinion is never due later than 60 working days after the start. -/
theorem opinion_deadline_le_60_working_days (start : Date) (e : Bool) :
    opinionDeadline start e ≤ workingDaysEnd start.toDays 60 :=
  working_days_mono _ (by split <;> omega)

example : opinionDeadline ⟨2026, 3, 2⟩ false = Date.toDays ⟨2026, 4, 14⟩ ∧
    opinionDeadline ⟨2026, 3, 2⟩ true = Date.toDays ⟨2026, 5, 27⟩ := by
  decide +kernel

/-! ## Art. 42-A — environmental conformity of projects in ZAER -/

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 4–5 (vigor 2026-08-28). The result of the
environmental appraisal is notified within 45 working days of the day all sufficient information was
filed, or 30 for repowering of renewable plants and their connection or storage infrastructure. -/
def appraisalDeadline (complete : Date) (repowering : Bool) : Day :=
  workingDaysEnd complete.toDays (if repowering then 30 else 45)

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 6 (vigor 2026-08-28). The AIA authority consulted by
DGEG answers within 25 working days of receiving the request. -/
def aiaOpinionDeadline (receipt : Date) : Day := workingDaysEnd receipt.toDays 25

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 7 (vigor 2026-08-28). The project must undergo an environmental impact
assessment when DGEG concludes, with reasons, that it is likely to cause significant adverse impacts not identified in the
programme assessment and which the programme measures cannot minimise. -/
def mustUndergoEIA (dgegConcludesWithReasons likelySignificantUnidentified notMinimisable : Bool) : Bool :=
  dgegConcludesWithReasons && likelySignificantUnidentified && notMinimisable

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 8 b) (vigor 2026-08-28). The assessment is carried out within six months of the
decision of n.º 7; the period may be extended, for extraordinary circumstances only, by at most six months. -/
def eiaMonthsAllowed (extraordinary : Bool) (extensionMonths : Nat) : Option Nat :=
  if extensionMonths = 0 then some 6
  else if extraordinary && decide (extensionMonths ≤ 6) then some (6 + extensionMonths)
  else none

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 9 (vigor 2026-08-28). The member of the Government
for energy may exempt wind and solar PV projects (with hybridisation, repowering, over-equipment,
storage and grid connections) from the n.º 1 duty, on a duly justified need to accelerate renewables
and grid or storage projects, «ou para alcançar as metas nacionais de utilização de energia
renovável». -/
def exemptionPossible (windOrSolarPV accelerationNeed nationalTargets : Bool) : Bool :=
  windOrSolarPV && (accelerationNeed || nationalTargets)

/-- How an exempted project compensates its adverse effects. -/
inductive Compensation
  | proportionalMitigation | alternativeCompensation | monetary
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 10 (vigor 2026-08-28). An exempted project adopts proportionate mitigation or
compensation measures; monetary compensation is allowed only if no alternative compensation measure can be adopted. -/
def compensationAllowed (c : Compensation) (alternativePossible : Bool) : Bool :=
  match c with
  | .monetary => !alternativePossible
  | _ => true

/-- Source: DL 15/2022 [decreto] art. 42-A n.º 11 (vigor 2026-08-28). If the adverse effects of an
exempted project («referidos no número anterior») include the loss of protection of species and
ecosystems, the applicant pays monetary compensation to protection programmes throughout the plant's
operating life. -/
def mustPayMonetaryForSpecies (exempted effectsIncludeLossOfProtection : Bool) : Bool :=
  exempted && effectsIncludeLossOfProtection

/-- An AIA authority consulted on the day the file is complete (25 working days) answers within the
30 of the repowering appraisal. -/
theorem aia_fits_repowering (complete : Date) :
    aiaOpinionDeadline complete ≤ appraisalDeadline complete true :=
  working_days_mono _ (by decide)

/-- The statute does not say by when DGEG must consult: consulting on the 6th working day after
completeness or later (repowering), or on the 21st or later (other projects), gives the AIA
authority a period that ends after the appraisal deadline. -/
theorem aia_may_overrun (hA : Adequate calendario.biz) (complete late : Date) :
    (workingDaysEnd complete.toDays 6 ≤ late.toDays →
      appraisalDeadline complete true < aiaOpinionDeadline late) ∧
    (workingDaysEnd complete.toDays 21 ≤ late.toDays →
      appraisalDeadline complete false < aiaOpinionDeadline late) := by
  refine ⟨fun h => ?_, fun h => ?_⟩
  · exact Nat.lt_of_lt_of_le (working_days_strict hA _ (j := 29) (k := 30) (by decide))
      (working_days_chain_ge hA (a := 5) h 24)
  · exact Nat.lt_of_lt_of_le (working_days_strict hA _ (j := 44) (k := 45) (by decide))
      (working_days_chain_ge hA (a := 20) h 24)

/-- Complete on 2 March 2026: 45 working days end on 6 May and the AIA authority's 25 on 7 April. -/
example : appraisalDeadline ⟨2026, 3, 2⟩ false = Date.toDays ⟨2026, 5, 6⟩ ∧
    appraisalDeadline ⟨2026, 3, 2⟩ true = Date.toDays ⟨2026, 4, 14⟩ ∧
    aiaOpinionDeadline ⟨2026, 3, 2⟩ = Date.toDays ⟨2026, 4, 7⟩ := by
  decide +kernel

/-- A project that was not exempted owes no payment under n.º 11; the national targets alone support
an exemption. -/
example : mustPayMonetaryForSpecies false true = false ∧
    exemptionPossible true false true = true := by decide

/-- With an extension for extraordinary circumstances the assessment takes at most twelve months. -/
theorem eia_at_most_twelve (e : Bool) (x n : Nat) (h : eiaMonthsAllowed e x = some n) : n ≤ 12 := by
  unfold eiaMonthsAllowed at h
  split at h
  · simp at h; omega
  · split at h
    · rename_i hc
      simp at h hc; omega
    · simp at h

/-- No extension is granted without extraordinary circumstances. -/
theorem eia_no_extension_without_reason (x : Nat) (hx : x ≠ 0) : eiaMonthsAllowed false x = none := by
  simp [eiaMonthsAllowed, hx]

/-! ## Art. 45 — procedure for analysing environmental incidences -/

/-- Source: DL 15/2022 [decreto] art. 45 n.º 1 (vigor 1900-01-01). The CCDR has 10 working days from
receipt to check conformity. -/
def conformityCheckDeadline (receipt : Date) : Day := workingDaysEnd receipt.toDays 10

/-- Source: DL 15/2022 [decreto] art. 45 n.º 2 (vigor 1900-01-01). On non-conformity the CCDR asks
once for additional documents and fixes a period of at most 50 days, read as working days; the later
periods of the procedure are suspended meanwhile. -/
def additionalPeriodOk (requestsSoFar : Nat) (fixedDays : Nat) : Bool :=
  decide (requestsSoFar = 0) && decide (fixedDays ≤ 50)

/-- Source: DL 15/2022 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Last day to supply the additional
documents asked on `asked`, in the period fixed. -/
def additionalElementsDeadline (asked : Date) (fixedDays : Nat) : Day :=
  workingDaysEnd asked.toDays fixedDays

/-- Source: DL 15/2022 [decreto] art. 45 n.º 3 (vigor 1900-01-01). The procedure is closed when the
documents asked for (`asked`) are not supplied within the period, or are insufficient. -/
def procedureClosed (asked : Option Date) (fixedDays : Nat) (supplied : Option Date)
    (sufficient : Bool) (today : Date) : Bool :=
  asked.any fun a =>
    emFalta (Date.ofDays (additionalElementsDeadline a fixedDays)) today supplied ||
      (supplied.any (fun s => decide (s ≤ today)) && !sufficient)

/-- Source: DL 15/2022 [decreto] art. 45 n.º 4 (vigor 1900-01-01). Within five working days of
receiving the documents (those of n.º 1, or the additional ones), the CCDR informs the licensing
entity and opens a public consultation of 20 days. -/
def consultationOpenDeadline (documentsReceived : Date) : Day :=
  workingDaysEnd documentsReceived.toDays 5

/-- Source: DL 15/2022 [decreto] art. 45 n.º 4 (vigor 1900-01-01). The literal trigger: only the
receipt of the «elementos ... no n.º 2», the additional ones, which are also those of n.º 3. -/
def literalOpenDeadline (additionalReceived : Option Date) : Option Day :=
  additionalReceived.map consultationOpenDeadline

/-- Source: DL 15/2022 [decreto] art. 45 n.º 4 (vigor 1900-01-01). The public consultation runs for
20 working days from its opening. -/
def consultationEnd (opened : Date) : Day := workingDaysEnd opened.toDays 20

/-- Source: DL 15/2022 [decreto] art. 45 n.º 5 (vigor 1900-01-01). The CCDR writes the consultation
report within 10 working days. -/
def reportDeadline (consultationEnded : Date) : Day := workingDaysEnd consultationEnded.toDays 10

/-- Source: DL 15/2022 [decreto] art. 45 n.º 6 (vigor 1900-01-01). The consulted entities have 20
working days to pronounce themselves, unless specific legislation sets another period. -/
def entityDeadline (consulted : Date) (specific : Option Nat) : Day :=
  workingDaysEnd consulted.toDays (specific.getD 20)

/-- Source: DL 15/2022 [decreto] art. 45 n.º 8 (vigor 1900-01-01). No opinion within the n.º 6
period, counted from the day the consultation was promoted, is a favourable opinion, from the day
after. `opinion`: the date of the entity's opinion. -/
def deemedFavourable (consulted : Date) (specific : Option Nat) (opinion : Option Date)
    (today : Date) : Bool :=
  emFalta (Date.ofDays (entityDeadline consulted specific)) today opinion

/-- Source: DL 15/2022 [decreto] art. 45 n.º 9 (vigor 1900-01-01). The consultations are dispensed when the applicant
files opinions no more than one year old. -/
def consultationDispensed (opinionDate filed : Date) : Bool := decide (filed ≤ addYears opinionDate 1)

/-- Counted from the first delivery, the 5 working days of n.º 4 end before the 10 of n.º 1 to check
conformity, so the consultation must be opened before the check period ends. -/
theorem check_vs_opening (hA : Adequate calendario.biz) (receipt : Date) :
    consultationOpenDeadline receipt < conformityCheckDeadline receipt :=
  working_days_strict hA _ (j := 4) (k := 9) (by decide)

/-- **Finding.** Read literally, n.º 4 gives a day to open the consultation only when additional
documents were supplied: a file that conforms when first delivered has none. -/
theorem literal_remission_no_opening_date (additionalReceived : Option Date) :
    literalOpenDeadline additionalReceived = none ↔ additionalReceived = none := by
  cases additionalReceived <;> simp [literalOpenDeadline]

/-- From 2 March 2026: the check ends on the 16th, the consultation opens by the 9th, and 50 days to
supply documents end on 13 May. -/
example : conformityCheckDeadline ⟨2026, 3, 2⟩ = Date.toDays ⟨2026, 3, 16⟩ ∧
    consultationOpenDeadline ⟨2026, 3, 2⟩ = Date.toDays ⟨2026, 3, 9⟩ ∧
    additionalElementsDeadline ⟨2026, 3, 2⟩ 50 = Date.toDays ⟨2026, 5, 13⟩ := by
  decide +kernel

/-- Documents supplied on 13 May are in time; on the 14th the procedure is closed. -/
example : [13, 14].map (fun d => procedureClosed (some ⟨2026, 3, 2⟩) 50
      (some ⟨2026, 5, d⟩) true ⟨2026, 5, 20⟩) = [false, true] := by
  decide +kernel

/-- Consulted on 2 March 2026, an entity has until the 30th. A later opinion does not undo the
favourable one. -/
example : [30, 31].map (fun d => deemedFavourable ⟨2026, 3, 2⟩ none none ⟨2026, 3, d⟩) =
      [false, true] ∧
    deemedFavourable ⟨2026, 3, 2⟩ none (some ⟨2026, 3, 30⟩) ⟨2026, 4, 10⟩ = false ∧
    deemedFavourable ⟨2026, 3, 2⟩ none (some ⟨2026, 3, 31⟩) ⟨2026, 4, 10⟩ = true := by
  decide +kernel

/-- Without an extra request already made, a single request up to 50 days is allowed; a second request never is. -/
theorem second_request_never_ok (n d : Nat) (h : n ≠ 0) : additionalPeriodOk n d = false := by
  simp [additionalPeriodOk, h]

/-! ## Art. 46 — decision on the incidences procedure -/

/-- Source: DL 15/2022 [decreto] art. 46 n.º 1 (vigor 1900-01-01). The CCDR decides within 20
working days of the consultation report or of the entities' pronouncement, whichever is later. -/
def decisionDeadline (report entities : Date) : Day :=
  workingDaysEnd (max report.toDays entities.toDays) 20

/-- Source: DL 15/2022 [decreto] art. 46 n.º 2 (vigor 1900-01-01). With no decision in time, the
application is tacitly granted. `decision`: the date of the CCDR's decision. -/
def tacitGrant (report entities : Date) (decision : Option Date) (today : Date) : Bool :=
  emFalta (Date.ofDays (decisionDeadline report entities)) today decision

/-- Source: DL 15/2022 [decreto] art. 46 n.º 3 (vigor 1900-01-01). The opinion under DL 140/99 art. 9 n.º 2 is dispensed
when the incidences decision, or where applicable the AIA, is favourable or conditionally favourable. -/
def opinionDispensed (incidencesFavourableOrConditional aiaFavourableOrConditional : Bool) : Bool :=
  incidencesFavourableOrConditional || aiaFavourableOrConditional

/-- With each act on its last day or earlier, no suspension and the general 20 days for the
entities, the decision is due at most 55 working days after the documents. -/
theorem decision_within_55_working_days (hA : Adequate calendario.biz)
    (docs opened ended report entities : Date)
    (hOpen : opened.toDays ≤ consultationOpenDeadline docs)
    (hEnd : ended.toDays ≤ consultationEnd opened)
    (hReport : report.toDays ≤ reportDeadline ended)
    (hEntities : entities.toDays ≤ entityDeadline opened none) :
    decisionDeadline report entities ≤ workingDaysEnd docs.toDays 55 := by
  have h25 := Nat.le_trans hEnd (working_days_chain hA (a := 4) hOpen 19)
  have h35 := Nat.le_trans hReport (working_days_chain hA (a := 24) h25 9)
  have hEnt : entities.toDays ≤ workingDaysEnd docs.toDays 35 :=
    Nat.le_trans (Nat.le_trans hEntities (working_days_chain hA (a := 4) hOpen 19))
      (working_days_mono _ (by decide))
  exact working_days_chain hA (a := 34) (Nat.max_le.mpr ⟨h35, hEnt⟩) 19

/-- Report and pronouncement on 2 March 2026: 20 working days end on the 30th. A decision dated
later does not undo the tacit grant. -/
example : [30, 31].map (fun d => tacitGrant ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ none ⟨2026, 3, d⟩) =
      [false, true] ∧
    tacitGrant ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ (some ⟨2026, 3, 30⟩) ⟨2026, 4, 10⟩ = false ∧
    tacitGrant ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ (some ⟨2026, 3, 31⟩) ⟨2026, 4, 10⟩ = true := by
  decide +kernel

/-! ## Art. 48 — urbanisation and building regime -/

/-- Kinds of installation of n.º 1. -/
inductive Install | plant | storage | upac
  deriving DecidableEq, Repr

/-- Result of art. 48 on prior control under the RJUE. -/
inductive Control | notSubject | priorCommunication | rjueArt6AG | outsideArt48
  deriving DecidableEq, Repr

/-- Facts of a project for art. 48. -/
structure Project48 where
  kind : Install
  /-- the plant's primary source is renewable (art. 3 hh)); not asked of storage or a UPAC -/
  renewable : Bool
  /-- installed power, in W -/
  powerW : Nat
  inZAER : Bool
  /-- PV panels on pre-existing built structures that are not buildings, or placed on the ground in delimited areas -/
  pvOnStructureOrDelimitedGround : Bool
  /-- the property is classified or in the process, or inside a classified set or site, or in a protection zone -/
  classifiedHeritage : Bool
  /-- the installation falls under art. 6.º-A n.º 1 g) of the RJUE -/
  rjue6AG : Bool

/-- Source: DL 15/2022 [decreto] art. 48 n.º 1 (vigor 2026-08-28). The projects of n.º 1: renewable
plants, storage installations and UPAC. -/
def inArt48 (p : Project48) : Bool :=
  match p.kind with
  | .plant => p.renewable
  | .storage | .upac => true

/-- Source: DL 15/2022 [decreto] art. 48 n.º 3 a) and n.º 4 (vigor 2026-08-28). PV panels on pre-existing structures or ground
in delimited areas are exempt, except on classified heritage. -/
def exemptA (p : Project48) : Bool := p.pvOnStructureOrDelimitedGround && !p.classifiedHeritage

/-- Source: DL 15/2022 [decreto] art. 48 n.º 3 b) (vigor 2026-08-28). Projects of n.º 1 with installed power of 1 MW or less. -/
def exemptB (p : Project48) : Bool := decide (p.powerW ≤ 1000000)

/-- Source: DL 15/2022 [decreto] art. 48 n.º 3 c) (vigor 2026-08-28). Renewable projects located in a ZAER. -/
def exemptC (p : Project48) : Bool := p.inZAER

/-- Source: DL 15/2022 [decreto] art. 48 n.º 3 (vigor 2026-08-28). Not subject to prior control
under the RJUE: a project of n.º 1 under a), b) or c). -/
def exemptFromRJUE (p : Project48) : Bool :=
  inArt48 p && (exemptA p || exemptB p || exemptC p)

/-- Source: DL 15/2022 [decreto] art. 48 n.º 1 (vigor 2026-08-28). Renewable plants, storage and
UPAC are subject to prior communication under the RJUE, unless exempt under n.º 3 or governed by
art. 6.º-A n.º 1 g) of the RJUE. A non-renewable plant is outside the article. -/
def control (p : Project48) : Control :=
  if !inArt48 p then .outsideArt48
  else if exemptFromRJUE p then .notSubject
  else if p.rjue6AG then .rjueArt6AG
  else .priorCommunication

/-- Source: DL 15/2022 [decreto] art. 48 n.º 6 (vigor 2026-08-28). A project exempt under n.º 3 that is subject to registration
or prior communication under this decree-law is preceded by notification of the municipality, with proof on the DGEG platform. -/
def needsMunicipalNotification (p : Project48) (subjectToRegistoOrComunicacao : Bool) : Bool :=
  exemptFromRJUE p && subjectToRegistoOrComunicacao

/-- Source: DL 15/2022 [decreto] art. 48 n.º 7 (vigor 2026-08-28). The notification states location, height and footprint, and
the declaration of responsibility. -/
def notificationComplete (location heightAndFootprint termoResponsabilidade : Bool) : Bool :=
  location && heightAndFootprint && termoResponsabilidade

/-- Every project of n.º 1 of 1 MW or less is exempt, classified heritage included (n.º 4 limits
only limb a). -/
theorem small_project_of_n1_exempt (p : Project48) (hr : inArt48 p = true)
    (h : p.powerW ≤ 1000000) : control p = .notSubject := by
  simp [control, exemptFromRJUE, exemptB, hr, h]

/-- A project of n.º 1 above 1 MW outside a ZAER with no PV exemption needs prior communication (or
6.º-A g) RJUE). -/
theorem large_outside_zaer (p : Project48) (hr : inArt48 p = true) (h : 1000000 < p.powerW)
    (hz : p.inZAER = false) (ha : exemptA p = false) : control p ≠ .notSubject := by
  have : ¬ p.powerW ≤ 1000000 := by omega
  simp [control, exemptFromRJUE, exemptB, exemptC, hr, this, hz, ha]
  split <;> simp

/-- A 900 kW gas plant is outside art. 48; a 900 kW storage installation is exempt. -/
example : control ⟨.plant, false, 900000, false, false, false, false⟩ = .outsideArt48 ∧
    control ⟨.storage, false, 900000, false, false, false, false⟩ = .notSubject := by
  decide

/-! ## Art. 49 — transfers to municipalities -/

/-- Source: DL 15/2022 [decreto] art. 49 n.º 1 and n.º 8 (vigor 2024-12-18). Applies to a renewable
plant or a storage installation with attributed connection power above 1 MVA; not to changes of the
title for repowering or over-equipment, nor to a title for hybridisation. -/
def transferApplies (storage renewable : Bool) (connKVA : Nat)
    (repoweringOrOverEquipmentChange hybridisationTitle : Bool) : Bool :=
  (storage || renewable) && decide (1000 < connKVA) &&
    !repoweringOrOverEquipmentChange && !hybridisationTitle

/-- Source: DL 15/2022 [decreto] art. 49 n.º 1 (vigor 2024-12-18). The UPAC handed over has
installed power equal to 1 % of the connection power: 10 W for each kVA. -/
def upacMeetsTransfer (connKVA upacW : Nat) : Bool := decide (upacW = 10 * connKVA)

/-- Source: DL 15/2022 [decreto] art. 49 n.º 1 (vigor 2024-12-18). The alternative: electric-vehicle
charging points «com capacidade equivalente», in public space and for public use. -/
def chargingPointsMeetTransfer (connKVA capacityW : Nat) (publicSpace publicUse : Bool) : Bool :=
  upacMeetsTransfer connKVA capacityW && publicSpace && publicUse

/-- Source: DL 15/2022 [decreto] art. 49 n.º 3 (vigor 2024-12-18). The cash compensation the municipality may choose instead:
€ 1 500 per MVA of attributed connection power, that is 150 cents per kVA, in cents. -/
def cashCompensationCents (connKVA : Nat) : Nat := 150 * connKVA

/-- Source: DL 15/2022 [decreto] art. 49 n.º 7 (vigor 2024-12-18). With several municipalities, the transfer or compensation is
proportional to the area of each; this is the numerator of the share over the total area. -/
def municipalityShareNumerator (totalCents areaOfMunicipality : Nat) : Nat := totalCents * areaOfMunicipality

/-- Source: DL 15/2022 [decreto] art. 49 n.º 5 (vigor 2024-12-18). The signed protocol, concluded between the production licence
and the operating licence, is a requirement for issuing the operating licence (when the transfer applies). -/
def operatingLicenceMayIssue (transferApplies protocolSigned : Bool) : Bool := !transferApplies || protocolSigned

/-- The shares of the municipalities add up to the whole compensation, when their areas add up to the total area. -/
theorem shares_sum (total : Nat) (areas : List Nat) :
    ((areas.map (municipalityShareNumerator total)).foldr (· + ·) 0) = total * areas.foldr (· + ·) 0 := by
  induction areas with
  | nil => simp
  | cons a t ih =>
    simp only [List.map, List.foldr, municipalityShareNumerator] at *
    rw [ih, Nat.mul_add]

/-- At exactly 1 MVA nothing is due, one kVA above it the compensation is 150 000 + 150 cents. -/
theorem threshold_1MVA :
    transferApplies false true 1000 false false = false ∧
    transferApplies false true 1001 false false = true ∧
    cashCompensationCents 1000 = 150000 := by decide

/-- A 2 MVA gas plant owes nothing, storage of the same size does; for 1 050 kVA the UPAC is of
10,5 kW. -/
example : transferApplies false false 2000 false false = false ∧
    transferApplies true false 2000 false false = true ∧
    upacMeetsTransfer 1050 10500 = true := by
  decide

/-- The protocol requirement does not bind when the transfer does not apply. -/
theorem no_protocol_needed_if_not_applicable (p : Bool) : operatingLicenceMayIssue false p = true := by
  simp [operatingLicenceMayIssue]

/-! ## Art. 50 — national agricultural reserve (RAN) -/

/-- Source: DL 15/2022 [decreto] art. 50 n.º 1 (vigor 2026-08-28). A request to the regional RAN entities for a project covering
RAN land under DL 73/2009 art. 22 n.º 1 d) must be accompanied by an agricultural development project. -/
def ranRequestComplete (coversRAN : Bool) (agriculturalProjectAttached : Bool) : Bool :=
  !coversRAN || agriculturalProjectAttached

/-- Source: DL 15/2022 [decreto] art. 50 n.º 2 (vigor 2026-08-28). In the perimeter of a renewable
plant and its lines, RAN areas are deemed usable for renewable production when under 10 % of the
total contracted area and under 1 hectare (10 000 m²). Areas in m². -/
def ranAreaDeemedUsable (renewablePlant : Bool) (ranM2 totalContractedM2 : Nat) : Bool :=
  renewablePlant && decide (10 * ranM2 < totalContractedM2) && decide (ranM2 < 10000)

/-- Source: DL 15/2022 [decreto] art. 50 n.º 3 (vigor 2026-08-28). Compliance with DL 73/2009 art. 22 is presumed when use of RAN
for supports and for the passage of internal and connection lines imposes no easement restriction harming the dominant crop. -/
def ranRequirementsPresumed (easementHarmsDominantCrop : Bool) : Bool := !easementHarmsDominantCrop

/-- Source: DL 15/2022 [decreto] art. 50 n.º 4 (vigor 2026-08-28). Agrivoltaic systems on RAN count as part of the agricultural
activity if they respect the rules of the regulations (arts. 244 and 245) and the land keeps its agricultural aptitude. -/
def agrivoltaicIsAgricultural (respectsRegulations keepsAptitude : Bool) : Bool := respectsRegulations && keepsAptitude

/-- A RAN area of 1 hectare or more is never deemed usable, however large the contracted area. -/
theorem one_hectare_never (renewablePlant : Bool) (ran total : Nat) (h : 10000 ≤ ran) :
    ranAreaDeemedUsable renewablePlant ran total = false := by
  simp [ranAreaDeemedUsable]
  omega

/-- Both conditions are strict: exactly 10 % of the area is not enough. -/
theorem ten_percent_strict :
    ranAreaDeemedUsable true 5000 50000 = false ∧ ranAreaDeemedUsable true 4999 50000 = true := by
  decide

example : ranAreaDeemedUsable false 4999 50000 = false := by decide

/-! ## Art. 57 — certification and connection -/

/-- Source: DL 15/2022 [decreto] art. 57 n.º 4 (vigor 2024-12-18). Filing and paying the inspection request determine the issue
of a provisional operating certificate. -/
def provisionalCertificate (filed paid : Bool) : Bool := filed && paid

/-- Source: DL 15/2022 [decreto] art. 57 n.º 5 (vigor 2024-12-18). Last day to refuse the
certificate: 10 working days after the inspection report is submitted. -/
def certificateRefusalDeadline (report : Date) : Day := workingDaysEnd report.toDays 10

/-- Source: DL 15/2022 [decreto] art. 57 n.º 5 (vigor 2024-12-18). With a report attesting
conformity and no refusal in the period, the certificate is deemed granted and the definitive
connection authorised. `refusal`: the date of a refusal. -/
def certificateDeemedGranted (report : Date) (reportAttestsConformity : Bool)
    (refusal : Option Date) (today : Date) : Bool :=
  reportAttestsConformity &&
    emFalta (Date.ofDays (certificateRefusalDeadline report)) today refusal

/-- Source: DL 15/2022 [decreto] art. 57 n.º 8 (vigor 2024-12-18). Periodic inspections every eight
years: the last day for the next one, passed from a Sunday or holiday (CC art. 279 e)). -/
def nextPeriodicInspection (last : Date) : Date := passaFim (addYears last 8)

/-- Source: DL 15/2022 [decreto] art. 57 n.º 10 (vigor 2024-12-18). Missing the periodic inspection
for a cause attributable to the holder leads to revocation of the registration by DGEG under art. 58
n.º 4. `inspection`: the date of the inspection that followed `last`. -/
def periodicInspectionLeadsToRevocation (today last : Date) (inspection : Option Date)
    (attributable : Bool) : Bool :=
  attributable && emFalta (nextPeriodicInspection last) today inspection

/-- Report of 2 March 2026: the period to refuse ends on the 16th. A later refusal comes too late.
-/
example : [13, 16, 17].map (fun d =>
      certificateDeemedGranted ⟨2026, 3, 2⟩ true none ⟨2026, 3, d⟩) = [false, false, true] ∧
    [16, 17].map (fun d =>
      certificateDeemedGranted ⟨2026, 3, 2⟩ true (some ⟨2026, 3, d⟩) ⟨2026, 4, 10⟩) =
      [false, true] := by
  decide +kernel

/-- Eight years from 1 March 2018 end on a Sunday, so the inspection of Monday the 2nd is in time.
-/
example : [2, 3].map (fun d => periodicInspectionLeadsToRevocation ⟨2026, 4, 1⟩ ⟨2018, 3, 1⟩
      (some ⟨2026, 3, d⟩) true) = [false, true] := by
  decide +kernel

/-! ## Art. 64 — energy of over-equipment -/

/-- Source: DL 15/2022 [decreto] art. 64 n.º 1 (vigor 1900-01-01). All renewable plants may be over-equipped, except hydroelectric
developments with connection power above 10 MVA. -/
def mayOverEquip (renewable hydro : Bool) (connVA : Nat) : Bool :=
  renewable && !(hydro && decide (10000000 < connVA))

/-- Source: DL 15/2022 [decreto] art. 64 n.º 2 (vigor 1900-01-01). The connection power attributed to the plant is unchanged by the
over-equipment and the injection of its energy. -/
def connectionPowerAfterOverEquip (before : Nat) : Nat := before

/-- A hydro plant of exactly 10 MVA may be over-equipped; one VA more may not. -/
theorem hydro_10MVA_boundary :
    mayOverEquip true true 10000000 = true ∧ mayOverEquip true true 10000001 = false := by decide

/-! ## Art. 69 — legal separation of over-equipment -/

/-- Source: DL 15/2022 [decreto] art. 69 n.º 1 and n.º 2 (vigor 1900-01-01). Over-equipment may be separated into a distinct legal
person controlled by the holder of the plant, with a contract between them presented to the licensing entity. -/
def separationValid (distinctPerson controlledByHolder contractPresented : Bool) : Bool :=
  distinctPerson && controlledByHolder && contractPresented

/-- Source: DL 15/2022 [decreto] art. 69 n.º 9 (vigor 1900-01-01). When the contract ends and
neither integration nor transformation (n.º 7) occurs within the following 30 working days, the
effects of the title cease for the over-equipment. -/
def effectsCease (contractEnd : Date) (integratedOn : Option Date) (today : Date) : Bool :=
  emFalta (Date.ofDays (workingDaysEnd contractEnd.toDays 30)) today integratedOn

/-- Source: DL 15/2022 [decreto] art. 69 n.º 10 (vigor 1900-01-01). When the over-equipment becomes an independent plant, its injection
capacity is secured and the remaining capacity is freed for new allocation. -/
def remainingCapacity (totalCapacity overEquipmentCapacity : Nat) : Nat := totalCapacity - overEquipmentCapacity

/-- Contract ended on 2 March 2026: the 30th working day is 14 April. Integration that day saves the
over-equipment, the next day does not. -/
example : [14, 15].map (fun d => effectsCease ⟨2026, 3, 2⟩ none ⟨2026, 4, d⟩) = [false, true] ∧
    [14, 15].map (fun d =>
      effectsCease ⟨2026, 3, 2⟩ (some ⟨2026, 4, d⟩) ⟨2026, 4, 20⟩) = [false, true] := by
  decide +kernel

/-! ## Art. 81-A — operating certificate for UPAC -/

/-- Source: DL 15/2022 [decreto] art. 81-A n.º 1 (vigor 1900-01-01). Reading A: «com exceção do
prazo previsto no n.º 4» excludes nothing, as art. 57 n.º 4 has no period; the 10 days of n.º 5
apply. -/
def upacCertificateWithPeriod (report : Date) (reportAttestsConformity : Bool)
    (refusal : Option Date) (today : Date) : Bool :=
  certificateDeemedGranted report reportAttestsConformity refusal today

/-- Source: DL 15/2022 [decreto] art. 81-A n.º 1 (vigor 1900-01-01). Reading B: the exception
removes the 10 days of art. 57 n.º 5, so a conforming report gives the certificate at once, unless
refused by that day. -/
def upacCertificateNoPeriod (report : Date) (reportAttestsConformity : Bool)
    (refusal : Option Date) (today : Date) : Bool :=
  reportAttestsConformity && decide (report ≤ today) &&
    !(refusal.any fun d => decide (d ≤ report))

/-- **Finding.** On the day of a conforming report the certificate exists under reading B only. -/
theorem upac_readings_differ :
    upacCertificateNoPeriod ⟨2026, 3, 2⟩ true none ⟨2026, 3, 2⟩ = true ∧
    upacCertificateWithPeriod ⟨2026, 3, 2⟩ true none ⟨2026, 3, 2⟩ = false := by
  decide +kernel

/-- Source: DL 15/2022 [decreto] art. 81-A n.º 2 (vigor 1900-01-01). DGEG may audit the procedures up to two years after they end. -/
def auditable (concluded today : Date) : Bool := decide (today ≤ addYears concluded 2)

/-- Source: DL 15/2022 [decreto] art. 81-A n.º 3 and n.º 4 (vigor 1900-01-01). On an irregularity
DGEG notifies the holder to regularise within 30 working days at most, extendable once, on request,
by `ext` working days (the text fixes no length); failing which the certificate is revoked. -/
def regularisationDeadline (notified : Date) (extensionsGranted ext : Nat) : Option Day :=
  if extensionsGranted ≤ 1 then
    some (workingDaysEnd notified.toDays (30 + (if extensionsGranted = 1 then ext else 0)))
  else none

/-- A second extension is not available. -/
theorem no_second_extension (n : Date) (e : Nat) : regularisationDeadline n 2 e = none := by
  simp [regularisationDeadline]

example : regularisationDeadline ⟨2026, 3, 2⟩ 0 0 = some (Date.toDays ⟨2026, 4, 14⟩) := by
  decide +kernel

/-! ## Art. 82 — changes to the self-consumption prior-control procedure -/

/-- A change to a UPAC. -/
structure UpacChange where
  relocated : Bool
  /-- the conditions of connection to the RESP are kept after relocation -/
  connectionKept : Bool
  powerChanged : Bool
  /-- the power change alters the form of prior control -/
  changesForm : Bool
  /-- installed power, in W, before the change -/
  powerBeforeW : Nat
  /-- absolute power change, in W -/
  deltaW : Nat
  /-- the maximum RESP injection capacity of the title is respected -/
  injectionCapRespected : Bool

/-- Source: DL 15/2022 [decreto] art. 82 n.º 1 a) (vigor 1900-01-01). Relocating the UPAC when the connection conditions are not kept. -/
def substantialA (c : UpacChange) : Bool := c.relocated && !c.connectionKept

/-- Source: DL 15/2022 [decreto] art. 82 n.º 1 b) (vigor 1900-01-01). A power change that alters the form of prior control, except for
a UPAC above 1 MW whose change does not exceed 20 % of installed power and respects the title's maximum injection capacity. -/
def substantialB (c : UpacChange) : Bool :=
  c.powerChanged && c.changesForm &&
  !(decide (1000000 < c.powerBeforeW) && decide (5 * c.deltaW ≤ c.powerBeforeW) && c.injectionCapRespected)

/-- Source: DL 15/2022 [decreto] art. 82 n.º 1 (vigor 1900-01-01). A substantial alteration to the prior-control procedure. -/
def substantial (c : UpacChange) : Bool := substantialA c || substantialB c

/-- Source: DL 15/2022 [decreto] art. 82 n.º 2 (vigor 1900-01-01), broad reading. A non-substantial relocation or power change needs a new inspection. -/
def reinspection (c : UpacChange) : Bool := !substantial c && (c.relocated || c.powerChanged)

/-- Source: DL 15/2022 [decreto] art. 82 n.º 2 (vigor 1900-01-01), narrow reading. Relocation, and only those power changes inside the
20 % band of a UPAC above 1 MW, need a new inspection. -/
def reinspectionNarrow (c : UpacChange) : Bool :=
  !substantial c && (c.relocated ||
    (c.powerChanged && decide (1000000 < c.powerBeforeW) && decide (5 * c.deltaW ≤ c.powerBeforeW) && c.injectionCapRespected))

/-- Source: DL 15/2022 [decreto] art. 82 n.º 3 (vigor 1900-01-01). The inspection is inserted in the platform, failing which the alteration
is rejected. -/
def alterationRejected (c : UpacChange) (inspectionInserted : Bool) : Bool := reinspection c && !inspectionInserted

/-- The two readings of n.º 2 b) differ: a small UPAC whose power rises with no change of form needs a new inspection on the broad
reading only. -/
theorem reinspection_readings_differ :
    ∃ c : UpacChange, reinspection c = true ∧ reinspectionNarrow c = false :=
  ⟨⟨false, true, true, false, 5000, 1000, true⟩, by decide⟩

/-- Whatever the reading, a substantial alteration never needs the n.º 2 inspection (it is a new procedure instead). -/
theorem substantial_no_reinspection (c : UpacChange) (h : substantial c = true) :
    reinspection c = false ∧ reinspectionNarrow c = false := by
  simp [reinspection, reinspectionNarrow, h]

/-- The narrow reading implies the broad one. -/
theorem narrow_implies_broad (c : UpacChange) (h : reinspectionNarrow c = true) : reinspection c = true := by
  simp only [reinspection, reinspectionNarrow] at *
  revert h
  cases substantial c <;> simp
  intro h
  rcases h with h | ⟨⟨⟨h1, _⟩, _⟩, _⟩
  · simp [h]
  · simp [h1]

/-! ## Art. 84 — installers of self-consumption units -/

/-- Source: DL 15/2022 [decreto] art. 84 n.º 1 and n.º 2 (vigor 2026-08-28). A UPAC above 800 W must be installed by a qualified installer or
responsible technician, except a UPAC of certified equipment that needs no installation and has installed capacity below 1,5 kW. -/
def installerRequired (powerW : Nat) (needsInstallation certified : Bool) : Bool :=
  decide (800 < powerW) && !(!needsInstallation && certified && decide (powerW < 1500))

/-- Source: DL 15/2022 [decreto] art. 84 n.º 4 (vigor 2026-08-28). The installer must ensure that the UPAC is exempt from prior control or
duly registered or licensed. -/
def installerMustCheckTitle (upacExemptOrTitled : Bool) : Bool := upacExemptOrTitled

/-- Source: DL 15/2022 [decreto] art. 84 n.º 6 (vigor 2026-08-28). The installer declares on the platform the installed power, the technology,
and the parish and municipality of each UPAC installed. -/
def declarationComplete (power technology parish municipality : Bool) : Bool := power && technology && parish && municipality

/-- At or below 800 W no installer is required; from 1,5 kW up one always is. -/
theorem installer_bounds (n c : Bool) :
    installerRequired 800 n c = false ∧ (∀ p, 1500 ≤ p → installerRequired p n c = true) := by
  refine ⟨by simp [installerRequired], fun p hp => ?_⟩
  have h1 : 800 < p := by omega
  have h2 : ¬ p < 1500 := by omega
  simp [installerRequired, h1, h2]

/-! ## Art. 85 — UPAC in the common parts of a building -/

/-- Source: DL 15/2022 [decreto] art. 85 n.º 2 (vigor 1900-01-01). Prior communication to the condominium administration (and the owner) is
given at least 60 days before the intended installation date. -/
def noticeInTime (notice installation : Day) : Bool := decide (notice + 60 ≤ installation)

/-- Grounds of opposition (n.º 4 a to d). -/
structure OppositionGrounds where
  harmsArchitecturalLine : Bool
  disproportionatelyRestrictsOthers : Bool
  blocksAccessToEquipment : Bool
  endangersPeopleOrProperty : Bool

/-- Source: DL 15/2022 [decreto] art. 85 n.º 4 (vigor 1900-01-01). Last day to oppose: 20 days from
receipt of the communication, passed from a Sunday or holiday (CC art. 279 e)). -/
def oppositionEnd (received : Date) : Date := passaFim (Date.addDays received 20)

/-- Source: DL 15/2022 [decreto] art. 85 n.º 4 (vigor 1900-01-01). The administration or the owner
may oppose in that period, and only on one of the four listed grounds. -/
def oppositionValid (g : OppositionGrounds) (received opposed : Date) : Bool :=
  (g.harmsArchitecturalLine || g.disproportionatelyRestrictsOthers || g.blocksAccessToEquipment ||
      g.endangersPeopleOrProperty) && decide (opposed ≤ oppositionEnd received)

/-- Source: DL 15/2022 [decreto] art. 85 n.º 5 (vigor 1900-01-01). An appeal to the assembly is
convened as soon as possible and at most 30 days after it was requested, the end passing from a
Sunday or holiday. -/
def assemblyLatest (requested : Date) : Date := passaFim (Date.addDays requested 30)

/-- Source: DL 15/2022 [decreto] art. 85 n.º 6 (vigor 1900-01-01). With no reply (`reply`: its date)
in the 20 days of n.º 4, the communication is title to occupy the common part, from the day after.
The title does not waive the 60 days of notice of n.º 2 (`noticeInTime`). -/
def communicationIsTitle (received : Date) (reply : Option Date) (today : Date) : Bool :=
  emFalta (oppositionEnd received) today reply

/-- Source: DL 15/2022 [decreto] art. 85 n.º 7 (vigor 1900-01-01). Dismantling is preceded by communication at least 60 days ahead. -/
def dismantlingNoticeInTime (notice dismantling : Day) : Bool := decide (notice + 60 ≤ dismantling)

/-- An opposition on its last day and an appeal requested that same day still give an assembly
within the 60 days of notice, whatever the day of 2026 on which the communication arrived. -/
theorem appeal_fits_notice_2026 :
    (List.range 365).all (fun i =>
      let received := Date.addDays ⟨2026, 1, 1⟩ i
      decide ((assemblyLatest (oppositionEnd received)).toDays ≤ received.toDays + 60)) = true := by
  decide +kernel

/-- Received on 9 February 2026, the 20 days end on Sunday 1 March: a reply of Monday the 2nd is in
time, one of the 3rd is not. -/
example : [2, 3].map (fun d =>
      communicationIsTitle ⟨2026, 2, 9⟩ (some ⟨2026, 3, d⟩) ⟨2026, 4, 1⟩) = [false, true] ∧
    [2, 3].map (fun d => communicationIsTitle ⟨2026, 2, 9⟩ none ⟨2026, 3, d⟩) = [false, true] := by
  decide +kernel

/-! ## Art. 86 — collective self-consumption (ACC) -/

/-- Source: DL 15/2022 [decreto] art. 86 n.º 1 (vigor 2026-08-28). The internal regulation is
uploaded to the platform within three months of the UPAC entering operation, the end passing from a
Sunday or holiday (CC art. 279 e)). -/
def regulationDeadline (operationStart : Date) : Date := passaFim (addMonths operationStart 3)

/-- Source: DL 15/2022 [decreto] art. 86 n.º 7 (vigor 2026-08-28). The EGAC or a third party may hold or manage storage or renewable
production of up to 6 MW assigned to the ACC without being a self-consumer, unless it is one of the participants in the sharing. -/
def notSelfConsumer (capacityW : Nat) (isParticipantInSharing : Bool) : Bool :=
  decide (capacityW ≤ 6000000) && !isParticipantInSharing

/-- Housing served. -/
inductive Housing | singleFamily | apartmentBlock
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 86 n.º 8 (vigor 2026-08-28). The EGAC is subject, with adaptations, to art. 136 when the energy is shared
between households with installed capacity above 30 kW for single-family homes, or above 100 kW for apartment blocks. -/
def egacSubjectToArt136 (h : Housing) (capacityW : Nat) : Bool :=
  match h with
  | .singleFamily => decide (30000 < capacityW)
  | .apartmentBlock => decide (100000 < capacityW)

/-- Three months from 30 November end on the last day of February (29 or 28), both working days. -/
theorem regulation_clamped : regulationDeadline ⟨2023, 11, 30⟩ = ⟨2024, 2, 29⟩ ∧
    regulationDeadline ⟨2024, 11, 30⟩ = ⟨2025, 2, 28⟩ := by decide +kernel

/-- In operation on 1 February 2026: 1 May is a holiday, so the last day is Saturday the 2nd. -/
example : regulationDeadline ⟨2026, 2, 1⟩ = ⟨2026, 5, 2⟩ := by decide +kernel

/-! ## Art. 87 — energy sharing -/

/-- Source: DL 15/2022 [decreto] art. 87 n.º 1 (vigor 2026-08-28). Without the EGAC's communication of a sharing mode, the network operator
splits the UPAC's production pro rata to each installation's measured consumption. This is the numerator (production times own
consumption) over the denominator (total consumption). -/
def defaultShareNumerator (production ownConsumption : Nat) : Nat := production * ownConsumption

/-- Source: DL 15/2022 [decreto] art. 87 n.º 12 (vigor 2026-08-28). When a participating final customer is larger than an SME, the installed
capacity of the production installation associated with the sharing is at most 6 MW. -/
def sharingCapacityOk (anyLargerThanSME : Bool) (capacityW : Nat) : Bool :=
  !anyLargerThanSME || decide (capacityW ≤ 6000000)

/-- The default shares add up to the whole production: the numerators sum to production times total consumption. -/
theorem default_shares_sum (production : Nat) (consumptions : List Nat) :
    ((consumptions.map (defaultShareNumerator production)).foldr (· + ·) 0) =
      production * consumptions.foldr (· + ·) 0 := by
  induction consumptions with
  | nil => simp
  | cons a t ih =>
    simp only [List.map, List.foldr, defaultShareNumerator] at *
    rw [ih, Nat.mul_add]

/-- Art. 86 n.º 7 allows the EGAC 6 MW without being a self-consumer; art. 87 n.º 12 caps the sharing installation at 6 MW only when a
non-SME takes part: for SMEs only, no cap is stated in art. 87. -/
theorem no_cap_for_sme_only (cap : Nat) : sharingCapacityOk false cap = true := by
  simp [sharingCapacityOk]

/-! ## Art. 89 — self-billing -/

/-- Source: DL 15/2022 [decreto] art. 89 n.º 3 (vigor 1900-01-01). The self-billing option of n.º 1 and the reporting of n.º 2 apply to the
transaction of electricity from a plant or UPAC of up to 1 MW installed power. -/
def selfBillingApplies (powerW : Nat) : Bool := decide (powerW ≤ 1000000)

/-! ## Art. 91 — measurement equipment -/

/-- Source: DL 15/2022 [decreto] art. 91 n.º 2 (vigor 1900-01-01). Plants and stand-alone storage above 1 MW installed power, and UPAC injecting more
than 1 MVA of surplus, must have the communication systems and channels defined by the global SEN manager (real-time measures and
remote control commands). -/
def mustHaveRealTimeChannels (isUpac : Bool) (installedW surplusInjectionVA : Nat) : Bool :=
  if isUpac then decide (1000000 < surplusInjectionVA) else decide (1000000 < installedW)

/-! ## Art. 94 — metering in storage -/

/-- Source: DL 15/2022 [decreto] art. 94 (vigor 1900-01-01). For issuing guarantees of origin, storage directly connected to the RESP, charging from it,
above 4 kW and associated with a production installation, must have remote metering that separates the energy of the production
from that of the storage equipment. -/
def storageNeedsSegregatedMetering (directRESP chargesFromRESP : Bool) (powerW : Nat) (associatedToProduction : Bool) : Bool :=
  directRESP && chargesFromRESP && decide (4000 < powerW) && associatedToProduction

end Law.Acts.DL_15_2022.P002
