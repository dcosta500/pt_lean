import Law.Common
import Law.Coimas.Frames

/-!
# Varios batch 1883 — DLR 5/2023/A (inclusive education, Azores), DL 64/2000 (farm-animal welfare),
# DL 27/2001 (contas poupança-habitação), DL 221/2006 (outdoor-equipment noise), DL 224/2006
# (teachers declared unfit for teaching)

## Articles formalized (text read from `data/dre.sqlite3`)
* `DLR 5/2023/A [corpo]` art. 30 (deadlines of the identification procedure: 3 / 20 / 60 business
  days), art. 31 (RTP: parental agreement, homologation in 10 business days, interim evaluations for
  multi-year measures), art. 39 n.º 5 (evaluation within two years of entry into force), art. 43
  (60-day needs survey after publication, report sent at the end of that term).
* `DL 64/2000 [decreto]` art. 4 (120-day declaration, exception of n.º 5), art. 8 (the eleven coima
  frames, natural/legal person, halving for attempt and negligence), art. 9 (accessory sanctions,
  2-year cap for b)–g)), art. 10 n.º 3 (10/30/60 % split of the coima).
* `DL 27/2001 [corpo]` art. 3 (one-year renewable term), art. 5 (mobilisation conditions, 60-day
  proof), art. 6 (loss / keeping of benefits, interest-difference annulment, continuation), art. 8
  (loan right after more than three years, loan cap, effort-rate cap, one-month disbursement),
  art. 9 (FEFSS bridge loan: 9 months, contract rate − 0,5 pp), art. 12 n.º 2 (transitional counting).
* `DL 221/2006 [decreto]` art. 7 (declaration copy before placing on the market, 10-year retention),
  art. 8 n.º 2 (withdrawal condition), arts. 11 and 12 (which equipment is subject to noise limits and
  which only to marking, by annex I item and power/type split).
* `DL 224/2006 [decreto]` art. 7 (lective component of partially dispensed teachers, 35-hour week,
  no overtime), art. 9 (deadlines 10/15/30/20 business days, silence = no interest, extinction),
  art. 12 (commission of 6 months or the longer probation), art. 14 (20-day request, automatic
  unpaid leave, career transition, effect dates), art. 16 (15-business-day transitional deadlines).

## Modelling choices
* Business-day deadlines use a business-day index (`BDay`, the n-th business day); holidays are
  outside the articles. "No prazo de k dias úteis a contar de X" with X the trigger day gives the
  deadline X + k (trigger day not counted). For DLR 5/2023/A art. 30 n.º 4 ("a contar do dia útil
  seguinte ao da referida apresentação") the following business day is counted as day 1, so the
  deadline is again presentation + 3.
* Calendar-day deadlines use `Date.addDays`; year terms add to the year field (`addYears`), month
  terms use the corresponding day clamped to the month end (`addMonths`) — a modelling choice, the
  articles give no counting rule.
* Money in cents; rates in milli-percent (`Law.Common`). DL 64/2000 art. 8 frames are compared with
  the RGCO art. 17 defaults already transcribed in `Law.Coimas.Frames`.
* DLR 5/2023/A entry into force: art. 46 ("no dia seguinte ao da sua publicação", read from the DB),
  publication 2023-02-17 (DB header) → 2023-02-18.
* DL 221/2006 art. 11 n): the "superior a 20 kW" qualifier is read as applying only to multi-purpose
  equipment; agricultural and forestry lawnmowers are excluded outright.
* DL 27/2001 art. 12 n.º 2 b): "período este que não poderá nunca ser inferior a seis meses" has two
  readings — (A) the post-agreement period must have lasted ≥ 6 months, (B) it is credited as at least
  6 months. Both are encoded; the spans "três anos" / "seis meses" of cumulated disjoint periods are
  day-count parameters.

## Theorems
* `art30_latest_universal`, `art30_latest_rtp`: counted from the presentation, the EMAEI must return
  a universal-only case by business day +23 and finish the RTP/PEI by +63.
* `art31_no_agreement_no_measures`; `art31_no_global_deadline`: parental agreement has no deadline, so
  the chain request → RTP → homologation has no overall bound.
* `art43_deadline_value` (2023-04-18), `art39_deadline_value` (2025-02-18).
* `art8_wellformed`, `art8_natural_le_legal`, `art8_within_rgco`, `art8_negligent_within_rgco`: every
  DL 64/2000 frame is non-empty, the natural-person frame is never harsher than the legal-person one,
  and all frames (also halved) lie within RGCO art. 17 defaults.
* `art10_split_total`: the three shares exhaust the coima.
* `art5_term_condition_implied`: the "primeiro prazo contratual" condition of art. 5 n.º 1 is implied
  by the one-year immobilisation of any amount deposited on or after the opening.
* `art6_split`: retained + annulled interest = interest credited at the account rate.
* `art9_bridge_rate_negative_iff`: the bridge rate is negative exactly when the contract rate is
  below 0,5 %.
* `art12_A_imp_B`, `art12_readings_differ_iff`: the two readings of art. 12 n.º 2 b) differ exactly
  when the post-agreement period is shorter than 6 months but would complete the 3 years if credited
  as 6.
* `art11_art12_disjoint` (no item is both limited and marking-only), `generator_covered`,
  `forklift_covered`, `hoist_covered`, `winch_covered`, `paver_covered` (the type/power splits are
  exhaustive), `compressor_gap`, `dozer_gap` (above the power ceilings neither article applies).
