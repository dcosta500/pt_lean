import Law.Common

/-!
# DLR 16/2012/A (Azores): social-support services and equipment, licensing, cooperation contracts,
# audits and coimas, annex articles 36 to 108 (batch 013)

## Articles formalized
* 36: the documents of the licensing request (n.º 1, c) only for collective persons), the social-security check
  (n.º 2) and the 10-day regularisation period on pain of refusal (n.º 3).
* 38: 30 days from receipt of the inspection report to decide; refusal when the requirements are not met.
* 40: provisional licence: conditions (n.º 1), at most 180 days, one extension for an equal period on a reasoned
  request (n.º 2), refusal if conditions are not met within that period (n.º 3).
* 41, 42: interruption of activity for more than one year suspends the licence; more than five years makes it lapse;
  10 days to object to the proposed suspension.
* 43: 30 days to request substitution of the certificate after any change; refusal if the change is non-compliant.
* 50: content of the request for a preliminary decision (n.º 2), five days for the decision in the "valor eventual"
  contract (n.º 5); the decision is binding (n.º 6).
* 51: requirements of a cooperation proposal, including the 20-year minimum right over the premises with its
  exception when the real estate itself is the object of cooperation.
* 55: 10 days without delivering requested documents or answering is a ground for lapse of the request.
* 56: 30 days to forward the proposal for decision; acceptance only by express positive decision.
* 58: written form, signature within 20 days of acceptance, two copies.
* 63: 5 % retention of each monthly payment into a reserve, transferred in May and October.
* 73: up to four instalments, each at least 15 % of the eligible investment, the last at least 20 %; 90 days to ask
  for payment; 15 days to present the receipt; the bar on further payments after the admonitory period (n.º 5).
* 75: "valor eventual": 15 days for the receipt, with art. 73 n.º 5 applied.
* 76: contract term at most five years.
* 78: suspension by agreement at most 180 days; past that, the contract is presumed terminated.
* 79: grounds of cessation; denúncia in writing at least 90 days before the end of the term; revocation only without
  considerable prejudice to third parties.
* 82: companies: maximum public payment reduced by 20 %, borne by the employers.
* 89: ordinary audits every two years; extraordinary ones when justified.
* 92: audit results communicated within 30 days of the end of the action.
* 96, 100: three classes of contraordenação; attempt and negligence punishable; the six base frames and the raises
  of n.º 4 (100 %, 75 %, 50 %).
* 104: publication of final decisions with a coima of at least 1 250 € or ordering closure; display for at least
  30 days; costs borne by the offender.
* 108 (vigor 2013-11-22): old cooperation agreements exempt from licensing while in force; two-year transition; the
  ±10 % cap on gains or losses.

## Modelling choices and readings
* Periods are whole days counted by the caller from the trigger the article names; the statute does not say here
  whether they are working or calendar days, so the counting rule is left to the caller.
* Judgments ("previsível", "riscos para a saúde", "devidamente fundamentado", "prejuízo considerável", "razões que as
  justifiquem") are `Bool` inputs.
* Money in cents, percentages in milli-percent (`Rate`). Coima raises are applied to both limits as the text says.
* 50 n.º 5 gives no trigger for the five days; it is read as counted from the request.
* 100 n.º 4: an IPSS-type "instituição particular não lucrativa" is also a collective person, so a) or b) and c)
  overlap literally. We read c) as the special rule (lex specialis) and expose the literal overlap
  (`art100_literal_overlap_nonprofit`). Natural persons get the base frames.
* 63: "nos meses de maio e outubro" is read as: the reserve accumulated up to (and including) that month is paid out.

## Findings
* 73 n.º 1 (depends on the reading): each instalment has «um valor mínimo correspondente a 15 % do
  investimento elegível do projeto, exceto quanto à última parcela, que não pode ser inferior a 20
  %». If both percentages are of the *eligible investment*, and not of the public payment, a public
  payment below 20 % of the eligible investment admits no compliant schedule
  (`art73_no_schedule_below_20`), and one below 35 % admits only a single instalment
  (`art73_single_instalment_below_35`). Partial public financing is contemplated by the act (art. 68
  n.º 3 mentions the case of "totalidade de financiamento público" as special). If they are measured
  against the public payment, or presuppose a payment large enough to hold the minimum instalments,
  the defect disappears. `art73Valid` encodes the first reading, which is the literal one for the 15
  %; no definition encodes the second.

