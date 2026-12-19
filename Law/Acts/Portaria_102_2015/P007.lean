import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 102/2015 — additional energy injection and wind over-equipment (sobre-equipamento)

All text from `data/dre.sqlite3`, Portaria 102/2015 [decreto].

## Articles formalized
* art. 2 (procedure for injecting additional energy): 20 working-day technical evaluation (n.º 3),
  tacit favourable outcome after 20 / 25 working days (n.º 5, RND), pronouncement / reconsideration /
  complaint chain 10 + 10 + 10 working days (n.ºs 7–8), DGEG decision in 20 working days with the
  hearing suspending the count (n.º 9), works within 20 working days of the applicable trigger (n.º 11)
  with 3 working days' notice (n.º 12).
* art. 3 (technical criteria): communication means as a condition (n.º 1 a), pro-rata allocation
  (rateio) of the available reception capacity in proportion to the additional powers (n.º 1 b),
  15-minute adjustment window after an interruption instruction (n.º 5), update of the rateio within
  18 months (n.º 8).
* art. 6 (preliminary check): 10 working days to check; 10 working days to cure deficiencies under
  penalty of liminary rejection, suspending the appreciation (n.ºs 1–3); edicts within 20 working
  days only when the project had no AIA / AIncA (n.ºs 4–5); 10 working days for interested parties
  from publication or posting (n.º 6).
* art. 7: 22 working days for the network operator and ERSE; ERSE consultation waived if the general
  remuneration regime is chosen (n.ºs 1, 3, 4).
* art. 8: decision 22 working days after the later of the last entity deadline and the last edict
  publication, once instruction is complete and the fee paid (n.º 1); refusal on public/consumer
  interest (n.º 2, judgment input); favourable or conditionally favourable = granted (n.º 3);
  refusal entails automatic refusal of the legal separation (n.º 5).
* art. 9 n.ºs 3–4: suspension of the installation period between authorisation and RECAPE, capped at
  six months.
* art. 10: installation period of 2 years, or 3 years under AIA / AIncA / public procurement, from the
  installation authorisation or, if separation is authorised, from that authorisation (n.º 3);
  extension by at most half, not on grounds imputable to the holder or to market evolution (n.º 2).
* art. 11: decision in 15 working days after the inspection report (n.º 3); refusal grounds (n.º 4);
  provisional operation for at most 90 days (n.º 5); retroactive licence (n.º 6).
* art. 12: waiver of separate telemetering when its cost exceeds 5 % of the over-equipment investment
  (n.ºs 1–2), only for non-separated over-equipment; choice of model a) / b) (n.º 3).
* art. 15: extra fees of 60 € (separation) and 45 € (telemetering waiver), payable within 5 working
  days of liquidation.

## Modelling choices
* Periods in *dias úteis* are counted on an abstract working-day index (day 0 = the triggering act);
  `calEnd` maps a working-day period to a calendar day via the CPA regime of `Law.Prazos.cpaEnd`
  (DL 4/2015 art. 87), for any holiday calendar.