* `art7_hours_partition` (DL 224/2006), `art12_commission_ge_six`, `art14_literal_n2_n3_overlap`.

## Notes (not findings)
* DL 221/2006: compressors ≥ 350 kW, the 500 kW machines above that power, tillers ≥ 3 kW and
  combustion-less forklifts fall under neither art. 11 nor art. 12 (`compressor_gap`, `dozer_gap`);
  this is the scope of the two lists, not an inconsistency within the act.
* DL 224/2006 art. 14 n.º 2 read literally ("O docente que não requerer … passa automaticamente à
  situação de licença sem vencimento") also catches a teacher without the minimum service time, whom
  n.º 1 does not require to file and whom n.º 3 sends to another career
  (`art14_literal_n2_n3_overlap`). n.º 1's condition and n.º 3 resolve it: n.º 2 is encoded only for
  teachers meeting the service minimum.
* DL 224/2006 art. 9 n.º 6 gives the art. 14 n.º 1 period (20 days) for the mobilidade request; the
  same 20 days then run for the junta request. The trigger of art. 14 n.º 1 is not stated; it is an input.
* DL 224/2006 art. 16 n.ºs 2 and 3: the census of n.º 3, made "para efeitos do disposto nos números
  anteriores", has the same 15-business-day deadline as the junta presentation it serves.
* DLR 5/2023/A art. 31 n.º 8 does not state when the 10 business days start; counted from the
  submission of n.º 7. Art. 43 is a one-off duty whose term ended on 2023-04-18.
* DL 27/2001 art. 9 b) sets no floor on the bridge rate (`art9_bridge_rate_negative_iff`); harmless
  for a lending rate above 0,5 %.

## Left out (triage)
* DL 221/2006 art. 17: competence of the ASAE inspector-general and distribution under the RJCE.

## Findings
None.
-/

namespace Law.Acts.Varios.P1883

open Law

/-- A business-day index: the n-th business day. -/
abbrev BDay := Nat

/-- Same day `k` years later (field arithmetic; 29 February maps to an invalid date that still
orders correctly by `Date.key`). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Corresponding day `k` months later, clamped to the end of the month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DLR 5/2023/A — art. 30 -/

/-- Source: DLR 5/2023/A [corpo] art. 30 n.º 4 (vigor 1900-01-01). The president must ask the EMAEI
standing committee for an opinion "no prazo de três dias úteis a contar do dia útil seguinte ao da
referida apresentação": the following business day is day 1. -/
def art30RequestDeadline (presented : BDay) : BDay := presented + 3

/-- What the EMAEI concludes (art. 30 n.ºs 5 and 7). -/
inductive Art30Outcome
  | universalOnly
  | selectiveOrAdditional
  deriving DecidableEq, Repr

/-- Source: DLR 5/2023/A [corpo] art. 30 n.º 5 (vigor 1900-01-01) and n.º 7: universal measures only —
return the file within 20 business days of the request of n.º 4; selective and/or additional
measures — RTP and PEI concluded within 60 business days of that request. -/
def art30EmaeiDeadline (o : Art30Outcome) (request : BDay) : BDay :=
  match o with
  | .universalOnly => request + 20
  | .selectiveOrAdditional => request + 60

/-- Source: DLR 5/2023/A [corpo] art. 30 n.º 6 (vigor 1900-01-01). Only in the universal-only case
does the president send the file back to the class teacher / class director to communicate the
decision to the parents (n.º 6 "Nos casos previstos no número anterior"). -/
def art30ReturnToClassTeacher (o : Art30Outcome) : Bool := o == .universalOnly

/-- Counted from the presentation, with a timely request, a universal-only case returns by +23. -/
theorem art30_latest_universal (p r : Nat) (h : r ≤ art30RequestDeadline p) :
    art30EmaeiDeadline .universalOnly r ≤ p + 23 := by
  unfold art30RequestDeadline at h; show r + 20 ≤ p + 23; omega

/-- … and the RTP/PEI is finished by +63. -/
theorem art30_latest_rtp (p r : Nat) (h : r ≤ art30RequestDeadline p) :
    art30EmaeiDeadline .selectiveOrAdditional r ≤ p + 63 := by
  unfold art30RequestDeadline at h; show r + 60 ≤ p + 63; omega

/-! ## DLR 5/2023/A — art. 31 -/

/-- State of a technical-pedagogical report (RTP). -/
structure Rtp where
  parentsAgree : Bool
  homologated : Bool
  multiYear : Bool
  hasInterimEvaluations : Bool
  deriving Repr

/-- Source: DLR 5/2023/A [corpo] art. 31 n.º 6 (vigor 1900-01-01) and n.ºs 7–8: the measures are
implemented only with parental agreement ("depende da concordância") and after homologation. -/
def art31MeasuresImplemented (r : Rtp) : Bool := r.parentsAgree && r.homologated

/-- Source: DLR 5/2023/A [corpo] art. 31 n.º 7 (vigor 1900-01-01). Submission to homologation
requires prior parental agreement ("Obtida a concordância"). -/
def art31MaySubmit (r : Rtp) : Bool := r.parentsAgree

/-- Source: DLR 5/2023/A [corpo] art. 31 n.º 8 (vigor 1900-01-01). 10 business days to homologate and
mobilise the measures, counted from the submission of n.º 7. -/
def art31HomologationDeadline (submitted : BDay) : BDay := submitted + 10