## Notes (not findings)
* 100: the negligence and intent frames overlap in every class, and intent is exactly double negligence.
  50 or more / fewer than 50 workers partition collective persons without gap (`art100_workers_partition`).
* 104: a leve coima can never reach the publication threshold even with the 100 % raise
  (`art104_leve_never_published`), while every muito grave coima is published (`art104_muito_grave_always_published`).
* 40: the provisional licence lasts at most 360 days in total (`art40_total_cap`).
* 41/42: lapse after five years implies the one-year suspension trigger was met earlier (`art42_implies_art41`).
* 63: the reserve accumulates for 5 months (June to October) and 7 months (November to May) (`art63_accumulation`).

## Left out
* The cross-referenced provisions (arts. 21, 37, 54, 102 and the CPA) are not formalized here; their content is an
  input or omitted.
-/

namespace Law.Acts.DLR_16_2012_A.P013

open Law

/-! ## Art. 36: licensing request -/

/-- Documents a) to j) of art. 36 n.º 1, as delivered by the applicant. -/
structure Art36Docs where
  idCopy : Bool
  taxCardCopy : Bool
  registryAndStatutes : Bool
  criminalRecord : Bool
  taxStatusOrConsent : Bool
  premisesTitle : Bool
  useLicence : Bool
  staffChart : Bool
  managementInstruments : Bool
  otherRelevant : Bool

/-- Source: DLR 16/2012/A [anexo] art. 36 n.º 1 (vigor 1900-01-01). Request is complete: c) only for collective
persons, f) and g) only "quando aplicável", j) is open-ended and not required. -/
def art36Complete (d : Art36Docs) (collective premisesApplicable useLicenceApplicable : Bool) : Bool :=
  d.idCopy && d.taxCardCopy && (!collective || d.registryAndStatutes) && d.criminalRecord &&
  d.taxStatusOrConsent && (!premisesApplicable || d.premisesTitle) &&
  (!useLicenceApplicable || d.useLicence) && d.staffChart && d.managementInstruments

/-- Source: DLR 16/2012/A [anexo] art. 36 n.º 3 (vigor 1900-01-01). The request is refused for irregular
social-security status unless regularised within 10 days of notification (`daysToRegularise = none`: never). -/
def art36RefusedForContributions (regular : Bool) (daysToRegularise : Option Nat) : Bool :=
  !regular && (match daysToRegularise with
    | none => true
    | some k => decide (10 < k))

/-! ## Art. 38: decision -/

/-- Source: DLR 16/2012/A [anexo] art. 38 n.º 1-2 (vigor 1900-01-01). Decision within 30 days of receipt of the
inspection report; refusal when the conditions and requirements are not met. -/
def art38DecisionInTime (daysSinceReport : Nat) : Bool := decide (daysSinceReport ≤ 30)

/-- Source: DLR 16/2012/A [anexo] art. 38 n.º 2 (vigor 1900-01-01). Refusal iff requirements unmet. -/
def art38Refused (requirementsMet : Bool) : Bool := !requirementsMet

/-! ## Art. 40: provisional licence -/

/-- Source: DLR 16/2012/A [anexo] art. 40 n.º 1 (vigor 1900-01-01). A provisional licence may be issued when not
all conditions are met, compliance is foreseeable, and there is no risk to clients' health, safety or well-being. -/
def art40MayIssue (allConditionsMet foreseeable risk : Bool) : Bool :=
  !allConditionsMet && foreseeable && !risk

/-- Source: DLR 16/2012/A [anexo] art. 40 n.º 2 (vigor 1900-01-01). Maximum duration: 180 days, plus one extension
for an equal period on a duly reasoned request. -/
def art40MaxDays (extended reasonedRequest : Bool) : Nat :=
  if extended && reasonedRequest then 180 + 180 else 180

/-- Source: DLR 16/2012/A [anexo] art. 40 n.º 3 (vigor 1900-01-01). Licensing refused if conditions are not met
within the period. -/
def art40Refused (extended reasonedRequest : Bool) (daysToComply : Option Nat) : Bool :=
  match daysToComply with
  | none => true
  | some k => decide (art40MaxDays extended reasonedRequest < k)