* Periods in months use `Law.Prazos.addMonths`; plain "dias" (art. 11 n.º 5) are kept as day counts.
* Judgment calls ("por motivos alheios ao produtor", "desfavorável ao interesse público", "facto
  imputável ao titular") are `Bool` inputs.
* Rateio shares use floor division (the text does not say how to round); `rateio_sum_le` shows the
  allocation never exceeds the available capacity, `rateio_share_le` that nobody gets more than
  requested.

## Theorems
* `tacit_rnd_after_evaluation`: for every calendar, the RND tacit-approval date (25 working days) is
  never before the end of the 20-working-day evaluation of n.º 3; for RND there is a window of 5
  working days where the evaluation is overdue but no tacit approval has formed.
* `favourable_works_bound`: on the favourable / tacit path, works must be done within 40 (RNT) or
  45 (RND) working days of the communication.
* `dgeg_decision_bound`: on the complaint path, DGEG must decide within 70 / 75 working days plus the
  hearing time.
* `rateio_sum_le`, `rateio_share_le`, `rateio_mono`.
* `suspension_le_six_months`, `max_installation_period`: 36 or 54 months at most, plus suspension.
* `waiver_threshold_exact`: exactly 5 % is not disproportionate.
* `separation_needs_overequipment`.

## Notes (not findings)
* art. 10 n.º 1 refers to "a suspensão prevista nos n.os 5 e 6 do artigo anterior", but art. 9 has only
  four numbers; the suspension is in art. 9 n.ºs 3–4, which operate of their own force, so the
  slip changes nothing (we apply art. 9 n.ºs 3–4). Its reference to "n.º 3" is to the separation start
  date, not a suspension.
* art. 2 n.º 11 a) refers to the favourable answer "nos termos do n.º 3"; the answer is given under n.º 4.
* art. 7 n.º 2 (art. 3 applies to over-equipment) is covered by the art. 3 definitions.

## Left out
art. 2 n.ºs 1–2, 6, 10, 13 (communications and content); art. 3 n.ºs 2–4, 6–7, 9 (protocols);
art. 6 n.º 7 and art. 9 n.º 1 (content lists); art. 8 n.ºs 4, 6–7; art. 11 n.ºs 1–2, 7; art. 12 n.º 4;
art. 15 n.º 1 (sends to the fees of the centre). Arts. 13–14 are triaged (formulas missing).
-/

namespace Law.Acts.Portaria_102_2015.P007

open Law Law.Prazos

/-- Working-day period `n` starting at calendar day `s` (`Date.toDays`), CPA regime, calendar `C`. -/
def calEnd (C : Cal) (s n : Nat) : Nat := cpaEnd C false s n

/-! ## Art. 2 — injection of additional energy -/

/-- Grid to which the power plant is connected: transmission/other (`rnt`) or the RND. -/
inductive Grid | rnt | rnd
  deriving DecidableEq, Repr

/-- Source: Portaria 102/2015 [decreto] art. 2 n.º 3 (vigor 1900-01-01). GTGS (and ORD if RND)
evaluate the technical viability within 20 working days of the communication. -/
def evaluationDays : Nat := 20

/-- Source: Portaria 102/2015 [decreto] art. 2 n.º 5 (vigor 1900-01-01). Without an answer by 20
working days (25 if connected to the RND), technical conditions are deemed favourable. -/
def tacitDays : Grid → Nat
  | .rnt => 20
  | .rnd => 25

/-- Outcome of the evaluation phase (art. 2 n.ºs 4–5). `answer` = working day and content
(`true` = favourable) of the operator's answer, if any. -/
inductive Outcome | favourable | unfavourable | tacitFavourable | pending
  deriving DecidableEq, Repr

/-- Source: Portaria 102/2015 [decreto] art. 2 n.ºs 4–5 (vigor 1900-01-01). Outcome at working day
`t` after the communication: an answer given counts; silence up to the end of the n.º 5 period means
favourable conditions. -/
def outcome (g : Grid) (answer : Option (Nat × Bool)) (t : Nat) : Outcome :=
  match answer with
  | some (d, fav) =>
      if d ≤ tacitDays g ∧ d ≤ t then (if fav then .favourable else .unfavourable)
      else if tacitDays g ≤ t then .tacitFavourable else .pending
  | none => if tacitDays g ≤ t then .tacitFavourable else .pending

/-- Source: Portaria 102/2015 [decreto] art. 2 n.ºs 7–8 (vigor 1900-01-01). After an unfavourable
answer: 10 working days to pronounce, the operator confirms or changes in the next 10, the holder may
complain to DGEG in the next 10. -/
def pronounceDays : Nat := 10
def reconsiderDays : Nat := 10
def complaintDays : Nat := 10