/-- Source: DLR 5/2023/A [corpo] art. 31 n.º 4 (vigor 1900-01-01). A multi-year RTP must define
interim evaluation moments. -/
def art31InterimOk (r : Rtp) : Bool := !r.multiYear || r.hasInterimEvaluations

theorem art31_no_agreement_no_measures (r : Rtp) (h : r.parentsAgree = false) :
    art31MeasuresImplemented r = false := by
  simp [art31MeasuresImplemented, h]

/-- The chain request → RTP (+60) → agreement (no deadline) → homologation (+10) has no global bound:
for any bound, a late parental agreement pushes the homologation deadline past it. -/
theorem art31_no_global_deadline (request bound : Nat) :
    ∃ agreed : Nat, art30EmaeiDeadline .selectiveOrAdditional request ≤ agreed ∧
      bound < art31HomologationDeadline agreed :=
  ⟨request + 60 + bound, by simp [art30EmaeiDeadline], by simp [art31HomologationDeadline]; omega⟩

/-! ## DLR 5/2023/A — arts. 39, 43 (and art. 46 for the entry into force) -/

/-- Source: DLR 5/2023/A [corpo] art. 46 (vigor 1900-01-01). "entra em vigor no dia seguinte ao da sua
publicação"; publication 2023-02-17 (DR n.º 35/2023, DB header). -/
def dlr5EntryIntoForce : Date := Date.addDays ⟨2023, 2, 17⟩ 1

/-- Source: DLR 5/2023/A [corpo] art. 39 n.º 5 (vigor 1900-01-01). The regional directorate promotes
the evaluation of the decree "no prazo de dois anos após a sua entrada em vigor". -/
def art39EvaluationDeadline : Date := addYears dlr5EntryIntoForce 2

theorem art39_deadline_value : art39EvaluationDeadline = ⟨2025, 2, 18⟩ := by decide

/-- Source: DLR 5/2023/A [corpo] art. 43 n.º 1 (vigor 1900-01-01). Needs survey and report "Nos 60
dias subsequentes à publicação" (publication 2023-02-17). -/
def art43Deadline : Date := Date.addDays ⟨2023, 2, 17⟩ 60

/-- Source: DLR 5/2023/A [corpo] art. 43 n.º 2 (vigor 1900-01-01). The report is sent to the
Legislative Assembly "No termo do prazo referido no n.º 1". -/
def art43ReportSentOn : Date := art43Deadline

theorem art43_deadline_value : art43ReportSentOn = ⟨2023, 4, 18⟩ := by decide

/-! ## DL 64/2000 — art. 4 -/

/-- Source: DL 64/2000 [decreto] art. 4 n.º 3 (vigor 2008-08-08) and n.º 5: the annex-B declaration is
due within 120 days of the start of activity, unless the keeper is covered by a law imposing a stock
declaration (n.º 5). `none` = no duty. -/
def art4DeclarationDeadline (activityStart : Date) (coveredByStockDeclaration : Bool) : Option Date :=
  if coveredByStockDeclaration then none else some (activityStart.addDays 120)

/-- Source: DL 64/2000 [decreto] art. 4 n.º 3 (vigor 2008-08-08). Breach of the declaration duty on
day `today`: a duty exists and no declaration was filed by the deadline. -/
def art4DeclarationBreach (activityStart today : Date) (covered : Bool) (filedOn : Option Date) :
    Bool :=
  match art4DeclarationDeadline activityStart covered with
  | none => false
  | some dl =>
    match filedOn with
    | none => decide (dl < today)
    | some f => decide (dl < f)

/-! ## DL 64/2000 — art. 8 -/

inductive Agent
  | natural
  | legal
  deriving DecidableEq, Repr

/-- The eleven infraction classes of art. 8 n.ºs 1–11. -/
inductive Infraction
  | welfare        -- n.º 1: art. 4 n.º 1
  | safety         -- n.º 2: art. 4 n.º 2
  | declaration    -- n.º 3: art. 4 n.ºs 3 and 4
  | annexA1to5     -- n.º 4
  | annexA6to7     -- n.º 5
  | annexA8to13    -- n.º 6
  | annexA14       -- n.º 7
  | annexA15to16   -- n.º 8
  | annexA17to21   -- n.º 9
  | annexA22to23   -- n.º 10
  | annexA24       -- n.º 11
  deriving DecidableEq, Repr

/-- Source: DL 64/2000 [decreto] art. 8 n.ºs 1–11 (vigor 2025-08-15). Minimum coima in cents,
"consoante o agente seja pessoa singular ou colectiva". -/
def art8Min : Infraction → Agent → Nat
  | .welfare, .natural => 250000      | .welfare, .legal => 400000
  | .safety, .natural => 125000       | .safety, .legal => 375000
  | .declaration, .natural => 25000   | .declaration, .legal => 125000
  | .annexA1to5, .natural => 25000    | .annexA1to5, .legal => 200000
  | .annexA6to7, .natural => 25000    | .annexA6to7, .legal => 125000
  | .annexA8to13, .natural => 50000   | .annexA8to13, .legal => 150000
  | .annexA14, .natural => 25000      | .annexA14, .legal => 75000
  | .annexA15to16, .natural => 50000  | .annexA15to16, .legal => 150000
  | .annexA17to21, .natural => 75000  | .annexA17to21, .legal => 200000
  | .annexA22to23, .natural => 100000 | .annexA22to23, .legal => 400000
  | .annexA24, .natural => 100000     | .annexA24, .legal => 400000