theorem art40_total_cap (e r : Bool) : art40MaxDays e r ≤ 360 := by
  unfold art40MaxDays; split <;> decide

/-! ## Arts. 41, 42: suspension and lapse -/

/-- Source: DLR 16/2012/A [anexo] art. 41 n.º 1 (vigor 1900-01-01). Interruption of more than one year (365 days,
caller may pass the exact year length) determines suspension. -/
def art41Suspends (yearDays interruptionDays : Nat) : Bool := decide (yearDays < interruptionDays)

/-- Source: DLR 16/2012/A [anexo] art. 41 n.º 2 (vigor 1900-01-01). Objection to the proposed suspension within
10 days of notification. -/
def art41ObjectionInTime (daysSinceNotice : Nat) : Bool := decide (daysSinceNotice ≤ 10)

/-- Source: DLR 16/2012/A [anexo] art. 42 (vigor 1900-01-01). Interruption of more than five years determines lapse
(`fiveYearDays` supplied by the caller). -/
def art42Lapses (fiveYearDays interruptionDays : Nat) : Bool := decide (fiveYearDays < interruptionDays)

theorem art42_implies_art41 (y f i : Nat) (hyf : y ≤ f) (h : art42Lapses f i = true) :
    art41Suspends y i = true := by
  unfold art42Lapses at h; unfold art41Suspends
  simp only [decide_eq_true_eq] at *; omega

/-! ## Art. 43: certificate substitution -/

/-- Source: DLR 16/2012/A [anexo] art. 43 n.º 1-2 (vigor 1900-01-01). After any change to the licence elements,
substitution must be requested within 30 days. -/
def art43RequestInTime (daysSinceChange : Nat) : Bool := decide (daysSinceChange ≤ 30)

/-- Source: DLR 16/2012/A [anexo] art. 43 n.º 3 (vigor 1900-01-01). Refused if the change does not meet the
technical installation and operating conditions. -/
def art43Refused (changeCompliant : Bool) : Bool := !changeCompliant

/-! ## Art. 50: preliminary decision -/

/-- Source: DLR 16/2012/A [anexo] art. 50 n.º 2 (vigor 1900-01-01). Minimum content a) to e) of the request. -/
def art50RequestComplete (description investmentObject aims capacityAndRate financing : Bool) : Bool :=
  description && investmentObject && aims && capacityAndRate && financing

/-- Source: DLR 16/2012/A [anexo] art. 50 n.º 5 (vigor 1900-01-01). For the "valor eventual" contract, the
preliminary decision within five days (counted from the request; no other deadline is set for other contracts). -/
def art50DecisionInTime (valorEventual : Bool) (days : Nat) : Bool :=
  !valorEventual || decide (days ≤ 5)

/-! ## Art. 51: proposal requirements -/

/-- Source: DLR 16/2012/A [anexo] art. 51 n.º 1 (vigor 1900-01-01). Requirements a) to f); d) needs a right over
the premises for at least 20 years (permanent and exclusive) unless the real estate is itself the object. -/
def art51Valid (favourablePrelim technicalOk qualityModel : Bool) (rightYears : Nat)
    (permanentExclusive realEstateIsObject quotaIndicated collaborationIndicated : Bool) : Bool :=
  favourablePrelim && technicalOk && qualityModel &&
  (realEstateIsObject || (decide (20 ≤ rightYears) && permanentExclusive)) &&
  quotaIndicated && collaborationIndicated

/-! ## Art. 55, 56: analysis and acceptance -/

/-- Source: DLR 16/2012/A [anexo] art. 55 n.º 4 (vigor 1900-01-01). Non-delivery of requested documents or
silence for more than 10 days is a ground for lapse of the request. -/
def art55LapseGround (delivered : Bool) (daysSilent : Nat) : Bool :=
  !delivered || decide (10 < daysSilent)

/-- Source: DLR 16/2012/A [anexo] art. 56 n.º 1 (vigor 1900-01-01). Proposal forwarded for decision within 30 days
of its submission. -/
def art56ForwardInTime (daysSinceSubmission : Nat) : Bool := decide (daysSinceSubmission ≤ 30)