/-- Source: Portaria 102/2015 [decreto] art. 2 n.º 9 (vigor 1900-01-01). DGEG decides within 20
working days of the complaint; the count is suspended while GTGS/ORD are heard. Result: last working
day for the decision, counted from the complaint. -/
def dgegDecisionDeadline (complaintDay hearingDays : Nat) : Nat := complaintDay + 20 + hearingDays

/-- Source: Portaria 102/2015 [decreto] art. 2 n.º 11 a)–c) (vigor 1900-01-01). The network operator
does the regulation/inspection works within 20 working days of the trigger: a) the favourable or
tacit answer, b) the favourable DGEG decision, c) the holder's information that the measures are
implemented. -/
inductive WorksTrigger | answer | dgeg | measuresDone
def worksDeadline (_trigger : WorksTrigger) (triggerDay : Nat) : Nat := triggerDay + 20

/-- Source: Portaria 102/2015 [decreto] art. 2 n.º 12 (vigor 1900-01-01). The holder is notified at
least 3 working days before the works date. -/
def noticeOk (notifiedDay worksDay : Nat) : Bool := notifiedDay + 3 ≤ worksDay

/-- For every calendar and start day, the RND tacit date is not before the end of the evaluation
period, and on the working-day index it is exactly 5 working days later. -/
theorem tacit_rnd_after_evaluation (C : Cal) (s : Nat) :
    calEnd C s evaluationDays ≤ calEnd C s (tacitDays .rnd) ∧
    tacitDays .rnd = evaluationDays + 5 := by
  refine ⟨?_, rfl⟩
  simp only [calEnd, cpaEnd, Bool.false_eq_true, if_false]
  exact roll_mono _ (addC_mono_k _ _ (by simp [evaluationDays, tacitDays]))

/-- Silence is never "pending" once the n.º 5 period has elapsed. -/
theorem outcome_decided (g : Grid) (a : Option (Nat × Bool)) (t : Nat) (h : tacitDays g ≤ t) :
    outcome g a t ≠ .pending := by
  unfold outcome
  split
  · split
    · split <;> simp
    · simp
  · simp [h]

/-- Favourable/tacit path: works fall due at most 40 (RNT) / 45 (RND) working days after the
communication. -/
theorem favourable_works_bound (g : Grid) (answerDay : Nat) (h : answerDay ≤ tacitDays g) :
    worksDeadline .answer answerDay ≤ (match g with | .rnt => 40 | .rnd => 45) := by
  cases g <;> simp only [worksDeadline, tacitDays] at h ⊢ <;> omega

/-- Complaint path: if every party uses its full period, DGEG must decide by 70 (RNT) / 75 (RND)
working days after the communication plus the hearing time. -/
theorem dgeg_decision_bound (g : Grid) (ans pron recon compl hearing : Nat)
    (h1 : ans ≤ tacitDays g) (h2 : pron ≤ pronounceDays) (h3 : recon ≤ reconsiderDays)
    (h4 : compl ≤ complaintDays) :
    dgegDecisionDeadline (ans + pron + recon + compl) hearing
      ≤ tacitDays g + 50 + hearing := by
  unfold dgegDecisionDeadline pronounceDays reconsiderDays complaintDays at *
  omega

/-! ## Art. 3 — technical criteria -/

/-- Source: Portaria 102/2015 [decreto] art. 3 n.º 1 a) (vigor 1900-01-01). Communication means able
to receive real-time interruption / load-shedding instructions are a condition of viability. -/
def viable (commMeansAvailable : Bool) : Bool := commMeansAvailable

/-- Source: Portaria 102/2015 [decreto] art. 3 n.º 1 b) (vigor 1900-01-01). When the grid cannot
receive the whole additional power in a zone, the available reception capacity `cap` is split in
proportion to the additional powers `ps` (kW). Floor division (rounding not stated). -/
def rateio (cap : Nat) (ps : List Nat) : List Nat :=
  if ps.sum ≤ cap then ps else ps.map (fun p => cap * p / ps.sum)