/-- Source: DL 64/2000 [decreto] art. 8 n.ºs 1–11 (vigor 2025-08-15). The maximum, the same in every
paragraph: 3 740 € (natural) or 44 890 € (legal person). -/
def art8Max : Agent → Nat
  | .natural => 374000
  | .legal => 4489000

/-- Source: DL 64/2000 [decreto] art. 8 n.º 12 (vigor 2025-08-15). Attempt and negligence are punished,
"sendo os limites máximos e mínimos das coimas reduzidos a metade". Returns (min, max) in cents. -/
def art8Frame (i : Infraction) (a : Agent) (attemptOrNegligence : Bool) : Nat × Nat :=
  if attemptOrNegligence then (art8Min i a / 2, art8Max a / 2) else (art8Min i a, art8Max a)

/-- Source: DL 64/2000 [decreto] art. 8 n.º 3 (vigor 2025-08-15). A breach of art. 4 n.º 3 is the
"declaration" infraction. -/
def art4BreachClass : Infraction := .declaration

theorem art8_wellformed (i : Infraction) (a : Agent) (n : Bool) :
    (art8Frame i a n).1 ≤ (art8Frame i a n).2 := by
  cases i <;> cases a <;> cases n <;> decide

theorem art8_natural_le_legal (i : Infraction) (n : Bool) :
    (art8Frame i .natural n).1 ≤ (art8Frame i .legal n).1 ∧
      (art8Frame i .natural n).2 ≤ (art8Frame i .legal n).2 := by
  cases i <;> cases n <;> decide

/-- Every intentional frame lies within the RGCO art. 17 defaults. -/
theorem art8_within_rgco (i : Infraction) :
    Law.Coimas.rgcoMinNat ≤ (art8Frame i .natural false).1 ∧
      (art8Frame i .natural false).2 ≤ Law.Coimas.rgcoMaxNat ∧
      (art8Frame i .legal false).2 ≤ Law.Coimas.rgcoMaxLeg := by
  cases i <;> decide

/-- The halved maxima of n.º 12 stay within the RGCO negligence maxima. -/
theorem art8_negligent_within_rgco (i : Infraction) :
    (art8Frame i .natural true).2 ≤ Law.Coimas.rgcoNegMaxNat ∧
      (art8Frame i .legal true).2 ≤ Law.Coimas.rgcoNegMaxLeg := by
  cases i <;> decide

/-! ## DL 64/2000 — arts. 9, 10 -/

/-- The accessory sanctions of art. 9 n.º 1 a)–g). -/
inductive Accessory
  | seizure | professionBan | subsidyLoss | fairBan | concessionLoss | closure | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 64/2000 [decreto] art. 9 n.º 1 (vigor 2008-08-08). Accessory sanctions are applied
"simultaneamente com a coima", according to the gravity and the guilt (a judgment input). -/
def art9MayApply (coimaImposed justifiedByGravityAndGuilt : Bool) : Bool :=
  coimaImposed && justifiedByGravityAndGuilt

/-- Source: DL 64/2000 [decreto] art. 9 n.º 2 (vigor 2008-08-08). Sanctions b) onward last at most two
years from the decision becoming final; seizure (a) has no duration (`none`). -/
def art9LatestEnd (finalDecision : Date) : Accessory → Option Date
  | .seizure => none
  | _ => some (addYears finalDecision 2)

/-- Source: DL 64/2000 [decreto] art. 10 n.º 3 (vigor 2008-08-08). Shares of the coima in milli-percent:
10 % to the entity issuing the notice, 30 % to the DGV, 60 % to the State. -/
def art10Shares : Rate × Rate × Rate := (10000, 30000, 60000)

/-- Split of a coima `c` (cents), exact, in units of 10⁻⁵ cent. -/
def art10Split (c : Cents) : Int × Int × Int :=
  (scaled c art10Shares.1, scaled c art10Shares.2.1, scaled c art10Shares.2.2)

theorem art10_split_total (c : Cents) :
    (art10Split c).1 + (art10Split c).2.1 + (art10Split c).2.2 = scaled c 100000 := by
  simp only [art10Split, art10Shares, scaled]; omega

/-! ## DL 27/2001 — arts. 3, 5, 6 -/

/-- Source: DL 27/2001 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Minimum term of one year, renewable for
equal periods: end of the `k`-th annual term (k ≥ 1). -/
def art3TermEnd (opening : Date) (k : Nat) : Date := addYears opening k

/-- Purposes of art. 5 n.º 1. -/
inductive Purpose
  | housing                                  -- a) acquisition, construction, … for own permanent home or letting
  | cooperative                              -- b) deliveries to housing cooperatives
  | earlyRepayment (loanForListedPurpose : Bool) -- c) extraordinary repayment of a loan for a) or b)
  | other
  deriving DecidableEq, Repr

/-- Source: DL 27/2001 [corpo] art. 5 n.º 1 a)–c) (vigor 2004-01-01). Admissible purposes. -/
def art5PurposeOk : Purpose → Bool
  | .housing => true
  | .cooperative => true
  | .earlyRepayment b => b
  | .other => false

/-- Source: DL 27/2001 [corpo] art. 5 n.º 1 (vigor 2004-01-01). Mobilisation is allowed when the first
contractual term has elapsed, every amount mobilised has been immobilised for at least one year, and
the purpose is admissible. -/
def art5Allowed (opening : Date) (deposits : List Date) (date : Date) (p : Purpose) : Bool :=
  decide (addYears opening 1 ≤ date) && deposits.all (fun d => decide (addYears d 1 ≤ date)) &&
    art5PurposeOk p