/-- Source: DLR 16/2012/A [anexo] art. 56 n.º 2 (vigor 1900-01-01). Accepted only by an express positive decision
(no tacit acceptance; `decision = none` means silence). -/
def art56Accepted (decision : Option Bool) : Bool := decision == some true

/-! ## Art. 58: form and signature -/

/-- Source: DLR 16/2012/A [anexo] art. 58 n.º 1, 3, 4 (vigor 1900-01-01). Written, signed within 20 days of
acceptance, in two copies. -/
def art58Compliant (written : Bool) (daysToSign copies : Nat) : Bool :=
  written && decide (daysToSign ≤ 20) && copies == 2

/-! ## Art. 63: reserve for contingent expenses -/

/-- Source: DLR 16/2012/A [anexo] art. 63 n.º 1 (vigor 1900-01-01). 5 % (5000 milli-percent) of each monthly
payment is retained, exact in units of 10⁻⁵ cent. -/
def art63Retained (monthly : Cents) : Int := scaled monthly 5000

/-- Source: DLR 16/2012/A [anexo] art. 63 n.º 3 (vigor 1900-01-01). The accumulated reserve is transferred in May
and October. -/
def art63TransferMonth (m : Nat) : Bool := m == 5 || m == 10

/-- Months of retention accumulated when the reserve is paid out in month `m` (5 or 10). -/
def art63AccumulatedMonths (m : Nat) : Nat := if m == 10 then 5 else if m == 5 then 7 else 0

theorem art63_accumulation :
    art63AccumulatedMonths 10 = 5 ∧ art63AccumulatedMonths 5 = 7 ∧
    art63AccumulatedMonths 5 + art63AccumulatedMonths 10 = 12 := by decide

theorem art63_retained_plus_paid (x : Cents) :
    art63Retained x + scaled x 95000 = scaled x 100000 := by
  unfold art63Retained scaled; simp only [Cents] at *; omega

/-! ## Art. 73: investment contract instalments -/

/-- Source: DLR 16/2012/A [anexo] art. 73 n.º 1 (vigor 1900-01-01). Instalments as shares (milli-percent) of the
eligible investment: one to four; every instalment ≥ 15 %, the last ≥ 20 %; they add up to the public payment
`total` (share of the eligible investment). -/
def art73Valid (total : Rate) (parts : List Rate) : Prop :=
  1 ≤ parts.length ∧ parts.length ≤ 4 ∧ (∀ p ∈ parts, 15000 ≤ p) ∧
  (∀ l, parts.getLast? = some l → 20000 ≤ l) ∧ parts.foldr (· + ·) 0 = total

/-- Sum of a list of rates is at least the last element when all are nonnegative. -/
theorem foldr_ge_last : ∀ (ps : List Int) (l : Int), (∀ p ∈ ps, 0 ≤ p) → ps.getLast? = some l →
    l ≤ ps.foldr (· + ·) 0
  | [], _, _, h => by simp at h
  | [a], l, _, h => by simp at h; subst h; simp
  | a :: b :: rest, l, hp, h => by
    have h' : (b :: rest).getLast? = some l := by simpa [List.getLast?_cons_cons] using h
    have ih := foldr_ge_last (b :: rest) l (fun p hp' => hp p (List.mem_cons_of_mem _ hp')) h'
    have ha : 0 ≤ a := hp a (by simp)
    simp only [List.foldr_cons] at *; omega

/-- Finding (depends on the reading): if the percentages of art. 73 n.º 1 are of the eligible
investment, a public payment below 20 % of it admits no compliant schedule. If they are of the
public payment, one always exists. -/
theorem art73_no_schedule_below_20 (total : Rate) (h : total < 20000) (parts : List Rate) :
    ¬ art73Valid total parts := by
  rintro ⟨hl, _, hmin, hlast, hsum⟩
  match hp : parts.getLast? with
  | none => simp [List.getLast?_eq_none_iff] at hp; subst hp; simp at hl
  | some l =>
    have h1 := hlast l hp
    have h2 := foldr_ge_last parts l (fun p hp' => by have := hmin p hp'; unfold Rate at this; omega) hp
    unfold Rate at *; omega