theorem add_div_le' (a b T : Nat) : a / T + b / T ≤ (a + b) / T := by
  rcases Nat.eq_zero_or_pos T with h | h
  · subst h; simp
  · rw [Nat.le_div_iff_mul_le h, Nat.add_mul]
    exact Nat.add_le_add (Nat.div_mul_le_self a T) (Nat.div_mul_le_self b T)

theorem sum_map_div_le (c T : Nat) (ps : List Nat) :
    (ps.map (fun p => c * p / T)).sum ≤ c * ps.sum / T := by
  induction ps with
  | nil => simp
  | cons p ps ih =>
    simp only [List.map_cons, List.sum_cons, Nat.mul_add]
    exact Nat.le_trans (Nat.add_le_add_left ih _) (add_div_le' _ _ _)

/-- The allocation never exceeds the available capacity. -/
theorem rateio_sum_le (cap : Nat) (ps : List Nat) : (rateio cap ps).sum ≤ cap := by
  unfold rateio
  split
  · assumption
  · rename_i h
    have hT : 0 < ps.sum := by omega
    refine Nat.le_trans (sum_map_div_le cap ps.sum ps) ?_
    rw [Nat.mul_div_cancel _ hT]
    exact Nat.le_refl _

/-- Under rateio nobody receives more than its additional power. -/
theorem rateio_share_le (cap p T : Nat) (h : cap ≤ T) : cap * p / T ≤ p := by
  rcases Nat.eq_zero_or_pos T with hT | hT
  · subst hT; simp
  · exact Nat.div_le_of_le_mul (by rw [Nat.mul_comm T p, Nat.mul_comm cap p]; exact Nat.mul_le_mul_left p h)

/-- A larger additional power never yields a smaller share (same zone total). -/
theorem rateio_mono (cap T : Nat) {p p' : Nat} (h : p ≤ p') : cap * p / T ≤ cap * p' / T :=
  Nat.div_le_div_right (Nat.mul_le_mul_left cap h)

/-- Source: Portaria 102/2015 [decreto] art. 3 n.º 5 (vigor 1900-01-01). Plants have at most 15
minutes after receiving an interruption instruction to adjust production (times in minutes). -/
def adjustedInTime (receivedMin adjustedMin : Nat) : Bool := adjustedMin ≤ receivedMin + 15

/-- Source: Portaria 102/2015 [decreto] art. 3 n.º 8 (vigor 1900-01-01). The rateio is updated within
the 18 months following it. -/
def rateioUpdateBy (done : Date) : Date := addMonths done 18

/-! ## Art. 6 — preliminary check (working-day index from the filing) -/

/-- Source: Portaria 102/2015 [decreto] art. 6 n.ºs 1–3 (vigor 1900-01-01). DGEG checks within 10
working days; if deficient, the applicant has 10 working days to cure, under penalty of liminary
rejection, and the appreciation period is suspended meanwhile. `cured` = working days the applicant
took (none = never). Returns `none` for liminary rejection, else the end of the check period. -/
def checkEnd (deficient : Bool) (cured : Option Nat) : Option Nat :=
  if !deficient then some 10
  else match cured with
    | some k => if k ≤ 10 then some (10 + k) else none
    | none => none

/-- Source: Portaria 102/2015 [decreto] art. 6 n.ºs 4–5 (vigor 1900-01-01). If the project was not
subject to AIA or AIncA, DGEG drafts, publishes and sends the edicts within 20 working days after the
end of the check period; otherwise no edicts. -/
def edictDeadline (hadEnvAssessment : Bool) (checkEndDay : Nat) : Option Nat :=
  if hadEnvAssessment then none else some (checkEndDay + 20)

/-- Source: Portaria 102/2015 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Interested parties have 10
working days from the publication or posting of the edict through which they learned of it. -/
def objectionDeadline (learnedDay : Nat) : Nat := learnedDay + 10

/-! ## Art. 7 — consultation -/

/-- Source: Portaria 102/2015 [decreto] art. 7 n.ºs 1, 3 (vigor 2020-08-22). The network operator
and ERSE pronounce within 22 working days. -/
def consultDays : Nat := 22

/-- Source: Portaria 102/2015 [decreto] art. 7 n.ºs 3–4 (vigor 2020-08-22). ERSE is consulted unless
the holder expressly opts for the general remuneration regime for the over-equipment energy. -/
def erseConsulted (optsGeneralRegime : Bool) : Bool := !optsGeneralRegime

/-! ## Art. 8 — decision -/

/-- Source: Portaria 102/2015 [decreto] art. 8 n.º 1 (vigor 2018-09-04). Once instruction is
complete and the fee paid, DGEG decides within 22 working days of the later of the end of the last
entity's period and the last edict publication. -/
def decisionDeadline (instructionDone feePaid : Bool) (lastEntityEnd lastEdict : Nat) : Option Nat :=
  if instructionDone && feePaid then some (max lastEntityEnd lastEdict + 22) else none

/-- Source: Portaria 102/2015 [decreto] art. 8 n.ºs 2, 3, 5 (vigor 2018-09-04). The request is refused
when unfavourable to the public and consumer interest (judgment input); a favourable or conditionally
favourable decision grants the over-equipment and, if requested, the legal separation; refusal of
the over-equipment entails automatic refusal of the separation. Returns (over-equipment granted,
separation granted). -/
def decide8 (unfavourableToPublicInterest separationRequested separationOk : Bool) : Bool × Bool :=
  let granted := !unfavourableToPublicInterest
  (granted, granted && separationRequested && separationOk)

theorem separation_needs_overequipment (u r s : Bool) :
    (decide8 u r s).2 = true → (decide8 u r s).1 = true := by
  cases u <;> simp [decide8]

/-! ## Arts. 9–10 — installation period -/

/-- Source: Portaria 102/2015 [decreto] art. 9 n.ºs 3–4 (vigor 1900-01-01). The installation period
is suspended between the authorisation and the RECAPE (when required for construction), for at most
six months. Days of suspension (`toDays` numbers). -/
def suspensionDays (recapeRequired : Bool) (auth recape : Date) : Nat :=
  if recapeRequired then min (recape.toDays - auth.toDays) ((addMonths auth 6).toDays - auth.toDays)
  else 0

theorem suspension_le_six_months (r : Bool) (auth recape : Date) :
    suspensionDays r auth recape ≤ (addMonths auth 6).toDays - auth.toDays := by
  unfold suspensionDays; split <;> omega

/-- Source: Portaria 102/2015 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Two years, or three years
for over-equipment subject to AIA / AIncA or public procurement (months). -/
def baseMonths (envOrProcurement : Bool) : Nat := if envOrProcurement then 36 else 24

/-- Source: Portaria 102/2015 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Extension by DGEG on a
reasoned request, at most half of the initial period, and not when the grounds are imputable to the
holder or to market evolution. -/
def extensionOk (envOrProcurement imputable marketGrounds : Bool) (extMonths : Nat) : Bool :=
  !imputable && !marketGrounds && extMonths ≤ baseMonths envOrProcurement / 2

/-- Source: Portaria 102/2015 [decreto] art. 10 n.ºs 1, 3 (vigor 1900-01-01) with art. 9 n.ºs 3–4.
The period runs from the installation authorisation or, when separation is authorised, from that
authorisation; plus the granted extension and the art. 9 suspension. Result: last day (`toDays`). -/
def installationDeadline (envOrProcurement : Bool) (installAuth : Date) (separationAuth : Option Date)
    (extMonths suspDays : Nat) : Nat :=
  let start := separationAuth.getD installAuth
  (addMonths start (baseMonths envOrProcurement + extMonths)).toDays + suspDays

/-- Maximal installation period: 36 months (ordinary) / 54 months (AIA, AIncA, procurement). -/
theorem max_installation_period (e i m : Bool) (ext : Nat) (h : extensionOk e i m ext = true) :
    baseMonths e + ext ≤ (if e then 54 else 36) := by
  cases e <;> simp [extensionOk, baseMonths] at * <;> omega

/-! ## Art. 11 — operation authorisation -/

/-- Source: Portaria 102/2015 [decreto] art. 11 n.º 3 (vigor 1900-01-01). With the request duly
instructed and the fee paid, DGEG decides within 15 working days of receiving the inspection report. -/
def operationDecisionDeadline (instructed feePaid : Bool) (reportDay : Nat) : Option Nat :=
  if instructed && feePaid then some (reportDay + 15) else none

/-- Source: Portaria 102/2015 [decreto] art. 11 n.º 4 a)–b) (vigor 1900-01-01). Refusal (after prior
hearing) on non-conformity with the installation authorisation (DIA, RECAPE, DIncA) or with legal and
regulatory constraints. -/
def operationRefused (nonconformAuth nonconformLaw : Bool) : Bool := nonconformAuth || nonconformLaw