/-- Source: DL 27/2001 [corpo] art. 5 n.º 2 (vigor 2004-01-01). Original payment proofs due at the
depositary within 60 days of the mobilisation. -/
def art5ProofDeadline (mobilised : Date) : Date := mobilised.addDays 60

theorem addYears_mono (a b : Date) (k : Nat) (h : a ≤ b) : addYears a k ≤ addYears b k := by
  show (addYears a k).key ≤ (addYears b k).key
  have h' : a.key ≤ b.key := h
  simp only [addYears, Date.key] at *; omega

/-- The "primeiro prazo contratual" condition is implied by the one-year immobilisation of any
amount deposited on or after the opening. -/
theorem art5_term_condition_implied (opening date d : Date) (ds : List Date)
    (hd : d ∈ ds) (hge : opening ≤ d) (hall : ds.all (fun e => decide (addYears e 1 ≤ date)) = true) :
    addYears opening 1 ≤ date := by
  have h1 : addYears d 1 ≤ date := by
    have := List.all_eq_true.mp hall d hd
    simpa using this
  have h2 := addYears_mono opening d 1 hge
  show (addYears opening 1).key ≤ date.key
  exact Nat.le_trans h2 h1

/-- Circumstances of a withdrawal (art. 6). -/
structure Art6Case where
  purposeOk : Bool
  termsRespected : Bool
  deathOfHolderOrParent : Bool
  fullTransferToOtherInstitution : Bool
  deriving Repr

/-- Source: DL 27/2001 [corpo] art. 6 n.ºs 1, 3 and 4 (vigor 1900-01-01). Benefits are lost when the
balance is used for another purpose or withdrawn early, except on death (n.º 3) or full transfer to
another institution (n.º 4). -/
def art6LosesBenefits (c : Art6Case) : Bool :=
  !(c.purposeOk && c.termsRespected) && !c.deathOfHolderOrParent && !c.fullTransferToOtherInstitution

/-- Source: DL 27/2001 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Interest annulled: the credited interest
"que corresponda à diferença de taxas" between the account rate `rAcc` and the >1-year term-deposit
rate `rDep`, on an interest base `base` (balance × time); result in 10⁻⁵ cent. -/
def art6Annulled (base : Cents) (rAcc rDep : Rate) : Int := scaled base (rAcc - rDep)

/-- Interest retained after the annulment: the term-deposit rule. -/
def art6Retained (base : Cents) (rDep : Rate) : Int := scaled base rDep

theorem art6_split (base : Cents) (rAcc rDep : Rate) :
    art6Retained base rDep + art6Annulled base rAcc rDep = scaled base rAcc := by
  simp only [art6Retained, art6Annulled, scaled, Int.mul_sub]; omega

/-- Source: DL 27/2001 [corpo] art. 6 n.º 2 (vigor 1900-01-01). The holder may keep the account if the
remainder, without credited interest, exceeds the depositary's minimum. -/
def art6MayContinue (remainderWithoutInterest minimum : Cents) : Bool :=
  decide (minimum < remainderWithoutInterest)

/-! ## DL 27/2001 — arts. 8, 9 -/

/-- Source: DL 27/2001 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Right to a loan for accounts opened
"há mais de três anos" mobilised for acquisition, construction or improvement of own permanent home. -/
def art8LoanRight (opening now : Date) (ownPermanentHome : Bool) : Bool :=
  decide (addYears opening 3 < now) && ownPermanentHome

/-- Source: DL 27/2001 [corpo] art. 8 n.º 2 b) (vigor 1900-01-01). Loan cap: the lower of valuation and
price, minus the account balance at the date of the loan. -/
def art8LoanCap (valuation price balance : Cents) : Cents := max 0 (min valuation price - balance)

/-- Source: DL 27/2001 [corpo] art. 8 n.º 2 c) (vigor 1900-01-01). In subsidised credit the first
instalment may not exceed one third of one twelfth of the household's gross annual income. -/
def art8EffortOk (subsidised : Bool) (firstInstalment annualGrossIncome : Cents) : Bool :=
  !subsidised || decide (36 * firstInstalment ≤ annualGrossIncome)

/-- Source: DL 27/2001 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Admissible loan amount: within the
contract rule (a, an input), the cap (b) and the effort rate (c). -/
def art8AmountOk (contractRuleOk subsidised : Bool) (amount valuation price balance firstInstalment
    income : Cents) : Bool :=
  contractRuleOk && decide (amount ≤ art8LoanCap valuation price balance) &&
    art8EffortOk subsidised firstInstalment income

/-- Source: DL 27/2001 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Money made available "no prazo máximo
de um mês" after all legal formalities are complete. -/
def art8DisbursementDeadline (formalitiesDone : Date) : Date := addMonths formalitiesDone 1

/-- Source: DL 27/2001 [corpo] art. 9 a) (vigor 1900-01-01). The FEFSS bridge loan lasts nine months;
by then the definitive loan must replace it. -/
def art9BridgeEnd (start : Date) : Date := addMonths start 9

/-- Source: DL 27/2001 [corpo] art. 9 b) (vigor 1900-01-01). Bridge rate: the depositary's contract
housing rate minus half a percentage point (500 milli-percent). -/
def art9BridgeRate (contractRate : Rate) : Rate := contractRate - 500