/-- Finding (depends on the reading): if the percentages of art. 73 n.º 1 are of the eligible
investment, a public payment below 35 % of it admits only a single instalment. If they are of the
public payment, there is no such limit. -/
theorem art73_single_instalment_below_35 (total : Rate) (h : total < 35000) (parts : List Rate)
    (hv : art73Valid total parts) : parts.length = 1 := by
  obtain ⟨hl, _, hmin, hlast, hsum⟩ := hv
  match parts, hl, hmin, hlast, hsum with
  | [_], _, _, _, _ => rfl
  | a :: b :: rest, _, hmin, hlast, hsum =>
    exfalso
    have ha := hmin a (by simp)
    match hp : (b :: rest).getLast? with
    | none => simp at hp
    | some l =>
      have h1 := hlast l (by simpa [List.getLast?_cons_cons] using hp)
      have h2 := foldr_ge_last (b :: rest) l
        (fun p hp' => by have := hmin p (List.mem_cons_of_mem _ hp'); unfold Rate at this; omega) hp
      simp only [List.foldr_cons] at hsum h2; unfold Rate at *; omega

/-- Source: DLR 16/2012/A [anexo] art. 73 n.º 2, 4 (vigor 1900-01-01). Payment request within 90 days of project
completion; supplier receipt within 15 days after the instalment is delivered. -/
def art73RequestInTime (daysSinceCompletion : Nat) : Bool := decide (daysSinceCompletion ≤ 90)

/-- Source: DLR 16/2012/A [anexo] art. 73 n.º 4 (vigor 1900-01-01). Receipt presented within 15 days. -/
def art73ReceiptInTime (daysSincePayment : Nat) : Bool := decide (daysSincePayment ≤ 15)

/-- Source: DLR 16/2012/A [anexo] art. 73 n.º 5 (vigor 1900-01-01). After the 15-day period is missed and the
admonitory period fixed by the service has expired, the institution is barred from further payments until the
receipt is presented. -/
def art73Barred (receiptPresented : Bool) (daysSincePayment admonitoryDays : Nat) : Bool :=
  !receiptPresented && decide (15 + admonitoryDays < daysSincePayment)

/-- Source: DLR 16/2012/A [anexo] art. 75 n.º 2-3 (vigor 1900-01-01). "Valor eventual": receipt within 15 days of
payment, with the art. 73 n.º 5 bar applied. -/
def art75Barred (receiptPresented : Bool) (daysSincePayment admonitoryDays : Nat) : Bool :=
  art73Barred receiptPresented daysSincePayment admonitoryDays

theorem art73_bar_lifts_on_receipt (d a : Nat) : art73Barred true d a = false := rfl

/-! ## Arts. 76, 78, 79: term, suspension, cessation -/

/-- Source: DLR 16/2012/A [anexo] art. 76 (vigor 1900-01-01). Term fixed in the contract, at most five years
(in months: 60). -/
def art76TermValid (months : Nat) : Bool := decide (months ≤ 60)

/-- Source: DLR 16/2012/A [anexo] art. 78 n.º 1, 3 (vigor 1900-01-01). Suspension by agreement up to 180 days;
if not cured within that period, the contract is presumed terminated. -/
def art78PresumedTerminated (agreed : Bool) (suspensionDays : Nat) : Bool :=
  !agreed || decide (180 < suspensionDays)

inductive Cessation | caducidade | revogacao | denuncia | resolucao
  deriving DecidableEq, Repr

/-- Source: DLR 16/2012/A [anexo] art. 79 n.º 2-5 (vigor 1900-01-01). Whether a cessation ground is validly
exercised: lapse at the end of the term or for non-exercise; revocation by agreement without considerable prejudice
to third parties; denúncia in writing at least 90 days before the end of the term; resolution for contractual
grounds or facts making the contract unviable. -/
def art79Valid : Cessation → (termEnded agreement considerablePrejudice written : Bool) →
    (daysBeforeTerm : Nat) → (resolutionGround : Bool) → Bool
  | .caducidade, te, _, _, _, _, _ => te
  | .revogacao, _, ag, cp, _, _, _ => ag && !cp
  | .denuncia, _, _, _, w, d, _ => w && decide (90 ≤ d)
  | .resolucao, _, _, _, _, _, g => g