/-- Source: Portaria 102/2015 [decreto] art. 11 n.º 5 a)–b) (vigor 1900-01-01). Provisional operation
for at most 90 days when DGEG does not inspect within 30 days for reasons not attributable to the
producer, or authorises it on an inspection finding minimal conformity. `daysWithoutInspection` =
days since the request without inspection. -/
def provisionalAllowed (daysWithoutInspection : Nat) (notProducersFault minimalConformityOk : Bool) :
    Bool :=
  (decide (30 < daysWithoutInspection) && notProducersFault) || minimalConformityOk

def provisionalMaxDays : Nat := 90

/-- Source: Portaria 102/2015 [decreto] art. 11 n.º 6 (vigor 1900-01-01). Once the grounds are
overcome, the licence takes effect retroactively from the actual start of operation. -/
def licenceEffect (provisionalStart : Option Date) (issued : Date) : Date :=
  provisionalStart.getD issued

/-! ## Art. 12 — telemetering waiver -/

/-- Source: Portaria 102/2015 [decreto] art. 12 n.ºs 1–2 (vigor 1900-01-01). For non-separated
over-equipment, separate telemetering may be waived when its installation cost is above 5 % of the
total over-equipment investment (cents). -/
def waiverAllowed (separated : Bool) (meteringCost investment : Cents) : Bool :=
  !separated && decide (meteringCost * 100 > 5 * investment)