theorem art9_bridge_rate_negative_iff (r : Int) : art9BridgeRate r < 0 ↔ r < 500 := by
  show r - 500 < 0 ↔ r < 500; omega

/-! ## DL 27/2001 — art. 12 -/

/-- Source: DL 27/2001 [corpo] art. 12 n.º 2 a) (vigor 1900-01-01). For old accounts the term of art. 3
n.º 1 runs from the opening date: end of the first term. -/
def art12FirstTermEnd (opening : Date) : Date := art3TermEnd opening 1

/-- Source: DL 27/2001 [corpo] art. 12 n.º 2 b) (vigor 1900-01-01), reading A. Days `before`
(opening → publication) plus days `after` the formal agreement must exceed three years (`y3` days),
and the post-agreement period must itself be ≥ six months (`m6` days). -/
def art12QualifiesA (before after y3 m6 : Nat) : Bool :=
  decide (m6 ≤ after) && decide (y3 < before + after)

/-- Source: DL 27/2001 [corpo] art. 12 n.º 2 b) (vigor 1900-01-01), reading B: the post-agreement
period is credited as at least six months. -/
def art12QualifiesB (before after y3 m6 : Nat) : Bool :=
  decide (y3 < before + max after m6)

theorem art12_A_imp_B (b a y3 m6 : Nat) (h : art12QualifiesA b a y3 m6 = true) :
    art12QualifiesB b a y3 m6 = true := by
  simp [art12QualifiesA, art12QualifiesB] at *; omega

theorem art12_readings_differ_iff (b a y3 m6 : Nat) :
    (art12QualifiesB b a y3 m6 = true ∧ art12QualifiesA b a y3 m6 = false) ↔
      (a < m6 ∧ y3 < b + m6) := by
  simp only [art12QualifiesA, art12QualifiesB, Bool.and_eq_false_iff, decide_eq_true_eq,
    decide_eq_false_iff_not]
  constructor
  · intro ⟨h1, h2⟩
    rcases h2 with h2 | h2 <;> omega
  · intro ⟨h1, h2⟩
    exact ⟨by omega, Or.inl (by omega)⟩

/-! ## DL 221/2006 — arts. 7, 8 -/

/-- Source: DL 221/2006 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The copy of the EC declaration must
reach the DGE and the Commission before placing on the market or putting into service. -/
def art7CopyInTime (sent placed : Date) : Bool := decide (sent < placed)

/-- Source: DL 221/2006 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Retention of the declaration and
technical documentation for 10 years from the date of final manufacture. -/
def art7RetainUntil (finalManufacture : Date) : Date := addYears finalManufacture 10

/-- Source: DL 221/2006 [decreto] art. 7 n.º 1 (vigor 1900-01-01). One declaration per equipment type,
written or translated into Portuguese. -/
def art7DeclarationOk (issuedForType inPortuguese : Bool) : Bool := issuedForType && inPortuguese

/-- Source: DL 221/2006 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Withdrawal / ban / restriction is
required when the equipment exceeds the art. 11 limits or non-compliance persists after the
corrective measures of n.º 1. -/
def art8MustWithdraw (exceedsArt11Limits persistsAfterCorrection : Bool) : Bool :=
  exceedsArt11Limits || persistsAfterCorrection

/-! ## DL 221/2006 — arts. 11, 12 -/

inductive CompactorKind
  | listedVibratory   -- art. 11 b): vibrating and non-vibrating rollers, vibratory plates and rammers
  | explosionRammer   -- art. 12 h)
  | otherKind
  deriving DecidableEq, Repr

/-- Equipment by annex I item number; power in watts, capacity in kg. -/
inductive Equip
  | aerialPlatform | brushCutter | hoist (combustion : Bool) | bandSaw | circularSaw | chainSaw
  | jetSuctionVehicle | compactor (k : CompactorKind) | compressor (w : Nat) | breaker
  | concreteMixer | winch (combustion : Bool) | concreteSpreader | conveyorBelt | truckRefrigeration
  | dozer (w : Nat) | drillRig | dumper (w : Nat) | siloUnloader | excavator (w : Nat)
  | backhoeLoader (w : Nat) | glassContainer | grader (w : Nat) | grassTrimmer | hedgeTrimmer
  | pressureFlusher | waterJet | hydraulicHammer | hydraulicPowerPack | jointCutter
  | landfillCompactor (w : Nat) | lawnmower (agriForestry multiPurpose : Bool) (w : Nat)
  | lawnTrimmer | leafBlower | leafCollector
  | forklift (combustion otherCantilever : Bool) (kg : Nat) | loader (w : Nat) | mobileCrane
  | wasteContainer | tiller (w : Nat) | paver (highCompactionPlate : Bool) | pileDriver | pipelayer
  | pisteCaterpillar | generator (w : Nat) | sweeper | refuseVehicle | roadMill | scarifier
  | shredder | snowRemover | suctionVehicle | towerCrane | trencher | truckMixer | waterPump
  | weldingGenerator
  deriving Repr

/-- Source: DL 221/2006 [decreto] art. 11 a)–x) (vigor 1900-01-01). Equipment whose guaranteed sound
power level may not exceed the annex V limits (the annex values themselves are not in the article). -/
def art11Limited : Equip → Bool
  | .hoist c => c
  | .compactor k => k == .listedVibratory
  | .compressor w => decide (w < 350000)
  | .breaker => true
  | .winch c => c
  | .dozer w | .dumper w | .excavator w | .backhoeLoader w | .grader w | .landfillCompactor w
  | .loader w => decide (w < 500000)
  | .hydraulicPowerPack => true
  | .lawnmower agri multi w => !agri && !(multi && decide (20000 < w))
  | .lawnTrimmer => true
  | .forklift c other kg => c && !(other && decide (kg ≤ 10000))
  | .mobileCrane => true
  | .tiller w => decide (w < 3000)
  | .paver plate => !plate
  | .generator w => decide (w < 400000)
  | .towerCrane | .weldingGenerator => true
  | _ => false