/-! ## Art. 82: companies -/

/-- Source: DLR 16/2012/A [anexo] art. 82 a) (vigor 1900-01-01). For companies, the maximum public payment is
reduced by 20 %, returning (public part, employer part), exact in units of 10⁻⁵ cent. -/
def art82Split (maxPublic : Cents) : Int × Int := (scaled maxPublic 80000, scaled maxPublic 20000)

theorem art82_split_sums (x : Cents) :
    (art82Split x).1 + (art82Split x).2 = scaled x 100000 := by
  unfold art82Split scaled; simp only [Cents] at *; omega

/-! ## Arts. 89, 92: audits -/

/-- Source: DLR 16/2012/A [anexo] art. 89 n.º 2 (vigor 1900-01-01). Ordinary audits every two years; extraordinary
ones whenever justified. -/
def art89AuditDue (lastOrdinaryYear year : Nat) (justified : Bool) : Bool :=
  decide (lastOrdinaryYear + 2 ≤ year) || justified

/-- Source: DLR 16/2012/A [anexo] art. 92 (vigor 1900-01-01). Results communicated within 30 days of the end of
the action. -/
def art92InTime (daysSinceEnd : Nat) : Bool := decide (daysSinceEnd ≤ 30)

/-! ## Arts. 96, 100: coimas -/

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Culpa | negligencia | dolo
  deriving DecidableEq, Repr

/-- Source: DLR 16/2012/A [anexo] art. 96 n.º 2 (vigor 1900-01-01). Attempt and negligence are punishable
(both culpability forms, consummated or attempted). -/
def art96Punishable (_c : Culpa) (_attempt : Bool) : Bool := true

/-- Source: DLR 16/2012/A [anexo] art. 100 n.º 1-3 (vigor 1900-01-01). Base frames (min, max) in cents. -/
def art100Base : Gravity → Culpa → Cents × Cents
  | .leve, .negligencia => (5000, 25000)
  | .leve, .dolo => (10000, 50000)
  | .grave, .negligencia => (30000, 120000)
  | .grave, .dolo => (60000, 240000)
  | .muitoGrave, .negligencia => (125000, 625000)
  | .muitoGrave, .dolo => (250000, 1250000)

/-- Offender profile for art. 100 n.º 4. -/
structure Offender where
  collective : Bool      -- pessoa coletiva, sociedade (even irregular) or equivalent entity
  workers : Nat
  nonProfitInstitution : Bool  -- instituição particular não lucrativa

/-- Source: DLR 16/2012/A [anexo] art. 100 n.º 4 (vigor 1900-01-01). Raise in milli-percent; c) read as special
rule for non-profit institutions, then a) (≥ 50 workers) and b) (< 50 workers); natural persons 0. -/
def art100Raise (o : Offender) : Rate :=
  if o.nonProfitInstitution then 50000
  else if o.collective then (if 50 ≤ o.workers then 100000 else 75000)
  else 0

/-- Source: DLR 16/2012/A [anexo] art. 100 n.º 4 (vigor 1900-01-01). Literal reading: every paragraph whose
description fits applies (a list of candidate raises). -/
def art100LiteralRaises (o : Offender) : List Rate :=
  (if o.collective && decide (50 ≤ o.workers) then [100000] else []) ++
  (if o.collective && decide (o.workers < 50) then [75000] else []) ++
  (if o.nonProfitInstitution then [50000] else [])

/-- Source: DLR 16/2012/A [anexo] art. 100 n.º 1-4 (vigor 1900-01-01). Applicable frame in cents (bases are
multiples of 5000 cents, so the division is exact). -/
def art100Frame (g : Gravity) (c : Culpa) (o : Offender) : Cents × Cents :=
  let b := art100Base g c
  let r := art100Raise o
  (b.1 * (100000 + r) / 100000, b.2 * (100000 + r) / 100000)

theorem art100_intent_doubles (g : Gravity) :
    (art100Base g .dolo).1 = 2 * (art100Base g .negligencia).1 ∧
    (art100Base g .dolo).2 = 2 * (art100Base g .negligencia).2 := by
  cases g <;> decide