/-- Source: Portaria 102/2015 [decreto] art. 12 n.º 3 a)–b) (vigor 1900-01-01). Remuneration model
under the waiver: global estimate, or estimate based on per-turbine metering. -/
inductive WaiverModel | globalEstimate | perTurbineEstimate

theorem waiver_threshold_exact (inv : Cents) :
    waiverAllowed false (inv * 5 / 100) inv = false ∧
    waiverAllowed false (inv * 5 / 100 + 1) inv = true := by
  unfold waiverAllowed Cents
  constructor
  · simp only [Bool.not_false, Bool.true_and, decide_eq_false_iff_not]; omega
  · simp only [Bool.not_false, Bool.true_and, decide_eq_true_eq]; omega

/-! ## Art. 15 — fees -/

/-- Source: Portaria 102/2015 [decreto] art. 15 n.º 2 a)–b) (vigor 1900-01-01). Extra fees: 60 € for
the legal separation request, 45 € for the telemetering waiver request (cents). -/
def extraFees (separationRequest waiverRequest : Bool) : Cents :=
  (if separationRequest then 6000 else 0) + (if waiverRequest then 4500 else 0)

/-- Source: Portaria 102/2015 [decreto] art. 15 n.º 3 (vigor 1900-01-01). DGEG liquidates the fee on
receipt of the request; payment within 5 working days. -/
def feePaymentDeadline (liquidationDay : Nat) : Nat := liquidationDay + 5

end Law.Acts.Portaria_102_2015.P007