/-- Source: DL 221/2006 [decreto] art. 12 a)–ss) (vigor 1900-01-01). Equipment subject only to marking
of its guaranteed sound power level. -/
def art12MarkingOnly : Equip → Bool
  | .aerialPlatform | .brushCutter | .bandSaw | .circularSaw | .chainSaw | .jetSuctionVehicle => true
  | .hoist c => !c
  | .compactor k => k == .explosionRammer
  | .concreteMixer => true
  | .winch c => !c
  | .concreteSpreader | .conveyorBelt | .truckRefrigeration | .drillRig | .siloUnloader
  | .glassContainer | .grassTrimmer | .hedgeTrimmer | .pressureFlusher | .waterJet
  | .hydraulicHammer | .jointCutter | .leafBlower | .leafCollector => true
  | .forklift c other kg => c && other && decide (kg ≤ 10000)
  | .wasteContainer => true
  | .paver plate => plate
  | .pileDriver | .pipelayer | .pisteCaterpillar => true
  | .generator w => decide (400000 ≤ w)
  | .sweeper | .refuseVehicle | .roadMill | .scarifier | .shredder | .snowRemover
  | .suctionVehicle | .trencher | .truckMixer | .waterPump => true
  | _ => false

/-- No item is both noise-limited (art. 11) and marking-only (art. 12). -/
theorem art11_art12_disjoint (e : Equip) : ¬ (art11Limited e = true ∧ art12MarkingOnly e = true) := by
  cases e <;> simp [art11Limited, art12MarkingOnly] <;> first | omega | (intros; simp_all) | decide

theorem generator_covered (w : Nat) :
    art11Limited (.generator w) = true ∨ art12MarkingOnly (.generator w) = true := by
  simp [art11Limited, art12MarkingOnly]; omega

theorem forklift_covered (other : Bool) (kg : Nat) :
    art11Limited (.forklift true other kg) = true ∨ art12MarkingOnly (.forklift true other kg) = true := by
  cases other <;> simp [art11Limited, art12MarkingOnly] <;> omega

theorem hoist_covered (c : Bool) : art11Limited (.hoist c) = true ∨ art12MarkingOnly (.hoist c) = true := by
  cases c <;> simp [art11Limited, art12MarkingOnly]

theorem winch_covered (c : Bool) : art11Limited (.winch c) = true ∨ art12MarkingOnly (.winch c) = true := by
  cases c <;> simp [art11Limited, art12MarkingOnly]

theorem paver_covered (p : Bool) : art11Limited (.paver p) = true ∨ art12MarkingOnly (.paver p) = true := by
  cases p <;> simp [art11Limited, art12MarkingOnly]

theorem compressor_gap (w : Nat) (h : 350000 ≤ w) :
    art11Limited (.compressor w) = false ∧ art12MarkingOnly (.compressor w) = false := by
  simp [art11Limited, art12MarkingOnly]; omega

theorem dozer_gap (w : Nat) (h : 500000 ≤ w) :
    art11Limited (.dozer w) = false ∧ art12MarkingOnly (.dozer w) = false := by
  simp [art11Limited, art12MarkingOnly]; omega

/-! ## DL 224/2006 — art. 7 -/

/-- Source: DL 224/2006 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The lective component of a partially
dispensed teacher may not be below the one fixed by the medical board, unless needed to fill the
weekly timetable and so decided, with reasons, by the executive body. -/
def art7LectiveOk (lective juntaFixed : Nat) (neededForTimetable reasonedDecision : Bool) : Bool :=
  decide (juntaFixed ≤ lective) || (neededForTimetable && reasonedDecision)

/-- Source: DL 224/2006 [decreto] art. 7 n.º 3 (vigor 1900-01-01) and n.º 4: partial dispensation in
weekly hours by reference to the ECD art. 77 lective component (`reference`, a parameter); the
dispensed hours become non-lective component at the school. -/
def art7DispensedHours (reference lective : Nat) : Nat := reference - lective

theorem art7_hours_partition (reference lective : Nat) (h : lective ≤ reference) :
    lective + art7DispensedHours reference lective = reference := by
  unfold art7DispensedHours; omega

/-- Source: DL 224/2006 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Total dispensation keeps a 35-hour
week at the school, unless the teacher (not in monodocência) uses a part-time regime (`none`). -/
def art7WeeklyHoursTotalDispensation (partTime monodocencia : Bool) : Option Nat :=
  if partTime && !monodocencia then none else some 35

/-- Source: DL 224/2006 [decreto] art. 7 n.º 6 (vigor 1900-01-01). A dispensed teacher may not do
extraordinary teaching service. -/
def art7MayDoOvertime (dispensed : Bool) : Bool := !dispensed

/-! ## DL 224/2006 — art. 9 -/

/-- Source: DL 224/2006 [decreto] art. 9 n.º 1 (vigor 2008-07-16). The school starts the procedure
within 10 business days of the final decision of the medical board. -/
def art9StartDeadline (juntaFinal : BDay) : BDay := juntaFinal + 10