theorem art100_neg_intent_overlap (g : Gravity) :
    (art100Base g .dolo).1 ≤ (art100Base g .negligencia).2 := by
  cases g <;> decide

theorem art100_workers_partition (o : Offender) (h : o.collective = true) (hn : o.nonProfitInstitution = false) :
    (art100LiteralRaises o).length = 1 := by
  unfold art100LiteralRaises; simp only [h, hn, Bool.true_and]
  by_cases hw : 50 ≤ o.workers
  · have : ¬ o.workers < 50 := by omega
    simp [hw, this]
  · have : o.workers < 50 := by omega
    simp [hw, this]

/-- An IPSS-type institution with 60 workers fits a) and c): the literal maxima for a muito grave intentional
offence differ (25 000 € vs 18 750 €). -/
theorem art100_literal_overlap_nonprofit :
    art100LiteralRaises ⟨true, 60, true⟩ = [100000, 50000] ∧
    1250000 * (100000 + 100000) / 100000 = (2500000 : Int) ∧
    (art100Frame .muitoGrave .dolo ⟨true, 60, true⟩).2 = 1875000 := by decide

/-! ## Art. 104: publicity -/

/-- Source: DLR 16/2012/A [anexo] art. 104 n.º 1 (vigor 1900-01-01). Final decisions are published when the coima
is at least 1 250 € or closure is ordered. -/
def art104Published (coima : Cents) (closure : Bool) : Bool := decide (125000 ≤ coima) || closure

/-- Source: DLR 16/2012/A [anexo] art. 104 n.º 2-3 (vigor 1900-01-01). Edict displayed for at least 30 days; costs
borne by the offender. -/
def art104DisplayOk (days : Nat) : Bool := decide (30 ≤ days)

theorem art104_leve_never_published (c : Culpa) (o : Offender) (x : Cents)
    (hx : x ≤ (art100Frame .leve c o).2) : art104Published x false = false := by
  have : (art100Frame .leve c o).2 ≤ 100000 := by
    unfold art100Frame art100Raise
    cases c <;> simp only [art100Base] <;> split <;> (try split) <;> (try split) <;> decide
  unfold art104Published; simp only [Bool.or_false, decide_eq_false_iff_not]
  unfold Cents at *; omega

theorem art104_muito_grave_always_published (c : Culpa) (o : Offender) (x : Cents)
    (hx : (art100Frame .muitoGrave c o).1 ≤ x) : art104Published x false = true := by
  have : 125000 ≤ (art100Frame .muitoGrave c o).1 := by
    unfold art100Frame art100Raise
    cases c <;> simp only [art100Base] <;> split <;> (try split) <;> (try split) <;> decide
  unfold art104Published; simp only [Bool.or_false, decide_eq_true_eq]
  unfold Cents at *; omega

/-! ## Art. 108: transitional regime -/

/-- Source: DLR 16/2012/A [anexo] art. 108 n.º 1 (vigor 2013-11-22). Institutions under pre-existing cooperation
agreements are not subject to licensing while the agreement is in force. -/
def art108LicensingRequired (oldAgreementInForce : Bool) : Bool := !oldAgreementInForce

/-- Source: DLR 16/2012/A [anexo] art. 108 n.º 2-3 (vigor 2013-11-22). Old "funcionamento" agreements must move to
the "valor cliente" contract within two years (24 months) of the diploma taking effect; meanwhile payment is based
on the standard value for all contracted services and places. -/
def art108TransitionInTime (monthsSinceEffect : Nat) : Bool := decide (monthsSinceEffect ≤ 24)

/-- Source: DLR 16/2012/A [anexo] art. 108 n.º 6 (vigor 2013-11-22). The new amount may not deviate by more than
10 % from the amount received under the old agreement. -/
def art108WithinBand (old new : Cents) : Prop := 10 * (new - old) ≤ old ∧ 10 * (old - new) ≤ old

theorem art108_band_symmetric (old d : Int) :
    art108WithinBand old (old + d) ↔ art108WithinBand old (old - d) := by
  unfold art108WithinBand Cents; omega

end Law.Acts.DLR_16_2012_A.P013