/-- Source: DL 224/2006 [decreto] art. 9 n.º 2 (vigor 2008-07-16). Preferences within 15 business days
of notification by the school. -/
def art9PreferenceDeadline (notified : BDay) : BDay := notified + 15

/-- Source: DL 224/2006 [decreto] art. 9 n.º 4 (vigor 2008-07-16). The preferred service answers within
30 business days of receipt, "após o que se considera que não existe interesse": interest exists
only for a favourable answer within the term. -/
def art9ServiceInterested (received : BDay) (answer : Option (BDay × Bool)) : Bool :=
  match answer with
  | none => false
  | some (d, favourable) => decide (d ≤ received + 30) && favourable

/-- Source: DL 224/2006 [decreto] art. 9 n.º 5 (vigor 2008-07-16). Where the teacher's agreement is
required, he answers within 20 business days of notification. -/
def art9AgreementDeadline (notified : BDay) : BDay := notified + 20

/-- Source: DL 224/2006 [decreto] art. 9 n.º 6 (vigor 2008-07-16). With no interest or no preference
stated, the teacher may request special mobility (within the art. 14 n.º 1 period). -/
def art9MayRequestMobility (interested statedPreference : Bool) : Bool :=
  !interested || !statedPreference

/-- Source: DL 224/2006 [decreto] art. 9 n.º 10 (vigor 2008-07-16). The procedure is extinguished if the
teacher starts a new career, goes on long unpaid leave or retires. -/
def art9Extinguished (newCareer longUnpaidLeave retired : Bool) : Bool :=
  newCareer || longUnpaidLeave || retired

/-! ## DL 224/2006 — art. 12 -/

/-- Source: DL 224/2006 [decreto] art. 12 n.º 1 (vigor 2008-07-16). Extraordinary service commission
of six months, or the legal probation period of the new career if longer (months). -/
def art12CommissionMonths (probationMonths : Nat) : Nat := max 6 probationMonths

theorem art12_commission_ge_six (p : Nat) : 6 ≤ art12CommissionMonths p ∧ p ≤ art12CommissionMonths p := by
  unfold art12CommissionMonths; omega

inductive Art12Result
  | definitiveAppointment
  | toArt14
  deriving DecidableEq, Repr

/-- Source: DL 224/2006 [decreto] art. 12 n.ºs 3 and 5 (vigor 2008-07-16). Aptitude at the end of the
commission gives definitive appointment; lack of aptitude, failed training or lack of the required
agreement sends the teacher to art. 14. -/
def art12Result (apt trainingPassed agreementOk : Bool) : Art12Result :=
  if apt && trainingPassed && agreementOk then .definitiveAppointment else .toArt14

/-! ## DL 224/2006 — art. 14 -/

/-- Source: DL 224/2006 [decreto] art. 14 n.º 1 (vigor 2008-07-16). Request for the CGA medical board
"no prazo de 20 dias" (calendar days) from the triggering situation. -/
def art14RequestDeadline (trigger : Date) : Date := trigger.addDays 20

inductive Art14Outcome
  | retirement
  | unpaidLongLeave
  | techSuperiorCareer
  | assistTechCareer
  deriving DecidableEq, Repr

/-- Source: DL 224/2006 [decreto] art. 14 n.ºs 1–3 (vigor 2008-07-16). Outcome for an unfit teacher in
art. 14: meeting the service minimum and requesting in time → retirement if granted, else career
transition; meeting it and not requesting → automatic long unpaid leave (n.º 2); lacking it →
career transition (n.º 3), técnica superior for graduates, assistente técnico otherwise. -/
def art14Outcome (meetsServiceMin requestedInTime cgaGranted graduate : Bool) : Art14Outcome :=
  let transition := if graduate then Art14Outcome.techSuperiorCareer else .assistTechCareer
  if meetsServiceMin then
    if requestedInTime then (if cgaGranted then .retirement else transition) else .unpaidLongLeave
  else transition

/-- Source: DL 224/2006 [decreto] art. 14 n.º 4 (vigor 2008-07-16). Effect date of the transition:
a) the date of the non-promotion situation for those lacking the service minimum; b) the date of
the CGA decision for those who met it but were refused. -/
def art14EffectDate (meetsServiceMin : Bool) (situationDate cgaDecision : Date) : Date :=
  if meetsServiceMin then cgaDecision else situationDate

/-- Literal n.º 2 ("O docente que não requerer … passa automaticamente à situação de licença sem
vencimento") and n.º 3 both describe a teacher lacking the service minimum who did not request;
the encoded outcome follows n.º 3. -/
theorem art14_literal_n2_n3_overlap (g : Bool) :
    art14Outcome false false false g ≠ .unpaidLongLeave := by
  cases g <;> decide

/-! ## DL 224/2006 — art. 16 -/

/-- Source: DL 224/2006 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Time spent in dispensation before
DL 121/2005 counts towards the art. 6 n.º 3 period. -/
def art16CountedTime (beforeDl121 after : Nat) : Nat := beforeDl121 + after

/-- Source: DL 224/2006 [decreto] art. 16 n.ºs 2 and 3 (vigor 1900-01-01). New medical board and census
both within 15 business days of publication. -/
def art16Deadline (published : BDay) : BDay := published + 15

/-- Source: DL 224/2006 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Return to teaching depends on a
favourable decision of the medical board. -/
def art16MayReturn (favourableJunta : Bool) : Bool := favourableJunta

end Law.Acts.Varios.P1883
